#!/usr/bin/env bash
# Imports the project, then runs every tests/*_test.gd headless.
# JOBS=<n> test files at a time (default 4 locally; 1 when CI is set, as on the iOS workflow, whose macOS bash 3.2 has no
# wait -n). JOBS=1 stops on the first failure, as before; with more, every file runs to its end and every failure is listed.
# GODOT=<path to the Godot 4.7.2 binary> overrides the Windows path below (CI sets it).
# TEST_TIMEOUT=<seconds> for each test (default 300; with FRAME_DELAY, 300 + 50 x FRAME_DELAY); a test that runs longer
# fails as TIMED OUT.
# FRAME_DELAY=<ms>: every frame of every test file takes that many more real milliseconds (Godot's own --frame-delay,
# "Simulate high CPU load"), as on GitHub's slower runner (session #39, the test-clock fix: 100 found the three checks
# that failed there; run the suite with it before a TestFlight build). The import is not slowed.
# SKIP_TESTS="<name> ...": test files skipped by name, each said in the output (the iOS workflow skips the windowed pixel
# test, stage11d2b_room_test.gd: Ben's card after 11d2b, "Skip it on CI (Rec.)"; it runs in every local full run).
# A test file fails if it prints no "PASS " line (it ran no check), in both branches below, and in the parallel branch
# if it left no exit code (#43, rules as tests step 1: a file that checks nothing no longer counts as passed).
cd "$(dirname "$0")/.."
G="${GODOT:-$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe}"
FD=""
LIMIT="${TEST_TIMEOUT:-300}"
if [ -n "$FRAME_DELAY" ] && [ "$FRAME_DELAY" -gt 0 ]; then
	FD="--frame-delay $FRAME_DELAY"
	LIMIT="${TEST_TIMEOUT:-$((300 + 50 * FRAME_DELAY))}"   # session #34: a slowed file ran about 20 times longer at 50 ms
	echo "every frame slowed by $FRAME_DELAY ms; $LIMIT s for each test file"
fi
# macOS has no timeout unless coreutils is installed (gtimeout); with neither, the tests run without a limit.
T=""
if command -v timeout >/dev/null 2>&1; then T="timeout $LIMIT"; elif command -v gtimeout >/dev/null 2>&1; then T="gtimeout $LIMIT"; fi
# Two test files that write the same save would overwrite each other when they run side by side (#177: page_change_test
# failed now and then because match_show_test wrote to its file).
same=$(for t in tests/*_test.gd; do grep -oE 'user://[A-Za-z0-9_]+\.(json|cfg)' "$t" | sort -u; done | sort | uniq -d)
if [ -n "$same" ]; then
	echo "FAILED: more than one test file writes to: $same"
	exit 1
fi
# A fresh checkout has no .godot/: without an import the preloaded art fails to load.
$T "$G" --headless --path . --import >/dev/null 2>&1
code=$?
# STOPGAP: Godot 4.7.2 now and then ends a headless import with exit 139, at the fonts or while it shuts down after the
# import is done (seen 2026-11-30 and 2026-12-01; an engine crash, cause not found). The import is run once more; a
# second 139 fails the run. The real fix is in the engine: take this out when an update no longer crashes.
if [ $code -eq 139 ]; then
	echo "import retried after 139"
	$T "$G" --headless --path . --import >/dev/null 2>&1
	code=$?
fi
if [ $code -ne 0 ]; then
	echo "FAILED: import (exit $code)"
	exit 1
fi
JOBS="${JOBS:-$([ -n "$CI" ] && echo 1 || echo 4)}"
if [ "$JOBS" -gt 1 ]; then
	# Session 5 of 0.38.0e (Ben: "run them in parallel"): each file's output goes to its own file and is printed in name
	# order once all are done, so the log reads as the serial run's. Every test file keeps its own settings and save files
	# under user:// (table_base.gd run(); the files that set their own), so files running side by side share none.
	OUT=$(mktemp -d)
	n=0
	for t in tests/*_test.gd; do
		name=$(basename "$t")
		case " $SKIP_TESTS " in
			*" $name "*) echo "SKIPPED: $name (SKIP_TESTS)"; continue ;;
		esac
		if [ $n -ge "$JOBS" ]; then
			wait -n
			n=$((n - 1))
		fi
		( $T "$G" $FD --headless --path . --script "res://tests/$name" > "$OUT/$name.out" 2>&1; echo $? > "$OUT/$name.code" ) &
		n=$((n + 1))
	done
	wait
	failed=""
	for t in tests/*_test.gd; do
		name=$(basename "$t")
		case " $SKIP_TESTS " in
			*" $name "*) continue ;;
		esac
		if [ ! -f "$OUT/$name.code" ]; then
			echo "FAILED: $name (no exit code saved: it never finished)"
			failed="$failed $name"
			continue
		fi
		code=$(cat "$OUT/$name.code")
		grep -E "^(PASS|FAIL) |_test: |SCRIPT ERROR|Parse Error|ERROR: Failed" "$OUT/$name.out"
		if [ "$code" -eq 124 ]; then
			echo "TIMED OUT: $name (over $LIMIT s)"
			failed="$failed $name"
		elif [ "$code" -ne 0 ] || grep -qE "SCRIPT ERROR|Parse Error" "$OUT/$name.out"; then
			echo "FAILED: $name"
			failed="$failed $name"
		elif ! grep -qE "^PASS " "$OUT/$name.out"; then
			echo "FAILED: $name (no PASS line: 0 checks ran)"
			failed="$failed $name"
		fi
	done
	rm -rf "$OUT"
	if [ -n "$failed" ]; then
		echo "FAILED FILES:$failed"
		exit 1
	fi
	echo "ALL PASSED"
	exit 0
fi
for t in tests/*_test.gd; do
	name=$(basename "$t")
	case " $SKIP_TESTS " in
		*" $name "*) echo "SKIPPED: $name (SKIP_TESTS)"; continue ;;
	esac
	out=$($T "$G" $FD --headless --path . --script "res://tests/$name" 2>&1)
	code=$?
	echo "$out" | grep -E "^(PASS|FAIL) |_test: |SCRIPT ERROR|Parse Error|ERROR: Failed"
	if [ $code -eq 124 ]; then
		echo "TIMED OUT: $name (over $LIMIT s)"
		exit 1
	fi
	if [ $code -ne 0 ] || echo "$out" | grep -qE "SCRIPT ERROR|Parse Error"; then
		echo "FAILED: $name"
		exit 1
	fi
	if ! echo "$out" | grep -qE "^PASS "; then
		echo "FAILED: $name (no PASS line: 0 checks ran)"
		exit 1
	fi
done
echo "ALL PASSED"

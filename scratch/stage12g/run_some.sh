#!/usr/bin/env bash
# Stage 12g: runs the named tests (tests/<name>_test.gd) in parallel, a log each in logs/12g_<tag>_<name>.log, then a summary.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
tag=$1; shift
for n in "$@"; do
	( timeout 900 "$G" --headless --path . --script "res://tests/${n}_test.gd" > "logs/12g_${tag}_${n}.log" 2>&1; echo "exit $?" >> "logs/12g_${tag}_${n}.log" ) &
done
wait
for n in "$@"; do
	f="logs/12g_${tag}_${n}.log"
	echo "$n: $(grep -c '^PASS' $f) pass, $(grep -c '^FAIL' $f) fail, $(grep -cE 'SCRIPT ERROR|Parse Error' $f) script errors, $(tail -1 $f)"
done

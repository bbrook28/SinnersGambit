#!/usr/bin/env bash
# Stage 13b: the load check and the whole suite on a fresh clone (argument: the clone's folder), log to argument 2.
cd "$1"
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
"$G" --headless --path . --import > /dev/null 2>&1
{ "$G" --headless --path . --script res://tests/load_check.gd 2>&1; TEST_TIMEOUT=900 bash tests/run_all.sh 2>&1; echo "exit $?"; } > "$2"

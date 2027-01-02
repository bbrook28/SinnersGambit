#!/usr/bin/env bash
# Stage 13b, third session: the audit shots on the iPhone and the Max on the final code, compared with Stage 12j's.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
X=scratch/stage13b/audit3_exits.txt; : > $X
for d in iphone iphone_max; do
	rm -rf build/main_screen/stage13b3/shots_$d
	"$G" --path . --audio-driver Dummy --script res://tools/audit_shots.gd -- device=$d out=main_screen/stage13b3 > scratch/stage13b/audit3_$d.log 2>&1
	echo "audit $d exit $?" >> $X
	python scratch/stage13a/shots_cmp.py build/main_screen/stage12j/shots_$d build/main_screen/stage13b3/shots_$d >> $X 2>&1
done
echo DONE >> $X

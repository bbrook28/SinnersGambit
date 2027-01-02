#!/usr/bin/env bash
# Stage 13b, fourth session: the stills on both phones (tools/cpu_clips.gd clip=stills) into build/main_screen/stage13b/stills/.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=build/main_screen/stage13b
X=scratch/stage13b/stills4_exits.txt
: > $X
mkdir -p $D/stills
rm -f $D/stills/*.png
for d in iphone iphone_max; do
	timeout 600 "$G" --path . --fixed-fps 30 --audio-driver Dummy --script res://tools/cpu_clips.gd -- clip=stills device=$d frames=$D/stills > scratch/stage13b/stills_$d.log 2>&1
	echo "stills $d exit $? $(git --no-optional-locks rev-parse --short HEAD)" >> $X
done
echo DONE >> $X

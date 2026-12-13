#!/usr/bin/env bash
# Stage 13b, third session: the stills on both phones, then every clip and the match (clips_run.sh), then the sheets.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=build/main_screen/stage13b
: > scratch/stage13b/evidence_exits.txt
rm -f $D/stills/*.png
for d in iphone iphone_max; do
	timeout 600 "$G" --path . --fixed-fps 30 --audio-driver Dummy --script res://tools/cpu_clips.gd -- clip=stills device=$d frames=$D/stills > scratch/stage13b/stills_$d.log 2>&1
	echo "stills $d exit $?" >> scratch/stage13b/evidence_exits.txt
done
bash scratch/stage13b/clips_run.sh
echo "clips done" >> scratch/stage13b/evidence_exits.txt

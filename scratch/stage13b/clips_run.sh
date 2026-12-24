#!/usr/bin/env bash
# Stage 13b evidence: every clip on the iPhone (movie + frames), then the match's turn times. One at a time.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=build/main_screen/stage13b
mkdir -p $D/clips $D/frames
: > scratch/stage13b/clips_exits.txt
for c in plain ability attack strike three awaken awaken_p purgatory purgatory_p cross cross_p; do
	rm -rf $D/frames/$c
	timeout 600 "$G" --path . --fixed-fps 30 --audio-driver Dummy --write-movie $D/clips/$c.avi --script res://tools/cpu_clips.gd -- clip=$c frames=$D/frames/$c > scratch/stage13b/clip_$c.log 2>&1
	echo "$c exit $?" >> scratch/stage13b/clips_exits.txt
	ffmpeg -y -loglevel error -i $D/clips/$c.avi -vf crop=442:960:49:0 -c:v libx264 -pix_fmt yuv420p -crf 18 $D/clips/$c.mp4 && rm -f $D/clips/$c.avi
done
timeout 1800 "$G" --path . --fixed-fps 30 --audio-driver Dummy --script res://tools/cpu_clips.gd -- clip=match > scratch/stage13b/clip_match.log 2>&1
echo "match exit $?" >> scratch/stage13b/clips_exits.txt
echo DONE >> scratch/stage13b/clips_exits.txt

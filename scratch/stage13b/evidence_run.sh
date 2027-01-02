#!/usr/bin/env bash
# Stage 13b, third session: the stills on both phones, every clip on the iPhone (movie, frames), the whole match's turn
# times (build/main_screen/stage13b/match3/turn_times.txt), then the contact sheets. Exits in evidence_exits.txt.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=build/main_screen/stage13b
X=scratch/stage13b/evidence_exits.txt
: > $X
rm -f $D/stills/*.png
for d in iphone iphone_max; do
	timeout 600 "$G" --path . --fixed-fps 30 --audio-driver Dummy --script res://tools/cpu_clips.gd -- clip=stills device=$d frames=$D/stills > scratch/stage13b/stills_$d.log 2>&1
	echo "stills $d exit $?" >> $X
done
mkdir -p $D/clips $D/frames
rm -f $D/clips/*.avi $D/clips/*.mp4
CL="plain ability attack strike three awaken awaken_p purgatory purgatory_p cross cross_p"
for c in $CL; do
	rm -rf $D/frames/$c
	timeout 600 "$G" --path . --fixed-fps 30 --audio-driver Dummy --write-movie $D/clips/$c.avi --script res://tools/cpu_clips.gd -- clip=$c frames=$D/frames/$c > scratch/stage13b/clip_$c.log 2>&1
	echo "$c exit $?" >> $X
	ffmpeg -y -loglevel error -i $D/clips/$c.avi -vf crop=442:960:49:0 -c:v libx264 -pix_fmt yuv420p -crf 18 $D/clips/$c.mp4 && rm -f $D/clips/$c.avi
	echo "$c mp4 $?" >> $X
done
mkdir -p $D/match3
timeout 1800 "$G" --path . --fixed-fps 30 --audio-driver Dummy --script res://tools/cpu_clips.gd -- clip=match frames=$D/match3 > scratch/stage13b/clip_match3.log 2>&1
echo "match exit $?" >> $X
rm -rf $D/sheets
bash scratch/stage13b/sheets.sh $CL
echo "sheets exit $?" >> $X
echo DONE >> $X

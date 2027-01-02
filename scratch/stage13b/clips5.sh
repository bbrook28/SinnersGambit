#!/usr/bin/env bash
# Stage 13b, fifth session: every clip but match on the iPhone (movie, frames), then the sheets. Exits in clips5_exits.txt.
cd "$(dirname "$0")/../.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=build/main_screen/stage13b
X=scratch/stage13b/clips5_exits.txt
: > $X
mkdir -p $D/clips $D/frames
CL="plain ability attack strike three awaken awaken_p purgatory purgatory_p cross cross_p"
for c in $CL; do
	rm -rf $D/frames/$c; rm -f $D/clips/$c.avi $D/clips/$c.mp4
	timeout 600 "$G" --path . --fixed-fps 30 --audio-driver Dummy --write-movie $D/clips/$c.avi --script res://tools/cpu_clips.gd -- clip=$c frames=$D/frames/$c > scratch/stage13b/clip_$c.log 2>&1
	echo "$c exit $? $(git --no-optional-locks rev-parse --short HEAD)" >> $X
	ffmpeg -y -loglevel error -i $D/clips/$c.avi -vf crop=442:960:49:0 -c:v libx264 -pix_fmt yuv420p -crf 18 $D/clips/$c.mp4 && rm -f $D/clips/$c.avi
	echo "$c mp4 $?" >> $X
done
rm -f $D/sheets/*.png $D/sheets/*.jpg
bash scratch/stage13b/sheets.sh $CL >> $X 2>&1
echo "sheets exit $?" >> $X
echo DONE >> $X

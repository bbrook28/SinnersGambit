#!/usr/bin/env bash
# The audit captures (tools/audit_shots.gd) on the four phone sizes, one after another.
# bash tools/audit_all.sh "<args>" <tag> <out>: args "" (at rest) or "bright=1 contrast=1"; out under build/ (default
# main_screen/stage7d). Then python tools/audit_sums.py <out> and python tools/audit_contrast.py <out>.
cd "$(dirname "$0")/.."
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
tag="${2:-rest}"
out="${3:-main_screen/stage7d}"
mkdir -p "build/$out/logs"
for d in iphone se iphone17 iphone_max; do
  "$G" --path . --audio-driver Dummy --script res://tools/audit_shots.gd -- device=$d out=$out $1 > build/$out/logs/audit_${tag}_$d.log 2>&1
  echo "$tag $d exit $?"
done

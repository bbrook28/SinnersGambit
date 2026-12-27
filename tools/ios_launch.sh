#!/usr/bin/env bash
# Two launch pictures, one upright and one sideways, where Godot's iOS export has room for one (Ben's card, 2026-12-27,
# "Two pictures (Recommended)"). Run by .github/workflows/ios.yml. Works in the exported Xcode project, not in the game.
#   bash tools/ios_launch.sh put <folder>    after the export; <folder> holds the exported "Launch Screen.storyboard"
#   bash tools/ios_launch.sh check <app>     after the archive; the built .app must hold both pictures
# Written for Godot 4.7.2's launch screen (one picture, SplashImage, four constraints). A Godot update that changes it
# stops the build here: compare the new one with ios_launch/Launch Screen.storyboard before changing the numbers below.
set -eu
cd "$(dirname "$0")/.."
fail() { echo "::error::ios_launch: $1"; exit 1; }
MINE="ios_launch/Launch Screen.storyboard"
SIDE="ios_launch/splash_side.png"
[ $# -eq 2 ] || fail "usage: ios_launch.sh put|check <path>"
case "$1" in
put)
	BOARD="$2/Launch Screen.storyboard"
	SETS="$2/Images.xcassets"
	[ -f "$BOARD" ] || fail "no Launch Screen.storyboard in $2"
	[ -f "$SETS/SplashImage.imageset/Contents.json" ] || fail "no SplashImage picture set in $SETS"
	[ "$(grep -c '<imageView ' "$BOARD")" = 1 ] || fail "Godot's launch screen no longer has one picture"
	[ "$(grep -c '<constraint ' "$BOARD")" = 4 ] || fail "Godot's launch screen no longer has four constraints"
	grep -q 'image="SplashImage"' "$BOARD" || fail "Godot's launch screen no longer shows SplashImage"
	# The export makes both files from the upright picture (assets/icons/splash.png).
	for F in splash@2x.png splash@3x.png; do
		[ -s "$SETS/SplashImage.imageset/$F" ] || fail "no $F in SplashImage.imageset"
	done
	cp "$MINE" "$BOARD"
	mkdir -p "$SETS/SplashSide.imageset"
	cp "$SIDE" "$SETS/SplashSide.imageset/splash_side.png"
	cat > "$SETS/SplashSide.imageset/Contents.json" <<-'EOF'
	{
	  "images" : [ { "idiom" : "universal", "filename" : "splash_side.png" } ],
	  "info" : { "version" : 1, "author" : "xcode" }
	}
	EOF
	cmp "$MINE" "$BOARD" || fail "the launch screen was not replaced"
	cmp "$SIDE" "$SETS/SplashSide.imageset/splash_side.png" || fail "the sideways picture was not copied"
	echo "Launch screen: two pictures put in $2"
	;;
check)
	[ -f "$2/Assets.car" ] || fail "no Assets.car in $2"
	[ -d "$2/Launch Screen.storyboardc" ] || fail "no compiled launch screen in $2"
	NAMES=$(xcrun assetutil --info "$2/Assets.car")
	for N in SplashImage SplashSide; do
		echo "$NAMES" | grep -q "\"Name\" : \"$N\"" || fail "the built app has no picture $N"
		grep -rqa "$N" "$2/Launch Screen.storyboardc" || fail "the built launch screen does not name $N"
	done
	echo "Launch screen: the built app has both pictures"
	;;
*) fail "usage: ios_launch.sh put|check <path>" ;;
esac

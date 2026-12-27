#!/usr/bin/env bash
# Three launch pictures (upright, sideways, and one for iPhones held sideways) where Godot's iOS export has room for one
# (Ben's cards, 2026-12-27, "Two pictures (Recommended)" and "iPhone-only picture (Recommended)"). Run by .github/workflows/ios.yml. Works in the exported Xcode project, not in the game.
#   bash tools/ios_launch.sh put <folder>    after the export; <folder> holds the exported "Launch Screen.storyboard"
#   bash tools/ios_launch.sh check <app>     after the archive; the built .app must hold all three pictures
# Written for Godot 4.7.2's launch screen (one picture, SplashImage, four constraints). A Godot update that changes it
# stops the build here: compare the new one with ios_launch/Launch Screen.storyboard before changing the numbers below.
set -eu
cd "$(dirname "$0")/.."
fail() { echo "::error::ios_launch: $1"; exit 1; }
MINE="ios_launch/Launch Screen.storyboard"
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
	cmp "$MINE" "$BOARD" || fail "the launch screen was not replaced"
	for P in SplashSide:splash_side.png SplashWide:splash_wide.png; do
		SET="$SETS/${P%%:*}.imageset"
		F="${P#*:}"
		mkdir -p "$SET"
		cp "ios_launch/$F" "$SET/$F"
		cat > "$SET/Contents.json" <<-EOF
		{
		  "images" : [ { "idiom" : "universal", "filename" : "$F" } ],
		  "info" : { "version" : 1, "author" : "xcode" }
		}
		EOF
		cmp "ios_launch/$F" "$SET/$F" || fail "$F was not copied"
	done
	echo "Launch screen: three pictures put in $2"
	;;
check)
	[ -f "$2/Assets.car" ] || fail "no Assets.car in $2"
	[ -d "$2/Launch Screen.storyboardc" ] || fail "no compiled launch screen in $2"
	NAMES=$(xcrun assetutil --info "$2/Assets.car")
	for N in SplashImage SplashSide SplashWide; do
		echo "$NAMES" | grep -q "\"Name\" : \"$N\"" || fail "the built app has no picture $N"
		grep -rqa "$N" "$2/Launch Screen.storyboardc" || fail "the built launch screen does not name $N"
	done
	echo "Launch screen: the built app has all three pictures"
	;;
*) fail "usage: ios_launch.sh put|check <path>" ;;
esac

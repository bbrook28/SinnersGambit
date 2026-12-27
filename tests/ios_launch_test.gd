## The two launch pictures of the iOS build (#128; Ben's card "Two pictures (Recommended)", 2026-12-27): the launch screen
## in ios_launch/ picks the upright or the sideways one by constraints that compare the screen's width with its height.
## This checks the file's constraints and what they work out to on each screen; it does not run iOS's own layout.
## godot --headless --path . --script res://tests/ios_launch_test.gd
extends SceneTree

const BOARD := "res://ios_launch/Launch Screen.storyboard"
const UPRIGHT := "res://assets/icons/splash.png"
const SIDEWAYS := "res://ios_launch/splash_side.png"
## Developers report a black launch screen when its pictures take more than 25 MB opened (4 bytes a pixel); not
## confirmed by Apple. Both count here, though one shows at a time.
const MOST_MB := 25.0
## Pixels, upright; each is checked turned as well. The last two are nearly square windows.
const SCREENS := {
	"iPhone": Vector2(1179, 2556), "folded Duo": Vector2(1398, 2034), "open Duo": Vector2(2007, 2853),
	"iPad": Vector2(1640, 2360), "window 4:5": Vector2(800, 1000), "window 1:1.06": Vector2(1000, 1060),
}
## What picks the picture: view.side relation other.side, times, priority ("" is required).
const PICK := [
	"PortraitSpacer.width lessThanOrEqual view.width x K ",
	"PortraitSpacer.width lessThanOrEqual view.height x K ",
	"PortraitSpacer.width equal view.width x K 250",
	"PortraitSpacer.width equal view.height x K 250",
	"LandscapeSpacer.width greaterThanOrEqual view.width x K ",
	"LandscapeSpacer.width greaterThanOrEqual view.height x K ",
	"LandscapeSpacer.width equal view.width x K 250",
	"LandscapeSpacer.width equal view.height x K 250",
	"PositionSpacer.width equal view.width x K ",
	"PositionSpacer.right equal view.left x 1 ",
	"PositionSpacer.left equal ContainerView.left x 1 ",
	"PortraitSpacer.left equal ContainerView.left x 1 ",
	"LandscapeSpacer.left equal ContainerView.left x 1 ",
	"PortraitSpacer.right equal SplashImage.left x 1 ",
	"LandscapeSpacer.right equal SplashSide.left x 1 ",
	"SplashImage.width equal view.width x 1 ",
	"SplashImage.height equal view.height x 1 ",
	"SplashSide.width equal view.width x 1 ",
	"SplashSide.height equal view.height x 1 ",
	"ContainerView.top equal view.top x 1 ",
	"ContainerView.bottom equal view.bottom x 1 ",
]

var passed := 0
var failed := 0


func _initialize() -> void:
	for t: String in ["test_constraints", "test_screens", "test_pictures", "test_workflow"]:
		if call(t) != true:
			ok(false, t + " did not finish")
	print("ios_launch_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func ok(good: bool, label: String) -> void:
	if good:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


## Every constraint of the launch screen between two views, as in PICK, with the number the spacers use in "x K" left as is.
func _constraints() -> Array[String]:
	var names := {}
	var out: Array[String] = []
	for pass_no in 2:                                     # the names first: a constraint may come before its view
		var x := XMLParser.new()
		if x.open(BOARD) != OK:
			return out
		while x.read() == OK:
			if x.get_node_type() != XMLParser.NODE_ELEMENT:
				continue
			var a := func(key: String, other := "") -> String:
				return x.get_named_attribute_value_safe(key) if x.has_attribute(key) else other
			if pass_no == 0 and x.get_node_name() in ["view", "imageView"]:
				names[a.call("id")] = a.call("image", a.call("userLabel", "view"))
			elif pass_no == 1 and x.get_node_name() == "constraint" and x.has_attribute("secondItem"):
				out.append("%s.%s %s %s.%s x %s %s" % [names.get(a.call("firstItem"), "?"), a.call("firstAttribute"),
						a.call("relation", "equal"), names.get(a.call("secondItem"), "?"), a.call("secondAttribute"),
						a.call("multiplier", "1"), a.call("priority")])
	return out


## The number the spacers multiply by, from the file; 0 if PositionSpacer has none.
func _times() -> float:
	for c in _constraints():
		if c.begins_with("PositionSpacer.width equal view.width x "):
			return float(c.get_slice(" x ", 1))
	return 0.0


func test_constraints() -> bool:
	var have := _constraints()
	var k := str(int(_times()))
	for c: String in PICK:
		ok(have.has(c.replace("x K", "x " + k)), "constraint: " + c.replace("x K", "x " + k))
	return true


func test_screens() -> bool:
	var k := _times()
	for n: String in SCREENS:
		for turned: bool in [false, true]:
			var s: Vector2 = SCREENS[n]
			if turned:
				s = Vector2(s.y, s.x)
			var up := k * minf(s.x, s.y) - k * s.x         # the left edge of each picture, as wide as the screen
			var side := k * maxf(s.x, s.y) - k * s.x
			var shown := up if not turned else side
			var other := side if not turned else up
			ok(is_zero_approx(shown) and absf(other) >= s.x,
					"%s %s: the right picture alone" % [n, "sideways" if turned else "upright"])
	return true


func test_pictures() -> bool:
	var mb := 0.0
	for p: String in [UPRIGHT, SIDEWAYS]:
		var i := Image.new()
		var err := i.load_png_from_buffer(FileAccess.get_file_as_bytes(p))
		ok(err == OK and (i.get_width() < i.get_height()) == (p == UPRIGHT), p.get_file() + " is the right way up")
		mb += i.get_width() * i.get_height() * 4 / 1e6
	ok(mb > 0.0 and mb < MOST_MB, "both pictures opened: %.1f MB, under %.0f" % [mb, MOST_MB])
	ok(FileAccess.file_exists("res://ios_launch/.gdignore"), "the sideways picture stays out of the game's data")
	ok(ProjectSettings.get_setting("application/boot_splash/image") == UPRIGHT, "the export takes the upright picture")
	return true


## The build puts the pictures in after the export and checks them before the upload.
func test_workflow() -> bool:
	var y := FileAccess.get_file_as_string("res://.github/workflows/ios.yml")
	var at := PackedInt32Array()
	for s: String in ["--export-release \"iOS\"", "tools/ios_launch.sh put build/ios/SinnersGambit", "xcodebuild archive",
			"tools/ios_launch.sh check", "xcodebuild -exportArchive"]:
		at.append(y.find(s))
	var sorted := at.duplicate()
	sorted.sort()
	ok(not at.has(-1) and at == sorted, "ios.yml: export, both pictures in, archive, check, upload, in that order")
	return true

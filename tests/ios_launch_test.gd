## The three launch pictures of the iOS build (#128, #130; Ben's cards "Two pictures (Recommended)" and "iPhone-only
## picture (Recommended)", 2026-12-27): the launch screen in ios_launch/ picks the upright one, the sideways one or the wide
## one for iPhones held sideways by constraints that compare the screen's width with its height.
## This checks the file's constraints and what they work out to on each screen; it does not run iOS's own layout.
## godot --headless --path . --script res://tests/ios_launch_test.gd
extends SceneTree

const BOARD := "res://ios_launch/Launch Screen.storyboard"
const UPRIGHT := "res://assets/icons/splash.png"
const SIDEWAYS := "res://ios_launch/splash_side.png"
const WIDE := "res://ios_launch/splash_wide.png"
## Developers report a black launch screen when its pictures take more than 25 MB opened (4 bytes a pixel); not
## confirmed by Apple. All three count here, though one shows at a time.
const MOST_MB := 25.0
## Pixels, upright; each is checked turned as well. The last two are nearly square windows. Only the iPhone, over twice as
## long as wide, gets the wide picture; 16:9 is the shape nearest to that which must not.
const SCREENS := {
	"iPhone": Vector2(1179, 2556), "folded Duo": Vector2(1398, 2034), "open Duo": Vector2(2007, 2853),
	"iPad": Vector2(1640, 2360), "iPad mini": Vector2(1488, 2266), "16:9": Vector2(750, 1334), "window 4:5": Vector2(800, 1000), "window 1:1.06": Vector2(1000, 1060),
}
## What picks the picture: view.side relation other.side, times (2K is twice K), priority ("" is required).
const PICK := [
	"PortraitSpacer.width lessThanOrEqual view.width x K ",
	"PortraitSpacer.width lessThanOrEqual view.height x K ",
	"PortraitSpacer.width equal view.width x K 250",
	"PortraitSpacer.width equal view.height x K 250",
	"LandscapeSpacer.width greaterThanOrEqual view.width x K ",
	"LandscapeSpacer.width greaterThanOrEqual view.height x K ",
	"LandscapeSpacer.width equal view.width x K 250",
	"LandscapeSpacer.width equal view.height x K 250",
	"WideSpacer.width greaterThanOrEqual view.width x K ",
	"WideSpacer.width greaterThanOrEqual view.height x 2K ",
	"WideSpacer.width equal view.width x K 250",
	"WideSpacer.width equal view.height x 2K 250",
	"WideSpacer.left equal ContainerView.left x 1 ",
	"WideSpacer.right equal SplashWide.left x 1 ",
	"SplashWide.width equal view.width x 1 ",
	"SplashWide.height equal view.height x 1 ",
	"SplashWide.top equal ContainerView.top x 1 ",
	"SplashWide.bottom equal ContainerView.bottom x 1 ",
	"SplashWide.right lessThanOrEqual ContainerView.right x 1 ",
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


## The launch screen's pictures in the order they are drawn: a later one covers an earlier one.
func _pictures() -> Array[String]:
	var out: Array[String] = []
	var x := XMLParser.new()
	if x.open(BOARD) == OK:
		while x.read() == OK:
			if x.get_node_type() == XMLParser.NODE_ELEMENT and x.get_node_name() == "imageView":
				out.append(x.get_named_attribute_value_safe("image"))
	return out


## The number the spacers multiply by, from the file; 0 if PositionSpacer has none.
func _times() -> float:
	for c in _constraints():
		if c.begins_with("PositionSpacer.width equal view.width x "):
			return float(c.get_slice(" x ", 1))
	return 0.0


func test_constraints() -> bool:
	var have := _constraints()
	var k := int(_times())
	for c: String in PICK:
		var want := c.replace("x 2K", "x %d" % (2 * k)).replace("x K", "x %d" % k)
		ok(have.has(want), "constraint: " + want)
	return true


func test_screens() -> bool:
	var k := _times()
	var order := _pictures()
	var sorted := order.duplicate()
	sorted.sort()
	ok(sorted == ["SplashImage", "SplashSide", "SplashWide"], "three pictures, one of each: %s" % [order])
	for n: String in SCREENS:
		for turned: bool in [false, true]:
			var s: Vector2 = SCREENS[n]
			if turned:
				s = Vector2(s.y, s.x)
			var left := {                                 # each picture's left edge; each is as wide as the screen
				"SplashImage": k * minf(s.x, s.y) - k * s.x,
				"SplashSide": k * maxf(s.x, s.y) - k * s.x,
				"SplashWide": k * maxf(s.x, 2 * s.y) - k * s.x,
			}
			var want := "SplashImage" if not turned else ("SplashWide" if n == "iPhone" else "SplashSide")
			var top := ""
			var clean := true                             # each picture fills the screen or is wholly off it
			for p: String in order:
				if is_zero_approx(left.get(p, 0.0)):
					top = p
				elif absf(left[p]) < s.x:
					clean = false
			ok(clean and top == want, "%s %s: %s on top" % [n, "sideways" if turned else "upright", want])
	return true


func test_pictures() -> bool:
	var mb := 0.0
	for p: String in [UPRIGHT, SIDEWAYS, WIDE]:
		var i := Image.new()
		var err := i.load_png_from_buffer(FileAccess.get_file_as_bytes(p))
		ok(err == OK and (i.get_width() < i.get_height()) == (p == UPRIGHT), p.get_file() + " is the right way up")
		ok(err == OK and (i.get_width() > 2 * i.get_height()) == (p == WIDE), p.get_file() + " has its screens' shape")
		mb += i.get_width() * i.get_height() * 4 / 1e6
	ok(mb > 0.0 and mb < MOST_MB, "all three pictures opened: %.1f MB, under %.0f" % [mb, MOST_MB])
	ok(FileAccess.file_exists("res://ios_launch/.gdignore"), "the sideways pictures stay out of the game's data")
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
	ok(not at.has(-1) and at == sorted, "ios.yml: export, all pictures in, archive, check, upload, in that order")
	return true

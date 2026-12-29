## How the game opens (ui/main.gd): the studio logo, then the main menu. The menu stands still under the logo and its own
## opening plays afterward from its start; no touch reaches it before; a tap skips the logo once it has been shown to its
## end on this phone; with Reduce Motion a still logo; the iOS launch picture is plain black.
extends SceneTree

const Main = preload("res://ui/main.tscn")
const TableScreen = preload("res://ui/table_screen.gd")
const MatchSave = preload("res://ui/match_save.gd")
const Practice = preload("res://ui/practice.gd")
const SETTINGS := "user://opening_test_settings.cfg"
const STEP := 1.0 / 60.0

var _fails := 0
var m: Control


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func _initialize() -> void:
	await process_frame   # nodes added before the first frame are not ready yet
	TableScreen.settings_path = SETTINGS
	MatchSave.path = "user://opening_test_match.json"
	Practice.practice_path = "user://opening_test_practice.json"
	_forget()
	await _nothing_over_it()
	await _first_launch()
	await _closed_half_way()
	await _later_launch()
	await _reduced()
	_launch_picture()
	_forget()
	quit(1 if _fails > 0 else 0)


func _forget() -> void:
	if FileAccess.file_exists(SETTINGS):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS))


## The app started: the game's first scene, with motion on (headless turns it off), its logo stepped by hand.
func _launch(motion := true) -> void:
	if m != null:
		m.queue_free()
		await process_frame
	m = Main.instantiate()
	root.add_child(m)
	m.logo.set_process(false)
	if motion:
		m.table.room.enter_at = -2.0   # not shown yet, as on a phone
		m.table.animate = true
		m.table._room_sync()
	for i in 3:
		await process_frame


func _play(sec: float) -> void:
	for i in roundi(sec / STEP):
		if m.logo == null:
			return
		m.logo._process(STEP)


func _waiting() -> bool:
	var r = m.table.room
	return r.clock == 0.0 and r.enter_at == 0.0 and r.running and m.table.main_menu.visible


## One touch as a phone sends it: the screen touch, then the mouse press the engine makes of it.
func _touch(down: bool, at: Vector2) -> void:
	var t := InputEventScreenTouch.new()
	t.position = at
	t.pressed = down
	root.push_input(t, true)
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_LEFT
	b.position = at
	b.global_position = at
	b.pressed = down
	root.push_input(b, true)


func _play_at() -> Vector2:
	var b: Control = m.table.btn["play"]
	return b.get_global_rect().get_center()


## The menu's opening starts at its start and moves on by itself.
func _menu_opens(who: String) -> void:
	check("%s: the menu's clock is at 0 and its opening not begun as the logo ends" % who, _waiting())
	check("%s: the logo is gone, the menu runs" % who, m.logo == null and m.table.can_process())
	for i in 4:
		await process_frame
	check("%s: the menu's opening plays" % who, m.table.room.clock > 0.0 and m.table.room.entering())


## With motion on, as on a phone (headless turns it off as the screen is made): building the menu starts no page change,
## whose black would lie over the logo, held there with the menu.
func _nothing_over_it() -> void:
	var t := TableScreen.new()
	t.animate = true
	t.menu_first = true
	t.frame_from = func(): return Image.create(8, 8, false, Image.FORMAT_RGB8)   # headless draws no last frame
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(t)
	await process_frame
	check("the menu is built with motion on and nothing lies over the screen", t.animate and t.main_menu.visible and not t.change_dark \
			and (t.change_layer == null or not (t.change_cover.visible or t.change_pic.visible)))
	t.queue_free()
	await process_frame


func _first_launch() -> void:
	await _launch()
	check("first launch: the logo is up, moving, over a menu that waits", m.logo != null and not m.logo.still and not m.logo.may_skip and _waiting() and not m.table.can_process())
	check("nothing timed is running while the menu waits", get_processed_tweens().is_empty())
	_play(1.0)
	_touch(true, _play_at())
	_touch(false, _play_at())
	_play(1.0)
	check("first launch: a tap does not skip it, nor reach the menu", m.logo != null and m.logo.skip_at < 0.0 and _waiting())
	var left: float = m.logo.length() - m.logo.clock
	_play(left - 0.1)
	check("first launch: still up just before its end", m.logo != null)
	_play(0.2)
	await _menu_opens("first launch")
	check("first launch: from now on it can be skipped", m._logo_seen())


func _closed_half_way() -> void:
	_forget()
	await _launch()
	_play(3.0)
	await _launch()
	check("closed half way: it still counts as not shown", not m.logo.may_skip)
	_play(6.0)


func _later_launch() -> void:
	await _launch()
	check("later launch: a tap may skip", m.logo.may_skip)
	_play(1.0)
	var at := _play_at()
	_touch(true, at)
	_play(1.0)
	check("later launch: the finger still down, the menu waits", m.logo != null and _waiting() and m.logo.light() == 0.0)
	_touch(false, at)
	check("later launch: that tap pressed nothing", _waiting() and not m.table.picking and not m.table.confirm_card.visible)
	_play(0.05)
	await _menu_opens("skipped")
	# a release that never comes (a call, the app switcher) must not leave the screen black
	await _launch()
	_play(1.0)
	_touch(true, at)
	m.logo.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_play(0.5)
	check("a tap cut off by leaving the app: the menu still comes", m.logo == null)


func _reduced() -> void:
	_forget()
	TableScreen.fake_reduce = true
	await _launch(false)
	check("Reduce Motion: the still logo", m.logo.still and is_equal_approx(m.logo.length(), 1.8))
	_play(0.9)
	var a: Array = m.logo.pieces.map(func(p): return m.logo.where(p))
	var light: float = m.logo.light()
	_play(0.3)
	check("Reduce Motion: it stands still, fully lit, with no hand on it", light == 1.0 and a == m.logo.pieces.map(func(p): return m.logo.where(p)) \
			and range(a.size()).filter(func(i): return a[i] == null).map(func(i): return m.logo.pieces[i].name) == ["hand_left", "hand_right", "forearm", "last_hand"])
	_play(1.0)
	check("Reduce Motion: then the menu", m.logo == null and m.table.can_process())
	TableScreen.fake_reduce = false


## Godot's iOS export takes the picture project.godot names as the launch screen; with none it would show Godot's own logo.
func _launch_picture() -> void:
	var path: String = ProjectSettings.get_setting("application/boot_splash/image")
	var i := Image.new()
	var err := i.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	check("the launch picture %s can be read" % path, err == OK)
	if err != OK:
		return
	i.convert(Image.FORMAT_RGB8)
	check("the launch picture is plain black", i.get_data().count(0) == i.get_data().size())
	check("behind it is black too", ProjectSettings.get_setting("application/boot_splash/bg_color") == Color.BLACK)
	var c := ConfigFile.new()
	c.load("res://export_presets.cfg")
	check("the iOS launch screen's own color is black", c.get_value("preset.1.options", "storyboard/use_custom_bg_color", false) and c.get_value("preset.1.options", "storyboard/custom_bg_color") == Color.BLACK)
	var y := FileAccess.get_file_as_string("res://.github/workflows/ios.yml")
	check("the iOS build puts in no other launch picture", y.contains("--export-release \"iOS\"") and not y.contains("ios_launch"))

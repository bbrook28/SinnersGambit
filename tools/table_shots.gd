## Screenshots of the step 1 table at phone size, for Ben: the states of the 0.28.0 layout pass (docs/layout-ref), the
## Test notes card, the main menu, the Sin picker and an armed ability's targets.
## Needs a window (not --headless):
## godot --path . --audio-driver Dummy --script res://tools/table_shots.gd   ->  build/table_shots/*.png, each 1080 x 2340
## Every picture is drawn in an off-screen viewport at the asked pixels, not taken from the window: Windows clamps a
## window to the monitor (a 1080 x 2340 window on a 2160-high monitor came out 1080 x 2124), and a script cannot read
## the engine's --resolution. So the size is this tool's own argument: add  -- size=1080x1920 dir=table_shots_1920
## for a 375x667-shaped screen (--resolution changes the window only, never the pictures).
## 06 is the turn of 01 on the smallest supported device (the smallest of TableScreen.SUPPORTED by its points in
## TableScreen.DEVICES) at DEVICE_SCALE pixels a point, with that device's safe area kept clear (Ben, 2026-12-01).
## The real window art is on (TableScreen.real_art); the flat slots with the Sins' names: add  -- flat=1
## An iPhone's safe area faked, the unsafe zones in red (TableScreen.fake_safe): add  -- safe=1  (and dir=table_shots_safe)
## Every table state on one device, at its own pixels and with its safe area kept clear: add  -- device=iphone  (a name in
## TableScreen.DEVICES; 06, the turn on the smallest supported device, is then left out).
## A layout proposal (Stage 3, build/main_screen/space_audit.md): add  -- screen=res://scratch/stage3/variant.gd variant=dice
## (screen= is a script that extends ui/table_screen.gd; variant= is set on it). Scratch, for Ben to choose from.
## 16 and 17 are the turn after a roll at 2 and 3 players, 18 Strike's choice card on the table (Stage 4).
## The run fails (exit 1) on a button that is not there, a picture of the wrong size, or two pictures that are the same.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
const DEVICE_SCALE := 3   # pixels a point of the phones in TableScreen.SUPPORTED (an iPhone's 393 x 852 pt screen is 1179 x 2556)

var vp: SubViewport        # the phone's screen: every picture is this viewport's, at exactly its size
var h
var want := Vector2i(1080, 2340)   # -- size=WxH: the pixels of every picture but the device's own (06)
var failed := false        # a tap or a picture went wrong: nothing more is made and the run ends with exit 1
var seen := {}             # a picture's sha256 -> its name: two pictures alike fail the run
var dir := "table_shots"   # build/<dir>
var flat := false          # -- flat=1: the slots without the window art
var all_device := ""       # -- device=NAME: every state on this device (TableScreen.DEVICES), not at want's pixels
var screen_script = TableScreen   # -- screen=res://...: a script that extends ui/table_screen.gd (a layout proposal)
var variant := ""          # -- variant=NAME: set on the screen= script
var keep_awaken := false   # -- awaken=1: keep the awakening's card in the pictures (Stage 10e, Ben's card "Skip by default":
                           # a shot clears it unless asked; a shot can also set this before it and back after)


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()   # past the script every die shows 4


func _initialize() -> void:
	TableScreen.still = true   # each shot is the screen at rest, not part way through a transition
	for a in OS.get_cmdline_user_args():
		if a.begins_with("dir="):
			dir = a.substr(4)
		if a == "awaken=1":
			keep_awaken = true
		if a == "flat=1":
			flat = true
		if a.begins_with("device="):
			all_device = a.substr(7)
			if not TableScreen.DEVICES.has(all_device):
				printerr("FAILED: device= wants one of ", TableScreen.DEVICES.keys(), "; got: ", a)
				quit(1)
				return
		if a.begins_with("screen="):
			screen_script = load(a.substr(7))
			if screen_script == null:
				printerr("FAILED: screen= does not load: ", a)
				quit(1)
				return
		if a.begins_with("variant="):
			variant = a.substr(8)
		if a == "safe=1":
			TableScreen.fake_safe = true
		if a.begins_with("size="):
			var wh := a.substr(5).split("x")
			if wh.size() != 2 or int(wh[0]) <= 0 or int(wh[1]) <= 0:
				printerr("FAILED: size= wants WxH in pixels, as in size=1080x2340; got: ", a)
				quit(1)
				return
			want = Vector2i(int(wh[0]), int(wh[1]))
	TableScreen.real_art = not flat
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	if true:   # every state
		for f in DirAccess.get_files_at("res://build/" + dir):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("res://build/%s/%s" % [dir, f]))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()   # the phone's picture, fitted into the window, for whoever watches the run
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	print("pictures at ", want, " (size=WxH changes it)")
	await _turn_after_roll("01_turn_after_roll")
	if true:   # every state
		await _before_roll()
		await _final_round()
		await _purgatory()
		await _nine_dice()
		if all_device == "":   # with device= every state is already on one device: 06 would be 01 again
			await _turn_after_roll("06_turn_smallest_supported_device", _smallest_supported())
		await _charm()
	await _result()
	if true:   # every state
		await _pass()
		await _confirm()
		await _notes()
		await _pick()
		await _targets()
		await _players(2, "16_two_players")
		await _players(3, "17_three_players")
		await _strike_card()
	quit(1 if failed else 0)


## The supported device with the fewest points (width, then height): read from the game's own lists, not picked here.
func _smallest_supported() -> String:
	var best := ""
	for name in TableScreen.SUPPORTED:
		var d: Dictionary = TableScreen.DEVICES[name]
		if best == "" or d.w < TableScreen.DEVICES[best].w or (d.w == TableScreen.DEVICES[best].w and d.h < TableScreen.DEVICES[best].h):
			best = name
	return best


## A new screen in the phone's viewport, as the app opens it. device: one of TableScreen.DEVICES, drawn at its own
## pixels with its safe area kept clear (the red bars over the unsafe zones are hidden: the picture as the phone shows
## it); "": want's pixels with no safe area (or safe=1's). menu: it opens on the main menu, as the app does.
func _screen(sins: Array = [], device := "", menu := false) -> void:
	if h != null:
		h.get_parent().queue_free()
		await process_frame
	if device == "" and all_device != "":
		device = all_device   # every picture, the main menu, Test notes and the Sin pick too (Stage 7e, audit 0.5)
	TableScreen.fake_device = device
	var px := want
	if device != "":
		var d: Dictionary = TableScreen.DEVICES[device]
		px = Vector2i(roundi(d.w * DEVICE_SCALE), roundi(d.h * DEVICE_SCALE))
		print("device ", device, ": ", d.w, " x ", d.h, " pt, safe area top ", d.t, " bottom ", d.b, " pt, at ", px)
	vp.size = px
	var frame := Control.new()
	frame.size = Vector2(px)
	vp.add_child(frame)
	h = screen_script.new()
	if variant != "":
		h.variant = variant
	h.rng = Faces.new([])
	h.sins = sins
	if sins.size() >= 2:
		h.seats = sins.size()   # 2, 3 or 4 players: as many as the Sins given (Stage 4: the 2- and 3-player layouts)
	h.menu_first = menu
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.add_child(h)
	await process_frame
	if device != "" and h.safe_bars != null:
		h.safe_bars.visible = false


## A table: Wrath, Lust, Gluttony, Pride, on the mock's scores and last rolls; Player 1 to play, the phone in hand.
func _table(faces: Array, sins := ["wrath", "lust", "gluttony", "pride"], device := "") -> void:
	await _screen(sins, device)
	tap("deal")
	if failed:
		return
	var pts := [780, 830, 610, 640]
	var rolls := [[], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
	h.s.round_number = 4
	h.s.rng = Faces.new(faces)
	h._refresh()


func _turn_after_roll(name: String, device := "") -> void:
	await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"], device)
	# 740 before the roll, so every number in the picture is the game's own: 4, 5, 1 scores +90 (830), the die bought
	# costs 50 (780). Until Stage 7d the points were set to 780 by hand after the buy, and the line under the score
	# read 710 -> 780 beside +90, which the game never shows.
	_points(0, 740)
	tap("ready")
	tap("roll")
	tap("buy")
	await _shot(name)


func _before_roll() -> void:
	await _table([])
	tap("ready")
	await _shot("02_before_roll")


func _final_round() -> void:
	await _table([4, 5, 1])
	_points(0, 690)
	_points(1, 1040)
	h.s.seats[1].last_roll = [5, 6, 6]
	_points(2, 905)
	_points(3, 870)
	h.s.round_number = 9
	h._refresh()
	tap("ready")
	tap("roll")
	await _shot("03_final_round")


func _purgatory() -> void:
	await _table([])
	_points(0, 470)
	h.s.seats[0].purgatory = true
	h.s.seats[2].purgatory = true
	h._refresh()
	tap("ready")
	await _shot("04_purgatory")


func _nine_dice() -> void:
	await _table([4, 5, 6, 6, 2, 1, 3, 5, 4])
	h.s.seats[0].dice = 9
	_points(0, 470)
	h.s.seats[1].last_roll = [2, 2, 6, 1, 5, 5, 3, 4, 6]
	h.s.seats[1].dice = 9
	tap("ready")
	tap("roll")
	await _shot("05_nine_dice")


## Charm (Stage 11d1; it replaced Entangling Allure and its secret pick): armed, then the die lent.
func _charm() -> void:
	await _table([4, 4, 4], ["lust", "pride", "gluttony", "envy"])
	h.s.seats[1].last_roll = [6, 5, 4]
	h.s.seats[2].last_roll = [3, 2, 1]
	h.s.seats[3].last_roll = [1, 1, 2]
	h._refresh()
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("charm")
	await _shot("07_charm_armed")
	tap("target2")
	await _shot("08_charm_result")


func _result() -> void:
	await _table([4, 1, 1])
	_points(0, 690)
	_points(1, 880)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_points")
	await _shot("09_result_on_window")


func _pass() -> void:
	await _table([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	await _shot("10_pass_the_phone")


func _confirm() -> void:
	await _table([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("menu")
	tap("menu_restart")
	await _shot("11_confirm")



## 0.28.1: the Test notes card, open over the main menu (the only place with its button since the Phase B layout:
## the pass page has none), then the main menu itself, as the app opens on it.
func _notes() -> void:
	await _screen([], "", true)
	tap("settings")   # Stage 12i: Test notes is a row of the Settings sheet
	tap("set_notes")
	await _shot("12_test_notes")
	tap("notes_close")
	tap("settings_done")
	await _shot("13_main_menu")



## 0.29.0: Sin selection's picker, with Greed already taken (the second player picks).
func _pick() -> void:
	await _screen()
	tap("pick")
	h._on_pick("greed")
	tap("take")
	h._on_pick("lust")
	await _shot("14_pick_sins")


## 0.29.0, on the windows in 0.30.0: Voracious Bite armed: Player 2 on 6 dice a target, Player 3 off (not the same target twice running).
func _targets() -> void:
	await _table([4, 5, 1], ["gluttony", "lust", "wrath", "pride"])
	h.s.seats[1].dice = 6
	h.s.seats[1].last_roll = [6, 5, 4, 2, 2, 1]
	h.s.seats[0].last_target["bite"] = 2
	tap("ready")
	tap("roll")
	tap("bite")
	await _shot("15_target_picker")

## Stage 4: the turn after a roll at 2 or 3 players, whose window zone and table differ from 4 players' (layout B).
func _players(n: int, name: String) -> void:
	await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"].slice(0, n))
	tap("ready")
	tap("roll")
	await _shot(name)


## Stage 4: Strike's choice card on the table, the target's two buttons in the band (layout B makes them taller).
func _strike_card() -> void:
	await _table([4, 1, 1])
	_points(0, 690)
	_points(1, 880)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	await _shot("18_strike_choice_card")


## A seat's points set by hand, for a state a short script cannot play its way to. Only before the roll (Stage 7d):
## from the roll on, every number on screen must be the game's own sum (the dice, +N, the line under it, the plates),
## so a hand-set there fails the run.
func _points(seat: int, n: int) -> void:
	if failed:
		return
	if h.s.phase != Rules.FATE:
		_fail("points set by hand after the roll (seat %d to %d, phase %s): set them before the roll" % [seat, n, h.s.phase])
		return
	h.s.seats[seat].points = n


func tap(key: String, keep_result := false) -> void:
	if failed:
		return
	if not h.btn.has(key) or h.btn[key].disabled:
		_fail("no button to tap: %s (on screen: %s)" % [key, str(h.btn.keys())])
		return
	h.btn[key].pressed.emit()


## Something is not as this tool expects: say so, make nothing more, and end the run with exit 1.
func _fail(why: String) -> void:
	if not failed:
		printerr("FAILED: ", why)
	failed = true
	quit(1)


## The awakening's card (Stage 11d3) taken away as a player's tap would, unless keep_awaken: the shot is the turn under it
## (Ben's card after 11d3c, "Skip by default"). The game itself is unchanged.
func _clear_awaken() -> void:
	if keep_awaken or h == null:
		return
	for i in 4:
		if not h.btn.has("awaken_ok") or not is_instance_valid(h.btn.awaken_ok):
			return
		h.btn.awaken_ok.pressed.emit()


func _shot(name: String) -> void:
	if failed:
		return
	_clear_awaken()
	for i in 6:
		await process_frame
	var img := vp.get_texture().get_image()
	if img.get_size() != vp.size:
		_fail("%s is %s, not the %s asked for" % [name, str(img.get_size()), str(vp.size)])
		return
	var path := "res://build/%s/%s.png" % [dir, name]
	img.save_png(ProjectSettings.globalize_path(path))
	var sum := FileAccess.get_sha256(path)
	if seen.has(sum):
		_fail("%s is the same picture as %s" % [name, seen[sum]])
		return
	seen[sum] = name
	print("shot ", path, " ", img.get_size())

## Screenshots of the step 1 table at phone size, for Ben: the eleven states of the 0.28.0 layout pass (docs/layout-ref).
## Needs a window (not --headless):
## godot --path . --resolution 1080x2340 --script res://tools/table_shots.gd   ->  build/table_shots/*.png
## A 375x667-shaped screen: --resolution 1080x1920 and add  -- dir=table_shots_1920
## The real window art is on (TableScreen.real_art); the flat slots with the Sins' names: add  -- flat=1
## An iPhone's safe area faked, the unsafe zones in red (TableScreen.fake_safe): add  -- safe=1  (and dir=table_shots_safe)
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

var h
var dir := "table_shots"   # build/<dir>
var flat := false          # -- flat=1: the slots without the window art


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
		if a == "flat=1":
			flat = true
		if a == "safe=1":
			TableScreen.fake_safe = true
	TableScreen.real_art = not flat
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	if true:   # every state
		for f in DirAccess.get_files_at("res://build/" + dir):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("res://build/%s/%s" % [dir, f]))
	await _turn_after_roll("01_turn_after_roll")
	if true:   # every state
		await _before_roll()
		await _final_round()
		await _purgatory()
		await _nine_dice()
		await _turn_after_roll("06_small_screen_turn")
		await _allure()
	await _result()
	if true:   # every state
		await _pass()
		await _confirm()
		await _notes()
		await _pick()
		await _targets()
	quit(0)


## A table: Wrath, Lust, Gluttony, Pride, on the mock's scores and last rolls; Player 1 to play, the phone in hand.
func _table(faces: Array, sins := ["wrath", "lust", "gluttony", "pride"]) -> void:
	if h != null:
		h.queue_free()
		await process_frame
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.sins = sins
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(h)
	await process_frame
	tap("deal")
	var pts := [780, 830, 610, 640]
	var rolls := [[], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in 4:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
	h.s.round_number = 4
	h.s.rng = Faces.new(faces)
	h._refresh()


func _turn_after_roll(name: String) -> void:
	await _table([4, 5, 1])
	h.s.seats[0].points = 710
	tap("ready")
	tap("roll")
	tap("buy")
	h.s.seats[0].points = 780
	h._refresh()
	await _shot(name)


func _before_roll() -> void:
	await _table([])
	tap("ready")
	await _shot("02_before_roll")


func _final_round() -> void:
	await _table([4, 5, 1])
	h.s.seats[0].points = 690
	h.s.seats[1].points = 1040
	h.s.seats[1].last_roll = [5, 6, 6]
	h.s.seats[2].points = 905
	h.s.seats[3].points = 870
	h.s.round_number = 9
	h._refresh()
	tap("ready")
	tap("roll")
	await _shot("03_final_round")


func _purgatory() -> void:
	await _table([])
	h.s.seats[0].points = 470
	h.s.seats[0].purgatory = true
	h.s.seats[2].purgatory = true
	h._refresh()
	tap("ready")
	await _shot("04_purgatory")


func _nine_dice() -> void:
	await _table([4, 5, 6, 6, 2, 1, 3, 5, 4])
	h.s.seats[0].dice = 9
	h.s.seats[0].points = 470
	h.s.seats[1].last_roll = [2, 2, 6, 1, 5, 5, 3, 4, 6]
	h.s.seats[1].dice = 9
	tap("ready")
	tap("roll")
	await _shot("05_nine_dice")


func _allure() -> void:
	await _table([4, 4, 4], ["lust", "pride", "gluttony", "envy"])
	h.s.seats[1].last_roll = [6, 5, 4]
	h.s.seats[2].last_roll = [3, 2, 1]
	h.s.seats[3].last_roll = [1, 1, 2]
	h._refresh()
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("allure")
	tap("target2")
	await _shot("07_allure_pick_players")
	tap("target3")
	tap("use")
	tap("ready")
	tap("d2_1")
	await _shot("08_secret_pick")


func _result() -> void:
	await _table([4, 1, 1])
	h.s.seats[0].points = 690
	h.s.seats[1].points = 880
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_points", true)
	await _shot("09_result_card")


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



## 0.28.1: the Test notes card, open over the pass page.
func _notes() -> void:
	await _table([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	tap("notes")
	await _shot("12_test_notes")
	tap("notes_close")
	h.main_menu.visible = true
	h._refresh()
	await _shot("13_main_menu")



## 0.29.0: Sin selection's picker, with Greed already taken (the second player picks).
func _pick() -> void:
	if h != null:
		h.queue_free()
		await process_frame
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(h)
	await process_frame
	tap("pick")
	tap("pick_greed")
	await _shot("14_pick_sins")


## 0.29.0: the target picker (Voracious Bite): Player 2 on 6 dice, Player 3 off (not the same target twice running).
func _targets() -> void:
	await _table([4, 5, 1], ["gluttony", "lust", "wrath", "pride"])
	h.s.seats[1].dice = 6
	h.s.seats[1].last_roll = [6, 5, 4, 2, 2, 1]
	h.s.seats[0].last_target["bite"] = 2
	tap("ready")
	tap("roll")
	tap("bite")
	await _shot("15_target_picker")

func tap(key: String, keep_result := false) -> void:
	if not h.btn.has(key) or h.btn[key].disabled:
		printerr("no button to tap: ", key, " (on screen: ", h.btn.keys(), ")")
		quit(1)
		return
	h.btn[key].pressed.emit()
	if not keep_result and key != "result_ok" and h.result_card.visible:
		h.btn["result_ok"].pressed.emit()


func _shot(name: String) -> void:
	for i in 6:
		await process_frame
	var img := root.get_texture().get_image()
	var path := "res://build/%s/%s.png" % [dir, name]
	img.save_png(ProjectSettings.globalize_path(path))
	print("shot ", path, " ", img.get_size())

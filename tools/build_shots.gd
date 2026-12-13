## Screenshots of the 0.30.0 layout (docs/layout-mock as built), with an iPhone's safe area faked and drawn red.
## Needs a window (not --headless):
## xvfb-run -a godot --path . --resolution 1080x2340 --rendering-driver opengl3 --script res://tools/build_shots.gd
##   ->  build/build_shots/*.png  (then the contact sheet: python3 tools/contact_sheet.py)
## The table is the mock's: round 4, Player 1 Gluttony, 2 Lust, 3 Wrath, 4 Pride (Superiority armed).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

var h
var dir := "build_shots"


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.fake_safe = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	for f in DirAccess.get_files_at("res://build/" + dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("res://build/%s/%s" % [dir, f]))
	# 1-3: Gluttony's turn, Bite armed, Bite fired on Player 2
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("01_turn")
	tap("bite")
	await _shot("02_bite_armed")
	tap("target1")
	await _shot("03_bite_result")
	# 4: the same turn with Feast instead
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	await _shot("04_feast_result")
	# 5: Wrath strikes Player 2, who chooses on their window
	await _table(2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	await _shot("05_strike_choice")
	# 6: round 5, Wrath rolls with Player 2's die
	await _table(2, [6, 4, 2, 5], func():
		h.s.round_number = 5
		h.s.seats[1].dice = 2
		h.s.seats[1].last_roll = [4, 1]
		h.s.seats[2].dice = 4
		h.s.seats[2].held = 1
		h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false}))
	tap("ready")
	tap("roll")
	await _shot("06_loan")
	# 7-8: Pride before the roll with Hubris armed; then Purgatory
	await _table(3, [1, 3, 2, 2, 1], func():
		h.s.seats[2].last_roll = [6, 6, 5]
		h.s.seats[2].last_score = 170
		h.s.seats[2].points = 730)
	tap("ready")
	tap("hubris")
	await _shot("07_hubris_armed")
	tap("hubris")
	tap("roll")
	await _shot("08_purgatory")
	# 9: Wrath's Spark on Gluttony's turn, armed
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("spark_out")
	await _shot("09_spark_out_of_turn")
	# 10: the Sin pick screen, Envy tapped (Greed taken)
	await _fresh()
	tap("pick")
	h._on_pick("greed")
	tap("take")
	h._on_pick("envy")
	await _shot("10_pick_envy")
	# 11: the title
	await _fresh()
	h.main_menu.visible = true
	h._refresh()
	await _shot("11_title")
	quit(0)


## The mock's table: points 630, 830, 610, 640 and their last rolls, round 4; seat to play with these dice to come.
func _table(seat: int, faces: Array, more := Callable()) -> void:
	await _fresh()
	h.sins = ["gluttony", "lust", "wrath", "pride"]
	h.new_match(h.sins.duplicate(), false)
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	var dice := [5, 3, 3, 5]
	for i in 4:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = dice[i]
	h.s.seats[3].armed = true
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()


func _fresh() -> void:
	if h != null:
		h.queue_free()
		await process_frame
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(h)
	await process_frame


func tap(key: String) -> void:
	if not h.btn.has(key) or h.btn[key].disabled:
		printerr("no button to tap: ", key, " (on screen: ", h.btn.keys(), ")")
		return
	h.btn[key].pressed.emit()


func _shot(name: String) -> void:
	for i in 6:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://build/%s/%s.png" % [dir, name]))
	print("shot ", name)

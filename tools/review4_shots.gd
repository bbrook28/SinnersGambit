## 0.30.0 review round 4: the re-shot screens, debug insets on (the iPhone's safe area faked and drawn red).
## Needs a window (not --headless):
## xvfb-run -a godot --path . --resolution 1080x2340 --rendering-driver opengl3 --script res://tools/review4_shots.gd
##   ->  build/review4_shots/*.png (393 wide); the 375-wide screens: --resolution 1080x1920 and add  -- se=1
## The table is the mock's: round 4, Player 1 Gluttony, 2 Lust, 3 Wrath, 4 Pride (Superiority armed).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

var h
var dir := "review4_shots"


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.fake_safe = true
	var se := OS.get_cmdline_user_args().has("se=1")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	if se:
		await _table(0, [6, 5, 4, 2, 1])
		tap("ready")
		tap("roll")
		tap("bite")
		await _shot("02b_bite_armed_375")
		await _grasp("39_grasp_two_to_copy_375")
		quit(0)
		return
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("bite")
	await _shot("02_bite_armed")
	await _table(2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	await _shot("05_strike_choice")
	await _table(1, [6, 4, 2])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("spark_out")
	await _shot("12_spark_armed_out_of_turn")
	await _grasp("15_grasp_two_to_copy")
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("feast")
	await _shot("27_feast_confirm")
	await _seated(["envy", "lust", "wrath", "pride"], 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("glance")
	await _shot("29_glance_armed")
	await _seated(["gluttony", "lust", "wrath", "pride"], 1, [1, 4, 2])
	tap("ready")
	tap("roll")
	tap("whisper")
	await _shot("30_whisper_armed")
	await _seated(["gluttony", "lust", "sloth", "pride"], 2, [6, 4, 2])
	tap("ready")
	tap("roll")
	tap("aura")
	await _shot("31_aura_armed")
	await _seated(["lust", "pride", "gluttony", "envy"], 0, [4, 4, 4], func():
		h.s.seats[1].last_roll = [6, 4, 2]
		h.s.seats[2].last_roll = [4, 3, 1])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("allure")
	tap("target1")
	await _shot("33_allure_first_step")
	tap("target2")
	tap("ready")
	tap("d1_1")
	tap("lock")
	tap("ready")
	tap("d2_0")
	tap("lock")
	tap("ready")
	tap("target1")   # both picked a 4: Lust takes Player 2's, which arrives next turn
	await _shot("34_allure_result")
	quit(0)


## Jealous Grasp with two to copy: Feast and Spark used since Envy's last turn.
func _grasp(name: String) -> void:
	await _seated(["envy", "gluttony", "wrath", "pride"], 0, [6, 5, 4, 2, 1], func():
		h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
		h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
	tap("ready")
	tap("roll")
	tap("grasp")
	await _shot(name)


## A table of 2 or 3 players, round 4.
func _sized(sins: Array, faces: Array) -> void:
	await _fresh()
	h.seats = sins.size()
	h.sins = sins
	h.new_match(sins.duplicate(), false)
	var pts := [630, 830, 610]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5]]
	for i in sins.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
	h.s.round_number = 4
	h.s.turn = 0
	h.s.turn_count = 12
	h.s.rng = Faces.new(faces)
	h._refresh()


## The final round: Player 2 on 1010, the banner in the top bar.
func _final_round(name: String) -> void:
	await _table(0, [6, 5, 4, 2, 1], func(): h.s.seats[1].points = 1010)
	tap("ready")
	tap("roll")
	await _shot(name)


## The mock's table with other Sins.
func _seated(sins: Array, seat: int, faces: Array, more := Callable()) -> void:
	await _fresh()
	h.sins = sins
	h.new_match(sins.duplicate(), false)
	for i in 4:
		Rules.add_points(h.s, i, [630, 830, 610, 640][i])
		h.s.seats[i].last_roll = [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]][i]
		h.s.seats[i].dice = [5, 3, 3, 5][i]
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()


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

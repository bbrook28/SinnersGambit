## Screenshots of the 0.30.0 review fixes, with the iPhone's safe area faked and drawn red.
## Needs a window (not --headless):
## xvfb-run -a godot --path . --resolution 1080x2340 --rendering-driver opengl3 --script res://tools/build_shots.gd
##   ->  build/fix_shots/*.png; the 375-wide Strike shot: --resolution 1080x1920 and add  -- se=1
##   (then the sheet: python3 tools/contact_sheet.py build/fix_shots docs/layout-mock/fix_sheet.png)
## The table is the mock's: round 4, Player 1 Gluttony, 2 Lust, 3 Wrath, 4 Pride (Superiority armed).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

var h
var dir := "fix_shots"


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
	# Strike: Player 2 chooses on their window (at 393 wide, and at 375 with se=1)
	await _table(2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	await _shot("02_strike_375" if se else "01_strike_393")
	if se:
		quit(0)
		return
	# Cut a Deal: Greed deals with Player 3
	await _fresh()
	h.sins = ["greed", "lust", "wrath", "pride"]
	h.new_match(h.sins.duplicate(), false)
	for i in 4:
		Rules.add_points(h.s, i, [630, 830, 610, 640][i])
		h.s.seats[i].last_roll = [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]][i]
		h.s.seats[i].dice = [5, 3, 3, 5][i]
	h.s.round_number = 4
	h.s.rng = Faces.new([6, 5, 4, 2, 1])
	h._refresh()
	tap("ready")
	tap("roll")
	tap("deal")
	tap("target2")
	await _shot("03_deal_choice")
	# Purgatory
	await _table(3, [1, 3, 2, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("04_purgatory")
	# Bite armed
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("bite")
	await _shot("05_bite_armed")
	# Spark armed on Wrath's own turn, Pride armed with Superiority
	await _table(2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("spark")
	await _shot("06_spark_armed_pride_armed")
	# the pass page after a lent die goes back: Wrath's last turn with Player 2's die ends
	await _table(2, [6, 4, 2, 5], func():
		h.s.seats[1].dice = 2
		h.s.seats[2].dice = 4
		h.s.seats[2].held = 1
		h.s.loans.append({"owner": 1, "taker": 2, "left": 1, "fresh": false}))
	tap("ready")
	tap("roll")
	tap("pass")
	await _shot("07_pass_die_returned")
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

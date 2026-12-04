## 0.30.0 review round 3: every screen, debug insets on (the iPhone's safe area faked and drawn red).
## Needs a window (not --headless):
## xvfb-run -a godot --path . --resolution 1080x2340 --rendering-driver opengl3 --script res://tools/review3_shots.gd
##   ->  build/review3_shots/*.png (393 wide); the 375-wide screens: --resolution 1080x1920 and add  -- se=1
## The table is the mock's: round 4, Player 1 Gluttony, 2 Lust, 3 Wrath, 4 Pride (Superiority armed).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

var h
var dir := "review3_shots"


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
		await _final_round("13b_final_round_375")
		for n in [6, 9]:
			await _table(0, [6, 5, 4, 2, 1, 6, 5, 4, 3], func(): h.s.seats[0].dice = n)
			tap("ready")
			tap("roll")
			await _shot("14_turn_%d_dice_375" % n)
		await _grasp("39_grasp_two_to_copy_375")
		quit(0)
		return
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("01_turn")
	tap("bite")
	await _shot("02_bite_armed")
	tap("target1")
	await _shot("03_bite_result")
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("feast")
	await _shot("27_feast_confirm")
	tap("confirm")
	await _shot("04_feast_result")
	await _table(2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	await _shot("05_strike_choice")
	await _seated(["greed", "lust", "wrath", "pride"], 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("deal")
	tap("target2")
	await _shot("06_deal_choice")
	await _table(2, [6, 4, 2, 5], func():
		h.s.round_number = 5
		h.s.seats[1].dice = 2
		h.s.seats[1].last_roll = [4, 1]
		h.s.seats[2].dice = 4
		h.s.seats[2].held = 1
		h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false}))
	tap("ready")
	tap("roll")
	await _shot("07_loan")
	await _table(3, [1, 3, 2, 2, 1], func():
		h.s.seats[2].last_roll = [6, 6, 5]
		h.s.seats[2].last_score = 170
		h.s.seats[2].points = 780)
	tap("ready")
	await _shot("08_hubris_not_armed")
	tap("hubris")
	await _shot("09_hubris_armed")
	tap("hubris")
	tap("roll")
	await _shot("10_purgatory")
	# another player's turn (Lust's): Wrath's Spark idle on its window when the roll shows a 6, gone when it shows no 5 or 6
	await _table(1, [6, 4, 2])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	await _shot("11a_spark_idle_on_anothers_turn")
	tap("spark_out")
	await _shot("12_spark_armed_out_of_turn")
	await _table(1, [4, 4, 2], func():
		h.s.seats[0].last_roll = [4, 4, 2, 2, 1]
		h.s.seats[3].last_roll = [4, 4, 3])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	await _shot("11b_spark_hidden_no_5_or_6")
	await _final_round("13a_final_round_393")
	await _grasp("15_grasp_two_to_copy")
	# Entangling Allure: two players picked, the secret pick, the phone handed back, the result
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
	await _shot("16_allure_secret_pick")
	tap("lock")
	tap("ready")
	tap("d2_0")
	tap("lock")
	await _shot("17_allure_hand_back")
	tap("ready")
	tap("target1")   # both picked a 4: Lust takes Player 2's
	await _shot("34_allure_result")
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	await _shot("18_pass_page")
	await _fresh()
	tap("pick")
	h._on_pick("greed")
	tap("take")
	h._on_pick("envy")
	await _shot("19_sin_pick_envy")
	await _fresh()
	h.main_menu.visible = true
	h._refresh()
	await _shot("20_title")
	# the Menu, the log, How to play, a Sin's card from its window
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	tap("menu")
	await _shot("23_menu_open")
	tap("menu_log")
	await _shot("24_log")
	tap("close_log")
	tap("menu")
	tap("menu_rules")
	await _shot("25_how_to_play")
	tap("got_it")
	tap("sin1")
	await _shot("26_sin_card_from_window")
	# Superiority confirm (Pride not yet armed)
	await _seated(["gluttony", "lust", "wrath", "pride"], 3, [6, 6, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("superiority")
	await _shot("28_superiority_confirm")
	# Glance armed (Envy, before the roll)
	await _seated(["envy", "lust", "wrath", "pride"], 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("glance")
	await _shot("29_glance_armed")
	# Whisper armed (Lust, before scoring)
	await _seated(["gluttony", "lust", "wrath", "pride"], 1, [1, 4, 2])
	tap("ready")
	tap("roll")
	tap("whisper")
	await _shot("30_whisper_armed")
	# Sloth's turn, then Aura armed
	await _seated(["gluttony", "lust", "sloth", "pride"], 2, [6, 4, 2])
	tap("ready")
	tap("roll")
	await _shot("37_sloth_turn")
	tap("aura")
	await _shot("31_aura_armed")
	# a newly bought die
	await _table(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("buy")
	await _shot("35_newly_bought_die")
	# the win screen
	await _table(0, [6, 5, 4, 2, 1], func():
		h.s.seats[1].points = 1090
		h.s.winner = 1
		h.s.phase = Rules.OVER
		h.view = "turn")
	await _shot("36_win_screen")
	# 3 and 2 players
	await _sized(["gluttony", "wrath", "pride"], [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("21_three_player_turn")
	await _sized(["gluttony", "wrath"], [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("22_two_player_turn")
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

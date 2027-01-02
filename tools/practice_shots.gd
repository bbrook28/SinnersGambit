## Stage 10e build: evidence for the practice match (ui/practice.gd). Plays the practice by taps, as a learner would, on
## one device at its own pixels (3 a point), and saves a picture each time a coach card is up, named by its step (s01 to
## s33c), plus the storyboard's other frames: s00 ("New here?"), s09 (a rival's turn), s10 (the awakening's card, the
## lesson's own), x_skip (Skip's "Leave the practice?"), s34 (the win page) and x_resume (Play after the practice was
## left at lesson 5). Settings and saves go to their own files, never the game's.
##   godot --path . --audio-driver Dummy --script res://tools/practice_shots.gd -- device=iphone|iphone_max
##     [out=main_screen/stage10e_build/shots]   -> build/<out>/<device>/<step>.png
## Then python tools/practice_pairs.py puts each beside its storyboard frame.
## clip=1: the whole practice with motion on, each card held HOLD_S before its tap, for the movie writer:
##   godot --path . --resolution 590x1278 --fixed-fps 30 --write-movie build/main_screen/stage10e_build/clip/practice_iphone.avi
##     --audio-driver Dummy --script res://tools/practice_shots.gd -- device=iphone clip=1
## tips=1 (Stage 11e, Ben's card "Yes, shoot them (Rec.)"): the tips p1 to p8 instead (p8, the window tip, since 0.38.0d part 8), each in a real match at its
## moment, shown by the game's own check (TableScreen._tip_check) on a screen that shows tips (as ui/main.gd's), with
## every other tip counted as seen so only that one can come up:
##   godot --path . --audio-driver Dummy --script res://tools/practice_shots.gd -- device=iphone tips=1
##     [out=main_screen/stage11e/tips]   -> build/<out>/<device>/p1_roll.png ... p7_final.png, p8_window.png
extends "res://tools/table_shots.gd"

const Practice = preload("res://ui/practice.gd")
const MatchSave = preload("res://ui/match_save.gd")
const HOLD_S := 2.2   # clip=1: a card is read this long before it is tapped
const HOLD_READ_S := 3.0

var dev := "iphone"
var clip := false
var tips_mode := false
var outd := "main_screen/stage10e_build/shots"
var got: Array = []   # the pictures saved, in order


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			dev = a.substr(7)
		if a.begins_with("out="):
			outd = a.substr(4)
		if a == "clip=1":
			clip = true
		if a == "tips=1":
			tips_mode = true
			if not Array(OS.get_cmdline_user_args()).any(func(x): return x.begins_with("out=")):
				outd = "main_screen/stage11e/tips"
	if not TableScreen.DEVICES.has(dev):
		printerr("FAILED: device= wants one of ", TableScreen.DEVICES.keys())
		quit(1)
		return
	TableScreen.still = not clip
	TableScreen.settings_path = "user://practice_shots_settings.cfg"
	MatchSave.path = "user://practice_shots_match.json"
	Practice.practice_path = "user://practice_shots_practice.json"
	TableScreen.rules_over = {}
	_wipe()
	dir = "%s/%s" % [outd, dev]
	if not clip:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
		for f in DirAccess.get_files_at("res://build/" + dir):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("res://build/%s/%s" % [dir, f]))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	if tips_mode:
		await _tips()
	else:
		await _practice()
		if not clip:
			await _resume_card()
	_wipe()
	print("done: %d pictures%s" % [got.size(), ", FAILED" if failed else ""])
	quit(1 if failed else 0)


func _wipe() -> void:
	for f in [TableScreen.settings_path, MatchSave.path, Practice.practice_path]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


## A screen as the app opens it (the main menu, saving on, so Play asks "New here?").
func _app() -> void:
	await _screen([], dev, true)
	h.saves = true
	for i in 3:
		await process_frame


func _pic(name: String, keep := false) -> void:
	if clip:
		return
	keep_awaken = keep
	await _shot(name)
	keep_awaken = false
	got.append(name)


func _hold(sec: float) -> void:
	if clip:
		await create_timer(sec).timeout


func _press(key: String) -> void:
	if not (h.btn.has(key) and is_instance_valid(h.btn[key]) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled):
		_fail("tap '%s' at step %s: not on screen" % [key, h.practice.step_id() if h.practice != null else "-"])
		return
	h.btn[key].pressed.emit()


func _practice() -> void:
	await _app()
	h._on_play()
	await _hold(1.0)
	await _pic("s00")
	_press("confirm_yes")
	var pr = null
	for i in 600:
		await process_frame
		if h.practice != null and h.practice.card != null:
			pr = h.practice
			break
	if pr == null:
		_fail("the practice did not start from New here?")
		return
	var shot := {}
	var rival_shot := false
	var skip_done := false
	for n in 100000:
		if failed or h.practice == null:
			break
		var id: String = pr.step_id()
		if h.s.phase == Rules.OVER and id in ["end", ""]:
			break
		var st: Dictionary = pr.steps[pr.at] if pr.at < pr.steps.size() else {}
		var kind: String = str(st.get("kind", ""))
		if kind == "wait":
			if h.awaken_state == "card":
				await _hold(HOLD_READ_S)
				if not shot.has("s10"):
					shot["s10"] = true
					await _pic("s10", true)
				h._on_awaken_tap()
			await process_frame
			continue
		if kind == "rival":
			# s09: Sloth's first turn, its roll landed
			if not rival_shot and id == "r1s" and h.s.turn == 2 and not h.s.seats[2].last_roll.is_empty() and h.s.phase != Rules.FATE and not h.moment_busy():
				rival_shot = true
				await _pic("s09")
			await process_frame
			continue
		if kind != "card" or pr.card == null:
			await process_frame
			continue
		if not shot.has(id):
			shot[id] = true
			await _hold(HOLD_READ_S if st.get("read", false) else HOLD_S)
			await _pic(id)
		if id == "s05" and not skip_done:
			skip_done = true
			_press("practice_skip")
			await _hold(1.5)
			await _pic("x_skip")
			_press("confirm_no")
			await process_frame
			continue
		if st.get("read", false):
			pr.tapped()
		else:
			match id:
				"s02", "s12", "s16", "s20", "s26a", "s32":
					_press("roll")
				"s05":
					_press("buy")
				"s08", "s15", "s19", "s22b", "s28", "s33", "s33c":
					_press("pass")
				"s13":
					_press("feast")
				"s14":
					_press("confirm")
				"s24":
					_press("choose_points")
				"s26":
					_press("bite")
				"s27", "s33b":
					_press("pick0")
				_:
					_fail("a step this tool does not know: %s" % id)
		for i in 3:
			await process_frame
	for i in 600:
		if h.practice == null or h.s.phase == Rules.OVER and h.btn.has("practice_real"):
			break
		await process_frame
	await _hold(4.0)
	await _pic("s34")
	if h.s.winner != Practice.ME or h.s.seats[1].points != 1070 or h.s.seats[0].points != 1040:
		_fail("the practice did not end 1070 to 1040 (winner %d, %d, %d)" % [h.s.winner, h.s.seats[1].points, h.s.seats[0].points])


## x_resume: the practice left at lesson 5, then Play on a new screen.
func _resume_card() -> void:
	_wipe()
	await _app()
	h._set_setting("practice", "offered", true)
	h.saves = true
	h.start_practice()
	var pr = h.practice
	for n in 20000:
		if failed or pr.step_id() == "s18":
			break
		var st: Dictionary = pr.steps[pr.at]
		if str(st.kind) == "wait":
			if h.awaken_state == "card":
				h._on_awaken_tap()
		elif str(st.kind) == "card" and pr.card != null:
			if st.get("read", false):
				pr.tapped()
			else:
				match pr.step_id():
					"s02", "s12", "s16": _press("roll")
					"s05": _press("buy")
					"s08", "s15": _press("pass")
					"s13": _press("feast")
					"s14": _press("confirm")
		await process_frame
	await _app()
	h._on_play()
	await _pic("x_resume")


# ---- tips=1: the tips p1 to p8 at their moments in a real match

## A real 4-player table (tools/table_shots.gd's: Wrath, Lust, Gluttony, Pride on the mock's scores, round 4, Player 1
## to play) on the device, showing tips, every tip but k already seen.
func _tip_table(k: String, faces: Array) -> void:
	_wipe()
	await _table(faces, ["wrath", "lust", "gluttony", "pride"], dev)
	h.tips = true
	for o in TableScreen.TIPS:
		if o != k:
			h.tips_seen[o] = true


## Waits for tip k to come up by the game's own check, then shoots it as name.
func _tip_pic(k: String, name: String) -> void:
	if failed:
		return
	for i in 120:
		_clear_awaken()
		if h.tip_key == k:
			break
		await process_frame
	if h.tip_key != k:
		_fail("tip %s did not come up (tip now: '%s', step: view %s, phase %s)" % [k, h.tip_key, h.view, h.s.phase])
		return
	await _pic(name)


func _tips() -> void:
	# p1: the first turn, before the roll
	await _tip_table("roll", [])
	tap("ready")
	await _tip_pic("roll", "p1_roll")
	# p2: after a roll, with a die to buy
	await _tip_table("buy", [4, 5, 1])
	tap("ready")
	tap("roll")
	await _tip_pic("buy", "p2_buy")
	# p3: round 2 (abilities_round), once the Sin's awakening has played and Player 1's (Wrath's) ability buttons are lit,
	# which is after the roll (0.38.0e fix round step 4, Ben's card "When buttons light (Rec.)": only Pride and Envy have a
	# button lit before the roll)
	await _tip_table("awaken", [4, 5, 1])
	h.s.round_number = int(h.s.cfg.abilities_round)
	h._refresh()
	tap("ready")
	await process_frame
	_clear_awaken()
	tap("roll")
	await _tip_pic("awaken", "p3_awaken")
	# p4: an ability armed, its targets up (Wrath's Strike)
	await _tip_table("ability", [4, 5, 1])
	tap("ready")
	tap("roll")
	tap("strike")
	await _tip_pic("ability", "p4_ability")
	# p5: a roll that falls into Purgatory
	await _tip_table("fall", [1, 2, 3])
	tap("ready")
	tap("roll")
	await _tip_pic("fall", "p5_fall")
	# p6: a hit: Player 1's (Wrath's) Strike on Player 2, who takes the loss. The scores stay the table's own (P1 780,
	# P2 830), as in every other tip, so the pictures side by side show P1 up by the roll and P2 down by the hit (Stage
	# 11e: p6 set P1 to 690 first, so beside p1's 780 P1 looked like the one who lost 50; the tip's words were right)
	await _tip_table("hit", [4, 1, 1])
	var was := [h.s.seats[0].points, h.s.seats[1].points]
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_points")
	await _tip_pic("hit", "p6_hit")
	if not failed:
		print("p6: P1 %d -> %d, P2 %d -> %d; the tip: %s" % [was[0], h.s.seats[0].points, was[1], h.s.seats[1].points, h.tip_strip.get_meta("words")])
	# p7: the final round: Player 2 on 1040, Player 1 to play
	await _tip_table("final", [4, 5, 1])
	_points(0, 690)
	_points(1, 1040)
	h.s.seats[1].last_roll = [5, 6, 6]
	_points(2, 905)
	_points(3, 870)
	h.s.round_number = 9
	h._refresh()
	tap("ready")
	await _tip_pic("final", "p7_final")
	# p8 (0.38.0d part 8): the window tip, on a turn after the roll tip was seen (here on an earlier screen), before the
	# roll, nothing armed and no card open
	await _tip_table("window", [])
	tap("ready")
	await _tip_pic("window", "p8_window")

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
extends "res://tools/table_shots.gd"

const Practice = preload("res://ui/practice.gd")
const MatchSave = preload("res://ui/match_save.gd")
const HOLD_S := 2.2   # clip=1: a card is read this long before it is tapped
const HOLD_READ_S := 3.0

var dev := "iphone"
var clip := false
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

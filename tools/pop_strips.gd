## 0.38.0d: the pops as frames, for the sweep's strips (Ben's cards on the pops, MAIN_SCREEN_STAGES.md "Pops design"):
## c36 (Bite on an armed Pride: +20, then Superiority −20, both from P4), c06 (Feast: +70 where its die burns away) and
## b03 (Buy a die: −50 on its token), each from the tap to the last punch's end, one frame every 50 ms of the game's own
## clock (every tween held_tw and stepped by hand, as tests/table_base.gd's _game_step), at the device's own pixels (3 a
## point). Also c36_reduce (Reduce Motion on: each pop fades in and out where it is) and c36_tap (a tap 0.4 s in lands
## every pop at once).
## godot --path . --audio-driver Dummy --script res://tools/pop_strips.gd -- device=iphone [out=main_screen/build038d/sweep/pops]
##   -> build/<out>/<device>/<state>/NNN.png and <state>/frames.txt (frame, time, THIS TURN, the pops shown)
## Needs a window (not --headless): the motion is on there as on a phone.
extends "res://tools/table_shots.gd"

const STEP := 0.05
const GLW := ["gluttony", "lust", "wrath", "pride"]
var dev := "iphone"
var out := "main_screen/build038d/sweep/pops"
var held_tw := {}


func _initialize() -> void:
	TableScreen.still = false
	TableScreen.real_art = true
	TableScreen.rules_over = {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			dev = a.substr(7)
		if a.begins_with("out="):
			out = a.substr(4)
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	for state in ["c36", "c06", "b03", "c36_reduce", "c36_tap"]:
		await _state(state)
		if failed:
			break
	quit(1 if failed else 0)


## tools/audit_shots.gd's _mock (round 4, its points and rolls, the seat to play, the dice scripted).
func _mock(sins: Array, seat: int, faces: Array, more := Callable(), dice := [5, 3, 3, 5]) -> void:
	await _screen(sins, dev)
	tap("deal")
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i].slice(0, dice[i])
		h.s.seats[i].dice = dice[i]
		h.s.seats[i].last_score = Rules.score(h.s.cfg, rolls[i].slice(0, dice[i]))
	var held := 0
	for st in h.s.seats:
		held += st.dice
	h.s.supply = maxi(0, h.s.seats.size() * 3 + 6 - held)
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()


## The game's own clock stepped by hand: every tween held_tw, then each stepped by dt (and any it starts), then a frame.
func _step(dt: float) -> void:
	var done := {}
	for again in 8:
		var fresh := false
		for tw in get_processed_tweens():
			if not tw.is_valid() or done.has(tw):
				continue
			done[tw] = true
			if tw.is_running():
				tw.pause()
				held_tw[tw] = true
			if held_tw.has(tw):
				tw.custom_step(dt)
				fresh = true
		if not fresh:
			break
	await process_frame


## Runs the clock on for seconds (the roll's reveal, the turn start), in steps.
func _run(seconds: float) -> void:
	for i in int(ceil(seconds / STEP)):
		await _step(STEP)


func _state(state: String) -> void:
	var reduce: bool = state.ends_with("_reduce")
	match state.get_slice("_", 0):
		"c36", "c36reduce":
			await _mock(GLW, 0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		"c06":
			await _mock(GLW, 0, [6, 5, 4, 2, 1])
		"b03":
			await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"], dev)
	if failed:
		return
	h.reduce_motion = reduce
	await process_frame
	tap("ready")
	await _run(1.0)
	tap("roll")
	await _run(2.5)   # the roll lands and its reveal ends
	_clear_awaken()
	var head := state.get_slice("_", 0)
	if head == "c36":
		tap("bite")
		await _run(0.5)   # the target card's Notice
		tap("target3")
	elif head == "c06":
		tap("feast")
		await _run(0.5)
		tap("confirm")
	elif head == "b03":
		tap("buy")
	if failed:
		return
	var span: float = float(h.pop_run.get("span", 0.0))
	if span <= 0.0:
		_fail("%s: no pops (%s)" % [state, str(h.turn_steps)])
		return
	var path := "res://build/%s/%s/%s" % [out, dev, state]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + "/" + f))
	var lines: Array = []
	var n: int = int(ceil((span + 0.15) / STEP)) + 1
	for k in n:
		if state.ends_with("_tap") and is_equal_approx(k * STEP, 0.4):
			h.pops_land()   # as _input does on a tap
			lines.append("tap at %.2f s: pops_land()" % (k * STEP))
		await process_frame
		await process_frame
		var img := vp.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path("%s/%03d.png" % [path, k]))
		var pops: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("pop") and c.modulate.a > 0.0).map(func(l): return "%s@%.2f" % [l.text, l.modulate.a])
		lines.append("%03d %.2f s THIS TURN %s scale %.3f pops %s" % [k, k * STEP, h.score_label.text, h.score_label.scale.x, str(pops)])
		await _step(STEP)
	var fa := FileAccess.open(ProjectSettings.globalize_path(path + "/frames.txt"), FileAccess.WRITE)
	fa.store_string("\n".join(lines) + "\n")
	print("%s %s: %d frames over %.2f s" % [dev, state, n, span])
	for tw in held_tw:
		if tw != null and tw.is_valid():
			tw.play()
	held_tw.clear()

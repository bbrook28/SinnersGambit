## 0.38.0d: the pops as frames, for the sweep's strips (Ben's cards on the pops, MAIN_SCREEN_STAGES.md "Pops design"):
## c36 (Bite on an armed Pride: +20, then Superiority −20, both from P4), c06 (Feast: +70 where its die burns away) and
## b03 (Buy a die: −50 on its token), each from the tap to the last punch's end, one frame every 50 ms of the game's own
## clock (every tween held_tw and stepped by hand, as tests/table_base.gd's _game_step), at the device's own pixels (3 a
## point). Also c36_reduce (Reduce Motion on: each pop fades in and out where it is) and c36_tap (a tap 0.4 s in lands
## every pop at once). Since 0.38.0d part 4 also c36_3p and c36_2p (the same Bite on an armed Pride at 3 and 2 players:
## gluttony, wrath, pride and gluttony, pride), and states=a,b to make only those.
## godot --path . --audio-driver Dummy --script res://tools/pop_strips.gd -- device=iphone [out=main_screen/build038d/sweep/pops] [measure=1]
##   -> build/<out>/<device>/<state>/NNN.png and <state>/frames.txt (frame, time, THIS TURN, the pops shown)
##   measure=1 (0.38.0d part 2; parts 5 and 6): also NNN_bg.png, the same frame with every whole pop hidden (its number, outline
##   and shadow), and measure.txt (frame, kind, words, its box in pixels, the fill's color, the outline's color, the
##   outline's width a side in pixels, since part 6 its source's middle x and y or "-", since part 7 a matching pop's
##   plate top (its seat panel's drawn rim) or "-" and the label's scale in the frame); python tools/pop_contrast.py
##   <out dir> then gives each whole pop's fill against its own outline, the outline's drawn width and how far the drawn
##   number's middle is from its source's. Part 8: measure.txt's last column is the pop's own time since it started ("-" for a plate
##   pop), and frames.txt gives the pops' clock and each pop's phase (waiting, hold, flight, punch, landed) per frame:
##   "holding" is read from that clock, and every tween is held from the tap on (_hold_all), so a slow device's frames
##   no longer let the pops run ahead of the strip
## Needs a window (not --headless): the motion is on there as on a phone.
extends "res://tools/table_shots.gd"

const STEP := 0.05
const GLW := ["gluttony", "lust", "wrath", "pride"]
var dev := "iphone"
var out := "main_screen/build038d/sweep/pops"
var held_tw := {}
var measure := false
var states := ["c36", "c06", "b03", "c36_reduce", "c36_tap", "c36_3p", "c36_2p"]


func _initialize() -> void:
	TableScreen.still = false
	TableScreen.real_art = true
	TableScreen.rules_over = {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			dev = a.substr(7)
		if a.begins_with("out="):
			out = a.substr(4)
		if a == "measure=1":
			measure = true
		if a.begins_with("states="):
			states = Array(a.substr(7).split(","))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	for state in states:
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


## 0.38.0d part 8: holds every tween the tree is running, without stepping it. A tween a tap starts (the pops' own,
## pop_tween) is not held until _step first sees it, so before part 8 it ran on the window's real clock through the
## frame loop's first awaits: the slower the device's frames, the further it got (iphone15_max's c36 strip started
## 0.15 s in and its +20 left its source at frame 002). Called after every tap and before every await of the strip.
func _hold_all() -> void:
	for tw in get_processed_tweens():
		if tw.is_valid() and tw.is_running():
			tw.pause()
			held_tw[tw] = true


## The pops' own clock now (seconds since they started, at their speed), from pop_tween: -1 if none.
func _pop_clock() -> float:
	if h.pop_tween == null or not h.pop_tween.is_valid():
		return -1.0
	return h.pop_tween.get_total_elapsed_time() * float(h.pop_tween.get_meta("speed", 1.0))


## Runs the clock on for seconds (the roll's reveal, the turn start), in steps.
func _run(seconds: float) -> void:
	for i in int(ceil(seconds / STEP)):
		await _step(STEP)


func _state(state: String) -> void:
	var reduce: bool = state.ends_with("_reduce")
	var sins: Array = GLW
	if state.ends_with("_3p"):
		sins = ["gluttony", "wrath", "pride"]
	elif state.ends_with("_2p"):
		sins = ["gluttony", "pride"]
	var t: int = sins.size() - 1   # Pride's seat, the target
	match state.get_slice("_", 0):
		"c36", "c36reduce":
			await _mock(sins, 0, [6, 5, 4, 2, 1], func(): h.s.seats[t].armed = true)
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
		tap("target%d" % t)
	elif head == "c06":
		tap("feast")
		await _run(0.5)
		tap("confirm")
	elif head == "b03":
		tap("buy")
	_hold_all()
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
	var meas: Array = []
	var n: int = int(ceil((span + 0.15) / STEP)) + 1
	for k in n:
		if state.ends_with("_tap") and is_equal_approx(k * STEP, 0.4):
			# session 11: a real tap through the viewport (a screen touch pressed, then released, at a point on the felt
			# clear of every control), so it takes the game's own path (_input: pops_land, then skip_moments for every
			# moment still playing, the rival seat's hit and plate count included). Until session 11 the strip called
			# pops_land() alone, which is only the first half of that path.
			var at := _felt_point()
			var under := _control_at(at)
			for pressed in [true, false]:
				var ev := InputEventScreenTouch.new()
				ev.index = 0
				ev.position = at
				ev.pressed = pressed
				vp.push_input(ev)
			lines.append("tap at %.2f s: screen touch at (%.0f, %.0f) px, under it: %s" % [k * STEP, at.x, at.y, under])
		_hold_all()
		await process_frame
		await process_frame
		var img := vp.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path("%s/%03d.png" % [path, k]))
		var pops: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("pop") and c.modulate.a > 0.0).map(func(l): return "%s@%.2f" % [l.text, l.modulate.a])
		var clock := _pop_clock()
		# part 8: each pop's own phase from the pops' clock (hold, flight, punch, landed), not from k * STEP
		var phases: Array = []
		for p in h.pop_run.get("pops", []):
			phases.append("%s:%s" % [p.label.text if is_instance_valid(p.get("label")) else "?", _phase(clock - float(p.at))])
		# session 11: each plate's shown score and each seat's matching pop (its alpha), to settle what a tap lands
		var plates: Array = []
		for pi in h.panels.size():
			var pl = h.panels[pi].get("points")
			plates.append(str(pl.text) if pl != null and is_instance_valid(pl) else "-")
		var hits: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount") and c.modulate.a > 0.0).map(func(l): return "P%d %s@%.2f" % [int(l.get_meta("hit_amount")) + 1, l.text, l.modulate.a])
		lines.append("%03d %.2f s clock %.3f THIS TURN %s scale %.3f pops %s phases %s plates %s hits %s" % [k, k * STEP, clock, h.score_label.text, h.score_label.scale.x, str(pops), " ".join(phases), "/".join(plates), str(hits)])
		if measure:
			var whole: Array = h.moment_layer.get_children().filter(func(c): return c is Label and (c.has_meta("pop") or c.has_meta("hit_amount")) and c.visible and c.modulate.a > 0.99)
			if not whole.is_empty():
				for l in whole:
					var r: Rect2 = l.get_global_rect()
					# part 5: the outline's color and its width a side in the frame's pixels (outline_size / 4, times the
					# label's scale), for tools/pop_contrast.py
					var gs: float = l.get_global_transform().get_scale().x
					var ol: float = float(l.get_theme_constant("outline_size")) / h.OUTLINE_SIZE_PER_PX * gs
					# part 6: where its source's middle is (frame pixels), for tools/pop_contrast.py's centering check on the
					# drawn fill: a pop on its source while it holds (not yet flying; a frame's clock is k * STEP from the
					# tap, so the last 0.06 s of the hold is left out), the plate's middle across for a matching pop (its
					# height is the plate rule's, so "-"); "-" in flight
					var phase := "-"   # part 8: the pop's own time since it started, from the pops' clock
					var sx := "-"
					var sy := "-"
					var ptop := "-"   # part 7: a matching pop's plate top, its seat panel's drawn rim (frame pixels), for pop_contrast.py
					if l.has_meta("pop"):
						for p in h.pop_run.get("pops", []):
							if p.get("label") != l:
								continue
							phase = "%.3f" % (clock - float(p.at))
							if clock - float(p.at) < h.POP_HOLD_S - 0.0005:   # holding on its source, by its own clock
								var c: Vector2 = h._pop_from(p) + Vector2(0.0, float(l.get_meta("pop_push", 0.0)) * h.moment_layer.get_global_transform().get_scale().y)
								sx = "%.1f" % c.x
								sy = "%.1f" % c.y
					else:
						var i: int = int(l.get_meta("hit_amount"))
						if i < h.panels.size() and h.panels[i].get("plate") != null and is_instance_valid(h.panels[i].plate):
							sx = "%.1f" % h.panels[i].plate.get_global_rect().get_center().x
							var rim_n = h.panels[i].get("seat_panel")
							if rim_n != null and is_instance_valid(rim_n):
								ptop = "%.1f" % rim_n.get_global_rect().position.y
					meas.append("%03d %s %s %d %d %d %d %s %s %.2f %s %s %s %.4f %s" % [k, "pop" if l.has_meta("pop") else "plate", l.text, int(r.position.x), int(r.position.y), int(ceil(r.size.x)), int(ceil(r.size.y)), l.get_theme_color("font_color").to_html(false), l.get_theme_color("font_outline_color").to_html(false), ol, sx, sy, ptop, gs, phase])
					l.visible = false
				_hold_all()
				await process_frame
				await process_frame
				vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%03d_bg.png" % [path, k]))
				for l in whole:
					if is_instance_valid(l):   # part 8: a pop can be freed while its _bg twin is drawn (c36_tap)
						l.visible = true
		await _step(STEP)
	var fa := FileAccess.open(ProjectSettings.globalize_path(path + "/frames.txt"), FileAccess.WRITE)
	fa.store_string("\n".join(lines) + "\n")
	if measure:
		var fm := FileAccess.open(ProjectSettings.globalize_path(path + "/measure.txt"), FileAccess.WRITE)
		fm.store_string("\n".join(meas) + "\n")
	print("%s %s: %d frames over %.2f s" % [dev, state, n, span])
	for tw in held_tw:
		if tw != null and tw.is_valid():
			tw.play()
	held_tw.clear()


## Session 11: a point on the felt for c36_tap's touch, in the viewport's pixels: 14 pt in from the table's left edge (the
## felt's inset is 8 on a roomy table), half way down; it fails the strip if a control that takes a tap is under it.
func _felt_point() -> Vector2:
	var ctl: Control = h.find_child("controls", true, false)
	var t: Rect2 = h.lay.table
	var p: Vector2 = ctl.get_global_transform() * (Vector2(t.position.x + 14.0, t.position.y + t.size.y * 0.5) * h.pt_k)
	return p


## The topmost visible control that takes a tap (mouse filter STOP) at p, as a name, or "nothing".
func _control_at(p: Vector2) -> String:
	var best := "nothing"
	for n in h.find_children("*", "Control", true, false):
		var c := n as Control
		if c.is_visible_in_tree() and c.mouse_filter == Control.MOUSE_FILTER_STOP and c.get_global_rect().has_point(p):
			if c is BaseButton:
				_fail("c36_tap: the touch point is on a button (%s)" % c.get_path())
			best = "%s (%s)" % [c.name, c.get_class()]
	return best


## A pop's phase from its own time t since it started (hold, flight, punch, landed), for frames.txt.
func _phase(t: float) -> String:
	if t < 0.0:
		return "waiting"
	if t < h.POP_HOLD_S:
		return "hold"
	if t < h.POP_HOLD_S + h.POP_FLIGHT_S:
		return "flight"
	if not h.reduce_motion and t < h.POP_HOLD_S + h.POP_FLIGHT_S + h.PUNCH_S:
		return "punch"
	return "landed"

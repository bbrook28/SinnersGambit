## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the final round, points and dice, and the 0.30.0 turn screen.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/master.gd extends this file.
extends "res://ui/table/cpu_practice.gd"



# ---- the final round, points and dice

## Danse Macabre has started (700), or a player has reached 1000 with nobody else on it: its moment is due (_effects plays it on
## the turn page; the red bar waits for it). Both in one roll: only the first (Ben's card "Build and commit (Recommended)",
## 2026-12-30). A player who leaves Purgatory with 1000 already has not reached it again. The match log gets a line for each,
## and each time the score to beat changes.
func _final_round() -> void:
	var starts: bool = s.danse and not danse_seen and s.phase != Rules.OVER
	if starts:
		danse_seen = true
		var l: Array = Rules.danse_leaders(s)
		if not l.is_empty():
			var c: int = s.turn if l.has(s.turn) else l[-1]
			cross_due = {"w": c, "pts": s.seats[c].points, "turn": s.turn_count}
			cross_hold = animate
			cross_run = animate
			log.add(s.round_number, who(c), FINAL_NAME + ": on %d" % s.seats[c].points, 0, s.seats[c].points)
	var w := Rules.final_leader(s)
	if w < 0 or s.phase == Rules.OVER:
		if w < 0:
			final_seen = ""
			reach_due = {}
			reach_hold = false
		return
	var pts: int = s.seats[w].points
	var key := "%d:%d:%d" % [s.round_number, w, pts]
	if key != final_seen:
		if final_seen == "":
			var was: int = seen_points[w] if seen_points.size() > w else pts   # as the page last showed them
			if not starts and was < int(s.cfg.win):
				reach_due = {"w": w, "pts": pts, "turn": s.turn_count}
				reach_hold = animate
		log.add(s.round_number, who(w), ("the score to beat is %d" if final_seen == "" else "the score to beat is now %d") % pts, 0, pts)
		final_seen = key


## A seat's points: counted from the last total shown to the new one, with a gold (gained) or red (lost) flash.
func _show_points(i: int, to: int) -> void:
	var lbl: Label = panels[i].points
	if i == s.turn and pops_playing():
		# 0.38.0e item 1: the turn player's plate steps with THIS TURN as each pop lands (_pops_total), not on its own count
		_pops_total(int(pop_run.shown))
		return
	if i == s.turn and count_running():
		_follow_total(int(count_run.shown))   # ... and counts with THIS TURN when it counts (item 1's extension)
		return
	var was: int = seen_points[i] if seen_points.size() > i else to
	while seen_points.size() <= i:
		seen_points.append(to)
	lbl.text = str(to)
	if was == to or not animate or not lbl.is_inside_tree():
		if panels[i].get("active", false) or not panels[i].has("active"):
			seen_points[i] = to
		return
	seen_points[i] = to
	_moment()   # a plate's count
	var from := was
	if (hit_due.has(i) or hit_reveal.has(i)) and to != was:
		# Stage 11d3, the hit: the plate counts down over HIT_COUNT_S in red, then bone; 0.38.0d: a gain (Tribute) counts
		# up in gold, as the gain's flash was, with its matching pop
		lbl.modulate = Color(1.0, 0.36, 0.34) if to < was else Color(1.0, 0.85, 0.45)
		lbl.text = str(from)
		var th := _skippable(lbl.create_tween(), not s.seats[i].cpu)   # Stage 13b: a hit on a person at full length
		th.tween_interval(HIT_COUNT_AT + pop_delay(i))   # Stage 12c: a beat after the glow and the change; 0.38.0d: with its pop
		th.tween_method(func(v: float): lbl.text = str(int(round(v))), float(from), float(to), HIT_COUNT_S)
		th.tween_property(lbl, "modulate", Color.WHITE, 0.1)
		return
	lbl.modulate = Color(1.0, 0.85, 0.45) if to > was else Color(1.0, 0.5, 0.45)
	lbl.text = str(from)   # session 11: the count's first value until its tween first steps (it showed the end value first)
	var t := lbl.create_tween().set_parallel(true)
	t.tween_method(func(v: float): lbl.text = str(int(round(v))), float(from), float(to), ANIM_POINTS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(lbl, "modulate", Color.WHITE, ANIM_FLASH)


## The dice of a seat's last roll that are new since the last redraw come in, one after another, ANIM_DIE_STEP apart
## (Stage 8f): each is cast where it lies in a small ember flare (_flare_at) and its face forms and settles there
## (_die_pose), its box fading in where the row put it; on the table the roll's sound starts it and each die meeting the
## felt asks for its sound and haptic (_land_fx). Rivals' rows the same, without the sounds. With Reduce Motion on the
## dice only fade in where they lie, with no flare and no settle (Ben, Stage 7e card E1; Stage 8f), with the same sounds
## and haptics at the same moments. Still or headless: nothing. The last die's settle ends at _reveal_time, when the
## score, tokens and button come back.
func _pop_dice(i: int, roll: Array, holder: Control) -> void:
	# Stage 12j: a seat whose dice were not drawn since the match came up (null) takes its roll as shown. Until 12j every
	# missing seat below i was filled with seat i's roll, so after Continue a rival drawn first gave the turn player an
	# empty "last shown" roll and their roll, already made, was cast again on the resumed turn.
	while seen_rolls.size() <= i:
		seen_rolls.append(null)
	if seen_rolls[i] == null:
		seen_rolls[i] = roll.duplicate()
	var was: Array = seen_rolls[i]
	if not animate or was == roll or not holder.is_inside_tree():
		return
	seen_rolls[i] = roll.duplicate()
	if was.size() == roll.size() + 1:
		var left: Array = was.duplicate()
		var gone_only := true
		for f in roll:
			if left.has(f):
				left.erase(f)
			else:
				gone_only = false
		if gone_only:
			return   # a die left the row (Feast, a die lent): the others stay as they are
	var k := 0
	var on_table: bool = holder == tray
	if on_table:
		land_tweens = []
	var dice: Array = holder.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0)
	var moving := 0
	for jd in dice.size():
		var j0: int = int(dice[jd].get_meta("fi", jd))
		if not (j0 < was.size() and j0 < roll.size() and was[j0] == roll[j0] and was.size() == roll.size()):
			moving += 1
	var step: float = _die_step(moving)
	# #86: rolled dice on the table are thrown; a die an ability swapped or copied changes where it lies (Ben's card)
	var thrower: _Throw = null
	if on_table and not reduce_motion and not dice_swapped:
		thrower = _throw_box()
	for jd in dice.size():
		var d: Control = dice[jd]
		var j: int = int(d.get_meta("fi", jd))   # a crowded rival row skips some of the roll's dice (Stage 11h)
		if j < was.size() and j < roll.size() and was[j] == roll[j] and was.size() == roll.size():
			continue
		var delay: float = k * step
		if on_table and k == 0:
			_dice_fx("dice_roll", 0, 0.05, ROLL_DB)
		d.modulate.a = 0.0
		var t := d.create_tween().set_parallel(true)
		if on_table:
			land_tweens.append(t)   # Stage 12b: a tap on the table ends the reveal, the landing included
		var art = d.get_meta("pips") if d.has_meta("pips") else null
		var thrown: bool = thrower != null and art is _Face
		if not thrown:
			t.tween_property(d, "modulate:a", 1.0, ANIM_DIE * DIE_FORM_PART).set_delay(delay)
		if thrown:
			var q := {"die": d, "face": int(d.get_meta("face")), "carved": art.carved > 0.5, "u": 0.0, "side": art.face_rect().size.x if art.size.x > 0.0 else d.custom_minimum_size.x,
				"turn": 1.0 if k % 2 == 0 else -1.0}
			thrower.dice.append(q)
			t.tween_method(_throw_pose.bind(weakref(thrower), q, weakref(d), weakref(art)), 0.0, 1.0, ANIM_DIE).set_delay(delay)
		elif art is _Face and not reduce_motion:
			var tilt0: float = deg_to_rad(DIE_TILT_DEG) * (1.0 if k % 2 == 0 else -1.0)
			_die_pose(0.0, art, tilt0)
			t.tween_method(_die_pose.bind(art, tilt0), 0.0, 1.0, ANIM_DIE).set_delay(delay)
		if not reduce_motion and not thrown:
			# the flare where it lands, read from the die's place when it starts (the row is laid out by then)
			t.tween_callback(_flare_at.bind(weakref(d), page_gen)).set_delay(delay)
		if on_table and delay - last_land >= LAND_GAP - 0.0001:
			# meeting the felt: its sound and haptic (Reduce Motion keeps them: it removes movement only), at most one each
			# LAND_GAP, decided here on the dice's own schedule (game time, so a recording at a fixed rate keeps it)
			last_land = delay
			var gen := page_gen
			_after(delay + ANIM_DIE * (THROW_PART if thrown else DIE_FORM_PART), func(): if gen == page_gen: _land_fx())
		d.set_meta("settle_at", delay + ANIM_DIE)   # Stage 12b: no pop on this die before it has settled
		if thrown:
			d.set_meta("land_at", delay + ANIM_DIE * THROW_PART)   # #86: it is dimmed only once it is down
		k += 1
	if k > 0:
		_moment()   # dice cast in their flares
	last_land = -INF


## #86: the felt's open part, where thrown dice may be drawn: inside the rim, and under the score bar's foot.
func _throw_box() -> _Throw:
	if table_node == null or not is_instance_valid(table_node) or not table_node.is_ancestor_of(tray):
		return null
	var r: Rect2 = Rect2(Vector2.ZERO, table_node.size).grow(-(RIM_PT if lay.roomy else RIM_TIGHT_PT) * pt_k)
	if score_bar != null and is_instance_valid(score_bar) and table_node.is_ancestor_of(score_bar):
		var bar: Rect2 = table_node.get_global_transform().affine_inverse() * score_bar.get_global_rect()
		var row: Rect2 = table_node.get_global_transform().affine_inverse() * tray.get_global_rect()
		if bar.end.y <= row.position.y + 1.0:
			r = Rect2(r.position.x, bar.end.y, r.size.x, r.end.y - bar.end.y)
		elif bar.end.x <= row.position.x + 1.0:
			r = Rect2(bar.end.x, r.position.y, r.end.x - bar.end.x, r.size.y)
		elif bar.position.x >= row.end.x - 1.0:
			r.size.x = bar.position.x - r.position.x
	var th := _Throw.new()
	th.position = r.position
	th.size = r.size
	th.set_meta("throw", true)
	table_node.add_child(th)
	table_node.move_child(th, tray.get_index() + 1)
	return th


## #86: a thrown die at v (0 to 1 of ANIM_DIE): in the air (_Throw draws it) for THROW_PART, then its own face, squashed
## as it lands, up in one small hop and down to rest. Ends exactly at rest.
func _throw_pose(v: float, box: WeakRef, q: Dictionary, wd: WeakRef, wa: WeakRef) -> void:
	var th = box.get_ref()
	var d = wd.get_ref()
	var art = wa.get_ref()
	if d == null or art == null:
		return
	q.u = v / THROW_PART
	if th != null:
		th.queue_redraw()
	d.modulate.a = 1.0 if v >= THROW_PART else 0.0
	if v < THROW_PART:
		return
	if v >= 1.0:
		art.pose(0.0, 0.0, Vector2.ONE, 0.0)
		return
	var w: float = (v - THROW_PART) / (1.0 - THROW_PART)
	var x: float = clampf((w - 0.12) / 0.63, 0.0, 1.0)   # down, squashed; then the hop; then a last small squash
	var hop: float = 4.0 * x * (1.0 - x)
	var flat: float = maxf(0.0, 1.0 - absf(w - 0.06) / 0.12) + 0.45 * maxf(0.0, 1.0 - absf(w - 0.82) / 0.16)
	art.pose(art.face_rect().size.y * THROW_HOP * hop, deg_to_rad(DIE_TILT_DEG) * -float(q.turn) * hop, Vector2.ONE + (DIE_SQUASH - Vector2.ONE) * flat * 1.6, 0.5 * hop)


## Stage 12b: the gap between one die's landing and the next: ANIM_DIE_STEP, closer for a big roll so the landing is
## never longer than LAND_SPREAD_MAX from the first die to the last (nine dice: 0.45 s, not 0.8).
func _die_step(n: int) -> float:
	if n <= 1:
		return ANIM_DIE_STEP
	return minf(ANIM_DIE_STEP, LAND_SPREAD_MAX / float(n - 1))


## A die landed on the table or in the pot: dice poker's landing sound (a placeholder) and a short haptic.
func _land_fx() -> void:
	_dice_fx("die_land", LAND_BUZZ_MS, 0.08, LAND_DB)


## The table's big +N counts up from +0 in steps of SCORE_COUNT_STEP after delay (the last die has landed), a tick for a
## step at most each TICK_GAP of the count's own time (rate-limited), and a haptic when it ends on +N. The counting stays
## with Reduce Motion on (it is not a movement: docs/layout-v2.md, "Motion"). Only the look counts: the match has the
## points already. after: "from 630" and the ledger, shown (faded in) when the count lands (Stage 8e; Stage 8g); [] for none.
func _count_score(lbl: Label, n: int, delay: float, after: Array = []) -> void:
	var m: int = maxi(1, int(ceil(float(n) / float(maxi(1, SCORE_COUNT_STEP)))))
	var state := {"shown": -1, "tick_at": -INF}
	var gen := page_gen
	lbl.text = "+0"
	lbl.set_meta("counting_to", n)
	_count_follow(gen, 0)
	var step := func(v: float) -> void:
		var val: int = mini(n, int(floor(v * m + 0.0001)) * SCORE_COUNT_STEP)
		if val == int(state.shown) or not is_instance_valid(lbl):
			return
		state.shown = val
		lbl.text = "+%d" % val
		_count_follow(gen, val)
		var at: float = v * SCORE_COUNT
		if val > 0 and at - float(state.tick_at) >= TICK_GAP - 0.0001:
			state.tick_at = at
			ticks += 1
			_dice_fx("tick", 0, 0.03, TICK_DB)
	var done := func() -> void:
		if is_instance_valid(lbl):
			lbl.text = "+%d" % n
			lbl.remove_meta("counting_to")
		_count_follow(gen, n)
		if gen == page_gen:
			count_run = {}
		for line in after:
			if line != null and is_instance_valid(line):
				line.create_tween().tween_property(line, "modulate:a", 1.0, 0.15)
		_dice_fx("", SCORE_BUZZ_MS)
	var tw := lbl.create_tween()
	tw.tween_interval(delay)
	tw.tween_method(step, 0.0, 1.0, SCORE_COUNT)
	tw.tween_callback(done)


## The big number counts from one total change to another (Stage 11a: after a change later in the turn), up or down, in
## steps of SCORE_COUNT_STEP over SCORE_COUNT, a tick at most each TICK_GAP, and a haptic when it lands. As the roll's
## count, it stays with Reduce Motion on (not a movement); still and headless the number is whole at once (not called).
func _count_change(lbl: Label, from: int, to: int) -> void:
	var span: int = absi(to - from)
	var m: int = maxi(1, int(ceil(float(span) / float(maxi(1, SCORE_COUNT_STEP)))))
	var dir: int = 1 if to > from else -1
	var state := {"shown": from, "tick_at": -INF}
	var gen := page_gen
	lbl.text = _sgn(from)
	lbl.set_meta("counting_to", to)
	_count_follow(gen, from)
	var step := func(v: float) -> void:
		var val: int = from + dir * mini(span, int(floor(v * m + 0.0001)) * SCORE_COUNT_STEP)
		if val == int(state.shown) or not is_instance_valid(lbl):
			return
		state.shown = val
		lbl.text = _sgn(val)
		_count_follow(gen, val)
		var at: float = v * SCORE_COUNT
		if at - float(state.tick_at) >= TICK_GAP - 0.0001:
			state.tick_at = at
			ticks += 1
			_dice_fx("tick", 0, 0.03, TICK_DB)
	var tw := lbl.create_tween()
	tw.tween_method(step, 0.0, 1.0, SCORE_COUNT)
	tw.tween_callback(func() -> void:
		if is_instance_valid(lbl):
			lbl.text = _sgn(to)
			lbl.remove_meta("counting_to")
		_count_follow(gen, to)
		if gen == page_gen:
			count_run = {}
		_dice_fx("", SCORE_BUZZ_MS))


## How long after the last die has settled (reveal_at) the reveal of the roll on the page ends (taps back, the tokens lit): the pops'
## span and the fade after it, or SCORE_COUNT for the even count. The tests wait on it.
func reveal_after() -> float:
	return rev_after
func _pop_plan(i: int, big: int) -> Array:
	pop_cost = {}
	if i != s.turn or tray == null or not is_instance_valid(tray):
		return []
	var out := []
	var sum := 0
	var at := 0.0
	var gap := POP_GAP
	var start: float = _reveal_start()
	for d in tray.get_children():
		if not d.has_meta("face"):
			continue
		var pts: int = Rules.face_score(s.cfg, int(d.get_meta("face")))
		if pts <= 0:
			continue
		at = maxf(at, float(d.get_meta("settle_at", 0.0)) - start)   # a die still settling pops when it has settled
		out.append({"die": d, "pts": pts, "at": at})
		sum += pts
		at += gap
		gap = maxf(POP_GAP_MIN, gap * POP_DECAY)
	if out.is_empty():
		return []
	if sum > big:
		var last: Array = turn_steps[-1] if not turn_steps.is_empty() else []
		if last.size() < 2 or str(last[0]) != SHORT.whisper or int(last[1]) != big - sum:
			return []
		if not reduce_motion:   # the last number is in and has been read (_reveal_pose adds AFTER_FADE)
			at = maxf(at, float(out[-1].at) + POINT_FLY_S + COST_READ_S - AFTER_FADE)
		pop_cost = {"n": sum - big, "at": at}   # the next beat after the last pop
	return out


## When the reveal starts, from the roll's tap: as the last die to come touches the table (its settle after that is
## its own; _pop_plan keeps a die from popping before it has settled).
## #86 (Ben's card "Points before FREE (Recommended)"): on the roll that frees a player the first number leaves once the
## Master has gone, so none crosses him and THIS TURN, which he hid, is back.
func _reveal_start() -> float:
	var start: float = maxf(0.0, reveal_at - ANIM_DIE * (1.0 - DIE_FORM_PART))
	if master_rise != null and is_instance_valid(master_rise) and str(master_rise.get_meta("kind", "")) == "free":
		start = maxf(start, _release_at() + MASTER_SINK_S)
	return start


## When the Master lets go on an escape roll, from the roll's tap: just after the first die that freed the player (a 1,
## 2 or 3, the rules as built) has landed (_master_free).
func _release_at() -> float:
	var faces: Array = last_r.get("faces", [])
	var j := 0
	for k in faces.size():
		if int(faces[k]) <= int(s.cfg.low_max):
			j = k
			break
	return j * _die_step(faces.size()) + ANIM_DIE * DIE_FORM_PART + MASTER_FLINCH_IN + 0.1


## Starts the reveal (the dice are landing; reveal_at is when the last one has settled).
func _score_reveal(i: int, big: int, pops: Array, bottom: Control) -> void:
	var lows := []
	for d in tray.get_children():
		if d.has_meta("face") and Rules.face_score(s.cfg, int(d.get_meta("face"))) == 0:
			var art = d.get_meta("pips") if d.has_meta("pips") else null
			if art is _Face:
				art.dim = false
				var m: ShaderMaterial = _Face._dim_material().duplicate()
				m.set_shader_parameter("light", 1.0)
				m.set_shader_parameter("gray", 0.0)
				art.material = m   # its own, to dim over DIM_S; the shared one again at the end
				art.set_meta("dim_from", maxf(0.0, float(d.get_meta("land_at", 0.0)) - _reveal_start()))
				lows.append(art)
	var sum := 0
	for p in pops:
		sum += int(p.pts)
		var f: Label = _cinzel_label("+%d" % int(p.pts), 15, Kit.ink("title"), true) if reduce_motion else _pop_label("+%d" % int(p.pts), BONE)
		f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		f.modulate.a = 0.0
		f.set_meta("pop_float", true)
		fx_layer.add_child(f)
		p["float"] = f
	var trail: _PopDrawer = null
	if not reduce_motion:
		trail = _PopDrawer.new()
		trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		trail.set_anchors_preset(Control.PRESET_FULL_RECT)
		trail.trail_n = POP_TRAIL_N
		trail.trail_s = POP_TRAIL_S
		trail.set_meta("pop_trail", true)
		fx_layer.add_child(trail)
		fx_layer.move_child(trail, pops[0]["float"].get_index())   # under the numbers
	var span: float = float(pops[-1].at) + POP_S + PUNCH_S
	var cost: Dictionary = pop_cost
	if not cost.is_empty():
		span = float(cost.at) + POP_S + PUNCH_S   # the cost's own beat before the punch
	var start: float = _reveal_start()
	rev_after = start + span + AFTER_FADE - reveal_at
	rev_now_at = start + span
	rev_count_at = start + span
	rev = {"pops": pops, "lows": lows, "span": span, "big": big, "sum": sum, "shown": 0, "seat": i, "gen": page_gen, "start": start, "bottom": bottom, "cost": cost, "trail": trail}
	score_label.text = "+0"
	score_label.set_meta("counting_to", big)
	var tw := score_label.create_tween()
	rev_tween = tw
	tw.tween_interval(start)
	tw.tween_method(_reveal_pose, 0.0, span, span)
	tw.tween_callback(_reveal_now.bind(page_gen))
	tw.tween_method(_reveal_pose, span, span + AFTER_FADE, AFTER_FADE)
	tw.tween_callback(_reveal_end)


## The reveal at t seconds after the landing (see the section's top).
func _reveal_pose(t: float) -> void:
	if rev.is_empty() or int(rev.gen) != page_gen:
		return
	var span: float = rev.span
	# #86: with motion on the punch ends with the closing fade, not before it: the numbers' flight takes that time
	var fly: float = 0.0 if reduce_motion else POINT_FLY_S
	var punch: float = span - PUNCH_S if reduce_motion else span + AFTER_FADE - PUNCH_S
	var shown := 0
	var jump := 0.0
	var trails: Array = []
	for p in rev.pops:
		var u: float = (t - float(p.at)) / POP_S
		var art = p.die.get_meta("pips") if is_instance_valid(p.die) and p.die.has_meta("pips") else null
		if art is _Face and not reduce_motion and u >= 0.0:   # before its pop the die is its landing's (still settling)
			var k: float = 1.0 + (POP_SCALE - 1.0) * sin(PI * u) if u < 1.0 else 1.0
			art.pose(0.0, 0.0, Vector2(k, k), 0.0)
		if t >= float(p.at) + fly:
			shown += int(p.pts)
		var ju: float = (t - float(p.at) - fly) / LAND_JUMP_S
		if ju > 0.0 and ju < 1.0:
			jump = maxf(jump, sin(PI * ju))
		var f: Label = p.float
		if not reduce_motion:
			_point_fly(p, t - float(p.at), trails)
		elif is_instance_valid(f) and is_instance_valid(p.die):
			var v: float = (t - float(p.at)) / POP_FLOAT_S
			var a := 0.0
			if v >= 0.0 and v < 1.0:
				a = clampf(v / 0.15, 0.0, 1.0) * clampf((1.0 - v) / 0.4, 0.0, 1.0)
			f.modulate.a = a
			var r: Rect2 = p.die.get_global_rect()
			var to_fx: Transform2D = fx_layer.get_global_transform().affine_inverse()
			var top: Vector2 = to_fx * Vector2(r.get_center().x, r.position.y)
			var rise: float = 0.0 if reduce_motion else px(POP_FLOAT_PT) * (1.0 - pow(1.0 - clampf(v, 0.0, 1.0), 2.0))
			f.size = Vector2(r.size.x * 2.0, f.get_minimum_size().y)
			f.position = top - Vector2(f.size.x / 2.0, f.size.y + rise)
	if rev.trail != null and is_instance_valid(rev.trail):
		rev.trail.trails = trails
		rev.trail.queue_redraw()
	var cost: Dictionary = rev.get("cost", {})
	# the cost comes as long after its beat as the punch does (above), once the last number is in and read (_pop_plan)
	var paying: bool = not cost.is_empty() and t >= float(cost.at) + (0.0 if reduce_motion else AFTER_FADE) and t < punch
	if paying:
		shown -= int(cost.n)   # Stage 12c: the Whisper's cost, its own step (red until the punch)
	if t >= punch:
		shown = int(rev.big)   # a bonus that is not a die joins at the punch
	if shown != int(rev.shown):
		rev.shown = shown
		ticks += 1
		_dice_fx("tick", 0, 0.03, TICK_DB)
	if is_instance_valid(score_label):
		score_label.text = "+%d" % shown
		var ink: Color = COST_RED if paying else Color.WHITE
		score_label.modulate = Color(ink, clampf(t / 0.1, 0.0, 1.0))
		score_label.pivot_offset = score_label.size / 2.0
		var pu: float = (t - punch) / PUNCH_S
		var k2: float = 1.0 + (PUNCH_SCALE - 1.0) * sin(PI * pu) if pu > 0.0 and pu < 1.0 and not reduce_motion else 1.0
		if not reduce_motion:
			k2 = maxf(k2, 1.0 + (LAND_JUMP - 1.0) * jump)
		score_label.scale = Vector2(k2, k2)
	for art in rev.lows:
		if is_instance_valid(art) and art.material is ShaderMaterial:
			var d: float = clampf((t - float(art.get_meta("dim_from", 0.0))) / DIM_S, 0.0, 1.0)
			art.material.set_shader_parameter("light", lerpf(1.0, _Face.DIM_LIGHT, d))
			art.material.set_shader_parameter("gray", lerpf(0.0, _Face.DIM_GRAY, d))
	if total_box != null and is_instance_valid(total_box):
		var pv: float = clampf((t - punch) / PUNCH_S, 0.0, 1.0)
		var fl: float = 1.0 + PILL_FLASH * (1.0 - pv) if t >= punch else 1.0
		total_box.modulate = Color(fl, fl, fl, clampf((t - punch) / (PUNCH_S * 0.4), 0.0, 1.0))
	var lit: float = clampf((t - span) / AFTER_FADE, 0.0, 1.0)
	for n in [token_row, rev.bottom, title]:   # the page's bottom button, as the page build hid it
		if n != null and is_instance_valid(n):
			n.modulate.a = lit * _rest_a(n)


## #86: pop p's number u seconds after its pop: from its die's top into THIS TURN, easing in, with the later pops' trail.
func _point_fly(p: Dictionary, u: float, trails: Array) -> void:
	var f: Label = p.float
	if not is_instance_valid(f) or not is_instance_valid(p.die) or not is_instance_valid(score_label):
		return
	if u < 0.0:
		f.modulate.a = 0.0
		return
	var inv: Transform2D = fx_layer.get_global_transform().affine_inverse()
	var r: Rect2 = p.die.get_global_rect()
	var src: Vector2 = inv * Vector2(r.get_center().x, r.position.y - _pop_reach(f).y * POINT_SCALE)
	var dst: Vector2 = inv * score_label.get_global_rect().get_center()
	var v: float = clampf(u / POINT_FLY_S, 0.0, 1.0)
	var e: float = v * v   # it leaves slowly, readable, and arrives fast
	var pop: float = 1.0 + (POP_SCALE - 1.0) * sin(PI * clampf(u / POP_S, 0.0, 1.0))
	_pop_place(f, src.lerp(dst, e), POINT_SCALE * pop * lerpf(1.0, 0.75, e))
	f.modulate.a = clampf(u / 0.05, 0.0, 1.0) if u < POINT_FLY_S else 0.0
	trails.append({"src": src, "dst": dst, "v": v, "after": maxf(0.0, u - POINT_FLY_S)})


## The reveal has ended (or was skipped): every piece at rest, the dim dice on the shared dim again.
func _reveal_end() -> void:
	if rev.is_empty():
		return
	_reveal_pose(float(rev.span) + AFTER_FADE)
	for p in rev.pops:
		if is_instance_valid(p.float):
			p.float.queue_free()
			if rev.trail != null and is_instance_valid(rev.trail):
				rev.trail.queue_free()
		var art = p.die.get_meta("pips") if is_instance_valid(p.die) and p.die.has_meta("pips") else null
		if art is _Face:
			art.pose(0.0, 0.0, Vector2.ONE, 0.0)
	for art in rev.lows:
		if is_instance_valid(art):
			art.material = null
			art.dim = true
	if is_instance_valid(score_label):
		score_label.text = "+%d" % int(rev.big)
		score_label.scale = Vector2.ONE
		score_label.modulate = Color.WHITE
		score_label.remove_meta("counting_to")
	if total_box != null and is_instance_valid(total_box):
		total_box.modulate = Color.WHITE
	_dice_fx("", SCORE_BUZZ_MS)
	rev = {}


## A tap while the roll is revealed: the landing and the reveal end at once (Ben's brief: "Tap to skip ends it at once").
func _on_reveal_tap(ev: InputEvent) -> void:
	var down: bool = (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed)
	if down:
		skip_reveal()


func skip_reveal() -> void:
	for tw in land_tweens:
		if tw != null and tw.is_valid():
			tw.custom_step(100.0)
	land_tweens = []
	if rev_tween != null and rev_tween.is_valid():
		rev_tween.custom_step(100.0)
	elif holding:
		_reveal_now(page_gen)


## Plans the pops for the turn page being built: every part of every step since the last page, in order, POP_HOLD_S +
## POP_FLIGHT_S apart (one lands as the next starts). None unless the turn's roll was already shown on a page.
func _pops_prepare() -> void:
	if not pop_run.is_empty():
		_moment()   # a redraw mid-pop: the old page (its number mid-count) is dropped, not faded over this one
		_pops_end(int(pop_run.gen), false)   # this page shows the numbers landed; nothing pops again
	pops_now = []
	pop_seat_at = {}
	if big_turn != s.turn_count or not animate or view != "turn":
		pop_seen = turn_steps.size()
		return
	var at := 0.0
	var seat_free := {}   # 0.38.0d part 3: seat -> when the last pop shown there (the hit on its plate included) is gone
	for k in range(mini(pop_seen, turn_steps.size()), turn_steps.size()):
		var st: Array = turn_steps[k]
		for part in (st[3] if st.size() > 3 else []):
			var n: int = int(part[2])
			if n == 0:
				continue
			var src: String = str(part[0])
			var ref = int(part[1]) if src != "button" else str(part[1])
			if src == "seat":
				# 0.38.0d part 3 (Ben's card "Above plate, one at a time (Recommended)"): one pop at a time on a seat. The
				# first pop from a seat starts with that seat's own pop over its plate (the matching pair, Ben's card
				# "Matching pop (Recommended)"); a later pop from the same seat waits until every earlier one there is
				# gone (in c36 Superiority's −20 sat beside P4's own −20 and read as −40)
				var i: int = int(ref)
				if pop_seat_at.has(i):
					at = maxf(at, float(seat_free.get(i, 0.0)))
				else:
					pop_seat_at[i] = at
					if hit_due.has(i):
						seat_free[i] = at + hit_gone_after(i)
				seat_free[i] = maxf(float(seat_free.get(i, 0.0)), at + POP_HOLD_S + POP_FLIGHT_S)
			pops_now.append({"src": src, "ref": ref, "n": n, "at": at})
			at += POP_HOLD_S + POP_FLIGHT_S
	pop_seen = turn_steps.size()


## When seat i's matching pop starts on this page: its own pop's start, or the first pop's (Tribute paid with a change).
func pop_delay(i: int) -> float:
	if pops_now.is_empty():
		return 0.0
	return float(pop_seat_at.get(i, 0.0))


## 0.38.0d part 3: the pops' clock against seat i's hit's (_skippable: a CPU's moments run at CPU_MOMENT_SPEED, a hit on
## a person, or by a person, at full length). Both are the clocks' speeds; a time on the pops' clock is this times one
## on the hit's.
func pop_hit_ratio(i: int) -> float:
	var k_pop: float = CPU_MOMENT_SPEED if cpu_turn() else 1.0
	var k_hit: float = CPU_MOMENT_SPEED if cpu_turn() and not hit_full(i) else 1.0
	return k_pop / k_hit


## Does seat i's hit run at full length on a CPU's turn (Stage 13b and 13c)?
func hit_full(i: int) -> bool:
	return i < s.seats.size() and (not s.seats[i].cpu or (hit_by >= 0 and hit_by < s.seats.size() and not s.seats[hit_by].cpu))


## How long, on the pops' clock, seat i's matching pop shows from its start (its float gone: _hit_start).
func hit_gone_after(i: int) -> float:
	return (HIT_FLOAT_AT + HIT_FLOAT_S * 0.95 / 0.9) * pop_hit_ratio(i)
func _pop_label(text: String, col: Color) -> Label:
	var fs: int = fpx(POP_TEXT_PT)
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", pop_font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", POP_OUTLINE_COL)
	l.add_theme_constant_override("outline_size", int(round(POP_OUTLINE_PT * pt_k * OUTLINE_SIZE_PER_PX)))
	var a: float = 1.0 - pow(1.0 - POP_SHADOW_ALPHA, 1.0 / float(POP_SHADOW_LAYERS))
	var mid: float = POP_OUTLINE_PT + POP_SHADOW_GROW_PT
	for j in POP_SHADOW_LAYERS:
		var side: float = mid + POP_SHADOW_BLUR_PT * (2.0 * float(j) / float(POP_SHADOW_LAYERS - 1) - 1.0)
		var sh := Label.new()
		sh.text = text
		sh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sh.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.show_behind_parent = true
		sh.add_theme_font_override("font", pop_font)
		sh.add_theme_font_size_override("font_size", fs)
		sh.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		sh.add_theme_color_override("font_outline_color", Color(0, 0, 0, a))
		sh.add_theme_constant_override("outline_size", maxi(1, int(round(maxf(0.0, side) * pt_k * OUTLINE_SIZE_PER_PX))))
		sh.set_meta("pop_shadow", side)
		l.add_child(sh)
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sh.offset_top = POP_SHADOW_DROP_PT * pt_k
		sh.offset_bottom = POP_SHADOW_DROP_PT * pt_k
	return l
func _ink_rect(l: Label) -> Rect2:
	if l.text == "":
		return Rect2()
	var r: Rect2 = _line_ink(l)
	return Rect2(l.get_character_bounds(0).position + r.position, r.size)


## The ink of label l's glyphs (one line, as _ink_rect) from the top left of its line box: needs no layout, so a card can
## space two labels by their ink before they are drawn (0.38.0e step 8, _target_card's name and cost).
func _line_ink(l: Label) -> Rect2:
	if l.text == "":
		return Rect2()
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var key := "%d|%d|%s" % [f.get_instance_id(), fs, l.text]
	if not ink_cache.has(key):
		var tl := TextLine.new()
		tl.add_string(l.text, f, fs)
		var ts := TextServerManager.get_primary_interface()
		var x := 0.0
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for g in ts.shaped_text_get_glyphs(tl.get_rid()):
			var o: Vector2 = g.get("offset", Vector2.ZERO)
			var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
			for q in c.get("points", PackedVector3Array()):
				lo = Vector2(minf(lo.x, x + o.x + q.x), minf(lo.y, o.y + q.y))
				hi = Vector2(maxf(hi.x, x + o.x + q.x), maxf(hi.y, o.y + q.y))
			x += float(g.advance)
		if lo.x == INF:
			push_error("ink: no outlines for ‘%s’; its ink is its line" % l.text)
			ink_cache[key] = Rect2(Vector2.ZERO, tl.get_size())
		else:
			ink_cache[key] = Rect2(Vector2(lo.x, tl.get_line_ascent() + lo.y), hi - lo)
	return ink_cache[key]


## How far pop label l's drawing (its glyphs' ink, the outline and the shadow) reaches up (x) and down (y) from the
## middle of its ink (its pivot: _pop_place), in its own pixels before its scale (times its scale for the drawn reach).
func _pop_reach(l: Label) -> Vector2:
	var half: float = _ink_rect(l).size.y / 2.0
	var outline: float = float(l.get_theme_constant("outline_size")) / OUTLINE_SIZE_PER_PX
	var shadow: float = (POP_OUTLINE_PT + POP_SHADOW_GROW_PT + POP_SHADOW_BLUR_PT) * pt_k
	var drop: float = POP_SHADOW_DROP_PT * pt_k
	return Vector2(half + maxf(outline, shadow - drop), half + maxf(outline, shadow + drop))


## Puts pop label l with the middle of its ink at at (its parent's pixels), scaled k about that middle.
func _pop_place(l: Label, at: Vector2, k: float) -> void:
	l.size = l.get_minimum_size()
	var c: Vector2 = _ink_rect(l).get_center()
	l.pivot_offset = c
	l.position = at - c
	l.scale = Vector2(k, k)


## Where pop label l's ink is centered now (its parent's pixels).
func pop_center(l: Label) -> Vector2:
	return l.position + l.pivot_offset


## Starts the planned pops into score (THIS TURN), which shows from until the first lands.
func _pops_play(score: Label, from: int) -> void:
	_moment()   # the number and the pops move: the old page is dropped, not faded over this one
	var pops: Array = pops_now.duplicate(true)
	var to: int = from
	for p in pops:
		to += int(p.n)
	var drawer := _PopDrawer.new()
	drawer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drawer.set_anchors_preset(Control.PRESET_FULL_RECT)
	drawer.candle = BOARD_POOL_COL
	moment_layer.add_child(drawer)
	for p in pops:
		var l := _pop_label(MatchLog.signed(int(p.n)), BONE if int(p.n) > 0 else DANGER)
		l.set_meta("pop", int(p.n))
		l.modulate.a = 0.0
		moment_layer.add_child(l)
		p["label"] = l
	var span: float = float(pops[-1].at) + POP_HOLD_S + POP_FLIGHT_S + (0.0 if reduce_motion else PUNCH_S)
	pop_run = {"pops": pops, "from": from, "to": to, "score": score, "gen": page_gen, "span": span, "shown": from, "tick_at": -INF, "drawer": drawer, "dimmed": {}}
	# Session #11 (Ben's card "Yes, red like THIS TURN (Recommended)"): a hit on the turn player's own seat (Stage 11d3c,
	# a Spark of Rage out of turn) is known here, before _effects clears hit_due; its plate is red while THIS TURN is
	pop_run["hit_turn"] = int(hit_due.get(s.turn, 0)) < 0
	pops_played += pops.size()
	_pops_total(from)
	score.set_meta("counting_to", to)
	var tw := moment_layer.create_tween()
	var k: float = CPU_MOMENT_SPEED if cpu_turn() else 1.0   # a CPU's moments at its speed (_skippable), not skipped by a tap
	tw.set_speed_scale(k)
	tw.set_meta("speed", k)
	pop_tween = tw
	moment_tweens.append(tw)   # a CPU waits for it (moment_busy); a person's buttons do not
	tw.tween_method(_pops_pose, 0.0, span, span)
	tw.tween_callback(_pops_end.bind(page_gen))


## Lands every pop playing (a tap: _input). True if any were.
func pops_land() -> bool:
	if pop_run.is_empty() or pop_tween == null or not pop_tween.is_valid():
		return false
	pop_tween.custom_step(1000.0)
	return true


## Is a pop playing on this page?
func pops_playing() -> bool:
	return not pop_run.is_empty() and int(pop_run.gen) == page_gen and pop_tween != null and pop_tween.is_valid()


## Where pop p comes from now (global): the seat's dice row, the token paid with, or Feast's die burning away.
func _pop_from(p: Dictionary) -> Vector2:
	match str(p.src):
		"seat":
			var i: int = int(p.ref)
			if i >= 0 and i < panels.size():
				# part 6: the middle of the row's dice as drawn (the union of its shown children), not of a single die
				var row = panels[i].get("roll")
				if row != null and is_instance_valid(row) and row.is_inside_tree() and row.size.x > 0.0:
					var u := Rect2()
					for c in row.get_children():
						if c is Control and c.visible and c.size.x > 0.0:
							u = c.get_global_rect() if u.size == Vector2.ZERO else u.merge(c.get_global_rect())
					return (u if u.size != Vector2.ZERO else row.get_global_rect()).get_center()
				var pl = panels[i].get("plate")
				if pl != null and is_instance_valid(pl) and pl.is_inside_tree() and pl.size.x > 0.0:
					return pl.get_global_rect().get_center()
		"button":
			var b = btn.get(str(p.ref))
			if b != null and is_instance_valid(b) and b.is_inside_tree():
				return b.get_global_rect().get_center()
			if token_row != null and is_instance_valid(token_row):
				return token_row.get_global_rect().get_center()
		"price":   # the −50 on its button (_toll_choice), as the buttons leave
			if toll_out != null and is_instance_valid(toll_out):
				return (toll_out.get_meta("points_art") as Control).get_global_rect().get_center()
			if table_node != null and is_instance_valid(table_node):
				return table_node.get_global_rect().get_center()   # paid with no motion on: no pop plays
		"die":
			if tray != null and is_instance_valid(tray):
				for c in tray.get_children():
					if c.has_meta("gone") and c.size.x > 0.0:
						return c.get_global_rect().get_center()
				return tray.get_global_rect().get_center()
	push_error("the pops: no place for %s" % str(p))
	return score_label.get_global_rect().get_center() if score_label != null and is_instance_valid(score_label) else Vector2.ZERO


## 0.38.0d part 4 (Ben's card "Same rule (Recommended)", as the plate pop's): a pop on a seat's dice row never covers
## that seat's name and score. Since part 6 (Ben, 2026-12-15: the rule protects the name-and-score text itself, not the
## band above the divider) the bottom of the ink of that seat's name and score (the plate's words: _ink_rect) in the
## moments layer's pixels, which the pop's whole reach (its ink, outline and shadow: _pop_reach) stays under; -INF for a
## pop from anywhere else. Where a pop centered on the row would cross it, it is set only as far lower as it must be.
func _pop_top(p: Dictionary) -> float:
	if str(p.src) != "seat":
		return -INF
	var i: int = int(p.ref)
	var pn = panels[i].get("plate") if i >= 0 and i < panels.size() else null
	if pn == null or not is_instance_valid(pn) or not pn.is_inside_tree() or pn.size.x <= 0.0:
		return -INF
	var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
	var bottom := -INF
	for w in pn.find_children("*", "Label", true, false):
		if w.is_visible_in_tree() and w.text != "":
			bottom = maxf(bottom, (inv * (w.get_global_transform() * _ink_rect(w))).end.y)
	if bottom == -INF:
		push_error("the pops: seat %d's plate has no words; its pops stay under the whole plate" % (i + 1))
		return (inv * pn.get_global_rect()).end.y
	return bottom


## Part 6: the words of the token for key (its lettering, not its frame), or null.
func _token_words(key: String) -> Control:
	var b = btn.get(key)
	if b == null or not is_instance_valid(b) or not b.has_meta("lettering"):
		return null
	var w = b.get_meta("lettering")
	return w if w != null and is_instance_valid(w) else null


## Part 6: how far a token's words are dimmed u seconds into the pop paid with it (0 not, 1 to POP_TOKEN_DIM): down with
## its fade-in, easing out; back over its flight, easing in. Reduce Motion: at once while it shows, back when it has faded.
func _token_dim_at(u: float) -> float:
	if u < 0.0:
		return 0.0
	if reduce_motion:
		return 1.0 if u < POP_HOLD_S + POP_FLIGHT_S else 0.0
	if u < POP_HOLD_S:
		var x: float = clampf(u / POP_TOKEN_DIM_S, 0.0, 1.0)
		return 1.0 - (1.0 - x) * (1.0 - x)
	var y: float = clampf((u - POP_HOLD_S) / POP_TOKEN_DIM_S, 0.0, 1.0)
	return 1.0 - y * y


## The pops at T seconds from their start.
func _pops_pose(T: float) -> void:
	if pop_run.is_empty() or int(pop_run.gen) != page_gen:
		return
	var score: Label = pop_run.score
	if not is_instance_valid(score):
		return
	var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
	var dst: Vector2 = inv * score.get_global_rect().get_center()
	var land: float = POP_HOLD_S + POP_FLIGHT_S
	var shown: int = int(pop_run.from)
	var punch := 1.0
	var paying := false
	var trails: Array = []
	var dims := {}   # part 6: a token's words -> how far they are dimmed now (0 not, 1 to POP_TOKEN_DIM)
	var light := 0.0   # 0.38.0e item 8: Reduce Motion's light on THIS TURN (0 none, 1 at its brightest)
	for p in pop_run.pops:
		var l: Label = p.label
		var u: float = T - float(p.at)
		var n: int = int(p.n)
		if str(p.src) == "button":
			var w: Control = _token_words(str(p.ref))
			if w != null:
				dims[w] = maxf(float(dims.get(w, 0.0)), _token_dim_at(u))
		if reduce_motion:
			if u >= POP_HOLD_S:
				shown += n   # THIS TURN takes it as it fades
				light = maxf(light, _reduce_light_at(u - POP_HOLD_S))
		elif u >= land:
			var c: float = clampf((u - land) / PUNCH_S, 0.0, 1.0)
			var steps: int = maxi(1, int(ceil(absf(n) / float(maxi(1, SCORE_COUNT_STEP)))))
			shown += int(round(float(n) * floor(c * steps + 0.0001) / float(steps)))
			if c < 1.0:
				punch = 1.0 + (PUNCH_SCALE - 1.0) * sin(PI * c)
				paying = paying or n < 0
		if not is_instance_valid(l):
			continue
		if u < 0.0:
			l.modulate.a = 0.0
			continue
		var src: Vector2 = inv * _pop_from(p)
		var top: float = _pop_top(p)
		if top > -INF:
			# never over the seat's name and score (its reach at the swell's largest, POP_SCALE); centered on the row
			# unless that would cross them, and then only as far down as it must (part 6; the push is kept for the tests)
			l.size = l.get_minimum_size()
			var low: float = top + _pop_reach(l).x * POP_SCALE
			l.set_meta("pop_push", maxf(0.0, low - src.y))
			src.y = maxf(src.y, low)
		var at: Vector2 = src
		var a := 1.0
		var k := 1.0
		if reduce_motion:
			a = clampf(u / POP_S, 0.0, 1.0) if u < POP_HOLD_S else clampf(1.0 - (u - POP_HOLD_S) / POP_FLIGHT_S, 0.0, 1.0)
		else:
			a = clampf(u / 0.08, 0.0, 1.0) if u < land else 0.0
			if u < POP_S:
				k = 1.0 + (POP_SCALE - 1.0) * sin(PI * u / POP_S)
			var v: float = clampf((u - POP_HOLD_S) / POP_FLIGHT_S, 0.0, 1.0)
			if u > POP_HOLD_S:
				var e: float = v * v   # easing in: it leaves slowly and arrives fast
				at = src.lerp(dst, e)
				k = lerpf(1.0, 0.75, e)
				trails.append({"src": src, "dst": dst, "v": v, "after": maxf(0.0, u - land)})
		_pop_place(l, at, k)
		l.modulate.a = a
	for w in dims:
		w.modulate.a = lerpf(1.0, POP_TOKEN_DIM, float(dims[w]))
		pop_run.dimmed[w] = true
	var d: Control = pop_run.drawer
	if is_instance_valid(d):
		d.trails = trails
		d.trail_n = POP_TRAIL_N
		d.trail_s = POP_TRAIL_S
		d.queue_redraw()
	if shown != int(pop_run.shown):
		pop_run.shown = shown
		if T - float(pop_run.tick_at) >= TICK_GAP - 0.0001:
			pop_run.tick_at = T
			ticks += 1
			_dice_fx("tick", 0, 0.03, TICK_DB)
	score.text = _sgn(shown)
	_pops_total(shown, {}, paying and bool(pop_run.get("hit_turn", false)))
	score.modulate = COST_RED if paying else Color.WHITE
	if light > 0.0:
		var b: float = lerpf(1.0, REDUCE_LIGHT, light)
		score.modulate = Color(b, b, b, 1.0)
	score.pivot_offset = score.size / 2.0
	score.scale = Vector2(punch, punch) if not reduce_motion else Vector2.ONE


## 0.38.0e item 1 (Ben's card "Step as each pop lands (Recommended)"): TOTAL and the turn player's own plate show the
## points before the roll plus what THIS TURN shows now, so they change at the moment THIS TURN takes each amount (and
## count with it through its punch) and the bar never disagrees with itself (b03 showed +90 beside 820 until the −50
## landed). Rival plates keep their own count (_show_points). run: the pops (pop_run, or the run just ended).
## red: the plate in COST_RED (a hit on the turn player's own seat landing in THIS TURN while it is red, _pops_pose).
func _pops_total(this_turn: int, run := {}, red := false) -> void:
	var r: Dictionary = run if not run.is_empty() else pop_run
	if r.is_empty() or int(r.gen) != page_gen:
		return
	_follow_total(this_turn, red)


## A count of THIS TURN started on this page (gen) or stepped to this_turn: TOTAL and the plate follow it; a count
## from a page since dropped changes nothing.
func _count_follow(gen: int, this_turn: int) -> void:
	if gen != page_gen:
		return
	count_run = {"gen": gen, "shown": this_turn}
	_follow_total(this_turn)


func count_running() -> bool:
	return not count_run.is_empty() and int(count_run.gen) == page_gen


## TOTAL and the turn player's plate as the points before the roll plus this_turn (THIS TURN as shown now); the plate
## red (COST_RED) or bone, TOTAL's color left as it is (bone).
func _follow_total(this_turn: int, red := false) -> void:
	var total: int = roll_before + this_turn
	if text != null and is_instance_valid(text) and text.has_meta("from_line"):
		text.text = str(total)
	var i: int = s.turn
	if i < panels.size() and panels[i] is Dictionary and panels[i].has("points") and is_instance_valid(panels[i].points):
		panels[i].points.text = str(total)
		panels[i].points.modulate = COST_RED if red else Color.WHITE
		while seen_points.size() <= i:
			seen_points.append(total)
		seen_points[i] = total


## Item 8: Reduce Motion's light on THIS TURN w seconds after it took an amount: up over the first tenth of
## REDUCE_LIGHT_S, back down over the rest (easing out), 0 outside it.
func _reduce_light_at(w: float) -> float:
	var up: float = REDUCE_LIGHT_S * 0.1
	if w < 0.0 or w >= REDUCE_LIGHT_S:
		return 0.0
	if w < up:
		return w / up
	var d: float = (w - up) / maxf(0.001, REDUCE_LIGHT_S - up)
	return (1.0 - d) * (1.0 - d)


## The pops have landed (or a tap landed them): the number whole, the pops gone.
func _pops_end(gen: int, buzz := true) -> void:
	if pop_run.is_empty() or int(pop_run.gen) != gen:
		return
	var run := pop_run
	pop_run = {}
	var score: Label = run.score
	if is_instance_valid(score):
		score.text = _sgn(int(run.to))
		score.scale = Vector2.ONE
		_pops_total(int(run.to), run)
		score.modulate = Color.WHITE
		score.remove_meta("counting_to")
	for p in run.pops:
		if is_instance_valid(p.label):
			p.label.queue_free()
	for w in run.get("dimmed", {}):
		if is_instance_valid(w):
			w.modulate.a = 1.0   # part 6: a token's words come back whole however the pops end (landed, a tap, a rebuild)
	if is_instance_valid(run.drawer):
		run.drawer.queue_free()
	if buzz:
		_dice_fx("", SCORE_BUZZ_MS)


## A face's pose at v (0 to 1 of ANIM_DIE), cast where it lies (Stage 8f): in the first DIE_FORM_PART it forms, a touch
## larger (DIE_CAST_SCALE) and tilted, coming down to its size as it meets the felt (gathering speed, so it lands with
## weight; its shadow forms under it, never sliding); then it is squashed (DIE_SQUASH) and settles: back to square, past
## it by DIE_REBOUND of the squash, and to rest, its tilt overshooting a little and coming back. Ends exactly at rest. It
## never leaves its place (no rise). tilt0: its tilt at the start.
func _die_pose(v: float, art: _Face, tilt0: float) -> void:
	if not is_instance_valid(art):
		return
	var f: float = clampf(DIE_FORM_PART, 0.05, 0.95)
	if v >= 1.0:
		art.pose(0.0, 0.0, Vector2.ONE, 0.0)
	elif v < f:
		var u: float = v / f
		var e: float = u * u   # slow as it forms, fastest as it meets the felt
		var sc: float = lerpf(DIE_CAST_SCALE, 1.0, e)
		art.pose(0.0, lerpf(tilt0, -tilt0 * DIE_TILT_BACK, e), Vector2(sc, sc), 1.0 - e)
	else:
		var w: float = (v - f) / (1.0 - f)
		art.pose(0.0, -tilt0 * DIE_TILT_BACK * (1.0 - w) * cos(w * PI * 0.5), Vector2.ONE + (DIE_SQUASH - Vector2.ONE) * settle_curve(w, DIE_REBOUND), 0.0)



## The dice on a seat's row: rolled dice only (not unrolled outlines, not a bought die waiting for next turn).
func n_dice(i: int) -> Array:
	return panels[i].roll.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0 and not c.is_queued_for_deletion())


# ---- 0.30.0: everything happens on the turn screen (docs/layout-mock, docs/layout-audit.md)

## What a window shows while an ability is armed: {target} (tap it to fire, with a badge saying what it does), {choose}
## (Strike or Deal: its two choices on it), or {why} (greyed, the reason). {} if nothing. (A {picked} state, Entangling
## Allure's, was deleted in Stage 11e: nothing reached it after Allure went in Stage 11d1.)
func _arm_info(i: int) -> Dictionary:
	if act.is_empty() or view != "turn":
		return {}
	var k := act_key()
	var by: int = act.by
	var a: Dictionary = act.args
	if i == by:
		return {}
	if act.key == "grasp" and not a.has("key"):
		return {}
	match k:
		"strike", "deal", "bite", "aura", "spark", "whisper", "charm":
			if a.has("target"):
				return {"choose": true} if a.target == i and ["strike", "deal"].has(k) else {}
			if ["spark", "whisper"].has(k) and s.seats[i].last_roll.is_empty():
				return {"why": "No roll yet"}
			var why := Rules.block(s, act.key, act_args({"target": i}))
			if why != "":
				return {"why": _short(k, why)}
			return {"target": true, "badge": _badge_words(k, i)}
	return {}


## A target's badge: what firing on this window does, in a few words.
func _badge_words(k: String, i: int) -> String:
	var by: int = act.by
	var q = s.seats[i]
	var sup: int = int(s.cfg.superiority_loss) if q.sin == "pride" and q.armed and not q.purgatory else 0
	var cost: int = 0 if act.key == "grasp" else Rules.cost_now(s, by, act.key)
	match k:
		"bite":
			var stolen: int = Rules.bite_steal_for(s, by, i)   # Stage 11d1: 20 plus a fifth of their lead, at most 50
			return "you %s, %s\u00a0−%d" % [_sgn(stolen - cost - sup), seat_tag(i), stolen]   # the player and their loss on one line
		"aura":
			return "you %s, %s\u00a0slowed" % [_sgn(int(s.cfg.aura_gain) - cost - sup), seat_tag(i)]
		"strike":
			return "−%d or a die" % int(s.cfg.strike_loss)
		"deal":
			return "pay %d or a die" % int(s.cfg.deal_pay)
		"charm":
			return "borrow a die" if sup == 0 else "borrow a die\nyou −%d" % sup
		"spark":
			# read by whoever holds the phone (on another's turn, not Wrath): names, never "you" or "their"; what an armed
			# Pride's Superiority costs on a line of its own, and nothing when it costs nothing
			var words := "reroll %d" % q.last_roll[_spark_die(i)]   # under the seat's own window: the seat is where it is shown
			if sup > 0:
				words += "\n%s −%d" % ([sin_name(by), sup] if by != s.turn else ["you", sup])
			return words
		"whisper":
			var best := Rules.whisper_best(s, by, i, act.key == "grasp")
			if best.is_empty():
				return ""
			var gave: int = s.seats[by].last_roll[best[0]]
			var got: int = q.last_roll[best[1]]
			var gain: int = Rules.face_score(s.cfg, got) - Rules.face_score(s.cfg, gave)
			if Rules.whisper_costs(s, by, act.key == "grasp"):
				# Stage 11d2 (Ben's card "Warn, still allow (Rec.)"): a swap that leaves the roll falling still costs 50 and is
				# still allowed; its badge warns before the tap
				if not Rules.whisper_saves(s, by, gave, got, act.key == "grasp"):
					return "−%d, still Purgatory" % int(s.cfg.whisper_save_cost)
				return "−%d: your %d for %d" % [int(s.cfg.whisper_save_cost), gave, got]   # Stage 11d1: a swap on a falling roll
			return ("+%d: " % gain if gain > 0 else "") + "your %d for %d" % [gave, got]
	return ""


## What using an ability would do, for its row.
func _row_out(key: String) -> String:
	var by: int = s.turn
	var p = s.seats[by]
	var cfg: Dictionary = s.cfg
	var c: int = Rules.cost_now(s, by, key)
	var pay := "Free: " if Rules.free_attack(s, by, key) else ("−%d: " % c if c > 0 else "")
	match key:
		"spark":
			return "They reroll their %d" % _spark_face()
		"strike":
			return pay + "they lose %d or lend a die" % int(cfg.strike_loss)
		"deal":
			return pay + "pay %d or lend a die" % int(cfg.deal_pay)
		"whisper":
			if Rules.whisper_costs(s, by):
				return "−%d: your lowest for a higher die" % int(cfg.whisper_save_cost)
			return "your lowest for a higher die"
		"charm":
			return pay + "borrow a die for your next turn"
		"glance":
			var gp := Rules.glance_pick(s, by)
			return glance_words(by, gp) if not gp.is_empty() else "copy the highest die"
		"grasp":
			var names := []
			for k in _grasp_options():
				names.append(SHORT.get(k, k))
			return pay + "copy " + (", ".join(names) if not names.is_empty() else "a free ability")
		"hubris":
			var bar := Rules.hubris_target(s)
			return "Beat %d: about %d%%, +%d or 0" % [bar, hubris_odds(p.dice, bar, p.lethargic), int(cfg.hubris_win_add)]
		"superiority":
			return pay + "first attacker loses %d" % int(cfg.superiority_loss)
		"feast":
			var j := _feast_die(by)
			return "+%d, your %d leaves the game" % [int(cfg.feast_gain), p.last_roll[j]] if j >= 0 else "+%d for a 4,\u00a05,\u00a0or\u00a06" % int(cfg.feast_gain)
		"bite":
			# Stage 11d1: the steal grows with the target's lead: the range over the players it could bite now
			var take := bite_range(by)
			if Rules.free_attack(s, by, key):
				return "Free: take %s from a player" % take
			return "pay %d, take %s from a player" % [c, take]
		"aura":
			return pay + "they roll worse, you +%d" % int(cfg.aura_gain)
		"tribute":
			return "Always on: %s of what others gain from abilities" % Rules.part_word(int(cfg.tribute_part))
		"drip":
			return "Always on: +%d under %d" % [int(cfg.drip_gain), int(cfg.drip_under)]
	return ""


## The chance that n dice score more than bar (a roll of only 1-3 scores nothing and is not a win).
## lethargic: under Lethargic Aura the first die is rolled twice and the lower kept (game/rules.gd, roll), so face f
## comes up with chance (13 - 2f)/36 on that die.
## A roll that falls into Purgatory (Rules.falls: 70% of its dice on 1 to 3, Stage 11d1) scores nothing and is not a win.
func hubris_odds(n: int, bar: int, lethargic := false) -> int:
	var dist := {Vector2i(0, 0): 1.0}   # (score, dice showing 1 to 3): chance
	for k in n:
		var next := {}
		for key in dist:
			for f in range(1, 7):
				var v := Vector2i(key.x + Rules.face_score(s.cfg, f), key.y + (1 if f <= int(s.cfg.low_max) else 0))
				var w: float = (13.0 - 2.0 * f) / 36.0 if k == 0 and lethargic else 1.0 / 6.0
				next[v] = next.get(v, 0.0) + dist[key] * w
		dist = next
	var p := 0.0
	for key in dist:
		if key.x > bar and key.x > 0 and key.y * 100 < int(s.cfg.fall_pct) * n:
			p += dist[key]
	return int(round(p * 100.0))


## What Green-Eyed Glance would copy from the die at gp ([seat, index]), in words (Stage 11d1: one pip less out of
## Purgatory): "copy P2's 6 as a 5"; in Purgatory, or when the pip less is the same face, "copy P2's 2".
func glance_words(by: int, gp: Array) -> String:
	var seen: int = s.seats[gp[0]].last_roll[gp[1]]
	var face := Rules.glance_face(s, by, seen)
	return "copy %s’s %d" % [seat_name(gp[0]), seen] + ("" if face == seen else " as a %d" % face)


## What Voracious Bite would steal now (Stage 11d1: 20 plus a fifth of the target's lead, at most 50), over the players
## it could bite: "20" when it is the same for all, else "20 to 40".
func bite_range(by: int) -> String:
	var lo := 1 << 30
	var hi := -1
	for i in s.seats.size():
		if i == by or Rules.block(s, "bite", {"target": i}) != "":
			continue
		var v := Rules.bite_steal_for(s, by, i)
		lo = mini(lo, v)
		hi = maxi(hi, v)
	if hi < 0:
		return str(int(s.cfg.bite_steal))
	return str(lo) if lo == hi else "%d to %d" % [lo, hi]


## Round 4: while an ability is armed, the hint says in one sentence what it does.
func _armed_hint() -> String:
	var p = s.seats[s.turn]
	var k := act_key()
	var a: Dictionary = act.args
	var turns := func(n: int) -> String: return loan_words(n, "your")
	if act.key == "grasp" and not a.has("key"):
		var c: int = Rules.cost_now(s, s.turn, "grasp")
		return "Pick an ability to copy%s." % ((" for %d" % c) if c > 0 else "")
	match k:
		"feast":
			var j := _feast_die(s.turn)
			if act.key == "grasp" and j >= 0:
				# 0.38.0d (c73): a Grasp copy's net, as its button says ("+50 after Grasp")
				return "Give up your %d and gain %d after Grasp." % [p.last_roll[j], int(s.cfg.feast_gain) - Rules.cost_now(s, s.turn, "grasp")]
			return "Give up your %d and gain %d." % [p.last_roll[j], int(s.cfg.feast_gain)] if j >= 0 else ""
		"superiority":
			return "The first player who uses an ability on you loses %d." % int(s.cfg.superiority_loss)
		"bite":
			return "Tap a player to steal %d, plus a fifth of their lead (%d\u00a0at\u00a0most)." % [int(s.cfg.bite_steal), int(s.cfg.bite_max)]
		"aura":
			return "Tap a player. You gain %d, and next turn they roll one die twice and keep the lower." % int(s.cfg.aura_gain)
		"whisper":
			if Rules.whisper_costs(s, s.turn, act.key == "grasp"):
				return "Tap a player to swap dice. This roll sends you to Purgatory, so it costs %d." % int(s.cfg.whisper_save_cost)
			return "Tap a player to swap your lowest die for their highest before your roll scores."
		"spark":
			return "Tap a player with a 5 or 6 to make them reroll it."
		"strike", "deal":
			var lose := ("lose %d" if k == "strike" else "pay you %d") % int(s.cfg.strike_loss if k == "strike" else s.cfg.deal_pay)
			if a.has("target"):
				return "%s chooses on the table: %s, or lend you a die %s." % [seat_name(a.target), lose, turns.call(int(s.cfg[k + "_rounds"]))]
			var n_turns: int = int(s.cfg[k + "_rounds"])
			return "Tap a player. They %s or lend you a die for %s." % [lose, "1 turn" if n_turns == 1 else "%d turns" % n_turns]
		"charm":
			return "Tap a player to borrow a die %s." % turns.call(int(s.cfg.charm_rounds))
		"hubris":
			return "Beat %d and your roll scores %d more. If you don’t, it scores 0." % [Rules.hubris_target(s), int(s.cfg.hubris_win_add)]
		"glance":
			var gp := Rules.glance_pick(s, s.turn)
			if gp.is_empty():
				return ""
			var seen: int = s.seats[gp[0]].last_roll[gp[1]]
			var face := Rules.glance_face(s, s.turn, seen)
			# 0.38.0c (audit row 5): the one-pip-less rule said where it applies (not in Purgatory: Rules.glance_face)
			if face < seen:
				return "Your die copies %s %d as a %d." % [poss_to(gp[0]), seen, face]
			return "Your die copies %s %d." % [poss_to(gp[0]), seen]
	return ""


## A change of points as the screen writes it: +20, -20, and 0 (never +0).
## How far a text's ink starts right of where it is drawn (pixels): its first glyph's outline, at this pixel size. The
## big number is placed by its ink (Stage 11d2b), so "+90", "740" and "0" all start on the figure.
func _ink_left(font: Font, text: String, size_px: int) -> float:
	if text == "":
		return 0.0
	var tl := TextLine.new()
	tl.add_string(text, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var gl: Array = ts.shaped_text_get_glyphs(tl.get_rid())
	if gl.is_empty():
		return 0.0
	var g0: Dictionary = gl[0]
	var c: Dictionary = ts.font_get_glyph_contours(g0.font_rid, g0.font_size, g0.index)
	var x := INF
	for p in c.get("points", PackedVector3Array()):
		x = minf(x, p.x)
	if x == INF:
		push_error("the table: no outline for the first glyph of ‘%s’; its ink is placed by its box" % text)
		return 0.0
	return x + float(g0.get("offset", Vector2.ZERO).x)


func _sgn(n: int) -> String:
	return "0" if n == 0 else MatchLog.signed(n)


## The one line over the rows, only when it says something new.
func _hint_now(any_ability: bool) -> String:
	var p = s.seats[s.turn]
	var fl := Rules.final_leader(s)
	if not act.is_empty() and act.by != s.turn:
		return "Tap a window with a 5 or 6." if act.by == lone_human() else "%s: tap a window with a 5 or 6." % seat_name(act.by)
	if p.purgatory and s.phase != Rules.FATE and s.phase != Rules.OVER and not p.last_roll.is_empty():
		if Rules.owes(s) and name_to(s.turn, true) == "You":
			return toll_line()
		# 0.38.0c (audit row 15): the fall or the stay said in words (purg_line; it was "All low." / "Still in.")
		return purg_line(s.turn, roll_purg)
	if not act.is_empty() and act.by == s.turn:
		var ah := _armed_hint()
		if ah != "":
			# 0.38.0c (audit row 19): a free attack armed says why it is free (its token said "40 points" before the roll,
			# then FREE with no reason when tapped at once: the cost line only shows while nothing is armed), where the
			# two lines hold it
			var why := free_reason(act_key())
			if why != "" and not cpu_turn() and hint_lines(ah) > 0 and hint_holds(ah + " " + why):
				ah += " " + why
			return ah
	if act.is_empty():
		for w in s.seats.size():
			if spark_named(w) == s.turn:
				# 0.38.0c (audit row 17): a seat is named, never by its Sin ("Wrath may Spark ...")
				return "%s may Spark your %d before you end your turn." % [seat_name(w), p.last_roll[_spark_die(s.turn)]]
	if s.phase == Rules.FATE and p.purgatory:
		return "Roll at least one 1,\u00a02,\u00a0or\u00a03 to get out."
	if s.phase == Rules.SWAP and act.is_empty():
		return "Swap a die before scoring, or score the roll."
	for l in s.loans:
		if l.taker == s.turn:
			var after: int = l.left - (0 if l.fresh else 1)
			var when := "after this turn" if after <= 0 else ("after your next turn" if after == 1 else "after %d more turns" % after)
			if l.get("rolled", false):
				return "The ringed die is %s’s. It goes back %s." % [seat_name(l.owner), when]
			# not yet rolled: it waits in its dashed slot, FROM Pn (Stage 7e B2)
			return "%s’s die joins %s roll. It goes back %s." % [seat_name(l.owner), "this" if s.phase == Rules.FATE else "your next", when]
	if fl >= 0 and (s.phase == Rules.FATE or s.phase == Rules.GAMBIT):
		return "You hold the score to beat." if need_to_win(s.turn) == 0 else "You need %d more to win." % need_to_win(s.turn)
	# round 1 (Stage 11d2, the round-1 plate's two hint lines as mocked, lock_*.png): roll, then buy or end
	if act.is_empty() and not Rules.awake(s):
		if s.phase == Rules.FATE:
			return "Round %d: roll your dice. Abilities open in round %d." % [s.round_number, int(s.cfg.abilities_round)]
		if s.phase == Rules.GAMBIT:
			if Rules.max_buy(s) > 0:
				return "Round %d: buy a die for %d, or end your turn." % [s.round_number, int(s.cfg.die_cost)]
			return "Round %d: end your turn." % s.round_number
	# the next step, in plain words, every turn (Stage 10b4, polish audit quick win 1; it was round 1 only)
	if act.is_empty():
		if s.phase == Rules.FATE:
			return "Roll your dice."
		if s.phase == Rules.GAMBIT:
			return next_step()
	return ""


## What the turn player can do now in their Gambit Phase, as the hint says it: "Buy a die, use an ability, or end your
## turn." with only the parts that are open (a buy, an ability with a button that is not refused).
func next_step() -> String:
	var p = s.seats[s.turn]
	var can_buy: bool = Rules.max_buy(s) > 0
	var can_use := false
	if Sins.INFO.has(p.sin):
		for tk in ["t1", "t2"]:
			var key: String = Sins.INFO[p.sin][tk].key
			can_use = can_use or (not Sins.PASSIVE.has(key) and Rules.block(s, key) == "")
	if can_buy and can_use:
		return "Buy a die, use an ability, or end your turn."
	if can_buy:
		return "Buy a die, or end your turn."
	if can_use:
		return "Use an ability, or end your turn."
	return "End your turn."


## A ring on a die: Purgatory's red on the low dice, a borrowed die's blue, the gold of the die that frees you.
## Session 11 (review_s10: b24's freeing die washed out to 2.4 : 1, c43's Spark die tinted across its face): a painted
## face is drawn behind its die's panel (show_behind_parent, so a ring is its outline over the face's edge), and a
## StyleBoxFlat's shadow is a filled shape: on the die's own box (the layout v2 branch, the one the page draws) or on a
## ring drawn after the face, a glow covered the whole face at its alpha. The glow is its own box, behind the die's panel
## and before the face, so only its reach outside the opaque face shows.
func _ring_glow(d: Control, color: Color, alpha: float, size: int, radius: int) -> void:
	var g := Panel.new()
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.show_behind_parent = true
	var gb := _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, radius, Vector2(0, 0))
	gb.shadow_color = Color(color, alpha)
	gb.shadow_size = size
	g.add_theme_stylebox_override("panel", gb)
	g.set_meta("ring_glow", true)
	d.add_child(g)
	d.move_child(g, 0)


func _ring(d: Control, color: Color, width: int, glow := false) -> void:
	if pt_on and d is Panel and d.get_theme_stylebox("panel") is StyleBoxFlat:
		# layout v2: the die's own outline takes the colour (no second box); Purgatory's sequence tweens it in
		var own: StyleBoxFlat = d.get_theme_stylebox("panel").duplicate()
		d.set_meta("ring_from", own.border_color if own.border_width_left > 0 else Color(color, 0.0))
		own.border_color = color
		own.set_border_width_all(width)
		if glow and d.has_meta("pips") and d.get_meta("pips") is _Face:
			_ring_glow(d, color, 0.45, px(4), own.corner_radius_top_left)   # session 11: under the face, never over it
		elif glow:
			own.shadow_color = Color(color, 0.45)
			own.shadow_size = px(4)
		d.add_theme_stylebox_override("panel", own)
		d.set_meta("ringed", own)
		return
	var r := Panel.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rad: int = maxi(2, int(d.custom_minimum_size.x * 0.12))
	if pt_on:
		rad = 4 if d.custom_minimum_size.x < px(30) else 10   # layout v2: the dice's own corner (points)
	var sb := _box(Color(0, 0, 0, 0), color, width, rad, Vector2(0, 0))
	var faced: bool = d.has_meta("pips") and d.get_meta("pips") is _Face
	if glow and faced:
		_ring_glow(d, color, 0.55, maxi(2, int(d.custom_minimum_size.x * 0.18)), rad)
	elif glow:
		sb.shadow_color = Color(color, 0.55)
		sb.shadow_size = maxi(2, int(d.custom_minimum_size.x * 0.18))
	r.add_theme_stylebox_override("panel", sb)
	r.set_meta("ring", true)
	d.add_child(r)
	d.set_meta("ringed", r)


## A borrowed die in the tray: ringed blue, tagged with its lender and the turns left.
## The die Feast will give up, while Feast is armed: a bone frame 4 points outside it and a bone tag under it, one line,
## saying what happens and what it gains ("GONE +90": since Stage 11d1 the die leaves the game).
func _feast_tag(d: Control) -> void:
	d.set_meta("feast_pick", true)
	var frame := Panel.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), BONE, px(3), 12, Vector2.ZERO))
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -px(4)
	frame.offset_top = -px(4)
	frame.offset_right = px(4)
	frame.offset_bottom = px(4)
	frame.set_meta("feast_frame", true)
	d.add_child(frame)
	var tag_pt := 13.0 if pt_on else 11.0
	var fs: int = px(tag_pt)
	var gain := int(s.cfg.feast_gain)
	# outside the die (Stage 7e, audit 3.3: across its top it hid the upper pips, so a 4 read as a 2): one line, at
	# least as wide as the die, centered on it. Under the die since 0.38.0b: above it, the band over the row holds the
	# Feast confirm row on the felt since Stage 12, which hid the tag's upper half (the 0.38.0 recheck, c05 and c73);
	# under the row is the felt's foot, empty while Feast is armed
	var words := "GONE +%d" % gain   # Stage 11d1: the fed die leaves the game (it went to the pot)
	var pc := _die_tag(BONE)
	var lab := _cinzel_label(words, tag_pt, Kit.ink("button"), true)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(lab)
	pc.set_meta("feast_words", words)
	d.add_child(pc)
	var tag_h: float = _feast_tag_h()
	var half: float = maxf(d.custom_minimum_size.x, cinzel_bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 2.0 * px(3) + px(4)) / 2.0
	pc.anchor_left = 0.5
	pc.anchor_right = 0.5
	pc.anchor_top = 1.0
	pc.anchor_bottom = 1.0
	pc.offset_left = -half
	pc.offset_right = half
	pc.offset_top = px(FEAST_TAG_GAP)   # clear of the bone frame 4 points outside the die
	pc.offset_bottom = pc.offset_top + tag_h



## The Feast tag's height, pixels.
func _feast_tag_h() -> float:
	var lab := _cinzel_label("GONE", 13.0 if pt_on else 11.0, Kit.ink("button"), true)
	var h: float = lab.get_minimum_size().y + 2.0 * px(TAG_PAD_Y)
	lab.free()
	return h


func _die_tag(rim: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	if pt_on:
		Kit.panel(pc, "inset_wood", Vector2(px(3), px(TAG_PAD_Y)), rim, 1.0, Color.WHITE, Kit.SLIM_TAG * pt_k)   # words clear of the rim, top and bottom (audit 3.3)
	else:
		pc.add_theme_stylebox_override("panel", _box(PANEL, rim, px(1), px(4), Vector2(px(3), 0)))   # the old pages (no device reaches them)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.clip_contents = true
	pc.set_meta("die_tag", true)
	return pc


## A loan tag's height with these words, pixels: their ink, TAG_ROOM_PT and the rim above and below.
func _loan_tag_h(words: String) -> float:
	var ink: Vector2 = _ink_v(words, cinzel_bold, fpx(13.0))
	return ceilf(ink.x + ink.y - 2.0 + 2.0 * (Kit.SLIM_TAG * RIM_TEX_PX + TAG_ROOM_PT) * pt_k) + px(1)   # less the glyph pictures' clear pixel, top and bottom (#125)


## 0.38.0e item 3 (Ben's card "'P2' tag, full-size face (Recommended)", and "A: below the ring (Recommended)",
## build/main_screen/build038e/loan_die/q19_loan_die_compare.png, middle): the borrowed die is full size, its face as big
## as the other dice's, in the orange ring every ringed die wears (px(2)); its tag says only the lender ("P2"; YOU on a
## CPU's row, Stage 13b) and hangs LOAN_TAG_GAP under the die, centered, in the felt below the row. The tag keeps
## TAG_ROOM_PT between its words' ink and its rim (item 7, rule 165): it is sized from the ink. The turns left are in
## the hint (loan_hint) and on the seat card. Until 0.38.0e the tag sat inside the die across its foot and the face
## shrank above it (c16: about half size).
func _loan_tag(d: Control, l: Dictionary) -> void:
	_ring(d, BORROWED, px(2))
	# the ring hugs the full-size face from outside ("the ring never crosses the face"): its border drawn in the
	# stylebox's expand margin, so the face keeps a plain die's size (StyleBoxFlat.expand_margin_*, documented)
	var rg = d.get_meta("ringed") if d.has_meta("ringed") else null
	if rg is StyleBoxFlat:
		rg.set_expand_margin_all(rg.border_width_left)
		rg.set_corner_radius_all(rg.corner_radius_top_left + rg.border_width_left)
	var words := tag_to(l.owner).to_upper()
	var fs: int = fpx(13.0)
	var pc := _die_tag(BORROWED)
	Kit.panel(pc, "inset_wood", Vector2.ZERO, BORROWED, 1.0, Color.WHITE, Kit.SLIM_TAG * pt_k)   # sized from the ink below, no pad
	var lab := _cinzel_label(words, 13.0, Kit.ink("button"), true)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(lab)
	d.add_child(pc)
	var rim_pt: float = Kit.SLIM_TAG * RIM_TEX_PX   # the tag's drawn rim, points (as TAG_RIM_PT for a strip's)
	var edge: float = (rim_pt + TAG_ROOM_PT) * pt_k
	var w: float = ceilf(cinzel_bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 2.0 * edge) + px(1)
	var h: float = _loan_tag_h(words)
	pc.anchor_left = 0.5
	pc.anchor_right = 0.5
	pc.anchor_top = 1.0
	pc.anchor_bottom = 1.0
	pc.offset_left = -round(w / 2.0)
	pc.offset_right = pc.offset_left + w
	pc.offset_top = px(2) + px(LOAN_TAG_GAP)   # under the ring's foot (its border, drawn outside the die)
	pc.offset_bottom = pc.offset_top + h
	_center_tag_ink(lab, h / pt_k, cinzel_bold, 0.2, 0.25, rim_pt)   # _cinzel_label's trims
	pc.set_meta("loan_tag", words)
	pc.set_meta("label", lab)
	d.set_meta("loan", seat_tag(l.owner))


## After a redraw: the dice that moved burn away where they were and form where they went (_move), the pot bumps when
## its count changes with no die to show for it, and Purgatory's sequence plays.
func _effects() -> void:
	var pending := flies
	flies = []
	var hits := hit_due
	hit_due = {}
	var cross := cross_due
	cross_due = {}
	if not cross.is_empty() and not (animate and view == "turn" and page != null and int(cross.turn) == s.turn_count):
		cross_hold = false   # no moment to play it: the top bar shows DANSE MACABRE at once
		cross_run = false
		if final_box != null and is_instance_valid(final_box):
			_final_banner()
	if not reach_due.is_empty() and not (animate and view == "turn" and page != null and int(reach_due.turn) == s.turn_count):
		reach_due = {}
		reach_hold = false
		if final_box != null and is_instance_valid(final_box):
			_final_banner()
	var supply_changed: bool = seen_supply >= 0 and s.supply != seen_supply
	var supply_was := seen_supply
	seen_supply = s.supply
	if not animate or view != "turn" or page == null:
		return
	if not pending.is_empty():
		_moment()   # a die burns away and forms where it went
		# once the row is laid out: the slots' real places. One callable for the whole batch: two moves with the same
		# from, to and face would be the same bound callable, and the second connect fails.
		get_tree().process_frame.connect(func(): for f in pending: _move(f), CONNECT_ONE_SHOT)
	for f in pending:
		if f.to == "pot" and supply_changed and pot_label != null:
			# the pot's number changes when the die has formed in it
			pot_label.text = str(supply_was)
			var lbl: WeakRef = weakref(pot_label)   # a weak reference: a redraw may free the label before the die forms
			var now: int = s.supply
			_after(move_lands_at(), func(): if lbl.get_ref() != null: lbl.get_ref().text = str(now))
	if supply_changed and pending.is_empty() and pot_chip != null and not reduce_motion:
		_moment()
		_bump(pot_label)   # Stage 12g: the bar's POT number
	var p = s.seats[s.turn]
	if p.purgatory and s.phase == Rules.END and seen_purg != s.turn_count:
		seen_purg = s.turn_count
		_moment()
		_purgatory_sequence(0.0)
	if master_rise != null and is_instance_valid(master_rise):
		match str(master_rise.get_meta("kind", "")):
			"watch":
				if seen_watch != s.turn_count:
					seen_watch = s.turn_count
					_moment()
					_master_rise(master_rise, ANIM_VIEW)   # once the page has faded in
			"free":
				seen_escape = s.turn_count
				_moment()
				_master_free(master_rise)
	# Stage 11d3: the hit on each seat that lost points, and Danse Macabre starting or 1000 reached (after the count, or after the escape)
	# Stage 11d3c: when the change comes with a roll still landing (a Spark of Rage out of turn rerolls the turn player's
	# die), the hit waits for it: the plates are drawn again then (_reveal_now) and count it as a hit (hit_reveal)
	var hit_wait: float = rev_now_at if holding and reveal_at > 0.0 else 0.0
	if hit_wait > 0.0:
		hit_reveal = hits
	for i in hits:
		# 0.38.0d: as the pop from that seat starts (part 3: its time on the hit's own clock, which a CPU's turn may run
		# at another speed than the pops')
		_hit_start(i, int(hits[i]), maxf(hit_wait, pop_delay(i) / pop_hit_ratio(i)))
	var at: float = SCORE_COUNT
	if escape_end >= 0.0:
		at = escape_end
	elif reveal_at > 0.0:
		at = rev_count_at
	if not cross.is_empty():
		_cross_start(int(cross.w), int(cross.pts), at)
	elif not reach_due.is_empty() and _over_next() != int(reach_due.w):   # else taking the lead says it (overtake.gd)
		var r := reach_due
		reach_due = {}
		_reach_start(int(r.w), int(r.pts), at)


## The rect of a place a die moves from or to.
func _place(where: String) -> Rect2:
	if where == "pot" and pot_chip != null:
		return pot_chip.get_global_rect()
	if where == "price":   # the die on its button, as the buttons leave (_toll_leave)
		return (toll_out.get_meta("die_art") as Control).get_global_rect() if toll_out != null and is_instance_valid(toll_out) else Rect2()
	if tray != null and is_instance_valid(tray) and tray is Container:
		# lay the row out now: on a phone the tap is handled at the start of a frame and the move can start before the
		# row's deferred sort has run, when every slot still sits at the row's left end (Ben, 0.30.0: the bought die
		# landed in the first slot)
		tray.notification(Container.NOTIFICATION_SORT_CHILDREN)
	if where == "bought" and tray != null:
		var slots: Array = tray.get_children().filter(func(c): return c.has_meta("bought") and not c.is_queued_for_deletion())
		if not slots.is_empty():
			return slots[-1].get_global_rect()
		where = "tray"
	if where == "gone" and tray != null:
		for c in tray.get_children():
			if c.has_meta("gone"):
				return c.get_global_rect()
		where = "tray"
	if where.begins_with("arrive") and tray != null:
		# the dashed slot the die waits in (its lender's), else the last place in the row
		for c in tray.get_children():
			if c.has_meta("arriving") and str(c.get_meta("arriving")) == where.substr(6) and not c.is_queued_for_deletion():
				return c.get_global_rect()
		where = "tray"
	if where == "tray" and tray != null:
		var kids: Array = tray.get_children().filter(func(c): return not c.is_queued_for_deletion())
		if not kids.is_empty():
			return kids[-1].get_global_rect()
		return Rect2(tray.get_global_rect().position, Vector2(tray.size.y, tray.size.y))
	if where.begins_with("seat"):
		# Stage 8f: a die's place in the seat's dice row, not its window, which is a button the embers must stay off: the
		# dashed slot of a die it is waiting for, else the place after its last die (in the row), else its last die; a row
		# with no dice shown gives a die's place at its middle. The window only for a seat with no row.
		# Stage 8i (Ben's card "Burn beside the row (Rec.)"): a full row's place after its last die is still taken when it
		# is on the screen and clear of every other seat's dice (_beside_ok); only where it is not (the middle seats at 4
		# players, 14 pt apart) is it the last die, as before.
		var i := int(where.substr(4))
		if i < panels.size():
			var row = panels[i].get("roll")
			if row is Control and is_instance_valid(row):
				if row is Container:
					row.notification(Container.NOTIFICATION_SORT_CHILDREN)
				var kids: Array = row.get_children().filter(func(c): return c.has_meta("face") and not c.is_queued_for_deletion())
				for c in kids:
					if c.has_meta("waiting"):
						return c.get_global_rect()
				var rr: Rect2 = row.get_global_rect()
				# Stage 11g: a crowded row's dice past the "+N" tag form and leave at the tag (a die's square on its middle)
				for c in row.get_children():
					if c.has_meta("more") and not c.is_queued_for_deletion():
						var tr: Rect2 = c.get_global_rect()
						var sd: float = minf(rr.size.y, RIVAL_D * pt_k)
						return Rect2(tr.get_center() - Vector2(sd, sd) / 2.0, Vector2(sd, sd))
				if not kids.is_empty():
					var last: Rect2 = kids[-1].get_global_rect()
					var next := Rect2(last.position + Vector2(last.size.x + 3.0 * pt_k, 0.0), last.size)
					return next if rr.grow(0.5).encloses(next) or _beside_ok(next, i) else last
				var side: float = minf(rr.size.y, 24.0 * pt_k)
				return Rect2(Vector2(rr.get_center().x - side / 2.0, rr.position.y), Vector2(side, side))
			if panels[i].has("window"):
				return panels[i].window.get_global_rect()
	return Rect2()


## Stage 8i: may a die's place just beside seat i's dice row (_place) be used? On the screen, and clear of every other
## seat's dice and dashed slots (3 pt, the rows' own gap).
func _beside_ok(r: Rect2, i: int) -> bool:
	if not get_global_rect().encloses(r):
		return false
	for j in panels.size():
		if j == i:
			continue
		var row = panels[j].get("roll")
		if not (row is Control) or not is_instance_valid(row) or not row.is_visible_in_tree():
			continue
		for c in row.get_children():
			if c is Control and c.has_meta("face") and not c.is_queued_for_deletion() and c.get_global_rect().grow(3.0 * pt_k).intersects(r):
				return false
	return true


## Seconds from the start of a move (_move) until the die has formed where it went: its sound, the pot's number, the
## dish's squash and the slot's bump come then.
## Calls cb sec from now on the game's own clock: a tween bound to this screen (gone with it), which runs as a SceneTree
## timer would (TWEEN_PAUSE_PROCESS). Every delayed call on this screen goes through here and none uses create_timer or
## the machine's ticks, so the tests can step all of the screen's time at once with Tween.custom_step (tests/table_base.gd's
## _game_step) and a slow frame can't reorder what the game does against what a check samples (Stage 10a: run 63).
func _after(sec: float, cb: Callable) -> Tween:
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_interval(maxf(0.0, sec))
	tw.tween_callback(cb)
	return tw


func move_lands_at() -> float:
	return REFORM_AT + ANIM_DIE * DIE_FORM_PART


## A die moved (Stage 8f, Ben's card "Smoke and embers (Rec.)"; Ben: "Having them just float away looks like something
## from a less gothic style game"). Where it was, it burns away into a wisp of candle smoke and a few embers (BURN_S);
## REFORM_AT later it forms where it went in an ember flare, as a cast die does, and settles into its place (the pot's
## dish, a dashed slot). Nothing travels between: each effect stays where it starts. The pot's dish dips as a die burns
## away from it and squashes, its rim lit, as one forms in it; the slot it forms in bumps, its dash and words orange
## until then. Reduce Motion: the die fades out where it was and fades in where it went, with no embers, smoke, flare or
## settle, and the pot and the slot do not react. Only the look moves: the match changed at the tap.
func _move(f: Dictionary) -> void:
	if fx_layer == null or not is_instance_valid(fx_layer) or lay.is_empty():
		return
	var from := _place(str(f.from))
	# Stage 11d1: "none" is a die that leaves the game (Feast): it burns away where it was and forms nowhere
	var none: bool = str(f.to) == "none"
	var to := from if none else _place(str(f.to))
	if from.size == Vector2.ZERO or to.size == Vector2.ZERO:
		return
	var face: int = int(f.face) if int(f.face) > 0 else 6   # a die with no value yet is drawn blank (below), at a 6's light
	# Stage 8h (Ben's card "Blank die (Rec.)"): a die lent by a Strike or a Deal has no value until a roll gives it one,
	# so it burns away and forms as a plain ivory die with no pips; Stage 8i (Ben's card "Bought die blank (Rec.)"): a die
	# bought out of the pot too, in the dish and in its slot
	var blank: bool = int(f.face) <= 0
	var most: float = float(lay.die) * pt_k
	if str(f.from) == "price":
		most = INF   # as large as its button draws it
		(toll_out.get_meta("die_art") as Control).modulate.a = 0.0   # the burn draws it from here on, in the same place
	_ember(_pot_or_die(str(f.from), from, most), "burn", face, blank, _pot_parent(str(f.from)))
	if str(f.from) == "gone" and tray != null:
		for c in tray.get_children():
			if c.has_meta("gone"):
				for g in c.get_children():
					g.visible = false   # the burn draws the die from here on, in the same place
	var gen := page_gen
	var into: Rect2 = _pot_or_die(str(f.to), to, most)
	var into_parent: Control = _pot_parent(str(f.to))
	var pw: WeakRef = weakref(into_parent) if into_parent != null else null
	if not none:
		_after(REFORM_AT, func():
			if gen != page_gen:
				return
			if pw != null and pw.get_ref() == null:
				return   # the dish was drawn again: page_gen says so first, this is only a guard
			_ember(into, "form", face, blank, pw.get_ref() if pw != null else null))
	var land_at := move_lands_at()
	last_move_to = to
	# Stage 12g: the dish is gone; POT's number in the bar takes the dish's squash and dip
	if str(f.from) == "pot" and pot_label != null and not reduce_motion:
		_pot_react(pot_label, POT_DIP)
	if f.to == "pot" and pot_label != null and not reduce_motion:
		_pot_react(pot_label, POT_SQUASH, land_at)
	if not none:
		_after(land_at, func(): if gen == page_gen: _land_fx())
	var target_node: Control = null
	if str(f.to).begins_with("arrive") and tray != null:
		target_node = tray
		for c in tray.get_children():
			if c.has_meta("arriving") and str(c.get_meta("arriving")) == str(f.to).substr(6):
				target_node = c   # only the slot it forms in bumps: the row never moves or grows past the table
	if f.to == "bought" and tray != null:
		for c in tray.get_children():
			if c.has_meta("bought"):
				target_node = c
	if target_node != null and target_node.has_meta("arrive_marks"):
		_arrive_lit(target_node, true)   # orange until its die has formed, warm muted again then
		var lit: WeakRef = weakref(target_node)   # weak: a redraw may free the slot before the die forms
		_after(land_at, func(): if lit.get_ref() != null: _arrive_lit(lit.get_ref(), false))
	if target_node != null and target_node != tray and not reduce_motion:
		var hit: WeakRef = weakref(target_node)
		_after(land_at, func(): if hit.get_ref() != null: _bump_if(hit.get_ref()))
	if str(f.from) == "gone" and tray != null:
		# Stage 8e (Ben's card, "Close Feast's gap") and 8f: the row closes behind the die once it is half burned, easing
		# in and out as the settle does. The row has no spacing of its own here: the open place and the gap beside it are
		# two children (_table_v2), so both shrink to nothing and the dice after them end exactly where the closed row
		# puts them. Reduce Motion: the place stays open while the die fades out, then the row is closed in one step.
		for c in tray.get_children():
			if c.has_meta("gone") or c.has_meta("gone_gap"):
				var shut := c.create_tween()
				if reduce_motion:
					shut.tween_interval(BURN_S)
					shut.tween_property(c, "custom_minimum_size:x", 0.0, 0.0)
				else:
					shut.tween_interval(BURN_S * 0.5)
					shut.tween_property(c, "custom_minimum_size:x", 0.0, POT_GAP_CLOSE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## A die's square in a place a die moves from or to (_move): at the pot, POT_DIE of the smaller side of the score bar's
## POT section, at its middle (Stage 12g; until then in the pot's dish, Stage 8h); anywhere else, _die_rect.
func _pot_or_die(where: String, r: Rect2, most: float) -> Rect2:
	if where == "pot":
		return _die_rect(r, minf(r.size.x, r.size.y) * POT_DIE)
	return _die_rect(r, most)


## Where a move's effect at this place is put (_ember): the bar's POT section for the pot (Stage 12g; the pot's dish
## until then), else the effects layer (null).
func _pot_parent(where: String) -> Control:
	if where == "pot" and pot_chip != null and is_instance_valid(pot_chip):
		return pot_chip
	return null


## Every ember effect now on the turn screen (the tests read them): the effects layer's and the pot's.
func embers_now() -> Array:
	var out: Array = []
	for host in [fx_layer, pot_chip]:
		if host != null and is_instance_valid(host):
			out.append_array(host.get_children().filter(func(c): return c.has_meta("ember") and not c.is_queued_for_deletion()))
	return out


## A die's square in a place (a die's slot, the pot's dish, a window): centered, as wide as the place's short side, no
## wider than most (the table's die).
func _die_rect(r: Rect2, most: float) -> Rect2:
	var side: float = minf(minf(r.size.x, r.size.y), most)
	return Rect2(r.get_center() - Vector2(side, side) / 2.0, Vector2(side, side))


## A rolled die is cast (Stage 8f): its flare, where the row put it, read when it starts (the row is laid out by then).
func _flare_at(wd: WeakRef, gen: int) -> void:
	var d: Control = wd.get_ref()
	if d == null or gen != page_gen or not d.is_inside_tree() or fx_layer == null or not is_instance_valid(fx_layer):
		return
	var r := d.get_global_rect()
	var art = d.get_meta("pips") if d.has_meta("pips") else null
	if art is _Face:
		r.position.y += art.head   # a loan die's ring above the face (session 11)
		r.size.y -= art.cut + art.head   # a loan tag's height at its foot: the face is drawn above it
	_ember(_die_rect(r, INF), "form", 0)


## An ember effect (_Ember) for the die square core (global): mode "burn" (the die, face, burns away there) or "form"
## (a flare; face > 0: the die forms in it and settles into the place under it). blank: a plain ivory die, no pips (a
## lent die, Stage 8h). On the effects layer, over the board and under the controls, or under host's first child (the
## pot's dish, under "POT n"), in its box (_ember_box); freed when it ends. Reduce Motion: the face fades only (burn)
## or comes in only (form), no embers, smoke or flare, no settle.
func _ember(core: Rect2, mode: String, face: int, blank := false, host: Control = null, pill := false) -> _Ember:
	var e := _Ember.new()
	e.mode = mode
	e.pill = pill
	e.face = face
	e.blank = blank
	var in_dish: bool = host != null and host == pot_chip
	e.dim = POT_DIE_LIGHT if in_dish else 1.0
	e.light_k = POT_FLARE_LIGHT if in_dish else 1.0
	e.plain = reduce_motion
	_ember_look(e)
	e.seed = int(absf(core.position.x) * 7.0 + absf(core.position.y) * 13.0) + (1 if mode == "burn" else 0)
	var box: Rect2 = core if reduce_motion else _ember_box(core, e.reach(minf(core.size.x, core.size.y)))
	var parent: Control = host if host != null else fx_layer
	var inv: Transform2D = parent.get_global_transform().affine_inverse()
	e.position = inv * box.position
	e.size = box.size
	e.core = Rect2(core.position - box.position, core.size)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.set_meta("ember", mode)
	e.set_meta("box", box)
	parent.add_child(e)
	if in_dish:
		parent.move_child(e, 0)   # under the dish's number, its first child until now
	# any other host draws it last, in front: the win page's own candlelight is that page's first child, so an ember put
	# first there was drawn and hidden under it (Stage 10d2 step 6, the win clip)
	var tw := e.create_tween()
	tw.tween_property(e, "t", 1.0, BURN_S if mode == "burn" else ANIM_DIE)
	tw.tween_callback(e.queue_free)
	if skipping:
		tw.custom_step(100.0)   # Stage 12c: started by a moment a tap is skipping: it is over at once
	return e


## Where a die's embers, smoke and flare may draw (Stage 8f: "a die's own size, never over the score, the line or a
## button"): the die's square grown by reach (left, top, right, bottom: _Ember.reach), cut back from each rect to keep
## clear of: the score, its line, the hint and every button on the page (not the pot's number: it is drawn in the dish,
## where a die burns away from or forms in the pot). A rect that overlaps the die
## itself (a seat's whole tile that is one button, say) is the die's own place, not one it can keep clear of; it is left.
func _ember_box(core: Rect2, reach: Array) -> Rect2:
	var r := Rect2(core.position - Vector2(reach[0], reach[1]), core.size + Vector2(reach[0] + reach[2], reach[1] + reach[3]))
	for k in _keep_clear():
		if not r.intersects(k) or k.intersects(core.grow(-1.0)):
			continue
		if k.end.y <= core.position.y + 1.0:
			r = Rect2(r.position.x, k.end.y, r.size.x, r.end.y - k.end.y)
		elif k.position.y >= core.end.y - 1.0:
			r.size.y = k.position.y - r.position.y
		elif k.end.x <= core.position.x + 1.0:
			r = Rect2(k.end.x, r.position.y, r.end.x - k.end.x, r.size.y)
		elif k.position.x >= core.end.x - 1.0:
			r.size.x = k.position.x - r.position.x
	return r


## The rects the embers keep clear of (_ember_box), global: the score, its total and the hint while they are on this
## page, and every button on it.
func _keep_clear() -> Array:
	var out: Array = []
	if page == null or not is_instance_valid(page):
		return out
	for n in [score_label, total_box, title]:
		if n != null and is_instance_valid(n) and page.is_ancestor_of(n) and n.is_visible_in_tree():
			out.append(n.get_global_rect())
	for b in page.find_children("*", "BaseButton", true, false):
		if b.is_visible_in_tree():
			out.append(b.get_global_rect())
	return out


## POT's number in the score bar reacts to a die (Stage 12g; the pot's dish did until then): squashed to shape and back
## with a small overshoot (POT_REACT seconds), after delay. A die landing in the pot squashes it (POT_SQUASH); one
## leaving dips it (POT_DIP). Only the look moves.
func _pot_react(pot: Control, shape: Vector2, delay := 0.0) -> void:
	if not is_instance_valid(pot):
		return
	pot.pivot_offset = pot.size / 2.0
	var tw := pot.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	var step := func(v: float) -> void:
		if not is_instance_valid(pot):
			return
		var damp: float = (1.0 - v) * cos(v * PI * 1.5)   # the shape at once, past rest, then rest
		pot.scale = Vector2.ONE + (shape - Vector2.ONE) * damp
	var done := func() -> void:
		if is_instance_valid(pot):
			pot.scale = Vector2.ONE
	tw.tween_method(step, 0.0, 1.0, POT_REACT)
	tw.tween_callback(done)
	pot.set_meta("reacting", true)


## An arriving slot's dash and words: orange while its die is in the air, warm muted while it waits.
func _arrive_lit(n: Control, on: bool) -> void:
	if not is_instance_valid(n) or not n.has_meta("arrive_marks"):
		return
	var marks: Array = n.get_meta("arrive_marks")
	var col: Color = BORROWED if on else MUTED
	if is_instance_valid(marks[0]):
		marks[0].color = col
		marks[0].queue_redraw()
	if is_instance_valid(marks[1]):
		marks[1].add_theme_color_override("font_color", col)
	n.set_meta("arrive_lit", on)


func _bump_if(n: Control) -> void:
	if is_instance_valid(n) and n.is_inside_tree():
		_bump(n)


## A short bump: what a die landed on, or the pot when its count changes.
func _bump(n: Control) -> void:
	n.pivot_offset = n.size / 2.0
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(1.15, 1.15), 0.09)
	tw.tween_property(n, "scale", Vector2.ONE, 0.16)


## Purgatory (about 1.3 s after the dice land): the low dice are lit red one by one, the window darkens, PURGATORY drops
## in, and as it does the hit (Stage 8): the table, and only the table, shakes (_shake; not with Reduce Motion on), with
## the hit's sound and haptic (kept with Reduce Motion on).
func _purgatory_sequence(after := 0.0) -> void:
	var lows := []
	if tray != null:
		for d in tray.get_children():
			if d.has_meta("ringed"):
				lows.append(d.get_meta("ringed"))
	var t := maxf(0.3, reveal_at) + after   # Stage 8: once the dice have landed (they fall for longer than the old pop)
	# Stage 8b: each low die turns into the Master's carved die on its beat (CARVE_S, the old light-up's time), in a
	# small ember flare (Stage 8f's), its dim red edge coming in with it
	var lows_d := []
	if tray != null:
		lows_d = tray.get_children().filter(func(c): return c.has_meta("ringed"))
	for k in lows_d.size():
		var art = lows_d[k].get_meta("pips") if lows_d[k].has_meta("pips") else null
		if art is _Face:
			art.carved = 0.0
			var twc: Tween = _skippable(art.create_tween())
			twc.tween_interval(t + k * ANIM_PURG_STEP)
			if not reduce_motion:
				twc.tween_callback(_flare_at.bind(weakref(lows_d[k]), page_gen))
			twc.tween_property(art, "carved", 1.0, CARVE_S)
	for r in lows:
		if r is StyleBoxFlat:
			# layout v2: the die's own outline turns red
			var to: Color = r.border_color
			var d: Control = null
			for c in tray.get_children():
				if c.has_meta("ringed") and c.get_meta("ringed") == r:
					d = c
			r.border_color = d.get_meta("ring_from") if d != null else to
			var shade: Color = r.shadow_color
			r.shadow_color = Color(shade, 0.0)
			var tw0: Tween = _skippable(tray.create_tween())
			tw0.tween_interval(t)
			tw0.tween_property(r, "border_color", to, 0.12)
			tw0.parallel().tween_property(r, "shadow_color", shade, 0.12)
		else:
			r.modulate.a = 0.0
			var tw: Tween = _skippable(r.create_tween())
			tw.tween_interval(t)
			tw.tween_property(r, "modulate:a", 1.0, 0.12)
		t += ANIM_PURG_STEP
	var held: Control = own_win.get_meta("held") if own_win != null and own_win.has_meta("held") else null
	var fell: bool = held != null and held.modulate.a < 1.0
	if fell:
		# Stage 8b's timing: the window takes its Purgatory look (0.38.0c fix round: the Sin's Purgatory window, which
		# replaced the darkening and the Master in the glass)
		var twh := _skippable(held.create_tween())
		twh.tween_interval(t)
		twh.tween_property(held, "modulate:a", 1.0, HELD_FADE_S)
	var rise_at := t
	t += PURG_WORD_AT   # Stage 12c: PURGATORY a beat after the last carve (was 0.4)
	if master_rise != null and is_instance_valid(master_rise):
		var kind: String = master_rise.get_meta("kind", "")
		if kind == "fall":
			master_falls += 1
			# he rises as the window takes his look, PURGATORY comes in over him, then he laughs and sinks back
			_master_rise(master_rise, rise_at)
			# Stage 12c: never before he is fully up (Stage 8b: he rises, PURGATORY comes in over him, then he laughs)
			_master_laugh(master_rise, maxf(t + PURG_LAUGH_AT, rise_at + MASTER_RISE_S))
			# the hint says the fall only once he is fully up (Ben's card "Hint waits (Recommended)")
			if title != null and is_instance_valid(title):
				_hint_ink(0.0)
				var twt := _skippable(title.create_tween())
				twt.tween_interval(rise_at + MASTER_RISE_S)
				twt.tween_method(_hint_ink, 0.0, 1.0, 0.15)
		elif kind == "fail":
			# he was watching: he laughs as the last die lands (PURGATORY comes in over him as before)
			seen_escape = s.turn_count
			_master_laugh(master_rise, maxf(0.0, reveal_at))
			_master_grow(master_rise, maxf(0.0, reveal_at))   # #119: the dice are down, so he takes the whole screen
	if banner != null:
		banner.modulate.a = 0.0
		var bn: Label = banner
		var tw3 := _skippable(bn.create_tween())
		tw3.tween_interval(t)
		tw3.tween_property(bn, "modulate:a", 1.0, 0.15)   # Stage 12c: it lands with the shake and the punch (was a 0.3 fade)
		if not reduce_motion:
			tw3.parallel().tween_method(func(u: float):
				if is_instance_valid(bn):
					bn.pivot_offset = bn.size / 2.0
					bn.scale = Vector2.ONE * (1.0 + (MOMENT_PUNCH_SCALE - 1.0) * sin(PI * u)), 0.0, 1.0, MOMENT_PUNCH_S)
	var gen := page_gen
	var tbl: WeakRef = weakref(table_node)   # weak: a redraw may free the table first
	_skippable(_after(t, func():
		if gen != page_gen:
			return
		_dice_fx("bust", BUST_BUZZ_MS, 0.03, BUST_DB)
		if not reduce_motion and tbl.get_ref() != null:
			_shake(tbl.get_ref())
			if purg_full() and purg_word != null and is_instance_valid(purg_word):
				_shake(purg_word.get_child(0))))   # #119: it is off the table while he fills the screen, and shakes with it as before


## How far the hint's words are in (0 to 1); its wooden bar stays.
func _hint_ink(a: float) -> void:
	if title != null and is_instance_valid(title):
		title.add_theme_color_override("font_color", Color(title.get_theme_color("font_color"), a))


## The table shakes (Purgatory's hit): SHAKE_PT points at first, dying away over SHAKE_S, SHAKE_HZ times a second, then
## back exactly where it was. Only the table node moves (the score, the dice and the pot on it with it); its frame is not
## changed.
func _shake(n: Control) -> void:
	if not is_instance_valid(n) or skipping:
		return   # Stage 12c: a skip ends at the moment's end state, the table where it was
	var home: Vector2 = n.get_meta("shake_home", n.position)
	n.set_meta("shake_home", home)
	var amp: float = SHAKE_PT * pt_k
	var step := func(v: float) -> void:
		if not is_instance_valid(n):
			return
		var fade: float = 1.0 - v
		var ph: float = TAU * SHAKE_HZ * SHAKE_S * v
		n.position = home + Vector2(sin(ph), 0.45 * sin(ph * 1.37 + 1.1)) * amp * fade * fade
	var done := func() -> void:
		if is_instance_valid(n):
			n.position = home
			n.remove_meta("shake_home")
	var tw := n.create_tween()
	tw.tween_method(step, 0.0, 1.0, SHAKE_S)
	tw.tween_callback(done)


## Why the other rows are off while an ability is armed, in plain words.
func _armed_reason() -> String:
	if act.is_empty():
		return ""
	if act.by != s.turn:
		return "%s is using %s" % [seat_name(act.by), SHORT.get(act.key, Sins.ability_name(act.key))]
	return "%s is armed" % SHORT.get(act_key(), Sins.ability_name(act_key()))


## The largest level whose tallest turn screen fits this screen's height (LEVEL_NEED).
func _screen_level() -> String:
	var avail: float = size.y - page_top - page_bottom
	for lv in ["normal", "crowded", "small"]:
		if avail / (size.x / float(LEVELS[lv].u)) >= LEVEL_NEED[lv] - 0.5:
			return lv
	return "small"

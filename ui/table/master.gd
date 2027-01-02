## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the Master and Purgatory (Stage 8b).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/pages.gd extends this file.
extends "res://ui/table/turn_dice.gd"

# ---- Stage 8b: the Master owns Purgatory (build/main_screen/master_purgatory.md, Ben's cards after Stage 6b) ----


## Which of his moments the table shows now, for the turn player i, or "": "fall" (the roll that sends them in: he rises,
## laughs and sinks back), "watch" (their escape roll is next: he rises and watches), "fail" (the escape failed: he
## laughs and sinks back) or "free" (a 1, 2 or 3 freed them: he starts and lets go). Each plays once a turn (seen_*); a
## redraw after it shows the table without him. Still and headless: never (nothing moves there; the window's look and
## the carved dice say who he holds).
func _master_kind(i: int) -> String:
	if not animate or i != s.turn:
		return ""
	var p = s.seats[i]
	if s.phase == Rules.FATE:
		return "watch" if p.purgatory and not _awaken_on() else ""   # Stage 11d3: after the awakening's card
	if last_r.is_empty():
		return ""
	if p.purgatory and s.phase == Rules.END:
		if roll_purg:
			return "fail" if seen_escape != s.turn_count else ""
		return "fall" if seen_purg != s.turn_count else ""
	if last_r.get("escaped", false) and seen_escape != s.turn_count:
		return "free"
	return ""


## His rect on the table (points, from the table's top-left; f: the page's frames, lay unless given): he stands a gap over
## the dice, where the page has made room for him (even_page.gd), no taller than before the page was spread; as wide as MASTER_W of the felt at most, at his cut's shape, centered on the felt. In Purgatory he stands from
## the score bar's top down to the dice (Stage 12h), over the bar and its words and behind PURGATORY (#77: _put_master).
## Where MASTER_W of the felt is reached before the bar's top (the iPhone and the Max), he is that wide and his top is
## lower: he stands on the floor, never higher than the bar's top.
## over_bar false (crossing 1000, which is drawn under the bar): he stands in the band, his head MASTER_GAP_PT under the
## bar's foot, as in Stage 12g.
func _master_rect(over_bar := true, f := lay) -> Rect2:
	var bw: float = float(_MasterRise.BUST.get_width())
	var aspect: float = bw / float(_MasterRise.BUST.get_height())
	var floor_y: float = (f.t_item as Rect2).end.y
	# #116: the dice row is as wide as the score bar now; on a roomy table he keeps the width he had, ROOM_PT in from the
	# felt's sides
	var x0: float = RIM_PT + ROOM_PT + 2.0 / pt_k if lay.roomy else float(lay.t_dice.position.x)
	var iw: float = lay.table.size.x - 2.0 * x0 if lay.roomy else float(lay.t_dice.size.x)
	var top: float = maxf((f.t_bar as Rect2).position.y if over_bar else (f.t_item as Rect2).position.y, floor_y - float(f.master_h[0 if over_bar else 1]))
	var w: float = minf(iw * MASTER_W, (floor_y - top) * aspect)
	if w <= 20.0:
		push_error("the Master: no room on the felt between the score bar and the dice")
		return Rect2(x0, floor_y, iw, 0.0)
	var h: float = w / aspect
	return Rect2(x0 + (iw - w) / 2.0, floor_y - h, w, h)


## #77 (Ben: "The purgatory master art should draw on top of the text in that row", then, on PURGATORY behind him: "I just
## meant the normal board text"; it replaces Stage 12h's "Behind the bar"): the Purgatory Master is over the score bar and
## its words, and under PURGATORY. _table_v2 calls this right after it makes the bar, so he is the bar's next sibling:
## tree order, not z_index, which would also put him over PURGATORY and the pages and cards above the table.
func _put_master(m: Control) -> void:
	_put(table_node, m, _master_rect())


## #119: is he up at full screen on this page (a fall, or a failed escape once its dice are down)?
func purg_full() -> bool:
	return master_rise != null and is_instance_valid(master_rise) and str(master_rise.get_meta("kind", "")) in ["fall", "fail"]


## The whole screen, past the safe area, in the turn page's own pixels.
func _whole_screen() -> Rect2:
	return Rect2(-safe_l, -safe_t, size.x + safe_l + safe_r, size.y + safe_t + safe_b)


## His rect over the whole screen (pixels): his picture PURG_FULL_* tall with its foot there, in the middle. Upright his
## arms run past the sides (Ben, #110: known). word_top: PURGATORY's ink; he stands higher where it would cross his teeth
## (the Duos, a narrow iPad window), so it always lies on his chin and collar, as in the clips Ben approved.
func _full_rect(word_top: float) -> Rect2:
	var scr := _whole_screen()
	var part: Vector2 = PURG_FULL_UP if scr.size.y > scr.size.x else PURG_FULL_SIDE
	var h: float = scr.size.y * part.x
	var w: float = h * _MasterRise.BUST.get_width() / float(_MasterRise.BUST.get_height())
	var top: float = minf(scr.position.y + scr.size.y * part.y - h, word_top - h * _MasterRise.TEETH)
	return Rect2(scr.get_center().x - w / 2.0, top, w, h)


func _set_master_rect(m: Control, r: Rect2) -> void:
	m.custom_minimum_size = Vector2.ZERO
	m.position = r.position
	m.size = r.size


## Puts him, his veil and PURGATORY on their own layer, over the board and the controls and under every card (tree order,
## not z_index, which would put them over the cards and the Menu). at: PURGATORY's place on the page once he has gone, points. A fall: he
## is at full from the start (still unseen); a failed escape: he stays where he watched until _master_grow.
func _purg_stage(at: Rect2) -> void:
	var m := master_rise
	var scr := _whole_screen()
	var veil := ColorRect.new()
	veil.color = Color(0.02, 0.01, 0.02, PURG_VEIL)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_meta("purg_veil", true)
	veil.position = scr.position
	veil.size = scr.size
	purg_layer.add_child(veil)
	var small: Rect2 = _master_rect() if str(m.get_meta("kind", "")) == "fail" else lay.table   # a fall: his full size, below
	if str(m.get_meta("kind", "")) == "fail":
		small.position += (lay.table as Rect2).position
	_put(purg_layer, m, small)
	var word := at
	# PURGATORY (Ben's card "Larger (Recommended)"): larger and in the middle while he is up, and back to its size and place
	# on the table as he sinks. purg_word carries it; the jolt inside takes the hit's shake, the label its punch.
	purg_word = Control.new()
	purg_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var jolt := Control.new()
	jolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	purg_word.add_child(jolt)
	purg_layer.add_child(purg_word)
	_put(jolt, banner, word)
	var ink: Array = _purg_cap_ink()
	var fs := fpx(40.0)
	var wide: float = _tight(cinzel_bold, fs, 0.2, 0.25).get_string_size("PURGATORY", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var k: float = clampf(PURG_BIG_SHARE * scr.size.x / wide, 1.0, maxf(1.0, PURG_BIG_PT * pt_k / fs))
	var mid: float = (word.position.y + float(ink[0]) + float(ink[1]) / 2.0) * pt_k   # its capitals' middle
	purg_word.set_meta("home", Vector2(word.get_center().x * pt_k, mid))
	purg_word.set_meta("up", Vector2(scr.get_center().x, mid))
	purg_word.set_meta("fs", fs)   # kept: fpx has the page's scale only while the page is laid out (pt_on)
	purg_word.set_meta("big", roundf(fs * k) / fs)
	purg_word.set_meta("size", word.size * pt_k)
	purg_word.set_meta("ink", (float(ink[0]) + float(ink[1]) / 2.0) * pt_k)
	# the dark band behind PURGATORY, in front of him: it fades at its top and foot, and comes in with the word
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.28, 0.72, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, PURG_BAND), Color(0, 0, 0, PURG_BAND), Color(0, 0, 0, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2.ZERO
	gt.fill_to = Vector2(0, 1)
	var band := TextureRect.new()
	band.texture = gt
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.show_behind_parent = true
	band.set_meta("purg_band", true)
	banner.add_child(band)
	purg_word.set_meta("band", band)
	m.veils = [veil, band]
	m.set_meta("full", _full_rect(mid - float(ink[1]) / 2.0 * pt_k * float(purg_word.get_meta("big"))))
	m.on_rise = _purg_at
	_purg_at(m.rise)
	m.grown = 1.0 if str(m.get_meta("kind", "")) == "fall" else 0.0
	if m.grown == 1.0:
		_set_master_rect(m, m.get_meta("full"))


## PURGATORY at u: 1 larger and in the middle under him, 0 its size and place on the table; between them on the way, with
## his rise. Its letters are set at the larger size and drawn smaller on the way, so they are never a stretched small
## word; at 0 they are the table's own. Reduce Motion: it does not travel, it fades out there and in here.
func _purg_at(u: float) -> void:
	if purg_word == null or not is_instance_valid(purg_word) or banner == null or not is_instance_valid(banner):
		return
	purg_word.modulate.a = absf(2.0 * u - 1.0) if reduce_motion else 1.0
	if reduce_motion:
		u = 1.0 if u >= 0.5 else 0.0
	var big: float = purg_word.get_meta("big")
	var k: float = big if u > 0.0 else 1.0
	var fs: int = roundi(int(purg_word.get_meta("fs")) * k)
	if banner.get_theme_font_size("font_size") != fs or not purg_word.has_meta("laid"):
		purg_word.set_meta("laid", true)
		banner.add_theme_font_override("font", _tight(cinzel_bold, fs, 0.2, 0.25))
		banner.add_theme_font_size_override("font_size", fs)
		banner.custom_minimum_size = (purg_word.get_meta("size") as Vector2) * k
		banner.size = banner.custom_minimum_size
		banner.position = -Vector2(banner.size.x / 2.0, float(purg_word.get_meta("ink")) * k)   # its capitals' middle on purg_word
		# the band: over the whole screen from wherever the word is, past the sides by the shake and the punch
		var band: Control = purg_word.get_meta("band")
		var half: float = _whole_screen().size.x * MOMENT_PUNCH_SCALE + 2.0 * SHAKE_PT * pt_k
		band.size = Vector2(2.0 * half, PURG_BAND_PT * pt_k * k)
		band.position = banner.size / 2.0 - band.size / 2.0
	purg_word.position = (purg_word.get_meta("home") as Vector2).lerp(purg_word.get_meta("up"), u)
	purg_word.scale = Vector2.ONE * lerpf(1.0, big, u) / k


## A failed escape: the dice are down, so he grows from where he watched to the whole screen as his laugh starts, over
## PURG_GROW_S. Reduce Motion (Ben's card "Keep fades, drop moves"): he fades out there and in at full.
func _master_grow(m: Control, at: float) -> void:
	var from := Rect2(m.position, m.size)
	var to: Rect2 = m.get_meta("full")
	var tw := m.create_tween()
	moment_tweens.append(tw)
	_skippable(tw)
	tw.tween_interval(at)
	if reduce_motion:
		tw.tween_property(m, "fade", 0.0, PURG_GROW_S / 2.0)
		tw.parallel().tween_property(m, "grown", 0.5, PURG_GROW_S / 2.0)
		tw.tween_callback(_set_master_rect.bind(m, to))
		tw.tween_property(m, "fade", 1.0, PURG_GROW_S / 2.0)
		tw.parallel().tween_property(m, "grown", 1.0, PURG_GROW_S / 2.0)
		return
	tw.tween_callback(func(): _screen_smoke(m))
	tw.tween_method(func(u: float):
		m.grown = u
		_set_master_rect(m, Rect2(from.position.lerp(to.position, u), from.size.lerp(to.size, u))), 0.0, 1.0, PURG_GROW_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Smoke along the whole width of the screen: a bank behind him, never over his face (Ben's card "Smoke behind him
## (Recommended)"), and a thinner one low before his foot. thin: over the escape, whose dice and points show through it.
func _screen_smoke(m: Control, thin := false) -> void:
	var scr := _whole_screen()
	var here: bool = m.get_parent() == purg_layer
	for k in 2:
		var sm := Moments.Smoke.new()
		sm.set_meta("purg_smoke", true)
		if k == 0:
			sm.set_meta("master_smoke", true)
		sm.most = (0.34 if k == 0 else 0.26) * (0.6 if thin else 1.0)
		var h: float = scr.size.y * (0.95 if k == 0 else 0.3)
		sm.position = Vector2(scr.position.x - scr.size.x * 0.15, scr.end.y - h * 0.85)
		sm.size = Vector2(scr.size.x * 1.3, h)
		purg_layer.add_child(sm)
		if here:
			purg_layer.move_child(sm, m.get_index() + k)
		var tw := sm.create_tween()
		tw.tween_property(sm, "t", 1.0, MASTER_SMOKE_S)
		tw.tween_callback(sm.queue_free)
		if skipping:
			tw.custom_step(100.0)


func _master_node(kind: String) -> Control:
	var m := _MasterRise.new()
	m.set_meta("kind", kind)
	m.light = MASTER_LIGHT
	m.pt = pt_k
	m.heave_px = MASTER_HEAVE_PT
	m.jaw_deg = MASTER_JAW_DEG
	m.jaw_drop = MASTER_JAW_DROP
	m.head_deg = MASTER_HEAD_DEG
	m.eye_glow = MASTER_EYE_GLOW
	m.eye_col = MASTER_EYE_COL
	m.squash = MASTER_FLINCH
	# up already when he was watching (a redraw while he watches, or the escape roll's page); else not yet out of the dark
	var up: bool = kind == "fail" or kind == "free" or (kind == "watch" and seen_watch == s.turn_count)
	m.rise = 1.0 if up else 0.0
	return m


## He comes up out of the dark at `at` (seconds from now), over MASTER_RISE_S, easing out: from black and unseen to his
## light, and from MASTER_ENTER_SCALE of his size to his size, where he stands (nothing slides), with a breath of smoke
## and embers at his foot. Reduce Motion: he only fades in (no growth, no embers: Ben's card E1, "Keep fades, drop moves").
## smoke false (Stage 11d3c, crossing 1000): his embers without the smoke's puffs, which rise over the big number.
func _master_rise(m: Control, at: float, smoke := true) -> void:
	m.back = 0.0 if reduce_motion else 1.0 - MASTER_ENTER_SCALE
	var tw := m.create_tween()
	moment_tweens.append(tw)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw)
	tw.tween_interval(at)
	tw.tween_property(m, "rise", 1.0, MASTER_RISE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not reduce_motion:
		_master_smoke_at(m, at, true, smoke)


## The laugh at `at` (Ben's card "Slow and small (Rec.)"): once, over MASTER_LAUGH_S, his head tilts back with the jaw
## opening a little and his shoulders heave, his eye sockets glowing ember-red, then all of it eases back (one smooth
## rise and fall, no shake); the laugh's sound at its start (behind SOUND_ON); then MASTER_HOLD_S, then he recedes.
## Reduce Motion (Ben's card "Fade header, keep glow (Rec.)"): no tilt, no heave, no jaw, but the eyes glow once on the
## same curve (light, not movement), the sound at its moment, then he fades out.
func _master_laugh(m: Control, at: float) -> void:
	var gen := page_gen
	_skippable(_after(at, func(): if gen == page_gen: _dice_fx("bust", 0, 0.05, LAUGH_DB)))
	var tw := m.create_tween()
	moment_tweens.append(tw)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw)
	tw.tween_interval(at)
	var moves: bool = not reduce_motion
	tw.tween_method(func(v: float):
		var c: float = 0.5 - 0.5 * cos(TAU * v)
		m.glow = c
		if moves:
			m.laugh = c, 0.0, 1.0, MASTER_LAUGH_S)
	tw.tween_callback(func(): m.laugh = 0.0; m.glow = 0.0)
	tw.tween_interval(MASTER_HOLD_S)
	_master_sink_on(tw, m)
	tw.tween_callback(_toll_in)   # he has gone


## He recedes into the dark where he is: to MASTER_EXIT_SCALE of his size and to black and unseen, over MASTER_SINK_S,
## leaving a wisp of smoke. Reduce Motion: he only fades out.
## Stage 10b4, quick win 7 (Ben's card "Tap skips after the first time (Rec.)"): while the Master is up on the table and
## this is not his first fall of the match (his later falls and every escape roll), a touch sends him back at once: his
## tweens go with his node, the words he hid come back, and he leaves a wisp of smoke (none under Reduce Motion). The
## touch still does what it touched. Returns true if he was sent back.
func master_skip() -> bool:
	var m = master_rise
	if m == null or not is_instance_valid(m) or not m.is_inside_tree() or m.rise <= 0.0:
		return false
	var kind := str(m.get_meta("kind", ""))
	if master_falls < 1 or (kind == "fall" and master_falls < 2):
		return false
	if not reduce_motion:
		_master_smoke_at(m, 0.0, false)
	for n in m.hides:
		if n != null and is_instance_valid(n):
			n.self_modulate.a = 1.0
	m.hides = []
	for n in m.veils:
		if n != null and is_instance_valid(n):
			n.self_modulate.a = 0.0
	m.veils = []
	if purg_full():
		_purg_at(0.0)
	master_rise = null
	m.get_parent().remove_child(m)
	m.queue_free()   # the tweens bound to him stop with him
	_toll_in()
	return true


## The Master has gone: the price of the trip comes in over the table (Ben's card "Same turn, after he leaves
## (Recommended)", 2026-12-29), the dice, the roses and PURGATORY going out. Not before, and it takes no tap until it is in.
## Nothing owed: nothing happens.
func _toll_in() -> void:
	if toll_row == null or not is_instance_valid(toll_row) or not toll_row.has_meta("waits"):
		return
	toll_row.remove_meta("waits")
	_settle_page()   # the page makes room for them
	var row := toll_row
	var gen := page_gen
	var tw := row.create_tween()
	tw.tween_method(func(u: float):
		row.modulate.a = u
		if gen == page_gen:
			_table_clear(u), 0.0, 1.0, TOLL_IN_S)
	tw.tween_callback(func():
		for b in row.get_children():
			if b.has_meta("live"):
				b.mouse_filter = Control.MOUSE_FILTER_STOP)


## smoke false (Stage 11d3c: crossing 1000 and the escape): no wisp, whose puffs rise over the big number and the moment's
## words (the "grey circles" Ben saw in the 11d3 strips).
func _master_sink_on(tw: Tween, m: Control, smoke := true) -> void:
	tw.tween_callback(func():
		m.back = 0.0 if reduce_motion else 1.0 - MASTER_EXIT_SCALE
		if not reduce_motion and smoke:
			_master_smoke_at(m, 0.0, false))
	tw.tween_property(m, "rise", 0.0, MASTER_SINK_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)


## His breath of smoke and embers as he comes (embers true), or the wisp of smoke he leaves: Stage 8f's burn with no die
## (_Ember, face 0), three across his foot, each a third of his width, at `at` seconds from now; none after a redraw.
func _master_smoke_at(m: Control, at: float, embers: bool, puffs := true) -> void:
	var gen := page_gen
	var mw: WeakRef = weakref(m)
	var go := func():
		var n = mw.get_ref()
		if gen != page_gen or n == null:
			return
		if str(n.get_meta("kind", "")) in ["fall", "fail"]:
			if puffs:
				_screen_smoke(n)   # #119: at full screen his smoke is as wide as the screen
			return
		var g: Rect2 = n.get_global_rect()
		var side: float = g.size.x / 3.0
		for k in 3:
			var core := Rect2(g.position.x + side * k, g.end.y - side * 1.15, side, side)
			# behind him, never over his face (Ben's card "Smoke behind him (Recommended)"): on the table, right before him
			var e := _ember(core, "burn", 0, false, n.get_parent())
			n.get_parent().move_child(e, n.get_index())
			e.set_meta("master_smoke", true)
			e.puffs = 0   # the smoke is his own (below), not a burning die's puffs
			if not embers:
				e.embers = 0
		if puffs:
			var sm := Moments.Smoke.new()
			sm.set_meta("master_smoke", true)
			sm.set_meta("wisps", true)
			var par: Control = n.get_parent()
			par.add_child(sm)
			par.move_child(sm, n.get_index())
			# under the big number, which comes back while the smoke he leaves still hangs
			var h: float = g.size.y * 0.5
			if score_label != null and is_instance_valid(score_label):
				h = minf(h, g.end.y - score_label.get_global_rect().end.y)
			sm.position = par.get_global_transform().affine_inverse() * Vector2(g.position.x - g.size.x * 0.22, g.end.y - h)
			sm.size = Vector2(g.size.x * 1.44, h)
			var tw := sm.create_tween()
			tw.tween_property(sm, "t", 1.0, MASTER_SMOKE_S)
			tw.tween_callback(sm.queue_free)
			if skipping:
				tw.custom_step(100.0)
	if at <= 0.0:
		go.call()
	else:
		_skippable(_after(at, go))


## The release: at the landing of the first die that freed the player (a 1, 2 or 3, the rules as built) he starts, with
## a flash of red and the start's sound (dice poker's _flinch(), behind SOUND_ON); from the start's end he sinks and the
## window loses his look over HELD_FADE_S, and the freeing dice, which landed as his, turn back to the player's, one by
## one (ANIM_PURG_STEP) in small flares. Reduce Motion: no squash and no flares; he and the look fade.
func _master_free(m: Control) -> void:
	var release: float = _release_at()
	var land: float = release - MASTER_FLINCH_IN - 0.1
	var gen := page_gen
	_skippable(_after(land, func():
		if gen == page_gen:
			_dice_fx("skull", 0, 0.05, START_DB)
			_dice_fx("snuff", 0, 0.05, START_DB - 6.0)))
	var tw := m.create_tween()
	moment_tweens.append(tw)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw)
	tw.tween_interval(land)
	tw.tween_property(m, "flash", 1.0, 0.06)
	if not reduce_motion:
		tw.parallel().tween_property(m, "flinch", 1.0, MASTER_FLINCH_IN)
		tw.tween_property(m, "flinch", 0.0, MASTER_FLINCH_OUT).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(m, "flash", 0.0, 0.45)
	else:
		tw.tween_property(m, "flash", 0.0, 0.45)
	# #86 (Ben's card "Points before FREE (Recommended)"): THIS TURN comes back as he sinks, the points land in it
	# (_reveal_start waits for him), and FREE comes in once they are counted. It replaces Stage 11e's order, FREE first
	# with the big number held down under it. A roll that scores nothing has no points to wait for.
	var wait := 0.0
	if holding and is_instance_valid(score_label) and score_label.has_meta("counting_to"):
		wait = maxf(0.0, rev_count_at + (AFTER_FADE if not rev.is_empty() else 0.0) - ESCAPE_WORD_AT - release)
	escape_end = release + wait + ESCAPE_S   # Stage 11d3: crossing 1000 on this roll waits for the escape
	_escape_start(release, wait)
	var tw2 := m.create_tween()
	moment_tweens.append(tw2)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw2)
	tw2.tween_interval(release)
	_master_sink_on(tw2, m, false)   # Stage 11d3c: no wisp over the escape's FREE and the number
	if not reduce_motion:
		# #119: his smoke leaves across the whole screen, thin, under FREE (in the clip Ben approved)
		_skippable(_after(release, func():
			if gen == page_gen and is_instance_valid(m):
				_screen_smoke(m, true)))
	var held: Control = own_win.get_meta("held") if own_win != null and own_win.has_meta("held") else null
	if held != null:
		var twh := _skippable(held.create_tween())
		twh.tween_interval(release)
		twh.tween_property(held, "modulate:a", 0.0, HELD_FADE_S)
	if tray == null:
		return
	var k := 0
	for d in tray.get_children():
		var art = d.get_meta("pips") if d.has_meta("pips") else null
		if art is _Face and art.carved > 0.0:
			var twc: Tween = _skippable(art.create_tween())
			twc.tween_interval(release + k * ANIM_PURG_STEP)
			if not reduce_motion:
				twc.tween_callback(_flare_at.bind(weakref(d), page_gen))
			twc.tween_property(art, "carved", 0.0, CARVE_S)
			k += 1


## How a seat's window shows him (Ben's card "A: Master in glass (Rec.)"): -1 not at all, else the look's opacity now:
## 1 while the seat is held; 0 on the roll that sends the turn player in (the fall's sequence brings it in); 1 on the
## escape roll that frees them (the release takes it away).
func _held_alpha(i: int) -> float:
	var p = s.seats[i]
	if i == s.turn and animate and view == "turn":
		var mk := _master_kind(i)   # the page being built (master_rise is still the last page's here)
		if mk == "fall":
			return 0.0
		if mk == "free":
			return 1.0
	return 1.0 if p.purgatory else -1.0


## A die drawn as the Master's carved die (Stage 8b): carved 1 is his, 0 the player's (the fall turns it, the release
## turns it back). Only a painted face takes it.
func _carve(d: Control, carved: float) -> void:
	var art = d.get_meta("pips") if d.has_meta("pips") else null
	if art is _Face:
		art.carved = carved
		d.set_meta("carved", true)

## 0.38.0d (Ben's cards, 2026-12-14, MAIN_SCREEN_STAGES.md "Pops design" and "Fix round scope"): the pops (each change to
## the turn player's points after the roll pops where it happened and flies into THIS TURN; the breakdown line is gone),
## the confirmed fixes, the SEV 2 flags and the SEV 3 list. Each on the four supported phones at the phone's own pixels
## (3 a point), as fix038c_test does.
## godot --headless --path . --script res://tests/fix038d_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]


func _initialize() -> void:
	await run("fix038d_test", [
		test_pops_c36,
		test_plate_pop,
		test_dice_row_pop,
		test_pops_sources,
		test_pops_land,
		test_ledger_sentences,
		test_group_b,
		test_group_c,
		test_group_d_strings,
		test_group_d_layout,
		test_put_wrap,
		test_pop_face,
		test_pop_center,
		test_token_dim,
		test_sheet_gap,
		test_no_info_mark,
		test_window_tip,
		test_pick_hyphen,
		test_number_groups_wrap,
		test_number_groups_text,
		test_cost_again_tie,
		test_loan_face_ring,
		test_glow_ring_face,
		test_plate_count_start,
		test_reduce_hit_fade,
	])


## A screen at the phone's own pixels (setup, as screen(): no deal), as many seats as the Sins given.
func _at(dev: String, sins: Array) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	await screen(null, 1, true, sins, int(d.h * 3.0), int(d.w * 3.0))
	h.rng = Faces.new([])


## tools/audit_shots.gd's _mock: round 4, points and last rolls set, the seat to play, the dice scripted.
func _mock(seat: int, faces: Array, more := Callable(), dice := [5, 3, 3, 5]) -> void:
	tap("deal")
	if h.sins.size() != 4:   # 2 or 3 seats, set in code (as table_base.gd's table_at)
		h.seats = h.sins.size()
		h.new_match(h.sins.duplicate(), false)
		h.view = "handover"
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i].slice(0, dice[i])
		h.s.seats[i].dice = dice[i]
		h.s.seats[i].last_score = Rules.score(h.s.cfg, rolls[i].slice(0, dice[i]))
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()
	await frames()


## Motion on, Ready and Roll, and the roll's reveal run to its end (the pops start from a page the roll has landed on).
func _rolled() -> void:
	h.animate = true
	tap("ready")
	tap("roll")
	await frames(1)
	h.skip_reveal()
	await _game_wait(1.0)
	await frames()


## The pop labels on the moments layer now: [[text, alpha, center]].
func _pops() -> Array:
	return h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("pop") and not c.is_queued_for_deletion()).map(func(l): return [l.text, snappedf(l.modulate.a, 0.01), l.get_global_rect().get_center()])


## The matching pop on seat i's plate now (the hit's amount): [text, alpha], or [] for none.
func _hit_amount(i: int) -> Array:
	var a: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount") and int(c.get_meta("hit_amount")) == i)
	return [a[0].text, snappedf(a[0].modulate.a, 0.01)] if not a.is_empty() else []


## c36 (Bite on an armed Pride): Bite +20 pops on P4's dice row, flies into THIS TURN, which counts to +170 and punches;
## then Superiority −20 pops there and THIS TURN goes back to +150, one after the other. P4's plate has its matching −20
## as the first starts. The pop flies (it leaves its source), and its words are POP_TEXT_PT.
func test_pops_c36() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		await _rolled()
		var big0: String = h.score_label.text
		tap("bite")
		tap("target3")
		await frames(1)
		var plan: Array = h.pop_run.get("pops", []).map(func(p): return "%s %s %s" % [p.src, str(p.ref), MatchLog.signed(int(p.n))])
		check("pops %s c36: planned in order %s, THIS TURN starts at %s (was %s)" % [dev, str(plan), h.score_label.text, big0],
			plan == ["seat 3 +20", "seat 3 −20"] and h.score_label.text == big0)
		await _game_step(0.2)
		var p1: Array = _pops()
		var row: Rect2 = h.panels[3].roll.get_global_rect()
		var lbl: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("pop"))
		var fs: int = lbl[0].get_theme_font_size("font_size") if not lbl.is_empty() else 0
		check("pops %s c36 at 0.2 s: +20 over P4's dice (%s, row %s), −20 not yet, at %d px (%d pt); P4's plate has its −20 (%s)" % [dev, str(p1), str(row), fs, h.POP_TEXT_PT, str(_hit_amount(3))],
			p1.size() == 2 and p1[0][0] == "+20" and p1[0][1] > 0.9 and row.grow(4).has_point(p1[0][2]) and p1[1][1] == 0.0)
		var want_px: int = maxi(int(ceil(h.POP_TEXT_PT * h.real_k - 0.001)), int(round(h.POP_TEXT_PT * h.pt_k)))   # fpx with the page's points on
		check("pops %s c36: words at %d px, want %d (%d pt)" % [dev, fs, want_px, h.POP_TEXT_PT], fs == want_px)
		check("pops %s c36 at 0.2 s: P4's plate has its −20 (%s)" % [dev, str(_hit_amount(3))], _hit_amount(3).size() == 2 and _hit_amount(3)[0] == "−20" and _hit_amount(3)[1] > 0.5)
		# part 2 (chat's review): the matching pop is at P4's plate (not over the window). Part 5 (Ben's card "A: outlined, no
		# backing (Recommended)"): both are outlined numbers with their shadow, POP_OUTLINE_PT a side, and nothing is
		# drawn behind them (their contrast: tools/pop_contrast.py)
		var hl: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount") and int(c.get_meta("hit_amount")) == 3)
		# part 3 (Ben's card "Above plate, one at a time (Recommended)"): above the plate, over its middle
		var pg: Rect2 = h.panels[3].plate.get_global_rect()
		var hc: Vector2 = h.moment_layer.get_global_transform() * h.pop_center(hl[0]) if not hl.is_empty() else Vector2(-999, -999)
		var above: bool = absf(hc.x - pg.get_center().x) < h.pt_k and hc.y < pg.position.y
		var want_ol: int = int(round(h.POP_OUTLINE_PT * h.pt_k * h.OUTLINE_SIZE_PER_PX))
		var looks: Array = ([lbl[0]] if not lbl.is_empty() else []) + hl   # the +20 (the −20 waits, already made) and P4's −20
		var outlined: bool = looks.size() == 2 and looks.all(func(l): return l.get_theme_constant("outline_size") == want_ol and l.get_theme_color("font_outline_color") == h.POP_OUTLINE_COL and l.get_theme_font("font") == h.pop_font)
		var shadows: Array = looks.map(func(l): return l.get_children().filter(func(c): return c is Label and c.has_meta("pop_shadow") and c.show_behind_parent).size())
		var backing: int = h.moment_layer.get_children().filter(func(c): return not (c is Label) and (c.has_meta("hit_puff") or ("puffs" in c))).size()
		check("pops %s c36 at 0.2 s: P4's −20 above its plate (%s, plate %s); both outlined %d px (%s), with their shadows %s, nothing behind them (%d)" % [dev, str(hc.round()), str(pg), want_ol, str(outlined), str(shadows), backing],
			above and outlined and shadows == [h.POP_SHADOW_LAYERS, h.POP_SHADOW_LAYERS] and backing == 0)
		await _game_step(0.25)
		var p2: Array = _pops()
		check("pops %s c36 at 0.45 s: +20 in flight, left its source (%s)" % [dev, str(p2)], p2[0][1] > 0.9 and not row.grow(4).has_point(p2[0][2]))
		await _game_step(0.35)
		check("pops %s c36 at 0.8 s: landed, THIS TURN %s" % [dev, h.score_label.text], h.score_label.text == "+170")
		await _game_step(1.0)
		check("pops %s c36 at 1.8 s: THIS TURN %s, pops gone %s" % [dev, h.score_label.text, str(_pops())], h.score_label.text == big0 and _pops().is_empty())
		_game_release()
	TableScreen.fake_device = ""


## 0.38.0d part 3 (Ben's card "Above plate, one at a time (Recommended)"): c36 at 2, 3 and 4 players on the four phones,
## frame by frame (1/60 s) from the tap to the last landing: the bitten seat's matching pop and its whole drawing (its
## ink, outline and shadow) stay above its plate's top edge, so the plate's name and counting score are never under
## it; it rises from there. One pop at a time on that seat: Superiority's −20 (the turn's second pop from it) never
## shows while the seat's own −20 does, and no two of the turn player's pops from it show at once. The matching pair
## (the seat's own −20 and the +20 it pays) starts together, as Ben's card "Matching pop (Recommended)" says.
func test_plate_pop() -> void:
	for sins in [["gluttony", "lust", "wrath", "pride"], ["gluttony", "wrath", "pride"], ["gluttony", "pride"]]:
		var t: int = sins.size() - 1
		for dev in PHONES:
			await _at(dev, sins)
			await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[t].armed = true)
			await _rolled()
			tap("bite")
			tap("target%d" % t)
			await frames(1)
			var tag := "%s %dp P%d" % [dev, sins.size(), t + 1]
			var plan: Array = h.pop_run.get("pops", []).map(func(p): return [str(p.src), int(p.ref) if str(p.src) == "seat" else -1, float(p.at)])
			check("plate pop %s: two pops from P%d, the second after its own pop is gone (%s; gone at %.2f)" % [tag, t + 1, str(plan), h.hit_gone_after(t)],
				plan.size() == 2 and plan[0][1] == t and plan[1][1] == t and plan[1][2] >= h.hit_gone_after(t) - 0.001)
			var worst := INF     # the least room between the pop's drawn reach (ink, outline, shadow) and the plate's top (layer pixels)
			var no_panel := 0    # frames with the pop up and no seat panel found on the page
			var both := 0        # frames with the second pop and the seat's own showing together
			var two := 0         # frames with two of the turn's pops from the seat showing
			var seen := 0        # frames with the seat's own pop showing
			var rose := false
			var y0 := INF
			var span: float = float(h.pop_run.get("span", 0.0))
			var n: int = int(ceil((span + 0.3) * 60.0))
			for f in n:
				await _game_step(1 / 60.0)
				var hl: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount") and int(c.get_meta("hit_amount")) == t)
				var own_up: bool = not hl.is_empty() and hl[0].modulate.a > 0.0
				if own_up:
					seen += 1
					if y0 == INF:
						y0 = hl[0].position.y
					rose = rose or hl[0].position.y < y0 - 1.0
				# part 7 (chat's measure of e6604d9, iPhone c36 frame 003: the reach ended 2 px over the pewter rim): the plate's
				# top edge is its seat panel's drawn rim (the "seat_panel" node, SEAT_PAD above the name-and-score line), found
				# by its meta in the page, not through panels[], so the check does not lean on what the hit itself reads
				var sp: Control = _seat_panel(t)
				if own_up and sp == null:
					no_panel += 1
				if own_up and sp != null:
					var inv: Transform2D = h.moment_layer.get_global_transform().affine_inverse()
					var pr: Rect2 = inv * sp.get_global_rect()
					var l: Label = hl[0]
					var mid: float = h.pop_center(l).y   # the scale's pivot is the middle of its ink (part 6)
					worst = minf(worst, pr.position.y - (mid + h._pop_reach(l).y * l.scale.y))
				var up: Array = h.pop_run.get("pops", []).filter(func(p): return p.has("label") and is_instance_valid(p.label) and p.label.modulate.a > 0.0)
				if up.size() > 1:
					two += 1
				for p in up:
					if p == h.pop_run.pops[1] and own_up:
						both += 1
			check("plate pop %s: P%d's own pop shown (%d frames) and rising (%s); its drawing's reach stays above the plate's drawn top, its seat panel's rim (least room %.1f px)" % [tag, t + 1, seen, str(rose), worst],
				seen > 10 and rose and worst >= -0.5)
			check("plate pop %s: P%d's seat panel found on every frame the pop shows (missing on %d)" % [tag, t + 1, no_panel], no_panel == 0)
			check("plate pop %s: one pop at a time on P%d (second with its own: %d frames; two of the turn's: %d)" % [tag, t + 1, both, two], both == 0 and two == 0)
			_game_release()
	TableScreen.fake_device = ""


## The seat panel (the plate's pewter rim, drawn) of seat i on the page now, or null.
func _seat_panel(i: int) -> Control:
	var out: Control = null
	var stack: Array = [h.page]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or not is_instance_valid(n):
			continue
		if n is Control and n.has_meta("seat_panel") and int(n.get_meta("seat_panel")) == i and n.is_visible_in_tree():
			out = n
		stack.append_array(n.get_children())
	return out


## 0.38.0d part 4 (Ben's card "Same rule (Recommended)"): a pop on a seat's dice row never covers that seat's name and
## score. c36 at 2, 3 and 4 players on the four phones, frame by frame (1/60 s) from the tap to the last landing: every
## pop from a seat has its whole drawing (its ink, outline and shadow, _pop_reach, at its scale that frame) below the
## bottom of the ink of that seat's name and score (part 6: the words themselves, not the plate's band), and the number
## sits on the seat's dice row while it holds there (part 5: no puff; until then a puff pressed under the line).
func test_dice_row_pop() -> void:
	for sins in [["gluttony", "lust", "wrath", "pride"], ["gluttony", "wrath", "pride"], ["gluttony", "pride"]]:
		var t: int = sins.size() - 1
		for dev in PHONES:
			await _at(dev, sins)
			await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[t].armed = true)
			await _rolled()
			tap("bite")
			tap("target%d" % t)
			await frames(1)
			var tag := "%s %dp P%d" % [dev, sins.size(), t + 1]
			var worst := INF      # least room between the plate's bottom and the pop's drawn top (layer pixels)
			var frames_up := 0    # frames with a seat's pop showing
			var off_row := 0      # seat pops that first showed off their dice row
			var held := {}
			var words_y: float = -INF   # the bottom of the plate's words' ink (layer pixels)
			var span: float = float(h.pop_run.get("span", 0.0))
			for f in int(ceil((span + 0.3) * 60.0)):
				await _game_step(1 / 60.0)
				if h.pop_run.is_empty():
					continue
				var inv: Transform2D = h.moment_layer.get_global_transform().affine_inverse()
				words_y = -INF
				for w in h.panels[t].plate.find_children("*", "Label", true, false):
					if w.is_visible_in_tree() and w.text != "":
						words_y = maxf(words_y, (inv * (w.get_global_transform() * h._ink_rect(w))).end.y)
				var rr: Rect2 = inv * h.panels[t].roll.get_global_rect()
				var up: Array = h.pop_run.pops.filter(func(p): return str(p.src) == "seat" and is_instance_valid(p.label) and p.label.modulate.a > 0.0)
				for p in up:
					frames_up += 1
					var lc: Vector2 = h.pop_center(p.label)
					worst = minf(worst, lc.y - h._pop_reach(p.label).x * p.label.scale.y - words_y)
					if not held.has(p.label):   # where it first shows: it holds there before it flies
						held[p.label] = true
						if not rr.grow(2.0).has_point(lc):
							off_row += 1
			check("dice-row pop %s: %d frames up, every seat pop's drawing under P%d's name and score words (least room %.1f px), on the row (%d off)" % [tag, frames_up, t + 1, worst, off_row],
				frames_up > 20 and worst >= -0.5 and words_y > -INF and off_row == 0)
			_game_release()
	TableScreen.fake_device = ""


## Feast (c06): +70 pops where its die burns away; Buy a die (b03): −50 on its token. Each lands and THIS TURN is whole.
func test_pops_sources() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		await _rolled()
		var before: int = h.s.seats[0].points - h.roll_before
		tap("feast")
		tap("confirm")
		await frames(1)
		var plan: Array = h.pop_run.get("pops", []).map(func(p): return "%s %s" % [p.src, MatchLog.signed(int(p.n))])
		await _game_step(0.1)
		var gone: Array = h.tray.get_children().filter(func(c): return c.has_meta("gone"))
		var at: Vector2 = _pops()[0][2] if not _pops().is_empty() else Vector2.ZERO
		check("pops %s c06 Feast: %s, at %s over its burning die %s" % [dev, str(plan), str(at), str(gone.map(func(g): return g.get_global_rect()))],
			plan == ["die +70"] and not gone.is_empty() and gone[0].get_global_rect().grow(4).has_point(at))
		await _game_step(1.0)
		check("pops %s c06: THIS TURN %s" % [dev, h.score_label.text], h.score_label.text == "+%d" % (before + 70))
		_game_release()
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [4, 5, 1, 2, 2])
		await _rolled()
		var b0: int = h.s.seats[0].points - h.roll_before
		tap("buy")
		await frames(1)
		var plan2: Array = h.pop_run.get("pops", []).map(func(p): return "%s %s %s" % [p.src, str(p.ref), MatchLog.signed(int(p.n))])
		await _game_step(0.1)
		var at2: Vector2 = _pops()[0][2] if not _pops().is_empty() else Vector2.ZERO
		var tok: Rect2 = h.btn.buy.get_global_rect() if h.btn.has("buy") else Rect2()
		check("pops %s b03 Buy a die: %s, at %s on its token %s" % [dev, str(plan2), str(at2), str(tok)],
			plan2 == ["button buy −50"] and tok.has_point(at2))
		# part 5 (Ben's card "A: outlined, no backing (Recommended)"): the token's words show round the number; nothing
		# covers them (part 2's puff and its token cover are gone)
		check("pops %s b03: no cover on the token (the drawer has no puffs: %s)" % [dev, str("puffs" in h.pop_run.drawer) if h.pop_run.has("drawer") else "no drawer"],
			h.pop_run.has("drawer") and not ("puffs" in h.pop_run.drawer))
		await _game_step(1.0)
		check("pops %s b03: THIS TURN %s" % [dev, h.score_label.text], h.score_label.text == h._sgn(b0 - 50))
		_game_release()
	TableScreen.fake_device = ""


## A tap lands every waiting pop at once (and goes on to what it touched); a redraw mid-pop shows the numbers landed and
## no pop doubled; Reduce Motion fades each pop where it is with no flight; still or headless, no pop at all; the Pops
## exports are there.
func test_pops_land() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		await _rolled()
		var big0: String = h.score_label.text
		tap("bite")
		tap("target3")
		await frames(1)
		await _game_step(0.4)
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		ev.position = Vector2(5, 5)
		h._input(ev)
		check("pops %s tap at 0.4 s: every pop landed at once (THIS TURN %s, pops %s, playing %s), the tap not taken (skip_tap %s)" % [dev, h.score_label.text, str(_pops()), str(h.pops_playing()), str(h.skip_tap)],
			h.score_label.text == big0 and _pops().is_empty() and not h.pops_playing() and not h.skip_tap)
		_game_release()
		# a redraw mid-pop: the new page shows the numbers landed, nothing pops again, the old page dropped
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		await _rolled()
		tap("bite")
		tap("target3")
		await frames(1)
		await _game_step(0.3)
		h._refresh()
		await frames(1)
		var ghosts: int = h.ghost_root.get_child_count() if h.ghost_root != null and is_instance_valid(h.ghost_root) else 0
		check("pops %s redraw mid-pop: THIS TURN %s, no pop playing (%s), none drawn (%s), old page dropped (%d)" % [dev, h.score_label.text, str(h.pops_playing()), str(_pops()), ghosts],
			h.score_label.text == big0 and not h.pops_playing() and _pops().is_empty() and ghosts == 0)
		_game_release()
		# Reduce Motion: at its source the whole time, fading out; THIS TURN takes it as it fades
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		h.reduce_motion = true
		await _rolled()
		tap("bite")
		tap("target3")
		await frames(1)
		await _game_step(0.1)
		var r0: Array = _pops()
		await _game_step(0.35)
		var r1: Array = _pops()
		check("pops %s Reduce Motion: +20 stays at its source (%s then %s), fading (%.2f), THIS TURN %s as it fades" % [dev, str(r0[0][2]), str(r1[0][2]), r1[0][1], h.score_label.text],
			r0[0][2].distance_to(r1[0][2]) < 1.0 and r1[0][1] < 1.0 and h.score_label.text == "+170" and is_equal_approx(h.score_label.scale.x, 1.0))
		_game_release()
		h.reduce_motion = false
	# still (headless here, as the tests' screen is): no pop; the number whole at once
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
	tap("ready")
	tap("roll")
	await frames()
	var n0: int = h.pops_played
	tap("bite")
	tap("target3")
	await frames()
	check("pops still: none (%d), THIS TURN whole (%s)" % [h.pops_played - n0, h.score_label.text], h.pops_played == n0 and h.score_label.text == "+150" and _pops().is_empty())
	var names: Array = h.get_property_list().map(func(p): return p.name)
	var want := ["POP_HOLD_S", "POP_FLIGHT_S", "POP_TEXT_PT", "POP_OUTLINE_PT", "POP_OUTLINE_COL", "POP_SHADOW_GROW_PT", "POP_SHADOW_BLUR_PT", "POP_SHADOW_DROP_PT", "POP_SHADOW_ALPHA", "POP_TRAIL_N", "POP_TRAIL_S", "POP_SCALE", "PUNCH_SCALE", "PUNCH_S"]
	var gone := ["POP_PUFF_K", "POP_PUFF_ALPHA", "POP_PUFF_PAD_PT"]
	check("pops: the exports (missing %s; still there %s), the mockup's starting values" % [str(want.filter(func(w): return not names.has(w))), str(gone.filter(func(w): return names.has(w)))],
		want.all(func(w): return names.has(w)) and not gone.any(func(w): return names.has(w))
		and h.POP_HOLD_S == 0.3 and h.POP_FLIGHT_S == 0.3 and h.POP_TEXT_PT == 28.0 and h.POP_OUTLINE_PT == 2.7 and h.POP_OUTLINE_COL == Color8(16, 9, 7)
		and h.POP_SHADOW_GROW_PT == 0.3 and h.POP_SHADOW_BLUR_PT == 2.0 and h.POP_SHADOW_DROP_PT == 2.0 and h.POP_SHADOW_ALPHA == 0.85)
	TableScreen.fake_device = ""


## The breakdown line is gone; the ledger card's rows read as sentences (no "incl.", "(Out of Purgatory)"), a free
## ability's row says Free (a Strike that lends a die; Superiority armed while free).
func test_ledger_sentences() -> void:
	for dev in PHONES:
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		tap("ready")
		tap("roll")
		tap("strike")
		tap("target1")
		await frames()
		if h.btn.has("choose_die"):
			tap("choose_die")
		await frames()
		var bd: Array = h.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("breakdown"))
		tap("ledger_open")
		await frames()
		var words: String = h.ledger_words
		check("ledger %s: no breakdown line (%d), the Strike row says Free (%s)" % [dev, bd.size(), words],
			bd.is_empty() and words.contains("Strike Free") and not words.contains("Strike 0"))
		tap("ledger_close")
	for st in [{"hubris": "won"}, {"glance": 5}, {"drip": true}, {"escaped": true}, {"aura": true}]:
		h.last_r = {"faces": [6, 5, 4], "beat": 100}
		h.last_r.merge(st, true)
		var n: String = h._roll_note(h.s.turn)
		check("ledger note %s: ‘%s’ a sentence (no incl., ends with a full stop)" % [str(st), n], not n.contains("incl.") and n.ends_with(".") and n.left(1) == n.left(1).to_upper())
	TableScreen.fake_device = ""



## Group B (Ben's cards, fix round B), on the four phones: B1 the lender's one tag "Lent to P1" (no "die out", "Die
## taken" or "Lent a die to"), in the plain style on two lines where it breaks (B2); B3 another's Spark on your turn
## leaves your "Your turn" ribbon, and the Spark sheet out of turn opens with whose Spark it is; B4 "Superiority armed"
## (a Grasp copy too); B5 Feast's hint after Grasp gives the net.
func test_group_b() -> void:
	for dev in PHONES:
		# B1: Strike, the target lends a die
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		tap("ready")
		tap("roll")
		tap("strike")
		tap("target1")
		await frames()
		if h.btn.has("choose_die"):
			tap("choose_die")
		await frames()
		var st: String = h._status(1)
		var shown_w: String = seat_text(1).replace("\n", " ")
		check("B1 %s: the lender's status ‘%s’ is the one tag Lent to P1 (shown ‘%s’)" % [dev, st, shown_w],
			st.contains("Lent to P1") and not st.contains("die out") and not st.contains("Die taken") and not st.contains("Lent a die") and shown_w.contains("Lent to P1"))
		# B4: Pride armed, on another's turn
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		check("B4 %s: Pride's status ‘%s’ says Superiority armed" % [dev, h._status(3)], h._status(3).contains("Superiority armed"))
		# B3: Wrath (P3) Sparks before Player 2 rolls, on Player 2's turn; two seats show a 5 or 6, so the sheet opens
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(1, [4, 4, 4])
		tap("ready")
		await frames()
		if can_tap("spark_out"):
			tap("spark_out")
			await frames()
			var title: String = h.felt_words[0]   # #116: its title says it, its sentence is gone
			check("B3 %s: the Spark sheet out of turn opens with whose Spark it is (‘%s’)" % [dev, title], title.begins_with("PLAYER 3’S SPARK"))
			var tgt: int = 0 if h.btn.has("target0") else 3
			spark_pick(tgt)
			await frames()
			var ribbons: Array = h.view_root.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("ribbon") and n.is_visible_in_tree()).map(func(n): return str(n.get_meta("ribbon")))
			check("B3 %s: after P3's Spark on P%d, Player 2 has no Your turn ribbon (%s)" % [dev, tgt + 1, str(ribbons)], ribbons.is_empty() and h.s.turn == 1)
		else:
			check("B3 %s: Wrath's Spark is on its window before Player 2 rolls (on screen: %s)" % [dev, str(h.btn.keys())], false)
		# B5: Envy's Grasp copies Feast; the hint gives the net
		await _at(dev, ["envy", "gluttony", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
		tap("ready")
		tap("roll")
		tap("grasp")
		await frames()
		var net: int = int(h.s.cfg.feast_gain) - Rules.cost_now(h.s, 0, "grasp")
		check("B5 %s: Feast's hint after Grasp ‘%s’" % [dev, h._armed_hint()], h._armed_hint() == "Give up your 4 and gain %d after Grasp." % net)
	TableScreen.fake_device = ""


## Group C, on the four phones: d24 a used ability's token says Used (a used free Bite kept "20 points"); c82 Aura's
## result has a verb and the pick line's wording; c24 Tribute's gain is a sentence under the ability's row.
func test_group_c() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		await frames()
		tap("ready")
		tap("roll")
		tap("bite")
		tap("target3")
		await frames()
		var sub: Array = h.btn.bite.find_children("*", "Label", true, false).map(func(l): return l.text) if h.btn.has("bite") else []
		check("d24 %s: Bite used, its token says Used (%s)" % [dev, str(sub)], sub.has("Used") and not sub.any(func(t): return t.contains("points")))
	var r := {"target": 1, "gross": 10}
	var line: String = h.result_line(r, "aura")
	check("c82: Aura's result ‘%s’" % line, line.begins_with("Next turn, Player 2 rolls one die twice and keeps the lower. ") and line.ends_with(" 10."))
	check("c82: the Sin pick's line ‘%s’" % TableScreen.pick_short("aura", h.s.cfg), TableScreen.pick_short("aura", h.s.cfg) == "Next turn, a player rolls one die twice and keeps the lower.")
	var tw: String = h.tribute_words({"tribute": {"seat": 1, "gain": 10}})
	check("c24: Tribute's words ‘%s’; none for no gain (‘%s’)" % [tw, h.tribute_words({})], tw == " Player 2 gained 10 from Tribute. It cost you nothing." and h.tribute_words({}) == "")
	TableScreen.fake_device = ""


## Group D's strings (chat's wordings, the string table in the handoff).
func test_group_d_strings() -> void:
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	var bad: Array = []
	# D1 the free banner, one wording
	var fl: String = h.free_line("bite")
	if not fl.ends_with(": Bite is free.") or fl.contains("costs nothing"):
		bad.append("D1 " + fl)
	# D2 no "Always on." in Greed's and Sloth's card text
	for sn in ["greed", "sloth"]:
		for t in ["t1", "t2"]:
			if str(Sins.INFO[sn][t].text).contains("Always on."):
				bad.append("D2 %s %s" % [sn, t])
	# D4 and D5: "roll at least one 1, 2 or 3", number groups kept with no-break spaces
	var how: String = "\n".join(TableScreen.HOWTO.map(func(x): return str(x)))
	for want in ["Roll a 1,\u00a02,\u00a0or\u00a03 next turn to get out", "4,\u00a05,\u00a0and\u00a06", "unless\u00a0you\u00a0Feast", "You can use one ability each turn."]:
		if not how.contains(want):
			bad.append("D4/5/19 How to play lacks ‘%s’" % want.replace("\u00a0", "~"))
	# D8 Bite's verb, D9 Pride's rule
	var bite_s: String = TableScreen.pick_short("bite", h.s.cfg) if TableScreen.pick_short("bite", h.s.cfg) != "" else ""
	var pride_s: String = TableScreen.pick_short("superiority", h.s.cfg)
	if pride_s != "The first player who uses an ability on you loses %d." % int(h.s.cfg.superiority_loss):
		bad.append("D9 " + pride_s)
	if bite_s.to_lower().contains("take "):
		bad.append("D8 " + bite_s)
	# the win table's headings say what they count (2027-01-01), D14 LEAVE
	if TableScreen.WIN_COLS.map(func(w): return w.replace("\n", " ")) != ["SCORE", "BEST ROLL", "POINTS TAKEN", "TIMES IN PURGATORY"]:
		bad.append("49 " + str(TableScreen.WIN_COLS))
	if not TableScreen.LEAVE.contains("LAST\u00a0MATCH on the main menu"):
		bad.append("D14 " + TableScreen.LEAVE)
	# D17 the short names
	if TableScreen.SHORT.deal != "Deal" or TableScreen.SHORT.drip != "Drip":
		bad.append("D17 %s %s" % [TableScreen.SHORT.deal, TableScreen.SHORT.drip])
	check("D strings: %s" % str(bad), bad.is_empty())
	# D10 the target card's rows, verb first (Wrath's Strike)
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("strike")
	await frames()
	var row_s: String = row_words(1)
	check("D10 Strike's row ‘%s’" % row_s, row_s == "Costs them %d or lends you a die" % int(h.s.cfg.strike_loss))
	# D24 Feast's confirm
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("feast")
	await frames()
	check("D24 Feast's confirm ‘%s’" % words("confirm"), words("confirm") == "Destroy the 4, +%d" % int(h.s.cfg.feast_gain))
	# D15 the Hubris card's line
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(3, [6, 6, 5, 2, 1], func():
		h.s.seats[2].last_roll = [6, 6, 5]
		h.s.seats[2].last_score = 170)
	tap("ready")
	tap("hubris")
	await frames()
	var hub: Array = h.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree() and l.text.contains("to beat")).map(func(l): return l.text)
	check("D15 the Hubris line %s" % str(hub), not hub.is_empty() and hub[0].begins_with("Roll your ") and hub[0].ends_with("’s last roll.") and not hub[0].begins_with("("))
	# D18 the leader's own banner
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(1, [4, 4, 4], func(): Rules.add_points(h.s, 1, 1000 - h.s.seats[1].points))
	tap("ready")
	await frames()
	check("D18 the leader's own turn ‘%s’" % h.final_shown, h.final_beat.text == "YOU LEAD" and not h.final_shown.contains("BEAT"))
	# D22 the Sin pick's ability names in all caps, as the sheets and the target card
	await screen(null, 1, true)
	tap("pick")
	await frames()
	var names: Dictionary = {}
	for sn in Config.SINS:
		for t in ["t1", "t2"]:
			names[str(Sins.INFO[sn][t].name).to_lower()] = true
	var seen_n: Array = h.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree() and names.has(l.text.to_lower())).map(func(l): return l.text)
	check("D22 the Sin pick's ability names %s, all caps" % str(seen_n), seen_n.size() >= 2 and seen_n.all(func(t): return t == t.to_upper()))
	TableScreen.fake_device = ""


## Group D's layout, on the four phones: D20 the Settings switch as wide as Show and Open; D26 the pass page's Menu
## 64 x 44 (the table's); D28 a Menu card on the win page hangs under the win title; D34 with the Sin sheet up the Sin
## pick's pages are hidden (Close's 12 under its column is test_sheet_gap's); D25 a band card whose tiles fit one width
## has them all that width.
func test_group_d_layout() -> void:
	check("D20 the Settings switch %.0f wide, Show and Open %.0f" % [TableScreen.SETTINGS_SWITCH_W, TableScreen.SETTINGS_ACTION_W], TableScreen.SETTINGS_SWITCH_W == TableScreen.SETTINGS_ACTION_W)
	for dev in PHONES:
		# D34: the sheet covers the pick fully, on a screen of its own (the pick's pages shown before, hidden under it)
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		tap("pick")
		await frames()
		var was_shown: bool = h.pick_strip.is_visible_in_tree()
		tap("pick_rules")
		await frames()
		var still_shown: bool = h.pick_strip.is_visible_in_tree()
		check("D34 %s: with the Sin's rules sheet up, the Sin pick's pages are hidden (shown before %s, under the sheet %s)" % [dev, str(was_shown), str(still_shown)],
			was_shown and h.pick_rules and not still_shown)
		tap("pick_rules_close")
		await frames()
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		tap("ready")
		tap("roll")
		tap("pass")
		await frames()
		var mz: Vector2 = h.help_btn.size / h.pt_k if h.help_btn != null and is_instance_valid(h.help_btn) else Vector2.ZERO
		check("D26 %s: the pass page's Menu %s pt" % [dev, str(mz.round())], absf(mz.x - 64.0) < 1.0 and absf(mz.y - 44.0) < 1.0)
		# D25: Grasp with two to copy (c72), a band card
		await _at(dev, ["envy", "gluttony", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func():
			h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
			h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
		tap("ready")
		tap("roll")
		tap("grasp")
		await frames()
		var cards: Array = h.find_children("*", "VBoxContainer", true, false).filter(func(c): return c.has_meta("band_card") and c.is_visible_in_tree())
		if cards.is_empty():
			check("D25 %s: Grasp's band card is up" % dev, false)
		else:
			var sw: float = float(cards[0].get_meta("same_w"))
			var ws: Array = cards[0].find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree()).map(func(b): return snappedf(b.size.x, 0.5))
			check("D25 %s: Grasp's band card one width (same_w %.1f, buttons %s)" % [dev, sw, str(ws)], sw > 0.0 and ws.size() >= 3 and ws.all(func(w): return absf(w - ws[0]) <= 1.0))
		# D28: the Menu card on the win page hangs under the title
		await _at(dev, ["gluttony", "lust", "pride", "wrath"])
		tap("deal")
		h.s.seats[0].points = 1110
		h.s.winner = 0
		h.s.phase = Rules.OVER
		h.view = "turn"
		h._refresh()
		await frames()
		tap("end_menu")
		await frames()
		var tr: Rect2 = h.title.get_global_rect()
		var panels: Array = h.find_children("*", "PanelContainer", true, false).filter(func(c): return c.is_visible_in_tree() and c.get_global_rect().size.y > h.pt_k * 100 and c.get_global_rect().position.y >= tr.position.y - 1.0 and not c.has_meta("strip"))
		var top: float = INF
		for pc in panels:
			if pc.find_children("*", "Button", true, false).any(func(b): return b.has_meta("key") and str(b.get_meta("key")).begins_with("menu_")) or pc.find_children("*", "Button", true, false).any(func(b): return h.btn.values().has(b) and str(h.btn.find_key(b)).begins_with("menu_")):
				top = minf(top, pc.get_global_rect().position.y)
		# part 8 (chat: "12 pt from the foot of the title's drawn letters to the card's drawn rim"): the title's glyph ink
		# (its outlines, not its line box) and the panel's metal (re-measured here from the piece's picture: the first
		# light row at its middle column, under the dark outline that does not show on the dark page)
		var foot: float = (h.title.get_global_transform() * h._ink_rect(h.title)).end.y
		var metal: float = top + _panel_metal_rows() * Kit.ART_PT * h.pt_k
		check("D28 %s: the title's one line (%d)" % [dev, h.title.get_line_count()], h.title.get_line_count() == 1)
		check("D28 %s: the Menu card's drawn rim %.1f pt under the win title's drawn foot (12 +-1)" % [dev, (metal - foot) / h.pt_k], top < INF and absf((metal - foot) / h.pt_k - 12.0) <= 1.0)
	# card 3 (Ben's card "Full agreed wording (Recommended)"): every Sin pick line whole on the page, wrapped where long,
	# the same line height as the others
	for dev in PHONES:
		TableScreen.fake_device = dev
		var d: Dictionary = TableScreen.DEVICES[dev]
		await screen(null, 1, true, ["wrath", "pride", "gluttony", "envy"], int(d.h * 3.0), int(d.w * 3.0))
		tap("pick")
		await frames()
		for st in 6:
			tap("pick_next")   # on to Sloth, the page rebuilt each step (Aura's line in view)
		await frames()
		var bad: Array = []
		var one_h := -1.0
		for l in h.find_children("*", "Label", true, false).filter(func(x): return x.has_meta("short")):
			var need: Vector2 = l.get_minimum_size()
			var lr: Rect2 = l.get_global_rect()
			var pg: Rect2 = l.get_parent().get_global_rect()
			var lines: int = l.get_line_count()
			if need.y > l.size.y + 0.5 or lr.position.x < pg.position.x - 0.5 or lr.end.x > pg.end.x + 0.5 or l.get_visible_line_count() < lines:
				bad.append("%s (%d lines, needs %.0f of %.0f)" % [str(l.get_meta("short")), lines, need.y, l.size.y])
			if lines == 1:
				one_h = l.size.y if one_h < 0.0 else one_h
		var aura: Array = h.find_children("*", "Label", true, false).filter(func(x): return x.has_meta("short") and str(x.get_meta("short")) == "aura")
		check("card 3 %s: every pick line whole on its page (%s); Aura's on %d lines" % [dev, str(bad), aura[0].get_line_count() if not aura.is_empty() else 0],
			bad.is_empty() and not aura.is_empty() and aura[0].get_line_count() >= 1)   # one line since #118's shorter words
	TableScreen.fake_device = ""


## The pewter panel's picture: rows from its top to the first light row of its metal at its middle column (the rows above
## are clear or the dark outline).
func _panel_metal_rows() -> float:
	var img: Image = Kit.tex("panel_pewter").get_image()
	if img.is_compressed():
		img.decompress()
	for y in img.get_height():
		var c := img.get_pixel(img.get_width() / 2, y)
		if c.a > 0.95 and (c.r + c.g + c.b) / 3.0 > 0.35:
			return float(y)
	return -1.0


## 0.38.0d part 5: a wrapping label put by hand (_put) into a parent already on screen keeps the frame it was given.
## Before the fix _put added the node first and sized it after; the label then worked out its least height at width 0
## (a word a line) and was held to it: the Sin pick's ability lines came out 722 x 1284 px after the arrows rebuilt the
## page, and the moments' line on moment_layer had the same order. Checked two ways: a long line put on moment_layer,
## and every Sin pick line on every page after the arrows rebuilt it (each the height _put gave it, not more).
func test_put_wrap() -> void:
	for dev in PHONES:
		TableScreen.fake_device = dev
		var d: Dictionary = TableScreen.DEVICES[dev]
		await screen(null, 1, true, ["wrath", "pride", "gluttony", "envy"], int(d.h * 3.0), int(d.w * 3.0))
		tap("pick")
		await frames()
		for st in 6:
			tap("pick_next")   # the page rebuilt each step, its parent on screen
			await frames()
			var tall: Array = []
			for l in h.find_children("*", "Label", true, false).filter(func(x): return x.has_meta("short")):
				if l.size.y > l.custom_minimum_size.y + 0.5 or l.size.x > l.custom_minimum_size.x + 0.5:
					tall.append("%s %s, given %s" % [str(l.get_meta("short")), str(l.size.round()), str(l.custom_minimum_size.round())])
			check("put wrap %s, Sin pick step %d: every ability line the size it was given (%s)" % [dev, st + 1, str(tall)], tall.is_empty())
		# the table's moments layer (the Sin pick has none): a turn page on screen (part 6: the test joined the file's run
		# list, where the Sin pick left moment_layer null; with only= it had run after a table page)
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		tap("ready")
		await frames()
		check("put wrap %s: the turn page's moments layer is there" % dev, h.moment_layer != null and is_instance_valid(h.moment_layer))
		var w := Label.new()
		w.text = "A long line of words that wraps onto more than one line on any phone in this game."
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h._put(h.moment_layer, w, Rect2(16, 100, 300, 200))
		await frames()
		var want: Vector2 = Vector2(300, 200) * h.pt_k
		check("put wrap %s: a wrapping label put on moment_layer is %s, given %s" % [dev, str(w.size.round()), str(want.round())], w.size.distance_to(want) < 1.0)
		w.queue_free()
	TableScreen.fake_device = ""


## 0.38.0d part 6 (chat's correction 1 of part 5): the pops are set in THIS TURN's own face, so a pop matches the number
## it lands in: the pop's font is the score's (cinzel_bold, under the score's line trim), and Digits-Title is not used.
func test_pop_face() -> void:
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
	await _rolled()
	tap("bite")
	tap("target3")
	await frames(1)
	await _game_step(0.1)
	var pops: Array = h.moment_layer.get_children().filter(func(c): return c is Label and (c.has_meta("pop") or c.has_meta("hit_amount")))
	# THIS TURN's font is cinzel_bold under its line trim (_tight copies the font file and the weight, no fallbacks)
	var sf: FontVariation = h.score_label.get_theme_font("font")
	var faces: Array = pops.map(func(l): return l.get_theme_font("font"))
	var same: bool = faces.all(func(f): return f is FontVariation and f.base_font == sf.base_font and f.variation_opentype == sf.variation_opentype and f.fallbacks.is_empty())
	# get_script_constant_map() lists a script's own constants only; since the split (session #46) they sit in the chain's
	# first files (ui/table/), so every link of the chain is asked
	var consts: Dictionary = {}
	for sc in _chain_of(h.get_script()):
		consts.merge(sc.get_script_constant_map())
	check("pop face: the pops' font (%s, %s) is THIS TURN's (%s, %s); Digits-Title gone (%s)" % [str(faces[0].base_font.resource_path) if not faces.is_empty() else "none", str(faces[0].variation_opentype) if not faces.is_empty() else "", sf.base_font.resource_path, str(sf.variation_opentype), str(not consts.has("DIGITS_TITLE_FILE"))],
		pops.size() >= 2 and same and sf.fallbacks.is_empty() and not consts.has("DIGITS_TITLE_FILE"))
	_game_release()
	TableScreen.fake_device = ""


## Script sc and every script of the chain it extends, sc first: for the screen, ui/table_screen.gd then the files of
## ui/table/ it extends (the split, session #46), found through the extends links so a file added to the chain is read.
func _chain_of(sc: Script) -> Array:
	var out: Array = []
	while sc != null:
		out.append(sc)
		sc = sc.get_base_script()
	return out


## The ink of label l in global pixels.
func _ink_g(l: Label) -> Rect2:
	return l.get_global_transform() * h._ink_rect(l)


## 0.38.0d part 6 (Ben, 2026-12-15: "its also not centered"): every pop starts centered on its source, across and up and
## down, by the box of its whole number's ink (sign included): on a seat's dice row the row's middle (its dice as drawn),
## on a token the token's middle, Feast's +70 on its burning die, and a seat's matching pop over its plate's middle
## across (it stands above the plate by Ben's earlier card). Each pop's first whole frame: its ink's middle within 1 pt
## of its source's, except where the seat's name and score push a dice-row pop down, which is measured and named.
func test_pop_center() -> void:
	var pushed: Array = []
	for sins in [["gluttony", "lust", "wrath", "pride"], ["gluttony", "wrath", "pride"], ["gluttony", "pride"]]:
		var t: int = sins.size() - 1
		for dev in PHONES:
			await _at(dev, sins)
			await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[t].armed = true)
			await _rolled()
			tap("bite")
			tap("target%d" % t)
			await frames(1)
			var tag := "%s %dp" % [dev, sins.size()]
			var first := {}
			var hit_x := INF
			var span: float = float(h.pop_run.get("span", 0.0))
			for f in int(ceil((span + 0.3) * 60.0)):
				await _game_step(1 / 60.0)
				if h.pop_run.is_empty():
					break
				for p in h.pop_run.pops:
					if is_instance_valid(p.label) and p.label.modulate.a >= 0.99 and not first.has(p.label):
						var dice := Rect2()
						for c in h.panels[t].roll.get_children():
							if c is Control and c.visible and c.size.x > 0.0:
								dice = c.get_global_rect() if dice.size == Vector2.ZERO else dice.merge(c.get_global_rect())
						first[p.label] = [p.label.text, _ink_g(p.label).get_center(), dice.get_center(), float(p.label.get_meta("pop_push", 0.0))]
				var hl: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount") and int(c.get_meta("hit_amount")) == t)
				if hit_x == INF and not hl.is_empty() and hl[0].modulate.a >= 0.99:
					hit_x = _ink_g(hl[0]).get_center().x - h.panels[t].plate.get_global_rect().get_center().x
			for l in first:
				var e: Array = first[l]
				var d: Vector2 = e[1] - e[2]
				var push: float = e[3]
				if push > 0.0:
					pushed.append("%s %s down %.1f pt" % [tag, e[0], push / h.pt_k])
				check("pop center %s %s on P%d's dice row: its ink's middle %s off the row's (%.1f pt across, %.1f pt down; pushed %.1f pt by the name and score)" % [tag, e[0], t + 1, str(d.round()), d.x / h.pt_k, d.y / h.pt_k, push / h.pt_k],
					absf(d.x) <= h.pt_k and absf(d.y - push) <= h.pt_k)
			check("pop center %s: two seat pops seen (%d); P%d's matching pop over its plate's middle (%.1f pt across)" % [tag, first.size(), t + 1, hit_x / h.pt_k], first.size() == 2 and absf(hit_x) <= h.pt_k)
			_game_release()
	print("pop center: pushed down by the name and score: %s" % (str(pushed) if not pushed.is_empty() else "none"))
	# Feast's die (c06) and Buy a die's token (b03), at 4 players on the four phones
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		await _rolled()
		tap("feast")
		tap("confirm")
		await frames(1)
		var seen := false
		for f in 30:
			await _game_step(1 / 60.0)
			var up: Array = h.pop_run.get("pops", []).filter(func(p): return is_instance_valid(p.label) and p.label.modulate.a >= 0.99)
			if not up.is_empty():
				var gone: Array = h.tray.get_children().filter(func(c): return c.has_meta("gone"))
				var d: Vector2 = _ink_g(up[0].label).get_center() - (gone[0].get_global_rect().get_center() if not gone.is_empty() else Vector2(INF, INF))
				check("pop center %s c06 Feast's +70 on its die: %.1f pt across, %.1f pt down" % [dev, d.x / h.pt_k, d.y / h.pt_k], absf(d.x) <= h.pt_k and absf(d.y) <= h.pt_k)
				seen = true
				break
		check("pop center %s c06: the +70 seen whole" % dev, seen)
		_game_release()
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [4, 5, 1, 2, 2])
		await _rolled()
		tap("buy")
		await frames(1)
		seen = false
		for f in 30:
			await _game_step(1 / 60.0)
			var up: Array = h.pop_run.get("pops", []).filter(func(p): return is_instance_valid(p.label) and p.label.modulate.a >= 0.99)
			if not up.is_empty():
				var d: Vector2 = _ink_g(up[0].label).get_center() - h.btn.buy.get_global_rect().get_center()
				check("pop center %s b03 Buy a die's −50 on its token: %.1f pt across, %.1f pt down" % [dev, d.x / h.pt_k, d.y / h.pt_k], absf(d.x) <= h.pt_k and absf(d.y) <= h.pt_k)
				seen = true
				break
		check("pop center %s b03: the −50 seen whole" % dev, seen)
		_game_release()
	TableScreen.fake_device = ""


## 0.38.0d part 6 (Ben's card "Dim the words (Recommended)"): while Buy a die's −50 holds on its token (b03), the token's
## words dim to POP_TOKEN_DIM, down with the pop's fade-in and back over its flight; the token's frame and state do not
## change. Back to whole after the flight, after a tap that lands the pops and after a rebuild mid-pop; Reduce Motion
## dims at once and brings them back when the pop has faded; still, nothing.
func test_token_dim() -> void:
	for dev in PHONES:
		for mode in ["motion", "tap", "rebuild", "reduce"]:
			await _at(dev, ["wrath", "lust", "gluttony", "pride"])
			await _mock(0, [4, 5, 1, 2, 2])
			h.reduce_motion = mode == "reduce"
			await _rolled()
			tap("buy")
			await frames(1)
			var b: Button = h.btn.buy
			var lettering: Control = b.get_meta("lettering")
			var frame0: Color = b.modulate
			var tag := "%s %s" % [dev, mode]
			await _game_step(0.02)
			var early: float = lettering.modulate.a
			await _game_step(0.2)
			var held: float = lettering.modulate.a
			check("token dim %s: the words dim while the −50 holds (%.2f at 0.02 s, %.2f at 0.22 s, want %.2f), the token's frame as it was (%s)" % [tag, early, held, h.POP_TOKEN_DIM, str(b.modulate)],
				absf(held - h.POP_TOKEN_DIM) < 0.01 and b.modulate == frame0 and (early > h.POP_TOKEN_DIM + 0.05 if mode != "reduce" else absf(early - h.POP_TOKEN_DIM) < 0.01))
			match mode:
				"motion", "reduce":
					await _game_step(h.POP_HOLD_S + h.POP_FLIGHT_S)
					check("token dim %s: back whole after the pop (%.2f)" % [tag, lettering.modulate.a], is_equal_approx(lettering.modulate.a, 1.0))
				"tap":
					var ev := InputEventMouseButton.new()
					ev.button_index = MOUSE_BUTTON_LEFT
					ev.pressed = true
					ev.position = Vector2(5, 5)
					h._input(ev)
					check("token dim %s: back whole at the tap (%.2f)" % [tag, lettering.modulate.a], is_equal_approx(lettering.modulate.a, 1.0))
				"rebuild":
					h._refresh()
					await frames(1)
					var dim: Array = h.find_children("*", "Button", true, false).filter(func(x): return x.has_meta("lettering") and is_instance_valid(x.get_meta("lettering")) and x.get_meta("lettering").modulate.a < 0.999)
					check("token dim %s: no token dimmed after the rebuild (%s)" % [tag, str(dim.map(func(x): return x.get_meta("key")))], dim.is_empty())
			_game_release()
			h.reduce_motion = false
	# still (headless here): no pop, no dim
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [4, 5, 1, 2, 2])
	tap("ready")
	tap("roll")
	await frames()
	tap("buy")
	await frames()
	var dimmed: Array = h.find_children("*", "Button", true, false).filter(func(x): return x.has_meta("lettering") and x.get_meta("lettering").modulate.a < 0.999)
	check("token dim still: nothing dimmed (%d)" % dimmed.size(), dimmed.is_empty())
	var names: Array = h.get_property_list().map(func(p): return p.name)
	check("token dim: POP_TOKEN_DIM %.2f and POP_TOKEN_DIM_S %.2f exported" % [h.POP_TOKEN_DIM, h.POP_TOKEN_DIM_S], names.has("POP_TOKEN_DIM") and names.has("POP_TOKEN_DIM_S") and h.POP_TOKEN_DIM == 0.33 and h.POP_TOKEN_DIM_S == 0.15)
	TableScreen.fake_device = ""


const MatchLog = preload("res://ui/match_log.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")


## 0.38.0d part 8 (D34, chat: "12 pt from the last ability panel's drawn rim to Close's drawn frame"): on the Sin pick's
## rules sheet of every Sin on the four phones, where the sheet does not scroll, the last ability panel's foot is 12 +-1
## pt above Close, and the scroll box ends where its words end (before part 8 it was about 7 pt taller than its column,
## 42 pt on the iPhone Max's Wrath sheet: the height was an estimate).
func test_sheet_gap() -> void:
	for dev in PHONES:
		await _at(dev, ["wrath", "pride", "gluttony", "envy"])
		tap("pick")
		await frames()
		for sin in Config.SINS:
			h._on_pick(sin)
			tap("pick_rules")
			await frames()
			var sc: ScrollContainer = h.pick_card.find_children("*", "ScrollContainer", true, false).filter(func(c): return c.has_meta("sin_scroll"))[0]
			var panels: Array = sc.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("ability_panel"))
			var close_r: Rect2 = h.btn.pick_rules_close.get_global_rect()
			var last_end: float = panels[-1].get_global_rect().end.y
			var gap: float = (close_r.position.y - last_end) / h.pt_k
			var extra: float = (sc.get_global_rect().end.y - last_end) / h.pt_k
			if h.sin_sheet_fit.scrolls:
				check("D34 %s %s: the sheet scrolls; Close 12 under its box (%.1f pt)" % [dev, sin, (close_r.position.y - sc.get_global_rect().end.y) / h.pt_k], absf((close_r.position.y - sc.get_global_rect().end.y) / h.pt_k - 12.0) <= 1.0)
			else:
				check("D34 %s %s: the last panel's foot %.1f pt above Close (12 +-1), the box %.1f pt past it" % [dev, sin, gap, extra], absf(gap - 12.0) <= 1.0 and absf(extra) <= 1.0)
			tap("pick_rules_close")
			await frames()
	TableScreen.fake_device = ""


## Any info mark under node: a node with the mark's meta, or a Label reading "i" (the coin's letter).
func _marks_under(n: Node) -> Array:
	return n.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("info_mark") or (c is Label and c.text == "i"))


## 0.38.0d part 8 (Ben, 2026-12-15: "i really dont like the i icon at all. the player should just tap the sins window";
## cards "Remove it there too (Recommended)" and "One more first-match tip (Recommended)"): no info mark on any window at
## 2, 3 and 4 players on the four phones, none on the tip strip (its words take the coin's room, TIP_GAP on both sides);
## a tap on a window still opens the seat's card, and its Sin card button the Sin card.
func test_no_info_mark() -> void:
	var all := ["gluttony", "lust", "wrath", "pride"]
	for dev in PHONES:
		for n in [2, 3, 4]:
			await _at(dev, all.slice(4 - n))
			await _mock(0, [6, 5, 4, 2, 1])
			tap("ready")
			tap("roll")
			await frames()
			var marks: Array = _marks_under(h)
			check("no info mark: %s at %d players, the turn page (%d found)" % [dev, n, marks.size()], marks.is_empty())
			tap("sin1")
			await frames()
			check("no info mark: %s at %d players, a window tap opens the seat card" % [dev, n], h.seat_card.visible and h.seat_show == 1)
			tap("seat_sin")
			await frames()
			check("no info mark: %s at %d players, ... and its Sin card button the Sin card" % [dev, n], h.sin_card.visible and not h.seat_card.visible)
			tap("close")
			await frames()
		h._tip_show("roll", "Roll your dice. 4, 5, and 6 score 40, 50, and 60; 1, 2, and 3 score nothing.")
		await frames()
		var pc: Control = h.tip_strip
		var labels: Array = pc.find_children("*", "Label", true, false)
		var reach: float = Kit.panel_reach(pc.size, h.pt_k)
		var l: Label = labels[0] if labels.size() == 1 else null
		var left: float = (l.global_position.x - pc.global_position.x - reach) / h.pt_k if l != null else -1.0
		var right: float = (pc.global_position.x + pc.size.x - l.global_position.x - l.size.x - reach) / h.pt_k if l != null else -1.0
		check("no info mark: %s, the tip strip has its words alone (%d marks, %d labels), TIP_GAP each side (left %.1f, right %.1f pt)" % [dev, _marks_under(pc).size(), labels.size(), left, right],
			_marks_under(pc).is_empty() and l != null and absf(left - h.TIP_GAP) <= 0.5 and absf(right - h.TIP_GAP) <= 0.5)
		h._tip_close()
	TableScreen.fake_device = ""


## 0.38.0d part 8: the window tip, "window" after "roll" in TIPS: "Tap a Sin’s window to see their card." On the first
## turn of a person after the roll tip was seen, nothing armed, no card open; never in a turn another tip showed in;
## once a phone (tips_seen, [prompts]). And the awaken tip's new words.
func test_window_tip() -> void:
	check("window tip: TIPS has \"window\" right after \"roll\" (%s)" % str(TableScreen.TIPS), TableScreen.TIPS.find("window") == TableScreen.TIPS.find("roll") + 1 and TableScreen.TIPS.has("window"))
	if not TableScreen.TIPS.has("window"):
		return
	for f in [TableScreen.settings_path]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	tap("deal")
	h.tips = true
	tap("ready")
	await frames()
	check("window tip: turn 1 shows the roll tip, not the window tip (%s)" % h.tip_key, h.tip_key == "roll")
	h._tip_close()
	h.tips = false   # the buy tip stays unseen for turn 2
	tap("roll")
	tap("pass")
	await frames()
	h.tips = true
	tap("ready")
	await frames()
	check("window tip: the next person's turn shows it (%s)" % h.tip_key, h.tip_key == "window")
	check("window tip: its words (%s)" % (str(h.tip_strip.get_meta("words")) if h.tip_strip != null else ""), h.tip_strip != null and str(h.tip_strip.get_meta("words")) == "Tap a Sin’s window to see their card.")
	var c := ConfigFile.new()
	c.load(TableScreen.settings_path)
	check("window tip: saved as seen", bool(c.get_value("prompts", "window", false)))
	h._tip_close()
	tap("roll")
	await frames()
	check("window tip: no other tip in its turn (the buy tip waits: %s)" % h.tip_key, h.tip_key == "" and not h.tips_seen.has("buy"))
	tap("pass")
	tap("ready")
	tap("roll")
	await frames()
	check("window tip: ... the buy tip shows on a later turn (%s)" % h.tip_key, h.tip_key == "buy")
	h._tip_close()
	# once a phone: a new table on the same settings does not show it again
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	tap("deal")
	h.tips = true
	h._load_settings()
	tap("ready")
	await frames()
	check("window tip: once a phone (%s)" % h.tip_key, h.tip_key != "window")
	# not while armed or a card is up: the roll tip seen long ago (no turn known), every other tip seen
	DirAccess.remove_absolute(TableScreen.settings_path)
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await frames()
	h.tips = true
	for k in TableScreen.TIPS:
		if k != "window":
			h.tips_seen[k] = true
	tap("bite")
	await frames()
	check("window tip: not while an ability is armed (%s)" % h.tip_key, h.tip_key == "")
	h.tips = false   # a cancel shows the tip at once (_refresh checks it): the card is opened with tips off, then on
	tap("back")
	tap("sin1")
	h.tips = true
	await frames()
	check("window tip: not while a card is open (%s; act %s, seat card %s)" % [h.tip_key, str(h.act), str(h.seat_card.visible)], h.tip_key == "" and h.seat_card.visible)
	tap("seat_close")
	await frames()
	check("window tip: shows once nothing is armed or open (%s)" % h.tip_key, h.tip_key == "window")
	h._tip_close()
	# the awaken tip's words: round 2, the awakening played (the tests' tables open abilities in round 1: table_base.gd)
	DirAccess.remove_absolute(TableScreen.settings_path)
	var was_over: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {"abilities_round": 2}
	await _at("iphone", ["gluttony", "lust", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	h.tips = true
	for k in TableScreen.TIPS:
		if k != "awaken":
			h.tips_seen[k] = true
	h.s.round_number = int(h.s.cfg.abilities_round)
	h._refresh()
	tap("ready")
	for i in 60:
		if h.btn.has("awaken_ok") and is_instance_valid(h.btn.awaken_ok):
			h.btn.awaken_ok.pressed.emit()
		if h.awaken_state == "done":
			break
		await process_frame
	# since session #17 (Ben's card "Show it after the roll (Rec.)") the tip waits for a lit ability button: Gluttony's
	# Feast lights after the roll (fix038f_test test_awaken_tip_lit tests the timing)
	tap("roll")
	for i in 240:
		if h.tip_key == "awaken":
			break
		await process_frame
	check("awaken tip: its words (%s; awaken %s, view %s, phase %s, round %s)" % [str(h.tip_strip.get_meta("words")) if h.tip_strip != null else h.tip_key, h.awaken_state, h.view, h.s.phase, h.s.round_number], h.tip_strip != null and str(h.tip_strip.get_meta("words")) == "Your abilities are awake. You can use one each turn.")
	h._tip_close()
	h.tips = false
	TableScreen.rules_over = was_over
	TableScreen.fake_device = ""


## 0.38.0d part 8 (the pick reviewers' finding; docs/screen-checklist.md section 2, "a hyphen in compound adjectives
## ('lowest-scoring')"): Feast's Sin pick line.
func test_pick_hyphen() -> void:
	var line: String = TableScreen.pick_short("feast", Config.merged({}))
	check("Feast's pick line: %s" % line, line == "Destroy your lowest 4,\u00a05,\u00a0or\u00a06. Gain 70.")


## 0.38.0d part 8, session 10 (chat, after step 3: "D5's rule is that number groups stay whole"): a group of numbers
## ("4, 5 and 6", "40, 50 and 60", "1, 2 or 3") is never split by a line break. Its spaces are U+00A0, as D5 did for
## Purgatory. The roll tip, built by _tip_check, on the four phones: the line breaks are the label's own (TextServer,
## AUTOWRAP_WORD_SMART's flags, at the label's width; checked against get_line_count).
const GROUP_RE := "\\d+,[ \u00a0]\\d+,?[ \u00a0](?:and|or)[ \u00a0]\\d+"


func _breaks_inside(l: Label) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var rid := ts.create_shaped_text()
	ts.shaped_text_add_string(rid, l.text, f.get_rids(), fs, f.get_opentype_features())
	var br: PackedInt32Array = ts.shaped_text_get_line_breaks(rid, l.size.x, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
	ts.free_rid(rid)
	var re := RegEx.create_from_string(GROUP_RE)
	var out := ["%d lines (label %d)" % [br.size() / 2, l.get_line_count()]]
	for k in range(2, br.size(), 2):
		for m in re.search_all(l.text):
			if br[k] > m.get_start() and br[k] < m.get_end():
				out.append("‘%s’ split at %d" % [m.get_string().replace("\u00a0", "~"), br[k]])
	return out


func test_number_groups_wrap() -> void:
	for dev in PHONES:
		if FileAccess.file_exists(TableScreen.settings_path):
			DirAccess.remove_absolute(TableScreen.settings_path)
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		tap("deal")
		h.tips = true
		tap("ready")
		await frames()
		var l: Label = h.tip_strip.find_children("*", "Label", true, false)[0] if h.tip_key == "roll" and h.tip_strip != null else null
		var got: Array = _breaks_inside(l) if l != null else ["no roll tip (%s)" % h.tip_key]
		check("number groups: %s, the roll tip ‘%s’: %s" % [dev, l.text.replace("\u00a0", "~") if l != null else "", ", ".join(got)],
			l != null and got.size() == 1 and int(got[0].get_slice(" ", 0)) == l.get_line_count())
		h.tips = false
	TableScreen.fake_device = ""


## ... and no shown string in the code lists a group with ordinary spaces (quoted text, not comments): the tips, How to
## play, the practice, the Sin cards, the rules' reasons, the hints and the roll's words.
func test_number_groups_text() -> void:
	var re := RegEx.create_from_string("\"[^\"]*(?:\\d|%d), (?:\\d|%d),? (?:and|or) (?:\\d|%d)[^\"]*\"")
	var bad_lines: Array = []
	var screen_files: Array = _chain_of(TableScreen).map(func(sc): return sc.resource_path)   # the screen's chain (session #46 split)
	for f in screen_files + ["res://ui/practice.gd", "res://ui/match_log.gd", "res://game/sins.gd", "res://game/rules.gd"]:
		var lines := FileAccess.get_file_as_string(f).split("\n")
		for i in lines.size():
			var code: String = lines[i].strip_edges()
			if code.begins_with("#"):
				continue
			var m := re.search(code)
			if m != null and not code.left(m.get_start()).contains("#"):   # a quote in a trailing comment is not shown
				bad_lines.append("%s:%d" % [f.get_file(), i + 1])
	check("number groups: no shown string splits a group with plain spaces (%s)" % ", ".join(bad_lines), bad_lines.is_empty())


## Session 11 (review_s10, b02: "Vengeful Strike costs 50 again because you lead." with P1 and P2 both on 830 and no crown): the
## hint that says why an attack costs again names it as the hint's other lines do (its short name, checklist section 2
## "Names") and says a tie for the most points as a tie (a tied player is a leader in the rules, step1-rules.md "The 0.26.0
## set", while no plate wears the crown on a tie, layout-v2 "Plate").
func test_cost_again_tie() -> void:
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	Rules.add_points(h.s, 0, 200)   # 830, tied with Player 2
	var tie: String = h.free_why("strike")
	check("cost again on a tie: \"%s\"" % tie, tie == "Strike costs 50 again because you are tied for the lead.")
	Rules.add_points(h.s, 0, 50)    # 880, alone in the lead
	var lead: String = h.free_why("strike")
	check("cost again in the lead: \"%s\"" % lead, lead == "Strike costs 50 again because you lead.")


## Session 11 (review_s10, c16: the borrowed die's face cut flat at its top by its orange ring); since 0.38.0e item 3 the face is whole and its ring outside it (below). Was: the face sits inside the
## ring with LOAN_TAG_GAP between its top and the ring's inner edge, as it has above the tag, on the four phones (the
## route of build038b_test's test_loan_tag_gap: seat 3 rolls with a die lent by seat 2).
func test_loan_face_ring() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(2, [6, 4, 2, 5], func():
			h.s.round_number = 5
			h.s.seats[1].dice = 2
			h.s.seats[1].last_roll = [4, 1]
			h.s.seats[2].dice = 4
			h.s.seats[2].held = 1
			h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false}))
		tap("ready")
		tap("roll")
		await frames()
		var tops := []
		for t in h.find_children("*", "PanelContainer", true, false):
			if not t.has_meta("loan_tag") or not t.is_visible_in_tree():
				continue
			var d: Control = t.get_parent()
			var f: Control = d.get_meta("pips")
			var fr: Rect2 = f.face_rect() if f.has_method("face_rect") else Rect2(Vector2((f.size.x - minf(f.size.x, f.size.y - f.cut)) / 2.0, (f.size.y - f.cut - minf(f.size.x, f.size.y - f.cut)) / 2.0), Vector2.ONE * minf(f.size.x, f.size.y - f.cut))
			# 0.38.0e item 3 (Ben's cards "'P2' tag, full-size face (Recommended)", "A: below the ring (Recommended)"): the
			# face is whole and the ring hugs it from outside, drawn in its stylebox's expand margin; the ring's inner edge
			# is the die's rect grown by that margin less the border, and never crosses the face (brief_038e item 3)
			var rg = d.get_meta("ringed") if d.has_meta("ringed") else null
			var sb: StyleBoxFlat = rg if rg is StyleBoxFlat else (rg.get_theme_stylebox("panel") if rg is Control else null)
			var ring_in: float = d.get_global_rect().position.y - ((sb.expand_margin_top - sb.border_width_top) if sb != null else 0.0)
			tops.append(snappedf((f.get_global_rect().position.y + fr.position.y - ring_in) / h.pt_k, 0.1) if sb != null else -99.0)
		check("loan face inside its ring %s: %s pt from the ring's inner edge to the face's top (at least 0: the ring never crosses it)" % [dev, str(tops)],
			not tops.is_empty() and tops.all(func(g): return g >= -0.01))
	TableScreen.fake_device = ""


## Session 11 (review_s10: b24's freeing die washed out, 2.4 : 1 pips, and c43's Spark die tinted across its face): a
## painted face is drawn behind its die's panel (show_behind_parent, so a ring is its outline over the face's edge), and a
## glowing ring put its glow on that panel's own StyleBoxFlat as a shadow, a filled shape drawn over the whole face. Now
## the panel keeps only the ring; its glow is a box of its own behind the face, so nothing but the ring is drawn on it.
func test_glow_ring_face() -> void:
	for dev in PHONES:
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 2])
		tap("ready")
		tap("roll")
		await frames()
		var faced: Array = h.tray.get_children().filter(func(d): return d is Panel and d.has_meta("pips"))
		check("glow ring %s: a painted die on the table (%d)" % [dev, faced.size()], not faced.is_empty())
		if faced.is_empty():
			continue
		var dd: Panel = faced[0]
		for pass_k in 4:
			var col: Color = [h.BONE, h.SPARK_EMBER][pass_k % 2]
			# session 11, second try: the page's own draw calls _ring with pt_on (the layout v2 branch: the die's own box takes
			# the ring); the first test called it with pt_on off, the other branch, and the shots did not change
			h.pt_on = pass_k < 2
			h._ring(dd, col, h.px(2), true)
			h.pt_on = false
			var own: StyleBoxFlat = dd.get_theme_stylebox("panel")
			var face: Control = dd.get_meta("pips")
			var glows: Array = dd.get_children().filter(func(c): return c is Panel and c.get_theme_stylebox("panel") is StyleBoxFlat and c.get_theme_stylebox("panel").shadow_size > 0)
			var under: Array = glows.filter(func(c): return c.show_behind_parent and c.get_index() < face.get_index())
			check("glow ring %s %s pt_on %s: no glow drawn over the face (%d glow boxes, %d under the face; the die's own box's shadow %d)" % [dev, col.to_html(false), str(pass_k < 2), glows.size(), under.size(), own.shadow_size],
				own.shadow_size == 0 and glows.size() == 1 and under.size() == 1)
			for c in glows:
				c.free()
			for c in dd.get_children():
				if c is Panel and c.has_meta("ring"):
					c.free()
	TableScreen.fake_device = ""


## Session 11 (review_s11, the pops ui-review on the iPhone 15 Pro Max and iPhone 17: b03's own plate shows 820, then
## 851, 838 ... 820): a plate that counts to a new score shows the score it counts from until its count starts, never
## the end value first (_show_points set the text to the new score and the count only began on the next frame).
func test_plate_count_start() -> void:
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4])
	tap("ready")
	await frames()
	h.animate = true
	var lbl: Label = h.panels[1].points
	var was: int = int(lbl.text)
	h.seen_points[1] = was
	h._show_points(1, was - 50)
	check("plate count start: \"%s\" right after a count to %d starts (from %d)" % [lbl.text, was - 50, was], lbl.text == str(was))
	h.animate = false


## Session 11 (review_s10 ui-review P3 and review_s11 critique 2: under Reduce Motion the seat's matching pop was absent one
## frame and whole the next): it fades in over POP_S as every pop does under Reduce Motion (layout-v2 line 140, "each pop
## fades in and out at its source").
func test_reduce_hit_fade() -> void:
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4])
	tap("ready")
	await frames()
	h.animate = true
	h.reduce_motion = true
	h._hit_start(3, -20, 0.0)
	var amt: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount"))
	await _game_step(h.HIT_FLOAT_AT + h.POP_S * 0.5)
	var a: float = amt[0].modulate.a if not amt.is_empty() else -1.0
	check("reduce: the matching pop half way through its fade in is at %.2f (0.2 to 0.8)" % a, a > 0.2 and a < 0.8)
	h.reduce_motion = false
	h.animate = false

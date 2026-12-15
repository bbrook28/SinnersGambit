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
		# part 2 (chat's review): the matching pop is on P4's plate (not over the window), on its own dark puff, and the
		# turn player's pop is on a puff whose core is POP_PUFF_ALPHA dark (its contrast: tools/pop_contrast.py)
		var hl: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.has_meta("hit_amount") and int(c.get_meta("hit_amount")) == 3)
		var hp: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("hit_puff") and int(c.get_meta("hit_puff")) == 3)
		# part 3 (Ben's card "Above plate, one at a time (Recommended)"): above the plate, over its middle
		var pg: Rect2 = h.panels[3].plate.get_global_rect()
		var hc: Vector2 = hl[0].get_global_rect().get_center() if not hl.is_empty() else Vector2(-999, -999)
		var above: bool = absf(hc.x - pg.get_center().x) < 2.5 and hc.y < pg.position.y
		var hpuffs: Array = hp[0].puffs if not hp.is_empty() else []
		var dpuffs: Array = h.pop_run.drawer.puffs if h.pop_run.has("drawer") else []
		check("pops %s c36 at 0.2 s: P4's −20 above its plate (%s, plate %s), on a puff (%d), the +20 on a puff (%d) %.2f dark" % [dev, str(hc.round()), str(pg), hpuffs.size(), dpuffs.size(), h.pop_run.drawer.puff_a if h.pop_run.has("drawer") else -1.0],
			above and hpuffs.size() == 1 and dpuffs.size() == 1 and is_equal_approx(h.pop_run.drawer.puff_a, h.POP_PUFF_ALPHA) and float(dpuffs[0].a) > 0.99)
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
## frame by frame (1/60 s) from the tap to the last landing: the bitten seat's matching pop and its whole puff (the
## feathered edge included) stay above its plate's top edge, so the plate's name and counting score are never under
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
			var worst := INF     # the least room between the puff's reach and the plate's top (layer pixels)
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
				var hp: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("hit_puff") and int(c.get_meta("hit_puff")) == t)
				var own_up: bool = not hl.is_empty() and hl[0].modulate.a > 0.0
				if own_up:
					seen += 1
					if y0 == INF:
						y0 = hl[0].position.y
					rose = rose or hl[0].position.y < y0 - 1.0
				if not hp.is_empty() and h.panels[t].plate != null and is_instance_valid(h.panels[t].plate):
					var inv: Transform2D = h.moment_layer.get_global_transform().affine_inverse()
					var pr: Rect2 = inv * h.panels[t].plate.get_global_rect()
					for pf in hp[0].puffs:
						var reach: float = TableScreen._PopDrawer.reach_y(float(pf.r), hp[0].pad, hp[0].puff_k)
						worst = minf(worst, pr.position.y - (float(pf.at.y) + reach))
				var up: Array = h.pop_run.get("pops", []).filter(func(p): return p.has("label") and is_instance_valid(p.label) and p.label.modulate.a > 0.0)
				if up.size() > 1:
					two += 1
				for p in up:
					if p == h.pop_run.pops[1] and own_up:
						both += 1
			check("plate pop %s: P%d's own pop shown (%d frames) and rising (%s); its puff's reach stays above the plate's top (least room %.1f px)" % [tag, t + 1, seen, str(rose), worst],
				seen > 10 and rose and worst >= -0.5)
			check("plate pop %s: one pop at a time on P%d (second with its own: %d frames; two of the turn's: %d)" % [tag, t + 1, both, two], both == 0 and two == 0)
			_game_release()
	TableScreen.fake_device = ""


## 0.38.0d part 4 (Ben's card "Same rule (Recommended)"): a pop on a seat's dice row never covers that seat's name and
## score. c36 at 2, 3 and 4 players on the four phones, frame by frame (1/60 s) from the tap to the last landing: every
## pop from a seat is drawn on a puff stopped at the bottom of that seat's name-and-score line (the plate), the puff's
## whole upward reach (_PopDrawer.up_reach, the feathered edge included, at the swell's largest) and the words' box end
## below that line, and the number sits on the seat's dice row while it holds there.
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
			var worst := INF      # least room between the plate's bottom and the puff's drawn top (layer pixels)
			var worst_w := INF    # least room between the plate's bottom and the words' box top
			var frames_up := 0    # frames with a seat's pop showing
			var unclipped := 0    # seat pops showing with no stop on their puff
			var off_row := 0      # seat pops that first showed off their dice row
			var held := {}
			var span: float = float(h.pop_run.get("span", 0.0))
			for f in int(ceil((span + 0.3) * 60.0)):
				await _game_step(1 / 60.0)
				if h.pop_run.is_empty():
					continue
				var inv: Transform2D = h.moment_layer.get_global_transform().affine_inverse()
				var pr: Rect2 = inv * h.panels[t].plate.get_global_rect()
				var rr: Rect2 = inv * h.panels[t].roll.get_global_rect()
				var d = h.pop_run.drawer
				var up: Array = h.pop_run.pops.filter(func(p): return str(p.src) == "seat" and is_instance_valid(p.label) and p.label.modulate.a > 0.0)
				var stopped: Array = d.puffs.filter(func(pf): return pf.has("top"))
				unclipped += maxi(0, up.size() - stopped.size())
				for pf in stopped:
					worst = minf(worst, float(pf.at.y) - TableScreen._PopDrawer.up_reach(pf, d.pad, d.puff_k) - pr.end.y)
				for p in up:
					frames_up += 1
					var lr: Rect2 = Rect2(p.label.position, p.label.size * p.label.scale.x)
					lr.position += p.label.size * (1.0 - p.label.scale.x) / 2.0
					worst_w = minf(worst_w, lr.position.y - pr.end.y)
					if not held.has(p.label):   # where it first shows: it holds there before it flies
						held[p.label] = true
						if not rr.grow(2.0).has_point(lr.get_center()):
							off_row += 1
			check("dice-row pop %s: %d frames up, every seat pop's puff stopped (%d not), its reach under P%d's name and score (least room %.1f px), the words too (%.1f px), on the row (%d off)" % [tag, frames_up, unclipped, t + 1, worst, worst_w, off_row],
				frames_up > 20 and unclipped == 0 and worst >= -0.5 and worst_w >= -0.5 and off_row == 0)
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
		# part 2: while it is on the token, the puff's core holds the token's words (POP_COVER of the token's box)
		var bp: Array = h.pop_run.drawer.puffs if h.pop_run.has("drawer") else []
		var cw: float = float(bp[0].get("cw", 0.0)) if not bp.is_empty() else 0.0
		var lsc: float = h.moment_layer.get_global_transform().affine_inverse().get_scale().x
		check("pops %s b03: the puff covers Buy a die's words (half width %.0f, token's words %.0f)" % [dev, cw, tok.size.x * lsc * h.POP_COVER.x * 0.5],
			not bp.is_empty() and cw >= tok.size.x * lsc * h.POP_COVER.x * 0.5 - 1.0)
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
	var want := ["POP_HOLD_S", "POP_FLIGHT_S", "POP_TEXT_PT", "POP_PUFF_K", "POP_PUFF_ALPHA", "POP_TRAIL_N", "POP_TRAIL_S", "POP_SCALE", "PUNCH_SCALE", "PUNCH_S"]
	check("pops: the exports %s" % str(want.filter(func(w): return not names.has(w))), want.all(func(w): return names.has(w)) and h.POP_HOLD_S == 0.3 and h.POP_FLIGHT_S == 0.3 and h.POP_TEXT_PT == 24.0)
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


const MatchLog = preload("res://ui/match_log.gd")

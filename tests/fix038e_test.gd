## 0.38.0e (Ben's 16 cards from the 0.38.0d review, 2026-12-17, MAIN_SCREEN_STAGES.md "0.38.0d final reviewed and Ben's
## cards"; brief build/main_screen/brief_038e.md). Each on the four supported phones at the phone's own pixels (3 a point),
## as fix038d_test does.
## godot --headless --path . --script res://tests/fix038e_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]
const Sins = preload("res://game/sins.gd")


func _initialize() -> void:
	await run("fix038e_test", [
		test_total_steps,
		test_count_steps,
		test_draw_scroll,
		test_reduce_light,
		test_result_lines,
		test_spark_title,
		test_hubris_line,
		test_win_buttons,
		test_tag_family,
		test_purg_name,
		test_tag_grow,
		test_fill_lines,
		test_loan_die,
		test_loan_row,
		test_flag_one,
		test_hint_predicts,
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
	if h.sins.size() != 4:   # 2 or 3 seats, set in code (as fix038d_test's _mock; session 5: this file's 2p and 3p cases ran at 4 seats before)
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


## A signed number as shown ("+90", "−50", "0") as an int.
func _num(t: String) -> int:
	return int(t.replace("−", "-").replace("+", ""))


## The pops' states (tools/pop_strips.gd): c36 Bite on an armed Pride (+20, then Superiority −20), c06 Feast (+70), b03
## Buy a die on Wrath's turn (−50). Each set up, rolled and tapped to its pops' first frame.
func _pops_state(dev: String, st: String, reduce: bool) -> void:
	match st:
		"c36":
			await _at(dev, ["gluttony", "lust", "wrath", "pride"])
			await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		"c06":
			await _at(dev, ["gluttony", "lust", "wrath", "pride"])
			await _mock(0, [6, 5, 4, 2, 1])
		"b03":
			await _at(dev, ["wrath", "lust", "gluttony", "pride"])
			await _mock(0, [4, 5, 1])
	await _rolled()
	h.reduce_motion = reduce
	match st:
		"c36":
			tap("bite")
			tap("target3")
		"c06":
			tap("feast")
			tap("confirm")
		"b03":
			tap("buy")
	await frames(1)


## Item 1 (Ben's card "Step as each pop lands (Recommended)"): while the pops play, TOTAL and the turn player's own plate
## change at the moment THIS TURN takes each amount, so TOTAL − THIS TURN is the banked score (the points before the roll)
## on every frame, and the plate shows TOTAL; Reduce Motion the same (each changes as THIS TURN takes the amount). b03,
## c36 and c06 on the four phones, every 1/60 s from the tap to the last landing.
func test_total_steps() -> void:
	for dev in PHONES:
		for st in ["b03", "c36", "c06"]:
			for reduce in [false, true]:
				await _pops_state(dev, st, reduce)
				var span: float = float(h.pop_run.get("span", 0.0))
				var base: int = h.roll_before
				var bad: Array = []
				var frames_n := 0
				var steps_seen := {}
				var t := 0.0
				while t < span + 0.1 and frames_n < 400:
					var this_turn: int = _num(h.score_label.text)
					var total: int = _num(h.text.text)
					var plate: int = _num(h.panels[h.s.turn].points.text)
					steps_seen[total] = true
					if total - this_turn != base or plate != total:
						bad.append("%.2f: THIS TURN %s TOTAL %s plate %s" % [t, h.score_label.text, h.text.text, h.panels[h.s.turn].points.text])
					await _game_step(1.0 / 60.0)
					t += 1.0 / 60.0
					frames_n += 1
				_game_release()
				var end_total: int = _num(h.text.text)
				check("total steps %s %s%s: %d frames, TOTAL − THIS TURN = %d and the plate = TOTAL on each (first misses %s); TOTAL went through %d values, ends %d (points %d)" % [dev, st, " reduce" if reduce else "", frames_n, base, str(bad.slice(0, 3)), steps_seen.size(), end_total, h.s.seats[h.s.turn].points],
					span > 0.0 and bad.is_empty() and steps_seen.size() > 1 and end_total == h.s.seats[h.s.turn].points)
				h.reduce_motion = false
	TableScreen.fake_device = ""


## Item 8 (Ben's card "A short light on THIS TURN (Recommended)"): under Reduce Motion, as THIS TURN takes each amount its
## number brightens briefly (its modulate only: no scale, no movement) and is back to plain before the next pop lands.
## c36 reduce on the four phones: the +20 lands at POP_HOLD_S, the −20 POP_HOLD_S after its own start.
func test_reduce_light() -> void:
	for dev in PHONES:
		await _pops_state(dev, "c36", true)
		var land: float = h.POP_HOLD_S
		var gap: float = float(h.pop_run.pops[1].at)   # the −20 waits for the seat's earlier pops (fix038d part 3)
		var samples := {}
		var t := 0.0
		for at in [land - 0.03, land + 0.05, land + h.REDUCE_LIGHT_S + 0.03, gap + land + 0.05]:
			await _game_step(at - t)
			t = at
			var m: Color = h.score_label.modulate
			samples[snappedf(at, 0.01)] = [snappedf(m.r, 0.01), snappedf(m.v, 0.01), h.score_label.scale]
		_game_release()
		var v: Array = samples.values()
		check("reduce light %s: THIS TURN's modulate before, just after the +20, after its light, just after the −20: %s" % [dev, str(samples)],
			v[0][0] <= 1.0 and v[1][1] > 1.1 and v[2][0] <= 1.0 and v[3][1] > 1.1 and v.all(func(x): return x[2] == Vector2.ONE))
		h.reduce_motion = false
	TableScreen.fake_device = ""


## Item 4 (Ben's card "Take them all (Recommended)"): the result lines say who acted, on whom, and the result in numbers,
## taken from the result (two amounts each, so a fixed string cannot pass). The hint's line (paid_line) on Wrath's,
## Lust's and Envy's turns at a 4-person table; Spark out of turn through _show_result's own branch.
func test_result_lines() -> void:
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	for n in [20, 30]:
		# c43: Wrath's own Spark on Player 2's 6 (change −n, nothing lost to the 1 to 3 rule)
		var r := {"ok": true, "key": "spark", "by": 0, "superiority": [], "target": 1, "was": 6, "face": 4, "change": -n, "lost": 0}
		var l1: String = h.paid_line(r, "spark", "spark")
		check("c43 own Spark %d: \"%s\"" % [n, l1], l1 == "You rerolled Player 2’s 6 and it came up 4. They lose %d." % n)
		# a Spark that lands 1 to 3 loses its spark_loss on top of the die's change
		r = {"ok": true, "key": "spark", "by": 0, "superiority": [], "target": 1, "was": 6, "face": 2, "change": -n, "lost": 10}
		var l1b: String = h.paid_line(r, "spark", "spark")
		check("c43 own Spark landing low %d: \"%s\"" % [n, l1b], l1b == "You rerolled Player 2’s 6 and it came up 2. They lose %d." % (n + 10))
		# c52: Lust's swap (its gain is the use's gross)
		r = {"ok": true, "key": "whisper", "by": 0, "superiority": [], "target": 3, "gave": 1, "got": 6, "saved": false, "paid": 0, "gross": n * 3}
		var l2: String = h.paid_line(r, "whisper", "whisper")
		check("c52 swap %d: \"%s\"" % [n, l2], l2 == "You swapped your 1 for Player 4’s 6 and gained %d." % (n * 3))
		# c74: Envy's Grasp copying Feast (the cost clause stays where it fits)
		r = {"ok": true, "key": "grasp", "by": 0, "superiority": [], "copied": "feast", "face": 4, "gain": 70 + n - 20, "gross": 70 + n - 20}
		var l3: String = h.paid_line(r, "feast", "grasp")
		check("c74 Grasp %d: \"%s\"" % [n, l3], l3 == "Grasp: you gave up your 4 and gained %d. It cost you %d." % [70 + n - 20, Sins.cost(h.s.cfg, "grasp")])
		# c36: Bite on an armed Pride (seat 3): the one who acted loses superiority_loss to Pride's Superiority
		r = {"ok": true, "key": "bite", "by": 0, "superiority": [3], "superiority_lost": 20, "target": 3, "stolen": n}
		var l4: String = h.paid_line(r, "bite", "bite")
		check("c36 Superiority %d: \"%s\"" % [n, l4], l4.begins_with("You stole %d from Player 4." % n) and l4.contains(" You lose %d to Player 4’s Superiority." % int(h.s.cfg.superiority_loss)) and not l4.contains("took"))
		# c82: Aura's own gain, past tense
		r = {"ok": true, "key": "aura", "by": 0, "superiority": [], "target": 1, "gross": n}
		var l5: String = h.result_line(r, "aura")
		check("c82 Aura %d: \"%s\"" % [n, l5], l5.ends_with(" You gained %d." % n) and not l5.contains("gain %d" % n))
	# c42/c44: Wrath (seat 2) Sparks the turn player's 6 out of turn: the person whose turn it is reads "your" and "You lose"
	await _at("iphone", ["lust", "gluttony", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	await _rolled()
	var pts: Array = h.s.seats.map(func(st): return st.points)
	var rolls: Array = h.s.seats.map(func(st): return st.last_roll.duplicate())
	var dice: Array = h.s.seats.map(func(st): return st.dice)
	h.s.seats[0].last_roll[0] = 6
	Rules.add_points(h.s, 0, -20)
	var ro := {"ok": true, "key": "spark", "by": 2, "superiority": [], "target": 0, "was": 6, "face": 4, "change": -20, "lost": 0}
	h._show_result("spark", pts, rolls, dice, ro)
	await frames()
	check("c42 Spark out of turn: \"%s\"" % h.flash_line, h.flash_line == "Player 3 rerolled your 6 and it came up 4. You lose 20.")
	h.animate = false


## Item 5 (Ben's card "Title it 'Player 3’s Spark' (Recommended)"): out of turn the Spark target card's title names the
## chooser (cost badge as now); on Wrath's own turn it stays SPARK OF RAGE.
func _card_title() -> String:
	for l in h.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.has_meta("target_title"):
			return l.text
	return "(none)"


func test_spark_title() -> void:
	await _at("iphone", ["lust", "gluttony", "wrath", "pride"])
	await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[1].last_roll = [6, 6, 2])
	h.animate = false
	tap("ready")
	tap("roll")
	await frames()
	tap("settle")   # Lust's turn stops at the swap: score the roll first, then Wrath's Spark is open out of turn
	await frames()
	tap("spark_out")
	await frames()
	var out_t: String = _card_title()
	check("Spark out of turn: card title \"%s\"" % out_t, out_t == "PLAYER 3’S SPARK")
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await frames()
	tap("spark")
	await frames()
	var own_t: String = _card_title()
	check("Spark on Wrath's own turn: card title \"%s\"" % own_t, own_t == "SPARK OF RAGE")


## Item 12 (Ben's card "'Miss: your roll scores 0.' (Recommended)"): Hubris's pick line.
func test_hubris_line() -> void:
	await _at("iphone", ["pride", "lust", "gluttony", "wrath"])
	await _mock(0, [6, 5, 4, 2, 1])
	var t: String = TableScreen.pick_short("hubris", h.s.cfg)
	check("Hubris pick line: \"%s\"" % t, t == "Beat the roll before yours for %d more points, or score 0." % int(h.s.cfg.hubris_win_add))


## Item 14 (Ben's card "'Change Sins' + no Restart there (Recommended)"): the win page's Sins button says Change Sins (it
## opens the Sin pick); the Menu opened from the win page has no Restart match (Rematch is on the page); mid-match the
## Menu keeps it. The trio fits: no label wider than its button.
func test_win_buttons() -> void:
	for dev in PHONES:
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 4, 2, 1])
		tap("menu")
		await frames()
		var mid: bool = can_tap("menu_restart")
		tap("menu_close")
		await frames()
		h.s.winner = 0
		h.s.phase = Rules.OVER
		h.view = "end"
		h._refresh()
		await frames()
		var b = h.btn.get("end_sins")
		var said: String = b.text if b != null else "(none)"
		var fits := true
		for k in ["log_win", "end_sins", "end_menu"]:
			var x = h.btn.get(k)
			if x == null:
				fits = false
				continue
			for l in x.find_children("*", "Label", true, false):
				if l.get_minimum_size().x > x.size.x + 0.5:
					fits = false
			if x.get_theme_font("font").get_string_size(x.text, HORIZONTAL_ALIGNMENT_LEFT, -1, x.get_theme_font_size("font_size")).x > x.size.x + 0.5:
				fits = false
		tap("end_menu")
		await frames()
		var at_win: bool = can_tap("menu_restart")
		check("win buttons %s: Sins says \"%s\", trio fits %s; Restart match in the Menu mid-match %s, from the win page %s" % [dev, said, str(fits), str(mid), str(at_win)],
			said == "Change Sins" and fits and mid and not at_win)
	TableScreen.fake_device = ""


## A visible strip whose words begin with w: [its box, its label], or [null, null].
func _strip_of(w: String) -> Array:
	for n in h.find_children("*", "PanelContainer", true, false):
		if n.is_visible_in_tree() and n.has_meta("strip") and str(n.get_meta("badge", "")).begins_with(w):
			return [n, n.get_meta("label")]
	return [null, null]


## "box rim #rrggbb, words #rrggbb, status_box" for the checks' words.
func _tag_desc(b: Array) -> String:
	if b[0] == null:
		return "(no strip)"
	var sb = b[0].get_theme_stylebox("panel")
	var rim: String = ("#" + sb.rim_tone.to_html(false)) if sb is Kit.Piece and sb.rim != null else "none"
	return "rim %s, words #%s, status_box %s, piece %s" % [rim, b[1].get_theme_color("font_color").to_html(false), str(b[0].has_meta("status_box")), sb.piece if sb is Kit.Piece else "-"]


## Items 2 and 13 (Ben's cards "Framed tag in red (Recommended)", "Framed tag like 'Your turn' (Recommended)"): "In
## Purgatory" on the framed status tag (inset_wood) in a red rim with red words (DANGER_WOOD, 4.5 : 1 or more), for
## a rival and, under the "Your turn" ribbon, for the turn player; "P2 chooses" on the same tag, its words and rim in the
## seat's color.
func test_tag_family() -> void:
	for dev in PHONES:
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[1].purgatory = true)
		tap("ready")
		await frames()
		var r: Array = _strip_of("In Purgatory")
		var sb = r[0].get_theme_stylebox("panel") if r[0] != null else null
		check("tag %s rival In Purgatory: %s" % [dev, _tag_desc(r)], r[0] != null and r[0].has_meta("status_box") and sb is Kit.Piece and sb.piece == "inset_wood"
			and sb.rim != null and sb.rim_tone == Kit.DANGER and r[1].get_theme_color("font_color") == DANGER_WOOD)
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[0].purgatory = true)
		tap("ready")
		await frames()
		r = _strip_of("In Purgatory")
		sb = r[0].get_theme_stylebox("panel") if r[0] != null else null
		check("tag %s turn seat In Purgatory under the ribbon: %s, ribbon %s" % [dev, _tag_desc(r), str(r[0].get_meta("ribbon", "")) if r[0] != null else "-"],
			r[0] != null and r[0].get_meta("ribbon", "") == "Your turn" and r[0].has_meta("status_box") and sb is Kit.Piece and sb.rim_tone == Kit.DANGER
			and r[1].get_theme_color("font_color") == DANGER_WOOD)
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(2, [6, 6, 5])
		tap("ready")
		tap("roll")
		tap("strike")
		tap("target1")
		await frames()
		r = _strip_of("P2 chooses")
		sb = r[0].get_theme_stylebox("panel") if r[0] != null else null
		check("tag %s P2 chooses: %s" % [dev, _tag_desc(r)], r[0] != null and r[0].has_meta("status_box") and sb is Kit.Piece and sb.piece == "inset_wood"
			and sb.rim != null and sb.rim_tone == SEAT_COLS[1] and r[1].get_theme_color("font_color") == SEAT_COLS[1])
	TableScreen.fake_device = ""


const SEAT_COLS := Kit.SEATS
## The test's own copy of the tints (the contrast is worked out in ui/kit.gd's comment), so the test runs on code without them.
const ON_RED := [Color("f299af"), Color("7fb5db"), Color("34c771"), Color("c5a3ff")]
const DANGER_WOOD := Color("ff817d")


## Item 11 (Ben's card "Keep the seat color (Recommended)"): on the red Purgatory plate the name keeps its seat color, or a
## lighter tint of its hue that is 4.5 : 1 on the red (Kit.SEATS_ON_RED); never the bone of before.
func test_purg_name() -> void:
	await _at("iphone", ["wrath", "lust", "gluttony", "pride"])
	await _mock(0, [6, 5, 4, 2, 1], func():
		for i in [1, 2, 3]:
			h.s.seats[i].purgatory = true)
	tap("ready")
	await frames()
	var reds := 0
	for i in [1, 2, 3]:
		var pl: Control = h.panels[i].plate
		if pl.get_meta("piece", "") != "inset_danger":
			continue   # the leader (seat 2, 830) keeps its silver-rimmed plate in Purgatory: no red plate there
		reds += 1
		var names: Array = pl.find_children("*", "Label", true, false).filter(func(l): return l.text.begins_with("P%d" % (i + 1)))
		var c: Color = names[0].get_theme_color("font_color") if not names.is_empty() else Color.BLACK
		var hue_ok: bool = absf(c.h - Kit.SEATS[i].h) < 0.03 or absf(absf(c.h - Kit.SEATS[i].h) - 1.0) < 0.03
		check("Purgatory plate %d: the name in #%s (seat #%s), the same hue, not bone" % [i + 1, c.to_html(false), Kit.SEATS[i].to_html(false)],
			not names.is_empty() and hue_ok and c == ON_RED[i] and c != Kit.BONE)
	check("Purgatory plates: %d red plates checked" % reds, reds == 2)


## Item 7 ("4 pt room + plain tag (Recommended)": "tags grow wider where needed"): a status tag whose words miss one line
## of Garamond 16 inside its rim and 4 pt widens into the gap beside its column and keeps one line, never past half that
## gap less TAG_APART / 2 (so two grown tags keep TAG_APART, 4 pt, between them). "You choose" (the one person chosen by
## a CPU's Strike) is 69.3 pt in 69.4 on the 15 Pro Max: it took two lines there. On the four phones.
## ("In Purgatory" needs 93.5 pt with its rim and room, more than a column and the whole gap: it wraps to two lines inside
## the tag, item 2's card, guarded on drawn pixels by screen_standards rule 165.)
const TAG_APART := 4.0   # the test's own copy of TableScreen.TAG_APART_PT, so it runs on code without it
func test_tag_grow() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(2, [6, 6, 5])
		tap("ready")
		tap("roll")
		tap("strike")
		tap("target1")
		for i in [0, 2, 3]:   # the one person is the target: the strip says "You choose" (lone_human)
			h.s.seats[i].cpu = true
		h._refresh()
		await frames()
		var r: Array = _strip_of("You choose")
		var ok := false
		var said := "none"
		if r[0] != null:
			var col: Rect2 = h.lay.cols[1].column
			var gap: float = h.lay.cols[1].column.position.x - h.lay.cols[0].column.end.x
			var reach: float = (gap - TAG_APART) / 2.0
			var g: Rect2 = r[0].get_global_rect()
			var x0: float = (g.position.x - h.panels[1].tile.get_global_rect().position.x) / h.pt_k   # in the column's own points
			var cl: float = col.position.x - h.lay.cols[1].column.position.x
			var x1: float = x0 + g.size.x / h.pt_k
			said = "%s, %d line(s), from %.1f to %.1f pt in a %.1f pt column (reach %.1f)" % [r[1].text.replace("\n", " / "), r[1].get_line_count(), x0, x1, col.size.x, reach]
			ok = r[1].get_line_count() == 1 and x0 >= cl - reach - 0.05 and x1 <= cl + col.size.x + reach + 0.05
		check("tag grow %s: %s" % [dev, said], ok)
	TableScreen.fake_device = ""


## Item 16 ("Fill lines normally (Recommended)"): lines fill to the width; a lone last word is fixed by moving one word
## down, never a phrase. TableScreen.wrap_lines on Garamond 16 at the reference scale (3 px a point): (a) a last line of
## two short words stays as greedy filled it; (b) a lone last word takes one word from the line above, no more; (c) the
## hint's joined form keeps only its last two words together (one U+00A0), so the phone can still fill its first line.
func test_fill_lines() -> void:
	await _at("iphone", ["wrath", "lust"])
	var f: Font = h.garamond
	var w := func(t: String) -> float: return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x
	var first := "The first player who uses an ability on you this round"
	# (a) the first line exactly as wide as first; "loses twenty." comes down whole and stays a short last line
	var wpt: float = (w.call(first) + 1.0) / 3.0
	var a: String = TableScreen.wrap_lines(first + " loses twenty.", f, 16.0, wpt)
	check("fill (a) a short last line stays: ‘%s’" % a.c_escape(), a == first + "\nloses twenty.")
	# (b) one word left alone: "round" comes down with "this" only
	var b: String = TableScreen.wrap_lines(first + " points.", f, 16.0, wpt)
	check("fill (b) a lone word takes one word: ‘%s’" % b.c_escape(), b == first.trim_suffix(" round") + "\nround points.")
	# (c) joined: one U+00A0, between the last two words; the rest plain spaces
	var c: String = TableScreen.wrap_lines(first + " loses twenty.", f, 16.0, wpt, true)
	check("fill (c) joined, the last two words kept together: ‘%s’" % c.c_escape(), c == first + " loses\u00A0twenty.")


## The hint's line count, as predicted (hint_lines, which paid_line trusts to keep the line within two) and as drawn,
## for every ability's line as a person's and a CPU's, a Grasp copy of each copyable ability too, on a plain target,
## one with Superiority armed and as a free attack, on the four phones. Until session 4 of part 3 the prediction was a
## greedy fill that left out the space after a line's last word, which the text server counts when it breaks a line:
## the CPU Grasp + Superiority line took 3 lines on the iPhone, the Max and the 15 Pro Max while predicted 2.
func test_hint_predicts() -> void:
	var rs := {
		"spark": {"target": 3, "was": 6, "face": 4},
		"strike": {"target": 3, "choice": "pay", "paid": 50},
		"strike_die": {"target": 3, "choice": "die"},
		"deal": {"target": 3, "choice": "pay", "paid": 50},
		"whisper": {"target": 3, "gave": 1, "got": 6, "paid": 50},
		"charm": {"target": 3},
		"glance": {"target": 3, "face": 5},
		"hubris": {"beat": 170},
		"feast": {"face": 4, "gain": 70},
		"bite": {"target": 3, "stolen": 50},
		"aura": {"target": 3, "gross": 10},
		"drip": {"gain": 40},
	}
	for dev in PHONES:
		for cpu in [false, true]:
			TableScreen.fake_device = dev
			var d: Dictionary = TableScreen.DEVICES[dev]
			await screen([4, 4, 4], 1, false, ["pride", "sloth", "wrath", "envy"], int(d.h * 3.0), int(d.w * 3.0))
			tap("ready")
			tap("roll")
			await frames()
			h.s.seats[0].cpu = cpu
			var bad := []
			var n := 0
			for name in rs:
				var k: String = name.split("_")[0]
				for key in ([k, "grasp"] if Sins.GRASP_OK.has(k) else [k]):
					for state in ["plain", "superiority", "free"]:
						var r: Dictionary = rs[name].duplicate()
						r["by"] = 0
						if key == "grasp":
							r["copied"] = k
						r["superiority"] = [3] if state == "superiority" and r.has("target") else []
						r["free"] = state == "free"
						var line: String = h.paid_line(r, k, key)
						h.flash_line = line
						h._refresh()
						await frames()
						n += 1
						var want: int = h.hint_lines(line)
						var drawn: int = h.title.get_line_count()
						if want != drawn:
							bad.append("%s %s %s: predicted %d, drawn %d, ‘%s’" % [name, key, state, want, drawn, line])
			check("hint lines predicted = drawn, %s, %s, %d lines: %s" % [dev, "CPU" if cpu else "person", n, "; ".join(bad)], bad.is_empty())
	TableScreen.fake_device = ""


## Item 3 ("'P2' tag, full-size face (Recommended)", and chat's answer to Q1, Ben's card "A: below the ring
## (Recommended)", build/main_screen/build038e/loan_die/q19_loan_die_compare.png, middle): the borrowed die in the turn
## player's tray is full size, its face the size of the other dice's within 1 pt, whole inside its orange ring; its tag
## says only the lender ("P1") and hangs under the ring, centered, clear of the ring, inside the felt's inner edge by at
## least 2 pt and over no other die. At 2, 3 and 4 players, 4 and 6 dice, on the four phones.
func test_loan_die() -> void:
	for dev in PHONES:
		for n in [2, 3, 4]:
			for k in [4, 6]:
				await _at(dev, ["gluttony", "lust", "wrath", "pride"].slice(0, n))
				await _mock(1, [6, 4, 2, 5, 6, 3].slice(0, k), func():
					h.s.round_number = 5
					h.s.seats[1].dice = k
					h.s.seats[1].held = 1
					h.s.loans.append({"owner": 0, "taker": 1, "left": 2, "fresh": false}))
				tap("ready")
				tap("roll")
				await frames()
				var tag: Control = null
				var lent: Control = null
				var plain: Array = []
				for t in h.find_children("*", "PanelContainer", true, false):
					if t.has_meta("loan_tag") and t.is_visible_in_tree() and t.get_parent().has_meta("pips"):
						tag = t
						lent = t.get_parent()
				if lent != null:
					for c in lent.get_parent().get_children():
						if c != lent and c.has_meta("pips") and c.is_visible_in_tree():
							plain.append(c)
				var said := "no borrowed die"
				var ok := false
				if tag != null and not plain.is_empty():
					var f: Control = lent.get_meta("pips")
					var fr: Rect2 = f.face_rect()
					var pf: Rect2 = plain[0].get_meta("pips").face_rect()
					var dr: Rect2 = lent.get_global_rect()
					# the ring's inner edge: the stylebox's rect grown by its expand margin, less its border
					var inner_by: float = 0.0
					var rg = lent.get_meta("ringed") if lent.has_meta("ringed") else null
					var sb: StyleBoxFlat = rg if rg is StyleBoxFlat else (rg.get_theme_stylebox("panel") if rg is Control else null)
					if sb != null:
						inner_by = sb.expand_margin_left - sb.border_width_left
					var face_g := Rect2(f.get_global_rect().position + fr.position, fr.size)
					var in_ring: bool = sb != null and dr.grow(inner_by + 0.5).encloses(face_g)
					var tr: Rect2 = tag.get_global_rect()
					var words: String = str(tag.get_meta("loan_tag"))
					var frame: Control = null
					for c in h.find_children("*", "Panel", true, false):
						if c.has_meta("felt_frame") and c.is_visible_in_tree():
							frame = c
					var rim: float = (h.RIM_PT if h.lay.roomy else h.RIM_TIGHT_PT) * h.pt_k
					var felt: Rect2 = frame.get_global_rect().grow(-rim) if frame != null else Rect2()
					var clear_felt: bool = felt.grow(-2.0 * h.pt_k).encloses(tr)
					var over := false
					for c in plain:
						over = over or c.get_global_rect().intersects(tr)
					var below: float = (tr.position.y - dr.end.y - (sb.expand_margin_bottom if sb != null else 0.0)) / h.pt_k   # from the ring's foot
					var centered: float = absf(tr.get_center().x - dr.get_center().x) / h.pt_k
					said = "‘%s’, face %.1f pt (a plain die's %.1f), in its ring %s, tag %.1f pt under the die, %.1f off center, in the felt by 2 pt %s, over a die %s" % [words, fr.size.x / h.pt_k, pf.size.x / h.pt_k, str(in_ring), below, centered, str(clear_felt), str(over)]
					ok = words == "P1" and absf(fr.size.x - pf.size.x) / h.pt_k <= 1.0 and in_ring and below >= 1.0 and centered <= 0.5 and clear_felt and not over
				check("loan die %s %dp, %d dice: %s" % [dev, n, k, said], ok)
				if n == 4 and k == 4:
					# the turns left on the seat card (item 3: "The turns left go to the hint and the seat card"): P2's own
					# turn ends, its loan has one turn left, and P3 opens P2's card
					tap("settle")
					tap("pass")
					tap("ready")
					await frames()
					tap("sin1")
					await frames()
					var want := "Borrowing Player 1’s die. It goes back after their next turn."
					check("loan die %s: P2's seat card says ‘%s’ (%s)" % [dev, want, h.seat_words.substr(0, 160)], h.seat_words.contains(want))
	TableScreen.fake_device = ""


## Item 9 (Ben's cards "Last roll + dashed slot (Recommended)" and, at 4 players, "Whole last roll, no slot
## (Recommended)"): a rival waiting for a lent die (not yet rolled with) shows its last roll in its row.
## - 4 players: the last roll alone by the usual rule (every face where they fit, no dashed slot, no "N dice" tag; a roll
##   longer than the row keeps the usual tag, counting its own faces), and the lender's strip says "Lent to P2".
## - 2 and 3 players: every face then the dashed slot where all of them fit the tray in drawn pixels (the row's laid-out
##   width), else the 4-player form, and then the faces plus a slot really are wider than the tray.
## P2 (seat 1) borrows; at 3 and 4 players P3 (seat 2) lends, at 2 players P1 does (it is P1's turn). 1, 3 and 4 faces,
## on the four phones.
func test_loan_row() -> void:
	var fell_back: Array = []
	for dev in PHONES:
		for n in [2, 3, 4]:
			for k in [1, 3, 4]:
				var lender: int = 0 if n == 2 else 2
				await _at(dev, ["gluttony", "lust", "sloth", "pride"].slice(0, n))   # no Wrath: its Spark would hold P3's strip
				await _mock(0, [6, 4, 2, 5, 6], func():
					h.s.seats[1].last_roll = [6, 6, 5, 2].slice(0, k)
					h.s.seats[1].dice = k
					h.s.loans.append({"owner": lender, "taker": 1, "left": 2, "fresh": false}))
				tap("ready")
				await frames()
				var row: Control = h.panels[1].get("roll")
				var tray: Control = row.get_parent()
				row.notification(Container.NOTIFICATION_SORT_CHILDREN)
				var faces := 0
				var slots := 0
				var more := -1
				for c in row.get_children():
					if c.has_meta("waiting"):
						slots += 1
					elif c.has_meta("more"):
						more = int(c.get_meta("more"))
					elif c.has_meta("fi"):
						faces += 1
				var tray_px: float = tray.get_global_rect().size.x
				var row_px: float = row.get_combined_minimum_size().x
				var d_px: int = h.rival_px(h.RIVAL_D)
				var g_px: int = h.rival_px(h.RIVAL_GAP)
				var with_slot_px: float = (k + 1) * d_px + k * g_px
				var fits_alone: bool = k * d_px + (k - 1) * g_px <= tray_px + 0.01
				var said := "%d faces, %d slots, tag %d, row %.1f px in %.1f px (faces + slot %.1f)" % [faces, slots, more, row_px, tray_px, with_slot_px]
				var ok := false
				if n == 4 or slots == 0:
					# the 4-player form: the usual rule over the last roll alone
					ok = slots == 0 and (faces == k and more == -1 if fits_alone else more == k and faces < k)
					if n < 4:
						# a fall back is right only where the faces and the slot do not fit
						ok = ok and with_slot_px > tray_px + 0.01
						fell_back.append("%s %dp %d faces" % [dev, n, k])
				else:
					ok = slots == 1 and faces == k and more == -1 and row_px <= tray_px + 0.01
				if n == 4:
					var words := ""
					for l in h.panels[lender].strip.find_children("*", "Label", true, false):
						words += l.text
					said += ", P3's strip ‘%s’" % words
					ok = ok and words.contains("Lent to P2")
				check("loan row %s %dp, %d faces: %s" % [dev, n, k, said], ok)
	print("loan row: the 4-player form at 2 and 3 players (faces and slot too wide): %s" % (", ".join(fell_back) if not fell_back.is_empty() else "none"))
	TableScreen.fake_device = ""


## Item 10 (Ben's card "Flagged '1' in Cinzel (Recommended)"): every Cinzel face the game draws numbers with (the table
## screen's cinzel and cinzel_bold, which the plates, the win table, the pass page, the score bar and the pops use, and
## assets/fonts/cinzel_bold.tres) draws a "1" whose flag reaches at least FLAG_MORE font units (of 1000) further left
## than Cinzel's own "1" at the same weight, read from the glyph's outline as the text server draws it (its variation
## applied). Since #125 the game's letters are the rounded ones, every one drawn anew; in cinzel_bold.tres (Cinzel with
## the flagged "1", which the rounded letters are drawn over) "I", "0" and "4" have the same outline as Cinzel's own.
const FLAG_MORE := 25.0
func test_flag_one() -> void:
	await screen(null, 1, true)
	var ts := TextServerManager.get_primary_interface()
	var own: FontFile = load("res://assets/fonts/Cinzel.ttf")
	var faces := {"cinzel": h.cinzel, "cinzel_bold": h.cinzel_bold, "cinzel_bold.tres": load("res://assets/fonts/cinzel_bold.tres")}
	for name in faces:
		var fv: FontVariation = faces[name]
		var ref := FontVariation.new()
		ref.base_font = own
		ref.variation_opentype = fv.variation_opentype
		var out := {}
		for ch in ["1", "I", "0", "4"]:
			var pts := []
			for f in [fv, ref]:
				var rid: RID = f.get_rids()[0]
				var gi: int = ts.font_get_glyph_index(rid, 1000, ch.unicode_at(0), 0)
				pts.append(ts.font_get_glyph_contours(rid, 1000, gi).get("points", PackedVector3Array()))
			out[ch] = pts
		var game_x: float = INF
		var own_x: float = INF
		for p in out["1"][0]:
			game_x = minf(game_x, p.x)
		for p in out["1"][1]:
			own_x = minf(own_x, p.x)
		var same := true
		if name == "cinzel_bold.tres":
			for ch in ["I", "0", "4"]:
				same = same and out[ch][0] == out[ch][1]
		check("flagged 1, %s (%s): its tip at x %.0f, Cinzel's own at %.0f (at least %.0f further left), I 0 4 unchanged %s" % [name, str(fv.variation_opentype), game_x, own_x, FLAG_MORE, str(same)],
			own_x - game_x >= FLAG_MORE and same)


## Item 1's extension (chat's Q2 answer: "yes, _count_score and _count_change"): when THIS TURN counts instead of popping,
## TOTAL and the turn player's plate count with it, so TOTAL − THIS TURN is the banked score on every frame and the plate
## shows TOTAL. The roll's even count (REVEAL_POPS off, Wrath rolls 6 5 4 2 1) from the roll's tap, and a change that
## counts (Buy a die after the roll with no pop planned: pop_seen past the turn's steps), every 1/60 s until the count
## has landed, motion on and Reduce Motion, on the four phones. Each counts through more than one TOTAL.
func test_count_steps() -> void:
	for dev in PHONES:
		for kind in ["roll", "change"]:
			for reduce in [false, true]:
				await _at(dev, ["wrath", "lust", "gluttony", "pride"])
				await _mock(0, [6, 5, 4, 2, 1])
				h.REVEAL_POPS = false
				h.animate = true
				h.reduce_motion = reduce
				tap("ready")
				var span: float = 0.0
				if kind == "roll":
					tap("roll")
					await frames(1)
					span = h.rev_count_at + 0.1
				else:
					tap("roll")
					await frames(1)
					h.skip_reveal()
					await _game_wait(1.0)
					await frames()
					h.pop_seen = 9999
					tap("buy")
					await frames(1)
					span = h.SCORE_COUNT + 0.1
				var base: int = h.roll_before
				var bad: Array = []
				var seen := {}
				var t := 0.0
				var n := 0
				while t < span and n < 400:
					if h.score_label != null and is_instance_valid(h.score_label) and h.score_label.has_meta("counting_to"):
						var this_turn: int = _num(h.score_label.text)
						var total: int = _num(h.text.text)
						var plate: int = _num(h.panels[h.s.turn].points.text)
						seen[total] = true
						if total - this_turn != base or plate != total:
							bad.append("%.2f: THIS TURN %s TOTAL %s plate %s" % [t, h.score_label.text, h.text.text, h.panels[h.s.turn].points.text])
					await _game_step(1.0 / 60.0)
					t += 1.0 / 60.0
					n += 1
				_game_release()
				await frames()
				var end_ok: bool = _num(h.text.text) == h.s.seats[h.s.turn].points and _num(h.panels[h.s.turn].points.text) == h.s.seats[h.s.turn].points
				check("count steps %s %s%s: TOTAL − THIS TURN = %d and the plate = TOTAL while it counts (first misses %s); TOTAL took %d values; ends on the points %s" % [dev, kind, " reduce" if reduce else "", base, str(bad.slice(0, 3)), seen.size(), str(end_ok)],
					bad.is_empty() and seen.size() > 1 and end_ok)
				h.REVEAL_POPS = true
				h.reduce_motion = false
	TableScreen.fake_device = ""


## Item 15 (Ben's card "Keep windows clear of it (Recommended)"): on the Draw page the Master's violin scroll and pegs show
## whole: no tied window over them, at 2, 3 and 4 tied on the four phones. The scroll's box is measured here on the bust
## picture's own pixels (opaque, right of x 800: the pegs and the scroll past the hand), placed by the Master's drawn rect.
func test_draw_scroll() -> void:
	var img: Image = load("res://assets/art/master/purgatory/bust.png").get_image()
	if img.is_compressed():
		img.decompress()
	var bx := Rect2i()
	for y in img.get_height():
		for x in range(800, img.get_width()):
			if img.get_pixel(x, y).a > 0.5:
				bx = Rect2i(x, y, 1, 1) if bx.size == Vector2i.ZERO else bx.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	var bs := Vector2(img.get_size())
	for dev in PHONES:
		for tied in [[0, 2], [0, 1, 2], [0, 1, 2, 3]]:
			await _at(dev, ["wrath", "pride", "gluttony", "envy"])
			await _mock(0, [6, 5, 4])
			for i in tied:
				h.s.seats[i].points = 1040
			h.s.winner = -1
			h.s.draw = tied
			h.s.phase = Rules.OVER
			h.view = "turn"
			h._refresh()
			await frames()
			var m: Control = h.win_master
			var said := "no Master"
			var ok := false
			if m != null:
				var mr: Rect2 = m.get_global_rect()
				var k: Vector2 = mr.size / bs
				var scroll := Rect2(mr.position + Vector2(bx.position) * k, Vector2(bx.size) * k)
				var over: Array = []
				for w in h.page.find_children("*", "Control", true, false):
					if w.has_meta("draw_window") and w.get_global_rect().intersects(scroll):
						over.append(int(w.get_meta("draw_window")))
				said = "scroll box %s px, windows over it %s" % [str(scroll), str(over)]
				ok = over.is_empty()
			check("draw scroll %s, %d tied: %s" % [dev, tied.size(), said], ok)
	TableScreen.fake_device = ""

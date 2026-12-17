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
		test_reduce_light,
		test_result_lines,
		test_spark_title,
		test_hubris_line,
		test_win_buttons,
		test_tag_family,
		test_purg_name,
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
		check("c43 own Spark %d: \"%s\"" % [n, l1], l1 == "You rerolled Player 2’s 6: it came up 4. They lose %d." % n)
		# a Spark that lands 1 to 3 loses its spark_loss on top of the die's change
		r = {"ok": true, "key": "spark", "by": 0, "superiority": [], "target": 1, "was": 6, "face": 2, "change": -n, "lost": 10}
		var l1b: String = h.paid_line(r, "spark", "spark")
		check("c43 own Spark landing low %d: \"%s\"" % [n, l1b], l1b == "You rerolled Player 2’s 6: it came up 2. They lose %d." % (n + 10))
		# c52: Lust's swap (its gain is the use's gross)
		r = {"ok": true, "key": "whisper", "by": 0, "superiority": [], "target": 3, "gave": 1, "got": 6, "saved": false, "paid": 0, "gross": n * 3}
		var l2: String = h.paid_line(r, "whisper", "whisper")
		check("c52 swap %d: \"%s\"" % [n, l2], l2 == "You swapped your 1 for Player 4’s 6: +%d." % (n * 3))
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
	check("c42 Spark out of turn: \"%s\"" % h.flash_line, h.flash_line == "Player 3 rerolled your 6: it came up 4. You lose 20.")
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
	check("Hubris pick line: \"%s\"" % t, t == "Beat the roll before yours: +%d. Miss: your roll scores 0." % int(h.s.cfg.hubris_win_add))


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

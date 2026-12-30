## Table screen tests (part of what was tests/table_test.gd until Stage 11b; the helpers are in tests/table_base.gd):
## Stages 7e to 8b: the audit fixes, the painted dice, Reduce Motion, the dice motion, the score ledger, the Master in
## Purgatory.
## godot --headless --path . --script res://tests/table_stage7_8_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("table_stage7_8_test", [
		test_stage7e,
		test_stage7e_c,
		test_stage7f,
		test_stage8a,
		test_stage8c_dice,
		test_stage8d_dice,
		test_reduce_e1,
		test_stage8_motion,
		test_stage8e,
		test_stage8f,
		test_stage8g,
		test_stage8h,
		test_stage8i,
		test_stage8b,
	])


## Stage 7e (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md): what each item changed, checked on screen.
func test_stage7e() -> void:
	# A4: on the Sin pick the RULES word and both arrows are bone; a taken Sin's TAKEN is on the pewter pill, dimmed
	await screen([], 1, true, [])
	tap("pick")
	var rl: Label = h.pick_texts["Rules (Cinzel Bold 15)"]
	var chev_ok := true
	for ab in h.pick_arrows:
		for c in ab.get_children():
			if c is TableScreen._Chev:
				chev_ok = chev_ok and c.col == h.BONE
	check("7e A4: the Sin pick’s RULES and arrows are bone (%s)" % str(rl.get_theme_color("font_color")), rl.get_theme_color("font_color") == h.BONE and chev_ok and h.pick_arrows.size() == 2)
	check("7e A4: Take is the gold frame while the Sin is free", h.take_btn.get_meta("frame").get_meta("piece") == "frame_gold")
	pick("lust")
	h._on_pick("lust")
	var fr: Control = h.take_btn.get_meta("frame")
	check("7e C3: TAKEN is on the pewter pill, dimmed, not on a dimmed gold frame (%s)" % fr.get_meta("piece"), fr.get_meta("piece") == "pill_pewter" and fr.modulate.r < 0.6
		and h.take_btn.get_meta("label").text == "TAKEN" and not can_tap("take"))
	# A4 and B2: a lent die waits in a muted dashed slot (orange only while it flies in); no die of an old roll is ringed
	await screen([6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  6, 6, 6, 6], 1, false, ["wrath", "gluttony", "sloth", "pride"])
	give(0, 200)   # under 700 after both rolls
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_die")
	await frames()
	var slot: Control = null
	for c in h.tray.get_children():
		if c.has_meta("arriving"):
			slot = c
	var marks: Array = slot.get_meta("arrive_marks", []) if slot != null else []
	check("7e A4: FROM P2 waits warm muted, dash and words", slot != null and marks.size() == 2 and marks[0].color == h.MUTED and marks[1].get_theme_color("font_color") == h.MUTED)
	h._move({"from": "seat1", "to": "arrive1", "face": 0})
	check("7e A4: and is orange while its die forms there (Stage 8f: it burns away at the lender and forms in the slot)", slot.get_meta("arrive_lit", false) and marks[0].color == h.BORROWED and marks[1].get_theme_color("font_color") == h.BORROWED)
	await create_timer(h.move_lands_at() + 0.1).timeout
	check("7e A4: and warm muted again once it has formed", not slot.get_meta("arrive_lit", true) and marks[0].color == h.MUTED)
	tap("pass")
	tap("ready")
	await frames()
	# Stage 11g: at 4 players Wrath's 3 dice and the waiting slot are more than the row's 3, so the row shows 2 places and
	# "+2" (Ben's card after 11f, "2 dice + '+N' (Rec.)"); since Stage 11h one of the 2 is the waiting slot (Ben's card
	# after 11g, "Show them first (Rec.)"), and "+2" counts the plain dice; the seat's card shows them all.
	# 0.38.0e item 9 (Ben's card "Whole last roll, no slot (Recommended)" at 4 players): the row is Wrath's last roll
	# alone (its 3 dice fit: no slot, no tag); the waiting die shows on the seat's card and as the lender's "Lent to P1"
	var more: Array = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("more")).map(func(c): return c.get_meta("label").text)
	var row_faces: int = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("fi")).size()
	var on_card: Array = await _seat_card_dice(0)
	check("7e B2: on the next player’s turn Wrath’s old roll has no ringed die and the lent die waits in a slot on the seat’s card; the row is the last roll alone, 3 dice, no slot or tag (0.38.0e item 9) (waiting, ringed: %s; tag %s; %d faces)" % [str(on_card), str(more), row_faces],
		on_card == [1, 0] and more.is_empty() and row_faces == 3 and h.panels[0].roll.get_children().filter(func(c): return c.has_meta("waiting")).is_empty())
	for i in 3:
		if i > 0:
			tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	await frames()
	var from_slot: Array = h.tray.get_children().filter(func(c): return c.has_meta("arriving"))
	check("7e B2: on Wrath’s next turn, before the roll, the lent die waits as FROM P2 and the hint says it joins this roll (%s)" % h.title.text, from_slot.size() == 1 and h.title.text.begins_with("Player 2’s die joins this roll."))
	tap("roll")
	await frames()
	var tags: Array = h.tray.get_children().filter(func(d): return d.has_meta("loan"))
	check("7e B2: once rolled with, the die is ringed and tagged (%s)" % h.title.text, tags.size() == 1 and h.title.text.begins_with("The ringed die is Player 2’s."))
	tap("pass")
	tap("ready")
	await frames()
	check("7e B2: and on the next player’s turn Wrath’s roll shows it ringed, on the seat’s card and in its row (Stage 11h: the ringed die takes a place before +N)", (await _seat_card_dice(0))[1] == 1 and _ringed_dice(h.panels[0].roll) == 1)

	# Stage 11a (Ben's card "The turn's total change (Rec.)"; it replaces 7e's B1, the roll's own value): the big number
	# is the turn's total change after every change; the ledger spells each change out, then the total (Stage 8g)
	await screen([4, 5, 1,  1, 1, 5])
	tap("ready")
	tap("roll")
	check("7e B1: after the roll, +90 beside the total 90 (Stage 12g: the score bar); Roll +90, TOTAL 90 (%s / %s / %s)" % [_score_text(), h.text.text, ledger_text()], _score_text() == "+90" and h.text.text == "90" and ledger_text() == "Roll +90 TOTAL 90")
	tap("buy")
	check("11a: after a buy, +40 from 0; Roll +90, Buy a die −50, TOTAL 40 (%s / %s)" % [_score_text(), ledger_text()], _score_text() == "+40" and ledger_text() == "Roll +90 Buy a die −50 TOTAL 40")
	await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	check("11a: after Feast, +220 over 620; Roll +150, Feast +70, TOTAL 620 (%s / %s / %s)" % [_score_text(), h.text.text, ledger_text()], _score_text() == "+220" and h.text.text == "620" and ledger_text() == "Roll +150 Feast +70 TOTAL 620" and h.text.visible)
	check("11d1c: no die is bought on a Feast turn: Buy a die is off and the ledger keeps its rows (%s)" % words("buy"), not can_tap("buy") and ledger_text() == "Roll +150 Feast +70 TOTAL 620" and h.s.seats[0].points == 620)


## Stage 7e, group C: the choice card on the small level, the rim fixes (audit 3.3 to 3.6, 3.9) and the chosen count.
func test_stage7e_c() -> void:
	# C1: Strike's and Cut a Deal's choice card fits the table, the score stays in view, and a long name
	# does not move the buttons
	for sin in ["wrath", "greed"]:
		var key: String = "strike" if sin == "wrath" else "deal"
		var places := {}
		for names in [[], ["Maximilian", "Alexandrina", "Bartholomew", "Wilhelmina"]]:
			fit_names = names
			await table_at("iphone", 0, [6, 6, 5], [sin, "lust", "gluttony", "pride"])
			tap("roll")
			tap(key)
			tap("target1")
			await frames()
			var scr: Rect2 = h.get_global_rect()
			var table: Rect2 = h.table_node.get_global_rect()
			var a: Rect2 = h.btn.choose_points.get_global_rect()
			var b: Rect2 = h.btn.choose_die.get_global_rect()
			var card: Control = h.btn.choose_points.get_parent().get_parent()
			var cr: Rect2 = card.get_global_rect()
			var score_r := Rect2()
			for c in h.table_node.find_children("*", "Label", true, false):
				if c.has_meta("score"):
					score_r = c.get_global_rect()
			var lp := layout_problems()
			check("7e C1: SE, %s with %s: the choice card inside the table and the screen, buttons apart, score and line in view and clear of it (%s; %s / %s; %s)" % [key, "long names" if names.size() > 0 else "Player n", words("choose_points"), words("choose_die"), str(cr), "; ".join(lp.slice(0, 2))],
				table.grow(1.0).encloses(cr) and scr.encloses(cr) and not a.intersects(b) and _score_text() != "" and h.text.visible and not cr.intersects(score_r) and not cr.intersects(h.text.get_global_rect()) and lp.is_empty())
			places[names.size()] = [a, b]
			# opaque (Stage 7e, audit 10.3: the check that the card was opaque was lost; the card has no fill of its own
			# since audit 3.7, so its buttons are what must not show the table through them)
			var opaque := card.modulate.a == 1.0
			for bn in [h.btn.choose_points, h.btn.choose_die]:
				var st = bn.get_theme_stylebox("normal")
				opaque = opaque and bn.modulate.a == 1.0 and bn.self_modulate.a == 1.0 and st is Kit.Piece and st.tone.a == 1.0 and st.piece == "inset_wood"
			check("7e C1: SE, %s: the choice buttons are opaque wood, at full strength" % key, opaque)
		check("7e C1: SE, %s: a long name moves neither button (%s vs %s)" % [key, str(places[0]), str(places[4])], places[0][0].is_equal_approx(places[4][0]) and places[0][1].is_equal_approx(places[4][1]))
	fit_names = []
	TableScreen.fake_device = ""

	# 3.3: Feast's tag is one line under its die (above it until 0.38.0b, when the Feast confirm row on the felt hid it),
	# clear of it; a loan tag's words are clear of its rim top and bottom
	await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("feast")   # the tag shows while Feast is armed
	await frames()
	var tag: Control = null
	var fed: Control = null
	for c in h.view_root.find_children("*", "PanelContainer", true, false):
		if c.has_meta("feast_words"):
			tag = c
			fed = c.get_parent()
	var tl: Label = tag.get_child(0) if tag != null else null
	check("7e 3.3: Feast’s tag reads GONE +70 on one line, under its die and clear of it, its words %.1f points inside the rim at top and bottom (tag %s, words %s, die %s)" % [h.TAG_PAD_Y, str(tag.get_global_rect() if tag != null else null), str(tl.get_global_rect() if tl != null else null), str(fed.get_global_rect() if fed != null else null)],
		tag != null and tl.text == "GONE +70" and not tl.text.contains("\n") and tag.get_global_rect().position.y >= fed.get_global_rect().end.y + 1.0
		and tl.get_global_rect().position.y - tag.get_global_rect().position.y >= round(h.TAG_PAD_Y * h.pt_k) - 0.5 and tag.get_global_rect().end.y - tl.get_global_rect().end.y >= round(h.TAG_PAD_Y * h.pt_k) - 0.5)

	# 3.5: "In Purgatory" on one line in a rival's strip; 3.6: a framed two-line badge is broken evenly, at 13
	await screen([1, 1, 2,  6, 6, 6,  6, 6, 6,  6, 6, 6,  6, 6, 6], 1, false, ["wrath", "pride", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	tap("pass")
	tap("ready")
	await frames()
	var purg: Label = null
	for c in h.view_root.find_children("*", "PanelContainer", true, false):
		if c.has_meta("strip") and str(c.get_meta("badge", "")).begins_with("In Purgatory"):
			purg = c.get_meta("label")
	# 0.38.0e item 2 (Ben's card "Framed tag in red (Recommended)": "if it doesn't fit one line, it wraps to two inside
	# the tag"): with item 7's 4 pt room it is two lines of 16, inside the tag (rule 165 measures the room on drawn pixels)
	var pbox: Control = purg.get_parent() if purg != null else null
	check("7e 3.5 / 0.38.0e item 2: ‘In Purgatory’ in Wrath’s strip on one line or two inside its tag (%s)" % (purg.text.replace("\n", " / ") if purg != null else "none"),
		purg != null and purg.get_line_count() <= 2 and pbox.get_global_rect().grow(0.5).encloses(purg.get_global_rect()))
	var bal: Label = h._fit_label("Pay 50 or a die", 60.0, h.BONE, true)
	var parts: PackedStringArray = bal.text.split("\n")
	check("7e 3.6: a framed badge too long for one line of 16 is two even lines of 13 (%s)" % bal.text.replace("\n", " / "), parts.size() == 2 and bal.get_theme_font_size("font_size") == h.fpx(13) and parts[1].strip_edges() != "die" and bal.autowrap_mode == TextServer.AUTOWRAP_OFF)
	bal.free()

	# 3.9: the hint hides while the Menu or a confirm card is over it, and comes back after
	await screen()
	tap("ready")
	tap("roll")
	tap("menu")
	await frames()
	var hidden_menu: bool = not h.title.visible
	tap("menu_restart")
	await frames()
	var hidden_confirm: bool = not h.title.visible
	tap("confirm_no")
	tap("menu_close")
	await frames()
	check("7e 3.9: the hint is hidden under the Menu (%s) and its confirm card (%s), and back once both close (%s)" % [hidden_menu, hidden_confirm, h.title.visible], hidden_menu and hidden_confirm and h.title.visible)

	# C3: the chosen player count is the lit pewter pill in bone; the others are plain outlines
	await screen([], 1, true)
	await frames()
	# Stage 13d2: setup counts people (people1..4), not seats
	var chosen: Button = h.btn.get("people%d" % h.setup_people())
	var other: Button = h.btn.get("people%d" % (2 if h.setup_people() != 2 else 3))
	var sb = chosen.get_theme_stylebox("normal") if chosen != null else null
	check("7e C3: the chosen player count is the lit pewter pill with a bone rim; the others are not lit (%s)" % str(sb),
		sb != null and chosen.get_meta("lit", false) and sb.rim_tone != null and Color(sb.rim_tone).is_equal_approx(h.BONE) and not other.get_meta("lit", false))


## Stage 7f (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md, "Stage 7f").
func test_stage7f() -> void:
	# 1, "Pass + secret pick": the pass page's words and picture sit centered in the free height (the spacer above them as
	# tall as the one above the buttons); setup stays top-aligned (one spacer, under its block). The secret pick went with
	# Entangling Allure in Stage 11d1.
	check("7f 1: centering is set per page: pass on, setup off", TableScreen.CENTERED == {"pass": true, "setup": false})
	for dev in ["iphone"]:
		TableScreen.fake_device = dev
		await screen([], 1, false, ["lust", "pride", "gluttony", "envy"], tall_of(dev))
		await frames()
		var col := _column_of(h.view_root, "ready")
		var sp: Array = _spacers(col) if col != null else []
		check("7f 1: %s, pass page: two spacers of one height (%s)" % [dev, str(sp.map(func(c): return c.size.y))], col != null and col.has_meta("centered") and sp.size() == 2 and absf(sp[0].size.y - sp[1].size.y) <= 1.0 and sp[0].size.y > 1.0)
		var art: Control = null
		for c in h.view_root.find_children("*", "Control", true, false):
			if c.has_meta("subject") and c.is_visible_in_tree():
				art = c
		var g = h.page_glow
		var mid: Vector2 = h.global_position + (g.get_meta("spot") as Rect2).get_center() * h.pt_k if g != null and is_instance_valid(g) else Vector2(-1, -1)
		check("7f 1: %s, pass page: the candlelight’s pool follows the window to its centered place (%s in %s)" % [dev, str(mid), str(art.get_global_rect() if art != null else null)],
			art != null and art.get_global_rect().has_point(mid) and absf(mid.y - art.get_global_rect().get_center().y) <= 1.0)
		await screen([], 1, true, ["lust", "pride", "gluttony", "envy"], tall_of(dev))
		await frames()
		col = _column_of(h.howto, "deal")
		sp = _spacers(col) if col != null else []
		check("7f 1: %s, setup: top-aligned, one spacer under its block (%d)" % [dev, sp.size()], col != null and not col.has_meta("centered") and sp.size() == 1)
	TableScreen.fake_device = ""

	# 2, "Keep steps whole": the line under the score is gone with Stage 8g (the ledger has a row for each step, so
	# nothing is broken or shortened): test_stage8g

	# 3, "Clearer second lines": Ben's words exactly, with Player n and with the longest names, on all four sizes; the
	# card inside the band, the score and its line in view
	for dev in ["iphone", "iphone17", "iphone_max"]:
		for sin in ["wrath", "greed"]:
			var key: String = "strike" if sin == "wrath" else "deal"
			for names in [[], ["Maximilian", "Alexandrina", "Bartholomew", "Wilhelmina"]]:
				fit_names = names
				await table_at(dev, 0, [6, 6, 5], [sin, "lust", "gluttony", "pride"])
				tap("roll")
				tap(key)
				tap("target1")
				await frames()
				var tag: String = h.seat_tag(0)
				var want_p: String = "Lose 50" if key == "strike" else "Pay 50"
				var want_d: String = ("Lend a die · for %s’s next 2 turns" if key == "strike" else "Lend a die · for %s’s next turn") % tag
				var card: Control = h.btn.choose_points.get_parent().get_parent()
				var cr: Rect2 = card.get_global_rect()
				var band_pt: Rect2 = h._band_rect()   # Stage 12f: the band card's own frame (its label line over its tiles)
				var band := Rect2(band_pt.position * h.pt_k, band_pt.size * h.pt_k)
				var score_r := Rect2()
				for c in h.table_node.find_children("*", "Label", true, false):
					if c.has_meta("score"):
						score_r = c.get_global_rect()
				check("7f 3: %s, %s, %s: %s / %s; the card %.0f wide in a %.0f band; the score bar in view above the card and clear of it (Stage 12g)" % [dev, key, "long names" if names.size() > 0 else "Player n", words("choose_points"), words("choose_die"), cr.size.x / h.pt_k, band_pt.size.x],
					words("choose_points") == want_p and words("choose_die") == want_d and cr.size.x <= band.size.x + 1.0
					and h.table_node.get_global_rect().grow(1.0).encloses(cr) and _score_text() != "" and not cr.intersects(score_r)
					and h.total_box.is_visible_in_tree() and h.score_bar.is_visible_in_tree() and not cr.intersects(h.score_bar.get_global_rect()))
	fit_names = []
	TableScreen.fake_device = ""


func test_stage8a() -> void:
	# 1: the gaps, from the frames, on every size and player count. Since Stage 12g the score bar (12 from the felt's inner
	# edge, left and right; 4 on a tight table, its pad), then the
	# (2026-12-29: over the bar, between it and the dice, and under them the room is the same; a card's band is there only with the card)
	# dice row, since #116 as wide as the bar (12) and 30 from the felt's bottom (DICE_FOOT_PT; until then 32 all round). The drawn pixels are measured by
	# tests/stage11d2b_room_test.gd; this checks the frames on the four sizes
	for dev in ["iphone", "iphone17", "iphone_max"]:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [4, 5, 1], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			var f: Dictionary = h.lay
			var tw: float = f.table.size.x
			var th: float = f.table.size.y
			var bar: Rect2 = f.t_bar
			if not f.roomy:
				var pad: float = h.RIM_TIGHT_PT + h.INSET_TIGHT_PT
				check("8 gap: %s at %d players: a tight table, the bar at its pad (%.1f, %.1f), the band %.1f over the dice (44 and 8 at least)" % [dev, n, bar.position.x, bar.position.y, f.t_dice.position.y - bar.end.y],
					is_equal_approx(bar.position.x, pad) and is_equal_approx(bar.position.y, pad) and is_equal_approx(bar.end.x, tw - pad) and f.t_dice.position.y - bar.end.y >= h.CARD_H + 2.0 * h.BAND_DICE_GAP - 0.01)
				continue
			var rim: float = h.RIM_PT
			var g := [bar.position.x - rim, bar.position.y - rim, tw - rim - bar.end.x, f.t_dice.position.y - bar.end.y, f.t_dice.position.x - rim, tw - rim - f.t_dice.end.x, th - rim - f.t_dice.end.y]
			check("12g frames: %s at %d players: the score bar %.1f and %.1f from the felt’s left and right (12), the dice row %.1f and %.1f from the sides (12), and %.1f over the bar, %.1f under it and %.1f under the dice: the same, 8 at least" % [dev, n, g[0], g[2], g[4], g[5], g[1], g[3], g[6]],
				absf(g[0] - 12.0) < 0.01 and absf(g[2] - 12.0) < 0.01 and g[4] >= 11.99 and g[5] >= 11.99 and absf(g[1] - g[3]) < 0.05 and absf(g[3] - g[6]) < 0.05 and g[1] >= 8.0)
	# five dice in one row inside the figures: 49 on the iPhone at 4 players (Stage 11d2b; 55 in 11d2), the SE's tight table 56
	# (55 until Stage 11g, when its table took the 27 the one row of rival dice frees; 58 until Stage 12g's score bar),
	# 48 since 0.38.0c row 18 (the hint 8 taller: the SE's 4-player windows are already at their column's width, so its
	# table gives the 8; the SE is reported only)
	# Since #116 the die is sized for the turn's count: three are 65 on the iPhone (tests/dice_size_test.gd)
	for pair in [["iphone", 65.0]]:
		await table_at(pair[0], 0, [4, 5, 1])
		check("8 gap: %s at 4 players: dice %.0f (want %.0f)" % [pair[0], h.lay.die, pair[1]], absf(h.lay.die - float(pair[1])) < 0.5)

	# 4: the roll's own bonus, a note under the Roll row since Stage 8g (it was a bracket on the line, Stage 8): the Roll
	# row is the big number, bonus included, and the rows add up to TOTAL
	var cases := [
		["hubris won", ["wrath", "lust", "gluttony", "pride"], 3, [6, 6, 6], "hubris", "Hubris won, so the roll scores 80 more."],
		["hubris lost", ["wrath", "lust", "gluttony", "pride"], 3, [4, 1, 1], "hubris", "Hubris lost: you needed to beat 100 and rolled 40.", func(): h.s.seats[2].last_score = 100],   # Hubris must beat the player before (the helper leaves 0): 40 against 100 loses
		["slow drip", ["sloth", "wrath", "gluttony", "envy"], 0, [4, 1, 1], "", "Slow Drip added 40."],
	]
	for c in cases:
		await table_at("iphone", c[2], c[3], c[1], c[6] if c.size() > 6 else Callable())
		if c[4] != "":
			tap(c[4])
		tap("roll")
		await frames()
		var big: String = _score_text()
		var lg: String = ledger_text()
		var roll_amt: String = lg.trim_prefix("Roll ").get_slice(" ", 0)
		var note: String = h.ledger(h.s.turn).note   # the ledger card's note under its Roll row (it wraps there; Stage 11d2)
		check("8g notes: %s: %s, the big number %s is the Roll row, bonus included; the note “%s”" % [c[0], lg, big, note], note == c[5] and roll_amt == big.replace("-", "−") and lg.begins_with("Roll "))
	TableScreen.fake_device = ""


## Stage 8, the small fixes (Ben's cards, 2026-12-06): the score's line 8 pt under the score, ink to ink, as the name is
## over it ("8 pt gap (Rec.)"); a step wider than the whole line takes its short name ("Short name when tight (Rec.)");
## where the line breaks the " · " stays dropped ("Drop it (Rec.)"); a roll's own bonus in brackets with the roll ("In
## brackets (Rec.)").
func test_stage8c_dice() -> void:
	# the six painted faces (tools/player_dice_cut.py): square, 256 px, with mipmaps for the 24 pt rival rows
	var tex_ok := true
	for k in 6:
		var tex: Texture2D = h.PLAYER_DICE[k]
		tex_ok = tex_ok and tex.get_width() == 256 and tex.get_height() == 256 and tex.get_image().has_mipmaps()
	check("8c dice: six painted faces, 256 px square, with mipmaps", tex_ok and h.PLAYER_DICE.size() == 6)
	# before the roll: the unrolled dice are empty outlines with no face
	await screen([4, 5, 1,  1, 1, 5])
	tap("ready")
	await frames()
	var unrolled: Array = h.tray.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) == 0)
	var hollow := not unrolled.is_empty()
	for d in unrolled:
		var sb: StyleBoxFlat = d.get_theme_stylebox("panel")
		hollow = hollow and not d.has_meta("pips") and sb.border_width_left > 0 and sb.bg_color.a < 0.01
	check("8c dice: before the roll, %d unrolled dice are empty outlines with no face" % unrolled.size(), hollow)
	# after a roll of 4, 5, 1: each die is its face, the 1 dimmed (_Face.DIM_LIGHT, since 8d), no fill or outline under it, drawn behind the box
	tap("roll")
	await frames()
	var looks := []
	var faces_ok := true
	for d in h.n_dice(0):
		var art = d.get_meta("pips") if d.has_meta("pips") else null
		var sb: StyleBoxFlat = d.get_theme_stylebox("panel")
		var f := int(d.get_meta("face"))
		var ok: bool = art is TableScreen._Face and art.face == f and art.dim == (f <= int(h.s.cfg.low_max)) and art.show_behind_parent and sb.bg_color.a < 0.01 and sb.border_width_left == 0
		faces_ok = faces_ok and ok
		looks.append("%d%s" % [f, " dim" if art != null and art.dim else ""])
	check("8c dice: after the roll each die is its painted face, a low one dimmed (%s)" % ", ".join(looks), faces_ok and looks.size() == 3)
	# the box rule: a painted die is one die, and ringed it is still one
	var c0: Dictionary = h.shape_counts(h.table_node)
	_ring_first(Color.RED)
	var c1: Dictionary = h.shape_counts(h.table_node)
	check("8c dice: the table counts 3 dice, and 3 with one ringed (%d, %d)" % [c0.die, c1.die], c0.die == 3 and c1.die == 3)
	# a borrowed die's tag: since 0.38.0e item 3 (Ben's card "'P2' tag, full-size face (Recommended)") the face keeps its
	# full size (no cut) and the tag hangs under the die (fix038e_test test_loan_die measures it on the four phones)
	var d0: Control = h.n_dice(0)[0]
	h._loan_tag(d0, {"owner": 1, "left": 2, "fresh": false})
	var lt: Control = d0.get_children().filter(func(c): return c.has_meta("loan_tag"))[0]
	check("8c dice / 0.38.0e item 3: a loan tag leaves the face whole (cut %.1f, head %.1f) and hangs under the die (anchor top %.1f, offset %.1f)" % [d0.get_meta("pips").cut, d0.get_meta("pips").head, lt.anchor_top, lt.offset_top],
		d0.get_meta("pips").cut == 0.0 and d0.get_meta("pips").head == 0.0 and lt.anchor_top == 1.0 and lt.offset_top > 0.0)
	# Purgatory: the low dice ringed red over their dimmed faces
	await screen([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4])
	tap("ready")
	tap("roll")
	await frames()
	var red := 0
	for d in h.tray.get_children():
		if d.has_meta("ringed") and d.has_meta("pips") and d.get_meta("pips") is TableScreen._Face and d.get_meta("pips").dim and d.get_theme_stylebox("panel").border_width_left > 0:
			red += 1
	check("8c dice: in Purgatory the three low dice are ringed over their dimmed faces (%d)" % red, red == 3)


## Stage 8d (Ben's cards after part C, build/main_screen/MAIN_SCREEN_STAGES.md): a die that scores nothing is its face
## opaque at about 60% light and grayed ("Dim less, gray it (Rec.)"); the ivory cooled a touch in the cut ("Yes, cool
## ivory a touch (Rec.)"); the faces stay square ("Keep squared (Rec.)").
func test_stage8d_dice() -> void:
	# the cut's ivory (face 1: a patch clear of its one pip): still warm, so ivory and not gray, but less yellow than
	# 8c's (8c's R - B was 77, the cooled 58; tools/player_dice_cut.py, COOL_A and COOL_B)
	var img: Image = h.PLAYER_DICE[0].get_image()
	img.clear_mipmaps()
	var sum := Color(0, 0, 0)
	for y in range(64, 84):
		for x in range(64, 84):
			var c := img.get_pixel(x, y)
			sum = Color(sum.r + c.r, sum.g + c.g, sum.b + c.b)
	var rb: float = (sum.r - sum.b) / 400.0 * 255.0
	check("8d dice: the ivory is cooled but still warm (face 1’s R - B %.1f, between 45 and 72)" % rb, rb > 45.0 and rb < 72.0)
	await screen([4, 5, 1,  1, 1, 5])
	tap("ready")
	tap("roll")
	await frames()
	var ok := true
	var looks := []
	for d in h.n_dice(0):
		var art: TableScreen._Face = d.get_meta("pips")
		var m = art.material
		if art.dim:
			ok = ok and m is ShaderMaterial and is_equal_approx(float(m.get_shader_parameter("light")), 0.6) and is_equal_approx(float(m.get_shader_parameter("gray")), 0.5) and art.modulate.a == 1.0 and art.self_modulate.a == 1.0
			looks.append("%d dim %.2f light %.2f gray" % [art.face, m.get_shader_parameter("light"), m.get_shader_parameter("gray")] if m is ShaderMaterial else "%d dim, no shader" % art.face)
		else:
			ok = ok and m == null
			looks.append("%d full" % art.face)
	check("8d dice: a low die is its face opaque, at 0.6 light and 0.5 of the way to gray; a scoring die is plain (%s)" % ", ".join(looks), ok and looks.size() == 3)
	# the faces stay square in the die's square
	var art0: TableScreen._Face = h.n_dice(0)[0].get_meta("pips")
	check("8d dice: the faces stay square, drawn in the die’s square (%s)" % str(art0.size), h.PLAYER_DICE[0].get_width() == h.PLAYER_DICE[0].get_height() and is_equal_approx(art0.size.x, art0.size.y))


## Stage 7e E1 (Ben: "Keep fades, drop moves"): with Reduce Motion on and motion otherwise on (a phone, not still or
## headless), a card fades in where it stands, dice appear where they go with no flight and no pop, the Sin pick changes
## Sin with no slide, and the shine, the candlelight and Wrath's window are held. The same steps with motion on show the
## moves, so each check can fail.
func test_reduce_e1() -> void:
	for reduce in [false, true]:
		var tag: String = "Reduce Motion" if reduce else "motion on"
		await screen([4, 5, 1,  1, 1, 5])
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		await frames()
		var shine = h.btn.roll.get_meta("shine", null)
		check("E1, %s: the bottom button’s shine is %s, the candlelight %s" % [tag, "held" if reduce else "running", "held" if reduce else "running"],
			shine != null and h.board_glow != null and shine.held == reduce and h.board_glow.held == reduce)
		tap("roll")
		await frames(2)
		# the table's dice fade in where they lie in both modes: the row is a container, which sets its dice's scale back
		# to 1 before _pop_dice's pop starts, so the pop has never shown on the layout v2 table (Stage 7e finding)
		var scaled := false
		var fading := false
		for d in h.tray.get_children():
			if d.has_meta("face") and int(d.get_meta("face")) > 0:
				scaled = scaled or d.scale != Vector2.ONE
				fading = fading or d.modulate.a < 1.0
		check("E1, %s: the rolled dice fade in where they lie, none scaled" % tag, fading and not scaled)
		await create_timer(1.2).timeout
		tap("buy")
		await frames(2)
		var burns: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "burn")
		var lit: int = burns.filter(func(c): return c.light != null).size()
		# Stage 8i: in the pot's dish a die has no flare or embers in either mode (POT_FLARE_LIGHT 0); its smoke stays
		check("E1, %s: a bought die %s (%d burning, %d with embers)" % [tag, "fades out at the pot, no embers or smoke" if reduce else "burns away at the pot in smoke, no embers", burns.size(), lit],
			burns.size() == 1 and lit == 0 and burns[0].plain == reduce)
		tap("menu")
		await frames(1)
		var off: float = h.game_menu.offset_top
		var alpha: float = h.game_menu.modulate.a
		check("E1, %s: the Menu card %s (offset %.0f, alpha %.2f)" % [tag, "fades in where it stands" if reduce else "fades in and rises", off, alpha],
			alpha < 1.0 and (off == 0.0 if reduce else off > 0.0))
		await create_timer(h.ANIM_CARD + 0.2).timeout
		check("E1, %s: and is whole once it has come in (alpha %.2f, offset %.0f)" % [tag, h.game_menu.modulate.a, h.game_menu.offset_top], h.game_menu.modulate.a == 1.0 and h.game_menu.offset_top == 0.0)
		tap("menu_close")
		# the Sin pick: the next Sin with no slide, and Wrath's window held
		await screen([], 1, true, [])
		h.animate = true
		h.reduce_motion = reduce
		tap("pick")
		await frames()
		var was: String = h.pick_sel
		tap("pick_next")
		check("E1, %s: Next on the Sin pick %s (%s to %s)" % [tag, "shows the next Sin at once" if reduce else "slides first", was, h.pick_sel], (h.pick_sel != was) == reduce)
		if reduce:
			h._on_pick("wrath")
			await frames(30)
			var art = h.pick_pages[h.Config.SINS.find("wrath")].get_child(0)
			check("E1, Reduce Motion: Wrath’s window is held on its first picture, nothing loaded (%s)" % h.SinLive.focused, art.live and art.live_hold and h.SinLive.of("wrath").frames.is_empty() and h.SinLive.of("wrath").still()[0].resource_path.ends_with("idle_00.png") and h.SinLive.focused == "")
	h.animate = false
	h.reduce_motion = false


## Stage 8, the motion with the new dice (MAIN_SCREEN_STAGES.md, "Then the motion"), as Stage 8f changed it: a rolled die
## is cast where it lies in an ember flare and settles, one after another, with its shadow under it (the die's box never
## scales: the row is a container and set it back, which hid the old pop); the big +N counts up after the last die has
## formed with rate-limited ticks; a die that moves to or from the pot burns away where it was and forms where it went,
## and the dish reacts; Purgatory's hit shakes the table only; haptics (and, behind SOUND_ON, sounds) on the roll, each
## die, the score and the hit. Reduce Motion keeps the fades, the count, the sounds and haptics and drops every move and
## every particle (Ben's E1; Stage 8f); still and headless show none of it. Each check runs with motion on too, so each
## can fail.
func test_stage8_motion() -> void:
	var fed: Array = []
	var on_fed := func(sound: String, ms: int, _db: float): fed.append([sound, ms])
	var faces_of := func() -> Array:
		return h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips") is TableScreen._Face).map(func(c): return c.get_meta("pips"))
	var embers := func(mode: String) -> Array:
		return h.embers_now().filter(func(c): return c.get_meta("ember", "") == mode)
	# still and headless (the tests' own state): the dice are at rest at once, nothing is asked for, the score is whole
	await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.fed.connect(on_fed)
	tap("ready")
	tap("roll")
	await _game_wait(2 / 60.0)
	var rest_all: bool = faces_of.call().all(func(a): return a.at_rest())
	check("8 motion, still: the faces are at rest at once, no sound or haptic asked, no embers, the score whole (%s, %s)" % [str(fed), _score_text()],
		rest_all and fed.is_empty() and _score_text() == "+100" and h.reveal_at == 0.0 and h.ticks == 0 and h.fx_layer.get_child_count() == 0)
	for reduce in [false, true]:
		var tag: String = "Reduce Motion" if reduce else "motion on"
		await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.fed.connect(on_fed)
		h.animate = true
		h.reduce_motion = reduce
		h.REVEAL_POPS = false   # Stage 12b: this checks the even count (still the fallback); test_stage12b_reveal the pops
		tap("ready")
		fed.clear()
		var ticks0: int = h.ticks
		tap("roll")
		await _game_wait(2 / 60.0)
		var faces: Array = faces_of.call()
		var moving: int = faces.filter(func(a): return not a.at_rest()).size()
		var risen: int = faces.filter(func(a): return a.rise != 0.0).size()
		var boxes_one: bool = h.tray.get_children().all(func(c): return c.scale == Vector2.ONE)
		var shadows: bool = faces.size() == 3 and faces.all(func(a): return a.shadow == h.SHADOW_ALPHA)
		var flares: int = embers.call("form").size()
		# #86 (Ben's card "Thrown onto the table (Recommended)"): with motion on the dice are in the air, drawn by _Throw
		var thrown: int = 0
		for t in h.table_node.get_children().filter(func(c): return c.has_meta("throw")):
			thrown += t.dice.size()
		check("8 motion, %s: the roll %s; none raised (%d), every die’s box unscaled, every face with its shadow (%d of %d thrown, %d flares)" % [tag, "fades in place, no face moves, no flare" if reduce else "is thrown: every die in the air, no flare", risen, thrown, faces.size(), flares],
			(moving == 0 and thrown == 0 if reduce else thrown == 3) and flares == 0 and risen == 0 and boxes_one and shadows)
		var want: float = 2.0 * h.ANIM_DIE_STEP + h.ANIM_DIE
		check("8 motion, %s: the score, tokens and button wait for the last die to form and settle (%.2f s, want %.2f)" % [tag, h.reveal_at, want],
			is_equal_approx(h.reveal_at, want) and h.score_label.modulate.a == 0.0 and h.btn.pass.disabled)
		await _game_wait(want * 0.6)
		var flares_mid: int = embers.call("form").size()
		await _game_wait(want * 0.4 + h.SCORE_COUNT * 0.5)
		var mid: String = _score_text()
		var mid_n: int = int(mid.replace("+", "")) if mid.begins_with("+") else -1
		await _game_wait(h.SCORE_COUNT * 0.5 + 0.4)
		var lands: int = fed.filter(func(x): return x[0] == "die_land").size()
		var rolls: int = fed.filter(func(x): return x[0] == "dice_roll").size()
		var tk: int = h.ticks - ticks0
		var most: int = int(ceil(h.SCORE_COUNT / h.TICK_GAP)) + 1
		check("8 motion, %s: the faces settle exactly at rest, %s; the roll’s sound once, a sound and haptic for each die (%d, %d)" % [tag, "no flare at all (%d)" % flares_mid, rolls, lands],
			faces_of.call().all(func(a): return a.at_rest()) and rolls == 1 and lands == 3 and fed.has(["die_land", h.LAND_BUZZ_MS]) and flares_mid == 0)
		check("8 motion, %s: the +100 counts up (%s half way), %d ticks (at most %d, rate-limited; 10 steps), a haptic at the end, then +100" % [tag, mid, tk, most],
			mid_n > 0 and mid_n < 100 and tk >= 2 and tk <= mini(most, 10) and fed.has(["", h.SCORE_BUZZ_MS]) and _score_text() == "+100" and not h.btn.pass.disabled)
		# Feast's die leaves the game (Stage 11d1): it burns away in its place and forms nowhere, and the dish does not
		# react; then a die bought out of the pot burns away there (the dish dips) and forms in its slot
		fed.clear()
		var hole_x: float = h.tray.get_children().filter(func(c): return c.has_meta("pips"))[1].get_global_rect().get_center().x   # the 4 Feast gives up (the second die)
		tap("feast")
		tap("confirm")
		await _game_wait(2 / 60.0)
		var burns: Array = embers.call("burn")
		var burn_x: float = (burns[0].get_meta("box") as Rect2).position.x + burns[0].core.get_center().x if not burns.is_empty() else -1.0
		var lit_burns: int = burns.filter(func(c): return c.light != null).size()
		await _game_wait(h.REFORM_AT + 0.05)
		var forms: Array = embers.call("form")
		var pot_c: Vector2 = h.pot_chip.get_global_rect().get_center()
		var flying: int = h.fx_layer.get_children().filter(func(c): return c.has_meta("flying")).size()
		check("8 motion, %s: Feast’s die %s where it was (x %.0f, its place %.0f) and forms nowhere (%d forms), nothing flies (%d)" % [tag, "fades out" if reduce else "burns away with embers and smoke", burn_x, hole_x, forms.size(), flying],
			burns.size() == 1 and absf(burn_x - hole_x) < 1.0 and (lit_burns == 0) == reduce and forms.is_empty() and flying == 0)
		await _game_wait(h.move_lands_at() - h.REFORM_AT - 0.05 + h.POT_REACT * 0.3)
		# Stage 12g: the bar's POT number takes the dish's squash and dip (_pot_react)
		var squashed: bool = h.pot_label.scale != Vector2.ONE or h.pot_label.has_meta("reacting")
		await _game_wait(h.POT_REACT + 0.3)
		check("8 motion, %s: the dish does not react to a die that leaves the game, and no die lands (%s)" % [tag, str(fed)], not squashed and not fed.has(["die_land", h.LAND_BUZZ_MS]))
		if not reduce:
			# Stage 11d1c: no die is bought on a Feast turn: the buy on a turn of its own, the same roll
			await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
			h.animate = true
			tap("ready")
			tap("roll")
			await _game_wait(2.0 * h.ANIM_DIE_STEP * 2.0 + h.ANIM_DIE + h.reveal_after() + 0.3)
			pot_c = h.pot_chip.get_global_rect().get_center()
			tap("buy")
			await _game_wait(2 / 60.0)
			var out: Array = embers.call("burn")
			var out_at_pot: bool = out.size() == 1 and ((out[0].get_meta("box") as Rect2).position + out[0].core.get_center()).distance_to(pot_c) < 1.0
			check("8 motion, motion on: a bought die burns away at the pot (%s) and POT’s number dips (%s)" % [str(out_at_pot), str(h.pot_label.scale)],
				out_at_pot and h.pot_label.has_meta("reacting") and h.pot_label.scale != Vector2.ONE)
		# Purgatory's hit: the table shakes (only the table) and comes back exactly; the hit is felt
		await screen([1, 2, 3,  4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.fed.connect(on_fed)
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		fed.clear()
		tap("roll")
		await _game_wait(2.0 / 60.0)
		# across the screen: down it the page glides to make room for PURGATORY once the dice are down (2026-12-29), and the
		# shake goes on round the table's new place
		var home: float = h.table_node.position.x
		var seats_at: float = h.panels[1].tile.position.x
		var hit_at: float = maxf(0.3, h.reveal_at) + 3.0 * h.ANIM_PURG_STEP + 0.4
		# Stage 8b: the largest offset over every frame of the shake's window, not one sample (a single timer moment of a
		# 22 Hz shake can land near a zero crossing: it read 0.5 px once in 8i)
		var moved: float = 0.0
		var seat_still: bool = true
		for step in int(ceil((hit_at + h.SHAKE_S + 0.1) * 60.0)):
			await _game_step(1.0 / 60.0)   # the game's own clock (Stage 10a), not the machine's
			moved = maxf(moved, absf(h.table_node.position.x - home))
			seat_still = seat_still and h.panels[1].tile.position.x == seats_at
		_game_release()
		await _game_wait(0.3)
		check("8 motion, %s: Purgatory’s hit %s (%.1f px off), the seats still, the table home after; the hit felt (%s)" % [tag, "does not shake the table" if reduce else "shakes the table", moved, str(fed.filter(func(x): return x[0] == "bust"))],
			(moved == 0.0 if reduce else moved > 0.5 * h.SHAKE_PT * h.pt_k) and seat_still and h.table_node.position.distance_to(h.lay.table.position * h.pt_k) < 0.01 and fed.has(["bust", h.BUST_BUZZ_MS]))
	h.animate = false
	h.reduce_motion = false


## Stage 8e, the motion follow-ups (MAIN_SCREEN_STAGES.md, "Stage 8e"), as Stage 8f changed them: the dice sounds are
## off behind SOUND_ON by default, the home screen's sounds are not (8f, "Keep home sounds"), and haptics still come;
## the line under the score shows when the count lands (at once with Reduce Motion on, and while still); the dice slide
## together once Feast's die is half burned (8f: no slide with Reduce Motion on: the place stays open while the die
## fades out, then the row closes in one step).
func test_stage8e() -> void:
	await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	var plain = TableScreen.new()
	var default_off: bool = plain.SOUND_ON == false
	plain.free()
	var kids0: int = h.get_children().filter(func(c): return c is AudioStreamPlayer).size()
	var silent = h._dice_fx("die_land", 8)
	var kids1: int = h.get_children().filter(func(c): return c is AudioStreamPlayer).size()
	var haptic_kept: bool = h.fx_last == ["die_land", 8]
	var home = h._feedback("press", 10)
	var home_played: bool = home != null and home.playing
	if home != null:
		home.stop()
		home.queue_free()
	h.SOUND_ON = true
	var loud = h._dice_fx("die_land", 8)
	var played: bool = loud != null and loud.playing
	if loud != null:
		loud.stop()
		loud.queue_free()
	h.SOUND_ON = false
	check("8e/8f sound: the switch is off by default; off, a dice sound does not play and its haptic is still asked; the home screen’s press plays all the same; on, the dice sound plays",
		default_off and silent == null and kids1 == kids0 and haptic_kept and home_played and played)
	# still: the line is there at once
	tap("ready")
	tap("roll")
	await frames(2)
	check("8e line, still: the line under the score shows at once (%.2f)" % h.text.modulate.a, h.text.modulate.a == 1.0 and h.text.text != "")
	for reduce in [false, true]:
		var tag: String = "Reduce Motion" if reduce else "motion on"
		await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.animate = true
		h.REVEAL_POPS = false   # Stage 12b: the even count (still the fallback)
		h.reduce_motion = reduce
		tap("ready")
		tap("roll")
		# The count is a tween on the score label: step it on the game's own clock (_game_step), from the tap on, so a
		# slow frame on the machine cannot carry the count past the sample (it did on a wall-clock timer, 8b follow-up).
		var reveal: float = h.reveal_at
		await _game_step(reveal + 0.2 + h.SCORE_COUNT * 0.3)
		var mid: String = _score_text()
		var counting: bool = mid != "+100"
		var a_mid: float = h.total_box.modulate.a
		await _game_step(h.SCORE_COUNT + 0.4)
		_game_release()
		var a_end: float = h.total_box.modulate.a
		if reduce:
			check("8e line, Reduce Motion: the total’s pill is up while the +N still counts (%s, %.2f)" % [mid, a_mid], counting and a_mid == 1.0 and a_end == 1.0)
		else:
			check("8e line, motion on: the total’s pill waits while the +N counts (%s, %.2f), then shows (%.2f)" % [mid, a_mid, a_end], counting and a_mid == 0.0 and a_end == 1.0)
		# Feast: its die leaves the row, and the row closes behind it
		var dice := func() -> Array:
			return h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips") is TableScreen._Face and not c.is_queued_for_deletion())
		var x_before: float = dice.call()[2].global_position.x   # the 2, after the 4 that Feast gives up
		var slot: float = dice.call()[1].global_position.x - dice.call()[0].global_position.x
		tap("feast")
		tap("confirm")
		await frames(2)
		var x0: float = dice.call()[1].global_position.x
		await create_timer(h.BURN_S * 0.5 - 0.02).timeout
		var x_held: float = dice.call()[1].global_position.x
		await create_timer(h.POT_GAP_CLOSE * 0.5 + 0.02).timeout
		var x_mid: float = dice.call()[1].global_position.x
		await create_timer(maxf(h.POT_GAP_CLOSE, h.BURN_S) + 0.3).timeout
		var x_end: float = dice.call()[1].global_position.x
		# Stage 12g: the row is centered on the felt (Ben's card after the board mockup), so as it closes the dice after the
		# open place move back half a place and the dice before it forward half a place (until then the row started at
		# the felt's left and the 2 moved back a whole place)
		var want_end: float = x_before - slot / 2.0
		var closed: bool = absf(x_end - want_end) < 1.0
		if reduce:
			check("8e Feast, Reduce Motion: the 2 holds its place while the die fades out (%.0f, %.0f, %.0f), then the row is closed in one step, no slide (%.0f, want %.0f)" % [x0, x_held, x_mid, x_end, want_end],
				absf(x0 - x_before) < 1.0 and x_held == x0 and (x_mid == x0 or absf(x_mid - want_end) < 1.0) and closed)
		else:
			check("8e Feast, motion on: the 2 holds its place while the die starts to burn (%.0f, %.0f), slides once it is half burned (%.0f), and ends where the closed row puts it (%.0f, want %.0f)" % [x0, x_held, x_mid, x_end, want_end],
				absf(x0 - x_before) < 1.0 and absf(x_held - x0) < 1.0 and x_mid < x0 - 1.0 and x_mid > x_end + 1.0 and closed)
	h.animate = false
	h.reduce_motion = false


## Stage 8f, the Master moves the dice (MAIN_SCREEN_STAGES.md, "Stage 8f"; Ben's cards of 2026-12-07): no die flies;
## every move burns away where the die was and forms where it went, the effects staying where they start, each drawn
## inside its own rect, which keeps clear of the score, its line, the hint and every button; a rival's
## row is cast in a flare too; the settle has its own small rebound; the three-dice wait stays near 0.50 to 0.65 s;
## every new value is exported in the Motion group. The keep-clear rects are gathered here from the page, not read from
## the code under test.
func test_stage8f() -> void:
	# the settle's rebound: its own value, the curve's lowest point exactly -DIE_REBOUND, at rest at the end
	await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	var lowest := INF
	for k in 2001:
		lowest = minf(lowest, h.settle_curve(k / 2000.0, h.DIE_REBOUND))
	var art := TableScreen._Face.new()
	var past := 0.0
	var risen := 0.0
	for k in 401:
		var v: float = k / 400.0
		h._die_pose(v, art, 0.1)
		if v >= h.DIE_FORM_PART:
			past = maxf(past, art.squash.y - 1.0)   # in the settle, past square the other way from the squash (DIE_SQUASH.y is under 1)
		risen = maxf(risen, absf(art.rise))
	var rest: bool = art.at_rest()
	art.free()
	var old_past: float = (1.0 - 0.91) * 0.333   # Stage 8's settle: about a third of its 0.91 squash past square
	check("8f settle: the rebound is its own value (lowest %.4f, want %.4f), the face %.2f%% past square at most (Stage 8: %.2f%%), never raised (%.1f), at rest at the end" % [lowest, -h.DIE_REBOUND, past * 100.0, old_past * 100.0, risen],
		absf(lowest + h.DIE_REBOUND) < 0.001 and past > 0.0 and past < old_past and past <= (1.0 - h.DIE_SQUASH.y) * h.DIE_REBOUND + 0.0005 and risen == 0.0 and rest)
	var wait3: float = 2.0 * h.ANIM_DIE_STEP + h.ANIM_DIE
	check("8f wait: three dice wait %.2f s for the score (want 0.50 to 0.65)" % wait3, wait3 >= 0.50 and wait3 <= 0.65)
	var props: Array = h.get_property_list()
	var at_motion: int = props.find_custom(func(pp): return pp.name == "Motion" and pp.usage & PROPERTY_USAGE_GROUP)
	var missing: Array = []
	for nm in ["ANIM_DIE", "ANIM_DIE_STEP", "DIE_FORM_PART", "DIE_CAST_SCALE", "DIE_REBOUND", "BURN_S", "REFORM_AT", "EMBER_COUNT", "SMOKE_PUFFS", "SMOKE_RISE", "FLARE_SIZE", "EMBER_SPREAD", "EMBER_SIZE", "FLARE_GLOW", "POT_GAP_CLOSE", "SOUND_ON"]:
		var at: int = props.find_custom(func(pp): return pp.name == nm)
		if at < 0 or at < at_motion or not (props[at].usage & PROPERTY_USAGE_EDITOR):
			missing.append(nm)
	check("8f values: every motion value is exported in the Motion group (missing: %s)" % str(missing), at_motion >= 0 and missing.is_empty())
	for reduce in [false, true]:
		var tag: String = "Reduce Motion" if reduce else "motion on"
		# a five-dice roll, Feast, a bought die: every effect stays put, inside its rect, clear of what must stay clear
		await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.s.seats[0].dice = 5
		h._refresh()
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		tap("roll")
		var w: Dictionary = await _watch_embers(2.0 * h.ANIM_DIE_STEP * 2.0 + h.ANIM_DIE + 0.2)
		check("8f roll, %s: %s (%s)" % [tag, "no particles, no flare" if reduce else "the dice are thrown (tests/table_throw_test.gd), no flare", _watch_words(w)],
			w.forms == 0 and w.burns == 0 and w.moved < 0.5 and w.outside.is_empty() and w.over.is_empty() and w.lit == 0)
		await create_timer(h.reveal_after() + 0.3).timeout
		tap("feast")
		tap("confirm")
		w = await _watch_embers(h.move_lands_at() + h.ANIM_DIE + 0.3)
		# Stage 11d1: the fed die leaves the game: it burns away in the row and forms nowhere
		check("8f Feast, %s: one burn, no form (the die leaves the game), %s; nothing flies (%s)" % [tag, "a plain fade" if reduce else "embers on the burn", _watch_words(w)],
			w.burns == 1 and w.forms == 0 and w.moved < 0.5 and w.outside.is_empty() and w.over.is_empty() and w.lit == (0 if reduce else 1) and w.flying == 0)
		# Stage 11d1c: no die is bought on a Feast turn: the buy on a turn of its own, the same five-dice roll
		await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.s.seats[0].dice = 5
		h._refresh()
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		tap("roll")
		await _watch_embers(2.0 * h.ANIM_DIE_STEP * 2.0 + h.ANIM_DIE + 0.2)
		await create_timer(h.reveal_after() + 0.3).timeout
		tap("buy")
		w = await _watch_embers(h.move_lands_at() + h.ANIM_DIE + 0.3)
		check("8f a die bought, %s: one burn at the pot, one form in its slot, nothing flies (%s)" % [tag, _watch_words(w)],
			w.burns == 1 and w.forms == 1 and w.moved < 0.5 and w.outside.is_empty() and w.over.is_empty() and w.flying == 0)
		# Strike: the lender's die burns away in their row (a rival's) and forms in the striker's dashed slot
		await screen([6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  6, 6, 6, 6], 1, false, ["wrath", "gluttony", "sloth", "pride"])
		give(0, 400)
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		tap("roll")
		await create_timer(h.reveal_at + h.reveal_after() + 0.2).timeout
		tap("strike")
		tap("target1")
		tap("choose_die")
		var row: Rect2 = h.panels[1].roll.get_global_rect()
		w = await _watch_embers(h.move_lands_at() + h.ANIM_DIE + 0.3)
		var slot: Control = null
		for c in h.tray.get_children():
			if c.has_meta("arriving"):
				slot = c
		var burn_in_row: bool = not w.burn_at.is_empty() and row.grow(1.0).has_point(w.burn_at[0])
		var form_in_slot: bool = slot != null and not w.form_at.is_empty() and w.form_at[0].distance_to(slot.get_global_rect().get_center()) < 1.5
		check("8f Strike, %s: the lent die burns away in P2’s row (%s) and forms in P1’s dashed slot (%s), nothing flies (%s)" % [tag, str(burn_in_row), str(form_in_slot), _watch_words(w)],
			w.burns == 1 and w.forms == 1 and burn_in_row and form_in_slot and w.moved < 0.5 and w.outside.is_empty() and w.over.is_empty() and w.flying == 0)
		# a rival's row that changes (as Spark's reroll does) is cast in a flare where its die lies
		h.s.seats[2].last_roll = [4, 4, 4]
		h._refresh()
		await create_timer(2.0 * h.ANIM_DIE_STEP + h.ANIM_DIE + 0.3).timeout   # that row as it was, settled
		h.s.seats[2].last_roll = [4, 4, 6]
		h._refresh()
		var rival_rect: Rect2 = h.panels[2].roll.get_global_rect()
		w = await _watch_embers(h.ANIM_DIE + 0.2)
		var in_row: bool = not w.form_at.is_empty() and rival_rect.grow(1.0).has_point(w.form_at[0])
		check("8f a rival’s row, %s: its new die %s (%s)" % [tag, "fades in, no flare" if reduce else "is cast in a flare in that row (%s)" % str(in_row), _watch_words(w)],
			(w.forms == 0 if reduce else w.forms == 1 and in_row) and w.outside.is_empty() and w.over.is_empty())
	h.animate = false
	h.reduce_motion = false


## Stage 11d2, the cleaner board (it replaces Stage 8g's ledger column on the felt; Ben's cards in Stage 11, "After the
## cleaner-board renders" and "11c decided"), and since Stage 12g the score bar (Ben, after 12f-1: "look at the picture.
## we already had it, just needed centered text"): POT, THIS TURN and TOTAL with its ›, a tap on TOTAL opening the
## ledger card. On every supported size at 2, 3 and 4 players: a buy then a Bite reads +140 and 770 ›; the total is
## Cinzel Bold 20 in the plate's ink, in TOTAL's section, the › off it and inside the section; a tap on TOTAL's section
## opens the ledger card with every row; the rows add up. Then the worst case, a choice card up (the › off, no tap),
## Purgatory (the total in red, no ›) and before the roll (POINTS, a dash under TOTAL).
func test_stage8g() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			# Stage 11d1c: no die is bought on a Feast turn, so the three-row case is a buy, then a Bite on Lust: +140 from
			# 630, TOTAL 770
			tap("roll")
			tap("buy")
			tap("bite")
			tap("target1")
			await frames()
			var sec: Rect2 = Rect2(h.table_node.get_global_rect().position + h.lay.t_total.position * h.pt_k, h.lay.t_total.size * h.pt_k)
			var arrow: Label = _arrow()
			var k: float = h.pt_k
			var looks: bool = (arrow != null and arrow.modulate.a == 1.0 and absf(h.text.get_theme_font_size("font_size") / k - 20.0) < 0.5 and h.text.get_theme_color("font_color") == Kit.ink("plate")
				and sec.has_point(h.text.get_global_rect().get_center()) and sec.grow(0.5).encloses(arrow.get_global_rect()) and arrow.get_global_rect().position.x >= h.text.get_global_rect().get_center().x)
			check("11d2 board: %s at %d players, a buy then Bite: %s and “%s ›” (Cinzel Bold 20 in the plate’s ink, in TOTAL’s section, the › beside it) (%s); %s" % [dev, n, _score_text(), h.text.text, str(looks), ledger_text()],
				_score_text() == "+140" and h.text.text == "770" and looks and ledger_text() == "Roll +150 Buy a die −50 Bite +40 TOTAL 770")
			check("11d2 board: %s at %d players: TOTAL’s section is the tap, 44 or more each way" % [dev, n], can_tap("ledger_open") and h.btn.ledger_open.size.x >= h.pt(44) - 0.5 and h.btn.ledger_open.size.y >= h.pt(44) - 0.5
				and h.btn.ledger_open.get_global_rect().grow(0.5).encloses(sec.grow(-0.5)))
			tap("ledger_open")
			check("11d2 board: %s at %d players: the tap opens the ledger card with every row (%s)" % [dev, n, h.ledger_words], h.ledger_card.visible and h.ledger_words.contains("Buy a die −50 | ") and h.ledger_words.contains("Bite +40") and h.ledger_words.ends_with("TOTAL 770"))
			tap("ledger_close")
	TableScreen.fake_device = ""

	# the worst case, at 4 players on the iPhone: Slowed by Aura, a die bought, a Bite, then Wrath's Spark on the roll:
	# the rows still add up (ledger() logs an error when they do not)
	await table_at("iphone", 0, [6, 5, 4, 2, 1, 3, 6], ["gluttony", "wrath", "sloth", "pride"], func(): h.s.seats[0].lethargic = true)
	tap("roll")
	tap("buy")
	tap("bite")
	tap("target1")
	tap("spark_out")
	spark_pick(0)
	await frames()
	check("11d2 worst case: iPhone, 4 players: %s; TOTAL says %s" % [ledger_text(), h.text.text], ledger_text().contains("Spark") and ledger_text().contains("You were slowed:") and h.text.text == "%d" % h.s.seats[0].points)

	# a choice card in the band: the › is off (the kit's off look) and TOTAL takes no tap; since Stage 12g the bar stays in
	# view over the card
	for dev in TableScreen.SUPPORTED:
		for n in [2, 4]:
			await table_at(dev, 0, [6, 6, 5], ["wrath", "lust", "gluttony", "pride"].slice(0, n))
			tap("roll")
			tap("strike")
			tap("target1")
			await frames()
			var card: Control = h.btn.choose_points.get_parent().get_parent()
			var arrow2: Label = _arrow()
			check("11d2 card: %s at %d players, Strike’s choice up: the › off, no tap, the bar in view and clear of the card (%s, %s)" % [dev, n, str(arrow2.modulate.a if arrow2 != null else -1.0), str(h.total_box.is_visible_in_tree())],
				arrow2 != null and arrow2.modulate.a < 1.0 and not can_tap("ledger_open") and h.total_box.is_visible_in_tree() and h.text.text == "800" and not card.get_global_rect().intersects(h.score_bar.get_global_rect()))
	TableScreen.fake_device = ""

	# Purgatory: 0 under THIS TURN, the total in red under TOTAL, no ›, no tap (the 12e mockup; Stage 11d2's red sentence
	# "630, no score this turn" until Stage 12g)
	await table_at("iphone", 0, [1, 2, 3])
	tap("roll")
	await frames()
	check("12g Purgatory: 0, the total 630 (0.38.0c, audit row 15: never red), no ›, no tap (%s)" % h.text.text,
		_score_text() == "0" and h.text.text == "630" and _arrow() == null and h.text.get_theme_color("font_color") != h.DANGER and not can_tap("ledger_open") and h.banner != null and not ("purg_ledger" in h))
	TableScreen.fake_device = ""

	# before the roll: 0.38.0c (audit row 4, replacing Ben’s card "Points alone (Rec.)"): THIS TURN 0, TOTAL the points, no tap
	await table_at("iphone", 0, [4, 5, 6])
	check("12g before the roll: THIS TURN 0, TOTAL 630, no tap (%s)" % h.text.text, _score_text() == "0" and h.text.text == "630" and _arrow() == null and not can_tap("ledger_open")
		and h.score_bar.find_children("*", "Label", true, false).any(func(l): return l.get_meta("bar_label", "") == "THIS TURN"))
	TableScreen.fake_device = ""


## The score bar's › beside the total, or null (Stage 12g).
func _arrow() -> Label:
	for c in h.total_box.get_children():
		if c.has_meta("total_arrow"):
			return c
	return null


func test_stage8h() -> void:
	# the embers' stronger values (Ben's card "Stronger"), still kept clear of the score, the ledger and every button
	await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	var stronger: bool = h.EMBER_COUNT > 9 and h.SMOKE_PUFFS > 4 and h.FLARE_SIZE > 1.3 and h.FLARE_GLOW > 0.5 and h.SMOKE_RISE > 0.55 and h.EMBER_SPREAD > 0.45
	check("8h embers: stronger than Stage 8f’s (%d embers, %d puffs, flare %.2f, glow %.2f, rise %.2f, spread %.2f)" % [h.EMBER_COUNT, h.SMOKE_PUFFS, h.FLARE_SIZE, h.FLARE_GLOW, h.SMOKE_RISE, h.EMBER_SPREAD], stronger)

	# the pot: Feast's die forms in the dish at POT_DIE of its width, under "POT n", which keeps its size and place; a
	# die bought burns away there the same way; the dish's squash is drawn. Stage 12g: the dish is the score bar's POT
	# section and "POT n" its two words (POT over n); a die burns away and forms in the section, under them
	await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].dice = 5
	h._refresh()
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.reveal_after() + 0.3)
	var label_rect: Rect2 = h.pot_label.get_global_rect()
	var dish: Rect2 = h.pot_chip.get_global_rect()
	tap("feast")
	tap("confirm")
	await _game_wait(h.REFORM_AT + 0.03)
	var pf: Array = h.pot_chip.get_children().filter(func(c): return c.get_meta("ember", "") == "form")
	var in_fx: int = h.fx_layer.get_children().filter(func(c): return c.get_meta("ember", "") == "form").size()
	var w: Dictionary = await _watch_embers(h.ANIM_DIE)
	var still_label: bool = h.pot_label.get_global_rect().is_equal_approx(label_rect) and h.pot_chip.scale == Vector2.ONE
	# Stage 11d1: the fed die leaves the game: nothing forms in the dish or anywhere else, and POT n stays as it was
	check("8h pot, Feast: no die forms in the dish (%d) or on the effects layer (%d), the number and the dish’s node unmoved, unscaled (%s), POT %d (%s); %s" % [pf.size(), in_fx, str(still_label), h.s.supply, h.pot_label.text, _watch_words(w)],
		pf.is_empty() and in_fx == 0 and still_label and h.pot_label.text == "%d" % h.s.supply and w.moved < 0.5 and w.outside.is_empty())
	# Stage 8i: the ring is gone (the number reads without it: build/main_screen/stage8i/)
	var ring: int = h.pot_label.get_theme_constant("outline_size")
	check("8i pot: POT n has no ring (%d px)" % ring, ring == 0)
	# Stage 11d1c: no die is bought on a Feast turn: the buy on a turn of its own, the same roll
	await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].dice = 5
	h._refresh()
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.reveal_after() + 0.3)
	dish = h.pot_chip.get_global_rect()
	tap("buy")
	await _game_wait(2.0 / 60.0)
	var pb: Array = h.pot_chip.get_children().filter(func(c): return c.get_meta("ember", "") == "burn")
	check("8h pot, a die bought: it burns away in the dish, under POT n, at the dish’s size (%d, %s)" % [pb.size(), str(pb[0].core.size.x if pb.size() == 1 else 0.0)],
		pb.size() == 1 and pb[0].get_index() < h.pot_label.get_index() and absf(pb[0].core.size.x - minf(dish.size.x, dish.size.y) * h.POT_DIE) < 0.6)
	h.animate = false

	# a lent die: blank while it burns away in the lender's row and forms in the dashed slot, both modes
	for reduce in [false, true]:
		await screen([6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  6, 6, 6, 6], 1, false, ["wrath", "gluttony", "sloth", "pride"])
		give(0, 400)
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		tap("roll")
		await _game_wait(h.reveal_at + h.reveal_after() + 0.2)
		tap("strike")
		tap("target1")
		tap("choose_die")
		await _game_wait(2.0 / 60.0)
		var burns: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "burn")
		await _game_wait(h.REFORM_AT + 0.03)
		var lforms: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "form")
		var blank: bool = burns.size() == 1 and burns[0].blank and lforms.size() == 1 and lforms[0].blank
		check("8h Strike’s loan, %s: the lent die burns away and forms blank (%d burns, %d forms, %s)" % ["Reduce Motion" if reduce else "motion on", burns.size(), lforms.size(), str(blank)], blank)
		await _game_wait(h.ANIM_DIE + 0.2)
	h.animate = false
	h.reduce_motion = false


func test_stage8i() -> void:
	await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].dice = 5
	h._refresh()
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.reveal_after() + 0.3)
	var dish: Rect2 = h.pot_chip.get_global_rect()
	var half: float = minf(dish.size.x, dish.size.y) * 0.5
	tap("feast")
	tap("confirm")
	await _game_wait(h.REFORM_AT + 0.03)
	var pf: Array = h.pot_chip.get_children().filter(func(c): return c.get_meta("ember", "") == "form")
	check("8i pot, Feast: the fed die leaves the game, nothing forms in the dish (Stage 11d1; %d)" % pf.size(), pf.is_empty())
	await _game_wait(h.ANIM_DIE + 0.2)
	# Stage 11d1c: no die is bought on a Feast turn: the buy on a turn of its own, the same roll
	await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].dice = 5
	h._refresh()
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.reveal_after() + 0.3)
	dish = h.pot_chip.get_global_rect()
	half = minf(dish.size.x, dish.size.y) * 0.5
	tap("buy")
	await _game_wait(2.0 / 60.0)
	var pb: Array = h.pot_chip.get_children().filter(func(c): return c.get_meta("ember", "") == "burn")
	check("8i pot, a die bought: blank and dim as it leaves the dish, no embers (%d, %s)" % [pb.size(), str([pb[0].blank, pb[0].dim, pb[0].light == null]) if pb.size() == 1 else "-"],
		pb.size() == 1 and pb[0].blank and pb[0].dim <= 0.5 and pb[0].light == null and absf(pb[0].core.size.x - half) < 0.6)
	await _game_wait(h.REFORM_AT + 0.03)
	var slot: Array = h.fx_layer.get_children().filter(func(c): return c.get_meta("ember", "") == "form")
	var bought: Array = h.tray.get_children().filter(func(c): return c.has_meta("bought"))
	var in_slot: bool = slot.size() == 1 and not bought.is_empty() and _ember_global(slot[0]).get_center().distance_to(bought[-1].get_global_rect().get_center()) < 1.5
	check("8i a die bought: forms blank in its slot, at full light with its flare (%d, %s)" % [slot.size(), str([slot[0].blank, slot[0].dim, slot[0].light != null, in_slot]) if slot.size() == 1 else "-"],
		slot.size() == 1 and slot[0].blank and slot[0].dim == 1.0 and slot[0].light != null and in_slot)
	h.animate = false

	# the lender's burn: at 3 players beside the row (seats 1 and 2: 45 and 35 pt of room); at 4 players there is no room
	# beside any full row (14 pt between rows, 19 pt to the screen's edge, a burn needs 27), so it stays on the last die
	for case in [[3, 1], [3, 2], [4, 1], [4, 3]]:
		var n: int = case[0]
		var target: int = case[1]
		await table_at("iphone", 0, [6, 6, 6], ["wrath", "gluttony", "sloth", "pride"].slice(0, n))   # the rivals' rows show their last rolls
		h.animate = true
		tap("roll")
		await _game_wait(h.reveal_at + h.reveal_after() + 0.2)
		var row: Control = h.panels[target].roll
		var dice: Array = row.get_children().filter(func(c): return c.has_meta("face"))
		var last: Rect2 = dice[-1].get_global_rect()
		var row_y: float = h.lay.cols[target].dice.position.y
		tap("strike")
		tap("target%d" % target)
		tap("choose_die")
		last.position.y += (h.lay.cols[target].dice.position.y - row_y) * h.pt_k   # the page has made room, or closed up (2026-12-29)
		await _game_wait(2.0 / 60.0)
		var burns: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "burn")
		var at: Rect2 = _ember_global(burns[0]) if burns.size() == 1 else Rect2()
		var others := false
		for j2 in h.panels.size():
			if j2 != target and h.panels[j2].get("roll") is Control and h.panels[j2].roll.is_visible_in_tree():
				for c in h.panels[j2].roll.get_children():
					if c.has_meta("face") and c.get_global_rect().intersects(at):
						others = true
		if n == 3:
			check("8i lender, %d players, seat %d: the burn beside its last die (x %.0f, the die ends %.0f), on screen, clear of every other seat’s dice (%s)" % [n, target, at.position.x, last.end.x, str(not others)],
				burns.size() == 1 and at.position.x >= last.end.x - 0.5 and h.get_global_rect().encloses(at) and not others)
		else:
			check("8i lender, %d players, seat %d: no room beside, the burn on its last die as before (%s, %s), clear of the other seats’ dice (%s)" % [n, target, str(at), str(last), str(not others)],
				burns.size() == 1 and at.get_center().distance_to(last.get_center()) < 1.5 and not others)
		await _game_wait(h.ANIM_DIE + 0.2)
	h.animate = false
	TableScreen.fake_device = ""


## #77: is the Master over the score bar and its words, and under PURGATORY where it is up?
## #119: on a fall and a failed escape he fills the screen on his own layer, over the board, with PURGATORY over him
## (tests/purgatory_full_test.gd looks at the rest).
func _master_over_bar(m: Control) -> bool:
	if h.purg_full():
		return m.get_parent() == h.purg_layer and h.banner != null and h.purg_layer.is_ancestor_of(h.banner) and m.get_index() < (h.purg_word if h.purg_layer.is_ancestor_of(h.banner) else h.banner).get_index() \
			and h.purg_layer.is_greater_than(h.score_bar)
	return m.get_parent() == h.table_node and h.score_bar.get_parent() == h.table_node and m.get_index() > h.score_bar.get_index() \
		and (h.banner == null or (h.banner.get_parent() == h.table_node and m.get_index() < (h.purg_word if h.purg_layer.is_ancestor_of(h.banner) else h.banner).get_index()))


## #77: a label of the score bar ("DICE LEFT", "THIS TURN" or "TOTAL").
func _bar_label(words: String) -> Label:
	return h.score_bar.find_children("*", "Label", true, false).filter(func(l): return l.get_meta("bar_label", "") == words)[0]


func test_stage8b() -> void:
	# --- the fall
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var m: Control = h.master_rise
	# #77 (Ben: "I just meant the normal board text"): he is over the score bar and its words, PURGATORY is over him
	# (until then he was the bar's first child, under its words)
	check("8b fall: he is on the table for the fall, over the score bar's words and under PURGATORY, not yet out of the dark (%s, rise %.2f)" % [str(m.get_meta("kind", "") if m != null else "none"), m.rise if m != null else -1.0],
		m != null and m.get_meta("kind", "") == "fall" and m.rise == 0.0 and h.banner != null and _master_over_bar(m))
	var turn_label: Label = _bar_label("THIS TURN")
	# his rect: on the floor MASTER_GAP_PT above the dice, his rect's top at the score bar's top or, where
	# MASTER_W of the felt is reached first (the iPhone: 255 of 278 wide, 158 of 213 tall), lower; centered on the felt
	# since 2026-12-29 the page makes room for him then: he stands as far over the dice as they are from the felt's edge
	var room: Dictionary = h._page_with("watch")
	var r: Rect2 = h._master_rect(true, room)
	var gap: float = room.table.size.y - h.RIM_PT - room.t_dice.end.y
	var bar: Rect2 = room.t_bar
	# #116: his width is a share of the felt less ROOM_PT each side (it was the dice row's, now wider): he keeps his size
	var his_most: float = (h.lay.table.size.x - 2.0 * (h.RIM_PT + h.ROOM_PT + 2.0 / h.pt_k)) * h.MASTER_W
	# #119: that is where he watches the escape roll; on the fall he is drawn over the whole screen
	var full: Rect2 = m.get_meta("full")
	var drawn: Rect2 = Rect2(m.position, m.size)
	check("8b his rect (%s pt): standing %.1f pt above the dice’s row, his top at or under the bar’s top (%.1f, bar %.1f), centered on the felt (%.2f), at most MASTER_W of it (%.0f of %.0f), on the fall drawn over the whole screen (%s)" % [str(r), room.t_dice.position.y - r.end.y, r.position.y, bar.position.y, r.get_center().x - h.lay.t_dice.get_center().x, r.size.x, h.lay.t_dice.size.x, str(drawn)],
		absf(room.t_dice.position.y - r.end.y - gap) < 0.05 and r.position.y >= bar.position.y - 0.01
		and (absf(r.position.y - bar.position.y) < 0.01 or absf(r.size.x - his_most) < 0.01 or absf(r.size.y - float(room.master_h[0])) < 0.01) and absf(r.get_center().x - h.lay.t_dice.get_center().x) < 0.01
		and r.size.x <= his_most + 0.01 and drawn.position.distance_to(full.position) < 0.5 and drawn.size.is_equal_approx(full.size))
	var held: Control = h.own_win.get_meta("held") if h.own_win.has_meta("held") else null
	var smp := await _sample_master(m, h.reveal_at + 3 * h.ANIM_PURG_STEP + 0.4 + h.MASTER_RISE_S + 0.3 + h.MASTER_LAUGH_S + h.MASTER_HOLD_S + h.MASTER_SINK_S + 0.4)
	var pos_same := true
	var up := []
	var mid_scale := false
	for q in smp:
		if q.pos != smp[0].pos:
			pos_same = false
		if q.rise >= 0.999:
			up.append(q)
		if q.rise > 0.2 and q.rise < 0.8 and q.back > 0.0:
			mid_scale = true
	check("8b entrance and exit: nothing slides (his foot stays at %s over %d frames), he is smaller than his size while coming or going (%s), up %d frames, gone at the end (rise %.2f)" % [str(smp[0].pos), smp.size(), str(mid_scale), up.size(), smp[-1].rise],
		pos_same and mid_scale and up.size() > 10 and smp[-1].rise == 0.0)
	var laughs: Array = smp.map(func(q): return q.laugh)
	var top: float = laughs.max()
	var eye_top: float = smp.map(func(q): return q.eye).max()
	check("8b the laugh: one slow rise and fall (%d peak, top %.2f, %d frames over 0.05), the eye sockets glow at its top (%.2f), no shake" % [_peaks(laughs), top, laughs.filter(func(v): return v > 0.05).size(), eye_top],
		_peaks(laughs) == 1 and top > 0.9 and eye_top > 0.5 and smp.filter(func(q): return q.laugh > 0.0 and q.rise < 0.999).is_empty())
	check("8b his light %.2f and his eyes Wrath’s ember red %s (Ben’s cards after 8b, “1.0 (Rec.)” and “Ember red (Rec.)”)" % [m.light, str(m.eye_col)],
		m.light == h.MASTER_LIGHT and h.MASTER_LIGHT == 1.0 and m.eye_col == h.MASTER_EYE_COL and m.eye_col.r > 0.8 and m.eye_col.g < 0.3)
	var words_ok := true
	for q in up:
		if q.score > 0.01 or q.line > 0.01:
			words_ok = false
	var banner_ok := smp.filter(func(q): return q.rise >= 0.999 and q.laugh > 0.5 and q.banner >= 0.99).size() > 0
	check("8b the header fades while he is up (the big number and the line at %.2f / %.2f at most), back at the end (%.2f, %.2f), PURGATORY in front at full (%s)" % [up.map(func(q): return q.score).max() if not up.is_empty() else -1.0, up.map(func(q): return q.line).max() if not up.is_empty() else -1.0, smp[-1].score, smp[-1].line, str(banner_ok)],
		words_ok and smp[-1].score == 1.0 and smp[-1].line == 1.0 and banner_ok and not m.hides.has(h.banner))
	# #77 (Ben's card "Fade it out (Recommended)"): the label THIS TURN, where his crown comes up, goes with its number
	# (its alpha while he is up is read in the watch, below)
	check("8b the label THIS TURN is among the words that fade while he is up, back at the end (%.2f); DICE LEFT and TOTAL stay" % turn_label.self_modulate.a,
		turn_label.self_modulate.a == 1.0 and m.hides.has(turn_label) and not m.hides.has(_bar_label(h.DICE_LEFT)) and not m.hides.has(_bar_label("TOTAL")))
	var lows: Array = h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips") is TableScreen._Face)
	check("8b the fall: his look in the window (%.2f) and every low die his carved die (%s)" % [held.modulate.a if held != null else -1.0, str(lows.map(func(c): return c.get_meta("pips").carved))],
		held != null and held.modulate.a == 1.0 and lows.size() == 3 and lows.all(func(c): return c.get_meta("pips").carved == 1.0))

	# --- the escape: he watches, then the roll fails (no 1, 2 or 3)
	await screen([4, 6, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].purgatory = true
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(2 / 60.0)
	m = h.master_rise
	smp = await _sample_master(m, h.ANIM_VIEW + h.MASTER_RISE_S + 0.2)
	check("8b watch: before the escape roll he comes up and stays (%s, rise %.2f), the header faded (%.2f), the label THIS TURN too (%.2f), DICE LEFT and TOTAL not (%.2f, %.2f)" % [str(m.get_meta("kind", "") if m != null else "none"), smp[-1].rise if not smp.is_empty() else -1.0, smp[-1].score if not smp.is_empty() else -1.0, _bar_label("THIS TURN").self_modulate.a, _bar_label(h.DICE_LEFT).self_modulate.a, _bar_label("TOTAL").self_modulate.a],
		m != null and m.get_meta("kind", "") == "watch" and smp[-1].rise >= 0.999 and smp[-1].score < 0.01 and _bar_label("THIS TURN").self_modulate.a < 0.01
		and _bar_label(h.DICE_LEFT).self_modulate.a == 1.0 and _bar_label("TOTAL").self_modulate.a == 1.0 and _master_over_bar(m))
	tap("roll")
	m = h.master_rise
	check("8b failed escape: he is over the score bar's words and under PURGATORY", m != null and h.banner != null and _master_over_bar(m))
	smp = await _sample_master(m, h.reveal_at + h.MASTER_LAUGH_S + h.MASTER_HOLD_S + h.MASTER_SINK_S + 0.4)
	check("8b failed escape: he is up from the start, laughs once (%d peak) and recedes (rise %.2f at the end), the words back (%.2f)" % [_peaks(smp.map(func(q): return q.laugh)), smp[-1].rise, smp[-1].score],
		m != null and m.get_meta("kind", "") == "fail" and smp[0].rise == 1.0 and _peaks(smp.map(func(q): return q.laugh)) == 1 and smp[-1].rise == 0.0 and smp[-1].score == 1.0)

	# --- the escape: a 2 frees them
	await screen([5, 2, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].purgatory = true
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(2 / 60.0)
	tap("roll")
	m = h.master_rise
	# #77: FREE comes in on the moments' layer while he is still sinking: it is over him, he stays on the table
	var word: Array = h.moment_layer.find_children("*", "Label", true, false).filter(func(c): return c.has_meta("escape_word"))
	check("8b release: he is over the score bar's words, and FREE is over him (%d word)" % word.size(),
		word.size() == 1 and _master_over_bar(m) and h.moment_layer.is_greater_than(m))
	var freeing: Array = h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips") is TableScreen._Face and c.get_meta("pips").face == 2)
	var landed_carved: bool = freeing.size() == 1 and freeing[0].get_meta("pips").carved == 1.0
	held = h.own_win.get_meta("held") if h.own_win.has_meta("held") else null
	var held_from: float = held.modulate.a if held != null else -1.0
	smp = await _sample_master(m, h.reveal_at + h.MASTER_FLINCH_IN + 0.1 + h.MASTER_SINK_S + 3 * h.ANIM_PURG_STEP + 0.5)
	check("8b release: the 2 lands carved (%s) and turns back (%.2f), he starts (flinch %.2f at most) and recedes (rise %.2f), his look leaves the window (%.2f to %.2f), no laugh" % [str(landed_carved), freeing[0].get_meta("pips").carved if freeing.size() == 1 else -1.0, smp.map(func(q): return q.flinch).max(), smp[-1].rise, held_from, held.modulate.a if held != null else -1.0],
		m != null and m.get_meta("kind", "") == "free" and landed_carved and freeing[0].get_meta("pips").carved == 0.0 and smp.map(func(q): return q.flinch).max() > 0.5
		and smp[-1].rise == 0.0 and held_from == 1.0 and held.modulate.a == 0.0 and smp.map(func(q): return q.laugh).max() == 0.0)

	# --- Reduce motion, from Settings' switch (the Menu's until Stage 12i): saved, read back, and every move held (he only
	# fades; the words stay)
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h.main_menu.visible = true
	h._refresh()
	tap("settings")
	tap("set_motion")
	var cf := ConfigFile.new()
	var saved: bool = cf.load(TableScreen.settings_path) == OK and bool(cf.get_value("motion", "reduce", false))
	check("8b Settings’ Reduce motion switch: on, saved (%s), the motion held (%s), the button says so (%s)" % [str(saved), str(h.reduce_motion), h.btn.set_motion.text if h.btn.has("set_motion") else "-"],
		saved and h.reduce_motion and h.btn.has("set_motion") and h.btn.set_motion.text == "On")
	tap("settings_done")
	await _game_wait(h.SHEET_OUT_S + 0.1)
	h.main_menu.visible = false
	h._refresh()
	tap("ready")
	tap("roll")
	m = h.master_rise
	smp = await _sample_master(m, h.reveal_at + 3 * h.ANIM_PURG_STEP + 0.4 + h.MASTER_RISE_S + 0.3 + h.MASTER_LAUGH_S + h.MASTER_HOLD_S + h.MASTER_SINK_S + 0.4)
	var flares: Array = h.embers_now().filter(func(c): return c.has_meta("master_smoke"))
	# Ben's card after 8b, "Fade header, keep glow (Rec.)": only the tilt, the heave and the drift go; the words fade with
	# him and his eyes glow once, as with motion on
	var up_rm: Array = smp.filter(func(q): return q.rise >= 0.999)
	var eyes_rm: Array = smp.map(func(q): return q.eye)
	check("8b Reduce motion: he fades in and out where he stands at his size (back %.2f), no laugh (%.2f), no smoke (%d), the eyes glow once (%d peak, top %.2f), the words fade while he is up (%.2f at most) and come back (%.2f)" % [smp.map(func(q): return q.back).max(), smp.map(func(q): return q.laugh).max(), flares.size(), _peaks(eyes_rm), eyes_rm.max(), up_rm.map(func(q): return q.score).max() if not up_rm.is_empty() else -1.0, smp[-1].score],
		m != null and smp.map(func(q): return q.back).max() == 0.0 and smp.map(func(q): return q.laugh).max() == 0.0 and smp.map(func(q): return q.rise).max() > 0.99
		and _peaks(eyes_rm) == 1 and eyes_rm.max() > 0.5 and not up_rm.is_empty() and up_rm.map(func(q): return q.score).max() < 0.01 and smp[-1].score == 1.0)
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	check("8b the switch is read back on a new screen (%s)" % str(h.reduce_setting), h.reduce_setting and h.reduce_motion)
	h.set_reduce_setting(false)
	check("8b and turned off again (%s)" % str(h.reduce_setting), not h.reduce_setting)

	# --- still or headless: he is not on the table; the held window and the carved dice still say who he holds
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	var lows2: Array = h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips") is TableScreen._Face)
	check("8b headless: no Master on the table (%s), the window held (%s), the low dice carved (%s)" % [str(h.master_rise), str(h.own_win.has_meta("held")), str(lows2.map(func(c): return c.get_meta("pips").carved))],
		h.master_rise == null and h.own_win.has_meta("held") and h.own_win.get_meta("held").modulate.a == 1.0 and lows2.all(func(c): return c.get_meta("pips").carved == 1.0))
	var rival := false
	h.s.turn = 1
	h.view = "turn"
	h.s.phase = Rules.FATE
	h._refresh()
	for c in h.panels[0].roll.get_children():
		if c.has_meta("carved"):
			rival = true
	check("8b a held player’s low dice are his carved dice in their row on another’s turn (%s)" % str(rival), rival)


## Stage 11g: the dice on seat i's card (its LAST ROLL row): opens the card, counts the dice waiting in a dashed slot and
## the dice ringed as borrowed, closes the card. [waiting, ringed], or [-1, -1] with no such row.
func _seat_card_dice(i: int) -> Array:
	tap("sin%d" % i)
	await process_frame
	var cd: Array = h.seat_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("seat_card_dice"))
	var out := [-1, -1]
	if cd.size() == 1:
		out = [cd[0].get_children().filter(func(c): return c.has_meta("waiting")).size(), _ringed_dice(cd[0])]
	tap("seat_close")
	await frames()
	return out

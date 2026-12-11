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
	check("7e A4: the Sin pick's RULES and arrows are bone (%s)" % str(rl.get_theme_color("font_color")), rl.get_theme_color("font_color") == h.BONE and chev_ok and h.pick_arrows.size() == 2)
	check("7e A4: Take is the gold frame while the Sin is free", h.take_btn.get_meta("frame").get_meta("piece") == "frame_gold")
	pick("lust")
	h._on_pick("lust")
	var fr: Control = h.take_btn.get_meta("frame")
	check("7e C3: TAKEN is on the pewter pill, dimmed, not on a dimmed gold frame (%s)" % fr.get_meta("piece"), fr.get_meta("piece") == "pill_pewter" and fr.modulate.r < 0.6
		and h.take_btn.get_meta("label").text == "TAKEN" and not can_tap("take"))
	# A4 and B2: a lent die waits in a muted dashed slot (orange only while it flies in); no die of an old roll is ringed
	await screen([6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  6, 6, 6, 6], 1, false, ["wrath", "gluttony", "sloth", "pride"])
	give(0, 400)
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
	var rival: Control = h.panels[0].roll
	var ringed := 0
	var waiting := 0
	for d in rival.get_children():
		if d.has_meta("waiting"):
			waiting += 1
		elif d.has_meta("ringed") or _metas(d, "ring").size() > 0:
			ringed += 1
	check("7e B2: on the next player's turn Wrath's old roll has no ringed die and the lent die waits in a slot (%d ringed, %d waiting)" % [ringed, waiting], waiting == 1 and _ringed_dice(rival) == 0)
	for i in 3:
		if i > 0:
			tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	await frames()
	var from_slot: Array = h.tray.get_children().filter(func(c): return c.has_meta("arriving"))
	check("7e B2: on Wrath's next turn, before the roll, the lent die waits as FROM P2 and the hint says it joins this roll (%s)" % h.title.text, from_slot.size() == 1 and h.title.text.begins_with("Player 2's die joins this roll."))
	tap("roll")
	await frames()
	var tags: Array = h.tray.get_children().filter(func(d): return d.has_meta("loan"))
	check("7e B2: once rolled with, the die is ringed and tagged (%s)" % h.title.text, tags.size() == 1 and h.title.text.begins_with("The ringed die is Player 2's."))
	tap("pass")
	tap("ready")
	await frames()
	check("7e B2: and on the next player's turn Wrath's roll shows it ringed", _ringed_dice(h.panels[0].roll) == 1)

	# Stage 11a (Ben's card "The turn's total change (Rec.)"; it replaces 7e's B1, the roll's own value): the big number
	# is the turn's total change after every change; the ledger spells each change out, then the total (Stage 8g)
	await screen([4, 5, 1,  1, 1, 5])
	tap("ready")
	tap("roll")
	check("7e B1: after the roll, +90 from 0; Roll +90, TOTAL 90 (%s / %s / %s)" % [_score_text(), h.text.text, ledger_text()], _score_text() == "+90" and h.text.text == "from 0" and ledger_text() == "Roll +90 TOTAL 90")
	tap("buy")
	check("11a: after a buy, +40 from 0; Roll +90, Buy a die −50, TOTAL 40 (%s / %s)" % [_score_text(), ledger_text()], _score_text() == "+40" and ledger_text() == "Roll +90 Buy a die −50 TOTAL 40")
	await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	check("11a: after Feast, +220 from 400; Roll +150, Feast +70, TOTAL 620 (%s / %s / %s)" % [_score_text(), h.text.text, ledger_text()], _score_text() == "+220" and h.text.text == "from 400" and ledger_text() == "Roll +150 Feast +70 TOTAL 620" and h.text.visible)
	check("11d1c: no die is bought on a Feast turn: Buy a die is off and the ledger keeps its rows (%s)" % words("buy"), not can_tap("buy") and ledger_text() == "Roll +150 Feast +70 TOTAL 620" and h.s.seats[0].points == 620)


## Stage 7e, group C: the choice card on the small level, the rim fixes (audit 3.3 to 3.6, 3.9) and the chosen count.
func test_stage7e_c() -> void:
	# C1: Strike's and Cut a Deal's choice card fits the table on the SE, the score stays in view, and a long name
	# does not move the buttons
	for sin in ["wrath", "greed"]:
		var key: String = "strike" if sin == "wrath" else "deal"
		var places := {}
		for names in [[], ["Maximilian", "Alexandrina", "Bartholomew", "Wilhelmina"]]:
			fit_names = names
			await table_at("se", 0, [6, 6, 5], [sin, "lust", "gluttony", "pride"])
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

	# 3.3: Feast's tag is one line above its die, clear of it; a loan tag's words are clear of its rim top and bottom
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
	check("7e 3.3: Feast's tag reads GONE +70 on one line, above its die and clear of it, its words %.1f points inside the rim at top and bottom (tag %s, words %s, die %s)" % [h.TAG_PAD_Y, str(tag.get_global_rect() if tag != null else null), str(tl.get_global_rect() if tl != null else null), str(fed.get_global_rect() if fed != null else null)],
		tag != null and tl.text == "GONE +70" and not tl.text.contains("\n") and tag.get_global_rect().end.y <= fed.get_global_rect().position.y - 1.0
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
	check("7e 3.5: 'In Purgatory' sits on one line in Wrath's strip (%s)" % (purg.text if purg != null else "none"), purg != null and purg.get_line_count() == 1)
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
	var chosen: Button = h.btn.get("seats%d" % h.seats)
	var other: Button = h.btn.get("seats%d" % (2 if h.seats != 2 else 3))
	var sb = chosen.get_theme_stylebox("normal") if chosen != null else null
	check("7e C3: the chosen player count is the lit pewter pill with a bone rim; the others are not lit (%s)" % str(sb),
		sb != null and chosen.get_meta("lit", false) and sb.rim_tone != null and Color(sb.rim_tone).is_equal_approx(h.BONE) and not other.get_meta("lit", false))


## Stage 7f (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md, "Stage 7f").
func test_stage7f() -> void:
	# 1, "Pass + secret pick": the pass page's words and picture sit centered in the free height (the spacer above them as
	# tall as the one above the buttons); setup stays top-aligned (one spacer, under its block). The secret pick went with
	# Entangling Allure in Stage 11d1.
	check("7f 1: centering is set per page: pass on, setup off", TableScreen.CENTERED == {"pass": true, "setup": false})
	for dev in ["iphone", "se"]:
		TableScreen.fake_device = dev
		await screen([], 1, false, ["lust", "pride", "gluttony", "envy"], tall_of(dev))
		await frames()
		var col := _column_of(h.view_root, "ready")
		var sp: Array = _spacers(col) if col != null else []
		check("7f 1: %s, pass page: two spacers of one height (%s)" % [dev, str(sp.map(func(c): return c.size.y))], col != null and col.has_meta("centered") and sp.size() == 2 and absf(sp[0].size.y - sp[1].size.y) <= 1.0 and (dev == "se" or sp[0].size.y > 1.0))
		var art: Control = null
		for c in h.view_root.find_children("*", "Control", true, false):
			if c.has_meta("subject") and c.is_visible_in_tree():
				art = c
		var g = h.page_glow
		var mid: Vector2 = h.global_position + (g.get_meta("spot") as Rect2).get_center() * h.pt_k if g != null and is_instance_valid(g) else Vector2(-1, -1)
		check("7f 1: %s, pass page: the candlelight's pool follows the window to its centered place (%s in %s)" % [dev, str(mid), str(art.get_global_rect() if art != null else null)],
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
	for dev in ["iphone", "se", "iphone17", "iphone_max"]:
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
				var want_d: String = ("Lend a die · for %s's next 2 turns" if key == "strike" else "Lend a die · for %s's next turn") % tag
				var card: Control = h.btn.choose_points.get_parent().get_parent()
				var cr: Rect2 = card.get_global_rect()
				var band := Rect2(h.lay.card.position * h.pt_k, h.lay.card.size * h.pt_k)
				var score_r := Rect2()
				for c in h.table_node.find_children("*", "Label", true, false):
					if c.has_meta("score"):
						score_r = c.get_global_rect()
				check("7f 3: %s, %s, %s: %s / %s; the card %.0f wide in a %.0f band; score and \"from N\" in view and clear" % [dev, key, "long names" if names.size() > 0 else "Player n", words("choose_points"), words("choose_die"), cr.size.x / h.pt_k, h.lay.card.size.x],
					words("choose_points") == want_p and words("choose_die") == want_d and cr.size.x <= band.size.x + 1.0
					and h.table_node.get_global_rect().grow(1.0).encloses(cr) and _score_text() != "" and h.text.visible and not cr.intersects(score_r) and not cr.intersects(h.text.get_global_rect()))
	fit_names = []
	TableScreen.fake_device = ""


func test_stage8a() -> void:
	# 1: the gaps, from the frames and the measured ink (NAME_INK_*, SCORE_INK, FROM_INK_TOP), on every size and player
	# count; since Stage 8g the row under the score is "from 630" at 20
	for dev in ["iphone", "se", "iphone17", "iphone_max"]:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [4, 5, 1], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			var f: Dictionary = h.lay
			if not f.roomy:
				check("8 gap: %s at %d players: a tight table, \"from N\" beside the score (no gap under it)" % [dev, n], f.t_from.position.x > f.t_score.position.x)
				continue
			var ink: Array = h.SCORE_INK[int(f.score_pt)]
			var name_foot: float = f.t_name.position.y + h.NAME_INK_TOP + h.NAME_INK_H
			var score_top: float = f.t_score.position.y + float(ink[0])
			var score_foot: float = score_top + float(ink[1])
			var line_top: float = f.t_from.position.y + h.FROM_INK_TOP
			check("8 gap: %s at %d players: name to score %.1f, score to \"from N\" %.1f, ink to ink; its row above the band (%.1f < %.1f)" % [dev, n, score_top - name_foot, line_top - score_foot, f.t_from.end.y, f.t_band.position.y],
				absf(score_top - name_foot - 8.0) < 0.05 and absf(line_top - score_foot - 8.0) < 0.05 and f.t_from.end.y <= f.t_band.position.y)
	# the dice keep their sizes: 59 on the iPhone and 55 on the SE at 4 players (Stage 7c)
	for pair in [["iphone", 59.0], ["se", 55.0]]:
		await table_at(pair[0], 0, [4, 5, 1])
		check("8 gap: %s at 4 players: dice %.0f (want %.0f)" % [pair[0], h.lay.die, pair[1]], absf(h.lay.die - float(pair[1])) < 0.5)

	# 4: the roll's own bonus, a note under the Roll row since Stage 8g (it was a bracket on the line, Stage 8): the Roll
	# row is the big number, bonus included, and the rows add up to TOTAL
	var cases := [
		["hubris won", ["wrath", "lust", "gluttony", "pride"], 3, [6, 6, 6], "hubris", "incl. Hubris +80"],
		["hubris lost", ["wrath", "lust", "gluttony", "pride"], 3, [4, 1, 1], "hubris", "Hubris lost: you needed to beat 100, you rolled 40", func(): h.s.seats[2].last_score = 100],   # Hubris must beat the player before (the helper leaves 0): 40 against 100 loses
		["slow drip", ["sloth", "wrath", "gluttony", "envy"], 0, [4, 1, 1], "", "incl. Slow Drip +40"],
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
		var note := ""
		for k in h.ledger_node.get_children():
			if k.has_meta("ledger_note"):
				note = k.text
		var fits := true   # every line of the note inside the ledger's column (Stage 10b4: Hubris lost's long note ran off the screen)
		for line in note.split("\n"):
			fits = fits and h.garamond.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, h.fpx(h.LEDGER_NOTE_PT)).x <= h.px(h.lay.t_ledger.size.x) + 0.5
		check("8g notes: %s: %s, the big number %s is the Roll row, bonus included; the note \"%s\", inside the column (%s)" % [c[0], lg, big, note.replace("\n", " / "), str(fits)], note.replace("\n", " ") == c[5] and fits and roll_amt == big.replace("-", "−") and lg.begins_with("Roll "))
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
	# a borrowed die's tag: the face is drawn above it, as the pips were
	var d0: Control = h.n_dice(0)[0]
	h._loan_tag(d0, {"owner": 1, "left": 2, "fresh": false})
	check("8c dice: a loan tag keeps the face above it (cut %.1f)" % d0.get_meta("pips").cut, d0.get_meta("pips").cut > 0.0)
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
	check("8d dice: the ivory is cooled but still warm (face 1's R - B %.1f, between 45 and 72)" % rb, rb > 45.0 and rb < 72.0)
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
	check("8d dice: the faces stay square, drawn in the die's square (%s)" % str(art0.size), h.PLAYER_DICE[0].get_width() == h.PLAYER_DICE[0].get_height() and is_equal_approx(art0.size.x, art0.size.y))


## Stage 7e E1 (Ben: "Keep fades, drop moves"): with Reduce Motion on and motion otherwise on (a phone, not still or
## headless), a card fades in where it stands, dice appear where they go with no flight and no pop, the Sin pick changes
## Sin with no slide, and the shine, the candlelight and Wrath's puppet are held. The same steps with motion on show the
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
		check("E1, %s: the bottom button's shine is %s, the candlelight %s" % [tag, "held" if reduce else "running", "held" if reduce else "running"],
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
		# the Sin pick: the next Sin with no slide, and Wrath's puppet held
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
			check("E1, Reduce Motion: Wrath's window shows its still, no puppet, nothing loaded (%s)" % h.SinLive.focused, art.puppet == null and art.live_hold and h.SinLive.focused == "")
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
		check("8 motion, %s: the roll %s; none raised (%d), every die's box unscaled, every face with its shadow (%d of %d moving, %d flares)" % [tag, "fades in place, no face moves, no flare" if reduce else "is cast: the faces form and settle in place, the first in its flare", risen, moving, faces.size(), flares],
			(moving == 0 and flares == 0 if reduce else moving == 3 and flares >= 1) and risen == 0 and boxes_one and shadows)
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
		check("8 motion, %s: the faces settle exactly at rest, %s; the roll's sound once, a sound and haptic for each die (%d, %d)" % [tag, "no flare at all" if reduce else "a flare for each die as it comes (%d at once part way)" % flares_mid, rolls, lands],
			faces_of.call().all(func(a): return a.at_rest()) and rolls == 1 and lands == 3 and fed.has(["die_land", h.LAND_BUZZ_MS]) and ((flares_mid == 0) if reduce else flares_mid >= 1))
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
		check("8 motion, %s: Feast's die %s where it was (x %.0f, its place %.0f) and forms nowhere (%d forms), nothing flies (%d)" % [tag, "fades out" if reduce else "burns away with embers and smoke", burn_x, hole_x, forms.size(), flying],
			burns.size() == 1 and absf(burn_x - hole_x) < 1.0 and (lit_burns == 0) == reduce and forms.is_empty() and flying == 0)
		await _game_wait(h.move_lands_at() - h.REFORM_AT - 0.05 + h.POT_REACT * 0.3)
		var squashed: bool = h.pot_chip.squash != Vector2.ONE or h.pot_chip.lit > 0.0 or h.pot_chip.has_meta("reacting")
		await _game_wait(h.POT_REACT + 0.3)
		check("8 motion, %s: the dish does not react to a die that leaves the game, and no die lands (%s)" % [tag, str(fed)], not squashed and not fed.has(["die_land", h.LAND_BUZZ_MS]))
		if not reduce:
			# Stage 11d1c: no die is bought on a Feast turn: the buy on a turn of its own, the same roll
			await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
			h.animate = true
			tap("ready")
			tap("roll")
			await _game_wait(2.0 * h.ANIM_DIE_STEP * 2.0 + h.ANIM_DIE + h.SCORE_COUNT + 0.3)
			pot_c = h.pot_chip.get_global_rect().get_center()
			tap("buy")
			await _game_wait(2 / 60.0)
			var out: Array = embers.call("burn")
			var out_at_pot: bool = out.size() == 1 and ((out[0].get_meta("box") as Rect2).position + out[0].core.get_center()).distance_to(pot_c) < 1.0
			check("8 motion, motion on: a bought die burns away at the pot (%s) and the dish dips (%s)" % [str(out_at_pot), str(h.pot_chip.squash)],
				out_at_pot and h.pot_chip.has_meta("reacting") and h.pot_chip.squash != Vector2.ONE)
		# Purgatory's hit: the table shakes (only the table) and comes back exactly; the hit is felt
		await screen([1, 2, 3,  4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.fed.connect(on_fed)
		h.animate = true
		h.reduce_motion = reduce
		tap("ready")
		fed.clear()
		tap("roll")
		await _game_wait(2.0 / 60.0)
		var home: Vector2 = h.table_node.position
		var seats_at: Vector2 = h.panels[1].tile.position
		var hit_at: float = maxf(0.3, h.reveal_at) + 3.0 * h.ANIM_PURG_STEP + 0.4
		# Stage 8b: the largest offset over every frame of the shake's window, not one sample (a single timer moment of a
		# 22 Hz shake can land near a zero crossing: it read 0.5 px once in 8i)
		var moved: float = 0.0
		var seat_still: bool = true
		for step in int(ceil((hit_at + h.SHAKE_S + 0.1) * 60.0)):
			await _game_step(1.0 / 60.0)   # the game's own clock (Stage 10a), not the machine's
			moved = maxf(moved, h.table_node.position.distance_to(home))
			seat_still = seat_still and h.panels[1].tile.position == seats_at
		_game_release()
		await _game_wait(0.3)
		check("8 motion, %s: Purgatory's hit %s (%.1f px off), the seats still, the table home after; the hit felt (%s)" % [tag, "does not shake the table" if reduce else "shakes the table", moved, str(fed.filter(func(x): return x[0] == "bust"))],
			(moved == 0.0 if reduce else moved > 0.5 * h.SHAKE_PT * h.pt_k) and seat_still and h.table_node.position == home and fed.has(["bust", h.BUST_BUZZ_MS]))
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
	check("8e/8f sound: the switch is off by default; off, a dice sound does not play and its haptic is still asked; the home screen's press plays all the same; on, the dice sound plays",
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
		h.reduce_motion = reduce
		tap("ready")
		tap("roll")
		# The count is a tween on the score label: step it on the game's own clock (_game_step), from the tap on, so a
		# slow frame on the machine cannot carry the count past the sample (it did on a wall-clock timer, 8b follow-up).
		var reveal: float = h.reveal_at
		await _game_step(reveal + 0.2 + h.SCORE_COUNT * 0.3)
		var mid: String = _score_text()
		var counting: bool = mid != "+100"
		var a_mid: float = h.text.modulate.a
		var l_mid: float = h.ledger_node.modulate.a
		await _game_step(h.SCORE_COUNT + 0.4)
		_game_release()
		var a_end: float = h.text.modulate.a
		var l_end: float = h.ledger_node.modulate.a
		if reduce:
			check("8e line, Reduce Motion: \"from N\" and the ledger are up while the +N still counts (%s, %.2f, %.2f)" % [mid, a_mid, l_mid], counting and a_mid == 1.0 and a_end == 1.0 and l_mid == 1.0 and l_end == 1.0)
		else:
			check("8e line, motion on: \"from N\" and the ledger wait while the +N counts (%s, %.2f, %.2f), then show (%.2f, %.2f)" % [mid, a_mid, l_mid, a_end, l_end], counting and a_mid == 0.0 and l_mid == 0.0 and a_end == 1.0 and l_end == 1.0)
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
		var closed: bool = absf(x_end - (x_before - slot)) < 1.0
		if reduce:
			check("8e Feast, Reduce Motion: the 2 holds its place while the die fades out (%.0f, %.0f, %.0f), then the row is closed in one step, no slide (%.0f, want %.0f)" % [x0, x_held, x_mid, x_end, x_before - slot],
				absf(x0 - x_before) < 1.0 and x_held == x0 and (x_mid == x0 or absf(x_mid - (x_before - slot)) < 1.0) and closed)
		else:
			check("8e Feast, motion on: the 2 holds its place while the die starts to burn (%.0f, %.0f), slides once it is half burned (%.0f), and ends where the closed row puts it (%.0f, want %.0f)" % [x0, x_held, x_mid, x_end, x_before - slot],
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
		check("8f roll, %s: %s (%s)" % [tag, "no particles, no flare" if reduce else "each die cast in its own flare, staying put, inside its rect, clear of the score, line and buttons", _watch_words(w)],
			w.forms == (0 if reduce else 5) and w.burns == 0 and w.moved < 0.5 and w.outside.is_empty() and w.over.is_empty() and w.lit == (0 if reduce else 5))
		await create_timer(h.SCORE_COUNT + 0.3).timeout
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
		await create_timer(h.SCORE_COUNT + 0.3).timeout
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
		await create_timer(h.reveal_at + 0.2).timeout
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
		check("8f Strike, %s: the lent die burns away in P2's row (%s) and forms in P1's dashed slot (%s), nothing flies (%s)" % [tag, str(burn_in_row), str(form_in_slot), _watch_words(w)],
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
		check("8f a rival's row, %s: its new die %s (%s)" % [tag, "fades in, no flare" if reduce else "is cast in a flare in that row (%s)" % str(in_row), _watch_words(w)],
			(w.forms == 0 if reduce else w.forms == 1 and in_row) and w.outside.is_empty() and w.over.is_empty())
	h.animate = false
	h.reduce_motion = false


func test_stage8g() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			# Stage 11d1c: no die is bought on a Feast turn, so the three-row case is a buy, then a Bite on Lust (830, 100
			# ahead of Gluttony's 730 after the buy: 20 + a fifth of 100 = 40): +140 from 630, TOTAL 770
			tap("roll")
			tap("buy")
			tap("bite")
			tap("target1")
			await frames()
			var parts := _ledger_parts()
			var dice_r: Rect2 = h.tray.get_global_rect()
			var pot_r: Rect2 = h.pot_chip.get_global_rect()
			var why: String = _ledger_clear([dice_r, pot_r, h.text.get_global_rect(), h.score_label.get_global_rect()])
			# Stage 8h ("Merge sooner, keep 8 pt"): every row where TOTAL keeps 8 pt above the dice (4 players), else Roll and
			# the buy merged into Earlier (2 and 3 players, where every row would bring it to 6)
			var full_ok: bool = ledger_text() == "Roll +150 Buy a die −50 Bite +40 TOTAL 770" and h.ledger_node.get_meta("form") == "full"
			var merged_ok: bool = ledger_text() == "Earlier +100 Bite +40 TOTAL 770" and h.ledger_node.get_meta("form") == "earlier"
			check("8g: %s at %d players, a buy then Bite: +140 from 630 (Stage 11a: the turn's total change), %s; every row or Earlier, adds up; clear of the dice, the pot, the score and \"from N\" (%s)" % [dev, n, ledger_text(), why],
				_score_text() == "+140" and h.text.text == "from 630" and (full_ok if n == 4 else merged_ok) and _ledger_adds() and why == "")
			# sizes and inks: rows and "from N" Garamond 20; TOTAL's word Cinzel Bold 16 in gold label ink, the total Cinzel
			# Bold 24 in warm bone; labels warm muted, amounts bone
			var k: float = h.pt_k
			var fs := func(l: Label) -> float:
				return l.get_theme_font_size("font_size") / k
			var ok: bool = absf(fs.call(h.text) - 20.0) < 0.5 and parts.word != null and absf(fs.call(parts.word) - 16.0) < 0.5 and absf(fs.call(parts.total) - 24.0) < 0.5
			for l in parts.labels:
				ok = ok and absf(fs.call(l) - 20.0) < 0.5 and l.get_theme_color("font_color") == h.MUTED
			for a in parts.amounts:
				ok = ok and absf(fs.call(a) - 20.0) < 0.5 and a.get_theme_color("font_color") == h.BONE and a.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT
			ok = ok and parts.word.get_theme_color("font_color") == Kit.ink("label") and parts.total.get_theme_color("font_color") == Kit.ink("score") and parts.rule != null
			# the amounts' right edges line up, and so do TOTAL's
			var right: float = parts.total.get_global_rect().end.x
			for a in parts.amounts:
				ok = ok and absf(a.get_global_rect().end.x - right) < 0.5
			check("8g: %s at %d players: sizes 20 / 16 / 24, inks muted / bone / gold / warm bone, figures right-aligned on one edge" % [dev, n], ok)
	TableScreen.fake_device = ""

	# the worst case, at 4 players on the iPhone: Slowed by Aura, a die bought, a Bite (Stage 11d1c: no buy on a Feast turn,
	# so Feast's row is the Bite's), then Wrath's Spark on the roll
	await table_at("iphone", 0, [6, 5, 4, 2, 1, 3, 6], ["gluttony", "wrath", "sloth", "pride"], func(): h.s.seats[0].lethargic = true)
	tap("roll")
	tap("buy")
	tap("bite")
	tap("target1")
	tap("spark_out")
	spark_pick(0)
	await frames()
	var why4: String = _ledger_clear([h.tray.get_global_rect(), h.pot_chip.get_global_rect(), h.text.get_global_rect()])
	check("8g worst case: iPhone, 4 players: %s (%s); Roll and the buy merged into Earlier (Stage 8h: four rows would bring TOTAL within 8 pt of the dice's row), the note dropped; adds up; clear (%s)" % [ledger_text(), h.ledger_node.get_meta("form"), why4],
		_ledger_parts().amounts.size() == 3 and ledger_text().begins_with("Earlier ") and ledger_text().contains("Spark") and h.ledger_node.get_meta("form") == "earlier" and _ledger_adds() and why4 == "")

	# shortened: in a column too short for every row the oldest merge into Earlier, the rows still add up; then TOTAL alone
	h.pt_on = true
	var saved: Rect2 = h.lay.t_ledger
	var keep: float = h.LEDGER_TOTAL_CLEAR - h.LEDGER_FOOT_GAP - h.LEDGER_TOTAL_INK_FOOT   # Stage 8h: TOTAL's 8 pt over the dice
	h.lay.t_ledger = Rect2(saved.position, Vector2(saved.size.x, h.LEDGER_ROW * 2 + 6.0 + 22.5 + keep))
	h._fill_ledger(0, false)
	var short_text: String = ledger_text()
	var short_form: String = h.ledger_node.get_meta("form")
	var short_adds := _ledger_adds()
	h.lay.t_ledger = Rect2(saved.position, Vector2(saved.size.x, 23.0 + keep))
	h._fill_ledger(0, false)
	var tot_form: String = h.ledger_node.get_meta("form")
	var tot_text: String = ledger_text()
	h.lay.t_ledger = saved
	h.pt_on = false
	check("8g short: two rows' room: %s (%s), adds up; one row's room: %s (%s)" % [short_text, short_form, tot_text, tot_form],
		short_form == "earlier" and short_text.begins_with("Earlier ") and short_adds and tot_form == "total" and tot_text == "TOTAL %d" % h.s.seats[0].points)

	# a choice card in the band: the ledger ends above it (shortened to fit) and never meets it
	for dev in TableScreen.SUPPORTED:
		for n in [2, 4]:
			await table_at(dev, 0, [6, 6, 5], ["wrath", "lust", "gluttony", "pride"].slice(0, n))
			tap("roll")
			tap("strike")
			tap("target1")
			await frames()
			var card: Control = h.btn.choose_points.get_parent().get_parent()
			var whyc: String = _ledger_clear([card.get_global_rect(), h.tray.get_global_rect(), h.pot_chip.get_global_rect()])
			check("8g card: %s at %d players, Strike's choice up: %s (%s), clear of the card (%s)" % [dev, n, ledger_text(), h.ledger_node.get_meta("form"), whyc],
				h.ledger_node.visible and ledger_text().ends_with("TOTAL 800") and whyc == "" and _ledger_adds())
	TableScreen.fake_device = ""

	# Purgatory: a sentence under the 0 and no ledger (version B; Stage 8h deleted version A and its switch)
	await table_at("iphone", 0, [1, 2, 3])
	tap("roll")
	await frames()
	check("8g Purgatory: 0, \"630, no score this turn\" at 20, no ledger (%s); no version A switch (%s)" % [h.text.text, str("purg_ledger" in h)],
		_score_text() == "0" and h.text.text == "630, no score this turn" and h.ledger_node == null and h.banner != null and not ("purg_ledger" in h))
	TableScreen.fake_device = ""

	# before the roll: no ledger, the total big, "3 dice ready" at 20
	await table_at("iphone", 0, [4, 5, 6])
	check("8g before the roll: 630 big, \"3 dice ready\" at 20, no ledger (%s)" % h.text.text, _score_text() == "630" and h.text.text == "3 dice ready" and h.ledger_node == null and absf(h.text.get_theme_font_size("font_size") / h.pt_k - 20.0) < 0.5)
	TableScreen.fake_device = ""


func test_stage8h() -> void:
	# the ledger: a buy then a Bite (Stage 11d1c: Feast then a buy is no longer a turn), and the worst case, on every
	# supported size at 2, 3 and 4 players
	var forms: Array = []
	var bad: Array = []
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			for worst in [false, true]:
				var need: Array = ["gluttony", "wrath", "sloth", "pride"] if worst and n >= 3 else ["gluttony", "wrath", "lust", "pride"]
				await table_at(dev, 0, [6, 5, 4, 2, 1, 3, 6] if worst else [4, 5, 6], need.slice(0, n), func(): if worst and n >= 3: h.s.seats[0].lethargic = true)
				tap("roll")
				tap("buy")
				tap("bite")
				tap("target1")
				if worst and n >= 3:
					tap("spark_out")
					spark_pick(0)
				elif worst and can_tap("spark_out"):
					# Stage 11d1: at 2 players Spark of Rage is only on Wrath's own turn: no button on another's
					bad.append("%s/2w: Wrath's Spark offered on Gluttony's turn at 2 players" % dev)
				await frames()
				var clear := _total_clear()
				var why := _ledger_clear([h.tray.get_global_rect(), h.pot_chip.get_global_rect(), h.text.get_global_rect()])
				forms.append("%s/%d%s %s %.1f" % [dev, n, "w" if worst else "", h.ledger_node.get_meta("form"), clear])
				if clear < h.LEDGER_TOTAL_CLEAR - 0.01 or not _ledger_adds() or why != "":
					bad.append("%s/%d%s: %.1f pt, %s" % [dev, n, "w" if worst else "", clear, why])
				# not shortened more than the room needs: one row more (or the note back) would come within 8 pt
				if h.ledger_node.get_meta("form") == "earlier":
					var lg: Dictionary = h.ledger(0)
					var shown: int = _ledger_parts().amounts.size()
					var room: float = h.ledger_node.get_meta("room")
					var total_h: float = h._tight(h.cinzel_bold, h.fpx(h.LEDGER_TOTAL_PT), 0.2, 0.25).get_height(h.fpx(h.LEDGER_TOTAL_PT)) / h.pt_k
					var rule_h: float = h.LEDGER_RULE[0] + h.LEDGER_RULE[1] + h.LEDGER_RULE[2]
					if shown < lg.rows.size() and (shown + 1) * h.LEDGER_ROW + rule_h + total_h <= room:
						bad.append("%s/%d%s merged more than it had to" % [dev, n, "w" if worst else ""])
	TableScreen.fake_device = ""
	check("8h ledger: TOTAL's ink at least 8 pt above the dice, the rows adding up, clear of the dice, pot and \"from N\", merged no more than needed (%s; %s)" % [" | ".join(forms), "; ".join(bad)], bad.is_empty())
	# a choice card up: TOTAL alone on every size
	var cards: Array = []
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [6, 6, 5], ["wrath", "lust", "gluttony", "pride"].slice(0, n))
			tap("roll")
			tap("strike")
			tap("target1")
			await frames()
			var parts := _ledger_parts()
			if h.ledger_node.get_meta("form") not in ["total", "none"] or not parts.amounts.is_empty() or parts.rule != null:
				cards.append("%s/%d: %s" % [dev, n, ledger_text()])
	TableScreen.fake_device = ""
	check("8h card: TOTAL alone while Strike's choice is up, every size and table (%s)" % "; ".join(cards), cards.is_empty())

	# the embers' stronger values (Ben's card "Stronger"), still kept clear of the score, the ledger and every button
	await screen([6, 4, 2,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	var stronger: bool = h.EMBER_COUNT > 9 and h.SMOKE_PUFFS > 4 and h.FLARE_SIZE > 1.3 and h.FLARE_GLOW > 0.5 and h.SMOKE_RISE > 0.55 and h.EMBER_SPREAD > 0.45
	check("8h embers: stronger than Stage 8f's (%d embers, %d puffs, flare %.2f, glow %.2f, rise %.2f, spread %.2f)" % [h.EMBER_COUNT, h.SMOKE_PUFFS, h.FLARE_SIZE, h.FLARE_GLOW, h.SMOKE_RISE, h.EMBER_SPREAD], stronger)

	# the pot: Feast's die forms in the dish at POT_DIE of its width, under "POT n", which keeps its size and place; a
	# die bought burns away there the same way; the dish's squash is drawn
	await screen([6, 4, 5, 5, 6,  1, 1, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].dice = 5
	h._refresh()
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.SCORE_COUNT + 0.3)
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
	check("8h pot, Feast: no die forms in the dish (%d) or on the effects layer (%d), the number and the dish's node unmoved, unscaled (%s), POT %d (%s); %s" % [pf.size(), in_fx, str(still_label), h.s.supply, h.pot_label.text, _watch_words(w)],
		pf.is_empty() and in_fx == 0 and still_label and h.pot_label.text == "POT %d" % h.s.supply and w.moved < 0.5 and w.outside.is_empty())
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
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.SCORE_COUNT + 0.3)
	dish = h.pot_chip.get_global_rect()
	tap("buy")
	await _game_wait(2.0 / 60.0)
	var pb: Array = h.pot_chip.get_children().filter(func(c): return c.get_meta("ember", "") == "burn")
	check("8h pot, a die bought: it burns away in the dish, under POT n, at the dish's size (%d, %s)" % [pb.size(), str(pb[0].core.size.x if pb.size() == 1 else 0.0)],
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
		await _game_wait(h.reveal_at + 0.2)
		tap("strike")
		tap("target1")
		tap("choose_die")
		await _game_wait(2.0 / 60.0)
		var burns: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "burn")
		await _game_wait(h.REFORM_AT + 0.03)
		var lforms: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "form")
		var blank: bool = burns.size() == 1 and burns[0].blank and lforms.size() == 1 and lforms[0].blank
		check("8h Strike's loan, %s: the lent die burns away and forms blank (%d burns, %d forms, %s)" % ["Reduce Motion" if reduce else "motion on", burns.size(), lforms.size(), str(blank)], blank)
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
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.SCORE_COUNT + 0.3)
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
	await _game_wait(2.0 * h.ANIM_DIE_STEP * 4.0 + h.ANIM_DIE + h.SCORE_COUNT + 0.3)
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
		await _game_wait(h.reveal_at + 0.2)
		var row: Control = h.panels[target].roll
		var dice: Array = row.get_children().filter(func(c): return c.has_meta("face"))
		var last: Rect2 = dice[-1].get_global_rect()
		tap("strike")
		tap("target%d" % target)
		tap("choose_die")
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
			check("8i lender, %d players, seat %d: the burn beside its last die (x %.0f, the die ends %.0f), on screen, clear of every other seat's dice (%s)" % [n, target, at.position.x, last.end.x, str(not others)],
				burns.size() == 1 and at.position.x >= last.end.x - 0.5 and h.get_global_rect().encloses(at) and not others)
		else:
			check("8i lender, %d players, seat %d: no room beside, the burn on its last die as before (%s, %s), clear of the other seats' dice (%s)" % [n, target, str(at), str(last), str(not others)],
				burns.size() == 1 and at.get_center().distance_to(last.get_center()) < 1.5 and not others)
		await _game_wait(h.ANIM_DIE + 0.2)
	h.animate = false
	TableScreen.fake_device = ""


func test_stage8b() -> void:
	# --- the fall
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var m: Control = h.master_rise
	check("8b fall: he is on the table for the fall, first on the felt, not yet out of the dark (%s, rise %.2f)" % [str(m.get_meta("kind", "") if m != null else "none"), m.rise if m != null else -1.0],
		m != null and m.get_meta("kind", "") == "fall" and m.rise == 0.0 and m.get_parent() == h.table_node and m.get_index() < h.score_label.get_index() and m.get_index() < h.banner.get_index())
	# his rect: on the floor MASTER_GAP_PT above the dice, his drawn columns over the dish under its foot
	var r: Rect2 = h._master_rect()
	var gap: float = h.MASTER_GAP_PT
	var pot: Rect2 = h.lay.t_pot.grow(gap)
	var tops: PackedFloat32Array = m.tops()
	var bw: float = float(m.BUST.get_width())
	var hi := 1.0
	for c in range(clampi(int((pot.position.x - r.position.x) / r.size.x * bw), 0, int(bw) - 1), clampi(int(ceil((pot.end.x - r.position.x) / r.size.x * bw)), 0, int(bw) - 1) + 1):
		hi = minf(hi, tops[c])
	check("8b his rect: standing %.1f pt above the dice's row, his drawn shape %.1f pt under the dish's foot (gap %.0f), at most MASTER_W of the felt (%.0f of %.0f)" % [h.lay.t_dice.position.y - r.end.y, r.position.y + hi * r.size.y - pot.end.y + gap, gap, r.size.x, h.lay.t_dice.size.x],
		absf(h.lay.t_dice.position.y - r.end.y - gap) < 0.01 and r.position.y + hi * r.size.y >= pot.end.y - 0.01 and r.size.x <= h.lay.t_dice.size.x * h.MASTER_W + 0.01 and r.position.y >= h.lay.t_pot.position.y)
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
	check("8b his light %.2f and his eyes Wrath's ember red %s (Ben's cards after 8b, \"1.0 (Rec.)\" and \"Ember red (Rec.)\")" % [m.light, str(m.eye_col)],
		m.light == h.MASTER_LIGHT and h.MASTER_LIGHT == 1.0 and m.eye_col == h.MASTER_EYE_COL and m.eye_col.r > 0.8 and m.eye_col.g < 0.3)
	var words_ok := true
	for q in up:
		if q.score > 0.01 or q.line > 0.01:
			words_ok = false
	var banner_ok := smp.filter(func(q): return q.rise >= 0.999 and q.laugh > 0.5 and q.banner >= 0.99).size() > 0
	check("8b the header fades while he is up (the big number and the line at %.2f / %.2f at most), back at the end (%.2f, %.2f), PURGATORY in front at full (%s)" % [up.map(func(q): return q.score).max() if not up.is_empty() else -1.0, up.map(func(q): return q.line).max() if not up.is_empty() else -1.0, smp[-1].score, smp[-1].line, str(banner_ok)],
		words_ok and smp[-1].score == 1.0 and smp[-1].line == 1.0 and banner_ok and not m.hides.has(h.banner))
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
	check("8b watch: before the escape roll he comes up and stays (%s, rise %.2f), the header faded (%.2f)" % [str(m.get_meta("kind", "") if m != null else "none"), smp[-1].rise if not smp.is_empty() else -1.0, smp[-1].score if not smp.is_empty() else -1.0],
		m != null and m.get_meta("kind", "") == "watch" and smp[-1].rise >= 0.999 and smp[-1].score < 0.01)
	tap("roll")
	m = h.master_rise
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
	var freeing: Array = h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips") is TableScreen._Face and c.get_meta("pips").face == 2)
	var landed_carved: bool = freeing.size() == 1 and freeing[0].get_meta("pips").carved == 1.0
	held = h.own_win.get_meta("held") if h.own_win.has_meta("held") else null
	var held_from: float = held.modulate.a if held != null else -1.0
	smp = await _sample_master(m, h.reveal_at + h.MASTER_FLINCH_IN + 0.1 + h.MASTER_SINK_S + 3 * h.ANIM_PURG_STEP + 0.5)
	check("8b release: the 2 lands carved (%s) and turns back (%.2f), he starts (flinch %.2f at most) and recedes (rise %.2f), his look leaves the window (%.2f to %.2f), no laugh" % [str(landed_carved), freeing[0].get_meta("pips").carved if freeing.size() == 1 else -1.0, smp.map(func(q): return q.flinch).max(), smp[-1].rise, held_from, held.modulate.a if held != null else -1.0],
		m != null and m.get_meta("kind", "") == "free" and landed_carved and freeing[0].get_meta("pips").carved == 0.0 and smp.map(func(q): return q.flinch).max() > 0.5
		and smp[-1].rise == 0.0 and held_from == 1.0 and held.modulate.a == 0.0 and smp.map(func(q): return q.laugh).max() == 0.0)

	# --- Reduce motion, from the Menu's switch: saved, read back, and every move held (he only fades; the words stay)
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h._refresh()
	tap("menu")
	tap("menu_motion")
	var cf := ConfigFile.new()
	var saved: bool = cf.load(TableScreen.settings_path) == OK and bool(cf.get_value("motion", "reduce", false))
	check("8b the Menu's Reduce motion switch: on, saved (%s), the motion held (%s), the button says so (%s)" % [str(saved), str(h.reduce_motion), h.btn.menu_motion.text if h.btn.has("menu_motion") else "-"],
		saved and h.reduce_motion and h.btn.has("menu_motion") and h.btn.menu_motion.text.ends_with("On"))
	tap("menu_close")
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
	check("8b a held player's low dice are his carved dice in their row on another's turn (%s)" % str(rival), rival)

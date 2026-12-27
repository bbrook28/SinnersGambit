## Table screen tests (part of what was tests/table_test.gd until Stage 11b; the helpers are in tests/table_base.gd):
## How to play, the Sin pick, the rules on screen (first turn, Purgatory, buying, the win, every ability, two players),
## the log, the layout and safe area, the room and the main menu, a whole match, every size.
## godot --headless --path . --script res://tests/table_core_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("table_core_test", [
		test_howto,
		test_picker,
		test_pick_after_rules,
		test_target_rows,
		test_fixes_030,
		test_first_turn,
		test_purgatory,
		test_buy,
		test_win,
		test_sin_card,
		test_abilities,
		test_two_players,
		test_log,
		test_display,
		test_layout.bind(2340),
		test_spread.bind(2340),
		test_safe,
		test_still.bind(2340),
		test_badges.bind(2340),
		test_armed_rows,
		test_transitions,
		test_free,
		test_menus,
		test_room,
		test_room_every_size,
		test_press,
		test_motion,
		test_master_pause,
		test_result_card,
		test_bought_die,
		test_notes,
		test_charm_targets,
		test_whole_match,
		test_frames_doc,
		test_layout_b,
		test_board_art,
		test_all_sizes,
	])


func test_howto() -> void:
	await screen([4, 5, 1], 1, true)
	check("a match opens on setup: 1, 2, 3 or 4 people with 4 chosen (a test’s screen: every seat a person), Deal them out and Pick Sins first, How to play on demand, Main menu, no Got it yet (%d taps: %s)" % [acts(), ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], h.howto.is_visible_in_tree() and can_tap("deal") and can_tap("pick")
		and can_tap("people1") and can_tap("people2") and can_tap("people3") and can_tap("people4") and h.btn.people4.has_meta("lit") and can_tap("setup_rules") and can_tap("sins_menu") and acts() == 7 and h.seats == 4 and not h.btn.has("got_it"))
	tap("setup_rules")
	check("How to play opens its own page from setup: the first rule, Next and Done (%s)" % h.rules_words.text, h.rules_page.visible and h.rules_words.text == h.HOWTO[0] and can_tap("rules_next") and can_tap("rules_done") and not can_tap("deal"))
	tap("rules_done")
	check("Done goes back to setup", can_tap("setup_rules") and can_tap("deal") and not h.rules_page.visible)
	var all := " ".join(h.HOWTO).replace("\u00a0", " ")   # 0.38.0d (D5): the card keeps number groups together with U+00A0
	check("the card is at most eight lines", h.HOWTO.size() <= 8)
	var facts := ["1000", "40, 50 or 60", "Purgatory", "roll at least one 1, 2 or 3", "50", "one die a turn", "not binding", "pass the phone", "Tap a Sin", "Use one ability a turn"]
	var missing := []
	for f in facts:
		if not all.contains(f):
			missing.append(f)
	check("the card covers the goal, the roll, Purgatory, buying, the Sins, promises and passing (missing: %s)" % ", ".join(missing), missing.is_empty())
	check("the card no longer speaks of the gifts that were cut", not all.contains("give points") and not all.contains("lend") and not all.contains("for someone"))
	await process_frame
	check("the card fits the screen (buttons end at %d of %d)" % [int(h.start_row.get_global_rect().end.y), int(h.get_global_rect().end.y)], h.start_row.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5)
	tap("deal")
	check("Deal them out shows the table: pass the phone to Player 1, with Player 1’s window (%s)" % shown(), not h.howto.visible and pass_to(1) and sin_of(0) == "Wrath" and acts() == 1)
	tap("ready")
	tap("menu")
	tap("menu_rules")
	check("How to play from the Menu: the rules page, the players and the Sins are fixed", h.rules_page.visible and can_tap("rules_done") and not can_tap("people2") and not can_tap("deal"))
	await frames()
	check("the rules page fits the screen (Done ends at %d of %d)" % [int(h.btn.rules_done.get_global_rect().end.y), int(h.get_global_rect().end.y)], h.btn.rules_done.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5)
	tap("rules_done")
	tap("menu_close")
	tap("roll")
	tap("menu")
	tap("menu_rules")
	tap("rules_done")
	tap("menu_close")
	check("the card can be read mid-turn and nothing changes", can_tap("pass") and can_tap("buy") and h.panels[0].points.text == "90")


## Sin picking (Ben, 2026-11-26): the phone goes round in seat order and each player taps a free Sin.
func test_picker() -> void:
	await screen([], 1, true, [])
	tap("pick")
	check("Pick Sins opens the picker for Player 1 (picker v2): one Sin, Wrath, the next arrow, Rules, Back and Take", h.pick_card.is_visible_in_tree() and h.pick_title.text == "PLAYER 1"
		and h.pick_sel == "wrath" and can_tap("pick_next") and not can_tap("pick_prev") and can_tap("pick_rules") and can_tap("pick_back") and can_tap("take") and acts() == 4)
	var art = h.pick_pages[0].get_child(0)
	check("the Sin’s window is its art", art.get("tex") != null and art.tex.resource_path.ends_with("wrath_window.png"))
	check("Rules shows its Sin card, the two abilities in the cards’ words, and Take names it (%s)" % entry("wrath"), entry("wrath") ==
		"Wrath Spark of Rage FREE %s Vengeful Strike COSTS 50 %s" % [h.Sins.card("spark").text, h.Sins.card("strike").text] and h.take_btn.get_meta("label").text == "TAKE WRATH" and can_tap("take"))
	await frames()
	var lp := layout_problems_in(h.pick_card)
	check("the picker fits the screen (Take ends at %d of %d; %s)" % [int(h.take_btn.get_global_rect().end.y), int(h.get_global_rect().end.y), "; ".join(lp.slice(0, 3))],
		h.take_btn.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5 and lp.is_empty())
	pick("lust")
	h._on_pick("lust")
	check("then Player 2 picks; Lust is taken: Take off, and says by whom", h.pick_title.text == "PLAYER 2" and not can_tap("take")
		and " ".join(_seen(h.pick_pages[2])).contains("TAKEN BY P1") and h.picks == ["lust"])
	h._on_take_sin()
	check("a taken Sin cannot be picked again", h.picks == ["lust"] and h.pick_title.text == "PLAYER 2")
	tap("pick_back")
	check("Back returns to the How to play card and drops the picks", not h.pick_card.visible and h.howto.is_visible_in_tree() and can_tap("pick") and can_tap("deal") and h.picks.is_empty())
	tap("pick")
	h._on_pick("lust")
	check("picking starts again with every Sin free", can_tap("take") and h.pick_title.text == "PLAYER 1")
	for sin in ["gluttony", "envy", "wrath"]:
		pick(sin)
	h._on_pick("wrath")
	var wrath_off: bool = not can_tap("take")
	h._on_pick("sloth")
	check("three picked: Player 4 chooses among the four left", h.pick_title.text == "PLAYER 4" and wrath_off and can_tap("take") and h.howto.visible)
	pick("sloth")
	var got := []
	for i in 4:
		got.append(str(h.s.seats[i].sin).capitalize())
	check("after the last pick the table opens with those Sins in seat order (%s)" % ", ".join(got), not h.pick_card.visible and not h.howto.visible and pass_to(1)
		and got == ["Gluttony", "Envy", "Wrath", "Sloth"] and h.s.seats[3].sin == "sloth" and h.s.seats[0].points == 0)
	tap("ready")
	check("and the match plays on with the picked Sins", can_tap("roll") and sin_of(0) == "Gluttony")
	# two players: two picks, and the cards in their two-player words
	await screen([], 1, true, [])
	set_seats(2)
	tap("pick")
	check("2 players: the picker shows the two-player cards", entry("lust").contains("The other player lends you one of their dice") and entry("gluttony").contains("Steal 20 from the other player"))
	pick("pride")
	pick("lust")
	check("2 players: two picks start the match", not h.pick_card.visible and h.s.seats.size() == 2 and h.s.seats[0].sin == "pride" and h.s.seats[1].sin == "lust" and can_tap("ready"))
	# Deal them out is still the random deal
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for seed_value in 12:
		await screen(null, seed_value, false, [])
		var mine := {}
		for p in h.s.seats:
			mine[p.sin] = true
			seen[p.sin] = true
		if mine.size() != 4:
			seen["bad"] = true
	check("Deal them out deals four different Sins at random (%d of 7 seen in 12 deals)" % seen.size(), not seen.has("bad") and seen.size() >= 6)


## 0.29.0 (Ben's bug): Pick Sins after How to play had been opened showed nothing and Deal them out dealt the Sins.
## The How to play card had been moved above the picker; the picker must be the top card, and four picks start the match.
func test_pick_after_rules() -> void:
	for path in ["main menu", "Menu"]:
		await screen([], 1, true)
		if path == "main menu":
			h.main_menu.visible = true
			h._refresh()
			tap("main_rules")
			tap("rules_done")
			tap("play")
		else:
			tap("deal")
			tap("menu")
			tap("menu_rules")
			tap("rules_done")
			tap("menu_close")
			h.to_sin_selection()
		tap("pick")
		var top: Control = null
		for c in h.get_children():
			if c is Control and c.visible:
				top = c
		check("Pick Sins after How to play (%s): the picker is the top card" % path, top == h.pick_card)
		for sin in ["greed", "gluttony", "envy", "pride"]:
			pick(sin)
		check("... four picks start the match with those Sins, seat by seat (%s)" % path,
			h.s.seats.map(func(q): return q.sin) == ["greed", "gluttony", "envy", "pride"] and h.picked and not h.picking and can_tap("ready"))


## 0.29.0, on the windows in 0.30.0: a target's window shows what firing does; one that cannot be picked is greyed with the
## reason under it; a player on 8 dice keeps every die inside the fixed space under the plate.
func test_target_rows() -> void:
	for tall in [2340]:
		await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"], tall)
		give(0, 400)
		give(1, 470)
		h.s.seats[1].dice = 8
		h.s.seats[1].last_roll = [6, 5, 4, 4, 3, 2, 1, 6]
		tap("ready")
		tap("roll")
		h.s.seats[0].last_target["bite"] = 2   # Voracious Bite: not the same target twice running
		tap("bite")
		await frames()
		var faces: Array = h.panels[1].roll.get_children()
		var zone: Rect2 = h.panels[1].roll.get_parent().get_global_rect()
		var inside := true
		for d in faces:
			inside = inside and zone.grow(1.0).encloses(d.get_global_rect())
		# Stage 11g (Ben's card after 11f, "2 dice + '+N' (Rec.)"): at 4 players the row shows 2 dice and "+6"
		var shown_d: int = faces.filter(func(c): return c.has_meta("face")).size()
		var tag: Array = faces.filter(func(c): return c.has_meta("more"))
		check("at %d: the 8-dice player is a target with the Bite’s outcome; their row shows the dice that fit and 8 dice (0.38.0c, audit row 22), inside the space under the plate (%s)" % [tall, words("target1")],
			can_tap("target1") and words("target1") == "You 0, P2\u00a0−20" and shown_d == h.rival_places(8, h.lay.cols[1].dice.size.x) and shown_d >= 1 and tag.size() == 1 and tag[0].get_meta("label").text == "8 dice" and inside)
		# Stage 12f: Bite's targets are tiles on its band card; a player it cannot reach has no tile, the reason on their strip
		check("at %d: the window that cannot be picked is greyed, no tile for it, the reason on its strip (%s)" % [tall, seat_text(2).replace("\n", " ")], not can_tap("target2") and not can_tap("pick2") and can_tap("pick1")
			and seat_text(2).replace("\n", " ").contains("Not twice in a row") and h.btn.sin2.get_meta("state") == "dimmed")
		var lp := layout_problems()
		check("at %d: nothing off screen or cut off with Bite armed (%s)" % [tall, "; ".join(lp.slice(0, 3))], lp.is_empty())


## 0.30.0 review fixes: Strike's choices inside the window, the same window sizes on every turn, real reasons on greyed
## rows, the loan tag inside the panel, and the pass page saying when a lent die went back.
func test_fixes_030() -> void:
	for tall in [2340]:
		TableScreen.fake_safe = tall == 2340
		# Strike: the two choices inside Player 2's window, 44 points or taller, 8 apart
		await screen([6, 6, 5], 1, false, ["wrath", "lust", "gluttony", "pride"], tall)
		give(0, 400)
		tap("ready")
		tap("roll")
		tap("strike")
		tap("target1")
		await frames()
		var table: Rect2 = h.table_node.get_global_rect()
		var a: Rect2 = h.btn.choose_points.get_global_rect()
		var b: Rect2 = h.btn.choose_die.get_global_rect()
		var k: float = h.pt_k
		var card: Control = h.btn.choose_points.get_parent().get_parent()
		var cr: Rect2 = card.get_global_rect()
		var clear := true
		for n in [h.pot_chip] + h.tray.get_children():
			if a.grow(-0.5).intersects(n.get_global_rect().grow(-0.5)) or b.grow(-0.5).intersects(n.get_global_rect().grow(-0.5)):
				clear = false
		# Stage 7e (Ben's card C3): the card sits in the band, so the score stays in view while it is up; since Stage 12g
		# the band is under the score bar, which stays in view over the card (the total's pill was hidden under it before)
		var score_r: Rect2 = Rect2()
		for c in h.table_node.find_children("*", "Label", true, false):
			if c.has_meta("score"):
				score_r = c.get_global_rect()
		check("at %d: Strike’s choices sit on a card in the table’s band in the chooser’s colour, clear of the pot, the dice and the score bar, which stay in view, each %.0f and %.0f points tall, %.0f apart" % [tall, a.size.y / k, b.size.y / k, (b.position.x - a.end.x) / k],
			table.grow(1.0).encloses(cr) and card.has_meta("table_card") and clear and h.total_box.is_visible_in_tree() and h.score_bar.is_visible_in_tree() and _score_text() != "" and not cr.intersects(score_r) and not cr.intersects(h.score_bar.get_global_rect())
			and a.size.y >= h.pt(44) - 1 and b.size.y >= h.pt(44) - 1 and b.position.x - a.end.x >= h.pt(8) - 1
			and h.btn.choose_points.get_meta("piece", "") == "inset_wood" and h.btn.choose_points.get_theme_stylebox("normal").rim_tone == h.SEAT_COLORS[1])
		check("at %d: Ben’s words (Stage 7f): Lose 50 with no second line, Lend a die over for P1’s next 2 turns (%s; %s), and the hint says what happened, not the choice (%s)" % [tall, words("choose_points"), words("choose_die"), h.title.text],
			words("choose_points") == "Lose 50" and words("choose_die") == "Lend a die · for P1’s next 2 turns" and h.title.text == "You used Vengeful Strike on Player 2." and not h.title.text.contains("turns"))
		var lp := layout_problems()
		check("at %d: nothing cut off with the choices up (%s)" % [tall, "; ".join(lp.slice(0, 3))], lp.is_empty())
		# the same window sizes whatever the dice count
		var sizes := []
		for n in [3, 5, 9]:
			await screen([], 1, false, ["wrath", "lust", "gluttony", "pride"], tall)
			h.s.seats[0].dice = n
			h.s.rng = Faces.new([6, 5, 4, 2, 1, 6, 5, 4, 2])
			tap("ready")
			tap("roll")
			await frames()
			sizes.append([h.pt_k, h.own_win.size, h.btn.sin1.size, h.table_node.size])
		check("at %d: the scale, the windows and the table are the same at 3, 5 and 9 dice (%s)" % [tall, str(sizes)], sizes[0] == sizes[1] and sizes[1] == sizes[2])
	TableScreen.fake_safe = false
	# Spark out of turn: only when usable, a slim bar clear of the plate; the pot on the pass page
	await screen([4, 4, 4,  6, 5, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	check("the pass page has no pot, round or Test notes (%s)" % shown(), not shown().contains("POT") and not shown().contains("ROUND") and not h.btn.has("notes"))
	tap("ready")
	check("before Player 2 rolls nobody shows a 5 or 6 but Player 1’s 4s: no Spark bar", not h.btn.has("spark_out"))
	tap("roll")
	await frames()
	var bar: Rect2 = h.btn.spark_out.get_global_rect()
	var plate: Rect2 = h.panels[0].plate.get_global_rect()
	check("Player 2 rolled a 6: Spark is a button in the strip under Wrath’s window, 44 points or taller, under the plate, off the art (bar starts %d, plate ends %d)" % [int(bar.position.y), int(plate.end.y)],
		can_tap("spark_out") and bar.size.y >= h.pt(44) - 1 and bar.position.y >= plate.end.y and h.panels[0].strip.get_global_rect().grow(1.0).encloses(bar) and not h.btn.sin0.get_global_rect().intersects(bar))
	# greyed rows give the real reason while an ability is armed
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("bite")
	# Stage 12f: Cancel is on the card; the bottom row is dimmed and off under it, Buy a die in its own place
	check("with Bite armed the other token is dimmed and says so; Cancel is on the card (%s / %s)" % [words("feast"), words("back")], words("feast") == "Feast · Bite is armed" and not can_tap("feast")
		and h.btn.feast.modulate.a < 0.5 and words("back") == "Cancel" and h.card_up and _on_card(h.btn.back) and h.token_row.get_child(2) == h.btn.buy and not can_tap("buy"))
	# a lent die: the tag inside the panel; when it goes back, the pass page says so and the lender's mark clears
	await screen([6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  6, 6, 6, 6], 1, false, ["wrath", "gluttony", "sloth", "pride"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_die")
	tap("pass")
	for i in 3:
		tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	tap("roll")
	await frames()
	var tagged: Array = h.tray.get_children().filter(func(d): return d.has_meta("loan"))
	var panel: Rect2 = h.panels[0].node.get_global_rect()
	var inside := true
	for d in tagged:
		for c in d.get_children():
			if c.has_meta("loan_tag"):
				inside = inside and panel.encloses(c.get_global_rect())
	check("the loan tag sits inside the panel (%d tagged)" % tagged.size(), tagged.size() == 1 and inside)
	tap("pass")
	for i in 3:
		tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	tap("roll")
	tap("pass")
	check("the die went back at the end of Wrath’s turn: the lender’s pass page says so (%s)" % shown(), shown().contains("Your die came back from P1") and h.s.loans.is_empty())   # Stage 10d2: the pass page's rows use the seat's tag, as mocked
	tap("ready")
	check("and Player 2 no longer shows a die out (%s)" % seat_text(1), not seat_text(1).contains("die out") and h.returned == "")


func test_first_turn() -> void:
	await screen([4, 5, 1,  6, 6, 6])
	check("it opens on: pass the phone to Player 1, Wrath, 0 points, and I’m Player 1 (%s)" % shown(), pass_to(1) and acts() == 1 and shown().contains("Wrath · 0 points") and h.btn.ready.text == "I’m Player 1")
	tap("ready")
	var ok := true
	for i in 4:
		ok = ok and h.panels[i].points.text == "0" and h.s.seats[i].dice == 3 and h.panels[i].points.is_visible_in_tree()
	check("all four players show 0 points; 3 dice each", ok)
	check("each player’s Sin is a window", sin_of(0) == "Wrath" and sin_of(3) == "Envy" and h.btn.sin1.get_meta("state") == "normal")
	check("the top bar shows the round, the goal and the pot; the log is in the Menu (%s)" % h.header.text, h.header.text == "ROUND 1 · FIRST TO 1000" and not h.btn.has("log") and can_tap("menu") and h.pot_label.text == "6")
	check("Player 1 is on the table: the points alone (Stage 11d2), three empty dice (%s)" % seat_text(0), seat_text(0).contains("0") and not seat_text(0).contains("dice ready") and _score_text() == "0"
		and h.panels[0].roll.get_child_count() == 3 and h.n_dice(0).is_empty())
	check("then one primary button, Roll 3 dice; Buy die says After roll; the hint says to roll (%s / %s)" % [h.title.text, words("buy")], can_tap("roll") and acts() == 1 and h.btn.roll.text == "Roll 3 dice"
		and words("buy") == "Buy a die · After your roll" and h.title.text == "Roll your dice." and words("strike").begins_with("Vengeful Strike · ") and not can_tap("strike"))
	check("the old explanations are gone from the page: no Supply line, no LEADING or TIER tags", not shown().contains("Supply") and not shown().contains("LEADING") and not shown().contains("TIER"))
	tap("roll")
	check("the roll: +90 as the big number, the total 90 under TOTAL (Stage 12g: the score bar, its › beside it), Roll +90 and TOTAL 90 in the ledger, and three dice (%s / %s)" % [gold(), ledger_text()], gold().contains("+90") and h.text.text == "90" and gold().contains("TOTAL 90 ›") and ledger_text() == "Roll +90 TOTAL 90" and h.panels[0].points.text == "90" and h.n_dice(0).size() == 3)
	# Stage 11d1: the 350 gate is gone; the table tests open the abilities in round 1 (rules_over), so Strike can be used
	check("after the roll: Buy die (50 points), Spark (No 5 or 6: Wrath’s own turn), Strike (-50, open), End turn (%s, %s, %s; %s)" % [words("buy"), words("spark"), words("strike"), h.title.text],
		can_tap("buy") and can_tap("pass") and can_tap("strike") and words("buy") == "Buy a die · −50, 4 dice next turn" and words("strike") == "Vengeful Strike · −50: they lose 50 or lend a die" and words("spark") == "Spark of Rage · No 5 or 6"
		and h.btn.pass.text == "End turn" and acts() == 3)
	tap("pass")
	check("passing asks for the phone to go to Player 2", pass_to(2))
	tap("ready")
	check("Player 1 is a rival now: window, plate with name and 90, the leader’s plate, and the three dice (%s)" % seat_text(0), (seat_text(0).contains("PLAYER 1") or seat_text(0).contains("P1")) and seat_text(0).contains("90")
		and h.panels[0].plate.get_meta("leader") and h.n_dice(0).size() == 3)
	tap("roll")
	check("Player 1’s last roll stays on screen after Player 2 rolls", h.n_dice(0).size() == 3 and h.panels[1].points.text == "180")


func test_purgatory() -> void:
	# P1 into Purgatory; P2-P4 score; P1 no low die: stays; P2-P4; P1 one low: out (0.26.0: one low die frees you)
	await screen([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 4, 5])
	h.s.cfg["last_die_every"] = 0   # the dice are scripted at 3 a player (tests/last_die_test.gd plays the last-place die)
	tap("ready")
	tap("roll")
	check("all dice 1-3: PURGATORY, the reason in the panel, the three low dice ringed red (%s / %s)" % [gold(), h.title.text], h.banner != null and h.banner.text == "PURGATORY" and gold().contains("THIS TURN 0 TOTAL 0") and not gold().contains("›") and h.text.get_theme_color("font_color") == Kit.ink("plate") and h.title.text == "You fell into Purgatory. Next turn, roll at least one 1,\u00a02\u00a0or\u00a03 to get out."
		and str(h.btn.sin0.get_meta("state")).ends_with("purgatory") and h.tray.get_children().filter(func(d): return d.has_meta("ringed")).size() == 3)
	check("in Purgatory the only button is End turn; the abilities say No abilities in Purgatory", can_tap("pass") and acts() == 1 and words("strike") == "Vengeful Strike · No abilities in Purgatory" and words("buy") == "Buy a die · No buying in Purgatory")
	tap("pass")
	for i in 3:
		tap("ready")
		tap("roll")
		tap("pass")
	check("the handover says they are in Purgatory", shown().contains("in Purgatory"))
	tap("ready")
	check("the roll screen says how to get out, and the button is Roll to escape", h.title.text == "Roll at least one 1,\u00a02\u00a0or\u00a03 to get out." and h.btn.roll.text == "Roll to escape")
	tap("roll")
	check("no low die: stays in, scores nothing, and says why (%s)" % gold(), h.title.text == "You’re still in Purgatory. Next turn, roll at least one 1,\u00a02\u00a0or\u00a03 to get out." and gold().contains("THIS TURN 0 TOTAL 0") and not gold().contains("›") and acts() == 1 and can_tap("pass"))
	tap("pass")
	tap("ready")
	check("Purgatory shows on other players’ turns: In Purgatory under the window, the plate dark red (%s)" % seat_text(0), seat_text(0).replace("\n", " ").contains("In Purgatory") and h.btn.sin0.get_meta("state") == "purgatory")
	tap("roll")
	tap("pass")
	for i in 2:
		tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	tap("roll")
	check("one low die: out of Purgatory, ringed gold, the roll scores, the abilities open (%s)" % gold(), ledger_text().contains("You rolled out of Purgatory.") and h.panels[0].points.text == "90" and h.tray.get_children().filter(func(d): return d.has_meta("ringed")).size() == 1 and not str(h.btn.sin0.get_meta("state")).ends_with("purgatory") and can_tap("buy"))


func test_buy() -> void:
	await screen([4, 5, 1,  1, 1, 5])
	tap("ready")
	tap("roll")
	tap("buy")
	check("Buy takes 50 points and adds a die, shown dashed: New next turn", h.panels[0].points.text == "40" and h.s.seats[0].dice == 4 and h.s.supply == 5
		and h.panels[0].roll.get_children().filter(func(c): return c.has_meta("ghost")).size() == 1)
	check("after one die the Buy button is off and says Bought this turn", not can_tap("buy") and words("buy") == "Buy a die · Bought this turn")
	# the buy undone as a whole (the die back in the pot too), so the row stays a state the rules can reach: a die held
	# after the roll with no bought mark, loan or take has no label (the table logs an error since NEXT TURN went)
	h.s.seats[0].bought = 0
	h.s.seats[0].dice -= 1
	h.s.supply += 1
	give(0, -h.s.seats[0].points)
	check("with 0 points the Buy button is off and says Need 50", h.panels[0].points.text == "0" and not can_tap("buy") and words("buy") == "Buy a die · Need 50")
	h.s.supply = 0
	give(0, 100 - h.s.seats[0].points)
	check("with an empty pot the Buy button is off and says so", not can_tap("buy") and words("buy") == "Buy a die · No dice left" and h.pot_label.text == "0")


func test_win() -> void:
	await screen([6, 1, 1,  4, 4, 4])
	h.s.seats[0].points = 940
	h._refresh()
	tap("ready")
	tap("roll")
	check("1000 is no win on the spot (0.25.0): the gold banner FINAL ROUND · YOU LEAD on the leader’s own turn (0.38.0d D18), and the turn goes on (%s / %s)" % [h.final_shown, h.title.text],
		h.s.winner == -1 and h.final_box.is_visible_in_tree() and h.final_beat.text == "YOU LEAD" and h.final_label.text.begins_with("FINAL") and h.title.text == "Final round: Strike is free." and h.title.get_parent().get_children().any(func(c): return c.has_meta("free_head") and c.text == "FREE ATTACKS") and can_tap("pass"))   # Stage 11d3: the free-attack hint as mocked (SC.free)
	h._refresh()
	check("Stage 10b4, quick win 3: the cost line is said once; the next redraw says the hint again (%s)" % h.title.text, h.title.text == "You hold the score to beat.")
	tap("pass")
	tap("ready")
	check("Player 2, a later seat on 0, needs 1001 to win (a tie is a draw since Stage 10b): You need 1001 more to win. (%s)" % h.title.text, h.title.text == "You need 1001 more to win." and h.panels[0].plate.get_meta("leader"))
	tap("roll")
	tap("pass")
	turns(1)
	check("FINAL ROUND stays up until the round ends", h.s.winner == -1 and pass_to(4))
	turns(1)
	check("the winner screen names the winner at the end of the round, the score once in the standings, and FINAL ROUND is gone (%s)" % h.title.text, h.title.text == "Player 1 wins" and seat_text(0).contains("1000")
		and not shown().contains("FINAL") and not shown().contains("POT") and not shown().contains("ROUND") and _seen(h.view_root).filter(func(w): return w == "1000").size() == 1)
	check("the winner screen offers Match log, Change Sins, Menu and Rematch (Restart match is in the Menu since Stage 10b4)", can_tap("log_win") and can_tap("end_rematch") and can_tap("end_sins") and can_tap("end_menu") and acts() == 4)
	tap("end_sins")
	check("a new match opens on the How to play card again, with the number of players, the Sins to choose, Main menu and the finished match’s log", can_tap("deal") and can_tap("pick") and can_tap("people2") and can_tap("sins_menu") and can_tap("last_log"))
	tap("deal")
	var fresh := true
	for i in 4:
		fresh = fresh and h.s.seats[i].points == 0 and h.s.seats[i].dice == 3 and h.s.seats[i].last_roll.is_empty()
	check("a new match: everyone at 0 with 3 dice and no roll, Player 1 to start", fresh and pass_to(1))
	# no win while in Purgatory
	await screen([1, 1, 1])
	h.s.seats[0].points = 1000
	h._refresh()
	tap("ready")
	tap("roll")
	check("1000 points and a roll into Purgatory: no winner, PURGATORY", h.s.winner == -1 and h.banner != null and h.banner.text == "PURGATORY" and can_tap("pass"))
	# every other seat needs one more than the leader (Stage 10b: a tie is a draw, whatever the seat)
	await screen([4, 4, 4])
	h.s.seats[2].points = 1040
	h.s.seats[1].points = 900
	h._refresh()
	tap("ready")
	check("Player 1, before the leader (Player 3 on 1040): You need 1041 more to win. (%s)" % h.title.text, h.title.text == "You need 1041 more to win." and h.final_beat.text == "BEAT 1040")
	tap("roll")
	tap("pass")
	tap("ready")
	check("Player 2 on 900, also before the leader: 141 more", h.title.text == "You need 141 more to win.")
	tap("roll")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("pass")
	tap("ready")
	var lead: int = h.s.seats[2].points
	check("Player 4, after the leader (now on %d), also needs one more than the leader: %d more" % [lead, lead + 1], h.title.text == "You need %d more to win." % (lead + 1) and h.need_to_win(3) == lead + 1)
	# a seat tied for the score to beat needs one more to win outright
	h.s.seats[3].points = lead
	h._refresh()
	check("Player 4 tied with the leader on %d: You need 1 more to win. (%s)" % [lead, h.title.text], h.title.text == "You need 1 more to win." and h.need_to_win(3) == 1 and h.need_to_win(2) == 1)


func test_sin_card() -> void:
	await screen([4, 4, 4])
	tap("ready")
	check("each player’s Sin is a button", can_tap("sin0") and can_tap("sin1") and can_tap("sin2") and can_tap("sin3"))
	tap("sin0")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	var card: String = h.sin_words
	check("tapping it shows the Sin’s two abilities and the cost (%s)" % card, h.sin_card.is_visible_in_tree() and card.contains("Wrath") and card.contains("Spark of Rage") and card.contains("Once a round, on any player’s turn, make a player reroll a 6, or a 5 if they have no 6.")
		and card.contains("Vengeful Strike") and card.contains("COSTS 50") and not card.contains("350") and not card.contains("Opens when") and card.contains("Free in the final round, or when you’re within 150 points of the leader."))
	check("with one button, Close", can_tap("close") and acts() == 1)
	tap("close")
	tap("sin3")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("another player’s Sin can be read too", h.sin_words.contains("Envy") and h.sin_words.contains("Jealous Grasp") and h.sin_words.contains("COSTS 20"))
	tap("close")
	check("Close shows the table again", not h.sin_card.visible and can_tap("roll"))
	var texts_ok := true
	for sin in h.Sins.INFO:
		for tier in ["t1", "t2"]:
			texts_ok = texts_ok and h.Sins.INFO[sin][tier].text.length() > 20
	check("all seven Sins have both cards", h.Sins.INFO.size() == 7 and texts_ok)


func test_abilities() -> void:
	# Spark of Rage, out of turn, from the button under Wrath's window
	await screen([4, 4, 4,  6, 5, 1,  2])
	tap("ready")
	tap("roll")
	check("Wrath’s own turn with no 5 or 6 on the table: Spark is off and says No 5 or 6", not can_tap("spark") and words("spark") == "Spark of Rage · No 5 or 6")
	tap("pass")
	tap("ready")
	check("before Player 2 rolls, with no 5 or 6 shown, Wrath’s Spark is not on the window", not h.btn.has("spark_out"))
	tap("roll")
	# Stage 10d: Player 2 is Wrath's one target, so the button names the die and Sparks it at once
	check("a roll with a 5 or 6: Wrath’s Spark is on Wrath’s window, naming the die (%s)" % words("spark_out"), can_tap("spark_out") and words("spark_out") == "Spark the 6")
	tap("spark_out")
	check("one line says who did what to whom", h.event.contains("Player 1 (Wrath) used Spark of Rage on Player 2") and h.event.contains("came up 2") and h.event.contains("Player 2 lost 70"))
	check("the points and the roll changed, the change on Player 2’s window, and Player 2 plays on (%s)" % str(h.flash), h.panels[1].points.text == "40" and can_tap("pass")
		and h.flash.get(1, "").begins_with("−70") and h.last_result.begins_with("Player 1 rerolled your 6 and it came up "))   # 0.38.0c: "your" for the turn player
	check("once a round: the button is gone", not h.btn.has("spark_out"))
	tap("menu")
	tap("menu_rules")
	tap("rules_done")
	tap("menu_close")
	check("the line stays while nothing is done", h.event.contains("Spark of Rage"))
	give(1, 100 - h.s.seats[1].points)   # a die costs 50 (0.29.0): enough to buy one
	tap("buy")
	check("and goes at the next action", h.event == "")
	await screen([4, 4, 4,  4, 3, 1,  6, 5, 1])
	turns(1)
	tap("ready")
	tap("roll")
	check("a roll of 4, 3, 1: Wrath’s Spark says No 5 or 6", not can_tap("spark_out"))
	tap("pass")
	turns(2)
	tap("ready")
	tap("roll")
	check("on Wrath’s own turn, with Player 3 showing 6, 5, 1, Spark is a row that says what it does", can_tap("spark") and words("spark") == "Spark of Rage · They reroll their 6")

	# Hubris, before the roll
	await screen([6, 1, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.seats[3].last_score = 50   # the player before scored 50 (Stage 11d2: no first-roll bar any more)
	tap("ready")
	check("Pride’s Hubris row shows the bar and the odds before the roll (%s)" % words("hubris"), can_tap("hubris") and words("hubris") == "Hubris · Beat 50: about 63%, +80 or 0" and h.title.text == "Roll your dice.")
	tap("hubris")
	# Stage 12f: Roll with Hubris and Cancel are on the Hubris card; the armed token is under it, off
	check("armed: the card’s button rolls with it and shows the odds; Cancel on the card, the armed token under it (%s)" % words("roll"), words("roll") == "Roll with Hubris · Beat 50: about 63%. Win: +80. Lose: 0."
		and words("hubris") == "Hubris · Armed" and words("back") == "Cancel" and not can_tap("hubris") and can_tap("roll") and _on_card(h.btn.roll) and _on_card(h.btn.back) and h.s.seats[0].hubris == false
		and h.title.text == "Beat 50 and your roll scores 80 more. If you don’t, it scores 0.")
	tap("back")
	check("Cancel: nothing declared, the plain Roll is back", h.act.is_empty() and h.btn.roll.text == "Roll 3 dice" and h.log.entries.is_empty())
	tap("hubris")
	tap("roll")
	check("Roll with Hubris declares it as the dice are rolled; 60 beats 50: +140, its bonus a note under the Roll row, incl. Hubris +80 (Stage 8g) (%s)" % ledger_text(), gold().contains("+140") and ledger_text().begins_with("Roll +140 Hubris won, so the roll scores 80 more. ") and h.panels[0].points.text == "140"
		and h.log.lines()[0].contains("called Hubris"))
	check("no Hubris words still say the score doubles", not (h.event + shown() + h.Sins.card("hubris").text).contains("doubl"))

	# Green-Eyed Glance, before the roll
	await screen([6, 1, 1,  1, 2, 3], 1, false, ["wrath", "envy", "gluttony", "pride"])
	turns(1)
	tap("ready")
	check("the Glance row says which die it takes, one pip less (%s)" % words("glance"), words("glance") == "Green-Eyed Glance · Copy Player 1’s 6 as a 5")
	tap("glance")
	check("armed: Roll with Glance, and the die it copies (%s)" % words("roll"), words("roll") == "Roll with Glance · One die shows 5, from Player 1’s 6." and words("glance").begins_with("Green-Eyed Glance") and not words("glance").contains("Cancel") and words("back") == "Cancel")
	tap("roll")
	check("1, 2 and the 6 copied as a 5: 50, not Purgatory, and still three dice; incl. copied 5 under the Roll row (%s)" % ledger_text(), h.panels[1].points.text == "50" and h.n_dice(1).size() == 3 and can_tap("pass") and ledger_text().begins_with("Roll +50 Glance copied the 5 in this roll. "))
	check("the match log has the use: who was copied and the face it shows (%s)" % " | ".join(h.log.lines().slice(-2)), h.log.lines().slice(-2) == [
		"R1 Player 2 (Envy): used Green-Eyed Glance. One die in the next roll will be a 5, copied from Player 1. [+0, total 0]",
		"R1 Player 2 (Envy): rolled 1, 2, 5, scored 50, Glance +50 [+50, total 50]"])
	tap("pass")
	turns(3)
	tap("ready")
	# Stage 10c (Ben, 2026-12-08, card "Glance with no rest (Rec.)"): no rest
	check("on Envy’s next turn Glance is open again, no Next turn (%s)" % words("glance"), can_tap("glance") and not words("glance").contains("Next turn") and h.btn.roll.text == "Roll 3 dice")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("Envy’s card has the new words, with no rest (%s)" % h.sin_words, h.sin_words.contains("copies the highest die another player shows") and not h.sin_words.contains("two turns running") and not h.sin_words.contains("temporary"))
	tap("close")

	# Whisper of Desire, before scoring: a free swap on a roll that would not fall (1, 2, 4: two of three low)
	await screen([6, 5, 1,  1, 2, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	check("Lust’s roll stops before scoring: swap, or score it as it is (%s)" % h.title.text, h.title.text == "Swap a die before scoring, or score the roll." and can_tap("whisper") and can_tap("settle")
		and h.btn.settle.text == "Score the roll" and h.panels[1].points.text == "0" and _score_text() == "0")
	tap("whisper")
	check("Whisper asks only whose die: the windows of players who have rolled, each badge the swap it makes (%s)" % words("target0"), can_tap("target0") and not h.btn.has("target2")
		and words("target0") == "+60: your 1 for 6" and row_words(0) == "Swaps your 1 for their 6: +60" and row_words(2) == "No roll yet")
	tap("target0")
	check("swapped, then scored: 100 and no Purgatory, nothing paid", h.panels[1].points.text == "100" and h.event.contains("swapped a 1 for their 6") and not h.event.contains("cost") and can_tap("pass") and h.title.text.contains("You swapped your 1 for Player 1’s 6 and gained "))

	# Whisper of Desire on a roll that would fall (1, 2, 3): any swap costs 50 (Stage 11d1), refused under 50
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	check("a falling roll and 0 points: Whisper is off and says Need 50; the roll can be scored (%s)" % words("whisper"), not can_tap("whisper") and words("whisper") == "Whisper of Desire · Need 50" and can_tap("settle"))
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 100)
	tap("ready")
	tap("roll")
	check("with 100 points the row says the swap costs 50 (%s)" % words("whisper"), can_tap("whisper") and words("whisper") == "Whisper of Desire · −50: your lowest for a higher die")
	tap("whisper")
	check("armed on a falling roll: the badge and the row say -50, the hint says it costs 50 (%s / %s)" % [words("target0"), h.title.text], can_tap("target0") and words("target0") == "−50: your 1 for 6" and row_words(0) == "Swaps your 1 for their 6: −50"
		and h.title.text == "Tap a player to swap dice. It costs 50 because your roll would fall into Purgatory.")
	tap("target0")
	check("swapped and saved: 6, 2, 3 scores 60, 50 paid: 110, no Purgatory (%s / %s)" % [h.panels[1].points.text, h.event], h.panels[1].points.text == "110" and not h.s.seats[1].purgatory
		and h.event.contains("swapped a 1 for their 6. It cost 50, on a roll that would fall.") and can_tap("pass"))
	check("the swap’s -50 is its own step in the ledger, under the roll’s own score (%s)" % ledger_text(), ledger_text().begins_with("Roll +60") and ledger_text().contains("Whisper −50") and ledger_text().ends_with("TOTAL 110"))
	check("the log: the swap with its -50, then the roll counted from after it (%s)" % " | ".join(h.log.lines().slice(-2)), h.log.lines().slice(-2) == [
		"R1 Player 2 (Lust): used Whisper of Desire on Player 1: swapped a 1 for their 6. It cost 50, on a roll that would fall. [−50, total 50]",
		"R1 Player 2 (Lust): rolled 6, 2, 3, scored 60, Whisper +60 [+60, total 110]"])

	# Stage 11d2 (Ben's card "Warn, still allow (Rec.)"): on 4 dice showing 1, 1, 1, 2 one swap leaves three lows, so the
	# roll still falls; the badge warns, the swap is still allowed and still costs 50
	await screen([6, 5, 1,  1, 1, 1, 2], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 100)
	h.s.seats[1].dice = 4
	tap("ready")
	tap("roll")
	tap("whisper")
	check("a swap that won’t save the roll: its badge says -50, still falls (%s / %s)" % [words("target0"), row_words(0)], can_tap("target0") and words("target0") == "−50, still falls" and row_words(0) == "Costs 50, still falls")
	tap("target0")
	check("still allowed: 50 paid and the roll falls (%s, Purgatory %s)" % [h.panels[1].points.text, str(h.s.seats[1].purgatory)], h.panels[1].points.text == "50" and h.s.seats[1].purgatory)

	# Whisper of Desire cannot be what takes Lust to 1000: Player 1 shows 6, 5, 1; Lust on 900 rolls 4, 1, 1
	await screen([6, 5, 1,  4, 1, 1], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 900)
	tap("ready")
	tap("roll")
	tap("whisper")
	check("the 6 would make 1000, so the swap offered is a 1 for the 5 (%s)" % words("target0"), can_tap("target0") and h.Rules.whisper_best(h.s, 1, 0) == [1, 1] and words("target0") == "+50: your 1 for 5")
	tap("target0")
	check("swapped for the 5: 990 and no winner", h.panels[1].points.text == "990" and h.s.winner == -1 and can_tap("pass"))
	check("the match log says which swap was refused, before the swap and the roll (%s)" % " | ".join(h.log.lines().slice(-3)), h.log.lines().slice(-3) == [
		"R1 Player 2 (Lust): Whisper of Desire refused: a 1 for a 6. A swap can’t take you to 1000. [+0, total 900]",
		"R1 Player 2 (Lust): used Whisper of Desire on Player 1: swapped a 1 for their 5. [+0, total 900]",
		"R1 Player 2 (Lust): rolled 4, 5, 1, scored 90, Whisper +50 [+90, total 990]"])
	await screen([6, 5, 1,  4, 2, 1], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 940)
	tap("ready")
	tap("roll")
	tap("whisper")
	check("the 2 and the 1 would reach 1000 with any higher die, and the 4 for the 6 too: the swap offered is the 4 for the 5", can_tap("target0") and h.Rules.whisper_best(h.s, 1, 0) == [0, 1])
	tap("back")
	tap("settle")
	check("scored as it is, the log still says what was refused (%s)" % h.log.lines()[-2], h.log.lines()[-2] ==
		"R1 Player 2 (Lust): Whisper of Desire refused: a 4 for a 6; a 2 for a 6 or 5; a 1 for a 6 or 5. A swap can’t take you to 1000. [+0, total 940]")
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 990)
	tap("ready")
	tap("roll")
	check("when every swap would reach 1000 the Whisper button is off and says To 1000, and the roll can be scored (%s)" % words("whisper"), not can_tap("whisper") and words("whisper") == "Whisper of Desire · To 1000" and can_tap("settle"))
	tap("settle")
	check("scored as it is: Purgatory, and the log says the swaps were refused", h.banner != null and h.log.lines()[-2] ==
		"R1 Player 2 (Lust): Whisper of Desire refused: a 1 for a 6 or 5; a 2 for a 6 or 5; a 3 for a 6 or 5. A swap can’t take you to 1000. [+0, total 990]")

	# Feast, then Jealous Grasp copying it
	await screen([6, 4, 1,  5, 4, 1], 1, false, ["gluttony", "envy", "wrath", "pride"])
	tap("ready")
	tap("roll")
	check("the Feast row says what it does: the lowest scoring die, the 4, goes (%s)" % words("feast"), words("feast") == "Feast · +70, your 4 leaves the game")
	tap("feast")
	check("armed: the bottom button confirms Feast with what it does, the row says Armed, and a Cancel beside it (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Lose the 4, +70" and words("feast") == "Feast · Armed" and h.title.text == "Give up your 4 and gain 70." and can_tap("back") and not can_tap("pass"))
	tap("confirm")
	check("Feast is used for this turn: its row says used this turn", not can_tap("feast") and words("feast") == "Feast · Used this turn")
	check("the 4 left the game for 70: not in the pot (%s)" % h.event, h.panels[0].points.text == "170" and h.s.seats[0].dice == 2 and h.s.seats[0].last_roll == [6, 1] and h.event.contains("a 4 left the game for 70 points") and h.s.supply == 6 and h.s.gone == 1 and h.pot_label.text == "6")
	check("Stage 11d1c: after the Feast the Buy token is off and says why (%s / %s)" % [words("buy"), str(h.btn.buy.get_meta("detail", ""))], not can_tap("buy") and words("buy") == "Buy a die · Not on a Feast turn"
		and h.btn.buy.get_meta("detail", "") == "Buy a die: You can’t buy a die on a turn you Feast.")
	tap("pass")
	give(1, 400)
	tap("ready")
	tap("roll")
	check("at 400 Envy’s Tier 2 is open: Grasp says its cost and what it copies (%s)" % words("grasp"), can_tap("grasp") and words("grasp") == "Jealous Grasp · −20: copy Feast")
	tap("grasp")
	check("one thing to copy: Grasp arms the copied Feast at once; the bottom button confirms it (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Lose the 4, +50 after Grasp" and words("grasp") == "Jealous Grasp · Armed")
	tap("confirm")
	check("Envy paid 20, a 4 left the game and Envy gained 70", h.panels[1].points.text == str(400 + 90 + 70 - 20) and h.event.contains("Jealous Grasp") and h.event.contains("Feast") and h.s.gone == 2 and h.s.supply == 6)
	await screen([6, 4, 1], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	check("on Gluttony’s next turn Feast is off and says Next turn", h.s.seats[0].dice == 2 and not can_tap("feast") and words("feast") == "Feast · Next turn")
	tap("buy")   # no Feast this turn: a die may be bought (Stage 11d1c), so Gluttony is on 3 dice again
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	check("and on the turn after that it can be used again", can_tap("feast"))
	tap("sin0")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("Gluttony’s card has the new words", h.sin_words.contains("gain 70") and h.sin_words.contains("You can’t buy a die that turn") and h.sin_words.contains("leaves the game") and h.sin_words.contains("you can’t Feast two turns in a row") and not h.sin_words.contains("gain 150") and h.sin_words.contains("Voracious Bite") and h.sin_words.contains("Free in the final round"))
	tap("close")

	# Voracious Bite: pick the target
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	give(1, 100)
	tap("ready")
	tap("roll")
	tap("bite")
	check("armed: every other window is a target with what the Bite does there; the row says Cancel; the turn waits (%s)" % words("target1"), can_tap("target1") and can_tap("target2") and can_tap("target3")
		and not h.btn.has("target0") and can_tap("back") and words("bite") == "Voracious Bite · Armed" and words("target1") == "You 0, P2\u00a0−20"
		and h.title.text == "Tap a player to steal 20, plus a fifth of their lead (50\u00a0at\u00a0most)." and not h.btn.has("pass"))
	tap("target1")
	check("Voracious Bite: 20 paid, 20 stolen", h.panels[0].points.text == "520" and h.panels[1].points.text == "80" and h.event.contains("used Voracious Bite on Player 2: stole 20"))
	check("once a turn: the row says used this turn; the change is on Player 2’s window and the line says what it cost (%s)" % h.flash_line, not can_tap("bite") and words("bite") == "Voracious Bite · Used this turn"
		and h.flash.get(1, "") == "−20" and h.flash_line == "You stole 20 from Player 2. It cost you 20.")

	# Superiority, then Lethargic Aura into it
	await screen([4, 4, 4], 1, false, ["pride", "sloth", "wrath", "envy"])
	give(0, 400)
	give(1, 400)
	tap("ready")
	tap("roll")
	tap("superiority")
	check("armed: the bottom button confirms Superiority with its cost (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Superiority: −40" and words("superiority") == "Superiority · Armed" and h.title.text == "The first player who uses an ability on you loses 20.")
	tap("confirm")
	check("Superiority: 40 paid (%s)" % seat_text(0), h.panels[0].points.text == "480" and h.s.seats[0].armed)
	tap("pass")
	tap("ready")
	check("Pride shows Armed under its window to the others (%s)" % seat_text(0), seat_text(0).to_lower().contains("armed"))
	check("Slow Drip is always on: its row says so and cannot be tapped", not can_tap("drip") and words("drip") == "Slow Drip · Always on: +40 under 180")
	tap("roll")
	tap("aura")
	check("armed against an armed Pride: the badge counts the 20 Superiority takes (%s)" % words("target0"), words("target0") == "You −40, P1\u00a0slowed")
	tap("target0")
	check("the attacker loses 20, and the line says so", h.event.contains("Lethargic Aura on Player 1") and h.event.contains("Superiority: Player 2 lost 20") and h.panels[1].points.text == str(400 + 120 + 40 - 30 + 10 - 20))   # 120 is under 180: Slow Drip +40
	check("the strip under the target says what the Aura did (%s)" % seat_text(0), seat_text(0).contains("Slowed") and h.s.seats[0].lethargic)
	# Stage 11h part 3 (Ben's card "Name it (Rec.)"): the result line names Aura's own gain, as the card says ("You gain 10")
	# Stage 12h (Ben's card after 12g): no "It cost 30." here, so the hint keeps to two lines in its strip
	# 0.38.0d (c82, D3): Aura's one wording is longer, so the hint's two lines drop Superiority's clause (its rank, Stage
	# 12h); the ledger keeps Superiority's own row (0.38.0c F3) and its −20 pops on Pride's seat
	check("the result line names the gain, without the cost; Superiority's clause gives way to keep two lines, its ledger row stays (%s; %s)" % [h.flash_line, str(h.turn_steps.map(func(r): return r[0]))],
		h.flash_line == "Next turn, Player 1 rolls one die twice and keeps the lower. You gained 10."
		and h.turn_steps.any(func(r): return str(r[0]) == h.SUPERIORITY_ROW))
	check("... and it takes two lines in the hint’s strip (%d)" % h.title.get_line_count(), h.title.get_line_count() <= 2)
	h._clear_flash()
	h._refresh()
	check("then it shows Slowed (Aura’s one word, Stage 7e B3), and is no longer Armed (%s)" % seat_text(0), seat_text(0).contains("Slowed") and not seat_text(0).contains("Lethargic") and not seat_text(0).contains("Armed"))

	# Vengeful Strike: the target chooses, with the phone
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target2")
	await frames()
	# #113 (Ben's card "Remove it (Recommended)"): no Cancel beside the target's choices; the armed token is under the card, off
	check("the target’s two choices are on a card on the table, each 44 points or taller, with no Cancel (%s; %s; %d)" % [", ".join(h.btn.keys().filter(func(k): return can_tap(k))), words("choose_die"), acts()], can_tap("choose_points") and can_tap("choose_die") and not can_tap("back") and _on_card(h.btn.choose_die) and not can_tap("strike") and acts() == 2
		and h.btn.choose_points.size.y >= h.pt(44) - 0.5 and words("choose_die") == "Lend a die · for P1’s next 2 turns" and h.lay.table.grow(0.5).encloses(Rect2(h.btn.choose_points.get_global_rect().position / h.pt_k - h.global_position / h.pt_k, h.btn.choose_points.size / h.pt_k)))
	tap("choose_die")
	check("they lent a die: Wrath holds 4 dice, the lender’s strip says Lent to P1 (0.38.0d B1, one tag; %s / %s)" % [seat_text(2).replace(char(10), ' '), str(h.flash)], h.s.seats[0].dice == 4 and h.s.seats[0].held == 1 and h.s.seats[2].dice == 2 and seat_text(2).replace("\n", " ").contains("Lent to P1")
		and h.event.contains("chose to lend a die for their next 2 turns") and can_tap("pass") and h.flash.get(2, "") == "Lent to P1")
	await frames()   # 0.38.0d: "Lent to P1" is one line that wraps by its width: measured once laid out
	var lent_l: Array = h.panels[2].strip.find_children("*", "Label", true, false).filter(func(l): return l.text.replace("\n", " ") == "Lent to P1")
	var lone := false
	if lent_l.size() == 1:
		for line in lent_l[0].text.split("\n"):
			lone = lone or line.split(" ").size() < 2
		lone = lone or (lent_l[0].autowrap_mode != TextServer.AUTOWRAP_OFF and lent_l[0].get_line_count() > lent_l[0].text.count("\n") + 1)
	check("Stage 10b4: the lender’s strip has no word alone on a line (%s)" % (lent_l[0].text.replace("\n", " / ") if lent_l.size() == 1 else "no label"), lent_l.size() == 1 and not lone)
	h._clear_flash()
	h._refresh()
	check("then the lender shows Lent to P1, its one tag (0.38.0d B1; %s)" % seat_text(2), seat_text(2).replace("\n", " ").contains("Lent to P1") and not seat_text(2).contains("die out"))

	# Tribute (Stage 11d1, it replaced The Vig): a die bought pays Greed nothing; another player's ability gain pays a sixth (Stage 11d2)
	await screen([6, 6, 4], 1, false, ["gluttony", "greed", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("buy")
	check("Tribute: a die bought pays Greed nothing", h.panels[1].points.text == "0" and not h.event.contains("Tribute") and not h.flash.has(1))
	check("Stage 11d1c: after a die bought Feast is off and says why (%s)" % words("feast"), not can_tap("feast") and words("feast") == "Feast · Not after a buy")
	await screen([6, 6, 4], 1, false, ["gluttony", "greed", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	check("Tribute: Gluttony’s Feast gained 70, so Greed gains a sixth, rounded down to 10: 10, from nowhere (%s / %s)" % [h.panels[1].points.text, str(h.flash)],
		h.panels[1].points.text == "10" and h.panels[0].points.text == str(160 + 70) and h.flash.get(1, "") == "Tribute +10")
	var heard: Array = h.news[1].map(func(e): return TableScreen.news_line(e))
	check("Tribute: Greed hears of it on their next pass page (%s)" % str(heard), heard.has("Tribute from Player 1’s Feast: +10."))
	tap("pass")
	give(1, 400)
	tap("ready")
	tap("roll")
	check("Tribute is always on: its token says so and cannot be tapped (%s)" % words("tribute"), not can_tap("tribute") and words("tribute") == "Tribute · Always on: a sixth of what others gain from abilities")
	tap("deal")
	check("a player with neither 50 points nor a spare die cannot be chosen... others can", can_tap("target0") and can_tap("target2"))
	tap("target2")
	check("a target without 50 points can only give a die", not can_tap("choose_points") and can_tap("choose_die"))
	tap("choose_die")
	check("Cut a Deal: Greed holds the die for their next turn", h.s.seats[1].dice == 4 and h.s.seats[1].held == 1 and h.event.contains("for their next turn"))
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	var tags: Array = h.tray.get_children().filter(func(d): return d.has_meta("loan"))
	check("on Greed’s next turn the borrowed die is ringed and tagged with its owner and LAST (%d tagged; %s)" % [tags.size(), h.title.text], tags.size() == 1 and tags[0].get_meta("loan") == "P3"
		and h.title.text == "The ringed die is Player 3’s. It goes back after this turn.")

	# Charm (Stage 11d1, it replaced Entangling Allure): the player tapped lends Lust a die for her next turn
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	check("Charm’s token says what it does and its cost (%s)" % words("charm"), can_tap("charm") and words("charm") == "Charm · −30: borrow a die for your next turn")
	tap("charm")
	check("armed: every other window is a target that borrows a die; no bottom button while it waits (%s / %s / %s)" % [words("target1"), row_words(1), h.title.text], can_tap("target1") and can_tap("target2") and can_tap("target3")
		and words("target1") == "Borrow a die" and row_words(1) == "Lends you a die" and h.title.text == "Tap a player to borrow a die for your next turn." and not h.btn.has("pass"))
	tap("target2")
	check("Charm: 30 paid, Player 3 lends Lust a die for her next turn (%s / %s)" % [h.event, h.flash_line], h.panels[0].points.text == str(240 - 30) and h.s.seats[0].dice == 4 and h.s.seats[0].held == 1 and h.s.seats[2].dice == 2
		and h.event.contains("used Charm on Player 3, who lends a die for their next turn.") and h.flash_line == "Player 3 lent you a die for your next turn. It cost you 30." and can_tap("pass"))
	check("once a turn: Charm’s token says used this turn", not can_tap("charm") and words("charm") == "Charm · Used this turn")
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	var charm_tags: Array = h.tray.get_children().filter(func(d): return d.has_meta("loan"))
	check("on Lust’s next turn she rolls 4 dice, the borrowed one ringed and tagged P3 (%d tagged)" % charm_tags.size(), h.s.seats[0].last_roll.size() == 4 and charm_tags.size() == 1 and charm_tags[0].get_meta("loan") == "P3")


## Two players (Ben, 2026-11-26): chosen on the How to play card until Stage 13d2 (setup's counts are of people since,
## always 4 seats; a 2-seat table is set in code). Every die shows 4, so no roll offers Lust a swap.
func test_two_players() -> void:
	await screen([], 1, true, ["lust", "gluttony"])
	set_seats(3)
	check("3 players: three players in the match", h.s.seats.size() == 3 and h.howto.visible)
	set_seats(2)
	check("2 players: choosing 2 starts a two-player match, still on the card", h.s.seats.size() == 2 and h.howto.visible and h.seats == 2 and Rules.total_dice(h.s) == 12)
	tap("deal")
	check("2 players: pass the phone to Player 1", pass_to(1))
	tap("ready")
	check("2 players: one rival window and the active panel, with their Sins", sin_of(0) == "Lust" and sin_of(1) == "Gluttony" and h.panels[1].points.is_visible_in_tree() and h.s.supply == 6)
	tap("sin0")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("2 players: Lust’s card says Charm borrows the other player’s die", h.sin_words.contains("The other player lends you one of their dice for your next turn.") and not h.sin_words.contains("secret"))
	tap("close")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("2 players: Gluttony’s card says not two turns in a row", h.sin_words.contains("you can’t Feast two turns in a row") and not h.sin_words.contains("same player"))
	tap("close")
	# Stage 11d2: at 2 players a Spark reroll on 1 to 3 costs nothing more than the die: portrait_edges_test
	# test_spark_card_two_players (#116; until then the target card's sentence said it)
	give(0, 400)
	give(1, 400)
	tap("roll")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("bite")
	check("2 players: the one other player is the target (%s)" % words("target0"), can_tap("target0") and not h.btn.has("target1") and words("target0") == "You 0, P1\u00a0−20")
	tap("target0")
	check("2 players: Voracious Bite stole 20", h.event.contains("used Voracious Bite on Player 1: stole 20"))
	tap("pass")
	tap("ready")
	tap("roll")
	tap("charm")
	check("2 players: Charm’s one target is the other player (%s)" % words("target1"), can_tap("target1") and not h.btn.has("target0") and words("target1") == "Borrow a die" and can_tap("back"))
	tap("back")
	check("2 players: Cancel costs nothing", can_tap("charm") and h.panels[0].points.text == str(400 + 120 - 20 + 120))
	tap("charm")
	tap("target1")
	check("2 players: Player 2 lends Lust a die for her next turn", h.s.seats[0].dice == 4 and h.s.seats[0].held == 1 and h.s.seats[1].dice == 2
		and h.event.contains("used Charm on Player 2, who lends a die for their next turn.") and can_tap("pass"))
	check("2 players: Lust paid 30", h.panels[0].points.text == str(400 + 120 - 20 + 120 - 30))
	tap("pass")
	tap("ready")
	tap("roll")
	check("2 players: the turn after a Bite its token is dimmed and says Next turn: no window to tap (%s)" % words("bite"), not can_tap("bite") and words("bite") == "Voracious Bite · Next turn" and h.act.is_empty())
	tap("pass")
	turns(1)
	tap("ready")
	tap("roll")
	tap("bite")
	check("2 players: on the turn after that it is open again", can_tap("target0"))
	tap("target0")
	await frames()
	check("2 players: the buttons end inside the screen (%d of %d)" % [int(h.buttons.get_global_rect().end.y), int(h.get_global_rect().end.y)], h.buttons.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5)


## The match log: every move, newest first on screen, and the same lines oldest first in the copy.
func test_log() -> void:
	# a scripted match: Wrath rolls 4, 5, 1 and buys a die; Pride declares Hubris and rolls 6, 6, 6
	await screen([4, 5, 1,  6, 6, 6])
	tap("ready")
	tap("menu")
	# Stage 12h: Match log left the Menu (the log mid-match comes back in 12i); the test opens it as the Menu's button did
	check("Match log is not in the Menu (Stage 12h), nor in the top bar", not can_tap("menu_log") and not h.btn.has("log"))
	tap("menu_close")
	h._on_log()
	check("it opens the log: empty before the first move, with Copy log and Close", h.log_card.is_visible_in_tree() and can_tap("copy_log") and can_tap("close_log") and acts() == 2
		and h.log.entries.is_empty() and log_shown() == [h.log.header, "Nothing has happened yet."])
	check("the log’s first line names the version, the players and how the Sins were given out (%s)" % h.log.header,
		h.log.header == "Sinners’ Gambit %s, 4 players, Sins dealt: P1 Wrath, P2 Pride, P3 Gluttony, P4 Envy" % h.Version.VERSION)
	tap("close_log")
	check("Close shows the table again", not h.log_card.visible and can_tap("roll"))
	tap("roll")
	tap("buy")
	tap("pass")
	tap("ready")
	tap("hubris")
	tap("roll")
	var want := [
		"R1 Player 1 (Wrath): rolled 4, 5, 1, scored 90 [+90, total 90]",
		"R1 Player 1 (Wrath): bought a die for 50 [−50, total 40]",
		"R1 Player 2 (Pride): called Hubris. If the roll beats 90, it scores 80 more. If not, it scores 0. [+0, total 0]",
		"R1 Player 2 (Pride): rolled 6, 6, 6, scored 260, Hubris +80: beat 90 [+260, total 260]",
	]
	check("the scripted match gives the expected log: round, player, Sin, roll, ability, points and total (got: %s)" % " | ".join(h.log.lines()), h.log.lines() == want)
	open_log()
	var newest_first: Array = h.log.lines(true)   # Stage 13e: the card and the copy carry each move's time
	newest_first.reverse()
	check("on screen the header, then the same lines, newest first", log_shown() == [h.log.header] + newest_first)
	tap("copy_log")
	var copy: Array = Array(h.copied.split("\n"))
	var at: int = copy.find("Totals")
	var moves: Array = copy.slice(1, maxi(at, 1))
	moves.reverse()
	check("Copy log: the header first, then one line a move, oldest first, matching the lines on screen", copy[0] == h.log.header and at == want.size() + 1 and [copy[0]] + moves == log_shown())
	check("then each player’s totals: uses and points for each ability (got: %s)" % " | ".join(copy.slice(at + 1)), copy.slice(at + 1) == [
		"Player 1 (Wrath), 40 points: no abilities used", "Player 2 (Pride), 260 points: Hubris x1 +80",
		"Player 3 (Gluttony), 0 points: no abilities used", "Player 4 (Envy), 0 points: no abilities used"])
	check("the Copy log button says what happened", h.copy_btn.text != "Copy log")
	tap("close_log")
	# a refused attempt: buttons that cannot be used are switched off, so the refusal is forced here
	h._on_ability("feast", h.s.turn)
	h._on_die(h.s.turn, 0)
	check("a refused attempt is logged with the reason (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 2 (Pride): tried Feast: refused. Not this Sin’s ability. [+0, total 260]")

	# #99: a declared Hubris whose roll falls into Purgatory is named on the roll's line and counted in the totals (it was
	# neither). It took no points (the fall did), and the ledger's Roll row says nothing new
	await screen([4, 5, 1,  1, 2, 3])
	tap("ready")
	tap("roll")
	tap("pass")
	tap("ready")
	tap("hubris")
	tap("roll")
	check("a Hubris roll that falls into Purgatory names Hubris (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 2 (Pride): rolled 1, 2, 3, scored 0, Hubris failed: 90 to beat, 3 of 3 low, into Purgatory [+0, total 0]")
	var fell_totals: Array = h.log.totals(["Player 1", "Player 2"], [90, 0])
	check("and the totals count the call (%s)" % fell_totals[1], fell_totals[1] == "Player 2, 0 points: Hubris x1 +0")
	check("the fall still counts as one for the win page, and the ledger adds no Hubris note (%s)" % h._roll_note(1),
		h.log.stats([h.who(0), h.who(1)], ["", ""])[1].falls == 1 and h._roll_note(1) == "")

	# into Purgatory, and the win
	await screen([1, 2, 3,  6, 1, 1])
	h.s.seats[1].points = 940
	h._refresh()
	tap("ready")
	tap("roll")
	check("a roll into Purgatory is logged with how many dice were low (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 1 (Wrath): rolled 1, 2, 3, scored 0, 3 of 3 low, into Purgatory [+0, total 0]")
	tap("pass")
	tap("ready")
	tap("roll")
	check("reaching 1000 logs the final round after the roll (%s)" % " | ".join(h.log.lines().slice(-2)), h.log.lines().slice(-2) == [
		"R1 Player 2 (Pride): rolled 6, 1, 1, scored 60 [+60, total 1000]", "R1 Player 2 (Pride): FINAL ROUND: on 1000, the score to beat [+0, total 1000]"])
	tap("pass")
	turns(2)
	check("the win is logged at the end of the round (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 2 (Pride): wins at the end of round 1 with 1000 points [+0, total 1000]")
	tap("log_win")
	check("Match log on the winner screen opens the log, the header then the win on top", h.log_card.is_visible_in_tree() and log_shown()[0] == h.log.header and log_shown()[1].contains("wins at the end of round 1"))
	tap("close_log")
	check("and Close goes back to the winner screen", h.title.text == "Player 2 wins" and can_tap("end_sins"))
	tap("end_sins")
	check("a new match starts with an empty log", h.log.entries.is_empty())

	# staying in Purgatory, and out of it
	await screen([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 3, 5])
	h.s.cfg["last_die_every"] = 0   # the dice are scripted at 3 a player (tests/last_die_test.gd plays the last-place die)
	turns(5)
	check("a roll that stays in Purgatory is logged", h.log.lines()[-1] == "R2 Player 1 (Wrath): rolled 4, 6, 6, scored 0, stays in Purgatory [+0, total 0]")
	turns(3)
	tap("ready")
	tap("roll")
	check("a roll out of Purgatory is logged, in round 3", h.log.lines()[-1] == "R3 Player 1 (Wrath): rolled 3, 3, 5, scored 50, out of Purgatory [+50, total 50]")

	# Tribute (Stage 11d1): its own line under the ability's, and Greed's totals count it. A die bought pays none; since
	# Stage 11d1c no die is bought on a Feast turn, so the buy is a match of its own
	await screen([6, 6, 4], 1, false, ["gluttony", "greed", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("buy")
	check("a die bought pays no Tribute (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 1 (Gluttony): bought a die for 50 [−50, total 110]")
	await screen([6, 6, 4], 1, false, ["gluttony", "greed", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	check("Tribute is logged for Greed, under the Feast, which keeps its own change alone in its bracket (%s)" % " | ".join(h.log.lines().slice(-2)), h.log.lines().slice(-2) == [
		"R1 Player 1 (Gluttony): used Feast: a 4 left the game for 70 points. [+70, total 230]",
		"R1 Player 2 (Greed): Tribute: gained 10 from Player 1’s Feast [+10, total 10]"])
	open_log()
	tap("copy_log")
	check("the totals count Tribute for Greed, and Feast for Gluttony with nothing taken from the others", h.copied.contains("Player 2 (Greed), 10 points: Tribute x1 +10")
		and h.copied.contains("Player 1 (Gluttony), 230 points: Feast x1 +70") and not h.copied.contains("others"))
	tap("close_log")

	# Charm (Stage 11d1): logged with who lends the die
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	tap("target2")
	check("Charm is logged with who lends the die (%s)" % h.log.lines()[-1], h.log.lines()[-1] ==
		"R2 Player 1 (Lust): used Charm on Player 3, who lends a die for their next turn. [−30, total 610]")
	open_log()
	tap("copy_log")
	check("the totals count its cost", h.copied.contains("Player 1 (Lust), 610 points: Charm x1 −30"))
	tap("close_log")

	# Spark of Rage: counted for Wrath with what it did to the other player
	await screen([4, 4, 4,  6, 5, 1,  2])
	turns(1)
	tap("ready")
	tap("roll")
	tap("spark_out")
	spark_pick(1)
	check("Spark of Rage out of turn is logged for Wrath (%s)" % h.log.lines()[-1], h.log.lines()[-1] ==
		"R1 Player 1 (Wrath): used Spark of Rage on Player 2: a 6 was rerolled and came up 2. Player 2 lost 70. [+0, total 120; Player 2 −70, total 40]")
	open_log()
	tap("copy_log")
	check("the totals show what it cost the others", h.copied.contains("Player 1 (Wrath), 120 points: Spark of Rage x1 +0 (others −70)"))


## The table's own words: who leads, what an ability added to a score, what is used up.
func test_display() -> void:
	await screen([4, 5, 1,  6, 6, 6])
	tap("ready")
	check("before anyone scores no one leads: no gold plate", h._leader() == -1)
	tap("roll")
	tap("pass")
	tap("ready")
	check("the player in first place has the leader’s plate with the crown; no window frame for it (v2: the leader colour is the crown and the plate only)", h._leader() == 0 and h.panels[0].plate.get_meta("leader")
		and h.panels[0].plate.get_meta("piece", "") == "inset_wood" and h.panels[0].plate.get_theme_stylebox("panel").rim_tone == h.LEADER and h.btn.sin2.get_meta("state") == "normal" and h.btn.sin0.get_meta("state") == "normal")
	tap("roll")
	tap("pass")
	tap("ready")
	check("the leader’s plate moves when the lead changes", h._leader() == 1 and h.panels[1].plate.get_meta("leader") and not h.panels[0].plate.get_meta("leader"))
	h.s.seats[0].points = 180
	h._refresh()
	# Stage 10b (Ben, 2026-12-07): a tie for the win is a draw, and the 7e tie crown goes: no crown on a tie
	check("tied for first (P1 and P2 on 180): no one has the leader’s plate or a crown (%s)" % str(h._leader()), h._leader() == -1 and not h.panels[1].plate.get_meta("leader") and not h.panels[0].plate.get_meta("leader")
		and _crowns(h.panels[1].plate) == 0 and _crowns(h.panels[0].plate) == 0)

	await screen([6, 1, 1,  1, 2, 3], 1, false, ["wrath", "envy", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("glance")
	check("Glance armed: its row says what to tap, Cancel beside it; Grasp says Glance is armed (%s)" % words("grasp"), words("glance").begins_with("Green-Eyed Glance") and not words("glance").contains("Cancel") and words("back") == "Cancel" and words("grasp") == "Jealous Grasp · Glance is armed")
	tap("roll")
	check("the score shows the copied die, one pip less: +50, incl. copied 5 under the Roll row (%s)" % ledger_text(), gold().contains("+50") and ledger_text().begins_with("Roll +50 Glance copied the 5 in this roll. "))

	await screen([4, 1, 1], 1, false, ["sloth", "wrath", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	check("Slow Drip: +80, incl. Slow Drip +40 under the Roll row (%s)" % ledger_text(), gold().contains("+80") and ledger_text() == "Roll +80 Slow Drip added 40. TOTAL 80" and h.panels[0].points.text == "80")

	# a roll that would not fall (1, 2, 4), so the swap is free
	await screen([6, 5, 1,  1, 2, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	tap("whisper")
	tap("target0")
	check("Whisper of Desire: the swap in the line over the rows, and the log has the swap then the roll (%s / %s)" % [h.title.text, " | ".join(h.log.lines().slice(-2))], h.title.text.contains("You swapped your 1 for Player 1’s 6 and gained ")
		and h.log.lines().slice(-2) == ["R1 Player 2 (Lust): used Whisper of Desire on Player 1: swapped a 1 for their 6. [+0, total 0]", "R1 Player 2 (Lust): rolled 6, 2, 4, scored 100, Whisper +60 [+100, total 100]"])
	tap("spark_out")
	spark_pick(1)
	check("Spark of Rage rerolls a die of that roll: the share is no longer shown (%s / %s)" % [gold(), h.title.text], h.title.text.contains("rerolled") and not gold().contains("Whisper") and h.panels[1].points.text == "80")

	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	give(1, 100)
	tap("ready")
	tap("roll")
	tap("bite")
	tap("target1")
	check("one ability a turn (0.27.0): after Voracious Bite, Feast says one ability a turn (%s)" % words("feast"), not can_tap("feast") and words("feast") == "Feast · One ability a turn")


## Layout at 1080 x height: the eleven states, the nine-dice hand included.
func test_layout(height: int) -> void:
	probs = {}
	# the turn before the roll, the roll, the Gambit with a bought die, Purgatory
	await screen([4, 5, 1,  1, 2, 3], 1, false, ["wrath", "pride", "gluttony", "envy"], height)
	await at("pass the phone")
	tap("ready")
	await at("before the roll")
	tap("roll")
	tap("buy")
	await at("after the roll, a die bought")
	tap("pass")
	tap("ready")
	tap("roll")
	await at("Purgatory")
	# nine dice, four-digit scores, the final round
	await screen([], 1, false, ["wrath", "pride", "gluttony", "envy"], height)
	for p in h.s.seats:
		p.points = 1040
		p.dice = 5
		p.last_roll = [6, 6, 6, 6, 6]
	h.s.seats[0].dice = 9
	tap("ready")
	h.s.rng = Faces.new([6, 5, 4, 3, 2, 1, 6, 5, 4])
	tap("roll")
	await at("nine dice, final round")
	var rows9 := {}
	for d9 in h.n_dice(0):
		rows9[int(d9.get_global_rect().position.y)] = true
	# round 3: six or more dice in the same one row, smaller, never closer than 8 points to the panel's edge
	var panel9: Rect2 = h.panels[0].node.get_global_rect()
	var k9: float = h.pt_k
	var margin9 := 9999.0
	for d9 in h.n_dice(0):
		var r9: Rect2 = d9.get_global_rect()
		margin9 = minf(margin9, minf(r9.position.x - panel9.position.x, panel9.end.x - r9.end.x))
	check("at %d the nine-dice hand: one row, at least 8 points from the panel’s edge (die %d px, %d rows, %.1f pt, level %s)" % [height, int(h.n_dice(0)[0].size.x), rows9.size(), margin9 / k9, h.level],
		h.n_dice(0).size() == 9 and rows9.size() == 1 and margin9 >= 8.0 * k9 - 0.5)
	# picking a target for Charm, and its result
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"], height)
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	await at("Charm: picking a player")
	tap("target2")
	await at("Charm result")
	# Jealous Grasp with two to copy: the Copy buttons in place of the greyed rows
	await screen([6, 5, 4, 2, 1], 1, false, ["envy", "gluttony", "wrath", "pride"], height)
	give(0, 400)
	h.s.seats[2].last_roll = [1, 3, 5]
	h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
	h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"})
	h._refresh()
	tap("ready")
	tap("roll")
	var rows_before: Rect2 = h.token_row.get_global_rect()
	tap("grasp")
	await at("Grasp: two to copy")
	var table9: Rect2 = h.table_node.get_global_rect().grow(1.0)
	check("at %d Grasp with two to copy: Copy Feast and Copy Spark on a card on the table, the tokens where they were (3), no dead bottom button" % height,
		can_tap("copy_feast") and can_tap("copy_spark") and table9.encloses(h.btn.copy_feast.get_global_rect()) and table9.encloses(h.btn.copy_spark.get_global_rect())
		and h.token_row.get_child_count() == 3 and (h.token_row.get_global_rect().position - rows_before.position).length() < 1.0 and (h.token_row.get_global_rect().size - rows_before.size).length() < 1.0 and not h.btn.has("pass") and h.title.text.begins_with("Tap an ability to copy. It costs 20.") and not h.title.text.contains("Pick"))
	# Spark of Rage on another's turn, an armed Pride among the targets: read by whoever holds the phone, two lines at most
	await screen([4, 4, 4,  6, 4, 4], 1, false, ["gluttony", "lust", "wrath", "pride"], height)
	tap("ready")
	tap("roll")
	tap("pass")
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.s.seats[3].armed = true
	h.s.seats[3].last_roll = [6, 6, 4]
	h._refresh()
	tap("spark_out")
	await at("Spark out of turn")
	# Stage 10d: two players are open to it, so it arms; the target card's rows say it
	check("at %d Spark on another’s turn: no you or their, Wrath’s loss to the armed Pride on its row, no +0 (%s / %s)" % [height, row_words(1), row_words(3)],
		row_words(1) == ("Rerolls their 6" if h.felt_words[1] != "" else "Rerolls their 6; 1 to 3 costs 70") and row_words(3) == "Costs Wrath 20 too (Superiority)")
	# the result on the window and the confirm card
	await screen([4, 1, 1,  6, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], height)
	give(0, 360)
	give(1, 500)
	tap("ready")
	tap("roll")
	tap("strike")
	await at("Strike: picking a player")
	tap("target1")
	await at("Strike: the target chooses")
	tap("choose_points")
	await at("result on the window")
	tap("menu")
	tap("menu_restart")
	await at("confirm card")
	var lines := []
	for k in probs:
		lines.append("%s: %s" % [k, "; ".join(probs[k].slice(0, 4))])
	check("at 1080 x %d every state: nothing off screen, no text cut off, every button 44 points or taller (%s)" % [height, " | ".join(lines)], probs.is_empty())


## Ben, 2026-11-29, as layout v2 draws it: the roll's value is the big number on the table, over the dice; dice have
## pips (no numerals); Cinzel Bold for the score; Menu on the pass-the-phone page.
func test_spread(height: int) -> void:
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], height)
	check("at %d pass the phone has Menu (the log is in it), and How to play opens from the Menu" % height, pass_to(1) and not h.btn.has("log") and can_tap("menu"))
	tap("menu")
	tap("menu_rules")
	check("at %d How to play from the Menu is the rules page" % height, h.rules_page.visible and can_tap("rules_done"))
	tap("rules_done")
	tap("menu_close")
	tap("ready")
	tap("roll")
	await frames()
	var big: Label = null
	for c in h.table_node.find_children("*", "Label", true, false):   # Stage 12g: in the score bar
		if c.text == "+90":
			big = c
	var dice: Rect2 = h.panels[0].roll.get_global_rect()
	var want_pt: float = 56.0 if h.lay.roomy else 40.0   # layout B (Stage 4): 56 on a roomy table, 40 on a tight one
	check("at %d +90 is the big number on the table, %d points (the table is %s), warm bone (flat: leaf is for headings), above the dice" % [height, int(want_pt), "roomy" if h.lay.roomy else "tight"], big != null and big.get_theme_font_size("font_size") == int(ceil(h.pt(want_pt) - 0.001)) and big.get_theme_color("font_color") == Kit.WARM_BONE
		and big.get_global_rect().end.y <= dice.position.y)
	var die: Control = h.n_dice(0)[0]
	var numerals: Array = die.find_children("*", "Label", true, false)
	check("at %d dice are their painted faces (Stage 8), no numerals; the score is Cinzel Bold (700)" % height, die.has_meta("pips") and die.get_meta("pips") is TableScreen._Face and numerals.is_empty()
		and big.get_theme_font("font").base_font == h.CINZEL_FILE and big.get_theme_font("font").variation_opentype == h.cinzel_bold.variation_opentype
		and h.cinzel_bold.variation_opentype.get(TextServerManager.get_primary_interface().name_to_tag("wght")) == 700)


## 0.28.2: an iPhone's safe area (fake_safe: 59 pt top, 34 pt bottom): the screen sits inside it, only the fills reach
## out; every state of the layout test keeps clear of the unsafe zones (layout_problems measures against the inset rect).
func test_safe() -> void:
	TableScreen.fake_safe = true
	await test_layout(2340)   # 393 wide: 59 pt top, 34 pt bottom
	var k := 1080.0 / 393.0
	check("fake safe area: the screen inset 59 pt at the top and 34 pt at the bottom, the background still the whole screen",
		absf(h.global_position.y - 59.0 * k) < 1.0 and absf(h.size.y - (2340.0 - 93.0 * k)) < 1.0
		and h.get_child(0).get_global_rect().size.y >= 2339.0 and h.safe_bars != null)
	print("safe area: the turn screen at level ", h.level)
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], 2340)
	h.main_menu.visible = true
	h._refresh()
	tap("settings")
	await frames()
	var ps := layout_problems()
	check("fake safe area: the Settings sheet over the main menu, inside it (Stage 12i; %s)" % "; ".join(ps.slice(0, 3)), h.settings_card.visible and ps.is_empty())
	tap("set_notes")
	await frames()
	var p := layout_problems()
	check("fake safe area: the Test notes card over the main menu, inside it (%s)" % "; ".join(p.slice(0, 3)), h.notes_card.visible and p.is_empty())
	tap("notes_close")
	tap("settings_done")
	TableScreen.fake_safe = false


func test_still(tall: int, device := "") -> void:
	TableScreen.fake_safe = true
	TableScreen.fake_device = device
	# #116: the dice are sized for how many the turn is rolled with, so their size changes from turn to turn and never
	# within one: `base` holds everything else (and the dice's foot), `mine` the dice of the turn
	var base := {}
	var moved := []
	var but_dice := func(m: Dictionary) -> Dictionary:
		var out: Dictionary = m.duplicate()
		out.erase("die")
		var foot: float = m.die[0].end.y
		out.foot = [Rect2(m.die[0].get_center().x, foot, 0.0, 0.0)]
		return out
	# 1 to 5 dice after the roll
	for n in [1, 2, 3, 4, 5]:
		await screen([], 1, false, ["gluttony", "wrath", "pride", "envy"], tall)
		h.s.seats[0].dice = n
		tap("ready")
		tap("roll")
		await frames()
		var m: Dictionary = but_dice.call(sig())
		if base.is_empty():
			base = m
		var w := _same(base, m)
		if w != "":
			moved.append("%d dice: %s" % [n, w])
	# before the roll (dice outlined), Feast armed, then its result (a die leaves)
	await screen([], 1, false, ["gluttony", "wrath", "pride", "envy"], tall)
	give(0, 300)
	give(1, 400)
	h.s.seats[0].dice = 5
	tap("ready")
	await frames()
	var mine := sig()
	var w0 := _same(base, but_dice.call(mine))
	if w0 != "":
		moved.append("before the roll: " + w0)
	tap("roll")
	tap("feast")
	await frames()
	var w1 := _same(mine, sig())
	if w1 != "":
		moved.append("Feast armed: " + w1)
	tap("confirm")
	await frames()
	var w2 := _same(mine, sig())
	if w2 != "":
		moved.append("Feast result: " + w2)
	# Strike: the target chooses on its window, then lends a die; the loan on Wrath's next turn (a die joins)
	tap("pass")
	tap("ready")
	tap("roll")
	await frames()
	mine = sig()
	var w_turn := _same(base, but_dice.call(mine))
	if w_turn != "":
		moved.append("the next turn: " + w_turn)
	tap("strike")
	tap("target0")
	await frames()
	var w3 := _same(mine, sig())
	if w3 != "":
		moved.append("Strike, the target chooses: " + w3)
	tap("choose_die")
	await frames()
	var slot: Array = h.tray.get_children().filter(func(d): return d.has_meta("arriving"))
	check("at %d the die lent by the Strike waits on Wrath’s row as a dashed slot, labelled FROM P1 (%d)" % [tall, slot.size()],
		slot.size() == 1 and int(slot[0].get_meta("arriving")) == 0 and slot[0].find_children("*", "Label", true, false)[0].text == "FROM\nP1")
	var w4 := _same(mine, sig())
	if w4 != "":
		moved.append("Strike result: " + w4)
	for i in 3:
		tap("pass")
		tap("ready")
		tap("roll")
	tap("pass")
	tap("ready")
	tap("roll")
	await frames()
	var loaned: bool = h.s.turn == 1 and h.s.loans.size() == 1
	var w5 := _same(base, but_dice.call(sig()))
	if w5 != "":
		moved.append("with a borrowed die: " + w5)
	var k: float = h.pt_k
	check("at %d %s nothing moves: seats, strips, table, the dice’s foot, tokens, hint and the bottom button the same for 1 to 5 dice, and the dice’s size and place all turn: before the roll, Feast armed and done, Strike’s choice and result, and a borrowed die (die %.0f pt; %s)" % [tall, device, mine.die[0].size.x / k, " | ".join(moved)],
		moved.is_empty() and loaned)
	TableScreen.fake_safe = false
	TableScreen.fake_device = ""


func test_badges(tall: int) -> void:
	TableScreen.fake_safe = true
	var bad := []
	var heights := {}
	var seen := [0]
	# Stage 10d (Ben's card "Target card from the button (Rec.)"): what firing does is a row of the target card on the felt, no longer the
	# strip under the window; the strips keep the seats' status meanwhile
	var look := func(state: String) -> void:
		await frames()
		var boxes := []
		_badge_boxes(h, boxes)
		if not boxes.is_empty():
			bad.append("%s: %d previews still in the strips" % [state, boxes.size()])
		if h.felt_card == null:
			bad.append("%s: no target card" % state)
			return
		var card: Rect2 = h.felt_card.get_global_rect()
		var hs := {}
		for r in h.target_rows:
			seen[0] += 1
			var rr: Rect2 = r.node.get_global_rect()
			hs[int(round(rr.size.y))] = true
			if not card.grow(0.5).encloses(rr):
				bad.append("%s: row of P%d %s outside the card %s" % [state, int(r.seat) + 1, str(rr), str(card)])
			for l in r.node.find_children("*", "Label", true, false):
				if l.get_line_count() > 2:
					bad.append("%s: ‘%s’ on %d lines" % [state, l.text, l.get_line_count()])
		heights[state] = hs.size()
		if hs.size() != 1:
			bad.append("%s: rows in %d sizes" % [state, hs.size()])
	# Bite (with an armed Pride), Aura, Strike
	await screen([4, 4, 4], 1, false, ["gluttony", "sloth", "wrath", "pride"], tall)
	for i in 4:
		give(i, 400)
	h.s.seats[3].armed = true
	h._refresh()
	tap("ready")
	tap("roll")
	tap("bite")
	# Stage 12f: Bite's previews are tiles on its band card (tests/table_stage12f_test.gd), not target card rows
	check("at %d Bite’s targets are band tiles, no target card" % tall, h.felt_card == null and _on_card(h.btn.get("pick1")))
	tap("back")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("aura")
	await look.call("Aura")
	tap("back")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("strike")
	await look.call("Strike")
	# Whisper and Charm (Lust), Spark out of turn
	await screen([1, 4, 2], 1, false, ["lust", "pride", "gluttony", "wrath"], tall)
	for i in 4:
		give(i, 400)
	h.s.seats[1].last_roll = [6, 4, 2]
	h.s.seats[2].last_roll = [4, 3, 1]
	h.s.seats[3].last_roll = [6, 6, 5]
	h._refresh()
	tap("ready")
	tap("roll")
	tap("whisper")
	await look.call("Whisper")
	tap("back")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	await look.call("Charm")
	tap("back")
	tap("spark_out")
	await look.call("Spark out of turn")
	check("at %d every preview is a row of the target card, inside it, two lines at most, one row size a card, none in the strips (%d rows, cards %s; %s)" % [tall, seen[0], str(heights), " | ".join(bad.slice(0, 4))],
		seen[0] >= 10 and bad.is_empty())
	TableScreen.fake_safe = false


## Round 4: one armed-row pattern for every ability. Armed, its row names the ability and is not a button (or is the
## gold Confirm), a separate Cancel button sits on its right, and no gold-filled button ever says Cancel.
func test_armed_rows() -> void:
	var bad := []
	var done := []
	for sin in ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]:
		for tk in ["t1", "t2"]:
			var key: String = h.Sins.INFO[sin][tk].key
			if h.Sins.PASSIVE.has(key):
				continue
			await screen([1, 4, 6], 1, false, [sin, "wrath", "gluttony", "pride"] if sin != "wrath" else [sin, "lust", "gluttony", "pride"])
			for i in 4:
				give(i, 400)
			h.s.seats[1].last_roll = [6, 4, 2]
			h.s.seats[2].last_roll = [4, 3, 5]
			h.s.seats[3].last_roll = [6, 6, 4]
			h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
			h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"})
			h._refresh()
			tap("ready")
			if not ["hubris", "glance"].has(key):
				h.s.rng = Faces.new([1, 4, 6])
				tap("roll")
				if key != "whisper" and can_tap("settle"):
					tap("settle")
			if not can_tap(key):
				bad.append("%s: could not arm (%s)" % [key, words(key)])
				continue
			tap(key)
			await frames()
			done.append(key)
			var row: Button = h.btn.get(key)
			var back: Button = h.btn.get("back")
			# Stage 12f: with a card up its Cancel is on the card (pewter, with its word); else the token after the row
			var ok: bool = row != null and back != null and row != back
			if h.card_up:
				ok = ok and _on_card(back) and back.text == "Cancel"
			else:
				ok = ok and back.get_parent() == row.get_parent() and back.get_index() > row.get_index() and back.text == ""
			ok = ok and not words(key).contains("Cancel") and words(key).begins_with(h.Sins.ability_name(key))
			ok = ok and words("back") == "Cancel" and back.get_meta("piece", "") == "pill_pewter"
			for b in _buttons_of(h):
				var sb = b.get_theme_stylebox("disabled" if b.disabled else "normal")
				var golden: bool = (sb is StyleBoxFlat and sb.bg_color.a > 0.05 and sb.bg_color.r > 0.3 and sb.bg_color.g > 0.25) or ["frame_gold", "pill_gold"].has(str(b.get_meta("piece", "")))
				if golden and str(b.get_meta("words", b.text)).contains("Cancel"):
					ok = false
			if not ok:
				bad.append("%s: %s / %s" % [key, words(key), words("back")])
	check("armed rows: every ability (%d) names itself on the left, its own Cancel button on the right, no gold row means cancel (%s)" % [done.size(), " | ".join(bad)],
		bad.is_empty() and done.size() == 12)


## With the transitions on: every tap still changes the match at once, and once they end the screen is as it is without.
func test_transitions() -> void:
	await screen([4, 5, 6, 1, 2, 3], 1, true)
	h.animate = true
	tap("deal")
	check("with transitions on, Deal them out still shows the table at once", can_tap("ready") and not h.howto.visible)
	tap("ready")
	tap("roll")
	check("the roll is scored at the tap: 150 in the match; while the dice land End turn and Buy take no taps and the plate still says 0 (points shown %s)" % h.panels[0].points.text,
		h.s.seats[0].points == 150 and not can_tap("pass") and not can_tap("buy") and h.panels[0].points.text == "0")
	await _game_wait(h.reveal_at + h.reveal_after() + 0.05)
	check("once the roll’s reveal ends End turn and Buy take taps again", can_tap("pass") and can_tap("buy"))
	tap("buy")
	await _game_wait(1.0)
	var dice_still := true
	for d in h.n_dice(0):
		dice_still = dice_still and d.scale == Vector2.ONE and d.modulate.a == 1.0
	check("a second later all is at rest: points %s, the page alpha %.2f, the dice still" % [h.panels[0].points.text, h.page.modulate.a],
		h.panels[0].points.text == "100" and h.page.modulate.a == 1.0 and dice_still and h.panels[0].points.modulate == Color.WHITE and h.howto.offset_top == 0.0)
	tap("menu")
	tap("menu_rules")
	tap("rules_done")
	tap("menu_close")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	await _game_wait(0.5)
	check("a Sin card opened with transitions on ends where it would be without (offset %d, alpha %.2f)" % [int(h.sin_card.offset_top), h.sin_card.modulate.a], h.sin_card.offset_top == 0.0 and h.sin_card.modulate.a == 1.0 and can_tap("close"))
	tap("close")


## 0.26.0: a free attack says Free on its button and "(free)" in the log.
func test_free() -> void:
	await screen([4, 1, 1])
	give(0, 360)
	give(1, 500)
	tap("ready")
	tap("roll")
	check("within 150 of the leader and not the leader: Strike says Free (%s)" % words("strike"), words("strike") == "Vengeful Strike · Free: they lose 50 or lend a die" and can_tap("strike"))
	tap("strike")
	tap("target1")
	tap("choose_points")
	check("a free Strike: Wrath pays nothing and the log says free (%s)" % h.log.lines()[-1], h.panels[0].points.text == "400" and h.log.lines()[-1].contains("Vengeful Strike (free)")
		and h.log.lines()[-1].contains("[+0, total 400; Player 2 −50, total 450]"))
	await screen([4, 1, 1])
	give(0, 360)
	give(1, 700)
	tap("ready")
	tap("roll")
	check("more than 150 behind: the cost is shown (%s)" % words("strike"), words("strike") == "Vengeful Strike · −50: they lose 50 or lend a die")
	h.s.seats[1].points = 1010
	h._refresh()
	await frames()
	check("FINAL ROUND at 1920: the banner is up, Strike is free, the buttons end inside the screen (%d)" % int(h.buttons.get_global_rect().end.y),
		h.final_box.is_visible_in_tree() and h.buttons.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5 and words("strike") == "Vengeful Strike · Free: they lose 50 or lend a die" and h._leader() == 1)


## 0.27.0: the main menu, the Menu in a match with a confirm before each way out, and the last match's log kept across
## all three until the next match's first roll.
func test_menus() -> void:
	# the main menu, as the app opens
	await screen([], 1, true)
	h.main_menu.visible = true
	h._refresh()
	check("the main menu: the room, the title, Play, How to play and the version; no Last match before any match", can_tap("play") and can_tap("main_rules") and not can_tap("last_log") and acts() == 2
		and _texts(h.main_menu).has("Version %s" % h.Version.VERSION) and h.main_menu.get_child(0) == h.room and h.room.get_script() == h.Room and h.room.letters.has("ui_title") and h.room.letters.has("ui_play_label"))
	tap("main_rules")
	check("How to play from the main menu: the rules page, Next and Done", h.rules_page.visible and can_tap("rules_done") and can_tap("rules_next"))
	tap("rules_done")
	check("Done goes back to the main menu", can_tap("play") and h.main_menu.visible)
	tap("play")
	check("Play opens Sin selection: the players, Deal them out, Pick Sins and Main menu", can_tap("deal") and can_tap("pick") and can_tap("people3") and can_tap("sins_menu") and not h.main_menu.visible)

	# Restart match
	var line: String = await _one_move()
	tap("menu")
	# Stage 12h: How to play, Restart match, Return to main menu, Close in that order, each 44 tall; no Match log, no Back
	# to Sin selection. Stage 12i: Show tips again, Reduce motion and the divider over them moved to the main menu's
	# Settings sheet, so Close is last and there are four
	await frames(2)
	var order: Array = ["menu_rules", "menu_restart", "menu_main", "menu_close"]
	var ys: Array = order.map(func(k): return h.btn[k].get_global_rect().position.y if h.btn.has(k) else -1.0)
	var sorted_ys: Array = ys.duplicate()
	sorted_ys.sort()
	var div: Array = h.game_menu.find_children("*", "TextureRect", true, false).filter(func(c): return c.has_meta("menu_divider"))
	check("Menu in a match (Stage 12i): %s, in that order, 44 tall, Close last, no divider, no Show tips again or Reduce motion, nothing else (%d buttons)" % [", ".join(order.map(func(k): return h.btn[k].text if h.btn.has(k) else "-")), acts()],
		order.all(func(k): return can_tap(k)) and ys == sorted_ys and acts() == 4 and not can_tap("menu_log") and not can_tap("menu_sins")
		and not h.btn.has("menu_tips") and not h.btn.has("menu_motion") and div.is_empty()
		and h.btn.menu_rules.text == "How to play" and h.btn.menu_restart.text == "Restart match" and h.btn.menu_main.text == "Return to main menu" and h.btn.menu_close.text == "Close"
		and order.all(func(k): return absf(h.btn[k].size.y - 44.0 * h.pt_k) < 1.0))
	# a tap outside the Menu does nothing; Close closes it
	touch(Vector2(h.size.x * 0.5, 6.0 * h.pt_k), true)
	await process_frame
	touch(Vector2(h.size.x * 0.5, 6.0 * h.pt_k), false)
	await process_frame
	check("a tap outside the Menu leaves it up", h.game_menu.visible)
	tap("menu_restart")
	check("Restart asks first, and says where the log stays in the menu’s own words, Last match (%s)" % h.confirm_text.text, h.confirm_card.is_visible_in_tree() and can_tap("confirm_yes") and can_tap("confirm_no") and h.confirm_title.text == "Restart the match?"
		and h.confirm_text.text.ends_with("You can read its log under LAST\u00a0MATCH on the main menu until the first roll of the next match.") and not h.confirm_text.text.contains("Last match log"))
	tap("confirm_no")
	check("Cancel keeps the match as it was", h.log.lines() == [line] and h.game_menu.visible and h.s.seats[0].points == 90)
	tap("menu_restart")
	tap("confirm_yes")
	check("Restart: the same Sins and seats from the start, and the last match’s log kept", h.s.seats[0].points == 0 and h.s.seats[0].sin == "wrath" and h.s.seats.size() == 4 and h.log.entries.is_empty()
		and h.last_log != null and h.last_log.lines() == [line] and pass_to(1))
	tap("ready")
	tap("roll")
	check("the new match’s first roll lets the last match’s log go", h.last_log == null and h.log.lines().size() == 1)

	# Back to Sin selection: since Stage 12h not in the Menu; the win screen's Sins (end_sins) calls it
	line = await _one_move()
	h.to_sin_selection()
	check("Back to Sin selection keeps the log, and Sin selection shows Last match, in those words (%s)" % h.btn.last_log.text, h.howto.visible and can_tap("deal") and can_tap("last_log") and h.last_log.lines() == [line]
		and h.btn.last_log.text == "Last match")
	tap("last_log")
	check("Last match shows that match", h.log_card.is_visible_in_tree() and log_shown().has(h.last_log.lines(true)[0]))
	tap("close_log")
	tap("deal")
	tap("ready")
	tap("roll")
	check("and the first roll of the next match lets it go", h.last_log == null)

	# Main menu
	line = await _one_move()
	tap("menu")
	tap("menu_main")
	check("Return to main menu (a screen that does not save: the match ends) asks nothing, keeps the log, and the main menu shows Last match", h.main_menu.visible and not h.confirm_card.visible and can_tap("last_log") and can_tap("play") and h.last_log.lines() == [line]
		and h.btn.last_log.get_meta("words") == "LAST MATCH" and h.room.letters.has("ui_last_match_label"))
	tap("last_log")
	tap("copy_log")
	check("Copy log there copies the last match (with its time, Stage 13e)", h.copied.contains(h.last_log.lines(true)[0]) and h.copied.begins_with("Sinners’ Gambit"))
	tap("close_log")
	tap("play")
	check("Play: Sin selection still offers the last match’s log", can_tap("last_log") and can_tap("deal"))
	tap("deal")
	tap("ready")
	tap("roll")
	check("until the next match’s first roll", h.last_log == null)


## The home screen's room (ui/room.gd), "you sit at the Master's table" (Ben approved the layout on 2026-11-30; the sheet
## is build/table_blockout/slot_sheet.md). The slot table gives the sheet's numbers at the three sizes; the menu's first
## child is the room; every room slot is built as a node of its name at its rect with its depth and blend, and no picture
## is missing; the tap areas sit at the ui_* rects, 44 points or more each way, below the screen's middle, in the safe
## area, and at the same rect with or without a last match and in a test or a release build (Stage 12i: the same three
## links, HOW TO PLAY, LAST MATCH and SETTINGS, in both); the lettering (the title, PLAY,
## the three links over their rule and ornament) is painted pieces in room slots, each file with its mask and of its
## slot's shape with the bleed, and the version is live text at its place; the camera drifts a slot by its depth, pushes in by 1 minus its depth and shakes every depth alike; the Master's
## motion stays inside his motion box and his foot under the table's far edge; the clock stays at zero and no particle
## emits with Reduce Motion on, while still and headless (animate off); with motion on the clock runs.
## The main menu's picture and tap areas on every kind of screen, upright (#68; Ben's cards: "Yes, build it
## (Recommended)", "Same as iPhone today (Recommended)", "Small on every screen (Recommended)", "Light all seven evenly
## (Recommended)", "Held at 13 pt (Recommended)", "Hide it there (Recommended)"; "Everything must be centered and
## aligned properly across all display orientations and sizes").
func test_room_every_size() -> void:
	var Room = preload("res://ui/room.gd")
	for device in ["iphone", "iphone17", "iphone15_max", "iphone_max", "duo_folded", "duo_open", "ipad"]:
		TableScreen.fake_device = device
		var d: Dictionary = TableScreen.DEVICES[device]
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
		h.main_menu.visible = true
		h._refresh()
		await frames()
		var room = h.room
		var tb: Dictionary = room.table
		var u: float = room.size.x / d.w   # a point of the phone, in the frame's units
		var at: Vector2 = room.get_global_rect().position
		var px: float = room.vp.size.x / room.size.x   # the room's pixels a unit
		var bad := []
		# one even scale: the screen's width, or less where its safe height is short; the picture in the middle of the screen
		var wide: float = room.size.x / room.k
		if room.k > room.size.x / Room.W + 0.0001 or absf(float(tb.left) - (Room.W - wide) / 2.0) > 0.001 or room.stage.scale.x != room.stage.scale.y:
			bad.append("scale %.4f, left %.2f" % [room.k, tb.left])
		if absf(Room.slot_of(tb, "ui_title").rect.get_center().x - Room.W / 2.0) > 0.001 or absf((room.stage.position.x + Room.W / 2.0 * room.stage.scale.x) / px - room.size.x / 2.0) > 0.5:
			bad.append("not in the middle")
		# the wreath laps the title no more than on the iPhone (his crown 6.6 under the title box's foot there)
		var lap: float = tb.anchors["crown"].y - Room.slot_of(tb, "ui_title").rect.end.y
		if lap < 6.5:
			bad.append("the crown %.1f under the title's foot" % lap)
		# what fills the screen reaches its edges; the candles one size, mirrored
		for sl in tb.slots:
			if sl.full and (absf(sl.rect.position.x - float(tb.left)) > 0.001 or absf(sl.rect.size.x - wide) > 0.01):
				bad.append("%s does not reach both edges" % sl.name)
		# #71 ("Darken behind it (Recommended)", the small iPhone and the Duo): the wall behind the title darkens there, not on
		# the taller iPhones
		var shade: float = room.wall_mat.get_shader_parameter("shade")
		if (device.begins_with("iphone") and shade != 0.0) or (device in ["duo_folded", "duo_open"] and shade < Room.TITLE_SHADE * 0.8):
			bad.append("the wall behind the title darkened by %.3f" % shade)
		# the back wall's picture: the files' own shape, never stretched, reaching past the screen for the camera's travel; the
		# windows' tops on the screen, and its light laid out by this screen's table and candles
		var wl: Dictionary = Room.wall_at(float(d.t) * u / room.k, tb.left, wide)
		var wm: ShaderMaterial = room.wall_mat
		var wt: Vector2 = (wm.get_shader_parameter("wall") as Texture2D).get_size()
		var over: float = Room.over_of(Room.slot_of(tb, "back"))
		if absf(wl.rect.size.x / wl.rect.size.y / (wt.x / wt.y) - 1.0) > 0.002:
			bad.append("the wall %s for a file of %s" % [str(wl.rect), str(wt)])
		if wl.rect.position.x > float(tb.left) - over or wl.rect.end.x < float(tb.left) + wide + over or wl.rect.position.y > -over or wl.rect.end.y < tb.table_y + over or wl.top < Room.WALL_TOP_MIN:
			bad.append("the wall %s does not cover the back" % str(wl.rect))
		var lit: Array = [(wm.get_shader_parameter("pic_at") - wl.rect.position).length(), (wm.get_shader_parameter("pic_size") - wl.rect.size).length(), wm.get_shader_parameter("top") - wl.top, wm.get_shader_parameter("table_y") - tb.table_y,
			(wm.get_shader_parameter("c0") - tb.anchors["wick left"]).length(), (wm.get_shader_parameter("c1") - tb.anchors["wick right"]).length(), wm.get_shader_parameter("step_pt") * 7.0 - wide]
		if lit.any(func(x): return absf(x) > 0.01):
			bad.append("the wall's light is not this screen's %s" % str(lit))
		var cl: Rect2 = Room.slot_of(tb, "candle_left_body").rect
		var cr: Rect2 = Room.slot_of(tb, "candle_right_body").rect
		if (cl.size - cr.size).length() > 0.001 or absf(cl.position.y - cr.position.y) > 0.001 or absf(cl.get_center().x + cr.get_center().x - Room.W) > 0.001 or cl.position.x < float(tb.left):
			bad.append("candles %s %s" % [str(cl), str(cr)])
		# the tap areas: over their drawn pieces, 44 of the phone's points or more, on the safe area, none over another
		var taps := []
		for pair in [["play", "ui_play", "ui_play_label"], ["main_rules", "ui_how_to_play", "ui_how_to_play_label"], ["last_log", "ui_last_match_log", "ui_last_match_label"], ["settings", "ui_settings", "ui_settings_label"]]:
			var g: Rect2 = h.btn[pair[0]].get_global_rect()
			var pic: Rect2 = room.nodes[pair[2]].get_global_rect()   # in the room's own pixels
			var drawn := Rect2(at + pic.position / px, pic.size / px)
			if g.size.x < 44.0 * u - 0.5 or g.size.y < 44.0 * u - 0.5:
				bad.append("%s %s pt" % [pair[0], str(g.size / u)])
			if absf(g.get_center().y - drawn.get_center().y) > 8.1 * room.k or not g.grow(1.0).has_point(drawn.get_center()):
				bad.append("%s: its tap area %s is not over its piece %s" % [pair[0], str(g), str(drawn)])
			if g.position.y < at.y + float(d.t) * u or g.end.y > at.y + room.size.y - float(d.b) * u + 1.0:
				bad.append("%s outside the safe area" % pair[0])
			for other in taps:
				if g.grow(-1.0).intersects(other):
					bad.append("%s over another tap area" % pair[0])
			taps.append(g)
		# the links' words: never under 13 of the phone's points (they are 13 of the design's in a piece 20 tall)
		for nm in Room.LABELS:
			var word: float = Room.LINK_PT * room.nodes[nm].get_global_transform().get_scale().y / px / u
			if word < Room.LINK_PT - 0.01:
				bad.append("%s %.2f pt" % [nm, word])
		# the version line: where there is a home bar's strip only, and then on the safe area
		if h.menu_version.visible != (d.b > 0.0) or (d.b > 0.0 and h.menu_version.get_global_rect().end.y > at.y + room.size.y - float(d.b) * u + 1.0):
			bad.append("the version line")
		check("main menu on %s: scale %.3f of the phone’s points, centered, the wreath over the title as on the iPhone, the wall whole behind it, the candles even, every tap area 44 pt over its piece, words 13 pt (%s)" % [device, room.k / u, "; ".join(bad.slice(0, 4))], bad.is_empty())
	TableScreen.fake_device = ""
	# the Sin pick's room has the wall with no windows (#71, "No windows there"), at the same shape; the menu's has them
	var pw: ShaderMaterial = h.pick_room.wall_mat
	check("Sin pick: its back wall is plain stone, no window and no window light; the main menu's has the windows",
		(pw.get_shader_parameter("wall") as Texture2D).resource_path == Room.WALL_PLAIN_ART and pw.get_shader_parameter("windows") == 0.0
		and (h.room.wall_mat.get_shader_parameter("wall") as Texture2D).resource_path == Room.WALL_ART and h.room.wall_mat.get_shader_parameter("windows") == 1.0
		and absf((load(Room.WALL_PLAIN_ART) as Texture2D).get_size().aspect() / (load(Room.WALL_ART) as Texture2D).get_size().aspect() - 1.0) < 0.002)
	# the files are at tools/menu_wall.py's shape and have room for the drawing (mipmaps: they are drawn smaller than they are)
	var pic: Texture2D = load(Room.WALL_ART)
	var spill: Texture2D = load(Room.WALL_SPILL_ART)
	var want: float = (Room.W + 2.0 * Room.WALL_PAD) / (Room.WALL_LOW + Room.WALL_PAD)
	check("main menu: the wall's files %s and %s have the shape ui/room.gd gives them (%.4f), the wall's with mipmaps" % [str(pic.get_size()), str(spill.get_size()), want],
		absf(pic.get_size().aspect() / want - 1.0) < 0.002 and absf(spill.get_size().aspect() / want - 1.0) < 0.004 and pic.get_image().has_mipmaps())


func test_room() -> void:
	var Room = preload("res://ui/room.gd")
	# name -> x, y, w, h, depth, blend, at 393 x 852: from build/room_tools/blockout_table.py, which wrote the sheet
	var sheet := {"back": [0, 0, 393, 852, 1, "opaque"], "chandelier": [136.5, 109, 120, 36, 0.8, "mix"], "fx_back": [0, 0, 393, 852, 0.7, "per effect"],
		"ui_title": [16, 91, 361, 104.72, 1, "mix"],
		"master": [-89, 170, 546, 546, 0.4, "mix"], "table_top": [0, 572, 393, 280, 0, "mix"], "table_light": [0, 572, 393, 280, 0, "add"],
		"ui_play_label": [86.5, 624, 220, 40, 0, "mix"], "ui_how_to_play_label": [12.45, 692, 104, 20, 0, "mix"], "ui_last_match_label": [144.5, 692, 104, 20, 0, "mix"], "ui_settings_label": [276.55, 692, 104, 20, 0, "mix"],   # #59: PLAY, the links and the version moved up, 20 apart
		"candle_left_body": [11.049, 473.000, 50.902, 145.000, 0, "mix"], "candle_left_flame": [24.825, 435.874, 23.116, 39.227, 0, "add"], "candle_left_glow": [2.410, 431.205, 70.048, 70.048, 0, "add"],
		"candle_right_body": [331.049, 473.000, 50.902, 145.000, 0, "mix"], "candle_right_flame": [342.957, 435.874, 23.116, 39.227, 0, "add"], "candle_right_glow": [320.542, 431.205, 70.048, 70.048, 0, "add"],
		"dice_five": [110, 612, 72, 72, 0, "mix"], "dice_two": [226, 630, 72, 72, 0, "mix"], "dice_skull": [172, 586, 72, 72, 0, "mix"],
		"fx_front": [0, 0, 393, 852, 0, "per effect"], "haze_dust": [0, 0, 393, 572, 0.2, "mix"], "fx_room_top": [0, 0, 393, 852, 0, "mix"],
		"ui_play": [106.5, 620, 180, 48, 0, "mix"],   # Stage 11b: PLAY's gold frame alone (Room.PLAY_FRAME); until then the dice and the word
		"ui_how_to_play": [16, 688, 116.67, 44, 0, "mix"], "ui_last_match_log": [132.67, 688, 134.78, 44, 0, "mix"], "ui_settings": [267.45, 688, 109.55, 44, 0, "mix"],   # Stage 12h: LAST MATCH centered; Stage 12i: SETTINGS in TEST NOTES' place; 0.38.0b: SETTINGS mirrors HOW TO PLAY
		"ui_version": [96.5, 752, 200, 22, 0, "mix"]}
	var anchors := {"chandelier hang": Vector2(196.5, 109), "wick left": Vector2(37.434, 473.233), "wick right": Vector2(355.566, 473.233), "dice five": Vector2(146, 648), "dice two": Vector2(262, 666), "dice skull": Vector2(208, 622), "link 0": Vector2(64.45, 710), "link 1": Vector2(196.5, 710), "link 2": Vector2(328.55, 710), "crown": Vector2(184.547, 202.279), "eye socket L": Vector2(167.04, 270.118), "eye socket R": Vector2(203.695, 270.118), "fiddle": Vector2(239.257, 365.313), "bow hand": Vector2(92.088, 500.445)}
	var t0: Dictionary = Room.layout(59.0, 34.0, 852.0)
	var off := []
	for name in sheet:
		var sl: Dictionary = Room.slot_of(t0, name)
		var w: Array = sheet[name]
		if sl.is_empty() or absf(sl.rect.position.x - w[0]) > 0.01 or absf(sl.rect.position.y - w[1]) > 0.01 or absf(sl.rect.size.x - w[2]) > 0.01 or absf(sl.rect.size.y - w[3]) > 0.01:
			off.append("%s %s" % [name, str(sl.get("rect", "missing"))])
		elif sl.room and (absf(sl.depth - w[4]) > 0.0001 or (w[5] != "per effect" and sl.blend != w[5])):
			off.append("%s depth %s blend %s" % [name, str(sl.depth), sl.blend])
	for name in anchors:
		if not t0.anchors.has(name) or (t0.anchors[name] - anchors[name]).length() > 0.01:
			off.append("anchor %s %s" % [name, str(t0.anchors.get(name, "missing"))])
	var mo: Rect2 = Rect2(-94.718, 155.81, 557.435, 560.19)   # the sheet's motion box (it leaves out what his corners rise and dip as he sways)
	check("room: the slot table gives the sheet’s rects, depths and blends at 393 x 852 (28 slots, 14 anchors; %s)" % "; ".join(off.slice(0, 5)), off.is_empty() and t0.slots.size() == 28 and sheet.size() == 28
		and t0.anchors.size() == 14 and anchors.size() == 14 and t0.motion.grow(0.01).encloses(mo) and t0.motion.size.x - mo.size.x < 1.0 and t0.motion.size.y - mo.size.y < 6.0
		and t0.table_y == 572.0 and t0.mid == 426.0 and Room.slot_of(t0, "table_top").src == Room.ART + "table_top.png" and Room.slot_of(t0, "dice_five").turn == -14.0)
	# Stage 12i: every build has the same three links (the release build's pair is gone): layout() has no switch for it
	# the sheet's lines for each size, in that device's own points: the table's far edge, Play's tap area (w, h, top: grown
	# past the sheet's to take in the dice at rest, turned, since 2026-12-03), the
	# three links (w, w, w, h, top; 0.38.0b fault 7: SETTINGS mirrors HOW TO PLAY, so the last two widths moved 3.3 pt), the wicks (left, right), the crown, the title's bottom
	var lines := {"iphone": [572, 180, 48, 620, 116.7, 134.8, 109.6, 44, 688, 473, 473, 202, 196], "iphone17": [588, 184, 49, 637.5, 119.3, 137.9, 112.1, 45, 707, 487, 487, 210, 202],
		"iphone_max": [647, 202, 54, 700.3, 130.6, 150.9, 122.7, 49, 776.5, 536, 536, 233, 215]}
	for device in TableScreen.SUPPORTED:
		var d: Dictionary = TableScreen.DEVICES[device]
		var u: float = d.w / 393.0
		var tb: Dictionary = Room.layout(d.t / u, d.b / u, d.h / u)
		var play: Rect2 = Room.slot_of(tb, "ui_play").rect
		var l0: Rect2 = Room.slot_of(tb, "ui_how_to_play").rect
		var l1: Rect2 = Room.slot_of(tb, "ui_last_match_log").rect
		var l2: Rect2 = Room.slot_of(tb, "ui_settings").rect
		var got := [tb.table_y * u, play.size.x * u, play.size.y * u, play.position.y * u, l0.size.x * u, l1.size.x * u, l2.size.x * u, l0.size.y * u, l0.position.y * u,
			tb.anchors["wick left"].y * u, tb.anchors["wick right"].y * u, tb.anchors["crown"].y * u, Room.slot_of(tb, "ui_title").rect.end.y * u]
		var diff := []
		for i in got.size():
			if absf(got[i] - lines[device][i]) > 0.5001:
				diff.append("%d: %.1f, sheet %s" % [i, got[i], str(lines[device][i])])
		# what the layout must hold at every supported size: everything tapped is 44 points or more each way, below the
		# screen's middle and above the safe bottom; the title ends above the Master's eyes; the links meet without a gap or an overlap
		var rules := []
		for nm in ["ui_play", "ui_how_to_play", "ui_last_match_log", "ui_settings"]:
			var r: Rect2 = Room.slot_of(tb, nm).rect
			if r.size.x * u < 44.0 or r.size.y * u < 44.0 or r.position.y < tb.mid or r.end.y > d.h / u - d.b / u + 0.001 or r.position.x < 0.0 or r.end.x > 393.0:
				rules.append("%s %s" % [nm, str(r)])
		# the flames: one height, a mirrored pair (#66, Ben's card "Small on every screen (Recommended)"; until then the left
		# candle was the taller one and its flame had to stand above the screen's middle)
		if absf(tb.anchors["wick left"].y - tb.anchors["wick right"].y) > 0.001 or absf(tb.anchors["wick left"].x + tb.anchors["wick right"].x - Room.W) > 0.001:
			rules.append("the candles are not a mirrored pair")
		# Stage 11b's check that no resting die's middle is in Play's tap area is gone: since #59 no dice rest on the table and
		# PLAY sits where they were (Ben's card "Drop the die checks (Recommended)")
		if absf(l0.end.x - l1.position.x) > 0.001 or absf(l1.end.x - l2.position.x) > 0.001:
			rules.append("the links do not meet")
		if Room.slot_of(tb, "ui_title").rect.position.y < d.t / u or Room.slot_of(tb, "ui_version").rect.end.y > d.h / u - d.b / u + 0.001:
			rules.append("the title or the version outside the safe area")
		check("room at %s: the sheet’s numbers for this size (%s), every tap area 44 points or more, below the middle, in the safe area (%s)" % [device, "; ".join(diff), "; ".join(rules)], diff.is_empty() and rules.is_empty())
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		var d: Dictionary = TableScreen.DEVICES[device]
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
		h.main_menu.visible = true
		h._refresh()
		await frames()
		var room = h.room
		var kp: float = 1080.0 / 393.0   # the frame's units a point
		var u: float = d.w / 393.0
		var want: Dictionary = Room.layout(d.t / u, d.b / u, tall_of(device) / kp)   # the test frame's height is a whole number of units
		check("room at %s: the menu’s first child is the room, on screen, laid out from this phone’s safe top and bottom" % device, h.main_menu.get_child(0) == room and room.get_script() == Room
			and room.is_visible_in_tree() and room.active and (room.get_global_rect().size - Vector2(1080, tall_of(device))).length() < 1.5
			and (Room.slot_of(room.table, "ui_play").rect.position - Room.slot_of(want, "ui_play").rect.position).length() < 0.05
			and (Room.slot_of(room.table, "master").rect.position - Room.slot_of(want, "master").rect.position).length() < 0.05)
		var bad := []
		var n_room := 0
		var order := []
		for sl in room.table.slots:
			if not sl.room:
				continue
			n_room += 1
			var n: Control = room.nodes.get(sl.name)
			if n == null or not is_instance_valid(n) or n.name != sl.name:
				bad.append("%s not built" % sl.name)
				continue
			order.append(room.rigs[sl.name].get_index())
			if (n.position - sl.rect.position).length() > 0.01 or (n.size - sl.rect.size).length() > 0.01 or n.get_meta("depth") != sl.depth or n.get_meta("blend") != sl.blend:
				bad.append("%s %s depth %s %s" % [sl.name, str(Rect2(n.position, n.size)), str(n.get_meta("depth")), n.get_meta("blend")])
			if absf(n.rotation - deg_to_rad(sl.turn)) > 0.0001 and sl.name != "master" and not sl.name.ends_with("_flame"):
				bad.append("%s turned %.1f" % [sl.name, rad_to_deg(n.rotation)])
			if sl.src != "" and not ResourceLoader.exists(sl.src):
				bad.append("%s: no file %s" % [sl.name, sl.src])
			# where it is drawn: its pivot (a turn does not move it) at its place in the room's own pixels
			if (n.get_global_transform() * n.pivot_offset - (sl.rect.position + n.pivot_offset) * room.stage.scale.x).length() > 0.5:
				bad.append("%s drawn at %s" % [sl.name, str(n.get_global_transform() * n.pivot_offset / room.stage.scale.x)])
		var sorted := order.duplicate()
		sorted.sort()
		check("room at %s: every room slot is a node of its name at its rect, with its depth, blend and turn, drawn in the table’s order, and no picture is missing (%d slots; %s; missing %s)" % [device, n_room, "; ".join(bad.slice(0, 4)), str(room.missing)],
			bad.is_empty() and n_room == 23 and order == sorted and room.missing.is_empty() and room.rigs.table_top.get_index() > room.rigs.master.get_index()
			# the title behind the Master; PLAY on the table, under its pools, the candles and the dice; the three links after
			# the vignette, so it does not darken them (Ben, 2026-12-01: "Lift edge darkening"), and nothing after them
			and room.rigs.ui_title.get_index() < room.rigs.master.get_index() and room.rigs.ui_play_label.get_index() > room.rigs.table_top.get_index()
			and room.rigs.ui_play_label.get_index() < room.rigs.table_light.get_index() and room.rigs.table_light.get_index() < room.rigs.dice_five.get_index()
			and room.rigs.ui_how_to_play_label.get_index() == room.rigs.fx_room_top.get_index() + 1 and room.rigs.ui_last_match_label.get_index() == room.rigs.fx_room_top.get_index() + 2
			and room.rigs.ui_settings_label.get_index() == room.rigs.fx_room_top.get_index() + 3 and room.rigs.ui_settings_label.get_index() == room.stage.get_child_count() - 1)
		var out := []
		var ms: Control = room.nodes.master
		var edge: float = room.table.table_y
		for step in 200:
			room.clock = step * 0.24   # 48 s: every period of his motion, more than once
			room._apply()
			for c in [Vector2.ZERO, Vector2(ms.size.x, 0), ms.size, Vector2(0, ms.size.y)]:
				var p: Vector2 = ms.get_transform() * c
				var low: bool = c.y > 0.0
				# his top corners stay in the box; his bottom corners stay under the table's far edge, which hides his cut edge
				if (not room.table.motion.grow(0.01).has_point(p) or (low and p.y < edge + 100.0)) and out.size() < 3:
					out.append("%.1f s: %s" % [room.clock, str(p)])
		room.clock = 0.0
		room._apply()
		check("room at %s: the Master’s sway, breath and rise stay inside his motion box %s, his foot 100 points or more under the table’s far edge (%s)" % [device, str(room.table.motion), "; ".join(out)], out.is_empty())
		var ui_bad := []
		var o: Vector2 = h.global_position
		for pair in [["play", "ui_play"], ["main_rules", "ui_how_to_play"], ["last_log", "ui_last_match_log"], ["settings", "ui_settings"]]:
			var r: Rect2 = Room.slot_of(want, pair[1]).rect
			if not h.btn.has(pair[0]):
				ui_bad.append("no %s" % pair[0])
				continue
			var g: Rect2 = h.btn[pair[0]].get_global_rect()
			if (g.position - r.position * kp).length() > 1.0 or (g.size - r.size * kp).length() > 1.0:
				ui_bad.append("%s at %s, not %s" % [pair[0], str(g), str(Rect2(r.position * kp, r.size * kp))])
			if g.size.y < 44.0 * kp - 0.5 or g.size.x < 44.0 * kp - 0.5 or not Rect2(o, h.size).grow(0.5).encloses(g) or g.position.y < tall_of(device) / 2.0:
				ui_bad.append("%s under 44 points, outside the safe area or above the middle" % pair[0])
			if not (h.btn[pair[0]].get_theme_stylebox("normal") is StyleBoxEmpty):
				ui_bad.append("%s has a box" % pair[0])
		check("room at %s: Play’s tap area, How to play, Last match and Settings at their rects, 44 points or more, in the safe area, below the middle, no boxes; Last match off with no last match; no tap area has words of its own (%s)" % [device, "; ".join(ui_bad)],
			ui_bad.is_empty() and h.btn.last_log.disabled and h.btn.play.text == "" and h.btn.main_rules.text == "" and h.btn.last_log.text == "" and h.btn.settings.text == "")
		# the lettering (Ben, 2026-11-30: "A, gilded"): painted pieces in the room's slots. Each piece's picture is its
		# slot's rect with the bleed, its file has that shape, and its mask is a file of the same size beside it
		var letter_bad := []
		var link_keys := ["main_rules", "last_log", "settings"]
		for nm in ["ui_title", "ui_play_label"] + Room.LABELS:
			var sl: Dictionary = Room.slot_of(room.table, nm)
			if not room.letters.has(nm) or sl.is_empty():
				letter_bad.append("no piece %s" % nm)
				continue
			var lt: Dictionary = room.letters[nm]
			var pic: TextureRect = lt.pic
			var mask = lt.mat.get_shader_parameter("mask")
			var mask_at: String = str(sl.src).trim_suffix(".png") + "_mask.png"
			if sl.src != Room.ART + nm + ".png" or pic.texture == null or mask == null or not ResourceLoader.exists(mask_at) or mask != load(mask_at) or mask.get_size() != pic.texture.get_size():
				letter_bad.append("%s: its file or its mask (%s)" % [nm, sl.src])
				continue
			if (pic.position + Vector2.ONE * Room.LETTER_BLEED).length() > 0.001 or (pic.size - sl.rect.size - Vector2.ONE * Room.LETTER_BLEED * 2.0).length() > 0.001 or lt.look.get_parent() != room.nodes[nm] or pic.get_parent() != lt.look:
				letter_bad.append("%s: its picture at %s" % [nm, str(Rect2(pic.position, pic.size))])
			var shape: float = pic.texture.get_width() / float(pic.texture.get_height())
			if absf(shape / (pic.size.x / pic.size.y) - 1.0) > 0.005:
				letter_bad.append("%s: its file is %d x %d, not the shape of its slot with the bleed (%s)" % [nm, pic.texture.get_width(), pic.texture.get_height(), str(pic.size)])
			if not (lt.mat is ShaderMaterial) or lt.mat.shader.code != Room.LETTER_SHADER or pic.material != lt.mat or pic.modulate != Color.WHITE or lt.mat.get_shader_parameter("size_pt") != pic.size:
				letter_bad.append("%s: not lit by the lettering’s shader" % nm)
			# the glint looks toward the two wicks, from the picture's own corner
			if (lt.mat.get_shader_parameter("c0") - (room.table.anchors["wick left"] - sl.rect.position + Vector2.ONE * Room.LETTER_BLEED)).length() > 0.001 or lt.mat.get_shader_parameter("glint") != Room.GLINT or lt.mat.get_shader_parameter("level0") != 1.0 or not room.letter_mats.has(lt.mat):
				letter_bad.append("%s: its glint" % nm)
			var is_link: bool = Room.LABELS.has(nm)
			# what a press moves turns about the piece's tap area's center; the title is not tapped
			var tap: String = Room.LETTER_TAP.get(nm, "")
			if lt.tap != tap or (tap != "" and (lt.look.pivot_offset - (Room.slot_of(room.table, tap).rect.get_center() - sl.rect.position)).length() > 0.001) or (nm == "ui_title") != (tap == ""):
				letter_bad.append("%s: its press does not turn about its tap area’s center" % nm)
			# a link's gain is the room's own number for it: never under its file's own light, and never over Ben's mark;
			# the title has its own measured gain (Room.TITLE_GAIN; Ben, 2026-12-01), PLAY none
			# (2026-12-01: no link's gain above 1.3)
			if (lt.rule != null) != is_link or (is_link and (lt.gain != Room.LINK_GAIN[nm] or lt.gain < 1.0 or lt.gain > Room.LINK_GAIN_MOST)) or (not is_link and lt.gain != (Room.TITLE_GAIN if nm == "ui_title" else 1.0)) or Room.TITLE_GAIN < 1.0 or lt.mat.get_shader_parameter("gain") != lt.gain:
				letter_bad.append("%s: its rule or its level (gain %s)" % [nm, str(lt.gain)])
			# a piece's file has more pixels than the screen draws (a link's and PLAY's about three times, the title's
			# nearly twice): it has mipmaps and is drawn with them, or its light changes more with the screen's size
			# (Room.LINK_GAIN; the links from 2026-12-01, PLAY and the title too by Ben's word after round 5)
			if pic.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS or not pic.texture.get_image().has_mipmaps() or not mask.get_image().has_mipmaps():
				letter_bad.append("%s: not drawn with mipmaps, or its file or its mask has none" % nm)
			if is_link:
				var i: int = Room.LABELS.find(nm)
				var area: Rect2 = Room.slot_of(room.table, Room.LINKS[i]).rect
				var anchor: Vector2 = room.table.anchors["link %d" % i]
				var is_off: bool = h.btn[link_keys[i]].disabled
				var rule: TextureRect = lt.rule
				var rr := Rect2(sl.rect.position + rule.position, rule.size)
				# the piece centered on the link's anchor, in its tap area's rows; its rule and ornament under the word, in the tap area
				if absf(sl.rect.get_center().x - anchor.x) > 0.001 or sl.rect.position.y < area.position.y or sl.rect.end.y > area.end.y:
					letter_bad.append("link %s at %s" % [nm, str(sl.rect)])
				if rule.texture != load(Room.RULE_ART) or absf(rr.get_center().x - anchor.x) > 0.001 or (rr.size - Room.LINK_RULE.size).length() > 0.001 or rr.position.y < sl.rect.end.y - 0.001 or not area.grow(0.001).encloses(rr) or rule.get_parent() != lt.look:
					letter_bad.append("link %s: its rule at %s" % [nm, str(rr)])
				# off: dimmed by the shader, and no rule and ornament
				if room.links_off.has(nm) != is_off or rule.visible == is_off or lt.mat.get_shader_parameter("dim") != (Room.LINK_OFF_DIM if is_off else 1.0):
					letter_bad.append("link %s: its dimming or its rule does not say whether it is off" % nm)
			elif lt.mat.get_shader_parameter("dim") != 1.0:
				letter_bad.append("%s is dimmed" % nm)
		var title_at: Rect2 = Room.slot_of(room.table, "ui_title").rect
		# PLAY's inked letters (its file's opaque part) inside its tap area, the gold frame (Stage 11b)
		var play_pic: Control = room.letters.ui_play_label.pic
		var play_ink: Rect2 = play_pic.get_meta("inked", Rect2())
		var play_at := Rect2(Room.slot_of(room.table, "ui_play_label").rect.position + play_pic.position + play_ink.position, play_ink.size)
		if title_at.end.y > room.table.anchors["eye socket L"].y or play_ink.size.x <= 0.0 or not Room.slot_of(room.table, "ui_play").rect.grow(0.001).encloses(play_at):
			letter_bad.append("the title ends under the Master’s eyes, or PLAY is outside its tap area")
		# the shine is measured across PLAY's inked width, read from the file: inside the picture and narrower than it
		var inked: Rect2 = room.letters.ui_play_label.pic.get_meta("inked", Rect2())
		var play_mat: ShaderMaterial = room.letters.ui_play_label.mat
		if inked.size.x <= 0.0 or inked.size.x >= room.letters.ui_play_label.pic.size.x or inked.position.x <= 0.0 or play_mat.get_shader_parameter("shine_left") != inked.position.x or play_mat.get_shader_parameter("shine_wide") != inked.size.x:
			letter_bad.append("the shine’s width is not PLAY’s inked width (%s)" % str(inked))
		var vr: Rect2 = Room.slot_of(want, "ui_version").rect
		if h.menu_version.text != "Version %s" % h.Version.VERSION or (h.menu_version.get_global_rect().position - vr.position * kp).length() > 1.0 or h.menu_version.get_theme_color("font_color") != h.VERSION_INK:
			letter_bad.append("the version (its words, its place, or not its own color)")
		# the version: EB Garamond at 13 points (Ben, 2026-11-30)
		var vf: Font = h.menu_version.get_theme_font("font")
		if not (vf is FontVariation and (vf.base_font == h.GARAMOND_FILE or (vf.base_font is FontVariation and vf.base_font.base_font == h.GARAMOND_FILE))) or absf(h.menu_version.get_theme_font_size("font_size") - h.VERSION_PT * kp) > 0.75 or h.VERSION_PT != 13.0:
			letter_bad.append("the version is not EB Garamond 13 pt (%d units)" % h.menu_version.get_theme_font_size("font_size"))
		check("room at %s: the title, PLAY and the three links are painted pieces in their slots, each picture its slot’s rect with the bleed, its file that shape, its mask beside it, lit by the lettering’s shader; the links centered on their anchors over the rule and ornament (the off link dimmed, with none); the version live text at its place (%s)" % [device, "; ".join(letter_bad.slice(0, 4))],
			letter_bad.is_empty() and room.letters.size() == 5 and Room.LINK_OFF_DIM < 1.0 and Room.LINK_OFF_DIM > 0.0 and Room.LETTER_BLEED > 0.0)
		# nothing moves between states (requirement 46): every tap area and every piece of lettering has the same rect with
		# or without a last match, and (Stage 12i) in a test build and a release build alike: the same three links in both
		var moved := []
		var first := {}
		for st in [[false, true], [true, true], [false, false], [true, false]]:
			TableScreen.test_notes = st[1]
			h.last_log = h.log if st[0] else null
			h._refresh()
			await frames()
			var want_b: Dictionary = Room.layout(d.t / u, d.b / u, tall_of(device) / kp)
			# a painted piece's rect is where its picture is drawn, in the room's own pixels
			var now := {"title": h.room.letters.ui_title.pic.get_global_rect(), "PLAY": h.room.letters.ui_play_label.pic.get_global_rect(), "version": h.menu_version.get_global_rect()}
			var key_i := 0
			for key in ["play", "main_rules", "last_log", "settings"]:
				if h.btn.has(key):
					now["tap " + key] = h.btn[key].get_global_rect()
				if key != "play":
					if h.room.letters.has(Room.LABELS[key_i]):
						now["word " + key] = h.room.letters[Room.LABELS[key_i]].pic.get_global_rect()
					key_i += 1
			if first.is_empty():
				first = now
			for key in ["tap play", "tap main_rules", "tap last_log", "tap settings", "word main_rules", "word last_log", "word settings", "title", "PLAY", "version"]:
				if not now.has(key) or (now[key].position - first[key].position).length() > 0.01 or (now[key].size - first[key].size).length() > 0.01:
					moved.append("%s: %s is %s, was %s" % [str(st), key, str(now.get(key, "missing")), str(first[key])])
			if h.room.letters.has("ui_test_notes_label") or h.btn.has("notes") or h.btn.last_log.disabled == st[0] or h.room.letters.ui_last_match_label.rule.visible != st[0] or h.room.links_off.has("ui_last_match_label") == st[0] or can_tap("last_log") != st[0] or not can_tap("settings"):
				moved.append("%s: the wrong links are on" % str(st))
			# each link's tap area at its rect, its word centered on its anchor
			var link_keys_b := ["main_rules", "last_log", "settings"]
			for i in 3:
				var lr: Rect2 = Room.slot_of(want_b, Room.LINKS[i]).rect
				var lg: Rect2 = now["tap " + link_keys_b[i]]
				if (lg.position - lr.position * kp).length() > 1.0 or (lg.size - lr.size * kp).length() > 1.0 or absf(now["word " + link_keys_b[i]].get_center().x / h.room.stage.scale.x - want_b.anchors["link %d" % i].x) > 0.01:
					moved.append("%s: link %d at %s, not %s" % [str(st), i, str(lg), str(Rect2(lr.position * kp, lr.size * kp))])
				if lg.size.x < 44.0 * kp - 0.5 or lg.size.y < 44.0 * kp - 0.5 or not Rect2(o, h.size).grow(0.5).encloses(lg):
					moved.append("%s: link %d under 44 points or outside the safe area" % [str(st), i])
			if Room.slot_of(h.room.table, "ui_settings").is_empty() or not Room.slot_of(h.room.table, "ui_test_notes").is_empty():
				moved.append("%s: the room’s table has no SETTINGS link, or has TEST NOTES" % str(st))
		TableScreen.test_notes = true
		h.last_log = null
		h._refresh()
		check("room at %s: with or without a last match, in a test build and a release build, nothing moves: the same three links, HOW TO PLAY, LAST MATCH and SETTINGS (Stage 12i), Play, the title and the version where they were; Last match is on only with a last match; no Test notes link (%s)" % [device, "; ".join(moved.slice(0, 3))], moved.is_empty())
		var marks_bad := []
		for name in room.marks:
			if (room.anchor_at(name) - room.table.anchors[name] * room.k).length() > 0.5:
				marks_bad.append(name)
		check("room at %s: the 11 room anchors are nodes at their places (%s)" % [device, ", ".join(marks_bad)], marks_bad.is_empty() and room.marks.size() == 11 and room.marks.has("dice skull") and not room.marks.has("link 0"))
	TableScreen.fake_device = ""
	# the clock: at zero and no particle while nothing may move; running with motion on
	await screen([], 1, true)
	h.main_menu.visible = true
	h._refresh()
	await frames(4)
	var room = h.room
	check("room, headless (animate off, as while still): the clock at zero, not running, no particle emits, glow off", room.clock == 0.0 and not room.running and room.hold and not room.dust.emitting and not room.dust.visible
		and not room.is_processing() and not room.glow and not room.vp.use_hdr_2d)
	# the light, as the code sets it (headless draws nothing: the drawn brightness is measured by tools/room_shots.gd,
	# build/room_shots/brightness.txt): the arcade dim and sinking to black toward its lower end, the Master dimmed and lit
	# by the two candles, three pools on the table with the dice's the strongest, a shadow under each die, the vignette
	var tl: ShaderMaterial = room.nodes.table_light.get_child(0).material
	var mm: ShaderMaterial = room.nodes.master.get_child(0).material
	var bw: ShaderMaterial = room.wall_mat
	var shadows := true
	for nm in ["dice_five", "dice_two", "dice_skull"]:
		shadows = shadows and room.nodes[nm].get_child(0).name == "shadow" and room.nodes[nm].get_child(1) is TextureRect
	# each candle's contact shadow: under its base, on the table (below its far edge), wider than the base, drawn before the body
	var contact := true
	for nm in ["candle_left_body", "candle_right_body"]:
		var cn: Control = room.nodes[nm]
		var sh: Control = cn.get_child(0)
		contact = contact and sh.name == "shadow" and cn.get_child(1) is TextureRect and sh.material.get_shader_parameter("strength") == Room.CANDLE_SHADOW
		contact = contact and sh.size.x > cn.size.x and absf(sh.position.x + sh.size.x / 2.0 - cn.size.x / 2.0) < 0.001 and cn.position.y + sh.position.y > room.table.table_y and sh.position.y + sh.size.y > cn.size.y
	var pool_code: String = tl.shader.code
	check("room, the light: the back wall shown whole; the Master at %.2f away from the candles, and lit from below over his picture’s level from his eyes (none) down to the table’s far edge (the most); a contact shadow under each candle’s base; the table’s pools, the dice’s (0.5) over the candles’ (0.2), added; a shadow under each die; the vignette; the two candle-lit materials at level 1 in the still frame" % [Room.MASTER_DIM],
		bw.get_shader_parameter("shown") == 1.0 and mm.get_shader_parameter("dim") == Room.MASTER_DIM and Room.MASTER_DIM < 1.0
		and mm.get_shader_parameter("boost") == Room.MASTER_BOOST and Room.MASTER_BOOST > 0.0 and absf(mm.get_shader_parameter("rise_from") - Room.MARKS["eye socket L"].y / 998.0) < 0.0001
		and absf(mm.get_shader_parameter("rise_to") - (room.table.table_y - Room.slot_of(room.table, "master").rect.position.y) / Room.MASTER_PT) < 0.0001 and contact
		and (mm.get_shader_parameter("c0") - (room.table.anchors["wick left"] - Room.slot_of(room.table, "master").rect.position)).length() < 0.001
		and tl.get_shader_parameter("dice_at") == Room.DICE_POOL and pool_code.contains("dice_level = 0.5") and pool_code.contains("candle_level = 0.2") and pool_code.contains("blend_add")
		and room.candle_mats.size() == 2 and room.candle_mats.has(tl) and room.candle_mats.has(mm) and tl.get_shader_parameter("level0") == 1.0 and mm.get_shader_parameter("level1") == 1.0
		and shadows and room.nodes.fx_room_top.get_child(0).name == "vignette" and room.nodes.back.get_child(0).material is ShaderMaterial)
	# the links' gains (Room.LINK_GAIN): one for each link's piece, set by measurement, from 1 (the file's own light) to
	# Ben's mark (2026-12-01: no link's gain above 1.3). The vignette is not made up for: the links are drawn after it.
	# Headless draws nothing: the drawn contrast and the links' light against each other are measured by
	# tools/room_shots.gd and build/room_tools/menu_contrast.py (build/room_shots/contrast.txt).
	var gains_ok: bool = Room.LINK_GAIN.size() == Room.LABELS.size() and Room.LINK_GAIN_MOST == 1.3
	for nm in Room.LABELS:
		gains_ok = gains_ok and Room.LINK_GAIN.has(nm) and Room.LINK_GAIN[nm] >= 1.0 and Room.LINK_GAIN[nm] <= Room.LINK_GAIN_MOST
	check("room, the links’ gains: one for each of the three links, from 1 to %.1f (%s)" % [Room.LINK_GAIN_MOST, str(Room.LINK_GAIN)], gains_ok)
	# the camera's offset is a fraction of a point; the engine rounds a Control's drawn origin to a whole unit while its
	# viewport snaps Controls to pixels, so the room's viewport must not (the window's keeps the default). Headless draws
	# nothing: the drawn pixels are measured by tools/room_shots.gd -- snap=1 (build/room_shots/snap_check.txt).
	room.clock = 2.0
	room._apply()
	var rig_at: Vector2 = room.rigs.master.position
	var want_at: Vector2 = room.cam * 0.4
	check("room: a rig follows a fractional camera offset (the master’s rig at %s for a camera at %s), and the room’s viewport does not snap Controls to whole units (the window’s still does)" % [str(rig_at), str(room.cam)],
		not room.vp.gui_snap_controls_to_pixels and root.gui_snap_controls_to_pixels and (rig_at - want_at).length() < 0.0001
		and absf(rig_at.x - roundf(rig_at.x)) > 0.05 and absf(rig_at.y - roundf(rig_at.y)) > 0.05)
	# the camera's rule: the drift by depth (the table and what stands on it do not drift, the arcade most)
	var c_mid := Vector2(Room.W / 2.0, room.size.y / room.k / 2.0)
	var still_rigs := true
	for nm in ["table_top", "table_light", "ui_play_label", "ui_how_to_play_label", "ui_last_match_label", "ui_settings_label", "candle_left_body", "candle_right_flame", "dice_five", "dice_two", "dice_skull", "fx_front", "fx_room_top"]:
		still_rigs = still_rigs and room.rigs[nm].position == Vector2.ZERO and room.rigs[nm].scale == Vector2.ONE
	check("room, the drift: a depth 0 slot does not move (the table, and PLAY and the links on it), a depth 1 slot moves by the whole drift %s (the arcade, and the title with it), the Master by 0.4 of it" % str(room.cam),
		still_rigs and room.cam.length() > 1.0 and (room.rigs.back.position - room.cam).length() < 0.0001 and (room.rigs.ui_title.position - room.cam).length() < 0.0001 and Room.TITLE_DEPTH == 1.0)
	# ... the push-in at its full: by 1 minus depth, about the screen's center
	room.push_at = room.clock - Room.PUSH_S
	room._apply()
	var z0: float = room.rigs.table_top.scale.x
	var zm: float = room.rigs.master.scale.x
	check("room, the push-in at its full: the table (depth 0) grows by %.3f about the screen’s center, the arcade (depth 1) not at all, the Master by 0.6 of it (%.4f)" % [z0 - 1.0, zm],
		room.push == 1.0 and absf(z0 - (1.0 + Room.PUSH)) < 0.00001 and (room.rigs.table_top.position - c_mid * (1.0 - z0)).length() < 0.0001
		and room.rigs.back.scale == Vector2.ONE and (room.rigs.back.position - room.cam).length() < 0.0001
		and room.rigs.ui_title.scale == Vector2.ONE and room.rigs.ui_play_label.scale == room.rigs.table_top.scale and room.rigs.ui_play_label.position == room.rigs.table_top.position
		and absf(zm - (1.0 + Room.PUSH * 0.6)) < 0.00001 and (room.rigs.master.position - (c_mid * (1.0 - zm) + room.cam * 0.4)).length() < 0.0001)
	room.push_at = -1.0
	# the windows' light (#70, "Nearly still, each its own"): held (Reduce Motion, still, headless) every window is at rest;
	# with the clock running each wavers by itself, never by more than WALL_SWING
	var at_rest: bool = Array(room.window_light(5.0)) == [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
	room.running = true
	var most := 0.0
	var alike := false
	for i in 200:
		var lv: Array = Array(room.window_light(i * 0.31))
		for x in lv:
			most = maxf(most, absf(x - 1.0))
		alike = alike or lv.all(func(x): return absf(x - lv[0]) < 0.0001)
	room.running = false
	check("room, the windows’ light: at rest while held (Reduce Motion); running, each of the seven on its own, at most %.3f from its rest (%.3f)" % [Room.WALL_SWING, most], at_rest and most > Room.WALL_SWING * 0.5 and most <= Room.WALL_SWING + 0.0001 and not alike)
	# the Master is read from his own frame only: past its edge lies the frame above, which drew a line over the title
	var cell: Vector4 = mm.get_shader_parameter("cell")
	var him: AtlasTexture = room.nodes.master.get_child(0).texture
	check("room: the Master’s shader is told the frame he shows (%s), so nothing of the next frame is drawn" % str(cell),
		(Vector2(cell.x, cell.y) * him.atlas.get_size() - him.region.position).length() < 0.01 and (Vector2(cell.z, cell.w) * him.atlas.get_size() - him.region.size).length() < 0.01 and mm.shader.code.contains("inside(UV"))
	# ... a shake: the same at every depth
	room.trauma = 1.0
	room._apply()
	check("room, a shake: every slot moves by the same %s (the table, the Master less his drift, the arcade less its drift), 4 points at the most" % str(room.jolt),
		room.jolt.length() > 0.01 and absf(room.jolt.x) <= Room.SHAKE and absf(room.jolt.y) <= Room.SHAKE and (room.rigs.table_top.position - room.jolt).length() < 0.0001
		and (room.rigs.master.position - room.cam * 0.4 - room.jolt).length() < 0.0001 and (room.rigs.back.position - room.cam - room.jolt).length() < 0.0001)
	# the overscan: a full-screen slot's picture covers the screen at the far end of its travel
	var thin := []
	for sl in room.table.slots:
		if sl.room and sl.full and room.nodes[sl.name].get_child_count() > 0 and (room.nodes[sl.name].get_child(0) is ColorRect or room.nodes[sl.name].get_child(0) is TextureRect):
			var art: Control = room.nodes[sl.name].get_child(0)
			# the table's painted top keeps its file's shape (never stretched) and is the room's table_pic
			if sl.name == "table_top" and (art != room.table_pic or art.texture == null or absf(art.size.y / art.size.x - art.texture.get_height() / float(art.texture.get_width())) > 0.001):
				thin.append("table_top: not its file’s shape")
			var travel: float = Room.DRIFT * sl.depth + Room.SHAKE
			var top_free: bool = sl.name == "table_top" or sl.name == "table_light"   # its far edge is its own top
			if art.position.x > -travel + 0.001 or art.position.x + art.size.x < sl.rect.size.x + travel - 0.001 or art.position.y + art.size.y < sl.rect.size.y + travel - 0.001 or (not top_free and art.position.y > -travel + 0.001) or (top_free and art.position.y != 0.0):
				thin.append(sl.name)
	check("room: every full-screen slot’s picture reaches past its rect by its travel (drift by depth, plus the shake); the table’s far edge is its own top, and its painted top is there in its file’s shape (%s)" % ", ".join(thin), thin.is_empty() and room.table_pic != null and room.nodes.table_top.get_child(0) == room.table_pic)
	room.trauma = 0.0
	room.clock = 0.0
	room._apply()
	# Reduce Motion read from the engine: its answer is an int (1 on, 0 off, -1 unknown, as on every iPhone in Godot 4.7);
	# taken as a bool, -1 was on, and build 157 held the whole menu still on an iPhone with Reduce Motion off
	var answer: int = DisplayServer.accessibility_should_reduce_animation()
	var was_fake: bool = TableScreen.fake_reduce
	TableScreen.fake_reduce = false
	h.reduce_motion = true
	h._read_reduce_motion()
	var read_now: bool = h.reduce_motion
	TableScreen.fake_reduce = was_fake
	check("Reduce Motion: only the engine’s 1 is on; 0 and -1 (unknown, every iPhone) are off; read here as %s from the engine’s %d" % [read_now, answer],
		TableScreen.reduce_from(1) and not TableScreen.reduce_from(0) and not TableScreen.reduce_from(-1) and read_now == (answer == 1))
	# the menu's fade-in: with Reduce Motion on the title and buttons are there on the first frame; with it off they fade
	h.main_menu.visible = false
	h._refresh()
	h.animate = true
	h.reduce_motion = true
	h.main_menu.visible = true
	h._refresh()
	var a_first: float = room.text_alpha()
	await frames(2)
	check("menu, Reduce Motion on: the lettering is at alpha 1 on the first frame and stays there (%.2f, then %.2f)" % [a_first, room.text_alpha()], a_first == 1.0 and room.text_alpha() == 1.0 and room.play_alpha() == 1.0 and room.fade_at == -1.0 and h.menu_version.modulate.a == 1.0)
	h.main_menu.visible = false
	h._refresh()
	h.reduce_motion = false
	h.main_menu.visible = true
	h._refresh()
	check("menu, motion on: the lettering starts at alpha 0 and fades in on the room’s clock (%.2f)" % room.text_alpha(), room.text_alpha() == 0.0 and room.play_alpha() == 0.0 and room.fade_at == room.clock and h.menu_version.modulate.a == 0.0
		and room.letters.ui_title.mat.get_shader_parameter("alpha") == 0.0 and Room.MENU_IN == [0.25, 0.85])
	h.animate = false
	h.main_menu.visible = false
	h._refresh()
	h.main_menu.visible = true
	h._refresh()
	await frames(2)
	h.animate = true
	h.reduce_motion = false   # motion on for this check
	h._refresh()
	await create_timer(0.3).timeout
	var moved: bool = room.nodes.master.rotation != 0.0 and room.rigs.master.position != Vector2.ZERO and room.nodes.candle_left_flame.rotation != 0.0
	var table_still: bool = room.rigs.table_top.position == Vector2.ZERO and room.rigs.dice_five.position == Vector2.ZERO and absf(room.nodes.dice_five.rotation - deg_to_rad(-14.0)) < 0.0001 and room.nodes.candle_left_body.rotation == 0.0
	check("room, motion on: the clock runs (%.2f s), the dust emits, the Master, the camera and the flames move; the table, the candles’ bodies and the dice do not; the candles’ pools and the light on the Master follow the flames" % room.clock, room.clock > 0.1 and room.running and room.dust.emitting and moved and table_still
		and tl.get_shader_parameter("level0") != 1.0 and mm.get_shader_parameter("level1") != 1.0)
	var c0: float = room.clock
	h.reduce_motion = true
	h._refresh()
	await frames(4)
	check("room, Reduce Motion on: the clock back at zero and held (it was %.2f), no particle emits, every slot at rest" % c0, room.clock == 0.0 and not room.running and not room.dust.emitting and not room.dust.visible
		and room.nodes.master.rotation == 0.0 and room.rigs.master.position == Vector2.ZERO and room.nodes.candle_left_flame.rotation == 0.0 and room.nodes.master.position == Room.slot_of(room.table, "master").rect.position
		and tl.get_shader_parameter("level0") == 1.0 and tl.get_shader_parameter("level1") == 1.0 and mm.get_shader_parameter("level0") == 1.0)
	h.reduce_motion = false
	h._refresh()
	await create_timer(0.1).timeout
	h.animate = false   # what TableScreen.still and a headless run set
	h._refresh()
	await frames(2)
	check("room, still: the clock at zero and held, no particle emits", room.clock == 0.0 and not room.running and not room.dust.emitting)
	# the switch
	room.set_glow(true)
	var glow_on: bool = room.vp.use_hdr_2d and room.env_node != null
	room.set_glow(false)
	await frames(2)
	check("room: the glow switch turns HDR 2D and glow on for the room’s viewport only, and off again", glow_on and not room.vp.use_hdr_2d and room.env_node == null and not root.use_hdr_2d)
	# Play: at once while nothing may move; with motion on, after the camera's push-in
	tap("play")
	check("room, nothing may move: Play opens Sin selection at once", not h.main_menu.visible and can_tap("deal") and room.conjure_at < 0.0)
	h.main_menu.visible = true
	h.animate = true
	h.reduce_motion = false
	h._refresh()
	await create_timer(0.05).timeout
	tap("play")
	check("room, motion on: Play starts the Master's conjure and the menu stays for it", h.main_menu.visible and room.conjure_at >= 0.0 and not can_tap("deal"))
	await create_timer(Room.RELEASE_S + Room.PUSH_S + 0.2).timeout
	check("room: after the push-in the menu is gone, Sin selection is up, and the room is neither drawn nor moved", not h.main_menu.visible and can_tap("deal") and not room.active and not room.running and room.clock == 0.0
		and room.vp.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	h.animate = false


## Step 4 of build/table_blockout/paper_round.md: press feedback, sounds, haptics. A touch down on each of the main
## menu's four tappable things (Play, the three links) changes its look in that same call and asks the sound and haptic
## helper once (press.wav, 10 ms); the others stay as they are. Held, it stays so; the finger slid off, it goes back and
## nothing else happens; let go off it, nothing is opened. While nothing may move (headless, as with Reduce Motion or
## still) the look is the brighter one only, and the room, which is drawn once when held, asks for a new draw. With
## motion on it also dips 2 points and shrinks to 0.97 about its tap area's center (since Stage 11b PLAY's word and gold
## frame, not the dice), and is back
## exactly at rest 0.12 s after it is let go. A link that is off gives nothing.
func test_press() -> void:
	var Room = preload("res://ui/room.gd")
	TableScreen.fake_device = "iphone"   # 786 x 1704 (twice its points): the whole screen inside the test window, so a pushed touch reaches it
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.last_log = h.log   # a last match: LAST MATCH is on
	h.main_menu.visible = true
	h._refresh()
	await frames(4)
	var room = h.room
	var things := [["play", "ui_play"], ["main_rules", "ui_how_to_play"], ["last_log", "ui_last_match_log"], ["settings", "ui_settings"]]
	var rest := [1.0, 1.0, 0.0]
	var same := func(a: Array, b: Array) -> bool: return absf(a[0] - b[0]) < 0.0001 and absf(a[1] - b[1]) < 0.0001 and absf(a[2] - b[2]) < 0.0001
	var away: Vector2 = h.global_position + Vector2(8, 8)   # off every tap area
	var bad := []
	for th in things:
		var key: String = th[0]
		var at := centre(key)
		var n0: int = h.fx_n
		var d0: int = room.redraws
		touch(at, true)
		if not same.call(press_seen(key), [Room.PRESS_LIGHT, 1.0, 0.0]) or room.press_amount(th[1]) != 1.0:
			bad.append("%s down: %s" % [key, str(press_seen(key))])
		if h.fx_n != n0 + 1 or h.fx_last != ["press", 10]:
			bad.append("%s down: %d sounds and haptics asked for, the last %s" % [key, h.fx_n - n0, str(h.fx_last)])
		if room.redraws != d0 + 1 or room.vp.render_target_update_mode != SubViewport.UPDATE_ONCE:
			bad.append("%s down: the held room was not asked for a new draw (%d)" % [key, room.redraws - d0])
		for other in things:
			if other != th and not same.call(press_seen(other[0]), rest):
				bad.append("%s down: %s changed too" % [key, other[0]])
		slide(at + Vector2(3, 3))
		if not same.call(press_seen(key), [Room.PRESS_LIGHT, 1.0, 0.0]):
			bad.append("%s held: %s" % [key, str(press_seen(key))])
		slide(away)
		if not same.call(press_seen(key), rest) or h.fx_n != n0 + 1:
			bad.append("%s, the finger slid off: %s" % [key, str(press_seen(key))])
		slide(at)
		if not same.call(press_seen(key), [Room.PRESS_LIGHT, 1.0, 0.0]) or h.fx_n != n0 + 1:
			bad.append("%s, the finger slid back on: %s, %d asked" % [key, str(press_seen(key)), h.fx_n - n0])
		slide(away)
		touch(away, false)
		await frames(1)
		if not same.call(press_seen(key), rest) or h.fx_n != n0 + 1 or not h.main_menu.visible or h.rules_page.visible or h.log_card.visible or h.notes_card.visible or not can_tap("play"):
			bad.append("%s let go off it: %s, or something opened" % [key, str(press_seen(key))])
	check("press, nothing may move (headless): a touch down on Play and on each link is the brighter look at once (25%%) and nothing else, asks for the press sound and a 10 ms haptic once, and for one new draw of the held room; held it stays; slid off it goes back; let go off it nothing opens (%s)" % "; ".join(bad.slice(0, 4)),
		bad.is_empty() and not room.running and room.hold and Room.PRESS_LIGHT == 1.25)
	# the dice held down (Ben, 2026-11-30): brighter toward the candles' color with their own color kept. Each die's picture
	# has the room's die shader, set from the room's numbers; the shader gives a pixel only as much light as it has room for
	# with its channels in step (a plain multiply clipped red first and the dice went pale). Headless draws nothing:
	# the drawn colors are measured by tools/room_shots.gd -- pressed=1 (build/room_shots/pressed_brightness.txt).
	var die_bad := []
	for nm in room.dice_pics:
		var dm = room.dice_pics[nm].material
		if not (dm is ShaderMaterial) or dm.shader.code != Room.DIE_SHADER or dm.get_shader_parameter("full") != Room.PRESS_LIGHT or dm.get_shader_parameter("lean") != Room.PRESS_WARM or dm.get_shader_parameter("warm") != Room.CANDLE_WARM or dm.get_shader_parameter("light") != 1.0:
			die_bad.append(nm)
	check("press: each die’s picture has the die shader (its light 1 at rest, the press’s 1.25 its full, leaning %.2f toward the candles’ color), which keeps a pixel’s color at the screen’s limit (%s)" % [Room.PRESS_WARM, ", ".join(die_bad)],
		die_bad.is_empty() and room.dice_pics.size() == 3 and Room.DIE_SHADER.contains("min(light, 1.0 / max(m, 0.0001))") and Room.PRESS_WARM > 0.0 and Room.PRESS_WARM < 1.0
		and Room.CANDLE_WARM.r >= Room.CANDLE_WARM.g and Room.CANDLE_WARM.g >= Room.CANDLE_WARM.b)
	# the lettering held down: the same rule, in the lettering's shader (this replaces the plain 1.25 times that clipped
	# "PLAY"). Its numbers are the room's, and a pixel takes only the light it has room for. The shine alone is let past
	# the rule (Ben, 2026-12-01: "the headroom rule is relaxed for the shine only. The held look and the glint keep the
	# rule."): it multiplies what the rule gave, and stops at the screen's limit.
	var letter_bad := []
	for nm in room.letters:
		var lm: ShaderMaterial = room.letters[nm].mat
		if lm.shader.code != Room.LETTER_SHADER or lm.get_shader_parameter("full") != Room.PRESS_LIGHT or lm.get_shader_parameter("lean") != Room.PRESS_WARM or lm.get_shader_parameter("warm") != Room.CANDLE_WARM or lm.get_shader_parameter("light") != 1.0:
			letter_bad.append(nm)
	check("press: each painted piece has the lettering’s shader (its light 1 at rest, the press’s 1.25 its full, leaning %.2f toward the candles’ color), which gives the press and the glint only the room a pixel has, and lets the shine alone past that (%s)" % [Room.PRESS_WARM, ", ".join(letter_bad)],
		letter_bad.is_empty() and room.letters.size() == 5 and Room.LETTER_SHADER.contains("float most = 1.0 / max(max(c.r, max(c.g, c.b)), 0.0001);")
		and Room.LETTER_SHADER.contains("float k = min(gain * light * (1.0 + glint * g), most);")
		and Room.LETTER_SHADER.contains("COLOR = vec4(min(lit * (1.0 + shine_gain * band * face), vec3(1.0)), c.a * alpha);") and Room.RULE_TINT * Room.PRESS_LIGHT <= 1.0)
	# a whole tap on a link: one sound and haptic, and its card opens as before
	var n1: int = h.fx_n
	touch(centre("main_rules"), true)
	touch(centre("main_rules"), false)
	await frames(1)
	check("press: a whole tap on HOW TO PLAY asks once and opens How to play, and the link is at rest under it", h.fx_n == n1 + 1 and h.rules_page.visible and can_tap("rules_done") and same.call(press_seen("main_rules"), rest))
	tap("rules_done")
	# held, then the menu is drawn again: nothing is left pressed
	touch(centre("play"), true)
	h._refresh()
	check("press: Play held while the menu is drawn again is let go (%s)" % str(press_seen("play")), same.call(press_seen("play"), rest) and room.press_amount("ui_play") == 0.0 and h.press_slot == "")
	touch(away, false)
	# a link that is off
	h.last_log = null
	h._refresh()
	await frames(1)
	n1 = h.fx_n
	touch(h.btn.last_log.get_global_rect().get_center(), true)
	var off_seen := press_seen("last_log")
	touch(h.btn.last_log.get_global_rect().get_center(), false)
	check("press: LAST MATCH while it is off gives no look, sound or haptic (%s)" % str(off_seen), h.btn.last_log.disabled and same.call(off_seen, rest) and h.fx_n == n1 and not h.log_card.visible)
	h.last_log = h.log
	# motion on: the dip and the shrink too, and back exactly at rest 0.12 s after it is let go
	h.animate = true
	h.reduce_motion = false   # motion on for this check
	h._refresh()
	await frames(2)
	bad = []
	var full := [Room.PRESS_LIGHT, Room.PRESS_SCALE, Room.PRESS_DIP]
	for th in things:
		var key: String = th[0]
		var at := centre(key)
		var n0: int = h.fx_n
		touch(at, true)
		if not same.call(press_seen(key), full):
			bad.append("%s down: %s" % [key, str(press_seen(key))])
		if h.fx_n != n0 + 1 or h.fx_last != ["press", 10]:
			bad.append("%s down: %d asked" % [key, h.fx_n - n0])
		if key == "play":
			# Stage 11b: a press on PLAY moves its word and frame only; the dice stay at rest, and the frame is the kit's
			# pressed tone
			if not dice_at_rest():
				bad.append("play down: the dice moved")
			var fm: Color = room.letters.ui_play_label.look.get_node("frame").modulate
			if absf(fm.r - Kit.PRESSED) > 0.001:
				bad.append("play down: the frame’s tone %.3f, not the kit’s pressed %.2f" % [fm.r, Kit.PRESSED])
		slide(away)
		touch(away, false)
		var let_go: float = room.pressed[th[1]].off_at
		room.clock = let_go + Room.PRESS_BACK_S / 2.0   # half way back (the room reads its own clock: no waiting)
		room._apply()
		var half := press_seen(key)
		if not same.call(half, [1.0 + (Room.PRESS_LIGHT - 1.0) * 0.125, 1.0 + (Room.PRESS_SCALE - 1.0) * 0.125, Room.PRESS_DIP * 0.125]):
			bad.append("%s half way back: %s" % [key, str(half)])
		room.clock = let_go + Room.PRESS_BACK_S
		room._apply()
		var done := press_seen(key)
		if done != rest:
			bad.append("%s 0.12 s after: %s" % [key, str(done)])
		if key == "play":
			for nm in room.dice_pics:
				var pic: Control = room.dice_pics[nm]
				if pic.position != Vector2.ZERO or pic.rotation != 0.0 or pic.scale != Vector2.ONE or pic.modulate != Color.WHITE or pic.material.get_shader_parameter("light") != 1.0:
					bad.append("%s not exactly at rest" % nm)
		if not h.main_menu.visible or not can_tap("play"):
			bad.append("%s: something opened" % key)
	check("press, motion on: a touch down dips each thing 2 points, shrinks it to 0.97 about its tap area’s center and is 25%% brighter, in that call, asking once; the dice stay still (Stage 11b); let go, it eases out and is exactly at rest 0.12 s later (%s)" % "; ".join(bad.slice(0, 4)),
		bad.is_empty() and room.running and Room.PRESS_DIP == 2.0 and Room.PRESS_SCALE == 0.97 and Room.PRESS_BACK_S == 0.12)
	# Play with Reduce Motion on (Ben, 2026-12-01: "Reduce Motion should only remove movement, never sound or haptics"):
	# the room is held, so there is no throw and the menu goes at once, but the throw's 25 ms haptic and the roll's sound
	# are asked for at the release, after the press's own sound and haptic at the touch down.
	h.reduce_motion = true
	h._refresh()
	await frames(2)
	var held_room: bool = h.animate and room.hold and not room.running
	var fed_seen := []
	var on_fed := func(sound: String, ms: int, db: float) -> void: fed_seen.append([sound, ms, db])
	h.fed.connect(on_fed)
	touch(centre("play"), true)
	touch(centre("play"), false)
	h.fed.disconnect(on_fed)
	check("press, Reduce Motion on: a tap on Play asks for the press’s sound and 10 ms haptic, then at the release the throw’s 25 ms haptic and the roll’s sound, with no throw: the menu goes at once (%s)" % str(fed_seen),
		held_room and fed_seen == [["press", 10, 0.0], ["", 25, 0.0], ["dice_roll", 0, 0.0]] and not h.main_menu.visible and room.conjure_at == -1.0 and room.push_at == -1.0 and h.menu_block == null)
	h.reduce_motion = false
	h.animate = false
	h._refresh()
	TableScreen.fake_device = ""


func test_motion() -> void:
	const MasterThrow = preload("res://ui/master_throw.gd")
	var Room = preload("res://ui/room.gd")
	TableScreen.fake_device = "iphone"   # 786 x 1704: the whole screen inside the test window, so a pushed touch reaches it
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.main_menu.visible = true
	h._refresh()
	await frames(4)
	var room = h.room
	var cues := []
	room.cue.connect(func(sound: String, db: float): cues.append([sound, db]))
	var en: Dictionary = room.enter_now()
	var lettering := func() -> Array:
		# what is drawn: each painted piece's own alpha (its material's), a link's rule, the version line; "PLAY" last
		return [room.letters.ui_title.mat.get_shader_parameter("alpha"), room.letters.ui_how_to_play_label.mat.get_shader_parameter("alpha"), room.letters.ui_last_match_label.mat.get_shader_parameter("alpha"),
			room.letters.ui_settings_label.mat.get_shader_parameter("alpha"), room.letters.ui_how_to_play_label.rule.modulate.a, h.menu_version.modulate.a, room.letters.ui_play_label.mat.get_shader_parameter("alpha")]
	var lights := func() -> Array:
		return [room.glow_mats[0].get_shader_parameter("level"), room.glow_mats[1].get_shader_parameter("level"), room.table_mat.get_shader_parameter("level0"), room.table_mat.get_shader_parameter("level1"),
			room.master_mat.get_shader_parameter("level0"), room.master_mat.get_shader_parameter("level1"), room.master_mat.get_shader_parameter("own"),
			room.nodes.candle_left_body.modulate.r, room.nodes.candle_right_body.modulate.r, room.table_pic.modulate.r, room.nodes.haze_dust.modulate.a] + [room.wall_mat.get_shader_parameter("shown")]
	# #59 (Ben: "Yes, remove them (Recommended)"): the main menu's table has no dice and no dice pool at rest or in the
	# entrance; the dice are shown only in the throw. The pool's light is read on its own (0 here), and a hidden die is its
	# slot node not shown (the die shader at light 0 draws black, not see-through)
	var pool_on := func() -> float: return float(room.table_mat.get_shader_parameter("dice_on"))
	var dice_hidden := func() -> bool: return Room.DICE.all(func(d): return not room.nodes[d[0]].visible)
	var all_one := func(a: Array) -> bool:
		for v in a:
			if absf(float(v) - 1.0) > 0.000001:
				return false
		return true
	var all_zero := func(a: Array) -> bool:
		for v in a:
			if absf(float(v)) > 0.000001:
				return false
		return true
	# no entrance is playing and what it brings up is all the way up (the candles' own levels go on flickering with the flames)
	var settled := func() -> bool:
		var now: Dictionary = room.enter_now()
		return not room.entering() and now.flame == [1.0, 1.0] and now.lit == [1.0, 1.0] and now.master == 1.0 and now.ambient == 1.0 and now.pool == 1.0 and all_one.call(lights.call().slice(6)) and pool_on.call() == 0.0 and dice_hidden.call()
	check("motion, held (headless, as with Reduce Motion or still): the clock at zero, the entrance skipped and used up, every light level at its end (%s), no dice and no dice pool (#59; pool %.2f), the lettering there (%s), the flames their size, no shine, no sound asked for" % [str(lights.call()), pool_on.call(), str(lettering.call())],
		room.hold and not room.running and room.clock == 0.0 and room.enter_at == -1.0 and not room.entering() and all_one.call(lights.call()) and all_one.call(lettering.call()) and pool_on.call() == 0.0 and dice_hidden.call()
		and en.flame == [1.0, 1.0] and en.pool == 1.0 and room.nodes.candle_left_flame.scale == Vector2.ONE and room.nodes.candle_right_flame.scale == Vector2.ONE and room.table_pic.modulate == Color(1, 1, 1, 1)
		and dice_at_rest() and room.shine_pos() == -1.0 and room.letters.ui_play_label.mat.get_shader_parameter("shine_at") == -1.0
		and room.text_alpha() == 1.0 and room.play_alpha() == 1.0 and cues.is_empty() and h.fx_n == 0 and room.fade_at == -1.0
		and room.master_frame() == 0 and room.bow_at == -1.0)   # held: the Master on frame 0, not bowing (Reduce Motion removes movement)
	# motion comes on after a held first showing: no entrance, the idle counted from now
	h.animate = true
	h.reduce_motion = false   # motion on for this check
	h._refresh()
	check("motion on after a held first showing: no entrance (it was used up); the shine in 5.5 s", room.running and room.enter_at == -1.0 and dice_at_rest() and all_one.call(lettering.call())
		and absf(room.shine0 - room.clock - Room.IDLE_S) < 0.0001)
	# the room as at a cold launch with motion on: its first showing
	var cold := func() -> void:
		h.main_menu.visible = false
		h._refresh()
		room.enter_at = -2.0
		cues.clear()
		h.main_menu.visible = true
		h._refresh()
		lit()   # a launch has no page before it to dim
		room.set_process(false)   # the test moves the clock itself, through the room's own _process
	var go := func(to: float) -> void: room._process(to - room.clock)
	cold.call()
	var start: Array = lights.call()
	check("entrance, 0.00: everything is dark, the stained glass masked out (its glass and the light behind it): no flame, glow or candle light, the Master’s own light at 0, the candles’ bodies, the table’s surface and the haze and dust dark with the flames, no dice and no dice pool (#59), no lettering (%s; %s)" % [str(start), str(lettering.call())],
		room.entering() and room.enter_at == 0.0 and room.clock == 0.0 and room.enter_now().flame == [0.0, 0.0]
		and room.nodes.candle_left_flame.scale.length() < 0.001 and room.nodes.candle_right_flame.scale.length() < 0.001   # a Control's scale is never exactly zero (the engine keeps it a hair over)
		and all_zero.call(start.slice(0, 7)) and dice_hidden.call() and pool_on.call() == 0.0 and all_zero.call(lettering.call())
		and all_zero.call(start.slice(7)) and room.fade_at == -1.0
		and room.nodes.back.modulate == Color.WHITE)
	var fl: Array = Room.ENTER_FLAMES
	go.call(lerpf(fl[0][0], fl[0][1], 0.8))   # four fifths through the left flame's rise: past its top, the overshoot
	var over: float = room.enter_now().flame[0]
	go.call(fl[0][1])
	var f45: Dictionary = room.enter_now()
	go.call(fl[1][1])
	var f70: Dictionary = room.enter_now()
	check("entrance, %.2f to %.2f the left flame lights from its wick with a small overshoot (%.3f four fifths through), then %.2f to %.2f the right; each one’s glow, pool and light on the Master rise with it" % [fl[0][0], fl[0][1], over, fl[1][0], fl[1][1]],
		over > 1.0 and over < 1.15 and absf(f45.flame[0] - 1.0) < 0.000001 and f45.flame[1] < 0.000001 and absf(f45.lit[0] - 1.0) < 0.000001 and f45.lit[1] < 0.000001
		and absf(f70.flame[1] - 1.0) < 0.000001 and absf(room.glow_mats[1].get_shader_parameter("level") - 1.0) < 0.2 and absf(room.table_mat.get_shader_parameter("level1") - room.master_mat.get_shader_parameter("level1")) < 0.000001
		and room.nodes.candle_left_flame.pivot_offset.y > 0.0)
	go.call(Room.ENTER_MASTER[0])
	var m0: float = room.master_mat.get_shader_parameter("own")
	go.call((Room.ENTER_MASTER[0] + Room.ENTER_MASTER[1]) / 2.0)
	var m1: float = room.master_mat.get_shader_parameter("own")
	check("entrance, %.2f to %.2f the Master comes out of the dark, sine (%.2f, %.2f)" % [Room.ENTER_MASTER[0], Room.ENTER_MASTER[1], m0, m1], m0 == 0.0 and absf(m1 - 0.5) < 0.0001
		and fl[0][0] < fl[0][1] and fl[0][1] <= fl[1][0] and fl[1][1] <= Room.LIGHTS_FULL and Room.ENTER_MASTER[1] == Room.LIGHTS_FULL)
	# the bowing (Ben, 2026-12-01: he was seen paused at the start; the bowing starts as the lights begin to fade up):
	# from BOW_AT, the entrance's start, frame 0 first, then bow_fps frames a second, while the lights are still coming up
	var bow := []
	var at_grid := func(fi: int) -> bool:
		var at: AtlasTexture = room.nodes.master.get_child(0).texture
		return at.region.position == Vector2((fi % Room.MASTER_GRID.x) * at.region.size.x, floori(fi / float(Room.MASTER_GRID.x)) * at.region.size.y)
	# the stained glass (Ben, 2026-12-01: "dark until the candles light"): masked out until the left flame starts, then up
	# with the other lights to its rest at LIGHTS_FULL, sine; the whole back wall, glass and stone
	var shown := func() -> Array: return [room.wall_mat.get_shader_parameter("shown")]
	var same := func(a: Array, v: float) -> bool: return a.all(func(x): return absf(float(x) - v) < 0.0001)
	var glass := []
	var eg: Array = Room.ENTER_GLASS
	cold.call()
	glass.append(same.call(shown.call(), 0.0))
	go.call(eg[0] - 0.001)
	glass.append(same.call(shown.call(), 0.0) and room.enter_now().glass == 0.0)
	go.call((eg[0] + eg[1]) / 2.0)
	glass.append(same.call(shown.call(), 0.5))
	go.call(eg[1])
	glass.append(same.call(shown.call(), 1.0))
	check("entrance, the stained glass masked out until %.2f (the left flame’s start), then up to its rest by %.2f (the lights full), sine; the whole back wall (%s)" % [eg[0], eg[1], str(glass)],
		not glass.has(false) and eg[0] == Room.ENTER_FLAMES[0][0] and eg[1] == Room.LIGHTS_FULL and eg[0] > 0.0)
	cold.call()   # the entrance again from 0.00, to see the bowing's start
	bow.append(room.clock == 0.0 and room.enter_at == 0.0 and absf(room.bow_at - Room.BOW_AT) < 0.000001 and room.master_frame() == 0 and at_grid.call(0))
	go.call(Room.BOW_AT + 1.0 / room.bow_fps + 0.001)
	bow.append(room.master_frame() == 1 and at_grid.call(1) and room.enter_now().flame == [0.0, 0.0] and room.master_mat.get_shader_parameter("own") == 0.0)   # before any light is up
	go.call(Room.ENTER_MASTER[0] + 0.001)   # the Master's own light starts: he has been bowing since 0.00
	var bow_mid: int = room.master_frame()
	bow.append(bow_mid == int((Room.ENTER_MASTER[0] + 0.001 - Room.BOW_AT) * room.bow_fps) and bow_mid > 0)
	go.call(Room.BOW_AT + 7.0 / room.bow_fps + 0.001)   # frame 7: the second row of the grid
	bow.append(room.master_frame() == 7 and at_grid.call(7))
	var bow_tex: AtlasTexture = room.nodes.master.get_child(0).texture
	check("entrance, the bowing: from %.2f s, as the lights begin to fade up (frame 0 at the start, then %d frames a second through the %d x %d grid of %s frames; frame %d when his own light starts at %.2f) (%s)" % [Room.BOW_AT, int(room.bow_fps), Room.MASTER_GRID.x, Room.MASTER_GRID.y, str(bow_tex.region.size), bow_mid, Room.ENTER_MASTER[0], str(bow)],
		not bow.has(false) and room.master_frames == 24 and Room.MASTER_GRID == Vector2i(6, 4) and bow_tex.region.size.x == bow_tex.region.size.y
		and bow_tex.atlas.get_width() == bow_tex.region.size.x * 6 and bow_tex.atlas.get_height() == bow_tex.region.size.y * 4
		and Room.BOW_AT == 0.0 and Room.BOW_AT < Room.ENTER_FLAMES[0][0] and Room.BOW_FPS == 16.0 and absf(24.0 / Room.BOW_FPS - 1.5) < 0.000001 and room.bow_fps == Room.BOW_FPS)
	# #59: no dice and no dice pool anywhere in the entrance: every 0.01 s of a fresh one, to past its end, the three dice
	# hidden where they rest (never moved), the pool at 0, and no sound asked for
	cold.call()
	var hidden_all := true
	var t_up := 0.0
	while t_up < Room.ENTER_S + 0.2:
		go.call(t_up)
		hidden_all = hidden_all and dice_hidden.call() and dice_placed() and pool_on.call() == 0.0
		t_up += 0.01
	check("entrance, every 0.01 s from 0.00 to %.2f: no dice and no dice pool on the main menu’s table (#59), the dice never moved, no sound (%s)" % [Room.ENTER_S + 0.2, str(cues)],
		hidden_all and cues.is_empty())
	# the lights full at LIGHTS_FULL, then a beat (BEAT_S) with nothing coming in; the lettering starts as it ends (#59)
	cold.call()
	var beat := []
	go.call(Room.LIGHTS_FULL - 0.01)
	beat.append(room.master_mat.get_shader_parameter("own") < 1.0 and cues.is_empty())
	go.call(Room.LIGHTS_FULL + 0.01)
	var lit_now: Dictionary = room.enter_now()
	beat.append(room.master_mat.get_shader_parameter("own") == 1.0 and lit_now.flame == [1.0, 1.0] and lit_now.lit == [1.0, 1.0] and lit_now.master == 1.0 and lit_now.ambient == 1.0 and cues.is_empty())
	go.call(Room.DICE_AT - 0.001)
	beat.append(dice_hidden.call() and cues.is_empty() and pool_on.call() == 0.0 and lettering.call()[0] == 0.0)
	check("entrance, the lights full at %.2f, then a beat of %.2f s with nothing coming in: no lettering yet, no dice, no pool, no sound (%s)" % [Room.LIGHTS_FULL, Room.BEAT_S, str(beat)],
		not beat.has(false) and absf(Room.DICE_AT - Room.LIGHTS_FULL - Room.BEAT_S) < 0.000001 and Room.BEAT_S > 0.0 and absf(Room.DICE_IN - 1.15) < 0.001)
	var text := []
	go.call(Room.ENTER_TEXT[0])
	text.append(lettering.call() == [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	go.call(Room.ENTER_PLAY[0])   # half way through the text's fade, PLAY's start
	text.append(absf(room.text_alpha() - 0.5) < 0.0001 and room.play_alpha() == 0.0 and absf(lettering.call()[0] - 0.5) < 0.0001 and lettering.call()[6] == 0.0)
	go.call(Room.ENTER_TEXT[1])
	text.append(room.text_alpha() == 1.0 and room.play_alpha() > 0.5 and room.play_alpha() < 1.0 and room.shine_pos() == -1.0)
	var e: float = Room.ENTER_S
	go.call(e + 0.001)
	text.append(all_one.call(lettering.call()) and room.enter_at == -1.0 and settled.call())
	var s0: float = room.shine_pos()
	go.call(e + 0.55)
	var s1: float = room.shine_pos()
	var s1_drawn: float = room.letters.ui_play_label.mat.get_shader_parameter("shine_at")
	go.call(e + 1.11)
	text.append(absf(s0 - (-Room.SHINE_BAND / 2.0)) < 0.01 and absf(s1 - 0.5) < 0.0001 and absf(s1_drawn - s1) < 0.000001 and room.shine_pos() == -1.0 and room.letters.ui_play_label.mat.get_shader_parameter("shine_at") == -1.0)
	# #59 (Ben's card "After the pause (Recommended)"): the lettering starts right after the beat, LIGHTS_FULL + BEAT_S (0.84),
	# and the entrance ends at 1.11 (1.43 before)
	check("entrance, %.2f to %.2f (right after the pause, #59) the title, links and version fade in, %.2f to %.2f PLAY, the last thing; at %.2f it is over and every level is at its end; then the first shine crosses PLAY (%s)" % [Room.ENTER_TEXT[0], Room.ENTER_TEXT[1], Room.ENTER_PLAY[0], Room.ENTER_PLAY[1], e, str(text)],
		not text.has(false) and text.size() == 5 and cues.is_empty() and absf(Room.ENTER_PLAY[0] - (Room.ENTER_TEXT[0] + Room.ENTER_TEXT[1]) / 2.0) < 0.000001
		and absf(Room.ENTER_TEXT[0] - (Room.LIGHTS_FULL + Room.BEAT_S)) < 0.000001 and absf(e - 1.11) < 0.005
		and room.letters.ui_play_label.mat.get_shader_parameter("shine_band") == Room.SHINE_BAND and room.letters.ui_play_label.mat.get_shader_parameter("shine_gain") == Room.SHINE_LIGHT)
	go.call(Room.BOW_AT + 49.0 / room.bow_fps + 0.001)   # twice round the 24 frames: frame 49 is frame 1
	check("the bowing goes on round its loop after the entrance (frame %d at %.2f s)" % [room.master_frame(), room.clock], room.master_frame() == 1 and at_grid.call(1) and absf(room.bow_at - Room.BOW_AT) < 0.000001)
	# the idle, from the entrance's end e (Ben, 2026-12-10, Stage 11a: "One button, dice still"): 45 s on the room's clock,
	# a touch half way, every 1/30 s looked at: the dice never move and are never dimmed, and no sound is asked for; the
	# shine still crosses PLAY every 5.5 s
	var idle := []
	var moved := 0
	var t_idle: float = e
	while t_idle < e + 45.0:
		go.call(t_idle)
		if not dice_at_rest() or not dice_hidden.call() or pool_on.call() != 0.0:
			moved += 1
		if absf(t_idle - (e + 22.5)) < 0.017:
			room.touched()
		t_idle += 1.0 / 30.0
	idle.append(moved == 0 and cues.is_empty())
	go.call(e + 5.50 + 0.55)
	idle.append(absf(room.shine_pos() - 0.5) < 0.0001 and dice_at_rest())
	go.call(e + 11.00 + 0.55)
	idle.append(absf(room.shine_pos() - 0.5) < 0.0001 and dice_at_rest() and cues.is_empty())
	check("idle, from the entrance’s end (%.2f): 45 s looked at every 1/30 s, a touch half way: no dice and no dice pool on every frame (#59; %d frames showed them or moved them), no sound asked for (%s); the shine crosses PLAY every 5.5 s (%s)" % [e, moved, str(cues), str(idle)],
		not idle.has(false) and idle.size() == 3 and Room.IDLE_S == 5.5)
	# the conjure and the throw: Play, with motion on (the dice plan's step 3; Ben's card "He conjures, then throws")
	var thrown := []
	var n0: int = h.fx_n
	tap("play")
	var t0: float = room.conjure_at
	var release: float = t0 + Room.RELEASE_S
	var him: AtlasTexture = room.nodes.master.get_child(0).texture
	# the picture is mixed by the shader: how far, and into which cell of the throw's file
	var blend := func() -> float: return room.master_mat.get_shader_parameter("blend")
	# where his palm is drawn, on the Master's own node (its sway, breath, rise and the camera at his depth), in the dice's rig
	var palm := func(fr: int) -> Vector2:
		var on_him: Vector2 = MasterThrow.HAND[fr] * Room.MASTER_PT / MasterThrow.FRAME_PX
		return (room.rigs.dice_five.get_global_transform().affine_inverse() * room.nodes.master.get_global_transform()) * on_him
	var dice_middle := func() -> Vector2:   # of the three, by the way they stand to each other
		var g: Vector2 = room.dice_mid()
		var c: Vector2 = Room.slot_of(room.table, "dice_five").rect.get_center()
		return die_drawn("dice_five") - (c - g) * room.dice_pics.dice_five.scale.x
	var shades_off := func() -> bool: return Room.DICE.all(func(d): return room.nodes[d[0]].get_child(0).modulate.a == 0.0)
	go.call(t0)
	thrown.append(h.main_menu.visible and t0 == room.clock and h.fx_n == n0 + 1 and h.fx_last == ["", 25] and h.menu_block != null and dice_hidden.call() and pool_on.call() == 0.0 and room.push_at == -1.0)
	go.call(t0 + 0.05)   # half way out of his bowing
	thrown.append(absf(blend.call() - 0.5) < 0.001 and him.atlas == room.bow_tex and room.master_mat.get_shader_parameter("next_cell") == Vector4(0.0, 0.0, 1.0 / MasterThrow.THROW_GRID.x, 1.0 / MasterThrow.THROW_GRID.y))
	go.call(t0 + 0.151)   # his own frames alone; PLAY, the links and the version gone, the title still there
	thrown.append(h.menu_version.modulate.a == 0.0 and blend.call() == 0.0 and him.atlas == room.throw_tex and him.region == Rect2(2 * MasterThrow.FILE_PX, 0, MasterThrow.FILE_PX, MasterThrow.FILE_PX) and room.play_alpha() == 0.0 and room.links_alpha() == 0.0 and room.text_alpha() == 1.0 and dice_hidden.call())
	var in_hand := true
	for fr in range(MasterThrow.OPEN, MasterThrow.RELEASE):
		go.call(t0 + (fr + 0.5) / Room.BOW_FPS)
		in_hand = in_hand and room.throw_frame() == fr and not dice_hidden.call() and room.push == 0.0 and shades_off.call()
		in_hand = in_hand and (dice_middle.call() - palm.call(fr)).length() < 0.05 and absf(room.dice_pics.dice_five.scale.x * 72.0 - 18.0) < 0.001
		in_hand = in_hand and room.flares.size() == 3 and room.flares.all(func(f): return f.visible and f.t == room.formed()) and (room.flares[0].position + room.flares[0].core.get_center() - die_drawn("dice_five")).length() < 0.05
	thrown.append(in_hand and room.dice_pics.dice_five.material.get_shader_parameter("alpha") == 1.0 and h.fx_n == n0 + 1)
	go.call(release + 0.0001)   # the dice leave his hand: the roll's sound, and the push-in starts
	thrown.append(room.push_at == release and room.throw_frame() == MasterThrow.RELEASE and h.fx_n == n0 + 2 and h.fx_last == ["dice_roll", 0] and cues[-1] == ["dice_roll", 0.0]
		and (dice_middle.call() - palm.call(MasterThrow.RELEASE)).length() < 0.5 and room.flares.all(func(f): return not f.visible))
	go.call(release + (Room.TEXT_OUT_AT + Room.PUSH_S) / 2.0)   # the title half out
	thrown.append(absf(room.text_alpha() - 0.5) < 0.0001 and absf(lettering.call()[0] - 0.5) < 0.0001 and room.play_alpha() == 0.0 and room.throw_frame() == 13)
	go.call(release + 0.6999)
	thrown.append(absf(room.dice_pics.dice_five.scale.x - 16.0) < 0.05 and absf(rad_to_deg(room.dice_pics.dice_five.rotation) - 360.0) < 0.5 and (dice_middle.call() - room.throw_to()).length() < 0.5
		and room.throw_to() == Vector2(Room.W / 2.0, room.size.y / room.k / 2.0)   # the screen's middle
		and room.throw_dark.visible and room.throw_dark.modulate.a > 0.99 and room.dice_pics.dice_five.material.get_shader_parameter("light") < 0.01 and room.trail.visible
		and room.text_alpha() < 0.001 and shades_off.call() and room.push > 0.99 and h.main_menu.visible)
	go.call(release + 0.701)
	thrown.append(not h.main_menu.visible and can_tap("deal") and not room.active and room.push_at == -1.0 and room.conjure_at == -1.0 and room.clock == 0.0 and him.atlas == room.bow_tex)
	check("the conjure and the throw: Play's release is a 25 ms haptic and holds touches off; he goes over from his bowing in 0.10 s, PLAY, the links and the version fade in 0.15; the dice form in his open palm at 18 pt in their flares, no shadow on the table, and stay on it frame by frame; at %.2f they leave it with the roll's sound and fly past the camera, to 16 times about the screen's middle, with one turn and their warm trail, the room going dark behind them (#92, Ben's card \"Dice fly past you (Recommended)\"); the title fades from 0.25 of that; at %.2f the menu goes and he is back to his bowing file (%s)" % [Room.RELEASE_S, Room.RELEASE_S + Room.PUSH_S, str(thrown)],
		not thrown.has(false) and thrown.size() == 8 and Room.PUSH_S == 0.7 and Room.THROW_SCALE == 16.0 and Room.HAND_DIE_PT == 18.0)
	# cut short, in his hand and in the air: Reduce Motion comes on. Touches are let through again, he bows, no dice are
	# left, nothing goes on by itself, and Play works
	var cuts := []
	for at in [0.5, Room.RELEASE_S + 0.2]:
		h.main_menu.visible = true
		h._refresh()
		tap("play")
		go.call(room.conjure_at + Room.RELEASE_S * 0.5)
		go.call(room.conjure_at + at)
		var under_way: bool = h.menu_block != null and not dice_hidden.call() and (room.push_at >= 0.0) == (at > Room.RELEASE_S)
		h.reduce_motion = true
		h._refresh()
		cuts.append(under_way and h.menu_block == null and h.main_menu.visible and room.conjure_at == -1.0 and room.push_at == -1.0 and dice_hidden.call() and dice_at_rest()
			and room.flares.all(func(f): return not f.visible) and room.nodes.master.get_child(0).texture.atlas == room.bow_tex and blend.call() == 0.0 and room.play_alpha() == 1.0)
		tap("play")
		cuts.append(not h.main_menu.visible and can_tap("deal"))
		h.reduce_motion = false
		h._refresh()
	check("the conjure and the throw, cut short by Reduce Motion: touches come back, he bows, no dice are left, and Play then opens setup (%s)" % str(cuts), not cuts.has(false) and cuts.size() == 4)
	# back on the menu: no entrance, the dice at rest
	h.main_menu.visible = true
	h._refresh()
	var back: Array = [room.running and room.enter_at == -1.0 and dice_at_rest() and dice_hidden.call() and pool_on.call() == 0.0 and all_one.call(lights.call()) and all_zero.call(lettering.call()) and room.fade_at == room.clock]
	var back_at: float = room.fade_at
	go.call(back_at + 0.25)
	back.append(all_zero.call(lettering.call()))
	go.call(back_at + 0.55)
	back.append(absf(room.text_alpha() - 0.5) < 0.0001 and absf(lettering.call()[0] - 0.5) < 0.0001 and absf(lettering.call()[5] - 0.5) < 0.0001 and absf(lettering.call()[6] - 0.5) < 0.0001)
	go.call(back_at + 0.851)
	back.append(all_one.call(lettering.call()) and dice_at_rest())
	check("back on the menu from a match or a card: no entrance, no dice and no dice pool (#59; the dice back at rest under it), and the lettering’s 0.6 s fade as before, now on the room’s clock: nothing until 0.25 s, half at 0.55, there at 0.85 (%s)" % str(back), not back.has(false) and back.size() == 4)
	# the skip (Ben, 2026-12-01): "a tap anywhere during the intro jumps straight to the finished menu: lights full, the
	# Master bowing, the dice in place, and any intro sounds stopped or skipped. The skip tap must not also press PLAY or a
	# link; buttons only respond once the intro is finished or skipped." (This replaces the tap areas working from 0.00.)
	var skips := [0]
	room.skipped.connect(func(): skips[0] += 1)
	cold.call()
	go.call(0.60)
	var mid_dark: bool = room.entering() and lettering.call()[0] == 0.0 and room.master_frame() == int(0.60 * room.bow_fps)   # bowing since 0.00
	touch(h.global_position + Vector2(8, 8), true)
	touch(h.global_position + Vector2(8, 8), false)
	var ended: bool = settled.call() and dice_at_rest() and all_one.call(lettering.call()) and room.nodes.candle_right_flame.scale.x == 1.0
	var bow_from: float = room.bow_at
	go.call(room.clock + 3.0)
	check("a touch anywhere during the entrance sets it to its end at once (lights full, no dice or dice pool (#59), the lettering there), the Master goes on bowing from the entrance’s start, no jump back to frame 0 (from %.2f; frame %d 3 s on), and none of its sounds follow" % [bow_from, room.master_frame()],
		mid_dark and ended and cues.is_empty() and absf(bow_from - Room.BOW_AT) < 0.0001 and room.master_frame() == int(3.6 * room.bow_fps) % room.master_frames and skips[0] == 1)
	# the skip touch on Play: it skips and does nothing else; the next touch is a press
	cold.call()
	go.call(0.30)
	n0 = h.fx_n
	touch(centre("play"), true)
	var skip_down: bool = (h.fx_n == n0 and not room.entering() and settled.call() and dice_at_rest() and all_one.call(lettering.call()) and press_seen("play") == [1.0, 1.0, 0.0]
		and room.press_amount("ui_play") == 0.0 and h.press_slot == "" and absf(room.bow_at - Room.BOW_AT) < 0.000001 and h.skip_tap)
	slide(centre("play") + Vector2(3, 3))
	touch(centre("play"), false)
	await frames(1)
	var skip_up: bool = h.fx_n == n0 and room.conjure_at == -1.0 and h.menu_block == null and h.main_menu.visible and not h.skip_tap and can_tap("play") and press_seen("play") == [1.0, 1.0, 0.0]
	var f0: int = room.master_frame()
	go.call(room.clock + 0.25)
	var bowing: bool = room.master_frame() == f0 + int(0.25 * room.bow_fps)
	check("a skip touch on Play 0.30 s in: the menu is finished at once, the Master bowing (frame %d, then %d), and the touch is not a press: no press look, sound or haptic, and its release throws nothing (%s, %s, %s)" % [f0, room.master_frame(), str(skip_down), str(skip_up), str(bowing)],
		skip_down and skip_up and bowing and skips[0] == 2)
	touch(centre("play"), true)
	var press_ok: bool = h.fx_n == n0 + 1 and h.fx_last == ["press", 10] and absf(room.letters.ui_play_label.look.scale.x - Room.PRESS_SCALE) < 0.0001 and room.dice_pics.dice_five.scale.x == 1.0
	touch(centre("play"), false)
	check("then the next touch on Play is a press, and its release starts the Master's conjure", press_ok and room.conjure_at >= 0.0 and h.fx_last == ["", 25]
		and room.throw_frame() == 0 and settled.call() and skips[0] == 2)
	go.call(room.clock + Room.RELEASE_S + 0.01)
	go.call(room.clock + 0.5)
	# the skip touch on a link: How to play does not open; the next tap on it does
	h.main_menu.visible = true
	h._refresh()
	cold.call()
	go.call(0.30)
	n0 = h.fx_n
	touch(centre("main_rules"), true)
	touch(centre("main_rules"), false)
	await frames(1)
	var link_skip: bool = not h.rules_page.visible and h.main_menu.visible and h.fx_n == n0 and not room.entering() and skips[0] == 3
	touch(centre("main_rules"), true)
	touch(centre("main_rules"), false)
	await frames(1)
	check("a skip touch on HOW TO PLAY: nothing opens and nothing is asked for; the next tap opens How to play (%s)" % str(link_skip), link_skip and h.rules_page.visible and h.fx_n == n0 + 1)
	tap("rules_done")
	# the entrance makes no dice sound (Stage 11a), with sound on as well (Stage 8e's SOUND_ON): nothing is asked for from
	# its start to its end, and a skip half way asks for nothing either
	h.SOUND_ON = true
	cold.call()
	var fx_in: int = h.fx_n
	go.call(Room.DICE_AT + 0.05)
	var quiet_in: bool = cues.is_empty() and h.fx_n == fx_in
	touch(h.global_position + Vector2(8, 8), true)
	touch(h.global_position + Vector2(8, 8), false)
	go.call(room.clock + 3.0)
	check("the entrance asks for no sound, with sound on, up to a skip at %.2f and after it (%s)" % [Room.DICE_AT + 0.05, str(cues)],
		quiet_in and cues.is_empty() and skips[0] == 4)
	h.SOUND_ON = false
	# a touch after the entrance is not a skip: it is a press as before
	n0 = h.fx_n
	touch(centre("main_rules"), true)
	var after_ok: bool = h.fx_n == n0 + 1 and not h.skip_tap
	slide(h.global_position + Vector2(8, 8))
	touch(h.global_position + Vector2(8, 8), false)
	check("after the entrance a touch is no skip: a press at once (and nothing is skipped)", after_ok and skips[0] == 4)
	# a phone's skip touch: a screen touch, then the mouse press the engine makes from it, then the two releases. All four
	# are held back; the next touch is a press
	cold.call()
	go.call(0.30)
	n0 = h.fx_n
	var at_play := centre("play")
	for ev in [[true, true], [false, true], [true, false], [false, false]]:   # [a screen touch?, down?]
		if ev[0]:
			var st := InputEventScreenTouch.new()
			st.pressed = ev[1]
			st.position = at_play
			root.push_input(st, true)
		else:
			touch(at_play, ev[1])
	await frames(1)
	var phone_skip: bool = h.fx_n == n0 and not h.skip_tap and h.skip_downs == 0 and room.conjure_at == -1.0 and h.main_menu.visible and skips[0] == 5
	touch(at_play, true)
	var phone_next: bool = h.fx_n == n0 + 1 and h.fx_last == ["press", 10]
	slide(h.global_position + Vector2(8, 8))
	touch(h.global_position + Vector2(8, 8), false)
	check("a phone’s skip touch (a screen touch and its emulated mouse press, then both releases) only skips; the next touch is a press (%s, %s)" % [str(phone_skip), str(phone_next)], phone_skip and phone_next)
	# a card over the menu: the room's sounds wait
	h.main_menu.visible = true
	h._refresh()
	room.set_process(false)
	tap("main_rules")
	n0 = h.fx_n
	cues.clear()
	room.cue.emit("dice_roll", 0.0)
	check("with a card over the menu a room sound is not played (the room asked for it %d time, the helper was asked %d)" % [cues.size(), h.fx_n - n0], h.rules_page.visible and cues.size() == 1 and h.fx_n == n0)
	tap("rules_done")
	# Reduce Motion on at a cold launch: the room is held and nothing moves; the menu's dice make no sound before Play
	# (Stage 11a), so none comes; Play still gives its haptic and the roll's sound (Ben, 2026-12-01: "Reduce Motion should
	# only remove movement, never sound or haptics"), then the match opens at once
	var cold_held := func() -> void:
		h.main_menu.visible = false
		h._refresh()
		h.reduce_motion = true
		room.enter_at = -2.0
		cues.clear()
		h.main_menu.visible = true
		h._refresh()
		room.set_process(false)
	cold_held.call()
	n0 = h.fx_n
	var held := []
	held.append(room.hold and not room.running and room.enter_at == -1.0 and room.clock == 0.0 and dice_at_rest() and dice_hidden.call() and pool_on.call() == 0.0 and all_one.call(lettering.call()) and cues.is_empty())
	room._process(30.0)
	touch(h.global_position + Vector2(8, 8), true)
	touch(h.global_position + Vector2(8, 8), false)
	room._process(30.0)
	held.append(cues.is_empty() and h.fx_n == n0 and room.clock == 0.0 and dice_at_rest() and room.shine_pos() == -1.0 and not room.dust.emitting)
	tap("play")
	held.append(not h.main_menu.visible and can_tap("deal") and h.fx_n == n0 + 2 and h.fx_last == ["dice_roll", 0])
	check("Reduce Motion on at a cold launch: nothing moves, the clock stays at zero (the Master on frame 0), no sound for 60 s with a touch; Play gives its haptic and the roll’s sound and the match opens at once (%s)" % str(held),
		not held.has(false) and held.size() == 3)
	h.main_menu.visible = true
	h.reduce_motion = false
	h.animate = false
	h._refresh()
	check("motion off again: the clock at zero and held, the dice at rest, the lettering there", room.clock == 0.0 and not room.running and dice_at_rest() and all_one.call(lettering.call()) and room.shine_pos() == -1.0)
	TableScreen.fake_device = ""


## Step 5 of build/table_blockout/paper_round.md: motion. Held (Reduce Motion, still, headless): the clock is zero, the
## entrance is skipped and used up, every light level and the lettering are at their end values, the dice at rest, no
## shine, no sound. With motion on, driven through the room's own clock at the timings of "Timing of every motion": the
## entrance once (the flames, the Master, the dice coming out of the dark where they rest, the lettering, "PLAY" last,
## then its shine), the idle (the shine every 5.5 s; the dice still), and the throw on Play;
## the dice never move before Play (Ben, 2026-12-10, Stage 11a: "One button, dice still"); a touch ends the entrance at
## once; the throw's sound is asked for once, and a room sound is not played while a card is over the menu.
## The Master is paused while the Sin pick is open (Ben, 2026-12-05; build/main_screen/MAIN_SCREEN_STAGES.md, Stage 1):
## the Sin pick's room shows the home room's Master on the frame he was on and does not bow, while its clock (the
## candles, the haze) goes on; the home room is off behind it. Closed, the home room's Master goes on from that frame.
func test_master_pause() -> void:
	await screen([], 1, true, [])
	h.main_menu.visible = true
	h.animate = true
	h.reduce_motion = false   # motion on for this check
	h._refresh()
	var room = h.room
	room.set_process(false)   # the test moves the clocks itself, through each room's own _process; from before any frame
	# passes (Stage 10a: a slow frame in between moved the clock past the frame the check names)
	await frames(2)
	var pr = h.pick_room
	room._process(2.0)
	var f_home: int = room.master_frame()
	check("pause: the home room’s Master is bowing before the Sin pick (frame %d at %.1f s)" % [f_home, room.clock], room.running and f_home == int(2.0 * room.bow_fps) % room.master_frames and f_home > 0)
	h._play_now()
	tap("pick")
	pr.set_process(false)
	var f_pick: int = pr.master_frame()
	var c0: float = pr.clock
	check("pause: the Sin pick open, its room shows the Master on the home room’s frame (%d, home %d), paused, and the home room is off behind it" % [f_pick, f_home],
		h.pick_card.is_visible_in_tree() and pr.running and pr.bow_paused and f_pick == f_home and not room.active and not room.running)
	var held := []
	for i in 6:
		pr._process(0.37)
		held.append(pr.master_frame())
	var region: Vector2 = pr.nodes.master.get_child(0).texture.region.position
	var cell: Vector2 = pr.nodes.master.get_child(0).texture.region.size
	check("pause: 2.2 s on, the Sin pick’s Master holds his frame (%s) and the atlas shows it, while its clock and candles go on (%.2f s)" % [str(held), pr.clock - c0],
		held.all(func(f): return f == f_home) and region == Vector2((f_home % 6) * cell.x, floori(f_home / 6.0) * cell.y) and pr.clock - c0 > 2.2 and room.master_frame() == f_home)
	# #59: no dice pool on the Sin pick's table either (Ben's card "Remove the pool too"); its dice stay hidden
	var pick_hidden: bool = h.Room.DICE.all(func(d): return not pr.nodes[d[0]].visible)
	var pick_pool: float = float(pr.table_mat.get_shader_parameter("dice_on"))
	check("the Sin pick’s room has no dice pool (#59, Ben’s card “Remove the pool too”): the pool %.2f, its dice hidden (%s)" % [pick_pool, str(pick_hidden)],
		pick_hidden and pick_pool == 0.0)
	tap("pick_back")
	h.to_main_menu()
	await frames(1)
	room.set_process(false)
	var back: int = room.master_frame()
	room._process(0.5)
	var on: int = room.master_frame()
	check("pause: the Sin pick closed and the menu back, the home room’s Master goes on from the held frame (%d, then %d 0.5 s on), no entrance" % [back, on],
		room.running and not pr.active and back == f_home and on == (f_home + int(0.5 * room.bow_fps)) % room.master_frames and not room.entering())
	h.animate = false
	h._refresh()


## 0.30.0: no result card. The result plays on the window it hit (the change as a badge, the frame red on a loss) and
## one short line in the active panel says what happened; the log keeps the sentence.
func test_result_card() -> void:
	await screen([4, 1, 1,  6, 5, 1,  2])
	give(0, 360)
	give(1, 500)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_points")
	check("no card covers the table: the turn goes on at once (%s)" % ", ".join(h.btn.keys()), not h.confirm_card.visible and not h.game_menu.visible and can_tap("pass") and can_tap("buy"))
	check("the change is on Player 2’s window, the frame red, and the line says what happened (%s / %s)" % [str(h.flash), h.flash_line], h.flash.get(1, "") == "−50"
		and h.btn.sin1.get_meta("state") == "hit" and h.flash_line == "Player 2 chose to lose 50." and h.log.lines()[-1].contains("Vengeful Strike (free)"))
	var big: Array = h.panels[1].strip.find_children("*", "Label", true, false).filter(func(l): return l.text == "−50")
	check("the change is in the strip under the window, not on the art: -50 in the danger red, 16 points", big.size() == 1 and big[0].get_theme_font_size("font_size") == int(ceil(h.pt(16) - 0.001))
		and big[0].get_theme_color("font_color") == h.DANGER and h.btn.sin1.find_children("*", "Label", true, false).is_empty())   # no words on the window (the info mark is gone since 0.38.0d part 8)
	tap("buy")
	check("the next tap clears the marks", h.flash.is_empty() and h.flash_line == "")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("spark_out")
	spark_pick(1)
	check("Spark of Rage out of turn: the die that changed and the points on the window, and the line names Wrath (%s / %s)" % [str(h.flash), h.flash_line],
		h.flash.get(1, "") == "−70 points" and h.flash_line == "Player 1 rerolled your 6 and it came up 2. You lose 70.")


## 0.27.0: a die bought shows at once, dashed and marked New next turn, until that turn.
func test_bought_die() -> void:
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("buy")
	var ghosts: Array = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("ghost"))
	check("after buying, a fourth die shows dashed with NEW on it", ghosts.size() == 1 and _texts(ghosts[0]).has("NEW") and h.n_dice(0).size() == 3)
	tap("pass")
	turns(3)
	tap("ready")
	ghosts = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("ghost") and not c.is_queued_for_deletion())
	check("on the buyer’s next turn it is a die like the others: no mark, and 4 dice to roll", ghosts.is_empty() and h.btn.roll.text == "Roll 4 dice")


## Test notes (0.28.1): the card shows docs/what-to-test.md, Close only; nothing changes. Since Stage 12i it is a row of the
## main menu's Settings sheet in a test build (Open), and Close comes back to the sheet; a release build has no such row.
## Since Stage 7c the card draws the file's lines by their shape (TableScreen.notes_items): the first line a heading, a
## line ending ":" a label, a "- " line a bullet with its lead phrase apart. Every word of the file is on the card.
func test_notes() -> void:
	await screen([], 1, true)
	h.main_menu.visible = true
	h._refresh()
	var file := FileAccess.get_file_as_string("res://docs/what-to-test.md").strip_edges()
	check("Stage 12i: the main menu has SETTINGS and no Test notes link", can_tap("settings") and not h.btn.has("notes"))
	tap("settings")
	check("Stage 12i: Settings (a test build) has the Test notes row, Open", can_tap("set_notes") and h.btn.set_notes.text == "Open")
	tap("set_notes")
	var items: Array = TableScreen.notes_items(file)
	var drawn: Array = h.notes_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("note"))   # Stage 12j: the sections are framed panels, the version line over them
	var seen := " ".join(_seen(h.notes_card)).replace(" ", " ").replace("\u2011", "-").replace("\n", " ")   # Stage 11a: each note's last two words are joined (no_widow); 0.38.0b: body text is broken with newlines (_wrap_even)
	var lost := []
	for it in items:
		for part in [str(it.get("lead", "")), str(it.words)]:
			if part != "" and not seen.contains(part):
				lost.append(part.left(24))
	check("Test notes: every line of the file on the card, in order, by its shape; the readout’s switch and Close only (%d lines, %d drawn; not on the card: %s)" % [items.size(), drawn.size(), "; ".join(lost.slice(0, 3))],
		h.notes_card.is_visible_in_tree() and h.notes_shown == items and drawn.size() == items.size() and lost.is_empty()
		and drawn.map(func(c): return str(c.get_meta("note"))) == items.map(func(it): return str(it.kind))
		and file.begins_with(preload("res://ui/version.gd").VERSION) and h.btn.keys() == ["notes_perf", "notes_close"])
	var kinds := {}
	for it in items:
		kinds[it.kind] = int(kinds.get(it.kind, 0)) + 1
	check("Test notes: the file has the shape the card draws: a heading first, section labels, bullets, lead phrases (%s)" % str(kinds),
		items[0].kind == "head" and int(kinds.get("label", 0)) >= 1 and int(kinds.get("item", 0)) >= 3
		and items.filter(func(it): return it.kind == "item" and str(it.get("lead", "")) != "").size() >= 1)
	var parsed: Array = TableScreen.notes_items("0.1.0, a test\n\nSetup:\nA sentence.\n- Check: the words\n- No lead here\n- A very long start that is not a lead phrase at all: the rest")
	check("notes_items: head, label, line, a bullet with a lead, a bullet without, and a long start is not a lead (%s)" % str(parsed.map(func(it): return it.kind)),
		parsed.map(func(it): return it.kind) == ["head", "label", "line", "item", "item", "item"] and parsed[3].lead == "Check" and parsed[3].words == "the words"
		and str(parsed[4].get("lead", "")) == "" and str(parsed[5].get("lead", "")) == "" and parsed[1].words == "Setup")
	tap("notes_close")
	check("Close goes back to the Settings sheet (Stage 12i), and Done to the main menu", not h.notes_card.visible and h.settings_card.visible and can_tap("settings_done"))
	tap("settings_done")
	check("Done: the main menu", not h.settings_card.visible and can_tap("play"))
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	check("Phase B: the pass page has no Test notes (the main menu’s Settings has them)", not can_tap("notes") and not can_tap("set_notes") and can_tap("ready"))
	h.test_notes = false
	h.main_menu.visible = true
	h._refresh()
	tap("settings")
	check("the switch off (a release build): SETTINGS on the main menu, and no Test notes row in Settings", h.settings_card.visible and not can_tap("set_notes") and can_tap("set_motion") and can_tap("set_tips") and can_tap("settings_done"))
	tap("settings_done")
	h.test_notes = true


## Stage 11d1: Charm's refusals (game/rules.gd, block): not a player in Purgatory, not a player on 2 dice, not the same
## player twice running; each greyed with its reason on the target card's row.
func test_charm_targets() -> void:
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	h.s.seats[1].purgatory = true
	h.s.seats[1].last_roll = [1, 2, 3]
	h.s.seats[2].dice = 2
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	check("Charm: a player in Purgatory is greyed with In Purgatory, a player on 2 dice with 2 dice left; the other can be tapped (%s / %s)" % [row_words(1), row_words(2)],
		not can_tap("target1") and row_words(1) == "In Purgatory" and not can_tap("target2") and row_words(2) == "2 dice left" and can_tap("target3"))
	tap("target3")
	tap("pass")
	turns(3)
	h.s.seats[1].purgatory = false
	h.s.seats[2].dice = 3
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	check("Charm on the next turn: the last player charmed is greyed, Not the last target twice; the others can be tapped (%s)" % row_words(3),
		not can_tap("target3") and row_words(3).replace("\n", " ").contains("Not twice in a row") and can_tap("target1") and can_tap("target2"))


## Whole matches by taps alone on seeded dice with the Sins dealt: any button on screen, at random, to a winner.
func test_whole_match() -> void:
	for c in [[7, 4], [8, 4], [9, 4], [10, 4], [11, 2], [12, 2], [13, 2], [14, 3]]:
		var seed_value: int = c[0]
		await screen(null, seed_value, true, [])
		if c[1] != 4:
			set_seats(c[1])   # Stage 13d2: setup offers people 1 to 4 on 4 seats; the 2- and 3-seat tables are set in code
		tap("deal")
		var pick := RandomNumberGenerator.new()
		pick.seed = seed_value
		var taps := 0
		var events := {}
		var stuck := ""
		while h.s.phase != Rules.OVER and taps < 60000:
			taps += 1
			var keys := []
			for k in h.btn:
				if can_tap(k) and k != "menu" and not k.begins_with("sin"):
					keys.append(k)
			if keys.is_empty():
				stuck = "no button to tap: %s" % shown()
				break
			# pass less often than the rest, so turns have things happen in them
			var key: String = keys[pick.randi_range(0, keys.size() - 1)]
			if key == "pass" and keys.size() > 1 and pick.randi_range(0, 2) > 0:
				continue
			tap(key)
			if h.event != "":
				events[h.event.split(" used ")[-1].split(":")[0].split(" on ")[0]] = true
			if Rules.total_dice(h.s) != c[1] * 3 + 6:
				stuck = "%d dice" % Rules.total_dice(h.s)
				break
			if taps % 500 == 0:
				await process_frame
		check("seed %d, %d players: a whole match by random taps ends in a winner or a draw (%d taps, round %d, %s; %s)" % [seed_value, c[1], taps, h.s.round_number,
			", ".join(h.s.seats.map(func(p): return p.sin)), stuck], stuck == "" and (h.s.winner >= 0) != (h.s.draw.size() >= 2))
		check("seed %d: the winner screen is up" % seed_value, (h.title.text.ends_with(" wins") or h.title.text == "Draw") and can_tap("end_sins"))


## docs/layout-v2.md's frame tables are the code's: every zone and seat frame of every size, at 2, 3 and 4 players.
func test_frames_doc() -> void:
	var doc := FileAccess.get_file_as_string("res://docs/layout-v2.md")
	var dev := ""
	var n := 4
	var want := {}   # [device, n, row name] -> [x, y, w, h]
	# The repo stores the doc with LF, but a Windows checkout with core.autocrlf=true gives CRLF: drop the CR, or
	# "2 players:" never ends with " players:" and every 2- and 3-player seat row reads as missing.
	for line in doc.replace("\r", "").split("\n"):
		if line.begins_with("## ") and dev != "":
			break   # the frames end where the swatches begin
		if line.begins_with("### ") and line.contains("(`"):
			dev = line.get_slice("(`", 1).get_slice("`", 0)
			n = 4
		elif dev != "" and line.length() > 10 and line.substr(1).begins_with(" players:"):
			n = int(line.left(1))   # "2 players: window zone ..." starts each player count's zone and seat tables
		elif dev != "" and line.begins_with("| ") and not line.begins_with("| Zone") and not line.begins_with("| Seat") and not line.begins_with("|---"):
			var cells: Array = Array(line.split("|")).map(func(c): return c.strip_edges()).filter(func(c): return c != "")
			if cells.size() == 2:
				want[[dev, n, cells[0]]] = _rect_of(cells[1])   # the zones depend on the player count (Stage 4)
			elif cells.size() == 5:
				for j in 4:
					want[[dev, n, "%s %s" % [cells[0], ["window", "plate", "dice", "strip"][j]]]] = _rect_of(cells[j + 1])
	var bad := []
	var counted := 0
	for device in TableScreen.SUPPORTED:
		for seats_n in [2, 3, 4]:
			TableScreen.fake_device = device
			await screen([], 1, false, ["gluttony", "lust", "wrath", "pride"].slice(0, seats_n), tall_of(device))
			if seats_n != 4:
				h.seats = seats_n
				h.sins = ["gluttony", "lust", "wrath", "pride"].slice(0, seats_n)
				h.new_match(h.sins.duplicate(), false)
			tap("ready")
			var f: Dictionary = h._frames()
			var o: Vector2 = Vector2(h.safe_l, h.safe_t) / h.pt_k
			var got := {}
			# every player count has its own zone table: the window zone, and so the table, depend on it (Stage 4)
			var names := {"top bar": "bar", "seat row": "seats", "table": "table", "hint": "hint", "tokens": "tokens", "bottom button": "bottom"}
			for k in names:
				got[k] = f[names[k]]
			var tp: Vector2 = f.table.position
			# Stage 12g: the score bar and its three sections (the number, POT and the total; the pill row is gone)
			for k in [["score bar", "t_bar"], ["bar, DICE LEFT", "t_pot"], ["bar, THIS TURN (number)", "t_score"], ["bar, TOTAL", "t_total"]]:
				got["table: " + k[0]] = Rect2(tp + f[k[1]].position, f[k[1]].size)
			got["table: band (card, PURGATORY)"] = f.card
			got["table: dice (die %d)" % int(f.die)] = Rect2(tp + f.t_dice.position, f.t_dice.size)
			for i in seats_n:
				for part in ["window", "plate", "dice", "strip"]:
					got["P%d %s" % [i + 1, part]] = f.cols[i][part]
			for k in got:
				var key := [device, seats_n, k]
				if not want.has(key):
					bad.append("%s %dp %s missing in the doc" % [device, seats_n, k])
					continue
				var r: Rect2 = got[k]
				var w: Array = want[key]
				var vals := [r.position.x + o.x, r.position.y + o.y, r.size.x, r.size.y]
				counted += 1
				for j in 4:
					if absf(vals[j] - w[j]) > 0.6:
						bad.append("%s %dp %s: %s, doc %s" % [device, seats_n, k, str(vals.map(func(v): return snappedf(v, 0.1))), str(w)])
						break
	TableScreen.fake_device = ""
	check("docs/layout-v2.md’s frames are the code’s (%d frames; %s)" % [counted, " | ".join(bad.slice(0, 4))], bad.is_empty() and counted >= 216)   # 216 since Stage 12g (the bar and its three sections for the score, pot and pill rows); 207 since Stage 11d2   # the 3 supported sizes (Ben, 2026-11-29), zones at 2, 3 and 4 players (Stage 4)


## Layout B (Stage 4; Ben, 2026-12-05: "B, Score up"): the window zone is as tall as this player count's windows; a roomy
## table has the 56 score and room for its rows (245.5 or taller), a tight one keeps 40; the dice never cover the band,
## never pass their row or DIE_PART of the table (#116; five across and 72 until then), and the table keeps its 360 cap. The numbers Ben's card named: on the iPhone the score
## 56, the windows 134 tall at 2 and 3, and the SE keeps 40. Since Stage 11d2 (Ben's card "Line them up at 16 (Rec.)")
## five dice fit inside the 16 inset on every table, so the iPhones' dice are 55 (311 pt for five; 56 needed 312).
## Since Stage 11d3 (Ben's card after 11d2b, "Shorter windows (Rec.)") the windows give a 2- or 3-player table what the
## 4-player board needs: number 56 and dice 49 at every count on the iPhones, the windows still over 108.
func test_layout_b() -> void:
	var bad := []
	var seen := {}
	for device in TableScreen.SUPPORTED:
		for seats_n in [2, 3, 4]:
			var sins: Array = ["gluttony", "lust", "wrath", "pride"].slice(0, seats_n)
			TableScreen.fake_device = device
			await screen([6, 5, 4], 1, false, ["gluttony", "lust", "wrath", "pride"], tall_of(device))
			if seats_n != 4:
				h.seats = seats_n
				h.sins = sins
				h.new_match(sins.duplicate(), false)
			tap("ready")
			tap("roll")
			await frames()
			var f: Dictionary = h.lay
			var tag := "%s %dp" % [device, seats_n]
			var wh: float = f.cols[0].window.size.y
			if absf(f.win - wh) > 0.05:   # every window height (Stage 7e, audit 10.4: windows of 100 or taller were skipped)
				bad.append("%s: window zone %.1f, windows %.1f" % [tag, f.win, wh])
			var th: float = f.table.size.y
			if f.roomy and ((int(f.score_pt) != 56 and int(f.score_pt) != 40) or th < 245.0):   # 40 where the 11d2b figures leave the dice under DIE_FLOOR
				bad.append("%s: roomy table %.1f, score %d" % [tag, th, int(f.score_pt)])
			if not f.roomy and int(f.score_pt) != 40:
				bad.append("%s: tight table, score %d" % [tag, int(f.score_pt)])
			if f.t_dice.position.y < f.t_band.end.y - 0.01 or f.die > f.table.size.x * h.DIE_PART + 0.01 or 3.0 * f.die + 16.0 > f.t_dice.size.x + 0.01 or th > 360.01:
				bad.append("%s: dice %d at %.1f under a band ending %.1f, table %.1f" % [tag, int(f.die), f.t_dice.position.y, f.t_band.end.y, th])
			var big: Label = null
			for c in h.table_node.find_children("*", "Label", true, false):   # Stage 12g: in the score bar
				if c.has_meta("score"):
					big = c
			if big == null or big.get_theme_font_size("font_size") != int(ceil(h.pt(float(f.score_pt)) - 0.001)):
				bad.append("%s: the score label is not drawn at %d" % [tag, int(f.score_pt)])
			seen[tag] = [snappedf(wh, 0.1), int(f.score_pt), int(f.die)]
	TableScreen.fake_device = ""
	# Stage 12g: the score bar and the band card's room make the board 3 taller (273.7 for 270.7), so the iPhone's windows
	# are 106.1 at every count (108.7 at 2 and 3 players, 108.0 at 4 before) and the Max's 115.6 at 2 and 3 (118.1); the
	# SE's dice 45 at 2 and 3 players, 56 at 4 (58 before): handoff_stage_12g.md. Since 0.38.0c row 18 (the hint 52, was
	# 44) the windows give its 8: 100 on the iPhone (its floor), 107.6 on the Max; the SE's 4-player table gives it (dice 48)
	var named: bool = str(seen.get("iphone 2p", [])) == str([100.0, 56, 65]) and str(seen.get("iphone 3p", [])) == str([100.0, 56, 65]) and str(seen.get("iphone_max 2p", [])) == str([107.6, 56, 67]) and str(seen.get("iphone 4p", [])) == str([100.0, 56, 65])
	check("layout B: window zone = windows, score 56 or 40 roomy / 40 tight, dice clear of the band, inside their row, a fifth of the table and 360 caps; iPhone windows 100 at every count (Max 107.6), number 56, three dice of 65 as at 4p (#116) (%s; %s)" % [" | ".join(bad.slice(0, 4)), str(seen)], bad.is_empty() and named and seen.size() == 9)


## Stage 6 and 6b: the felt table, and the candlelight behind the board (no picture). On every supported phone and the
## SE: the background layer is the turn page's first child (under the board, the effects and the controls), reaches the
## screen's edges and draws no picture; its pool is centered on the table; its swell is held at rest while still; the
## table is the felt drawn in its own node (no placeholder fill) and is still counted as one rounded rectangle. The
## baked room of Stage 6 is gone from the assets.
func test_board_art() -> void:
	var bad := []
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([6, 5, 4], 1, false, ["gluttony", "lust", "wrath", "pride"], tall_of(device))
		tap("ready")
		tap("roll")
		await frames()
		var turn: Control = h.page
		var bg: Control = turn.get_child(0) if turn.get_child_count() > 0 else null
		var names: Array = turn.get_children().map(func(c): return str(c.name))
		if bg == null or bg.name != "background" or names.find("board") != 1 or names.find("effects") != 2 or names.find("controls") != 3:
			bad.append("%s: layers %s" % [device, str(names)])
			continue
		if absf(bg.offset_left + h.safe_l) > 0.01 or absf(bg.offset_top + h.safe_t) > 0.01 or absf(bg.offset_right - h.safe_r) > 0.01 or absf(bg.offset_bottom - h.safe_b) > 0.01:
			bad.append("%s: the background does not reach the screen’s edges" % device)
		if not bg.find_children("*", "TextureRect", true, false).is_empty() or not (bg.material is ShaderMaterial):
			bad.append("%s: the background is not the drawn candlelight" % device)
		else:
			var want: Vector2 = h.table_node.get_global_rect().get_center() - bg.get_global_rect().position
			var got: Vector2 = bg.material.get_shader_parameter("center_px")
			if got.distance_to(want) > 1.0:
				bad.append("%s: the pool is at %s, the table’s center at %s" % [device, str(got), str(want)])
		var g = h.board_glow
		if g == null or g != bg or not g.held or g.is_processing() or g.flick() != 0.0:
			bad.append("%s: the candlelight is not held at rest while still" % device)
		var art: Control = h.table_node.get_node_or_null("surface_art")
		if art == null or not (art.material is ShaderMaterial) or not (h.table_node.get_theme_stylebox("panel") is StyleBoxEmpty):
			bad.append("%s: the table is not the drawn felt" % device)
		var c0: Dictionary = h.shape_counts(h.table_node)
		if c0.box < 1:
			bad.append("%s: the table is not counted as a rounded rectangle" % device)
	# the swell moves on its own clock when it may, and goes back to rest when held again
	var moved := false
	if h.board_glow != null:
		h.board_glow.held = false
		h.board_glow._process(0.0)
		moved = h.board_glow.is_processing()
		var t: float = Time.get_ticks_msec() / 1000.0
		moved = moved and absf(h.board_glow.flick() - h.board_glow.swell_at(t)) < 0.05
		h.board_glow.held = true
		moved = moved and not h.board_glow.is_processing() and h.board_glow.flick() == 0.0
	TableScreen.fake_device = ""
	var gone := not DirAccess.dir_exists_absolute("res://assets/art/room/board_bg")
	check("Stage 6b: background layer first and full-screen, drawn candlelight (no picture) with its pool on the table, held at rest while still and swelling when not, the felt table counted as one box (%s); the baked room gone from the assets (%s)" % [" | ".join(bad.slice(0, 4)), str(gone)], bad.is_empty() and moved and gone)


## Every size (TableScreen.DEVICES, with its insets) and every turn-screen state: nothing off screen or in the unsafe
## areas, nothing cut off, every button 44 points or taller, no text under 13.0 real points, sentences 16.0 or more,
## five sizes at most, one plate form per row.
func test_all_sizes() -> void:
	for device in TableScreen.SUPPORTED:
		v2_probs = {}
		await v2_states(device, v2_at, true)
		var lines := []
		for k in v2_probs:
			lines.append("%s: %s" % [k, "; ".join(v2_probs[k].slice(0, 3))])
		check("v2 at %s (%s layout points): every state on screen, inside the safe area, nothing cut off, buttons 44+, text 13.0+, sentences 16.0+, at most 5 sizes, one plate form (%s)" % [device, str((h.size / h.pt_k).round()), " | ".join(lines)], v2_probs.is_empty())
	TableScreen.fake_device = ""

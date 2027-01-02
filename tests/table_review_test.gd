## Table screen tests (part of what was tests/table_test.gd until Stage 11b; the helpers are in tests/table_base.gd):
## The layout v2 reviews: the box budget, fixed seats, resizing, phase B pages, reveal cards, names that fit, cues,
## dead ends and Tribute in Purgatory.
## godot --headless --path . --script res://tests/table_review_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("table_review_test", [
		test_box_budget,
		test_seats_fixed,
		test_token_hint,
		test_resize,
		test_phase_b,
		test_review_b,
		test_review_c,
		test_review_d,
		test_roll_reveal,
		test_reveal_card,
		test_item10,
		test_bought_slot,
		test_feast_preview,
		test_armed_tap_backs_out,
		test_names,
		test_name_fit,
		test_cues,
		test_no_leaks,
		test_dead_ends,
		test_tribute_purgatory,
	])


## No turn-screen state draws more than TableScreen.BOX_LIMIT rounded rectangles at 4 players (393 x 852): 26 until Stage
## 11d2b (Ben's card "Raise to 27 (Rec.)", after the total's pill took the nine-dice turn to 27); 33 for the framed board
## (Stage 12g). Since Stage 13a (Ben's card "Count the card alone (Rec.)") the limit is for the turn page: a card up over
## the dim (an action card on the page, or a reading card: seat, Sin, ledger, log) is counted by itself against
## TableScreen.CARD_BOX_LIMIT, and the page under it against BOX_LIMIT as before.
func test_box_budget() -> void:
	box_counts = {}
	card_counts = {}
	await v2_states("iphone", _count_at)
	# the reading cards, each over the turn page (Stage 12j's probe, scratch/stage12j/boxes_probe.gd)
	TableScreen.fake_device = "iphone"
	await table_at("iphone", 0, [4, 5, 1, 6, 2])
	tap("roll")
	tap("buy")
	tap("sin1")
	await _count_at("seat card")
	tap("seat_sin")
	await _count_at("Sin card")
	tap("close")
	tap("ledger_open")
	await _count_at("ledger card")
	tap("ledger_log")
	await _count_at("log over the ledger")
	tap("close_log")
	tap("ledger_close")
	var over := []
	var all := []
	for k in box_counts:
		var c: Dictionary = box_counts[k]
		all.append("%s %d (die %d, plate %d, box %d, dashed %d, arch %d)" % [k, c.rounded_rects, c.die, c.plate, c.box, c.dashed, c.arch])
		if c.rounded_rects > TableScreen.BOX_LIMIT and not (k == "2 players" or k == "3 players"):
			over.append("%s %d" % [k, c.rounded_rects])
	print("rounded rectangles at 393 (the page): ", ", ".join(all))
	check("at most %d rounded rectangles on the page in every 4-player state at 393 (%s)" % [TableScreen.BOX_LIMIT, ", ".join(over)], over.is_empty() and box_counts.size() >= 24)
	var cover := []
	var call := []
	for k in card_counts:
		var c: Dictionary = card_counts[k]
		call.append("%s %d" % [k, c.rounded_rects])
		if c.rounded_rects > TableScreen.CARD_BOX_LIMIT:
			cover.append("%s %d" % [k, c.rounded_rects])
	print("CARD BOXES (a card’s own): ", ", ".join(call))
	check("a card up draws at most %d rounded rectangles of its own (%s)" % [TableScreen.CARD_BOX_LIMIT, ", ".join(cover)], cover.is_empty())
	for k in ["seat card", "Sin card", "ledger card", "log over the ledger", "Strike: the target chooses"]:
		check("the box count has a card up in ‘%s’" % k, card_counts.has(k))
	TableScreen.fake_device = ""


## All players sit in one fixed row in seat order and never reshuffle: each seat's column and window stay where they
## are whoever's turn it is, and only the active seat lights up.
func test_seats_fixed() -> void:
	TableScreen.fake_safe = true
	await screen([4, 5, 1, 6, 6, 6, 4, 4, 4, 5, 5, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], 2340)
	var first := []
	var bad := []
	for turn in 8:
		tap("ready")
		var at := []
		var lit := []
		for i in 4:
			at.append([h.panels[i].tile.get_global_rect(), h.btn["sin%d" % i].get_meta("sin")])
			if str(h.btn["sin%d" % i].get_meta("state")).begins_with("active"):
				lit.append(i)
		if first.is_empty():
			first = at
		for i in 4:
			# across the screen they never move; down it all four go together, as the page makes room for what is on it
			# (Ben's card "Share the space (Recommended)", 2026-12-29)
			if absf(at[i][0].position.x - first[i][0].position.x) > 0.5 or absf(at[i][0].size.x - first[i][0].size.x) > 0.5 or absf(at[i][0].position.y - at[0][0].position.y) > 0.5 or at[i][1] != first[i][1]:
				bad.append("turn %d seat %d moved" % [turn, i])
		if lit != [h.s.turn]:
			bad.append("turn %d lit %s, turn is %d" % [turn, str(lit), h.s.turn])
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")
	check("8 turns: every seat stays in its place in seat order, and only the player whose turn it is lights up (%s)" % ", ".join(bad), bad.is_empty())
	TableScreen.fake_safe = false


## Tokens: name and cost only; a tap on a dimmed token puts its reason in the hint, a long press its detail (and does
## not fire it); no row only says why it is off.
func test_token_hint() -> void:
	TableScreen.fake_safe = true
	await screen([4, 5, 1], 1, false, ["gluttony", "pride", "wrath", "envy"], 2340)
	tap("ready")
	check("before the roll Feast is a dimmed token, name and cost only (%s)" % str(_texts(h.btn.feast)), not can_tap("feast") and h.btn.feast.modulate.a < 0.5 and _texts(h.btn.feast) == ["Feast", "Free"])
	await press("feast")
	check("a tap on the dimmed Feast puts the reason in the hint (%s)" % h.title.text, h.title.text == "Feast: After your roll.")
	await press("bite")
	check("and on Bite, with the rules’ own reason (%s)" % h.title.text, h.title.text == "Voracious Bite: " + h.Rules.block(h.s, "bite") and not can_tap("bite"))
	tap("roll")
	var before: int = h.s.seats[0].points
	await press("feast", 0.6)
	check("a long press on Feast shows what it does and does not use it (%s)" % h.title.text, h.title.text == "Feast: +70, your 4 leaves the game." and h.act.is_empty() and h.s.seats[0].points == before)
	await press("buy", 0.6)
	check("a long press on Buy a die shows its detail (%s)" % h.title.text, h.title.text.begins_with("Buy a die: 50 points") and h.s.seats[0].bought == 0)
	await press("feast")
	check("a short tap on Feast arms it: the gold Confirm and Cancel on its band card (Stage 12f)", can_tap("confirm") and _on_card(h.btn.back) and _on_card(h.btn.confirm) and h.btn.confirm.get_meta("piece", "") == "frame_gold")
	TableScreen.fake_safe = false


## Folding, unfolding and turning the device mid-match: the turn screen is drawn again at the new size, the match
## is not touched, and nothing is off screen at either size.
func test_resize() -> void:
	TableScreen.fake_device = "iphone"
	await screen([6, 5, 4, 2, 1], 1, false, ["gluttony", "lust", "wrath", "pride"], tall_of("iphone"))
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("bite")
	var match_before := [h.s.turn, h.s.phase, h.act.duplicate(true), h.s.seats.map(func(p): return [p.points, p.dice, p.last_roll.duplicate()]), h.log.lines().size()]
	var bad := []
	var shapes := [["iphone_max", tall_of("iphone_max")], ["iphone17", tall_of("iphone17")], ["iphone", tall_of("iphone")]]
	for sh in shapes:
		TableScreen.fake_device = sh[0]
		frame.size = Vector2(1080, sh[1])
		h._apply_safe()
		await frames()
		var f: Dictionary = h._match_frames(h._page_needs())
		var tbl: Rect2 = h.table_node.get_global_rect()
		var want := Rect2((f.table.position) * h.pt_k + h.global_position, f.table.size * h.pt_k)
		if (tbl.position - want.position).length() > 1.0 or (tbl.size - want.size).length() > 1.0:
			bad.append("%s: the table %s, not %s" % [sh[0], str(tbl), str(want)])
		if f.land:
			bad.append("%s: landscape %s" % [sh[0], str(f.land)])
		var p := layout_problems() + type_problems()
		if not p.is_empty():
			bad.append("%s: %s" % [sh[0], "; ".join(p.slice(0, 3))])
		if not (can_tap("target1") and can_tap("back")):
			bad.append("%s: Bite no longer armed" % sh[0])
	var match_after := [h.s.turn, h.s.phase, h.act.duplicate(true), h.s.seats.map(func(p): return [p.points, p.dice, p.last_roll.duplicate()]), h.log.lines().size()]
	check("resized mid-turn (folded, unfolded, folded, an iPad half window, iPad portrait; portrait only): redrawn at each size, Bite still armed, the match the same (%s)" % " | ".join(bad), bad.is_empty() and match_before == match_after)
	tap("target1")
	check("and the turn goes on: the Bite lands after the resizes (%s)" % h.flash_line, h.act.is_empty() and h.flash_line.begins_with("You stole") and h.log.lines()[-1].contains("Voracious Bite"))
	TableScreen.fake_device = ""


## Phase B at all 13 sizes: every page and state on screen, inside the safe area, nothing cut off, taps 44+, text
## 13.0+, sentences 16.0+, at most 5 sizes, at most 26 rounded rectangles, at most one gold button.
func test_phase_b() -> void:
	for device in TableScreen.SUPPORTED:
		pb_probs = {}
		pb_counts = {}
		await pb_pages(device)
		var lines := []
		for k in pb_probs:
			lines.append("%s: %s" % [k, "; ".join(pb_probs[k].slice(0, 3))])
		check("Phase B at %s: every page on screen and safe, nothing cut off, taps 44+, text 13.0+, sentences 16.0+, at most 5 sizes and 26 boxes, one gold button (%s)" % [device, " | ".join(lines)], pb_probs.is_empty() and pb_counts.size() >= 22)
		if device == "iphone":
			var all := []
			for k in pb_counts:
				var c: Dictionary = pb_counts[k]
				all.append("%s %d (die %d, plate %d, box %d, dashed %d, arch %d)" % [k, c.rounded_rects, c.die, c.plate, c.box, c.dashed, c.arch])
			print("Phase B shapes at 393: ", ", ".join(all))
	TableScreen.fake_device = ""


## Phase B review: one wording on the Sin
## pick's card and a tapped window's card, ability names in Cinzel Bold.
func test_review_b() -> void:
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([4, 5, 1], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
		await frames()
		tap("pick")
		h._on_pick("wrath")
		tap("pick_rules")
		await frames()
		var pick_words: String = h.sin_words.trim_prefix("Wrath ")
		var bold_names := true
		for l in h.pick_card.find_children("*", "Label", true, false):
			if l.text == "SPARK OF RAGE" or l.text == "VENGEFUL STRIKE":   # Stage 12j: the panels' names in capitals
				var f: Font = l.get_theme_font("font")
				bold_names = bold_names and f is FontVariation and f.variation_opentype == h.cinzel_bold.variation_opentype and f.base_font == h.cinzel_bold.base_font
		tap("pick_rules_close")
		tap("pick_back")
		tap("deal")
		tap("ready")
		tap("sin0")
		tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
		await frames()
		var match_words: String = h.sin_words.trim_prefix("Player 1: Wrath ")
		check("%s: the Sin pick’s card and the in-match card say the same (%d and %d words), ability names in Cinzel Bold (%s)" % [device, pick_words.split(" ").size(), match_words.split(" ").size(), "" if pick_words == match_words and bold_names else "%s | %s | bold %s" % [pick_words.left(60), match_words.left(60), str(bold_names)]],
			pick_words == match_words and bold_names and match_words.contains("Spark of Rage"))
		tap("close")
	TableScreen.fake_device = ""


## At the three supported sizes (Ben, 2026-11-29): setup has no ScrollContainer and opening How to play from it moves
## nothing on it; every Sin's card shows whole on the Sin pick (its bottom above Take); tapping a Sin moves no window.
func test_review_c() -> void:
	var moved := []
	var cut := []
	var shifted := []
	var scrolls := []
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([4, 5, 1], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
		await frames()
		if not h.howto.find_children("*", "ScrollContainer", true, false).is_empty():
			scrolls.append(device)
		var before := {}
		for k in ["people1", "people2", "people3", "people4", "deal", "pick", "setup_rules", "sins_menu"]:
			before[k] = h.btn[k].get_global_rect().position
		tap("setup_rules")
		tap("rules_done")
		await frames()
		for k in before:
			if h.btn[k].get_global_rect().position.distance_to(before[k]) > 0.5:
				moved.append("%s %s" % [device, k])
		tap("pick")
		await frames()
		# picker v2: the window in view is at the same place for every Sin; each Sin's rules sheet whole above its Close
		var win0: Rect2 = h.pick_pages[0].get_child(0).get_global_rect()
		for k in h.Config.SINS.size():
			var sin: String = h.Config.SINS[k]
			h._on_pick(sin)
			await frames()
			if h.pick_pages[k].get_child(0).get_global_rect() != win0:
				shifted.append("%s %s" % [device, sin])
			tap("pick_rules")
			await frames()
			# Stage 12j: the Sin sheet's panels end above Close, or the sheet scrolls (sin_sheet_fit)
			var sc: ScrollContainer = h.pick_card.find_children("*", "ScrollContainer", true, false).filter(func(c): return c.has_meta("sin_scroll"))[0]
			var panels: Array = sc.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("ability_panel"))
			var end_y: float = panels[-1].get_global_rect().end.y
			var close_y: float = h.btn.pick_rules_close.get_global_rect().position.y
			if (end_y > close_y + 0.5 and not h.sin_sheet_fit.scrolls) or h.pick_texts["rules: Sin name (Cinzel Bold 20)"].get_global_rect().position.y < h.get_global_rect().position.y:
				cut.append("%s %s: the words end at %.0f, Close at %.0f" % [device, sin, end_y / h.pt_k, close_y / h.pt_k])
			tap("pick_rules_close")
	check("setup: no ScrollContainer at the three sizes (%s)" % ", ".join(scrolls), scrolls.is_empty())
	check("setup: How to play opens and closes, and nothing on setup has moved (%s)" % "; ".join(moved.slice(0, 4)), moved.is_empty())
	check("Sin pick: every Sin’s rules sheet whole above its Close at the three sizes (%s)" % "; ".join(cut.slice(0, 4)), cut.is_empty())
	check("Sin pick: going to a Sin moves no window (%s)" % ", ".join(shifted.slice(0, 4)), shifted.is_empty())
	TableScreen.fake_device = ""


func test_review_d() -> void:
	var bad := []
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([4, 5, 1], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
		tap("setup_rules")
		for i in h.HOWTO.size():
			await frames()
			var lp := layout_problems()
			if h.rules_words.text.replace("\n", " ") != h.HOWTO[i].replace("\n", " ") or h.rules_count.text != "%d / %d" % [i + 1, h.HOWTO.size()] or not lp.is_empty():
				bad.append("%s card %d: ‘%s’ %s %s" % [device, i + 1, h.rules_words.text.left(20), h.rules_count.text, "; ".join(lp.slice(0, 2))])
			if i < h.HOWTO.size() - 1:
				tap("rules_next")
		tap("rules_done")
	check("How to play at the three sizes: 8 cards, one rule each in order, words unchanged, n / 8, nothing cut or off screen (%s)" % "; ".join(bad.slice(0, 4)), bad.is_empty())
	TableScreen.fake_device = ""
	await screen([4, 5, 1], 1, true)
	tap("setup_rules")
	check("from setup: card 1, Back off, Next on, Done", h.rules_page.visible and h.rules_i == 0 and not can_tap("rules_back") and can_tap("rules_next") and can_tap("rules_done") and not can_tap("deal"))
	var dice: Array = []
	for c in h.rules_card.find_children("*", "", true, false):
		if c.has_meta("rules_dice"):
			dice = c.get_meta("rules_dice")
	check("card 1 (rolling, 4, 5 or 6 score) has the dice 4, 5 and 6 drawn beside it (%s)" % str(dice), dice == [4, 5, 6])
	rules_swipe(-200)
	check("a swipe left turns to card 2 (%s)" % h.rules_count.text, h.rules_i == 1)
	rules_swipe(200)
	check("a swipe right turns back to card 1", h.rules_i == 0)
	rules_swipe(0)
	check("a tap on the card turns to the next", h.rules_i == 1)
	tap("rules_back")
	check("Back turns back", h.rules_i == 0)
	for k in 10:
		if can_tap("rules_next"):
			tap("rules_next")
	check("on the last card Next is off (%s)" % h.rules_count.text, h.rules_i == 3 and not can_tap("rules_next") and h.rules_count.text == "4 / 4")
	tap("rules_done")
	check("Done goes back to setup", not h.rules_page.visible and can_tap("deal") and can_tap("pick"))
	tap("deal")
	tap("ready")
	tap("menu")
	tap("menu_rules")
	check("from the Menu: How to play over the match", h.rules_page.visible and can_tap("rules_done") and not can_tap("menu_close"))
	tap("rules_done")
	check("Done goes back to the Menu", not h.rules_page.visible and can_tap("menu_close"))
	tap("menu_close")
	h.to_main_menu()
	await frames()
	tap("main_rules")
	check("from the main menu: How to play over it", h.rules_page.visible and can_tap("rules_done"))
	tap("rules_done")
	check("Done goes back to the main menu", not h.rules_page.visible and can_tap("play"))


## A roll with the transitions on: until the reveal ends the roller's plate keeps its old total, and a tap on a token does
## nothing. Stage 12b (the brief: "Tap to skip ends it at once"): a second tap on the table or a control while the roll
## is revealed ends the reveal and does nothing else; the tap after it acts.
func test_roll_reveal() -> void:
	TableScreen.fake_device = "iphone"   # 786 x 1704 (twice its points): the whole screen inside the test window, so a pushed tap reaches it
	await screen([6, 6, 5, 4, 1], 1, false, ["gluttony", "lust", "wrath", "pride"], 1704, 786)
	h.animate = true
	give(1, 100)   # Player 2 leads before the roll; Player 1's roll takes the lead
	tap("ready")
	lit()
	await big_ready()   # #101: Roll has just come
	var roll_at := centre("roll")
	var buy_at := centre("buy")
	var leader_before: bool = h.panels[1].plate.get_meta("leader")
	await finger(roll_at)
	var after_roll: int = h.log.entries.size()
	var pts: int = h.s.seats[0].points
	check("a real tap on Roll rolls (log %d, points %d) and the plate still shows 0, the crown still on Player 2 (%s, %s)" % [after_roll, pts, h.panels[0].points.text, str(leader_before)],
		pts > 100 and h.panels[0].points.text == "0" and h.panels[1].plate.get_meta("leader") and h.reveal_at > 0.0)
	await finger(roll_at)
	check("a second tap on Roll while the dice land ends the reveal and does nothing else (turn %d, log %d, bought %d, points %d)" % [h.s.turn, h.log.entries.size(), h.s.seats[0].bought, h.s.seats[0].points],
		h.s.turn == 0 and h.log.entries.size() == after_roll and h.s.seats[0].bought == 0 and h.s.seats[0].points == pts and h.rev.is_empty() and not h.holding)
	await _game_wait(h.ANIM_POINTS + 0.1)
	check("then the plate shows %d (%s), the crown moves to Player 1, and End turn takes a tap" % [pts, h.panels[0].points.text],
		h.panels[0].points.text == str(pts) and h.panels[0].plate.get_meta("leader") and not h.panels[1].plate.get_meta("leader") and can_tap("pass"))
	await finger(buy_at)
	check("the tap after it acts: Buy buys (bought %d)" % h.s.seats[0].bought, h.s.seats[0].bought == 1)
	await _game_wait(1.0)
	await finger(centre("pass"))
	check("then a real tap on End turn ends the turn", h.s.turn == 1)
	TableScreen.fake_device = ""


## During the roll reveal a Sin window can still be tapped: opening and closing its card does not show the new total,
## the crown or End turn before the dice have landed.
func test_reveal_card() -> void:
	TableScreen.fake_device = "iphone"   # at 786 x 1704 (twice its points): the whole screen inside the test window
	await screen([6, 6, 5, 4, 1], 1, false, ["gluttony", "lust", "wrath", "pride"], 1704, 786)
	h.animate = true
	give(1, 100)
	tap("ready")
	await _game_wait(3 / 60.0)
	tap("roll")
	var pts: int = h.s.seats[0].points
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	await _game_wait(2 / 60.0)
	tap("close")
	await _game_wait(2 / 60.0)
	check("a Sin card opened and closed while the dice land: the plate still 0, the crown on Player 2, End turn off (%s, %s, %s)" % [h.panels[0].points.text, str(h.panels[1].plate.get_meta("leader")), str(can_tap("pass"))],
		h.panels[0].points.text == "0" and h.panels[1].plate.get_meta("leader") and not can_tap("pass") and h.holding)
	await _game_wait(h.reveal_at + h.reveal_after() + h.ANIM_POINTS + 0.15)
	check("then, once landed, the plate shows %d (%s), the crown moves and End turn is on" % [pts, h.panels[0].points.text],
		h.panels[0].points.text == str(pts) and h.panels[0].plate.get_meta("leader") and can_tap("pass"))
	TableScreen.fake_device = ""


## Item 10 of docs/full-inventory.md (Ben approved, 2026-11-29): the Hubris odds count Lethargic Aura, and the Buy
## line counts the dice that go back or come home at the end of this turn. Display only.
func test_item10() -> void:
	# 3 dice, beat 50 (the player before scored 50): 63% on plain dice, 51% when the first die is rolled twice, lower kept
	await screen([], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.seats[3].last_score = 50
	tap("ready")
	check("item 10: Hubris row, 3 dice, beat 50: about 63%% (%s)" % words("hubris"), words("hubris").contains("Beat 50: about 63%"))
	h.s.seats[0].lethargic = true
	h._refresh()
	check("item 10: Hubris row under Lethargic Aura: about 51%% (%s)" % words("hubris"), words("hubris").contains("Beat 50: about 51%"))
	tap("hubris")
	check("item 10: Roll with Hubris under Lethargic Aura: about 51%% (%s)" % words("roll"), words("roll").contains("Beat 50: about 51%"))
	# 4 dice, beat 100 (Wrath's 4, 6, 1 before Pride): 44% plain, 33% under the Aura
	await screen([4, 6, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	tap("ready")
	h.s.seats[1].dice = 4
	h._refresh()
	check("item 10: Hubris row, 4 dice, beat 100: about 44%% (%s)" % words("hubris"), words("hubris").contains("Beat 100: about 44%"))
	h.s.seats[1].lethargic = true
	h._refresh()
	check("item 10: Hubris row, 4 dice, beat 100, under Lethargic Aura: about 33%% (%s)" % words("hubris"), words("hubris").contains("Beat 100: about 33%"))
	tap("hubris")
	check("item 10: Roll with Hubris, 4 dice, under Lethargic Aura: about 33%% (%s)" % words("roll"), words("roll").contains("Beat 100: about 33%"))
	# the Buy line: Wrath holds Pride's die, then has lent one to Pride
	await screen([4, 5, 6])
	tap("ready")
	tap("roll")
	var w = h.s.seats[0]
	var pr = h.s.seats[1]
	w.dice = 4
	w.held = 1
	w.last_roll = [4, 5, 6, 3]   # a held die that is not fresh was rolled with (the rules can reach no other row)
	pr.dice = 2
	h.s.loans = [{"owner": 1, "taker": 0, "left": 2, "fresh": false}]
	h._refresh()
	check("item 10: holding a die with 2 turns left, Buy says 5 dice (%s)" % words("buy"), words("buy") == "Buy a die · −50, 5 dice next turn")
	h.s.loans[0].left = 1
	h._refresh()
	check("item 10: holding a die with 1 turn left, Buy names one die fewer: 4 dice (%s)" % words("buy"), words("buy") == "Buy a die · −50, 4 dice next turn")
	w.dice = 2
	w.held = 0
	pr.dice = 4
	pr.held = 1
	h.s.loans = [{"owner": 0, "taker": 1, "left": 2, "fresh": false}]
	h._refresh()
	check("item 10: a die lent with 2 turns left, Buy says 3 dice (%s)" % words("buy"), words("buy") == "Buy a die · −50, 3 dice next turn")
	h.s.loans[0].left = 1
	h._refresh()
	check("item 10: a die lent with 1 turn left, Buy names one die more: 4 dice (%s)" % words("buy"), words("buy") == "Buy a die · −50, 4 dice next turn")


## A bought die flies from the pot to the first open slot of the buyer's row (Ben, 0.30.0 playtest: it went to the first
## slot, with 3 and with 4 dice). On a phone the tap is handled at the start of a frame, so the fly can start before the
## row's deferred sort: process_frame is emitted here straight after the tap, as it then comes.
func test_bought_slot() -> void:
	for c in [{"n": 3}, {"n": 4}, {"n": 5}, {"n": 4, "held": true}, {"n": 3, "arriving": true}]:
		await screen([])
		h.s.seats[0].dice = c.n
		if c.get("held", false):
			h.s.seats[0].held = 1
			h.s.seats[1].dice -= 1
			h.s.loans = [{"owner": 1, "taker": 0, "left": 1, "fresh": false}]
		h._refresh()
		tap("ready")
		tap("roll")
		if c.get("arriving", false):
			h.s.seats[0].dice += 1
			h.s.seats[0].held += 1
			h.s.seats[1].dice -= 1
			h.s.loans = [{"owner": 1, "taker": 0, "left": 1, "fresh": true}]
			h._refresh()
		h.animate = true
		tap("buy")
		process_frame.emit()   # the frame's process step, before the deferred sort
		var to: Rect2 = h.last_move_to
		h.animate = false
		await process_frame
		await process_frame
		var slot: Control = null
		var first: Control = h.tray.get_child(0)
		for d in h.tray.get_children():
			if d.has_meta("ghost") and slot == null:
				slot = d
		var name := "%d dice%s%s" % [c.n, ", one borrowed" if c.get("held", false) else "", ", one arriving next turn" if c.get("arriving", false) else ""]
		var ok: bool = slot != null and to.size != Vector2.ZERO and to.get_center().distance_to(slot.get_global_rect().get_center()) < 2.0
		check("bought die, %s: forms in the first open slot (slot %d of %d; sent to x %d, slot at x %d, first slot at x %d)" % [name,
			slot.get_index() + 1 if slot else -1, h.tray.get_child_count(), int(to.get_center().x), int(slot.get_global_rect().get_center().x) if slot else -1,
			int(first.get_global_rect().get_center().x)], ok)


## Feast: before Confirm the player sees on the table which die goes to the pot and what it gains (Ben, 0.30.0 playtest).
func test_feast_preview() -> void:
	await screen([6, 5, 4], 1, false, ["gluttony", "wrath", "pride", "envy"])
	tap("ready")
	tap("roll")
	var pts: int = h.s.seats[0].points
	var pot: int = h.s.supply
	tap("feast")
	var marked := []
	var words := ""
	for j in h.tray.get_child_count():
		var d: Control = h.tray.get_child(j)
		if d.has_meta("feast_pick"):
			marked.append(j)
			for c in d.get_children():
				if c.has_meta("feast_words"):
					words = str(c.get_meta("feast_words"))
	check("Feast armed: only the 4 (the third die) is marked to go (marked %s)" % str(marked), marked == [2] and h.s.seats[0].last_roll[2] == 4)
	check("Feast armed: the mark says it leaves the game and gains 70 (%s)" % words, words.contains("DESTROY") and words.contains("+70"))
	check("Feast armed: nothing has happened yet (points %d, pot %d)" % [h.s.seats[0].points, h.s.supply], h.s.seats[0].points == pts and h.s.supply == pot and h.s.seats[0].dice == 3)
	check("Feast armed: the band card’s gold button confirms it and says what it does (Stage 12f; %s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Destroy the 4, +70" and _on_card(h.btn.confirm))
	tap("confirm")
	check("Feast confirmed: +70, the die left the game (not the pot: Stage 11d1), the mark is gone", h.s.seats[0].points == pts + 70 and h.s.supply == pot and h.s.gone == 1 and h.s.seats[0].dice == 2
		and h.tray.get_children().filter(func(c): return c.has_meta("feast_pick")).is_empty())


## A second tap on an armed ability's own token backs out, as Cancel does (Ben, 0.30.0 playtest), for every ability that
## arms, with no exceptions (Ben, 2026-11-29): Feast, Superiority and a Grasp copy of Feast confirm on the bottom button.
func test_armed_tap_backs_out() -> void:
	var cases := [["wrath", "spark"], ["wrath", "strike"], ["greed", "deal"], ["lust", "whisper"], ["lust", "charm"],
		["envy", "glance"], ["envy", "grasp"], ["pride", "hubris"], ["pride", "superiority"], ["gluttony", "feast"],
		["gluttony", "bite"], ["sloth", "aura"]]
	for c in cases:
		var sin: String = c[0]
		var key: String = c[1]
		var others: Array = ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"].filter(func(x): return x != sin).slice(0, 3)
		await screen([4, 5, 6], 1, false, [sin] + others)
		Rules.add_points(h.s, 0, 400)
		for i in [1, 2, 3]:
			Rules.add_points(h.s, i, 200)
			h.s.seats[i].last_roll = [6, 6, 4]
		if key == "grasp":
			h.s.t1_log.append({"turn": h.s.turn_count, "key": "feast"})
		h._refresh()
		tap("ready")
		if key != "hubris" and key != "glance":
			tap("roll")
		if key != "whisper" and can_tap("settle"):
			tap("settle")
		if not can_tap(key):
			check("%s: can be armed in this set-up (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
			continue
		tap(key)
		var armed: bool = not h.act.is_empty() and h.act.key == key
		# Stage 12f: with a card up the armed token is under it, off, and Cancel is on the card; with none it backs out
		var up: bool = h.card_up
		check("%s: armed, its token says Armed%s (%s)" % [key, " and is off under the card, Cancel on the card" if up else " and can be tapped", words(key)], armed and str(h.btn[key].get_meta("token", "")) == "armed"
			and (not can_tap(key) and _on_card(h.btn.back) and can_tap("back") if up else can_tap(key)))
		if key == "feast" or key == "superiority" or key == "grasp":
			check("%s: its confirm is %s (%s)" % [key, "on the card" if up else "the bottom button", words("confirm")], can_tap("confirm") and (_on_card(h.btn.confirm) if up else h.buttons.is_ancestor_of(h.btn.confirm)))
		tap("back" if up else key)
		check("%s: %s backs out, nothing used (act %s, used %s)" % [key, "Cancel" if up else "the second tap", str(h.act), str(h.s.seats[0].used)], h.act.is_empty() and h.s.seats[0].used.is_empty() and can_tap(key))


func test_names() -> void:
	await screen([6, 6, 6, 4, 4, 4], 1, true)
	if h.get("name_fields") == null or not h.has_method("seat_tag"):
		check("setup has name fields and a name tag for each seat", false)
		return
	var fields: Array = []
	for i in 4:
		fields.append(h.name_fields.has(i) and is_instance_valid(h.name_fields[i]) and h.name_fields[i].is_visible_in_tree())
	check("setup: a name field for each of the 4 seats, empty, “Player n” greyed in it, Cinzel Bold", fields == [true, true, true, true]
		and h.name_fields[0].text == "" and h.name_fields[2].placeholder_text == "Player 3" and h.name_fields[0].get_theme_font("font") == h.cinzel_bold)
	tap("people2")
	var cpu_rows: Array = h.howto.find_children("*", "Button", true, false).filter(func(l): return l.has_meta("cpu_row") and l.is_visible_in_tree()).map(func(l): return l.text)
	check("setup at 2 people: 2 name fields, then the CPUs’ seats as words (%s)" % ", ".join(cpu_rows), h.name_fields[1].is_visible_in_tree() and not (h.name_fields.has(2) and is_instance_valid(h.name_fields[2]) and h.name_fields[2].is_visible_in_tree())
		and cpu_rows == ["Player 3 · CPU", "Player 4 · CPU"] and h.seats == 4)
	tap("people4")
	type_name(0, "Benjamin")
	type_name(1, "Alexandrina")
	type_name(3, "Zoe")
	check("a name stops at 8 characters (%s)" % h.name_fields[1].text, h.name_fields[1].text == "Alexandr" and h.player_names[1] == "Alexandr")
	check("names: typed or Player n; tags: first 3 letters in capitals or Pn (%s, %s, %s, %s)" % [h.seat_tag(0), h.seat_tag(1), h.seat_tag(2), h.seat_tag(3)],
		h.seat_name(0) == "Benjamin" and h.seat_name(2) == "Player 3" and h.seat_tag(0) == "BEN" and h.seat_tag(1) == "ALE" and h.seat_tag(2) == "P3" and h.seat_tag(3) == "ZOE")
	tap("deal")
	check("the pass page names the player (%s)" % h.pass_name.text, pass_to(0) == false and h.pass_name.text == "Benjamin" and shown().contains("Benjamin"))
	tap("ready")
	var plates := " ".join(_seen(h.view_root))
	check("the turn screen’s plates show the names or their tags, never Player n or Pn for a named seat", (plates.contains("BENJAMIN") or plates.contains("BEN"))
		and (plates.contains("ALEXANDR") or plates.contains("ALE")) and (plates.contains("PLAYER 3") or plates.contains("P3")) and not plates.contains("PLAYER 1") and not plates.contains("P1 "))
	check("the log header uses the tags (%s)" % h.log.header, h.log.header.contains("BEN Wrath") and h.log.header.contains("P3 "))
	tap("roll")
	check("the match log names the player (%s)" % h.log.lines()[-1], h.log.lines()[-1].contains("Benjamin (Wrath)"))
	# a choice card: Strike, Alexandrin chooses
	give(0, 400)
	tap("strike")
	tap("target1")
	check("the choice card names who chooses (%s)" % shown().substr(0, 0), shown().contains("Alexandr"))
	tap("choose_points")   # #113: no Cancel on the choice (Ben's card "Remove it (Recommended)")
	h._on_copy_log()
	check("Copy log names the players", h.copied.contains("Benjamin (Wrath)") and h.copied.contains("Alexandr") and h.copied.contains("Player 3"))
	tap("menu")
	tap("menu_restart")
	tap("confirm_yes")
	check("Restart match keeps the names", h.seat_name(0) == "Benjamin" and h.seat_name(1) == "Alexandr" and h.seat_name(3) == "Zoe")
	tap("ready")
	# Stage 12h: Back to Sin selection left the Menu; Return to main menu, then Play, opens Sin selection
	tap("menu")
	tap("menu_main")   # Stage 12i: no confirm
	tap("play")
	check("Return to main menu, then Play: Sin selection keeps the names, in their fields", h.seat_name(0) == "Benjamin" and h.name_fields[0].text == "Benjamin" and h.name_fields[1].text == "Alexandr")
	tap("deal")
	h.s.seats[0].points = 940
	last_round()
	h._refresh()
	tap("ready")
	tap("roll")
	tap("pass")
	turns(3)
	check("the winner screen names the winner (%s)" % h.title.text, h.title.text == "Benjamin wins")
	# two tags that would match: both become 2 letters and the seat number (Ben, 2026-11-29)
	h.player_names = ["Benjamin", "Benny", "", "Zoe"]
	check("tag clash: Benjamin and Benny are BE1 and BE2; the others keep theirs (%s, %s, %s, %s)" % [h.seat_tag(0), h.seat_tag(1), h.seat_tag(2), h.seat_tag(3)],
		h.seat_tag(0) == "BE1" and h.seat_tag(1) == "BE2" and h.seat_tag(2) == "P3" and h.seat_tag(3) == "ZOE")
	h.player_names = ["Benjamin", "Bernard", "", ""]
	check("no clash: Benjamin and Bernard keep BEN and BER (%s, %s)" % [h.seat_tag(0), h.seat_tag(1)], h.seat_tag(0) == "BEN" and h.seat_tag(1) == "BER")


func test_name_fit() -> void:
	for device in TableScreen.SUPPORTED:
		fit_base = {}
		fit_probs = {}
		for mode in ["base", "names"]:
			fit_mode = mode
			fit_names = [] if mode == "base" else ["MMMMMMMM", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM"]
			await v2_states(device, _fit_look, true)
			await _fit_pages(device)
		var lines := []
		for k in fit_probs:
			lines.append("%s: %s" % [k, "; ".join(fit_probs[k].slice(0, 3))])
		check("names MMMMMMMM at %s: no name under 13 pt or cut, nothing outside the safe area, nothing moved (%s)" % [device, " | ".join(lines)], fit_probs.is_empty() and fit_base.size() >= 20)
	fit_names = []
	fit_mode = ""
	TableScreen.fake_device = ""


func test_cues() -> void:
	await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	if not h.has_method("_cue_update"):
		check("the turn screen has the tap-this-next cue", false)
		return
	give(0, 400)
	give(1, 200)
	h.animate = true
	h.reduce_motion = false   # motion on for this check
	tap("ready")
	await create_timer(0.3).timeout
	tap("roll")
	await create_timer(1.2).timeout   # the roll lands
	# a: after the roll, the usable tokens
	await _cue_case("a (the usable tokens)", func(): await frames(1), "a:")
	var tok := true
	for n in h.cue_nodes:
		tok = tok and n is Control and n.get_parent().has_meta("token")
	check("a: the pulse is on the tokens (%d)" % h.cue_nodes.size(), tok and h.cue_nodes.size() >= 2)
	# c: Bite armed, the windows that can be hit
	# Stage 12f: the windows are under the card's blocker; the pulse is on the card's PICKs
	await _cue_case("c (the card’s picks)", func(): tap("bite"), "c:")
	var wins := true
	for n in h.cue_nodes:
		wins = wins and _on_card(n.get_parent()) and str(n.get_parent().get_meta("key", "")).begins_with("pick")
	check("c: the pulse is on the card’s PICKs (%d)" % h.cue_nodes.size(), wins and h.cue_nodes.size() == 3)
	tap("back")   # backs out, on the card
	# b: Feast armed, the bottom button confirms
	await _cue_case("b (Confirm on the bottom button)", func(): tap("feast"), "b:confirm")
	check("b: the pulse is on the bottom button", h.cue_nodes.size() == 1 and h.cue_nodes[0].get_parent() == h.btn.confirm)
	tap("confirm")
	# b: nothing else to do but End turn (Feast used, Bite once a turn gone, and no die bought on a Feast turn: Stage 11d1c)
	check("11d1c: Buy a die is off after the Feast", not can_tap("buy"))
	await frames()
	await _cue_case("b (End turn, the only thing left)", func(): await frames(1), "b:pass")
	check("b: on End turn", h.cue_nodes.size() == 1 and h.cue_nodes[0].get_parent() == h.btn.pass)
	# Reduce Motion: no pulse; the still form on the same things
	h.reduce_motion = true
	tap("pass")
	tap("ready")
	await create_timer(0.3).timeout
	tap("roll")
	await create_timer(1.2).timeout
	await frames()
	var rest := true
	for n in h.cue_nodes:
		rest = rest and float(n.rest) == 1.0 and float(n.pulse) == 0.0
	check("Reduce Motion, a: the usable tokens have their still form and nothing pulses (%d)" % h.cue_nodes.size(), rest and not h.cue_nodes.is_empty() and h.cue_runs == 0)
	await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	h.animate = true
	h.reduce_motion = true
	tap("ready")
	tap("roll")
	await create_timer(1.2).timeout
	tap("bite")
	await frames()
	rest = h.cue_key.begins_with("c:") and h.cue_nodes.size() == 3
	for n in h.cue_nodes:
		rest = rest and float(n.rest) == 1.0 and float(n.pulse) == 0.0
	check("Reduce Motion, c: the card’s PICKs have their still ring and nothing pulses", rest and h.cue_runs == 0)
	tap("back")   # Stage 12f: Cancel on the card
	tap("feast")
	await frames()
	check("Reduce Motion, b: Confirm has its still outline and nothing pulses", h.cue_key.begins_with("b:confirm") and h.cue_nodes.size() == 1 and float(h.cue_nodes[0].rest) == 1.0 and float(h.cue_nodes[0].pulse) == 0.0 and h.cue_runs == 0)
	await create_timer(1.0).timeout
	check("Reduce Motion: nothing repeats when idle (runs %d)" % h.cue_runs, h.cue_runs == 0 and float(h.cue_nodes[0].pulse) == 0.0)
	h.animate = false
	h.reduce_motion = false


## A whole scripted match: the orphan nodes do not grow with each redraw, and no warning is raised per redraw.
func test_no_leaks() -> void:
	var wc := WarnCount.new()
	OS.add_logger(wc)
	await screen([], 3, false, ["wrath", "pride", "gluttony", "envy"])
	turns(2)
	await frames(4)
	var orphans_a: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var warns_a: int = wc.n
	turns(12)
	await frames(4)
	var orphans_b: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	OS.remove_logger(wc)
	check("12 more turns: orphan nodes %d then %d, warnings %d then %d (%s)" % [orphans_a, orphans_b, warns_a, wc.n, "; ".join(wc.seen)], orphans_b <= orphans_a + 5 and wc.n == warns_a)


## Two dead ends from the 0.31.0 audit: a token that armed with nothing to tap. Jealous Grasp when every copy seen is
## itself refused, and at 2 players Strike, Cut a Deal and Bite on the turn after a use. Each is now dimmed with the
## rules' reason, and nothing on the turn screen moves when it dims (requirement 46).
func test_dead_ends() -> void:
	TableScreen.fake_safe = true
	# Jealous Grasp: Slow Drip paid out for Sloth, and Envy scores 180 (6, 6, 6: not under 180)
	await screen([4, 1, 1,  6, 6, 6], 1, false, ["sloth", "envy", "wrath", "pride"], 2340)
	turns(1)
	give(1, 400)
	tap("ready")
	tap("roll")
	await frames()
	var off := sig()
	check("Grasp, the only copy refused: the token is dimmed with the copy’s reason, and cannot be armed (%s)" % words("grasp"), not can_tap("grasp") and words("grasp") == "Jealous Grasp · Scored 180+"
		and str(h.btn.grasp.get_meta("token")) == "off" and h.act.is_empty() and can_tap("pass"))
	await press("grasp")
	check("a tap on it puts the rules’ reason in the hint (%s)" % h.title.text, h.title.text == "Jealous Grasp: You scored 180 or more this turn." and h.act.is_empty())
	await frames()
	var lp := layout_problems()
	check("nothing cut off or off screen with Grasp dimmed (%s)" % "; ".join(lp.slice(0, 3)), lp.is_empty())
	h.s.seats[1].last_score = 40   # the same turn with a roll under 180: the copy would pay
	h._refresh()
	await frames()
	check("with the copy open the token is live (%s)" % words("grasp"), can_tap("grasp") and words("grasp") == "Jealous Grasp · −20: copy Drip")
	var moved := _same(off, sig())
	check("Grasp dimmed or live: nothing on the turn screen moves (%s)" % moved, moved == "")
	# 2 players: Strike and Bite, each the turn after its use
	await screen([], 1, true, ["wrath", "gluttony"], 2340)
	set_seats(2)
	tap("deal")
	give(0, 400)
	give(1, 400)
	tap("ready")
	tap("roll")
	await frames()
	var live := sig()
	check("2 players, first turn: Strike is live", can_tap("strike"))
	tap("strike")
	tap("target1")
	tap("choose_points")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("bite")
	tap("target0")
	tap("pass")
	tap("ready")
	tap("roll")
	await frames()
	check("2 players, the turn after a Strike: its token is dimmed and says Next turn (%s)" % words("strike"), not can_tap("strike") and words("strike") == "Vengeful Strike · Next turn" and can_tap("pass"))
	await press("strike")
	check("a tap on it gives the rules’ reason (%s)" % h.title.text, h.title.text == "Vengeful Strike: " + Rules.TWO_RUNNING and h.act.is_empty())
	await frames()
	moved = _same(live, sig())
	lp = layout_problems()
	check("2 players, Strike dimmed or live: nothing moves, nothing cut off (%s; %s)" % [moved, "; ".join(lp.slice(0, 3))], moved == "" and lp.is_empty())
	tap("pass")
	tap("ready")
	tap("roll")
	check("2 players, the turn after a Bite: its token is dimmed and says Next turn (%s)" % words("bite"), not can_tap("bite") and words("bite") == "Voracious Bite · Next turn")
	tap("pass")
	tap("ready")
	tap("roll")
	check("2 players, the turn after that: Strike is live again", can_tap("strike"))
	# 2 players: Cut a Deal
	await screen([], 1, true, ["greed", "gluttony"], 2340)
	set_seats(2)
	tap("deal")
	give(0, 400)
	give(1, 400)
	tap("ready")
	tap("roll")
	tap("deal")
	tap("target1")
	tap("choose_points")
	tap("pass")
	turns(1)
	tap("ready")
	tap("roll")
	check("2 players, the turn after a Deal: its token is dimmed and says Next turn (%s)" % words("deal"), not can_tap("deal") and words("deal") == "Cut a Deal · Next turn")
	tap("pass")
	turns(1)
	tap("ready")
	tap("roll")
	check("2 players, the turn after that: Cut a Deal is live again", can_tap("deal"))
	TableScreen.fake_safe = false


## Tribute (Stage 11d1; The Vig before it) pays nothing while Greed is in Purgatory: the card says so, and on Greed's own turn in Purgatory the token's
## second line reads "Off in Purgatory" in place of "Always on". At the three sizes it fits, and nothing moves.
func test_tribute_purgatory() -> void:
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([4, 4, 4,  1, 2, 3], 1, false, ["wrath", "greed", "gluttony", "envy"], tall_of(device))
		turns(1)
		tap("ready")
		await frames()
		var free := sig()
		check("%s: a free Greed’s token says Always on (%s)" % [device, str(_texts(h.btn.tribute))], _texts(h.btn.tribute) == ["Tribute", "Always on"] and words("tribute") == "Tribute · Always on: a sixth of what others gain from abilities")
		tap("roll")
		await frames()
		check("%s: Greed in Purgatory: the token says Off in Purgatory (%s / %s)" % [device, str(_texts(h.btn.tribute)), words("tribute")], h.s.seats[1].purgatory and _texts(h.btn.tribute) == ["Tribute", "Off in\nPurgatory"]
			and words("tribute") == "Tribute · Off in Purgatory" and not can_tap("tribute"))
		await press("tribute")
		check("%s: a tap on it says why (%s)" % [device, h.title.text], h.title.text == "Tribute pays nothing while you’re in Purgatory.")
		await frames()
		var lp := layout_problems() + type_problems()
		var moved := _same(free, sig())
		# the words inside the token's own box: a label wider or taller than its button draws over its neighbours
		var box: Rect2 = h.btn.tribute.get_global_rect()
		for l in h.btn.tribute.find_children("*", "Label", true, false):
			var need: Vector2 = l.get_minimum_size()
			if need.x > box.size.x - h.pt(4) or not box.grow(0.5).encloses(l.get_global_rect()):
				lp.append("‘%s’ does not fit its token (%d of %d wide)" % [l.text, int(need.x), int(box.size.x)])
		check("%s: it fits its token, and nothing moves (%s; %s)" % [device, "; ".join(lp.slice(0, 3)), moved], lp.is_empty() and moved == "")
	TableScreen.fake_device = ""
	# Slow Drip is the other always-on ability, and pays nothing in Purgatory either: the same line
	await screen([1, 2, 3], 1, false, ["sloth", "wrath", "gluttony", "envy"])
	tap("ready")
	check("a free Sloth’s token says Always on", _texts(h.btn.drip) == ["Drip", "Always on"])
	tap("roll")
	check("Sloth in Purgatory: Slow Drip’s token says Off in Purgatory too (%s)" % words("drip"), h.s.seats[0].purgatory and _texts(h.btn.drip) == ["Drip", "Off in\nPurgatory"] and words("drip") == "Slow Drip · Off in Purgatory")
	await screen([4, 4, 4])
	tap("ready")
	for seats_n in [4, 2]:
		check("the Sin card has Tribute’s words at %d players" % seats_n, " ".join(h.sin_card_words("greed", seats_n).map(func(ab): return str(ab[2]))).contains("you gain a sixth of that.|It’s rounded down to the nearest 10, and they lose nothing. You gain nothing while you’re in Purgatory."))

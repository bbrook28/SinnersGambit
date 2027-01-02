## Table screen tests, Stage 12j: the two resume fixes (the main menu's quick fade after Return, a resumed turn shown as
## it was) and the reading cards (helpers in tests/table_base.gd and the tests it extends).
## godot --headless --path . --script res://tests/table_stage12j_test.gd [-- only=test_name]
extends "res://tests/table_stage12f_test.gd"


func _initialize() -> void:
	await run("table_stage12j_test", [
		test_stage12j_menu_back,
		test_stage12j_resume_rolled,
		test_stage12j_resume_unrolled,
		test_stage12j_sin_seat_cards,
		test_stage12j_menu_over_cards,
		test_stage12j_ledger_card,
		test_stage12j_log,
		test_stage13e_log_times,
		test_stage12j_charm_totals,
		test_stage13a_strike_totals,
		test_stage13a_deal_totals,
		test_stage12j_notes,
		test_stage13e_settings_glow,
		test_stage12j_pass_page,
	])


## The big number and its total as shown.
func _big() -> String:
	var a: String = h.score_label.text if h.score_label != null and is_instance_valid(h.score_label) else "-"
	return a


## Every running tween's owner, for the failure line.
func _running() -> Array:
	var out := []
	for tw in get_processed_tweens():
		if tw.is_valid() and tw.is_running():
			out.append(tw)
	return out


var steady := 0


## A match mid-turn on Player 1's rolled turn with motion on, saved by Return to main menu.
func _rolled_and_returned() -> String:
	var path_was: String = MatchSave.path
	MatchSave.path = "user://table_stage12j_match.json"
	MatchSave.clear()
	var c := ConfigFile.new()
	c.load(TableScreen.settings_path)
	c.set_value("practice", "offered", true)
	c.save(TableScreen.settings_path)
	TableScreen.fake_device = "iphone"
	await screen([6, 5, 4], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.saves = true
	for i in 4:
		Rules.add_points(h.s, i, 200)
	h.s.seats[1].last_roll = [5, 4]   # rivals with dice of their own: not cast again either
	h.s.seats[3].last_roll = [6, 2, 1]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(1.0)
	tap("roll")
	await _game_wait(4.0)
	var sig := _match_sig() + "|" + _big()
	steady = _running().size()
	print("12j probe: steady %d" % steady)
	# session #39: held frames (held_frames), so the main menu's fade waits for the test's own clock (it read 0.16 for
	# over 0.9 at Godot's --frame-delay 100)
	await _tap_at(_mid(h.btn.menu))
	await held_frames(1)
	await _tap_at(_mid(h.btn.menu_main))
	await held_frames(1)
	return sig


## Step 1, fix 1: the app's launch plays the room's entrance; Return to main menu has none: the match dims to near black in
## 0.2 s and the menu lights up in 0.2 (#92, Ben's card "Candlelight dims (Recommended)"; before, 12i's 0.3 s fade from
## black), and Play takes a real tap within 0.35 s, once the menu lights up.
func test_stage12j_menu_back() -> void:
	# the launch: the menu first, motion on, the entrance plays
	TableScreen.fake_device = "iphone"
	if h != null:
		h.queue_free()
	h = TableScreen.new()
	h.menu_first = true
	h.animate = true
	h.size = Vector2(786, 1704)
	root.add_child(h)
	await process_frame
	await process_frame
	check("12j launch: the room’s entrance plays (entering %s), no fade cover" % str(h.room.entering()),
		h.main_menu.visible and h.room.entering() and (h.menu_cover == null or not h.menu_cover.visible))
	h.queue_free()
	h = null
	await process_frame
	# Return: the fade, no entrance
	await _rolled_and_returned()
	check("12j Return: the main menu is up, no entrance (entering %s), going dark (%s), no second black over it" % [str(h.room.entering()), str(h.change_dark)],
		h.main_menu.visible and not h.room.entering() and h.change_dark and (h.menu_cover == null or not h.menu_cover.visible))
	await _game_wait(0.18)
	var mid: float = h.change_cover.modulate.a if h.change_cover.visible else 0.0
	await _game_wait(0.27)
	check("12j Return: near black at 0.18 s (%.2f) and all lit by 0.45 s (cover visible %s)" % [mid, str(h.change_cover.visible)],
		mid > 0.9 and not h.change_cover.visible and not h.change_dark)
	check("12j Return: the room’s lettering is there at once (%.2f)" % h.room.text_alpha(), h.room.text_alpha() > 0.99)
	# Play within 0.35 s of a fresh Return (a second time, the fade's first frames)
	h.animate = false
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _tap_at(_mid(h.btn.ready))
	await held_frames(1)   # session #39: held, as in _rolled_and_returned
	lit()
	await _tap_at(_mid(h.btn.menu))
	await held_frames(1)
	await _tap_at(_mid(h.btn.menu_main))
	await _game_wait(0.25)
	await _tap_at(_mid(h.btn.play))
	await held_frames(1)
	check("12j Return: Play takes a tap 0.25 s after the Return, as the menu lights up (the Saved match card: %s)" % str(h.confirm_card.visible), h.confirm_card.visible and h.confirm_yes_btn.text == "Continue match")
	h.animate = false
	MatchSave.clear()


## Step 1, fix 2 (Ben's card after 12i, "Show it as it was (Rec.)"): Continue on a turn already rolled shows it as it
## was in the first frame after I'm Player n: dice in place, the turn's number, no reveal, pops, count or punch.
func test_stage12j_resume_rolled() -> void:
	var sig := await _rolled_and_returned()
	lit()
	h.animate = false
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _game_wait(1.0)
	check("12j resume: Continue lands on the pass page first (PASS THE PHONE TO, I’m Player 1; view %s)" % h.view, h.view == "handover" and pass_to(1) and can_tap("ready"))
	await _tap_at(_mid(h.btn.ready))
	var run := _running()
	check("12j resume: the same turn and the turn’s number in the first frame (%s, was %s)" % [_match_sig() + "|" + _big(), sig], _match_sig() + "|" + _big() == sig)
	var faded: Array = [h.page, h.score_label, h.total_box, h.token_row, h.own_win].filter(func(n): return n != null and is_instance_valid(n) and n.modulate.a < 0.999)
	check("12j resume: the page, number, total, tokens and window fully shown (%d faded)" % faded.size(), faded.is_empty())
	var dice: Array = h.tray.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0)
	var dim: Array = dice.filter(func(d): return d.modulate.a < 0.999)
	var embers: Array = h.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("ember"))
	var landing: Array = h.land_tweens.filter(func(t): return t != null and t.is_valid() and t.is_running())
	check("12j resume: the three dice in place and lit (%d, %d dim), no ember (%d), no landing (%d)" % [dice.size(), dim.size(), embers.size(), landing.size()],
		dice.size() == 3 and dim.is_empty() and embers.is_empty() and landing.is_empty())
	var counting: Array = h.counting.values().filter(func(t): return t is Tween and t.is_valid() and t.is_running())
	check("12j resume: nothing landing, held or counting (holding %s, reveal_at %.2f, counts %d)" % [str(h.holding), h.reveal_at, counting.size()],
		not h.holding and h.reveal_at == 0.0 and counting.is_empty())
	check("12j resume: End turn takes a tap in the first frame", can_tap("pass"))
	await _game_wait(0.5)
	check("12j resume: still as it was 0.5 s on (%s)" % (_match_sig() + "|" + _big()), _match_sig() + "|" + _big() == sig and h.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("ember")).is_empty())
	h.animate = false
	MatchSave.clear()


## ... and a turn not yet rolled (Return from the pass page, then from the turn before Roll) resumes as today: the turn
## start plays (the tokens and the bottom button fade in from 0).
func test_stage12j_resume_unrolled() -> void:
	MatchSave.path = "user://table_stage12j_match.json"
	MatchSave.clear()
	TableScreen.fake_device = "iphone"
	await screen([6, 5, 4], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.saves = true
	h.s.seats[1].last_roll = [5, 4]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(1.0)
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	lit()
	h.animate = false
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _game_wait(0.5)
	h.page_key = "setup"   # as from another page than the match's: within it the turn melts in whole (page_change_test)
	await _tap_at(_mid(h.btn.ready))
	var faded: Array = h.buttons.get_children().filter(func(c): return c.modulate.a < 0.5)
	check("12j resume before the roll: the turn start plays (%d of the bottom rows fading in), Roll there" % faded.size(), not faded.is_empty() and h.btn.has("roll"))
	var rival: Array = h.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("ember"))
	check("12j resume before the roll: the rival’s dice not cast again (%d embers)" % rival.size(), rival.is_empty())
	h.animate = false
	MatchSave.clear()


## Step 2: the seat card, the Sin card and the Sin pick's rules sheet by real taps: their buttons, a tap outside them
## (nothing on the match's cards; the rules sheet closes, as before 12j), the Menu still taking a tap, and the cards
## gone when the turn ends.
func test_stage12j_sin_seat_cards() -> void:
	TableScreen.fake_device = "iphone"
	await screen([6, 5, 4], 1, false, ["wrath", "lust", "gluttony", "pride"], 1704, 786)
	h.s.seats[1].last_roll = [2, 2, 6]
	tap("ready")
	tap("roll")
	await process_frame
	await _tap_at(_mid(h.btn.sin1))
	await process_frame
	check("12j seat card: a real tap on a window opens it (%s)" % h.seat_words.left(60), h.seat_card.visible and h.seat_words.begins_with("PLAYER 2 Lust"))
	var tiles: Array = h.seat_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("seat_tile"))
	var tray: Array = h.seat_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("seat_tray"))
	check("12j seat card: two framed tiles (points, dice) and LAST ROLL in a framed tray (%d, %d)" % [tiles.size(), tray.size()], tiles.size() == 2 and tray.size() == 1 and h.seat_words.contains("LAST ROLL 2 2 6"))
	# a tap outside the card (the dim, under the top bar's left end): nothing
	await _tap_at(Vector2(h.px(30), h.px(400)) + h.get_global_rect().position)
	await process_frame
	check("12j seat card: a tap outside it does nothing", h.seat_card.visible and not h.game_menu.visible)
	# 0.38.0c row 14 (Ben's card "B: hide dice below (Rec.)"): while the seat card is up the felt shows plain, nothing
	# on it (its dice, NEW slot, score bar) drawn under the card's foot; back when the card closes
	var felt_items := func() -> Array:
		return h.table_node.get_children().filter(func(c): return c is CanvasItem and not (c.has_meta("surface_art") or c.has_meta("felt_frame")))
	var shown_up: Array = felt_items.call().filter(func(c): return c.visible)
	check("0.38.0c row 14: seat card up, nothing on the felt shown (%d of %d items shown)" % [shown_up.size(), felt_items.call().size()], felt_items.call().size() > 0 and shown_up.is_empty())
	await _tap_at(_mid(h.btn.seat_close))
	await process_frame
	var hidden_after: Array = felt_items.call().filter(func(c): return not c.visible)
	check("0.38.0c row 14: seat card closed, the felt's items back (%d hidden)" % hidden_after.size(), not h.seat_card.visible and hidden_after.is_empty())
	await _tap_at(_mid(h.btn.sin1))
	await process_frame
	await _tap_at(_mid(h.btn.seat_sin))
	await process_frame
	check("12j seat card’s Sin card button: the Sin card (%s)" % h.sin_words.left(40), h.sin_card.visible and not h.seat_card.visible and h.sin_words.begins_with("Player 2: Lust"))
	var panels: Array = h.sin_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("ability_panel"))
	var badges: Array = h.sin_card.find_children("*", "Label", true, false).filter(func(c): return c.has_meta("cost_badge")).map(func(l): return l.text)
	check("12j Sin card: two framed panels with their badges in the buttons’ cost words (%s)" % str(badges), panels.size() == 2 and badges == ["FREE", "COSTS 30"])
	await _tap_at(Vector2(h.px(200), h.px(30)) + h.get_global_rect().position)
	await process_frame
	check("12j Sin card: a tap outside the panels does nothing", h.sin_card.visible)
	await _tap_at(_mid(h.btn.close))
	await process_frame
	check("12j Sin card: Close by a real tap", not h.sin_card.visible and not h.seat_card.visible)
	# the turn ends with the seat card up (opened, then End turn reached by the rules' own pass): gone on the next page
	await _tap_at(_mid(h.btn.sin2))
	await process_frame
	h._on_pass()
	await process_frame
	check("12j seat card: gone when the turn ends (view %s)" % h.view, not h.seat_card.visible and not h.sin_card.visible)
	# the rules sheet on the Sin pick: Close, the sheet itself, and a tap outside it
	await screen([6, 5, 4], 1, true, ["wrath", "lust", "gluttony", "pride"], 1704, 786)
	tap("pick")
	h._on_pick("envy")
	await _tap_at(_mid(h.btn.pick_rules))
	await process_frame
	check("12j rules sheet: Rules by a real tap", h.pick_rules and h.sin_words.begins_with("Envy"))
	var title: Control = h.pick_texts["rules: Sin name (Cinzel Bold 20)"]
	await _tap_at(title.get_global_rect().get_center())
	await process_frame
	check("12j rules sheet: a tap on the sheet’s title leaves it up", h.pick_rules)
	await _tap_at(_mid(h.btn.pick_rules_close))
	await process_frame
	check("12j rules sheet: Close by a real tap", not h.pick_rules)
	await _tap_at(_mid(h.btn.pick_rules))
	await process_frame
	await _tap_at(Vector2(h.px(4), h.px(400)) + h.get_global_rect().position)
	await process_frame
	check("12j rules sheet: a tap outside the sheet closes it, as before 12j", not h.pick_rules)
	TableScreen.fake_device = ""


## Stage 12j step 2b: the seat card stands 8 under the Menu's foot, as tall as its words up to 8 above the safe bottom
## (Ben's card "Fit its words (Rec.)"), and nothing in it scrolls on the iPhone; the Menu stays live over every reading card (the seat card, the Sin card,
## the ledger card, the log opened from it): a real tap on it opens the Menu above the card, its Close leaves the card
## up, and its actions work from there (Restart asks first; Return saves).
func test_stage12j_menu_over_cards() -> void:
	var path_was: String = MatchSave.path
	MatchSave.path = "user://table_stage12j_match.json"
	MatchSave.clear()
	TableScreen.fake_device = "iphone"
	await screen([6, 5, 4], 1, false, ["wrath", "lust", "gluttony", "pride"], 1704, 786)
	h.saves = true
	h.s.seats[1].last_roll = [2, 2, 6]
	tap("ready")
	tap("roll")
	await process_frame
	# the seat card's place, fullest (two NOW lines and three since-their-last-turn lines): one height, no scroll
	h.news[2] = [{"you": "Player 1 struck you", "they": "Player 1 struck them", "change": "−50"}, {"you": "Your die came back", "they": "Their die came back"}, {"you": "Player 4’s Aura", "they": "Player 4’s Aura", "change": "Slowed"}]
	h.s.seats[2].purgatory = true
	h.s.seats[2].lethargic = true
	for k in [1, 2]:
		await _tap_at(_mid(h.btn["sin%d" % k]))
		await process_frame
		var pc: Control = h.seat_card.get_meta("riser")
		var r: Rect2 = Rect2(pc.get_global_rect().position / h.pt_k - h.get_global_rect().position / h.pt_k, pc.size / h.pt_k)
		var row_foot: float = h.lay.bar.position.y + 44.0
		var low: float = h.lay.h - 8.0   # 8 above the safe bottom
		var close_top: float = (h.btn.seat_close.get_global_rect().position.y - h.get_global_rect().position.y) / h.pt_k
		var sc: Array = h.seat_card.find_children("*", "ScrollContainer", true, false)
		var last_end := 0.0
		for c in sc[0].get_child(0).get_children():
			last_end = maxf(last_end, (c.get_global_rect().end.y - h.get_global_rect().position.y) / h.pt_k)
		# Ben's card after 12j steps 2b-4, "Fit its words (Rec.)": the top 8 under the Menu's foot, only as tall as the
		# words need (the last panel 12 over Sin card / Close), never past 8 above the safe bottom (from 2026-12-29 to 2027-01-01 the Menu stood beside Roll,
		# and the foot 8 over it)
		var close_foot: float = (h.btn.seat_close.get_global_rect().end.y - h.get_global_rect().position.y) / h.pt_k
		var fits: bool = r.end.y <= low + 0.6 and close_foot <= r.end.y \
			and (close_top - last_end < 12.0 + 1.5 or absf(r.end.y - low) < 0.6)
		check("12j seat card %d: from 8 under the top row, as tall as its words, 8 or more over the safe bottom (%.1f..%.1f, lowest %.1f, page %.1f, gap %.1f)" % [k, r.position.y, r.end.y, low, h.lay.h, close_top - last_end],
			absf(r.position.y - row_foot - 8.0) < 0.6 and fits)
		check("12j seat card %d: no scroll on the iPhone, the last panel 12 or more above Sin card / Close (%s, gap %.1f)" % [k, str(h.seat_fit), close_top - last_end],
			not h.seat_fit.scrolls and sc[0].vertical_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and close_top - last_end >= 11.9)
		if k == 1:
			await _tap_at(_mid(h.btn.seat_close))
			await process_frame
	# the Menu over each reading card: [what opens it, the card]
	var opens := [
		["seat card", func(): pass, h.seat_card],
		["Sin card", func(): await _tap_at(_mid(h.btn.seat_sin)), h.sin_card],
		["ledger card", func():
			await _tap_at(_mid(h.btn.close))
			await process_frame
			await _tap_at(_mid(h.btn.ledger_open)), h.ledger_card],
		["log", func(): await _tap_at(_mid(h.btn.ledger_log)), h.log_card],
	]
	for o in opens:
		await o[1].call()
		await process_frame
		var card: Control = o[2]
		check("12j %s: up" % o[0], card.visible)
		if o[0] in ["Sin card", "log"]:   # their titles stand where the sign does: it is covered, and a tap there is not the Menu's
			check("12j %s: covers the sign, which takes no tap (z %d)" % [o[0], h.help_btn.z_index], h.help_btn.z_index == 0 and h._menu_hole() == null)
			await _tap_at(_mid(h.help_btn))
			await process_frame
			check("12j %s: a tap there opens no Menu" % o[0], card.visible and not h.game_menu.visible)
			continue
		check("12j %s: the Menu is drawn over it, lit (z %d)" % [o[0], h.help_btn.z_index], h.help_btn.z_index > 0 and h.help_btn.is_visible_in_tree())
		await _tap_at(_mid(h.help_btn))
		await process_frame
		check("12j %s: a real tap on Menu opens the Menu above it" % o[0], h.game_menu.visible and h.game_menu.get_index() > card.get_index() and h.btn.has("menu_main") and h.help_btn.z_index == 0)
		await _tap_at(_mid(h.btn.menu_close))
		await process_frame
		check("12j %s: the Menu’s Close leaves it up" % o[0], card.visible and not h.game_menu.visible)
	# the log closed, the score list under it has the sign again: Restart asks first, Keep playing goes back; Return saves
	await _tap_at(_mid(h.btn.close_log))
	await process_frame
	await _tap_at(_mid(h.help_btn))
	await process_frame
	await _tap_at(_mid(h.btn.menu_restart))
	await process_frame
	check("12j the Menu’s Restart over the score list asks first", h.confirm_card.visible and h.confirm_card.get_index() > h.ledger_card.get_index())
	await _tap_at(_mid(h.btn.confirm_no))
	await process_frame
	check("12j ... Keep playing: back to the Menu, the score list still under it", h.game_menu.visible and h.ledger_card.visible and not h.confirm_card.visible)
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	check("12j ... Return to main menu: the main menu, the match saved", h.main_menu.visible and MatchSave.exists())
	MatchSave.clear()
	MatchSave.path = path_was
	TableScreen.fake_device = ""


## A device's screen at twice its points: real taps need the whole page inside the test's 1920-pixel window.
func _dev_w(dev: String) -> int:
	return int(TableScreen.DEVICES[dev].w * 2.0)


func _dev_h(dev: String) -> int:
	return int(TableScreen.DEVICES[dev].h * 2.0)


## The label in n whose text is t (null if none).
func _label_with(n: Node, t: String) -> Label:
	for c in n.find_children("*", "Label", true, false):
		if (c as Label).text == t and (c as Label).is_visible_in_tree():
			return c
	return null


## Stage 12j step 3: the ledger card's rows against the turn on a plain turn (roll, buy) and a crowded one (with Feast,
## Bite and Superiority), on the iPhone, the Max and the SE: each row's label and signed amount in the turn's order, the
## roll's dice, a gain gold and a loss red, TOTAL the turn's total; over the table where it fits, else the full height;
## nothing scrolls on the iPhone or the Max.
func test_stage12j_ledger_card() -> void:
	for dev in ["iphone", "iphone_max"]:
		await table_at(dev, 0, [4, 5, 1, 6, 2])
		tap("roll")
		tap("buy")
		for crowded in [false, true]:
			if crowded:
				for st in [["Feast", 70, "Your die goes to the pot; you gain 70."], ["Bite", 40, "Player 2 loses 40; you gain 40."], ["Superiority", -30, "Player 4 was armed: you lose 30."]]:
					Rules.add_points(h.s, 0, st[1])
					h._turn_step(st[0], st[1], st[2], false, [["button", "", st[1]]])
				h._refresh()
				await process_frame
			tap("ledger_open")   # table_at's page is taller than the test's window: taps by key here
			await process_frame
			var tag: String = "%s %s" % [dev, "crowded" if crowded else "plain"]
			var lg: Dictionary = h.ledger(0)
			var words: String = h.ledger_words
			var at := 0
			var in_order := true
			for r in lg.rows:
				var k: int = words.find(str(r[0]), at)
				in_order = in_order and k >= at
				at = maxi(at, k)
			var tl: Array = h.ledger_card.find_children("*", "Container", true, false).filter(func(c): return c.has_meta("ledger_total"))
			var total_shown: String = (tl[0].get_child(-1) as Label).text if not tl.is_empty() else ""
			var dice: int = h.ledger_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("ledger_die")).size()
			check("12j ledger %s: the rows in the turn’s order, the roll’s 5 dice, TOTAL %d as the number (%s; dice %d, shown %s)" % [tag, int(lg.total), words, dice, total_shown],
				h.ledger_card.visible and in_order and words.ends_with("TOTAL %d" % int(lg.total)) and total_shown == str(int(lg.total)) and dice == 5)
			var buy: Label = _label_with(h.ledger_card, "−50")
			check("12j ledger %s: a loss in danger red (Buy a die −50)" % tag, buy != null and buy.get_theme_color("font_color").is_equal_approx(h.DANGER))
			if crowded:
				var feast: Label = _label_with(h.ledger_card, "+70")
				check("12j ledger %s: a gain in gold (Feast +70)" % tag, feast != null and feast.get_theme_color("font_color").is_equal_approx(h.GOLD))
			var rr: Array = h.ledger_card.get_meta("rows_room")
			var full: bool = h.ledger_card.get_meta("full")
			var riser: Control = h.ledger_card.get_meta("riser")
			var top: float = (riser.get_global_rect().position.y - h.get_global_rect().position.y) / h.pt_k
			var foot: float = (riser.get_global_rect().end.y - h.get_global_rect().position.y) / h.pt_k
			var place_ok: bool = absf(top - h._seat_rect().position.y) < 0.6 and absf(foot - (h._seat_rect().end.y if full else h.lay.table.end.y)) < 0.6
			check("12j ledger %s: rows %.1f of room %.1f, %s; over the table where it fits, else the full height (%.1f..%.1f)" % [tag, rr[0], rr[1], "full height" if full else "over the table", top, foot],
				place_ok and rr[0] <= rr[1] + 0.5)
			tap("ledger_close")
			await process_frame
	TableScreen.fake_device = ""


## Stage 12j step 3: the match log: newest first, its explaining line (Ben's card "Drop 'in brackets' (Rec.)"), the cards
## scrolling with the fade cue at the foot while more is below (30+ moves), "Nothing has happened yet." centered, and
## each way back from Close: the ledger (still up), LAST MATCH (the main menu), the win screen (test_log).
func test_stage12j_log() -> void:
	TableScreen.fake_device = "iphone"
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], _dev_h("iphone"), _dev_w("iphone"))
	tap("ready")
	h._on_log()
	var none: Label = _label_with(h.log_card, "Nothing has happened yet.")
	check("12j log: Nothing has happened yet., centered", none != null and none.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER)
	check("12j log: the explaining line drops the brackets clause", _label_with(h.log_card, "Every move, newest first. R1 means round 1.") != null)
	tap("close_log")
	tap("roll")
	tap("buy")
	await _tap_at(_mid(h.btn.ledger_open))
	await process_frame
	await _tap_at(_mid(h.btn.ledger_log))
	await process_frame
	var shown: Array = log_shown()
	check("12j log from the ledger: header, then the buy, then the roll (newest first; %s)" % " | ".join(shown),
		h.log_card.visible and shown.size() == 3 and shown[1].contains("bought a die") and shown[2].contains("rolled 4, 5, 1"))
	var heads: Array = h.log_card.find_children("*", "Label", true, false).filter(func(c): return (c as Label).text.begins_with("R1 · PLAYER 1"))
	check("12j log: each card’s head in Cinzel Bold 13 gold, R1 · PLAYER 1 (WRATH) (%d)" % heads.size(), heads.size() == 2 and heads[0].text == "R1 · PLAYER 1 (WRATH)")
	await _tap_at(_mid(h.btn.close_log))
	await process_frame
	check("12j log: Close from the ledger’s Match log goes back to the ledger", not h.log_card.visible and h.ledger_card.visible and can_tap("ledger_close"))
	await _tap_at(_mid(h.btn.ledger_close))
	await process_frame
	for k in 30:
		h.log.add(1 + k / 4, h.who(k % 4), "rolled 4, 5, 1, scored 90", 90, 100 + k * 10, [] if k % 3 else [["Player 2", -50, 400]])
	h._on_log()
	await process_frame
	await process_frame
	var e0: Array = TableScreen.scroll_edges(h.log_scroll)
	var foot0: float = h.log_cue.fade.get_shader_parameter("fade_foot")
	var top0: float = h.log_cue.fade.get_shader_parameter("fade_top")
	check("12j log, 32 moves: it scrolls; at the top more below, the fade at the foot and none at the top (%s, foot %.1f, top %.1f)" % [str(e0), foot0, top0],
		e0 == [false, true] and foot0 == 1.0 and top0 == 0.0 and log_shown().size() == 33)
	var btns_y: float = h.btn.copy_log.get_global_rect().position.y
	h.log_scroll.scroll_vertical = 100000
	await process_frame
	await process_frame
	var e1: Array = TableScreen.scroll_edges(h.log_scroll)
	check("12j log, scrolled to the end: the fade at the top, none at the foot; Copy log and Close stay put (%s)" % str(e1),
		e1 == [true, false] and h.log_cue.fade.get_shader_parameter("fade_foot") == 0.0 and h.log_cue.fade.get_shader_parameter("fade_top") == 1.0
		and absf(h.btn.copy_log.get_global_rect().position.y - btns_y) < 0.5 and can_tap("close_log"))
	tap("close_log")
	# LAST MATCH: the log kept on leaving the match, from the main menu, and Close back to it
	h.return_to_main()
	await process_frame
	check("12j LAST MATCH: on the main menu with a kept log", h.main_menu.visible and can_tap("last_log"))
	tap("last_log")
	check("12j LAST MATCH: the same log over the main menu", h.log_card.visible and log_shown().size() == 33)
	tap("close_log")
	check("12j LAST MATCH: Close goes back to the main menu", not h.log_card.visible and h.main_menu.visible and can_tap("play"))
	TableScreen.fake_device = ""


## Stage 12j step 3 (POLISH.md): a die Charm took scores for Charm in Copy log's totals once rolled (before 12j the totals
## had Charm's cost only), and the roll's entry says so; the entry's own total is the seat's points as before.
func test_stage12j_charm_totals() -> void:
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	tap("target3")
	tap("pass")
	turns(3)
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4, 6])
	tap("roll")
	var last: String = h.log.lines()[-1]
	tap("pass")
	open_log()
	tap("copy_log")
	var copy: Array = Array(h.copied.split("\n"))
	var lust: String = ""
	for l in copy:
		if str(l).begins_with("Player 1 (Lust)"):
			lust = l
	check("12j Charm: the roll with the charmed die says Charm’s die +60, total the seat’s points (%s)" % last,
		last.contains("rolled 4, 4, 4, 6") and last.contains("Charm’s die +60") and last.ends_with("total %d]" % h.s.seats[0].points))
	check("12j Charm: Copy log’s totals credit the die: Charm x1 +30 (cost 30, die 60; %s)" % lust, lust.contains("Charm x1 +30"))
	tap("close_log")


## Stage 13a (Ben's card "Credit them too (Rec.)"): a die taken by Vengeful Strike or Cut a Deal scores for that ability in
## Copy log's totals once rolled, as Charm's does (12j); the roll's entry line itself is unchanged (no die words).
func _taken_die_totals(sin: String, key: String, cost: int) -> void:
	await screen([], 1, false, [sin, "pride", "gluttony", "envy"])
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap(key)
	tap("target2")
	tap("choose_die")
	tap("pass")
	turns(3)
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4, 6])
	tap("roll")
	var last: String = h.log.lines()[-1]
	tap("pass")
	open_log()
	tap("copy_log")
	var mine: String = ""
	for l in Array(h.copied.split("\n")):
		if str(l).begins_with("Player 1 (%s)" % sin.capitalize()):
			mine = l
	var name: String = h.Sins.ability_name(key)
	var want := "%s x1 %s" % [name, h.MatchLog.signed(60 - cost)]
	check("13a %s: the roll with the taken die is logged as before, no die words (%s)" % [name, last],
		last.contains("rolled 4, 4, 4, 6, scored") and not last.contains("die") and last.ends_with("total %d]" % h.s.seats[0].points))
	check("13a %s: Copy log’s totals credit the taken die: %s (cost %d, die 60; %s)" % [name, want, cost, mine], mine.contains(want))
	tap("close_log")


func test_stage13a_strike_totals() -> void:
	await _taken_die_totals("wrath", "strike", 50)


func test_stage13a_deal_totals() -> void:
	await _taken_die_totals("greed", "deal", 30)


## Stage 12j step 4: Test notes: the version line, framed sections scrolling with the fade cue, the readout's switch
## (Off, On, Off), and how many notes are whole on the first screen (the iPhone and the Max).
func test_stage12j_notes() -> void:
	for dev in ["iphone", "iphone_max"]:
		TableScreen.fake_device = dev
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], _dev_h(dev), _dev_w(dev))
		h.main_menu.visible = true
		h._refresh()
		tap("settings")
		tap("set_notes")
		await process_frame
		await process_frame
		var e0: Array = TableScreen.scroll_edges(h.notes_scroll)
		var n: int = h.notes_in_view()
		check("12j Test notes %s: %d notes whole on the first screen; it scrolls, the fade at the foot (%s)" % [dev, n, str(e0)],
			n >= 3 and e0 == [false, true] and h.notes_cue.fade.get_shader_parameter("fade_foot") == 1.0)
		h.notes_scroll.scroll_vertical = 100000
		await process_frame
		await process_frame
		check("12j Test notes %s: scrolled to the end, the fade at the top" % dev, TableScreen.scroll_edges(h.notes_scroll) == [true, false] and h.notes_cue.fade.get_shader_parameter("fade_top") == 1.0)
		var was: bool = h.perf_setting
		await _tap_at(_mid(h.btn.notes_perf))
		await process_frame
		check("12j Test notes %s: the readout’s switch says On and turns it on (%s)" % [dev, h.btn.notes_perf.text], h.perf_setting != was and h.btn.notes_perf.text == "Performance readout: On" and h.notes_card.visible)
		check("13e Test notes %s: the readout’s On glows as the chosen people count does, under the 8 pt to Close" % dev,
			_glows(h.btn.notes_perf) and _glow_of(h.btn.notes_perf).reach < 8.0)
		await _tap_at(_mid(h.btn.notes_perf))
		await process_frame
		check("12j Test notes %s: and Off again" % dev, h.perf_setting == was and h.btn.notes_perf.text == "Performance readout: Off" and not _glows(h.btn.notes_perf))
		tap("notes_close")
		check("12j Test notes %s: Close goes back to the Settings sheet" % dev, not h.notes_card.visible and h.settings_card.visible)
	TableScreen.fake_device = ""


## Stage 13e session 2: a chosen control's glow (_chosen_glow): behind the button, ignoring taps, its size.
func _glow_of(b: Button) -> Control:
	for c in b.get_children():
		if c.has_meta("chosen_glow"):
			return c
	return null


func _glows(b: Button) -> bool:
	var g: Control = _glow_of(b)
	return g != null and g.show_behind_parent and g.mouse_filter == Control.MOUSE_FILTER_IGNORE and g.size.is_equal_approx(b.size)


## Stage 13e session 2: the Settings sheet's Reduce motion On glows as the chosen people count does (one chosen look),
## Off has none, and the glow stays inside the row (the switch's margin to the hairlines), on both phones.
func test_stage13e_settings_glow() -> void:
	for dev in ["iphone", "iphone_max"]:
		TableScreen.fake_device = dev
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], _dev_h(dev), _dev_w(dev))
		h.main_menu.visible = true
		h._refresh()
		tap("settings")
		var off_ok: bool = h.btn.set_motion.text == "Off" and not _glows(h.btn.set_motion)
		tap("set_motion")
		await process_frame
		var margin: float = (h.SETTINGS_ROW_SUB - h.SETTINGS_CTRL_H) / 2.0
		check("13e Settings %s: Off has no glow, On glows behind the switch, inside the row (reach %.1f < margin %.1f)" % [dev, _glow_of(h.btn.set_motion).reach if _glow_of(h.btn.set_motion) else -1.0, margin],
			off_ok and h.btn.set_motion.text == "On" and _glows(h.btn.set_motion) and _glow_of(h.btn.set_motion).reach < margin)
		tap("set_motion")
		await process_frame
		check("13e Settings %s: Off again, no glow" % dev, h.btn.set_motion.text == "Off" and not _glows(h.btn.set_motion))
	TableScreen.fake_device = ""


## Stage 12j step 4: the pass page: PASS THE PHONE TO, the portrait, the name, "Sin · n points", the since-your-last-turn
## lines framed (in the second person), kept centered (the two free gaps equal) with I'm Player n at the foot; and a
## resumed match lands on it first.
func test_stage12j_pass_page() -> void:
	TableScreen.fake_device = "iphone"
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], _dev_h("iphone"), _dev_w("iphone"))
	tap("ready")
	tap("roll")
	tap("pass")
	for lines in [0, 3]:
		if lines == 3:
			h.news[1] = [{"by": 0, "you": "Player 1 struck you", "they": "Player 1 struck them", "change": "−50"}, {"by": 3, "you": "Player 4’s Aura slowed you", "they": "Player 4’s Aura slowed them", "change": "Slowed"}, {"by": 2, "you": "Tribute from Player 3’s Feast", "they": "Tribute from Player 3’s Feast", "change": "+10"}]
			h._refresh()
		await process_frame
		await process_frame
		var panel: Array = h.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("pass_news") and c.is_visible_in_tree())
		var seen: String = " ".join(shown().split("\n")) if false else " ".join(_seen(h))
		var v: Control = h.find_children("*", "VBoxContainer", true, false).filter(func(c): return c.has_meta("centered") and c.is_visible_in_tree())[0]
		var gaps: Array = v.get_children().filter(func(c): return c.get_class() == "Control" and c.size_flags_vertical == Control.SIZE_EXPAND_FILL).map(func(c): return c.size.y / h.pt_k)
		check("12j pass page, %d lines: PASS THE PHONE TO, PLAYER 2, Pride · 0 points, I’m Player 2 (%s)" % [lines, seen.left(160)],
			pass_to(2) and seen.to_upper().contains("PASS THE PHONE TO") and seen.contains("Pride · ") and can_tap("ready"))
		check("12j pass page, %d lines: the framed lines panel only with lines, in the second person (%d panels)" % [lines, panel.size()],
			panel.size() == (1 if lines == 3 else 0) and (lines == 0 or (seen.contains("Player 1 struck you") and seen.contains("Tribute from Player 3’s Feast"))))
		check("12j pass page, %d lines: centered, the gap over the head as the gap over I’m Player 2 (%s)" % [lines, str(gaps)],
			gaps.size() == 2 and gaps[0] > 4.0 and absf(gaps[0] - gaps[1]) < 1.0)
	TableScreen.fake_device = ""


## Stage 13e: each log card shows its move's time into the match at its head row's right, in muted Cinzel Bold 13, inside
## the card and clear of the round and the player (the head wraps in what is left), on both phones, with 3 moves and with
## 31; the longest head (Gluttony, round 12) and a time past the hour ("62:05") included. The header card has no time.
func test_stage13e_log_times() -> void:
	for dev in ["iphone", "iphone_max"]:
		TableScreen.fake_device = dev
		await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], _dev_h(dev), _dev_w(dev))
		tap("ready")
		for n in [3, 31]:
			h.log.entries = []
			for k in n:
				h.log.clock = 3725.0 if k == n - 1 else 12.0 + k * 7.3
				h.log.add(1 + k * 11 / maxi(1, n - 1), h.who(2 if k % 2 else k % 4), "rolled 4, 5, 1, scored 90", 90, 100 + k * 10, [] if k % 3 else [["Player 2", -50, 400]])
			h._on_log()
			await process_frame
			await process_frame
			var times: Array = h.log_card.find_children("*", "Label", true, false).filter(func(c): return c.has_meta("log_time"))
			var bad: Array = []
			for tl in times:
				var card: Control = tl.get_parent().get_parent().get_parent()   # the row, its column, the card
				var head: Label = tl.get_parent().get_child(0)
				var tr: Rect2 = tl.get_global_rect()
				var cr: Rect2 = card.get_global_rect()
				var hr: Rect2 = head.get_global_rect()
				var ink: float = h.cinzel_bold.get_string_size(tl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tl.get_theme_font_size("font_size")).x
				if not (cr.encloses(tr) and hr.end.x <= tr.position.x + 0.5 and ink <= tr.size.x + 0.5 and tr.end.x <= cr.end.x - 8.0 * h.pt_k):
					bad.append("%s %s in %s, head to %.0f" % [tl.text, str(tr), str(cr), hr.end.x])
			var texts: Array = times.map(func(c): return c.text)
			check("13e log on %s, %d moves: a time on every move’s card (%d), muted, inside the card, clear of the head (%s); 62:05 for 3725 s; the header has none" % [dev, n, times.size(), str(bad)],
				times.size() == n and bad.is_empty() and texts.has("62:05") and times.all(func(c): return c.get_theme_color("font_color") == h.MUTED)
				and log_shown()[0] == h.log.header)
			tap("close_log")
	TableScreen.fake_device = ""

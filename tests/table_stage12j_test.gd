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
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	return sig


## Step 1, fix 1 (Ben's card after 12i, "Quick fade (Rec.)"): the app's launch plays the room's entrance; Return to main
## menu gives the 0.3 s fade from black with no entrance, and Play takes a real tap within 0.35 s.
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
	check("12j launch: the room's entrance plays (entering %s), no fade cover" % str(h.room.entering()),
		h.main_menu.visible and h.room.entering() and (h.menu_cover == null or not h.menu_cover.visible))
	h.queue_free()
	h = null
	await process_frame
	# Return: the fade, no entrance
	await _rolled_and_returned()
	var cover_at0: float = h.menu_cover.modulate.a if h.menu_cover != null and h.menu_cover.visible else -1.0
	check("12j Return: the main menu is up, no entrance (entering %s), the black cover at %.2f" % [str(h.room.entering()), cover_at0],
		h.main_menu.visible and not h.room.entering() and cover_at0 > 0.9)
	await _game_wait(0.15)
	var mid: float = h.menu_cover.modulate.a if h.menu_cover.visible else 0.0
	await _game_wait(0.2)
	check("12j Return: the fade is half way at 0.15 s (%.2f) and gone by 0.35 s (visible %s)" % [mid, str(h.menu_cover.visible)],
		mid > 0.2 and mid < 0.8 and not h.menu_cover.visible)
	check("12j Return: the room's lettering is there at once (%.2f)" % h.room.text_alpha(), h.room.text_alpha() > 0.99)
	# Play within 0.35 s of a fresh Return (a second time, the fade's first frames)
	h.animate = false
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _tap_at(_mid(h.btn.ready))
	await process_frame
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await _game_wait(0.1)
	await _tap_at(_mid(h.btn.play))
	await process_frame
	check("12j Return: Play takes a tap 0.1 s into the fade (the Saved match card: %s)" % str(h.confirm_card.visible), h.confirm_card.visible and h.confirm_yes_btn.text == "Continue match")
	h.animate = false
	MatchSave.clear()


## Step 1, fix 2 (Ben's card after 12i, "Show it as it was (Rec.)"): Continue on a turn already rolled shows it as it
## was in the first frame after I'm Player n: dice in place, the turn's number, no reveal, pops, count or punch.
func test_stage12j_resume_rolled() -> void:
	var sig := await _rolled_and_returned()
	h.animate = false
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _game_wait(1.0)
	await _tap_at(_mid(h.btn.ready))
	var run := _running()
	check("12j resume: the same turn and the turn's number in the first frame (%s, was %s)" % [_match_sig() + "|" + _big(), sig], _match_sig() + "|" + _big() == sig)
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
	h.animate = false
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _game_wait(0.5)
	await _tap_at(_mid(h.btn.ready))
	var faded: Array = h.buttons.get_children().filter(func(c): return c.modulate.a < 0.5)
	check("12j resume before the roll: the turn start plays (%d of the bottom rows fading in), Roll there" % faded.size(), not faded.is_empty() and h.btn.has("roll"))
	var rival: Array = h.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("ember"))
	check("12j resume before the roll: the rival's dice not cast again (%d embers)" % rival.size(), rival.is_empty())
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
	await _tap_at(_mid(h.btn.seat_sin))
	await process_frame
	check("12j seat card's Sin card button: the Sin card (%s)" % h.sin_words.left(40), h.sin_card.visible and not h.seat_card.visible and h.sin_words.begins_with("Player 2: Lust"))
	var panels: Array = h.sin_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("ability_panel"))
	var badges: Array = h.sin_card.find_children("*", "Label", true, false).filter(func(c): return c.has_meta("cost_badge")).map(func(l): return l.text)
	check("12j Sin card: two framed panels with their badges in the buttons' cost words (%s)" % str(badges), panels.size() == 2 and badges == ["FREE", "30 POINTS"])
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
	check("12j rules sheet: a tap on the sheet's title leaves it up", h.pick_rules)
	await _tap_at(_mid(h.btn.pick_rules_close))
	await process_frame
	check("12j rules sheet: Close by a real tap", not h.pick_rules)
	await _tap_at(_mid(h.btn.pick_rules))
	await process_frame
	await _tap_at(Vector2(h.px(4), h.px(400)) + h.get_global_rect().position)
	await process_frame
	check("12j rules sheet: a tap outside the sheet closes it, as before 12j", not h.pick_rules)
	TableScreen.fake_device = ""


## Stage 12j step 2b: the seat card takes the Sin card's full height (8 under the Menu's foot to 8 above the safe bottom)
## and nothing in it scrolls on the iPhone; the Menu stays live over every reading card (the seat card, the Sin card,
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
	h.news[2] = [{"you": "Player 1 struck you", "they": "Player 1 struck them", "change": "−50"}, {"you": "Your die came back", "they": "Their die came back"}, {"you": "Player 4's Aura", "they": "Player 4's Aura", "change": "Slowed"}]
	h.s.seats[2].purgatory = true
	h.s.seats[2].lethargic = true
	for k in [1, 2]:
		await _tap_at(_mid(h.btn["sin%d" % k]))
		await process_frame
		var pc: Control = h.seat_card.get_meta("riser")
		var r: Rect2 = Rect2(pc.get_global_rect().position / h.pt_k - h.get_global_rect().position / h.pt_k, pc.size / h.pt_k)
		var menu_foot: float = (h.help_btn.get_global_rect().end.y - h.get_global_rect().position.y) / h.pt_k
		var close_top: float = (h.btn.seat_close.get_global_rect().position.y - h.get_global_rect().position.y) / h.pt_k
		var sc: Array = h.seat_card.find_children("*", "ScrollContainer", true, false)
		var last_end := 0.0
		for c in sc[0].get_child(0).get_children():
			last_end = maxf(last_end, (c.get_global_rect().end.y - h.get_global_rect().position.y) / h.pt_k)
		check("12j seat card %d: from 8 under the Menu's foot to 8 above the safe bottom (%.1f..%.1f, Menu foot %.1f, page %.1f)" % [k, r.position.y, r.end.y, menu_foot, h.lay.h],
			absf(r.position.y - menu_foot - 8.0) < 0.6 and absf(r.end.y - (h.lay.h - 8.0)) < 0.6)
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
		check("12j %s: the Menu is drawn over it, lit (z %d)" % [o[0], h.help_btn.z_index], h.help_btn.z_index > 0 and h.help_btn.is_visible_in_tree())
		await _tap_at(_mid(h.help_btn))
		await process_frame
		check("12j %s: a real tap on Menu opens the Menu above it" % o[0], h.game_menu.visible and h.game_menu.get_index() > card.get_index() and h.btn.has("menu_main") and h.help_btn.z_index == 0)
		await _tap_at(_mid(h.btn.menu_close))
		await process_frame
		check("12j %s: the Menu's Close leaves it up" % o[0], card.visible and not h.game_menu.visible)
	# from the log (over the ledger card): Restart asks first, Keep playing goes back; Return saves
	await _tap_at(_mid(h.help_btn))
	await process_frame
	await _tap_at(_mid(h.btn.menu_restart))
	await process_frame
	check("12j the Menu's Restart over the log asks first", h.confirm_card.visible and h.confirm_card.get_index() > h.log_card.get_index())
	await _tap_at(_mid(h.btn.confirm_no))
	await process_frame
	check("12j ... Keep playing: back to the Menu, the log still under it", h.game_menu.visible and h.log_card.visible and not h.confirm_card.visible)
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	check("12j ... Return to main menu: the main menu, the match saved", h.main_menu.visible and MatchSave.exists())
	MatchSave.clear()
	MatchSave.path = path_was
	TableScreen.fake_device = ""

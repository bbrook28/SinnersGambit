## Drives the step 1 pass-and-play screen (ui/table_screen.gd) as taps would: every tap presses a button that is on screen.
## 0.28.0: the layout pass (docs/layout-ref): the checks read the new pieces (the Sin window, plates, dice, action buttons).
## godot --headless --path . --script res://tests/table_test.gd
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
const Kit = preload("res://ui/kit.gd")

var _fails := 0
var h
var frame: Control   # holds the screen when it is tested at a height other than 1920
const TALL := 2341    # the default screen: 1080 wide at the 393 x 852 iPhone's shape (Ben, 2026-11-29: the SE is out of the tests)


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()   # past the script every die shows 4


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


## A fresh screen on scripted dice (or random ones, seeded).
## tall: a screen of another height, as a taller phone gives (the screen fills a 1080 x tall frame).
func screen(faces = null, seed_value := 1, card := false, sins := ["wrath", "pride", "gluttony", "envy"], tall := TALL, wide := 1080) -> void:
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
		frame = null
	h = TableScreen.new()
	if faces != null:
		h.rng = Faces.new(faces)
	else:
		h.rng = RandomNumberGenerator.new()
		h.rng.seed = seed_value
	h.sins = sins
	h.size = Vector2(wide, tall)
	if tall == 1920 and not TableScreen.fake_safe and TableScreen.fake_device == "":
		root.add_child(h)
	else:
		frame = Control.new()
		frame.size = Vector2(wide, tall)
		root.add_child(frame)
		frame.add_child(h)
	await process_frame
	await process_frame
	if not card:
		tap("deal")   # the How to play card, tested in test_howto: the Sins as dealt (the fixed ones here)


## Is this button on screen and able to be tapped?
func can_tap(key: String) -> bool:
	return h.btn.has(key) and is_instance_valid(h.btn[key]) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled


## Taps a button; a tap on one that is missing or switched off fails the test.
## 0.30.0: each ability's result line is kept in results (there is no result card to tap away).
func tap(key: String) -> void:
	if not can_tap(key):
		check("tap '%s' (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
		return
	h.btn[key].pressed.emit()
	if h.result_seq != seen_results:
		seen_results = h.result_seq
		results.append(h.last_result)


var seen_results := 0
var results: Array = []


## The buttons that can be tapped now, not counting Menu, Match log, the Sin windows and Spark of Rage on another's turn.
## Stage 10d: after tapping Wrath's Spark out of turn, the pick: none when the button named the die and Sparked it at
## once (seat i, the turn player, its one target), else a tap on seat i's window as before.
func spark_pick(i: int) -> void:
	if not h.act.is_empty():
		tap("target%d" % i)


## Stage 10d: what the target card's row for seat i says ("" with no card or no row).
func row_words(i: int) -> String:
	for r in h.target_rows:
		if int(r.seat) == i:
			return str(r.words)
	return ""


func acts() -> int:
	var n := 0
	for k in h.btn:
		if k != "menu" and k != "log" and k != "notes" and k != "ledger_open" and not k.begins_with("sin") and not k.begins_with("spark_out") and can_tap(k):
			n += 1
	return n


## Ready, roll (Lust scores without swapping) and pass, for the player whose turn it is; n times.
func turns(n := 1) -> void:
	for i in n:
		tap("ready")
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")


## Gives a seat points as the rules would (so 350 opens Tier 2) and redraws.
## After the turn player's roll, as if they had had them before it: the line under the score stays a true sum.
func give(seat: int, points: int) -> void:
	var had: int = h.s.seats[seat].points
	Rules.add_points(h.s, seat, points)
	if seat == h.s.turn and (h.s.phase == Rules.GAMBIT or h.s.phase == Rules.END):
		h.roll_before += h.s.seats[seat].points - had
		h.roll_after += h.s.seats[seat].points - had
	h._refresh()


## Every word on the page now (cards over it not counted).
func shown() -> String:
	return " ".join(_seen(h.view_root))


## The words of visible labels under a node.
func _seen(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is CanvasItem and not c.visible:
			continue
		if c is Label and c.text != "":
			out.append(c.text)
		elif c is Button and c.text != "":
			out.append(c.text)
		out.append_array(_seen(c))
	return out


## The pass-the-phone page is up, for this player.
func pass_to(n: int) -> bool:
	return can_tap("ready") and shown().contains("Pass the phone to") and h.pass_name.text == "Player %d" % n


## A seat's Sin, from its window.
func sin_of(i: int) -> String:
	if h.btn.has("sin%d" % i):
		return str(h.btn["sin%d" % i].get_meta("sin")).capitalize()
	return str(h.s.seats[i].sin).capitalize() if h.view == "handover" and h.pass_name != null and h.pass_name.text == h.seat_name(i) else ""   # the pass page shows that player's art


## The words shown for a seat: its tile, or the active panel.
func seat_text(i: int) -> String:
	return " ".join(_seen(h.panels[i].node)) if h.panels[i].node.is_visible_in_tree() else ""


## What a button says: an action button's name and line.
func words(key: String) -> String:
	return h.words_of(key)


## The gold line under the active player's score.
func gold() -> String:
	return " ".join(_seen(h.panels[h.s.turn].node))


## The score ledger as it reads, its words in order ("Roll +90 Buy a die −50 TOTAL 40"); "" when there is none (Stage 8g).
func ledger_text() -> String:
	if h.ledger_node == null or not is_instance_valid(h.ledger_node) or not h.ledger_node.visible:
		return ""
	var out := []
	for c in h.ledger_node.get_children():
		if c is Label and c.visible:
			out.append(c.text.replace("\n", " "))
	return " ".join(out)


func _initialize() -> void:
	# Stage 8b: the Menu's Reduce motion switch is saved; the tests keep their own file, empty at the start
	TableScreen.settings_path = "user://table_test_settings.cfg"
	# Stage 10b4: the seats here jump past 500 and 750 on scripted dice; the Master's tithe would take faces meant for the
	# rolls, so it is off but in test_tithe, which turns it on
	TableScreen.rules_over = {"tithe_at": []}
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	# -- only=test_name runs that one test (a quick run while working; run_all.sh runs them all)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			await call(a.substr(5))
			print("table_test: %d failure(s)" % _fails)
			quit(1 if _fails > 0 else 0)
			return
	await test_howto()
	await test_picker()
	await test_pick_after_rules()
	await test_target_rows()
	await test_fixes_030()
	await test_first_turn()
	await test_purgatory()
	await test_buy()
	await test_win()
	await test_sin_card()
	await test_abilities()
	await test_two_players()
	await test_log()
	await test_display()
	await test_layout(2340)
	await test_spread(2340)
	await test_safe()
	await test_still(2340)
	await test_badges(2340)
	await test_armed_rows()
	await test_transitions()
	await test_free()
	await test_menus()
	await test_room()
	await test_press()
	await test_motion()
	await test_master_pause()
	await test_result_card()
	await test_bought_die()
	await test_notes()
	await test_allure_pairs()
	await test_whole_match()
	await test_frames_doc()
	await test_layout_b()
	await test_board_art()
	await test_all_sizes()
	await test_box_budget()
	await test_seats_fixed()
	await test_token_hint()
	await test_resize()
	await test_phase_b()
	await test_review_b()
	await test_review_c()
	await test_review_d()
	await test_roll_reveal()
	await test_reveal_card()
	await test_item10()
	await test_bought_slot()
	await test_feast_preview()
	await test_armed_tap_backs_out()
	await test_names()
	await test_name_fit()
	await test_cues()
	await test_no_leaks()
	await test_dead_ends()
	await test_vig_purgatory()
	await test_stage7e()
	await test_stage7e_c()
	await test_stage7f()
	await test_stage8a()
	await test_stage8c_dice()
	await test_stage8d_dice()
	await test_reduce_e1()
	await test_stage8_motion()
	await test_stage8e()
	await test_stage8f()
	await test_stage8g()
	await test_stage8h()
	await test_stage8i()
	await test_stage8b()
	await test_stage9()
	await test_stage10a()
	await test_stage10b4()
	await test_stage10d1()
	await test_stage10d2_cards()
	await test_stage10d2_turnstart()
	await test_stage10d2_win()
	await test_stage10d2_tithe()
	await test_stage10d3_tithe()
	await test_stage10d2_motion()
	await test_stage11a_play()
	await test_stage11a_count()
	await test_stage11a_notes()
	await test_stage11a_purgatory_tokens()
	print("table_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func test_howto() -> void:
	await screen([4, 5, 1], 1, true)
	check("a match opens on setup: 2, 3 or 4 players with 4 chosen, Deal them out and Pick Sins first, How to play on demand, Main menu, no Got it yet", h.howto.is_visible_in_tree() and can_tap("deal") and can_tap("pick")
		and can_tap("seats2") and can_tap("seats3") and can_tap("seats4") and can_tap("setup_rules") and can_tap("sins_menu") and acts() == 6 and h.seats == 4 and not h.btn.has("got_it"))
	tap("setup_rules")
	check("How to play opens its own page from setup: the first rule, Next and Done (%s)" % h.rules_words.text, h.rules_page.visible and h.rules_words.text == h.HOWTO[0] and can_tap("rules_next") and can_tap("rules_done") and not can_tap("deal"))
	tap("rules_done")
	check("Done goes back to setup", can_tap("setup_rules") and can_tap("deal") and not h.rules_page.visible)
	var all := " ".join(h.HOWTO)
	check("the card is at most eight lines", h.HOWTO.size() <= 8)
	var facts := ["1000", "40, 50 or 60", "Purgatory", "one die showing 1, 2 or 3", "50", "one die a turn", "not binding", "pass the phone", "Tap a Sin", "One ability a turn"]
	var missing := []
	for f in facts:
		if not all.contains(f):
			missing.append(f)
	check("the card covers the goal, the roll, Purgatory, buying, the Sins, promises and passing (missing: %s)" % ", ".join(missing), missing.is_empty())
	check("the card no longer speaks of the gifts that were cut", not all.contains("give points") and not all.contains("lend") and not all.contains("for someone"))
	await process_frame
	check("the card fits the screen (buttons end at %d of %d)" % [int(h.start_row.get_global_rect().end.y), int(h.get_global_rect().end.y)], h.start_row.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5)
	tap("deal")
	check("Deal them out shows the table: pass the phone to Player 1, with Player 1's window (%s)" % shown(), not h.howto.visible and pass_to(1) and sin_of(0) == "Wrath" and acts() == 1)
	tap("ready")
	tap("menu")
	tap("menu_rules")
	check("How to play from the Menu: the rules page, the players and the Sins are fixed", h.rules_page.visible and can_tap("rules_done") and not can_tap("seats2") and not can_tap("deal"))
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


func test_first_turn() -> void:
	await screen([4, 5, 1,  6, 6, 6])
	check("it opens on: pass the phone to Player 1, Wrath, 0 points, and I'm Player 1 (%s)" % shown(), pass_to(1) and acts() == 1 and shown().contains("Wrath · 0 points") and h.btn.ready.text == "I'm Player 1")
	tap("ready")
	var ok := true
	for i in 4:
		ok = ok and h.panels[i].points.text == "0" and h.s.seats[i].dice == 3 and h.panels[i].points.is_visible_in_tree()
	check("all four players show 0 points; 3 dice each", ok)
	check("each player's Sin is a window", sin_of(0) == "Wrath" and sin_of(3) == "Envy" and h.btn.sin1.get_meta("state") == "normal")
	check("the top bar shows the round, the goal and the pot; the log is in the Menu (%s)" % h.header.text, h.header.text == "ROUND 1 · TO 1000" and not h.btn.has("log") and can_tap("menu") and h.pot_label.text == "POT 6")
	check("Player 1 is on the table: 0, 3 dice ready, three empty dice (%s)" % seat_text(0), seat_text(0).contains("0") and seat_text(0).contains("3 dice ready")
		and h.panels[0].roll.get_child_count() == 3 and h.n_dice(0).is_empty())
	check("then one primary button, Roll 3 dice; Buy die says After roll; the hint says to roll (%s / %s)" % [h.title.text, words("buy")], can_tap("roll") and acts() == 1 and h.btn.roll.text == "Roll 3 dice"
		and words("buy") == "Buy a die · After your roll" and h.title.text == "Roll your dice." and words("strike").begins_with("Vengeful Strike · ") and not can_tap("strike"))
	check("the old explanations are gone from the page: no Supply line, no LEADING or TIER tags", not shown().contains("Supply") and not shown().contains("LEADING") and not shown().contains("TIER"))
	tap("roll")
	check("the roll: +90 as the big number, from 0 under it, Roll +90 and TOTAL 90 in the ledger, and three dice (%s / %s)" % [gold(), ledger_text()], gold().contains("+90") and h.text.text == "from 0" and ledger_text() == "Roll +90 TOTAL 90" and h.panels[0].points.text == "90" and h.n_dice(0).size() == 3)
	check("after the roll: Buy die (50 points), Spark (No 5 or 6: Wrath's own turn), Strike (At 350), End turn (%s, %s, %s)" % [words("buy"), words("spark"), words("strike")],
		can_tap("buy") and can_tap("pass") and words("buy") == "Buy a die · -50, 4 dice next turn" and words("strike") == "Vengeful Strike · At 350" and words("spark") == "Spark of Rage · No 5 or 6"
		and h.btn.pass.text == "End turn" and h.title.text == "Buy a die, or end your turn." and acts() == 2)
	tap("pass")
	check("passing asks for the phone to go to Player 2", pass_to(2))
	tap("ready")
	check("Player 1 is a rival now: window, plate with name and 90, the leader's plate, and the three dice (%s)" % seat_text(0), (seat_text(0).contains("PLAYER 1") or seat_text(0).contains("P1")) and seat_text(0).contains("90")
		and h.panels[0].plate.get_meta("leader") and h.n_dice(0).size() == 3)
	tap("roll")
	check("Player 1's last roll stays on screen after Player 2 rolls", h.n_dice(0).size() == 3 and h.panels[1].points.text == "180")


func test_purgatory() -> void:
	# P1 into Purgatory; P2-P4 score; P1 no low die: stays; P2-P4; P1 one low: out (0.26.0: one low die frees you)
	await screen([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 4, 5])
	tap("ready")
	tap("roll")
	check("all dice 1-3: PURGATORY, the reason in the panel, the three low dice ringed red (%s / %s)" % [gold(), h.title.text], h.banner != null and h.banner.text == "PURGATORY" and gold().contains("0, no score this turn") and h.title.text == "All low. Next turn, one 1, 2 or 3 gets you out."
		and str(h.btn.sin0.get_meta("state")).ends_with("purgatory") and h.tray.get_children().filter(func(d): return d.has_meta("ringed")).size() == 3)
	check("in Purgatory the only button is End turn; the abilities say No abilities in Purgatory", can_tap("pass") and acts() == 1 and words("strike") == "Vengeful Strike · No abilities in Purgatory" and words("buy") == "Buy a die · No buying in Purgatory")
	tap("pass")
	for i in 3:
		tap("ready")
		tap("roll")
		tap("pass")
	check("the handover says they are in Purgatory", shown().contains("in Purgatory"))
	tap("ready")
	check("the roll screen says how to get out, and the button is Roll to escape", h.title.text == "Roll at least one 1, 2 or 3 to get out." and h.btn.roll.text == "Roll to escape")
	tap("roll")
	check("no low die: stays in, scores nothing, and says why (%s)" % gold(), h.title.text == "Still in. Next turn, one 1, 2 or 3 gets you out." and gold().contains("0, no score this turn") and acts() == 1 and can_tap("pass"))
	tap("pass")
	tap("ready")
	check("Purgatory shows on other players' turns: In Purgatory under the window, the plate dark red (%s)" % seat_text(0), seat_text(0).contains("In Purgatory") and h.btn.sin0.get_meta("state") == "purgatory")
	tap("roll")
	tap("pass")
	for i in 2:
		tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	tap("roll")
	check("one low die: out of Purgatory, ringed gold, the roll scores, the abilities open (%s)" % gold(), gold().contains("Out of Purgatory") and h.panels[0].points.text == "90" and h.tray.get_children().filter(func(d): return d.has_meta("ringed")).size() == 1 and not str(h.btn.sin0.get_meta("state")).ends_with("purgatory") and can_tap("buy"))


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
	check("with an empty pot the Buy button is off and says so", not can_tap("buy") and words("buy") == "Buy a die · The pot is empty" and h.pot_label.text == "POT 0")


func test_win() -> void:
	await screen([6, 1, 1,  4, 4, 4])
	h.s.seats[0].points = 940
	h._refresh()
	tap("ready")
	tap("roll")
	check("1000 is no win on the spot (0.25.0): the gold banner FINAL ROUND · BEAT 1000, and the turn goes on (%s / %s)" % [h.final_label.text, h.title.text],
		h.s.winner == -1 and h.final_box.is_visible_in_tree() and h.final_label.text.ends_with("BEAT 1000") and h.final_label.text.begins_with("FINAL") and h.title.text == "Vengeful Strike is free: it is the final round." and can_tap("pass"))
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
	check("the winner screen offers Match log, Sins, Menu and Rematch (Restart match is in the Menu since Stage 10b4)", can_tap("log_win") and can_tap("end_rematch") and can_tap("end_sins") and can_tap("end_menu") and acts() == 4)
	tap("end_sins")
	check("a new match opens on the How to play card again, with the number of players, the Sins to choose, Main menu and the finished match's log", can_tap("deal") and can_tap("pick") and can_tap("seats2") and can_tap("sins_menu") and can_tap("last_log"))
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
	check("Player 1, before the leader (Player 3 on 1040): You need 1041 more to win. (%s)" % h.title.text, h.title.text == "You need 1041 more to win." and h.final_label.text.ends_with("BEAT 1040"))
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


func test_abilities() -> void:
	# Spark of Rage, out of turn, from the button under Wrath's window
	await screen([4, 4, 4,  6, 5, 1,  2])
	tap("ready")
	tap("roll")
	check("Wrath's own turn with no 5 or 6 on the table: Spark is off and says No 5 or 6", not can_tap("spark") and words("spark") == "Spark of Rage · No 5 or 6")
	tap("pass")
	tap("ready")
	check("before Player 2 rolls, with no 5 or 6 shown, Wrath's Spark is not on the window", not h.btn.has("spark_out"))
	tap("roll")
	# Stage 10d: Player 2 is Wrath's one target, so the button names the die and Sparks it at once
	check("a roll with a 5 or 6: Wrath's Spark is on Wrath's window, naming the die (%s)" % words("spark_out"), can_tap("spark_out") and words("spark_out") == "Spark P2's 6")
	tap("spark_out")
	check("one line says who did what to whom", h.event.contains("Player 1 (Wrath) used Spark of Rage on Player 2") and h.event.contains("came up 2") and h.event.contains("Player 2 lost 70"))
	check("the points and the roll changed, the change on Player 2's window, and Player 2 plays on (%s)" % str(h.flash), h.panels[1].points.text == "40" and can_tap("pass")
		and h.flash.get(1, "").begins_with("-70") and h.last_result.begins_with("Player 1: Player 2's 6 was rerolled"))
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
	check("a roll of 4, 3, 1: Wrath's Spark says No 5 or 6", not can_tap("spark_out"))
	tap("pass")
	turns(2)
	tap("ready")
	tap("roll")
	check("on Wrath's own turn, with Player 3 showing 6, 5, 1, Spark is a row that says what it does", can_tap("spark") and words("spark") == "Spark of Rage · They reroll their 6")

	# Hubris, before the roll
	await screen([6, 1, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	tap("ready")
	check("Pride's Hubris row shows the bar and the odds before the roll (%s)" % words("hubris"), can_tap("hubris") and words("hubris") == "Hubris · Beat 50: about 63%, +80 or 0" and h.title.text == "Roll your dice.")
	tap("hubris")
	check("armed: the bottom button rolls with it and shows the odds; the row says Cancel, and the armed token backs out (%s)" % words("roll"), words("roll") == "Roll with Hubris · Beat 50: about 63%. Win: +80. Lose: 0."
		and words("hubris") == "Hubris · Armed" and words("back") == "Cancel" and can_tap("hubris") and can_tap("roll") and h.s.seats[0].hubris == false
		and h.title.text == "Beat 50 and the roll scores 80 more; fail and it scores 0.")
	tap("back")
	check("Cancel: nothing declared, the plain Roll is back", h.act.is_empty() and h.btn.roll.text == "Roll 3 dice" and h.log.entries.is_empty())
	tap("hubris")
	tap("roll")
	check("Roll with Hubris declares it as the dice are rolled; 60 beats 50: +140, its bonus a note under the Roll row, incl. Hubris +80 (Stage 8g) (%s)" % ledger_text(), gold().contains("+140") and ledger_text().begins_with("Roll +140 incl. Hubris +80 ") and h.panels[0].points.text == "140"
		and h.log.lines()[0].contains("declared Hubris"))
	check("no Hubris words still say the score doubles", not (h.event + shown() + h.Sins.card("hubris").text).contains("doubl"))

	# Green-Eyed Glance, before the roll
	await screen([6, 1, 1,  1, 2, 3], 1, false, ["wrath", "envy", "gluttony", "pride"])
	turns(1)
	tap("ready")
	check("the Glance row says which die it takes (%s)" % words("glance"), words("glance") == "Green-Eyed Glance · Copy Player 1's 6")
	tap("glance")
	check("armed: Roll with Glance, and the die it copies (%s)" % words("roll"), words("roll") == "Roll with Glance · One die shows Player 1's 6." and words("glance").begins_with("Green-Eyed Glance") and not words("glance").contains("Cancel") and words("back") == "Cancel")
	tap("roll")
	check("1, 2 and the copied 6: 60, not Purgatory, and still three dice; incl. copied 6 under the Roll row (%s)" % ledger_text(), h.panels[1].points.text == "60" and h.n_dice(1).size() == 3 and can_tap("pass") and ledger_text().begins_with("Roll +60 incl. copied 6 "))
	check("the match log has the use: who was copied and which face", h.log.lines().slice(-2) == [
		"R1 Player 2 (Envy): used Green-Eyed Glance: one die of the next roll is not rolled and shows 6, copied from Player 1. [+0, total 0]",
		"R1 Player 2 (Envy): rolled 1, 2, 6, scored 60, Glance +60 [+60, total 60]"])
	tap("pass")
	turns(3)
	tap("ready")
	# Stage 10c (Ben, 2026-12-08, card "Glance with no rest (Rec.)"): no rest
	check("on Envy's next turn Glance is open again, no Next turn (%s)" % words("glance"), can_tap("glance") and not words("glance").contains("Next turn") and h.btn.roll.text == "Roll 3 dice")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("Envy's card has the new words, with no rest (%s)" % h.sin_words, h.sin_words.contains("copies the highest die another player shows") and not h.sin_words.contains("two turns running") and not h.sin_words.contains("temporary"))
	tap("close")

	# Whisper of Desire, before scoring
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	check("Lust's roll stops before scoring: swap, or score it as it is (%s)" % h.title.text, h.title.text == "Swap a die before scoring, or score the roll." and can_tap("whisper") and can_tap("settle")
		and h.btn.settle.text == "Score the roll" and h.panels[1].points.text == "0" and gold().contains("Swap before scoring"))
	tap("whisper")
	check("Whisper asks only whose die: the windows of players who have rolled, each badge the swap it makes (%s)" % words("target0"), can_tap("target0") and not h.btn.has("target2")
		and words("target0") == "+60: your 1 for 6" and row_words(0) == "+60: your 1 for 6" and row_words(2) == "No roll yet")
	tap("target0")
	check("swapped, then scored: 60 and no Purgatory", h.panels[1].points.text == "60" and h.event.contains("swapped a 1 for their 6") and can_tap("pass") and h.title.text.contains("Your 1 for Player 1's 6."))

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
		"R1 Player 2 (Lust): Whisper of Desire refused: a 1 for a 6. A swap cannot be what takes you to 1000. [+0, total 900]",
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
		"R1 Player 2 (Lust): Whisper of Desire refused: a 4 for a 6; a 2 for a 6 or 5; a 1 for a 6 or 5. A swap cannot be what takes you to 1000. [+0, total 940]")
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 990)
	tap("ready")
	tap("roll")
	check("when every swap would reach 1000 the Whisper button is off and says To 1000, and the roll can be scored (%s)" % words("whisper"), not can_tap("whisper") and words("whisper") == "Whisper of Desire · To 1000" and can_tap("settle"))
	tap("settle")
	check("scored as it is: Purgatory, and the log says the swaps were refused", h.banner != null and h.log.lines()[-2] ==
		"R1 Player 2 (Lust): Whisper of Desire refused: a 1 for a 6 or 5; a 2 for a 6 or 5; a 3 for a 6 or 5. A swap cannot be what takes you to 1000. [+0, total 990]")

	# Feast, then Jealous Grasp copying it
	await screen([6, 4, 1,  5, 4, 1], 1, false, ["gluttony", "envy", "wrath", "pride"])
	tap("ready")
	tap("roll")
	check("Tier 2 is off below 350 and says At 350", not can_tap("bite") and words("bite") == "Voracious Bite · At 350")
	check("the Feast row says what it does: the lowest scoring die, the 4, goes (%s)" % words("feast"), words("feast") == "Feast · +90, your 4 goes to the pot")
	tap("feast")
	check("armed: the bottom button confirms Feast with what it does, the row says Armed, and a Cancel beside it (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Feast: 4 to the pot, +90" and words("feast") == "Feast · Armed" and h.title.text == "Your 4 goes to the pot for 90." and can_tap("back") and not can_tap("pass"))
	tap("confirm")
	check("Feast is used for this turn: its row says used this turn", not can_tap("feast") and words("feast") == "Feast · Used this turn")
	check("the 4 went to the pot for 90", h.panels[0].points.text == "190" and h.s.seats[0].dice == 2 and h.s.seats[0].last_roll == [6, 1] and h.event.contains("for 90 points") and h.s.supply == 7 and h.pot_label.text == "POT 7")
	tap("pass")
	give(1, 400)
	tap("ready")
	tap("roll")
	check("at 400 Envy's Tier 2 is open: Grasp says its cost and what it copies (%s)" % words("grasp"), can_tap("grasp") and words("grasp") == "Jealous Grasp · -20: copy Feast")
	tap("grasp")
	check("one thing to copy: Grasp arms the copied Feast at once; the bottom button confirms it (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Feast: 4 to the pot, +90" and words("grasp") == "Jealous Grasp · Armed")
	tap("confirm")
	check("Envy paid 20, gave a 4 to the pot and gained 90", h.panels[1].points.text == str(400 + 90 + 90 - 20) and h.event.contains("Jealous Grasp") and h.event.contains("Feast"))
	await screen([6, 4, 1], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	tap("buy")
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	check("on Gluttony's next turn Feast is off and says Next turn", h.s.seats[0].dice == 3 and not can_tap("feast") and words("feast") == "Feast · Next turn")
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	check("and on the turn after that it can be used again", can_tap("feast"))
	tap("sin0")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("Gluttony's card has the new words", h.sin_words.contains("gain 90") and h.sin_words.contains("Not two turns running") and not h.sin_words.contains("gain 150") and h.sin_words.contains("Voracious Bite") and h.sin_words.contains("Free in the final round"))
	tap("close")

	# Voracious Bite: pick the target
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	give(1, 100)
	tap("ready")
	tap("roll")
	tap("bite")
	check("armed: every other window is a target with what the Bite does there; the row says Cancel; the turn waits (%s)" % words("target1"), can_tap("target1") and can_tap("target2") and can_tap("target3")
		and not h.btn.has("target0") and can_tap("back") and words("bite") == "Voracious Bite · Armed" and words("target1") == "You 0, P2\u00a0-20"
		and h.title.text == "Tap a player to take 20 of their points." and not h.btn.has("pass"))
	tap("target1")
	check("Voracious Bite: 20 paid, 20 stolen", h.panels[0].points.text == "520" and h.panels[1].points.text == "80" and h.event.contains("used Voracious Bite on Player 2: stole 20"))
	check("once a turn: the row says used this turn; the change is on Player 2's window and the line says what it cost (%s)" % h.flash_line, not can_tap("bite") and words("bite") == "Voracious Bite · Used this turn"
		and h.flash.get(1, "") == "-20" and h.flash_line == "Stole 20 from Player 2. It cost 20.")

	# Superiority, then Lethargic Aura into it
	await screen([4, 4, 4], 1, false, ["pride", "sloth", "wrath", "envy"])
	give(0, 400)
	give(1, 400)
	tap("ready")
	tap("roll")
	tap("superiority")
	check("armed: the bottom button confirms Superiority with its cost (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Superiority: -40" and words("superiority") == "Superiority · Armed" and h.title.text == "The first player to target you loses 20.")
	tap("confirm")
	check("Superiority: 40 paid (%s)" % seat_text(0), h.panels[0].points.text == "480" and h.s.seats[0].armed)
	tap("pass")
	tap("ready")
	check("Pride shows Armed under its window to the others (%s)" % seat_text(0), seat_text(0).to_lower().contains("armed"))
	check("Slow Drip is always on: its row says so and cannot be tapped", not can_tap("drip") and words("drip") == "Slow Drip · Always on: +40 under 120")
	tap("roll")
	tap("aura")
	check("armed against an armed Pride: the badge counts the 20 Superiority takes (%s)" % words("target0"), words("target0") == "You -40, P1\u00a0slowed")
	tap("target0")
	check("the attacker loses 20, and the line says so", h.event.contains("Lethargic Aura on Player 1") and h.event.contains("Superiority: Player 2 lost 20") and h.panels[1].points.text == str(520 - 30 + 10 - 20))
	check("the strip under the target says what the Aura did (%s)" % seat_text(0), seat_text(0).contains("Slowed") and h.s.seats[0].lethargic)
	h._clear_flash()
	h._refresh()
	check("then it shows Slowed (Aura's one word, Stage 7e B3), and is no longer Armed (%s)" % seat_text(0), seat_text(0).contains("Slowed") and not seat_text(0).contains("Lethargic") and not seat_text(0).contains("Armed"))

	# Vengeful Strike: the target chooses, with the phone
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target2")
	await frames()
	check("the target's two choices are on a card on the table, each 44 points or taller; the striker can still cancel, with Cancel or the armed token (%s; %s; %d)" % [", ".join(h.btn.keys().filter(func(k): return can_tap(k))), words("choose_die"), acts()], can_tap("choose_points") and can_tap("choose_die") and can_tap("back") and can_tap("strike") and acts() == 4
		and h.btn.choose_points.size.y >= h.pt(44) - 0.5 and words("choose_die") == "Lend a die · for P1's next 2 turns" and h.lay.table.grow(0.5).encloses(Rect2(h.btn.choose_points.get_global_rect().position / h.pt_k - h.global_position / h.pt_k, h.btn.choose_points.size / h.pt_k)))
	tap("choose_die")
	check("they lent a die: Wrath holds 4 dice, the lender's strip says Lent a die to P1 (Stage 10b4, quick win 4; %s / %s)" % [seat_text(2).replace(char(10), ' '), str(h.flash)], h.s.seats[0].dice == 4 and h.s.seats[0].held == 1 and h.s.seats[2].dice == 2 and seat_text(2).replace("\n", " ").contains("Lent a die to P1")
		and h.event.contains("chose to lend a die for their next 2 turns") and can_tap("pass") and h.flash.get(2, "") == "Lent a die to P1")
	var lent_l: Array = h.panels[2].strip.find_children("*", "Label", true, false).filter(func(l): return l.text.replace("\n", " ") == "Lent a die to P1")
	var lone := false
	if lent_l.size() == 1:
		for line in lent_l[0].text.split("\n"):
			lone = lone or line.split(" ").size() < 2
		lone = lone or (lent_l[0].autowrap_mode != TextServer.AUTOWRAP_OFF and lent_l[0].get_line_count() > lent_l[0].text.count("\n") + 1)
	check("Stage 10b4: the lender's strip has no word alone on a line (%s)" % (lent_l[0].text.replace("\n", " / ") if lent_l.size() == 1 else "no label"), lent_l.size() == 1 and not lone)
	h._clear_flash()
	h._refresh()
	check("then the lender shows 1 die out (%s)" % seat_text(2), seat_text(2).contains("1 die out"))

	# Cut a Deal and The Vig
	await screen([6, 6, 6], 1, false, ["wrath", "greed", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	tap("buy")
	check("The Vig: the line says Greed gained 20", h.event.contains("The Vig: Player 2 (Greed) gained 20") and h.panels[1].points.text == "20")
	tap("pass")
	give(1, 400)
	tap("ready")
	tap("roll")
	check("The Vig is always on: its row says so and cannot be tapped", not can_tap("vig") and words("vig") == "The Vig · Always on: +20 a buy")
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
	check("on Greed's next turn the borrowed die is ringed and tagged with its owner and LAST (%d tagged; %s)" % [tags.size(), h.title.text], tags.size() == 1 and tags[0].get_meta("loan") == "P3"
		and h.title.text == "The ringed die is Player 3's. It goes back after this turn.")

	# Entangling Allure: two secret picks, a match, Lust takes one
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	check("armed: the windows of players who share a number are targets; no bottom button while it waits (%s)" % h.title.text, can_tap("target1") and can_tap("target2") and not h.btn.has("pass"))
	tap("target1")
	check("one picked: its strip says so (%s)" % words("target2"), not h.btn.has("pass") and words("target1") == "Picked" and words("target2") == "Shares a 4")
	tap("target2")
	check("the second window fires it: the phone goes to the first, who is told to keep it secret", pass_to(2) and acts() == 1 and shown().contains("secret"))
	tap("ready")
	check("they tap one of their own dice, then Lock in", can_tap("d1_0") and can_tap("d1_2") and not h.btn.has("d2_0") and not can_tap("lock") and shown().contains("Pick 1 of your dice in secret."))
	tap("d1_0")
	check("the die is picked: Lock in the 4", can_tap("lock") and h.btn.lock.text == "Lock in the 4" and shown().contains("Player 3 picks next."))
	tap("lock")
	check("then the phone goes to the second, and the first pick is not shown", pass_to(3) and h.event == "" and not h.btn.has("d1_0"))
	tap("ready")
	tap("d2_0")
	tap("lock")
	check("both picks in: the phone goes back to Lust before anything is shown (%s)" % shown(), pass_to(1) and shown().contains("Both picks are in"))
	tap("ready")
	check("a match both can spare: Lust taps whose die to take, on their windows (%s)" % words("target1"), can_tap("target1") and can_tap("target2") and words("target1") == "Take the 4" and not h.btn.has("pass"))
	tap("target2")
	check("Lust took Player 3's die", h.s.seats[0].dice == 4 and h.s.seats[2].dice == 2 and h.event.contains("A match: Player 1 took that die from Player 3"))


## Two players (Ben, 2026-11-26): chosen on the How to play card. Every die shows 4, so no roll offers Lust a swap.
func test_two_players() -> void:
	await screen([], 1, true, ["lust", "gluttony"])
	tap("seats3")
	check("3 players: three players in the match", h.s.seats.size() == 3 and h.howto.visible)
	tap("seats2")
	check("2 players: choosing 2 starts a two-player match, still on the card", h.s.seats.size() == 2 and h.howto.visible and h.seats == 2 and Rules.total_dice(h.s) == 12)
	tap("deal")
	check("2 players: pass the phone to Player 1", pass_to(1))
	tap("ready")
	check("2 players: one rival window and the active panel, with their Sins", sin_of(0) == "Lust" and sin_of(1) == "Gluttony" and h.panels[1].points.is_visible_in_tree() and h.s.supply == 6)
	tap("sin0")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("2 players: Lust's card says Entangling Allure is between the two of you", h.sin_words.contains("you each pick one of your dice in secret") and not h.sin_words.contains("Choose 2 players"))
	tap("close")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("2 players: Gluttony's card says not on two turns running", h.sin_words.contains("Not on two turns running") and not h.sin_words.contains("same target"))
	tap("close")
	give(0, 400)
	give(1, 400)
	tap("roll")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("bite")
	check("2 players: the one other player is the target (%s)" % words("target0"), can_tap("target0") and not h.btn.has("target1") and words("target0") == "You 0, P1\u00a0-20")
	tap("target0")
	check("2 players: Voracious Bite stole 20", h.event.contains("used Voracious Bite on Player 1: stole 20"))
	tap("pass")
	tap("ready")
	tap("roll")
	tap("allure")
	check("2 players: Lust picks first, in secret, with no players to choose", shown().contains("Pick 1 of your dice in secret.") and can_tap("d0_0") and can_tap("d0_2") and not h.btn.has("d1_0")
		and can_tap("back") and not h.btn.has("use"))
	tap("back")
	check("2 players: Cancel before the pick costs nothing", can_tap("allure") and h.panels[0].points.text == str(400 + 120 - 20 + 120))
	tap("allure")
	tap("d0_0")
	tap("lock")
	check("2 players: then the phone goes to the other player, and Lust's pick is not shown", pass_to(2) and acts() == 1 and h.event == "" and not h.btn.has("d0_0") and shown().contains("secret"))
	tap("ready")
	check("2 players: they tap one of their own dice", can_tap("d1_0") and not h.btn.has("d0_0"))
	tap("d1_0")
	tap("lock")
	check("2 players: both picks in, the phone goes back to Lust first", pass_to(1) and shown().contains("Both picks are in"))
	tap("ready")
	check("2 players: a 4 and a 4 match: Lust takes the other player's die", h.s.seats[0].dice == 4 and h.s.seats[1].dice == 2
		and h.event.contains("Player 1 picked a 4 and Player 2 a 4") and h.event.contains("A match: Player 1 took that die from Player 2") and can_tap("pass"))
	check("2 players: Lust paid 10", h.panels[0].points.text == str(400 + 120 - 20 + 120 - 10))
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


## The table's own words: who leads, what an ability added to a score, what is used up.
func test_display() -> void:
	await screen([4, 5, 1,  6, 6, 6])
	tap("ready")
	check("before anyone scores no one leads: no gold plate", h._leader() == -1)
	tap("roll")
	tap("pass")
	tap("ready")
	check("the player in first place has the leader's plate with the crown; no window frame for it (v2: the leader colour is the crown and the plate only)", h._leader() == 0 and h.panels[0].plate.get_meta("leader")
		and h.panels[0].plate.get_meta("piece", "") == "inset_wood" and h.panels[0].plate.get_theme_stylebox("panel").rim_tone == h.LEADER and h.btn.sin2.get_meta("state") == "normal" and h.btn.sin0.get_meta("state") == "normal")
	tap("roll")
	tap("pass")
	tap("ready")
	check("the leader's plate moves when the lead changes", h._leader() == 1 and h.panels[1].plate.get_meta("leader") and not h.panels[0].plate.get_meta("leader"))
	h.s.seats[0].points = 180
	h._refresh()
	# Stage 10b (Ben, 2026-12-07): a tie for the win is a draw, and the 7e tie crown goes: no crown on a tie
	check("tied for first (P1 and P2 on 180): no one has the leader's plate or a crown (%s)" % str(h._leader()), h._leader() == -1 and not h.panels[1].plate.get_meta("leader") and not h.panels[0].plate.get_meta("leader")
		and _crowns(h.panels[1].plate) == 0 and _crowns(h.panels[0].plate) == 0)

	await screen([6, 1, 1,  1, 2, 3], 1, false, ["wrath", "envy", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("glance")
	check("Glance armed: its row says what to tap, Cancel beside it; Grasp says Glance is armed (%s)" % words("grasp"), words("glance").begins_with("Green-Eyed Glance") and not words("glance").contains("Cancel") and words("back") == "Cancel" and words("grasp") == "Jealous Grasp · Glance is armed")
	tap("roll")
	check("the score shows the copied die: +60, incl. copied 6 under the Roll row (%s)" % ledger_text(), gold().contains("+60") and ledger_text().begins_with("Roll +60 incl. copied 6 "))

	await screen([4, 1, 1], 1, false, ["sloth", "wrath", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	check("Slow Drip: +80, incl. Slow Drip +40 under the Roll row (%s)" % ledger_text(), gold().contains("+80") and ledger_text() == "Roll +80 incl. Slow Drip +40 TOTAL 80" and h.panels[0].points.text == "80")

	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	tap("whisper")
	tap("target0")
	check("Whisper of Desire: the swap in the line over the rows, and the log has the swap then the roll (%s)" % h.title.text, h.title.text.contains("Your 1 for Player 1's 6.")
		and h.log.lines().slice(-2) == ["R1 Player 2 (Lust): used Whisper of Desire on Player 1: swapped a 1 for their 6. [+0, total 0]", "R1 Player 2 (Lust): rolled 6, 2, 3, scored 60, Whisper +60 [+60, total 60]"])
	tap("spark_out")
	spark_pick(1)
	check("Spark of Rage rerolls a die of that roll: the share is no longer shown (%s / %s)" % [gold(), h.title.text], h.title.text.contains("rerolled") and not gold().contains("Whisper") and h.panels[1].points.text == "40")

	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	give(1, 100)
	tap("ready")
	tap("roll")
	tap("bite")
	tap("target1")
	check("one ability a turn (0.27.0): after Voracious Bite, Feast says one ability a turn (%s)" % words("feast"), not can_tap("feast") and words("feast") == "Feast · One ability a turn")


## Every visible piece of the page inside the screen, no label cut off, every button 44 points or more each way.
func layout_problems() -> Array:
	var out := []
	var scr := Rect2(h.global_position, h.size)   # the safe area: the screen less its insets (none but with fake_safe)
	var min_btn: float = h.pt(44) - 1.0   # every page is in layout points (layout v2)
	_walk(h, scr, min_btn, out)
	return out


func _walk(n: Node, scr: Rect2, min_btn: float, out: Array) -> void:
	for c in n.get_children():
		if c is CanvasLayer:   # fake_safe's red bars
			continue
		if not (c is Control) or not c.is_visible_in_tree():
			continue
		var r: Rect2 = c.get_global_rect()
		if c is ScrollContainer:   # what scrolls is clipped to it: the box itself must be on screen, not its contents
			if not scr.grow(1.0).encloses(r):
				out.append("%s off screen %s" % [_name(c), str(r)])
			continue
		if c.has_meta("bleed"):   # a background or dimmer: it reaches the screen's edges on purpose
			continue
		if c.get_parent() is Control and c.get_parent().clip_contents and r.size.y > 0 and not c.get_parent().get_global_rect().grow(1.0).encloses(r):
			out.append("%s clipped by its fixed box (%s in %s)" % [_name(c), str(r), str(c.get_parent().get_global_rect())])
		if r.size.x > 0 and r.size.y > 0 and not scr.grow(1.0).encloses(r):
			out.append("%s off screen %s" % [_name(c), str(r)])
		if c.has_meta("badge_box") and not c.get_parent().get_global_rect().grow(0.5).encloses(r):
			out.append("badge '%s' wider than its window (%s in %s)" % [c.get_meta("badge"), str(r), str(c.get_parent().get_global_rect())])
		if c is Label and c.has_meta("badge_text") and c.get_line_count() > 2:
			out.append("badge '%s' on %d lines" % [c.text, c.get_line_count()])
		if c is Label and c.text != "":
			var need: Vector2 = c.get_minimum_size()
			var font: Font = c.get_theme_font("font")
			var fs: int = c.get_theme_font_size("font_size")
			if c.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var w: float = 0.0
				for line in c.text.split("\n"):
					w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
				if w > r.size.x + 2.0:
					out.append("%s cut off (%d > %d)" % [_name(c), int(w), int(r.size.x)])
			elif need.y > r.size.y + 2.0:
				out.append("%s cut off below (%d > %d)" % [_name(c), int(need.y), int(r.size.y)])
		if c is Button and c.get_parent() is Control and (r.size.y < min_btn or r.size.x < min_btn) and not c.get_parent() is ScrollContainer:
			out.append("%s only %d x %d (%d)" % [_name(c), int(r.size.x), int(r.size.y), int(min_btn)])
		_walk(c, scr, min_btn, out)


func _name(c: Control) -> String:
	if c is Button and c.has_meta("key"):
		return "button %s" % c.get_meta("key")
	if c is Label:
		return "'%s'" % c.text.left(30)
	return c.get_class()


var probs := {}


## Records what is wrong with the layout now under this name.
func at(name: String) -> void:
	await frames()
	var p := layout_problems()
	if not p.is_empty():
		probs[name] = p
	if shots_dir != "":
		pass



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
	tap("notes")
	await frames()
	var p := layout_problems()
	check("fake safe area: the Test notes card over the main menu, inside it (%s)" % "; ".join(p.slice(0, 3)), h.notes_card.visible and p.is_empty())
	tap("notes_close")
	TableScreen.fake_safe = false


var shots_dir := ""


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
	check("at %d the nine-dice hand: one row, at least 8 points from the panel's edge (die %d px, %d rows, %.1f pt, level %s)" % [height, int(h.n_dice(0)[0].size.x), rows9.size(), margin9 / k9, h.level],
		h.n_dice(0).size() == 9 and rows9.size() == 1 and margin9 >= 8.0 * k9 - 0.5)
	# picking a target, picking two for Allure, the secret pick
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"], height)
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	tap("target1")
	await at("Allure: picking players")
	tap("target2")
	tap("ready")
	tap("d1_0")
	await at("secret pick")
	tap("lock")
	await at("pass the phone (secret)")
	tap("ready")
	for key in h.btn.keys():
		if key.begins_with("d2_") and can_tap(key):
			tap(key)
			break
	tap("lock")
	tap("ready")
	for key in ["target1", "target2"]:
		if can_tap(key):
			tap(key)
			break
	await at("Allure result")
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
		and h.token_row.get_child_count() == 3 and (h.token_row.get_global_rect().position - rows_before.position).length() < 1.0 and (h.token_row.get_global_rect().size - rows_before.size).length() < 1.0 and not h.btn.has("pass") and h.title.text.begins_with("Jealous Grasp costs 20") and not h.title.text.contains("Pick"))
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
	check("at %d Spark on another's turn: no you or their, Wrath's loss to the armed Pride on its row, no +0 (%s / %s)" % [height, row_words(1), row_words(3)],
		row_words(1) == "Reroll 6" and row_words(3) == "Superiority: Wrath loses 20 too")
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
	await _game_wait(h.reveal_at + 0.05)
	check("once the last die lands End turn and Buy take taps again", can_tap("pass") and can_tap("buy"))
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
		and h.log.lines()[-1].contains("[+0, total 400; Player 2 -50, total 450]"))
	await screen([4, 1, 1])
	give(0, 360)
	give(1, 700)
	tap("ready")
	tap("roll")
	check("more than 150 behind: the cost is shown (%s)" % words("strike"), words("strike") == "Vengeful Strike · -50: they lose 50 or lend a die")
	h.s.seats[1].points = 1010
	h._refresh()
	await frames()
	check("FINAL ROUND at 1920: the banner is up, Strike is free, the buttons end inside the screen (%d)" % int(h.buttons.get_global_rect().end.y),
		h.final_box.is_visible_in_tree() and h.buttons.get_global_rect().end.y <= h.get_global_rect().end.y + 0.5 and words("strike") == "Vengeful Strike · Free: they lose 50 or lend a die" and h._leader() == 1)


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
	check("the change is on Player 2's window, the frame red, and the line says what happened (%s / %s)" % [str(h.flash), h.flash_line], h.flash.get(1, "") == "-50"
		and h.btn.sin1.get_meta("state") == "hit" and h.flash_line == "Player 2 chose to lose 50." and h.log.lines()[-1].contains("Vengeful Strike (free)"))
	var big: Array = h.panels[1].strip.find_children("*", "Label", true, false).filter(func(l): return l.text == "-50")
	check("the change is in the strip under the window, not on the art: -50 in the danger red, 16 points", big.size() == 1 and big[0].get_theme_font_size("font_size") == int(ceil(h.pt(16) - 0.001))
		and big[0].get_theme_color("font_color") == h.DANGER and h.btn.sin1.find_children("*", "Label", true, false).is_empty())
	tap("buy")
	check("the next tap clears the marks", h.flash.is_empty() and h.flash_line == "")
	tap("pass")
	tap("ready")
	tap("roll")
	tap("spark_out")
	spark_pick(1)
	check("Spark of Rage out of turn: the die that changed and the points on the window, and the line names Wrath (%s / %s)" % [str(h.flash), h.flash_line],
		str(h.flash.get(1, "")).begins_with("-70") and str(h.flash.get(1, "")).contains("6 → 2") and h.flash_line == "Player 1: Player 2's 6 was rerolled: it came up 2.")


## Test notes (0.28.1): on the main menu and the pass page; the card shows docs/what-to-test.md, Close only; nothing changes.
## Since Stage 7c the card draws the file's lines by their shape (TableScreen.notes_items): the first line a heading, a
## line ending ":" a label, a "- " line a bullet with its lead phrase apart. Every word of the file is on the card.
func test_notes() -> void:
	await screen([], 1, true)
	h.main_menu.visible = true
	h._refresh()
	var file := FileAccess.get_file_as_string("res://docs/what-to-test.md").strip_edges()
	check("the main menu has Test notes", can_tap("notes"))
	tap("notes")
	var items: Array = TableScreen.notes_items(file)
	var drawn: Array = h.notes_list.get_children().filter(func(c): return c.has_meta("note"))
	var seen := " ".join(_seen(h.notes_list)).replace(" ", " ")   # Stage 11a: each note's last two words are joined (no_widow)
	var lost := []
	for it in items:
		for part in [str(it.get("lead", "")), str(it.words)]:
			if part != "" and not seen.contains(part):
				lost.append(part.left(24))
	check("Test notes: every line of the file on the card, in order, by its shape; the readout's switch and Close only (%d lines, %d drawn; not on the card: %s)" % [items.size(), drawn.size(), "; ".join(lost.slice(0, 3))],
		h.notes_card.is_visible_in_tree() and h.notes_shown == items and drawn.size() == items.size() and lost.is_empty()
		and drawn.map(func(c): return str(c.get_meta("note"))) == items.map(func(it): return str(it.kind))
		and file.begins_with(preload("res://ui/version.gd").VERSION) and h.btn.keys() == ["notes_perf", "notes_close"])
	var kinds := {}
	for it in items:
		kinds[it.kind] = int(kinds.get(it.kind, 0)) + 1
	check("Test notes: the file has the shape the card draws: a heading first, section labels, bullets, lead phrases (%s)" % str(kinds),
		items[0].kind == "head" and int(kinds.get("label", 0)) >= 1 and int(kinds.get("item", 0)) >= 3
		and items.filter(func(it): return it.kind == "item" and str(it.get("lead", "")) != "").size() >= 1)
	var parsed: Array = TableScreen.notes_items("0.1.0, a test

Setup:
A sentence.
- Check: the words
- No lead here
- A very long start that is not a lead phrase at all: the rest")
	check("notes_items: head, label, line, a bullet with a lead, a bullet without, and a long start is not a lead (%s)" % str(parsed.map(func(it): return it.kind)),
		parsed.map(func(it): return it.kind) == ["head", "label", "line", "item", "item", "item"] and parsed[3].lead == "Check" and parsed[3].words == "the words"
		and str(parsed[4].get("lead", "")) == "" and str(parsed[5].get("lead", "")) == "" and parsed[1].words == "Setup")
	tap("notes_close")
	check("Close goes back to the main menu", not h.notes_card.visible and can_tap("play"))
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("pass")
	check("Phase B: the pass page has no Test notes (the main menu has them)", not can_tap("notes") and can_tap("ready"))
	h.test_notes = false
	h.main_menu.visible = true
	h._refresh()
	check("the switch off: no Test notes on the main menu", not can_tap("notes") and can_tap("play"))
	h.test_notes = true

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
	check("on the buyer's next turn it is a die like the others: no mark, and 4 dice to roll", ghosts.is_empty() and h.btn.roll.text == "Roll 4 dice")


## 0.27.0: Entangling Allure only on two players who share a die value; the others are muted with the reason.
func test_allure_pairs() -> void:
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	h.s.seats[1].last_roll = [6, 5, 4]
	h.s.seats[2].last_roll = [3, 2, 1]
	h.s.seats[3].last_roll = [1, 1, 2]
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	check("Player 2 shares no value with anyone: greyed, the reason on the target card's row; Players 3 and 4 can be tapped (%s)" % row_words(1), not can_tap("target1") and row_words(1).contains("No match")
		and can_tap("target2") and can_tap("target3"))
	tap("target2")
	check("with Player 3 picked, only players who share a value with them stay open (%s)" % words("target3"), can_tap("target3") and not can_tap("target1") and words("target2") == "Picked" and words("target3") == "Shares a 2")
	tap("back")
	tap("allure")
	tap("target2")
	tap("target3")
	check("the pair that shares a 1 and a 2 is entangled on the second tap: the first secret pick", pass_to(3))
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.s.seats[3].last_roll = [6, 6, 6]
	h.s.seats[2].last_roll = [3, 3, 3]
	h.s.seats[1].last_roll = [5, 5, 1]
	h._refresh()
	check("when no two players share a value the row is off and says No pair (%s)" % words("allure"), not can_tap("allure") and words("allure") == "Entangling Allure · No pair")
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
		# Stage 7e (Ben's card C3): the card sits in the band, so the score and its line stay in view while it is up
		var score_r: Rect2 = Rect2()
		for c in h.table_node.find_children("*", "Label", true, false):
			if c.has_meta("score"):
				score_r = c.get_global_rect()
		check("at %d: Strike's choices sit on a card in the table's band in the chooser's colour, clear of the pot, the dice, the score and its line, which stay in view, each %.0f and %.0f points tall, %.0f apart" % [tall, a.size.y / k, b.size.y / k, (b.position.x - a.end.x) / k],
			table.grow(1.0).encloses(cr) and card.has_meta("table_card") and clear and h.text.visible and _score_text() != "" and not cr.intersects(score_r) and not cr.intersects(h.text.get_global_rect())
			and a.size.y >= h.pt(44) - 1 and b.size.y >= h.pt(44) - 1 and b.position.x - a.end.x >= h.pt(8) - 1
			and h.btn.choose_points.get_meta("piece", "") == "inset_wood" and h.btn.choose_points.get_theme_stylebox("normal").rim_tone == h.SEAT_COLORS[1])
		check("at %d: Ben's words (Stage 7f): Lose 50 with no second line, Lend a die over for P1's next 2 turns (%s; %s), and the hint says what happened, not the choice (%s)" % [tall, words("choose_points"), words("choose_die"), h.title.text],
			words("choose_points") == "Lose 50" and words("choose_die") == "Lend a die · for P1's next 2 turns" and h.title.text == "Player 1 used Vengeful Strike on Player 2." and not h.title.text.contains("turns"))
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
	check("before Player 2 rolls nobody shows a 5 or 6 but Player 1's 4s: no Spark bar", not h.btn.has("spark_out"))
	tap("roll")
	await frames()
	var bar: Rect2 = h.btn.spark_out.get_global_rect()
	var plate: Rect2 = h.panels[0].plate.get_global_rect()
	check("Player 2 rolled a 6: Spark is a button in the strip under Wrath's window, 44 points or taller, under the plate, off the art (bar starts %d, plate ends %d)" % [int(bar.position.y), int(plate.end.y)],
		can_tap("spark_out") and bar.size.y >= h.pt(44) - 1 and bar.position.y >= plate.end.y and h.panels[0].strip.get_global_rect().grow(1.0).encloses(bar) and not h.btn.sin0.get_global_rect().intersects(bar))
	# greyed rows give the real reason while an ability is armed
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("bite")
	check("with Bite armed the other token is dimmed and says so; Cancel takes Buy a die's place (%s / %s)" % [words("feast"), words("back")], words("feast") == "Feast · Bite is armed" and not can_tap("feast")
		and h.btn.feast.modulate.a < 0.5 and words("back") == "Cancel" and not h.btn.has("buy") and h.token_row.get_child(2) == h.btn.back)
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
	check("the die went back at the end of Wrath's turn: the lender's pass page says so (%s)" % shown(), shown().contains("Your die came back from P1") and h.s.loans.is_empty())   # Stage 10d2: the pass page's rows use the seat's tag, as mocked
	tap("ready")
	check("and Player 2 no longer shows a die out (%s)" % seat_text(1), not seat_text(1).contains("die out") and h.returned == "")


## The nodes under n carrying this meta.
func _metas(n: Node, key: String) -> Array:
	var out := []
	for c in n.get_children():
		if c.has_meta(key):
			out.append(c)
		out.append_array(_metas(c, key))
	return out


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
		check("at %d: the 8-dice player is a target with the Bite's outcome, and all 8 dice sit inside the space under the plate (%s)" % [tall, words("target1")],
			can_tap("target1") and words("target1") == "You 0, P2\u00a0-20" and faces.size() == 8 and inside)
		check("at %d: the window that cannot be picked is greyed, the reason on the target card's row (%s)" % [tall, row_words(2)], not can_tap("target2") and row_words(2).replace("\n", " ").contains("Not the last target twice")
			and h.btn.sin2.get_meta("state") == "dimmed")
		var lp := layout_problems()
		check("at %d: nothing off screen or cut off with Bite armed (%s)" % [tall, "; ".join(lp.slice(0, 3))], lp.is_empty())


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


## Sin picking (Ben, 2026-11-26): the phone goes round in seat order and each player taps a free Sin.
func test_picker() -> void:
	await screen([], 1, true, [])
	tap("pick")
	check("Pick Sins opens the picker for Player 1 (picker v2): one Sin, Wrath, the next arrow, Rules, Back and Take", h.pick_card.is_visible_in_tree() and h.pick_title.text == "PLAYER 1"
		and h.pick_sel == "wrath" and can_tap("pick_next") and not can_tap("pick_prev") and can_tap("pick_rules") and can_tap("pick_back") and can_tap("take") and acts() == 4)
	var art = h.pick_pages[0].get_child(0)
	check("the Sin's window is its art", art.get("tex") != null and art.tex.resource_path.ends_with("wrath_window.png"))
	check("Rules shows its Sin card, the two abilities in the cards' words, and Take names it (%s)" % entry("wrath"), entry("wrath") ==
		"Wrath Spark of Rage Free. %s Vengeful Strike Costs 50. Opens when you reach 350 points. Free in the final round, or when you trail the leader by 150 or less. %s" % [h.Sins.card("spark").text, h.Sins.card("strike").text] and h.take_btn.get_meta("label").text == "TAKE WRATH" and can_tap("take"))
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
	tap("seats2")
	tap("pick")
	check("2 players: the picker shows the two-player cards", entry("lust").contains("you each pick one of your dice in secret") and entry("gluttony").contains("Steal 20 from the other player"))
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
	check("Play opens Sin selection: the players, Deal them out, Pick Sins and Main menu", can_tap("deal") and can_tap("pick") and can_tap("seats3") and can_tap("sins_menu") and not h.main_menu.visible)

	# Restart match
	var line: String = await _one_move()
	tap("menu")
	check("Menu in a match: Restart match, Back to Sin selection, Main menu, How to play, Reduce motion (Stage 8b) and Close", can_tap("menu_restart") and can_tap("menu_sins") and can_tap("menu_main") and can_tap("menu_rules") and can_tap("menu_motion") and can_tap("menu_close") and can_tap("menu_log") and acts() == 7)
	tap("menu_restart")
	check("Restart asks first, and says where the log stays in the menu's own words, Last match (%s)" % h.confirm_text.text, h.confirm_card.is_visible_in_tree() and can_tap("confirm_yes") and can_tap("confirm_no") and h.confirm_title.text == "Restart the match?"
		and h.confirm_text.text.ends_with("Its log stays under Last match until the next match's first roll.") and not h.confirm_text.text.contains("Last match log"))
	tap("confirm_no")
	check("Cancel keeps the match as it was", h.log.lines() == [line] and h.game_menu.visible and h.s.seats[0].points == 90)
	tap("menu_restart")
	tap("confirm_yes")
	check("Restart: the same Sins and seats from the start, and the last match's log kept", h.s.seats[0].points == 0 and h.s.seats[0].sin == "wrath" and h.s.seats.size() == 4 and h.log.entries.is_empty()
		and h.last_log != null and h.last_log.lines() == [line] and pass_to(1))
	tap("ready")
	tap("roll")
	check("the new match's first roll lets the last match's log go", h.last_log == null and h.log.lines().size() == 1)

	# Back to Sin selection
	line = await _one_move()
	tap("menu")
	tap("menu_sins")
	var sins_words: String = h.confirm_text.text
	tap("confirm_yes")
	check("Back to Sin selection keeps the log, and Sin selection shows Last match, in those words; its confirm card said Last match too (%s)" % h.btn.last_log.text, h.howto.visible and can_tap("deal") and can_tap("last_log") and h.last_log.lines() == [line]
		and h.btn.last_log.text == "Last match" and sins_words.contains("Its log stays under Last match until") and not sins_words.contains("Last match log"))
	tap("last_log")
	check("Last match shows that match", h.log_card.is_visible_in_tree() and log_shown().has(line))
	tap("close_log")
	tap("deal")
	tap("ready")
	tap("roll")
	check("and the first roll of the next match lets it go", h.last_log == null)

	# Main menu
	line = await _one_move()
	tap("menu")
	tap("menu_main")
	var main_words: String = h.confirm_text.text
	tap("confirm_yes")
	check("Main menu keeps the log, and the main menu shows Last match; its confirm card said Last match too", h.main_menu.visible and can_tap("last_log") and can_tap("play") and h.last_log.lines() == [line]
		and h.btn.last_log.get_meta("words") == "LAST MATCH" and h.room.letters.has("ui_last_match_label") and main_words == h.LEAVE and not main_words.contains("Last match log"))
	tap("last_log")
	tap("copy_log")
	check("Copy log there copies the last match", h.copied.contains(line) and h.copied.begins_with("Sinners' Gambit"))
	tap("close_log")
	tap("play")
	check("Play: Sin selection still offers the last match's log", can_tap("last_log") and can_tap("deal"))
	tap("deal")
	tap("ready")
	tap("roll")
	check("until the next match's first roll", h.last_log == null)


## The home screen's room (ui/room.gd), "you sit at the Master's table" (Ben approved the layout on 2026-11-30; the sheet
## is build/table_blockout/slot_sheet.md). The slot table gives the sheet's numbers at the three sizes; the menu's first
## child is the room; every room slot is built as a node of its name at its rect with its depth and blend, and no picture
## is missing; the tap areas sit at the ui_* rects, 44 points or more each way, below the screen's middle, in the safe
## area, and at the same rect with or without a last match; a build without Test notes (the switch is set once per build)
## has HOW TO PLAY and LAST MATCH centered as a pair and everything else where it was; the lettering (the title, PLAY,
## the three links over their rule and ornament) is painted pieces in room slots, each file with its mask and of its
## slot's shape with the bleed, and the version is live text at its place; the camera drifts a slot by its depth, pushes in by 1 minus its depth and shakes every depth alike; the Master's
## motion stays inside his motion box and his foot under the table's far edge; the clock stays at zero and no particle
## emits with Reduce Motion on, while still and headless (animate off); with motion on the clock runs.
func test_room() -> void:
	var Room = preload("res://ui/room.gd")
	# name -> x, y, w, h, depth, blend, at 393 x 852: from build/room_tools/blockout_table.py, which wrote the sheet
	var sheet := {"back": [0, 0, 393, 852, 1, "opaque"], "window_envy_backing": [-29.5, 96, 62, 212.252, 1, "add"], "window_envy_glass": [-29.5, 96, 62, 212.252, 1, "mix"],
		"window_envy_front": [-29.5, 96, 62, 212.252, 1, "add"], "window_gluttony_backing": [35.5, 96, 62, 212.252, 1, "add"], "window_gluttony_glass": [35.5, 96, 62, 212.252, 1, "mix"],
		"window_gluttony_front": [35.5, 96, 62, 212.252, 1, "add"], "window_greed_backing": [100.5, 96, 62, 212.252, 1, "add"], "window_greed_glass": [100.5, 96, 62, 212.252, 1, "mix"],
		"window_greed_front": [100.5, 96, 62, 212.252, 1, "add"], "window_pride_backing": [165.5, 96, 62, 212.252, 1, "add"], "window_pride_glass": [165.5, 96, 62, 212.252, 1, "mix"],
		"window_pride_front": [165.5, 96, 62, 212.252, 1, "add"], "window_wrath_backing": [230.5, 96, 62, 212.252, 1, "add"], "window_wrath_glass": [230.5, 96, 62, 212.252, 1, "mix"],
		"window_wrath_front": [230.5, 96, 62, 212.252, 1, "add"], "window_sloth_backing": [295.5, 96, 62, 212.252, 1, "add"], "window_sloth_glass": [295.5, 96, 62, 212.252, 1, "mix"],
		"window_sloth_front": [295.5, 96, 62, 212.252, 1, "add"], "window_lust_backing": [360.5, 96, 62, 212.252, 1, "add"], "window_lust_glass": [360.5, 96, 62, 212.252, 1, "mix"],
		"window_lust_front": [360.5, 96, 62, 212.252, 1, "add"], "chandelier": [136.5, 109, 120, 36, 0.8, "mix"], "fx_back": [0, 0, 393, 852, 0.7, "per effect"],
		"ui_title": [16, 91, 361, 104.72, 1, "mix"],
		"master": [-89, 170, 546, 546, 0.4, "mix"], "table_top": [0, 572, 393, 280, 0, "mix"], "table_light": [0, 572, 393, 280, 0, "add"],
		"ui_play_label": [86.5, 708, 220, 40, 0, "mix"], "ui_how_to_play_label": [12.45, 756, 104, 20, 0, "mix"], "ui_last_match_label": [151.175, 756, 104, 20, 0, "mix"], "ui_test_notes_label": [283.225, 756, 104, 20, 0, "mix"],
		"candle_left_body": [18.651, 412, 66.699, 190, 0, "mix"], "candle_left_flame": [36.702, 363.353, 30.29, 51.401, 0, "add"], "candle_left_glow": [7.33, 357.233, 91.787, 91.787, 0, "add"],
		"candle_right_body": [330.549, 473, 50.902, 145, 0, "mix"], "candle_right_flame": [342.457, 435.874, 23.116, 39.227, 0, "add"], "candle_right_glow": [320.042, 431.205, 70.048, 70.048, 0, "add"],
		"dice_five": [110, 612, 72, 72, 0, "mix"], "dice_two": [226, 630, 72, 72, 0, "mix"], "dice_skull": [172, 586, 72, 72, 0, "mix"],
		"fx_front": [0, 0, 393, 852, 0, "per effect"], "haze_dust": [0, 0, 393, 572, 0.2, "mix"], "fx_room_top": [0, 0, 393, 852, 0, "mix"],
		"ui_play": [106.5, 704, 180, 48, 0, "mix"],   # Stage 11b: PLAY's gold frame alone (Room.PLAY_FRAME); until then the dice and the word
		"ui_how_to_play": [16, 752, 119.887, 44, 0, "mix"], "ui_last_match_log": [135.887, 752, 134.575, 44, 0, "mix"], "ui_test_notes": [270.462, 752, 106.538, 44, 0, "mix"],
		"ui_version": [96.5, 796, 200, 22, 0, "mix"]}
	var anchors := {"window envy": Vector2(1.5, 202.126), "window gluttony": Vector2(66.5, 202.126), "window greed": Vector2(131.5, 202.126), "window pride": Vector2(196.5, 202.126), "window wrath": Vector2(261.5, 202.126), "window sloth": Vector2(326.5, 202.126), "window lust": Vector2(391.5, 202.126), "chandelier hang": Vector2(196.5, 109), "wick left": Vector2(53.224, 412.306), "wick right": Vector2(355.066, 473.233), "dice five": Vector2(146, 648), "dice two": Vector2(262, 666), "dice skull": Vector2(208, 622), "link 0": Vector2(64.45, 774), "link 1": Vector2(203.175, 774), "link 2": Vector2(335.225, 774), "crown": Vector2(184.547, 202.279), "eye socket L": Vector2(167.04, 270.118), "eye socket R": Vector2(203.695, 270.118), "fiddle": Vector2(239.257, 365.313), "bow hand": Vector2(92.088, 500.445)}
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
	check("room: the slot table gives the sheet's rects, depths and blends at 393 x 852 (49 slots, 21 anchors; %s)" % "; ".join(off.slice(0, 5)), off.is_empty() and t0.slots.size() == 49 and sheet.size() == 49
		and t0.anchors.size() == 21 and anchors.size() == 21 and t0.motion.grow(0.01).encloses(mo) and t0.motion.size.x - mo.size.x < 1.0 and t0.motion.size.y - mo.size.y < 6.0
		and t0.table_y == 572.0 and t0.mid == 426.0 and Room.slot_of(t0, "table_top").src == Room.ART + "table_top.png" and Room.slot_of(t0, "dice_five").turn == -14.0)
	# a build without Test notes (Ben, 2026-11-30): the two links centered as a pair, the same gap between the words; no
	# third link or anchor; every other slot as it was (the sheet's own line, from blockout_table.py)
	var p0: Dictionary = Room.layout(59.0, 34.0, 852.0, false)
	var pair_off := []
	for name in sheet:
		var sl: Dictionary = Room.slot_of(p0, name)
		var w: Array = sheet[name]
		if name == "ui_test_notes" or name == "ui_test_notes_label":
			if not sl.is_empty():
				pair_off.append("%s is there" % name)
			continue
		if name == "ui_how_to_play":
			w = [57.775, 752, 142.875, 44]
		elif name == "ui_last_match_log":
			w = [200.65, 752, 134.575, 44]
		elif name == "ui_how_to_play_label":
			w = [77.213, 756, 104, 20]
		elif name == "ui_last_match_label":
			w = [215.938, 756, 104, 20]
		if sl.is_empty() or absf(sl.rect.position.x - w[0]) > 0.01 or absf(sl.rect.position.y - w[1]) > 0.01 or absf(sl.rect.size.x - w[2]) > 0.01 or absf(sl.rect.size.y - w[3]) > 0.01:
			pair_off.append("%s %s" % [name, str(sl.get("rect", "missing"))])
	var pl0: Rect2 = Room.slot_of(p0, "ui_how_to_play").rect
	var pl1: Rect2 = Room.slot_of(p0, "ui_last_match_log").rect
	# centered: the pair's tap areas are as far from the left edge as from the right and meet between the words, and the
	# words are as far apart as in the three-link row (the same gap between them)
	check("room, a build without Test notes: HOW TO PLAY and LAST MATCH centered as a pair with the three-link row's gap between the words, no third link, every other slot as it was (47 slots, 20 anchors; %s)" % "; ".join(pair_off.slice(0, 4)),
		pair_off.is_empty() and p0.slots.size() == 47 and p0.anchors.size() == 20 and not p0.anchors.has("link 2")
		and absf((pl0.position.x + pl1.end.x) / 2.0 - 196.5) < 0.001 and absf(pl0.end.x - pl1.position.x) < 0.001
		and (p0.anchors["link 0"] - Vector2(129.213, 774)).length() < 0.01 and (p0.anchors["link 1"] - Vector2(267.938, 774)).length() < 0.01
		and absf((p0.anchors["link 1"].x - p0.anchors["link 0"].x) - (Room.LINK_MID[1] - Room.LINK_MID[0])) < 0.01)
	# the sheet's lines for each size, in that device's own points: the table's far edge, Play's tap area (w, h, top: grown
	# past the sheet's to take in the dice at rest, turned, since 2026-12-03), the
	# three links (w, w, w, h, top), the wicks (left, right), the crown, the title's bottom
	var lines := {"iphone": [572, 180, 48, 704, 120, 135, 107, 44, 752, 412, 473, 202, 196], "iphone17": [588, 184, 49, 723, 123, 138, 109, 45, 772, 425, 487, 210, 202],
		"iphone_max": [647, 202, 54, 794, 134, 151, 119, 49, 848, 468, 536, 233, 215]}
	for device in TableScreen.SUPPORTED:
		var d: Dictionary = TableScreen.DEVICES[device]
		var u: float = d.w / 393.0
		var tb: Dictionary = Room.layout(d.t / u, d.b / u, d.h / u)
		var play: Rect2 = Room.slot_of(tb, "ui_play").rect
		var l0: Rect2 = Room.slot_of(tb, "ui_how_to_play").rect
		var l1: Rect2 = Room.slot_of(tb, "ui_last_match_log").rect
		var l2: Rect2 = Room.slot_of(tb, "ui_test_notes").rect
		var got := [tb.table_y * u, play.size.x * u, play.size.y * u, play.position.y * u, l0.size.x * u, l1.size.x * u, l2.size.x * u, l0.size.y * u, l0.position.y * u,
			tb.anchors["wick left"].y * u, tb.anchors["wick right"].y * u, tb.anchors["crown"].y * u, Room.slot_of(tb, "ui_title").rect.end.y * u]
		var diff := []
		for i in got.size():
			if absf(got[i] - lines[device][i]) > 0.5001:
				diff.append("%d: %.1f, sheet %d" % [i, got[i], lines[device][i]])
		# what the layout must hold at every supported size: everything tapped is 44 points or more each way, below the
		# screen's middle and above the safe bottom; the left flame is above the middle (the right one may be below: Ben,
		# 2026-11-30); the title ends above the Master's eyes; the links meet without a gap or an overlap
		var rules := []
		for nm in ["ui_play", "ui_how_to_play", "ui_last_match_log", "ui_test_notes"]:
			var r: Rect2 = Room.slot_of(tb, nm).rect
			if r.size.x * u < 44.0 or r.size.y * u < 44.0 or r.position.y < tb.mid or r.end.y > d.h / u - d.b / u + 0.001 or r.position.x < 0.0 or r.end.x > 393.0:
				rules.append("%s %s" % [nm, str(r)])
		if tb.anchors["wick left"].y >= tb.mid:
			rules.append("the left wick below the middle")
		# Stage 11b (Ben's card "Separate them (Rec.)"): no die's middle is in Play's tap area, which is PLAY's frame alone
		for dd in Room.DICE:
			if play.has_point(Room.die_bounds(dd, tb.table_y).get_center()):
				rules.append("%s in Play's tap area" % dd[0])
		if absf(l0.end.x - l1.position.x) > 0.001 or absf(l1.end.x - l2.position.x) > 0.001:
			rules.append("the links do not meet")
		if Room.slot_of(tb, "ui_title").rect.position.y < d.t / u or Room.slot_of(tb, "ui_version").rect.end.y > d.h / u - d.b / u + 0.001:
			rules.append("the title or the version outside the safe area")
		# the same rules for the two links of a build without Test notes
		var tp: Dictionary = Room.layout(d.t / u, d.b / u, d.h / u, false)
		for nm in ["ui_how_to_play", "ui_last_match_log"]:
			var r: Rect2 = Room.slot_of(tp, nm).rect
			if r.size.x * u < 44.0 or r.size.y * u < 44.0 or r.position.y < tp.mid or r.end.y > d.h / u - d.b / u + 0.001 or r.position.x < 0.0 or r.end.x > 393.0:
				rules.append("without Test notes: %s %s" % [nm, str(r)])
		if absf(Room.slot_of(tp, "ui_how_to_play").rect.end.x - Room.slot_of(tp, "ui_last_match_log").rect.position.x) > 0.001:
			rules.append("without Test notes: the links do not meet")
		check("room at %s: the sheet's numbers for this size (%s), every tap area 44 points or more, below the middle, in the safe area, every die inside Play's (%s)" % [device, "; ".join(diff), "; ".join(rules)], diff.is_empty() and rules.is_empty())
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
		check("room at %s: the menu's first child is the room, on screen, laid out from this phone's safe top and bottom" % device, h.main_menu.get_child(0) == room and room.get_script() == Room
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
		check("room at %s: every room slot is a node of its name at its rect, with its depth, blend and turn, drawn in the table's order, and no picture is missing (%d slots; %s; missing %s)" % [device, n_room, "; ".join(bad.slice(0, 4)), str(room.missing)],
			bad.is_empty() and n_room == 44 and order == sorted and room.missing.is_empty() and room.rigs.table_top.get_index() > room.rigs.master.get_index()
			# the title behind the Master; PLAY on the table, under its pools, the candles and the dice; the three links after
			# the vignette, so it does not darken them (Ben, 2026-12-01: "Lift edge darkening"), and nothing after them
			and room.rigs.ui_title.get_index() < room.rigs.master.get_index() and room.rigs.ui_play_label.get_index() > room.rigs.table_top.get_index()
			and room.rigs.ui_play_label.get_index() < room.rigs.table_light.get_index() and room.rigs.table_light.get_index() < room.rigs.dice_five.get_index()
			and room.rigs.ui_how_to_play_label.get_index() == room.rigs.fx_room_top.get_index() + 1 and room.rigs.ui_last_match_label.get_index() == room.rigs.fx_room_top.get_index() + 2
			and room.rigs.ui_test_notes_label.get_index() == room.rigs.fx_room_top.get_index() + 3 and room.rigs.ui_test_notes_label.get_index() == room.stage.get_child_count() - 1)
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
		check("room at %s: the Master's sway, breath and rise stay inside his motion box %s, his foot 100 points or more under the table's far edge (%s)" % [device, str(room.table.motion), "; ".join(out)], out.is_empty())
		var ui_bad := []
		var o: Vector2 = h.global_position
		for pair in [["play", "ui_play"], ["main_rules", "ui_how_to_play"], ["last_log", "ui_last_match_log"], ["notes", "ui_test_notes"]]:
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
		check("room at %s: Play's tap area, How to play, Last match and Test notes at their rects, 44 points or more, in the safe area, below the middle, no boxes; Last match off with no last match; no tap area has words of its own (%s)" % [device, "; ".join(ui_bad)],
			ui_bad.is_empty() and h.btn.last_log.disabled and h.btn.play.text == "" and h.btn.main_rules.text == "" and h.btn.last_log.text == "" and h.btn.notes.text == "")
		# the lettering (Ben, 2026-11-30: "A, gilded"): painted pieces in the room's slots. Each piece's picture is its
		# slot's rect with the bleed, its file has that shape, and its mask is a file of the same size beside it
		var letter_bad := []
		var link_keys := ["main_rules", "last_log", "notes"]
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
				letter_bad.append("%s: not lit by the lettering's shader" % nm)
			# the glint looks toward the two wicks, from the picture's own corner
			if (lt.mat.get_shader_parameter("c0") - (room.table.anchors["wick left"] - sl.rect.position + Vector2.ONE * Room.LETTER_BLEED)).length() > 0.001 or lt.mat.get_shader_parameter("glint") != Room.GLINT or lt.mat.get_shader_parameter("level0") != 1.0 or not room.letter_mats.has(lt.mat):
				letter_bad.append("%s: its glint" % nm)
			var is_link: bool = Room.LABELS.has(nm)
			# what a press moves turns about the piece's tap area's center; the title is not tapped
			var tap: String = Room.LETTER_TAP.get(nm, "")
			if lt.tap != tap or (tap != "" and (lt.look.pivot_offset - (Room.slot_of(room.table, tap).rect.get_center() - sl.rect.position)).length() > 0.001) or (nm == "ui_title") != (tap == ""):
				letter_bad.append("%s: its press does not turn about its tap area's center" % nm)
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
			letter_bad.append("the title ends under the Master's eyes, or PLAY is outside its tap area")
		# the shine is measured across PLAY's inked width, read from the file: inside the picture and narrower than it
		var inked: Rect2 = room.letters.ui_play_label.pic.get_meta("inked", Rect2())
		var play_mat: ShaderMaterial = room.letters.ui_play_label.mat
		if inked.size.x <= 0.0 or inked.size.x >= room.letters.ui_play_label.pic.size.x or inked.position.x <= 0.0 or play_mat.get_shader_parameter("shine_left") != inked.position.x or play_mat.get_shader_parameter("shine_wide") != inked.size.x:
			letter_bad.append("the shine's width is not PLAY's inked width (%s)" % str(inked))
		var vr: Rect2 = Room.slot_of(want, "ui_version").rect
		if h.menu_version.text != "Version %s" % h.Version.VERSION or (h.menu_version.get_global_rect().position - vr.position * kp).length() > 1.0 or h.menu_version.get_theme_color("font_color") != h.VERSION_INK:
			letter_bad.append("the version (its words, its place, or not its own color)")
		# the version: EB Garamond at 13 points (Ben, 2026-11-30)
		var vf: Font = h.menu_version.get_theme_font("font")
		if not (vf is FontVariation and (vf.base_font == h.GARAMOND_FILE or (vf.base_font is FontVariation and vf.base_font.base_font == h.GARAMOND_FILE))) or absf(h.menu_version.get_theme_font_size("font_size") - h.VERSION_PT * kp) > 0.75 or h.VERSION_PT != 13.0:
			letter_bad.append("the version is not EB Garamond 13 pt (%d units)" % h.menu_version.get_theme_font_size("font_size"))
		check("room at %s: the title, PLAY and the three links are painted pieces in their slots, each picture its slot's rect with the bleed, its file that shape, its mask beside it, lit by the lettering's shader; the links centered on their anchors over the rule and ornament (the off link dimmed, with none); the version live text at its place (%s)" % [device, "; ".join(letter_bad.slice(0, 4))],
			letter_bad.is_empty() and room.letters.size() == 5 and Room.LINK_OFF_DIM < 1.0 and Room.LINK_OFF_DIM > 0.0 and Room.LETTER_BLEED > 0.0)
		# nothing moves between states (requirement 46): every tap area and every piece of lettering has the same rect with
		# or without a last match. Test notes is a switch of the build (set here as a build sets it, before the menu is
		# drawn): on, three links; off, the two centered as a pair, and Play, the title and the version where they were
		var moved := []
		var first := {}
		var first_pair := {}
		for st in [[false, true], [true, true], [false, false], [true, false]]:
			TableScreen.test_notes = st[1]
			h.last_log = h.log if st[0] else null
			h._refresh()
			await frames()
			var want_b: Dictionary = Room.layout(d.t / u, d.b / u, tall_of(device) / kp, st[1])
			# a painted piece's rect is where its picture is drawn, in the room's own pixels
			var now := {"title": h.room.letters.ui_title.pic.get_global_rect(), "PLAY": h.room.letters.ui_play_label.pic.get_global_rect(), "version": h.menu_version.get_global_rect()}
			var key_i := 0
			for key in ["play", "main_rules", "last_log", "notes"]:
				if h.btn.has(key):
					now["tap " + key] = h.btn[key].get_global_rect()
				if key != "play":
					if h.room.letters.has(Room.LABELS[key_i]):
						now["word " + key] = h.room.letters[Room.LABELS[key_i]].pic.get_global_rect()
					key_i += 1
			if first.is_empty():
				first = now
			if not st[1] and first_pair.is_empty():
				first_pair = now
			# against the same build's first state: everything; against the other build: all but the links
			var base: Dictionary = first if st[1] else first_pair
			for key in ["tap play", "tap main_rules", "tap last_log", "word main_rules", "word last_log", "title", "PLAY", "version"] + (["tap notes", "word notes"] if st[1] else []):
				if not now.has(key) or (now[key].position - base[key].position).length() > 0.01 or (now[key].size - base[key].size).length() > 0.01:
					moved.append("%s: %s is %s, was %s" % [str(st), key, str(now.get(key, "missing")), str(base[key])])
			for key in ["tap play", "title", "PLAY", "version"]:
				if (now[key].position - first[key].position).length() > 0.01 or (now[key].size - first[key].size).length() > 0.01:
					moved.append("%s: %s differs between the two builds" % [str(st), key])
			if now.has("tap notes") != st[1] or h.room.letters.has("ui_test_notes_label") != st[1] or h.btn.last_log.disabled == st[0] or h.room.letters.ui_last_match_label.rule.visible != st[0] or h.room.links_off.has("ui_last_match_label") == st[0] or can_tap("last_log") != st[0]:
				moved.append("%s: the wrong links are on" % str(st))
			# each link's tap area at this build's rect, its word centered on this build's anchor, the room laid out the same
			var link_keys_b := ["main_rules", "last_log", "notes"]
			for i in (3 if st[1] else 2):
				var lr: Rect2 = Room.slot_of(want_b, Room.LINKS[i]).rect
				var lg: Rect2 = now["tap " + link_keys_b[i]]
				if (lg.position - lr.position * kp).length() > 1.0 or (lg.size - lr.size * kp).length() > 1.0 or absf(now["word " + link_keys_b[i]].get_center().x / h.room.stage.scale.x - want_b.anchors["link %d" % i].x) > 0.01:
					moved.append("%s: link %d at %s, not %s" % [str(st), i, str(lg), str(Rect2(lr.position * kp, lr.size * kp))])
				if lg.size.x < 44.0 * kp - 0.5 or lg.size.y < 44.0 * kp - 0.5 or not Rect2(o, h.size).grow(0.5).encloses(lg):
					moved.append("%s: link %d under 44 points or outside the safe area" % [str(st), i])
			if h.room.notes != st[1] or Room.slot_of(h.room.table, "ui_test_notes").is_empty() == st[1]:
				moved.append("%s: the room's own table is the other build's" % str(st))
			if not st[1]:
				var pair_mid: float = (now["tap main_rules"].position.x + now["tap last_log"].end.x) / 2.0
				if absf(pair_mid - 1080.0 / 2.0) > 1.0:
					moved.append("%s: the pair is centered on %.1f, not the screen's middle" % [str(st), pair_mid])
		TableScreen.test_notes = true
		h.last_log = null
		h._refresh()
		check("room at %s: with or without a last match nothing moves, in a build with Test notes (three links) and in one without (HOW TO PLAY and LAST MATCH centered as a pair on the screen's middle, the same two pieces; Play, the title and the version where they were); Last match is on only with a last match, Test notes there only when on (%s)" % [device, "; ".join(moved.slice(0, 3))], moved.is_empty())
		var marks_bad := []
		for name in room.marks:
			if (room.anchor_at(name) - room.table.anchors[name] * room.k).length() > 0.5:
				marks_bad.append(name)
		check("room at %s: the 18 room anchors are nodes at their places (%s)" % [device, ", ".join(marks_bad)], marks_bad.is_empty() and room.marks.size() == 18 and room.marks.has("dice skull") and not room.marks.has("link 0"))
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
	var gm: ShaderMaterial = room.nodes.window_pride_glass.get_child(0).material
	var bm: ShaderMaterial = room.nodes.window_pride_backing.get_child(0).material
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
	check("room, the light: the glass at %.2f of its light and the backing at %.2f, both sinking to black from %.2f of the window's height; the Master at %.2f away from the candles, and lit from below over his picture's level from his eyes (none) down to the table's far edge (the most); a contact shadow under each candle's base; the table's pools, the dice's (0.5) over the candles' (0.2), added; a shadow under each die; the vignette; the two candle-lit materials at level 1 in the still frame" % [Room.WINDOW_DIM, Room.BACKING_DIM, Room.WINDOW_FADE, Room.MASTER_DIM],
		gm.get_shader_parameter("dim") == Room.WINDOW_DIM and Room.WINDOW_DIM < 1.0 and gm.get_shader_parameter("fade_from") == Room.WINDOW_FADE and bm.get_shader_parameter("fade_from") == Room.WINDOW_FADE
		and bm.get_shader_parameter("dim") == Room.BACKING_DIM and mm.get_shader_parameter("dim") == Room.MASTER_DIM and Room.MASTER_DIM < 1.0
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
	check("room, the links' gains: one for each of the three links, from 1 to %.1f (%s)" % [Room.LINK_GAIN_MOST, str(Room.LINK_GAIN)], gains_ok)
	# the camera's offset is a fraction of a point; the engine rounds a Control's drawn origin to a whole unit while its
	# viewport snaps Controls to pixels, so the room's viewport must not (the window's keeps the default). Headless draws
	# nothing: the drawn pixels are measured by tools/room_shots.gd -- snap=1 (build/room_shots/snap_check.txt).
	room.clock = 2.0
	room._apply()
	var rig_at: Vector2 = room.rigs.master.position
	var want_at: Vector2 = room.cam * 0.4
	check("room: a rig follows a fractional camera offset (the master's rig at %s for a camera at %s), and the room's viewport does not snap Controls to whole units (the window's still does)" % [str(rig_at), str(room.cam)],
		not room.vp.gui_snap_controls_to_pixels and root.gui_snap_controls_to_pixels and (rig_at - want_at).length() < 0.0001
		and absf(rig_at.x - roundf(rig_at.x)) > 0.05 and absf(rig_at.y - roundf(rig_at.y)) > 0.05)
	# the camera's rule: the drift by depth (the table and what stands on it do not drift, the arcade most)
	var c_mid := Vector2(Room.W / 2.0, room.size.y / room.k / 2.0)
	var still_rigs := true
	for nm in ["table_top", "table_light", "ui_play_label", "ui_how_to_play_label", "ui_last_match_label", "ui_test_notes_label", "candle_left_body", "candle_right_flame", "dice_five", "dice_two", "dice_skull", "fx_front", "fx_room_top"]:
		still_rigs = still_rigs and room.rigs[nm].position == Vector2.ZERO and room.rigs[nm].scale == Vector2.ONE
	check("room, the drift: a depth 0 slot does not move (the table, and PLAY and the links on it), a depth 1 slot moves by the whole drift %s (the arcade, and the title with it), the Master by 0.4 of it" % str(room.cam),
		still_rigs and room.cam.length() > 1.0 and (room.rigs.back.position - room.cam).length() < 0.0001 and (room.rigs.window_pride_glass.position - room.cam).length() < 0.0001
		and (room.rigs.ui_title.position - room.cam).length() < 0.0001 and Room.TITLE_DEPTH == 1.0)
	# ... the push-in at its full: by 1 minus depth, about the screen's center
	room.push_at = room.clock - Room.PUSH_S
	room._apply()
	var z0: float = room.rigs.table_top.scale.x
	var zm: float = room.rigs.master.scale.x
	check("room, the push-in at its full: the table (depth 0) grows by %.3f about the screen's center, the arcade (depth 1) not at all, the Master by 0.6 of it (%.4f)" % [z0 - 1.0, zm],
		room.push == 1.0 and absf(z0 - (1.0 + Room.PUSH)) < 0.00001 and (room.rigs.table_top.position - c_mid * (1.0 - z0)).length() < 0.0001
		and room.rigs.back.scale == Vector2.ONE and (room.rigs.back.position - room.cam).length() < 0.0001
		and room.rigs.ui_title.scale == Vector2.ONE and room.rigs.ui_play_label.scale == room.rigs.table_top.scale and room.rigs.ui_play_label.position == room.rigs.table_top.position
		and absf(zm - (1.0 + Room.PUSH * 0.6)) < 0.00001 and (room.rigs.master.position - (c_mid * (1.0 - zm) + room.cam * 0.4)).length() < 0.0001)
	room.push_at = -1.0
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
				thin.append("table_top: not its file's shape")
			var travel: float = Room.DRIFT * sl.depth + Room.SHAKE
			var top_free: bool = sl.name == "table_top" or sl.name == "table_light"   # its far edge is its own top
			if art.position.x > -travel + 0.001 or art.position.x + art.size.x < sl.rect.size.x + travel - 0.001 or art.position.y + art.size.y < sl.rect.size.y + travel - 0.001 or (not top_free and art.position.y > -travel + 0.001) or (top_free and art.position.y != 0.0):
				thin.append(sl.name)
	check("room: every full-screen slot's picture reaches past its rect by its travel (drift by depth, plus the shake); the table's far edge is its own top, and its painted top is there in its file's shape (%s)" % ", ".join(thin), thin.is_empty() and room.table_pic != null and room.nodes.table_top.get_child(0) == room.table_pic)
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
	check("Reduce Motion: only the engine's 1 is on; 0 and -1 (unknown, every iPhone) are off; read here as %s from the engine's %d" % [read_now, answer],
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
	check("menu, motion on: the lettering starts at alpha 0 and fades in on the room's clock (%.2f)" % room.text_alpha(), room.text_alpha() == 0.0 and room.play_alpha() == 0.0 and room.fade_at == room.clock and h.menu_version.modulate.a == 0.0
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
	check("room, motion on: the clock runs (%.2f s), the dust emits, the Master, the camera and the flames move; the table, the candles' bodies and the dice do not; the candles' pools and the light on the Master follow the flames" % room.clock, room.clock > 0.1 and room.running and room.dust.emitting and moved and table_still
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
	check("room: the glow switch turns HDR 2D and glow on for the room's viewport only, and off again", glow_on and not room.vp.use_hdr_2d and room.env_node == null and not root.use_hdr_2d)
	# Play: at once while nothing may move; with motion on, after the camera's push-in
	tap("play")
	check("room, nothing may move: Play opens Sin selection at once", not h.main_menu.visible and can_tap("deal") and room.push_at < 0.0)
	h.main_menu.visible = true
	h.animate = true
	h.reduce_motion = false
	h._refresh()
	await create_timer(0.05).timeout
	tap("play")
	check("room, motion on: Play starts the push-in and the menu stays for it", h.main_menu.visible and room.push_at >= 0.0 and not can_tap("deal"))
	await create_timer(Room.PUSH_S + 0.2).timeout
	check("room: after the push-in the menu is gone, Sin selection is up, and the room is neither drawn nor moved", not h.main_menu.visible and can_tap("deal") and not room.active and not room.running and room.clock == 0.0
		and room.vp.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	h.animate = false


## A touch going down or coming up, and a finger's move while it is down, at a place on screen: through the viewport,
## so the button under it gets it as on a phone.
func touch(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e, true)


func slide(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = at
	e.global_position = at
	root.push_input(e, true)


## The pressed look of one of the main menu's four tappable things, read from what is drawn: [light, scale, dip in
## points]. Its painted piece in the room (the light is its material's, by the headroom rule, never its modulate). Play:
## each die's picture must be as bright and as small (else -1s). A link: its rule and ornament must move with the word
## (they share what is moved) and be as much brighter.
func press_seen(key: String) -> Array:
	var room = h.room
	var lt: Dictionary = room.letters[{"play": "ui_play_label", "main_rules": "ui_how_to_play_label", "last_log": "ui_last_match_label", "notes": "ui_test_notes_label"}[key]]
	var out := [float(lt.mat.get_shader_parameter("light")), lt.look.scale.x, lt.look.position.y]
	if lt.pic.modulate != Color.WHITE or absf(lt.look.scale.y - out[1]) > 0.0001:
		return [-1.0, -1.0, -1.0]
	if key == "play":
		# Stage 11b (Ben's card "Separate them (Rec.)"): only the word and its gold frame are pressed; the dice stay at rest
		if not dice_at_rest() or lt.look.get_node_or_null("frame") == null:
			return [-1.0, -1.0, -1.0]
		return out
	if lt.rule.get_parent() != lt.look or absf(lt.rule.modulate.r - h.Room.RULE_TINT * out[0]) > 0.0001 or lt.rule.modulate.r > 1.0:
		return [-1.0, -1.0, -1.0]
	return out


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
	var things := [["play", "ui_play"], ["main_rules", "ui_how_to_play"], ["last_log", "ui_last_match_log"], ["notes", "ui_test_notes"]]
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
	check("press: each die's picture has the die shader (its light 1 at rest, the press's 1.25 its full, leaning %.2f toward the candles' color), which keeps a pixel's color at the screen's limit (%s)" % [Room.PRESS_WARM, ", ".join(die_bad)],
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
	check("press: each painted piece has the lettering's shader (its light 1 at rest, the press's 1.25 its full, leaning %.2f toward the candles' color), which gives the press and the glint only the room a pixel has, and lets the shine alone past that (%s)" % [Room.PRESS_WARM, ", ".join(letter_bad)],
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
				bad.append("play down: the frame's tone %.3f, not the kit's pressed %.2f" % [fm.r, Kit.PRESSED])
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
	check("press, motion on: a touch down dips each thing 2 points, shrinks it to 0.97 about its tap area's center and is 25%% brighter, in that call, asking once; the dice stay still (Stage 11b); let go, it eases out and is exactly at rest 0.12 s later (%s)" % "; ".join(bad.slice(0, 4)),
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
	check("press, Reduce Motion on: a tap on Play asks for the press's sound and 10 ms haptic, then at the release the throw's 25 ms haptic and the roll's sound, with no throw: the menu goes at once (%s)" % str(fed_seen),
		held_room and fed_seen == [["press", 10, 0.0], ["", 25, 0.0], ["dice_roll", 0, 0.0]] and not h.main_menu.visible and room.push_at == -1.0 and h.menu_block == null)
	h.reduce_motion = false
	h.animate = false
	h._refresh()
	TableScreen.fake_device = ""


## Is every die exactly at rest: its picture at its slot's rect and turn, its own size and light, its shadow under it?
func dice_at_rest() -> bool:
	var room = h.room
	for nm in room.dice_pics:
		var pic: Control = room.dice_pics[nm]
		var shade: Control = room.nodes[nm].get_child(0)
		if pic.position != Vector2.ZERO or pic.rotation != 0.0 or pic.scale != Vector2.ONE or pic.modulate != Color.WHITE or pic.material.get_shader_parameter("light") != 1.0:
			return false
		if shade.position != Vector2(shade.get_meta("rest")) or shade.scale != Vector2.ONE or shade.modulate.a != 1.0:
			return false
	return true


## Every die where it rests (place, turn, size, its shadow's place and size), whatever its light: the dice never move on
## the menu before Play (Stage 11a), only come out of the dark in the entrance.
func dice_placed() -> bool:
	var room = h.room
	for nm in room.dice_pics:
		var pic: Control = room.dice_pics[nm]
		var shade: Control = room.nodes[nm].get_child(0)
		if pic.position != Vector2.ZERO or pic.rotation != 0.0 or pic.scale != Vector2.ONE or pic.modulate != Color.WHITE:
			return false
		if shade.position != Vector2(shade.get_meta("rest")) or shade.scale != Vector2.ONE:
			return false
	return true


## Each die's light and its shadow's strength now (both 1 at rest; the entrance brings them up from 0 with the pool).
func dice_up() -> Array:
	var out := []
	for nm in h.room.dice_pics:
		out.append([float(h.room.dice_pics[nm].material.get_shader_parameter("light")), h.room.nodes[nm].get_child(0).modulate.a])
	return out


## Where a die's picture is now (its center), in the room's points: on the table, so before the camera's push-in.
func die_drawn(nm: String) -> Vector2:
	var pic: Control = h.room.dice_pics[nm]
	return (h.room.rigs[nm].get_global_transform().affine_inverse() * pic.get_global_transform()) * pic.pivot_offset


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
	check("pause: the home room's Master is bowing before the Sin pick (frame %d at %.1f s)" % [f_home, room.clock], room.running and f_home == int(2.0 * room.bow_fps) % room.master_frames and f_home > 0)
	h._play_now()
	tap("pick")
	pr.set_process(false)
	var f_pick: int = pr.master_frame()
	var c0: float = pr.clock
	check("pause: the Sin pick open, its room shows the Master on the home room's frame (%d, home %d), paused, and the home room is off behind it" % [f_pick, f_home],
		h.pick_card.is_visible_in_tree() and pr.running and pr.bow_paused and f_pick == f_home and not room.active and not room.running)
	var held := []
	for i in 6:
		pr._process(0.37)
		held.append(pr.master_frame())
	var region: Vector2 = pr.nodes.master.get_child(0).texture.region.position
	var cell: Vector2 = pr.nodes.master.get_child(0).texture.region.size
	check("pause: 2.2 s on, the Sin pick's Master holds his frame (%s) and the atlas shows it, while its clock and candles go on (%.2f s)" % [str(held), pr.clock - c0],
		held.all(func(f): return f == f_home) and region == Vector2((f_home % 6) * cell.x, floori(f_home / 6.0) * cell.y) and pr.clock - c0 > 2.2 and room.master_frame() == f_home)
	tap("pick_back")
	h.to_main_menu()
	await frames(1)
	room.set_process(false)
	var back: int = room.master_frame()
	room._process(0.5)
	var on: int = room.master_frame()
	check("pause: the Sin pick closed and the menu back, the home room's Master goes on from the held frame (%d, then %d 0.5 s on), no entrance" % [back, on],
		room.running and not pr.active and back == f_home and on == (f_home + int(0.5 * room.bow_fps)) % room.master_frames and not room.entering())
	h.animate = false
	h._refresh()


func test_motion() -> void:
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
			room.letters.ui_test_notes_label.mat.get_shader_parameter("alpha"), room.letters.ui_how_to_play_label.rule.modulate.a, h.menu_version.modulate.a, room.letters.ui_play_label.mat.get_shader_parameter("alpha")]
	var lights := func() -> Array:
		return [room.glow_mats[0].get_shader_parameter("level"), room.glow_mats[1].get_shader_parameter("level"), room.table_mat.get_shader_parameter("level0"), room.table_mat.get_shader_parameter("level1"),
			room.master_mat.get_shader_parameter("level0"), room.master_mat.get_shader_parameter("level1"), room.master_mat.get_shader_parameter("own"), room.table_mat.get_shader_parameter("dice_on"),
			room.nodes.candle_left_body.modulate.r, room.nodes.candle_right_body.modulate.r, room.table_pic.modulate.r, room.nodes.haze_dust.modulate.a] + room.window_mats.map(func(m): return m.get_shader_parameter("shown"))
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
		return not room.entering() and now.flame == [1.0, 1.0] and now.lit == [1.0, 1.0] and now.master == 1.0 and now.ambient == 1.0 and now.pool == 1.0 and all_one.call(lights.call().slice(6))
	check("motion, held (headless, as with Reduce Motion or still): the clock at zero, the entrance skipped and used up, every light level at its end (%s), the lettering there (%s), the flames their size, the dice at rest, no shine, no sound asked for" % [str(lights.call()), str(lettering.call())],
		room.hold and not room.running and room.clock == 0.0 and room.enter_at == -1.0 and not room.entering() and all_one.call(lights.call()) and all_one.call(lettering.call())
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
		room.set_process(false)   # the test moves the clock itself, through the room's own _process
	var go := func(to: float) -> void: room._process(to - room.clock)
	cold.call()
	var start: Array = lights.call()
	var dark_dice: bool = dice_placed() and dice_up().all(func(a): return a == [0.0, 0.0])
	check("entrance, 0.00: everything is dark, the stained glass masked out (its glass and the light behind it): no flame, glow, pool or candle light, the Master's own light at 0, the candles' bodies, the table's surface and the haze and dust dark with the flames, the dice dark where they rest (their light and shadows at 0), no lettering (%s; %s; %s)" % [str(start), str(dice_up()), str(lettering.call())],
		room.entering() and room.enter_at == 0.0 and room.clock == 0.0 and room.enter_now().flame == [0.0, 0.0]
		and room.nodes.candle_left_flame.scale.length() < 0.001 and room.nodes.candle_right_flame.scale.length() < 0.001   # a Control's scale is never exactly zero (the engine keeps it a hair over)
		and all_zero.call(start.slice(0, 8)) and dark_dice and all_zero.call(lettering.call())
		and all_zero.call(start.slice(8)) and room.fade_at == -1.0
		and room.nodes.window_pride_glass.get_child(0).material.get_shader_parameter("dim") == Room.WINDOW_DIM and room.nodes.window_pride_glass.modulate == Color.WHITE)
	var fl: Array = Room.ENTER_FLAMES
	go.call(lerpf(fl[0][0], fl[0][1], 0.8))   # four fifths through the left flame's rise: past its top, the overshoot
	var over: float = room.enter_now().flame[0]
	go.call(fl[0][1])
	var f45: Dictionary = room.enter_now()
	go.call(fl[1][1])
	var f70: Dictionary = room.enter_now()
	check("entrance, %.2f to %.2f the left flame lights from its wick with a small overshoot (%.3f four fifths through), then %.2f to %.2f the right; each one's glow, pool and light on the Master rise with it" % [fl[0][0], fl[0][1], over, fl[1][0], fl[1][1]],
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
	# with the other lights to its rest at LIGHTS_FULL, sine; every window's glass and backing alike
	var shown := func() -> Array: return room.window_mats.map(func(m): return m.get_shader_parameter("shown"))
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
	check("entrance, the stained glass masked out until %.2f (the left flame's start), then up to its rest by %.2f (the lights full), sine; all %d of the windows' glass and backing (%s)" % [eg[0], eg[1], room.window_mats.size(), str(glass)],
		not glass.has(false) and room.window_mats.size() == Room.SINS.size() * 2 and eg[0] == Room.ENTER_FLAMES[0][0] and eg[1] == Room.LIGHTS_FULL and eg[0] > 0.0)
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
	# the lights full at LIGHTS_FULL, a beat (BEAT_S) with nothing coming in, then the dice come out of the dark where they
	# rest, with their pool, DICE_AT to DICE_IN, sine; nothing rolls in and no sound is asked for (Stage 11a)
	var beat := []
	go.call(Room.LIGHTS_FULL - 0.01)
	beat.append(room.master_mat.get_shader_parameter("own") < 1.0 and cues.is_empty())
	go.call(Room.LIGHTS_FULL + 0.01)
	var lit_now: Dictionary = room.enter_now()
	beat.append(room.master_mat.get_shader_parameter("own") == 1.0 and lit_now.flame == [1.0, 1.0] and lit_now.lit == [1.0, 1.0] and lit_now.master == 1.0 and lit_now.ambient == 1.0 and cues.is_empty())
	go.call(Room.DICE_AT - 0.001)
	beat.append(dice_placed() and dice_up().all(func(a): return a[0] < 0.001 and a[1] < 0.001) and cues.is_empty() and room.enter_now().pool < 0.001 and lettering.call()[0] == 0.0)
	go.call((Room.DICE_AT + Room.DICE_IN) / 2.0)
	beat.append(dice_placed() and dice_up().all(func(a): return absf(a[0] - 0.5) < 0.0001 and absf(a[1] - 0.5) < 0.0001) and absf(room.table_mat.get_shader_parameter("dice_on") - 0.5) < 0.0001 and cues.is_empty())
	var placed_all := true
	var t_up: float = Room.DICE_AT
	while t_up < Room.DICE_IN + 0.2:   # every step of their coming up: never anywhere but at rest
		go.call(t_up)
		placed_all = placed_all and dice_placed()
		t_up += 0.01
	go.call(Room.DICE_IN + 0.001)
	beat.append(dice_at_rest() and room.table_mat.get_shader_parameter("dice_on") == 1.0 and cues.is_empty() and placed_all)
	check("entrance, the lights full at %.2f, a beat of %.2f s, then %.2f to %.2f the dice come out of the dark where they rest with their pool (half way at the middle, sine), never moving, and no sound (%s)" % [Room.LIGHTS_FULL, Room.BEAT_S, Room.DICE_AT, Room.DICE_IN, str(beat)],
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
	check("entrance, %.2f to %.2f the title, links and version fade in, %.2f to %.2f PLAY, the last thing; at %.2f it is over and every level is at its end; then the first shine crosses PLAY (%s)" % [Room.ENTER_TEXT[0], Room.ENTER_TEXT[1], Room.ENTER_PLAY[0], Room.ENTER_PLAY[1], e, str(text)],
		not text.has(false) and text.size() == 5 and cues.is_empty() and absf(Room.ENTER_PLAY[0] - (Room.ENTER_TEXT[0] + Room.ENTER_TEXT[1]) / 2.0) < 0.000001 and Room.ENTER_TEXT[0] > Room.DICE_IN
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
		if not dice_at_rest():
			moved += 1
		if absf(t_idle - (e + 22.5)) < 0.017:
			room.touched()
		t_idle += 1.0 / 30.0
	idle.append(moved == 0 and cues.is_empty())
	go.call(e + 5.50 + 0.55)
	idle.append(absf(room.shine_pos() - 0.5) < 0.0001 and dice_at_rest())
	go.call(e + 11.00 + 0.55)
	idle.append(absf(room.shine_pos() - 0.5) < 0.0001 and dice_at_rest() and cues.is_empty())
	check("idle, from the entrance's end (%.2f): 45 s looked at every 1/30 s, a touch half way: the dice still and lit at rest on every frame (%d moved), no sound asked for (%s); the shine crosses PLAY every 5.5 s (%s)" % [e, moved, str(cues), str(idle)],
		not idle.has(false) and idle.size() == 3 and Room.IDLE_S == 5.5)
	# the throw: Play, with motion on
	var thrown := []
	var n0: int = h.fx_n
	tap("play")
	var t0: float = room.push_at
	thrown.append(h.main_menu.visible and t0 == room.clock and h.fx_n == n0 + 1 and h.fx_last == ["", 25] and h.menu_block != null and dice_at_rest())
	var g: Vector2 = room.dice_mid()
	go.call(t0 + 0.0999)   # the lift's end, a hair before the roll's sound is due
	var lifted := true
	for d in Room.DICE:
		var c: Vector2 = Room.slot_of(room.table, d[0]).rect.get_center()
		lifted = lifted and absf(room.dice_pics[d[0]].scale.x - 1.18) < 0.001 and (die_drawn(d[0]) - (g + (c - g) * 1.18)).length() < 0.05 and room.nodes[d[0]].get_child(0).scale.x > 1.3
	thrown.append(lifted and room.text_alpha() == 1.0 and h.fx_n == n0 + 1)
	go.call(t0 + 0.101)
	thrown.append(h.fx_n == n0 + 2 and h.fx_last == ["dice_roll", 0] and cues[-1] == ["dice_roll", 0.0])
	go.call(t0 + 0.25)
	thrown.append(room.text_alpha() == 1.0 and die_drawn("dice_five").y < Room.slot_of(room.table, "dice_five").rect.get_center().y - 20.0)
	go.call(t0 + 0.325)
	thrown.append(absf(room.text_alpha() - 0.5) < 0.0001 and absf(lettering.call()[0] - 0.5) < 0.0001 and absf(lettering.call()[6] - 0.5) < 0.0001)
	go.call(t0 + 0.3999)
	var mid_now := Vector2.ZERO
	for d in Room.DICE:
		mid_now += die_drawn(d[0]) / 3.0
	var mid_rest := Vector2.ZERO
	for d in Room.DICE:
		mid_rest += Room.slot_of(room.table, d[0]).rect.get_center() / 3.0
	thrown.append(absf(room.dice_pics.dice_five.scale.x - 2.2) < 0.01 and absf(rad_to_deg(room.dice_pics.dice_five.rotation) - 360.0) < 0.5 and (mid_now - (room.throw_to() + (mid_rest - g) * 2.2)).length() < 0.5
		and room.throw_to() == Vector2(Room.W / 2.0, room.size.y / room.k / 2.0)   # the screen's middle
		and room.text_alpha() < 0.001 and room.nodes.dice_five.get_child(0).modulate.a < 0.01 and room.push > 0.99 and h.main_menu.visible)
	go.call(t0 + 0.401)
	thrown.append(not h.main_menu.visible and can_tap("deal") and not room.active and room.push_at == -1.0 and room.clock == 0.0)
	check("the throw: Play's release is a 25 ms haptic and holds touches off; 0.00 to 0.10 the dice lift to 1.18 times and their shadows spread; the roll's sound at 0.10; they fly up the screen to 2.2 times with one turn as the camera pushes in; the lettering fades out from 0.25; at 0.40 the menu goes (%s)" % str(thrown),
		not thrown.has(false) and thrown.size() == 7 and Room.PUSH_S == 0.4 and Room.LIFT_SCALE == 1.18 and Room.THROW_SCALE == 2.2)
	# back on the menu: no entrance, the dice at rest
	h.main_menu.visible = true
	h._refresh()
	var back: Array = [room.running and room.enter_at == -1.0 and dice_at_rest() and all_one.call(lights.call()) and all_zero.call(lettering.call()) and room.fade_at == room.clock]
	var back_at: float = room.fade_at
	go.call(back_at + 0.25)
	back.append(all_zero.call(lettering.call()))
	go.call(back_at + 0.55)
	back.append(absf(room.text_alpha() - 0.5) < 0.0001 and absf(lettering.call()[0] - 0.5) < 0.0001 and absf(lettering.call()[5] - 0.5) < 0.0001 and absf(lettering.call()[6] - 0.5) < 0.0001)
	go.call(back_at + 0.851)
	back.append(all_one.call(lettering.call()) and dice_at_rest())
	check("back on the menu from a match or a card: no entrance, the dice exactly at rest, and the lettering's 0.6 s fade as before, now on the room's clock: nothing until 0.25 s, half at 0.55, there at 0.85 (%s)" % str(back), not back.has(false) and back.size() == 4)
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
	check("a touch anywhere during the entrance sets it to its end at once (lights full, the dice in place, the lettering there), the Master goes on bowing from the entrance's start, no jump back to frame 0 (from %.2f; frame %d 3 s on), and none of its sounds follow" % [bow_from, room.master_frame()],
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
	var skip_up: bool = h.fx_n == n0 and room.push_at == -1.0 and h.menu_block == null and h.main_menu.visible and not h.skip_tap and can_tap("play") and press_seen("play") == [1.0, 1.0, 0.0]
	var f0: int = room.master_frame()
	go.call(room.clock + 0.25)
	var bowing: bool = room.master_frame() == f0 + int(0.25 * room.bow_fps)
	check("a skip touch on Play 0.30 s in: the menu is finished at once, the Master bowing (frame %d, then %d), and the touch is not a press: no press look, sound or haptic, and its release throws nothing (%s, %s, %s)" % [f0, room.master_frame(), str(skip_down), str(skip_up), str(bowing)],
		skip_down and skip_up and bowing and skips[0] == 2)
	touch(centre("play"), true)
	var press_ok: bool = h.fx_n == n0 + 1 and h.fx_last == ["press", 10] and absf(room.letters.ui_play_label.look.scale.x - Room.PRESS_SCALE) < 0.0001 and room.dice_pics.dice_five.scale.x == 1.0
	touch(centre("play"), false)
	check("then the next touch on Play is a press, and its release throws the dice from where they rest", press_ok and room.push_at >= 0.0 and h.fx_last == ["", 25]
		and room.die_pose(0).ground == Vector2.ZERO and room.die_pose(0).turn == 0.0 and settled.call() and skips[0] == 2)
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
	var phone_skip: bool = h.fx_n == n0 and not h.skip_tap and h.skip_downs == 0 and room.push_at == -1.0 and h.main_menu.visible and skips[0] == 5
	touch(at_play, true)
	var phone_next: bool = h.fx_n == n0 + 1 and h.fx_last == ["press", 10]
	slide(h.global_position + Vector2(8, 8))
	touch(h.global_position + Vector2(8, 8), false)
	check("a phone's skip touch (a screen touch and its emulated mouse press, then both releases) only skips; the next touch is a press (%s, %s)" % [str(phone_skip), str(phone_next)], phone_skip and phone_next)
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
	held.append(room.hold and not room.running and room.enter_at == -1.0 and room.clock == 0.0 and dice_at_rest() and all_one.call(lettering.call()) and cues.is_empty())
	room._process(30.0)
	touch(h.global_position + Vector2(8, 8), true)
	touch(h.global_position + Vector2(8, 8), false)
	room._process(30.0)
	held.append(cues.is_empty() and h.fx_n == n0 and room.clock == 0.0 and dice_at_rest() and room.shine_pos() == -1.0 and not room.dust.emitting)
	tap("play")
	held.append(not h.main_menu.visible and can_tap("deal") and h.fx_n == n0 + 2 and h.fx_last == ["dice_roll", 0])
	check("Reduce Motion on at a cold launch: nothing moves, the clock stays at zero (the Master on frame 0), no sound for 60 s with a touch; Play gives its haptic and the roll's sound and the match opens at once (%s)" % str(held),
		not held.has(false) and held.size() == 3)
	h.main_menu.visible = true
	h.reduce_motion = false
	h.animate = false
	h._refresh()
	check("motion off again: the clock at zero and held, the dice at rest, the lettering there", room.clock == 0.0 and not room.running and dice_at_rest() and all_one.call(lettering.call()) and room.shine_pos() == -1.0)
	TableScreen.fake_device = ""


## The match log: every move, newest first on screen, and the same lines oldest first in the copy.
func test_log() -> void:
	# a scripted match: Wrath rolls 4, 5, 1 and buys a die; Pride declares Hubris and rolls 6, 6, 6
	await screen([4, 5, 1,  6, 6, 6])
	tap("ready")
	tap("menu")
	check("Match log is in the Menu (0.30.0)", can_tap("menu_log") and not h.btn.has("log"))
	tap("menu_log")
	check("it opens the log: empty before the first move, with Copy log and Close", h.log_card.is_visible_in_tree() and can_tap("copy_log") and can_tap("close_log") and acts() == 2
		and h.log.entries.is_empty() and log_shown() == [h.log.header, "Nothing has happened yet."])
	check("the log's first line names the version, the players and how the Sins were given out (%s)" % h.log.header,
		h.log.header == "Sinners' Gambit %s, 4 players, Sins dealt: P1 Wrath, P2 Pride, P3 Gluttony, P4 Envy" % h.Version.VERSION)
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
		"R1 Player 1 (Wrath): bought a die for 50 [-50, total 40]",
		"R1 Player 2 (Pride): declared Hubris: beat 90 and the roll scores 80 more; fail and it is 0. [+0, total 0]",
		"R1 Player 2 (Pride): rolled 6, 6, 6, scored 260, Hubris +80 [+260, total 260]",
	]
	check("the scripted match gives the expected log: round, player, Sin, roll, ability, points and total (got: %s)" % " | ".join(h.log.lines()), h.log.lines() == want)
	open_log()
	var newest_first := want.duplicate()
	newest_first.reverse()
	check("on screen the header, then the same lines, newest first", log_shown() == [h.log.header] + newest_first)
	tap("copy_log")
	var copy: Array = Array(h.copied.split("\n"))
	var at: int = copy.find("Totals")
	var moves: Array = copy.slice(1, maxi(at, 1))
	moves.reverse()
	check("Copy log: the header first, then one line a move, oldest first, matching the lines on screen", copy[0] == h.log.header and at == want.size() + 1 and [copy[0]] + moves == log_shown())
	check("then each player's totals: uses and points for each ability (got: %s)" % " | ".join(copy.slice(at + 1)), copy.slice(at + 1) == [
		"Player 1 (Wrath), 40 points: no abilities used", "Player 2 (Pride), 260 points: Hubris x1 +80",
		"Player 3 (Gluttony), 0 points: no abilities used", "Player 4 (Envy), 0 points: no abilities used"])
	check("the Copy log button says what happened", h.copy_btn.text != "Copy log")
	tap("close_log")
	# a refused attempt: buttons that cannot be used are switched off, so the refusal is forced here
	h._on_ability("feast", h.s.turn)
	h._on_die(h.s.turn, 0)
	check("a refused attempt is logged with the reason (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 2 (Pride): tried Feast: refused. Not this Sin's ability. [+0, total 260]")

	# into Purgatory, and the win
	await screen([1, 2, 3,  6, 1, 1])
	h.s.seats[1].points = 940
	h._refresh()
	tap("ready")
	tap("roll")
	check("a roll into Purgatory is logged", h.log.lines()[-1] == "R1 Player 1 (Wrath): rolled 1, 2, 3, scored 0, into Purgatory [+0, total 0]")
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
	turns(5)
	check("a roll that stays in Purgatory is logged", h.log.lines()[-1] == "R2 Player 1 (Wrath): rolled 4, 6, 6, scored 0, stays in Purgatory [+0, total 0]")
	turns(3)
	tap("ready")
	tap("roll")
	check("a roll out of Purgatory is logged, in round 3", h.log.lines()[-1] == "R3 Player 1 (Wrath): rolled 3, 3, 5, scored 50, out of Purgatory [+50, total 50]")

	# The Vig
	await screen([6, 6, 6], 1, false, ["wrath", "greed", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	tap("buy")
	check("The Vig is logged for Greed", h.log.lines()[-1] == "R1 Player 2 (Greed): The Vig: gained 20 from the die Player 1 bought [+20, total 20]")
	check("and the buy shows Greed's gain in the same bracket (%s)" % h.log.lines()[-2], h.log.lines()[-2] == "R1 Player 1 (Wrath): bought a die for 50 [-50, total 130; Player 2 +20, total 20]")
	open_log()
	tap("copy_log")
	check("the totals count The Vig for Greed", h.copied.contains("Player 2 (Greed), 20 points: The Vig x1 +20"))

	# Entangling Allure: the secret picks are not in the log until both are made
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	tap("target1")
	tap("target2")
	tap("ready")
	tap("d1_0")
	tap("lock")
	check("after the first secret pick the log has nothing of Entangling Allure", not " ".join(h.log.lines()).contains("Allure") and not " ".join(h.log.lines()).contains("picked"))
	check("and the pass for the second pick is up", pass_to(3) and can_tap("ready"))
	tap("ready")
	tap("d2_0")
	tap("lock")
	tap("ready")
	tap("target2")
	check("once both are picked it is logged, with the picks (%s)" % h.log.lines()[-1], h.log.lines()[-1] ==
		"R2 Player 1 (Lust): used Entangling Allure on Player 2 and Player 3: they picked a 4 and a 4. A match: Player 1 took that die from Player 3, to keep. [-10, total 630]")
	open_log()
	tap("copy_log")
	check("the totals count its cost", h.copied.contains("Player 1 (Lust), 630 points: Entangling Allure x1 -10"))

	# Spark of Rage: counted for Wrath with what it did to the other player
	await screen([4, 4, 4,  6, 5, 1,  2])
	turns(1)
	tap("ready")
	tap("roll")
	tap("spark_out")
	spark_pick(1)
	check("Spark of Rage out of turn is logged for Wrath (%s)" % h.log.lines()[-1], h.log.lines()[-1] ==
		"R1 Player 1 (Wrath): used Spark of Rage on Player 2: a 6 was rerolled and came up 2. Player 2 lost 70. [+0, total 120; Player 2 -70, total 40]")
	open_log()
	tap("copy_log")
	check("the totals show what it cost the others", h.copied.contains("Player 1 (Wrath), 120 points: Spark of Rage x1 +0 (others -70)"))


func test_sin_card() -> void:
	await screen([4, 4, 4])
	tap("ready")
	check("each player's Sin is a button", can_tap("sin0") and can_tap("sin1") and can_tap("sin2") and can_tap("sin3"))
	tap("sin0")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	var card: String = h.sin_words
	check("tapping it shows the Sin's two abilities and the cost (%s)" % card, h.sin_card.is_visible_in_tree() and card.contains("Wrath") and card.contains("Spark of Rage") and card.contains("Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6.")
		and card.contains("Vengeful Strike") and card.contains("Costs 50") and card.contains("350") and card.contains("Free in the final round"))
	check("with one button, Close", can_tap("close") and acts() == 1)
	tap("close")
	tap("sin3")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	check("another player's Sin can be read too", h.sin_words.contains("Envy") and h.sin_words.contains("Jealous Grasp") and h.sin_words.contains("Costs 20"))
	tap("close")
	check("Close shows the table again", not h.sin_card.visible and can_tap("roll"))
	var texts_ok := true
	for sin in h.Sins.INFO:
		for tier in ["t1", "t2"]:
			texts_ok = texts_ok and h.Sins.INFO[sin][tier].text.length() > 20
	check("all seven Sins have both cards", h.Sins.INFO.size() == 7 and texts_ok)


## Whole matches by taps alone on seeded dice with the Sins dealt: any button on screen, at random, to a winner.
func test_whole_match() -> void:
	for c in [[7, 4], [8, 4], [9, 4], [10, 4], [11, 2], [12, 2], [13, 2], [14, 3]]:
		var seed_value: int = c[0]
		await screen(null, seed_value, true, [])
		if c[1] != 4:
			tap("seats%d" % c[1])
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



## A color's relative luminance (WCAG 2).
func _rel_lum(c: Color) -> float:
	var out := 0.0
	var k := [0.2126, 0.7152, 0.0722]
	var v := [c.r, c.g, c.b]
	for i in 3:
		out += k[i] * (v[i] / 12.92 if v[i] <= 0.04045 else pow((v[i] + 0.055) / 1.055, 2.4))
	return out


## Every Label's words under a node.
func _texts(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label:
			out.append(c.text)
		out.append_array(_texts(c))
	return out


## The log's lines as they are on screen, top first.
func log_shown() -> Array:
	var out := []
	for c in h.log_list.get_children():
		out.append(c.text)
	return out


## A match with one move logged, then the Menu: returns the logged line.
func _one_move() -> String:
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	return h.log.lines()[0]


## The words of one Sin's rules sheet in the picker (picker v2: the Sin shown, then Rules).
func entry(sin: String) -> String:
	h._on_pick(sin)
	tap("pick_rules")
	var w: String = h.sin_words
	tap("pick_rules_close")
	return w


## The match log, from the Menu (0.30.0: Log left the top bar).
func open_log() -> void:
	tap("menu")
	tap("menu_log")


## On the pick screen: show the Sin (the arrows and a swipe are tested in tests/picker_test.gd), then Take.
func pick(sin: String) -> void:
	h._on_pick(sin)
	tap("take")


## layout_problems for a card over the table.
func layout_problems_in(n: Node) -> Array:
	var out := []
	_walk(n, Rect2(h.global_position, h.size), h.pt(44) - 1.0, out)
	return out


## The short reason shown on a die that cannot be tapped ("" if it has none).
func mark(key: String) -> String:
	for c in h.btn[key].get_children():
		if c is Label:
			return c.text
	return ""


func frames(n := 3) -> void:
	for i in n:
		await process_frame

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
	for c in h.table_node.get_children():
		if c is Label and c.text == "+90":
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


## Round 3, layout v2: nothing moves. Where every seat (column and window), its strip, the table, the first die, the
## tokens, the hint and the bottom button (when it is shown) sit, and the dice size.
func sig() -> Dictionary:
	var m := {}
	var seats := []
	for i in h.s.seats.size():
		seats.append(h.panels[i].tile.get_global_rect())
		seats.append(h.panels[i].window.get_global_rect())
		seats.append(h.panels[i].strip.get_global_rect())
	m.seats = seats
	m.table = [h.table_node.get_global_rect()]
	var dice: Array = h.tray.get_children()
	m.die = [dice[0].get_global_rect() if not dice.is_empty() else Rect2()]
	m.tokens = h.token_row.get_children().map(func(c): return c.get_global_rect())
	m.hint = [h.title.get_global_rect()]
	for key in ["roll", "pass", "settle"]:
		if h.btn.has(key) and h.btn[key].is_visible_in_tree():
			m.bottom = [h.btn[key].get_global_rect()]
	return m


func _same(a: Dictionary, b: Dictionary) -> String:
	var bad := []
	for key in a:
		if not b.has(key):
			continue   # the bottom button is not shown while an ability waits: its space is kept, nothing else moves
		var x: Array = a[key]
		var y: Array = b[key]
		if x.size() != y.size():
			bad.append("%s count %d/%d" % [key, x.size(), y.size()])
			continue
		for j in x.size():
			if not (x[j].position - y[j].position).length() < 1.0 or not (x[j].size - y[j].size).length() < 1.0:
				bad.append("%s %d %s/%s" % [key, j, str(x[j]), str(y[j])])
	return "; ".join(bad)


func test_still(tall: int, device := "") -> void:
	TableScreen.fake_safe = true
	TableScreen.fake_device = device
	var base := {}
	var moved := []
	# 1 to 5 dice after the roll
	for n in [1, 2, 3, 4, 5]:
		await screen([], 1, false, ["gluttony", "wrath", "pride", "envy"], tall)
		h.s.seats[0].dice = n
		tap("ready")
		tap("roll")
		await frames()
		var m := sig()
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
	var w0 := _same(base, sig())
	if w0 != "":
		moved.append("before the roll: " + w0)
	tap("roll")
	tap("feast")
	await frames()
	var w1 := _same(base, sig())
	if w1 != "":
		moved.append("Feast armed: " + w1)
	tap("confirm")
	await frames()
	var w2 := _same(base, sig())
	if w2 != "":
		moved.append("Feast result: " + w2)
	# Strike: the target chooses on its window, then lends a die; the loan on Wrath's next turn (a die joins)
	tap("pass")
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target0")
	await frames()
	var w3 := _same(base, sig())
	if w3 != "":
		moved.append("Strike, the target chooses: " + w3)
	tap("choose_die")
	await frames()
	var slot: Array = h.tray.get_children().filter(func(d): return d.has_meta("arriving"))
	check("at %d the die lent by the Strike waits on Wrath's row as a dashed slot, labelled FROM P1 (%d)" % [tall, slot.size()],
		slot.size() == 1 and int(slot[0].get_meta("arriving")) == 0 and slot[0].find_children("*", "Label", true, false)[0].text == "FROM\nP1")
	var w4 := _same(base, sig())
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
	var w5 := _same(base, sig())
	if w5 != "":
		moved.append("with a borrowed die: " + w5)
	var k: float = h.pt_k
	check("at %d %s nothing moves: seats, strips, table, dice size and place, tokens, hint and the bottom button the same for 1 to 5 dice, before the roll, Feast armed and done, Strike's choice and result, and a borrowed die (die %.0f pt; %s)" % [tall, device, base.die[0].size.x / k, " | ".join(moved)],
		moved.is_empty() and loaned)
	TableScreen.fake_safe = false
	TableScreen.fake_device = ""


## Round 4, layout v2: what firing does (Bite, Spark, Whisper, Aura, Allure, Strike) is in the strip under the window,
## never on the art: inside its seat's column, under the plate, in one box size, two lines at most, at 393 and 375.
func _badge_boxes(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Control and c.is_visible_in_tree() and c.has_meta("badge_box"):
			out.append(c)
		_badge_boxes(c, out)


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
					bad.append("%s: '%s' on %d lines" % [state, l.text, l.get_line_count()])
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
	await look.call("Bite")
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
	# Whisper and Allure (Lust), Spark out of turn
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
	tap("allure")
	await look.call("Allure")
	tap("target1")
	await look.call("Allure, one picked")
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
			var ok: bool = row != null and back != null and row != back and back.get_parent() == row.get_parent() and back.get_index() > row.get_index()
			ok = ok and not words(key).contains("Cancel") and words(key).begins_with(h.Sins.ability_name(key))
			ok = ok and back.text == "" and words("back") == "Cancel" and back.get_meta("piece", "") == "pill_pewter"
			for b in _buttons_of(h):
				var sb = b.get_theme_stylebox("disabled" if b.disabled else "normal")
				var golden: bool = (sb is StyleBoxFlat and sb.bg_color.a > 0.05 and sb.bg_color.r > 0.3 and sb.bg_color.g > 0.25) or ["frame_gold", "pill_gold"].has(str(b.get_meta("piece", "")))
				if golden and str(b.get_meta("words", b.text)).contains("Cancel"):
					ok = false
			if not ok:
				bad.append("%s: %s / %s" % [key, words(key), words("back")])
	check("armed rows: every ability (%d) names itself on the left, its own Cancel button on the right, no gold row means cancel (%s)" % [done.size(), " | ".join(bad)],
		bad.is_empty() and done.size() == 12)


func _buttons_of(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button and c.is_visible_in_tree():
			out.append(c)
		out.append_array(_buttons_of(c))
	return out


# ---- layout v2 (docs/layout-v2.md): every size, every turn-screen state

## The height of a 1080-wide frame shaped like this device.
func tall_of(device: String) -> int:
	var d: Dictionary = TableScreen.DEVICES[device]
	return int(round(1080.0 * d.h / d.w))


## The mock's table at a faked device: points 630, 830, 610, 640 and their last rolls, round 4; seat to play next,
## with these dice to come.
var fit_names: Array = []   # names table_at gives the players (test_name_fit); empty: Player n


func table_at(device: String, seat: int, faces: Array, sins := ["gluttony", "lust", "wrath", "pride"], more := Callable()) -> void:
	TableScreen.fake_device = device
	await screen([], 1, false, sins.slice(0, 4), tall_of(device))
	if not fit_names.is_empty():
		h.player_names = fit_names.duplicate()
	var n: int = sins.size()
	if n != 4:
		h.seats = n
		h.sins = sins
		h.new_match(sins.duplicate(), false)
		h.view = "handover"
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	var dice := [5, 3, 3, 5]
	for i in n:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = dice[i]
	h.s.seats[seat].dice = faces.size()
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()
	tap("ready")


## Font sizes (layout points) of every visible label and button text on the turn screen, and what is wrong with them:
## under 13, Garamond under 16.
func type_problems(root: Node = null) -> Array:
	var sizes := {}
	var bad := []
	if root == null:
		root = h.view_root
	for c in root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		var txt := ""
		if c is Label:
			txt = c.text
		elif c is Button:
			txt = c.text
		if txt.strip_edges() == "":
			continue
		var pt: float = c.get_theme_font_size("font_size") / h.pt_k
		var real: float = pt * float(h.lay.zoom)   # in the device's own points
		sizes[snappedf(pt, 1.0)] = true
		var f: Font = c.get_theme_font("font")
		var garamond: bool = f is FontVariation and (f.base_font == h.GARAMOND_FILE or (f.base_font is FontVariation and f.base_font.base_font == h.GARAMOND_FILE))
		if real < 13.0 - 0.000001:
			bad.append("'%s' %.2f pt" % [txt.left(20), real])
		elif garamond and real < 16.0 - 0.000001 and c != h.menu_version:
			# the main menu's version line is the one sentence under 16 (Ben, 2026-11-30: EB Garamond, 13 pt); it still has the 13 pt floor above
			bad.append("sentence '%s' %.2f pt" % [txt.left(20), real])
	if sizes.size() > 5:
		bad.append("%d font sizes %s" % [sizes.size(), str(sizes.keys())])
	# plates: one form for the whole row
	var forms := {}
	for i in h.s.seats.size():
		if h.panels[i].has("plate"):
			for l in h.panels[i].plate.find_children("*", "Label", true, false):
				if l.text.begins_with("P"):
					forms[l.text.begins_with("PLAYER")] = true
	if forms.size() > 1:
		bad.append("plates mix PLAYER n and Pn")
	return bad


var v2_probs := {}


## Records the layout and type problems of the turn screen now, under this name.
func v2_at(name: String) -> void:
	await frames()
	var p := layout_problems() + type_problems()
	if not h.v2_on:
		p.append("not the v2 turn screen")
	if not p.is_empty():
		v2_probs[name] = p


## Every turn-screen state at this device, 4 players unless named; calls look(name) at each (a coroutine).
func v2_states(device: String, look: Callable, all := true) -> void:
	await table_at(device, 0, [6, 5, 4, 2, 1])
	await look.call("before the roll")
	tap("roll")
	await look.call("after the roll")
	tap("feast")
	await look.call("Feast armed (Confirm, Cancel)")
	tap("back")
	tap("bite")
	await look.call("Bite armed: picking a target")
	tap("target1")
	await look.call("Bite result")
	await table_at(device, 2, [6, 6, 5])
	tap("roll")
	tap("strike")
	tap("target1")
	await look.call("Strike: the target chooses")
	await table_at(device, 3, [1, 3, 2, 2, 1])
	tap("roll")
	await look.call("Purgatory")
	await table_at(device, 0, [6, 6, 4, 2, 1])
	tap("roll")
	await look.call("Spark out of turn")
	tap("spark_out")
	await look.call("Spark out of turn, armed")
	await table_at(device, 2, [6, 6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func():
		h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false})
		h.s.seats[2].held = 1
		h.s.seats[1].dice = 2
		h.s.seats[1].last_roll = [2, 6])
	tap("roll")
	await look.call("a borrowed die")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["envy", "gluttony", "wrath", "pride"], func():
		h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
		h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
	tap("roll")
	tap("grasp")
	await look.call("Grasp: two copies")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[1].points = 1010)
	tap("roll")
	await look.call("final round")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["gluttony", "wrath"])
	tap("roll")
	await look.call("2 players")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["gluttony", "wrath", "pride"])
	tap("roll")
	await look.call("3 players")
	if not all:
		return
	await table_at(device, 0, [6, 6, 5], ["greed", "lust", "wrath", "pride"])
	tap("roll")
	tap("deal")
	tap("target1")
	await look.call("Deal: the target chooses")
	await table_at(device, 3, [6, 5, 4, 2, 1])
	tap("hubris")
	await look.call("Hubris armed")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["envy", "lust", "wrath", "pride"])
	tap("glance")
	await look.call("Glance armed")
	await table_at(device, 1, [4, 4, 4], ["gluttony", "lust", "wrath", "pride"])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	tap("target0")
	await look.call("Allure: one picked")
	tap("target3")
	tap("ready")
	tap("d0_0")
	tap("lock")
	tap("ready")
	tap("d3_0")
	tap("lock")
	tap("ready")
	await look.call("Allure: the take")
	await table_at(device, 3, [6, 5, 4, 2, 1])
	tap("roll")
	tap("superiority")
	await look.call("Superiority: Confirm")
	await table_at(device, 0, [6, 5, 4, 2, 1])
	tap("roll")
	tap("buy")
	await look.call("a die bought")
	await table_at(device, 0, [6, 5, 4, 3, 2, 1, 6, 5, 4])
	tap("roll")
	await look.call("nine dice")
	await table_at(device, 3, [3, 4, 5], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[3].purgatory = true)
	await look.call("Purgatory: before the escape roll")
	tap("roll")
	await look.call("Purgatory: the roll that frees you")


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


## Rounded rectangles drawn on the turn screen now: every box with corners and a visible fill or outline (dice, plates,
## strips, tokens, buttons, the table, the card), and every dashed die.
func count_rects() -> int:
	return int(h.shape_counts(h.view_root).rounded_rects)


var box_counts := {}


func _count_at(name: String) -> void:
	await frames(1)
	box_counts[name] = h.shape_counts(h.view_root)


## No turn-screen state draws more than 26 rounded rectangles at 4 players (393 x 852).
func test_box_budget() -> void:
	box_counts = {}
	await v2_states("iphone", _count_at)
	var over := []
	var all := []
	for k in box_counts:
		var c: Dictionary = box_counts[k]
		all.append("%s %d (die %d, plate %d, box %d, dashed %d, circle %d, arch %d)" % [k, c.rounded_rects, c.die, c.plate, c.box, c.dashed, c.circle, c.arch])
		if c.rounded_rects > 26 and not (k == "2 players" or k == "3 players"):
			over.append("%s %d" % [k, c.rounded_rects])
	print("rounded rectangles at 393: ", ", ".join(all))
	check("at most 26 rounded rectangles in every 4-player state at 393 (%s)" % ", ".join(over), over.is_empty() and box_counts.size() >= 20)
	TableScreen.fake_device = ""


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
			for k in (["name"] if f.roomy else []) + ["score", "pot"]:
				got["table: " + k] = Rect2(tp + f["t_" + k].position, f["t_" + k].size)
			got["table: from N"] = Rect2(tp + f.t_from.position, f.t_from.size)   # Stage 8g: "from 630" (it was the line)
			got["table: ledger (column)"] = Rect2(tp + f.t_ledger.position, f.t_ledger.size)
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
	check("docs/layout-v2.md's frames are the code's (%d frames; %s)" % [counted, " | ".join(bad.slice(0, 4))], bad.is_empty() and counted >= 216)   # the 3 supported sizes (Ben, 2026-11-29), zones at 2, 3 and 4 players (Stage 4)


## Layout B (Stage 4; Ben, 2026-12-05: "B, Score up"): the window zone is as tall as this player count's windows; a roomy
## table has the 56 score and room for its rows (245.5 or taller), a tight one keeps 40; the dice never cover the band,
## never pass five across or 72, and the table keeps its 360 cap. The numbers Ben's card named: on the iPhone the score
## 56, the windows 134 tall at 2 and 3, and the SE keeps 40. The dice at 4 players are 59 on the iPhone and 55 on the
## SE since Stage 7c (Ben, 2026-12-06: one inset for everything on the felt; "The 60 was a proposal number, not a
## requirement").
func test_layout_b() -> void:
	var bad := []
	var seen := {}
	for device in TableScreen.SUPPORTED + ["se"]:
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
			if f.roomy and (int(f.score_pt) != 56 or th < 245.0):
				bad.append("%s: roomy table %.1f, score %d" % [tag, th, int(f.score_pt)])
			if not f.roomy and int(f.score_pt) != 40:
				bad.append("%s: tight table, score %d" % [tag, int(f.score_pt)])
			if f.t_dice.position.y < f.t_band.end.y - 0.01 or f.die > 72.0 or 5.0 * f.die + 32.0 > f.t_dice.size.x + 0.01 or th > 360.01:
				bad.append("%s: dice %d at %.1f under a band ending %.1f, table %.1f" % [tag, int(f.die), f.t_dice.position.y, f.t_band.end.y, th])
			var big: Label = null
			for c in h.table_node.get_children():
				if c is Label and c.has_meta("score"):
					big = c
			if big == null or big.get_theme_font_size("font_size") != int(ceil(h.pt(float(f.score_pt)) - 0.001)):
				bad.append("%s: the score label is not drawn at %d" % [tag, int(f.score_pt)])
			seen[tag] = [snappedf(wh, 0.1), int(f.score_pt), int(f.die)]
	TableScreen.fake_device = ""
	var named: bool = seen.get("iphone 2p", []) == [134.4, 56, 56] and seen.get("iphone 3p", []) == [134.4, 56, 56] and seen.get("iphone 4p", []) == [108.0, 56, 59] and seen.get("se 4p", []) == [102.2, 40, 55] and seen.get("se 2p", [0, 0])[1] == 40
	check("layout B: window zone = windows, score 56 roomy / 40 tight, dice clear of the band, five across, 72 and 360 caps; iPhone 2p/3p windows 134.4, 4p dice 59, SE 40 with 4p dice 55 (%s; %s)" % [" | ".join(bad.slice(0, 4)), str(seen)], bad.is_empty() and named and seen.size() == 12)


## Stage 6 and 6b: the felt table, and the candlelight behind the board (no picture). On every supported phone and the
## SE: the background layer is the turn page's first child (under the board, the effects and the controls), reaches the
## screen's edges and draws no picture; its pool is centered on the table; its swell is held at rest while still; the
## table is the felt drawn in its own node (no placeholder fill) and is still counted as one rounded rectangle. The
## baked room of Stage 6 is gone from the assets.
func test_board_art() -> void:
	var bad := []
	for device in TableScreen.SUPPORTED + ["se"]:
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
			bad.append("%s: the background does not reach the screen's edges" % device)
		if not bg.find_children("*", "TextureRect", true, false).is_empty() or not (bg.material is ShaderMaterial):
			bad.append("%s: the background is not the drawn candlelight" % device)
		else:
			var want: Vector2 = h.table_node.get_global_rect().get_center() - bg.get_global_rect().position
			var got: Vector2 = bg.material.get_shader_parameter("center_px")
			if got.distance_to(want) > 1.0:
				bad.append("%s: the pool is at %s, the table's center at %s" % [device, str(got), str(want)])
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


func _rect_of(cell: String) -> Array:
	var a := cell.replace(" x ", ", ").split(", ")
	return [float(a[0]), float(a[1]), float(a[2]), float(a[3])]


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
			if (at[i][0].position - first[i][0].position).length() > 0.5 or at[i][1] != first[i][1]:
				bad.append("turn %d seat %d moved" % [turn, i])
		if lit != [h.s.turn]:
			bad.append("turn %d lit %s, turn is %d" % [turn, str(lit), h.s.turn])
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")
	check("8 turns: every seat stays in its place in seat order, and only the player whose turn it is lights up (%s)" % ", ".join(bad), bad.is_empty())
	TableScreen.fake_safe = false


## A press and release, as a finger gives it, on a token; held: seconds between them.
func press(key: String, held := 0.0) -> void:
	var b: Button = h.btn[key]
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	b.gui_input.emit(down)
	if held > 0.0:
		await create_timer(held).timeout
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	b.gui_input.emit(up)
	if not b.disabled and not h.long_done:
		b.pressed.emit()
	elif not b.disabled:
		b.pressed.emit()   # the release a held button still gives: it must do nothing after a long press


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
	check("and on Bite, with the rules' own reason (%s)" % h.title.text, h.title.text == "Voracious Bite: " + h.Rules.block(h.s, "bite") and not can_tap("bite"))
	tap("roll")
	var before: int = h.s.seats[0].points
	await press("feast", 0.6)
	check("a long press on Feast shows what it does and does not use it (%s)" % h.title.text, h.title.text == "Feast: +90, your 4 goes to the pot." and h.act.is_empty() and h.s.seats[0].points == before)
	await press("buy", 0.6)
	check("a long press on Buy a die shows its detail (%s)" % h.title.text, h.title.text.begins_with("Buy a die: 50 points") and h.s.seats[0].bought == 0)
	await press("feast")
	check("a short tap on Feast arms it: the gold Confirm, Cancel in the third place", can_tap("confirm") and h.token_row.get_child(2) == h.btn.back and h.btn.confirm.get_meta("piece", "") == "frame_gold")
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
		var f: Dictionary = h._frames()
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
	check("and the turn goes on: the Bite lands after the resizes (%s)" % h.flash_line, h.act.is_empty() and h.flash_line.begins_with("Stole") and h.log.lines()[-1].contains("Voracious Bite"))
	TableScreen.fake_device = ""



## Every word on the cards now (what is drawn over the page).
func shown_cards() -> String:
	var out := []
	for c in [h.howto, h.sin_card, h.log_card, h.pick_card, h.game_menu, h.confirm_card, h.notes_card, h.main_menu]:
		if c.is_visible_in_tree():
			out.append_array(_seen(c))
	return " ".join(out)



# ---- layout v2, Phase B: every other page at every size

var pb_probs := {}
var pb_counts := {}


## The card or page on top now.
func top_root() -> Control:
	for c in [h.notes_card, h.confirm_card, h.log_card, h.game_menu, h.main_menu, h.pick_card, h.howto, h.sin_card]:
		if c.is_visible_in_tree() and c.get_index() == _top_index():
			return c
	return h.view_root


func _top_index() -> int:
	var best := -1
	for c in [h.notes_card, h.confirm_card, h.log_card, h.game_menu, h.main_menu, h.pick_card, h.howto, h.sin_card]:
		if c.is_visible_in_tree():
			best = maxi(best, c.get_index())
	return best


## Layout, type, box and gold problems of the page on top, recorded under this name; its shapes counted.
func pb_at(name: String) -> void:
	await frames()
	var root := top_root()
	var p := layout_problems() + type_problems(root)
	var sh: Dictionary = h.shape_counts(root)
	if sh.rounded_rects > 26:
		p.append("%d rounded rectangles" % sh.rounded_rects)
	var gold := 0
	for b in root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and str(b.get_meta("piece", "")) == "frame_gold":   # the kit's gold frame: the one control to press now
			gold += 1
	if gold > 1:
		p.append("%d gold buttons" % gold)
	if not p.is_empty():
		pb_probs[name] = p
	pb_counts[name] = sh


## Every Phase B page and state at this device.
func pb_pages(device: String) -> void:
	TableScreen.fake_device = device
	await screen([4, 5, 1, 6, 6, 6], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
	await pb_at("setup")
	tap("setup_rules")
	for i in h.HOWTO.size():
		await pb_at("How to play, card %d" % (i + 1))
		if i < h.HOWTO.size() - 1:
			tap("rules_next")
	tap("rules_done")
	tap("pick")
	await pb_at("Sin pick")
	tap("pick_next")
	await pb_at("Sin pick, the next Sin")
	tap("pick_rules")
	await pb_at("Sin pick, the rules sheet")
	tap("pick_rules_close")
	tap("take")
	h._on_pick("greed")
	await pb_at("Sin pick, Player 2, one taken")
	tap("pick_back")
	tap("deal")
	await pb_at("pass page")
	h.news[0] = ["Player 4's Bite: -20.", "The Vig: +20 when Player 2 bought a die.", "Your die came back from Player 3."]
	h._refresh()
	await pb_at("pass page, three lines of news")
	h.s.seats[0].purgatory = true
	h._refresh()
	await pb_at("pass page, in Purgatory")
	h.s.seats[0].purgatory = false
	tap("ready")
	tap("roll")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	await pb_at("Sin card")
	tap("close")
	tap("menu")
	await pb_at("Menu")
	tap("menu_restart")
	await pb_at("confirm")
	tap("confirm_no")
	tap("menu_log")
	await pb_at("match log")
	tap("close_log")
	h.main_menu.visible = true
	h._refresh()
	await pb_at("title")
	tap("notes")
	await pb_at("Test notes")
	tap("notes_close")
	tap("main_rules")
	await pb_at("How to play from the title")
	tap("rules_done")
	h.main_menu.visible = false
	h.howto.visible = false   # Sin selection stays up under the title: the win screen is tested on its own
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h.view = "turn"
	h._refresh()
	await pb_at("win screen")
	h.s.seats[1].points = 1040
	h.s.seats[0].points = 1040   # a tie for the win: a draw (Stage 10b)
	h.s.winner = -1
	h.s.draw = [0, 1]
	h._refresh()
	var tied := 0
	for i in h.s.seats.size():
		if h.panels[i].points.text == "1040":
			tied += 1
	if tied != 2:
		pb_probs["win screen, a draw: scores"] = ["%d plates on 1040" % tied]
	check("a draw: the title is Draw, the tied players share their score, the rule line says a tie is a draw, no window (%s)" % h.title.text,
		h.title.text == "Draw" and _texts(h.page).has("Player 1 and Player 2 share 1040 points.") and _texts(h.page).has("A tie for the highest score of 1000 or more is a draw.")
		and _meta_count(h.page, "subject") == 0)
	await pb_at("win screen, a draw")
	h.s.draw = []
	h.s.winner = 1
	await table_at(device, 1, [4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	tap("target0")
	tap("target3")
	await pb_at("pass page, a secret pick")
	tap("ready")
	await pb_at("secret pick")
	tap("d0_0")
	await pb_at("secret pick, a die chosen")
	var mk := secret_mark_problems(0, 0)
	if not mk.is_empty():
		pb_probs["secret pick: the chosen die"] = mk
	tap("lock")
	tap("ready")
	tap("d3_0")
	tap("lock")
	await pb_at("pass page, hand back")
	await table_at(device, 0, [2, 2, 6], ["lust", "gluttony"])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	await pb_at("2-player Allure: Lust picks first")
	tap("d0_1")
	await pb_at("2-player Allure: Lust's die chosen")
	var mk2 := secret_mark_problems(0, 1)
	if not mk2.is_empty():
		pb_probs["2-player secret pick: the chosen die"] = mk2


## The secret pick's chosen die (seat t, die j) differs from the others by more than colour: a frame clear of the die
## (not gold), PICKED under it, the others dimmed; the slots the same size, so nothing moves.
func secret_mark_problems(t: int, j: int) -> Array:
	var out := []
	var n: int = h.s.seats[t].last_roll.size()
	var sz := []
	for k in n:
		var key := "d%d_%d" % [t, k]
		if not h.btn.has(key):
			out.append("no %s" % key)
			continue
		var b: Button = h.btn[key]
		sz.append(b.size)
		var frames: Array = b.get_children().filter(func(c): return c.has_meta("picked_frame") and c.is_visible_in_tree())
		var words: Array = b.get_children().filter(func(c): return c is Label and c.text == "PICKED" and c.is_visible_in_tree())
		var die: Control = b.get_children().filter(func(c): return c.has_meta("face"))[0]
		if k == j:
			if frames.size() != 1 or words.size() != 1:
				out.append("chosen die: frame %d, PICKED %d" % [frames.size(), words.size()])
			else:
				var sb = frames[0].get_theme_stylebox("panel")   # the kit's rim alone (Stage 7c), in bone: gold is the one button to press
				var fr: Rect2 = frames[0].get_global_rect()
				var dr: Rect2 = die.get_global_rect()
				if not (sb is Kit.Piece) or sb.piece != "rim_tint" or sb.tone == h.GOLD or sb.slim * Kit.SLIM_WOOD < h.pt(2) - 0.5:
					out.append("frame not the kit's rim, gold or thin")
				if not (fr.encloses(dr) and dr.position.x - fr.position.x >= h.pt(3)):
					out.append("frame not clear of the die (%s around %s)" % [str(fr), str(dr)])
			if die.modulate.a < 0.99:
				out.append("chosen die dimmed")
		else:
			if not frames.is_empty() or not words.is_empty():
				out.append("die %d marked too" % k)
			if die.modulate.a > 0.6:
				out.append("die %d not dimmed" % k)
	for v in sz:
		if v != sz[0]:
			out.append("slots differ in size %s" % str(sz))
			break
	return out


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
				all.append("%s %d (die %d, plate %d, box %d, dashed %d, circle %d, arch %d)" % [k, c.rounded_rects, c.die, c.plate, c.box, c.dashed, c.circle, c.arch])
			print("Phase B shapes at 393: ", ", ".join(all))
	TableScreen.fake_device = ""


## Counts the engine's warnings while a test runs.
class WarnCount extends Logger:
	var n := 0
	var seen: Array = []
	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			n += 1
			if seen.size() < 3:
				seen.append(code + " " + rationale)
	func _log_message(_message: String, _error: bool) -> void:
		pass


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


## A finger's tap at the middle of a button's place on screen (a press and a release through the viewport), wherever
## the button now is: what is under the finger gets it, as on a phone.
func finger(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		root.push_input(e, true)
		await process_frame


func centre(key: String) -> Vector2:
	return h.btn[key].get_global_rect().get_center()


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
			if l.text == "Spark of Rage" or l.text == "Vengeful Strike":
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
		check("%s: the Sin pick's card and the in-match card say the same (%d and %d words), ability names in Cinzel Bold (%s)" % [device, pick_words.split(" ").size(), match_words.split(" ").size(), "" if pick_words == match_words and bold_names else "%s | %s | bold %s" % [pick_words.left(60), match_words.left(60), str(bold_names)]],
			pick_words == match_words and bold_names and match_words.contains("Spark of Rage"))
		tap("close")
	TableScreen.fake_device = ""


## A roll with the transitions on: until the last die has landed the roller's plate keeps its old total, and a second
## tap on Roll (or a tap on a token) does nothing; then the total counts up and the controls take taps.
func test_roll_reveal() -> void:
	TableScreen.fake_device = "iphone"   # 786 x 1704 (twice its points): the whole screen inside the test window, so a pushed tap reaches it
	await screen([6, 6, 5, 4, 1], 1, false, ["gluttony", "lust", "wrath", "pride"], 1704, 786)
	h.animate = true
	give(1, 100)   # Player 2 leads before the roll; Player 1's roll takes the lead
	tap("ready")
	await _game_wait(3 / 60.0)
	var roll_at := centre("roll")
	var buy_at := centre("buy")
	var leader_before: bool = h.panels[1].plate.get_meta("leader")
	await finger(roll_at)
	var after_roll: int = h.log.entries.size()
	var pts: int = h.s.seats[0].points
	check("a real tap on Roll rolls (log %d, points %d) and the plate still shows 0, the crown still on Player 2 (%s, %s)" % [after_roll, pts, h.panels[0].points.text, str(leader_before)],
		pts > 100 and h.panels[0].points.text == "0" and h.panels[1].plate.get_meta("leader") and h.reveal_at > 0.0)
	await finger(roll_at)
	await finger(buy_at)
	check("a second tap on Roll and a tap on Buy while the dice land do nothing (turn %d, log %d, bought %d)" % [h.s.turn, h.log.entries.size(), h.s.seats[0].bought],
		h.s.turn == 0 and h.log.entries.size() == after_roll and h.s.seats[0].bought == 0 and h.s.seats[0].points == pts)
	await _game_wait(h.reveal_at + h.ANIM_POINTS + 0.1)
	check("once landed the plate shows %d (%s), the crown moves to Player 1, and End turn takes a tap" % [pts, h.panels[0].points.text],
		h.panels[0].points.text == str(pts) and h.panels[0].plate.get_meta("leader") and not h.panels[1].plate.get_meta("leader") and can_tap("pass"))
	await finger(centre("pass"))
	check("then a real tap on End turn ends the turn", h.s.turn == 1)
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
		for k in ["seats2", "seats3", "seats4", "deal", "pick", "setup_rules", "sins_menu"]:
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
			var col: Control = h.pick_texts["rules: Sin name (Cinzel Bold 22)"].get_parent()
			var end_y: float = col.get_child(col.get_child_count() - 1).get_global_rect().end.y
			var close_y: float = h.btn.pick_rules_close.get_global_rect().position.y
			if end_y > close_y + 0.5 or col.get_global_rect().position.y < h.get_global_rect().position.y:
				cut.append("%s %s: the words end at %.0f, Close at %.0f" % [device, sin, end_y / h.pt_k, close_y / h.pt_k])
			tap("pick_rules_close")
	check("setup: no ScrollContainer at the three sizes (%s)" % ", ".join(scrolls), scrolls.is_empty())
	check("setup: How to play opens and closes, and nothing on setup has moved (%s)" % "; ".join(moved.slice(0, 4)), moved.is_empty())
	check("Sin pick: every Sin's rules sheet whole above its Close at the three sizes (%s)" % "; ".join(cut.slice(0, 4)), cut.is_empty())
	check("Sin pick: going to a Sin moves no window (%s)" % ", ".join(shifted.slice(0, 4)), shifted.is_empty())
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
	await _game_wait(h.reveal_at + h.ANIM_POINTS + 0.15)
	check("then, once landed, the plate shows %d (%s), the crown moves and End turn is on" % [pts, h.panels[0].points.text],
		h.panels[0].points.text == str(pts) and h.panels[0].plate.get_meta("leader") and can_tap("pass"))
	TableScreen.fake_device = ""


## How to play (Ben, 2026-11-29): its own page, one rule a card, the 8 of HOWTO in order and their words unchanged;
## Next, Back, a tap and a swipe turn the cards; "n / 8"; dice drawn beside the rules about dice; Done goes back where it
## opened (setup, the Menu, the main menu). At the three sizes every card is whole and nothing is off screen.
func rules_swipe(dx: float) -> void:
	var c: Control = h.rules_card
	var at: Vector2 = c.size / 2.0
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at + (Vector2(dx, 0) if not pressed else Vector2.ZERO)
		c.gui_input.emit(e)


func test_review_d() -> void:
	var bad := []
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([4, 5, 1], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
		tap("setup_rules")
		for i in h.HOWTO.size():
			await frames()
			var lp := layout_problems()
			if h.rules_words.text != h.HOWTO[i] or h.rules_count.text != "%d / %d" % [i + 1, h.HOWTO.size()] or not lp.is_empty():
				bad.append("%s card %d: '%s' %s %s" % [device, i + 1, h.rules_words.text.left(20), h.rules_count.text, "; ".join(lp.slice(0, 2))])
			if i < h.HOWTO.size() - 1:
				tap("rules_next")
		tap("rules_done")
	check("How to play at the three sizes: 8 cards, one rule each in order, words unchanged, n / 8, nothing cut or off screen (%s)" % "; ".join(bad.slice(0, 4)), bad.is_empty())
	TableScreen.fake_device = ""
	await screen([4, 5, 1], 1, true)
	tap("setup_rules")
	check("from setup: card 1, Back off, Next on, Done", h.rules_page.visible and h.rules_i == 0 and not can_tap("rules_back") and can_tap("rules_next") and can_tap("rules_done") and not can_tap("deal"))
	rules_swipe(-200)
	check("a swipe left turns to card 2 (%s)" % h.rules_count.text, h.rules_i == 1)
	var dice: Array = []
	for c in h.rules_card.find_children("*", "", true, false):
		if c.has_meta("rules_dice"):
			dice = c.get_meta("rules_dice")
	check("card 2 (rolling, 4, 5 or 6 score) has the dice 4, 5 and 6 drawn beside it (%s)" % str(dice), dice == [4, 5, 6])
	rules_swipe(200)
	check("a swipe right turns back to card 1", h.rules_i == 0)
	rules_swipe(0)
	check("a tap on the card turns to the next", h.rules_i == 1)
	tap("rules_back")
	check("Back turns back", h.rules_i == 0)
	for k in 10:
		if can_tap("rules_next"):
			tap("rules_next")
	check("on the last card Next is off (%s)" % h.rules_count.text, h.rules_i == 7 and not can_tap("rules_next") and h.rules_count.text == "8 / 8")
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


## Item 10 of docs/full-inventory.md (Ben approved, 2026-11-29): the Hubris odds count Lethargic Aura, and the Buy
## line counts the dice that go back or come home at the end of this turn. Display only.
func test_item10() -> void:
	# 3 dice, the match's first roll, so beat 50: 63% on plain dice, 51% when the first die is rolled twice, lower kept
	await screen([], 1, false, ["pride", "wrath", "gluttony", "envy"])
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
	check("item 10: holding a die with 2 turns left, Buy says 5 dice (%s)" % words("buy"), words("buy") == "Buy a die · -50, 5 dice next turn")
	h.s.loans[0].left = 1
	h._refresh()
	check("item 10: holding a die with 1 turn left, Buy names one die fewer: 4 dice (%s)" % words("buy"), words("buy") == "Buy a die · -50, 4 dice next turn")
	w.dice = 2
	w.held = 0
	pr.dice = 4
	pr.held = 1
	h.s.loans = [{"owner": 0, "taker": 1, "left": 2, "fresh": false}]
	h._refresh()
	check("item 10: a die lent with 2 turns left, Buy says 3 dice (%s)" % words("buy"), words("buy") == "Buy a die · -50, 3 dice next turn")
	h.s.loans[0].left = 1
	h._refresh()
	check("item 10: a die lent with 1 turn left, Buy names one die more: 4 dice (%s)" % words("buy"), words("buy") == "Buy a die · -50, 4 dice next turn")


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
	check("Feast armed: the mark says it goes to the pot and gains 90 (%s)" % words, words.contains("POT") and words.contains("+90"))
	check("Feast armed: nothing has happened yet (points %d, pot %d)" % [h.s.seats[0].points, h.s.supply], h.s.seats[0].points == pts and h.s.supply == pot and h.s.seats[0].dice == 3)
	check("Feast armed: the bottom button confirms it and says what it does (%s)" % words("confirm"), can_tap("confirm") and words("confirm") == "Feast: 4 to the pot, +90" and h.buttons.is_ancestor_of(h.btn.confirm))
	tap("confirm")
	check("Feast confirmed: +90, the die is in the pot, the mark is gone", h.s.seats[0].points == pts + 90 and h.s.supply == pot + 1 and h.s.seats[0].dice == 2
		and h.tray.get_children().filter(func(c): return c.has_meta("feast_pick")).is_empty())


## A second tap on an armed ability's own token backs out, as Cancel does (Ben, 0.30.0 playtest), for every ability that
## arms, with no exceptions (Ben, 2026-11-29): Feast, Superiority and a Grasp copy of Feast confirm on the bottom button.
func test_armed_tap_backs_out() -> void:
	var cases := [["wrath", "spark"], ["wrath", "strike"], ["greed", "deal"], ["lust", "whisper"], ["lust", "allure"],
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
		check("%s: armed, its token says Armed and can be tapped (%s)" % [key, words(key)], armed and can_tap(key) and str(h.btn[key].get_meta("token", "")) == "armed")
		if key == "feast" or key == "superiority" or key == "grasp":
			check("%s: the bottom button confirms it (%s)" % [key, words("confirm")], can_tap("confirm") and h.buttons.is_ancestor_of(h.btn.confirm))
		tap(key)
		check("%s: the second tap backs out, nothing used (act %s, used %s)" % [key, str(h.act), str(h.s.seats[0].used)], h.act.is_empty() and h.s.seats[0].used.is_empty() and can_tap(key))


## Player names (Ben, 0.30.0 playtest): a field for each seat on setup, empty by default, up to 10 characters. The name
## takes the place of "Player n" everywhere, its first 3 letters in capitals that of "Pn", and it is kept across matches.
## Up to 8 characters (Ben, 2026-11-29; it was 10).
func type_name(i: int, t: String) -> void:
	var e: LineEdit = h.name_fields[i]
	e.grab_focus()
	e.caret_column = e.text.length()
	e.insert_text_at_caret(t)   # max_length holds as when typed
	e.text_changed.emit(e.text)  # what each key typed fires (insert_text_at_caret does not)


func test_names() -> void:
	await screen([6, 6, 6, 4, 4, 4], 1, true)
	if h.get("name_fields") == null or not h.has_method("seat_tag"):
		check("setup has name fields and a name tag for each seat", false)
		return
	var fields: Array = []
	for i in 4:
		fields.append(h.name_fields.has(i) and is_instance_valid(h.name_fields[i]) and h.name_fields[i].is_visible_in_tree())
	check("setup: a name field for each of the 4 seats, empty, \"Player n\" greyed in it, Cinzel Bold", fields == [true, true, true, true]
		and h.name_fields[0].text == "" and h.name_fields[2].placeholder_text == "Player 3" and h.name_fields[0].get_theme_font("font") == h.cinzel_bold)
	tap("seats2")
	check("setup at 2 players: 2 name fields", h.name_fields[1].is_visible_in_tree() and not (h.name_fields.has(2) and is_instance_valid(h.name_fields[2]) and h.name_fields[2].is_visible_in_tree()))
	tap("seats4")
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
	check("the turn screen's plates show the names or their tags, never Player n or Pn for a named seat", (plates.contains("BENJAMIN") or plates.contains("BEN"))
		and (plates.contains("ALEXANDR") or plates.contains("ALE")) and (plates.contains("PLAYER 3") or plates.contains("P3")) and not plates.contains("PLAYER 1") and not plates.contains("P1 "))
	check("the log header uses the tags (%s)" % h.log.header, h.log.header.contains("BEN Wrath") and h.log.header.contains("P3 "))
	tap("roll")
	check("the match log names the player (%s)" % h.log.lines()[-1], h.log.lines()[-1].contains("Benjamin (Wrath)"))
	# a choice card: Strike, Alexandrin chooses
	give(0, 400)
	tap("strike")
	tap("target1")
	check("the choice card names who chooses (%s)" % shown().substr(0, 0), shown().contains("Alexandr"))
	tap("back")
	h._on_copy_log()
	check("Copy log names the players", h.copied.contains("Benjamin (Wrath)") and h.copied.contains("Alexandr") and h.copied.contains("Player 3"))
	tap("menu")
	tap("menu_restart")
	tap("confirm_yes")
	check("Restart match keeps the names", h.seat_name(0) == "Benjamin" and h.seat_name(1) == "Alexandr" and h.seat_name(3) == "Zoe")
	tap("ready")
	tap("menu")
	tap("menu_sins")
	tap("confirm_yes")
	check("Back to Sin selection keeps the names, in their fields", h.seat_name(0) == "Benjamin" and h.name_fields[0].text == "Benjamin" and h.name_fields[1].text == "Alexandr")
	tap("deal")
	h.s.seats[0].points = 940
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


## A name never widens the page or moves anything else (Ben, 2026-11-29): wherever it is drawn it has a fixed most width,
## and a wider name steps its size down, never under 13 and never cut. "MMMMMMMM" (the widest 8) in every seat at all
## 11 sizes: every turn-screen state, the choice cards, the pass page, the win screen, the log, setup and the Sin pick,
## each built with no names and then with the names, and compared.
var fit_mode := ""          # "base": record where things are; "names": check against it
var fit_base := {}          # state -> {key: rect}
var fit_probs := {}         # state -> problems


func _fit_rects() -> Dictionary:
	var out := {}
	for k in h.btn:
		if is_instance_valid(h.btn[k]) and h.btn[k].is_visible_in_tree():
			out["button " + str(k)] = h.btn[k].get_global_rect()
	for i in h.panels.size():
		for part in ["window", "plate"]:
			if h.panels[i] is Dictionary and h.panels[i].has(part) and h.panels[i][part] != null and is_instance_valid(h.panels[i][part]) and h.panels[i][part].is_visible_in_tree():
				out["%s %d" % [part, i]] = h.panels[i][part].get_global_rect()
	return out


func _name_probs() -> Array:
	var out := []
	var scr := Rect2(h.global_position, h.size)
	var zoom: float = float(h.lay.get("zoom", 1.0)) if h.lay is Dictionary else 1.0
	for c in h.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or not (c is Label or c is Button):
			continue
		var t: String = c.text
		if not t.to_lower().contains("mm"):
			continue
		var r: Rect2 = c.get_global_rect()
		if not scr.intersects(r):
			continue   # a page not on screen
		var font: Font = c.get_theme_font("font")
		var fs: int = c.get_theme_font_size("font_size")
		if fs / h.pt_k * zoom < 13.0 - 0.01:
			out.append("'%s' at %.1f pt" % [t.left(24), fs / h.pt_k * zoom])
		if not scr.grow(1.0).encloses(r):
			out.append("'%s' outside the safe area" % t.left(24))
		var room: float = r.size.x
		if c is Button:
			var sb: StyleBox = c.get_theme_stylebox("normal")
			if sb:
				room -= sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
		if c is Label and c.autowrap_mode != TextServer.AUTOWRAP_OFF:
			for wd in t.split(" "):
				if font.get_string_size(wd, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room + 2.0:
					out.append("'%s' broken inside a word" % t.left(24))
		else:
			var w := 0.0
			for ln in t.split("\n"):
				w = maxf(w, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			if w > room + 2.0:
				out.append("'%s' cut (%d > %d)" % [t.left(24), int(w), int(room)])
	return out


func _fit_look(name: String) -> void:
	await frames()
	if fit_mode == "base":
		fit_base[name] = _fit_rects()
		return
	var p: Array = layout_problems() + _name_probs()
	var now := _fit_rects()
	var was: Dictionary = fit_base.get(name, {})
	for k in was:
		if now.has(k) and (now[k].position.distance_to(was[k].position) > 1.0 or now[k].size.distance_to(was[k].size) > 1.0):
			p.append("%s moved (%s to %s)" % [k, str(was[k]), str(now[k])])
	if not p.is_empty():
		fit_probs[name] = p


func _fit_pages(device: String) -> void:
	await table_at(device, 0, [6, 5, 4])
	tap("roll")
	tap("pass")
	await _fit_look("pass page")
	await table_at(device, 1, [6, 5, 4])
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h._refresh()
	await _fit_look("win screen")
	tap("log_win")
	await _fit_look("log")
	TableScreen.fake_device = device
	await screen([], 1, true, ["gluttony", "lust", "wrath", "pride"], tall_of(device))
	if not fit_names.is_empty():
		h.player_names = fit_names.duplicate()
	h.new_match()
	await _fit_look("setup")
	tap("pick")
	await _fit_look("Sin pick")
	h._on_pick("wrath")
	tap("pick_rules")
	await _fit_look("Sin pick, the rules sheet open")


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


## Two dead ends from the 0.31.0 audit: a token that armed with nothing to tap. Jealous Grasp when every copy seen is
## itself refused, and at 2 players Strike, Cut a Deal and Bite on the turn after a use. Each is now dimmed with the
## rules' reason, and nothing on the turn screen moves when it dims (requirement 46).
func test_dead_ends() -> void:
	TableScreen.fake_safe = true
	# Jealous Grasp: Slow Drip paid out for Sloth, and Envy scores 120
	await screen([4, 1, 1], 1, false, ["sloth", "envy", "wrath", "pride"], 2340)
	turns(1)
	give(1, 400)
	tap("ready")
	tap("roll")
	await frames()
	var off := sig()
	check("Grasp, the only copy refused: the token is dimmed with the copy's reason, and cannot be armed (%s)" % words("grasp"), not can_tap("grasp") and words("grasp") == "Jealous Grasp · Scored 120+"
		and str(h.btn.grasp.get_meta("token")) == "off" and h.act.is_empty() and can_tap("pass"))
	await press("grasp")
	check("a tap on it puts the rules' reason in the hint (%s)" % h.title.text, h.title.text == "Jealous Grasp: You scored 120 or more this turn." and h.act.is_empty())
	await frames()
	var lp := layout_problems()
	check("nothing cut off or off screen with Grasp dimmed (%s)" % "; ".join(lp.slice(0, 3)), lp.is_empty())
	h.s.seats[1].last_score = 40   # the same turn with a roll under 120: the copy would pay
	h._refresh()
	await frames()
	check("with the copy open the token is live (%s)" % words("grasp"), can_tap("grasp") and words("grasp") == "Jealous Grasp · -20: copy Slow Drip")
	var moved := _same(off, sig())
	check("Grasp dimmed or live: nothing on the turn screen moves (%s)" % moved, moved == "")
	# 2 players: Strike and Bite, each the turn after its use
	await screen([], 1, true, ["wrath", "gluttony"], 2340)
	tap("seats2")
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
	check("a tap on it gives the rules' reason (%s)" % h.title.text, h.title.text == "Vengeful Strike: " + Rules.TWO_RUNNING and h.act.is_empty())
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
	tap("seats2")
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


## The Vig pays nothing while Greed is in Purgatory: the card says so, and on Greed's own turn in Purgatory the token's
## second line reads "Off in Purgatory" in place of "Always on". At the three sizes it fits, and nothing moves.
func test_vig_purgatory() -> void:
	for device in TableScreen.SUPPORTED:
		TableScreen.fake_device = device
		await screen([4, 4, 4,  1, 2, 3], 1, false, ["wrath", "greed", "gluttony", "envy"], tall_of(device))
		turns(1)
		tap("ready")
		await frames()
		var free := sig()
		check("%s: a free Greed's token says Always on (%s)" % [device, str(_texts(h.btn.vig))], _texts(h.btn.vig) == ["The Vig", "Always on"] and words("vig") == "The Vig · Always on: +20 a buy")
		tap("roll")
		await frames()
		check("%s: Greed in Purgatory: the token says Off in Purgatory (%s / %s)" % [device, str(_texts(h.btn.vig)), words("vig")], h.s.seats[1].purgatory and _texts(h.btn.vig) == ["The Vig", "Off in\nPurgatory"]
			and words("vig") == "The Vig · Off in Purgatory" and not can_tap("vig"))
		await press("vig")
		check("%s: a tap on it says why (%s)" % [device, h.title.text], h.title.text == "The Vig: pays nothing while you are in Purgatory.")
		await frames()
		var lp := layout_problems() + type_problems()
		var moved := _same(free, sig())
		# the words inside the token's own box: a label wider or taller than its button draws over its neighbours
		var box: Rect2 = h.btn.vig.get_global_rect()
		for l in h.btn.vig.find_children("*", "Label", true, false):
			var need: Vector2 = l.get_minimum_size()
			if need.x > box.size.x - h.pt(4) or not box.grow(0.5).encloses(l.get_global_rect()):
				lp.append("'%s' does not fit its token (%d of %d wide)" % [l.text, int(need.x), int(box.size.x)])
		check("%s: it fits its token, and nothing moves (%s; %s)" % [device, "; ".join(lp.slice(0, 3)), moved], lp.is_empty() and moved == "")
	TableScreen.fake_device = ""
	# Slow Drip is the other always-on ability, and pays nothing in Purgatory either: the same line
	await screen([1, 2, 3], 1, false, ["sloth", "wrath", "gluttony", "envy"])
	tap("ready")
	check("a free Sloth's token says Always on", _texts(h.btn.drip) == ["Slow Drip", "Always on"])
	tap("roll")
	check("Sloth in Purgatory: Slow Drip's token says Off in Purgatory too (%s)" % words("drip"), h.s.seats[0].purgatory and _texts(h.btn.drip) == ["Slow Drip", "Off in\nPurgatory"] and words("drip") == "Slow Drip · Off in Purgatory")
	await screen([4, 4, 4])
	tap("ready")
	for seats_n in [4, 2]:
		check("the Sin card has The Vig's new words at %d players" % seats_n, " ".join(h.sin_card_words("greed", seats_n).map(func(ab): return str(ab[2]))).contains("20 of its price goes to you. Not in Purgatory."))


## The "tap this next" cue (Ben, 2026-11-29): one pulse, on the target windows (c), the usable tokens (a) and the bottom
## button (b: Confirm, or the only thing left). It starts with the moment, stops on any tap, and with nothing tapped
## pulses again at most 3 times. With Reduce Motion nothing pulses: the still form (a thicker edge) shows instead.
func _pulsing(nodes: Array) -> bool:
	for n in nodes:
		if is_instance_valid(n) and float(n.pulse) > 0.0:
			return true
	return false


func _cue_case(name: String, arm: Callable, want: String) -> void:
	h.cue_cycle = 0.12
	h.cue_cycles = 3
	h.cue_idle = 0.15
	await arm.call()
	await _game_wait(0.05)
	var started: bool = h.cue_key.begins_with(want) and h.cue_runs == 1 and _pulsing(h.cue_nodes) and not h.cue_nodes.is_empty()
	check("%s: the cue starts with the moment (%s, %d pulsing, run %d)" % [name, h.cue_key, h.cue_nodes.size(), h.cue_runs], started)
	tap("sin0")   # any tap: a Sin card opened and closed
	if can_tap("seat_sin"):
		tap("seat_sin")   # Stage 10d: nothing armed, the portrait opened the seat card first
	tap("close")
	await _game_wait(0.02)
	check("%s: any tap stops it (pulsing %s, runs %d)" % [name, str(_pulsing(h.cue_nodes)), h.cue_runs], not _pulsing(h.cue_nodes) and h.cue_runs == 1 and h.cue_key.begins_with(want))
	var one: float = h.cue_cycle * h.cue_cycles + h.cue_idle
	await _game_wait(one + 0.05)
	check("%s: nothing tapped: it pulses again (run %d)" % [name, h.cue_runs], h.cue_runs == 2 and _pulsing(h.cue_nodes))
	await _game_wait(one * 4.0)
	check("%s: at most 3 times when idle (runs %d, then still)" % [name, h.cue_runs], h.cue_runs == 4 and not _pulsing(h.cue_nodes))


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
	await _cue_case("c (the target windows)", func(): tap("bite"), "c:")
	var wins := true
	for n in h.cue_nodes:
		wins = wins and n.get_parent().has_meta("edge")
	check("c: the pulse is on the windows' edges (%d)" % h.cue_nodes.size(), wins and h.cue_nodes.size() == 3)
	tap("bite")   # backs out
	# b: Feast armed, the bottom button confirms
	await _cue_case("b (Confirm on the bottom button)", func(): tap("feast"), "b:confirm")
	check("b: the pulse is on the bottom button", h.cue_nodes.size() == 1 and h.cue_nodes[0].get_parent() == h.btn.confirm)
	tap("confirm")
	# b: nothing else to do but End turn (Feast used, Bite once a turn gone, the die bought)
	tap("buy")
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
	check("Reduce Motion, c: the target windows have the thicker edge and nothing pulses", rest and h.cue_runs == 0)
	tap("bite")
	tap("feast")
	await frames()
	check("Reduce Motion, b: Confirm has its still outline and nothing pulses", h.cue_key.begins_with("b:confirm") and h.cue_nodes.size() == 1 and float(h.cue_nodes[0].rest) == 1.0 and float(h.cue_nodes[0].pulse) == 0.0 and h.cue_runs == 0)
	await create_timer(1.0).timeout
	check("Reduce Motion: nothing repeats when idle (runs %d)" % h.cue_runs, h.cue_runs == 0 and float(h.cue_nodes[0].pulse) == 0.0)
	h.animate = false
	h.reduce_motion = false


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
	check("11a: after Feast, +240 from 400; Roll +150, Feast +90, TOTAL 640 (%s / %s / %s)" % [_score_text(), h.text.text, ledger_text()], _score_text() == "+240" and h.text.text == "from 400" and ledger_text() == "Roll +150 Feast +90 TOTAL 640" and h.text.visible)
	tap("buy")
	check("11a: and a buy after it adds its own row, +190 (%s / %s)" % [_score_text(), ledger_text()], _score_text() == "+190" and ledger_text() == "Roll +150 Feast +90 Buy a die −50 TOTAL 590" and h.s.seats[0].points == 590)


## The big number on the table now.
func _score_text() -> String:
	for c in h.table_node.find_children("*", "Label", true, false):
		if c.has_meta("score"):
			return c.text
	return ""


## How many dice of a rival row carry the borrowed ring (an orange outline drawn by _ring).
func _ringed_dice(row: Control) -> int:
	var n := 0
	for d in row.get_children():
		if d.has_meta("waiting"):
			continue
		var sb = d.get_theme_stylebox("panel")
		for c in d.get_children():
			if c is Panel and c.get_theme_stylebox("panel") is StyleBoxFlat and c.get_theme_stylebox("panel").border_color.is_equal_approx(h.BORROWED):
				n += 1
				break
		if sb is StyleBoxFlat and sb.border_color.is_equal_approx(h.BORROWED):
			n += 1
	return n


## The leader's crowns drawn in this node.
func _crowns(n: Node) -> int:
	return n.find_children("*", "Control", true, false).filter(func(c): return c is TableScreen._Crown).size()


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
	check("7e 3.3: Feast's tag reads POT +90 on one line, above its die and clear of it, its words %.1f points inside the rim at top and bottom (tag %s, words %s, die %s)" % [h.TAG_PAD_Y, str(tag.get_global_rect() if tag != null else null), str(tl.get_global_rect() if tl != null else null), str(fed.get_global_rect() if fed != null else null)],
		tag != null and tl.text == "POT +90" and not tl.text.contains("\n") and tag.get_global_rect().end.y <= fed.get_global_rect().position.y - 1.0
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


## The empty spacers of a page's column (expanding Controls with nothing in them), top to bottom.
func _spacers(v: Node) -> Array:
	return v.get_children().filter(func(c): return c.get_class() == "Control" and c.get_child_count() == 0 and c.size_flags_vertical == Control.SIZE_EXPAND_FILL)


## The page column (a VBoxContainer holding the page's buttons) under a node, whose spacers share its free height.
func _column_of(n: Node, key: String) -> VBoxContainer:
	var b: Node = h.btn.get(key)
	while b != null and b != n:
		if b is VBoxContainer and _spacers(b).size() > 0:
			return b
		b = b.get_parent()
	return null


## Stage 7f (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md, "Stage 7f").
func test_stage7f() -> void:
	# 1, "Pass + secret pick": the pass page's and the secret pick's words and picture sit centered in the free height
	# (the spacer above them as tall as the one above the buttons); setup stays top-aligned (one spacer, under its block)
	check("7f 1: centering is set per page: pass and secret pick on, setup off", TableScreen.CENTERED == {"pass": true, "secret_pick": true, "setup": false})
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
		give(0, 400)
		turns(4)
		tap("ready")
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("allure")
		tap("target1")
		tap("target2")
		tap("ready")
		await frames()
		col = _column_of(h.view_root, "lock")
		sp = _spacers(col) if col != null else []
		check("7f 1: %s, secret pick: two spacers of one height (%s)" % [dev, str(sp.map(func(c): return c.size.y))], col != null and col.has_meta("centered") and sp.size() == 2 and absf(sp[0].size.y - sp[1].size.y) <= 1.0)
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


## Rings the first die on the table, as Purgatory or a borrowed die does.
func _ring_first(color: Color) -> void:
	h._ring(h.n_dice(0)[0], color, h.px(2))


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
		# the pot: Feast's die burns away in its place and forms in the dish, which squashes and lights; then a die bought
		# out of it burns away there (the dish dips) and forms in its slot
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
		var at_pot: bool = forms.size() == 1 and ((forms[0].get_meta("box") as Rect2).position + forms[0].core.get_center()).distance_to(pot_c) < 1.0
		var flying: int = h.fx_layer.get_children().filter(func(c): return c.has_meta("flying")).size()
		# Stage 8i: in the dish it forms dim with no flare (POT_FLARE_LIGHT 0), in both modes
		check("8 motion, %s: Feast's die %s where it was (x %.0f, its place %.0f) and fades in dim in the dish, no flare (%s), nothing flies (%d)" % [tag, "fades out" if reduce else "burns away with embers and smoke", burn_x, hole_x, str(at_pot), flying],
			burns.size() == 1 and absf(burn_x - hole_x) < 1.0 and (lit_burns == 0) == reduce and at_pot and forms[0].light == null and forms[0].dim == h.POT_DIE_LIGHT and flying == 0)
		await _game_wait(h.move_lands_at() - h.REFORM_AT - 0.05 + h.POT_REACT * 0.3)
		var squashed: bool = h.pot_chip.squash != Vector2.ONE and h.pot_chip.lit > 0.0 and h.pot_chip.scale == Vector2.ONE
		await _game_wait(h.POT_REACT + 0.3)
		if reduce:
			check("8 motion, Reduce Motion: the dish does not react, the die's coming is heard (%s)" % str(fed), not h.pot_chip.has_meta("reacting") and fed.has(["die_land", h.LAND_BUZZ_MS]))
		else:
			check("8 motion, motion on: the dish squashes (drawn, its number and the die in it unsquashed) and its rim lights as the die forms in it, then rests (%s), heard" % str(h.pot_chip.squash),
				squashed and h.pot_chip.squash == Vector2.ONE and h.pot_chip.lit == 0.0 and fed.has(["die_land", h.LAND_BUZZ_MS]))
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
		# Stage 8i: the form in the pot's dish has no embers (POT_FLARE_LIGHT 0), so only the burn in the row is lit
		check("8f Feast, %s: one burn, one form, %s; nothing flies (%s)" % [tag, "plain fades" if reduce else "embers on the burn, none in the dish", _watch_words(w)],
			w.burns == 1 and w.forms == 1 and w.moved < 0.5 and w.outside.is_empty() and w.over.is_empty() and w.lit == (0 if reduce else 1) and w.flying == 0)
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


## Steps the game's own clock by seconds in fixed 1/60 s steps: every tween in the tree (the page's motion, the score's
## count, and since Stage 10a every delayed call the screen makes: TableScreen._after) is paused and moved on by exactly
## that step each frame, whatever time the frame took on the machine. A tween made during a step (a callback's, or a die
## move started on the frame's signal) is taken in and stepped in the same step. _game_release() hands them all back to
## the tree's own processing.
func _game_step(seconds: float) -> void:
	var dt: float = 1.0 / 60.0
	var n: int = int(ceil(seconds / dt - 0.0001))
	for i in n:
		var done := {}
		for again in 8:
			var fresh := false
			for tw in get_processed_tweens():
				if not tw.is_valid() or done.has(tw):
					continue
				done[tw] = true
				if tw.is_running():
					tw.pause()
					_stepped[tw] = true
				if _stepped.has(tw):
					tw.custom_step(dt)
					fresh = true
			if not fresh:
				break
		await process_frame


var _stepped := {}


func _game_release() -> void:
	for tw in _stepped:
		if tw != null and tw.is_valid():
			tw.play()
	_stepped.clear()


## Waits seconds on the game's own clock (_game_step), then hands the tweens back (_game_release): a check that samples a
## moment of the screen's motion uses this, never a SceneTree timer, the machine's ticks or a count of frames, which a
## slow frame on a loaded machine moves against the game (Stage 10a: the 8i pot check that failed run 63).
func _game_wait(seconds: float) -> void:
	await _game_step(seconds)
	_game_release()


## Watches the effects layer for seconds: every ember effect (_Ember) that shows, counted by mode, where its die square's
## center is, how far it ever moves from where it started (moved, px), whether all it drew stayed inside its own rect
## (outside: the ones that did not), and which of the rects that must stay clear it covers (over: the score, its line,
## the hint and every button on the page, gathered here, not read from the code; one that touches the
## die's own square counts too). flying: any node still marked as flying (none since 8f).
func _watch_embers(seconds: float) -> Dictionary:
	var seen := {}
	var w := {"burns": 0, "forms": 0, "lit": 0, "moved": 0.0, "outside": [], "over": [], "burn_at": [], "form_at": [], "flying": 0}
	for step in int(ceil(seconds * 60.0 - 0.0001)):
		await _game_step(1.0 / 60.0)   # the game's own clock (Stage 10a)
		if h.fx_layer == null or not is_instance_valid(h.fx_layer):
			continue
		w.flying = maxi(w.flying, h.fx_layer.get_children().filter(func(c): return c.has_meta("flying")).size())
		for e in h.embers_now():
			var id: int = e.get_instance_id()
			var core: Rect2 = Rect2(e.global_position + e.core.position, e.core.size)
			if not seen.has(id):
				seen[id] = e.global_position
				if e.get_meta("ember") == "burn":
					w.burns += 1
					w.burn_at.append(core.get_center())
				else:
					w.forms += 1
					w.form_at.append(core.get_center())
				if e.light != null:
					w.lit += 1
			w.moved = maxf(w.moved, e.global_position.distance_to(seen[id]))
			if e.drawn.size != Vector2.ZERO and not Rect2(Vector2.ZERO, e.size).grow(0.5).encloses(e.drawn):
				if not w.outside.has(id):
					w.outside.append(id)
			var mine: Rect2 = e.get_global_rect()
			for k in _clear_rects():
				if mine.intersects(k[1]):
					var what: String = "%s over %s" % [e.get_meta("ember"), k[0]]
					if not w.over.has(what):
						w.over.append(what)
	_game_release()
	return w


func _watch_words(w: Dictionary) -> String:
	return "%d burns, %d forms, %d with embers, moved %.1f px, %d outside their rect, over: %s" % [w.burns, w.forms, w.lit, w.moved, w.outside.size(), str(w.over)]


## The rects the embers must stay off, with a name each: the score, its line, the hint, every button (not the pot's
## number: it fills the dish, where a die burns away from or forms in the pot).
func _clear_rects() -> Array:
	var out: Array = []
	var named := {"the score": h.score_label, "the line": h.text, "the hint": h.title}
	for nm in named:
		var n = named[nm]
		if n != null and is_instance_valid(n) and h.page != null and h.page.is_ancestor_of(n) and n.is_visible_in_tree():
			out.append([nm, n.get_global_rect()])
	if h.page != null:
		for b in h.page.find_children("*", "BaseButton", true, false):
			if b.is_visible_in_tree():
				out.append(["a button (%s)" % b.name, b.get_global_rect()])
	return out


## Stage 8g, the score ledger (Ben, 2026-12-07; cards "A: ledger (Rec.)" and "19–20 pt, bone (Rec.)"): the big +N with
## "from 630" under it; under POT the rows, a rule and TOTAL. On every supported size at 2, 3 and 4 players: Feast then a
## buy has every row; the rows add up to TOTAL; nothing in the ledger leaves its column, meets "from N", the dice, the
## pot or a card in the band; the sizes and inks. Then the shortened forms, Purgatory (no ledger) and before the roll.
func _ledger_parts() -> Dictionary:
	var out := {"labels": [], "amounts": [], "notes": [], "total": null, "word": null, "rule": null, "all": []}
	for c in h.ledger_node.get_children():
		if not c.visible:
			continue
		out.all.append(c)
		if c.has_meta("ledger_label"):
			out.labels.append(c)
		elif c.has_meta("ledger_amount"):
			out.amounts.append(c)
		elif c.has_meta("ledger_note"):
			out.notes.append(c)
		elif c.has_meta("ledger_total"):
			out.total = c
		elif c.has_meta("ledger_rule"):
			out.rule = c
		elif c is Label and c.text == "TOTAL":
			out.word = c
	return out


## The rows add up: "from N" plus each amount is TOTAL, and TOTAL is the player's points.
func _ledger_adds() -> bool:
	var parts := _ledger_parts()
	var from_n := int(h.text.text.trim_prefix("from "))
	var sum := from_n
	for a in parts.amounts:
		sum += int(a.get_meta("ledger_amount"))
	return parts.total != null and int(parts.total.get_meta("ledger_total")) == h.s.seats[h.s.turn].points and (parts.amounts.is_empty() or sum == h.s.seats[h.s.turn].points)


## Nothing of the ledger meets these rects (global), and every text fits its own box.
func _ledger_clear(of: Array) -> String:
	var bad := []
	var col: Rect2 = h.ledger_node.get_global_rect()
	for c in _ledger_parts().all:
		var r: Rect2 = c.get_global_rect()
		if not col.grow(0.5).encloses(r):
			bad.append("%s out of its column" % c.name)
		for o in of:
			if r.intersects(o):
				bad.append("'%s' meets %s" % [c.text if c is Label else "the rule", str(o)])
		if c is Label:
			var w: float = c.get_theme_font("font").get_string_size(c.text.get_slice("\n", 0), HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			if w > c.size.x + 0.5:
				bad.append("'%s' %.0f px wide in %.0f" % [c.text, w, c.size.x])
	return "; ".join(bad)


func test_stage8g() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			tap("roll")
			tap("feast")
			tap("confirm")
			tap("buy")
			await frames()
			var parts := _ledger_parts()
			var dice_r: Rect2 = h.tray.get_global_rect()
			var pot_r: Rect2 = h.pot_chip.get_global_rect()
			var why: String = _ledger_clear([dice_r, pot_r, h.text.get_global_rect(), h.score_label.get_global_rect()])
			# Stage 8h ("Merge sooner, keep 8 pt"): every row where TOTAL keeps 8 pt above the dice (4 players), else Roll and
			# Feast merged into Earlier (2 and 3 players, where every row would bring it to 6)
			var full_ok: bool = ledger_text() == "Roll +150 Feast +90 Buy a die −50 TOTAL 820" and h.ledger_node.get_meta("form") == "full"
			var merged_ok: bool = ledger_text() == "Earlier +240 Buy a die −50 TOTAL 820" and h.ledger_node.get_meta("form") == "earlier"
			check("8g: %s at %d players, Feast then a buy: +190 from 630 (Stage 11a: the turn's total change), %s; every row or Earlier, adds up; clear of the dice, the pot, the score and \"from N\" (%s)" % [dev, n, ledger_text(), why],
				_score_text() == "+190" and h.text.text == "from 630" and (full_ok if n == 4 else merged_ok) and _ledger_adds() and why == "")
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

	# the worst case, at 4 players on the iPhone: Slowed by Aura, Feast, a die bought, then Wrath's Spark on the roll
	await table_at("iphone", 0, [6, 5, 4, 2, 1, 3, 6], ["gluttony", "wrath", "sloth", "pride"], func(): h.s.seats[0].lethargic = true)
	tap("roll")
	tap("feast")
	tap("confirm")
	tap("buy")
	tap("spark_out")
	spark_pick(0)
	await frames()
	var why4: String = _ledger_clear([h.tray.get_global_rect(), h.pot_chip.get_global_rect(), h.text.get_global_rect()])
	check("8g worst case: iPhone, 4 players: %s (%s); Roll and Feast merged into Earlier (Stage 8h: four rows would bring TOTAL within 8 pt of the dice's row), the note dropped; adds up; clear (%s)" % [ledger_text(), h.ledger_node.get_meta("form"), why4],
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


## Stage 8h (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md): the ledger's TOTAL keeps 8 pt above the
## dice (merging sooner) and is alone while a choice card is up; the embers' stronger values; a die forming in or burning
## away from the pot is POT_DIE of the dish, under "POT n", the dish's squash drawn so neither moves; a lent die burns
## away and forms blank.
func _total_clear() -> float:
	var parts := _ledger_parts()
	var top: float = h.tray.get_global_rect().position.y   # the dice's row (6 or more dice are drawn smaller, lower in it)
	var foot: float = parts.total.get_global_rect().end.y - h.LEDGER_TOTAL_INK_FOOT * h.pt_k
	return (top - foot) / h.pt_k


func test_stage8h() -> void:
	# the ledger: Feast then a buy, and the worst case, on every supported size at 2, 3 and 4 players
	var forms: Array = []
	var bad: Array = []
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			for worst in [false, true]:
				var need: Array = ["gluttony", "wrath", "sloth", "pride"] if worst and n >= 3 else ["gluttony", "wrath", "lust", "pride"]
				await table_at(dev, 0, [6, 5, 4, 2, 1, 3, 6] if worst else [4, 5, 6], need.slice(0, n), func(): if worst and n >= 3: h.s.seats[0].lethargic = true)
				tap("roll")
				tap("feast")
				tap("confirm")
				tap("buy")
				if worst:
					tap("spark_out")
					spark_pick(0)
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
	var under: bool = pf.size() == 1 and pf[0].get_index() < h.pot_label.get_index()
	var side: float = pf[0].core.size.x if pf.size() == 1 else 0.0
	var in_fx: int = h.fx_layer.get_children().filter(func(c): return c.get_meta("ember", "") == "form").size()
	var w: Dictionary = await _watch_embers(h.ANIM_DIE)
	var still_label: bool = h.pot_label.get_global_rect().is_equal_approx(label_rect) and h.pot_chip.scale == Vector2.ONE
	check("8h pot, Feast: the die forms in the dish (%s, none on the effects layer: %d), under POT n (%s), %.1f of the dish's %.1f px (want %.2f), the number and the dish's node unmoved, unscaled (%s); %s" % [str(pf.size()), in_fx, str(under), side, dish.size.x, h.POT_DIE, str(still_label), _watch_words(w)],
		under and in_fx == 0 and absf(side - minf(dish.size.x, dish.size.y) * h.POT_DIE) < 0.6 and still_label and w.moved < 0.5 and w.outside.is_empty())
	# Stage 8i: the ring is gone (the number reads without it: build/main_screen/stage8i/)
	var ring: int = h.pot_label.get_theme_constant("outline_size")
	check("8i pot: POT n has no ring (%d px)" % ring, ring == 0)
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


## Stage 8i (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md): a die forming in or leaving the pot's dish is
## about half the dish and dim, with no flare, and "POT n" has no ring; a bought die is blank in the dish and in its slot;
## a lender's burn sits beside its row where that place is on the screen and clear of the other seats' dice, else on its
## last die (the middle seats at 4 players, 14 pt apart: a question for Ben in handoff_stage_8i.md).
func _ember_global(e) -> Rect2:
	return Rect2((e.get_meta("box") as Rect2).position + e.core.position, e.core.size)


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
	var ok: bool = pf.size() == 1 and absf(pf[0].core.size.x - half) < 0.6 and pf[0].dim <= 0.5 and pf[0].light == null and not pf[0].blank
	check("8i pot, Feast: the die forms in the dish at half its width (%.1f of %.1f), dim (%.2f), no flare (%s)" % [pf[0].core.size.x if pf.size() == 1 else 0.0, half, pf[0].dim if pf.size() == 1 else -1.0, str(pf[0].light == null) if pf.size() == 1 else "-"], ok)
	await _game_wait(h.ANIM_DIE + 0.2)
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


## Stage 8b, the Master owns Purgatory (Ben's cards after 6b and during 8b): he comes out of the dark where he stands on
## the fall, laughs once slowly and recedes; the header's words fade while he is up and PURGATORY stays in front; he
## watches the escape roll, laughs on a failed one, starts and lets go on a freeing one; the held window and the carved
## dice; the Menu's Reduce motion switch is saved and holds every move; still and headless he is not on the table.
func _sample_master(m: Control, secs: float) -> Array:
	var out := []
	for step in int(ceil(secs * 60.0)):   # the game's own clock (Stage 10a), one 1/60 s step a sample
		if not is_instance_valid(m):
			break
		out.append({"rise": m.rise, "laugh": m.laugh, "back": m.back, "pos": m.fig.position, "flinch": m.flinch,
			"eye": m.eyes[0].modulate.a if m.eyes[0].visible else 0.0,
			"score": h.score_label.self_modulate.a if is_instance_valid(h.score_label) else -1.0,
			"line": h.text.self_modulate.a if is_instance_valid(h.text) else -1.0,
			"banner": h.banner.self_modulate.a * h.banner.modulate.a if h.banner != null and is_instance_valid(h.banner) else -1.0})
		await _game_step(1.0 / 60.0)
	_game_release()
	return out


func _peaks(vals: Array) -> int:
	var n := 0
	for k in range(1, vals.size() - 1):
		if vals[k] > 0.05 and vals[k] >= vals[k - 1] and vals[k] > vals[k + 1]:
			n += 1
	return n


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


## Each seat's window art on the turn screen (the _Arch under its button).
func _seat_arts() -> Array:
	var out := []
	for i in h.s.seats.size():
		var b = h.panels[i].get("window") if i < h.panels.size() else null
		out.append(b.get_child(0) if b != null and is_instance_valid(b) and b.get_child_count() > 0 else null)
	return out


## Stage 9 (D, living portraits at the table): only the window of the seat whose turn it is moves, from its Sin's frames
## (or Wrath's puppet), and only that Sin's frames are in memory; the others draw their stills. The holds are the Sin
## pick's: Reduce Motion (the Menu's switch, flipped on the page as it is), motion off (still, headless) and the main menu
## over the table hold it on its still and let its frames go; the pass page has none; the next turn's seat takes over and
## the last one's frames let go; a seat the Master holds (Purgatory) does not move.
func test_stage9() -> void:
	var SL = TableScreen.SinLive
	SL.focus("")
	await screen([4, 5, 1, 4, 5, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.animate = true
	tap("ready")
	await frames(2)
	var arts := _seat_arts()
	var lives: Array = []
	for i in arts.size():
		if arts[i] != null and arts[i].live:
			lives.append(i)
	var a0 = arts[0]
	check("9: only the active seat's window is live (%s), for its Sin (%s), moving, its frames asked for (%s)" % [str(lives), a0.live_sin if a0 else "-", SL.focused],
		lives == [0] and a0.live_sin == "pride" and not a0.live_hold and a0.hold_tex and h.table_live == "pride" and SL.focused == "pride")
	var others_still := true
	for i in [1, 2, 3]:
		if arts[i] == null or arts[i].live or arts[i].tex == null or not arts[i].tex.resource_path.ends_with("%s_window.png" % h.s.seats[i].sin):
			others_still = false
	check("9: the other seats draw their stills", others_still)
	var lp = SL.of("pride")
	for f in 600:
		await process_frame
		if lp.ready():
			break
	var t0: float = lp.t
	var n0: String = lp.name_at(int(floor(lp.t * lp.fps)))
	await frames(30)
	check("9: its frames load (%d) and its clock runs (%.2f to %.2f s, frame %s to %s)" % [lp.frames.size(), t0, lp.t, n0, lp.name_at(int(floor(lp.t * lp.fps)))],
		lp.ready() and lp.t > t0 + 0.05)
	# Reduce Motion from the Menu's switch: held on its still at once, frames let go; off again, it moves again
	h.set_reduce_setting(true)
	await frames(2)
	var held_ok: bool = a0.live_hold and SL.focused == "" and lp.frames.is_empty()
	h.set_reduce_setting(false)
	await frames(2)
	check("9: Reduce Motion holds it on its still and lets its frames go (%s); off, it moves again (%s, %s)" % [str(held_ok), SL.focused, str(a0.live_hold)],
		held_ok and SL.focused == "pride" and not a0.live_hold)
	# the main menu over the table
	h.main_menu.visible = true
	h._room_sync()
	var menu_ok: bool = SL.focused == "" and a0.live_hold
	h.main_menu.visible = false
	h._room_sync()
	check("9: under the main menu nothing is loaded or moving; back at the table it moves (%s)" % SL.focused, menu_ok and SL.focused == "pride")
	# the turn passes: the pass page draws no moving window but loads the next seat's (Stage 10a: Wrath's puppet layers,
	# on a thread, Pride's frames let go), so his window moves from the first frames of his turn screen
	tap("roll")
	await _game_wait(h.reveal_at + h.SCORE_COUNT + 0.4)   # the score and End Turn wait for the last die
	tap("pass")
	await frames(2)
	var w = SL.of("wrath")
	var pass_ok: bool = h.view == "handover" and h.table_live == "wrath" and SL.focused == "wrath" and lp.frames.is_empty() and _seat_arts().all(func(x): return x == null)
	for f in 600:   # the phone being passed: until the thread has his layers (a wait for the loads, not a sample)
		SL.advance(0.0)
		if w.pending.is_empty():
			break
		await process_frame
	tap("ready")
	await frames(2)
	arts = _seat_arts()
	var a1 = arts[1]
	var up_at_once: bool = a1.puppet != null   # no load left for his turn screen to wait on
	var r0: float = a1.puppet.head.rotation if a1.puppet else 0.0
	await frames(20)
	check("9: the pass page draws no window and loads the next seat's Sin (%s); on Player 2's turn Wrath's window moves as his puppet at once (%s, %s, head %.4f to %.4f rad) and Pride's is a still again" % [str(pass_ok), SL.focused, str(up_at_once), r0, a1.puppet.head.rotation if a1.puppet else 0.0],
		pass_ok and up_at_once and SL.focused == "wrath" and w.ready() and a1.live and a1.puppet != null and a1.puppet.head.rotation != r0 and not arts[0].live and pride_still(arts[0]))
	# motion off (still, headless): held on the still, no puppet, nothing loaded
	h.animate = false
	h._refresh()
	await frames(2)
	arts = _seat_arts()
	check("9: with motion off the window holds its still: no puppet, nothing loaded (%s)" % SL.focused,
		arts[1].live and arts[1].live_hold and arts[1].puppet == null and SL.focused == "" and w.frames.is_empty())
	# a seat the Master holds
	h.animate = true
	h.s.seats[1].purgatory = true
	h._refresh()
	await frames(2)
	arts = _seat_arts()
	check("9: a seat in Purgatory (his look in its window) does not move (%s)" % SL.focused, not arts[1].live and h.table_live == "" and SL.focused == "")
	# Stage 10a: nor is anything loaded for it on its pass page
	h.view = "handover"
	h._refresh()
	await frames(2)
	check("10a: the pass page of a seat in Purgatory loads nothing (%s, %s)" % [h.table_live, SL.focused], h.view == "handover" and h.table_live == "" and SL.focused == "")
	h.view = "turn"
	h.s.seats[1].purgatory = false
	h.animate = false
	h._refresh()


func pride_still(a) -> bool:
	return a != null and a.tex != null and a.tex.resource_path.ends_with("pride_window.png")


## Stage 10a (MAIN_SCREEN_STAGES.md, "10a: build fixes and a measuring build"), the guards that fail loudly if a fix stops
## holding: the screen's delayed calls are all on the game's own clock (tweens: _after), so the tests can step them; the
## moving windows' art has mipmaps and is drawn with them (the fuzz); the hidden performance readout is off by default,
## switched on the Test notes card and saved, and says its four lines; a load is noted only when it is a real read.
func test_stage10a() -> void:
	var src := FileAccess.get_file_as_string("res://ui/table_screen.gd")
	var timers: int = src.count("create_timer(")
	var ticks: Array = []
	var k := src.find("Time.get_ticks")
	while k >= 0:
		ticks.append(src.substr(src.rfind("\n", k) + 1, 60).strip_edges())
		k = src.find("Time.get_ticks", k + 1)
	# the one use left is the candlelight's slow swell (_BoardLight), a look that no rule or check reads
	check("10a: the screen's delayed calls are on the game's clock: no SceneTree timer (%d), the machine's ticks only for the candlelight's swell (%s)" % [timers, str(ticks)],
		timers == 0 and ticks.size() == 1 and str(ticks[0]).contains("_flick_at"))
	# mipmaps on every frame, layer and still a moving window draws, the window's filter, the blend shader's sampler
	var no_mips: Array = []
	var dirs := DirAccess.get_directories_at("res://assets/art/runtime/sins/live/")
	var files: Array = []
	for d in dirs:
		for f in DirAccess.get_files_at("res://assets/art/runtime/sins/live/%s/" % d):
			if f.ends_with(".png.import"):
				files.append("res://assets/art/runtime/sins/live/%s/%s" % [d, f])
	for sn in preload("res://game/config.gd").SINS:
		files.append("res://assets/art/runtime/sins/%s_window.png.import" % sn)
	for f in files:
		if not FileAccess.get_file_as_string(f).contains("mipmaps/generate=true"):
			no_mips.append(f.get_file())
	var arch = TableScreen._Arch.new()
	var filt: int = arch.texture_filter
	arch.free()
	check("10a: every moving window's frame, layer and still has mipmaps (%d files, without: %s), and the window draws with them (%d)" % [files.size(), str(no_mips.slice(0, 4)), filt],
		files.size() > 200 and no_mips.is_empty() and filt == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	# the readout: off by default; on and off on the Test notes card, saved
	var notes_was: bool = TableScreen.test_notes
	TableScreen.test_notes = true
	await screen([4, 5, 6], 1, false)
	var off_first: bool = h.perf != null and not h.perf.visible and not h.perf_setting
	tap("menu")
	tap("menu_main")
	if can_tap("confirm_yes"):
		tap("confirm_yes")
	await frames(2)
	tap("notes")
	await frames(2)
	var says_off: bool = h.btn.has("notes_perf") and h.btn.notes_perf.text == "Performance readout: Off"
	tap("notes_perf")
	await frames(2)
	var on_now: bool = h.perf.visible and h.perf_setting and h.btn.notes_perf.text == "Performance readout: On"
	var c := ConfigFile.new()
	var saved: bool = c.load(TableScreen.settings_path) == OK and bool(c.get_value("debug", "perf_readout", false))
	await frames(30)
	var words: String = h.perf.words()
	var lines: PackedStringArray = words.split("\n")
	var shape: bool = lines.size() == 4 and lines[0].begins_with("FRAME ") and lines[1].begins_with("WORST ") and lines[2].begins_with("TEX ") and lines[3].begins_with("LOAD ")
	var in_corner: bool = h.perf.label.position.x < h.size.x * 0.2 and h.perf.label.mouse_filter == Control.MOUSE_FILTER_IGNORE and h.perf.back.mouse_filter == Control.MOUSE_FILTER_IGNORE
	check("10a readout: off by default (%s), the Test notes card's switch says Off (%s), turns it on and saves it (%s, %s); four lines, small in the top-left corner, taking no taps (%s, %s): %s" % [str(off_first), str(says_off), str(on_now), str(saved), str(shape), str(in_corner), words.replace("\n", " | ")],
		off_first and says_off and on_now and saved and shape and in_corner)
	var again = TableScreen.new()
	again.rng = Faces.new([4])
	root.add_child(again)
	await frames(2)
	var kept: bool = again.perf.visible
	again.queue_free()
	tap("notes_perf")
	await frames(2)
	check("10a readout: on again at the next launch (%s); off from the card, saved off (%s)" % [str(kept), str(not h.perf.visible)],
		kept and not h.perf.visible and not h.perf_setting and c.load(TableScreen.settings_path) == OK and not bool(c.get_value("debug", "perf_readout", true)))
	TableScreen.test_notes = notes_was
	# a load is noted when it is a real read, not when the cache has it
	var PR = TableScreen.PerfReadout
	PR.clear_loads()
	var held = PR.load_timed("res://assets/art/runtime/sins/live/greed/idle_03.png", "probe")
	var first: int = PR.load_count
	var held2 = PR.load_timed("res://assets/art/runtime/sins/live/greed/idle_03.png", "probe")
	check("10a readout: a real load is noted with its cost, a cached one is not (%d, then %d: %s)" % [first, PR.load_count, str(PR.loads)],
		held != null and held2 == held and first == 1 and PR.load_count == 1 and str(PR.loads[0].what) == "probe" and float(PR.loads[0].ms) >= 0.0)
	PR.clear_loads()

	# the Sin pick opens with its card rising as one piece: its size never changes, so its room is not built again
	await screen([4, 5, 6], 1, true)
	h.animate = true
	h.reduce_motion = false
	h._refresh()
	await frames(2)
	var b0: int = h.pick_room.builds
	var sizes := {}
	tap("pick")
	var rose := false
	for step in int(ceil((h.ANIM_CARD + 0.1) * 60.0)):
		await _game_step(1.0 / 60.0)
		sizes[str(h.pick_card.size)] = true
		rose = rose or h.pick_card.position.y > 0.5
	_game_release()
	check("10a: the Sin pick's card rises (%s) at one size the whole way (%s), and its room is not built again (%d builds, was %d)" % [str(rose), str(sizes.keys()), h.pick_room.builds, b0],
		rose and sizes.size() == 1 and h.pick_room.builds == b0 and h.pick_card.position.y == 0.0)
	h.animate = false


## Stage 10b4: the quick wins that have no check elsewhere (touch, dimming, the Master sent back, Rematch) and the
## Master's tithe on the table (the harness turns the tithe off for every other test: rules_over).
func test_stage10b4() -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	# --- quick win 2: every button answers a touch: a shrink, or a fade under Reduce Motion, and a haptic tick
	await screen([4, 5, 6])
	tap("ready")
	var untouched: Array = h.find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree() and not b.has_meta("touch"))
	check("10b4 touch: every button on the turn page answers a touch (%d without: %s)" % [untouched.size(), str(untouched.slice(0, 3).map(func(b): return b.name))], untouched.is_empty() and h.btn.roll.has_meta("touch"))
	h.animate = true
	h.reduce_motion = false
	var n0: int = h.touch_n
	h.btn.roll.button_down.emit()
	await _game_step(h.TOUCH_S + 0.02)
	var down_scale: Vector2 = h.btn.roll.scale
	h.btn.roll.button_up.emit()
	await _game_wait(h.TOUCH_S + 0.02)
	check("10b4 touch: down shrinks the button to the main menu's press scale (%s), up brings it back (%s), one tick (%d)" % [str(down_scale), str(h.btn.roll.scale), h.touch_n - n0],
		down_scale.is_equal_approx(Vector2.ONE * h.Room.PRESS_SCALE) and h.btn.roll.scale.is_equal_approx(Vector2.ONE) and h.touch_n - n0 == 1)
	h.reduce_motion = true
	var a0: float = h.btn.roll.modulate.a
	h.btn.roll.button_down.emit()
	await _game_step(h.TOUCH_S + 0.02)
	var down_a: float = h.btn.roll.modulate.a
	var still_scale: Vector2 = h.btn.roll.scale
	h.btn.roll.button_up.emit()
	await _game_wait(h.TOUCH_S + 0.02)
	check("10b4 touch under Reduce Motion: a fade (%.2f of %.2f), no shrink (%s), back on release (%.2f)" % [down_a, a0, str(still_scale), h.btn.roll.modulate.a],
		absf(down_a - a0 * h.TOUCH_FADE) < 0.01 and still_scale.is_equal_approx(Vector2.ONE) and absf(h.btn.roll.modulate.a - a0) < 0.01)
	h.reduce_motion = false
	h.animate = false
	h.btn.roll.button_down.emit()
	check("10b4 touch while still: the tick only, nothing moves (%s)" % str(h.btn.roll.scale), h.btn.roll.scale.is_equal_approx(Vector2.ONE) and h.touch_n - n0 == 3)
	h.btn.roll.button_up.emit()

	# --- quick win 9: while an ability with targets is armed, the felt dims and the targets do not
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	check("10b4 dim: nothing is dimmed before an ability is armed", not h.table_node.has_meta("armed_dim") and _meta_count(h, "armed_dim") == 0)
	tap("strike")
	var lit_targets := true
	var targets := 0
	for i in range(1, 4):
		if can_tap("target%d" % i):
			targets += 1
			lit_targets = lit_targets and not h.btn["target%d" % i].has_meta("armed_dim")
	# Stage 10c (Ben's card "Dim targets only (Rec.)"): the felt and the user's own window stay lit
	var own = h.btn.get("sin0", null)
	check("10c dim: Strike armed: the felt stays lit (%s), Wrath's own window stays lit (%s), the %d target windows do not dim (%s; %d dimmed in all)" % [str(h.table_node.modulate), str(own != null and not own.has_meta("armed_dim")), targets, str(lit_targets), _meta_count(h, "armed_dim")],
		not h.table_node.has_meta("armed_dim") and h.table_node.modulate == Color.WHITE and own != null and not own.has_meta("armed_dim") and targets == 3 and lit_targets and _meta_count(h, "armed_dim") == 0)
	tap("strike")
	check("10b4 dim: cancelled, nothing is dimmed (%d)" % _meta_count(h, "armed_dim"), _meta_count(h, "armed_dim") == 0)

	# --- quick win 7: the first fall in a match plays in full; after it a tap sends the Master back
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(h.reveal_at + 3 * h.ANIM_PURG_STEP + 0.4 + h.MASTER_RISE_S + 0.4)
	var m: Control = h.master_rise
	var up_first: bool = m != null and m.rise > 0.0
	h._input(press)
	check("10b4 skip: the match's first fall (%d) is not cut short by a tap (up %s, still there %s)" % [h.master_falls, str(up_first), str(h.master_rise != null)], h.master_falls == 1 and up_first and h.master_rise == m)
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.master_falls = 1   # as if one fall has played in this match
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(h.reveal_at + 3 * h.ANIM_PURG_STEP + 0.4 + h.MASTER_RISE_S + 0.4)
	m = h.master_rise
	var hides: Array = m.hides.duplicate() if m != null else []
	up_first = m != null and m.rise > 0.0
	h._input(press)
	await frames(2)
	check("10b4 skip: the second fall (%d): a tap sends him back (was up %s, gone %s), the words he hid back at full (%s)" % [h.master_falls, str(up_first), str(h.master_rise == null), str(hides.map(func(n): return n.self_modulate.a))],
		h.master_falls == 2 and up_first and h.master_rise == null and (not is_instance_valid(m) or not m.is_inside_tree()) and not hides.is_empty() and hides.all(func(n): return n.self_modulate.a == 1.0))
	h.animate = false

	# --- quick win 8: Rematch on the win screen, same players and Sins; Restart match is in the Menu
	await screen([6, 1, 1,  4, 4, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	h.s.seats[0].points = 940
	h._refresh()
	turns(4)
	var sins_was: Array = h.s.seats.map(func(q): return q.sin)
	check("10b4 win: Rematch is the main button, Restart match is not on the page (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), h.s.winner == 0 and can_tap("end_rematch") and not can_tap("end_restart") and h.btn.end_rematch.text.contains("Rematch"))
	tap("end_menu")
	check("10b4 win: the Menu has Restart match (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), can_tap("menu_restart") and h.game_menu.visible)
	tap("menu_close")
	await frames()
	tap("end_rematch")
	var zeros := true
	for q in h.s.seats:
		zeros = zeros and q.points == 0 and q.dice == 3
	check("10b4 Rematch: a new match, same %d players and Sins (%s), every score 0, the phone to Player 1" % [h.s.seats.size(), str(h.s.seats.map(func(q): return q.sin))],
		h.s.winner == -1 and zeros and h.s.seats.map(func(q): return q.sin) == sins_was and pass_to(1))

	# --- the Master's tithe on the table (rules_over = {}: the rules' own marks)
	var over_was: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {}
	await screen([6, 6, 4,  2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	give(1, 700)   # the roll brings Player 1 within 150 of the leader: Strike's cost changes, but the hint stays Purgatory's
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var p0 = h.s.seats[0]
	var td: Control = h.tithe_nodes[0] if h.tithe_nodes.size() == 1 else null
	var a_start: float = td.modulate.a if td != null else -1.0
	# Stage 10d2: the die forms once the count has stopped at the line (tithe_t0_at), the Master rising behind it
	var t0: float = h.tithe_t0_at if h.tithe_t0_at >= 0.0 else maxf(0.3, h.reveal_at)
	var rise_before: float = h.master_rise.rise if h.master_rise != null else -1.0
	await _game_step(t0 + h.TITHE_AT_S + h.ANIM_DIE + 0.1)
	var a_up: float = td.modulate.a if is_instance_valid(td) else -1.0
	var rise_then: float = h.master_rise.rise if h.master_rise != null else -1.0
	await _game_step(h.TITHE_ROLL_S + h.TITHE_HOLD_S + h.BURN_S + 3 * h.ANIM_PURG_STEP + 0.4 + 0.4)
	_game_release()
	var rise_later: float = h.master_rise.rise if h.master_rise != null else -1.0
	var log_all: String = "\n".join(h.log.lines())
	check("10b4 tithe: past 500 (%d) a 2 sends Player 1 in, points kept: his carved die in the felt's middle (%d, alpha %.2f then %.2f), the Master up behind it and through the fall (his rise %.2f, %.2f, then %.2f, %s; tithed %s, die at %s in the band %s)" % [p0.points, h.tithe_nodes.size(), a_start, a_up, rise_before, rise_then, rise_later, str(h.master_rise.get_meta("kind", "") if h.master_rise != null else "none"), str(p0.tithed), str(Rect2(td.position / h.pt_k, td.size / h.pt_k)) if td != null else "-", str(h.lay.t_band)],
		p0.purgatory and p0.points >= 500 and p0.tithed == [500] and td != null and td.get_meta("tithe").face == 2 and a_start == 0.0 and a_up > 0.9 and rise_before == 0.0 and rise_then == 1.0 and rise_later > 0.0
		and h.lay.t_band.grow(1.0).encloses(Rect2(td.position / h.pt_k, td.size / h.pt_k)))
	check("10b4 tithe: the hint, the line and the log say it (%s / %s)" % [h.title.text, log_all.get_slice("\n", log_all.get_slice_count("\n") - 1)],
		h.title.text == "The Master's tithe: a 2.\nNext turn, one 1, 2 or 3 gets you out." and h.text.text.ends_with("points kept") and log_all.contains("the Master's tithe at 500: a 2, into Purgatory"))
	await screen([6, 6, 4,  5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait((h.tithe_t0_at if h.tithe_t0_at >= 0.0 else maxf(0.3, h.reveal_at)) + h.TITHE_AT_S + h.ANIM_DIE + h.TITHE_ROLL_S + h.TITHE_HOLD_S + h.BURN_S + 0.5)
	log_all = "\n".join(h.log.lines())
	check("10b4 tithe: a 5 and play goes on: the die is shown (%d), no Purgatory, the log says it (tithed %s, %s, pass %s: %s)" % [h.tithe_nodes.size(), str(h.s.seats[0].tithed), str(h.s.seats[0].purgatory), str(can_tap("pass")), log_all.right(160)],
		h.tithe_nodes.size() == 1 and not h.s.seats[0].purgatory and h.s.seats[0].tithed == [500] and log_all.contains("the Master's tithe at 500: a 5") and not log_all.contains("a 5, into") and can_tap("pass"))
	h.animate = false
	await screen([6, 6, 4,  2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	tap("ready")
	tap("roll")
	check("10b4 tithe while still: no die on the felt, the fall as it ends (%d, %s)" % [h.tithe_nodes.size(), str(h.s.seats[0].purgatory)], h.tithe_nodes.is_empty() and h.s.seats[0].purgatory and h.banner != null)
	TableScreen.rules_over = over_was


## How many nodes under n (n included) carry this meta key.
func _meta_count(n: Node, key: String) -> int:
	var c := 1 if n.has_meta(key) else 0
	for k in n.get_children():
		c += _meta_count(k, key)
	return c


## Stage 10d, first half (MAIN_SCREEN_STAGES.md, Ben's cards "After 10c"; designs build/main_screen/stage10c/mockups/):
## layout A's cards. The target card from an ability's button, the seat card on a portrait, the ledger card on TOTAL,
## Spark on another's turn named in Wrath's strip, and Hubris's odds as ten marks and words; each card with the Notice
## motion (0.22 s fade and 24 pt rise; a 0.14 s fade out; Reduce Motion keeps the fades).
func test_stage10d1() -> void:
	# --- 1. the target card: a row per other player with what it would do or why not, and PICK; the windows still tap
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	h.s.seats[1].armed = true   # Pride's Superiority
	h._refresh()
	tap("ready")
	tap("roll")
	check("10d target: no card before an ability is armed", h.felt_card == null)
	tap("strike")
	var fc: Control = h.felt_card
	var rows: Array = h.target_rows
	check("10d target: Strike armed puts the target card on the felt (%s), one row a player (%s)" % [str(fc != null and fc.get_meta("felt_card", "")), str(rows.map(func(r): return r.seat))],
		fc != null and fc.is_visible_in_tree() and fc.get_meta("felt_card") == "target" and rows.map(func(r): return r.seat) == [1, 2, 3])
	check("10d target: its title and sentence (%s / %s)" % [h.felt_words[0] if h.felt_words.size() > 0 else "", h.felt_words[1] if h.felt_words.size() > 1 else ""],
		h.felt_words.size() >= 2 and h.felt_words[0] == "VENGEFUL STRIKE · 50" and h.felt_words[1] == "They choose: lose 50, or lend you a die for your next 2 turns.")
	var w1: String = rows[0].words if rows.size() > 0 else ""
	var w2: String = rows[1].words if rows.size() > 1 else ""
	check("10d target: each row says what it would do; Pride's says what Superiority takes (%s / %s)" % [w1, w2], w1 == "Superiority: you lose 20 too" and w2 == "Lose 50 or lend a die")
	check("10d target: PICK on each row and the windows still tap (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))),
		can_tap("pick1") and can_tap("pick2") and can_tap("pick3") and can_tap("target1") and can_tap("target2") and can_tap("target3"))
	var boxes := []
	_badge_boxes(h, boxes)
	check("10d target: the strips show each seat's status, not the badges the card now holds (%d badge strips)" % boxes.size(), boxes.is_empty())
	var tr: Rect2 = h.table_node.get_global_rect()
	var inside := fc.get_global_rect().grow(0.5)
	var rows_in := true
	for r in rows:
		rows_in = rows_in and inside.encloses(r.node.get_global_rect())
	var felt_hint: Rect2 = tr.merge(h.title.get_global_rect())   # the felt and the hint's place under it, which it covers
	check("10d target: the card is on the felt and the hint's place (%s in %s), every row inside it (%s), the hint hidden under it (%s)" % [str(fc.get_global_rect()), str(felt_hint), str(rows_in), str(h.title.visible)],
		felt_hint.grow(0.5).encloses(fc.get_global_rect()) and fc.get_global_rect().position.y >= tr.position.y and rows_in and not h.title.visible)
	var sc: Dictionary = h.shape_counts(h)
	check("10d target: at 4 players the screen keeps the 26-box limit (%d)" % sc.rounded_rects, sc.rounded_rects <= 26)
	tap("pick2")
	check("10d target: PICK picks: the card goes and Player 3's choice is up", h.felt_card == null and can_tap("choose_points") and can_tap("choose_die"))
	tap("choose_points")
	check("10d target: the choice ends it as before (%d)" % h.s.seats[2].points, h.s.seats[2].points == 350)
	# a reason on a row: Whisper with a player who has not rolled
	await screen([1, 4, 2], 1, false, ["lust", "pride", "gluttony", "wrath"])
	for i in 4:
		give(i, 400)
	h.s.seats[1].last_roll = [6, 4, 2]
	h.s.seats[3].last_roll = [6, 6, 5]
	h._refresh()
	tap("ready")
	tap("roll")
	tap("whisper")
	rows = h.target_rows
	var why_row: Dictionary = {}
	for r in rows:
		if r.seat == 2:
			why_row = r
	check("10d target: a player who cannot be picked has a row with the reason and PICK off (%s, %s)" % [str(why_row.get("words", "")), str(can_tap("pick2"))],
		str(why_row.get("words", "")) == "No roll yet" and h.btn.has("pick2") and h.btn.pick2.disabled and can_tap("pick1"))

	# --- 2. the seat card on a portrait, nothing armed: their state now, since their last turn, their Sin card
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "sloth"])
	give(0, 400)   # Wrath can Strike later on
	give(2, 610)
	h.s.seats[2].lethargic = true
	h._news(2, "Player 4's Aura: slowed.")
	h._refresh()
	tap("ready")
	tap("roll")
	tap("sin2")
	check("10d seat card: a portrait opens the seat card, not the Sin card (%s)" % h.seat_words, h.seat_card.visible and not h.sin_card.visible)
	check("10d seat card: the name, their Sin, points and dice (%s)" % h.seat_words, h.seat_words.contains("PLAYER 3") and h.seat_words.contains("Gluttony · 610 points · 3 dice"))
	check("10d seat card: now, Slowed with its source (%s)" % h.seat_words, h.seat_words.contains("NOW") and h.seat_words.contains("Slowed: on their next turn one die is rolled twice and the lower kept (Player 4's Lethargic Aura)."))
	check("10d seat card: since their last turn (%s)" % h.seat_words, h.seat_words.contains("SINCE THEIR LAST TURN") and h.seat_words.contains("Player 4's Aura: slowed."))
	check("10d seat card: Sin card and Close are its only buttons (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), can_tap("seat_sin") and can_tap("seat_close") and acts() == 2)
	tap("seat_sin")
	check("10d seat card: Sin card shows that seat's Sin card (%s)" % h.sin_words.left(60), h.sin_card.visible and not h.seat_card.visible and h.sin_words.contains("Gluttony"))
	tap("close")
	tap("sin2")
	tap("seat_close")
	check("10d seat card: Close shows the table again", not h.seat_card.visible and can_tap("pass"))
	tap("strike")
	tap("sin2")
	check("10d seat card: while an ability is armed a target's window targets, no seat card", not h.seat_card.visible and can_tap("choose_points"))

	# --- 3. the ledger card on TOTAL: the turn explained line by line, how each die scored
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("buy")
	check("10d ledger: TOTAL opens a card (%s)" % str(can_tap("ledger_open")), can_tap("ledger_open"))
	tap("ledger_open")
	check("10d ledger: the card is up with Close only (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), h.ledger_card.visible and can_tap("ledger_close") and acts() == 1)
	check("10d ledger: from, the roll and each die, the buy and why, TOTAL (%s)" % h.ledger_words,
		h.ledger_words == "THIS TURN | From 400 | Roll: 4, 5, 1 +90 | The 4 scores 40, the 5 scores 50; the 1 scores nothing. | Buy a die −50 | You roll it from your next turn. | TOTAL 440")
	tap("ledger_close")
	check("10d ledger: Close shows the table again", not h.ledger_card.visible and can_tap("pass"))
	check("10d dice words: doubles and lows grouped (%s / %s)" % [h.roll_words([5, 5, 2, 2, 6]), h.roll_words([6, 3])],
		h.roll_words([5, 5, 2, 2, 6]) == "The two 5s score 50 each, the 6 scores 60; the two 2s score nothing." and h.roll_words([6, 3]) == "The 6 scores 60; the 3 scores nothing.")

	# --- 4. Spark on another player's turn: named in Wrath's strip, the die ringed, the window's ember glow, the hint
	await screen([6, 4, 2,  3], 1, false, ["lust", "wrath", "gluttony", "pride"])
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	var ringed := _meta_count(h.tray, "spark_ring")
	check("10d spark: Wrath's strip names the die (%s), it is ringed (%d), his window glows (%d), the hint says it (%s)" % [words("spark_out"), ringed, _meta_count(h.btn.sin1, "spark_glow"), h.title.text],
		words("spark_out") == "Spark P1's 6" and ringed == 1 and h.tray.get_child(0).has_meta("spark_ring") and _meta_count(h.btn.sin1, "spark_glow") == 1 and h.title.text == "Wrath may Spark your 6 before you end your turn.")
	var had: int = h.s.seats[0].points
	tap("spark_out")
	check("10d spark: a tap sparks that die at once (%s, %d to %d, Spark used %s)" % [str(h.s.seats[0].last_roll), had, h.s.seats[0].points, str(h.s.seats[1].spark_used)],
		h.s.seats[1].spark_used and h.s.seats[0].last_roll[0] == 3 and h.act.is_empty() and h.s.seats[0].points == had - 60 - int(h.s.cfg.spark_loss))
	check("10d spark: after it no glow, no ring, no button", _meta_count(h, "spark_glow") == 0 and _meta_count(h, "spark_ring") == 0 and not can_tap("spark_out"))

	# --- 5. Hubris: ten marks and words
	await screen([4, 4, 4], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.turn_count = 4
	h.s.seats[3].last_roll = [4, 5, 1]
	h.s.seats[3].last_score = 90
	h._refresh()
	tap("ready")
	tap("hubris")
	var pc: int = h.hubris_odds(3, 90)
	var n: int = int(round(pc / 10.0))
	fc = h.felt_card
	check("10d hubris: armed, its card is on the felt with ten marks, %d filled for %d%% (%s)" % [n, pc, str(h.felt_marks.filled if h.felt_marks != null else -1)],
		fc != null and fc.get_meta("felt_card") == "hubris" and h.felt_marks != null and h.felt_marks.count == 10 and h.felt_marks.filled == n)
	check("10d hubris: the words (%s)" % " | ".join(h.felt_words),
		h.felt_words == ["HUBRIS", "Beat 90 (Player 4's last roll) with your 3 dice.", "About %d in 10: the roll scores 80 more." % n, "About %d in 10: it scores 0." % (10 - n)])
	check("10d hubris words at the ends: under 1 and over 9 in 10 (%s / %s)" % [str(h.odds_words(3)), str(h.odds_words(97))],
		h.odds_words(3) == ["Under 1 in 10", "Over 9 in 10"] and h.odds_words(97) == ["Over 9 in 10", "Under 1 in 10"] and h.odds_words(40) == ["About 4 in 10", "About 6 in 10"])
	tap("hubris")
	check("10d hubris: cancelled, the card goes", h.felt_card == null)

	# --- the Notice motion: open 0.22 s fade and 24 pt rise, close a 0.14 s fade; Reduce Motion keeps the fades
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)   # for the Strike at its end
	tap("ready")
	tap("roll")
	h.animate = true
	h.reduce_motion = false
	tap("sin2")
	var rs: Control = h.seat_card.get_meta("riser")
	var a0: float = h.seat_card.modulate.a
	var y0: float = rs.position.y
	await _game_wait(h.NOTICE_IN + 0.03)
	var home_y: float = rs.position.y
	check("10d notice: the seat card starts clear (%.2f) and 24 pt low (%.1f px of %.1f), ends at full and home at the card's top inset (%.2f, %.1f)" % [a0, y0 - home_y, 24.0 * h.pt_k, h.seat_card.modulate.a, home_y],
		a0 < 0.05 and absf(y0 - home_y - 24.0 * h.pt_k) < 1.0 and h.seat_card.modulate.a == 1.0 and absf(home_y - 6.0 * h.pt_k) < 1.0)
	tap("seat_close")
	var still_up: bool = h.seat_card.visible
	await _game_wait(h.NOTICE_OUT + 0.05)
	check("10d notice: Close fades it out (up while fading %s), then it is gone and the table taps (%s)" % [str(still_up), str(can_tap("pass"))], still_up and not h.seat_card.visible and h.seat_card.modulate.a == 1.0 and can_tap("pass"))
	h.reduce_motion = true
	tap("ledger_open")
	var lr: Control = h.ledger_card.get_meta("riser")
	var lr_home: float = h.lay.table.position.y * h.pt_k   # Stage 10d2: the ledger card stands in the felt
	check("10d notice under Reduce Motion: a fade, no rise (%.2f, %.1f)" % [h.ledger_card.modulate.a, lr.position.y - lr_home], h.ledger_card.modulate.a < 0.05 and absf(lr.position.y - lr_home) < 0.01)
	await _game_wait(h.NOTICE_IN + 0.03)
	tap("ledger_close")
	await _game_wait(h.NOTICE_OUT + 0.05)
	h.reduce_motion = false
	tap("strike")
	var fa: float = h.felt_card.modulate.a if h.felt_card != null else -1.0
	await _game_wait(h.NOTICE_IN + 0.03)
	check("10d notice: the target card fades in (%.2f, then %.2f)" % [fa, h.felt_card.modulate.a if h.felt_card != null else -1.0], fa >= 0.0 and fa < 0.05 and h.felt_card != null and h.felt_card.modulate.a == 1.0)
	tap("strike")
	var ghosts := _meta_count(h, "felt_ghost")
	await _game_wait(h.NOTICE_OUT + 0.05)
	check("10d notice: cancelled, the target card fades out where it was (%d ghost, then %d)" % [ghosts, _meta_count(h, "felt_ghost")], ghosts == 1 and _meta_count(h, "felt_ghost") == 0 and h.felt_card == null)
	h.animate = false


## The first node under n with this meta, or null.
func _meta_node(n: Node, key: String) -> Node:
	if n.has_meta(key):
		return n
	for k in n.get_children():
		var f := _meta_node(k, key)
		if f != null:
			return f
	return null


## Stage 10d2, 1 (Ben's cards after 10d's first half): the target card starts under the score, in the slim edge where the
## heavy frame does not fit; the seat card's lines in the third person; the Hubris odds' emphasis; the ledger card in the
## felt, scrolling when long.
func test_stage10d2_cards() -> void:
	# --- the target card under the score, at 2, 3 and 4 players: the name, the big number and TOTAL above it
	# on the iPhone with its insets (the shortest felt designed for), then the iPhone Max
	for dev_n in [["iphone", 2], ["iphone", 3], ["iphone", 4], ["iphone_max", 4]]:
		var n: int = dev_n[1]
		TableScreen.fake_device = dev_n[0]
		var sins: Array = ["wrath", "pride", "gluttony", "envy"].slice(0, n)
		await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(dev_n[0]))
		if n != 4:
			h.seats = n
			h.sins = sins
			h.new_match(sins.duplicate(), false)
			h.view = "handover"
		for i in n:
			give(i, 400)
		h._refresh()
		tap("ready")
		tap("roll")
		tap("strike")
		var fc: Control = h.felt_card
		var tbl: Rect2 = h.table_node.get_global_rect()
		var score: Control = _meta_node(h.table_node, "score")
		var total: Control = _meta_node(h.table_node, "ledger_total")
		var name_r := Rect2(tbl.position + h.lay.t_name.position * h.pt_k, h.lay.t_name.size * h.pt_k)
		var top: float = fc.get_global_rect().position.y if fc != null else -1.0
		var ok_total: bool = total != null and total.is_visible_in_tree() and total.get_global_rect().end.y <= top + 0.5
		check("10d2 target on %s at %d players: the card starts at the band (%.1f), under the name (%.1f), the big number (%.1f) and TOTAL (%s)" % [dev_n[0], n, top / h.pt_k, name_r.end.y / h.pt_k, score.get_global_rect().end.y / h.pt_k if score != null else -1.0, str(total.get_global_rect().end.y / h.pt_k) if total != null else "none"],
			fc != null and absf(top - (tbl.position.y + h.lay.t_band.position.y * h.pt_k)) < 1.0 and name_r.end.y <= top + 0.5 and score != null and score.get_global_rect().end.y <= top + 0.5 and ok_total)
		var rows_in := true
		for r in h.target_rows:
			rows_in = rows_in and fc.get_global_rect().grow(0.5).encloses(r.node.get_global_rect())
		var foot: float = h.title.get_global_rect().end.y
		check("10d2 target on %s at %d players: every row inside the card (%s), the card's foot at the hint's (%.1f, %.1f), %s rim" % [dev_n[0], n, str(rows_in), fc.get_global_rect().end.y / h.pt_k, foot / h.pt_k, "slim" if fc.get_meta("slim", false) else "heavy"],
			rows_in and absf(fc.get_global_rect().end.y - foot) < 1.0)
		check("10d2 target on %s at %d players: PICK on each row, 44 tall at least (%s)" % [dev_n[0], n, str(h.target_rows.map(func(r): return h.btn["pick%d" % r.seat].size.y / h.pt_k))],
			h.target_rows.all(func(r): return h.btn["pick%d" % r.seat].size.y >= 44.0 * h.pt_k - 0.5))
	TableScreen.fake_device = ""

	# --- the seat card in the third person, the pass page in the second
	await screen([4, 5, 1,  2, 2, 2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("pick2")
	tap("choose_points")
	tap("pass")   # Player 2
	tap("ready")
	tap("roll")
	tap("sin2")
	check("10d2 seat card: the news in the third person (%s)" % h.seat_words, h.seat_words.contains("Player 1 struck them: -50."))
	tap("seat_close")
	tap("pass")   # Player 3's pass page
	var lines: Array = []
	for l in h.page.find_children("*", "Control", true, false):
		if l.has_meta("news"):
			lines.append(l.get_meta("news_words", l.text if l is Label else ""))
	check("10d2 pass page: the same news in the second person (%s)" % str(lines), lines.any(func(x): return str(x).contains("Player 1 struck you")))

	# --- Hubris: the number to beat and the 80 in bold, the chance to win bold gold, the 0 red
	await screen([4, 4, 4], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.turn_count = 4
	h.s.seats[3].last_roll = [4, 5, 1]
	h.s.seats[3].last_score = 90
	h._refresh()
	tap("ready")
	tap("hubris")
	var rich: Array = h.felt_rich.map(func(l): return l.text)
	var n10: int = int(round(h.hubris_odds(3, 90) / 10.0))
	check("10d2 hubris emphasis (%s)" % " | ".join(rich), rich.size() == 3 and rich[0].contains("Beat [b]90[/b]")
		and rich[1].contains("[b][color=#%s]%d in 10[/color][/b]" % [Kit.GOLD.to_html(false), n10]) and rich[1].contains("[b]80 more[/b]")
		and rich[2].contains("[color=#%s]0[/color]" % Kit.DANGER.to_html(false)))
	check("10d2 hubris: the plain words unchanged (%s)" % str(h.felt_rich.map(func(l): return l.get_parsed_text())),
		h.felt_rich.size() == 3 and h.felt_rich[0].get_parsed_text() == h.felt_words[1] and h.felt_rich[1].get_parsed_text() == h.felt_words[2] and h.felt_rich[2].get_parsed_text() == h.felt_words[3])
	var card_r: Rect2 = h.felt_card.get_global_rect().grow(0.5)
	check("10d2 hubris: each sentence inside the card", h.felt_rich.all(func(l): return card_r.encloses(l.get_global_rect())))

	# --- the ledger card inside the felt; long, it scrolls and Close stays in view
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("buy")
	tap("ledger_open")
	await process_frame
	var pan: Control = (h.ledger_card.get_meta("riser") as Control).get_child(1)
	var tb: Rect2 = h.table_node.get_global_rect().grow(0.5)
	check("10d2 ledger card: inside the felt (%s in %s), the felt's width, not scrolling when short" % [str(pan.get_global_rect()), str(tb)], tb.encloses(pan.get_global_rect()) and pan.size.x > tb.size.x - 2.0 and not h.ledger_card.get_meta("scrolls", true))
	check("10d2 ledger fade: the short card has no fade and no bar", h.ledger_fade == null and h.ledger_bar == null)
	tap("ledger_close")
	for k in 8:
		Rules.add_points(h.s, 0, -1)
		h._turn_step("Test row %d" % k, -1, "A line to make the card long.")
	h._refresh()
	tap("ledger_open")
	await process_frame
	pan = (h.ledger_card.get_meta("riser") as Control).get_child(1)
	check("10d2 ledger card: long, it still sits inside the felt (%s) and scrolls (%s), Close in view (%s)" % [str(pan.get_global_rect()), str(h.ledger_card.get_meta("scrolls", false)), str(can_tap("ledger_close"))],
		tb.encloses(pan.get_global_rect()) and h.ledger_card.get_meta("scrolls", false) and can_tap("ledger_close") and tb.encloses(h.btn.ledger_close.get_global_rect()))
	# the fade cue (Ben's card "Add a fade cue (Rec.)"): the rows fade at the cut edge with more beyond it, the bar only while dragged
	await process_frame
	var fade: ShaderMaterial = h.ledger_fade
	var alphas := func() -> Array:   # how much each edge fades: [top, foot], 1 for a fade
		return [fade.get_shader_parameter("fade_top"), fade.get_shader_parameter("fade_foot")]
	var rows_r: Rect2 = h.ledger_scroll.get_global_rect()
	check("10d2 ledger fade: at the top, more below: the foot fades, the top does not (%s, edges %s), at the rows' window (%.0f to %.0f of %s)" % [str(alphas.call()), str(h.ledger_edges()), fade.get_shader_parameter("top_y"), fade.get_shader_parameter("foot_y"), str(rows_r)],
		fade != null and rows_r.size.y > 100.0 and h.ledger_edges() == [false, true] and alphas.call() == [0.0, 1.0] and absf(fade.get_shader_parameter("foot_y") - rows_r.end.y) < 1.0)
	var bar: Panel = h.ledger_bar
	var pr: Rect2 = pan.get_global_rect()
	check("10d2 ledger bar: hidden until dragged, beside the rows inside the panel (%s in %s)" % [str(bar.get_global_rect()), str(pr)],
		bar.modulate.a == 0.0 and bar.size.y > 10.0 and pr.encloses(bar.get_global_rect()) and bar.get_global_rect().position.x >= rows_r.end.x)
	h.ledger_scroll.scroll_vertical = 100000
	await process_frame
	check("10d2 ledger fade: at the foot: the top fades, the foot does not (%s, edges %s)" % [str(alphas.call()), str(h.ledger_edges())], h.ledger_edges() == [true, false] and alphas.call() == [1.0, 0.0])
	h.ledger_scroll.scroll_started.emit()
	var shown: float = bar.modulate.a
	h.ledger_scroll.scroll_ended.emit()
	check("10d2 ledger bar: shown while dragged (%.1f), gone after (%.1f), at the foot of the rows (%s)" % [shown, bar.modulate.a, str(bar.get_global_rect())],
		shown == 1.0 and bar.modulate.a == 0.0 and absf(bar.get_global_rect().end.y - rows_r.end.y) < 1.0)
	tap("ledger_close")


## Stage 10d2, 2 (Ben's card "Both as mocked (Rec.)", after 10c): the turn start after "I'm Player n" (the window lifts and
## lights, the name comes up large and settles into its line, the tokens, then the score, its line and the hint fade in;
## about 0.6 s; nothing waits on it), and the pass page's "since your last turn" rows.
func test_stage10d2_turnstart() -> void:
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.animate = true
	h.reduce_motion = false
	tap("ready")
	var w: Control = h.own_win
	var lift: float = h.TURN_LIFT_PT * h.pt_k
	var y0: float = w.position.y   # where the turn start put it, TURN_LIFT_PT under its place
	var w0: Color = w.modulate
	var ghost: Label = h.turn_ghost
	check("10d2 turn start: the window starts dim (%.2f)" % w0.r, w0.r < 0.7)
	check("10d2 turn start: the tokens, the score and the hint start clear (%.2f, %.2f, %.2f)" % [h.buttons.modulate.a, h.score_label.modulate.a, h.title.modulate.a],
		h.buttons.modulate.a < 0.05 and h.score_label.modulate.a < 0.05 and h.title.modulate.a < 0.05)
	check("10d2 turn start: the large name (%s) in the seat's color, the name line clear meanwhile" % (ghost.text if ghost != null else "none"),
		ghost != null and is_instance_valid(ghost) and ghost.text == "Player 1" and h.turn_name != null and h.turn_name.modulate.a < 0.05)
	check("10d2 turn start: taps never wait: Roll is live from the first frame", can_tap("roll"))
	await _game_wait(0.16)
	check("10d2 turn start: the tokens are up by 0.15 s (%.2f), the score not yet (%.2f)" % [h.buttons.modulate.a, h.score_label.modulate.a], h.buttons.modulate.a > 0.95 and h.score_label.modulate.a < 0.05)
	await _game_wait(0.5)
	check("10d2 turn start: the window rose TURN_LIFT_PT into its place (%.1f px of %.1f)" % [y0 - w.position.y, lift], absf(y0 - w.position.y - lift) < 0.5)
	var home_y: float = w.position.y
	check("10d2 turn start: by 0.66 s all is home: the window lit (%s) and in place (%.1f), the name line (%.2f), score (%.2f), hint (%.2f), the large name gone (%s)" % [str(w.modulate), w.position.y - home_y, h.turn_name.modulate.a, h.score_label.modulate.a, h.title.modulate.a, str(is_instance_valid(ghost))],
		w.modulate.is_equal_approx(Color.WHITE) and absf(w.position.y - home_y) < 0.5 and h.turn_name.modulate.a == 1.0 and h.score_label.modulate.a == 1.0 and h.title.modulate.a == 1.0 and not is_instance_valid(ghost))
	h._refresh()
	check("10d2 turn start: a redraw does not play it again", h.turn_ghost == null or not is_instance_valid(h.turn_ghost))
	tap("roll")
	check("10d2 turn start: the roll goes on as before", h.s.phase != Rules.FATE)
	# a tap during it: the roll is taken at once
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.animate = true
	h.reduce_motion = false
	tap("ready")
	tap("roll")
	check("10d2 turn start: Roll tapped at once rolls (%s)" % str(h.s.seats[0].last_roll), h.s.seats[0].last_roll == [4, 5, 1])
	await _game_wait(1.5)
	# Reduce Motion: the fades alone (nothing rises, no large name)
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.animate = true
	h.reduce_motion = true
	tap("ready")
	w = h.own_win
	await process_frame
	var y_rm: float = w.position.y
	await _game_wait(0.05)
	check("10d2 turn start under Reduce Motion: no rise (%.2f px), no large name, the name line fades in (%.2f)" % [w.position.y - y_rm, h.turn_name.modulate.a],
		absf(w.position.y - y_rm) < 0.01 and (h.turn_ghost == null or not is_instance_valid(h.turn_ghost)) and h.turn_name.modulate.a < 0.05)
	await _game_wait(0.7)
	check("10d2 turn start under Reduce Motion: all at full by 0.75 s", h.turn_name.modulate.a == 1.0 and h.buttons.modulate.a == 1.0 and h.score_label.modulate.a == 1.0)
	h.reduce_motion = false
	h.animate = false
	# still and headless: nothing
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	tap("ready")
	check("10d2 turn start, still: nothing hidden", h.buttons.modulate.a == 1.0 and h.score_label.modulate.a == 1.0 and (h.turn_ghost == null or not is_instance_valid(h.turn_ghost)))

	# --- the pass page's rows: SINCE YOUR LAST TURN, the last three, a dot in the acting seat's color, the change at the right
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	h._news(0, h.news_hit(2, "bite", {"target": 0}, 0, "-20"))
	h._news(0, h.news_hit(1, "strike", {"target": 0}, 0, "-50"))
	h._news(0, h.news_hit(3, "aura", {"target": 0}, 0, "slowed"))
	h._news(0, {"by": 2, "you": "Your die came back from Player 3", "they": "Their die came back from Player 3", "tag_you": "Your die came back from P3", "change": ""})
	h._refresh()
	var rows: Array = []
	var head := ""
	for l in h.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.has_meta("news"):
			rows.append(l)
		if l.is_visible_in_tree() and l.text == "SINCE YOUR LAST TURN":
			head = l.text
	var words: Array = rows.map(func(l): return l.text)
	check("10d2 pass page: SINCE YOUR LAST TURN and the last three rows, oldest first (%s)" % str(words), head != "" and words == ["P2 struck you", "P4 slowed you", "Your die came back from P3"])
	var r0: HBoxContainer = rows[0].get_parent() if rows.size() > 0 else null
	var dot: Label = r0.get_child(0) if r0 != null else null
	var change: Label = r0.get_child(2) if r0 != null and r0.get_child_count() > 2 else null
	check("10d2 pass page: a row's dot in the acting seat's color, the loss at the right in red (%s, %s)" % [change.text if change != null else "none", str(dot.get_theme_color("font_color") if dot != null else "")],
		dot != null and dot.get_theme_color("font_color").is_equal_approx(h.SEAT_COLORS[1]) and change != null and change.text == "−50" and change.get_theme_color("font_color").is_equal_approx(h.DANGER))
	check("10d2 pass page: Slowed at the right in bone (%s)" % (rows[1].get_parent().get_child(2).text if rows.size() > 1 else ""), rows.size() > 1 and rows[1].get_parent().get_child(2).text == "Slowed")
	var col_r: Rect2 = h.page.get_global_rect()
	var inside := rows.all(func(l): return col_r.encloses(l.get_parent().get_global_rect()) and l.get_parent().get_global_rect().size.y >= 30.0 * h.pt_k - 0.5)
	check("10d2 pass page: each row on the page, 30 pt tall; I'm Player 1 on screen (%s)" % str(can_tap("ready")), inside and can_tap("ready"))
	h.news[0] = []
	h._refresh()
	var any := false
	for l in h.find_children("*", "Label", true, false):
		any = any or (l.is_visible_in_tree() and l.text == "SINCE YOUR LAST TURN")
	check("10d2 pass page: no news, no heading", not any)



## Stage 10d2, step 3 (Ben's card "Both as mocked (Rec.)", after 10c): the win screen's summary from the match log, the
## winner's lit window, and the Draw with the Master between the tied windows.
func test_stage10d2_win() -> void:
	await screen([6, 5, 4,  1, 2, 3,  6, 6, 5,  4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	turns(2)
	check("10d2 win: a roll of 1, 2 and 3 sent Player 2 into Purgatory (the fall the summary counts)", h.s.seats[1].purgatory)
	# a move that takes points from another player, logged as the abilities log theirs (TableScreen._log with the snapshot)
	var snap: Array = h._points()
	var before: int = h.s.seats[2].points
	Rules.add_points(h.s, 0, -30)
	h._log(2, "used a test move on Player 1", before, snap)
	var st: Array = h.win_stats()
	check("10d2 win: stats from the log: best roll per seat, the fall, what was taken and lost (%s)" % str(st),
		st[0].best == 150 and st[1].falls == 1 and st[1].best == 0 and st[2].took == 30 and st[0].lost == 30 and st[0].took == 0 and st[2].lost == 0)
	check("10d2 win: the line under the summary names the most taken and the most falls (%s)" % h.win_foot(st),
		h.win_foot(st) == "Most taken from others: Player 3. Most falls: Player 2.")
	# the win screen itself
	h.s.seats[0].points = 1040
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h.view = "turn"
	h._refresh()
	var rows: Array = h.page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("win_row"))
	var cells: Array = h.page.find_children("*", "Label", true, false).filter(func(n): return n.has_meta("win_cell"))
	check("10d2 win: THE MATCH has a row a player, highest first, each with BEST, TOOK, LOST and FALLS (%d rows, %d cells)" % [rows.size(), cells.size()],
		rows.size() == 4 and rows[0].get_meta("win_row") == 0 and cells.size() == 16 and _texts_deep(h.page).has("THE MATCH") and _texts_deep(h.page).has("FALLS"))
	var lost0: Label = cells.filter(func(c): return c.get_parent().get_parent() == rows[0] and c.get_meta("win_cell") == "LOST")[0]
	check("10d2 win: a loss reads −30 in danger red (%s)" % lost0.text, lost0.text == "−30" and lost0.get_theme_color("font_color").is_equal_approx(h.DANGER))
	# Stage 10d3: nothing taken reads 0, as nothing lost does (it read +0 beside LOST's 0)
	var took_of := func(seat: int) -> String:
		var row = rows.filter(func(r): return r.get_meta("win_row") == seat)[0]
		return cells.filter(func(c): return c.get_parent().get_parent() == row and c.get_meta("win_cell") == "TOOK")[0].text
	check("10d3 win: TOOK reads 0 for nothing taken and +30 for 30 (%s, %s)" % [took_of.call(0), took_of.call(2)], took_of.call(0) == "0" and took_of.call(2) == "+30")
	check("10d2 win: the winner's window is lit: an edge in their seat color with its glow (%s)" % str(h.win_window.edge if h.win_window != null else null),
		h.win_window != null and h.win_window.edge.is_equal_approx(h.SEAT_COLORS[0]) and h.win_window.glow and h.win_window.width > 0.0)
	check("10d2 win: points and the rule in one line (%s)" % str(_texts_deep(h.page).filter(func(t): return t.contains("wins."))),
		_texts_deep(h.page).has("1040 points. The highest score of 1000 or more wins."))
	# the Draw: the Master up between the tied windows, eyes lit (still: no motion)
	h.s.seats[2].points = 1040
	h.s.winner = -1
	h.s.draw = [0, 2]
	h._refresh()
	var m: Control = h.win_master
	var wins: Array = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("draw_window"))
	check("10d2 draw: the Master is up with his eyes lit, the two tied windows at his sides (rise %.2f, glow %.2f, %d windows)" % [m.rise if m else -1.0, m.glow if m else -1.0, wins.size()],
		m != null and m.rise == 1.0 and m.glow == 1.0 and wins.size() == 2 and wins[0].position.x + wins[0].size.x / 2.0 < m.position.x + m.size.x * 0.25 and wins[1].position.x + wins[1].size.x / 2.0 > m.position.x + m.size.x * 0.75)
	check("10d2 draw: DRAW and the same summary", h.title.text == "Draw" and h.page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("win_row")).size() == 4)
	# 3b (Ben's card "Balance them (Rec.)"): three tied, a row under him; four tied, two on each side
	h.s.seats[1].points = 1040
	h.s.draw = [0, 1, 2]
	h._refresh()
	m = h.win_master
	wins = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("draw_window"))
	var mid: float = m.position.x + m.size.x / 2.0
	var cx: Array = wins.map(func(a): return a.position.x + a.size.x / 2.0)
	check("10d2 3b draw of three: a row under the Master, one under his middle, one each side at the same distance (%s, middle %.1f)" % [str(cx), mid],
		wins.size() == 3 and wins.all(func(a): return is_equal_approx(a.position.y, wins[0].position.y) and a.position.y >= m.position.y + m.size.y - 0.5)
		and absf(cx[1] - mid) < 1.0 and absf((cx[2] - mid) - (mid - cx[0])) < 1.0 and wins[1].position.x > wins[0].position.x + wins[0].size.x and wins[2].position.x > wins[1].position.x + wins[1].size.x)
	h.s.seats[3].points = 1040
	h.s.draw = [0, 1, 2, 3]
	h._refresh()
	m = h.win_master
	wins = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("draw_window"))
	var lefts: Array = wins.filter(func(a): return a.position.x + a.size.x / 2.0 < m.position.x + m.size.x * 0.25)
	var rights: Array = wins.filter(func(a): return a.position.x + a.size.x / 2.0 > m.position.x + m.size.x * 0.75)
	check("10d2 3b draw of four: two on each side of him, at the same heights (%d left, %d right)" % [lefts.size(), rights.size()],
		wins.size() == 4 and lefts.size() == 2 and rights.size() == 2 and lefts.map(func(a): return snappedf(a.position.y, 0.5)) == rights.map(func(a): return snappedf(a.position.y, 0.5)))
	h.s.seats[1].points = 700
	h.s.seats[3].points = 640
	h.s.draw = [0, 2]
	h._refresh()
	m = h.win_master
	# animated: he rises, laughs once and stays up, eyes lit
	h.animate = true
	h.reduce_motion = false
	h._refresh()
	m = h.win_master
	check("10d2 draw, animated: he starts in the dark (rise %.2f)" % m.rise, m.rise == 0.0)
	await _game_wait(0.1 + h.MASTER_RISE_S + h.MASTER_LAUGH_S * 0.25)
	check("10d2 draw, animated: he is up and laughing (rise %.2f, laugh %.2f)" % [m.rise, m.laugh], m.rise == 1.0 and m.laugh > 0.3)
	await _game_wait(h.MASTER_LAUGH_S)
	check("10d2 draw, animated: the laugh is over and he stays, eyes lit (rise %.2f, laugh %.2f, glow %.2f)" % [m.rise, m.laugh, m.glow], m.rise == 1.0 and m.laugh == 0.0 and m.glow == 1.0)
	h.reduce_motion = true
	h._refresh()
	m = h.win_master
	await _game_wait(0.1 + h.MASTER_RISE_S + h.MASTER_LAUGH_S * 0.25)
	check("10d2 draw under Reduce Motion: no laugh's movement, the eyes glow (laugh %.2f, glow %.2f)" % [m.laugh, m.glow], m.laugh == 0.0 and m.glow > 0.3)
	await _game_wait(h.MASTER_LAUGH_S)
	h.animate = false
	h.reduce_motion = false


## Stage 10d2, step 4: the tithe's look (Ben's card "As mocked (Rec.)", after 10c; storyboard
## build/main_screen/stage10c/mockups/storyboard_tithe_iphone.png): the count stops at the line, TITHE AT 500 in red, the
## Master rises dim behind his die, the die forms and rolls, his eyes light as it lands; a 1 to 3 starts the fall, a 4 to
## 6 and he sinks.
func test_stage10d2_tithe() -> void:
	var over_was: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {}
	# still: the line is on the table where the turn ends, beside "from 480" and clear of PURGATORY
	await screen([6, 6, 4,  2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	tap("ready")
	tap("roll")
	var tl: Label = h.tithe_label
	var lr: Rect2 = Rect2(tl.position, tl.size) if tl != null else Rect2()
	var fr: Rect2 = Rect2(h.text.position, h.text.size)
	var ink_end: float = fr.position.x + h.garamond.get_string_size(h.text.text, HORIZONTAL_ALIGNMENT_LEFT, -1, h.fpx(h.LEDGER_PT)).x
	var br: Rect2 = Rect2(h.banner.position, h.banner.size) if h.banner != null else Rect2()
	check("10d2 tithe, still: TITHE AT 500 in danger red at the right of the from row, clear of the line's ink and of PURGATORY (%s at %s, line ink to %.0f, banner %s)" % [tl.text if tl else "none", str(lr), ink_end, str(br)],
		tl != null and tl.text == "TITHE AT 500" and tl.get_theme_color("font_color").is_equal_approx(h.DANGER) and is_equal_approx(lr.position.y, fr.position.y)
		and lr.position.x >= ink_end + h.TITHE_LINE_GAP_PT * h.pt_k - 1.0 and h.banner != null and not lr.intersects(br) and tl.modulate.a == 1.0)
	# both lines at once (a roll past 500 and 750): the wider words step down to 13 and still keep beside the line
	h.last_r["tithe"] = [{"at": 500, "face": 5, "fell": false}, {"at": 750, "face": 2, "fell": true}]
	h._refresh()
	tl = h.tithe_label
	lr = Rect2(tl.position, tl.size) if tl != null else Rect2()
	fr = Rect2(h.text.position, h.text.size)
	ink_end = fr.position.x + h.garamond.get_string_size(h.text.text, HORIZONTAL_ALIGNMENT_LEFT, -1, h.fpx(h.LEDGER_PT)).x
	br = Rect2(h.banner.position, h.banner.size) if h.banner != null else Rect2()
	check("10d2 tithe, still, both lines: TITHE AT 500 · 750 at 13 beside the line, clear of PURGATORY (%s at %s, size %d, ink to %.0f)" % [tl.text if tl else "none", str(lr), tl.get_theme_font_size("font_size") if tl else -1, ink_end],
		tl != null and tl.text == "TITHE AT 500 · 750" and tl.get_theme_font_size("font_size") == h.fpx(13) and is_equal_approx(lr.position.y, fr.position.y)
		and lr.position.x >= ink_end + h.TITHE_LINE_GAP_PT * h.pt_k - 1.0 and not lr.intersects(br))
	# animated, a 2: the count holds at +20 (480 to the line at 500) while he takes his tithe
	await screen([6, 6, 4,  2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var m: Control = h.master_rise
	var t0: float = h.tithe_t0_at
	var td: Control = h.tithe_nodes[0] if h.tithe_nodes.size() == 1 else null
	check("10d2 tithe: the Master is the tithe's, in the dark, the line hidden until the count stops (%s, t0 %.2f, label alpha %.2f)" % [str(m.get_meta("kind", "") if m else "none"), t0, h.tithe_label.modulate.a if h.tithe_label else -1.0],
		m != null and m.get_meta("kind") == "tithe" and m.rise == 0.0 and t0 > h.reveal_at and h.tithe_label != null and h.tithe_label.modulate.a == 0.0)
	await _game_step(t0 + h.TITHE_AT_S * 0.5)
	var held: String = h.score_label.text
	var lab_a: float = h.tithe_label.modulate.a
	var light_dim: float = m.light
	await _game_step(h.TITHE_AT_S * 0.5 + h.ANIM_DIE + h.TITHE_ROLL_S * 0.5)
	var rot_mid: float = absf(td.rotation) if td else -1.0
	var face_mid: int = td.get_meta("pips").face if td and td.has_meta("pips") else -1
	await _game_step(h.TITHE_ROLL_S * 0.5 + 0.35)
	var light_up: float = m.light
	var glow_up: float = m.glow
	var face_end: int = td.get_meta("pips").face if td and td.has_meta("pips") else -1
	_game_release()
	check("10d2 tithe: the count holds at the line (%s), TITHE AT comes in (%.2f), he rises dim (light %.2f)" % [held, lab_a, light_dim],
		held == "+20" and lab_a > 0.5 and m.rise > 0.5 and is_equal_approx(light_dim, h.MASTER_LIGHT * h.TITHE_MASTER_DIM))
	check("10d2 tithe: the die rolls (tilt %.3f, face %d on the way), lands on a 2, and his eyes light at full light (light %.2f, glow %.2f)" % [rot_mid, face_mid, light_up, glow_up],
		rot_mid > 0.0 and face_end == 2 and is_equal_approx(light_up, h.MASTER_LIGHT) and glow_up > 0.9)
	await _game_wait(h.TITHE_HOLD_S + h.BURN_S + 3.0)
	check("10d2 tithe: a 2 and the fall goes on, the count ends at the roll's +160 (%s, purgatory %s)" % [h.score_label.text, str(h.s.seats[0].purgatory)],
		h.s.seats[0].purgatory and h.score_label.text == "+160")
	# a 5: he lets his eyes go dark and recedes
	await screen([6, 6, 4,  5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	m = h.master_rise
	await _game_wait(h.tithe_t0_at + h.tithe_span(1) + h.MASTER_SINK_S + 0.4)
	check("10d2 tithe: a 5 and he sinks back (rise %.2f, glow %.2f), play goes on" % [m.rise if is_instance_valid(m) else -1.0, m.glow if is_instance_valid(m) else -1.0],
		is_instance_valid(m) and m.rise == 0.0 and m.glow == 0.0 and not h.s.seats[0].purgatory and can_tap("pass"))
	# Reduce Motion: the die does not turn, he does not grow; the fades stay
	await screen([6, 6, 4,  5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	h.animate = true
	h.reduce_motion = true
	h._refresh()
	tap("ready")
	tap("roll")
	m = h.master_rise
	td = h.tithe_nodes[0] if h.tithe_nodes.size() == 1 else null
	await _game_step(h.tithe_t0_at + h.TITHE_AT_S + h.ANIM_DIE + h.TITHE_ROLL_S * 0.5)
	var rot_rm: float = td.rotation if td else -1.0
	var a_rm: float = td.modulate.a if td else -1.0
	_game_release()
	check("10d2 tithe under Reduce Motion: the die fades in on its face, no tilt (%.3f, alpha %.2f), he does not grow (back %.2f)" % [rot_rm, a_rm, m.back],
		rot_rm == 0.0 and a_rm > 0.9 and m.back == 0.0)
	h.animate = false
	h.reduce_motion = false
	TableScreen.rules_over = over_was


## Stage 10d3, step 0 (Ben's card "Fix both (Rec.)"): on a tithe that falls, the hint naming his die's face waits until
## that die has landed; and on any tithe the line under the score fades with the Master while he is up (as the header does
## in the fall), the name and the counting score staying, and comes back as he sinks.
func test_stage10d3_tithe() -> void:
	var over_was: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {}
	# a 2: he sends Player 1 in
	await screen([6, 6, 4,  2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var m: Control = h.master_rise
	var t0: float = h.tithe_t0_at
	var lands: float = t0 + h.TITHE_AT_S + h.ANIM_DIE + h.TITHE_ROLL_S
	var hint_text: String = h.title.text
	var a_start: float = h.title.modulate.a
	await _game_step(lands - 0.05)
	var a_before: float = h.title.modulate.a
	var line_up: float = h.text.self_modulate.a
	var score_up: float = h.score_label.self_modulate.a
	var only_line: bool = m.hides.size() == 1 and m.hides[0] == h.text   # the name is not among what he hides
	var rise_up: float = m.rise
	await _game_step(0.05 + h.QUIET_S + 0.05)
	var a_after: float = h.title.modulate.a
	_game_release()
	check("10d3 tithe: the hint names his 2 (%s) and stays hidden until his die lands (alpha %.2f at the roll, %.2f just before, %.2f after)" % [hint_text.replace("\n", " / "), a_start, a_before, a_after],
		hint_text.begins_with(h.tithe_hint_lead(2)) and a_start == 0.0 and a_before == 0.0 and a_after > 0.95)
	check("10d3 tithe: while he is up (rise %.2f) the line under the score is faded (%.2f), the score (%.2f) is not, nor the name (he hides only the line: %s)" % [rise_up, line_up, score_up, str(only_line)],
		rise_up > 0.9 and line_up < 0.1 and score_up == 1.0 and only_line)
	# a 5: no fall, no hint about him; the line fades while he is up and comes back as he sinks
	await screen([6, 6, 4,  5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 480)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	m = h.master_rise
	var hint5: String = h.title.text
	await _game_step(h.tithe_t0_at + h.TITHE_AT_S + h.ANIM_DIE)
	var line5_up: float = h.text.self_modulate.a
	var rise5: float = m.rise
	await _game_wait(h.tithe_span(1) + h.MASTER_SINK_S + 0.4)
	var line5_back: float = h.text.self_modulate.a if is_instance_valid(h.text) else -1.0
	check("10d3 tithe, a 5: no word of his die in the hint (%s); the line faded while he is up (%.2f at rise %.2f) and back after he sinks (%.2f)" % [hint5, line5_up, rise5, line5_back],
		not hint5.contains("tithe") and rise5 > 0.9 and line5_up < 0.1 and line5_back == 1.0)
	h.animate = false
	TableScreen.rules_over = over_was


## Stage 10d2, step 5: the motion pass (Ben's Motion card "As proposed (Rec.)", after 10c): Quiet, a QUIET_S crossfade,
## on every change a redraw makes to the same page or card (the old look kept over the new and faded out, taking no taps);
## a new view drops it and fades in on its own; Reduce Motion keeps it (a fade). The choice card takes the Notice motion.
## The winner's window gets its ember burst as it lights, once, and none under Reduce Motion.
func test_stage10d2_motion() -> void:
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	for i in 4:
		give(i, 400)
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(1.0)
	check("10d2 quiet: a new view leaves no old page over it (%d)" % h.ghost_root.get_child_count(), h.ghost_root.get_child_count() == 0)
	tap("roll")
	check("10d2 quiet: the roll (dice cast in their flares) has no old page over it (%d)" % h.ghost_root.get_child_count(), h.ghost_root.get_child_count() == 0 and h.moment_now)
	await _game_wait(2.0)
	var page_was: Control = h.page
	tap("feast")   # armed: its row says Armed, the bottom button confirms, Cancel beside it; no card, no motion of its own
	var g: CanvasGroup = h.ghost_root
	var old_btns: Array = g.find_children("*", "BaseButton", true, false)
	check("10d2 quiet: Feast armed on the same page: the page as it was is over the new one, at full alpha, taking no taps (%d nodes, %d buttons, all off %s)" % [g.get_child_count(), old_btns.size(), str(old_btns.all(func(b): return b.disabled and b.mouse_filter == Control.MOUSE_FILTER_IGNORE))],
		g.get_child_count() == 1 and g.get_child(0) == page_was and g.self_modulate.a == 1.0 and not old_btns.is_empty() and old_btns.all(func(b): return b.disabled and b.mouse_filter == Control.MOUSE_FILTER_IGNORE)
		and g.get_index() == h.view_root.get_index() + 1 and can_tap("confirm") and words("feast").ends_with("Armed") and words("back") == "Cancel")
	await _game_step(h.QUIET_S * 0.5)
	var mid_a: float = g.self_modulate.a
	await _game_step(h.QUIET_S * 0.5 + 0.05)
	_game_release()
	check("10d2 quiet: it fades out over QUIET_S (%.2f half way) and goes (%d left)" % [mid_a, g.get_child_count()], mid_a > 0.2 and mid_a < 0.8 and g.get_child_count() == 0)
	# a second redraw inside the fade: one ghost, the newer, fading from the start
	tap("back")   # Cancel
	await _game_step(h.QUIET_S * 0.5)
	tap("feast")
	var a_again: float = g.self_modulate.a
	await _game_step(h.QUIET_S * 0.75)
	var n_mid: int = g.get_child_count()
	await _game_step(h.QUIET_S * 0.5)
	_game_release()
	check("10d2 quiet: a redraw inside the fade keeps one ghost, the newer, fading from the start (alpha %.2f, %d mid, %d after)" % [a_again, n_mid, g.get_child_count()],
		a_again == 1.0 and n_mid == 1 and g.get_child_count() == 0)
	tap("confirm")
	check("10d2 quiet: Feast used (its die burns away to the pot, the plate counts) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	await _game_wait(1.0)
	# Strike: its target card and the choice card have their own Notice fades, so no crossfade over them
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(1.0)
	tap("roll")
	await _game_wait(2.0)
	g = h.ghost_root
	tap("strike")
	check("10d2 quiet: Strike armed (its target card fades and rises in) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	await _game_wait(0.5)
	# the choice card (Strike on Player 2: lose 50 or lend a die) comes in with the Notice motion
	tap("pick2")
	check("10d2 quiet: a target picked (the target card fades out) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	var cards: Array = h.page.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("table_card"))
	var ca: float = cards[0].modulate.a if not cards.is_empty() else -1.0
	await _game_wait(h.NOTICE_IN + 0.05)
	check("10d2 notice: the choice card fades in (alpha %.2f at first, %.2f after NOTICE_IN)" % [ca, cards[0].modulate.a if not cards.is_empty() and is_instance_valid(cards[0]) else -1.0],
		not cards.is_empty() and ca == 0.0 and is_instance_valid(cards[0]) and cards[0].modulate.a == 1.0)
	# a move that changes points (the plates count) has no old page over it
	tap("choose_points")
	check("10d2 quiet: Lose 50 (the plates count) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	await _game_wait(1.0)
	# Reduce Motion keeps the crossfade (a fade, not a move): the Menu put up builds the page again under it
	h.reduce_motion = true
	tap("menu")
	check("10d2 quiet under Reduce Motion: the crossfade stays (%d, alpha %.2f)" % [g.get_child_count(), g.self_modulate.a], g.get_child_count() == 1 and g.self_modulate.a == 1.0 and not h.moment_now)
	await _game_wait(h.QUIET_S + 0.05)
	tap("menu_close")
	await _game_wait(0.5)
	h.reduce_motion = false
	# a card's words: the Menu's Reduce motion switch fills the Menu again, its old words fading out over the new
	tap("menu")
	await _game_wait(0.5)
	var rm_key: String = "menu_motion" if h.btn.has("menu_motion") else ""
	if rm_key != "":
		tap(rm_key)
	var cg: CanvasGroup = h.card_ghost
	check("10d2 quiet: a card filled again crossfades its words (%s: ghost %s, over the new words %s)" % [rm_key, str(cg != null and is_instance_valid(cg)), str(cg != null and is_instance_valid(cg) and cg.get_index() == cg.get_parent().get_child_count() - 1)],
		rm_key != "" and cg != null and is_instance_valid(cg) and cg.get_child_count() > 0 and cg.get_index() == cg.get_parent().get_child_count() - 1)
	await _game_wait(h.QUIET_S + 0.05)
	check("10d2 quiet: and it goes", not is_instance_valid(cg))
	if rm_key != "":
		tap(rm_key)
	await _game_wait(h.QUIET_S + 0.05)
	tap("menu_close")
	await _game_wait(0.5)
	# the winner's ember burst: once, as the window lights; none under Reduce Motion
	await screen([6, 1, 1,  4, 4, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	h.s.seats[0].points = 940
	h._refresh()
	turns(3)
	_last_turn_animated()
	await _game_wait(0.1)
	var burst: Array = h.win_burst.filter(func(e): return is_instance_valid(e))
	var around := true
	var wr: Rect2 = h.win_window.get_global_rect() if h.win_window != null else Rect2()
	for e in burst:
		around = around and wr.grow(wr.size.x * 0.5).has_point(e.get_global_rect().get_center())
	check("10d2 win burst: %d flares round the winner's window as it lights (%s, winner %d)" % [burst.size(), str(around), h.s.winner], h.s.winner == 0 and burst.size() == h.WIN_BURST_N and around)
	# drawn in front of the page's candlelight, not under it (Stage 10d2 step 6: in the win clip they were hidden under it)
	var over_light := not burst.is_empty()
	for e in burst:
		var par: Node = e.get_parent()
		for c in par.get_children():
			if c is TableScreen._BoardLight and c.get_index() > e.get_index():
				over_light = false
	check("10d2 win burst: drawn over the page's candlelight (%s)" % str(over_light), over_light)
	await _game_wait(1.0)
	h._refresh()
	await _game_wait(0.1)
	check("10d2 win burst: once (a redraw of the page plays none: %d)" % h.win_burst.filter(func(e): return is_instance_valid(e)).size(), h.win_burst.filter(func(e): return is_instance_valid(e)).is_empty())
	await screen([6, 1, 1,  4, 4, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	h.s.seats[0].points = 940
	h._refresh()
	turns(3)
	h.reduce_motion = true
	_last_turn_animated()
	await _game_wait(0.1)
	check("10d2 win burst under Reduce Motion: none (%d), the window still lights" % h.win_burst.size(), h.s.winner == 0 and h.win_burst.filter(func(e): return is_instance_valid(e)).is_empty() and h.win_window != null)
	h.animate = false
	h.reduce_motion = false


## The last turn of a round played still, then the motion on for the tap that ends the match (the win page as it comes).
func _last_turn_animated() -> void:
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.animate = true
	tap("pass")


## Every Label's text under n, at any depth.
func _texts_deep(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).map(func(l): return l.text)


## Stage 11b (Ben's card after 0.35.1, "Separate them (Rec.)", replacing 11a's "One button, dice still"; "Keep the throw
## (Rec.)" stands): with motion on, after the entrance, a pushed touch (down and up through the viewport, as on a phone)
## on each die does nothing (no press, no sound or haptic, no throw, the dice at rest, the menu stays); one on the word
## PLAY throws the dice (they move only now) and setup opens when the throw ends. PLAY wears the kit's gold frame. On the
## iPhone and the iPhone Max.
func test_stage11a_play() -> void:
	var Room = preload("res://ui/room.gd")
	var bad := []
	for device in ["iphone", "iphone15_max"]:
		TableScreen.fake_device = device
		var d: Dictionary = TableScreen.DEVICES[device]
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], int(d.h * 2), int(d.w * 2))
		h.animate = true
		h.reduce_motion = false
		h.main_menu.visible = true
		h._refresh()
		await frames(2)
		var room = h.room
		room._process(Room.ENTER_S + 0.1)   # past the entrance (or none): a touch now is a press, not a skip
		if room.entering() or not room.running:
			bad.append("%s: the room not running past its entrance" % device)
			continue
		var frame: Control = room.letters.ui_play_label.look.get_node_or_null("frame")
		if frame == null or frame.get_meta("piece", "") != "frame_gold":
			bad.append("%s: PLAY has no gold frame" % device)
		for target in ["dice_five", "dice_skull", "dice_two", "ui_play_label"]:
			var r: Rect2 = Room.slot_of(room.table, target).rect
			var at: Vector2 = h.global_position - Vector2(h.safe_l, h.safe_t) + r.get_center() * h.pt_k
			var in_play: bool = h.btn.play.get_global_rect().has_point(at)
			var still_before: bool = dice_at_rest()
			var n0: int = h.fx_n
			touch(at, true)
			var pressed: bool = room.press_amount("ui_play") > 0.0
			touch(at, false)
			await frames(1)
			var thrown: bool = room.push_at >= 0.0 and h.main_menu.visible and not can_tap("deal")
			room._process(Room.LIFT_S + 0.05)
			var moving: bool = not dice_at_rest()
			room._process(Room.PUSH_S)
			await frames(2)
			if target.begins_with("dice"):
				if in_play or pressed or thrown or moving or h.fx_n != n0 or not h.main_menu.visible or room.push_at >= 0.0:
					bad.append("%s %s: in Play's area %s, pressed %s, thrown %s, moving %s, feedback %d, menu %s" % [device, target, in_play, pressed, thrown, moving, h.fx_n - n0, h.main_menu.visible])
			elif not (in_play and pressed and still_before and thrown and moving and not h.main_menu.visible and can_tap("deal")):
				bad.append("%s PLAY: in its area %s, pressed %s, still before %s, thrown %s, dice moving %s, setup %s" % [device, in_play, pressed, still_before, thrown, moving, can_tap("deal")])
	TableScreen.fake_device = ""
	h.animate = false
	h._refresh()
	check("11b Play, motion on: on the iPhone and the iPhone Max PLAY wears the gold frame; a pushed touch on each die does nothing (no press, feedback, throw or move); one on the word PLAY throws the dice (still before, moving after) and opens setup when the throw ends (%s)" % "; ".join(bad.slice(0, 4)), bad.is_empty())


## Stage 11a (Ben's card "The turn's total change (Rec.)"): the big number is the turn's total change and counts live
## after every change: +150 after the roll, then counting up to +240 as Feast lands, then down to +190 as a die is
## bought; the ledger keeps each step. With motion on and with Reduce Motion (a count is not a movement); still, whole at
## once with no tick.
func test_stage11a_count() -> void:
	for mode in ["still", "motion on", "Reduce Motion"]:
		await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.animate = mode != "still"
		h.reduce_motion = mode == "Reduce Motion"
		tap("ready")
		tap("roll")
		await _game_wait(3.0)   # the dice formed and the roll's count over
		var after_roll: String = _score_text()
		var t0: int = h.ticks
		tap("feast")
		tap("confirm")
		await _game_wait(h.SCORE_COUNT * 0.5)
		var mid_up: String = _score_text()
		await _game_wait(h.SCORE_COUNT * 0.5 + 1.5)
		var after_feast: String = _score_text()
		var ledger_feast: String = ledger_text()
		var t1: int = h.ticks
		tap("buy")
		await _game_wait(h.SCORE_COUNT * 0.5)
		var mid_down: String = _score_text()
		await _game_wait(h.SCORE_COUNT * 0.5 + 1.5)
		var after_buy: String = _score_text()
		var n_up: int = int(mid_up.replace("+", "")) if mid_up.begins_with("+") else -1
		var n_down: int = int(mid_down.replace("+", "")) if mid_down.begins_with("+") else -1
		var counted: bool
		if mode == "still":
			counted = mid_up == "+240" and mid_down == "+190" and h.ticks == t0
		else:
			counted = n_up > 150 and n_up < 240 and n_down > 190 and n_down < 240 and t1 > t0 and h.ticks > t1
		check("11a big number, %s: +150 after the roll, +240 after Feast, +190 after a die bought, %s (%s, %s half way to Feast's, %s, %s half way to the buy's, %s; ledger %s)" % [mode, "whole at once, no tick" if mode == "still" else "counting up then down, with ticks", after_roll, mid_up, after_feast, mid_down, after_buy, ledger_feast],
			after_roll == "+150" and after_feast == "+240" and after_buy == "+190" and counted and ledger_feast == "Roll +150 Feast +90 TOTAL 240"
			and ledger_text() == "Roll +150 Feast +90 Buy a die −50 TOTAL 190")
	h.animate = false
	h.reduce_motion = false


## Stage 11a (carried from 10d3: "again." alone on the last line of a note): no note on the Test notes card ends on a
## line holding one word, on the iPhone, the iPhone 17 and the iPhone Max, measured with the label's own font, size and
## width (a TextParagraph broken as the label breaks it).
func test_stage11a_notes() -> void:
	var lone := []
	var n := 0
	for device in ["iphone", "iphone17", "iphone_max"]:
		TableScreen.fake_device = device
		var d: Dictionary = TableScreen.DEVICES[device]
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], int(d.h * 2), int(d.w * 2))
		h.main_menu.visible = true
		h._refresh()
		tap("notes")
		await frames(2)
		for c in h.notes_list.find_children("*", "Label", true, false):
			var lb: Label = c
			if lb.autowrap_mode == TextServer.AUTOWRAP_OFF or lb.text.count(" ") + lb.text.count(" ") < 3:
				continue
			var tp := TextParagraph.new()
			tp.width = lb.size.x
			tp.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
			tp.add_string(lb.text, lb.get_theme_font("font"), lb.get_theme_font_size("font_size"))
			n += 1
			if tp.get_line_count() < 2:
				continue
			var r: Vector2i = tp.get_line_range(tp.get_line_count() - 1)
			var last: String = lb.text.substr(r.x, r.y - r.x).strip_edges()
			if not (last.contains(" ") or last.contains(" ")):
				lone.append("%s: '%s'" % [device, last])
		tap("notes_close")
	TableScreen.fake_device = ""
	check("11a Test notes: no note ends on a lone word, on the iPhone, iPhone 17 and iPhone Max (%d wrapped notes measured; lone: %s)" % [n, "; ".join(lone.slice(0, 4))], lone.is_empty() and n > 10)


## Stage 11a (carried from 10d3: Feast read "FREE" on its switched-off token in Purgatory): in Purgatory every token that
## cannot be used, and Buy a die, says "In Purgatory" under its name, before the escape roll and after one that fails;
## Envy's Glance, which works there, keeps its own line. Out of Purgatory no token says it.
func test_stage11a_purgatory_tokens() -> void:
	var subs := func(key: String) -> String:
		if not h.btn.has(key):
			return "(none)"
		var ls: Array = h.btn[key].find_children("*", "Label", true, false)
		return ls[1].text if ls.size() > 1 else ""
	var seen := []
	var ok := true
	for sins in [["gluttony", "pride", "wrath", "envy"], ["envy", "pride", "wrath", "gluttony"]]:
		await screen([4, 6, 5], 1, false, sins)
		h.s.seats[0].purgatory = true
		h.s.seats[0].last_roll = [1, 2, 3]
		h._refresh()
		tap("ready")
		for when in ["before the roll", "after a failed roll"]:
			if when != "before the roll":
				tap("roll")
				await _game_wait(3.0)
			var keys: Array = h.token_row.get_children().map(func(c): return str(c.get_meta("key", "")))
			for k in keys:
				if k == "" or k == "back":
					continue
				var sub: String = subs.call(k)
				seen.append("%s %s: %s" % [sins[0], k, sub])
				if k == "glance":
					ok = ok and sub != "In Purgatory"
				else:
					ok = ok and sub == "In Purgatory"
			ok = ok and keys.has("buy") and (sins[0] != "envy" or keys.has("glance"))
	# out of Purgatory: a cost, never "In Purgatory"
	await screen([4, 6, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	await _game_wait(3.0)
	var free_subs: Array = h.token_row.get_children().map(func(c): return subs.call(str(c.get_meta("key", ""))))
	check("11a Purgatory tokens: each off token and Buy a die say In Purgatory, Glance keeps its line, before and after a failed escape roll; none out of Purgatory (%s; out: %s)" % ["; ".join(seen), str(free_subs)],
		ok and seen.size() >= 8 and not free_subs.has("In Purgatory"))

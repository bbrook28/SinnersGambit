## Stage 13b: a CPU's turn on the table screen (ui/cpu_play.gd plays it through the screen's own handlers; game/cpu.gd
## decides). Driven on the game's own clock (_game_step), with real taps (pushed input) where a person would tap.
## The Spark beat and the long matches (functions here too) run from tests/cpu_beat_test.gd.
## godot --headless --path . --script res://tests/cpu_screen_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Cpu = preload("res://game/cpu.gd")
const MatchSave = preload("res://ui/match_save.gd")
const MatchLog = preload("res://ui/match_log.gd")


func _initialize() -> void:
	await run("cpu_screen_test", [
		test_cpu_plain_turn,
		test_cpu_attack_on_person,
		test_cpu_strike_waits,
		test_you_one_human,
		test_you_two_humans,
		test_you_win,
		test_you_from,
		test_person_locked,
		test_person_strikes_cpu,
		test_person_spark_named,
		test_person_spark_armed,
		test_cpu_moments,
		test_cpu_dim_after_reveal,
		test_stale_reveal,
		test_save_person_turn,
		test_save_cpu_turn,
		test_save_beat,
		test_save_choice,
		test_save_two_people,
		test_save_old_version,
		test_tray_one_row,
		test_chip_clear,
		test_cpu_words_one_line,
		test_win_you,
		test_last_match_nbsp,
		test_cpu_spark_on_cpu,
		test_cpu_spark_on_person,
		test_cpu_spark_capped,
		test_practice_rival_words,
		test_go_on_size,
		test_person_deals_cpu,
		test_two_people_card,
		test_person_hit_full,
		test_spark_button_fits,
		test_two_people_spark_line,
		test_spark_line_shows,
		test_cpu_awaken_hold,
		test_cpu_pace,
		test_cpu_line_min,
		test_mash_cpu_turn,
		test_mash_big_button,
		test_mash_go_on,
	])


## The line of what happened, "" while there is none or a CPU still says what it is about to do (its reason, #117).
func _result() -> String:
	return "" if h.flash_line == h.cpu_play.said else h.flash_line


## The seats whose windows are lit as a target.
func _lit() -> Array:
	return range(h.s.seats.size()).filter(func(i): return str(h.panels[i].window.get_meta("state", "")) == "target")


## A CPU (seat i) answers a Strike or a Cut a Deal in view (Ben's cards "Put it in (Recommended)", "Show it for both
## (Recommended)", "Bright too (Recommended)"): the bright card says it is choosing, a tap on it does nothing, after 0.9 s
## the card says it chose, with that answer's button the brightest, and 0.9 s later the answer counts. want: the answer ("die"
## or "points"), "" for either.
func _answer_shown(tag: String, i: int, want: String) -> void:
	var dt := 1.0 / 60.0
	var pts: int = h.s.seats[i].points
	var words := " ".join(_seen(h.card_layer))
	check("%s: the card is up, bright (%s): %s" % [tag, str(h.card_layer.modulate), words],
		words.contains("%s is choosing" % h.seat_name(i)) and h.card_layer.modulate == Color.WHITE and not can_tap("back"))
	var bar: String = h.title.text.replace("\u00A0", " ").replace("\n", " ")
	check("%s: the hint bar says who used what and that they choose (‘%s’)" % [tag, bar], bar.contains(" used ") and bar.ends_with("They choose."))
	if not h.btn.has("choose_die"):
		return
	await finger(centre("choose_die"))
	check("%s: a tap on the card does nothing" % tag, not h.act.is_empty() and not h.act.args.has("choice") and h.s.seats[i].points == pts)
	var a: float = await _until(func(): return h.cpu_pick != "", 4.0, dt)
	var pick: String = h.cpu_pick
	words = " ".join(_seen(h.card_layer))
	var other: String = "points" if pick == "die" else "die"
	bar = h.title.text.replace("\u00A0", " ").replace("\n", " ")
	check("%s: then the bar says what they chose (‘%s’)" % [tag, bar], bar.contains(" used ") and (bar.ends_with("They lend a die.") if pick == "die" else (bar.contains("They lose ") or bar.contains("They pay "))))
	check("%s: after %.2f s the card says it chose (%s: %s), that button brighter than the other, still bright (%s)" % [tag, a, pick, words, str(h.card_layer.modulate)],
		absf(a - 0.9) < 0.1 and (want == "" or pick == want) and words.contains("%s chose" % h.seat_name(i)) and not words.contains("is choosing")
		and h.btn["choose_" + pick].modulate == Color.WHITE and h.btn["choose_" + other].modulate.r < 0.5 and h.card_layer.modulate == Color.WHITE)
	var b: float = await _until(func(): return h.act.is_empty(), 4.0, dt)
	check("%s: %.2f s later the answer counted and the card is gone" % [tag, b], absf(b - 0.9) < 0.1 and h.cpu_pick == "" and not h.btn.has("choose_die"))


## Session #36 (Ben's cards "0.6 s (Recommended)" and "1.0 s (Recommended)"): a CPU waits BEFORE_S 0.6 s from its
## turn's open to its roll, and AFTER_S 1.0 s from its roll's landing to its next move (Sloth, Player 1, no pre-roll
## ability: its next move is its Aura on the leader).
## Session #37 (Ben's card "Fix it in this test (Recommended)"): the CPU node is held for the first stepped frame. That
## frame began before _game_step set the time scale to 0, so the engine gives a tween made in it that frame's real delta:
## the CPU's open step, made there, ran 0.0011 to 0.0167 s ahead (0.617 or 0.633 s by test order) and about 0.1 s ahead
## on a slow machine (0.533 s at 100 ms frames, scratch/s37/seq_probe.gd). Held, the turn opens on a frame of delta 0 and
## the roll reads 0.6 s plus the CPU's two fixed frames (its timer ends in one frame, it acts the next), in every order
## and at any frame speed. The same leak in other tests belongs to the test-clock fix (tests/table_base.gd).
func test_cpu_pace() -> void:
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [200, 250, 250, 400], 3, [5, 4, 1])
	var dt := 1.0 / 60.0
	h.cpu_play.set_process(false)
	await _game_step(dt)
	h.cpu_play.set_process(true)
	var to_roll: float = await _until(func(): return h.cpu_play.steps >= 1, 5.0, dt)
	await _until(func(): return h.cpu_play.phase == "swap", 5.0, dt)
	var to_move: float = await _until(func(): return h.cpu_play.steps >= 2, 5.0, dt)
	# Ben's card values written out, not read from cpu_play, so a changed constant fails here
	var want_roll: float = 0.6 + 2.0 * dt
	var want_move: float = 1.0 + dt   # the landing is seen in the frame the CPU starts its pause
	check("Session #36 pace: the roll %.3f s after the turn opened (0.6 and two frames: %.3f), the next move %.3f s after the landing (1.0 and a frame: %.3f)" % [to_roll, want_roll, to_move, want_move],
		absf(to_roll - want_roll) <= 0.5 * dt and absf(to_move - want_move) <= 0.5 * dt)


## Session #36 (Ben's card "At least 2.0 s (Recommended)": "The CPU's next move waits until the line has shown 2.0 s,
## counted once the animation is over."): Sloth's Aura on the person, motion on; from the first frame its line is in the
## hint bar with no moment playing, the CPU's next step (its End turn) waits at least 2.0 s; the line stays on screen all
## that time.
func test_cpu_line_min() -> void:
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [200, 250, 250, 400], 3, [5, 4, 1])
	h.animate = true
	h._refresh()
	var dt := 1.0 / 60.0
	var up: float = await _until(func(): return _result() != "", 10.0, dt)
	await _until(func(): return not h.moment_busy() and _result() != "", 10.0, dt)
	var line: String = h.flash_line
	var steps_then: int = h.cpu_play.steps
	var tc: int = h.s.turn_count
	var seen := {"kept": true}
	var held: float = await _until(func():
		var moved: bool = h.cpu_play.steps != steps_then or h.s.turn_count != tc or h.cpu_play.said_buy == tc   # #117: a buy is announced first, in this line's place
		if not moved:   # the step that ends the wait clears the line in its own frame
			seen.kept = seen.kept and h.title.text.replace("\u00A0", " ") == line.replace("\u00A0", " ") and h.title.is_visible_in_tree()
		return moved, 10.0, dt)
	check("Session #36 line minimum: ‘%s’ up after %.2f s; the CPU’s next step came %.3f s after the line was on screen with no moment (at least 2.0), the line kept all that time (%s)" % [line, up, held, str(seen.kept)],
		up >= 0.0 and line != "" and held >= 2.0 - dt and seen.kept)


var views: Array = []   # every view seen while stepping (a pass page would show as "handover")


## Steps the game's clock in steps of dt until done() or for at most secs; returns the game seconds it took (-1: not
## done). Every view the screen showed is kept in views.
func _until(done: Callable, secs: float, dt := 0.05) -> float:
	var t := 0.0
	while t < secs:
		if done.call():
			return t
		await _game_step(dt)
		t += dt
		if not views.has(h.view):
			views.append(h.view)
	return t if done.call() else -1.0


## A 1-person, 3-CPU match on these Sins with these points, the person in seat me, on the first seat's turn (round 3:
## the CPUs weigh their abilities as in any round from 2).
func _cpu_table(sins: Array, points: Array, me: int, faces = null) -> void:
	TableScreen.fake_device = ""
	await screen(faces, 1, false, sins)
	h.start_cpu_match([me])
	for i in 4:
		h.s.seats[i].points = points[i]
	h.s.round_number = 3
	h.s.turn_count = 8
	h._refresh()
	views = []


## The log's move lines as text.
func _log_lines() -> Array:
	return h.log.entries.map(func(e): return "%s %s" % [str(e.get("who", "")), str(e.get("text", ""))])


## A CPU's plain turn (round 1: roll and buy only): it rolls, ends its turn, and the next seat's turn opens with no pass
## page; the strip under the portrait says who is playing, the hint bar is empty and keeps its frame (Ben, 2026-12-13:
## "<Sin> is playing" stays under the portrait only); no Your turn ribbon.
func test_cpu_plain_turn() -> void:
	TableScreen.rules_over = {}   # round 1 as built: no abilities
	await screen([5, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.start_cpu_match([3])
	views = []
	var hint_seen: String = h.title.text
	var strip: String = shown().replace("\n", " ")
	var hint_box: Vector2 = h.title.size
	await _until(func(): return false, 0.6)   # mid-turn: rolled, not yet passed
	var mid := {"hint": h.title.text, "box": h.title.size, "shown": h.title.is_visible_in_tree(), "turn": h.s.turn}
	var cpu_on: bool = h.cpu_turn()
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("CPU plain turn: Player 1 (a CPU) played its turn on its own in %.2f s of game time; the strip under the portrait said Wrath (%s; Stage 13c: the Sin’s name, on one line)" % [took, strip],
		cpu_on and took > 0.0 and took < 4.0 and strip.contains("Wrath") and not strip.contains("is playing"))
	check("CPU plain turn: the hint bar is empty at the start (‘%s’) and mid-turn (‘%s’, turn %d), shown and the same size (%s, %s)" % [hint_seen, mid.hint, mid.turn, str(hint_box), str(mid.box)],
		hint_seen == "" and mid.hint == "" and mid.turn == 0 and mid.shown and mid.box == hint_box and hint_box.y > 0.0)
	check("CPU plain turn: no pass page into or out of it (views %s), its roll in the log (%s)" % [str(views), str(_log_lines())],
		not views.has("handover") and _log_lines().any(func(l): return l.contains("rolled")))
	check("CPU plain turn: no Your turn ribbon on a CPU’s seat (%s)" % str(_ribbons()), _ribbons().is_empty())
	TableScreen.rules_over = {"abilities_round": 1}


## The seats whose strip carries the Your turn ribbon now.
func _ribbons() -> Array:
	var out := []
	for n in h.view_root.find_children("*", "Control", true, false):
		if n.has_meta("ribbon"):
			out.append(str(n.get_meta("ribbon")))
	return out


## A CPU's attack on the person: Sloth (Player 1, a CPU) Auras the leader, the person (Player 4); the badge, the log line
## and the hint show it, and the person's next roll is slowed.
func test_cpu_attack_on_person() -> void:
	# Sloth stays within 150 of the leader after its roll and Slow Drip (200 + 90 + 40), so its Aura is free and worth it
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [200, 250, 250, 400], 3, [5, 4, 1])
	var seen := {"hint": ""}   # a lambda keeps its own copy of a local: the hint goes in a Dictionary
	var took: float = await _until(func():
		if _result() != "" and seen.hint == "":
			seen.hint = h.title.text.replace("\u00A0", " ")   # 0.38.0b: a two-line hint keeps its last line's words together with U+00A0
		return h.s.turn == 1, 10.0)
	var hint_after: String = seen.hint
	check("CPU attack: Sloth’s turn ended in %.2f s with Lethargic Aura on the person (slowed: %s); the hint showed ‘%s’" % [took, str(h.s.seats[3].lethargic), hint_after],
		took > 0.0 and h.s.seats[3].lethargic and hint_after.contains("Next turn"))
	check("CPU attack: the CPU’s line names its seat, and the one human is ‘you’ (%s)" % hint_after,
		hint_after.begins_with("Next turn, you roll one die twice and keep the lower.") and hint_after.contains("Player 1 gained") and not hint_after.contains("Player 4"))
	check("CPU attack: the log has it (%s); the cap noted the person as hit this round (%s)" % [str(_log_lines()), str(h.s.cpu_hits)],
		_log_lines().any(func(l): return l.contains("Lethargic Aura")) and h.s.cpu_hits == [3])


## A CPU's Strike on the person: Wrath (Player 1, a CPU, within 150 of the leader: free) Strikes the person (Player 4,
## the leader, no 5 or 6 to Spark); the choice card comes up for the person and the CPU's turn waits for the answer.
func test_cpu_strike_waits() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], 3, [4, 4, 1])
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	await _until(func(): return h.cpu_play.phase == "aim" and not h.act.is_empty(), 10.0)
	check("CPU Strike: no target card while the CPU aims, only its target’s window is lit (%s)" % str(_lit()), h.felt_card == null and _lit() == [3])
	var waited: float = await _until(func(): return h.person_choosing(), 10.0)
	var turn_then: int = h.s.turn
	await _until(func(): return false, 3.0)
	check("CPU Strike: the person’s choice card came up after %.2f s, and the CPU’s turn waited 3 s for it (turn %d, still choosing: %s, Lose/Pay tappable: %s)" % [waited, h.s.turn, str(h.person_choosing()), str(can_tap("choose_points"))],
		waited > 0.0 and h.s.turn == turn_then and turn_then == 0 and h.person_choosing() and can_tap("choose_points"))
	check("CPU Strike: the person’s choice card has no Cancel (the Strike is the CPU’s to cancel, not theirs: %s)" % str(can_tap("back")), not can_tap("back"))
	await finger(centre("choose_points"))
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("CPU Strike: the person’s real tap on Lose 50 answered it (points %d) and the CPU’s turn went on to its end (%.2f s)" % [h.s.seats[3].points, took],
		took >= 0.0 and h.s.seats[3].points == 350)


## Wrath (Player 1, a CPU) Strikes Player 4, as in test_cpu_strike_waits; humans: the seats people play. Returns what the
## screen said while Player 4 chose and after their real tap on Lose 50.
func _strike_on_four(humans: Array) -> Dictionary:
	await screen([4, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.start_cpu_match(humans)
	for i in 4:
		h.s.seats[i].points = [300, 200, 200, 400][i]
	h.s.round_number = 3
	h.s.turn_count = 8
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	await _until(func(): return h.person_choosing(), 10.0)
	var out := {"card": " ".join(_seen(h.card_layer)), "chip": seat_text(3).replace("\n", " "), "hint": h.title.text}
	await finger(centre("choose_points"))
	await _until(func(): return h.flash_line != "", 3.0)
	out["after"] = h.title.text
	await _until(func(): return h.s.turn == 1, 10.0)
	out["log"] = " | ".join(_log_lines())
	return out


## Ben, 2026-12-13: "With exactly one human at the table, the screen says 'you' for them." The choice card's head, the
## chip under their portrait, the hint while they choose and the result line say you; the log keeps seat names.
func test_you_one_human() -> void:
	var w: Dictionary = await _strike_on_four([3])
	check("You, one human: the choice card says ‘You are choosing’ (%s)" % w.card, w.card.contains("You are choosing") and not w.card.contains("Player 4"))
	check("You, one human: the chip says ‘You choose’ (%s)" % w.chip, w.chip.contains("You choose") and not w.chip.contains("P4 chooses"))
	check("You, one human: the hint says ‘Player 1 used Vengeful Strike on you.’ (%s)" % w.hint, w.hint == "Player 1 used Vengeful Strike on you.")
	check("You, one human: the result line says ‘You chose to lose 50.’ (%s)" % w.after, w.after == "You chose to lose 50.")
	check("You, one human: the log keeps seat names (%s)" % w.log, w.log.contains("Player 4") and not w.log.contains("You chose"))
	check("You, one human: the lend button keeps the CPU’s seat name, for P1’s next 2 turns (%s)" % w.card, w.card.contains("for P1’s next 2 turns"))


## The same with two people at the table (Players 3 and 4): seat names, as before.
func test_you_two_humans() -> void:
	var w: Dictionary = await _strike_on_four([2, 3])
	check("You, two humans: the choice card names the seat (%s)" % w.card, w.card.contains("Player 4 is choosing") and not w.card.contains("You are"))
	check("You, two humans: the chip names the seat (%s)" % w.chip, w.chip.contains("P4 chooses"))
	check("You, two humans: the hint names the seat (%s)" % w.hint, w.hint == "Player 1 used Vengeful Strike on Player 4.")
	check("You, two humans: the result line names the seat (%s)" % w.after, w.after == "Player 4 chose to lose 50.")


## Stage 13b, fourth session: the win screen says "You win" when the one person at a CPU table wins; a CPU's win and a
## win at a table of two people keep the seat name.
func test_you_win() -> void:
	for case in [[[3], 3, "You win"], [[3], 1, "Player 2 wins"], [[2, 3], 3, "Player 4 wins"]]:
		await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], 0)
		h.start_cpu_match(case[0])
		h.s.seats[case[1]].points = 1100
		h.s.winner = case[1]
		h.s.phase = Rules.OVER
		h._refresh()
		check("You win: people %s, Player %d wins: the title says ‘%s’ (%s)" % [str(case[0]), case[1] + 1, case[2], h.title.text], h.title.text == case[2])


## Stage 13b, fourth session: a die a CPU holds from the one person is tagged FROM YOU while it waits, and YOU on its ring
## once rolled with; at a table of two people the seat's tag (FROM P4, P4) stays.
func test_you_from() -> void:
	for people in [[3], [2, 3]]:
		await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], 3)
		h.start_cpu_match(people)
		h.s.phase = Rules.FATE
		Rules._take_die(h.s, 3, 0, 2, "charm")
		h._refresh()
		var waiting := " | ".join(_seen(h).filter(func(t): return t.begins_with("FROM")))
		h.s.loans[0].rolled = true
		h.s.loans[0].fresh = false
		h.s.seats[0].last_roll = [4, 2, 1, 5]
		h.s.phase = Rules.GAMBIT
		h._refresh()
		# the ring's tag (0.38.0e item 3, Ben's card "'P2' tag, full-size face (Recommended)": only the lender, "YOU" or
		# "P4", under the die): found by its node's meta, as plates also say "P4"
		var tags: Array = h.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("loan_tag") and c.is_visible_in_tree())
		var ring := " | ".join(tags.map(func(c): return str(c.get_meta("loan_tag"))))
		if people.size() == 1:
			check("From you, one person: the CPU’s waiting die says FROM YOU (%s), its rolled die’s ring YOU (%s)" % [waiting.replace("\n", " "), ring],
				waiting == "FROM\nYOU" and ring == "YOU")
		else:
			check("From you, two people: the CPU’s waiting die says FROM P4 (%s), its rolled die’s ring P4 (%s)" % [waiting.replace("\n", " "), ring],
				waiting == "FROM\nP4" and ring == "P4")


## Three CPU turns in a row end on the person's turn, with no pass page; the person's buttons are live again.
func test_three_cpu_turns() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [100, 100, 100, 100], 0, [5, 4, 1])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("pass")
	views = []
	var took: float = await _until(func(): return h.s.turn == 0, 30.0)
	check("Three CPU turns: the person’s turn came back in %.2f s with no pass page (views %s)" % [took, str(views)],
		took > 0.0 and not views.has("handover") and h.view == "turn")
	check("Three CPU turns: the person’s Roll is live again, the hint is not a CPU’s (%s)" % h.title.text,
		can_tap("roll") and not h.title.text.contains("is playing") and not h.cpu_turn())


## While a CPU plays: the person's Roll and Buy ignore real taps (dimmed, off), Menu opens (the CPU waits under it), and
## a seat window opens that seat's card.
func test_person_locked() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [100, 100, 100, 100], 3, [5, 4, 1])
	var roll_b: Control = h.btn.get("roll")
	var off: bool = roll_b != null and roll_b.disabled and roll_b.get_meta("cpu_lock", false)
	# a real tap where Roll is: the CPU's own roll is the only roll made (by the CPU, after its beat)
	var log_before: int = h.log.entries.size()
	await finger(roll_b.get_global_rect().get_center())
	var rolled_by_tap: bool = h.log.entries.size() != log_before and h.s.turn == 0 and h.cpu_play.phase == "open"
	check("Locked: Roll is off and dimmed while a CPU plays (%s), and a real tap on it rolls nothing for the person (%s)" % [str(off), str(not rolled_by_tap)],
		off and not rolled_by_tap)
	# the Menu: a real tap opens it, and the CPU waits under it
	await _until(func(): return h.cpu_play.phase == "landed" or h.cpu_play.phase == "swap" or h.cpu_play.phase == "ability" or h.cpu_play.phase == "buy", 5.0)
	await finger(centre("menu"))
	var menu_up: bool = h.game_menu.visible
	var phase_then: String = h.cpu_play.phase
	var steps_then: int = h.cpu_play.steps
	await _until(func(): return false, 3.0)
	check("Locked: the Menu opens with a real tap (%s) and the CPU waits under it for 3 s (steps %d to %d)" % [str(menu_up), steps_then, h.cpu_play.steps],
		menu_up and h.cpu_play.steps == steps_then and h.cpu_play.phase == phase_then)
	await finger(centre("menu_close"))
	# a seat window: its card
	await finger(centre("sin2"))
	var card_up: bool = h.seat_card.visible and h.seat_show == 2
	check("Locked: a real tap on Player 3’s window opens their seat card while a CPU plays (%s)" % str(card_up), card_up)
	h.seat_card.visible = false
	h._refresh()
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("Locked: the CPU’s turn went on once the cards closed (%.2f s)" % took, took >= 0.0)


## A person's Strike on a CPU: its choice card shows it choosing, then what it chose, 0.9 s each (_answer_shown).
## On 400 points with a die to spare it lends the die 40 times in 100 (cfg.strike_lend), else it loses the points.
func test_person_strikes_cpu() -> void:
	for pair in [[0.39, "die"], [0.41, "points"]]:
		await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 400, 200, 100], 0, [4, 4, 1])
		h.s.seats[1].dice = 4
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		h.s.rng = Faces.new([], [pair[0]])
		h._on_ability("strike", 0)
		h._on_target(1)
		await _answer_shown("Person’s Strike on a CPU, a draw of %.2f" % pair[0], 1, pair[1])
		var line := str(h.log.entries[-1].get("text", ""))
		check("Person’s Strike on a CPU, a draw of %.2f: it gives the %s (%s; points %d, loans %d)" % [pair[0], pair[1], line, h.s.seats[1].points, h.s.loans.size()],
			h.act.is_empty() and not h.person_choosing() and h.s.loans.size() == (1 if pair[1] == "die" else 0)
			and h.s.seats[1].points == (400 if pair[1] == "die" else 400 - int(h.s.cfg.strike_loss)))


## A person's Wrath (Player 4) on a CPU's turn: the CPU (Pride, Player 1) rolls a 6, the only 5 or 6 open to Wrath, so
## the strip's button names it; a real tap Sparks it at once, it is in the log, and the cap does not note it (a person's
## attack is never noted). The CPU's turn goes on to its end.
func test_person_spark_named() -> void:
	await _cpu_table(["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], 3, [6, 4, 1])
	for i in [1, 2]:
		h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	var up: float = await _until(func(): return can_tap("spark_out") and h.spark_named(3) == 0, 6.0)
	var said: String = str(h.btn["spark_out"].get_meta("words", "")) if h.btn.has("spark_out") else ""
	check("Person’s Spark, named: the button came up on the CPU’s roll after %.2f s and names its die (‘%s’)" % [up, said],
		up >= 0.0 and said.begins_with("Spark the "))
	if up < 0.0:
		return
	var log_before: int = h.log.entries.size()
	await finger(centre("spark_out"))
	var new_lines: Array = _log_lines().slice(log_before)
	check("Person’s Spark, named: a real tap fired it at once (%s), nothing left armed (%s)" % [str(new_lines), str(h.act)],
		new_lines.any(func(l): return l.contains("Spark of Rage")) and h.act.is_empty())
	check("13d Person’s Spark, named: the line reads ‘You rerolled Player 1’s 6 and it came up N.’ (%s)" % h.flash_line,
		h.flash_line.begins_with("You rerolled Player 1’s 6 and it came up ") and h.flash_line.ends_with("."))
	check("Person’s Spark, named: not noted by the cap (cpu_hits %s)" % str(h.s.cpu_hits), not h.s.cpu_hits.has(0))
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("Person’s Spark, named: the CPU’s turn went on to its end (%.2f s)" % took, took >= 0.0)


## A person's plain Spark on a CPU's turn: a second roll is open to Wrath (Player 2's older 6), so the button only arms.
## While it is armed the CPU waits; a real tap on the button again drops it and the CPU goes on; armed again, a real tap
## on the CPU's window aims it (the Spark is in the log, not noted by the cap) and the CPU goes on to its end.
func test_person_spark_armed() -> void:
	await _cpu_table(["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], 3, [5, 4, 1])
	h.s.seats[1].last_roll = [6, 2, 1]
	h.s.seats[2].last_roll = [4, 2, 1]
	h._refresh()
	var up: float = await _until(func(): return can_tap("spark_out") and h.s.seats[0].last_roll.has(5) and h.cpu_play.phase != "open", 6.0)
	check("Person’s Spark, armed: the plain button is up on the CPU’s turn (%.2f s, ‘%s’, named %d)" % [up, str(h.btn["spark_out"].get_meta("words", "")) if h.btn.has("spark_out") else "", h.spark_named(3)],
		up >= 0.0 and h.spark_named(3) == -1)
	if up < 0.0:
		return
	await finger(centre("spark_out"))
	var armed: bool = not h.act.is_empty() and int(h.act.by) == 3
	var steps_then: int = h.cpu_play.steps
	await _until(func(): return false, 3.0)
	check("Person’s Spark, armed: a real tap armed it (%s) and the CPU waited 3 s (steps %d to %d, turn %d)" % [str(armed), steps_then, h.cpu_play.steps, h.s.turn],
		armed and h.cpu_play.steps == steps_then and h.s.turn == 0)
	# dropped: a real tap on its Cancel (the strip's button, or the target card's)
	var cancel := "spark_out" if can_tap("spark_out") else "back"
	var cancel_ok: bool = can_tap(cancel)
	if cancel_ok:
		await finger(centre(cancel))
	var dropped: bool = h.act.is_empty()
	# Session #36 (Ben's card "1.0 s (Recommended)" for AFTER_S): armed before the CPU's roll had settled, so after the
	# drop the CPU's next move comes after AFTER_S (to the swap step), the Spark beat (the person can still Spark this
	# roll) and AFTER_S again (to its ability): 4.0 s now, 2.9 s with the old 0.45 s pauses, which this window's fixed
	# 3.0 s had fitted. The window follows the CPU's own values, with half a second over.
	var limit: float = 2.0 * h.cpu_play.AFTER_S + h.cpu_play.BEAT_S + 0.5
	var moved: float = await _until(func(): return h.cpu_play.steps != steps_then or h.cpu_play.said_buy == h.s.turn_count or h.s.turn != 0, limit)   # #117: a buy is announced first
	check("Person’s Spark, armed: a real tap on %s dropped it (%s) and the CPU went on (%.2f s)" % [cancel, str(dropped), moved],
		cancel_ok and dropped and moved >= 0.0)
	# armed again (if the CPU's turn is still on and the button up), then aimed with a real tap on the CPU's window
	if h.s.turn != 0 or not can_tap("spark_out"):
		check("Person’s Spark, armed: the button was still up to arm again (turn %d)" % h.s.turn, false)
		return
	await finger(centre("spark_out"))
	var log_before: int = h.log.entries.size()
	var aim := "pick0" if can_tap("pick0") else "target0"
	var aim_ok: bool = can_tap(aim)
	if aim_ok:
		await finger(centre(aim))
	var new_lines: Array = _log_lines().slice(log_before)
	check("Person’s Spark, armed: a real tap on %s aimed it at the CPU (%s), nothing armed (%s), no seat card (%s)" % [aim, str(new_lines), str(h.act), str(h.seat_card.visible)],
		aim_ok and new_lines.any(func(l): return l.contains("Spark of Rage")) and h.act.is_empty() and not h.seat_card.visible)
	check("Person’s Spark, armed: not noted by the cap (cpu_hits %s)" % str(h.s.cpu_hits), not h.s.cpu_hits.has(0))
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("Person’s Spark, armed: the CPU’s turn went on to its end (%.2f s)" % took, took >= 0.0)


## A CPU's moments at full length since session #36 (Ben's card "Normal speed (Recommended)"; half length before): Gluttony
## (a CPU) Bites the leader, a CPU (Player 2), then in a second table the person (Player 4) (an Aura takes no points: no hit
## moment). The hit's tweens run at CPU_MOMENT_SPEED (1) both times, and the hit lasts as long on the game's clock (from
## the Bite to the table quiet again).
func test_cpu_moments() -> void:
	var got := []
	for target in [1, 3]:
		var pts := [200, 250, 250, 250]
		pts[target] = 400
		await _cpu_table(["gluttony", "pride", "sloth", "envy"], pts, 3, [5, 4, 1])
		h.animate = true
		h._refresh()
		await _until(func(): return _result() != "", 10.0)
		var speeds := {}
		for tw in h.skip_tweens:
			if tw != null and tw.is_valid():
				speeds[float(tw.get_meta("speed", 1.0))] = true
		var took: float = await _until(func(): return not h.moment_busy(), 10.0, 1.0 / 60.0)
		got.append([target, speeds.keys(), took])
	print("cpu_screen_test: hit on a CPU %.2f s, on the person %.2f s (game time, from the Bite to quiet)" % [got[0][2], got[1][2]])
	# Session #36 (Ben's card "Normal speed (Recommended)", replacing "a CPU's moments at about half length"): a CPU's hit
	# on a CPU runs at full length, as on the person
	check("CPU moments: a CPU’s hit on a CPU runs at speed %s for %.2f s, on the person at %s for %.2f s (the same: %.2f)" % [str(got[0][1]), got[0][2], str(got[1][1]), got[1][2], got[0][2] / maxf(0.01, got[1][2])],
		got[0][1] == [1.0] and got[1][1] == [1.0] and got[0][2] > 0.0 and absf(got[0][2] / got[1][2] - 1.0) < 0.1)


## Stage 13e: a CPU's awakening (its first turn of round 2, motion on): the sequence plays at the CPU's speed, then its
## card stays up at least AWAKEN_HOLD_S once fully in before the CPU taps Continue, and the CPU's turn goes on after; a
## tap (speed-up) takes the card away at once; the person's own awakening card is never tapped by the CPU.
func _awaken_table(seat: int) -> void:
	TableScreen.fake_device = ""
	TableScreen.rules_over = {}   # abilities open in round 2, as built
	await screen([5, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.start_cpu_match([3])
	h.s.round_number = 2
	h.s.turn = seat
	h.s.turn_count = 4 + seat
	h.awaken_seen = -1
	h.awaken_state = ""
	h.animate = true
	h._refresh()
	views = []


func test_cpu_awaken_hold() -> void:
	await _awaken_table(0)
	var started: bool = h.awaken_state == "play" and h.cpu_turn()
	var dt := 1.0 / 60.0
	var to_in: float = await _until(func(): return h.awaken_state == "card" and h.awaken_card != null and is_instance_valid(h.awaken_card) and h.awaken_card.modulate.a >= 0.999, 10.0, dt)
	var held: float = await _until(func(): return h.awaken_state != "card", 10.0, dt)
	var hold: float = h.cpu_play.AWAKEN_HOLD_S
	var tc: int = h.s.turn_count
	# Stage 13e trim 1: the open step's BEFORE_S ran under the card, so it does not run again once the card has left
	var left: float = await _until(func(): return h.awaken_state == "done", 5.0, dt)
	var next_step: float = await _until(func(): return h.cpu_play.phase != "open", 5.0, dt)
	check("13e trim 1: the card gone (%.2f s), the CPU’s next step comes %.3f s after (no second pre-roll pause of %.2f s; at most 3 frames)" % [left, next_step, h.cpu_play.BEFORE_S],
		left >= 0.0 and next_step >= 0.0 and next_step <= 3.0 * dt)
	var on: float = await _until(func(): return h.s.turn_count != tc, 20.0)
	print("cpu_screen_test: CPU awakening: sequence and fade %.2f s, card fully in %.2f s (hold %.2f s), then the turn %.2f s" % [to_in, held, hold, on])
	check("13e CPU awakening: it played (%s), the card fully in after %.2f s, then held %.2f s (>= %.2f, under %.2f)" % [str(started), to_in, held, hold, hold + 0.5],
		started and to_in > 0.0 and held >= hold - 0.001 and held < hold + 0.5)
	check("13e CPU awakening: the CPU’s turn goes on after the card and ends (%.2f s), no pass page (%s)" % [on, str(views)], on > 0.0 and not views.has("handover"))
	# a tap (the person speeding the CPU up) takes the card away at once
	await _awaken_table(0)
	await _until(func(): return h.awaken_state == "card", 10.0, dt)
	h.cpu_play.tapped()
	var gone: float = await _until(func(): return h.awaken_state != "card", 1.0, dt)
	check("13e CPU awakening: a tap on the card takes it away at once (%.3f s, now %s)" % [gone, h.awaken_state], gone >= 0.0 and gone <= 2.0 * dt)
	# the person's own awakening: the CPU never taps it
	await _awaken_table(3)
	var own: float = await _until(func(): return h.awaken_state == "card", 10.0, dt)
	await _until(func(): return false, 4.0, dt)
	check("13e person’s awakening: the card waits for the person (%s after %.2f s and 4 s more; the CPU’s taps %d)" % [h.awaken_state, own, h.cpu_play.taps],
		own > 0.0 and h.awaken_state == "card" and not h.cpu_turn())
	TableScreen.rules_over = {"abilities_round": 1}


## The person's End turn stays dimmed on a CPU's turn after the roll's reveal, with motion on (the reveal faded the bottom
## button back to full light, undoing the CPU's dimming: seen in Stage 13b's still 1). The opacity is the product up
## the tree from the button to the screen.
func test_cpu_dim_after_reveal() -> void:
	TableScreen.rules_over = {}   # round 1 as built: roll and buy only, so the CPU's turn has no card
	await screen([5, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.start_cpu_match([3])
	h.animate = true
	h._refresh()
	var seen := {"rev": false}   # the roll's reveal ran (a lambda keeps its own copy of a local)
	await _until(func():
		seen.rev = seen.rev or not h.rev.is_empty()
		return seen.rev and h.rev.is_empty() and h.btn.has("pass") and h.cpu_turn(), 10.0, 1.0 / 60.0)
	var a := 1.0
	var n: Node = h.btn.get("pass", null)
	var shown_b: bool = n != null and is_instance_valid(n) and h.cpu_turn()
	while n != null and n != h:
		if n is CanvasItem:
			a *= (n as CanvasItem).modulate.a
		n = n.get_parent()
	var shines: Array = h.btn.get("pass").find_children("*", "Control", true, false).filter(func(c): return c.has_meta("kit_shine") and c.is_visible_in_tree()) if shown_b else []
	check("CPU dim: no shine crosses the CPU-locked End turn’s gold frame (%d shown)" % shines.size(), shown_b and shines.is_empty())
	check("CPU dim: End turn on the CPU’s turn after its roll’s reveal, motion on, is at %.2f of full light (the dim is %.2f; on screen: %s, the reveal ran: %s)" % [a, h.CARD_UNDER_DIM, str(shown_b), str(seen.rev)],
		shown_b and seen.rev and absf(a - h.CARD_UNDER_DIM) < 0.02)
	TableScreen.rules_over = {"abilities_round": 1}


## Stage 13b, fourth session (found by clip=match): the person taps End turn in the 0.15 s after their roll's reveal let
## the table go (rev still set, its tween freed with the page); the next CPU's roll has no scoring dice (3, 2, 3: it
## falls), so no pop ends its reveal. Before the fix holding stayed on and the CPU's turn waited for ever.
func test_stale_reveal() -> void:
	TableScreen.rules_over = {}   # round 1 as built: roll and buy only
	await screen([5, 4, 1, 3, 2, 3], 1, false, ["wrath", "lust", "gluttony", "envy"])
	h.start_cpu_match([0])
	h.animate = true
	h._refresh()
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	var let_go: float = await _until(func(): return not h.holding and not h.rev.is_empty(), 5.0, 1.0 / 60.0)
	var stale: bool = not h.rev.is_empty()
	tap("pass")
	var moved: float = await _until(func(): return h.s.turn == 2 or (h.s.turn == 1 and h.s.phase == Rules.OVER), 20.0)
	check("Stale reveal: End turn tapped while the person’s reveal was ending (let go at %.2f s, rev still set: %s); the CPU’s falling roll with no scoring dice still ends its turn (%.2f s; holding %s)" % [let_go, str(stale), moved, str(h.holding)],
		let_go >= 0.0 and stale and moved > 0.0)
	TableScreen.rules_over = {"abilities_round": 1}


## Stage 13d: a match with CPU seats saves (after a turn, on the background save, on Return to main menu) and Continue
## puts it back as it was: each seat's kind, no pass page into a CPU's turn or with one person, the CPU's turn picked up
## where it stood. The tests' own save file; MatchSave.path is put back after each.
## Each file built on this one (cpu_beat_test, cpu_shows_test) has its own save: run_all.sh runs them side by side.
var SAVE_AT: String = "user://%s_match.json" % (get_script() as Script).resource_path.get_file().get_basename()


func _save_on() -> String:
	var was: String = MatchSave.path
	MatchSave.path = SAVE_AT
	MatchSave.clear()
	h.saves = true
	return was


## Return to main menu (the save), then Continue (as Play's Saved match does), stepping a frame between.
func _save_and_continue() -> Dictionary:
	h.return_to_main()
	var out := {"saved": MatchSave.exists(), "menu": h.main_menu.visible, "cpu_seats_after": h.cpu_seats.duplicate()}
	await _until(func(): return false, 0.1)
	views = []
	out["continued"] = h.continue_match()
	out["view"] = h.view
	out["kinds"] = h.s.seats.map(func(q): return q.cpu)
	return out


## The roll entries of a seat on this turn in the log.
func _rolls_of(seat: int, round_n: int) -> int:
	var name: String = h.seat_name(seat)
	return h.log.entries.filter(func(e): return str(e.get("who", "")).begins_with(name) and int(e.get("round", -1)) == round_n and str(e.get("text", "")).begins_with(MatchLog.ROLLED)).size()


## One person, three CPUs: saved after the person's turn and by the background save; Return to main menu saves with no
## confirm, the table under the menu has no CPU seats; Continue on the person's rolled turn has no pass page and puts
## every seat's kind back; End turn then plays the CPUs' turns.
func test_save_person_turn() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [100, 100, 100, 100], 0, [4, 4, 1])
	var was := _save_on()
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.save_now()
	var bg: bool = MatchSave.exists()
	MatchSave.clear()
	var o: Dictionary = await _save_and_continue()
	check("13d save, person’s turn: the background save writes a CPU match (%s); Return saves with no confirm (%s, menu %s, confirm %s), the table under it has no CPU seats (%s)" % [str(bg), str(o.saved), str(o.menu), str(h.confirm_card.visible), str(o.cpu_seats_after)],
		bg and o.saved and o.menu and o.cpu_seats_after.is_empty())
	check("13d save, person’s turn: Continue (%s) opens the turn with no pass page (view %s, views %s), kinds %s, cpu_seats %s, lone human %d, End turn live (%s)" % [str(o.continued), o.view, str(views), str(o.kinds), str(h.cpu_seats), h.lone_human(), str(can_tap("pass"))],
		o.continued and o.view == "turn" and o.kinds == [false, true, true, true] and h.cpu_seats == [1, 2, 3] and h.lone_human() == 0 and can_tap("pass"))
	tap("pass")
	var took: float = await _until(func(): return h.s.turn == 0, 30.0)
	check("13d save, person’s turn: after End turn the three CPUs played their turns (%.2f s, views %s, CPU turns %d)" % [took, str(views), h.cpu_play.turns],
		took >= 0.0 and not views.has("handover") and h.cpu_play.turns >= 3)
	MatchSave.clear()
	MatchSave.path = was


## Saved on a CPU's turn before its roll, and again after it rolled: Continue plays that turn with no pass page, from
## where it stood (one roll for the seat that turn, never two).
func test_save_cpu_turn() -> void:
	for when in ["open", "rolled"]:
		await _cpu_table(["wrath", "pride", "gluttony", "envy"], [100, 100, 100, 100], 0, [4, 4, 1])
		var was := _save_on()
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")
		if when == "rolled":
			await _until(func(): return h.s.turn == 1 and h.s.phase == Rules.GAMBIT and not h.moment_busy(), 10.0)
		var phase_then: String = h.s.phase
		var round_n: int = h.s.round_number
		var o: Dictionary = await _save_and_continue()
		var cp_phase: String = h.cpu_play.phase
		var took: float = await _until(func(): return h.s.turn == 2, 15.0)
		check("13d save, CPU turn %s (phase %s): Continue (%s) opened it with no pass page (view %s, views %s), the CPU picked up at ‘%s’, the turn ended (%.2f s), Player 2 rolled %d time(s)" % [when, phase_then, str(o.continued), o.view, str(views), cp_phase, took, _rolls_of(1, round_n)],
			o.saved and o.continued and o.view == "turn" and not views.has("handover") and took >= 0.0 and _rolls_of(1, round_n) == 1
			and phase_then == (Rules.FATE if when == "open" else Rules.GAMBIT))
		MatchSave.clear()
		MatchSave.path = was


## Saved during the Spark beat, and with the person's Spark armed in it: Continue comes back to the beat (the person's
## choice is open again, nothing armed), the CPU's roll is not made again, and the beat then times out and the turn ends.
func test_save_beat() -> void:
	for armed in [false, true]:
		await _beat_table([6, 4, 1], armed)
		var was := _save_on()
		await _until(func(): return h.spark_beat, 6.0)
		if armed:
			await finger(centre("spark_out"))
		var armed_then: bool = not h.act.is_empty()
		var round_n: int = h.s.round_number
		var o: Dictionary = await _save_and_continue()
		var act_after: bool = h.act.is_empty()
		var back: float = await _until(func(): return h.spark_beat, 3.0, 1.0 / 60.0)
		var hint: String = h.title.text
		var took: float = await _until(func(): return h.s.turn == 1, 10.0)
		check("13d save, beat%s (armed then %s): Continue (%s, view %s) has nothing armed (%s), the beat back after %.2f s (‘%s’), Pride rolled once (%d), the turn ended (%.2f s)" % [" with Spark armed" if armed else "", str(armed_then), str(o.continued), o.view, str(act_after), back, hint, _rolls_of(0, round_n), took],
			o.saved and o.continued and o.view == "turn" and armed_then == armed and act_after and back >= 0.0 and hint == "Spark Pride’s 6, or Go on." and _rolls_of(0, round_n) == 1 and took >= 0.0)
		MatchSave.clear()
		MatchSave.path = was
	TableScreen.fake_device = ""


## Saved while the person must answer the CPU's Strike: Continue brings the choice card back for them, the CPU waits, and
## their real tap on Lose 50 answers it.
func test_save_choice() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], 3, [4, 4, 1])
	var was := _save_on()
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	await _until(func(): return h.person_choosing(), 10.0)
	var o: Dictionary = await _save_and_continue()
	var choosing: bool = h.person_choosing()
	await _until(func(): return false, 2.0)
	check("13d save, the person’s answer owed: Continue (%s, view %s) brings the choice card back (%s, Lose tappable %s), the CPU waits 2 s (turn %d, phase %s)" % [str(o.continued), o.view, str(choosing), str(can_tap("choose_points")), h.s.turn, h.cpu_play.phase],
		o.saved and o.continued and o.view == "turn" and choosing and can_tap("choose_points") and h.s.turn == 0 and h.cpu_play.phase == "wait_choice")
	await finger(centre("choose_points"))
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("13d save, the person’s answer owed: their tap on Lose 50 answered it (points %d) and the CPU’s turn ended (%.2f s)" % [h.s.seats[3].points, took],
		took >= 0.0 and h.s.seats[3].points == 350)
	MatchSave.clear()
	MatchSave.path = was


## Two people (seats 1 and 3) and two CPUs: saved on Player 3's turn (after a CPU's, opened from their pass page: #98);
## Continue keeps the kinds and shows Player 3's pass page (the pass page is between two people); the seat names stay.
func test_save_two_people() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [100, 100, 100, 100], 0, [4, 4, 1])
	h.start_cpu_match([0, 2])
	h.s.round_number = 3
	h.s.turn_count = 8
	var was := _save_on()
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("pass")
	await _until(func(): return h.s.turn == 2 and h.view == "handover", 15.0)
	check("#98 save, two people: Player 3’s pass page after the CPU’s turn", pass_to(3))
	tap("ready")
	await _until(func(): return h.view == "turn" and not h.moment_busy(), 15.0)
	var o: Dictionary = await _save_and_continue()
	check("13d save, two people: Continue (%s) on Player 3’s turn shows their pass page (view %s), kinds %s, no lone human (%d)" % [str(o.continued), o.view, str(o.kinds), h.lone_human()],
		o.saved and o.continued and o.view == "handover" and o.kinds == [false, true, false, true] and h.lone_human() == -1)
	MatchSave.clear()
	MatchSave.path = was


## A file of save version 3 (before seat kinds were in every file) is ignored: no Continue, nothing changed.
func test_save_old_version() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [100, 100, 100, 100], 0, [4, 4, 1])
	var was := _save_on()
	h.save_now()
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_AT))
	d["save_version"] = 3
	for p in d.state.seats:
		p.erase("cpu")
	d.state.erase("cpu_hits")
	MatchSave.write_at(SAVE_AT, d)
	var s_then = h.s
	check("13d save, version 3: the file is ignored (can continue: %s, continue_match: %s), the match on the table unchanged (%s); MatchSave.SAVE_VERSION %d" % [str(h.can_continue()), str(h.continue_match()), str(h.s == s_then), MatchSave.SAVE_VERSION],
		not h.can_continue() and not h.continue_match() and h.s == s_then and MatchSave.SAVE_VERSION == 6)
	MatchSave.clear()
	MatchSave.path = was


## One whole 1-person, 3-CPU match: the test plays the person with game/cpu.gd through the screen's handlers (taps on
## Roll, Settle and End turn); the CPUs play themselves. It ends with a winner, every move in the log, and a CPU turn's
## game time is kept for the evidence table.
func test_whole_match() -> void:
	await screen(null, 7, false, ["wrath", "lust", "gluttony", "envy"])
	TableScreen.rules_over = {}
	h.start_cpu_match([0])
	views = []
	var times: Array = []   # game seconds per CPU turn
	var t0 := 0.0
	var clock := 0.0
	var cpu_was := false
	var guard := 0
	while h.s.phase != Rules.OVER and guard < 400:
		guard += 1
		if h.cpu_turn():
			var seat: int = h.s.turn
			var tc: int = h.s.turn_count
			var took: float = await _until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER or h.person_choosing(), 60.0)
			if h.person_choosing():
				var t: int = int(h.act.args.target)
				tap("choose_points" if Cpu.choice(h.s, t, h.act.key, Cpu.bot()) == "points" else "choose_die")
				var more: float = await _until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER, 60.0)
				took += maxf(0.0, more)
			times.append(took)
		else:
			await _person_turn()
	check("Whole match: ended (round %d, %d moves in the log), winner Player %d, or a draw %s; no pass page (views %s)" % [h.s.round_number, h.log.entries.size(), h.s.winner + 1, str(h.s.draw), str(views)],
		h.s.phase == Rules.OVER and (h.s.winner >= 0 or not h.s.draw.is_empty()) and not views.has("handover"))
	var avg: float = times.reduce(func(a, b): return a + b, 0.0) / maxf(1.0, times.size())
	print("cpu_screen_test: CPU turns %d, average %.2f s of game time, longest %.2f s" % [times.size(), avg, times.max() if not times.is_empty() else 0.0])
	check("Whole match: every CPU turn ended (%d turns, average %.2f s)" % [times.size(), avg], times.size() > 10 and not times.has(-1.0))
	# a roll's own entry starts with "rolled" (an Aura's line says "rolled twice" in the middle)
	var rolls: int = h.log.entries.filter(func(e): return str(e.text).begins_with("rolled ")).size()
	check("Whole match: every turn’s roll is in the log (%d rolls, %d turns)" % [rolls, h.s.turn_count + 1], rolls == h.s.turn_count + 1)
	TableScreen.rules_over = {"abilities_round": 1}


## The person's turn played by game/cpu.gd through the screen: Roll, Lust's swap or Settle, the ability, the buy, End turn.
func _person_turn() -> void:
	var s = h.s
	var me: int = s.turn
	var pre: Array = h.cpu_play._plan(func(b): Cpu.before_roll(s, b))
	if not pre.is_empty():
		h._on_ability(pre[0], me)
	tap("roll")
	await _until(func(): return not h.moment_busy(), 10.0)
	if s.phase == Rules.SWAP:
		var w: Array = h.cpu_play._plan(func(b): Cpu.whisper(s, b))
		if w.is_empty():
			tap("settle")
		else:
			h._on_ability("whisper", me)
			h._on_target(int(w[1].target))
	if s.phase == Rules.OVER:
		return
	var g: Array = h.cpu_play._plan(func(b): Cpu.gambit(s, b))
	if not g.is_empty():
		h._on_ability(g[0], me)
		if g[0] == "grasp" and not h.act.get("args", {}).has("key"):
			h._on_grasp_key(str(g[1].key))
		if not h.act.is_empty():
			if g[1].has("target"):
				h._on_target(int(g[1].target))
			else:
				h._on_confirm()
		await _until(func(): return h.act.is_empty() and not h.moment_busy(), 10.0)   # a CPU struck answers on its card first
	if Cpu.wants_buy(s, Cpu.bot()):
		h._on_buy()
	tap("pass")


# ---- Stage 13c, step 1: the fixes from the 13b review, on each phone at its own pixels (3 a point: the iPhone 1179 x
# 2556, the Max 1320 x 2868; the Max lays out at 3.36 px a layout point, where 13b's third rival die wrapped)

const PHONES := ["iphone", "iphone_max"]


## A 1-person CPU table drawn at the phone's own pixels, round 3, the first seat's turn; rivals show [4, 2, 1].
func _phone_table(dev: String, humans: Array, sins: Array, points: Array, faces = null) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	await screen(faces if faces != null else [4, 4, 1], 1, false, sins, int(d.h * 3.0), int(d.w * 3.0))
	h.start_cpu_match(humans)
	for i in 4:
		h.s.seats[i].points = points[i]
	h.s.round_number = 3
	h.s.turn_count = 8
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	await process_frame
	views = []


## Every rival die on screen now (seat, rect).
func _rival_dice() -> Array:
	var out := []
	for i in 4:
		if i < h.panels.size() and h.panels[i] is Dictionary and h.panels[i].get("roll") != null and is_instance_valid(h.panels[i].roll):
			for d in h.panels[i].roll.get_children():
				if d.is_visible_in_tree() and (d.has_meta("face") or d.has_meta("waiting")):
					out.append([i, d.get_global_rect()])
	return out


## Ben's card after 13b, "Fix first in 13c (Recommended)": the Max's rival dice in one row inside the tray, as on the
## iPhone, at 3 dice and at the most a row shows (9 dice: 2 and "+7"). Each die inside its tray's rect (the row's holder,
## the tray as laid out) and its seat's framed panel, all on one line.
func test_tray_one_row() -> void:
	for dev in PHONES:
		for k in [3, 9]:
			await _phone_table(dev, [3], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
			h.s.seats[1].last_roll = [6, 5, 4, 3, 2, 1, 6, 5, 4].slice(0, k)
			h._refresh()
			await process_frame
			var row: Control = h.panels[1].roll
			var tray: Rect2 = row.get_parent().get_global_rect().grow(0.5)
			var panel: Rect2 = Rect2()
			for n in h.view_root.find_children("*", "Panel", true, false):
				if n.has_meta("seat_panel") and int(n.get_meta("seat_panel")) == 1:
					panel = n.get_global_rect()
			var dice: Array = row.get_children().filter(func(c): return c.has_meta("face"))
			var more: Array = row.get_children().filter(func(c): return c.has_meta("more"))
			var inside := true
			var one_line := true
			for d in dice + more:
				var r: Rect2 = d.get_global_rect()
				inside = inside and tray.encloses(r) and panel.encloses(r)
				one_line = one_line and absf(r.get_center().y - dice[0].get_global_rect().get_center().y) < 1.0
			var want: int = 3 if k == 3 else h.rival_places(k, h.lay.cols[1].dice.size.x)   # 0.38.0c: beside the "N dice" tag
			check("13c tray %s, %d dice: %d dice%s in one row inside the tray %s and the panel (in: %s, one line: %s)" % [dev, k, dice.size(), (" and " + more[0].get_meta("label").text) if not more.is_empty() else "", str(tray), str(inside), str(one_line)],
				dice.size() == want and inside and one_line and (k == 3) == more.is_empty())
	TableScreen.fake_device = ""


## The person's choosing chip ("You choose", in their strip; "You are choosing" before 0.38.0b) and the person's "Your turn" ribbon clear every die
## of every seat row, on both phones (13b's still 4: the chip sat on P4's wrapped third die on the Max).
func test_chip_clear() -> void:
	for dev in PHONES:
		await _phone_table(dev, [3], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
		await _until(func(): return h.person_choosing(), 10.0)
		await process_frame
		var chip: Control = h.panels[3].strip
		var cr: Rect2 = chip.get_global_rect()
		var hits := _rival_dice().filter(func(e): return e[1].intersects(cr))
		check("13c chip %s: ‘%s’ (%s) overlaps no die (%d dice, %d hit)" % [dev, seat_text(3).replace("\n", " "), str(cr), _rival_dice().size(), hits.size()],
			h.person_choosing() and seat_text(3).replace("\n", " ").contains("You choose") and _rival_dice().size() >= 6 and hits.is_empty())
		# the person's own turn: the Your turn ribbon under their panel
		await _phone_table(dev, [0], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
		var rb: Array = h.view_root.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("ribbon") and n.has_meta("label") and n.is_visible_in_tree())
		var rr: Rect2 = rb[0].get_global_rect() if rb.size() == 1 else Rect2()
		var rhits := _rival_dice().filter(func(e): return e[1].intersects(rr))
		check("13c ribbon %s: ‘Your turn’ (%s) overlaps no die (%d dice)" % [dev, str(rr), _rival_dice().size()],
			rb.size() == 1 and _rival_dice().size() >= 9 and rhits.is_empty())
	TableScreen.fake_device = ""


## Ben's card after 13b, "One line (Recommended)": the words under a CPU's portrait on its turn are one line on both
## phones for every Sin (Gluttony the longest). Garamond 16 is the floor for a sentence, and "<Sin> is playing" is 88.6
## to 118.2 pt in an 84.25 pt strip, so the words are the Sin's name (open question 1 of handoff_stage_13c.md).
func test_cpu_words_one_line() -> void:
	for dev in PHONES:
		for sn in ["gluttony", "wrath", "greed", "lust", "envy", "pride", "sloth"]:
			var sins: Array = [sn] + ["pride", "gluttony", "envy", "sloth"].filter(func(x): return x != sn).slice(0, 3)
			await _phone_table(dev, [3], sins, [300, 200, 200, 400])
			var l = h.panels[0].strip.get_meta("label") if h.panels[0].strip.has_meta("label") else null
			var lines: int = l.get_line_count() if l != null else 0
			var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x / h.pt_k if l != null else 0.0
			check("13c words %s %s: ‘%s’ on %d line(s), %.1f pt in a %.1f pt strip, Garamond %.1f" % [dev, sn, l.text if l != null else "", lines, w, h.lay.cols[0].strip.size.x, l.get_theme_font_size("font_size") / h.pt_k if l != null else 0.0],
				l != null and h.cpu_turn() and l.text == h.sin_name(0) and lines == 1 and w <= h.lay.cols[0].strip.size.x and l.get_theme_font_size("font_size") / h.pt_k >= 16.0 - 0.01)
	TableScreen.fake_device = ""


## Ben's card after 13b, "Say you (Recommended)": with one person the win screen's standings row is "YOU · <SIN>" and its
## footer says "you" where it names them; with two people, seat names as before.
func test_win_you() -> void:
	for people in [[3], [2, 3]]:
		await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], 0)
		h.start_cpu_match(people)
		h.s.seats[3].points = 1100
		h.s.winner = 3
		h.s.phase = Rules.OVER
		h._refresh()
		await process_frame
		var rows: Array = []
		for n in h.view_root.find_children("*", "HBoxContainer", true, false):
			if n.has_meta("win_row"):
				rows.append(" ".join(_seen(n)))
		var st := [{"took": 0, "falls": 1}, {"took": 10, "falls": 0}, {"took": 0, "falls": 0}, {"took": 40, "falls": 1}]
		var foot: String = h.win_foot(st)
		if people.size() == 1:
			check("13c win, one person: the row says YOU · ENVY (%s); the footer says you (%s)" % [str(rows), foot],
				rows.any(func(r): return r.begins_with("YOU · ENVY")) and not rows.any(func(r): return r.begins_with("P4"))
				and foot == "Most taken from others: you. Sent to Purgatory most: Player 1 and you.")
		else:
			check("13c win, two people: the row keeps P4 · ENVY (%s); the footer seat names (%s)" % [str(rows), foot],
				rows.any(func(r): return r.begins_with("P4 · ENVY")) and foot == "Most taken from others: Player 4. Sent to Purgatory most: Player 1 and Player 4.")


## Chat's call after 13b: "Last match" never breaks across two lines in the confirm (a non-breaking space in LEAVE).
## Stage 13d: Return to main menu on a CPU match saves with no confirm now, so the Restart confirm (the same LEAVE) is read.
func test_last_match_nbsp() -> void:
	for dev in PHONES:
		await _phone_table(dev, [0], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
		h._ask_restart()
		await process_frame
		var tl: Label = h.confirm_text
		var txt: String = tl.text
		check("13c confirm %s: ‘Last\\u00a0match’ in the words (%s), %d lines" % [dev, str(txt.contains("LAST MATCH")), tl.get_line_count()],
			h.confirm_card.visible and txt.contains("LAST MATCH") and not txt.contains("LAST MATCH"))
	TableScreen.fake_device = ""


# ---- Stage 13c, step 2: a CPU Wrath's Spark of Rage out of turn

## A CPU Wrath (Player 2) Sparks another CPU's roll (Player 1, Pride, the leader, rolls a 6) in that turn's spark step:
## once, through the screen (its log line), its moment at CPU_MOMENT_SPEED (1 since session #36, Ben's card "Normal speed
## (Recommended)"; 2 before), and the turn goes on.
func test_cpu_spark_on_cpu() -> void:
	await _cpu_table(["pride", "wrath", "gluttony", "envy"], [400, 200, 200, 200], 3, [6, 4, 1])
	h.animate = true   # the moments play (off by default in the tests)
	h._refresh()
	var speeds := {}
	var seen := {"line": "", "spark_line": -1}
	var took: float = await _until(func():
		if h.cpu_play.cpu_sparks > 0 and seen.line == "":
			seen.line = h.title.text
		if h.cpu_play.cpu_sparks > 0 and h.cpu_play.phase == "ability":
			for tw in h.skip_tweens:   # the Spark's moment: between the Spark and the CPU's next step
				if tw != null and tw.is_valid():
					speeds[float(tw.get_meta("speed", 1.0))] = true
		return h.s.turn == 1, 12.0)
	var lines: Array = _log_lines().filter(func(l): return l.contains("Spark of Rage"))
	check("CPU Spark on a CPU: Player 2 (a CPU Wrath) Sparked Player 1’s roll once (%d, log %s), the turn ended in %.2f s" % [h.cpu_play.cpu_sparks, str(lines), took],
		h.cpu_play.cpu_sparks == 1 and lines.size() == 1 and lines[0].begins_with("Player 2") and took > 0.0)
	check("CPU Spark on a CPU: its moment ran at the CPU’s speed %s; the hint said ‘%s’" % [str(speeds.keys()), seen.line],
		speeds.keys() == [1.0] and seen.line.contains("Player 2") and seen.line.contains("Player 1"))   # session #36: normal speed
	check("13d CPU Spark on a CPU: the line reads ‘Player 2 rerolled Player 1’s 6 and it came up N.’ (%s)" % seen.line,
		seen.line.begins_with("Player 2 rerolled Player 1’s 6 and it came up ") and seen.line.ends_with(".") and not seen.line.contains("was rerolled"))
	check("CPU Spark on a CPU: the cap is not noted for a CPU target (cpu_hits %s)" % str(h.s.cpu_hits), not h.s.cpu_hits.has(0))


## The person's turn (Player 1, Envy, the leader) rolls a 6; a CPU Wrath (Player 2) Sparks it once, after the roll has
## landed, at full length (speed 1); the result line names the CPU and says "your" for the person; the cap notes the hit.
func _spark_on_person(hits: Array) -> Dictionary:
	await _cpu_table(["envy", "wrath", "gluttony", "pride"], [400, 200, 200, 200], 0, [6, 4, 1])
	h.s.cpu_hits = hits.duplicate()
	h.animate = true   # the moments play (off by default in the tests)
	h._refresh()
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	var out := {"line": "", "speeds": {}, "busy_at_fire": false}
	await _until(func():
		if h.cpu_play.cpu_sparks > 0 and out.line == "":
			out.line = h.title.text
		return out.line != "", 4.0)
	await _until(func():
		for tw in h.skip_tweens:
			if tw != null and tw.is_valid():
				out.speeds[float(tw.get_meta("speed", 1.0))] = true
		return not h.moment_busy() and not h.moment_playing(), 10.0)
	out["sparks"] = h.cpu_play.cpu_sparks
	out["log"] = _log_lines().filter(func(l): return l.contains("Spark of Rage"))
	out["decided"] = h.cpu_play.sparked_turn == h.s.turn_count
	out["pass"] = can_tap("pass")
	return out


func test_cpu_spark_on_person() -> void:
	var o: Dictionary = await _spark_on_person([])
	check("CPU Spark on you: Player 2 (a CPU Wrath) Sparked the person’s 6 once on their own turn (%d, log %s)" % [o.sparks, str(o.log)],
		o.sparks == 1 and o.log.size() == 1 and o.log[0].begins_with("Player 2"))
	check("CPU Spark on you: its moment at full length (speeds %s)" % str(o.speeds.keys()), o.speeds.keys() == [1.0])
	check("CPU Spark on you: the result line names the CPU and says you (%s)" % o.line,
		o.line.contains("Player 2") and (o.line.contains("you") or o.line.contains("Your")) and not o.line.contains("Player 1"))
	check("13d CPU Spark on you: the line reads ‘Player 2 rerolled your 6 and it came up N.’ (%s)" % o.line,
		o.line.begins_with("Player 2 rerolled your 6 and it came up ") and o.line.ends_with(".") and not o.line.contains("was rerolled"))
	check("CPU Spark on you: the cap noted the person as hit (cpu_hits %s); End turn is live after it (%s)" % [str(h.s.cpu_hits), str(o.pass)],
		h.s.cpu_hits == [0] and o.pass)


## The person has had their CPU hit this round already: the CPU Wrath does not Spark them (Cpu.capped).
func test_cpu_spark_capped() -> void:
	var o: Dictionary = await _spark_on_person([0])
	check("CPU Spark capped: a person already hit this round is not Sparked (sparks %d, log %s), decided once (%s)" % [o.sparks, str(o.log), str(o.decided)],
		o.sparks == 0 and o.log.is_empty() and o.decided)


## Stage 13c (Ben's card, 2026-12-13): a practice rival's label under its portrait is the Sin's name alone.
func test_practice_rival_words() -> void:
	await screen([4, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	var words := []
	for sin_i in 3:
		words.append(h.cpu_words(sin_i))
	check("Practice rival label: the CPU’s words are the Sin’s name alone (%s)" % str(words),
		words == ["Wrath", "Pride", "Gluttony"])
	var src: String = FileAccess.get_file_as_string("res://ui/practice.gd")
	check("Practice rival label: practice.gd’s turn_words gives a rival the CPU’s words (Sin name alone), not ‘<Sin> is playing’",
		src.contains('return "Your turn" if i == ME else t.cpu_words(i)') and not src.contains("%s is playing"))


# ---- Stage 13c, step 3: the Spark beat for the person's Wrath on a CPU's turn

## The person (Player 4, Wrath) at a CPU table; Player 1 (Pride, a CPU) rolls faces; the other rolls hold no 5 or 6 (so
## the person's Spark names Player 1's die), or Player 2's holds a 6 (so it only arms).
func _beat_table(faces: Array, second_six := false) -> void:
	# the iPhone at twice its points (786 x 1704): the whole screen inside the 1080 x 1920 test window, so a pushed tap on
	# the bottom button's place reaches it (as table_review_test's test_roll_reveal)
	TableScreen.fake_device = "iphone"
	await screen(faces, 1, false, ["pride", "gluttony", "envy", "wrath"], 1704, 786)
	h.start_cpu_match([3])
	for i in 4:
		h.s.seats[i].points = 200
	h.s.round_number = 3
	h.s.turn_count = 8
	views = []
	h.s.seats[1].last_roll = [6, 2, 1] if second_six else [4, 2, 1]
	h.s.seats[2].last_roll = [4, 2, 1]
	h._refresh()


func test_beat_times_out() -> void:
	await _beat_table([6, 4, 1])
	var up: float = await _until(func(): return h.spark_beat, 6.0, 1.0 / 60.0)
	var go: bool = can_tap("go_on")
	var steps_then: int = h.cpu_play.steps
	var spark_lit: bool = can_tap("spark_out") and str(h.btn["spark_out"].get_meta("words", "")).begins_with("Spark the ")
	var end_dim: bool = not can_tap("pass")
	var during: String = h.title.text
	var held: float = await _until(func(): return not h.spark_beat, 5.0, 1.0 / 60.0)
	var after: String = h.title.text
	check("13d beat hint, timed out: ‘%s’ during the beat, ‘%s’ after it" % [during, after],
		during == "Spark Pride’s 6, or Go on." and after != during and not after.contains("Go on"))
	check("Beat: it came up after the CPU’s roll (%.2f s) with Go on live (%s), the person’s Spark named (%s), End turn not live (%s)" % [up, str(go), str(spark_lit), str(end_dim)],
		up >= 0.0 and go and spark_lit and end_dim)
	check("Beat: it held the CPU %.2f s (2 s) with no CPU step in it (steps %d to %d at the end)" % [held, steps_then, h.cpu_play.steps],
		absf(held - 2.0) < 0.05 and h.cpu_play.beats == 1)
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("Beat: Go on gone after it (%s), the CPU’s turn went on to its end (%.2f s), no Spark fired (%s)" % [str(can_tap("go_on")), took, str(_log_lines().filter(func(l): return l.contains("Spark")))],
		not h.spark_beat and took >= 0.0 and not _log_lines().any(func(l): return l.contains("Spark of Rage")))


## Session #32: the beat holds 2 s of the game's clock on a slow machine too (every frame 100 ms of real time; the 0.38.0
## TestFlight run read 1.95 s on GitHub's runner, a frame's real time leaking into the game's clock).
func test_beat_slow_frames() -> void:
	frame_ms = 100
	await _beat_table([6, 4, 1])
	await _until(func(): return h.spark_beat, 6.0, 1.0 / 60.0)
	var held: float = await _until(func(): return not h.spark_beat, 5.0, 1.0 / 60.0)
	frame_ms = 0
	check("Beat on a slow machine (100 ms a frame): it held the CPU %.2f s of the game’s clock (2 s)" % held, absf(held - 2.0) < 0.05)


## Go on, a real tap: the beat ends at once and the CPU goes on. A real tap elsewhere first (the hint bar) is taken and
## does not end it.
func test_beat_go_on() -> void:
	await _beat_table([6, 4, 1])
	await _until(func(): return h.spark_beat, 6.0)
	var taps0: int = h.cpu_play.taps
	await finger(h.title.get_global_rect().get_center())
	await _until(func(): return false, 0.3)
	var still_on: bool = h.spark_beat
	check("Beat: a real tap on the hint bar was taken (taps %d to %d) and did not end the beat (%s)" % [taps0, h.cpu_play.taps, str(still_on)],
		h.cpu_play.taps == taps0 + 1 and still_on)
	var steps_then: int = h.cpu_play.steps
	await finger(centre("go_on"))
	await _until(func(): return false, 1.0 / 60.0)
	var ended: bool = not h.spark_beat
	check("13d beat hint, Go on: cleared when Go on ended the beat (‘%s’)" % h.title.text,
		ended and not h.title.text.contains("Go on"))
	var moved: float = await _until(func(): return h.cpu_play.steps != steps_then or h.cpu_play.said_buy == h.s.turn_count or h.s.turn != 0, 3.0)   # #117: a buy is announced first
	check("Beat: a real tap on Go on ended it at once (%s) and the CPU went on (%.2f s)" % [str(ended), moved],
		ended and moved >= 0.0 and moved <= 1.0 + 3.0 / 60.0)   # #101: its usual 1.0 s; the tap above no longer drops the pauses


## Arming the person's Spark in the beat (a second roll open to it, so the button arms): the beat ends, the CPU waits
## while it is armed, and a real tap on the CPU's window aims it; the CPU then goes on.
func test_beat_arm() -> void:
	await _beat_table([6, 4, 1], true)
	await _until(func(): return h.spark_beat, 6.0)
	await finger(centre("spark_out"))
	var armed: bool = not h.act.is_empty() and int(h.act.by) == 3
	check("13d beat hint, Spark armed: the beat’s line gone, the armed Spark’s own line instead (‘%s’)" % h.title.text,
		armed and not h.title.text.contains("Go on") and h.title.text == "Tap a window with a 5 or 6.")
	var steps_then: int = h.cpu_play.steps
	await _until(func(): return false, 3.0)
	check("Beat: arming Spark in it ended the beat (%s) and the CPU waited 3 s while armed (%s, steps %d to %d)" % [str(not h.spark_beat), str(armed), steps_then, h.cpu_play.steps],
		armed and not h.spark_beat and h.cpu_play.steps == steps_then and h.s.turn == 0)
	var aim := "pick0" if can_tap("pick0") else "target0"
	var aim_ok: bool = can_tap(aim)
	if aim_ok:
		await finger(centre(aim))
	check("Beat: a real tap on %s aimed the Spark at the CPU (%s)" % [aim, str(_log_lines().filter(func(l): return l.contains("Spark of Rage")))],
		aim_ok and h.act.is_empty() and _log_lines().any(func(l): return l.contains("Spark of Rage")))
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("Beat: after the aimed Spark the CPU’s turn went on to its end (%.2f s), the beat not shown again (%d)" % [took, h.cpu_play.beats],
		took >= 0.0 and h.cpu_play.beats == 1)


## A tap before the CPU's roll: the beat still comes and still lasts 2 s.
func test_beat_after_tap() -> void:
	await _beat_table([6, 4, 1])
	await _until(func(): return false, 0.1)
	await finger(h.title.get_global_rect().get_center())
	var taken: int = h.cpu_play.taps
	await _until(func(): return h.spark_beat, 6.0, 1.0 / 60.0)
	var held: float = await _until(func(): return not h.spark_beat, 5.0, 1.0 / 60.0)
	check("Beat after a tap: the tap was taken (%d) and the beat still held %.2f s" % [taken, held],
		taken == 1 and absf(held - 2.0) < 0.05 and h.cpu_play.beats == 1)


## No beat: the CPU's roll has no 5 or 6 Spark could take; nor when the person has used Spark this turn already.
func test_no_beat() -> void:
	await _beat_table([4, 4, 1])
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("No beat: a roll with no 5 or 6 holds no beat (beats %d), the turn ended in %.2f s" % [h.cpu_play.beats, took],
		h.cpu_play.beats == 0 and took >= 0.0)
	TableScreen.rules_over = {}   # round 1 as built: no abilities, so the person cannot spend Spark
	await _beat_table([6, 4, 1])
	h.s.round_number = 1
	h._refresh()
	var why: String = Rules.block(h.s, "spark", {"by": 3})
	took = await _until(func(): return h.s.turn == 1, 10.0)
	TableScreen.rules_over = {"abilities_round": 1}
	check("No beat: a 6 the person cannot Spark (round 1: ‘%s’) holds none (beats %d, %.2f s)" % [why, h.cpu_play.beats, took],
		why != "" and h.cpu_play.beats == 0 and took >= 0.0)
	TableScreen.fake_device = ""


## Go on is 44 points or more each way on both phones, at each phone's own pixels.
func test_go_on_size() -> void:
	for dev in PHONES:
		await _phone_table(dev, [3], ["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1])
		await _until(func(): return h.spark_beat, 6.0)
		var ok: bool = can_tap("go_on")
		var sz: Vector2 = h.btn["go_on"].size if ok else Vector2.ZERO
		check("Go on on %s: live (%s), %.1f x %.1f pt (44 or more each way)" % [dev, str(ok), sz.x / h.pt(1), sz.y / h.pt(1)],
			ok and sz.x >= h.pt(44) - 1.0 and sz.y >= h.pt(44) - 1.0)
	TableScreen.fake_device = ""


# ---- Stage 13c, step 4: choice cards

## A person's Cut a Deal on a CPU: the same card as a Strike's (Ben's card "Show it for both (Recommended)"); the result
## line shows.
func test_person_deals_cpu() -> void:
	await _cpu_table(["greed", "pride", "gluttony", "envy"], [300, 400, 200, 100], 0)   # a seeded rng: Cpu.choice draws randf
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	await _until(func(): return not h.moment_busy(), 5.0)
	h._on_ability("deal", 0)
	var blocked: String = Rules.block(h.s, "deal", {"by": 0, "target": 1})
	h._on_target(1)
	await _answer_shown("Person’s Deal on a CPU", 1, "")
	var line: String = h.title.text
	var last: String = str(h.log.entries[-1].get("text", ""))
	check("Person’s Deal on a CPU: answered (log ‘%s’, blocked ‘%s’), no card (%s), the result line ‘%s’" % [last, blocked, str(h.person_choosing()), line],
		blocked == "" and h.act.is_empty() and not h.person_choosing() and last.contains("Player 2, who chose to") and line != "")


## Two people and two CPUs (people in seats 1 and 3): the CPU Wrath (Player 2) Strikes Player 3; the card names the
## choosing person by seat; Player 3's real tap answers.
func test_two_people_card() -> void:
	await screen([4, 4, 1], 1, false, ["pride", "wrath", "envy", "gluttony"])
	h.start_cpu_match([0, 2])
	for i in 4:
		h.s.seats[i].points = [100, 300, 400, 200][i]
	h.s.round_number = 3
	h.s.turn_count = 9
	h.s.turn = 1
	for i in [0, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	var waited: float = await _until(func(): return h.person_choosing(), 10.0)
	var card := " ".join(_seen(h.card_layer))
	var who: int = int(h.act.args.get("target", -1)) if not h.act.is_empty() else -1
	check("Two people: a CPU’s Strike on a person (seat %d) brought their card (%.2f s); it names the seat (%s)" % [who, waited, card],
		waited >= 0.0 and (who == 0 or who == 2) and card.contains("%s is choosing" % h.seat_name(maxi(who, 0))) and not card.contains("You"))
	if can_tap("choose_points"):
		await finger(centre("choose_points"))
	var took: float = await _until(func(): return h.s.turn == 2, 10.0)
	check("Two people: the person’s real tap answered it and the CPU’s turn ended (%.2f s)" % took, took >= 0.0)


## Charm, Bite and Aura by a CPU on the person, and a CPU's Spark on the person, never wait for an answer: no choice
## card, the CPU's turn ends.
func test_never_wait() -> void:
	var cases := [
		["charm", ["lust", "pride", "gluttony", "envy"], [300, 200, 200, 400]],
		["bite", ["gluttony", "pride", "sloth", "envy"], [200, 250, 250, 400]],
		["aura", ["sloth", "pride", "gluttony", "envy"], [200, 250, 250, 400]],
	]
	for c in cases:
		await _cpu_table(c[1], c[2], 3, [5, 4, 1])
		var seen := {"choosing": false}
		var took: float = await _until(func():
			if h.person_choosing():
				seen.choosing = true
			return h.s.turn == 1, 12.0)
		var name: String = {"charm": "Charm", "bite": "Voracious Bite", "aura": "Lethargic Aura"}[c[0]]
		var used: Array = _log_lines().filter(func(l): return l.contains(name))
		print("cpu_screen_test: never wait, %s: %s" % [c[0], str(_log_lines())])
		check("Never waits, %s: used on the person (%s), no choice card (%s), the CPU’s turn ended (%.2f s)" % [c[0], str(used), str(seen.choosing), took],
			used.size() == 1 and used[0].contains("Player 4") and not seen.choosing and took >= 0.0)
	var o: Dictionary = await _spark_on_person([])
	check("Never waits, spark: a CPU’s Spark on the person asks nothing (choosing %s, sparks %d)" % [str(h.person_choosing()), o.sparks],
		not h.person_choosing() and o.sparks == 1)


## The person's own Spark on a CPU's roll (in the beat, named, a real tap): its hit runs at full length (speed 1), as
## "a person's moments at full length" says; it ran at the CPU's half length before Stage 13c (0.70 s in the beat_spark
## clip, as a CPU's Spark on a CPU).
func test_person_hit_full() -> void:
	await _beat_table([6, 4, 1])
	h.animate = true
	h._refresh()
	await _until(func(): return h.spark_beat, 6.0)
	await finger(centre("spark_out"))
	var speeds := {}
	var took: float = await _until(func():
		for tw in h.skip_tweens:
			if tw != null and tw.is_valid():
				speeds[float(tw.get_meta("speed", 1.0))] = true
		return not h.moment_busy() and not h.moment_playing(), 10.0, 1.0 / 60.0)
	print("cpu_screen_test: the person’s Spark on a CPU, %.2f s from the tap to quiet (game time), hit_by %d" % [took, h.hit_by])
	check("Person’s hit on a CPU: their Spark fired (%s) and its moment ran at full length (speeds %s)" % [str(_log_lines().filter(func(l): return l.contains("Spark of Rage"))), str(speeds.keys())],
		_log_lines().any(func(l): return l.contains("Spark of Rage")) and speeds.keys() == [1.0])
	TableScreen.fake_device = ""


# ---- Stage 13d: the beat's hint (Ben's card after 13c, "Add a hint (Recommended)")

## A CPU roll showing a 5 and a 6: Spark takes one die, the 6 (_spark_die), so the hint names the 6.
func test_beat_hint_five_six() -> void:
	await _beat_table([5, 6, 1])
	await _until(func(): return h.spark_beat, 6.0)
	check("13d beat hint, a 5 and a 6: names the 6 Spark would take (‘%s’)" % h.title.text,
		h.spark_beat and h.title.text == "Spark Pride’s 6, or Go on.")
	await _until(func(): return h.s.turn == 1, 10.0)
	TableScreen.fake_device = ""


## The beat's hint on one line at each phone's own pixels with the longest Sin name (Gluttony) as the CPU.
func test_beat_hint_one_line() -> void:
	for dev in PHONES:
		await _phone_table(dev, [3], ["gluttony", "pride", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1])
		await _until(func(): return h.spark_beat, 6.0)
		await process_frame
		var l: Label = h.title
		var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x / h.pt_k
		check("13d beat hint %s: ‘%s’ on %d line(s), %.1f pt in a %.1f pt bar" % [dev, l.text, l.get_line_count(), w, h.lay.hint.size.x],
			l.text == "Spark Gluttony’s 6, or Go on." and l.get_line_count() == 1)
		await _until(func(): return h.s.turn == 1, 10.0)
	TableScreen.fake_device = ""


## Stage 13d2 (Ben's card after 13d, "Spark the 6 (Recommended)"): the out-of-turn Spark button says "Spark the 6"; the
## beat's hint names the Sin. With Gluttony (the longest name) as the turn player, on both phones at their pixels: the
## words sit inside the button (on two lines, "Spark" over "the 6", where one does not fit: _strip breaks after "Spark", as
## it did for "Spark P1's 6"), at the 13 pt the button always uses.
func test_spark_button_fits() -> void:
	for dev in PHONES:
		await _phone_table(dev, [3], ["gluttony", "pride", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1])
		await _until(func(): return h.spark_beat, 6.0)
		await process_frame
		var b: Button = h.btn.get("spark_out")
		var l: Label = null
		if b != null:
			for c in b.get_children():
				if c is Label:
					l = c
		var said: String = str(b.get_meta("words", "")) if b != null else ""
		var w: float = 0.0
		if l != null:
			for ln in l.text.split("\n"):
				w = maxf(w, l.get_theme_font("font").get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
		var lh: float = l.get_theme_font("font").get_height(l.get_theme_font_size("font_size")) * l.text.split("\n").size() if l != null else 0.0
		check("13d Spark button %s: ‘%s’ (%d line(s)), %.1f x %.1f px of words in a %.1f x %.1f px button" % [dev, said, l.text.split("\n").size() if l != null else 0, w, lh, b.size.x if b else 0.0, b.size.y if b else 0.0],
			said == "Spark the 6" and l != null and w <= b.size.x - h.px(8.0) and lh <= b.size.y)
		await _until(func(): return h.s.turn == 1, 10.0)
	TableScreen.fake_device = ""


## Stage 13d (chat's call): a person's Spark out of turn with two people at the table names the seat, "Player 3 rerolled
## Player 1's 6: it came up N." (the person in seat 3 is Wrath; Pride, a CPU, rolls the 6).
func test_two_people_spark_line() -> void:
	TableScreen.fake_device = ""
	await screen([6, 4, 1], 1, false, ["pride", "gluttony", "wrath", "envy"])
	h.start_cpu_match([2, 3])
	for i in 4:
		h.s.seats[i].points = 200
		h.s.seats[i].last_roll = [4, 2, 1]
	h.s.round_number = 3
	h.s.turn_count = 8
	h._refresh()
	views = []
	var up: float = await _until(func(): return can_tap("spark_out") and h.spark_named(2) == 0, 6.0)
	var said: String = str(h.btn["spark_out"].get_meta("words", "")) if h.btn.has("spark_out") else ""
	check("13d two people: the Spark button names the die (%.2f s, ‘%s’)" % [up, said], up >= 0.0 and said == "Spark the 6")
	if up < 0.0:
		return
	await finger(centre("spark_out"))
	check("13d two people: the line reads ‘Player 3 rerolled Player 1’s 6 and it came up N.’ (%s)" % h.flash_line,
		h.flash_line.begins_with("Player 3 rerolled Player 1’s 6 and it came up ") and h.flash_line.ends_with("."))
	await _until(func(): return h.s.turn == 1, 10.0)


## Stage 13d: the person's Spark in the beat, with the moments on (h.animate): the moment hides the hint strip, and the
## CPU's next step waits AFTER_S from the moment's end (CpuPlay._next), so the line is on the strip 0.2 s after it, the
## CPU still waiting. Before the fix the step's wait ran out inside the moment and the line was gone on the first frame.
func test_spark_line_shows() -> void:
	await _beat_table([6, 4, 1])
	h.animate = true
	h._refresh()
	await _until(func(): return h.spark_beat, 6.0)
	await finger(centre("spark_out"))
	var took: float = await _until(func(): return not h.moment_busy() and not h.moment_playing(), 10.0, 1.0 / 60.0)
	await _game_wait(0.2)
	check("13d Person’s Spark: the moment ran (%.2f s) and its line is on the strip 0.2 s after it, the CPU waiting (‘%s’, CPU step %s)" % [took, h.title.text, h.cpu_play.phase],
		took > 0.3 and h.title.text.begins_with("You rerolled Player 1’s 6") and h.title.is_visible_in_tree() and not h.cpu_play.due and h.s.turn == 0)
	await _until(func(): return h.s.turn == 1, 10.0)
	check("13d Person’s Spark: the CPU’s turn then went on to its end", h.s.turn == 1)
	TableScreen.fake_device = ""


## #101 (Ben on 0.42.0: "I can mash the screen to essentially skip the whole game"; his card "Skip one at a time
## (Recommended)"): the screen tapped ten times a second at `at` until done() or for secs. The game seconds it took (-1: not done).
func _mash(at: Vector2, done: Callable, secs: float) -> float:
	var t := 0.0
	while t < secs:
		await finger(at)
		for i in 6:
			if done.call():
				return t
			await _game_step(1.0 / 60.0)
			t += 1.0 / 60.0
	return t if done.call() else -1.0


## Mashed all through a computer player's turn (Sloth's roll, then its Aura on the person), a tap ends only what is
## moving: the pause before the roll (0.6 s) and the 2.0 s its line shows both stay.
func test_mash_cpu_turn() -> void:
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [200, 250, 250, 400], 3, [5, 4, 1])
	h.animate = true
	h._refresh()
	var at: Vector2 = h.title.get_global_rect().get_center()
	var skips0: int = h.skips
	var to_roll: float = await _mash(at, func(): return h.cpu_play.steps >= 1, 5.0)
	check("#101 mashing: the computer player still waits before its roll (%.2f s, at least 0.6)" % to_roll, to_roll >= 0.6 - 0.02)
	var up: float = await _mash(at, func(): return h.flash_line != "" and h.s.seats[3].lethargic and not h.moment_busy(), 10.0)
	var steps_then: int = h.cpu_play.steps
	var held: float = await _mash(at, func(): return h.cpu_play.steps != steps_then or h.s.turn != 0, 10.0)
	check("#101 mashing: the Aura's line (up after %.2f s) still shows its 2.0 s (%.2f s)" % [up, held], up >= 0.0 and held >= 2.0 - 0.05)
	check("#101 mashing: taps did skip what was moving (%d)" % (h.skips - skips0), h.skips > skips0)


## The big button takes no tap for 0.4 s after it turns into another button, then works: Roll into End turn on a person's
## turn, mashed at its place. A tap elsewhere is not held up.
func test_mash_big_button() -> void:
	TableScreen.rules_over = {"abilities_round": 9}   # roll and buy only, on the person's second turn too
	TableScreen.fake_device = "iphone"   # the whole screen inside the test window (as _beat_table)
	await screen([5, 4, 1, 5, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.start_cpu_match([0])
	h.animate = true
	h._refresh()
	await _until(func(): return false, 1.0, 1.0 / 60.0)
	var at: Vector2 = centre("roll")
	await finger(at)
	check("#101 big button: Roll, up for a second, takes the tap (%s)" % h.s.phase, h.s.phase != Rules.FATE)
	var live := func(): return h.btn.has("pass") and not h.holding and h.rev.is_empty()
	await _mash(at, live, 5.0)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = at
	var bare: bool = h._big_early(ev)
	h.game_menu.visible = true
	var under: bool = h._big_early(ev)
	h.game_menu.visible = false
	check("#101 big button: a tap on the Menu lying over it is not held up (with the Menu %s, without %s)" % [str(under), str(bare)], bare and not under)
	var held: float = await _mash(at, func(): return h.s.turn != 0, 5.0)
	check("#101 big button: mashed, End turn takes no tap for 0.4 s after the dice are down, then ends the turn (%.2f s)" % held,
		held >= 0.4 - 0.02 and held <= 0.6)
	# the same place on the next turn of the person: Roll has just come
	var back: float = await _until(func(): return h.s.turn == 0, 60.0)
	var rolled: float = await _mash(at, func(): return h.s.phase != Rules.FATE, 5.0)
	check("#101 big button: Roll, just come (after %.1f s), takes no tap for 0.4 s, then rolls (%.2f s)" % [back, rolled], back > 0.0 and rolled >= 0.4 - 0.02 and rolled <= 0.6)
	TableScreen.fake_device = ""
	TableScreen.rules_over = {"abilities_round": 1}


## Go on comes in the big button's place during the Spark beat: mashing there does not end the beat before it is seen.
func test_mash_go_on() -> void:
	await _beat_table([6, 4, 1])
	h.animate = true
	h._refresh()
	var place: Rect2 = h.btn[h.btn.keys().filter(func(k): return ["roll", "pass"].has(k))[0]].get_global_rect()
	await _mash(place.get_center(), func(): return h.spark_beat, 10.0)
	var held: float = await _mash(place.get_center(), func(): return not h.spark_beat, 5.0)
	check("#101 big button: mashed, Go on takes no tap for 0.4 s after it comes, then ends the beat (%.2f s)" % held, held >= 0.4 - 0.02 and held <= 0.6)

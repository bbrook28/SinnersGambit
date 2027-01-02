## When Danse Macabre's moments play (Ben's cards, 2026-12-29 and 2026-12-30): the Master's laugh, DANSE MACABRE, and the dying
## room as it starts at 700; the room dying on each person's first turn in it; the short PLAYER 1 REACHES 1000; and the title
## only for a player who passes the leader on points. How each looks: tests/danse_test.gd (whose helpers these are),
## tests/danse_turns_test.gd, and tests/overtake_test.gd.
## godot --headless --path . --script res://tests/danse_moments_test.gd [-- only=test_name]
extends "res://tests/danse_test.gd"

const MatchSave = preload("res://ui/match_save.gd")
const DT := 1.0 / 60.0
const TOLL := "Getting sent to Purgatory costs a die or 50 points."


func _initialize() -> void:
	await run("danse_moments_test", [test_starts, test_starts_by_ability, test_past_both, test_first_turns, test_first_turn_at_1000,
		test_continue_then_roll, test_reach, test_reach_passing, test_reach_again, test_reach_cut, test_reach_still, test_fades, test_hit_passes,
		test_nobody_leads, test_saved, test_fits])
	TableScreen.fake_device = ""


func _plain(t: String) -> String:
	return t.replace("\u00a0", " ").replace("\n", " ")


## A turn page before Danse Macabre has begun, nobody having had a turn in it, with motion.
func _before(pts: Array, seat := 0, faces := [6, 6, 1], more := Callable(), dev := "iphone") -> void:
	await table_at(dev, seat, faces, SEATS.slice(0, pts.size()), func():
		for i in pts.size():
			h.s.seats[i].points = pts[i]
		if more.is_valid():
			more.call())
	h.animate = true
	h._refresh()
	h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	await _game_step(3.0)


## What plays from here to rest: the large titles in order, and whether the Master came and the room died.
func _watch(secs: float) -> Dictionary:
	var out := {"titles": [], "master": false, "rot": false, "card": -1.0, "quiet": -1.0}
	for f in int(secs / DT):
		await _game_step(DT)
		if h.dying != null and not h.dying_words.is_empty():
			var said := " ".join(h.dying_words.map(func(w): return w.text))
			if not out.titles.has(said):
				out.titles.append(said)
		out.master = out.master or (h.cross_node != null and is_instance_valid(h.cross_node) and h.cross_node.rise > 0.5)
		out.rot = out.rot or (h.dying != null and h.dying_words.is_empty())
		if out.card < 0.0 and h.awaken_state == "card":
			out.card = f * DT
		if h.moment_busy() or h.moment_playing():
			out.quiet = -1.0
		elif out.quiet < 0.0:
			out.quiet = f * DT
	return out


func _logged(words: String) -> int:
	return h.log.entries.filter(func(e): return e.text == words).size()


## Danse Macabre starts at 700, whoever's turn it is.
func test_starts() -> void:
	for cpu in [false, true]:
		await _before([620, 500, 610, 640], 0, [6, 6, 1], func(): h.s.seats[0].cpu = cpu)
		tap("roll") if not cpu else h._on_roll()
		check("the roll starts Danse Macabre (%d)" % h.s.seats[0].points, h.s.danse and h.s.seats[0].points == 740)
		_is("... the everyday look as the dice fall", [])
		await _to_the_name()
		await _game_step(h.NAME_AT + 0.5)
		check("%s: DANSE MACABRE, large, ‘%s’ under it, no red bar yet" % ["a computer's" if cpu else "a person's", h.dying_line.text], h.dying_words.map(func(w): return w.text) == ["DANSE", "MACABRE"] and h.dying_line.text == "Player 1 has 740" and not h.final_box.visible)
		await _to_the_rot()
		check("... then the room dies, the message bar: %s" % _plain(h.title.text), _plain(h.title.text) == "Your Voracious Bite is free. " + TOLL and h.title.get_line_count() <= 2)
		await _game_step(h.ROT_END - h.ROT_FROM + 0.1)
		if cpu:
			check("... and it is dead, Player 1 leading", h.dying == null and h.look_on and h.look_lead == [0])
			_game_release()
			continue
		await _gone("after it", [0])
		check("the red bar: ‘%s’; the log has it once, and no score to beat" % h.final_shown, h.final_shown == "DANSE MACABRE · GOAL 1000" and _logged("DANSE MACABRE: on 740") == 1 and not h.log.entries.any(func(e): return e.text.contains("to beat")))
		h._refresh()
		var again: Dictionary = await _watch(2.0)
		check("drawn again, it does not play again", again.titles.is_empty() and not again.rot and not again.master)
		_game_release()


## An ability before the roll takes a player over 700: the moment, then this turn's card, and the room does not die twice.
func test_starts_by_ability() -> void:
	await _before([620, 690, 610, 640])
	h.s.seats[1].points = 720
	h.s.danse = true
	h._refresh()
	check("the turn's card waits for the moment", not h._awaken_on() and h.cross_hold)
	var got: Dictionary = await _watch(14.0)
	check("the moment, then the card (%s)" % str(got), got.titles == ["DANSE MACABRE"] and got.master and got.rot and h.awaken_state == "card" and got.card > 6.0)
	h._on_awaken_tap()
	got = await _watch(6.0)
	check("after Continue nothing dies again", not got.rot and h.awaken_state == "done")
	await _gone("the turn", [1])
	_game_release()


## From under 700 past 1000 in one roll: only the big moment.
func test_past_both() -> void:
	await _before([690, 500, 610, 640], 0, [6, 6, 6, 6, 6, 6])
	tap("roll")
	check("past both (%d)" % h.s.seats[0].points, h.s.seats[0].points >= 1000)
	var got: Dictionary = await _watch(16.0)
	check("only DANSE MACABRE (%s)" % str(got.titles), got.titles == ["DANSE MACABRE"] and got.master and got.rot)
	await _gone("after it", [0])
	check("the red bar: ‘%s’" % h.final_shown, h.final_shown == "DANSE MACABRE · YOU LEAD" and not h.reach_hold)
	_game_release()


## Handed the phone for their first turn in Danse Macabre: the living room, the card, then the room dies, once.
func test_first_turns() -> void:
	for dev in ["iphone", "duo_folded", "duo_folded_side", "ipad_side"]:
		await _before([620, 500, 610, 640], 0, [6, 6, 1], Callable(), dev)
		tap("roll")
		await _watch(16.0)
		h.s.rng = Faces.new([4, 4, 4])
		tap("pass")
		await _game_step(1.0)
		_is("%s: the pass page" % dev, [])
		tap("ready")
		await _game_step(2.0)
		check("the card is up, over the living room", h.awaken_state == "card" and h._awaken_kind() == "danse")
		_is("... under it", [])
		h._on_awaken_tap()
		var got: Dictionary = await _watch(7.0)
		check("then the room dies, with no title and no Master (quiet after %.1f s)" % got.quiet, got.rot and got.titles.is_empty() and not got.master and got.quiet > 3.5 and got.quiet < 5.5)
		await _gone("after it", [0])
		h._refresh()
		got = await _watch(1.0)
		check("once", not got.rot and h.look_on)
		_game_release()
	await _before([620, 500, 610, 640], 1)   # it starts as a turn ends: no page to laugh on, so the next player has seen nothing
	h.s.danse = true
	h.view = "handover"
	h._refresh()
	await _game_step(1.0)
	tap("ready")
	await _game_step(2.0)
	h._on_awaken_tap()
	var seen: Dictionary = await _watch(7.0)
	check("started between two turns: the next player still sees the room die", seen.rot and h.look_on)
	_game_release()
	for c in [["a computer player's turn", [1], 1], ["the only person's turn", [0, 2, 3], 1]]:
		await _before([740, 500, 610, 640], c[2], [6, 5, 4], func():
			h.s.danse = true
			h.s.danse_turns[0] = 1
			for i in c[1]:
				h.s.seats[i].cpu = true)
		check("%s is dead from its first frame" % c[0], h.look_on and h.look_lead == [0])
		_game_release()


## A person's first turn in it with somebody on 1000: only the card at 700 opens it, then the room dies.
func test_first_turn_at_1000() -> void:
	await _before([1040, 500, 610, 640], 0, [6, 5, 4], func(): h.s.danse = true)
	h.s.turn = 1
	h.s.turn_count += 1
	h.view = "handover"
	h._refresh()
	await _game_step(1.0)
	tap("ready")
	await _game_step(2.0)
	h._on_awaken_tap()
	var opened := false
	for f in 420:
		await _game_step(DT)
		opened = opened or h.moment_layer.find_children("*", "Label", true, false).any(func(l): return l.has_meta("final_open_line"))
	check("no DANSE MACABRE title after the card", not opened)
	await _gone("the room has died", [0])
	_game_release()


## Continue, then Roll at once: nothing is left half way.
func test_continue_then_roll() -> void:
	for wait in [0.0, 0.3, 0.6, 1.5]:
		await _before([740, 500, 610, 640], 1, [6, 5, 4], func(): h.s.danse = true)
		h.room_seen = [0]
		h.awaken_seen = -1
		h.awaken_state = ""
		h._look_set(h.look_wanted())
		h._refresh()
		await _game_step(2.0)
		h._on_awaken_tap()
		await _game_step(wait)
		h.skip_moments()
		if can_tap("roll"):
			tap("roll")
		await _watch(6.0)
		check("Continue, then a tap %.1f s later: the room is dead, nothing waits" % wait, h.look_on and h.dying == null and not h.moment_busy() and h.awaken_state == "done")
		_game_release()


## The leader reaches 1000: their name and REACHES 1000, about 2 seconds, then the bars change. No Master, no decay.
func test_reach() -> void:
	await _at([940, 830, 610, 640])
	h.s.rng = Faces.new([6, 6, 1])
	await _moving()
	check("the red bar before it: ‘%s’" % h.final_shown, h.final_shown == "DANSE MACABRE · GOAL 1000")
	tap("roll")
	check("1000 is reached (%d)" % h.s.seats[0].points, h.s.seats[0].points == 1060)
	var alive := false
	for f in 600:
		alive = alive or not h.look_on
		if h.dying != null:
			break
		await _game_step(DT)
	check("it starts, the Master away", h.dying != null and (h.cross_node == null or not is_instance_valid(h.cross_node)))
	await _game_step(1.0)
	check("%s" % " / ".join(h.dying_words.map(func(w): return w.text)), h.dying_words.map(func(w): return w.text) == ["PLAYER 1", "REACHES 1000"] and h.dying_words.all(func(w): return w.modulate.a == 1.0) and h.score_bar.modulate.a == 0.0)
	check("the red bar waits (%s), others wait, a tap can skip" % h.final_shown, h.final_shown == "DANSE MACABRE · GOAL 1000" and h.moment_busy() and h.moment_playing())
	await _game_step(1.2)
	check("the room was dead all the while", not alive and h.look_on)
	await _gone("after it", [0])
	check("the red bar: ‘%s’, the message bar: ‘%s’, the score whole" % [h.final_shown, h.title.text], h.final_shown == "DANSE MACABRE · YOU LEAD" and h.title.text.to_lower().contains("one last turn") and h.score_bar.modulate.a == 1.0)
	check("the log: a score to beat", _logged("the score to beat is 1060") == 1)
	_game_release()


## Reaching 1000 and the lead at once is one moment: the overtaking one, with REACHES 1000 as its second line.
func test_reach_passing() -> void:
	await _at([940, 960, 610, 640])
	h.s.rng = Faces.new([6, 6, 1])
	await _moving()
	tap("roll")
	var bar := []
	var got := {}
	for f in 720:
		await _game_step(DT)
		if h.over_lead >= 0 and h.over_step < 3 and h.final_shown != "DANSE MACABRE · GOAL 1000":
			bar.append(h.final_shown)
		if not h.dying_words.is_empty():
			got[" ".join(h.dying_words.map(func(w): return w.text))] = h.over_lead
	check("one title: %s; the bar waited %s" % [str(got), str(bar)], got == {"PLAYER 1 REACHES 1000": 0} and bar.is_empty())
	await _gone("after it", [0])
	check("the red bar: ‘%s’, the message bar: ‘%s’, the score whole" % [h.final_shown, h.title.text], h.final_shown == "DANSE MACABRE · YOU LEAD" and h.title.text.to_lower().contains("one last turn") and h.score_bar.modulate.a == 1.0)
	_game_release()


## It plays again once nobody has 1000 any more; not for a player who leaves Purgatory with 1000 already, nor for a second one.
func test_reach_again() -> void:
	await _at([1040, 830, 610, 640])
	await _moving()
	h.s.seats[0].points = 940
	h.hit_due = {0: -100}
	h._refresh()
	await _game_step(3.0)
	h.s.seats[0].points = 1010
	h._refresh()
	var got: Dictionary = await _watch(5.0)
	check("under 1000 and back: %s" % str(got.titles), got.titles == ["PLAYER 1 REACHES 1000"])
	_game_release()
	await _at([1040, 830, 610, 640], 1, func(): h.s.seats[0].purgatory = true)
	await _moving()
	h.s.seats[0].purgatory = false
	h._refresh()
	got = await _watch(3.0)
	check("out of Purgatory with 1040: no title, the plain fade", got.titles.is_empty() and h.look_lead == [0] and h.final_shown == "DANSE MACABRE · BEAT 1040")
	_game_release()
	await _at([1040, 960, 610, 640], 1)
	await _moving()
	h.s.seats[1].points = 1010
	h._refresh()
	got = await _watch(3.0)
	check("a second player over 1000, behind the first: nothing", got.titles.is_empty() and h.look_lead == [0])
	_game_release()


func test_reach_cut() -> void:
	for at in [0.1, 0.9, 1.9]:
		for how in ["tap", "redraw", "resize"]:
			await _at([940, 830, 610, 640])
			await _moving()
			h.s.seats[0].points = 1010
			h._refresh()
			for f in 240:
				if h.dying != null:
					break
				await _game_step(DT)
			await _game_step(at)
			check("it plays at %.1f s" % at, h.dying != null)
			match how:
				"tap": h.skip_moments()
				"redraw": h._refresh()
				"resize": h._on_resized()
			await _game_step(1.0)
			await _gone("a %s at %.1f s" % [how, at], [0])
			check("... the red bar: ‘%s’, the score whole" % h.final_shown, h.final_shown == "DANSE MACABRE · YOU LEAD" and h.score_bar.modulate.a == 1.0)
			_game_release()


func test_reach_still() -> void:
	await _at([940, 830, 610, 640])
	h.reduce_motion = true
	await _moving()
	h.s.seats[0].points = 1010
	h._refresh()
	for f in 240:
		if h.dying != null:
			break
		await _game_step(DT)
	await _game_step(0.1)
	var was: Array = h.dying_words.map(func(w): return [w.scale, w.position])
	await _game_step(0.7)
	check("Reduce Motion: the words fade in where they stand", h.dying_words.map(func(w): return [w.scale, w.position]) == was and h.dying_words.all(func(w): return w.modulate.a == 1.0))
	await _game_step(2.0)
	await _gone("after it", [0])
	_game_release()


## Ben's cards: no title where nobody passed the leader on points: the leader sent to Purgatory, out again and leading again, or
## (2026-12-30, "Plain fade (Recommended)") behind after paying for something themselves.
func test_fades() -> void:
	for c in [["the leader buys a die and drops behind", [820, 800, 610, 640], func(): h.s.seats[0].points = 770, [1]],
			["the leader sent to Purgatory", [820, 800, 610, 640], func(): h.s.seats[0].purgatory = true, [1]],
			["the leader out of Purgatory again", [800, 820, 610, 640], func(): h.s.seats[1].purgatory = false, [1]]]:
		await _at(c[1], 2, func(): h.s.seats[1].purgatory = c[0].contains("out of"))
		await _moving()
		c[2].call()
		h._refresh()
		check("%s: the crown waits with the roses" % c[0], range(4).filter(func(i): return h.panels[i].plate.get_meta("leader")) == h.look_lead and h.look_lead != c[3])
		var got: Dictionary = await _watch(1.5)
		check("... no title, half a second (%.2f)" % got.quiet, got.titles.is_empty() and got.quiet < 0.8)
		_is("...", c[3])
		check("... and the crown is theirs", range(4).filter(func(i): return h.panels[i].plate.get_meta("leader")) == c[3])
		_game_release()


## Passed on points: by a gain, by a roll after the leader spent some earlier, and when another player's ability knocks the leader down.
func test_hit_passes() -> void:
	await _at([820, 800, 610, 640], 2)
	await _moving()
	h.s.seats[0].points = 740
	h.hit_due = {0: -80}
	h._refresh()
	var got: Dictionary = await _watch(7.0)
	check("the leader knocked down by another's ability: %s" % str(got.titles), got.titles == ["PLAYER 2 TAKES THE LEAD"])
	check("the red bar never blinked for it: ‘%s’" % h.final_shown, h.final_shown == "DANSE MACABRE · GOAL 1000")
	_game_release()
	await _at([900, 800, 610, 640], 0)
	await _moving()
	h.s.seats[0].points = 850
	h._refresh()
	await _game_step(1.0)
	h.s.seats[1].points = 880
	h._refresh()
	got = await _watch(7.0)
	check("a gain past a leader who had spent some before it: %s" % str(got.titles), got.titles == ["PLAYER 2 TAKES THE LEAD"])
	_game_release()


func test_nobody_leads() -> void:
	await _at([820, 800, 610, 640], 0, func():
		for i in 4:
			h.s.seats[i].purgatory = true)
	var bad := _off([], true)
	check("everyone in Purgatory: the dead room, every portrait gray, no roses (%s)" % ", ".join(bad), bad.is_empty())
	await _moving()
	h.s.seats[2].purgatory = false
	h._refresh()
	var got: Dictionary = await _watch(2.0)
	check("the first one out leads, with a plain fade", got.titles.is_empty() and h.look_lead == [2])
	h.s.seats[2].purgatory = true
	h._refresh()
	got = await _watch(2.0)
	bad = _off([], true)
	check("... and back: nobody again (%s)" % ", ".join(bad), got.titles.is_empty() and bad.is_empty())
	_game_release()
	for n in [2, 3]:   # the room dies with nobody leading, at tables of two and three
		await _before([740, 500, 610].slice(0, n), 1, [6, 5, 4], func():
			h.s.danse = true
			for i in n:
				h.s.seats[i].purgatory = true)
		h.room_seen = []
		h.s.danse_turns.fill(1)
		h._look_set(h.look_wanted())
		h._refresh()
		got = await _watch(7.0)
		check("%d players: it dies with nobody leading" % n, got.rot and h.look_on and h.look_lead == [] and h.dying == null)
		_game_release()


## A match saved in Danse Macabre goes on without the laugh, and each person still sees the room die once.
func test_saved() -> void:
	MatchSave.path = "user://danse_moments_save.json"
	for c in [["a computer's turn", [1], [0], false], ["the only person's turn", [0, 2, 3], [0], false], ["a person's first turn", [], [0], true], ["a person who has seen it", [], [0, 1], false]]:
		await _at([740, 500, 610, 640], 1, func():
			for i in c[1]:
				h.s.seats[i].cpu = true)
		h.room_seen = c[2]
		h.view = "handover"
		check("%s: saved" % c[0], MatchSave.write(h))
		h.animate = true
		h.continue_match()
		h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
		check("... and read back (%s, %s)" % [h.danse_seen, str(h.room_seen)], h.danse_seen and h.room_seen == c[2])
		if can_tap("ready"):
			tap("ready")
		var got := {"titles": [], "master": false, "rot": false}
		for f in 330:
			await _game_step(DT)
			got.rot = got.rot or (h.dying != null and h.dying_words.is_empty())
			got.master = got.master or (h.cross_node != null and is_instance_valid(h.cross_node))
			if c[1] == [1] and f > 30:
				break
		check("... no laugh, the room dies in front of them: %s" % got.rot, not got.master and got.rot == c[3])
		_game_release()
	MatchSave.clear()


## On every screen, long typed names too: REACHES 1000 inside the board and over the dice; the message bar's words at 700 in two lines.
func test_fits() -> void:
	for dev in TableScreen.DEVICES:
		for long in [false, true]:
			fit_names = ["W".repeat(TableScreen.new().NAME_MAX), "", "", ""] if long else []
			await _at([1010, 830, 610, 640], 0, Callable(), dev)
			h.animate = true
			h._reach_start(0, 1010, 0.0)
			await _game_step(1.2)
			var board: Rect2 = h.table_node.get_global_rect()
			var a: Rect2 = h.dying_words[0].big(1.0) if h.dying_words.size() == 2 else Rect2()
			var b: Rect2 = h.dying_words[1].big(1.0) if h.dying_words.size() == 2 else Rect2()
			var rows: Array = h.table_node.find_children("*", "HBoxContainer", true, false).filter(func(c): return c.has_meta("dice_row"))
			var over: float = (rows[0].global_position.y - b.end.y) / h.pt_k
			check("%s%s: %.0f and %.0f of %.0f px wide, %.1f pt over the dice" % [dev, ", long name" if long else "", a.size.x, b.size.x, board.size.x, over],
				a.has_area() and board.encloses(a) and board.encloses(b) and a.end.y < b.position.y and over >= h.WORDS_OVER_DICE - 0.1)
			_game_release()
	fit_names = []
	for dev in TableScreen.DEVICES:
		for sin in ["gluttony", "greed"]:
			await table_at(dev, 0, [6, 5, 4], [sin, "lust", "wrath", "pride"], func():
				h.s.seats[0].points = 740
				last_round())
			await frames(2)
			h._cross_words(740)
			await frames(1)
			check("%s, %s: ‘%s’ in %d lines" % [dev, sin, h.title.text.replace("\n", " / "), h.title.get_line_count()], _plain(h.title.text) == (("Your Bite is free. " if dev == "duo_folded_side" else "Your Voracious Bite is free. ") if sin == "gluttony" else "") + TOLL and h.title.get_line_count() <= 2)

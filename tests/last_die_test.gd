## #122: the last-place die (Ben's cards "Last-place die (Recommended)", "The later player (Recommended)", "Build it
## (Recommended)"): as rounds 3, 5, 7 and so on begin, the player with the fewest points gets one new die to keep, from
## outside the pot; of tied players the one in the later seat. The rule, then what the players see, then saves.
## godot --headless --path . --script res://tests/last_die_test.gd
extends "res://tests/table_base.gd"

const Practice = preload("res://ui/practice.gd")
const MatchSave = preload("res://ui/match_save.gd")
const Config = preload("res://game/config.gd")
const GIFT := "The Master has gifted %s a die."


func _initialize() -> void:
	await run("last_die_test", [test_rounds, test_who, test_end, test_off, test_person, test_first_seat, test_cpu, test_lone, test_purgatory, test_save, test_practice, test_howto])


## A match whose last seat is about to end round r.
func _at_end(points: Array, r: int, over := {}):
	var s = Rules.new_match(Config.merged(over), Faces.new([]), ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		s.seats[i].points = points[i]
	s.turn = 3
	s.round_number = r
	s.turn_count = r * 4 - 1
	s.phase = Rules.END
	return s


func _dice(s) -> Array:
	return s.seats.map(func(p): return p.dice)


func test_rounds() -> void:
	for r in range(1, 9):
		var s = _at_end([300, 100, 200, 400], r)
		Rules.pass_turn(s)
		var due: bool = r + 1 in [3, 5, 7, 9]
		check("round %d begins: Player 2 (fewest points) %s (dice %s, given to %d)" % [r + 1, "gets a die" if due else "gets none", str(_dice(s)), s.given_to],
			s.round_number == r + 1 and _dice(s) == ([3, 4, 3, 3] if due else [3, 3, 3, 3]) and s.given_to == (1 if due else -1) and s.given == (1 if due else 0))
		check("... the pot is untouched and every die is counted", s.supply == int(s.cfg.spare_dice) and Rules.total_dice(s) == 18)
	var m = _at_end([300, 100, 200, 400], 2)
	Rules.pass_turn(m)
	m.phase = Rules.END
	Rules.pass_turn(m)
	check("only as the round begins: the next turn gives nothing", m.turn == 1 and _dice(m) == [3, 4, 3, 3] and m.given_to == -1 and m.given == 1)


func test_who() -> void:
	for t in [[[100, 100, 200, 400], 1, "a tie: the later of the two"], [[0, 0, 0, 0], 3, "all tied: the last seat"], [[100, 300, 200, 100], 3, "first and last tied: the last"], [[50, 300, 200, 100], 0, "the first seat"]]:
		var s = _at_end(t[0], 2)
		Rules.pass_turn(s)
		check("%s (%s): Player %d" % [t[2], str(t[0]), s.given_to + 1], s.given_to == t[1])
	var p = _at_end([300, 100, 200, 400], 4)
	p.seats[1].purgatory = true
	Rules.pass_turn(p)
	check("a player in Purgatory can get it", p.given_to == 1 and p.seats[1].dice == 4 and p.seats[1].purgatory)
	var none = _at_end([300, 100, 200, 400], 4)
	none.supply = 0
	Rules.pass_turn(none)
	check("it comes with the pot empty", none.seats[1].dice == 4 and none.supply == 0)


func test_end() -> void:
	var s = _at_end([300, 100, 200, 1040], 4)
	s.danse_turns = [2, 2, 2, 2]
	Rules.pass_turn(s)
	check("the match ends in place of a new round: no die", s.phase == Rules.OVER and _dice(s) == [3, 3, 3, 3] and s.given_to == -1)


func test_off() -> void:
	var s = _at_end([300, 100, 200, 400], 2, {"last_die_every": 0})
	Rules.pass_turn(s)
	check("an interval of 0 turns it off", _dice(s) == [3, 3, 3, 3] and s.given == 0)


## The screen's match put at the last seat's End turn, that ends round 2; then End turn.
func _pass_round(points: Array, before := 2) -> void:
	for i in 4:
		h.s.seats[i].points = points[i]
	h.s.turn = 3
	h.s.round_number = before
	h.s.turn_count = before * 4 - 1
	h.s.seats[3].last_roll = [4, 4, 1]   # the turn that ends has been rolled
	h.s.phase = Rules.END
	h.view = "turn"
	h._refresh()
	h._on_pass()
	await frames(2)


func _lines() -> Array:
	return h.log.entries.map(func(e): return "%s %s" % [str(e.get("who", "")), str(e.get("text", ""))])


func test_person() -> void:
	await screen([4, 4, 1], 1, false)
	await _pass_round([300, 100, 200, 400])
	check("the match log has it (%s)" % str(_lines()), _lines().any(func(l): return l.contains(" the Master has gifted them a die")))
	tap("ready")
	await frames(2)
	check("the hint says who and why (%s)" % h.title.text, h.title.text == GIFT % "Player 2")
	check("their window says +1 die", str(h.flash.get(1, "")) == "+1 die" and shown().contains("+1 die"))
	var news: Array = h.news[1].map(func(e): return str(e.get("you", "")) + str(e.get("change", "")))
	check("their next pass page lists it (%s)" % str(news), news == ["The Master has gifted you+1 die"])
	tap("roll")
	await frames(2)
	check("the next action clears the words", not h.flash.has(1) and h.title.text != GIFT % "Player 2")


## The player who gets it is the one whose turn opens: their own page and window say it, and they roll it at once.
func test_first_seat() -> void:
	await screen([4, 4, 1, 5], 1, false)
	await _pass_round([100, 300, 200, 400])
	check("Player 1's pass page lists it", shown().contains("The Master has gifted you") and shown().contains("+1 die"))
	tap("ready")
	await frames(2)
	check("their window says +1 die on their own turn (%s)" % h.title.text, str(h.flash.get(0, "")) == "+1 die" and shown().contains("+1 die") and h.title.text == GIFT % "Player 1")
	tap("roll")
	await frames(2)
	check("they roll 4 dice", h.s.seats[0].last_roll.size() == 4)


## A computer player gets it, and a computer player's turn opens: the words are on the table until it rolls.
func test_cpu() -> void:
	await screen([4, 4, 1], 1, false)
	h.start_cpu_match([3])
	await _pass_round([300, 100, 200, 400])
	check("a computer player gets it: the hint and the window say so (%s)" % h.title.text, h.s.seats[1].cpu and h.s.seats[1].dice == 4 and h.title.text == GIFT % "Player 2" and str(h.flash.get(1, "")) == "+1 die")


## One person with computer players: there is no pass page, so the hint speaks to them.
func test_lone() -> void:
	await screen([4, 4, 1], 1, false)
	h.start_cpu_match([0])
	await _pass_round([100, 300, 200, 400])
	check("the only person gets it: the bar says you (%s)" % h.title.text, h.s.seats[0].dice == 4 and h.title.text == "The Master has gifted you a die.")


## The round opens on a person in Purgatory: the bar says how to get out, not who got the die; the tag and the log still do.
func test_purgatory() -> void:
	await screen([4, 4, 1], 1, false)
	h.s.seats[0].purgatory = true
	await _pass_round([300, 100, 200, 400])
	tap("ready")
	await frames(2)
	check("a person in Purgatory opens the round: the bar keeps the way out (%s)" % h.title.text, h.title.text.replace("\u00a0", " ").contains("1, 2, or 3") and not h.title.text.contains("gifted"))
	check("... the window still says +1 die, and the log has it", str(h.flash.get(1, "")) == "+1 die" and _lines().any(func(l): return l.contains("the Master has gifted")))


func test_save() -> void:
	await screen([4, 4, 1], 1, false)
	await _pass_round([300, 100, 200, 400])
	var d: Dictionary = JSON.parse_string(JSON.stringify(MatchSave.to_dict(h)))
	var got: Dictionary = MatchSave.from_dict(d, h, "test")
	check("a saved match keeps the die and its count", not got.is_empty() and _dice(got.state) == [3, 4, 3, 3] and got.state.given == 1 and Rules.total_dice(got.state) == 18)
	for bad in [["given", -1], ["given_to", 4], ["given_to", -2]]:
		var b: Dictionary = d.duplicate(true)
		b.state[bad[0]] = bad[1]
		check("a file with %s %d is refused" % bad, MatchSave.from_dict(b, h, "test").is_empty())


## The practice's dice are scripted: the rule is off in it, new, come back from a save, and after its jump.
func test_practice() -> void:
	Practice.practice_path = "user://last_die_practice.json"
	await screen([], 1, true)
	h.saves = true
	MatchSave.path = "user://last_die_match.json"
	h.start_practice()
	await frames(2)
	check("a new practice: off", int(h.s.cfg.last_die_every) == 0)
	for id in ["s10", "s16"]:
		h.practice.at = h.practice._index(id)
		h.practice._save()
		var got: Dictionary = Practice.saved(h)
		h.end_practice()
		h.start_practice(got)
		await frames(2)
		check("a practice come back at %s: off" % id, h.practice != null and int(h.s.cfg.last_die_every) == 0)
	h.practice._jump()
	check("after the jump: off", int(h.s.cfg.last_die_every) == 0)
	h.end_practice()
	Practice.clear()
	MatchSave.clear()


func test_howto() -> void:
	await screen()
	check("How to play says it, with the rule's own round", h.HOWTO.any(func(t): return t.replace("\u00a0", " ").contains("In rounds %d, %d, %d, and so on, the player in last place gets a free die." % range(3).map(func(k): return int(Config.DEFAULTS.last_die_round) + k * int(Config.DEFAULTS.last_die_every)))))

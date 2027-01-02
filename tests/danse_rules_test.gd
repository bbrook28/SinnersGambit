## Danse Macabre's rules (docs/step1-rules.md; Ben's cards, 2026-12-29): it starts at 700 and stays on, the four attacks are
## free in it, everyone gets at least 2 turns in it, and a new fall costs a die or 50 points.
## godot --headless --path . --script res://tests/danse_rules_test.gd
extends SceneTree

const Config = preload("res://game/config.gd")
const Rules = preload("res://game/rules.gd")
const State = preload("res://game/state.gd")
const Cpu = preload("res://game/cpu.gd")

const NONE := ["", "", "", ""]
const LOW := [1, 2, 3]    # a fall
const HIGH := [4, 4, 4]   # 120

var _fails := 0


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 1 if queue.is_empty() else queue.pop_front()
	func randf() -> float:
		return 0.99


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func game(faces: Array, points: Array, sins: Array = NONE, over := {}):
	var s = Rules.new_match(Config.merged({"seats": points.size(), "abilities_round": 1, "last_die_every": 0}.merged(over, true)), Faces.new(faces), sins.slice(0, points.size()))
	for i in points.size():
		s.seats[i].points = points[i]
	return s


func turn(s) -> bool:
	Rules.roll(s)
	return Rules.pass_turn(s)


func _init() -> void:
	var tests := ["test_start", "test_stays_on", "test_purgatory_does_not_start", "test_attacks_free", "test_two_turns_each",
		"test_final_round", "test_starting_roll_owes_nothing", "test_pay_die", "test_pay_points", "test_only_one_way",
		"test_neither_way", "test_borrowed_die", "test_escape_costs_nothing", "test_before_it_a_fall_is_free",
		"test_points_gone_after_the_fall", "test_leaders", "test_cpu_price", "test_cpu_turns_left", "test_cpu_matches", "test_plain"]
	for t in tests:
		if call(t) != true:
			check("%s ran to its end" % t, false)
	print("ALL PASSED" if _fails == 0 else "%d FAILED" % _fails)
	quit(1 if _fails > 0 else 0)


## Who leads in Danse Macabre: the dead room, its roses, and the crown go by this (Ben's card "Same player as the roses
## (Recommended)"); 1000 has no part in it.
func test_leaders() -> bool:
	for c in [["before it starts", false, [900, 800, 0, 0], [], []],
			["the highest score, under 1000", true, [720, 800, 0, 0], [], [1]],
			["over 1000", true, [720, 800, 1040, 0], [], [2]],
			["a tie", true, [800, 720, 800, 0], [], [0, 2]],
			["the highest score in Purgatory", true, [720, 800, 0, 0], [1], [0]],
			["everyone under 700 again", true, [600, 500, 0, 0], [], [0]],
			["everyone in Purgatory", true, [720, 800, 0, 0], [0, 1, 2, 3], []]]:
		var s = game([], c[2])
		s.danse = c[1]
		for i in c[3]:
			s.seats[i].purgatory = true
		check("leading, %s: %s" % [c[0], str(Rules.danse_leaders(s))], Rules.danse_leaders(s) == c[4])
	return true


func test_start() -> bool:
	var s = game(HIGH + HIGH, [570, 580, 0, 0])
	Rules.roll(s)
	check("690 does not start it", not s.danse)
	Rules.pass_turn(s)
	Rules.roll(s)
	check("reaching 700 starts it", s.seats[1].points == 700 and s.danse)
	check("the turn that starts it is not a turn in it", s.danse_turns == [0, 0, 0, 0])
	var g = game(HIGH, [0, 510], ["greed", "gluttony"])
	g.turn = 1
	Rules.roll(g)
	g.seats[1].dice = 4
	check("a Feast can start it too", not g.danse and not Rules.use(g, "feast", {"index": 0}).is_empty() and g.seats[1].points == 700 and g.danse)
	return true


func test_stays_on() -> bool:
	var s = game(HIGH, [600, 0, 0, 0])
	turn(s)
	s.seats[0].points = 100
	Rules.roll(s)
	check("it stays on when everyone is under 700 again", s.danse)
	return true


func test_purgatory_does_not_start() -> bool:
	var s = game(LOW, [0, 900, 0, 0])
	s.seats[1].purgatory = true
	Rules.roll(s)
	check("a player in Purgatory on 700 or more does not start it", not s.danse)
	return true


func test_attacks_free() -> bool:
	var s = game(HIGH, [100, 690, 0, 0], ["wrath", "greed", "lust", "envy"])
	for k in Rules.FREE_KEYS:
		check("%s costs points before it, far behind" % k, not Rules.free_attack(s, 0, k))
	s.danse = true
	for k in Rules.FREE_KEYS:
		check("%s is free in it, leader or not" % k, Rules.free_attack(s, 0, k) and Rules.free_attack(s, 1, k))
	check("Charm is not free in it", not Rules.free_attack(s, 2, "charm"))
	return true


func test_two_turns_each() -> bool:
	# Player 2 goes from 600 to over 1000 in one roll: everyone still gets two turns
	var s = game([], [0, 1000, 0, 0])
	s.rng.queue.resize(80)
	s.rng.queue.fill(4)
	s.turn = 1
	s.seats[1].points = 680
	s.seats[1].dice = 8
	turn(s)
	check("on 1000 at once", s.seats[1].points == 1000 and s.danse)
	turn(s)
	turn(s)
	check("the first round's end does not end the match", s.phase == Rules.FATE and s.round_number == 2)
	for i in 4:
		turn(s)
	check("nor the second’s: Players 1 and 2 have had one turn (%s, phase %s, turn %d, round %d)" % [str(s.danse_turns), s.phase, s.turn, s.round_number], s.phase == Rules.FATE and s.danse_turns == [1, 1, 2, 2])
	for i in 4:
		check("still going before Player %d's second turn" % (i + 1), s.phase == Rules.FATE)
		turn(s)
	check("the third ends it", s.phase == Rules.OVER and s.danse_turns == [2, 2, 3, 3])
	return true


func test_final_round() -> bool:
	var s = game([], [1000, 0, 0, 0])
	s.danse = true
	s.danse_turns = [0, 0, 0, 0]
	check("two rounds to play is not the final round", not Rules.final_round(s) and Rules.danse_rounds_left(s) == 1)
	s.danse_turns = [1, 1, 1, 1]
	check("everyone's second turn to come this round is", Rules.final_round(s))
	s.danse_turns = [2, 1, 1, 0]
	check("one player short is not", not Rules.final_round(s))
	s.danse_turns = [2, 2, 2, 2]
	s.seats[0].points = 990
	check("nobody on 1000 is not", not Rules.final_round(s))
	# what it says is what happens
	for start in 4:
		var m = game([], [0, 0, 0, 0])
		m.rng.queue = []
		for i in 90:
			m.rng.queue.append(4)
		m.seats[start].points = 950
		m.turn = start
		var said := -1
		var ok := true
		for k in 30:
			Rules.roll(m)
			if Rules.final_round(m) and said < 0:
				said = m.round_number
			var r: int = m.round_number
			Rules.pass_turn(m)
			if m.phase == Rules.OVER:
				ok = said == r
				break
		check("Player %d on 1000 first: the match ends in the round final_round named" % (start + 1), ok and m.phase == Rules.OVER)
	return true


func test_starting_roll_owes_nothing() -> bool:
	var s = game([4, 4, 4], [600, 0, 0, 0])
	Rules.roll(s)
	check("the roll that starts it owes nothing", s.danse and not Rules.owes(s) and Rules.pass_turn(s))
	return true


## Player 1 on points, with n dice, has just fallen in it.
func fallen(points: int, n: int, faces := []):
	var s = game(faces if not faces.is_empty() else [1, 2, 3, 1, 2, 3].slice(0, n), [points, 800, 0, 0])
	s.seats[0].dice = n
	Rules.roll(s)
	return s


func test_pay_die() -> bool:
	var s = fallen(300, 4, [5, 1, 2, 3])
	var all: int = Rules.total_dice(s)
	check("a fall in it owes", Rules.owes(s))
	check("the turn cannot end unpaid", not Rules.pass_turn(s) and s.turn == 0)
	var r: Dictionary = Rules.pay_toll(s, "die")
	check("the last die of the roll goes", r.face == 3 and r.index == 3 and s.seats[0].last_roll == [5, 1, 2])
	check("it leaves the game, not to the supply", s.seats[0].dice == 3 and s.gone == 1 and Rules.total_dice(s) == all)
	check("points stay", s.seats[0].points == 300)
	check("paid once", Rules.pay_toll(s, "points").is_empty() and s.seats[0].points == 300)
	check("then the turn ends", Rules.pass_turn(s) and s.turn == 1)
	return true


func test_pay_points() -> bool:
	var s = fallen(300, 4)
	var r: Dictionary = Rules.pay_toll(s, "points")
	check("50 points go, the dice stay", r.lost == 50 and s.seats[0].points == 250 and s.seats[0].dice == 4 and s.seats[0].last_roll.size() == 4)
	check("then the turn ends", Rules.pass_turn(s))
	return true


func test_only_one_way() -> bool:
	var two = fallen(300, 2)
	check("2 dice: only the points", Rules.owes(two) and Rules.toll_block(two, "die") == "Every player has to keep at least 2 dice." and Rules.toll_block(two, "points") == "")
	check("... and the die is refused", Rules.pay_toll(two, "die").is_empty() and two.seats[0].dice == 2 and Rules.owes(two))
	var poor = fallen(40, 4)
	check("40 points: only a die", Rules.owes(poor) and Rules.toll_block(poor, "points") == "You don’t have 50 points." and Rules.toll_block(poor, "die") == "")
	check("... and the points are refused", Rules.pay_toll(poor, "points").is_empty() and poor.seats[0].points == 40)
	check("exactly 50 points can pay", Rules.toll_block(fallen(50, 2), "points") == "")
	return true


func test_neither_way() -> bool:
	var s = fallen(40, 2)
	check("neither: nothing is owed and the turn ends", s.seats[0].purgatory and not Rules.owes(s) and Rules.pass_turn(s))
	check("... and nothing is carried to the next player", not s.toll)
	return true


func test_borrowed_die() -> bool:
	var s = game([1, 2, 6, 3, 1], [300, 800, 0, 0])
	s.seats[0].dice = 5
	s.seats[0].held = 1
	s.loans = [{"owner": 1, "taker": 0, "left": 1, "fresh": false, "rolled": false, "via": "deal"}]
	Rules.roll(s)
	var r: Dictionary = Rules.pay_toll(s, "die")
	check("the borrowed die (the last) is not the one that goes", r.index == 3 and r.face == 3 and s.seats[0].last_roll == [1, 2, 6, 1])
	Rules.pass_turn(s)
	check("and it goes back to its owner", s.seats[1].dice == 4 and s.seats[0].dice == 3 and s.seats[0].held == 0)
	var t = game([1, 2, 3], [300, 800, 0, 0])
	t.seats[0].held = 1
	Rules.roll(t)
	check("2 dice of their own and a borrowed one: no die to pay with", Rules.toll_block(t, "die") != "")
	return true


func test_escape_costs_nothing() -> bool:
	var s = game([4, 4, 4], [300, 800, 0, 0])
	s.seats[0].purgatory = true
	Rules.roll(s)
	check("a failed escape owes nothing", s.seats[0].purgatory and not Rules.owes(s) and Rules.pass_turn(s))
	return true


func test_before_it_a_fall_is_free() -> bool:
	var s = game(LOW, [300, 690, 0, 0])
	s.seats[0].dice = 3
	Rules.roll(s)
	check("a fall before it owes nothing", s.seats[0].purgatory and not Rules.owes(s) and Rules.pass_turn(s))
	return true


func test_points_gone_after_the_fall() -> bool:
	# 55 points and 2 dice: the points are the only way, until Wrath's Spark of Rage takes 10 of them
	var s = game([1, 6, 1], [55, 800, 0], ["greed", "wrath", "lust"], {"fall_pct": 50})
	s.seats[0].dice = 2
	Rules.roll(s)
	check("owes 50 of 55", Rules.owes(s))
	check("... Spark of Rage takes 10", not Rules.use(s, "spark", {"by": 1, "target": 0, "index": 1}).is_empty() and s.seats[0].points == 45)
	check("... then nothing is owed, and the turn is not stuck", not Rules.owes(s) and Rules.pass_turn(s))
	return true


func test_cpu_price() -> bool:
	var early = fallen(300, 4)
	early.danse_turns = [1, 0, 0, 0]
	early.seats[1].points = 700
	early.round_number = 9
	check("a computer player with turns left keeps the die", Cpu.turns_left(early) >= 2.0 and Cpu.toll(early) == "points")
	var late = fallen(300, 4)
	late.danse_turns = [2, 2, 2, 2]
	late.seats[1].points = 1000
	check("... on its last turn gives the die", Cpu.turns_left(late) == 0.0 and Cpu.toll(late) == "die")
	check("... with 2 dice gives points", Cpu.toll(fallen(300, 2)) == "points")
	check("... with 40 points gives the die", Cpu.toll(fallen(40, 4)) == "die")
	return true


func test_cpu_turns_left() -> bool:
	var s = game([], [1000, 0, 0, 0])
	s.danse = true
	check("someone on 1000 with two turns each to come is not a computer player's last turn", Cpu.turns_left(s) == 1.0)
	s.danse_turns = [1, 1, 1, 1]
	check("... with one each to come it is", Cpu.turns_left(s) == 0.0)
	return true


## Whole matches between computer players: none sticks, every one ends as final_round says, no die is lost count of.
func test_cpu_matches() -> bool:
	var falls := 0
	var bad := ""
	for n in [2, 3, 4]:
		for seed in 60:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed
			var s = Rules.new_match(Config.merged({"seats": n}), rng)
			var dice: int = Rules.total_dice(s)
			var b := Cpu.bot()
			var turns := 0
			while s.phase != Rules.OVER and turns < 400:
				turns += 1
				var gone: int = s.gone
				if not Cpu.play_turn(s, b):
					bad = "seats %d seed %d stuck on turn %d" % [n, seed, turns]
					break
				falls += 1 if s.gone > gone else 0
			if bad == "" and (s.phase != Rules.OVER or s.danse_turns.min() < 2 or Rules.total_dice(s) != dice):
				bad = "seats %d seed %d: phase %s, turns %s, dice %d of %d" % [n, seed, s.phase, str(s.danse_turns), Rules.total_dice(s), dice]
			if bad != "":
				break
	check("180 computer matches end, with 2 turns each and every die counted %s" % bad, bad == "" and falls > 0)
	return true


func test_plain() -> bool:
	var s = fallen(300, 4)
	var d: Dictionary = s.to_plain()
	var back = State.new()
	check("an owed price is saved and comes back", back.from_plain(d) == "" and back.toll and back.danse and back.danse_turns == s.danse_turns)
	return true

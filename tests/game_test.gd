## Step 1 rules core (docs/step1-rules.md): setup, the Fate Phase, Purgatory, buying dice, the 0 floor, the win check.
## godot --headless --path . --script res://tests/game_test.gd
extends SceneTree

const Config = preload("res://game/config.gd")
const Rules = preload("res://game/rules.gd")
const Sins = preload("res://game/sins.gd")

var _fails := 0


## A scripted random source: hands out the queued numbers in order.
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


const SINS := ["", "", "", ""]   # no Sins: the base rules alone


## A match with scripted dice and no Sins (so no number is spent on the deal, and no ability acts).
func game(faces: Array, over := {}):
	return Rules.new_match(Config.merged(OPEN.merged(over, true)), Faces.new(faces), SINS)


## Stage 11d1: round 1 is roll and buy only (cfg.abilities_round 2). The tests of single abilities use them from the first
## turn, so they play with abilities open from round 1; test_round_two plays the rule as built, as the whole matches do.
## Their dice are scripted for 3 dice a player, so they play without the last-place die too (tests/last_die_test.gd); the
## whole matches play it as built. The same for Danse Macabre (tests/danse_rules_test.gd has its rules): the tests here of how a
## round ends the match put a player on 1000 and play that round alone.
const NO_DANSE := {"danse_at": 1000000, "danse_turns": 0}
const OPEN := {"abilities_round": 1, "last_die_every": 0, "danse_at": 1000000, "danse_turns": 0}


func _init() -> void:
	test_setup()
	test_sins_dealt()
	test_scoring_roll()
	test_into_purgatory()
	test_purgatory_stay_and_escape()
	test_escape_roll_all_low()
	test_two_dice()
	test_buy()
	test_buy_limits()
	test_floor()
	test_win()
	test_win_only_on_your_own_fate_phase()
	test_final_round()
	test_free_attacks()
	test_whisper_rest()
	test_one_a_turn()
	test_turn_order()
	test_round_two()
	test_once_a_turn()
	test_spark()
	test_strike()
	test_tribute()
	test_deal()
	test_whisper()
	test_whisper_best()
	test_charm()
	test_glance()
	test_grasp()
	test_hubris()
	test_superiority()
	test_feast()
	test_bite()
	test_drip()
	test_aura()
	test_two_players()
	test_full_match()
	test_small_tables()
	test_grasp_dead_end()
	test_no_target_dead_end()
	test_cards()
	test_fall_share()
	test_bite_lead()
	test_feast_gone()
	test_whisper_save()
	test_spark_two()
	print("game_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func test_setup() -> void:
	var s = game([])
	check("4 seats", s.seats.size() == 4)
	var ok := true
	for p in s.seats:
		ok = ok and p.points == 0 and p.dice == 3 and not p.purgatory and p.last_roll.is_empty()
	check("everyone starts at 0 points with 3 dice, free, nothing rolled", ok)
	check("6 spare dice in the supply", s.supply == 6)
	check("18 dice in all at a table of 4", Rules.total_dice(s) == 18)
	check("6 spare dice at any table size", Rules.new_match(Config.merged({"seats": 7}), Faces.new([]), ["", "", "", "", "", "", ""]).supply == 6)
	check("seat 0 starts, in the Fate Phase", s.turn == 0 and s.phase == Rules.FATE and s.round_number == 1)
	check("no winner yet", s.winner == -1)


func test_sins_dealt() -> void:
	var rng := RandomNumberGenerator.new()
	var seen := {}
	var ok := true
	for seed_value in 200:
		rng.seed = seed_value
		var s = Rules.new_match(Config.merged({}), rng)
		var mine := {}
		for p in s.seats:
			ok = ok and Config.SINS.has(p.sin)
			mine[p.sin] = true
			seen[p.sin] = true
		ok = ok and mine.size() == 4
	check("each seat is dealt a different Sin", ok)
	check("all seven Sins get dealt over 200 matches (%d seen)" % seen.size(), seen.size() == 7)
	rng.seed = 11
	var a = Rules.new_match(Config.merged({}), rng)
	rng.seed = 11
	var b = Rules.new_match(Config.merged({}), rng)
	var same := true
	for i in 4:
		same = same and a.seats[i].sin == b.seats[i].sin
	check("the same seed deals the same Sins", same)


func test_scoring_roll() -> void:
	var s = game([4, 5, 6])
	var r: Dictionary = Rules.roll(s)
	check("4, 5, 6 scores 150", s.seats[0].points == 150 and r.scored == 150)
	check("the roll stays on the seat", s.seats[0].last_roll == [4, 5, 6] and s.seats[0].last_score == 150)
	check("a scoring roll goes on to the Gambit Phase", s.phase == Rules.GAMBIT and s.turn == 0)
	s = game([1, 2, 6])
	Rules.roll(s)
	check("1, 2 and 3 score nothing: 1, 2, 6 scores 60", s.seats[0].points == 60)
	check("one roll a turn: a second roll is refused", Rules.roll(s).is_empty() and s.seats[0].points == 60)


func test_into_purgatory() -> void:
	var s = game([1, 2, 3])
	var r: Dictionary = Rules.roll(s)
	check("all dice 1-3: Purgatory, 0 scored", s.seats[0].purgatory and s.seats[0].points == 0 and r.purgatory and r.scored == 0)
	check("the turn is over: only passing is left", s.phase == Rules.END and s.turn == 0)
	check("no buying in Purgatory", Rules.max_buy(s) == 0 and not Rules.buy(s, 1))
	Rules.pass_turn(s)
	check("passing hands the turn to seat 1", s.turn == 1 and s.phase == Rules.FATE)


func test_purgatory_stay_and_escape() -> void:
	# the escape setting at two (the rule before 0.26.0), so the setting stays tested; one low die is the rule now (below)
	# seat 0: into Purgatory; seats 1-3 roll 4,4,4; seat 0: one low (stays); round again; seat 0: two lows (free)
	var s = game([1, 1, 1,  4, 4, 4,  4, 4, 4,  4, 4, 4,  2, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 3, 5], {"escape_lows": 2})
	Rules.roll(s)
	Rules.pass_turn(s)
	for i in 3:
		Rules.roll(s)
		Rules.pass_turn(s)
	var r: Dictionary = Rules.roll(s)
	var p = s.seats[0]
	check("one die showing 1-3 does not free you", p.purgatory and r.purgatory and not r.escaped)
	check("a failed escape scores nothing, even with two 6s", p.points == 0 and r.scored == 0 and p.last_score == 0)
	check("a failed escape ends the turn", s.phase == Rules.END and not Rules.buy(s, 1))
	check("the failed escape roll is the roll left on screen", p.last_roll == [2, 6, 6])
	Rules.pass_turn(s)
	for i in 3:
		Rules.roll(s)
		Rules.pass_turn(s)
	r = Rules.roll(s)
	check("two dice showing 1-3 free you", not p.purgatory and r.escaped)
	check("once free you score the roll’s 4s, 5s and 6s: 3, 3, 5 scores 50", p.points == 50 and r.scored == 50)
	check("and you play on into the Gambit Phase", s.phase == Rules.GAMBIT and s.turn == 0)
	# 0.26.0 (Ben, 2026-11-29): one die showing 1-3 frees you
	s = game([1, 1, 1,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 5, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  2, 6, 6])
	check("as built, one low die frees you", int(s.cfg.escape_lows) == 1)
	play(s, 4)
	r = Rules.roll(s)
	check("no die showing 1-3: you stay in, and score nothing", s.seats[0].purgatory and r.scored == 0 and s.phase == Rules.END)
	play(s, 0)
	Rules.pass_turn(s)
	play(s, 3)
	r = Rules.roll(s)
	check("one die showing 1-3 frees you: 2, 6, 6 scores 120", not s.seats[0].purgatory and r.escaped and r.scored == 120)


func test_escape_roll_all_low() -> void:
	var s = game([1, 1, 1,  1, 2, 3])
	s.seats[0].purgatory = true
	Rules.roll(s)
	check("the escape roll is never checked for Purgatory: 1, 1, 1 frees you", not s.seats[0].purgatory and s.phase == Rules.GAMBIT)


func test_two_dice() -> void:
	var s = game([1, 3,  2, 5,  3, 2], {"escape_lows": 2})
	s.seats[0].dice = 2
	s.supply += 1
	Rules.roll(s)
	check("2 dice, both 1-3: Purgatory", s.seats[0].purgatory)
	s.phase = Rules.FATE
	Rules.roll(s)
	check("2 dice in Purgatory, one low: still in", s.seats[0].purgatory and s.phase == Rules.END)
	s.phase = Rules.FATE
	Rules.roll(s)
	check("2 dice in Purgatory, both low: free", not s.seats[0].purgatory and s.phase == Rules.GAMBIT)


func test_buy() -> void:
	var s = game([6, 6, 6])
	Rules.roll(s)
	var p = s.seats[0]
	check("180 points could pay for 9 dice, but only one die a turn", Rules.max_buy(s) == 1)
	check("buying 2 dice at once is refused, and nothing changes", not Rules.buy(s, 2) and p.points == 180 and p.dice == 3 and s.supply == 6)
	check("buying 1 die", Rules.buy(s, 1))
	check("costs 50: 180 - 50 = 130", p.points == 130)
	check("the die comes from the supply: 4 dice, supply 5", p.dice == 4 and s.supply == 5)
	check("still 18 dice in all", Rules.total_dice(s) == 18)
	check("no second die in the same turn", Rules.max_buy(s) == 0 and not Rules.buy(s, 1) and p.dice == 4 and p.points == 130)
	Rules.pass_turn(s)
	play(s, 3)
	Rules.roll(s)
	check("on the next turn one die can be bought again", Rules.max_buy(s) == 1 and Rules.buy(s, 1) and p.dice == 5)
	s = sg(["gluttony", "", "", ""], [6, 6, 6])
	rolled(s)
	p = s.seats[0]
	# Stage 11d1c (Ben's card "Both (Rec.)"): no die bought on a turn you Feast, either way round
	check("after a Feast no die can be bought that turn", not Rules.use(s, "feast", {"index": 0}).is_empty() and p.dice == 2 and Rules.fed_this_turn(s, 0) and Rules.max_buy(s) == 0 and not Rules.buy(s, 1) and p.dice == 2 and p.points == 180 + 70)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("on the next turn (Feast resting) a die can be bought again", not Rules.fed_this_turn(s, 0) and Rules.max_buy(s) == 1 and Rules.buy(s, 1) and p.dice == 3)
	s = sg(["gluttony", "", "", ""], [6, 6, 6])
	rolled(s)
	p = s.seats[0]
	check("after a die bought, Feast is refused that turn, and says why", Rules.buy(s, 1) and Rules.block(s, "feast", {"index": 0}) == Rules.BOUGHT_NO_FEAST and Rules.block(s, "feast") == Rules.BOUGHT_NO_FEAST
		and Rules.use(s, "feast", {"index": 0}).is_empty() and p.dice == 4 and s.gone == 0)
	# a Feast copied by Jealous Grasp is a Feast for this rule
	s = sg(["gluttony", "envy", "", ""], [6, 4, 1,  6, 5, 4])
	rolled(s)
	Rules.use(s, "feast", {"index": 0})
	Rules.pass_turn(s)
	Rules.add_points(s, 1, 400)
	rolled(s)
	check("Envy copies Feast: no die can be bought that turn", not Rules.use(s, "grasp", {"key": "feast", "index": 0}).is_empty() and Rules.fed_this_turn(s, 1) and Rules.max_buy(s) == 0 and not Rules.buy(s, 1))
	s = sg(["gluttony", "envy", "", ""], [6, 4, 1,  6, 5, 4])
	rolled(s)
	Rules.use(s, "feast", {"index": 0})
	Rules.pass_turn(s)
	Rules.add_points(s, 1, 400)
	rolled(s)
	check("Envy bought a die: copying Feast is refused, and says why", Rules.buy(s, 1) and Rules.block(s, "grasp", {"key": "feast", "index": 0}) == Rules.BOUGHT_NO_FEAST and Rules.use(s, "grasp", {"key": "feast", "index": 0}).is_empty())
	s = game([6, 6, 6])
	Rules.roll(s)
	p = s.seats[0]
	Rules.buy(s, 1)
	check("the last roll does not change when you buy", p.last_roll == [6, 6, 6])


func test_buy_limits() -> void:
	var s = game([6, 5, 1])
	check("no buying before you roll", not Rules.buy(s, 1))
	Rules.roll(s)
	check("110 points could pay for 2, but only one die a turn", Rules.max_buy(s) == 1)
	check("a die you cannot pay for is refused, and nothing changes", not Rules.buy(s, 3) and s.seats[0].points == 110 and s.seats[0].dice == 3 and s.supply == 6)
	check("buying 0 or fewer is refused", not Rules.buy(s, 0) and not Rules.buy(s, -1))
	s.supply = 1
	check("an empty supply limits the buy", Rules.max_buy(s) == 1 and not Rules.buy(s, 2) and Rules.buy(s, 1))
	check("nothing left to buy", s.supply == 0 and Rules.max_buy(s) == 0 and not Rules.buy(s, 1))


func test_floor() -> void:
	var s = game([])
	s.seats[2].points = 30
	check("losing 50 from 30 loses 30", Rules.add_points(s, 2, -50) == -30)
	check("points stop at 0", s.seats[2].points == 0)
	check("gaining works as written", Rules.add_points(s, 2, 70) == 70 and s.seats[2].points == 70)


## The end of the match (Ben, 2026-11-28, 0.25.0): no win on the spot; at the end of a round the highest score of 1000
## or more, out of Purgatory, wins; a tie for it is a draw (Stage 10b; it went to the later seat before); if no one
## qualifies, play goes on.
func test_win() -> void:
	var s = game([6, 1, 1])
	s.seats[0].points = 940
	Rules.roll(s)
	check("ending your Fate Phase on 1000 is not a win on the spot: the turn goes on", s.winner == -1 and s.phase == Rules.GAMBIT and s.seats[0].points == 1000)
	check("the final round: seat 0 would win if the round ended now", Rules.final_leader(s) == 0 and not Rules.final_tied(s))
	check("seat 0’s turn goes on: it can still buy", Rules.max_buy(s) == 1)
	Rules.pass_turn(s)
	play(s, 3)
	check("at the end of the round, after seat 3’s turn, seat 0 wins with 1000", s.winner == 0 and s.phase == Rules.OVER and s.turn == 3 and s.draw.is_empty())
	check("nothing more can happen", Rules.roll(s).is_empty() and not Rules.buy(s, 1) and not Rules.pass_turn(s) and s.turn == 3)
	s = game([5, 1, 1])
	s.seats[0].points = 940
	Rules.roll(s)
	check("990 starts no final round", s.winner == -1 and Rules.final_leader(s) == -1)


func test_final_round() -> void:
	# the seats here jump from 940 or 900 past 500 and 750 on one roll: the Master's tithe (test_tithe) is off, so the
	# scripted dice are the rolls'
	var off := {}
	# seat 0 reaches 1000; seat 2 passes it later in the same round: seat 2 wins
	var s = game([6, 1, 1,  1, 1, 4,  6, 6, 6,  1, 1, 4], off)
	s.seats[0].points = 940
	s.seats[2].points = 900
	play(s, 3)
	check("a later seat with a higher score takes the lead in the final round", Rules.final_leader(s) == 2 and s.winner == -1)
	play(s)
	check("and wins at the end of the round, 1080 to 1000", s.winner == 2 and s.seats[2].points == 1080)
	# a tie for the highest score is a draw (Stage 10b, Ben 2026-12-07): shared, no winner
	s = game([6, 1, 1,  1, 1, 4,  6, 1, 1,  1, 1, 4], off)
	s.seats[0].points = 940
	s.seats[2].points = 940
	play(s, 3)
	check("a tie in the final round: the later seat holds the score, and it is tied", Rules.final_leader(s) == 2 and Rules.final_tied(s) and Rules.final_draw(s) == [0, 2])
	play(s)
	check("the round ends in a draw at 1000: seats 0 and 2 share it, no winner", s.winner == -1 and s.phase == Rules.OVER and s.draw == [0, 2])
	check("nothing more can happen after a draw", Rules.roll(s).is_empty() and not Rules.buy(s, 1) and not Rules.pass_turn(s))
	# a tie below the top is no draw: the higher score wins
	s = game([6, 1, 1,  6, 1, 1,  6, 6, 1,  1, 1, 4], off)
	s.seats[0].points = 940
	s.seats[1].points = 940
	s.seats[2].points = 940
	play(s, 4)
	check("two seats tied on 1000 under a third on 1060: no draw, the 1060 wins", s.winner == 2 and s.draw.is_empty())
	# a seat in Purgatory on the same score does not share it
	s = game([6, 1, 1,  1, 1, 4,  1, 1, 1,  1, 1, 4], off)
	s.seats[0].points = 940
	s.seats[2].points = 1000
	play(s, 4)
	check("a tie with a seat that fell into Purgatory is no draw: seat 0 wins", s.winner == 0 and s.draw.is_empty() and s.seats[2].purgatory)
	# three-way draw
	s = game([6, 1, 1,  6, 1, 1,  6, 1, 1,  1, 1, 4], off)
	for i in 3:
		s.seats[i].points = 940
	play(s, 4)
	check("three seats tied on 1000: a three-way draw", s.winner == -1 and s.draw == [0, 1, 2])
	# the round's last seat reaches 1000: the match ends at once, at the end of that turn
	s = game([4, 1, 1,  4, 1, 1,  4, 1, 1,  6, 1, 1], off)
	s.seats[3].points = 940
	play(s, 3)
	Rules.roll(s)
	check("the last seat reaches 1000: no win until its turn ends", s.winner == -1 and s.phase == Rules.GAMBIT)
	Rules.pass_turn(s)
	check("its turn ends the round and the match", s.winner == 3 and s.phase == Rules.OVER)
	# the leader drops below 1000 before the round ends: no one qualifies, play goes on
	s = game([6, 1, 1,  4, 1, 1,  4, 1, 1,  4, 1, 1], off)
	s.seats[0].points = 940
	Rules.roll(s)
	Rules.pass_turn(s)
	Rules.add_points(s, 0, -50)
	play(s, 3)
	check("below 1000 at the end of the round: no winner, play goes on into round 2", s.winner == -1 and s.round_number == 2 and s.turn == 0 and s.phase == Rules.FATE)
	# 2 players: the same rule
	s = Rules.new_match(Config.merged({"abilities_round": 1, "seats": 2}.merged(NO_DANSE)), Faces.new([6, 1, 1,  4, 1, 1]), ["", ""])
	s.seats[0].points = 940
	play(s)
	check("2 players: 1000 is not a win on the spot", s.winner == -1 and Rules.final_leader(s) == 0)
	play(s)
	check("2 players: the round ends after the second seat, seat 0 wins", s.winner == 0)


## 0.26.0 (Ben, 2026-11-29): Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite are free in the final round
## and for a player within 150 of the leader who is not the leader. Cut a Deal is never free.
func test_free_attacks() -> void:
	var s = sg(["wrath", "", "", ""], [4, 1, 1])
	Rules.add_points(s, 0, 360)
	Rules.add_points(s, 1, 500)
	rolled(s)
	check("140 behind the leader and not the leader: Vengeful Strike is free", Rules.free_attack(s, 0, "strike") and Rules.cost_now(s, 0, "strike") == 0)
	var r: Dictionary = Rules.use(s, "strike", {"target": 1, "choice": "points"})
	check("a free Strike costs nothing and says so", r.get("free", false) and s.seats[0].points == 400 and s.seats[1].points == 450)
	check("the leader pays as usual", not Rules.free_attack(s, 1, "strike") and not Rules.free_attack(s, 1, "bite"))
	check("Cut a Deal and the Tier 1 abilities are never free", not Rules.free_attack(s, 0, "deal") and not Rules.free_attack(s, 0, "spark") and not Rules.free_attack(s, 0, "charm"))
	s = sg(["gluttony", "", "", ""], [4, 1, 1], {"danse_at": 700})
	Rules.add_points(s, 0, 300)
	Rules.add_points(s, 1, 690)
	rolled(s)
	check("more than 150 behind: Voracious Bite costs 20", not Rules.free_attack(s, 0, "bite") and Rules.cost_now(s, 0, "bite") == 20)
	Rules.add_points(s, 1, 300)
	Rules.danse_check(s)
	check("in Danse Macabre it is free for everyone, the leader too", s.danse and Rules.free_attack(s, 0, "bite") and Rules.free_attack(s, 1, "superiority"))
	r = Rules.use(s, "bite", {"target": 1})
	check("a free Bite pays nothing and, 650 behind, steals the most, 50", r.get("free", false) and s.seats[0].points == 390 and s.seats[1].points == 940)
	s = sg(["sloth", "", "", ""], [4, 1, 1])
	Rules.add_points(s, 0, 360)
	Rules.add_points(s, 1, 500)
	rolled(s)
	r = Rules.use(s, "aura", {"target": 1})
	check("a free Lethargic Aura: the 10 is gained, the 30 not paid", r.get("free", false) and s.seats[0].points == 360 + 40 + 40 + 10)


## 0.27.0 (Ben, 2026-11-29): one ability a turn in all; Entangling Allure only on two players who share a die value;
## Green-Eyed Glance takes the highest die itself, and in Purgatory a low one.
func test_one_a_turn() -> void:
	# one ability a turn: Pride declares Hubris, then cannot arm Superiority
	var s = sg(["pride", "", "", ""], [6, 1, 1])
	Rules.add_points(s, 0, 400)
	Rules.use(s, "hubris")
	rolled(s)
	check("after Hubris, Superiority is refused: one ability a turn", Rules.block(s, "superiority") == Rules.ONE_A_TURN and Rules.use(s, "superiority").is_empty())
	check("buying a die is not an ability", Rules.buy(s, 1))
	# Gluttony: Feast, then no Bite
	s = sg(["gluttony", "", "", ""], [6, 4, 1])
	Rules.add_points(s, 0, 400)
	rolled(s)
	Rules.use(s, "feast", {"index": 0})
	check("after Feast, Voracious Bite is refused", Rules.block(s, "bite", {"target": 1}) == Rules.ONE_A_TURN)
	# Envy: a Jealous Grasp copy is the one
	s = sg(["sloth", "envy", "", ""], [4, 1, 1,  4, 1, 1])
	play(s)
	Rules.add_points(s, 1, 400)
	rolled(s)
	Rules.use(s, "grasp", {"key": "drip"})
	check("a Jealous Grasp copy uses the turn’s one ability", Rules.block(s, "glance") != "" and not s.seats[1].used.is_empty() and Rules.block(s, "grasp") == "Already used this turn.")
	# Wrath's Spark of Rage on another player's turn does not use Wrath's one
	s = sg(["wrath", "", "", ""], [4, 4, 1,  6, 5, 1,  2])
	Rules.add_points(s, 0, 400)
	rolled(s)
	Rules.use(s, "strike", {"target": 1, "choice": "points"})
	Rules.pass_turn(s)
	rolled(s)
	check("Spark of Rage on Player 2’s turn is allowed after Wrath used Vengeful Strike on Wrath’s own", not Rules.use(s, "spark", {"by": 0, "target": 1, "index": 0}).is_empty())
	# Glance in Purgatory takes a low die, and so frees you
	s = sg(["", "envy", "", ""], [6, 3, 1,  1, 1, 1,  4, 4, 4,  4, 4, 4,  6, 3, 1,  5, 6])
	play(s)
	Rules.roll(s)
	check("Envy into Purgatory", s.seats[1].purgatory)
	Rules.pass_turn(s)
	play(s, 3)
	check("in Purgatory Glance may be used", Rules.block(s, "glance") == "")
	var r: Dictionary = Rules.use(s, "glance")
	check("and takes the highest low die shown, the 3", r.get("face", 0) == 3)
	r = Rules.roll(s)
	check("the copied low die frees Envy, and the 5 and 6 score 110", not s.seats[1].purgatory and r.escaped and r.scored == 110)
	s = sg(["", "envy", "", ""], [6, 5, 4,  1, 1, 1])
	play(s)
	Rules.roll(s)
	Rules.pass_turn(s)
	play(s, 3)
	check("in Purgatory with no low die on the table Glance is off, and says why", Rules.block(s, "glance") == "No die showing 1,\u00a02,\u00a0or\u00a03 to copy.")


## 0.26.0 (Ben, 2026-11-29): Whisper of Desire is not used on two of Lust's turns running.
func test_whisper_rest() -> void:
	var s = sg(["lust", "", "", ""], [2, 4, 4,  6, 6, 6,  6, 6, 6,  6, 6, 6,  2, 4, 4,  6, 6, 6,  6, 6, 6,  6, 6, 6,  2, 4, 4,  6, 6, 6,  6, 6, 6,  6, 6, 6,  2, 4, 4])
	play(s)
	play(s, 3)
	Rules.roll(s)
	check("Lust stops before scoring when a swap is there", s.phase == Rules.SWAP)
	var r: Dictionary = Rules.use(s, "whisper", {"mine": 0, "target": 1, "theirs": 0})
	check("a swap", r.get("ok", false))
	Rules.pass_turn(s)
	play(s, 3)
	Rules.roll(s)
	check("on Lust’s next turn the roll is scored at once: Whisper rests", s.phase != Rules.SWAP and Rules.block(s, "whisper") != "")
	Rules.pass_turn(s)
	play(s, 3)
	Rules.roll(s)
	check("and on the turn after it is open again", s.phase == Rules.SWAP and Rules.block(s, "whisper", {"mine": 0, "target": 1, "theirs": 0}) == "")
	check("the card says so", Sins.card("whisper").text.contains("You can’t use it two turns in a row"))


func test_win_only_on_your_own_fate_phase() -> void:
	# points reached outside a roll count at the end of the round, like any other
	var s = game([4, 4, 4,  1, 1, 1,  4, 4, 4,  4, 4, 4])
	Rules.add_points(s, 1, 1000)
	play(s)
	Rules.roll(s)
	check("1000 points and a roll into Purgatory: out of the running", s.winner == -1 and s.phase == Rules.END and s.seats[1].purgatory and Rules.final_leader(s) == -1)
	play(s, 3)
	check("no one out of Purgatory on 1000 at the end of the round: play goes on", s.winner == -1 and s.round_number == 2)
	s = game([4, 4, 4,  5, 1, 1,  4, 4, 4,  4, 4, 4])
	Rules.add_points(s, 1, 1000)
	play(s, 4)
	check("free with 1000 at the end of the round: you win", s.winner == 1)
	# Purgatory at 1000, then the escape roll frees you: you are back in the running
	s = game([4, 4, 4,  1, 1, 1,  4, 4, 4,  4, 4, 4,  4, 4, 4,  1, 1, 5,  4, 4, 4,  4, 4, 4])
	Rules.add_points(s, 1, 1000)
	play(s, 4)
	check("in Purgatory at the end of round 1: no win", s.winner == -1 and s.seats[1].purgatory)
	play(s, 4)
	check("freed in round 2 with 1000 or more: wins at its end", s.winner == 1 and not s.seats[1].purgatory)


func test_turn_order() -> void:
	var s = game([4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 4, 4])
	check("no passing before you roll", not Rules.pass_turn(s) and s.turn == 0)
	var order := []
	for i in 4:
		order.append(s.turn)
		Rules.roll(s)
		Rules.pass_turn(s)
	check("turns go round in seat order", order == [0, 1, 2, 3])
	check("then back to seat 0, round 2", s.turn == 0 and s.round_number == 2)


## A match with these Sins and scripted dice (past the script every die shows 4: a roll of three scores 120).
func sg(sins: Array, faces: Array = [], over := {}):
	return Rules.new_match(Config.merged(OPEN.merged(over, true)), Faces.new(faces), sins)




## The player whose turn it is rolls (Lust scores without swapping) and passes; n times.
func play(s, n := 1) -> void:
	for i in n:
		Rules.roll(s)
		if s.phase == Rules.SWAP:
			Rules.settle(s)
		Rules.pass_turn(s)


## Rolls for the player whose turn it is and stops in their Gambit Phase.
func rolled(s) -> void:
	Rules.roll(s)
	if s.phase == Rules.SWAP:
		Rules.settle(s)


## Stage 11d1 (Ben's card "Abilities open from round 2 (Rec.)", and 11c's "both abilities open in round 2"): round 1 is
## roll and buy only; from round 2 both abilities work, whatever the points (the 350-point gate is gone).
func test_round_two() -> void:
	var s = Rules.new_match(Config.merged({}), Faces.new([6, 6, 6,  1, 1, 1]), ["gluttony", "greed", "sloth", "wrath"])
	check("abilities open in round 2 as built", int(Config.DEFAULTS.abilities_round) == 2 and not Config.DEFAULTS.has("tier2_at"))
	rolled(s)
	check("round 1: Feast and Bite are refused, and say why", Rules.block(s, "feast", {"index": 0}) == Rules.asleep_text(s.cfg)
		and Rules.block(s, "bite") == Rules.asleep_text(s.cfg) and Rules.use(s, "feast", {"index": 0}).is_empty())
	check("round 1: buying is allowed", Rules.buy(s, 1))
	Rules.pass_turn(s)
	rolled(s)
	Rules.pass_turn(s)
	var r: Dictionary = Rules.roll(s)
	check("round 1: Slow Drip pays nothing (the Sins sleep)", not r.drip and r.scored == 120 and s.seats[2].points == 120)
	Rules.pass_turn(s)
	rolled(s)
	check("round 1: Spark of Rage on another turn is refused", Rules.block(s, "spark", {"by": 3, "target": 0, "index": 0}) == Rules.asleep_text(s.cfg))
	Rules.pass_turn(s)
	check("round 2 begins", s.round_number == 2)
	rolled(s)
	check("round 2: Voracious Bite opens at %d points, no gate" % s.seats[0].points, s.seats[0].points < 350 and Rules.block(s, "bite", {"target": 1}) == "")
	check("round 2: so does Feast", Rules.block(s, "feast", {"index": 0}) == "")
	check("at most once a turn", not Rules.use(s, "bite", {"target": 1}).is_empty() and Rules.block(s, "bite", {"target": 2}) == "Already used this turn.")
	s = sg(["gluttony", "", "", ""])
	rolled(s)
	Rules.add_points(s, 0, -1000)
	Rules.add_points(s, 0, 10)
	Rules.add_points(s, 1, 500)   # more than 150 behind the leader: Voracious Bite is not free (0.26.0)
	check("you cannot pay a cost you do not have", Rules.block(s, "bite", {"target": 2}).contains("You need 20 points") and Rules.use(s, "bite", {"target": 2}).is_empty() and s.seats[0].points == 10)
	check("another Sin’s ability is refused", Rules.use(s, "aura", {"target": 1}).is_empty() and Rules.use(s, "nonsense").is_empty())


## Ben, 2026-11-25: every ability at most once per turn by the player whose turn it is.
func test_once_a_turn() -> void:
	# each ability with a button: used once, then refused with the reason, then free again on the next turn
	var cases := [["wrath", "spark", {"target": 1, "index": 0}], ["wrath", "strike", {"target": 1, "choice": "points"}],
		["greed", "deal", {"target": 1, "choice": "points"}], ["lust", "charm", {"target": 1}],
		["envy", "grasp", {"key": "feast", "index": 0}], ["pride", "superiority", {}], ["gluttony", "feast", {"index": 0}],
		["gluttony", "bite", {"target": 1}], ["sloth", "aura", {"target": 1}]]
	var bad := []
	for c in cases:
		var s = sg([c[0], "", "", ""])
		for i in 4:
			Rules.add_points(s, i, 400)
			s.seats[i].dice = 4
			s.seats[i].last_roll = [6, 5, 4, 4]
		s.supply = 2
		s.t1_log.append({"turn": 0, "key": "feast"})
		rolled(s)
		var first: Dictionary = Rules.use(s, c[1], c[2])
		var why: String = Rules.block(s, c[1])
		var second: Dictionary = Rules.use(s, c[1], c[2])
		Rules.pass_turn(s)
		play(s, 3)
		s.t1_log.append({"turn": s.turn_count, "key": "spark"})
		rolled(s)
		var again: String = Rules.block(s, c[1])
		if first.is_empty() or why != "Already used this turn." or not second.is_empty() or again == "Already used this turn.":
			bad.append("%s (%s / %s)" % [c[1], why, again])
	check("each ability: once, then ‘Already used this turn.’, then free on the next turn (wrong: %s)" % ", ".join(bad), bad.is_empty())
	# before the roll, and before scoring
	var s = sg(["pride", "", "", ""])
	Rules.use(s, "hubris")
	check("Hubris twice before one roll", Rules.block(s, "hubris") == "Already used this turn." and Rules.use(s, "hubris").is_empty())
	s = sg(["", "envy", "", ""], [6, 1, 1])
	play(s)
	Rules.use(s, "glance", {"target": 0, "index": 0})
	check("Green-Eyed Glance twice before one roll", Rules.block(s, "glance") == "Already used this turn." and s.seats[1].glance == 5)
	s = sg(["", "lust", "", ""], [6, 5, 1,  1, 2, 4])
	play(s)
	Rules.roll(s)
	Rules.use(s, "whisper", {"mine": 0, "target": 0, "theirs": 0})
	check("Whisper of Desire is used for the turn", s.seats[1].used.has("whisper"))
	# a copy counts as a use of that ability by the player whose turn it is
	s = sg(["wrath", "envy", "", ""], [6, 6, 1])
	rolled(s)
	Rules.pass_turn(s)
	Rules.add_points(s, 1, 400)
	s.t1_log.append({"turn": s.turn_count, "key": "spark"})
	rolled(s)
	check("a copied ability is marked used for the copier’s turn", not Rules.use(s, "grasp", {"key": "spark", "target": 0, "index": 0}).is_empty() and s.seats[1].used.has("spark") and s.seats[1].used.has("grasp"))
	# Wrath's Spark of Rage on another player's turn is not a use on Wrath's own turn
	s = sg(["wrath", "", "", ""], [4, 4, 4,  6, 6, 1])
	play(s)
	Rules.roll(s)
	check("Spark of Rage out of turn stays once a round", not Rules.use(s, "spark", {"by": 0, "target": 1, "index": 0}).is_empty() and Rules.block(s, "spark", {"by": 0, "target": 1, "index": 1}) == "Once a round." and not s.seats[0].used.has("spark"))
	Rules.pass_turn(s)
	play(s, 2)
	rolled(s)
	check("and on Wrath’s next turn it can be used", Rules.block(s, "spark", {"target": 1, "index": 1}) == "")
	# not the same target twice running still holds
	s = sg(["gluttony", "", "", ""])
	Rules.add_points(s, 0, 400)
	Rules.add_points(s, 1, 100)
	rolled(s)
	Rules.use(s, "bite", {"target": 1})
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("not the same target twice running still holds", Rules.block(s, "bite", {"target": 1}) == "You can’t pick the same player twice in a row." and Rules.block(s, "bite", {"target": 2}) == "")


func test_spark() -> void:
	# Wrath 4,4,4; seat 1 rolls 6,5,1 (110); the 6 is rerolled to a 2
	var s = sg(["wrath", "", "", ""], [4, 4, 4,  6, 5, 1,  2])
	play(s)
	Rules.roll(s)
	check("Spark of Rage needs a die showing 5 or 6", Rules.block(s, "spark", {"by": 0, "target": 1, "index": 2}) != "" and Rules.use(s, "spark", {"by": 0, "target": 1, "index": 2}).is_empty())
	var r: Dictionary = Rules.use(s, "spark", {"by": 0, "target": 1, "index": 0})
	check("Spark of Rage, out of turn: the 6 is rerolled", r.get("ok", false) and r.was == 6 and r.face == 2 and s.seats[1].last_roll == [2, 5, 1])
	check("it came up 1-3: they score 0 for it and lose 10 (110 - 60 - 10 = 40)", s.seats[1].points == 40 and r.change == -60 and r.lost == 10 and s.seats[1].last_score == 50)
	check("at most once a round", Rules.block(s, "spark", {"by": 0, "target": 1, "index": 1}) == "Once a round.")
	play(s, 3)
	# Wrath's own turn: a new round; the 5 is rerolled to the script's end, a 4
	rolled(s)
	r = Rules.use(s, "spark", {"target": 1, "index": 1})
	check("a new round at Wrath’s turn: the 5 is rerolled to a 4, which scores 40 in its place", r.get("ok", false) and r.face == 4 and r.change == -10 and r.lost == 0)
	check("on Wrath’s own turn it is used once", s.seats[0].used_t1 and Rules.block(s, "spark", {"target": 2}) == "Already used this turn.")
	s = sg(["wrath", "", "", ""], [1, 1, 1,  6, 6, 6])
	play(s)
	Rules.roll(s)
	check("in Purgatory Wrath cannot use it", Rules.use(s, "spark", {"by": 0, "target": 1, "index": 0}).is_empty() and Rules.block(s, "spark", {"by": 0}) == "No abilities in Purgatory.")
	check("no one but Wrath can use it", Rules.use(s, "spark", {"by": 2, "target": 1, "index": 0}).is_empty())
	# no other player shows a 5 or 6: Spark of Rage is off before a player is chosen, and says why
	s = sg(["wrath", "", "", ""], [6, 6, 6,  4, 3, 1])
	rolled(s)
	check("Wrath’s own 6s do not count, and with no other roll on the table it is off", Rules.block(s, "spark") == Rules.NO_SPARK and not Rules.spark_open(s, 0))
	Rules.pass_turn(s)
	Rules.roll(s)
	check("a roll with no 5 or 6: off, out of turn too", Rules.block(s, "spark", {"by": 0}) == Rules.NO_SPARK and Rules.block(s, "spark", {"by": 0, "target": 1}) == Rules.NO_SPARK)
	s.seats[2].last_roll = [5, 1, 1]
	check("another player showing a 5: open", Rules.block(s, "spark", {"by": 0}) == "" and Rules.spark_open(s, 0))


func test_strike() -> void:
	var s = sg(["wrath", "", "", ""])
	Rules.add_points(s, 0, 400)
	Rules.add_points(s, 1, 100)
	rolled(s)
	var r: Dictionary = Rules.use(s, "strike", {"target": 1, "choice": "points"})
	check("Vengeful Strike costs 50; the target chose to lose 50", r.get("ok", false) and s.seats[0].points == 470 and s.seats[1].points == 50 and r.paid == 50)
	play(s, 0)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("not the same target twice running", Rules.block(s, "strike", {"target": 1}) == "You can’t pick the same player twice in a row.")
	r = Rules.use(s, "strike", {"target": 2, "choice": "die"})
	check("the target chose to give a die: Wrath holds 4, the target 2", r.get("ok", false) and s.seats[0].dice == 4 and s.seats[0].held == 1 and s.seats[2].dice == 2 and Rules.total_dice(s) == 18)
	Rules.pass_turn(s)
	play(s, 3)
	check("the target rolled 2 dice", s.seats[2].last_roll.size() == 2)
	rolled(s)
	check("Wrath rolls 4 dice", s.seats[0].last_roll.size() == 4)
	check("the same target can be struck after another was", Rules.block(s, "strike", {"target": 1}) == "")
	s.seats[3].dice = 2
	s.supply += 1
	check("a target on 2 dice cannot choose to give a die", Rules.block(s, "strike", {"target": 3, "choice": "die"}).contains("at least 2 dice") and Rules.block(s, "strike", {"target": 3, "choice": "points"}) == "")
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("the die is still with Wrath for a second round", s.seats[0].last_roll.size() == 4 and s.seats[2].last_roll.size() == 2)
	Rules.pass_turn(s)
	check("after 2 full rounds the die goes back", s.seats[0].dice == 3 and s.seats[0].held == 0 and s.seats[2].dice == 3 and s.loans.is_empty())
	s = sg(["wrath", "", "", ""])
	Rules.add_points(s, 0, 400)
	Rules.add_points(s, 1, 20)
	rolled(s)
	Rules.use(s, "strike", {"target": 1, "choice": "points"})
	check("a loss stops at 0: a target on 20 loses 20", s.seats[1].points == 0)


## Tribute (Stage 11d1, Ben's card "A fifth of others' ability gains (Rec.)"; it replaced The Vig): when another player
## gains points from an ability, Greed gains a fifth, to the nearest 10, from nowhere. Since Stage 11d2 a sixth, rounded down.
func test_tribute() -> void:
	var s = sg(["gluttony", "greed", "", ""], [6, 6, 6])
	rolled(s)
	Rules.buy(s, 1)
	check("a die bought pays Greed nothing now", s.seats[1].points == 0 and s.seats[0].points == 130)
	s = sg(["gluttony", "greed", "", ""], [6, 6, 6])
	rolled(s)
	var r: Dictionary = Rules.use(s, "feast", {"index": 0})
	check("Feast’s 70: Greed gains 10 (a sixth of 70 is 11.7, rounded down: Stage 11d2), and Gluttony keeps all 70", r.tribute == {"seat": 1, "gain": 10} and s.seats[1].points == 10 and s.seats[0].points == 250)
	check("Tribute is never a button", Rules.block(s, "tribute", {"by": 1}) != "")
	# the gain is gross (Ben, 2026-12-11): a Bite's 20 stolen counts in full, its cost of 20 not counted against it
	s = sg(["gluttony", "greed", "", ""])
	rolled(s)
	s.seats[2].points = 120   # level with Gluttony: no lead, a plain 20
	r = Rules.use(s, "bite", {"target": 2})
	check("a Bite that steals 20 for 20 pays Tribute on the 20 (gross): Greed gains 0 (a sixth is 3)", r.stolen == 20 and r.gross == 20 and r.tribute.is_empty() and s.seats[1].points == 0)
	s = sg(["gluttony", "greed", "", ""])
	rolled(s)
	s.seats[2].points = 370   # 250 ahead of Gluttony (120): 20 + 50 capped to 50
	r = Rules.use(s, "bite", {"target": 2})
	check("a Bite that steals 50 for 20: a sixth of 50 is 8, rounded down to 0 (Stage 11d2)", r.stolen == 50 and r.gross == 50 and r.tribute.is_empty())
	s = sg(["gluttony", "greed", "", ""])
	check("gross is what is divided: a gain of 60 pays 10 (Rules._tribute, the sixth’s first step)", Rules._tribute(s, 0, 60) == {"seat": 1, "gain": 10})
	s = sg(["gluttony", "greed", "pride", ""])
	rolled(s)
	s.seats[2].points = 370
	s.seats[2].armed = true
	r = Rules.use(s, "bite", {"target": 2})
	check("an armed Pride’s 20 does not count against the gain either (gross 50)", r.superiority == [2] and r.gross == 50)
	s = sg(["greed", "", "", ""])
	Rules.add_points(s, 1, 100)
	rolled(s)
	r = Rules.use(s, "deal", {"target": 1, "choice": "points"})
	check("Greed’s own Deal pays Greed no Tribute", r.paid == 50 and r.tribute.is_empty())
	# Tribute counts from round 1 (Ben, 2026-12-11): it does not sleep, though no ability can gain in round 1 as built
	s = Rules.new_match(Config.merged({}), Faces.new([6, 6, 6]), ["gluttony", "greed", "", ""])
	rolled(s)
	check("round 1: Tribute pays (a gain of 120 in round 1 pays 20)", s.round_number == 1 and not Rules.awake(s) and Rules._tribute(s, 0, 120) == {"seat": 1, "gain": 20} and s.seats[1].points == 20)
	# Greed's own gains pay Greed nothing; in Purgatory nothing either
	s = sg(["sloth", "greed", "", ""], [4, 1, 2,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 1, 2])
	s.seats[1].purgatory = true
	r = Rules.roll(s)
	check("in Purgatory Tribute is off (Slow Drip paid Sloth 40)", r.drip and r.tribute.is_empty() and s.seats[1].points == 0)
	s.seats[1].purgatory = false
	Rules.pass_turn(s)
	play(s, 3)
	var greed_before: int = s.seats[1].points
	r = Rules.roll(s)
	check("Slow Drip’s 40 pays Greed nothing (a sixth of 40 is 6.7, rounded down to 0)", r.drip and r.tribute.is_empty() and s.seats[1].points == greed_before)
	# the rounding (Stage 11d1c): down to 10; the Bite's fifth keeps round10 (to the nearest 10)
	var paid := []
	for g in [40, 59, 60, 70, 119, 120, 140]:
		s = sg(["gluttony", "greed", "", ""])
		paid.append(int(Rules._tribute(s, 0, g).get("gain", 0)))
	check("Tribute a sixth, down to 10 (Stage 11d2): 40, 59, 60, 70, 119, 120, 140 pay %s" % [paid], paid == [0, 0, 10, 10, 10, 20, 20])
	check("round10_down: 9.99 is 0, 10 is 10, 14 is 10; round10 (the Bite) still a half up", Rules.round10_down(9.99) == 0 and Rules.round10_down(10.0) == 10 and Rules.round10_down(14.0) == 10
		and Rules.round10(5.0) == 10 and Rules.round10(4.8) == 0)


func test_deal() -> void:
	var s = sg(["greed", "", "", ""])
	Rules.add_points(s, 0, 400)
	Rules.add_points(s, 1, 80)
	Rules.add_points(s, 2, 30)
	s.seats[3].dice = 2
	s.supply += 1
	rolled(s)
	check("a target with under 50 points cannot choose to pay", Rules.block(s, "deal", {"target": 2, "choice": "points"}).contains("50"))
	check("a target with neither 50 points nor a spare die cannot be chosen", Rules.block(s, "deal", {"target": 3}).contains("They don’t have 50 points or a spare die."))
	var r: Dictionary = Rules.use(s, "deal", {"target": 1, "choice": "points"})
	check("Cut a Deal costs 30 (Ben, 2026-11-29); the target chose to pay Greed 50", r.get("ok", false) and s.seats[0].points == 540 and s.seats[1].points == 30)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("not the same target twice running", Rules.block(s, "deal", {"target": 1}) == "You can’t pick the same player twice in a row.")
	r = Rules.use(s, "deal", {"target": 2, "choice": "die"})
	check("the target chose to give a die", r.get("ok", false) and s.seats[0].dice == 4 and s.seats[2].dice == 2)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("Greed rolls it once", s.seats[0].last_roll.size() == 4 and s.seats[2].last_roll.size() == 2)
	Rules.pass_turn(s)
	check("after 1 full round the die goes back", s.seats[0].dice == 3 and s.seats[2].dice == 3 and s.loans.is_empty())


func test_whisper() -> void:
	# seat 0 rolls 6,5,1 (110); Lust, on 100, rolls 1,2,3
	var s = sg(["", "lust", "", ""], [6, 5, 1,  1, 2, 3,  1, 2, 3])
	play(s)
	Rules.add_points(s, 1, 100)
	var r: Dictionary = Rules.roll(s)
	check("Lust’s roll waits before scoring when a swap can be made", r.get("pending", false) and s.phase == Rules.SWAP and s.seats[1].points == 100)
	check("their die must be higher", Rules.use(s, "whisper", {"mine": 1, "target": 0, "theirs": 2}).is_empty())
	r = Rules.use(s, "whisper", {"mine": 0, "target": 0, "theirs": 0})
	check("Whisper of Desire: Lust’s 1 for their 6", r.get("ok", false) and s.seats[1].last_roll == [6, 2, 3] and s.seats[0].last_roll == [1, 5, 1])
	check("then the roll is scored: not Purgatory, 60, and the swap that saved it cost 50 (Stage 11d1)", not s.seats[1].purgatory and s.seats[1].points == 110 and s.phase == Rules.GAMBIT and r.scored == 60 and r.saved)
	check("the other player keeps what they scored", s.seats[0].points == 110)
	s = sg(["", "lust", "", ""], [6, 5, 1,  1, 2, 3])
	play(s)
	Rules.roll(s)
	Rules.settle(s)
	check("without the swap, 1, 2, 3 is Purgatory", s.seats[1].purgatory and s.phase == Rules.END)
	s = sg(["lust", "", "", ""], [1, 2, 4])
	Rules.roll(s)
	check("no higher die on the table: the roll is scored at once", s.phase == Rules.GAMBIT and s.seats[0].points == 40)
	check("after scoring it is too late", Rules.block(s, "whisper") == "Before scoring.")
	# Ben, 2026-11-26: a swap is refused if it is what takes the player to 1000 or more
	var cross: String = Rules.whisper_cross_text(Config.DEFAULTS)
	check("the reason names the goal", cross.contains("1000") and Sins.card("whisper").text.contains("It can’t bring you to %d." % int(Config.DEFAULTS.win)))
	# seat 0 shows 6,5,1; Lust on 900 rolls 4,1,1: 940 as it is, 1000 with the 6, 990 with the 5
	s = sg(["", "lust", "", ""], [6, 5, 1,  4, 1, 1])
	play(s)
	Rules.add_points(s, 1, 900)
	Rules.roll(s)
	check("a swap that would take Lust from 940 to 1000 is refused, and says why", Rules.block(s, "whisper", {"mine": 1, "target": 0, "theirs": 0}) == cross
		and Rules.use(s, "whisper", {"mine": 1, "target": 0, "theirs": 0}).is_empty() and s.phase == Rules.SWAP and s.seats[1].last_roll == [4, 1, 1] and s.seats[0].last_roll == [6, 5, 1])
	check("a smaller swap that stops at 990 is allowed", Rules.block(s, "whisper", {"mine": 1, "target": 0, "theirs": 1}) == "" and Rules.block(s, "whisper") == "")
	r = Rules.use(s, "whisper", {"mine": 1, "target": 0, "theirs": 1})
	check("it scores 90: 990, no final round", r.get("ok", false) and s.seats[1].points == 990 and Rules.final_leader(s) == -1 and s.phase == Rules.GAMBIT)
	# Lust on 950 rolls 5,1,1: 1000 without the swap, so the swap is not what gets there
	s = sg(["", "lust", "", ""], [6, 5, 1,  5, 1, 1])
	play(s)
	Rules.add_points(s, 1, 950)
	Rules.roll(s)
	check("a roll that reaches 1000 as it is can still be swapped", s.phase == Rules.SWAP and Rules.block(s, "whisper", {"mine": 1, "target": 0, "theirs": 0}) == "")
	r = Rules.use(s, "whisper", {"mine": 1, "target": 0, "theirs": 0})
	check("and it takes the better die: 950 + 110, the final round’s score to beat", r.get("ok", false) and Rules.final_leader(s) == 1 and s.seats[1].points == 1060)
	# Lust on 990 rolls 1,2,3: Purgatory as it is, and a swap costs 50 (Ben, 2026-12-27, "Count the 50 (Recommended)"):
	# the 5 would end on 990, the 6 on 1000
	s = sg(["", "lust", "", ""], [6, 5, 1,  1, 2, 3])
	play(s)
	Rules.add_points(s, 1, 990)
	Rules.roll(s)
	check("on a falling roll the 50 counts: from 990 the 6 (1000) is refused, the 5 (990) is not", Rules.block(s, "whisper", {"mine": 0, "target": 0, "theirs": 0}) == cross
		and Rules.block(s, "whisper", {"mine": 0, "target": 0, "theirs": 1}) == "" and Rules.whisper_best(s, 1, 0) == [0, 1])
	r = Rules.use(s, "whisper", {"mine": 0, "target": 0, "theirs": 1})
	check("the 5 taken: 990 - 50 + 50 = 990, out of Purgatory, no final round", r.get("ok", false) and s.seats[1].points == 990 and not s.seats[1].purgatory and Rules.final_leader(s) == -1)
	# the only higher dice are 6s: every swap would end on 1000
	s = sg(["", "lust", "", ""], [6, 6, 1,  1, 2, 3])
	play(s)
	Rules.add_points(s, 1, 990)
	Rules.roll(s)
	check("when every swap would reach 1000 Whisper is off, with the same reason as a refused die", s.phase == Rules.SWAP and Rules.block(s, "whisper") == cross
		and Rules.block(s, "whisper", {"mine": 0, "target": 0, "theirs": 1}).contains("1000") and Rules.use(s, "whisper", {"mine": 0, "target": 0, "theirs": 1}).is_empty() and not Rules.whisper_open(s, 1))
	Rules.settle(s)
	check("the roll is scored as it is: Purgatory, no final round", s.seats[1].purgatory and Rules.final_leader(s) == -1 and s.seats[1].points == 990)
	# far from the goal nothing changed
	s = sg(["", "lust", "", ""], [6, 5, 1,  1, 2, 3])
	play(s)
	Rules.add_points(s, 1, 500)
	Rules.roll(s)
	check("below the goal every higher die can still be taken", Rules.block(s, "whisper", {"mine": 0, "target": 0, "theirs": 0}) == "" and Rules.whisper_open(s, 1))
	# a Whisper copied by Jealous Grasp, after scoring: Envy on 980 with a 1 to swap for a 4
	s = sg(["lust", "envy", "", ""])
	play(s)
	s.t1_log.append({"turn": s.turn_count, "key": "whisper"})
	Rules.add_points(s, 1, 900)
	s.rng.queue = [1, 4, 4]
	rolled(s)
	check("a copied Whisper that would take Envy from 980 to 1020 is refused", s.seats[1].points == 980 and Rules.block(s, "grasp", {"key": "whisper", "mine": 0, "target": 0, "theirs": 0}) == cross
		and Rules.use(s, "grasp", {"key": "whisper", "mine": 0, "target": 0, "theirs": 0}).is_empty() and s.seats[1].points == 980)
	Rules.add_points(s, 1, -100)
	check("below that it is allowed", Rules.block(s, "grasp", {"key": "whisper", "mine": 0, "target": 0, "theirs": 0}) == "")


## 0.29.0: the swap Whisper of Desire takes with the player chosen: the most points, then the lowest own die for their
## highest; never one the 1000 limit refuses.
func test_whisper_best() -> void:
	var s = sg(["", "lust", "", ""], [4, 4, 4])
	s.seats[0].last_roll = [6, 5, 1]
	s.seats[1].last_roll = [4, 2, 1]
	check("whisper_best: the 1 for the 6", Rules.whisper_best(s, 1, 0) == [2, 0])
	s.seats[0].last_roll = [3, 2, 2]
	s.seats[1].last_roll = [1, 2, 6]
	check("whisper_best: no points to gain, so the lowest die for their highest: the 1 for the 3", Rules.whisper_best(s, 1, 0) == [0, 0])
	s.seats[0].last_roll = [1, 1]
	s.seats[1].last_roll = [4, 5]
	check("whisper_best: no higher die, no swap", Rules.whisper_best(s, 1, 0) == [] and Rules.block(s, "whisper", {"by": 1, "target": 0}) != "")
	s.seats[0].last_roll = [6, 5, 1]
	s.seats[1].last_roll = [4, 1, 1]
	s.seats[1].points = 900
	check("whisper_best: the 6 would make 1000, so the 1 for the 5", Rules.whisper_best(s, 1, 0) == [1, 1])
	# Stage 11e: ranked by what the roll then scores. A falling roll (4 dice, three 1s): a 1 for the 5 lifts it out
	# (5, 1, 1, 4: 90); the 4 for the 5 leaves it falling (0); the 1 for the 2 too
	s.seats[1].points = 300
	s.seats[0].last_roll = [2, 5]
	s.seats[1].last_roll = [1, 1, 1, 4]
	check("whisper_best on a falling roll: the swap that lifts it out (the 1 for the 5)", Rules.whisper_best(s, 1, 0) == [0, 1])
	check("whisper_result: the 1 for the 5 scores 90, the 4 for the 5 still falls (0), the 1 for the 2 too",
		Rules.whisper_result(s, 1, 1, 5) == 90 and Rules.whisper_result(s, 1, 4, 5) == 0 and Rules.whisper_result(s, 1, 1, 2) == 0)
	# no swap lifts it (four 1s: one swapped out still leaves three of four): all score 0, so your lowest die for their highest
	s.seats[1].last_roll = [1, 1, 1, 1]
	check("whisper_best when every swap still falls: a 1 for their highest (the 5)", Rules.whisper_best(s, 1, 0) == [0, 1])


## Charm (Stage 11d1, Ben's card "Charm + Whisper costs 50 to save (Rec.)"; it replaced Entangling Allure): the player
## picked lends Lust a die for her next turn, cost 30, not the same player twice running, not from a player on 2 dice.
func test_charm() -> void:
	var s = sg(["lust", "", "", ""])
	Rules.add_points(s, 0, 200)
	play(s, 4)
	rolled(s)
	var before: int = s.seats[0].points
	var r: Dictionary = Rules.use(s, "charm", {"target": 1})
	check("Charm costs 30 and Player 2 lends Lust a die", r.get("ok", false) and s.seats[0].points == before - 30 and s.seats[0].dice == 4 and s.seats[0].held == 1 and s.seats[1].dice == 2)
	check("the die is Lust’s for her next turn", s.loans.size() == 1 and int(s.loans[0].left) == 1)
	Rules.pass_turn(s)
	play(s, 3)
	Rules.roll(s)
	check("she rolls it on her next turn", s.seats[0].last_roll.size() == 4)
	check("not the same player twice running", Rules.block(s, "charm", {"target": 1}) == "You can’t pick the same player twice in a row.")
	check("not from a player on 2 dice (Player 2 is on 2 until it comes back)", s.seats[1].dice == 2 and Rules.block(s, "charm", {"target": 2}) == "")
	Rules.pass_turn(s)
	check("it goes back at the end of that turn", s.seats[0].dice == 3 and s.seats[1].dice == 3 and s.loans.is_empty())
	s = sg(["lust", "", "", ""])
	Rules.add_points(s, 0, 200)
	s.seats[2].dice = 2
	rolled(s)
	check("a player on 2 dice cannot lend one", Rules.block(s, "charm", {"target": 2}).contains("at least 2 dice"))
	s.seats[1].sin = "pride"
	s.seats[1].armed = true
	s.seats[3].purgatory = true
	check("not a player in Purgatory (Ben, 2026-12-11)", Rules.block(s, "charm", {"target": 3}) == Rules.NO_CHARM_PURGATORY)
	r = Rules.use(s, "charm", {"target": 1})
	check("Charm targets: an armed Pride makes Lust lose 20", r.superiority == [1])
	s = sg(["lust", "", "", ""])
	Rules.add_points(s, 0, 200)
	rolled(s)
	for i in [1, 2, 3]:
		s.seats[i].purgatory = true
	check("with every other player in Purgatory Charm is off, and says why", Rules.block(s, "charm") == Rules.NO_CHARM_PURGATORY)


func test_glance() -> void:
	# seat 0 rolls 6,1,1; Envy copies the 6 and rolls only two dice: 1, 2
	var s = sg(["", "envy", "", ""], [6, 1, 1,  1, 2])
	Rules.roll(s)
	check("only before your own roll", Rules.block(s, "glance", {"by": 1, "target": 0, "index": 0}) == "Not your turn.")
	Rules.pass_turn(s)
	var r: Dictionary = Rules.use(s, "glance", {"target": 0, "index": 0})
	check("Green-Eyed Glance copies an opponent’s 6", r.get("ok", false) and r.seen == 6 and r.face == 5)
	r = Rules.roll(s)
	check("the copied 6, one pip less, stands in for one die, which is not rolled: two dice rolled, three shown", s.seats[1].last_roll == [1, 2, 5] and r.faces.size() == 3 and r.glance == 5
		and s.rng.queue.is_empty() and s.seats[1].points == 50 and not s.seats[1].purgatory and s.seats[1].dice == 3)
	check("the opponent’s die is untouched", s.seats[0].last_roll == [6, 1, 1])
	Rules.pass_turn(s)
	play(s, 3)
	# Stage 10c (Ben, 2026-12-08, card "Glance with no rest (Rec.)"): no rest
	check("on the turn after a use it is open again: no rest since Stage 10c", Rules.block(s, "glance") == "")
	r = Rules.use(s, "glance", {})
	check("used on two turns running, it copies again (Player 1 now shows 4s, copied as 3s)", r.get("ok", false) and r.face == 3 and s.seats[1].glance == 3)
	Rules.roll(s)
	check("that turn two dice are rolled and the copy is the third", s.seats[1].last_roll.size() == 3 and s.seats[1].last_roll[2] == 3 and s.seats[1].dice == 3)
	check("after the roll it is too late", Rules.block(s, "glance", {"target": 0}) == "Before you roll.")
	Rules.add_points(s, 1, 400)
	s.seats[1].used = {}   # Glance was this turn's one ability (no rest since Stage 10c); clear it to ask Grasp alone
	check("Jealous Grasp still cannot copy it: it works before the roll", Rules.block(s, "grasp", {"key": "glance"}).contains("too late"))
	Rules.pass_turn(s)
	play(s, 3)
	check("on the turn after that it is open again", Rules.block(s, "glance") == "" and Rules.block(s, "glance", {"target": 0, "index": 0}) == "")
	Rules.use(s, "glance", {"target": 0, "index": 0})
	# the old rest, behind cfg.glance_rest (the rule until Stage 10c; the sim's envy=glance_rest)
	s = sg(["", "envy", "", ""], [6, 1, 1], {"glance_rest": true})
	play(s)
	Rules.use(s, "glance", {})
	play(s, 4)
	check("glance_rest on: refused on Envy’s next turn, with the reason", Rules.block(s, "glance") == Rules.TWO_RUNNING and Rules.use(s, "glance", {}).is_empty() and s.seats[1].glance == 0)
	play(s, 4)
	check("glance_rest on: open again on the one after", Rules.block(s, "glance") == "")
	# on 2 dice: one rolled, one copied
	s = sg(["", "envy", "", ""], [6, 1, 1,  2])
	s.seats[1].dice = 2
	play(s)
	Rules.use(s, "glance", {"target": 0, "index": 0})
	r = Rules.roll(s)
	check("on 2 dice one is rolled and the other is the copy", s.seats[1].last_roll == [2, 5] and s.seats[1].points == 50)
	# 0.27.0: Glance takes the highest die itself, whatever is asked for
	s = sg(["", "envy", "", ""], [6, 1, 1,  1, 2])
	play(s)
	r = Rules.use(s, "glance", {"target": 0, "index": 1})
	check("Glance takes the highest die shown, the 6 (copied as a 5), not the 1 asked for", r.get("seen", 0) == 6 and r.get("face", 0) == 5 and s.seats[1].glance == 5)
	# two players: the same rule
	s = Rules.new_match(Config.merged({"abilities_round": 1, "seats": 2}), Faces.new([6, 1, 1,  1, 2]), ["", "envy"])
	play(s)
	Rules.use(s, "glance", {"target": 0, "index": 0})
	play(s, 2)
	check("2 players: open on Envy’s next turn too (no rest since Stage 10c)", Rules.block(s, "glance") == "")


func test_grasp() -> void:
	# Gluttony rolls 6,4,1 and feasts; Pride declares Hubris; Envy rolls 5,4,1
	var s = sg(["gluttony", "pride", "envy", ""], [6, 4, 1,  4, 4, 4,  5, 4, 1])
	rolled(s)
	Rules.use(s, "feast", {"index": 0})
	Rules.pass_turn(s)
	Rules.use(s, "hubris")
	play(s)
	Rules.add_points(s, 2, 400)
	rolled(s)
	check("Jealous Grasp sees the Tier 1 abilities used this round", Rules.grasp_seen(s).has("feast") and Rules.grasp_seen(s).has("hubris"))
	check("Hubris cannot be copied after the roll", Rules.block(s, "grasp", {"key": "hubris"}).contains("too late"))
	check("an ability no one used this round cannot be copied", Rules.block(s, "grasp", {"key": "spark"}) == "Not used this round.")
	var r: Dictionary = Rules.use(s, "grasp", {"key": "feast", "index": 0})
	check("Jealous Grasp costs 20 and copies Feast: a 5 leaves the game for 70", r.get("ok", false) and r.copied == "feast" and s.seats[2].points == 490 + 70 - 20 and s.seats[2].dice == 2 and s.seats[2].last_roll == [4, 1])
	check("at most once a turn", Rules.block(s, "grasp") == "Already used this turn.")
	Rules.pass_turn(s)
	play(s)
	play(s)
	s.t1_log.append({"turn": s.turn_count, "key": "feast"})   # a Feast this round (Gluttony's own rests on this turn)
	play(s)
	s.seats[2].dice = 3
	s.supply -= 1
	rolled(s)
	check("not the same one twice running", Rules.block(s, "grasp", {"key": "feast"}) == "You can’t copy the same ability twice in a row." and Rules.block(s, "grasp") != "")
	# a copied Feast follows Feast's own rest: with another ability copied in between it would still be two turns running
	s.seats[2].last_grasp = "drip"
	check("a copied Feast rests too: refused on Envy’s next turn, with the reason", Rules.block(s, "grasp", {"key": "feast", "index": 0}) == Rules.TWO_RUNNING and Rules.use(s, "grasp", {"key": "feast", "index": 0}).is_empty())
	Rules.pass_turn(s)
	play(s, 2)
	s.t1_log.append({"turn": s.turn_count, "key": "feast"})
	play(s)
	rolled(s)
	check("and open again on the turn after", Rules.block(s, "grasp", {"key": "feast", "index": 0}) == "")
	# copies of Slow Drip, Spark of Rage and Whisper of Desire
	s = sg(["sloth", "envy", "", ""], [4, 1, 1,  4, 1, 1])
	play(s)
	Rules.add_points(s, 1, 400)
	rolled(s)
	r = Rules.use(s, "grasp", {"key": "drip"})
	check("a copied Slow Drip: Envy scored 40 this turn and gains 40", r.get("ok", false) and s.seats[1].points == 440 + 40 - 20)
	s = sg(["wrath", "envy", "", "lust"], [6, 5, 1,  4, 4, 4,  4, 4, 4,  2, 2, 4], {})
	play(s)
	play(s, 2)
	Rules.roll(s)
	Rules.use(s, "whisper", {"mine": 0, "target": 0, "theirs": 0})   # Lust's 2 for Wrath's 6
	Rules.pass_turn(s)
	s.rng.queue = [4, 5, 4]
	rolled(s)
	Rules.use(s, "spark", {"target": 3, "index": 0})   # the script is over: the 6 comes up 4
	Rules.pass_turn(s)
	Rules.add_points(s, 1, 400)
	s.rng.queue = [1, 4, 4,  2]
	rolled(s)
	var mine: int = s.seats[1].points
	r = Rules.use(s, "grasp", {"key": "whisper", "mine": 0, "target": 0, "theirs": 1})
	check("a copied Whisper of Desire after scoring: Envy’s 1 for a 5, and the roll scores 50 more", r.get("ok", false) and s.seats[1].last_roll == [5, 4, 4] and s.seats[1].points == mine - 20 + 50 and s.seats[0].last_roll[1] == 1)
	Rules.pass_turn(s)
	play(s, 3)
	s.rng.queue = [4, 4, 4,  2]
	s.seats[2].last_roll = [6, 4, 4]
	s.seats[2].last_score = 140
	s.seats[2].points = 140
	s.t1_log.append({"turn": s.turn_count, "key": "spark"})
	rolled(s)
	r = Rules.use(s, "grasp", {"key": "spark", "target": 2, "index": 0})
	check("a copied Spark of Rage: their 6 comes up 2, they lose 60 and 10 more", r.get("ok", false) and r.face == 2 and s.seats[2].points == 70)


func test_hubris() -> void:
	var s = sg(["pride", "", "", ""], [6, 1, 1])
	s.seats[3].last_score = 50   # the player before scored 50 (Stage 11d2: no first-roll bar any more)
	var r: Dictionary = Rules.use(s, "hubris")
	check("Hubris is declared before the roll; it must beat the 50 the player before scored", r.get("ok", false) and r.beat == 50)
	r = Rules.roll(s)
	check("60 beats 50: the roll scores 80 more, 140", r.hubris == "won" and s.seats[0].points == 140 and s.seats[0].last_score == 140)
	check("the Hubris card says the number the rules use", Sins.card("hubris").text.contains("you score %d more" % int(s.cfg.hubris_win_add)) and int(s.cfg.hubris_win_pct) == 100)
	check("after the roll it is too late", Rules.block(s, "hubris") != "")
	s = sg(["pride", "", "", ""], [5, 1, 1])
	s.seats[3].last_score = 50
	Rules.use(s, "hubris")
	r = Rules.roll(s)
	check("50 does not beat 50: the roll scores 0, and it is not Purgatory", r.hubris == "lost" and s.seats[0].points == 0 and not s.seats[0].purgatory and s.phase == Rules.GAMBIT)
	# #99: a declared roll that falls says so ("fell"), so the match log can count and name the call; a plain fall does not
	s = sg(["pride", "", "", ""], [1, 2, 3])
	s.seats[3].last_score = 50
	Rules.use(s, "hubris")
	r = Rules.roll(s)
	check("Hubris declared, then a fall: the result says fell, with the 50 to beat, and no points change (%s)" % r.hubris,
		r.hubris == "fell" and r.beat == 50 and r.purgatory and r.scored == 0 and s.seats[0].points == 0 and not s.seats[0].hubris)
	s = sg(["pride", "", "", ""], [1, 2, 3])
	r = Rules.roll(s)
	check("a fall with no Hubris declared says nothing of it", r.hubris == "" and r.purgatory)
	# the player before Pride scored 150
	s = sg(["", "", "", "pride"], [4, 4, 4,  4, 4, 4,  6, 5, 4,  6, 6, 4,  4, 4, 4,  4, 4, 4,  1, 1, 1,  4, 1, 1])
	play(s, 3)
	check("what Hubris must beat is what the player before scored on their last roll", Rules.hubris_target(s) == 150)
	check("Stage 11d2: no first-roll bar (cfg.hubris_first is gone)", not Config.DEFAULTS.has("hubris_first")
		and Rules.hubris_target(sg(["pride", "", "", ""])) == 0)
	Rules.use(s, "hubris")
	r = Rules.roll(s)
	check("160 beats 150: 240", r.hubris == "won" and r.beat == 150 and s.seats[3].points == 240)
	Rules.pass_turn(s)
	play(s, 3)
	check("a player before in Purgatory scored 0", s.seats[2].purgatory and Rules.hubris_target(s) == 0)
	Rules.use(s, "hubris")
	Rules.roll(s)
	check("40 beats 0: 120", s.seats[3].points == 360)
	# Wrath rerolls a die of a won Hubris roll: the die counts once, and the 50 stays
	s = sg(["pride", "wrath", "", ""], [6, 6, 1,  2])
	Rules.use(s, "hubris")
	Rules.roll(s)
	r = Rules.use(s, "spark", {"by": 1, "target": 0, "index": 0})
	check("Spark of Rage on a won Hubris: 200, less the 6 and 10 more, is 130", r.get("ok", false) and r.change == -60 and s.seats[0].points == 130 and s.seats[0].last_score == 140)
	s = sg(["pride", "", "", ""], [1, 2, 3])
	Rules.use(s, "hubris")
	r = Rules.roll(s)
	check("Hubris and a roll of 1, 2, 3: Purgatory as usual", s.seats[0].purgatory and s.seats[0].points == 0)
	play(s, 0)
	Rules.pass_turn(s)
	play(s, 3)
	check("no Hubris in Purgatory", Rules.use(s, "hubris").is_empty())


func test_superiority() -> void:
	var s = sg(["gluttony", "pride", "sloth", ""])
	for i in 3:
		Rules.add_points(s, i, 400)
	play(s)
	rolled(s)
	var r: Dictionary = Rules.use(s, "superiority")
	check("Superiority costs 40 and is armed", r.get("ok", false) and s.seats[1].armed and s.seats[1].points == 400 + 120 - 40)
	check("it cannot be armed twice", Rules.block(s, "superiority") != "")
	Rules.pass_turn(s)
	rolled(s)
	var sloth: int = s.seats[2].points
	r = Rules.use(s, "aura", {"target": 1})
	check("the first to target Pride loses 20", r.superiority == [1] and s.seats[2].points == sloth - 30 + 10 - 20 and not s.seats[1].armed)
	Rules.pass_turn(s)
	play(s)
	rolled(s)
	var glut: int = s.seats[0].points
	r = Rules.use(s, "bite", {"target": 1})
	check("the second in the same round loses nothing", r.superiority == [] and s.seats[0].points == glut - 20 + 20)
	Rules.pass_turn(s)
	rolled(s)
	Rules.use(s, "superiority")
	Rules.pass_turn(s)
	play(s, 3)
	check("it lasts until Pride’s next turn", not s.seats[1].armed)
	s = sg(["gluttony", "pride", "", ""])
	Rules.add_points(s, 0, 400)
	s.seats[1].armed = true
	s.seats[1].purgatory = true
	rolled(s)
	r = Rules.use(s, "bite", {"target": 1})
	check("in Purgatory Superiority is off", r.superiority == [] and s.seats[1].armed)


func test_feast() -> void:
	var s = sg(["gluttony", "", "", ""], [6, 4, 1])
	check("Feast is for after the roll", Rules.block(s, "feast") == "After your roll.")
	rolled(s)
	check("the die must show 4, 5 or 6", Rules.use(s, "feast", {"index": 2}).is_empty())
	var r: Dictionary = Rules.use(s, "feast", {"index": 0})
	check("Feast: the 6 leaves the game for 70 (Stage 11d1: not to the supply; 70 since Stage 11d1c)", r.get("ok", false) and r.gain == 70 and s.seats[0].points == 170 and s.seats[0].dice == 2 and s.supply == 6 and s.gone == 1 and s.seats[0].last_roll == [4, 1])
	check("the Feast card says the number the rules use, and the rest", Sins.card("feast").text.contains("Gain %d points." % int(s.cfg.feast_gain)) and Sins.card("feast").text.contains("or Feast again next turn"))
	check("still 18 dice in all", Rules.total_dice(s) == 18)
	check("once a turn", Rules.block(s, "feast") == "Already used this turn.")
	check("and no die bought that turn (Stage 11d1c)", not Rules.buy(s, 1) and s.seats[0].dice == 2)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("on the turn after a Feast it is refused, with the reason, and nothing changes", s.seats[0].dice == 2 and Rules.block(s, "feast") == Rules.TWO_RUNNING and Rules.block(s, "feast", {"index": 0}) == Rules.TWO_RUNNING
		and Rules.use(s, "feast", {"index": 0}).is_empty() and s.seats[0].dice == 2 and s.supply == 6)
	Rules.buy(s, 1)   # no Feast this turn: a die may be bought
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("on the turn after that it is open again", Rules.block(s, "feast") == "" and not Rules.use(s, "feast", {"index": 0}).is_empty() and s.seats[0].dice == 2)
	Rules.pass_turn(s)
	play(s, 7)
	rolled(s)
	check("no one goes below 2 dice", Rules.block(s, "feast").contains("at least 2 dice") and Rules.use(s, "feast", {"index": 0}).is_empty())
	# two players: the same rest, two of your own turns
	s = Rules.new_match(Config.merged({"abilities_round": 1, "seats": 2}), Faces.new([]), ["gluttony", ""])
	var got := []
	for turn in 4:
		s.seats[0].dice = 3
		rolled(s)
		got.append(Rules.block(s, "feast"))
		Rules.use(s, "feast", {"index": 0})
		Rules.pass_turn(s)
		play(s)
	check("2 players: Feast is refused on the turn after a use, and open again on the one after (%s)" % [got], got == ["", Rules.TWO_RUNNING, "", Rules.TWO_RUNNING])
	s = sg(["gluttony", "", "", ""], [1, 2, 3])
	s.seats[0].purgatory = true
	rolled(s)
	check("an escape roll of 1, 2, 3 has no scoring die to give", Rules.block(s, "feast").contains("4,\u00a05,\u00a0or\u00a06"))


func test_bite() -> void:
	var s = sg(["gluttony", "", "", ""])
	Rules.add_points(s, 0, 400)
	Rules.add_points(s, 1, 100)
	Rules.add_points(s, 2, 10)
	rolled(s)
	var r: Dictionary = Rules.use(s, "bite", {"target": 1})
	check("Voracious Bite costs 20 and steals 20", r.get("ok", false) and r.stolen == 20 and s.seats[0].points == 520 and s.seats[1].points == 80)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("not the same target twice running", Rules.block(s, "bite", {"target": 1}) == "You can’t pick the same player twice in a row.")
	var mine: int = s.seats[0].points
	var theirs: int = s.seats[2].points
	r = Rules.use(s, "bite", {"target": 2})
	check("a target cannot lose more than they have", r.stolen == mini(20, theirs) and s.seats[0].points == mine - 20 + r.stolen)
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("the first target can be bitten again after another", Rules.block(s, "bite", {"target": 1}) == "")
	check("no biting yourself", Rules.block(s, "bite", {"target": 0}) != "")


func test_drip() -> void:
	var s = sg(["sloth", "", "", ""], [4, 1, 1,  4, 4, 4,  4, 4, 4,  4, 4, 4,  6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  5, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  1, 1, 1])
	var r: Dictionary = Rules.roll(s)
	check("Slow Drip: a roll of 40 gains 40 more", r.drip and s.seats[0].points == 80)
	Rules.pass_turn(s)
	play(s, 3)
	r = Rules.roll(s)
	check("a roll of 180 is not under 180 (#122; 150 from Stage 11d1d)", not r.drip and s.seats[0].points == 260)
	Rules.pass_turn(s)
	play(s, 3)
	r = Rules.roll(s)
	check("a roll of 170 is under 180: it gains 40 more (#122; under 150 it gained nothing)", r.drip and r.scored == 170 and s.seats[0].points == 470)
	Rules.pass_turn(s)
	play(s, 3)
	r = Rules.roll(s)
	check("a roll into Purgatory gains nothing", not r.drip and s.seats[0].points == 470 and s.seats[0].purgatory)


func test_aura() -> void:
	# Sloth rolls 6,6,6 (180: no Slow Drip); seat 1's first die is rolled twice (6 then 2), then 5, 5
	var s = sg(["sloth", "", "", ""], [6, 6, 6,  6, 2, 5, 5], {})
	Rules.add_points(s, 0, 400)
	rolled(s)
	var r: Dictionary = Rules.use(s, "aura", {"target": 1})
	check("Lethargic Aura costs 30 and Sloth gains 10", r.get("ok", false) and s.seats[0].points == 560 and s.seats[1].lethargic)
	Rules.pass_turn(s)
	r = Rules.roll(s)
	check("next turn the target rolls one die twice and keeps the lower: 6 and 2 make 2", r.aura and s.seats[1].last_roll == [2, 5, 5] and s.seats[1].points == 100)
	Rules.pass_turn(s)
	play(s, 3)
	r = Rules.roll(s)
	check("the turn after is a plain roll", not r.aura and s.seats[1].last_roll == [4, 4, 4])


## Two players (Ben, 2026-11-26): the same game with two seats. Two readings change with one opponent: "twice running"
## means two of your turns running, and Entangling Allure is between Lust and the other player.
func test_two_players() -> void:
	var two: Dictionary = Config.merged({"abilities_round": 1, "seats": 2})
	var s = Rules.new_match(two, Faces.new([]), ["", ""])
	check("2 players: 2 seats, 3 dice each, 6 spare, 12 dice in all", s.seats.size() == 2 and s.seats[1].dice == 3 and s.supply == 6 and Rules.total_dice(s) == 12)
	play(s, 2)
	check("2 players: a round is two turns", s.turn == 0 and s.round_number == 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	s = Rules.new_match(two, rng)
	check("2 players: two different Sins are dealt", s.seats[0].sin != s.seats[1].sin and Config.SINS.has(s.seats[0].sin) and Config.SINS.has(s.seats[1].sin))
	# Hubris: the player before is always the one opponent
	s = Rules.new_match(two, Faces.new([4, 4, 4,  6, 5, 4,  6, 6, 4]), ["pride", ""])
	play(s, 2)
	check("2 players: Hubris must beat the other player’s last roll", Rules.hubris_target(s) == 150)
	# "not the same target twice running": refused on your next turn, open again on the one after
	var bad := []
	for c in [["wrath", "strike", {"target": 1, "choice": "points"}], ["greed", "deal", {"target": 1, "choice": "points"}], ["gluttony", "bite", {"target": 1}]]:
		s = Rules.new_match(two, Faces.new([]), [c[0], ""])
		Rules.add_points(s, 0, 400)
		Rules.add_points(s, 1, 400)
		var got := []
		for turn in 4:
			rolled(s)
			got.append(Rules.block(s, c[1], {"target": 1}))
			Rules.use(s, c[1], c[2])
			Rules.pass_turn(s)
			play(s)
		if got != ["", Rules.TWO_RUNNING, "", Rules.TWO_RUNNING]:
			bad.append("%s: %s" % [c[1], got])
	check("2 players: Strike, Deal and Bite are refused on the turn after a use, and open again on the one after (wrong: %s)" % ", ".join(bad), bad.is_empty())
	check("2 players: the reason says when it opens again", Rules.TWO_RUNNING.contains("last turn") and Rules.TWO_RUNNING.contains("next turn"))
	# Jealous Grasp: there is only ever one ability to copy, so the same reading
	s = Rules.new_match(two, Faces.new([]), ["gluttony", "envy"])
	Rules.add_points(s, 1, 400)
	var seen := []
	for turn in 3:
		s.seats[0].dice = 3
		s.seats[1].dice = 3
		rolled(s)
		Rules.use(s, "feast", {"index": 0})
		s.t1_log.append({"turn": s.turn_count, "key": "feast"})   # Gluttony's own Feast rests every other turn
		Rules.pass_turn(s)
		rolled(s)
		seen.append(Rules.block(s, "grasp", {"key": "feast"}))
		seen.append(Rules.block(s, "grasp"))
		Rules.use(s, "grasp", {"key": "feast", "index": 0})
		Rules.pass_turn(s)
	check("2 players: Jealous Grasp is refused on the turn after a copy, and open again on the one after (%s)" % [seen],
		seen[0] == "" and seen[1] == "" and seen[2] == Rules.TWO_RUNNING and seen[3] != "" and seen[4] == "" and seen[5] == "")
	# Charm at two players: "not the same player twice running" is two of Lust's turns running
	s = Rules.new_match(Config.merged({"abilities_round": 1, "seats": 2}), Faces.new([]), ["lust", ""])
	Rules.add_points(s, 0, 400)
	rolled(s)
	var r: Dictionary = Rules.use(s, "charm", {"target": 1})
	check("2 players: Charm borrows the other player’s die", r.get("ok", false) and s.seats[0].dice == 4)
	Rules.pass_turn(s)
	play(s)
	rolled(s)
	check("2 players: Charm is refused on Lust’s next turn", Rules.block(s, "charm", {"target": 1}) == Rules.TWO_RUNNING)
	Rules.pass_turn(s)
	play(s)
	rolled(s)
	check("2 players: and open on the one after", Rules.block(s, "charm", {"target": 1}) == "")
	for key in Sins.TWO:
		check("2 players: the %s card has its own words" % key, Sins.text(key, 2) == Sins.TWO[key] and Sins.text(key, 3) == Sins.card(key).text and Sins.text(key, 2) != Sins.card(key).text)
	check("2 players: the other cards are unchanged", Sins.text("feast", 2) == Sins.card("feast").text and Sins.TWO.size() == 6)


## Jealous Grasp with no copy chosen yet is open only if at least one ability seen this round can be copied now
## (0.31.0 audit: the row armed and said "Pick a copy" with nothing to pick).
func test_grasp_dead_end() -> void:
	# Slow Drip paid out for Sloth; Envy rolls 6, 6, 6 and scores 180 (not under 180), so the copy pays nothing
	var s = sg(["sloth", "envy", "", ""], [4, 1, 1,  6, 6, 6])
	play(s)
	Rules.add_points(s, 1, 400)
	rolled(s)
	var drip: String = Rules.block(s, "grasp", {"key": "drip"})
	check("Slow Drip was seen, and Envy scored 180: that copy is refused (%s)" % drip, Rules.grasp_seen(s) == ["drip"] and drip == "You scored 180 or more this turn.")
	check("so Jealous Grasp itself is refused, with the copy’s reason (%s)" % Rules.block(s, "grasp"), Rules.block(s, "grasp") == drip)
	s.t1_log.append({"turn": s.turn_count, "key": "feast"})
	check("with a Feast seen too, one copy is open: Jealous Grasp is open", Rules.block(s, "grasp", {"key": "feast"}) == "" and Rules.block(s, "grasp") == "")
	# Spark of Rage was seen, but no other player shows a 5 or 6
	s = sg(["", "envy", "", ""])
	play(s)
	s.t1_log.append({"turn": s.turn_count, "key": "spark"})
	Rules.add_points(s, 1, 400)
	rolled(s)
	check("Spark of Rage was seen, no 5 or 6 shown: Jealous Grasp is refused with that reason (%s)" % Rules.block(s, "grasp"), Rules.block(s, "grasp") == Rules.NO_SPARK and Rules.block(s, "grasp", {"key": "spark"}) == Rules.NO_SPARK)
	s.seats[0].last_roll = [6, 4, 4]
	check("a 6 on the table opens it", Rules.block(s, "grasp") == "")
	# nothing seen: the reason it had before
	s = sg(["", "envy", "", ""])
	play(s)
	Rules.add_points(s, 1, 400)
	rolled(s)
	check("nothing seen this round: the reason is unchanged", Rules.block(s, "grasp") == "There’s no ability to copy this round.")


## An ability that needs a target, asked with no target yet, is open only if at least one player can be picked
## (0.31.0 audit: at 2 players Strike, Cut a Deal and Bite stayed live the turn after a use, with no one to pick).
func test_no_target_dead_end() -> void:
	var two: Dictionary = Config.merged({"abilities_round": 1, "seats": 2})
	var bad := []
	for c in [["wrath", "strike", {"target": 1, "choice": "points"}], ["greed", "deal", {"target": 1, "choice": "points"}], ["gluttony", "bite", {"target": 1}]]:
		var s = Rules.new_match(two, Faces.new([]), [c[0], ""])
		Rules.add_points(s, 0, 400)
		Rules.add_points(s, 1, 400)
		var got := []
		for turn in 4:
			rolled(s)
			got.append(Rules.block(s, c[1]))
			Rules.use(s, c[1], c[2])
			Rules.pass_turn(s)
			play(s)
		if got != ["", Rules.TWO_RUNNING, "", Rules.TWO_RUNNING]:
			bad.append("%s: %s" % [c[1], got])
	check("2 players, no target given: Strike, Deal and Bite are refused on the turn after a use, and open again on the one after (wrong: %s)" % ", ".join(bad), bad.is_empty())
	var s = Rules.new_match(two, Faces.new([]), ["sloth", ""])
	Rules.add_points(s, 0, 400)
	rolled(s)
	Rules.use(s, "aura", {"target": 1})
	Rules.pass_turn(s)
	play(s)
	rolled(s)
	check("2 players: Lethargic Aura has no such rest and stays open", Rules.block(s, "aura") == "")
	# at a bigger table one refused target leaves the others
	s = sg(["gluttony", "", "", ""])
	Rules.add_points(s, 0, 400)
	rolled(s)
	Rules.use(s, "bite", {"target": 1})
	Rules.pass_turn(s)
	play(s, 3)
	rolled(s)
	check("4 players: the last target is refused, the others are not, so Bite is open", Rules.block(s, "bite", {"target": 1}) != "" and Rules.block(s, "bite") == "")
	# Cut a Deal with no one who can pay or spare a die
	s = sg(["greed", "", "", ""])
	Rules.add_points(s, 0, 400)
	for i in [1, 2, 3]:
		s.seats[i].dice = 2
		s.supply += 1
	rolled(s)
	check("4 players: no one has 50 points or a spare die, so Cut a Deal is refused with that reason (%s)" % Rules.block(s, "deal"), Rules.block(s, "deal").contains("They don’t have 50 points or a spare die."))
	Rules.add_points(s, 2, 50)
	check("one player who can pay opens it", Rules.block(s, "deal") == "")


## The cards' words (Stage 11d1: Stage 11c's rewrite, the free line on the four attacks).
func test_cards() -> void:
	var text: String = Sins.card("tribute").text
	check("Tribute’s card (%s)" % text, text.contains("you gain a sixth of that.|It’s rounded down to the nearest 10,") and int(Config.DEFAULTS.tribute_part) == 6
		and Rules.part_word(6) == "a sixth")
	for key in Rules.FREE_KEYS:
		check("%s’s card says when it is free" % key, Sins.card(key).text.ends_with(Sins.FREE_LINE) and (not Sins.TWO.has(key) or Sins.TWO[key].ends_with(Sins.TWO_FREE_LINE)))
	check("the other cards do not", not Sins.card("deal").text.contains("Free in") and not Sins.card("charm").text.contains("Free in"))
	check("the free line’s 150 is the rules’ (cfg.free_gap), its 700 where Danse Macabre starts", Sins.FREE_LINE.contains(str(int(Config.DEFAULTS.free_gap))) and Sins.TWO_FREE_LINE.contains(str(int(Config.DEFAULTS.free_gap))) and Sins.TWO_FREE_LINE.contains(" %d," % int(Config.DEFAULTS.danse_at)))
	check("no card names The Vig, Entangling Allure or 350 points", not str(Sins.INFO).contains("Vig") and not str(Sins.INFO).contains("Allure") and not str(Sins.INFO).contains("350"))


## One whole match: seats buy and use abilities (wild) at random, allowed or not. What broke goes in broken.
## Returns how many rolls ended in Purgatory.
func _match(s, rng, wild: bool, used: Dictionary, broken: Array, tag: String) -> int:
	var n: int = s.seats.size()
	var dice: int = n * int(s.cfg.start_dice) + int(s.cfg.spare_dice)
	var purgatories := 0
	var turns := 0
	while s.phase != Rules.OVER and turns < 5000:
		turns += 1
		if wild:
			_fuzz(s, rng, used)
		Rules.roll(s)
		if s.phase == Rules.SWAP:
			var pairs: Array = Rules.whisper_pairs(s, s.turn)
			var pr: Array = pairs[rng.randi_range(0, pairs.size() - 1)]
			if rng.randi_range(0, 1) == 0 and not Rules.use(s, "whisper", {"mine": pr[0], "target": pr[1], "theirs": pr[2]}).is_empty():
				used["whisper"] = true
			else:
				Rules.settle(s)
		if s.seats[s.turn].purgatory:
			purgatories += 1
		if wild:
			for i in 3:
				_fuzz(s, rng, used)
		if s.phase == Rules.GAMBIT and rng.randi_range(0, 2) == 0:
			Rules.buy(s, rng.randi_range(1, 2))
		if Rules.total_dice(s) != dice:
			broken.append("%s: %d dice" % [tag, Rules.total_dice(s)])
		for p in s.seats:
			if p.points < 0 or p.dice < 2 or p.dice - p.held < 2 or s.supply < 0 or p.held < 0:
				broken.append("%s: points %d, dice %d, held %d, supply %d" % [tag, p.points, p.dice, p.held, s.supply])
		if Rules.owes(s) and Rules.pay_toll(s, "die").is_empty():
			Rules.pay_toll(s, "points")
		if s.phase != Rules.OVER:
			Rules.pass_turn(s)
	if s.phase != Rules.OVER:
		broken.append("%s: no end" % tag)
	elif not s.draw.is_empty():
		# a draw: two or more qualifying seats on the highest score, and no winner
		var top := 0
		for q in s.seats:
			if not q.purgatory and q.points >= int(s.cfg.win):
				top = maxi(top, q.points)
		for i in n:
			var q = s.seats[i]
			if s.draw.has(i) != (not q.purgatory and q.points == top):
				broken.append("%s: seat %d wrongly in or out of the draw" % [tag, i])
		if s.winner != -1 or s.draw.size() < 2 or top < int(s.cfg.win):
			broken.append("%s: a wrong draw" % tag)
	elif s.seats[s.winner].points < int(s.cfg.win) or s.turn != n - 1 or s.seats[s.winner].purgatory:
		broken.append("%s: a wrong winner" % tag)
	else:
		# the highest score of the goal or more out of Purgatory, alone (a tie for it is a draw)
		for i in n:
			var q = s.seats[i]
			if i != s.winner and not q.purgatory and q.points >= s.seats[s.winner].points:
				broken.append("%s: seat %d should have won" % [tag, i])
	return purgatories


## Whole matches at 2 and 3 players, with abilities at random: each ends in a winner and no rule is broken.
func test_small_tables() -> void:
	var rng := RandomNumberGenerator.new()
	for n in [2, 3]:
		var broken := []
		var used := {}
		for seed_value in 300:
			rng.seed = seed_value
			var s = Rules.new_match(Config.merged({"seats": n, "win": 3000} if seed_value % 3 > 0 else {"seats": n}), rng)
			_match(s, rng, seed_value % 3 > 0, used, broken, "seed %d" % seed_value)
		check("%d players: 300 seeded matches each play to one winner with no rule broken (%s)" % [n, "none" if broken.is_empty() else ", ".join(broken.slice(0, 5))], broken.is_empty())
		# 300 matches, not 150: with Green-Eyed Glance resting every other turn (until Stage 10c) the first 150 at 3 players never had a Jealous Grasp go through.
		# Jealous Grasp at 2 players needs Envy across from one of four Sins and the right copy: too rare for taps at
		# random to count on. test_two_players uses it.
		var missing := []
		for k in Rules.NEEDS:
			if not used.has(k) and not Sins.PASSIVE.has(k) and not (n == 2 and k == "grasp"):
				missing.append(k)
		check("%d players: every other ability with a button was used in those matches (never: %s)" % [n, ", ".join(missing)], missing.is_empty())


## Whole matches on seeded dice with the Sins dealt: seats buy and use abilities at random, allowed or not.
## Each ends in a winner and no rule is broken on the way.
func test_full_match() -> void:
	var rng := RandomNumberGenerator.new()
	var broken := []
	var rounds := []
	var purgatories := 0
	var used := {}
	for seed_value in 300:
		rng.seed = seed_value
		# the matches that use abilities play to 3000, long enough for every ability to come up; the plain ones play to the goal as built
		var s = Rules.new_match(Config.merged({"win": 3000} if seed_value % 3 > 0 else {}), rng)
		purgatories += _match(s, rng, seed_value % 3 > 0, used, broken, "seed %d" % seed_value)
		rounds.append(s.round_number)
	check("300 seeded matches each play to one winner with no rule broken (%s)" % ("none" if broken.is_empty() else ", ".join(broken.slice(0, 5))), broken.is_empty())
	check("Purgatory happens in play (%d times)" % purgatories, purgatories > 0)
	var missing := []
	for k in Rules.NEEDS:
		if not used.has(k) and not Sins.PASSIVE.has(k):
			missing.append(k)
	check("every ability with a button was used in those matches (never: %s)" % ", ".join(missing), missing.is_empty())
	var plain := 0
	var wild := 0
	for i in rounds.size():
		if i % 3 == 0:
			plain += rounds[i]
		else:
			wild += rounds[i]
	print("game_test: match length in rounds: to the goal as built with no abilities used %.1f (100 matches); to 3000 with abilities at random %.1f (200 matches)" % [plain / 100.0, wild / 200.0])


## One ability at random with choices at random, by the player whose turn it is or (Spark of Rage) by Wrath.
func _fuzz(s, rng, used: Dictionary) -> void:
	var keys: Array = Rules.NEEDS.keys()
	var key: String = keys[rng.randi_range(0, keys.size() - 1)]
	var a := {}
	var n: int = s.seats.size()
	for need in Rules.NEEDS[key]:
		match need:
			"target", "a", "b":
				a[need] = rng.randi_range(0, n - 1)
			"index", "mine", "theirs", "pick_a", "pick_b":
				a[need] = rng.randi_range(0, 3)
			"choice":
				a[need] = ["points", "die"][rng.randi_range(0, 1)]
			"key":
				a[need] = Sins.GRASP_OK[rng.randi_range(0, Sins.GRASP_OK.size() - 1)]
				for sub in Rules.NEEDS[a[need]]:
					a[sub] = rng.randi_range(0, 3)
	if key == "spark" and rng.randi_range(0, 1) == 0:
		for i in n:
			if s.seats[i].sin == "wrath":
				a["by"] = i
	if not Rules.use(s, key, a).is_empty():
		used[key] = true
		if key == "grasp":
			used["grasp:" + a.key] = true


## Purgatory at 70% (Stage 11d1, Ben's card "70%, drop the tithe (Rec.)"): a roll falls when at least 70% of its dice show
## 1, 2 or 3. The Master's tithe is gone.
func test_fall_share() -> void:
	var cfg: Dictionary = Config.merged({})
	check("fall_pct is 70 and the tithe is gone", int(cfg.fall_pct) == 70 and not cfg.has("tithe_at"))
	check("3 dice: all 3 low falls, 2 of 3 does not", Rules.falls(cfg, [1, 2, 3]) and not Rules.falls(cfg, [1, 2, 4]))
	check("4 dice: 3 low falls", Rules.falls(cfg, [1, 2, 3, 6]) and not Rules.falls(cfg, [1, 2, 5, 6]))
	check("5 dice: 4 low falls, 3 does not", Rules.falls(cfg, [1, 1, 2, 3, 6]) and not Rules.falls(cfg, [1, 2, 3, 5, 6]))
	check("6 dice: 5 low falls, 4 does not", Rules.falls(cfg, [1, 1, 1, 2, 3, 6]) and not Rules.falls(cfg, [1, 1, 2, 3, 5, 6]))
	check("2 dice: both low", Rules.falls(cfg, [1, 2]) and not Rules.falls(cfg, [1, 6]))
	var s = game([1, 2, 3, 6])
	s.seats[0].dice = 4
	var r: Dictionary = Rules.roll(s)
	check("4 dice, 3 low: into Purgatory, the 6 scores nothing", r.purgatory and r.scored == 0 and s.seats[0].points == 0 and s.phase == Rules.END)
	s = game([1, 1, 1, 4,  4, 4, 4,  4, 4, 4,  4, 4, 4,  1, 1, 1, 6])
	s.seats[0].dice = 4
	Rules.roll(s)
	Rules.pass_turn(s)
	play(s, 3)
	r = Rules.roll(s)
	check("the escape roll is never checked for the share: 3 lows and a 6 free you and score 60", r.escaped and not r.purgatory and r.scored == 60)
	check("docs/step1-rules.md has no tithe", not FileAccess.get_file_as_string("res://docs/step1-rules.md").contains("The Master’s tithe ("))


## Voracious Bite (Stage 11d1, Ben's card "Feast 90 + Bite capped (Rec.)"): 20 plus a fifth of the target's lead over
## Gluttony before the Bite, to the nearest 10, at most 50.
func test_bite_lead() -> void:
	var s = sg(["gluttony", "", "", ""])
	rolled(s)   # Gluttony 120
	for c in [[120, 20], [220, 40], [245, 50], [500, 50], [10, 10]]:
		s.seats[1].points = c[0]
		check("Bite on %d points (Gluttony on 120) takes %d" % c, Rules.bite_steal_for(s, 0, 1) == c[1])
	s.seats[1].points = 400
	var r: Dictionary = Rules.use(s, "bite", {"target": 1})
	check("280 behind (not free): the Bite takes 50 for 20", not r.free and r.stolen == 50 and s.seats[1].points == 350 and s.seats[0].points == 150)


## Feast (Stage 11d1): the fed die leaves the game; the supply does not gain it.
func test_feast_gone() -> void:
	var s = sg(["gluttony", "", "", ""], [6, 5, 4])
	rolled(s)
	var supply: int = s.supply
	var r: Dictionary = Rules.use(s, "feast", {"index": 2})
	check("Feast 70: the 4 leaves the game", r.gain == 70 and s.seats[0].dice == 2 and s.supply == supply and s.gone == 1)
	check("every die is still counted (held, supply, gone)", Rules.total_dice(s) == 18)


## Whisper of Desire against a fall (Stage 11d1): a swap that lifts the roll out of it costs 50; any other swap is free.
func test_whisper_save() -> void:
	var s = sg(["lust", "", "", ""], [6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  1, 2, 3])
	play(s, 4)   # Lust 180; the others roll 4s
	s.seats[1].last_roll = [6, 2, 2]
	Rules.roll(s)
	check("Lust rolls 1, 2, 3 and may swap", s.phase == Rules.SWAP and s.seats[0].last_roll == [1, 2, 3])
	check("the swap of her 1 for the 6 saves her; every swap on this roll costs 50", Rules.whisper_saves(s, 0, 1, 6) and not Rules.whisper_saves(s, 0, 1, 2) and Rules.whisper_costs(s, 0))
	var r: Dictionary = Rules.use(s, "whisper", {"mine": 0, "target": 1, "theirs": 0})
	check("saved: 180 - 50 + 60 = 190, out of Purgatory", r.saved and r.paid == 50 and not r.purgatory and s.seats[0].points == 190)
	# a swap on a falling roll that does not save it still costs 50 (Ben, 2026-12-11)
	s = sg(["lust", "", "", ""], [6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  1, 2, 3])
	play(s, 4)
	s.seats[1].last_roll = [3, 2, 2]
	s.seats[2].last_roll = [2, 2, 2]
	s.seats[3].last_roll = [2, 2, 2]
	Rules.roll(s)
	check("Lust rolls 1, 2, 3; the only swaps are for a 2 or a 3: none saves her", s.phase == Rules.SWAP and not Rules.whisper_saves(s, 0, 1, 3))
	r = Rules.use(s, "whisper", {"mine": 0, "target": 1, "theirs": 0})
	check("the swap that does not save still costs 50: 180 - 50 = 130, in Purgatory", r.get("ok", false) and not r.saved and r.paid == 50 and r.purgatory and s.seats[0].points == 130)
	# a swap on a roll that would not fall stays free
	s = sg(["lust", "", "", ""], [6, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  1, 5, 5])
	play(s, 4)
	s.seats[1].last_roll = [6, 2, 2]
	Rules.roll(s)
	r = Rules.use(s, "whisper", {"mine": 0, "target": 1, "theirs": 0})
	check("a swap on a roll that would not fall is free: 180 + 160 = 340", not Rules.falls(s.cfg, [1, 5, 5]) and r.paid == 0 and s.seats[0].points == 340)
	s = sg(["lust", "", "", ""], [1, 2, 3])
	s.seats[1].last_roll = [6, 2, 2]
	Rules.add_points(s, 0, 40)
	Rules.roll(s)
	check("with under 50 points the saving swap is refused, and says why", Rules.block(s, "whisper", {"mine": 0, "target": 1, "theirs": 0}) == Rules.whisper_save_text(s.cfg)
		and Rules.use(s, "whisper", {"mine": 0, "target": 1, "theirs": 0}).is_empty() and s.seats[0].points == 40)
	s.seats[1].last_roll = [6, 5, 4]
	check("with under 50 points and a falling roll, Whisper is off and says why", Rules.block(s, "whisper") == Rules.whisper_save_text(s.cfg))
	s.seats[1].last_roll = [3, 2, 2]
	check("even when no swap would save her", Rules.block(s, "whisper") == Rules.whisper_save_text(s.cfg))


## At two players Spark of Rage only on Wrath's own turn, as that turn's one ability (Stage 11d1).
func test_spark_two() -> void:
	var s = Rules.new_match(Config.merged({"abilities_round": 1, "seats": 2}), Faces.new([6, 6, 6,  6, 5, 1]), ["", "wrath"])
	rolled(s)
	check("2 players: not on the other player’s turn", Rules.block(s, "spark", {"by": 1, "target": 0, "index": 0}) == Rules.OWN_TURN_TWO)
	Rules.pass_turn(s)
	rolled(s)
	check("on Wrath’s own turn it is allowed", Rules.block(s, "spark", {"target": 0, "index": 0}) == "")
	Rules.use(s, "spark", {"target": 0, "index": 0})
	check("and it is the turn’s one ability", Rules.block(s, "strike", {"target": 0, "choice": "points"}) == Rules.ONE_A_TURN)
	s = sg(["", "wrath", "", ""], [6, 6, 6])
	rolled(s)
	check("3 or more players: still on any turn", Rules.block(s, "spark", {"by": 1, "target": 0, "index": 0}) == "")
	# Stage 11d2 (Ben's card "Build the recommended row (Rec.)"): at 2 players a reroll that lands 1 to 3 costs nothing
	s = Rules.new_match(Config.merged({"abilities_round": 1, "seats": 2}), Faces.new([6, 6, 6,  4, 4, 4,  2]), ["", "wrath"])
	play(s)
	rolled(s)
	var r: Dictionary = Rules.use(s, "spark", {"target": 0, "index": 0})
	check("2 players: the 6 rerolled to a 2 scores 0 and costs nothing more (180 - 60 = 120; %d)" % s.seats[0].points,
		r.get("ok", false) and r.face == 2 and r.change == -60 and r.lost == 0 and s.seats[0].points == 120)
	check("Rules.spark_loss: 0 at 2 players, 10 at 3 and 4", Rules.spark_loss(s.cfg) == 0 and Rules.spark_loss(Config.merged({"seats": 3})) == 10
		and Rules.spark_loss(Config.merged({"seats": 4})) == 10)
	check("the 2-player card says so", Sins.text("spark", 2) == "On your turn only: the other player rerolls their 6, or their 5. If it lands 1,\u00a02,\u00a0or\u00a03, it scores 0. It is your ability that turn."
		and Sins.text("spark", 3).ends_with("it scores 0 and they lose 10 points."))

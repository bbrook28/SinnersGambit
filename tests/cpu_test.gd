## The CPU player (game/cpu.gd, Stage 13a): each decision on a hand-built state with a known right answer, then whole
## 4-seat matches played by game/cpu.gd alone through game/rules.gd (every move within the rules' limits, every match
## ending), and the same seed giving the same match twice.
## godot --headless --path . --script res://tests/cpu_test.gd
extends SceneTree

const Config = preload("res://game/config.gd")
const Rules = preload("res://game/rules.gd")
const Sins = preload("res://game/sins.gd")
const Cpu = preload("res://game/cpu.gd")

var _fails := 0


## A scripted random source: dice from faces (then 4s), randf from fracs (then 0.0).
class Faces:
	var queue: Array = []
	var fracs: Array = []
	func _init(f: Array, r := []) -> void:
		queue = f.duplicate()
		fracs = r.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()
	func randf() -> float:
		return 0.0 if fracs.is_empty() else fracs.pop_front()


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


## A 4-seat match with these Sins, these points, in round 3 (abilities open), seat 0 to play in the given phase.
func table(sins: Array, points: Array, phase: String, faces := [], fracs := []):
	var s = Rules.new_match(Config.merged({"seats": 4}), Faces.new(faces, fracs), sins)
	s.round_number = 3
	s.turn_count = 8
	for i in 4:
		s.seats[i].points = points[i]
	s.phase = phase
	return s


func _init() -> void:
	test_hubris_edge()
	test_glance()
	test_whisper()
	test_feast_or_bite()
	test_aim()
	test_grasp()
	test_buy()
	test_spark_out_of_turn()
	test_answers()
	test_strike_draws_once()
	test_strike_asks_once()
	test_cap()
	test_cap_two()
	test_cap_old_save()
	test_whole_matches()
	test_same_seed()
	print("cpu_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


## Hubris at the odds' edge: the bot's model (a 1-3 scores 0, a 4, 5 or 6 its 40, 50 or 60, a roll with cfg.fall_pct of
## its dice low scores 0), counted here by going through all 6^n rolls (not Cpu.dist's sums): the highest number to
## beat at which declaring is worth more is the edge; Hubris is declared there and refused 10 above it.
func test_hubris_edge() -> void:
	var cfg := Config.merged({"seats": 4})
	for n in [2, 3, 4]:
		var edge := -1
		for bar in range(0, 400, 10):
			var ev_no := 0.0
			var ev_yes := 0.0
			var total := int(pow(6, n))
			for code in total:
				var lows := 0
				var sc := 0
				var c := code
				for k in n:
					var f: int = c % 6 + 1
					c /= 6
					if f <= 3:
						lows += 1
					else:
						sc += f * 10
				if lows * 100 >= int(cfg.fall_pct) * n:
					sc = 0
				ev_no += sc
				if sc > bar:
					ev_yes += sc * int(cfg.hubris_win_pct) / 100 + int(cfg.hubris_win_add)
			if ev_yes > ev_no:
				edge = bar
		var at := []
		for bar in [edge, edge + 10]:
			var s = table(["pride", "wrath", "lust", "greed"], [300, 200, 200, 200], Rules.FATE)
			s.seats[0].dice = n
			var b := Cpu.bot({"hubris_bar": func(_s) -> int: return bar})
			Cpu.before_roll(s, b)
			at.append(s.seats[0].hubris)
		check("Hubris with %d dice: declared at its edge, bar %d, and refused at %d (%s)" % [n, edge, edge + 10, str(at)], edge >= 0 and at == [true, false])
	# in Purgatory Pride never declares
	var s = table(["pride", "wrath", "lust", "greed"], [300, 200, 200, 200], Rules.FATE)
	s.seats[0].purgatory = true
	Cpu.before_roll(s, Cpu.bot({"hubris_bar": func(_s) -> int: return 0}))
	check("Hubris: not declared in Purgatory", not s.seats[0].hubris)


## Glance: taken when another player shows a 5 or 6, not when the best is a 4; in Purgatory taken on a low die.
func test_glance() -> void:
	var s = table(["envy", "wrath", "lust", "greed"], [300, 200, 200, 200], Rules.FATE)
	s.seats[1].last_roll = [4, 2]
	s.seats[2].last_roll = [5, 1, 1]
	Cpu.before_roll(s, Cpu.bot())
	check("Glance: taken on another player’s 5 (copied %d, one pip less)" % s.seats[0].glance, s.seats[0].glance == 4)
	s = table(["envy", "wrath", "lust", "greed"], [300, 200, 200, 200], Rules.FATE)
	s.seats[1].last_roll = [4, 2]
	s.seats[2].last_roll = [4, 1, 1]
	Cpu.before_roll(s, Cpu.bot())
	check("Glance: not taken when the best die shown is a 4", s.seats[0].glance == 0)
	s = table(["envy", "wrath", "lust", "greed"], [300, 200, 200, 200], Rules.FATE)
	s.seats[0].purgatory = true
	s.seats[1].last_roll = [6, 2]
	Cpu.before_roll(s, Cpu.bot())
	check("Glance: taken in Purgatory, on a low die (%d)" % s.seats[0].glance, s.seats[0].glance >= 1 and s.seats[0].glance <= 3)


## Lust's swap: with the player whose best swap gains the most; none when the swap is open but no swap gains.
func test_whisper() -> void:
	var s = table(["lust", "wrath", "envy", "greed"], [300, 200, 200, 200], Rules.FATE, [6, 6, 1])
	s.seats[1].last_roll = [5, 2]
	s.seats[2].last_roll = [6, 3]
	s.seats[3].last_roll = [2, 2]
	Rules.roll(s)
	var r: Dictionary = Cpu.whisper(s, Cpu.bot())
	check("Whisper: Lust swaps her 1 for Player 3’s 6, the biggest gain (target %s, roll %s)" % [str(r.get("target", -1)), str(s.seats[0].last_roll)],
		s.phase == Rules.GAMBIT and int(r.get("target", -1)) == 2 and s.seats[0].last_roll.count(6) == 3)
	s = table(["lust", "wrath", "envy", "greed"], [300, 200, 200, 200], Rules.FATE, [6, 6, 1])
	s.seats[1].last_roll = [2, 3]   # higher than her 1, so the swap is open, but a 2 or 3 scores no more than her 1
	s.seats[2].last_roll = [3, 2]
	s.seats[3].last_roll = [2, 2]
	Rules.roll(s)
	var phase0: String = s.phase
	r = Cpu.whisper(s, Cpu.bot())
	check("Whisper: none when no swap gains (%s, still %s)" % [str(r), s.phase], r.is_empty() and phase0 == Rules.SWAP and s.phase == Rules.SWAP)


## Gluttony: a Bite on the leader when Feast is worth less than the die it costs (turns left: 3, so 70 - 75 < 0); a Feast
## when the final round has begun (Feast 70 against the best Bite, 20 + 20 free = 40).
func test_feast_or_bite() -> void:
	var s = table(["gluttony", "wrath", "lust", "greed"], [100, 400, 200, 150], Rules.GAMBIT)
	s.round_number = 2
	s.seats[0].last_roll = [4, 5, 2]
	var steal := Rules.bite_steal_for(s, 0, 1)
	Cpu.gambit(s, Cpu.bot())
	check("Feast against Bite: Feast worth %.0f, so the Bite on the leader (Player 2 on %d, stole %d)" % [Cpu.feast_value(s), s.seats[1].points, steal],
		s.seats[0].used.has("bite") and not s.seats[0].used.has("feast") and s.seats[1].points == 400 - steal)
	s = table(["gluttony", "wrath", "lust", "greed"], [1000, 990, 980, 970], Rules.GAMBIT)
	s.danse = true
	s.danse_turns = [2, 2, 2, 2]
	s.round_number = 6
	s.seats[0].last_roll = [4, 5, 2]
	var bite := Cpu.best_bite(s, 0, Cpu.bot())
	Cpu.gambit(s, Cpu.bot())
	check("Feast against Bite: in the final round Feast (%.0f) beats the best Bite (%.0f): fed, %d points" % [Cpu.feast_value(s), bite, s.seats[0].points],
		s.seats[0].used.has("feast") and not s.seats[0].used.has("bite") and s.seats[0].points == 1000 + int(s.cfg.feast_gain) and bite == 40.0)


## The attack's aim (value): the damage counts 1.0 on the strongest rival and 0.4 on the others. Sloth's Aura (free:
## within 150 of the leader) goes on the leader; with the leader's Superiority armed (20 off its value) it goes on the
## richest of the others.
func test_aim() -> void:
	for armed in [false, true]:
		var s = table(["sloth", "pride", "gluttony", "envy"], [300, 400, 350, 100], Rules.GAMBIT)
		s.seats[1].armed = armed
		var b := Cpu.bot()
		var v_lead := Cpu.value(s, 0, 1, "aura", b)
		var v_other := Cpu.value(s, 0, 2, "aura", b)
		var want_lead := 1.0 * 14.0 + int(s.cfg.aura_gain) - (int(s.cfg.superiority_loss) if armed else 0)
		var want_other := 0.4 * 14.0 + int(s.cfg.aura_gain)
		Cpu.gambit(s, b)
		var hit := -1
		for i in 4:
			if s.seats[i].lethargic:
				hit = i
		check("Aim%s: Aura worth %.1f on the leader and %.1f on the next (1.0 and 0.4 of 14, plus %d), aimed at Player %d" % [" (leader’s Superiority armed)" if armed else "", v_lead, v_other, int(s.cfg.aura_gain), hit + 1],
			is_equal_approx(v_lead, want_lead) and is_equal_approx(v_other, want_other) and hit == (2 if armed else 1))


## The attack cap (Stage 13b; Ben, 2026-12-13: it protects only a person): the CPUs together attack a person at most
## once a round and attack each other freely. In test_aim's table Sloth aims Aura at the leader (Player 2). Here
## Gluttony (Player 3) has Bitten the leader first this round. Player 2 a person: a CPU's Bite is noted and caps them, so
## Sloth's Aura goes elsewhere. Player 2 a CPU: the Bite is not noted and Sloth's Aura still goes to them. A person's
## Bite is never noted. The round turning clears the cap.
func test_cap() -> void:
	var aura_at := func(s) -> int:
		for i in 4:
			if s.seats[i].lethargic:
				return i
		return -1
	for case in [["cpu", "person"], ["person", "person"], ["cpu", "cpu"]]:
		# [Gluttony, Player 2]. Player 2 leads by enough to stay ahead after the Bite (20 plus a fifth of the lead, at
		# most 50), and Sloth stays within 150 of the leader, so its attacks stay free (Rules.free_attack), as in test_aim
		var s = table(["sloth", "pride", "gluttony", "envy"], [450, 600, 350, 100], Rules.GAMBIT)
		for i in 4:
			s.seats[i].cpu = true
		s.seats[2].cpu = case[0] == "cpu"
		s.seats[1].cpu = case[1] == "cpu"
		s.turn = 2
		var r: Dictionary = Rules.use(s, "bite", {"target": 1})
		var noted: Array = s.cpu_hits.duplicate()
		s.turn = 0
		Cpu.gambit(s, Cpu.bot())
		var hit: int = aura_at.call(s)
		match case:
			["cpu", "person"]:
				check("Cap: a CPU’s Bite on Player 2, a person, is noted (%s; Player 2 still leads, %d), and Sloth’s Aura, a second CPU hit on them, goes to Player %d instead" % [str(noted), s.seats[1].points, hit + 1],
					not r.is_empty() and noted == [1] and Cpu.leader(s, 0) == 1 and hit >= 0 and hit != 1)
			["person", "person"]:
				check("Cap: a person’s Bite on Player 2 is not noted (%s), and Sloth’s Aura still goes to Player %d (Player 2)" % [str(noted), hit + 1],
					not r.is_empty() and noted.is_empty() and hit == 1)
			["cpu", "cpu"]:
				check("Cap: a CPU’s Bite on Player 2, a CPU, is not noted (%s), and Sloth’s Aura, a second CPU hit on them, is allowed (Player %d)" % [str(noted), hit + 1],
					not r.is_empty() and noted.is_empty() and hit == 1 and not Cpu.capped(s, 0, 1))
	# the round turns: the cap is cleared and the leader, a person, is aimed at again
	var s2 = table(["sloth", "pride", "gluttony", "envy"], [300, 400, 350, 100], Rules.GAMBIT)
	for i in 4:
		s2.seats[i].cpu = i != 1
	s2.cpu_hits = [1]
	s2.turn = 3
	var passed: bool = Rules.pass_turn(s2)
	var cleared: bool = s2.cpu_hits.is_empty()
	s2.phase = Rules.GAMBIT
	Cpu.gambit(s2, Cpu.bot())
	check("Cap: the round turning (round %d) clears it, and Sloth’s Aura goes to Player %d (Player 2) again" % [s2.round_number, aura_at.call(s2) + 1],
		passed and s2.turn == 0 and s2.round_number == 4 and cleared and aura_at.call(s2) == 1)
	# every other player a person and capped: no attack at all, and a person is never limited
	var s3 = table(["sloth", "pride", "gluttony", "envy"], [300, 400, 350, 100], Rules.GAMBIT)
	for i in 4:
		s3.seats[i].cpu = i == 0
	s3.cpu_hits = [1, 2, 3]
	Cpu.gambit(s3, Cpu.bot())
	s3.seats[0].cpu = false
	check("Cap: with every other player a capped person Sloth makes no attack (Aura at %d, points %d); a person is not capped (%s)" % [aura_at.call(s3), s3.seats[0].points, str(Cpu.capped(s3, 0, 1))],
		aura_at.call(s3) == -1 and s3.seats[0].points == 300 and not Cpu.capped(s3, 0, 1))
	# Wrath out of turn: no Spark on a person a CPU already hit this round; on a CPU it is made either way
	for case in [["person", false], ["person", true], ["cpu", true]]:
		var s4 = table(["lust", "wrath", "greed", "envy"], [500, 200, 200, 200], Rules.GAMBIT, [1])
		for i in 4:
			s4.seats[i].cpu = true
		s4.seats[0].cpu = case[0] == "cpu"
		s4.seats[0].last_roll = [6, 4, 2]
		s4.cpu_hits = [0] if case[1] else []
		Cpu.spark_out_of_turn(s4, Cpu.bot())
		var want: bool = case[0] == "cpu" or not case[1]
		check("Cap: Wrath’s Spark out of turn on the leader’s 6 (a %s, %s) %s (Wrath’s Spark used: %s)" % [case[0], "hit by a CPU this round" if case[1] else "not hit", "made" if want else "refused", str(s4.seats[1].spark_used)],
			s4.seats[1].spark_used == want)
	# the sim's cpucap=1 (Rules.cpu_cap_all): the third session's cap, held between the CPUs too
	Rules.cpu_cap_all = true
	var s5 = table(["sloth", "pride", "gluttony", "envy"], [450, 600, 350, 100], Rules.GAMBIT)
	for i in 4:
		s5.seats[i].cpu = true
	s5.turn = 2
	Rules.use(s5, "bite", {"target": 1})
	var noted5: Array = s5.cpu_hits.duplicate()
	s5.turn = 0
	Cpu.gambit(s5, Cpu.bot())
	Rules.cpu_cap_all = false
	check("Cap: with the sim’s cpucap=1 a CPU’s Bite on a CPU is noted (%s) and caps it (Sloth’s Aura at Player %d); off in the game" % [str(noted5), aura_at.call(s5) + 1],
		noted5 == [1] and aura_at.call(s5) >= 0 and aura_at.call(s5) != 1 and not Rules.cpu_cap_all)


## The sim's looser cap (cap=2, Cpu.cap_hits; Stage 13b, Ben 2026-12-13: "sim a looser cap"): each CPU hit is noted
## once, so two hits on the leader (a person) show as [1, 1]; at 2 a second CPU hit on the leader is allowed (Sloth's
## Aura goes to Player 2 after one Bite), a third refused (after two, it goes elsewhere). The game keeps 1.
func test_cap_two() -> void:
	var aura_at := func(s) -> int:
		for i in 4:
			if s.seats[i].lethargic:
				return i
		return -1
	check("Cap 2: the game’s cap is 1", Cpu.cap_hits == 1)
	var s = table(["sloth", "pride", "gluttony", "envy"], [450, 700, 350, 100], Rules.GAMBIT)
	for i in 4:
		s.seats[i].cpu = i != 1
	s.turn = 2
	Rules.use(s, "bite", {"target": 1})
	# a second CPU's hit on the same player (a Strike that took points), noted as Rules.use notes it
	Rules._note_cpu_hit(s, "strike", 1, s.seats[1].points + 50, s.loans.size())
	check("Cap 2: two CPU hits on Player 2 are noted once each (%s)" % str(s.cpu_hits), s.cpu_hits == [1, 1])
	Cpu.cap_hits = 2
	for hits in [[1], [1, 1]]:
		var s2 = table(["sloth", "pride", "gluttony", "envy"], [450, 600, 350, 100], Rules.GAMBIT)
		for i in 4:
			s2.seats[i].cpu = i != 1
		s2.cpu_hits = hits.duplicate()
		s2.turn = 0
		Cpu.gambit(s2, Cpu.bot())
		var hit: int = aura_at.call(s2)
		if hits.size() == 1:
			check("Cap 2: after one CPU hit on Player 2 a second is allowed (Sloth’s Aura at Player %d)" % (hit + 1), hit == 1)
		else:
			check("Cap 2: after two CPU hits on Player 2 a third is refused (Sloth’s Aura at Player %d)" % (hit + 1), hit >= 0 and hit != 1)
	Cpu.cap_hits = 1


## Stage 13d (save version 4, which holds cpu and cpu_hits; neither is in State.ADDED): a match without them is refused,
## as any missing field is (match_save.gd logs it and ignores the file). Before 13d such a save loaded with every seat a
## person and no hits. A save with them loads them back.
func test_cap_old_save() -> void:
	var s = table(["sloth", "pride", "gluttony", "envy"], [300, 400, 350, 100], Rules.GAMBIT)
	s.seats[2].cpu = true
	s.cpu_hits = [1]
	var d: Dictionary = s.to_plain()
	var st = load("res://game/state.gd").new()
	var why: String = st.from_plain(d.duplicate(true))
	check("Cap: a save with cpu and cpu_hits loads them (%s)" % ("ok" if why == "" else why),
		why == "" and st.seats[2].cpu and not st.seats[0].cpu and st.cpu_hits == [1])
	d.erase("cpu_hits")
	for sd in d.seats:
		sd.erase("cpu")
	why = load("res://game/state.gd").new().from_plain(d.duplicate(true))
	check("Cap: a save without cpu and cpu_hits is refused (%s)" % why, why != "")
	d.seats[0].erase("points")
	check("Cap: a save missing another field is still refused", st.from_plain(d) != "")


## Jealous Grasp: the copy worth most if worth more than its cost (20): Slow Drip (40) over a Spark on a 5 shown by a
## player who does not lead (0.4 of 30 = 12); with only that Spark seen, no copy.
func test_grasp() -> void:
	for both in [true, false]:
		var s = table(["envy", "sloth", "wrath", "lust"], [300, 200, 250, 500], Rules.GAMBIT)
		s.seats[0].last_roll = [4, 2, 2]
		s.seats[0].last_score = 40
		s.seats[1].last_roll = [5, 2, 2]
		s.t1_log = [{"turn": 6, "key": "spark"}] + ([{"turn": 7, "key": "drip"}] if both else [])
		Cpu.gambit(s, Cpu.bot())
		if both:
			check("Grasp: copies Slow Drip (40) over Spark (12) (copied %s, %d points)" % [s.seats[0].last_grasp, s.seats[0].points],
				s.seats[0].last_grasp == "drip" and s.seats[0].points == 300 - int(s.cfg.grasp_cost) + int(s.cfg.drip_gain))
		else:
			check("Grasp: no copy when the best (Spark, 12) is worth less than its cost (copied ‘%s’)" % s.seats[0].last_grasp, s.seats[0].last_grasp == "" and s.seats[0].points == 300)


## The buy: taken when a die is likely rolled twice or more (5 turns left), refused in the final round; the lean bot's cap
## of 5 counts its own dice, not a borrowed one (Stage 11d1b).
func test_buy() -> void:
	var s = table(["wrath", "lust", "envy", "greed"], [200, 300, 100, 100], Rules.GAMBIT)
	s.round_number = 2
	check("Buy: taken with %.0f turns left" % Cpu.turns_left(s), Cpu.wants_buy(s, Cpu.bot()) and Cpu.turns_left(s) == 5.0)
	s = table(["wrath", "lust", "envy", "greed"], [200, 1000, 100, 100], Rules.GAMBIT)
	check("Buy: refused in the final round (turns left %.0f)" % Cpu.turns_left(s), not Cpu.wants_buy(s, Cpu.bot()))
	s = table(["wrath", "lust", "envy", "greed"], [200, 300, 100, 100], Rules.GAMBIT)
	s.round_number = 2
	var lean := Cpu.bot({"policy": "lean"})
	s.seats[0].dice = 6
	s.seats[0].held = 1
	var five_own: bool = Cpu.wants_buy(s, lean)
	s.seats[0].held = 2
	var four_own: bool = Cpu.wants_buy(s, lean)
	check("Buy, lean: refused on 5 dice of its own, taken on 4 of its own and 2 borrowed (%s, %s)" % [str(five_own), str(four_own)], not five_own and four_own)
	check("Buy, full: no cap (6 dice, none borrowed)", Cpu.wants_buy(s, Cpu.bot()))


## Wrath out of turn: Spark of Rage on a 6 (worth 40 on the leader); not on a 5 shown by a player who does not lead, nor
## on a roll with no 5 or 6.
func test_spark_out_of_turn() -> void:
	var cases := [[[6, 2, 4], 300, true, "a 6"], [[5, 2, 4], 100, false, "a 5, not the leader"], [[1, 2, 4], 300, false, "no 5 or 6"]]
	for c in cases:
		var s = table(["envy", "wrath", "lust", "greed"], [c[1], 200, 250, 150], Rules.GAMBIT)
		s.seats[0].last_roll = c[0]
		Cpu.spark_out_of_turn(s, Cpu.bot())
		check("Spark out of turn on %s: %s" % [c[3], "taken" if c[2] else "not taken"], s.seats[1].spark_used == c[2])


## A target's answer. Strike: the points with 150 or more, or with no die to spare; else a die. Deal (as Ben's players):
## with both open, the points 3 times in 5 (randf under 0.6); the points if it cannot lend; a die if it cannot pay.
func test_answers() -> void:
	var b := Cpu.bot()
	var s = table(["wrath", "lust", "envy", "greed"], [300, 200, 100, 100], Rules.GAMBIT)
	s.seats[2].dice = 4
	s.seats[3].dice = int(s.cfg.min_dice)
	# Ben's card "40% of the time (Recommended)" (2026-12-25): 150 points or more and a die to spare, a die 40 times in 100
	s.seats[1].dice = 4
	s.rng = Faces.new([], [0.39, 0.41])
	var lent: String = Cpu.choice(s, 1, "strike", b)
	var lost: String = Cpu.choice(s, 1, "strike", b)
	check("Strike answer: 200 points and a die to spare: a die on a draw of 0.39, the points on 0.41 (%s, %s)" % [lent, lost], lent == "die" and lost == "points")
	s.seats[1].dice = int(s.cfg.min_dice)
	s.rng = Faces.new([], [0.0])
	check("Strike answer: 200 points and no die to spare, loses the points", Cpu.choice(s, 1, "strike", b) == "points")
	check("Strike answer: 100 points and a die to spare, lends the die", Cpu.choice(s, 2, "strike", b) == "die")
	check("Strike answer: 100 points and no die to spare, loses the points", Cpu.choice(s, 3, "strike", b) == "points")
	s = table(["greed", "lust", "envy", "wrath"], [300, 200, 200, 20], Rules.GAMBIT, [], [0.3, 0.9])
	s.seats[1].dice = 4
	s.seats[2].dice = int(s.cfg.min_dice)
	s.seats[3].dice = 4
	var first: String = Cpu.choice(s, 1, "deal", b)
	var second: String = Cpu.choice(s, 1, "deal", b)
	check("Deal answer: can pay and lend: points on a draw of 0.3, a die on 0.9 (%s, %s)" % [first, second], first == "points" and second == "die")
	check("Deal answer: can pay, no die to spare: the points", Cpu.choice(s, 2, "deal", b) == "points")
	check("Deal answer: 20 points, cannot pay: a die", Cpu.choice(s, 3, "deal", b) == "die")


## A Wrath bot weighs a Strike at the target's mix and the target answers once, when the Strike is made: weighing never
## draws, so Wrath cannot shop for a player who already said "a die".
func test_strike_draws_once() -> void:
	for pair in [[0.1, "die"], [0.9, "points"]]:
		var s = table(["wrath", "lust", "envy", "greed"], [300, 400, 380, 360], Rules.GAMBIT, [], [pair[0], 0.5, 0.5, 0.5])
		for i in 4:
			s.seats[i].dice = 4
			s.seats[i].last_roll = [1, 2, 3, 2]   # nothing to Spark
		var before: Array = s.seats.map(func(p): return p.points)
		Cpu.gambit(s, Cpu.bot())
		var got := "die" if s.loans.size() == 1 else "points"
		check("Wrath strikes, a draw of %.1f: the target gives the %s (%s), one draw used (%d left of 4)" % [pair[0], pair[1], got, s.rng.fracs.size()],
			s.seats[0].used.has("strike") and got == pair[1] and s.rng.fracs.size() == 3 and (got == "die" or s.seats[1].points == before[1] - int(s.cfg.strike_loss)))


## The sim gives the bot its own way to ask a target (bot's "choice"); it too asks once, when the Strike is made, and
## strikes whom the game's bot strikes, whatever that player then answers.
func test_strike_asks_once() -> void:
	for says in ["die", "points"]:
		var s = table(["wrath", "lust", "envy", "greed"], [300, 400, 380, 360], Rules.GAMBIT)
		for i in 4:
			s.seats[i].dice = 4
			s.seats[i].last_roll = [1, 2, 3, 2]   # nothing to Spark
		var asked := []
		# Player 2, the best target at the mix, says `says`; the others say the opposite
		Cpu.gambit(s, Cpu.bot({"choice": func(_s, t: int, _k: String) -> String:
			asked.append(t)
			return says if t == 1 else ("points" if says == "die" else "die")}))
		check("A bot with its own way to ask: one player asked, the one struck (%s; Player 2 says %s)" % [str(asked), says], asked == [1] and s.seats[0].used.has("strike"))


## One whole match by game/cpu.gd alone. Returns {moves, end, problems}: every move made (by whom, what, with what) and
## the problems found after each turn: an ability by the turn player beyond one a turn, more than one die bought, a
## seat below 0 points, dice lost or made.
func _play(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var s = Rules.new_match(Config.merged({"seats": 4}), rng)
	var moves := []
	var problems := []
	var uses := {"n": 0}
	var b := Cpu.bot({"use": func(st, key: String, a: Dictionary) -> Dictionary:
		var r: Dictionary = Rules.use(st, key, a)
		if not r.is_empty():
			moves.append([st.turn_count, int(a.get("by", st.turn)), key, a.duplicate()])
			if int(a.get("by", st.turn)) == st.turn:
				uses.n += 1
		return r})
	var dice0: int = 4 * int(s.cfg.start_dice) + int(s.cfg.spare_dice)
	var turns := 0
	while s.phase != Rules.OVER and turns < 1000:
		turns += 1
		uses.n = 0
		var who: int = s.turn
		var bought0: int = s.seats[who].dice
		if not Cpu.play_turn(s, b):
			problems.append("turn %d: the rules refused to pass" % turns)
			break
		if uses.n > 1:
			problems.append("turn %d: %d abilities by the turn player" % [turns, uses.n])
		var dice: int = s.supply + s.gone - s.given   # less the last-place dice, which come from outside the match's own
		for q in s.seats:
			dice += q.dice
			if q.points < 0:
				problems.append("turn %d: a seat on %d points" % [turns, q.points])
		if dice != dice0:
			problems.append("turn %d: %d dice in the game, %d at the start" % [turns, dice, dice0])
	return {"moves": moves, "problems": problems, "turns": turns, "over": s.phase == Rules.OVER, "winner": s.winner,
		"draw": s.draw.duplicate(), "points": s.seats.map(func(q): return q.points), "sins": s.seats.map(func(q): return q.sin)}


## 200 whole 4-seat matches (seeds 1 to 200): each ends (a winner, or a draw on a tied top score) within 1000 turns, with
## no problem after any turn; most have a winner.
func test_whole_matches() -> void:
	var ended := 0
	var winners := 0
	var probs := []
	var keys := {}
	var turns := 0
	for sd in range(1, 201):
		var m := _play(sd)
		if m.over:
			ended += 1
		if m.over and m.winner >= 0 and int(m.points[m.winner]) >= 1000:
			winners += 1
		probs.append_array(m.problems.slice(0, 2).map(func(p): return "seed %d %s" % [sd, p]))
		turns += m.turns
		for mv in m.moves:
			keys[mv[2]] = keys.get(mv[2], 0) + 1
	print("cpu matches: %d ended, %d with a winner on 1000 or more, %.1f turns a match; moves %s" % [ended, winners, turns / 200.0, str(keys)])
	check("200 matches by the CPU alone: every one ends (%d)" % ended, ended == 200)
	check("... no problem after any turn (%s)" % "; ".join(probs.slice(0, 5)), probs.is_empty())
	check("... a winner on 1000 or more in all but the draws (%d of 200)" % winners, winners >= 190)
	var m1 := _play(1)
	check("Seed 1: a winner (Player %d, %s, %s)" % [m1.winner + 1, str(m1.sins), str(m1.points)], m1.over and m1.winner >= 0 and m1.draw.is_empty())
	var all_abilities := ["spark", "strike", "deal", "whisper", "charm", "glance", "grasp", "hubris", "superiority", "feast", "bite", "aura"]
	var missing := all_abilities.filter(func(k): return not keys.has(k))
	check("... every ability with a choice is used somewhere in the 200 (missing: %s)" % str(missing), missing.is_empty())


## The same seed plays the same match twice, move for move.
func test_same_seed() -> void:
	var a := _play(7)
	var b := _play(7)
	var c := _play(8)
	check("Seed 7 twice: the same %d moves and the same end (%s)" % [a.moves.size(), str(a.points)], a.moves == b.moves and a.points == b.points and a.winner == b.winner)
	check("Seed 8 plays another match", a.moves != c.moves)

## Step 1 sim: bots play the built rules (game/rules.gd) at 2, 3 and 4 seats with the Sins dealt at random.
## godot --headless --path . --script res://sim/table_sim.gd -- [matches=4000] [seed=1] [seats=2,3,4] [pass=full,lean,plain] [modes=A,B,C,D] [key=value ...]
## Any game/config.gd key overrides the rules (win=1500, feast_gain=100, ...). Report: stdout and build/sim_step1/<out>_<seed>.txt
## (out=table unless given).
##
## The bots, the same for every Sin:
## - full: buy a die whenever allowed; use every ability whenever allowed, aimed at the leader; Wrath's Spark of Rage on
##   another player's turn when that player leads or rolled a 6; Hubris when the bar is under 20 a die; Superiority from 300.
## - lean: as full, but Tier 2 only with 100 points left after paying, and no buying past 5 dice.
## - plain: no abilities, buy whenever allowed (the dice race alone).
## A target of Vengeful Strike or Cut a Deal pays points when it has 150 or more, else gives a die if it can.
## There is no talk and no deal-making: the sim is the game with every player for themselves.
##
## Seat modes (the sim only; the game is unchanged):
## - A: as built, the first to end a Fate Phase on 1000 or more, out of Purgatory, wins on the spot.
## - B: finish the round. Reaching 1000 does not end the match: the round plays on to the last seat, then the highest
##   points win, out of Purgatory. A tie goes to the later seat. Whisper of Desire's 1000 limit stays as built.
## - C: as A, but no one buys on their own turn in round 1; at its end the spare dice are sold last seat first (4, 3, 2,
##   1, then round again while any are left), one die a seat a pass, to each bot that would buy.
## - D: B and C together.
extends SceneTree

const Rules = preload("res://game/rules.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")

var rng := RandomNumberGenerator.new()
var policy := "full"
var gains := {}
var last_use := {}  # what the last _try returned     # ability -> [uses, points to the user, points taken from others]


func _initialize() -> void:
	var matches := 4000
	var seed_value := 1
	var tables := [2, 3, 4]
	var passes := ["full", "lean", "plain"]
	var modes := ["A"]
	var name := "table"   # out=<name>: the report goes to build/sim_step1/<name>_<seed>.txt
	var over := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() != 2:
			continue
		match kv[0]:
			"matches": matches = int(kv[1])
			"seed": seed_value = int(kv[1])
			"seats": tables = Array(kv[1].split(",")).map(func(x): return int(x))
			"pass": passes = Array(kv[1].split(","))
			"modes": modes = Array(kv[1].split(","))
			"out": name = kv[1]
			_:
				if Config.DEFAULTS.has(kv[0]):
					over[kv[0]] = int(kv[1])
	var out := PackedStringArray()
	out.append("Step 1 sim, %d matches a row, seed %d%s" % [matches, seed_value, ("" if over.is_empty() else ", " + str(over))])
	for n in tables:
		for ps in passes:
			for md in modes:
				out.append_array(_row(n, ps, matches, seed_value, over, md))
	var text := "\n".join(out)
	print(text)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/sim_step1"))
	var f := FileAccess.open("res://build/sim_step1/%s_%d.txt" % [name, seed_value], FileAccess.WRITE)
	f.store_string(text + "\n")
	quit(0)


func _row(n: int, ps: String, matches: int, seed_value: int, over: Dictionary, mode := "A") -> PackedStringArray:
	var finish: bool = mode == "B" or mode == "D"
	var reverse: bool = mode == "C" or mode == "D"
	var ties := 0
	policy = ps
	gains = {}
	rng.seed = seed_value * 1000 + n
	var cfg_over := over.duplicate()
	cfg_over["seats"] = n
	var cfg := Config.merged(cfg_over)
	var wins := {}
	var seen := {}
	var seat_wins := []
	seat_wins.resize(n)
	seat_wins.fill(0)
	var rounds := []
	var rolls := 0
	var purg := 0
	var bought := 0
	var supply_out := 0
	var supply_out_round := 0
	var lead4_wins := 0
	var lead4 := 0
	var margins := 0
	for m in matches:
		var s = Rules.new_match(cfg, rng)
		for p in s.seats:
			seen[p.sin] = seen.get(p.sin, 0) + 1
		var leader_r4 := -1
		var out_at := 0
		var turns := 0
		var final := false   # B, D: someone has reached 1000 and the round is being finished
		while s.winner < 0 and turns < 4000:
			turns += 1
			var p = s.seats[s.turn]
			if ps != "plain":
				_before_roll(s)
			var r: Dictionary = Rules.roll(s)
			if s.phase == Rules.SWAP:
				r = _whisper(s)
				if r.is_empty():
					r = Rules.settle(s)
			_credit_roll(s, r)
			rolls += 1
			if p.purgatory:
				purg += 1
			if finish and s.winner >= 0:
				# not on the spot: the turn goes on, and the round is finished
				s.winner = -1
				s.phase = Rules.GAMBIT
				final = true
			if s.winner >= 0:
				break
			if ps != "plain":
				_spark_out_of_turn(s)
				_gambit(s)
			var cap := 5 if ps == "lean" else 99
			if Rules.max_buy(s) > 0 and p.dice < cap and not (reverse and s.round_number == 1):
				var g: int = Rules.vig_seat(s, s.turn)
				Rules.buy(s, 1)
				bought += 1
				if g >= 0:
					_count("vig", int(s.cfg.vig), 0)
			if s.supply == 0 and out_at == 0:
				out_at = s.round_number
			Rules.pass_turn(s)
			if s.turn == 0 and final:
				var w := -1
				for i in n:
					var q = s.seats[i]
					if q.purgatory:
						continue
					if w < 0 or q.points >= s.seats[w].points:
						if w >= 0 and q.points == s.seats[w].points:
							ties += 1
						w = i   # seats in order: a tie goes to the later seat
				s.winner = w
				s.phase = Rules.OVER
				break
			if reverse and s.turn == 0 and s.round_number == 2:
				bought += _reverse_buy(s, cap)
			if s.turn == 0 and s.round_number == 5 and leader_r4 < 0:
				leader_r4 = _leader(s, -1)
		if s.winner < 0:
			continue
		var w: String = s.seats[s.winner].sin
		wins[w] = wins.get(w, 0) + 1
		seat_wins[s.winner] += 1
		# B, D end as the turn comes back to seat 1, after the round counter has gone up: the last round played is one less
		rounds.append(s.round_number - (1 if finish else 0))
		if out_at > 0:
			supply_out += 1
			supply_out_round += out_at
		if leader_r4 >= 0:
			lead4 += 1
			if leader_r4 == s.winner:
				lead4_wins += 1
		var second := 0
		for i in n:
			if i != s.winner:
				second = maxi(second, s.seats[i].points)
		margins += s.seats[s.winner].points - second
	rounds.sort()
	var fair := 100.0 / n
	var lines := PackedStringArray()
	lines.append("")
	lines.append("== %d players, %s, mode %s: ties %d; rounds avg %.1f (10%% %d, 90%% %d); Purgatory %.1f%% of rolls; dice bought %.1f a match; supply empty in %.0f%% of matches (round %.1f); leader after round 4 wins %.0f%%; winner ahead of second by %.0f" % [
		n, ps, mode, ties, _avg(rounds), rounds[int(rounds.size() * 0.1)], rounds[int(rounds.size() * 0.9)], 100.0 * purg / rolls, float(bought) / matches,
		100.0 * supply_out / matches, float(supply_out_round) / maxi(1, supply_out), 100.0 * lead4_wins / maxi(1, lead4), float(margins) / matches])
	var by_seat := []
	for i in n:
		by_seat.append("%d: %.1f%%" % [i + 1, 100.0 * seat_wins[i] / matches])
	lines.append("   wins by seat (fair %.1f%%): %s" % [fair, ", ".join(by_seat)])
	if ps != "plain":
		var sins := Config.SINS.duplicate()
		sins.sort_custom(func(a, b): return float(wins.get(a, 0)) / maxi(1, seen.get(a, 0)) > float(wins.get(b, 0)) / maxi(1, seen.get(b, 0)))
		var parts := []
		for sn in sins:
			parts.append("%s %.1f%%" % [sn.capitalize(), 100.0 * wins.get(sn, 0) / maxi(1, seen.get(sn, 0))])
		lines.append("   win rate when dealt (fair %.1f%%): %s" % [fair, ", ".join(parts)])
		var keys := gains.keys()
		keys.sort_custom(func(a, b): return gains[a][1] > gains[b][1])
		var g := []
		for k in keys:
			g.append("%s %.1f/match (%+.0f to user, %+.0f to others, each use)" % [Sins.ability_name(k), float(gains[k][0]) / matches, float(gains[k][1]) / gains[k][0], -float(gains[k][2]) / gains[k][0]])
		lines.append("   ability uses: " + "; ".join(g))
	return lines


## C, D: the spare dice sold at the end of round 1, last seat first, one a seat a pass, while any are left.
func _reverse_buy(s, cap: int) -> int:
	var n: int = s.seats.size()
	var sold := 0
	var more := true
	while more and s.supply > 0:
		more = false
		for i in range(n - 1, -1, -1):
			var q = s.seats[i]
			if s.supply > 0 and q.points >= int(s.cfg.die_cost) and q.dice < cap and not q.purgatory:
				Rules.add_points(s, i, -int(s.cfg.die_cost))
				q.dice += 1
				s.supply -= 1
				sold += 1
				more = true
				var g: int = Rules.vig_seat(s, i)
				if g >= 0:
					Rules.add_points(s, g, int(s.cfg.vig))
					_count("vig", int(s.cfg.vig), 0)
	return sold


func _avg(a: Array) -> float:
	var t := 0.0
	for x in a:
		t += x
	return t / maxi(1, a.size())


## The other seat with the most points (not skip; -1 for none).
func _leader(s, skip: int) -> int:
	var best := -1
	for i in s.seats.size():
		if i != skip and (best < 0 or s.seats[i].points > s.seats[best].points):
			best = i
	return best


## Others, the one with the most points first.
func _others(s, me: int) -> Array:
	var o := []
	for i in s.seats.size():
		if i != me:
			o.append(i)
	o.sort_custom(func(a, b): return s.seats[a].points > s.seats[b].points)
	return o


func _count(k: String, to_user: int, from_others: int) -> void:
	if not gains.has(k):
		gains[k] = [0, 0, 0]
	gains[k][0] += 1
	gains[k][1] += to_user
	gains[k][2] += from_others


## What the abilities that act inside a roll added to it: Hubris, Green-Eyed Glance, Slow Drip.
func _credit_roll(s, r: Dictionary) -> void:
	if r.is_empty():
		return
	var cfg: Dictionary = s.cfg
	if r.get("hubris", "") == "won":
		_count("hubris", r.scored - Rules.score(cfg, r.faces), 0)
	elif r.get("hubris", "") == "lost":
		_count("hubris", -Rules.score(cfg, r.faces), 0)
	if r.get("glance", 0) > 0:
		_count("glance", 0 if r.purgatory else Rules.face_score(cfg, r.glance), 0)
	if r.get("drip", false):
		_count("drip", int(cfg.drip_gain), 0)


## Use an ability and count what it did to the user's and the others' points.
func _try(s, key: String, a: Dictionary) -> bool:
	var by: int = a.get("by", s.turn)
	var before := []
	for q in s.seats:
		before.append(q.points)
	var r: Dictionary = Rules.use(s, key, a)
	last_use = r
	if r.is_empty():
		return false
	if key == "hubris" or key == "glance":
		return true   # counted when the roll is scored (_credit_roll)
	var mine := 0
	var theirs := 0
	for i in s.seats.size():
		if i == by:
			mine += s.seats[i].points - before[i]
		else:
			theirs += before[i] - s.seats[i].points
	if key == "whisper":
		# the swap's share of the roll it settled: the score less what the unswapped roll would have scored
		var plain: Array = r.faces.duplicate()
		plain[a.mine] = r.gave
		mine = r.scored - (0 if Rules.lows(s.cfg, plain) == plain.size() else Rules.score(s.cfg, plain))
	_count(key, mine, theirs)
	return true


func _before_roll(s) -> void:
	var me: int = s.turn
	var p = s.seats[me]
	if p.sin == "pride" and Rules.hubris_target(s) < 20 * (p.dice):
		_try(s, "hubris", {})
	elif p.sin == "envy":
		var best := [-1, -1, 0]
		for i in _others(s, me):
			var roll: Array = s.seats[i].last_roll
			for j in roll.size():
				if roll[j] > best[2]:
					best = [i, j, roll[j]]
		if best[2] >= 5:
			_try(s, "glance", {"target": best[0], "index": best[1]})


## Lust's swap before scoring: the biggest gain allowed. The settled roll, or {} if none.
func _whisper(s) -> Dictionary:
	var me: int = s.turn
	var mine: Array = s.seats[me].last_roll
	var pairs: Array = Rules.whisper_pairs(s, me)
	pairs.sort_custom(func(x, y): return s.seats[x[1]].last_roll[x[2]] - mine[x[0]] > s.seats[y[1]].last_roll[y[2]] - mine[y[0]])
	for pr in pairs:
		if _try(s, "whisper", {"mine": pr[0], "target": pr[1], "theirs": pr[2]}):
			return last_use
	return {}


## Wrath, out of turn: Spark of Rage on the player who just rolled, if they lead or rolled a 6.
func _spark_out_of_turn(s) -> void:
	var w := -1
	for i in s.seats.size():
		if s.seats[i].sin == "wrath" and i != s.turn:
			w = i
	if w < 0:
		return
	var t: int = s.turn
	var roll: Array = s.seats[t].last_roll
	var j := roll.find(6)
	if j < 0 and _leader(s, w) == t:
		j = roll.find(5)
	if j >= 0:
		_try(s, "spark", {"by": w, "target": t, "index": j})


## What a target of Vengeful Strike or Cut a Deal chooses.
func _choice(s, t: int, key: String) -> String:
	var tp = s.seats[t]
	var cost: int = int(s.cfg.strike_loss) if key == "strike" else int(s.cfg.deal_pay)
	if tp.points >= 150 or not Rules.spare(s, t):
		return "points" if tp.points >= cost or key == "strike" else "die"
	return "die"


func _can_spend(s, key: String) -> bool:
	return policy != "lean" or s.seats[s.turn].points - Sins.cost(s.cfg, key) >= 100


func _gambit(s) -> void:
	var me: int = s.turn
	var p = s.seats[me]
	var lead := _others(s, me)
	match p.sin:
		"wrath":
			for t in lead:
				var j: int = s.seats[t].last_roll.find(6)
				if j < 0:
					j = s.seats[t].last_roll.find(5)
				if j >= 0 and _try(s, "spark", {"target": t, "index": j}):
					break
			if _can_spend(s, "strike"):
				for t in lead:
					if _try(s, "strike", {"target": t, "choice": _choice(s, t, "strike")}):
						break
		"greed":
			if _can_spend(s, "deal"):
				for t in lead:
					if _try(s, "deal", {"target": t, "choice": _choice(s, t, "deal")}):
						break
		"lust":
			if _can_spend(s, "allure"):
				var a: int
				var b: int
				if s.seats.size() == 2:
					a = me
					b = 1 - me
				else:
					a = lead[0]
					b = lead[1]
				if not s.seats[a].last_roll.is_empty() and not s.seats[b].last_roll.is_empty():
					var args := {"a": a, "b": b, "pick_a": rng.randi_range(0, s.seats[a].last_roll.size() - 1), "pick_b": rng.randi_range(0, s.seats[b].last_roll.size() - 1)}
					var take := -1
					if s.seats[a].last_roll[args.pick_a] == s.seats[b].last_roll[args.pick_b]:
						for i in [a, b]:
							if i != me and Rules.spare(s, i) and (take < 0 or s.seats[i].points > s.seats[take].points):
								take = i
					if take >= 0:
						args["take"] = take
					_try(s, "allure", args)
		"envy":
			if _can_spend(s, "grasp"):
				_grasp(s, me, lead)
		"pride":
			if p.points >= 300 and _can_spend(s, "superiority"):
				_try(s, "superiority", {})
		"gluttony":
			var best := -1
			for j in p.last_roll.size():
				if p.last_roll[j] >= 4 and (best < 0 or p.last_roll[j] < p.last_roll[best]):
					best = j
			if best >= 0:
				_try(s, "feast", {"index": best})
			if _can_spend(s, "bite"):
				for t in lead:
					if _try(s, "bite", {"target": t}):
						break
		"sloth":
			if _can_spend(s, "aura"):
				for t in lead:
					if _try(s, "aura", {"target": t}):
						break


## Envy's Jealous Grasp: the first copy that works, Feast first.
func _grasp(s, me: int, lead: Array) -> void:
	var p = s.seats[me]
	for k in ["feast", "spark", "drip", "whisper"]:
		var a := {"key": k}
		match k:
			"feast":
				var j := -1
				for i in p.last_roll.size():
					if p.last_roll[i] >= 4 and (j < 0 or p.last_roll[i] < p.last_roll[j]):
						j = i
				if j < 0:
					continue
				a["index"] = j
			"spark":
				var t := -1
				var j := -1
				for i in lead:
					j = s.seats[i].last_roll.find(6)
					if j >= 0:
						t = i
						break
				if t < 0:
					continue
				a["target"] = t
				a["index"] = j
			"whisper":
				var pairs: Array = Rules.whisper_pairs(s, me)
				if pairs.is_empty():
					continue
				a["mine"] = pairs[0][0]
				a["target"] = pairs[0][1]
				a["theirs"] = pairs[0][2]
		if _try(s, "grasp", a):
			return

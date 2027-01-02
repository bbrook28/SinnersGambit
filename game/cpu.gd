## The CPU player of the step 1 game: the sim's full bot (sim/table_sim.gd, pass=full, every bot fix on), as game code.
## Static functions over game/state.gd, in the style of game/rules.gd. Every move goes through the rules' own calls
## (Rules.use, Rules.buy), so every move is legal. No UI.
##
## A turn, in the order the sim plays it (play_turn does all of it):
## - before_roll(s, b): Pride's Hubris when it is worth more on average (hubris_worth: the exact score odds of its dice,
##   the 70% fall counted, against the number to beat); Envy's Green-Eyed Glance when another player shows a 5 or 6, and
##   in Purgatory always (the rules take a low die there).
## - Rules.roll, then whisper(s, b) when the phase is SWAP (Lust's swap: the player whose best swap, Rules.whisper_best,
##   gains the most; on a roll that would fall the swap costs cfg.whisper_save_cost, so it must gain more than that), else
##   Rules.settle.
## - spark_out_of_turn(s, b): Wrath, on another player's turn, after that player's roll: Spark of Rage on a 6, or a 5 if
##   that player leads Wrath's rivals, when value() says it is worth more than 0.
## - gambit(s, b): the turn's ability. Gluttony's Feast when it is worth more than the die it costs and at least a Bite
##   now (feast); then weigh_turn: each attack on the target where value() is highest, if above 0 (Wrath: the better of
##   Spark and Strike; Greed's Cut a Deal weighed at the targets' mix, deal_mix; Gluttony's Bite; Sloth's Aura), Lust's
##   Charm (not weighed: the richest player the rules let her pick), Pride's Superiority when its expected loss to the
##   attacker beats its cost; Envy's Jealous Grasp on the copy worth most, if worth more than its cost (grasp).
## - wants_buy(s, b): a die when one may be bought and it is likely to be rolled twice or more (buy_worth).
## - toll(s): what the turn player pays for a fall in Danse Macabre, before the turn ends.
## - A target of Vengeful Strike or Cut a Deal answers with choice(s, t, key, b).
## - The attack cap (Stage 13b): a CPU aims no attack at a player a CPU's attack already hit this round (capped, targets;
##   the hits are s.cpu_hits, noted by Rules.use for seats with Seat.cpu set).
## Randomness: only choice() draws, one s.rng.randf() when a Strike's target answers either way (strike_open) or a Deal's target could pay or lend (as Ben's players chose: pay
## 3 times in 5). The rules' own dice draw from s.rng as always.
##
## The bot fixes on, as in every sim since Stage 10b3 and Stage 11d1b (the sim's switches for them, fixsets= and r27=,
## were removed in Stage 13f): whisper (name whose die; the rules
## take the best swap), grasp (copy what is worth most, if worth more than its cost), glance (in Purgatory through the
## rules), hubris (declare when worth more on average), feast (Feast when worth more than the die it costs and at least a
## Bite), deal (targets choose as in Ben's logs), buy (a die only if likely rolled twice or more); the 0.27.0 habits (r27:
## Wrath's one ability its best of Spark and Strike, Feast weighed against a Bite); attack=weigh; the lean bots' cap of 5
## dice counts only their own dice, not borrowed ones (Stage 11d1b).
##
## b, the bot: a Dictionary from bot(); its entries are how the caller lets the bot act and see. The game uses the
## defaults; the sim (sim/table_sim.gd) puts in its counting and its option rows, so the sim and the CPU are one bot.
## - pol(seat) -> "full" or "lean" (lean: a Tier 2 only with 100 points left after paying; no buying past 5 own dice)
## - use(s, key, a) -> Dictionary: make the move (Rules.use's result, {} if refused); every move, attacks included
## - skip(me, t) -> bool: t is never aimed at by me (the sim: a seat locked by its lock=1)
## - prep(s, key, me, t): before a Strike or a Deal on t is weighed or answered (the sim sets its numbers on s.cfg)
## - spark_dmg(s, t, dmg) -> float: Spark of Rage's damage as weighed
## - hubris_bar(s) -> int, hubris_half(n) -> bool: Hubris's number to beat, and whether a lost Hubris scores half
## - choice(s, t, key) -> String: a target's answer (optional: choice() by default)
## - tchoice: "logs" (a Deal's targets choose as in Ben's logs) or "bot" (as a Strike's)
extends RefCounted

const Rules = preload("res://game/rules.gd")
const Sins = preload("res://game/sins.gd")

const LOG_PAY := 0.6      # a Cut a Deal target that can pay or lend pays this often (Ben's logs: 3 of 5)
const LEAN_DICE := 5      # the lean bot buys no die past this many of its own
const LEAN_KEEP := 100    # the lean bot uses a Tier 2 only with this many points left after paying
const DIE_ROLL := 25.0    # a die scores about this much a roll (an estimate for the bots)
const WEIGHT_LEADER := 1.0   # value(): the damage counts in full on my strongest rival ...
const WEIGHT_OTHER := 0.4    # ... and this much on anyone else
const KEYS := {"greed": ["deal"], "gluttony": ["bite"], "sloth": ["aura"]}   # the weighed attacks (Wrath's: weigh_turn)

static var _dists := {}   # Vector2i(cfg.fall_pct, dice) -> {score: chance}, for hubris_worth


## The bot with the game's defaults; over replaces any entry ("policy": "lean" sets pol for every seat).
static func bot(over := {}) -> Dictionary:
	var b := {}
	var policy: String = str(over.get("policy", "full"))
	b["pol"] = func(_seat: int) -> String: return policy
	b["use"] = func(s, key: String, a: Dictionary) -> Dictionary: return Rules.use(s, key, a)
	b["skip"] = func(_me: int, _t: int) -> bool: return false
	b["prep"] = func(_s, _key: String, _me: int, _t: int) -> void: pass
	b["spark_dmg"] = func(_s, _t: int, dmg: float) -> float: return dmg
	b["hubris_bar"] = func(s) -> int: return Rules.hubris_target(s)
	b["hubris_half"] = func(_n: int) -> bool: return false
	b["tchoice"] = "logs"
	for k in over:
		if k != "policy":
			b[k] = over[k]
	return b


## One whole turn for the seat whose turn it is, through the rules, in the sim's order; Wrath's Spark out of turn after
## the roll; then the turn is passed. Returns false if the rules refused to pass (should not happen).
static func play_turn(s, b: Dictionary) -> bool:
	before_roll(s, b)
	Rules.roll(s)
	if s.phase == Rules.SWAP:
		if whisper(s, b).is_empty():
			Rules.settle(s)
	if s.phase == Rules.OVER:
		return true
	spark_out_of_turn(s, b)
	gambit(s, b)
	if wants_buy(s, b):
		Rules.buy(s, 1)
	if Rules.owes(s):
		Rules.pay_toll(s, toll(s))
	return Rules.pass_turn(s)


## What a fall in Danse Macabre is paid with (Rules.owes is true): the only way they can, else the die when it would be
## rolled for fewer points than the price, else the points.
static func toll(s) -> String:
	if Rules.toll_block(s, "points") != "":
		return "die"
	if Rules.toll_block(s, "die") != "":
		return "points"
	return "die" if DIE_ROLL * turns_left(s) < int(s.cfg.fall_loss) else "points"


# ---- before the roll

static func before_roll(s, b: Dictionary) -> void:
	var me: int = s.turn
	var p = s.seats[me]
	if p.sin == "pride":
		if not p.purgatory and hubris_worth(s, b):
			b.use.call(s, "hubris", {})
	elif p.sin == "envy" and p.purgatory:
		b.use.call(s, "glance", {})   # through the rules (glance_pick takes a low die; its rest is checked there)
	elif p.sin == "envy":
		glance_high(s, b)


## Envy out of Purgatory: Glance when another player shows a 5 or 6 (the rules copy the highest die, one pip less).
static func glance_high(s, b: Dictionary) -> void:
	var best := 0
	for i in others(s, s.turn, b):
		for f in s.seats[i].last_roll:
			best = maxi(best, f)
	if best >= 5:
		b.use.call(s, "glance", {})


## Is declaring Hubris worth more on average than not? With the dice Pride rolls now (a Lethargic Aura or a Glance is
## not in it), against the number to beat.
static func hubris_worth(s, b: Dictionary) -> bool:
	var p = s.seats[s.turn]
	var n: int = p.dice
	var bar: int = b.hubris_bar.call(s)
	var add := int(s.cfg.hubris_win_add)
	var half: bool = b.hubris_half.call(n)
	var ev_no := 0.0
	var ev_yes := 0.0
	var d := dist(s.cfg, n)
	for sc in d:
		ev_no += sc * d[sc]
		if sc > bar:
			ev_yes += (sc * int(s.cfg.hubris_win_pct) / 100 + add) * d[sc]
		elif half:
			ev_yes += (sc / 2 / 10 * 10) * d[sc]
	return ev_yes > ev_no


## One roll of n dice: {score: chance}. A 1-3 scores 0 (chance 1/2), a 4, 5 or 6 its 40, 50 or 60 (1/6 each); a roll
## that falls by the rules (cfg.fall_pct of its dice on 1 to 3) scores 0.
static func dist(cfg: Dictionary, n: int) -> Dictionary:
	var ck := Vector2i(int(cfg.fall_pct), n)
	if _dists.has(ck):
		return _dists[ck]
	var d := {Vector2i(0, 0): 1.0}   # [lows, score] -> chance
	for k in n:
		var nd := {}
		for key in d:
			for f in [[1, 0, 0.5], [0, 40, 1.0 / 6.0], [0, 50, 1.0 / 6.0], [0, 60, 1.0 / 6.0]]:
				var nk := Vector2i(key.x + f[0], key.y + f[1])
				nd[nk] = nd.get(nk, 0.0) + d[key] * f[2]
		d = nd
	var out := {}
	for key in d:
		var sc: int = 0 if (n > 0 and key.x * 100 >= int(cfg.fall_pct) * n) else key.y
		out[sc] = out.get(sc, 0.0) + d[key]
	_dists[ck] = out
	return out


# ---- Lust's swap

## Lust's swap before scoring. The settled roll (the Whisper's Rules.use result), or {} if she makes none (the caller
## then settles).
static func whisper(s, b: Dictionary) -> Dictionary:
	var me: int = s.turn
	var mine: Array = s.seats[me].last_roll
	var cost: int = int(s.cfg.whisper_save_cost) if Rules.whisper_costs(s, me) else 0
	var bt := -1
	var bw := []
	var bg := cost
	for t in s.seats.size():
		if t == me or b.skip.call(me, t):
			continue
		var w: Array = Rules.whisper_best(s, me, t)
		if w.is_empty():
			continue
		var g := swap_gain(s, mine, w[0], s.seats[t].last_roll[w[1]])
		if g > bg:
			bt = t
			bw = w
			bg = g
	if bt >= 0:
		return b.use.call(s, "whisper", {"mine": bw[0], "target": bt, "theirs": bw[1]})
	return {}


## Points a Whisper swap gains on an unscored roll (mine): the roll with their face in place of mine at i, against the
## roll as it is; a roll that falls (Rules.falls) scores nothing.
static func swap_gain(s, mine: Array, i: int, got: int) -> int:
	var before: int = 0 if Rules.falls(s.cfg, mine) else Rules.score(s.cfg, mine)
	var after_roll: Array = mine.duplicate()
	after_roll[i] = got
	var after: int = 0 if Rules.falls(s.cfg, after_roll) else Rules.score(s.cfg, after_roll)
	return after - before


# ---- Wrath out of turn

## Wrath's seat and the die of the turn player's roll Spark of Rage would hit: a 6, or a 5 if the turn player leads
## Wrath's rivals; [-1, -1] for no Wrath out of turn, [w, -1] for no such die.
static func spark_spot(s) -> Array:
	var w := -1
	for i in s.seats.size():
		if s.seats[i].sin == "wrath" and i != s.turn:
			w = i
	if w < 0:
		return [-1, -1]
	var t: int = s.turn
	var roll: Array = s.seats[t].last_roll
	var j := roll.find(6)
	if j < 0 and leader(s, w) == t:
		j = roll.find(5)
	return [w, j]


## Wrath, out of turn, after the turn player's roll: Spark of Rage on it when worth more than 0 (the rules refuse it at
## 2 players and in round 1).
static func spark_out_of_turn(s, b: Dictionary) -> void:
	var sp := spark_spot(s)
	var w: int = sp[0]
	if w < 0 or sp[1] < 0:
		return
	var t: int = s.turn
	if b.skip.call(w, t) or capped(s, w, t):
		return
	var roll: Array = s.seats[t].last_roll
	var j: int = roll.find(6) if roll.has(6) else roll.find(5)
	if j < 0 or value(s, w, t, "spark", b) <= 0.0:
		return
	b.use.call(s, "spark", {"by": w, "target": t, "index": j})


# ---- a target's answer

## What a target of Vengeful Strike or Cut a Deal chooses: "points" or "die". A Deal's target that can pay and lend pays
## LOG_PAY of the time (one s.rng.randf()); else it pays if it can. A Strike's target with 150 points or more and a die
## to spare (strike_open) lends the die cfg.strike_lend times in 100 (one s.rng.randf()). Else a Strike's target (and a
## Deal's with tchoice "bot") loses the points with 150 or more or no die to spare, else lends a die.
static func choice(s, t: int, key: String, b: Dictionary) -> String:
	var tp = s.seats[t]
	if key == "deal":
		b.prep.call(s, "deal", s.turn, t)
		if b.tchoice == "logs":
			var pays: bool = tp.points >= int(s.cfg.deal_pay)
			var lends: bool = Rules.spare(s, t)
			if pays and lends:
				return "points" if s.rng.randf() < LOG_PAY else "die"
			return "points" if pays else "die"
	if key == "strike":
		b.prep.call(s, "strike", s.turn, t)
		if strike_open(s, t):
			return "die" if s.rng.randf() * 100.0 < float(s.cfg.strike_lend) else "points"
	var cost: int = int(s.cfg.strike_loss) if key == "strike" else int(s.cfg.deal_pay)
	if tp.points >= 150 or not Rules.spare(s, t):
		return "points" if tp.points >= cost or key == "strike" else "die"
	return "die"


## A Strike's target that answers either way (choice): 150 points or more and a die to spare.
static func strike_open(s, t: int) -> bool:
	return s.seats[t].points >= 150 and Rules.spare(s, t)


# ---- the turn's ability

static func gambit(s, b: Dictionary) -> void:
	var me: int = s.turn
	var p = s.seats[me]
	var lead := others(s, me, b)
	if p.sin == "gluttony":
		feast(s, me, b)
	weigh_turn(s, me, b)
	if p.sin == "envy" and can_spend(s, "grasp", b):
		grasp(s, me, lead, b)


## The die Feast would take: the lowest of the roll's 4s, 5s and 6s (-1 for none).
static func feast_die(p) -> int:
	var fb := -1
	for j in p.last_roll.size():
		if p.last_roll[j] >= 4 and (fb < 0 or p.last_roll[j] < p.last_roll[fb]):
			fb = j
	return fb


## Gluttony's Feast, only when it is worth more than the die it costs, and more than a Bite now.
static func feast(s, me: int, b: Dictionary) -> void:
	var fb := feast_die(s.seats[me])
	if fb >= 0 and feast_value(s) > 0.0 and feast_value(s) >= best_bite(s, me, b):
		b.use.call(s, "feast", {"index": fb})


## Weighing: each attack the turn player has, on the target where it is worth most, if it is worth more than 0.
static func weigh_turn(s, me: int, b: Dictionary) -> void:
	var p = s.seats[me]
	if p.sin == "wrath":
		# one ability a turn: the one worth more, Spark of Rage or Vengeful Strike, on its best target
		var bk := ""
		var bv := 0.0
		var ba := {}
		for key in ["spark", "strike"]:
			if key == "strike" and not can_spend(s, key, b):
				continue
			for t in targets(s, me, b):
				var a := {"target": t}
				var ch := ""
				if key == "spark":
					var roll: Array = s.seats[t].last_roll
					var j: int = roll.find(6) if roll.has(6) else roll.find(5)
					if j < 0:
						continue
					a["index"] = j
				elif not strike_open(s, t):
					ch = _choose(s, t, key, b)
					a["choice"] = ch
				# a target that answers either way is weighed at its mix; it answers only when the Strike is made (the sim's too)
				var v := strike_mix(s, me, t, b) if key == "strike" and ch == "" else value(s, me, t, key, b, ch)
				if v > bv and Rules.block(s, key, a) == "":
					bk = key
					bv = v
					ba = a
		if bk != "":
			if bk == "strike" and not ba.has("choice"):
				ba["choice"] = _choose(s, int(ba.target), "strike", b)
			b.use.call(s, bk, ba)
		return
	if p.sin == "lust":
		charm(s, me, b)
	for key in KEYS.get(p.sin, []):
		weigh_key(s, me, key, b)
	if p.sin == "pride" and can_spend(s, "superiority", b) and not p.armed:
		var cost: int = 0 if Rules.free_attack(s, me, "superiority") else Sins.cost(s.cfg, "superiority")
		var chance := 0.6 if leader(s, -1) == me else 0.3
		if int(s.cfg.superiority_loss) * chance - cost > 0.0:
			b.use.call(s, "superiority", {})


## One attack, on the target where it is worth most, if worth more than 0.
static func weigh_key(s, me: int, key: String, b: Dictionary) -> void:
	if key != "spark" and not can_spend(s, key, b):
		return
	var best := -1
	var best_v := 0.0
	var best_a := {}
	for t in targets(s, me, b):
		var a := {"target": t}
		var ch := ""
		if key == "spark":
			var roll: Array = s.seats[t].last_roll
			var j: int = roll.find(6) if roll.has(6) else roll.find(5)
			if j < 0:
				continue
			a["index"] = j
		elif key == "deal" and b.tchoice == "logs":
			pass   # weighed at the targets' mix below; the target chooses only when the Deal is made
		elif key == "strike" or key == "deal":
			ch = _choose(s, t, key, b)
			a["choice"] = ch
		var v := value(s, me, t, key, b, ch)
		if key == "deal" and b.tchoice == "logs":
			v = deal_mix(s, me, t, b)
		if v > best_v and Rules.block(s, key, a) == "":
			best = t
			best_v = v
			best_a = a
	if best >= 0:
		if key == "deal" and not best_a.has("choice"):
			best_a["choice"] = _choose(s, best, "deal", b)
		b.use.call(s, key, best_a)


## What an attack by me on t is worth: the damage (WEIGHT_LEADER on my strongest rival, WEIGHT_OTHER on others), plus
## what it gives me, less its cost; 100 more if it takes a player on 1000 or more, out of Purgatory, under 1000; less
## Superiority's loss if t is Pride with it armed.
static func value(s, me: int, t: int, key: String, b: Dictionary, ch := "") -> float:
	var cfg: Dictionary = s.cfg
	var tp = s.seats[t]
	var w := WEIGHT_LEADER if t == leader(s, me) else WEIGHT_OTHER
	var dmg := 0.0
	var gain := 0.0
	match key:
		"spark":
			var f: int = 6 if tp.last_roll.has(6) else 5
			dmg = f * 10 - 25 + 0.5 * Rules.spark_loss(cfg)
			dmg = b.spark_dmg.call(s, t, dmg)
		"strike":
			b.prep.call(s, "strike", me, t)
			if ch == "die":
				dmg = DIE_ROLL * int(cfg.strike_rounds)
				gain = dmg
			else:
				dmg = mini(int(cfg.strike_loss), tp.points)
		"deal":
			b.prep.call(s, "deal", me, t)
			if ch == "die":
				dmg = DIE_ROLL * int(cfg.deal_rounds)
			else:
				dmg = mini(int(cfg.deal_pay), tp.points)
			gain = dmg
		"bite":
			dmg = Rules.bite_steal_for(s, me, t)   # 20 plus a fifth of t's lead over me, at most 50
			gain = dmg
		"aura":
			dmg = 14.0   # one die rolled twice, the lower kept: about 14 points off the next roll
			gain = int(cfg.aura_gain)
	var cost: int = 0 if (Sins.tier(key) == 1 or Rules.free_attack(s, me, key)) else Sins.cost(cfg, key)
	var v := w * dmg + gain - cost
	if not tp.purgatory and tp.points >= int(cfg.win) and tp.points - dmg < int(cfg.win):
		v += 100.0
	if tp.sin == "pride" and tp.armed:
		v -= int(cfg.superiority_loss)
	return v


## What a Strike on t is worth to me when it answers either way (strike_open): the die strike_lend times in 100.
static func strike_mix(s, me: int, t: int, b: Dictionary) -> float:
	var q: float = float(s.cfg.strike_lend) / 100.0
	return q * value(s, me, t, "strike", b, "die") + (1.0 - q) * value(s, me, t, "strike", b, "points")


## What a Cut a Deal on t is worth to me with the targets choosing as in Ben's logs (pay LOG_PAY of the time when they
## can do both).
static func deal_mix(s, me: int, t: int, b: Dictionary) -> float:
	var tp = s.seats[t]
	b.prep.call(s, "deal", me, t)
	var pays: bool = tp.points >= int(s.cfg.deal_pay)
	var lends: bool = Rules.spare(s, t)
	if pays and lends:
		return LOG_PAY * value(s, me, t, "deal", b, "points") + (1.0 - LOG_PAY) * value(s, me, t, "deal", b, "die")
	return value(s, me, t, "deal", b, "points" if pays else "die")


## Lust's Charm (not weighed): the player with the most points the rules let her pick (not on 2 dice, not in Purgatory,
## not the same player twice running), when she can pay.
static func charm(s, me: int, b: Dictionary) -> void:
	if not can_spend(s, "charm", b):
		return
	for t in targets(s, me, b):
		if Rules.block(s, "charm", {"target": t}) == "":
			b.use.call(s, "charm", {"target": t})
			return


## Envy's Jealous Grasp: the copy worth most (Feast against the die it costs, Spark by value(), Slow Drip its gain, a
## Whisper swap its points), if worth more than Grasp's cost. lead: the others, the richest first.
static func grasp(s, me: int, lead: Array, b: Dictionary) -> void:
	var p = s.seats[me]
	var opts := []   # [value, args]
	for k in Rules.grasp_seen(s):
		var a := {"key": k}
		var v := 0.0
		match k:
			"feast":
				var j := -1
				for i in p.last_roll.size():
					if p.last_roll[i] >= 4 and (j < 0 or p.last_roll[i] < p.last_roll[j]):
						j = i
				if j < 0:
					continue
				a["index"] = j
				v = feast_value(s)
			"spark":
				var bt := -1
				for i in lead:
					var roll: Array = s.seats[i].last_roll
					if capped(s, me, i) or not (roll.has(6) or roll.has(5)):
						continue
					var vi := value(s, me, i, "spark", b)
					if bt < 0 or vi > v:
						bt = i
						v = vi
				if bt < 0:
					continue
				a["target"] = bt
				a["index"] = s.seats[bt].last_roll.find(6) if s.seats[bt].last_roll.has(6) else s.seats[bt].last_roll.find(5)
			"drip":
				v = float(s.cfg.drip_gain)
			"whisper":
				var bt := -1
				for i in lead:
					var w: Array = Rules.whisper_best(s, me, i, true)
					if w.is_empty():
						continue
					var g: float = (Rules.face_score(s.cfg, s.seats[i].last_roll[w[1]]) - Rules.face_score(s.cfg, p.last_roll[w[0]])) * p.last_mult
					if bt < 0 or g > v:
						bt = i
						v = g
						a["mine"] = w[0]
						a["theirs"] = w[1]
				if bt < 0:
					continue
				a["target"] = bt
			_:
				continue
		opts.append([v, a])
	opts.sort_custom(func(x, y): return x[0] > y[0])
	for o in opts:
		if o[0] - Sins.cost(s.cfg, "grasp") <= 0.0:
			return
		if not b.use.call(s, "grasp", o[1]).is_empty():
			return


# ---- the buy

## A die is bought: one may be bought now (Rules.max_buy: not on a Feast turn, not past the turn's limit), the lean bot
## has under LEAN_DICE of its own (a borrowed die does not count: Stage 11d1b), and it is worth its price (buy_worth).
static func wants_buy(s, b: Dictionary) -> bool:
	var p = s.seats[s.turn]
	return Rules.max_buy(s) > 0 and (b.pol.call(s.turn) != "lean" or own_dice(p) < LEAN_DICE) and buy_worth(s)


## A die bought now is rolled from the next turn; it is worth its price (50) if it is likely to be rolled twice or more
## (about DIE_ROLL a roll).
static func buy_worth(s) -> bool:
	return DIE_ROLL * turns_left(s) >= int(s.cfg.die_cost)


## The dice a player counts against the lean bot's cap: their own, not the ones they hold from another player.
static func own_dice(p) -> int:
	return p.dice - p.held


# ---- helpers

## A target's answer, through b.choice if the caller gave one, else choice().
static func _choose(s, t: int, key: String, b: Dictionary) -> String:
	if b.has("choice"):
		return b.choice.call(s, t, key)
	return choice(s, t, key, b)


## Can the turn player pay for this ability (the lean bot: and keep LEAN_KEEP)?
static func can_spend(s, key: String, b: Dictionary) -> bool:
	var cost: int = 0 if (Sins.tier(key) == 2 and Rules.free_attack(s, s.turn, key)) else Sins.cost(s.cfg, key)
	return b.pol.call(s.turn) != "lean" or s.seats[s.turn].points - cost >= LEAN_KEEP


## The other seat with the most points (not skip; -1 for none).
static func leader(s, skip: int) -> int:
	var best := -1
	for i in s.seats.size():
		if i != skip and (best < 0 or s.seats[i].points > s.seats[best].points):
			best = i
	return best


## The attack cap (Stage 13b; Ben, 2026-12-13: it protects only a person): the CPUs together attack a person at most
## once a round and attack each other freely. True when me is a CPU, t is a person (not a CPU) and t has been hit
## cap_hits times by a CPU's attack this round (s.cpu_hits holds a seat once a hit, noted by Rules.use). A person's
## attacks neither count (Rules._note_cpu_hit) nor are limited here. Rules.cpu_cap_all (only the sim's cpucap=1 sets
## it) brings back the cap of the third session, which held between the CPUs too.
static func capped(s, me: int, t: int) -> bool:
	return s.seats[me].cpu and (Rules.cpu_cap_all or not s.seats[t].cpu) and s.cpu_hits.count(t) >= cap_hits


## The hits a CPU's attacks may make on one player a round (Stage 13b). The game keeps 1; only the sim sets another
## (cap=2, a looser cap simmed for Ben on 2026-12-13). Must be 1 or more: a seat marked a CPU is always capped somewhere.
static var cap_hits := 1


## The others an attack by me may be aimed at: others() less the capped ones. Every attack the bot weighs (Spark,
## Strike, Cut a Deal, Bite, Aura, Charm, and Grasp's copy of Spark) picks from these; with none left the bot weighs
## its other options (no ability, Feast, the buy) as it always did.
static func targets(s, me: int, b: Dictionary) -> Array:
	return others(s, me, b).filter(func(t): return not capped(s, me, t))


## The others, the one with the most points first; b.skip's seats left out.
static func others(s, me: int, b: Dictionary) -> Array:
	var o := []
	for i in s.seats.size():
		if i != me and not b.skip.call(me, i):
			o.append(i)
	o.sort_custom(func(x, y): return s.seats[x].points > s.seats[y].points)
	return o


## What a Feast by the turn player now is worth, against the die it costs. The fed die leaves the game (Stage 11d1) and
## no die is bought on a Feast turn (Stage 11d1c), so the Feast costs the die for every turn left. A Feast also costs
## this turn's buy; that is not counted (11d1b's feast_nobuy row did not count it either).
static func feast_value(s) -> float:
	return float(s.cfg.feast_gain) - DIE_ROLL * turns_left(s)


## The turn player's turns likely left after this one: the points the leader still needs at the leader's pace so far
## (none once someone is on the goal), and at least the rounds Danse Macabre still has to run. An estimate for the bots, not a rule.
static func turns_left(s) -> float:
	var sure: float = Rules.danse_rounds_left(s) if s.danse else 0
	if Rules.final_leader(s) >= 0:
		return sure
	var top := 0
	for q in s.seats:
		top = maxi(top, q.points)
	var pace: float = maxf(80.0, float(top) / maxi(1, s.round_number))
	return maxf(sure, ceilf(maxf(0.0, int(s.cfg.win) - top) / pace))


## The best Voracious Bite I could make now (0 if none): to set Feast against it.
static func best_bite(s, me: int, b: Dictionary) -> float:
	if s.seats[me].sin != "gluttony" or not can_spend(s, "bite", b):
		return 0.0
	var best := 0.0
	for t in targets(s, me, b):
		if Rules.block(s, "bite", {"target": t}) == "":
			best = maxf(best, value(s, me, t, "bite", b))
	return best

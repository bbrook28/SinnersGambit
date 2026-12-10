## The step 1 rules (docs/step1-rules.md). No UI; static functions over game/state.gd.
## A turn: roll(s) (Lust may then whisper or settle), then in the Gambit Phase buy(s, n) and use(s, key, args)
## as often as allowed, then pass_turn(s). block(s, key, args) says in plain words why an ability cannot be used now.
##
## Readings of the Sin cards that the cards do not spell out (reported to Ben, 2026-11-25):
## - "At most once per turn" (Ben, 2026-11-25) counts every use by the player whose turn it is, a copy through Jealous
##   Grasp included; Wrath's Spark of Rage on another player's turn is not a use on Wrath's turn (once a round covers it).
## - A round, for "once a round", "each round" and "this round", runs from the start of your turn to the start of your next.
## - A die taken "for N full rounds" is rolled by the taker on their next N turns, then goes back to its owner.
## - In Purgatory no ability works, the passive ones included, except Green-Eyed Glance (since 0.27.0). A player in
##   Purgatory can be a target.
## - "Targeted" (Superiority) is being chosen by Spark of Rage, Vengeful Strike, Cut a Deal, Whisper of Desire,
##   Entangling Allure, Voracious Bite or Lethargic Aura; not by Green-Eyed Glance, which only copies.
## - A die changed after its roll was scored (Spark of Rage, a copied Whisper) changes that roll's score by the difference.
##   A die another player swaps into your scored roll changes nothing you scored.
##
## Any table from 2 players up plays by cfg.seats. Two readings change with one opponent (Ben's rulings, 2026-11-26):
## - "Not the same target twice running" (Vengeful Strike, Cut a Deal, Voracious Bite) and Jealous Grasp's "not the same
##   one twice running": there is no one else to choose, so it means two of your turns running. Refused on your next turn
##   after a use, open again on the one after (_running).
## - Entangling Allure: Lust is one of the two. Lust and the other player each pick one of their own dice in secret.
##   Match: Lust takes the other player's die. No match: the two dice swap. Only the other player is targeted.
##
## Whisper of Desire's limit (Ben, 2026-11-26): a swap is refused if it is what takes the player to the goal (1000) or
## more. A roll that reaches the goal without the swap can still be swapped. A Whisper copied by Jealous Grasp, after
## scoring, is refused the same way (below the goal before, on it or past it after): Ben confirmed, 2026-11-26.
##
## Green-Eyed Glance (Ben, 2026-11-26, after the 0.20.0 playtest): the copied face stands in for one of Envy's dice,
## which is not rolled (it was an extra die). From then until Stage 10c it could not be used on two of Envy's turns
## running; since Stage 10c (Ben, 2026-12-08, card "Glance with no rest (Rec.)") it can be used on every turn
## (cfg.glance_rest false; true brings the rest back, for the sim).
## Jealous Grasp cannot copy it, as before: it works before the roll, and Grasp is used after it.
##
## Feast (Ben, 2026-11-26, after the 0.21.0 playtest): it gained 120 until 0.26.0 (it was 150; now 90), and it cannot be used on two of the
## player's turns running, at any table size. A Feast copied by Jealous Grasp follows the same rest: Envy cannot Feast
## on two of Envy's turns running.
##
## The three gifts (give points, lend a die, buy a die for another player) were cut by Ben on 2026-11-26.
##
## The end of the match (Ben, 2026-11-28, in 0.25.0): no win on the spot. The match ends at the end of a round (after the
## last seat's turn, in pass_turn) in which a player not in Purgatory is on the goal (1000) or more; the highest such
## score wins. If no one qualifies then, play goes on. The same at every table size. A tie for that highest score is a
## draw (Ben, 2026-12-07, Stage 10b; it went to the later seat from 0.25.0): the tied players share it and no one wins
## (s.draw, final_draw).
## Whisper of Desire's limit is unchanged: a swap still cannot be what takes the player to the goal.
##
## 0.26.0 (Ben, 2026-11-29): Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite are free in the final round
## and for a player within cfg.free_gap (150) of the leader who is not the leader (free_attack; a player tied for the most
## points is a leader). Whisper of Desire is not used on two turns running, like Feast (and Green-Eyed Glance until Stage 10c) (a Whisper
## copied by Jealous Grasp follows the same rest, as a copied Feast does). One die showing 1-3 frees you from Purgatory
## (cfg.escape_lows). Cut a Deal 50 (10 since 0.29.0), Feast 90, Slow Drip under 120, a won Hubris 80 more, Jealous
## Grasp 20 (config.gd).
##
## 0.27.0 (Ben, 2026-11-29): one ability a turn in all, before or after the roll (ONE_A_TURN; a Jealous Grasp copy is
## that one; buying is not an ability; Wrath's Spark of Rage on another player's turn is not Wrath's turn and does not
## count). Entangling Allure only on two players who share a die value (allure_pairs). Green-Eyed Glance takes its die
## itself (glance_pick): the highest die another player shows; in Purgatory it may be used and takes a low die (1-3).
##
## The Master's tithe (Ben, 2026-12-08, Stage 10b4): when a player first passes 500, and again 750, one die is rolled and
## a 1, 2 or 3 sends them into Purgatory (_tithe, in settle). Readings the card does not spell out: it is rolled at the
## end of the player's own roll (the roll's score, a won Hubris and Slow Drip counted), never on an escape roll or a roll
## that fell; a score passed some other way is tithed at the end of their next roll; points stay; both marks passed on one
## roll are two dice, the second only if the first did not send them in.
extends RefCounted

const Config = preload("res://game/config.gd")
const State = preload("res://game/state.gd")
const Sins = preload("res://game/sins.gd")

const FATE := "fate"      # waiting for the roll
const SWAP := "swap"      # Lust has rolled and may swap a die before scoring (whisper or settle)
const GAMBIT := "gambit"  # rolled and free: buy, use abilities, then pass
const END := "end"        # rolled into (or stayed in) Purgatory: the turn is over, only passing is left
const OVER := "over"      # the match is over: someone has won, or a draw (s.draw)

## Why an ability is refused at a two-player table the turn after it was used ("twice running" with one opponent),
## and Feast and Whisper of Desire at any table (Green-Eyed Glance too while cfg.glance_rest is on).
const TWO_RUNNING := "Not on two turns running: open again next turn."
## Why Spark of Rage cannot be used when no other player's last roll has a die it could reroll.
const NO_SPARK := "No die showing 5 or 6."
const FREE_KEYS := ["strike", "aura", "superiority", "bite"]   # free in the final round and close behind the leader
const ONE_A_TURN := "One ability a turn: you have used yours."
const NO_SHARED := "No two players share a die value."
## The abilities whose one choice of player block() tries for itself when none is given yet (Spark of Rage, Whisper of
## Desire and Entangling Allure have their own checks: spark_open, whisper_open, allure_pairs).
const NO_TARGET_YET := ["strike", "deal", "bite", "aura"]


## Why a Whisper of Desire swap is refused when it is what would take the player to the goal.
static func whisper_cross_text(cfg: Dictionary) -> String:
	return "A swap cannot be what takes you to %d." % int(cfg.win)

## The choices every use(s, key, args) needs.
const NEEDS := {"spark": ["target", "index"], "strike": ["target", "choice"], "deal": ["target", "choice"],
	"whisper": ["mine", "target", "theirs"], "allure": ["a", "b", "pick_a", "pick_b"], "glance": [],
	"grasp": ["key"], "vig": [], "hubris": [], "superiority": [], "feast": ["index"], "bite": ["target"], "aura": ["target"], "drip": []}


## A new match. sins: one name a seat, or empty to deal them at random from rng.
static func new_match(cfg: Dictionary, rng, sins: Array = []):
	var s = State.new()
	s.cfg = cfg
	s.rng = rng
	var n := int(cfg.seats)
	if sins.is_empty():
		sins = _deal(rng, n)
	for i in n:
		var p = State.Seat.new()
		p.sin = sins[i]
		p.dice = int(cfg.start_dice)
		s.seats.append(p)
	s.supply = int(cfg.spare_dice)
	return s


## n different Sins in a random order.
static func _deal(rng, n: int) -> Array:
	var deck: Array = Config.SINS.duplicate()
	for i in n:
		var j: int = rng.randi_range(i, deck.size() - 1)
		var t = deck[i]
		deck[i] = deck[j]
		deck[j] = t
	return deck.slice(0, n)


## Every die in the match: the seats' dice and the supply.
static func total_dice(s) -> int:
	var n: int = s.supply
	for p in s.seats:
		n += p.dice
	return n


## Points one face scores.
static func face_score(cfg: Dictionary, f: int) -> int:
	return f * int(cfg.face_points) if f > int(cfg.low_max) else 0


## Points the faces score: a 4, 5 or 6 scores 40, 50 or 60; a 1, 2 or 3 nothing.
static func score(cfg: Dictionary, faces: Array) -> int:
	var total := 0
	for f in faces:
		total += face_score(cfg, f)
	return total


## How many of the faces show 1, 2 or 3.
static func lows(cfg: Dictionary, faces: Array) -> int:
	var n := 0
	for f in faces:
		if f <= int(cfg.low_max):
			n += 1
	return n


## Can this seat give away one of its own dice? No one drops below min_dice, and a die held from another player is not theirs to give.
static func spare(s, seat: int) -> bool:
	var p = s.seats[seat]
	return p.dice - p.held > int(s.cfg.min_dice)


## What a declared Hubris must beat: the points the player before scored on their last roll; 50 if no one has rolled.
static func hubris_target(s) -> int:
	var prev = s.seats[(s.turn + s.seats.size() - 1) % s.seats.size()]
	var bar: int = prev.last_score
	if s.turn_count == 0 and prev.last_roll.is_empty():
		bar = int(s.cfg.hubris_first)
	elif int(s.cfg.hubris_bar) == 1:
		# Option under test: the best roll any other player made since your last turn.
		for i in s.seats.size():
			if i != s.turn:
				bar = maxi(bar, s.seats[i].last_score)
	return maxi(bar, int(s.cfg.hubris_min))


## The Fate Phase: the player whose turn it is rolls all their dice once.
## Returns {} if no roll is due. For Lust with a swap to make: {faces, pending: true}, and the phase is SWAP.
## Else the settled roll (see settle).
static func roll(s) -> Dictionary:
	if s.phase != FATE:
		return {}
	var p = s.seats[s.turn]
	var faces := []
	var aura: bool = p.lethargic
	# Green-Eyed Glance: one die is not rolled; the copied face stands in for it, for this roll only.
	var glanced: int = p.glance
	for i in p.dice - (1 if glanced > 0 else 0):
		var f: int = s.rng.randi_range(1, 6)
		if i == 0 and aura:
			# Lethargic Aura: one die is rolled twice and the lower kept.
			f = mini(f, s.rng.randi_range(1, 6))
		faces.append(f)
	p.lethargic = false
	if glanced > 0:
		faces.append(glanced)
		p.glance = 0
	p.last_roll = faces
	# a die held from another player is in this roll from the first turn after it was taken on (shown only: the
	# screen rings a borrowed die once a roll was made with it, and shows a waiting slot before; Ben, Stage 7e B2)
	for l in s.loans:
		if l.taker == s.turn and not l.fresh:
			l.rolled = true
	var extra := {"aura": aura, "glance": glanced}
	if p.sin == "lust" and not p.purgatory and not p.used_t1 and p.used.is_empty() and not whisper_pairs(s, s.turn).is_empty() \
			and s.turn_count - int(p.last_used.get("whisper", -99)) > s.seats.size():
		s.phase = SWAP
		extra.merge({"faces": faces, "pending": true})
		return extra
	return settle(s, extra)


## Score the roll on the table and end the Fate Phase (after roll, or after Lust's swap or refusal).
## Returns {faces, scored, purgatory (in it after the roll), escaped (freed by this roll),
## hubris ("" not declared, "won", "lost"), beat (what Hubris had to beat), drip (Slow Drip paid), aura, glance,
## tithe (the Master's dice: [{at, face, fell}], _tithe; purgatory is true after a fall)}.
static func settle(s, extra := {}) -> Dictionary:
	var p = s.seats[s.turn]
	var faces: Array = p.last_roll
	var low := lows(s.cfg, faces)
	var was_in: bool = p.purgatory
	var escaped := false
	if was_in:
		# The escape roll: enough lows free you, and it is never checked for Purgatory.
		escaped = low >= int(s.cfg.escape_lows)
		p.purgatory = not escaped
	else:
		p.purgatory = low == faces.size()
	var scored := 0 if p.purgatory else score(s.cfg, faces)
	p.last_mult = 0 if p.purgatory else 1
	var hubris := ""
	var beat := 0
	if p.hubris:
		p.hubris = false
		beat = hubris_target(s)
		if not p.purgatory:
			hubris = "won" if scored > beat else "lost"
			if hubris == "won":
				# As ruled (Ben, 2026-11-26; 80 since 0.26.0): 100 percent of the roll plus hubris_win_add (80). The 80 is for
				# the roll, not per die, so a die changed after the roll (Spark of Rage) counts once and the 80 stays. last_mult stays whole: at 150 percent
				# such a die would count once, not one and a half times.
				p.last_mult = int(s.cfg.hubris_win_pct) / 100
				scored = scored * int(s.cfg.hubris_win_pct) / 100 + int(s.cfg.hubris_win_add)
			else:
				p.last_mult = 0
				scored = 0
				add_points(s, s.turn, -int(s.cfg.hubris_fail_loss))
	p.last_score = scored
	add_points(s, s.turn, scored)
	# Slow Drip: a free Sloth who scores under drip_under (120) gains drip_gain (40) more.
	var drip := false
	if p.sin == "sloth" and not p.purgatory and scored < int(s.cfg.drip_under):
		drip = true
		add_points(s, s.turn, int(s.cfg.drip_gain))
		_log(s, "drip")
	var tithe := _tithe(s, was_in)
	# No win here: the match ends at the end of a round (pass_turn, final_leader).
	s.phase = END if p.purgatory else GAMBIT
	var r := {"faces": faces.duplicate(), "scored": scored, "purgatory": p.purgatory, "escaped": escaped,
		"hubris": hubris, "beat": beat, "drip": drip, "aura": false, "glance": 0, "tithe": tithe}
	r.merge(extra, true)
	return r


## The Master's tithe (Ben, 2026-12-08, Stage 10b4), at the end of a settled roll that is not an escape roll and did not
## fall: for each score of cfg.tithe_at (500, 750) the player is on or past and has not been tithed for, one die is
## rolled, and a 1 to cfg.tithe_low (3) sends them into Purgatory; their points stay. Each score is tithed once a match.
## A score reached some other way (an ability, The Vig) is tithed at the end of their next roll. After a fall the next
## score waits. Returns one {at, face, fell} a die rolled, in order ([] for none).
static func _tithe(s, was_in: bool) -> Array:
	var p = s.seats[s.turn]
	var out := []
	if was_in or p.purgatory:
		return out
	for m in s.cfg.get("tithe_at", []):
		var at := int(m)
		if p.points < at or p.tithed.has(at):
			continue
		p.tithed.append(at)
		var face: int = s.rng.randi_range(1, 6)
		var fell: bool = face <= int(s.cfg.tithe_low)
		out.append({"at": at, "face": face, "fell": fell})
		if fell:
			p.purgatory = true
			break
	return out


## Dice the player whose turn it is can buy now: what they can pay for, the supply holds, and the turn still allows
## (buys_a_turn: one die a turn; after Feast the die bought back is that one).
static func max_buy(s) -> int:
	if s.phase != GAMBIT:
		return 0
	var p = s.seats[s.turn]
	return maxi(0, mini(mini(s.supply, p.points / int(s.cfg.die_cost)), int(s.cfg.buys_a_turn) - p.bought))


## The seat The Vig pays when this seat buys a die: a free Greed who is not the buyer; else -1.
static func vig_seat(s, buyer: int) -> int:
	for i in s.seats.size():
		if i != buyer and s.seats[i].sin == "greed" and not s.seats[i].purgatory:
			return i
	return -1


## Buy n dice from the supply. False (and nothing changes) if it is not allowed.
static func buy(s, n: int) -> bool:
	if n < 1 or n > max_buy(s):
		return false
	var p = s.seats[s.turn]
	add_points(s, s.turn, -n * int(s.cfg.die_cost))
	p.dice += n
	p.bought += n
	s.supply -= n
	var g := vig_seat(s, s.turn)
	if g >= 0:
		add_points(s, g, n * int(s.cfg.vig))
	return true


## Is this ability free for this seat now? Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite, in the final
## round, or for a player within cfg.free_gap of the leader who is not the leader (0.26.0).
static func free_attack(s, seat: int, key: String) -> bool:
	if not FREE_KEYS.has(key):
		return false
	if final_leader(s) >= 0:
		return true
	var top := 0
	for q in s.seats:
		top = maxi(top, q.points)
	var mine: int = s.seats[seat].points
	return mine < top and top - mine <= int(s.cfg.get("free_gap", 150))


## What this ability costs this seat now: 0 when free_attack says so.
static func cost_now(s, seat: int, key: String) -> int:
	return 0 if free_attack(s, seat, key) else Sins.cost(s.cfg, key)


## The seat holding the score to beat if the round ended now: the highest score of the goal or more, out of Purgatory; on
## a tie the later of the tied seats (the match would be a draw: final_draw). -1 if no one qualifies. While it is not -1
## the round is the final round.
static func final_leader(s) -> int:
	var best := -1
	for i in s.seats.size():
		var q = s.seats[i]
		if q.purgatory or q.points < int(s.cfg.win):
			continue
		if best < 0 or q.points >= s.seats[best].points:
			best = i
	return best


## Does another qualifying seat share the final leader's score (the round would end in a draw)? The final leader is the
## later of the tied seats, so only earlier seats are checked.
static func final_tied(s) -> bool:
	var w := final_leader(s)
	if w < 0:
		return false
	for i in w:
		var q = s.seats[i]
		if not q.purgatory and q.points == s.seats[w].points:
			return true
	return false


## The seats that would share a draw if the round ended now: every qualifying seat on the highest score, in seat order,
## when there are two or more; [] otherwise.
static func final_draw(s) -> Array:
	var w := final_leader(s)
	if w < 0:
		return []
	var out := []
	for i in s.seats.size():
		var q = s.seats[i]
		if not q.purgatory and q.points == s.seats[w].points:
			out.append(i)
	return out if out.size() >= 2 else []


## End the turn; the next seat's Fate Phase begins. False before the roll and after the match has ended.
## At the end of a round (the last seat's turn) the match ends if final_leader names a seat: phase OVER, and s.winner, or
## on a tie for the highest score a draw (s.draw holds the tied seats, s.winner stays -1). It still returns true.
static func pass_turn(s) -> bool:
	if s.phase != GAMBIT and s.phase != END:
		return false
	# Dice taken for a time: each of the taker's turns that ends, after the one they were taken on, uses one up.
	for l in s.loans.duplicate():
		if l.taker != s.turn:
			continue
		if l.fresh:
			l.fresh = false
			continue
		l.left -= 1
		if l.left <= 0:
			s.seats[l.taker].dice -= 1
			s.seats[l.taker].held -= 1
			s.seats[l.owner].dice += 1
			s.loans.erase(l)
	if s.turn == s.seats.size() - 1:
		var w := final_leader(s)
		if w >= 0:
			s.draw = final_draw(s)
			s.winner = w if s.draw.is_empty() else -1
			s.phase = OVER
			return true
	s.turn = (s.turn + 1) % s.seats.size()
	s.turn_count += 1
	if s.turn == 0:
		s.round_number += 1
	s.phase = FATE
	# A new round begins for this player.
	var p = s.seats[s.turn]
	p.used_t1 = false
	p.used_t2 = false
	p.used = {}
	p.bought = 0
	p.spark_used = false
	p.armed = false
	p.hubris = false
	p.glance = 0
	return true


## Change a seat's points; they never go below 0. Returns the change that happened. Reaching 350 opens Tier 2 for good.
static func add_points(s, seat: int, delta: int) -> int:
	var p = s.seats[seat]
	var before: int = p.points
	p.points = maxi(0, before + delta)
	if p.points >= int(s.cfg.tier2_at):
		p.tier2 = true
	return p.points - before


# ---- abilities

## The swaps Whisper of Desire allows this seat: [mine (index in their roll), target (seat), theirs (index)], their die higher.
static func whisper_pairs(s, seat: int) -> Array:
	var out := []
	var mine: Array = s.seats[seat].last_roll
	for t in s.seats.size():
		if t == seat:
			continue
		var theirs: Array = s.seats[t].last_roll
		for i in mine.size():
			for j in theirs.size():
				if theirs[j] > mine[i]:
					out.append([i, t, j])
	return out


## Would swapping this seat's die showing gave for a die showing got be what takes them to the goal (cfg.win)?
## Before scoring (Lust): the roll with the swap reaches it and the roll without does not. copy (Jealous Grasp, after
## scoring): they are below it now and the changed die puts them on it or past it.
static func whisper_crosses(s, seat: int, gave: int, got: int, copy := false) -> bool:
	var p = s.seats[seat]
	var cfg: Dictionary = s.cfg
	var win := int(cfg.win)
	var change: int = face_score(cfg, got) - face_score(cfg, gave)
	if copy:
		return p.points < win and p.points + change * p.last_mult >= win
	var roll: Array = p.last_roll
	var low: int = lows(cfg, roll)
	var plain: int = 0 if low == roll.size() else score(cfg, roll)
	var low_after: int = low - (1 if gave <= int(cfg.low_max) else 0) + (1 if got <= int(cfg.low_max) else 0)
	var swapped: int = 0 if low_after == roll.size() else score(cfg, roll) + change
	return p.points + plain < win and p.points + swapped >= win


## Is there a swap Whisper of Desire allows this seat that is not refused by whisper_crosses?
static func whisper_open(s, seat: int, copy := false) -> bool:
	for pr in whisper_pairs(s, seat):
		if not whisper_crosses(s, seat, s.seats[seat].last_roll[pr[0]], s.seats[pr[1]].last_roll[pr[2]], copy):
			return true
	return false


## The swap Whisper of Desire takes with target t (0.29.0: the player chooses only whose die): [mine, theirs], indices in
## the two last rolls, of the allowed swap (their die higher, not refused by whisper_crosses) that gains the most
## points; on a tie, your lowest die for their highest. [] if there is none.
static func whisper_best(s, seat: int, t: int, copy := false) -> Array:
	var mine: Array = s.seats[seat].last_roll
	var theirs: Array = s.seats[t].last_roll
	var best := []
	var key := []
	for i in mine.size():
		for j in theirs.size():
			if theirs[j] <= mine[i] or whisper_crosses(s, seat, mine[i], theirs[j], copy):
				continue
			var k := [face_score(s.cfg, theirs[j]) - face_score(s.cfg, mine[i]), -mine[i], theirs[j]]
			var better: bool = best.is_empty()
			for x in 3:
				if better or k[x] != key[x]:
					better = better or k[x] > key[x]
					break
			if better:
				best = [i, j]
				key = k
	return best


## Does any player but this seat show a die Spark of Rage could reroll (5 or 6) in their last roll?
static func spark_open(s, seat: int) -> bool:
	for i in s.seats.size():
		if i == seat:
			continue
		for f in s.seats[i].last_roll:
			if f >= int(s.cfg.spark_min):
				return true
	return false


## Do these two players' last rolls share a die value?
static func shares_value(s, a: int, b: int) -> bool:
	for f in s.seats[a].last_roll:
		if s.seats[b].last_roll.has(f):
			return true
	return false


## The pairs Entangling Allure may be used on now (0.27.0: they share a die value): [a, b] with a before b. At two
## players Lust is one of the two.
static func allure_pairs(s, seat: int) -> Array:
	var n: int = s.seats.size()
	var out := []
	for x in n:
		for y in range(x + 1, n):
			if n > 2 and (x == seat or y == seat):
				continue
			if n == 2 and x != seat and y != seat:
				continue
			if not s.seats[x].last_roll.is_empty() and not s.seats[y].last_roll.is_empty() and shares_value(s, x, y):
				out.append([x, y])
	return out


## The die Green-Eyed Glance copies for this seat (0.27.0): [seat, index] of the highest die another player shows; in
## Purgatory the highest low die (1-3) another player shows. [] if there is none. Ties: the first in seat order after this seat.
static func glance_pick(s, seat: int) -> Array:
	var n: int = s.seats.size()
	var low: bool = s.seats[seat].purgatory
	var best := []
	var best_f := 0
	for k in range(1, n):
		var i: int = (seat + k) % n
		var roll: Array = s.seats[i].last_roll
		for j in roll.size():
			var f: int = roll[j]
			if low and f > int(s.cfg.low_max):
				continue
			if f > best_f:
				best_f = f
				best = [i, j]
	return best


## The Tier 1 abilities used in the last round (since this player's last turn), newest first, each once: what Jealous Grasp sees.
static func grasp_seen(s) -> Array:
	var out := []
	for i in range(s.t1_log.size() - 1, -1, -1):
		var e: Dictionary = s.t1_log[i]
		if e.turn <= s.turn_count - s.seats.size():
			break
		if not out.has(e.key):
			out.append(e.key)
	return out


## The one ability that may be used in Purgatory (0.27.0: Glance takes a low die there); every other is blocked.
const PURGATORY_OK := ["glance"]


## Why the ability cannot be used now, in plain words; "" if it can. The player is the one whose turn it is, unless
## a.by names another seat (Spark of Rage out of turn). Only the choices present in a are checked, so the screen can
## ask before every choice is made. a.copy: Envy is using it through Jealous Grasp (already paid for).
static func block(s, key: String, a: Dictionary = {}) -> String:
	if s.phase == OVER:
		return "The match is over."
	if not NEEDS.has(key):
		return "No such ability."
	var copy: bool = a.get("copy", false)
	var seat: int = a.get("by", s.turn)
	var p = s.seats[seat]
	var cfg: Dictionary = s.cfg
	if not copy and Sins.sin_of(key) != p.sin:
		return "Not this Sin's ability."
	if p.purgatory and not PURGATORY_OK.has(key):
		return "No abilities in Purgatory."
	if Sins.PASSIVE.has(key) and not copy:
		return "Always on."
	if key == "spark" and seat != s.turn:
		if s.phase == SWAP:
			return "Wait for the roll to be scored."
		if p.spark_used:
			return "Once a round."
	else:
		if seat != s.turn:
			return "Not your turn."
		var need := GAMBIT
		if key == "hubris" or key == "glance":
			need = FATE
		elif key == "whisper" and not copy:
			need = SWAP
		if s.phase != need:
			return {FATE: "Before you roll.", SWAP: "Before scoring.", GAMBIT: "After your roll."}[need]
		# Ben, 2026-11-25: every ability at most once per turn by the player whose turn it is.
		if p.used.has(key):
			return "Already used this turn."
		if not copy and not p.used.is_empty():
			return ONE_A_TURN
		if copy:
			pass
		elif Sins.tier(key) == 1:
			if p.used_t1:
				return "One Tier 1 a turn."
			if key == "spark" and p.spark_used:
				return "Once a round."
		else:
			if not p.tier2:
				return "Tier 2 opens at %d points." % int(cfg.tier2_at)
			if p.used_t2:
				return "One Tier 2 a turn."
			if p.points < cost_now(s, seat, key):
				return "Costs %d: not enough points." % Sins.cost(cfg, key)
	# the target
	var t: int = a.get("target", -1)
	if a.has("target"):
		if t == seat or t < 0 or t >= s.seats.size():
			return "Choose another player."
		if ["strike", "deal", "bite"].has(key) and p.last_target.get(key, -1) == t and _running(s, p, key):
			return TWO_RUNNING if s.seats.size() == 2 else "Not the same target twice running."
	elif NO_TARGET_YET.has(key):
		# No player chosen yet: open only if at least one can be picked, else the reason the first one cannot. At two
		# players that is TWO_RUNNING on the turn after a use; without this the screen armed it with no one to tap.
		var first := ""
		var open := false
		for i in s.seats.size():
			if i == seat or open:
				continue
			var with_target: Dictionary = a.duplicate()
			with_target["target"] = i
			var w := block(s, key, with_target)
			open = w == ""
			if first == "":
				first = w
		if not open and first != "":
			return first
	var tp = s.seats[t] if t >= 0 and t < s.seats.size() else null
	match key:
		"spark":
			if tp == null and not a.has("target") and not spark_open(s, seat):
				return NO_SPARK
			if tp != null:
				var ok := false
				for f in tp.last_roll:
					ok = ok or f >= int(cfg.spark_min)
				if not ok:
					return NO_SPARK
				if a.has("index") and (a.index < 0 or a.index >= tp.last_roll.size() or tp.last_roll[a.index] < int(cfg.spark_min)):
					return "Choose a die showing 5 or 6."
		"strike":
			if tp != null and a.get("choice", "") == "die" and not spare(s, t):
				return "No one can go below %d dice." % int(cfg.min_dice)
		"deal":
			if tp != null:
				var can_pay: bool = tp.points >= int(cfg.deal_pay)
				if not can_pay and not spare(s, t):
					return "They have neither %d points nor a spare die." % int(cfg.deal_pay)
				if a.get("choice", "") == "points" and not can_pay:
					return "They do not have %d points." % int(cfg.deal_pay)
				if a.get("choice", "") == "die" and not spare(s, t):
					return "No one can go below %d dice." % int(cfg.min_dice)
		"whisper":
			if s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size():
				return TWO_RUNNING
			if whisper_pairs(s, seat).is_empty():
				return "No other player shows a die higher than one of yours."
			if not whisper_open(s, seat, copy):
				return whisper_cross_text(cfg)
			if tp != null and not a.has("mine"):
				var higher := false
				for g in tp.last_roll:
					for f in p.last_roll:
						higher = higher or g > f
				if not higher:
					return "No die higher than one of yours."
				if whisper_best(s, seat, t, copy).is_empty():
					return whisper_cross_text(cfg)
			if tp != null and a.has("mine") and a.has("theirs"):
				if a.mine < 0 or a.mine >= p.last_roll.size() or a.theirs < 0 or a.theirs >= tp.last_roll.size():
					return "Choose a die."
				if tp.last_roll[a.theirs] <= p.last_roll[a.mine]:
					return "Their die must be higher than yours."
				if whisper_crosses(s, seat, p.last_roll[a.mine], tp.last_roll[a.theirs], copy):
					return whisper_cross_text(cfg)
		"allure":
			for k in ["a", "b"]:
				if a.has(k):
					# With one opponent, Lust is one of the two.
					if a[k] < 0 or a[k] >= s.seats.size() or (a[k] == seat and s.seats.size() > 2):
						return "Choose two other players."
					if s.seats[a[k]].last_roll.is_empty():
						return "They have not rolled yet."
					var pick: String = "pick_" + k
					if a.has(pick) and (a[pick] < 0 or a[pick] >= s.seats[a[k]].last_roll.size()):
						return "Choose a die."
			if a.has("a") and a.has("b") and a.a == a.b:
				return "Choose two different players."
			# 0.27.0: only two players who share a die value
			if a.has("a") and a.has("b") and not shares_value(s, a.a, a.b):
				return "They share no die value."
			if not a.has("a") and allure_pairs(s, seat).is_empty():
				return NO_SHARED
			if a.has("take") and a.take == seat:
				return "You cannot take your own die."
			if a.has("take") and (not [a.get("a", -1), a.get("b", -1)].has(a.take) or not spare(s, a.take)):
				return "No one can go below %d dice." % int(cfg.min_dice)
		"glance":
			# no rest since Stage 10c (Ben, 2026-12-08); cfg.glance_rest brings it back for the sim
			if cfg.get("glance_rest", false) and s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size():
				return TWO_RUNNING
			# 0.27.0: the die is taken for you (glance_pick)
			if glance_pick(s, seat).is_empty():
				return "No die showing 1, 2 or 3 to copy." if p.purgatory else "No one has rolled yet."
		"grasp":
			if a.has("key"):
				if not Sins.GRASP_OK.has(a.key):
					return "It works before the roll is scored: too late to copy." if ["hubris", "glance"].has(a.key) else "Always on: nothing to copy."
				if not grasp_seen(s).has(a.key):
					return "Not used this round."
				if p.last_grasp == a.key and _running(s, p, "grasp"):
					return TWO_RUNNING if s.seats.size() == 2 else "Not the same one twice running."
				var sub: Dictionary = a.duplicate()
				sub.erase("key")
				sub["copy"] = true
				return block(s, a.key, sub)
			else:
				# Nothing chosen to copy yet: open only if at least one ability seen this round can be copied now. Else the
				# reason the newest copyable one cannot (Slow Drip when Envy scored 120 or more, Spark of Rage with no 5 or
				# 6 shown, the one copied last turn); without this the screen armed it with nothing to pick.
				var first := ""
				for k in grasp_seen(s):
					var w := block(s, "grasp", {"key": k})
					if w == "":
						return ""
					if first == "" and Sins.GRASP_OK.has(k):
						first = w
				return first if first != "" else "No Tier 1 ability to copy this round."
		"superiority":
			if p.armed:
				return "Already armed."
		"feast":
			if s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size():
				return TWO_RUNNING
			if not spare(s, seat):
				return "No one can go below %d dice." % int(cfg.min_dice)
			if score(cfg, p.last_roll) == 0:
				return "No die showing 4, 5 or 6 in your roll."
			if a.has("index") and (a.index < 0 or a.index >= p.last_roll.size() or face_score(cfg, p.last_roll[a.index]) == 0):
				return "Choose a die showing 4, 5 or 6."
		"drip":
			if p.last_score >= int(cfg.drip_under):
				return "You scored %d or more this turn." % int(cfg.drip_under)
	return ""


## Use an ability with every choice made (NEEDS). Returns {} (and nothing changes) if it is not allowed, else what
## happened: always {ok, key, by}; "superiority": [seats whose Superiority fired] where someone was targeted; and per
## ability: spark {target, was, face, change, lost}; strike/deal {target, choice, paid}; whisper {target, gave, got, + the
## settled roll before scoring}; allure {a, b, face_a, face_b, match, take}; glance {target, face}; grasp {copied, + the
## copy's result}; feast {face, gain}; bite {target, stolen}; aura {target}; drip {gain}.
static func use(s, key: String, a: Dictionary = {}) -> Dictionary:
	if block(s, key, a) != "":
		return {}
	for k in NEEDS[key]:
		if not a.has(k):
			return {}
	var copy: bool = a.get("copy", false)
	var seat: int = a.get("by", s.turn)
	var p = s.seats[seat]
	var cfg: Dictionary = s.cfg
	var r := {"ok": true, "key": key, "by": seat, "superiority": []}
	if seat == s.turn:
		p.used[key] = true
	# pay, and mark the use
	if not copy:
		if Sins.tier(key) == 1:
			if seat == s.turn:
				p.used_t1 = true
			if key == "spark":
				p.spark_used = true
			_log(s, key)
		else:
			p.used_t2 = true
			r["free"] = free_attack(s, seat, key)
			add_points(s, seat, -cost_now(s, seat, key))
	var t: int = a.get("target", -1)
	match key:
		"spark":
			_targeted(s, seat, t, r)
			var was: int = s.seats[t].last_roll[a.index]
			var face: int = s.rng.randi_range(1, 6)
			var change := _change_die(s, t, a.index, face)
			var lost := 0
			if face <= int(cfg.low_max):
				lost = -add_points(s, t, -int(cfg.spark_loss))
			r.merge({"target": t, "was": was, "face": face, "change": change, "lost": lost})
		"strike", "deal":
			_targeted(s, seat, t, r)
			p.last_target[key] = t
			p.last_used[key] = s.turn_count
			var paid := 0
			if a.choice == "die":
				_take_die(s, t, seat, int(cfg[key + "_rounds"]))
			elif key == "strike":
				paid = -add_points(s, t, -int(cfg.strike_loss))
			else:
				paid = -add_points(s, t, -int(cfg.deal_pay))
				add_points(s, seat, paid)
			r.merge({"target": t, "choice": a.choice, "paid": paid})
		"whisper":
			_targeted(s, seat, t, r)
			p.last_used[key] = s.turn_count
			var gave: int = p.last_roll[a.mine]
			var got: int = s.seats[t].last_roll[a.theirs]
			s.seats[t].last_roll[a.theirs] = gave
			if copy:
				_change_die(s, seat, a.mine, got)   # already scored: the better die changes the score
				r.merge({"target": t, "gave": gave, "got": got})
			else:
				p.last_roll[a.mine] = got
				r.merge(settle(s))
				r.merge({"target": t, "gave": gave, "got": got})
		"allure":
			# With one opponent Lust is one of the two, and does not target or take from themselves.
			for i in [a.a, a.b]:
				if i != seat:
					_targeted(s, seat, i, r)
			var pa = s.seats[a.a]
			var pb = s.seats[a.b]
			var fa: int = pa.last_roll[a.pick_a]
			var fb: int = pb.last_roll[a.pick_b]
			var take: int = -1
			if fa == fb:
				# a match: Lust takes one of the two dice, for good, if its owner can spare it
				take = a.get("take", -1)
				for i in [a.a, a.b]:
					if take < 0 and i != seat and spare(s, i):
						take = i
				if take >= 0:
					s.seats[take].dice -= 1
					s.seats[take].last_roll.remove_at(a.pick_a if take == a.a else a.pick_b)
					p.dice += 1
			else:
				pa.last_roll[a.pick_a] = fb
				pb.last_roll[a.pick_b] = fa
			r.merge({"a": a.a, "b": a.b, "face_a": fa, "face_b": fb, "match": fa == fb, "take": take})
		"glance":
			var gp := glance_pick(s, seat)
			t = gp[0]
			p.glance = s.seats[t].last_roll[gp[1]]
			p.last_used[key] = s.turn_count
			r.merge({"target": t, "face": p.glance})
		"grasp":
			p.last_grasp = a.key
			p.last_used[key] = s.turn_count
			var sub: Dictionary = a.duplicate()
			sub.erase("key")
			sub["copy"] = true
			var got_r := use(s, a.key, sub)
			r["superiority"] = got_r.get("superiority", [])
			got_r.erase("superiority")
			got_r.erase("key")
			r.merge(got_r)
			r["copied"] = a.key
		"hubris":
			p.hubris = true
			r["beat"] = hubris_target(s)
		"superiority":
			p.armed = true
		"feast":
			var f: int = p.last_roll[a.index]
			p.last_roll.remove_at(a.index)
			p.dice -= 1
			s.supply += 1
			p.last_used[key] = s.turn_count
			add_points(s, seat, int(cfg.feast_gain))
			r.merge({"face": f, "gain": int(cfg.feast_gain)})
		"bite":
			_targeted(s, seat, t, r)
			p.last_target[key] = t
			p.last_used[key] = s.turn_count
			var stolen := -add_points(s, t, -int(cfg.bite_steal))
			add_points(s, seat, stolen)
			r.merge({"target": t, "stolen": stolen})
		"aura":
			_targeted(s, seat, t, r)
			s.seats[t].lethargic = true
			add_points(s, seat, int(cfg.aura_gain))
			r["target"] = t
		"drip":
			add_points(s, seat, int(cfg.drip_gain))
			r["gain"] = int(cfg.drip_gain)
	return r


## Does "twice running" still hold for this ability's last use? With other players to choose from it holds until
## another is chosen. With one opponent (Ben, 2026-11-26) it holds on the user's next turn only.
static func _running(s, p, key: String) -> bool:
	if s.seats.size() > 2:
		return true
	return s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size()


static func _log(s, key: String) -> void:
	s.t1_log.append({"turn": s.turn_count, "key": key})


## Someone is targeted: an armed, free Pride makes the attacker lose 20, once.
static func _targeted(s, attacker: int, target: int, r: Dictionary) -> void:
	var tp = s.seats[target]
	if tp.sin == "pride" and tp.armed and not tp.purgatory:
		tp.armed = false
		add_points(s, attacker, -int(s.cfg.superiority_loss))
		r.superiority.append(target)


## A die of a scored roll changes face: the roll's score and the player's points change by the difference. Returns it.
static func _change_die(s, seat: int, index: int, face: int) -> int:
	var p = s.seats[seat]
	var delta: int = (face_score(s.cfg, face) - face_score(s.cfg, p.last_roll[index])) * p.last_mult
	p.last_roll[index] = face
	p.last_score = maxi(0, p.last_score + delta)
	return add_points(s, seat, delta)


## One of the owner's dice goes to the taker for that many of the taker's turns.
static func _take_die(s, owner: int, taker: int, rounds: int) -> void:
	s.seats[owner].dice -= 1
	s.seats[taker].dice += 1
	s.seats[taker].held += 1
	s.loans.append({"owner": owner, "taker": taker, "left": rounds, "fresh": true, "rolled": false})

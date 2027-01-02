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
## - Round 1 is roll and buy only (Stage 11d1): no ability works before cfg.abilities_round (2), Slow Drip and Spark of
##   Rage on another player's turn included (awake). Tribute does not sleep: it counts from round 1 (Ben, 2026-12-11).
##   Both of a Sin's abilities open then; the 350-point gate for the second is gone.
## - "Targeted" (Superiority) is being chosen by Spark of Rage, Vengeful Strike, Cut a Deal, Whisper of Desire,
##   Charm, Voracious Bite or Lethargic Aura; not by Green-Eyed Glance, which only copies.
## - A die changed after its roll was scored (Spark of Rage, a copied Whisper) changes that roll's score by the difference.
##   A die another player swaps into your scored roll changes nothing you scored.
##
## Any table from 2 players up plays by cfg.seats. Two readings change with one opponent (Ben's rulings, 2026-11-26):
## - "Not the same target twice running" (Vengeful Strike, Cut a Deal, Voracious Bite) and Jealous Grasp's "not the same
##   one twice running": there is no one else to choose, so it means two of your turns running. Refused on your next turn
##   after a use, open again on the one after (_running).
## - Spark of Rage (Ben's card "Spark only on Wrath's turn (Rec.)", 2026-12-10, in Stage 11d1): only on Wrath's own
##   turn, where it is that turn's one ability.
##
## Whisper of Desire's limit (Ben, 2026-11-26): a swap is refused if it is what takes the player to the goal (1000) or
## more. What the swap costs counts, the 50 on a falling roll and the 20 an armed Superiority takes (Ben, 2026-12-27,
## cards "Count the 50 (Recommended)" and "Count the 20 (Recommended)"): it is refused only if the player would really end
## on the goal or more. A roll that reaches the goal without the swap can still be swapped. A Whisper copied by Jealous Grasp, after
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
## count). Green-Eyed Glance takes its die itself (glance_pick): the highest die another player shows; in Purgatory it
## may be used and takes a low die (1-3). (0.27.0's Entangling Allure rule went with Allure in Stage 11d1.)
##
## Stage 11d1, the final rule set of Stage 11 (Ben's cards of 2026-12-10, build/main_screen/MAIN_SCREEN_STAGES.md,
## "After the Gluttony round"):
## - Purgatory when at least cfg.fall_pct (70) percent of a roll's dice show 1 to 3 (falls); never on an escape roll. The
##   Master's tithe (Stage 10b4 to 11c) is gone.
## - Feast gains 90 and the fed die leaves the game (s.gone counts such dice; it went to the supply). Voracious Bite steals
##   20 plus a fifth of the target's lead over Gluttony before the Bite, to the nearest 10, at most 50 (bite_steal_for).
## - Tribute replaces The Vig: when another player gains points from an ability, Greed gains a fifth of it, to the
##   nearest 10, from nowhere (the other player keeps all theirs); not while Greed is in Purgatory; from round 1
##   (_tribute). The gain is gross (Ben, 2026-12-11): what the ability gave its user, its cost not counted against it (a
##   Bite that steals 30 for 20 gained 30; a Superiority loss on the way does not count either); a Whisper's gain is the
##   swapped roll's score less the unswapped roll's (the 50 it paid not counted); at a roll, a won Hubris's 80, Slow
##   Drip's 40 and a Glance's copied die count as one gain for that roll; rounding was half up (25 paid 10) until Stage
##   11d1c, when it became down (below).
## - Charm replaces Entangling Allure: the player picked lends Lust a die for her next turn, as a Cut a Deal die (not from
##   a player on 2 dice), cost 30, not the same player twice running, not a player in Purgatory (Ben, 2026-12-11).
##   Whisper of Desire may swap away a fall: any swap on a roll that would fall costs cfg.whisper_save_cost (50), whether
##   or not it lifts the roll out (Ben, 2026-12-11; whisper_costs); a swap on a roll that would not fall stays free.
## - Green-Eyed Glance copies the highest die shown less cfg.glance_less (1) pip, out of Purgatory (a copied 1 stays a 1).
## - At 2 players Spark of Rage only on Wrath's own turn (above).
## - Both abilities open in round 2 (cfg.abilities_round; awake).
##
## Stage 11d1c (Ben's card "Both (Rec.)", after Stage 11d1b's sim): Tribute's fifth is rounded down to the nearest 10
## (a gain of 40 pays 0, Feast's 70 pays 10: _tribute, round10_down); Feast gains 70 (config.gd); no die is bought on a
## turn the player Feasts. Read both ways (Ben's words: "a player can't buy a die on a turn they Feast"): after a Feast
## this turn max_buy is 0 (fed_this_turn; the Buy token says why, FED_NO_BUY); after a die bought this turn Feast is refused
## (BOUGHT_NO_FEAST). A Feast copied by Jealous Grasp is a Feast here too (it sets last_used.feast and goes through
## block's "feast" case).
##
## Stage 11d2 (Ben's card "Build the recommended row (Rec.)", after Stage 11d1d's sim): Tribute pays a sixth
## (cfg.tribute_part 6), still rounded down to the nearest 10 (a gain under 60 pays 0, 60 to 119 pays 10); at a two-player
## table a Spark of Rage reroll that lands 1 to 3 costs its target nothing (spark_loss; the die still scores 0).
##
## Danse Macabre (Ben's cards, 2026-12-29): it starts when a player out of Purgatory reaches cfg.danse_at (700) and stays on
## to the end of the match (danse_check, s.danse). While it is on: the four attacks of FREE_KEYS are free (free_attack); a
## new fall into Purgatory costs the player a die for good or cfg.fall_loss (50) points, their choice (s.toll, owes,
## toll_block, pay_toll), before the turn can end. A roll that starts it cannot owe, and a failed escape costs nothing more.
## The match ends as said above, but not before every player has had cfg.danse_turns (2) turns in it: danse_rounds_left,
## final_round.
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
const TWO_RUNNING := "You used it last turn. You can use it again next turn."
## Why Spark of Rage cannot be used when no other player's last roll has a die it could reroll.
const NO_SPARK := "No die showing 5 or 6."
const FREE_KEYS := ["strike", "aura", "superiority", "bite"]   # free in Danse Macabre and close behind the leader
const ONE_A_TURN := "You’ve already used your one ability this turn."
## Why every ability is refused in round 1 (Stage 11d1: abilities open in round 2, cfg.abilities_round).
static func asleep_text(cfg: Dictionary) -> String:
	return "Abilities awaken in round %d." % int(cfg.abilities_round)
## Why Spark of Rage is refused on another player's turn at a two-player table (Stage 11d1).
const OWN_TURN_TWO := "At two players, only on your own turn."
## The abilities whose one choice of player block() tries for itself when none is given yet (Spark of Rage and Whisper
## of Desire have their own checks: spark_open, whisper_open).
const NO_TARGET_YET := ["strike", "deal", "bite", "aura", "charm"]
## The abilities that keep "not the same target twice running" (_running).
const ONE_TARGET_RUNNING := ["strike", "deal", "bite", "charm"]


## Why a Whisper of Desire swap is refused when it is what would take the player to the goal.
static func whisper_cross_text(cfg: Dictionary) -> String:
	return "A swap can’t take you to %d." % int(cfg.win)


## Why a Whisper of Desire swap on a roll that would fall is refused: its cost is more than Lust has.
static func whisper_save_text(cfg: Dictionary) -> String:
	return "You need %d points to swap a roll that sends you to Purgatory." % int(cfg.whisper_save_cost)


## Why Charm cannot pick a player in Purgatory (Ben, 2026-12-11).
const NO_CHARM_PURGATORY := "You can’t pick a player in Purgatory."
## Why no die can be bought after a Feast this turn, and why Feast is refused after a die was bought (Stage 11d1c).
const FED_NO_BUY := "You can’t buy a die on a turn you Feast."
const BOUGHT_NO_FEAST := "You can’t Feast on a turn you bought a die."
## The other refusals a button's short line is made from (ui/table/shared.gd _short compares with these, never with words
## of its own, so a reworded reason keeps its short line).
const SAME_PLAYER := "You can’t pick the same player twice in a row."
const SAME_COPY := "You can’t copy the same ability twice in a row."
const NO_HIGHER_DIE := "No other player shows a die higher than your lowest."
const NO_COPY := "There’s no ability to copy this round."


## Why an ability is refused when its player has too few points for it.
static func cost_text(cfg: Dictionary, key: String) -> String:
	return "You need %d points to use it." % Sins.cost(cfg, key)


## Why a die cannot leave a player who has only the least number of dice.
static func min_dice_text(cfg: Dictionary) -> String:
	return "Every player has to keep at least %d dice." % int(cfg.min_dice)


## Why a player cannot choose to pay for Cut a Deal.
static func cannot_pay_text(cfg: Dictionary) -> String:
	return "They don’t have %d points." % int(cfg.deal_pay)


## Why Cut a Deal cannot pick a player who can neither pay nor lend.
static func no_deal_text(cfg: Dictionary) -> String:
	return "They don’t have %d points or a spare die." % int(cfg.deal_pay)


## The choices every use(s, key, args) needs.
const NEEDS := {"spark": ["target", "index"], "strike": ["target", "choice"], "deal": ["target", "choice"],
	"whisper": ["mine", "target", "theirs"], "charm": ["target"], "glance": [],
	"grasp": ["key"], "tribute": [], "hubris": [], "superiority": [], "feast": ["index"], "bite": ["target"], "aura": ["target"], "drip": []}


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
	s.danse_turns.resize(n)
	s.danse_turns.fill(0)
	return s


## n different Sins in a random order.
static func _deal(rng, n: int) -> Array:
	return deal_from(rng, Config.SINS, n)


## n of these Sins, different, in a random order (Stage 13d2: setup deals the CPUs from the Sins the people left).
static func deal_from(rng, sins: Array, n: int) -> Array:
	var deck: Array = sins.duplicate()
	for i in n:
		var j: int = rng.randi_range(i, deck.size() - 1)
		var t = deck[i]
		deck[i] = deck[j]
		deck[j] = t
	return deck.slice(0, n)


## Every die the match started with: the seats' dice, the supply, and the dice that left the game (s.gone), without the
## ones given to the player with the fewest points (s.given).
static func total_dice(s) -> int:
	var n: int = s.supply + s.gone - s.given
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


## Does this roll fall into Purgatory (Stage 11d1): at least cfg.fall_pct (70) percent of its dice show 1, 2 or 3?
## (Not asked of an escape roll.) An empty roll never falls.
static func falls(cfg: Dictionary, faces: Array) -> bool:
	return not faces.is_empty() and lows(cfg, faces) * 100 >= int(cfg.fall_pct) * faces.size()


## Have the Sins woken (Stage 11d1)? Round 1 is roll and buy only; every ability works from cfg.abilities_round.
static func awake(s) -> bool:
	return s.round_number >= int(s.cfg.abilities_round)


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


## What a declared Hubris must beat: the points the player before scored on their last roll (0 if they have not rolled).
## The match's first roll had its own bar of 50 (cfg.hubris_first) until Stage 11d2: with round 1 roll and buy only
## (cfg.abilities_round) no one can declare Hubris before the player before has rolled, so it was removed (Ben's card
## "Delete dead Hubris code (Rec.)").
static func hubris_target(s) -> int:
	var prev = s.seats[(s.turn + s.seats.size() - 1) % s.seats.size()]
	var bar: int = prev.last_score
	if int(s.cfg.hubris_bar) == 1:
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
	danse_check(s)
	if s.danse:
		s.danse_turns[s.turn] += 1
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
	p.slowed = aura
	if glanced > 0:
		faces.append(glanced)
		p.glance = 0
	p.last_roll = faces
	# a die held from another player is in this roll from the first turn after it was taken on (shown only: the
	# screen rings a borrowed die once a roll was made with it, and shows a waiting slot before; Ben, Stage 7e B2)
	for l in s.loans:
		if l.taker == s.turn and not l.fresh:
			l.rolled = true
	var extra := {"glance": glanced}
	if p.sin == "lust" and awake(s) and not p.purgatory and not p.used_t1 and p.used.is_empty() and not whisper_pairs(s, s.turn).is_empty() \
			and s.turn_count - int(p.last_used.get("whisper", -99)) > s.seats.size():
		s.phase = SWAP
		extra.merge({"faces": faces, "pending": true, "aura": aura})
		return extra
	return settle(s, extra)


## Score the roll on the table and end the Fate Phase (after roll, or after Lust's swap or refusal).
## Returns {faces, scored, purgatory (in it after the roll), escaped (freed by this roll),
## hubris ("" not declared, "won", "lost", "fell": declared, but the roll went into Purgatory), beat (what Hubris had to beat), drip (Slow Drip paid), aura, glance,
## tribute (what Tribute paid Greed for the roll's ability gains: {seat, gain}, or {})}.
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
		p.purgatory = falls(s.cfg, faces)
	s.toll = s.danse and p.purgatory and not was_in   # as it stood before this roll scores: starting it costs nothing
	var scored := 0 if p.purgatory else score(s.cfg, faces)
	p.last_mult = 0 if p.purgatory else 1
	var hubris := ""
	var beat := 0
	if p.hubris:
		p.hubris = false
		beat = hubris_target(s)
		if p.purgatory:
			hubris = "fell"   # #99: the fall scores 0 by itself; said only so the match log can count and name the call
		else:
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
	# Slow Drip: a free Sloth who scores under drip_under (180) gains drip_gain (40) more.
	var drip := false
	if p.sin == "sloth" and awake(s) and not p.purgatory and scored < int(s.cfg.drip_under):
		drip = true
		add_points(s, s.turn, int(s.cfg.drip_gain))
		_log(s, "drip")
	# Tribute on the roll's ability gains: a won Hubris's 80, Slow Drip's 40, the die Green-Eyed Glance copied
	var gained := 0
	if hubris == "won":
		gained += scored - score(s.cfg, faces)
	if drip:
		gained += int(s.cfg.drip_gain)
	if int(extra.get("glance", 0)) > 0 and not p.purgatory:
		gained += face_score(s.cfg, int(extra.glance))
	var tribute := _tribute(s, s.turn, gained)
	var slowed: bool = p.slowed   # from the match, not from roll(): Lust's swap or refusal settles a roll made before it
	p.slowed = false
	# No win here: the match ends at the end of a round (pass_turn, final_leader).
	s.phase = END if p.purgatory else GAMBIT
	var r := {"faces": faces.duplicate(), "scored": scored, "purgatory": p.purgatory, "escaped": escaped,
		"hubris": hubris, "beat": beat, "drip": drip, "aura": slowed, "glance": 0, "tribute": tribute}
	r.merge(extra, true)
	danse_check(s)
	return r


## Tribute (Stage 11d1): a free Greed who is not seat gains gained (gross) / cfg.tribute_part (a sixth since Stage 11d2), rounded down
## to 10 (Stage 11d1c), from nowhere, from round 1 (Ben, 2026-12-11: Tribute does not sleep). Returns {seat, gain}, or {}
## when nothing is paid.
static func _tribute(s, seat: int, gained: int) -> Dictionary:
	if gained <= 0:
		return {}
	var g := tribute_seat(s, seat)
	var gain := round10_down(float(gained) / float(int(s.cfg.tribute_part)))
	if g < 0 or gain <= 0:
		return {}
	add_points(s, g, gain)
	return {"seat": g, "gain": gain}


## To the nearest 10, a half up (5 is 10, 4 is 0): Voracious Bite's fifth of the lead.
static func round10(x: float) -> int:
	return int(floor((x + 5.0) / 10.0)) * 10


## Down to 10 (9.9 is 0, 14 is 10): Tribute's fifth since Stage 11d1c (a gain of 40 pays 0, of 70 pays 10). The small
## epsilon keeps a whole fifth whole: 50 / 5 is 10 exactly in floats, but a sum of floats might land at 9.999...
## What a Spark of Rage reroll that lands 1 to 3 costs its target: cfg.spark_loss (10), or cfg.spark_loss_two (0) at a
## two-player table (Ben's card "Build the recommended row (Rec.)", Stage 11d2). The die scores 0 either way.
static func spark_loss(cfg: Dictionary) -> int:
	return int(cfg.spark_loss_two) if int(cfg.seats) == 2 else int(cfg.spark_loss)


## The word for 1/n on screen ("a fifth", "a sixth"): Tribute's part (cfg.tribute_part). Unknown parts say "1/n of".
static func part_word(n: int) -> String:
	var words := {2: "half", 3: "a third", 4: "a quarter", 5: "a fifth", 6: "a sixth", 8: "an eighth", 10: "a tenth"}
	return str(words.get(n, "1/%d of" % n))


static func round10_down(x: float) -> int:
	return int(floor(x / 10.0 + 0.000001)) * 10


## Dice the player whose turn it is can buy now: what they can pay for, the supply holds, and the turn still allows
## (buys_a_turn: one die a turn; none on a turn they Feast, Stage 11d1c).
static func max_buy(s) -> int:
	if s.phase != GAMBIT or fed_this_turn(s, s.turn):
		return 0
	var p = s.seats[s.turn]
	return maxi(0, mini(mini(s.supply, p.points / int(s.cfg.die_cost)), int(s.cfg.buys_a_turn) - p.bought))


## Did this seat Feast on this turn (its own, or a copy by Jealous Grasp)? Stage 11d1c: then no die is bought.
static func fed_this_turn(s, seat: int) -> bool:
	return seat == s.turn and int(s.seats[seat].last_used.get("feast", -99)) == s.turn_count



## The seat Tribute pays when this seat gains points from an ability: a free Greed who is not that seat; else -1.
static func tribute_seat(s, seat: int) -> int:
	for i in s.seats.size():
		if i != seat and s.seats[i].sin == "greed" and not s.seats[i].purgatory:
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
	return true


## Is this ability free for this seat now? Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite, in Danse
## Macabre, or for a player within cfg.free_gap of the leader who is not the leader (0.26.0).
static func free_attack(s, seat: int, key: String) -> bool:
	if not FREE_KEYS.has(key):
		return false
	if s.danse:
		return true
	var top := 0
	for q in s.seats:
		top = maxi(top, q.points)
	var mine: int = s.seats[seat].points
	return mine < top and top - mine <= int(s.cfg.get("free_gap", 150))


## What this ability costs this seat now: 0 when free_attack says so.
static func cost_now(s, seat: int, key: String) -> int:
	return 0 if free_attack(s, seat, key) else Sins.cost(s.cfg, key)


## The price the screen shows for an ability now (Ben's card "Show 50 points (Recommended)", 2026-12-29): cost_now, and for
## Whisper of Desire what a swap costs while the turn player's roll waits to be scored and would fall. Only to be read:
## use() takes that cost itself (whisper_costs), so nothing may charge this one. Before a roll, last_roll is the last
## turn's, so it says nothing. A Jealous Grasp copy never pays it.
static func price_now(s, seat: int, key: String) -> int:
	if key == "whisper" and s.phase == SWAP and seat == s.turn and whisper_costs(s, seat):
		return int(s.cfg.whisper_save_cost)
	return cost_now(s, seat, key)


## The seat holding the score to beat if the round ended now: the highest score of the goal or more, out of Purgatory; on
## a tie the later of the tied seats (the match would be a draw: final_draw). -1 if no one qualifies. Whether the round is
## also the last one: final_round.
static func final_leader(s) -> int:
	var best := -1
	for i in s.seats.size():
		var q = s.seats[i]
		if q.purgatory or q.points < int(s.cfg.win):
			continue
		if best < 0 or q.points >= s.seats[best].points:
			best = i
	return best


## Who leads in Danse Macabre: every seat out of Purgatory on the highest score, whatever it is, in seat order (two or more
## on a tie); [] before it starts and with everyone in Purgatory. The room's look, its roses, and the crown go by this; who
## would win the match: final_leader.
static func danse_leaders(s) -> Array:
	var out := []
	if not s.danse:
		return out
	for i in s.seats.size():
		var q = s.seats[i]
		if q.purgatory:
			continue
		if not out.is_empty() and q.points > s.seats[out[0]].points:
			out = []
		if out.is_empty() or q.points == s.seats[out[0]].points:
			out.append(i)
	return out


## Danse Macabre starts, if it has not, once a player out of Purgatory is on cfg.danse_at or more. Asked after every roll and
## ability, and before a roll and the end of a turn.
static func danse_check(s) -> void:
	for q in s.seats:
		if not q.purgatory and q.points >= int(s.cfg.danse_at):
			s.danse = true


## Whole rounds still to play after this one before every player has had cfg.danse_turns turns in Danse Macabre, if it is on.
static func danse_rounds_left(s) -> int:
	var least := int(s.cfg.danse_turns)
	for i in s.seats.size():
		var to_come: bool = i > s.turn or (i == s.turn and s.phase == FATE)   # they still roll in this round
		least = mini(least, int(s.danse_turns[i]) + (1 if to_come else 0))
	return int(s.cfg.danse_turns) - least


## Is this the round that ends the match, as things stand: someone out of Purgatory is on the goal, and after it every
## player has had their turns in Danse Macabre? The one answer for "last turn" and "final round" anywhere.
static func final_round(s) -> bool:
	return final_leader(s) >= 0 and danse_rounds_left(s) == 0


## Why the turn player cannot pay for their fall this way ("die" or "points"); "" if they can. A borrowed die is not
## theirs to pay with, and no one drops below cfg.min_dice.
static func toll_block(s, how: String) -> String:
	if not s.toll:
		return "Nothing is owed."
	if how == "die":
		return "" if spare(s, s.turn) else min_dice_text(s.cfg)
	if how == "points":
		return "" if s.seats[s.turn].points >= int(s.cfg.fall_loss) else "You don’t have %d points." % int(s.cfg.fall_loss)
	return "No such price."


## Must the turn player still pay for their fall? Not if they can pay neither way. Worked out each time it is asked: a
## Spark of Rage on their turn may take the points they had when they fell.
static func owes(s) -> bool:
	return s.toll and (toll_block(s, "die") == "" or toll_block(s, "points") == "")


## The die they would pay with, its place in their roll: the last that is their own (borrowed dice are the last of a roll).
static func toll_index(s) -> int:
	var p = s.seats[s.turn]
	return p.last_roll.size() - 1 - p.held


## The turn player pays for their fall: "die" (the last die of the roll that is their own; it leaves the game) or "points".
## Returns {how, index, face (the die), lost (points)}, or {} (and nothing changes) if it is not allowed.
static func pay_toll(s, how: String) -> Dictionary:
	if toll_block(s, how) != "":
		return {}
	var p = s.seats[s.turn]
	var r := {"how": how, "index": -1, "face": 0, "lost": 0}
	if how == "die":
		r.index = toll_index(s)
		r.face = p.last_roll[r.index]
		p.last_roll.remove_at(r.index)
		p.dice -= 1
		s.gone += 1
	else:
		r.lost = -add_points(s, s.turn, -int(s.cfg.fall_loss))
	s.toll = false
	return r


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


## End the turn; the next seat's Fate Phase begins. False before the roll, after the match has ended, and while the
## player still has to pay for a fall (owes).
## At the end of a round (the last seat's turn) the match ends if it was the final round (final_round): phase OVER, and s.winner, or
## on a tie for the highest score a draw (s.draw holds the tied seats, s.winner stays -1). It still returns true.
static func pass_turn(s) -> bool:
	if (s.phase != GAMBIT and s.phase != END) or owes(s):
		return false
	s.toll = false
	danse_check(s)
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
		if final_round(s):
			s.draw = final_draw(s)
			s.winner = w if s.draw.is_empty() else -1
			s.phase = OVER
			return true
	s.turn = (s.turn + 1) % s.seats.size()
	s.turn_count += 1
	s.given_to = -1
	if s.turn == 0:
		s.round_number += 1
		last_place_die(s)
		s.cpu_hits = []   # the CPUs' attack cap is per round (Stage 13b)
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


## The last-place die (cfg.last_die_round, last_die_every): as such a round begins the player with the fewest points gets
## one new die to keep, from outside the pot, in Purgatory or not; of tied players the one in the later seat (Ben's card
## "The later player (Recommended)"). They roll it from their next turn. s.given_to says who got it.
static func last_place_die(s) -> void:
	var every: int = int(s.cfg.last_die_every)
	var first: int = int(s.cfg.last_die_round)
	if every <= 0 or s.round_number < first or (s.round_number - first) % every != 0:
		return
	var low := 0
	for i in s.seats.size():
		if s.seats[i].points <= s.seats[low].points:
			low = i
	s.seats[low].dice += 1
	s.given += 1
	s.given_to = low


## Change a seat's points; they never go below 0. Returns the change that happened.
static func add_points(s, seat: int, delta: int) -> int:
	var p = s.seats[seat]
	var before: int = p.points
	p.points = maxi(0, before + delta)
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


## Would swapping this seat's die showing gave for seat t's showing got be what takes them to the goal (cfg.win)? What t's
## armed Superiority takes for it is off the total.
## Before scoring (Lust): the roll with the swap, its cost paid (whisper_costs), reaches it and the roll without does
## not. copy (Jealous Grasp, after scoring): with Grasp paid for they are below it, and the changed die puts them on it or
## past it. Asked before Grasp is paid for (block) and after (use's copy), so its cost is taken off only while it is owed.
static func whisper_crosses(s, seat: int, t: int, gave: int, got: int, copy := false) -> bool:
	var p = s.seats[seat]
	var cfg: Dictionary = s.cfg
	var win := int(cfg.win)
	var change: int = face_score(cfg, got) - face_score(cfg, gave)
	var toll := superiority_toll(s, t)
	if copy:
		var owed: int = 0 if p.used.has("grasp") else cost_now(s, seat, "grasp")
		return p.points - owed < win and p.points - owed - toll + change * p.last_mult >= win
	var roll: Array = p.last_roll
	var plain: int = 0 if falls(cfg, roll) else score(cfg, roll)
	var swapped: int = 0 if falls(cfg, _swapped(roll, gave, got)) else score(cfg, roll) + change
	var cost: int = int(cfg.whisper_save_cost) if whisper_costs(s, seat) else 0
	return p.points + plain < win and p.points + swapped - cost - toll >= win


## The roll with one die showing gave turned to got.
static func _swapped(roll: Array, gave: int, got: int) -> Array:
	var out: Array = roll.duplicate()
	out[out.find(gave)] = got
	return out


## What this seat's roll scores with its die showing gave turned to got: before scoring (Lust), the swapped roll's
## points, 0 if it falls (the cost of a swap on a falling roll is the same for every swap, so it is left out); for a copy
## (Jealous Grasp, after scoring, no fall), the change the copied die makes, times the roll's multiplier.
static func whisper_result(s, seat: int, gave: int, got: int, copy := false) -> int:
	var p = s.seats[seat]
	if copy:
		return (face_score(s.cfg, got) - face_score(s.cfg, gave)) * p.last_mult
	var swapped := _swapped(p.last_roll, gave, got)
	return 0 if falls(s.cfg, swapped) else score(s.cfg, swapped)


## Would this swap, before scoring, lift Lust's roll out of a fall (Stage 11d1)? Never for a copy (it comes after scoring).
static func whisper_saves(s, seat: int, gave: int, got: int, copy := false) -> bool:
	if copy:
		return false
	var roll: Array = s.seats[seat].last_roll
	return falls(s.cfg, roll) and not falls(s.cfg, _swapped(roll, gave, got))


## Does a swap now cost cfg.whisper_save_cost (50)? Every swap on Lust's roll before scoring when that roll would fall,
## whether or not the swap lifts it out (Ben, 2026-12-11). Never for a copy (it comes after scoring).
static func whisper_costs(s, seat: int, copy := false) -> bool:
	return not copy and falls(s.cfg, s.seats[seat].last_roll)


## Why this one swap is refused ("" if it is allowed): it takes the player to the goal, or it is on a falling roll and
## Lust cannot pay for it (whisper_costs).
static func whisper_refused(s, seat: int, t: int, gave: int, got: int, copy := false) -> String:
	if whisper_crosses(s, seat, t, gave, got, copy):
		return whisper_cross_text(s.cfg)
	if whisper_costs(s, seat, copy) and s.seats[seat].points < int(s.cfg.whisper_save_cost):
		return whisper_save_text(s.cfg)
	return ""


## Is there a swap Whisper of Desire allows this seat that is not refused (whisper_refused)?
static func whisper_open(s, seat: int, copy := false) -> bool:
	return whisper_why(s, seat, copy) == ""


## Why no swap is open to this seat ("" if one is): the reason of the first refused pair, the goal's before the cost's.
static func whisper_why(s, seat: int, copy := false) -> String:
	var first := ""
	for pr in whisper_pairs(s, seat):
		var w := whisper_refused(s, seat, pr[1], s.seats[seat].last_roll[pr[0]], s.seats[pr[1]].last_roll[pr[2]], copy)
		if w == "":
			return ""
		if first == "" or w == whisper_cross_text(s.cfg):
			first = w
	return first


## The swap Whisper of Desire takes with target t (0.29.0: the player chooses only whose die): [mine, theirs], indices in
## the two last rolls, of the allowed swap (their die higher, not refused by whisper_refused) whose roll then scores
## the most; on a tie, your lowest die for their highest. [] if there is none.
## Stage 11e: ranked by the roll's result (whisper_result: a swap that leaves the roll falling scores 0), not by the two
## faces' difference. With today's numbers the two pick the same swap (a low die swapped out always gains the most and
## is what lifts a fall), but that was by luck of the numbers, not by design.
static func whisper_best(s, seat: int, t: int, copy := false) -> Array:
	var mine: Array = s.seats[seat].last_roll
	var theirs: Array = s.seats[t].last_roll
	var best := []
	var key := []
	for i in mine.size():
		for j in theirs.size():
			if theirs[j] <= mine[i] or whisper_refused(s, seat, t, mine[i], theirs[j], copy) != "":
				continue
			var k := [whisper_result(s, seat, mine[i], theirs[j], copy), -mine[i], theirs[j]]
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


## The die Green-Eyed Glance copies for this seat (0.27.0): [seat, index] of the highest die another player shows; in
## Purgatory the highest low die (1-3) another player shows. [] if there is none. Ties: the first in seat order after this
## seat. What it copies is glance_face of that die.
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


## The face Green-Eyed Glance copies from a die showing f (Stage 11d1): f less cfg.glance_less (1) pip, never under 1;
## in Purgatory f as it is.
static func glance_face(s, seat: int, f: int) -> int:
	if s.seats[seat].purgatory:
		return f
	return maxi(1, f - int(s.cfg.glance_less))


## Voracious Bite's steal from seat t by seat by (Stage 11d1): cfg.bite_steal (20) plus a fifth (cfg.bite_lead_part) of
## t's lead over by, to the nearest 10, at most cfg.bite_max (50) in all; never more than t has.
static func bite_steal_for(s, by: int, t: int) -> int:
	var lead: int = maxi(0, s.seats[t].points - s.seats[by].points)
	var want: int = mini(int(s.cfg.bite_max), int(s.cfg.bite_steal) + round10(float(lead) / float(int(s.cfg.bite_lead_part))))
	return mini(want, s.seats[t].points)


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
		return "Not this Sin’s ability."
	if not awake(s):
		return asleep_text(cfg)
	if p.purgatory and not PURGATORY_OK.has(key):
		return "No abilities in Purgatory."
	if Sins.PASSIVE.has(key) and not copy:
		return "Always on."
	if key == "spark" and seat != s.turn:
		if s.seats.size() == 2:
			return OWN_TURN_TWO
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
			if p.used_t2:
				return "One Tier 2 a turn."
			if p.points < cost_now(s, seat, key):
				return cost_text(cfg, key)
	# the target
	var t: int = a.get("target", -1)
	if a.has("target"):
		if t == seat or t < 0 or t >= s.seats.size():
			return "Choose another player."
		if ONE_TARGET_RUNNING.has(key) and p.last_target.get(key, -1) == t and _running(s, p, key):
			return TWO_RUNNING if s.seats.size() == 2 else SAME_PLAYER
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
				return min_dice_text(cfg)
		"charm":
			if tp != null and tp.purgatory:
				return NO_CHARM_PURGATORY
			if tp != null and not spare(s, t):
				return min_dice_text(cfg)
		"deal":
			if tp != null:
				var can_pay: bool = tp.points >= int(cfg.deal_pay)
				if not can_pay and not spare(s, t):
					return no_deal_text(cfg)
				if a.get("choice", "") == "points" and not can_pay:
					return cannot_pay_text(cfg)
				if a.get("choice", "") == "die" and not spare(s, t):
					return min_dice_text(cfg)
		"whisper":
			if s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size():
				return TWO_RUNNING
			if whisper_pairs(s, seat).is_empty():
				return NO_HIGHER_DIE
			var why_w := whisper_why(s, seat, copy)
			if why_w != "":
				return why_w
			if tp != null and not a.has("mine"):
				var higher := false
				for g in tp.last_roll:
					for f in p.last_roll:
						higher = higher or g > f
				if not higher:
					return "No die higher than one of yours."
				if whisper_best(s, seat, t, copy).is_empty():
					var first := ""
					for j in tp.last_roll.size():
						for i in p.last_roll.size():
							if tp.last_roll[j] > p.last_roll[i] and first == "":
								first = whisper_refused(s, seat, t, p.last_roll[i], tp.last_roll[j], copy)
					return first if first != "" else whisper_cross_text(cfg)
			if tp != null and a.has("mine") and a.has("theirs"):
				if a.mine < 0 or a.mine >= p.last_roll.size() or a.theirs < 0 or a.theirs >= tp.last_roll.size():
					return "Choose a die."
				if tp.last_roll[a.theirs] <= p.last_roll[a.mine]:
					return "Their die must be higher than yours."
				var why_s := whisper_refused(s, seat, t, p.last_roll[a.mine], tp.last_roll[a.theirs], copy)
				if why_s != "":
					return why_s
		"glance":
			# no rest since Stage 10c (Ben, 2026-12-08); cfg.glance_rest brings it back for the sim
			if cfg.get("glance_rest", false) and s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size():
				return TWO_RUNNING
			# 0.27.0: the die is taken for you (glance_pick)
			if glance_pick(s, seat).is_empty():
				return "No die showing 1,\u00a02,\u00a0or\u00a03 to copy." if p.purgatory else "No one has rolled yet."
		"grasp":
			if a.has("key"):
				if not Sins.GRASP_OK.has(a.key):
					return "It works before the roll is scored: too late to copy." if ["hubris", "glance"].has(a.key) else "Always on: nothing to copy."
				if not grasp_seen(s).has(a.key):
					return "Not used this round."
				if p.last_grasp == a.key and _running(s, p, "grasp"):
					return TWO_RUNNING if s.seats.size() == 2 else SAME_COPY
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
				return first if first != "" else NO_COPY
		"superiority":
			if p.armed:
				return "Already armed."
		"feast":
			if s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size():
				return TWO_RUNNING
			if p.bought > 0:
				return BOUGHT_NO_FEAST   # Stage 11d1c: no die bought on a turn you Feast
			if not spare(s, seat):
				return min_dice_text(cfg)
			if score(cfg, p.last_roll) == 0:
				return "No die showing 4,\u00a05,\u00a0or\u00a06 in your roll."
			if a.has("index") and (a.index < 0 or a.index >= p.last_roll.size() or face_score(cfg, p.last_roll[a.index]) == 0):
				return "Choose a die showing 4,\u00a05,\u00a0or\u00a06."
		"drip":
			if p.last_score >= int(cfg.drip_under):
				return "You scored %d or more this turn." % int(cfg.drip_under)
	return ""


## Use an ability with every choice made (NEEDS). Returns {} (and nothing changes) if it is not allowed, else what
## happened: always {ok, key, by}; "superiority": [seats whose Superiority fired] where someone was targeted, with
## "superiority_lost" (what it took from the user); and per
## ability: spark {target, was, face, change, lost}; strike/deal {target, choice, paid}; whisper {target, gave, got,
## saved (lifted out of a fall), paid (cfg.whisper_save_cost, on a roll that would fall, else 0), + the settled roll
## before scoring}; charm {target}; glance
## {target, seen (the face shown), face (the face copied)}; grasp {copied, + the copy's result}; feast {face, gain}; bite
## {target, stolen}; aura {target}; drip {gain}. And gross: what the use gave its user, its cost not counted (Tribute's
## base); tribute: what Tribute paid Greed for this use ({seat, gain} or {}); a Whisper's settled roll may hold its own
## (roll_tribute).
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
	var t: int = a.get("target", -1)
	var bite_take: int = bite_steal_for(s, seat, t) if key == "bite" else 0   # the lead before the Bite is paid for
	var t_before: int = s.seats[t].points if t >= 0 and t < s.seats.size() else 0   # for _note_cpu_hit
	var loans_before: int = s.loans.size()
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
	var gained := 0   # for Tribute: what this use gave its user, gross (set by each ability below; Ben, 2026-12-11)
	match key:
		"spark":
			_targeted(s, seat, t, r)
			var was: int = s.seats[t].last_roll[a.index]
			var face: int = s.rng.randi_range(1, 6)
			var change := _change_die(s, t, a.index, face)
			var lost := 0
			if face <= int(cfg.low_max):
				lost = -add_points(s, t, -spark_loss(cfg))
			r.merge({"target": t, "was": was, "face": face, "change": change, "lost": lost})
		"strike", "deal":
			_targeted(s, seat, t, r)
			p.last_target[key] = t
			p.last_used[key] = s.turn_count
			var paid := 0
			if a.choice == "die":
				_take_die(s, t, seat, int(cfg[key + "_rounds"]), key)
			elif key == "strike":
				paid = -add_points(s, t, -int(cfg.strike_loss))
			else:
				paid = -add_points(s, t, -int(cfg.deal_pay))
				gained = add_points(s, seat, paid)
			r.merge({"target": t, "choice": a.choice, "paid": paid})
		"whisper":
			_targeted(s, seat, t, r)
			p.last_used[key] = s.turn_count
			var gave: int = p.last_roll[a.mine]
			var got: int = s.seats[t].last_roll[a.theirs]
			var saved := whisper_saves(s, seat, gave, got, copy)
			var paid_w := 0   # what they really paid: Superiority may have taken some of the 50 first (points never go under 0)
			if whisper_costs(s, seat, copy):
				paid_w = -add_points(s, seat, -int(cfg.whisper_save_cost))
			s.seats[t].last_roll[a.theirs] = gave
			if copy:
				gained = _change_die(s, seat, a.mine, got)   # already scored: the better die changes the score
				r.merge({"target": t, "gave": gave, "got": got, "saved": false, "paid": 0})
			else:
				var plain_roll: Array = p.last_roll.duplicate()
				var plain: int = 0 if falls(cfg, plain_roll) else score(cfg, plain_roll)
				p.last_roll[a.mine] = got
				var settled := settle(s)
				settled["roll_tribute"] = settled.get("tribute", {})
				settled.erase("tribute")
				r.merge(settled)
				r.merge({"target": t, "gave": gave, "got": got, "saved": saved, "paid": paid_w})
				# the swap's own gain: the swapped roll's score less the unswapped roll's (the 50 not counted)
				gained = (0 if r.purgatory else score(cfg, p.last_roll)) - plain
		"charm":
			_targeted(s, seat, t, r)
			p.last_target[key] = t
			p.last_used[key] = s.turn_count
			_take_die(s, t, seat, int(cfg.charm_rounds), "charm")
			r["target"] = t
		"glance":
			var gp := glance_pick(s, seat)
			t = gp[0]
			var seen: int = s.seats[t].last_roll[gp[1]]
			p.glance = glance_face(s, seat, seen)
			p.last_used[key] = s.turn_count
			r.merge({"target": t, "seen": seen, "face": p.glance})
		"grasp":
			p.last_grasp = a.key
			p.last_used[key] = s.turn_count
			var sub: Dictionary = a.duplicate()
			sub.erase("key")
			sub["copy"] = true
			var got_r := use(s, a.key, sub)
			gained = int(got_r.get("gross", 0))   # the copy's gain (the 20 not counted)
			r["superiority"] = got_r.get("superiority", [])
			r["superiority_lost"] = int(got_r.get("superiority_lost", 0))
			got_r.erase("superiority")
			got_r.erase("superiority_lost")
			got_r.erase("key")
			got_r.erase("tribute")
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
			s.gone += 1   # Stage 11d1: the fed die leaves the game (it went to the supply)
			p.last_used[key] = s.turn_count
			gained = add_points(s, seat, int(cfg.feast_gain))
			r.merge({"face": f, "gain": int(cfg.feast_gain)})
		"bite":
			_targeted(s, seat, t, r)
			p.last_target[key] = t
			p.last_used[key] = s.turn_count
			var stolen := -add_points(s, t, -bite_take)
			gained = add_points(s, seat, stolen)
			r.merge({"target": t, "stolen": stolen})
		"aura":
			_targeted(s, seat, t, r)
			s.seats[t].lethargic = true
			gained = add_points(s, seat, int(cfg.aura_gain))
			r["target"] = t
		"drip":
			gained = add_points(s, seat, int(cfg.drip_gain))
			r["gain"] = int(cfg.drip_gain)
	# Tribute: what this use gave its user, gross (set above; Spark, Strike, Charm and Superiority give nothing); a copy
	# is paid at its Grasp (Hubris and Glance gain at the roll: settle pays for them)
	r["gross"] = maxi(0, gained)
	if not copy:
		r["tribute"] = {} if key == "hubris" or key == "glance" else _tribute(s, seat, gained)
		if p.cpu:
			_note_cpu_hit(s, str(r.get("copied", key)), t, t_before, loans_before)
	danse_check(s)
	return r


## The abilities aimed at another player whose hits a CPU counts toward its attack cap (Stage 13b; the same list as the
## sim's pile-on count, sim/table_sim.gd ATTACKS). Jealous Grasp's copy of one counts as that one.
const CPU_ATTACKS := ["spark", "strike", "deal", "bite", "aura", "charm"]


## The CPUs' attack cap of the third session of Stage 13b, which held between the CPUs too (Cpu.capped). Off in the
## game; only the sim's cpucap=1 sets it, to compare the two caps.
static var cpu_cap_all := false


## A CPU's use was made (Stage 13b, Ben's card after 13a: the CPUs together attack the same player at most once a round).
## A hit, as the sim's pile-on count has it: an attack that took points from its target, took one of its dice (a loan
## made by this use) or slowed it (Aura); a Spark reroll that cost nothing is not one. The target goes in s.cpu_hits once
## for each hit, until the round turns (pass_turn). game/cpu.gd reads it; a human's use is never noted, and neither is a
## CPU's hit on another CPU (Ben, 2026-12-13: the cap protects only a person), unless cpu_cap_all is set.
static func _note_cpu_hit(s, key: String, t: int, t_before: int, loans_before: int) -> void:
	if not CPU_ATTACKS.has(key) or t < 0 or t >= s.seats.size():
		return
	if s.seats[t].cpu and not cpu_cap_all:
		return
	var took: bool = s.seats[t].points < t_before or key == "aura"
	for l in s.loans.slice(loans_before):
		took = took or int(l.owner) == t
	if took:
		s.cpu_hits.append(t)   # once a hit: Cpu.capped counts them against Cpu.cap_hits (the sim's cap=2)


## Does "twice running" still hold for this ability's last use? With other players to choose from it holds until
## another is chosen. With one opponent (Ben, 2026-11-26) it holds on the user's next turn only.
static func _running(s, p, key: String) -> bool:
	if s.seats.size() > 2:
		return true
	return s.turn_count - int(p.last_used.get(key, -99)) <= s.seats.size()


static func _log(s, key: String) -> void:
	s.t1_log.append({"turn": s.turn_count, "key": key})


## What targeting this seat costs now: an armed Pride's Superiority (cfg.superiority_loss), else 0.
static func superiority_toll(s, t: int) -> int:
	var tp = s.seats[t]
	return int(s.cfg.superiority_loss) if tp.sin == "pride" and tp.armed and not tp.purgatory else 0


## Someone is targeted: an armed, free Pride makes the attacker lose 20, once.
static func _targeted(s, attacker: int, target: int, r: Dictionary) -> void:
	var tp = s.seats[target]
	var toll := superiority_toll(s, target)
	if toll > 0:
		tp.armed = false
		# 0.38.0c fix round (F3): what the attacker really lost (points never go under 0), its own row of THIS TURN
		r["superiority_lost"] = int(r.get("superiority_lost", 0)) - add_points(s, attacker, -toll)
		r.superiority.append(target)


## A die of a scored roll changes face: the roll's score and the player's points change by the difference. Returns it.
static func _change_die(s, seat: int, index: int, face: int) -> int:
	var p = s.seats[seat]
	var delta: int = (face_score(s.cfg, face) - face_score(s.cfg, p.last_roll[index])) * p.last_mult
	p.last_roll[index] = face
	p.last_score = maxi(0, p.last_score + delta)
	return add_points(s, seat, delta)


## One of the owner's dice goes to the taker for that many of the taker's turns. via: the ability that took it ("charm",
## "strike", "deal"; the match log credits the die's score to it, Stage 12j; a loan saved before 12j has none).
static func _take_die(s, owner: int, taker: int, rounds: int, via := "") -> void:
	s.seats[owner].dice -= 1
	s.seats[taker].dice += 1
	s.seats[taker].held += 1
	s.loans.append({"owner": owner, "taker": taker, "left": rounds, "fresh": true, "rolled": false, "via": via})

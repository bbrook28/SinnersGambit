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
## - A: as built. Since 0.25.0 the match ends at the end of a round in which a player out of Purgatory is on 1000 or
##   more; the highest such score wins; since Stage 10b a tie for it is a draw, counted as "draws" (game/rules.gd,
##   pass_turn); before, it went to the later seat.
## - S: the rule before 0.25.0, emulated: the first to end a Fate Phase on 1000 or more, out of Purgatory, wins on the spot.
## - C: as A, but no one buys on their own turn in round 1; at its end the spare dice are sold last seat first (4, 3, 2,
##   1, then round again while any are left), one die a seat a pass, to each bot that would buy.
## (The rows B and D of the 2026-11-28 seat report emulated a finished round in the sim; B is now the built rule, A.)
##
## Deals (deals=honest,opportunist,mixed; 4 players only, as the Pact is off at 2 and 3): the smallest version in
## docs/deal-options.md, played by the sim around the unchanged rules. In their Gambit Phase an unbound bot that is not
## the leader offers a Pact to the non-leader with the most points who is free; any non-leader accepts. The promise:
## neither uses an ability on the other until the offerer's next turn. Perk 10 once each (the partner at the start of
## their turn, the offerer when the promise ends kept), none on 700 or more. Inside it, a trade when the supply is empty:
## the offerer buys a die for 1 round for 40 if it has the points and the partner a spare die, else sells one if the
## partner has the points; refused if the points would take the receiver to 1000. Betrayal: one die, caught on 1 or 2;
## caught, the ability does nothing (cost paid, counts as used) and the betrayer pays the partner 50 plus the perks the
## Pact paid them; else it lands twice (Bite steals 40, Strike and Cut a Deal take twice the points or keep the die twice
## as long, Spark of Rage rerolls two dice; Lethargic Aura lands once: the rules have no "two dice"). Either way the Pact
## ends. Whisper of Desire, Entangling Allure and Jealous Grasp never betray in the sim: a bound bot leaves its partner out.
## Pact kinds (pacts=small,E30,E60,F30,F60):
## - small: as above (docs/deal-options.md, the smallest version): non-leaders only, betrayal lands twice, Master's due 50.
## - E<stake>: the leader may offer too (to the free non-leader with the most points), and pays that stake to the partner
##   when it is sealed, kept by the partner however the Pact ends. A betrayal lands the ability once; caught on a 1 or 2:
##   it does nothing and the betrayer pays the Master's due, 50 plus the perks the Pact paid them.
## - F<stake>: as E, with the Master's due 20 plus the perks.
## Attack bots (attack=all,weigh): all, every attack whenever allowed, aimed at the leader (as in the reports before
## 2026-11-29); weigh, an attack only when what it changes is worth more than it costs (_value): the damage counted in full
## on the strongest rival and at 0.4 on anyone else, plus what it gives the user, less its cost, plus 100 if it takes a
## player on 1000 or more, out of Purgatory, under 1000. Full bots use an attack worth more than 0; lean bots also keep 100
## after paying. Spark of Rage on another player's turn is weighed the same way. Self abilities (Whisper, Glance, Hubris,
## Feast, Jealous Grasp's copies) are used as before.
## Attack rows (arows=A,B,C,D), for the abilities that hurt another player:
## - A: as built. B: costs cut: Vengeful Strike 25, Lethargic Aura 10, Superiority 20, Voracious Bite 10, Cut a Deal 35.
## - C: damage up by half: Strike and Cut a Deal 75, Bite 30, Superiority 30, Spark of Rage's loss 15 (a die taken still
##   comes back after the same rounds; Lethargic Aura's one die rolled twice is not scaled).
## - D: costs as built, but free in the final round and for a player within 150 of the leader (not the leader itself):
##   the sim pays the cost back. D2: the same for Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite only.
## Stage 10b options (the sim only; the game is unchanged), each a row against "base" (as built):
## - allure=base,free,match30,miss10: Entangling Allure free (cost 0); a match also gives Lust 30; no match still gives
##   Lust 10. The bots weigh Allure as before (it is always worth using to them), so the options change what a use pays
##   and, for "free", how often a lean bot can afford it. The two picks are still random, as before.
## - deal=base,grow10,share10,share10_50,lend2late: Cut a Deal's payment 50 + 10 a round after the first (round 5: 90);
##   10% of the target's points, rounded to 10, at least 10; the larger of 50 and that 10%; the die lent for 2 turns
##   (not 1) from round 5 on.
## - tchoice=bot,cheap: what a Cut a Deal target chooses. bot: as before (points with 150 or more, else a die). cheap: the
##   one that costs it less, counting a die lent as 25 a turn (points on a tie); a die only if it can spare one.
## Stage 10b part 2 options (the sim only; the game is unchanged; Ben's notes after a 0.34.1 match, 2026-12-08), each a
## row against "base" (as built):
## - vig=base,empty_pay,always_pay,empty_move: The Vig also pays Greed 20 (cfg.vig) when another player pays points for
##   an ability (a Tier 2 cost actually paid, Jealous Grasp's included; not a free one), once the supply is empty
##   (empty_pay) or always (always_pay); or, once the supply is empty, when a die changes hands between two other
##   players (Vengeful Strike's lent die, Entangling Allure's taken die: empty_move). A Greed in Purgatory gets nothing,
##   as for a die bought.
## - hubris=base,half,half_few,scale: a failed Hubris scores half the roll (rounded down to 10) instead of 0 (half); the
##   same only while Pride rolls 3 dice or fewer (half_few); or the number to beat is scaled by Pride's dice over the dice
##   of the roll it is beating (the previous player's last roll), rounded to 10 (scale). The bot declares Hubris when
##   the number to beat (scaled, for scale) is under 20 a die, as before.
## - purg=base,none,no56_4,no56_5,tithe,tithe3: a roll with no 5 or 6 also sends a player into Purgatory once they roll 4 or more dice
##   (no56_4) or 5 or more (no56_5), not on an escape roll. The Master's tithe is a rule since Stage 10b4 (Rules._tithe:
##   at 500 and 750, a 1, 2 or 3 sends the player in; their points stay), so base has it; none plays without it (the
##   rules before 10b4: cfg.tithe_at empty), tithe with a 1 or 2 only (cfg.tithe_low 2), tithe3 is base. Up to 10b3 the
##   tithe was the sim's own code here, on the roll that crossed the score. A fall by no56 takes back what that roll
##   scored (the tithe's does not). "Purgatory visits ... a match" in the report counts the falls.
## - late=base,strike_round,strike_lead,spark2: Vengeful Strike's loss 50 plus 10 a round after the first (round 9: 130)
##   (strike_round); 50 plus a fifth of the target's lead over Wrath, rounded to 10 (strike_lead); Spark of Rage rerolls
##   two of the target's dice showing 5 or 6 (6s first) in the final round (spark2). The bots weigh Strike and Spark with
##   the option's numbers.
## Stage 10b3 (the sim checked against docs/step1-rules.md, the game as built and Ben's two match logs,
## build/main_screen/playtest_logs/): six bot fixes, each switched by fixsets= so its effect can be measured alone
## (fixsets=none,whisper,grasp,glance,hubris,feast,deal,buy,all; "a+b" for two; default all):
## - whisper: Lust names only whose die, and the game takes the best swap with that player (Rules.whisper_best, as the
##   screen does since 0.29.0); the bot names the player whose best swap gains the most points. Before, the bot picked any
##   pair by the faces' difference, which the screen cannot do.
## - grasp: Jealous Grasp copies what is worth the most (a copied Whisper takes Rules.whisper_best, Feast and Spark are
##   weighed as below), and only when that is worth more than its cost. Before: the first copy that worked, and a copied
##   Whisper took the first pair in the list.
## - glance: in Purgatory Glance goes through the rules (Rules.use; allowed since 0.27.0), not set by the sim.
## - hubris: Pride declares when it is worth more on average than not declaring (the exact score distribution of its
##   dice against the number to beat). Before: only when the number to beat was under 20 a die (Ben's 0.34.1 Pride
##   declared at 100 to 180 with 4 or 5 dice).
## - feast: Feast when it is worth more than the die it costs: 90 against a die's 25 a turn for the turns likely left,
##   or 90 less the 50 to buy it straight back (and The Vig's 20 to a Greed rival) when the supply was empty and the die
##   can be bought back at once. Before: every time it was open, so early Feasts used the one buy a turn to replace the
##   die instead of adding one.
## - deal: a Cut a Deal target pays 50 or lends its die as Ben's players did (tchoice=logs: pays 3 times in 5 when it
##   can do both; both match logs: 3 paid, 2 lent), and Greed weighs the Deal at that mix. Before: pays whenever it had
##   150 (tchoice=bot); tchoice=bot,cheap,logs override it.
## - buy: buy a die only if it is likely to be rolled twice or more (25 a roll against its 50; the turns left are the
##   points the leader still needs at the leader's pace, none in the final round). Before: whenever allowed. Ben's
##   players bought whenever they could in rounds 1 to 3, when the supply ran out; the fix changes only late buys.
## style=base,spark_own,hubris_always,logs (the bots' habits against Ben's two match logs, the sim only):
## - spark_own: Wrath's Spark of Rage only on Wrath's own turn, as in both logs (every Spark there was on Wrath's turn);
##   base: also on other players' turns, as the game allows.
## - hubris_always: Pride declares Hubris on every turn it may, as Ben's 0.34.1 Pride did (6 of 7 turns, at 0 to 180 to
##   beat); base: the hubris fix's expected-value rule (with the fix off, the old rule).
## - logs: both.
## Stage 10b4 Envy options (the sim only; Envy was 17% in every row of the fixed sim), envy=base,glance_rest,glance_plus,grasp0.
## Since Stage 10c Green-Eyed Glance has no rest in the rules (Ben's card "Glance with no rest (Rec.)"; 10b4's
## glance_every), so base is that and the old rule is an option:
## - glance_rest: Glance not on two of Envy's turns running, the rule until Stage 10c (cfg.glance_rest; 10b4's base).
## - glance_plus: the copied die is an extra die (Envy rolls all their own dice and adds the copy, as the card was first
##   written), no rest since Stage 10c (10b4 kept it). The sim adds a die for the roll and takes it back after it is settled.
## - grasp0: Jealous Grasp costs 0 (cfg.grasp_cost; it is 20).
## Stage 11b options (the sim only; the game is unchanged; Ben's notes after his 0.35.0 match, 2026-12-10), o11=<list>,
## each a row against base (the rules as built, with the 10b3 bot fixes and the tithe as built). With the tithe as built
## a 1, 2 or 3 at 500 and 750 sends a player in:
## - Purgatory (Ben: "lessened to if around 60%-70% of your die roll 1-3"): p60, p70: a roll falls when 60% (70%) or more
##   of its dice show 1, 2 or 3 (3 dice: 2 of 3 at 60%, 3 of 3 at 70%; 4: 3 of 4 at both; 5: 3 at 60%, 4 at 70%; 6: 4 and
##   5), not on an escape roll; the fall scores nothing, as today's does, and that roll is not tithed. Each with the tithe
##   as built (p60, p70), spaced at 400 and 800 (p60_t48, p70_t48) and with no tithe (p60_none, p70_none); t48: today's
##   fall with the tithe at 400 and 800. The Hubris and Whisper bots still reckon a fall as all dice 1 to 3.
## - Voracious Bite (Ben: "essentially a net 0"): bite_lead steals 20 plus a fifth of the target's lead over Gluttony,
##   rounded to 10 (cost 20 as built); bite_free40 costs 0 and steals 40; bite_steal40 costs 20 and steals 40.
## - Feast (Ben: "feast a die for 90 and then buy it back for 50 which is pointless"): feast_nobuy, no die bought on the
##   turn you Feast; feast_gone, the Feasted die leaves the game (not to the supply), gain 90; feast_gone120, the same with
##   gain 120.
## - The Vig reworked as Tribute, so it never goes dead (Ben: "take a % of other players point gains when using
##   abilities"): trib_gain20, Greed keeps 20 of each die another player buys and also gets a fifth of the points another
##   player gains from an ability (Feast, Bite, Strike's and Deal's payment, Aura's 10, a won Hubris's 80, Slow Drip, a
##   Whisper's or a Glance's share of the roll), rounded to 10; trib_gainonly20, the fifth only (nothing from dice bought);
##   trib_cost50, 20 of each die bought and half of every ability cost another player pays (a free one pays nothing),
##   rounded to 10. A Greed in Purgatory gets nothing, as for the Vig.
## - Entangling Allure replaced (Ben: "I still don't like allure"), three designs in Lust's theme, each Tier 2, one ability
##   a turn, not the same player twice running: allure_charm (30): the player you pick lends you one of their dice for
##   your next turn (as a Cut a Deal die; not from a player on 2 dice); allure_smitten (10): on their next roll you gain
##   half of what it scores, rounded down to 10 (they lose nothing); allure_kiss (10): pick a player who rolled a number
##   you rolled: you gain 50 and they gain 20. The bot picks the leader it can (charm, kiss) or the player with the most
##   dice (smitten).
## - Whisper of Desire against Purgatory (Ben: "Lust can cancel out going to purgatory by using whisper"): whisper_nofall,
##   no Whisper on a roll that would fall (every die 1 to 3); whisper_fall50, allowed on such a roll for 50 points.
## - Several options together: join them with "+" in one row (o11=p70_none+feast_gone120+bite_lead+trib_gainonly20+
##   allure_charm+whisper_fall50 is Ben's picks of 2026-12-10). With p60 or p70 on, the Whisper bot, its swap's worth
##   and the Hubris bot's odds reckon a fall by that share (since the combined sim; before, as every die 1 to 3), and
##   whisper_fall50 pays its 50 only for a swap that lifts the roll out of the fall. At 2 players an Allure replacement
##   is "not on two of her turns running" (as Strike, Deal and Bite); before, it was once a match there.
## - Envy trims (after the combined sim put Envy at 34% at 4 players with the picks), at any table size:
##   glance_rest, Green-Eyed Glance not on two of Envy's turns running (cfg.glance_rest, the rule until Stage 10c);
##   glance_m1, the copied die shows one pip less (a 6 copies as a 5, a 5 as a 4; not in Purgatory, where it copies a
##   low die); glance_cost20, Glance costs 20 points (in Purgatory too; not used with under 20). The Envy bot still
##   Glances when another player shows a 5 or 6, as before (a copied 5 or 6 is worth more than 20 over a rolled die).
## - Two players only (Wrath won 62 to 69% there today and with the picks; at 3 and 4 players these change nothing):
##   w2_own, Spark of Rage only on Wrath's own turn (it is then Wrath's one ability that turn); w2_rest, Spark of Rage not
##   in two rounds running; w2_behind, Spark of Rage only on a player with more points than Wrath. Diagnostics, not
##   options (to find where Wrath's lead comes from): w2_nospark, no Spark of Rage at 2 players; w2_nostrike, no
##   Vengeful Strike at 2 players.
## - Gluttony tunings (after the Envy and 2-player sims put Gluttony on top), with every pick on: feast_gone100, the
##   Feasted die leaves the game, gain 100 (feast_gone is the same at 90, feast_gone120 at 120); bite_cap<N> (with
##   bite_lead), the lead's fifth adds at most N to the steal (bite_cap30: a Bite steals at most 50; bite_cap20: 40).
## Habits: honest keeps every promise; opportunist breaks one when its partner is on 850 or more and level with or ahead of
## it (to stop a win), or when the betrayal is worth more than it costs on average (never, at these numbers and abilities).
extends SceneTree

const Rules = preload("res://game/rules.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")

var rng := RandomNumberGenerator.new()
var policy := "full"
var gains := {}     # ability -> [uses, points to the user, points taken from others]
var last_use := {}  # what the last _try returned
var deals := "none"  # none, honest, opportunist, mixed
var habit := []      # a seat: "honest" or "opportunist" (this match)
var pact := {}       # a seat -> {partner, offerer, perks: {seat: points paid}}: both seats point to the same Dictionary
var dstat := {}      # deal counts for the row
var betrayed := {}   # seats that broke a promise this match
var pact_kind := "small"  # small, E or F
var stake := 0            # E, F: what the leader pays up front for the promise
var due_base := 50        # the Master's due before the perks
var tempted := {}    # honest seats that were where an opportunist breaks its promise (partner on 850+, level or ahead), this match
var attack_mode := "all"  # all: every attack whenever allowed (the bots of the earlier reports); weigh: only when worth it (_value)
var arow := "A"           # attack rows: A as built, B cheaper, C harder, D free late (see the top of the file)
var by_round := {}
var whisper_rest := false # whisper_rest=1: Lust's Whisper rests every other turn (sim only)
var whisper_last := {}    # this match: seat -> turn_count of its last own Whisper
## r27=1: the 0.27.0 candidate rules, played by the sim around the unchanged game:
## a) one ability a turn in all (before or after the roll; a Jealous Grasp copy counts; buying does not; Wrath's Spark of
##    Rage on another player's turn is not Wrath's turn and is not counted);
## b) lock at 1000: a player on 1000+ at the end of their own turn, out of Purgatory, is locked: no more turns, and no
##    ability targets or changes them (left out of every target list and swap; a locked Greed gets no Vig);
## c) Entangling Allure only on two players who share a die value;
## d) Green-Eyed Glance takes the highest die; in Purgatory it may be used and takes a low die (1-3) if there is one.
var r27 := false
var allure_opt := "base"  # Stage 10b: base, free, match30, miss10
var deal_opt := "base"    # Stage 10b: base, grow10, share10, share10_50, lend2late
var tchoice := ""         # Stage 10b: bot, cheap; Stage 10b3: logs; "": logs with the deal fix, else bot
var fix := {}             # Stage 10b3: the bot fixes on in this row (see the top of the file)
const FIXES := ["whisper", "grasp", "glance", "hubris", "feast", "deal", "buy"]
const LOG_PAY := 0.6      # Stage 10b3: a Cut a Deal target that can pay or lend pays this often (Ben's logs: 3 of 5)
var spark_mode := "out"   # Stage 10b3: out, own (style=)
var hubris_bot := "ev"    # Stage 10b3: ev, always (style=)
var style := "base"       # Stage 10b3: base, spark_own, hubris_always, logs
var fix_name := "all"     # Stage 10b3: this row's fixsets item
var dists := {}           # Stage 10b3: dice -> {score: chance} for one roll (the hubris fix)
var deal_pay0 := 50       # this row's Cut a Deal payment and lend before deal_opt
var deal_rounds0 := 1
var vig_opt := "base"     # Stage 10b part 2: base, empty_pay, always_pay, empty_move
var hubris_opt := "base"  # Stage 10b part 2: base, half, half_few, scale
var purg_opt := "base"    # Stage 10b part 2: base, none, no56_4, no56_5, tithe, tithe3 (the tithe is in the rules since 10b4)
var late_opt := "base"    # Stage 10b part 2: base, strike_round, strike_lead, spark2
var envy_opt := "base"    # Stage 10b4, changed in 10c: base (no rest), glance_rest, glance_plus, grasp0
var plus_die := false     # glance_plus: a die was added for this roll
var o11 := "base"         # Stage 11b: this row's option (see the top of the file); several joined with "+"
var o11s: Array = ["base"] # o11 split at "+"
var smitten := {}         # Stage 11b allure_smitten, this match: target seat -> Lust's seat, until the target's next roll
var allure_last := {}     # Stage 11b allure_*, this match: Lust's seat -> [the seat she picked last, its turn_count]
var spark_last := {}      # Stage 11b w2_rest, this match: Wrath's seat -> the round of its last Spark of Rage
var strike_loss0 := 50    # this row's Vengeful Strike loss before late_opt
var late_uses := {}       # this match: round -> {ability key -> uses} for Spark of Rage and Vengeful Strike
var lock := true          # r27 with lock=0: rule b (the lock at 1000) left out
var one_used := false     # r27: the turn player has used their one ability this turn
var locked := {}          # r27: this match's locked seats        # this match: round -> [attacks used, abilities used]
const ATTACKS := ["spark", "strike", "deal", "bite", "aura", "allure"]   # the abilities that hurt another player


func _initialize() -> void:
	var matches := 4000
	var seed_value := 1
	var tables := [2, 3, 4]
	var passes := ["full", "lean", "plain"]
	var modes := ["A"]
	var name := "table"
	var deal_list := ["none"]
	var pact_list := ["small"]
	var allure_list := ["base"]
	var deal_list2 := ["base"]
	var tchoice_list := [""]
	var fix_list := ["all"]
	var spark_list := ["base"]
	var vig_list := ["base"]
	var hubris_list := ["base"]
	var purg_list := ["base"]
	var late_list := ["base"]
	var envy_list := ["base"]
	var o11_list := ["base"]
	var arow_list := ["A"]   # out=<name>: the report goes to build/sim_step1/<name>_<seed>.txt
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
			"deals": deal_list = Array(kv[1].split(","))
			"pacts": pact_list = Array(kv[1].split(","))
			"attack": attack_mode = kv[1]
			"arows": arow_list = Array(kv[1].split(","))
			"whisper_rest": whisper_rest = kv[1] == "1"
			"r27": r27 = kv[1] == "1"
			"lock": lock = kv[1] != "0"
			"allure": allure_list = Array(kv[1].split(","))
			"deal": deal_list2 = Array(kv[1].split(","))
			"tchoice": tchoice_list = Array(kv[1].split(","))
			"fixsets": fix_list = Array(kv[1].split(","))
			"style": spark_list = Array(kv[1].split(","))
			"vig": vig_list = Array(kv[1].split(","))
			"hubris": hubris_list = Array(kv[1].split(","))
			"purg": purg_list = Array(kv[1].split(","))
			"late": late_list = Array(kv[1].split(","))
			"envy": envy_list = Array(kv[1].split(","))
			"o11": o11_list = Array(kv[1].split(","))
			_:
				if Config.DEFAULTS.has(kv[0]):
					over[kv[0]] = int(kv[1])
	var out := PackedStringArray()
	out.append("Step 1 sim, %d matches a row, seed %d%s" % [matches, seed_value, ("" if over.is_empty() else ", " + str(over))])
	for n in tables:
		for ps in passes:
			for md in modes:
				for dl in deal_list:
					for pk in (pact_list if dl != "none" else ["small"]):
						deals = dl if n == 4 else "none"
						if dl != "none" and n != 4:
							continue
						pact_kind = pk.substr(0, 1) if pk != "small" else "small"
						stake = int(pk.substr(1)) if pk != "small" else 0
						due_base = 20 if pact_kind == "F" else 50
						for ar in arow_list:
							arow = ar
							var o: Dictionary = over.duplicate()
							if ar == "B":
								o.merge({"strike_cost": 25, "aura_cost": 10, "superiority_cost": 20, "bite_cost": 10, "deal_cost": 35}, true)
							elif ar == "C":
								o.merge({"strike_loss": 75, "deal_pay": 75, "bite_steal": 30, "superiority_loss": 30, "spark_loss": 15}, true)
							for al in allure_list:
								for dlo in deal_list2:
									for tc in tchoice_list:
										for vo in vig_list:
											for ho in hubris_list:
												for po in purg_list:
													for lo in late_list:
														allure_opt = al
														deal_opt = dlo
														tchoice = tc
														vig_opt = vo
														hubris_opt = ho
														purg_opt = po
														late_opt = lo
														var o2: Dictionary = o.duplicate()
														if al == "free":
															o2["allure_cost"] = 0
														if po == "none":
															o2["tithe_at"] = []   # the rules before Stage 10b4
														elif po == "tithe":
															o2["tithe_low"] = 2
														for fx in fix_list:
															for sm in spark_list:
																for eo in envy_list:
																	envy_opt = eo
																	var o3: Dictionary = o2.duplicate()
																	if eo == "grasp0":
																		o3["grasp_cost"] = 0
																	elif eo == "glance_rest":
																		o3["glance_rest"] = true   # the rule until Stage 10c
																	fix_name = fx
																	fix = {}
																	for k in FIXES:
																		fix[k] = fx == "all" or Array(fx.split("+")).has(k)
																	style = sm
																	spark_mode = "own" if sm == "spark_own" or sm == "logs" else "out"
																	hubris_bot = "always" if sm == "hubris_always" or sm == "logs" else "ev"
																	for ov in o11_list:
																		o11 = ov
																		o11s = Array(ov.split("+"))
																		dists = {}   # the Hubris bot's roll odds depend on the fall rule
																		var o4: Dictionary = o3.duplicate()
																		for item in o11s:
																			if item.ends_with("_t48") or item == "t48":
																				o4["tithe_at"] = [400, 800]
																			elif item.ends_with("_none"):
																				o4["tithe_at"] = []
																			match item:
																				"bite_free40": o4.merge({"bite_cost": 0, "bite_steal": 40}, true)
																				"bite_steal40": o4["bite_steal"] = 40
																				"feast_gone120": o4["feast_gain"] = 120
																				"feast_gone100": o4["feast_gain"] = 100
																				"trib_gainonly20": o4["vig"] = 0
																				"glance_rest": o4["glance_rest"] = true
																		out.append_array(_row(n, ps, matches, seed_value, o4, md))
	var text := "\n".join(out)
	print(text)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/sim_step1"))
	var f := FileAccess.open("res://build/sim_step1/%s_%d.txt" % [name, seed_value], FileAccess.WRITE)
	f.store_string(text + "\n")
	quit(0)


func _row(n: int, ps: String, matches: int, seed_value: int, over: Dictionary, mode := "A") -> PackedStringArray:
	var spot: bool = mode == "S"
	var reverse: bool = mode == "C"
	var ties := 0
	dstat = {"sealed": 0, "trades": 0, "broken": 0, "caught": 0, "kept": 0, "leader": 0, "leader_broken": 0}
	var habit_wins := {"honest": 0, "opportunist": 0}
	var habit_seen := {"honest": 0, "opportunist": 0}
	var betrayer_wins := 0
	var betrayer_seen := 0
	var bound_honest_wins := 0
	var bound_honest_seen := 0
	var tempted_wins := 0
	var tempted_seen := 0
	var use_first := [0, 0]   # attacks, all abilities used in the first third of each match's rounds
	var use_last := [0, 0]    # ... in the last third
	var third_turns := 0      # player-rounds in one third, summed over matches
	var finals := 0           # final rounds begun (someone out of Purgatory on 1000 or more)
	var knocked := 0          # ... in which that leader was later under 1000 before the round ended
	var purg_eps := {}        # dice at entry (2, 3, 4, 5 for 5+) -> [episodes, turns missed, failed escapes]
	var long_purg := 0        # matches in which a player missed 3 or more turns running
	var purg_visits := 0      # times a player went into Purgatory
	var no_purg := 0          # matches with no visit at all
	policy = ps
	gains = {}
	rng.seed = seed_value * 1000 + n
	var cfg_over := over.duplicate()
	cfg_over["seats"] = n
	var cfg := Config.merged(cfg_over)
	deal_pay0 = int(cfg.deal_pay)
	deal_rounds0 = int(cfg.deal_rounds)
	strike_loss0 = int(cfg.strike_loss)
	var late_third := [0, 0, 0, 0]   # Stage 10b part 2: Spark of Rage and Vengeful Strike uses in each match's last third, and their points (Wrath's, the targets')
	var wrath_matches := 0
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
		s.cfg = cfg.duplicate()   # deal_opt sets this match's Cut a Deal numbers on it (_deal_cfg)
		for p in s.seats:
			seen[p.sin] = seen.get(p.sin, 0) + 1
		pact = {}
		betrayed = {}
		tempted = {}
		habit = []
		var was_bound := {}
		for i in n:
			match deals:
				"none": pass   # no draw: the dice stay the same stream as a sim without deals
				"honest": habit.append("honest")
				"opportunist": habit.append("opportunist")
				_: habit.append("honest" if rng.randi_range(0, 1) == 0 else "opportunist")
		var leader_r4 := -1
		var out_at := 0
		var turns := 0
		by_round = {}
		whisper_last = {}
		smitten = {}
		allure_last = {}
		spark_last = {}
		locked = {}
		late_uses = {}
		var fseat := -1         # the final round's leader when it began, this round
		var fknocked := false
		var ep := {}            # seat -> [dice at entry, turns missed] while in Purgatory
		var visits_here := 0
		var long_here := false
		while s.phase != Rules.OVER and turns < 4000:
			turns += 1
			var p = s.seats[s.turn]
			if deals != "none":
				_pact_turn_start(s)
				if pact.has(s.turn):
					was_bound[s.turn] = true
			one_used = false
			if ps != "plain":
				_before_roll(s)
			var was_in: bool = p.purgatory
			var pts_before: int = p.points
			var r: Dictionary = Rules.roll(s)
			if s.phase == Rules.SWAP:
				r = _whisper(s)
				if r.is_empty():
					r = Rules.settle(s)
			if plus_die:
				p.dice -= 1   # glance_plus: the added die was for this roll only
				plus_die = false
			_hubris_opt(s, r)
			_purg_opt(s, r, was_in, pts_before)
			_o11_fall(s, r, was_in, pts_before)
			_credit_roll(s, r)
			_o11_smitten(s, r)
			rolls += 1
			if p.purgatory:
				purg += 1
			# Purgatory runs: the entry turn and each failed escape are missed turns
			if p.purgatory and not was_in:
				ep[s.turn] = [p.dice, 1]
				purg_visits += 1
				visits_here += 1
			elif p.purgatory and was_in and ep.has(s.turn):
				ep[s.turn][1] += 1
			elif was_in and not p.purgatory and ep.has(s.turn):
				long_here = _close_ep(purg_eps, ep[s.turn]) or long_here
				ep.erase(s.turn)
			if spot and p.points >= int(s.cfg.win) and not p.purgatory:
				# S: the old rule, a win on the spot
				s.winner = s.turn
				s.phase = Rules.OVER
			if s.phase == Rules.OVER:
				break
			var f0 := _final_watch(s, fseat, fknocked)
			fseat = f0[0]
			if f0[2]:
				finals += 1
			if f0[1] and not fknocked:
				knocked += 1
			fknocked = f0[1]
			if ps != "plain":
				_spark_out_of_turn(s)
				if deals != "none":
					_offer(s)
					if pact.has(s.turn):
						was_bound[s.turn] = true
				_gambit(s)
			var cap := 5 if ps == "lean" else 99
			var fed: bool = _o("feast_nobuy") and int(p.last_used.get("feast", -99)) == s.turn_count
			if Rules.max_buy(s) > 0 and p.dice < cap and not (reverse and s.round_number == 1) and _buy_worth(s) and not fed:
				var g: int = Rules.vig_seat(s, s.turn)
				Rules.buy(s, 1)
				bought += 1
				if g >= 0 and locked.has(g):
					s.seats[g].points -= int(s.cfg.vig)   # r27: a locked Greed is paid nothing
				elif g >= 0:
					_count("vig", int(s.cfg.vig), 0)
			if s.supply == 0 and out_at == 0:
				out_at = s.round_number
			var f1 := _final_watch(s, fseat, fknocked)
			fseat = f1[0]
			if f1[2]:
				finals += 1
			if f1[1] and not fknocked:
				knocked += 1
			fknocked = f1[1]
			if r27 and lock and p.points >= int(s.cfg.win) and not p.purgatory:
				locked[s.turn] = true
			var last_seat: bool = s.turn == n - 1
			Rules.pass_turn(s)
			if last_seat and s.winner < 0:
				fseat = -1
				fknocked = false
			if s.phase == Rules.OVER:
				ties += 1 if not s.draw.is_empty() else 0   # Stage 10b: a tie for the win is a draw (s.draw)
				break
			if reverse and s.turn == 0 and s.round_number == 2:
				bought += _reverse_buy(s, cap)
			if s.turn == 0 and s.round_number == 5 and leader_r4 < 0:
				leader_r4 = _leader(s, -1)
		for k in ep:
			long_here = _close_ep(purg_eps, ep[k]) or long_here
		no_purg += 1 if visits_here == 0 else 0
		long_purg += 1 if long_here else 0
		var rr: int = s.round_number
		var third: int = maxi(1, rr / 3)
		third_turns += third * n
		for q in s.seats:
			if q.sin == "wrath":
				wrath_matches += 1
		for rd in late_uses:
			if rd > rr - third:
				late_third[0] += late_uses[rd].get("spark", 0)
				late_third[1] += late_uses[rd].get("strike", 0)
				late_third[2] += late_uses[rd].get("spark_pts", 0)
				late_third[3] += late_uses[rd].get("strike_pts", 0)
		for rd in by_round:
			if rd <= third:
				use_first[0] += by_round[rd][0]
				use_first[1] += by_round[rd][1]
			if rd > rr - third:
				use_last[0] += by_round[rd][0]
				use_last[1] += by_round[rd][1]
		if not s.draw.is_empty():
			rounds.append(s.round_number)
		if s.winner < 0:
			continue
		var w: String = s.seats[s.winner].sin
		wins[w] = wins.get(w, 0) + 1
		if deals != "none":
			for i in n:
				habit_seen[habit[i]] += 1
				if i == s.winner:
					habit_wins[habit[i]] += 1
				if betrayed.has(i):
					betrayer_seen += 1
					betrayer_wins += 1 if i == s.winner else 0
				if tempted.has(i):
					tempted_seen += 1
					tempted_wins += 1 if i == s.winner else 0
				if not betrayed.has(i) and was_bound.has(i) and habit[i] == "honest":
					bound_honest_seen += 1
					bound_honest_wins += 1 if i == s.winner else 0
		seat_wins[s.winner] += 1
		rounds.append(s.round_number)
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
	lines.append("-- allure %s, deal %s, target choice %s, vig %s, hubris %s, purg %s, late %s, fixes %s, style %s, envy %s, o11 %s" % [allure_opt, deal_opt, _tchoice(), vig_opt, hubris_opt, purg_opt, late_opt, fix_name, style, envy_opt, o11])
	lines.append("== %d players, %s, attack %s, row %s, whisper rest %s, mode %s, deals %s, pacts %s: draws %d (%.2f%%); rounds avg %.1f (10%% %d, 90%% %d); Purgatory %.1f%% of rolls; dice bought %.1f a match; supply empty in %.0f%% of matches (round %.1f); leader after round 4 wins %.0f%%; winner ahead of second by %.0f" % [
		n, ps, attack_mode, arow, whisper_rest, mode, deals, ("small" if pact_kind == "small" else "%s%d" % [pact_kind, stake]), ties, 100.0 * ties / matches, _avg(rounds), rounds[int(rounds.size() * 0.1)], rounds[int(rounds.size() * 0.9)], 100.0 * purg / rolls, float(bought) / matches,
		100.0 * supply_out / matches, float(supply_out_round) / maxi(1, supply_out), 100.0 * lead4_wins / maxi(1, lead4), float(margins) / matches])
	lines.append("   per player per round: attacks %.2f in the first third of a match, %.2f in the last third; all abilities %.2f and %.2f; final rounds begun %.2f a match, the leader knocked under 1000 in %.0f%% of them" % [
		float(use_first[0]) / maxi(1, third_turns), float(use_last[0]) / maxi(1, third_turns), float(use_first[1]) / maxi(1, third_turns), float(use_last[1]) / maxi(1, third_turns),
		float(finals) / matches, 100.0 * knocked / maxi(1, finals)])
	var pe := []
	for d in [2, 3, 4, 5]:
		var e: Array = purg_eps.get(d, [0, 0, 0])
		pe.append("%s dice: %d runs, %.2f turns missed a run (%.2f failed escapes)" % [str(d) + ("+" if d == 5 else ""), e[0], float(e[1]) / maxi(1, e[0]), float(e[2]) / maxi(1, e[0])])
	lines.append("   Purgatory by dice at entry: %s; a player missed 3 or more turns running in %.1f%% of matches" % ["; ".join(pe), 100.0 * long_purg / matches])
	lines.append("   Purgatory visits %.2f a match, matches with none %.1f%%; attacks in the last third %.2f a match" % [float(purg_visits) / matches, 100.0 * no_purg / matches, float(use_last[0]) / matches])
	lines.append("   Wrath in the last third of a match (per match with Wrath): Spark of Rage %.2f uses, Vengeful Strike %.2f uses; what they did to the targets' points %.0f and %.0f a match" % [
		float(late_third[0]) / maxi(1, wrath_matches), float(late_third[1]) / maxi(1, wrath_matches), float(late_third[2]) / maxi(1, wrath_matches), float(late_third[3]) / maxi(1, wrath_matches)])
	var by_seat := []
	for i in n:
		by_seat.append("%d: %.1f%%" % [i + 1, 100.0 * seat_wins[i] / matches])
	lines.append("   wins by seat (fair %.1f%%): %s" % [fair, ", ".join(by_seat)])
	if deals != "none":
		lines.append("   deals a match: sealed %.2f, with a trade %.2f, kept %.2f, broken %.2f (caught %.2f); share broken %.0f%%; Pacts with the leader %.0f%%, of them broken %.0f%%" % [
			float(dstat.sealed) / matches, float(dstat.trades) / matches, float(dstat.kept) / matches, float(dstat.broken) / matches,
			float(dstat.caught) / matches, 100.0 * dstat.broken / maxi(1, dstat.sealed), 100.0 * dstat.leader / maxi(1, dstat.sealed),
			100.0 * dstat.leader_broken / maxi(1, dstat.leader)])
		var hw := []
		for hb in ["honest", "opportunist"]:
			if habit_seen[hb] > 0:
				hw.append("%s %.1f%% of %d seats" % [hb, 100.0 * habit_wins[hb] / habit_seen[hb], habit_seen[hb]])
		lines.append("   win rate by habit: %s; a seat that broke a promise won %.1f%% of %d; an honest seat that was bound won %.1f%% of %d; an honest seat in the spot where an opportunist breaks (partner on 850+, level or ahead) won %.1f%% of %d" % [
			", ".join(hw), 100.0 * betrayer_wins / maxi(1, betrayer_seen), betrayer_seen, 100.0 * bound_honest_wins / maxi(1, bound_honest_seen), bound_honest_seen,
			100.0 * tempted_wins / maxi(1, tempted_seen), tempted_seen])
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


## Others, the one with the most points first; a bound partner left out (see _betray for breaking the seal).
func _others(s, me: int) -> Array:
	var o := []
	for i in s.seats.size():
		if i != me and not (pact.has(me) and pact[me].partner == i) and not locked.has(i):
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
		_tribute_gain(s, s.turn, r.scored - Rules.score(cfg, r.faces))
	elif r.get("hubris", "") == "lost":
		_count("hubris", -Rules.score(cfg, r.faces) + int(r.get("half", 0)), 0)
	if r.get("glance", 0) > 0:
		_count("glance", 0 if r.purgatory else Rules.face_score(cfg, r.glance), 0)
		_tribute_gain(s, s.turn, 0 if r.purgatory else Rules.face_score(cfg, r.glance))
	if r.get("drip", false):
		_count("drip", int(cfg.drip_gain), 0)
		_tribute_gain(s, s.turn, int(cfg.drip_gain))


## Use an ability and count what it did to the user's and the others' points.
func _try(s, key: String, a: Dictionary) -> bool:
	var by: int = a.get("by", s.turn)
	if r27 and by == s.turn and one_used:
		return false
	if r27 and locked.has(int(a.get("target", -1))):
		return false
	if not _o11_allows(s, key, by, int(a.get("target", -1))):
		return false
	if key == "glance" and _o("glance_cost20") and s.seats[by].points < 20:
		return false
	if key == "deal" and a.has("target"):
		_deal_cfg(s, int(a.target))
	if key == "strike" and a.has("target"):
		_strike_cfg(s, by, int(a.target))
	var before := []
	for q in s.seats:
		before.append(q.points)
	var supply0: int = s.supply
	var r: Dictionary = Rules.use(s, key, a)
	last_use = r
	if r.is_empty():
		return false
	if key == "bite" and _o("bite_lead"):
		# Stage 11b: 20 plus a fifth of the target's lead over Gluttony (before the Bite), rounded to 10
		var t: int = int(a.target)
		var lead: int = maxi(0, before[t] - before[by])
		var extra: int = mini(_bite_extra(lead), s.seats[t].points)
		Rules.add_points(s, t, -extra)
		Rules.add_points(s, by, extra)
	if key == "feast" and _feast_gone() and s.supply > supply0:
		s.supply -= 1   # Stage 11b: the Feasted die leaves the game
	if _o("trib_cost50") and Sins.tier(key) == 2 and before[by] - s.seats[by].points > 0 and not r.get("free", false):
		_tribute_pay(s, by, _r10(Sins.cost(s.cfg, key) / 2.0))
	if key == "spark" and late_opt == "spark2" and Rules.final_leader(s) >= 0:
		# Stage 10b part 2, spark2: in the final round a second die of the target's showing 5 or 6 is rerolled too
		var t2: int = r.target
		var roll: Array = s.seats[t2].last_roll
		var j2 := -1
		for want in [6, 5]:
			for j in roll.size():
				if j2 < 0 and j != int(a.index) and roll[j] == want:
					j2 = j
		if j2 >= 0:
			var face: int = s.rng.randi_range(1, 6)
			Rules._change_die(s, t2, j2, face)
			if face <= int(s.cfg.low_max):
				Rules.add_points(s, t2, -int(s.cfg.spark_loss))
	if key == "allure":
		# Stage 10b: match30, a match also gives Lust 30; miss10, no match still gives Lust 10
		if allure_opt == "match30" and r.match:
			Rules.add_points(s, by, 30)
		elif allure_opt == "miss10" and not r.match:
			Rules.add_points(s, by, 10)
	if key == "glance":
		var gp = s.seats[by]
		if _o("glance_m1") and not gp.purgatory and gp.glance > 1:
			gp.glance -= 1   # Stage 11b: the copy shows one pip less
		if _o("glance_cost20"):
			Rules.add_points(s, by, -20)
			_count("glance_cost20", -20, 0)
	if key == "spark":
		spark_last[by] = s.round_number
	if by == s.turn:
		one_used = true
	if not by_round.has(s.round_number):
		by_round[s.round_number] = [0, 0]
	by_round[s.round_number][1] += 1
	if ATTACKS.has(key):
		by_round[s.round_number][0] += 1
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
		mine = r.scored - (0 if _falls(s.cfg, plain) else Rules.score(s.cfg, plain))
	_count(key, mine, theirs)
	_tribute_gain(s, by, mine)
	if key == "spark" or key == "strike":
		if not late_uses.has(s.round_number):
			late_uses[s.round_number] = {}
		var lu: Dictionary = late_uses[s.round_number]
		lu[key] = lu.get(key, 0) + 1
		lu[key + "_pts"] = lu.get(key + "_pts", 0) - theirs
	_vig_opt(s, key, by, r, a)
	return true


func _before_roll(s) -> void:
	var me: int = s.turn
	var p = s.seats[me]
	if p.sin == "pride" and fix.get("hubris", false):
		if not p.purgatory and (hubris_bot == "always" or _hubris_worth(s)):
			_try(s, "hubris", {})
	elif p.sin == "pride" and (hubris_bot == "always" or _hubris_bar(s) < 20 * (p.dice)):
		_try(s, "hubris", {})
	elif p.sin == "envy" and r27 and p.purgatory and fix.get("glance", false):
		_try(s, "glance", {})   # Stage 10b3: through the rules (glance_pick takes a low die; its rest is checked there)
	elif p.sin == "envy" and r27 and p.purgatory:
		# d) in Purgatory Glance may be used and takes a low die (the rules as built refuse abilities in Purgatory, so the
		# sim sets the copy itself, with Glance's rest while cfg.glance_rest is on)
		if not s.cfg.get("glance_rest", false) or s.turn_count - int(p.last_used.get("glance", -99)) > s.seats.size():
			for i in _others(s, me):
				for f in s.seats[i].last_roll:
					if f <= int(s.cfg.low_max) and p.glance == 0:
						p.glance = f
						p.last_used["glance"] = s.turn_count
						one_used = true
	elif p.sin == "envy":
		var best := [-1, -1, 0]
		for i in _others(s, me):
			var roll: Array = s.seats[i].last_roll
			for j in roll.size():
				if roll[j] > best[2]:
					best = [i, j, roll[j]]
		if best[2] >= 5:
			_try(s, "glance", {"target": best[0], "index": best[1]})
	if p.sin == "envy" and envy_opt == "glance_plus" and p.glance > 0:
		p.dice += 1   # Stage 10b4: the copy is an extra die (Rules.roll rolls dice - 1 and adds the copy)
		plus_die = true


## Lust's swap before scoring: the biggest gain allowed. The settled roll, or {} if none.
func _whisper(s) -> Dictionary:
	var me: int = s.turn
	# whisper_rest=1 (a rule change, not a number: Ben to rule): Lust's own Whisper not on two of Lust's turns running,
	# as Feast rests (and Green-Eyed Glance did until Stage 10c)
	if whisper_rest and s.turn_count - int(whisper_last.get(me, -99)) <= s.seats.size():
		return {}
	var mine: Array = s.seats[me].last_roll
	# Stage 11b: Whisper against Purgatory, on a roll that would fall (every die 1 to 3, or the p60/p70 share)
	var falls: bool = _falls(s.cfg, mine)
	if falls and (_o("whisper_nofall") or (_o("whisper_fall50") and s.seats[me].points < 50)):
		return {}
	if falls and _o("whisper_fall50"):
		var r50 := _whisper_pick(s, me, mine)
		if not r50.is_empty():
			Rules.add_points(s, me, -50)
			_count("whisper_fall50", -50, 0)
		return r50
	return _whisper_pick(s, me, mine)


func _whisper_pick(s, me: int, mine: Array) -> Dictionary:
	if fix.get("whisper", false):
		# Stage 10b3: Lust names whose die; the game takes the best swap with that player (Rules.whisper_best)
		var bt := -1
		var bw := []
		var bg := 0
		for t in s.seats.size():
			if t == me or (pact.has(me) and pact[me].partner == t) or locked.has(t):
				continue
			var w: Array = Rules.whisper_best(s, me, t)
			if w.is_empty():
				continue
			var g := _swap_gain(s, mine, w[0], s.seats[t].last_roll[w[1]])
			if g > bg:
				bt = t
				bw = w
				bg = g
		if bt >= 0 and _try(s, "whisper", {"mine": bw[0], "target": bt, "theirs": bw[1]}):
			whisper_last[me] = s.turn_count
			return last_use
		return {}
	var pairs: Array = Rules.whisper_pairs(s, me).filter(func(pr): return not (pact.has(me) and pact[me].partner == pr[1]) and not locked.has(pr[1]))
	pairs.sort_custom(func(x, y): return s.seats[x[1]].last_roll[x[2]] - mine[x[0]] > s.seats[y[1]].last_roll[y[2]] - mine[y[0]])
	for pr in pairs:
		if _try(s, "whisper", {"mine": pr[0], "target": pr[1], "theirs": pr[2]}):
			whisper_last[me] = s.turn_count
			return last_use
	return {}


## Wrath, out of turn: Spark of Rage on the player who just rolled, if they lead or rolled a 6.
func _spark_out_of_turn(s) -> void:
	var w := -1
	for i in s.seats.size():
		if s.seats[i].sin == "wrath" and i != s.turn:
			w = i
	if w < 0 or spark_mode == "own":
		return
	var t: int = s.turn
	var roll: Array = s.seats[t].last_roll
	var j := roll.find(6)
	if j < 0 and _leader(s, w) == t:
		j = roll.find(5)
	if j < 0:
		return
	if pact.has(w) and pact[w].partner == t:
		if _wants_betray(s, w, t, "spark"):
			_betray(s, w, t, "spark", {"by": w, "target": t, "index": j})
		return
	if attack_mode == "weigh":
		roll = s.seats[t].last_roll
		j = roll.find(6) if roll.has(6) else roll.find(5)
		if j < 0 or _value(s, w, t, "spark") <= 0.0:
			return
	_try(s, "spark", {"by": w, "target": t, "index": j})


## What a target of Vengeful Strike or Cut a Deal chooses.
func _choice(s, t: int, key: String) -> String:
	var tp = s.seats[t]
	if key == "deal":
		_deal_cfg(s, t)
		var tc := _tchoice()
		if tc == "logs":
			# Stage 10b3: as Ben's players chose (both match logs: 3 paid, 2 lent)
			var pays: bool = tp.points >= int(s.cfg.deal_pay)
			var lends: bool = Rules.spare(s, t)
			if pays and lends:
				return "points" if rng.randf() < LOG_PAY else "die"
			return "points" if pays else "die"
		if tc == "cheap":
			var pay: int = int(s.cfg.deal_pay)
			var lend: int = 25 * int(s.cfg.deal_rounds)
			var can_pay: bool = tp.points >= pay
			if Rules.spare(s, t) and (lend < pay or not can_pay):
				return "die"
			return "points" if can_pay else "die"
	if key == "strike":
		_strike_cfg(s, s.turn, t)
	var cost: int = int(s.cfg.strike_loss) if key == "strike" else int(s.cfg.deal_pay)
	if tp.points >= 150 or not Rules.spare(s, t):
		return "points" if tp.points >= cost or key == "strike" else "die"
	return "die"


func _can_spend(s, key: String) -> bool:
	var cost: int = 0 if (Sins.tier(key) == 2 and _free(s, s.turn, key)) else Sins.cost(s.cfg, key)
	return policy != "lean" or s.seats[s.turn].points - cost >= 100


## D: the attack is free: the final round, or a player within 150 of the leader (not the leader).
## D2: the same, for Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite only (Cut a Deal stays at 70).
func _free(s, me: int, key := "") -> bool:
	if arow != "D" and arow != "D2":
		return key != "" and Rules.free_attack(s, me, key)   # the built rule (0.26.0): no pay-back, the rules charge 0
	if arow == "D2" and not ["strike", "aura", "superiority", "bite"].has(key):
		return false
	if Rules.final_leader(s) >= 0:
		return true
	var top := _leader(s, -1)
	return top != me and s.seats[top].points - s.seats[me].points <= 150


## Use an ability; in D a free one has its cost paid back (put in before, so the rules let it through).
func _attack(s, me: int, key: String, a: Dictionary) -> bool:
	var cost: int = Sins.cost(s.cfg, key) if Sins.tier(key) == 2 else 0
	var free: bool = cost > 0 and (arow == "D" or arow == "D2") and _free(s, me, key)
	if free:
		s.seats[me].points += cost
	var ok := _try(s, key, a)
	if free and not ok:
		s.seats[me].points -= cost
	return ok


## What an attack by me on t is worth: the damage (in full on my strongest rival, 0.4 on others), plus what it gives me,
## less its cost; 100 more if it takes a player on 1000 or more, out of Purgatory, under 1000.
func _value(s, me: int, t: int, key: String, choice := "") -> float:
	var cfg: Dictionary = s.cfg
	var tp = s.seats[t]
	var w := 1.0 if t == _leader(s, me) else 0.4
	var dmg := 0.0
	var gain := 0.0
	match key:
		"spark":
			var f: int = 6 if tp.last_roll.has(6) else 5
			dmg = f * 10 - 25 + 0.5 * int(cfg.spark_loss)
			if late_opt == "spark2" and Rules.final_leader(s) >= 0 and tp.last_roll.count(5) + tp.last_roll.count(6) >= 2:
				dmg *= 2.0   # two dice rerolled
		"strike":
			_strike_cfg(s, me, t)
			if choice == "die":
				dmg = 25.0 * int(cfg.strike_rounds)
				gain = dmg
			else:
				dmg = mini(int(cfg.strike_loss), tp.points)
		"deal":
			_deal_cfg(s, t)
			if choice == "die":
				dmg = 25.0 * int(cfg.deal_rounds)
			else:
				dmg = mini(int(cfg.deal_pay), tp.points)
			gain = dmg
		"bite":
			var steal: int = int(cfg.bite_steal)
			if _o("bite_lead"):
				steal += _bite_extra(maxi(0, tp.points - s.seats[me].points))
			dmg = mini(steal, tp.points)
			gain = dmg
		"aura":
			dmg = 14.0   # one die rolled twice, the lower kept: about 14 points off the next roll
			gain = int(cfg.aura_gain)
		"allure":
			dmg = 13.0   # a match about 1 time in 6, and a die kept is worth about 25 a turn
			gain = 13.0
	var cost: int = 0 if (Sins.tier(key) == 1 or _free(s, me, key)) else Sins.cost(cfg, key)
	var v := w * dmg + gain - cost
	if not tp.purgatory and tp.points >= int(cfg.win) and tp.points - dmg < int(cfg.win):
		v += 100.0
	if tp.sin == "pride" and tp.armed:
		v -= int(cfg.superiority_loss)
	return v


## Weighing bots: each attack the turn player has, on the target where it is worth most, if it is worth more than 0.
func _weigh_turn(s, me: int) -> void:
	var p = s.seats[me]
	var keys := {"wrath": ["spark", "strike"], "greed": ["deal"], "gluttony": ["bite"], "sloth": ["aura"], "lust": ["allure"]}
	if r27 and p.sin == "wrath":
		# one ability a turn: the one worth more, Spark of Rage or Vengeful Strike, on its best target
		var bk := ""
		var bv := 0.0
		var ba := {}
		for key in ["spark", "strike"]:
			if key == "strike" and not _can_spend(s, key):
				continue
			for t in _others(s, me):
				var a := {"target": t}
				var choice := ""
				if key == "spark":
					var roll: Array = s.seats[t].last_roll
					var j: int = roll.find(6) if roll.has(6) else roll.find(5)
					if j < 0:
						continue
					a["index"] = j
				else:
					choice = _choice(s, t, key)
					a["choice"] = choice
				var v := _value(s, me, t, key, choice)
				if v > bv and Rules.block(s, key, a) == "" and _o11_allows(s, key, me, t):
					bk = key
					bv = v
					ba = a
		if bk != "":
			_attack(s, me, bk, ba)
		return
	for key in keys.get(p.sin, []):
		if key != "spark" and key != "allure" and not _can_spend(s, key):
			continue
		var best := -1
		var best_v := 0.0
		var best_a := {}
		for t in _others(s, me):
			var a := {"target": t}
			var choice := ""
			if key == "spark":
				var roll: Array = s.seats[t].last_roll
				var j: int = roll.find(6) if roll.has(6) else roll.find(5)
				if j < 0:
					continue
				a["index"] = j
			elif key == "deal" and _tchoice() == "logs":
				pass   # Stage 10b3: weighed at the targets' mix below; the target chooses only when the Deal is made
			elif key == "strike" or key == "deal":
				choice = _choice(s, t, key)
				a["choice"] = choice
			elif key == "allure":
				continue   # weighed as a pair below
			var v := _value(s, me, t, key, choice)
			if key == "deal" and _tchoice() == "logs":
				v = _deal_mix(s, me, t)
			if v > best_v and Rules.block(s, key, a) == "" and _o11_allows(s, key, me, t):
				best = t
				best_v = v
				best_a = a
		if key == "allure" and _allure_opt() != "":
			_allure11(s, me)
		elif key == "allure" and s.seats.size() > 2 and _can_spend(s, key):
			var lead := _others(s, me)
			if r27:
				# c) only two players who share a die value: the pair with the most points that does
				var pair := []
				for x in lead.size():
					for y in range(x + 1, lead.size()):
						if pair.is_empty():
							for f in s.seats[lead[x]].last_roll:
								if s.seats[lead[y]].last_roll.has(f):
									pair = [lead[x], lead[y]]
				lead = pair
			if lead.size() >= 2 and _value(s, me, lead[0], "allure") > 0.0 and not s.seats[lead[0]].last_roll.is_empty() and not s.seats[lead[1]].last_roll.is_empty():
				var a2 := {"a": lead[0], "b": lead[1], "pick_a": rng.randi_range(0, s.seats[lead[0]].last_roll.size() - 1), "pick_b": rng.randi_range(0, s.seats[lead[1]].last_roll.size() - 1)}
				if s.seats[lead[0]].last_roll[a2.pick_a] == s.seats[lead[1]].last_roll[a2.pick_b] and Rules.spare(s, lead[0]):
					a2["take"] = lead[0]
				_attack(s, me, "allure", a2)
		if best >= 0:
			if key == "deal" and not best_a.has("choice"):
				best_a["choice"] = _choice(s, best, "deal")
			_attack(s, me, key, best_a)
	if p.sin == "pride" and _can_spend(s, "superiority") and not p.armed:
		var cost: int = 0 if _free(s, me, "superiority") else Sins.cost(s.cfg, "superiority")
		var chance := 0.6 if _leader(s, -1) == me else 0.3
		if int(s.cfg.superiority_loss) * chance - cost > 0.0:
			_attack(s, me, "superiority", {})


func _gambit(s) -> void:
	var me: int = s.turn
	var p = s.seats[me]
	if pact.has(me):
		var t: int = pact[me].partner
		var key := ""
		match p.sin:
			"wrath":
				key = "strike" if p.tier2 and p.points >= Sins.cost(s.cfg, "strike") else "spark"
			"greed":
				key = "deal"
			"gluttony":
				key = "bite"
			"sloth":
				key = "aura"
		if key != "" and _wants_betray(s, me, t, key):
			var a := {"target": t}
			if key == "spark":
				a["index"] = s.seats[t].last_roll.find(6) if s.seats[t].last_roll.has(6) else s.seats[t].last_roll.find(5)
			elif key == "strike" or key == "deal":
				a["choice"] = _choice(s, t, key)
			if key != "spark" or a.index >= 0:
				_betray(s, me, t, key, a)
	var lead := _others(s, me)
	var every: bool = attack_mode == "all"
	if r27 and p.sin == "gluttony":
		var fb := -1
		for j in p.last_roll.size():
			if p.last_roll[j] >= 4 and (fb < 0 or p.last_roll[j] < p.last_roll[fb]):
				fb = j
		# Stage 10b3, the feast fix: only when Feast is worth more than the die it costs, and more than a Bite now
		if fb >= 0 and (not fix.get("feast", false) or (_feast_value(s, me) > 0.0 and _feast_value(s, me) >= _best_bite(s, me))):
			_try(s, "feast", {"index": fb})
	if not every:
		_weigh_turn(s, me)
	match p.sin:
		"wrath" when every:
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
		"greed" when every:
			if _can_spend(s, "deal"):
				for t in lead:
					if _try(s, "deal", {"target": t, "choice": _choice(s, t, "deal")}):
						break
		"lust" when every:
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
		"pride" when every:
			if p.points >= 300 and _can_spend(s, "superiority"):
				_try(s, "superiority", {})
		"gluttony":
			var best := -1
			for j in p.last_roll.size():
				if p.last_roll[j] >= 4 and (best < 0 or p.last_roll[j] < p.last_roll[best]):
					best = j
			if best >= 0 and not (r27 and fix.get("feast", false)):   # with the feast fix it was weighed above
				_try(s, "feast", {"index": best})
			if every and _can_spend(s, "bite"):
				for t in lead:
					if _try(s, "bite", {"target": t}):
						break
		"sloth" when every:
			if _can_spend(s, "aura"):
				for t in lead:
					if _try(s, "aura", {"target": t}):
						break


## The final round: [its leader when it began (-1: none), knocked (that leader is now under 1000), begun just now].
func _final_watch(s, fseat: int, fknocked: bool) -> Array:
	var now := Rules.final_leader(s)
	var begun := false
	if fseat < 0 and now >= 0:
		fseat = now
		begun = true
	if fseat >= 0 and s.seats[fseat].points < int(s.cfg.win):
		fknocked = true
	return [fseat, fknocked, begun]


## A Purgatory run ends (or the match does): counted by dice at entry. True if it was 3 or more missed turns.
func _close_ep(eps: Dictionary, e: Array) -> bool:
	var d: int = mini(5, maxi(2, e[0]))
	if not eps.has(d):
		eps[d] = [0, 0, 0]
	eps[d][0] += 1
	eps[d][1] += e[1]
	eps[d][2] += e[1] - 1
	return e[1] >= 3


# ---- deals (docs/deal-options.md, the smallest version), played around the unchanged rules

func _pact_turn_start(s) -> void:
	var me: int = s.turn
	if not pact.has(me):
		return
	var pc: Dictionary = pact[me]
	if pc.offerer == me:
		# the promise ends kept: the offerer's perk, then both are free
		_perk(s, me, pc)
		dstat.kept += 1
		pact.erase(me)
		pact.erase(pc.partner)
	else:
		_perk(s, me, pc)


func _perk(s, seat: int, pc: Dictionary) -> void:
	var q = s.seats[seat]
	if q.points < 700 and not q.purgatory:
		Rules.add_points(s, seat, 10)
		pc.perks[seat] = int(pc.perks.get(seat, 0)) + 10


## An unbound bot that is not the leader offers a Pact to the free non-leader with the most points; any non-leader accepts.
func _offer(s) -> void:
	var me: int = s.turn
	var n: int = s.seats.size()
	var top := _leader(s, -1)
	var leads: bool = me == top
	if pact.has(me) or s.seats[me].purgatory or (leads and pact_kind == "small"):
		return
	if leads and s.seats[me].points < stake:
		return
	var best := -1
	for i in n:
		if i == me or i == top or pact.has(i) or s.seats[i].purgatory:
			continue
		if best < 0 or s.seats[i].points > s.seats[best].points:
			best = i
	if best < 0:
		return
	var pc := {"partner": best, "offerer": me, "perks": {}, "leader": leads}
	var mirror := {"partner": me, "offerer": me, "perks": pc.perks, "leader": leads}
	pact[me] = pc
	pact[best] = mirror
	dstat.sealed += 1
	if leads:
		dstat.leader += 1
		Rules.add_points(s, best, -Rules.add_points(s, me, -stake))   # E, F: the leader's stake, to the partner, for good
	# the trade inside it, when the supply is empty
	if s.supply == 0:
		var price := 40
		var win := int(s.cfg.win)
		var mp = s.seats[me]
		var bp = s.seats[best]
		if mp.points >= price + 20 and Rules.spare(s, best) and bp.points + price < win:
			Rules.add_points(s, me, -price)
			Rules.add_points(s, best, price)
			Rules._take_die(s, best, me, 1)
			dstat.trades += 1
		elif bp.points >= price + 20 and Rules.spare(s, me) and mp.points + price < win and mp.dice >= 4:
			Rules.add_points(s, best, -price)
			Rules.add_points(s, me, price)
			Rules._take_die(s, me, best, 1)
			s.loans[-1].fresh = false   # taken on another player's turn: it counts from the taker's next turn
			dstat.trades += 1


func _wants_betray(s, me: int, t: int, key: String) -> bool:
	var tp = s.seats[t]
	var stop: bool = tp.points >= 850 and tp.points >= s.seats[me].points
	if habit[me] != "opportunist":
		if stop:
			tempted[me] = true
		return false
	if stop:
		return true
	# worth more than it costs on average, against using the ability on another player: (1 - c) x k x V - c x P - V,
	# c = 1/3, k = how many times it lands (2 in small, 1 in E and F, where this is never above 0)
	var v := {"strike": 50, "deal": 50, "bite": 20, "spark": 37, "aura": 20}
	var penalty: int = due_base + int(pact[me].perks.get(me, 0))
	var k := 2.0 if pact_kind == "small" else 1.0
	return (2.0 / 3.0) * k * v.get(key, 0) - penalty / 3.0 - v.get(key, 0) > 0.0


## Break the seal: one die; caught on 1 or 2. Either way the Pact ends.
func _betray(s, me: int, t: int, key: String, a: Dictionary) -> void:
	if Rules.block(s, key, a) != "":
		return
	var pc: Dictionary = pact[me]
	pact.erase(me)
	pact.erase(t)
	betrayed[me] = true
	dstat.broken += 1
	if pc.get("leader", false):
		dstat.leader_broken += 1
	var p = s.seats[me]
	if rng.randi_range(1, 6) <= 2:
		dstat.caught += 1
		# the ability does nothing: its cost is paid and it counts as used; an armed Superiority still costs 20
		if Sins.tier(key) == 2:
			Rules.add_points(s, me, -Sins.cost(s.cfg, key))
			p.used_t2 = true
		elif me == s.turn:
			p.used_t1 = true
		if key == "spark":
			p.spark_used = true
		if me == s.turn:
			p.used[key] = true
		p.last_target[key] = t
		Rules._targeted(s, me, t, {"superiority": []})
		var due: int = -Rules.add_points(s, me, -(due_base + int(pc.perks.get(me, 0))))
		Rules.add_points(s, t, due)
		return
	if not _try(s, key, a):
		return
	if pact_kind != "small":
		return   # E, F: the ability lands once
	var tp = s.seats[t]
	match key:
		"bite":
			Rules.add_points(s, me, -Rules.add_points(s, t, -int(s.cfg.bite_steal)))
		"strike", "deal":
			if a.choice == "die":
				s.loans[-1].left += int(s.cfg[key + "_rounds"])
			elif key == "strike":
				Rules.add_points(s, t, -int(s.cfg.strike_loss))
			else:
				Rules.add_points(s, me, -Rules.add_points(s, t, -int(s.cfg.deal_pay)))
		"spark":
			for j in tp.last_roll.size():
				if j != a.index and tp.last_roll[j] >= int(s.cfg.spark_min):
					var f: int = rng.randi_range(1, 6)
					Rules._change_die(s, t, j, f)
					if f <= int(s.cfg.low_max):
						Rules.add_points(s, t, -int(s.cfg.spark_loss))
					break


## Envy's Jealous Grasp: the first copy that works, Feast first (with the grasp fix: the copy worth the most, if it is
## worth more than Grasp's cost).
func _grasp(s, me: int, lead: Array) -> void:
	var p = s.seats[me]
	if fix.get("grasp", false):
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
					v = _feast_value(s, me)
				"spark":
					var bt := -1
					for i in lead:
						var roll: Array = s.seats[i].last_roll
						if not (roll.has(6) or roll.has(5)):
							continue
						var vi := _value(s, me, i, "spark")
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
			if _try(s, "grasp", o[1]):
				return
		return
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
				var pairs: Array = Rules.whisper_pairs(s, me).filter(func(pr): return not (pact.has(me) and pact[me].partner == pr[1]))
				if pairs.is_empty():
					continue
				a["mine"] = pairs[0][0]
				a["target"] = pairs[0][1]
				a["theirs"] = pairs[0][2]
		if _try(s, "grasp", a):
			return


## Stage 10b: this match's Cut a Deal payment and lend for a Deal on seat t now (deal_opt), set on s.cfg.
func _deal_cfg(s, t: int) -> void:
	var pay := deal_pay0
	var rounds := deal_rounds0
	var share: int = maxi(10, int(round(s.seats[t].points * 0.1 / 10.0)) * 10)
	match deal_opt:
		"grow10": pay = deal_pay0 + 10 * (s.round_number - 1)
		"share10": pay = share
		"share10_50": pay = maxi(deal_pay0, share)
		"lend2late": rounds = 2 if s.round_number >= 5 else deal_rounds0
	s.cfg["deal_pay"] = pay
	s.cfg["deal_rounds"] = rounds


## Stage 10b part 2: this match's Vengeful Strike loss for me striking seat t now (late_opt), set on s.cfg.
func _strike_cfg(s, me: int, t: int) -> void:
	var loss := strike_loss0
	match late_opt:
		"strike_round": loss = strike_loss0 + 10 * (s.round_number - 1)
		"strike_lead": loss = strike_loss0 + int(round(maxi(0, s.seats[t].points - s.seats[me].points) * 0.2 / 10.0)) * 10
	s.cfg["strike_loss"] = loss


## Stage 10b part 2, vig_opt: The Vig's extra pay to Greed after an ability (see the top of the file).
func _vig_opt(s, key: String, by: int, r: Dictionary, a: Dictionary) -> void:
	if vig_opt == "base":
		return
	var g: int = Rules.vig_seat(s, by)
	if g < 0:
		return
	var pay := false
	if vig_opt == "always_pay" or (vig_opt == "empty_pay" and s.supply == 0):
		pay = Sins.tier(key) == 2 and Sins.cost(s.cfg, key) > 0 and not r.get("free", false)
	elif vig_opt == "empty_move" and s.supply == 0:
		if key == "strike" and r.get("choice", "") == "die":
			pay = int(r.target) != g
		elif key == "allure" and int(r.get("take", -1)) >= 0:
			pay = int(r.take) != g
	if pay:
		Rules.add_points(s, g, int(s.cfg.vig))
		_count("vig", int(s.cfg.vig), 0)


## Stage 10b part 2, hubris=scale: the number to beat scaled by Pride's dice over the dice of the roll it beats.
func _hubris_bar(s) -> int:
	var bar: int = Rules.hubris_target(s)
	if hubris_opt != "scale":
		return bar
	var prev = s.seats[(s.turn + s.seats.size() - 1) % s.seats.size()]
	var pn: int = prev.last_roll.size()
	if pn == 0:
		return bar
	return int(round(bar * float(s.seats[s.turn].dice) / pn / 10.0)) * 10


## Stage 10b part 2, hubris_opt: a declared Hubris settled again by the option (half the roll on a loss, or the scaled
## number to beat). Changes the seat's points, last_score, last_mult and r.
func _hubris_opt(s, r: Dictionary) -> void:
	if hubris_opt == "base" or r.is_empty() or str(r.get("hubris", "")) == "":
		return
	var p = s.seats[s.turn]
	var raw := Rules.score(s.cfg, r.faces)
	var add := int(s.cfg.hubris_win_add)
	if hubris_opt == "half" or hubris_opt == "half_few":
		if r.hubris == "lost" and (hubris_opt == "half" or r.faces.size() <= 3):
			var half: int = raw / 2 / 10 * 10
			Rules.add_points(s, s.turn, half)
			p.last_score = half
			r["scored"] = half
			r["half"] = half
		return
	# scale: what the roll had to beat, scaled; settle again if that changes the outcome
	var prev = s.seats[(s.turn + s.seats.size() - 1) % s.seats.size()]
	var pn: int = prev.last_roll.size()
	var bar: int = r.beat if pn == 0 else int(round(r.beat * float(r.faces.size()) / pn / 10.0)) * 10
	var won := raw > bar
	if won and r.hubris == "lost":
		Rules.add_points(s, s.turn, raw + add)
		p.last_score = raw + add
		p.last_mult = 1
		r["hubris"] = "won"
		r["scored"] = raw + add
	elif not won and r.hubris == "won":
		Rules.add_points(s, s.turn, -(raw + add))
		p.last_score = 0
		p.last_mult = 0
		r["hubris"] = "lost"
		r["scored"] = 0
	r["beat"] = bar


## Stage 10b part 2, purg_opt: the extra ways into Purgatory (see the top of the file), after the roll is settled.
func _purg_opt(s, r: Dictionary, was_in: bool, pts_before: int) -> void:
	if not purg_opt.begins_with("no56") or r.is_empty() or was_in or r.purgatory:
		return
	var p = s.seats[s.turn]
	var fall := false
	if purg_opt == "no56_4" or purg_opt == "no56_5":
		var need := 4 if purg_opt == "no56_4" else 5
		if r.faces.size() >= need and not (r.faces.has(5) or r.faces.has(6)):
			fall = true
			Rules.add_points(s, s.turn, pts_before - p.points)   # the roll scores nothing, as a fall's
			p.last_score = 0
			p.last_mult = 0
			r["scored"] = 0
			r["hubris"] = ""
			r["drip"] = false
	if fall:
		p.purgatory = true
		s.phase = Rules.END
		r["purgatory"] = true
		r["fell"] = purg_opt


# ---- Stage 10b3: the bot fixes' helpers

## The Cut a Deal target choice in use: tchoice=, or logs with the deal fix, else the old bot.
func _tchoice() -> String:
	if tchoice != "":
		return tchoice
	return "logs" if fix.get("deal", false) else "bot"


## What a Cut a Deal on t is worth to me with the targets choosing as in Ben's logs (pay LOG_PAY of the time when they
## can do both).
func _deal_mix(s, me: int, t: int) -> float:
	var tp = s.seats[t]
	_deal_cfg(s, t)
	var pays: bool = tp.points >= int(s.cfg.deal_pay)
	var lends: bool = Rules.spare(s, t)
	if pays and lends:
		return LOG_PAY * _value(s, me, t, "deal", "points") + (1.0 - LOG_PAY) * _value(s, me, t, "deal", "die")
	return _value(s, me, t, "deal", "points" if pays else "die")


## Points a Whisper swap gains on an unscored roll (mine): the roll with their face in place of mine at i, against the
## roll as it is; a roll of all 1-3s scores nothing (Purgatory).
func _swap_gain(s, mine: Array, i: int, got: int) -> int:
	var before: int = 0 if _falls(s.cfg, mine) else Rules.score(s.cfg, mine)
	var after_roll: Array = mine.duplicate()
	after_roll[i] = got
	var after: int = 0 if _falls(s.cfg, after_roll) else Rules.score(s.cfg, after_roll)
	return after - before


## One roll of n dice: {score: chance}. A 1-3 scores 0 (chance 1/2), a 4, 5 or 6 its 40, 50 or 60 (1/6 each); a score
## of 0 is the all-low roll (Purgatory).
func _dist(n: int) -> Dictionary:
	if dists.has(n):
		return dists[n]
	# Stage 11b: keyed by [lows, score] first, so a roll that falls by this row's rule (_fall_pct) scores 0
	var d := {Vector2i(0, 0): 1.0}
	for k in n:
		var nd := {}
		for key in d:
			for f in [[1, 0, 0.5], [0, 40, 1.0 / 6.0], [0, 50, 1.0 / 6.0], [0, 60, 1.0 / 6.0]]:
				var nk := Vector2i(key.x + f[0], key.y + f[1])
				nd[nk] = nd.get(nk, 0.0) + d[key] * f[2]
		d = nd
	var out := {}
	for key in d:
		var sc: int = 0 if key.x * 100 >= _fall_pct() * n else key.y
		out[sc] = out.get(sc, 0.0) + d[key]
	dists[n] = out
	return out


## Is declaring Hubris worth more on average than not? With the dice Pride rolls now (a Lethargic Aura or a Glance is
## not in it), against the number to beat (scaled, for hubris=scale), with this row's loss rule (half, half_few).
func _hubris_worth(s) -> bool:
	var p = s.seats[s.turn]
	var n: int = p.dice
	var bar: int = _hubris_bar(s)
	var add := int(s.cfg.hubris_win_add)
	var half: bool = hubris_opt == "half" or (hubris_opt == "half_few" and n <= 3)
	var ev_no := 0.0
	var ev_yes := 0.0
	var d := _dist(n)
	for sc in d:
		ev_no += sc * d[sc]
		if sc > bar:
			ev_yes += (sc * int(s.cfg.hubris_win_pct) / 100 + add) * d[sc]
		elif half:
			ev_yes += (sc / 2 / 10 * 10) * d[sc]
	return ev_yes > ev_no


## What a Feast by this seat now is worth, against the die it costs (see the top of the file, the feast fix). Turns left:
## the points the leader still needs at the leader's pace so far (none in the final round).
func _feast_value(s, me: int) -> float:
	var p = s.seats[me]
	var cfg: Dictionary = s.cfg
	var left := _turns_left(s)
	var cap := 5 if policy == "lean" else 99
	var buys: bool = int(cfg.buys_a_turn) - p.bought > 0
	var gain := float(cfg.feast_gain)
	var die := 25.0 * left   # a die scores about 25 a roll
	if _o("feast_nobuy"):
		return gain - die   # Stage 11b: no buy on a Feast turn
	if _feast_gone():
		buys = buys and s.supply > 0   # Stage 11b: the die does not go back to the supply
	if s.supply > 0 and buys and p.points >= int(cfg.die_cost) and p.dice < cap and _buy_worth(s):
		return gain - die   # the one buy this turn replaces the Feasted die instead of adding one
	if buys and p.points + int(cfg.feast_gain) >= int(cfg.die_cost) and p.dice - 1 < cap and _buy_worth(s):
		var g: int = Rules.vig_seat(s, me)
		var vig := 0.0 if g < 0 else (1.0 if g == _leader(s, me) else 0.4) * int(cfg.vig)
		return gain - int(cfg.die_cost) - vig   # bought straight back
	return gain - die


## The turn player's turns likely left after this one: the points the leader still needs at the leader's pace so far
## (none once the final round has begun). An estimate for the bots, not a rule.
func _turns_left(s) -> float:
	if Rules.final_leader(s) >= 0:
		return 0.0
	var top := 0
	for q in s.seats:
		top = maxi(top, q.points)
	var pace: float = maxf(80.0, float(top) / maxi(1, s.round_number))
	return ceilf(maxf(0.0, int(s.cfg.win) - top) / pace)


## The buy fix: a die bought now is rolled from the next turn; it is worth its price (50) if it is likely to be rolled
## twice or more (about 25 a roll). Without the fix, a bot buys whenever it may.
func _buy_worth(s) -> bool:
	return not fix.get("buy", false) or 25.0 * _turns_left(s) >= int(s.cfg.die_cost)


## The best Voracious Bite I could make now (0 if none): to set Feast against it.
func _best_bite(s, me: int) -> float:
	if s.seats[me].sin != "gluttony" or not _can_spend(s, "bite"):
		return 0.0
	var best := 0.0
	for t in _others(s, me):
		if Rules.block(s, "bite", {"target": t}) == "":
			best = maxf(best, _value(s, me, t, "bite"))
	return best


# ---- Stage 11b options (o11; see the top of the file)

## Is this Stage 11b option on in this row (o11 may join several with "+")?
func _o(item: String) -> bool:
	return o11s.has(item)


## Does the Feasted die leave the game in this row (feast_gone, feast_gone100, feast_gone120)?
func _feast_gone() -> bool:
	return _o("feast_gone") or _o("feast_gone100") or _o("feast_gone120")


## bite_lead's extra steal for a target lead of lead points: a fifth, rounded to 10, at most N with bite_cap<N>.
func _bite_extra(lead: int) -> int:
	var extra: int = _r10(lead / 5.0)
	for item in o11s:
		if item.begins_with("bite_cap"):
			var cap_s: String = item.trim_prefix("bite_cap")
			assert(cap_s.is_valid_int(), "bad o11 item " + item)
			extra = mini(extra, int(cap_s))
	return extra


## The two-player Wrath options and diagnostics (w2_*; see the top of the file): may this use of Spark of Rage or
## Vengeful Strike by seat by on seat t (-1: none yet) go ahead? Always true at 3 and 4 players and for other abilities.
func _o11_allows(s, key: String, by: int, t: int) -> bool:
	if s.seats.size() != 2 or (key != "spark" and key != "strike"):
		return true
	if key == "strike":
		return not _o("w2_nostrike")
	if _o("w2_nospark"):
		return false
	if _o("w2_own") and by != s.turn:
		return false
	if _o("w2_rest") and s.round_number - int(spark_last.get(by, -99)) < 2:
		return false
	if _o("w2_behind") and t >= 0 and s.seats[t].points <= s.seats[by].points:
		return false
	return true


## The Allure replacement on in this row ("" for Entangling Allure as built).
func _allure_opt() -> String:
	for item in o11s:
		if item.begins_with("allure_"):
			return item
	return ""


## The share of a roll's dice on 1 to 3 at which it falls into Purgatory: 100 as built (every die), 60 or 70 for the
## p60 and p70 rows.
func _fall_pct() -> int:
	for item in o11s:
		if item.begins_with("p60"):
			return 60
		if item.begins_with("p70"):
			return 70
	return 100


## Does this roll fall into Purgatory by this row's rule? (Not for an escape roll: the caller checks.)
func _falls(cfg: Dictionary, faces: Array) -> bool:
	return not faces.is_empty() and Rules.lows(cfg, faces) * 100 >= _fall_pct() * faces.size()

## Rounded to the nearest 10 (5 up).
func _r10(x: float) -> int:
	return int(floor((x + 5.0) / 10.0)) * 10


## p60, p70 (and their _t48, _none rows): a settled roll, not an escape roll, falls when that share or more of its dice
## show 1 to 3; it scores nothing (Hubris, Slow Drip and the roll's points taken back) and is not tithed.
func _o11_fall(s, r: Dictionary, was_in: bool, pts_before: int) -> void:
	if _fall_pct() == 100 or r.is_empty() or was_in:
		return
	var faces: Array = r.faces
	if faces.is_empty() or not _falls(s.cfg, faces):
		return
	var p = s.seats[s.turn]
	for t in r.get("tithe", []):
		p.tithed.erase(int(t.at))   # a roll that falls is not tithed
	Rules.add_points(s, s.turn, pts_before - p.points)
	p.last_score = 0
	p.last_mult = 0
	p.purgatory = true
	s.phase = Rules.END
	r["scored"] = 0
	r["hubris"] = ""
	r["drip"] = false
	r["tithe"] = []
	r["purgatory"] = true


## allure_smitten: the target's roll is settled; Lust gains half of what it scored, rounded down to 10.
func _o11_smitten(s, r: Dictionary) -> void:
	if not smitten.has(s.turn):
		return
	var lust: int = smitten[s.turn]
	smitten.erase(s.turn)
	var half: int = int(r.get("scored", 0)) / 2 / 10 * 10 if not r.is_empty() else 0
	if half > 0:
		Rules.add_points(s, lust, half)
		_count("allure", half, 0)
		_tribute_gain(s, lust, half)


## Tribute (trib_gain20, trib_gainonly20): a fifth of what another player gained from an ability, to Greed.
func _tribute_gain(s, by: int, gained: int) -> void:
	if not (_o("trib_gain20") or _o("trib_gainonly20")) or gained <= 0:
		return
	_tribute_pay(s, by, _r10(gained / 5.0))


## Tribute's pay to a Greed other than by, out of Purgatory.
func _tribute_pay(s, by: int, amount: int) -> void:
	if amount <= 0:
		return
	var g: int = Rules.vig_seat(s, by)
	if g < 0:
		return
	Rules.add_points(s, g, amount)
	_count("vig", amount, 0)


## Lust's Allure replaced (allure_charm, allure_smitten, allure_kiss): Tier 2, one ability a turn, not the same player
## twice running; the bot picks its target (see the top of the file). Played by the sim, not Rules.use.
func _allure11(s, me: int) -> void:
	var p = s.seats[me]
	if not p.tier2 or p.purgatory or one_used or not p.used.is_empty() or s.phase != Rules.GAMBIT:
		return
	var opt := _allure_opt()
	var cost: int = 30 if opt == "allure_charm" else 10
	if p.points < cost or (policy == "lean" and p.points - cost < 100):
		return
	var best := -1
	var best_v := -1.0
	for t in _others(s, me):
		# not the same player twice running; at 2 players, not on two of her turns running (as Strike, Deal and Bite)
		var last: Array = allure_last.get(me, [-1, -99])
		if (last[0] == t and (s.seats.size() > 2 or s.turn_count - int(last[1]) <= s.seats.size())) or locked.has(t):
			continue
		var q = s.seats[t]
		var v := -1.0
		match opt:
			"allure_charm":
				if Rules.spare(s, t) and not q.purgatory:
					v = float(q.points)
			"allure_smitten":
				if not smitten.has(t) and not q.purgatory:
					v = float(q.dice) * 100.0 + q.points * 0.01
			"allure_kiss":
				var shared := false
				for f in q.last_roll:
					if p.last_roll.has(f):
						shared = true
				if shared:
					v = 1000.0 - q.points   # the gift of 20 to the one furthest behind
		if v > best_v:
			best = t
			best_v = v
	if best < 0:
		return
	Rules.add_points(s, me, -cost)
	var mine := -cost
	match opt:
		"allure_charm":
			Rules._take_die(s, best, me, 1)   # what the die scores shows in her rolls, not here
		"allure_smitten":
			smitten[best] = me
		"allure_kiss":
			Rules.add_points(s, me, 50)
			Rules.add_points(s, best, 20)
			mine += 50
	allure_last[me] = [best, s.turn_count]
	p.used["allure"] = true
	p.used_t2 = true
	one_used = true
	if not by_round.has(s.round_number):
		by_round[s.round_number] = [0, 0]
	by_round[s.round_number][1] += 1
	by_round[s.round_number][0] += 1
	_count("allure", mine, 0)

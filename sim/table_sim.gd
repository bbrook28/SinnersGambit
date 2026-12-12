## Step 1 sim: bots play the built rules (game/rules.gd) at 2, 3 and 4 seats with the Sins dealt at random.
## godot --headless --path . --script res://sim/table_sim.gd -- [matches=4000] [seed=1] [seats=2,3,4] [pass=full,lean,plain] [key=value ...]
## Any game/config.gd key overrides the rules (win=1500, feast_gain=100, ...). Report: stdout and build/sim_step1/<out>_<seed>.txt
## (out=table unless given).
##
## The base row is the rules as built: since Stage 11d1 the final rule set of Stage 11 (game/rules.gd, its top comment;
## docs/step1-rules.md). Every rule is played by Rules.roll/settle/use/buy/pass_turn; the sim only chooses. In short:
## Purgatory when 70% or more of a roll's dice show 1 to 3 (no tithe); round 1 is roll and buy only; Feast 70 and the
## fed die leaves the game, and no die is bought on a Feast turn (Stage 11d1c: Rules.max_buy says 0); Voracious Bite
## steals 20 plus a fifth of the lead, at most 50; Tribute (Greed), a fifth rounded down to 10 since Stage 11d1c, is paid
## by the rules (r.tribute on a use or a settled roll, r.roll_tribute on a Whisper's settled roll); Charm (Lust) borrows a
## die for her next turn; a Whisper swap on a roll that would fall costs 50 (paid by the rules); Green-Eyed Glance copies
## one pip less; at 2 players Spark of Rage only on Wrath's own turn; Slow Drip on a roll under 150 (Stage 11d1d). Before
## Stage 11d1 these were o11= options here.
##
## The bots, the same for every Sin:
## - full: use every ability whenever allowed and worth it (see attack=), buy a die when it is worth it (the buy fix).
## - lean: as full, but a Tier 2 only with 100 points left after paying, and no buying past 5 dice of its own (a die
##   borrowed through Vengeful Strike, Cut a Deal or Charm does not count: Stage 11d1b; counting it stopped Wrath buying
##   while it held a struck die, Wrath 13% at 4 players; capall=1 brings the old count back).
## - plain: no abilities, buy as full (the dice race alone).
## Lust: Whisper of Desire names the player whose best swap (Rules.whisper_best, as the screen does) gains the most; on a
## roll that would fall the swap costs 50, so it is made only when it gains more than 50 (it lifts the roll out); on any
## other roll when it gains more than 0. Charm, in her Gambit Phase when she can pay (lean: keep 100): the player with the
## most points that the rules let her pick (not on 2 dice, not in Purgatory, not the same player twice running); it is
## not weighed (as 11b's allure_charm bot).
## Greed: Tribute is the rules' own; Cut a Deal is weighed as below with the targets choosing as in Ben's logs.
## A target of Vengeful Strike or Cut a Deal: see tchoice= (default logs).
## There is no talk and no deal-making unless deals= is given: the sim is the game with every player for themselves.
##
## Defaults: attack=weigh r27=1 lock=0 (how every Stage 11b row ran).
##
## Seat modes (modes=A,S,C; the sim only):
## - A: as built. The match ends at the end of a round in which a player out of Purgatory is on 1000 or more; the highest
##   such score wins; a tie for it is a draw, counted as "draws".
## - S: the rule before 0.25.0, emulated: the first to end a Fate Phase on 1000 or more, out of Purgatory, wins on the spot.
## - C: as A, but no one buys on their own turn in round 1; at its end the spare dice are sold last seat first (4, 3, 2,
##   1, then round again while any are left), one die a seat a pass, to each bot that would buy.
##
## Deals (deals=honest,opportunist,mixed; 4 players only): the smallest version in docs/deal-options.md, played by the
## sim around the unchanged rules. In their Gambit Phase an unbound bot that is not the leader offers a Pact to the
## non-leader with the most points who is free; any non-leader accepts. The promise: neither uses an ability on the other
## until the offerer's next turn. Perk 10 once each, none on 700 or more. Inside it, a trade when the supply is empty
## (a die for 1 round for 40). Betrayal: one die, caught on 1 or 2; caught, the ability does nothing and the betrayer pays
## the partner 50 plus the perks; else it lands twice. Whisper of Desire, Charm and Jealous Grasp never betray: a bound
## bot leaves its partner out. pacts=small,E<stake>,F<stake>: E, the leader may offer too and pays the stake; a betrayal
## lands once; F, as E with the Master's due 20. Habits: honest keeps every promise; opportunist breaks one when its
## partner is on 850 or more and level with or ahead of it.
##
## Attack bots (attack=all,weigh): all, every attack whenever allowed, aimed at the leader; weigh (default), an attack
## only when what it changes is worth more than it costs (_value): the damage counted in full on the strongest rival and
## at 0.4 on anyone else, plus what it gives the user, less its cost, plus 100 if it takes a player on 1000 or more, out
## of Purgatory, under 1000. Lean bots also keep 100 after paying. Spark of Rage on another player's turn is weighed the
## same way. Self abilities (Whisper, Glance, Hubris, Feast, Jealous Grasp's copies) and Charm are used as described.
## Attack rows (arows=A,B,C,D,D2):
## - A: as built. B: costs cut: Vengeful Strike 25, Lethargic Aura 10, Superiority 20, Voracious Bite 10, Cut a Deal 35.
## - C: damage up by half: Strike and Cut a Deal 75, Bite's base steal 30, Superiority 30, Spark of Rage's loss 15.
## - D: every attack free in the final round and for a player within 150 of the leader (not the leader itself): the sim
##   pays the cost back. D2: the same for Strike, Aura, Superiority and Bite only (the rule as built since 0.26.0, so D2
##   plays as A).
##
## r27=1 (default): the bots play the 0.27.0 rules (one ability a turn, Glance through the rules in Purgatory, Wrath's
## one ability its best of Spark and Strike, Gluttony's Feast weighed against a Bite). The rules enforce one ability a turn
## anyway; r27=0 leaves the old bot habits. lock=1 adds the 0.27.0 candidate lock at 1000 (never built): a player on 1000+
## at the end of their own turn, out of Purgatory, takes no more turns and no ability targets or changes them.
##
## Other options (the sim only; the game is unchanged), each a row against base:
## - deal=base,grow10,share10,share10_50,lend2late: Cut a Deal's payment 50 + 10 a round after the first; 10% of the
##   target's points, rounded to 10, at least 10; the larger of 50 and that 10%; the die lent for 2 turns from round 5 on.
## - tchoice=bot,cheap,logs: what a Cut a Deal target chooses. bot: points with 150 or more, else a die. cheap: the one
##   that costs it less, counting a die lent as 25 a turn. logs (default with the deal fix): pays 3 times in 5 when it can
##   do both (Ben's match logs).
## - hubris=base,half,half_few,scale: a failed Hubris scores half the roll (rounded down to 10) instead of 0 (half); the
##   same only while Pride rolls 3 dice or fewer (half_few); or the number to beat scaled by Pride's dice over the dice of
##   the roll it beats, rounded to 10 (scale).
## - late=base,strike_round,strike_lead,spark2: Vengeful Strike's loss 50 plus 10 a round after the first; 50 plus a
##   fifth of the target's lead over Wrath; Spark of Rage rerolls two of the target's dice showing 5 or 6 in the final round.
## - fixsets=none,whisper,grasp,glance,hubris,feast,deal,buy,all ("a+b" for two; default all): the Stage 10b3 bot fixes
##   (whisper: name whose die, the rules take the best swap; grasp: copy what is worth most, if worth more than its cost;
##   glance: in Purgatory through the rules; hubris: declare when worth more on average (the exact score odds of its dice
##   with the 70% fall); feast: Feast when worth more than the die it costs; deal: targets choose as in Ben's logs; buy:
##   buy a die only if it is likely to be rolled twice or more). Without a fix the older habit plays.
## - style=base,spark_own,hubris_always,logs: Wrath's Spark of Rage only on Wrath's own turn (at 2 players the rules say
##   so anyway); Pride declares Hubris on every turn it may; logs, both.
## - envy=base,glance_rest,glance_plus,grasp0: Glance not on two of Envy's turns running (cfg.glance_rest); the copied
##   die is an extra die (the sim adds a die for the roll); Jealous Grasp costs 0.
## - diag=1: under each row, a line per Sin: its points at the end and where they came from (rolls, its own abilities,
##   other players' abilities, Tribute, dice bought), falls, turns held, and its turns with a die to buy (Stage 11d1b).
## - o11=<items joined with "+">: trib_cap10, Tribute at most 10 a payment (one a turn); feast_supply, a Feast also
##   takes a die out of the supply if one is left (Stage 11d1b); whisper_nofall, no
##   Whisper on a roll that would fall; glance_rest, as envy=glance_rest; glance_cost20, Glance costs 20 (in Purgatory
##   too). Sloth (Stage 11d1c, the rules' numbers in the row's config): drip_g50 and drip_g60, Slow Drip gains 50 or 60
##   (40); aura_c20, Lethargic Aura costs 20
##   (30); aura_g20 and aura_g30, it gains 20 or 30 (10). Two players
##   only: w2_rest, Spark of Rage not in two rounds running; w2_behind, Spark of Rage only on a player with more points
##   than Wrath; diagnostics w2_nospark, w2_nostrike (no Spark, no Strike at 2 players). Stage 11d1d, the rules' numbers
##   in the row's config: at 2 players only, w2_strike1, a die lent to Vengeful Strike for 1 turn (2 as built); at every
##   table size, Greed: deal_c40, Cut a Deal costs 40 (30 as built).
## - lineups=1 (Stage 12a): no random deal. Every set of n Sins (21 pairs at 2 players, 35 trios at 3, 35 at 4) plays
##   matches= matches each, in every seating order alike (n! orders: 2, 6 or 24; matches must divide by n!). Every
##   order, not only rotations: rotating keeps each Sin's neighbors, and the seat before Pride sets what her Hubris must
##   beat (rotations alone put Pride at 20.8% at 4 players against 24% dealt at random).
##   Under the row, a LINEUP line per set: each Sin's wins, draws, wins by seat, each ability's uses and points to the user,
##   and three exact counterfactuals: charm_die, what Charm's borrowed die added to Lust's scored roll (the roll's score
##   less its average with one die taken out, the 70% fall counted); charm_owner, what the lender's roll lost while the die
##   was out (the roll's average with one more die, each face 1 to 6, less its score); glance_net, what Glance's copied
##   face added over the die it replaced (the roll's score less its average with that die rolled instead). Rolls out of
##   Purgatory only; an escape roll is not counted.
## - hero=full|lean (Stage 12a): one seat a match (seat m mod n, so each seat as often) plays this bot and the others pass=;
##   a "hero" line gives that seat's win rate against fair. A proxy for one player who plays unlike the rest.
## Removed in Stage 11d1 (the rules now do them, or what they changed is gone): o11's p60/p70 and the tithe rows,
## trib_*, bite_lead/bite_cap*/bite_free40/bite_steal40, feast_gone*, glance_m1, w2_own, whisper_fall50, allure_*;
## allure=, vig=, purg=, whisper_rest= (Whisper rests in the rules since 0.26.0). Removed in Stage 11d1c (the rules do
## them): o11's trib_down and feast_nobuy. Removed in Stage 11d1d: drip_u140 and drip_u150 (Slow Drip is under 150 in the
## rules now, Ben's card "Slow Drip under 150 (Rec.)"). Removed in Stage 11d2 (Ben's card "Build the recommended row
## (Rec.)"): w2_loss0 and trib_part6 (at 2 players a Spark reroll on 1 to 3 costs nothing, Rules.spark_loss, and Tribute is
## a sixth, in the rules now).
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
var attack_mode := "weigh"  # all: every attack whenever allowed; weigh: only when worth it (_value)
var arow := "A"           # attack rows: A as built, B cheaper, C harder, D free late (see the top of the file)
var by_round := {}        # this match: round -> [attacks used, abilities used]
var r27 := true           # the 0.27.0 bot habits (see the top of the file)
var deal_opt := "base"    # base, grow10, share10, share10_50, lend2late
var tchoice := ""         # bot, cheap, logs; "": logs with the deal fix, else bot
var fix := {}             # the bot fixes on in this row (see the top of the file)
const FIXES := ["whisper", "grasp", "glance", "hubris", "feast", "deal", "buy"]
const LOG_PAY := 0.6      # a Cut a Deal target that can pay or lend pays this often (Ben's logs: 3 of 5)
var spark_mode := "out"   # out, own (style=)
var hubris_bot := "ev"    # ev, always (style=)
var style := "base"       # base, spark_own, hubris_always, logs
var fix_name := "all"     # this row's fixsets item
var dists := {}           # dice -> {score: chance} for one roll (the hubris fix), this row
var deal_pay0 := 50       # this row's Cut a Deal payment and lend before deal_opt
var deal_rounds0 := 1
var hubris_opt := "base"  # base, half, half_few, scale
var late_opt := "base"    # base, strike_round, strike_lead, spark2
var envy_opt := "base"    # base (no rest), glance_rest, glance_plus, grasp0
var plus_die := false     # glance_plus: a die was added for this roll
var o11 := "base"         # this row's o11 items (see the top of the file), joined with "+"
var o11s: Array = ["base"] # o11 split at "+"
var spark_last := {}      # w2_rest, this match: Wrath's seat -> the round of its last Spark of Rage
var strike_loss0 := 50    # this row's Vengeful Strike loss before late_opt
var late_uses := {}       # this match: round -> {ability key -> uses} for Spark of Rage and Vengeful Strike
var lock := false         # lock=1: the 0.27.0 candidate lock at 1000 (never built)
var one_used := false     # r27: the turn player has used their one ability this turn
var locked := {}          # lock: this match's locked seats
var cap_all := false      # capall=1: the lean bots' 5-dice cap counts borrowed dice too (the habit before Stage 11d1b)
var diag := false         # diag=1: a line per Sin on where its points came from (see _diag_lines)
var sinstat := {}         # diag: Sin -> {seats, end, dice, own, taken, hits, trib, buys, falls, held, wins}
var lineups := false      # lineups=1: every set of n Sins, seats rotated (Stage 12a; see the top of the file)
var lx := {}              # lineups: this set's counterfactuals, name -> [count, points]
var hero := ""            # hero=: the bot one seat a match plays (Stage 12a; see the top of the file)
var hero_seat := -1       # this match's hero seat (-1: none)
const ATTACKS := ["spark", "strike", "deal", "bite", "aura", "charm"]   # the abilities aimed at another player
const O11_ITEMS := ["base", "trib_cap10", "feast_supply", "whisper_nofall", "glance_rest", "glance_cost20", "w2_rest", "w2_behind", "w2_nospark", "w2_nostrike",
	"drip_g50", "drip_g60", "aura_c20", "aura_g20", "aura_g30",
	"w2_strike1", "deal_c40"]
## The Sloth o11 items (Stage 11d1c): each sets one of the rules' numbers for the row.
const SLOTH_ITEMS := {"drip_g50": ["drip_gain", 50], "drip_g60": ["drip_gain", 60],
	"aura_c20": ["aura_cost", 20], "aura_g20": ["aura_gain", 20], "aura_g30": ["aura_gain", 30],
	"deal_c40": ["deal_cost", 40]}   # Greed (Stage 11d1d), at every table size too
## The two-player Wrath o11 items (Stage 11d1d): each sets one of the rules' numbers for the row at 2 players only.
const W2_ITEMS := {"w2_strike1": ["strike_rounds", 1]}


func _initialize() -> void:
	var matches := 4000
	var seed_value := 1
	var tables := [2, 3, 4]
	var passes := ["full", "lean", "plain"]
	var modes := ["A"]
	var name := "table"   # out=<name>: the report goes to build/sim_step1/<name>_<seed>.txt
	var deal_list := ["none"]
	var pact_list := ["small"]
	var deal_list2 := ["base"]
	var tchoice_list := [""]
	var fix_list := ["all"]
	var spark_list := ["base"]
	var hubris_list := ["base"]
	var late_list := ["base"]
	var envy_list := ["base"]
	var o11_list := ["base"]
	var arow_list := ["A"]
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
			"r27": r27 = kv[1] == "1"
			"lock": lock = kv[1] == "1"
			"deal": deal_list2 = Array(kv[1].split(","))
			"tchoice": tchoice_list = Array(kv[1].split(","))
			"fixsets": fix_list = Array(kv[1].split(","))
			"style": spark_list = Array(kv[1].split(","))
			"hubris": hubris_list = Array(kv[1].split(","))
			"late": late_list = Array(kv[1].split(","))
			"envy": envy_list = Array(kv[1].split(","))
			"o11": o11_list = Array(kv[1].split(","))
			"diag": diag = kv[1] == "1"
			"capall": cap_all = kv[1] == "1"
			"lineups": lineups = kv[1] == "1"
			"hero": hero = kv[1]
			"allure", "vig", "purg", "whisper_rest":
				push_error("table_sim: option %s was removed in Stage 11d1 (see the top of the file)" % kv[0])
				quit(1)
				return
			_:
				if Config.DEFAULTS.has(kv[0]):
					over[kv[0]] = int(kv[1])
				else:
					push_error("table_sim: unknown option " + kv[0])
					quit(1)
					return
	for ov in o11_list:
		for item in ov.split("+"):
			if not O11_ITEMS.has(item):
				push_error("table_sim: unknown or removed o11 item " + item)
				quit(1)
				return
	var out := PackedStringArray()
	out.append("Step 1 sim (rules of Stage 11d1d), %d matches a row, seed %d%s" % [matches, seed_value, ("" if over.is_empty() else ", " + str(over))])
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
							for dlo in deal_list2:
								for tc in tchoice_list:
									for ho in hubris_list:
										for lo in late_list:
											deal_opt = dlo
											tchoice = tc
											hubris_opt = ho
											late_opt = lo
											for fx in fix_list:
												for sm in spark_list:
													for eo in envy_list:
														envy_opt = eo
														var o3: Dictionary = o.duplicate()
														if eo == "grasp0":
															o3["grasp_cost"] = 0
														elif eo == "glance_rest":
															o3["glance_rest"] = true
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
															var o4: Dictionary = o3.duplicate()
															if _o("glance_rest"):
																o4["glance_rest"] = true
															for item in SLOTH_ITEMS:
																if _o(item):
																	o4[SLOTH_ITEMS[item][0]] = SLOTH_ITEMS[item][1]
															for item in W2_ITEMS:
																if n == 2 and _o(item):
																	o4[W2_ITEMS[item][0]] = W2_ITEMS[item][1]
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
	var purg_visits := 0      # times a player went into Purgatory (every one a fall: there is no tithe)
	var no_purg := 0          # matches with no visit at all
	policy = ps
	gains = {}
	sinstat = {}
	dists = {}
	rng.seed = seed_value * 1000 + n
	var cfg_over := over.duplicate()
	cfg_over["seats"] = n
	var cfg := Config.merged(cfg_over)
	deal_pay0 = int(cfg.deal_pay)
	deal_rounds0 = int(cfg.deal_rounds)
	strike_loss0 = int(cfg.strike_loss)
	var late_third := [0, 0, 0, 0]   # Spark of Rage and Vengeful Strike uses in each match's last third, and their points (the targets')
	var wrath_matches := 0
	var greed_matches := 0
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
	var timeouts := 0
	var hero_wins := 0
	var sets: Array = _sets(Config.SINS, n) if lineups else [[]]
	var orders: Array = _orders(n)
	if lineups and matches % orders.size() != 0:
		push_error("table_sim: lineups=1 needs matches divisible by %d (the seating orders)" % orders.size())
		quit(1)
	var per_set := matches
	if lineups:
		matches = per_set * sets.size()
	var lrows := PackedStringArray()   # lineups: a LINEUP line per set
	var lw := {}                       # lineups: this set's wins by Sin
	var lseat := []                    # ... by seat
	var ldraws := 0
	var lgains := {}                   # gains when this set began
	for m in matches:
		var set_i: int = m / per_set
		var sins_now: Array = []
		if lineups:
			if m % per_set == 0:
				lw = {}
				lseat = []
				lseat.resize(n)
				lseat.fill(0)
				ldraws = 0
				lx = {}
				lgains = gains.duplicate(true)
			var order: Array = orders[(m % per_set) % orders.size()]
			for i in n:
				sins_now.append(sets[set_i][order[i]])
		var s = Rules.new_match(cfg, rng, sins_now)
		hero_seat = m % n if hero != "" else -1
		s.cfg = cfg.duplicate()   # deal_opt and late_opt set this match's numbers on it (_deal_cfg, _strike_cfg)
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
			var r: Dictionary = Rules.roll(s)
			if s.phase == Rules.SWAP:
				r = _whisper(s)
				if r.is_empty():
					r = Rules.settle(s)
			if plus_die:
				p.dice -= 1   # glance_plus: the added die was for this roll only
				plus_die = false
			_hubris_opt(s, r)
			_credit_roll(s, r)
			if lineups:
				_counterfactuals(s, r, was_in)
			rolls += 1
			if p.purgatory:
				purg += 1
			# Purgatory runs: the entry turn and each failed escape are missed turns
			if diag and p.purgatory:
				_ss(p.sin).held += 1
				if not was_in:
					_ss(p.sin).falls += 1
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
			var cap := 5 if _pol(s.turn) == "lean" else 99
			if diag and s.supply > 0 and _dice_own(p) < cap and p.bought == 0 and not p.purgatory:
				var why := "poor" if p.points < int(s.cfg.die_cost) else ("unworth" if not _buy_worth(s) else "buys")
				_ss(p.sin)["b_" + why] = _ss(p.sin).get("b_" + why, 0) + 1
				_ss(p.sin)["pts_at_buy"] = _ss(p.sin).get("pts_at_buy", 0) + p.points
			if Rules.max_buy(s) > 0 and _dice_own(p) < cap and not (reverse and s.round_number == 1) and _buy_worth(s):   # no buy on a Feast turn: Rules.max_buy (Stage 11d1c)
				Rules.buy(s, 1)   # a die bought pays no Tribute
				bought += 1
				if diag:
					_ss(p.sin).buys += 1
			if s.supply == 0 and out_at == 0:
				out_at = s.round_number
			var f1 := _final_watch(s, fseat, fknocked)
			fseat = f1[0]
			if f1[2]:
				finals += 1
			if f1[1] and not fknocked:
				knocked += 1
			fknocked = f1[1]
			if lock and p.points >= int(s.cfg.win) and not p.purgatory:
				locked[s.turn] = true
			var last_seat: bool = s.turn == n - 1
			Rules.pass_turn(s)
			if last_seat and s.winner < 0:
				fseat = -1
				fknocked = false
			if s.phase == Rules.OVER:
				ties += 1 if not s.draw.is_empty() else 0   # a tie for the win is a draw (s.draw)
				break
			if reverse and s.turn == 0 and s.round_number == 2:
				bought += _reverse_buy(s, cap)
			if s.turn == 0 and s.round_number == 5 and leader_r4 < 0:
				leader_r4 = _leader(s, -1)
		if s.phase != Rules.OVER:
			timeouts += 1
		for k in ep:
			long_here = _close_ep(purg_eps, ep[k]) or long_here
		no_purg += 1 if visits_here == 0 else 0
		long_purg += 1 if long_here else 0
		var rr: int = s.round_number
		var third: int = maxi(1, rr / 3)
		third_turns += third * n
		if diag:
			for i in n:
				var st: Dictionary = _ss(s.seats[i].sin)
				st.seats += 1
				st.end += s.seats[i].points
				st.dice += s.seats[i].dice
				st.wins += 1 if i == s.winner else 0
		for q in s.seats:
			if q.sin == "wrath":
				wrath_matches += 1
			if q.sin == "greed":
				greed_matches += 1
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
		if lineups:
			if s.winner >= 0:
				lw[s.seats[s.winner].sin] = lw.get(s.seats[s.winner].sin, 0) + 1
				lseat[s.winner] += 1
			elif not s.draw.is_empty():
				ldraws += 1
			if m % per_set == per_set - 1:
				lrows.append(_lineup_line(sets[set_i], per_set, lw, lseat, ldraws, lgains))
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
		if s.winner == hero_seat:
			hero_wins += 1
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
	if timeouts > 0:
		push_error("table_sim: %d matches hit the 4000-turn limit" % timeouts)
	rounds.sort()
	if rounds.is_empty():
		rounds = [0]
	var fair := 100.0 / n
	var lines := PackedStringArray()
	lines.append("")
	lines.append("-- deal %s, target choice %s, hubris %s, late %s, fixes %s, style %s, envy %s, o11 %s, r27 %s, lock %s" % [deal_opt, _tchoice(), hubris_opt, late_opt, fix_name, style, envy_opt, o11, r27, lock])
	lines.append("== %d players, %s, attack %s, row %s, mode %s, deals %s, pacts %s: draws %d (%.2f%%); rounds avg %.1f (10%% %d, 90%% %d); Purgatory %.1f%% of rolls; dice bought %.1f a match; supply empty in %.0f%% of matches (round %.1f); leader after round 4 wins %.0f%%; winner ahead of second by %.0f" % [
		n, ps, attack_mode, arow, mode, deals, ("small" if pact_kind == "small" else "%s%d" % [pact_kind, stake]), ties, 100.0 * ties / matches, _avg(rounds), rounds[int(rounds.size() * 0.1)], rounds[int(rounds.size() * 0.9)], 100.0 * purg / rolls, float(bought) / matches,
		100.0 * supply_out / matches, float(supply_out_round) / maxi(1, supply_out), 100.0 * lead4_wins / maxi(1, lead4), float(margins) / matches])
	lines.append("   per player per round: attacks %.2f in the first third of a match, %.2f in the last third; all abilities %.2f and %.2f; final rounds begun %.2f a match, the leader knocked under 1000 in %.0f%% of them" % [
		float(use_first[0]) / maxi(1, third_turns), float(use_last[0]) / maxi(1, third_turns), float(use_first[1]) / maxi(1, third_turns), float(use_last[1]) / maxi(1, third_turns),
		float(finals) / matches, 100.0 * knocked / maxi(1, finals)])
	var pe := []
	for d in [2, 3, 4, 5]:
		var e: Array = purg_eps.get(d, [0, 0, 0])
		pe.append("%s dice: %d runs, %.2f turns missed a run (%.2f failed escapes)" % [str(d) + ("+" if d == 5 else ""), e[0], float(e[1]) / maxi(1, e[0]), float(e[2]) / maxi(1, e[0])])
	lines.append("   Purgatory by dice at entry: %s; a player missed 3 or more turns running in %.1f%% of matches" % ["; ".join(pe), 100.0 * long_purg / matches])
	lines.append("   Purgatory visits (falls) %.2f a match, matches with none %.1f%%; attacks in the last third %.2f a match" % [float(purg_visits) / matches, 100.0 * no_purg / matches, float(use_last[0]) / matches])
	lines.append("   Wrath in the last third of a match (per match with Wrath): Spark of Rage %.2f uses, Vengeful Strike %.2f uses; what they did to the targets' points %.0f and %.0f a match" % [
		float(late_third[0]) / maxi(1, wrath_matches), float(late_third[1]) / maxi(1, wrath_matches), float(late_third[2]) / maxi(1, wrath_matches), float(late_third[3]) / maxi(1, wrath_matches)])
	var trib: Array = gains.get("tribute", [0, 0, 0])
	lines.append("   Tribute to Greed (per match with Greed): %.2f payments, %.1f points" % [float(trib[0]) / maxi(1, greed_matches), float(trib[1]) / maxi(1, greed_matches)])
	var by_seat := []
	for i in n:
		by_seat.append("%d: %.1f%%" % [i + 1, 100.0 * seat_wins[i] / matches])
	lines.append("   wins by seat (fair %.1f%%): %s" % [fair, ", ".join(by_seat)])
	if hero != "":
		lines.append("   hero: one seat a match plays %s against %s: it won %.2f%% (fair %.1f%%)" % [hero, ps, 100.0 * hero_wins / matches, fair])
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
			g.append("%s %.2f/match (%+.0f to user, %+.0f to others, each use)" % [Sins.ability_name(k), float(gains[k][0]) / matches, float(gains[k][1]) / gains[k][0], -float(gains[k][2]) / gains[k][0]])
		lines.append("   ability uses: " + "; ".join(g))
		if diag:
			lines.append_array(_diag_lines(sins))
	lines.append_array(lrows)
	return lines


## lineups: every set of k Sins out of list, in list order.
func _sets(list: Array, k: int) -> Array:
	if k == 0:
		return [[]]
	var out := []
	for i in list.size() - k + 1:
		for rest in _sets(list.slice(i + 1), k - 1):
			out.append([list[i]] + rest)
	return out


## lineups: every order of the seats 0..n-1.
func _orders(n: int) -> Array:
	if n == 0:
		return [[]]
	var out := []
	for rest in _orders(n - 1):
		for i in n:
			var o: Array = rest.duplicate()
			o.insert(i, n - 1)
			out.append(o)
	return out


## lineups: one set's line. Each ability's uses and points to the user are this set's (gains less what they were when it began).
func _lineup_line(set: Array, per: int, lw: Dictionary, lseat: Array, ldraws: int, g0: Dictionary) -> String:
	var parts := []
	for sn in set:
		parts.append("%s %d" % [sn, lw.get(sn, 0)])
	var seats := []
	for c in lseat:
		seats.append(str(c))
	var ab := []
	for k in gains:
		var was: Array = g0.get(k, [0, 0, 0])
		var u: int = gains[k][0] - was[0]
		if u > 0:
			ab.append("%s %d %d %d" % [k, u, gains[k][1] - was[1], gains[k][2] - was[2]])
	var cf := []
	for k in lx:
		cf.append("%s %d %.1f" % [k, lx[k][0], lx[k][1]])
	return "LINEUP %s | matches %d | wins %s | draws %d | seats %s | abilities %s | cf %s" % ["+".join(set), per, ", ".join(parts), ldraws, " ".join(seats), ", ".join(ab), ", ".join(cf)]


## What a roll scores, by the rules (0 if it falls), on the faces given.
func _sc(cfg: Dictionary, faces: Array) -> int:
	return 0 if Rules.falls(cfg, faces) else Rules.score(cfg, faces)


func _lx(k: String, v: float) -> void:
	if not lx.has(k):
		lx[k] = [0, 0.0]
	lx[k][0] += 1
	lx[k][1] += v


## lineups: the counterfactuals of a settled roll (see the top of the file). Out of Purgatory only.
func _counterfactuals(s, r: Dictionary, was_in: bool) -> void:
	if r.is_empty() or was_in:
		return
	var cfg: Dictionary = s.cfg
	var me: int = s.turn
	var faces: Array = r.faces
	var now := _sc(cfg, faces)
	var n := faces.size()
	for l in s.loans:
		if not l.get("charm", false):
			continue
		if l.taker == me and l.rolled and n > 1:
			var t := 0.0
			for i in n:
				var f2: Array = faces.duplicate()
				f2.remove_at(i)
				t += _sc(cfg, f2)
			_lx("charm_die", now - t / n)
		elif l.owner == me:
			var t := 0.0
			for f in range(1, 7):
				t += _sc(cfg, faces + [f])
			_lx("charm_owner", t / 6.0 - now)
	if int(r.get("glance", 0)) > 0:
		var j: int = n - 1   # the copy is added last (Rules.roll)
		var t := 0.0
		for f in range(1, 7):
			var f2: Array = faces.duplicate()
			f2[j] = f
			t += _sc(cfg, f2)
		_lx("glance_net", now - t / 6.0)


## The dice a player counts against the lean bots' cap of 5: their own (Stage 11d1b; a borrowed die goes back, and
## counting it stopped Wrath buying while it held a die taken by Vengeful Strike); capall=1 counts every die it holds.
func _dice_own(p) -> int:
	return p.dice if cap_all else p.dice - p.held


## diag: this row's Sin, its points at the end and where they came from, a match each (per seat dealt that Sin).
func _ss(sn: String) -> Dictionary:
	if not sinstat.has(sn):
		sinstat[sn] = {"seats": 0, "end": 0, "dice": 0, "own": 0, "taken": 0, "hits": 0, "trib": 0, "buys": 0, "falls": 0, "held": 0, "wins": 0}
	return sinstat[sn]


## diag: own = the points its own abilities' uses moved on its score (costs, steals, Feast, a Whisper's swap; not Hubris,
## Glance or Slow Drip, which are part of the roll); taken = what other players' abilities did to it (hits: how many took
## points); rolls = the rest (every roll's score, Hubris, Glance and Slow Drip included), after the dice it bought (50 each).
func _diag_lines(order: Array) -> PackedStringArray:
	var out := PackedStringArray()
	out.append("   diag, a match each (end points = rolls + own abilities + taken + Tribute - 50 x dice bought):")
	for sn in order:
		if not sinstat.has(sn):
			continue
		var st: Dictionary = sinstat[sn]
		var k := float(maxi(1, st.seats))
		var rolls: float = st.end - st.own - st.taken - st.trib + 50 * st.buys
		out.append("     %-8s end %4.0f  rolls %4.0f  own %+4.0f  taken %+4.0f (%.2f hits)  Tribute %+3.0f  bought %.2f  dice at end %.2f  falls %.2f  turns held %.2f" % [
			sn.capitalize(), st.end / k, rolls / k, st.own / k, st.taken / k, st.hits / k, st.trib / k, st.buys / k, st.dice / k, st.falls / k, st.held / k])
		var chances: int = st.get("b_poor", 0) + st.get("b_unworth", 0) + st.get("b_buys", 0)
		out.append("              turns with a die to buy and room for it: %.2f a match; too poor %.2f, not worth it %.2f, would buy %.2f; points then %.0f" % [
			chances / k, st.get("b_poor", 0) / k, st.get("b_unworth", 0) / k, st.get("b_buys", 0) / k, float(st.get("pts_at_buy", 0)) / maxi(1, chances)])
	return out


## C: the spare dice sold at the end of round 1, last seat first, one a seat a pass, while any are left.
func _reverse_buy(s, cap: int) -> int:
	var n: int = s.seats.size()
	var sold := 0
	var more := true
	while more and s.supply > 0:
		more = false
		for i in range(n - 1, -1, -1):
			var q = s.seats[i]
			if s.supply > 0 and q.points >= int(s.cfg.die_cost) and _dice_own(q) < cap and not q.purgatory:
				Rules.add_points(s, i, -int(s.cfg.die_cost))
				q.dice += 1
				s.supply -= 1
				sold += 1
				more = true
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


## Others, the one with the most points first; a bound partner and a locked seat left out (see _betray for breaking the seal).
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


## Tribute the rules paid Greed ({seat, gain} or {}), counted under "tribute"; gained is the gross gain it was paid on.
## The o11 Tribute option takes back what the rule tried would not have paid (t.gain is set to what Greed keeps):
## trib_cap10, at most 10 a payment (a turn). (trib_down is the rule since Stage 11d1c.)
func _count_tribute(s, t, _gained: int) -> void:
	if t is Dictionary and not t.is_empty():
		var keep: int = int(t.gain)
		if _o("trib_cap10"):
			keep = mini(keep, 10)
		if keep != int(t.gain):
			Rules.add_points(s, int(t.seat), keep - int(t.gain))
			t["gain"] = keep
		if keep == 0:
			return   # nothing paid: not a payment
		_count("tribute", int(t.gain), 0)
		_ss("greed").trib += int(t.gain)


## What the abilities that act inside a roll added to it (Hubris, Green-Eyed Glance, Slow Drip), and the Tribute the
## settled roll paid. r is Rules.roll's or Rules.settle's result, or a Whisper's Rules.use result (its own tribute was
## counted in _try; the settled roll's is r.roll_tribute).
func _credit_roll(s, r: Dictionary) -> void:
	if r.is_empty():
		return
	var cfg: Dictionary = s.cfg
	if r.get("hubris", "") == "won":
		_count("hubris", r.scored - Rules.score(cfg, r.faces), 0)
	elif r.get("hubris", "") == "lost":
		_count("hubris", -Rules.score(cfg, r.faces) + int(r.get("half", 0)), 0)
	if r.get("glance", 0) > 0:
		_count("glance", 0 if r.purgatory else Rules.face_score(cfg, r.glance), 0)
	if r.get("drip", false):
		_count("drip", int(cfg.drip_gain), 0)
	var gained := 0   # as Rules.roll works out a roll's Tribute
	if r.get("hubris", "") == "won":
		gained += r.scored - Rules.score(cfg, r.faces)
	if r.get("drip", false):
		gained += int(cfg.drip_gain)
	if r.get("glance", 0) > 0 and not r.purgatory:
		gained += Rules.face_score(cfg, r.glance)
	_count_tribute(s, r.roll_tribute if r.has("roll_tribute") else r.get("tribute", {}), gained)


## Use an ability and count what it did to the user's and the others' points (Tribute counted on its own).
func _try(s, key: String, a: Dictionary) -> bool:
	var by: int = a.get("by", s.turn)
	if r27 and by == s.turn and one_used:
		return false
	if locked.has(int(a.get("target", -1))):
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
	var r: Dictionary = Rules.use(s, key, a)
	last_use = r
	if r.is_empty():
		return false
	if key == "spark" and late_opt == "spark2" and Rules.final_leader(s) >= 0:
		# late=spark2: in the final round a second die of the target's showing 5 or 6 is rerolled too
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
				Rules.add_points(s, t2, -Rules.spark_loss(s.cfg))
	if key == "glance" and _o("glance_cost20"):
		Rules.add_points(s, by, -20)
		_count("glance_cost20", -20, 0)
	if key == "spark":
		spark_last[by] = s.round_number
	if key == "charm":
		s.loans[-1]["charm"] = true   # lineups: Charm's loan, for the counterfactuals
	if by == s.turn:
		one_used = true
	if not by_round.has(s.round_number):
		by_round[s.round_number] = [0, 0]
	by_round[s.round_number][1] += 1
	if ATTACKS.has(key):
		by_round[s.round_number][0] += 1
	if key == "hubris" or key == "glance":
		return true   # counted when the roll is scored (_credit_roll)
	var trib: Dictionary = r.get("tribute", {})
	_count_tribute(s, trib, int(r.get("gross", 0)))
	if key == "feast" and _o("feast_supply") and s.supply > 0:
		s.supply -= 1   # feast_supply: a Feast also takes a die out of the supply, if any is left
		s.gone += 1
	var mine := 0
	var theirs := 0
	for i in s.seats.size():
		if i == by:
			mine += s.seats[i].points - before[i]
		else:
			theirs += before[i] - s.seats[i].points
	if not trib.is_empty():
		theirs += int(trib.gain)   # Greed's Tribute came from nowhere: not part of what the use did to the others
	if key == "whisper":
		# the swap's share of the roll it settled (the score less what the unswapped roll would have scored), less the 50
		# the rules charged on a roll that would fall; the settled roll's Tribute is counted in _credit_roll
		var plain: Array = r.faces.duplicate()
		plain[a.mine] = r.gave
		mine = r.scored - (0 if Rules.falls(s.cfg, plain) else Rules.score(s.cfg, plain)) - int(r.get("paid", 0))
		var rt: Dictionary = r.get("roll_tribute", {})
		if not rt.is_empty():
			theirs += int(rt.gain)
	_count(key, mine, theirs)
	if diag:
		var tg: int = trib.get("seat", -1)
		for i in s.seats.size():
			var d: int = s.seats[i].points - before[i]
			if i == tg:
				d -= int(trib.gain)   # counted as Tribute
			var rtd: Dictionary = r.get("roll_tribute", {})
			if not rtd.is_empty() and i == int(rtd.seat):
				d -= int(rtd.gain)    # a Whisper's settled roll: its Tribute is counted in _credit_roll
			if i == by:
				_ss(s.seats[i].sin).own += mine if key == "whisper" else d   # a Whisper's use settles the roll: only the swap's share
			elif d != 0:
				_ss(s.seats[i].sin).taken += d
				if d < 0:
					_ss(s.seats[i].sin).hits += 1
	if key == "spark" or key == "strike":
		if not late_uses.has(s.round_number):
			late_uses[s.round_number] = {}
		var lu: Dictionary = late_uses[s.round_number]
		lu[key] = lu.get(key, 0) + 1
		lu[key + "_pts"] = lu.get(key + "_pts", 0) - theirs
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
		_try(s, "glance", {})   # through the rules (glance_pick takes a low die; its rest is checked there)
	elif p.sin == "envy" and r27 and p.purgatory:
		# without the glance fix: the sim sets the copy itself in Purgatory (the habit before Stage 10b3)
		if Rules.awake(s) and (not s.cfg.get("glance_rest", false) or s.turn_count - int(p.last_used.get("glance", -99)) > s.seats.size()):
			for i in _others(s, me):
				for f in s.seats[i].last_roll:
					if f <= int(s.cfg.low_max) and p.glance == 0:
						p.glance = f
						p.last_used["glance"] = s.turn_count
						one_used = true
	elif p.sin == "envy":
		# Glance when another player shows a 5 or 6 (the rules copy the highest die, one pip less)
		var best := 0
		for i in _others(s, me):
			for f in s.seats[i].last_roll:
				best = maxi(best, f)
		if best >= 5:
			_try(s, "glance", {})
	if p.sin == "envy" and envy_opt == "glance_plus" and p.glance > 0:
		p.dice += 1   # the copy is an extra die (Rules.roll rolls dice - 1 and adds the copy)
		plus_die = true


## Lust's swap before scoring. The settled roll (the Whisper's Rules.use result), or {} if she makes none.
func _whisper(s) -> Dictionary:
	var me: int = s.turn
	var mine: Array = s.seats[me].last_roll
	var falls: bool = Rules.falls(s.cfg, mine)
	if falls and _o("whisper_nofall"):
		return {}
	if fix.get("whisper", false):
		# Lust names whose die; the rules take the best swap with that player (Rules.whisper_best). On a roll that would
		# fall the swap costs cfg.whisper_save_cost (the rules charge it), so it must gain more than that.
		var cost: int = int(s.cfg.whisper_save_cost) if Rules.whisper_costs(s, me) else 0
		var bt := -1
		var bw := []
		var bg := cost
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
			return last_use
		return {}
	# without the whisper fix (the habit before Stage 10b3): any pair, by the faces' difference
	var pairs: Array = Rules.whisper_pairs(s, me).filter(func(pr): return not (pact.has(me) and pact[me].partner == pr[1]) and not locked.has(pr[1]))
	pairs.sort_custom(func(x, y): return s.seats[x[1]].last_roll[x[2]] - mine[x[0]] > s.seats[y[1]].last_roll[y[2]] - mine[y[0]])
	for pr in pairs:
		if _try(s, "whisper", {"mine": pr[0], "target": pr[1], "theirs": pr[2]}):
			return last_use
	return {}


## Wrath, out of turn: Spark of Rage on the player who just rolled, if they lead or rolled a 6 (the rules refuse it at
## 2 players and in round 1).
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
			# as Ben's players chose (both match logs: 3 paid, 2 lent)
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
	return _pol(s.turn) != "lean" or s.seats[s.turn].points - cost >= 100


## The bot this seat plays: hero= for this match's hero seat, else pass=.
func _pol(seat: int) -> String:
	return hero if seat == hero_seat else policy


## The attack is free: as built (Rules.free_attack); D: every attack in the final round or for a player within 150 of
## the leader (not the leader); D2: the same for Strike, Aura, Superiority and Bite only.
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
	var free: bool = cost > 0 and (arow == "D" or arow == "D2") and _free(s, me, key) and not Rules.free_attack(s, me, key)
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
			dmg = f * 10 - 25 + 0.5 * Rules.spark_loss(cfg)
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
			dmg = Rules.bite_steal_for(s, me, t)   # 20 plus a fifth of t's lead over me, at most 50
			gain = dmg
		"aura":
			dmg = 14.0   # one die rolled twice, the lower kept: about 14 points off the next roll
			gain = int(cfg.aura_gain)
	var cost: int = 0 if (Sins.tier(key) == 1 or _free(s, me, key)) else Sins.cost(cfg, key)
	var v := w * dmg + gain - cost
	if not tp.purgatory and tp.points >= int(cfg.win) and tp.points - dmg < int(cfg.win):
		v += 100.0
	if tp.sin == "pride" and tp.armed:
		v -= int(cfg.superiority_loss)
	return v


## Lust's Charm (not weighed, as 11b's allure_charm bot): the player with the most points the rules let her pick (not on
## 2 dice, not in Purgatory, not the same player twice running), when she can pay (lean: keep 100).
func _charm(s, me: int) -> void:
	if not _can_spend(s, "charm"):
		return
	for t in _others(s, me):
		if Rules.block(s, "charm", {"target": t}) == "":
			_attack(s, me, "charm", {"target": t})
			return


## Weighing bots: each attack the turn player has, on the target where it is worth most, if it is worth more than 0.
func _weigh_turn(s, me: int) -> void:
	var p = s.seats[me]
	var keys := {"wrath": ["spark", "strike"], "greed": ["deal"], "gluttony": ["bite"], "sloth": ["aura"]}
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
	if p.sin == "lust":
		_charm(s, me)
	for key in keys.get(p.sin, []):
		if key != "spark" and not _can_spend(s, key):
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
				pass   # weighed at the targets' mix below; the target chooses only when the Deal is made
			elif key == "strike" or key == "deal":
				choice = _choice(s, t, key)
				a["choice"] = choice
			var v := _value(s, me, t, key, choice)
			if key == "deal" and _tchoice() == "logs":
				v = _deal_mix(s, me, t)
			if v > best_v and Rules.block(s, key, a) == "" and _o11_allows(s, key, me, t):
				best = t
				best_v = v
				best_a = a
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
				key = "strike" if p.points >= Sins.cost(s.cfg, "strike") else "spark"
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
		# the feast fix: only when Feast is worth more than the die it costs, and more than a Bite now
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
			_charm(s, me)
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
			Rules.add_points(s, me, -Rules.add_points(s, t, -int(last_use.get("stolen", 0))))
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
						Rules.add_points(s, t, -Rules.spark_loss(s.cfg))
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


## This match's Cut a Deal payment and lend for a Deal on seat t now (deal_opt), set on s.cfg.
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


## This match's Vengeful Strike loss for me striking seat t now (late_opt), set on s.cfg.
func _strike_cfg(s, me: int, t: int) -> void:
	var loss := strike_loss0
	match late_opt:
		"strike_round": loss = strike_loss0 + 10 * (s.round_number - 1)
		"strike_lead": loss = strike_loss0 + int(round(maxi(0, s.seats[t].points - s.seats[me].points) * 0.2 / 10.0)) * 10
	s.cfg["strike_loss"] = loss


## hubris=scale: the number to beat scaled by Pride's dice over the dice of the roll it beats.
func _hubris_bar(s) -> int:
	var bar: int = Rules.hubris_target(s)
	if hubris_opt != "scale":
		return bar
	var prev = s.seats[(s.turn + s.seats.size() - 1) % s.seats.size()]
	var pn: int = prev.last_roll.size()
	if pn == 0:
		return bar
	return int(round(bar * float(s.seats[s.turn].dice) / pn / 10.0)) * 10


## hubris_opt: a declared Hubris settled again by the option (half the roll on a loss, or the scaled number to beat).
## Changes the seat's points, last_score, last_mult and r. (Tribute on a won Hubris is the rules' as settled.)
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


# ---- the bot fixes' helpers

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
## roll as it is; a roll that falls (Rules.falls) scores nothing.
func _swap_gain(s, mine: Array, i: int, got: int) -> int:
	var before: int = 0 if Rules.falls(s.cfg, mine) else Rules.score(s.cfg, mine)
	var after_roll: Array = mine.duplicate()
	after_roll[i] = got
	var after: int = 0 if Rules.falls(s.cfg, after_roll) else Rules.score(s.cfg, after_roll)
	return after - before


## One roll of n dice: {score: chance}. A 1-3 scores 0 (chance 1/2), a 4, 5 or 6 its 40, 50 or 60 (1/6 each); a roll
## that falls by the rules (cfg.fall_pct of its dice on 1 to 3) scores 0. Cached per row (dists is reset in _row).
func _dist(cfg: Dictionary, n: int) -> Dictionary:
	if dists.has(n):
		return dists[n]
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
	var d := _dist(s.cfg, n)
	for sc in d:
		ev_no += sc * d[sc]
		if sc > bar:
			ev_yes += (sc * int(s.cfg.hubris_win_pct) / 100 + add) * d[sc]
		elif half:
			ev_yes += (sc / 2 / 10 * 10) * d[sc]
	return ev_yes > ev_no


## What a Feast by this seat now is worth, against the die it costs (the feast fix). The fed die leaves the game (Stage
## 11d1) and no die is bought on a Feast turn (Stage 11d1c), so the Feast costs the die for every turn left: the points
## the leader still needs at the leader's pace so far (none in the final round). The bots Feast before they buy, so a
## Feast also costs this turn's buy; that is not counted (11d1b's feast_nobuy row did not count it either).
func _feast_value(s, _me: int) -> float:
	return float(s.cfg.feast_gain) - 25.0 * _turns_left(s)   # a die scores about 25 a roll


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


# ---- o11 options (see the top of the file)

## Is this o11 item on in this row (o11 may join several with "+")?
func _o(item: String) -> bool:
	return o11s.has(item)


## The two-player Wrath options and diagnostics (w2_*; see the top of the file): may this use of Spark of Rage or
## Vengeful Strike by seat by on seat t (-1: none yet) go ahead? Always true at 3 and 4 players and for other abilities.
func _o11_allows(s, key: String, by: int, t: int) -> bool:
	if s.seats.size() != 2 or (key != "spark" and key != "strike"):
		return true
	if key == "strike":
		return not _o("w2_nostrike")
	if _o("w2_nospark"):
		return false
	if _o("w2_rest") and s.round_number - int(spark_last.get(by, -99)) < 2:
		return false
	if _o("w2_behind") and t >= 0 and s.seats[t].points <= s.seats[by].points:
		return false
	return true

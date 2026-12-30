## Every number in the step 1 game (the rules: docs/step1-rules.md). Override any key with merged({key: value}).
extends RefCounted

const SINS := ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]

const DEFAULTS := {
	"seats": 4,          # players, passing one phone
	"spare_dice": 6,     # dice in the shared supply at the start, at any table size (Ben, 2026-11-25: a seven-player table with the 27-dice box has 6 spare; at 15 spare no one ran short and no one made a deal)
	"start_dice": 3,     # dice each player starts with
	"min_dice": 2,       # no one ever drops below this
	"low_max": 3,        # faces 1..low_max score nothing; every higher face scores face x face_points
	"face_points": 10,   # a 4, 5 or 6 scores 40, 50 or 60
	"fall_pct": 70,      # Ben's card "70%, drop the tithe (Rec.)", 2026-12-10, in Stage 11d1: a roll falls into Purgatory when at least this percent of its dice show 1..low_max (3 dice: all 3; 4: 3; 5: 4; 6: 5). It was every die. Not on an escape roll
	"escape_lows": 1,    # Ben, 2026-11-29, in 0.26.0: one (it was two). dice showing 1..low_max that free you from Purgatory
	"die_cost": 50,      # Ben, 2026-11-29, in 0.29.0: 50 (it was 20; docs/ability-audit.md: a 20-point die paid for itself in one roll). points for one die from the supply
	"buys_a_turn": 1,    # dice a player can buy in one turn (Ben, 2026-11-25)
	"win": 1000,         # the match ends at the end of a round in which a player out of Purgatory is on this or more; the highest such score wins (Ben, 2026-11-28, in 0.25.0); a tie for it is a draw (Ben, 2026-12-07, Stage 10b; it went to the later seat before). Ben, 2026-11-25: a starting value under test; the rulebook says 3000
	# Danse Macabre (Ben's cards, 2026-12-29: "At 700 (Recommended)", "at least 2 turns each", "Stays on to the end
	# (Recommended)", "All of Danse Macabre (Recommended)", "A die or points"): Rules.danse_check, danse_rounds_left, pay_toll
	"danse_at": 700,          # it starts when a player out of Purgatory reaches this
	"danse_turns": 2,         # the match cannot end before every player has had this many turns in it
	"fall_loss": 50,          # a new fall into Purgatory in it costs one die for good, or this many points: the player picks
	# Abilities (the Sin cards as written in docs/step1-rules.md; the words are in game/sins.gd)
	"abilities_round": 2,     # Ben's card "Abilities open from round 2 (Rec.)", 2026-12-10, and 11c's "both abilities open in round 2", in Stage 11d1: round 1 is roll and buy only; both of a Sin's abilities, the always-on ones included, work from this round. (Until then the second opened at 350 points.)
	"spark_min": 5,           # Spark of Rage: the die must show this or more
	"spark_loss": 10,         # ... and a reroll of 1-3 costs this (at 3 and 4 players) ...
	"spark_loss_two": 0,      # ... and this at 2 players (Ben's card "Build the recommended row (Rec.)", Stage 11d2; it was 10): the die still scores 0 (Rules.spark_loss)
	"last_die_round": 3,      # the last-place die (Ben's cards "Last-place die (Recommended)", 2026-12-24, "The later player (Recommended)" and "Build it (Recommended)", 2026-12-25): from this round on ...
	"last_die_every": 2,      # ... every this many rounds the player with the fewest points gets a new die as the round begins (Rules.last_place_die); 0: never (the practice)
	"strike_cost": 50,        # Vengeful Strike
	"strike_loss": 50,
	"strike_rounds": 2,
	"strike_lend": 40,        # Ben's card "40% of the time (Recommended)", 2026-12-25: how often in 100 a computer player struck with 150 points or more and a die to spare lends the die (never until then; game/cpu.gd strike_open)
	"tribute_part": 6,        # Tribute (Ben's card "A fifth of others' ability gains (Rec.)", 2026-12-10; it replaced The Vig in Stage 11d1): Greed gains the points another player gains from an ability divided by this, rounded down to the nearest 10 (Ben's card "Both (Rec.)", Stage 11d1c; it was to the nearest 10), from nowhere. A sixth since Ben's card "Build the recommended row (Rec.)", Stage 11d2 (a fifth before; Rules.part_word names it on screen)
	"deal_cost": 30,          # Ben, 2026-11-29, after the 0.30.0 playtests: 30 (Greed won both matches; 6 Deals, Greed +190, the others -250). In 0.29.0: 10 (it was 50 from 0.26.0, 70 from 2026-11-25; the audit: the target hands over a die for one round, worth about 25). Cut a Deal (Ben, 2026-11-25: a starting value under test; the card says 50)
	"deal_pay": 50,
	"deal_rounds": 1,
	"charm_cost": 30,         # Charm (Ben's card "Charm + Whisper costs 50 to save (Rec.)", 2026-12-10; it replaced Entangling Allure in Stage 11d1): the player picked lends Lust a die ...
	"charm_rounds": 1,        # ... for her next turn
	"whisper_save_cost": 50,  # ... and a Whisper of Desire swap on a roll that would fall costs this, whether or not it lifts the roll out (Ben, 2026-12-11); a swap on a roll that would not fall is free
	"glance_less": 1,         # Green-Eyed Glance copies the highest die shown less this many pips, out of Purgatory (Ben's card "One pip less (Rec.)", 2026-12-10, in Stage 11d1)
	"grasp_cost": 20,         # Ben, 2026-11-29, in 0.26.0: 20 (it was 30). Jealous Grasp
	# Ben, 2026-11-26: a won Hubris scores the roll plus a fixed number (50 then, 80 since 0.26.0: hubris_win_add); the card
	# said the score doubles (Pride won 46% of sim matches at a five-Sin table with doubling). A starting value under test.
	# The Sin card (game/sins.gd) and the screen say "80 more".
	# The other keys are the options the sim compared, off at these values.
	"hubris_win_pct": 100,    # a won Hubris scores this percent of the roll (200: doubled, the card as first written)
	"hubris_win_add": 80,     # Ben, 2026-11-29, in 0.26.0: 80 (it was 50). ... plus this many points
	"hubris_fail_loss": 0,    # a failed Hubris scores 0 and also loses this
	"hubris_bar": 0,          # what to beat. 0: the previous player's last roll. 1: the best last roll of any other player
	"hubris_min": 0,          # what to beat is never under this
	"superiority_cost": 40,   # Superiority
	"superiority_loss": 20,
	"feast_gain": 70,         # Ben's card "Both (Rec.)", Stage 11d1c: 70, and no die bought on a Feast turn (Rules.max_buy). Before: Ben, 2026-11-29, in 0.26.0: 90 (it was 120); kept at 90 by Ben's card "Feast 90 + Bite capped (Rec.)", 2026-12-10, where since Stage 11d1 the fed die leaves the game (it went to the supply). Feast (Ben, 2026-11-26, after the 0.21.0 playtest: 150 before; and not on two turns running. Sim: build/sim_step1/table_sim_feast2.gd)
	"bite_cost": 20,          # Voracious Bite
	"bite_steal": 20,         # Voracious Bite steals this ...
	"bite_lead_part": 5,      # ... plus the target's lead over Gluttony divided by this, to the nearest 10 (Ben's card "Feast 90 + Bite capped (Rec.)", 2026-12-10, in Stage 11d1) ...
	"bite_max": 50,           # ... at most this in all
	"drip_under": 180,        # Ben's card "Under 180, 40 points (Recommended)", 2026-12-26, to go with the last-place die (150 before). Ben's card "Slow Drip under 150 (Rec.)", Stage 11d1d: 150 (120 from 0.26.0, 60 before). Slow Drip: a roll scoring under this ...
	"drip_gain": 40,          # ... gains this
	"aura_cost": 30,          # Lethargic Aura
	"aura_gain": 10,
	# Free attacks (Ben, 2026-11-29, in 0.26.0): Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite cost nothing
	# in Danse Macabre (from danse_at since 2026-12-29; until then in the final round), and for a player within free_gap of the leader who is not the leader (Rules.free_attack).
	"free_gap": 150,
	# Green-Eyed Glance's rest (Ben, 2026-12-08, Stage 10c, card "Glance with no rest (Rec.)": off, Glance on every turn;
	# from 2026-11-26 until then it was not used on two of Envy's turns running). true brings the rest back (the sim's envy=glance_rest).
	"glance_rest": false,
}


static func merged(overrides: Dictionary) -> Dictionary:
	var c: Dictionary = DEFAULTS.duplicate()
	for k in overrides:
		c[k] = overrides[k]
	return c

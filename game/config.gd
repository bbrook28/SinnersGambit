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
	"escape_lows": 1,    # Ben, 2026-11-29, in 0.26.0: one (it was two). dice showing 1..low_max that free you from Purgatory
	"die_cost": 50,      # Ben, 2026-11-29, in 0.29.0: 50 (it was 20; docs/ability-audit.md: a 20-point die paid for itself in one roll). points for one die from the supply
	"buys_a_turn": 1,    # dice a player can buy in one turn (Ben, 2026-11-25); the die that replaces a Feasted one counts
	"win": 1000,         # the match ends at the end of a round in which a player out of Purgatory is on this or more; the highest such score wins (Ben, 2026-11-28, in 0.25.0); a tie for it is a draw (Ben, 2026-12-07, Stage 10b; it went to the later seat before). Ben, 2026-11-25: a starting value under test; the rulebook says 3000
	# Abilities (the Sin cards as written in docs/step1-rules.md; the words are in game/sins.gd)
	"tier2_at": 350,          # reach this and Tier 2 opens, and stays open
	"spark_min": 5,           # Spark of Rage: the die must show this or more
	"spark_loss": 10,         # ... and a reroll of 1-3 costs this
	"strike_cost": 50,        # Vengeful Strike
	"strike_loss": 50,
	"strike_rounds": 2,
	"vig": 20,                # The Vig: of a die's price, to Greed
	"deal_cost": 30,          # Ben, 2026-11-29, after the 0.30.0 playtests: 30 (Greed won both matches; 6 Deals, Greed +190, the others -250). In 0.29.0: 10 (it was 50 from 0.26.0, 70 from 2026-11-25; the audit: the target hands over a die for one round, worth about 25). Cut a Deal (Ben, 2026-11-25: a starting value under test; the card says 50)
	"deal_pay": 50,
	"deal_rounds": 1,
	"allure_cost": 10,        # Ben, 2026-11-29, in 0.29.0: 10 (it was 40). Entangling Allure
	"grasp_cost": 20,         # Ben, 2026-11-29, in 0.26.0: 20 (it was 30). Jealous Grasp
	"hubris_first": 50,       # Hubris: what the match's first roll must beat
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
	"feast_gain": 90,         # Ben, 2026-11-29, in 0.26.0: 90 (it was 120). Feast (Ben, 2026-11-26, after the 0.21.0 playtest: 150 before; and not on two turns running. Sim: build/sim_step1/table_sim_feast2.gd)
	"bite_cost": 20,          # Voracious Bite
	"bite_steal": 20,
	"drip_under": 120,        # Ben, 2026-11-29, in 0.26.0: 120 (it was 60). Slow Drip: a roll scoring under this ...
	"drip_gain": 40,          # ... gains this
	"aura_cost": 30,          # Lethargic Aura
	"aura_gain": 10,
	# Free attacks (Ben, 2026-11-29, in 0.26.0): Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite cost nothing
	# in the final round, and for a player within free_gap of the leader who is not the leader (Rules.free_attack).
	"free_gap": 150,
	# Green-Eyed Glance's rest (Ben, 2026-12-08, Stage 10c, card "Glance with no rest (Rec.)": off, Glance on every turn;
	# from 2026-11-26 until then it was not used on two of Envy's turns running). true brings the rest back (the sim's envy=glance_rest).
	"glance_rest": false,
	# The Master's tithe (Ben, 2026-12-08, Stage 10b4; the fixed sim's tithe3, 4.8 falls a match): the first time a
	# player ends a roll on each of these scores or more, one die is rolled for the Master, and a 1 to tithe_low sends
	# them into Purgatory (their points stay). Rules.settle; empty for none.
	"tithe_at": [500, 750],
	"tithe_low": 3,
}


static func merged(overrides: Dictionary) -> Dictionary:
	var c: Dictionary = DEFAULTS.duplicate()
	for k in overrides:
		c[k] = overrides[k]
	return c

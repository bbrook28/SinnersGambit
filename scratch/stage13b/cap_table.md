# Stage 13b: the CPU attack cap, before | after

The cap: a CPU aims no attack at a player a CPU's attack already hit this round.
4 players, 35 quartets, 8040 matches a quartet (281400 a file).
Before: `build/sim_step1/s12a_4p_<full|lean>_s<seed>_<seed>.txt`. After: `build/sim_step1/s13b_4p_<full|lean>_s<seed>_<seed>.txt`.
Win rates in %, fair 25.0. Rates per Sin are as the report's "win rate when dealt" line gives them (recomputed from the LINEUP lines; they agree).
Made with `python scratch/stage12a/tables.py s12a_` and `... s13b_` plus a per-seed pass over the same LINEUP lines.

## Win rate when dealt (before | after, change)

| Sin | full s1 | full s2 | lean s1 | lean s2 |
|---|---|---|---|---|
| Wrath | 22.9 \| 20.3 (-2.5) | 23.0 \| 20.6 (-2.4) | 22.8 \| 20.4 (-2.4) | 22.7 \| 20.6 (-2.1) |
| Greed | 24.2 \| 22.7 (-1.5) | 24.2 \| 22.8 (-1.3) | 24.2 \| 22.8 (-1.4) | 24.1 \| 22.8 (-1.3) |
| Lust | 24.9 \| 26.2 (+1.3) | 24.8 \| 25.9 (+1.1) | 25.3 \| 26.5 (+1.2) | 25.5 \| 26.5 (+1.0) |
| Envy | 25.1 \| 28.8 (+3.7) | 25.2 \| 28.7 (+3.5) | 25.1 \| 28.1 (+3.1) | 24.8 \| 28.4 (+3.6) |
| Pride | 23.9 \| 26.3 (+2.5) | 24.0 \| 26.3 (+2.3) | 24.0 \| 26.4 (+2.4) | 24.1 \| 26.3 (+2.2) |
| Gluttony | 25.5 \| 23.1 (-2.4) | 25.4 \| 23.1 (-2.3) | 24.9 \| 23.0 (-1.9) | 25.2 \| 22.7 (-2.4) |
| Sloth | 25.1 \| 24.6 (-0.6) | 25.1 \| 24.7 (-0.4) | 25.3 \| 24.8 (-0.5) | 25.3 \| 24.8 (-0.6) |

Changes are from the unrounded rates, so one can differ by 0.1 from the rounded pair.

## Wins by seat (before | after)

| Seat | full s1 | full s2 | lean s1 | lean s2 |
|---|---|---|---|---|
| 1 | 23.7 \| 25.8 | 23.8 \| 25.8 | 22.3 \| 24.1 | 22.1 \| 24.1 |
| 2 | 25.5 \| 26.2 | 25.2 \| 26.1 | 25.7 \| 26.6 | 25.9 \| 26.5 |
| 3 | 25.1 \| 24.3 | 25.2 \| 24.4 | 25.8 \| 25.2 | 25.9 \| 25.1 |
| 4 | 23.8 \| 22.0 | 23.9 \| 22.1 | 24.3 \| 22.4 | 24.2 \| 22.6 |
| draws | 1.9 \| 1.7 | 1.9 \| 1.7 | 2.0 \| 1.7 | 1.9 \| 1.7 |

## Worst and best Sin in any quartet (before | after)

| | Worst before | Worst after | Best before | Best after |
|---|---|---|---|---|
| full s1 | Pride 19.6 in Greed+Lust+Envy+Pride | Wrath 18.2 in Wrath+Greed+Envy+Gluttony | Gluttony 28.6 in Wrath+Lust+Envy+Gluttony | Envy 34.7 in Wrath+Greed+Envy+Gluttony |
| full s2 | Pride 19.7 in Lust+Envy+Pride+Sloth | Wrath 19.2 in Wrath+Greed+Envy+Gluttony | Gluttony 28.7 in Wrath+Greed+Lust+Gluttony | Envy 35.1 in Wrath+Greed+Envy+Gluttony |
| lean s1 | Pride 20.7 in Lust+Envy+Pride+Sloth | Wrath 19.0 in Wrath+Greed+Envy+Gluttony | Pride 27.7 in Wrath+Greed+Pride+Gluttony | Pride 34.9 in Wrath+Greed+Pride+Gluttony |
| lean s2 | Pride 20.3 in Greed+Lust+Envy+Pride | Wrath 18.9 in Wrath+Greed+Lust+Gluttony | Pride 28.1 in Wrath+Greed+Pride+Sloth | Pride 34.2 in Wrath+Greed+Pride+Gluttony |

## Pile-on (seed 1, 4000 matches a row; before `s13a_piles_1.txt` | after `s13b_piles_1.txt`)

Seat-rounds from round 2, Aura's slow counted as a hit.

| | full before | full after | lean before | lean after |
|---|---|---|---|---|
| Leader 2+ hits | 16.6% | 0.0% | 14.7% | 0.0% |
| Leader 3+ hits | 1.9% | 0.0% | 1.6% | 0.0% |
| Any seat 2+ hits | 7.8% | 0.0% | 6.8% | 0.0% |
| Leader 1 hit | 44.0% | 65.3% | 43.1% | 61.9% |
| Leader 0 hits | 39.3% | 34.7% | 42.2% | 38.1% |
| Rounds a match | 9.5 | 9.3 | 9.5 | 9.3 |
| Leader after round 4 wins | 47% | 51% | 47% | 51% |

## Why the rates move: ability uses a match (before | after)

Uses a match as the reports' "ability uses" line gives them. The full bot, seed 1 (seed 2 the same to 0.01):

| Ability (Sin) | full s1 | change | lean s1 | change |
|---|---|---|---|---|
| Spark of Rage (Wrath) | 4.34 \| 4.04 | -0.30 (-7%) | 4.31 \| 4.05 | -0.26 (-6%) |
| Vengeful Strike (Wrath) | 1.50 \| 1.58 | +0.08 (+5%) | 1.30 \| 1.37 | +0.07 (+5%) |
| Cut a Deal (Greed) | 4.02 \| 3.82 | -0.20 (-5%) | 3.70 \| 3.53 | -0.17 (-5%) |
| Voracious Bite (Gluttony) | 3.45 \| 3.23 | -0.22 (-6%) | 3.21 \| 3.02 | -0.19 (-6%) |
| Lethargic Aura (Sloth) | 1.40 \| 1.34 | -0.06 (-4%) | 1.36 \| 1.31 | -0.05 (-4%) |
| Charm (Lust) | 1.98 \| 1.83 | -0.15 (-8%) | 1.83 \| 1.71 | -0.12 (-7%) |
| Superiority (Pride, not an attack) | 0.94 \| 0.89 | -0.05 (-5%) | 0.85 \| 0.80 | -0.05 (-6%) |
| Feast (Gluttony) | 0.44 \| 0.47 | +0.03 (+7%) | 0.43 \| 0.47 | +0.04 (+9%) |

Facts, no fix proposed. The cap takes away the most attack uses from Spark of Rage (Wrath's Tier 1; -0.30 a match, the largest drop in absolute terms), then Voracious Bite (Gluttony, -0.22) and Cut a Deal (Greed, -0.20); in relative terms Charm (Lust) drops most (-8%), then Spark (-7%) and Bite (-6%). Vengeful Strike (Wrath's Tier 2) is the one attack used more (+5%), and Feast, not an attack, also rises. The three Sins whose most-used ability is an attack, Wrath (Spark, Strike), Gluttony (Bite) and Greed (Cut a Deal), are the three that lose 1.3 to 2.5 points of win rate on every bot and seed; Envy, Pride and Lust, whose main gains are on their own roll (Glance, Hubris, Whisper), gain 1.0 to 3.7, and Sloth (Slow Drip, plus Aura as its only attack) moves least (-0.4 to -0.6). Lust gains although its Charm is cut by the most in relative terms. With the cap no seat takes 2 or more hits in a round (was 7.8% of seat-rounds full, 16.6% for the round's leader), the leader takes exactly one hit in 65% of rounds (was 44%), and the leader after round 4 wins 51% (was 47%). Late seats lose: seat 4 drops about 1.8 points and seat 1 gains about 2 on every bot and seed. These uses are counted, not refused attempts: the reports do not count how often the cap turned an attack away. "A match" is as the report line gives it; I have not checked whether it averages over all matches or only those with that Sin dealt (the same basis before and after either way).

## Sins outside 20 to 30% after the cap

Per Sin over all quartets: none. Lowest Wrath 20.3 (full s1), 0.3 inside; highest Envy 28.8 (full s1), 1.2 inside.

Per quartet (a Sin's rate in one quartet; before the cap: full s1 1 cell, full s2 2, lean s1 0, lean s2 0):

- full s1, 19 cells: Wrath 18.2 (-1.8) in Wrath+Greed+Envy+Gluttony, 18.6 (-1.4) W+Greed+Lust+Glut, 18.9 (-1.1) W+Lust+Envy+Glut, 19.2 W+Greed+Pride+Glut, 19.3 W+Greed+Lust+Sloth, 19.7 W+Greed+Glut+Sloth, 19.8 W+Lust+Glut+Sloth, 19.9 W+Greed+Envy+Sloth; Greed 19.5 (-0.5) W+Greed+Envy+Sloth; Envy 34.7 (+4.7) W+Greed+Envy+Glut, 33.3 (+3.3) W+Greed+Envy+Sloth, 31.6 W+Greed+Lust+Envy, 30.6 W+Envy+Glut+Sloth, 30.3 W+Lust+Envy+Glut; Pride 34.6 (+4.6) W+Greed+Pride+Glut, 31.2 W+Pride+Glut+Sloth, 31.1 W+Greed+Pride+Sloth; Lust 31.3 (+1.3) W+Greed+Lust+Glut; Sloth 31.0 (+1.0) W+Greed+Glut+Sloth.
- full s2, 17 cells: Wrath 19.2 to 20.0 (seven quartets, worst -0.8); Greed 19.5 W+Greed+Envy+Sloth; Envy 35.1 (+5.1) W+Greed+Envy+Glut, 31.7, 31.0, 30.3; Pride 33.9 (+3.9) W+Greed+Pride+Glut, 32.1, 30.9; Lust 30.8; Sloth 30.4.
- lean s1, 18 cells: Wrath 19.0 to 20.0 (nine quartets, worst -1.0 in W+Greed+Envy+Glut); Envy 33.5 (+3.5) W+Greed+Envy+Glut, 30.7, 30.5, 30.2; Pride 34.9 (+4.9) W+Greed+Pride+Glut, 32.0, 32.0; Lust 31.2; Sloth 30.2.
- lean s2, 17 cells: Wrath 18.9 to 19.9 (six quartets, worst -1.1 in W+Greed+Lust+Glut); Greed 19.7 W+Greed+Envy+Pride, 19.8 W+Greed+Envy+Sloth; Envy 34.0 (+4.0) W+Greed+Envy+Glut, 31.6, 31.4, 30.8; Pride 34.2 (+4.2) W+Greed+Pride+Glut, 31.8, 31.4; Lust 30.5; Sloth 30.8.

A "20.0" above is under 20 before rounding. Every quartet over 30 contains Wrath (all but one, full s2 Envy 30.3 in Greed+Envy+Gluttony+Sloth); every Wrath cell under 20 contains Gluttony or Greed.

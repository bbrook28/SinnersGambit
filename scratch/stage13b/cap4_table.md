# Stage 13b: the CPU attack cap, no cap | everyone cap 1 | everyone cap 2 | human-only cap 1

4 players, 35 quartets, 8,040 matches a quartet (281,400 a file). Files `build/sim_step1/<prefix>4p_<full|lean>_s<seed>_<seed>.txt`,
prefixes s12a_ (no cap), s13b_ (everyone cap 1, the third session's), s13b_cap2_ (everyone cap 2), s13b_hum_ (human-only cap 1, a random seat a match a person to the rules, every seat played by the bot). Win rates in %, fair 25.0. Each cell: no cap | everyone 1 | everyone 2 | human-only 1. In the human-only column the per-Sin rate counts the human seat too; the CPU seats alone are under Human seat.

## Win rate when dealt

| Sin | full s1 | full s2 | lean s1 | lean s2 |
|---|---|---|---|---|
| Wrath | 22.9 \| 20.3 \| 22.7 \| 22.5 | 23.0 \| 20.6 \| 22.9 \| 22.3 | 22.8 \| 20.4 \| 22.6 \| 22.3 | 22.7 \| 20.6 \| 22.6 \| 22.3 |
| Greed | 24.2 \| 22.7 \| 24.1 \| 23.8 | 24.2 \| 22.8 \| 24.2 \| 24.0 | 24.2 \| 22.8 \| 23.9 \| 23.8 | 24.1 \| 22.8 \| 24.0 \| 23.8 |
| Lust | 24.9 \| 26.2 \| 24.9 \| 25.0 | 24.8 \| 25.9 \| 25.0 \| 25.3 | 25.3 \| 26.5 \| 25.4 \| 25.9 | 25.5 \| 26.5 \| 25.6 \| 25.7 |
| Envy | 25.1 \| 28.8 \| 25.3 \| 26.0 | 25.2 \| 28.7 \| 25.5 \| 25.9 | 25.1 \| 28.1 \| 25.1 \| 25.6 | 24.8 \| 28.4 \| 25.3 \| 25.9 |
| Pride | 23.9 \| 26.3 \| 24.2 \| 24.3 | 24.0 \| 26.3 \| 24.1 \| 24.2 | 24.0 \| 26.4 \| 24.4 \| 24.6 | 24.1 \| 26.3 \| 24.4 \| 24.6 |
| Gluttony | 25.5 \| 23.1 \| 25.4 \| 25.1 | 25.4 \| 23.1 \| 25.3 \| 25.1 | 24.9 \| 23.0 \| 25.0 \| 24.4 | 25.2 \| 22.7 \| 24.8 \| 24.4 |
| Sloth | 25.1 \| 24.6 \| 25.1 \| 25.1 | 25.1 \| 24.7 \| 24.8 \| 24.9 | 25.3 \| 24.8 \| 25.3 \| 25.2 | 25.3 \| 24.8 \| 25.1 \| 25.2 |

## Wins by seat

| Seat | full s1 | full s2 | lean s1 | lean s2 |
|---|---|---|---|---|
| 1 | 23.7 \| 25.8 \| 23.9 \| 24.4 | 23.8 \| 25.8 \| 24.0 \| 24.4 | 22.3 \| 24.1 \| 22.5 \| 22.8 | 22.1 \| 24.1 \| 22.4 \| 22.7 |
| 2 | 25.5 \| 26.2 \| 25.5 \| 25.6 | 25.2 \| 26.1 \| 25.5 \| 25.7 | 25.7 \| 26.6 \| 25.8 \| 25.9 | 25.9 \| 26.5 \| 25.6 \| 26.1 |
| 3 | 25.1 \| 24.3 \| 25.0 \| 24.8 | 25.2 \| 24.4 \| 25.0 \| 24.7 | 25.8 \| 25.2 \| 25.6 \| 25.6 | 25.9 \| 25.1 \| 25.6 \| 25.5 |
| 4 | 23.8 \| 22.0 \| 23.8 \| 23.4 | 23.9 \| 22.1 \| 23.6 \| 23.3 | 24.3 \| 22.4 \| 24.2 \| 23.8 | 24.2 \| 22.6 \| 24.5 \| 23.9 |
| draws | 1.9 \| 1.7 \| 1.9 \| 1.8 | 1.9 \| 1.7 \| 1.9 \| 1.9 | 2.0 \| 1.7 \| 1.9 \| 1.8 | 1.9 \| 1.7 \| 1.9 \| 1.8 |

## Worst and best Sin in any quartet

| | no cap | everyone cap 1 | everyone cap 2 | human-only cap 1 |
|---|---|---|---|---|
| full s1 | worst Pride 19.6 in Greed+Lust+Envy+Pride; best Gluttony 28.6 in Wrath+Lust+Envy+Gluttony | worst Wrath 18.2 in Wrath+Greed+Envy+Gluttony; best Envy 34.7 in Wrath+Greed+Envy+Gluttony | worst Wrath 19.9 in Wrath+Lust+Gluttony+Sloth; best Pride 28.2 in Wrath+Greed+Pride+Gluttony | worst Pride 20.5 in Greed+Lust+Envy+Pride; best Pride 28.6 in Wrath+Greed+Pride+Gluttony |
| full s2 | worst Pride 19.7 in Lust+Envy+Pride+Sloth; best Gluttony 28.7 in Wrath+Greed+Lust+Gluttony | worst Wrath 19.2 in Wrath+Greed+Envy+Gluttony; best Envy 35.1 in Wrath+Greed+Envy+Gluttony | worst Pride 19.9 in Lust+Envy+Pride+Sloth; best Pride 28.9 in Wrath+Greed+Pride+Gluttony | worst Wrath 20.0 in Wrath+Greed+Lust+Gluttony; best Pride 28.8 in Wrath+Greed+Pride+Gluttony |
| lean s1 | worst Pride 20.7 in Lust+Envy+Pride+Sloth; best Pride 27.7 in Wrath+Greed+Pride+Gluttony | worst Wrath 19.0 in Wrath+Greed+Envy+Gluttony; best Pride 34.9 in Wrath+Greed+Pride+Gluttony | worst Pride 20.2 in Greed+Lust+Envy+Pride; best Pride 28.7 in Wrath+Greed+Pride+Gluttony | worst Pride 20.5 in Lust+Envy+Pride+Sloth; best Pride 29.3 in Wrath+Greed+Pride+Gluttony |
| lean s2 | worst Pride 20.3 in Greed+Lust+Envy+Pride; best Pride 28.1 in Wrath+Greed+Pride+Sloth | worst Wrath 18.9 in Wrath+Greed+Lust+Gluttony; best Pride 34.2 in Wrath+Greed+Pride+Gluttony | worst Wrath 20.1 in Wrath+Greed+Lust+Gluttony; best Pride 28.6 in Wrath+Greed+Pride+Gluttony | worst Wrath 20.0 in Wrath+Greed+Lust+Gluttony; best Pride 28.9 in Wrath+Greed+Pride+Gluttony |

## Cells outside 20 to 30% (a Sin's rate in one quartet; 140 cells a file)

| | no cap | everyone cap 1 | everyone cap 2 | human-only cap 1 |
|---|---|---|---|---|
| full s1 | 1 (1 under, 0 over) | 19 (9 under, 10 over) | 1 (1 under, 0 over) | 0 (0 under, 0 over) |
| full s2 | 2 (2 under, 0 over) | 17 (8 under, 9 over) | 1 (1 under, 0 over) | 0 (0 under, 0 over) |
| lean s1 | 0 (0 under, 0 over) | 18 (9 under, 9 over) | 0 (0 under, 0 over) | 0 (0 under, 0 over) |
| lean s2 | 0 (0 under, 0 over) | 17 (8 under, 9 over) | 0 (0 under, 0 over) | 0 (0 under, 0 over) |

everyone cap 2, full s1: Wrath 19.9 in Wrat+Lust+Glut+Slot

everyone cap 2, full s2: Pride 19.9 in Lust+Envy+Prid+Slot

everyone cap 2, lean s1: 

everyone cap 2, lean s2: 

human-only cap 1, full s1: 

human-only cap 1, full s2: 

human-only cap 1, lean s1: 

human-only cap 1, lean s2: 

## Pile-on and rounds (seed 1, 4,000 matches a row; `s13a_piles_1.txt` | `s13b_piles_1.txt` | `s13b_cap2_piles_1.txt` | `s13b_hum_piles_1.txt`)

Seat-rounds from round 2, Aura's slow counted as a hit.

| | full | lean |
|---|---|---|
| Leader 2+ hits | 16.6% \| 0.0% \| 17.0% \| 12.3% | 14.7% \| 0.0% \| 14.9% \| 11.0% |
| Leader 3+ hits | 1.9% \| 0.0% \| 0.0% \| 1.5% | 1.6% \| 0.0% \| 0.0% \| 1.2% |
| Any seat 2+ hits | 7.8% \| 0.0% \| 7.9% \| 6.1% | 6.8% \| 0.0% \| 6.9% \| 5.4% |
| Rounds a match | 9.5 \| 9.3 \| 9.5 \| 9.5 | 9.5 \| 9.3 \| 9.5 \| 9.4 |
| Leader after round 4 wins | 47% \| 51% \| 50% \| 48% | 47% \| 51% \| 47% \| 48% |

## Ability uses a match, full s1 (the report's "ability uses" line)

| Ability | no cap \| everyone 1 \| everyone 2 \| human-only 1 |
|---|---|
| Spark of Rage | 4.34 \| 4.04 \| 4.32 \| 4.27 |
| Vengeful Strike | 1.50 \| 1.58 \| 1.52 \| 1.53 |
| Cut a Deal | 4.02 \| 3.82 \| 4.01 \| 3.99 |
| Voracious Bite | 3.45 \| 3.23 \| 3.44 \| 3.41 |
| Lethargic Aura | 1.40 \| 1.34 \| 1.40 \| 1.39 |
| Charm | 1.98 \| 1.83 \| 1.97 \| 1.95 |
| Superiority | 0.94 \| 0.89 \| 0.94 \| 0.93 |
| Feast | 0.44 \| 0.47 \| 0.44 \| 0.45 |

## Human seat (human-only cap 1: a random seat a match is a person to the rules, played by the same bot)

From each file's "human seat" lines. Fair 25.0%. CPU hits counted from round 2.

| | piles s1 full | piles s1 lean | lineups full s1 | lineups full s2 | lineups lean s1 | lineups lean s2 |
|---|---|---|---|---|---|---|
| Human seat wins % | 28.65 | 29.82 | 28.42 | 28.37 | 28.30 | 28.26 |
| Matches | 4000 | 4000 | 281400 | 281400 | 281400 | 281400 |
| Human seat 2+ CPU hits a round % | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |
| Human seat 3+ % | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |
| CPU seats 2+ CPU hits a round % | 3.4 | 3.1 | 3.4 | 3.4 | 3.0 | 3.0 |
| CPU seats 3+ % | 0.1 | 0.1 | 0.1 | 0.1 | 0.1 | 0.1 |
| Human seat leads after round 4 % | 28.1 | 26.3 | 28.1 | 28.0 | 27.3 | 27.4 |
| ... and wins % | 52 | 54 | 53 | 53 | 53 | 53 |

### Human seat's win rate by the Sin it held | the CPU seats' win rate when dealt (lineups files)

| Sin | lineups full s1 | lineups full s2 | lineups lean s1 | lineups lean s2 |
|---|---|---|---|---|
| Wrath | 25.0% \| 21.6% | 25.0% \| 21.3% | 24.6% \| 21.6% | 24.7% \| 21.5% |
| Greed | 27.7% \| 22.6% | 27.5% \| 22.8% | 27.4% \| 22.6% | 26.9% \| 22.8% |
| Lust | 29.3% \| 23.5% | 29.7% \| 23.8% | 30.4% \| 24.4% | 29.8% \| 24.3% |
| Envy | 30.8% \| 24.4% | 30.8% \| 24.3% | 30.5% \| 24.0% | 31.2% \| 24.2% |
| Pride | 28.0% \| 23.1% | 27.9% \| 23.0% | 28.2% \| 23.3% | 28.2% \| 23.4% |
| Gluttony | 28.5% \| 23.9% | 28.9% \| 23.8% | 27.7% \| 23.3% | 27.7% \| 23.2% |
| Sloth | 29.6% \| 23.7% | 28.9% \| 23.6% | 29.2% \| 23.8% | 29.2% \| 23.8% |

# Step 1 ability audit

First run on 0.28.2; the tables below are re-run at the 0.29.0 numbers (die 50, Cut a Deal 10, Entangling Allure 10). The Top section, G and the proposals are from the 0.28.2 run.

Made by `python3 tools/ability_audit.py --md <file>` (exact enumeration of every roll; Allure's picks by Monte Carlo, 200k pairs; cross-checks at the end). Any `game/config.gd` key can be overridden (`die_cost=50`) to price a change. Cells are net own points for one use against using nothing; points the target loses are in their own column, not in the cell. DEAD under +5, HOT over double the median OK cell (0.28.2: median 28, HOT over 56; 0.29.0: median 24, HOT over 48).

## Top (0.28.2)
- Worst dead: Entangling Allure -40 (targets who pick to avoid a match) or -7 to -23 (random picks), and a no-match swap changes no points; Cut a Deal -19 to -25 (the target always hands over a die for one round, worth about 25, rather than pay 50); Feast without buying the die back -10 to -22 with 4 rounds left.
- Attacks never gain their user points: Spark 0, Strike -50 paid (0 free), Aura -20 paid (+10 free), Superiority -40 paid, Bite 0 paid (+20 free). Their value is the target's loss: Strike 50, Spark 20 to 34, Aura 14 to 17, Bite 20.
- Worst hot: buying a die, +80 with 4 rounds left and +155 with 7 (a 20-point die scores about 25 a roll, so it pays for itself in one roll); Hubris against a 2-dice bar, +57 to +74 at 5 to 8 dice.
- Loop: buy a die for 20 and Feast one for 90 in the same turn: +61 to +70, dice count unchanged, every other turn (Feast rests), from 3 dice. Envy can do the same through Jealous Grasp for +50 (90 - 20 - 20). Each loop also pays Greed's Vig 20.
- Where each kit stops: Wrath gains nothing at any count (attacks only); Greed has only the Vig (Deal dead at every count); Lust's Whisper works at every count (+31 to +55), Allure at none; Envy's Glance works at every count (+20 to +43), Grasp's Drip copy dies from 4 dice; Pride's Hubris works at every count against weak bars, dead at 1-2 dice against a 6-dice bar; Gluttony works only through the loop, from 3 dice; Sloth fades: Slow Drip +29 at 2 dice to +5 at 8, so Sloth's kit stops at 8 dice.

## G. The free Lethargic Aura that gave Sloth +10
By the rules, not a bug. 0.26.0 made Aura free in the final round and within 150 of the leader, and the card's "You gain 10" was not changed. In code: `game/rules.gd:676` `add_points(s, seat, -cost_now(s, seat, key))` pays 0 when `free_attack` says so (`FREE_KEYS` at `game/rules.gd:69` includes "aura"), then `game/rules.gd:779` `add_points(s, seat, int(cfg.aura_gain))` adds the 10 either way. R8's -10 is the same rule plus Superiority: 0 cost, +10 gain, -20 to the attacker (`_targeted`). If a free attack should never gain points, that is a rule change for Ben (gain only when paid), not a fix.

## Proposed number changes (0.28.2)
Ben, 2026-11-29: 1, 2 and 5 approved and in 0.29.0; 3 and 4 rejected.

| # | Change | Cell | Before | After |
|---|---|---|---|---|
| 1 | Die price `die_cost` 20 to 50 | Buy a die, 4 dice, 4 rounds left | HOT +82 | OK +52 |
| | | ... 1 round left | OK +6 | DEAD -24 (late buys become a choice) |
| | | Buy + Feast loop, 4 dice | HOT +66 | OK +38 |
| 2 | Cut a Deal `deal_cost` 50 to 10 | Rival on 4 dice, own 4 / 8 dice | DEAD -24 / -25 | OK +16 / +15 |
| | | Rival on 2 dice (must pay) | DEAD +0 | OK +40 |
| 3 | Hubris `hubris_win_add` 80 to 60 | 2-dice bar, own 5 / 8 dice | HOT +57 / +74 | OK +41 / +55 |
| | | 4-dice bar, own 4 dice | OK +21 | OK +15 |
| 4 | Slow Drip `drip_under` 120 to 160 | Own 6 / 7 / 8 dice | OK +12 / +8 / +5 | OK +21 / +16 / +11 |
| | | Own 4 dice | OK +23 | OK +31 |
| 5 | Entangling Allure `allure_cost` 40 to 10 | Rivals on 4 dice, random picks | DEAD -22 | OK +8 |
| | | Targets who avoid a match | DEAD -40 | DEAD -10 |

Not fixable by a number: Allure (targets can always avoid a match, and a no-match swap moves no points), Superiority (its only value is 20 off an attacker), and the attacks, which by design cost their user and hurt the target. Those need a rule change if Ben wants them to pay their user. The Vig stays 20 under change 1 (it is "20 of its price").

## 0.29.0 re-run: the cells that changed (own dice 2 / 4 / 6 / 8)
| Ability | Before (0.28.2) | After (0.29.0) |
|---|---|---|
| Buy a die, 7 rounds left | +182 / +159 / +155 / +155 | +152 / +129 / +125 / +125 |
| Buy a die, 4 rounds left | +96 / +82 / +80 / +80 | +66 / +52 / +50 / +50 |
| Buy a die, 1 round left | +9 / +6 / +5 / +5 | -21 / -24 / -25 / -25 |
| Feast + buy it back (loop) | n/a / +66 / +69 / +70 | n/a / +38 / +39 / +40 |
| Cut a Deal, rival on 2 dice | +0 at every count | +40 at every count |
| Cut a Deal, rival on 4 or 6 dice | -21 / -24 / -25 / -25 | +19 / +16 / +15 / +15 |
| Entangling Allure, rivals on 2 dice, random picks | -2 / -7 / -7 / -7 | +28 / +23 / +23 / +23 |
| Entangling Allure, rivals on 4 dice, random picks | -19 / -22 / -22 / -22 | +11 / +8 / +8 / +8 |
| Entangling Allure, rivals on 6 dice, random picks | -21 / -23 / -23 / -23 | +9 / +7 / +7 / +7 |
| Entangling Allure, targets avoid a match | -40 | -10 |

Nothing else moved: no other ability uses the die price, and the Vig is a flat 20.

## A. Baseline per dice count

| Dice | E[roll] | P(Purgatory) | Rate a turn (Purgatory included) | One more die, a roll | Purgatory costs |
|---|---|---|---|---|---|
| 1 | 25.0 | 0.500 | 12.5 | +31.2 | 25 |
| 2 | 50.0 | 0.250 | 43.8 | +28.9 | 25 |
| 3 | 75.0 | 0.125 | 72.7 | +26.6 | 19 |
| 4 | 100.0 | 0.062 | 99.2 | +25.5 | 12 |
| 5 | 125.0 | 0.031 | 124.8 | +25.2 | 8 |
| 6 | 150.0 | 0.016 | 149.9 | +25.1 | 5 |
| 7 | 175.0 | 0.008 | 175.0 | +25.0 | 3 |
| 8 | 200.0 | 0.004 | 200.0 | +25.0 | 2 |

## C. A die gained or lost, by rounds left (= rounds x one more die)

| Dice before | 7 left | 4 left | 1 left | Bought for 50: net at 7, 4, 1 |
|---|---|---|---|---|
| 1 | 219 | 125 | 31 | +169, +75, -19 |
| 2 | 202 | 116 | 29 | +152, +66, -21 |
| 3 | 186 | 106 | 27 | +136, +56, -23 |
| 4 | 179 | 102 | 26 | +129, +52, -24 |
| 5 | 176 | 101 | 25 | +126, +51, -25 |
| 6 | 175 | 100 | 25 | +125, +50, -25 |
| 7 | 175 | 100 | 25 | +125, +50, -25 |
| 8 | 175 | 100 | 25 | +125, +50, -25 |

## B. Per Sin: net own points for one use, by own dice count (DEAD under +5, HOT over 48 = double the median OK cell 24)

### Wrath

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Spark of Rage (rival 2) | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 20 | own 0 by the card; the rival's loss is the point |
| Spark of Rage (rival 4) | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 29 | own 0 by the card; the rival's loss is the point |
| Spark of Rage (rival 6) | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 34 | own 0 by the card; the rival's loss is the point |
| Vengeful Strike paid (rival 2) | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | 50 | target gives points |
| Vengeful Strike paid (rival 4) | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | 50 | target gives points |
| Vengeful Strike paid (rival 6) | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | DEAD -50 | 50 | target gives points |
| Vengeful Strike free (rival 2) | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 50 | target gives points |
| Vengeful Strike free (rival 4) | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 50 | target gives points |
| Vengeful Strike free (rival 6) | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 50 | target gives points |

### Greed

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| The Vig (per opponent buy) | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 |  | passive |
| Cut a Deal (rival 2) | OK +40 | OK +40 | OK +40 | OK +40 | OK +40 | OK +40 | OK +40 | OK +40 | 50 | target gives points; never free |
| Cut a Deal (rival 4) | OK +21 | OK +19 | OK +17 | OK +16 | OK +15 | OK +15 | OK +15 | OK +15 | 27 | target gives die; never free |
| Cut a Deal (rival 6) | OK +21 | OK +19 | OK +17 | OK +16 | OK +15 | OK +15 | OK +15 | OK +15 | 25 | target gives die; never free |

### Lust

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Whisper of Desire (rival 2) | OK +31 | OK +35 | OK +36 | OK +37 | OK +38 | OK +38 | OK +38 | OK +38 | 0 | best swap, before scoring |
| Whisper of Desire (rival 4) | OK +40 | OK +46 | HOT +48 | HOT +49 | HOT +50 | HOT +50 | HOT +50 | HOT +51 | 0 | best swap, before scoring |
| Whisper of Desire (rival 6) | OK +44 | HOT +50 | HOT +52 | HOT +53 | HOT +54 | HOT +55 | HOT +55 | HOT +55 | 0 | best swap, before scoring |
| Entangling Allure (rivals 2, random picks) | OK +31 | OK +28 | OK +25 | OK +23 | OK +23 | OK +23 | OK +23 | OK +23 | 0 | P(match) 0.33 |
| Entangling Allure (rivals 4, random picks) | OK +12 | OK +11 | OK +9 | OK +8 | OK +8 | OK +8 | OK +8 | OK +8 | 19 | P(match) 0.18 |
| Entangling Allure (rivals 6, random picks) | OK +11 | OK +9 | OK +8 | OK +7 | OK +7 | OK +7 | OK +7 | OK +7 | 17 | P(match) 0.17 |
| Entangling Allure (targets avoid a match) | DEAD -10 | DEAD -10 | DEAD -10 | DEAD -10 | DEAD -10 | DEAD -10 | DEAD -10 | DEAD -10 |  |  |

### Envy

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Green-Eyed Glance (rival 2) | OK +29 | OK +25 | OK +22 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 |  |  |
| Green-Eyed Glance (rival 4) | OK +39 | OK +33 | OK +29 | OK +28 | OK +27 | OK +27 | OK +27 | OK +27 |  |  |
| Green-Eyed Glance (rival 6) | OK +43 | OK +37 | OK +33 | OK +31 | OK +31 | OK +31 | OK +31 | OK +31 |  |  |
| Jealous Grasp: copy Feast | n/a n/a | n/a n/a | DEAD -42 | DEAD -35 | DEAD -32 | DEAD -31 | DEAD -30 | DEAD -30 |  | die valued for 4 rounds |
| Jealous Grasp: copy Whisper (rival 4) | DEAD -17 | OK +8 | OK +19 | OK +25 | OK +28 | OK +29 | OK +30 | OK +30 |  | after scoring |
| Jealous Grasp: copy Slow Drip | DEAD +0 | OK +9 | OK +8 | DEAD +3 | DEAD -3 | DEAD -8 | DEAD -12 | DEAD -15 |  |  |
| Jealous Grasp: copy Spark (rival 4) | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | 29 |  |

### Pride

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Hubris (bar: rival 2) | OK +13 | OK +25 | OK +37 | HOT +48 | HOT +57 | HOT +65 | HOT +71 | HOT +74 |  | declared only when it pays |
| Hubris (bar: rival 4) | DEAD +4 | OK +9 | OK +15 | OK +21 | OK +30 | OK +39 | OK +47 | HOT +55 |  | declared only when it pays |
| Hubris (bar: rival 6) | DEAD +1 | DEAD +3 | OK +5 | OK +8 | OK +13 | OK +18 | OK +24 | OK +32 |  | declared only when it pays |
| Superiority paid | DEAD -40 | DEAD -40 | DEAD -40 | DEAD -40 | DEAD -40 | DEAD -40 | DEAD -40 | DEAD -40 | 20 | rival loss only if Pride is attacked |
| Superiority free | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 20 | rival loss only if Pride is attacked |

### Gluttony

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Feast (7 rounds left) | n/a n/a | n/a n/a | DEAD -98 | DEAD -90 | DEAD -86 | DEAD -85 | DEAD -85 | DEAD -85 |  | die not bought back |
| Feast (4 rounds left) | n/a n/a | n/a n/a | DEAD -22 | DEAD -15 | DEAD -12 | DEAD -11 | DEAD -10 | DEAD -10 |  | die not bought back |
| Feast (1 rounds left) | n/a n/a | n/a n/a | HOT +53 | HOT +59 | HOT +62 | HOT +64 | HOT +64 | HOT +65 |  | die not bought back |
| Feast + buy it back (loop) | n/a n/a | n/a n/a | OK +35 | OK +38 | OK +39 | OK +39 | OK +40 | OK +40 |  | every other turn |
| Voracious Bite paid | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | DEAD +0 | 20 |  |
| Voracious Bite free | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | OK +20 | 20 |  |

### Sloth

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Slow Drip | OK +20 | OK +29 | OK +28 | OK +23 | OK +17 | OK +12 | OK +8 | OK +5 |  | passive |
| Lethargic Aura paid (rival 2) | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | 17 |  |
| Lethargic Aura paid (rival 4) | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | 14 |  |
| Lethargic Aura paid (rival 6) | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | DEAD -20 | 14 |  |
| Lethargic Aura free (rival 2) | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | 17 |  |
| Lethargic Aura free (rival 4) | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | 14 |  |
| Lethargic Aura free (rival 6) | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | OK +10 | 14 |  |

### Everyone

| Ability | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | Rival loses | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| Buy a die (7 rounds left) | HOT +169 | HOT +152 | HOT +136 | HOT +129 | HOT +126 | HOT +125 | HOT +125 | HOT +125 |  |  |
| Buy a die (4 rounds left) | HOT +75 | HOT +66 | HOT +56 | HOT +52 | HOT +51 | HOT +50 | HOT +50 | HOT +50 |  |  |
| Buy a die (1 rounds left) | DEAD -19 | DEAD -21 | DEAD -23 | DEAD -24 | DEAD -25 | DEAD -25 | DEAD -25 | DEAD -25 |  |  |

## D. Hubris: P(win) and net, own dice 3-6 against a bar from a rival rolling 3-6

| Own \ rival | 3 | 4 | 5 | 6 |
|---|---|---|---|---|
| 3 | 45%, +8 (+24) | 32%, -14 (+15) | 22%, -32 (+9) | 15%, -45 (+5) |
| 4 | 60%, +23 (+33) | 46%, -2 (+21) | 35%, -24 (+14) | 25%, -44 (+8) |
| 5 | 72%, +37 (+43) | 59%, +13 (+30) | 47%, -12 (+20) | 36%, -36 (+13) |
| 6 | 81%, +50 (+52) | 70%, +28 (+39) | 59%, +3 (+27) | 48%, -23 (+18) |

Each cell: P(win), net always declaring (net declaring only when the bar makes it pay).

## E. Loops

| Dice | Buy + Feast, one turn | |
|---|---|---|
| 1 | n/a | n/a |
| 2 | n/a | n/a |
| 3 | +35 | OK |
| 4 | +38 | OK |
| 5 | +39 | OK |
| 6 | +39 | OK |
| 7 | +40 | OK |
| 8 | +40 | OK |

## Monte Carlo cross-checks (200000 rolls each)

| Figure | Exact | Monte Carlo |
|---|---|---|
| E[score] 1 dice | 25.000 | 24.997 |
| P(Purgatory) 1 dice | 0.500 | 0.499 |
| E[score] 3 dice | 75.000 | 75.018 |
| P(Purgatory) 3 dice | 0.125 | 0.125 |
| E[score] 6 dice | 150.000 | 150.019 |
| P(Purgatory) 6 dice | 0.016 | 0.016 |
| rate 2 dice | 43.750 | 43.792 |
| rate 4 dice | 99.219 | 99.278 |
| Spark rival loss, rival 2 | 19.722 | 19.680 |
| Spark rival loss, rival 4 | 29.252 | 29.310 |
| Hubris P(win) 3 vs 3 | 0.451 | 0.452 |
| Hubris P(win) 4 vs 5 | 0.347 | 0.346 |

## Assumptions made (every reading the rules leave open)

- Scoring, Purgatory and the escape as built (rules.gd score/settle): 4-6 score 10x face, all 1-3 is Purgatory, one 1-3 on the next roll frees you and its 4-6 score.
- A player's per-turn value on n dice is the long-run average of that two-state chain (free / Purgatory). The value of one more die is rate(n+1) - rate(n) a roll; a die gained or lost for R rounds is R times that.
- Purgatory's cost (for Whisper, Glance, Aura) is the chain's bias h_free - h_purg at that dice count. Purgatory's other costs (no buying, no abilities) are not priced.
- "Best moment" means used optimally after seeing the dice, averaged over random dice: Whisper takes the best swap, Glance the rival's highest die, Hubris is declared only when it pays, Feast gives the lowest scoring die. Abilities used only when they gain score 0 when they would lose.
- Rivals' last rolls are uniform random rolls of 2, 4 or 6 dice, one rival at a time (where several opponents show dice, Whisper, Glance and Spark do better than shown).
- A target who chooses (Strike, Deal) chooses the cheaper for them: the die if its loss over the loan (rounds x mv(their dice - 1)) is under the points; a rival on 2 dice must pay points.
- Entangling Allure: P(match) with each target picking one of their dice at random, given they share a value (Monte Carlo, 200k pairs). Targets who pick to avoid a match (any die value the other lacks) make it 0. A no-match swap changes dice in rolls already scored, so no one's points (rules.gd header); the swapped faces only change what Spark, Whisper and Glance can see later.
- A die Lust takes, a die Feast gives up, and a bought die are valued for 4 rounds in the per-Sin tables (7, 4 and 1 in C).
- Hubris's bar is the previous player's last roll on 2, 4 or 6 dice (0 when they were in Purgatory). The first player's bar of 50 is not tabled. A Purgatory roll under Hubris is neither won nor lost (scores 0, as without it).
- Spark of Rage rerolls the rival's highest die (a 6 before a 5); a hit on a Hubris-won roll (last_mult) is not priced.
- Superiority is priced as its cost; the attacker's 20 is listed as a rival loss though it only lands if Pride is attacked before Pride's next turn.
- Jealous Grasp is priced per copied ability; Envy can only copy what someone used this round. Glance (Tier 1) and Grasp (Tier 2) cannot both be used in one turn (one ability a turn).
- One ability a turn (0.27.0) is not priced as an opportunity cost: each cell is that ability alone against using nothing.
- The 1000 limit on Whisper, the final round, and Tier 2's 350 points are ignored (cells assume the ability is open).
- Free attacks (0.26.0) are priced at cost 0, as rules.gd cost_now does; their gains (Aura's +10, Bite's steal) are unchanged.
- The numbers are read from game/config.gd at run time (0.28.2 run: die 20, Cut a Deal 50, Allure 40; 0.29.0: 50, 10, 10). docs/step1-rules.md said Cut a Deal cost 70 until 0.29.0 fixed it.

# Deals: the smallest version worth a playtest

Status: paper design for Ben, 2026-11-28. Nothing built. It merges the trade proposed after the 0.24.0 sim with the Pact (`docs/pact-options.md`, Ben's rulings of 2026-11-26 and 27) into one mechanic. Rules it sits on: `docs/step1-rules.md`. Why: `docs/fun-brief.md`, moment 2 (promises made and broken). The gifts were cut because no playtest used them; they were one-way. This is two-sided, and the game carries it out.

Sim note (Stage 13f, 2026-12-13): the `deals=` and `pacts=` rows this page cites were removed from `sim/table_sim.gd`; they are in git up to `017e131`.

## The mechanic: Seal a Pact
In your Gambit Phase you can offer one Pact a turn to one other player. The offer is one screen with two parts:
1. **The promise (always).** "Neither of us uses an ability on the other until my next turn."
2. **The trade (optional).** One die for 1 round, for points: either "I give you a die for 1 round for N points" or "you give me a die for 1 round for N points". N is 20, 40 or 60.

The other player taps **Seal it** or **Refuse**. Seal it does both at once: the points move, the die goes over for 1 round (as Cut a Deal's die does now), and both rows show **BOUND TO PLAYER N** until the promise ends. Refuse: nothing happens.

- **The stake** is the Pact's perk and the Master's due, at Ben's numbers (Rising stakes, ruling 5): each partner gains 10 once, the partner at the start of their turn and the offerer when the promise ends kept (a perk at the start of the offerer's own turn would never come, since that is when the promise ends); a betrayer is caught on a 1 or 2 and then pays the partner 50 plus every perk point the Pact has paid them. Both rows show the stake as a number: "STAKE 60".
- **Betrayal:** using an ability on your partner while bound breaks the seal. One die, odds and both outcomes on screen before you commit. 3 to 6: the ability lands twice. 1 or 2: Forsworn, the ability does nothing (its cost is still paid and it counts as used), and the Master's due is paid. Either way the Pact ends, and everyone sees a "SEAL BROKEN" card and a line in the match log. Doubled and normal strength as ruled: Whisper of Desire two swaps (ruling 2), Entangling Allure normal strength (ruling 8).
- **The end:** the promise ends at the start of the offerer's next turn, or at a betrayal. A broken promise does not undo the trade: the die still comes back after its round.
- **Limits:** one Pact per player at a time; not with or by a player in Purgatory; a seller can never drop below 2 dice; no perk on 700 or more (ruling 3).

## Where it differs from docs/pact-options.md (Ben to rule)
1. **It lasts one round, not until broken or left.** Smallest version: the promise in the brief is "until my next turn". So leaving openly (rulings 4 and 7) is not needed and is left out. Each partner gets at most one perk, so the Master's due is 50 or 60.
2. **The trade is new.** The Pact doc has no trade. Here it rides in the same offer and the same Seal it tap, so there is one screen, not two.
3. **"Stake" means the Master's due, shown as a number.** Nothing is paid up front. If Ben wants a stake both players put down on sealing and lose on a caught betrayal, that is a different design.
4. **A trade alone, with no promise, is not offered.** One mechanic: every trade comes with the promise.

## What it touches
- **2 and 3 players:** the Pact is off at 2 (ruling 1) and at 3 (ruling 6), so the whole offer is off there. Ben to rule whether the trade alone should run at 2 and 3 (it is not two against one).
- **Superiority:** sealing and the trade are not targeting, so they do not fire it. A betrayal on an armed Pride still costs the betrayer 20, caught or not, as the Pact doc says.
- **"Not the same target twice running":** a betrayal is a use on that target, caught or not, so it counts.
- **The 1000 limit:** points from a trade, a perk or the Master's due are not a roll, so they could leave a player on 1000 or more before their own Fate Phase, and they would win after any roll that is not Purgatory. Proposal for Ben: a trade is refused if its points would take the receiver to 1000 or more (the same reading as Whisper's limit); the perk and the Master's due are not limited. The doubled Whisper keeps the limit on both swaps (ruling 2).
- **Spark of Rage** out of turn on a partner, and **Jealous Grasp** copying a targeting ability onto a partner, are betrayals like any other.
- **The supply** is empty by round 2 at 4 players (sim, 0.24.0). After that a trade is the only way a die changes hands for points.

## What the playtest should judge
- Is a Pact sealed in most matches, and is a trade inside it? (The Pact doc's pass mark: at least one Pact in most matches.)
- What share of Pacts end in betrayal? Pass: between a third and two thirds.
- Do players still talk, or does the button replace the talk?
- Does a leader hide behind a Pact? (One round at a time makes this smaller than in the Pact doc.)
- Is the offer quick: one screen, one tap to seal, under about 15 seconds?
- Are the trade prices (20, 40, 60) ever all used, or does everyone pick the same one?

## Sim: the leader's Pact, rows E and F (2026-11-28)
Why: in the smallest version only 5% of Pacts were broken; Pacts between non-leaders protect nothing. E: the leader may offer too, and pays a stake up front (30 or 60) that the partner keeps however the Pact ends; a betrayal lands the ability once, caught on a 1 or 2 as before (Master's due 50 plus perks). F: as E, with the Master's due 20 plus perks. Sim: `sim/table_sim.gd -- seats=4 pass=full deals=honest,opportunist,mixed pacts=small,E30,E60,F30,F60`, 4,000 matches a row, seeds 1 and 2, the 0.25.0 rules (end-of-round win). Raw: `build/sim_step1/pactEF_<seed>.txt`. The bot habits are as in Task 3: honest never breaks; opportunist breaks when its partner is on 850 or more and level or ahead, or when breaking is worth more than using the ability on someone else.

| Row | Pacts with the leader | Broken (opportunist) | Betrayer won / honest in the same spot won (mixed) | Lust (honest) |
|---|---|---|---|---|
| No deals | - | - | - | 56.7 / 58.3% |
| Smallest version | 0% | 8 / 7% | 2.6 / 2.8% vs 3.2 / 3.4% | 58.3 / 59.2% |
| E30 | 54-55% | 6 / 6% | 14.4 / 14.7% vs 11.3 / 11.7% | 46.6 / 48.1% |
| E60 | 51-52% | 6 / 6% | 19.3 / 20.7% vs 11.1 / 11.6% | 41.8 / 44.2% |
| F30 | 54-55% | 6 / 6% | 16.6 / 17.7% vs 11.9 / 11.6% | 46.6 / 48.1% |
| F60 | 51-52% | 7 / 7% | 19.9 / 21.3% vs 11.5 / 12.0% | 41.8 / 44.2% |

(Seed 1 / seed 2. Earlier, under the old win on the spot: row A Lust 55.9 / 55.8%, the smallest Honest row 52.4 / 54.0%.)

What it says:
- **No row lands betrayal between a third and two thirds.** With the leader in about half the Pacts, opportunists still break 6 to 7%. A betrayal that lands once is never worth more on points than using the ability on someone else, so the bots break only to stop a partner about to win; the stake and the due change what a betrayal costs, not how often that moment comes. Bots cannot answer this one: whether people break more when the partner is the leader is the playtest's question.
- **Where it does happen, betrayal pays now.** In E and F a betrayer wins 14 to 21% against 11 to 12% for an honest seat in the same spot (partner on 850 or more, level or ahead). In the smallest version it made no difference (about 3% both ways).
- **The leader's stake pulls Lust down.** Lust wins 42 to 48% with E or F against 57 to 58% without deals: the leader pays for protection, and the leader is most often Lust. F's lower due changes almost nothing beside E at the same stake; it only matters on the rare caught betrayal.
- With the leader allowed to offer, bots seal about 16 Pacts a match, against 10 in the smallest version. They accept every offer, which people will not.

Not decided: no row is chosen here. If Ben wants a sim answer before a playtest, a version where a successful betrayal is worth more than a normal use (lands twice, or takes the stake back) is the next row to try; in the smallest version (lands twice, non-leaders only) breaking was worth it on points but almost never came up.

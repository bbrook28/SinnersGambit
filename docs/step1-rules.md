# Step 1 rules: 2 to 4 players, one phone

Status: **Approved by Ben 2026-11-24.** Brief: `docs/fun-brief.md`. Build notes: `docs/step1-build.md`.
Sources: Ben's 2025 printed rulebook (`Sinners Gambit.pdf`, 21 pages), his rulings of 2026-11-24, and the Sin cards in the Google Doc rulebook. Where the PDF and the Google Doc differ, the PDF wins. The PDF has no Sin cards, so every ability below started as the Google Doc's, copied as written; Ben's later rulings, each dated below, changed some costs and numbers.

## The game
- **Goal:** 1000 points (Ben's ruling, 2026-11-25, a starting value under test; the rulebook's goal is 3000). **No win on the spot (Ben's ruling, 2026-11-28, in 0.25.0):** the match ends at the end of any round (after the last seat's turn) in which a player who is not in Purgatory is on 1000 or more; the highest such score wins; a tie goes to the later seat. If no one qualifies at the end of a round, play goes on. The same at 2, 3 and 4 players. Points reached any way count (a roll, an ability, The Vig). You cannot win while in Purgatory (Ben, 2026-11-24): a player in Purgatory at the end of the round is out of the running for that round. While someone qualifies, the screen shows FINAL ROUND and the score to beat; the match log records the final round, the win and the tie-break. Before 0.25.0 the first player to end a Fate Phase at 1000 or more, out of Purgatory, won at once; in the sim (4 players, bots, 4,000 matches, two seeds, `sim/table_sim.gd`, raw `build/sim_step1/seat025_<seed>.txt`) seat 1 won 30 to 31% and seat 4 17%; with this rule 22.6 to 23.6%, 26.5 to 26.7%, 27.1 to 27.6% and 23.0 to 23.6%; at 2 players seat 1 won 56 to 58% before and 48.8 to 49.9% now.
- **Players:** 2, 3 or 4, passing one phone; chosen on the How to play card before the first turn (Ben, 2026-11-26; it was 4 only). No bots. The rules are the same at every table size except the two readings under "Two players" below.
- **Dice:** each player starts with 3, and the shared supply starts with 6 spare dice at any table size (4 players: 18 dice in all). Ben's ruling, 2026-11-25: a seven-player table with the 27-dice box has 6 spare, and with 15 spare at a four-player table everyone bought dice freely and no one made a deal. A die costs 50 (Ben's ruling, 2026-11-29, in 0.29.0; it was 20). No one ever drops below 2.
- **Sins:** one each, shown to everyone. On the How to play card the players either pick them, the phone passed in seat order and each tapping a Sin no one has taken yet, or tap "Deal them out" for a random deal (Ben, 2026-11-26; it was the random deal only).
- **Start:** everyone at 0 points. Turns go round in seat order.
- **Points never go below 0.** A loss stops at 0, and you cannot pay a cost you do not have.
- **Last rolls stay on screen.** Each player's last roll stays shown until they roll again. Those are the dice other players' abilities see and act on.

## Your turn
**1. Fate Phase**
- Roll all your dice once. No reroll unless an ability gives one.
- A 4, 5 or 6 scores 40, 50 or 60. A 1, 2 or 3 scores nothing.
- **Purgatory:** if every die shows 1, 2 or 3, you score 0 and your turn ends.
- Otherwise add up your scoring dice and go on to the Gambit Phase.

**2. Gambit Phase**, in any order, as often as you like, then pass:
- **Talk.** Promises are not binding. Lying is allowed.
- **Use abilities:** one ability a turn in all (Ben's ruling, 2026-11-29, in 0.27.0; it was one Tier 1 and one Tier 2).
- **Buy a die:** 50 points from the supply (20 before 0.29.0), at most one die a turn (Ben's ruling, 2026-11-25). The die Gluttony buys back after Feast is that one die. You roll it from your next turn.
- **No gifts.** Giving points, lending a die and buying a die for another player were cut by Ben on 2026-11-26, after the 0.21.0 playtest, and with them the rule that a die bought for another player is extra. Deals are talk only.

## Purgatory
- While you are in Purgatory you cannot buy or use abilities.
- On your next turn, roll your dice as usual. One die showing 1, 2 or 3 frees you (Ben, 2026-11-29, in 0.26.0; it was two or more). None, and your turn ends with nothing scored, whatever the roll shows; you try again next turn.
- The escape roll is never checked for Purgatory. Once free, you score its 4s, 5s and 6s and play on into your Gambit Phase.

## Abilities
Tier 1 is open from the start. Tier 2 opens when you reach 350 points and stays open even if you drop below. Tier 3 is not in step 1. Cut a Deal costs 10 (Ben's ruling, 2026-11-29, in 0.29.0; it was 70 from 2026-11-25 and 50 from 0.26.0); what the target pays is still 50. A won Hubris scores the roll plus 80 (since 0.26.0; plus 50 from 2026-11-26), not the card's double (Ben's ruling, 2026-11-26, a starting value under test: with doubling Pride won 46% of sim matches at a five-Sin table, where a fair share is 25%). A Whisper of Desire swap is refused if it is what takes the player to 1000 or more (Ben's ruling, 2026-11-26, after the 0.19.0 playtest: swaps were pushing players over the goal at the climax; in the sim 41% of Lust's wins came that way). A roll that reaches 1000 without the swap can still be swapped. Since 0.25.0 a swap no longer wins on the spot, but the limit stays exactly as built (Ben, 2026-11-28). A Whisper copied by Jealous Grasp is refused the same way (Ben confirmed, 2026-11-26).

**Green-Eyed Glance (Ben's ruling, 2026-11-26, after the 0.20.0 playtest: Envy won on 1050 in round 6 with the others on 630 to 670).** The copied number stands in for one of Envy's dice, which is not rolled; it was an extra die. And it cannot be used on two of Envy's turns running, at any table size: after a use it is refused on Envy's next turn and open again on the one after. Jealous Grasp cannot copy it, as before (it works before the roll). Sim, bots, four players, full and lean pass: Envy won 75.5% and 66.8% of matches as first written, 38.4% and 27.7% with this; a fair share is 25%. A starting value under test.

**Feast (Ben's ruling, 2026-11-26, after the 0.21.0 playtest).** Feast gains 120, not 150, and cannot be used on two of the player's turns running, at any table size: after a use it is refused on their next turn and open again on the one after. A Feast copied by Jealous Grasp follows the same rest: Envy cannot Feast on two of Envy's turns running. Sim, bots, four players, 20,000 matches a row on two seeds, full and lean pass: Gluttony won 24.4% and 37.8% of matches at 150 with no rest, 23.5% and 25.0% with this; a fair share is 25%. Feast was 60% of the points Gluttony gained before and is 41% with this. The rest is what closes the gap between the two passes; 120 with no rest gave 15.6% and 26.0%. A starting value under test: if Feast still runs away, 100 with the rest (18% in both passes); if Gluttony feels dead, 150 with the rest (31% and 34%). Raw reports: `build/sim_step1/out/feast2/`.

**0.27.0 (Ben's ruling, 2026-11-29):** one ability a turn in all, before or after the roll: a Jealous Grasp copy is that one, buying a die is not an ability, and Wrath's Spark of Rage on another player's turn is not Wrath's turn and does not count. Entangling Allure only on two players who share a die value (pairs with none are greyed out; with no pair the button is off and says why). Green-Eyed Glance takes the highest die shown for you; in Purgatory it can be used and takes a low die (1-3). No lock at 1000 (simmed as rule b and dropped). Sim, 4 players, bots, two seeds (`sim/table_sim.gd -- attack=weigh r27=1 lock=0`, raw `build/sim_step1/s027acd_<seed>.txt`): Sins 17.3 to 32.6%, seats 20.6 to 28.9%, 8.4 rounds; the two hairline misses were accepted as noise. On screen: a bought die shows on its owner's card at once, greyed and marked "next turn"; after every ability a full-screen result card says who used what on whom and what changed, and a tap closes it.

**The 0.26.0 set (Ben's ruling, 2026-11-29, from the balance sim's "numbers + Whisper rest" round 3; 4 players, weighing bots, every Sin 22.6 to 30.7%, 8.5 rounds; `sim/table_sim.gd`, raw `build/sim_step1/bal3w_<seed>.txt`):** Vengeful Strike, Lethargic Aura, Superiority and Voracious Bite cost nothing in the final round, and for a player within 150 points of the leader who is not the leader (a player tied for the most points is a leader); the button says FREE and the match log "(free)". Cut a Deal is never free. Whisper of Desire is not used on two turns running (a copy by Jealous Grasp rests the same way, as a copied Feast does). One die showing 1, 2 or 3 frees you from Purgatory. Cut a Deal 50 (was 70), Feast 90 (was 120), Slow Drip under 120 (was 60), a won Hubris 80 more (was 50), Jealous Grasp 20 (was 30). Sim for the set: about 4.6 attacks a match in the last third (0.57 a player a round), 1.08 turns in Purgatory a visit. The older rulings below give the values they set at the time.

**0.29.0 (Ben's ruling, 2026-11-29, from `docs/ability-audit.md`):** a die costs 50 (was 20: a die scores about 25 a roll, so at 20 it paid for itself in one roll and every early buy was automatic); The Vig still pays Greed 20 of it. Cut a Deal costs 10 (was 50: the target always gave a die for one round, worth about 25, so a Deal lost Greed about 25). Entangling Allure costs 10 (was 40). Rejected: a smaller Hubris reward and a wider Slow Drip. Left as they are: a free Lethargic Aura's +10 and the Feast and buy loop. Open questions for Ben are in `docs/balance-audit.md`. Whisper of Desire takes the best swap for you (your lowest die for the target's highest it may take); you choose only whose die.

**0.30.0 (Ben, 2026-11-29):** the Sin cards are reworded (`docs/layout-audit.md`, section 6) with no rule change; the table above has the new words. Where a card said something the code did not do, the words now say what the code does: Superiority costs 40 to arm until Pride's next turn; Hubris beats the previous player's last roll; Jealous Grasp copies Spark of Rage, Whisper of Desire, Feast or (when it paid out) Slow Drip, since Envy's last turn. Spark of Rage and Feast pick their die for the player (Spark the target's 6, else their 5; Feast your lowest 4, 5 or 6), as the cards now say; Ben to confirm in play.

**Once a turn (Ben's ruling, 2026-11-25):** every ability can be used at most once per turn by the player whose turn it is. The passive abilities (The Vig, Slow Drip) are unchanged. "Not the same target twice running" still holds.

| Sin | Tier 1 (free) | Tier 2 |
|---|---|---|
| Wrath | **Spark of Rage:** Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round. | **Vengeful Strike (50):** The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running. |
| Greed | **The Vig:** Always on. When another player buys a die, 20 of its price goes to you. | **Cut a Deal (10):** The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running. |
| Lust | **Whisper of Desire:** Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running. | **Entangling Allure (10):** Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them. |
| Envy | **Green-Eyed Glance:** Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running. | **Jealous Grasp (20):** Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running. |
| Pride | **Hubris:** Declare before you roll. If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50. | **Superiority (40):** Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20. |
| Gluttony | **Feast:** Your lowest 4, 5 or 6 goes to the pot and you gain 90. Not two turns running. | **Voracious Bite (20):** Steal 20 from a player. Not the same player twice running. |
| Sloth | **Slow Drip:** Always on. When your roll scores under 120 and you are not in Purgatory, gain 40 more. | **Lethargic Aura (30):** On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10. |

How five of them work on one phone:
- **Wrath's Spark of Rage.** Every other player's roll result that has a 5 or 6 shows a Spark of Rage button; a roll with no 5 or 6 shows none, and on Wrath's own turn the ability button is not shown while no other player's roll has one (Ben, 2026-11-26). Wrath calls it out loud and taps it, at most once a round. The phone is not passed to Wrath and there is no hidden prompt: everyone is in the same room.
- **Lust's Whisper of Desire.** A die whose swap would be what takes Lust to 1000 is switched off and marked "to 1000"; if every swap would, the Whisper button is switched off with the reason. The match log says which swaps were refused on that roll (Ben, 2026-11-26).
- **Pride's Hubris.** "The previous player's total" is the points the player before you scored on their last roll (0 if they were in Purgatory). The 50 is for the roll, not for each die: if Spark of Rage rerolls a die of a won Hubris roll, the die's change counts once and the 50 stays.
- **Pride's Superiority.** Pride pays 40 in their own Gambit Phase to arm it until their next turn.
- **Lust's Entangling Allure.** The phone is passed to each chosen player in turn; each taps one die from their own last roll with the screen showing nothing to the others; then both picks are shown together. "Match" means the two dice show the same number. Nothing else about it changes.

## Two players
Ben's rulings, 2026-11-26. Everything else is as above: 3 dice each and 6 spare (12 dice in all), first to 1000, Hubris against the other player's last roll, and Green-Eyed Glance and Feast not on two of your own turns running.
- **"Not the same target twice running"** (Vengeful Strike, Cut a Deal, Voracious Bite) and Jealous Grasp's "not the same one twice running": with one opponent there is no one else to choose, so it means not on two of your turns running. After a use it is refused on your next turn and open again on the one after. At 3 or 4 players it is as before: refused until you choose another target.
- **Entangling Allure:** Lust is one of the two. Lust picks one die of their own last roll in secret, then the phone goes to the other player, who picks one of theirs. Match: Lust takes the other player's die, to keep (nothing is taken from a player on 2 dice). No match: the two dice swap. Only the other player counts as targeted.
- The Sin cards for these five abilities have their own words at a two-player table (`TWO` in `game/sins.gd`).
- Not measured: the sims so far were at four seats.

A die taken by an ability stays away for as long as its card says (Wrath 2 full rounds, Greed 1 full round), not the PDF's "until the owner's next Fate Phase".

## Not in step 1
Tier 3 abilities, the chain multiplier, bets, the Master's call, comeback offers, temptations, marks, claims, bots, new art.

## Known risks
- The ability numbers come from the Google Doc, where a die cost 100; the PDF prices a die at 20. So some abilities are stronger than either edition intended. Feast was the clearest case (gain 150, then buy the die back for 20) and was changed on 2026-11-26, above.
- In the Feast sim Lust won 44% to 64% of matches and Envy 27% to 41% in every row, at a four-player table dealt from all seven Sins. Not addressed in 0.22.0.

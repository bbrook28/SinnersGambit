# Balance: open rules calls for Ben

A running list of rules questions for Ben to decide. Nothing here is to be built until Ben rules on it. Evidence cites `docs/ability-audit.md` (cells are net own points for one use) or a playtest log line.

## Open

1. Attacks never pay their user (Spark, Strike, Aura, Superiority, Bite). In 4 players, hurting one rival helps the other two as much as the attacker. Wrath has only attacks.
   - Evidence: audit, Wrath: Spark 0 at every dice count, Vengeful Strike -50 paid and 0 free; Lethargic Aura -20 paid; Superiority -40 paid; Voracious Bite 0 paid.
   - Status: OPEN
2. Superiority costs 40 to take 20 off an attacker.
   - Evidence: audit, Pride: Superiority paid -40 at every dice count; the attacker loses 20 only if Pride is attacked before Pride's next turn.
   - Evidence, 0.30.0 playtests (Ben, 2026-11-29): never used in two matches. It costs 40, and it pays back only if someone uses an ability on Pride before Pride's next turn, and then only 20.
   - Question for Ben: cheaper, a bigger loss for the attacker, or a payout that does not need Pride to be targeted? No number changed.
   - Status: OPEN
3. Allure: targets can always avoid a match, and a no-match swap moves no points.
   - Evidence: audit, Lust: Entangling Allure with targets who avoid a match -10 at the 0.29.0 cost (it was -40); a swap changes dice in rolls already scored (rules.gd header).
   - Status: OPEN
4. Feast + buy-a-die loop: +38 every other turn at die_cost 50, and it is the only way Gluttony's kit works.
   - Evidence: audit, E (0.29.0): buy + Feast +38 at 4 dice; Feast without the buy back -10 to -22 with 4 rounds left.
   - Evidence, 0.30.0 playtests (Ben, 2026-11-29): Feast was used once in two matches. It gains 90, but the die it gives up costs 50 to buy back and the turns played a die short cost about 25, so it nets about +15 if the die is bought back at once.
   - Question for Ben: is Feast worth its die, or does it need more than 90 (or a cheaper way back to the die)? No number changed.
   - Status: OPEN
5. Free Aura still pays +10 (rules.gd:814).
   - Evidence: 0.28.2 log: free Lethargic Aura took Sloth from 460 to 470 in R4; `game/rules.gd:814` adds `aura_gain` whatever the cost.
   - Status: OPEN
6. Early die buys are automatic at any flat price; only the 6 spare dice limit them.
   - Evidence: audit, Everyone: Buy a die with 7 rounds left +125 to +152 at 50 (it was +155 to +182 at 20).
   - Status: OPEN
7. Purgatory mostly hits players already short on dice (about 1 in 4 rolls on 2 dice, 1 in 30 on 5).
   - Evidence: audit, A: P(Purgatory) 0.250 on 2 dice, 0.031 on 5.
   - Status: OPEN
8. Hubris swings on the bar: hot against a 2-dice bar, dead at 1 or 2 dice against a 6-dice bar. Rejected a reward cut; odds display planned in the layout phase.
   - Evidence: audit, Pride: Hubris against a 2-dice bar +57 to +74 at 5 to 8 dice; against a 6-dice bar +1 and +3 at 1 and 2 dice.
   - Status: OPEN
9. Slow Drip fades to +5 at 8 dice. Rejected a buff after Sloth won the 0.28.2 match.
   - Evidence: audit, Sloth: Slow Drip +29 at 2 dice, +12 at 6, +5 at 8.
   - Status: OPEN

10. Spark of Rage and Feast pick the die for the player in 0.30.0 (Spark rerolls the target's 6, else their 5; Feast gives your lowest 4, 5 or 6). These are always the best picks, so no value is lost, but the player no longer chooses. Ben to confirm in play.
   - Evidence: 0.30.0 build; the cards say so.
   - Status: OPEN

11. The Vig paid Greed 140 from 7 buys in the 0.30.0 playtests (Ben, 2026-11-29), on top of Cut a Deal, and Greed won both matches.
   - Evidence: 0.30.0 playtest logs: 7 dice bought by other players, 20 each to Greed (`vig` 20 of the 50 a die costs, `game/config.gd:24`).
   - Question for Ben: with Cut a Deal now at 30, does The Vig still need a change (less than 20 a buy, or only once a round)? No number changed.
   - Status: OPEN

## Open calls for Ben (review round 4, not built)

Each item says what the code does at 63bd3b6 (line numbers as in the working tree), then the question. Nothing here is to be built until Ben rules on it.

- F3 Vengeful Strike when the target is short. The target may choose "lose 50" with fewer than 50 points and loses only what they have, because points stop at 0 (`game/rules.gd:731`, `add_points` at `game/rules.gd:369`). Strike refuses only the die choice when the target has no spare die (`game/rules.gd:581-582`). Cut a Deal refuses "pay 50" when the target is short (`game/rules.gd:589`). Should a short target be made to lend the die, as Cut a Deal does?
- F4 Whisper of Desire leaves the target's score alone. Lust's lower die goes into the target's last roll (`game/rules.gd:741`) and no points change for the target, so the dice shown under their name no longer add up to what they scored. Is that fine, or should their score follow their dice, or the screen say why it does not?
- F5 Entangling Allure. A no-match swap changes the two dice in rolls already scored and moves no points (`game/rules.gd:770-771`). A match takes the die for good, with no loan and no return (`game/rules.gd:761-768`); the card says only "you keep one of those dice" (`game/sins.gd:14`). Should the card say "for good", and is a swap that moves no points worth 10?
- F7 The Vig while Greed is in Purgatory. It pays only a Greed who is not in Purgatory (`game/rules.gd:257`). The card says "Always on" and does not say so (`game/sins.gd:10`). Add it to the card, or let The Vig pay in Purgatory?
- F8 Lethargic Aura on a player in Purgatory. Nothing stops it (`game/rules.gd:523` checks only the user, and a player in Purgatory can be a target, `game/rules.gd:10`). The slowed die is rolled twice and the lower kept (`game/rules.gd:179`), and one low die frees a player (`game/rules.gd:206`), so the Aura makes their escape more likely: on 3 dice from 87.5% to 93.75%. Refuse it on a player in Purgatory, or leave it?
- F9 Hubris's bar. It is the last score of the player before (`game/rules.gd:153`), which is 0 after a player who was in Purgatory (`game/rules.gd:210`, `game/rules.gd:229`). A tie loses: the roll must be higher (`game/rules.gd:218`). "The first roll of the match must beat 50" applies only to the match's first turn (`game/rules.gd:154`); later first-round players face the roll before theirs. Is a bar of 0 wanted, should a tie win, and is the 50 only for seat 1 right?
- The final round can switch off. Whether the round is the final round is worked out from the scores each time (`final_leader`, `game/rules.gd:298-306`): if the only player on 1000 or more drops under it before the round ends (an attack such as Spark of Rage, Strike or Bite, or their own spending on a die or a paid ability), FINAL ROUND goes away, the free attacks stop being free (`game/rules.gd:282`), and at the end of the round no one wins (`game/rules.gd:340-341`). Is that wanted, or should the final round, once begun, always end the match?

## Decided

- 0.29.0 (Ben, 2026-11-29): a die costs 50 (was 20). Audit: Buy a die with 4 rounds left, 4 dice, +82 to +52; the Feast loop +66 to +38.
- 0.29.0 (Ben, 2026-11-29): Cut a Deal costs 10 (was 50). Audit: rival on 4 dice, -24 to +16; rival on 2 dice, +0 to +40.
- After the 0.30.0 playtests (Ben, 2026-11-29): Cut a Deal costs 30 (was 10). Greed won both 0.30.0 matches; 6 Deals, Greed +190, the others -250. What the target pays (50) and the loan (1 turn) are unchanged.
- 0.29.0 (Ben, 2026-11-29): Entangling Allure costs 10 (was 40). Audit: random picks, rivals on 4 dice, -22 to +8.
- Rejected (Ben, 2026-11-29): Hubris reward 80 to 60. Hubris stays as it is (see 8).
- Rejected (Ben, 2026-11-29): Slow Drip under 120 to 160. Slow Drip stays as it is (see 9).

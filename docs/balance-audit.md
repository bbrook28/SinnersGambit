# Balance: open rules calls for Ben

A running list of rules questions for Ben to decide. Nothing here is to be built until Ben rules on it. Evidence cites `docs/ability-audit.md` (cells are net own points for one use) or a playtest log line.

## Open

1. Attacks never pay their user (Spark, Strike, Aura, Superiority, Bite). In 4 players, hurting one rival helps the other two as much as the attacker. Wrath has only attacks.
   - Evidence: audit, Wrath: Spark 0 at every dice count, Vengeful Strike -50 paid and 0 free; Lethargic Aura -20 paid; Superiority -40 paid; Voracious Bite 0 paid.
   - Status: OPEN
2. Superiority costs 40 to take 20 off an attacker.
   - Evidence: audit, Pride: Superiority paid -40 at every dice count; the attacker loses 20 only if Pride is attacked before Pride's next turn.
   - Status: OPEN
3. Allure: targets can always avoid a match, and a no-match swap moves no points.
   - Evidence: audit, Lust: Entangling Allure with targets who avoid a match -10 at the 0.29.0 cost (it was -40); a swap changes dice in rolls already scored (rules.gd header).
   - Status: OPEN
4. Feast + buy-a-die loop: +38 every other turn at die_cost 50, and it is the only way Gluttony's kit works.
   - Evidence: audit, E (0.29.0): buy + Feast +38 at 4 dice; Feast without the buy back -10 to -22 with 4 rounds left.
   - Status: OPEN
5. Free Aura still pays +10 (rules.gd:779).
   - Evidence: 0.28.2 log: free Lethargic Aura took Sloth from 460 to 470 in R4; `game/rules.gd:779` adds `aura_gain` whatever the cost.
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

## Decided

- 0.29.0 (Ben, 2026-11-29): a die costs 50 (was 20). Audit: Buy a die with 4 rounds left, 4 dice, +82 to +52; the Feast loop +66 to +38.
- 0.29.0 (Ben, 2026-11-29): Cut a Deal costs 10 (was 50). Audit: rival on 4 dice, -24 to +16; rival on 2 dice, +0 to +40.
- 0.29.0 (Ben, 2026-11-29): Entangling Allure costs 10 (was 40). Audit: random picks, rivals on 4 dice, -22 to +8.
- Rejected (Ben, 2026-11-29): Hubris reward 80 to 60. Hubris stays as it is (see 8).
- Rejected (Ben, 2026-11-29): Slow Drip under 120 to 160. Slow Drip stays as it is (see 9).

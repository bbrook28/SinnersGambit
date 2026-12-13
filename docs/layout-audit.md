# Layout audit (0.29.0) and the mock for 0.30.0

Phase 3a, for Ben's OK before anything is built. No game code changed. The mock is `docs/layout-mock/mock.html`, written by `python3 tools/gen_mock.py` from one game state so every score adds up (round 4, then round 5), with the real window art and the game's own fonts and colours. `node tools/render_mock.js` renders each phone to `docs/layout-mock/<screen>.png` and checks each one: nothing outside the safe area, nothing cut off or running into the bottom button, no Garamond under 16, and the active panel and buttons at the same height on the turn and armed screens. `docs/layout-mock/sheet.png` has all ten screens, 3 across. Each phone is 393 x 852 pt (an iPhone 15) with the safe area shaded: 59 pt at the top, 34 pt at the bottom.

## 1. The turn screen today

What the active player needs: every second (E), sometimes (S), never on this screen (N).

| Element | Need | Note |
|---|---|---|
| Top bar: ROUND n · GOAL 1000 | S | The goal never changes in a match. |
| Log button | S | For bug reports and disputes. |
| Menu button | S | Restart, Sin selection, main menu, How to play. |
| FINAL ROUND · BEAT n banner | E in the final round | Gone otherwise. |
| Three rival windows with plates (name, score) | E | The art, and who leads. |
| Rivals' last rolls as small dice | S | Matter only when an ability looks at them (Spark, Whisper, Glance, Allure, the Hubris bar). |
| Rival status words (Armed, Lethargic, 1 taken) | S | |
| Wrath's Spark button under Wrath's window | S | Only for Wrath, on another's turn. |
| Active panel: own window | E | Who you are. |
| Name, "Sin · your turn" | E | |
| Score | E | |
| Short roll note ("Feast +90") | S | |
| Gold line: +90 THIS ROLL / 3 DICE READY / IN PURGATORY | E | |
| Own dice, up to 72 pt | E | |
| Hint line ("Use 1 ability, or end your turn.") | S | Useful on early turns, noise later. |
| Buy die button (cost or the reason it is off) | E | |
| The Sin's two ability buttons (name and one short line) | E | The short line says the cost or the reason, never the outcome. |
| Primary button (Roll / End turn) | E | |
| Pot (spare dice) | N | Not on screen at all today. It should be always on. |

### Taps and screens from the ability tap to back on the turn screen (0.29.0)

| Ability | Taps | Screens |
|---|---|---|
| Buy a die | 1 | 0 |
| Hubris, Green-Eyed Glance | 2 | 1 (the result card) |
| Superiority | 2 | 1 |
| Feast | 3 | 2 (the die page, the result card) |
| Voracious Bite, Lethargic Aura | 3 | 2 (target rows, the result card) |
| Whisper of Desire | 3 | 2 |
| Spark of Rage | 3 | 2 (dice rows, the result card) |
| Vengeful Strike, Cut a Deal | 4 | 3 (target rows, the target's choice with the phone passed, the result card) |
| Jealous Grasp | 2 more than the copied ability | 1 more |
| Entangling Allure | 9 to 10 | 7 (two target taps and Entangle, pass, pick, lock, pass, pick, lock, maybe Take, the result card) |

Every ability but Buy leaves the turn screen. In the mock, every ability but the secret picks stays on it: Bite is 2 taps and 0 screens (tap Bite, tap a window).

## 2. Six shipped games

What stays on screen, what sits behind a tap, how a roll or score is staged, what is embellished. These are from playing them; the times are estimates by eye, not measured.

| Game | Always on | Behind a tap | How a roll or score is staged | Embellished | Transitions |
|---|---|---|---|---|---|
| Balatro (mobile) | Your hand, the jokers, the score, chips x mult, hands and discards left, money | Card and joker details (tap or hold), the deck, run info | Card by card: each scoring card lifts and adds its chips with a number pop, then each joker fires in turn, then the total counts up | Wobbling cards, a CRT shimmer, the score on fire on big hands, screen shake | About 0.2 to 0.4 s a scoring step at normal speed (faster with game speed); the blind screen slides in about 0.5 s |
| Marvel Snap | Your hand, energy, the turn counter, the three locations with each side's power | Card text (tap and hold), location text, the snap and retreat buttons | Cards reveal one at a time, each with a short beat; power numbers tick to the new total; the location changes colour to the winner | Card frames and 3D cards, a slam on reveal for big cards | About 0.5 to 1 s a reveal; a turn's reveals take a few seconds |
| Dicey Dungeons | Your dice, your equipment cards, both health bars | Card text by hovering or holding | Dice drop into the tray; you drag a die onto a card, the card fires, damage pops over the enemy | Bouncing dice, the enemy flinching | Under 0.5 s a step |
| Monopoly GO | The board, the big Roll button, dice left, money | The shop, events, albums | The two dice roll big in the middle, the token hops tile by tile, rewards fly from the tile to the counters in the corner | Coins and stickers fly to their counter and the counter bumps | About 1 s a roll, about 0.6 s for a reward to fly |
| Ludo King (pass-and-play) | The whole board; each player's dice sit in their own corner | Settings, emotes | The die rolls in the active player's corner; tokens you can move bounce until tapped | Tokens hop square by square | About 0.8 s a roll, short hops |
| Ticket to Ride (pass-and-play) | The map, the face-up cards, scores round the edge | Destination tickets, the player's hand on their turn | Claimed routes fill in with the player's trains, the score marker moves | Trains placed one by one | A hand-off screen hides the hand between players |

What they share, and what we take:
- The active player's own pieces sit at the bottom, under the thumb; everything else is above, smaller, and still shown off (Balatro, Snap, Dicey).
- An effect plays where it lands: the number pops over the thing it changed (Balatro, Dicey, Snap). Nobody uses a full-screen result card for a small move.
- Anything that moves between places travels there, and the counter it lands on bumps (Monopoly GO's coins, Snap's power).
- Rules text is behind a hold or a tap; the button or card itself carries the number you need.
- Pass-and-play games hide only what is secret (Ticket to Ride's hand); the rest stays on one shared screen.

## 3. Always on, on tap, embellished

### Turn screen
- Always on: the top bar (round, goal, the pot with its count, Log, Menu); the FINAL ROUND banner when it applies; the three rival windows with name and score plates and their last rolls as small dice; your window, name, score and roll value; your dice; Buy a die and your Sin's abilities, each with its live outcome; the primary button.
- On tap: Sin cards (tap any window, as now); the match log; the Menu.
- Embellished: dice drop into the tray and settle; the roll value counts up from 0; a scoring die lifts as it counts; the leader's window has a gold rim; points that change pop over the window they changed, gold or red.

### An ability in use (no new screen)
- Arming moves nothing. Each rival has a fixed space under its plate (48 pt) for its last roll or one short reason ("Hit last time", "Armed", "1 die out"), so the active panel and the buttons sit at the same height whether an ability is armed or not.
- First tap arms, and the armed button says in words what a second tap on it does. Targeted abilities (Spark, Strike, Deal, Whisper, Allure, Bite, Aura, a Grasp copy of one) read "Cancel"; targets that can be picked get a gold ring and a badge with their outcome (Bite, which costs 20 and steals 20: "you 0, P2 -20"; on an armed Pride: "you -20, P4 -20"), those that cannot are dimmed with the reason under the plate, and a tap on a window fires. The bottom button says "Tap a window to bite" and is off until then.
- Hubris and Glance work on the roll: when armed, the ability button reads "Cancel" and the bottom button reads "Roll with Hubris" (or "Roll with Glance") with the odds line under it ("Beat 170: about 19%. Win +80, lose: 0."). Feast and Superiority keep "Confirm" plus the name on their own armed button, with the outcome, and a separate Cancel beside it.
- Vengeful Strike and Cut a Deal: the target's two choices appear on the target's window, each at least 44 pt tall (`strike.png`: "Lose 50" and "Lend a die, 2 turns"); the target taps one, or says it and the player holding the phone taps it.
- The result plays on the window it hit: the number pops there, the window flinches, the score ticks. The result card from 0.27.0 goes away; the log keeps the sentence.
- Secret picks (Entangling Allure) still pass the phone, as now.

### Purgatory
- Always on: the dice, lit red one by one; your window darkened in the dark red frame; the PURGATORY line; one sentence on how to get out; End turn.
- Embellished, in order (about 1.3 s, every tap still works at once): the dice land (0.3 s); each low die gets a red ring, one after another (0.15 s each); the window darkens and its frame turns dark red (0.4 s); PURGATORY drops in (0.3 s). The escape roll plays it backwards: the low die that frees you is lit gold first.

### A die that moves
- A die taken by Allure, lent by Strike or Deal, given up by Feast, or bought flies as a small die along a short arc from where it was to where it goes (a window, your tray, or the pot), about 0.5 s; the pot or the window it lands on bumps and its count changes as it lands. The pot is always on screen in the top bar.
- A borrowed die sits in the borrower's tray ringed in the lender's colour, with a tag naming the lender and the turns left ("P2 · 1 MORE"), and one line under the tray says when it goes back. The lender's window shows "1 die out" under the plate (`loan.png`).

### Pass the phone (between turns)
- Always on: the next player's window large, their name and score, one line, the big button. Log and Menu stay.
- On tap: Test notes (while it is on).

### Sin pick
- Always on: all seven windows (4 across), a taken one dimmed with who took it; the window tapped has a gold ring and its two abilities below at reading size (Garamond 17, never under 16); the primary button "Take Lust".
- Today the picker has no art and its ability text is about 12 pt.

### Title
- The host (the Master with the fiddle, `assets/icons/splash_bg.png`) is animated in the engine from that one picture, at 60 FPS: a slow breathing scale (1.00 to 1.015 and back over about 8 s), a light shimmer that drifts across the gold (a shader), and a few slow dust motes in front (particles). Nothing jumps; nothing loops faster than every 6 s. The picture has no separate layers, so the bow and the arm cannot move without new art.

## 4. How the mock meets each point of Ben's brief

| Ben's point | Where in the mock |
|---|---|
| Your dice, roll value and choices front and centre; everything else stripped back | `turn.png`: the dice at 58 pt, +150 at 54 pt in gold, three ability rows and End turn at the bottom. No hint line in round 4 (it would say nothing new); the roll note and status words are gone or folded into the buttons. |
| The art and the other players still shown off | Three rival windows at 104 x 133 pt across the top, your own at 92 x 118. |
| Using an ability never leaves the turn screen | `armed.png` (Bite armed, rival windows are targets; nothing moves), `result_bite.png` (the -20 on Player 2's window; Gluttony stays on 780: paid 20, took 20) and `strike.png` (the target chooses on their window). One ability a turn: `result_feast.png` is the other choice for the same turn, not a second ability. |
| You know what an ability will do before using it | Every ability row shows its live outcome ("+90, your 4 goes to the pot", "pay 20, take 20 from a player", "-50, 6 dice next turn"); armed targets show "you 0, P2 -20" and, on an armed Pride, "you -20, P4 -20". `hubris.png`: "Roll with Hubris" with "Beat 170: about 19%" (the exact chance for 5 dice, from `tools/ability_audit.py`). First tap arms, second fires. |
| Purgatory animated, the offending dice lit first | `purgatory.png` is the last frame; the order and times are in section 3. |
| A stolen or returned die travels; the pot always on screen | `result_feast.png`: the fed 4 flies to the pot, which reads POT 7 and glows; `loan.png`: the borrowed die is tagged with its lender and turns left. The pot is in the top bar of every screen. |
| The title host animated in engine, slow, smooth, 60 FPS | Section 3, Title. Not drawn in the mock (it moves). |
| Fonts as now; the safe area respected | Cinzel Bold for names, numbers, dice and buttons; EB Garamond 16 to 17 for sentences; nothing in the shaded safe area. |
| The Sin pick screen shows off the windows | `pick.png` (Lust) and `pick_envy.png` (Envy, the longest card texts): the proposed Glance and Jealous Grasp words at Garamond 17 fit with no scrolling, nothing cut off and nothing in the safe area. |
| The phone passed hand to hand, the active player holding it | Everything you tap is in the bottom half, under the thumb; the rivals are at the top, for looking and for targets. Nothing needs the phone put down. |

## 5. Wording slips (listed, not fixed)
- Superiority's card says "Passive" but it costs 40 to arm and is a button.
- Superiority's card says "the first time you are targeted each round"; the code arms it until Pride's next turn and it fires once (`game/rules.gd` `_targeted`).
- Hubris's card says "Beat the previous player's total"; it is their last roll's score, not their total.
- Entangling Allure's card says "Match: you take one" and does not say the die is kept for good.
- `docs/step1-rules.md`, Gambit Phase: "one Tier 1 and one Tier 2 a turn" is out of date since 0.27.0 (one ability a turn).
- `docs/step1-rules.md`, Abilities: "A won Hubris scores the roll plus 50" is out of date since 0.26.0 (80).
- `game/rules.gd:229` comment: Slow Drip "under 60"; it is under 120 since 0.26.0.
- How to play says "On a later turn" for getting out of Purgatory; it is the next turn.
- How to play does not say that Tier 2 opens at 350 points, though the buttons do ("At 350").

## 6. Card text: proposed rewrites (not applied)

Each card in `game/sins.gd`, checked against what `game/rules.gd` does and against the human-writing skill. No rule changes: where a card says something the code does not do, the new words say what the code does, and the Why column says so. Proposed only; nothing is changed until Ben approves.

| Card | Now | Proposed | Why |
|---|---|---|---|
| Spark of Rage | Make a player reroll one die showing 5 or 6. If it comes up 1-3 they score 0 for it and lose 10. | Pick a 5 or 6 in another player's roll. They reroll it. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round. | "it" could be the die or the roll. "Once a round" is the rule (rules.gd: spark_used) and is not on the card. |
| Vengeful Strike | Target chooses: lose 50, or give you 1 die for 2 full rounds. Not the same target twice running. | The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running. | "Target" is game jargon. "2 full rounds" is your next 2 turns in code (a loan ends after the taker's 2 turns); "lend" says the die comes back. |
| The Vig | Passive. When an opponent buys a die, 20 of its price goes to you. | Always on. When another player buys a die, 20 of its price goes to you. | "Passive" is jargon; the buttons already say "Always on". |
| Cut a Deal | Target chooses: pay you 50, or give you 1 die for 1 full round. Not the same target twice running. | The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running. | As Vengeful Strike. |
| Whisper of Desire | Before scoring, swap one of your dice with a higher die of another player's. Not if the swap is what takes you to 1000. Not on two turns running. | Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running. | Says what 0.29.0 does (Rules.whisper_best): lowest for highest, except when that swap would reach 1000; then the next best allowed swap is made. |
| Entangling Allure | 2 players who share a value each secretly pick 1 die. Match: you take one. No match: they swap. | Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them. | "Share a value" is unclear, and "you take one" does not say the die is yours for good (rules.gd: no loan). "Same number" is used only for the roll; the picks "match". |
| Green-Eyed Glance | Before you roll: one of your dice is not rolled and shows an opponent's highest die (in Purgatory, a low one). Not on two turns running. | Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running. | "A low one" is the game's word. Code: only other players' dice (rules.gd glance_pick), refused when none shows a 1-3. |
| Jealous Grasp | Copy any Tier 1 ability used this round. Not the same one twice running. | Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running. | "Any" is wrong: Hubris, Glance and the Vig cannot be copied (sins.gd GRASP_OK). The window is since Envy's last turn, not "this round" (rules.gd grasp_seen). Slow Drip counts only when it paid Sloth (rules.gd settle logs it then); the copy pays Envy 40 if Envy's own roll scored under 120. |
| Hubris | Before you roll, declare. Beat the previous player's total and score 80 more for the roll; fail and it is 0. First player must beat 50. | Declare before you roll. If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50. | "Total" reads as their points; it is their last roll's score (rules.gd hubris_target). |
| Superiority | Passive. The first time you are targeted each round, the attacker loses 20. | Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20. | It is not passive: it costs 40 and is a button. It lasts until Pride's next turn and fires once (rules.gd: armed, _targeted). |
| Feast | Give one of your scoring dice (4-6) to the supply and gain 90. Not on two turns running. | Put one of your 4s, 5s or 6s in the pot and gain 90. Not two turns running. | "Supply" becomes "pot" if the pot goes on screen (3b); "scoring dice (4-6)" said twice. |
| Voracious Bite | Steal 20 from a player. Not the same target twice running. | Steal 20 from a player. Not the same player twice running. | One word: "target" to "player", as the others. |
| Slow Drip | If you score under 120 this turn, gain 40 more. | Always on. When your roll scores under 120 and you are not in Purgatory, gain 40 more. | "Always on" as the Vig. The Purgatory case is the rule (rules.gd settle) and is not on the card. |
| Lethargic Aura | Next turn the target rolls 1 die twice and keeps the lower. You gain 10. | On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10. | "Next turn" could be yours; "the target" is jargon. |

The two-player cards (`TWO` in `game/sins.gd`):

| Card | Now | Proposed |
|---|---|---|
| Vengeful Strike | The other player chooses: lose 50, or give you 1 die for 2 full rounds. Not on two turns running. | The other player chooses: lose 50, or lend you a die for your next 2 turns. Not two turns running. |
| Cut a Deal | The other player chooses: pay you 50, or give you 1 die for 1 full round. Not on two turns running. | The other player chooses: pay you 50, or lend you a die for your next turn. Not two turns running. |
| Entangling Allure | If you share a value with the other player, you each secretly pick 1 of your own dice. Match: you take theirs. No match: they swap. | If you and the other player both rolled the same number, you each pick one of your dice in secret. If your picks match, you keep theirs. If not, you swap them. |
| Jealous Grasp | Copy any Tier 1 ability used this round. Not the same one on two turns running. | Copy Spark of Rage, Whisper of Desire or Feast if the other player used it since your last turn, or Slow Drip if it paid out since then. Not two turns running. |
| Voracious Bite | Steal 20 from the other player. Not on two turns running. | No change. |

Two words change across all cards if approved: "target" becomes "the player you pick", and "Passive" becomes "Always on" (Superiority drops it). Tests that read the card words (`tests/table_test.gd`, the Sin card checks) change with them.

## 7. Questions for Ben before building
1. Vengeful Strike and Cut a Deal: the mock puts the target's choice on their window (`strike.png`). Or should the phone still go to them?
2. The full-screen result card (0.27.0) goes away in favour of the result on the window and the score line in the active panel (`result_bite.png`: "paid 20, took 20 from Player 2"). Enough?
3. Log in the top bar, or inside Menu? The mock keeps it in the bar.
4. The hint line: kept only while it says something new (first turns, an armed ability, Purgatory)?

## 8. Before art pass (logged in review round 4, 2026-11-29, not fixed)

- Win screen (shot 36): the page shifts against the turn screen, 1090 is said twice (big number and "Wins with 1090"), the top bar keeps Round 4 and the rivals keep "Armed", and the winner's portrait is small.
- The Sin card opened from a window (shot 26) does not match the Sin pick card (shot 19): different layout and type.
- At 375: ability rows are 43 pt tall, only 10 pt sits above End turn, and in the final round the Sin's name is dropped beside the player's name.
- Badges and buttons on the rival windows (Spark, Strike and Deal choices, results) cover the faces in the art.
- Rival windows do not grow at 2 or 3 players.
- Match log wording: "supply" (the screen says pot) and "Sins dealt".
- "Slow Drip: 40 more." wording in the panel line.
- Purgatory dice numbers are faint.
- Secret pick: the die style, and the contrast of the picked die (bone fill under a gold glow).

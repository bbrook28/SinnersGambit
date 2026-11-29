# Layout audit (0.29.0) and the mock for 0.30.0

Phase 3a, for Ben's OK before anything is built. No game code changed. The mock is `docs/layout-mock/mock.html` (real window art, the game's own fonts and colours), rendered to `docs/layout-mock/*.png` by `node tools/render_mock.js`. Each phone is 393 x 852 pt (an iPhone 15) with the safe area shaded: 59 pt at the top, 34 pt at the bottom.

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
- First tap arms: the button turns gold and says what to do ("tap a window"). Targets that can be picked get a gold ring and a badge with their outcome ("you +20, P2 -20"); those that cannot are dimmed with the reason under the plate. A second tap on a window fires; a second tap on the button cancels. Abilities with no target (Feast, Hubris, Superiority, Glance) fire on the second tap of the button itself.
- The result plays on the window it hit: the number pops there, the window flinches, the score ticks. The result card from 0.27.0 goes away; the log keeps the sentence.
- Secret picks (Entangling Allure) still pass the phone, as now.

### Purgatory
- Always on: the dice, lit red one by one; your window darkened in the dark red frame; the PURGATORY line; one sentence on how to get out; End turn.
- Embellished, in order (about 1.3 s, every tap still works at once): the dice land (0.3 s); each low die gets a red ring, one after another (0.15 s each); the window darkens and its frame turns dark red (0.4 s); PURGATORY drops in (0.3 s). The escape roll plays it backwards: the low die that frees you is lit gold first.

### A die that moves
- A die taken by Allure, lent by Strike or Deal, given up by Feast, or bought flies as a small die along a short arc from where it was to where it goes (a window, your tray, or the pot), about 0.5 s; the pot or the window it lands on bumps and its count changes as it lands. The pot is always on screen in the top bar.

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
| Your dice, roll value and choices front and centre; everything else stripped back | `turn.png`: the dice at 58 pt, +150 at 54 pt in gold, three ability rows and End turn at the bottom. The hint line, roll note and status words are gone or folded into the buttons. |
| The art and the other players still shown off | Three rival windows at 104 x 133 pt across the top, your own at 92 x 118. |
| Using an ability never leaves the turn screen | `armed.png` (Bite armed, rival windows are targets) and `result.png` (the -20 on Player 2's window). |
| You know what an ability will do before using it | Every ability row shows its live outcome ("+90, your 4 goes to the pot", "-50, 6 dice next turn"); armed targets show "you +20, P2 -20" and "you 0, P4 -20" (Pride armed). `hubris.png`: "Beat 220: about 4%, then +80" (the exact chance for 5 dice from `tools/ability_audit.py`). First tap arms, second fires. |
| Purgatory animated, the offending dice lit first | `purgatory.png` is the last frame; the order and times are in section 3. |
| A stolen or returned die travels; the pot always on screen | `result.png`: the fed 4 flies to the pot, which reads POT 7 and glows. The pot is in the top bar of every screen. |
| The title host animated in engine, slow, smooth, 60 FPS | Section 3, Title. Not drawn in the mock (it moves). |
| Fonts as now; the safe area respected | Cinzel Bold for names, numbers, dice and buttons; EB Garamond 16 to 17 for sentences; nothing in the shaded safe area. |
| The Sin pick screen shows off the windows | `pick.png`. |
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

## 6. Questions for Ben before building
1. Vengeful Strike and Cut a Deal: the target chooses (points or a die). It is not secret, so in the mock it would stay on the turn screen: the two choices appear on the target's window and the target taps or says it. Or should the phone still go to them?
2. The full-screen result card (0.27.0) goes away in favour of the result on the window. Keep a short line under the dice ("Bite took 20 from Player 2") as in `result.png`?
3. Log in the top bar, or inside Menu? The mock keeps it in the bar.
4. The hint line: kept only while it says something new (first turns, an armed ability, Purgatory)?

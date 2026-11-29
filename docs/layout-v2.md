# Layout v2: the turn screen as a table

Status: Phase A (the turn screen) and Phase B (every other page: the pass page, the win screen, the Sin card, setup and the Sin pick, the log, the confirm, the Menu, Test notes, the title, the secret pick), on `feat/layout-v2`. Both follow the same rules and the same point scale.

## The idea
The page splits into the board (the seats and the table) and the controls (the top bar, one hint line, the ability tokens, the bottom button). All players sit in one fixed row in seat order and never move; the player whose turn it is lights up in place, and there is no second portrait. The middle of the board is the table, one swappable surface holding the score, the dice (drawn with pips) and the pot, which dice visibly fly to and from. Nothing is drawn on the window art: previews, results, Spark and status sit in a strip under each window. An effects layer lies above the board and below the controls and banners; flying dice use it.

## Rules the frames keep
- Every zone has a fixed frame for a given screen and player count: no state moves anything (armed, results, Purgatory, loans, a die joining or leaving, the final round).
- Taps 44 pt or more. The safe areas hold nothing but the background.
- Type: Cinzel Bold for titles, names, numbers, the bottom button and tokens; EB Garamond for sentences. Four sizes on the turn screen (five at most): 13 (labels, plates, tokens, die tags, the card), 16 (sentences: the hint, the strips, the score's line; the name on the table), 20 (the bottom button), 40 (the score and PURGATORY). No text under 13.0 points and no Garamond under 16.0, in real points at every size: font pixel sizes are rounded up, never down.
- Boxes: no turn-screen state draws more than 26 rounded rectangles at 4 players (dice, tokens, buttons, strips with a frame, filled plates, the table, the card). A plain plate is words with no box, the pot is a round dish, and a ring on a die is the die's own outline, not a second box.
- Three corner sizes: 4 (rival dice, tags), 10 (tokens, buttons, strips, cards, table dice, the pot), 18 (the table).
- One job per colour (swatches below).

## Points and shapes
Every size on this page is in layout points. The game reads the screen's size in real points (on a phone or tablet: the window's pixels divided by the screen's scale; in the tests and screenshots: the faked device) and picks the layout scale from it:

- scale = the larger of 1 and the smaller of (width / 393, height / 852). A phone keeps its own points (393 x 852 and 375 x 667 are drawn 1 to 1). A squarer or larger screen is drawn at a scale that makes it 852 layout points tall, so it is wider than 393, never wider than the screen. The scale is never under 1, so nothing is drawn smaller than its size in real points.
- If the safe height at that scale is under what the turn screen needs (633 points portrait, 431 landscape), the scale is lowered until it fits. No size on the list below needs this.
- The layout is portrait when the screen is at least as tall as it is wide, landscape when it is wider.
- A screen under 800 layout points tall uses the tight sizes: a window zone 118 tall, tokens 52, the bottom button 48. Taller ones use 150, 56 and 52. Where the table would be under 162 (its tight layout), the window zone gives up the difference, down to 100 (the iPhone SE: 114).
- On a desktop with no faked device the point size is guessed from the shape: 393 wide for a screen at least 1.95 times as tall as wide, 375 wide from 1.7, else 852 tall. The tests use this at 1080 x 2340 (393 x 851.7) and 1080 x 1920 (375 x 666.7).

Every resize (a fold or unfold, a rotation, an iPad window changing size) reads the size and the safe area again and draws the turn screen at the new size. The match is not touched by a resize.

## Zones, portrait
Page: 16 pt sides; 6 pt below the top safe area, 8 pt above the bottom one; 8 pt between zones. Top to bottom: top bar 44, seat row, table, hint 44 (two lines of 16), tokens 56 (52 tight), bottom button 52 (48 tight). The seat row is the window zone (150, or 118 tight) plus plate 22, rival dice 51 (two rows of 24), strip 44, with 4 pt between them (129 in all under the windows). The table takes what is left, up to 360; on a screen taller than that needs, the spare height sits between the table and the hint, so the controls stay at the bottom.

The top bar, the seat row and the table use the whole width. The controls (hint, tokens, bottom button) are at most 430 wide and centred.

## Zones, landscape
The controls column is on the right: 30% of the safe width, at least 320 and at most 400. The top bar is at its top; the bottom button at its bottom, the tokens over it, the hint over them. The board is on the left: the seat row from the top, the table under it. The window zone is what the height allows with at least 260 left for the table: at least 118, at most 220 (and no taller than a two-player window can use). The table takes what is left, up to 360.

## Seats
Equal columns, 8 pt apart, across the board. Each window is as wide as its column allows, capped by the window zone's height (shape 0.78, the art's), centred and standing on the plate line; so windows grow at 2 and 3 players while the zone keeps its height. The plate, the rival dice and the strip are as wide as the window plus 40, at most the column.

- Window: the art masked to its arch (the art's corners are clear; no square frame is drawn). The active seat lights up in place: an arch outline in its seat colour. A seat you can fire on gets the targetable outline; one that cannot be picked is dimmed; in Purgatory the art darkens and the outline is danger red.
- Plate: the name and the score, 13. One form for the whole row: PLAYER 1 to PLAYER 4 where every plate has room, else P1 to P4 on all of them. A plain plate is words only; the leader's is filled leader silver with a small crown and dark words; in Purgatory, dark red.
- Rival dice: 24 pt with pips, 3 pt apart, two rows at most; past what two rows hold they shrink to fit. The active seat's dice are on the table, so its own row is empty. A borrowed die is ringed in the borrowed orange.
- Strip (44 tall): one thing at a time, in this order: Spark of Rage on another's turn (a 44 pt button), what firing would do (framed in the targetable colour), Picked, why it cannot be picked, Choosing, what the last ability did to this seat, else the seat's status (Your turn, In Purgatory, Armed, Lethargic, 1 die out). Garamond 16 on up to two lines; words that would take three are set in Cinzel Bold 13.

## Table
One node (`TableSurface`) with a flat placeholder fill and rim: swapping it for art changes nothing else.

- Roomy (a table 230 or taller): 14 pt padding; the name and Sin (16) on the top line; the score under it (40, bone: the roll's value after the roll, your total before it, 0 in Purgatory); the line under the score (16, one line: 880 → 1000 and what the roll did); the band (44); the pot at the top right (a round dish, 56); the dice along the bottom (56 pt).
- Tight (under 230): 8 pt padding; the score (120 wide) with the line beside it on two lines; no name line (the lit seat and its plate name the player); the band; the pot 48; the dice 48.
- The band is the only place a card or PURGATORY goes, so nothing ever covers the pot, the score, the line or the rolled dice. Empty, it is part of the table.
- Dice: 1 to 5 at full size, left to right from the same place; 6 or more in the same row, smaller. Dice taken or lent this turn wait as dashed slots marked FROM P2 (or NEXT TURN); a die bought waits dashed, marked NEW. A borrowed die has an orange outline and a tag (P2 · turns left) along its foot, its pips drawn above the tag.
- Choice card (Strike, Deal, Grasp copies): in the band, in the chooser's seat colour, as wide as what is on it and centred: who chooses (or Copy) then two or three 44 pt buttons. It is written for the player who chooses: Lose 50 or Pay 50; Lend a die, P1's next 2 turns. While it is up the hint says what happened (Player 1 used Vengeful Strike on Player 2.), not the choice again.

## Controls
- Hint: the only instruction on screen, two lines of Garamond 16. After an ability it says what happened until the next tap. While a choice card is up it says what led to it. A long press on a token, or a tap on a dimmed one, puts that token's detail or reason in it.
- Tokens: the Sin's two abilities and Buy a die, in one row, each a third of the column less the gaps. Name and cost only (Cinzel Bold 13 on two lines). An ability that cannot be used now is dimmed (45% opacity), not explained in a row. The Vig and Slow Drip say Always on.
- Armed: the armed token gets a gold outline and says Armed; Feast and Superiority (and a Grasp copy of Feast) become the gold Confirm instead; Cancel, outlined, takes the third place (Buy a die's). Gold fill is only on Confirm and the bottom button.
- Bottom button: the turn's action (Roll, Roll to escape, Score the roll, End turn, Roll with Hubris, Roll with Glance). While an armed ability waits for a tap on a window, a choice or a confirm, it is not shown; its space is kept.
- Spark of Rage on another's turn is a button in Wrath's strip with a neutral outline; armed, it says Cancel.
- Gold has one job: the one thing to press now (the bottom button, Confirm, the armed token). The score is bone.

## Motion
- A roll: the dice pop in one after another on the table; the screen does not fade within a turn. The score, its line, the tokens and the bottom button show the result only once the last die has landed, and until then they take no taps (a second tap on Roll lands on nothing). The roller's plate keeps its old total, and the leader's crown and FINAL ROUND stay as they were, until the same moment; then the total counts up.
- A die lent or taken flies on the effects layer from the lender's window to its own dashed slot. Only that slot bumps when it lands: the row does not move or grow past the table.
- Feast: the die given up is the one that flies into the pot; its place in the row stays open while it flies, so the other dice do not move, then closes. The pot's number changes when the die lands.
- Points count up or down on the plates once the page is on screen.
- Purgatory: each low die's outline turns red one after another, then the window darkens, then PURGATORY fades in on the band.

## Phase B: the other pages
Every page is one column at most 430 points wide, centred, from 6 points under the top of the safe area to 8 above its bottom, built again at each redraw in layout points (the same scale as the turn screen). Buttons are 52 tall (44 for Menu, Back, Test notes), Cinzel Bold 16; titles Cinzel Bold 20 (names on the pass page and the winner 40); sentences Garamond 16. Gold fills only the one button to press next; a page may have none. Long text (the rules, the log, a Sin card, Test notes) scrolls inside its box, so the buttons under it are always on screen.

- Pass page: Menu at the top right; "Pass the phone to", the player's window (as tall as the page leaves room for, 80 to 300), the name, their Sin and points, then up to 3 lines of what happened to them since their last turn (an ability used on them, The Vig, their lent die coming back), then the one button, "I'm Player n", whole at every size. No pot, round or Test notes on it.
- Win screen: the pass page's layout. The winner's window, "Player n wins", the rule in one line (and the tie rule when it decided), the standings with each score once, then Match log, Sins and Menu in a row and Restart match (gold). No round, pot or Armed.
- Sin card: one card, with the same words, for the Sin pick and a tapped window: the window art in its arch, the name, then each ability's name (Cinzel Bold 16) over one Garamond line: what it costs and when (Free.; Costs n. Opens when you reach 350 points., and for Strike, Aura, Superiority and Bite: Free in the final round, or when you trail the leader by 150 or less.), then the card's own words. A tapped window shows it with Close.
- Setup: New match, the players (2, 3 or 4), Deal them out and Pick Sins (gold) first; How to play opens the rules on the same card, and Back takes How to play's place, so Main menu and the last match's log under them do not move.
- Sin pick: whose pick and Back; one line; the seven windows in two rows, 4 then 3 (a taken one dimmed with its player under it), as large as the page allows: 4 across the screen's width (wider than the column on an iPad), and no taller than what is left once the card keeps 190 and Take its place; never under 44 wide; the tapped Sin's card; Take once a Sin is tapped (no label stands in for it before). Tapping a Sin moves no window.
- Match log: the title, one line on how to read it, the moves newest first in a scrolling list at 16, Copy log and Close.
- Confirm, Menu and Test notes: a card in the middle of the dimmed screen, at most 360 wide: the title at 20, the words at 16, the buttons (the confirm's go-on button in oxblood).
- Title: the picture fills the screen; the name in Cinzel Bold where the picture leaves room for it, sized to the width; Play (gold), How to play, Last match log, Test notes and the version under it, moved up where the screen is too short so all of it stays in the safe area.
- Secret pick (Entangling Allure): who picks, "Pick 1 of your dice in secret.", their dice (56, pips) to tap, each in a 64 x 82 slot; the chosen one gets a bone frame 4 points outside it (a dark gap between, so it shows on a bone die and an outlined one) and PICKED under it, the others dim to 45% (shape, a word and brightness, not colour alone; not gold); the other picker's dice (24), what is at stake, then Lock in (gold once a die is chosen); Cancel when Lust picks first at two players.

## Wording
- Grasp with more than one to copy: "Pick a copy".
- Results in a strip: "Die taken" and "Die lent", capitalised.
- Loan length, one phrase everywhere, as the cards say it: "next 2 turns" or "next turn". The hint before a Strike reads "lend you a die for your next 2 turns"; the card the target reads says "P1's next 2 turns". No screen uses "you" and "their" for the same loan.

## Debug sizes
`TableScreen.fake_device` names one of the devices below (the 440 x 956 iPhone Pro Max class is faked with 62 top and 34 bottom) for the tests and screenshots: its point size and its insets are faked and the unsafe zones drawn red. `fake_safe` alone keeps today's iPhone behaviour (59/34 on a tall shape, 20 on an SE shape). The iPad insets are 24 top and 20 bottom (as measured on Face ID iPads, not confirmed for the newest models). The iPhone Duo insets are not published; the folded screen is faked with the 84 pt side rail one third-party source reports and nothing at the top or bottom, the unfolded one with 24 and 20. On the device the game reads the real safe area.

## Frames (layout points, from the screen's top-left, safe areas included)
Seat frames are given for each player count; the zones do not depend on it. The table's parts are on the table. The band holds Strike's, Deal's or Grasp's card (as wide as what is on it, centred) or PURGATORY.

### iPhone 15/16, 393 x 852 (`iphone`)

Insets used: 59 top, 34 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 393 x 852 points; portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 279 |
| table | 16, 404, 361 x 230 |
| hint | 16, 642, 361 x 44 |
| tokens | 16, 694, 361 x 56 |
| bottom button | 16, 758, 361 x 52 |
| table: name | 30, 418, 269 x 20 |
| table: score | 30, 440, 269 x 44 |
| table: line | 30, 490, 333 x 22 |
| table: band (card, PURGATORY) | 30, 516, 333 x 44 |
| table: pot | 307, 418, 56 x 56 |
| table: dice (die 56) | 30, 564, 333 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45.8, 117, 117 x 150 | 25.8, 271, 157 x 22 | 25.8, 297, 157 x 51 | 25.8, 352, 157 x 44 |
| P2 | 230.2, 117, 117 x 150 | 210.2, 271, 157 x 22 | 210.2, 297, 157 x 51 | 210.2, 352, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 119.6, 115 x 147.4 | 16, 271, 115 x 22 | 16, 297, 115 x 51 | 16, 352, 115 x 44 |
| P2 | 139, 119.6, 115 x 147.4 | 139, 271, 115 x 22 | 139, 297, 115 x 51 | 139, 352, 115 x 44 |
| P3 | 262, 119.6, 115 x 147.4 | 262, 271, 115 x 22 | 262, 297, 115 x 51 | 262, 352, 115 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 159, 84.2 x 108 | 16, 271, 84.2 x 22 | 16, 297, 84.2 x 51 | 16, 352, 84.2 x 44 |
| P2 | 108.2, 159, 84.2 x 108 | 108.2, 271, 84.2 x 22 | 108.2, 297, 84.2 x 51 | 108.2, 352, 84.2 x 44 |
| P3 | 200.5, 159, 84.2 x 108 | 200.5, 271, 84.2 x 22 | 200.5, 297, 84.2 x 51 | 200.5, 352, 84.2 x 44 |
| P4 | 292.8, 159, 84.2 x 108 | 292.8, 271, 84.2 x 22 | 292.8, 297, 84.2 x 51 | 292.8, 352, 84.2 x 44 |

### iPhone SE, 375 x 667 (`se`)

Insets used: 20 top, 0 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 375 x 667 points; portrait. Window zone 114 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 243 |
| table | 16, 329, 343 x 162 |
| hint | 16, 499, 343 x 44 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score | 24, 337, 120 x 44 |
| table: line | 152, 337, 143 x 44 |
| table: band (card, PURGATORY) | 24, 387, 327 x 44 |
| table: pot | 303, 337, 48 x 48 |
| table: dice (die 48) | 24, 435, 327 x 48 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 55.3, 78, 88.9 x 114 | 35.3, 196, 128.9 x 22 | 35.3, 222, 128.9 x 51 | 35.3, 277, 128.9 x 44 |
| P2 | 230.8, 78, 88.9 x 114 | 210.8, 196, 128.9 x 22 | 210.8, 222, 128.9 x 51 | 210.8, 277, 128.9 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 26, 78, 88.9 x 114 | 16, 196, 109 x 22 | 16, 222, 109 x 51 | 16, 277, 109 x 44 |
| P2 | 143, 78, 88.9 x 114 | 133, 196, 109 x 22 | 133, 222, 109 x 51 | 133, 277, 109 x 44 |
| P3 | 260, 78, 88.9 x 114 | 250, 196, 109 x 22 | 250, 222, 109 x 51 | 250, 277, 109 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 89.8, 79.8 x 102.2 | 16, 196, 79.8 x 22 | 16, 222, 79.8 x 51 | 16, 277, 79.8 x 44 |
| P2 | 103.8, 89.8, 79.8 x 102.2 | 103.8, 196, 79.8 x 22 | 103.8, 222, 79.8 x 51 | 103.8, 277, 79.8 x 44 |
| P3 | 191.5, 89.8, 79.8 x 102.2 | 191.5, 196, 79.8 x 22 | 191.5, 222, 79.8 x 51 | 191.5, 277, 79.8 x 44 |
| P4 | 279.2, 89.8, 79.8 x 102.2 | 279.2, 196, 79.8 x 22 | 279.2, 222, 79.8 x 51 | 279.2, 277, 79.8 x 44 |

### iPhone 16/17 Pro Max class, 440 x 956 (`iphone_max`)

Insets used: 62 top, 34 bottom, 0 left, 0 right (points). Scale: 1.120 real points a layout point, so the layout is 393 x 853.9 points (insets 55.4, 30.4, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 279 |
| table | 16, 400.4, 361 x 239.1 |
| hint | 16, 647.5, 361 x 44 |
| tokens | 16, 699.5, 361 x 56 |
| bottom button | 16, 763.5, 361 x 52 |
| table: name | 30, 414.4, 269 x 20 |
| table: score | 30, 436.4, 269 x 44 |
| table: line | 30, 486.4, 333 x 22 |
| table: band (card, PURGATORY) | 30, 512.4, 333 x 44 |
| table: pot | 307, 414.4, 56 x 56 |
| table: dice (die 56) | 30, 569.5, 333 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45.8, 113.4, 117 x 150 | 25.8, 267.4, 157 x 22 | 25.8, 293.4, 157 x 51 | 25.8, 348.4, 157 x 44 |
| P2 | 230.2, 113.4, 117 x 150 | 210.2, 267.4, 157 x 22 | 210.2, 293.4, 157 x 51 | 210.2, 348.4, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 115.9, 115 x 147.4 | 16, 267.4, 115 x 22 | 16, 293.4, 115 x 51 | 16, 348.4, 115 x 44 |
| P2 | 139, 115.9, 115 x 147.4 | 139, 267.4, 115 x 22 | 139, 293.4, 115 x 51 | 139, 348.4, 115 x 44 |
| P3 | 262, 115.9, 115 x 147.4 | 262, 267.4, 115 x 22 | 262, 293.4, 115 x 51 | 262, 348.4, 115 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 155.4, 84.2 x 108 | 16, 267.4, 84.2 x 22 | 16, 293.4, 84.2 x 51 | 16, 348.4, 84.2 x 44 |
| P2 | 108.2, 155.4, 84.2 x 108 | 108.2, 267.4, 84.2 x 22 | 108.2, 293.4, 84.2 x 51 | 108.2, 348.4, 84.2 x 44 |
| P3 | 200.5, 155.4, 84.2 x 108 | 200.5, 267.4, 84.2 x 22 | 200.5, 293.4, 84.2 x 51 | 200.5, 348.4, 84.2 x 44 |
| P4 | 292.8, 155.4, 84.2 x 108 | 292.8, 267.4, 84.2 x 22 | 292.8, 293.4, 84.2 x 51 | 292.8, 348.4, 84.2 x 44 |

### iPhone 17, 402 x 874 (`iphone17`)

Insets used: 62 top, 34 bottom, 0 left, 0 right (points). Scale: 1.023 real points a layout point, so the layout is 393 x 854.4 points (insets 60.6, 33.2, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 279 |
| table | 16, 405.6, 361 x 231.6 |
| hint | 16, 645.2, 361 x 44 |
| tokens | 16, 697.2, 361 x 56 |
| bottom button | 16, 761.2, 361 x 52 |
| table: name | 30, 419.6, 269 x 20 |
| table: score | 30, 441.6, 269 x 44 |
| table: line | 30, 491.6, 333 x 22 |
| table: band (card, PURGATORY) | 30, 517.6, 333 x 44 |
| table: pot | 307, 419.6, 56 x 56 |
| table: dice (die 56) | 30, 567.2, 333 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45.8, 118.6, 117 x 150 | 25.8, 272.6, 157 x 22 | 25.8, 298.6, 157 x 51 | 25.8, 353.6, 157 x 44 |
| P2 | 230.2, 118.6, 117 x 150 | 210.2, 272.6, 157 x 22 | 210.2, 298.6, 157 x 51 | 210.2, 353.6, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 121.2, 115 x 147.4 | 16, 272.6, 115 x 22 | 16, 298.6, 115 x 51 | 16, 353.6, 115 x 44 |
| P2 | 139, 121.2, 115 x 147.4 | 139, 272.6, 115 x 22 | 139, 298.6, 115 x 51 | 139, 353.6, 115 x 44 |
| P3 | 262, 121.2, 115 x 147.4 | 262, 272.6, 115 x 22 | 262, 298.6, 115 x 51 | 262, 353.6, 115 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 160.6, 84.2 x 108 | 16, 272.6, 84.2 x 22 | 16, 298.6, 84.2 x 51 | 16, 353.6, 84.2 x 44 |
| P2 | 108.2, 160.6, 84.2 x 108 | 108.2, 272.6, 84.2 x 22 | 108.2, 298.6, 84.2 x 51 | 108.2, 353.6, 84.2 x 44 |
| P3 | 200.5, 160.6, 84.2 x 108 | 200.5, 272.6, 84.2 x 22 | 200.5, 298.6, 84.2 x 51 | 200.5, 353.6, 84.2 x 44 |
| P4 | 292.8, 160.6, 84.2 x 108 | 292.8, 272.6, 84.2 x 22 | 292.8, 298.6, 84.2 x 51 | 292.8, 353.6, 84.2 x 44 |

### iPad mini, portrait, 756 x 1158 (`mini_p`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.359 real points a layout point, so the layout is 556.2 x 852 points (insets 17.7, 14.7, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 23.7, 524.2 x 44 |
| seat row | 16, 75.7, 524.2 x 279 |
| table | 16, 362.7, 524.2 x 290.6 |
| hint | 63.1, 661.3, 430 x 44 |
| tokens | 63.1, 713.3, 430 x 56 |
| bottom button | 63.1, 777.3, 430 x 52 |
| table: name | 30, 376.7, 432.2 x 20 |
| table: score | 30, 398.7, 432.2 x 44 |
| table: line | 30, 448.7, 496.2 x 22 |
| table: band (card, PURGATORY) | 30, 474.7, 496.2 x 44 |
| table: pot | 470.2, 376.7, 56 x 56 |
| table: dice (die 56) | 30, 583.3, 496.2 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 86.6, 75.7, 117 x 150 | 66.6, 229.7, 157 x 22 | 66.6, 255.7, 157 x 51 | 66.6, 310.7, 157 x 44 |
| P2 | 352.7, 75.7, 117 x 150 | 332.7, 229.7, 157 x 22 | 332.7, 255.7, 157 x 51 | 332.7, 310.7, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 42.2, 75.7, 117 x 150 | 22.2, 229.7, 157 x 22 | 22.2, 255.7, 157 x 51 | 22.2, 310.7, 157 x 44 |
| P2 | 219.6, 75.7, 117 x 150 | 199.6, 229.7, 157 x 22 | 199.6, 255.7, 157 x 51 | 199.6, 310.7, 157 x 44 |
| P3 | 397, 75.7, 117 x 150 | 377, 229.7, 157 x 22 | 377, 255.7, 157 x 51 | 377, 310.7, 157 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 20, 75.7, 117 x 150 | 16, 229.7, 125.1 x 22 | 16, 255.7, 125.1 x 51 | 16, 310.7, 125.1 x 44 |
| P2 | 153.1, 75.7, 117 x 150 | 149.1, 229.7, 125.1 x 22 | 149.1, 255.7, 125.1 x 51 | 149.1, 310.7, 125.1 x 44 |
| P3 | 286.1, 75.7, 117 x 150 | 282.1, 229.7, 125.1 x 22 | 282.1, 255.7, 125.1 x 51 | 282.1, 310.7, 125.1 x 44 |
| P4 | 419.2, 75.7, 117 x 150 | 415.2, 229.7, 125.1 x 22 | 415.2, 255.7, 125.1 x 51 | 415.2, 310.7, 125.1 x 44 |

### iPad mini, landscape, 1158 x 756 (`mini_l`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 1158 x 756 points; landscape: board left, controls right. Window zone 220 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 794.6, 30, 347.4 x 44 |
| seat row | 16, 30, 770.6 x 349 |
| table | 16, 387, 770.6 x 341 |
| bottom button | 794.6, 680, 347.4 x 48 |
| tokens | 794.6, 620, 347.4 x 52 |
| hint | 794.6, 568, 347.4 x 44 |
| table: name | 30, 401, 678.6 x 20 |
| table: score | 30, 423, 678.6 x 44 |
| table: line | 30, 473, 742.6 x 22 |
| table: band (card, PURGATORY) | 30, 499, 742.6 x 44 |
| table: pot | 716.6, 401, 56 x 56 |
| table: dice (die 56) | 30, 658, 742.6 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 120.9, 30, 171.6 x 220 | 100.9, 254, 211.6 x 22 | 100.9, 280, 211.6 x 51 | 100.9, 335, 211.6 x 44 |
| P2 | 510.2, 30, 171.6 x 220 | 490.2, 254, 211.6 x 22 | 490.2, 280, 211.6 x 51 | 490.2, 335, 211.6 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 56, 30, 171.6 x 220 | 36, 254, 211.6 x 22 | 36, 280, 211.6 x 51 | 36, 335, 211.6 x 44 |
| P2 | 315.5, 30, 171.6 x 220 | 295.5, 254, 211.6 x 22 | 295.5, 280, 211.6 x 51 | 295.5, 335, 211.6 x 44 |
| P3 | 575, 30, 171.6 x 220 | 555, 254, 211.6 x 22 | 555, 280, 211.6 x 51 | 555, 335, 211.6 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 23.5, 30, 171.6 x 220 | 16, 254, 186.7 x 22 | 16, 280, 186.7 x 51 | 16, 335, 186.7 x 44 |
| P2 | 218.2, 30, 171.6 x 220 | 210.7, 254, 186.7 x 22 | 210.7, 280, 186.7 x 51 | 210.7, 335, 186.7 x 44 |
| P3 | 412.8, 30, 171.6 x 220 | 405.3, 254, 186.7 x 22 | 405.3, 280, 186.7 x 51 | 405.3, 335, 186.7 x 44 |
| P4 | 607.5, 30, 171.6 x 220 | 600, 254, 186.7 x 22 | 600, 280, 186.7 x 51 | 600, 335, 186.7 x 44 |

### iPad Pro 13", portrait, 1032 x 1376 (`pro_p`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.615 real points a layout point, so the layout is 639 x 852 points (insets 14.9, 12.4, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 279 |
| table | 16, 359.9, 607 x 295.8 |
| hint | 104.5, 663.6, 430 x 44 |
| tokens | 104.5, 715.6, 430 x 56 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: name | 30, 373.9, 515 x 20 |
| table: score | 30, 395.9, 515 x 44 |
| table: line | 30, 445.9, 579 x 22 |
| table: band (card, PURGATORY) | 30, 471.9, 579 x 44 |
| table: pot | 553, 373.9, 56 x 56 |
| table: dice (die 56) | 30, 585.6, 579 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 107.2, 72.9, 117 x 150 | 87.2, 226.9, 157 x 22 | 87.2, 252.9, 157 x 51 | 87.2, 307.9, 157 x 44 |
| P2 | 414.8, 72.9, 117 x 150 | 394.8, 226.9, 157 x 22 | 394.8, 252.9, 157 x 51 | 394.8, 307.9, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 56, 72.9, 117 x 150 | 36, 226.9, 157 x 22 | 36, 252.9, 157 x 51 | 36, 307.9, 157 x 44 |
| P2 | 261, 72.9, 117 x 150 | 241, 226.9, 157 x 22 | 241, 252.9, 157 x 51 | 241, 307.9, 157 x 44 |
| P3 | 466, 72.9, 117 x 150 | 446, 226.9, 157 x 22 | 446, 252.9, 157 x 51 | 446, 307.9, 157 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 30.4, 72.9, 117 x 150 | 16, 226.9, 145.8 x 22 | 16, 252.9, 145.8 x 51 | 16, 307.9, 145.8 x 44 |
| P2 | 184.1, 72.9, 117 x 150 | 169.8, 226.9, 145.8 x 22 | 169.8, 252.9, 145.8 x 51 | 169.8, 307.9, 145.8 x 44 |
| P3 | 337.9, 72.9, 117 x 150 | 323.5, 226.9, 145.8 x 22 | 323.5, 252.9, 145.8 x 51 | 323.5, 307.9, 145.8 x 44 |
| P4 | 491.6, 72.9, 117 x 150 | 477.2, 226.9, 145.8 x 22 | 477.2, 252.9, 145.8 x 51 | 477.2, 307.9, 145.8 x 44 |

### iPad Pro 13", landscape, 1376 x 1032 (`pro_l`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.211 real points a layout point, so the layout is 1136 x 852 points (insets 19.8, 16.5, 0, 0); landscape: board left, controls right. Window zone 220 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 779.2, 25.8, 340.8 x 44 |
| seat row | 16, 25.8, 755.2 x 349 |
| table | 16, 382.8, 755.2 x 360 |
| bottom button | 779.2, 775.5, 340.8 x 52 |
| tokens | 779.2, 711.5, 340.8 x 56 |
| hint | 779.2, 659.5, 340.8 x 44 |
| table: name | 30, 396.8, 663.2 x 20 |
| table: score | 30, 418.8, 663.2 x 44 |
| table: line | 30, 468.8, 727.2 x 22 |
| table: band (card, PURGATORY) | 30, 494.8, 727.2 x 44 |
| table: pot | 701.2, 396.8, 56 x 56 |
| table: dice (die 56) | 30, 672.8, 727.2 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 117, 25.8, 171.6 x 220 | 97, 249.8, 211.6 x 22 | 97, 275.8, 211.6 x 51 | 97, 330.8, 211.6 x 44 |
| P2 | 498.6, 25.8, 171.6 x 220 | 478.6, 249.8, 211.6 x 22 | 478.6, 275.8, 211.6 x 51 | 478.6, 330.8, 211.6 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 53.4, 25.8, 171.6 x 220 | 33.4, 249.8, 211.6 x 22 | 33.4, 275.8, 211.6 x 51 | 33.4, 330.8, 211.6 x 44 |
| P2 | 307.8, 25.8, 171.6 x 220 | 287.8, 249.8, 211.6 x 22 | 287.8, 275.8, 211.6 x 51 | 287.8, 330.8, 211.6 x 44 |
| P3 | 562.2, 25.8, 171.6 x 220 | 542.2, 249.8, 211.6 x 22 | 542.2, 275.8, 211.6 x 51 | 542.2, 330.8, 211.6 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 21.6, 25.8, 171.6 x 220 | 16, 249.8, 182.8 x 22 | 16, 275.8, 182.8 x 51 | 16, 330.8, 182.8 x 44 |
| P2 | 212.4, 25.8, 171.6 x 220 | 206.8, 249.8, 182.8 x 22 | 206.8, 275.8, 182.8 x 51 | 206.8, 330.8, 182.8 x 44 |
| P3 | 403.2, 25.8, 171.6 x 220 | 397.6, 249.8, 182.8 x 22 | 397.6, 275.8, 182.8 x 51 | 397.6, 330.8, 182.8 x 44 |
| P4 | 594, 25.8, 171.6 x 220 | 588.4, 249.8, 182.8 x 22 | 588.4, 275.8, 182.8 x 51 | 588.4, 330.8, 182.8 x 44 |

### iPad Pro 13" landscape, half window, 688 x 1032 (`pro_half`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.211 real points a layout point, so the layout is 568 x 852 points (insets 19.8, 16.5, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 279 |
| table | 16, 364.8, 536 x 286.7 |
| hint | 69, 659.5, 430 x 44 |
| tokens | 69, 711.5, 430 x 56 |
| bottom button | 69, 775.5, 430 x 52 |
| table: name | 30, 378.8, 444 x 20 |
| table: score | 30, 400.8, 444 x 44 |
| table: line | 30, 450.8, 508 x 22 |
| table: band (card, PURGATORY) | 30, 476.8, 508 x 44 |
| table: pot | 482, 378.8, 56 x 56 |
| table: dice (die 56) | 30, 581.5, 508 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 89.5, 77.8, 117 x 150 | 69.5, 231.8, 157 x 22 | 69.5, 257.8, 157 x 51 | 69.5, 312.8, 157 x 44 |
| P2 | 361.5, 77.8, 117 x 150 | 341.5, 231.8, 157 x 22 | 341.5, 257.8, 157 x 51 | 341.5, 312.8, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 44.2, 77.8, 117 x 150 | 24.2, 231.8, 157 x 22 | 24.2, 257.8, 157 x 51 | 24.2, 312.8, 157 x 44 |
| P2 | 225.5, 77.8, 117 x 150 | 205.5, 231.8, 157 x 22 | 205.5, 257.8, 157 x 51 | 205.5, 312.8, 157 x 44 |
| P3 | 406.8, 77.8, 117 x 150 | 386.8, 231.8, 157 x 22 | 386.8, 257.8, 157 x 51 | 386.8, 312.8, 157 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 21.5, 77.8, 117 x 150 | 16, 231.8, 128 x 22 | 16, 257.8, 128 x 51 | 16, 312.8, 128 x 44 |
| P2 | 157.5, 77.8, 117 x 150 | 152, 231.8, 128 x 22 | 152, 257.8, 128 x 51 | 152, 312.8, 128 x 44 |
| P3 | 293.5, 77.8, 117 x 150 | 288, 231.8, 128 x 22 | 288, 257.8, 128 x 51 | 288, 312.8, 128 x 44 |
| P4 | 429.5, 77.8, 117 x 150 | 424, 231.8, 128 x 22 | 424, 257.8, 128 x 51 | 424, 312.8, 128 x 44 |

### iPad Pro 13" landscape, third window, 459 x 1032 (`pro_third`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.168 real points a layout point, so the layout is 393 x 883.6 points (insets 20.5, 17.1, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 279 |
| table | 16, 365.5, 361 x 316.9 |
| hint | 16, 690.5, 361 x 44 |
| tokens | 16, 742.5, 361 x 56 |
| bottom button | 16, 806.5, 361 x 52 |
| table: name | 30, 379.5, 269 x 20 |
| table: score | 30, 401.5, 269 x 44 |
| table: line | 30, 451.5, 333 x 22 |
| table: band (card, PURGATORY) | 30, 477.5, 333 x 44 |
| table: pot | 307, 379.5, 56 x 56 |
| table: dice (die 56) | 30, 612.5, 333 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45.8, 78.5, 117 x 150 | 25.8, 232.5, 157 x 22 | 25.8, 258.5, 157 x 51 | 25.8, 313.5, 157 x 44 |
| P2 | 230.2, 78.5, 117 x 150 | 210.2, 232.5, 157 x 22 | 210.2, 258.5, 157 x 51 | 210.2, 313.5, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 81.1, 115 x 147.4 | 16, 232.5, 115 x 22 | 16, 258.5, 115 x 51 | 16, 313.5, 115 x 44 |
| P2 | 139, 81.1, 115 x 147.4 | 139, 232.5, 115 x 22 | 139, 258.5, 115 x 51 | 139, 313.5, 115 x 44 |
| P3 | 262, 81.1, 115 x 147.4 | 262, 232.5, 115 x 22 | 262, 258.5, 115 x 51 | 262, 313.5, 115 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 120.5, 84.2 x 108 | 16, 232.5, 84.2 x 22 | 16, 258.5, 84.2 x 51 | 16, 313.5, 84.2 x 44 |
| P2 | 108.2, 120.5, 84.2 x 108 | 108.2, 232.5, 84.2 x 22 | 108.2, 258.5, 84.2 x 51 | 108.2, 313.5, 84.2 x 44 |
| P3 | 200.5, 120.5, 84.2 x 108 | 200.5, 232.5, 84.2 x 22 | 200.5, 258.5, 84.2 x 51 | 200.5, 313.5, 84.2 x 44 |
| P4 | 292.8, 120.5, 84.2 x 108 | 292.8, 232.5, 84.2 x 22 | 292.8, 258.5, 84.2 x 51 | 292.8, 313.5, 84.2 x 44 |

### iPad mini portrait, half window, 378 x 1158 (`mini_half`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 378 x 1158 points; portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 30, 346 x 44 |
| seat row | 16, 82, 346 x 279 |
| table | 16, 369, 346 x 360 |
| hint | 16, 962, 346 x 44 |
| tokens | 16, 1014, 346 x 56 |
| bottom button | 16, 1078, 346 x 52 |
| table: name | 30, 383, 254 x 20 |
| table: score | 30, 405, 254 x 44 |
| table: line | 30, 455, 318 x 22 |
| table: band (card, PURGATORY) | 30, 481, 318 x 44 |
| table: pot | 292, 383, 56 x 56 |
| table: dice (die 56) | 30, 659, 318 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 42, 82, 117 x 150 | 22, 236, 157 x 22 | 22, 262, 157 x 51 | 22, 317, 157 x 44 |
| P2 | 219, 82, 117 x 150 | 199, 236, 157 x 22 | 199, 262, 157 x 51 | 199, 317, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 91, 110 x 141 | 16, 236, 110 x 22 | 16, 262, 110 x 51 | 16, 317, 110 x 44 |
| P2 | 134, 91, 110 x 141 | 134, 236, 110 x 22 | 134, 262, 110 x 51 | 134, 317, 110 x 44 |
| P3 | 252, 91, 110 x 141 | 252, 236, 110 x 22 | 252, 262, 110 x 51 | 252, 317, 110 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 128.8, 80.5 x 103.2 | 16, 236, 80.5 x 22 | 16, 262, 80.5 x 51 | 16, 317, 80.5 x 44 |
| P2 | 104.5, 128.8, 80.5 x 103.2 | 104.5, 236, 80.5 x 22 | 104.5, 262, 80.5 x 51 | 104.5, 317, 80.5 x 44 |
| P3 | 193, 128.8, 80.5 x 103.2 | 193, 236, 80.5 x 22 | 193, 262, 80.5 x 51 | 193, 317, 80.5 x 44 |
| P4 | 281.5, 128.8, 80.5 x 103.2 | 281.5, 236, 80.5 x 22 | 281.5, 262, 80.5 x 51 | 281.5, 317, 80.5 x 44 |

### iPhone Duo, folded (outer screen), 466 x 678 (`duo_folded`)

Insets used: 0 top, 0 bottom, 0 left, 84 right (points). Scale: 1.000 real points a layout point, so the layout is 466 x 678 points; portrait. Window zone 118 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 6, 350 x 44 |
| seat row | 16, 58, 350 x 247 |
| table | 16, 313, 350 x 189 |
| hint | 16, 510, 350 x 44 |
| tokens | 16, 562, 350 x 52 |
| bottom button | 16, 622, 350 x 48 |
| table: score | 24, 321, 120 x 44 |
| table: line | 152, 321, 150 x 44 |
| table: band (card, PURGATORY) | 24, 371, 334 x 44 |
| table: pot | 310, 321, 48 x 48 |
| table: dice (die 48) | 24, 446, 334 x 48 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 55.5, 58, 92 x 118 | 35.5, 180, 132 x 22 | 35.5, 206, 132 x 51 | 35.5, 261, 132 x 44 |
| P2 | 234.5, 58, 92 x 118 | 214.5, 180, 132 x 22 | 214.5, 206, 132 x 51 | 214.5, 261, 132 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 25.6, 58, 92 x 118 | 16, 180, 111.3 x 22 | 16, 206, 111.3 x 51 | 16, 261, 111.3 x 44 |
| P2 | 145, 58, 92 x 118 | 135.3, 180, 111.3 x 22 | 135.3, 206, 111.3 x 51 | 135.3, 261, 111.3 x 44 |
| P3 | 264.3, 58, 92 x 118 | 254.7, 180, 111.3 x 22 | 254.7, 206, 111.3 x 51 | 254.7, 261, 111.3 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 71.5, 81.5 x 104.5 | 16, 180, 81.5 x 22 | 16, 206, 81.5 x 51 | 16, 261, 81.5 x 44 |
| P2 | 105.5, 71.5, 81.5 x 104.5 | 105.5, 180, 81.5 x 22 | 105.5, 206, 81.5 x 51 | 105.5, 261, 81.5 x 44 |
| P3 | 195, 71.5, 81.5 x 104.5 | 195, 180, 81.5 x 22 | 195, 206, 81.5 x 51 | 195, 261, 81.5 x 44 |
| P4 | 284.5, 71.5, 81.5 x 104.5 | 284.5, 180, 81.5 x 22 | 284.5, 206, 81.5 x 51 | 284.5, 261, 81.5 x 44 |

### iPhone Duo, unfolded (inner screen), 669 x 951 (`duo_open`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.116 real points a layout point, so the layout is 599.4 x 852 points (insets 21.5, 17.9, 0, 0); portrait. Window zone 150 tall.

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 27.5, 567.4 x 44 |
| seat row | 16, 79.5, 567.4 x 279 |
| table | 16, 366.5, 567.4 x 283.6 |
| hint | 84.7, 658.1, 430 x 44 |
| tokens | 84.7, 710.1, 430 x 56 |
| bottom button | 84.7, 774.1, 430 x 52 |
| table: name | 30, 380.5, 475.4 x 20 |
| table: score | 30, 402.5, 475.4 x 44 |
| table: line | 30, 452.5, 539.4 x 22 |
| table: band (card, PURGATORY) | 30, 478.5, 539.4 x 44 |
| table: pot | 513.4, 380.5, 56 x 56 |
| table: dice (die 56) | 30, 580.1, 539.4 x 56 |

2 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 97.3, 79.5, 117 x 150 | 77.3, 233.5, 157 x 22 | 77.3, 259.5, 157 x 51 | 77.3, 314.5, 157 x 44 |
| P2 | 385, 79.5, 117 x 150 | 365, 233.5, 157 x 22 | 365, 259.5, 157 x 51 | 365, 314.5, 157 x 44 |

3 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 49.4, 79.5, 117 x 150 | 29.4, 233.5, 157 x 22 | 29.4, 259.5, 157 x 51 | 29.4, 314.5, 157 x 44 |
| P2 | 241.2, 79.5, 117 x 150 | 221.2, 233.5, 157 x 22 | 221.2, 259.5, 157 x 51 | 221.2, 314.5, 157 x 44 |
| P3 | 433, 79.5, 117 x 150 | 413, 233.5, 157 x 22 | 413, 259.5, 157 x 51 | 413, 314.5, 157 x 44 |

4 players:

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 25.4, 79.5, 117 x 150 | 16, 233.5, 135.8 x 22 | 16, 259.5, 135.8 x 51 | 16, 314.5, 135.8 x 44 |
| P2 | 169.3, 79.5, 117 x 150 | 159.8, 233.5, 135.8 x 22 | 159.8, 259.5, 135.8 x 51 | 159.8, 314.5, 135.8 x 44 |
| P3 | 313.1, 79.5, 117 x 150 | 303.7, 233.5, 135.8 x 22 | 303.7, 259.5, 135.8 x 51 | 303.7, 314.5, 135.8 x 44 |
| P4 | 456.9, 79.5, 117 x 150 | 447.5, 233.5, 135.8 x 22 | 447.5, 259.5, 135.8 x 51 | 447.5, 314.5, 135.8 x 44 |

## Colour swatches (proposed)

| Swatch | Hex | Job | Contrast on ink | on table |
|---|---|---|---|---|
| <span style="background:#15121a">&nbsp;&nbsp;&nbsp;&nbsp;</span> ink | #15121a | page background (unchanged) | 1.0:1 | 1.1:1 |
| <span style="background:#241b22">&nbsp;&nbsp;&nbsp;&nbsp;</span> table | #241b22 | the table surface placeholder (one swappable node) | 1.1:1 | 1.0:1 |
| <span style="background:#3b2c35">&nbsp;&nbsp;&nbsp;&nbsp;</span> table rim | #3b2c35 | the table's edge | 1.4:1 | 1.3:1 |
| <span style="background:#efe6d2">&nbsp;&nbsp;&nbsp;&nbsp;</span> bone | #efe6d2 | text; a scoring die's face | 14.9:1 | 13.5:1 |
| <span style="background:#b9b0a6">&nbsp;&nbsp;&nbsp;&nbsp;</span> muted | #b9b0a6 | secondary text; a token that is off is drawn at 45% opacity | 8.7:1 | 7.8:1 |
| <span style="background:#6b5e68">&nbsp;&nbsp;&nbsp;&nbsp;</span> line | #6b5e68 | outlines of tokens, Menu, Cancel; a non-scoring die's edge | 3.0:1 | 2.7:1 |
| <span style="background:#d8b15a">&nbsp;&nbsp;&nbsp;&nbsp;</span> gold | #d8b15a | action only: the bottom button, Confirm, an armed outline; and your score on the table | 9.1:1 | 8.3:1 |
| <span style="background:#c9cfdb">&nbsp;&nbsp;&nbsp;&nbsp;</span> leader | #c9cfdb | the leader's crown and plate fill, nothing else (dark text on it) | 11.9:1 | 10.7:1 |
| <span style="background:#3fd6c1">&nbsp;&nbsp;&nbsp;&nbsp;</span> targetable | #3fd6c1 | a seat you can fire on: its arch outline and its strip's frame | 10.2:1 | 9.2:1 |
| <span style="background:#ff9f43">&nbsp;&nbsp;&nbsp;&nbsp;</span> borrowed | #ff9f43 | a borrowed or arriving die: ring, tag, dashed slot | 9.1:1 | 8.2:1 |
| <span style="background:#ff5c57">&nbsp;&nbsp;&nbsp;&nbsp;</span> danger | #ff5c57 | Purgatory, a loss, an off-limits reason | 6.1:1 | 5.5:1 |
| <span style="background:#ff8fc7">&nbsp;&nbsp;&nbsp;&nbsp;</span> P1 | #ff8fc7 | Player 1 (pink; was coral) | 8.8:1 | 8.0:1 |
| <span style="background:#6fb8ff">&nbsp;&nbsp;&nbsp;&nbsp;</span> P2 | #6fb8ff | Player 2 (blue, unchanged) | 8.8:1 | 7.9:1 |
| <span style="background:#7fe08a">&nbsp;&nbsp;&nbsp;&nbsp;</span> P3 | #7fe08a | Player 3 (green, unchanged) | 11.4:1 | 10.3:1 |
| <span style="background:#c3a0ff">&nbsp;&nbsp;&nbsp;&nbsp;</span> P4 | #c3a0ff | Player 4 (violet; was gold-yellow) | 8.6:1 | 7.8:1 |

Dark text (#15121a) on gold: 9.1:1; on leader silver: 11.9:1.

Gold no longer marks the leader or Player 4. The leader keeps only the crown and the plate. Loans and arriving dice use the borrowed orange, not Player 2's blue. Danger is redder than Player 1, who moves to pink.

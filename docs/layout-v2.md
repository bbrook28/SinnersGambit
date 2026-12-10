# Layout v2: the turn screen as a table

Status: Phase A (the turn screen) and Phase B (every other page: the pass page, the win screen, the Sin card, setup and the Sin pick, the log, the confirm, the Menu, Test notes, the title, the secret pick), on `feat/layout-v2`. Both follow the same rules and the same point scale.

## The idea
The page splits into the board (the seats and the table) and the controls (the top bar, one hint line, the ability tokens, the bottom button). All players sit in one fixed row in seat order and never move; the player whose turn it is lights up in place, and there is no second portrait. The middle of the board is the table, one swappable surface holding the score, the dice (painted faces since Stage 8; drawn with pips before) and the pot, which dice visibly fly to and from. Nothing is drawn on the window art: previews, results, Spark and status sit in a strip under each window. An effects layer lies above the board and below the controls and banners; flying dice use it.

## Rules the frames keep
- Every zone has a fixed frame for a given screen and player count (the window zone's height and so the table's depend on the player count, Ben 2026-12-05): no state moves anything (armed, results, Purgatory, loans, a die joining or leaving, the final round).
- Taps 44 pt or more. The safe areas hold nothing but the background.
- Type: Cinzel Bold for titles, names, numbers, the bottom button and tokens; EB Garamond for sentences. Five sizes on a turn screen (five at most): 13 (labels, plates, tokens, die tags, the card), 16 (sentences: the hint, the strips, the ledger's note and its word TOTAL; the name on the table), 20 (the bottom button; the ledger's rows and "from 630", Stage 8g, Ben's card "19–20 pt, bone (Rec.)"), 24 (the ledger's total, a size up from its rows, Stage 8g), 40 (PURGATORY, and the score on a tight table), 56 (the score on a roomy table; Stage 4, layout B, Ben 2026-12-05). Six sizes exist, never more than five on one screen: the ledger (24) and PURGATORY (40) are not shown together (Purgatory has no ledger; Stage 8h deleted version A, which had one). No text under 13.0 points and no Garamond under 16.0, in real points at every size: font pixel sizes are rounded up, never down.
- Boxes: no turn-screen state draws more than 26 rounded rectangles or painted pieces at 4 players (dice, tokens, buttons, strips with a frame, filled plates, the table, the card). A painted kit piece counts as the one box it takes the place of (Stage 7b; `shape_counts` counts a control wearing a kit piece as a box, the leader's plate as a plate). A plain plate is words with no box, the pot is a round dish, and a ring on a die is the die's own outline, not a second box; a painted die is one die, ringed or not (`shape_counts`, Stage 8).
- Corner sizes of what is still drawn flat: 4 (rival dice's outlines and rings, tags), 10 (table dice's outlines and rings, the pot), 18 (the table). A rolled die is its painted face, with the face's own corners (Stage 8). Tokens, buttons, strips, plates and cards are kit pieces and have the pieces' own shapes (below).
- One job per color (swatches below).

## The kit (Stage 7b, Ben's card answers of 2026-12-06)
Every control, strip with a frame, filled plate and card is drawn from one set of painted pieces, `ui/kit.gd` (preloaded as `Kit`), made by `tools/kit_pieces.py` from the Sin pick's Take frame and rules panel into `assets/art/ui/kit/`. No screen styles its own controls: each is given its piece where it is made (`_token`, `_primary_v2`, `_pb_button`, `_pb_compact`, `_strip`, `_plate_v2`, `_top_bar`, `_table_card`, `_fill_rules`, `_sin_view`, `_fill_log_card`, `_frame_button`, `_name_fields`). A piece is a StyleBox drawn in the control's own rect, so no frame moves and every tap rect is what it was.

| Piece | What wears it | Words |
|---|---|---|
| Gold frame with fleur ends (`frame_gold`), with the shine | the one control to press now, on every page: the bottom button (Roll, Score the roll, End turn, Roll with Hubris or Glance, the Confirm of Feast, Superiority and Slow Drip), I'm Player n, Lock in, Close, Done, Pick Sins, Take, Continue match on the saved match's card (Stage 10b3), Rematch on the win screen (Stage 10b4), PLAY on the main menu (Stage 11b: drawn in the room under the painted word, with the room's own shine on the word, not the kit's on the frame; the dice are not part of it) | gold |
| Gold pill (`pill_gold`) | the armed token | gold |
| Pewter pill (`pill_pewter`) | every other button and token: the ability and Buy a die tokens, Cancel, Menu, Spark, Keep playing, the Menu sheet's six, Back, Next, Match log, Sins, Copy log, Deal them out, the player counts (the chosen one lit, in a bone rim: Stage 7e, Ben's card C3), the Sin pick's Back and its rules sheet's Close, New match on the saved match's card and Back on its question, TAKEN on the Sin pick (dimmed; Stage 7e, it was a dimmed gold frame), the name fields | bone (a token's cost line muted) |
| Red pill (`pill_danger`) | the confirm card's go-on button (Restart, Back to Sin selection, Main menu, and New match on "Start a new match?"), Restart match in the Menu (on the win screen until Stage 10b4, where Rematch took its place) | bone |
| Wood, no rim (`inset_wood`, `inset_danger`) | not a button: an "Always on" token, Choosing in a strip, the Purgatory plate (red), TAKEN BY on the Sin pick, the Copy card's box | as before |
| Wood in a thin colored rim (`inset_wood` under `rim_tint`, drawn slim) | what firing would do and Picked in a strip (the targetable color; Picked lit), the leader's plate (leader silver), FINAL ROUND (bone), Strike's, Deal's and Grasp's choice buttons (the chooser's seat color), a die's tag (bone for Feast's POT +90, orange for a borrowed die's; Stage 7c) | as before; the leader's words and crown are leader silver |
| Pewter panel, nine slices (`panel_pewter`) | every card: the Menu, the confirm, Test notes, How to play's rule, a Sin's card, the match log's list | as before |

- States keep their meaning. Off: the piece at 45% (a token and a choice button dim whole, words too, as before). Pressed: the piece 15% darker. Armed: the gold pill and "Armed" in gold. Chosen: the pewter pill lit. Cancel and Spark: pewter. Danger: red wood.
- Slim: at a strip's 44 points a pill's rim took the room of two lines of words, so strips, the leader's plate, FINAL ROUND and the choice buttons draw the same pictures as nine slices with small corners (a rim of about 2.5 points, 2 on a plate). This is how it was built, not something Ben chose; see `build/main_screen/handoff_stage_7b.md`.
- The shine (Ben: "Wood + rim + shine (Rec.)"): the main menu's pale-gold band, with the room's own numbers (`Room.SHINE_BAND`, `SHINE_S`, `IDLE_S`, `SHINE_LIGHT`), crosses the gold frame's metal left to right every 5.5 s. Its band and timing are the room's; its strength is the kit's own (`Kit.FRAME_SHINE`, 0.8: chat recommended it in Stage 7c and Ben approved it on 2026-12-06, Stage 7e card A1; the main menu's own shine as it is): at the band's middle the lit gold goes 0.8 of the way to pale gold, and the wood under the words takes none (the picture's wood is darker than the shader's `metal_from`, measured on `frame_gold.png`). Until Stage 7c the shine layer kept a stale size instead of its button's, so its lower rim's light fell across the words and the lower rim was never lit; it now has its button's rect (`kit_test` checks it). Nothing else has it. Its place comes from the engine's clock (`Time.get_ticks_msec`, as the candlelight's swell does; no tween, no shader TIME), so a redraw does not restart it. Held (no band) while still, headless or with Reduce Motion on; `TableScreen.shine_still` puts the band at a fixed place for the contrast check.
- The wood is never stretched on a large piece (Stage 7c, Ben, 2026-12-06: "Tile the wood (Rec.)"): on the panel (every card) and on a slim piece (a strip, a choice button, a plate) the wood repeats at its own size, the Take frame's scale, each repeat mirrored so the grain runs on across the join, and what is left over is split in two so both ends meet the corners (`Kit.Piece.spans`, `tiles`). The panel's rim repeats along its sides the same way; a slim piece's thin rim still stretches along its sides. A pill's and the gold frame's middle stretch sideways as before.
- Gold metal is only on the one control to press now and the armed token. On the Sin pick only Take is gold (the RULES word and the two arrows are bone since Stage 7e, Ben's card A4); its rules sheet keeps the gold panel it was approved with.
- Words on the gold frame start on the wood, between the fleur ends (0.58 of the button's height in from each end); a long line steps its size down to fit there (`_fit_words`, never under 13).

## Type rules (Stage 7c, built in step 4)
Ben, 2026-12-06: "are we adjusting text as well? still a lot here that doesnt match". On a card he picked all four: "Player colors", "Big headings", "Small labels", "Score and dice text". The fonts and the sizes stay as they are (Cinzel Bold; EB Garamond for every sentence, never under 16; 13, 16, 20, 40 and 56, at most five on a page; the Sin pick keeps its own, approved with it). All of it is live text with color and a shader: no painted pieces, no credits.

The styles live in one place, `ui/kit.gd` ("The text styles"): one ink for each job a text does (`Kit.INK`, read with `Kit.ink("label")`; a job that is not there is an error), the four seat colors (`Kit.SEATS`), and the gold leaf (`Kit.gilt`). The table screen's color names (`BONE`, `GOLD`, `MUTED`, `SEAT_COLORS`, `DANGER`, `BORROWED`, `VERSION_INK`) point at the kit's, so every screen, the Sin pick, the match log and the room's version line included, reads its text styles from there. A text is given its style where it is made.

Ben's card answers on the mockups (2026-12-06), then on three gaps found during the build:
- Headings: "Mixed (Rec.)". Player names engraved in their seat color; PURGATORY engraved in red; gold leaf for FINAL ROUND and the win title. During the build: "Page and card titles: gold leaf, as in the approved mockups. "Only" in my heading answer meant the colored headings: names in seat color, PURGATORY in red, the win title in gold leaf. FINAL ROUND is gold leaf too."
- Gold words: "Gold for labels only (Rec.)". Gold ink on the round line and section labels (the Test notes labels and lead phrases included); bone words on pewter buttons and tokens, the plates' scores and POT; the gold frame's own words stay gold. During the build: "Gold small texts: the section labels (PLAYERS, ENTANGLING ALLURE) and ability names on cards (Sin card and choice card, matching the Sin pick). Win screen scores stay bone; How to play's page count goes warm muted."
- The rest: "Yes to all (Rec.)": the jewel-tone seat colors, the warm muted and warm bone text, styled die tags. During the build: "Die tags: kit wood tags as you recommended (orange rim for borrowed, bone rim for Feast's POT +90, bone words; NEW / FROM P2 / NEXT TURN in warm muted, orange while arriving)."

This replaced one rule Ben approved before and changed colors. Named here so they are not lost in the list:
- "Gold has one job" (Controls, below) read: gold, ink or metal, is only on the one thing to press and the armed token. Now gold metal keeps that job alone, and gold ink also names things (leaf headings, the round line, section labels, ability names on cards). What is lost: gold words no longer mark the one thing to press by themselves.
- The gray muted (`#b9b0a6`) is now a warm muted; the big score went from bone to warm bone; the four seat colors changed; the win title went from the winner's seat color to gold leaf (the winner's window and the standings still carry the seat color).

| Job (`Kit.INK`) | Font, size | Ink | What it is on |
|---|---|---|---|
| title | Cinzel Bold 20 (22 and 30 on the Sin pick), 13 (FINAL ROUND), 40 (the win title) | gold leaf (`Kit.gilt`), on gold `#d8b15a` | a page's or a card's title (New match, How to play, Menu, Match log, Test notes, Restart the match? and the other confirms, a Sin's card, the Sin's name and its rules sheet's title on the Sin pick), FINAL ROUND · BEAT n, Player n wins |
| a name as a heading | Cinzel Bold 40 (the pass page), 20 (the secret pick) | engraved in the seat's color (`Kit.gilt(label, true)`) | the player's name on the pass page and the secret pick |
| PURGATORY | Cinzel Bold 40 | engraved in danger red | the band on the table |
| label | Cinzel Bold 13 (16 on Test notes) | gold `#d8b15a`, flat | ROUND 4 · TO 1000, PLAYERS, ENTANGLING ALLURE, the Test notes heading, section labels and lead phrases |
| ability | Cinzel Bold 13 (a choice card), 16 (a Sin's card, the Sin pick) | gold, flat | an ability's or a choice's name on a card: a Sin's card, the choice buttons on the table (Lose 50, Lend a die, a copy's name), the Sin pick |
| frame | Cinzel Bold 20 or 16 (stepped down to fit), 13 (the armed token) | gold | the gold frame's own words, the armed token's |
| button | Cinzel Bold 13 (tokens, Menu, Spark), 16 (page buttons) | bone `#efe6d2` | words on a pewter or red button and on a token; a die's tag |
| plate | Cinzel Bold 13, 16 | bone | a plate's score, POT n, the standings' scores on the win screen |
| body | Garamond 16 (20 on How to play's card) | bone (cream) | hints, results, card words, rules |
| emphasis (Stage 10d2, the Hubris odds only) | Garamond 16, bold (weight 700) | bone; the chance to win bold in gold `#d8b15a`; the 0 in danger red | on the Hubris card: the number to beat ("Beat **130**"), the chance to win ("About **4 in 10**"), "**80 more**", and the losing 0 in red |
| muted | Garamond 16 and 20; Cinzel Bold 13, 16 | warm muted `#c2b49a` | secondary sentences ("from 630" and the ledger's row labels and note, Stage 8g, "Pass the phone to", "Pride · 0 points"), a token's second line ("Free", "50 points", "Always on"), a name field's "Player n", How to play's page count, a Sin's name under its window, the words on a dashed slot (NEW, FROM P2; FROM P2 is orange only while its die flies in, Stage 7e), the room's version line |
| score | Cinzel Bold 56 (40 on a tight table); 24 (the ledger's total) | warm bone `#f2e2bd`, flat (leaf is for headings) | the turn's score on the table, the ledger's total |
| ledger (Stage 8g) | Garamond 20 rows, Cinzel Bold 16 TOTAL | amounts bone, TOTAL gold label ink | the ledger's amounts (bone, right-aligned on one edge) and the word TOTAL (label ink, gold) |
| a seat | as the text it is | its jewel tone, flat under 20 points | name tags, "Player 1 · Wrath", "Your turn", "Choosing", the standings' names, who chooses on a choice card, the active window's edge, a choice button's rim |
| meaning colors | unchanged | leader silver, targetable teal, borrowed orange, danger red | as before |

- The one exception to plain sentences (Stage 10d2, Ben's card "Add emphasis to Hubris (Rec.)", after 10d's first half: "the number to beat and the 80 in bold, the 0 in red, as mocked; an exception to the plain-sentence rule for the odds only"): the Hubris card's three sentences are set with emphasis as the mockup has it (`build/main_screen/stage10c/mockups/iphone/hubris.png`): the number to beat and "80 more" in Garamond bold, the chance to win in bold gold (the filled marks' gold), the 0 in danger red (`_rich_text`, a RichTextLabel; its plain words are the same as before). The chance to win in bold gold is the mockup's, past what the card named; Ben kept it (card "Keep it (Rec.)", asked during 10d2). No other sentence takes bold or a color in its words.
- Gold's job: see Controls ("Gold has one job as metal and one as ink").
- Gold leaf (`Kit.gilt`, `Kit.gilt_shader`; the mockup's shader, `scratch/stage7c/type_screen.gd`, a mockup kept local only, not in git). `Room.LETTER_SHADER` lights a painted picture through a mask of its letters; live text has no picture, so its approach is used with the glyphs as the mask: a gradient down each line of leaf (pale `#ffe9a8` at the capitals' top, `#e2b85c`, deep `#a8742c` at their foot) with a fine grain; the edges of each letter that face up and left take a glint and the edges facing down and right a shade; no channel is pushed past 1 (LETTER_SHADER's headroom rule). Engraved in a color, the three tones are made from that color. The engraving's depth is its own pass: a second label under the heading (meta `gilt_shadow`), the same words a little lower in a dark ink, made the same as the heading at each of its redraws, so a heading whose words or size change later keeps its shadow; it is not a text of its own, and a check that walks every Label skips it by that meta. The leaf does not move, so there is nothing to hold for Reduce Motion. It reads each glyph's neighbors in the font's atlas for the glint and the shade; it has run on this PC's GPU only (Vulkan, Mobile renderer), not on a phone.
- Seat colors: rose `#f08ba4`, sapphire `#7fb5db`, emerald `#34c771`, amethyst `#bb94ff` (before Stage 7c: pink `#ff8fc7`, blue `#6fb8ff`, green `#7fe08a`, violet `#c3a0ff`). Checked by `tools/seat_colors.py` (CIE Lab dE76 between two seats, seen normally and with deuteranopia and protanopia simulated, Machado, Oliveira and Fernandes 2009, full severity): the closest two are 50 apart normally, 20 with deuteranopia, 20 with protanopia; the old set's were 34, 3.4 and 6.9 (blue and violet). The closest to a color that already means something (gold, teal, orange, danger, silver, bone): 23, 13 and 9.8. They are darker than the old set (luminance 0.39 to 0.43; before 0.44 to 0.60) and no darker: under 0.385 a seat's words on a wood strip fall under 4.5 : 1. A seat is never told by color alone: its name or tag is beside it. The check is a simulation, not a test with color-blind players.
- Contrast, Stage 7c's measure (its tools stay in `scratch/`, local only; the check of every state on four sizes since Stage 7d is `tools/audit_shots.gd` with `bright=1 contrast=1`, then `tools/audit_contrast.py`, below): measured on the built game with the candlelight at its brightest swell and the shine's band over the gold frame's words (`scratch/stage7c/contrast_shots.gd` with `screen=res://tools/bright.gd`, then `scratch/stage7c/built_contrast.py` -> `build/main_screen/stage7c/contrast_built.txt`; iPhone and SE; the states of the mockups, so not every page). Against the brightest 5% under each text: no text under its mark, but for the 17 turn-screen texts behind the confirm card's scrim (covered; the same 17 as in Stage 7b's check) and the tokens drawn off (exempt). The lowest small text on the table 5.5 ("780, no score this turn"). Gold leaf: titles 8.3 to 8.5, FINAL ROUND 7.1, Player 2 wins 9.7; a name engraved in its jewel tone 8.4 (40 pt) and 9.7 (20 pt); PURGATORY in red 6.0. Gold labels 9.1 on the page; an ability's name on a choice button 5.3. The gold frame's words with the stronger shine over them: 5.3 (16 pt) and 5.4 (20 pt). The score in warm bone 13.3. Seat colors as flat text against the brightest ground measured under seat-colored text: 4.8 to 5.2 on a wood strip, 6.2 to 6.7 on the felt, 6.5 to 7.0 on the dark page, 7.0 to 7.6 on a candlelit page. No seat color is drawn as words on a plate: a plate's name tag sits on the page, and the leader's plate is silver. Not in those states, so not measured: the die tags, the Sin pick's leaf (the Sin pick's own check, `tools/picker_contrast.py`, covers its texts).
- Contrast, Stage 7e (every captured state, 118 a size, on the iPhone, the SE, the iPhone 17 and the iPhone Max; `bash tools/audit_all.sh "bright=1 contrast=1" bright main_screen/stage7e`, then `python tools/audit_contrast.py build/main_screen/stage7e` -> `build/main_screen/stage7e/contrast_summary.txt`): against the brightest 5% under each live text, two texts under their mark, both on the Sin pick behind its open rules sheet: BACK 3.2 and PLAYER 1 3.7 (the iPhone Max only PLAYER 1); the same two as Stage 7d. The SE's third from Stage 7d, the choice card's second line, is gone with the card's new wording.
- Left as they were, not named by any answer: the Sin pick's "PLAYER n" line at its top and TAKEN BY Pn (bone), and a name typed into a name field (bone).

## Points and shapes
Every size on this page is in layout points. The game reads the screen's size in real points (on a phone or tablet: the window's pixels divided by the screen's scale; in the tests and screenshots: the faked device) and picks the layout scale from it:

- scale = the larger of 1 and the smaller of (width / 393, height / 852). A phone keeps its own points (393 x 852 and 375 x 667 are drawn 1 to 1). A squarer or larger screen is drawn at a scale that makes it 852 layout points tall, so it is wider than 393, never wider than the screen. The scale is never under 1, so nothing is drawn smaller than its size in real points.
- If the safe height at that scale is under what the turn screen needs (633 points), the scale is lowered until it fits. No size on the list below needs this.
- A screen under 800 layout points tall uses the tight sizes: a window zone up to 118 tall, tokens 52, the bottom button 48. Taller ones use up to 150, 56 and 52. Where the table would be under 162 (its tight layout), the window zone gives up the difference, down to 100 (the iPhone SE: 114). Then the window zone is cut to this player count's windows (a window is as wide as its column allows), and where that leaves a roomy table under 245.5 (the roomy rows with the 56 score) the windows give the rest: on the iPhones at 2 and 3 players the windows are 134 to 144 tall instead of 150.
- On a desktop with no faked device the point size is guessed from the shape: 393 wide for a screen at least 1.95 times as tall as wide, 375 wide from 1.7, else 852 tall. The tests use this at 1080 x 2340 (393 x 851.7) and 1080 x 1920 (375 x 666.7).

Every resize (a fold or unfold, a rotation, an iPad window changing size) reads the size and the safe area again and draws the turn screen at the new size. The match is not touched by a resize.

## Zones, portrait
Page: 16 pt sides; 6 pt below the top safe area, 8 pt above the bottom one; 8 pt between zones. Top to bottom: top bar 44, seat row, table, hint 44 (two lines of 16), tokens 56 (52 tight), bottom button 52 (48 tight). The seat row is the window zone (as tall as this player count's windows, at most 150, or 118 tight) plus plate 22, rival dice 51 (two rows of 24), strip 44, with 4 pt between them (129 in all under the windows). The table takes what is left, up to 360; on a screen taller than that needs, the spare height sits between the table and the hint, so the controls stay at the bottom.

The top bar, the seat row and the table use the whole width. The controls (hint, tokens, bottom button) are at most 430 wide and centered.

## Portrait only
Portrait only (Ben, 2026-11-29). The game is locked to portrait, so no landscape size is laid out, captured or tested; an iPad is tested in portrait and in its portrait-shaped split windows (half and third). The code still has the landscape arrangement (controls in a column on the right) for a screen wider than tall; nothing reaches it on a device.

## Seats
Equal columns, 8 pt apart, across the board. Each window is as wide as its column allows, capped by the window zone's height (shape 0.78, the art's), centered and standing on the plate line; so windows grow at 2 and 3 players; the window zone is as tall as the windows, so at 4 players on a phone the zone is 108 and the table takes the rest. The plate, the rival dice and the strip are as wide as the window plus 40, at most the column.

- Window: the art masked to its arch (the art's corners are clear; no square frame is drawn). The active seat lights up in place: an arch outline in its seat color, and its window moves (Stage 9, D: living portraits at the table): its Sin's frames as on the Sin pick (`ui/sin_live.gd`; Greed idle only), Wrath his puppet, on the same tiers (since Stage 11a the frame due now on every phone, never two mixed; Wrath's puppet posed every frame on newer phones, in steps on A10 and older) and holds (still, headless, Reduce Motion, including the Menu's switch flipped on the page, and under the main menu: it shows its still, as every other seat does). Only that Sin's frames are in memory (`SinLive.focus`, `TableScreen.table_live`); the pass page has no moving window, but since Stage 10a it loads the next player's Sin's frames on a thread (not for a seat the Master holds), so their window moves from the first frames of their turn screen. Since Stage 10a the frames and stills have mipmaps and the window draws with them (at 4 players on an iPhone a window is about 255 px from 640 x 820 art; without them each new frame aliased in its own way, Ben's "fuzz"). A seat the Master holds does not move (his look is in its window); on the fall itself the window keeps moving under his look as it fades in. While its frames load, the window shows its first idle frame, which differs from its still (the frames' own grade). A seat you can fire on gets the targetable outline; one that cannot be picked is dimmed; in Purgatory the art darkens and the outline is danger red.
- Plate: the name and the score, 13. One form for the whole row: PLAYER 1 to PLAYER 4 where every plate has room, else P1 to P4 on all of them. A plain plate is words only (Stage 7e tried the quietest piece, `inset_wood` with no rim, and stopped: at 4 players it takes Purgatory and Spark armed out of turn to 27 boxes and nine dice to 29, over the 26 limit); the leader's is the kit's wood in a thin rim of leader silver, with a small crown and its words in leader silver; on a tie for the lead no plate has it (Stage 10b: a tie for the win is a draw; from Stage 7e, Ben's card B3, the later seat had it); in Purgatory, the kit's red wood.
- Rival dice: 24 pt, painted faces (Stage 8), 3 pt apart, two rows at most; past what two rows hold they shrink to fit. The active seat's dice are on the table, so its own row is empty. A borrowed die is ringed in the borrowed orange once a roll was made with it; until then it waits as a dashed slot after the old roll (Stage 7e, Ben's card B2; audit 2.3: the old roll's last die was ringed).
- Strip (44 tall): one thing at a time, in this order: Spark of Rage on another's turn (a 44 pt button), what firing would do (the kit's wood in a thin rim of the targetable color), Picked (the same, lit), why it cannot be picked, Choosing (plain wood), what the last ability did to this seat, else the seat's status (Your turn, In Purgatory, Armed, Slowed, 1 die out; Slowed was Lethargic until Stage 7e). Garamond 16 on up to two lines; words that would take three are set in Cinzel Bold 13. Words with no frame use the strip's whole width ("In Purgatory" broke into two lines; Stage 7e, audit 3.5). In a framed strip (what firing would do, Picked), words too long for one line of 16 are set in Cinzel Bold 13, broken where the two lines come out most even (Pay 50 / or a die), when such a break fits; two lines of 16 sat 4 to 5 px from the rim (Stage 7e, audit 3.6). Since Stage 10d, while the target card is up (Controls), what firing would do, Picked and why not are its rows, so the strips show each seat's status meanwhile.

## Table
One node (`TableSurface`). Since Stage 6 (Ben, 2026-12-05, mockup 2) its fill is a dark oxblood baize drawn by a shader, inside a wood rim drawn from the home room's table top (`assets/art/room/table_top.png`), 9 pt wide on a roomy table and 6 on a tight one, inside the padding, with the 18 pt corner. It is drawn in the node's own rect, so no frame moves, and it is still the one rounded rectangle the table counts as in the box rule. Swapping the fill changes nothing else.

Behind the board (Stage 6b, Ben, 2026-12-05: "Candlelight only"; it replaces Stage 6's baked room): candlelight drawn in code, with no picture. The page's dark, a warm pool of light centered on the table's frame and spilling a little past its rim (an ellipse 1.08 times the table's half width and 1.30 times its half height), and corners darker than the page. It is the turn page's background layer, under the board, the effects layer and the controls, and reaches the screen's edges. The only motion is a very slow swell of the pool's strength (8% at most, waves of 6 to 15 s), held while still, headless or with Reduce Motion on.

The same candlelight is behind pass the phone, the secret pick, the win screen, How to play, the match log and Test notes (Stage 7b, Ben, 2026-12-06: "Yes (Rec.)"), with its pool on the page's subject: the player's window, the dice to pick from, the rule's card, the log's list, the notes card (`_page_bg`; `page_glow` is the light of the page filled last). Setup and a Sin's card have it too (Stage 7c, Ben, 2026-12-06: "Yes, both (Rec.)"): on setup the pool is on the player count, the two start buttons and the name fields, on a Sin's card it is on the card. The cards over the turn screen (the Menu, the confirm) have none.

- The inset (Stage 7c; Ben, 2026-12-06, on the header block: "this area is also oddly spaced"): everything on the felt (the name, the score, "from 630", the ledger, the dice, the pot) starts one inset from the rim's inner edge: 8 on a roomy table (17 from the table's edge), 4 on a tight one (10 from its edge). Ben's cards during the build: "one inset for everything on the felt, 8 pt gaps between dice, dice at 4 players 59 on the iPhone", "The 60 was a proposal number, not a requirement", and "4 pt inset on the SE's short table, 8 pt on the roomy table. SE dice at 4 players 55. Same inset for everything on the felt within each table size." The header's gaps are set between the letters' ink, not their line boxes (`NAME_INK_TOP`, `SCORE_INK`, `FROM_INK_TOP` (Stage 8g: 3.7, the ink of "from 630" with its f) in `ui/table_screen.gd` say where each text's ink sits in its row; measured on screen by `tools/header_shots.gd` and `header_boxes.py`; a new font or size means measuring them again).
- Roomy (a table 229.5 or taller, `ROOMY_MIN`; the window zone makes it 245.5 or taller in portrait): the name and Sin (16) on the top line, its capitals' top on the inset; 8 under them, ink to ink, the score (56 in a 60 row, warm bone: the roll's value after the roll, your total before it, 0 in Purgatory); 8 under the score's ink, ink to ink, as the name's gap (Stage 8, Ben's card "8 pt gap (Rec.)"), "from 630" (Garamond 20, warm muted, one line: the points before the roll), or before the roll what the dice are ("3 dice ready", "In Purgatory"), or in Purgatory "780, no score this turn"; the band (44; 125 from the table's top, where it was but for 3); the pot at the top right (a round dish, 56), its top on the name's cap height; under the pot, the ledger (below); the dice along the bottom (56 pt, larger where the table has free height, see Dice).
- The ledger (Stage 8g; Ben, 2026-12-07: "we still need a better way to display this information. Its too tight and hard to read"; cards "A: ledger (Rec.)" and "19–20 pt, bone (Rec.)"; it replaces the line under the score, 780 → 870 · −50 die → 820, and its shortening rules of Stages 7e to 8: the short names, `LINE_TIGHT`, and the breaks at " · "). A column 150 wide, right-aligned to the pot's right edge, from 2 under the pot's dish to 2 above the dice (`t_ledger`): a row for the roll (Roll +150), then a row for each later change this turn in order (Feast +90, Buy a die −50, Bite +20, Spark +10, ...), Garamond 20 on a 22 pitch, the label warm muted on the left, the amount bone on the right, every amount right-aligned on one edge; a thin rule (warm muted at 60%); then TOTAL (Cinzel Bold 16, gold label ink) and the total (Cinzel Bold 24, warm bone), the player's points. The big number is the turn's total change so far, from and TOTAL's difference (Stage 11a, Ben's card "The turn's total change (Rec.)"; until then it stayed the roll's +N, 7e's B1): +90 after the roll, +180 after Feast, +130 after a die bought. After a change later in the turn it counts from what it showed to the new total change, up or down, in steps of 10 over 0.45 s with rate-limited ticks and a haptic when it lands (`_count_change`); with Reduce Motion too (a count is not a movement); still and headless it is whole at once. A bonus that is part of the roll (Slow Drip, Hubris, a copied die, Whisper) is a note under the Roll row (Garamond 16, warm muted: incl. Slow Drip +40, incl. Hubris +80, Hubris lost: you needed to beat 100, you rolled 40 (Stage 10c, Ben's card "\"needed to beat 100\" (Rec.)"; Stage 10b4 said "you needed 110"), incl. copied 6, incl. Whisper +20), not a row, so the rows add up to TOTAL; Slowed and Out of Purgatory are notes too; a roll with two notes joins them with " · ", on two lines where one does not fit. From and the rows always make TOTAL (`TableScreen.ledger` logs an error if they do not; the sums check, `tools/audit_sums.py`, reads the ledger). The ledger never meets the band's card or PURGATORY or the dice. While the band holds a choice card it is TOTAL alone, above the band (Stage 8h, Ben's card "TOTAL only (Rec.)"; a row, the rule and TOTAL would need 50 of its 48). Otherwise TOTAL's ink keeps at least 8 above the dice's row (`LEDGER_TOTAL_CLEAR`; Stage 8h, Ben's card "Merge sooner, keep 8 pt (Rec.)"; until then its box ended 2 above it and its ink about 4.5; TOTAL's figures sit 2.5 inside their row, `LEDGER_TOTAL_INK_FOOT`, measured in 8g; 6 or more dice are drawn smaller, centered in the row, so they sit further off). Where its room is short it is shortened in this order (`_fill_ledger`): the note goes; the oldest rows merge into one Earlier row (their sum), until one row is left; then TOTAL alone. On the iPhone and the iPhone Max: Feast then a buy keeps every row at 4 players and merges Roll and Feast into Earlier at 2 and 3; the worst case (Slowed, Feast, a buy, then Wrath's Spark) merges into Earlier at 2, 3 and 4 players on the iPhone, and at 2 and 3 on the iPhone Max, where at 4 it keeps its four rows and drops its note. Before the roll there is no ledger. Purgatory has none: nothing changes a player's points after a roll in Purgatory, no buy and no ability, and the band holds PURGATORY (Ben's card "B, no ledger (Rec.)"; Stage 8h deleted version A, the ledger above PURGATORY, and its switch). The score's box and "from 630"'s stop 8 short of the ledger's column.
- Tight (under 230, the SE only, a size not designed for): the score (40, 120 wide), its digits' top on the inset, with "from 630" beside it; no name line (the lit seat and its plate name the player); the pot 48, its top on the same line as the score's digits; the band 2 under the pot; the ledger's column in the band's right part, from the band's top to above the dice, shortened to fit as on a roomy table (on the SE's 162 table only TOTAL fits) and gone while the band holds a card or PURGATORY; the dice 48 or larger.
- The band is the only place a card or PURGATORY goes, so nothing ever covers the pot, the score, "from 630", the ledger or the rolled dice. Empty, it is part of the table. One exception (Stage 8b, Ben's card "Much bigger (Rec.)"): the Master, head and shoulders, stands on the felt behind PURGATORY, across the band and the words above it, on the fall, while he watches the escape roll, and on its end. His rect is MASTER_W (0.92) of the felt's width at most, standing MASTER_GAP_PT (6) above the dice's row, the widest whose drawn shape stays 6 clear of the pot's dish (`_master_rect`); he never covers the pot or the dice. He is the felt's first child, so every word is drawn over him; the name, the big number and the line under it fade while he is up (Ben's card "Fade the header while he's up (Rec.)": their alpha is 1 minus his presence) and come back as he goes; PURGATORY stays in front at full. Contrast over him (`tools/master_contrast.py`, every frame of the fall, the iPhone): PURGATORY 3.35 : 1 at its worst frame against the brightest 5% under it (mark 3), 6.0 against the mean; the words that fade are not read while faded and never meet him at full; the hint is under the table and he never reaches it.
- Dice: full size is the base (56 roomy, 48 tight) grown into the table's free height under the band (4 of it kept), never past five across and never over 72 (59 on a 393-wide phone at 4 players, 55 on the SE at 4; 60 and 59 until Stage 7c's inset). 1 to 5 at full size, left to right from the same place; 6 or more in the same row, smaller. The look (Stage 8; Ben's cards "Painted ivory, SpriteCook", then "Use, light evened (Rec.)" and "Keep it (Rec.)", then after Stage 8c "Yes, cool ivory a touch (Rec.)", "Dim less, gray it (Rec.)" and "Keep squared (Rec.)"): a rolled die is its painted face, aged ivory with a silver edge, inked pips and a thin dark rim (`TableScreen.PLAYER_DICE`, `assets/art/runtime/dice/player/`, cut from SpriteCook sheet 2bb095a0 by `tools/player_dice_cut.py`, each face brought to the six's mean light, the ivory cooled a touch (Stage 8d: its yellow, b*, kept at 0.75 and its red, a*, at 0.5, the lightness unchanged; about Lab 82, 1, 22, where 8c's was 82, 2, 29), squared to the die's square); a 4, 5 or 6 at full light, a 1, 2 or 3, which scores nothing, the same face opaque at 0.6 of its light and half way to gray (`_Face.DIM_LIGHT`, `DIM_GRAY`, a shader; Stage 8d; in Stage 8c it was the face at 45% opacity over the felt, `Kit.OFF`); an unrolled die an empty outline; the die's own box has no fill, so a ring (Purgatory's red, the escape's bone, a borrowed die's orange) is drawn over the face's edge. Until Stage 8 a scoring die was a flat bone square with dark pips and a low one an outline with muted pips. Dice taken or lent this turn wait as dashed slots marked FROM P2 (the fallback NEXT TURN, which no legal move reached, was deleted after Stage 8b; a die with no label logs an error); a die held from another player and not yet rolled waits the same way before the roll (Stage 7e B2); a die bought waits dashed, marked NEW. A borrowed die has an orange outline and a tag (P2 · turns left) along its foot, its face drawn smaller above the tag; the tag is the kit's wood in a thin orange rim with bone words, and Feast's tag (POT +90 on one line, above the die it will give up, at least as wide as the die; until Stage 7e it lay across the die's top and hid its upper pips, audit 3.3) the same in a bone rim (Stage 7c; they were flat orange and bone boxes with dark words). A tag's words sit 2 points inside its rim at top and bottom (`TAG_PAD_Y`; Stage 7e, audit 3.3: they sat on the rim). The words and dashes of a slot (NEW, FROM P2) are warm muted; FROM P2 turns orange while its die flies in and back once it lands (Stage 7e, Ben's card A4; before, they were orange the whole time).
- Choice card (Strike, Deal, Grasp copies): in the band on every table, roomy and tight (Stage 7e, Ben's card C1: on the SE it ran off the screen's right edge; it no longer covers the score or its line, Ben's card C3), its buttons the kit's wood in a thin rim of the chooser's seat color, as wide as what is on it and centered: who chooses (or Copy) then two or three 44 pt buttons. The card has no wood strip of its own behind them (Stage 7e, audit 3.7: its buttons sat on its edge). It is written for the player who chooses, in Ben's words (Stage 7f, card 3, "Clearer second lines"): Strike, Lose 50 with no second line, and Lend a die over for P3's next 2 turns; Cut a Deal, Pay 50 with no second line, and Lend a die over for P1's next turn. The seat named is the one whose turns the die is lent for, the player using the ability, by its tag (Pn, or a typed name's 3 letters). The chooser's name heads the card, else its tag, and a button's width is set by the widest tag (3 letters), so a long name never moves a button (`_table_card`). It fits the band on all four sizes with the longest names (`test_stage7f`); if it ever does not, the game logs an error. While it is up the hint says what happened (Player 1 used Vengeful Strike on Player 2.), not the choice again.

## Controls
- Hint: the only instruction on screen, two lines of Garamond 16. Hidden while the target card or the Hubris card covers its place (Stage 10d), and while the Menu or a confirm card is open over it (Stage 7e, audit 3.9: the Menu card cut it in half). After an ability it says what happened until the next tap. While a choice card is up it says what led to it. A long press on a token, or a tap on a dimmed one, puts that token's detail or reason in it.
- Tokens: the Sin's two abilities and Buy a die, in one row, each a third of the column less the gaps. Name and cost only (Cinzel Bold 13 on two lines). An ability that cannot be used now is dimmed (45% opacity), not explained in a row. The Vig and Slow Drip say Always on.
- Armed: the armed token is the gold pill and says Armed in gold; Feast and Superiority (and a Grasp copy of Feast or Slow Drip) are confirmed on the bottom button; Cancel, pewter, takes the third place (Buy a die's). The gold frame is only on the bottom button.
- Bottom button: the turn's action (Roll, Roll to escape, Score the roll, End turn, Roll with Hubris, Roll with Glance). While an armed ability waits for a tap on a window, a choice or a confirm, it is not shown; its space is kept.
- Spark of Rage on another's turn is a pewter button in Wrath's strip; armed, it says Cancel. Since Stage 10d (Ben's card "All of it (Rec.)"), when the turn player's roll of this turn is its one target, the button names the die ("Spark P1's 6", Cinzel Bold 13, on two lines where one does not fit) with a pulsing ember glow round it, and a tap Sparks that die at once; the die is ringed in the ember color (`SPARK_EMBER`), Wrath's window has an ember glow with a few rising embers (`_SparkGlow`, held while motion is held), and the hint says "Wrath may Spark your 6 before you end your turn." With another player's roll open to it too, it arms and a player is picked as before, so no target is hidden (`spark_named`).
- The target card (Stage 10d, Ben's card "Target card from the button (Rec.)"): while an ability that picks a player is armed on the turn screen, the kit's pewter panel covers the felt from the band's top down over the hint's place to above the tokens (since Stage 10d2, Ben's card "Start under the score (Rec.)": the name, the big number and TOTAL stay in view above it; the ledger shows TOTAL alone meanwhile, as under a choice card). Where the heavy frame leaves its rows no room (the iPhone at 3 and 4 players, the iPhone Max at 4), it is the kit's slim strip edge instead (inset wood in a 2.5 pt warm muted rim, the words 12 in from the sides and 10 from the top and foot; Ben's card "Slim rim at 4 players (Rec.)"): the ability's name and cost (or FREE) in gold leaf at 20, what it does in a Garamond 16 sentence, then a row per other player: their window (34 wide, where the row's words leave room), Pn · points in their seat color (Cinzel Bold 16), what picking them does or why not (Garamond 16: Lose 50 or lend a die, Superiority: you lose 20 too, Reroll 6, No roll yet) and PICK (pewter, 44; off at 45% with a reason, lit "Picked" once picked). Rows are 52 tall; where the card is short they are 44, then the sentence goes, then (the SE) they sit 4 apart, and if they still do not fit the game logs an error. The windows still take the tap. The rows' words are the windows' badges', so nothing is decided on the card (`_target_card`, `_target_row_words`).
- The Hubris card (Stage 10d, Ben's card "Marks + words (Rec.)"): while Hubris is armed before the roll, the same panel from the line under the score down over the hint's place: HUBRIS in gold leaf, "Beat 90 (Player 4's last roll) with your 3 dice.", ten marks drawn in a row (gold filled for the chance to win, in tenths, the rest outlined in warm muted), then "About 4 in 10: the roll scores 80 more." and "About 6 in 10: it scores 0." (Garamond 16; "Under 1 in 10" and "Over 9 in 10" at the ends, so the two lines always add up to the marks; `odds_words`). Roll with Hubris stays the bottom button.
- The ledger takes a tap (Stage 10d): while nothing is armed and the band holds no card, a tap area over its ink (44 tall at least) opens the ledger card (Phase B).
- A window takes a tap: a target while an ability is armed; with nothing armed on the turn screen the seat card (Phase B, Stage 10d); else the Sin's card.
- Gold has one job as metal and one as ink (Stage 7c; Ben, 2026-12-06: "Gold for labels only (Rec.)"). Gold metal (the frame with fleur ends and the shine, and the armed token's pill) is only on the one control to press now and the armed token; the frame's and the armed token's own words are gold. Gold ink names things and is never pressed: a heading in gold leaf, the round line, a section label, an ability's name on a card. Every other button and token (pewter, red) has bone words, as do the plates' scores and POT. The score is warm bone. What changed from the rule as Ben approved it before ("gold, ink or metal, is only on the one thing to press and the armed token"): gold words no longer mark the thing to press by themselves; the gold frame, its fleur ends and the shine do.

## Motion
- A touch (Stage 10b4, quick win 2): every button and window on the table's pages (not the main menu, which has its own) answers the touch down with the main menu's press scale (`Room.PRESS_SCALE`, 0.97, over 0.06 s, `TOUCH_S`) and a haptic tick (`PRESS_BUZZ_MS`); with Reduce Motion on it fades to 0.75 of its alpha instead (`TOUCH_FADE`); while still or headless only the tick. Wired once per button as the page is built (`_touch_all`).
- Armed (Stage 10b4, quick win 9; changed in Stage 10c, Ben's card "Dim targets only (Rec.)"): while an ability with targets is armed, only the windows that cannot be targeted are drawn dim: a window refused with a reason at 40% as before, and one with no part in the ability at 0.5 of its light (`ARMED_DIM`). The felt (with the score, "from 630" and the ledger on it), the targets and the window of the player using the ability stay lit. In Stage 10b4 the felt and the user's own window dimmed too.
- The Master's tithe (Stage 10b4): his carved die (red-edged, as Purgatory's) forms in a flare in the band's middle after the roll lands, at most 60 points a side and never taller than the band (`TITHE_DIE_PT`), holds 1 s (`TITHE_HOLD_S`) and burns away; a 1, 2 or 3 then starts the fall as before. Not drawn while still or headless. Since Stage 10d2 (Ben's card "As mocked (Rec.)", after 10c; storyboard `build/main_screen/stage10c/mockups/storyboard_tithe_iphone.png`): the big +N counts up to the line (500 or 750 less the points before the roll) and holds there while the Master takes his tithe, then counts on to +N (`tithe_span`; a roll the tithe sends into Purgatory keeps its score and counts too); "TITHE AT 500" (or "500 · 750") in danger red, Cinzel Bold 16, comes in with a Quiet fade as the count stops, at the right of the "from 630" row, 12 points clear of that line's ink and of the ledger's column (`TITHE_LINE_GAP_PT`; at 13 where 16 does not fit; at the band's top right only where neither fits, which logs an error on a fall, PURGATORY's band), and stays for the rest of the turn, still and headless too. The Master (kind "tithe") comes up out of the dark behind the die as the count stops, at 0.55 of his light (`TITHE_MASTER_DIM`), the name and the counting score staying in front of him; the line under the score fades with him while he is up and comes back as he sinks, as the header does in the fall (Stage 10d3, Ben's card "Fix both (Rec.)"); the die forms in its flare 0.25 s later, tumbles for 0.5 s (`TITHE_ROLL_S`: its faces turning, a small tilt each way dying out) and lands on its face; as it lands his eye sockets light and he comes up to his full light (0.3 s). A 4, 5 or 6: after the hold his eyes go dark and he recedes. A 1, 2 or 3: the fall goes on with him already up (he laughs; no second rise). The hint that names his die ("The Master's tithe: a 2.") stays hidden until that die has landed, then comes in with a Quiet fade (Stage 10d3). Reduce Motion: the die forms on its face with no tumble, he fades in and out with no growth.
- A roll (Stage 8, and Stage 8f: Ben, "These need to look like the master is doing the moving of the dice or teleporting them tbh"; card "Cast in a flare (Rec.)"): each die is cast where it lies, one after another (0.10 s apart, `ANIM_DIE_STEP`), as if thrown there unseen: a small ember flare (`_Ember`, below) and its painted face forming in it, a touch larger (1.05) and tilted 5°, coming to its size as it meets the felt in the first 42% of 0.40 s (`ANIM_DIE`, `DIE_FORM_PART`), then a small squash (1.045 x 0.95) and a settle that comes back past square by 0.15 of the squash (`DIE_REBOUND`, its own value since 8f, card "Settle: Add it, keep it small (Rec.)": under 1% of the die, where Stage 8's curve fixed about a third, 3%) and rests exactly. No drop from above: the face never leaves its place, and its shadow forms under it. The die's box never moves or scales (the row is a container and would set it back, which is why the old pop-in never showed); the face is drawn changed inside it (`_Face.pose`). The roll's sound plays once as the first die starts; each die meeting the felt has its sound and a short haptic. The score, its line, the tokens and the bottom button show the result only once the last die has formed and settled (three dice: 2 x 0.10 + 0.40 = 0.60 s; five: 0.80 s), and until then they take no taps (a second tap on Roll lands on nothing). Then the big +N counts up from +0 in steps of 10 over 0.45 s, a tick sound at most every 0.045 s, and a haptic when it reaches the number; "from 630" and the ledger, which already say the total, show only then (Stage 8e, Ben's card "Line after count"; Stage 8g; with Reduce Motion on, and while still, they show with the score). The roller's plate keeps its old total, and the leader's crown and FINAL ROUND stay as they were, until the same moment; then the total counts up. A page built again before then (a Sin window tapped and its card closed) keeps the same deadline. Rivals' rows are cast the same way, without the sounds.
- A die that moves (Stage 8f, card "Smoke and embers (Rec.)"): Feast's die to the pot, a die bought out of it, a die lent or taken (Strike, Cut a Deal, Allure, Grasp's copies of them), to or from a rival's row. It no longer flies: where it was, it burns away in 0.32 s (`BURN_S`), its face warming toward the candlelight and fading under a wisp of smoke and a few rising embers; 0.18 s after that starts (`REFORM_AT`) it forms where it went in an ember flare, as a cast die does, and settles into its place (the pot's dish, a dashed slot), 0.35 s after the move began (`move_lands_at`). Nothing crosses the screen between. A seat's place is in its dice row (the place after its last die, or a die's place at the row's middle when it shows none), not its window, which is a button. The place after the last die is used when it is on the screen and 3 pt clear of every other seat's dice, even past the row's own width (Stage 8i, Ben's card "Burn beside the row (Rec.)"); where it is not (every full row at 4 players: 14 pt between rows, 19 pt to the screen's edge, a die needs 27), it is the last die, as before (open for Ben). The slot it forms in is orange until then and bumps as it forms; the pot's number changes then. Each move has its sound and haptic as the die forms. A die lent by a Strike or a Cut a Deal has no value until a roll gives it one: it burns away and forms as a plain ivory die with no pips (Stage 8h, Ben's card "Blank die (Rec.)"; `TableScreen.BLANK_DIE`, the painted 1 with its pip painted over by the painted 2's blank middle, `tools/blank_die.py`). A die bought out of the pot is blank too, in the dish and in its slot (Stage 8i, Ben's card "Bought die blank (Rec.)"); a die taken with Allure keeps its face.
- Feast: the die given up burns away in its own place, which stays open until it is half burned, showing the die's face until the burn starts (so it does not blink out for a frame); then the row closes over 0.36 s (`POT_GAP_CLOSE`), easing in and out as the settle does (Stage 8f, card "Flights follow, count stays (Rec.)"; Stage 8e, card "Close Feast's gap"). While it closes, the row's spacing is its own children, so the open place and the gap beside it shrink to nothing together and the dice end exactly where the closed row puts them. The die forms in the pot's dish, which squashes and lights as it does, and the number changes then. A die bought out of the pot burns away over the dish, which dips, and forms in its slot. In the dish a die is half the dish's width (`POT_DIE`), inside its round rim, drawn under "POT n" (the effect is the dish's child, under its number), at 0.4 of its light (`POT_DIE_LIGHT`) and with no flare or embers there (`POT_FLARE_LIGHT` 0; its smoke stays), so the number reads on its own: 5.1 : 1 in its worst frame, measured by `tools/pot_contrast.py` (Stage 8h, Ben's card "Smaller, number on top (Rec.)"; Stage 8i, "Dim the die under it (Rec.)": with a flare at 0.2 the worst frame was 3.9 : 1, and Stage 8h's dark ring round the number is gone). The dish's squash is drawn (`_Bowl.squash`), not its node's scale, so the number and the die in it keep their size and place.
- The embers (`_Ember`, Stage 8f; stronger since Stage 8h, Ben's card "Stronger": Stage 8f's values in brackets): drawn in code, no pictures: the flare is a soft glow 1.6 dice across (`FLARE_SIZE`; 1.3) in the candlelight's color (`BOARD_POOL_COL`) with a core of the kit's pale gold leaf (`Kit.GILT_TOP`), its middle up to 0.75 (`FLARE_GLOW`; 0.5), brightest at 0.35 of its time and gone by 0.9; 16 embers (`EMBER_COUNT`; 9), 0.05 of a die across (`EMBER_SIZE`; 0.04), in pale gold, gold and candlelight burst out up to 0.55 of a die (`EMBER_SPREAD`; 0.45) or, in a burn, rise from the face; a burn's smoke is 7 puffs (`SMOKE_PUFFS`; 4) of the kit's warm muted at a quarter opacity at most, rising 0.7 of a die (`SMOKE_RISE`; 0.55). The glow and embers are added light (a `CanvasItemMaterial` in add mode), the smoke and face paint. On the effects layer, over the board and under the controls (in the pot's dish, under its number). Each effect is drawn only inside its own rect (`_ember_box`): the die's square grown by how far the effect reaches, cut back from the score, "from 630", the ledger's rows, the hint and every button on the page (not the pot's number: it fills the dish, where a die forms in or burns away from the pot, so a die there covers it while it forms). An effect never moves.
- Points count up or down on the plates once the page is on screen.
- The turn start (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the storyboard `build/main_screen/stage10c/mockups/storyboard_turnstart_iphone.png`): after "I'm Player n", over 0.6 s (`TURN_START_S`): the player's window rises 8 points into its place (`TURN_LIFT_PT`) and lights from 0.45 of its light (0 to 0.3 s, easing out); the tokens and the bottom button fade in (0 to 0.15 s); their name comes up large in the middle of the felt (Cinzel Bold 40 in the seat's color, drawn at 40 and scaled down so it never blurs) and settles into the name line (0.15 to 0.45 s), where the line takes over; then the score, its line, the ledger and the hint fade in (0.45 to 0.6 s). Nothing is locked: every button takes its tap from the first frame. It plays once a turn (a redraw does not play it again). Reduce Motion: the fades alone, the name fading in where it is. Still and headless: nothing.
- Purgatory: each low die turns into the Master's carved die (the home menu's bone-and-gold dice, `assets/art/runtime/dice/1-6.png`, with a dim red edge, `PURG_EDGE`, no glow; Ben's card "His carved dice (Rec.)") one after another (`CARVE_S` 0.12 each, `ANIM_PURG_STEP` 0.15 apart) in a small ember flare, then the window darkens and takes his look (the Master in the glass, `_Held`, 0.4 s; card "A: Master in glass (Rec.)") while he comes up out of the felt's darkness where he stands (`MASTER_RISE_S` 0.52, from `MASTER_ENTER_SCALE` 0.94 of his size: a small drift toward the viewer, with a breath of Stage 8f's smoke and embers at his foot; nothing slides in or out of frame; cards "Out of the dark (Rec.)"), then PURGATORY fades in on the band over him, with the hit's sound and a haptic, and the table (felt and rim) shakes for 0.32 s, 5 points at most, dying away. 0.3 s later he laughs once, slowly (card "Slow and small (Rec.)"; `MASTER_LAUGH_S` 1.43): his head tilts back 6 degrees with the jaw opening a little (4 degrees, 5 px of the cut), his shoulders heave 2.5 points, and his eye sockets glow ember red, the mean color of Wrath's painted eyes (`MASTER_EYE_COL`, at `MASTER_EYE_GLOW` 1.0; Ben's card after 8b "Ember red (Rec.)"; it was the embers' candle color at 0.85), then all of it eases back; no shake, no repeat. After `MASTER_HOLD_S` (0.455) he recedes into the dark where he is (`MASTER_SINK_S` 0.65, to `MASTER_EXIT_SCALE` 0.95 of his size), leaving a wisp of smoke (card "Recede into the dark (Rec.)"). His light is `MASTER_LIGHT` 1.0 (card after 8b "1.0 (Rec.)"; 0.85 after "A bit brighter (Rec.)", 0.72 in 6b's storyboard): his brightest 5% (luminance 0.32 at 1.0) stays under PURGATORY's ink (0.35) and the dice (0.51). The held window and the carved dice show on every turn while the player is held (a rival row's low dice too). On the held player's next turn he comes up and watches before the roll; an escape roll with no 1, 2 or 3: he laughs at the last die's landing and recedes; a 1, 2 or 3 frees them: the freeing dice land carved, he starts at the first one's landing (a squash and a red flash, dice poker's `_flinch()`), then recedes, the window loses his look and the freeing dice turn back to the player's in small flares. The laugh's and the start's sounds (`bust.wav`; `skull.wav` with `snuff.wav`) are placeholders behind `SOUND_ON`; the release is silent. Each moment plays once a turn; a redraw after it shows the table without him. Nothing else on the screen moves. His values are exported (Motion, subgroup Master). Since Stage 9 (Ben's card after 8b, "About 1.3x (Rec.)") his four timings, the rise, the laugh, the hold and the recede, are 1.3 times Stage 8b's (0.4, 1.1, 0.35, 0.5 s); the 0.3 s from PURGATORY to the laugh is not an export and is unchanged, and the header's fade follows him (it is 1 minus his presence).
- Sounds are dice poker's files, as placeholders (the release list in `docs/standing-requirements.md`): the roll, a die meeting the felt, the tick and the hit. They are off behind one exported switch (`SOUND_ON`, false; Stage 8e, Ben: "The TestFlight build is silent and keeps its haptics"), which since Stage 8f (card "Keep home sounds") switches only these dice sounds (`_dice_fx`): the home screen and the room keep the sounds 0.33.0 had. Haptics as the home screen's Play: a die 8 ms, the score reached 14 ms, the hit 40 ms (phones only).
- Every motion number is an exported value of the table screen (`@export_group("Motion")`: Roll, Score, Embers, Pot, Bust, Sound), so it can be tuned in the inspector.
- A card put up (the Menu, a confirm, a Sin's card, the log, Test notes, the rules, the Sin pick) fades in and rises 36 px; a new page fades in. The card rises as one piece (its position): its size never changes on the way, so the Sin pick's room inside it is built once (Stage 10a: tweening its two edges apart rebuilt the room on every frame, about 2 s on opening the Sin pick).
- Notice (Stage 10d, Ben's Motion card "As proposed (Rec.)"): the seat card, the ledger card, the target card and the Hubris card fade in over 0.22 s (`NOTICE_IN`) while their panel rises 24 points into place (`NOTICE_RISE_PT`), easing out; they close with a 0.14 s fade (`NOTICE_OUT`), their buttons off while it fades. A target or Hubris card that goes because the ability was cancelled or fired fades where it was. With Reduce Motion on, the fades stay and nothing rises; still and headless they show and go at once.
- Quiet (Stage 10d2, Ben's Motion card "As proposed (Rec.)", after 10c): a redraw of the same page or card (the same view in the same turn, or the same card filled again: a How to play page, the Menu's switch, the log) crossfades over 0.16 s (`QUIET_S`), linear, with no movement: the page as it was is kept over the new one and fades out, so what changed goes from its old look to its new and what did not reads the same. The old page is a `CanvasGroup` faded by its self_modulate (`ghost_root`, a card's `card_ghost`): it is drawn whole and laid over at one alpha, because the felt and the candlelight are shaders that write their own alpha and, faded part by part, hid the new page. It takes no taps: every tap lands on the new page at once. A redraw inside the fade replaces the old page with the newer one. Not over a motion that is already there: a redraw that casts dice (the roll, a Spark, a rival's row), counts a plate, moves a die (burn and form, Feast's gap), bumps the pot, starts the tithe, Purgatory or the Master, or opens or closes a Notice card (the target card, the Hubris card, the choice card, the seat and ledger cards) drops the old page at once (`_moment`): faded over those, the old dice, slots, totals and cards showed doubled over the new ones (Stage 10d2's turn clip, `build/main_screen/stage10d2/s5/`). So on the turn screen it plays on a redraw that changes words and states only (Feast armed or cancelled; the page built again under the Menu or a Sin's card). Reduce Motion keeps it (a fade); still and headless there is none.
- The cue pulse (the "tap this next" cue, Ben, 2026-11-29; `_cue_update`): after every redraw of the turn screen the next thing to tap (an armed ability's target windows, the usable tokens, or the bottom button when it confirms or is all that is left) has its edge brighten and ease back, 3 cycles of 0.9 s (`cue_cycles`, `cue_cycle`, sine in and out) when its moment is new; any tap stops it; with nothing tapped for 4 s after it (`cue_idle`) it pulses again, at most 3 times a moment (`CUE_IDLE_MAX`). Reduce Motion: no pulse; the targets keep a still, thicker edge while the moment lasts. Still and headless: none.
- The pot bump (`_bump`): when the pot's number changes with no die moving in or out, and when a die forms in a slot, the pot or the slot scales to 1.15 over 0.09 s and back over 0.16 s, from its middle. A die forming in the pot's dish squashes the dish instead (`_Bowl.squash`, above). Reduce Motion: no bump (the number changes as the die appears).
- The cost flash (Stage 10b4, quick win 3, Ben's card "Flash and say why (Rec.)"; `_cost_change`): when the turn player's Vengeful Strike, Lethargic Aura, Superiority or Voracious Bite goes Free or back to its cost within their turn, its token brightens (to 1.6, 1.4, 1.0 of its color) and back twice over 0.5 s (`COST_FLASH_S`), after the roll has landed, and the hint says why (`free_why`). Reduce Motion, still and headless: no flash; the hint still says why.
- The winner's ember burst (Stage 10d2, Ben's card "Add it (Rec.)", after step 3; `_win_burst`): as the winner's window lights on the win page (from 0.45 of its light over 0.3 s), 7 of Stage 8f's flares with their embers and no die (`WIN_BURST_N`, `_Ember` "form") burst round the arch from its left foot over the top to its right foot, each 0.38 of the window's width across (`WIN_BURST_K`). Once a match's end: a redraw of the page (the Menu opened and closed) lights nothing again (`win_seen`). Reduce Motion: no burst, the window still lights. Still and headless: neither.
- The performance readout (Stage 10a): off by default, switched on the Test notes card (a pewter switch over Close, as the Menu's Reduce motion), saved. Four lines of the engine's own font at 10 points on a dark band in the top-left corner of the safe area, over everything, taking no taps. It is a measuring tool for test builds, not part of the game's look, so the type rules (no text under 13, the kit) do not apply to it; it is never on in a capture.
- Reduce Motion (Stage 7e, Ben's card E1: "Keep fades, drop moves"): cards and pages fade in where they stand, without the rise; dice do not travel or bump, and the pot's number changes as the die appears in it; the Sin pick shows the next Sin with no slide; the shine, the candlelight and the Sins' living windows (Wrath's puppet included) are held, as before. Since Stage 8 and 8f the dice are not cast (they fade in at rest, with their shadows: no flare, no settle), a die that moves fades out where it was and fades in where it went (no embers, smoke or flare, no settle; Feast's place stays open while it fades, then the row closes in one step, with no slide), the pot and the slot do not react and the table does not shake. Fades, the points and the big +N counting, Purgatory's sequence, the sounds and the haptics stay. The Master (Stage 8b; Ben's card after 8b "Fade header, keep glow (Rec.)") fades in and out where he stands at his size, with no tilt, heave, jaw, drift, start, smoke or flares; the table's words fade out and back with him, and his eyes glow once at the laugh's moment, as with motion on (light, not movement). Since Stage 8b the Menu has a Reduce motion switch (pewter, "chosen" while on, 52 tall), saved between launches in `user://settings.cfg`; it turns on the same holds, and it is the only way to turn them on on an iPhone. While the phone's own setting is on, the switch shows On and cannot be turned off. Still and headless: nothing moves or fades, no sound or haptic is asked for, and the big number is whole at once. Godot 4.7 does not report the phone's Reduce Motion on iOS (audit 6.6), which is why the Menu switch is the way to turn it on on an iPhone.

## Phase B: the other pages
Every page is one column at most 430 points wide, centered, from 6 points under the top of the safe area to 8 above its bottom, built again at each redraw in layout points (the same scale as the turn screen). Buttons are 52 tall (44 for Menu, Back, Test notes), Cinzel Bold 16; titles Cinzel Bold 20 (names on the pass page and the winner 40); sentences Garamond 16. The gold frame is only on the one button to press next; a page may have none. Every button and card is a kit piece (above). Long text (the rules, the log, a Sin card, Test notes) scrolls inside its box, so the buttons under it are always on screen.

- Pass page: Menu at the top right; "Pass the phone to", the player's window (as tall as the page leaves room for, 80 to 300), the name, their Sin and points, then, when something happened to them since their last turn (an ability used on them, The Vig, their lent die coming back), SINCE YOUR LAST TURN (a 13 label in gold ink) and up to three rows, the newest last (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the mockup `build/main_screen/stage10c/mockups/iphone/pass.png`): a dot in the color of the seat it came from, what happened in Garamond 20 with the seats by their tags ("P1 struck you"), and the change at the right ("−50" in danger red for a loss, "Slowed" in bone), 30 points a row in a column at most 300 wide; then the one button, "I'm Player n", whole at every size. No pot, round or Test notes on it.
- Free height, set per page (`TableScreen.CENTERED`; Stage 7f, Ben's card 1, "Pass + secret pick"): on the pass page and the secret pick the height the page does not use is shared above and below its words and picture, so they sit centered, the candlelight following them. Setup stays top-aligned: what it does not use sits between its block and its buttons (centered, its players block came away from its title). The gaps are the same on the iPhone, the iPhone 17 and the iPhone Max (all three lay out at about 393 by 853 points).
- Win screen: the pass page's layout (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; designs `build/main_screen/stage10c/mockups/<device>/win.png` and `draw.png`). The winner's window, lit: a 2-point edge in their seat color with its glow (`WIN_EDGE_PT`), lighting up from 0.45 of its light over 0.3 s as the page comes in; "Player n wins" (gold leaf, 40); their points and the rule in one line ("1040 points. The highest score of 1000 or more wins."); then THE MATCH: a label row (THE MATCH, BEST, TOOK, LOST, FALLS; Cinzel Bold 13, gold ink) and a row a player, highest first: "Pn · SIN" in the seat's color and their points (Cinzel Bold 16, bone), then best roll, points taken from others ("+260", "0" when none: Stage 10d3), points lost to others ("−60" in danger red, "0" plain) and falls into Purgatory (Garamond 18), each number column as wide as its widest word, right-aligned; the rows take the Notice motion (0.22 s fade, 0.04 s apart). The numbers are read from the match log (`MatchLog.stats`: a roll's entry gives best and falls, the other players' losses in a move's bracket give taken and lost), so the save file keeps its shape. Under it one line: "Most taken from others: Player 2. Most falls: Player 3." (each part only when someone has more than 0; a tie names them all). A draw (Stage 10b: shared, no winner): in place of the window, the Master (the Purgatory cut, `_MasterRise`) in a band as tall as the window would be, with the tied players' windows placed evenly (2-point edges in their colors; Stage 10d2 3b, Ben's card "Balance them (Rec.)": two tied, one at each side of him on the band's foot; three, a row under him, one under his middle and one each side, 16 points apart, with 8 points over the row (`DRAW_ROW_GAP_PT`), at most 62 wide and 0.3 of the band tall, and he stands over the row at the height left; four, two on each side, stacked upward from the band's foot); he comes up out of the dark with his breath of smoke and embers, laughs once as in Purgatory and stays up, his eye sockets lit (Reduce Motion: he fades in, the eyes glow, nothing moves; still and headless: up, eyes lit); then "Draw", "Player 1 and Player 2 share 1040 points.", the rule "A tie for the highest score of 1000 or more is a draw." and the same summary. Then Match log, Sins and Menu in a row (all three at 13 where any word would come within 6 points of its pill's rim at 16, as "Match log" did; Stage 7e, audit 3.4) and Rematch (the gold frame, the one control to press: a new match with the same players and Sins; Stage 10b4, quick win 8). Menu opens the game's Menu, where Restart match is (red, with its confirm). No round, pot or Armed.
- Sin card: one card, with the same words, for the Sin pick and a tapped window: the window art in its arch, the name, then each ability's name (Cinzel Bold 16) over one Garamond line: what it costs and when (Free.; Costs n. Opens when you reach 350 points., and for Strike, Aura, Superiority and Bite: Free in the final round, or when you trail the leader by 150 or less.), then the card's own words. A tapped window shows it with Close.
- Setup: New match, one line on what to do, the players (2, 3 or 4; the chosen count on the lit pewter pill in a bone rim), Deal them out and Pick Sins (gold) first, then How to play and Main menu. How to play opens the rules as their own page (`rules_page`: one page at a time, Next and Done), not on setup's card (Stage 7e, audit 9.6: this line said "on the same card").
- Sin pick (picker v2, 2026-12-03; Stage 7e, audit 9.6: this line described the seven windows in two rows of before): one Sin at a time in the room (a second `Room`, `pick_room`, its lettering and dice hidden), its living window (`ui/sin_live.gd`; Wrath a puppet), swipe or the arrows (bone) to the next, the dots under it, the Sin's name in gold leaf and its two short power lines (`TableScreen.pick_short`), TAKEN BY Pn on a taken Sin (on the pewter pill, dimmed), Take on the gold frame, Back and Close pewter; RULES (bone) opens the Sin's rules sheet on the painted panel. Reduce Motion: the next Sin shows with no slide, and the window holds its still.
- Seat card (Stage 10d, Ben's card "Seat card on a portrait (Rec.)"): a tap on a window with nothing armed on the turn screen puts the kit's pewter panel over the table, standing on the table's foot and as tall as its words: the window (64), the name engraved in the seat color at 24, "Gluttony · 610 points · 3 dice" (warm muted), then NOW (a 13 label in gold ink) with the seat's state in sentences (In Purgatory, Slowed with whose Aura, Superiority armed, a die lent or held, Spark used this round) and SINCE THEIR LAST TURN with what happened to that player, in the third person (Stage 10d2, Ben's card "Third person on the seat card (Rec.)": "Player 1 struck them: -50.", "Their die came back from Player 3."; the pass page says the same to the player in the second person); a section with nothing in it is left out. Sin card (pewter) opens the Sin's card; Close (gold) goes back to the table.
- Ledger card (Stage 10d, Ben's card "Ledger card on TOTAL (Rec.)"): the same panel: THIS TURN, From, the roll with its faces and amount and under it how each die scored ("The 4 scores 40, the 5 scores 50; the 1 scores nothing.", the same faces together) with the roll's notes as sentences, each later change with what it was ("You roll it from your next turn.", an ability's result line), the rule and TOTAL, then Close (gold). Rows Garamond 20, notes 16 warm muted, TOTAL as on the ledger. Since Stage 10d2 (Ben's card "Ledger card stays in the felt (Rec.)"): the panel stands on the table's foot and is never taller than the table, so the strips stay in view; when its rows are longer they scroll by drag inside it, and Close stays under them. The cue (Ben's card "Add a fade cue (Rec.)", asked during 10d2): an edge of the rows with more beyond it fades the text out over 28 points (`LEDGER_FADE_PT`, a shader on the rows by their place on the screen), and a thin bar (3 points, `LEDGER_BAR_PT`, warm muted at 80%) in the panel's right margin, as long as the part in view is of the whole, shows only while they are dragged (a Quiet fade in, and out 0.3 s after the drag ends). The engine's own bar stays hidden: it would widen the card past the felt.
- Match log: the title, one line on how to read it, the moves newest first in a scrolling list at 16, Copy log and Close.
- Confirm, Menu and Test notes: a card (the kit's pewter panel) in the middle of the screen, its words at most 360 wide: the title at 20, the words at 16, the buttons (the confirm's go-on button on red wood). The Menu and the confirm sit over the dimmed screen; Test notes sits over the candlelight. The notes card draws `docs/what-to-test.md` by the shape of its lines (Stage 7c, Ben, 2026-12-06: "better formatting for the test notes. It's a big wall of text right now"; `TableScreen.notes_items`): the file's first line is the heading (gold Cinzel Bold 16); a line ending in ":" is a section label (gold Cinzel Bold 16 since Stage 7c step 4, more room above it); a line starting "- " is a bullet with a hanging indent and room between items, and a phrase of up to 28 characters before its first ": " is its lead, drawn on its own line in gold Cinzel Bold 13 above the sentence; every sentence is cream Garamond 16; the list scrolls. The file itself stays plain text, because it is also TestFlight's What to Test. With a match saved (Stage 10b3; Ben's cards, 2026-12-08), Play on the main menu first puts up the confirm card as a choice: Saved match, "A match is under way on this phone.", Continue match (gold) and New match (pewter); New match asks "Start a new match?" / "The saved one ends." with New match (red) and Back (pewter, back to the choice), and the save goes only on that New match.
- Title (the home screen, 2026-11-30; Stage 7e, audit 9.6: this line described the old picture with a gold Play): the room, "you sit at the Master's table" (`ui/room.gd`): the arcade, the title as painted gold leaf, the Master, the candles, the dice, and PLAY and the three links (How to play, Last match, Test notes) as painted lettering on the table, with tap areas over them; the version line in Garamond 13 under them. CLAUDE.md, the home screen bullet, has the rest.
- Secret pick (Entangling Allure): who picks, "Pick 1 of your dice in secret.", their dice (56, painted faces) to tap, each in a 64 x 82 slot; the chosen one gets a frame around it, the kit's thin rim alone in bone (Stage 7c, Ben, 2026-12-06: "Keep, fix PICKED (Rec.)"; 66 points square, about 3 points of metal, a dark gap of 2 between it and the die, so it shows on a die at full light and a dimmed one) and PICKED under it, the others dim to 45% (shape, a word and brightness, not color alone; not gold); the other picker's dice (24), what is at stake, then Lock in (gold once a die is chosen); Cancel when Lust picks first at two players.

### Phase B review

Round 3 approved at `bb1a04d` on stills and tests (Ben, 2026-11-29). Still not checked: motion (the card fade while scrolling, the roll reveal), a real device and a real fold, the Sin pick with Sins already taken (the P1/P2 tags), and reduce motion (the game reads it since 0.32.x on the platforms that report it, which iOS does not in Godot 4.7; what it holds is under Motion).

## Wording
- Grasp with more than one to copy: "Pick a copy".
- Results in a strip: "Die taken" and "Die lent", capitalized.
- Lethargic Aura's effect is one word everywhere: "P2 slowed" (armed), "slowed" (the result), "Slowed" (the status until the roll), "Slowed: one die rolled twice." (the line) (Stage 7e, Ben's card B3). The ability's own name stays Lethargic Aura.
- Loan length, one phrase everywhere, as the cards say it: "next 2 turns" or "next turn". The hint before a Strike reads "lend you a die for your next 2 turns"; the card the target reads says "for P1's next 2 turns" (Stage 7f). No screen uses "you" and "their" for the same loan.

## Debug sizes
`TableScreen.fake_device` names one of the devices below (the 440 x 956 iPhone Pro Max class is faked with 62 top and 34 bottom) for the tests and screenshots: its point size and its insets are faked and the unsafe zones drawn red. `fake_safe` alone keeps today's iPhone behavior (59/34 on a tall shape, 20 on an SE shape). The iPad insets are 24 top and 20 bottom (as measured on Face ID iPads, not confirmed for the newest models). The iPhone Duo insets are not published; the folded screen is faked with the 84 pt side rail one third-party source reports and nothing at the top or bottom, the unfolded one with 24 and 20. On the device the game reads the real safe area.

## Frames (layout points, from the screen's top-left, safe areas included)

Every frame depends on the screen and the player count (Stage 4, layout B: the window zone is as tall as this player count's windows, and the table takes the rest). The table's parts are on the table. The band holds Strike's, Deal's or Grasp's card (as wide as what is on it, centered) or PURGATORY.

### iPhone 15/16, 393 x 852 (`iphone`)

Insets used: 59 top, 34 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 393 x 852 points; portrait.

2 players: window zone 134.4 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 263.4 |
| table | 16, 388.4, 361 x 245.5 |
| hint | 16, 641.9, 361 x 44 |
| tokens | 16, 693.9, 361 x 56 |
| bottom button | 16, 757.9, 361 x 52 |
| table: name | 33, 402.1, 263 x 20 |
| table: score | 33, 417.4, 263 x 60 |
| table: from N | 33, 472.4, 327 x 26 |
| table: ledger (column) | 210, 463.4, 150 x 95.5 |
| table: band (card, PURGATORY) | 33, 513.4, 327 x 44 |
| table: pot | 304, 405.4, 56 x 56 |
| table: dice (die 56) | 33, 560.9, 327 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 51.8, 117, 104.8 x 134.4 | 31.8, 255.4, 144.8 x 22 | 31.8, 281.4, 144.8 x 51 | 31.8, 336.4, 144.8 x 44 |
| P2 | 236.3, 117, 104.8 x 134.4 | 216.3, 255.4, 144.8 x 22 | 216.3, 281.4, 144.8 x 51 | 216.3, 336.4, 144.8 x 44 |

3 players: window zone 134.4 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 263.4 |
| table | 16, 388.4, 361 x 245.5 |
| hint | 16, 641.9, 361 x 44 |
| tokens | 16, 693.9, 361 x 56 |
| bottom button | 16, 757.9, 361 x 52 |
| table: name | 33, 402.1, 263 x 20 |
| table: score | 33, 417.4, 263 x 60 |
| table: from N | 33, 472.4, 327 x 26 |
| table: ledger (column) | 210, 463.4, 150 x 95.5 |
| table: band (card, PURGATORY) | 33, 513.4, 327 x 44 |
| table: pot | 304, 405.4, 56 x 56 |
| table: dice (die 56) | 33, 560.9, 327 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 21.1, 117, 104.8 x 134.4 | 16, 255.4, 115 x 22 | 16, 281.4, 115 x 51 | 16, 336.4, 115 x 44 |
| P2 | 144.1, 117, 104.8 x 134.4 | 139, 255.4, 115 x 22 | 139, 281.4, 115 x 51 | 139, 336.4, 115 x 44 |
| P3 | 267.1, 117, 104.8 x 134.4 | 262, 255.4, 115 x 22 | 262, 281.4, 115 x 51 | 262, 336.4, 115 x 44 |

4 players: window zone 108 tall; the table roomy (score 56, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 237 |
| table | 16, 362, 361 x 271.9 |
| hint | 16, 641.9, 361 x 44 |
| tokens | 16, 693.9, 361 x 56 |
| bottom button | 16, 757.9, 361 x 52 |
| table: name | 33, 375.7, 263 x 20 |
| table: score | 33, 391, 263 x 60 |
| table: from N | 33, 446, 327 x 26 |
| table: ledger (column) | 210, 437, 150 x 118.9 |
| table: band (card, PURGATORY) | 33, 487, 327 x 44 |
| table: pot | 304, 379, 56 x 56 |
| table: dice (die 59) | 33, 557.9, 327 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 117, 84.3 x 108 | 16, 229, 84.3 x 22 | 16, 255, 84.3 x 51 | 16, 310, 84.3 x 44 |
| P2 | 108.3, 117, 84.3 x 108 | 108.3, 229, 84.3 x 22 | 108.3, 255, 84.3 x 51 | 108.3, 310, 84.3 x 44 |
| P3 | 200.5, 117, 84.3 x 108 | 200.5, 229, 84.3 x 22 | 200.5, 255, 84.3 x 51 | 200.5, 310, 84.3 x 44 |
| P4 | 292.8, 117, 84.3 x 108 | 292.8, 229, 84.3 x 22 | 292.8, 255, 84.3 x 51 | 292.8, 310, 84.3 x 44 |

### iPhone SE, 375 x 667 (`se`)

Insets used: 20 top, 0 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 375 x 667 points; portrait.

2 players: window zone 114 tall; the table tight (score 40, die 48).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 243 |
| table | 16, 329, 343 x 162 |
| hint | 16, 499, 343 x 44 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score | 26, 332.6, 120 x 44 |
| table: from N | 154, 332.6, 139 x 44 |
| table: ledger (column) | 199, 389, 150 x 42 |
| table: band (card, PURGATORY) | 26, 389, 323 x 44 |
| table: pot | 301, 339, 48 x 48 |
| table: dice (die 48) | 26, 433, 323 x 48 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 55.3, 78, 88.9 x 114 | 35.3, 196, 128.9 x 22 | 35.3, 222, 128.9 x 51 | 35.3, 277, 128.9 x 44 |
| P2 | 230.8, 78, 88.9 x 114 | 210.8, 196, 128.9 x 22 | 210.8, 222, 128.9 x 51 | 210.8, 277, 128.9 x 44 |

3 players: window zone 114 tall; the table tight (score 40, die 48).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 243 |
| table | 16, 329, 343 x 162 |
| hint | 16, 499, 343 x 44 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score | 26, 332.6, 120 x 44 |
| table: from N | 154, 332.6, 139 x 44 |
| table: ledger (column) | 199, 389, 150 x 42 |
| table: band (card, PURGATORY) | 26, 389, 323 x 44 |
| table: pot | 301, 339, 48 x 48 |
| table: dice (die 48) | 26, 433, 323 x 48 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 26, 78, 88.9 x 114 | 16, 196, 109 x 22 | 16, 222, 109 x 51 | 16, 277, 109 x 44 |
| P2 | 143, 78, 88.9 x 114 | 133, 196, 109 x 22 | 133, 222, 109 x 51 | 133, 277, 109 x 44 |
| P3 | 260, 78, 88.9 x 114 | 250, 196, 109 x 22 | 250, 222, 109 x 51 | 250, 277, 109 x 44 |

4 players: window zone 102.2 tall; the table tight (score 40, die 55).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 231.2 |
| table | 16, 317.2, 343 x 173.8 |
| hint | 16, 499, 343 x 44 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score | 26, 320.8, 120 x 44 |
| table: from N | 154, 320.8, 139 x 44 |
| table: ledger (column) | 199, 377.2, 150 x 46.8 |
| table: band (card, PURGATORY) | 26, 377.2, 323 x 44 |
| table: pot | 301, 327.2, 48 x 48 |
| table: dice (die 55) | 26, 426, 323 x 55 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 78, 79.8 x 102.2 | 16, 184.2, 79.8 x 22 | 16, 210.2, 79.8 x 51 | 16, 265.2, 79.8 x 44 |
| P2 | 103.8, 78, 79.8 x 102.2 | 103.8, 184.2, 79.8 x 22 | 103.8, 210.2, 79.8 x 51 | 103.8, 265.2, 79.8 x 44 |
| P3 | 191.5, 78, 79.8 x 102.2 | 191.5, 184.2, 79.8 x 22 | 191.5, 210.2, 79.8 x 51 | 191.5, 265.2, 79.8 x 44 |
| P4 | 279.3, 78, 79.8 x 102.2 | 279.3, 184.2, 79.8 x 22 | 279.3, 210.2, 79.8 x 51 | 279.3, 265.2, 79.8 x 44 |

### iPhone 16/17 Pro Max class, 440 x 956 (`iphone_max`)

Insets used: 62 top, 34 bottom, 0 left, 0 right (points). Scale: 1.120 real points a layout point, so the layout is 393 x 853.9 points (insets 55.4, 30.4, 0, 0); portrait.

2 players: window zone 143.8 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 272.8 |
| table | 16, 394.2, 361 x 245.5 |
| hint | 16, 647.7, 361 x 44 |
| tokens | 16, 699.7, 361 x 56 |
| bottom button | 16, 763.7, 361 x 52 |
| table: name | 33, 407.9, 263 x 20 |
| table: score | 33, 423.2, 263 x 60 |
| table: from N | 33, 478.2, 327 x 26 |
| table: ledger (column) | 210, 469.2, 150 x 95.5 |
| table: band (card, PURGATORY) | 33, 519.2, 327 x 44 |
| table: pot | 304, 411.2, 56 x 56 |
| table: dice (die 56) | 33, 566.7, 327 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 48.2, 113.4, 112.2 x 143.8 | 28.2, 261.2, 152.2 x 22 | 28.2, 287.2, 152.2 x 51 | 28.2, 342.2, 152.2 x 44 |
| P2 | 232.7, 113.4, 112.2 x 143.8 | 212.7, 261.2, 152.2 x 22 | 212.7, 287.2, 152.2 x 51 | 212.7, 342.2, 152.2 x 44 |

3 players: window zone 143.8 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 272.8 |
| table | 16, 394.2, 361 x 245.5 |
| hint | 16, 647.7, 361 x 44 |
| tokens | 16, 699.7, 361 x 56 |
| bottom button | 16, 763.7, 361 x 52 |
| table: name | 33, 407.9, 263 x 20 |
| table: score | 33, 423.2, 263 x 60 |
| table: from N | 33, 478.2, 327 x 26 |
| table: ledger (column) | 210, 469.2, 150 x 95.5 |
| table: band (card, PURGATORY) | 33, 519.2, 327 x 44 |
| table: pot | 304, 411.2, 56 x 56 |
| table: dice (die 56) | 33, 566.7, 327 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 17.4, 113.4, 112.2 x 143.8 | 16, 261.2, 115 x 22 | 16, 287.2, 115 x 51 | 16, 342.2, 115 x 44 |
| P2 | 140.4, 113.4, 112.2 x 143.8 | 139, 261.2, 115 x 22 | 139, 287.2, 115 x 51 | 139, 342.2, 115 x 44 |
| P3 | 263.4, 113.4, 112.2 x 143.8 | 262, 261.2, 115 x 22 | 262, 287.2, 115 x 51 | 262, 342.2, 115 x 44 |

4 players: window zone 108 tall; the table roomy (score 56, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 237 |
| table | 16, 358.4, 361 x 281.3 |
| hint | 16, 647.7, 361 x 44 |
| tokens | 16, 699.7, 361 x 56 |
| bottom button | 16, 763.7, 361 x 52 |
| table: name | 33, 372.1, 263 x 20 |
| table: score | 33, 387.4, 263 x 60 |
| table: from N | 33, 442.4, 327 x 26 |
| table: ledger (column) | 210, 433.4, 150 x 128.3 |
| table: band (card, PURGATORY) | 33, 483.4, 327 x 44 |
| table: pot | 304, 375.4, 56 x 56 |
| table: dice (die 59) | 33, 563.7, 327 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 113.4, 84.3 x 108 | 16, 225.4, 84.3 x 22 | 16, 251.4, 84.3 x 51 | 16, 306.4, 84.3 x 44 |
| P2 | 108.3, 113.4, 84.3 x 108 | 108.3, 225.4, 84.3 x 22 | 108.3, 251.4, 84.3 x 51 | 108.3, 306.4, 84.3 x 44 |
| P3 | 200.5, 113.4, 84.3 x 108 | 200.5, 225.4, 84.3 x 22 | 200.5, 251.4, 84.3 x 51 | 200.5, 306.4, 84.3 x 44 |
| P4 | 292.8, 113.4, 84.3 x 108 | 292.8, 225.4, 84.3 x 22 | 292.8, 251.4, 84.3 x 51 | 292.8, 306.4, 84.3 x 44 |

### iPhone 17, 402 x 874 (`iphone17`)

Insets used: 62 top, 34 bottom, 0 left, 0 right (points). Scale: 1.023 real points a layout point, so the layout is 393 x 854.4 points (insets 60.6, 33.2, 0, 0); portrait.

2 players: window zone 136.1 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 265.1 |
| table | 16, 391.7, 361 x 245.5 |
| hint | 16, 645.2, 361 x 44 |
| tokens | 16, 697.2, 361 x 56 |
| bottom button | 16, 761.2, 361 x 52 |
| table: name | 33, 405.4, 263 x 20 |
| table: score | 33, 420.7, 263 x 60 |
| table: from N | 33, 475.7, 327 x 26 |
| table: ledger (column) | 210, 466.7, 150 x 95.5 |
| table: band (card, PURGATORY) | 33, 516.7, 327 x 44 |
| table: pot | 304, 408.7, 56 x 56 |
| table: dice (die 56) | 33, 564.2, 327 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 51.2, 118.6, 106.1 x 136.1 | 31.2, 258.7, 146.1 x 22 | 31.2, 284.7, 146.1 x 51 | 31.2, 339.7, 146.1 x 44 |
| P2 | 235.7, 118.6, 106.1 x 136.1 | 215.7, 258.7, 146.1 x 22 | 215.7, 284.7, 146.1 x 51 | 215.7, 339.7, 146.1 x 44 |

3 players: window zone 136.1 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 265.1 |
| table | 16, 391.7, 361 x 245.5 |
| hint | 16, 645.2, 361 x 44 |
| tokens | 16, 697.2, 361 x 56 |
| bottom button | 16, 761.2, 361 x 52 |
| table: name | 33, 405.4, 263 x 20 |
| table: score | 33, 420.7, 263 x 60 |
| table: from N | 33, 475.7, 327 x 26 |
| table: ledger (column) | 210, 466.7, 150 x 95.5 |
| table: band (card, PURGATORY) | 33, 516.7, 327 x 44 |
| table: pot | 304, 408.7, 56 x 56 |
| table: dice (die 56) | 33, 564.2, 327 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 20.4, 118.6, 106.1 x 136.1 | 16, 258.7, 115 x 22 | 16, 284.7, 115 x 51 | 16, 339.7, 115 x 44 |
| P2 | 143.4, 118.6, 106.1 x 136.1 | 139, 258.7, 115 x 22 | 139, 284.7, 115 x 51 | 139, 339.7, 115 x 44 |
| P3 | 266.4, 118.6, 106.1 x 136.1 | 262, 258.7, 115 x 22 | 262, 284.7, 115 x 51 | 262, 339.7, 115 x 44 |

4 players: window zone 108 tall; the table roomy (score 56, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 237 |
| table | 16, 363.6, 361 x 273.5 |
| hint | 16, 645.2, 361 x 44 |
| tokens | 16, 697.2, 361 x 56 |
| bottom button | 16, 761.2, 361 x 52 |
| table: name | 33, 377.3, 263 x 20 |
| table: score | 33, 392.6, 263 x 60 |
| table: from N | 33, 447.6, 327 x 26 |
| table: ledger (column) | 210, 438.6, 150 x 120.5 |
| table: band (card, PURGATORY) | 33, 488.6, 327 x 44 |
| table: pot | 304, 380.6, 56 x 56 |
| table: dice (die 59) | 33, 561.2, 327 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 118.6, 84.3 x 108 | 16, 230.6, 84.3 x 22 | 16, 256.6, 84.3 x 51 | 16, 311.6, 84.3 x 44 |
| P2 | 108.3, 118.6, 84.3 x 108 | 108.3, 230.6, 84.3 x 22 | 108.3, 256.6, 84.3 x 51 | 108.3, 311.6, 84.3 x 44 |
| P3 | 200.5, 118.6, 84.3 x 108 | 200.5, 230.6, 84.3 x 22 | 200.5, 256.6, 84.3 x 51 | 200.5, 311.6, 84.3 x 44 |
| P4 | 292.8, 118.6, 84.3 x 108 | 292.8, 230.6, 84.3 x 22 | 292.8, 256.6, 84.3 x 51 | 292.8, 311.6, 84.3 x 44 |

### iPad mini, portrait, 756 x 1158 (`mini_p`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.359 real points a layout point, so the layout is 556.2 x 852 points (insets 17.7, 14.7, 0, 0); portrait.

2 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 23.7, 524.3 x 44 |
| seat row | 16, 75.7, 524.3 x 279 |
| table | 16, 362.7, 524.3 x 290.6 |
| hint | 63.2, 661.3, 430 x 44 |
| tokens | 63.2, 713.3, 430 x 56 |
| bottom button | 63.2, 777.3, 430 x 52 |
| table: name | 33, 376.4, 426.3 x 20 |
| table: score | 33, 391.7, 426.3 x 60 |
| table: from N | 33, 446.7, 490.3 x 26 |
| table: ledger (column) | 373.3, 437.7, 150 x 124.6 |
| table: band (card, PURGATORY) | 33, 487.7, 490.3 x 44 |
| table: pot | 467.3, 379.7, 56 x 56 |
| table: dice (die 72) | 33, 564.3, 490.3 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 86.6, 75.7, 117 x 150 | 66.6, 229.7, 157 x 22 | 66.6, 255.7, 157 x 51 | 66.6, 310.7, 157 x 44 |
| P2 | 352.7, 75.7, 117 x 150 | 332.7, 229.7, 157 x 22 | 332.7, 255.7, 157 x 51 | 332.7, 310.7, 157 x 44 |

3 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 23.7, 524.3 x 44 |
| seat row | 16, 75.7, 524.3 x 279 |
| table | 16, 362.7, 524.3 x 290.6 |
| hint | 63.2, 661.3, 430 x 44 |
| tokens | 63.2, 713.3, 430 x 56 |
| bottom button | 63.2, 777.3, 430 x 52 |
| table: name | 33, 376.4, 426.3 x 20 |
| table: score | 33, 391.7, 426.3 x 60 |
| table: from N | 33, 446.7, 490.3 x 26 |
| table: ledger (column) | 373.3, 437.7, 150 x 124.6 |
| table: band (card, PURGATORY) | 33, 487.7, 490.3 x 44 |
| table: pot | 467.3, 379.7, 56 x 56 |
| table: dice (die 72) | 33, 564.3, 490.3 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 42.2, 75.7, 117 x 150 | 22.2, 229.7, 157 x 22 | 22.2, 255.7, 157 x 51 | 22.2, 310.7, 157 x 44 |
| P2 | 219.7, 75.7, 117 x 150 | 199.7, 229.7, 157 x 22 | 199.7, 255.7, 157 x 51 | 199.7, 310.7, 157 x 44 |
| P3 | 397.1, 75.7, 117 x 150 | 377.1, 229.7, 157 x 22 | 377.1, 255.7, 157 x 51 | 377.1, 310.7, 157 x 44 |

4 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 23.7, 524.3 x 44 |
| seat row | 16, 75.7, 524.3 x 279 |
| table | 16, 362.7, 524.3 x 290.6 |
| hint | 63.2, 661.3, 430 x 44 |
| tokens | 63.2, 713.3, 430 x 56 |
| bottom button | 63.2, 777.3, 430 x 52 |
| table: name | 33, 376.4, 426.3 x 20 |
| table: score | 33, 391.7, 426.3 x 60 |
| table: from N | 33, 446.7, 490.3 x 26 |
| table: ledger (column) | 373.3, 437.7, 150 x 124.6 |
| table: band (card, PURGATORY) | 33, 487.7, 490.3 x 44 |
| table: pot | 467.3, 379.7, 56 x 56 |
| table: dice (die 72) | 33, 564.3, 490.3 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 20, 75.7, 117 x 150 | 16, 229.7, 125.1 x 22 | 16, 255.7, 125.1 x 51 | 16, 310.7, 125.1 x 44 |
| P2 | 153.1, 75.7, 117 x 150 | 149.1, 229.7, 125.1 x 22 | 149.1, 255.7, 125.1 x 51 | 149.1, 310.7, 125.1 x 44 |
| P3 | 286.2, 75.7, 117 x 150 | 282.2, 229.7, 125.1 x 22 | 282.2, 255.7, 125.1 x 51 | 282.2, 310.7, 125.1 x 44 |
| P4 | 419.3, 75.7, 117 x 150 | 415.2, 229.7, 125.1 x 22 | 415.2, 255.7, 125.1 x 51 | 415.2, 310.7, 125.1 x 44 |

### iPad Pro 13", portrait, 1032 x 1376 (`pro_p`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.615 real points a layout point, so the layout is 639 x 852 points (insets 14.9, 12.4, 0, 0); portrait.

2 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 279 |
| table | 16, 359.9, 607 x 295.8 |
| hint | 104.5, 663.6, 430 x 44 |
| tokens | 104.5, 715.6, 430 x 56 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: name | 33, 373.6, 509 x 20 |
| table: score | 33, 388.9, 509 x 60 |
| table: from N | 33, 443.9, 573 x 26 |
| table: ledger (column) | 456, 434.9, 150 x 129.8 |
| table: band (card, PURGATORY) | 33, 484.9, 573 x 44 |
| table: pot | 550, 376.9, 56 x 56 |
| table: dice (die 72) | 33, 566.6, 573 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 107.3, 72.9, 117 x 150 | 87.3, 226.9, 157 x 22 | 87.3, 252.9, 157 x 51 | 87.3, 307.9, 157 x 44 |
| P2 | 414.8, 72.9, 117 x 150 | 394.8, 226.9, 157 x 22 | 394.8, 252.9, 157 x 51 | 394.8, 307.9, 157 x 44 |

3 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 279 |
| table | 16, 359.9, 607 x 295.8 |
| hint | 104.5, 663.6, 430 x 44 |
| tokens | 104.5, 715.6, 430 x 56 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: name | 33, 373.6, 509 x 20 |
| table: score | 33, 388.9, 509 x 60 |
| table: from N | 33, 443.9, 573 x 26 |
| table: ledger (column) | 456, 434.9, 150 x 129.8 |
| table: band (card, PURGATORY) | 33, 484.9, 573 x 44 |
| table: pot | 550, 376.9, 56 x 56 |
| table: dice (die 72) | 33, 566.6, 573 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 56, 72.9, 117 x 150 | 36, 226.9, 157 x 22 | 36, 252.9, 157 x 51 | 36, 307.9, 157 x 44 |
| P2 | 261, 72.9, 117 x 150 | 241, 226.9, 157 x 22 | 241, 252.9, 157 x 51 | 241, 307.9, 157 x 44 |
| P3 | 466, 72.9, 117 x 150 | 446, 226.9, 157 x 22 | 446, 252.9, 157 x 51 | 446, 307.9, 157 x 44 |

4 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 279 |
| table | 16, 359.9, 607 x 295.8 |
| hint | 104.5, 663.6, 430 x 44 |
| tokens | 104.5, 715.6, 430 x 56 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: name | 33, 373.6, 509 x 20 |
| table: score | 33, 388.9, 509 x 60 |
| table: from N | 33, 443.9, 573 x 26 |
| table: ledger (column) | 456, 434.9, 150 x 129.8 |
| table: band (card, PURGATORY) | 33, 484.9, 573 x 44 |
| table: pot | 550, 376.9, 56 x 56 |
| table: dice (die 72) | 33, 566.6, 573 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 30.4, 72.9, 117 x 150 | 16, 226.9, 145.8 x 22 | 16, 252.9, 145.8 x 51 | 16, 307.9, 145.8 x 44 |
| P2 | 184.1, 72.9, 117 x 150 | 169.8, 226.9, 145.8 x 22 | 169.8, 252.9, 145.8 x 51 | 169.8, 307.9, 145.8 x 44 |
| P3 | 337.9, 72.9, 117 x 150 | 323.5, 226.9, 145.8 x 22 | 323.5, 252.9, 145.8 x 51 | 323.5, 307.9, 145.8 x 44 |
| P4 | 491.6, 72.9, 117 x 150 | 477.3, 226.9, 145.8 x 22 | 477.3, 252.9, 145.8 x 51 | 477.3, 307.9, 145.8 x 44 |

### iPad Pro 13" landscape, half window, 688 x 1032 (`pro_half`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.211 real points a layout point, so the layout is 568 x 852 points (insets 19.8, 16.5, 0, 0); portrait.

2 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 279 |
| table | 16, 364.8, 536 x 286.7 |
| hint | 69, 659.5, 430 x 44 |
| tokens | 69, 711.5, 430 x 56 |
| bottom button | 69, 775.5, 430 x 52 |
| table: name | 33, 378.5, 438 x 20 |
| table: score | 33, 393.8, 438 x 60 |
| table: from N | 33, 448.8, 502 x 26 |
| table: ledger (column) | 385, 439.8, 150 x 120.7 |
| table: band (card, PURGATORY) | 33, 489.8, 502 x 44 |
| table: pot | 479, 381.8, 56 x 56 |
| table: dice (die 72) | 33, 562.5, 502 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 89.5, 77.8, 117 x 150 | 69.5, 231.8, 157 x 22 | 69.5, 257.8, 157 x 51 | 69.5, 312.8, 157 x 44 |
| P2 | 361.5, 77.8, 117 x 150 | 341.5, 231.8, 157 x 22 | 341.5, 257.8, 157 x 51 | 341.5, 312.8, 157 x 44 |

3 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 279 |
| table | 16, 364.8, 536 x 286.7 |
| hint | 69, 659.5, 430 x 44 |
| tokens | 69, 711.5, 430 x 56 |
| bottom button | 69, 775.5, 430 x 52 |
| table: name | 33, 378.5, 438 x 20 |
| table: score | 33, 393.8, 438 x 60 |
| table: from N | 33, 448.8, 502 x 26 |
| table: ledger (column) | 385, 439.8, 150 x 120.7 |
| table: band (card, PURGATORY) | 33, 489.8, 502 x 44 |
| table: pot | 479, 381.8, 56 x 56 |
| table: dice (die 72) | 33, 562.5, 502 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 44.2, 77.8, 117 x 150 | 24.2, 231.8, 157 x 22 | 24.2, 257.8, 157 x 51 | 24.2, 312.8, 157 x 44 |
| P2 | 225.5, 77.8, 117 x 150 | 205.5, 231.8, 157 x 22 | 205.5, 257.8, 157 x 51 | 205.5, 312.8, 157 x 44 |
| P3 | 406.8, 77.8, 117 x 150 | 386.8, 231.8, 157 x 22 | 386.8, 257.8, 157 x 51 | 386.8, 312.8, 157 x 44 |

4 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 279 |
| table | 16, 364.8, 536 x 286.7 |
| hint | 69, 659.5, 430 x 44 |
| tokens | 69, 711.5, 430 x 56 |
| bottom button | 69, 775.5, 430 x 52 |
| table: name | 33, 378.5, 438 x 20 |
| table: score | 33, 393.8, 438 x 60 |
| table: from N | 33, 448.8, 502 x 26 |
| table: ledger (column) | 385, 439.8, 150 x 120.7 |
| table: band (card, PURGATORY) | 33, 489.8, 502 x 44 |
| table: pot | 479, 381.8, 56 x 56 |
| table: dice (die 72) | 33, 562.5, 502 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 21.5, 77.8, 117 x 150 | 16, 231.8, 128 x 22 | 16, 257.8, 128 x 51 | 16, 312.8, 128 x 44 |
| P2 | 157.5, 77.8, 117 x 150 | 152, 231.8, 128 x 22 | 152, 257.8, 128 x 51 | 152, 312.8, 128 x 44 |
| P3 | 293.5, 77.8, 117 x 150 | 288, 231.8, 128 x 22 | 288, 257.8, 128 x 51 | 288, 312.8, 128 x 44 |
| P4 | 429.5, 77.8, 117 x 150 | 424, 231.8, 128 x 22 | 424, 257.8, 128 x 51 | 424, 312.8, 128 x 44 |

### iPad Pro 13" landscape, third window, 459 x 1032 (`pro_third`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.168 real points a layout point, so the layout is 393 x 883.6 points (insets 20.5, 17.1, 0, 0); portrait.

2 players: window zone 150 tall; the table roomy (score 56, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 279 |
| table | 16, 365.5, 361 x 316.8 |
| hint | 16, 690.4, 361 x 44 |
| tokens | 16, 742.4, 361 x 56 |
| bottom button | 16, 806.4, 361 x 52 |
| table: name | 33, 379.2, 263 x 20 |
| table: score | 33, 394.5, 263 x 60 |
| table: from N | 33, 449.5, 327 x 26 |
| table: ledger (column) | 210, 440.5, 150 x 163.8 |
| table: band (card, PURGATORY) | 33, 490.5, 327 x 44 |
| table: pot | 304, 382.5, 56 x 56 |
| table: dice (die 59) | 33, 606.4, 327 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45.8, 78.5, 117 x 150 | 25.8, 232.5, 157 x 22 | 25.8, 258.5, 157 x 51 | 25.8, 313.5, 157 x 44 |
| P2 | 230.3, 78.5, 117 x 150 | 210.3, 232.5, 157 x 22 | 210.3, 258.5, 157 x 51 | 210.3, 313.5, 157 x 44 |

3 players: window zone 147.4 tall; the table roomy (score 56, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 276.4 |
| table | 16, 363, 361 x 319.4 |
| hint | 16, 690.4, 361 x 44 |
| tokens | 16, 742.4, 361 x 56 |
| bottom button | 16, 806.4, 361 x 52 |
| table: name | 33, 376.7, 263 x 20 |
| table: score | 33, 392, 263 x 60 |
| table: from N | 33, 447, 327 x 26 |
| table: ledger (column) | 210, 438, 150 x 166.4 |
| table: band (card, PURGATORY) | 33, 488, 327 x 44 |
| table: pot | 304, 380, 56 x 56 |
| table: dice (die 59) | 33, 606.4, 327 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 78.5, 115 x 147.4 | 16, 230, 115 x 22 | 16, 256, 115 x 51 | 16, 311, 115 x 44 |
| P2 | 139, 78.5, 115 x 147.4 | 139, 230, 115 x 22 | 139, 256, 115 x 51 | 139, 311, 115 x 44 |
| P3 | 262, 78.5, 115 x 147.4 | 262, 230, 115 x 22 | 262, 256, 115 x 51 | 262, 311, 115 x 44 |

4 players: window zone 108 tall; the table roomy (score 56, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 237 |
| table | 16, 323.6, 361 x 358.8 |
| hint | 16, 690.4, 361 x 44 |
| tokens | 16, 742.4, 361 x 56 |
| bottom button | 16, 806.4, 361 x 52 |
| table: name | 33, 337.3, 263 x 20 |
| table: score | 33, 352.6, 263 x 60 |
| table: from N | 33, 407.6, 327 x 26 |
| table: ledger (column) | 210, 398.6, 150 x 205.8 |
| table: band (card, PURGATORY) | 33, 448.6, 327 x 44 |
| table: pot | 304, 340.6, 56 x 56 |
| table: dice (die 59) | 33, 606.4, 327 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 78.5, 84.3 x 108 | 16, 190.6, 84.3 x 22 | 16, 216.6, 84.3 x 51 | 16, 271.6, 84.3 x 44 |
| P2 | 108.3, 78.5, 84.3 x 108 | 108.3, 190.6, 84.3 x 22 | 108.3, 216.6, 84.3 x 51 | 108.3, 271.6, 84.3 x 44 |
| P3 | 200.5, 78.5, 84.3 x 108 | 200.5, 190.6, 84.3 x 22 | 200.5, 216.6, 84.3 x 51 | 200.5, 271.6, 84.3 x 44 |
| P4 | 292.8, 78.5, 84.3 x 108 | 292.8, 190.6, 84.3 x 22 | 292.8, 216.6, 84.3 x 51 | 292.8, 271.6, 84.3 x 44 |

### iPad mini portrait, half window, 378 x 1158 (`mini_half`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 378 x 1158 points; portrait.

2 players: window zone 150 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 30, 346 x 44 |
| seat row | 16, 82, 346 x 279 |
| table | 16, 369, 346 x 360 |
| hint | 16, 962.1, 346 x 44 |
| tokens | 16, 1014.1, 346 x 56 |
| bottom button | 16, 1078.2, 346 x 52 |
| table: name | 33, 382.7, 248 x 20 |
| table: score | 33, 398, 248 x 60 |
| table: from N | 33, 453, 312 x 26 |
| table: ledger (column) | 195, 444, 150 x 210 |
| table: band (card, PURGATORY) | 33, 494, 312 x 44 |
| table: pot | 289, 386, 56 x 56 |
| table: dice (die 56) | 33, 656, 312 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 42, 82, 117 x 150 | 22, 236, 157 x 22 | 22, 262, 157 x 51 | 22, 317, 157 x 44 |
| P2 | 219, 82, 117 x 150 | 199, 236, 157 x 22 | 199, 262, 157 x 51 | 199, 317, 157 x 44 |

3 players: window zone 141 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 30, 346 x 44 |
| seat row | 16, 82, 346 x 270 |
| table | 16, 360, 346 x 360 |
| hint | 16, 962.1, 346 x 44 |
| tokens | 16, 1014.1, 346 x 56 |
| bottom button | 16, 1078.2, 346 x 52 |
| table: name | 33, 373.7, 248 x 20 |
| table: score | 33, 389, 248 x 60 |
| table: from N | 33, 444, 312 x 26 |
| table: ledger (column) | 195, 435, 150 x 210 |
| table: band (card, PURGATORY) | 33, 485, 312 x 44 |
| table: pot | 289, 377, 56 x 56 |
| table: dice (die 56) | 33, 647, 312 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 82, 110 x 141 | 16, 227, 110 x 22 | 16, 253, 110 x 51 | 16, 308, 110 x 44 |
| P2 | 134, 82, 110 x 141 | 134, 227, 110 x 22 | 134, 253, 110 x 51 | 134, 308, 110 x 44 |
| P3 | 252, 82, 110 x 141 | 252, 227, 110 x 22 | 252, 253, 110 x 51 | 252, 308, 110 x 44 |

4 players: window zone 103.2 tall; the table roomy (score 56, die 56).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 30, 346 x 44 |
| seat row | 16, 82, 346 x 232.2 |
| table | 16, 322.2, 346 x 360 |
| hint | 16, 962.1, 346 x 44 |
| tokens | 16, 1014.1, 346 x 56 |
| bottom button | 16, 1078.2, 346 x 52 |
| table: name | 33, 335.9, 248 x 20 |
| table: score | 33, 351.2, 248 x 60 |
| table: from N | 33, 406.2, 312 x 26 |
| table: ledger (column) | 195, 397.2, 150 x 210 |
| table: band (card, PURGATORY) | 33, 447.2, 312 x 44 |
| table: pot | 289, 339.2, 56 x 56 |
| table: dice (die 56) | 33, 609.2, 312 x 56 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 82, 80.5 x 103.2 | 16, 189.2, 80.5 x 22 | 16, 215.2, 80.5 x 51 | 16, 270.2, 80.5 x 44 |
| P2 | 104.5, 82, 80.5 x 103.2 | 104.5, 189.2, 80.5 x 22 | 104.5, 215.2, 80.5 x 51 | 104.5, 270.2, 80.5 x 44 |
| P3 | 193, 82, 80.5 x 103.2 | 193, 189.2, 80.5 x 22 | 193, 215.2, 80.5 x 51 | 193, 270.2, 80.5 x 44 |
| P4 | 281.5, 82, 80.5 x 103.2 | 281.5, 189.2, 80.5 x 22 | 281.5, 215.2, 80.5 x 51 | 281.5, 270.2, 80.5 x 44 |

### iPhone Duo, folded (outer screen), 466 x 678 (`duo_folded`)

Insets used: 0 top, 0 bottom, 0 left, 84 right (points). Scale: 1.000 real points a layout point, so the layout is 466 x 678 points; portrait.

2 players: window zone 118 tall; the table tight (score 40, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 6, 350 x 44 |
| seat row | 16, 58, 350 x 247 |
| table | 16, 313, 350 x 188.9 |
| hint | 16, 509.9, 350 x 44 |
| tokens | 16, 561.9, 350 x 52 |
| bottom button | 16, 621.9, 350 x 48 |
| table: score | 26, 316.6, 120 x 44 |
| table: from N | 154, 316.6, 146 x 44 |
| table: ledger (column) | 206, 373, 150 x 57.9 |
| table: band (card, PURGATORY) | 26, 373, 330 x 44 |
| table: pot | 308, 323, 48 x 48 |
| table: dice (die 59) | 26, 432.9, 330 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 55.5, 58, 92 x 118 | 35.5, 180, 132 x 22 | 35.5, 206, 132 x 51 | 35.5, 261, 132 x 44 |
| P2 | 234.5, 58, 92 x 118 | 214.5, 180, 132 x 22 | 214.5, 206, 132 x 51 | 214.5, 261, 132 x 44 |

3 players: window zone 118 tall; the table tight (score 40, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 6, 350 x 44 |
| seat row | 16, 58, 350 x 247 |
| table | 16, 313, 350 x 188.9 |
| hint | 16, 509.9, 350 x 44 |
| tokens | 16, 561.9, 350 x 52 |
| bottom button | 16, 621.9, 350 x 48 |
| table: score | 26, 316.6, 120 x 44 |
| table: from N | 154, 316.6, 146 x 44 |
| table: ledger (column) | 206, 373, 150 x 57.9 |
| table: band (card, PURGATORY) | 26, 373, 330 x 44 |
| table: pot | 308, 323, 48 x 48 |
| table: dice (die 59) | 26, 432.9, 330 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 25.6, 58, 92 x 118 | 16, 180, 111.3 x 22 | 16, 206, 111.3 x 51 | 16, 261, 111.3 x 44 |
| P2 | 145, 58, 92 x 118 | 135.3, 180, 111.3 x 22 | 135.3, 206, 111.3 x 51 | 135.3, 261, 111.3 x 44 |
| P3 | 264.3, 58, 92 x 118 | 254.7, 180, 111.3 x 22 | 254.7, 206, 111.3 x 51 | 254.7, 261, 111.3 x 44 |

4 players: window zone 104.5 tall; the table tight (score 40, die 59).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 6, 350 x 44 |
| seat row | 16, 58, 350 x 233.5 |
| table | 16, 299.5, 350 x 202.4 |
| hint | 16, 509.9, 350 x 44 |
| tokens | 16, 561.9, 350 x 52 |
| bottom button | 16, 621.9, 350 x 48 |
| table: score | 26, 303.1, 120 x 44 |
| table: from N | 154, 303.1, 146 x 44 |
| table: ledger (column) | 206, 359.5, 150 x 71.4 |
| table: band (card, PURGATORY) | 26, 359.5, 330 x 44 |
| table: pot | 308, 309.5, 48 x 48 |
| table: dice (die 59) | 26, 432.9, 330 x 59 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 58, 81.5 x 104.5 | 16, 166.5, 81.5 x 22 | 16, 192.5, 81.5 x 51 | 16, 247.5, 81.5 x 44 |
| P2 | 105.5, 58, 81.5 x 104.5 | 105.5, 166.5, 81.5 x 22 | 105.5, 192.5, 81.5 x 51 | 105.5, 247.5, 81.5 x 44 |
| P3 | 195, 58, 81.5 x 104.5 | 195, 166.5, 81.5 x 22 | 195, 192.5, 81.5 x 51 | 195, 247.5, 81.5 x 44 |
| P4 | 284.5, 58, 81.5 x 104.5 | 284.5, 166.5, 81.5 x 22 | 284.5, 192.5, 81.5 x 51 | 284.5, 247.5, 81.5 x 44 |

### iPhone Duo, unfolded (inner screen), 669 x 951 (`duo_open`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.116 real points a layout point, so the layout is 599.4 x 852 points (insets 21.5, 17.9, 0, 0); portrait.

2 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 27.5, 567.5 x 44 |
| seat row | 16, 79.5, 567.5 x 279 |
| table | 16, 366.5, 567.5 x 283.6 |
| hint | 84.7, 658.1, 430 x 44 |
| tokens | 84.7, 710.1, 430 x 56 |
| bottom button | 84.7, 774.1, 430 x 52 |
| table: name | 33, 380.2, 469.5 x 20 |
| table: score | 33, 395.5, 469.5 x 60 |
| table: from N | 33, 450.5, 533.5 x 26 |
| table: ledger (column) | 416.5, 441.5, 150 x 117.6 |
| table: band (card, PURGATORY) | 33, 491.5, 533.5 x 44 |
| table: pot | 510.5, 383.5, 56 x 56 |
| table: dice (die 72) | 33, 561.1, 533.5 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 97.4, 79.5, 117 x 150 | 77.4, 233.5, 157 x 22 | 77.4, 259.5, 157 x 51 | 77.4, 314.5, 157 x 44 |
| P2 | 385.1, 79.5, 117 x 150 | 365.1, 233.5, 157 x 22 | 365.1, 259.5, 157 x 51 | 365.1, 314.5, 157 x 44 |

3 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 27.5, 567.5 x 44 |
| seat row | 16, 79.5, 567.5 x 279 |
| table | 16, 366.5, 567.5 x 283.6 |
| hint | 84.7, 658.1, 430 x 44 |
| tokens | 84.7, 710.1, 430 x 56 |
| bottom button | 84.7, 774.1, 430 x 52 |
| table: name | 33, 380.2, 469.5 x 20 |
| table: score | 33, 395.5, 469.5 x 60 |
| table: from N | 33, 450.5, 533.5 x 26 |
| table: ledger (column) | 416.5, 441.5, 150 x 117.6 |
| table: band (card, PURGATORY) | 33, 491.5, 533.5 x 44 |
| table: pot | 510.5, 383.5, 56 x 56 |
| table: dice (die 72) | 33, 561.1, 533.5 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 49.4, 79.5, 117 x 150 | 29.4, 233.5, 157 x 22 | 29.4, 259.5, 157 x 51 | 29.4, 314.5, 157 x 44 |
| P2 | 241.2, 79.5, 117 x 150 | 221.2, 233.5, 157 x 22 | 221.2, 259.5, 157 x 51 | 221.2, 314.5, 157 x 44 |
| P3 | 433, 79.5, 117 x 150 | 413, 233.5, 157 x 22 | 413, 259.5, 157 x 51 | 413, 314.5, 157 x 44 |

4 players: window zone 150 tall; the table roomy (score 56, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 27.5, 567.5 x 44 |
| seat row | 16, 79.5, 567.5 x 279 |
| table | 16, 366.5, 567.5 x 283.6 |
| hint | 84.7, 658.1, 430 x 44 |
| tokens | 84.7, 710.1, 430 x 56 |
| bottom button | 84.7, 774.1, 430 x 52 |
| table: name | 33, 380.2, 469.5 x 20 |
| table: score | 33, 395.5, 469.5 x 60 |
| table: from N | 33, 450.5, 533.5 x 26 |
| table: ledger (column) | 416.5, 441.5, 150 x 117.6 |
| table: band (card, PURGATORY) | 33, 491.5, 533.5 x 44 |
| table: pot | 510.5, 383.5, 56 x 56 |
| table: dice (die 72) | 33, 561.1, 533.5 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 25.4, 79.5, 117 x 150 | 16, 233.5, 135.9 x 22 | 16, 259.5, 135.9 x 51 | 16, 314.5, 135.9 x 44 |
| P2 | 169.3, 79.5, 117 x 150 | 159.9, 233.5, 135.9 x 22 | 159.9, 259.5, 135.9 x 51 | 159.9, 314.5, 135.9 x 44 |
| P3 | 313.2, 79.5, 117 x 150 | 303.7, 233.5, 135.9 x 22 | 303.7, 259.5, 135.9 x 51 | 303.7, 314.5, 135.9 x 44 |
| P4 | 457, 79.5, 117 x 150 | 447.6, 233.5, 135.9 x 22 | 447.6, 259.5, 135.9 x 51 | 447.6, 314.5, 135.9 x 44 |

## Color swatches

| Swatch | Hex | Job | Contrast on ink | on table |
|---|---|---|---|---|
| <span style="background:#15121a">&nbsp;&nbsp;&nbsp;&nbsp;</span> ink | #15121a | page background (the dark under the turn screen's candlelight; every other page) | 1.0:1 | 1.1:1 |
| <span style="background:#241b22">&nbsp;&nbsp;&nbsp;&nbsp;</span> table | #241b22 | the table surface placeholder (not drawn on the turn screen since Stage 6; the choice card's fill is mixed from it); the "on table" column is measured on it, the felt's own numbers are in build/main_screen/handoff_stage_6.md | 1.1:1 | 1.0:1 |
| <span style="background:#3b2c35">&nbsp;&nbsp;&nbsp;&nbsp;</span> table rim | #3b2c35 | the table's edge | 1.4:1 | 1.3:1 |
| <span style="background:#efe6d2">&nbsp;&nbsp;&nbsp;&nbsp;</span> bone | #efe6d2 | text; a scoring die's face | 14.9:1 | 13.5:1 |
| <span style="background:#f2e2bd">&nbsp;&nbsp;&nbsp;&nbsp;</span> warm bone | #f2e2bd | the big score on the table (Stage 7c) | 14.5:1 | 13.1:1 |
| <span style="background:#c2b49a">&nbsp;&nbsp;&nbsp;&nbsp;</span> muted | #c2b49a | secondary text, warm (Stage 7c; it was the gray #b9b0a6), and with it an empty slot's dashes (a low die's outline and pips until Stage 8, when the dice became painted faces); a token that is off is drawn at 45% opacity | 9.1:1 | 8.2:1 |
| <span style="background:#6b5e68">&nbsp;&nbsp;&nbsp;&nbsp;</span> line | #6b5e68 | outlines of tokens, Menu, Cancel; a non-scoring die's edge | 3.0:1 | 2.7:1 |
| <span style="background:#d8b15a">&nbsp;&nbsp;&nbsp;&nbsp;</span> gold | #d8b15a | as metal, the one control to press and the armed token; as ink, their words and what names things: gold leaf headings, the round line, section labels, ability names on cards (Stage 7c; see Controls) | 9.1:1 | 8.3:1 |
| <span style="background:#c9cfdb">&nbsp;&nbsp;&nbsp;&nbsp;</span> leader | #c9cfdb | the leader's crown, the thin rim of the leader's plate and its words on the kit's wood, nothing else (Stage 7b; it was a plate fill with dark text) | 11.9:1 | 10.7:1 |
| <span style="background:#3fd6c1">&nbsp;&nbsp;&nbsp;&nbsp;</span> targetable | #3fd6c1 | a seat you can fire on: its arch outline and its strip's frame | 10.2:1 | 9.2:1 |
| <span style="background:#ff9f43">&nbsp;&nbsp;&nbsp;&nbsp;</span> borrowed | #ff9f43 | a borrowed die once rolled with: ring, tag; an arriving die's dashed slot until the die forms in it | 9.1:1 | 8.2:1 |
| <span style="background:#ff5c57">&nbsp;&nbsp;&nbsp;&nbsp;</span> danger | #ff5c57 | Purgatory, a loss, an off-limits reason | 6.1:1 | 5.5:1 |
| <span style="background:#f08ba4">&nbsp;&nbsp;&nbsp;&nbsp;</span> P1 | #f08ba4 | Player 1 (rose; was pink #ff8fc7) | 7.9:1 | 7.1:1 |
| <span style="background:#7fb5db">&nbsp;&nbsp;&nbsp;&nbsp;</span> P2 | #7fb5db | Player 2 (sapphire; was blue #6fb8ff) | 8.4:1 | 7.6:1 |
| <span style="background:#34c771">&nbsp;&nbsp;&nbsp;&nbsp;</span> P3 | #34c771 | Player 3 (emerald; was green #7fe08a) | 8.4:1 | 7.6:1 |
| <span style="background:#bb94ff">&nbsp;&nbsp;&nbsp;&nbsp;</span> P4 | #bb94ff | Player 4 (amethyst; was violet #c3a0ff) | 7.8:1 | 7.0:1 |

Dark text (#15121a) on gold: 9.1:1; on leader silver: 11.9:1. Since Stage 7b no control has dark words on a gold or silver fill: the words are gold, bone or leader silver on the kit's wood (measured in `build/main_screen/handoff_stage_7b.md`).

Gold no longer marks the leader or Player 4. The leader keeps only the crown and the plate. Loans and arriving dice use the borrowed orange, not Player 2's blue. Danger is redder than Player 1, who is rose. The text inks and the seat colors are the kit's (`ui/kit.gd`, "The text styles"); the table screen's color names point at them.

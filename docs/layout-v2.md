Describes how the game is now; not process rules.

# Layout v2: the turn screen as a table

Status: Phase A (the turn screen) and Phase B (every other page: the pass page, the win screen, the Sin card, setup and the Sin pick, the log, the confirm, the Menu, Test notes, the title; the secret pick was removed in Stage 11d1), on `feat/layout-v2`. Both follow the same rules and the same point scale.

## The idea
The page splits into the board (the seats and the table) and the controls (the top bar, one hint line, the ability tokens, the bottom button). All players sit in one fixed row in seat order and never move; the player whose turn it is lights up in place, and there is no second portrait. The middle of the board is the table, one swappable surface holding the score, the dice (painted faces since Stage 8; drawn with pips before) and the pot, which dice visibly fly to and from. Nothing is drawn on the window art: previews, results, Spark and status sit in a strip under each window. An effects layer lies above the board and below the controls and banners; flying dice use it.

## Rules the frames keep
- Until 2026-12-29 every zone had a fixed frame for a given screen and player count and no state moved anything. On the match page that is replaced by even spacing (the next section): the bottom row never moves, two states that show the same things stand the same, and the rest glides when the page needs room for something. The frames below stay the sizes the page starts from.
- Taps 44 pt or more. The safe areas hold nothing but the background, except the side ones on an upright screen (only the folded Duo has one, 84 pt on the right): upright, every page uses the full width, centered (Ben's card "Widen every page (Recommended)", 2026-12-22). Its camera is in the top right corner, so what sits in the top row ends where that 84 pt starts: BACK on the Sin pick, How to play's page counter, the draw page's windows (`_top_right_in`; Ben's cards, 2026-12-22). There Menu is at the left margin on every page that has it (x 16 to 80; `lay.menu`, `lay.menu_left`), the round's plate and the final round's banner are centered on the page (`lay.round`), and a Sin's rules in a match start at the top with their title on Menu's line, the free height under Close (Ben's cards "Centered (Recommended)", "Yes, same line (Recommended)", "Build it (Recommended)", 2026-12-22).
- Type: Cinzel Bold for titles, names, numbers, the bottom button and tokens; EB Garamond for sentences. Six sizes on a turn screen at most (five until the larger words, 2027-01-01): 13 (the Menu, die tags, the card, and words with no room for 15), 15 (the score bar's labels, tokens, the round's sign), 16 (plates; sentences: the hint, the strips; the ledger card's notes and its word TOTAL), 20 (the bottom button; the new total on its pill and Purgatory's "740, no score this turn", Stage 11d2; the ledger card's rows), 24 (the ledger card's total), 40 (PURGATORY, and the score on a tight table), 56 (the score on a roomy table; Stage 4, layout B, Ben 2026-12-05). Six sizes exist, never more than five on one screen: the ledger card (24) and PURGATORY (40) are not shown together (Purgatory has no ledger; Stage 8h deleted version A, which had one). Since Stage 11d2 the turn screen's felt has no 16 and no 24 of its own. No text under 13.0 points and no Garamond under 16.0, in real points at every size: font pixel sizes are rounded up, never down.
- Boxes: no turn-screen state draws more than 33 rounded rectangles or painted pieces at 4 players (`TableScreen.BOX_LIMIT`; 26 until Stage 11d2b, then 27 (Ben's card "Raise to 27 (Rec.)": the total's pill took the nine-dice turn to 27), about 33 for the framed board of Stage 12g: the rival panels, the score bar, the round's plaque and the hint's strip) (dice, tokens, buttons, strips with a frame, filled plates, the table, the bar, the card). A painted kit piece counts as the one box it takes the place of (Stage 7b; `shape_counts` counts a control wearing a kit piece as a box, the leader's plate as a plate). A plain plate is words with no box, `shape_counts` counts no circles (the info mark's round coin on each window, Stage 11d2, was the last: it is gone since 0.38.0d part 8; the pot's dish went in Stage 12g, when POT moved into the score bar), and a ring on a die is the die's own outline, not a second box; a painted die is one die, ringed or not (`shape_counts`, Stage 8).
- Corner sizes of what is still drawn flat: 4 (rival dice's outlines and rings, tags), 10 (table dice's outlines and rings, the pot), 18 (the table). A rolled die is its painted face, with the face's own corners (Stage 8). Tokens, buttons, strips, plates and cards are kit pieces and have the pieces' own shapes (below).
- One job per color (swatches below).

## Even spacing on the match page (2026-12-29)
Ben: "Every single image, row, piece of text, button, and VFX particle must be evenly spaced". `ui/table/even_page.gd` (between `turn_seats.gd` and `turn_board.gd`) spreads the page after `_frames` has given every piece its size: `_frames(true)`, then `_match_frames(needs)`.

- What is on the page (`_page_needs`): the seats, the row under their panels only when a seat has something in it (a tag, Spark; on the unfolded Duo sideways only for the columns that have one), the table, the hint, the tokens, the bottom row, and on the table the score bar, the dice, and what stands between them (`extra`: a choice card, a player to pick, Purgatory's words, the price in Danse Macabre, the Master watching an escape or laughing, FREE, or upright a card over the whole board: a Sin's awakening, DANSE MACABRE's, Hubris's). A borrowed die's tag, and Feast's, count as part of the dice's row (`under`). A reserved place that is empty takes no room.
- The gaps ("Share the space (Recommended)", "Even within each box (Recommended)"): the free height is shared equally between all of them, in the page and inside the table alike. Held sideways, the seats with the table and the controls beside them are two columns, each with its own equal gaps ("Yes, that look (Recommended)"). The unfolded Duo sideways keeps the players around the table.
- The Menu is the round's sign at the top ("C but make sure it's visible", 2027-01-01; it replaces the button beside the big one): a tap anywhere on the sign, or on the red bar in its place, opens it, 44 tall at least (`_sign_button`). Three bone lines at the sign's right end say so (`_MenuLines`); on the folded Duo held upright the red bar runs on under the camera, so its lines are at its left end (`_lines_left`). The big button has its row's full width ("looks much better at full width"). The pass page keeps its own Menu button.
- The round's sign is centered at the top on every screen ("Center it (Recommended)"). The final round's banner is as wide as the table on the unfolded Duo sideways and full width elsewhere.
- A computer player's Sin name is right under its plate on every device ("Every device (Recommended)").
- An iPad held sideways draws the match page at its upright size ("Make it all larger (Recommended)").
- The slide ("Slide smoothly (Recommended)"): when what is on the page changes, each piece glides from where it is drawn to its new place in `SLIDE_S` (0.25 s, ease out). Taps land at the new places at once. A slide cut short goes on from where things are. Reduce motion: no glide. Nothing moves while the dice are in the air: the page keeps the last roll's room until they land.
- Moments that need room ("Makes room (Recommended)"): `_make_room` spreads the page for the Master's laugh, FREE, and TAKES THE LEAD, and lets it go after.
- A reading card over the match ends 8 above the safe bottom. A player's card and the score list leave the sign in view, lit and live; a Sin's card and the match log have their titles where it stands, so it is covered until they close (`_menu_hole`).
- While a player is picked, a screen too low for the player card and a tag's row (the folded Duo upright, small iPad windows) hides the words under the portraits, and they come back after ("Hide the tag (Recommended)", `_tag_beside_pick`).
- Upright, the page makes room for the real height of DANSE MACABRE's card where it is taller than the table ("Make it even (Recommended)", `_awaken_tall`). Not enough room on the 500 x 500 iPad window: there the card still ends about 12 over the message box for the longest text.
- The Hubris card beside the table keeps its 24 points between lines where they fit, taking the room over and under it down to 8 (`_hubris_place`). On a low screen held sideways it goes down to the foot of the column where it needs to: 24 on the iPhones, 18 on the folded Duo.
- Held by `tests/even_page_test.gd`: equal gaps within 1 pt on every screen at 2 to 4 players (a turn's start, a computer's turn, a tag, PURGATORY, the Master's laugh, FREE and a borrowed die; for the cards on the board, only that the page has room for them), the big button as wide as its row, no movement before the dice land, no jump when a slide is cut short.

## The kit (Stage 7b, Ben's card answers of 2026-12-06)
Every control, strip with a frame, filled plate and card is drawn from one set of painted pieces, `ui/kit.gd` (preloaded as `Kit`), made by `tools/kit_pieces.py` from the Sin pick's Take frame and rules panel into `assets/art/ui/kit/`. No screen styles its own controls: each is given its piece where it is made (`_token`, `_primary_v2`, `_pb_button`, `_pb_compact`, `_strip`, `_plate_v2`, `_top_bar`, `_table_card`, `_fill_rules`, `_sin_view`, `_fill_log_card`, `_frame_button`, `_name_fields`). A piece is a StyleBox drawn in the control's own rect, so no frame moves and every tap rect is what it was.

| Piece | What wears it | Words |
|---|---|---|
| Gold frame with fleur ends (`frame_gold`), with the shine | the one control to press now, on every page: the bottom button (Roll, Score the roll, End turn, Roll with Hubris or Glance, the Confirm of Feast, Superiority and Slow Drip), I'm Player n, Lock in, Close, Done (on How to play the gold is Next until the last card: #113), Pick Sins, Take, Continue match on the saved match's card (Stage 10b3), Rematch on the win screen (Stage 10b4), PLAY on the main menu (Stage 11b: drawn in the room under the painted word, with the room's own shine on the word, not the kit's on the frame; the dice are not part of it) | gold |
| Gold pill (`pill_gold`) | the armed token | gold |
| Pewter pill (`pill_pewter`) | every other button and token: the ability and Buy a die tokens, Cancel, Menu, Spark, Keep playing, the Menu sheet's six, Back, Next, Match log, Change Sins (the win page's; 0.38.0e item 14), Copy log, Deal them out, the player counts (the chosen one lit, in a bone rim: Stage 7e, Ben's card C3), the Sin pick's Back and its rules sheet's Close, New match on the saved match's card and Back on its question, TAKEN on the Sin pick (dimmed; Stage 7e, it was a dimmed gold frame), the name fields | bone (a token's cost line muted) |
| Red pill (`pill_danger`) | the confirm card's go-on button (Restart, Back to Sin selection, Main menu, and New match on "Start a new match?"), Restart match in the Menu (on the win screen until Stage 10b4, where Rematch took its place) | bone |
| Wood, no rim (`inset_wood`, `inset_danger`) | not a button: an "Always on" token, Choosing in a strip, the Purgatory plate (red), TAKEN BY on the Sin pick, the Copy card's box | as before |
| Wood in a thin colored rim (`inset_wood` under `rim_tint`, drawn slim) | what firing would do and Picked in a strip (the targetable color; Picked lit), the leader's plate (leader silver), Strike's, Deal's and Grasp's choice buttons (the chooser's seat color), a die's tag (bone for Feast's POT +90, orange for a borrowed die's; Stage 7c) | as before; the leader's crown and score are leader silver, the name its seat color (#112) |
| Pewter panel, nine slices (`panel_pewter`) | every card: the Menu, the confirm, Test notes, How to play's rule, a Sin's card, the match log's list | as before |

- States keep their meaning. Off: the piece at 45% (a token and a choice button dim whole, words too, as before). Pressed: the piece 15% darker. Armed: the gold pill and "Armed" in gold. Chosen: the pewter pill lit. Cancel and Spark: pewter. Danger: red wood.
- Slim: at a strip's 44 points a pill's rim took the room of two lines of words, so strips, the leader's plate, FINAL ROUND (red wood in the round plaque's metal rim since #117, `inset_danger`) and the choice buttons draw the same pictures as nine slices with small corners (a rim of about 2.5 points, 2 on a plate). This is how it was built, not something Ben chose; see `build/main_screen/handoff_stage_7b.md`.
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
| title | Cinzel Bold 20 (22 and 30 on the Sin pick), 13 (FINAL ROUND; its BEAT n or YOU LEAD is 20, bone, down to 13 where a long name needs it), 40 (the win title) | gold leaf (`Kit.gilt`), on gold `#d8b15a` | a page's or a card's title (New match, How to play, Menu, Match log, Test notes, Restart the match? and the other confirms, a Sin's card, the Sin's name and its rules sheet's title on the Sin pick), FINAL ROUND · BEAT n, Player n wins |
| a name as a heading | Cinzel Bold 40 (the pass page) | engraved in the seat's color (`Kit.gilt(label, true)`) | the player's name on the pass page (and on the secret pick until Stage 11d1 removed it) |
| PURGATORY | Cinzel Bold 40 | engraved in danger red | the band on the table |
| label | Cinzel Bold 13 (16 on Test notes) | gold `#d8b15a`, flat | ROUND 4 · GOAL 1000, PLAYERS, ENTANGLING ALLURE, the Test notes heading, section labels and lead phrases |
| ability | Cinzel Bold 13 (a choice card), 16 (a Sin's card, the Sin pick) | gold, flat | an ability's or a choice's name on a card: a Sin's card, the choice buttons on the table (Lose 50, Lend a die, a copy's name), the Sin pick |
| frame | Cinzel Bold 20 or 16 (stepped down to fit), 13 (the armed token) | gold | the gold frame's own words, the armed token's |
| button | Cinzel Bold 13 (tokens, Menu, Spark), 16 (page buttons) | bone `#efe6d2` | words on a pewter or red button and on a token; a die's tag |
| plate | Cinzel Bold 13, 16 | bone | a plate's score, POT n, the standings' scores on the win screen |
| body | Garamond 16 (20 on How to play's card) | bone (cream) | hints, results, card words, rules |
| emphasis (Stage 10d2, the Hubris odds only) | Garamond 16, bold (weight 700) | bone; the chance to win bold in gold `#d8b15a`; the 0 in danger red | on the Hubris card: the number to beat ("Beat **130**"), the chance to win ("About **4 in 10**"), "**80 more**", and the losing 0 in red |
| muted | Garamond 16 and 20; Cinzel Bold 13, 16 | warm muted `#c2b49a` | secondary sentences (the ledger card's notes, "Pass the phone to", "Pride · 0 points"), a token's second line ("Free", "50 points", "Always on"), a name field's "Player n", How to play's page count, a Sin's name under its window, the words on a dashed slot (NEW, FROM P2; FROM P2 is orange only while its die flies in, Stage 7e), the room's version line |
| score | Cinzel Bold 56 (40 on a tight table); 24 (the ledger card's total) | warm bone `#f2e2bd`, flat (leaf is for headings) | the turn's score on the table, the ledger card's total |
| ledger card (Stage 8g; on the card since Stage 11d2) | Garamond 20 rows, Cinzel Bold 16 TOTAL | amounts bone, TOTAL gold label ink | the ledger card's amounts and the word TOTAL (label ink, gold); the new total on the felt's pill is Garamond 20 bone (Stage 11d2) |
| a seat | as the text it is | its jewel tone, flat under 20 points | name tags, "Player 1 · Wrath", "Choosing", the standings' names, who chooses on a choice card, the active window's edge, a choice button's rim |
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
- A screen under 800 layout points tall uses the tight sizes: a window zone up to 118 tall, tokens 52, the bottom button 48. Taller ones use up to 150, 56 and 52. Where the table would be under 162 (its tight layout), the window zone gives up the difference, down to 100 (the iPhone SE: 114). Then the window zone is cut to this player count's windows (a window is as wide as its column allows), and where that leaves a roomy table shorter than the 4-player board needs (`_room_need`: the number at 56 and five dice as big as the width allows, 49 on the iPhones, inside The room's figures, PURGATORY and a choice card clear) the windows give the rest (Stage 11d3; Ben's card after 11d2b, "Shorter windows (Rec.)"; this replaces Stage 4's "the window zone is as tall as this player count's windows" for 2 and 3 players): at 2 and 3 players the windows are 108.7 tall on the iPhone, 110.4 on the iPhone 17 and 118.1 on the iPhone Max (the frames below), still taller than 4 players' 108.
- On a desktop with no faked device the point size is guessed from the shape: 393 wide for a screen at least 1.95 times as tall as wide, 375 wide from 1.7, else 852 tall. The tests use this at 1080 x 2340 (393 x 851.7) and 1080 x 1920 (375 x 666.7).

Every resize (a fold or unfold, a rotation, an iPad window changing size) reads the size and the safe area again and draws the turn screen at the new size. The match is not touched by a resize.

## Zones, portrait
Page: 16 pt sides; 6 pt below the top safe area, 8 pt above the bottom one; 8 pt between zones. The safe area is at least 10 pt in from the screen's top and 8 from its foot, upright and sideways, whatever the device reports (`EDGE_TOP`, `EDGE_FOOT`, `_apply_safe`; #83, Ben, 2026-12-23: "We shouldn't have UI up against it", cards "Enough room (Recommended)" and "Yes, upright too (Recommended)"): of the upright sizes this moves the Duo, folded and open, at the top. Top to bottom: top bar 44, seat row, table, hint 44 (two lines of 16), tokens 56 (52 tight), bottom button 52 (48 tight). The seat row is the window zone (as tall as this player count's windows, at most 150, or 118 tight) plus plate 22, rival dice 24 (one row), strip 44, with 4 pt between them (102 in all under the windows, 108 since Stage 12g's seat panels, the table giving the 6; Stage 11g, Ben's card after 11f, "A (Rec.)": until then the rival dice held two rows, 51, and 129 in all). The windows are sized as they were with 129 under them (`SEAT_UNDER_WIN`), so the 27 the one row frees goes to the table on every screen and player count. The table takes what is left, up to 360; on a screen taller than that needs, the spare height sits between the table and the hint, so the controls stay at the bottom.

The top bar, the seat row and the table use the whole width. The controls (hint, tokens, bottom button) are at most 430 wide and centered.

## Sideways
Since #80 (Ben, 2026-12-21: "Landscape too"; his cards of 2026-12-23) the game turns with the device: iPhones, the Duo folded and open, and iPads with their windows. A screen wider than tall takes this arrangement when it is at least 640 layout points wide (`SIDE_LEAST`: the table and the controls side by side); a small, nearly square iPad window keeps the upright one. An upright window under 390 points wide is drawn smaller (`NARROW_W`).

- The match, on every sideways screen but the unfolded Duo (below): two equal halves with 32 points between them (`SIDE_MID`; #83, Ben's card "As pictured (Recommended)", 2026-12-23): the windows and the table on the left, the top bar, the hint, the tokens and the bottom button on the right. A half holds four players from 328 points (`SIDE_HALF`, more where the page is drawn under 1:1). Where two such halves do not fit (the folded Duo, the SE; `lay.side_even` is false) the table keeps that width, the right column is at least 300 (`SIDE_CTL`) and the center gets what is left, 8 to 32, anything past that going to the right column: 25 layout points on the folded Duo, about 27 between the drawn edges ("About 27, as pictured (Recommended)"). Between the top bar and the hint, that column shows the current player's abilities ("Current player's abilities (Recommended)"); a card takes their place. A token is never narrower than its words.
- A low screen (`side_short`: a safe area under 560 layout points, the iPhones and the folded Duo) shows its pages in two halves ("Build this look (Recommended)"): New match, the Sin pick, a Sin card, the win page, the pass page and the player card. The picture is on the left and the words and buttons on the right, of at most 860 points: equal halves with 32 between them where the match has them, else 42% on the left and 24 between (`_side_left`, `_side_gap`).
- A card's title too long for the column goes on two lines ("Title on two lines (Recommended)"); Hubris's Roll goes above Cancel where the two do not fit side by side ("Build both (Recommended)").
- The main menu: PLAY keeps its place, 48 below the table's far edge ("48 pt, as pictured (Recommended)"); where the menu is drawn small, PLAY's button is never under 44 of the phone's own points high, the links are spread, and there is no version line (Ben's cards, #84: "Hide it sideways (Recommended)", "Hide it there too (Recommended)").
- Sideways, the abilities beside the table are not drawn while a practice lesson card lies over any of them ("Hide the panel (Recommended)", #84).
- Short sideways screens (the iPhones, the folded Duo): a line in the pass page's news box has the same room on both sides ("Even it out (Recommended)", #84).
- Turning: the insets are set first and the page is built once for the new shape; a half turn is caught by the display's safe area changing. tests/rotate_test.gd turns it while the dice roll, with a card up, in a name and in the practice, and measures the halves, the center and the edge room.
- tests/fit_*_test.gd hold every supported size, both ways round, to the fit check's rules. The sideways sizes are the `*_side` and `win_*` entries of `TableScreen.DEVICES`; the phones' sideways insets are guesses until read on a device.

### The unfolded Duo sideways: the table in the middle
Since #106 (Ben's cards, 2026-12-24: "Around the table (Recommended)", "Looks right (Recommended)"; `lay.around`). A phone's sideways screen that is not low (`side_short`) and has room for a 430-wide table with a player's column at each side takes it: of the devices below only `duo_open_side`, and a wide desktop window with no device faked. An iPad never does, though it has the room (`device_word`): Ben asked for it on the Duo only. `lay.side_col` is true on the other sideways screens, the ones with a controls' column. tests/duo_around_test.gd holds all of this.

- The middle, 430 wide (`AROUND_MID`): the table from 58 down, at most 360 tall, and under it the hint, the tokens and the bottom button. The sides start 24 from it (`AROUND_GAP`).
- The players, in turn order clockwise: 2, one on each side at half height; 3, the first on the left at half height, the other two on the right; 4, two on each side, 12 apart. A seat's panel is at least 150 wide (`AROUND_SEAT`), and its tag widens only inside its own column.
- The round's badge, and FINAL ROUND in its place, are centered at the top ("Yes, there (Recommended)"; `lay.round_mid`); the Menu stays at the right. FINAL ROUND's bar is as wide as the table (#108, "As wide as table (Recommended)"; `_final_rect`). On every screen it is as tall as the Menu, red wood in a metal rim, FINAL ROUND small and BEAT n or YOU LEAD large (20 points; 18 on the folded Duo held sideways, where both would not fit; #117, Ben's card "Red (Recommended)", 2026-12-25; `tests/final_bar_test.gd`).
- No abilities panel ("Drop it there (Recommended)"). A choice card, Hubris, the awakening and the Menu's card open over the table, as upright.
- The Purgatory hint breaks after its first sentence ("Break after sentence (Recommended)"), where that is two lines at most. After Glance's or a failed Hubris's sentence it is shorter on every screen: "You're in Purgatory. Roll a 1, 2 or 3 to get out." (`PURG_SHORT`, #118).
- The practice's lesson cards and the first-match tips are as wide as the table, in the middle of the screen both ways ("Middle of screen (Recommended)", "As wide as table (Recommended)"). A lesson card moves up or down only as far as clears the control it lights by 6 ("Move it aside (Recommended)"). With rolled dice on the table a tip does the same for them, 6 clear (#108, "Move it off dice (Recommended)"; `_off_dice`). The tip after a fall leaves out how to get out here, because the message bar under it says so ("Short on Duo sideways (Recommended)", #111); on every other screen the tip covers the bar and says both. The pick tip stays in the bottom button's place ("Keep it low (Recommended)").
- On a rival's turn in the practice there are no buttons, as on a computer's turn in a match ("No buttons (Recommended)", 2027-01-01).
- The Sin's name of a player the game plays is 4 under the plate (#108, "Right under its plate (Recommended)"); on the other screens it stays in the strip.

## Seats
Equal columns, 8 pt apart, across the board. Each window is as wide as its column allows, capped by the window zone's height (shape 0.78, the art's), centered and standing on the plate line; so windows grow at 2 and 3 players; the window zone is as tall as the windows, so at 4 players on a phone the zone is 108 and the table takes the rest. At 2 and 3 players the windows are shorter than their columns allow, so the table is as tall as the 4-player board needs (Zones, portrait; Stage 11d3). The plate, the rival dice and the strip are as wide as the window plus 40, at most the column.

- Corrections (0.38.0d part 8, session 11, from the turn group's reviews; the build is right and these replace the lines below where they differ): Plate: a plate too narrow for its words at the widest spacing (name to score 8, crown to name 3, inset 6) closes its gaps only by the pixels it is short, name to score first, then crown to name, then the inset, never under 4, 2 and 4, or 3, 1 and 3.5 where the name would still be cut (`PLATE_LAST`, #117, Ben’s card “Close the gaps (Recommended)”: a leader’s P2 was cut to P on the folded Duo held sideways) (`_plate_spacing`, `PLATE_WIDE`, `PLATE_TIGHT`; 0.38.0e fix round step 7, Ben’s cards “Gaps use all room (Rec.)” and “Build it, rewrite rule (Recommended)”; from 0.38.0b to then it jumped whole steps, 8 then 5 then 4), so a leader’s four-figure score can sit 5 apart; the active seat's leader keeps its seat-colored rim and name with the crown alone (0.38.0d D27: no silver rim inside the turn rim); plates say P1 to P4 at every table size (`seat_tag`). Rival dice: a seat holding more dice than its row shows has an "N dice" tag, not "+N" (Ben's card "Keep new (Rec.)"); since 0.38.0e item 7 it is the plain status tag (the "Your turn" piece: wood in a bone rim, `MORE_H` 27 tall, reaching 1.5 over and under the row) so it no longer reads as a button. Score bar: before the roll THIS TURN says 0 and TOTAL the banked score, and in Purgatory TOTAL stays bone (0.38.0c audit rows 4 and 15: one meaning per column, red is for a loss); the roomy table's pill and "740, no score this turn" were replaced by the score bar (Stage 12g). Wrath's strip button is hidden under a target card (Stage 12h); the Spark button says "Spark the 6" (Stage 13d2); the target card is the pewter panel at every table size (Stage 12h). Ledger card: TOTAL's word is 20 and its number 40 (`LEDGER_TOTAL_WORD_PT`, `LEDGER_TOTAL_PT`, Stage 12j), the amounts are gold for a gain and red for a loss (the first row and Free in bone), and the card has Match log over Close (Stage 12i). A seat's matching pop: its glow and rim start with the source pop and its number comes `HIT_FLOAT_AT` (0.15 s) after (Stage 12c); under Reduce Motion it fades in over `POP_S` (session 11). The "why it costs again" hint names the attack by its short name and says a tie for the most points as "you are tied for the lead" (session 11). A ring that glows on a die (the escape's bone, the Spark's ember) is a glow behind the face, never over it (session 11).
- Window: the art masked to its arch (the art's corners are clear; no square frame is drawn). The active seat lights up in place: an arch outline in its seat color, and its window moves (Stage 9, D: living portraits at the table): its Sin's frames as on the Sin pick (`ui/sin_live.gd`; Greed idle only; Wrath too since 2026-12-26, 24 breathing and 23 roar pictures in place of his puppet), since Stage 11a the frame due now on every phone, never two mixed, and holds (still, headless, Reduce Motion, including the Menu's switch flipped on the page, and under the main menu: it shows its still, as every other seat does). Only that Sin's frames are in memory (`SinLive.focus`, `TableScreen.table_live`); the pass page has no moving window, but since Stage 10a it loads the next player's Sin's frames on a thread (not for a seat the Master holds), so their window moves from the first frames of their turn screen. Since Stage 10a the frames and stills have mipmaps and the window draws with them (at 4 players on an iPhone a window is about 255 px from 640 x 820 art; without them each new frame aliased in its own way, Ben's "fuzz"). A seat the Master holds does not move (his look is in its window); on the fall itself the window keeps moving under his look as it fades in. While its frames load, the window shows its first idle frame, which differs from its still (the frames' own grade). A seat you can fire on, and one in Purgatory, is outlined in its own seat color (#116, Ben: “Sin portraits should never share outline colors”; until then targetable teal and danger red, the same on every seat); one that cannot be picked is dimmed; in Purgatory the art darkens, and the red is on its plate and tag. A seat that just lost points keeps the danger red outline.
- Info mark: none since 0.38.0d part 8 (Ben, 2026-12-15: "i really dont like the i icon at all. the player should just tap the sins window"; cards "Remove it there too (Recommended)" and "One more first-match tip (Recommended)"). It replaces Stage 11d2's card ("a small pewter "i" mark on each portrait"; `_InfoMark`, `INFO_D` and `INFO_IN` are deleted). A tap on a window opens that seat's card (its Sin card button the Sin card) while nothing is armed, as before; while an ability is armed the windows are targets. The tip strip shows its words alone on the pewter panel, `TIP_GAP` (6) from the corner ornaments on both sides as Stage 11e set it, the words taking the coin's room. The awaken tip reads "Abilities are open: one a turn. Tap an ability to arm it, or a Sin’s window to read it." A tip of its own teaches the tap, "window" in `TIPS` after "roll": "Tap a Sin’s window to see their card.", once a phone like the others (`tips_seen`, [prompts]), on a person's first turn after the roll tip was seen (any turn if it was seen on an earlier screen), with nothing armed and no card open, and never in a turn another tip showed in, either way round (`tip_turns`, `tip_last_turn`; `fix038d_test test_window_tip`).
- Larger text (Ben's cards "Yes, fix the crown (Recommended)" and "Use the cross-fade (Recommended)", 2027-01-01; this replaces the lines below where they differ): plates, tokens, and their words are larger (the sizes are in `ui/table/base.gd`; where everything stands is locked in `tests/spacing_larger_text.json`). No "Your turn" under a person's plate: the lit window and plate say it. The score bar has two halves, THIS TURN and TOTAL; the spare dice are counted on Buy a die's second line ("50 · 5 left"), and a bought die burns away there. The leader's crown stands on their window, at the top of the arch, or on a sideways page in the corner beside it, off the art (`_crown_set`). A computer's turn shows no buttons, and a die it buys only forms in its slot.
- The leader (Ben, 2027-01-01: "Remove it. Change the outline of their card to be more ornate instead", then "Remove the fleur de lis, they look bad" and "Build and commit" on the plain frame; it replaces the crown wherever these lines name it): a plain, thin silver frame round their window (`_LeaderArch`; its picture `assets/art/look/leader_frame.png` was painted with SpriteCook): about 4.3 wide on a window 78 wide, along the arch, square at the foot, no ornaments; it grows and shrinks with the window. A soft silver light behind it, and inside it the color the window's edge has now (the turn's, a target's). It stays clear of the page's wooden border. In Danse Macabre the roses alone say who leads. The row of buttons has one size of words ("All the same size (Recommended)"). Guard: `tests/larger_match_test.gd`.
- Plate: the name and the score, 13, centered together under the window, 8 apart (`PLATE_GAP`; Stage 11d2, Ben's card "Plates: each name and score centered under its window, 8 pt apart"; the leader's crown sits 3 before the name; mock `build/main_screen/stage11c/mockups/plates_*.png`; until then the name sat at the plate's left and the score at its right). One form for the whole row: PLAYER 1 to PLAYER 4 where every plate has room, else P1 to P4 on all of them. A plain plate is words only (Stage 7e tried the quietest piece, `inset_wood` with no rim, and stopped: at 4 players it takes Purgatory and Spark armed out of turn to 27 boxes and nine dice to 29, over the 26 limit); the leader's is the kit's wood in a thin rim of leader silver, with a small crown and its score in leader silver and its name in its seat color (#112, Ben's card "Player's color (Recommended)"; until then silver too); on a tie for the lead no plate has it (Stage 10b: a tie for the win is a draw; from Stage 7e, Ben's card B3, the later seat had it); in Purgatory, the kit's red wood, the name in its seat color, or a lighter tint of its hue where the seat color is under 4.5 : 1 on the red (rose and amethyst; `Kit.SEATS_ON_RED`; 0.38.0e item 11, Ben's card "Keep the seat color (Recommended)"; it was bone).
- Rival dice: 24 pt, painted faces (Stage 8), 3 pt apart, in one row (Stage 11g; until then two rows, and past what two rows held they shrank to fit). A seat with more dice than fit the row at 24 pt (3 at 4 players on every supported phone, 4 or 5 at 2 and 3 players) shows the ones that fit less one, then "+N" for the rest, Garamond 16 in bone, on the dice's line (`rival_shown`, `_more_tag`; Stage 11g, Ben's card after 11f, "2 dice + '+N' (Rec.)"; until then they shrank to fit), so at 4 players a seat with 4 or more dice shows 2 and "+N"; a die forming in or leaving a crowded row does so at the tag. The seat's card shows every die under LAST ROLL, at the row's size, wrapping (Stage 11g; the card had no dice before). The active seat's dice are on the table, so its own row is empty. A borrowed die is ringed in the borrowed orange once a roll was made with it; until then it waits as a dashed slot after the old roll (Stage 7e, Ben's card B2; audit 2.3: the old roll's last die was ringed).
- Strip (44 tall): one thing at a time, in this order: Spark of Rage on another's turn (a 44 pt button), what firing would do (the kit's wood in a thin rim of the targetable color), Picked (the same, lit), why it cannot be picked, "P2 chooses" (the framed status tag, its words and rim in the seat's color: 0.38.0e item 13, Ben's card "Framed tag like 'Your turn' (Recommended)"; it was plain wood, and the choice card keeps "Player 2 is choosing"), what the last ability did to this seat, else the seat's status (Your turn, In Purgatory, Armed, Slowed, 1 die out; Slowed was Lethargic until Stage 7e). "In Purgatory" is the framed status tag in red, a red rim (`DANGER`) and red words lightened to 4.5 : 1 on the wood (`Kit.DANGER_ON_WOOD`), on a rival's strip and, on the turn seat, as a second tag under the "Your turn" ribbon; where it does not fit one line it wraps to two inside the tag (0.38.0e item 2, Ben's card "Framed tag in red (Recommended)"). Every status tag keeps 4 pt between its words' ink and its drawn rim (3.3 pt at the strip's scale, measured: `TAG_RIM_PT`, `TAG_ROOM_PT`); words that would come closer go to two lines of Cinzel Bold 13 (0.38.0e item 7, Ben's card "4 pt room + plain tag (Recommended)"; `tests/screen_standards_test.gd` rule 165). Garamond 16 on up to two lines; words that would take three are set in Cinzel Bold 13. Words with no frame use the strip's whole width ("In Purgatory" broke into two lines; Stage 7e, audit 3.5). In a framed strip (what firing would do, Picked), words too long for one line of 16 are set in Cinzel Bold 13, broken where the two lines come out most even (Pay 50 / or a die), when such a break fits; two lines of 16 sat 4 to 5 px from the rim (Stage 7e, audit 3.6). Since Stage 10d, while the target card is up (Controls), what firing would do, Picked and why not are its rows, so the strips show each seat's status meanwhile.

## Table
The plum look (#125; Ben, 2026-12-26: "Black stone for normal, plum for final round"): it replaces the wood, the oxblood felt and the candlelit dark below and above wherever they are named. Letters: Cinzel Rounded (`assets/fonts/Cinzel-Rounded.ttf`, `tools/rounded_font.py`), one weight, wherever this file says Cinzel Bold. Kit: every "wood" is black stone, red stone on a danger piece (`tools/kit_pieces.py`). Wall: plum, lit in an ellipse of the screen's size centered on the table or the page's subject, with the same slow swell; a red curtain 15 points wide along all four edges of the whole screen, never squeezed (the sides alone until #163, 2026-12-30; Ben: "the top and bottom of the match screen should have the same border as the sides", his cards "Same strip (Recommended)" and "Yes, all of them (Recommended)": every page with this wall). Board: plain plum in the frame lit gold (`FRAME_GOLD`), a pair of roses in each lower corner, 19% of the board's width on the iPhone's shape to 25% on the folded Duo's, at most 46% of its height (`ROSE_SHARE`, `ROSE_TALL`). Pictures: `tools/plum_look.py`. Since #126 (2026-12-27) the Sin pick and its rules sheet are on this wall and these curtains too, and the home screen has a black stone table and the rounded letters (both under Phase B); the home room's back wall keeps its own art.

One node (`TableSurface`). Since Stage 6 (Ben, 2026-12-05, mockup 2) its fill is a dark oxblood baize drawn by a shader, inside a wood rim drawn from the home room's table top (`assets/art/room/table_top.png`), 9 pt wide on a roomy table and 6 on a tight one, inside the padding, with the 18 pt corner. It is drawn in the node's own rect, so no frame moves, and it is still the one rounded rectangle the table counts as in the box rule. Swapping the fill changes nothing else.

Behind the board (Stage 6b, Ben, 2026-12-05: "Candlelight only"; it replaces Stage 6's baked room): candlelight drawn in code, with no picture. The page's dark, a warm pool of light centered on the table's frame and spilling a little past its rim (an ellipse 1.08 times the table's half width and 1.30 times its half height), and corners darker than the page. It is the turn page's background layer, under the board, the effects layer and the controls, and reaches the screen's edges. The only motion is a very slow swell of the pool's strength (8% at most, waves of 6 to 15 s), held while still, headless or with Reduce Motion on.

The same candlelight is behind pass the phone, the win screen, How to play, the match log and Test notes (Stage 7b, Ben, 2026-12-06: "Yes (Rec.)"), with its pool on the page's subject: the player's window, the rule's card, the log's list, the notes card (`_page_bg`; `page_glow` is the light of the page filled last). Setup and a Sin's card have it too (Stage 7c, Ben, 2026-12-06: "Yes, both (Rec.)"): on setup the pool is on the player count, the two start buttons and the name fields, on a Sin's card it is on the card. The cards over the turn screen (the Menu, the confirm) have none.

- The framed board (Stage 12g; it replaces the bullets below where they differ): the felt sits in the cards' pewter frame (`panel_pewter_rim`, its metal 9, 6 on a tight table). At its top, 12 in from the felt's inner edge, the score bar (`_score_bar`, `t_bar`; `inset_wood` in a muted rim, 90 tall, 66 on a tight table): three sections, DICE LEFT (the spare dice; it was POT until #113, Ben's card "DICE LEFT (Recommended)", 2026-12-25) and TOTAL 80 wide each or what the label needs with `BAR_LABEL_CLEAR` (8) each side, 86 on the iPhones, THIS TURN the rest and so centered on the table (Ben, 2026-12-22: "Center it (Recommended)"), with hairlines between; labels Cinzel Bold 13 in label ink, values Cinzel Bold (POT and TOTAL 20, THIS TURN the score's 56, 40 tight), each centered on its section by its ink. Before the roll the middle says POINTS and the total "–"; in Purgatory 0 and the total in danger red with no ›. After the roll the total has a › to its right in the space it leaves, and a tap anywhere on TOTAL (44 tall at least) opens the ledger card. No pot dish and no pill: a die to or from the pot forms or burns at the middle of POT's section, and the pot's number bumps and dips there. The band (`t_mid`) is between the bar and the dice: PURGATORY, FINAL ROUND, the Master (smaller there) and the band cards (Strike's, Deal's and Grasp's choices, Bite's tiles, the confirms), centered in it. Hubris's card and the target cards start under the bar (on a tight table at the bar's top). The dice row is centered across the felt, as wide as the score bar at most and 30 from the bottom (#116). The hint under the felt is a framed strip (12e option B: `inset_wood` in a muted rim, its words 16 in from each side (10 until #118), `HINT_PAD`). The seat row is 108 under the windows (rival panels, the Your turn ribbon); the round line is on a plaque.
- The room (Stage 11d2b; Ben, after 11d2: "do you not feel that this is far too cramped?"; the figures in `build/main_screen/MAIN_SCREEN_STAGES.md`, "After 11d2"; they replace 11d2's 16 inset on a roomy table): fixed figures, minimums, measured on the drawn ink of the iPhone and the iPhone Max at 2, 3 and 4 players, before the roll, after it, with nine dice and in Purgatory (`tests/stage11d2b_room_test.gd`, which fails under any of them). 32 from the felt's inner edge (the rim's inner edge) to the big number's ink, left and top; 16 from the foot of its ink to the top of the total's pill (in Purgatory, to the line's ink); POT's ring 32 in from the top and the right, its middle level with the number's; the dice 32 from the left and the bottom (a die's soft shadow below it is not its ink). `ROOM_PT`, `ROOM_PILL_GAP`, `_room_frames`. The pot keeps its 56, so the number's ink starts (56 - its height) / 2 under the 32 (38.7 for the 56 number, 45 for the 40): its middle is the pot's. The number's ink box is the box of every digit and sign from the glyphs' outlines (`_number_ink`), and its left edge is the first glyph's ink (`_ink_left`), so any number starts on the figure; each figure keeps two device pixels clear for antialiasing. Where a table is short, in Ben's order: the dice shrink (five always in one row), then the number drops to 40 (`DIE_FLOOR`, 40): the die is the largest that keeps PURGATORY 8 clear of the Purgatory line and of the dice (`PURG_GAP_PT`; Ben's figure since his card after 11d2b) and a choice card clear of them. Since Stage 11d3 the windows give a 2- or 3-player table the height the 4-player board needs (`_room_need`, the same sums solved for the table's height), so on the iPhones the number is 56 and the dice 49 at 2, 3 and 4 players (the test checks it); until then the 2- and 3-player table was 245.5 and the number 40, the dice 31 (iPhone) or 32 (iPhone Max). PURGATORY's capitals and the Purgatory line are placed by their ink from the glyphs' outlines (`_purg_cap_ink`, `_purg_line_ink`; Stage 11d3, the hand-measured `PURG_CAP_INK` and `PURG_LINE_INK` left 7.3 where 8 was meant and are only the fallback), PURGATORY 8 clear of both plus two device pixels for antialiasing (Ben's card after 11d2b). The tight table (the SE) keeps 11d2's 4 inset (`INSET_TIGHT_PT`, `_tight_frames`). Even spacing (Stage 11g, Ben's card after 11f, "Even spacing (Rec.)"): the height a roomy table has past `_room_need` (the pieces at full size and every figure above) is shared in thirds: a third above the number and POT (on top of their 32), a third between the pill's row and the dice (on top of the least that gap may be, `_room_mid_need`: PURGATORY 8 clear of its line and the dice, or a choice card clear of the dice), a third below the dice (on top of their 32). The sizes stay (number 56, dice 49, POT 56); PURGATORY, a choice card and the Master's place follow the pieces. `lay.room_third`. On the iPhone the spare is 27 at 2 and 3 players and 28.3 at 4 (thirds of 9 and 9.4), on the Max 27 and 37.6 (9 and 12.5); `tests/stage11d2b_room_test.gd` checks each third within 1 pt, the top and bottom on the drawn pixels.
- Roomy (a table 229.5 or taller, `ROOMY_MIN`; the window zone makes it 245.5 or taller in portrait): the cleaner board (Stage 11d2; Ben's cards "Big number, total, pot, dice (Rec.)", "Left (Rec.)", "Small pewter pill (Rec.)", "Points alone (Rec.)"; mock `build/main_screen/stage11c/mockups/`). At the left, the big number (Cinzel Bold 56 in a 60 row, warm bone): your points before the roll (nothing under it: the points alone), the turn's total change after it (+90 after the roll, +160 after Feast, +40 after a die bought; Stage 11a), 0 in Purgatory; its ink as The room says. 16 under its ink (`ROOM_PILL_GAP`), the total's row (`t_from`, 30 tall, `TOTAL_ROW`): after the roll the new total and a chevron ("830 ›", Garamond 20 bone, `TOTAL_TAP`) centered on a small pewter pill (`pill_pewter`, as wide as its words plus 12 each side, `TOTAL_PAD`), which shows that a tap opens the ledger card; in Purgatory "740, no score this turn" (Garamond 20, red) in its place, with no pill. No name line (the lit window and the strip's "Your turn" say whose turn it is) and no ledger on the felt (it is the ledger card). The pot at the top right (a round dish, 56), 32 in from the top and the right, its middle level with the number's, 16 clear of the number's row (`BLOCK_POT_GAP`). The band (44) is the pill's place (Stage 11d2b): a choice card takes it and the pill is hidden while the card is up; it stays at least 4 above the dice (`BAND_DICE_GAP`). The dice along the bottom, 32 from the left and the bottom (see Dice; a row of six or more smaller dice keeps the row's foot).
- Tight (under 230, the SE only, a size not designed for): the score (40, 120 wide), its digits' top on the inset, with the total's row beside it (the pill or Purgatory's line, centered on the score's row); the pot 48, its top on the same line as the score's digits; the band 2 under the pot; the dice 48 or larger.
- The band is the only place a card or PURGATORY goes, so nothing ever covers the pot, the score, the total's pill or the rolled dice, but for the Hubris card on upright screens, which covers the score bar while it is open (#109, Ben's cards "Cover it (Recommended)", "Cover it here too (Recommended)", 2026-12-24; it is up before the roll, so no dice are under it). Empty, it is part of the table. One exception (Stage 8b, Ben's card "Much bigger (Rec.)"): the Master, head and shoulders, stands on the felt behind PURGATORY, across the band and the words above it, on the fall, while he watches the escape roll, and on its end. His rect is MASTER_W (0.92) of the felt's width at most, standing MASTER_GAP_PT (6) above the dice's row, his top at the score bar's top at most (`_master_rect`); he never covers the dice. He is over the score bar and its words (#77, Ben: "I just meant the normal board text"): the bar's next sibling on the table (`_put_master`); PURGATORY, and FREE on the escape that frees the player, are over him. The big number, its label THIS TURN (#77, Ben's card "Fade it out (Recommended)") and the total fade while he is up (Ben's card "Fade the header while he's up (Rec.)": their alpha is 1 minus his presence) and come back as he goes; POT and TOTAL's label do not fade; PURGATORY stays in front at full. Contrast over him (`tools/master_contrast.py`, every frame of the fall, the iPhone, measured in Stage 8b): PURGATORY 3.35 : 1 at its worst frame against the brightest 5% under it (mark 3), 6.0 against the mean. The hint is under the table and he never reaches it.
- Dice: since #116 (Ben's card "Build it (Recommended)", 2026-12-25) a roomy table's dice are sized for how many the turn is rolled with (`_room_die`, `_turn_dice`): that many across the score bar's width (8 between up to five, 6 from six on), at most a fifth of the table's width (`DIE_PART`) and what the height leaves above the band's least, 30 from the felt's foot (`DICE_FOOT_PT`, room for a borrowed die's tag). They keep that size through the roll and Feast; a die bought or lent after the roll joins at that size while the row has room, else the whole row shrinks to fit (iPhone, one die bought: 4 dice go from 65 to 60, 5 from 57 to 48). On the iPhone: 65 for up to four, 57 for five, 48 for six, 30 for nine; three dice are 90 on the unfolded Duo upright, 86 on it sideways, 90 on the iPad upright, 111 on it sideways. The spare height is no longer shared in thirds. The tight tables (the folded Duo, phones held sideways) are unchanged: they have no spare height. The frames below are for the three dice of a match's start. Until #116, on a roomy table (Stage 11d2b, The room) the largest that keeps five across with 8 between them inside the 32 figures, PURGATORY 8 clear and a choice card clear, never over 72: 49 at 2, 3 and 4 players on the iPhones (Stage 11d3; 31 and 32 at 2 and 3 players in Stage 11d2b). On a tight table the base (48) grown into the table's free height under the band (4 of it kept), never over 72, and never wider than five across (55 on the SE at 4). Before: 55 on the iPhones at 2, 3 and 4 players (Stage 11d2), 59 at 4 players on the iPhone from Stage 7c to 11d1. 1 to 5 at full size, left to right from the same place; 6 or more in the same row, smaller. The look (Stage 8; Ben's cards "Painted ivory, SpriteCook", then "Use, light evened (Rec.)" and "Keep it (Rec.)", then after Stage 8c "Yes, cool ivory a touch (Rec.)", "Dim less, gray it (Rec.)" and "Keep squared (Rec.)"): a rolled die is its painted face, aged ivory with a silver edge, inked pips and a thin dark rim (`TableScreen.PLAYER_DICE`, `assets/art/runtime/dice/player/`, cut from SpriteCook sheet 2bb095a0 by `tools/player_dice_cut.py`, each face brought to the six's mean light, the ivory cooled a touch (Stage 8d: its yellow, b*, kept at 0.75 and its red, a*, at 0.5, the lightness unchanged; about Lab 82, 1, 22, where 8c's was 82, 2, 29), squared to the die's square); a 4, 5 or 6 at full light, a 1, 2 or 3, which scores nothing (and every die of a failed Hubris: #113, `_die_look`), the same face opaque at 0.6 of its light and half way to gray (`_Face.DIM_LIGHT`, `DIM_GRAY`, a shader; Stage 8d; in Stage 8c it was the face at 45% opacity over the felt, `Kit.OFF`); an unrolled die an empty outline; the die's own box has no fill, so a ring (Purgatory's red, the escape's bone, a borrowed die's orange) is drawn over the face's edge. Until Stage 8 a scoring die was a flat bone square with dark pips and a low one an outline with muted pips. Dice taken or lent this turn wait as dashed slots marked FROM P2 (the fallback NEXT TURN, which no legal move reached, was deleted after Stage 8b; a die with no label logs an error); a die held from another player and not yet rolled waits the same way before the roll (Stage 7e B2); a die bought waits dashed, marked NEW. A borrowed die has an orange outline and a tag (P2 · turns left) along its foot, its face drawn smaller above the tag; the tag is the kit's wood in a thin orange rim with bone words, and Feast's tag (POT +90 on one line, above the die it will give up, at least as wide as the die; until Stage 7e it lay across the die's top and hid its upper pips, audit 3.3) the same in a bone rim (Stage 7c; they were flat orange and bone boxes with dark words). A tag's words sit 2 points inside its rim at top and bottom (`TAG_PAD_Y`; Stage 7e, audit 3.3: they sat on the rim). The words and dashes of a slot (NEW, FROM P2) are warm muted; FROM P2 turns orange while its die flies in and back once it lands (Stage 7e, Ben's card A4; before, they were orange the whole time).
- Choice card (Strike, Deal, Grasp copies): in the band on every table, roomy and tight (on a roomy table the band is the total's pill's place since Stage 11d2b, and the pill hides while the card is up) (Stage 7e, Ben's card C1: on the SE it ran off the screen's right edge; it no longer covers the score or its line, Ben's card C3), its buttons the kit's wood in a thin rim of the chooser's seat color, as wide as what is on it and centered: who chooses (or Copy) then two or three 44 pt buttons. The card has no wood strip of its own behind them (Stage 7e, audit 3.7: its buttons sat on its edge). It is written for the player who chooses, in Ben's words (Stage 7f, card 3, "Clearer second lines"): Strike, Lose 50 with no second line, and Lend a die over for P3's next 2 turns; Cut a Deal, Pay 50 with no second line, and Lend a die over for P1's next turn. The seat named is the one whose turns the die is lent for, the player using the ability, by its tag (Pn, or a typed name's 3 letters). The chooser's name heads the card, else its tag, and a button's width is set by the widest tag (3 letters), so a long name never moves a button (`_table_card`). It fits the band on all four sizes with the longest names (`test_stage7f`); if it ever does not, the game logs an error. While it is up the hint says what happened (Player 1 used Vengeful Strike on Player 2.), not the choice again. Since Stage 12f (Ben's cards "Card holds its buttons (Rec.)", "Big card for these (Rec.)" and "18 pt, band cards, 'Continue' (Rec.)") the band card is a card up (Controls): a label line (Cinzel Bold 13, 16 tall, `BAND_LABEL_H`) over one row of 44-tall tiles, 4 apart (`BAND_GAP`), across the felt 6 in from its inner edge (`BAND_CARD_IN`, `_band_rect`), from the band's top, at most 4 above the dice. Strike's and Cut a Deal's choice: "Player 2 is choosing" in the chooser's seat color over Lose 50 (Pay 50) and Lend a die, with no Cancel (#113, Ben's card "Remove it (Recommended)", 2026-12-25: the attacker can cancel until a player is picked). Grasp's copies: JEALOUS GRASP · COPY over the copies and Cancel. Voracious Bite (the only target card on the band): its name and cost or FREE over a tile for each player it can take from, the whole tile the Pick (Pn · points in their seat color, Cinzel Bold 13, over "Take n", Garamond 16; the tag alone where both do not fit), and Cancel; a player it cannot reach has no tile, the reason stays on their strip. Feast, Superiority, a Grasp copy of Feast or Slow Drip, and Glance before the roll: the ability's name over its gold confirm (the bottom button's words: "Feast: lose the 4, +70", "Roll with Glance", Cinzel Bold 16 stepped down to fit) and Cancel (pewter, Cinzel Bold 13, `_band_cancel_w`). No panel under it, as before. The head beside the buttons (366 of 331 wide) and two rows of 44 (92 of 77) did not fit. Since Stage 12f its tiles sit 8 apart with Cancel last on the row; where they and Cancel are wider than the band (Strike's choice on the SE: 333 of 323 pt) the gaps close to 4 and Cancel keeps 12 pt around its word.

## Controls
- A computer player's turn and answer (#117; Ben's cards "Put it in (Recommended)", "Reason, but quicker (Recommended)", "Show it for both (Recommended)", "Bright too (Recommended)"; `ui/cpu_play.gd`): before a move or a buy (not its Spark) the hint says what it does and why for 1.0 s, only its target's window lit, with no target card and no tags of what a pick brings (Ben's card "Hide them (Recommended)"). A computer hit by a Strike or a Cut a Deal shows the choice card, bright and not tappable, whoever used it: "is choosing" for 0.9 s with both answers at 80%, then "chose" for 0.9 s, that answer's rim lit and the other at 40%. The hint says who used what, then what they chose.
- Hint: the only instruction on screen, Garamond 16, its words 16 from the strip's sides (`HINT_PAD`; 10 until #118, Ben: "New text is really tight against the edges of the badges"). Two lines at most (his card "Message bar only (Recommended)"); a message that would need a third line because of typed names shows the plates' short names instead ("BEN" for Benjamin; his card "Only when needed (Recommended)"; `short_names`); under FREE ATTACKS there is room for one line: "Within 150 points of the leader: Bite is free.", without "points" where that does not fit (#119, his card "Add "points" (Recommended)"; `free_line`); the strip is 52 tall, more on a sideways page drawn under 1:1, where the words are held larger. Upright, a page drawn under 1:1 has a wider strip than its buttons (a small iPad window). Hidden while the target card or the Hubris card covers its place (Stage 10d), and while the Menu or a confirm card is open over it (Stage 7e, audit 3.9: the Menu card cut it in half). After an ability it says what happened until the next tap. While a choice card is up it says what led to it. A long press on a token, or a tap on a dimmed one, puts that token's detail or reason in it.
- Tokens: the Sin's two abilities and Buy a die, in one row, each a third of the column less the gaps. Name and cost only (Cinzel Bold 13 on two lines). An ability that cannot be used now is dimmed (45% opacity), not explained in a row. Tribute (The Vig until Stage 11d1) and Slow Drip say Always on; in round 1, where the abilities sleep, the Sin's two slots are one plate (Stage 11d2; Ben's card "Round 1: B, one plate across both ability slots", mock `build/main_screen/stage11c/mockups/lock_*.png`): as wide as the two slots and their gap (`_awake_plate`), the kit's rimless wood (not a button, as Always on), WRATH AWAKENS in gold label ink over IN ROUND 2 warm muted, Cinzel Bold 13; Buy a die keeps its slot. The hint says "Round 1: roll your dice. Abilities open in round 2." before the roll and "Round 1: buy a die for 50, or end your turn." after it ("Round 1: end your turn." when no die can be bought). Greed keeps its two tokens in round 1, Tribute saying Always on and Cut a Deal Round 2, because Tribute counts from round 1 (a question for Ben in `build/main_screen/handoff_stage_11d2.md`). The mock's plate is a thin muted rim on a dark fill; the built one is the kit's piece for words that are not a button. Until Stage 11d2 each sleeping token said Round 2.
- Card up (Stage 12f; Ben's cards "Card holds its buttons (Rec.)" and "Menu stays live (Rec.)"): while a card is up on the turn screen (the target card, the Hubris card), it sits on its own layer (`card_layer`) over a blocker (`_CardBlock`) that takes every tap on the page but over the Menu, so a tap outside the card does nothing and the windows, the dice, the number and the bottom row take none. The tokens are drawn at 45% and switched off (`CARD_UNDER_DIM`), Cancel is not among them, and the bottom button's place is empty: the card holds its own buttons (Cancel, Pick, Roll with Hubris) under the same keys as before. Wrath's strip button, armed out of turn, is drawn off under the target card.
- Armed: the armed token is the gold pill and says Armed in gold; Feast and Superiority (and a Grasp copy of Feast or Slow Drip) are confirmed on their band card since Stage 12f (before it, on the bottom button); with no card up, Cancel, pewter, takes the third place (Buy a die's). The gold frame is only on the bottom button.
- Bottom button: the turn's action (Roll, Roll to escape, Score the roll, End turn, Roll with Hubris, Roll with Glance). While an armed ability waits for a tap on a window, a choice or a confirm, it is not shown; its space is kept.
- Spark of Rage on another's turn is a pewter button in Wrath's strip; armed, it says Cancel. Since Stage 10d (Ben's card "All of it (Rec.)"), when the turn player's roll of this turn is its one target, the button names the die ("Spark P1's 6", Cinzel Bold 13, on two lines where one does not fit) with a pulsing ember glow round it, and a tap Sparks that die at once; the die is ringed in the ember color (`SPARK_EMBER`), Wrath's window has an ember glow with a few rising embers (`_SparkGlow`, held while motion is held), and the hint says "Wrath may Spark your 6 before you end your turn." With another player's roll open to it too, it arms and a player is picked as before, so no target is hidden (`spark_named`).
- The target card (Stage 10d, Ben's card "Target card from the button (Rec.)"): (since Stage 11d2b it starts at the band, the total's pill's place on a roomy table, and the pill is hidden while it is up: started under the pill it was too short for its rows at 4 players) while an ability that picks a player is armed on the turn screen, the kit's pewter panel covers the felt from the band's top down over the hint's place to above the tokens (since Stage 10d2, Ben's card "Start under the score (Rec.)": the big number and the total's pill stay in view above it; since Stage 11d2 the pill is off meanwhile, as under a choice card). Where the heavy frame leaves its rows no room (the iPhone at 3 and 4 players, the iPhone Max at 4), it is the kit's slim strip edge instead (inset wood in a 2.5 pt warm muted rim, the words 12 in from the sides and 10 from the top and foot; Ben's card "Slim rim at 4 players (Rec.)"): the ability's name in gold leaf at 20 and its cost (or FREE) in gold Cinzel Bold 13, beside the name where both fit beside Cancel, else under it with 4 pt between their ink (0.38.0e step 8, Ben's card "Build 4 pt (Recommended)", 2026-12-19; `_under_gap`), what it does in a Garamond 16 sentence, then a row per other player: their window (34 wide, where the row's words leave room), Pn · points in their seat color (Cinzel Bold 16), what picking them does or why not (Garamond 16: Lose 50 or lend a die, Superiority: you lose 20 too, Reroll 6, No roll yet) and PICK (pewter, 44; off at 45% with a reason, lit "Picked" once picked). Since Stage 12f (Ben's card "In the header (Rec.)") Cancel (pewter, 84 x 44, `CARD_CANCEL_W`) sits in the header beside the title, which takes the rest of the width and may wrap, and the windows no longer take the tap (the card's blocker is over them). Rows are 52 tall; where the card is short they are 44, then the sentence goes, then (the SE) they sit 4 apart, and if they still do not fit the game logs an error. The windows still take the tap. The rows' words are the windows' badges', so nothing is decided on the card (`_target_card`, `_target_row_words`). Where the sentence has no room, the rows say what the ability does (#113): Aura's "One die rolls twice, keeps the lower", with "YOU GAIN 10" after FREE or the cost (#115, Ben's card "Add it under the title (Recommended)", 2026-12-25), and Spark's "Rerolls their 6; 1 to 3 costs 70", the die's points and the penalty, at most what the player has (#115, his card "Show the full loss (Recommended)"; `_spark_cost`). Spark has no sentence on any screen since #116 (his card "Same lines as iPhone (Recommended)"); where its row does not fit one line (the folded Duo held sideways) it breaks after the semicolon.
- The Hubris card (Stage 10d, Ben's card "Marks + words (Rec.)"): while Hubris is armed before the roll, the same panel from the line under the score down over the hint's place: HUBRIS in gold leaf, "Beat 90 (Player 4's last roll) with your 3 dice.", ten marks drawn in a row (gold filled for the chance to win, in tenths, the rest outlined in warm muted), then "About 4 in 10: the roll scores 80 more." and "About 6 in 10: it scores 0." (Garamond 16; "Under 1 in 10" and "Over 9 in 10" at the ends, so the two lines always add up to the marks; `odds_words`). Since Stage 12f (Ben's cards "Card holds its buttons (Rec.)" and "18 pt, band cards, 'Continue' (Rec.)"): from the table's top to the hint's foot upright (#109; never higher, so the tags under the players stay whole: #111), from the band's top where the players sit round the table, in the right column on the other sideways screens (`_hubris_place`), padding 18 top and bottom (`HUBRIS_PAD_Y`; the kit's 30 at the sides), its lines 24 apart from letters to letters (#109, below): HUBRIS, BEAT n (Cinzel Bold 40, warm bone), "With your 3 dice." or "(Player 4's last roll) with your 3 dice." (the seat's tag where the name would wrap), the ten marks 16 tall, the two outcomes, then Cancel (pewter) and Roll with Hubris (the gold frame, Cinzel Bold 16 stepped down to fit), 44 tall, 30 in from the panel's sides (`HUBRIS_BTN_IN`). The number to beat is no longer bold in the sentence: it is BEAT n.
- The number and the total's pill take a tap (Stage 10d; since Stage 11d2 the pill is the cue): while nothing is armed and the band holds no card, one tap area over the number and the pill (44 or more each way, `ledger_open`) opens the ledger card (Phase B). Otherwise the pill takes the kit's off look (`Kit.OFF`) and no tap.
- A window takes a tap: a target while an ability is armed; with nothing armed on the turn screen the seat card (Phase B, Stage 10d); else the Sin's card.
- Gold has one job as metal and one as ink (Stage 7c; Ben, 2026-12-06: "Gold for labels only (Rec.)"). Gold metal (the frame with fleur ends and the shine, and the armed token's pill) is only on the one control to press now and the armed token; the frame's and the armed token's own words are gold. Gold ink names things and is never pressed: a heading in gold leaf, the round line, a section label, an ability's name on a card. Every other button and token (pewter, red) has bone words, as do the plates' scores and POT. The score is warm bone. What changed from the rule as Ben approved it before ("gold, ink or metal, is only on the one thing to press and the armed token"): gold words no longer mark the thing to press by themselves; the gold frame, its fleur ends and the shine do.

## Motion
- From one page of a match to the next the old page melts into the new one in 0.25 s (`PAGE_MELT_S`), never dark, into and out of a computer's turn too (Ben's card "Use the cross-fade (Recommended)", 2027-01-01). No tap lands and nothing plays until it is done. The line below is for every other page change.
- A page change (#92, Ben's cards of 2026-12-24 "Keep it (Recommended)", after "Candlelight dims (Recommended)"; `ui/table/page_change.gd`): from the main menu, setup, a pass page, a turn or the win page to another, the old page dims to near black over 0.2 s (`PAGE_DARK_S`) and the new one lights up over 0.2 s (`PAGE_LIGHT_S`). The match, the save and the view change at the tap. No tap lands while it gets dark, and the new page's opening waits for the light; this replaces "nothing is locked" below for those 0.2 s, and the main menu's 0.3 s fade from black after a match. Into and out of a computer player's turn: the old 0.22 s fade ("Keep today's fade (Recommended)"). A turned screen ends it at once.
- A match's opening and end (#156, Ben's card of 2026-12-30 "Build it (Recommended)"; `ui/table/match_show.gd`, started by `page_change.gd`) have their own page change. From setup to the match: the page goes dark, the chosen Sins' windows light up large one after another, and each shrinks into its seat at the top of the table; then the table lights up (2.5 s in all), or on a shared phone the pass page (3.0 s). From the match to the win page: the winner's window rises to its place on the win page (2.4 s; Ben, 2026-12-30: "a little fast", then "Half slower"). A tap in the first 0.25 s does nothing ("Ignore them (Recommended)"); a later one ends the scene and does nothing else. Reduce Motion, Continue, Restart, a Rematch, and a draw keep the plain page change. A turned screen ends the scene.
- A closing card (#92, "Fade, no overlap (Recommended)"): the Menu, How to play, a question, a Sin card, the log, the Sin pick and the test notes close at once for the game, and a picture of them fades out over 0.18 s (`ANIM_CARD`, as they fade in). When one card gives way to another the old one goes at once. It takes no taps.
- The throw from the main menu (#92, "Keep it (Recommended)", after "Dice fly past you (Recommended)"; `ui/room.gd`): from his release (0.69 s, as before) the dice fly past the camera in 0.7 s (`PUSH_S`, 0.4 before), to 16 times (`THROW_SCALE`, 2.2 before), a warm light trailing behind them while the room goes dark; the page lights up from that dark.
- The win page's celebration (#92, "Keep it (Recommended)", after "Longer celebration (Recommended)"): the winner's window lights up and glows for 2 s (`WIN_LIT_S`) with embers rising, after the burst below; then the scores come in, and a faint glow stays. Rematch works from the first light. Once a match's end; a redraw shows it finished. Reduce Motion: no embers. It replaces the 0.3 s lighting named below.
- A touch (Stage 10b4, quick win 2): every button and window on the table's pages (not the main menu, which has its own) answers the touch down with the main menu's press scale (`Room.PRESS_SCALE`, 0.97, over 0.06 s, `TOUCH_S`) and a haptic tick (`PRESS_BUZZ_MS`); with Reduce Motion on it fades to 0.75 of its alpha instead (`TOUCH_FADE`); while still or headless only the tick. Wired once per button as the page is built (`_touch_all`).
- Armed (Stage 10b4, quick win 9; changed in Stage 10c, Ben's card "Dim targets only (Rec.)"): while an ability with targets is armed, only the windows that cannot be targeted are drawn dim: a window refused with a reason at 40% as before, and one with no part in the ability at 0.5 of its light (`ARMED_DIM`). The felt (with the score and the total's pill on it), the targets and the window of the player using the ability stay lit. In Stage 10b4 the felt and the user's own window dimmed too.
- The Master's tithe (Stage 10b4 to 11c: his carved die on the felt, "TITHE AT 500" in red, the count held at the line, the Master rising behind the die) was removed in Stage 11d1 with the tithe itself (Ben's card "70%, drop the tithe (Rec.)"): a roll falls into Purgatory when 70% of its dice show 1 to 3, and nothing of the tithe is drawn on the felt.
- A roll since #86 (Ben's cards of 2026-12-23 "Thrown onto the table (Recommended)", "Fly into THIS TURN (Recommended)", "Reroll thrown, swap not (Recommended)"; it replaces "Cast in a flare (Rec.)" in the next line for the turn player's rolled dice; the rest of that line stands): each die is thrown in from the table's near edge, tumbling, drawn by `_Throw` on the open felt only (inside the rim, clear of the score bar); it lands `THROW_PART` (0.6) into its 0.40 s, squashes, hops once (`THROW_HOP`) and rests exactly. No flare on a rolled die. A die rerolled by Spark of Rage is thrown too; one swapped or copied by Whisper of Desire, or by a Grasp of it, changes in place in its flare (`dice_swapped`, set by the ability used). Each scoring die's number (the pops' look at `POINT_SCALE` 0.8) flies into THIS TURN over `POINT_FLY_S` (0.3 s) with the pops' trail, and THIS TURN counts it as it lands with a small jump; the punch runs with the closing fade, so the roll takes as long as before. A paid Whisper's −50 comes `COST_READ_S` (0.12 s) after the last number. Reduce Motion: as before, no throw and no flight. Tests: `tests/table_throw_test.gd`.
- A roll (Stage 8, and Stage 8f: Ben, "These need to look like the master is doing the moving of the dice or teleporting them tbh"; card "Cast in a flare (Rec.)"): each die is cast where it lies, one after another (0.10 s apart, `ANIM_DIE_STEP`), as if thrown there unseen: a small ember flare (`_Ember`, below) and its painted face forming in it, a touch larger (1.05) and tilted 5°, coming to its size as it meets the felt in the first 42% of 0.40 s (`ANIM_DIE`, `DIE_FORM_PART`), then a small squash (1.045 x 0.95) and a settle that comes back past square by 0.15 of the squash (`DIE_REBOUND`, its own value since 8f, card "Settle: Add it, keep it small (Rec.)": under 1% of the die, where Stage 8's curve fixed about a third, 3%) and rests exactly. No drop from above: the face never leaves its place, and its shadow forms under it. The die's box never moves or scales (the row is a container and would set it back, which is why the old pop-in never showed); the face is drawn changed inside it (`_Face.pose`). The roll's sound plays once as the first die starts; each die meeting the felt has its sound and a short haptic. The score, its line, the tokens and the bottom button show the result only once the last die has formed and settled (three dice: 2 x 0.10 + 0.40 = 0.60 s; five: 0.80 s), and until then they take no taps (a second tap on Roll lands on nothing). Then the big +N counts up from +0 in steps of 10 over 0.45 s, a tick sound at most every 0.045 s, and a haptic when it reaches the number; the total's pill, which already says the total, shows only then (Stage 8e, Ben's card "Line after count"; with Reduce Motion on, and while still, it shows with the score). The roller's plate keeps its old total, and the leader's crown and FINAL ROUND stay as they were, until the same moment; then the total counts up. A page built again before then (a Sin window tapped and its card closed) keeps the same deadline. Rivals' rows are cast the same way, without the sounds.
- A die that moves (Stage 8f, card "Smoke and embers (Rec.)"): Feast's die (to the pot until Stage 11d1; since then it leaves the game: it burns away where it was and forms nowhere), a die bought out of the pot, a die lent or taken (Strike, Cut a Deal, Charm, Grasp's copies of them), to or from a rival's row. It no longer flies: where it was, it burns away in 0.32 s (`BURN_S`), its face warming toward the candlelight and fading under a wisp of smoke and a few rising embers; 0.18 s after that starts (`REFORM_AT`) it forms where it went in an ember flare, as a cast die does, and settles into its place (the pot's dish, a dashed slot), 0.35 s after the move began (`move_lands_at`). Nothing crosses the screen between. A seat's place is in its dice row (the place after its last die, or a die's place at the row's middle when it shows none), not its window, which is a button. The place after the last die is used when it is on the screen and 3 pt clear of every other seat's dice, even past the row's own width (Stage 8i, Ben's card "Burn beside the row (Rec.)"); where it is not (every full row at 4 players: 14 pt between rows, 19 pt to the screen's edge, a die needs 27), it is the last die, as before (open for Ben). The slot it forms in is orange until then and bumps as it forms; the pot's number changes then. Each move has its sound and haptic as the die forms. A die lent by a Strike or a Cut a Deal has no value until a roll gives it one: it burns away and forms as a plain ivory die with no pips (Stage 8h, Ben's card "Blank die (Rec.)"; `TableScreen.BLANK_DIE`, the painted 1 with its pip painted over by the painted 2's blank middle, `tools/blank_die.py`). A die bought out of the pot is blank too, in the dish and in its slot (Stage 8i, Ben's card "Bought die blank (Rec.)"); a die lent by Charm is blank too (it is lent as a Cut a Deal die; Entangling Allure, whose taken die kept its face, was removed in Stage 11d1).
- Feast: the die given up burns away in its own place, which stays open until it is half burned, showing the die's face until the burn starts (so it does not blink out for a frame); then the row closes over 0.36 s (`POT_GAP_CLOSE`), easing in and out as the settle does (Stage 8f, card "Flights follow, count stays (Rec.)"; Stage 8e, card "Close Feast's gap"). While it closes, the row's spacing is its own children, so the open place and the gap beside it shrink to nothing together and the dice end exactly where the closed row puts them. The die forms in the pot's dish, which squashes and lights as it does, and the number changes then. A die bought out of the pot burns away over the dish, which dips, and forms in its slot. In the dish a die is half the dish's width (`POT_DIE`), inside its round rim, drawn under "POT n" (the effect is the dish's child, under its number), at 0.4 of its light (`POT_DIE_LIGHT`) and with no flare or embers there (`POT_FLARE_LIGHT` 0; its smoke stays), so the number reads on its own: 5.1 : 1 in its worst frame, measured by `tools/pot_contrast.py` (Stage 8h, Ben's card "Smaller, number on top (Rec.)"; Stage 8i, "Dim the die under it (Rec.)": with a flare at 0.2 the worst frame was 3.9 : 1, and Stage 8h's dark ring round the number is gone). The dish's squash is drawn (`_Bowl.squash`), not its node's scale, so the number and the die in it keep their size and place.
- Soft light (#86, Ben's card "Soft and painterly (Recommended)"): the flares, the smoke, the embers and the moments' glows are drawn with one soft light, one smoke wisp and one ember made in code (`ui/soft_light.gd`), with no hard rings; sizes, timings and strengths as in the next line.
- The embers (`_Ember`, Stage 8f; stronger since Stage 8h, Ben's card "Stronger": Stage 8f's values in brackets): drawn in code, no pictures: the flare is a soft glow 1.6 dice across (`FLARE_SIZE`; 1.3) in the candlelight's color (`BOARD_POOL_COL`) with a core of the kit's pale gold leaf (`Kit.GILT_TOP`), its middle up to 0.75 (`FLARE_GLOW`; 0.5), brightest at 0.35 of its time and gone by 0.9; 16 embers (`EMBER_COUNT`; 9), 0.05 of a die across (`EMBER_SIZE`; 0.04), in pale gold, gold and candlelight burst out up to 0.55 of a die (`EMBER_SPREAD`; 0.45) or, in a burn, rise from the face; a burn's smoke is 7 puffs (`SMOKE_PUFFS`; 4) of the kit's warm muted at a quarter opacity at most, rising 0.7 of a die (`SMOKE_RISE`; 0.55). The glow and embers are added light (a `CanvasItemMaterial` in add mode), the smoke and face paint. On the effects layer, over the board and under the controls (in the pot's dish, under its number). Each effect is drawn only inside its own rect (`_ember_box`): the die's square grown by how far the effect reaches, cut back from the score, the total's pill, the hint and every button on the page (not the pot's number: it fills the dish, where a die forms in or burns away from the pot, so a die there covers it while it forms). An effect never moves.
- Points count up or down on the plates once the page is on screen.
- The pops (0.38.0d; Ben's cards, 2026-12-14: "Cut it; show pops (Rec.)", "As mocked (Recommended)", "One after other (Recommended)", "Matching pop (Recommended)"; mockups `build/main_screen/build038c/pops/`): the breakdown line 0.38.0c put under the score bar is gone; the hint and the ledger card (› on TOTAL) stay, and the ledger card keeps the full list, each row with its sentence (a free ability's row says Free). Each change to the turn player's points after the roll pops where it happened (`_turn_step`'s parts, `step_parts`): on a die (the roll's own pops, 12b; Feast's +N where its die burns away), on a seat (anything to or from another player: Bite, Strike, Cut a Deal, Charm, Superiority, another player's Spark), or on the token paid with (Buy a die, a paid ability's cost). Gains in bone, losses in danger red. The look (part 5, Ben's card "A: outlined, no backing (Recommended)", mockup `build/main_screen/build038d/pop_look/pop_style_A.png`; it replaces part 2's dark smoke puff and its cover over a token's words): the number alone at `POP_TEXT_PT` (28), set in THIS TURN's own face so it matches the number it lands in (part 6, chat's correction of part 5: Cinzel Bold, its own digits and sign, `pop_font` is `cinzel_bold`; `_pop_label`; part 5 had the mockup's Digits-Title digits), a thick outline round every glyph, `POP_OUTLINE_PT` (2.7) a side in `POP_OUTLINE_COL` (16, 9, 7), and a soft shadow under it: the outline's shape grown by `POP_SHADOW_GROW_PT` (0.3), dropped `POP_SHADOW_DROP_PT` (2) and blurred over `POP_SHADOW_BLUR_PT` (2) either side of its edge (six faint outline-only labels behind it), black at `POP_SHADOW_ALPHA` (0.85) where whole. Nothing is drawn behind the number. On the token paid with, the token's words dim to `POP_TOKEN_DIM` (0.33) while the number holds there: down with its fade-in over `POP_TOKEN_DIM_S` (150 ms, easing out), back up over its flight (150 ms, easing in); the token's frame, wood and state do not change (part 6, Ben's card "Dim the words (Recommended)"). Reduce Motion: they dim at once and come back when the pop has faded; a tap that lands the pops, or a redraw mid-pop, brings them back at once; still or headless, nothing. The same look for every pop: at its source, on a dice row, above a plate, on a token, in flight. Measured on the drawn pixels (`tools/pop_strips.gd measure=1`, then `tools/pop_contrast.py`): the fill against its own outline, at least 4.5 : 1 on every whole pop on the four phones (part 6: the outline's edge against the art is not a measure: a near-black edge on dark felt can never pass it, and it says nothing about reading the number), the outline's drawn width, how far the drawn number's middle is from its source's (part 6; the fill's pixels inside the label's box, part 7), and each matching pop's drawn reach, shadow included, against its plate's rim (part 7, OVER RIM). Every pop starts centered on its source, across and up and down, by the box of its whole number's ink, sign included (`_pop_place`, `_ink_rect`; part 6, Ben, 2026-12-15: "its also not centered"): on a seat's dice row the middle of its dice as drawn, on a token the token's middle, Feast's +N on its die, and a seat's matching pop over its plate's middle across. Each pops in at its source with the reveal's pop (`POP_SCALE` 1.18 over `POP_S`), holds there to `POP_HOLD_S` (0.3 s from its start), then flies into THIS TURN over `POP_FLIGHT_S` (0.3 s, easing in, shrinking to 0.75) leaving `POP_TRAIL_N` embers (7) in the flare's gold and candlelight, each fading over `POP_TRAIL_S` (0.25 s); as it lands THIS TURN counts by it (steps of 10, a tick each, red while a loss counts) and punches (`PUNCH_SCALE` 1.15 over `PUNCH_S` 0.2 s, 12b's). Several play one after another in the order they happened, the next starting as one lands; both show even when they net to zero (Bite +20, then Superiority −20). The seat a change came from or went to has its matching pop above its plate as its total counts (part 3, Ben's card "Above plate, one at a time (Recommended)": over the plate's middle, its drawing's whole reach (its ink, outline and shadow, `_pop_reach`, at the punch's largest) ending at the plate's top edge so the plate's name and counting score are never under it (part 7: the top edge is the seat panel's drawn pewter rim, `seat_panel`, `SEAT_PAD` above the name-and-score line; until then it was that line's top, and the shadow reached up to 4 px over the rim), rising over the window; in part 2 it sat on the plate, and before that over the window's info mark, Stage 11e (the mark is gone since part 8); the hit's moment: a loss in red as before; a gain for them, Tribute, in bone with a gold glow, counting up), starting as the pop from that seat starts. A pop on a seat's dice row never covers that seat's name and score (part 4, Ben's card "Same rule (Recommended)"): its whole reach at the swell's largest stays under the ink of that seat's name and score (part 6: the words themselves, not the plate's band); where a pop centered on the row would not, it is set only as far lower as it must be (`_pop_top`; on the four phones at 2, 3 and 4 players none has to be). One pop at a time on a seat: a later pop from the same seat (c36: Superiority's −20 after P4's own −20) waits until every earlier one there is gone (`seat_free` in `_pops_prepare`); the turn's order stays as it happened. Nothing waits on a pop: every button takes its tap from the first frame, and a tap anywhere lands every waiting pop at once (`pops_land`) and still does what it touched. A pop is a moment (`_moment`): a redraw during it drops the old page at once, and a change pops once (`pop_seen`), so a redraw, a saved and resumed match, or the Menu opened and closed shows the numbers already landed. A CPU's pops run at its moments' speed, and its next move waits for them (`moment_busy`). Reduce Motion: each pop fades in and out at its source with no flight or punch, and THIS TURN takes its amount as it fades. Still and headless: no pop, the numbers whole at once. Starting values for Ben to judge on the phone: `POP_HOLD_S`, `POP_FLIGHT_S`, `POP_TEXT_PT`, the outline, the shadow, the trail and `POP_TOKEN_DIM` (group Motion, subgroup Pops).
- The turn start (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the storyboard `build/main_screen/stage10c/mockups/storyboard_turnstart_iphone.png`): after "I'm Player n", over 0.6 s (`TURN_START_S`): the player's window rises 8 points into its place (`TURN_LIFT_PT`) and lights from 0.45 of its light (0 to 0.3 s, easing out); the tokens and the bottom button fade in (0 to 0.15 s); then the score, the total's row and the hint fade in (0.45 to 0.6 s). Until Stage 11d2 their name also came up large in the middle of the felt and settled into the name line; with the name line gone, that part is gone (a question for Ben in `build/main_screen/handoff_stage_11d2.md`). Nothing is locked: every button takes its tap from the first frame. It plays once a turn (a redraw does not play it again). Reduce Motion: the fades alone. Still and headless: nothing.
- An escape since #86 (Ben's card "Points before FREE (Recommended)"; it replaces Stage 11e's order, FREE first with the big number hidden): he sinks at the release and THIS TURN comes back with it; the first point leaves its die once he has gone; FREE comes in when the points are counted, under THIS TURN, and crossing 1000 waits for it as before. A roll that scores nothing has FREE at the release as before.
- The match page's spacing is locked to build 0.44.0's (Ben's card "0.44.0, locked (Recommended)", 2026-12-31): `tests/spacing_lock_test.gd` fails if a piece moves on any screen. A lit Sin's window near the top border keeps its place and its glow is drawn thinner (`_Arch.glow_out`).
- The awakening since 2026-12-23 (Ben's cards "Big window first (Recommended)", "Looks right (Recommended)", "Larger, 1.5 times (Recommended)"): the Sin's window grows out of its place to the middle of the table over 0.3 s (`AWAKEN_BIG_IN`), as tall as the table leaves over the name inside its gold frame (Ben's card "Name under it", 2026-12-31, in place of the 1.5 times: about its own size on a short table, 0.79 to 1.07 times), its place empty meanwhile; the name rises in under it from 0.2 s; the empty dice slots fade out as it comes. From 1.25 s (`AWAKEN_BIG_OUT_AT`) window, name and wash go, the window back into its place by 1.55 s; then the tokens forge (`AWAKEN_FORGE_AT`), POT and the slots are out by 2.35 s and the card comes at 2.4 s (`AWAKEN_CARD_AT`). Reduce Motion: the large window fades in and out in the middle, and nothing travels.
- Room round text (#108, Ben's cards, 2026-12-24: "Every screen (Recommended)", "About 12 points (Recommended)"; wider since #109, Ben: "24 looks the best in terms of text spacing"), from the drawn letters. The awakening's name: 24 under its window's lit rim ("24 where it fits (Recommended)"; `TEXT_ROOM_WIDE`), 12 on the folded Duo either way and the sideways iPhones (`TEXT_ROOM`, `_awaken_room`), where the window would rise over the Spark button. A band card's title: 12 to 13 over its buttons (`BAND_GAP`; the height is the table's own spare, the windows keep theirs), 24 on the unfolded Duo and iPads sideways ("24 sideways only (Recommended)"; `BAND_GAP_WIDE`). The Hubris card: 24 between all its lines (`HUBRIS_ROOM`), 21 on the unfolded Duo sideways ("21 points here"), 12 on the folded Duo upright ("12 points (Recommended)", #111, after "Tighter card": "The tags stay visible"; 17 before), and in whole points what fits where its place is too low (18 on the folded Duo sideways; `_hubris_gap`), the same at every chance to win. An outcome too long for one line breaks after its colon ("Break after the colon (Recommended)"). A tight table shows no band title. `tests/text_room_test.gd` and `tests/table_moment_sizes_test.gd` measure it at every test device.
- A moment's words (the awakening's name, FINAL ROUND, FREE and their lines) are in layout points on every device (`_moment_title`, `_moment_line`; Ben's cards, 2026-12-23: "Correct them (Recommended)", "Layout size (Recommended)"): before, sideways and on the iPad they were sized by the screen's width. `tests/table_moment_sizes_test.gd` checks them at every test device. FINAL ROUND's words end 6 points over the dice or more (`WORDS_OVER_DICE`, `_lift_off_dice`; cards "Same words, higher (Recommended)", "Raise it too (Recommended)"): where the line's last row would come closer, the title, line, band and embers all go up; at crossing 1000 a line that needs two rows breaks after its first sentence (`_row_a_sentence`); a last turn's line that would take three rows (a tie with a wide name) is 16 points, not 20.
- Purgatory across the whole screen since #119 (Ben's cards "Full screen, End turn on top (Recommended)", 2026-12-25, and "Start it (Recommended)", 2026-12-26; it replaces the Master's size and his smoke in the lines around this one, not his timing). On a fall and on a failed escape he, his veil, PURGATORY and End turn are on a layer of their own (`purg_layer`: over the board and the controls, under every card; tree order, no z_index). Back to front: a dark veil over the whole screen (`PURG_VEIL` 0.72), smoke as wide as the screen, him, a thinner low bank of smoke, PURGATORY on a dark band (`PURG_BAND_PT` 68), End turn. The veil and the band come and go with his rise. He is 0.82 of the screen's height upright with his foot at its bottom, 1.06 sideways with his foot at 0.95 (`PURG_FULL_UP`, `PURG_FULL_SIDE`), in the middle, higher where PURGATORY would cross his teeth (`_full_rect`); upright his arms run past the sides. End turn keeps its place and size. PURGATORY (card "Larger (Recommended)", 2026-12-26) is larger while he is up and in the middle of the screen, on its own line of the board: `PURG_BIG_SHARE` 0.66 of the screen's width, letters of `PURG_BIG_PT` 72 at most, never smaller than on the table (an upright iPhone: the same); it goes back to its size and place on the table as he sinks (`_purg_at`, by his rise; Reduce Motion: it fades out there and in here). The hood and roses turn with the skull when he laughs, here and at crossing 1000 (card "Hood moves too (Recommended)"; `_MasterRise.hood_share`: all of the turn on the hood, none on the bow, the violin and the shoulders). While he watches the escape roll he stands on the felt as before; when it fails he grows to the whole screen over `PURG_GROW_S` 0.45 as his laugh starts (Reduce Motion: he fades out small and in large, no smoke). On an escape he stays on the felt and only his smoke crosses the screen. The smoke may cross the big number as he leaves (cards "Whole screen (Recommended)" and "Smoke, as in the clip (Recommended)", 2026-12-26; crossing 1000 stays without smoke): its last trace is off the number 0.38 s after that is back on a fall, 0.13 s on an escape, and it is gone before FREE (tests/table_moment_sizes_test.gd, `HAZE_S`). On a computer player's turn End turn is dimmed and stays under him. Test: tests/purgatory_full_test.gd.
- Purgatory since 2026-12-23 (Ben's cards "Smoke behind him (Recommended)", "Hint waits (Recommended)", "Looks right (Recommended)" for both): the Master's smoke is his own (`Moments.Smoke`, `MASTER_SMOKE_S` 1.2), soft wisps along his foot as he comes and as he goes, drawn behind him and under the big number; the embers stay. The hint's words wait until he is fully up, its bar staying in place. It replaces the smoke in the next line.
- Purgatory: each low die turns into the Master's carved die (the home menu's bone-and-gold dice, `assets/art/runtime/dice/1-6.png`, with a dim red edge, `PURG_EDGE`, no glow; Ben's card "His carved dice (Rec.)") one after another (`CARVE_S` 0.12 each, `ANIM_PURG_STEP` 0.15 apart) in a small ember flare, then the window darkens and takes his look (the Master in the glass, `_Held`, 0.4 s; card "A: Master in glass (Rec.)") while he comes up out of the felt's darkness where he stands (`MASTER_RISE_S` 0.78, from `MASTER_ENTER_SCALE` 0.94 of his size: a small drift toward the viewer, with a breath of Stage 8f's smoke and embers at his foot; nothing slides in or out of frame; cards "Out of the dark (Rec.)"), then PURGATORY fades in on the band over him, with the hit's sound and a haptic, and the table (felt and rim) shakes for 0.32 s, 5 points at most, dying away. 0.3 s later he laughs once, slowly (card "Slow and small (Rec.)"; `MASTER_LAUGH_S` 1.43): his head tilts back 6 degrees with the jaw opening a little (4 degrees, 5 px of the cut), his shoulders heave 2.5 points, and his eye sockets glow ember red, the mean color of Wrath's painted eyes (`MASTER_EYE_COL`, at `MASTER_EYE_GLOW` 1.0; Ben's card after 8b "Ember red (Rec.)"; it was the embers' candle color at 0.85), then all of it eases back; no shake, no repeat. After `MASTER_HOLD_S` (0.455) he recedes into the dark where he is (`MASTER_SINK_S` 0.65, to `MASTER_EXIT_SCALE` 0.95 of his size), leaving a wisp of smoke (card "Recede into the dark (Rec.)"). His light is `MASTER_LIGHT` 1.0 (card after 8b "1.0 (Rec.)"; 0.85 after "A bit brighter (Rec.)", 0.72 in 6b's storyboard): his brightest 5% (luminance 0.32 at 1.0) stays under PURGATORY's ink (0.35) and the dice (0.51). The held window and the carved dice show on every turn while the player is held (a rival row's low dice too). On the held player's next turn he comes up and watches before the roll; an escape roll with no 1, 2 or 3: he laughs at the last die's landing and recedes; a 1, 2 or 3 frees them: the freeing dice land carved, he starts at the first one's landing (a squash and a red flash, dice poker's `_flinch()`), then recedes, the window loses his look and the freeing dice turn back to the player's in small flares. The laugh's and the start's sounds (`bust.wav`; `skull.wav` with `snuff.wav`) are placeholders behind `SOUND_ON`; the release is silent. Each moment plays once a turn; a redraw after it shows the table without him. Nothing else on the screen moves. His values are exported (Motion, subgroup Master). Since Stage 9 (Ben's card after 8b, "About 1.3x (Rec.)") his four timings, the rise, the laugh, the hold and the recede, are 1.3 times Stage 8b's (0.4, 1.1, 0.35, 0.5 s); the 0.3 s from PURGATORY to the laugh is not an export and is unchanged, and the header's fade follows him (it is 1 minus his presence). Stage 12c shortened the laugh, the hold and the recede. Since 2026-12-23 his rise (0.78 s), laugh (1.35 s) and start (0.12 s, then 0.6 s) are 1.5 times what they were, and he recedes over 1 s (Ben: "the fade should be 1s and everything else at 1.5s"; card "As in the 1.5 clip (Recommended)").
- Danse Macabre's moments (Ben's cards, 2026-12-26 to 2026-12-30). **It starts, at 700**, on anyone's turn, once a match: the Master rises with gold eyes and laughs for 0.75 s (`CROSS_LAUGH_S`) with nothing over him and leaves (`_cross_start`); DANSE MACABRE and "Player 1 has 720" stand large and the title flies into the red bar; then the room dies (`ui/table/dying_room.gd`), and the message bar says what changes. **Each other person's first turn in it**: the pass page and the page in the living room, the card, Continue, then the room dies in front of them (`_room_lives`, `room_seen`); not for a computer player, nor for the only person at the table. **Reaching 1000** with nobody else on it, about 2 s: PLAYER 1 over REACHES 1000, then the red bar's BEAT n and the message bar's words (`_reach_start`, `ui/table/overtake.gd`). From under 700 past 1000 in one roll, only the first plays. **A new leader**: PLAYER 2 TAKES THE LEAD when they pass the leader on points (with REACHES 1000 for its second line when that roll does both); a leader who goes to Purgatory, comes out leading, or pays for something and drops behind changes with a plain fade of half a second. The crown always goes with the roses. **Later turns** with somebody on 1000 open with DANSE MACABRE and the score to beat. The practice's last lesson opens with the first moment. Reduce Motion: no laugh, and fades only. The hint after a moment is centered in its box, also after a FREE ATTACKS head (`_free_head_off`; card "Center it (Recommended)"). Tests: `tests/danse_moments_test.gd`, `danse_test.gd`, `danse_turns_test.gd`, `overtake_test.gd`.
- Sounds are dice poker's files, as placeholders (the release list in `docs/standing-requirements.md`): the roll, a die meeting the felt, the tick and the hit. They are off behind one exported switch (`SOUND_ON`, false; Stage 8e, Ben: "The TestFlight build is silent and keeps its haptics"), which since Stage 8f (card "Keep home sounds") switches only these dice sounds (`_dice_fx`): the home screen and the room keep the sounds 0.33.0 had. Haptics as the home screen's Play: a die 8 ms, the score reached 14 ms, the hit 40 ms (phones only).
- Every motion number is an exported value of the table screen (`@export_group("Motion")`: Roll, Score, Embers, Pot, Bust, Sound), so it can be tuned in the inspector.
- A card put up (the Menu, a confirm, a Sin's card, the log, Test notes, the rules, the Sin pick) fades in and rises 36 px; a new page fades in. The card rises as one piece (its position): its size never changes on the way (Stage 10a: tweening its two edges apart rebuilt the room the Sin pick then had inside it on every frame, about 2 s on opening the Sin pick).
- Notice (Stage 10d, Ben's Motion card "As proposed (Rec.)"): the seat card, the ledger card, the target card and the Hubris card fade in over 0.22 s (`NOTICE_IN`) while their panel rises 24 points into place (`NOTICE_RISE_PT`), easing out; they close with a 0.14 s fade (`NOTICE_OUT`), their buttons off while it fades. A target or Hubris card that goes because the ability was cancelled or fired fades where it was. With Reduce Motion on, the fades stay and nothing rises; still and headless they show and go at once.
- Quiet (Stage 10d2, Ben's Motion card "As proposed (Rec.)", after 10c): a redraw of the same page or card (the same view in the same turn, or the same card filled again: a How to play page, the Menu's switch, the log) crossfades over 0.16 s (`QUIET_S`), linear, with no movement: the page as it was is kept over the new one and fades out, so what changed goes from its old look to its new and what did not reads the same. The old page is a `CanvasGroup` faded by its self_modulate (`ghost_root`, a card's `card_ghost`): it is drawn whole and laid over at one alpha, because the felt and the candlelight are shaders that write their own alpha and, faded part by part, hid the new page. It takes no taps: every tap lands on the new page at once. A redraw inside the fade replaces the old page with the newer one. Not over a motion that is already there: a redraw that casts dice (the roll, a Spark, a rival's row), counts a plate, moves a die (burn and form, Feast's gap), bumps the pot, starts Purgatory or the Master (the tithe too, until Stage 11d1 removed it), or opens or closes a Notice card (the target card, the Hubris card, the choice card, the seat and ledger cards) drops the old page at once (`_moment`): faded over those, the old dice, slots, totals and cards showed doubled over the new ones (Stage 10d2's turn clip, `build/main_screen/stage10d2/s5/`). So on the turn screen it plays on a redraw that changes words and states only (Feast armed or cancelled; the page built again under the Menu or a Sin's card). Reduce Motion keeps it (a fade); still and headless there is none.
- The cue pulse (the "tap this next" cue, Ben, 2026-11-29; `_cue_update`): after every redraw of the turn screen the next thing to tap (an armed ability's target windows, the usable tokens, or the bottom button when it confirms or is all that is left) has its edge brighten and ease back, 3 cycles of 0.9 s (`cue_cycles`, `cue_cycle`, sine in and out) when its moment is new; any tap stops it; with nothing tapped for 4 s after it (`cue_idle`) it pulses again, at most 3 times a moment (`CUE_IDLE_MAX`). Reduce Motion: no pulse; the targets keep a still, thicker edge while the moment lasts. Still and headless: none.
- The pot bump (`_bump`): when the pot's number changes with no die moving in or out, and when a die forms in a slot, the pot or the slot scales to 1.15 over 0.09 s and back over 0.16 s, from its middle. A die forming in the pot's dish squashes the dish instead (`_Bowl.squash`, above). Reduce Motion: no bump (the number changes as the die appears).
- The cost flash (Stage 10b4, quick win 3, Ben's card "Flash and say why (Rec.)"; `_cost_change`): when the turn player's Vengeful Strike, Lethargic Aura, Superiority or Voracious Bite goes Free or back to its cost within their turn, its token brightens (to 1.6, 1.4, 1.0 of its color) and back twice over 0.5 s (`COST_FLASH_S`), after the roll has landed, and the hint says why (`free_why`). Reduce Motion, still and headless: no flash; the hint still says why.
- The winner's ember burst (Stage 10d2, Ben's card "Add it (Rec.)", after step 3; `_win_burst`): as the winner's window lights on the win page (from 0.45 of its light over 0.3 s), 7 of Stage 8f's flares with their embers and no die (`WIN_BURST_N`, `_Ember` "form") burst round the arch from its left foot over the top to its right foot, each 0.38 of the window's width across (`WIN_BURST_K`). Once a match's end: a redraw of the page (the Menu opened and closed) lights nothing again (`win_seen`). Reduce Motion: no burst, the window still lights. Still and headless: neither.
- The performance readout (Stage 10a): off by default, switched on the Test notes card (a pewter switch over Close, as the Menu's Reduce motion), saved. Four lines of the engine's own font at 10 points on a dark band in the top-left corner of the safe area, over everything, taking no taps. It is a measuring tool for test builds, not part of the game's look, so the type rules (no text under 13, the kit) do not apply to it; it is never on in a capture.
- Reduce Motion (Stage 7e, Ben's card E1: "Keep fades, drop moves"): cards and pages fade in where they stand, without the rise; dice do not travel or bump, and the pot's number changes as the die appears in it; the Sin pick shows the next Sin with no slide; the shine, the candlelight and the Sins' living windows are held, as before. Since Stage 8 and 8f the dice are not cast (they fade in at rest, with their shadows: no flare, no settle), a die that moves fades out where it was and fades in where it went (no embers, smoke or flare, no settle; Feast's place stays open while it fades, then the row closes in one step, with no slide), the pot and the slot do not react and the table does not shake. Fades, the points and the big +N counting, Purgatory's sequence, the sounds and the haptics stay. The Master (Stage 8b; Ben's card after 8b "Fade header, keep glow (Rec.)") fades in and out where he stands at his size, with no tilt, heave, jaw, drift, start, smoke or flares; the table's words fade out and back with him, and his eyes glow once at the laugh's moment, as with motion on (light, not movement). Since Stage 8b the Menu has a Reduce motion switch (pewter, "chosen" while on, 52 tall), saved between launches in `user://settings.cfg`; it turns on the same holds, and it is the only way to turn them on on an iPhone. While the phone's own setting is on, the switch shows On and cannot be turned off. Still and headless: nothing moves or fades, no sound or haptic is asked for, and the big number is whole at once. Godot 4.7 does not report the phone's Reduce Motion on iOS (audit 6.6), which is why the Menu switch is the way to turn it on on an iPhone.

## Phase B: the other pages
Every page is one column at most 430 points wide, centered, from 6 points under the top of the safe area to 8 above its bottom, built again at each redraw in layout points (the same scale as the turn screen). Buttons are 52 tall (44 for Menu, Back, Test notes), Cinzel Bold 16; titles Cinzel Bold 20 (names on the pass page and the winner 40); sentences Garamond 16. The gold frame is only on the one button to press next; a page may have none. Every button and card is a kit piece (above). Long text (the rules, the log, a Sin card, Test notes) scrolls inside its box, so the buttons under it are always on screen.

- Pass page: Menu at the top right; "Pass the phone to", the player's window (as tall as the page leaves room for, 80 to 300), the name, their Sin and points, then, when something happened to them since their last turn (an ability used on them, Tribute (The Vig until Stage 11d1), their lent die coming back), SINCE YOUR LAST TURN (a 13 label in gold ink) and up to three rows, the newest last (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the mockup `build/main_screen/stage10c/mockups/iphone/pass.png`): a dot in the color of the seat it came from, what happened in Garamond 20 with the seats by their tags ("P1 struck you"), and the change at the right ("−50" in danger red for a loss, "Slowed" in bone), 30 points a row in a column at most 300 wide; then the one button, "I'm Player n", whole at every size. No pot, round or Test notes on it.
- Free height, set per page (`TableScreen.CENTERED`; Stage 7f, Ben's card 1, "Pass + secret pick"; the secret pick was removed in Stage 11d1): on the pass page the height the page does not use is shared above and below its words and picture, so they sit centered, the candlelight following them. Setup stays top-aligned: what it does not use sits between its block and its buttons (centered, its players block came away from its title). The gaps are the same on the iPhone, the iPhone 17 and the iPhone Max (all three lay out at about 393 by 853 points).
- The winner's window on the folded Duo upright and the unfolded Duo sideways takes the height the page left empty (#117, Ben's card "Build it (Recommended)", 2026-12-25; `_win_grow`, `WIN_ART_SMALL`, at most `WIN_ART_MOST` 300 tall): it was 123 and 107 tall, and is about 205 and 195, or 156 to 174 when the line "Most taken from others: ..." is on the page. Small and square iPad windows grow the same way; the other full screens and a draw are unchanged (`tests/win_window_test.gd`).
- Win screen: the pass page's layout (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; designs `build/main_screen/stage10c/mockups/<device>/win.png` and `draw.png`). The winner's window, lit: a 2-point edge in their seat color with its glow (`WIN_EDGE_PT`), lighting up from 0.45 of its light over 0.3 s as the page comes in; "Player n wins" (gold leaf, 40); their points and the rule in one line ("1040 points. The highest score of 1000 or more wins."); then THE MATCH: a label row (THE MATCH, SCORE, BEST, TOOK, PURGATORY; Cinzel Bold 13, gold ink; LOST went out on 2026-12-29) and a row a player, highest first: "Pn · SIN" in the seat's color and their points (Cinzel Bold 16, bone), then best roll, points taken from others ("+260", "0" when none: Stage 10d3), and times sent to Purgatory (Garamond 18), each number column as wide as its widest word, right-aligned, the last one centered under PURGATORY; the rows take the Notice motion (0.22 s fade, 0.04 s apart). The numbers are read from the match log (`MatchLog.stats`: a roll's entry gives best and falls, the other players' losses in a move's bracket give taken and lost), so the save file keeps its shape. Under it one line: "Most taken from others: Player 2. Most falls: Player 3." (each part only when someone has more than 0; a tie names them all). A draw (Stage 10b: shared, no winner): in place of the window, the Master (the Purgatory cut, `_MasterRise`) in a band as tall as the window would be, with the tied players' windows placed evenly (2-point edges in their colors; Stage 10d2 3b, Ben's card "Balance them (Rec.)": two tied, one at each side of him on the band's foot; three, a row under him, one under his middle and one each side, 16 points apart, with 8 points over the row (`DRAW_ROW_GAP_PT`), at most 62 wide and 0.3 of the band tall, and he stands over the row at the height left; four, two on each side, stacked upward from the band's foot); he comes up out of the dark with his breath of smoke and embers, laughs once with Purgatory's movement at his own lengths (`DRAW_RISE_S` 0.52, `DRAW_LAUGH_S` 0.9; card "Back to the old speed", 2026-12-23) and stays up, his eye sockets lit (Reduce Motion: he fades in, the eyes glow, nothing moves; still and headless: up, eyes lit); then "Draw", "Player 1 and Player 2 share 1040 points.", the rule "A tie for the highest score of 1000 or more is a draw." and the same summary. Then Match log, Change Sins (it opens the Sin pick; 0.38.0e item 14, Ben's card "'Change Sins' + no Restart there (Recommended)") and Menu in a row (all three at 13 where any word would come within 6 points of its pill's rim at 16, as "Match log" did; Stage 7e, audit 3.4) and Rematch (the gold frame, the one control to press: a new match with the same players and Sins; Stage 10b4, quick win 8). Menu opens the game's Menu without Restart match (Rematch is on the page; mid-match the Menu keeps Restart match, red, with its confirm). No round, pot or Armed.
- Sin card: one card, with the same words, for the Sin pick and a tapped window: the window art in its arch, the name, then each ability's name (Cinzel Bold 16) over one Garamond line: what it costs and when (Free.; Costs n. Opens when you reach 350 points., and for Strike, Aura, Superiority and Bite: Free once a player reaches 700, or within 150 of the leader.), then the card's own words. A tapped window shows it with Close.
- Setup, option B (Stage 11d2; Ben's card "Setup screen: B"; mock `build/main_screen/stage11c/mockups/setup_*.png`, `src/mock.html` "setup_B"): New match and one line on what to do; then at the top PEOPLE and the four counts, 1 to 4 (78 wide, the free width shared between them, so 1 starts at PEOPLE's left edge and 4 ends at the column's right edge: #83, until then each was centered in a quarter of the column; the chosen count on the lit pewter pill in a bone rim), and NAMES (OPTIONAL) with one row a seat, 44 tall and 12 apart: a person's name field, or a CPU's seat as plain words, "Player 3 · CPU", warm muted, no pill; the free height under them; then at the bottom, in reach of the thumb, "Deal at random, or let each person pick. CPUs are dealt." centered (its last sentence never breaks: #83), 28 over Deal them out and Pick Sins (gold), and How to play and Main menu side by side, 12 apart (`SETUP_*`). With a finished match's log, Last match is a full-width row above that sentence (not in the mock). Where one name a row would not fit the page (worked out from the rows' own heights, `_setup_h`; on the SE at 3 or 4 players with Last match, none of the supported phones), the names go two a row, 8 apart, as before (`names_cols`; a question for Ben in `build/main_screen/handoff_stage_11d2.md`). Since Stage 13d2 (option A; Ben's card after 13d, "A: People 1-4 (Recommended)") the table always has 4 seats: the counts are of people, who take the first seats, CPUs the rest; the line under the title is "Choose how many people play. CPUs take the other seats."; setup opens at 1 person in the game (`people_default`, set by `ui/main.gd`). Until Stage 13d2 the counts were PLAYERS 2, 3 or 4 (88 wide, in thirds). Until Stage 11d2 the count row had PLAYERS beside it, Deal and Pick came before the names (two a row, 8 apart) and How to play and Main menu were full-width rows. How to play opens the rules as their own page (`rules_page`: one page at a time, Next and Done), not on setup's card (Stage 7e, audit 9.6: this line said "on the same card").
- Sin pick (picker v2, 2026-12-03; Stage 7e, audit 9.6: this line described the seven windows in two rows of before): one Sin at a time on the plum wall with its red curtains, as the other pages (`_page_bg`), the light on the window (#126, Ben's card, 2026-12-27: "New look, more room (Recommended)"; until then a second candlelit room), its living window (`ui/sin_live.gd`), swipe or the arrows (bone) to the next, the dots under it, the Sin's name in gold leaf and its two short power lines (`TableScreen.pick_short`), TAKEN BY Pn on a taken Sin (on the pewter pill, dimmed), Take on the gold frame, Back and Close pewter; RULES (bone) opens the Sin's rules sheet on the same plum wall and curtains, the light on the portrait, with the Sin pick itself hidden while it is up (rules page card: "Use the new look (Recommended)"). PLAYER n at the top starts at least 12 points clear of the curtain (`PICK_TITLE_CLEAR`; until #126, 16 points from the screen's edge). The home room is off while the Sin pick covers it, and its Master goes on from the same frame afterward. Reduce Motion: the next Sin shows with no slide, and the window holds its still.
- Seat card (Stage 10d, Ben's card "Seat card on a portrait (Rec.)"): a tap on a window with nothing armed on the turn screen puts the kit's pewter panel over the table, standing on the table's foot and as tall as its words: the window (64), the name engraved in the seat color at 24, "Gluttony · 610 points · 3 dice" (warm muted), then LAST ROLL (a 13 label in gold ink) with every die of their last roll and a lent die waiting for them, as their row draws them at 24, wrapping (Stage 11g: the row shows at most what fits, then "+N"), then NOW (a 13 label in gold ink) with the seat's state in sentences (In Purgatory, Slowed with whose Aura, Superiority armed, a die lent or held, Spark used this round) and SINCE THEIR LAST TURN with what happened to that player, in the third person (Stage 10d2, Ben's card "Third person on the seat card (Rec.)": "Player 1 struck them: -50.", "Their die came back from Player 3."; the pass page says the same to the player in the second person); a section with nothing in it is left out. Sin card (pewter) opens the Sin's card; Close (gold) goes back to the table.
- Ledger card (Stage 10d, Ben's card "Ledger card on TOTAL (Rec.)"): the same panel: THIS TURN, From, the roll with its faces and amount and under it how each die scored ("The 4 scores 40, the 5 scores 50; the 1 scores nothing.", the same faces together) with the roll's notes as sentences, each later change with what it was ("You roll it from your next turn.", an ability's result line), the rule and TOTAL, then Close (gold). Rows Garamond 20, notes 16 warm muted, TOTAL Cinzel Bold 16 in gold label ink and the total Cinzel Bold 24 in warm bone (as Stage 8g's ledger column had them). Since Stage 11g (Ben's card after 11e, "Fit to its rows (Rec.)"; it replaces 10d2's "Ledger card stays in the felt (Rec.)", under which the panel was never taller than the table and its rows scrolled after a roll and a die bought on every iPhone): the panel stands on the table's foot, as wide as the table, and grows upward as tall as every row, TOTAL and Close need, up to the page's top margin (6 under the safe area's top, `LEDGER_TOP_PT`), over the seat row where it must; only rows that would pass that scroll by drag inside it, and Close stays under them. `tests/stage11g_test.gd` (`test_ledger_fits`) checks TOTAL and Close wholly on screen with no scroll after a roll, a die bought and a Feast on the SE, the iPhone, the iPhone 17 and the Max. The cue (Ben's card "Add a fade cue (Rec.)", asked during 10d2): an edge of the rows with more beyond it fades the text out over 28 points (`LEDGER_FADE_PT`, a shader on the rows by their place on the screen), and a thin bar (3 points, `LEDGER_BAR_PT`, warm muted at 80%) in the panel's right margin, as long as the part in view is of the whole, shows only while they are dragged (a Quiet fade in, and out 0.3 s after the drag ends). The engine's own bar stays hidden: it would widen the card past the felt.
- Match log: the title, one line on how to read it, the moves newest first in a scrolling list at 16, Copy log and Close.
- Room on the pages outside the match (#117, Ben's card "Pages outside the match (Recommended)"): between the lines of one match log entry 8 points (`PAGE_LINES`; 2 before); on a Sin card and the Sin pick's rules sheet, an ability's name to its words 12 (`PAGE_TITLE`; 6 before), 8 on the Duo's Sin cards, folded or sideways (`PAGE_TITLE_SHORT`, #118). The Sin card's words are 16 from their panel's sides and 12 from its top and foot (`SIN_PAD`; 12 and 10 until Ben, 2026-12-26: "New text is really tight against the edges of the badges"); folded, the gaps round the panels are 6, so nothing scrolls; 6 more under SINCE YOUR LAST TURN on the pass page (`PASS_HEAD` 4 and the column's own 2); a Settings row's two lines 5 further apart in the same row. The match's own buttons and text boxes keep their spacing.
- Confirm, Menu and Test notes: a card (the kit's pewter panel) in the middle of the screen, its words at most 360 wide: the title at 20, the words at 16, the buttons (the confirm's go-on button on red wood). The Menu and the confirm sit over the dimmed screen; Test notes sits over the candlelight. The notes card draws `docs/what-to-test.md` by the shape of its lines (Stage 7c, Ben, 2026-12-06: "better formatting for the test notes. It's a big wall of text right now"; `TableScreen.notes_items`): the file's first line is the heading (gold Cinzel Bold 16); a line ending in ":" is a section label (gold Cinzel Bold 16 since Stage 7c step 4, more room above it); a line starting "- " is a bullet with a hanging indent and room between items, and a phrase of up to 28 characters before its first ": " is its lead, drawn on its own line in gold Cinzel Bold 13 above the sentence; every sentence is cream Garamond 16; the list scrolls. The file itself stays plain text, because it is also TestFlight's What to Test. With a match saved (Stage 10b3; Ben's cards, 2026-12-08), Play on the main menu first puts up the confirm card as a choice: Saved match, "A match is under way on this phone.", Continue match (gold) and New match (pewter); New match asks "Start a new match?" / "This ends your saved match." with New match (red) and Back (pewter, back to the choice), and the save goes only on that New match.
- Title (the home screen, 2026-11-30; Stage 7e, audit 9.6: this line described the old picture with a gold Play): the room, "you sit at the Master's table" (`ui/room.gd`): the back wall (#69 to #71: seven floor-to-ceiling Sin windows in a carved stone frame, as wide as the screen, their light barely wavering, still with Reduce Motion; on the small iPhone and the Duo the wall is darker right behind the title), the title as painted gold leaf, the Master, the candles, and PLAY and the three links (How to play, Last match, Settings) as painted lettering on the table, with tap areas over them (since #126, Ben's card, 2026-12-27: "Use the new look (Recommended)", the table is black stone and the painted words are in the rounded letters, Cinzel Rounded, files made by `tools/home_look.py`, in the same slots and sizes as before; the links' gains are HOW TO PLAY 1.015, LAST MATCH 1.01 and SETTINGS 1.0 (`Room.LINK_GAIN`), LAST MATCH off is at 0.59 (`LINK_OFF_DIM`), and the links are compared over their whole letters); the version line in Garamond 13 under them, upright only. Since #59 (Ben's cards "Yes, remove them (Recommended)", "Remove the pool too", "Up to where the dice were (Recommended)", "Move everything up but ensure they have enough padding between them", "20 pt each (Recommended)"): no dice and no dice pool at rest or in the opening, on the home screen and the Sin pick (the dice appear only in the throw after Play); PLAY's gold frame starts 48 below the table's far edge (where the dice's middle was), then the links' row and the version line, 20 apart (`Room.PLAY_FRAME`, `MENU_GAP`), never past the safe bottom; the lettering fades in from 0.84 s and the opening ends at 1.11 s.
- Secret pick (Entangling Allure): removed in Stage 11d1 with Allure (Charm, which replaced it, is a plain target ability on the turn screen), and with it the PICKED frame rule (the kit's thin rim in bone around the chosen die).

### Phase B review

Round 3 approved at `bb1a04d` on stills and tests (Ben, 2026-11-29). Still not checked: motion (the card fade while scrolling, the roll reveal), a real device and a real fold, the Sin pick with Sins already taken (the P1/P2 tags), and reduce motion (the game reads it since 0.32.x on the platforms that report it, which iOS does not in Godot 4.7; what it holds is under Motion).

## Wording
- Grasp with more than one to copy: "Pick a copy".
- Results in a strip: "Die taken" and "Die lent", capitalized.
- Lethargic Aura's effect is one word everywhere: "P2 slowed" (armed), "slowed" (the result), "Slowed" (the status until the roll) (Stage 7e, Ben's card B3). Its line is one wording on the Sin pick and in the result (0.38.0d, D3): "Next turn, a player rolls one die twice and keeps the lower." and "Next turn, Player 2 rolls one die twice and keeps the lower." (the words since #118) The ability's own name stays Lethargic Aura.
- Loan length, one phrase everywhere, as the cards say it: "next 2 turns" or "next turn". The hint before a Strike reads "lend you a die for your next 2 turns"; the card the target reads says "for P1's next 2 turns" (Stage 7f). No screen uses "you" and "their" for the same loan.

## Debug sizes
`TableScreen.fake_device` names one of the devices below (the 440 x 956 iPhone Pro Max class is faked with 62 top and 34 bottom) for the tests and screenshots: its point size and its insets are faked and the unsafe zones drawn red. `fake_safe` alone keeps today's iPhone behavior (59/34 on a tall shape, 20 on an SE shape). The iPad insets are 24 top and 20 bottom (as measured on Face ID iPads, not confirmed for the newest models). The iPhone Duo insets are Ben's readings of the iOS safe area on his Duo (docs/RECEIPTS.md "#51: Ben's Duo readings"): folded, 0 top, 34 bottom, 0 left, 84 right; unfolded and upright, 0 top, 34 bottom, 0 left, 0 right. On the device the game reads the real safe area.

## Frames (layout points, from the screen's top-left, safe areas included)

Every frame depends on the screen and the player count (Stage 4, layout B: the window zone is as tall as this player count's windows, and the table takes the rest). The table's parts are on the table. The score bar (POT, THIS TURN, TOTAL) is at the felt's top; the band between it and the dice holds PURGATORY, FINAL ROUND, the Master, and Strike's, Deal's or Grasp's card, Bite's tiles and the confirms (Stage 12g). Hubris's card and the target cards start under the bar.

### iPhone 15/16, 393 x 852 (`iphone`)

Insets used: 59 top, 34 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 393 x 852 points; portrait.

2 players: window zone 100 tall; the table roomy (score 40, die 62).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 211 |
| table | 16, 336, 361 x 275.9 |
| hint | 16, 619.9, 361 x 62 |
| tokens | 16, 689.9, 361 x 60 |
| bottom button | 16, 757.9, 361 x 52 |
| table: score bar | 37, 357, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 383, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 357, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 449.6, 311 x 44 |
| table: dice (die 62) | 37, 510.1, 319 x 62 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 65.3, 117, 78 x 100 | 48.3, 223, 112 x 25 | 48.3, 250, 112 x 24 | 45.3, 284, 118 x 44 |
| P2 | 249.8, 117, 78 x 100 | 232.8, 223, 112 x 25 | 232.8, 250, 112 x 24 | 229.8, 284, 118 x 44 |

3 players: window zone 100 tall; the table roomy (score 40, die 62).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 211 |
| table | 16, 336, 361 x 275.9 |
| hint | 16, 619.9, 361 x 62 |
| tokens | 16, 689.9, 361 x 60 |
| bottom button | 16, 757.9, 361 x 52 |
| table: score bar | 37, 357, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 383, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 357, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 449.6, 311 x 44 |
| table: dice (die 62) | 37, 510.1, 319 x 62 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 34.5, 117, 78 x 100 | 19, 223, 109 x 25 | 19, 250, 109 x 24 | 16, 284, 115 x 44 |
| P2 | 157.5, 117, 78 x 100 | 142, 223, 109 x 25 | 142, 250, 109 x 24 | 139, 284, 115 x 44 |
| P3 | 280.5, 117, 78 x 100 | 265, 223, 109 x 25 | 265, 250, 109 x 24 | 262, 284, 115 x 44 |

4 players: window zone 100 tall; the table roomy (score 40, die 62).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 65, 361 x 44 |
| seat row | 16, 117, 361 x 211 |
| table | 16, 336, 361 x 275.9 |
| hint | 16, 619.9, 361 x 62 |
| tokens | 16, 689.9, 361 x 60 |
| bottom button | 16, 757.9, 361 x 52 |
| table: score bar | 37, 357, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 383, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 357, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 449.6, 311 x 44 |
| table: dice (die 62) | 37, 510.1, 319 x 62 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 19.1, 117, 78 x 100 | 19, 223, 78.3 x 25 | 19, 250, 78.3 x 24 | 16, 284, 84.3 x 44 |
| P2 | 111.4, 117, 78 x 100 | 111.3, 223, 78.3 x 25 | 111.3, 250, 78.3 x 24 | 108.3, 284, 84.3 x 44 |
| P3 | 203.6, 117, 78 x 100 | 203.5, 223, 78.3 x 25 | 203.5, 250, 78.3 x 24 | 200.5, 284, 84.3 x 44 |
| P4 | 295.9, 117, 78 x 100 | 295.8, 223, 78.3 x 25 | 295.8, 250, 78.3 x 24 | 292.8, 284, 84.3 x 44 |

### iPhone SE, 375 x 667 (`se`)

Dropped in #83 (Ben's card "Drop it (Recommended)", 2026-12-23): the SE is no longer designed for, tested or pictured, upright or sideways. The game still runs on it; these numbers and every SE figure on this page are history.

Insets used: 20 top, 0 bottom, 0 left, 0 right (points). Scale: 1.000 real points a layout point, so the layout is 375 x 667 points; portrait.

2 players: window zone 106 tall; the table tight (score 40, die 45).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 214 |
| table | 16, 300, 343 x 183 |
| hint | 16, 491, 343 x 52 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score bar | 26, 310, 323 x 66 |
| table: bar, THIS TURN (number) | 112, 330, 151 x 44 |
| table: bar, TOTAL | 263, 310, 86 x 66 |
| table: band (card, PURGATORY) | 26, 380, 323 x 44 |
| table: dice (die 45) | 26, 428, 323 x 45 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 58.4, 78, 82.7 x 106 | 41.4, 190, 116.7 x 22 | 41.4, 214, 116.7 x 24 | 38.4, 248, 122.7 x 44 |
| P2 | 233.9, 78, 82.7 x 106 | 216.9, 190, 116.7 x 22 | 216.9, 214, 116.7 x 24 | 213.9, 248, 122.7 x 44 |

3 players: window zone 106 tall; the table tight (score 40, die 45).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 214 |
| table | 16, 300, 343 x 183 |
| hint | 16, 491, 343 x 52 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score bar | 26, 310, 323 x 66 |
| table: bar, THIS TURN (number) | 112, 330, 151 x 44 |
| table: bar, TOTAL | 263, 310, 86 x 66 |
| table: band (card, PURGATORY) | 26, 380, 323 x 44 |
| table: dice (die 45) | 26, 428, 323 x 45 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 29.2, 78, 82.7 x 106 | 19, 190, 103 x 22 | 19, 214, 103 x 24 | 16, 248, 109 x 44 |
| P2 | 146.2, 78, 82.7 x 106 | 136, 190, 103 x 22 | 136, 214, 103 x 24 | 133, 248, 109 x 44 |
| P3 | 263.2, 78, 82.7 x 106 | 253, 190, 103 x 22 | 253, 214, 103 x 24 | 250, 248, 109 x 44 |

4 players: window zone 102.2 tall; the table tight (score 40, die 48).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26, 343 x 44 |
| seat row | 16, 78, 343 x 210.2 |
| table | 16, 296.2, 343 x 186.8 |
| hint | 16, 491, 343 x 52 |
| tokens | 16, 551, 343 x 52 |
| bottom button | 16, 611, 343 x 48 |
| table: score bar | 26, 306.2, 323 x 66 |
| table: bar, THIS TURN (number) | 112, 326.2, 151 x 44 |
| table: bar, TOTAL | 263, 306.2, 86 x 66 |
| table: band (card, PURGATORY) | 26, 376.6, 323 x 44 |
| table: dice (die 48) | 26, 425, 323 x 48 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 78, 79.8 x 102.2 | 19, 186.2, 73.8 x 22 | 19, 210.2, 73.8 x 24 | 16, 244.2, 79.8 x 44 |
| P2 | 103.8, 78, 79.8 x 102.2 | 106.8, 186.2, 73.8 x 22 | 106.8, 210.2, 73.8 x 24 | 103.8, 244.2, 79.8 x 44 |
| P3 | 191.5, 78, 79.8 x 102.2 | 194.5, 186.2, 73.8 x 22 | 194.5, 210.2, 73.8 x 24 | 191.5, 244.2, 79.8 x 44 |
| P4 | 279.3, 78, 79.8 x 102.2 | 282.3, 186.2, 73.8 x 22 | 282.3, 210.2, 73.8 x 24 | 279.3, 244.2, 79.8 x 44 |

### iPhone 16/17 Pro Max class, 440 x 956 (`iphone_max`)

Insets used: 62 top, 34 bottom, 0 left, 0 right (points). Scale: 1.120 real points a layout point, so the layout is 393 x 853.9 points (insets 55.4, 30.4, 0, 0); portrait.

2 players: window zone 107.6 tall; the table roomy (score 40, die 64).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 218.6 |
| table | 16, 339.9, 361 x 277.7 |
| hint | 16, 625.7, 361 x 62 |
| tokens | 16, 695.7, 361 x 60 |
| bottom button | 16, 763.7, 361 x 52 |
| table: score bar | 37, 360.9, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 386.9, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 360.9, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 453.4, 311 x 44 |
| table: dice (die 64) | 37, 514, 319 x 64 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 62.3, 113.4, 83.9 x 107.6 | 45.3, 226.9, 117.9 x 25 | 45.3, 253.9, 117.9 x 24 | 42.3, 287.9, 123.9 x 44 |
| P2 | 246.8, 113.4, 83.9 x 107.6 | 229.8, 226.9, 117.9 x 25 | 229.8, 253.9, 117.9 x 24 | 226.8, 287.9, 123.9 x 44 |

3 players: window zone 107.6 tall; the table roomy (score 40, die 64).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 218.6 |
| table | 16, 339.9, 361 x 277.7 |
| hint | 16, 625.7, 361 x 62 |
| tokens | 16, 695.7, 361 x 60 |
| bottom button | 16, 763.7, 361 x 52 |
| table: score bar | 37, 360.9, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 386.9, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 360.9, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 453.4, 311 x 44 |
| table: dice (die 64) | 37, 514, 319 x 64 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 31.6, 113.4, 83.9 x 107.6 | 19, 226.9, 109 x 25 | 19, 253.9, 109 x 24 | 16, 287.9, 115 x 44 |
| P2 | 154.6, 113.4, 83.9 x 107.6 | 142, 226.9, 109 x 25 | 142, 253.9, 109 x 24 | 139, 287.9, 115 x 44 |
| P3 | 277.6, 113.4, 83.9 x 107.6 | 265, 226.9, 109 x 25 | 265, 253.9, 109 x 24 | 262, 287.9, 115 x 44 |

4 players: window zone 107.6 tall; the table roomy (score 40, die 64).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 61.4, 361 x 44 |
| seat row | 16, 113.4, 361 x 218.6 |
| table | 16, 339.9, 361 x 277.7 |
| hint | 16, 625.7, 361 x 62 |
| tokens | 16, 695.7, 361 x 60 |
| bottom button | 16, 763.7, 361 x 52 |
| table: score bar | 37, 360.9, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 386.9, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 360.9, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 453.4, 311 x 44 |
| table: dice (die 64) | 37, 514, 319 x 64 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16.2, 113.4, 83.9 x 107.6 | 19, 226.9, 78.3 x 25 | 19, 253.9, 78.3 x 24 | 16, 287.9, 84.3 x 44 |
| P2 | 108.4, 113.4, 83.9 x 107.6 | 111.3, 226.9, 78.3 x 25 | 111.3, 253.9, 78.3 x 24 | 108.3, 287.9, 84.3 x 44 |
| P3 | 200.7, 113.4, 83.9 x 107.6 | 203.5, 226.9, 78.3 x 25 | 203.5, 253.9, 78.3 x 24 | 200.5, 287.9, 84.3 x 44 |
| P4 | 292.9, 113.4, 83.9 x 107.6 | 295.8, 226.9, 78.3 x 25 | 295.8, 253.9, 78.3 x 24 | 292.8, 287.9, 84.3 x 44 |

### iPhone 17, 402 x 874 (`iphone17`)

Insets used: 62 top, 34 bottom, 0 left, 0 right (points). Scale: 1.023 real points a layout point, so the layout is 393 x 854.4 points (insets 60.6, 33.2, 0, 0); portrait.

2 players: window zone 100 tall; the table roomy (score 40, die 63).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 211 |
| table | 16, 337.6, 361 x 277.6 |
| hint | 16, 623.2, 361 x 62 |
| tokens | 16, 693.2, 361 x 60 |
| bottom button | 16, 761.2, 361 x 52 |
| table: score bar | 37, 358.6, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 384.6, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 358.6, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 451.5, 311 x 44 |
| table: dice (die 63) | 37, 512.4, 319 x 63 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 65.3, 118.6, 78 x 100 | 48.3, 224.6, 112 x 25 | 48.3, 251.6, 112 x 24 | 45.3, 285.6, 118 x 44 |
| P2 | 249.8, 118.6, 78 x 100 | 232.8, 224.6, 112 x 25 | 232.8, 251.6, 112 x 24 | 229.8, 285.6, 118 x 44 |

3 players: window zone 100 tall; the table roomy (score 40, die 63).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 211 |
| table | 16, 337.6, 361 x 277.6 |
| hint | 16, 623.2, 361 x 62 |
| tokens | 16, 693.2, 361 x 60 |
| bottom button | 16, 761.2, 361 x 52 |
| table: score bar | 37, 358.6, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 384.6, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 358.6, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 451.5, 311 x 44 |
| table: dice (die 63) | 37, 512.4, 319 x 63 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 34.5, 118.6, 78 x 100 | 19, 224.6, 109 x 25 | 19, 251.6, 109 x 24 | 16, 285.6, 115 x 44 |
| P2 | 157.5, 118.6, 78 x 100 | 142, 224.6, 109 x 25 | 142, 251.6, 109 x 24 | 139, 285.6, 115 x 44 |
| P3 | 280.5, 118.6, 78 x 100 | 265, 224.6, 109 x 25 | 265, 251.6, 109 x 24 | 262, 285.6, 115 x 44 |

4 players: window zone 100 tall; the table roomy (score 40, die 63).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 66.6, 361 x 44 |
| seat row | 16, 118.6, 361 x 211 |
| table | 16, 337.6, 361 x 277.6 |
| hint | 16, 623.2, 361 x 62 |
| tokens | 16, 693.2, 361 x 60 |
| bottom button | 16, 761.2, 361 x 52 |
| table: score bar | 37, 358.6, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 384.6, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 358.6, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 451.5, 311 x 44 |
| table: dice (die 63) | 37, 512.4, 319 x 63 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 19.1, 118.6, 78 x 100 | 19, 224.6, 78.3 x 25 | 19, 251.6, 78.3 x 24 | 16, 285.6, 84.3 x 44 |
| P2 | 111.4, 118.6, 78 x 100 | 111.3, 224.6, 78.3 x 25 | 111.3, 251.6, 78.3 x 24 | 108.3, 285.6, 84.3 x 44 |
| P3 | 203.6, 118.6, 78 x 100 | 203.5, 224.6, 78.3 x 25 | 203.5, 251.6, 78.3 x 24 | 200.5, 285.6, 84.3 x 44 |
| P4 | 295.9, 118.6, 78 x 100 | 295.8, 224.6, 78.3 x 25 | 295.8, 251.6, 78.3 x 24 | 292.8, 285.6, 84.3 x 44 |

### iPad mini, portrait, 744 x 1133 (`mini_p`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.330 real points a layout point, so the layout is 559.5 x 852 points (insets 18, 15, 0, 0)

2 players: window zone 134.9 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 24, 527.4 x 44 |
| seat row | 16, 76, 527.4 x 245.9 |
| table | 16, 329.9, 527.4 x 301 |
| hint | 64.7, 639, 430 x 62 |
| tokens | 64.7, 709, 430 x 60 |
| bottom button | 64.7, 777, 430 x 52 |
| table: score bar | 37, 350.9, 485.4 x 76 |
| table: bar, THIS TURN (number) | 37, 376.9, 242.7 x 44 |
| table: bar, TOTAL | 279.7, 350.9, 242.7 x 76 |
| table: band (card, PURGATORY) | 41, 443.4, 477.4 x 44 |
| table: dice (die 87) | 37, 503.9, 485.4 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 93.2, 76, 105.2 x 134.9 | 76.2, 216.9, 139.2 x 25 | 76.2, 243.9, 139.2 x 24 | 73.2, 277.9, 145.2 x 44 |
| P2 | 360.9, 76, 105.2 x 134.9 | 343.9, 216.9, 139.2 x 25 | 343.9, 243.9, 139.2 x 24 | 340.9, 277.9, 145.2 x 44 |

3 players: window zone 134.9 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 24, 527.4 x 44 |
| seat row | 16, 76, 527.4 x 245.9 |
| table | 16, 329.9, 527.4 x 301 |
| hint | 64.7, 639, 430 x 62 |
| tokens | 64.7, 709, 430 x 60 |
| bottom button | 64.7, 777, 430 x 52 |
| table: score bar | 37, 350.9, 485.4 x 76 |
| table: bar, THIS TURN (number) | 37, 376.9, 242.7 x 44 |
| table: bar, TOTAL | 279.7, 350.9, 242.7 x 76 |
| table: band (card, PURGATORY) | 41, 443.4, 477.4 x 44 |
| table: dice (die 87) | 37, 503.9, 485.4 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 48.6, 76, 105.2 x 134.9 | 31.6, 216.9, 139.2 x 25 | 31.6, 243.9, 139.2 x 24 | 28.6, 277.9, 145.2 x 44 |
| P2 | 227.1, 76, 105.2 x 134.9 | 210.1, 216.9, 139.2 x 25 | 210.1, 243.9, 139.2 x 24 | 207.1, 277.9, 145.2 x 44 |
| P3 | 405.5, 76, 105.2 x 134.9 | 388.5, 216.9, 139.2 x 25 | 388.5, 243.9, 139.2 x 24 | 385.5, 277.9, 145.2 x 44 |

4 players: window zone 134.9 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 24, 527.4 x 44 |
| seat row | 16, 76, 527.4 x 245.9 |
| table | 16, 329.9, 527.4 x 301 |
| hint | 64.7, 639, 430 x 62 |
| tokens | 64.7, 709, 430 x 60 |
| bottom button | 64.7, 777, 430 x 52 |
| table: score bar | 37, 350.9, 485.4 x 76 |
| table: bar, THIS TURN (number) | 37, 376.9, 242.7 x 44 |
| table: bar, TOTAL | 279.7, 350.9, 242.7 x 76 |
| table: band (card, PURGATORY) | 41, 443.4, 477.4 x 44 |
| table: dice (die 87) | 37, 503.9, 485.4 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 26.3, 76, 105.2 x 134.9 | 19, 216.9, 119.8 x 25 | 19, 243.9, 119.8 x 24 | 16, 277.9, 125.8 x 44 |
| P2 | 160.2, 76, 105.2 x 134.9 | 152.8, 216.9, 119.8 x 25 | 152.8, 243.9, 119.8 x 24 | 149.8, 277.9, 125.8 x 44 |
| P3 | 294, 76, 105.2 x 134.9 | 286.7, 216.9, 119.8 x 25 | 286.7, 243.9, 119.8 x 24 | 283.7, 277.9, 125.8 x 44 |
| P4 | 427.8, 76, 105.2 x 134.9 | 420.5, 216.9, 119.8 x 25 | 420.5, 243.9, 119.8 x 24 | 417.5, 277.9, 125.8 x 44 |

### iPad Pro 13", portrait, 1032 x 1376 (`pro_p`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.615 real points a layout point, so the layout is 639 x 852 points (insets 14.9, 12.4, 0, 0); portrait.

2 players: window zone 140.6 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 251.6 |
| table | 16, 332.4, 607 x 301.2 |
| hint | 104.5, 641.6, 430 x 62 |
| tokens | 104.5, 711.6, 430 x 60 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: score bar | 37, 353.4, 565 x 76 |
| table: bar, THIS TURN (number) | 37, 379.4, 282.5 x 44 |
| table: bar, TOTAL | 319.5, 353.4, 282.5 x 76 |
| table: band (card, PURGATORY) | 41, 445.9, 557 x 44 |
| table: dice (die 87) | 37, 506.4, 565 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 110.9, 72.9, 109.6 x 140.6 | 93.9, 219.4, 143.6 x 25 | 93.9, 246.4, 143.6 x 24 | 90.9, 280.4, 149.6 x 44 |
| P2 | 418.4, 72.9, 109.6 x 140.6 | 401.4, 219.4, 143.6 x 25 | 401.4, 246.4, 143.6 x 24 | 398.4, 280.4, 149.6 x 44 |

3 players: window zone 140.6 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 251.6 |
| table | 16, 332.4, 607 x 301.2 |
| hint | 104.5, 641.6, 430 x 62 |
| tokens | 104.5, 711.6, 430 x 60 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: score bar | 37, 353.4, 565 x 76 |
| table: bar, THIS TURN (number) | 37, 379.4, 282.5 x 44 |
| table: bar, TOTAL | 319.5, 353.4, 282.5 x 76 |
| table: band (card, PURGATORY) | 41, 445.9, 557 x 44 |
| table: dice (die 87) | 37, 506.4, 565 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 59.7, 72.9, 109.6 x 140.6 | 42.7, 219.4, 143.6 x 25 | 42.7, 246.4, 143.6 x 24 | 39.7, 280.4, 149.6 x 44 |
| P2 | 264.7, 72.9, 109.6 x 140.6 | 247.7, 219.4, 143.6 x 25 | 247.7, 246.4, 143.6 x 24 | 244.7, 280.4, 149.6 x 44 |
| P3 | 469.7, 72.9, 109.6 x 140.6 | 452.7, 219.4, 143.6 x 25 | 452.7, 246.4, 143.6 x 24 | 449.7, 280.4, 149.6 x 44 |

4 players: window zone 140.6 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 20.9, 607 x 44 |
| seat row | 16, 72.9, 607 x 251.6 |
| table | 16, 332.4, 607 x 301.2 |
| hint | 104.5, 641.6, 430 x 62 |
| tokens | 104.5, 711.6, 430 x 60 |
| bottom button | 104.5, 779.6, 430 x 52 |
| table: score bar | 37, 353.4, 565 x 76 |
| table: bar, THIS TURN (number) | 37, 379.4, 282.5 x 44 |
| table: bar, TOTAL | 319.5, 353.4, 282.5 x 76 |
| table: band (card, PURGATORY) | 41, 445.9, 557 x 44 |
| table: dice (die 87) | 37, 506.4, 565 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 34.1, 72.9, 109.6 x 140.6 | 19, 219.4, 139.8 x 25 | 19, 246.4, 139.8 x 24 | 16, 280.4, 145.8 x 44 |
| P2 | 187.8, 72.9, 109.6 x 140.6 | 172.8, 219.4, 139.8 x 25 | 172.8, 246.4, 139.8 x 24 | 169.8, 280.4, 145.8 x 44 |
| P3 | 341.6, 72.9, 109.6 x 140.6 | 326.5, 219.4, 139.8 x 25 | 326.5, 246.4, 139.8 x 24 | 323.5, 280.4, 145.8 x 44 |
| P4 | 495.3, 72.9, 109.6 x 140.6 | 480.3, 219.4, 139.8 x 25 | 480.3, 246.4, 139.8 x 24 | 477.3, 280.4, 145.8 x 44 |

### iPad Pro 13" landscape, half window, 688 x 1032 (`pro_half`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.211 real points a layout point, so the layout is 568 x 852 points (insets 19.8, 16.5, 0, 0); portrait.

2 players: window zone 131.6 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 242.6 |
| table | 16, 328.4, 536 x 301.1 |
| hint | 69, 637.5, 430 x 62 |
| tokens | 69, 707.5, 430 x 60 |
| bottom button | 69, 775.5, 430 x 52 |
| table: score bar | 37, 349.4, 494 x 76 |
| table: bar, THIS TURN (number) | 37, 375.4, 247 x 44 |
| table: bar, TOTAL | 284, 349.4, 247 x 76 |
| table: band (card, PURGATORY) | 41, 441.9, 486 x 44 |
| table: dice (die 87) | 37, 502.4, 494 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 96.7, 77.8, 102.7 x 131.6 | 79.7, 215.4, 136.7 x 25 | 79.7, 242.4, 136.7 x 24 | 76.7, 276.4, 142.7 x 44 |
| P2 | 368.7, 77.8, 102.7 x 131.6 | 351.7, 215.4, 136.7 x 25 | 351.7, 242.4, 136.7 x 24 | 348.7, 276.4, 142.7 x 44 |

3 players: window zone 131.6 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 242.6 |
| table | 16, 328.4, 536 x 301.1 |
| hint | 69, 637.5, 430 x 62 |
| tokens | 69, 707.5, 430 x 60 |
| bottom button | 69, 775.5, 430 x 52 |
| table: score bar | 37, 349.4, 494 x 76 |
| table: bar, THIS TURN (number) | 37, 375.4, 247 x 44 |
| table: bar, TOTAL | 284, 349.4, 247 x 76 |
| table: band (card, PURGATORY) | 41, 441.9, 486 x 44 |
| table: dice (die 87) | 37, 502.4, 494 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 51.3, 77.8, 102.7 x 131.6 | 34.3, 215.4, 136.7 x 25 | 34.3, 242.4, 136.7 x 24 | 31.3, 276.4, 142.7 x 44 |
| P2 | 232.7, 77.8, 102.7 x 131.6 | 215.7, 215.4, 136.7 x 25 | 215.7, 242.4, 136.7 x 24 | 212.7, 276.4, 142.7 x 44 |
| P3 | 414, 77.8, 102.7 x 131.6 | 397, 215.4, 136.7 x 25 | 397, 242.4, 136.7 x 24 | 394, 276.4, 142.7 x 44 |

4 players: window zone 131.6 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 25.8, 536 x 44 |
| seat row | 16, 77.8, 536 x 242.6 |
| table | 16, 328.4, 536 x 301.1 |
| hint | 69, 637.5, 430 x 62 |
| tokens | 69, 707.5, 430 x 60 |
| bottom button | 69, 775.5, 430 x 52 |
| table: score bar | 37, 349.4, 494 x 76 |
| table: bar, THIS TURN (number) | 37, 375.4, 247 x 44 |
| table: bar, TOTAL | 284, 349.4, 247 x 76 |
| table: band (card, PURGATORY) | 41, 441.9, 486 x 44 |
| table: dice (die 87) | 37, 502.4, 494 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 28.7, 77.8, 102.7 x 131.6 | 19, 215.4, 122 x 25 | 19, 242.4, 122 x 24 | 16, 276.4, 128 x 44 |
| P2 | 164.7, 77.8, 102.7 x 131.6 | 155, 215.4, 122 x 25 | 155, 242.4, 122 x 24 | 152, 276.4, 128 x 44 |
| P3 | 300.7, 77.8, 102.7 x 131.6 | 291, 215.4, 122 x 25 | 291, 242.4, 122 x 24 | 288, 276.4, 128 x 44 |
| P4 | 436.7, 77.8, 102.7 x 131.6 | 427, 215.4, 122 x 25 | 427, 242.4, 122 x 24 | 424, 276.4, 128 x 44 |

### iPad Pro 13" landscape, third window, 459 x 1032 (`pro_third`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.168 real points a layout point, so the layout is 393 x 883.6 points (insets 20.5, 17.1, 0, 0); portrait.

2 players: window zone 150 tall; the table roomy (score 40, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 261 |
| table | 16, 347.5, 361 x 312.8 |
| hint | 16, 668.4, 361 x 62 |
| tokens | 16, 738.4, 361 x 60 |
| bottom button | 16, 806.4, 361 x 52 |
| table: score bar | 37, 368.5, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 394.5, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 368.5, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 474.6, 311 x 44 |
| table: dice (die 72) | 37, 548.7, 319 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45.8, 78.5, 117 x 150 | 28.8, 234.5, 151 x 25 | 28.8, 261.5, 151 x 24 | 25.8, 295.5, 157 x 44 |
| P2 | 230.3, 78.5, 117 x 150 | 213.3, 234.5, 151 x 25 | 213.3, 261.5, 151 x 24 | 210.3, 295.5, 157 x 44 |

3 players: window zone 147.4 tall; the table roomy (score 40, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 258.4 |
| table | 16, 345, 361 x 315.4 |
| hint | 16, 668.4, 361 x 62 |
| tokens | 16, 738.4, 361 x 60 |
| bottom button | 16, 806.4, 361 x 52 |
| table: score bar | 37, 366, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 392, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 366, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 473.3, 311 x 44 |
| table: dice (die 72) | 37, 548.7, 319 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 78.5, 115 x 147.4 | 19, 232, 109 x 25 | 19, 259, 109 x 24 | 16, 293, 115 x 44 |
| P2 | 139, 78.5, 115 x 147.4 | 142, 232, 109 x 25 | 142, 259, 109 x 24 | 139, 293, 115 x 44 |
| P3 | 262, 78.5, 115 x 147.4 | 265, 232, 109 x 25 | 265, 259, 109 x 24 | 262, 293, 115 x 44 |

4 players: window zone 108 tall; the table roomy (score 40, die 72).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 26.5, 361 x 44 |
| seat row | 16, 78.5, 361 x 219 |
| table | 16, 305.6, 361 x 354.8 |
| hint | 16, 668.4, 361 x 62 |
| tokens | 16, 738.4, 361 x 60 |
| bottom button | 16, 806.4, 361 x 52 |
| table: score bar | 37, 326.6, 319 x 76 |
| table: bar, THIS TURN (number) | 37, 352.6, 159.5 x 44 |
| table: bar, TOTAL | 196.5, 326.6, 159.5 x 76 |
| table: band (card, PURGATORY) | 41, 453.6, 311 x 44 |
| table: dice (die 72) | 37, 548.7, 319 x 72 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 78.5, 84.3 x 108 | 19, 192.6, 78.3 x 25 | 19, 219.6, 78.3 x 24 | 16, 253.6, 84.3 x 44 |
| P2 | 108.3, 78.5, 84.3 x 108 | 111.3, 192.6, 78.3 x 25 | 111.3, 219.6, 78.3 x 24 | 108.3, 253.6, 84.3 x 44 |
| P3 | 200.5, 78.5, 84.3 x 108 | 203.5, 192.6, 78.3 x 25 | 203.5, 219.6, 78.3 x 24 | 200.5, 253.6, 84.3 x 44 |
| P4 | 292.8, 78.5, 84.3 x 108 | 295.8, 192.6, 78.3 x 25 | 295.8, 219.6, 78.3 x 24 | 292.8, 253.6, 84.3 x 44 |

### iPad mini portrait, half window, 372 x 1133 (`mini_half`)

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 0.954 real points a layout point, so the layout is 390 x 1187.8 points (insets 25.2, 21, 0, 0)

2 players: window zone 150 tall; the table roomy (score 40, die 71).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 31.2, 358 x 44 |
| seat row | 16, 83.2, 358 x 261 |
| table | 16, 352.2, 358 x 360 |
| hint | 16, 968.7, 358 x 62 |
| tokens | 16, 1038.7, 358 x 60 |
| bottom button | 16, 1106.7, 358 x 52 |
| table: score bar | 37, 373.2, 316 x 76 |
| table: bar, THIS TURN (number) | 37, 399.2, 158 x 44 |
| table: bar, TOTAL | 195, 373.2, 158 x 76 |
| table: band (card, PURGATORY) | 41, 503.3, 308 x 44 |
| table: dice (die 71) | 37, 601.4, 316 x 71 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 45, 83.2, 117 x 150 | 28, 239.2, 151 x 25 | 28, 266.2, 151 x 24 | 25, 300.2, 157 x 44 |
| P2 | 228, 83.2, 117 x 150 | 211, 239.2, 151 x 25 | 211, 266.2, 151 x 24 | 208, 300.2, 157 x 44 |

3 players: window zone 146.2 tall; the table roomy (score 40, die 71).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 31.2, 358 x 44 |
| seat row | 16, 83.2, 358 x 257.2 |
| table | 16, 348.3, 358 x 360 |
| hint | 16, 968.7, 358 x 62 |
| tokens | 16, 1038.7, 358 x 60 |
| bottom button | 16, 1106.7, 358 x 52 |
| table: score bar | 37, 369.3, 316 x 76 |
| table: bar, THIS TURN (number) | 37, 395.3, 158 x 44 |
| table: bar, TOTAL | 195, 369.3, 158 x 76 |
| table: band (card, PURGATORY) | 41, 499.5, 308 x 44 |
| table: dice (die 71) | 37, 597.6, 316 x 71 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 83.2, 114 x 146.2 | 19, 235.3, 108 x 25 | 19, 262.3, 108 x 24 | 16, 296.3, 114 x 44 |
| P2 | 138, 83.2, 114 x 146.2 | 141, 235.3, 108 x 25 | 141, 262.3, 108 x 24 | 138, 296.3, 114 x 44 |
| P3 | 260, 83.2, 114 x 146.2 | 263, 235.3, 108 x 25 | 263, 262.3, 108 x 24 | 260, 296.3, 114 x 44 |

4 players: window zone 107.1 tall; the table roomy (score 40, die 71).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 31.2, 358 x 44 |
| seat row | 16, 83.2, 358 x 218.1 |
| table | 16, 309.2, 358 x 360 |
| hint | 16, 968.7, 358 x 62 |
| tokens | 16, 1038.7, 358 x 60 |
| bottom button | 16, 1106.7, 358 x 52 |
| table: score bar | 37, 330.2, 316 x 76 |
| table: bar, THIS TURN (number) | 37, 356.2, 158 x 44 |
| table: bar, TOTAL | 195, 330.2, 158 x 76 |
| table: band (card, PURGATORY) | 41, 460.4, 308 x 44 |
| table: dice (die 71) | 37, 558.5, 316 x 71 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 16, 83.2, 83.5 x 107.1 | 19, 196.2, 77.5 x 25 | 19, 223.2, 77.5 x 24 | 16, 257.2, 83.5 x 44 |
| P2 | 107.5, 83.2, 83.5 x 107.1 | 110.5, 196.2, 77.5 x 25 | 110.5, 223.2, 77.5 x 24 | 107.5, 257.2, 83.5 x 44 |
| P3 | 199, 83.2, 83.5 x 107.1 | 202, 196.2, 77.5 x 25 | 202, 223.2, 77.5 x 24 | 199, 257.2, 83.5 x 44 |
| P4 | 290.5, 83.2, 83.5 x 107.1 | 293.5, 196.2, 77.5 x 25 | 293.5, 223.2, 77.5 x 24 | 290.5, 257.2, 83.5 x 44 |

### iPhone Duo, folded (outer screen), 466 x 678 (`duo_folded`)

Out of date: these frames came from the old faked insets below; the test size now uses Ben's readings (0 top, 34 bottom, 0 left, 84 right), and upright the 84 on the right is used, not kept clear (table 16 to 450; the outer player panels meet its edges at 2, 3 and 4 players: on a short, wide screen a panel fills its column); Menu is at the left margin and the round's plate centered, clear of the camera (the Top bar row below is the old one), and the dice sit 30 above the hint so a tag under one shows whole (the windows gave the height, `DIE_TAG_UNDER`). Of the rows below only the score bar's sections have been changed since. They are redone after the layout steps.

Insets used: 0 top, 0 bottom, 0 left, 84 right (points). Scale: 1.000 real points a layout point, so the layout is 466 x 678 points; portrait.

2 players: window zone 88 tall; the table tight (score 40, die 36).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 16.3, 376.3 x 44 |
| seat row | 16, 68.3, 446.6 x 199 |
| table | 16, 275.3, 446.6 x 188 |
| hint | 18.5, 471.3, 441.6 x 62 |
| tokens | 24.3, 541.3, 430 x 56 |
| bottom button | 24.3, 605.3, 430 x 48 |
| table: score bar | 26, 285.3, 426.6 x 68 |
| table: bar, THIS TURN (number) | 26, 307.3, 213.3 x 44 |
| table: bar, TOTAL | 239.3, 285.3, 213.3 x 68 |
| table: band (card, PURGATORY) | 26, 357.3, 426.6 x 44 |
| table: dice (die 36) | 26, 405.3, 426.6 x 36 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 91.3, 68.3, 68.6 x 88 | 19, 162.3, 213.3 x 25 | 19, 189.3, 213.3 x 24 | 16, 223.3, 219.3 x 44 |
| P2 | 318.6, 68.3, 68.6 x 88 | 246.3, 162.3, 213.3 x 25 | 246.3, 189.3, 213.3 x 24 | 243.3, 223.3, 219.3 x 44 |

3 players: window zone 88 tall; the table tight (score 40, die 36).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 16.3, 376.3 x 44 |
| seat row | 16, 68.3, 446.6 x 199 |
| table | 16, 275.3, 446.6 x 188 |
| hint | 18.5, 471.3, 441.6 x 62 |
| tokens | 24.3, 541.3, 430 x 56 |
| bottom button | 24.3, 605.3, 430 x 48 |
| table: score bar | 26, 285.3, 426.6 x 68 |
| table: bar, THIS TURN (number) | 26, 307.3, 213.3 x 44 |
| table: bar, TOTAL | 239.3, 285.3, 213.3 x 68 |
| table: band (card, PURGATORY) | 26, 357.3, 426.6 x 44 |
| table: dice (die 36) | 26, 405.3, 426.6 x 36 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 53.4, 68.3, 68.6 x 88 | 19, 162.3, 137.5 x 25 | 19, 189.3, 137.5 x 24 | 16, 223.3, 143.5 x 44 |
| P2 | 205, 68.3, 68.6 x 88 | 170.5, 162.3, 137.5 x 25 | 170.5, 189.3, 137.5 x 24 | 167.5, 223.3, 143.5 x 44 |
| P3 | 356.5, 68.3, 68.6 x 88 | 322.1, 162.3, 137.5 x 25 | 322.1, 189.3, 137.5 x 24 | 319.1, 223.3, 143.5 x 44 |

4 players: window zone 88 tall; the table tight (score 40, die 36).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 16.3, 376.3 x 44 |
| seat row | 16, 68.3, 446.6 x 199 |
| table | 16, 275.3, 446.6 x 188 |
| hint | 18.5, 471.3, 441.6 x 62 |
| tokens | 24.3, 541.3, 430 x 56 |
| bottom button | 24.3, 605.3, 430 x 48 |
| table: score bar | 26, 285.3, 426.6 x 68 |
| table: bar, THIS TURN (number) | 26, 307.3, 213.3 x 44 |
| table: bar, TOTAL | 239.3, 285.3, 213.3 x 68 |
| table: band (card, PURGATORY) | 26, 357.3, 426.6 x 44 |
| table: dice (die 36) | 26, 405.3, 426.6 x 36 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 34.5, 68.3, 68.6 x 88 | 19, 162.3, 99.7 x 25 | 19, 189.3, 99.7 x 24 | 16, 223.3, 105.7 x 44 |
| P2 | 148.2, 68.3, 68.6 x 88 | 132.7, 162.3, 99.7 x 25 | 132.7, 189.3, 99.7 x 24 | 129.7, 223.3, 105.7 x 44 |
| P3 | 261.8, 68.3, 68.6 x 88 | 246.3, 162.3, 99.7 x 25 | 246.3, 189.3, 99.7 x 24 | 243.3, 223.3, 105.7 x 44 |
| P4 | 375.5, 68.3, 68.6 x 88 | 360, 162.3, 99.7 x 25 | 360, 189.3, 99.7 x 24 | 357, 223.3, 105.7 x 44 |

### iPhone Duo, unfolded (inner screen), 669 x 951 (`duo_open`)

Out of date: these frames came from the old faked insets below; the test size now uses Ben's readings (0 top, 34 bottom, 0 left, 0 right). They are redone after the layout steps.

Insets used: 24 top, 20 bottom, 0 left, 0 right (points). Scale: 1.116 real points a layout point, so the layout is 599.4 x 852 points (insets 21.5, 17.9, 0, 0); portrait.

2 players: window zone 128.5 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 15, 567.5 x 44 |
| seat row | 16, 67, 567.5 x 239.5 |
| table | 16, 314.4, 567.5 x 301.1 |
| hint | 84.7, 623.5, 430 x 62 |
| tokens | 84.7, 693.5, 430 x 60 |
| bottom button | 84.7, 761.5, 430 x 52 |
| table: score bar | 37, 335.4, 525.5 x 76 |
| table: bar, THIS TURN (number) | 37, 361.4, 262.7 x 44 |
| table: bar, TOTAL | 299.7, 335.4, 262.7 x 76 |
| table: band (card, PURGATORY) | 41, 427.9, 517.5 x 44 |
| table: dice (die 87) | 37, 488.4, 525.5 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 105.8, 67, 100.2 x 128.5 | 88.8, 201.4, 134.2 x 25 | 88.8, 228.4, 134.2 x 24 | 85.8, 262.4, 140.2 x 44 |
| P2 | 393.5, 67, 100.2 x 128.5 | 376.5, 201.4, 134.2 x 25 | 376.5, 228.4, 134.2 x 24 | 373.5, 262.4, 140.2 x 44 |

3 players: window zone 128.5 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 15, 567.5 x 44 |
| seat row | 16, 67, 567.5 x 239.5 |
| table | 16, 314.4, 567.5 x 301.1 |
| hint | 84.7, 623.5, 430 x 62 |
| tokens | 84.7, 693.5, 430 x 60 |
| bottom button | 84.7, 761.5, 430 x 52 |
| table: score bar | 37, 335.4, 525.5 x 76 |
| table: bar, THIS TURN (number) | 37, 361.4, 262.7 x 44 |
| table: bar, TOTAL | 299.7, 335.4, 262.7 x 76 |
| table: band (card, PURGATORY) | 41, 427.9, 517.5 x 44 |
| table: dice (die 87) | 37, 488.4, 525.5 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 57.8, 67, 100.2 x 128.5 | 40.8, 201.4, 134.2 x 25 | 40.8, 228.4, 134.2 x 24 | 37.8, 262.4, 140.2 x 44 |
| P2 | 249.6, 67, 100.2 x 128.5 | 232.6, 201.4, 134.2 x 25 | 232.6, 228.4, 134.2 x 24 | 229.6, 262.4, 140.2 x 44 |
| P3 | 441.4, 67, 100.2 x 128.5 | 424.4, 201.4, 134.2 x 25 | 424.4, 228.4, 134.2 x 24 | 421.4, 262.4, 140.2 x 44 |

4 players: window zone 128.5 tall; the table roomy (score 40, die 87).

| Zone | x, y, w x h |
|---|---|
| top bar | 16, 15, 567.5 x 44 |
| seat row | 16, 67, 567.5 x 239.5 |
| table | 16, 314.4, 567.5 x 301.1 |
| hint | 84.7, 623.5, 430 x 62 |
| tokens | 84.7, 693.5, 430 x 60 |
| bottom button | 84.7, 761.5, 430 x 52 |
| table: score bar | 37, 335.4, 525.5 x 76 |
| table: bar, THIS TURN (number) | 37, 361.4, 262.7 x 44 |
| table: bar, TOTAL | 299.7, 335.4, 262.7 x 76 |
| table: band (card, PURGATORY) | 41, 427.9, 517.5 x 44 |
| table: dice (die 87) | 37, 488.4, 525.5 x 87 |

| Seat | window | plate | rival dice | strip |
|---|---|---|---|---|
| P1 | 33.8, 67, 100.2 x 128.5 | 19, 201.4, 129.9 x 25 | 19, 228.4, 129.9 x 24 | 16, 262.4, 135.9 x 44 |
| P2 | 177.7, 67, 100.2 x 128.5 | 162.9, 201.4, 129.9 x 25 | 162.9, 228.4, 129.9 x 24 | 159.9, 262.4, 135.9 x 44 |
| P3 | 321.6, 67, 100.2 x 128.5 | 306.7, 201.4, 129.9 x 25 | 306.7, 228.4, 129.9 x 24 | 303.7, 262.4, 135.9 x 44 |
| P4 | 465.4, 67, 100.2 x 128.5 | 450.6, 201.4, 129.9 x 25 | 450.6, 228.4, 129.9 x 24 | 447.6, 262.4, 135.9 x 44 |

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
| <span style="background:#3fd6c1">&nbsp;&nbsp;&nbsp;&nbsp;</span> targetable | #3fd6c1 | what firing would do: a strip's frame (the window's outline is its seat's color since #116) | 10.2:1 | 9.2:1 |
| <span style="background:#ff9f43">&nbsp;&nbsp;&nbsp;&nbsp;</span> borrowed | #ff9f43 | a borrowed die once rolled with: ring, tag; an arriving die's dashed slot until the die forms in it | 9.1:1 | 8.2:1 |
| <span style="background:#ff5c57">&nbsp;&nbsp;&nbsp;&nbsp;</span> danger | #ff5c57 | Purgatory, a loss, an off-limits reason | 6.1:1 | 5.5:1 |
| <span style="background:#f08ba4">&nbsp;&nbsp;&nbsp;&nbsp;</span> P1 | #f08ba4 | Player 1 (rose; was pink #ff8fc7) | 7.9:1 | 7.1:1 |
| <span style="background:#7fb5db">&nbsp;&nbsp;&nbsp;&nbsp;</span> P2 | #7fb5db | Player 2 (sapphire; was blue #6fb8ff) | 8.4:1 | 7.6:1 |
| <span style="background:#34c771">&nbsp;&nbsp;&nbsp;&nbsp;</span> P3 | #34c771 | Player 3 (emerald; was green #7fe08a) | 8.4:1 | 7.6:1 |
| <span style="background:#bb94ff">&nbsp;&nbsp;&nbsp;&nbsp;</span> P4 | #bb94ff | Player 4 (amethyst; was violet #c3a0ff) | 7.8:1 | 7.0:1 |

Dark text (#15121a) on gold: 9.1:1; on leader silver: 11.9:1. Since Stage 7b no control has dark words on a gold or silver fill: the words are gold, bone or leader silver on the kit's wood (measured in `build/main_screen/handoff_stage_7b.md`).

Gold no longer marks the leader or Player 4. The leader keeps only the crown and the plate. Loans and arriving dice use the borrowed orange, not Player 2's blue. Danger is redder than Player 1, who is rose. The text inks and the seat colors are the kit's (`ui/kit.gd`, "The text styles"); the table screen's color names point at them.

## The UX review's 12 fixes (Ben, 2027-01-01: "we should fix all 12 and do another build")

Where a line above says otherwise, this section is newer.

- Purgatory: the chains are on a window in every round ("Chains all match (Recommended)"), its dice stay red (`_Carved.RED`), and the plate is as every other ("The red score (Recommended)" goes).
- The red bar until someone has 1000: "DANSE MACABRE · GOAL 1000" ("Add GOAL 1000 (Recommended)"); "FINAL · GOAL 1000" where that does not fit.
- First-match tips are said in the message bar, over nothing, two lines at most (`_tip_cut` leaves out the last sentence where the bar is too narrow), once for each person in the first match; the last-round tip once for the table. The pick tip stays in the bottom button's place.
- How to play is four pages, each with a title. On a screen wider than tall and lower than `RULES_LOW` (720) the title, the dice and Practice match stand beside the words, and Back, Next and Done share a row.
- A Sin card's words are 20 points, down to 16 where the card would scroll; what you gain is gold and what is lost is red, both bold (`Sins.MARKS`).
- A lesson card's words are 20 points, down to 16 where no place is clear of what it lights.
- On a computer player's turn the free place under the message bar says what they did, 24 points down to 16 (`did_label`).
- Feast's tag reads DESTROY +70. The win page says "1040 points, the highest score."

Tests: `tests/ux12_test.gd`, on every size in `TableScreen.DEVICES`.

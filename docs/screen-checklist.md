# Screen checklist: building, testing and reviewing anything the player sees

This came from the 0.38.0 screen audit (`build/main_screen/audit038/AUDIT_038.md`, 2026-12-14). That audit found 36 kinds of fault: 7 a player would read wrong, 15 that looked broken or unfinished, and 14 polish. Each stage had checked that its own screens fit, but none had checked wording, feedback, consistency, art or coverage. This file keeps those faults from being built again. The rules are standing requirements 141 to 166 (`docs/standing-requirements.md`, "Screen quality"); this page says how to meet them.

It applies to every stage that changes anything the player sees or reads: layout, words, art, a new ability, a new state or a new screen.

## 1. Before building: the state sheet

Before writing code for a new ability, state, screen or rule change, add a row for each state it creates to the stage's handoff:

| Field | What the row must say |
|---|---|
| State | The name and how you get there |
| What the player sees change | Dice, seat, score panel, tray |
| The line (hint or result) | Exact words. Each line has a verb and says who, what and how much. "you" means the player whose turn it is. |
| The number | What THIS TURN and the totals show, and where any ability gain or cost is itemized (req 144) |
| Seat tag | What the seat row shows, using the one status-tag style (req 146) |
| Buttons | Each button's label, cost and state (ready / armed / disabled, with the reason) |
| Art | Which picture shows in this state. Does each Sin have its own? (req 157) |
| Where it's tested | The test name |

A state whose line, number or tag is "nothing" is a fault (Hubris, Glance, Grasp, Purgatory escape and Spark-on-your-turn were all built that way).

## 2. Words: one source and one naming rule

- **Names.** A seat is "you" for the player whose turn it is. Other seats are "Player N" in sentences and "PN" on plates, tags and buttons. An ability's full name goes on cards and sheets, its short name on buttons, and nowhere else. For example: Vengeful Strike / Strike, Cut a Deal / Deal, Spark of Rage / Spark, Whisper of Desire / Whisper, Jealous Grasp / Grasp, Green-Eyed Glance / Glance, Slow Drip / Drip, Lethargic Aura / Aura. Where a rule takes points, a player "loses" them; where a player pays one, they "pay". A Sin's name is never used for a seat in a sentence.
- **Lines.** Every hint and result is a whole sentence with a verb. It says who acted, on whom, and the result in numbers. Rule words go on the rules sheets and How to play, not in result lines.
- **No placeholder words in a release build** ("Later", "TODO", "–" for a missing value, a test's 0:00).
- **Curly quotes and apostrophes, and a hyphen in compound adjectives** ("lowest-scoring").
- **Every new or changed string** goes in the handoff's string table (old → new), and the strings lint test (req 159) must pass.

## 3. Layout and components (one of each)

- **One status-tag component** for anything shown under a seat: SPARK, Slowed, Superiority armed, 1 die out, Tribute +10, Swapped, Die taken, −N, In Purgatory (red), P2 chooses and N dice (0.38.0e). Its words' ink keeps 4 pt from its drawn rim (rule 165 in `tests/screen_standards_test.gd`; the rim is 3.3 pt, measured on drawn pixels). No bare floating text. No status that looks like a button. Where the status isn't on its owner's seat, it names the owner.
- **One look per button state.** Ready is a full-strength label. Armed is a full-strength label with a gold rim. Disabled is a dim label, and the hint or card gives the reason. An armed label is never dimmed.
- **The message bar** grows to fit its lines. No line touches a rim.
- **Sheets and cards** cover or dim everything they sit over: no half-cut dice, no ghost buttons and no tags poking through.
- **Panels fit their content.** No empty band over 120 pt inside a panel, or between the seat row and the board, unless the design calls for one and the handoff says so.
- **Paired buttons are the same size.** A row of buttons shares one height and lines up on one row.
- **Numbers in Cinzel** must not read as letters. Check "1" against "I" in every Cinzel number.

## 4. Art

- **Never upscaled.** A picture is drawn at its own pixel size or smaller on every phone (req 155).
- **Framed for the screen.** Nothing important (faces, hands, instruments, props) is cut by the screen edge, a frame or another element. The title and the art don't overlap.
- **One frame per kind of window, with clean edges.** No stair-stepping at 3x.
- **A picture for each state that changes identity.** If a state replaces a Sin's portrait (Purgatory), each Sin gets its own version, so players can still be told apart.
- **The same panel uses the same wood texture everywhere.**
- **A new art job** is costed in `build/main_screen/audit038/ART_BUDGET.md` (or its successor) and waits for Ben's go on the exact prompt.

## 5. Tests the build must have (standing requirements 159 to 165)

These run in `tests/run_all.sh` and on CI:
- **Strings lint.** No banned forms (fragments without a verb, "Lend you", a Sin's name used for a seat, placeholder words, straight apostrophes) in any shown string or game/sins.gd.
- **Result coverage.** Every ability and every state change ends with a non-empty hint or result line. A screen that changes the score has a THIS TURN ledger that adds up: dice plus each itemized change equals the number shown (the ledger card; since 0.38.0d each change also pops where it happened, and the line under the bar is gone).
- **One tag style.** No Label shown on the table outside the tag, plate, bar, button or card components.
- **Armed and disabled states.** An armed label's alpha is 1.0; a disabled button has a reason.
- **Overlays.** No table node that is visible and drawn above the dim shows through any part of an open sheet or card.
- **Fit.** Every label is inside its frame with room on every side, on all four phones (the existing fit tests).
- **Texture scale.** Every TextureRect's drawn size is at most its texture's size on the largest phone.
- **Sweep coverage.** The audit tool's shot list covers every entry in section 6. No two shots are byte-identical unless the pair is listed as intended. Each shot's json lists only labels that are on screen.

## 6. The sweep must cover every screen and state

The splash and main menu (before and after a match); Settings (debug and release); Test notes, every section top to bottom; every How to play page; setup at 1 to 4 people; the draw and pick screens; every Sin's rules sheet; the pass pages; and the table:
- before and after the roll
- every ability armed and resolved, for each of the 7 Sins
- out-of-turn Spark on someone else's turn
- loans for both lender and borrower
- Feast and Grasp copies
- Purgatory fall, stay and escape
- final round, tie, win and Draw
- the ledger and seat cards, the menu and restart confirm, the return-to-menu confirm, the match log and Last match
- every CPU-turn moment

A new screen or state is added to the shot list in the stage that builds it.

## 7. The handoff and the review

- **Every stage's handoff** ends with a table: each checklist item, pass / fail / not checked, with the crop or test that proves it. Add the state-sheet rows (section 1) and the string table (section 2).
- **The sweep** runs on all four phones. Every shot is looked at in 1:1 crops, top to bottom, on every phone. Never pass a screen from a contact sheet.
- **Chat's review uses this whole checklist, not only fit.** Reviewers get it as their brief, with the correct shot paths: `build/main_screen/<build>/audit/shots_<phone>/`.
- **Before a TestFlight push, play one real match** with all the Sins on the table, and check the log's times, BEST and the win table's numbers against what happened.

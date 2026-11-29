# Sinners' Gambit: full inventory

Built from the project files at commit 63bd3b6 (code identical on feat/layout-v2) on 2026-11-29. Every screen row was captured in the running game; proofs are file:line. Status: Phase A or Phase B of docs/layout-v2.md, else NOT COVERED. No grading here.

## 1. Screens and states

| # | Screen | State | Players | Status | Screenshots |
|---|---|---|---|---|---|
| SC01 | Splash | boot splash image before the game loads (engine, not a scene) | - | NOT COVERED | SC01_393, SC01_375, devices |
| SC02 | Title / main menu | first launch, no last match | - | Phase B | SC02_393, SC02_375, devices |
| SC03 | Title / main menu | after leaving a match: Last match log offered | - | Phase B | SC03_393, SC03_375, devices |
| SC04 | How to play | from the main menu (rules only, Close) | - | Phase B | SC04_393, SC04_375, devices |
| SC05 | Test notes | from the main menu | - | Phase B | SC05_393, SC05_375, devices |
| SC06 | Match log | the last match, from the main menu | 4p | Phase B | SC06_393, SC06_375, devices |
| SC07 | Setup: How to play + players + Deal/Pick | first card of a match (Sin selection) | 4p | Phase B | SC07_393, SC07_375, devices |
| SC08 | Setup: player count | 2 players chosen | 2p | Phase B | SC08_393, SC08_375, devices |
| SC09 | Sin pick | Player 1, nothing tapped (Take reads "Tap a window") | 4p | Phase B | SC09_393, SC09_375, devices |
| SC10 | Sin pick | Greed tapped: its two abilities, Take Greed | 4p | Phase B | SC10_393, SC10_375, devices |
| SC11 | Sin pick | Player 2 picking, Greed taken by Player 1 | 4p | Phase B | SC11_393, SC11_375, devices |
| SC12 | Pass page | first hand-off, Player 1 | 4p | Phase B | SC12_393, SC12_375, devices |
| SC13 | Test notes | from the pass page | 4p | Phase B | SC13_393, SC13_375, devices |
| SC14 | Turn screen | round 1, before the roll ("Roll your dice.") | 4p | Phase A | SC14_393, SC14_375, devices |
| SC15 | Turn screen | after the roll | 4p | Phase A | SC15_393, SC15_375, devices |
| SC16 | Turn screen | a die bought (dashed NEW die) | 4p | Phase A | SC16_393, SC16_375, devices |
| SC17 | Turn screen | empty pot (Buy off: The pot is empty) | 4p | Phase A | SC17_393, SC17_375, devices |
| SC18 | Turn screen / Feast | armed: Confirm Feast + Cancel | 4p | Phase A | SC18_393, SC18_375, devices |
| SC19 | Turn screen / Feast | result: a die to the pot, +90 | 4p | Phase A | SC19_393, SC19_375, devices |
| SC20 | Turn screen / Voracious Bite | armed: target picking, badges | 4p | Phase A | SC20_393, SC20_375, devices |
| SC21 | Turn screen / Voracious Bite | result on the bitten window | 4p | Phase A | SC21_393, SC21_375, devices |
| SC22 | Pass page | after an ability | 4p | Phase B | SC22_393, SC22_375, devices |
| SC23 | Turn screen | next player before the roll: the rival's result as they see it | 4p | Phase A | SC23_393, SC23_375, devices |
| SC24 | Turn screen / Vengeful Strike | armed: target picking | 4p | Phase A | SC24_393, SC24_375, devices |
| SC25 | Turn screen / Vengeful Strike | the target chooses on its window | 4p | Phase A | SC25_393, SC25_375, devices |
| SC26 | Turn screen / Vengeful Strike | result: the lent die waits as a dashed FROM slot | 4p | Phase A | SC26_393, SC26_375, devices |
| SC27 | Turn screen / Cut a Deal | the target chooses on its window | 4p | Phase A | SC27_393, SC27_375, devices |
| SC28 | Turn screen | after the roll with a borrowed die (ring and tag) | 4p | Phase A | SC28_393, SC28_375, devices |
| SC29 | Turn screen / Hubris | before the roll, not armed | 4p | Phase A | SC29_393, SC29_375, devices |
| SC30 | Turn screen / Hubris | armed: Roll with Hubris and the odds | 4p | Phase A | SC30_393, SC30_375, devices |
| SC31 | Turn screen / Green-Eyed Glance | armed before the roll | 4p | Phase A | SC31_393, SC31_375, devices |
| SC32 | Turn screen / Superiority | armed: Confirm Superiority + Cancel | 4p | Phase A | SC32_393, SC32_375, devices |
| SC33 | Turn screen / Lethargic Aura | armed: target picking | 4p | Phase A | SC33_393, SC33_375, devices |
| SC34 | Turn screen | Sloth's turn (Slow Drip always on) | 4p | Phase A | SC34_393, SC34_375, devices |
| SC35 | Turn screen / Whisper of Desire | Lust before scoring (Score the roll) | 4p | Phase A | SC35_393, SC35_375, devices |
| SC36 | Turn screen / Whisper of Desire | armed: target picking | 4p | Phase A | SC36_393, SC36_375, devices |
| SC37 | Turn screen / Jealous Grasp | armed with two to copy | 4p | Phase A | SC37_393, SC37_375, devices |
| SC38 | Turn screen / Spark of Rage | another's turn: Spark idle on Wrath's window | 4p | Phase A | SC38_393, SC38_375, devices |
| SC39 | Turn screen / Spark of Rage | another's turn, no 5 or 6 shown: Spark hidden | 4p | Phase A | SC39_393, SC39_375, devices |
| SC40 | Turn screen / Spark of Rage | armed out of turn | 4p | Phase A | SC40_393, SC40_375, devices |
| SC41 | Turn screen / Entangling Allure | one of two players picked | 4p | Phase A | SC41_393, SC41_375, devices |
| SC42 | Pass page / Entangling Allure | secret-pick hand-off | 4p | Phase B | SC42_393, SC42_375, devices |
| SC43 | Allure secret pick | a die selected, Lock in | 4p | NOT COVERED | SC43_393, SC43_375, devices |
| SC44 | Pass page / Entangling Allure | hand back to Lust | 4p | Phase B | SC44_393, SC44_375, devices |
| SC45 | Turn screen / Entangling Allure | a match: tap whose die you take | 4p | Phase A | SC45_393, SC45_375, devices |
| SC46 | Turn screen / Entangling Allure | result: the taken die waits | 4p | Phase A | SC46_393, SC46_375, devices |
| SC47 | Allure at 2 players | Lust picks first (the ability page) | 2p | NOT COVERED | SC47_393, SC47_375, devices |
| SC48 | Turn screen / Purgatory | every die 1-3: PURGATORY | 4p | Phase A | SC48_393, SC48_375, devices |
| SC49 | Turn screen / Purgatory | next turn, before the escape roll | 4p | Phase A | SC49_393, SC49_375, devices |
| SC65 | Turn screen / Purgatory | everyone in Purgatory, before the roll | 4p | Phase A | SC65_393, SC65_375, devices |
| SC50 | Turn screen / final round | FINAL ROUND banner, score to beat | 4p | Phase A | SC50_393, SC50_375, devices |
| SC51 | Turn screen | 6 dice | 4p | Phase A | SC51_393, SC51_375, devices |
| SC52 | Turn screen | 9 dice (max reachable from the pot) | 4p | Phase A | SC52_393, SC52_375, devices |
| SC53 | Sin card | opened by tapping a window | 4p | Phase B | SC53_393, SC53_375, devices |
| SC54 | Menu | open over the turn screen | 4p | NOT COVERED | SC54_393, SC54_375, devices |
| SC55 | Match log | this match, from the Menu | 4p | Phase B | SC55_393, SC55_375, devices |
| SC64 | Match log | after Copy log ("Copied") | 4p | Phase B | SC64_393, SC64_375, devices |
| SC56 | How to play | from the Menu during a match (Got it) | 4p | Phase B | SC56_393, SC56_375, devices |
| SC57 | Confirm | Restart the match? | 4p | Phase B | SC57_393, SC57_375, devices |
| SC58 | Confirm | Back to Sin selection? | 4p | Phase B | SC58_393, SC58_375, devices |
| SC59 | Confirm | Back to the main menu? | 4p | Phase B | SC59_393, SC59_375, devices |
| SC60 | Win screen | Player 2 wins | 4p | Phase B | SC60_393, SC60_375, devices |
| SC61 | Win screen | a tie, the later seat wins | 4p | Phase B | SC61_393, SC61_375, devices |
| SC62 | Turn screen | after the roll | 3p | Phase A | SC62_393, SC62_375, devices |
| SC63 | Turn screen | after the roll | 2p | Phase A | SC63_393, SC63_375, devices |


## 2. Overlays, popups, banners, toasts, confirms

| Item | What and where | Proof | Status |
|---|---|---|---|
| Main menu (title) | screen over the table at launch and after Main menu | ui/table_screen.gd:3378 | Phase B |
| How to play card | full screen; setup (players, Deal, Pick) before a match, rules only from the main menu, Got it from the Menu | ui/table_screen.gd:3285 | Phase B |
| Sin pick card | full screen; seven windows, the tapped Sin, Take, Back | ui/table_screen.gd:3346 | Phase B |
| Sin card | full screen; a Sin's two abilities and Close, from a window tap | ui/table_screen.gd:3311 | Phase B |
| Match log card | full screen; scrolling list, Copy log, Close | ui/table_screen.gd:3326 | Phase B |
| Menu | compact card over the dimmed table | ui/table_screen.gd:3414 | NOT COVERED |
| Confirm card | compact card: Restart / Sin selection / Main menu questions | ui/table_screen.gd:3428 | Phase B |
| Test notes card | compact card over a dark screen, scrolls, Close | ui/table_screen.gd:3460 | Phase B |
| Result card | built at start-up but never shown since 0.30.0 (no line sets it visible) | ui/table_screen.gd:814 | NOT COVERED |
| FINAL ROUND banner | gold-outlined box in the top bar in the final round | ui/table_screen.gd:1596 | Phase A |
| PURGATORY banner | the score label replaced by PURGATORY on the active panel | ui/table_screen.gd:1885 | Phase A |
| Hint line | one line over the rows; also carries results in gold | ui/table_screen.gd:1627 | Phase A |
| Window badges (target previews) | fixed two-line box on a target window while an ability is armed | ui/table_screen.gd:3756 | Phase A |
| Window results | the change on the window an ability hit, until the next tap | ui/table_screen.gd:3708 | Phase A |
| Strike/Deal choices | two buttons on the target's window | ui/table_screen.gd:3768 | Phase A |
| Spark bar | Spark / Cancel on Wrath's window on another's turn | ui/table_screen.gd:1744 | Phase A |
| Loan tag | tag across a borrowed die's foot | ui/table_screen.gd:4232 | Phase A |
| Arriving die slot | dashed slot labelled FROM Pn / NEXT TURN | ui/table_screen.gd:1964 | Phase A |
| Fake safe-area bars | debug only (fake_safe): translucent red bands | ui/table_screen.gd:793 | NOT COVERED |
| Toasts | none exist; Copy log changes its own label to "Copied" or "No clipboard here" | ui/table_screen.gd:437 | NOT COVERED |


## 3. Navigation map

| Button (key) | On | Goes to | Way back | Flag |
|---|---|---|---|---|
| Play (play) | Main menu | the table as left: setup card on first launch, or the match in progress | Menu > Main menu (confirm) |  |
| How to play (main_rules) | Main menu | How to play, rules only | Close |  |
| Last match log (last_log) | Main menu; Sin selection | Match log of the last match | Close | hidden until a match has been left or finished |
| Test notes (notes) | Main menu; pass page | Test notes card | Close | switch test_notes (on) |
| 2 / 3 / 4 (seats2..4) | Setup card | a new match at that size, same card | - | only before the first turn |
| Deal them out (deal) | Setup card | pass page, Player 1 (Sins dealt at random) | Menu > Back to Sin selection |  |
| Pick Sins (pick) | Setup card | Sin pick, Player 1 | Back |  |
| Main menu (sins_menu) | Setup card (Sin selection) | Main menu, no confirm | Play |  |
| A window (pick_<sin>) | Sin pick | shows that Sin's abilities on the same screen | - | a taken Sin is off |
| Take <Sin> (take) | Sin pick | next player picks; after the last, the pass page | Back (drops all picks) | reads "Tap a window" and is off until a Sin is tapped |
| Back (pick_back) | Sin pick | Setup card; every pick so far is dropped | - |  |
| I'm Player n (ready) | Pass page | turn screen for that player | - |  |
| Menu (menu) | Turn screen; pass page | Menu card | Close |  |
| Match log (menu_log) | Menu | Match log | Close goes to the table, not back to the Menu |  |
| Restart match (menu_restart) | Menu | Confirm: Restart | Keep playing returns to the Menu |  |
| Back to Sin selection (menu_sins) | Menu | Confirm: Sin selection | Keep playing |  |
| Main menu (menu_main) | Menu | Confirm: Main menu | Keep playing |  |
| How to play (menu_rules) | Menu | How to play with Got it | Got it returns to the table |  |
| Close (menu_close) | Menu | the table | - |  |
| Restart / Sin selection / Main menu (confirm_yes) | Confirm | new match same Sins (pass page) / setup card / main menu | - | the log is kept as the last match |
| Keep playing (confirm_no) | Confirm | back to the Menu | - |  |
| Copy log (copy_log) | Match log | clipboard; label becomes Copied | - |  |
| Close (close_log) | Match log | where it was opened from (table or main menu) | - |  |
| A window (sin<n>) | Turn screen | Sin card; or, while an ability is armed, fires on that player (target<n>) | Close |  |
| Close (close) | Sin card | the table | - |  |
| Ability rows (<key>) | Turn screen | arms the ability (rows, badges, hint change) | Cancel (back) | an off row is a disabled button that only shows its reason |
| Confirm <ability> (confirm) | Turn screen (Feast, Superiority, Slow Drip) | uses it | - |  |
| Cancel (back) | Turn screen (armed) | disarms | - |  |
| Copy <ability> (copy_<key>) | Turn screen (Grasp armed) | arms the copy | Cancel |  |
| Lose n / Pay n, Lend a die (choose_points, choose_die) | Target's window | resolves Strike or Deal | - |  |
| Spark / Cancel (spark_out) | Wrath's window, another's turn | arms or disarms Spark of Rage | - |  |
| Buy a die (buy) | Turn screen | buys at once (dashed NEW die) | - | no undo |
| Roll n dice / Roll to escape / Roll with Hubris / Roll with Glance (roll) | Turn screen before the roll | rolls | - |  |
| Score the roll (settle) | Turn screen, Lust before scoring | scores without a swap | - |  |
| End turn (pass) | Turn screen | pass page, next player (or win screen at a round's end) | - |  |
| Bottom button while armed | Turn screen | nothing: disabled, it reads what to tap ("Tap a window for Bite", "Pick what to copy", "Confirm or cancel above", "Player 2 chooses on their window") | - | DEAD BUTTON (a disabled button used as a label) |
| I'm Player n (ready) for a secret pick | Allure pass page | secret pick | - |  |
| A die (d<seat>_<i>) | Secret pick | selects it (gold ring) | - |  |
| Lock in the n (lock) | Secret pick | next picker's pass page, or hand back | - | reads "Pick a die" and is off until a die is chosen |
| Cancel (back) on the secret pick | Secret pick, 2 players, Lust's own pick | disarms | - | only at 2 players |
| Take the n (target<n>) | Turn screen, Allure match | takes that die | - |  |
| Match log (log_win) | Win screen | Match log | Close |  |
| Sins (end_sins) | Win screen | Setup card, no confirm | - |  |
| Menu (end_menu) | Win screen | Main menu, no confirm | - | label says Menu but goes to the main menu |
| Restart match (end_restart) | Win screen | new match, same Sins, no confirm | - |  |
| Ability-page buttons (Strike/Deal phone pass, Grasp list, target rows, Feast/Whisper/Spark dice rows) | view "ability" | unreachable: only Entangling Allure ever sets view = "ability" | - | DEAD CODE |
| OK on the result card (result_ok) | Result card | never shown | - | DEAD BUTTON |


## 4. Motion

| # | Motion | Trigger | Duration | What moves | Proof | Status |
|---|---|---|---|---|---|---|
| MO01 | Main menu buttons fade in | the main menu is shown | 0.25 s delay, 0.6 s fade | the button column's opacity 0 to 1 | ui/table_screen.gd:839 | NOT COVERED |
| MO02 | Title host breathes, shimmers, has dust | always while the main menu is up | breath 8 s loop (scale 1.000 to 1.015); shimmer band every 9 s; dust: 26 motes, 14 s life | the splash picture's scale; an additive gold band (shader); drifting motes | ui/table_screen.gd:4393 | NOT COVERED |
| MO03 | Card fades in and rises: How to play (main menu) | How to play opened | 0.18 s | card opacity 0 to 1 and 36 px rise | ui/table_screen.gd:3221 | Phase B |
| MO04 | Card fades in and rises: Test notes | Test notes opened | 0.18 s | same as MO03 | ui/table_screen.gd:3221 | Phase B |
| MO05 | Play: main menu to the table | Play | none | nothing: the main menu disappears at once (strip shows the cut) | ui/table_screen.gd:847 | NOT COVERED |
| MO06 | Card fades in and rises: Sin pick | Pick Sins | 0.18 s | same as MO03 | ui/table_screen.gd:3221 | Phase B |
| MO07 | View fades in: pass page after Deal | Deal them out | 0.22 s | the page's opacity 0 to 1 | ui/table_screen.gd:3200 | Phase B |
| MO08 | View fades in: turn screen after I'm Player n | ready | 0.22 s | the page's opacity | ui/table_screen.gd:3200 | Phase A |
| MO09 | Roll: view fade, dice pop, points count | Roll | 0.22 s fade; each die 0.22 s pop, 0.06 s apart; points 0.35 s count, 0.5 s gold flash | page opacity; dice scale 0.2 to 1 (back ease) and opacity; plate number counts | ui/table_screen.gd:2689 | Phase A |
| MO10 | Buy: a die flies from the pot | Buy a die | 0.5 s flight; 0.25 s bump on landing; points count | a 40 pt die from the pot chip to the tray; the tray scales 1.15 and back | ui/table_screen.gd:4330 | Phase A |
| MO11 | Feast: a die flies to the pot | Confirm Feast | 0.5 s flight; pot bump 0.25 s; points count | a die from the tray to the pot chip | ui/table_screen.gd:4330 | Phase A |
| MO12 | Bite: points count on both plates | tap a target | 0.35 s count, 0.5 s flash | the two plate numbers; the badge and hint change at once | ui/table_screen.gd:2670 | Phase A |
| MO13 | View fades in: pass page after End turn | End turn | 0.22 s | page opacity | ui/table_screen.gd:3200 | Phase B |
| MO14 | Strike: the lent die flies to the striker | Lend a die | 0.5 s flight; bump | a die from the target window to the tray | ui/table_screen.gd:4330 | Phase A |
| MO15 | Allure: the taken die flies to Lust | tap whose die | 0.5 s flight; bump | a die from the window to the tray | ui/table_screen.gd:4330 | Phase A |
| MO16 | Purgatory sequence | a roll of only 1-3 | dice pop; from 0.3 s each low die's red ring fades in (0.12 s, 0.15 s apart); then the window art darkens (0.4 s); then PURGATORY fades in (0.3 s); about 1.5 s | ring opacity, art colour, banner opacity | ui/table_screen.gd:4362 | Phase A |
| MO17 | Card fades in and rises: Menu | Menu | 0.18 s | same as MO03 | ui/table_screen.gd:3221 | NOT COVERED |
| MO18 | Card fades in and rises: Sin card | tap a window | 0.18 s | same as MO03 | ui/table_screen.gd:3221 | Phase B |
| MO19 | Card fades in and rises: Match log | Match log | 0.18 s | same as MO03 | ui/table_screen.gd:3221 | Phase B |
| MO20 | Card fades in and rises: Confirm | Restart / Sin selection / Main menu | 0.18 s | same as MO03 | ui/table_screen.gd:3221 | Phase B |
| MO21 | View fades in: win screen | the last turn of the final round ends | 0.22 s | page opacity | ui/table_screen.gd:3200 | Phase B |

State changes with no motion (flagged):

| State change | Status |
|---|---|
| Main menu to the table (Play) | NOT COVERED |
| Any card closing (How to play, Sin card, Match log, Menu, Confirm, Test notes): gone at once | Phase B |
| Arming an ability: rows, badges, hint and bottom button change at once | Phase A |
| Cancel: everything back at once | Phase A |
| Allure: a window marked Picked | Phase A |
| Strike/Deal: the two choices appear on the target's window | Phase A |
| Spark bar appears or goes on Wrath's window | Phase A |
| Hint line text changes | Phase A |
| Result badge appears on a window (only the points count) | Phase A |
| FINAL ROUND banner appears; the score to beat changes | Phase A |
| Leader crown and gold plate move to another seat | Phase A |
| Out of Purgatory: the freeing die gets a gold ring, nothing moves | Phase A |
| Rows dim or light when an ability is used or armed | Phase A |
| Hubris or Glance armed: the bottom button changes label | Phase A |
| Lethargic or Armed status appears under a window | Phase A |
| A lent die goes back at the end of a turn: it vanishes; a line on the pass page | Phase B |
| Sin pick: a tapped window gets a gold frame; Take relabels | Phase B |
| Player count changed on the setup card | Phase B |
| Copy log label becomes Copied | Phase B |
| Grasp: a copy chosen | Phase A |


## 5. Sound and haptics

Step 1 plays no sound and no haptic anywhere: ui/table_screen.gd has no AudioStreamPlayer and no Input.vibrate_handheld call (both exist only in ui/dice_screen.gd, the old game, which ui/main.gd does not load: ui/main.gd:5).

| Screen | Sound | Haptic | Status |
|---|---|---|---|
| Splash (SC01) | silent | none | NOT COVERED |
| Title / main menu (SC02) | silent | none | Phase B |
| Title / main menu (SC03) | silent | none | Phase B |
| How to play (SC04) | silent | none | Phase B |
| Test notes (SC05) | silent | none | Phase B |
| Match log (SC06) | silent | none | Phase B |
| Setup: How to play + players + Deal/Pick (SC07) | silent | none | Phase B |
| Setup: player count (SC08) | silent | none | Phase B |
| Sin pick (SC09) | silent | none | Phase B |
| Sin pick (SC10) | silent | none | Phase B |
| Sin pick (SC11) | silent | none | Phase B |
| Pass page (SC12) | silent | none | Phase B |
| Test notes (SC13) | silent | none | Phase B |
| Turn screen (SC14) | silent | none | Phase A |
| Turn screen (SC15) | silent | none | Phase A |
| Turn screen (SC16) | silent | none | Phase A |
| Turn screen (SC17) | silent | none | Phase A |
| Turn screen / Feast (SC18) | silent | none | Phase A |
| Turn screen / Feast (SC19) | silent | none | Phase A |
| Turn screen / Voracious Bite (SC20) | silent | none | Phase A |
| Turn screen / Voracious Bite (SC21) | silent | none | Phase A |
| Pass page (SC22) | silent | none | Phase B |
| Turn screen (SC23) | silent | none | Phase A |
| Turn screen / Vengeful Strike (SC24) | silent | none | Phase A |
| Turn screen / Vengeful Strike (SC25) | silent | none | Phase A |
| Turn screen / Vengeful Strike (SC26) | silent | none | Phase A |
| Turn screen / Cut a Deal (SC27) | silent | none | Phase A |
| Turn screen (SC28) | silent | none | Phase A |
| Turn screen / Hubris (SC29) | silent | none | Phase A |
| Turn screen / Hubris (SC30) | silent | none | Phase A |
| Turn screen / Green-Eyed Glance (SC31) | silent | none | Phase A |
| Turn screen / Superiority (SC32) | silent | none | Phase A |
| Turn screen / Lethargic Aura (SC33) | silent | none | Phase A |
| Turn screen (SC34) | silent | none | Phase A |
| Turn screen / Whisper of Desire (SC35) | silent | none | Phase A |
| Turn screen / Whisper of Desire (SC36) | silent | none | Phase A |
| Turn screen / Jealous Grasp (SC37) | silent | none | Phase A |
| Turn screen / Spark of Rage (SC38) | silent | none | Phase A |
| Turn screen / Spark of Rage (SC39) | silent | none | Phase A |
| Turn screen / Spark of Rage (SC40) | silent | none | Phase A |
| Turn screen / Entangling Allure (SC41) | silent | none | Phase A |
| Pass page / Entangling Allure (SC42) | silent | none | Phase B |
| Allure secret pick (SC43) | silent | none | NOT COVERED |
| Pass page / Entangling Allure (SC44) | silent | none | Phase B |
| Turn screen / Entangling Allure (SC45) | silent | none | Phase A |
| Turn screen / Entangling Allure (SC46) | silent | none | Phase A |
| Allure at 2 players (SC47) | silent | none | NOT COVERED |
| Turn screen / Purgatory (SC48) | silent | none | Phase A |
| Turn screen / Purgatory (SC49) | silent | none | Phase A |
| Turn screen / Purgatory (SC65) | silent | none | Phase A |
| Turn screen / final round (SC50) | silent | none | Phase A |
| Turn screen (SC51) | silent | none | Phase A |
| Turn screen (SC52) | silent | none | Phase A |
| Sin card (SC53) | silent | none | Phase B |
| Menu (SC54) | silent | none | NOT COVERED |
| Match log (SC55) | silent | none | Phase B |
| Match log (SC64) | silent | none | Phase B |
| How to play (SC56) | silent | none | Phase B |
| Confirm (SC57) | silent | none | Phase B |
| Confirm (SC58) | silent | none | Phase B |
| Confirm (SC59) | silent | none | Phase B |
| Win screen (SC60) | silent | none | Phase B |
| Win screen (SC61) | silent | none | Phase B |
| Turn screen (SC62) | silent | none | Phase A |
| Turn screen (SC63) | silent | none | Phase A |

| Player action | Sound | Haptic | Status |
|---|---|---|---|
| Play | silent | none | NOT COVERED |
| tap a button (any) | silent | none | NOT COVERED |
| choose player count | silent | none | NOT COVERED |
| Deal them out | silent | none | NOT COVERED |
| pick a Sin / Take | silent | none | NOT COVERED |
| pass the phone (I'm Player n) | silent | none | NOT COVERED |
| Roll | silent | none | NOT COVERED |
| dice land | silent | none | NOT COVERED |
| score / points change | silent | none | NOT COVERED |
| Buy a die | silent | none | NOT COVERED |
| arm an ability | silent | none | NOT COVERED |
| Cancel | silent | none | NOT COVERED |
| fire on a target | silent | none | NOT COVERED |
| Strike/Deal choice | silent | none | NOT COVERED |
| die flies (lent, taken, to pot, from pot) | silent | none | NOT COVERED |
| Purgatory entry | silent | none | NOT COVERED |
| Purgatory escape | silent | none | NOT COVERED |
| final round starts | silent | none | NOT COVERED |
| win | silent | none | NOT COVERED |
| tie | silent | none | NOT COVERED |
| open a card | silent | none | NOT COVERED |
| close a card | silent | none | NOT COVERED |
| Copy log | silent | none | NOT COVERED |
| secret pick / Lock in | silent | none | NOT COVERED |
| error / off button tapped | silent | none | NOT COVERED |

Audio files in the repo (old game only):

| File | Trigger there | Used by |
|---|---|---|
| assets/audio/press.wav | button press | ui/dice_screen.gd |
| assets/audio/tick.wav | pick a draw count | ui/dice_screen.gd |
| assets/audio/dice_roll.wav | throw | ui/dice_screen.gd |
| assets/audio/die_land.wav | a die lands | ui/dice_screen.gd |
| assets/audio/skull.wav | a skull | ui/dice_screen.gd |
| assets/audio/snuff.wav | a candle snuffed | ui/dice_screen.gd |
| assets/audio/keep.wav | keep a die | ui/dice_screen.gd |
| assets/audio/coin.wav | a mark counted | ui/dice_screen.gd |
| assets/audio/pay_small.wav | small payout | ui/dice_screen.gd |
| assets/audio/pay_big.wav | big payout | ui/dice_screen.gd |
| assets/audio/bust.wav | bust | ui/dice_screen.gd |


## 6. Text shown to a player (font and size as measured, pt)

| Text | Font | Size | Width | Seen on |
|---|---|---|---|---|
| +100 | Cinzel 700 | 31.9 | 375 | SC38, SC40 |
| +100 | Cinzel 700 | 42.2 | 393 | SC38, SC40 |
| +140 | Cinzel 700 | 31.9 | 375 | SC33, SC34 |
| +140 | Cinzel 700 | 42.2 | 393 | SC33, SC34 |
| +150 | Cinzel 700 | 31.9 | 375 | SC15, SC16, SC17, SC18, SC20, SC27, SC28, SC37, SC50, SC54, SC57, SC58, SC59, SC62, SC63 |
| +150 | Cinzel 700 | 42.2 | 393 | SC15, SC16, SC17, SC18, SC20, SC27, SC28, SC37, SC50, SC54, SC57, SC58, SC59, SC62, SC63 |
| +160 | Cinzel 700 | 31.9 | 375 | SC32 |
| +160 | Cinzel 700 | 42.2 | 393 | SC32 |
| +170 | Cinzel 700 | 31.9 | 375 | SC24, SC25 |
| +170 | Cinzel 700 | 42.2 | 393 | SC24, SC25 |
| +200 | Cinzel 700 | 31.9 | 375 | SC41, SC45 |
| +200 | Cinzel 700 | 42.2 | 393 | SC41, SC45 |
| +210 | Cinzel 700 | 31.9 | 375 | SC51 |
| +210 | Cinzel 700 | 42.2 | 393 | SC51 |
| +300 | Cinzel 700 | 31.9 | 375 | SC52 |
| +300 | Cinzel 700 | 42.2 | 393 | SC52 |
| +50: your 1 for 5 | EBGaramond | 16.0 | 375 | SC36 |
| +50: your 1 for 5 | EBGaramond | 16.0 | 393 | SC36 |
| +60: your 1 for 6 | EBGaramond | 16.0 | 375 | SC36 |
| +60: your 1 for 6 | EBGaramond | 16.0 | 393 | SC36 |
| +80 | Cinzel 700 | 31.9 | 375 | SC39 |
| +80 | Cinzel 700 | 42.2 | 393 | SC39 |
| +90 | EBGaramond | 16.0 | 375 | SC18 |
| +90 | EBGaramond | 16.0 | 393 | SC18 |
| +90, your 4 goes to the pot | EBGaramond | 16.0 | 375 | SC15, SC16, SC17, SC37, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| +90, your 4 goes to the pot | EBGaramond | 16.0 | 393 | SC15, SC16, SC17, SC37, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| -10: 2 who share a number | EBGaramond | 16.0 | 375 | SC38, SC39 |
| -10: 2 who share a number | EBGaramond | 16.0 | 393 | SC38, SC39 |
| -20 | Cinzel 700 | 29.9 | 375 | SC21 |
| -20 | Cinzel 700 | 30.2 | 393 | SC21 |
| -50 or a die | EBGaramond | 16.0 | 375 | SC24 |
| -50 or a die | EBGaramond | 16.0 | 393 | SC24 |
| -50, 10 dice next turn | EBGaramond | 16.0 | 375 | SC52 |
| -50, 10 dice next turn | EBGaramond | 16.0 | 393 | SC52 |
| -50, 4 dice next turn | EBGaramond | 16.0 | 375 | SC34, SC38, SC39, SC62, SC63 |
| -50, 4 dice next turn | EBGaramond | 16.0 | 393 | SC34, SC38, SC39, SC62, SC63 |
| -50, 5 dice next turn | EBGaramond | 16.0 | 375 | SC19, SC26, SC28 |
| -50, 5 dice next turn | EBGaramond | 16.0 | 393 | SC19, SC26, SC28 |
| -50, 6 dice next turn | EBGaramond | 16.0 | 375 | SC15, SC21, SC50, SC54, SC57, SC58, SC59 |
| -50, 6 dice next turn | EBGaramond | 16.0 | 393 | SC15, SC21, SC50, SC54, SC57, SC58, SC59 |
| -50, 7 dice next turn | EBGaramond | 16.0 | 375 | SC46, SC51 |
| -50, 7 dice next turn | EBGaramond | 16.0 | 393 | SC46, SC51 |
| 0.30.0: new layout. Play 4 players passing one phone, with Greed, Gluttony, Envy and Pride. / - Abilities now happen on the turn screen: tap the ability, then tap a window. Could you tell what it would do before you fired it? / - The pot is in the top bar. Did you see dice travel to and from it? / - Purgatory: was it clear why you went in and how to get out? / - A borrowed die is blue. Did you know whose it was and when it goes back? / - Strike and Deal: the picked player taps their choice on their own window. Any wrong taps? / - Spark and Feast now choose the die for you. Did you ever want to choose it yourself? / - Sin pick screen and card wording: anything unclear? / - Balance: does Greed run away? Are Gluttony or Envy dead? Is Hubris worth calling? Is a die at 50 a real choice? / - Tell us the match length and whether the phone was passed or laid flat. | EBGaramond | 16.3 | 375 | SC13 |
| 0.30.0: new layout. Play 4 players passing one phone, with Greed, Gluttony, Envy and Pride. / - Abilities now happen on the turn screen: tap the ability, then tap a window. Could you tell what it would do before you fired it? / - The pot is in the top bar. Did you see dice travel to and from it? / - Purgatory: was it clear why you went in and how to get out? / - A borrowed die is blue. Did you know whose it was and when it goes back? / - Strike and Deal: the picked player taps their choice on their own window. Any wrong taps? / - Spark and Feast now choose the die for you. Did you ever want to choose it yourself? / - Sin pick screen and card wording: anything unclear? / - Balance: does Greed run away? Are Gluttony or Envy dead? Is Hubris worth calling? Is a die at 50 a real choice? / - Tell us the match length and whether the phone was passed or laid flat. | EBGaramond | 17.1 | 393 | SC13 |
| 1 die out | EBGaramond | 16.0 | 375 | SC26, SC28 |
| 1 die out | EBGaramond | 16.0 | 393 | SC26, SC28 |
| 1 turn | EBGaramond | 16.0 | 375 | SC27 |
| 1 turn | EBGaramond | 16.0 | 393 | SC27 |
| 10, from 350 points | EBGaramond | 15.3 | 375 | SC10 |
| 10, from 350 points | EBGaramond | 16.0 | 393 | SC10 |
| 1010 | Cinzel 700 | 13.5 | 375 | SC50 |
| 1010 | Cinzel 700 | 14.9 | 393 | SC50 |
| 1050 | Cinzel 700 | 13.5 | 375 | SC61 |
| 1050 | Cinzel 700 | 31.9 | 375 | SC61 |
| 1050 | Cinzel 700 | 14.9 | 393 | SC61 |
| 1050 | Cinzel 700 | 42.2 | 393 | SC61 |
| 1090 | Cinzel 700 | 31.9 | 375 | SC60 |
| 1090 | Cinzel 700 | 42.2 | 393 | SC60 |
| 2 turns | EBGaramond | 16.0 | 375 | SC25 |
| 2 turns | EBGaramond | 16.0 | 393 | SC25 |
| 3 dice ready | EBGaramond | 17.0 | 375 | SC14, SC23 |
| 3 dice ready | EBGaramond | 17.1 | 393 | SC14, SC23 |
| 5 dice ready | EBGaramond | 17.0 | 375 | SC29, SC30, SC31 |
| 5 dice ready | EBGaramond | 17.1 | 393 | SC29, SC30, SC31 |
| 610 | Cinzel 700 | 13.5 | 375 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC27, SC31, SC32, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC65 |
| 610 | Cinzel 700 | 14.9 | 393 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC27, SC31, SC32, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC65 |
| 610 → 750 · Slow Drip: 40 more. | EBGaramond | 17.0 | 375 | SC33, SC34 |
| 610 → 750 · Slow Drip: 40 more. | EBGaramond | 17.1 | 393 | SC33, SC34 |
| 610 → 760 | EBGaramond | 17.0 | 375 | SC28 |
| 610 → 760 | EBGaramond | 17.1 | 393 | SC28 |
| 610 → 780 | EBGaramond | 17.0 | 375 | SC24, SC25 |
| 610 → 780 | EBGaramond | 17.1 | 393 | SC24, SC25 |
| 630 | Cinzel 700 | 13.5 | 375 | SC24, SC25, SC26, SC28, SC29, SC30, SC32, SC33, SC34, SC35, SC36, SC38, SC39, SC40, SC48, SC60, SC61 |
| 630 | Cinzel 700 | 31.9 | 375 | SC31, SC49, SC65 |
| 630 | Cinzel 700 | 14.9 | 393 | SC24, SC25, SC26, SC28, SC29, SC30, SC32, SC33, SC34, SC35, SC36, SC38, SC39, SC40, SC48, SC60, SC61 |
| 630 | Cinzel 700 | 42.2 | 393 | SC31, SC49, SC65 |
| 630 → 730 | EBGaramond | 17.0 | 375 | SC16 |
| 630 → 730 | EBGaramond | 17.1 | 393 | SC16 |
| 630 → 780 | EBGaramond | 17.0 | 375 | SC15, SC17, SC18, SC20, SC27, SC37, SC50, SC54, SC57, SC58, SC59, SC62, SC63 |
| 630 → 780 | EBGaramond | 17.1 | 393 | SC15, SC17, SC18, SC20, SC27, SC37, SC50, SC54, SC57, SC58, SC59, SC62, SC63 |
| 630 → 830 | EBGaramond | 17.0 | 375 | SC41, SC45 |
| 630 → 830 | EBGaramond | 17.1 | 393 | SC41, SC45 |
| 630 → 840 | EBGaramond | 17.0 | 375 | SC51 |
| 630 → 840 | EBGaramond | 17.1 | 393 | SC51 |
| 630 → 930 | EBGaramond | 17.0 | 375 | SC52 |
| 630 → 930 | EBGaramond | 17.1 | 393 | SC52 |
| 640 | Cinzel 700 | 13.5 | 375 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC24, SC25, SC26, SC27, SC28, SC31, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC65 |
| 640 | Cinzel 700 | 31.9 | 375 | SC29, SC30 |
| 640 | Cinzel 700 | 14.9 | 393 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC24, SC25, SC26, SC27, SC28, SC31, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC65 |
| 640 | Cinzel 700 | 42.2 | 393 | SC29, SC30 |
| 640 → 800 | EBGaramond | 17.0 | 375 | SC32 |
| 640 → 800 | EBGaramond | 17.1 | 393 | SC32 |
| 640, no score this turn | EBGaramond | 17.0 | 375 | SC48 |
| 640, no score this turn | EBGaramond | 17.1 | 393 | SC48 |
| 780 | Cinzel 700 | 31.9 | 375 | SC26 |
| 780 | Cinzel 700 | 13.5 | 375 | SC29, SC30, SC48 |
| 780 | Cinzel 700 | 42.2 | 393 | SC26 |
| 780 | Cinzel 700 | 14.9 | 393 | SC29, SC30, SC48 |
| 800 | Cinzel 700 | 31.9 | 375 | SC21 |
| 800 | Cinzel 700 | 13.5 | 375 | SC23 |
| 800 | Cinzel 700 | 42.2 | 393 | SC21 |
| 800 | Cinzel 700 | 14.9 | 393 | SC23 |
| 810 | Cinzel 700 | 13.5 | 375 | SC21 |
| 810 | Cinzel 700 | 31.9 | 375 | SC23 |
| 810 | Cinzel 700 | 14.9 | 393 | SC21 |
| 810 | Cinzel 700 | 42.2 | 393 | SC23 |
| 820 | Cinzel 700 | 31.9 | 375 | SC46 |
| 820 | Cinzel 700 | 42.2 | 393 | SC46 |
| 830 | Cinzel 700 | 13.5 | 375 | SC15, SC16, SC17, SC18, SC19, SC20, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC37, SC41, SC45, SC46, SC48, SC49, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| 830 | Cinzel 700 | 31.9 | 375 | SC35, SC36 |
| 830 | Cinzel 700 | 14.9 | 393 | SC15, SC16, SC17, SC18, SC19, SC20, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC37, SC41, SC45, SC46, SC48, SC49, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| 830 | Cinzel 700 | 42.2 | 393 | SC35, SC36 |
| 830 → 910 | EBGaramond | 17.0 | 375 | SC39 |
| 830 → 910 | EBGaramond | 17.1 | 393 | SC39 |
| 830 → 930 | EBGaramond | 17.0 | 375 | SC38, SC40 |
| 830 → 930 | EBGaramond | 17.1 | 393 | SC38, SC40 |
| 870 | Cinzel 700 | 31.9 | 375 | SC19 |
| 870 | Cinzel 700 | 42.2 | 393 | SC19 |
| After rolling you can buy one die a turn for 50. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| After rolling you can buy one die a turn for 50. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| After your roll | EBGaramond | 16.0 | 375 | SC14, SC23, SC29, SC35 |
| After your roll | EBGaramond | 16.0 | 393 | SC14, SC23, SC29, SC35 |
| Allure is armed | EBGaramond | 16.0 | 375 | SC41, SC45 |
| Allure is armed | EBGaramond | 16.0 | 393 | SC41, SC45 |
| Always on. When another player buys a die, 20 of its price goes to you. | EBGaramond | 16.3 | 375 | SC10 |
| Always on. When another player buys a die, 20 of its price goes to you. | EBGaramond | 17.1 | 393 | SC10 |
| Always on: +20 a buy | EBGaramond | 16.0 | 375 | SC27 |
| Always on: +20 a buy | EBGaramond | 16.0 | 393 | SC27 |
| Always on: +40 under 120 | EBGaramond | 16.0 | 375 | SC33, SC34 |
| Always on: +40 under 120 | EBGaramond | 16.0 | 393 | SC33, SC34 |
| Armed | EBGaramond | 16.0 | 375 | SC15, SC16, SC17, SC18, SC19, SC21, SC23, SC25, SC26, SC28, SC38, SC39, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60 |
| Armed | EBGaramond | 16.0 | 393 | SC15, SC16, SC17, SC18, SC19, SC21, SC23, SC25, SC26, SC28, SC38, SC39, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60 |
| Armed: -20 | EBGaramond | 16.0 | 375 | SC20, SC24, SC40 |
| Armed: -20 | EBGaramond | 16.0 | 393 | SC20, SC24, SC40 |
| Aura is armed | EBGaramond | 16.0 | 375 | SC33 |
| Aura is armed | EBGaramond | 16.0 | 393 | SC33 |
| Back | Cinzel 700 | 13.5 | 375 | SC09, SC10, SC11 |
| Back | Cinzel 700 | 14.2 | 393 | SC09, SC10, SC11 |
| Back to Sin selection | Cinzel 700 | 13.9 | 375 | SC54 |
| Back to Sin selection | Cinzel 700 | 14.6 | 393 | SC54 |
| Back to Sin selection? | Cinzel 600 | 18.8 | 375 | SC58 |
| Back to Sin selection? | Cinzel 600 | 19.6 | 393 | SC58 |
| Back to the main menu? | Cinzel 600 | 18.8 | 375 | SC59 |
| Back to the main menu? | Cinzel 600 | 19.6 | 393 | SC59 |
| Beat 170 and the roll scores 80 more; fail and it scores 0. | EBGaramond | 17.0 | 375 | SC30 |
| Beat 170 and the roll scores 80 more; fail and it scores 0. | EBGaramond | 17.1 | 393 | SC30 |
| Beat 170: about 19%, +80 or 0 | EBGaramond | 16.0 | 375 | SC29 |
| Beat 170: about 19%, +80 or 0 | EBGaramond | 16.0 | 393 | SC29 |
| Beat 170: about 19%. Win: +80. Lose: 0. | EBGaramond | 16.0 | 375 | SC30 |
| Beat 170: about 19%. Win: +80. Lose: 0. | EBGaramond | 16.0 | 393 | SC30 |
| Beat 50: about 63%, +80 or 0 | EBGaramond | 16.0 | 375 | SC14 |
| Beat 50: about 63%, +80 or 0 | EBGaramond | 16.0 | 393 | SC14 |
| Before scoring | EBGaramond | 16.0 | 375 | SC23, SC38, SC39, SC46 |
| Before scoring | EBGaramond | 16.0 | 393 | SC23, SC38, SC39, SC46 |
| Bite is armed | EBGaramond | 16.0 | 375 | SC20 |
| Bite is armed | EBGaramond | 16.0 | 393 | SC20 |
| Both picked a 4: tap whose die you keep. | EBGaramond | 17.0 | 375 | SC45 |
| Both picked a 4: tap whose die you keep. | EBGaramond | 17.1 | 393 | SC45 |
| Both picks are in. Hand the phone back. | EBGaramond | 17.0 | 375 | SC44 |
| Both picks are in. Hand the phone back. | EBGaramond | 17.1 | 393 | SC44 |
| Bought this turn | EBGaramond | 16.0 | 375 | SC16 |
| Bought this turn | EBGaramond | 16.0 | 393 | SC16 |
| Buy a die | Cinzel 700 | 14.9 | 375 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC38, SC39, SC40, SC41, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Buy a die | Cinzel 700 | 15.3 | 393 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC38, SC39, SC40, SC41, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Cancel | Cinzel 700 | 14.9 | 375 | SC18, SC20, SC24, SC25, SC27, SC30, SC31, SC32, SC33, SC36, SC37, SC41, SC45, SC47 |
| Cancel | Cinzel 700 | 12.2 | 375 | SC40 |
| Cancel | Cinzel 700 | 15.3 | 393 | SC18, SC20, SC24, SC25, SC27, SC30, SC31, SC32, SC33, SC36, SC37, SC41, SC45, SC47 |
| Cancel | Cinzel 700 | 12.0 | 393 | SC40 |
| Choose the players and the Sins again. The match so far ends here. Its log stays under Last match log until the next match's first roll. | EBGaramond | 13.9 | 375 | SC58 |
| Choose the players and the Sins again. The match so far ends here. Its log stays under Last match log until the next match's first roll. | EBGaramond | 14.6 | 393 | SC58 |
| Choosing | EBGaramond | 16.0 | 375 | SC25, SC27 |
| Choosing | EBGaramond | 16.0 | 393 | SC25, SC27 |
| Close | Cinzel 700 | 13.9 | 375 | SC04, SC06, SC13, SC53, SC54, SC55, SC64 |
| Close | Cinzel 700 | 14.6 | 393 | SC04, SC06, SC13, SC53, SC54, SC55, SC64 |
| Confirm Feast | Cinzel 700 | 14.9 | 375 | SC18 |
| Confirm Feast | Cinzel 700 | 15.3 | 393 | SC18 |
| Confirm or cancel above | Cinzel 700 | 17.0 | 375 | SC18, SC32 |
| Confirm or cancel above | Cinzel 700 | 17.1 | 393 | SC18, SC32 |
| Confirm Superiority | Cinzel 700 | 14.9 | 375 | SC32 |
| Confirm Superiority | Cinzel 700 | 15.3 | 393 | SC32 |
| Copied | Cinzel 700 | 13.9 | 375 | SC64 |
| Copied | Cinzel 700 | 14.6 | 393 | SC64 |
| Copy below | EBGaramond | 16.0 | 375 | SC37 |
| Copy below | EBGaramond | 16.0 | 393 | SC37 |
| Copy Feast | Cinzel 700 | 14.9 | 375 | SC37 |
| Copy Feast | Cinzel 700 | 15.3 | 393 | SC37 |
| Copy log | Cinzel 700 | 13.9 | 375 | SC06, SC55 |
| Copy log | Cinzel 700 | 14.6 | 393 | SC06, SC55 |
| Copy Spark | Cinzel 700 | 14.9 | 375 | SC37 |
| Copy Spark | Cinzel 700 | 15.3 | 393 | SC37 |
| Cut a Deal | Cinzel 700 | 14.2 | 375 | SC10 |
| Cut a Deal | Cinzel 700 | 13.9 | 375 | SC27 |
| Cut a Deal | Cinzel 700 | 14.9 | 393 | SC10 |
| Cut a Deal | Cinzel 700 | 14.2 | 393 | SC27 |
| Cut a Deal is armed | EBGaramond | 16.0 | 375 | SC27 |
| Cut a Deal is armed | EBGaramond | 16.0 | 393 | SC27 |
| Deal them out | Cinzel 700 | 13.9 | 375 | SC07, SC08 |
| Deal them out | Cinzel 700 | 14.6 | 393 | SC07, SC08 |
| die lent | EBGaramond | 16.0 | 375 | SC26 |
| die lent | EBGaramond | 16.0 | 393 | SC26 |
| die taken | EBGaramond | 16.0 | 375 | SC46 |
| die taken | EBGaramond | 16.0 | 393 | SC46 |
| Each Sin has two abilities. Tap a Sin's window to read them. The second opens at 350 points. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| Each Sin has two abilities. Tap a Sin's window to read them. The second opens at 350 points. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| End turn | Cinzel 700 | 17.0 | 375 | SC15, SC16, SC17, SC19, SC21, SC26, SC28, SC34, SC38, SC39, SC46, SC48, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| End turn | Cinzel 700 | 17.1 | 393 | SC15, SC16, SC17, SC19, SC21, SC26, SC28, SC34, SC38, SC39, SC46, SC48, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| Entangling Allure | Cinzel 700 | 14.9 | 375 | SC23, SC35, SC36, SC38, SC39, SC40, SC46 |
| Entangling Allure | Cinzel 700 | 13.9 | 375 | SC41, SC45 |
| ENTANGLING ALLURE | Cinzel 600 | 12.2 | 375 | SC43, SC47 |
| Entangling Allure | Cinzel 700 | 15.3 | 393 | SC23, SC35, SC36, SC38, SC39, SC40, SC46 |
| Entangling Allure | Cinzel 700 | 14.2 | 393 | SC41, SC45 |
| ENTANGLING ALLURE | Cinzel 600 | 12.0 | 393 | SC43, SC47 |
| ENVY | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| Envy | EBGaramond | 17.0 | 375 | SC31, SC37 |
| ENVY | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| Envy · before your roll | EBGaramond | 17.1 | 393 | SC31 |
| Envy · your turn | EBGaramond | 17.1 | 393 | SC37 |
| Every die shows 1, 2 or 3. Next turn, roll at least one 1, 2 or 3 to get out. | EBGaramond | 17.0 | 375 | SC48 |
| Every die shows 1, 2 or 3. Next turn, roll at least one 1, 2 or 3 to get out. | EBGaramond | 17.1 | 393 | SC48 |
| Every move | EBGaramond | 16.0 | 375 | SC60, SC61 |
| Every move | EBGaramond | 16.0 | 393 | SC60, SC61 |
| Every move, newest first. R is the round; in brackets, the change to that player's points and their total. | EBGaramond | 11.8 | 375 | SC06, SC55, SC64 |
| Every move, newest first. R is the round; in brackets, the change to that player's points and their total. | EBGaramond | 12.4 | 393 | SC06, SC55, SC64 |
| Feast | Cinzel 700 | 14.9 | 375 | SC15, SC16, SC17, SC19, SC20, SC21, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Feast | Cinzel 700 | 15.3 | 393 | SC15, SC16, SC17, SC19, SC20, SC21, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Feast is armed | EBGaramond | 16.0 | 375 | SC18 |
| Feast is armed | EBGaramond | 16.0 | 393 | SC18 |
| FINAL ROUND · BEAT 1010 | Cinzel 700 | 13.1 | 393 | SC50 |
| FINAL · BEAT 1010 | Cinzel 700 | 12.8 | 375 | SC50 |
| free | EBGaramond | 15.3 | 375 | SC10 |
| Free | EBGaramond | 16.0 | 375 | SC32 |
| free | EBGaramond | 16.0 | 393 | SC10 |
| Free | EBGaramond | 16.0 | 393 | SC32 |
| Free: take 20 from a player | EBGaramond | 16.0 | 375 | SC15, SC16, SC17, SC50, SC54, SC57, SC58, SC59, SC62, SC63 |
| Free: take 20 from a player | EBGaramond | 16.0 | 393 | SC15, SC16, SC17, SC50, SC54, SC57, SC58, SC59, SC62, SC63 |
| Free: they lose 50 or lend a die | EBGaramond | 16.0 | 375 | SC28 |
| Free: they lose 50 or lend a die | EBGaramond | 16.0 | 393 | SC28 |
| Free: they roll worse, you +10 | EBGaramond | 16.0 | 375 | SC34 |
| Free: they roll worse, you +10 | EBGaramond | 16.0 | 393 | SC34 |
| FROM / P2 | Cinzel 700 | 11.1 | 375 | SC26 |
| FROM / P2 | Cinzel 700 | 10.4 | 375 | SC46 |
| FROM / P2 | Cinzel 700 | 11.3 | 393 | SC26 |
| FROM / P2 | Cinzel 700 | 10.2 | 393 | SC46 |
| Glance is armed | EBGaramond | 16.0 | 375 | SC31 |
| Glance is armed | EBGaramond | 16.0 | 393 | SC31 |
| GLUTTONY | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| Gluttony | EBGaramond | 17.0 | 375 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC49, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| GLUTTONY | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| Gluttony · before your roll | EBGaramond | 17.1 | 393 | SC49, SC65 |
| Gluttony · your last turn | EBGaramond | 17.1 | 393 | SC50 |
| Gluttony · your turn | EBGaramond | 17.1 | 393 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| Got it | Cinzel 700 | 13.9 | 375 | SC56 |
| Got it | Cinzel 700 | 14.6 | 393 | SC56 |
| GREED | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| GREED | Cinzel 700 | 20.8 | 375 | SC10 |
| Greed | EBGaramond | 17.0 | 375 | SC27 |
| GREED | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| GREED | Cinzel 700 | 21.8 | 393 | SC10 |
| Greed · your turn | EBGaramond | 17.1 | 393 | SC27 |
| Green-Eyed Glance | Cinzel 700 | 13.9 | 375 | SC31 |
| Green-Eyed Glance | Cinzel 700 | 14.2 | 393 | SC31 |
| How to play | Cinzel 700 | 13.9 | 375 | SC02, SC03, SC05, SC54 |
| How to play | Cinzel 600 | 25.0 | 375 | SC04, SC07, SC08, SC56 |
| How to play | Cinzel 700 | 14.6 | 393 | SC02, SC03, SC05, SC54 |
| How to play | Cinzel 600 | 26.2 | 393 | SC04, SC07, SC08, SC56 |
| Hubris | Cinzel 700 | 14.9 | 375 | SC14, SC29, SC32, SC48 |
| Hubris | Cinzel 700 | 13.9 | 375 | SC30 |
| Hubris | Cinzel 700 | 15.3 | 393 | SC14, SC29, SC32, SC48 |
| Hubris | Cinzel 700 | 14.2 | 393 | SC30 |
| Hubris is armed | EBGaramond | 16.0 | 375 | SC30 |
| Hubris is armed | EBGaramond | 16.0 | 393 | SC30 |
| I'm Player 1 | Cinzel 700 | 17.0 | 375 | SC12, SC13, SC44 |
| I'm Player 1 | Cinzel 700 | 17.1 | 393 | SC12, SC13, SC44 |
| I'm Player 2 | Cinzel 700 | 17.0 | 375 | SC22, SC42 |
| I'm Player 2 | Cinzel 700 | 17.1 | 393 | SC22, SC42 |
| If every die shows 1, 2 or 3 you are in Purgatory: no score, and your turn ends. On your next turn, one die showing 1, 2 or 3 gets you out. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| If every die shows 1, 2 or 3 you are in Purgatory: no score, and your turn ends. On your next turn, one die showing 1, 2 or 3 gets you out. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| In Purgatory | EBGaramond | 17.0 | 375 | SC49, SC65 |
| In Purgatory | EBGaramond | 16.0 | 375 | SC65 |
| In Purgatory | EBGaramond | 17.1 | 393 | SC49, SC65 |
| In Purgatory | EBGaramond | 16.0 | 393 | SC65 |
| Jealous Grasp | Cinzel 700 | 14.9 | 375 | SC31 |
| Jealous Grasp | Cinzel 700 | 13.9 | 375 | SC37 |
| Jealous Grasp | Cinzel 700 | 15.3 | 393 | SC31 |
| Jealous Grasp | Cinzel 700 | 14.2 | 393 | SC37 |
| Keep playing | Cinzel 700 | 13.9 | 375 | SC57, SC58, SC59 |
| Keep playing | Cinzel 700 | 14.6 | 393 | SC57, SC58, SC59 |
| Keep the screen hidden. Player 2 picks next. | EBGaramond | 17.0 | 375 | SC47 |
| Keep the screen hidden. Player 2 picks next. | EBGaramond | 17.1 | 393 | SC47 |
| Keep the screen hidden. Player 3 picks next. | EBGaramond | 17.0 | 375 | SC43 |
| Keep the screen hidden. Player 3 picks next. | EBGaramond | 17.1 | 393 | SC43 |
| Last match log | Cinzel 700 | 13.9 | 375 | SC03 |
| Last match log | Cinzel 700 | 14.6 | 393 | SC03 |
| Lend a die | Cinzel 700 | 12.2 | 375 | SC25, SC27 |
| Lend a die | Cinzel 700 | 12.0 | 393 | SC25, SC27 |
| Lethargic Aura | Cinzel 700 | 13.9 | 375 | SC33 |
| Lethargic Aura | Cinzel 700 | 14.9 | 375 | SC34 |
| Lethargic Aura | Cinzel 700 | 14.2 | 393 | SC33 |
| Lethargic Aura | Cinzel 700 | 15.3 | 393 | SC34 |
| Lock in the 4 | Cinzel 700 | 17.0 | 375 | SC43 |
| Lock in the 4 | Cinzel 700 | 17.1 | 393 | SC43 |
| Lose 50 | Cinzel 700 | 12.2 | 375 | SC25 |
| Lose 50 | Cinzel 700 | 12.0 | 393 | SC25 |
| LUST | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| Lust | EBGaramond | 17.0 | 375 | SC23, SC35, SC36, SC38, SC39, SC40, SC41, SC45, SC46, SC60 |
| LUST | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| Lust · 810 points | EBGaramond | 17.0 | 375 | SC22 |
| Lust · 810 points | EBGaramond | 17.1 | 393 | SC22 |
| Lust · before your roll | EBGaramond | 17.1 | 393 | SC23 |
| Lust · the winner | EBGaramond | 17.1 | 393 | SC60 |
| Lust · your turn | EBGaramond | 17.1 | 393 | SC35, SC36, SC38, SC39, SC40, SC41, SC45, SC46 |
| Main menu | Cinzel 700 | 13.9 | 375 | SC07, SC08, SC54, SC59 |
| Main menu | EBGaramond | 16.0 | 375 | SC60, SC61 |
| Main menu | Cinzel 700 | 14.6 | 393 | SC07, SC08, SC54, SC59 |
| Main menu | EBGaramond | 16.0 | 393 | SC60, SC61 |
| Match and Lust keeps one of these dice. No match and you two swap them. | EBGaramond | 17.0 | 375 | SC43 |
| Match and Lust keeps one of these dice. No match and you two swap them. | EBGaramond | 17.1 | 393 | SC43 |
| Match and you keep their die. No match and you two swap them. | EBGaramond | 17.0 | 375 | SC47 |
| Match and you keep their die. No match and you two swap them. | EBGaramond | 17.1 | 393 | SC47 |
| Match log | Cinzel 600 | 25.0 | 375 | SC06, SC55, SC64 |
| Match log | Cinzel 700 | 13.9 | 375 | SC54, SC60, SC61 |
| Match log | Cinzel 600 | 26.2 | 393 | SC06, SC55, SC64 |
| Match log | Cinzel 700 | 14.6 | 393 | SC54 |
| Match log | Cinzel 700 | 14.2 | 393 | SC60, SC61 |
| Menu | Cinzel 700 | 13.9 | 375 | SC12, SC13, SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC22, SC23, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC42, SC44, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC63, SC65 |
| Menu | Cinzel 600 | 25.0 | 375 | SC54 |
| Menu | Cinzel 700 | 14.2 | 393 | SC12, SC13, SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC22, SC23, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC42, SC44, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC63, SC65 |
| Menu | Cinzel 600 | 26.2 | 393 | SC54 |
| NEW | Cinzel 700 | 10.4 | 375 | SC16 |
| NEW | Cinzel 700 | 10.2 | 393 | SC16 |
| NEXT / TURN | Cinzel 700 | 11.1 | 375 | SC61 |
| NEXT / TURN | Cinzel 700 | 11.3 | 393 | SC61 |
| No abilities in Purgatory | EBGaramond | 16.0 | 375 | SC48, SC49, SC65 |
| No abilities in Purgatory | EBGaramond | 16.0 | 393 | SC48, SC49, SC65 |
| No buying in Purgatory | EBGaramond | 16.0 | 375 | SC48, SC49, SC65 |
| No buying in Purgatory | EBGaramond | 16.0 | 393 | SC48, SC49, SC65 |
| On your turn, roll all your dice once. A 4, 5 or 6 scores 40, 50 or 60. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| On your turn, roll all your dice once. A 4, 5 or 6 scores 40, 50 or 60. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| One ability a turn | EBGaramond | 16.0 | 375 | SC19, SC21, SC26 |
| One ability a turn | EBGaramond | 16.0 | 393 | SC19, SC21, SC26 |
| One ability a turn, before or after you roll. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| One ability a turn, before or after you roll. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| One die shows Player 2's 6. | EBGaramond | 16.0 | 375 | SC31 |
| One die shows Player 2's 6. | EBGaramond | 16.0 | 393 | SC31 |
| One of your dice shows Player 2's 6 and is not rolled. | EBGaramond | 17.0 | 375 | SC31 |
| One of your dice shows Player 2's 6 and is not rolled. | EBGaramond | 17.1 | 393 | SC31 |
| P1 | Cinzel 700 | 11.1 | 375 | SC23, SC24, SC25, SC26, SC28, SC29, SC30, SC32, SC33, SC34, SC35, SC36, SC38, SC39, SC40, SC48, SC60, SC61 |
| P1 | Cinzel 700 | 10.9 | 393 | SC23, SC24, SC25, SC26, SC28, SC29, SC30, SC32, SC33, SC34, SC35, SC36, SC38, SC39, SC40, SC48, SC60, SC61 |
| P2 | Cinzel 700 | 11.1 | 375 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC37, SC41, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC61, SC62, SC63, SC65 |
| P2 | Cinzel 700 | 10.9 | 393 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC37, SC41, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC61, SC62, SC63, SC65 |
| P2 · 1 | Cinzel 700 | 11.1 | 375 | SC28 |
| P2 · 1 | Cinzel 700 | 10.9 | 393 | SC28 |
| P3 | Cinzel 700 | 11.1 | 375 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC27, SC29, SC30, SC31, SC32, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC65 |
| P3 | Cinzel 700 | 10.9 | 393 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC27, SC29, SC30, SC31, SC32, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC65 |
| P4 | Cinzel 700 | 11.1 | 375 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC24, SC25, SC26, SC27, SC28, SC31, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC65 |
| P4 | Cinzel 700 | 10.9 | 393 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC23, SC24, SC25, SC26, SC27, SC28, SC31, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC65 |
| Pass the phone to | EBGaramond | 17.0 | 375 | SC12, SC13, SC22, SC42, SC44 |
| Pass the phone to | EBGaramond | 17.1 | 393 | SC12, SC13, SC22, SC42, SC44 |
| Pay 20, take 20 from a player | EBGaramond | 16.0 | 375 | SC51, SC52 |
| Pay 20, take 20 from a player | EBGaramond | 16.0 | 393 | SC51, SC52 |
| Pay 50 | Cinzel 700 | 12.2 | 375 | SC27 |
| Pay 50 | Cinzel 700 | 12.0 | 393 | SC27 |
| Pick 1 of your dice in secret. | EBGaramond | 17.0 | 375 | SC43, SC47 |
| Pick 1 of your dice in secret. | EBGaramond | 17.1 | 393 | SC43, SC47 |
| Pick a die | Cinzel 700 | 17.0 | 375 | SC47 |
| Pick a die | Cinzel 700 | 17.1 | 393 | SC47 |
| Pick again | EBGaramond | 16.0 | 375 | SC60, SC61 |
| Pick again | EBGaramond | 16.0 | 393 | SC60, SC61 |
| Pick Sins | Cinzel 700 | 13.9 | 375 | SC07, SC08 |
| Pick Sins | Cinzel 700 | 14.6 | 393 | SC07, SC08 |
| Pick what to copy | Cinzel 700 | 17.0 | 375 | SC37 |
| Pick what to copy | Cinzel 700 | 17.1 | 393 | SC37 |
| Pick what to copy, for 20: it works as it does for its owner. | EBGaramond | 17.0 | 375 | SC37 |
| Pick what to copy, for 20: it works as it does for its owner. | EBGaramond | 17.1 | 393 | SC37 |
| Picked | EBGaramond | 16.0 | 375 | SC41 |
| Picked | EBGaramond | 16.0 | 393 | SC41 |
| Play | Cinzel 700 | 13.9 | 375 | SC02, SC03, SC05 |
| Play | Cinzel 700 | 14.6 | 393 | SC02, SC03, SC05 |
| Player 1 | EBGaramond | 16.0 | 375 | SC11 |
| Player 1 | Cinzel 700 | 34.0 | 375 | SC12, SC13, SC44 |
| Player 1 | Cinzel 700 | 20.1 | 375 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC27, SC31, SC37, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Player 1 | Cinzel 600 | 24.0 | 375 | SC47 |
| Player 1 | EBGaramond | 16.0 | 393 | SC11 |
| Player 1 | Cinzel 700 | 34.2 | 393 | SC12, SC13, SC44 |
| Player 1 | Cinzel 700 | 20.0 | 393 | SC14, SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC27, SC31, SC37, SC41, SC45, SC46, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Player 1 | Cinzel 600 | 24.0 | 393 | SC47 |
| Player 1 used Entangling Allure. Your pick is secret: keep the screen to yourself. | EBGaramond | 17.0 | 375 | SC42 |
| Player 1 used Entangling Allure. Your pick is secret: keep the screen to yourself. | EBGaramond | 17.1 | 393 | SC42 |
| PLAYER 1 · PICK YOUR SIN | Cinzel 600 | 14.6 | 375 | SC09, SC10 |
| PLAYER 1 · PICK YOUR SIN | Cinzel 600 | 15.3 | 393 | SC09, SC10 |
| Player 2 | Cinzel 700 | 34.0 | 375 | SC22, SC42 |
| Player 2 | Cinzel 700 | 20.1 | 375 | SC23, SC35, SC36, SC38, SC39, SC40, SC60 |
| Player 2 | Cinzel 600 | 24.0 | 375 | SC43 |
| Player 2 | Cinzel 700 | 34.2 | 393 | SC22, SC42 |
| Player 2 | Cinzel 700 | 20.0 | 393 | SC23, SC35, SC36, SC38, SC39, SC40, SC60 |
| Player 2 | Cinzel 600 | 24.0 | 393 | SC43 |
| Player 2 chooses on their window | Cinzel 700 | 17.0 | 375 | SC25 |
| Player 2 chooses on their window | Cinzel 700 | 17.1 | 393 | SC25 |
| Player 2 chooses on their window: lose 50, or lend you a die for your next 2 turns. | EBGaramond | 17.0 | 375 | SC25 |
| Player 2 chooses on their window: lose 50, or lend you a die for your next 2 turns. | EBGaramond | 17.1 | 393 | SC25 |
| Player 2 gave a die for 2 full rounds. | EBGaramond | 17.0 | 375 | SC26 |
| Player 2 gave a die for 2 full rounds. | EBGaramond | 17.1 | 393 | SC26 |
| Player 2 wins with 1090, the highest score of 1000 or more. | EBGaramond | 17.0 | 375 | SC60 |
| Player 2 wins with 1090, the highest score of 1000 or more. | EBGaramond | 17.1 | 393 | SC60 |
| PLAYER 2 · PICK YOUR SIN | Cinzel 600 | 14.6 | 375 | SC11 |
| PLAYER 2 · PICK YOUR SIN | Cinzel 600 | 15.3 | 393 | SC11 |
| Player 2's dice | Cinzel 700 | 13.9 | 375 | SC47 |
| Player 2's dice | Cinzel 700 | 14.2 | 393 | SC47 |
| Player 2: Lust | Cinzel 600 | 25.0 | 375 | SC53 |
| Player 2: Lust | Cinzel 600 | 26.2 | 393 | SC53 |
| Player 3 | Cinzel 700 | 20.1 | 375 | SC24, SC25, SC26, SC28, SC33, SC34 |
| Player 3 | Cinzel 700 | 20.0 | 393 | SC24, SC25, SC26, SC28, SC33, SC34 |
| Player 3 chooses on their window | Cinzel 700 | 17.0 | 375 | SC27 |
| Player 3 chooses on their window | Cinzel 700 | 17.1 | 393 | SC27 |
| Player 3 chooses on their window: pay you 50, or lend you a die for your next turn. | EBGaramond | 17.0 | 375 | SC27 |
| Player 3 chooses on their window: pay you 50, or lend you a die for your next turn. | EBGaramond | 17.1 | 393 | SC27 |
| Player 3 is using Spark | EBGaramond | 16.0 | 375 | SC40 |
| Player 3 is using Spark | EBGaramond | 16.0 | 393 | SC40 |
| Player 3's dice | Cinzel 700 | 13.9 | 375 | SC43 |
| Player 3's dice | Cinzel 700 | 14.2 | 393 | SC43 |
| Player 3: tap a window with a 5 or 6. | EBGaramond | 17.0 | 375 | SC40 |
| Player 3: tap a window with a 5 or 6. | EBGaramond | 17.1 | 393 | SC40 |
| Player 4 | Cinzel 700 | 20.1 | 375 | SC29, SC30, SC32, SC48, SC61 |
| Player 4 | Cinzel 700 | 20.0 | 393 | SC29, SC30, SC32, SC48, SC61 |
| Player 4 wins with 1050, the highest score of 1000 or more. A tie goes to the later player. | EBGaramond | 17.0 | 375 | SC61 |
| Player 4 wins with 1050, the highest score of 1000 or more. A tie goes to the later player. | EBGaramond | 17.1 | 393 | SC61 |
| Players | Cinzel 600 | 16.7 | 375 | SC07, SC08 |
| Players | Cinzel 600 | 17.5 | 393 | SC07, SC08 |
| POT 0 | Cinzel 700 | 13.9 | 375 | SC17 |
| POT 0 | Cinzel 700 | 14.2 | 393 | SC17 |
| POT 5 | Cinzel 700 | 13.9 | 375 | SC16 |
| POT 5 | Cinzel 700 | 14.2 | 393 | SC16 |
| POT 6 | Cinzel 700 | 13.9 | 375 | SC12, SC13, SC14, SC15, SC18, SC20, SC21, SC22, SC23, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC42, SC44, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC63, SC65 |
| POT 6 | Cinzel 700 | 14.2 | 393 | SC12, SC13, SC14, SC15, SC18, SC20, SC21, SC22, SC23, SC24, SC25, SC26, SC27, SC28, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC42, SC44, SC45, SC46, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC63, SC65 |
| POT 7 | Cinzel 700 | 13.9 | 375 | SC19 |
| POT 7 | Cinzel 700 | 14.2 | 393 | SC19 |
| PRIDE | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| Pride | EBGaramond | 17.0 | 375 | SC14, SC29, SC30, SC32, SC48, SC61 |
| PRIDE | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| Pride · 0 points | EBGaramond | 17.0 | 375 | SC12, SC13 |
| Pride · 0 points | EBGaramond | 17.1 | 393 | SC12, SC13 |
| Pride · before your roll | EBGaramond | 17.1 | 393 | SC14, SC29, SC30 |
| Pride · the winner | EBGaramond | 17.1 | 393 | SC61 |
| Pride · your turn | EBGaramond | 17.1 | 393 | SC32, SC48 |
| PURGATORY | Cinzel 700 | 26.0 | 375 | SC48 |
| PURGATORY | Cinzel 700 | 26.2 | 393 | SC48 |
| R4 Player 1 (Gluttony): rolled 6, 5, 4, 2, 1, scored 150 [+150, total 780] | EBGaramond | 10.4 | 375 | SC06, SC55, SC64 |
| R4 Player 1 (Gluttony): rolled 6, 5, 4, 2, 1, scored 150 [+150, total 780] | EBGaramond | 10.9 | 393 | SC06, SC55, SC64 |
| Reach 1000 and that round is the last: then the highest score of 1000 or more wins. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| Reach 1000 and that round is the last: then the highest score of 1000 or more wins. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| Reroll P1's 6 | EBGaramond | 16.0 | 375 | SC40 |
| Reroll P1's 6 | EBGaramond | 16.0 | 393 | SC40 |
| Reroll P2's 6 | EBGaramond | 16.0 | 375 | SC40 |
| Reroll P2's 6 | EBGaramond | 16.0 | 393 | SC40 |
| Reroll P4's 6 / Wrath -20 | EBGaramond | 16.0 | 375 | SC40 |
| Reroll P4's 6 / Wrath -20 | EBGaramond | 16.0 | 393 | SC40 |
| Restart | Cinzel 700 | 13.9 | 375 | SC57 |
| Restart | Cinzel 700 | 14.6 | 393 | SC57 |
| Restart match | Cinzel 700 | 13.9 | 375 | SC54 |
| Restart match | Cinzel 700 | 17.0 | 375 | SC60, SC61 |
| Restart match | Cinzel 700 | 14.6 | 393 | SC54 |
| Restart match | Cinzel 700 | 17.1 | 393 | SC60, SC61 |
| Restart the match? | Cinzel 600 | 18.8 | 375 | SC57 |
| Restart the match? | Cinzel 600 | 19.6 | 393 | SC57 |
| Roll 3 dice | Cinzel 700 | 17.0 | 375 | SC14, SC23 |
| Roll 3 dice | Cinzel 700 | 17.1 | 393 | SC14, SC23 |
| Roll 5 dice | Cinzel 700 | 17.0 | 375 | SC29 |
| Roll 5 dice | Cinzel 700 | 17.1 | 393 | SC29 |
| Roll at least one 1, 2 or 3 to get out. | EBGaramond | 17.0 | 375 | SC49, SC65 |
| Roll at least one 1, 2 or 3 to get out. | EBGaramond | 17.1 | 393 | SC49, SC65 |
| Roll below | EBGaramond | 16.0 | 375 | SC30 |
| Roll below | EBGaramond | 16.0 | 393 | SC30, SC31 |
| Roll to escape | Cinzel 700 | 17.0 | 375 | SC49, SC65 |
| Roll to escape | Cinzel 700 | 17.1 | 393 | SC49, SC65 |
| Roll with Glance | Cinzel 700 | 17.0 | 375 | SC31 |
| Roll with Glance | Cinzel 700 | 17.1 | 393 | SC31 |
| Roll with Hubris | Cinzel 700 | 17.0 | 375 | SC30 |
| Roll with Hubris | Cinzel 700 | 17.1 | 393 | SC30 |
| Roll your dice. | EBGaramond | 17.0 | 375 | SC14 |
| Roll your dice. | EBGaramond | 17.1 | 393 | SC14 |
| ROUND 1 · TO 1000 | Cinzel 600 | 12.8 | 375 | SC12, SC13, SC14 |
| ROUND 1 · TO 1000 | Cinzel 600 | 13.1 | 393 | SC12, SC13, SC14 |
| ROUND 4 · TO 1000 | Cinzel 600 | 12.8 | 375 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC22, SC23, SC24, SC25, SC26, SC27, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC42, SC44, SC45, SC46, SC48, SC49, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC63, SC65 |
| ROUND 4 · TO 1000 | Cinzel 600 | 13.1 | 393 | SC15, SC16, SC17, SC18, SC19, SC20, SC21, SC22, SC23, SC24, SC25, SC26, SC27, SC29, SC30, SC31, SC32, SC33, SC34, SC35, SC36, SC37, SC38, SC39, SC40, SC41, SC42, SC44, SC45, SC46, SC48, SC49, SC51, SC52, SC54, SC57, SC58, SC59, SC60, SC61, SC62, SC63, SC65 |
| ROUND 5 · TO 1000 | Cinzel 600 | 12.8 | 375 | SC28 |
| ROUND 5 · TO 1000 | Cinzel 600 | 13.1 | 393 | SC28 |
| Same players, same Sins, everyone back to the start. The match so far ends here. Its log stays under Last match log until the next match's first roll. | EBGaramond | 13.9 | 375 | SC57 |
| Same players, same Sins, everyone back to the start. The match so far ends here. Its log stays under Last match log until the next match's first roll. | EBGaramond | 14.6 | 393 | SC57 |
| Score the roll | Cinzel 700 | 17.0 | 375 | SC35 |
| Score the roll | Cinzel 700 | 17.1 | 393 | SC35 |
| Shares a 4 | EBGaramond | 16.0 | 375 | SC41 |
| Shares a 4 | EBGaramond | 16.0 | 393 | SC41 |
| Shares a 6 | EBGaramond | 16.0 | 375 | SC41 |
| Shares a 6 | EBGaramond | 16.0 | 393 | SC41 |
| Sin selection | Cinzel 700 | 13.9 | 375 | SC58 |
| Sin selection | Cinzel 700 | 14.6 | 393 | SC58 |
| Sinners' Gambit | IMFellEnglish-NoDigits | 41.0 | 375 | SC02, SC03, SC05 |
| Sinners' Gambit | IMFellEnglish-NoDigits | 52.4 | 393 | SC02, SC03, SC05 |
| Sinners' Gambit 0.30.0, 4 players, Sins dealt: P1 Gluttony, P2 Lust, P3 Wrath, P4 Pride | EBGaramond | 10.4 | 375 | SC06, SC55, SC64 |
| Sinners' Gambit 0.30.0, 4 players, Sins dealt: P1 Gluttony, P2 Lust, P3 Wrath, P4 Pride | EBGaramond | 10.9 | 393 | SC06, SC55, SC64 |
| Sins | Cinzel 700 | 13.9 | 375 | SC60, SC61 |
| Sins | Cinzel 700 | 14.2 | 393 | SC60, SC61 |
| SLOTH | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| Sloth | EBGaramond | 17.0 | 375 | SC33, SC34 |
| SLOTH | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| Sloth · your turn | EBGaramond | 17.1 | 393 | SC33, SC34 |
| Slow Drip | Cinzel 700 | 14.9 | 375 | SC33, SC34 |
| Slow Drip | Cinzel 700 | 15.3 | 393 | SC33, SC34 |
| Spark | Cinzel 700 | 12.2 | 375 | SC15, SC16, SC17, SC19, SC21, SC23, SC29, SC38, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| Spark | Cinzel 700 | 12.0 | 393 | SC15, SC16, SC17, SC19, SC21, SC23, SC29, SC38, SC48, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63 |
| Spark of Rage | Cinzel 700 | 14.9 | 375 | SC24, SC25, SC26, SC28 |
| Spark of Rage | Cinzel 700 | 15.3 | 393 | SC24, SC25, SC26, SC28 |
| Stole 20 from Player 2. | EBGaramond | 17.0 | 375 | SC21 |
| Stole 20 from Player 2. | EBGaramond | 17.1 | 393 | SC21 |
| Strike is armed | EBGaramond | 16.0 | 375 | SC24, SC25 |
| Strike is armed | EBGaramond | 16.0 | 393 | SC24, SC25 |
| Superiority | Cinzel 700 | 14.9 | 375 | SC14, SC29, SC30, SC48 |
| Superiority | Cinzel 700 | 15.3 | 393 | SC14, SC29, SC30, SC48 |
| Superiority is armed | EBGaramond | 16.0 | 375 | SC32 |
| Superiority is armed | EBGaramond | 16.0 | 393 | SC32 |
| Swap a die before scoring, or score the roll. | EBGaramond | 17.0 | 375 | SC35 |
| Swap a die before scoring, or score the roll. | EBGaramond | 17.1 | 393 | SC35 |
| Swap before scoring | EBGaramond | 17.0 | 375 | SC35, SC36 |
| Swap before scoring | EBGaramond | 17.1 | 393 | SC35, SC36 |
| Take Greed | Cinzel 700 | 13.9 | 375 | SC10 |
| Take Greed | Cinzel 700 | 14.6 | 393 | SC10 |
| Take the 4 | EBGaramond | 16.0 | 375 | SC45 |
| Take the 4 | EBGaramond | 16.0 | 393 | SC45 |
| Talk and make deals. Promises are not binding. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| Talk and make deals. Promises are not binding. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| Tap 1 more window | Cinzel 700 | 17.0 | 375 | SC41 |
| Tap 1 more window | Cinzel 700 | 17.1 | 393 | SC41 |
| Tap a player to take 20 of their points. | EBGaramond | 17.0 | 375 | SC20 |
| Tap a player to take 20 of their points. | EBGaramond | 17.1 | 393 | SC20 |
| Tap a player: next turn they roll one die twice and keep the lower, and you gain 10. | EBGaramond | 17.0 | 375 | SC33 |
| Tap a player: next turn they roll one die twice and keep the lower, and you gain 10. | EBGaramond | 17.1 | 393 | SC33 |
| Tap a player: they lose 50 or lend you a die for your next 2 turns. | EBGaramond | 17.0 | 375 | SC24 |
| Tap a player: they lose 50 or lend you a die for your next 2 turns. | EBGaramond | 17.1 | 393 | SC24 |
| Tap a player: your lowest die swaps for their highest one before your roll is scored. | EBGaramond | 17.0 | 375 | SC36 |
| Tap a player: your lowest die swaps for their highest one before your roll is scored. | EBGaramond | 17.1 | 393 | SC36 |
| Tap a Sin's window to read its two abilities. | EBGaramond | 16.3 | 375 | SC09, SC11 |
| Tap a Sin's window to read its two abilities. | EBGaramond | 17.1 | 393 | SC09, SC11 |
| Tap a window | Cinzel 700 | 13.9 | 375 | SC09, SC11 |
| Tap a window | EBGaramond | 16.0 | 375 | SC20, SC33 |
| Tap a window | Cinzel 700 | 14.6 | 393 | SC09, SC11 |
| Tap a window | EBGaramond | 16.0 | 393 | SC20, SC24, SC33, SC36 |
| Tap a window for Aura | Cinzel 700 | 17.0 | 375 | SC33 |
| Tap a window for Aura | Cinzel 700 | 17.1 | 393 | SC33 |
| Tap a window for Bite | Cinzel 700 | 17.0 | 375 | SC20 |
| Tap a window for Bite | Cinzel 700 | 17.1 | 393 | SC20 |
| Tap a window for Spark | Cinzel 700 | 17.0 | 375 | SC40 |
| Tap a window for Spark | Cinzel 700 | 17.1 | 393 | SC40 |
| Tap a window for Strike | Cinzel 700 | 17.0 | 375 | SC24 |
| Tap a window for Strike | Cinzel 700 | 17.1 | 393 | SC24 |
| Tap a window for Whisper | Cinzel 700 | 17.0 | 375 | SC36 |
| Tap a window for Whisper | Cinzel 700 | 17.1 | 393 | SC36 |
| Tap a window to read it. Pass the phone in seat order. | EBGaramond | 15.3 | 375 | SC09, SC10, SC11 |
| Tap a window to read it. Pass the phone in seat order. | EBGaramond | 16.0 | 393 | SC09, SC10, SC11 |
| Tap two players who share a number: on a secret match you keep one die, else they swap. | EBGaramond | 17.0 | 375 | SC41 |
| Tap two players who share a number: on a secret match you keep one die, else they swap. | EBGaramond | 17.1 | 393 | SC41 |
| Tap whose die you take | Cinzel 700 | 17.0 | 375 | SC45 |
| Tap whose die you take | Cinzel 700 | 17.1 | 393 | SC45 |
| Test notes | Cinzel 700 | 13.5 | 375 | SC02, SC03, SC05 |
| Test notes | Cinzel 700 | 13.9 | 375 | SC12, SC13, SC22, SC42, SC44 |
| Test notes | Cinzel 700 | 18.8 | 375 | SC13 |
| Test notes | Cinzel 700 | 14.2 | 393 | SC02, SC03, SC05, SC12, SC13, SC22, SC42, SC44 |
| Test notes | Cinzel 700 | 19.6 | 393 | SC13 |
| The blue die is Player 2's. It goes back after your next turn. | EBGaramond | 17.0 | 375 | SC28 |
| The blue die is Player 2's. It goes back after your next turn. | EBGaramond | 17.1 | 393 | SC28 |
| The first player to target you loses 20. | EBGaramond | 17.0 | 375 | SC32 |
| The first player to target you loses 20. | EBGaramond | 17.1 | 393 | SC32 |
| The match so far ends here. Its log stays under Last match log until the next match's first roll. | EBGaramond | 13.9 | 375 | SC59 |
| The match so far ends here. Its log stays under Last match log until the next match's first roll. | EBGaramond | 14.6 | 393 | SC59 |
| The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running. | EBGaramond | 16.3 | 375 | SC10 |
| The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running. | EBGaramond | 17.1 | 393 | SC10 |
| The pot is empty | EBGaramond | 16.0 | 375 | SC17 |
| The pot is empty | EBGaramond | 16.0 | 393 | SC17 |
| The Vig | Cinzel 700 | 14.2 | 375 | SC10 |
| The Vig | Cinzel 700 | 14.9 | 375 | SC27 |
| The Vig | Cinzel 700 | 14.9 | 393 | SC10 |
| The Vig | Cinzel 700 | 15.3 | 393 | SC27 |
| Then pass the phone. | EBGaramond | 16.7 | 375 | SC04, SC07, SC08, SC56 |
| Then pass the phone. | EBGaramond | 17.5 | 393 | SC04, SC07, SC08, SC56 |
| They choose | EBGaramond | 16.0 | 375 | SC25, SC27 |
| They choose | EBGaramond | 16.0 | 393 | SC25, SC27 |
| They picked a 4 and a 4. A match: you took the die from Player 2. It cost 10. | EBGaramond | 17.0 | 375 | SC46 |
| They picked a 4 and a 4. A match: you took the die from Player 2. It cost 10. | EBGaramond | 17.1 | 393 | SC46 |
| They reroll their 6 | EBGaramond | 16.0 | 375 | SC28, SC37 |
| They reroll their 6 | EBGaramond | 16.0 | 393 | SC28, SC37 |
| Tier 1, free: Whisper of Desire / Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running. /  / Tier 2, costs 10: Entangling Allure / Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them. /  / Tier 2 opens when you reach 350 points and stays open. One ability on your turn, before or after the roll. No abilities in Purgatory. | EBGaramond | 16.7 | 375 | SC53 |
| Tier 1, free: Whisper of Desire / Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running. /  / Tier 2, costs 10: Entangling Allure / Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them. /  / Tier 2 opens when you reach 350 points and stays open. One ability on your turn, before or after the roll. No abilities in Purgatory. | EBGaramond | 17.5 | 393 | SC53 |
| Used this turn | EBGaramond | 16.0 | 375 | SC19, SC21, SC26, SC46 |
| Used this turn | EBGaramond | 16.0 | 393 | SC19, SC21, SC26, SC46 |
| Vengeful Strike | Cinzel 700 | 13.9 | 375 | SC24, SC25 |
| Vengeful Strike | Cinzel 700 | 14.9 | 375 | SC26, SC28 |
| Vengeful Strike | Cinzel 700 | 14.2 | 393 | SC24, SC25 |
| Vengeful Strike | Cinzel 700 | 15.3 | 393 | SC26, SC28 |
| Version 0.30.0 | EBGaramond | 15.3 | 375 | SC02, SC03, SC05 |
| Version 0.30.0 | EBGaramond | 16.0 | 393 | SC02, SC03, SC05 |
| Voracious Bite | Cinzel 700 | 14.9 | 375 | SC15, SC16, SC17, SC18, SC19, SC21, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Voracious Bite | Cinzel 700 | 13.9 | 375 | SC20 |
| Voracious Bite | Cinzel 700 | 15.3 | 393 | SC15, SC16, SC17, SC18, SC19, SC21, SC49, SC50, SC51, SC52, SC54, SC57, SC58, SC59, SC62, SC63, SC65 |
| Voracious Bite | Cinzel 700 | 14.2 | 393 | SC20 |
| Whisper is armed | EBGaramond | 16.0 | 375 | SC36 |
| Whisper is armed | EBGaramond | 16.0 | 393 | SC36 |
| Whisper of Desire | Cinzel 700 | 14.9 | 375 | SC23, SC35, SC38, SC39, SC40, SC41, SC45, SC46 |
| Whisper of Desire | Cinzel 700 | 13.9 | 375 | SC36 |
| Whisper of Desire | Cinzel 700 | 15.3 | 393 | SC23, SC35, SC38, SC39, SC40, SC41, SC45, SC46 |
| Whisper of Desire | Cinzel 700 | 14.2 | 393 | SC36 |
| Wins with 1050 | EBGaramond | 17.0 | 375 | SC61 |
| Wins with 1050 | EBGaramond | 17.1 | 393 | SC61 |
| Wins with 1090 | EBGaramond | 17.0 | 375 | SC60 |
| Wins with 1090 | EBGaramond | 17.1 | 393 | SC60 |
| WRATH | Cinzel 700 | 12.8 | 375 | SC09, SC10, SC11 |
| Wrath | EBGaramond | 17.0 | 375 | SC24, SC25, SC26, SC28 |
| WRATH | Cinzel 700 | 13.1 | 393 | SC09, SC10, SC11 |
| Wrath · your turn | EBGaramond | 17.1 | 393 | SC24, SC25, SC26, SC28 |
| You +10, P1 slowed | EBGaramond | 16.0 | 375 | SC33 |
| You +10, P1 slowed | EBGaramond | 16.0 | 393 | SC33 |
| You +10, P2 slowed | EBGaramond | 16.0 | 375 | SC33 |
| You +10, P2 slowed | EBGaramond | 16.0 | 393 | SC33 |
| You +10, P4 slowed | EBGaramond | 16.0 | 375 | SC33 |
| You +10, P4 slowed | EBGaramond | 16.0 | 393 | SC33 |
| You +20, P2 -20 | EBGaramond | 16.0 | 375 | SC20 |
| You +20, P2 -20 | EBGaramond | 16.0 | 393 | SC20 |
| You +20, P3 -20 | EBGaramond | 16.0 | 375 | SC20 |
| You +20, P3 -20 | EBGaramond | 16.0 | 393 | SC20 |
| You 0, P4 -20 | EBGaramond | 16.0 | 375 | SC20 |
| You 0, P4 -20 | EBGaramond | 16.0 | 393 | SC20 |
| You need 231 more to win. | EBGaramond | 17.0 | 375 | SC50 |
| You need 231 more to win. | EBGaramond | 17.1 | 393 | SC50 |
| Your 4 goes to the pot for 90. | EBGaramond | 17.0 | 375 | SC18 |
| Your 4 goes to the pot for 90. | EBGaramond | 17.1 | 393 | SC18 |
| Your 4 went to the pot for 90. | EBGaramond | 17.0 | 375 | SC19 |
| Your 4 went to the pot for 90. | EBGaramond | 17.1 | 393 | SC19 |
| your last turn | EBGaramond | 17.0 | 375 | SC50 |
| Your lowest for a higher die | EBGaramond | 16.0 | 375 | SC35 |
| Your lowest for a higher die | EBGaramond | 16.0 | 393 | SC35 |

Text in the code not seen on any captured screen (font and size not measured):

| Where | Text |
|---|---|
| ui/table_screen.gd:126 | Glance +60 |
| ui/table_screen.gd:169 | Restart match? |
| ui/table_screen.gd:342 | no Sin |
| ui/table_screen.gd:371 | , Lethargic Aura (one die rolled twice, the lower kept) |
| ui/table_screen.gd:373 | , out of Purgatory |
| ui/table_screen.gd:375 | , stays in Purgatory |
| ui/table_screen.gd:377 | , into Purgatory |
| ui/table_screen.gd:439 | No clipboard here |
| ui/table_screen.gd:465 | %d dice |
| ui/table_screen.gd:469 | 1 full round |
| ui/table_screen.gd:469 | %d full rounds |
| ui/table_screen.gd:502 | Whisper of Desire refused: %s. %s |
| ui/table_screen.gd:503 |  Whisper of Desire refused some swaps. %s |
| ui/table_screen.gd:516 | You rolled %s. %s showing 1, 2 or 3: you are out of Purgatory, and the roll scores %d. |
| ui/table_screen.gd:518 | You rolled %s. No die showing 1, 2 or 3: you need one. You stay in Purgatory and score nothing. |
| ui/table_screen.gd:520 | You rolled %s. Every die shows 1, 2 or 3: Purgatory. You score 0 and your turn ends. You cannot win while in Purgatory. |
| ui/table_screen.gd:522 | You rolled %s. Every die shows 1, 2 or 3: Purgatory. You score 0 and your turn ends. No buying or abilities until you are out. |
| ui/table_screen.gd:524 | You rolled %s and scored %d. |
| ui/table_screen.gd:526 |  Green-Eyed Glance: the last die is the copied %d, not rolled. |
| ui/table_screen.gd:528 |  Lethargic Aura: your first die was rolled twice and the lower kept. |
| ui/table_screen.gd:530 |  Hubris: it beat %d, so the score includes %d more. |
| ui/table_screen.gd:532 |  Hubris: it did not beat %d, so the roll scores 0. |
| ui/table_screen.gd:534 |  Slow Drip: under %d, so %d more. |
| ui/table_screen.gd:548 | %s used %s on %s: a %d was rerolled and came up %d. |
| ui/table_screen.gd:551 |  %s lost %d. |
| ui/table_screen.gd:553 |  %s gained %d. |
| ui/table_screen.gd:556 | %s used %s on %s, who chose to give a die for %s. |
| ui/table_screen.gd:558 | %s used %s on %s, who chose to lose points: %d lost. |
| ui/table_screen.gd:561 | %s used %s on %s, who chose to give a die for %s. |
| ui/table_screen.gd:563 | %s used %s on %s, who chose to pay %d. |
| ui/table_screen.gd:565 | %s used %s on %s: swapped a %d for their %d. |
| ui/table_screen.gd:570 | %s used %s on %s: %s picked a %d and %s a %d. |
| ui/table_screen.gd:572 | %s used %s on %s and %s: they picked a %d and a %d. |
| ui/table_screen.gd:574 |  No match: the two dice swapped. |
| ui/table_screen.gd:578 |  A match, but no one can go below %d dice: no die taken. |
| ui/table_screen.gd:580 |  A match, but neither can go below %d dice: no die taken. |
| ui/table_screen.gd:582 | %s used %s: one die of the next roll is not rolled and shows %d, copied from %s. |
| ui/table_screen.gd:584 | %s paid for %s. %s |
| ui/table_screen.gd:586 | %s declared %s: beat %d and the roll scores %d more; fail and it is 0. |
| ui/table_screen.gd:588 | %s armed %s: the first player to target them before their next turn loses %d. |
| ui/table_screen.gd:590 | %s used %s: a %d went to the supply for %d points. |
| ui/table_screen.gd:592 | %s used %s on %s: stole %d. |
| ui/table_screen.gd:594 | %s used %s on %s: on their next roll one die is rolled twice and the lower kept. |
| ui/table_screen.gd:596 | %s copied %s: %d more. |
| ui/table_screen.gd:598 |  Superiority: %s lost %d for targeting %s. |
| ui/table_screen.gd:690 | No test notes in this build. |
| ui/table_screen.gd:974 | \n\n%s is free in the final round, and when you are within %d points of the leader and not the leader. |
| ui/table_screen.gd:1001 | You rolled %s. |
| ui/table_screen.gd:1027 | You bought a die for %d. You roll it from your next turn. |
| ui/table_screen.gd:1029 | bought a die for %d |
| ui/table_screen.gd:1034 | The Vig: %s gained %d from the die %s bought. |
| ui/table_screen.gd:1042 | The Vig: gained %d from the die %s bought |
| ui/table_screen.gd:1060 | %s's die went back to them. |
| ui/table_screen.gd:1069 | wins at the end of round %d with %d points |
| ui/table_screen.gd:1071 | tie at %d: the later player wins |
| ui/table_screen.gd:1331 | Nothing happened: %s |
| ui/table_screen.gd:1332 | tried %s: refused. %s |
| ui/table_screen.gd:1336 |  (free) |
| ui/table_screen.gd:1418 | %s's %d was rerolled: it came up %d. |
| ui/table_screen.gd:1421 | %s gave a die for %s. |
| ui/table_screen.gd:1423 | %s chose to %s %d. |
| ui/table_screen.gd:1429 | No match: the two dice swapped. |
| ui/table_screen.gd:1433 | A match, but no die could be taken. |
| ui/table_screen.gd:1435 | Your next roll: one die shows %d, copied from %s. |
| ui/table_screen.gd:1445 | %s's next roll: one die rolled twice, the lower kept. |
| ui/table_screen.gd:1447 | %d more. |
| ui/table_screen.gd:1449 |  Superiority: %d lost for targeting %s. |
| ui/table_screen.gd:1766 | Superiority armed |
| ui/table_screen.gd:1772 | %d die out |
| ui/table_screen.gd:1772 | %d dice out |
| ui/table_screen.gd:1834 | %s · your turn |
| ui/table_screen.gd:1836 | %s · the winner |
| ui/table_screen.gd:1838 | %s · before your roll |
| ui/table_screen.gd:1840 | %s · your last turn |
| ui/table_screen.gd:1861 | %s ready |
| ui/table_screen.gd:1861 | , plus a copied %d |
| ui/table_screen.gd:1871 | %d, no score this turn |
| ui/table_screen.gd:1993 | WINS WITH %d |
| ui/table_screen.gd:1995 | IN PURGATORY |
| ui/table_screen.gd:1998 | %d DICE READY |
| ui/table_screen.gd:1998 |  + COPIED %d |
| ui/table_screen.gd:2000 | SWAP BEFORE SCORING |
| ui/table_screen.gd:2001 | %s THIS ROLL |
| ui/table_screen.gd:2011 | Hubris won: %d more. |
| ui/table_screen.gd:2013 | Hubris lost: the roll scores 0. |
| ui/table_screen.gd:2015 | The copied %d counted. |
| ui/table_screen.gd:2019 | Lethargic: one die rolled twice. |
| ui/table_screen.gd:2021 | Out of Purgatory. |
| ui/table_screen.gd:2023 | No 1, 2 or 3: still in Purgatory. |
| ui/table_screen.gd:2025 | Every die 1 to 3: Purgatory. |
| ui/table_screen.gd:2077 | %d points |
| ui/table_screen.gd:2082 | Copy a %d |
| ui/table_screen.gd:2084 | Before you roll. |
| ui/table_screen.gd:2086 | After your roll. |
| ui/table_screen.gd:2088 | Before scoring. |
| ui/table_screen.gd:2092 | Already used this turn. |
| ui/table_screen.gd:2093 | used this turn |
| ui/table_screen.gd:2095 | one ability a turn |
| ui/table_screen.gd:2099 | No pair |
| ui/table_screen.gd:2104 | Costs  |
| ui/table_screen.gd:2105 | Need %d |
| ui/table_screen.gd:2108 | No other player shows |
| ui/table_screen.gd:2108 | No die higher than |
| ui/table_screen.gd:2109 | No higher die |
| ui/table_screen.gd:2110 | No Tier 1 |
| ui/table_screen.gd:2111 | Nothing to copy |
| ui/table_screen.gd:2112 | No die showing 1, 2 or 3 |
| ui/table_screen.gd:2113 | No low die |
| ui/table_screen.gd:2114 | No die showing 4, 5 or 6 |
| ui/table_screen.gd:2116 | No one can go below |
| ui/table_screen.gd:2117 | 2 dice left |
| ui/table_screen.gd:2118 | Not the same target twice running. |
| ui/table_screen.gd:2119 | Last target |
| ui/table_screen.gd:2120 | Wait for the roll to be scored. |
| ui/table_screen.gd:2121 | After scoring |
| ui/table_screen.gd:2122 | One Tier 1 a turn. |
| ui/table_screen.gd:2122 | One Tier 2 a turn. |
| ui/table_screen.gd:2123 | one ability a turn |
| ui/table_screen.gd:2124 | They do not have |
| ui/table_screen.gd:2124 | They have neither |
| ui/table_screen.gd:2125 | Can't pay |
| ui/table_screen.gd:2126 | They have not rolled yet. |
| ui/table_screen.gd:2127 | No roll yet |
| ui/table_screen.gd:2128 | They share no die value. |
| ui/table_screen.gd:2130 | You scored |
| ui/table_screen.gd:2131 | Scored %d+ |
| ui/table_screen.gd:2132 | Not used this round. |
| ui/table_screen.gd:2133 | Not used |
| ui/table_screen.gd:2134 | Not your turn. |
| ui/table_screen.gd:2135 | Not your turn |
| ui/table_screen.gd:2136 | Already armed. |
| ui/table_screen.gd:2138 | No one has rolled yet. |
| ui/table_screen.gd:2139 | No roll yet |
| ui/table_screen.gd:2140 | Once a round. |
| ui/table_screen.gd:2141 | Once a round |
| ui/table_screen.gd:2142 | Not now |
| ui/table_screen.gd:2147 | %s · %d points%s |
| ui/table_screen.gd:2147 |  · in Purgatory |
| ui/table_screen.gd:2172 |  + copied %d |
| ui/table_screen.gd:2198 | %s wins with %d, the highest score of %d or more. |
| ui/table_screen.gd:2463 | , copying %s |
| ui/table_screen.gd:2473 | %s used Entangling Allure. Your pick is secret: keep the screen to yourself. |
| ui/table_screen.gd:2481 | PASS THE PHONE TO |
| ui/table_screen.gd:2481 | %s used %s on you. Choose one. |
| ui/table_screen.gd:2488 | Give a die |
| ui/table_screen.gd:2488 | 2 dice left |
| ui/table_screen.gd:2518 | %s's dice |
| ui/table_screen.gd:2541 |  %s picks next. |
| ui/table_screen.gd:2558 | Copy a Tier 1 ability used this round. |
| ui/table_screen.gd:2561 | Nothing was used this round. |
| ui/table_screen.gd:2564 | Copy it |
| ui/table_screen.gd:2567 | Pick 1 player. |
| ui/table_screen.gd:2574 | Pick 2 players who share a die value. |
| ui/table_screen.gd:2582 | No match with %s |
| ui/table_screen.gd:2595 | Bright dice are the values they share. |
| ui/table_screen.gd:2597 | Each picks 1 die in secret. |
| ui/table_screen.gd:2597 | Match: you take one of them. |
| ui/table_screen.gd:2597 | No match: they swap dice. |
| ui/table_screen.gd:2600 | Entangle these two |
| ui/table_screen.gd:2608 | PASS THE PHONE BACK TO %s |
| ui/table_screen.gd:2613 | Tap one of your dice showing 4, 5 or 6. |
| ui/table_screen.gd:2621 | Pick a player: your lowest die swaps for their highest. |
| ui/table_screen.gd:2636 | Swap one of your dice for a higher die of another player's. |
| ui/table_screen.gd:2636 | Not if the swap is what takes you to %d. |
| ui/table_screen.gd:2640 | Tap a die showing 5 or 6. |
| ui/table_screen.gd:2665 | FINAL ROUND: on %d, the score to beat |
| ui/table_screen.gd:2665 | the score to beat is now %d |
| ui/table_screen.gd:3093 | No points changed. |
| ui/table_screen.gd:3111 | Continue as %s |
| ui/table_screen.gd:3173 | %s · PICK YOUR SIN |
| ui/table_screen.gd:3246 | Nothing has happened yet. |
| ui/table_screen.gd:3633 | take the %d |
| ui/table_screen.gd:3633 | 2 dice left |
| ui/table_screen.gd:3642 | shares a %d |
| ui/table_screen.gd:3651 | No roll yet |
| ui/table_screen.gd:3687 | reroll P%d's %d |
| ui/table_screen.gd:3770 | %d turns |
| ui/table_screen.gd:3770 | 2 dice left |
| ui/table_screen.gd:3871 | Need %d |
| ui/table_screen.gd:3922 | your lowest for a higher die |
| ui/table_screen.gd:3927 | copy the highest die |
| ui/table_screen.gd:3932 | a free ability |
| ui/table_screen.gd:3937 | first attacker loses %d |
| ui/table_screen.gd:4058 | Tap 2 windows |
| ui/table_screen.gd:4089 | %s chooses on their window |
| ui/table_screen.gd:4161 | Tap a player with a 5 or 6: they reroll it. |
| ui/table_screen.gd:4165 | %s chooses on their window: %s, or lend you a die for %s. |
| ui/table_screen.gd:4189 | %s: tap a window with a 5 or 6. |
| ui/table_screen.gd:4192 | No 1, 2 or 3: still in. |
| ui/table_screen.gd:4204 | after this turn |
| ui/table_screen.gd:4207 | You hold the score to beat. |
| ui/table_screen.gd:4212 | One ability, then end your turn. |
| ui/table_screen.gd:4212 | End your turn. |
| ui/table_screen.gd:4239 | %d MORE |
| ui/table_screen.gd:4288 | %d, from %d points |
| ui/table_screen.gd:4471 | %s is using %s |
| ui/table_screen.gd:4472 | %s is armed |
| game/sins.gd:7 | Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round. |
| game/sins.gd:8 | The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running. |
| game/sins.gd:16 | Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running. |
| game/sins.gd:17 | Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running. |
| game/sins.gd:19 | Declare before you roll. If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50. |
| game/sins.gd:20 | Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20. |
| game/sins.gd:22 | Your lowest 4, 5 or 6 goes to the pot and you gain 90. Not two turns running. |
| game/sins.gd:23 | Steal 20 from a player. Not the same player twice running. |
| game/sins.gd:25 | Always on. When your roll scores under 120 and you are not in Purgatory, gain 40 more. |
| game/sins.gd:26 | On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10. |
| game/sins.gd:32 | The other player chooses: lose 50, or lend you a die for your next 2 turns. Not two turns running. |
| game/sins.gd:33 | The other player chooses: pay you 50, or lend you a die for your next turn. Not two turns running. |
| game/sins.gd:34 | If you and the other player both rolled the same number, you each pick one of your dice in secret. If your picks match, you keep theirs. If not, you swap them. |
| game/sins.gd:35 | Copy Spark of Rage, Whisper of Desire or Feast if the other player used it since your last turn, or Slow Drip if it paid out since then. Not two turns running. |
| game/sins.gd:36 | Steal 20 from the other player. Not on two turns running. |
| ui/match_log.gd:35 | %s, total %d |
| ui/match_log.gd:37 | %s %s, total %d |
| ui/match_log.gd:56 |  (others %s) |
| ui/match_log.gd:57 | %s, %d points: %s |
| ui/match_log.gd:57 | no abilities used |


## 7. Options

| Option | What it changes | Proof | Status |
|---|---|---|---|
| Options screen | absent: no options or settings screen exists | ui/table_screen.gd:3394 | NOT COVERED |
| Player count 2 / 3 / 4 | match setup on the setup card: seats in the next match | ui/table_screen.gd:94 | Phase B |
| Deal them out / Pick Sins | match setup: Sins at random, or picked in seat order | ui/table_screen.gd:3299 | Phase B |
| Copy log | puts the match as text on the clipboard | ui/table_screen.gd:423 | Phase B |
| TableScreen.still (code) | turns every transition off (tests, screenshots); not player-facing | ui/table_screen.gd:102 | NOT COVERED |
| TableScreen.test_notes (code, on) | shows Test notes on the main menu and pass page | ui/table_screen.gd:103 | Phase B |
| TableScreen.fake_safe (code, off) | debug: fakes an iPhone safe area and draws it red | ui/table_screen.gd:105 | NOT COVERED |
| TableScreen.real_art (code, on) | the window art, else flat fills with names | ui/table_screen.gd:106 | NOT COVERED |
| menu_first (code) | open on the main menu (ui/main.gd sets it) | ui/main.gd:11 | NOT COVERED |
| Sound volume | absent | - | NOT COVERED |
| Music | absent | - | NOT COVERED |
| Haptics | absent | - | NOT COVERED |
| Reduce motion | absent (OS setting not read either) | - | NOT COVERED |
| Text size | absent | - | NOT COVERED |
| Language | absent (English only) | - | NOT COVERED |
| Reset / clear data | absent (nothing is saved) | - | NOT COVERED |
| Credits / licences | absent | - | NOT COVERED |


## 8. Edge cases

| Case | What happens | Proof | Status |
|---|---|---|---|
| 2 players | one rival window; Allure is between Lust and the other player; card words change ("twice running" = two of your turns) | SC63, SC47; game/sins.gd:31 | Phase A |
| 3 players | two rival windows, same window size as 4 players | SC62 | Phase A |
| 4 players | three rival windows | SC15 | Phase A |
| Tie at the end of the final round | the later seat wins; the win line says so | SC61; ui/table_screen.gd:2200 | Phase B |
| Empty pot | Buy a die off: "The pot is empty"; the pot chip reads POT 0 | SC17; ui/table_screen.gd:3869 | Phase A |
| Everyone in Purgatory | every turn is an escape roll; no one qualifies so the match goes on; no stalemate rule | SC65; game/rules.gd:324 | Phase A |
| 1 die | cannot happen: no one drops below 2 dice (min_dice) | game/config.gd:10 | NOT COVERED |
| Max dice | no cap but the pot (6 spare at any size), loans and Allure takes: 9 dice shown in one smaller row | SC52; game/config.gd:8 | Phase A |
| App backgrounded mid-turn | nothing handles it; the match lives only in memory; if iOS ends the app the match is lost | see section 12 and 13 | NOT COVERED |
| Restart mid-match | Menu > Restart match > confirm: same players and Sins, scores reset, the log kept as the last match | SC57; ui/table_screen.gd:897 | Phase B |
| First launch | main menu, then the setup card (How to play, players, Deal or Pick); no tutorial or lead-in for step 1 | SC02, SC07 | Phase B |
| A die taken in the final round / Allure when two dice left | off with reasons ("2 dice left") | ui/table_screen.gd:2117 | Phase A |
| Lust Whisper refused at 1000 | marked "to 1000" on the die and logged | game/rules.gd:77 | Phase A |


## 9. Devices

| Device | How it behaves today | Proof / screenshots | Status |
|---|---|---|---|
| 393 x 852 (iPhone 15/16) | captured, every screen row, fake safe area 59/34 | SC*_393 | Phase A |
| 375 x 667 (iPhone SE) | captured, every screen row, fake status bar 20 | SC*_375 | Phase A |
| Dynamic Island | the whole screen is inset by the OS safe area (get_display_safe_area); faked here | ui/table_screen.gd:718 | Phase A |
| Home bar | same inset, bottom | ui/table_screen.gd:741 | Phase A |
| Reduce motion | not read: transitions run whatever the OS setting | ui/table_screen.gd:242 | NOT COVERED |
| Larger text (Dynamic Type) | not read: sizes are fixed points scaled by width | ui/table_screen.gd:1460 | NOT COVERED |
| Colour-only meaning | seat colours name players; gold frame = leader and target; blue = choices, loans and P2; red = Purgatory and loss; greyed = off (also has a reason word) | ui/table_screen.gd:44 | Phase A |
| iPad mini (A20 Pro), portrait 756 x 1158 | Scaled to the width as if a 393-pt phone: the page is about 790 of those points tall on a screen of about 602, so the lower rows and End turn are below the screen edge on every turn-screen row. No safe area applied in the capture. | ipadmini_p | NOT COVERED |
| iPad mini, landscape 1158 x 756 | Locked to portrait in project.godot, but a resizable iPadOS 26 window can be landscape (TN3192). Scaled to the width: only the top bar, the seats and part of the panel show; rows and buttons are off-screen. | ipadmini_l | NOT COVERED |
| iPad Pro 13" (M5), portrait 1032 x 1376 | Same as the mini in portrait: screen about 524 phone points tall; lower rows and End turn cut off. | ipadpro_p | NOT COVERED |
| iPad Pro 13", landscape 1376 x 1032 | As the mini in landscape: most of the turn screen off-screen. | ipadpro_l | NOT COVERED |
| iPad Pro 13" landscape, half-width window 688 x 1032 (width derived) | Screen about 589 phone points tall: Buy and End turn cut off. | pro_half | NOT COVERED |
| iPad Pro 13" landscape, one-third window 459 x 1032 (width derived) | Tall shape (about 2.25:1): the whole turn screen fits, End turn on screen. | pro_third | NOT COVERED |
| iPhone Duo, folded outer screen 466 x 678 | Screen about 572 phone points tall: rows and End turn cut off. The 84-pt trailing rail (third-party source) is not modelled. | duo_outer | NOT COVERED |
| iPhone Duo, unfolded inner screen 669 x 951 | Screen about 559 phone points tall: rows and End turn cut off. | duo_inner | NOT COVERED |

Device sizes and sources: see the device table in the artifact (from Apple and reference sites, gathered 2026-11-29).


## 10. Leftovers

| Item | What | Proof | Status |
|---|---|---|---|
| ui/dice_screen.gd, ui/dice_tutorial.gd | the old dice-poker screen and tutorial; not loaded by ui/main.gd | ui/main.gd:5 | NOT COVERED |
| dice/ (rules, config, policies, demands, state) | dice poker's rules; only dice_screen and tests load them | dice/ | NOT COVERED |
| assets/audio/*.wav (11 files) | dice poker's sounds; nothing in step 1 plays them | ui/dice_screen.gd:80 | NOT COVERED |
| Result card (_build_result, _fill_result, result_ok) | built every launch, never shown | ui/table_screen.gd:3041 | NOT COVERED |
| Ability page branches in _view_ability | Strike/Deal phone pass, Grasp list, target rows, Feast, Whisper and Spark dice rows: unreachable (only Allure sets view = "ability") | ui/table_screen.gd:2458 | NOT COVERED |
| Functions defined but never called | _gold_line, _actions, _passive_label | ui/table_screen.gd:1990 | NOT COVERED |
| Hidden flags | still, test_notes (on), fake_safe, real_art, menu_first | ui/table_screen.gd:103 | NOT COVERED |
| sim/ and tools/ | simulations and screenshot tools; run from the command line only | sim/, tools/ | NOT COVERED |
| Old solo/bot code | bots exist only in sim/table_sim.gd (not reachable from the app); dice poker plays against "the Master" in dice_screen (unreachable) | sim/table_sim.gd | NOT COVERED |


## Part 3: 11. Sound and haptics needed

Exists: none in step 1 (see section 5). Every moment below has neither: Play, tap a button (any), choose player count, Deal them out, pick a Sin / Take, pass the phone (I'm Player n), Roll, dice land, score / points change, Buy a die, arm an ability, Cancel, fire on a target, Strike/Deal choice, die flies (lent, taken, to pot, from pot), Purgatory entry, Purgatory escape, final round starts, win, tie, open a card, close a card, Copy log, secret pick / Lock in, error / off button tapped; and every screen in section 1.

## Part 3: code facts (sections 12-15, 17-20, 22, 23)

### Code facts: Sinners' Gambit step 1 (code at 63bd3b6)

Read-only. Paths are relative to /home/user/sinnersgambit. "TS" means ui/table_screen.gd (4481 lines). Helper scripts used for measuring are under build/ (git-ignored): build/inv_cold.gd, build/inv_perf.gd, build/inv_settings.gd. The reachability script is /tmp/claude-0/-home-user/2ba14591-fec8-5f8d-8b70-62b0bbf636fc/scratchpad/inv/reach.py.

## 12 Saving

| Item | Verdict | Proof |
|---|---|---|
| Match state saved to disk | absent | No ConfigFile, FileAccess write, user:// or DirAccess in TS, ui/main.gd, ui/match_log.gd, game/*.gd. The only FileAccess call reads the bundled notes: TS:689 `FileAccess.get_file_as_string(NOTES_FILE)` (NOTES_FILE = res://docs/what-to-test.md, TS:104). The match is `var s` in memory (TS:116), rebuilt by `new_match` (TS:271-317). |
| Settings saved | absent | The table size is `var seats := 4` (TS:114), in memory only. No settings file anywhere in step 1 code. |
| Match log saved | absent | `var log = MatchLog.new()` (TS:125), `last_log` kept in memory "until a new match's first roll" (TS:182, `_keep_log` TS:401-410). The only export is Copy log to the clipboard (TS:423-440, `DisplayServer.clipboard_set` TS:436). |
| Something persisted under user:// | partial (old game only) | Dice poker writes `user://dice.cfg` (ui/dice_screen.gd:111, ConfigFile at 1790 and 1800). ui/dice_screen.gd is not reachable from ui/main.tscn (section 17). |
| App lifecycle hooks (WM_CLOSE_REQUEST, APPLICATION_PAUSED/RESUMED/FOCUS_OUT) | absent | No `_notification` and no `NOTIFICATION_` in TS, ui/main.gd, game/. The one `notification(` in TS:1535 is `Container.NOTIFICATION_SORT_CHILDREN` for layout. |
| What survives closing the app or a crash | absent | Nothing is written; a relaunch runs `_ready` -> `new_match()` (TS:258-268). |
| What survives a phone call / backgrounding | not handled in code | No pause/resume code (row above). Whether iOS keeps the process alive is OS behaviour, not app code. |

## 13 Interruptions

| Item | Verdict | Proof |
|---|---|---|
| Background / foreground handling | absent | No `_notification`, no `NOTIFICATION_APPLICATION_*` (section 12). |
| Incoming call handling | absent | Same; no audio session or pause code in step 1. |
| Keep screen on (auto-lock during pass and play) | exists (engine default) | project.godot has no `energy_saving` key (project.godot:1-34); the engine default read at runtime is `display/window/energy_saving/keep_screen_on = true` (build/inv_settings.gd output). No `DisplayServer.screen_set_keep_on` call in TS. |
| Low power mode | absent | No `low_processor_mode` in project.godot; runtime value `application/run/low_processor_mode = false`; `max_fps = 0`; vsync mode 1 (inv_settings output). No code reads iOS low power state. |
| Orientation | exists (portrait locked) | project.godot:25 `window/handheld/orientation=1` (portrait). Viewport 1080x1920, stretch canvas_items, aspect expand (project.godot:19-24). |
| Re-layout on resize / rotation | exists | TS:259 `resized.connect(... _refresh())`, TS:261 `get_viewport().size_changed.connect(_apply_safe)`; `_apply_safe` "Again at every resize and rotation" (TS:739-765). Level picked from screen size each redraw (`_screen_level` TS:4476-4481). |
| iPad support in export | exists (setting) | export_presets.cfg:58 `application/targeted_device_family=2` (Godot's enum is iPhone, iPad, iPhone & iPad, so 2 = both; not checked against the template, no iOS export templates are installed here). CLAUDE.md says iPad/Duo layout is parked. |
| Split View / Slide Over (UIRequiresFullScreen) | not set in repo | No `UIRequiresFullScreen` in export_presets.cfg; `additional_plist_content` holds only ITSAppUsesNonExemptEncryption (export_presets.cfg:59). Whatever Godot's Info.plist template sets is not visible here (no templates installed). |
| Supported orientations in export | not in preset | No orientation keys in export_presets.cfg [preset.1.options] (lines 49-68); Godot derives them from project.godot:25. |
| iOS status bar / home indicator | exists (engine defaults) | Runtime: `display/window/ios/hide_status_bar = true`, `hide_home_indicator = true`, `suppress_ui_gesture = true`, `allow_high_refresh_rate = true` (inv_settings output); none set in project.godot. |
| Safe area | exists | `safe_insets` TS:718-738 (`DisplayServer.get_display_safe_area()` TS:729, mobile only TS:726), applied in `_apply_safe` TS:741-765. |

## 14 Options

| Option | Verdict | Proof |
|---|---|---|
| Number of players 2/3/4 | exists (player-facing, not saved) | `SEAT_CHOICES := [2, 3, 4]` TS:94, `_on_seats` TS:634, `var seats` TS:114. |
| Deal Sins or pick Sins | exists (player-facing) | `_on_deal` TS:923, `_on_pick_sins` TS:929, `_on_take_sin` TS:947. |
| In-match Menu: Match log, Restart match, Back to Sin selection, Main menu, How to play | exists | TS:3420-3421; confirms via `_ask` TS:853 (`_ask_restart` 884, `_ask_sins` 888, `_ask_main` 892). |
| Main menu: Play, How to play, Last match log, Test notes, version | exists | TS:3399-3405. |
| `TableScreen.still` | exists (code switch) | TS:102; `animate = not still and DisplayServer.get_name() != "headless"` TS:242. |
| `TableScreen.test_notes` | exists (code switch, on) | TS:103 `static var test_notes := true`; used TS:2227, TS:3405. |
| `TableScreen.fake_safe` | exists (debug switch, off) | TS:105; TS:719, TS:794. |
| `TableScreen.real_art` | exists (code switch, on) | TS:106; TS:2747. |
| `menu_first` | exists (code switch) | TS:164; set true by ui/main.gd:11. |
| `rng`, `sins` (scripted dice and Sins) | exists (test hooks) | TS:117-118. |
| Rules numbers | exists (code, not player-facing) | `Config.merged({"seats": seats})` TS:279; every number in game/config.gd. |
| Sound volume / mute | absent | No AudioStreamPlayer or `.play()` in TS (grep). assets/audio/* is unused by step 1. |
| Music | absent | Same. |
| Haptics | absent | No `Input.vibrate_handheld` or haptic call in TS. |
| Reduce motion | absent | Animations gated only by `still` and headless (TS:242); no OS query. |
| Text size | absent | Sizes are fixed points scaled by width (`px` TS:1460, `LEVELS` TS:59-66); no user scale. |
| Reset / clear data | absent (nothing is stored) | See section 12. |
| Settings screen | absent | No settings card among the overlays built in `_build` (TS:3266-3480). |

## 15 Accessibility

| Item | Verdict | Proof |
|---|---|---|
| OS reduce-motion read | absent | No such call; motion is gated by `still`/headless only (TS:242). |
| OS text size read | absent | No call; fixed sizes (TS:46-53, TS:59-66). |
| accessibility_name / accessibility_description set | absent | No `accessibility_` in TS. Engine setting `accessibility/general/accessibility_support = 0` (default, inv_settings output); not set in project.godot. Whether Godot 4.7's AccessKit reaches iOS VoiceOver was not checked. |
| Buttons with no text of their own (label drawn by child Labels) | exists | `_row_button` builds a Button and adds an HBox of labels (TS:3975-4000+), no `b.text`; `_action_button` same pattern (TS:2895-2905); Sin window is a Button with only a TextureRect (TS:2722-2783). `_die_button` and `_primary` do set `b.text` (TS:2418, TS:2937). |
| Keyboard / focus navigation | absent | `focus_mode = Control.FOCUS_NONE` on every built button (TS:2289, 2410, 2724, 2896, 2936, 2956, 3528, 3590, 3777, 3976). No `_input`/`_unhandled_input`. |
| Colour: seat colours | colour-coded | `SEAT_COLORS` TS:44 (coral, blue, green, yellow) on names: plate TS:2801, active panel TS:1831, pass page TS:2239, target row TS:2321, dice row TS:2394, ability heads TS:2481-2640, result seat TS:3123. Names are also spelled out, so seat colour is redundant with text. |
| Colour: leader gold | colour plus shape | Gold plate with drawn crown (`_plate` TS:2788, crown TS:2795-2800); gold window frame (TS:2728-2730). |
| Colour: blue = choosing / borrowed / lent | colour plus text in places | `choose` frame SEAT_COLORS[1] (TS:2741-2743); "Choosing" tag in blue (TS:1725-1727); borrowed dice in a rival's row ringed blue with no tag (TS:1714-1716); in the tray a blue ring plus a "P2 · LAST" tag (`_loan_tag` TS:4232-4265); "1 die out" in blue (TS:1731-1733); returned-die line blue (TS:2149); choice buttons outlined blue (TS:3781). |
| Colour: red = Purgatory / loss | colour plus text in places | Plate dark red (TS:2788), window frame PURG (TS:2731-2733), "In Purgatory" in red (TS:1707-1709), low dice ringed red in Purgatory (TS:1945-1946) with no other mark on the die, big number red (TS:1870-1872), hit frame OXBLOOD (TS:2734-2736), red badge for a loss (TS:3716, 3725), refused-swap mark red (TS:2426). |
| Colour: gold = armed / free / target | colour plus text | Armed tag gold (TS:1720-1722, 1730), armed row gold (TS:3982-3984), target frame gold (TS:2737-2739), escape dice ringed gold (TS:1947-1948). |
| Colour: scoring die vs non-scoring | fill plus number | Bone fill for scoring, outline for not (`_die` TS:2858); the number is always shown. |
| Contrast note in code | exists | TS:29 comment: red words use RED_TEXT (5.7:1). |
| Minimum text size | exists (rule in tests) | CLAUDE.md "never under 16"; badges use 16 (TS:1704); loan tag 11 pt (TS:4237, 4249), crown/plate names 11 (TS:1700). |

## 17 Dead weight

Method: every file under the project except .godot/, build/, .git; reachable = followed from ui/main.tscn plus project.godot and the iOS preset by preload/load/ext_resource/res:// strings, the `%s` in TS:2749 and TS:3533 expanded to the 7 Sins, plus each file's .import/.uid. Shipping = Godot "all_resources" (a script/scene/resource or a file with a .import) minus `.gdignore` folders minus the iOS exclude_filter (export_presets.cfg:42), plus include_filter `docs/what-to-test.md` (41). Sizes are source bytes, not the imported/compressed size in the .pck.

Reachable (verdict exists): ui/main.tscn, ui/main.gd, TS, ui/match_log.gd, ui/version.gd, game/{rules,config,state,sins}.gd, 4 fonts (Cinzel.ttf, EBGaramond.ttf, IMFellEnglish-NoDigits.ttf, Digits-Text.ttf; TS:17-20), assets/icons/{splash,splash_bg,icon_1024}.png (TS:21-22, project.godot:9,11, export_presets.cfg:63), assets/art/runtime/sins/<sin>_window.png x7 (TS:2749, 3533), docs/what-to-test.md (TS:104). Reachable assets: 11,118,320 bytes.

| Unreachable group | Files | Bytes | Ships in iOS export | Proof / filter |
|---|---|---|---|---|
| assets/art/runtime (all but the 7 window PNGs: bg, leather, page, dice, seals, sigils, table, sins/*.png, *_portrait.png, *_layers/) | 131 | 71,830,838 | yes, 124 files, 71,827,183 bytes | not in exclude_filter (export_presets.cfg:42) |
| assets/art/ui | 43 | 51,634,119 | yes, 31 files, 4,876,295 bytes (raw/ has .gdignore) | not excluded |
| assets/art/master | 3 | 4,827,892 | yes, 2 files, 4,827,339 bytes | not excluded |
| assets/art/sins, seals, concepts, bg, dice, extra | 127 | 203,024,308 | no | `assets/art/sins/*` ... `assets/art/extra/*` in exclude_filter (42) |
| assets/audio/*.wav | 11 | 658,454 | yes, all 11 | not excluded; used only by ui/dice_screen.gd |
| assets/fonts unused (Cinzel-*-NoDigits, Digits-Caps/CapsBold/Title, IMFellEnglish-Regular, PirataOne x2, cinzel_bold.tres) | 10 | 449,645 | yes, all 10 | not excluded |
| assets/fonts/*-OFL.txt | 4 | 17,567 | no | not a resource, not in include_filter |
| assets/art/spritecook-assets.json | 1 | 26,733 | no | not a resource |
| ui/dice_screen.gd, ui/dice_tutorial.gd | 2 | 72,976 | yes | scripts, not excluded |
| dice/*.gd | 5 | 14,457 | yes | scripts, not excluded |
| sim/, tests/, tools/ | 27 | | no | excluded (42) |
| docs/ (md, layout-mock, layout-ref, superpowers, audits) | 44 | | no (only what-to-test.md) | not resources; layout-mock and layout-ref have .gdignore |

Totals: assets/ 343,747,969 bytes (330 MB); assets unreachable 332,465,564 bytes in 329 files; of those 177 files, 82,634,924 bytes, are not excluded and ship. All unreachable shipping files: 184, 82,722,357 bytes (source sizes).

| Cold start | Verdict | Proof |
|---|---|---|
| Time to first frame of ui/main.tscn, headless | measured | build/inv_cold.gd: `Time.get_ticks_msec()` at script start, after instancing main.tscn, after the first `process_frame`. 3 runs on this Linux container (4 cores): script start 117-144 ms, instanced 373-403 ms, first frame 488-526 ms; process wall time 540-641 ms. Headless (dummy renderer), imported .godot cache present, desktop CPU: not a device number. |

## 18 Build truth

| Item | Verdict | Proof |
|---|---|---|
| project.godot committed | exists (tracked) | `git ls-files project.godot` lists it; last commits touching it: d8da6ef, 450b475, afe3170. No local diff against HEAD. CLAUDE.md says never commit it. |
| CI uses project.godot | exists | ios.yml checks out the repo (ios.yml:22) and imports/exports with it (77-80, 110-114); no step writes or generates project.godot. |
| CI overrides in export_presets.cfg | exists | Team ID (ios.yml:100), `short_version` from ui/version.gd VERSION (96, 101; repo value is stale "0.6.0" at export_presets.cfg:56), `version` = 100 + run number (98, 102; repo "1" at 57). |
| CI stamps ui/version.gd | exists | BUILD and COMMIT written by sed (ios.yml:103), checked non-empty (105-106); repo values empty (ui/version.gd:8-9). |
| Tests gate the export | exists | load_check (ios.yml:82-84), tests/run_all.sh (86-88) before export (110). |
| Device family | exists | export_presets.cfg:58 `targeted_device_family=2`. |
| Orientation | exists | project.godot:25 portrait; no override in preset or CI. |
| Min iOS version | exists | export_presets.cfg:53 `min_ios_version="15.0"`. |
| Bundle id | exists | export_presets.cfg:54 `com.benbrook.sinnersgambit`; also hard-coded in ios.yml:197. |
| Icon | exists | export_presets.cfg:63 icon_1024.png; project.godot:9 same file. Only the 1024 slot is set. |
| Launch screen | exists | storyboard options export_presets.cfg:64-66 (black bg); image from project.godot:10-13 boot_splash (splash.png, stretch_mode 4). |
| Export kind | exists | `export_project_only=true` (export_presets.cfg:52): Godot writes an Xcode project, xcodebuild archives unsigned (ios.yml:133-140), then exports with automatic signing and uploads (148-169). |
| Xcode / SDK pinned | exists | runner `xcode-27` (ios.yml:19), newest Xcode 27 release, SDK must be 27+ (46-55); Godot 4.7.2 (13). |
| What to Test text | exists | ios.yml:171-217 from docs/what-to-test.md; same file bundled by include_filter (export_presets.cfg:41). |
| Encryption declaration | exists | export_presets.cfg:59 ITSAppUsesNonExemptEncryption false. |
| Leftover from another project | exists | ios.yml:5 comment "Same pipeline as Sumo Scuffle". |
| Web preset | exists | export_presets.cfg:1-31, same filters, LAN playtest head_include (27). |
| Renderer | exists | project.godot:29 `mobile`; audio driver web Dummy (34). |

## 19 Store readiness

| Item | Verdict | Proof |
|---|---|---|
| Credits screen in app | absent | No "credit", "licen", "copyright" in TS or ui/main.gd; the only "OFL" is a code comment (TS:20). Overlays built in `_build` (TS:3266-3480) include no credits card. |
| Licence text in app / in build | absent | The OFL .txt files are not resources and not in include_filter (export_presets.cfg:41), so they do not ship. |
| Font licence files in repo | partial | assets/fonts/Cinzel-OFL.txt, EBGaramond-OFL.txt, IMFellEnglish-OFL.txt, PirataOne-OFL.txt exist. No licence file for Digits-Text.ttf (reachable, TS:18) or the other Digits-* fonts. |
| Godot engine licence notice | absent | Not shown anywhere in TS. |
| Privacy manifest PrivacyInfo.xcprivacy | absent | `find /` found none; not in export_presets.cfg. |
| Age rating notes | absent | No age rating text in docs/ or CLAUDE.md (grep). |
| AI-art disclosure notes | absent | No disclosure doc. Art provenance is recorded only as SpriteCook ids: assets/art/spritecook-assets.json (asset_id list), assets/art/master/README.md ("SpriteCook cb2feec5"), docs/step1-build.md:41 ("No SpriteCook credits"). |
| Version shown in app | exists | ui/version.gd:7 VERSION 0.30.0; main menu shows the version (TS:165 comment, built near TS:3399-3405). |

## 20 Structure: seams for art, VFX and sound

| Seam | Verdict | Proof |
|---|---|---|
| Sin window art | exists | `_sin_window` TS:2721-2783; art texture `load("res://assets/art/runtime/sins/%s_window.png")` TS:2749 behind `real_art` TS:2747; frame states (leader, purgatory, hit, target, picked, choose, dimmed) TS:2727-2743; art modulate for dim states TS:2765-2766. Pick screen loads the same file separately in `_pick_entry` TS:3519-3533. |
| Window overlays (badges, results) | exists | `_window_marks` TS:3703. |
| Die look | exists | `_die` TS:2826-2867 (StyleBoxFlat + Label); tappable die `_die_button` TS:2408; dashed bought die `_Dashed` TS:2870. |
| Rings on dice | exists | `_ring` TS:4217-4229 (optional glow); `_loan_tag` TS:4232-4265. |
| Plate | exists | `_plate` TS:2785-2811; `_Crown` drawn class TS:2814-2821. |
| Panels / boxes | exists | `_box` TS:2983 (one StyleBoxFlat factory). |
| Buttons | exists | `_primary` TS:2934, `_primary2` TS:4105, `_armed_primary` TS:4080, `_row_button` TS:3972, `_action_button` TS:2894, `_choice_button` TS:3775, `_outline_button` TS:2954, `_small_button` TS:2974, `_button` TS:3586. |
| Pot | exists | `_pot` TS:3803; bumped by `_effects` TS:4307-4308. |
| Per-redraw transition hook | exists | `_refresh` -> `_redraw` + `_transitions` (TS:1468-1470); `_transitions` TS:3200-3217 (view fade, card in), ends by calling `_effects` TS:3217. |
| Card in | exists | `_card_in` TS:3221-3229. |
| Points count / flash | exists | `_show_points` TS:2670-2686. |
| Dice pop | exists | `_pop_dice` TS:2689-2709. |
| Dice flight | exists | queued in `flies` (TS:195; appended TS:1030, 1401, 1403, 1405), played by `_fly` TS:4330-4345 via `_effects` TS:4298-4312. |
| Bump | exists | `_bump` TS:4354-4358, `_bump_if` TS:4348. |
| Purgatory sequence | exists | `_purgatory_sequence` TS:4362-4389, triggered once per turn from `_effects` TS:4310-4312. |
| Title host animation | exists | `_animate_host` TS:4393-4432 (tween breathe, inline shader shimmer TS:4404-4411, CPUParticles2D dust TS:4418-4430); called TS:3388 on `SPLASH_BG` TS:22 / TS:3382. |
| Timing constants | exists | `ANIM_*` TS:84-92. |
| Sound hook | absent | No audio player, bus or call anywhere in TS; no callback point named for sound. |
| Haptics hook | absent | None. |
| Art paths centralised | partial | Window path string repeated at TS:2749 and TS:3533; fonts and splash are preload constants TS:17-22. |
| Whole page rebuilt every redraw | exists (structural fact) | "The page on screen is built again at every redraw" TS:1473; `_build_view` TS:1540. |

## 22 Performance

Software rendering: xvfb-run with Mesa llvmpipe (LLVM 20.1.2), `--rendering-driver opengl3` which runs the gl_compatibility method, not the project's mobile renderer. Not device numbers.

| Measure | Verdict | Proof / value |
|---|---|---|
| Method | measured | build/inv_perf.gd: TableScreen with `still=false` (animate=true confirmed, display X11), 4 players, Deal, then on the turn screen; 300 frames, every 15th frame taps the first of result_ok/roll/settle/pass/ready (20 taps: rolls, settles, end turns, hand-overs); frame time = `Time.get_ticks_usec` delta per `process_frame`. `--resolution 1080x2340`. |
| Frame time | measured | run 1: avg 27.63 ms, worst 82.25 ms, p95 41.58 ms; run 2: avg 27.06 ms, worst 55.31 ms, p95 39.40 ms. (A first trial run: avg 26.98, worst 65.41, p95 37.60.) |
| Static memory | measured | `Performance.MEMORY_STATIC` 61.1 / 62.9 MB at the end; `MEMORY_STATIC_MAX` 70.7 MB. |
| Video / texture memory | measured | RENDER_VIDEO_MEM_USED 67.8-70.5 MB; RENDER_TEXTURE_MEM_USED 61.4-64.1 MB. |
| Node count | measured | 203 nodes on the turn screen after ready; 225-226 at the end; OBJECT_COUNT about 2,720. |
| Orphan nodes | measured | `OBJECT_ORPHAN_NODE_COUNT` 226-270 at the end of the run. |
| Draw calls | measured | 62-64 in the last frame on the turn view. |
| Engine warnings during the run | measured | 38 "Nodes with non-equal opposite anchors will have their size overridden after _ready()" warnings per run, from `_fits` TS:1522 via `_redraw` (TS:1484/1487) on settle/pass. |

## 23 Tests

Counts are lines containing `check(` (minus the helper's own definition line).

| File | Covers | check lines |
|---|---|---|
| tests/game_test.gd | step 1 rules over game/: setup, Fate phase, Purgatory, buy limits, 0 floor, win/final round, free attacks, one ability a turn, rests, every Tier 1/2 ability, 2 players, small tables, seeded full matches | 266 |
| tests/table_test.gd | drives TS by taps: How to play, picker, first turn, Purgatory, buy, win, Sin card, abilities, 2 players, log, layout at 2340/1920, spread, safe area, still vs animated signature, badges, armed rows, transitions, free attacks, menus/confirms, no result card, bought die, notes, Allure pairs, a whole match | 265 |
| tests/ui_test.gd | dice poker screen and tutorial (old game) | 124 |
| tests/dice_test.gd | dice poker rules (old game) | 69 |
| tests/load_check.gd | every .gd/.tscn under res:// loads (skips .godot, build, android, addons) | 2 (pass/fail prints, no check() helper) |

Per-function check lines in tests/table_test.gd: howto 9, first_turn 12, purgatory 7, buy 4, win 11, abilities 71, two_players 18, display 10, safe 2, layout 4, transitions 4, free 4, result_card 5, notes 7, bought_die 2, allure_pairs 4, fixes_030 10, target_rows 3, pick_after_rules 2, picker 14, menus 16, log 27, sin_card 6, whole_match 2, spread 6, still 2, badges 1, armed_rows 1 (the last few loop over many cases).

Test run here: `GODOT=... bash tests/run_all.sh` (build/inv_tests.log): dice_test, game_test, table_test, ui_test all 0 failures, "ALL PASSED", exit 0 (Linux Godot 4.7.2, headless).

| Screen / state | Test | Proof |
|---|---|---|
| Title (splash host animation) | absent | No `_animate_host` in tests; animations off headless (TS:242, 4394). |
| Main menu | exists | `"play"` 7, `main_menu` 7 hits in tests/table_test.gd; test_menus TS-driven (table_test.gd:1327). |
| How to play | exists | test_howto (table_test.gd:184), `main_rules` 3 hits. |
| Test notes | exists | test_notes (table_test.gd:1032). |
| Setup (player count) | exists | test_howto, test_two_players (620). |
| Sin pick | exists | test_picker (1265), test_pick_after_rules (1237). |
| Sin card | exists | test_sin_card (1519). |
| Pass page | exists | `pass_to` helper (123) used throughout; `"ready"` 131 hits. |
| Turn screen states | exists | test_first_turn, test_layout, test_spread, test_still, test_armed_rows. |
| Each ability | exists | strike 16, spark 21, deal 17, whisper 8, allure 10, glance 8, grasp 4, hubris 7, superiority 2, feast 13, bite 12, aura 2, vig 1, drip 1 key hits; vig and drip only checked as "always on" rows (table_test.gd:543, 574). |
| Strike/Deal target choice | exists | `choose_die` 8, `choose_points` 8 hits. |
| Purgatory | exists (rules and state) | test_purgatory (244). |
| Purgatory sequence animation | absent | no `_purgatory_sequence`/`_effects` in tests. |
| Dice flights / bumps | absent | no `_fly`/`flies`/`_bump` in tests. |
| Final round | exists | table_test.gd:300-311, 333, 999. |
| Win screen | exists | test_win (294), `end_restart`/winner 14 hits; `end_menu` 1, `end_sins` 5. |
| Match log, Copy log, Last match log | exists | test_log (1390), `last_log` 7. |
| Confirms | exists | `confirm_yes` 4, `confirm_no` 2. |
| Allure secret pick, Lock in, hand back | exists | table_test.gd:600-616 (pass_to, lock, "Both picks are in"), 650-657 (2 players). |
| Borrowed dice tag | exists | `loan` 10 hits. |
| Rotation / resize mid-match | absent | no `size_changed`/`resized` in tests; layout tested at fixed 2340 and 1920 heights. |
| Main menu opened by ui/main.gd (`menu_first`) | absent | no `menu_first` in tests (0 hits). |
| App lifecycle (background/resume) | absent | no such code to test (section 12). |

| game/rules.gd function | Direct calls in game_test.gd | Note |
|---|---|---|
| new_match 85 | 18 | |
| _deal 102 | 0 | via new_match (rules.gd:91) |
| total_dice 113 | 9 | |
| face_score 121, score 126, lows 134 | 0 | via roll/settle/whisper (rules.gd:129, 199, 208, 397-404) |
| spare 143 | 0 | via block/use (rules.gd:580-761) |
| hubris_target 149 | 3 | |
| roll 165 | 63 | |
| settle 196 | 5 | |
| max_buy 245 | 9 | |
| vig_seat 253 | 0 | via buy (rules.gd:269); test_vig exists (game_test.gd:633) |
| buy 261 | 21 | |
| free_attack 277 | 5 | |
| cost_now 290 | 2 | |
| final_leader 296 | 10 | |
| final_tied 308 | 2 | |
| pass_turn 322 | 65 | |
| add_points 364 | 58 | |
| whisper_cross_text 75 | 1 | |
| whisper_pairs 376 | 1 | |
| whisper_crosses 393 | 0 | via whisper_open/best/use (rules.gd:411, 426, 612) |
| whisper_open 409 | 2 | |
| whisper_best 419 | 4 | |
| spark_open 441 | 2 | |
| shares_value 452 | 0 | via allure_pairs/block (rules.gd:470, 628) |
| allure_pairs 461 | 1 | |
| glance_pick 477 | 0 | via block/use (rules.gd:640, 772); test_glance exists (game_test.gd:794) |
| grasp_seen 496 | 1 | |
| block 510 | 80 | |
| use 685 | 90 | |
| _running 822, _log 828, _targeted 833, _change_die 842, _take_die 851 | 0 | private, via use/block |

Every rules function is reached directly or through another; none has 0 callers in game_test.gd and in rules.gd both.


## Part 3: rows 17, 18 and 19 in more detail

### Sharpen: rows 17, 18, 19

Repo /home/user/sinnersgambit, branch feat/step1-abilities, HEAD 63bd3b6. No project file was edited. Every export below ran on a copy of the project in the scratchpad (`inv/projcopy`, the repo minus build/), with Godot 4.7.2 (/home/user/godot/Godot_v4.7.2-stable_linux.x86_64). TS = ui/table_screen.gd.

## Row 17: shipped but not loaded

### Method

- What ships: not modelled, measured. `godot --headless --path projcopy --export-pack "iOS" inv/ios.pck` (rc 0, log inv/export.log) with the repo's export_presets.cfg unchanged (cmp equal before and after). The pack was read with inv/pck.py (PCK format v4, Godot 4.7.2): 428 entries, 70,047,938 bytes of file data, pack file 70,091,132 bytes. Entry list: inv/pck_list.txt. Each entry was mapped back to its source (.import and the .godot/imported file named in its dest_files; .gd.remap and .gdc to the .gd; .godot/exported/.../main.scn and cinzel_bold.res via .godot/exported/133200997/file_cache). Script: inv/ship.py.
- This matches what the filters say: export_filter="all_resources" (export_presets.cfg:40) ships every file the editor's filesystem cache types as other than TextFile (.godot/editor/filesystem_cache10). JSON is typed "JSON" there (198 files, e.g. `spritecook-assets.json::JSON`, filesystem_cache10:6), so assets/art/spritecook-assets.json and the 7 `*_layers/*.json` files ship. (code_facts.md row 17 said spritecook-assets.json does not ship; the pack has it, 26,733 bytes.) .md, .txt, .cfg are TextFile and do not ship, except docs/what-to-test.md added by include_filter (41). The OFL .txt files are not in the pack.
- What is reachable: followed from ui/main.tscn and project.godot by ext_resource / preload / load / res:// strings, with the `%s` in TS:2749 and TS:3533 expanded to the 7 Sins of game/config.gd:4, plus assets/icons/icon_1024.png (project.godot:9, export_presets.cfg:63). 24 files: ui/main.tscn, ui/main.gd (preloads TS, main.gd:5), TS (preloads game/rules.gd, game/config.gd, game/sins.gd, ui/match_log.gd, ui/version.gd, TS:11-15; fonts IMFellEnglish-NoDigits.ttf, Digits-Text.ttf, Cinzel.ttf, EBGaramond.ttf, TS:17-20; assets/icons/splash.png, splash_bg.png, TS:21-22; docs/what-to-test.md read with FileAccess, TS:104, 689), game/rules.gd (preloads config, state, sins, rules.gd:56-58), the 7 `assets/art/runtime/sins/<sin>_window.png`, icon_1024.png. ui/match_log.gd, ui/version.gd, game/state.gd, game/sins.gd, game/config.gd load nothing. cinzel_bold.tres is not loaded: TS builds its own FontVariation (TS:251-253). Reachable files take 9,666,742 bytes of the pack.
- Result: 219 sources in the pack; 24 reachable, project.godot (as project.binary), 3 .godot files (uid_cache.bin, global_script_class_cache.cfg, main.scn's export copy counted with main.tscn), and **192 sources not reachable**.

### Totals

| Group | Files | Source bytes | Imported (.godot/imported) bytes | In iOS .pck bytes |
|---|---|---|---|---|
| assets/art/master | 2 | 4,827,339 | 3,131,010 | 3,131,422 |
| assets/art/runtime (top level: bg, leather, page, page_plain, strike_empty, strike_struck, throw_hand .png) | 7 | 7,908,184 | 5,558,378 | 5,559,756 |
| assets/art/runtime/dice | 8 | 1,656,160 | 1,156,368 | 1,157,895 |
| assets/art/runtime/marginalia | 3 | 247,609 | 187,352 | 187,939 |
| assets/art/runtime/seals | 32 | 10,586,386 | 7,840,110 | 7,846,410 |
| assets/art/runtime/sigils | 7 | 146,430 | 111,848 | 113,204 |
| assets/art/runtime/sins (<sin>.png and <sin>_portrait.png) | 14 | 15,363,744 | 11,550,938 | 11,553,716 |
| assets/art/runtime/sins/envy_layers | 6 | 4,413,362 | 3,237,878 | 3,239,316 |
| assets/art/runtime/sins/gluttony_layers | 8 | 5,615,842 | 4,056,524 | 4,058,459 |
| assets/art/runtime/sins/greed_layers | 7 | 4,589,409 | 2,950,384 | 2,952,115 |
| assets/art/runtime/sins/lust_layers | 7 | 4,611,213 | 3,294,574 | 3,296,293 |
| assets/art/runtime/sins/pride_layers | 6 | 5,249,866 | 3,833,476 | 3,834,907 |
| assets/art/runtime/sins/sloth_layers | 7 | 4,047,807 | 2,974,092 | 2,975,809 |
| assets/art/runtime/sins/wrath_layers | 6 | 3,563,004 | 2,696,948 | 2,698,361 |
| assets/art/runtime/table | 13 | 3,831,822 | 3,555,828 | 3,558,383 |
| assets/art/spritecook-assets.json | 1 | 26,733 | 0 | 26,733 |
| assets/art/ui | 31 | 4,876,295 | 3,699,680 | 3,705,897 |
| assets/audio | 11 | 658,454 | 137,473 | 139,152 |
| assets/fonts (8 unused .ttf and cinzel_bold.tres) | 9 | 445,653 | 269,627 | 271,751 |
| dice | 5 | 14,457 | 0 | 11,017 |
| ui/dice_screen.gd, ui/dice_tutorial.gd | 2 | 72,976 | 0 | 50,848 |

The 192 unreached files are 60,369,383 of the pack's 70,047,938 data bytes (86.2 %).

### Exclude filter that drops all of them

Current value, export_presets.cfg:42 (iOS) and :10 (Web): `sim/*, tests/*, tools/*, build/*, assets/art/sins/*, assets/art/seals/*, assets/art/concepts/*, assets/art/bg/*, assets/art/dice/*, assets/art/extra/*`. The value below keeps those 10 and adds 33 globs:

```
exclude_filter="sim/*, tests/*, tools/*, build/*, assets/art/sins/*, assets/art/seals/*, assets/art/concepts/*, assets/art/bg/*, assets/art/dice/*, assets/art/extra/*, assets/art/spritecook-assets.json, assets/art/master/*, assets/art/ui/*, assets/art/runtime/bg.png, assets/art/runtime/leather.png, assets/art/runtime/page.png, assets/art/runtime/page_plain.png, assets/art/runtime/strike_empty.png, assets/art/runtime/strike_struck.png, assets/art/runtime/throw_hand.png, assets/art/runtime/dice/*, assets/art/runtime/marginalia/*, assets/art/runtime/seals/*, assets/art/runtime/sigils/*, assets/art/runtime/table/*, assets/art/runtime/sins/*_layers/*, assets/art/runtime/sins/*_portrait.png, assets/art/runtime/sins/envy.png, assets/art/runtime/sins/gluttony.png, assets/art/runtime/sins/greed.png, assets/art/runtime/sins/lust.png, assets/art/runtime/sins/pride.png, assets/art/runtime/sins/sloth.png, assets/art/runtime/sins/wrath.png, assets/audio/*, assets/fonts/Cinzel-*NoDigits.ttf, assets/fonts/Digits-Caps*.ttf, assets/fonts/Digits-Title.ttf, assets/fonts/IMFellEnglish-Regular.ttf, assets/fonts/PirataOne-*.ttf, assets/fonts/cinzel_bold.tres, dice/*, ui/dice_*.gd"
```

Why these globs and not shorter ones: Godot matches each glob with String::matchn against both `res://<path>` and `<path>` (case-insensitive; `*` also matches `/`), and applies exclude_filter after include_filter, so nothing excluded can be added back. A glob like `assets/art/runtime/*.png` or `assets/art/runtime/sins/*` would also catch the 7 `<sin>_window.png` files, so the top-level runtime PNGs and the 7 `<sin>.png` are named one by one.

Verification:
1. Glob check (inv/verify.py, matchn rules as above): all 192 unreached files match a glob; none of the 24 reachable files matches any glob (nor project.godot). The 10 old globs match nothing in the pack (already excluded).
2. Real export: the copy's export_presets.cfg line 42 set to the value above, then `--export-pack "iOS" inv/ios_slim.pck` (rc 0, log inv/export_slim.log). The pack has 52 entries, 9,673,596 bytes (inv/pck_slim.txt): exactly the 24 reachable files with their .import/.remap/.gdc/imported copies, project.binary, uid_cache.bin, global_script_class_cache.cfg, main.scn's export copy. Nothing reachable missing.
3. Run from the slim pack: `--main-pack ios_slim.pck --script inv/chk/loadall.gd` loads the 7 windows, main.tscn, TS, splash_bg, Digits-Text and reads what-to-test.md (851 chars), then instances main.tscn: `LOADALL bad=0`. tests/table_test.gd run as an external script against each pack: ios.pck 307 PASS 0 FAIL, ios_slim.pck 307 PASS 0 FAIL, both rc 0 (inv/tt_ios.log, inv/tt_ios_slim.log). Boot with `--quit-after 120`: the same 5 ERROR lines (leak notices at exit) for both packs.

Limits: the iOS Xcode-project export itself was not run here (no iOS export templates in this container); `--export-pack` uses the same file selection. The pck is the game's data; the .ipa adds the engine binary and the icon/launch assets. The Web preset (:10) has the same exclude_filter as iOS.

| **Total** | 192 | 82,752,745 (78.9 MiB) | 60,242,488 (57.5 MiB) | 60,369,383 (57.6 MiB) |

Every file (source size; imported = the .ctex/.fontdata/.sample in .godot/imported named by its .import dest_files; pck = bytes the file and its .import/.remap/.gdc/imported copy take in the exported iOS pack; scripts and json have no imported file):

| Path | Source bytes | Source KB | Imported bytes | Imported KB | In .pck bytes |
|---|---|---|---|---|---|
| assets/art/master/master_fiddle.png | 1,243,553 | 1214.4 | 798,410 | 779.7 | 798,612 |
| assets/art/master/master_fiddle_idle_8f.png | 3,583,786 | 3499.8 | 2,332,600 | 2277.9 | 2,332,810 |
| assets/art/runtime/bg.png | 3,176,681 | 3102.2 | 2,249,532 | 2196.8 | 2,249,723 |
| assets/art/runtime/dice/1.png | 207,940 | 203.1 | 146,840 | 143.4 | 147,030 |
| assets/art/runtime/dice/2.png | 207,759 | 202.9 | 142,936 | 139.6 | 143,126 |
| assets/art/runtime/dice/3.png | 209,909 | 205.0 | 147,118 | 143.7 | 147,308 |
| assets/art/runtime/dice/4.png | 207,420 | 202.6 | 147,070 | 143.6 | 147,259 |
| assets/art/runtime/dice/5.png | 210,534 | 205.6 | 150,040 | 146.5 | 150,230 |
| assets/art/runtime/dice/6.png | 210,009 | 205.1 | 149,278 | 145.8 | 149,468 |
| assets/art/runtime/dice/blank.png | 205,596 | 200.8 | 140,664 | 137.4 | 140,858 |
| assets/art/runtime/dice/skull.png | 196,993 | 192.4 | 132,422 | 129.3 | 132,616 |
| assets/art/runtime/leather.png | 407,637 | 398.1 | 274,196 | 267.8 | 274,391 |
| assets/art/runtime/marginalia/jester.png | 83,037 | 81.1 | 63,474 | 62.0 | 63,668 |
| assets/art/runtime/marginalia/pennant.png | 86,069 | 84.1 | 66,216 | 64.7 | 66,412 |
| assets/art/runtime/marginalia/skeleton.png | 78,503 | 76.7 | 57,662 | 56.3 | 57,859 |
| assets/art/runtime/page.png | 2,733,833 | 2669.8 | 1,920,278 | 1875.3 | 1,920,470 |
| assets/art/runtime/page_plain.png | 1,371,652 | 1339.5 | 944,734 | 922.6 | 944,932 |
| assets/art/runtime/seals/cracked.png | 430,273 | 420.2 | 292,574 | 285.7 | 292,770 |
| assets/art/runtime/seals/e_accept_envy.png | 427,794 | 417.8 | 311,038 | 303.7 | 311,240 |
| assets/art/runtime/seals/e_accept_gluttony.png | 424,721 | 414.8 | 318,526 | 311.1 | 318,732 |
| assets/art/runtime/seals/e_accept_greed.png | 455,283 | 444.6 | 300,916 | 293.9 | 301,119 |
| assets/art/runtime/seals/e_accept_lust.png | 453,671 | 443.0 | 327,824 | 320.1 | 328,026 |
| assets/art/runtime/seals/e_accept_pride.png | 432,311 | 422.2 | 306,110 | 298.9 | 306,313 |
| assets/art/runtime/seals/e_accept_sloth.png | 440,017 | 429.7 | 321,252 | 313.7 | 321,454 |
| assets/art/runtime/seals/e_accept_wrath.png | 421,606 | 411.7 | 320,362 | 312.9 | 320,565 |
| assets/art/runtime/seals/e_back.png | 425,437 | 415.5 | 327,804 | 320.1 | 327,999 |
| assets/art/runtime/seals/e_bank.png | 446,899 | 436.4 | 306,896 | 299.7 | 307,091 |
| assets/art/runtime/seals/e_bank_cracked.png | 467,359 | 456.4 | 310,492 | 303.2 | 310,694 |
| assets/art/runtime/seals/e_choose.png | 431,525 | 421.4 | 333,288 | 325.5 | 333,484 |
| assets/art/runtime/seals/e_choose_cracked.png | 453,343 | 442.7 | 332,828 | 325.0 | 333,032 |
| assets/art/runtime/seals/e_newgame.png | 430,926 | 420.8 | 335,022 | 327.2 | 335,220 |
| assets/art/runtime/seals/e_pause.png | 422,779 | 412.9 | 324,712 | 317.1 | 324,908 |
| assets/art/runtime/seals/e_play.png | 447,368 | 436.9 | 346,700 | 338.6 | 346,895 |
| assets/art/runtime/seals/e_refuse.png | 470,903 | 459.9 | 345,200 | 337.1 | 345,397 |
| assets/art/runtime/seals/e_rulebook.png | 431,415 | 421.3 | 333,836 | 326.0 | 334,035 |
| assets/art/runtime/seals/e_settings.png | 420,846 | 411.0 | 326,528 | 318.9 | 326,727 |
| assets/art/runtime/seals/e_throw.png | 441,528 | 431.2 | 337,386 | 329.5 | 337,582 |
| assets/art/runtime/seals/e_throw_cracked.png | 461,966 | 451.1 | 331,292 | 323.5 | 331,496 |
| assets/art/runtime/seals/n1.png | 49,319 | 48.2 | 39,936 | 39.0 | 40,127 |
| assets/art/runtime/seals/n2.png | 63,547 | 62.1 | 52,858 | 51.6 | 53,049 |
| assets/art/runtime/seals/n3.png | 64,410 | 62.9 | 53,622 | 52.4 | 53,813 |
| assets/art/runtime/seals/n4.png | 65,977 | 64.4 | 53,014 | 51.8 | 53,205 |
| assets/art/runtime/seals/n5.png | 67,798 | 66.2 | 56,550 | 55.2 | 56,740 |
| assets/art/runtime/seals/n6.png | 67,723 | 66.1 | 57,256 | 55.9 | 57,446 |
| assets/art/runtime/seals/n7.png | 63,887 | 62.4 | 52,264 | 51.0 | 52,455 |
| assets/art/runtime/seals/n8.png | 69,688 | 68.1 | 59,706 | 58.3 | 59,897 |
| assets/art/runtime/seals/n9.png | 65,466 | 63.9 | 53,752 | 52.5 | 53,943 |
| assets/art/runtime/seals/normal.png | 381,760 | 372.8 | 284,456 | 277.8 | 284,650 |
| assets/art/runtime/seals/pressed.png | 388,841 | 379.7 | 286,110 | 279.4 | 286,306 |
| assets/art/runtime/sigils/envy.png | 19,741 | 19.3 | 15,062 | 14.7 | 15,254 |
| assets/art/runtime/sigils/gluttony.png | 21,315 | 20.8 | 16,634 | 16.2 | 16,830 |
| assets/art/runtime/sigils/greed.png | 22,079 | 21.6 | 15,714 | 15.3 | 15,908 |
| assets/art/runtime/sigils/lust.png | 21,101 | 20.6 | 16,356 | 16.0 | 16,549 |
| assets/art/runtime/sigils/pride.png | 20,469 | 20.0 | 15,786 | 15.4 | 15,979 |
| assets/art/runtime/sigils/sloth.png | 20,399 | 19.9 | 15,654 | 15.3 | 15,848 |
| assets/art/runtime/sigils/wrath.png | 21,326 | 20.8 | 16,642 | 16.3 | 16,836 |
| assets/art/runtime/sins/envy.png | 367,573 | 359.0 | 338,452 | 330.5 | 338,645 |
| assets/art/runtime/sins/envy_layers/bg.png | 1,106,315 | 1080.4 | 796,578 | 777.9 | 796,769 |
| assets/art/runtime/sins/envy_layers/body.png | 1,192,138 | 1164.2 | 876,210 | 855.7 | 876,402 |
| assets/art/runtime/sins/envy_layers/hooded.png | 363,029 | 354.5 | 275,716 | 269.3 | 275,911 |
| assets/art/runtime/sins/envy_layers/parts.json | 471 | 0.5 |  |  | 471 |
| assets/art/runtime/sins/envy_layers/serpent.png | 195,474 | 190.9 | 158,284 | 154.6 | 158,479 |
| assets/art/runtime/sins/envy_layers/still.png | 1,555,935 | 1519.5 | 1,131,090 | 1104.6 | 1,131,284 |
| assets/art/runtime/sins/envy_portrait.png | 1,800,610 | 1758.4 | 1,356,310 | 1324.5 | 1,356,511 |
| assets/art/runtime/sins/gluttony.png | 411,305 | 401.7 | 364,056 | 355.5 | 364,252 |
| assets/art/runtime/sins/gluttony_layers/arm.png | 1,125,760 | 1099.4 | 793,938 | 775.3 | 794,129 |
| assets/art/runtime/sins/gluttony_layers/bg.png | 1,076,142 | 1050.9 | 771,966 | 753.9 | 772,157 |
| assets/art/runtime/sins/gluttony_layers/body.png | 1,344,397 | 1312.9 | 972,592 | 949.8 | 972,785 |
| assets/art/runtime/sins/gluttony_layers/die_0.png | 138,635 | 135.4 | 101,492 | 99.1 | 101,685 |
| assets/art/runtime/sins/gluttony_layers/die_1.png | 134,119 | 131.0 | 97,958 | 95.7 | 98,152 |
| assets/art/runtime/sins/gluttony_layers/die_2.png | 130,410 | 127.4 | 95,904 | 93.7 | 96,097 |
| assets/art/runtime/sins/gluttony_layers/layout.json | 586 | 0.6 |  |  | 586 |
| assets/art/runtime/sins/gluttony_layers/still.png | 1,665,793 | 1626.8 | 1,222,674 | 1194.0 | 1,222,868 |
| assets/art/runtime/sins/gluttony_portrait.png | 1,867,601 | 1823.8 | 1,330,416 | 1299.2 | 1,330,622 |
| assets/art/runtime/sins/greed.png | 368,370 | 359.7 | 284,334 | 277.7 | 284,528 |
| assets/art/runtime/sins/greed_layers/bg.png | 1,486,245 | 1451.4 | 922,436 | 900.8 | 922,626 |
| assets/art/runtime/sins/greed_layers/body.png | 1,201,089 | 1172.9 | 774,400 | 756.2 | 774,593 |
| assets/art/runtime/sins/greed_layers/coin.png | 6,626 | 6.5 | 6,120 | 6.0 | 6,313 |
| assets/art/runtime/sins/greed_layers/coinhand.png | 124,022 | 121.1 | 83,228 | 81.3 | 83,425 |
| assets/art/runtime/sins/greed_layers/parts.json | 571 | 0.6 |  |  | 571 |
| assets/art/runtime/sins/greed_layers/purse.png | 117,281 | 114.5 | 95,940 | 93.7 | 96,133 |
| assets/art/runtime/sins/greed_layers/still.png | 1,653,575 | 1614.8 | 1,068,260 | 1043.2 | 1,068,454 |
| assets/art/runtime/sins/greed_portrait.png | 1,747,538 | 1706.6 | 1,144,902 | 1118.1 | 1,145,105 |
| assets/art/runtime/sins/lust.png | 369,268 | 360.6 | 319,278 | 311.8 | 319,471 |
| assets/art/runtime/sins/lust_layers/arm.png | 222,308 | 217.1 | 177,490 | 173.3 | 177,682 |
| assets/art/runtime/sins/lust_layers/arm_closed.png | 215,698 | 210.6 | 172,756 | 168.7 | 172,955 |
| assets/art/runtime/sins/lust_layers/bg.png | 1,145,779 | 1118.9 | 778,400 | 760.2 | 778,591 |
| assets/art/runtime/sins/lust_layers/body.png | 1,325,872 | 1294.8 | 962,362 | 939.8 | 962,554 |
| assets/art/runtime/sins/lust_layers/parts.json | 559 | 0.5 |  |  | 559 |
| assets/art/runtime/sins/lust_layers/still.png | 1,623,904 | 1585.8 | 1,145,314 | 1118.5 | 1,145,507 |
| assets/art/runtime/sins/lust_layers/wink.png | 77,093 | 75.3 | 58,252 | 56.9 | 58,445 |
| assets/art/runtime/sins/lust_portrait.png | 1,932,727 | 1887.4 | 1,361,474 | 1329.6 | 1,361,675 |
| assets/art/runtime/sins/pride.png | 405,491 | 396.0 | 357,296 | 348.9 | 357,490 |
| assets/art/runtime/sins/pride_layers/bg.png | 1,678,441 | 1639.1 | 1,145,176 | 1118.3 | 1,145,367 |
| assets/art/runtime/sins/pride_layers/body.png | 1,189,107 | 1161.2 | 903,564 | 882.4 | 903,757 |
| assets/art/runtime/sins/pride_layers/mirror.png | 258,495 | 252.4 | 201,978 | 197.2 | 202,173 |
| assets/art/runtime/sins/pride_layers/parts.json | 465 | 0.5 |  |  | 465 |
| assets/art/runtime/sins/pride_layers/smile.png | 296,855 | 289.9 | 223,208 | 218.0 | 223,402 |
| assets/art/runtime/sins/pride_layers/still.png | 1,826,503 | 1783.7 | 1,359,550 | 1327.7 | 1,359,743 |
| assets/art/runtime/sins/pride_portrait.png | 1,898,893 | 1854.4 | 1,434,014 | 1400.4 | 1,434,217 |
| assets/art/runtime/sins/sloth.png | 372,792 | 364.1 | 339,788 | 331.8 | 339,982 |
| assets/art/runtime/sins/sloth_layers/bg.png | 1,119,588 | 1093.3 | 799,584 | 780.8 | 799,775 |
| assets/art/runtime/sins/sloth_layers/body.png | 1,069,532 | 1044.5 | 793,520 | 774.9 | 793,713 |
| assets/art/runtime/sins/sloth_layers/candle.png | 176,305 | 172.2 | 142,600 | 139.3 | 142,795 |
| assets/art/runtime/sins/sloth_layers/flame.png | 18,536 | 18.1 | 16,502 | 16.1 | 16,696 |
| assets/art/runtime/sins/sloth_layers/parts.json | 556 | 0.5 |  |  | 556 |
| assets/art/runtime/sins/sloth_layers/sleep.png | 129,602 | 126.6 | 95,660 | 93.4 | 95,854 |
| assets/art/runtime/sins/sloth_layers/still.png | 1,533,688 | 1497.7 | 1,126,226 | 1099.8 | 1,126,420 |
| assets/art/runtime/sins/sloth_portrait.png | 1,712,629 | 1672.5 | 1,286,840 | 1256.7 | 1,287,043 |
| assets/art/runtime/sins/wrath.png | 350,374 | 342.2 | 301,506 | 294.4 | 301,700 |
| assets/art/runtime/sins/wrath_layers/arms_0.png | 114,889 | 112.2 | 94,252 | 92.0 | 94,446 |
| assets/art/runtime/sins/wrath_layers/arms_1.png | 138,160 | 134.9 | 110,802 | 108.2 | 110,997 |
| assets/art/runtime/sins/wrath_layers/bg.png | 1,070,344 | 1045.3 | 811,232 | 792.2 | 811,422 |
| assets/art/runtime/sins/wrath_layers/body.png | 834,546 | 815.0 | 665,012 | 649.4 | 665,205 |
| assets/art/runtime/sins/wrath_layers/parts.json | 447 | 0.4 |  |  | 447 |
| assets/art/runtime/sins/wrath_layers/still.png | 1,404,618 | 1371.7 | 1,015,650 | 991.8 | 1,015,844 |
| assets/art/runtime/sins/wrath_portrait.png | 1,758,573 | 1717.4 | 1,332,272 | 1301.0 | 1,332,475 |
| assets/art/runtime/strike_empty.png | 58,511 | 57.1 | 44,220 | 43.2 | 44,421 |
| assets/art/runtime/strike_struck.png | 77,374 | 75.6 | 59,178 | 57.8 | 59,380 |
| assets/art/runtime/table/candle_lit.png | 196,515 | 191.9 | 141,284 | 138.0 | 141,483 |
| assets/art/runtime/table/candle_out.png | 206,019 | 201.2 | 147,826 | 144.4 | 148,024 |
| assets/art/runtime/table/glow.png | 10,690 | 10.4 | 6,842 | 6.7 | 7,035 |
| assets/art/runtime/table/master_bust.png | 541,220 | 528.5 | 351,292 | 343.1 | 351,492 |
| assets/art/runtime/table/master_jaw.png | 24,666 | 24.1 | 15,968 | 15.6 | 16,167 |
| assets/art/runtime/table/mat.png | 506,496 | 494.6 | 331,024 | 323.3 | 331,216 |
| assets/art/runtime/table/page.jpg | 728,324 | 711.3 | 1,016,862 | 993.0 | 1,017,054 |
| assets/art/runtime/table/plate.png | 89,503 | 87.4 | 63,528 | 62.0 | 63,722 |
| assets/art/runtime/table/seal_bank.png | 365,386 | 356.8 | 236,522 | 231.0 | 236,719 |
| assets/art/runtime/table/seal_throw.png | 316,953 | 309.5 | 210,584 | 205.6 | 210,783 |
| assets/art/runtime/table/soft_shadow.png | 4,255 | 4.2 | 2,688 | 2.6 | 2,888 |
| assets/art/runtime/table/table.jpg | 673,321 | 657.5 | 922,150 | 900.5 | 922,343 |
| assets/art/runtime/table/table_edge.png | 168,474 | 164.5 | 109,258 | 106.7 | 109,457 |
| assets/art/runtime/throw_hand.png | 82,496 | 80.6 | 66,240 | 64.7 | 66,439 |
| assets/art/spritecook-assets.json | 26,733 | 26.1 |  |  | 26,733 |
| assets/art/ui/candle.png | 237,544 | 232.0 | 185,908 | 181.6 | 186,103 |
| assets/art/ui/coin_single.png | 11,178 | 10.9 | 9,266 | 9.0 | 9,466 |
| assets/art/ui/dice_tray.png | 592,999 | 579.1 | 431,854 | 421.7 | 432,051 |
| assets/art/ui/divider_fleur.png | 60,087 | 58.7 | 50,776 | 49.6 | 50,978 |
| assets/art/ui/divider_small.png | 22,247 | 21.7 | 18,666 | 18.2 | 18,868 |
| assets/art/ui/dropcap_e.png | 92,548 | 90.4 | 76,510 | 74.7 | 76,708 |
| assets/art/ui/dropcap_g.png | 91,491 | 89.3 | 74,790 | 73.0 | 74,988 |
| assets/art/ui/dropcap_l.png | 93,114 | 90.9 | 76,192 | 74.4 | 76,390 |
| assets/art/ui/dropcap_p.png | 90,461 | 88.3 | 72,952 | 71.2 | 73,150 |
| assets/art/ui/dropcap_s.png | 95,207 | 93.0 | 80,086 | 78.2 | 80,284 |
| assets/art/ui/dropcap_w.png | 92,583 | 90.4 | 76,892 | 75.1 | 77,090 |
| assets/art/ui/dropcap_y.png | 97,261 | 95.0 | 80,236 | 78.4 | 80,434 |
| assets/art/ui/icon_coins.png | 54,682 | 53.4 | 46,198 | 45.1 | 46,397 |
| assets/art/ui/icon_die.png | 53,903 | 52.6 | 43,248 | 42.2 | 43,445 |
| assets/art/ui/label_ribbon.png | 115,066 | 112.4 | 84,454 | 82.5 | 84,655 |
| assets/art/ui/log_strip.png | 322,892 | 315.3 | 237,918 | 232.3 | 238,116 |
| assets/art/ui/prompt_page.png | 1,038,770 | 1014.4 | 739,938 | 722.6 | 740,137 |
| assets/art/ui/seal_fast.png | 101,559 | 99.2 | 79,740 | 77.9 | 79,938 |
| assets/art/ui/seal_large_disabled.png | 140,031 | 136.7 | 97,148 | 94.9 | 97,356 |
| assets/art/ui/seal_large_normal.png | 129,695 | 126.7 | 102,240 | 99.8 | 102,446 |
| assets/art/ui/seal_large_pressed.png | 131,190 | 128.1 | 99,358 | 97.0 | 99,565 |
| assets/art/ui/seal_small_disabled.png | 43,177 | 42.2 | 33,710 | 32.9 | 33,918 |
| assets/art/ui/seal_small_normal.png | 42,528 | 41.5 | 34,850 | 34.0 | 35,056 |
| assets/art/ui/seal_small_pressed.png | 44,412 | 43.4 | 30,892 | 30.2 | 31,099 |
| assets/art/ui/sin_strip.png | 357,957 | 349.6 | 267,590 | 261.3 | 267,788 |
| assets/art/ui/strike_empty.png | 86,527 | 84.5 | 71,536 | 69.9 | 71,737 |
| assets/art/ui/strike_struck.png | 97,945 | 95.6 | 78,594 | 76.8 | 78,796 |
| assets/art/ui/turn_banner.png | 228,187 | 222.8 | 184,256 | 179.9 | 184,456 |
| assets/art/ui/window_plate.png | 125,497 | 122.6 | 94,348 | 92.1 | 94,549 |
| assets/art/ui/window_plate_lit.png | 150,659 | 147.1 | 112,032 | 109.4 | 112,236 |
| assets/art/ui/you_tab.png | 34,898 | 34.1 | 27,502 | 26.9 | 27,697 |
| assets/audio/bust.wav | 141,164 | 137.9 | 28,939 | 28.3 | 29,090 |
| assets/audio/coin.wav | 52,964 | 51.7 | 11,107 | 10.8 | 11,258 |
| assets/audio/dice_roll.wav | 48,554 | 47.4 | 10,203 | 10.0 | 10,359 |
| assets/audio/die_land.wav | 10,628 | 10.4 | 2,547 | 2.5 | 2,701 |
| assets/audio/keep.wav | 13,274 | 13.0 | 3,075 | 3.0 | 3,226 |
| assets/audio/pay_big.wav | 194,084 | 189.5 | 39,643 | 38.7 | 39,797 |
| assets/audio/pay_small.wav | 79,424 | 77.6 | 16,451 | 16.1 | 16,607 |
| assets/audio/press.wav | 12,392 | 12.1 | 2,899 | 2.8 | 3,051 |
| assets/audio/skull.wav | 61,782 | 60.3 | 12,899 | 12.6 | 13,051 |
| assets/audio/snuff.wav | 39,734 | 38.8 | 8,419 | 8.2 | 8,570 |
| assets/audio/tick.wav | 4,454 | 4.3 | 1,291 | 1.3 | 1,442 |
| assets/fonts/Cinzel-Bold-NoDigits.ttf | 64,720 | 63.2 | 39,043 | 38.1 | 39,220 |
| assets/fonts/Cinzel-NoDigits.ttf | 64,316 | 62.8 | 37,129 | 36.3 | 37,301 |
| assets/fonts/Digits-Caps.ttf | 3,996 | 3.9 | 3,388 | 3.3 | 3,556 |
| assets/fonts/Digits-CapsBold.ttf | 3,984 | 3.9 | 3,383 | 3.3 | 3,555 |
| assets/fonts/Digits-Title.ttf | 4,024 | 3.9 | 3,400 | 3.3 | 3,568 |
| assets/fonts/IMFellEnglish-Regular.ttf | 194,992 | 190.4 | 125,974 | 123.0 | 126,152 |
| assets/fonts/PirataOne-NoDigits.ttf | 53,092 | 51.8 | 27,556 | 26.9 | 27,731 |
| assets/fonts/PirataOne-Regular.ttf | 56,316 | 55.0 | 29,754 | 29.1 | 29,928 |
| assets/fonts/cinzel_bold.tres | 213 | 0.2 |  |  | 740 |
| dice/config.gd | 1,279 | 1.2 |  |  | 618 |
| dice/demands.gd | 981 | 1.0 |  |  | 640 |
| dice/policies.gd | 4,632 | 4.5 |  |  | 3,692 |
| dice/rules.gd | 6,501 | 6.3 |  |  | 5,275 |
| dice/state.gd | 1,064 | 1.0 |  |  | 792 |
| ui/dice_screen.gd | 67,210 | 65.6 |  |  | 47,191 |
| ui/dice_tutorial.gd | 5,766 | 5.6 |  |  | 3,657 |

## Row 18: export presets

export_presets.cfg has 68 lines and two presets. It is hand-trimmed: only the options listed below are present; every other option takes Godot's default.

### preset.0 "Web" (export_presets.cfg:1-31)

| Key | Value | Line |
|---|---|---|
| name / platform | Web / Web | 3, 4 |
| runnable | true | 5 |
| export_filter | all_resources | 8 |
| include_filter | docs/what-to-test.md | 9 |
| exclude_filter | same 10 globs as iOS | 10 |
| export_path | build/web/index.html | 11 |
| encrypt_pck / encrypt_directory | false / false | 14, 15 |
| variant/extensions_support, thread_support | false, false | 21, 22 |
| vram_texture_compression for_desktop / for_mobile | true / false | 23, 24 |
| html/export_icon | true | 25 |
| html/head_include | script that defines window.isSecureContext as true ("LAN playtest over plain HTTP") | 27 |
| html/canvas_resize_policy | 2 | 28 |
| html/focus_canvas_on_start | true | 29 |
| progressive_web_app/enabled | false | 31 |

No workflow uses it: the only workflow is .github/workflows/ios.yml and it names only "iOS" (ios.yml:113).

### preset.1 "iOS" (export_presets.cfg:33-68)

| Key | Value | Line |
|---|---|---|
| name / platform | iOS / iOS | 35, 36 |
| runnable | true | 37 |
| export_filter | all_resources | 40 |
| include_filter | docs/what-to-test.md | 41 |
| exclude_filter | 10 globs (above) | 42 |
| export_path | build/ios/SinnersGambit.ipa | 43 |
| encrypt_pck / encrypt_directory | false / false | 46, 47 |
| application/app_store_team_id | 5ZPNDCA2QG | 51 |
| application/export_project_only | true (writes an Xcode project) | 52 |
| application/min_ios_version | 15.0 | 53 |
| application/bundle_identifier | com.benbrook.sinnersgambit | 54 |
| application/signature | "" | 55 |
| application/short_version | 0.6.0 (stale in repo; CI overwrites) | 56 |
| application/version | 1 (CI overwrites) | 57 |
| application/targeted_device_family | 2 | 58 |
| application/additional_plist_content | `<key>ITSAppUsesNonExemptEncryption</key><false/>` | 59 |
| application/icon_interpolation | 4 | 60 |
| application/export_method_debug / release | 1 / 0 | 61, 62 |
| icons/icon_1024x1024 | res://assets/icons/icon_1024.png (the only icon slot set) | 63 |
| storyboard/image_scale_mode | 3 | 64 |
| storyboard/use_custom_bg_color / custom_bg_color | true / Color(0,0,0,1) | 65, 66 |
| user_data/accessible_from_files_app | false | 67 |
| user_data/accessible_from_itunes_sharing | false | 68 |
| Orientation | not in the preset; project.godot:25 `window/handheld/orientation=1` (portrait) | |
| Launch screen image | not in the preset (no storyboard/custom_image@2x/@3x); boot splash project.godot:10-13 (splash.png, stretch_mode 4, black) | |
| Privacy keys | none set: no privacy/*_usage_description, no privacy/*_access_reasons, no privacy/collected_data/*, no privacy/tracking_* | |
| capabilities/* | none set | |

Godot 4.7.2 has these iOS options (strings in the editor binary): privacy/camera_usage_description, microphone, photolibrary, location, calendar, address_book, documents/desktop/downloads folders, network/removable volumes (each with _localized), privacy/file_timestamp_access_reasons, system_boot_time_access_reasons, disk_space_access_reasons, user_defaults (`privacy/%s_access_reasons`), privacy/tracking_enabled, privacy/tracking_domains, privacy/collected_data/%s/{collected,linked_to_user,used_for_tracking,collection_purposes}, and the binary contains the file name PrivacyInfo.xcprivacy (the exporter writes one into the Xcode project from those options). Their default values were not checked: no iOS template here to run the Xcode export.

### What ios.yml does with the presets

- Triggers: workflow_dispatch and tags `v*` (ios.yml:7-10). Runner xcode-27 (19), Godot 4.7.2 (13), Xcode 27 release with SDK 27+ (46-55).
- Team ID read from export_presets.cfg (34) unless secret APPLE_TEAM_ID is set (33); written back with sed (100).
- short_version set to ui/version.gd VERSION (96, 101; ui/version.gd:7 is 0.30.0); version set to 100 + run number (98, 102); BUILD and COMMIT stamped into ui/version.gd (103, checked 105-106). These edits happen in the CI checkout only.
- Import (77-80), tests/load_check.gd (82-84), tests/run_all.sh (86-88), then `--export-release "iOS" build/ios/SinnersGambit.ipa` (113), expects build/ios/SinnersGambit.xcodeproj (114).
- xcodebuild archive unsigned (133-140), exportArchive with automatic signing, method app-store-connect, destination upload (148-169).
- Sets TestFlight What to Test (en-US) from docs/what-to-test.md via the App Store Connect API; empty file fails the step; app found by bundle id com.benbrook.sinnersgambit hard-coded (197); waits up to 45 min for the build (199-206).
- The Web preset: not used by any workflow.
- ios.yml:5 comment "Same pipeline as Sumo Scuffle (its docs/IOS.md covers setup)".

## Row 19: store readiness

| Item | Fact | Where |
|---|---|---|
| Credits screen | none. No "credit", "licen", "copyright" in ui/*.gd or ui/main.tscn outside dice_*; "OFL" appears once, in a code comment | TS:20 |
| Screens built | main menu has Play, How to play, Last match log, Test notes, Version line; no credits/licences entry | TS:3398-3406 in `_build` (TS:3266) |
| Licence text in the build | none: the *-OFL.txt files are TextFile, not in include_filter, absent from inv/pck_list.txt | export_presets.cfg:41 |
| Repo LICENSE / README | absent at the root (no LICENSE*, README*, COPYING*). Tracked READMEs only: assets/art/master/README.md, sim/demand_probe/README.md | git ls-files |
| Font licence files | assets/fonts/Cinzel-OFL.txt, EBGaramond-OFL.txt, IMFellEnglish-OFL.txt, PirataOne-OFL.txt | |
| Fonts and their name tables | Cinzel.ttf, Cinzel-NoDigits, Cinzel-Bold-NoDigits: family "Cinzel", "Copyright 2020 The Cinzel Project Authors". EBGaramond.ttf and all four Digits-*.ttf (Caps, CapsBold, Text, Title): family "EB Garamond", "Copyright 2017 The EB Garamond Project Authors". IMFellEnglish-Regular and -NoDigits: "IM FELL English", "(c) 2007 Igino Marini ... With Reserved Font Name IM FELL English Roman" (the OFL.txt says 2010). PirataOne-Regular and -NoDigits: "Pirata One", Rodrigo Fuenzalida, Nicolas Massi, Reserved Font Name 'Pirata One'. All 12 name tables carry the OFL licence string (nameID 13) | fontTools read of assets/fonts/*.ttf |
| Fonts without a file of their own name | Digits-Caps, Digits-CapsBold, Digits-Text, Digits-Title (EB Garamond by name table; covered by EBGaramond-OFL.txt only by that). Digits-Text.ttf is reachable (TS:18) and ships | |
| Modified fonts keeping the original family name | *-NoDigits.ttf and Digits-*.ttf report the original family (Cinzel, EB Garamond, IM FELL English, Pirata One) in nameID 1; reachable ones: IMFellEnglish-NoDigits (TS:17), Digits-Text (TS:18) | |
| Privacy keys in the preset | none (see row 18). No usage descriptions (NSCameraUsageDescription etc.), no access reasons, no collected-data entries | export_presets.cfg:49-68 |
| PrivacyInfo.xcprivacy in the repo | none; Godot 4.7.2 writes one at Xcode export from the privacy/* options (file name in the binary); not seen here | |
| additional plist | only ITSAppUsesNonExemptEncryption = false | export_presets.cfg:59 |
| Test notes switch | `static var test_notes := true` with the comment "on for now, Ben 2026-11-29 ... off for a release build" | TS:103 |
| Where it shows | main menu: small "Test notes" button, `visible = test_notes` | TS:3403-3406 |
| | pass-the-phone page: "Test notes" row under Log and Menu, only built when test_notes | TS:2227-2229 in `_page_pass` (TS:2213) |
| | the card shows FileAccess text of res://docs/what-to-test.md, or "No test notes in this build." if empty | TS:104, 673-690 |
| Release switch | nothing sets test_notes from a build flag or feature tag; it is a source constant. Tests flip it at runtime (tests/table_test.gd:1052-1055) | |
| What ios.yml does with docs/what-to-test.md | sets it as the build's What to Test (en-US) in App Store Connect, PATCH or POST betaBuildLocalizations; fails if empty | ios.yml:171-217 |
| The file today | 10 lines, starts "0.30.0: new layout ..." (851 chars in the pack); bundled into the app by include_filter | docs/what-to-test.md:1-10, export_presets.cfg:41 |
| Version shown | "Version 0.30.0" plus " (BUILD)" when CI stamped it | TS:3407, ui/version.gd:7-9 |

## Files

- inv/ios.pck, inv/pck_list.txt: the pack from the repo's preset.
- inv/ios_slim.pck, inv/pck_slim.txt: the pack with the proposed exclude_filter (on the copy).
- inv/ship.py, inv/pck.py, inv/verify.py, inv/newfilter.txt, inv/dead_rows.tsv, inv/reach_set.json, inv/chk/loadall.gd, inv/tt_ios*.log.
- inv/projcopy: the copy (about 1 GB; safe to delete).


## Part 3: 16. Rules vs words

### Rules vs words (code at 63bd3b6, branch feat/layout-v2)

Sources: `game/sins.gd` (cards), `game/config.gd` (numbers), `game/rules.gd` (behaviour), `ui/table_screen.gd` (shown words), `docs/step1-rules.md` (rules doc). Line numbers are of those files. "TS" = ui/table_screen.gd, "R" = game/rules.gd, "C" = game/config.gd, "S" = game/sins.gd, "D" = docs/step1-rules.md.

Shared facts used below:
- Costs are read by `Sins.cost` = `cfg[key + "_cost"]` (S:138-139). Tier 1 has no `_cost` key, so 0.
- Free attacks: `FREE_KEYS := ["strike", "aura", "superiority", "bite"]` (R:69); `free_attack` true in the final round (any seat, the leader included) or when `mine < top and top - mine <= free_gap` (150) (R:277-286, C:50). Cut a Deal, Allure, Grasp never free.
- One ability a turn: `if not copy and not p.used.is_empty(): return ONE_A_TURN` (R:543-544). Spark out of turn is not counted (R:525-529).
- In Purgatory every ability is blocked except Glance (`if p.purgatory and key != "glance"`, R:521-522). Passives off in Purgatory: Vig (R:255), Drip (R:231).
- "Twice running" at 3-4 players: refused while the last target is the same, with no time limit (`_running` returns true for >2 seats, R:822-825). At 2 players: refused on the user's next turn only (R:825).
- Rests for Whisper, Glance, Feast: `s.turn_count - last_used <= seats.size()` refuses on the next own turn (R:592, R:637, R:666), at any table size.
- The in-match Sin card (tap a window) adds: "Tier 1, free ... Tier 2, costs N ... Tier 2 opens when you reach 350 points and stays open. One ability on your turn, before or after the roll. No abilities in Purgatory." plus, for FREE_KEYS Tier 2s, "X is free in the final round, and when you are within 150 points of the leader and not the leader." (TS:972-974). The Sin pick sheet shows only "free" / "N, from 350 points" and the card text, no free-attack line (TS:4288-4292).

## Abilities

| Ability | Card text (sins.gd) | On-screen words (TS line) | Rules doc (D line) | What rules.gd does | MISMATCH |
|---|---|---|---|---|---|
| Spark of Rage | S:65 "Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round." No 2p variant. | Row: "Free" (_short TS:2074-2075) / "They reroll their %d" (_row_out TS:3916); off: "No 5 or 6" (TS:2096-2097), "Once a round" (TS:2140-2141). Hint armed: "Tap a player with a 5 or 6: they reroll it." (TS:4161). Out of turn: "%s: tap a window with a 5 or 6." (TS:4189), button "Spark" on Wrath's window (TS:1744). Badge: "reroll P%d's %d" (TS:3687). Result: "%s's %d was rerolled: it came up %d." (TS:1418). Die picked by UI: target's highest 5/6 (`_spark_die` TS:1146-1152). | D:52 same words as card. D:61 "Every other player's roll result that has a 5 or 6 shows a Spark of Rage button ... on Wrath's own turn the ability button is not shown while no other player's roll has one". D:46 Spark picks the target's 6, else 5. | Any index showing >= spark_min 5 accepted (R:577); the die is rerolled 1-6 and the score changes by the difference times last_mult (R:714-716, R:842-847); on 1-3 the target loses spark_loss 10 (R:718-719, C:20). Once a round = `spark_used`, reset only at the start of Wrath's own turn (R:356, R:528-529, R:550-551). Out of turn allowed in any phase but SWAP and OVER (R:525-529). Cost 0. | Card vs code: no. Rules doc D:61 vs screen: yes. The screen shows one Spark button on Wrath's window out of turn (TS:1740-1750), not a button per roll; on Wrath's own turn the Spark row is always shown, greyed "No 5 or 6" (TS:3830-3855 rows always drawn; TS:2096). Also: a reroll to 4-6 changes the score up or down; the card only names the 1-3 case (not contradicted). |
| Vengeful Strike | S:66 "The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running." 2p S:90 "The other player chooses: lose 50, or lend you a die for your next 2 turns. Not two turns running." | Row: "-50: they lose 50 or lend a die" / "Free: they lose 50 or lend a die" (TS:3913, 3918). Badge "-50 or a die" (TS:3681). Choices on target's window: "Lose 50" and "Lend a die" · "2 turns" (TS:3768-3770). Hint: "Tap a player: they lose 50 or lend you a die for your next 2 turns." (TS:4166). Event: "...who chose to give a die for 2 full rounds." (TS:556). Off: "Last target" (TS:2118-2119), "Next turn" (TS:2100-2101), "2 dice left" (TS:2116-2117). Sin card adds free line (TS:974). | D:52 "(50)" same words. D:42 free in final round / within 150. D:74 "Wrath 2 full rounds". D:69 two-player reading. | Pays cost_now: strike_cost 50 or 0 when free (R:707-709, C:21). Choice points: target loses strike_loss 50, floored at 0 (R:729, C:22). Choice die: target must spare a die (`dice - held > min_dice` 2, R:143-145, R:580-581); loan for strike_rounds 2 of the taker's turns after this one (R:727, R:851-855, R:326-337, C:23). Same target refused while last_target matches (R:564-565). | No for the rule. Words: event line says "2 full rounds" (TS:556) where card and choice button say "next 2 turns" / "2 turns"; same length in code (taker's next 2 turns). The card text has no free-attack words; only the in-match Sin card adds them (TS:974); the Sin pick sheet does not (TS:4288). |
| The Vig | S:68 "Always on. When another player buys a die, 20 of its price goes to you." | Passive row: "Always on: +20 a buy" (TS:3947-3948, drawn by TS:3835). Event: "The Vig: %s gained %d from the die %s bought." (TS:1034). | D:53 same words. D:44 "The Vig still pays Greed 20 of it." | On any other seat's buy, a Greed not in Purgatory gains n x vig 20 (R:252-257, R:269-271, C:24). The buyer pays die_cost 50 (R:265). | No. (Not paid while Greed is in Purgatory, R:255; card silent, covered by the general rule.) |
| Cut a Deal | S:69 "The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running." 2p S:91 "...Not two turns running." | Row: "-10: pay 50 or lend a die" (TS:3913, 3920). Badge "pay 50 or a die" (TS:3683). Choices: "Pay 50" and "Lend a die" · "1 turn" (TS:3768-3770). Hint: "Tap a player: they pay you 50 or lend you a die for your next turn." (TS:4166). Off: "Can't pay" (TS:2124-2125). Result card line adds " It cost 10." (TS:1390-1391). | D:53 "(10)" same words. D:34, D:44: costs 10, target pays 50. D:42 "Cut a Deal is never free." | Pays deal_cost 10 (R:707-709, C:25), never free (not in FREE_KEYS R:69). Points: target pays deal_pay 50 to the user, only if they have 50 (R:584-588, R:730-732, C:26). Die: loan for deal_rounds 1 (R:727, C:27). | No. |
| Whisper of Desire | S:71 "Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running." No 2p variant. | Row: "your lowest for a higher die" (TS:3921-3922). Hint armed: "Tap a player: your lowest die swaps for their highest one before your roll is scored." (TS:4158-4159). SWAP hint: "Swap a die before scoring, or score the roll." (TS:4199-4200). Badge: "+%d: your %d for %d" (TS:3691-3698). Off: "To 1000" (TS:2106-2107), "No higher die" (TS:2108-2109), "Next turn" (TS:2101). Result: "Your %d for %s's %d." (TS:1425). `cross_mark()` "to 1000" (TS:473-474) is defined but never called. | D:54 same words. D:44 "Whisper of Desire takes the best swap for you (your lowest die for the target's highest it may take)". D:62 "A die whose swap would be what takes Lust to 1000 is switched off and marked "to 1000"; if every swap would, the Whisper button is switched off with the reason." | Offered before scoring only if Lust entered the turn out of Purgatory, has used nothing, a pair exists and the rest allows it (R:185-189). `whisper_best` takes the allowed swap with the largest point gain, ties broken by Lust's lowest die then their highest (R:419-437); a swap whose result reaches win 1000 from below is skipped (R:393-405, R:426), so a lesser swap is taken when the lowest-for-highest one crosses. Rest: not on the next own turn (R:592-593). | Yes, small: (1) when the lowest-for-highest swap would reach 1000, the code makes the next best allowed swap (R:426); the card reads as if no swap is made ("unless that would take you to 1000"). (2) D:62 says the refused die is marked "to 1000"; no die is marked now (cross_mark unused); a target whose only swaps cross is greyed "To 1000" on its window (TS:3652-3654, 2106). (3) Row says "a higher die", card says "their highest" (code takes the highest gain, which is their highest die except in case 1). |
| Entangling Allure | S:72 "Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them." 2p S:92 "If you and the other player both rolled the same number, you each pick one of your dice in secret. If your picks match, you keep theirs. If not, you swap them." | Row: "-10: 2 who share a number" (TS:3923-3924), off "No pair" (TS:2098-2099). Hint: "Tap two players who share a number: on a secret match you keep one die, else they swap." (TS:4170); after a match "Both picked a %d: tap whose die you keep." (TS:4169). Badges "shares a %d", "picked", "take the %d", "2 dice left", "No match" (TS:3633-3646). Pass page: "%s used Entangling Allure. Your pick is secret: keep the screen to yourself." (TS:2473). Stakes: "Match and %s keeps one of these dice. No match and you two swap them." (TS:2529-2533). | D:54 "(10)" same words. D:40 only on two players who share a die value. D:65 phone passed to each, picks shown together. D:70 two-player version, "nothing is taken from a player on 2 dice". | Pays allure_cost 10 (C:28), never free. Pairs must share a value; at 3-4p Lust is excluded, at 2p Lust is one of the two (R:461-472, R:615-631). Match (same face): Lust gains one of the dice for good, from the owner Lust picks when both can spare, else the one who can; none if neither can spare (R:757-766, TS:1279-1304). No match: the two faces swap in the last rolls only; no points change (R:767-769; R:14 header). | No for the rule. Note: "they swap them" moves faces in already-scored rolls; no score changes (R:14, R:767-769). The card does not say so (not a contradiction). Row "2 who share a number" at 2p is "you and the other player" in code (R:468). |
| Green-Eyed Glance | S:74 "Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running." | Row: "copy %s's %d" (TS:3925-3927); short "Copy a %d" (TS:2080-2082). Armed bottom button "Roll with Glance" / "One die shows %s's %d." (TS:2166-2169). Hint: "One of your dice shows %s's %d and is not rolled." (TS:4173-4175). Off: "No low die" (TS:2112-2113), "No roll yet" (TS:2138-2139), "Next turn" (TS:2101). Roll note: "Green-Eyed Glance: the last die is the copied %d, not rolled." (TS:526). | D:55 same words. D:36 replaces a die, not on two Envy turns running. D:40 takes the highest; in Purgatory can be used and takes a low die. D:29 "While you are in Purgatory you cannot buy or use abilities." | FATE phase only (R:534-539). `glance_pick` takes the highest face among other players' last rolls; in Purgatory the highest face 1-3 (R:477-492). The roll then rolls dice-1 and appends the copied face (R:172-182). Refused on the next own turn (R:637-638). Allowed in Purgatory (R:521). Not a "target" for Superiority (R:11-12; use does not call _targeted, R:771-776). | Card vs code: no. Other words vs code: yes. The in-match Sin card says "No abilities in Purgatory." (TS:972) and D:29 says no abilities in Purgatory; Glance works in Purgatory (R:521). |
| Jealous Grasp | S:75 "Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running." 2p S:93 "...since your last turn, or Slow Drip if it paid out since then. Not two turns running." | Row: "-20: copy Spark, Feast" or "copy a free ability" (TS:3928-3932); Copy rows "Copy Spark" etc. (TS:3892). Hint: "Pick what to copy, for 20: it works as it does for its owner." (TS:4145-4147). Off: "Nothing to copy" (TS:2110-2111), "Not used" (TS:2132-2133). Drip copy off: "Scored 120+" (TS:2130-2131). Event "copied Slow Drip: 40 more." (TS:596). | D:55 "(20)" same words. D:42 Grasp 20. D:69 "Jealous Grasp's "not the same one twice running": with one opponent ... it means not on two of your turns running." | Pays grasp_cost 20 (R:707-709, C:29), never free. Can copy only GRASP_OK spark, whisper, feast, drip (S:98, R:644-645) seen in t1_log since Envy's last turn (R:495-504). Same one twice running: refused if `last_grasp == key` and `_running` (R:648-649). The copy then runs the copied ability's own checks with copy=true (R:650-653): Drip copy needs Envy's own last score under drip_under 120 (R:674-676); Feast copy needs Envy's own Feast rest, a spare die and a 4-6 (R:665-673); Whisper copy needs Envy's own Whisper rest and no crossing (R:592-613). | Yes. (1) 2-player card says "Not two turns running." (S:93); code refuses only the same ability on the next turn (R:648-649), so a different copy on two turns running is allowed. (2) Slow Drip copy also needs Envy's own roll to have scored under 120 (R:674-676); the card says only "if it paid out since then" (S:75). (3) Shown reason strings say "this round" ("Not used this round.", "No Tier 1 ability to copy this round.", R:647, R:661; unreached page text "Copy a Tier 1 ability used this round." TS:2558); the card and code window are "since your last turn" (R:500). |
| Hubris | S:77 "Declare before you roll. If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50." | Row: "Beat %d: about %d%%, +80 or 0" (TS:3933-3935); short "Beat %d" (TS:2078-2079). Armed bottom: "Roll with Hubris" / "Beat %d: about %d%%. Win: +80. Lose: 0." (TS:2162-2164). Hint: "Beat %d and the roll scores 80 more; fail and it scores 0." (TS:4171-4172). Roll note: "Hubris: it beat %d, so the score includes 80 more." / "it did not beat %d, so the roll scores 0." (TS:529-532). Odds: `hubris_odds(p.dice, bar)` (TS:3955-3968). | D:56 same words. D:34 "A won Hubris scores the roll plus 80". D:63 "The 50 is for the roll, not for each die: ... the 50 stays." | FATE phase (R:534). Bar = previous seat's last_score; 50 (hubris_first) on the match's first turn (R:148-159, C:30). Won if scored > bar: roll x 100% + hubris_win_add 80 (R:216-222, C:34-35). Lost: 0 (R:223-226, hubris_fail_loss 0, C:36). No result in Purgatory (R:215). | Card vs code: no. D:63 says "the 50 stays"; the bonus is 80 (C:35). The odds shown use `p.dice` fair dice (TS:2164, 3935, 3955-3968) and ignore a pending Lethargic Aura (one die rolled twice, lower kept, R:175-177), so the odds overstate when Pride is slowed. |
| Superiority | S:78 "Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20." | Confirm row: "Confirm Superiority" with "-40" or "Free" (TS:3842-3843, 4133-4135). Row: "-40: first attacker loses 20" / "Free: ..." (TS:3913, 3936-3937). Hint: "The first player to target you loses 20." (TS:4152-4153). Tag "Superiority armed" / "Armed" (TS:1766-1768), "Armed: -20" (TS:1723). Off "Armed" (TS:2136-2137). Sin card free line (TS:974). | D:56 "(40)" same words. D:64 "Pride pays 40 in their own Gambit Phase to arm it until their next turn." D:42 free in final round / within 150. | GAMBIT phase; pays cost_now 40 or 0 (R:707-709, C:39, R:69). `armed` until it fires or Pride's next turn (R:357, R:793). Fires once on the first `_targeted` (Spark, Strike, Deal, Whisper, Allure, Bite, Aura; not Glance), attacker loses superiority_loss 20 (R:832-838, C:40). | Yes, words only: the card says "Pay 40" (S:78) and the pick sheet shows "40, from 350 points" (TS:4288) with no free-attack line; code makes it free in the final round and within 150 of the leader (R:69, R:277-291). Only the in-match Sin card (TS:974) and the row ("Free") say so. |
| Feast | S:80 "Your lowest 4, 5 or 6 goes to the pot and you gain 90. Not two turns running." | Row: "+90, your %d goes to the pot" (TS:3938-3940). Confirm row "Confirm Feast" "+90" (TS:3842-3843, 4129-4130). Hint "Your %d goes to the pot for 90." (TS:4149-4151). Off: "No 4, 5 or 6" (TS:2114-2115), "2 dice left" (TS:2116-2117), "Next turn" (TS:2101). Event: "a %d went to the supply for %d points." (TS:590). Result: "Your %d went to the pot for %d." (TS:1441). Die picked by UI: lowest scoring face (`_feast_die` TS:1136-1142). | D:57 same words. D:38 "Feast gains 120, not 150". D:42 "Feast 90 (was 120)". D:46 Feast picks your lowest 4, 5 or 6. | GAMBIT; any chosen die scoring > 0 (R:672-673); the die leaves last_roll, dice -1, supply +1, +feast_gain 90 (R:795-801, C:41); score of the roll unchanged. Needs a spare die (R:668-669) and the rest (R:666-667). | Card vs code: no. D:38 still says 120 (C:41 is 90; D:42 gives 90). Event line says "supply" (TS:590), card and result say "pot". |
| Voracious Bite | S:81 "Steal 20 from a player. Not the same player twice running." 2p S:94 "Steal 20 from the other player. Not on two turns running." | Row: "pay 20, take 20 from a player" / "Free: take 20 from a player" (TS:3941-3944). Badge "you %s, P%d -%d" (TS:3675-3677). Hint "Tap a player to take 20 of their points." (TS:4154-4155). Sin card free line (TS:974). | D:57 "(20)" same words. D:42 free late. | Pays bite_cost 20 or 0 (C:42, R:69); steals up to bite_steal 20, floored by the target's points (R:802-808, C:43). Same target refused (R:564-565). | No for the rule. Card text has no free-attack words (only the in-match Sin card adds them, TS:974; the pick sheet does not, TS:4288). |
| Slow Drip | S:83 "Always on. When your roll scores under 120 and you are not in Purgatory, gain 40 more." | Passive row "Always on: +40 under 120" (TS:3949-3950). Roll note "Slow Drip: under 120, so 40 more." (TS:533-534); short "Slow Drip: 40 more." (TS:2016-2017). | D:58 same words. D:42 "Slow Drip under 120 (was 60)". | In settle: a Sloth not in Purgatory after the roll whose `scored` < drip_under 120 gains drip_gain 40 (R:229-234, C:44-45). An escape roll counts (p.purgatory is false after escape, R:202-205). | No. |
| Lethargic Aura | S:84 "On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10." | Row "-30: they roll worse, you +10" / "Free: ..." (TS:3913, 3945-3946). Badge "you %s, P%d slowed" (TS:3678-3679). Hint "Tap a player: next turn they roll one die twice and keep the lower, and you gain 10." (TS:4156-4157). Roll note "Lethargic Aura: your first die was rolled twice and the lower kept." (TS:527-528). Tag "Lethargic" (TS:1769-1770). | D:58 "(30)" same words. D:42 free late. | Pays aura_cost 30 or 0 (C:46, R:69); sets `lethargic`; the target's next roll rolls its first die twice and keeps the lower (R:170-179); the user gains aura_gain 10 whether paid or free (R:812, C:47). | No for the rule. Card text has no cost or free-attack words; the in-match Sin card shows "costs 30" and the free line (TS:972-974); the pick sheet shows "30, from 350 points" without the free line (TS:4288). |
| Buy a die | No card. | Row "Buy a die": "-50, %s next turn" with `dice_text(p.dice + 1)` (TS:3859); off: "No buying in Purgatory", "After your roll", "Bought this turn", "The pot is empty", "Need 50" (TS:3862-3871). Note after buying: "You bought a die for 50. You roll it from your next turn." (TS:1027). | D:9 "A die costs 50". D:25 "50 points from the supply ..., at most one die a turn ... You roll it from your next turn." | GAMBIT only (so not after a Purgatory roll, phase END) (R:245-249); min of supply, points / die_cost 50, buys_a_turn 1 - bought (R:249, C:14-15); pays 50, dice +1, supply -1, Vig paid (R:261-272). | Small display yes: "N dice next turn" counts `p.dice + 1`, which includes a borrowed die that goes back at the end of this turn and leaves out a lent die that comes back (loans returned in pass_turn R:326-337). Rule: no. |
| Purgatory | No card. | HOWTO TS:75 (below). Hint: "Every die shows 1, 2 or 3." / "No 1, 2 or 3: still in." + " Next turn, roll at least one 1, 2 or 3 to get out." (TS:4190-4192); FATE: "Roll at least one 1, 2 or 3 to get out." (TS:4197-4198). Roll notes TS:515-522. Bottom "Roll to escape" (TS:2172). Sin card "No abilities in Purgatory." (TS:972). | D:19 all 1-3: 0 and turn ends. D:29 "While you are in Purgatory you cannot buy or use abilities." D:30-31 one low die frees you; the escape roll is never checked for Purgatory. D:7 no win in Purgatory. | Out of Purgatory: all dice <= low_max 3 puts you in (R:207). In Purgatory: `low >= escape_lows` (1) frees you, else you stay (R:202-205, C:13); never re-checked on the escape roll; score 0 while in (R:208); phase END (R:236). Buying and abilities blocked except Glance (R:246, R:521). final_leader skips Purgatory (R:300). | Yes: D:29 and the Sin card (TS:972) say no abilities in Purgatory; Glance is allowed there (R:521, and D:40 itself). |

## How to play (HOWTO, TS:72-81)

| Line | Text | Code / config / rules doc | MISMATCH |
|---|---|---|---|
| TS:73 | "Reach 1000 and that round is the last: then the highest score of 1000 or more wins." | `final_leader` needs a seat out of Purgatory on >= win 1000 at the end of the round (R:296-304, R:338-344, C:16); a tie goes to the later seat (R:302, R:307-316). D:7 same, plus tie and Purgatory. | Yes, partial: a player who reaches 1000 and then drops below it, or is in Purgatory when the round ends, does not make it the last round (R:300); the tie-break (later seat) and "out of Purgatory" are not on the card (they are on the winner screen, TS:2198-2200, and in the roll note TS:520). |
| TS:74 | "On your turn, roll all your dice once. A 4, 5 or 6 scores 40, 50 or 60." | `face_score` f x face_points 10 for f > low_max 3 (R:121-122, C:11-12); roll rolls every die once (R:173-178). | No (Glance's die is not rolled, R:173, which is the card's exception). |
| TS:75 | "If every die shows 1, 2 or 3 you are in Purgatory: no score, and your turn ends. On your next turn, one die showing 1, 2 or 3 gets you out." | R:207-208, R:236; escape_lows 1 (R:204, C:13). D:19, D:30. | No. (The card does not say that a roll with no 1, 2 or 3 keeps you in, R:204-205; the hint does, TS:4192.) |
| TS:76 | "After rolling you can buy one die a turn for 50." | max_buy: GAMBIT, buys_a_turn 1, die_cost 50 (R:245-249, C:14-15). D:25. | No (not in Purgatory, R:246 phase END; not on the card). |
| TS:77 | "Each Sin has two abilities. Tap a Sin's window to read them. The second opens at 350 points." | tier2_at 350, open for good (R:368-369, R:553-554, C:18). Window tap opens the Sin card (TS:1118-1123). | No. |
| TS:78 | "One ability a turn, before or after you roll." | ONE_A_TURN (R:543-544); Hubris and Glance before the roll (R:534-535), Whisper before scoring (R:536-537), others after (R:533). Spark out of turn does not count (R:525-529). D:24, D:40. | No (Spark on another's turn is extra; not on the card). |
| TS:79 | "Talk and make deals. Promises are not binding." | No deal mechanic in code (gifts cut, rules.gd header R:35). D:23, D:26 "Deals are talk only." | No. |
| TS:80 | "Then pass the phone." | pass_turn, handover page "Pass the phone to" (TS:1051-1073, 2233). | No. |

Not on the HOWTO card at all (fact, not a mismatch of a line): the free-attack rule (R:69, R:277-286), the 2-dice floor (R:143-145, C:10), the 6-dice pot (C:8), points never below 0 (R:367).

## Every mismatch found

1. Spark of Rage, D:61: the doc says a Spark button shows on every other roll with a 5 or 6, and on Wrath's turn the button is hidden with no 5/6. Code: one "Spark" button on Wrath's window out of turn (TS:1740-1750); on Wrath's turn the row is always drawn, greyed "No 5 or 6" (TS:3830-3855, 2096-2097).
2. Vengeful Strike / Cut a Deal event line says "give a die for 2 full rounds" / "1 full round" (TS:556, TS:561, TS:1421) while the card and the choice button say "lend you a die for your next 2 turns" / "2 turns" (S:66, TS:3770). Same duration in code (R:326-337); different words.
3. Whisper of Desire card: "your lowest die for their highest, unless that would take you to 1000" (S:71). Code takes the next best allowed swap when that one crosses 1000 (R:419-437, R:426).
4. Whisper of Desire, D:62: refused die "marked "to 1000"". No die is marked (`cross_mark` TS:473 never called); a target whose swaps all cross is greyed "To 1000" (TS:3652-3654, 2106-2107).
5. Whisper row "your lowest for a higher die" (TS:3922) vs card "for their highest" (S:71).
6. Green-Eyed Glance vs the Sin card's "No abilities in Purgatory." (TS:972) and D:29: Glance is allowed in Purgatory (R:521; D:40, S:74).
7. Jealous Grasp 2-player card "Not two turns running." (S:93): code refuses only the same copied ability on the next turn (R:648-649); a different copy on consecutive turns is allowed.
8. Jealous Grasp card says Slow Drip can be copied "if it paid out since then" (S:75); code also needs Envy's own last roll to score under 120 (R:674-676, shown "Scored 120+" TS:2130-2131).
9. Jealous Grasp reason strings say "this round" (R:647 "Not used this round.", R:661 "No Tier 1 ability to copy this round."); card and code window are "since your last turn" (S:75, R:495-504).
10. Hubris, D:63: "The 50 is for the roll ... the 50 stays"; the bonus is 80 (C:35, R:222).
11. Hubris odds shown (TS:2164, TS:3935) ignore a pending Lethargic Aura on Pride (R:175-177; `hubris_odds` uses plain dice, TS:3955-3968).
12. Superiority card "Pay 40 to arm it" (S:78) and the pick sheet "40, from 350 points" (TS:4288): it is free in the final round and within 150 of the leader (R:69, R:277-291). Only the in-match Sin card (TS:974) and the row say so.
13. Vengeful Strike, Voracious Bite, Lethargic Aura: card texts carry no free-attack words (S:66, S:81, S:84); the Sin pick sheet shows no free line (TS:4281-4294); only the in-match Sin card (TS:974) does.
14. Feast, D:38: "Feast gains 120"; config is 90 (C:41; D:42 agrees with 90).
15. Feast event line says "supply" (TS:590); card, row and result say "pot" (S:80, TS:3940, TS:1441).
16. Purgatory, D:29 "you cannot buy or use abilities" vs Glance allowed (R:521). (Same as 6.)
17. Buy a die row "N dice next turn" (TS:3859) counts `p.dice + 1`, which includes borrowed dice that go back at the end of the turn and excludes lent dice that come back (R:326-337).
18. HOWTO TS:73 "Reach 1000 and that round is the last": the final round also needs the player out of Purgatory and still on 1000 at the round's end (R:296-304); tie to the later seat not stated (R:302).

Code comments found stale while checking (not shown to players): R:10 "In Purgatory no ability works, the passive ones included" (Glance works, R:521); R:31 "it gains 120" (90, C:41); R:218 "100 percent of the roll plus 50" (80, C:35); C:16 "end your own Fate Phase on this or more ... and you win" (no win on the spot since 0.25.0, R:37-39).


## Part 3: 21. Docs truth

### Docs vs the code as it stands (63bd3b6, branch feat/layout-v2)

Skipped as asked: docs/layout-v2.md, docs/layout-audit.md section 8. Also skipped: docs/full-inventory.md, which appeared in docs/ during this run (05:53) and is new. "TS" = ui/table_screen.gd, "R" = game/rules.gd, "C" = game/config.gd, "S" = game/sins.gd.

Facts checked once and used below:
- `ui/main.tscn` runs `ui/main.gd` (main.tscn line 3, 10), which adds TableScreen with `menu_first = true` (ui/main.gd:1-13): the app opens on step 1's main menu. Dice poker (`ui/dice_screen.gd`) is not opened by anything in the app.
- The result card is built (TS:814-817) and hidden at every new match (TS:311); no line sets `result_card.visible = true`. `_show_result` (TS:1367-1409) writes `flash` and `flash_line` instead. `_fill_result` only runs if the card is visible (TS:3152-3153), so it never runs.
- The table's Menu holds: Match log, Restart match, Back to Sin selection, Main menu, How to play, Close (TS:3420-3423).
- Turn screen top bar: "ROUND n · TO 1000" (or "FINAL ROUND · BEAT n" in its place), the pot, Menu (TS:1588-1612). No Log button in the top bar.
- Pass page top bar: round, pot, Menu; Test notes on its own row while `test_notes` (TS:2215-2229). No Log button.
- `view = "ability"` is set only for Entangling Allure (TS:1096, TS:1216), so `_view_ability`'s non-Allure branches (target rows, dice rows, the target's choice page, Grasp page, Feast/Whisper/Spark pages, TS:2475-2650) are not reached.
- Fonts in table_screen: IM Fell English (no-digits file) for the main menu title only (TS:17, 135, 243-245, 3389-3390), Cinzel 600 and 700 by weight axis (TS:246-253), EB Garamond for sentences (TS:254-255, 3269). Pirata One is loaded only by ui/dice_screen.gd:14. assets/fonts also holds EBGaramond.ttf and Digits-*.ttf.
- Functions defined but never called: `_passive_label` (TS:2052), `_gold_line` (TS:1990), `cross_mark` (TS:473), `_actions` (TS:2047).
- `ui/version.gd` VERSION is "0.30.0".
- build/ is gitignored (.gitignore:7); this checkout has no build/sim_step1/out/ and no build/sim_step1/table_sim_feast2.gd.

## CLAUDE.md

| file:line | Quoted text | What the code does instead |
|---|---|---|
| CLAUDE.md:8 | "a Sin card behind each Sin's name" | The Sin card opens from a tap on a Sin's window (`_on_window` -> `_on_sin`, TS:1118-1123, 965-976). |
| CLAUDE.md:8 | "The Match log button (top of the table, and on the winner screen)" | Not in the top bar: Match log is the first item of the Menu (TS:3420) and an action on the winner screen (TS:2203). Top bar: TS:1588-1612. |
| CLAUDE.md:8 | "the action button (`_action_button`: Cinzel name over one short Garamond line, `_short` maps the rules' reasons)" | The turn screen's ability rows are `_row_button` (name left, words right, TS:3972-4021) from `_ability_rows` (TS:3824-3904). `_action_button` is used only on the winner screen (TS:2203-2205) and in unreached ability-page branches (TS:2487-2488, 2564). |
| CLAUDE.md:8 | "the turn screen (`_page_turn`: top bar, FINAL ROUND · BEAT n banner, rivals, the active panel, one hint line, Buy die and the Sin's two abilities, the primary)" | FINAL ROUND · BEAT n replaces the round text inside the top bar, no banner row (TS:1594-1608). Rows are the Sin's two abilities first, then Buy a die (TS:3830-3872). |
| CLAUDE.md:8 | "the ability page (`_view_ability`: target rows, dice rows, the target's choice, the secret pick with Lock in)" | Only Allure's secret pick is reached (view "ability" set only at TS:1096, 1216). Targets are rival windows on the turn screen (`_arm_info`, `_window_marks`, TS:3617-3771); Strike/Deal choices are on the target's window (TS:3760-3771). |
| CLAUDE.md:8 | "the result card (`_fill_result`)" | Never shown (see facts above). |
| CLAUDE.md:8 | "The Vig and Slow Drip are a plain "Always on" label." | A passive `_row_button` with "Always on: +20 a buy" / "Always on: +40 under 120" (TS:3834-3835, 3947-3950). `_passive_label` (TS:2052) is never called. |
| CLAUDE.md:8 | "Wrath's Spark on another's turn is a button under Wrath's window (`spark_out`)" | The button sits on Wrath's window, pinned 4 points above the plate (TS:1744-1750). |
| CLAUDE.md:8 | "Fonts: Cinzel (600) for titles; Cinzel Bold (700) for ... the big result number" | There is no shown result number (result card never shown). Also IM Fell English is used for the main menu title (TS:3390), not listed here. |
| CLAUDE.md:9 | "at most one die bought for yourself a turn (a die bought for another player is extra)" | Gifts are cut; one die a turn, no "for another" (R:245-249, C:15). The same line later says they were cut. |
| CLAUDE.md:9 | "Cut a Deal costs 70 ... a won Hubris scores the roll plus 50" / "Feast gains 120" / "Cut a Deal 50" | Current values: deal_cost 10 (C:25), hubris_win_add 80 (C:35), feast_gain 90 (C:41). The line never gives 0.29.0's die 50, Deal 10, Allure 10. |
| CLAUDE.md:9 | "Spark of Rage is not shown while no other player's roll has a 5 or 6" | On Wrath's turn the Spark row is always drawn and greyed "No 5 or 6" (TS:3830-3855, 2096-2097). Out of turn the Wrath-window button is hidden then (TS:1741-1743). |
| CLAUDE.md:9 | "a Whisper of Desire swap that is refused is marked "to 1000" on the die" | No die marking: `cross_mark` (TS:473) is never called; Whisper picks the swap itself (`whisper_best` R:419-437, TS:1197-1205); a target with only crossing swaps is greyed "To 1000" (TS:3652-3654, 2106-2107). |
| CLAUDE.md:9 | "FINAL ROUND is a gold banner and the leader's box says SCORE TO BEAT" | FINAL ROUND · BEAT n is an outlined box inside the top bar (TS:1596-1606). No "SCORE TO BEAT" text in code; the hint says "You hold the score to beat." (TS:4207). |
| CLAUDE.md:9 | "FREE on the button" | Rows say "Free: ..." / "Free" (TS:3913, 2077, 4135). "FREE" exists only in the never-shown result card (TS:3069). |
| CLAUDE.md:9 | "a bought die shows greyed "next turn" on the card" | A bought die is a dashed outline labelled "NEW" (TS:1960-1961, 2824-2826). "NEXT\nTURN" is the label of an arriving taken die (TS:1963). |
| CLAUDE.md:9 | "a result card after every ability (`_show_result`; tests tap it away in `tap()`)" | No result card; `tap()` records `last_result` lines (tests/table_test.gd:63-71: "there is no result card to tap away"). |
| CLAUDE.md:9 | "the table's Menu (Restart match, Back to Sin selection, Main menu, How to play; ...)" | The Menu also has Match log, first (TS:3420-3423). |
| CLAUDE.md:9 | "sim `build/sim_step1/table_sim_feast2.gd`, reports in `build/sim_step1/out/feast2/`" | Neither exists in this checkout (build/ gitignored, .gitignore:7). |
| CLAUDE.md:11 | "Not built: Tier 3, bots, art." | The kept window art is on in every Sin slot (`real_art := true`, TS:106) and on the pick screen (TS:3533); bots exist in the sim only. |
| CLAUDE.md:16 | "`assets/fonts/` (Pirata One, IM Fell English, Cinzel)" | assets/fonts also holds EBGaramond.ttf (used for every sentence, TS:20) and Digits-*.ttf (TS:18). Pirata One is used only by dice poker (ui/dice_screen.gd:14). |
| CLAUDE.md:19 | "`ui/main.tscn` opens dice poker (`ui/dice_screen.gd`, ...)" | main.tscn opens ui/main.gd -> TableScreen main menu (ui/main.gd:1-13). Nothing opens dice_screen.gd in the app. |
| CLAUDE.md:19 | "`tests/ui_test.gd` (`BANNED`) fails on draw, throw, wild, lone, hosts, Straight, Full house, high die, seal, snuff" | BANNED also has "snuffs"; entries are lower case and matched case-insensitively (tests/ui_test.gd:485, 506-508). Minor. |
| CLAUDE.md:22 | "An ability is armed by its row (the row then says Cancel)" | The armed row is the ability's name with what to tap in a gold outline (not a button) and a separate Cancel button beside it (`_armed_row` TS:4026-4044; Confirm rows TS:4065-4076). |
| CLAUDE.md:22 | "The cards reworded (section 6)" | Two cards differ from docs/layout-audit.md section 6's proposals: Spark (S:65 vs layout-audit.md:134) and Feast (S:80 vs layout-audit.md:144). The other 12 and the 5 two-player cards match. |
| CLAUDE.md:22 | "Latest build: 0.30.0 ... from `feat/step1-abilities`" | VERSION is 0.30.0 (ui/version.gd); this checkout is on feat/layout-v2 (git status). |

## docs/step1-rules.md

| file:line | Quoted text | What the code does instead |
|---|---|---|
| step1-rules.md:29 | "While you are in Purgatory you cannot buy or use abilities." | Green-Eyed Glance works in Purgatory (R:521-522; also step1-rules.md:40 and S:74). |
| step1-rules.md:38 | "Feast gains 120, not 150" | feast_gain 90 (C:41). (Line 42 gives 90; line 42 says "The older rulings below" while the Feast and Glance rulings sit above it.) |
| step1-rules.md:40 | "a bought die shows on its owner's card at once, greyed and marked "next turn"" | Dashed outline labelled "NEW" (TS:1960-1961, 2826). |
| step1-rules.md:40 | "after every ability a full-screen result card says who used what on whom and what changed, and a tap closes it" | No result card; a badge on the window it hit and a gold line over the rows (TS:1367-1409, 1647-1649, 3703-3756). |
| step1-rules.md:42 | "the button says FREE" | "Free" / "Free: ..." (TS:2077, 3913). |
| step1-rules.md:61 | "Every other player's roll result that has a 5 or 6 shows a Spark of Rage button; a roll with no 5 or 6 shows none, and on Wrath's own turn the ability button is not shown while no other player's roll has one" | One "Spark" button on Wrath's window out of turn (TS:1740-1750); on Wrath's turn the row is always shown, greyed "No 5 or 6" (TS:3830-3855, 2096-2097). Targets are then tapped on their windows (TS:3647-3655). |
| step1-rules.md:62 | "A die whose swap would be what takes Lust to 1000 is switched off and marked "to 1000"; if every swap would, the Whisper button is switched off with the reason." | No per-die mark (`cross_mark` TS:473 unused); the swap is chosen for Lust (R:419-437, TS:1197-1205); a target whose swaps all cross is greyed "To 1000" (TS:3652-3654). The button-off part holds (R:596-597, TS:2106-2107). |
| step1-rules.md:63 | "The 50 is for the roll, not for each die ... the 50 stays." | The bonus is 80 (C:35, R:222). |
| step1-rules.md:65 | "The phone is passed to each chosen player in turn; ... then both picks are shown together." | Holds; after the picks the phone is handed back on a pass page (TS:1558-1560, 1263) and the result is a badge on the windows (TS:1404-1408), not a card. Minor. |
| step1-rules.md:69 | "Jealous Grasp's "not the same one twice running": with one opponent ... it means not on two of your turns running" | Code refuses only the same copied ability on the next turn (R:648-649); a different copy on two turns running is allowed. |

## docs/step1-build.md (written 2026-11-24, before anything was built)

| file:line | Quoted text | What the code does instead |
|---|---|---|
| step1-build.md:3 | "Nothing of step 1 is built yet." | game/ and ui/table_screen.gd are built (0.30.0). |
| step1-build.md:6 | "Four people finish a full match" | 2, 3 or 4 players (TS:94, R:89). |
| step1-build.md:11 | "Its "Kept" and "Design" sections describe dice poker" | CLAUDE.md "Design" now also holds the step 1 build history (CLAUDE.md:22). |
| step1-build.md:14-16 | "Branch `docs/step1-rules` ... holds these three docs" / "`main` = `origin/main` = 715af29, version 0.14.1." | VERSION 0.30.0; checkout on feat/layout-v2. |
| step1-build.md:35 | "setup (4 seats, 27 dice, Sins dealt at random)" | 2-4 seats, 3 dice each and 6 spare (C:7-9); Sins dealt or picked (TS:923-958). |
| step1-build.md:37 | "**The three gifts.**" | Cut (R:35). |
| step1-build.md:41 | "Flat blockout: plain boxes and text. No new art." | The kept window art is in every slot (TS:106, 2721). |
| step1-build.md:42 | "No rebalancing. Costs, numbers and abilities are built as written" | Numbers changed by Ben's rulings (C:13-50 comments). |

## docs/fun-brief.md (a brief of 2026-11-24)

| file:line | Quoted text | What the code does instead |
|---|---|---|
| fun-brief.md:9 | "Promises made and broken: share points, donate a die, buy a die for someone" | Gifts cut (R:35); deals are talk only (HOWTO TS:79). |
| fun-brief.md:14 | "local multiplayer, 4 people, one phone, no bots, flat blockout, no new art ... three gift actions" | 2-4 players (TS:94); kept window art on (TS:106); gifts cut (R:35). |

## docs/what-to-test.md

| file:line | Quoted text | What the code does instead |
|---|---|---|
| what-to-test.md:1-10 | All lines | Match the 0.30.0 code (pot in top bar TS:1609, Strike/Deal choices on the window TS:3760-3771, Spark and Feast pick the die TS:1136-1152, blue borrowed die TS:4233). No mismatch found. |

## docs/layout-audit.md (sections 1-7)

Section 1 ("The turn screen today") and section 5 ("Wording slips") describe 0.29.0 by their own headings. Section 3 and 4 describe the 0.30.0 target.

| file:line | Quoted text | What the code does instead |
|---|---|---|
| layout-audit.md:3 | "No game code changed." | 0.30.0 is built from it. |
| layout-audit.md:11 | "Top bar: ROUND n · GOAL 1000" | "ROUND %d · TO %d" (TS:1591). |
| layout-audit.md:12 | "Log button" (on the turn screen) | Log is in the Menu (TS:3420). |
| layout-audit.md:29 | "Pot (spare dice) ... Not on screen at all today." | The pot is in the top bar (TS:1609, 3803-3819). |
| layout-audit.md:36-44 | Taps and screens per ability, e.g. "Hubris, Green-Eyed Glance | 2 | 1 (the result card)" | 0.29.0 counts. No result card now; only Allure leaves the turn screen (TS:1096, 1216). |
| layout-audit.md:71 | "the top bar (round, goal, the pot with its count, Log, Menu); the FINAL ROUND banner when it applies" | No Log in the top bar (TS:1588-1612); FINAL ROUND replaces the round inside the bar (TS:1604-1608). |
| layout-audit.md:73 | "the roll value counts up from 0; a scoring die lifts as it counts; the leader's window has a gold rim" | Points count to the new total (ANIM_POINTS, TS:88, 2670); the leader's plate is gold with a crown (TS:2783-2813). A counting roll value and lifting dice were not found in TS. |
| layout-audit.md:76 | reasons under the plate such as "Hit last time" | The reason is "Last target" (TS:2118-2119). |
| layout-audit.md:77 | "Targeted abilities ... read "Cancel"" and "The bottom button says "Tap a window to bite"" | Armed row = name plus what to tap, with a separate Cancel (TS:4026-4044); bottom button "Tap a window for Bite" (TS:4098). |
| layout-audit.md:78 | "the ability button reads "Cancel" and the bottom button reads "Roll with Hubris" ... ("Beat 170: about 19%. Win +80, lose: 0.")" | Armed row "Roll below" plus Cancel (TS:4053-4054); odds line "Beat %d: about %d%%. Win: +%d. Lose: 0." (TS:2164). |
| layout-audit.md:79 | "("Lose 50" and "Lend a die, 2 turns")" | "Lose 50" and "Lend a die" with "2 turns" as a second line (TS:3768-3770; test expects "Lend a die · 2 turns", tests/table_test.gd:559). |
| layout-audit.md:88 | "or bought flies as a small die" | A buy flies pot -> tray (TS:1030). Holds. |
| layout-audit.md:89 | "A borrowed die sits in the borrower's tray ringed in the lender's colour" | Ringed SEAT_COLORS[1] (blue) for every lender (TS:1716, 4233, 4244). |
| layout-audit.md:92 | "the next player's window large, their name and score, one line, the big button. Log and Menu stay." | Pass page: Menu only (no Log), Test notes row while on (TS:2215-2229). |
| layout-audit.md:97 | "Today the picker has no art and its ability text is about 12 pt." | The picker shows the window art (TS:3532-3538) and card text at 47 px of 1080 (TS:4292). |
| layout-audit.md:118-126 | Section 5 slips ("Superiority's card says "Passive"", "rules.gd:229 comment ... under 60", "How to play says "On a later turn"", "How to play does not say that Tier 2 opens at 350") | All fixed: S:78; R:229 says drip_under (120); HOWTO TS:75 "On your next turn"; TS:77 "The second opens at 350 points."; step1-rules.md:24 and :34 updated. |
| layout-audit.md:132-156 | Section 6 "Now" column | The "Now" texts are gone; sins.gd has the "Proposed" texts except Spark (S:65 "Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6...") and Feast (S:80 "Your lowest 4, 5 or 6 goes to the pot and you gain 90...") which differ from the proposals at :134 and :144. |
| layout-audit.md:163 | "The full-screen result card (0.27.0) goes away" | Done (never shown). |
| layout-audit.md:164 | "Log in the top bar, or inside Menu? The mock keeps it in the bar." | Built inside the Menu (TS:3420). |

## docs/ability-audit.md

| file:line | Quoted text | What the code does instead |
|---|---|---|
| ability-audit.md:15 | "`game/rules.gd:676` `add_points(s, seat, -cost_now(s, seat, key))`" | Now R:709. |
| ability-audit.md:15 | "`game/rules.gd:779` `add_points(s, seat, int(cfg.aura_gain))`" | Now R:812. |
| ability-audit.md:12 | "Lust's Whisper works at every count" ... (0.28.2 Top section) | Section is dated 0.28.2 by its heading; numbers in the 0.29.0 tables match C:14, 25, 28. No other mismatch found. |

## docs/balance-audit.md

| file:line | Quoted text | What the code does instead |
|---|---|---|
| balance-audit.md:19 | "Free Aura still pays +10 (rules.gd:779)." | Now R:812. |
| balance-audit.md:20 | "`game/rules.gd:779` adds `aura_gain` whatever the cost" | Now R:812. |
| balance-audit.md:28 | "odds display planned in the layout phase" | Built: `hubris_odds` on the row and the Roll with Hubris button (TS:3935, 2164, 3955-3968). |

## docs/pact-options.md and docs/deal-options.md (paper designs, nothing built; facts about the game as of 2026-11-26/28)

| file:line | Quoted text | What the code does instead |
|---|---|---|
| pact-options.md:26 | "Allure as built (`game/rules.gd`; 40 points; Lust chooses 2 players, ...)" | allure_cost 10 (C:28) and the two must share a die value (R:461-472, 628-631). |
| pact-options.md:44-45 | "Cut a Deal today ... It loses Greed points. Measured at 4 players: each use costs Greed 60" | deal_cost 10 (C:25); ability-audit.md:99-101 measures +15 to +40 now. |
| pact-options.md:73 | "Sealing takes the partner's tap to agree, like a gift." | Gifts cut (R:35). |
| deal-options.md:29 | "The supply is empty by round 2 at 4 players (sim, 0.24.0)." | Sim fact at die cost 20; die_cost is 50 now (C:14). Not re-checked. |

## docs/rules.md (dice poker, 0.14.1)

| file:line | Quoted text | What the code does instead |
|---|---|---|
| rules.md (whole) | Rules of dice poker | Spot-checked references hold (dice/config.gd:5-11, dice/demands.gd:10, dice/rules.gd:175, tests/dice_test.gd:207, ui/dice_screen.gd:59 HOSTS, lessons_paid ui/dice_screen.gd:119). The game it describes is not reachable from the app (ui/main.gd:1-13). |

## docs/audits/*.md (0.14.0 and 0.14.1 audits)

Dated audits of dice poker at 3801639 and 78e9156; they describe that game, which main.tscn no longer opens. Not checked line by line.

## docs/superpowers/* (skipped as asked)

All plans and specs (2026-11-20 to 2026-11-23) are about dice poker (bag hand, core hand, lone six, Sin demand, tutorial, 0.14.1 fixes). None describes current behaviour: the app opens step 1 (ui/main.gd:1-13), and dice poker is unused (CLAUDE.md:13).

## Counts of mismatching rows

- CLAUDE.md: 25
- docs/step1-rules.md: 10
- docs/step1-build.md: 8
- docs/fun-brief.md: 2
- docs/what-to-test.md: 0
- docs/layout-audit.md (1-7): 19
- docs/ability-audit.md: 2 (stale line numbers)
- docs/balance-audit.md: 3
- docs/pact-options.md: 3; docs/deal-options.md: 1 (dated paper designs)
- docs/rules.md: 0 found (dice poker, unreachable)
- docs/audits, docs/superpowers: dated, dice poker only


## Part 4: chat's findings from 3cacf6c (0.29.0), checked at HEAD

Checked at HEAD 63bd3b6, before the Part 5 edits. The same commit as this inventory then fixes, by Part 5 A and B: F11's rules-doc lines (docs/step1-rules.md lines 22, 29, 38, 48, 63 and 68) and F16's stale comments (game/config.gd lines 16 and 31-33; game/rules.gd lines 10-11, 32, 47-48 and 220-221). F15 is handled by Part 5 C: CLAUDE.md Kept and Design rewritten, the Android line flagged for Ben, the gifts step marked cut, docs/rules.md headed as dice poker.

### Part 4: the 0.29.0 findings checked at HEAD

Repo /home/user/sinnersgambit, branch feat/step1-abilities, HEAD 63bd3b6. Every file was read with `git show HEAD:<path>`, so the line numbers are HEAD's. "3cacf6c:" marks the 0.29.0 text. Between the two commits, `git diff --stat 3cacf6c HEAD` changed game/sins.gd (36 lines), docs/step1-rules.md (20), CLAUDE.md (2), game/rules.gd (2) and ui/table_screen.gd (1820). export_presets.cfg, game/config.gd, docs/step1-build.md and docs/rules.md did not change.

| ID | Finding (short) | At HEAD | Proof (file:line, quoted) |
|---|---|---|---|
| F1 | Grasp card said "any Tier 1"; the code copies only Spark, Whisper, Feast and Slow Drip | Already changed (one gap left) | 3cacf6c game/sins.gd:17 "Copy any Tier 1 ability used this round." HEAD game/sins.gd:17 "Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running." The code matches: game/sins.gd:40 `GRASP_OK := ["spark", "whisper", "feast", "drip"]`, game/rules.gd:644 `if not Sins.GRASP_OK.has(a.key)`, grasp_seen game/rules.gd:500 `if e.turn <= s.turn_count - s.seats.size(): break` (since Envy's last turn). Gap: a copied Slow Drip also needs Envy's own roll to score under 120, which no card says: game/rules.gd:653 `return block(s, a.key, sub)` then :675 `if p.last_score >= int(cfg.drip_under): return "You scored %d or more this turn."` (p is Envy). New gap in the two-player text: game/sins.gd:35 TWO grasp ends "Not two turns running.", but the code refuses only the same copy on the next turn: game/rules.gd:648 `if p.last_grasp == a.key and _running(s, p, "grasp")`. 3cacf6c TWO said "Not the same one on two turns running." |
| F2 | Superiority card said "Passive"; really you pay 40 on your turn, it stays armed until your next turn and fires once | Already changed | 3cacf6c game/sins.gd:20 "Passive. The first time you are targeted each round, the attacker loses 20." HEAD game/sins.gd:20 "Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20." Code: game/rules.gd:792-793 `"superiority": p.armed = true` (Gambit, game/rules.gd:533 `var need := GAMBIT`); disarmed when Pride's turn starts, game/rules.gd:357 `p.armed = false`; fires once, game/rules.gd:835-837 `if tp.sin == "pride" and tp.armed and not tp.purgatory: tp.armed = false; add_points(s, attacker, -int(s.cfg.superiority_loss))`. Glance does not count as "on you" (game/rules.gd:771-776 never calls `_targeted`). The free rule is not on the card (see F10). |
| F3 | Strike: a target on under 50 can choose "lose 50" and lose less; Deal blocks this, Strike does not | Still true | Strike checks only the die choice: game/rules.gd:579-581 `"strike": if tp != null and a.get("choice", "") == "die" and not spare(s, t): return "No one can go below..."`. Deal checks the points: game/rules.gd:587-588 `if a.get("choice", "") == "points" and not can_pay: return "They do not have %d points."`. The loss stops at 0: game/rules.gd:729 `paid = -add_points(s, t, -int(cfg.strike_loss))`, game/rules.gd:367 `p.points = maxi(0, before + delta)`. The screen leaves "Lose 50" on: ui/table_screen.gd:3765-3768 `var no_points := Rules.block(s, act.key, act_args({"choice": "points"}))` ... `_choice_button("choose_points", ("Lose %d" ...) % loss, "", no_points != "", ...)`. Card: game/sins.gd:8 "The player you pick chooses: lose 50, or lend you a die for your next 2 turns." |
| F4 | Whisper: the victim's points do not change, so the dice they show no longer add up to their score | Still true | game/rules.gd:739 `s.seats[t].last_roll[a.theirs] = gave`, with no `add_points` or `last_score` change for t (game/rules.gd:734-746). Lust's side is rescored: game/rules.gd:744-745 `p.last_roll[a.mine] = got` / `r.merge(settle(s))`; a copy changes Envy's score, game/rules.gd:741 `_change_die(s, seat, a.mine, got)`. The header says so: game/rules.gd:14 "A die another player swaps into your scored roll changes nothing you scored." The same holds for an Allure swap (game/rules.gd:768-769), an Allure take (game/rules.gd:765 `last_roll.remove_at`) and Feast (game/rules.gd:796 `p.last_roll.remove_at(a.index)`). |
| F5 | Allure: a swap with no match changes no points; a match takes the die for good, which the card did not say | Partly | Code: no match game/rules.gd:768-769 `pa.last_roll[a.pick_a] = fb` / `pb.last_roll[a.pick_b] = fa`, no points change. Match game/rules.gd:763-766 `s.seats[take].dice -= 1` ... `p.dice += 1`, with no loan entry (compare `_take_die` game/rules.gd:851-855, which adds to `s.loans`). If neither can spare, nothing is taken: game/rules.gd:761 `if take < 0 and i != seat and spare(s, i)`. HEAD card game/sins.gd:14 "If their picks match, you keep one of those dice. If not, they swap them." ("keep" now says it is for good; 3cacf6c:14 said "Match: you take one."). Still unsaid: no score changes, the 2-dice floor, and that Lust picks which of the two dice (ui/table_screen.gd:1298-1303 `allure_takes()`; a choice when both can spare). TWO game/sins.gd:34 "If your picks match, you keep theirs." |
| F6 | Spark: the card omitted "once a round"; the reroll can raise the target's score | Partly | HEAD card game/sins.gd:7 "...On a 1, 2 or 3 it scores nothing and they lose 10. Once a round." (3cacf6c:7 had no "once"). Still unsaid: a reroll can raise. The screen picks the 6 first, else the 5 (ui/table_screen.gd:1145-1152 `_spark_die`: "the target's 6, else their 5"), the face is random (game/rules.gd:715 `s.rng.randi_range(1, 6)`), and the score moves by the difference (game/rules.gd:844 `var delta: int = (face_score(s.cfg, face) - face_score(s.cfg, p.last_roll[index])) * p.last_mult`), so a 5 that comes up 6 gains them 10. The log prints it: ui/table_screen.gd:552-553 `elif change > 0: out += " %s gained %d."`. "Once a round" is read from Wrath's turn to Wrath's next: game/rules.gd:356 `p.spark_used = false` at the start of Wrath's turn, :528 and :550 `return "Once a round."`; so Wrath can Spark out of turn early in a numbered round and again on their own turn in the same numbered round (round_number goes up at seat 0, game/rules.gd:347-348). A target whose roll scored nothing (`last_mult` 0: Purgatory or a lost Hubris, game/rules.gd:209, 224) keeps 0 but still loses 10 on a 1-3 (game/rules.gd:718-719). |
| F7 | The Vig pays nothing while Greed is in Purgatory; the card does not say so | Still true | game/rules.gd:253-255 `## The seat The Vig pays when this seat buys a die: a free Greed who is not the buyer` / `if i != buyer and s.seats[i].sin == "greed" and not s.seats[i].purgatory:`. Card game/sins.gd:10 "Always on. When another player buys a die, 20 of its price goes to you." Header game/rules.gd:10 "In Purgatory no ability works, the passive ones included." (Slow Drip's card does say "and you are not in Purgatory", game/sins.gd:25.) |
| F8 | Lethargic Aura on a player in Purgatory makes their escape more likely | Still true | Aura is allowed on any target (game/rules.gd:560-565 checks only self and twice running; :809-813 sets `s.seats[t].lethargic = true`). On their roll, game/rules.gd:175-177 `if i == 0 and aura: f = mini(f, s.rng.randi_range(1, 6))`, also on the escape roll. Escape needs one low: game/rules.gd:204 `escaped = low >= int(s.cfg.escape_lows)`, game/config.gd:13 `"escape_lows": 1`. So the lower of two dice helps them out. Card game/sins.gd:26 "On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10." |
| F9 | Hubris: the bar is 0 after a player in Purgatory; a tie loses; "first player must beat 50" applies only to the match's first turn | Partly | Bar: game/rules.gd:151 `var bar: int = prev.last_score`; a roll into Purgatory stores 0 (game/rules.gd:208 `var scored := 0 if p.purgatory`, :227 `p.last_score = scored`), so any roll out of Purgatory (40 or more) wins. A lost Hubris before also stores 0 (game/rules.gd:225). Tie loses: game/rules.gd:216 `hubris = "won" if scored > beat else "lost"`. 50 only on turn 0: game/rules.gd:152-153 `if s.turn_count == 0 and prev.last_roll.is_empty(): bar = int(s.cfg.hubris_first)`. HEAD card game/sins.gd:19 "If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50." ("beats" and "first roll of the match" now match the code; 3cacf6c:19 said "Beat the previous player's total ... First player must beat 50.") Still unsaid: the bar of 0 after Purgatory. The bar is worked out again at the roll (game/rules.gd:214 `beat = hubris_target(s)`), after the one shown at the declaration (game/rules.gd:791); an out-of-turn Spark on the previous player in between (allowed in FATE, game/rules.gd:525-529) moves it. docs/step1-rules.md:63 still says "The 50 is for the roll ... the 50 stays" (it is 80, game/config.gd:35). |
| F10 | Free attacks (Strike, Aura, Superiority, Bite at no cost in the final round or within 150 of the leader) are on no card and not in How to play | Partly (also partly so at 3cacf6c) | Rule: game/rules.gd:69 `const FREE_KEYS := ["strike", "aura", "superiority", "bite"]`, :277-286 `free_attack` (`if final_leader(s) >= 0: return true` ... `return mine < top and top - mine <= int(s.cfg.get("free_gap", 150))`). Not on the cards: game/sins.gd:8, 20, 23, 26 have no "free". Not in How to play: ui/table_screen.gd:72-81. Shown elsewhere: the Sin card from a window tap, ui/table_screen.gd:974 `"\n\n%s is free in the final round, and when you are within %d points of the leader and not the leader."` (already at 3cacf6c ui/table_screen.gd:931); row line ui/table_screen.gd:2075-2077 `return "Free" if Rules.free_attack(...)`, :3913 `var pay := "Free: " if Rules.free_attack(s, by, key)`; log ui/table_screen.gd:1336 `+ " (free)"`; FREE pill ui/table_screen.gd:3066-3069. The Sin pick sheet has only the card words: ui/table_screen.gd:4288 `var tier := "free" if tk == "t1" else "%d, from %d points"` and :4292 `Sins.text(key, seats)`. |
| F11 | docs/step1-rules.md contradicts itself (one Tier 1 and one Tier 2 vs one ability; Hubris 50 vs 80; Feast 120 vs 90; two players "first to 1000"; no abilities in Purgatory vs Glance) | Partly | Fixed: 3cacf6c:24 "one Tier 1 and one Tier 2 a turn." became HEAD:24 "one ability a turn in all (... it was one Tier 1 and one Tier 2)"; 3cacf6c:34 "plus 50" became HEAD:34 "plus 80 (since 0.26.0; plus 50 from 2026-11-26)". Still there: HEAD:38 "Feast gains 120, not 150" (vs HEAD:42 "Feast 90 (was 120)" and table HEAD:57 "gain 90"); HEAD:63 "The 50 is for the roll ... the 50 stays"; HEAD:68 "Everything else is as above: ... first to 1000" (vs HEAD:7 "No win on the spot"); HEAD:29 "While you are in Purgatory you cannot buy or use abilities." (vs HEAD:40 "in Purgatory it can be used and takes a low die (1-3)"; code game/rules.gd:521 `if p.purgatory and key != "glance"`). Also HEAD:46 "Superiority costs 40 to arm until Pride's next turn" agrees with HEAD:64. |
| F12 | How to play: "Reach 1000 and that round is the last" is untrue if the leader drops under 1000 before the round ends; it omits Tier 2 at 350, no win in Purgatory, ties to the later seat, no abilities in Purgatory, the 2-dice floor | Partly | Tier 2 now in: HEAD ui/table_screen.gd:77 "Each Sin has two abilities. Tap a Sin's window to read them. The second opens at 350 points." (3cacf6c:77 had no 350). Still: ui/table_screen.gd:73 "Reach 1000 and that round is the last: then the highest score of 1000 or more wins." The check happens only after the last seat: game/rules.gd:338-344 `if s.turn == s.seats.size() - 1: var w := final_leader(s)`, and final_leader skips anyone under 1000 or in Purgatory then (game/rules.gd:300 `if q.purgatory or q.points < int(s.cfg.win): continue`), so a leader knocked under 1000 (Strike, Bite, Spark, Deal) or one who reached 1000 off-turn (The Vig, Bite) and then rolls into Purgatory leaves play going on. Missing from HOWTO (ui/table_screen.gd:72-81): no win in Purgatory (game/rules.gd:300), tie to the later seat (game/rules.gd:302 `q.points >= s.seats[best].points`), no abilities in Purgatory (game/rules.gd:521; it is on the window-tap card, ui/table_screen.gd:972 "No abilities in Purgatory."), the 2-dice floor (game/config.gd:10 `"min_dice": 2`, game/rules.gd:145). Also HOWTO:75 "On your next turn, one die showing 1, 2 or 3 gets you out." (3cacf6c:75 said "On a later turn"). |
| F13 | "supply" in cards and code vs "pot" on the screen | Still true (the player-facing mix moved) | Player-facing "supply": ui/table_screen.gd:590 (event_line, used in the match log and Copy log) "a %d went to the supply for %d points."; docs/step1-rules.md:9, :25. Player-facing "pot": game/sins.gd:22 (Feast card, changed from 3cacf6c:22 "to the supply"), ui/table_screen.gd:1441, :3814, :3869, :3940, :4151. Code name: game/state.gd:33 `var supply := 0`. Full list: proposals.md, section 4. |
| F14 | The export ships dice poker, its tutorial, dice/, old art (seals, table, UI, Master, portrait layers), 11 sounds and unused fonts; device family already iPhone and iPad; a Web preset exists | Still true (one detail) | export_presets.cfg unchanged since 3cacf6c. export_presets.cfg:40 `export_filter="all_resources"`, :42 `exclude_filter="sim/*, tests/*, tools/*, build/*, assets/art/sins/*, assets/art/seals/*, assets/art/concepts/*, assets/art/bg/*, assets/art/dice/*, assets/art/extra/*"`. Not excluded, so shipped: ui/dice_screen.gd, ui/dice_tutorial.gd, dice/*.gd (5 files), assets/art/runtime/seals (32 files), runtime/table (13, with master_bust.png and master_jaw.png), runtime/sigils, runtime/marginalia, runtime/dice, the *_layers portrait folders and *_portrait.png under assets/art/runtime/sins, assets/art/ui/*.png (assets/art/ui/raw has a .gdignore), assets/art/master/, assets/audio/*.wav (11). Detail: the raw seals (assets/art/seals/*) and the raw portraits (assets/art/sins/portrait_raw) are excluded. The step 1 screen loads only Cinzel.ttf, EBGaramond.ttf, IMFellEnglish-NoDigits.ttf, Digits-Text.ttf, splash.png, splash_bg.png and <sin>_window.png (ui/table_screen.gd:17-22, :2749); unused by it: Cinzel-Bold-NoDigits, Cinzel-NoDigits, Digits-Caps, Digits-CapsBold, Digits-Title, IMFellEnglish-Regular, PirataOne (2 files). Device family: export_presets.cfg:58 `application/targeted_device_family=2` (iPhone and iPad). Web preset: export_presets.cfg:1-4 `[preset.0] name="Web" platform="Web"`, with :27 an `isSecureContext` override "LAN playtest over plain HTTP". export_presets.cfg:56 `short_version="0.6.0"` is overwritten by .github/workflows/ios.yml:101. |
| F15 | CLAUDE.md Kept and Design say the app opens dice poker and name Android as a target; docs/step1-build.md lists the gifts as a build step; docs/rules.md is the dice poker rules | Still true | CLAUDE.md:17 "Targets Android and iOS."; CLAUDE.md:19 "`ui/main.tscn` opens dice poker (`ui/dice_screen.gd`, ...)" (against CLAUDE.md:8 "`ui/main.tscn` opens it" and ui/main.gd:1 "The game's first screen: the main menu of step 1 (ui/table_screen.gd)", :2 "Dice poker (ui/dice_screen.gd) stays in the repo, unused."); CLAUDE.md:22 "The rules as built, and nothing else: `docs/rules.md` (dice poker; ...". docs/step1-build.md:37 "3. **The three gifts.** Rules and tests first, then the buttons: pick a player, the other player taps to agree." docs/rules.md:1-3 "# Sinners' Gambit: the rules as built" / "Date: 2026-11-23, for 0.14.1." / "Every number is in `dice/config.gd`". No export preset for Android exists (export_presets.cfg has Web and iOS only). |
| F16 | Stale comments: Slow Drip "under 60", Hubris "50 more", win "on your own turn" (config.gd, rules.gd) | Partly | Fixed: 3cacf6c game/rules.gd:229 "Slow Drip: a free Sloth who scores under 60 gains 40 more." became HEAD:229 "scores under drip_under (120) gains drip_gain (40) more". Still stale: game/config.gd:16 `"win": 1000, # end your own Fate Phase on this or more, out of Purgatory, and you win`; game/config.gd:31-32 "a won Hubris scores the roll plus 50 ... The Sin card (game/sins.gd) and the screen say \"50 more\"." (value is 80, game/config.gd:35; the card says "80 more", game/sins.gd:19); game/rules.gd:218 "100 percent of the roll plus 50. The 50 is for the roll"; game/rules.gd:10 "In Purgatory no ability works, the passive ones included." (Glance works, game/rules.gd:521); game/rules.gd:31 "it gains 120 (it was 150)" (90 now, game/config.gd:41). Dead refusals left from the Tier 1 + Tier 2 rule: game/rules.gd:549 "One Tier 1 a turn." and :556 "One Tier 2 a turn." (ONE_A_TURN at :543-544 returns first). |
| F17 | No credits screen; no privacy settings in the export preset; Test notes switch on; no repo licence or README | Still true | No "credit", "licen" or "privacy" in ui/table_screen.gd or export_presets.cfg (grep). export_presets.cfg:49-68 has no `privacy/` keys; :59 `additional_plist_content="<key>ITSAppUsesNonExemptEncryption</key><false/>"` only. ui/table_screen.gd:103 `static var test_notes := true   # ONE switch (on for now, Ben 2026-11-29) ... off for a release build`. Repo root (git ls-tree HEAD): .github, .gitignore, CLAUDE.md, assets, dice, docs, export_presets.cfg, game, project.godot, sim, tests, tools, ui; no LICENSE or README (the only READMEs are assets/art/master/README.md and sim/demand_probe/README.md). The font licences are in the repo: assets/fonts/Cinzel-OFL.txt, EBGaramond-OFL.txt, IMFellEnglish-OFL.txt, PirataOne-OFL.txt. |


## Part 5 E: proposals, old and new side by side (not applied)

### Proposals (NOT applied)

Repo /home/user/sinnersgambit at HEAD 63bd3b6. "Old" is quoted from `git show HEAD:<path>`. Each "new" line says only what game/rules.gd does, with the line that does it. The rules doc's table (docs/step1-rules.md:52-58) copies the cards, so it would take the same new words.

## 1. Card text (game/sins.gd)

| Ability | Old (file:line) | New (proposed) | What the code does |
|---|---|---|---|
| Jealous Grasp | game/sins.gd:17 "Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running." | "Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then and your roll scored under 120. Not the same one twice running." | GRASP_OK game/sins.gd:40; since Envy's last turn game/rules.gd:500; a copied Drip checks Envy's own score game/rules.gd:653, :675; the same key refused until another is copied at 3 or 4 players game/rules.gd:648, :822-824 |
| Jealous Grasp, two players | game/sins.gd:35 "Copy Spark of Rage, Whisper of Desire or Feast if the other player used it since your last turn, or Slow Drip if it paid out since then. Not two turns running." | "Copy Spark of Rage, Whisper of Desire or Feast if the other player used it since your last turn, or Slow Drip if it paid out since then and your roll scored under 120. Not the same one on two turns running." | game/rules.gd:648 refuses only `p.last_grasp == a.key` on the next turn (`_running`, :825); a different copy is allowed. 3cacf6c:35 said "Not the same one on two turns running." |
| Superiority | game/sins.gd:20 "Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20." | "Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20. Free in the final round, or when you trail the leader by 150 or less." | armed game/rules.gd:793, disarmed at Pride's turn :357, fires once :835-837; free :69, :277-286. Green-Eyed Glance never counts (:771-776, no `_targeted`) |
| Spark of Rage | game/sins.gd:7 "Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round." | "Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6, and their score goes up or down with the new die. On a 1, 2 or 3 they also lose 10. Once from one of your turns to the next." | die picked ui/table_screen.gd:1145-1152; random face game/rules.gd:715; score moves by the difference :844 (a 5 can come up 6: +10); loss :718-719; the once resets at the start of Wrath's turn :356, not at round_number :347-348 |
| Entangling Allure | game/sins.gd:14 "Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them." | "Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If the picks match, you take one of those dice to keep, unless they are on 2 dice. If not, the two dice swap. No score changes." | match game/rules.gd:757-766 (dice move for good, no loan; skipped when the owner cannot spare, :761, :145); no match :768-769; no `add_points` anywhere in :747-770 |
| Entangling Allure, two players | game/sins.gd:34 "If you and the other player both rolled the same number, you each pick one of your dice in secret. If your picks match, you keep theirs. If not, you swap them." | "If you and the other player both rolled the same number, you each pick one of your dice in secret. If your picks match, you take theirs to keep, unless they are on 2 dice. If not, you swap them. No score changes." | same lines; at two players only the other player can be taken from (:761 `i != seat`) |

Notes, left off the cards because they are rare:
- Spark on a player whose roll scored nothing (Purgatory, a lost Hubris: `last_mult` 0, game/rules.gd:209, :224): the score stays 0, and a 1-3 still costs them 10 (:718-719).
- Who picks the die on an Allure match: Lust, when both dice could be taken (ui/table_screen.gd:1298-1303).

## 2. Where the free-attack rule is shown

The rule: game/rules.gd:69 `FREE_KEYS := ["strike", "aura", "superiority", "bite"]`; :277-286, free while `final_leader(s) >= 0`, or `mine < top and top - mine <= free_gap` (150, game/config.gd:50). A player tied for the top is not "behind", hence "trail".

| Place | Old (file:line) | New (proposed) |
|---|---|---|
| Vengeful Strike card | game/sins.gd:8 "The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running." | "The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running. Free in the final round, or when you trail the leader by 150 or less." |
| Vengeful Strike, two players | game/sins.gd:32 "The other player chooses: lose 50, or lend you a die for your next 2 turns. Not two turns running." | "The other player chooses: lose 50, or lend you a die for your next 2 turns. Not two turns running. Free in the final round, or when you trail them by 150 or less." |
| Lethargic Aura card | game/sins.gd:26 "On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10." | "On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10. Free in the final round, or when you trail the leader by 150 or less." |
| Superiority card | game/sins.gd:20 (above) | as in section 1 |
| Voracious Bite card | game/sins.gd:23 "Steal 20 from a player. Not the same player twice running." | "Steal 20 from a player. Not the same player twice running. Free in the final round, or when you trail the leader by 150 or less." |
| Voracious Bite, two players | game/sins.gd:36 "Steal 20 from the other player. Not on two turns running." | "Steal 20 from the other player. Not on two turns running. Free in the final round, or when you trail them by 150 or less." |
| How to play | ui/table_screen.gd:72-81 (no line) | new line: "Strike, Aura, Superiority and Bite are free in the final round, or when you trail the leader by 150 or less." |
| Sin card from a window tap | ui/table_screen.gd:974 "\n\n%s is free in the final round, and when you are within %d points of the leader and not the leader." | Drop this line once the cards carry the sentence; else the card says it twice (the body comes from `Sins.text`, :973). |
| Sin pick sheet | ui/table_screen.gd:4288-4292 (`Sins.text(key, seats)` only) | Nothing to add: it gets the new card words. |
| Ability row, short line | ui/table_screen.gd:2075-2077 `"Free"`; :3913 `"Free: "`; :3942 "Free: take %d from a player" | Keep as is. |
| Match log | ui/table_screen.gd:1336 `" (free)"` | Keep as is. |

If 150 changes, the card words go out of date: game/sins.gd has no number substitution (its text is fixed, game/sins.gd:53-56). Another option is to add the sentence in code from `cfg.free_gap`, as ui/table_screen.gd:974 does now.

## 3. How to play (HOWTO, ui/table_screen.gd:72-81)

| # | Old (file:line) | New (proposed) | Code |
|---|---|---|---|
| final round | :73 "Reach 1000 and that round is the last: then the highest score of 1000 or more wins." | "If anyone out of Purgatory is on 1000 or more when a round ends, the match is over and the highest score wins." | checked only after the last seat, game/rules.gd:338-344; skips anyone under 1000 or in Purgatory then, :300 |
| tie | (none) | "A tie goes to the player who comes later in the turn order." | game/rules.gd:302 `q.points >= s.seats[best].points` |
| Purgatory | :75 "If every die shows 1, 2 or 3 you are in Purgatory: no score, and your turn ends. On your next turn, one die showing 1, 2 or 3 gets you out." | keep, and add after it: "While in Purgatory you cannot win, buy a die or use abilities, except Envy's Glance." | win :300; buy :246 (phase END, :236); abilities :521 `if p.purgatory and key != "glance"`; The Vig :255 and Slow Drip :231 are off too |
| Tier 2 | :77 "Each Sin has two abilities. Tap a Sin's window to read them. The second opens at 350 points." | Already there. If wanted: "... The second opens at 350 points and stays open." | game/rules.gd:368-369 (`p.tier2 = true`, never set back) |
| 2-dice floor | (none) | "No one ever has fewer than 2 dice." | game/config.gd:10 `"min_dice": 2`; game/rules.gd:143-145 `spare` |
| free attacks | (none) | see section 2 | |

Possible order: :73 final round, then the tie line, :74, :75, the Purgatory line, :76, the 2-dice line, :77, the free line, :78, :79, :80. That is 12 lines, up from 8.

The window-tap card says "No abilities in Purgatory." (ui/table_screen.gd:972); Envy's Glance works there (game/rules.gd:521, :641). Possible new words: "No abilities in Purgatory, except Green-Eyed Glance."

## 4. One word: "supply" or "pot"

Searched with `git show HEAD:<file> | grep -n -i -w -E "supply|pot"` over ui/, game/, tests/, docs/step1-rules.md and CLAUDE.md. Code names that hold the word inside them (`seen_supply`, `pot_chip`, `pot_label`, `supply_changed`) are listed where the grep found them. P = the player sees it (on screen, or in the match log / Copy log).

### "supply"

| File:line | Text | P | Proposed |
|---|---|---|---|
| ui/table_screen.gd:590 | event_line, Feast: "%s used %s: a %d went to the supply for %d points." (shown in the match log and Copy log, :1334, :1347) | P | "%s used %s: a %d went to the pot for %d points." |
| docs/step1-rules.md:9 | "the shared supply starts with 6 spare dice" | doc | "the pot starts with 6 spare dice" |
| docs/step1-rules.md:25 | "**Buy a die:** 50 points from the supply" | doc | "**Buy a die:** 50 points, from the pot" |
| game/config.gd:8 | comment "dice in the shared supply at the start" | code | optional: "dice in the pot at the start" |
| game/config.gd:14 | comment "points for one die from the supply" | code | optional: "from the pot" |
| game/state.gd:33 | `var supply := 0            # dice no one holds` | code | keep the name; optional comment "dice no one holds (the pot on screen)" |
| game/rules.gd:97 | `s.supply = int(cfg.spare_dice)` | code | keep |
| game/rules.gd:112 | comment "the seats' dice and the supply." | code | keep or "the pot" |
| game/rules.gd:114 | `var n: int = s.supply` | code | keep |
| game/rules.gd:243 | comment "what they can pay for, the supply holds" | code | keep or "the pot" |
| game/rules.gd:249 | `mini(s.supply, ...)` | code | keep |
| game/rules.gd:260 | comment "Buy n dice from the supply." | code | keep or "the pot" |
| game/rules.gd:268 | `s.supply -= n` | code | keep |
| game/rules.gd:798 | `s.supply += 1` | code | keep |
| ui/table_screen.gd:196 | `var seen_supply := -1` (comment already "the pot's count") | code | keep |
| ui/table_screen.gd:3814 | `"POT %d" % s.supply` | code (the shown word is POT) | keep |
| ui/table_screen.gd:3868 | `elif s.supply < 1:` | code | keep |
| ui/table_screen.gd:4301-4302 | `var supply_changed ...`, `seen_supply = s.supply` | code | keep |
| tests/game_test.gd:84 | check label "6 spare dice in the supply" | test | optional "in the pot" |
| tests/game_test.gd:86 | `.supply == 6` | test | keep |
| tests/game_test.gd:184 | `s.supply += 1` | test | keep |
| tests/game_test.gd:200 | `s.supply == 6` | test | keep |
| tests/game_test.gd:203 | label "the die comes from the supply: 4 dice, supply 5" | test | optional "from the pot: 4 dice, pot 5" |
| tests/game_test.gd:226 | `s.supply == 6` | test | keep |
| tests/game_test.gd:228 | `s.supply = 1` | test | keep |
| tests/game_test.gd:229 | label "an empty supply limits the buy" | test | optional "an empty pot" |
| tests/game_test.gd:230 | `s.supply == 0` | test | keep |
| tests/game_test.gd:503 | `s.supply = 2` | test | keep |
| tests/game_test.gd:617 | `s.supply += 1` | test | keep |
| tests/game_test.gd:657 | `s.supply += 1` | test | keep |
| tests/game_test.gd:855 | label "copies Feast: a 5 to the supply for 90" | test | optional "to the pot" |
| tests/game_test.gd:863 | `s.supply -= 1` | test | keep |
| tests/game_test.gd:992 | label "Feast: the 6 goes to the supply for 90", `s.supply == 7` | test | optional "to the pot" |
| tests/game_test.gd:1001 | `s.supply == 6` | test | keep |
| tests/game_test.gd:1085 | `s.supply == 6` | test | keep |
| tests/game_test.gd:1207-1208 | `s.supply < 0`, "supply %d" | test | keep |
| tests/table_test.gd:229 | `not shown().contains("Supply")` (guards against the old Supply line) | test | keep; it does not catch the lower-case log line at ui/table_screen.gd:590 |
| tests/table_test.gd:281, :288, :485, :629 | `h.s.supply ...` | test | keep |

### "pot"

| File:line | Text | P | Proposed |
|---|---|---|---|
| game/sins.gd:22 | Feast card: "Your lowest 4, 5 or 6 goes to the pot and you gain 90. Not two turns running." | P | keep |
| ui/table_screen.gd:1441 | result_line: "Your %d went to the pot for %d." | P | keep |
| ui/table_screen.gd:3814 | top bar "POT %d" | P | keep |
| ui/table_screen.gd:3869 | Buy row: "The pot is empty" | P | keep |
| ui/table_screen.gd:3940 | Feast row: "+%d, your %d goes to the pot" | P | keep |
| ui/table_screen.gd:4151 | armed hint: "Your %d goes to the pot for %d." | P | keep |
| ui/table_screen.gd:90, :195, :198, :1030, :1401, :1588, :3802, :3817, :4297, :4317, :4343, :4353 | comments, `pot_chip`, fly targets `"pot"` | code | keep |
| docs/step1-rules.md:57 | Feast in the table: "goes to the pot" | doc | keep |
| CLAUDE.md:22 | "The pot is in the top bar" | doc | keep |
| tests/table_test.gd:224, :229 (label), :291, :480, :482, :485, :494, :1140, :1145 | "POT 6", "The pot is empty", "goes to the pot", "the pot on the pass page" | test | keep |

Proposed: "pot" wins. It is the word on the top bar, the Buy row, the Feast card, row and hint, and in docs/what-to-test.md:3 ("The pot is in the top bar."). The one player-facing "supply" left is the match log's Feast line, ui/table_screen.gd:590. docs/layout-audit.md:174 already lists it ("Match log wording: \"supply\" (the screen says pot)"). The code name `supply` can stay, as the other code names keep older words (CLAUDE.md:19, "Code names keep the old words").

Outside the grep scope, also "supply": docs/step1-build.md:28 (history), docs/deal-options.md:29, docs/layout-audit.md:144 (the old Feast card, quoted).



## Counts

| Section | Rows |
|---|---|
| Screens and states | 65 |
| Overlays | 20 |
| Navigation rows | 47 |
| Motion rows | 21 |
| State changes with no motion | 20 |
| Sound rows (screens + actions) | 90 |
| Texts (measured, per width) | 638 |
| Texts in code not captured | 217 |
| Options | 17 |
| Edge cases | 13 |
| Device rows | 15 |
| Leftovers | 9 |
| Text/background pairs | 42 |


## Contrast: every text and background pair measured at 393 (WCAG ratio; 4.5:1 is the AA line for body text, 3:1 for large)

| Text colour | Background (as composited) | Lowest ratio | Size pt | Example | Screen |
|---|---|---|---|---|---|
| #15121a | #15121a | 1.0:1 | 14.6 | Play | SC02 |
| #efe6d2 | #efe6d2 | 1.0:1 | 14.6 | Main menu | SC54 |
| #15121a | #09060c | 1.1:1 | 17.1 | I'm Player 1 | SC13 |
| #15121a | #231c24 | 1.1:1 | 14.6 | Close | SC13 |
| #b9b0a6 | #d8b15a | 1.1:1 | 16.0 | +90, your 4 goes to the pot | SC54 |
| #15121a | #08070a | 1.1:1 | 17.1 | End turn | SC54 |
| #efe6d2 | #d8b15a | 1.6:1 | 15.3 | Feast | SC54 |
| #b9b0a6 | #a8383c | 3.0:1 | 30.9 | 2 | SC57 |
| #e06a62 | #1d1418 | 5.5:1 | 26.2 | PURGATORY | SC48 |
| #958d8a | #15121a | 5.7:1 | 13.1 | GREED | SC11 |
| #e06a62 | #15121a | 5.7:1 | 30.2 | -20 | SC21 |
| #b9b0a6 | #2d2522 | 7.0:1 | 16.0 | +90 | SC18 |
| #c29f51 | #1c171e | 7.0:1 | 16.0 | Always on: +20 a buy | SC27 |
| #d8b15a | #2d2522 | 7.4:1 | 15.3 | Confirm Feast | SC18 |
| #b9b0a6 | #231c24 | 7.8:1 | 17.1 | Tap a Sin's window to read its two abili | SC09 |
| #6fb8ff | #231c24 | 7.9:1 | 10.9 | P2 | SC14 |
| #d8b15a | #231c24 | 8.2:1 | 21.8 | GREED | SC10 |
| #ff9d8f | #231c24 | 8.3:1 | 34.2 | Player 1 | SC13 |
| #b9b0a6 | #1c171e | 8.3:1 | 15.3 | The Vig | SC27 |
| #b9b0a6 | #1d1418 | 8.4:1 | 17.1 | Pride · your turn | SC48 |
| #b9b0a6 | #15121a | 8.7:1 | 16.0 | Version 0.30.0 | SC02 |
| #6fb8ff | #15121a | 8.8:1 | 34.2 | Player 2 | SC22 |
| #15121a | #6fb8ff | 8.8:1 | 10.9 | P2 · 1 | SC28 |
| #ff9d8f | #1d1418 | 9.0:1 | 20.0 | Player 1 | SC49 |
| #efe6d2 | #6a2226 | 9.0:1 | 10.9 | P3 | SC65 |
| #d8b15a | #15121a | 9.1:1 | 52.4 | Sinners' Gambit | SC02 |
| #15121a | #d8b15a | 9.1:1 | 10.9 | P2 | SC15 |
| #d8b15a | #16131b | 9.1:1 | 16.0 | Reroll P2's 6 | SC40 |
| #ff9d8f | #15121a | 9.2:1 | 34.2 | Player 1 | SC12 |
| #b9b0a6 | #09060c | 9.4:1 | 13.1 | ROUND 1 · TO 1000 | SC13 |
| #b9b0a6 | #08070a | 9.4:1 | 13.1 | ROUND 4 · TO 1000 | SC54 |
| #d8b15a | #09060c | 9.9:1 | 16.0 | Armed | SC57 |
| #7fe08a | #231c24 | 10.2:1 | 10.9 | P3 | SC14 |
| #7fe08a | #15121a | 11.4:1 | 14.2 | Player 3's dice | SC43 |
| #ffd24a | #231c24 | 11.5:1 | 10.9 | P4 | SC14 |
| #ffd24a | #1d1418 | 12.5:1 | 20.0 | Player 4 | SC48 |
| #efe6d2 | #231c24 | 13.4:1 | 14.9 | The Vig | SC10 |
| #efe6d2 | #1d1418 | 14.5:1 | 42.2 | 630 | SC49 |
| #efe6d2 | #15121a | 14.9:1 | 14.6 | How to play | SC02 |
| #15121a | #efe6d2 | 14.9:1 | 8.4 | 6 | SC15 |
| #efe6d2 | #09060c | 16.2:1 | 14.2 | POT 6 | SC13 |
| #efe6d2 | #08070a | 16.2:1 | 14.2 | POT 6 | SC54 |


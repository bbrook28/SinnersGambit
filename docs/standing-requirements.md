# Standing requirements

(replaced 2026-12-20: SG rules file, How work is chosen) Every audit and review ends with the table at the bottom: each requirement, pass / fail / not checked, with the screenshot or file line that proves it.

Numbers are stable: add new lines at the end of their group, never renumber.

## Devices

1. iPhone 393x852
2. iPhone 375x667
3. Dynamic Island
4. Home bar
5. iPad
6. iPhone Duo

## Look

7. Must never look AI-made
8. Gothic manuscript and stained glass
9. One HD painted style
10. Balatro and Inscryption as the bar
11. No text on wax seals
12. No text that reads as an overlay
13. Sin windows large
14. Depth on every screen, including the main menu
15. Every art piece a fixed swappable slot
16. Ready for final art and VFX

## Play screen

17. Dice front and center
18. No bloat
19. Abilities never leave the turn screen
20. A player knows what an ability will do before using it, without walls of text
21. Every player's total always visible
22. Pot count always visible
23. Stolen, lent and returned dice visibly travel
24. Bought dice show at once, marked active next turn
25. Ability results play out visually
26. Purgatory entry animated with the offending dice highlighted
27. Final round obvious
28. Targets' dice and points visible while choosing

## Approachable

29. Someone who has never played a game understands it
30. Rules reference in game
31. Minimal reading
32. A lead-in before a match starts

## Motion and sound

33. Every state change has a transition
34. Title host animated, slow, 60 FPS
35. Sin windows animated
36. Spoken lines slow enough to read
37. Gothic audio, not realistic
38. No silent screens
39. Every action has a sound and a haptic

## Pass and play

40. Players not holding the phone have something to watch or do

## Type and touch

41. Cinzel Bold for titles, names, numbers, dice, buttons
42. EB Garamond for sentences, 16 pt or more
43. Nothing under 13 pt
44. Taps 44 pt
45. Safe areas
46. Nothing moves between states

## App shell

47. Own splash
48. Main menu
49. Options
50. Restart and back to Sin pick
51. Match log kept on restart
52. Test notes in game
53. Version shown

## Resilience

54. A match survives closing the app, a call and auto-lock
55. The screen stays awake during play

## Access

56. Reduce motion honored
57. No meaning by color alone
58. Text contrast passes

## Truth

59. Card text, hints, How to play and the rules doc all match the code

## Ship

60. Nothing from the old game ships
61. Credits and licenses in app
62. Local and CI builds match

## From CLAUDE.md and docs/

63. Still a dice game with the Seven Sins in stained glass; everything else is open. (CLAUDE.md:2)
64. Step 1 is 2 to 4 players passing one phone; the player count is chosen on the How to play card. (CLAUDE.md:5, CLAUDE.md:10; docs/step1-rules.md:8) Superseded in part (Stage 7e, audit 9.8): the count is chosen on setup (New match), not on the How to play card.
65. Build exactly what docs/step1-rules.md says; ask Ben about any gap. (CLAUDE.md:6; docs/step1-build.md:10)
66. If something is missing or two lines of the rules disagree, stop and ask Ben; do not fill the gap yourself. (docs/step1-build.md:10)
67. Where Ben's PDF rulebook and the Google Doc differ, the PDF wins. (docs/step1-rules.md:4)
68. The UI does all the work: every rule the player meets is shown and explained on screen. (CLAUDE.md:37)
69. Every rule the player meets is shown on screen in plain words. (docs/step1-build.md:46)
70. Every feature must serve one of the five moments: push-your-luck with an audience; promises made and broken; Purgatory; fast and easy to understand; messing with others through abilities. (docs/fun-brief.md:7-12)
71. The goal is a race to the point cap with two valid ways to win: straight play, or deals and betrayal. (docs/fun-brief.md:5)
72. Drop the V5 additions (bets, chains, Master's call, comeback offers) unless one clearly serves a moment. (docs/fun-brief.md:14)
73. Not in step 1: Tier 3, the chain multiplier, bets, the Master's call, comeback offers, temptations, marks, claims, bots, new art. (docs/step1-rules.md:77; CLAUDE.md:11; docs/step1-build.md:43)
74. No gifts; deals are talk only. (docs/step1-rules.md:26)
75. Points never go below 0, and you cannot pay a cost you do not have. (docs/step1-rules.md:12)
76. Each player's last roll stays on screen until they roll again. (docs/step1-rules.md:13)
77. Spark of Rage out of turn: the phone is not passed to Wrath and there is no hidden prompt. (docs/step1-rules.md:61)
78. Entangling Allure's picks are secret: each picker's screen shows nothing to the others, then both picks are shown together. (docs/step1-rules.md:65)
79. Pass-and-play hides only what is secret; the rest stays on one shared screen. (docs/layout-audit.md:66)
80. Every number of the step 1 game lives in game/config.gd; the Sin cards' words in game/sins.gd; game/ has no UI. (CLAUDE.md:7; game/config.gd:1)
81. Rules in their own folder with no UI, every number in one config, the screen built in code, a test that drives the screen as taps would. (docs/step1-build.md:23)
82. Card text is checked against what game/rules.gd does; where they differ the words change to say what the code does, with no rule change unless Ben rules. (docs/layout-audit.md:130; docs/step1-rules.md:46)
83. Dice poker (ui/dice_screen.gd, dice/) stays in the repo, unused; nothing in dice/ applies to step 1. (CLAUDE.md:13; docs/step1-build.md:24)
84. Dice poker shown words stay plain; tests/ui_test.gd fails on draw, throw, wild, lone, hosts, straight, full house, high die, seal, snuff(s). (CLAUDE.md:19; tests/ui_test.gd:485)
85. Dice poker code names keep the old words; the screen says roll and "counts as". (CLAUDE.md:19; docs/rules.md:5)
86. In dice poker, which face a Sin names is only paint: a new Sin needs a new shape. (CLAUDE.md:25)
87. Godot 4.7 stable, standard build, GDScript, 2D, Mobile renderer, portrait 1080x1920 stretched to fit phone and iPad; targets Android and iOS. (CLAUDE.md:17) (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") The 0.30.0 TestFlight build is iPhone only (Ben, 2026-11-29); iPad and Duo stay parked. Supported sizes (Ben, 2026-11-29): 393 x 852, 402 x 874 and 440 x 956 only; every other size, the iPhone SE (375 x 667) included, is out of the tests and captures.
88. Design for two shapes from the start, tall (iPhone) and squarish (iPad and both Duo screens, about 1.4 to 1). (CLAUDE.md:12) (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") The 0.30.0 TestFlight build is iPhone only (Ben, 2026-11-29); iPad and Duo stay parked. Supported sizes (Ben, 2026-11-29): 393 x 852, 402 x 874 and 440 x 956 only; every other size, the iPhone SE (375 x 667) included, is out of the tests and captures.
89. The layout must survive a fold or unfold mid-match. (CLAUDE.md:12)
90. Until the art and layout pass, the stopgap layout stays phone-only. (CLAUDE.md:12)
91. Sizes are points of a 390-wide screen scaled by width, at three levels (normal, crowded, small for 375x667); the largest whose page fits is used. (CLAUDE.md:8) Superseded (Stage 7e, audit 9.8): layout v2 sizes everything in layout points from its frames (docs/layout-v2.md); the levels only size what is drawn outside them.
92. EB Garamond for every sentence, never under 16. (CLAUDE.md:8; docs/layout-audit.md:3, :96, :113)
93. Nothing outside the safe area, nothing cut off or running into the bottom button. (docs/layout-audit.md:3, :113; CLAUDE.md:22)
94. Only the look moves: every tap changes the match at once; transitions are off while TableScreen.still (tests, screenshots) or headless. (CLAUDE.md:8; docs/layout-audit.md:85)
95. Using an ability never leaves the turn screen, except Allure's secret picks. (docs/layout-audit.md:108; CLAUDE.md:22)
96. Arming an ability moves nothing: a fixed space under each plate for the last roll or a reason. (docs/layout-audit.md:76; CLAUDE.md:22)
97. Ability rows always in the same order (the Sin's two, then Buy a die), each with what it does or why not. (CLAUDE.md:22) Superseded (Stage 7e, audit 9.8): the rows are tokens in one row, in the same order (docs/layout-v2.md, "Tokens"); a token's detail or reason shows in the hint.
98. You know what an ability will do before using it: each row and target shows its live outcome. (docs/layout-audit.md:109)
99. Strike and Deal choices (on a card in the table's band since layout v2) are each at least 44 pt tall (every button 44 points or taller in tests). (docs/layout-audit.md:79; tests/table_test.gd:737-741)
100. An effect plays where it lands; anything that moves travels there and what it lands on bumps. (docs/layout-audit.md:63-64)
101. Rules text sits behind a tap; the button or card itself carries the number you need. (docs/layout-audit.md:65)
102. Everything you tap is in the bottom half, under the thumb; nothing needs the phone put down. (docs/layout-audit.md:115)
103. The title host animates at 60 FPS; nothing jumps; nothing loops faster than every 6 s. (docs/layout-audit.md:100) Note (Ben, 2026-11-29): candle flames may flicker faster than 6 s, flames only: never repeating, small, pivot at the wick, stopped under Reduce Motion, still and headless. Everything else keeps the periods in the room's slot sheet. Note (Ben, 2026-11-30): motion on tappable things may loop faster than 6 s.
104. The pot is always on screen in the top bar. (docs/layout-audit.md:88; CLAUDE.md:22) Superseded (Stage 7e, audit 9.8): the pot is always on screen, as a dish on the table (docs/layout-v2.md, "Table").
105. The concept comes first: interview Ben and get a one-page pitch approved before any game code. (CLAUDE.md:33)
106. Plan first and get Ben's OK; small steps, then stop for Ben to play. (CLAUDE.md:34; docs/step1-build.md:34)
107. Short replies, one recommendation. (CLAUDE.md:34)
108. Commit locally; push only when Ben says (the repo is public). (CLAUDE.md:35; docs/step1-build.md:44)
109. Never commit project.godot. (CLAUDE.md:35; docs/step1-build.md:17, :50)
110. Never commit .claude/. (docs/step1-build.md:50)
111. Add files to git by name; `git commit -a` picks up project.godot. (docs/step1-build.md:50)
112. No TestFlight build without Ben's word. (docs/step1-build.md:44)
113. Bump the minor of VERSION in ui/version.gd for each build Ben plays (the patch for fixes to it). (CLAUDE.md:18; ui/version.gd:1-2)
114. No version bump until Ben asks for a build. (docs/step1-build.md:44)
115. `bash tests/run_all.sh` and tests/load_check.gd pass before each commit; CI runs both before the export. (docs/step1-build.md:45; CLAUDE.md:18)
116. Tests and the load check: `bash tests/run_all.sh`. (CLAUDE.md:28)
117. Never grade your own visual work: send evidence (screenshots at device size, clips) without a verdict. (CLAUDE.md:36; docs/step1-build.md:47)
118. Nothing is done without evidence. (CLAUDE.md:36)
119. Screenshots at phone size, `--resolution 1080x2340`. (docs/step1-build.md:47; CLAUDE.md:8)
120. Ben judges feel himself; Claude writes the code and Ben reviews it. (CLAUDE.md:40)
121. `TableScreen.test_notes` is the one switch for Test notes: off for a release build. (CLAUDE.md:22; ui/table_screen.gd, `test_notes`)
122. docs/what-to-test.md is bundled by the export and is always the TestFlight What to Test text, set by ios.yml. (CLAUDE.md:22; .github/workflows/ios.yml:177-185)
123. Keep docs/rules.md (dice poker) true when one of its rules changes; it states only what the code does, and if it disagrees with the code the code is right. (CLAUDE.md:22; docs/rules.md:3)
124. Updating CLAUDE.md for step 1 is part of the build; show Ben the change. (docs/step1-build.md:11)
125. The old game is at tag archive/sinners-gambit-v1: read it with git show, copy ideas and small pieces, never restore it wholesale. (CLAUDE.md:3; docs/step1-build.md:26)
126. Scripts use preload consts, not class_name, so headless --script runs work. (docs/step1-build.md:51)
127. A broken --script pops a modal alert on Windows: try one run before starting several. (docs/step1-build.md:52)
128. git autocrlf is on: keep each file's line endings when editing. (docs/step1-build.md:53)
129. Run Godot jobs longer than about two minutes in the background. (docs/step1-build.md:54)
130. Two untracked files in docs/superpowers/ belong to another project: leave them. (docs/step1-build.md:55)
131. Leave the existing dice poker tests in place. (docs/step1-build.md:56)
132. Balance calls in docs/balance-audit.md are not built until Ben rules on them. (docs/balance-audit.md:3; CLAUDE.md:22)
133. The Pact and Seal a Pact stay on paper: no code. (docs/pact-options.md:8; docs/deal-options.md:3)
134. Superseded: "No rebalancing. Costs, numbers and abilities are built as written." (docs/step1-build.md:42), now overridden by Ben's dated rulings (docs/step1-rules.md:34-46).
135. Superseded: "Flat blockout: plain boxes and text. No new art. No SpriteCook credits." (docs/step1-build.md:41); the kept window art is on (CLAUDE.md:8). "No new art" still stands (docs/step1-rules.md:77).
136. Every text color passes 4.5:1 on BG and PANEL; oxblood only for frames and fills, red words use RED_TEXT. (ui/table_screen.gd:28-29) Superseded in part (Stage 7e, audit 9.8): the marks are 4.5 under 20 pt and 3.0 from 20 pt, measured against the brightest ground under each text (docs/layout-v2.md, "Contrast"); red words use `DANGER` (`RED_TEXT` is gone). Exception (Ben, 2026-12-01: "Dim to about 3:1"): a link on the home screen that is off (LAST MATCH with no last match) is 3.0:1 to 3.5:1 against the mean under it at the four measured sizes, with no rule or ornament. (ui/room.gd, `LINK_OFF_DIM`; measured by tools/room_shots.gd and build/room_tools/menu_contrast.py)
137. A grayed row gives the rules' own reason, never a vague "Not now". (ui/table_screen.gd, `_short`)
138. A badge on a window is two lines at most (the layout test counts them). (ui/table_screen.gd, `_strip` and `_fit_label`: the badge sits in the strip under the window since layout v2)
139. Text written for Ben to publish or send as his own (store text, docs, posts) follows the human-writing skill and its scanner. (/home/user/My-Website/CLAUDE.md, "Writing")
140. (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") Portrait only (Ben, 2026-11-29): no landscape layout, capture or test; the sizes are the 11 portrait ones in docs/layout-v2.md (iPhones, iPad portrait and its half and third windows, iPhone Duo folded and unfolded). (docs/layout-v2.md, "Portrait only") Supported sizes (Ben, 2026-11-29): 393 x 852, 402 x 874 and 440 x 956 only; every other size, the iPhone SE (375 x 667) included, is out of the tests and captures.

## Screen quality (from the 0.38.0 screen audit, 2026-12-14; how to meet them: docs/screen-checklist.md)

141. Every ability use and every state change shows a line on screen that says who did what to whom and how much (a failed Hubris, a Glance copy, a Purgatory fall and escape, a Spark on someone else's turn included). (build/main_screen/audit038/AUDIT_038.md rows 1, 5, 6, 15)
142. "You" is the player whose turn it is; other seats are "Player N" in sentences and "PN" on plates, tags and buttons; a Sin's name never stands for a seat. (AUDIT_038 rows 6, 17)
143. One name per ability: the full name on cards and sheets, the short name on buttons, and no other forms. (AUDIT_038 row 17)
144. The score panel's columns keep one meaning before and after the roll; THIS TURN itemizes every ability gain or cost, and the shown numbers add up. (AUDIT_038 row 4)
145. The dice shown are the dice rolled: a tray's places match "Roll N dice", a lent die leaves the lender's tray and seat, a borrowed or copied die shows in the borrower's. (AUDIT_038 rows 2, 3, 5)
146. One status-tag component for every seat status; its owner is named when it is not on the owner's seat; no bare floating text; a status never looks like a button. (AUDIT_038 rows 13, 22)
147. An armed label is drawn at full strength; a disabled control shows its reason. (AUDIT_038 row 11)
148. The message bar grows to fit its lines; no line touches a rim. (AUDIT_038 row 18)
149. An open sheet or card covers or dims everything under it. (AUDIT_038 row 14)
150. No empty band over 120 pt in a panel or between the seat row and the board unless the design calls for it and the handoff says so; panels fit their content. (AUDIT_038 rows 10, 30)
151. Buttons in a pair or row are the same size and line up. (AUDIT_038 row 31)
152. Every hint and result is a whole sentence with a verb; a cost is labelled as a cost, never confusable with an effect. (AUDIT_038 row 16)
153. No placeholder words or values in a release build ("Later", "TODO", "–" for a missing value, test times). (AUDIT_038 rows 9, 20)
154. Curly apostrophes and quotes; Cinzel numbers never read as letters. (AUDIT_038 rows 29, 33)
155. No picture is drawn larger than its own pixels on any phone. (AUDIT_038 row 23)
156. Nothing important in a picture is cut by the screen edge, a frame or another element; art never covers the title. (AUDIT_038 rows 23, 25)
157. A state that replaces a Sin's portrait has its own version for each Sin. (AUDIT_038 row 8)
158. One frame per kind of window, with clean edges at 3x; one texture for each kind of panel. (AUDIT_038 rows 24, 28)
159. Test: the strings lint passes (banned forms, placeholders, straight apostrophes, verbless lines) over every shown string and game/sins.gd. (docs/screen-checklist.md section 5)
160. Test: every ability and state change ends with a non-empty line, and every THIS TURN ledger (the ledger card's rows) adds up. (docs/screen-checklist.md section 5)
161. Test: no Label is shown on the table outside the tag, plate, bar, button or card components. (docs/screen-checklist.md section 5)
162. Test: armed labels at alpha 1.0; every disabled control has a reason. (docs/screen-checklist.md section 5)
163. Test: no visible table node shows through an open sheet or card. (docs/screen-checklist.md section 5)
164. Test: every TextureRect is drawn at or under its texture's size on the largest phone. (docs/screen-checklist.md section 5)
165. The sweep covers every screen and state in docs/screen-checklist.md section 6, with no byte-identical shots unless listed, and each shot's json lists only what is on screen; a new screen or state is added to the shot list in the stage that builds it. (AUDIT_038, "Not covered")
166. Every stage that changes what the player sees ends its handoff with the checklist table (pass / fail / not checked, with the crop or test), the state sheet and the string table; chat's review uses the whole checklist on all four phones at 1:1; one real full match is played before a TestFlight push. (docs/screen-checklist.md sections 1, 2, 7)

## Supported sizes (Ben, 2026-11-29)

(replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") Everything must be right at three sizes: 393 x 852 (`iphone`), 402 x 874 (`iphone17`) and 440 x 956 (`iphone_max`); `TableScreen.SUPPORTED`. The tests and captures run at these three only, and the default test screen is the 393 x 852 shape (`tests/table_test.gd`, `TALL`).

Sizes that left the tests and captures (still in `TableScreen.DEVICES` for the layout code, not checked): 375 x 667 (`se`), 756 x 1158 (`mini_p`), 1032 x 1376 (`pro_p`), 688 x 1032 (`pro_half`), 459 x 1032 (`pro_third`), 378 x 1158 (`mini_half`), 466 x 678 (`duo_folded`), 669 x 951 (`duo_open`).

Removed with the SE (nothing at the three sizes used them): the Sin pick's short-screen form (`pick_tight`: windows held at `PICK_MIN`, the page's gaps tightened), the Sin card's scroll box on the Sin pick (`pick_scroll`), and its fade at the foot (`pick_fade`, `_pick_fade_now`, the `_Fade` class). The rules' adaptive line gap on setup (`_rules_gap`) went with How to play leaving setup.

## Release list (before 1.0)

- Check a match can be finished on the iPhone SE (375 x 667).
- Replace the placeholder sounds on the home screen: `press.wav`, `dice_roll.wav` and `die_land.wav` in `assets/audio/` (dice poker's files, used as placeholders; Ben, 2026-11-30).
- Replace the placeholder sounds on the turn screen (Stage 8): `dice_roll.wav` (the roll), `die_land.wav` (each die meeting the felt, a moved die forming), `tick.wav` (the score counting up) and `bust.wav` (Purgatory's hit) in `assets/audio/` (dice poker's files, used as placeholders). They are off (`TableScreen.SOUND_ON`, false; Stage 8e, Ben, 2026-12-07: "The TestFlight build is silent and keeps its haptics"; since Stage 8f the switch covers only these dice sounds, and the home screen keeps its sounds): turn it on with the new sounds.
- The Master's sounds in Purgatory (Stage 8b): the laugh is `bust.wav`, his start on a freeing die `skull.wav` with `snuff.wav` 6 dB under (dice poker's files, placeholders), behind the same `SOUND_ON` switch, off. His release is silent (Ben's card "Silent for now (Rec.)"): a sound for it, if wanted, is new work.
- The boot splash and the iOS launch screen (`assets/icons/splash.png`) still show the old splash picture, so they do not match the home screen (CLAUDE.md, the home screen bullet).
- The gold leaf on live text (`Kit.gilt`, a shader) has never been run on a phone: check it on a device, its look and its frame time (docs/layout-v2.md, "Gold leaf").

## Art pass list

- Play now throws the dice from the painted table into Sin selection, a flat dark page of outlined boxes. It is the most jarring cut in the app. (Ben, 2026-11-30)
- TEST NOTES letters carry an embossed pattern the other two links lack. (Ben, 2026-11-30)

## Parked: listed, not to be built

- Grammar pass
- Tier 3
- Deals / Pact
- 2-player balance
- Solo bots
- Final font

## Audit table: full inventory, 2026-11-29 (follow-up)

This audit is an inventory, and chat judges, so every line is "not checked" here. The last column points to where the evidence is in docs/full-inventory.md and the artifact; screen captures are named <row>_<size> (twelve sizes, build/audit/inv).

| # | Requirement | Pass / fail / not checked | Evidence to look at |
|---|---|---|---|
| 1 | iPhone 393x852 | not checked | screens *_393, native 1179 x 2556; also *_402 and *_440 (follow-up) |
| 2 | iPhone 375x667 | not checked | screens *_375, native 750 x 1334 |
| 3 | Dynamic Island | not checked | section 9; safe areas 59/34 (*_393) and 62/34 (*_402, *_440) applied through the game's inset code, bands drawn by the capture tool |
| 4 | Home bar | not checked | section 9; bottom band on *_393, *_402, *_440 |
| 5 | iPad | not checked | section 9: start and finish per size (item 8); *_ipadmini_p/l, *_ipadpro_p/l, *_pro_half, *_pro_third |
| 6 | iPhone Duo | not checked | section 9 (item 8); *_duo_outer, *_duo_inner; fold not captured |
| 7 | Must never look AI-made | not checked | - |
| 8 | Gothic manuscript and stained glass | not checked | - |
| 9 | One HD painted style | not checked | - |
| 10 | Balatro and Inscryption as the bar | not checked | - |
| 11 | No text on wax seals | not checked | - |
| 12 | No text that reads as an overlay | not checked | - |
| 13 | Sin windows large | not checked | - |
| 14 | Depth on every screen, including the main menu | not checked | - |
| 15 | Every art piece a fixed swappable slot | not checked | section 20 seams |
| 16 | Ready for final art and VFX | not checked | - |
| 17 | Dice front and center | not checked | - |
| 18 | No bloat | not checked | - |
| 19 | Abilities never leave the turn screen | not checked | - |
| 20 | A player knows what an ability will do before using it, without walls of text | not checked | SC20, SC24, SC33, SC36 badges and rows |
| 21 | Every player's total always visible | not checked | plates on every turn screen; the count does not run (item 9, MO12C) |
| 22 | Pot count always visible | not checked | top bar POT on turn screens |
| 23 | Stolen, lent and returned dice visibly travel | not checked | MO10, MO11, MO14, MO15; loan tags SC28 |
| 24 | Bought dice show at once, marked active next turn | not checked | SC16 |
| 25 | Ability results play out visually | not checked | - |
| 26 | Purgatory entry animated with the offending dice highlighted | not checked | MO16, SC48; SC48, SC49, SC65 |
| 27 | Final round obvious | not checked | SC50; tie SC92 |
| 28 | Targets' dice and points visible while choosing | not checked | SC20, SC24 |
| 29 | Someone who has never played a game understands it | not checked | - |
| 30 | Rules reference in game | not checked | SC04, SC56, SC81 (2 players); Sin cards SC68-SC74, SC82-SC88 |
| 31 | Minimal reading | not checked | - |
| 32 | A lead-in before a match starts | not checked | SC07 |
| 33 | Every state change has a transition | not checked | section 4, the no-motion list; MO05 has none (item 9) |
| 34 | Title host animated, slow, 60 FPS | not checked | MO02 |
| 35 | Sin windows animated | not checked | - |
| 36 | Spoken lines slow enough to read | not checked | - |
| 37 | Gothic audio, not realistic | not checked | - |
| 38 | No silent screens | not checked | section 5 |
| 39 | Every action has a sound and a haptic | not checked | section 5; section 5 |
| 40 | Players not holding the phone have something to watch or do | not checked | pass page SC12, SC22 |
| 41 | Cinzel Bold for titles, names, numbers, dice, buttons | not checked | section 6 fonts |
| 42 | EB Garamond for sentences, 16 pt or more | not checked | section 6 fonts |
| 43 | Nothing under 13 pt | not checked | section 6 sizes; the 217 code texts rechecked (item 5) |
| 44 | Taps 44 pt | not checked | element tables (tap targets) |
| 45 | Safe areas | not checked | - |
| 46 | Nothing moves between states | not checked | table_test test_still |
| 47 | Own splash | not checked | SC01 |
| 48 | Main menu | not checked | - |
| 49 | Options | not checked | section 7 |
| 50 | Restart and back to Sin pick | not checked | SC57, SC58; SC09-SC11, SC75-SC80, SC89 |
| 51 | Match log kept on restart | not checked | SC57, SC58; section 8 restart row; SC06, SC66 (last match), SC55, SC67 (this match) |
| 52 | Test notes in game | not checked | SC05, SC13 |
| 53 | Version shown | not checked | SC02; log header SC91 |
| 54 | A match survives closing the app, a call and auto-lock | not checked | section 12, 13 |
| 55 | The screen stays awake during play | not checked | section 13 |
| 56 | Reduce motion honored | not checked | section 15 |
| 57 | No meaning by color alone | not checked | section 15 |
| 58 | Text contrast passes | not checked | contrast table, redone (item 7) |
| 59 | Card text, hints, How to play and the rules doc all match the code | not checked | section 16, Part 4 |
| 60 | Nothing from the old game ships | not checked | section 17, Part 4 F14 |
| 61 | Credits and licenses in app | not checked | section 19 |
| 62 | Local and CI builds match | not checked | section 18 |
| 63 | Still a dice game with the Seven Sins in stained glass; everything else is open. | not checked | - |
| 64 | Step 1 is 2 to 4 players passing one phone; the player count is chosen on the How to play card. | not checked | - |
| 65 | Build exactly what docs/step1-rules.md says; ask Ben about any gap. | not checked | - |
| 66 | If something is missing or two lines of the rules disagree, stop and ask Ben; do not fill the gap yourself. | not checked | - |
| 67 | Where Ben's PDF rulebook and the Google Doc differ, the PDF wins. | not checked | - |
| 68 | The UI does all the work: every rule the player meets is shown and explained on screen. | not checked | - |
| 69 | Every rule the player meets is shown on screen in plain words. | not checked | - |
| 70 | Every feature must serve one of the five moments: push-your-luck with an audience; promises made and broken; Purgatory; fast and easy to understand; messing with others through abilities. | not checked | SC48, SC49, SC65 |
| 71 | The goal is a race to the point cap with two valid ways to win: straight play, or deals and betrayal. | not checked | - |
| 72 | Drop the V5 additions (bets, chains, Master's call, comeback offers) unless one clearly serves a moment. | not checked | - |
| 73 | Not in step 1: Tier 3, the chain multiplier, bets, the Master's call, comeback offers, temptations, marks, claims, bots, new art. | not checked | - |
| 74 | No gifts; deals are talk only. | not checked | - |
| 75 | Points never go below 0, and you cannot pay a cost you do not have. | not checked | - |
| 76 | Each player's last roll stays on screen until they roll again. | not checked | - |
| 77 | Spark of Rage out of turn: the phone is not passed to Wrath and there is no hidden prompt. | not checked | - |
| 78 | Entangling Allure's picks are secret: each picker's screen shows nothing to the others, then both picks are shown together. | not checked | SC09-SC11, SC75-SC80, SC89 |
| 79 | Pass-and-play hides only what is secret; the rest stays on one shared screen. | not checked | - |
| 80 | Every number of the step 1 game lives in game/config.gd; the Sin cards' words in game/sins.gd; game/ has no UI. | not checked | SC68-SC74, SC82-SC88 |
| 81 | Rules in their own folder with no UI, every number in one config, the screen built in code, a test that drives the screen as taps would. | not checked | - |
| 82 | Card text is checked against what game/rules.gd does; where they differ the words change to say what the code does, with no rule change unless Ben rules. | not checked | - |
| 83 | Dice poker (ui/dice_screen.gd, dice/) stays in the repo, unused; nothing in dice/ applies to step 1. | not checked | - |
| 84 | Dice poker shown words stay plain; tests/ui_test.gd fails on draw, throw, wild, lone, hosts, straight, full house, high die, seal, snuff(s). | not checked | - |
| 85 | Dice poker code names keep the old words; the screen says roll and "counts as". | not checked | - |
| 86 | In dice poker, which face a Sin names is only paint: a new Sin needs a new shape. | not checked | - |
| 87 | Godot 4.7 stable, standard build, GDScript, 2D, Mobile renderer, portrait 1080x1920 stretched to fit phone and iPad; targets Android and iOS. | not checked | section 9: start and finish per size (item 8); *_ipadmini_p/l, *_ipadpro_p/l, *_pro_half, *_pro_third; SC20, SC24; (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") The 0.30.0 TestFlight build is iPhone only (Ben, 2026-11-29); iPad and Duo stay parked.; Supported sizes (Ben, 2026-11-29): 393 x 852, 402 x 874 and 440 x 956 only; every other size, the iPhone SE (375 x 667) included, is out of the tests and captures. |
| 88 | Design for two shapes from the start, tall (iPhone) and squarish (iPad and both Duo screens, about 1.4 to 1). | not checked | section 9: start and finish per size (item 8); *_ipadmini_p/l, *_ipadpro_p/l, *_pro_half, *_pro_third; section 9 (item 8); *_duo_outer, *_duo_inner; fold not captured; (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") The 0.30.0 TestFlight build is iPhone only (Ben, 2026-11-29); iPad and Duo stay parked.; Supported sizes (Ben, 2026-11-29): 393 x 852, 402 x 874 and 440 x 956 only; every other size, the iPhone SE (375 x 667) included, is out of the tests and captures. |
| 89 | The layout must survive a fold or unfold mid-match. | not checked | - |
| 90 | Until the art and layout pass, the stopgap layout stays phone-only. | not checked | - |
| 91 | Sizes are points of a 390-wide screen scaled by width, at three levels (normal, crowded, small for 375x667); the largest whose page fits is used. | not checked | screens *_375, native 750 x 1334 |
| 92 | EB Garamond for every sentence, never under 16. | not checked | section 6 fonts |
| 93 | Nothing outside the safe area, nothing cut off or running into the bottom button. | not checked | - |
| 94 | Only the look moves: every tap changes the match at once; transitions are off while TableScreen.still (tests, screenshots) or headless. | not checked | section 4, the no-motion list; MO05 has none (item 9) |
| 95 | Using an ability never leaves the turn screen, except Allure's secret picks. | not checked | SC09-SC11, SC75-SC80, SC89 |
| 96 | Arming an ability moves nothing: a fixed space under each plate for the last roll or a reason. | not checked | - |
| 97 | Ability rows always in the same order (the Sin's two, then Buy a die), each with what it does or why not. | not checked | - |
| 98 | You know what an ability will do before using it: each row and target shows its live outcome. | not checked | SC20, SC24, SC33, SC36 badges and rows |
| 99 | Strike and Deal choices on the target's window are each at least 44 pt tall (every button 44 points or taller in tests). | not checked | element tables (tap targets) |
| 100 | An effect plays where it lands; anything that moves travels there and what it lands on bumps. | not checked | MO10, MO11, MO14, MO15; loan tags SC28 |
| 101 | Rules text sits behind a tap; the button or card itself carries the number you need. | not checked | - |
| 102 | Everything you tap is in the bottom half, under the thumb; nothing needs the phone put down. | not checked | - |
| 103 | The title host animates at 60 FPS; nothing jumps; nothing loops faster than every 6 s. | not checked | MO02 |
| 104 | The pot is always on screen in the top bar. | not checked | - |
| 105 | The concept comes first: interview Ben and get a one-page pitch approved before any game code. | not checked | - |
| 106 | Plan first and get Ben's OK; small steps, then stop for Ben to play. | not checked | - |
| 107 | Short replies, one recommendation. | not checked | - |
| 108 | Commit locally; push only when Ben says (the repo is public). | not checked | - |
| 109 | Never commit project.godot. | not checked | - |
| 110 | Never commit .claude/. | not checked | - |
| 111 | Add files to git by name; `git commit -a` picks up project.godot. | not checked | SC09-SC11, SC75-SC80, SC89 |
| 112 | No TestFlight build without Ben's word. | not checked | - |
| 113 | Bump the minor of VERSION in ui/version.gd for each build Ben plays (the patch for fixes to it). | not checked | SC02; log header SC91 |
| 114 | No version bump until Ben asks for a build. | not checked | SC02; log header SC91 |
| 115 | `bash tests/run_all.sh` and tests/load_check.gd pass before each commit; CI runs both before the export. | not checked | - |
| 116 | Tests and the load check: `bash tests/run_all.sh`. | not checked | - |
| 117 | Never grade your own visual work: send evidence (screenshots at device size, clips) without a verdict. | not checked | - |
| 118 | Nothing is done without evidence. | not checked | - |
| 119 | Screenshots at phone size, `--resolution 1080x2340`. | not checked | - |
| 120 | Ben judges feel himself; Claude writes the code and Ben reviews it. | not checked | - |
| 121 | `TableScreen.test_notes` is the one switch for Test notes: off for a release build. | not checked | SC05, SC13 |
| 122 | docs/what-to-test.md is bundled by the export and is always the TestFlight What to Test text, set by ios.yml. | not checked | - |
| 123 | Keep docs/rules.md (dice poker) true when one of its rules changes; it states only what the code does, and if it disagrees with the code the code is right. | not checked | - |
| 124 | Updating CLAUDE.md for step 1 is part of the build; show Ben the change. | not checked | - |
| 125 | The old game is at tag archive/sinners-gambit-v1: read it with git show, copy ideas and small pieces, never restore it wholesale. | not checked | section 17, Part 4 F14 |
| 126 | Scripts use preload consts, not class_name, so headless --script runs work. | not checked | - |
| 127 | A broken --script pops a modal alert on Windows: try one run before starting several. | not checked | - |
| 128 | git autocrlf is on: keep each file's line endings when editing. | not checked | - |
| 129 | Run Godot jobs longer than about two minutes in the background. | not checked | - |
| 130 | Two untracked files in docs/superpowers/ belong to another project: leave them. | not checked | - |
| 131 | Leave the existing dice poker tests in place. | not checked | - |
| 132 | Balance calls in docs/balance-audit.md are not built until Ben rules on them. | not checked | - |
| 133 | The Pact and Seal a Pact stay on paper: no code. | not checked | - |
| 134 | Superseded: "No rebalancing. Costs, numbers and abilities are built as written." (docs/step1-build.md:42), now overridden by Ben's dated rulings (docs/step1-rules.md:34-46). | not checked | - |
| 135 | Superseded: "Flat blockout: plain boxes and text. No new art. No SpriteCook credits." (docs/step1-build.md:41); the kept window art is on (CLAUDE.md:8). "No new art" still stands (docs/step1-rules.md:77). | not checked | - |
| 136 | Every text color passes 4.5:1 on BG and PANEL; oxblood only for frames and fills, red words use RED_TEXT. | not checked | section 15 |
| 137 | A grayed row gives the rules' own reason, never a vague "Not now". | not checked | - |
| 138 | A badge on a window is two lines at most (the layout test counts them). | not checked | - |
| 139 | Text written for Ben to publish or send as his own (store text, docs, posts) follows the human-writing skill and its scanner. (/home/user/My-Website/CLAUDE.md, "Writing") | not checked | - |
| 140 | (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") Portrait only (Ben, 2026-11-29): no landscape layout, capture or test; 11 portrait sizes. | not checked | -; (replaced 2026-12-20: Ben's device cards, SG HANDOFF.md Next step entry "Dev setup #45" and Decisions session #35 "Keep one iPhone") Supported sizes (Ben, 2026-11-29): 393 x 852, 402 x 874 and 440 x 956 only; every other size, the iPhone SE (375 x 667) included, is out of the tests and captures. |

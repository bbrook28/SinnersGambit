# Sinners' Gambit (mobile), restarted
A clean slate (2026-11-20): still a dice game with the Seven Sins in stained glass; everything else is open.
The old game (table game, sims, docs, duel graybox) is at the tag `archive/sinners-gambit-v1`; read it with `git show archive/sinners-gambit-v1:<path>`, never restore it wholesale.

## Step 1 (from 2026-11-24): 2 to 4 players, one phone
The work now. Why: `docs/fun-brief.md`. Rules, approved: `docs/step1-rules.md` (build exactly what it says; ask Ben about any gap). Build order, limits and gotchas: `docs/step1-build.md`.
- Built: the rules, `game/` (no UI; `rules.gd` static functions over `state.gd`, every number in `config.gd`, the Sin cards' words in `sins.gd`), tested by `tests/game_test.gd`. A turn is `roll` (Lust then `use` whisper or `settle`), then `buy` and `use(key, choices)` as allowed, then `pass_turn`; `block(key, choices)` gives the reason an ability cannot be used. All 14 Tier 1 and Tier 2 abilities are in; the readings the cards do not spell out are listed at the top of `rules.gd`.
- The current game's rules are `docs/step1-rules.md`. Its section "The final rule set of Stage 11" overrides older rulings where they differ.
- What is built, stage by stage, and every build so far: `docs/HISTORY.md` (not loaded at start; read the part you need).
- Not built: Tier 3.
- iPhone Duo support (Ben, 2026-12-18: "both games should be built for all iphone duo resolutions/configurations. Most apps dont do this yet so itd be good marketing"): folded (outer screen), open (inner screen), fold or unfold mid-match, and both orientations in each (the game locks portrait today, `window/handheld/orientation=1`). It moves before the solo playtest (Ben's card "Move it earlier"); the next SG code session plans it and Ben OKs the order on a card. Design for two shapes from the start, tall (iPhone) and squarish (iPad, and both Duo screens, about 1.4 to 1), and the layout must survive a fold or unfold mid-match. iPad support stays parked (Ben, 2026-11-29) for the real art and layout pass.

## Kept
- `assets/art/` (the glass windows are `assets/art/runtime/sins/<sin>.png`; the Master of the Dance, the Danse Macabre Reaper, is in `assets/art/master/`), `assets/fonts/` (Pirata One, IM Fell English, Cinzel), `assets/icons/`.
- Godot 4.7 stable (standard build, GDScript), 2D, Mobile renderer, portrait 1080x1920 stretched to fit phone and iPad. Targets iOS. Android is not built or tested; dropped for now, Ben 2026-12-12.
- iOS builds on GitHub Actions (`.github/workflows/ios.yml`, `export_presets.cfg`). The workflow reads `VERSION` from `ui/version.gd` (bump the minor for each build Ben plays) and runs `tests/load_check.gd` and `tests/run_all.sh` before the export.
- `ui/main.tscn` opens the step 1 game: `ui/main.gd` puts `ui/table_screen.gd` on screen, starting on its main menu.

## Commands (godot = the Godot 4.7.2 console exe; `tests/run_all.sh` has the path)
- Tests: `bash tests/run_all.sh`.
- Step 1 sim: `godot --headless --path . --script res://sim/table_sim.gd -- [matches=4000] [seed=1] [seats=2,3,4] [pass=full,lean,plain] [modes=A,S,C] [lock=0] [cap=0,1,2] [human=<seat>|rand] [cpucap=1] [piles=1] [lineups=1] [hero=full|lean] [diag=1] [<config key>=<n>] [out=name]` -> `build/sim_step1/<out>_<seed>.txt` (every option, the modes and the bots: the top of the file; the deals, pacts, attack, arows, r27, fixsets and o11 rows were removed in Stage 13f and are in git up to `017e131`).
  - The step 1 table sim (`build/sim_step1/table_sim.gd`, `table_sim_feast.gd`, git-ignored) has bots that use every Tier 2 ability every turn, never gift or lend, and Feast every turn. Run a second pass with `pass=lean`; real play lies between the two runs. That habit alone moved game length from 6.7 to 9.3 rounds and Gluttony from 34% to 17%.
  - The sim's passes are `full`, `lean` (the restrained bot) and `plain` (no abilities); each bot is described at the top of `sim/table_sim.gd`.
  - Trust only effects over about 10 points of win rate, and seat order. Ben caught a Wrath/Greed ordering (4 points apart) that flipped between runs.
- Contrast (since Stage 7e, every captured state on four sizes): `bash tools/audit_all.sh "bright=1 contrast=1" bright <out>`, then `python tools/audit_contrast.py build/<out>`.

## Working
- The concept comes first: interview Ben and get a one-page pitch approved before any game code.
- Commit locally; push only when Ben says (the repo is public). Never commit `project.godot`.
- The UI does all the work: every rule the player meets is shown and explained on screen.
- How work is chosen (reset plan, Ben's card, 2026-12-20): Ben plays each build on his iPhone Duo and iPad and reports back; work comes from his play notes and playtests, not from audits or checklists. Batch his notes into one build; wait for all of them before building. The checklist (`docs/screen-checklist.md`) and the standing requirements (`docs/standing-requirements.md`) are reference, not a gate: in them only lines marked as Ben's own words bind, and checklist section 6 stays the sweep's shot list.
- Art is never drawn larger than its own pixels or cut (Ben's rule; parked during the Duo work by his card, 2026-12-19).
- One naming rule: "you" for the player whose turn it is, Player N / PN, one name per ability.
- A design a session proposed and Ben picked on a card is a draft until he has played it in a build: until then, never quote it as his rule or decision. His own words bind as before.
- Never add or change a text size, font or spacing rule without Ben's card; the card names every standing type rule it would clash with.
- A sweep covers every screen and state in `docs/screen-checklist.md` section 6 on all four phones, every shot looked at in 1:1 crops (never from a contact sheet); a new screen or state joins the audit tool's shot list in the stage that builds it. One real full match before a TestFlight push.
- The menu music rule (Ben, 2026-12-01; the menu has no music yet, only the three sounds): "tempo 80 BPM (one bow stroke per beat; one out-and-back cycle = 1.5 s) or 160; the loop length is a whole number of 1.5 s cycles; the music starts when the bowing starts; when music exists, the bow frame is driven by the music's playback position so they can't drift, including after a skip tap." Switch: `room.set_glow` (off by default; HDR 2D on the room's viewport only).
- Test notes, a small button on the main menu and the pass page opening `docs/what-to-test.md` on a card; the file is bundled by the export's include_filter and is also TestFlight's What to Test text, always set by `ios.yml` from that file (Ben, 2026-11-29; the run has no notes box); the file is plain text in a fixed shape that the card draws (Ben, 2026-12-06; `TableScreen.notes_items`), and every build's notes keep it: line 1 the heading (version, devices), a line ending ":" a section label (group the notes by screen), each note a "- " line, with a short lead phrase and ": " first where it helps ("- Greed: Check that ...", the sentence after it capitalized), any other line a sentence; `TableScreen.test_notes` is the one switch, off for a release
- State and handoff: overall state, decisions and rules in `HANDOFF.md` (untracked, never committed); a code session's stage work in `build/main_screen/handoff_<stage>_WIP.md`.
- Sessions: named `Sinners' Gambit #n – topic`, filed in the sidebar section "Sinners' Gambit"; numbering starts at 11.
- Test devices (Ben, 2026-12-18): an iPhone Duo and a base iPad (the standard 11-inch); no iPhone 15 Pro Max any more.

## Skills
- The rule (Ben, 2026-12-14): use the installed skills consistently, not only built-in judgment. Every Claude Code prompt and every chat review names the installed skills it loads, and each review and handoff says which ran.
- The map:
  - Mechanics, scoring, "it feels wrong": game-design-framework:game-design-framework (the name it is installed under in Claude Code).
  - Pops, motion, turn feedback: design-skills:interaction-design, vectorlab-ux-skills:motion, vectorlab-ux-skills:transitions.
  - Any screen review or sweep: ui-design-review:ui-review, design-skills:design-critique, ui-consistency:verifying.
  - Every shown string: design-skills:ux-writing, design:ux-copy.
  - Comparing with Balatro, Inscryption and others: ui-design-review:ui-compare (UXKIN isn't connected, so say the comparison is from general knowledge).
  - Market and launch: game-trend-skills (evaluating-game-ideas, launching-on-zero-budget).
  - Art: the spritecook skills, in the art session only.

## Gotchas
- Tuned to the current table picture and lettering pieces: the three link gains (1.0, 1.05, 1.07), the title's gain (`Room.TITLE_GAIN`), the off link's dim (`Room.LINK_OFF_DIM`) and the version line's color (`TableScreen.VERSION_INK`) are measured numbers, so a new table picture or a new piece means measuring them again (`tools/room_shots.gd`, then `build/room_tools/menu_contrast.py`, which says NOT MET when a mark is missed).
- `Room.MARKS` are measured on that picture (`build/art_pass/master_check.py`), so a new Master picture means measuring them again.
- Every phone draws the frame due now, never two frames mixed (Stage 11a: the blend tier on newer phones read as a double image, Ben after 0.35.0: "The sin animations are still blurry during movement"; 1:1 crops at the iPhone 15 Pro Max's pixels in `build/main_screen/stage11a/tier_crops/`); `SinLive.blend_for` now sets only Wrath's puppet's tier (posed every frame on newer phones, in steps of 1/8 s on A10 and older); idle frame 0 while still, headless or with Reduce Motion.
- Lust is back on her previous design since Stage 11a (Ben, 2026-12-10: "I'd like to go back to her previous design"; card "Old still, animate if frames exist (Rec.)"): her old still is `lust_window.png` again and her old frames (24 idle, 27 gesture, from `9e32f42`'s `lust_live/`) are in `live/lust/`; the 0.33.0 design is in git at `1e6ef06`, so `tools/live_frames_copy.py` must not be run for Lust.
- The table's felt has one inset from the rim's inner edge, 8 on a roomy table and 4 on a tight one, and the header's gaps are set between the letters' ink (`INSET_PT`, `NAME_INK_TOP`, `SCORE_INK`, `LINE_INK_TOP`: measured numbers, so a new font or size means measuring again with `tools/header_shots.gd` and `header_boxes.py`); dice at 4 players are 59 on the iPhone and 55 on the SE.

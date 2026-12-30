# Working on Sinners' Gambit

A dice game for 2 to 4 players on one phone, with the Seven Sins in stained glass, made in Godot for iOS.

Start by reading HANDOFF.md (untracked, never committed): build state, open work and Ben's decisions since the 2026-12-20 reset.
Sessions: named `Sinners' Gambit #n – topic`, filed in the sidebar section "Sinners' Gambit"; numbering goes on from the highest number in that section.
Ben's test devices: an iPhone Duo and a base iPad (the standard 11-inch).

Nothing written before the 2026-12-20 reset binds. Old rules, card answers and audits are in docs/archive/ (not in git) and docs/HISTORY.md: read them for facts when a step needs one, never as rules. Anything not in this file, HANDOFF.md or Ben's global rules gets asked on a card.

## Questions

- Ask Ben every question as question cards (clear and concise, one recommendation marked); never guess what he means.

## Way of working (Ben, 2026-12-30: "Let's do it"; card "Sinners' Gambit only (Recommended)")

This wins over the global "Plan first and get Ben's OK. Small steps, then stop for Ben to play." in this game only.

- One yes per feature: once Ben has approved a look in clips, a single card covers building it and committing it locally, if every test passes and the review says ready. Stop midway only if something clashes with a decision of his or can't be built as shown.
- Judge on his phone, not in clips: clips still go to him for a brand new look. Finished work goes into a TestFlight build every few features (each build still needs his word).
- No plan stop for work he has already seen: still write the plan and have it checked, but ask him only the questions that are his.
- The full tests and the independent review stay.

## The game in code

- Rules: docs/step1-rules.md describes how the game plays now. Code: `game/` (no UI; `rules.gd` over `state.gd`, every number in `config.gd`, the Sin cards' words in `sins.gd`), tested by `tests/game_test.gd`.
- Screens: `ui/main.tscn` -> `ui/main.gd` -> `ui/table_screen.gd` (about 750 KB; read the part you need with offsets).
- Layout: docs/layout-v2.md describes the current layout; `tests/table_core_test.gd` reads its frames.
- Godot 4.7.2 stable, GDScript, 2D, Mobile renderer, portrait 1080x1920.

## Commits and repo

- Public repo bbrook28/SinnersGambit. Commit locally; push only when Ben says.
- Never commit `project.godot`.

## Builds

- `.github/workflows/ios.yml` builds for TestFlight. It reads `VERSION` from `ui/version.gd` (minor for each build Ben plays, patch for fixes), runs `tests/load_check.gd` and `tests/run_all.sh` before the export, and sets TestFlight's What to Test text from docs/what-to-test.md (also bundled in the game).
- Before a build, check every request Ben has made since the last one is done; batch them into one build.

## Checks before pushing

- Tests: `bash tests/run_all.sh` (Godot path at the top of the file; `JOBS=<n>` files at a time). Ben's global rule: don't run suites with expected failures unless he OK'd it.
- Sim: `godot --headless --path . --script res://sim/table_sim.gd -- [options]` (options at the top of the file) -> `build/sim_step1/`. Trust only effects over about 10 points of win rate.

## Skills

- Godot code and GDScript errors: godot:godot-gdscript.
- Mechanics, scoring, "it feels wrong": game-design-framework:game-design-framework.
- Menus, HUD, layout: godot:godot-ui-control with disciplines:game-ui-ux.
- Pops, motion, juice: disciplines:game-feel.
- CPU players: disciplines:game-ai.
- iOS builds: godot:godot-export.
- Anything Ben publishes: human-writing.

## Gotchas (facts, not rules)

- A headless Godot import rewrites tracked `.import` files; leave them out of commits.

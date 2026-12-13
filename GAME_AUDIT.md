# Sinners' Gambit: game audit, 2026-12-12

Branch `feat/layout-v2`, audited at `29a856f`. Part A: review and report only; no game code changed.
Evidence: `build/audit_2026-12-12/` (not in git). Hand-over: `build/main_screen/handoff_audit.md`.

How to read the marks:
- **Fact**: checked this session in the code, a log, a test run or a render. The source is named.
- **Judgment**: my reading of facts. Ben may weigh it differently.
- **Hypothesis**: not checked; says what would settle it.
- Severity: **Critical** (blocks the release or the main mode), **High** (hurts reviews or retention), **Medium**, **Low**.

Limits that apply to the whole report: I cannot play on a phone or feel pacing. The only player evidence is Ben's
recorded feedback in `MAIN_SCREEN_STAGES.md` and four match logs (`build/main_screen/playtest_logs/`), all played by Ben
and people at his table, all pass-and-play. No one has played the main mode (solo against CPUs), because it is not built.

---

## 1. Executive summary

**State.** The pass-and-play game for 2 to 4 people is complete, playable end to end, heavily tested (2,395 checks
passed in a fresh clone this session, section 8) and dressed to a high standard: painted stained-glass Sins, living portraits, the Master as a Purgatory
antagonist, a painted UI kit, a roll reveal, a practice match and tips. What Ben now wants to ship (solo against three
CPUs, free with ads or IAP, iOS in about 3 months) is mostly not built: no CPUs, no sound on the turn screen and no music
anywhere, no reason to play a second match, no monetization, and an estimated download far above typical sizes.

**Top findings** (details and sources in sections 3 and 5):

| # | Finding | Mark | Severity |
|---|---|---|---|
| 1 | The main mode does not exist yet. CPUs are scoped at 5 to 6 sessions plus a build, through the 11.5k-line turn screen. | Fact | Critical |
| 2 | Two of the fun brief's five moments do not survive solo play. "Push-your-luck with an audience": the roll is one roll with no choice, and against CPUs there is no audience. "Promises made and broken": deals are talk only, and CPUs do not talk. | Fact (rules) / Judgment (effect) | Critical, unproven |
| 3 | Few decisions a turn. In the sim the dice supply is empty by round 2.4 in 98% of matches, so buying is a choice for about 2 turns of 9.5; abilities are used 0.54 times a player a round in the first third of a match (round 1 locked included) and 0.79 in the last, out-of-turn Sparks and passives counted, and several are close to automatic (Glance about 8 uses in a match with Envy, Jealous Grasp 0.00). A typical late turn is Roll, watch, maybe one tap, End turn. | Fact (sim) / Judgment | High |
| 4 | Silence. The turn screen's sounds are off (`SOUND_ON := false`), the menu's three sounds are placeholders, and there is no music. Ben's "Not enough punch" is partly a sound problem. | Fact | Critical for release |
| 5 | No retention loop: no progression, unlocks, stats, goals or daily reason to return. A free game with ads earns from sessions, so this is where the money is. | Fact (code) / Judgment | Critical for the business goal |
| 6 | Size. The resources that ship are about 330 MB as imported, 240 MB of it the living portraits stored lossless. | Fact (import files) / Hypothesis (final IPA) | High |
| 7 | The strongest thing the game has is its presentation and the Master. He appears only in Purgatory and at 1000; in a solo game he is the natural opponent and host. | Judgment | High (opportunity) |

**Viral verdict:** unlikely, low to medium confidence (section 9). The look is a real hook for screenshots and short
clips; the blockers are a solo-first game with no sharing moment, no sound, and a core loop whose best moments (betrayal,
an audience) belong to the pass-and-play mode. "Solid indie release" is reachable; it depends on findings 2, 3 and 5
more than on any polish.

**The one gate that matters most:** after the CPUs are built, put the solo mode in front of 3 to 5 people who have never
played and watch whether they start a second match unprompted. Everything about retention and monetization waits on that
answer. Section 6 orders the work around it.

---

## 2. Project status

### What works (fact, with evidence)

| Area | Evidence |
|---|---|
| Rules: 7 Sins, 14 abilities, Purgatory, final round, draw | `game/rules.gd` (1,069 lines), `tests/game_test.gd`; full suite result in section 8 |
| Pass-and-play at 2, 3, 4 players | the sweep `build/audit_2026-12-12/sweep/` (every state, iPhone and iPhone Max) |
| Save and resume | `ui/match_save.gd`, `tests/save_test.gd` (passed this session) |
| Practice match (7 lessons) and tips | `ui/practice.gd`, `tests/practice_test.gd` (passed); `build/audit_2026-12-12/practice/` |
| Moments: awakening, hit, crossing 1000, final-round opener, free attacks, escape, Purgatory with the Master | `ui/moments.gd`, `tests/table_moments_test.gd`; frames in `build/audit_2026-12-12/moments/` |
| Roll reveal (12b), approved by Ben | `handoff_stage_12b.md`, `stage12b/timing_table.md` |
| Balance at 4 seats | 12a: all 35 quartets within 5 points of fair (median 2.3), seats within 3 |
| iOS pipeline | `.github/workflows/ios.yml`; 0.36.0 build 169 on TestFlight |

### Incomplete, broken or uncertain

| Item | State | Mark |
|---|---|---|
| CPU players | Not built. Scope: `handoff_stage_12a.md` section 8 | Fact |
| Sound | Turn-screen sounds off; menu sounds and Master sounds are dice poker placeholders; no music | Fact (`ui/table_screen.gd:277`, standing-requirements release list) |
| Boot splash / launch screen | Still the old splash, not the menu | Fact (`project.godot` boot_splash, release list) |
| Test notes | On (`static var test_notes := true`, `ui/table_screen.gd:295`) | Fact |
| On-device performance | No phone numbers recorded since the readout shipped in 0.34.1; Ben reported "harsh slowdown and short loads" and blurry portraits on 0.34.0 and 0.35.0; 11a changed the portrait tier. Nothing since says whether either is gone. | Fact (no record) / Unknown |
| Gold leaf shader on device | Never checked on a phone (release list) | Fact |
| Two engine messages | "Parameter t is null" (headless only, traced not fixed) and "Lambda capture freed" (practice clips, not traced); POLISH.md | Fact |
| 0.36.0's last commit | The full suite had not run on `29a856f` before this audit; result in section 8 | Fact |
| iPad / Duo | Parked; iPhone only (`targeted_device_family=0`) | Fact |
| Android | CLAUDE.md still says "Targets Android and iOS"; nothing Android is built or tested | Fact |

---

## 3. Review

### 3.1 Gameplay

The core loop as built: roll all your dice once (4, 5, 6 score 40, 50, 60); at 70% low dice you fall into Purgatory;
then one ability, at most one die bought, End turn. First to 1000, end of the round decides. About 9.5 rounds at 4 seats.

| Topic | Finding | Mark | Severity | Next step |
|---|---|---|---|---|
| Core loop | Readable in one turn: roll, see the number, act, pass. The practice teaches it in an estimated 2 to 4 minutes (not timed with a learner). | Judgment | (strength) | Keep |
| Agency | The roll itself has no decision (no reroll, no hold, no stop). Decisions are: Hubris or Glance before the roll, Whisper after, one ability, a buy. In the 4-seat sim (`build/sim_step1/s12a_4p_full_s1_1.txt` line 4-5) the supply is empty in 98% of matches by round 2.4, and abilities are used 0.54 times a player a round in the first third (round 1, when they are locked, included) and 0.79 in the last third, counting Spark on others' turns and the passives. So late in a match some turns have no ability and no buy left: Roll and End turn. The sim does not give that share (perhaps about 1 in 5, UNVERIFIED). These are the bots' choices, not people's. | Fact (sim) / Judgment | High | Decide whether the solo game needs one more decision a turn (section 6, Q for Ben). Test with the CPU build before changing rules. |
| Push-your-luck | The brief's moment 1 lives only in Hubris (Pride only) and in buying dice (more dice, more risk of a 70% fall). For 6 of 7 Sins there is no "push or stop" choice. | Fact (rules) / Judgment | High | A design question for Ben, not a fix. One candidate to sim: a voluntary second roll of the low dice with Purgatory as the stake. Only after solo play shows the need. |
| Dominant or dead abilities | Sim, 4 seats, full bot, per match averaged over all 35 lineups (each Sin sits in 20): Glance 4.71 (about 8.2 in a match with Envy), Jealous Grasp 0.00, Feast 0.44 (about 0.77 with Gluttony, against Bite's 6.0: Bite takes Gluttony's turn), Superiority 0.94. An ability used every turn is a tap, not a choice; one never used is dead text on a card. In Ben's 0.36.0 log Glance was used on 5 of Envy's 9 turns, and on every turn it could be from round 4 except the one Grasp was used. | Fact (sim, log) / Judgment | Medium | Note for "tune from play"; no rule change proposed |
| Social moments in solo | Brief moment 2 (deals, promises) is talk only and has no form against CPUs. Moment 5 (messing with others) survives. The 12a risk "pile-on" (CPUs weigh the leader at 1.0, others at 0.4: `sim/table_sim.gd:1137`) points three CPUs at a leading human. | Fact / Judgment | High | Watch for it in the first CPU build; count hits per seat per round in the sim |
| Pacing | Ben: "Too much at once", "Too slow in places", "Not enough punch". 12b fixed the roll; the timing table marks Purgatory (about 2.1 s with nothing new), the awakening, crossing 1000 and the escape as dragging. 12c is planned for these. | Fact | Medium | 12c as planned |
| Match length (solo) | A lone human watches about 28 CPU turns a match (12a). At the practice's pace (about 1.5 s a plain turn) that is about 42 s if every CPU turn were plain; 12a estimates 1.5 to 2 minutes with ability moments at 3 to 4 s (untimed). Human turn length is unmeasured. | Fact (estimate in 12a) / Hypothesis | High | 12a's "times in the log" is already decided; read them from the first CPU playtest |
| Difficulty | One bot, no levels, no personality. A good player against three equal greedy bots: win rate unknown. | Fact / Hypothesis | Medium | After CPUs: measure a human's win rate over the first 10 matches |
| Comeback | Free attacks within 150 of the leader exist; still, in the sim the leader after round 4 wins 48% of matches (fair 25%) and the winner leads second by about 155. | Fact (sim) | Low | Judge in play |
| Replayability | 7 Sins, 35 quartets. No other variety: no modifiers, no events, no unlocks, the same table every match. | Fact | High | See 3.5 and the backlog |
| Progression | None across matches. | Fact | Critical (business) | Backlog C4 |
| Novelty | Seven Deadly Sins as asymmetric powers on a shared dice race, with a Danse Macabre Master, is a distinct combination. Dice scoring itself (4-6 score) is plain. | Judgment | (strength) | Lean on the Sins and the Master in store art |
| Friction | Ability use is arm, then target card, then Pick: 3 taps for a Bite. Fine for humans; for CPUs it must be played out so the human sees it. | Fact | Low | CPU part 2 |

### 3.2 Art and presentation

Strengths (judgment): the Sins' windows, the Master, the menu room and the painted kit read as one gothic set and meet
the bar in the standing requirements far better than most free dice games. The living portraits and the Master's
Purgatory rise are memorable.

| Finding | Mark | Severity | Next step |
|---|---|---|---|
| No audio on the turn screen, no music anywhere. Requirements 37 to 39 ("No silent screens", "Every action has a sound and a haptic") are unmet. | Fact | Critical | Ben buys or commissions a set (dice, coins, the Master's laugh, a loop); integration about 1 to 2 sessions |
| The boot splash and iOS launch screen show the old splash picture | Fact | Medium | Release list; under 1 session |
| The felt is large and mostly empty, the dice small (49 pt at 4 seats) and bottom-left. Requirement 17 "Dice front and center" is not met as written. Limit: the dice are capped by the felt's width at five across inside the 32 pt margins (Stage 11d2b), so they cannot grow without changing that rule; with 3 dice they could be larger, but "nothing moves between states" fixes the size. | Fact (render b02) / Judgment | Medium | A design call (dice size by count, or a centered row); not a fix |
| In Purgatory the low dice turn into the Master's gold carved dice, which look richer than the normal ivory dice (render b20). The bad outcome wears the best-looking dice. | Judgment | Low | Ask Ben whether that inversion is intended |
| Lust's art is suggestive (render b09). With "simulated gambling" questions in Apple's age-rating form this may raise the rating. | Hypothesis | Low | Answer the age-rating questions early (backlog C7) |
| Mixed plate styles on one row: a red pill (Purgatory), a pewter pill with crown (leader), plain text (others) (render b20) | Fact | Low | Intended states; leave |

### 3.3 UI and UX

| Topic | Finding | Mark | Severity | Next step |
|---|---|---|---|---|
| Onboarding | Practice match (7 lessons), "New here?" on first Play, tips once per phone. Good coverage. No one new has played it. | Fact / Unknown | Medium | First outside playtest |
| Information hierarchy | After the cleaner-board work the felt shows the number, total pill, POT and dice; rivals show portrait, name, score and last dice. Ability tokens show only name and cost; what an ability does is one tap away (Sin card, target card). Matches Ben's 10c choice. | Fact | (strength) | Keep |
| Ability text | The Sin card is a wall of text in a narrow column with half the screen empty below (render b04). | Fact / Judgment | Low | 11c rewrote the words; leave unless playtesters skip it |
| Turn state | "Your turn" (pink, left) plus the lit window. In solo there is one human, so the pass page goes away for CPU turns (12a scope). | Fact | Medium | CPU part 2 must show clearly whose turn it is and what a CPU did |
| Feedback | Hit moment, gold flash on gains, the reveal, haptics. No sound. | Fact | Critical (sound) | Backlog C3 |
| Navigation | Menu on the table; Restart, Back to Sin selection, Main menu, How to play, Reduce motion, Show tips again. Confirm before destructive steps. | Fact | (strength) | Keep |
| Setup | Will change for 4 seats with CPUs. Today the chosen player count is marked only by a lighter rim (render a10). | Fact / Judgment | Low | Part of CPU part 5 |
| Accessibility | Reduce motion (own switch and the system's), text never under 13 pt, sentences 16 pt, contrast measured per stage, seat colors also labeled P1 to P4. Not checked: VoiceOver (Godot's screen-reader support on iOS is UNVERIFIED), Dynamic Type (not supported by the fixed layout). | Fact / UNVERIFIED | Low | Optional for 1.0 |
| Error recovery | Save and resume after a kill; old saves dropped with a logged error. A practice left mid-way is dropped after a version change (POLISH). | Fact | Low | Leave |
| Cognitive load | Round 1 locked to roll and buy, awakening in round 2, then 2 abilities per Sin plus 3 rivals' abilities to track. Against CPUs the human must read three rivals' Sins without being able to ask them. | Judgment | Medium | A CPU's move must name its ability and effect in the hint/log line (it does for humans today) |

### 3.4 Pacing, from the evidence available

I cannot feel pacing. From `stage12b/timing_table.md` (code values) and Ben's cards: the roll is fixed and approved; the
long holds are Purgatory (about 4.3 s, 2.1 s with nothing new), the awakening (2.4 s to its card), crossing 1000 (2.2 s)
and the escape (about 1.8 s). In a solo match the Purgatory moment happens about 6 times (sim: 6.1 falls a match at 4
seats), most of them to CPUs. Ben decided a tap will skip every moment (12b card); today only the roll's reveal skips, the rest comes in 12c. For CPU turns, 12c should also decide how long a
CPU's moments run when the human is only watching (shorter, or the same).

### 3.5 Solo against CPUs: what it needs to be fun on its own

| Need | Today | Gap |
|---|---|---|
| CPU turns that read | The practice's rivals play through the screen's own handlers at about 1.5 s a plain turn (`ui/practice.gd`); 12a plans the same for CPUs | A CPU's attack on the human needs to be shown big and directed, since the human did not choose it |
| CPU turns that feel quick | A tap speeds a rival; a tap skips the roll's reveal (12b) and, after 12c, every moment | 28 watched turns a match; total watching time unmeasured |
| A fair, readable opponent | One greedy bot (`_value`, `sim/table_sim.gd:1134`), 4 seats fair within 5 points | No difficulty, no personality; the pile-on on a leading human (above) |
| Progression across matches | None | Critical for a free game |
| Reasons to come back | None (no stats, records, unlocks, daily match, goals) | Critical for a free game |

Risks in the CPU scope (12a section 8), beyond those 12a lists: the CPU's Wrath Spark beat (2 s, decided) adds 2 s to
every CPU roll with a 5 or 6 while a human holds Wrath; the bot lives in the sim with 46 global variables
(`sim/table_sim.gd`), so lifting it into `game/cpu.gd` byte for byte is the step most likely to slip.

### 3.6 Free with ads or IAP

Assumptions (no market data used): an ad-supported game earns per session, so retention drives revenue; IAP in a game
this size most often means "remove ads" and cosmetics.

| What could carry it without harming the game | Why it fits | Harm to avoid |
|---|---|---|
| A one-time "remove ads" purchase | Simple, honest | None |
| A rewarded ad offered at the win or loss screen (for example a cosmetic or a stat reveal), never mid-match | The match is short and the break is natural | An interstitial between turns would break the table's mood |
| Cosmetics: dice faces, table felts, the Master's look | The art is the game's strength; the slots are already swappable (requirement 15) | Paid power (Sins with better numbers) would break the balance work |
| New Sins or Tier 3 abilities as paid content | Content the game lacks | Needs balance work per Sin; later |

What it means for the backlog: C4 (a reason to come back) comes first; ads alone on a game with no return loop earn
little. The ad and IAP plugins for Godot 4.7 on iOS are UNVERIFIED (to check before committing to a plan). Ads also add
App Tracking Transparency, consent (GDPR), SKAdNetwork IDs and new App Privacy labels; IAP needs StoreKit and a Restore
purchases button.

### 3.7 Release readiness for iOS

| Item | State | Mark | Next step |
|---|---|---|---|
| Placeholder sounds | Menu and Master sounds are dice poker's; turn screen off | Fact | C3 |
| Boot splash and launch screen | Old picture (`project.godot` boot_splash, `assets/icons/splash.png`) | Fact | Make it match the menu |
| Test notes | On (`ui/table_screen.gd:295`) | Fact | Off for the release build |
| Privacy | No network, no data collected today, so "Data Not Collected" is likely; a privacy policy URL is still required by App Store Connect | Fact (no network code found) / required URL from Apple's rules (not re-checked this session) | Write the policy page; redo the labels if ads come |
| Privacy manifest | No privacy keys set in the iOS preset; whether Godot 4.7's default manifest covers the engine's APIs is UNVERIFIED | UNVERIFIED | Check the exported Xcode project for `PrivacyInfo.xcprivacy` |
| Age rating | Dice scoring with a gambling theme ("Gambit", "the Master's tithe" history) and Lust's suggestive art may affect the questionnaire | Hypothesis | Answer it early |
| App size | About 330 MB of resources as imported (section 8) | Fact (resources) / Hypothesis (IPA) | C6 and section 7.2 |
| Engine errors | "Parameter t is null": headless only, not seen in windowed captures; "Lambda capture freed": practice clips, game continues; Godot's headless import crash 139 handled by a retry (STOPGAP in `tests/run_all.sh`) | Fact | Leave; watch TestFlight crash reports |
| Crash reporting | None of its own; TestFlight and App Store crash logs only | Fact | Enough for 1.0 |
| iPad | iPhone only (`targeted_device_family=0`); iPhone apps also run on iPad in compatibility mode, where review may open it | Fact / Hypothesis | Check one match on an iPad before submitting |
| Android | Not built or tested; CLAUDE.md still says it targets Android | Fact | Drop the line (question for Ben) |
| Version in the preset | `short_version="0.6.0"` in `export_presets.cfg`, rewritten by the workflow from `ui/version.gd` | Fact | None |

---

## 4. Comparisons

General principles only. Nothing here suggests copying characters, art, text or branding.

| Game | What it does well | Where this game stands | Where this game should differ |
|---|---|---|---|
| Balatro | Every hand is a decision; scoring is shown step by step, each step with its own pop and number; the run escalates (bigger numbers, new jokers) | 12b brought the step-by-step reveal to the roll. The decision per roll and the escalation are missing: round 9 plays like round 3 apart from the final round | Stay a short race between rivals, not a solo score chase. Escalation can come from the table (the Master's interventions, late-game free attacks), not from a shop |
| Inscryption | An antagonist at the table who reacts, taunts and bends the rules; a mood set by voice and sound | The Master is the same kind of figure, with a laugh in Purgatory and gold eyes at 1000 | In solo the Master could be the host who opens matches, reacts to big rolls and falls, and names the winner. Keep him rare enough to stay special |
| Marvel Snap | Short matches (a few minutes), the totals always visible, the result of a play previewed before committing | Totals always visible; the target card previews "Take 30" before Pick (render c02) | Match length is the open question: about 9.5 turns of your own plus 28 watched |
| Hearthstone | Long-press for card text; an arrow shows what targets what; the opponent's play is shown big before it resolves | Long-press is the Sin card; there is no arrow from attacker to target | A CPU's attack should be shown big and directed (attacker's window to target's), since the human did not choose it |
| Slay the Spire, Monster Train | Intent icons say what each enemy will do next turn; tooltips on every keyword | Rivals' last dice show what Spark, Whisper and Glance can act on; there is no "what this CPU is likely to do" | A small intent mark on a CPU window (for example Strike ready, Feast ready) would make three CPUs readable; optional, test first |
| Dicey Dungeons | Few, large dice; each die is placed by the player; outcomes animate into slots | Dice are small on a large felt; none are placed | Dice should read as the hero of the screen; size and position are a design call (3.2) |

---

## 5. Backlog

Sizes are rough, in sessions the size of a recent stage. POLISH.md items are referenced, not repeated.

### Critical before release

| ID | Issue | Why it matters | Next step | Size |
|---|---|---|---|---|
| C1 | CPU players (4 seats always) | The main mode | 12a scope, parts 1 to 7 | 5 to 6 + build |
| C2 | Solo fun is unproven (findings 2, 3) | If solo is flat, polish and monetization do not rescue it | After C1: 3 to 5 new players on TestFlight, watch for a second match started unprompted; Ben's cards on what to change | 1 (prep and read-out) + Ben's playtests |
| C3 | Audio: sounds and music | Silent game; "punch"; requirements 37 to 39 | Ben buys or commissions; integrate; the menu music rule in CLAUDE.md | 1 to 2 + asset time (unknown) |
| C4 | A reason to come back | Free with ads earns per session | Design first (Ben's call): stats and records, Sin mastery, unlockable cosmetics, daily seeded match; one or two, not all | design 1, build 2 to 4 |
| C5 | Monetization | Business goal | Decide ads, IAP or both (section 7 of the plan); then plugin, consent, StoreKit | design 1, build 2 to 3, UNKNOWN plugin risk |
| C6 | Download size | See 3.2 and section 7 | Re-import the living frames compressed (VRAM or lossy WebP), measure the IPA on TestFlight before and after | 1 |
| C7 | Store and policy items | Required to submit | Test notes off; privacy policy URL; age-rating answers; App Privacy labels (they change with ads); screenshots; splash | 1 to 2 |
| C8 | On-device performance numbers | Ben saw slowdown and blur on 0.34 to 0.35; no numbers since | Ben reads the readout on his phone during the first CPU build | 0 sessions, Ben's time |

### High priority

| ID | Issue | Next step | Size |
|---|---|---|---|
| H1 | 12c: pacing of the other moments, tap to skip each | As planned (MAIN_SCREEN_STAGES.md end) | 1 to 2 |
| H2 | CPU moves must read: attacker to target, the ability named | Part of C1 part 2; a mockup first | in C1 |
| H3 | Pile-on of three CPUs on a leading human | Sim count of hits per seat per round; judge in play | 0.5 |
| H4 | Dead code and size cleanup (section 7) | Part B | 1 |
| H5 | The Master as solo host | Design with Ben; storyboard first | 1 design, 1 to 2 build |
| H6 | Match log Totals credit Charm only with its cost, not what the borrowed die scored | POLISH.md (0.36.0 play) | under 1 |

### Later

| ID | Issue | Next step |
|---|---|---|
| L1 | Difficulty levels or CPU personalities | After C2 shows whether the bots are too easy or too hard |
| L2 | One more decision per turn (push-your-luck) | Only if C2 says turns feel empty; sim first |
| L3 | Tier 3 abilities, new Sins as content | After launch, as updates |
| L4 | iPad, Duo | Parked by Ben |
| L5 | Android | Ben: iOS only for now; drop the line from CLAUDE.md (question) |
| L6 | The two engine messages | POLISH.md; no player effect seen |
| L7 | VoiceOver | UNVERIFIED support in Godot on iOS |

---

## 6. What this changes in the plan

Three months is about 13 weeks. At the recent rate (several stages a day on some days) the session count below fits;
Ben's playtest time and asset buying are the slower parts, and they are unknown.

Recommended order:

1. **Part B** (dead code, size): 1 session. Before the CPU work, because CPU parts 2 to 4 go through `ui/table_screen.gd`
   and a smaller file is safer to change.
2. **12c** (pacing of the other moments, tap to skip): 1 to 2 sessions. Before CPU part 2, because a CPU turn's length is
   mostly its moments.
3. **CPU parts 1 to 7**: 5 to 6 sessions, then a TestFlight build. Add to part 7: a sim count of hits per seat per round
   (pile-on), and the move times in the log (already decided).
4. **The gate (C2)**: Ben and 3 to 5 people who have never played try solo. Questions: do they start a second match; how
   long is a match; do CPU turns read; does a turn feel like it has a choice.
5. Depending on 4: **audio** (C3) can run in parallel from now, since it is assets; **retention** (C4) and
   **monetization** (C5) are designed after the gate, built after.
6. **Release shell** (C6, C7): size, Test notes off, splash, privacy, store pages, last 2 to 3 weeks.

What 12c should add, given solo play: CPU moments are watched, not played; decide whether a CPU's Purgatory and hit
moments run at full length.

Risks to the 3-month target: the CPU work is the largest single piece and touches the most fragile file; the
monetization plugins for Godot 4.7 on iOS are UNVERIFIED; audio depends on buying assets.

---

## 7. Dead code and optimization candidates

Found by a separate search this session (full report with the searches and the lists of files:
`build/audit_2026-12-12/deadcode.md`). Method: every func, const, var, signal and class in `ui/` and `game/` counted
against word matches in ui/, game/, tests/, tools/, sim/, dice/, assets/, project.godot and export_presets.cfg, string
literals kept (so calls, connects, gets and tweens by name count as uses); each candidate then re-checked by grep over the
whole repository. Limit: a name that matches another use elsewhere could still hide dead code; local variables were not
checked. Part B measures the results against section 8's baseline.

### 7.1 Candidates (no caller anywhere, tests and tools included)

| File:lines | What | Gain | Risk |
|---|---|---|---|
| `ui/table_screen.gd:1060-1062` | `only_other` | 3 lines | Low |
| `ui/table_screen.gd:3478-3490` | `_card_label` and its only caller `_label` | 11 lines | Low |
| `ui/table_screen.gd:3493-3499` | `_row` (the sim and dice poker have their own) | 7 lines | Low |
| `ui/table_screen.gd:11295-11299` | `carved_tex` (the `_Carved.tex` it wraps stays) | 5 lines | Low |
| `ui/table_screen.gd:403-404` | `menu_btn`, `menu_log_btn`: written, never read | 2 lines + 3 writes | Low |
| `ui/table_screen.gd:2999, 3008-3009` | `_die`'s `lit` parameter and its Entangling Allure branch; every call passes nothing or -1 | 3 lines | Low |
| `ui/table_screen.gd:1227` | the `"ability"` entry in `perf_where`, which does nothing | 1 line | Low |
| `ui/practice.gd:43, 70` | `DIM_COL`; `card_for` written, never read | 2 lines + 2 writes | Low |

About 37 lines in all. No runtime gain; they are for clarity before the CPU work. Stale comments that name removed
features: `ui/kit.gd:54`, `ui/table_screen.gd:3009, 4590, 7554`.

### 7.2 Shipped assets nothing references (the real gain)

The iOS export ships every resource not in the exclude_filter (`export_presets.cfg:42`). These are not referenced by any
script, scene or built path (the search read every place a path is built, for example `"%s_window.png" % sin`):

| Group | Files | Imported size |
|---|---|---|
| `runtime/sins/<sin>_layers/` (7 folders; Wrath's puppet uses `live/wrath/`) | | about 32 MB source |
| `<sin>_portrait.png` x7 and 4 `*_window_prev*.png` | 11 | about 17 MB source |
| Old seals, runtime root pictures (bg, leather, page), runtime/table, marginalia, sigils, 24 old ui pieces, 2 fonts, `cinzel_bold.tres`, `icons/splash_bg.png`, `ui/picker/take_frame.png` | rest | |
| **All unreferenced** | **131** | **about 52 MB imported (71.7 MB source)** |
| Used only by dice poker (`master_fiddle_idle_8f.png`, table/, seals, NoDigits fonts, 4 sounds) | 38 | about 7.7 MB imported |

Recommendation: exclude them in `export_presets.cfg` (both presets), not delete: CLAUDE.md keeps `assets/art/`, and two
tools read them (`tools/kit_pieces.py` reads `take_frame.png`; `tools/live_frames_copy.py` writes the `_prev` files).
Gain: about 52 MB (330 MB to about 278 MB); about 60 MB if the 38 dice-poker-only files are excluded too (7.3). Risk: low, if part B checks the export's file list
and the load check after the change.

### 7.3 Recommendations (each a design call, not a candidate)

| Item | Gain | Cost / risk |
|---|---|---|
| Dice poker: dice/ 445 lines, `ui/dice_screen.gd` 1,805, `ui/dice_tutorial.gd` 115, sims 914, tests 327 + part of `ui_test.gd`. Nothing shipped loads it, but the scripts ship. Keep in the repo (CLAUDE.md); add dice/ and `ui/dice_*` to the exclude_filter | small size; tidier export | None to the game; its tests still run from the checkout |
| Compress the living portraits: 240.5 MB of the 330 MB is `live/` frames, 640 x 820 RGBA, imported lossless with mipmaps (`compress/mode=0`) | likely the largest cut in download size and texture memory | Changes how the glass looks; needs Ben's eye at 1:1 on the phone |
| The Master's bow sheet: 3840 x 2560, lossless, no mipmaps, loaded on the main thread (`ui/room.gd:62`, `760`): about 39 MB of texture memory while a room exists | memory | Same look question |
| Config keys that do nothing at their defaults (`hubris_win_pct`, `hubris_fail_loss`, `hubris_bar`, `hubris_min`, `glance_rest`; only the sim and tests change them) | clarity | The sim's option rows use them |
| Test hooks in shipped code (`_on_die`, `shape_counts`, room `shake` and others, about 30 vars) | none | Keep: the suite drives them |

### 7.4 Optimization hypotheses (need measuring on the phone)

1. `_Carved.tex` (`ui/table_screen.gd:11306`) makes 6 loads and mipmaps inside `_draw` at the first fall into Purgatory:
   a possible hitch just as the Master rises.
2. `_process` (`ui/table_screen.gd:10214`) runs the tip check every frame while tips are on.
3. Inner-class preloads (the Master's pictures for `_Held` and Purgatory) load at startup.
4. No low-processor mode (battery): a design call.

### 7.5 Part B: what changed (2026-12-12)

Ben approved items 1 to 4 below. Commits on `feat/layout-v2`, local, not pushed. Hand-over with the full numbers and
the questions for Ben: `build/main_screen/handoff_audit_b.md`. Evidence: `build/audit_2026-12-12/part_b/`.

| Item | Commit | What changed | Why it was safe | Result |
|---|---|---|---|---|
| 1. Dead code | `8522df5` | All 11 items of 7.1 removed, and the stale comments it names (`ui/kit.gd`, `ui/table_screen.gd`). 3 files, 46 lines removed, 12 changed (the comments, `_die`'s signature and its callers' arguments) | Each item's proof was checked again on the current code by a whole-repository grep before removal; none had a caller. None skipped | Load check passed; the suite and every render unchanged (section 8) |
| 2. Export | `7667985` | Both presets' `exclude_filter` leave out the 131 unreferenced files and the 38 used only by dice poker: 169 files, written as 78 entries (whole folders where every file in them is listed, else full paths, never a bare file name). The files stay in `assets/` | The dry export lost exactly those 169 files' entries (331 entries with their imports and converted copies) and nothing else. A clone with the 169 files deleted passed every test except the two dice poker files, which need them (2,190 PASS) | Shipped pack: 1,001 entries and 332.5 MB before, 670 entries and 272.5 MB after (60.0 MB less). By the import sum: 330.0 MB to 270.1 MB |
| 3. Portrait compression test | none (test only) | Nothing committed. Sloth's and Lust's frames were re-imported four ways in a throwaway clone; the main tree's imports were never touched | Lust: import settings only; `tools/live_frames_copy.py` was not run | Table below |
| 4. CLAUDE.md | `f259da2` | The target line is iOS only | One line | |

Item 3, measured in a clone (Sloth: 48 frames, Lust: 51, each 640 x 820 RGBA, mipmaps on in every variant):

| Variant | Sloth imported | Lust imported | Texture memory, Sloth at seat 0 (mean / peak) | Lust at seat 0 | Difference from lossless, whole window (PSNR, rest / gesture) |
|---|---|---|---|---|---|
| Lossless (today, `compress/mode=0`) | 48.9 MB | 51.1 MB | 253.3 / 319.9 MB | 317.7 / 317.7 MB | |
| VRAM, high quality off (writes ETC2 for phones) | 32.1 MB | 34.1 MB | 191.3 / 212.6 MB | 203.8 / 203.8 MB | Sloth 31.9 / 31.7 dB, Lust 33.7 / 33.0 dB |
| VRAM, high quality on (writes ASTC 4x4) | 32.1 MB | 34.1 MB | 190.9 / 212.6 MB | 203.8 / 203.8 MB | Sloth 42.2 / 42.0 dB, Lust 43.0 / 42.6 dB |
| Lossy WebP, quality 0.9 | 12.6 MB | 11.9 MB | 254.8 / 319.9 MB | 320.9 / 326.6 MB | Sloth 35.7 / 35.6 dB, Lust 37.2 / 36.5 dB |

- The VRAM sizes are the phone file only; the import also writes a desktop copy (S3TC or BPTC) of the same size, which
  the iOS export should leave out (UNVERIFIED: only the Web export template is installed, so no iOS export was made).
  Which phone format each setting writes was read from the `.import` files: high quality off writes `.etc2.ctex`, on
  writes `.astc.ctex`.
- Texture memory is the whole turn screen's, from `frame_time.gd` with that Sin at seat 0 (its frames load on its turn).
  Lossy saves no memory: WebP is unpacked to full RGBA on load. VRAM saves about 60 to 115 MB on this PC. The PC holds
  VRAM textures as S3TC or BPTC, the same 8 bits a pixel as ETC2 RGBA and ASTC 4x4, so the phone's figure should be close
  (UNVERIFIED on a phone).
- The crops show the phone formats' own pixels: this PC cannot draw ETC2 or ASTC, so each shown frame's phone file was
  decoded with Godot's own decoder (`Image.decompress`) and drawn through the Sin pick in place of the frame. The window
  is drawn larger than the frame (1048 x 1343 px from 640 x 820), so the drawn level is the full-size one in every
  variant.
- Crops (1:1 at the iPhone Max's 1320 x 2868, four variants side by side): `part_b/portraits/crops/`, 20 sheets (each
  Sin, rest and gesture frames, five regions: face, hand, glass leading, the darkest gradient, the candle or the hair) and
  `psnr.txt`. The gesture render shows gesture_13 (the capture's clock moves one frame while the shot settles; it prints
  gesture_12).
- Projected for all seven Sins (240.5 MB of `live/` today), by the two Sins' ratios: about 160 MB with VRAM, about 59 MB
  lossy. An estimate, not measured. The change for all seven waits for Ben's card.

---

## 8. Verification record

All on this Windows PC, 2026-12-12, at `29a856f` (the working tree adds only Ben's three `.import` edits).

| Check | Command | Outcome | Limits |
|---|---|---|---|
| Full suite, fresh clone | `git clone` of the repo into a scratch folder, then `TEST_TIMEOUT=600 bash tests/run_all.sh` | ALL PASSED, exit 0; 2,395 PASS lines, 0 FAIL, every file 0 failures, the windowed room test included. Log: `build/audit_2026-12-12/logs/run_all_fresh_clone.txt` | First full run on `29a856f`. The Godot `Parameter "t" is null` messages were not counted |
| Suite runtime | `time` around the run above | 11 min 53 s wall clock | Captures ran on the same machine for most of it, so this is an upper bound, not a clean baseline |
| Frame time and memory (PC) | `godot --path . --audio-driver Dummy --script res://tools/frame_time.gd -- rounds=6 tier=blend` and `tier=step` | blend: wall mean 0.611 ms, p95 1.133, worst 55.4; 42 frames over 16.7 ms; texture mean 220.0 MB, peak 265.4; static mean 87.6, peak 101.7. step: wall mean 0.513, p95 0.876, worst 53.9; 42 over 16.7; texture 220.4 / 265.4; static 90.2 / 108.4 | A PC's numbers: compare code against code on this machine, never against a phone budget (the tool says so). The tool logs 6 anchor warnings of its own |
| Shipped resources | Sum of the imported files (`.godot/imported`) of every tracked resource outside the exclude_filter | 330.0 MB; 240.5 MB of it `assets/art/runtime/sins/live/` (242 MB on disk; all figures decimal MB) | Not the IPA: the engine and the iOS packaging are not included, and the real size is in App Store Connect for build 169 (Ben can read it) |
| Every screen, iPhone and iPhone Max | `tools/audit_shots.gd -- device=iphone|iphone_max out=audit_2026-12-12/sweep` | 119 pictures a device (and an index JSON), exit 0 as printed by the capture command, no script errors. `python tools/audit_sums.py build/audit_2026-12-12/sweep`: taps 0, clipping 0, sizes 0, gold 0, sums 0 flags; 1 safe-area flag (the rules sheet's full-screen tap catcher, which draws nothing) and the version line at 13 pt on the iPhone, 14.7 on the Max (as designed) | Stills only, motion off |
| Practice | `tools/practice_shots.gd -- device=iphone|iphone_max out=audit_2026-12-12/practice` | 33 pictures a device, exit 0 | |
| Moments | `tools/moment_shots.gd -- moment=<each> device=iphone` (awaken, hit, cross, final_open, free, escape) | all exit 0 as printed by the capture command; frames in `build/audit_2026-12-12/moments/` | iPhone only, not the Max |
| Engine errors in capture logs | grep of `build/audit_2026-12-12/logs/` | no errors; one ObjectDB leak warning at exit in every run (13 objects; 42 in the escape run) | |
| Dead-code proof | see section 7 | | word-match search, see its limits |
| Fact check | a separate agent that did not write this report checked its references, numbers and proofs | 1 wrong (H6), 11 imprecise; all corrected in this version. Table: `build/audit_2026-12-12/factcheck.md` | |

Not done: play on a phone; feel; any timing of a human turn; the IPA's real size; on-device frame time.

### Part B (2026-12-12): before at `4948760`, after at `f259da2`

Each in a fresh clone of its commit, nothing else running for the suite and the frame times. The after clone is at the
last code commit; the commit that adds this section changes only this file.

| Check | Command | Before | After |
|---|---|---|---|
| Full suite | `TEST_TIMEOUT=600 bash tests/run_all.sh` (the windowed room test included) | ALL PASSED, 2,395 PASS, 0 FAIL, 523 s | ALL PASSED, 2,395 PASS, 0 FAIL, 530 s |
| Frame time, blend | `tools/frame_time.gd -- rounds=6 tier=blend` | wall mean 0.500 ms, p95 0.841, worst 52.6; 42 over 16.7; texture 220.4 / 265.4 MB; static 90.4 / 108.9 | wall mean 0.482, p95 0.805, worst 46.5; 42 over; texture 220.4 / 265.4; static 91.1 / 110.0 |
| Frame time, step | same, `tier=step` | 0.487 / 0.813 / 46.2; 42 over; texture 220.5 / 265.4; static 90.9 / 109.6 | 0.487 / 0.815 / 46.9; 42 over; texture 220.5 / 265.4; static 91.0 / 109.7 |
| Shipped total | dry export `godot --headless --export-pack "Web" <file>.zip` (the Web and iOS filters are the same string) | 1,001 entries, 332.5 MB | 670 entries, 272.5 MB |
| Export contents | compare the two pack listings | | exactly the 169 excluded files' 331 entries gone, nothing added |
| Without the files | clone with the 169 files deleted, every test except `dice_test` and `ui_test` | | ALL PASSED, 2,190 PASS |
| Load check | `godot --headless --path . --script res://tests/load_check.gd` | passed, 69 scripts and scenes | passed, 69 (in the main tree, with the local untracked scratch scripts, it counts 154 and also passed after item 1) |
| Renders, iPhone and iPhone Max | `tools/audit_shots.gd -- device=<d> out=partb` (119 a device) and `tools/practice_shots.gd -- device=<d> out=partb_practice` (33 a device) | all exit 0 | all exit 0; all 304 pictures pixel-identical to before (`scratch/partb/diff_dirs.py`) |

Logs: `build/audit_2026-12-12/part_b/logs/`. Limits: the frame-time and suite differences are within this PC's run-to-run
noise; `ui/table_screen.gd` (about 11,000 lines) was not read in full before its exact-match deletions, which were backed
by whole-repository greps of every caller instead.

---

## 9. Viral potential

**Verdict:** unlikely to go viral; a solid, well-reviewed indie release is reachable. Confidence: low to medium. No
market data was used; this is a judgment from the game as built.

| | Observation (seen) | Hypothesis (needs an outside test) |
|---|---|---|
| Hooks | The Master's Purgatory laugh and rise; the stained-glass Sins that move; "steal points from your friends" in pass-and-play | A 10-second clip of a fall into Purgatory or a last-turn steal works as a short video |
| Blockers | Solo-first: the betrayal and audience moments are pass-and-play; no share button or shareable result; no sound; no meta | Solo play alone does not produce stories people retell |

Cheap experiments:
1. Record three 10 to 15 second clips from the game (a fall, a last-turn win, a Sin's portrait) with placeholder sound
   and post them where Ben already has an audience; count views and comments against his other posts. About 1 session of
   capture with existing tools (`tools/motion_clips.gd`, `tools/moment_shots.gd`).
2. A share card at the win screen (the winner's window, score, "stole 120 from P3"): measure how often testers tap it.
   Only after the gate.
3. Pass-and-play at a party: does anyone ask for the app's name? Ben can run this now with 0.36.0.

Only an outside playtest (CPUs built, a few new players on TestFlight) can settle: whether solo is fun on its own, whether
people come back the next day, and whether anyone shares.

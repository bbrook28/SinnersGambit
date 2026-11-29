# Guidance plan: motion that shows a first-time player what to do

Status: plan only, nothing built (Ben, 2026-11-29, after the second 0.30.0 playtest). A new player was confused in match two, and Ben wants more motion for highlights and for guiding the eye. This page says what is on screen today at each moment and proposes one cue for it. No verdicts on how anything looks: every cue is judged by Ben on a phone, and motion cannot be judged from stills.

Line numbers are of `ui/table_screen.gd` on `feat/layout-v2` at the commit that adds this page. Captures are local files under `build/` (gitignored, not in the repo), taken by `build/v2_capture.gd` before this change set; the name says the state and the size (`_iphone` is 393 x 852).

## What every cue shares

- The game already has one switch for motion: `animate` (`ui/table_screen.gd:269`), off in the tests, the screenshots and headless runs. Every cue below runs only while it is on, and every cue changes only the look: a tap changes the match at once, as now.
- A cue stops for good the moment anything is tapped, and starts again only for the next moment that needs it.
- "Nothing tapped for a few seconds" means 4 s after the screen settled (after the roll reveal, `reveal_until_ms`, and after any die in flight, `ANIM_FLY`). The idle nudge then repeats every 4 s, at most 3 times a moment, so a player reading a card or talking is not nagged for ever.
- One thing moves at a time. When two cues would run together, the earlier one in this page's order wins.
- Reduce Motion: the game does not read the phone's setting yet. The plan is to read it at start and on every resume (if Godot 4.7 exposes it on iOS; else a Reduce motion switch in the Menu) and to give each cue a still form, listed with each cue. Still forms use what is already on screen: thicker outlines, a brighter colour, a word. Nothing loops and nothing moves position.

## The three that must be solved

### a. Using an ability

Today:
- The three tokens above the bottom button are built by `_token` (`ui/table_screen.gd:5451`). A usable one is an outline in LINE2 with its name and cost (state "on"); an unusable one is the same at 45% (`ui/table_screen.gd:5480`); nothing on a token moves. Capture: `build/v2shots/after_roll_iphone.png` (Feast Free, Bite Free, Buy a die 50 points, all three alike).
- The hint line over the tokens says "One ability, then end your turn." only in round 1 (`_hint_now`, `ui/table_screen.gd:4011`); after round 1 it is empty unless something else needs saying.
- Tapping a token arms it: the token turns gold-edged and says Armed (`ui/table_screen.gd:5462-5466`), a Cancel token appears, the hint says what to do (`_armed_hint`), and the rival windows that can be hit get a teal edge and a badge (`_window_marks`, `ui/table_screen.gd:3499`; the edge in `_arch_window`, `ui/table_screen.gd:4911-4914`). These all appear at once, with no motion. Capture: `build/v2shots/target_picking_iphone.png` (Strike Armed, three teal windows with "-50 or a die").
- Hubris and Glance arm the bottom button instead ("Roll with Hubris"), and Feast and Superiority turn their token into Confirm: no motion either. Captures: `build/v2shots/hubris_armed_iphone.png`, `build/v2shots/armed_feast_iphone.png`.

Proposed cue:
- When the turn's tokens first become usable (after the roll lands, or at the start of the turn for Hubris and Glance), each usable token lifts 4 pt and settles back, one after another from left to right, 0.25 s each, 0.1 s apart. Unusable tokens do not move.
- On arming: the armed token's gold edge draws in around it (0.2 s), then the first thing to tap next moves: for a target ability, the teal edges of the windows that can be hit pulse (see c); for Hubris and Glance, the bottom button (see b); for a Confirm, the Confirm token glows once (gold shadow 0 to 8 pt and back, 0.6 s).
- Idle: with nothing armed, the usable tokens repeat the lift, once each, left to right. Armed, the next thing to tap repeats its own cue.
- Reduce Motion: no lift; usable tokens get a 2 pt BONE outline in place of LINE2 for the first turn of each player; the next thing to tap after arming gets its still form (below).

### b. The next move, and when to end the turn

Today:
- The bottom button is always gold, from the start of the turn: "Roll 3 dice", "Score the roll" (Lust), then "End turn" (`_bottom_v2`, `ui/table_screen.gd:5545-5568`; the look in `_primary_v2`, `ui/table_screen.gd:5572`). It looks the same when End turn is one choice among several and when it is the only thing left. Capture: `build/v2shots/after_roll_iphone.png` (End turn gold, three usable tokens over it).
- After the turn's one ability is used, or when no token can be used, the tokens go to 45% with a reason (`ui/table_screen.gd:5480`), but nothing else changes: the screen does not say the turn is done. Capture: `build/v2shots/result_bite_iphone.png` (after Bite: tokens off, End turn as before).
- In Purgatory, End turn is the only button and the hint says why (`_hint_now`, `ui/table_screen.gd:3989-3991`). Capture: `build/v2shots/purgatory_iphone.png`.

Proposed cue:
- Two looks for the bottom button. While anything else on the turn can still be done (a usable token, Buy), it keeps today's gold, still. When it is the only thing left (no usable token and no armed ability), it says "End turn" with a second line, "Nothing else to do", and a light sweeps across it from left to right (a 30% white band, 0.8 s), once when it becomes the only thing left.
- Before the roll, the bottom button is the only thing to press: the same sweep runs once when the turn screen settles.
- Idle: the sweep repeats on the bottom button when it is the only thing left; while tokens can still be used, the idle cue is a's (the tokens), never the bottom button, so End turn does not pull the eye away from a choice.
- Reduce Motion: no sweep; when it is the only thing left the button gets the second line and a 2 pt BONE outline.

### c. Picking a player to attack

Today:
- The windows that can be hit get a 3 pt TARGETABLE (teal) edge with no glow (`_arch_window`, `ui/table_screen.gd:4911-4914`; the state from `_arm_info`, `ui/table_screen.gd:3413`, set in `_seat_v2`, `ui/table_screen.gd:4821`) and a badge under the plate saying what firing does (`_window_marks`, `ui/table_screen.gd:3499`). The ones that cannot be hit are dimmed to 40% with the reason (`ui/table_screen.gd:4922-4923`). Nothing moves; the teal edge looks like the active player's own edge in another colour. Capture: `build/v2shots/target_picking_iphone.png`; at 2 and 3 players `build/v2shots/target_picking_2p.png`, `build/v2shots/target_picking_3p.png`.

Proposed cue:
- On arming, the teal edges of the windows that can be hit pulse: the edge's glow goes from 0 to 10 pt and back, 0.9 s a cycle, all in step, for 3 cycles; then the glow stays at 4 pt. The windows themselves do not move or scale, so a tap lands where the finger expects.
- The badge under each such window fades in after the first pulse (0.2 s), so the eye goes window, then words.
- Idle: 3 more cycles of the pulse.
- Reduce Motion: no pulse; the teal edge is 4 pt with a fixed 4 pt glow, and the hint line names the action ("Tap a teal window").

## The other moments

### Whose turn it is after the pass

Today: the pass page shows the player's Sin art, their name in 40 pt in their seat colour, what happened to them since their last turn, and one gold button, "I'm ..." (`_page_pass`, `ui/table_screen.gd:5894`). The page fades in and rises like every view (ANIM_VIEW 0.22 s). On the turn screen the active window has a 3 pt seat-colour edge with a glow (`_arch_window`, `ui/table_screen.gd:4900-4903`) and "Your turn" under its plate (`_strip`, `ui/table_screen.gd:5087`). Captures: `build/v2shots_b/pass_news_iphone.png`, `build/v2shots/before_roll_iphone.png`.

Proposed cue: when the turn screen opens after the pass, the active window's glow swells once (0 to 12 pt and back, 0.6 s), and "Your turn" fades in after it (0.2 s). Idle: none (b's sweep on Roll covers it). Reduce Motion: no swell; the active edge stays at its 3 pt glow, as today.

### Points moving between players (Deal, The Vig, Strike, Bite)

Today: the plate's number counts from the old total to the new one in 0.35 s with a gold or red flash (`_show_points`, `ui/table_screen.gd:2659`; on feat/layout-v2 it reaches its tween, `docs/full-inventory.md`, item 9, checked again); the window hit gets a result badge ("-50") and a red edge until the next tap (`_window_marks`; state "hit", `ui/table_screen.gd:4918-4920`); the sentence goes to the hint line (`flash_line`). Nothing travels between the two players. The Vig, which pays Greed on another player's buy, shows only in the count on Greed's plate and the news on Greed's next pass page. Captures: `build/v2shots/result_bite_iphone.png`; motion strip `build/v2shots/MO_point_count.png`.

Proposed cue: a small token with the amount ("50") flies from the payer's plate to the receiver's plate in 0.5 s, on the same layer and curve as a die (`_fly`, `ui/table_screen.gd:4228`); the payer's count starts as it leaves and the receiver's as it lands. For The Vig the token flies from the buyer's plate to Greed's. Idle: none. Reduce Motion: no flight; both counts change at once with their flash, as today, and the badge stays.

### A die leaving or arriving (buy, Feast, loan out and home, Allure, Glance)

Today: a die flies 0.5 s from where it was to where it goes, and what it lands on bumps (`_fly`, `ui/table_screen.gd:4228`; `_bump`, `ui/table_screen.gd:4281`): a bought die from the pot to the first open slot of the row (fixed in this change set), a Feast die from its place to the pot (the place stays open, then closes), a lent die from the lender's window to the taker's dashed slot. A die going home at the end of a loan does not fly: it is gone from the taker's row at the next redraw. Glance's copied die appears in the row before the roll with no flight. Allure's swap moves no die on screen. Captures: `build/v2shots/bought_die_iphone.png`, `build/v2shots/borrowed_iphone.png`, `build/v2shots/allure_take_iphone.png`; strips `build/v2shots/MO_feast_to_pot.png`, `build/v2shots/MO_lent_die.png`.

Proposed cue: keep the flights and add the missing ones with the same 0.5 s flight: a loan going home flies from the taker's row (or window) to the lender's window when the taker's turn ends; Glance's copy flies from the copied player's window into the row; Allure's swap flies the two dice past each other between the two windows. Idle: none. Reduce Motion: no flights; the die appears in its new place with a 2 pt BONE ring for one redraw.

### The roll landing and its score

Today: the dice pop in one after another (ANIM_DIE 0.22 s, 0.06 s apart, `_pop_dice`, `ui/table_screen.gd:2678`); the totals, the crown, FINAL ROUND and the buttons wait until the last die has landed (`_reveal_time`, `ui/table_screen.gd:4717`; `_reveal_now`, `ui/table_screen.gd:4746`), then the plate counts up. The big "+150" in the table appears with the dice. Capture: strip `build/v2shots/MO_roll.png`.

Proposed cue: the big score counts up from 0 as each scoring die lands (each 4, 5 or 6 adds its 40, 50 or 60 at its landing), so the eye follows die to number; the plate count follows at the end, as today. Idle: none. Reduce Motion: no pop and no count; the dice and the score appear together.

### Purgatory in and out

Today, in: the low dice light red one by one (0.15 s apart), the window darkens, then PURGATORY fades in, about 1.3 s in all (`_purgatory_sequence`, `ui/table_screen.gd:4289`; the word in the band, `ui/table_screen.gd:5184`). Out: the die that frees the player gets a bone ring with a glow (`ui/table_screen.gd:5268-5269`) and nothing moves. Captures: strip `build/v2shots/MO_purgatory.png`; `build/v2shots/purgatory_escape_roll_iphone.png`.

Proposed cue: in, keep the sequence. Out, the freeing die's bone ring draws in (0.3 s), then the window's art goes from dark back to full (0.4 s), the reverse of going in. Idle: none. Reduce Motion: in, the red rings, the dark window and PURGATORY all at once; out, the ring and the full window at once.

### The final round and the score to beat

Today: the top bar's ROUND line gives way to a gold box, "FINAL ROUND · BEAT 1040" (`_final_banner`, `ui/table_screen.gd:4700`), with no motion; the leader's plate is gold with a crown, and the hint says "You hold the score to beat." or "You need N more to win." (`_hint_now`). Capture: `build/v2shots/final_round_iphone.png`.

Proposed cue: when the final round begins, the gold box drops in from the top bar's line (0.3 s) and the leader's crown bumps (`_bump`, 0.25 s); when the score to beat changes, its number counts to the new one (0.35 s). On each later player's turn the box glows once (0.6 s) when their turn screen opens. Idle: none. Reduce Motion: the box appears at once with a 2 pt BONE outline for the round's first turn.

### The win

Today: the win page shows the winner's window large, "Name wins", the rule in one line and the standings, then Restart match and the ways out (`_page_win`, `ui/table_screen.gd:5933`); it fades in like every view. Captures: `build/v2shots_b/win_normal_iphone.png`, `build/v2shots_b/win_tie_iphone.png`; strip `build/v2shots_b/MO_win.png`.

Proposed cue: the winner's window rises into place (0.4 s), its edge glow swells once (0.8 s), then the standings come in one row at a time (0.1 s apart), the winner's last. Idle: none. Reduce Motion: everything at once, as today.

## Order to build, if Ben approves

1. c, then a, then b (the three that must be solved), each with a tap test that checks the cue starts, stops on any tap and repeats when idle, and each with a clip at device size for Ben (`tools/table_clip.gd`).
2. Reduce Motion: read the setting (or the Menu switch) and the still forms, with a test for each.
3. The other moments, in this page's order.

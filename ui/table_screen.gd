## Step 1: 2, 3 or 4 players pass one phone (rules: docs/step1-rules.md, in game/).
## The screen as built is layout v2 (docs/layout-v2.md): sizes are layout points (pt_k, px with pt_on, fpx) from the
## frames of _frames(); the turn screen (_page_turn: the seats, _seat_v2; the table, _table_v2; the hint; the tokens; the
## bottom button), the pass page (_page_pass), setup (_fill_howto), the Sin pick
## (_fill_pick), the win screen (_page_win) and the cards over them (the confirm, the Menu, the log, Test notes, a Sin's
## card, How to play). Every control is a piece of the painted kit (ui/kit.gd). The 0.28.0 pieces (_sin_window, _plate,
## _action_button, _primary, the result card) were deleted in Stage 7e; the levels (LEVELS) still size the pages drawn
## outside layout points. The match log (ui/match_log.gd) lists every move, newest first.
extends Control

signal fed(sound: String, ms: int, db: float)   # a sound or a haptic was asked for (_feedback): the evidence tool writes a clip's sound track from it

const Rules = preload("res://game/rules.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")
const MatchLog = preload("res://ui/match_log.gd")
const Version = preload("res://ui/version.gd")

const CINZEL_FILE := preload("res://assets/fonts/Cinzel-Flag1.ttf")    # titles, names, scores, dice, short button labels (0.38.0e item 10: Cinzel with a flagged "1", tools/cinzel_flag1.py)
const GARAMOND_FILE := preload("res://assets/fonts/EBGaramond.ttf")    # every sentence and hint (OFL, added in 0.28.0)
const Room = preload("res://ui/room.gd")   # the main menu's picture: the room, drawn in its own viewport
const Kit = preload("res://ui/kit.gd")     # the painted kit: the one set of pieces every control, strip, plate and card is drawn from
const Moments = preload("res://ui/moments.gd")   # Stage 11d3: the moments' drawn light (washes, bands, flares, embers, glows)
const SinLive = preload("res://ui/sin_live.gd")   # the Sins' windows as living portraits (the Sin pick)
const PerfReadout = preload("res://ui/perf_readout.gd")   # Stage 10a: the hidden performance readout (Test notes)
const MatchSave = preload("res://ui/match_save.gd")   # Stage 10b part 2: the match saved and resumed
const State = preload("res://game/state.gd")
const Practice = preload("res://ui/practice.gd")   # Stage 10e: the practice match (the tutorial), over this screen
const CpuPlay = preload("res://ui/cpu_play.gd")     # Stage 13b: a CPU seat's turn, played through this screen's handlers
const Cpu = preload("res://game/cpu.gd")            # Stage 13b: a CPU's answer to a person's Strike or Cut a Deal
## The home screen's sounds, and since Stage 8 the table's (the roll, each landing, the score's ticks, Purgatory's hit).
## Dice poker's files, used as placeholders: listed for replacement before 1.0 in docs/standing-requirements.md (Ben,
## 2026-11-30).
const SFX := {"press": preload("res://assets/audio/press.wav"), "dice_roll": preload("res://assets/audio/dice_roll.wav"), "die_land": preload("res://assets/audio/die_land.wav"),
	"tick": preload("res://assets/audio/tick.wav"), "bust": preload("res://assets/audio/bust.wav"),
	"skull": preload("res://assets/audio/skull.wav"), "snuff": preload("res://assets/audio/snuff.wav")}   # Stage 8b: the Master's start (placeholders, behind SOUND_ON)
const PRESS_BUZZ_MS := 10   # the haptic on a touch down
const TOUCH_S := 0.06        # Stage 10b4, quick win 2: a table button or window shrinks (Room.PRESS_SCALE) or fades this fast
const TOUCH_FADE := 0.75     # ... and under Reduce Motion fades to this much of its alpha instead
const ARMED_DIM := 0.5       # Stage 10b4, quick win 9; Stage 10c (Ben's card "Dim targets only (Rec.)"): while an ability with targets is armed, the windows that cannot be targeted at this light (not the felt, not the user's own window)
const COST_FLASH_S := 0.5    # Stage 10b4, quick win 3: a token whose cost went to Free or back pulses this long, twice
const THROW_BUZZ_MS := 25   # ... and as the dice lift, on Play's release

# Colors (Ben, 2026-11-29). Every text color passes its contrast mark (docs/layout-v2.md, "Contrast"); oxblood is for
# frames and fills only (2.9:1 as text), so red words use DANGER (RED_TEXT, unused since Stage 7c, deleted in Stage 7e).
const BG := Color("15121a")
const PANEL := Color("231c24")
# The text inks are the kit's (ui/kit.gd, "The text styles"; Stage 7c): these names are kept for the code that uses them.
const BONE := Kit.BONE
const GOLD := Kit.GOLD
const MUTED := Kit.MUTED              # warm muted (it was the gray b9b0a6 until Stage 7c)
const OFF := Color("958d8a")          # disabled text
const LINE := Color("4a3f48")         # the outline of an off button or an unrolled die
const DARK := BG                      # words on gold
const TEXT := BONE                    # older names, kept for the cards
const SEAT_COLORS := Kit.SEATS        # rose, sapphire, emerald, amethyst (Stage 7c; no seat is gold)
## Layout v2 colours (docs/layout-v2.md): one job each.
const TABLE_FILL := Color("241b22")   # the table surface placeholder
const TABLE_RIM := Color("3b2c35")    # the table's edge
const LINE2 := Color("6b5e68")        # outlines of tokens, Menu, Cancel; a non-scoring die's edge
const LEADER := Color("c9cfdb")       # the leader's crown and plate, nothing else
const TARGETABLE := Color("3fd6c1")   # a seat you can fire on
const BORROWED := Kit.BORROWED        # a borrowed or arriving die
const DANGER := Kit.DANGER            # Purgatory, a loss, an off-limits reason
## The main menu's lettering is painted pieces in the room (ui/room.gd, the ui_title, ui_play_label and link label
## slots; Ben, 2026-11-30). Only the version line is live text (Ben, 2026-11-30): EB Garamond at VERSION_PT, its color
## the kit's muted ink (Stage 7c; it was 9d8b70), which must be 4.5 : 1 or more against both the mean and the brightest
## of the painted table under it, at the three supported sizes and 430 x 932 (measured by tools/room_shots.gd:
## contrast.txt). A new table picture needs it measured again.
const VERSION_INK := Kit.MUTED
const VERSION_PT := 13.0

const W := 992           # the cards' content width (How to play, a Sin, the log, the picker, the menus): 16 points each side, as the turn screen
const SIZE_TEXT := 40
const MARGIN_TOP := 30   # the page's margins where the display has no safe-area inset
const MARGIN_BOTTOM := 24
## The three sizes of the turn screen, in points (u: the screen width the points are of). The largest that fits is used;
## a screen shaped like 375x667 starts at small.
const LEVELS := {
	"normal": {"zone": 48, "act": 52, "u": 390.0, "rival": Vector2(114, 146), "own": Vector2(112, 144), "die": 72, "die5": 56, "small_die": 22, "btn": 56,
		"score": 56, "plate": 28, "gap": 10, "pad": 14, "row": 132, "row_win": 76},
	"crowded": {"zone": 42, "act": 46, "u": 390.0, "rival": Vector2(88, 113), "own": Vector2(90, 115), "die": 72, "die5": 56, "small_die": 20, "btn": 52,
		"score": 42, "plate": 24, "gap": 8, "pad": 12, "row": 120, "row_win": 70},
	"small": {"zone": 42, "act": 44, "u": 375.0, "rival": Vector2(88, 113), "own": Vector2(72, 92), "die": 60, "die5": 52, "small_die": 18, "btn": 50,
		"score": 32, "plate": 22, "gap": 4, "pad": 6, "row": 108, "row_win": 62},
}
const WINDOW_RATIO := 0.78   # width / height of the Sin window art (assets/art/runtime/sins/<sin>_window.png, 640x820)
## The How to play card: shown before the first turn of each match, and from the How to play button at any time.
const HOWTO := [
	# 0.38.0c (audit row 10): the goal first, the Purgatory rule without its fractions (the card's dice show one), POT
	# explained (audit row 4), and the last card a sentence ("Then pass the phone." was a fragment)
	"Roll dice for points. Reach 1000 and that round is the last: then the highest score of 1000 or more wins. A tie is a draw.",
	"On your turn, roll all your dice once. A 4,\u00a05\u00a0or\u00a06 scores 40,\u00a050\u00a0or\u00a060. A 1,\u00a02\u00a0or\u00a03 scores nothing.",
	"If 70% or more of your dice show 1,\u00a02\u00a0or\u00a03, you fall into Purgatory: no score, and your turn ends. Next turn, roll at least one 1,\u00a02\u00a0or\u00a03 to get out.",
	"After rolling you can buy one die a turn for 50, from the pot. POT shows how many dice are left in it. Not\u00a0on\u00a0a\u00a0turn\u00a0you\u00a0Feast.",
	"Each Sin has two abilities. Tap a Sin’s window to read them. Both open in round 2.",
	"Use one ability a turn, before or after you roll.",
	"Talk and make deals. Promises are not\u00a0binding.",
	"End your turn, then pass the phone to the next player.",
]

## Transitions (Ben, 2026-11-28): only the look moves; every tap changes the match at once, as before. Off while still.
## Exported so they can be tuned (Stage 8: "every motion value is exported").
@export_group("Motion")
@export var ANIM_VIEW := 0.22    # a new view fades in
@export var ANIM_RISE := 24      # cards rise from this far below
@export var ANIM_DIE := 0.40     # a cast die forms in its ember flare and settles (Stage 8f; 0.34 s falling in Stage 8)
@export var ANIM_DIE_STEP := 0.10  # the gap between one die and the next (0.08 in Stage 8)
@export var LAND_SPREAD_MAX := 0.45  # Stage 12b: the first die to the last at most this far apart (_die_step)
@export var ANIM_POINTS := 0.35  # points count to the new total
@export var ANIM_FLASH := 0.5    # and flash gold (gained) or red (lost) back to plain
@export var ANIM_PURG_STEP := 0.15  # Purgatory: each low die lit red, one after another
@export var ANIM_CARD := 0.18    # a card (How to play, a Sin, the match log, the picker) fades in and rises
## Stage 12j (Ben's card after 12i, "Quick fade (Rec.)"): the main menu shown again from a match comes up out of black
## over this many seconds, with motion on or off; the room's full entrance is the app's launch only (Room.no_entrance).
@export var MENU_BACK_S := 0.3
@export var SHEET_IN_S := 0.30   # Stage 12i: the Settings sheet rises from the screen's foot (its dim fades in), easing out
@export var SHEET_OUT_S := 0.22  # ... and on Done goes back down (its dim fades out), easing in; Reduce Motion: fades only
## Stage 10d (Ben's card "As proposed (Rec.)", after 10c): the Notice motion, for layout A's cards (the target card, the
## Hubris card, the seat card, the ledger card): a 0.22 s fade with a 24 pt rise, easing out, and a 0.14 s fade out;
## Reduce Motion keeps the fades and drops the rise; still or headless, nothing moves.
@export var NOTICE_IN := 0.22
@export var NOTICE_RISE_PT := 24.0
@export var NOTICE_OUT := 0.14
## Stage 10d2, the turn start (Ben's card "Both as mocked (Rec.)", after 10c): the whole beat, seconds (its steps keep
## their share of it: the storyboard's 0.15, 0.30, 0.45 and 0.60), and how far the player's window rises into place.
@export var TURN_START_S := 0.6
@export var TURN_LIFT_PT := 8.0
## Stage 12c: the turn start in beats, on the same 0.6 s scale: the window lights at 0, the tokens at TURN_TOKENS_AT, the
## bottom button at TURN_BOTTOM_AT, the score, its total and the hint at 0.45 (until 12c the tokens and the button came at 0
## with the window: the 12b table's AT ONCE).
@export var TURN_TOKENS_AT := 0.15
@export var TURN_BOTTOM_AT := 0.3
## The Quiet motion (Ben's card "As proposed (Rec.)", after 10c): a text or state that changes in place crossfades over
## 0.16 s, with no movement. Reduce Motion keeps it; still or headless it is at once.
@export var QUIET_S := 0.16
## The ledger card when its rows scroll (Ben's card "Add a fade cue (Rec.)", asked during 10d2): the rows fade out over
## this many points at an edge with more beyond it, and a thin bar beside them shows while they are dragged.
@export var LEDGER_FADE_PT := 28.0
@export var LEDGER_BAR_PT := 3.0
## Stage 8f, the Master moves the dice (MAIN_SCREEN_STAGES.md, "Stage 8f"; Ben: "These need to look like the master is
## doing the moving of the dice or teleporting them tbh"; card "Cast in a flare (Rec.)"). A rolled die appears where it
## lands in a small ember flare (_Ember), as if thrown there unseen, then settles, heavy and small: its face forms a
## touch larger in the first DIE_FORM_PART of ANIM_DIE, meets the felt with a small squash, comes back past square by
## DIE_REBOUND of that squash and rests, one die after another. No drop from above; the shadow forms with it, under it.
## Only the face (_Face) moves: the die's box stays where the row put it (the row is a container and sets its children's
## scale back to 1, which is why the old pop never showed).
@export_subgroup("Roll")
@export var DIE_FORM_PART := 0.42   # of ANIM_DIE the face takes to form in the flare; the rest is the settle
@export var DIE_CAST_SCALE := 1.05  # its size as it starts to form, coming down to 1 as it meets the felt
@export var DIE_TILT_DEG := 5.0     # its tilt as it starts to form (alternating left and right), overshooting by DIE_TILT_BACK
@export var DIE_TILT_BACK := 0.3
@export var DIE_SQUASH := Vector2(1.045, 0.95)  # its shape as it meets the felt, then back to square
## Stage 8f (card "Settle: Add it, keep it small (Rec.)"): how far past square the face comes back after the squash, in
## parts of the squash. Until 8f the curve fixed it at about a third (2.3% of the die's size past square); 0.15 of the
## smaller squash is under 1%.
@export var DIE_REBOUND := 0.15
@export var SHADOW_DROP := 0.06     # the shadow's offset down, in die heights
@export var SHADOW_ALPHA := 0.5     # its darkness at rest
@export var SHADOW_SOFT := 0.12     # its blur, in die heights
@export var ROLL_DB := -4.0         # the roll's sound (dice poker's dice_roll.wav, a placeholder)
@export var LAND_DB := -8.0         # each landing's sound (die_land.wav, a placeholder)
@export var LAND_GAP := 0.05        # landing sounds and haptics at most this often (seconds)
@export var LAND_BUZZ_MS := 8       # the haptic on each landing
@export_subgroup("Score")
@export var SCORE_COUNT := 0.45     # the big +N counts up from +0 once the last die has landed
@export var SCORE_COUNT_STEP := 10  # in steps of this many points (every score is a multiple of 10)
@export var TICK_GAP := 0.045       # a tick at most this often (seconds): the steps are rate-limited
@export var TICK_DB := -10.0        # the tick (tick.wav, a placeholder)
@export var SCORE_BUZZ_MS := 14     # the haptic when the count ends
## Stage 8f (card "Smoke and embers (Rec.)"): a die that moves (to or from the pot, or between players) no longer flies.
## Where it was, it burns away into a wisp of candle smoke and a few embers (BURN_S); REFORM_AT after that starts, it
## forms where it goes in an ember flare, as a rolled die does (ANIM_DIE, the Roll values). Nothing crosses the screen
## between. Drawn in code (_Ember: no pictures), in the candlelight's color (BOARD_POOL_COL), the kit's gold and pale
## gold leaf, and smoke of the kit's warm muted; a die's own size, and never over the score, its line or a button
## (_ember_box). The rolled dice's flares use the same values.
## Stage 8h (Ben's card "Flare and smoke: Stronger"): more embers, a bigger flare and more smoke, still a die's size and
## never over the score, the ledger or a button (_ember_box). Stage 8f's values, for the side-by-side clip
## (tools/motion_clips.gd embers=8f): EMBER_COUNT 9, SMOKE_PUFFS 4, SMOKE_RISE 0.55, FLARE_SIZE 1.3, EMBER_SPREAD 0.45,
## EMBER_SIZE 0.04, FLARE_GLOW 0.5.
@export_subgroup("Reveal")   # Stage 12b: the roll's reveal (see "Stage 12b: the roll's reveal" below)
@export var REVEAL_POPS := true   # false: the roll's number counts up evenly over SCORE_COUNT, as before Stage 12b
@export var POP_GAP := 0.18
@export var POP_DECAY := 0.8
@export var POP_GAP_MIN := 0.07
@export var POP_S := 0.16
@export var POP_SCALE := 1.18
@export var POP_FLOAT_S := 0.55
@export var POP_FLOAT_PT := 22.0
@export var DIM_S := 0.1
@export var PUNCH_SCALE := 1.15
@export var PUNCH_S := 0.2
@export var PILL_FLASH := 0.8
@export var AFTER_FADE := 0.15
## 0.38.0d, the pops (Ben's cards, 2026-12-14: "Cut it; show pops (Rec.)", "As mocked (Recommended)", "One after other
## (Recommended)", "Matching pop (Recommended)"; mockups build/main_screen/build038c/pops/). Each change to the turn
## player's points after the roll pops where it happened (on a die, a seat or the token paid with), holds there, flies
## into THIS TURN with a short ember trail, and THIS TURN counts to the new number and punches (the reveal's POP_SCALE,
## PUNCH_SCALE and PUNCH_S, reused); one after another, in the order they happened (_pops_play). Starting values for Ben
## to judge on the phone (posture B): POP_HOLD_S, POP_FLIGHT_S, POP_TEXT_PT, the outline, the shadow and the trail.
## Reduce Motion: the pop fades in and out where it is, with no flight, and THIS TURN changes as it fades.
## 0.38.0d part 5 (Ben's card "A: outlined, no backing (Recommended)"; mockup build/main_screen/build038d/pop_look/
## pop_style_A.png): every pop (at its source, on a dice row, above a plate, on a token paid with, in flight) is its
## number alone, set in THIS TURN's own face (part 6: Cinzel Bold, digits and sign), bone for a gain and danger red for
## a loss, in a thick near-black outline with a soft shadow under it; nothing behind it (the dark puff and the token
## cover of part 2 are gone). It starts centered on its source by its ink (part 6, _pop_place). Starting values (posture
## B), tested by tools/pop_strips.gd measure=1 + tools/pop_contrast.py: the fill against its own outline at least 4.5 : 1
## on every whole pop on the four phones (part 6: the outline's edge against the art is not a measure: a near-black edge
## on dark felt can never pass it, and it says nothing about reading the number), and the outline's drawn width; if the
## number reads as heavy or blotted at 1:1, thin the outline or lower POP_TEXT_PT first.
@export_subgroup("Pops")
@export var POP_HOLD_S := 0.3        # a pop holds at its source this long from its start (its POP_S pop included)
@export var POP_FLIGHT_S := 0.3      # ... then flies into THIS TURN over this long, easing in
@export var POP_TEXT_PT := 28.0      # its number's size (the mockup's 28)
## 0.38.0e item 8 (Ben's card "A short light on THIS TURN (Recommended)"): under Reduce Motion, as THIS TURN takes each
## amount its number brightens (its modulate up to REDUCE_LIGHT, over a tenth of REDUCE_LIGHT_S, and back over the rest):
## light, no movement, so the change 500 px from the pop is seen. Starting values (posture B), Ben judges on the phone.
@export var REDUCE_LIGHT := 1.35
@export var REDUCE_LIGHT_S := 0.25
@export var POP_OUTLINE_PT := 2.7    # the dark outline round every glyph, per side (8 px at 3x)
@export var POP_OUTLINE_COL := Color8(16, 9, 7)   # near-black brown
@export var POP_SHADOW_GROW_PT := 0.3   # the shadow: the outline's shape grown by this much
@export var POP_SHADOW_BLUR_PT := 2.0   # ... blurred over this much either side of its edge
@export var POP_SHADOW_DROP_PT := 2.0   # ... moved down this much
@export var POP_SHADOW_ALPHA := 0.85    # ... black at this strength where it is whole
@export var POP_TRAIL_N := 7         # embers left behind on its flight
## 0.38.0d part 6 (Ben's card "Dim the words (Recommended)"): while a pop holds on the token paid with (b03: −50 on Buy a
## die), the token's words dim to POP_TOKEN_DIM, down with the pop's fade-in (ease-out) and back up over its flight
## (ease-in), each over POP_TOKEN_DIM_S (the 150 ms motion token); its frame, wood and state do not change. Reduce Motion:
## at once, back when the pop has faded. Starting value (posture B), judged at 1:1 in the b03 strips on the four phones:
## if the −50 still reads busy over the words, move toward 0.2; if the token looks gone, toward 0.5.
@export var POP_TOKEN_DIM := 0.33
@export var POP_TOKEN_DIM_S := 0.15
@export var POP_TRAIL_S := 0.25      # ... each fading over this long
@export_subgroup("Embers")
@export var BURN_S := 0.32          # a die burns away where it was
@export var REFORM_AT := 0.18       # the die forms where it goes this long after its burn starts
@export var EMBER_COUNT := 16       # embers in a burn or a flare
@export var SMOKE_PUFFS := 7        # puffs in a burn's wisp of smoke
@export var SMOKE_RISE := 0.7       # how far the smoke and embers rise, in die heights
@export var FLARE_SIZE := 1.6       # the flare's glow across, in die widths
@export var EMBER_SPREAD := 0.55    # how far a flare's embers fly out, in die widths
@export var EMBER_SIZE := 0.05      # an ember's radius, in die widths
@export var FLARE_GLOW := 0.75      # the flare's light at its middle, at its brightest
@export_subgroup("Pot")
@export var POT_SQUASH := Vector2(1.14, 0.86)   # POT's number as a die forms in the pot (the dish's until Stage 12g)
@export var POT_DIP := Vector2(0.94, 1.05)      # ... and as a die burns away from it
@export var POT_REACT := 0.28       # the squash and settle (seconds)
## Stage 8h (Ben's card "The pot's number: Smaller, number on top (Rec.)"): a die forming in or burning away from the dish
## is this share of the dish's width, inside its round rim, and drawn under "POT n". Stage 8i (Ben's card "Dim the die
## under it (Rec.)": small, about half the dish, and dim, so "POT n" stays clear on its own): half the dish, at
## POT_DIE_LIGHT of its light, and with no flare or embers there (POT_FLARE_LIGHT 0: the flare is added light right under
## the number; at 0.2 the number's worst frame was 3.9 : 1, at 0 it is 5.1 : 1, build/main_screen/stage8i/). Its smoke
## stays. The dark ring Stage 8h put round "POT n" (POT_RING) is gone: the number reads without it.
@export var POT_DIE := 0.5
@export var POT_DIE_LIGHT := 0.4
@export var POT_FLARE_LIGHT := 0.0
## Stage 8e, and 8f (card "Flights follow, count stays (Rec.)": the slide gets the settle's weight): the row closes behind
## Feast's die over this long, once the die is half burned, easing in and out as the settle does (TRANS_CUBIC).
@export var POT_GAP_CLOSE := 0.36
@export_subgroup("Bust")
@export var SHAKE_PT := 5.0         # Purgatory's hit: the table (only the table) shakes this far
@export var SHAKE_S := 0.32         # for this long, dying away
@export var SHAKE_HZ := 22.0        # this fast
@export var BUST_DB := -4.0         # the hit's sound (bust.wav, a placeholder)
@export var BUST_BUZZ_MS := 40      # its haptic
## Stage 8b, the Master owns Purgatory (build/main_screen/master_purgatory.md with Ben's cards after Stage 6b): he rises
## behind PURGATORY across the empty felt (card "Much bigger (Rec.)"), head and shoulders, laughs (the free hand cut of
## the relit Master, tools/master_cut.py, moved in code: card "Free hand cut (Rec.)") and goes back into the dark; he
## watches the escape roll, starts at the die that frees the player (a 1, 2 or 3: the rules as built) and lets go. His
## rect is the felt between the pot's foot and the dice's top (MASTER_GAP_PT clear of each), as wide as MASTER_W of the
## felt at most. His entrance and exit (Ben's cards "Out of the dark (Rec.)", "Recede into the dark (Rec.)"): nothing
## slides; he fades up out of the felt's darkness where he stands, drifting a little toward the viewer (from
## MASTER_ENTER_SCALE of his size), with a breath of smoke and embers (Stage 8f's), and recedes the same way (to
## MASTER_EXIT_SCALE), leaving a wisp of smoke. The laugh (card "Slow and small (Rec.)"): one slow tilt of the head back
## with the jaw opening a little, one heave of the shoulders, and his eye sockets glowing ember-red for a moment (Stage
## 8f's candle color). No shaking, no repeats.
@export_subgroup("Master")
@export var MASTER_LIGHT := 1.0      # his light (6b had 0.72; Ben's card "A bit brighter (Rec.)": 0.85; then "1.0 (Rec.)": PURGATORY 3.53 : 1 at its worst frame over him, his brightest 5% darker than PURGATORY's ink and the dice: build/main_screen/stage8b/light/)
@export var MASTER_W := 0.92         # his width at most, a share of the felt's inner width
@export var MASTER_GAP_PT := 6.0     # clear of the pot's dish above and the dice below
@export var MASTER_RISE_S := 0.52    # he comes up out of the dark as the window takes his look (0.4 until Stage 9: Ben's card after 8b, "About 1.3x (Rec.)", scaled the four timings)
@export var MASTER_ENTER_SCALE := 0.94   # ... from this share of his size, up to his size (toward the viewer)
@export var MASTER_LAUGH_S := 0.9    # Stage 12c (was 1.43; 1.1 until Stage 9, x 1.3) the laugh: his head goes back and comes forward again over this long, once
@export var MASTER_HEAVE_PT := 2.5   # his shoulders heave up this far at its top, once
@export var MASTER_JAW_DEG := 4.0    # the jaw opens this far about its hinge at its top
@export var MASTER_JAW_DROP := 5.0   # and drops this far (the cut's pixels)
@export var MASTER_HEAD_DEG := 6.0   # the skull tilts back this far at its top
@export var MASTER_EYE_GLOW := 1.0   # his eye sockets' glow at its top (added light, 0 to 1; 0.85 with the candle color)
@export var MASTER_EYE_COL := Color(0.92, 0.19, 0.04)   # Ben's card "Ember red (Rec.)": the mean color of Wrath's painted eyes (head.png through eyes_glow.png, assets/art/runtime/sins/live/wrath/: 234, 49, 11)
@export var MASTER_HOLD_S := 0.15   # Stage 12c (was 0.455); after the laugh, before he recedes (0.35 until Stage 9, x 1.3)
@export var MASTER_SINK_S := 0.45    # Stage 12c (was 0.65); he recedes into the dark (0.5 until Stage 9, x 1.3)
@export var MASTER_EXIT_SCALE := 0.95    # ... drawing back to this share of his size
@export var MASTER_FLINCH := Vector2(1.05, 0.96)   # the start (dice poker's _flinch()): squashed, then back
@export var MASTER_FLINCH_IN := 0.08
@export var MASTER_FLINCH_OUT := 0.4
@export var HELD_FADE_S := 0.4       # a window takes or loses his look (the old darkening's 0.4 s)
## Stage 10d2: the ember burst around the winner's window as it lights (_win_burst): how many flares round the arch, and
## each one's size as a share of the window's width
@export var WIN_BURST_N := 7
@export var WIN_BURST_K := 0.38
@export var CARVE_S := 0.12          # a low die turns into his carved die (the old red light-up's 0.12 s), or back
@export var LAUGH_DB := -4.0         # the laugh's sound (bust.wav, a placeholder; behind SOUND_ON)
@export var START_DB := -2.0         # the start's sound (skull.wav, with snuff.wav 6 dB under; behind SOUND_ON)
## Stage 11d3: the moments (the 11c mocks' times; the rest of each moment's curve is in its update, _awaken_start and on).
## Stage 12c (Ben's 12b cards: "Approve as is (Rec.)", then the same pacing for the other moments): no more than about
## 0.6 s with nothing new, things that come together staged as beats 0.15 to 0.2 s apart (as the reveal's pops), and one
## punch a moment (MOMENT_PUNCH_SCALE and back over MOMENT_PUNCH_S, the reveal's approved 1.15 over 0.2 s). Every time
## of every moment is here, so the CPU work can shorten a CPU's moments without touching the moments' code. Seconds from
## the moment's start. The values before 12c are in each comment ("was"). build/main_screen/stage12c/timing_table.md.
@export_subgroup("Moments")
## Stage 13b (decided before 13a): a CPU's moments ran at about half length (2.0): on a CPU's turn every moment's tween
## (_skippable) and the pops run this many times as fast. Session #36 (Ben's card "Normal speed (Recommended)", after
## 0.38.0's CPU turns were too fast to read): 1.0, a CPU's moments and pops at the person's own length.
@export var CPU_MOMENT_SPEED := 1.0
@export var MOMENT_PUNCH_SCALE := 1.15   # a moment's one punch: its word (or the hit's amount) lands this much larger and comes back
@export var MOMENT_PUNCH_S := 0.2        # ... over this long (Reduce Motion: none)
@export var AWAKEN_NAME_AT := 0.15    # the awakening: the Sin's name starts to come in (was 0.3) ...
@export var AWAKEN_NAME_IN := 0.3     # ... rising AWAKEN_RISE_PT over this long, then its punch (was 0.4, no punch)
@export var AWAKEN_RISE_PT := 14.0    # the Sin's name rises this far as it comes in
@export var AWAKEN_FLARE_S := 0.6     # the window's flare and embers, gone by this (was 0.9)
@export var AWAKEN_FORGE_AT := 0.6    # the first ability token forges in at this time (was 1.0) ...
@export var AWAKEN_FORGE_GAP := 0.18  # ... the second this much later, a beat (was 0.35)
@export var AWAKEN_FORGE_S := 0.3     # each over this long (was 0.35)
@export var AWAKEN_NAME_OUT_AT := 1.15   # the name, the wash, POT and the dice slots go from this time (was 1.9) ...
@export var AWAKEN_NAME_OUT := 0.3    # ... over this long (was 0.4)
@export var AWAKEN_CARD_AT := 1.45    # the awakening's card comes up this long after the turn page (was 2.4)
@export var HIT_GLOW_S := 0.5         # the hit: the window's rim and the plate glow red at 0, fading over this long
@export var HIT_FLOAT_AT := 0.15      # ... the change pops in over the plate (the punch) and floats up from this time (was 0)
@export var HIT_FLOAT_S := 0.75       # ... over this long (was 0.9)
@export var HIT_RISE_PT := 30.0       # ... this far
@export var HIT_COUNT_AT := 0.3       # ... the plate counts down in red from this time (was 0)
@export var HIT_COUNT_S := 0.45       # ... over this long (was 0.6)
@export var HIT_STRIP_AT := 0.75      # ... and the strip's words come in at this time (was 0.95)
@export var CROSS_MASTER_AT := 0.1    # crossing 1000, from the count's landing: the Master rises with gold eyes (was 0.35)
@export var CROSS_TITLE_AT := 0.45    # ... FINAL ROUND comes in with its punch (was 0.9)
@export var CROSS_LINE_AT := 0.6      # ... its line, a beat after (was with the title)
@export var CROSS_LAUGH_AT := 0.7     # ... his small laugh, over 0.5 s (was 0.9, over 0.7)
@export var CROSS_OUT_AT := 1.4       # ... all of it goes from this time (was 1.8) ...
@export var CROSS_OUT_S := 0.3        # ... over this long (was 0.4)
@export var CROSS_S := 1.7            # ... the whole moment, before the top bar's plank comes in (was 2.2)
@export var CROSS_EYE_COL := Color(1.0, 214.0 / 255.0, 120.0 / 255.0)   # the Master's eyes as the final round starts (the mock's gold)
@export var FINAL_LINE_AT := 0.15     # FINAL ROUND opening a turn: the title in with its punch at 0, its line a beat later (was with the title)
@export var FINAL_OUT_AT := 1.0       # ... held to this, then out by FINAL_OPEN_S
@export var FINAL_OPEN_S := 1.3
@export var FREE_GLOW_S := 0.5        # a token gone free glows gold once over this long
@export var ESCAPE_WORD_AT := 0.2     # the escape, from the release: FREE comes in with its punch (was 0.3) ...
@export var ESCAPE_WORD_IN := 0.2     # ... over this long (was 0.3)
@export var ESCAPE_OUT_AT := 0.9      # ... and goes from this time (was 1.3)
@export var ESCAPE_S := 1.2           # ... gone by this long after the release (was 1.8)
@export var ESCAPE_FLARE_S := 0.8     # the window's pale flare, gone by this (was 1.2)
@export var ESCAPE_RISE_PT := 10.0    # FREE rises this far as it comes in
## Purgatory, from the last low die's carve (the times before 12c: PURGATORY 0.4 after it, the laugh 0.3 after that, 1.43
## long, held 0.455, sunk over 0.65: the 2.1 s of nothing new the 12b table marked)
@export var PURG_WORD_AT := 0.25      # PURGATORY comes in with its punch and the table's shake (was 0.4)
@export var PURG_LAUGH_AT := 0.0      # the Master laughs this long after it, once he is fully up (was 0.3); MASTER_LAUGH_S, MASTER_HOLD_S and MASTER_SINK_S follow
## Stage 8e (Ben's card, "Sounds: Off for now"; 2026-12-07: "The TestFlight build is silent and keeps its haptics"),
## narrowed in Stage 8f (card "Sound: Keep home sounds"): the switch for the dice sounds added in Stage 8 (the roll, a
## landing, the score's ticks, Purgatory's hit: _dice_fx), off. The home screen and the room keep the sounds 0.33.0 had
## (_feedback, not switched). The haptics, and the fed signal the evidence tools and tests read, are kept either way.
## The placeholder files stay on the release list in docs/standing-requirements.md.
@export_subgroup("Sound")
@export var SOUND_ON := false
@export_group("")

const PEOPLE_CHOICES := [1, 2, 3, 4]   # Stage 13d2 (setup option A): how many people play; CPUs take the other seats
## The abilities that change what a roll scores, as the short name shown beside the score: "Glance +60".
const SHARE_NAMES := {"glance": "Glance", "hubris": "Hubris", "whisper": "Whisper", "drip": "Slow Drip"}
## Short names on buttons; full names on cards (Ben, 2026-11-29).
const SHORT := {"spark": "Spark", "strike": "Strike", "tribute": "Tribute", "deal": "Deal", "whisper": "Whisper",
	"charm": "Charm", "glance": "Glance", "grasp": "Grasp", "hubris": "Hubris", "superiority": "Superiority",
	"feast": "Feast", "bite": "Bite", "drip": "Drip", "aura": "Aura"}   # 0.38.0d (D17): Deal and Drip, the checklist's short names

static var still := false    # no transitions at all: set by the tests and the screenshot tool
static var rules_over := {}  # Stage 10b4: game/config.gd keys a new match plays with (tests only: the table tests (tests/table_*_test.gd) open the abilities in round 1, Stage 11d1, but in the round-1 tests); {} for the rules as built
## The pages whose words and picture sit centered in the height the page leaves them, not at its top, set per page
## (Stage 7f, Ben's card 1, "Pass + secret pick"): the pass page (the secret pick went with Entangling Allure in Stage
## 11d1). Setup stays top-aligned: centered, its players block came away from its title. The gaps are the same on all
## three supported phones.
const CENTERED := {"pass": true, "setup": false}
static var test_notes := true   # ONE switch (on for now, Ben 2026-11-29): the Test notes button on the main menu and the pass-the-phone page; off for a release build
const NOTES_FILE := "res://docs/what-to-test.md"   # the testers' notes, bundled by the export's include_filter; also the TestFlight What to Test text (ios.yml)
static var fake_safe := false   # DEBUG switch (off): an iPhone's safe area on desktop (59 pt top, 34 pt bottom of a 393x852 pt screen), the unsafe zones drawn as red bars
static var fake_reduce := false   # DEBUG switch (off): the phone's Reduce Motion is on, from the first frame (the evidence tool's Reduce Motion clip)
## DEBUG (off): a named device's point size and safe area (DEVICES), for the tests and screenshots; the unsafe zones drawn red.
static var fake_device := ""
## Points and insets (top, bottom, left, right) of the devices the turn screen is laid out for (docs/layout-v2.md).
## Portrait only (Ben, 2026-11-29): no landscape sizes; an iPad window is tested in its portrait shapes.
const DEVICES := {
	"iphone": {"w": 393.0, "h": 852.0, "t": 59.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"se": {"w": 375.0, "h": 667.0, "t": 20.0, "b": 0.0, "l": 0.0, "r": 0.0},
	"iphone_max": {"w": 440.0, "h": 956.0, "t": 62.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone17": {"w": 402.0, "h": 874.0, "t": 62.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone15_max": {"w": 430.0, "h": 932.0, "t": 59.0, "b": 34.0, "l": 0.0, "r": 0.0},   # Ben's own phone: not a supported size, for the home screen's stills only (tools/room_shots.gd)
	"mini_p": {"w": 756.0, "h": 1158.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_p": {"w": 1032.0, "h": 1376.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_half": {"w": 688.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_third": {"w": 459.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"mini_half": {"w": 378.0, "h": 1158.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"duo_folded": {"w": 466.0, "h": 678.0, "t": 0.0, "b": 0.0, "l": 0.0, "r": 84.0},   # insets not published: the 84 pt side rail of one third-party source
	"duo_open": {"w": 669.0, "h": 951.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},   # insets not published: an iPad's
	"ipad": {"w": 820.0, "h": 1180.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},   # Ben's base 11-inch iPad (Ben's card, 2026-12-20: "820 x 1180 points (Recommended)"), the other iPads' insets; for the captures, not in SUPPORTED
}
## The supported sizes (Ben, 2026-11-29): everything must be right at these three; the others in DEVICES stay for the
## layout code but are out of the tests and captures.
const SUPPORTED := ["iphone", "iphone17", "iphone_max"]
static var real_art := true  # ONE switch (on by default, Ben 2026-11-29): the real window art (<sin>_window.png) in every Sin window slot; else a flat fill and the Sin's name
var animate := true          # transitions on; off while still or headless (_init)
var seen_view := ""          # the view at the last redraw: a new one fades in
var seen_cards := []         # which cards were up at the last redraw
var seen_menu := false       # the main menu was up at the last redraw
var menu_back := false       # Stage 12j: the main menu is being shown again from a match (the quick fade, no entrance)
var menu_cover: ColorRect    # ... its black, over the main menu, fading out over MENU_BACK_S (takes no taps)
var seen_points := []        # a seat: the points shown at the last redraw
var seen_rolls := []         # a seat: the last roll shown at the last redraw (null: that seat's dice not drawn yet)
var counting := {}           # a seat: its points still counting to the new total (a Tween)
var seats := 4               # players in the next match: chosen on the How to play card before the first turn
var player_names: Array = ["", "", "", ""]   # typed on setup, up to NAME_MAX; "" is "Player n". Kept across matches
const NAME_MAX := 8   # Ben, 2026-11-29 (it was 10)
var fresh := true            # no turn has begun: the number of players can still be changed
var s                        # the match (game/state.gd)
var rng = null               # set before the screen enters the tree to script the dice; else random
var sins: Array = []         # set to fix the Sins; else dealt at random
var view := "handover"       # handover (pass the phone), turn (roll, swap, Gambit, turn over, winner), ability
var note := ""               # what the roll did, in a sentence (the log has it; the ledger shows the short form, _roll_note)
var last_r := {}             # the turn player's last settled roll, as Rules returned it
var event := ""              # who did what to whom, in one line; the result card and the log show it
var act := {}                # the ability being set up: key, by (seat), args (the choices so far), back (the view to return to)
var btn := {}                # the buttons on screen now, by key (the test taps these)
var log = MatchLog.new()     # every move of this match
var shares: Array = []       # a seat: [what an ability added to their last roll ("Glance +60", or ""), points of it that last_score leaves out (Slow Drip)]
var roll_before := 0         # the turn player's points before their roll
var roll_after := 0          # ... and right after it is scored (the roll's own score, the ledger's Roll row)
var big_seen := 0            # the big number last shown for the turn player this turn: the turn's total change so far
var big_turn := -1           # ... and the turn it was shown on (-1: none since the last roll)
var turn_steps: Array = []   # each later change to the turn player's points this turn: [label, change] ("Buy a die", -50; "Feast", 90)
var copied := ""             # the text Copy log last put on the clipboard
var dealt := false           # the table has been shown this match: the Sins are dealt or picked
var picking := false         # the players are picking their Sins, in seat order
var picks: Array = []        # the Sins picked so far: picks[i] is seat i's
var swap_refused: Array = [] # Lust's roll waiting to be scored: the swaps Whisper of Desire refuses, as [gave, got] faces

var cinzel: FontVariation     # Cinzel (600): titles, the top bar, the banner, short labels
var garamond_bold: FontVariation
var cinzel_bold: FontVariation   # Cinzel Bold (700): scores, plate scores, dice numbers, the big result number, player names, button labels
var garamond: FontVariation   # EB Garamond
## 0.38.0d part 6 (chat's correction of part 5): the pops' numbers are set in THIS TURN's own face, so a pop matches the
## number it lands in (Ben's card: "THIS TURN's own digits"). THIS TURN is _cinzel_label(..., true): cinzel_bold, Cinzel
## at 700 with its own digits and signs (the score bar, _score_bar). Part 5's Digits-Title digits were the mockup's, not
## THIS TURN's. fix038d_test checks the pop's face is the score's.
var pop_font: FontVariation
## The tallest turn screen each level draws (5 dice each, the final round, Hubris armed, Purgatory's three lines), in
## points of that level's width; measured, 0.30.0 fix. A screen gets the largest level whose height holds it.
const LEVEL_NEED := {"normal": 825.0, "crowded": 717.0, "small": 620.0}
var level := "normal"        # the size of the turn screen now (LEVELS)
var own_win: Control         # the turn player's window (Purgatory's sequence darkens it)
var header: Label            # the top bar: ROUND 4 · GOAL 1000
var panels: Array = []       # one Dictionary of nodes a seat: window (sin), points, roll, tag (status), spark
var view_root: Control       # holds the page on screen now: rebuilt at every redraw
var ghost_root: CanvasGroup  # Stage 10d2, Quiet: the page as it was before this redraw, over the new one while it fades out
var ghost_view := ""         # the view key the ghost was taken on (_transitions keeps it only on the same view)
var card_ghost: CanvasGroup  # the same for the top card's words: its last contents, fading out over the new ones
var seen_top: Control        # the top card the last redraw filled
var seen_table_card := false # Stage 10d2: the turn page had a choice card (meta table_card) at the last redraw
var moment_now := false      # Stage 10d2: this redraw started a motion of its own (_moment): no Quiet crossfade over it
var page: Control            # the page on screen now (its minimum height is what it needs)
var orphans: Array = []      # seat tiles built but not on screen this redraw: freed at the next
var count_row: HBoxContainer # on the How to play card: how many players
var start_row: HBoxContainer # on the How to play card before the first turn: Deal them out, Pick Sins
var deal_btn: Button
var pick_btn: Button
var pick_card: Control       # the Sin picker, over everything
var pick_title: Label
var pick_back_btn: Button
var final_box: Control       # FINAL ROUND · BEAT 1040, under the top bar
var final_label: Label
# Menus (0.27.0): the main menu the app opens on, the Menu in a match, and a confirm before leaving a match.
var menu_first := false         # open on the main menu (ui/main.gd sets it; the tests start on the table)
var saves := false              # Stage 10b part 2: this screen saves its match (MatchSave): ui/main.gd and the save tests set it, so no other test or tool writes the file
var main_menu: Control          # the room (which draws the lettering), and over it Play's tap area, How to play, Last match, Test notes, the version
var room: Control               # the room (ui/room.gd): the main menu's first child, reaching the screen's edges
var menu_col: Control           # the main menu's tap areas and version, over the room
var press_slot := ""            # the tappable thing of the main menu under the finger now (its room slot); "" for none
var fx_n := 0                   # sounds and haptics asked for so far (the tests count them)
var fx_last: Array = []         # ... and the last: [sound, haptic ms]
var menu_version: Label         # the version, beneath the links
var menu_block: Control         # lies over the menu while the camera pushes in on Play: no second tap
var skip_tap := false           # a touch skipped the room's entrance: the rest of that touch, to its release, reaches nothing
var skip_downs := 0             # ... the pointer presses of that touch not yet released (a phone's touch and its emulated mouse press)
var game_menu: Control          # How to play, Restart match, Return to main menu, Close (Stage 12h; Show tips again and Reduce motion moved to the Settings sheet in Stage 12i)
var confirm_card: Control       # "Restart match?" and the like: the destructive button, or Keep playing
var confirm_title: Label
var confirm_text: Label
var confirm_then: Callable      # what the confirm card's go-on button does
var confirm_yes_btn: Button
var confirm_no_btn: Button
var sins_menu_btn: Button       # "Main menu" on Sin selection
var sins_log_btn: Button        # "Last match" on Sin selection
var side_row: HBoxContainer     # Sin selection: Main menu and Last match
var rules_page: Control         # How to play (Ben, 2026-11-29): its own page, one rule a card, over wherever it opened
var rules_i := 0                # the card shown
var rules_from := ""            # where it opened: setup, menu (the Menu, which comes back on Done) or main
var picked := false             # this match's Sins were picked (for the log's header and a restart)
var last_log = null             # the last finished or abandoned match's log, kept until a new match's first roll
var last_names: Array = []      # ... with its players' names
var last_points: Array = []     # ... and points at its end
var shown_log = null            # the log on the log card now: this match's, or the last match's
var confirm_from_menu := false  # the confirm card was asked from the Menu (Cancel goes back to it)
var confirm_no_then: Callable   # the confirm card's second button, when it does more than close the card
var play_then := ""             # Play's throw ends in: "" the setup page, "continue" the saved match (Stage 10b3), "practice" (Stage 10e)
var practice = null             # Stage 10e: the practice match over this screen (ui/practice.gd), or null
var cpu_seats: Array = []       # Stage 13b: the seats CPUs play in the match here (kept by Restart; start_cpu_match sets it, to_main_menu empties it)
var cpu_play = null             # Stage 13b: the node that plays a CPU's turn (ui/cpu_play.gd), made by start_cpu_match
## Stage 13d2 (setup option A; Ben's card after 13d, "A: People 1-4 (Recommended)"): how many people play, in the first
## seats; CPUs take the rest. Setup's counts set it (always a 4-seat table); setup opens at people_default (_play_now).
## ui/main.gd sets both to 1 (solo is the main mode); every other screen (the tests and tools) keeps 4, every seat a
## person, so their matches are pass and play as before, at any table size they set with seats.
var people := 4
var people_default := 4
## Stage 10e: the tips in real matches (the storyboard's section 5): each shows once a phone, the first time its moment
## happens, as a strip over the hint line; saved under [prompts] in settings_path, one key a tip.
## 0.38.0d part 8 (Ben's card "One more first-match tip (Recommended)"): "window", after "roll".
const TIPS := ["roll", "window", "buy", "awaken", "ability", "fall", "hit", "final"]
var tips := false               # this screen shows the tips: ui/main.gd sets it (as saves), so no test or tool table shows them unasked
var tips_seen := {}             # tip key -> true
var tip_turns := {}             # 0.38.0d part 8: tip key -> the turn (s.turn_count) it showed in on this screen
var tip_last_turn := -1         # ... and the turn the last tip showed in (the window tip shares a turn with no other)
var tip_strip: Control = null   # the tip up now, or null
var tip_key := ""               # ... which
var tip_hit: Array = []         # the last hit for the hit tip: [by, ability key, seat hit, change]
var notes_card: Control         # Test notes: docs/what-to-test.md on a centred card, scrollable, Close
var settings_card: Control      # Stage 12i: the Settings sheet over the main menu (mockup C): Reduce motion, Show tips again, Test notes (test builds), Done
var settings_sheet: Control     # ... the sheet itself (the panel and its rows), moved as one by its rise and its close
var settings_closing := false   # ... Done was tapped and the sheet is going down: taps on it are ignored
var notes_scroll: ScrollContainer
var notes_list: VBoxContainer   # the notes as drawn: one child a heading, a label, a line or an item (meta "note")
var notes_shown: Array = []     # the items drawn, as notes_items gives them (the tests join them back into the file)
var notes_close_btn: Button
var flash := {}                 # 0.30.0: seat -> what the last ability did to them, shown on their window until the next tap
var flash_line := ""            # ... and its sentence, in the hint space over the rows
var result_seq := 0             # results shown so far (the tests read last_result)
var last_result := ""
var flies: Array = []           # dice to fly once the page is drawn: {from, to, face} ("pot", "tray", "seat<i>")
var seen_supply := -1           # the pot's count at the last redraw (it bumps when it changes)
var seen_purg := -1             # the turn whose Purgatory sequence has played
var touch_n := 0                # Stage 10b4: touches answered (_touch), for the tests
var cost_seen := {}             # Stage 10b4: {turn: turn_count, key: free} of the turn player's free-attack tokens, as last drawn
var cost_line := ""             # ... why one of them changed this draw ("" for none), for the hint
var dim_untargeted := false     # Stage 10b4: an ability with targets is armed on the page being built
var master_falls := 0           # Stage 10b4, quick win 7: falls the Master has played this match (on this screen; not saved)
var seen_watch := -1            # Stage 8b: the turn whose escape roll the Master has risen to watch
var seen_escape := -1           # Stage 8b: the turn whose escape roll's end (laugh, or start and release) has played
var master_rise: Control        # Stage 8b: the Master on the felt (_MasterRise), or null
var pot_chip: Control           # the top bar's pot
var pot_label: Label
var tray: Control               # the active player's dice
var banner: Label               # PURGATORY in the active panel
var pick_sel := ""              # the Sin tapped on the pick screen, not yet taken
var arrivals: Array = []        # round 4: dice taken this turn that the taker rolls from next turn: {seat, from}
var returned := ""              # the pass page's line when a lent die went back at the end of the turn
var take_btn: Button
var final_seen := ""            # the final round's leader and score last written in the match log
var moment_layer: Control       # Stage 11d3: the turn page's moments, over the board and the controls
var awaken_seen := -1           # Stage 11d3: the turn whose awakening has started
var awaken_state := ""          # ... "play" (its sequence), "card" (its card up), "leaving" (the card fading out), "done"
var awaken_closed := false      # ... its card has gone: the redraw after it drops the page as it was (no Quiet crossfade)
var awaken_card: Control        # ... its card (the tests read its words)
var hit_due := {}               # Stage 11d3: seat -> its loss from the ability just shown (_show_result), for the hit
var hit_reveal := {}            # ... the same, kept until a roll still landing has landed (_reveal_now counts them)
var cross_due := {}             # Stage 11d3: {w, pts, turn} when the final round has just started (_final_round)
var cross_hold := false         # ... the top bar's FINAL ROUND waits for the crossing moment
var cross_node: Control         # ... the Master on the felt for it
var escape_end := -1.0          # Stage 11d3: on this page, seconds from its build until the escape has played (-1: none)
var final_open_seen := -1       # Stage 11d3: the turn whose FINAL ROUND opening has played
var free_head := false          # Stage 11d3: an attack went free on this draw: FREE ATTACKS over the hint
var free_key := ""              # ... which
var title: Label             # the page's heading: the hint line on the turn screen, the title of a page
var text: Label              # under the score: the total on its pill or the Purgatory line (the turn screen); the instruction on a page
var total_box: Control       # the turn screen's total as drawn: since Stage 12g the score bar's total with its › (_score_bar)
var buttons: Control         # the page's buttons at the bottom
var safe_l := 0.0              # the safe area's insets, in viewport units (_apply_safe): this whole screen sits inside them,
var safe_t := 0.0              # ... and only the backgrounds and dimmers (bleeds) reach out under the status bar and home bar
var safe_r := 0.0
var safe_b := 0.0
var safe_set := false          # the insets have been applied once (a screen with none is never moved)
var bleeds: Array = []         # the fills that reach the screen's edges
var safe_bars: CanvasLayer     # fake_safe: the unsafe zones in translucent red
var page_top := MARGIN_TOP   # the page's margins inside the safe area
var page_bottom := MARGIN_BOTTOM
var howto: Control           # the How to play card, over everything
var help_btn: Button
var sin_card: Control        # a Sin's two abilities, over everything
var sin_title: Label
var sin_text: Label
var close_btn: Button
var log_card: Control        # the match log, over everything
var log_list: VBoxContainer
var copy_btn: Button
var log_close_btn: Button


func _init() -> void:
	animate = not still and DisplayServer.get_name() != "headless"
	cinzel = FontVariation.new()
	cinzel.base_font = CINZEL_FILE
	# the weight axis by its tag number: Godot ignores the "wght" name as a key, and the font then draws at 400
	var wght := TextServerManager.get_primary_interface().name_to_tag("wght")
	cinzel.variation_opentype = {wght: 600}
	cinzel_bold = FontVariation.new()
	cinzel_bold.base_font = CINZEL_FILE
	cinzel_bold.variation_opentype = {wght: 700}
	garamond = FontVariation.new()
	garamond.base_font = GARAMOND_FILE
	garamond_bold = FontVariation.new()   # Stage 10d2: the Hubris odds' emphasis only (docs/layout-v2.md, type rules)
	garamond_bold.base_font = GARAMOND_FILE
	garamond_bold.variation_opentype = {wght: 700}
	pop_font = cinzel_bold   # THIS TURN's face (above)


func _ready() -> void:
	_load_settings()
	_read_reduce_motion()
	if DisplayServer.get_name() != "headless":
		SinLive.warm()   # Stage 10a: the Sins' stills and rest frames read on a thread from launch, not when first shown
	_build()
	perf = PerfReadout.new()
	perf.host = self
	add_child(perf)
	perf.set_on(perf_setting)
	resized.connect(func(): if s != null: _refresh())
	resized.connect(_place_bars)
	get_viewport().size_changed.connect(_apply_safe)
	if get_parent() is Control:
		get_parent().resized.connect(_apply_safe)   # a holder that changes shape (a split window, the tests) is a resize too
	_apply_safe()
	_apply_safe.call_deferred()   # a phone may report its safe area only once the window is up
	new_match()
	if menu_first:
		main_menu.visible = true
		_refresh()


func new_match(chosen: Array = [], card := true, was_picked := false) -> void:
	tip_turns = {}   # 0.38.0d part 8: the turns tips showed in belong to the match they showed in
	tip_last_turn = -1
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	# Fixed Sins (tests, screenshots) are used seat by seat; with too few for the table they are dealt at random.
	var fixed: Array = sins.slice(0, seats) if sins.size() >= seats else []
	if chosen.size() == seats:
		fixed = chosen
	var over: Dictionary = rules_over.duplicate()
	over["seats"] = seats
	s = Rules.new_match(Config.merged(over), rng, fixed)
	for i in cpu_seats:
		if i < s.seats.size():
			s.seats[i].cpu = true   # Stage 13b: the CPUs keep their seats (Restart)
	fresh = true
	panels = []
	last_r = {}
	master_falls = 0
	cost_seen = {}
	awaken_seen = -1
	awaken_state = ""
	hit_due = {}
	hit_reveal = {}
	cross_due = {}
	cross_hold = false
	final_open_seen = -1
	log = MatchLog.new()
	picked = was_picked or (chosen.size() == seats and card)
	_log_header(picked)
	shares = []
	copied = ""
	final_seen = ""
	seen_points = []
	seen_rolls = []
	for t in counting.values():
		if t.is_valid():
			t.kill()
	counting = {}
	news = []
	for i in seats:
		shares.append(["", 0])
		news.append([])
	view = "handover"
	note = ""
	event = ""
	act = {}
	picking = false
	picks = []
	swap_refused = []
	howto.visible = card and chosen.size() != seats
	dealt = not howto.visible
	sin_card.visible = false
	seat_card.visible = false
	ledger_card.visible = false
	log_card.visible = false
	game_menu.visible = false
	confirm_card.visible = false
	rules_page.visible = false
	_refresh()


# ---- save and resume (Stage 10b part 2; Ben's card, 2026-12-08: "Save and resume (Rec.)"; ui/match_save.gd)

## A match is under way here: the Sins are dealt or picked and it has not ended.
func match_under_way() -> bool:
	return s != null and dealt and not picking and s.phase != Rules.OVER


## Saves the match under way (after each turn, and when the app goes to the background). Nothing on a screen that does
## not save (tests, tools) or with no match under way, so an unplayed fresh table never replaces a saved match.
func save_now() -> void:
	if practice != null:
		return   # Stage 10e: the practice keeps its own save (ui/practice.gd); a saved real match is never touched by it
	if saves and match_under_way():
		MatchSave.write(self)


## The match here has ended or been left: its save goes. Not for a table that was never dealt (Sin selection after a
## launch), so a saved match stays until a match is played over it or left.
func save_clear() -> void:
	if practice != null:
		return   # Stage 10e: as save_now
	if saves and dealt:
		MatchSave.clear()


## A saved match that can be continued (the file is there and passes MatchSave.read's checks).
func can_continue() -> bool:
	return not MatchSave.read(self).is_empty()


## Continue: the saved match, at the turn it was saved on, on the turn player's pass page. Returns false,
## changing nothing, if there is no saved match or it is old or broken (MatchSave.read logs which).
## Stage 13d: a match with CPU seats gets them back (cpu_seats from each seat's saved kind) and has no pass page when the
## turn is a CPU's or only one person plays (the pass page is only between two people); on a CPU's turn
## ui/cpu_play.gd picks the turn up where its state stands (CpuPlay.resume).
func continue_match() -> bool:
	var got := MatchSave.read(self)
	if got.is_empty():
		return false
	var sc: Dictionary = got.screen
	seats = sc.seats
	var st = got.state
	cpu_seats = []
	for i in st.seats.size():
		if st.seats[i].cpu:
			cpu_seats.append(i)
	_keep_log()
	new_match(st.seats.map(func(q): return q.sin), false)   # every passing piece of the screen back to a new match's
	st.cfg = s.cfg
	st.rng = rng
	if rng is RandomNumberGenerator and got.rng.size() == 2:
		rng.seed = got.rng[0]
		rng.state = got.rng[1]   # after the seed: setting the seed resets the state
	s = st
	log = got.log
	for k in MatchSave.SCREEN:
		set(k, sc[k])
	dealt = true
	# what was already shown on that turn is not played again: the fall, the Master's watch and the escape
	seen_purg = s.turn_count
	seen_watch = s.turn_count
	seen_escape = s.turn_count
	# Stage 12j (Ben's card after 12i, "Show it as it was (Rec.)"): a turn already rolled is shown as it was after the pass
	# page, with no turn start and no fade in (_on_ready, _turn_start); a turn not yet rolled starts as any turn does
	resume_as_was = s.turn_count if s.phase != Rules.FATE else -1
	flies = []
	view = "handover"
	main_menu.visible = false
	if not cpu_seats.is_empty():
		_ensure_cpu_play()
		cpu_play.sparked_turn = -1   # the node outlives a match: a turn number from an earlier one must not stand here
		var people: int = s.seats.filter(func(q): return not q.cpu).size()
		if s.seats[s.turn].cpu or people < 2:
			_on_ready()
			if cpu_turn():
				cpu_play.resume()
			return true
	_refresh()
	return true


# ---- the match log

## A move by a seat, with what it did to that seat's points since before. snap: every seat's points before the move;
## any other player whose points changed goes in the same bracket.
func _log(seat: int, words: String, before: int, snap := []) -> void:
	log.add(s.round_number, who(seat), words, s.seats[seat].points - before, s.seats[seat].points, _others_changed(seat, snap))


## [[name, change, total], ...] for each seat but this one whose points differ from snap.
func _others_changed(seat: int, snap: Array) -> Array:
	var out := []
	for i in snap.size():
		if i != seat and s.seats[i].points != snap[i]:
			out.append([seat_name(i), s.seats[i].points - snap[i], s.seats[i].points])
	return out


## Every seat's points now.
func _points() -> Array:
	return s.seats.map(func(q): return q.points)


## The log's first line: "Sinners' Gambit 0.25.0, 4 players, Sins picked: P1 Wrath, P2 Lust, P3 Gluttony, P4 Pride".
func _log_header(picked: bool) -> void:
	var names := []
	for i in s.seats.size():
		names.append("%s %s" % [seat_tag(i), sin_name(i) if s.seats[i].sin != "" else "no Sin"])
	log.header = "Sinners’ Gambit %s, %d players, Sins %s: %s" % [Version.VERSION, s.seats.size(), "picked" if picked else "dealt", ", ".join(names)]


## An ability changed what this roll scored: count it, show it beside the score, and return the words for the log.
func _share(seat: int, key: String, points: int, unscored := 0) -> String:
	var words := "%s %s" % [SHARE_NAMES[key], MatchLog.signed(points)]
	shares[seat] = [words, unscored]
	log.count(seat, Sins.ability_name(key), points)
	return ", " + words


## The settled roll of the player whose turn it is. whisper: what Lust's swap added to it (null: no swap).
func _log_roll(r: Dictionary, whisper = null) -> void:
	var seat: int = s.turn
	var cfg: Dictionary = s.cfg
	var words := MatchLog.ROLLED + "%s, scored %d" % [faces_text(r.faces), r.scored]
	var low := Rules.lows(cfg, r.faces)
	if whisper != null:
		words += _share(seat, "whisper", whisper)
	if r.get("glance", 0) > 0:
		words += _share(seat, "glance", 0 if r.purgatory else Rules.face_score(cfg, r.glance))
	# 0.38.0c (audit row 1): the Hubris words say what happened, with the number to beat; the totals keep counting what
	# Hubris added (+80) or took (the dice's worth), as before
	if r.get("hubris", "") == "won":
		_share(seat, "hubris", r.scored - Rules.score(cfg, r.faces))
		words += ", Hubris %s: beat %d" % [MatchLog.signed(r.scored - Rules.score(cfg, r.faces)), int(r.beat)]
	elif r.get("hubris", "") == "lost":
		_share(seat, "hubris", -Rules.score(cfg, r.faces))
		words += ", Hubris failed: %d to beat" % int(r.beat)
	if r.get("drip", false):
		words += _share(seat, "drip", int(cfg.drip_gain), int(cfg.drip_gain))
	# Stage 12j (POLISH.md, 0.36.0 play): a die Charm took scores for Charm in the totals, as Glance's and Whisper's
	# gains do; Stage 13a (Ben's card "Credit them too (Rec.)"): so does a die Vengeful Strike or Cut a Deal took. Each
	# use (and cost) was counted when the ability was used, so this adds no use. Only Charm's roll entry names its die.
	var taken := _taken_scored(r, seat)
	for via in taken:
		log.credit(seat, Sins.ability_name(via), int(taken[via]))
	if taken.has("charm"):
		words += ", Charm’s die %s" % MatchLog.signed(int(taken.charm))
	if r.get("aura", false):
		words += ", Lethargic Aura (one die rolled twice, the lower kept)"
	if r.escaped:
		words += ", out of Purgatory"
	elif r.purgatory and not Rules.falls(cfg, r.faces):
		words += ", stays in Purgatory"
	elif r.purgatory:
		words += ", %d of %d low, " % [low, r.faces.size()] + MatchLog.FELL
	_log(seat, words, roll_before - _tribute_on(r, seat))
	_tribute_show(r.get("tribute", {}), seat, _roll_gain_name(r))


## What the dice taken from other players scored in this roll, by the ability that took them ({"charm": 60}; {} for
## none rolled): they are the last of the roll's own dice (before a Glance's copied die), in the order of s.loans, as the
## seat's row rings them (_rival_die); 0 in Purgatory. A loan with no ability named (an old save) is not counted.
func _taken_scored(r: Dictionary, seat: int) -> Dictionary:
	var rolled := []
	for l in s.loans:
		if int(l.taker) == seat and l.get("rolled", false):
			rolled.append(str(l.get("via", "")))
	var out := {}
	var faces: Array = r.faces
	var end: int = faces.size() - (1 if int(r.get("glance", 0)) > 0 else 0)
	for k in rolled.size():
		var via: String = rolled[k]
		if via == "":
			continue
		var j: int = end - rolled.size() + k
		var got := 0
		if not r.purgatory and j >= 0 and j < faces.size():
			got = Rules.face_score(s.cfg, int(faces[j]))
		out[via] = int(out.get(via, 0)) + got
	return out


## What Tribute paid this seat out of a result ({seat, gain}), or 0: so a log line's change is the seat's own.
func _tribute_on(r: Dictionary, seat: int) -> int:
	var t: Dictionary = r.get("tribute", {})
	return int(t.gain) if not t.is_empty() and int(t.seat) == seat else 0


## The roll's ability gains Tribute was paid on, in words: "Slow Drip", "Hubris and Green-Eyed Glance".
func _roll_gain_name(r: Dictionary) -> String:
	var parts := []
	if r.get("hubris", "") == "won":
		parts.append(Sins.ability_name("hubris"))
	if r.get("drip", false):
		parts.append(Sins.ability_name("drip"))
	if r.get("glance", 0) > 0:
		parts.append(Sins.ability_name("glance"))
	return " and ".join(parts)


## Tribute paid Greed (Stage 11d1): t is {seat, gain} from the rules ({} for none); from: the seat whose ability gained;
## what: that ability's name. Greed's plate flashes, Greed hears of it, and it goes in the log and Greed's totals.
func _tribute_show(t: Dictionary, from: int, what: String) -> void:
	if t.is_empty():
		return
	var g: int = int(t.seat)
	var gain: int = int(t.gain)
	var bit := "Tribute +%d" % gain
	flash[g] = bit if not flash.has(g) else str(flash[g]) + " · " + bit
	_news(g, {"by": from, "you": "Tribute from %s’s %s" % [seat_name(from), what], "they": "Tribute from %s’s %s" % [seat_name(from), what],
		"tag_you": "Tribute from %s’s %s" % [seat_tag(from), what], "change": "+%d" % gain})
	log.add(s.round_number, who(g), "Tribute: gained %d from %s’s %s" % [gain, seat_name(from), what], gain, s.seats[g].points)
	log.count(g, Sins.ability_name("tribute"), gain)


func _on_log() -> void:
	shown_log = log
	log_card.visible = true
	_raise(log_card)
	copy_words = "Copy log"
	_refresh()


## The last finished or abandoned match's log, from the main menu or Sin selection.
func _on_last_log() -> void:
	if last_log == null:
		return
	shown_log = last_log
	log_card.visible = true
	_raise(log_card)
	copy_words = "Copy log"
	_refresh()


## Keep this match's log as the last match's, if anything happened: at the end of a match, and on leaving one.
func _keep_log() -> void:
	if log.entries.is_empty() or practice != null:
		return   # Stage 10e: the practice's log is not a match's: Last match keeps the real one
	last_log = log
	last_names = []
	last_points = []
	for i in s.seats.size():
		last_names.append(who(i))
		last_points.append(s.seats[i].points)


## A card drawn above the others (the log over the main menu, How to play over the Menu).
func _raise(card: Control) -> void:
	move_child(card, get_child_count() - 1)


func _on_close_log() -> void:
	log_card.visible = false
	_refresh()


## The whole match as plain text, to the clipboard.
func _on_copy_log() -> void:
	var names := []
	var points := []
	for i in s.seats.size():
		names.append(who(i))
		points.append(s.seats[i].points)
	var lg = log
	if shown_log != null and shown_log != log:
		lg = shown_log
		names = last_names
		points = last_points
	copied = lg.copy_text(names, points)
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(copied)
		copy_words = "Copied"
	else:
		copy_words = "No clipboard here"
	if copy_btn != null and is_instance_valid(copy_btn):
		copy_btn.text = copy_words


## Has the player used this ability for this turn? (Spark of Rage: for this round.)
func spent(p, key: String) -> bool:
	return p.used.has(key) or (key == "spark" and p.spark_used)


# ---- names and sentences

func seat_name(i: int) -> String:
	var n: String = str(player_names[i]).strip_edges() if i >= 0 and i < player_names.size() else ""
	return n if n != "" else "Player %d" % (i + 1)


## The short tag where "P1" is used: a typed name's first 3 letters in capitals, else Pn. When two players' tags would
## match, both become 2 letters and the seat number (BE1, BE2; Ben, 2026-11-29).
func seat_tag(i: int) -> String:
	var mine := _tag3(i)
	if mine == "":
		return "P%d" % (i + 1)
	var seats_n: int = s.seats.size() if s != null else player_names.size()
	for j in seats_n:
		if j != i and _tag3(j) == mine:
			return mine.left(2) + str(i + 1)
	return mine


func _tag3(i: int) -> String:
	var n: String = str(player_names[i]).strip_edges().replace(" ", "") if i >= 0 and i < player_names.size() else ""
	return n.left(3).to_upper()


## A name, or words holding one, drawn in Cinzel Bold no wider than max_px (Ben, 2026-11-29): from pts its size steps
## down 1 point at a time until it fits, never under 13, so a name never widens the page or moves anything else.
## c is a Label (its font and size are set) or a Button. Returns true if it fits.
## on_scale: step down only through TYPE_SCALE's sizes (0.38.0c: fault 11's clear room stepped the Hubris card's Roll
## from 16 to 14, a sixth size on that screen; docs/layout-v2.md "Type": at most five sizes, from 13, 16, 20, 24, 40, 56).
const TYPE_SCALE := [56.0, 40.0, 24.0, 20.0, 16.0, 13.0]


func _fit_name(c: Control, pts: float, max_px: float, on_scale := false) -> bool:
	var words: String = c.text.to_upper() if c is Label and (c as Label).uppercase else c.text
	var p := pts
	while p > 13.0 and _cinzel_w(words, p) > max_px:
		if on_scale:
			var below: Array = TYPE_SCALE.filter(func(z): return z < p)
			p = below[0] if not below.is_empty() else 13.0
		else:
			p -= 1.0
	var fs := fpx(p)
	if c is Label:
		c.add_theme_font_override("font", _tight(cinzel_bold, fs, 0.2, 0.25))
	else:
		c.add_theme_font_override("font", cinzel_bold)
	c.add_theme_font_size_override("font_size", fs)
	c.set_meta("name_max_px", max_px)
	return _cinzel_w(words, p) <= max_px


func _cinzel_w(words: String, p: float) -> float:
	var w := 0.0
	for ln in words.split("\n"):
		w = maxf(w, cinzel_bold.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(p)).x)
	return w


func sin_name(i: int) -> String:
	return str(s.seats[i].sin).capitalize()


## Stage 13b (Ben, 2026-12-13: "With exactly one human at the table, the screen says 'you' for them"): the one seat not
## played by a CPU, or -1 (no CPU, or two or more people: then the screen keeps seat names). The log keeps them always.
func lone_human() -> int:
	if s == null:
		return -1
	var h := -1
	for i in s.seats.size():
		if not s.seats[i].cpu:
			if h >= 0:
				return -1
			h = i
	return h


## 0.38.0c (audit row 6, requirement 142: "you" means the player whose turn it is): the seat a sentence calls "you": the
## turn player when a person plays it; on a CPU's turn the one person at a CPU table (Stage 13b); else -1 (a CPU's turn
## with two or more people: every seat is named). Tags keep PN (tag_to: the lone human only, Stage 13b).
func you_seat() -> int:
	if s == null:
		return -1
	# the match over: no one's turn (the win page names every seat, as before; the lone human stays "you")
	if s.phase != Rules.OVER and s.turn >= 0 and s.turn < s.seats.size() and not s.seats[s.turn].cpu:
		return s.turn
	return lone_human()


## A seat named on screen: "you" (cap: "You") for you_seat, else its name.
func name_to(i: int, cap := false) -> String:
	if i >= 0 and i == you_seat():
		return "You" if cap else "you"
	return seat_name(i)


## A seat's possessive on screen: "your" (cap: "Your") for you_seat, else "Player 4's".
func poss_to(i: int, cap := false) -> String:
	if i >= 0 and i == you_seat():
		return "Your" if cap else "your"
	return seat_name(i) + "’s"


## A seat's short tag on screen: "you" for the one human at a CPU table, else seat_tag ("P4").
func tag_to(i: int) -> String:
	return "you" if i >= 0 and i == lone_human() else seat_tag(i)


## "Player 1 (Wrath)".
func who(i: int) -> String:
	if s.seats[i].sin == "":
		return seat_name(i)
	return "%s (%s)" % [seat_name(i), sin_name(i)]


## The dice a seat will have on its next turn, as far as is already decided: a die it holds on loan that is not fresh
## with 1 turn left goes back at the end of this turn, and a die it lent that is not fresh with 1 turn left comes home
## at the end of the taker's turn, which comes first (game/rules.gd, pass_turn). Dice taken from it before then
## (Strike, Deal or Charm on another's turn) cannot be known yet.
func next_dice(i: int) -> int:
	var n: int = s.seats[i].dice
	for l in s.loans:
		if l.fresh or int(l.left) > 1:
			continue
		if l.taker == i:
			n -= 1
		elif l.owner == i:
			n += 1
	return n


func dice_text(n: int) -> String:
	return "1 die" if n == 1 else "%d dice" % n


## The swaps Whisper of Desire refuses this seat now because they would be what takes them to the goal, as [gave, got]
## faces, each pair once. copy: through Jealous Grasp, after scoring.
func refused_swaps(seat: int, copy: bool) -> Array:
	var out := []
	for pr in Rules.whisper_pairs(s, seat):
		var pair := [s.seats[seat].last_roll[pr[0]], s.seats[pr[1]].last_roll[pr[2]]]
		if not out.has(pair) and Rules.whisper_crosses(s, seat, pair[0], pair[1], copy):
			out.append(pair)
	return out


## Refused swaps go in the match log, and come back as a sentence for the screen ("" if there were none).
## total: the seat's points before the roll or the copy.
func _log_refused(seat: int, pairs: Array, total: int) -> String:
	if pairs.is_empty():
		return ""
	# one part a die given, with every die it was refused for: "a 2 for a 6 or 5"
	var by_gave := {}
	for p in pairs:
		if not by_gave.has(p[0]):
			by_gave[p[0]] = []
		by_gave[p[0]].append(str(p[1]))
	var parts := []
	for gave in by_gave:
		parts.append("a %d for a %s" % [gave, " or ".join(by_gave[gave])])
	log.add(s.round_number, who(seat), "Whisper of Desire refused: %s. %s" % ["; ".join(parts), Rules.whisper_cross_text(s.cfg)], 0, total)
	return " Whisper of Desire refused some swaps. %s" % Rules.whisper_cross_text(s.cfg)


func faces_text(faces: Array) -> String:
	return ", ".join(faces.map(func(f): return str(f)))


## What the roll did, in words.
func roll_note(r: Dictionary) -> String:
	var faces := faces_text(r.faces)
	var low := Rules.lows(s.cfg, r.faces)
	var out := ""
	if r.escaped:
		out = "You rolled %s. %s showing 1,\u00a02\u00a0or\u00a03: you are out of Purgatory, and the roll scores %d." % [faces, dice_text(low).capitalize(), r.scored]
	elif r.purgatory and not Rules.falls(s.cfg, r.faces):
		out = "You rolled %s. No die showing 1,\u00a02\u00a0or\u00a03: you need one. You stay in Purgatory and score nothing." % faces
	elif r.purgatory and s.seats[s.turn].points >= int(s.cfg.win):
		out = "You rolled %s. %s: Purgatory. You score 0 and your turn ends. You cannot win while in Purgatory." % [faces, fall_words(low, r.faces.size())]
	elif r.purgatory:
		out = "You rolled %s. %s: Purgatory. You score 0 and your turn ends. No buying or abilities until you are out." % [faces, fall_words(low, r.faces.size())]
	else:
		out = "You rolled %s and scored %d." % [faces, r.scored]
	if r.get("glance", 0) > 0:
		out += " Green-Eyed Glance: the last die is the copied %d, not rolled." % r.glance
	if r.get("aura", false):
		out += " Lethargic Aura: your first die was rolled twice and the lower kept."
	if r.get("hubris", "") == "won":
		out += " Hubris: it beat %d, so the score includes %d more." % [r.beat, int(s.cfg.hubris_win_add)]
	elif r.get("hubris", "") == "lost":
		out += " Hubris: it did not beat %d, so the roll scores 0." % r.beat
	if r.get("drip", false):
		out += " Slow Drip: under %d, so %d more." % [int(s.cfg.drip_under), int(s.cfg.drip_gain)]
	return out


## 0.38.0c (audit rows 1 and 15): the hint's line after a roll that did more than score: a Hubris won or failed, a fall
## into Purgatory, a roll that stays there, an escape; "" for a plain roll (the hint then says the next step). The turn
## player is "you" where name_to says so, else named.
func roll_line(r: Dictionary) -> String:
	var t: int = s.turn
	var bits: Array = []
	if int(r.get("glance", 0)) > 0 and not glance_from.is_empty():
		# Glance's result line went with the roll's tap (_on_roll clears the flash): the roll's line says it, past tense
		var seen: int = int(glance_from[1])
		if int(r.glance) < seen:
			bits.append("%s die copied %s %d, one pip less: %d." % [poss_to(t, true), poss_to(int(glance_from[0])), seen, int(r.glance)])
		else:
			bits.append("%s die copied %s %d." % [poss_to(t, true), poss_to(int(glance_from[0])), seen])
	if r.get("hubris", "") == "won":
		bits.append("%s Hubris beat %d: %s." % [poss_to(t, true), int(r.beat), _signed_line(int(s.cfg.hubris_win_add))])
	elif r.get("hubris", "") == "lost":
		bits.append("%s Hubris failed: %d to beat. This roll scores 0." % [poss_to(t, true), int(r.beat)])
	if r.get("escaped", false):
		bits.append("%s out of Purgatory." % _is_to(t))
	elif r.get("purgatory", false):
		bits.append(purg_line(t, not Rules.falls(s.cfg, r.faces)))
	return " ".join(bits)


var glance_from: Array = []   # 0.38.0c: [seat, face] Glance copied on this roll, or [] (roll_line)


## "You’re" for the seat name_to calls you, else "Player 3 is".
func _is_to(i: int) -> String:
	return "You’re" if name_to(i, true) == "You" else "%s is" % name_to(i, true)


## The Purgatory line (0.38.0c, audit row 15; it was "All low. Next turn, one 1, 2 or 3 gets you out."): a fall says so,
## a roll that stays in says so, and what gets the player out. A CPU's is the first sentence only.
func purg_line(i: int, still: bool) -> String:
	var head: String = ("%s still in Purgatory." % _is_to(i)) if still else ("%s into Purgatory." % (name_to(i, true) + " fell"))
	if name_to(i, true) != "You":
		return head
	return head + " Next turn, roll at least one 1,\u00a02\u00a0or\u00a03 to get out."   # "1, 2 or 3" kept on one line (D4)


## The 70% fall in words (Stage 11d1): "Every die shows 1, 2 or 3" when all of them do, else "3 of your 4 dice show 1, 2
## or 3".
static func fall_words(low: int, n: int) -> String:
	if low >= n:
		return "Every die shows 1,\u00a02\u00a0or\u00a03"
	return "%d of your %d dice show 1,\u00a02\u00a0or\u00a03" % [low, n]


## Who did what to whom, from what Rules.use returned. key: the ability (a copy passes the copied one).
func event_line(r: Dictionary, key := "") -> String:
	if key == "":
		key = r.key
	var me := who(r.by)
	var ab := Sins.ability_name(key)
	var t: String = seat_name(r.target) if r.has("target") else ""
	var out := ""
	match key:
		"spark":
			out = "%s used %s on %s: a %d was rerolled and came up %d." % [me, ab, t, r.was, r.face]
			var change: int = r.change - r.lost
			if change < 0:
				out += " %s lost %d." % [t, -change]
			elif change > 0:
				out += " %s gained %d." % [t, change]
		"strike":
			if r.choice == "die":
				out = "%s used %s on %s, who chose to lend a die %s." % [me, ab, t, loan_words(int(s.cfg.strike_rounds), "their")]
			else:
				out = "%s used %s on %s, who chose to lose points: %d lost." % [me, ab, t, r.paid]
		"deal":
			if r.choice == "die":
				out = "%s used %s on %s, who chose to lend a die %s." % [me, ab, t, loan_words(int(s.cfg.deal_rounds), "their")]
			else:
				out = "%s used %s on %s, who chose to pay %d." % [me, ab, t, r.paid]
		"whisper":
			out = "%s used %s on %s: swapped a %d for their %d." % [me, ab, t, r.gave, r.got]
			if int(r.get("paid", 0)) > 0:
				out += " It cost %d, on a roll that would fall%s." % [int(r.paid), "" if r.get("saved", false) else ", and did not save it"]
		"charm":
			out = "%s used %s on %s, who lends a die %s." % [me, ab, t, loan_words(int(s.cfg.charm_rounds), "their")]
		"glance":
			out = "%s used %s: one die of the next roll is not rolled and shows %d, copied from %s." % [me, ab, r.face, t]
		"grasp":
			out = "%s paid for %s. %s" % [me, ab, event_line(r, r.copied)]
		"hubris":
			out = "%s declared %s: beat %d and the roll scores %d more; fail and it is 0." % [me, ab, r.beat, int(s.cfg.hubris_win_add)]
		"superiority":
			out = "%s armed %s: the first player to target them before their next turn loses %d." % [me, ab, int(s.cfg.superiority_loss)]
		"feast":
			out = "%s used %s: a %d left the game for %d points." % [me, ab, r.face, r.gain]
		"bite":
			out = "%s used %s on %s: stole %d." % [me, ab, t, r.stolen]
		"aura":
			out = "%s used %s on %s: on their next roll one die is rolled twice and the lower kept." % [me, ab, t]
		"drip":
			out = "%s copied %s: %d more." % [me, ab, r.gain]
	for p in r.get("superiority", []):
		out += " Superiority: %s lost %d for targeting %s." % [seat_name(r.by), int(s.cfg.superiority_loss), seat_name(p)]
	return out


## The ability whose choices are being asked for: the copied one under Jealous Grasp.
func act_key() -> String:
	return str(act.args.get("key", "grasp")) if act.key == "grasp" else str(act.key)


## The choices so far, as Rules.block and Rules.use take them.
func act_args(more := {}) -> Dictionary:
	var a: Dictionary = act.args.duplicate()
	a.merge(more, true)
	if act.by != s.turn:
		a["by"] = act.by
	return a


# ---- taps

func _on_ready() -> void:
	returned = ""
	turn_start_due = true   # the turn start plays on the page this builds (_turn_start)
	if resume_as_was == s.turn_count:
		# Stage 12j: Continue on a turn already rolled: the page comes up as it was, in its first frame (no turn start,
		# no fade in; the roll is not cast or revealed again, as seen_rolls has no earlier roll to land from: _pop_dice)
		turn_start_due = false
		view_as_was = true
	resume_as_was = -1
	if news.size() > s.turn:
		news[s.turn] = []   # seen: the list starts again from this turn
	view = "turn"
	fresh = false
	_refresh()


## Stage 13d2: how many people play, chosen on setup before the first turn: a new 4-seat table, the people in the first
## seats (their name fields), CPUs in the rest ("Player N · CPU").
func _on_people(n: int) -> void:
	if not fresh or not PEOPLE_CHOICES.has(n):
		return
	seats = 4
	people = n
	new_match()


## The people on setup: the first this many seats (people, at most the table's seats; at least 1).
func setup_people() -> int:
	return clampi(people, 1, seats)


## Stage 13d2: the seats setup gives the CPUs (every seat after the people's), set as the match starts (Deal them out,
## the last person's pick). A CPU's seat takes no typed name (a name left there from a bigger count of people goes).
func _seat_cpus() -> void:
	cpu_seats = []
	for i in range(setup_people(), seats):
		cpu_seats.append(i)
		if i < player_names.size():
			player_names[i] = ""


## The people at the table now (its seats not played by a CPU).
func people_now() -> int:
	return s.seats.filter(func(q): return not q.cpu).size() if s != null else 0


## Stage 13d2: a match with CPU seats, just dealt (setup, Restart, start_cpu_match): it counts as dealt (it saves), the
## CPU player is made, and with one person (or open_now) the first turn opens at once: the pass page is only between
## two people (as _on_pass_turn and continue_match).
func _open_cpu_match(open_now := false) -> void:
	if cpu_seats.is_empty():
		return
	dealt = true
	picking = false
	_ensure_cpu_play()
	cpu_play.sparked_turn = -1   # the node outlives a match: a turn number from an earlier one must not stand here
	if open_now or people_now() < 2:
		_on_ready()


func _on_help(from := "setup") -> void:
	rules_from = from
	rules_i = 0
	rules_page.visible = true
	_raise(rules_page)
	_refresh()


## How to play's Done: back where it was opened (the Menu opens again if it came from there).
func _on_rules_done() -> void:
	rules_page.visible = false
	if rules_from == "menu":
		game_menu.visible = true
		_raise(game_menu)
	_refresh()


## The next or the last card (a tap, a swipe, Next or Back).
func _on_rules_step(d: int) -> void:
	rules_i = clampi(rules_i + d, 0, HOWTO.size() - 1)
	_refresh()


## A tap on the card turns to the next one; a swipe left or right turns to the next or the last.
var rules_press := Vector2.INF


func _on_rules_card_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		rules_press = ev.position
		return
	if rules_press == Vector2.INF:
		return
	var dx: float = ev.position.x - rules_press.x
	rules_press = Vector2.INF
	if dx < -px(40):
		_on_rules_step(1)
	elif dx > px(40):
		_on_rules_step(-1)
	elif rules_i < HOWTO.size() - 1:
		_on_rules_step(1)


# ---- menus (0.27.0)

func _on_menu() -> void:
	game_menu.visible = true
	_raise(game_menu)
	_refresh()


## Test notes: the card over whatever is on screen; nothing in the match changes.
func _on_notes() -> void:
	notes_card.visible = true
	_raise(notes_card)
	_refresh()


func _on_notes_close() -> void:
	notes_card.visible = false
	_refresh()


## The notes as the build carries them.
static func notes_words() -> String:
	var t := FileAccess.get_file_as_string(NOTES_FILE).strip_edges()
	return t if t != "" else "No test notes in this build."


const NOTES_LEAD_MAX := 28   # an item's lead phrase (the words before its first ": ") is at most this long, else it has none


## The notes file's shape (Ben, 2026-12-06: "better formatting for the test notes. It's a big wall of text right now").
## The file stays plain text, because it is also TestFlight's What to Test; the card draws its structure:
## - the first line: the heading (the version and the devices);
## - a line ending in ":" : a section label ("Sin pick:");
## - a line starting "- " : an item; a short phrase before its first ": " is its lead ("Greed: check ...");
## - any other line: a sentence. Empty lines are only spacing.
## Returns one {kind: head | label | item | line, lead, words} a line.
static func notes_items(text: String) -> Array:
	var out := []
	for raw in text.split("\n"):
		var ln: String = raw.strip_edges()
		if ln == "":
			continue
		if out.is_empty():
			out.append({"kind": "head", "lead": "", "words": ln})
		elif ln.begins_with("- "):
			var body: String = ln.substr(2).strip_edges()
			var at: int = body.find(": ")
			if at > 0 and at <= NOTES_LEAD_MAX:
				out.append({"kind": "item", "lead": body.substr(0, at), "words": body.substr(at + 2).strip_edges()})
			else:
				out.append({"kind": "item", "lead": "", "words": body})
		elif ln.ends_with(":"):
			out.append({"kind": "label", "lead": "", "words": ln.substr(0, ln.length() - 1)})
		else:
			out.append({"kind": "line", "lead": "", "words": ln})
	return out


## iPhone Duo plan step 1 (build/main_screen/duo/duo_plan_s25.md; Ben's card "First section (Recommended)", 2026-12-19):
## the screen this build runs on, the first section of the Test notes card, so Ben can read the Duo's real numbers on
## his own phone (Apple publishes no point sizes or safe areas for it). Test builds only. The live values are the ones
## safe_insets() and screen_points() use: the window in pixels, the screen's scale, the display's safe rect in pixels.
func screen_now_rows() -> Array:
	if not test_notes:
		return []
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]   # a test stand-in: the device at 3 px a point, its insets from DEVICES
		return screen_rows(Vector2(d.w, d.h) * 3.0, 3.0, Rect2(d.l * 3.0, d.t * 3.0, (d.w - d.l - d.r) * 3.0, (d.h - d.t - d.b) * 3.0))
	var win := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area()) if OS.has_feature("mobile") else Rect2(Vector2.ZERO, win)
	return screen_rows(win, DisplayServer.screen_get_scale(), safe)


## The readout's rows (notes_items' shape, marked "screen"): the size in points (pixels over the scale) with the pixels
## and the scale beside it, and the safe area's insets in points. Points to one decimal where they are not whole.
static func screen_rows(px_size: Vector2, scale: float, safe_px: Rect2) -> Array:
	var sc: float = scale if scale > 0.0 else 1.0
	var k: String = String.num(sc, 2)
	if not k.contains("."):
		k += ".0"
	var pt := func(v: float) -> String:
		var r: float = snappedf(v / sc, 0.1)
		return str(int(round(r))) if is_equal_approx(r, round(r)) else String.num(r, 1)
	var size_w := "%s × %s points (%d × %d pixels, %s per point)" % [pt.call(px_size.x), pt.call(px_size.y), int(round(px_size.x)), int(round(px_size.y)), k]
	var safe_w := "Top %s, bottom %s, left %s, right %s points." % [pt.call(maxf(0.0, safe_px.position.y)), pt.call(maxf(0.0, px_size.y - safe_px.end.y)),
		pt.call(maxf(0.0, safe_px.position.x)), pt.call(maxf(0.0, px_size.x - safe_px.end.x))]
	return [
		{"kind": "label", "lead": "", "words": "This screen", "screen": true},
		{"kind": "item", "lead": "Size", "words": size_w, "screen": true},
		{"kind": "item", "lead": "Safe area", "words": safe_w, "screen": true},
	]


## Settings' Reduce motion switch (the in-match Menu's until Stage 12i): flips the game's own setting, saves it, and holds
## or frees the motion at once.
func _on_menu_motion() -> void:
	set_reduce_setting(not reduce_setting)
	_refresh()   # the sheet is filled again with the switch's new state, and what is under it takes the holds


func set_reduce_setting(on: bool) -> void:
	reduce_setting = on
	var c := ConfigFile.new()
	c.load(settings_path)   # keep anything else in it
	c.set_value("motion", "reduce", on)
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])
	_read_reduce_motion()
	_room_sync()


func _load_settings() -> void:
	var c := ConfigFile.new()
	var ok: bool = c.load(settings_path) == OK
	reduce_setting = ok and bool(c.get_value("motion", "reduce", false))
	perf_setting = ok and bool(c.get_value("debug", "perf_readout", false))
	tips_seen = {}
	for k in TIPS:
		if ok and bool(c.get_value("prompts", k, false)):
			tips_seen[k] = true


## Stage 10a: the Test notes card's switch for the performance readout (PerfReadout): saved, and on or off at once.
func set_perf_setting(on: bool) -> void:
	perf_setting = on
	var c := ConfigFile.new()
	c.load(settings_path)   # keep anything else in it
	c.set_value("debug", "perf_readout", on)
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])
	if perf != null:
		perf.set_on(on)


func _on_notes_perf() -> void:
	set_perf_setting(not perf_setting)
	_refresh()   # the card is filled again with the switch's new state


## The screen the player is on, in a word, for the readout's worst frame.
func perf_where() -> String:
	for pair in [[notes_card, "notes"], [pick_card, "Sin pick"], [settings_card, "Settings"], [main_menu, "main menu"], [game_menu, "Menu"], [log_card, "log"], [rules_page, "rules"], [sin_card, "Sin card"], [seat_card, "seat card"], [ledger_card, "ledger card"]]:
		if pair[0] != null and pair[0].visible:
			return pair[1]
	if howto != null and howto.visible:
		return "setup"
	return {"handover": "pass", "turn": "turn"}.get(view, view)


func _on_menu_close() -> void:
	game_menu.visible = false
	_refresh()


## Stage 12i: SETTINGS on the main menu opens the Settings sheet.
func _on_settings() -> void:
	settings_closing = false
	# a close cut short (the main menu left while the sheet went down) leaves its fades part way: the sheet starts whole
	settings_card.modulate.a = 1.0
	for c in settings_card.get_children():
		if c.has_meta("bleed"):
			c.modulate.a = 1.0
	settings_card.visible = true
	_raise(settings_card)
	_refresh()


## Done: the sheet goes back down (its dim fades out), then it is gone; with Reduce Motion it fades; still or headless it
## is gone at once. Taps on it are ignored while it goes.
func _on_settings_done() -> void:
	if not settings_card.visible or settings_closing:
		return
	if not animate or settings_sheet == null or not is_instance_valid(settings_sheet):
		settings_card.visible = false
		_refresh()
		return
	settings_closing = true
	var t := settings_card.create_tween().set_parallel(true)
	if reduce_motion:
		t.tween_property(settings_card, "modulate:a", 0.0, SHEET_OUT_S)
	else:
		for c in settings_card.get_children():
			if c.has_meta("bleed"):
				t.tween_property(c, "modulate:a", 0.0, SHEET_OUT_S)
		t.tween_property(settings_sheet, "position:y", settings_sheet.position.y + settings_sheet.size.y, SHEET_OUT_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(func():
		if not settings_closing:
			return   # opened again while it went (the card is shown afresh by _on_settings)
		settings_closing = false
		settings_card.visible = false
		settings_card.modulate.a = 1.0
		for c in settings_card.get_children():
			if c.has_meta("bleed"):
				c.modulate.a = 1.0
		_refresh())


## The sheet comes in: its dim fades in and the sheet rises from the screen's foot by its own height; with Reduce Motion
## the whole card fades in place.
func _sheet_in() -> void:
	settings_card.modulate.a = 1.0
	if reduce_motion or settings_sheet == null or not is_instance_valid(settings_sheet):
		settings_card.modulate.a = 0.0
		settings_card.create_tween().tween_property(settings_card, "modulate:a", 1.0, ANIM_CARD)
		return
	var t := settings_card.create_tween().set_parallel(true)
	for c in settings_card.get_children():
		if c.has_meta("bleed"):
			c.modulate.a = 0.0
			t.tween_property(c, "modulate:a", 1.0, SHEET_IN_S)
	var home_y: float = settings_sheet.position.y
	settings_sheet.position.y = home_y + settings_sheet.size.y
	t.tween_property(settings_sheet, "position:y", home_y, SHEET_IN_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## How to play from the Menu: as the How to play button was.
func _on_menu_rules() -> void:
	game_menu.visible = false
	_on_help("menu")


## How to play from the main menu.
func _on_main_rules() -> void:
	_on_help("main")


## The safe area (status bar, Dynamic Island, home bar, a notch in landscape), in this viewport's units: the
## display's safe rect in screen pixels, scaled by the stretch. Only on a phone or tablet: a desktop's "safe area" is
## its work area, so a desktop gets none (or fake_safe's iPhone).
func safe_insets() -> Array:
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]
		var kd: float = get_parent_area_size().x / float(d.w)   # viewport units a point of this device
		return [d.l * kd, d.t * kd, d.r * kd, d.b * kd]
	if fake_safe:
		var full: Vector2 = get_parent_area_size()
		if full.y < 2.0 * full.x:
			var k_se: float = full.x / 375.0   # a 375x667 pt iPhone SE: the status bar only
			return [0.0, 20.0 * k_se, 0.0, 0.0]
		var k: float = full.x / 393.0   # points of a 393x852 pt iPhone
		return [0.0, 59.0 * k, 0.0, 34.0 * k]
	if not OS.has_feature("mobile"):
		return [0.0, 0.0, 0.0, 0.0]
	var win := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if win.x <= 0 or win.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return [0.0, 0.0, 0.0, 0.0]
	var vp := get_viewport_rect().size
	var kx: float = vp.x / win.x
	var ky: float = vp.y / win.y
	return [maxf(0.0, safe.position.x * kx), maxf(0.0, safe.position.y * ky),
		maxf(0.0, (win.x - safe.end.x) * kx), maxf(0.0, (win.y - safe.end.y) * ky)]


## The one place the safe area is applied: this screen (every page, card and overlay in it) is inset by it, and the
## fills in bleeds reach back out to the screen's edges. Again at every resize and rotation.
func _apply_safe() -> void:
	var ins := safe_insets()
	if not safe_set and ins == [0.0, 0.0, 0.0, 0.0]:
		return   # nothing to keep clear: the screen stays exactly as it is laid out
	if safe_set and ins == [safe_l, safe_t, safe_r, safe_b]:
		return
	safe_set = true
	safe_l = ins[0]
	safe_t = ins[1]
	safe_r = ins[2]
	safe_b = ins[3]
	anchor_left = 0.0
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = safe_l
	offset_top = safe_t
	offset_right = -safe_r
	offset_bottom = -safe_b
	for n in bleeds:
		_set_bleed(n)
	_room_sync()
	_place_bars()


## A fill that reaches the screen's edges from inside the safe area.
func _bleed(n: Control) -> Control:
	n.set_anchors_preset(Control.PRESET_FULL_RECT)
	n.set_meta("bleed", true)
	bleeds.append(n)
	_set_bleed(n)
	return n


func _set_bleed(n: Control) -> void:
	n.offset_left = -safe_l
	n.offset_top = -safe_t
	n.offset_right = safe_r
	n.offset_bottom = safe_b


## A card or dimmer over everything: a plain holder inside the safe area, its fill reaching the screen's edges.
func _overlay(fill: Color) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var r := ColorRect.new()
	r.color = fill
	c.add_child(_bleed(r))
	return c


## Stage 12j: a reading card's overlay (the seat card, the Sin card, the ledger card, the log): as _overlay, but its fill
## is drawn and takes taps everywhere except over the turn page's Menu, which stays lit and live over the card (the
## rule Stage 12f built for the action cards with _CardBlock; here the hole is the Menu's own drawn rect, _menu_hole).
func _reading_overlay(fill: Color) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE   # the dim takes the taps (all but the hole's)
	var r := _HoleDim.new()
	r.fill = fill
	r.hole_of = _menu_hole
	c.add_child(_bleed(r))
	return c


## The Menu a reading card leaves open: the turn page's, mid-match (not on the main menu, the win screen or a page that
## has none); null for none.
func _menu_hole() -> Control:
	if view != "turn" or s == null or s.phase == Rules.OVER or main_menu == null or main_menu.visible:
		return null
	if help_btn == null or not is_instance_valid(help_btn) or not help_btn.is_visible_in_tree():
		return null
	return help_btn


## Stage 12j: while a reading card is the card on top, the turn page's Menu is drawn over it, lit (z_index: drawing only;
## its taps come through the card's _HoleDim); else in its place on the page.
func _menu_over(top: Control) -> void:
	if help_btn == null or not is_instance_valid(help_btn):
		return
	help_btn.z_index = 1 if top in [seat_card, sin_card, ledger_card, log_card] and _menu_hole() != null else 0


## A fill over the whole screen that takes every tap but over a hole (hole_of's Control, where it is drawn), so the
## Control under the hole gets it (the engine asks _has_point before it gives a Control a tap). The fill is drawn whole:
## the Control under the hole is drawn over it (_menu_over).
class _HoleDim extends Control:
	var fill := Color.BLACK
	var hole_of: Callable
	func _hole() -> Rect2:
		var c = hole_of.call() if hole_of.is_valid() else null
		if c == null or not is_instance_valid(c):
			return Rect2()
		return get_global_transform().affine_inverse() * (c as Control).get_global_rect()
	func _has_point(p: Vector2) -> bool:
		return Rect2(Vector2.ZERO, size).has_point(p) and not _hole().has_point(p)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), fill)


## fake_safe: the unsafe zones as translucent red bars over everything.
func _place_bars() -> void:
	if not (fake_safe or fake_device != "") or not is_inside_tree():
		return
	if safe_bars == null:
		safe_bars = CanvasLayer.new()
		safe_bars.layer = 100
		add_child(safe_bars)
		for i in 4:
			var r := ColorRect.new()
			r.color = Color(1, 0, 0, 0.35)
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			safe_bars.add_child(r)
	var g := global_position
	var w := size.x + safe_l + safe_r
	safe_bars.get_child(0).position = Vector2(g.x - safe_l, g.y - safe_t)
	safe_bars.get_child(0).size = Vector2(w, safe_t)
	safe_bars.get_child(1).position = Vector2(g.x - safe_l, g.y + size.y)
	safe_bars.get_child(1).size = Vector2(w, safe_b)
	safe_bars.get_child(2).position = Vector2(g.x - safe_l, g.y - safe_t)
	safe_bars.get_child(2).size = Vector2(safe_l, size.y + safe_t + safe_b)
	safe_bars.get_child(3).position = Vector2(g.x + size.x, g.y - safe_t)
	safe_bars.get_child(3).size = Vector2(safe_r, size.y + safe_t + safe_b)


## The main menu shown again (from a match or a card): its lettering fades in (the room under it stays as it is; the
## room does it, on its clock: Room.letters_in). With Reduce Motion on it is there at once (requirement 56). Not at
## the app's first showing: there the room's entrance brings the lettering in.
func _menu_in() -> void:
	if not animate or reduce_motion or room == null:
		return
	room.letters_in()


## Stage 12j: the main menu shown again from a match (menu_back: Return to main menu, the Menu's and the win screen's
## ways back, leaving practice). The room shows no entrance (Room.no_entrance, the launch keeps it) and the lettering is
## there at once; with motion on or off the menu comes up out of black over MENU_BACK_S. The black takes no taps, so Play
## takes a tap from the first frame. Still or headless there is no fade.
func _menu_back() -> void:
	if room != null:
		room.no_entrance()
	if menu_cover == null:
		menu_cover = ColorRect.new()
		menu_cover.name = "menu_cover"
		menu_cover.color = Color(0, 0, 0)
		menu_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_bleed(menu_cover))
		move_child(menu_cover, main_menu.get_index() + 1)   # over the main menu, under every card
	menu_cover.visible = animate
	if not animate:
		return
	menu_cover.modulate.a = 1.0
	var t := menu_cover.create_tween()
	t.tween_property(menu_cover, "modulate:a", 0.0, MENU_BACK_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func(): menu_cover.visible = false)


## Press feedback, the one helper for the main menu's four tappable things (Play, the three links). The look is the
## room's (Room.press: the dice and the lettering are drawn there), changed in this call, so
## in the same frame as the touch. touch: this is the touch down itself, which also asks for the press sound and haptic.
## down false: let go, or the finger slid off the tap area (nothing else happens then).
func _press(slot: String, down: bool, touch := false) -> void:
	if touch:
		_feedback("press", PRESS_BUZZ_MS)
	if room != null:
		room.press(slot, down)


## Wires a tap area of the main menu to the press feedback. BaseButton.button_down and button_up are the engine's
## signals for the touch down and the release (checked in the installed 4.7.2); a button that is off emits neither.
## The motion in between says whether the finger is still on it (the button gets it until the release).
func _press_wire(b: Button, slot: String) -> void:
	b.button_down.connect(func():
		press_slot = slot
		_press(slot, true, true))
	b.button_up.connect(func():
		if press_slot == slot:
			press_slot = ""
		_press(slot, false))
	b.gui_input.connect(func(ev: InputEvent):
		if press_slot == slot and ev is InputEventMouseMotion:
			_press(slot, Rect2(Vector2.ZERO, b.size).has_point(ev.position)))


## The one helper for a sound and a haptic (the home screen's and, since Stage 8, the table's): the sound with its
## pitch varied by vary and at db, the haptic for ms on a phone. Counted, so a test can tell a touch asks once.
## dice: one of the dice sounds added in Stage 8 (_dice_fx), played only while SOUND_ON is on (Stage 8f: the home
## screen's and the room's sounds are not switched). Returns the sound's player (null for none), freed when it ends.
func _feedback(sound: String, ms := 0, vary := 0.05, db := 0.0, dice := false) -> AudioStreamPlayer:
	fx_n += 1
	fx_last = [sound, ms]
	fed.emit(sound, ms, db)
	var p: AudioStreamPlayer = null
	if SFX.has(sound) and (SOUND_ON or not dice):
		p = AudioStreamPlayer.new()
		p.stream = SFX[sound]
		p.pitch_scale = 1.0 + randf_range(-vary, vary)
		p.volume_db = db
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()
	if ms > 0 and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
	return p


## A dice sound of the turn screen (Stage 8: the roll, a landing, a tick, Purgatory's hit) and its haptic: silent while
## SOUND_ON is off (Stage 8f, Ben's card "Keep home sounds"), the haptic asked for either way.
func _dice_fx(sound: String, ms := 0, vary := 0.05, db := 0.0) -> AudioStreamPlayer:
	return _feedback(sound, ms, vary, db, true)


## The version line as the room has its lettering now (the room calls this each time it applies its clock): the
## entrance fades the lettering in, the throw fades it out, a menu shown again fades it in.
func _menu_look() -> void:
	if room == null or menu_version == null or not is_instance_valid(menu_version):
		return
	menu_version.modulate.a = room.text_alpha()
	# 0.38.0c: the Settings sheet stands SETTINGS_FOOT over the safe bottom (fault 15), so the version line, at the
	# screen's foot, would show half cut under its rim: it is hidden while the sheet is up (requirement 149)
	menu_version.visible = settings_card == null or not settings_card.visible


## A sound the room says is due (the dice thrown on Play: since Stage 11a the menu's dice make no sound before Play):
## played only while the main menu is what is on top (a card over it is read in quiet).
func _on_room_cue(sound: String, db: float) -> void:
	if main_menu.visible and not (notes_card.visible or rules_page.visible or confirm_card.visible or log_card.visible or game_menu.visible or settings_card.visible):
		_feedback(sound, 0, 0.05, db)


## Play: with motion on the dice are thrown first (they lift, with a haptic, and fly up the screen as the room's camera
## pushes in, Room.PUSH_S; the room ends its entrance first), then the menu goes; else at once. Touches are held off
## for the throw. When nothing may move (Reduce Motion, still, headless) there is no throw to see, but its haptic and
## the roll's sound are asked for all the same, at the release (Ben, 2026-12-01: "Reduce Motion should only remove
## movement, never sound or haptics").
## With a match saved (Stage 10b3; Ben's card, 2026-12-08: "Play opens a choice card (Rec.)"), Play first asks Continue
## match or New match (_ask_saved), and the throw follows the choice.
func _on_play() -> void:
	if saves and play_then == "" and not confirm_card.visible and can_continue():
		_ask_saved()
		return
	if saves and play_then == "" and not confirm_card.visible:
		# Stage 10e: a practice left part way comes back ("Practice match: You stopped at lesson n of 7"); a phone that
		# has never answered "New here?" is asked once (Ben's card "New here? on the first Play, plus a pill on How to
		# play (Rec.)")
		var pg := Practice.saved(self)
		if not pg.is_empty():
			_ask_practice_back(int(pg.lesson))
			return
		if not practice_offered():
			_ask("New here?", "A practice match teaches the game in about 4 minutes, against two rivals the game plays.", "Practice match", _on_new_here.bind(true), "Not now", _on_new_here.bind(false), "main")
			return
	_throw()


## "New here?" answered either way: it is not asked again ([practice] offered in settings_path).
func _on_new_here(yes: bool) -> void:
	_set_setting("practice", "offered", true)
	play_then = "practice" if yes else ""
	if not yes:
		confirm_card.visible = false
	_throw()


func practice_offered() -> bool:
	var c := ConfigFile.new()
	return c.load(settings_path) == OK and bool(c.get_value("practice", "offered", false))


## The practice left part way: Continue practice (gold) or Start a real match (its save goes).
func _ask_practice_back(lesson_n: int) -> void:
	_ask("Practice match", "You stopped at lesson %d of %d: %s." % [lesson_n, Practice.LESSONS, Practice.NAMES[lesson_n]], "Continue practice", _on_practice_back.bind(true), "Start a real match", _on_practice_back.bind(false), "main")


func _on_practice_back(yes: bool) -> void:
	if yes:
		play_then = "practice"
	else:
		Practice.clear()
		confirm_card.visible = false
	_throw()


## One key of settings_path set and saved, keeping the rest of the file.
func _set_setting(section: String, key: String, v) -> void:
	var c := ConfigFile.new()
	c.load(settings_path)
	c.set_value(section, key, v)
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])


## The saved match's choice card: Continue match (gold, the one thing to press) or New match.
func _ask_saved() -> void:
	_ask("Saved match", "A match is under way on this phone.", "Continue match", _on_continue_saved, "New match", _ask_new_match, "main")


func _on_continue_saved() -> void:
	play_then = "continue"
	_throw()


## New match (Ben's card, 2026-12-08: "Ask first (Rec.)"): the save goes only once this is confirmed; Back returns to the
## choice card.
func _ask_new_match() -> void:
	_ask("Start a new match?", "The saved one ends.", "New match", _on_new_match, "Back", _ask_saved)


func _on_new_match() -> void:
	MatchSave.clear()
	play_then = "new"
	_throw()


## Play's throw (with motion on), then _play_now.
func _throw() -> void:
	if room != null and room.running:
		if menu_block == null or not is_instance_valid(menu_block):
			menu_block = Control.new()
			menu_block.set_anchors_preset(Control.PRESET_FULL_RECT)
			menu_block.mouse_filter = Control.MOUSE_FILTER_STOP
			main_menu.add_child(menu_block)
			_feedback("", THROW_BUZZ_MS)
			room.push_in()
		return
	_feedback("", THROW_BUZZ_MS)
	_feedback("dice_roll")
	_play_now()


func _play_now() -> void:
	if menu_block != null and is_instance_valid(menu_block):
		menu_block.queue_free()
	menu_block = null
	var then := play_then
	play_then = ""
	if then == "continue" and continue_match():
		room.end_push()
		return
	if then == "practice":
		start_practice(Practice.saved(self))   # at its saved step (Continue practice), else from the start (New here?)
		room.end_push()
		return
	if fresh and (people != people_default or (people_default < 4 and seats != 4)):
		# Stage 13d2: setup opens at the default count of people (1 in the game: ui/main.gd), on a 4-seat table
		people = people_default
		if people_default < 4:
			seats = 4
		new_match()
	main_menu.visible = false
	_refresh()
	room.end_push()


## The room follows this screen: the safe zones it lays out from, whether anything may move (not while still, headless
## or with Reduce Motion on), and whether it is on screen at all. (Its held sounds, for Reduce Motion, went in Stage 11a
## with the entrance's and the rattle's dice sounds: Play's throw keeps its sound and haptic held, _throw.)
func _room_sync() -> void:
	if room == null:
		_table_live_sync()
		return
	room.set_safe(safe_t, safe_b)
	room.set_hold(not animate or reduce_motion)
	# off while the Sin pick covers it (its own room fills the screen): nothing of it would show, so it is not drawn or
	# moved, and its bow keeps its place for when it is shown again (Room.bow_pos)
	room.set_active(main_menu.visible and not (picking and pick_card.visible))
	# the Sin pick's room (picker v2): the same room behind the picker, with no sounds of its own and no entrance (the
	# candles are already lit: a touch skips it the moment it shows). Its Master does not bow (Ben, 2026-12-05: "the
	# master's animation should be paused when the sin selection screen is open"): he holds the home room's frame, where
	# he was when the menu was left; the candles, glass and haze go on.
	if pick_room != null:
		pick_room.set_safe(safe_t, safe_b)
		pick_room.set_hold(not animate or reduce_motion)
		var was: bool = pick_room.active
		pick_room.set_active(picking and pick_card.visible)
		if pick_room.active and (not animate or reduce_motion):
			SinLive.focus("")   # the portraits' frames let go when nothing moves
		if pick_room.active and not was:
			pick_room.touched()
			pick_room.hold_bow_at(room.bow_pos())
		_pick_room_bare()
	_table_live_sync()


## Stage 9: the turn screen's moving window (table_live, set by _arch_window). While the Sin pick is not up, the Sin
## whose frames are in memory is the active seat's when it may move (not still, headless, Reduce Motion, or under the
## main menu), else none: only one Sin's frames are ever loaded (SinLive.focus). A flip of Reduce Motion (the Menu's
## switch) holds or frees the window on the page as it is, without a redraw.
func _table_live_sync() -> void:
	if pick_room != null and pick_room.active:
		return   # the Sin pick focuses the Sin in view itself
	var moves: bool = table_live != "" and animate and not reduce_motion and not (main_menu != null and main_menu.visible)
	SinLive.focus(table_live if moves else "")
	var w: Control = table_live_win.get_ref() if table_live_win != null else null
	if w != null:
		w.live_hold = not moves
		w.queue_redraw()


## Ask first; go on with then. title and words say what will happen. no and no_then: the other button's words and what
## it does (by default Keep playing, which closes the card); yes_kind: the go-on button's kit piece.
func _ask(t: String, words: String, yes: String, then: Callable, no := "Keep playing", no_then := Callable(), yes_kind := "danger") -> void:
	confirm_words = [t, words, yes, no, yes_kind]
	confirm_then = then
	confirm_no_then = no_then
	confirm_from_menu = game_menu.visible
	game_menu.visible = false   # the Menu is hidden while the confirm card is up
	confirm_card.visible = true
	_raise(confirm_card)
	_refresh()


func _on_confirm_yes() -> void:
	confirm_card.visible = false
	game_menu.visible = false
	var then := confirm_then
	confirm_then = Callable()
	if then.is_valid():
		then.call()


func _on_confirm_no() -> void:
	confirm_card.visible = false
	if confirm_no_then.is_valid():
		var then := confirm_no_then
		confirm_no_then = Callable()
		then.call()
		return
	if confirm_from_menu:
		game_menu.visible = true
		_raise(game_menu)
	_refresh()


const LEAVE := "The match so far ends here. Its log stays under LAST\u00a0MATCH on the main menu until the next match’s first roll."   # 0.38.0d (D14)

func _ask_restart() -> void:
	_ask("Restart the match?", "Same players, same Sins, everyone back to the start. " + LEAVE, "Restart", restart_match)


## The Menu's Return to main menu (Stage 12i; Ben's card after 12h, "Save it, Continue (Rec.)"): no confirm. A match
## under way on a screen that saves is saved (the save a relaunch resumes, ui/match_save.gd) and left as it is: the main
## menu's Play then offers Continue match or New match (_ask_saved), as after a relaunch. Its log is not the last
## match's (the match is not over), so Last match keeps what it had. Anything else (a finished match, the practice's
## own Menu has Leave practice instead, a screen that does not save) ends the match as before (to_main_menu). A save
## that cannot be written is logged by MatchSave.write and the match is ended as before, never left half saved.
func return_to_main() -> void:
	if saves and practice == null and match_under_way() and MatchSave.write(self):
		cpu_seats = []   # Stage 13d: the saved match keeps its seats' kinds (Continue puts them back); the table under the menu has none
		new_match()
		menu_back = true
		main_menu.visible = true
		_refresh()
		return
	to_main_menu()


## Restart: the same seats and Sins, from the start. The log is kept as the last match's.
func restart_match() -> void:
	save_clear()
	_keep_log()
	var sins_now: Array = s.seats.map(func(q): return q.sin)
	new_match(sins_now, false, picked)
	_open_cpu_match()   # Stage 13d2: the same people and CPUs (cpu_seats kept); with one person no pass page


## Back to Sin selection: the How to play card with the players and the Sins to choose.
func to_sin_selection() -> void:
	save_clear()
	_keep_log()
	if s != null:
		people = people_now()   # Stage 13d2: setup shows the match's people again; its CPUs are set at the next start
	cpu_seats = []
	new_match()


## The main menu, over a fresh Sin selection (Play shows it).
func to_main_menu() -> void:
	save_clear()
	_keep_log()
	cpu_seats = []   # Stage 13b: the next match is people only until a CPU match is started again
	new_match()
	menu_back = true
	main_menu.visible = true
	_refresh()


## Sin selection's Main menu: nothing has been played yet, so no confirm unless a match was under way.
func _ask_main_from_sins() -> void:
	to_main_menu()


## Before the first turn: deal the Sins at random, one each (a test's fixed Sins stay as they are), and show the table.
func _on_deal() -> void:
	if fresh:
		_seat_cpus()   # Stage 13d2: CPUs in the seats after the people's
		new_match([], false)
		_open_cpu_match()


## Before the first turn: the players pick their Sins instead, the phone passed in seat order.
func _on_pick_sins() -> void:
	if not fresh:
		return
	picking = true
	picks = []
	_raise(pick_card)   # How to play may sit above it (opened from the main menu or the Menu): the picker goes on top
	_refresh()


## The Sin pick shows this Sin (a taken one too: its window is dimmed and Take is off). At once, with no slide (the
## arrows and a swipe slide there through _pick_go).
func _on_pick(sin: String) -> void:
	if not picking or not Config.SINS.has(sin):
		return
	pick_sel = sin
	_refresh()


## Take the Sin tapped. The last pick starts the match.
func _on_take_sin() -> void:
	if not picking or pick_sel == "" or picks.has(pick_sel):
		return
	picks.append(pick_sel)
	pick_sel = ""
	pick_rules = false
	if picks.size() == setup_people():
		# Stage 13d2: every person has picked; the CPUs' Sins are dealt at random from the ones left
		var left: Array = Config.SINS.filter(func(q): return not picks.has(q))
		var all: Array = picks + Rules.deal_from(rng, left, seats - picks.size())
		_seat_cpus()
		new_match(all, true, true)
		_open_cpu_match()
	else:
		_refresh()


func _on_pick_back() -> void:
	picking = false
	picks = []
	pick_sel = ""
	pick_rules = false
	_refresh()


func _on_sin(i: int) -> void:
	var sn: String = s.seats[i].sin
	if not Sins.INFO.has(sn):
		return
	sin_show = ["%s: %s" % [seat_name(i), sin_name(i)], sn]
	sin_card.visible = true
	_refresh()


func _on_close() -> void:
	sin_card.visible = false
	_refresh()


func _on_roll() -> void:
	# Hubris or Glance armed: they are used as the roll is made
	glance_from = []
	if not act.is_empty() and act.by == s.turn and act.key == "glance":
		var gp := Rules.glance_pick(s, s.turn)
		if not gp.is_empty():
			glance_from = [gp[0], s.seats[gp[0]].last_roll[gp[1]]]   # whose die it copies, and its face (roll_line)
	if not act.is_empty() and act.by == s.turn and ["hubris", "glance"].has(act.key):
		_step()
	_clear_flash()
	roll_before = s.seats[s.turn].points
	big_turn = -1   # a new roll: its own count (_count_score) shows it first
	roll_purg = s.seats[s.turn].purgatory
	var first: bool = log.entries.is_empty()
	var r: Dictionary = Rules.roll(s)
	if r.is_empty():
		return
	if first and practice == null:
		last_log = null   # a new match's first roll: the last match's log goes (not the practice's: Stage 10e)
	event = ""
	shares[s.turn] = ["", 0]
	swap_refused = []
	if r.get("pending", false):
		swap_refused = refused_swaps(s.turn, false)
		note = "You rolled %s." % faces_text(r.faces)
		last_r = {}
	else:
		note = roll_note(r)
		last_r = r
		_log_roll(r)
		flash_line = roll_line(r)
	turn_steps = []
	roll_after = s.seats[s.turn].points
	_refresh()


## Lust scores the roll without swapping.
func _on_settle() -> void:
	if s.phase != Rules.SWAP:
		return
	_clear_flash()
	var r: Dictionary = Rules.settle(s)
	last_r = r
	note = roll_note(r) + _log_refused(s.turn, swap_refused, roll_before)
	_log_roll(r)
	flash_line = roll_line(r)
	roll_after = s.seats[s.turn].points
	_refresh()


func _on_buy() -> void:
	_clear_flash()
	var before: int = s.seats[s.turn].points
	var snap := _points()
	if Rules.buy(s, 1):
		note = "You bought a die for %d. You roll it from your next turn." % int(s.cfg.die_cost)
		event = ""
		_log(s.turn, "bought a die for %d" % int(s.cfg.die_cost), before, snap)
		_turn_step("Buy a die", s.seats[s.turn].points - before, "You roll it from your next turn.", false, [["button", "buy", s.seats[s.turn].points - before]])
		flies.append({"from": "pot", "to": "bought", "face": 0})
	_refresh()


## Stage 12b: a card is up over the table (the Menu, its confirm, the log, How to play, a Sin's, a seat's or the ledger
## card, Test notes). The practice's rival waits while one is (practice.gd, _quiet_for_rival), so none outlives a turn.
func cards_up() -> bool:
	for c in [game_menu, confirm_card, rules_page, log_card, sin_card, seat_card, ledger_card, notes_card]:
		if c != null and c.visible:
			return true
	return false


## Stage 12b (Ben after 0.36.0: "Certain cards are persisting between turns and only go away once dismissed"): the cards
## that belong to a turn close when it ends: a seat's card, a Sin's card and the ledger card, and what they would be
## filled from. (The target, Hubris and choice cards are built from act, the awakening's from awaken_state, and go
## with the turn; the Menu and the cards opened from it are not a turn's.)
func _close_turn_cards() -> void:
	for c in [seat_card, sin_card, ledger_card]:
		if c != null:
			c.visible = false
			c.modulate.a = 1.0
	seat_show = -1
	sin_show = []


func _on_pass() -> void:
	_close_turn_cards()
	_clear_flash()
	act = {}
	arrivals = []
	var loans_before: Array = s.loans.duplicate()
	var was: int = s.turn
	if Rules.pass_turn(s):
		returned = ""
		for l in loans_before:
			if not s.loans.has(l):
				returned += ("" if returned == "" else " ") + ("Your die came back." if l.owner == lone_human() else "%s’s die went back to them." % seat_name(l.owner))
				_news(l.owner, {"by": l.taker, "you": "Your die came back from %s" % seat_name(l.taker), "they": "Their die came back from %s" % seat_name(l.taker), "tag_you": "Your die came back from %s" % seat_tag(l.taker), "change": ""})
		view = "handover"
		note = ""
		event = ""
		last_r = {}
		if s.phase == Rules.OVER:
			# the round has ended with someone on the goal: the match is over (0.25.0), won or drawn (Stage 10b)
			view = "turn"
			if not s.draw.is_empty():
				var top: int = s.seats[s.draw[0]].points
				log.add(s.round_number, " and ".join(s.draw.map(func(i): return who(i))), "draw at the end of round %d, tied on %d points: no one wins" % [s.round_number, top], 0, top)
			else:
				var w: int = s.winner
				log.add(s.round_number, who(w), "wins at the end of round %d with %d points" % [s.round_number, s.seats[w].points], 0, s.seats[w].points)
			_keep_log()
	if practice != null and view == "handover":
		_on_ready()   # Stage 10e: the practice has no pass page: the next turn opens at once
		return
	if view == "handover" and (s.seats[was].cpu or s.seats[s.turn].cpu):
		_on_ready()   # Stage 13b: the pass page only between two people; into or out of a CPU's turn the turn opens at once
		save_now()
		return
	_refresh()
	if s.phase == Rules.OVER:
		save_clear()
	else:
		save_now()   # after each turn (Ben's card, 2026-12-08)


func _on_back() -> void:
	view = "turn"
	act = {}
	_refresh()


## Start an ability: by is the seat using it (the turn player, or Wrath out of turn); preset: choices already made.
func _on_ability(key: String, by: int, preset := {}) -> void:
	# a second tap on the armed ability's own button cancels it
	if not act.is_empty() and act.key == key and act.by == by and view == "turn":
		_on_back()
		return
	_clear_flash()
	act = {"key": key, "by": by, "args": preset.duplicate(), "back": "turn"}
	if key == "grasp":
		# one thing to copy: it is armed at once; more: the choices take the bottom button's place
		var can := _grasp_options()
		if can.size() == 1:
			act.args["key"] = can[0]
	view = "turn"
	_refresh()


## What Jealous Grasp can copy now.
func _grasp_options() -> Array:
	var out := []
	for k in Rules.grasp_seen(s):
		if Rules.block(s, "grasp", {"key": k}) == "":
			out.append(k)
	return out


## A window tapped: a target while an ability is armed; with nothing armed on the turn screen, the seat card (Stage 10d,
## Ben's card "Seat card on a portrait (Rec.)"); else the Sin's card.
func _on_window(i: int) -> void:
	if cpu_turn() and not person_acting():
		# Stage 13b: while a CPU plays, a window only opens that seat's card (the CPU waits while it is up); a person's
		# Spark armed out of turn aims by the window as on any turn
		if view == "turn" and s.phase != Rules.OVER and Sins.INFO.has(str(s.seats[i].sin)):
			seat_show = i
			seat_card.visible = true
			_refresh()
		return
	var info := _arm_info(i)
	if info.get("target", false):
		_on_target(i)
	elif act.is_empty() and view == "turn" and s.phase != Rules.OVER and Sins.INFO.has(str(s.seats[i].sin)):
		seat_show = i
		seat_card.visible = true
		_refresh()
	else:
		_on_sin(i)


## Feast and Superiority (and a Grasp copy of Feast or Slow Drip): the second tap, on Confirm.
func _on_confirm() -> void:
	if act.is_empty():
		return
	if act_key() == "feast":
		act.args["index"] = _feast_die(act.by)
	_step()


## The die Feast gives: the lowest scoring one.
func _feast_die(seat: int) -> int:
	var roll: Array = s.seats[seat].last_roll
	var best := -1
	for j in roll.size():
		if Rules.face_score(s.cfg, roll[j]) > 0 and (best < 0 or roll[j] < roll[best]):
			best = j
	return best


## The die Spark of Rage rerolls: the target's 6, else their 5.
func _spark_die(t: int) -> int:
	var roll: Array = s.seats[t].last_roll
	var best := -1
	for j in roll.size():
		if roll[j] >= int(s.cfg.spark_min) and (best < 0 or roll[j] > roll[best]):
			best = j
	return best


## The face Spark of Rage would reroll for the player using it: the highest 5 or 6 among the players it can target.
func _spark_face() -> int:
	var best := int(s.cfg.spark_min)
	for t in s.seats.size():
		if t == s.turn or s.seats[t].last_roll.is_empty():
			continue
		if s.seats[s.turn].sin == "wrath" and Rules.block(s, "spark", {"target": t}) != "":
			continue   # Wrath's own row: only the players Spark can reach now (a Grasp copy reads the dice shown)
		var j := _spark_die(t)
		if j >= 0:
			best = maxi(best, s.seats[t].last_roll[j])
	return best


## A change to the turn player's points after their roll: a row of the score ledger (Stage 7e B1; Stage 8g).
## why (Stage 10d): what it was, in a sentence, for the ledger card ("You roll it from your next turn.").
## used: an ability the turn player used, which keeps its row at 0 (0.38.0c fix round, F3: every ability used this turn
## has its own row, one whose cost nets its gain to 0 included); any other change of 0 leaves no row.
## parts (0.38.0d, the pops): where the change happened, each [source, ref, amount], the amounts adding up to change:
## ["seat", n, a] (to or from Player n+1), ["button", key, a] (the token paid with), ["die", index, a] (Feast's die).
## A row of 0 with no parts was free (the ledger card says "Free").
func _turn_step(label: String, change: int, why := "", used := false, parts: Array = []) -> void:
	if (change != 0 or used) and (s.phase == Rules.GAMBIT or s.phase == Rules.END):
		var sum := 0
		for p in parts:
			sum += int(p[2])
		if sum != change:
			push_error("the pops: %s's parts %s add up to %d, the change is %d" % [label, str(parts), sum, change])
			parts = [["button", "", change]] if change != 0 else []
		turn_steps.append([label, change, why, parts])


## 0.38.0c fix round (F3): what an armed Pride's Superiority took from the turn player, its own row of the ledger
## ("Superiority −20"), never folded into the ability's row. lost: r.superiority_lost when the turn player used it.
func _superiority_step(lost: int, pride: int) -> void:
	if lost > 0:
		_turn_step(SUPERIORITY_ROW, -lost, "Superiority took %d from %s." % [lost, name_to(s.turn)], false, [["seat", pride, -lost]])


## 0.38.0d (the pops): where an ability's change to the turn player's points happened, as _turn_step's parts. by: who
## used it; change: the turn player's change, Superiority's loss left out (its own step); cost: what the token cost them.
## The cost pops on the token paid with; the rest on Feast's die, on the seat it came from (the target, or the one who
## used it out of turn: another player's Spark), else on the token.
func step_parts(r: Dictionary, k: String, by: int, change: int, cost: int) -> Array:
	if change == 0 and cost == 0:
		return []
	if by != s.turn:
		return [["seat", by, change]]
	var out: Array = []
	var key: String = str(act.key) if not act.is_empty() else str(r.get("key", k))   # the token tapped (Grasp for its copies)
	if cost > 0:
		out.append(["button", key, -cost])
	var rest: int = change + cost
	if rest != 0:
		if k == "feast":
			out.append(["die", -1, rest])   # where its die burns away (the tray's open place, _pop_from)
		elif r.has("target") and int(r.target) >= 0 and int(r.target) != s.turn:
			out.append(["seat", int(r.target), rest])
		else:
			out.append(["button", key, rest])
	return out


const SUPERIORITY_ROW := "Superiority"   # F3: the loss's row label (the tests read it)


## 0.38.0d: a later step's amount on the ledger card: signed, or "Free" for an ability used at no cost (a row of 0 with
## nothing to pop: Strike, Spark, Superiority armed while free). A cost and a gain that net to 0 say "0".
static func ledger_amount(st: Array) -> String:
	if int(st[1]) == 0 and (st.size() < 4 or (st[3] as Array).is_empty()):
		return "Free"
	return _signed_line(int(st[1]))


## A signed amount in the score ledger: + or the minus sign ("+150", "−50").
static func _signed_line(n: int) -> String:
	if n == 0:
		return "0"   # as the big number writes it (_sgn): a roll that scored nothing is Roll 0, not +0
	return "+%d" % n if n > 0 else "−%d" % -n


## The score ledger's rows (Stage 8g; Ben's cards "A: ledger (Rec.)" and "19–20 pt, bone (Rec.)"): the roll first
## ("Roll", +150), then each later change to the turn player's points this turn, in order ("Feast" +90, "Buy a die" −50).
## The roll's own bonus is part of the Roll row (it equals the big number) and is said in a note under it ("incl. Slow
## Drip +40"), as are Slowed and Out of Purgatory, so the rows still add up to the total. Returns {rows: [[label,
## change]], note, from, total}. The sums check: from and the rows must make the player's points; if they do not, it
## says so in the log and the total is the player's real points (the rows then do not add up, and the check says so).
func ledger(i: int) -> Dictionary:
	var p = s.seats[i]
	var rows: Array = [["Roll", roll_after - roll_before]]
	var run: int = roll_after
	for st in turn_steps:
		rows.append([str(st[0]), int(st[1])])
		run += int(st[1])
	if run != p.points:
		push_error("the score ledger: from %d the rows add up to %d, the player has %d (%s)" % [roll_before, run, p.points, str(turn_steps)])
	return {"rows": rows, "note": _roll_note(i), "from": roll_before, "total": p.points}


func _clear_flash() -> void:
	flash = {}
	flash_line = ""


func _on_grasp_key(key: String) -> void:
	act.args["key"] = key
	_step()


func _on_target(i: int) -> void:
	var k := act_key()
	act.args["target"] = i
	if k == "whisper":
		# the best swap with this player, taken for you (0.29.0)
		var best := Rules.whisper_best(s, act.by, i, act.key == "grasp")
		if best.is_empty():
			act.args.erase("target")
			_refresh()
			return
		act.args["mine"] = best[0]
		act.args["theirs"] = best[1]
	elif k == "spark":
		act.args["index"] = _spark_die(i)
	elif (k == "strike" or k == "deal") and act.key == k and s.seats[i].cpu and not act.args.has("choice"):
		act.args["choice"] = Cpu.choice(s, i, k, Cpu.bot())   # Stage 13b: a CPU answers a Strike or a Cut a Deal at once
	_step()


func _on_choice(c: String) -> void:
	act.args["choice"] = c
	_step()


func _on_die(seat: int, index: int) -> void:
	if cpu_turn():
		return   # Stage 13b: a die is not a person's to tap while a CPU plays
	var a: Dictionary = act.args
	match act_key():
		"spark", "glance":
			a["target"] = seat
			a["index"] = index
		"feast":
			a["index"] = index
	_step()


## Are all the choices made?
func act_complete() -> bool:
	var a: Dictionary = act.args
	var needs: Array = Rules.NEEDS[act.key].duplicate()
	if act.key == "grasp" and a.has("key"):
		needs += Rules.NEEDS[a.key]
	for k in needs:
		if not a.has(k):
			return false
	return true


## After each choice: ask the next one, or use the ability.
func _step() -> void:
	if not act_complete():
		_refresh()
		return
	var whisper: bool = act.key == "whisper"
	var by: int = act.by
	var args := act_args()
	var pts := []
	var rolls_before := []
	var dice_before := []
	for q in s.seats:
		pts.append(q.points)
		rolls_before.append(q.last_roll.duplicate())
		dice_before.append(q.dice)
	# a Whisper copied by Jealous Grasp: what it refuses is read before the swap changes the dice
	var copy_refused: Array = refused_swaps(by, true) if act.key == "grasp" and str(args.get("key", "")) == "whisper" else []
	# 0.38.0d (the pops): what the token itself costs the turn player, read before it is paid
	var cost_paid: int = Rules.cost_now(s, by, act.key) if by == s.turn and Sins.tier(act.key) == 2 else 0
	var r: Dictionary = Rules.use(s, act.key, args)
	if r.is_empty():
		var why: String = Rules.block(s, act.key, args)
		event = "Nothing happened: %s" % why
		_log(by, "tried %s: refused. %s" % [Sins.ability_name(act.key), why], pts[by])
	else:
		event = event_line(r)
		if r.get("free", false):
			event = event.replace(Sins.ability_name(act.key), Sins.ability_name(act.key) + " (free)")
		var words := event.trim_prefix(who(by) + " ")
		if whisper:
			# Lust's swap, then the roll it settled: what the swap added is the score less the unswapped roll's.
			note = roll_note(r) + _log_refused(by, swap_refused, pts[by])
			last_r = r
			# the 50 a swap on a falling roll costs (Stage 11d1) is the swap's own line; the roll's line has the rest
			log.add(s.round_number, who(by), words, -int(r.get("paid", 0)), pts[by] - int(r.get("paid", 0)))
			var plain: Array = r.faces.duplicate()
			plain[args.mine] = r.gave
			var paid_w: int = int(r.get("paid", 0))
			var keep_before: int = roll_before
			roll_before = pts[by] - paid_w   # the roll's own log line counts from after the 50
			var roll_r: Dictionary = r.duplicate()
			roll_r["tribute"] = r.get("roll_tribute", {})
			_log_roll(roll_r, r.scored - (0 if Rules.falls(s.cfg, plain) else Rules.score(s.cfg, plain)))
			roll_before = keep_before
			_tribute_show(r.get("tribute", {}), by, Sins.ability_name("whisper"))
			# the swap settled the roll: Roll is the roll's own score, and the 50 a swap on a falling roll costs is its own
			# step in the ledger (Stage 11d1)
			var sup_w: int = int(r.get("superiority_lost", 0)) if by == s.turn else 0
			roll_after = s.seats[s.turn].points + paid_w + sup_w
			_turn_step(SHORT.whisper, -paid_w, "On a roll that would fall.", false, [["button", "whisper", -paid_w]] if paid_w > 0 else [])
			_superiority_step(sup_w, int(r.get("target", -1)))
		else:
			# any later change to the turn player's points, whoever used the ability (Spark out of turn included)
			var kk: String = r.get("copied", act.key) if act.key == "grasp" else act.key
			# 0.38.0c fix round (F3): the turn player's own use keeps its row at 0, and Superiority's loss is a row of its own
			var sup: int = int(r.get("superiority_lost", 0)) if by == s.turn else 0
			var change: int = s.seats[s.turn].points - pts[s.turn] + sup
			_turn_step(SHORT.get(kk, Sins.ability_name(act.key)), change, ("%s: " % name_to(by, true) if by != s.turn else "") + result_line(r, kk) + tribute_words(r), by == s.turn, step_parts(r, kk, by, change, cost_paid))
			_superiority_step(sup, int(r.get("target", -1)))
			event += _log_refused(by, copy_refused, pts[by])
			var tri: Dictionary = r.get("tribute", {})
			var snap: Array = pts.duplicate()
			if not tri.is_empty():
				snap[int(tri.seat)] += int(tri.gain)   # Tribute is its own line, under this one
			_log(by, words, pts[by], snap)
			_tribute_show(tri, by, Sins.ability_name(r.get("copied", act.key)))
			# Spark of Rage rerolled a die of the target's roll: the score shown is no longer the one the share was part of.
			if r.get("copied", act.key) == "spark":
				shares[r.target] = ["", 0]
			# Hubris and Green-Eyed Glance are counted when the roll they change is scored.
			if not ["hubris", "glance"].has(act.key):
				var others := -int(r.get("tribute", {}).get("gain", 0))   # Tribute is Greed's own, counted as such
				for i in s.seats.size():
					if i != by:
						others += s.seats[i].points - pts[i]
				log.count(by, Sins.ability_name(act.key), s.seats[by].points - pts[by], others)
	var used_key: String = act.key
	view = "turn"
	act = {}
	feast_index = int(args.get("index", -1)) if r.get("copied", used_key) == "feast" else -1
	_show_result(used_key, pts, rolls_before, dice_before, r)


## The result card after an ability (0.27.0; drawn as the mock in 0.28.0): the ability, who it hit, the change in
## points huge, from and to, one short line; tap Continue.
func _show_result(key: String, pts: Array, rolls_before: Array, dice_before: Array, r := {}) -> void:
	var by: int = r.get("by", s.turn)
	var k: String = r.get("copied", key) if key == "grasp" else key
	# Tribute (Stage 11d1) has its own flash, set by _tribute_show: kept beside the hit, and kept out of the hit's sums
	var paid := {}
	for t in [r.get("tribute", {}), r.get("roll_tribute", {})]:
		if not t.is_empty():
			paid[int(t.seat)] = int(paid.get(int(t.seat), 0)) + int(t.gain)
	var keep_flash: Dictionary = {}
	for g in paid:
		if flash.has(g):
			keep_flash[g] = flash[g]
	flash = {}
	hit_due = {}
	hit_by = by
	for i in s.seats.size():
		if i == by and by == s.turn:
			continue
		var bits := []
		var d: int = s.seats[i].points - pts[i] - int(paid.get(i, 0))
		if d != 0:
			bits.append(MatchLog.signed(d))
		if d < 0 and i != by:
			# Stage 11d3: the hit, on a loss; since 11d3c on the turn player's own seat too (Ben's card "Hit own seat
			# too": a Spark of Rage out of turn), never on the one who used the ability
			hit_due[i] = d
			if tip_hit.is_empty() or tip_hit[2] != i or tip_hit[3] != d:
				tip_hit = [by, k, i, d]   # Stage 10e: the hit tip names it
		elif d + int(paid.get(i, 0)) > 0 and i != by and i != s.turn:
			# 0.38.0d (Ben's card "Matching pop (Recommended)"): a gain for another seat (Tribute) pops on its plate in
			# bone as its total counts up, the same moment as a loss's (it was the gold plate flash)
			hit_due[i] = d + int(paid.get(i, 0))
		if s.seats[i].dice < dice_before[i]:
			bits.append(lent_tag(by))   # 0.38.0d: the lender's one tag (Strike, Deal and Charm alike)
		if r.get("target", -1) == i:
			if k == "aura":
				bits.append("slowed")
			elif k == "spark":
				bits.append("%d → %d" % [r.was, r.face])
			elif k == "whisper":
				bits.append("swapped")
		if not bits.is_empty():
			flash[i] = " · ".join(bits)
	for i in flash:
		_news(i, news_hit(by, k, r, i, str(flash[i])))
	for i in keep_flash:
		flash[i] = keep_flash[i] if not flash.has(i) else str(flash[i]) + " · " + str(keep_flash[i])
	var line: String = paid_line(r, k, key) if not r.is_empty() else event
	if by != s.turn and k == "spark" and not r.is_empty():
		# Stage 13d (Ben's card after 13c, "Reword (Recommended)"): a Spark out of turn names who rerolled what, "Player 2
		# rerolled your 6: it came up 4." (between CPUs "... Player 1's 6 ..."); a person's own the same way (chat's call,
		# 13d): "You rerolled Player 1's 6: ..." alone at a CPU table, else "Player 3 rerolled Player 1's 6: ...".
		# 0.38.0e item 4 (Ben's card "Take them all (Recommended)"): and what it cost, "... You lose 20." (result_line)
		line = result_line(r, k, false)
	elif by != s.turn:
		line = "%s: %s" % [name_to(by, true), line]
	flash_line = line
	last_result = line
	result_seq += 1
	# a die that moved flies there (about 0.5 s) and what it lands on bumps
	if r.is_empty():
		pass
	elif k == "feast":
		# Stage 11d1: the fed die leaves the game: it burns away where it was, and forms nowhere
		flies.append({"from": "gone" if feast_index >= 0 else "tray", "to": "none", "face": r.get("face", 6), "index": feast_index})
	elif ((k == "strike" or k == "deal") and r.get("choice", "") == "die") or k == "charm":
		flies.append({"from": "seat%d" % r.target, "to": "arrive%d" % r.target if by == s.turn else "seat%d" % by, "face": 0})
	_refresh()


## The hint's line after an ability: result_line and, for a paid Tier 2 ability, who paid what (paid_cost). key is the
## ability used, k the one whose result it is (a Grasp copy's).
## The two-line rule (Stage 12h, Ben's card after 12g "Drop 'It cost 30.' (Rec.)"; made general in 0.38.0c): the line is
## built from parts, and where the whole would take the hint's strip past two lines the parts give way in this order:
## first every cost clause ("It cost you 30.", a Whisper's 50 on a falling roll included), then Superiority's clause
## (what the one who acted lost for targeting an armed Pride: a cost too). The result itself never goes. The THIS TURN
## ledger card and the log keep what the line leaves out.
func paid_line(r: Dictionary, k: String, key: String) -> String:
	var parts: Array = line_parts(r, k, key)
	for drop in [0, 1, 2]:
		var line := ""
		for p in parts:
			if int(p[1]) == 0 or int(p[1]) > drop:
				line += str(p[0])
		if drop == 2 or hint_lines(line) <= 2:   # 0 (the strip not laid out yet) keeps the whole line
			return line
	return ""


## The hint line's parts, in reading order, each [words, rank]: rank 0 always stays, 1 a cost clause (goes first), 2
## Superiority's clause (goes next). See paid_line.
func line_parts(r: Dictionary, k: String, key: String) -> Array:
	var by: int = int(r.get("by", s.turn))
	var parts: Array = [[result_line(r, k, false), 0]]
	if key == "grasp" and r.has("copied"):
		# 0.38.0e item 4 (c74): the hint names the copy, "Grasp: you gave up your 4 and gained 70." (the ledger's step
		# already says Grasp)
		var w: String = str(parts[0][0])
		parts[0][0] = "Grasp: " + ("you" + w.substr(3) if w.begins_with("You ") else w)
	if k == "whisper" and int(r.get("paid", 0)) > 0:
		parts.append([paid_cost(by, int(r.paid)), 1])
	for q in r.get("superiority", []):
		parts.append([sup_clause(by, int(q)), 2])   # 0.38.0c: short, so Aura's line keeps it in two lines (Stage 12h)
	# Stage 12h: Aura on an armed Pride never shows its cost (Ben's card; it was three lines in every case then)
	var aura_hit_pride: bool = k == "aura" and not r.get("superiority", []).is_empty()
	if Sins.tier(key) == 2 and not r.get("free", false) and Sins.cost(s.cfg, key) > 0 and not aura_hit_pride:
		parts.append([paid_cost(by, Sins.cost(s.cfg, key)), 1])
	return parts


## How many lines the hint's strip draws words in; 0 before it is laid out. The words are set as _rebreak sets them
## (wrap_lines, joined: the phone breaks the hint itself) and the lines are counted by the text server's own line breaker
## (TextParagraph, the call Label makes, with the hint label's autowrap flags), not by a second model of it: until
## 0.38.0e part 3 this counted wrap_lines' greedy lines, which leave out the space after a line's last word that the
## text server counts when it breaks, and the CPU Grasp + Superiority line drew 3 lines where 2 were predicted
## (tests/fix038e_test.gd test_hint_predicts).
func hint_lines(words: String) -> int:
	if not is_instance_valid(title) or not title.has_meta("wrap_unit") or title.size.x < 2.0:
		return 0
	if title.autowrap_mode != TextServer.AUTOWRAP_WORD_SMART:
		push_error("hint_lines: the hint's autowrap is %d, not word smart: its flags below no longer match" % title.autowrap_mode)
	var unit: float = title.get_meta("wrap_unit")
	var sb: StyleBox = title.get_theme_stylebox("normal")
	var inner: float = title.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
	var fs: int = title.get_theme_font_size("font_size")
	var f: Font = title.get_theme_font("font")
	var set_as: String = wrap_lines(words, f, fs / unit, roundf(inner / unit), bool(title.get_meta("wrap_joins", false)), fs, inner)
	var p := TextParagraph.new()
	p.add_string(set_as, f, fs)
	# Label's AUTOWRAP_WORD_SMART: mandatory, word bound and adaptive breaks, with the label's own edge-space trim
	p.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | title.autowrap_trim_flags
	p.width = inner
	return p.get_line_count()


## " It cost you 30." on a person's line, " It cost Player 2 30." on a CPU's (0.38.0c fault 10, Ben's words: "Player 3
## chose to pay 50. It cost 30." left who paid the 30 unsaid). A CPU's line names its seat, as result_line does.
func paid_cost(by: int, n: int) -> String:
	var cpu: bool = by >= 0 and by < s.seats.size() and s.seats[by].cpu
	return " It cost %s %d." % [seat_name(by) if cpu else "you", n]


## The result card's one short line.
func result_line(r: Dictionary, k: String, whole := true) -> String:
	var t: String = name_to(int(r.target)) if r.has("target") else ""
	# Stage 13b (Ben, 2026-12-13): the one human at a CPU table is "you" here: tc starts a sentence
	var tc: String = name_to(int(r.target), true) if r.has("target") else ""
	var tyou: bool = r.has("target") and int(r.target) == you_seat()
	var out := ""
	# Stage 13b: a CPU's line names its seat where a person's says "you" (the person reading the table is not the CPU)
	var by: int = int(r.get("by", s.turn))
	var cpu: bool = by >= 0 and by < s.seats.size() and s.seats[by].cpu
	var you: String = seat_name(by) if cpu else "you"
	var your: String = seat_name(by) + "’s" if cpu else "your"
	var mine: String = your if r.get("by", s.turn) == s.turn else "their"
	match k:
		"spark":
			# 0.38.0e item 4 (c43, c42/c44): who rerolled whose die, and what the target lost ("They lose 20.", the one
			# reading "You lose 20."); the loss is the die's change and the low-landing loss on top (r.lost)
			out = "%s rerolled %s %d: it came up %d." % [name_to(by, true), poss_to(int(r.target)), int(r.was), int(r.face)]
			var net: int = int(r.get("change", 0)) - int(r.get("lost", 0))
			if net != 0:
				out += " %s %s %d." % ["You" if tyou else "They", "lose" if net < 0 else "gain", absi(net)]
		"strike", "deal":
			if r.choice == "die":
				out = "%s lent %s a die %s." % [tc, you, loan_words(int(s.cfg[k + "_rounds"]), mine)]   # 0.38.0d (c14): "lent you a die"
			else:
				out = "%s chose to %s %d." % [tc, "lose" if k == "strike" else "pay", r.paid]
		"whisper":
			# 0.38.0c (audit row 16): a verb ("Your 1 for Player 4's 6." had none)
			out = "%s swapped %s %d for %s %d: +%d." % [you.capitalize(), "their" if cpu else "your", r.gave, poss_to(int(r.target)), r.got, int(r.get("gross", 0))]   # 0.38.0e item 4 (c52): the gain
			if whole and int(r.get("paid", 0)) > 0:
				out += paid_cost(by, int(r.paid))
		"charm":
			out = "%s lent %s a die %s." % [tc, you, loan_words(int(s.cfg.charm_rounds), mine)]   # 0.38.0d (c61): past tense, as c14
		"glance":
			out = "%s next roll: one die shows %d, copied from %s." % [your.capitalize() if not cpu else your, r.face, t]
		"hubris":
			out = "Beat %d and the roll scores %d more. Fail and it is 0." % [r.beat, int(s.cfg.hubris_win_add)]
		"superiority":
			out = "The first player who uses an ability on %s loses %d." % [you, int(s.cfg.superiority_loss)]
		"feast":
			# 0.38.0c (audit row 16): "Your 4 left the game for 70." read as a sale
			out = "%s gave up %s %d and gained %d." % [you.capitalize(), "their" if cpu else "your", r.face, r.gain]
		"bite":
			out = "%s stole %d from %s." % [you.capitalize(), r.stolen, t]   # 0.38.0c: who stole ("Stole 20 from ..." had no subject)
		"aura":
			# Stage 11h part 3 (Ben's card "Name it (Rec.)"): its own gain named, as the card says ("You gain 10")
			# 0.38.0d (c82, D3): one wording with the Sin pick's line
			# the one human slowed reads "You are slowed: on your next roll" (it read "You is slowed", cpu_screen_test)
			var slowed: String = "You are slowed: on your next roll" if int(r.target) == you_seat() else "%s is slowed: on their next roll" % seat_name(int(r.target))
			out = "%s, one die rolls twice and keeps the lower. %s %d." % [slowed, (you + " gained") if cpu else "You gained", int(r.gross)]   # 0.38.0e item 4: past tense
		"drip":
			out = "%d more." % r.gain
	if whole:   # the whole line (the ledger's step); the hint's is put together by paid_line from line_parts
		for q in r.get("superiority", []):
			out += sup_clause(by, int(q))
	return out


## 0.38.0e item 4 (c36, Ben's card "Take them all (Recommended)"): what the one who acted lost to an armed Pride, " You
## lose 20 to Player 4’s Superiority." (a CPU's: " Player 2 loses 20 to ...").
func sup_clause(by: int, pride: int) -> String:
	var cpu: bool = by >= 0 and by < s.seats.size() and s.seats[by].cpu
	return " %s %d to %s Superiority." % [(seat_name(by) + " loses") if cpu else "You lose", int(s.cfg.superiority_loss), poss_to(pride)]


# ---- drawing (0.28.0)

## Points to pixels: points of a 390-wide screen (375 at the small level), scaled by this screen's width.
## Layout v2: while the turn screen is drawn (pt_on), points are layout points of this screen (pt_k, _frames).
func px(n: float) -> int:
	if pt_on:
		return int(round(n * pt_k))
	return int(round(n * size.x / float(LEVELS[level].u)))


## A font's pixel size on the turn screen: the nearest pixel to its share of the layout (n x pt_k), so a line wraps
## where it does on every phone, and never under its size in the phone's real points (13, 16; real_k).
## 0.38.0b fault 5: it was n x pt_k rounded up, 1.8% over the layout's share at 16 on the iPhone 17 (3.069 a point),
## so near-full lines wrapped or took the short form there alone. pt_k is real_k or more on every supported phone.
func fpx(n: float) -> int:
	if pt_on:
		return maxi(int(ceil(n * real_k - 0.001)), int(round(n * pt_k)))
	return px(n)


func L() -> Dictionary:
	return LEVELS[level]


func _refresh() -> void:
	_redraw()
	_room_sync()
	_transitions()
	if practice != null and is_instance_valid(practice):
		practice.redrawn()   # Stage 10e: the practice's holes, ring and card follow the page just built
	_tip_check()   # Stage 10e: a tip the first time a thing happens in a real match


## The page on screen is built again at every redraw, at the largest level whose turn screen fits.
func _redraw() -> void:
	btn = {}
	_final_round()
	level = _screen_level()   # the size px() uses where no layout points are on (pt_on off)
	_build_view()   # layout v2: every page has fixed frames in layout points; nothing is fitted after the build
	_seat_card_felt()
	_cards()
	_touch_all()
	_cue_update()


## 0.38.0c, audit row 14 (Ben's card "B: hide dice below (Rec.)", 2026-12-14; 12j's "Fit its words" kept): the seat card
## is only as tall as its words, so its foot can end part way down the felt, and the felt's dice and the rest on it
## showed cut in half under that foot (through the card's dim). While the seat card is up, everything placed on the felt
## is hidden, its felt and metal frame kept, so the felt shows plain below the card; the page is built again when the
## card closes (_notice_close), with them back (Quiet fades them in). The felt is built new at every redraw (_table_v2),
## so nothing here has to be undone.
func _seat_card_felt() -> void:
	if seat_card == null or not seat_card.visible or view != "turn":
		return
	if table_node == null or not is_instance_valid(table_node) or not table_node.is_inside_tree():
		push_error("seat card up with no felt on the turn page")
		return
	for c in table_node.get_children():
		if c is CanvasItem and not (c.has_meta("surface_art") or c.has_meta("felt_frame")):
			c.visible = false


## Stage 10b4, quick win 2 (Ben's card "Shrink and buzz (Rec.)"): every button of the table screen and its cards answers a
## touch as the main menu's tap areas do (_press_wire): a haptic tick on the touch down, and a small shrink to
## Room.PRESS_SCALE until it is let go; under Reduce Motion a fade instead of the shrink; still or headless, the haptic only.
## The main menu's own tap areas keep theirs. Wired once a button (meta "touch"), at every redraw.
func _touch_all() -> void:
	var stack: Array = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == main_menu:
			continue
		if n is BaseButton and not n.has_meta("touch"):
			n.set_meta("touch", true)
			n.button_down.connect(_touch.bind(n, true))
			n.button_up.connect(_touch.bind(n, false))
		for c in n.get_children():
			stack.append(c)


func _touch(b: BaseButton, down: bool) -> void:
	if not is_instance_valid(b):
		return
	if down:
		touch_n += 1
		_feedback("", PRESS_BUZZ_MS)
	if not animate:
		return
	if not b.has_meta("touch_a"):
		b.set_meta("touch_a", b.modulate.a)
	var tw := b.create_tween()
	if reduce_motion:
		var a: float = b.get_meta("touch_a")
		tw.tween_property(b, "modulate:a", a * TOUCH_FADE if down else a, TOUCH_S)
	else:
		b.pivot_offset = b.size / 2.0
		tw.tween_property(b, "scale", Vector2.ONE * (Room.PRESS_SCALE if down else 1.0), TOUCH_S)


func _build_view() -> void:
	moment_now = false
	_ghost_drop(ghost_root)
	var keep: bool = animate and view_root.get_child_count() > 0
	for c in view_root.get_children():
		if keep:
			_ghost_take(c, ghost_root)   # Stage 10d2, Quiet: _transitions fades it out, or drops it on a new view
		else:
			view_root.remove_child(c)
			c.queue_free()
	ghost_view = seen_view
	for o in orphans:
		if is_instance_valid(o) and o.get_parent() == null:
			o.queue_free()
	orphans = []
	btn = {}
	panels = []
	dim_untargeted = false   # set by the turn screen only (_page_turn)
	table_live = ""   # set again by the turn screen's active window (_arch_window), if it moves
	table_live_win = null
	for i in s.seats.size():
		panels.append({})
	v2_on = view == "turn" and s.phase != Rules.OVER   # the turn screen (layout v2, Phase A); every other page is Phase B
	if view == "handover":
		_view_handover()
		# Stage 10a: the pass page is the moment to load the next player's moving window (their Sin's frames, on a
		# thread: SinLive.focus through _table_live_sync), so it moves as their turn screen shows, with no load then. Not
		# for a seat the Master holds (its window does not move: _arch_window). Nothing on this page draws the frames.
		if real_art and s.phase != Rules.OVER and str(s.seats[s.turn].sin) != "" and _held_alpha(s.turn) < 1.0:
			table_live = str(s.seats[s.turn].sin)
	else:
		_page_turn()


# ---- the seats' words

## 0.38.0d (c24): what Tribute paid on this use, for the ledger card's line under its row: " Player 2 gained 10 from
## Tribute. It cost you nothing." ("" for none). Tribute is not taken from the player, so it has no row of its own.
func tribute_words(r: Dictionary) -> String:
	var t: Dictionary = r.get("tribute", {})
	if t.is_empty() or int(t.get("gain", 0)) <= 0:
		return ""
	return " %s gained %d from Tribute. It cost you nothing." % [name_to(int(t.seat), true), int(t.gain)]


## A seat's standing words beside its dice: Armed, Slowed (Lethargic Aura), a die taken, the winner.
func _status(i: int) -> String:
	var p = s.seats[i]
	var bits := []
	if s.winner == i:
		bits.append("Winner")
	if p.armed:
		# Pride's Superiority says its name in full (Stage 10b4, quick win 4: it was cut to "Armed" where it did not fit on
		# one line; the strip's label steps down a size where room is short, _fit_label). 0.38.0d: "Superiority armed"
		# wherever it shows (a Grasp copy of it said "Armed")
		bits.append("Superiority armed")
	if p.lethargic:
		bits.append("Slowed")   # Aura's one word, as on its badge and its result (Ben, Stage 7e B3; it was "Lethargic")
	# 0.38.0d (Ben's card, fix round B): a lender's one tag names where the die went, "Lent to P3" (it was "1 die out",
	# "Lent a die to P3" and "Die taken" on three screens); the taker's row has the die, ringed or in its dashed slot
	var to: Array = []
	for l in s.loans:
		if l.owner == i and not to.has(int(l.taker)):
			to.append(int(l.taker))
	for t in to:
		bits.append(lent_tag(t))
	return " · ".join(bits)


## The lender's tag (0.38.0d): "Lent to P3" ("Lent to you" for the one person at a CPU table).
func lent_tag(taker: int) -> String:
	return "Lent to %s" % tag_to(taker)


## Dice this seat has lent and not had back.
func _lent(i: int) -> int:
	var n := 0
	for l in s.loans:
		if l.owner == i:
			n += 1
	return n


## The seat with the most points; -1 on a tie for the most (no crown on a tie: a tie for the win is a draw, Stage 10b)
## and before anyone scores.
func _leader(shown := false) -> int:
	var best := -1
	var pts: Array = []
	for i in s.seats.size():
		pts.append(_shown_pts(i) if shown else s.seats[i].points)
	# a tie for the lead: no one leads (Ben, 2026-12-07: a tie for the win is a shared draw, and the 7e tie crown, which
	# went to the later seat, goes)
	for i in s.seats.size():
		if best < 0 or pts[i] > pts[best]:
			best = i
	if best < 0 or pts[best] == 0:
		return -1
	for i in s.seats.size():
		if i != best and pts[i] == pts[best]:
			return -1
	return best


## The note under the ledger's Roll row (Stage 8g): what the roll's own number includes, and the roll's notes that are not
## points; "" for none. "incl. Slow Drip +40", "incl. Hubris +80", "Hubris lost", "incl. copied 6", "incl. Whisper +20",
## "Slowed", "Out of Purgatory", joined by " · " where a roll has two (Slowed with Hubris). One ability a turn, so a roll
## has at most one bonus. The match log keeps the full sentences.
func _roll_note(i: int) -> String:
	if i != s.turn or last_r.is_empty() or s.phase == Rules.FATE or s.phase == Rules.SWAP:
		return ""
	var r := last_r
	var bits := []
	# 0.38.0d: whole sentences, for the ledger card under its Roll row (the breakdown line's "(incl. Hubris +80)" is gone)
	if r.get("hubris", "") == "won":
		bits.append("Hubris won: the roll scores %d more." % int(s.cfg.hubris_win_add))
	elif r.get("hubris", "") == "lost":
		# Stage 10b4, quick win 5: by how much; the words since Stage 10c (Ben, 2026-12-08, card "\"needed to beat 100\" (Rec.)"):
		# the number to beat itself, not the lowest score that beats it
		bits.append("Hubris lost: you needed to beat %d and rolled %d." % [int(r.beat), Rules.score(s.cfg, r.faces)])
	if r.get("glance", 0) > 0:
		bits.append("Glance copied the %d in this roll." % r.glance)
	if r.get("drip", false):
		bits.append("Slow Drip added %d." % int(s.cfg.drip_gain))
	if bits.is_empty() and not shares[i][0].is_empty():
		# Lust's Whisper: "Whisper +20" -> "Whisper added 20."
		var w: String = str(shares[i][0])
		var cut: int = w.rfind(" ")
		var amt: String = w.substr(cut + 1)
		bits.append("%s %s %s." % [w.left(cut), "took" if amt.begins_with("-") or amt.begins_with("−") else "added", amt.trim_prefix("+").trim_prefix("-").trim_prefix("−")])
	if r.get("aura", false):
		bits.append("You were slowed: one die rolled twice and kept the lower.")
	if r.get("escaped", false):
		bits.append("You rolled out of Purgatory.")
	return " · ".join(bits)


## Points this seat still needs to win the final round: the leader's score less theirs, plus 1 (a tie for it is a draw,
## Stage 10b). 0 for the one seat that holds the highest score alone.
func need_to_win(seat: int) -> int:
	var fl := Rules.final_leader(s)
	if fl < 0 or (fl == seat and not Rules.final_tied(s)):
		return 0
	return maxi(0, s.seats[fl].points - s.seats[seat].points + 1)


## A button's one short line from what the rules say: its cost, Free, Used, or when it works.
func _short(key: String, why: String) -> String:
	if why == "":
		if key == "spark":
			return "Free"
		if Sins.tier(key) == 2:
			return "Free" if Rules.free_attack(s, s.turn, key) else "%d points" % Sins.cost(s.cfg, key)
		if key == "hubris":
			return "Beat %d" % Rules.hubris_target(s)
		if key == "glance":
			var gp := Rules.glance_pick(s, s.turn)
			return "Copy a %d" % Rules.glance_face(s, s.turn, s.seats[gp[0]].last_roll[gp[1]]) if not gp.is_empty() else "Free"
		return "Free"
	if why == "Before you roll.":
		return "Before your roll"
	if why == "After your roll.":
		return "After your roll"
	if why == "Before scoring.":
		return "Before scoring"
	if why == "No abilities in Purgatory.":
		return "No abilities in Purgatory"
	if why == "Already used this turn.":
		return "used this turn"
	if why == Rules.ONE_A_TURN:
		return "one ability a turn"
	if why == Rules.NO_SPARK:
		return "No 5 or 6"
	if why == Rules.TWO_RUNNING:
		return "Next turn"
	if why == Rules.asleep_text(s.cfg):
		return "Round %d" % int(s.cfg.abilities_round)
	if why == Rules.whisper_save_text(s.cfg):
		return "Need %d" % int(s.cfg.whisper_save_cost)
	if why == Rules.NO_CHARM_PURGATORY:
		return "In Purgatory"
	if why == Rules.BOUGHT_NO_FEAST:
		return "Not after a buy"   # Stage 11d1c: no die bought on a turn you Feast
	if why == Rules.OWN_TURN_TWO:
		return "Your turn only"
	if why.begins_with("Costs "):
		return "Need %d" % Sins.cost(s.cfg, key)
	if why == Rules.whisper_cross_text(s.cfg):
		return "To %d" % int(s.cfg.win)
	if why.begins_with("No other player shows") or why.begins_with("No die higher than"):
		return "No higher die"
	if why.begins_with("No Tier 1"):
		return "Nothing to copy"
	if why.begins_with("No die showing 1,\u00a02\u00a0or\u00a03"):
		return "No low die"
	if why.begins_with("No die showing 4,\u00a05\u00a0or\u00a06"):
		return "No 4,\u00a05\u00a0or\u00a06"
	if why.begins_with("No one can go below"):
		return "2 dice left"
	if why == "Not the same target twice running.":
		return "Not twice in a row"   # 0.38.0c (audit row 16: "the last target twice" misread)
	if why == "Wait for the roll to be scored.":
		return "After scoring"
	if why == "One Tier 1 a turn." or why == "One Tier 2 a turn.":
		return "one ability a turn"
	if why.begins_with("They do not have") or why.begins_with("They have neither"):
		return "Can’t pay"
	if why == "They have not rolled yet.":
		return "No roll yet"
	if why.begins_with("You scored"):
		return "Scored %d+" % int(s.cfg.drip_under)
	if why == "Not used this round.":
		return "Not used"
	if why == "Not your turn.":
		return "Not your turn"
	if why == "Already armed.":
		return "Superiority armed"
	if why == "No one has rolled yet.":
		return "No roll yet"
	if why == "Once a round.":
		return "Once a round"
	return why.trim_suffix(".")   # never a vague "Not now": the rules' own reason


func _view_handover() -> void:
	var p = s.seats[s.turn]
	var lines: Array = news[s.turn].slice(maxi(0, news[s.turn].size() - 3)) if news.size() > s.turn else []
	_page_pass(s.turn, "%s · %d points%s" % [sin_name(s.turn), p.points, " · in Purgatory" if p.purgatory else ""], "ready", "I’m %s" % seat_name(s.turn), _on_ready, lines)


# ---- pass the phone

var pass_name: Label   # the pass-the-phone page's name


# ---- the final round, points and dice

## FINAL ROUND: the match log gets a line when it starts and each time the score to beat changes (the banner is drawn
## with the turn screen).
func _final_round() -> void:
	var w := Rules.final_leader(s)
	if w < 0 or s.phase == Rules.OVER:
		if w < 0:
			final_seen = ""
		return
	var pts: int = s.seats[w].points
	var key := "%d:%d:%d" % [s.round_number, w, pts]
	if key != final_seen:
		if final_seen == "":
			# Stage 11d3: the final round starts: crossing 1000 plays on the turn page (_effects); the top bar's plank waits
			cross_due = {"w": w, "pts": pts, "turn": s.turn_count}
			cross_hold = animate
		log.add(s.round_number, who(w), ("FINAL ROUND: on %d, the score to beat" if final_seen == "" else "the score to beat is now %d") % pts, 0, pts)
		final_seen = key


## A seat's points: counted from the last total shown to the new one, with a gold (gained) or red (lost) flash.
func _show_points(i: int, to: int) -> void:
	var lbl: Label = panels[i].points
	if i == s.turn and pops_playing():
		# 0.38.0e item 1: the turn player's plate steps with THIS TURN as each pop lands (_pops_total), not on its own count
		_pops_total(int(pop_run.shown))
		return
	if i == s.turn and count_running():
		_follow_total(int(count_run.shown))   # ... and counts with THIS TURN when it counts (item 1's extension)
		return
	var was: int = seen_points[i] if seen_points.size() > i else to
	while seen_points.size() <= i:
		seen_points.append(to)
	lbl.text = str(to)
	if was == to or not animate or not lbl.is_inside_tree():
		if panels[i].get("active", false) or not panels[i].has("active"):
			seen_points[i] = to
		return
	seen_points[i] = to
	_moment()   # a plate's count
	var from := was
	if (hit_due.has(i) or hit_reveal.has(i)) and to != was:
		# Stage 11d3, the hit: the plate counts down over HIT_COUNT_S in red, then bone; 0.38.0d: a gain (Tribute) counts
		# up in gold, as the gain's flash was, with its matching pop
		lbl.modulate = Color(1.0, 0.36, 0.34) if to < was else Color(1.0, 0.85, 0.45)
		lbl.text = str(from)
		var th := _skippable(lbl.create_tween(), not s.seats[i].cpu)   # Stage 13b: a hit on a person at full length
		th.tween_interval(HIT_COUNT_AT + pop_delay(i))   # Stage 12c: a beat after the glow and the change; 0.38.0d: with its pop
		th.tween_method(func(v: float): lbl.text = str(int(round(v))), float(from), float(to), HIT_COUNT_S)
		th.tween_property(lbl, "modulate", Color.WHITE, 0.1)
		return
	lbl.modulate = Color(1.0, 0.85, 0.45) if to > was else Color(1.0, 0.5, 0.45)
	lbl.text = str(from)   # session 11: the count's first value until its tween first steps (it showed the end value first)
	var t := lbl.create_tween().set_parallel(true)
	t.tween_method(func(v: float): lbl.text = str(int(round(v))), float(from), float(to), ANIM_POINTS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(lbl, "modulate", Color.WHITE, ANIM_FLASH)


## The dice of a seat's last roll that are new since the last redraw come in, one after another, ANIM_DIE_STEP apart
## (Stage 8f): each is cast where it lies in a small ember flare (_flare_at) and its face forms and settles there
## (_die_pose), its box fading in where the row put it; on the table the roll's sound starts it and each die meeting the
## felt asks for its sound and haptic (_land_fx). Rivals' rows the same, without the sounds. With Reduce Motion on the
## dice only fade in where they lie, with no flare and no settle (Ben, Stage 7e card E1; Stage 8f), with the same sounds
## and haptics at the same moments. Still or headless: nothing. The last die's settle ends at _reveal_time, when the
## score, tokens and button come back.
func _pop_dice(i: int, roll: Array, holder: Control) -> void:
	# Stage 12j: a seat whose dice were not drawn since the match came up (null) takes its roll as shown. Until 12j every
	# missing seat below i was filled with seat i's roll, so after Continue a rival drawn first gave the turn player an
	# empty "last shown" roll and their roll, already made, was cast again on the resumed turn.
	while seen_rolls.size() <= i:
		seen_rolls.append(null)
	if seen_rolls[i] == null:
		seen_rolls[i] = roll.duplicate()
	var was: Array = seen_rolls[i]
	if not animate or was == roll or not holder.is_inside_tree():
		return
	seen_rolls[i] = roll.duplicate()
	if was.size() == roll.size() + 1:
		var left: Array = was.duplicate()
		var gone_only := true
		for f in roll:
			if left.has(f):
				left.erase(f)
			else:
				gone_only = false
		if gone_only:
			return   # a die left the row (Feast, a die lent): the others stay as they are
	var k := 0
	var on_table: bool = holder == tray
	if on_table:
		land_tweens = []
	var dice: Array = holder.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0)
	var moving := 0
	for jd in dice.size():
		var j0: int = int(dice[jd].get_meta("fi", jd))
		if not (j0 < was.size() and j0 < roll.size() and was[j0] == roll[j0] and was.size() == roll.size()):
			moving += 1
	var step: float = _die_step(moving)
	for jd in dice.size():
		var d: Control = dice[jd]
		var j: int = int(d.get_meta("fi", jd))   # a crowded rival row skips some of the roll's dice (Stage 11h)
		if j < was.size() and j < roll.size() and was[j] == roll[j] and was.size() == roll.size():
			continue
		var delay: float = k * step
		if on_table and k == 0:
			_dice_fx("dice_roll", 0, 0.05, ROLL_DB)
		d.modulate.a = 0.0
		var t := d.create_tween().set_parallel(true)
		if on_table:
			land_tweens.append(t)   # Stage 12b: a tap on the table ends the reveal, the landing included
		t.tween_property(d, "modulate:a", 1.0, ANIM_DIE * DIE_FORM_PART).set_delay(delay)
		var art = d.get_meta("pips") if d.has_meta("pips") else null
		if art is _Face and not reduce_motion:
			var tilt0: float = deg_to_rad(DIE_TILT_DEG) * (1.0 if k % 2 == 0 else -1.0)
			_die_pose(0.0, art, tilt0)
			t.tween_method(_die_pose.bind(art, tilt0), 0.0, 1.0, ANIM_DIE).set_delay(delay)
		if not reduce_motion:
			# the flare where it lands, read from the die's place when it starts (the row is laid out by then)
			t.tween_callback(_flare_at.bind(weakref(d), page_gen)).set_delay(delay)
		if on_table and delay - last_land >= LAND_GAP - 0.0001:
			# meeting the felt: its sound and haptic (Reduce Motion keeps them: it removes movement only), at most one each
			# LAND_GAP, decided here on the dice's own schedule (game time, so a recording at a fixed rate keeps it)
			last_land = delay
			var gen := page_gen
			_after(delay + ANIM_DIE * DIE_FORM_PART, func(): if gen == page_gen: _land_fx())
		d.set_meta("settle_at", delay + ANIM_DIE)   # Stage 12b: no pop on this die before it has settled
		k += 1
	if k > 0:
		_moment()   # dice cast in their flares
	last_land = -INF


var last_land := -INF   # _pop_dice: the last landing given a sound in this roll (seconds from its start)
var land_tweens: Array = []   # Stage 12b: the table's dice landing now (a tap skips them with the reveal)


## Stage 12b: the gap between one die's landing and the next: ANIM_DIE_STEP, closer for a big roll so the landing is
## never longer than LAND_SPREAD_MAX from the first die to the last (nine dice: 0.45 s, not 0.8).
func _die_step(n: int) -> float:
	if n <= 1:
		return ANIM_DIE_STEP
	return minf(ANIM_DIE_STEP, LAND_SPREAD_MAX / float(n - 1))


## A die landed on the table or in the pot: dice poker's landing sound (a placeholder) and a short haptic.
func _land_fx() -> void:
	_dice_fx("die_land", LAND_BUZZ_MS, 0.08, LAND_DB)


## The table's big +N counts up from +0 in steps of SCORE_COUNT_STEP after delay (the last die has landed), a tick for a
## step at most each TICK_GAP of the count's own time (rate-limited), and a haptic when it ends on +N. The counting stays
## with Reduce Motion on (it is not a movement: docs/layout-v2.md, "Motion"). Only the look counts: the match has the
## points already. after: "from 630" and the ledger, shown (faded in) when the count lands (Stage 8e; Stage 8g); [] for none.
func _count_score(lbl: Label, n: int, delay: float, after: Array = []) -> void:
	var m: int = maxi(1, int(ceil(float(n) / float(maxi(1, SCORE_COUNT_STEP)))))
	var state := {"shown": -1, "tick_at": -INF}
	var gen := page_gen
	lbl.text = "+0"
	lbl.set_meta("counting_to", n)
	_count_follow(gen, 0)
	var step := func(v: float) -> void:
		var val: int = mini(n, int(floor(v * m + 0.0001)) * SCORE_COUNT_STEP)
		if val == int(state.shown) or not is_instance_valid(lbl):
			return
		state.shown = val
		lbl.text = "+%d" % val
		_count_follow(gen, val)
		var at: float = v * SCORE_COUNT
		if val > 0 and at - float(state.tick_at) >= TICK_GAP - 0.0001:
			state.tick_at = at
			ticks += 1
			_dice_fx("tick", 0, 0.03, TICK_DB)
	var done := func() -> void:
		if is_instance_valid(lbl):
			lbl.text = "+%d" % n
			lbl.remove_meta("counting_to")
		_count_follow(gen, n)
		if gen == page_gen:
			count_run = {}
		for line in after:
			if line != null and is_instance_valid(line):
				line.create_tween().tween_property(line, "modulate:a", 1.0, 0.15)
		_dice_fx("", SCORE_BUZZ_MS)
	var tw := lbl.create_tween()
	tw.tween_interval(delay)
	tw.tween_method(step, 0.0, 1.0, SCORE_COUNT)
	tw.tween_callback(done)


## The big number counts from one total change to another (Stage 11a: after a change later in the turn), up or down, in
## steps of SCORE_COUNT_STEP over SCORE_COUNT, a tick at most each TICK_GAP, and a haptic when it lands. As the roll's
## count, it stays with Reduce Motion on (not a movement); still and headless the number is whole at once (not called).
func _count_change(lbl: Label, from: int, to: int) -> void:
	var span: int = absi(to - from)
	var m: int = maxi(1, int(ceil(float(span) / float(maxi(1, SCORE_COUNT_STEP)))))
	var dir: int = 1 if to > from else -1
	var state := {"shown": from, "tick_at": -INF}
	var gen := page_gen
	lbl.text = _sgn(from)
	lbl.set_meta("counting_to", to)
	_count_follow(gen, from)
	var step := func(v: float) -> void:
		var val: int = from + dir * mini(span, int(floor(v * m + 0.0001)) * SCORE_COUNT_STEP)
		if val == int(state.shown) or not is_instance_valid(lbl):
			return
		state.shown = val
		lbl.text = _sgn(val)
		_count_follow(gen, val)
		var at: float = v * SCORE_COUNT
		if at - float(state.tick_at) >= TICK_GAP - 0.0001:
			state.tick_at = at
			ticks += 1
			_dice_fx("tick", 0, 0.03, TICK_DB)
	var tw := lbl.create_tween()
	tw.tween_method(step, 0.0, 1.0, SCORE_COUNT)
	tw.tween_callback(func() -> void:
		if is_instance_valid(lbl):
			lbl.text = _sgn(to)
			lbl.remove_meta("counting_to")
		_count_follow(gen, to)
		if gen == page_gen:
			count_run = {}
		_dice_fx("", SCORE_BUZZ_MS))


var ticks := 0   # ticks asked for by the score's count so far (the tests read it)


## ---- Stage 12b: the roll's reveal (Ben after 0.36.0: "Too much at once", "Too slow in places", "Not enough punch";
## the stages file's 12b plan: the roll first, for Ben to approve before the other moments). On the game's own clock,
## one tween over the reveal's time driving _reveal_pose, so a tap ends it in one step (_on_reveal_tap) and the tests step
## it. Once the dice have landed (reveal_at): each scoring die in row order pops (its face up to POP_SCALE and back over
## POP_S) with its points floating up over it ("+40"), POP_GAP apart, each gap POP_DECAY of the last and never under
## POP_GAP_MIN; the big number counts up with each pop (a tick each); the dice that score nothing dim over DIM_S as the
## first pop starts (they land lit). Then the number ends on a punch (PUNCH_SCALE and back over PUNCH_S) as the total's
## pill comes in with a flash; a bonus that is not a die (Slow Drip, Hubris) joins the number at the punch. Only then do
## the tokens, the bottom button and the hint light (AFTER_FADE), and the plates take the new totals (_reveal_now). Reduce
## Motion: fades only (no pop, rise or punch; the number still counts, as before, and the pill still flashes).

signal revealed   # _reveal_now has run: the roll's new totals are on the plates and the tokens light
var rev := {}            # the reveal under way: {pops, lows, span, big, sum, shown, gen}; {} when none
var rev_tween: Tween     # the tween that drives it
var rev_after := 0.45    # how long after the landing the last roll's reveal ends (reveal_after)
## From the roll's tap: when the plates take their new totals and the tokens light (_reveal_now), and when the big number
## has landed. The even count: reveal_at and reveal_at + SCORE_COUNT; the pops: both at the punch's end. What waits for the
## roll (a hit, crossing 1000, a token gone free) reads these, so it keeps its place whichever reveal plays.
var rev_now_at := 0.0
var rev_count_at := 0.0
const COST_RED := Color(1.0, 0.36, 0.34)   # Stage 12c: the Whisper's cost step, the hit's count red (_show_points)


## How long after the last die has settled (reveal_at) the reveal of the roll on the page ends (taps back, the tokens lit): the pops'
## span and the fade after it, or SCORE_COUNT for the even count. The tests wait on it.
func reveal_after() -> float:
	return rev_after


## The pops of seat i's new roll on the table: one for each die on the tray that scores, in row order, with its time
## from the landing. Stage 12c (Ben's decision 3): a Whisper swap that saved a falling roll paid its cost with the roll
## (the turn's last step, _turn_step): the pops count the dice, then the cost is its own last step, a beat after the last
## pop (pop_cost: the number drops by it in red, with a tick), then the punch. [] when the dice's points still do not add
## up to the number shown with that (then the number counts as before, _count_score).
var pop_cost := {}   # Stage 12c: {"n": the cost, "at": its time from the landing} for the reveal being planned; {} for none
func _pop_plan(i: int, big: int) -> Array:
	pop_cost = {}
	if i != s.turn or tray == null or not is_instance_valid(tray):
		return []
	var out := []
	var sum := 0
	var at := 0.0
	var gap := POP_GAP
	var start: float = _reveal_start()
	for d in tray.get_children():
		if not d.has_meta("face"):
			continue
		var pts: int = Rules.face_score(s.cfg, int(d.get_meta("face")))
		if pts <= 0:
			continue
		at = maxf(at, float(d.get_meta("settle_at", 0.0)) - start)   # a die still settling pops when it has settled
		out.append({"die": d, "pts": pts, "at": at})
		sum += pts
		at += gap
		gap = maxf(POP_GAP_MIN, gap * POP_DECAY)
	if out.is_empty():
		return []
	if sum > big:
		var last: Array = turn_steps[-1] if not turn_steps.is_empty() else []
		if last.size() < 2 or str(last[0]) != SHORT.whisper or int(last[1]) != big - sum:
			return []
		pop_cost = {"n": sum - big, "at": at}   # the next beat after the last pop
	return out


## When the reveal starts, from the roll's tap: as the last die to come touches the table (its settle after that is
## its own; _pop_plan keeps a die from popping before it has settled).
func _reveal_start() -> float:
	return maxf(0.0, reveal_at - ANIM_DIE * (1.0 - DIE_FORM_PART))


## Starts the reveal (the dice are landing; reveal_at is when the last one has settled).
func _score_reveal(i: int, big: int, pops: Array, bottom: Control) -> void:
	var lows := []
	for d in tray.get_children():
		if d.has_meta("face") and Rules.face_score(s.cfg, int(d.get_meta("face"))) == 0:
			var art = d.get_meta("pips") if d.has_meta("pips") else null
			if art is _Face:
				art.dim = false
				var m: ShaderMaterial = _Face._dim_material().duplicate()
				m.set_shader_parameter("light", 1.0)
				m.set_shader_parameter("gray", 0.0)
				art.material = m   # its own, to dim over DIM_S; the shared one again at the end
				lows.append(art)
	var sum := 0
	for p in pops:
		sum += int(p.pts)
		var f := _cinzel_label("+%d" % int(p.pts), 15, Kit.ink("title"), true)
		f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		f.modulate.a = 0.0
		f.set_meta("pop_float", true)
		fx_layer.add_child(f)
		p["float"] = f
	var span: float = float(pops[-1].at) + POP_S + PUNCH_S
	var cost: Dictionary = pop_cost
	if not cost.is_empty():
		span = float(cost.at) + POP_S + PUNCH_S   # the cost's own beat before the punch
	var start: float = _reveal_start()
	rev_after = start + span + AFTER_FADE - reveal_at
	rev_now_at = start + span
	rev_count_at = start + span
	rev = {"pops": pops, "lows": lows, "span": span, "big": big, "sum": sum, "shown": 0, "seat": i, "gen": page_gen, "start": start, "bottom": bottom, "cost": cost}
	score_label.text = "+0"
	score_label.set_meta("counting_to", big)
	var tw := score_label.create_tween()
	rev_tween = tw
	tw.tween_interval(start)
	tw.tween_method(_reveal_pose, 0.0, span, span)
	tw.tween_callback(_reveal_now.bind(page_gen))
	tw.tween_method(_reveal_pose, span, span + AFTER_FADE, AFTER_FADE)
	tw.tween_callback(_reveal_end)


## The reveal at t seconds after the landing (see the section's top).
func _reveal_pose(t: float) -> void:
	if rev.is_empty() or int(rev.gen) != page_gen:
		return
	var span: float = rev.span
	var punch: float = span - PUNCH_S
	var shown := 0
	for p in rev.pops:
		var u: float = (t - float(p.at)) / POP_S
		var art = p.die.get_meta("pips") if is_instance_valid(p.die) and p.die.has_meta("pips") else null
		if art is _Face and not reduce_motion and u >= 0.0:   # before its pop the die is its landing's (still settling)
			var k: float = 1.0 + (POP_SCALE - 1.0) * sin(PI * u) if u < 1.0 else 1.0
			art.pose(0.0, 0.0, Vector2(k, k), 0.0)
		if t >= float(p.at):
			shown += int(p.pts)
		var f: Label = p.float
		if is_instance_valid(f) and is_instance_valid(p.die):
			var v: float = (t - float(p.at)) / POP_FLOAT_S
			var a := 0.0
			if v >= 0.0 and v < 1.0:
				a = clampf(v / 0.15, 0.0, 1.0) * clampf((1.0 - v) / 0.4, 0.0, 1.0)
			f.modulate.a = a
			var r: Rect2 = p.die.get_global_rect()
			var to_fx: Transform2D = fx_layer.get_global_transform().affine_inverse()
			var top: Vector2 = to_fx * Vector2(r.get_center().x, r.position.y)
			var rise: float = 0.0 if reduce_motion else px(POP_FLOAT_PT) * (1.0 - pow(1.0 - clampf(v, 0.0, 1.0), 2.0))
			f.size = Vector2(r.size.x * 2.0, f.get_minimum_size().y)
			f.position = top - Vector2(f.size.x / 2.0, f.size.y + rise)
	var cost: Dictionary = rev.get("cost", {})
	var paying: bool = not cost.is_empty() and t >= float(cost.at) and t < punch
	if paying:
		shown -= int(cost.n)   # Stage 12c: the Whisper's cost, its own step (red until the punch)
	if t >= punch:
		shown = int(rev.big)   # a bonus that is not a die joins at the punch
	if shown != int(rev.shown):
		rev.shown = shown
		ticks += 1
		_dice_fx("tick", 0, 0.03, TICK_DB)
	if is_instance_valid(score_label):
		score_label.text = "+%d" % shown
		var ink: Color = COST_RED if paying else Color.WHITE
		score_label.modulate = Color(ink, clampf(t / 0.1, 0.0, 1.0))
		score_label.pivot_offset = score_label.size / 2.0
		var pu: float = (t - punch) / PUNCH_S
		var k2: float = 1.0 + (PUNCH_SCALE - 1.0) * sin(PI * pu) if pu > 0.0 and pu < 1.0 and not reduce_motion else 1.0
		score_label.scale = Vector2(k2, k2)
	for art in rev.lows:
		if is_instance_valid(art) and art.material is ShaderMaterial:
			var d: float = clampf(t / DIM_S, 0.0, 1.0)
			art.material.set_shader_parameter("light", lerpf(1.0, _Face.DIM_LIGHT, d))
			art.material.set_shader_parameter("gray", lerpf(0.0, _Face.DIM_GRAY, d))
	if total_box != null and is_instance_valid(total_box):
		var pv: float = clampf((t - punch) / PUNCH_S, 0.0, 1.0)
		var fl: float = 1.0 + PILL_FLASH * (1.0 - pv) if t >= punch else 1.0
		total_box.modulate = Color(fl, fl, fl, clampf((t - punch) / (PUNCH_S * 0.4), 0.0, 1.0))
	var lit: float = clampf((t - span) / AFTER_FADE, 0.0, 1.0)
	for n in [token_row, rev.bottom, title]:   # the page's bottom button, as the page build hid it
		if n != null and is_instance_valid(n):
			n.modulate.a = lit * _rest_a(n)


## The reveal has ended (or was skipped): every piece at rest, the dim dice on the shared dim again.
func _reveal_end() -> void:
	if rev.is_empty():
		return
	_reveal_pose(float(rev.span) + AFTER_FADE)
	for p in rev.pops:
		if is_instance_valid(p.float):
			p.float.queue_free()
		var art = p.die.get_meta("pips") if is_instance_valid(p.die) and p.die.has_meta("pips") else null
		if art is _Face:
			art.pose(0.0, 0.0, Vector2.ONE, 0.0)
	for art in rev.lows:
		if is_instance_valid(art):
			art.material = null
			art.dim = true
	if is_instance_valid(score_label):
		score_label.text = "+%d" % int(rev.big)
		score_label.scale = Vector2.ONE
		score_label.modulate = Color.WHITE
		score_label.remove_meta("counting_to")
	if total_box != null and is_instance_valid(total_box):
		total_box.modulate = Color.WHITE
	_dice_fx("", SCORE_BUZZ_MS)
	rev = {}


## A tap while the roll is revealed: the landing and the reveal end at once (Ben's brief: "Tap to skip ends it at once").
func _on_reveal_tap(ev: InputEvent) -> void:
	var down: bool = (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed)
	if down:
		skip_reveal()


func skip_reveal() -> void:
	for tw in land_tweens:
		if tw != null and tw.is_valid():
			tw.custom_step(100.0)
	land_tweens = []
	if rev_tween != null and rev_tween.is_valid():
		rev_tween.custom_step(100.0)
	elif holding:
		_reveal_now(page_gen)


## ---- 0.38.0d: the pops (see the Pops exports). The turn player's changes after the roll, each where it happened, one
## after another, into THIS TURN. One tween on the page's moments layer drives them (_pops_pose), so it dies with the
## page: a redraw drops it (a _moment: never shown doubled) and the new page shows the numbers already landed, because a
## change pops once (pop_seen). A tap anywhere lands every waiting pop at once (pops_land, from _input) and still does
## what it touched: no button waits on a pop. The plan is made before the plates are drawn (_pops_prepare), so the
## seat it came from starts its own matching pop (the hit, _hit_start) as this one starts (pop_seat_at).
##
## State machine: none -> planned (_pops_prepare: changes since the last page, the turn already shown since its roll,
## motion on, the turn page) -> playing (_pops_play, each pop: at its source, its POP_S pop, held to POP_HOLD_S, flying
## over POP_FLIGHT_S easing in, landing: THIS TURN counts by it and punches over PUNCH_S; the next pop starts as one
## lands) -> landed (_pops_end: the number whole, the nodes freed). Interrupted by: a tap (pops_land: landed at once), a
## redraw (the page and the tween are dropped; the new page is landed). Still or headless: never planned. Reduce Motion:
## each pop fades in and out at its source with no flight or punch, and THIS TURN takes its amount as it fades out.
var pop_seen := 0           # turn_steps already popped this turn (a step pops once)
var pops_now: Array = []    # this page's pops, planned: [{src, ref, n, at}]
var pop_seat_at := {}       # seat -> when its pop starts on this page (its matching pop on the plate starts then)
var pop_run := {}           # the pops playing: {pops, from, score, gen, span, shown, tick_at, drawer}; {} when none
var pop_tween: Tween
var pops_played := 0        # pops started so far (the tests read it)


## Plans the pops for the turn page being built: every part of every step since the last page, in order, POP_HOLD_S +
## POP_FLIGHT_S apart (one lands as the next starts). None unless the turn's roll was already shown on a page.
func _pops_prepare() -> void:
	if not pop_run.is_empty():
		_moment()   # a redraw mid-pop: the old page (its number mid-count) is dropped, not faded over this one
		_pops_end(int(pop_run.gen), false)   # this page shows the numbers landed; nothing pops again
	pops_now = []
	pop_seat_at = {}
	if big_turn != s.turn_count or not animate or view != "turn":
		pop_seen = turn_steps.size()
		return
	var at := 0.0
	var seat_free := {}   # 0.38.0d part 3: seat -> when the last pop shown there (the hit on its plate included) is gone
	for k in range(mini(pop_seen, turn_steps.size()), turn_steps.size()):
		var st: Array = turn_steps[k]
		for part in (st[3] if st.size() > 3 else []):
			var n: int = int(part[2])
			if n == 0:
				continue
			var src: String = str(part[0])
			var ref = int(part[1]) if src != "button" else str(part[1])
			if src == "seat":
				# 0.38.0d part 3 (Ben's card "Above plate, one at a time (Recommended)"): one pop at a time on a seat. The
				# first pop from a seat starts with that seat's own pop over its plate (the matching pair, Ben's card
				# "Matching pop (Recommended)"); a later pop from the same seat waits until every earlier one there is
				# gone (in c36 Superiority's −20 sat beside P4's own −20 and read as −40)
				var i: int = int(ref)
				if pop_seat_at.has(i):
					at = maxf(at, float(seat_free.get(i, 0.0)))
				else:
					pop_seat_at[i] = at
					if hit_due.has(i):
						seat_free[i] = at + hit_gone_after(i)
				seat_free[i] = maxf(float(seat_free.get(i, 0.0)), at + POP_HOLD_S + POP_FLIGHT_S)
			pops_now.append({"src": src, "ref": ref, "n": n, "at": at})
			at += POP_HOLD_S + POP_FLIGHT_S
	pop_seen = turn_steps.size()


## When seat i's matching pop starts on this page: its own pop's start, or the first pop's (Tribute paid with a change).
func pop_delay(i: int) -> float:
	if pops_now.is_empty():
		return 0.0
	return float(pop_seat_at.get(i, 0.0))


## 0.38.0d part 3: the pops' clock against seat i's hit's (_skippable: a CPU's moments run at CPU_MOMENT_SPEED, a hit on
## a person, or by a person, at full length). Both are the clocks' speeds; a time on the pops' clock is this times one
## on the hit's.
func pop_hit_ratio(i: int) -> float:
	var k_pop: float = CPU_MOMENT_SPEED if cpu_turn() else 1.0
	var k_hit: float = CPU_MOMENT_SPEED if cpu_turn() and not hit_full(i) else 1.0
	return k_pop / k_hit


## Does seat i's hit run at full length on a CPU's turn (Stage 13b and 13c)?
func hit_full(i: int) -> bool:
	return i < s.seats.size() and (not s.seats[i].cpu or (hit_by >= 0 and hit_by < s.seats.size() and not s.seats[hit_by].cpu))


## How long, on the pops' clock, seat i's matching pop shows from its start (its float gone: _hit_start).
func hit_gone_after(i: int) -> float:
	return (HIT_FLOAT_AT + HIT_FLOAT_S * 0.95 / 0.9) * pop_hit_ratio(i)


## 0.38.0d part 5 (Ben's card "A: outlined, no backing (Recommended)"): a pop's number, the one look of every pop (the
## turn player's and a seat's matching pop over its plate). Its fill in col; round every glyph the outline, POP_OUTLINE_PT
## a side in POP_OUTLINE_COL; under it the shadow, the outline's shape grown by POP_SHADOW_GROW_PT, dropped
## POP_SHADOW_DROP_PT and blurred over POP_SHADOW_BLUR_PT either side of its edge: POP_SHADOW_LAYERS child labels drawn
## behind it, outlines only, from the narrowest to the widest, each faint, so where they all lie it is POP_SHADOW_ALPHA
## and it fades to nothing at the widest. The children follow the label's size, scale and fade (one node to place).
const POP_SHADOW_LAYERS := 6
## A Label's outline reaches outline_size / 4 pixels each side of a glyph (measured on Godot 4.7.2,
## scratch/build038d/s6/outline_probe.gd: outline_size 16 -> 4 px, 32 -> 8 px; the Label's box does not grow with it).
## tools/pop_contrast.py measures the drawn outline's width on every whole pop and says OUTLINE OFF if a Godot update
## changes this.
const OUTLINE_SIZE_PER_PX := 4.0
func _pop_label(text: String, col: Color) -> Label:
	var fs: int = fpx(POP_TEXT_PT)
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", pop_font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", POP_OUTLINE_COL)
	l.add_theme_constant_override("outline_size", int(round(POP_OUTLINE_PT * pt_k * OUTLINE_SIZE_PER_PX)))
	var a: float = 1.0 - pow(1.0 - POP_SHADOW_ALPHA, 1.0 / float(POP_SHADOW_LAYERS))
	var mid: float = POP_OUTLINE_PT + POP_SHADOW_GROW_PT
	for j in POP_SHADOW_LAYERS:
		var side: float = mid + POP_SHADOW_BLUR_PT * (2.0 * float(j) / float(POP_SHADOW_LAYERS - 1) - 1.0)
		var sh := Label.new()
		sh.text = text
		sh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sh.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.show_behind_parent = true
		sh.add_theme_font_override("font", pop_font)
		sh.add_theme_font_size_override("font_size", fs)
		sh.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		sh.add_theme_color_override("font_outline_color", Color(0, 0, 0, a))
		sh.add_theme_constant_override("outline_size", maxi(1, int(round(maxf(0.0, side) * pt_k * OUTLINE_SIZE_PER_PX))))
		sh.set_meta("pop_shadow", side)
		l.add_child(sh)
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sh.offset_top = POP_SHADOW_DROP_PT * pt_k
		sh.offset_bottom = POP_SHADOW_DROP_PT * pt_k
	return l


## 0.38.0d part 6 (Ben, 2026-12-15: "its also not centered"): every pop starts centered on its source by the box of its
## whole number's ink, sign included (not by its Label's box, whose line holds the font's ascent and descent: the ink
## sat 1.6 pt above the box's middle). The ink of label l's glyphs (one line; their outlines, without the pop's outline
## or shadow) in l's own pixels before its scale, where l lays its line out: Label.get_character_bounds of its first
## character gives the line's left and top, and the baseline is that top plus the line's ascent (checked on 4.7.2:
## scratch/build038d/s7/bounds_probe.gd, the bounds' height is the line's). From the outlines, so a new font, size or
## alignment needs nothing; the outlines are cached by font, size and text.
var ink_cache := {}
func _ink_rect(l: Label) -> Rect2:
	if l.text == "":
		return Rect2()
	var r: Rect2 = _line_ink(l)
	return Rect2(l.get_character_bounds(0).position + r.position, r.size)


## The ink of label l's glyphs (one line, as _ink_rect) from the top left of its line box: needs no layout, so a card can
## space two labels by their ink before they are drawn (0.38.0e step 8, _target_card's name and cost).
func _line_ink(l: Label) -> Rect2:
	if l.text == "":
		return Rect2()
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var key := "%d|%d|%s" % [f.get_instance_id(), fs, l.text]
	if not ink_cache.has(key):
		var tl := TextLine.new()
		tl.add_string(l.text, f, fs)
		var ts := TextServerManager.get_primary_interface()
		var x := 0.0
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for g in ts.shaped_text_get_glyphs(tl.get_rid()):
			var o: Vector2 = g.get("offset", Vector2.ZERO)
			var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
			for q in c.get("points", PackedVector3Array()):
				lo = Vector2(minf(lo.x, x + o.x + q.x), minf(lo.y, o.y + q.y))
				hi = Vector2(maxf(hi.x, x + o.x + q.x), maxf(hi.y, o.y + q.y))
			x += float(g.advance)
		if lo.x == INF:
			push_error("ink: no outlines for ‘%s’; its ink is its line" % l.text)
			ink_cache[key] = Rect2(Vector2.ZERO, tl.get_size())
		else:
			ink_cache[key] = Rect2(Vector2(lo.x, tl.get_line_ascent() + lo.y), hi - lo)
	return ink_cache[key]


## How far pop label l's drawing (its glyphs' ink, the outline and the shadow) reaches up (x) and down (y) from the
## middle of its ink (its pivot: _pop_place), in its own pixels before its scale (times its scale for the drawn reach).
func _pop_reach(l: Label) -> Vector2:
	var half: float = _ink_rect(l).size.y / 2.0
	var outline: float = float(l.get_theme_constant("outline_size")) / OUTLINE_SIZE_PER_PX
	var shadow: float = (POP_OUTLINE_PT + POP_SHADOW_GROW_PT + POP_SHADOW_BLUR_PT) * pt_k
	var drop: float = POP_SHADOW_DROP_PT * pt_k
	return Vector2(half + maxf(outline, shadow - drop), half + maxf(outline, shadow + drop))


## Puts pop label l with the middle of its ink at at (its parent's pixels), scaled k about that middle.
func _pop_place(l: Label, at: Vector2, k: float) -> void:
	l.size = l.get_minimum_size()
	var c: Vector2 = _ink_rect(l).get_center()
	l.pivot_offset = c
	l.position = at - c
	l.scale = Vector2(k, k)


## Where pop label l's ink is centered now (its parent's pixels).
func pop_center(l: Label) -> Vector2:
	return l.position + l.pivot_offset


## Starts the planned pops into score (THIS TURN), which shows from until the first lands.
func _pops_play(score: Label, from: int) -> void:
	_moment()   # the number and the pops move: the old page is dropped, not faded over this one
	var pops: Array = pops_now.duplicate(true)
	var to: int = from
	for p in pops:
		to += int(p.n)
	var drawer := _PopDrawer.new()
	drawer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drawer.set_anchors_preset(Control.PRESET_FULL_RECT)
	drawer.candle = BOARD_POOL_COL
	moment_layer.add_child(drawer)
	for p in pops:
		var l := _pop_label(MatchLog.signed(int(p.n)), BONE if int(p.n) > 0 else DANGER)
		l.set_meta("pop", int(p.n))
		l.modulate.a = 0.0
		moment_layer.add_child(l)
		p["label"] = l
	var span: float = float(pops[-1].at) + POP_HOLD_S + POP_FLIGHT_S + (0.0 if reduce_motion else PUNCH_S)
	pop_run = {"pops": pops, "from": from, "to": to, "score": score, "gen": page_gen, "span": span, "shown": from, "tick_at": -INF, "drawer": drawer, "dimmed": {}}
	# Session #11 (Ben's card "Yes, red like THIS TURN (Recommended)"): a hit on the turn player's own seat (Stage 11d3c,
	# a Spark of Rage out of turn) is known here, before _effects clears hit_due; its plate is red while THIS TURN is
	pop_run["hit_turn"] = int(hit_due.get(s.turn, 0)) < 0
	pops_played += pops.size()
	_pops_total(from)
	score.set_meta("counting_to", to)
	var tw := moment_layer.create_tween()
	var k: float = CPU_MOMENT_SPEED if cpu_turn() else 1.0   # a CPU's moments at its speed (_skippable), not skipped by a tap
	tw.set_speed_scale(k)
	tw.set_meta("speed", k)
	pop_tween = tw
	moment_tweens.append(tw)   # a CPU waits for it (moment_busy); a person's buttons do not
	tw.tween_method(_pops_pose, 0.0, span, span)
	tw.tween_callback(_pops_end.bind(page_gen))


## Lands every pop playing (a tap: _input). True if any were.
func pops_land() -> bool:
	if pop_run.is_empty() or pop_tween == null or not pop_tween.is_valid():
		return false
	pop_tween.custom_step(1000.0)
	return true


## Is a pop playing on this page?
func pops_playing() -> bool:
	return not pop_run.is_empty() and int(pop_run.gen) == page_gen and pop_tween != null and pop_tween.is_valid()


## Where pop p comes from now (global): the seat's dice row, the token paid with, or Feast's die burning away.
func _pop_from(p: Dictionary) -> Vector2:
	match str(p.src):
		"seat":
			var i: int = int(p.ref)
			if i >= 0 and i < panels.size():
				# part 6: the middle of the row's dice as drawn (the union of its shown children), not of a single die
				var row = panels[i].get("roll")
				if row != null and is_instance_valid(row) and row.is_inside_tree() and row.size.x > 0.0:
					var u := Rect2()
					for c in row.get_children():
						if c is Control and c.visible and c.size.x > 0.0:
							u = c.get_global_rect() if u.size == Vector2.ZERO else u.merge(c.get_global_rect())
					return (u if u.size != Vector2.ZERO else row.get_global_rect()).get_center()
				var pl = panels[i].get("plate")
				if pl != null and is_instance_valid(pl) and pl.is_inside_tree() and pl.size.x > 0.0:
					return pl.get_global_rect().get_center()
		"button":
			var b = btn.get(str(p.ref))
			if b != null and is_instance_valid(b) and b.is_inside_tree():
				return b.get_global_rect().get_center()
			if token_row != null and is_instance_valid(token_row):
				return token_row.get_global_rect().get_center()
		"die":
			if tray != null and is_instance_valid(tray):
				for c in tray.get_children():
					if c.has_meta("gone") and c.size.x > 0.0:
						return c.get_global_rect().get_center()
				return tray.get_global_rect().get_center()
	push_error("the pops: no place for %s" % str(p))
	return score_label.get_global_rect().get_center() if score_label != null and is_instance_valid(score_label) else Vector2.ZERO


## 0.38.0d part 4 (Ben's card "Same rule (Recommended)", as the plate pop's): a pop on a seat's dice row never covers
## that seat's name and score. Since part 6 (Ben, 2026-12-15: the rule protects the name-and-score text itself, not the
## band above the divider) the bottom of the ink of that seat's name and score (the plate's words: _ink_rect) in the
## moments layer's pixels, which the pop's whole reach (its ink, outline and shadow: _pop_reach) stays under; -INF for a
## pop from anywhere else. Where a pop centered on the row would cross it, it is set only as far lower as it must be.
func _pop_top(p: Dictionary) -> float:
	if str(p.src) != "seat":
		return -INF
	var i: int = int(p.ref)
	var pn = panels[i].get("plate") if i >= 0 and i < panels.size() else null
	if pn == null or not is_instance_valid(pn) or not pn.is_inside_tree() or pn.size.x <= 0.0:
		return -INF
	var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
	var bottom := -INF
	for w in pn.find_children("*", "Label", true, false):
		if w.is_visible_in_tree() and w.text != "":
			bottom = maxf(bottom, (inv * (w.get_global_transform() * _ink_rect(w))).end.y)
	if bottom == -INF:
		push_error("the pops: seat %d's plate has no words; its pops stay under the whole plate" % (i + 1))
		return (inv * pn.get_global_rect()).end.y
	return bottom


## Part 6: the words of the token for key (its lettering, not its frame), or null.
func _token_words(key: String) -> Control:
	var b = btn.get(key)
	if b == null or not is_instance_valid(b) or not b.has_meta("lettering"):
		return null
	var w = b.get_meta("lettering")
	return w if w != null and is_instance_valid(w) else null


## Part 6: how far a token's words are dimmed u seconds into the pop paid with it (0 not, 1 to POP_TOKEN_DIM): down with
## its fade-in, easing out; back over its flight, easing in. Reduce Motion: at once while it shows, back when it has faded.
func _token_dim_at(u: float) -> float:
	if u < 0.0:
		return 0.0
	if reduce_motion:
		return 1.0 if u < POP_HOLD_S + POP_FLIGHT_S else 0.0
	if u < POP_HOLD_S:
		var x: float = clampf(u / POP_TOKEN_DIM_S, 0.0, 1.0)
		return 1.0 - (1.0 - x) * (1.0 - x)
	var y: float = clampf((u - POP_HOLD_S) / POP_TOKEN_DIM_S, 0.0, 1.0)
	return 1.0 - y * y


## The pops at T seconds from their start.
func _pops_pose(T: float) -> void:
	if pop_run.is_empty() or int(pop_run.gen) != page_gen:
		return
	var score: Label = pop_run.score
	if not is_instance_valid(score):
		return
	var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
	var dst: Vector2 = inv * score.get_global_rect().get_center()
	var land: float = POP_HOLD_S + POP_FLIGHT_S
	var shown: int = int(pop_run.from)
	var punch := 1.0
	var paying := false
	var trails: Array = []
	var dims := {}   # part 6: a token's words -> how far they are dimmed now (0 not, 1 to POP_TOKEN_DIM)
	var light := 0.0   # 0.38.0e item 8: Reduce Motion's light on THIS TURN (0 none, 1 at its brightest)
	for p in pop_run.pops:
		var l: Label = p.label
		var u: float = T - float(p.at)
		var n: int = int(p.n)
		if str(p.src) == "button":
			var w: Control = _token_words(str(p.ref))
			if w != null:
				dims[w] = maxf(float(dims.get(w, 0.0)), _token_dim_at(u))
		if reduce_motion:
			if u >= POP_HOLD_S:
				shown += n   # THIS TURN takes it as it fades
				light = maxf(light, _reduce_light_at(u - POP_HOLD_S))
		elif u >= land:
			var c: float = clampf((u - land) / PUNCH_S, 0.0, 1.0)
			var steps: int = maxi(1, int(ceil(absf(n) / float(maxi(1, SCORE_COUNT_STEP)))))
			shown += int(round(float(n) * floor(c * steps + 0.0001) / float(steps)))
			if c < 1.0:
				punch = 1.0 + (PUNCH_SCALE - 1.0) * sin(PI * c)
				paying = paying or n < 0
		if not is_instance_valid(l):
			continue
		if u < 0.0:
			l.modulate.a = 0.0
			continue
		var src: Vector2 = inv * _pop_from(p)
		var top: float = _pop_top(p)
		if top > -INF:
			# never over the seat's name and score (its reach at the swell's largest, POP_SCALE); centered on the row
			# unless that would cross them, and then only as far down as it must (part 6; the push is kept for the tests)
			l.size = l.get_minimum_size()
			var low: float = top + _pop_reach(l).x * POP_SCALE
			l.set_meta("pop_push", maxf(0.0, low - src.y))
			src.y = maxf(src.y, low)
		var at: Vector2 = src
		var a := 1.0
		var k := 1.0
		if reduce_motion:
			a = clampf(u / POP_S, 0.0, 1.0) if u < POP_HOLD_S else clampf(1.0 - (u - POP_HOLD_S) / POP_FLIGHT_S, 0.0, 1.0)
		else:
			a = clampf(u / 0.08, 0.0, 1.0) if u < land else 0.0
			if u < POP_S:
				k = 1.0 + (POP_SCALE - 1.0) * sin(PI * u / POP_S)
			var v: float = clampf((u - POP_HOLD_S) / POP_FLIGHT_S, 0.0, 1.0)
			if u > POP_HOLD_S:
				var e: float = v * v   # easing in: it leaves slowly and arrives fast
				at = src.lerp(dst, e)
				k = lerpf(1.0, 0.75, e)
				trails.append({"src": src, "dst": dst, "v": v, "after": maxf(0.0, u - land)})
		_pop_place(l, at, k)
		l.modulate.a = a
	for w in dims:
		w.modulate.a = lerpf(1.0, POP_TOKEN_DIM, float(dims[w]))
		pop_run.dimmed[w] = true
	var d: Control = pop_run.drawer
	if is_instance_valid(d):
		d.trails = trails
		d.trail_n = POP_TRAIL_N
		d.trail_s = POP_TRAIL_S
		d.queue_redraw()
	if shown != int(pop_run.shown):
		pop_run.shown = shown
		if T - float(pop_run.tick_at) >= TICK_GAP - 0.0001:
			pop_run.tick_at = T
			ticks += 1
			_dice_fx("tick", 0, 0.03, TICK_DB)
	score.text = _sgn(shown)
	_pops_total(shown, {}, paying and bool(pop_run.get("hit_turn", false)))
	score.modulate = COST_RED if paying else Color.WHITE
	if light > 0.0:
		var b: float = lerpf(1.0, REDUCE_LIGHT, light)
		score.modulate = Color(b, b, b, 1.0)
	score.pivot_offset = score.size / 2.0
	score.scale = Vector2(punch, punch) if not reduce_motion else Vector2.ONE


## 0.38.0e item 1 (Ben's card "Step as each pop lands (Recommended)"): TOTAL and the turn player's own plate show the
## points before the roll plus what THIS TURN shows now, so they change at the moment THIS TURN takes each amount (and
## count with it through its punch) and the bar never disagrees with itself (b03 showed +90 beside 820 until the −50
## landed). Rival plates keep their own count (_show_points). run: the pops (pop_run, or the run just ended).
## red: the plate in COST_RED (a hit on the turn player's own seat landing in THIS TURN while it is red, _pops_pose).
func _pops_total(this_turn: int, run := {}, red := false) -> void:
	var r: Dictionary = run if not run.is_empty() else pop_run
	if r.is_empty() or int(r.gen) != page_gen:
		return
	_follow_total(this_turn, red)


## Item 1's extension (chat's Q2 answer): while THIS TURN counts instead of popping (the roll's even count, _count_score;
## a change that counts, _count_change), TOTAL and the turn player's plate count with it. {gen, shown} while one counts.
var count_run := {}


## A count of THIS TURN started on this page (gen) or stepped to this_turn: TOTAL and the plate follow it; a count
## from a page since dropped changes nothing.
func _count_follow(gen: int, this_turn: int) -> void:
	if gen != page_gen:
		return
	count_run = {"gen": gen, "shown": this_turn}
	_follow_total(this_turn)


func count_running() -> bool:
	return not count_run.is_empty() and int(count_run.gen) == page_gen


## TOTAL and the turn player's plate as the points before the roll plus this_turn (THIS TURN as shown now); the plate
## red (COST_RED) or bone, TOTAL's color left as it is (bone).
func _follow_total(this_turn: int, red := false) -> void:
	var total: int = roll_before + this_turn
	if text != null and is_instance_valid(text) and text.has_meta("from_line"):
		text.text = str(total)
	var i: int = s.turn
	if i < panels.size() and panels[i] is Dictionary and panels[i].has("points") and is_instance_valid(panels[i].points):
		panels[i].points.text = str(total)
		panels[i].points.modulate = COST_RED if red else Color.WHITE
		while seen_points.size() <= i:
			seen_points.append(total)
		seen_points[i] = total


## Item 8: Reduce Motion's light on THIS TURN w seconds after it took an amount: up over the first tenth of
## REDUCE_LIGHT_S, back down over the rest (easing out), 0 outside it.
func _reduce_light_at(w: float) -> float:
	var up: float = REDUCE_LIGHT_S * 0.1
	if w < 0.0 or w >= REDUCE_LIGHT_S:
		return 0.0
	if w < up:
		return w / up
	var d: float = (w - up) / maxf(0.001, REDUCE_LIGHT_S - up)
	return (1.0 - d) * (1.0 - d)


## The pops have landed (or a tap landed them): the number whole, the pops gone.
func _pops_end(gen: int, buzz := true) -> void:
	if pop_run.is_empty() or int(pop_run.gen) != gen:
		return
	var run := pop_run
	pop_run = {}
	var score: Label = run.score
	if is_instance_valid(score):
		score.text = _sgn(int(run.to))
		score.scale = Vector2.ONE
		_pops_total(int(run.to), run)
		score.modulate = Color.WHITE
		score.remove_meta("counting_to")
	for p in run.pops:
		if is_instance_valid(p.label):
			p.label.queue_free()
	for w in run.get("dimmed", {}):
		if is_instance_valid(w):
			w.modulate.a = 1.0   # part 6: a token's words come back whole however the pops end (landed, a tap, a rebuild)
	if is_instance_valid(run.drawer):
		run.drawer.queue_free()
	if buzz:
		_dice_fx("", SCORE_BUZZ_MS)


## The pops' ember trails, drawn in code (no pictures): embers in the flare's gold and candlelight along the way a pop
## has flown, each fading over trail_s. (Its dark smoke puffs went in 0.38.0d part 5: the pop is outlined instead.)
class _PopDrawer extends Control:
	var trails: Array = []
	var trail_n := 7
	var trail_s := 0.25
	var candle := Color(1.0, 0.62, 0.30)

	func _draw() -> void:
		for t in trails:
			for j in trail_n:
				var w: float = float(t.v) * float(j + 1) / float(trail_n + 1)   # along the way flown so far
				var age: float = (float(t.v) - w) * 0.5 + float(t.after)
				var fade: float = clampf(1.0 - age / maxf(0.01, trail_s), 0.0, 1.0)
				if fade <= 0.0:
					continue
				var c: Vector2 = (t.src as Vector2).lerp(t.dst, w * w)
				var col: Color = Kit.GILT_TOP.lerp(candle, 1.0 - fade)
				col.a = 0.85 * fade
				draw_circle(c + Vector2(sin(float(j) * 2.1) * 2.0, 0.0), 2.0 + 1.5 * fade, col)


## A face's pose at v (0 to 1 of ANIM_DIE), cast where it lies (Stage 8f): in the first DIE_FORM_PART it forms, a touch
## larger (DIE_CAST_SCALE) and tilted, coming down to its size as it meets the felt (gathering speed, so it lands with
## weight; its shadow forms under it, never sliding); then it is squashed (DIE_SQUASH) and settles: back to square, past
## it by DIE_REBOUND of the squash, and to rest, its tilt overshooting a little and coming back. Ends exactly at rest. It
## never leaves its place (no rise). tilt0: its tilt at the start.
func _die_pose(v: float, art: _Face, tilt0: float) -> void:
	if not is_instance_valid(art):
		return
	var f: float = clampf(DIE_FORM_PART, 0.05, 0.95)
	if v >= 1.0:
		art.pose(0.0, 0.0, Vector2.ONE, 0.0)
	elif v < f:
		var u: float = v / f
		var e: float = u * u   # slow as it forms, fastest as it meets the felt
		var sc: float = lerpf(DIE_CAST_SCALE, 1.0, e)
		art.pose(0.0, lerpf(tilt0, -tilt0 * DIE_TILT_BACK, e), Vector2(sc, sc), 1.0 - e)
	else:
		var w: float = (v - f) / (1.0 - f)
		art.pose(0.0, -tilt0 * DIE_TILT_BACK * (1.0 - w) * cos(w * PI * 0.5), Vector2.ONE + (DIE_SQUASH - Vector2.ONE) * settle_curve(w, DIE_REBOUND), 0.0)


## The settle's shape over w (0 to 1): _Ember.settle_curve.
static func settle_curve(w: float, rebound: float) -> float:
	return _Ember.settle_curve(w, rebound)



## The dice on a seat's row: rolled dice only (not unrolled outlines, not a bought die waiting for next turn).
func n_dice(i: int) -> Array:
	return panels[i].roll.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0 and not c.is_queued_for_deletion())


# ---- the shared pieces (each built once, used everywhere)


## A small crown, drawn: the fonts have none.
class _Crown extends Control:
	var color := Color.BLACK
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(0, h * 0.25), Vector2(w * 0.28, h * 0.6), Vector2(w * 0.5, 0),
			Vector2(w * 0.72, h * 0.6), Vector2(w, h * 0.25), Vector2(w, h)]), color)


## Die: scoring (bone fill, dark number), non-scoring (outline, muted number), unrolled (face 0: an empty outline),
## bought (face -1: dashed outline, "New next turn", or "New" when small). A face below -1 is a non-scoring look for the
## face -2 - face (a die that cannot make a pair).
func _die(face: int, d: int, label := "NEW") -> Control:
	if pt_on:
		return _die_v2(face, d, label)
	var pc := Panel.new()
	pc.custom_minimum_size = Vector2(d, d)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shown: int = face if face > -2 else -2 - face
	var dulled: bool = face < -1
	var high: bool = shown > int(s.cfg.low_max) and not dulled
	var radius: int = maxi(2, int(d * 0.12))
	if face == -1:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var dash := _Dashed.new()
		dash.color = MUTED
		dash.radius = radius
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(dash)
		var nl := _cinzel_label(label, maxf(9.0, d / float(maxi(px(1), 1)) * 0.22), MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(nl)
		pc.set_meta("face", -1)
		pc.set_meta("ghost", true)
		return pc
	pc.add_theme_stylebox_override("panel", _box(BONE if high else Color(0, 0, 0, 0), Color(0, 0, 0, 0) if high else (LINE if face == 0 else MUTED), 0 if high else maxi(1, px(1.2)), radius, Vector2(0, 0)))
	if face != 0:
		var l := Label.new()
		l.text = str(shown)
		l.add_theme_font_override("font", cinzel_bold)
		l.add_theme_font_size_override("font_size", int(d * 0.55))
		l.add_theme_color_override("font_color", DARK if high else MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(l)
	pc.set_meta("face", shown if not dulled else shown)
	return pc


## A dashed outline, drawn (a bought die waiting for next turn).
class _Dashed extends Control:
	var color := Color.WHITE
	var radius := 4
	func _draw() -> void:
		var r := Rect2(Vector2(1, 1), size - Vector2(2, 2))
		var seg := maxf(4.0, size.x / 9.0)
		var w := maxf(1.5, size.x / 50.0)
		for side in 4:
			var a: Vector2
			var b: Vector2
			match side:
				0: a = r.position; b = Vector2(r.end.x, r.position.y)
				1: a = Vector2(r.end.x, r.position.y); b = r.end
				2: a = r.end; b = Vector2(r.position.x, r.end.y)
				3: a = Vector2(r.position.x, r.end.y); b = r.position
			var length := a.distance_to(b)
			var t := 0.0
			while t < length:
				draw_line(a.lerp(b, t / length), a.lerp(b, minf(t + seg * 0.6, length) / length), color, w)
				t += seg


## What a button says, for the tests and the screen reader: an action button's name and line; else its text.
func words_of(key: String) -> String:
	if not btn.has(key):
		return ""
	var b: Button = btn[key]
	return str(b.get_meta("words", b.text))


## An outlined button: Cancel, Keep playing, Log, Menu.
func _outline_button(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, px(L().btn))
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", px(15))
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _box(Color(0, 0, 0, 0) if st != "pressed" else PANEL, LINE.lightened(0.3), px(1), 8, Vector2(px(10), px(4))))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, BONE)
	b.add_theme_color_override("font_disabled_color", OFF)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## A flat box style: fill, border colour and width, corner radius, content margins (x, y).
func _box(fill: Color, border: Color, width: int, radius: int, margin: Vector2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(px(radius) if radius > 0 else 0)
	sb.content_margin_left = margin.x
	sb.content_margin_right = margin.x
	sb.content_margin_top = margin.y
	sb.content_margin_bottom = margin.y
	sb.anti_aliasing = true
	return sb


## The kit (ui/kit.gd): the gold frame with fleur ends, gold words and the shine. The one control to press now, on
## every page (Ben, 2026-12-06: every primary button gets its fleur ends). h: the button's height, viewport units.
var shine_still := -1.0   # where the shine's band stands while held: -1 for none; the contrast check sets 0.5, its brightest over the words


func _kit_primary(b: Button, h: float) -> void:
	Kit.button(b, "frame_gold", h)
	_kit_ink(b, GOLD)
	_kit_shine(b)


## The shine on a control wearing the gold frame: the room's own band and timing (ui/room.gd, the band crossing PLAY)
## at the kit's strength (Kit.FRAME_SHINE), held while still, headless or with Reduce Motion on.
func _kit_shine(c: Control) -> void:
	var sh = Kit.shine(c, motion_held(), shine_still)
	sh.band = Room.SHINE_BAND
	sh.cross_s = Room.SHINE_S
	sh.every_s = Room.IDLE_S
	sh.gain = Kit.FRAME_SHINE   # stronger than the main menu's own (Room.SHINE_LIGHT), which stays as it is (0.8: chat's recommendation, approved by Ben on 2026-12-06)


## Is every motion of the kit and the candlelight held: still or headless (animate off), or Reduce Motion on?
func motion_held() -> bool:
	return not animate or reduce_motion


## A button's words in one color in every state but off (muted).
func _kit_ink(b: Button, col: Color) -> void:
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, col)
	b.add_theme_color_override("font_disabled_color", MUTED)


func _cinzel_label(t: String, pts: float, color: Color, bold := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", _tight(cinzel_bold if bold else cinzel, fpx(pts), 0.2, 0.25))
	l.add_theme_font_size_override("font_size", fpx(pts))
	l.add_theme_color_override("font_color", color)
	return l


var tight_fonts := {}   # [font, size, trims] -> the font with the empty line height above and below trimmed


## The font at this pixel size with part of its line box trimmed (top and bottom, in ems): Cinzel's line is 1.35 em for
## 0.7 em capitals, so a label of it is about twice as tall as its words.
func _tight(base: Font, size_px: int, top: float, bottom: float) -> Font:
	var k := "%d:%d:%s:%s" % [base.get_instance_id(), size_px, top, bottom]   # the trims too: one font at one size may be trimmed two ways (the ledger's rows)
	if not tight_fonts.has(k):
		var f := FontVariation.new()
		f.base_font = base
		if base is FontVariation:
			# a variation of a variation drops the inner one's weight: carry the font file and the weight over
			f.base_font = base.base_font
			f.variation_opentype = base.variation_opentype
		f.spacing_top = -int(round(size_px * top))
		f.spacing_bottom = -int(round(size_px * bottom))
		tight_fonts[k] = f
	return tight_fonts[k]


## A Garamond sentence with emphasis, in BBCode: [b] Garamond bold, [color] a color (the Hubris odds only: Ben's card "Add
## emphasis to Hubris (Rec.)", after 10d's first half; the exception is in docs/layout-v2.md's type rules). Its width,
## layout points, is set where it is made (as _wpt), so its first height is its real one. Its plain words:
## get_parsed_text().
func _rich_text(bb: String, pts: float, color: Color, wpt: float) -> RichTextLabel:
	var l := RichTextLabel.new()
	var fs := fpx(maxf(pts, 16.0))
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("normal_font", _tight(garamond, fs, 0.12, 0.08))
	l.add_theme_font_override("bold_font", _tight(garamond_bold, fs, 0.12, 0.08))
	l.add_theme_font_size_override("normal_font_size", fs)
	l.add_theme_font_size_override("bold_font_size", fs)
	l.add_theme_color_override("default_color", color)
	l.custom_minimum_size.x = px(wpt)
	l.text = "[center]%s[/center]" % bb
	return l


## A Garamond sentence: never under 16 points.
func _garamond_label(t: String, pts: float, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	var fs := fpx(maxf(pts, 16.0) if pts >= 14.0 else pts)
	l.add_theme_font_override("font", _tight(garamond, fs, 0.12, 0.08))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	return l


# ---- the cards over the table (built once)

## A card covers the table: while it is up, its buttons are the only ones. Layout v2 Phase B: the card on top is filled
## again at each redraw, in layout points (_fill_*), and only its buttons are in btn.
func _cards() -> void:
	pick_card.visible = picking
	if not main_menu.visible:
		settings_card.visible = false   # the Settings sheet belongs to the main menu: it goes with it
		settings_closing = false
	_menu_look()   # the version line is hidden while the Settings sheet is up
	# the hint line goes while the Menu or a confirm card is over the turn screen: the card's edge cut it in half
	# (Stage 7e, audit 3.9); it is back when the card closes
	if title != null and is_instance_valid(title) and title.has_meta("hint"):
		title.visible = not (game_menu.visible or confirm_card.visible or (felt_card != null and is_instance_valid(felt_card)))
	var top: Control = null
	if notes_card.visible:
		top = notes_card
	elif rules_page.visible:
		top = rules_page
	elif confirm_card.visible:
		top = confirm_card
	elif game_menu.visible and (not log_card.visible or game_menu.get_index() > log_card.get_index()):
		top = game_menu   # Stage 12j: the Menu opened over the log mid-match is the card on top
	elif log_card.visible:
		top = log_card
	elif game_menu.visible:
		top = game_menu
	elif settings_card.visible:
		top = settings_card
	elif main_menu.visible:
		top = main_menu
	elif picking:
		top = pick_card
	elif howto.visible:
		top = howto
	elif sin_card.visible:
		top = sin_card
	elif seat_card.visible:
		top = seat_card
	elif ledger_card.visible:
		top = ledger_card
	_menu_over(top)
	if top == null:
		seen_top = null
		return
	btn = {}
	pt_on = true
	lay = _frames()
	if card_ghost != null and is_instance_valid(card_ghost):
		card_ghost.queue_free()
	card_ghost = null
	if animate and top == seen_top and top.visible:
		# Stage 10d2, Quiet: the same card filled again (a How to play page, the Menu's switch, the log, the Sin pick
		# without its slide): its last words fade out over the new ones (QUIET_S); the kept and bleeding parts stay
		# Built off the tree and put on the card after the fill: _pb_clear frees every child that is not kept.
		card_ghost = CanvasGroup.new()
		card_ghost.name = "CardGhost"
		for c in top.get_children():
			if not (c.has_meta("bleed") or c.has_meta("keep")):
				_ghost_take(c, card_ghost)
	seen_top = top
	_pb_clear(top)
	match top:
		notes_card: _fill_notes()
		confirm_card: _fill_confirm()
		log_card: _fill_log_card()
		game_menu: _fill_game_menu()
		settings_card: _fill_settings()
		main_menu: _fill_main()
		pick_card: _fill_pick()
		howto: _fill_howto()
		rules_page: _fill_rules()
		sin_card: _fill_sin_card()
		seat_card: _fill_seat_card()
		ledger_card: _fill_ledger_card()
	pt_on = false
	if card_ghost != null:
		top.add_child(card_ghost)
		_quiet_out(card_ghost)


## What changed since the last redraw is shown moving: a new view fades in, a card put up rises.
func _transitions() -> void:
	var cards := [rules_page.visible, sin_card.visible, log_card.visible, pick_card.visible, false, game_menu.visible, confirm_card.visible, notes_card.visible, seat_card.visible, ledger_card.visible, settings_card.visible]
	if main_menu.visible and not seen_menu:
		if menu_back:
			_menu_back()
		elif animate:
			_menu_in()
	menu_back = false
	seen_menu = main_menu.visible
	var vkey := "%s:%s:%d" % [view, s.phase, s.turn]
	if v2_on:
		vkey = "%s:%d" % [view, s.turn]   # layout v2: the turn screen stays put through a turn; only its dice and numbers move
	if animate and page != null:
		# Stage 10d2: the choice card (Strike's and Cut a Deal's, in the band) comes in with the Notice motion
		var tc: Array = page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("table_card"))   # Stage 12f: the band card is a VBoxContainer
		if not tc.is_empty() and not seen_table_card and vkey == seen_view:
			_notice_in(tc[0])
		seen_table_card = not tc.is_empty()
	else:
		seen_table_card = false
	if view_as_was:
		view_as_was = false
		seen_view = vkey   # Stage 12j: the resumed rolled turn is there at once (_on_ready)
	if animate and vkey != seen_view and page != null:
		page.modulate.a = 0.0
		var t := page.create_tween()
		t.tween_property(page, "modulate:a", 1.0, ANIM_VIEW).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	seen_view = vkey
	if animate:
		# the same order as cards (the first was howto, the setup page, while cards[0] is the rules page: Stage 7e)
		var nodes := [rules_page, sin_card, log_card, pick_card, main_menu, game_menu, confirm_card, notes_card, seat_card, ledger_card, settings_card]
		for i in nodes.size():
			if cards[i] and not (seen_cards.size() > i and seen_cards[i]):
				if nodes[i] == settings_card:
					_sheet_in()   # Stage 12i: the sheet rises from the screen's foot
				elif nodes[i] == seat_card or nodes[i] == ledger_card:
					_notice_in(nodes[i])   # Stage 10d: layout A's cards take the Notice motion
				else:
					_card_in(nodes[i])
	seen_cards = cards
	_effects()
	if ghost_root.get_child_count() > 0:
		# decided after _effects, which starts the moves and the Master (_moment)
		if animate and vkey == ghost_view and page != null and not moment_now:
			_quiet_out(ghost_root)   # the same view built again: Quiet, its old look fades out over the new
		else:
			_ghost_drop(ghost_root)   # a new view fades in on its own (above); a moment plays with nothing over it


## Stage 10d2, Quiet (Ben's Motion card "As proposed (Rec.)", after 10c; handoff_stage_10c.md section 6): what a redraw
## changes on the same page (the hint, the strips' words, a plate's color and crown, a window's state and its badge, the
## tokens arming and Cancel, the bottom button, die tags and rings, the POT number, the ledger's rows, the round line and
## FINAL ROUND, a card's words) crossfades over QUIET_S with no movement: the page as it was is kept over the new one and
## fades out, so what did not change reads the same throughout and what changed goes from the old look to the new. One
## place for every such change: the page and each card are built whole at every redraw. A fade, so Reduce Motion keeps
## it; still and headless there is none. The old page takes no taps (a tap always lands on the new page at once).
## The ghost is a CanvasGroup faded by its self_modulate, Godot's way to fade a group as one picture: the felt and the
## candlelight are shaders that write their own alpha (they drop a node's modulate), so faded part by part the old page's
## backdrop stayed opaque and hid the new page under it (seen in the step-5 clip). The group draws the old page whole into
## a buffer and lays that over the new page at one alpha. Its parts keep their own modulate.
func _ghost_take(n: Node, into: CanvasGroup) -> void:
	if n is Control:
		# under the group (a Node2D) a Control's anchors would be taken against the viewport: pin it to its rect first
		var r := Rect2(n.position, n.size)
		n.set_anchors_preset(Control.PRESET_TOP_LEFT)
		n.position = r.position
		n.size = r.size
	n.reparent(into, false)
	for c in [n] + n.find_children("*", "Control", true, false):
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if c is BaseButton:
				c.disabled = true
				c.focus_mode = Control.FOCUS_NONE


## Stage 10d2, step 5: this redraw starts a motion that is already there (dice cast in flares, a plate's count, a die
## burning away and forming, the pot's bump, Purgatory, the Master watching or starting, a card's Notice fade
## in or out): the page as it was is dropped, not faded over it. Faded over those, the old dice, slots, totals and cards
## showed doubled over the new ones in the step-5 clip (build/main_screen/stage10d2/s5/). Called where each one starts.
func _moment() -> void:
	moment_now = true


func _ghost_drop(g: CanvasGroup) -> void:
	if g == null or not is_instance_valid(g):
		return
	if g.has_meta("quiet_tw"):
		var old = g.get_meta("quiet_tw")
		if old is Tween and old.is_valid():
			old.kill()   # a redraw inside the fade: the old fade must not drop the newer ghost
		g.remove_meta("quiet_tw")
	g.self_modulate.a = 1.0
	for c in g.get_children():
		g.remove_child(c)
		c.queue_free()


func _quiet_out(g: CanvasGroup) -> void:
	g.self_modulate.a = 1.0
	var t := g.create_tween()
	g.set_meta("quiet_tw", t)
	t.tween_property(g, "self_modulate:a", 0.0, QUIET_S)
	var gw: WeakRef = weakref(g)
	t.tween_callback(func():
		var n = gw.get_ref()
		if n == null:
			return
		if n == ghost_root:
			_ghost_drop(n)
		else:
			n.queue_free())


## A card over the table fades in and rises; with Reduce Motion it fades in place (Ben, Stage 7e card E1: "Keep fades,
## drop moves").
func _card_in(card: Control) -> void:
	card.modulate.a = 0.0
	var t := card.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(card, "modulate:a", 1.0, ANIM_CARD)
	if reduce_motion:
		return
	# Stage 10a: the card rises as one piece (its position, so both edges move together and its size never changes).
	# Tweening its top and bottom edges apart changed its height between the two steps of every frame, and the Sin
	# pick's room inside it rebuilt itself on each new height (Room.fit): about 2 s of frames on opening the Sin pick.
	var home_y: float = card.position.y
	card.position.y = home_y + ANIM_RISE * 1.5
	t.tween_property(card, "position:y", home_y, ANIM_CARD)


## Every Button under a card, in order.
func _buttons_in(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button:
			out.append(c)
		out.append_array(_buttons_in(c))
	return out


# ---- building

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var th := Theme.new()
	th.default_font = garamond
	th.default_font_size = SIZE_TEXT
	th.set_color("font_color", "Label", TEXT)
	theme = th
	var bg := ColorRect.new()
	bg.color = BG
	add_child(_bleed(bg))
	var top := MARGIN_TOP   # inside the safe area: _apply_safe insets the whole screen
	var bottom := MARGIN_BOTTOM
	page_top = top
	page_bottom = bottom
	view_root = Control.new()
	view_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view_root)
	ghost_root = CanvasGroup.new()   # Stage 10d2, Quiet: see _ghost_take
	ghost_root.name = "Ghost"
	add_child(ghost_root)

	# the cards: empty overlays, filled at each redraw in layout points (layout v2 Phase B, _cards)
	howto = _overlay(BG)
	add_child(howto)
	sin_card = _reading_overlay(BG)
	add_child(sin_card)
	log_card = _reading_overlay(BG)
	add_child(log_card)
	pick_card = _overlay(BG)
	add_child(pick_card)
	pick_room = Room.new()   # picker v2: the candlelit room behind the Sin pick, its lettering and dice hidden
	pick_room.name = "pick_room"
	pick_room.active = false
	pick_card.add_child(_bleed(pick_room))
	pick_room.applied.connect(_pick_room_bare)
	# the main menu: the room (ui/room.gd) reaching the screen's edges, and over it the title and buttons, in the safe area
	main_menu = Control.new()
	main_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(main_menu)
	room = Room.new()
	room.name = "room"
	room.active = false
	main_menu.add_child(_bleed(room))
	room.pushed.connect(_play_now)
	room.applied.connect(_menu_look)
	room.cue.connect(_on_room_cue)
	main_menu.visible = false
	game_menu = _overlay(Color(0, 0, 0, 0.62))
	add_child(game_menu)
	game_menu.visible = false
	# Stage 12i: the Settings sheet, over the main menu dimmed at SETTINGS_DIM (its dim takes every tap outside the sheet)
	settings_card = _overlay(Color(0, 0, 0, SETTINGS_DIM))
	add_child(settings_card)
	settings_card.visible = false
	confirm_card = _overlay(Color(0.03, 0.02, 0.04, 0.9))
	add_child(confirm_card)
	confirm_card.visible = false
	notes_card = _overlay(Color(0.03, 0.02, 0.04, 0.9))
	add_child(notes_card)
	notes_card.visible = false
	rules_page = _overlay(BG)
	add_child(rules_page)
	rules_page.visible = false
	# Stage 10d: the seat card and the ledger card, over the dimmed turn screen (as the Menu), their panel on the felt
	seat_card = _reading_overlay(Color(0, 0, 0, 0.62))
	add_child(seat_card)
	seat_card.visible = false
	ledger_card = _reading_overlay(Color(0, 0, 0, 0.62))
	add_child(ledger_card)
	ledger_card.visible = false


# ---- 0.30.0: everything happens on the turn screen (docs/layout-mock, docs/layout-audit.md)

## What a window shows while an ability is armed: {target} (tap it to fire, with a badge saying what it does), {choose}
## (Strike or Deal: its two choices on it), or {why} (greyed, the reason). {} if nothing. (A {picked} state, Entangling
## Allure's, was deleted in Stage 11e: nothing reached it after Allure went in Stage 11d1.)
func _arm_info(i: int) -> Dictionary:
	if act.is_empty() or view != "turn":
		return {}
	var k := act_key()
	var by: int = act.by
	var a: Dictionary = act.args
	if i == by:
		return {}
	if act.key == "grasp" and not a.has("key"):
		return {}
	match k:
		"strike", "deal", "bite", "aura", "spark", "whisper", "charm":
			if a.has("target"):
				return {"choose": true} if a.target == i and ["strike", "deal"].has(k) else {}
			if ["spark", "whisper"].has(k) and s.seats[i].last_roll.is_empty():
				return {"why": "No roll yet"}
			var why := Rules.block(s, act.key, act_args({"target": i}))
			if why != "":
				return {"why": _short(k, why)}
			return {"target": true, "badge": _badge_words(k, i)}
	return {}


## A target's badge: what firing on this window does, in a few words.
func _badge_words(k: String, i: int) -> String:
	var by: int = act.by
	var q = s.seats[i]
	var sup: int = int(s.cfg.superiority_loss) if q.sin == "pride" and q.armed and not q.purgatory else 0
	var cost: int = 0 if act.key == "grasp" else Rules.cost_now(s, by, act.key)
	match k:
		"bite":
			var stolen: int = Rules.bite_steal_for(s, by, i)   # Stage 11d1: 20 plus a fifth of their lead, at most 50
			return "you %s, %s\u00a0−%d" % [_sgn(stolen - cost - sup), seat_tag(i), stolen]   # the player and their loss on one line
		"aura":
			return "you %s, %s\u00a0slowed" % [_sgn(int(s.cfg.aura_gain) - cost - sup), seat_tag(i)]
		"strike":
			return "−%d or a die" % int(s.cfg.strike_loss)
		"deal":
			return "pay %d or a die" % int(s.cfg.deal_pay)
		"charm":
			return "borrow a die" if sup == 0 else "borrow a die\nyou −%d" % sup
		"spark":
			# read by whoever holds the phone (on another's turn, not Wrath): names, never "you" or "their"; what an armed
			# Pride's Superiority costs on a line of its own, and nothing when it costs nothing
			var words := "reroll %d" % q.last_roll[_spark_die(i)]   # under the seat's own window: the seat is where it is shown
			if sup > 0:
				words += "\n%s −%d" % ([sin_name(by), sup] if by != s.turn else ["you", sup])
			return words
		"whisper":
			var best := Rules.whisper_best(s, by, i, act.key == "grasp")
			if best.is_empty():
				return ""
			var gave: int = s.seats[by].last_roll[best[0]]
			var got: int = q.last_roll[best[1]]
			var gain: int = Rules.face_score(s.cfg, got) - Rules.face_score(s.cfg, gave)
			if Rules.whisper_costs(s, by, act.key == "grasp"):
				# Stage 11d2 (Ben's card "Warn, still allow (Rec.)"): a swap that leaves the roll falling still costs 50 and is
				# still allowed; its badge warns before the tap
				if not Rules.whisper_saves(s, by, gave, got, act.key == "grasp"):
					return "−%d, still falls" % int(s.cfg.whisper_save_cost)
				return "−%d: your %d for %d" % [int(s.cfg.whisper_save_cost), gave, got]   # Stage 11d1: a swap on a falling roll
			return ("+%d: " % gain if gain > 0 else "") + "your %d for %d" % [gave, got]
	return ""


## What using an ability would do, for its row.
func _row_out(key: String) -> String:
	var by: int = s.turn
	var p = s.seats[by]
	var cfg: Dictionary = s.cfg
	var c: int = Rules.cost_now(s, by, key)
	var pay := "Free: " if Rules.free_attack(s, by, key) else ("−%d: " % c if c > 0 else "")
	match key:
		"spark":
			return "They reroll their %d" % _spark_face()
		"strike":
			return pay + "they lose %d or lend a die" % int(cfg.strike_loss)
		"deal":
			return pay + "pay %d or lend a die" % int(cfg.deal_pay)
		"whisper":
			if Rules.whisper_costs(s, by):
				return "−%d: your lowest for a higher die" % int(cfg.whisper_save_cost)
			return "your lowest for a higher die"
		"charm":
			return pay + "borrow a die for your next turn"
		"glance":
			var gp := Rules.glance_pick(s, by)
			return glance_words(by, gp) if not gp.is_empty() else "copy the highest die"
		"grasp":
			var names := []
			for k in _grasp_options():
				names.append(SHORT.get(k, k))
			return pay + "copy " + (", ".join(names) if not names.is_empty() else "a free ability")
		"hubris":
			var bar := Rules.hubris_target(s)
			return "Beat %d: about %d%%, +%d or 0" % [bar, hubris_odds(p.dice, bar, p.lethargic), int(cfg.hubris_win_add)]
		"superiority":
			return pay + "first attacker loses %d" % int(cfg.superiority_loss)
		"feast":
			var j := _feast_die(by)
			return "+%d, your %d leaves the game" % [int(cfg.feast_gain), p.last_roll[j]] if j >= 0 else "+%d for a 4,\u00a05\u00a0or\u00a06" % int(cfg.feast_gain)
		"bite":
			# Stage 11d1: the steal grows with the target's lead: the range over the players it could bite now
			var take := bite_range(by)
			if Rules.free_attack(s, by, key):
				return "Free: take %s from a player" % take
			return "pay %d, take %s from a player" % [c, take]
		"aura":
			return pay + "they roll worse, you +%d" % int(cfg.aura_gain)
		"tribute":
			return "Always on: %s of what others gain from abilities" % Rules.part_word(int(cfg.tribute_part))
		"drip":
			return "Always on: +%d under %d" % [int(cfg.drip_gain), int(cfg.drip_under)]
	return ""


## The chance that n dice score more than bar (a roll of only 1-3 scores nothing and is not a win).
## lethargic: under Lethargic Aura the first die is rolled twice and the lower kept (game/rules.gd, roll), so face f
## comes up with chance (13 - 2f)/36 on that die.
## A roll that falls into Purgatory (Rules.falls: 70% of its dice on 1 to 3, Stage 11d1) scores nothing and is not a win.
func hubris_odds(n: int, bar: int, lethargic := false) -> int:
	var dist := {Vector2i(0, 0): 1.0}   # (score, dice showing 1 to 3): chance
	for k in n:
		var next := {}
		for key in dist:
			for f in range(1, 7):
				var v := Vector2i(key.x + Rules.face_score(s.cfg, f), key.y + (1 if f <= int(s.cfg.low_max) else 0))
				var w: float = (13.0 - 2.0 * f) / 36.0 if k == 0 and lethargic else 1.0 / 6.0
				next[v] = next.get(v, 0.0) + dist[key] * w
		dist = next
	var p := 0.0
	for key in dist:
		if key.x > bar and key.x > 0 and key.y * 100 < int(s.cfg.fall_pct) * n:
			p += dist[key]
	return int(round(p * 100.0))


## What Green-Eyed Glance would copy from the die at gp ([seat, index]), in words (Stage 11d1: one pip less out of
## Purgatory): "copy P2's 6 as a 5"; in Purgatory, or when the pip less is the same face, "copy P2's 2".
func glance_words(by: int, gp: Array) -> String:
	var seen: int = s.seats[gp[0]].last_roll[gp[1]]
	var face := Rules.glance_face(s, by, seen)
	return "copy %s’s %d" % [seat_name(gp[0]), seen] + ("" if face == seen else " as a %d" % face)


## What Voracious Bite would steal now (Stage 11d1: 20 plus a fifth of the target's lead, at most 50), over the players
## it could bite: "20" when it is the same for all, else "20 to 40".
func bite_range(by: int) -> String:
	var lo := 1 << 30
	var hi := -1
	for i in s.seats.size():
		if i == by or Rules.block(s, "bite", {"target": i}) != "":
			continue
		var v := Rules.bite_steal_for(s, by, i)
		lo = mini(lo, v)
		hi = maxi(hi, v)
	if hi < 0:
		return str(int(s.cfg.bite_steal))
	return str(lo) if lo == hi else "%d to %d" % [lo, hi]


## Round 4: while an ability is armed, the hint says in one sentence what it does.
func _armed_hint() -> String:
	var p = s.seats[s.turn]
	var k := act_key()
	var a: Dictionary = act.args
	var turns := func(n: int) -> String: return loan_words(n, "your")
	if act.key == "grasp" and not a.has("key"):
		var c: int = Rules.cost_now(s, s.turn, "grasp")
		return "Pick a copy%s: it works as it does for its owner." % ((", for %d" % c) if c > 0 else "")
	match k:
		"feast":
			var j := _feast_die(s.turn)
			if act.key == "grasp" and j >= 0:
				# 0.38.0d (c73): a Grasp copy's net, as its button says ("+50 after Grasp")
				return "Give up your %d and gain %d after Grasp." % [p.last_roll[j], int(s.cfg.feast_gain) - Rules.cost_now(s, s.turn, "grasp")]
			return "Give up your %d and gain %d." % [p.last_roll[j], int(s.cfg.feast_gain)] if j >= 0 else ""
		"superiority":
			return "The first player who uses an ability on you loses %d." % int(s.cfg.superiority_loss)
		"bite":
			return "Tap a player to steal %d, plus a fifth of their lead (%d\u00a0at\u00a0most)." % [int(s.cfg.bite_steal), int(s.cfg.bite_max)]
		"aura":
			return "Tap a player: next turn they roll one die twice and keep the lower, and you gain %d." % int(s.cfg.aura_gain)
		"whisper":
			if Rules.whisper_costs(s, s.turn, act.key == "grasp"):
				return "Tap a player: your lowest die for their highest. On a falling roll it costs %d." % int(s.cfg.whisper_save_cost)
			return "Tap a player: your lowest die swaps for their highest one before your roll is scored."
		"spark":
			return "Tap a player with a 5 or 6: they reroll it."
		"strike", "deal":
			var lose := ("lose %d" if k == "strike" else "pay you %d") % int(s.cfg.strike_loss if k == "strike" else s.cfg.deal_pay)
			if a.has("target"):
				return "%s chooses on the table: %s, or lend you a die %s." % [seat_name(a.target), lose, turns.call(int(s.cfg[k + "_rounds"]))]
			var n_turns: int = int(s.cfg[k + "_rounds"])
			return "Tap a player: they %s or lend you a die for %s." % [lose, "1 turn" if n_turns == 1 else "%d turns" % n_turns]
		"charm":
			return "Tap a player: they lend you a die %s." % turns.call(int(s.cfg.charm_rounds))
		"hubris":
			return "Beat %d and the roll scores %d more; fail and it scores 0." % [Rules.hubris_target(s), int(s.cfg.hubris_win_add)]
		"glance":
			var gp := Rules.glance_pick(s, s.turn)
			if gp.is_empty():
				return ""
			var seen: int = s.seats[gp[0]].last_roll[gp[1]]
			var face := Rules.glance_face(s, s.turn, seen)
			# 0.38.0c (audit row 5): the one-pip-less rule said where it applies (not in Purgatory: Rules.glance_face)
			if face < seen:
				return "Your die copies %s %d, one pip less: %d." % [poss_to(gp[0]), seen, face]
			return "Your die copies %s %d." % [poss_to(gp[0]), seen]
	return ""


## A change of points as the screen writes it: +20, -20, and 0 (never +0).
## How far a text's ink starts right of where it is drawn (pixels): its first glyph's outline, at this pixel size. The
## big number is placed by its ink (Stage 11d2b), so "+90", "740" and "0" all start on the figure.
func _ink_left(font: Font, text: String, size_px: int) -> float:
	if text == "":
		return 0.0
	var tl := TextLine.new()
	tl.add_string(text, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var gl: Array = ts.shaped_text_get_glyphs(tl.get_rid())
	if gl.is_empty():
		return 0.0
	var g0: Dictionary = gl[0]
	var c: Dictionary = ts.font_get_glyph_contours(g0.font_rid, g0.font_size, g0.index)
	var x := INF
	for p in c.get("points", PackedVector3Array()):
		x = minf(x, p.x)
	if x == INF:
		push_error("the table: no outline for the first glyph of ‘%s’; its ink is placed by its box" % text)
		return 0.0
	return x + float(g0.get("offset", Vector2.ZERO).x)


## A shown change that is a loss: it starts with the minus sign (U+2212 since Stage 11d2b, Ben's card "Minus sign
## (Rec.)"), or a hyphen in older words.
static func is_loss(w: String) -> bool:
	return w.begins_with("−") or w.begins_with("-")


func _sgn(n: int) -> String:
	return "0" if n == 0 else MatchLog.signed(n)


## The one line over the rows, only when it says something new.
func _hint_now(any_ability: bool) -> String:
	var p = s.seats[s.turn]
	var fl := Rules.final_leader(s)
	if not act.is_empty() and act.by != s.turn:
		return "Tap a window with a 5 or 6." if act.by == lone_human() else "%s: tap a window with a 5 or 6." % seat_name(act.by)
	if p.purgatory and s.phase != Rules.FATE and s.phase != Rules.OVER and not p.last_roll.is_empty():
		# 0.38.0c (audit row 15): the fall or the stay said in words (purg_line; it was "All low." / "Still in.")
		return purg_line(s.turn, roll_purg)
	if not act.is_empty() and act.by == s.turn:
		var ah := _armed_hint()
		if ah != "":
			# 0.38.0c (audit row 19): a free attack armed says why it is free (its token said "40 points" before the roll,
			# then FREE with no reason when tapped at once: the cost line only shows while nothing is armed), where the
			# two lines hold it
			var why := free_reason(act_key())
			if why != "" and not cpu_turn() and hint_lines(ah + " " + why) in [1, 2]:
				ah += " " + why
			return ah
	if act.is_empty():
		for w in s.seats.size():
			if spark_named(w) == s.turn:
				# 0.38.0c (audit row 17): a seat is named, never by its Sin ("Wrath may Spark ...")
				return "%s may Spark your %d before you end your turn." % [seat_name(w), p.last_roll[_spark_die(s.turn)]]
	if s.phase == Rules.FATE and p.purgatory:
		return "Roll at least one 1,\u00a02\u00a0or\u00a03 to get out."
	if s.phase == Rules.SWAP and act.is_empty():
		return "Swap a die before scoring, or score the roll."
	for l in s.loans:
		if l.taker == s.turn:
			var after: int = l.left - (0 if l.fresh else 1)
			var when := "after this turn" if after <= 0 else ("after your next turn" if after == 1 else "after %d more turns" % after)
			if l.get("rolled", false):
				return "The ringed die is %s’s. It goes back %s." % [seat_name(l.owner), when]
			# not yet rolled: it waits in its dashed slot, FROM Pn (Stage 7e B2)
			return "%s’s die joins %s roll. It goes back %s." % [seat_name(l.owner), "this" if s.phase == Rules.FATE else "your next", when]
	if fl >= 0 and (s.phase == Rules.FATE or s.phase == Rules.GAMBIT):
		return "You hold the score to beat." if need_to_win(s.turn) == 0 else "You need %d more to win." % need_to_win(s.turn)
	# round 1 (Stage 11d2, the round-1 plate's two hint lines as mocked, lock_*.png): roll, then buy or end
	if act.is_empty() and not Rules.awake(s):
		if s.phase == Rules.FATE:
			return "Round %d: roll your dice. Abilities open in round %d." % [s.round_number, int(s.cfg.abilities_round)]
		if s.phase == Rules.GAMBIT:
			if Rules.max_buy(s) > 0:
				return "Round %d: buy a die for %d, or end your turn." % [s.round_number, int(s.cfg.die_cost)]
			return "Round %d: end your turn." % s.round_number
	# the next step, in plain words, every turn (Stage 10b4, polish audit quick win 1; it was round 1 only)
	if act.is_empty():
		if s.phase == Rules.FATE:
			return "Roll your dice."
		if s.phase == Rules.GAMBIT:
			return next_step()
	return ""


## What the turn player can do now in their Gambit Phase, as the hint says it: "Buy a die, use an ability, or end your
## turn." with only the parts that are open (a buy, an ability with a button that is not refused).
func next_step() -> String:
	var p = s.seats[s.turn]
	var can_buy: bool = Rules.max_buy(s) > 0
	var can_use := false
	if Sins.INFO.has(p.sin):
		for tk in ["t1", "t2"]:
			var key: String = Sins.INFO[p.sin][tk].key
			can_use = can_use or (not Sins.PASSIVE.has(key) and Rules.block(s, key) == "")
	if can_buy and can_use:
		return "Buy a die, use an ability, or end your turn."
	if can_buy:
		return "Buy a die, or end your turn."
	if can_use:
		return "Use an ability, or end your turn."
	return "End your turn."


## A ring on a die: Purgatory's red on the low dice, a borrowed die's blue, the gold of the die that frees you.
## Session 11 (review_s10: b24's freeing die washed out to 2.4 : 1, c43's Spark die tinted across its face): a painted
## face is drawn behind its die's panel (show_behind_parent, so a ring is its outline over the face's edge), and a
## StyleBoxFlat's shadow is a filled shape: on the die's own box (the layout v2 branch, the one the page draws) or on a
## ring drawn after the face, a glow covered the whole face at its alpha. The glow is its own box, behind the die's panel
## and before the face, so only its reach outside the opaque face shows.
func _ring_glow(d: Control, color: Color, alpha: float, size: int, radius: int) -> void:
	var g := Panel.new()
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.show_behind_parent = true
	var gb := _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, radius, Vector2(0, 0))
	gb.shadow_color = Color(color, alpha)
	gb.shadow_size = size
	g.add_theme_stylebox_override("panel", gb)
	g.set_meta("ring_glow", true)
	d.add_child(g)
	d.move_child(g, 0)


func _ring(d: Control, color: Color, width: int, glow := false) -> void:
	if pt_on and d is Panel and d.get_theme_stylebox("panel") is StyleBoxFlat:
		# layout v2: the die's own outline takes the colour (no second box); Purgatory's sequence tweens it in
		var own: StyleBoxFlat = d.get_theme_stylebox("panel").duplicate()
		d.set_meta("ring_from", own.border_color if own.border_width_left > 0 else Color(color, 0.0))
		own.border_color = color
		own.set_border_width_all(width)
		if glow and d.has_meta("pips") and d.get_meta("pips") is _Face:
			_ring_glow(d, color, 0.45, px(4), own.corner_radius_top_left)   # session 11: under the face, never over it
		elif glow:
			own.shadow_color = Color(color, 0.45)
			own.shadow_size = px(4)
		d.add_theme_stylebox_override("panel", own)
		d.set_meta("ringed", own)
		return
	var r := Panel.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rad: int = maxi(2, int(d.custom_minimum_size.x * 0.12))
	if pt_on:
		rad = 4 if d.custom_minimum_size.x < px(30) else 10   # layout v2: the dice's own corner (points)
	var sb := _box(Color(0, 0, 0, 0), color, width, rad, Vector2(0, 0))
	var faced: bool = d.has_meta("pips") and d.get_meta("pips") is _Face
	if glow and faced:
		_ring_glow(d, color, 0.55, maxi(2, int(d.custom_minimum_size.x * 0.18)), rad)
	elif glow:
		sb.shadow_color = Color(color, 0.55)
		sb.shadow_size = maxi(2, int(d.custom_minimum_size.x * 0.18))
	r.add_theme_stylebox_override("panel", sb)
	r.set_meta("ring", true)
	d.add_child(r)
	d.set_meta("ringed", r)


## A borrowed die in the tray: ringed blue, tagged with its lender and the turns left.
## The die Feast will give up, while Feast is armed: a bone frame 4 points outside it and a bone tag under it, one line,
## saying what happens and what it gains ("GONE +90": since Stage 11d1 the die leaves the game).
func _feast_tag(d: Control) -> void:
	d.set_meta("feast_pick", true)
	var frame := Panel.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), BONE, px(3), 12, Vector2.ZERO))
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -px(4)
	frame.offset_top = -px(4)
	frame.offset_right = px(4)
	frame.offset_bottom = px(4)
	frame.set_meta("feast_frame", true)
	d.add_child(frame)
	var tag_pt := 13.0 if pt_on else 11.0
	var fs: int = px(tag_pt)
	var gain := int(s.cfg.feast_gain)
	# outside the die (Stage 7e, audit 3.3: across its top it hid the upper pips, so a 4 read as a 2): one line, at
	# least as wide as the die, centered on it. Under the die since 0.38.0b: above it, the band over the row holds the
	# Feast confirm row on the felt since Stage 12, which hid the tag's upper half (the 0.38.0 recheck, c05 and c73);
	# under the row is the felt's foot, empty while Feast is armed
	var words := "GONE +%d" % gain   # Stage 11d1: the fed die leaves the game (it went to the pot)
	var pc := _die_tag(BONE)
	var lab := _cinzel_label(words, tag_pt, Kit.ink("button"), true)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(lab)
	pc.set_meta("feast_words", words)
	d.add_child(pc)
	var tag_h: float = lab.get_minimum_size().y + 2.0 * px(TAG_PAD_Y)
	var half: float = maxf(d.custom_minimum_size.x, cinzel_bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 2.0 * px(3) + px(4)) / 2.0
	pc.anchor_left = 0.5
	pc.anchor_right = 0.5
	pc.anchor_top = 1.0
	pc.anchor_bottom = 1.0
	pc.offset_left = -half
	pc.offset_right = half
	pc.offset_top = px(4) + px(3)   # clear of the bone frame 4 points outside the die
	pc.offset_bottom = pc.offset_top + tag_h


## A die's tag (Stage 7c; Ben, 2026-12-06): the kit's wood in a thin rim of the tag's color (bone for Feast's, orange
## for a borrowed die's), its words in bone. Not a button. TAG_PAD_Y: points between the words and the rim, above and
## below (Stage 7e, audit 3.3: the letters sat on the rim).
const TAG_PAD_Y := 2.0

func _die_tag(rim: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	if pt_on:
		Kit.panel(pc, "inset_wood", Vector2(px(3), px(TAG_PAD_Y)), rim, 1.0, Color.WHITE, Kit.SLIM_TAG * pt_k)   # words clear of the rim, top and bottom (audit 3.3)
	else:
		pc.add_theme_stylebox_override("panel", _box(PANEL, rim, px(1), px(4), Vector2(px(3), 0)))   # the old pages (no device reaches them)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.clip_contents = true
	pc.set_meta("die_tag", true)
	return pc


const LOAN_TAG_GAP := 3.0   # points between a borrowed die and its loan tag under it


## 0.38.0e item 3 (Ben's card "'P2' tag, full-size face (Recommended)", and "A: below the ring (Recommended)",
## build/main_screen/build038e/loan_die/q19_loan_die_compare.png, middle): the borrowed die is full size, its face as big
## as the other dice's, in the orange ring every ringed die wears (px(2)); its tag says only the lender ("P2"; YOU on a
## CPU's row, Stage 13b) and hangs LOAN_TAG_GAP under the die, centered, in the felt below the row. The tag keeps
## TAG_ROOM_PT between its words' ink and its rim (item 7, rule 165): it is sized from the ink. The turns left are in
## the hint (loan_hint) and on the seat card. Until 0.38.0e the tag sat inside the die across its foot and the face
## shrank above it (c16: about half size).
func _loan_tag(d: Control, l: Dictionary) -> void:
	_ring(d, BORROWED, px(2))
	# the ring hugs the full-size face from outside ("the ring never crosses the face"): its border drawn in the
	# stylebox's expand margin, so the face keeps a plain die's size (StyleBoxFlat.expand_margin_*, documented)
	var rg = d.get_meta("ringed") if d.has_meta("ringed") else null
	if rg is StyleBoxFlat:
		rg.set_expand_margin_all(rg.border_width_left)
		rg.set_corner_radius_all(rg.corner_radius_top_left + rg.border_width_left)
	var words := tag_to(l.owner).to_upper()
	var fs: int = fpx(13.0)
	var pc := _die_tag(BORROWED)
	Kit.panel(pc, "inset_wood", Vector2.ZERO, BORROWED, 1.0, Color.WHITE, Kit.SLIM_TAG * pt_k)   # sized from the ink below, no pad
	var lab := _cinzel_label(words, 13.0, Kit.ink("button"), true)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(lab)
	d.add_child(pc)
	var rim_pt: float = Kit.SLIM_TAG * RIM_TEX_PX   # the tag's drawn rim, points (as TAG_RIM_PT for a strip's)
	var ink: Vector2 = _ink_v(words, cinzel_bold, fs)
	var edge: float = (rim_pt + TAG_ROOM_PT) * pt_k
	var w: float = ceilf(cinzel_bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 2.0 * edge) + px(1)
	var h: float = ceilf(ink.x + ink.y + 2.0 * edge) + px(1)
	pc.anchor_left = 0.5
	pc.anchor_right = 0.5
	pc.anchor_top = 1.0
	pc.anchor_bottom = 1.0
	pc.offset_left = -round(w / 2.0)
	pc.offset_right = pc.offset_left + w
	pc.offset_top = px(2) + px(LOAN_TAG_GAP)   # under the ring's foot (its border, drawn outside the die)
	pc.offset_bottom = pc.offset_top + h
	_center_tag_ink(lab, h / pt_k, cinzel_bold, 0.2, 0.25, rim_pt)   # _cinzel_label's trims
	pc.set_meta("loan_tag", words)
	pc.set_meta("label", lab)
	d.set_meta("loan", seat_tag(l.owner))


## A slim piece's drawn rim in its texture's pixels: rim_tint.png's opaque band (0.38.0e, measured on drawn pixels; see
## TAG_RIM_PT). tests/screen_standards_test.gd's RIM_TEX_PX is its copy.
const RIM_TEX_PX := 36.0


## After a redraw: the dice that moved burn away where they were and form where they went (_move), the pot bumps when
## its count changes with no die to show for it, and Purgatory's sequence plays.
func _effects() -> void:
	var pending := flies
	flies = []
	var hits := hit_due
	hit_due = {}
	var cross := cross_due
	cross_due = {}
	if not cross.is_empty() and not (animate and view == "turn" and page != null and int(cross.turn) == s.turn_count):
		cross_hold = false   # no moment to play it: the top bar shows FINAL ROUND at once
		if final_box != null and is_instance_valid(final_box):
			_final_banner()
	var supply_changed: bool = seen_supply >= 0 and s.supply != seen_supply
	var supply_was := seen_supply
	seen_supply = s.supply
	if not animate or view != "turn" or page == null:
		return
	if not pending.is_empty():
		_moment()   # a die burns away and forms where it went
		# once the row is laid out: the slots' real places. One callable for the whole batch: two moves with the same
		# from, to and face would be the same bound callable, and the second connect fails.
		get_tree().process_frame.connect(func(): for f in pending: _move(f), CONNECT_ONE_SHOT)
	for f in pending:
		if f.to == "pot" and supply_changed and pot_label != null:
			# the pot's number changes when the die has formed in it
			pot_label.text = str(supply_was)
			var lbl: WeakRef = weakref(pot_label)   # a weak reference: a redraw may free the label before the die forms
			var now: int = s.supply
			_after(move_lands_at(), func(): if lbl.get_ref() != null: lbl.get_ref().text = str(now))
	if supply_changed and pending.is_empty() and pot_chip != null and not reduce_motion:
		_moment()
		_bump(pot_label)   # Stage 12g: the bar's POT number
	var p = s.seats[s.turn]
	if p.purgatory and s.phase == Rules.END and seen_purg != s.turn_count:
		seen_purg = s.turn_count
		_moment()
		_purgatory_sequence(0.0)
	if master_rise != null and is_instance_valid(master_rise):
		match str(master_rise.get_meta("kind", "")):
			"watch":
				if seen_watch != s.turn_count:
					seen_watch = s.turn_count
					_moment()
					_master_rise(master_rise, ANIM_VIEW)   # once the page has faded in
			"free":
				seen_escape = s.turn_count
				_moment()
				_master_free(master_rise)
	# Stage 11d3: the hit on each seat that lost points, and crossing 1000 (after the count, or after the escape)
	# Stage 11d3c: when the change comes with a roll still landing (a Spark of Rage out of turn rerolls the turn player's
	# die), the hit waits for it: the plates are drawn again then (_reveal_now) and count it as a hit (hit_reveal)
	var hit_wait: float = rev_now_at if holding and reveal_at > 0.0 else 0.0
	if hit_wait > 0.0:
		hit_reveal = hits
	for i in hits:
		# 0.38.0d: as the pop from that seat starts (part 3: its time on the hit's own clock, which a CPU's turn may run
		# at another speed than the pops')
		_hit_start(i, int(hits[i]), maxf(hit_wait, pop_delay(i) / pop_hit_ratio(i)))
	if not cross.is_empty() and int(cross.turn) == s.turn_count:
		var at: float = SCORE_COUNT
		if escape_end >= 0.0:
			at = escape_end
		elif reveal_at > 0.0:
			at = rev_count_at
		_cross_start(int(cross.w), int(cross.pts), at)


## The rect of a place a die moves from or to.
func _place(where: String) -> Rect2:
	if where == "pot" and pot_chip != null:
		return pot_chip.get_global_rect()
	if tray != null and is_instance_valid(tray) and tray is Container:
		# lay the row out now: on a phone the tap is handled at the start of a frame and the move can start before the
		# row's deferred sort has run, when every slot still sits at the row's left end (Ben, 0.30.0: the bought die
		# landed in the first slot)
		tray.notification(Container.NOTIFICATION_SORT_CHILDREN)
	if where == "bought" and tray != null:
		var slots: Array = tray.get_children().filter(func(c): return c.has_meta("bought") and not c.is_queued_for_deletion())
		if not slots.is_empty():
			return slots[-1].get_global_rect()
		where = "tray"
	if where == "gone" and tray != null:
		for c in tray.get_children():
			if c.has_meta("gone"):
				return c.get_global_rect()
		where = "tray"
	if where.begins_with("arrive") and tray != null:
		# the dashed slot the die waits in (its lender's), else the last place in the row
		for c in tray.get_children():
			if c.has_meta("arriving") and str(c.get_meta("arriving")) == where.substr(6) and not c.is_queued_for_deletion():
				return c.get_global_rect()
		where = "tray"
	if where == "tray" and tray != null:
		var kids: Array = tray.get_children().filter(func(c): return not c.is_queued_for_deletion())
		if not kids.is_empty():
			return kids[-1].get_global_rect()
		return Rect2(tray.get_global_rect().position, Vector2(tray.size.y, tray.size.y))
	if where.begins_with("seat"):
		# Stage 8f: a die's place in the seat's dice row, not its window, which is a button the embers must stay off: the
		# dashed slot of a die it is waiting for, else the place after its last die (in the row), else its last die; a row
		# with no dice shown gives a die's place at its middle. The window only for a seat with no row.
		# Stage 8i (Ben's card "Burn beside the row (Rec.)"): a full row's place after its last die is still taken when it
		# is on the screen and clear of every other seat's dice (_beside_ok); only where it is not (the middle seats at 4
		# players, 14 pt apart) is it the last die, as before.
		var i := int(where.substr(4))
		if i < panels.size():
			var row = panels[i].get("roll")
			if row is Control and is_instance_valid(row):
				if row is Container:
					row.notification(Container.NOTIFICATION_SORT_CHILDREN)
				var kids: Array = row.get_children().filter(func(c): return c.has_meta("face") and not c.is_queued_for_deletion())
				for c in kids:
					if c.has_meta("waiting"):
						return c.get_global_rect()
				var rr: Rect2 = row.get_global_rect()
				# Stage 11g: a crowded row's dice past the "+N" tag form and leave at the tag (a die's square on its middle)
				for c in row.get_children():
					if c.has_meta("more") and not c.is_queued_for_deletion():
						var tr: Rect2 = c.get_global_rect()
						var sd: float = minf(rr.size.y, RIVAL_D * pt_k)
						return Rect2(tr.get_center() - Vector2(sd, sd) / 2.0, Vector2(sd, sd))
				if not kids.is_empty():
					var last: Rect2 = kids[-1].get_global_rect()
					var next := Rect2(last.position + Vector2(last.size.x + 3.0 * pt_k, 0.0), last.size)
					return next if rr.grow(0.5).encloses(next) or _beside_ok(next, i) else last
				var side: float = minf(rr.size.y, 24.0 * pt_k)
				return Rect2(Vector2(rr.get_center().x - side / 2.0, rr.position.y), Vector2(side, side))
			if panels[i].has("window"):
				return panels[i].window.get_global_rect()
	return Rect2()


## Stage 8i: may a die's place just beside seat i's dice row (_place) be used? On the screen, and clear of every other
## seat's dice and dashed slots (3 pt, the rows' own gap).
func _beside_ok(r: Rect2, i: int) -> bool:
	if not get_global_rect().encloses(r):
		return false
	for j in panels.size():
		if j == i:
			continue
		var row = panels[j].get("roll")
		if not (row is Control) or not is_instance_valid(row) or not row.is_visible_in_tree():
			continue
		for c in row.get_children():
			if c is Control and c.has_meta("face") and not c.is_queued_for_deletion() and c.get_global_rect().grow(3.0 * pt_k).intersects(r):
				return false
	return true


## Seconds from the start of a move (_move) until the die has formed where it went: its sound, the pot's number, the
## dish's squash and the slot's bump come then.
## Calls cb sec from now on the game's own clock: a tween bound to this screen (gone with it), which runs as a SceneTree
## timer would (TWEEN_PAUSE_PROCESS). Every delayed call on this screen goes through here and none uses create_timer or
## the machine's ticks, so the tests can step all of the screen's time at once with Tween.custom_step (tests/table_base.gd's
## _game_step) and a slow frame can't reorder what the game does against what a check samples (Stage 10a: run 63).
func _after(sec: float, cb: Callable) -> Tween:
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_interval(maxf(0.0, sec))
	tw.tween_callback(cb)
	return tw


func move_lands_at() -> float:
	return REFORM_AT + ANIM_DIE * DIE_FORM_PART


## A die moved (Stage 8f, Ben's card "Smoke and embers (Rec.)"; Ben: "Having them just float away looks like something
## from a less gothic style game"). Where it was, it burns away into a wisp of candle smoke and a few embers (BURN_S);
## REFORM_AT later it forms where it went in an ember flare, as a cast die does, and settles into its place (the pot's
## dish, a dashed slot). Nothing travels between: each effect stays where it starts. The pot's dish dips as a die burns
## away from it and squashes, its rim lit, as one forms in it; the slot it forms in bumps, its dash and words orange
## until then. Reduce Motion: the die fades out where it was and fades in where it went, with no embers, smoke, flare or
## settle, and the pot and the slot do not react. Only the look moves: the match changed at the tap.
func _move(f: Dictionary) -> void:
	if fx_layer == null or not is_instance_valid(fx_layer) or lay.is_empty():
		return
	var from := _place(str(f.from))
	# Stage 11d1: "none" is a die that leaves the game (Feast): it burns away where it was and forms nowhere
	var none: bool = str(f.to) == "none"
	var to := from if none else _place(str(f.to))
	if from.size == Vector2.ZERO or to.size == Vector2.ZERO:
		return
	var face: int = int(f.face) if int(f.face) > 0 else 6   # a die with no value yet is drawn blank (below), at a 6's light
	# Stage 8h (Ben's card "Blank die (Rec.)"): a die lent by a Strike or a Deal has no value until a roll gives it one,
	# so it burns away and forms as a plain ivory die with no pips; Stage 8i (Ben's card "Bought die blank (Rec.)"): a die
	# bought out of the pot too, in the dish and in its slot
	var blank: bool = int(f.face) <= 0
	var most: float = float(lay.die) * pt_k
	_ember(_pot_or_die(str(f.from), from, most), "burn", face, blank, _pot_parent(str(f.from)))
	if str(f.from) == "gone" and tray != null:
		for c in tray.get_children():
			if c.has_meta("gone"):
				for g in c.get_children():
					g.visible = false   # the burn draws the die from here on, in the same place
	var gen := page_gen
	var into: Rect2 = _pot_or_die(str(f.to), to, most)
	var into_parent: Control = _pot_parent(str(f.to))
	var pw: WeakRef = weakref(into_parent) if into_parent != null else null
	if not none:
		_after(REFORM_AT, func():
			if gen != page_gen:
				return
			if pw != null and pw.get_ref() == null:
				return   # the dish was drawn again: page_gen says so first, this is only a guard
			_ember(into, "form", face, blank, pw.get_ref() if pw != null else null))
	var land_at := move_lands_at()
	last_move_to = to
	# Stage 12g: the dish is gone; POT's number in the bar takes the dish's squash and dip
	if str(f.from) == "pot" and pot_label != null and not reduce_motion:
		_pot_react(pot_label, POT_DIP)
	if f.to == "pot" and pot_label != null and not reduce_motion:
		_pot_react(pot_label, POT_SQUASH, land_at)
	if not none:
		_after(land_at, func(): if gen == page_gen: _land_fx())
	var target_node: Control = null
	if str(f.to).begins_with("arrive") and tray != null:
		target_node = tray
		for c in tray.get_children():
			if c.has_meta("arriving") and str(c.get_meta("arriving")) == str(f.to).substr(6):
				target_node = c   # only the slot it forms in bumps: the row never moves or grows past the table
	if f.to == "bought" and tray != null:
		for c in tray.get_children():
			if c.has_meta("bought"):
				target_node = c
	if target_node != null and target_node.has_meta("arrive_marks"):
		_arrive_lit(target_node, true)   # orange until its die has formed, warm muted again then
		var lit: WeakRef = weakref(target_node)   # weak: a redraw may free the slot before the die forms
		_after(land_at, func(): if lit.get_ref() != null: _arrive_lit(lit.get_ref(), false))
	if target_node != null and target_node != tray and not reduce_motion:
		var hit: WeakRef = weakref(target_node)
		_after(land_at, func(): if hit.get_ref() != null: _bump_if(hit.get_ref()))
	if str(f.from) == "gone" and tray != null:
		# Stage 8e (Ben's card, "Close Feast's gap") and 8f: the row closes behind the die once it is half burned, easing
		# in and out as the settle does. The row has no spacing of its own here: the open place and the gap beside it are
		# two children (_table_v2), so both shrink to nothing and the dice after them end exactly where the closed row
		# puts them. Reduce Motion: the place stays open while the die fades out, then the row is closed in one step.
		for c in tray.get_children():
			if c.has_meta("gone") or c.has_meta("gone_gap"):
				var shut := c.create_tween()
				if reduce_motion:
					shut.tween_interval(BURN_S)
					shut.tween_property(c, "custom_minimum_size:x", 0.0, 0.0)
				else:
					shut.tween_interval(BURN_S * 0.5)
					shut.tween_property(c, "custom_minimum_size:x", 0.0, POT_GAP_CLOSE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## A die's square in a place a die moves from or to (_move): at the pot, POT_DIE of the smaller side of the score bar's
## POT section, at its middle (Stage 12g; until then in the pot's dish, Stage 8h); anywhere else, _die_rect.
func _pot_or_die(where: String, r: Rect2, most: float) -> Rect2:
	if where == "pot":
		return _die_rect(r, minf(r.size.x, r.size.y) * POT_DIE)
	return _die_rect(r, most)


## Where a move's effect at this place is put (_ember): the bar's POT section for the pot (Stage 12g; the pot's dish
## until then), else the effects layer (null).
func _pot_parent(where: String) -> Control:
	if where == "pot" and pot_chip != null and is_instance_valid(pot_chip):
		return pot_chip
	return null


## Every ember effect now on the turn screen (the tests read them): the effects layer's and the pot's.
func embers_now() -> Array:
	var out: Array = []
	for host in [fx_layer, pot_chip]:
		if host != null and is_instance_valid(host):
			out.append_array(host.get_children().filter(func(c): return c.has_meta("ember") and not c.is_queued_for_deletion()))
	return out


## A die's square in a place (a die's slot, the pot's dish, a window): centered, as wide as the place's short side, no
## wider than most (the table's die).
func _die_rect(r: Rect2, most: float) -> Rect2:
	var side: float = minf(minf(r.size.x, r.size.y), most)
	return Rect2(r.get_center() - Vector2(side, side) / 2.0, Vector2(side, side))


## A rolled die is cast (Stage 8f): its flare, where the row put it, read when it starts (the row is laid out by then).
func _flare_at(wd: WeakRef, gen: int) -> void:
	var d: Control = wd.get_ref()
	if d == null or gen != page_gen or not d.is_inside_tree() or fx_layer == null or not is_instance_valid(fx_layer):
		return
	var r := d.get_global_rect()
	var art = d.get_meta("pips") if d.has_meta("pips") else null
	if art is _Face:
		r.position.y += art.head   # a loan die's ring above the face (session 11)
		r.size.y -= art.cut + art.head   # a loan tag's height at its foot: the face is drawn above it
	_ember(_die_rect(r, INF), "form", 0)


## An ember effect (_Ember) for the die square core (global): mode "burn" (the die, face, burns away there) or "form"
## (a flare; face > 0: the die forms in it and settles into the place under it). blank: a plain ivory die, no pips (a
## lent die, Stage 8h). On the effects layer, over the board and under the controls, or under host's first child (the
## pot's dish, under "POT n"), in its box (_ember_box); freed when it ends. Reduce Motion: the face fades only (burn)
## or comes in only (form), no embers, smoke or flare, no settle.
func _ember(core: Rect2, mode: String, face: int, blank := false, host: Control = null, pill := false) -> _Ember:
	var e := _Ember.new()
	e.mode = mode
	e.pill = pill
	e.face = face
	e.blank = blank
	var in_dish: bool = host != null and host == pot_chip
	e.dim = POT_DIE_LIGHT if in_dish else 1.0
	e.light_k = POT_FLARE_LIGHT if in_dish else 1.0
	e.plain = reduce_motion
	e.embers = EMBER_COUNT
	e.puffs = SMOKE_PUFFS
	e.rise = SMOKE_RISE
	e.flare = FLARE_SIZE
	e.spread = EMBER_SPREAD
	e.ember_r = EMBER_SIZE
	e.glow = FLARE_GLOW
	e.form_part = DIE_FORM_PART
	e.cast_scale = DIE_CAST_SCALE
	e.squash = DIE_SQUASH
	e.rebound = DIE_REBOUND
	e.candle = BOARD_POOL_COL
	e.seed = int(absf(core.position.x) * 7.0 + absf(core.position.y) * 13.0) + (1 if mode == "burn" else 0)
	var box: Rect2 = core if reduce_motion else _ember_box(core, e.reach(minf(core.size.x, core.size.y)))
	var parent: Control = host if host != null else fx_layer
	var inv: Transform2D = parent.get_global_transform().affine_inverse()
	e.position = inv * box.position
	e.size = box.size
	e.core = Rect2(core.position - box.position, core.size)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.set_meta("ember", mode)
	e.set_meta("box", box)
	parent.add_child(e)
	if in_dish:
		parent.move_child(e, 0)   # under the dish's number, its first child until now
	# any other host draws it last, in front: the win page's own candlelight is that page's first child, so an ember put
	# first there was drawn and hidden under it (Stage 10d2 step 6, the win clip)
	var tw := e.create_tween()
	tw.tween_property(e, "t", 1.0, BURN_S if mode == "burn" else ANIM_DIE)
	tw.tween_callback(e.queue_free)
	if skipping:
		tw.custom_step(100.0)   # Stage 12c: started by a moment a tap is skipping: it is over at once
	return e


## Where a die's embers, smoke and flare may draw (Stage 8f: "a die's own size, never over the score, the line or a
## button"): the die's square grown by reach (left, top, right, bottom: _Ember.reach), cut back from each rect to keep
## clear of: the score, its line, the hint and every button on the page (not the pot's number: it is drawn in the dish,
## where a die burns away from or forms in the pot). A rect that overlaps the die
## itself (a seat's whole tile that is one button, say) is the die's own place, not one it can keep clear of; it is left.
func _ember_box(core: Rect2, reach: Array) -> Rect2:
	var r := Rect2(core.position - Vector2(reach[0], reach[1]), core.size + Vector2(reach[0] + reach[2], reach[1] + reach[3]))
	for k in _keep_clear():
		if not r.intersects(k) or k.intersects(core.grow(-1.0)):
			continue
		if k.end.y <= core.position.y + 1.0:
			r = Rect2(r.position.x, k.end.y, r.size.x, r.end.y - k.end.y)
		elif k.position.y >= core.end.y - 1.0:
			r.size.y = k.position.y - r.position.y
		elif k.end.x <= core.position.x + 1.0:
			r = Rect2(k.end.x, r.position.y, r.end.x - k.end.x, r.size.y)
		elif k.position.x >= core.end.x - 1.0:
			r.size.x = k.position.x - r.position.x
	return r


## The rects the embers keep clear of (_ember_box), global: the score, its total and the hint while they are on this
## page, and every button on it.
func _keep_clear() -> Array:
	var out: Array = []
	if page == null or not is_instance_valid(page):
		return out
	for n in [score_label, total_box, title]:
		if n != null and is_instance_valid(n) and page.is_ancestor_of(n) and n.is_visible_in_tree():
			out.append(n.get_global_rect())
	for b in page.find_children("*", "BaseButton", true, false):
		if b.is_visible_in_tree():
			out.append(b.get_global_rect())
	return out


## POT's number in the score bar reacts to a die (Stage 12g; the pot's dish did until then): squashed to shape and back
## with a small overshoot (POT_REACT seconds), after delay. A die landing in the pot squashes it (POT_SQUASH); one
## leaving dips it (POT_DIP). Only the look moves.
func _pot_react(pot: Control, shape: Vector2, delay := 0.0) -> void:
	if not is_instance_valid(pot):
		return
	pot.pivot_offset = pot.size / 2.0
	var tw := pot.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	var step := func(v: float) -> void:
		if not is_instance_valid(pot):
			return
		var damp: float = (1.0 - v) * cos(v * PI * 1.5)   # the shape at once, past rest, then rest
		pot.scale = Vector2.ONE + (shape - Vector2.ONE) * damp
	var done := func() -> void:
		if is_instance_valid(pot):
			pot.scale = Vector2.ONE
	tw.tween_method(step, 0.0, 1.0, POT_REACT)
	tw.tween_callback(done)
	pot.set_meta("reacting", true)


## An arriving slot's dash and words: orange while its die is in the air, warm muted while it waits.
func _arrive_lit(n: Control, on: bool) -> void:
	if not is_instance_valid(n) or not n.has_meta("arrive_marks"):
		return
	var marks: Array = n.get_meta("arrive_marks")
	var col: Color = BORROWED if on else MUTED
	if is_instance_valid(marks[0]):
		marks[0].color = col
		marks[0].queue_redraw()
	if is_instance_valid(marks[1]):
		marks[1].add_theme_color_override("font_color", col)
	n.set_meta("arrive_lit", on)


func _bump_if(n: Control) -> void:
	if is_instance_valid(n) and n.is_inside_tree():
		_bump(n)


## A short bump: what a die landed on, or the pot when its count changes.
func _bump(n: Control) -> void:
	n.pivot_offset = n.size / 2.0
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(1.15, 1.15), 0.09)
	tw.tween_property(n, "scale", Vector2.ONE, 0.16)


## Purgatory (about 1.3 s after the dice land): the low dice are lit red one by one, the window darkens, PURGATORY drops
## in, and as it does the hit (Stage 8): the table, and only the table, shakes (_shake; not with Reduce Motion on), with
## the hit's sound and haptic (kept with Reduce Motion on).
func _purgatory_sequence(after := 0.0) -> void:
	var lows := []
	if tray != null:
		for d in tray.get_children():
			if d.has_meta("ringed"):
				lows.append(d.get_meta("ringed"))
	var t := maxf(0.3, reveal_at) + after   # Stage 8: once the dice have landed (they fall for longer than the old pop)
	# Stage 8b: each low die turns into the Master's carved die on its beat (CARVE_S, the old light-up's time), in a
	# small ember flare (Stage 8f's), its dim red edge coming in with it
	var lows_d := []
	if tray != null:
		lows_d = tray.get_children().filter(func(c): return c.has_meta("ringed"))
	for k in lows_d.size():
		var art = lows_d[k].get_meta("pips") if lows_d[k].has_meta("pips") else null
		if art is _Face:
			art.carved = 0.0
			var twc: Tween = _skippable(art.create_tween())
			twc.tween_interval(t + k * ANIM_PURG_STEP)
			if not reduce_motion:
				twc.tween_callback(_flare_at.bind(weakref(lows_d[k]), page_gen))
			twc.tween_property(art, "carved", 1.0, CARVE_S)
	for r in lows:
		if r is StyleBoxFlat:
			# layout v2: the die's own outline turns red
			var to: Color = r.border_color
			var d: Control = null
			for c in tray.get_children():
				if c.has_meta("ringed") and c.get_meta("ringed") == r:
					d = c
			r.border_color = d.get_meta("ring_from") if d != null else to
			var shade: Color = r.shadow_color
			r.shadow_color = Color(shade, 0.0)
			var tw0: Tween = _skippable(tray.create_tween())
			tw0.tween_interval(t)
			tw0.tween_property(r, "border_color", to, 0.12)
			tw0.parallel().tween_property(r, "shadow_color", shade, 0.12)
		else:
			r.modulate.a = 0.0
			var tw: Tween = _skippable(r.create_tween())
			tw.tween_interval(t)
			tw.tween_property(r, "modulate:a", 1.0, 0.12)
		t += ANIM_PURG_STEP
	var held: Control = own_win.get_meta("held") if own_win != null and own_win.has_meta("held") else null
	var fell: bool = held != null and held.modulate.a < 1.0
	if fell:
		# Stage 8b's timing: the window takes its Purgatory look (0.38.0c fix round: the Sin's Purgatory window, which
		# replaced the darkening and the Master in the glass)
		var twh := _skippable(held.create_tween())
		twh.tween_interval(t)
		twh.tween_property(held, "modulate:a", 1.0, HELD_FADE_S)
	var rise_at := t
	t += PURG_WORD_AT   # Stage 12c: PURGATORY a beat after the last carve (was 0.4)
	if master_rise != null and is_instance_valid(master_rise):
		var kind: String = master_rise.get_meta("kind", "")
		if kind == "fall":
			master_falls += 1
			# he rises as the window takes his look, PURGATORY comes in over him, then he laughs and sinks back
			_master_rise(master_rise, rise_at)
			# Stage 12c: never before he is fully up (Stage 8b: he rises, PURGATORY comes in over him, then he laughs)
			_master_laugh(master_rise, maxf(t + PURG_LAUGH_AT, rise_at + MASTER_RISE_S))
		elif kind == "fail":
			# he was watching: he laughs as the last die lands (PURGATORY comes in over him as before)
			seen_escape = s.turn_count
			_master_laugh(master_rise, maxf(0.0, reveal_at))
	if banner != null:
		banner.modulate.a = 0.0
		var bn: Label = banner
		var tw3 := _skippable(bn.create_tween())
		tw3.tween_interval(t)
		tw3.tween_property(bn, "modulate:a", 1.0, 0.15)   # Stage 12c: it lands with the shake and the punch (was a 0.3 fade)
		if not reduce_motion:
			tw3.parallel().tween_method(func(u: float):
				if is_instance_valid(bn):
					bn.pivot_offset = bn.size / 2.0
					bn.scale = Vector2.ONE * (1.0 + (MOMENT_PUNCH_SCALE - 1.0) * sin(PI * u)), 0.0, 1.0, MOMENT_PUNCH_S)
	var gen := page_gen
	var tbl: WeakRef = weakref(table_node)   # weak: a redraw may free the table first
	_skippable(_after(t, func():
		if gen != page_gen:
			return
		_dice_fx("bust", BUST_BUZZ_MS, 0.03, BUST_DB)
		if not reduce_motion and tbl.get_ref() != null:
			_shake(tbl.get_ref())))


## The table shakes (Purgatory's hit): SHAKE_PT points at first, dying away over SHAKE_S, SHAKE_HZ times a second, then
## back exactly where it was. Only the table node moves (the score, the dice and the pot on it with it); its frame is not
## changed.
func _shake(n: Control) -> void:
	if not is_instance_valid(n) or skipping:
		return   # Stage 12c: a skip ends at the moment's end state, the table where it was
	var home: Vector2 = n.get_meta("shake_home", n.position)
	n.set_meta("shake_home", home)
	var amp: float = SHAKE_PT * pt_k
	var step := func(v: float) -> void:
		if not is_instance_valid(n):
			return
		var fade: float = 1.0 - v
		var ph: float = TAU * SHAKE_HZ * SHAKE_S * v
		n.position = home + Vector2(sin(ph), 0.45 * sin(ph * 1.37 + 1.1)) * amp * fade * fade
	var done := func() -> void:
		if is_instance_valid(n):
			n.position = home
			n.remove_meta("shake_home")
	var tw := n.create_tween()
	tw.tween_method(step, 0.0, 1.0, SHAKE_S)
	tw.tween_callback(done)


## Why the other rows are off while an ability is armed, in plain words.
func _armed_reason() -> String:
	if act.is_empty():
		return ""
	if act.by != s.turn:
		return "%s is using %s" % [seat_name(act.by), SHORT.get(act.key, Sins.ability_name(act.key))]
	return "%s is armed" % SHORT.get(act_key(), Sins.ability_name(act_key()))


## The largest level whose tallest turn screen fits this screen's height (LEVEL_NEED).
func _screen_level() -> String:
	var avail: float = size.y - page_top - page_bottom
	for lv in ["normal", "crowded", "small"]:
		if avail / (size.x / float(LEVELS[lv].u)) >= LEVEL_NEED[lv] - 0.5:
			return lv
	return "small"


# ---- layout v2: the turn screen (docs/layout-v2.md)
# The page is three layers over the whole screen: the board (the seats and the table), the effects layer (flying dice),
# then the controls (the top bar, the hint, the tokens, the bottom button, the cards on the table). Every zone has a
# fixed frame for this screen and player count (_frames), in layout points (pt_k viewport units each).

const TABLE_MAX := 360.0     # the table is at most this tall; spare height sits between it and the controls
const CONTROLS_MAX := 430.0  # the controls column is at most this wide (portrait), centred
const ROOMY_MIN := 229.5     # a table this tall or taller uses the roomy layout (name line, score row, line, band, dice)
const SCORE_ROOMY := 56.0    # the score on a roomy table (Stage 4, layout B; Ben, 2026-12-05); the turn screen's fifth size
const SCORE_TIGHT := 40.0    # the score on a tight table (beside its line in a 120-wide box)
const DIE_MAX := 72.0        # the table's dice are never bigger than this (layout B's cap; on an iPad they would reach 109)
## The seat row under the windows (Stage 11g; Ben's card after 11f, "A (Rec.)": "rival dice in one row, no reserved second
## row; the table takes the 27 pt. The strip, the art and Spark's 44 pt tap stay"): plate 22, one row of rival dice
## (RIVAL_D), the strip 44, 4 between them. Until 11g the dice held two rows (51), 129 in all.
const RIVAL_D := 24.0        # a rival die, and the one row they sit in
const RIVAL_GAP := 3.0       # between two rival dice
## Stage 12g (Ben's card after 12e, "Rival trays, raise limit (Rec.)"): a rival's plate and dice sit in one framed panel,
## SEAT_PANEL tall, from SEAT_PANEL_TOP under the window: the plate SEAT_PAD in, PANEL_GAP, the tray, SEAT_PAD and 1 to the
## panel's foot; the strip is STRIP_GAP under it. The panels cost the table SEAT_MORE (6) of height. The active seat's
## panel is the plate alone (its dice are on the felt), with the "Your turn" ribbon under it.
const SEAT_PANEL_TOP := 2.0
const SEAT_PAD := 4.0
const PANEL_GAP := 2.0
const SEAT_PANEL := SEAT_PAD + 22.0 + PANEL_GAP + RIVAL_D + SEAT_PAD + 1.0   # 57
const SEAT_PANEL_IN := 3.0    # the plate and the tray from the panel's sides (the thin rim is 2.5)
const STRIP_GAP := 5.0
const SEAT_UNDER := SEAT_PANEL_TOP + SEAT_PANEL + STRIP_GAP + 44.0   # 108: 102 until Stage 12g
const SEAT_MORE := SEAT_UNDER - (4.0 + 22.0 + 4.0 + RIVAL_D + 4.0 + 44.0)   # 6: what the panels take from the table
## The windows are sized as they were with the two rows held (the sums below run with SEAT_UNDER_WIN), so they do not
## grow at 2 and 3 players; the 27 the one row frees goes to the table (Ben's card: "the table takes the 27 pt").
const SEAT_UNDER_WIN := 129.0
var pt_on := false           # px() is in layout points: the turn screen is being drawn
var v2_on := false           # this redraw's page is the layout v2 turn screen
var pt_k := 1.0              # viewport units a layout point (the turn screen)
var real_k := 1.0            # viewport units a real point of the phone (_frames, _fill_main; fpx's floor)
var lay := {}                # this redraw's frames (_frames)
var fx_layer: Control        # the effects layer: the dice's embers, smoke and flares (Stage 8f)
var token_row: HBoxContainer # the tokens
var table_node: Control      # the table surface (one node: TableSurface)
var hint_override := ""      # shown once in the hint, at the next redraw

## Stage 6b (Ben, 2026-12-05, after Stage 6: the baked room was "too busy"; "Candlelight only"). Behind the board:
## candlelight drawn in code, no pictures. The plain page's dark, a warm pool of light centered on the felt table and
## spilling a little past its rim, and darker corners. The only motion is a very slow, small swell in the pool's
## strength (_BoardLight), held while still, headless or with Reduce Motion on.
const BOARD_POOL_COL := Color(1.0, 0.62, 0.30)   # the candlelight's color
const BOARD_POOL_PEAK := 0.13      # the pool's light at its middle, added over the page (its brightest swell; 0.13 / 1.08 at rest)
const BOARD_POOL_REACH := Vector2(1.08, 1.30)   # the pool's ellipse: the table's half size times this
const BOARD_POOL_SWELL := 0.08     # the swell: the pool's strength goes 8% up and down at most
const BOARD_CORNER_DARK := 0.45    # the corners are this much darker than the page
## The table (A): a dark oxblood baize, drawn, inside a code-drawn wood rim from the room's table top (mockup 2).
const FELT_COL := Color(0.17, 0.055, 0.07)
const WOOD_PIC := "res://assets/art/room/table_top.png"   # the home room's table: the rim's wood (shared with the room, loaded once)
const WOOD_LIP := 60.0            # the picture's first rows are its far edge's lip: the wood starts under them
const WOOD_PX_PT := 1152.0 / 393.0   # the room draws the picture across a 393 pt screen: its pixels a point
const RIM_PT := 9.0               # the rim's width on a roomy table (6 on a tight one)
const RIM_TIGHT_PT := 6.0
const FRAME_METAL_PX := 41.0      # Stage 12g: panel_pewter's metal rim, pixels of its picture (wood from about x 40, y 42; measured for the 12e mockup)
const FELT_UNDER_PX := 36.0       # Stage 12g: the felt's edge, pixels of the frame's picture from its edge (its wood starts at 38)
const FELT_RADIUS_PX := 32.0      # ... and its corners' radius (the wood's is 30 at 38)
## The felt's inset (Stage 7c; Ben, 2026-12-06, on the header block: "this area is also oddly spaced"; his cards during
## the build: "one inset for everything on the felt", "4 pt inset on the SE's short table, 8 pt on the roomy table"):
## everything on the felt (the score, its total, the dice, the pot) starts this far from the rim's inner edge. 16 on a
## roomy table since Stage 11d2 (Ben's card "Line them up at 16 (Rec.)"; 8 before). On a tight table 8 would leave the
## dice at their smallest (48).
const INSET_TIGHT_PT := 4.0       # the tight table's inset (the roomy table's figures are ROOM_PT's since Stage 11d2b)
## Stage 11d2b (MAIN_SCREEN_STAGES.md, "After 11d2"; _room_frames): the roomy felt's figures, minimums, measured on the
## drawn ink by tests/stage11d2b_room_test.gd.
const ROOM_PT := 32.0             # the felt's inner edge to the number's ink (left, top), POT's ring (top, right), the dice (left, bottom)
const ROOM_PILL_GAP := 16.0       # the foot of the number's ink to the top of the total's pill (in Purgatory, its line's row)
const PURG_GAP_PT := 8.0          # PURGATORY's capitals clear of the Purgatory line's ink and of the dice, at least (not Ben's figure: handoff question)
const DIE_FLOOR := 40.0           # dice under this on a roomy table: the number drops to 40 first (Ben's order: dice, then the number)
const CARD_H := 44.0              # a choice card's height (the band's row)
## Stage 12g (Ben, after 12f-1, of the 12e score bar: "look at the picture. we already had it, just needed centered
## text"): the score bar at the top of the felt, POT · THIS TURN · TOTAL ›, built as the 12e mockup drew it
## (scratch/stage12e/mock.gd _mock_table), in place of the big number, the total's pill and POT's ring. In each section
## its label and its value are centered across the section; the total is centered and the › sits to its right in the
## room left over, so it does not push the total off center.
const BAR_PAD := 12.0             # the bar from the felt's inner edge (left, top, right)
const BAR_LABEL_TOP := 8.0        # the labels' row: from the bar's top, 16 tall
const BAR_LABEL_H := 16.0
const BAR_VALUE_H := 60.0         # the values' row under it (the number at 56 in it)
const BAR_FOOT := 6.0             # under the values' row
const BAR_H := BAR_LABEL_TOP + BAR_LABEL_H + BAR_VALUE_H + BAR_FOOT   # 90
const BAR_POT_W := 64.0           # POT's section; TOTAL's is BAR_TOTAL_W; THIS TURN has the rest
const BAR_TOTAL_W := 98.0
const BAR_LABEL_PT := 13.0        # the labels, Cinzel Bold in label ink
const BAR_SIDE_PT := 20.0         # POT's and TOTAL's values, Cinzel Bold
const BAR_ARROW_GAP := 4.0        # the › at least this far from the total's ink and from the section's right edge
const HINT_PAD := 10.0           # Stage 12g: the hint's words this far in from its strip's sides (12e option B)
## 0.38.0c (audit row 18): the hint's strip is as tall as two lines of its words need with room above and below them
## (it was 44, and a two-line hint's letters ran to its rims: c36, c70, c72, c82). The same height for one line, so the
## page does not move when the hint takes a second line; the table gives the 8.
const HINT_H := 52.0
## The most rounded rectangles or painted pieces a 4-player turn screen may draw (docs/layout-v2.md, "Boxes"): 27 since
## Stage 11d2b; about 33 for the framed board (Ben, Stage 12g). tests/table_review_test.gd and table_stage9_11_test.gd hold to it.
const BOX_LIMIT := 36
## Stage 13a (Ben's card "Count the card alone (Rec.)"): a card up over the dim (an action card or a reading card) is
## counted by itself, and may draw at most this many of its own; the page under it keeps BOX_LIMIT.
const CARD_BOX_LIMIT := 9   # the highest own count measured in Stage 13a: the seat card, 9 (iPhone, 4 players)
const HINT_HEAD_IN := 4.0        # ... and, under FREE ATTACKS, the head this far down and the line this far up (clear of the rim)
## The tight table (the SE's; not a supported size): the same bar, shorter (its number is SCORE_TIGHT, 40)
const BAR_VALUE_TIGHT := 44.0
const BAR_FOOT_TIGHT := 2.0
const BAR_LABEL_TOP_TIGHT := 4.0
const CARD_INSET_PT := 16.0       # a choice card's band from the felt's sides (11d2's inset: the card needs the width)
## Where a text's ink sits in its row, layout points, so the felt's gaps are set between the letters and not between
## their line boxes. Measured on screen (tools/header_shots.gd, header_boxes.py): Cinzel Bold's and EB Garamond's own
## shapes at these sizes. A new font, or a new size for one of these rows, means measuring them again.
const SCORE_INK := {56: [8.0, 42.7], 40: [6.4, 30.4]}   # the score (centered in its row, 4 taller than its size): [its digits' top from the row's top, their height]
## The cleaner board (Stage 11d2; Ben's cards after the 11c renders, build/main_screen/handoff_stage_11c.md section 8):
## under the big number the player's new total on a small pewter pill, "830 ›" (Garamond 20, bone; "Small pewter pill
## (Rec.)"): pewter means tappable, and a tap on the number or the pill opens the ledger card. Before the roll the
## points alone ("Points alone (Rec.)"); in Purgatory "740, no score this turn" in red in the pill's row, no pill.
const TOTAL_ROW := 30.0           # the pill's height (its tap area is the number and the pill together, 44 or more)
const TOTAL_PT := 20.0            # the total's size on the pill, and the Purgatory line's
const TOTAL_PAD := 12.0           # the pill's words from its ends
const TOTAL_TAP := " ›"      # the tappable look after the total: a single right angle quote ("830 ›")
const BLOCK_POT_GAP := 16.0       # the number's and the total's boxes stop this far short of the pot
const BAND_DICE_GAP := 4.0        # a choice card at least this far above the dice
## PURGATORY (Cinzel Bold 40, centered in its 44 row) and the Purgatory line (Garamond 20, centered in TOTAL_ROW): their
## ink in their rows, measured on the iPhone's capture (Stage 11d2, scratch/stage11d2/ink_rows.py on
## scratch/stage11d2/d2_shots.gd's 4p_purg; the line's height includes its comma): [ink top from the row's top, ink
## height]. PURGATORY's capitals sit midway between the line's ink and the dice. A new font or size means measuring again.
const PURG_CAP_INK := [6.1, 29.0]
const PURG_LINE_INK := [7.6, 17.0]
## The score ledger's words (Stage 8g; Ben's cards "A: ledger (Rec.)" and "19–20 pt, bone (Rec.)"): since Stage 11d2 only
## in the ledger card (the column on the felt is gone). TOTAL (gold label ink) and the total (warm bone) a size up.
const LEDGER_TOTAL_PT := 40.0     # the total, Cinzel Bold (Stage 12j: the 12e mockup's 40; 24 before)
const LEDGER_TOTAL_WORD_PT := 20.0   # (Stage 12j: 20, the mockup's; 16 before) the word TOTAL, Cinzel Bold in gold label ink (its capitals stand as tall as the rows' figures)
var board_flick_still := 0.0      # the swell while held: 0 its rest; the contrast check sets 1, its brightest
var board_glow: Control           # the light node on screen now (the tests read it)


## The board's background layer: the candlelight, covering the whole screen (the safe areas too). Under the board, so
## under the effects layer and the controls. The pool is placed on the table's frame, so it follows every layout.
## Stage 7b (Ben, 2026-12-06: "Yes (Rec.)"): the same light behind pass the phone, the win screen, How
## to play, the log and Test notes. There spot is the page's subject (the window, the dice to pick from, the card), in
## layout points: the pool sits on it. A page or card filled again gets a new light in place of its old one.
var page_glow: Control            # the light behind the page or card filled last with a spot (the tests read it)


func _board_bg(root: Control) -> void:
	_candlelight(root, Rect2())


## The candlelight behind a page or a card, its pool on spot (layout points).
func _page_bg(root: Control, spot: Rect2) -> void:
	_candlelight(root, spot)


func _candlelight(root: Control, spot: Rect2) -> void:
	var full: Vector2 = size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var at := 0   # over the card's own fill (an overlay's first child), under everything else
	for c in root.get_children():
		if c is _BoardLight:
			root.remove_child(c)
			c.queue_free()
	while at < root.get_child_count() and root.get_child(at).has_meta("bleed"):
		at += 1
	var g := _BoardLight.new()
	g.name = "background"
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.set_meta("bleed", true)   # it reaches the screen's edges on purpose (placed here at every build, not in bleeds)
	root.add_child(g)
	root.move_child(g, at)
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.offset_left = -safe_l
	g.offset_top = -safe_t
	g.offset_right = safe_r
	g.offset_bottom = safe_b
	var mat := ShaderMaterial.new()
	mat.shader = _board_light_shader()
	var tbl: Rect2 = spot if spot.has_area() else lay.table
	g.set_meta("spot", tbl)
	var c_px: Vector2 = tbl.get_center() * pt_k + Vector2(safe_l, safe_t)
	mat.set_shader_parameter("full_px", full)
	mat.set_shader_parameter("center_px", c_px)
	mat.set_shader_parameter("reach_px", tbl.size * 0.5 * pt_k * BOARD_POOL_REACH)
	mat.set_shader_parameter("page", BG)
	mat.set_shader_parameter("col", BOARD_POOL_COL)
	mat.set_shader_parameter("peak", BOARD_POOL_PEAK / (1.0 + BOARD_POOL_SWELL))
	mat.set_shader_parameter("swell", BOARD_POOL_SWELL)
	mat.set_shader_parameter("corner", BOARD_CORNER_DARK)
	g.material = mat
	g.held = motion_held()
	g.still_at = board_flick_still
	if spot.has_area():
		page_glow = g
	else:
		board_glow = g


var _light_shader: Shader
func _board_light_shader() -> Shader:
	if _light_shader == null:
		_light_shader = Shader.new()
		_light_shader.code = "shader_type canvas_item;
uniform vec2 full_px;              // the layer's size, pixels (the whole screen)
uniform vec2 center_px;            // the table's center, pixels
uniform vec2 reach_px;             // the pool's ellipse, pixels
uniform vec3 page : source_color;  // the plain page's dark
uniform vec3 col : source_color;   // the candlelight
uniform float peak = 0.12;         // the pool's light at its middle, at rest
uniform float swell = 0.08;
uniform float f = 0.0;             // the swell now, -1 to 1
uniform float corner = 0.45;
void fragment() {
	vec2 p = UV * full_px;
	vec2 q = (p - center_px) / reach_px;
	float pool = exp(-dot(q, q) * 1.05);                      // about a third of the middle at the ellipse's edge
	vec2 v = (UV - 0.5) * 2.0;
	float edge = clamp(dot(v * vec2(0.85, 0.7), v * vec2(0.85, 0.7)) - 0.25, 0.0, 1.0);
	vec3 base = page * (1.0 - corner * smoothstep(0.0, 1.0, edge));   // the corners darker
	COLOR = vec4(base + col * peak * (1.0 + swell * f) * pool, 1.0);
}"
	return _light_shader


## The candlelight behind the board: its pool swells very slowly on its own clock while it may move; held, at still_at.
class _BoardLight extends ColorRect:
	var held := true:
		set(v):
			held = v
			set_process(not v)
			_flick_at(0.0)
	var still_at := 0.0
	func _ready() -> void:
		color = Color(1, 1, 1, 1)
		set_process(not held)
		_flick_at(0.0)
	func _process(_d: float) -> void:
		_flick_at(Time.get_ticks_msec() / 1000.0)
	func _flick_at(t: float) -> void:
		if material != null:
			material.set_shader_parameter("f", still_at if held else swell_at(t))
	## The swell at time t, -1 to 1 (0 at clock zero): three slow waves (6.1, 9.7, 15.3 s) that share no multiple.
	static func swell_at(t: float) -> float:
		return 0.5 * sin(TAU * t / 6.1) + 0.3 * sin(TAU * t / 9.7) + 0.2 * sin(TAU * t / 15.3)
	func flick() -> float:
		return float(material.get_shader_parameter("f")) if material != null else 0.0


## The table's fill (A): the baize inside the wood rim, the rim's dark edge, the table's 18 pt corner. Drawn in its
## node's own rect, so no frame moves; the table is still one rounded rectangle (shape_counts counts it).
func _felt(t: Control) -> void:
	t.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	# Stage 12g (Ben's card after 12e, "9 pt (Rec.)"): the felt in the cards' metal frame (the kit's pewter panel), drawn
	# so its metal is as thick as the wood rim it replaces (RIM_PT, 9; RIM_TIGHT_PT on a tight table): the felt's inner
	# edge, and every figure measured from it, stays where it was. The frame is the panel's metal alone
	# (panel_pewter_rim, tools/kit_pieces.py) drawn over the felt: its corner fleurs reach over the wood's corners, and
	# with the felt drawn over a whole panel they were cut off (Ben, 2026-12-12: "the fleur de lis on the edges of the
	# frame appear trimmed or cropped"). The felt reaches under the metal to FELT_UNDER_PX of the picture, 2 pixels
	# outside the panel's wood (PANEL_WOOD_INSET 38, radius 30 in tools/kit_pieces.py), so no gap shows between them.
	var rim: float = RIM_PT if lay.roomy else RIM_TIGHT_PT
	var frame_k: float = rim * pt_k / FRAME_METAL_PX   # viewport units a pixel of the frame's picture
	var under: float = FELT_UNDER_PX * frame_k / pt_k  # the felt's edge from the table's, points
	var frame := Panel.new()
	frame.name = "felt_frame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	Kit.panel(frame, "panel_pewter_rim", Vector2.ZERO, null, pt_k)
	var piece: Kit.Piece = frame.get_theme_stylebox("panel")
	piece.panel_k = frame_k
	frame.set_meta("felt_frame", true)
	var fill := ColorRect.new()
	fill.name = "surface_art"
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.set_anchors_preset(Control.PRESET_TOP_LEFT)
	fill.position = Vector2(under, under) * pt_k
	fill.size = (lay.table.size - Vector2(2.0 * under, 2.0 * under)) * pt_k
	fill.set_meta("surface_art", true)
	var mat := ShaderMaterial.new()
	mat.shader = _felt_shader()
	var wood: Texture2D = PerfReadout.load_timed(WOOD_PIC)
	mat.set_shader_parameter("wood", wood)
	mat.set_shader_parameter("size_pt", lay.table.size - Vector2(2.0 * under, 2.0 * under))
	mat.set_shader_parameter("radius_pt", FELT_RADIUS_PX * frame_k / pt_k)
	mat.set_shader_parameter("rim_pt", 0.0)   # the frame is the rim
	mat.set_shader_parameter("px_pt", WOOD_PX_PT)
	mat.set_shader_parameter("wood_px", Vector2(wood.get_width(), wood.get_height()))
	mat.set_shader_parameter("lip_px", WOOD_LIP)
	mat.set_shader_parameter("felt_col", FELT_COL)
	fill.material = mat
	t.add_child(fill)
	t.move_child(fill, 0)
	t.add_child(frame)
	t.move_child(frame, 1)   # over the felt, under everything placed on it


var _felt_sh: Shader
func _felt_shader() -> Shader:
	if _felt_sh == null:
		_felt_sh = Shader.new()
		_felt_sh.code = "shader_type canvas_item;
uniform sampler2D wood : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 size_pt;          // the table, points
uniform float radius_pt = 18.0;
uniform float rim_pt = 9.0;
uniform float px_pt = 2.93;    // the wood picture's pixels a point
uniform vec2 wood_px = vec2(1152.0, 2015.0);
uniform float lip_px = 60.0;
uniform vec3 felt_col : source_color = vec3(0.17, 0.055, 0.07);
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float sd_round(vec2 p, vec2 half_size, float r) {   // signed distance to a rounded rectangle (negative inside), points
	vec2 q = abs(p) - half_size + vec2(r);
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
vec3 wood_at(vec2 p_pt, vec2 shift) {
	vec2 px = p_pt * px_pt + shift;
	vec2 uv = vec2(px.x / wood_px.x, (lip_px + mod(px.y, wood_px.y - lip_px)) / wood_px.y);
	return texture(wood, uv).rgb;
}
void fragment() {
	vec2 p = UV * size_pt;
	vec2 c = p - size_pt * 0.5;
	float d = sd_round(c, size_pt * 0.5, radius_pt);            // the table's edge
	float aa = fwidth(d);
	float inside = 1.0 - smoothstep(-aa, aa, d);
	float d_in = sd_round(c, size_pt * 0.5 - vec2(rim_pt), max(radius_pt - rim_pt, 2.0));   // the rim's inner edge
	float in_top = 1.0 - smoothstep(-aa, aa, d_in);
	vec2 q = c / (size_pt * vec2(0.62, 0.70));
	float pool = exp(-dot(q, q) * 1.1);                         // a soft pool of light over the middle
	float n = vnoise(p * 3.1) * 0.6 + vnoise(p * 0.9) * 0.4;   // the baize's nap
	vec3 top = felt_col * (0.82 + 0.36 * n);
	top *= mix(0.45, 1.0, smoothstep(0.0, 7.0, -d_in));         // the rim's shadow along its inner edge
	top *= mix(0.70, 1.25, pool);
	vec3 rim = wood_at(p.yx, vec2(311.0, 97.0)) * 1.55;         // the same wood across the grain, beveled
	float t = clamp((-d) / rim_pt, 0.0, 1.0);
	rim *= mix(1.35, 0.75, t) * (c.y < 0.0 ? 1.12 : 0.88);
	rim = mix(rim * 0.35, rim, smoothstep(0.0, 1.2, -d));        // a dark line at the very edge
	COLOR = vec4(mix(rim, top, in_top), inside);
}"
	return _felt_sh
var press_key := ""          # a token held down (long press)
var long_done := false       # ... and its long press has shown the detail: the release does nothing


## The screen in real points: the faked device, the phone's own (pixels over its scale), else guessed from its shape.
func screen_points(full: Vector2) -> Vector2:
	var a: float = full.y / maxf(full.x, 1.0)
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]
		return Vector2(d.w, d.w * a)
	if OS.has_feature("mobile"):
		var sc: float = DisplayServer.screen_get_scale()
		var win := Vector2(DisplayServer.window_get_size())
		if sc >= 1.5 and win.x > 0.0:
			return Vector2(win.x / sc, win.x / sc * a)
	if a >= 1.95:
		return Vector2(393.0, 393.0 * a)
	if a >= 1.7:
		return Vector2(375.0, 375.0 * a)
	return Vector2(852.0 / a, 852.0)


## The frames of docs/layout-v2.md for this screen and table size, in layout points from the safe area's top-left.
## Sets pt_k. The model is the doc's, line for line.
func _frames() -> Dictionary:
	var full: Vector2 = size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var pts := screen_points(full)
	real_k = full.x / pts.x   # viewport units a real point
	var T: float = safe_t / real_k
	var B: float = safe_b / real_k
	var zoom: float = maxf(1.0, minf(pts.x / 393.0, pts.y / 852.0))
	var land: bool = pts.x > pts.y
	var need: float = (6.0 + 118.0 + SEAT_UNDER_WIN + 8.0 + 162.0 + 8.0) if land else (6.0 + 44.0 + 8.0 + 100.0 + SEAT_UNDER_WIN + 8.0 + 162.0 + 8.0 + HINT_H + 8.0 + 52.0 + 8.0 + 48.0 + 8.0)
	if (pts.y - T - B) / zoom < need:
		zoom = (pts.y - T - B) / need
	pt_k = real_k * zoom
	var H: float = pts.y / zoom
	var ws: float = size.x / pt_k   # the safe area, in layout points
	var hs: float = size.y / pt_k
	var tight: bool = H < 800.0
	var tok: float = 52.0 if tight else 56.0
	var btn_h: float = 48.0 if tight else 52.0
	var y0 := 6.0
	var y1: float = hs - 8.0
	var f := {"room_third": 0.0, "land": land, "tight": tight, "zoom": zoom, "w": ws, "h": hs}
	var bw: float
	var bx := 16.0
	var sy: float
	var win: float
	var seats_h: float
	if not land:
		win = 118.0 if tight else 150.0
		bw = ws - 32.0
		seats_h = win + SEAT_UNDER_WIN
		var rest: float = (y1 - y0) - (44.0 + seats_h + HINT_H + tok + btn_h + 5.0 * 8.0)
		if rest < 162.0:
			win = maxf(100.0, win - (162.0 - rest))   # the table keeps the 162 its tight layout needs
			seats_h = win + SEAT_UNDER_WIN
			rest = (y1 - y0) - (44.0 + seats_h + HINT_H + tok + btn_h + 5.0 * 8.0)
		# The window zone is as tall as this player count's windows (Stage 4, layout B; Ben, 2026-12-05): a window is as
		# wide as its column allows, so at 3 and 4 players it is shorter than the zone, and the table takes what it leaves.
		var n0: int = s.seats.size()
		var colw0: float = (bw - (n0 - 1) * 8.0) / n0
		var fit: float = minf(colw0, win * WINDOW_RATIO) / WINDOW_RATIO
		# A roomy table is as tall as the 4-player board needs (Ben's card after 11d2b, "Shorter windows (Rec.)"): the
		# number at 56 and five full dice inside the 11d2b figures, PURGATORY and a choice card clear (_room_need).
		# Where it is short (the iPhones at 2 and 3 players), the windows give it, so at every count the board is the same.
		var t0: float = minf(rest + (win - fit), TABLE_MAX)
		var room_need: float = _room_need(bw)
		# Whether the table can be roomy is judged on the height it will have: under the windows the row is SEAT_UNDER,
		# not the SEAT_UNDER_WIN that `rest` was counted with (0.38.0c: judged on t0, the iPhone at 2 and 3 players
		# passed by 0.3 pt, and the hint's 8 pt more (HINT_H 52) tipped it to the tight board under 150 pt windows).
		if minf(t0 + (SEAT_UNDER_WIN - SEAT_UNDER), TABLE_MAX) >= ROOMY_MIN and t0 < room_need:
			fit -= room_need - t0
		win = maxf(100.0, fit)
		# the windows are settled (with the two rows' 129, SEAT_UNDER_WIN); the row under them is SEAT_UNDER, and the
		# height that frees goes to the table
		seats_h = win + SEAT_UNDER
		rest = (y1 - y0) - (44.0 + seats_h + HINT_H + tok + btn_h + 5.0 * 8.0)
		var table: float = minf(rest, TABLE_MAX)
		var spare: float = rest - table
		var cw: float = minf(bw, CONTROLS_MAX)
		var cx: float = 16.0 + (bw - cw) / 2.0
		var y := y0
		f.bar = Rect2(16, y, bw, 44)
		y += 52.0
		f.seats = Rect2(16, y, bw, seats_h)
		sy = y
		y += seats_h + 8.0
		f.table = Rect2(16, y, bw, table)
		y += table + 8.0 + spare
		f.hint = Rect2(cx, y, cw, HINT_H)
		y += HINT_H + 8.0
		f.tokens = Rect2(cx, y, cw, tok)
		y += tok + 8.0
		f.bottom = Rect2(cx, y, cw, btn_h)
	else:
		var ctl: float = clampf(ws * 0.3, 320.0, 400.0)
		bw = ws - 32.0 - 8.0 - ctl
		var cx2: float = 16.0 + bw + 8.0
		var avail: float = y1 - y0
		win = minf(minf(220.0, maxf(118.0, avail - SEAT_UNDER_WIN - 8.0 - 260.0)), (bw - 8.0) / 2.0 / WINDOW_RATIO)
		seats_h = win + SEAT_UNDER
		var rest2: float = avail - seats_h - 8.0
		sy = y0
		f.bar = Rect2(cx2, y0, ctl, 44)
		f.seats = Rect2(bx, y0, bw, seats_h)
		f.table = Rect2(bx, y0 + seats_h + 8.0, bw, minf(rest2, TABLE_MAX))
		f.bottom = Rect2(cx2, y1 - btn_h, ctl, btn_h)
		f.tokens = Rect2(cx2, y1 - btn_h - 8.0 - tok, ctl, tok)
		f.hint = Rect2(cx2, y1 - btn_h - 8.0 - tok - 8.0 - HINT_H, ctl, HINT_H)
	f.win = win
	var n: int = s.seats.size()
	var colw: float = (bw - (n - 1) * 8.0) / n
	var ww: float = minf(colw, win * WINDOW_RATIO)
	var wh: float = ww / WINDOW_RATIO
	var sw: float = minf(colw, ww + 40.0)
	f.cols = []
	for i in n:
		var c: float = bx + i * (colw + 8.0)
		var sx: float = c + (colw - sw) / 2.0
		var py: float = sy + win + SEAT_PANEL_TOP
		f.cols.append({"column": Rect2(c, sy, colw, seats_h), "window": Rect2(c + (colw - ww) / 2.0, sy + win - wh, ww, wh),
			"panel": Rect2(sx, py, sw, SEAT_PANEL),
			"panel_active": Rect2(sx, py, sw, SEAT_PAD + 22.0 + SEAT_PAD),
			"plate": Rect2(sx + SEAT_PANEL_IN, py + SEAT_PAD, sw - 2.0 * SEAT_PANEL_IN, 22),
			"dice": Rect2(sx + SEAT_PANEL_IN, py + SEAT_PAD + 22.0 + PANEL_GAP, sw - 2.0 * SEAT_PANEL_IN, RIVAL_D),
			"strip": Rect2(sx, py + SEAT_PANEL + STRIP_GAP, sw, 44)})
	# the table's parts, from the table's own top-left
	var tw: float = f.table.size.x
	var th: float = f.table.size.y
	# roomy (230 or taller): the number, the total's pill under it, the pot top right, the dice along the foot
	# (_room_frames). Tight: the score with the line beside it, the band, the dice (_tight_frames).
	var roomy: bool = th >= ROOMY_MIN
	f.roomy = roomy
	f.t_name = Rect2()
	if roomy:
		_room_frames(f, tw, th)
	else:
		_tight_frames(f, tw, th)
	f.card = Rect2(f.table.position + f.t_band.position, f.t_band.size)
	return f


## The roomy table. Stage 11d2b's figures (Ben, after 11d2: "do you not feel that this is far too cramped?"; the
## figures in build/main_screen/MAIN_SCREEN_STAGES.md, "After 11d2"), minimums measured on the drawn ink by
## tests/stage11d2b_room_test.gd: the dice 32 from the felt's inner edge (left and right: the row is centered, Stage 12g)
## and from its bottom. Since Stage 12g the number, its total and POT are in the score bar (BAR_*), BAR_PAD in from the
## felt's inner edge at its top; under it the band (a choice card, PURGATORY, FINAL ROUND, the Master) down to the dice.
## The height past what the bar, the band's least (_room_mid_need) and the dice need (_room_need) is shared as the 12e
## mockup shared it: two thirds to the band, one third under the dice.
## What gives way where a table is short: the die (the largest that keeps five across, at most DIE_MAX, and the band's
## least above it). The bar keeps its size.
func _room_frames(f: Dictionary, tw: float, th: float) -> void:
	# antialiasing lights a pixel past an outline (a glyph's, a die face's filtered edge), and where a frame falls between
	# pixels (the Max: 3.36 pixels a point) that pixel is one further out: every figure is kept two pixels clear, so the
	# drawn ink meets the figure on every screen scale (tests/stage11d2b_room_test.gd measures it)
	var aa: float = 2.0 / pt_k
	var e: float = RIM_PT + ROOM_PT + aa   # the figure's 32 from the felt's inner edge, from the table's own edge
	var spare: float = maxf(0.0, th - _room_need(tw))
	f.room_third = spare / 3.0
	var bar := Rect2(RIM_PT + BAR_PAD, RIM_PT + BAR_PAD, tw - 2.0 * (RIM_PT + BAR_PAD), BAR_H)
	var bottom: float = th - e - spare / 3.0   # the dice's foot
	var across: float = floorf((tw - 2.0 * e - 4.0 * 8.0) / 5.0)
	var die: float = floorf(minf(minf(across, DIE_MAX), bottom - bar.end.y - _room_mid_need()))
	f.score_pt = SCORE_ROOMY
	f.die = die
	_bar_frames(f, bar, BAR_LABEL_TOP, BAR_VALUE_H)
	f.t_dice = Rect2(e, bottom - die, tw - 2.0 * e, die)
	_band_frames(f, tw, RIM_PT + CARD_INSET_PT)
	if f.die < 24.0:
		push_error("layout: a roomy table of %.1f leaves dice of %.0f under the score bar" % [th, f.die])


## The score bar's frames (table points): the bar, its three sections (t_pot, t_score: THIS TURN, t_total), and in each
## the label's row and the value's row (t_*_label, t_score is the number's row). t_from is the total's value row (the
## name the 11d2 pill's row had: the reveal and the moments read it).
func _bar_frames(f: Dictionary, bar: Rect2, label_top: float, value_h: float) -> void:
	var mid_w: float = bar.size.x - BAR_POT_W - BAR_TOTAL_W
	var vy: float = bar.position.y + label_top + BAR_LABEL_H
	f.t_bar = bar
	f.t_pot = Rect2(bar.position.x, bar.position.y, BAR_POT_W, bar.size.y)
	f.t_mid_sec = Rect2(bar.position.x + BAR_POT_W, bar.position.y, mid_w, bar.size.y)
	f.t_total = Rect2(bar.end.x - BAR_TOTAL_W, bar.position.y, BAR_TOTAL_W, bar.size.y)
	f.t_score = Rect2(f.t_mid_sec.position.x, vy, mid_w, value_h)
	f.t_from = Rect2(f.t_total.position.x, vy, BAR_TOTAL_W, value_h)
	f.t_pot_value = Rect2(bar.position.x, vy, BAR_POT_W, value_h)
	f.t_label_y = bar.position.y + label_top


## The band (table points): t_mid, everything between the bar's foot and the dice's top across the felt; t_band, a
## choice card's CARD_H row centered in it, x in from the table's edge.
func _band_frames(f: Dictionary, tw: float, x: float) -> void:
	var top: float = (f.t_bar as Rect2).end.y
	f.t_mid = Rect2(x, top, tw - 2.0 * x, (f.t_dice as Rect2).position.y - top)
	f.t_band = Rect2(x, top + (f.t_mid.size.y - CARD_H) / 2.0, tw - 2.0 * x, CARD_H)


## The table height a roomy table of width tw needs: the bar, the band's least (_room_mid_need) and the die as big as
## five across allow (at most DIE_MAX), 32 (and antialiasing's two pixels) from the felt's bottom. The same sums as
## _room_frames, solved for the table's height, so the two cannot drift apart. _frames gives the windows' height to the
## table where it is shorter than this (Ben's card after 11d2b, "Shorter windows (Rec.)").
func _room_need(tw: float) -> float:
	var aa: float = 2.0 / pt_k
	var e: float = RIM_PT + ROOM_PT + aa
	var across: float = floorf((tw - 2.0 * e - 4.0 * 8.0) / 5.0)
	var die: float = minf(across, DIE_MAX)
	# 0.01 over, so _room_frames' floorf lands on the die and not one under it
	return RIM_PT + BAR_PAD + BAR_H + _room_mid_need() + die + e + 0.01


## The band's least height (from the bar's foot to the dice's top): a band card (Stage 12f: its label line, its gap and
## its row of tiles) BAND_DICE_GAP clear of the bar and of the dice, or PURGATORY's capitals PURG_GAP_PT clear of both,
## whichever needs more.
func _room_mid_need() -> float:
	var aa: float = 2.0 / pt_k
	var by_purg: float = 2.0 * (PURG_GAP_PT + aa) + float(_purg_cap_ink()[1])
	var by_card: float = BAND_LABEL_H + BAND_GAP + CARD_H + 2.0 * BAND_DICE_GAP
	return maxf(by_purg, by_card)


## The big number's ink in its row at this size, [top from the row's top, height] (layout points): the box of every
## digit and sign it can show ("+", "−", 0 to 9) from the glyphs' outlines, so any number's ink is inside it (round
## digits stand taller than flat ones). Worked out from the font, not measured: a new font or size needs nothing.
func _number_ink(size_pt: float) -> Array:
	var ink: Array = _text_ink(cinzel_bold, [0.2, 0.25], size_pt, size_pt + 4.0, "+−0123456789")
	if ink.is_empty():
		push_error("the table: no outlines for the big number’s glyphs; its ink is taken from SCORE_INK")
		return SCORE_INK.get(int(size_pt), [0.0, size_pt])
	return ink


## PURGATORY's capitals (Cinzel Bold 40, centered in the band's CARD_H row) and the Purgatory line (Garamond TOTAL_PT,
## centered in TOTAL_ROW, any points: every digit and the line's words, the comma's tail included), [ink top from the
## row's top, ink height], from the glyphs' outlines as _number_ink (Stage 11d3: the hand-measured PURG_CAP_INK and
## PURG_LINE_INK put PURGATORY 7.3 from the dice where 8 was meant; they stay only as the fallback).
func _purg_cap_ink() -> Array:
	var ink: Array = _text_ink(cinzel_bold, [0.2, 0.25], 40.0, CARD_H, "PURGATORY")
	if ink.is_empty():
		push_error("the table: no outlines for PURGATORY’s glyphs; its ink is taken from PURG_CAP_INK")
		return PURG_CAP_INK
	return ink


func _purg_line_ink() -> Array:
	var ink: Array = _text_ink(garamond, [0.12, 0.08], TOTAL_PT, TOTAL_ROW, "0123456789, no score this turn")
	if ink.is_empty():
		push_error("the table: no outlines for the Purgatory line’s glyphs; its ink is taken from PURG_LINE_INK")
		return PURG_LINE_INK
	return ink


## The ink of any of these characters in a label of this font (trimmed as _tight, at size_pt) centered in a row row_pt
## tall: [the ink's top from the row's top, its height] in layout points; empty if the font gives no outlines.
func _text_ink(base: Font, trims: Array, size_pt: float, row_pt: float, chars: String) -> Array:
	var sz := maxi(int(ceil(size_pt * real_k - 0.001)), int(round(size_pt * pt_k)))   # the label's pixel size on the turn screen (fpx with pt_on; _frames runs before pt_on is set)
	var f: Font = _tight(base, sz, trims[0], trims[1])   # the label's font (_cinzel_label, _garamond_label)
	var ts := TextServerManager.get_primary_interface()
	var tl := TextLine.new()
	tl.add_string(chars, f, sz)
	var y0 := INF
	var y1 := -INF
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		for p in c.get("points", PackedVector3Array()):
			y0 = minf(y0, p.y)
			y1 = maxf(y1, p.y)
	if y0 == INF:
		return []
	# the label centers its line in its row: the baseline is the line's top plus the ascent
	var base_y: float = (row_pt * pt_k - f.get_height(sz)) / 2.0 + f.get_ascent(sz)
	return [(base_y + y0) / pt_k, (y1 - y0) / pt_k]


## The tight table (the SE's short one; the SE is not a supported size): the score bar shorter (its number SCORE_TIGHT),
## the band, the dice at the foot. The die gives way where the table is short.
func _tight_frames(f: Dictionary, tw: float, th: float) -> void:
	var pad: float = RIM_TIGHT_PT + INSET_TIGHT_PT
	var iw: float = tw - 2.0 * pad
	f.score_pt = SCORE_TIGHT
	var bar := Rect2(pad, pad, iw, BAR_LABEL_TOP_TIGHT + BAR_LABEL_H + BAR_VALUE_TIGHT + BAR_FOOT_TIGHT)
	_bar_frames(f, bar, BAR_LABEL_TOP_TIGHT, BAR_VALUE_TIGHT)
	# the dice: the largest that leaves the band its least and keeps five across, at most DIE_MAX
	var across: float = floorf((iw - 4.0 * 8.0) / 5.0)
	var room: float = th - pad - bar.end.y - (CARD_H + 2.0 * BAND_DICE_GAP)
	f.die = floorf(minf(minf(across, DIE_MAX), room))
	f.t_dice = Rect2(pad, th - pad - f.die, iw, f.die)
	_band_frames(f, tw, pad)
	if f.die < 24.0:
		push_error("layout: a tight table of %.1f leaves dice of %.0f under the score bar" % [th, f.die])


## A full-screen layer of the turn screen; it takes no taps itself.
func _layer(parent: Control, name: String) -> Control:
	var c := Control.new()
	c.name = name
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


## Puts a node at a frame given in layout points (its parent's own).
## 0.38.0d part 5: the node gets its frame before it joins its parent. Added first, a Label that wraps
## (AUTOWRAP_WORD_SMART) into a parent already on screen works out its least height at width 0, a word a line, and the
## size set after it is held to that height: the Sin pick's one-line ability lines came out 722 x 1284 px after the
## arrows rebuilt the page (scratch/build038d/s6/autowrap_probe.gd: 2797 px tall for a 137 px line). The same order hit
## every wrapping label put by hand into a parent on screen (the moments' line on moment_layer, the hint, the Test notes
## header). Guard: fix038d_test test_put_wrap.
func _put(parent: Control, n: Control, r: Rect2) -> Control:
	if n.get_parent() != null:
		n.get_parent().remove_child(n)
	n.set_anchors_preset(Control.PRESET_TOP_LEFT)
	n.custom_minimum_size = r.size * pt_k
	n.position = r.position * pt_k
	n.size = r.size * pt_k
	parent.add_child(n)
	return n


## The turn screen (layout v2). The win screen keeps the old one until Phase B.
func _page_turn() -> void:
	if s.phase == Rules.OVER:
		_page_win()
		return
	pt_on = true
	lay = _frames()
	later = []
	var root := Control.new()
	root.name = "turn"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	var board := _layer(root, "board")
	_board_bg(root)   # the background layer, first: under the board, the effects and the controls
	fx_layer = _layer(root, "effects")
	var ui := _layer(root, "controls")
	# Stage 12f: a card up (the target card, Hubris's, a band card) sits on its own layer over a blocker, so everything
	# under it takes no tap but the Menu (_CardBlock)
	card_layer = _layer(root, "cards")
	card_up = false
	moment_layer = _layer(root, "moments")   # Stage 11d3: the moments, over everything on the page
	escape_end = -1.0
	free_head = false
	var focus: int = s.turn
	page_gen += 1
	_pops_prepare()   # 0.38.0d: before the plates are drawn (a seat's matching pop waits for its own)
	# Stage 13b, fourth session: a reveal from an earlier page that has already let the table go (_reveal_now ran, only
	# _reveal_end was left) died with that page's score label, which owned its tween, if the page was rebuilt within
	# AFTER_FADE (End turn tapped at once). Left set, it made the next roll without pops skip scheduling _reveal_now
	# below (rev.is_empty()), so holding stayed on and a CPU's turn waited for ever. Mid-reveal (holding) it is kept.
	if not rev.is_empty() and int(rev.gen) != page_gen and not holding:
		rev = {}
	# a new roll: until its last die has landed the roller's plate keeps the total it had, the crown and FINAL ROUND
	# stay as they were, and the score, its line, the tokens and the bottom button are hidden and take no taps
	reveal_at = _reveal_time(focus)
	if reveal_at > 0.0:
		# the game's own clock (a tween, as every delayed call here: _after), not the machine's: the tests step it
		if reveal_clock != null and reveal_clock.is_valid():
			reveal_clock.kill()
		reveal_clock = _after(reveal_at, func(): pass)
		reveal_total = reveal_at
		reveal_turn = s.turn_count
	elif animate and reveal_turn == s.turn_count and reveal_clock != null and reveal_clock.is_valid() and reveal_clock.is_running():
		# built again before the dice have landed (a Sin card opened and closed, a resize): the rest of the wait still holds
		reveal_at = maxf(0.0, reveal_total - reveal_clock.get_total_elapsed_time())
	holding = reveal_at > 0.0
	plate_long = _plates_fit()
	# the seats: one fixed row in seat order; the player whose turn it is lights up in place
	# Stage 10b4, quick win 9 (Ben's card "Dim (Rec.)"), changed in Stage 10c ("Dim targets only (Rec.)"): while an ability
	# with targets is armed, the windows that cannot be targeted go dim; the felt and the user's own window stay lit
	dim_untargeted = false
	if not act.is_empty():
		for i in s.seats.size():
			var ai := _arm_info(i)
			dim_untargeted = dim_untargeted or ai.get("target", false)
	# Stage 10d: the target card holds what firing does on each player, so the strips show each seat's status meanwhile
	var target_in := _target_seats()
	felt_target = not target_in.is_empty()
	for i in s.seats.size():
		_put(board, _seat_v2(i, focus), lay.cols[i].column)
	# the table: the score, the dice and the pot on one surface
	_put(board, _table_v2(focus), lay.table)
	# the top bar: the round (or FINAL ROUND), Menu
	_top_bar(ui)
	# Strike's or Deal's choice, or Jealous Grasp's copies: a card on the table, in the chooser's seat colour
	var card := _table_card()
	if card != null:
		_place_card(card_layer, card)   # Stage 12f: a card up, on the cards layer (Stage 12g: in the band, the bar in view)
	# the one instruction: the hint line
	title = _garamond_label("", 16, BONE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.set_meta("hint", true)
	_wrap_even(title, true)   # 0.38.0b fault 6: no lone last line ("Player 4.")
	# Stage 12g (12e option B, "the hint alone"): the line sits in a framed strip, the kit's wood in a muted thin rim,
	# its words 10 in from each side. The strip is the label's own stylebox, so it goes and comes with the line.
	title.add_theme_stylebox_override("normal", Kit.style("inset_wood", Color.WHITE, Vector2(HINT_PAD * pt_k, 0),
		Color(MUTED, 0.6), pt_k, Kit.SLIM_STRIP * pt_k))
	title.set_meta("piece", "inset_wood")
	_put(ui, title, lay.hint)
	# Stage 10d: the target card or the Hubris card on the felt, down over the hint's place (its sentence says it)
	_felt_cards(card_layer, target_in)
	card_up = felt_card != null or card != null
	if card_up:
		_card_block()
	if cpu_turn() and not person_acting():
		_cpu_dim(card_layer, true)   # Stage 13b: a CPU's target card, Hubris card or Confirm is its own: dimmed, off
	# the tokens and the bottom button
	buttons = Control.new()
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ctl: Rect2 = lay.tokens.merge(lay.bottom)
	_put(ui, buttons, ctl)
	token_row = HBoxContainer.new()
	token_row.add_theme_constant_override("separation", px(8))
	token_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(buttons, token_row, Rect2(lay.tokens.position - ctl.position, lay.tokens.size))
	var any := _tokens()
	# Stage 12f: with a card up its own buttons are the ones to press: the bottom button's place stays empty and the
	# tokens are drawn dimmed and switched off
	var bottom: Control = null if card_up else _bottom_v2()
	var cpu_lock: bool = cpu_turn()
	if bottom != null and cpu_lock:
		_cpu_dim(bottom)   # Stage 13b: the person's buttons, dimmed and off while a CPU plays
	if cpu_lock and spark_beat and not card_up:
		bottom = _go_on()   # Stage 13c: the Spark beat's Go on, live, in the bottom button's place
	if card_up or cpu_lock:
		for b in token_row.get_children():
			if b is Control:
				if b is BaseButton:
					b.disabled = true
				# 0.38.0c (audit row 11): the armed token keeps full strength (its gold says what is armed; at 0.45 it read
				# as off); it is switched off like the rest while the card is up
				var lit: bool = ["armed", "confirm"].has(str(b.get_meta("token", "")))
				if b.modulate.a > 0.5 and not lit:
					b.modulate.a = CARD_UNDER_DIM
				b.set_meta("under_card", true)
	if bottom != null:
		_put(buttons, bottom, Rect2(lay.bottom.position - ctl.position, lay.bottom.size))
	title.text = _hint_now(any)
	if s.phase == Rules.FATE and not act.is_empty() and act.by == s.turn and ["hubris", "glance"].has(act_key()):
		title.text = _armed_hint()
	if cost_line != "" and act.is_empty():
		title.text = cost_line   # a free attack's cost changed: why (Stage 10b4)
	var free_said: String = cost_line if free_head and act.is_empty() else ""
	title.set_meta("free_key", free_key)
	cost_line = ""
	if card_hint != "":
		title.text = card_hint   # the card is the instruction: the hint says what happened
	if flash_line != "":
		title.text = flash_line   # what the last ability did, in full, until the next tap
	if hint_override != "":
		title.text = hint_override
		hint_override = ""
	if practice != null and practice.hint() != "":
		title.text = practice.hint()   # Stage 10e: "Tap to speed up." while a rival plays
	if cpu_turn() and flash_line == "" and not person_acting():
		# Stage 13b (Ben, 2026-12-13: "The hint bar on a CPU's turn shows only what just happened and is empty
		# otherwise"; "<Sin> is playing" stays under the portrait only). The bar keeps its frame, empty, so nothing moves.
		# A person acting on the CPU's turn (their choice card, their Spark armed) keeps their own line.
		title.text = ""
	if cpu_turn() and spark_beat and not person_acting():
		title.text = beat_hint()   # Stage 13d: the beat says what it is for, only while it lasts (_end_beat redraws)
	_hint_two_lines()
	pt_on = false
	for f in later:
		f.call()
	later = []
	if reveal_at > 0.0:
		# the big +N counts up from +0 as it comes in (Stage 8), to the number it shows: the roll's own score, or (Stage
		# 11e) the turn's total change when a step came with the roll (a Whisper swap that saved a falling roll pays 50 as
		# it settles it: the number shows the roll less 50, and it did not count; POLISH.md, 11d1)
		var big_n: int = s.seats[focus].points - roll_before
		# a roll into Purgatory scores nothing and does not count
		var counts: bool = score_label != null and is_instance_valid(score_label) and not s.seats[focus].purgatory and big_n > 0 and score_label.text == _sgn(big_n)
		# the line under the score, which already says the total, waits for the count to land (Stage 8e, Ben's card "Line
		# after count"); with Reduce Motion on it comes with the score (the count still runs there, but nothing is held
		# back for it)
		var line_waits: bool = counts and not reduce_motion
		# Stage 12b: the scoring dice pop one by one and the number counts with them (_score_reveal); else as before
		var pops: Array = _pop_plan(focus, big_n) if counts and REVEAL_POPS else []
		rev_after = SCORE_COUNT
		rev_now_at = reveal_at
		rev_count_at = reveal_at + SCORE_COUNT
		var hidden: Array = [score_label, total_box, token_row, bottom] + ([title] if not pops.is_empty() else [])
		for n in hidden:
			if n != null and is_instance_valid(n):
				n.modulate.a = 0.0
				if not pops.is_empty() or (n == total_box and line_waits):
					continue   # _count_score or _score_reveal shows them
				var tw: Tween = n.create_tween()
				tw.tween_interval(reveal_at)
				tw.tween_property(n, "modulate:a", _rest_a(n), 0.15)
		if not pops.is_empty():
			_score_reveal(focus, big_n, pops, bottom)
		elif counts:
			_count_score(score_label, big_n, reveal_at, [total_box] if line_waits else [])
		# no taps on what is hidden: the tokens and the bottom button are switched off, and a blocker lies over them and
		# the table, so a second tap on Roll lands on nothing
		locked = []
		for b in _buttons_in(buttons):
			if not b.disabled:
				b.disabled = true
				locked.append(b)
		reveal_block = Control.new()
		reveal_block.mouse_filter = Control.MOUSE_FILTER_STOP
		reveal_block.set_meta("reveal_lock", true)
		_put(ui, reveal_block, Rect2(lay.table.position, lay.table.size))
		var cover := Control.new()
		cover.mouse_filter = Control.MOUSE_FILTER_STOP
		cover.set_meta("reveal_lock", true)
		reveal_block.add_child(cover)
		cover.position = (ctl.position - lay.table.position) * pt_k
		cover.size = ctl.size * pt_k
		# Stage 12b: a tap on the table or the controls while the roll is revealed ends the reveal at once
		reveal_block.gui_input.connect(_on_reveal_tap)
		cover.gui_input.connect(_on_reveal_tap)
		if rev.is_empty():
			_after(reveal_at, _reveal_now.bind(page_gen))
	if free_said != "" and title.text.replace("\u00A0", " ") == free_said:
		_free_head()   # Stage 11d3: FREE ATTACKS over the hint's why
	if turn_start_due:
		turn_start_due = false
		_turn_start(ui)
	if awaken_closed:
		awaken_closed = false
		_moment()   # Stage 11d3c: the awakening's card has gone and the board is back: no crossfade of the old page
	# Stage 11d3: the awakening on a player's first turn of round 2, else FINAL ROUND opening a turn of the final round
	if _awaken_on():
		_awaken_start()
	elif _final_open_on():
		_final_open_start()


var turn_start_due := false   # "I'm Player n" was tapped: the next turn page plays the turn start
var resume_as_was := -1       # Stage 12j: the turn (turn_count) Continue opened on, already rolled: shown as it was
var view_as_was := false      # ... the next redraw is that turn's page: no fade in (_transitions)


## The turn start (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the storyboard is
## build/main_screen/stage10c/mockups/storyboard_turnstart_iphone.png): after "I'm Player n" the player's window rises into
## place and lights (0 to 0.30 of TURN_START_S's 0.6 s), the tokens and the bottom button fade in (0 to 0.15), then the
## score, its total and the hint (0.45 to 0.60). Until Stage 11d2 their name also came up large in the middle of the felt
## and settled into the name line; the cleaner board has no name line, so that part is gone with it (a question for Ben
## in build/main_screen/handoff_stage_11d2.md). Only the look moves: every button takes its tap from the first
## frame (nothing is locked). Reduce Motion: the fades alone (the window lights where it is). Still and headless:
## nothing (animate is off).
func _turn_start(ui: Control) -> void:
	if not animate:
		return
	var k: float = TURN_START_S / 0.6
	var fade_in := func(n: Control, at: float, dur: float) -> void:
		if n == null or not is_instance_valid(n):
			return
		var rest: float = _rest_a(n)
		n.modulate.a = 0.0
		var tw := n.create_tween()
		tw.tween_interval(at * k)
		tw.tween_property(n, "modulate:a", rest, dur * k)
	if own_win != null and is_instance_valid(own_win):
		var w: Control = own_win
		var lit: Color = w.modulate   # the window's own look (it is lit in place; nothing else is changed)
		w.modulate = Color(lit.r * 0.45, lit.g * 0.45, lit.b * 0.45, lit.a)
		var tw := w.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(w, "modulate", lit, 0.3 * k)
		if not reduce_motion:
			var home: float = w.position.y
			w.position.y = home + TURN_LIFT_PT * pt_k
			tw.tween_property(w, "position:y", home, 0.3 * k)
	# Stage 12c: the tokens, then the bottom button, a beat each after the window (they came with it until 12c)
	if buttons != null and is_instance_valid(buttons):
		for c in buttons.get_children():
			fade_in.call(c, TURN_TOKENS_AT if c == token_row else TURN_BOTTOM_AT, 0.15)
	for n in [score_label, total_box, title]:
		fade_in.call(n, 0.45, 0.15)


## FINAL ROUND · BEAT n in the top bar (FINAL · BEAT n where that does not fit), or the round; while a roll is still
## landing, what it said before the roll.
func _final_banner() -> void:
	var words := ""
	if holding:
		words = final_shown
	elif cross_hold:
		words = ""   # Stage 11d3: crossing 1000 brings the plank in when it ends
	else:
		var fl := Rules.final_leader(s)
		if fl >= 0:
			# 0.38.0d (D18, c11a): on the leader's own turn it says they lead (it asked them to beat their own score)
			var tail: String = "BEAT %d" % s.seats[fl].points
			if fl == s.turn and not Rules.final_tied(s):
				tail = "YOU LEAD" if not s.seats[fl].cpu else "%s LEADS" % seat_tag(fl).to_upper()
			words = "FINAL ROUND · " + tail
			if cinzel_bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x > px(lay.bar.size.x - 72 - 20):
				words = "FINAL · " + tail
		final_shown = words
	final_box.visible = words != ""
	header.visible = words == ""
	if round_plaque != null and is_instance_valid(round_plaque):
		round_plaque.visible = header.visible
	final_label.text = words


## Seconds until the last die of a new roll of this seat has landed (0 when nothing is landing).
func _reveal_time(i: int) -> float:
	if not animate or s.phase == Rules.FATE or seen_rolls.size() <= i or seen_rolls[i] == null:
		return 0.0
	var faces: Array = s.seats[i].last_roll
	var was_r: Array = seen_rolls[i]
	if was_r == faces or was_r.size() == faces.size() + 1:
		return 0.0   # unchanged, or a die left the row (Feast, a die lent)
	var changed := 0
	for j in faces.size():
		if not (j < was_r.size() and was_r[j] == faces[j] and was_r.size() == faces.size()):
			changed += 1
	return (changed - 1) * _die_step(changed) + ANIM_DIE if changed > 0 else 0.0


## The total a plate shows: the turn player's from before the roll while it is still landing.
func _shown_pts(i: int) -> int:
	if holding and i == s.turn and seen_points.size() > i:
		return seen_points[i]
	return s.seats[i].points


func _shown_purg(i: int) -> bool:
	if holding and i == s.turn:
		return roll_purg
	return s.seats[i].purgatory


## The roll has landed: the plates take the new totals (counted up), the crown and FINAL ROUND follow, and the tokens and
## the bottom button take taps again. Nothing else is rebuilt.
func _reveal_now(gen: int) -> void:
	if gen != page_gen or not holding or page == null or not is_instance_valid(page):
		return
	holding = false
	pt_on = true
	for i in s.seats.size():
		var old: Control = panels[i].get("plate")
		if old == null or not is_instance_valid(old):
			continue
		var nw := _plate_v2(i)
		var par := old.get_parent()
		par.add_child(nw)
		par.move_child(nw, old.get_index())
		nw.position = old.position
		nw.size = old.size
		par.remove_child(old)
		old.queue_free()
		panels[i].plate = nw
		panels[i].points = nw.get_meta("points")
		_show_points(i, s.seats[i].points)
	hit_reveal = {}
	if final_box != null and is_instance_valid(final_box):
		_final_banner()
	pt_on = false
	for b in locked:
		if is_instance_valid(b):
			b.disabled = false
	locked = []
	if reveal_block != null and is_instance_valid(reveal_block):
		reveal_block.queue_free()
	reveal_block = null
	revealed.emit()
	_cue_update()   # the roll has landed: what to tap next can be shown


## The top bar: ROUND 4 · TO 1000, or FINAL ROUND · BEAT 1040 in its place; Menu on the right.
func _top_bar(ui: Control) -> void:
	var bar: Rect2 = lay.bar
	header = _cinzel_label("ROUND %d · TO %d" % [s.round_number, int(s.cfg.win)], 13, Kit.ink("label"), true)
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Stage 12g (Ben's card after the board mockup, "Adopt, all four": "the round on a plaque"): the round line on the
	# kit's wood in a thin rim, PLAQUE_PAD past its words each side, PLAQUE_H tall, centered in the bar's height
	var pw: float = minf(_cinzel_w(header.text, 13) / pt_k + 2.0 * PLAQUE_PAD, bar.size.x - 72)
	round_plaque = Panel.new()
	round_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(round_plaque, "inset_wood", Vector2.ZERO, Kit.BONE.darkened(0.25), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	round_plaque.set_meta("plaque", true)
	var plr := Rect2(bar.position + Vector2(0, (bar.size.y - PLAQUE_H) / 2.0), Vector2(pw, PLAQUE_H))
	_put(ui, round_plaque, plr)
	_put(ui, header, plr)
	var fl := Rules.final_leader(s)
	final_box = PanelContainer.new()
	Kit.panel(final_box, "inset_wood", Vector2(px(8), 0), BONE, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)   # the kit: wood in a thin bone rim
	final_label = _cinzel_label("", 13, Kit.ink("title"), true)
	final_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Kit.gilt(final_label)   # FINAL ROUND · BEAT n: gold leaf
	final_box.add_child(final_label)
	_final_banner()
	_put(ui, final_box, Rect2(bar.position + Vector2(0, 6), Vector2(bar.size.x - 72, bar.size.y - 12)))   # always in the tree (hidden when not the final round): nothing built is left over
	help_btn = _outline_button("menu", "Menu", _on_menu)
	help_btn.add_theme_font_size_override("font_size", fpx(13))
	help_btn.add_theme_font_override("font", cinzel_bold)
	Kit.button(help_btn, "pill_pewter", 44.0 * pt_k)
	_put(ui, help_btn, Rect2(Vector2(bar.end.x - 64, bar.position.y), Vector2(64, 44)))


const PLAQUE_H := 30.0     # Stage 12g: the round's plaque
const PLAQUE_PAD := 12.0
var round_plaque: Control   # Stage 12g: the plaque behind the round line (hidden with it in the final round)


## A seat (v2): a column of fixed frames, the arched window, the plate, the rival dice, the strip. Nothing on the art.
var active_seat := -1   # 0.38.0d (D27): the seat whose panel wears the turn rim now (its plate has no rim of its own)


func _seat_v2(i: int, focus: int) -> Control:
	active_seat = focus if s.winner < 0 else -1
	var p = s.seats[i]
	var c: Dictionary = lay.cols[i]
	var o: Vector2 = c.column.position
	var col := Control.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_meta("seat", i)
	var info := _arm_info(i)
	var state := "normal"
	if i == focus:
		state = "active"
	if p.purgatory:
		state = "purgatory" if i != focus else "active_purgatory"
	if info.has("why"):
		state = "dimmed"
	elif info.get("target", false):
		state = "target"
	elif info.get("choose", false):
		state = "choose"
	elif flash.has(i) and is_loss(str(flash[i])) and i != focus:
		state = "hit"
	var win := _arch_window(i, c.window.size, state)
	_put(col, win, Rect2(c.window.position - o, c.window.size))
	if spark_named(i) >= 0:
		# Stage 10d: Wrath's window glows while its Spark is named in its strip
		var sg := _SparkGlow.new()
		sg.col = SPARK_EMBER
		sg.k = pt_k
		sg.moving = not motion_held()
		sg.set_anchors_preset(Control.PRESET_FULL_RECT)
		sg.set_meta("spark_glow", true)
		win.add_child(sg)
	if info.get("target", false):
		btn["target%d" % i] = win
		var bw := str(info.get("badge", ""))
		win.set_meta("words", bw.left(1).to_upper() + bw.substr(1))
	# Stage 12g: the seat's framed panel: a rival's holds its plate over its dice tray (rim muted); the active seat's is the
	# plate alone, its rim in the seat's color, lit, with a glow round it, and the "Your turn" ribbon under it
	var active: bool = i == focus and s.winner < 0
	var pr: Rect2 = c.panel_active if active else c.panel
	if active:
		var g := _SeatGlow.new()
		g.col = SEAT_COLORS[i]
		g.k = pt_k
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.set_meta("seat_glow", true)
		_put(col, g, Rect2(pr.position - o, pr.size))
	var sp := Panel.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(sp, "inset_wood", Vector2.ZERO, SEAT_COLORS[i] if active else Color(Kit.MUTED, 0.75), pt_k,
		Color(Kit.LIT, Kit.LIT, Kit.LIT) if active else Color.WHITE, Kit.SLIM_STRIP * pt_k)
	sp.set_meta("seat_panel", i)
	_put(col, sp, Rect2(pr.position - o, pr.size))
	if not active:
		var rule := _SeatRule.new()
		rule.col = Color(Kit.MUTED, 0.75 * 0.35)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(col, rule, Rect2(Vector2(pr.position.x + 8.0, c.plate.end.y + PANEL_GAP / 2.0 - 0.25) - o, Vector2(pr.size.x - 16.0, 0.5)))
	var plate := _plate_v2(i)
	_put(col, plate, Rect2(c.plate.position - o, c.plate.size))
	# the rival dice, in one row (Stage 11g). The active seat's are on the table.
	var hold := Control.new()
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(col, hold, Rect2(c.dice.position - o, c.dice.size))
	# Stage 13c: one row by construction (an HBox, not a flow that wraps), its dice and gaps floored to pixels (rival_px):
	# rival_shown counts the places in points, and dice rounded up one by one made the row wider than its tray on the
	# Max (3.36 px a point: 3 x 81 + 2 x 10 = 263 px in 262.8), so the flow put the third die under the tray
	var roll := HBoxContainer.new()
	roll.alignment = BoxContainer.ALIGNMENT_CENTER
	roll.add_theme_constant_override("separation", rival_px(RIVAL_GAP))
	roll.set_anchors_preset(Control.PRESET_FULL_RECT)
	roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(roll)
	var faces: Array = [] if i == focus else p.last_roll
	# a borrowed die is ringed only on a roll made with it; until then it waits in a dashed slot after the roll (Ben,
	# Stage 7e B2: audit 2.3, Wrath's old roll showed its own last die ringed as borrowed)
	var rolled_in := 0
	var waiting := 0
	if i != focus:
		for l in s.loans:
			if l.taker == i:
				if l.get("rolled", false):
					rolled_in += 1
				else:
					waiting += 1
	# 0.38.0e item 9 (Ben's cards "Last roll + dashed slot (Recommended)" and, at 4 players, "Whole last roll, no slot
	# (Recommended)"): until a lent die is rolled with, the taker's row shows its last roll. At 4 players the row is that
	# roll alone, by the usual rule (no slot; the loan shows on the lender's "Lent to P3"); at 2 and 3 players the dashed
	# slot follows the roll only where the roll and the slot all fit the tray in pixels, else the 4-player form.
	if waiting > 0 and (s.seats.size() >= 4 or not _row_fits_px(faces.size() + waiting, c.dice.size.x)):
		waiting = 0
	# Stage 11g (Ben's cards after 11f, "A (Rec.)" and "2 dice + '+N' (Rec.)"): one row at RIVAL_D; a seat with more dice
	# than fit shows the ones that fit less one, then "+N" for the rest (_more_tag); the seat's card shows them all
	# Stage 11h (Ben's card after 11g, "Show them first (Rec.)"): in a crowded row a borrowed die (ringed, the roll's last
	# rolled_in) and a lent die waiting in its slot always take visible places; the places left go to the plain dice, in
	# the roll's order, and "+N" counts the plain dice not shown. A borrowed or waiting die past every place (more of
	# them than the row's places, which no legal match reaches) is counted in "+N" too, and logged.
	var n_all: int = faces.size() + waiting
	var shown: int = rival_places(n_all, c.dice.size.x)
	var plain: int = faces.size() - rolled_in
	var special: int = rolled_in + waiting
	var special_shown: int = mini(special, shown)
	if special_shown < special:
		push_error("seat %d: %d borrowed or waiting dice and only %d places in its row" % [i, special, shown])
	var plain_shown: int = shown - special_shown
	var borrowed_shown: int = mini(rolled_in, special_shown)
	for j in plain_shown:
		var pd := _rival_die(i, faces, j, rolled_in, RIVAL_D, rival_px(RIVAL_D))
		pd.set_meta("fi", j)
		roll.add_child(pd)
	for b in borrowed_shown:
		var j: int = plain + b
		var bd := _rival_die(i, faces, j, rolled_in, RIVAL_D, rival_px(RIVAL_D))
		bd.set_meta("fi", j)
		roll.add_child(bd)
	for k in special_shown - borrowed_shown:
		var wd := _die(-1, rival_px(RIVAL_D), "")
		wd.set_meta("waiting", true)
		roll.add_child(wd)
	if shown < n_all:
		roll.add_child(_more_tag(n_all))
	var row_px: float = roll.get_combined_minimum_size().x
	if row_px > c.dice.size.x * pt_k + 0.01:
		push_error("seat %d: its row of dice is %.1f px in a %.1f px tray" % [i, row_px, c.dice.size.x * pt_k])
	# the strip: Spark, a preview, a reason, a result or the seat's status; never on the art
	var strip := _strip(i, info, focus)
	var grow: float = float(strip.get_meta("grow_pt", 0.0))   # 0.38.0e item 7: a tag widened to keep its words on one line
	_put(col, strip, Rect2(c.strip.position - o - Vector2(grow, 0), c.strip.size + Vector2(2.0 * grow, 0)))
	if strip.has_meta("ribbon"):
		var rw: String = str(strip.get_meta("ribbon"))
		var rr := _ribbon_rect(i, rw)
		_put(col, _ribbon(i, rw), Rect2(rr.position - o, rr.size))
	var pts: Label = plate.get_meta("points")
	var dict := {"tile": col, "node": col, "sin": win, "points": pts, "roll": roll, "tag": strip.get_meta("label") if strip.has_meta("label") else null,
		"spark": btn.get("spark_out") if btn.has("spark_out") and strip.is_ancestor_of(btn.spark_out) else null, "window": win, "plate": plate, "strip": strip,
		"seat_panel": sp}   # 0.38.0d part 7: the plate's drawn pewter rim (the hit's pop stays above it)
	panels[i] = dict
	if i == focus:
		own_win = win
	# counted and popped once the page is in the tree (a node not yet on screen does not animate)
	later.append(_show_points.bind(i, _shown_pts(i)))
	if i != focus:
		later.append(_pop_dice.bind(i, faces, roll))
	return col


## Stage 12g: the active seat's ribbon, "Your turn" in Garamond 16 in its seat color on the kit's wood in a thin rim of
## that color, one line, centered RIBBON_GAP under the seat's panel (Ben's card after 12e: 76 pt wide in the 84 pt column
## at 4 players). Page points.
const RIBBON_H := 26.0
const RIBBON_PAD := 8.0
const RIBBON_GAP := 4.0
func _ribbon_rect(i: int, words: String) -> Rect2:
	var c: Dictionary = lay.cols[i]
	var w: float = garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x / pt_k + 2.0 * RIBBON_PAD
	if w > c.column.size.x:
		push_error("seat %d: the ribbon “%s” is %.1f wide in a %.1f column" % [i, words, w, c.column.size.x])
	return Rect2(c.panel_active.get_center().x - w / 2.0, c.panel_active.end.y + RIBBON_GAP, w, RIBBON_H)


func _ribbon(i: int, words: String) -> Control:
	var rb := PanelContainer.new()
	rb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(rb, "inset_wood", Vector2.ZERO, SEAT_COLORS[i], pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	var l := _garamond_label(words, 16, SEAT_COLORS[i])
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rb.add_child(l)
	rb.set_meta("ribbon", words)
	rb.set_meta("label", l)
	return rb


## The active seat's glow round its panel (Stage 12g; the 12e mockup's): a soft shadow in the seat's color, no fill.
## Stage 13e: the chosen people count on setup wears it too (_chosen_glow), with its pill's round ends (radius, points).
class _SeatGlow extends Control:
	var col := Color.WHITE
	var k := 3.0
	var alpha := 0.55
	var reach := 9.0    # the shadow's reach, points
	var radius := 8.0   # its corners, points
	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		# a chosen control that is off (Reduce motion while the phone says on) dims its glow as its piece is dimmed
		var a: float = alpha * (Kit.OFF if get_parent() is BaseButton and get_parent().disabled else 1.0)
		sb.shadow_color = Color(col, a)
		sb.shadow_size = int(reach * k)
		sb.set_corner_radius_all(int(radius * k))
		draw_style_box(sb, Rect2(Vector2.ZERO, size))


## Stage 13e session 2: every "chosen" button wears it (_pb_button: the people count, the Settings sheet's Reduce motion
## On, Test notes' Performance readout On), so chosen looks alike everywhere.
## Stage 13e (Ben's card after 13d2, "Make it clearer (Recommended)"): the chosen people count is lit as the active
## seat's plate is: its face lit (the "chosen" kind, Kit.LIT) and a glow round it, here in bone (a count has no seat
## color), drawn behind the button (show_behind_parent) so the words and the rim stay on top. Its reach is held under
## half the counts' gap (SETUP_COUNT_GAP 12), so it never reaches the next count's rim.
const CHOSEN_GLOW_REACH := 5.0
const CHOSEN_GLOW_ALPHA := 0.5
func _chosen_glow(b: Button) -> void:
	var g := _SeatGlow.new()
	g.col = BONE
	g.k = pt_k
	g.alpha = CHOSEN_GLOW_ALPHA
	g.reach = CHOSEN_GLOW_REACH
	g.radius = b.custom_minimum_size.y / pt_k / 2.0
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.show_behind_parent = true
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.set_meta("chosen_glow", true)
	b.add_child(g)


## A hairline between a rival panel's plate and its tray (Stage 12g).
class _SeatRule extends Control:
	var col := Color.WHITE
	func _draw() -> void:
		draw_line(Vector2(0, size.y / 2.0), Vector2(size.x, size.y / 2.0), col, maxf(1.0, size.y))


## How many of a seat's n rival dice its one row of w points shows (Stage 11g; Ben's card after 11f, "2 dice + '+N'
## (Rec.)"): all n where they fit at RIVAL_D, else the number that fit less one, the last place going to the "+N" tag.
## 3 fit at 4 players on the iPhones and the Max (84.3 wide), 4 at 2 and 3 players.
static func rival_shown(n: int, w: float) -> int:
	var fit: int = int(floor((w + RIVAL_GAP) / (RIVAL_D + RIVAL_GAP)))
	return n if n <= fit else maxi(0, fit - 1)


## Die j of seat i's last roll (faces) at dpt points, as its row shows it: the last rolled_in dice ringed as borrowed, a
## held player's low dice carved with the Purgatory edge (Stage 8b). The seat row and the seat's card both use it.
func _rival_die(i: int, faces: Array, j: int, rolled_in: int, dpt: float, dpx := -1) -> Control:
	var dd := _die(faces[j], dpx if dpx > 0 else px(dpt))
	if j >= faces.size() - rolled_in:
		_ring(dd, BORROWED, maxi(1, px(1.5)))
	elif _shown_purg(i) and int(faces[j]) <= int(s.cfg.low_max) and int(faces[j]) > 0:
		_carve(dd, 1.0)   # Stage 8b: a held player's low dice are his carved dice in their row too
		_ring(dd, PURG_EDGE, maxi(1, px(1.5)))
	return dd


## A length in the seat row's dice (Stage 13c), floored to pixels, so a row rival_shown fits in points fits in pixels.
func rival_px(n: float) -> int:
	return int(floor(n * pt_k + 0.001))


## Do n rival dice fit a seat row of w points as the row lays them out (rival_px dice and gaps, in pixels)? 0.38.0e item 9.
func _row_fits_px(n: int, w: float) -> bool:
	return n * rival_px(RIVAL_D) + maxi(0, n - 1) * rival_px(RIVAL_GAP) <= w * pt_k + 0.01


## 0.38.0c (audit row 22: "+3" after two dice read as 3 points): the tag that ends a crowded seat row says how many dice
## the seat holds ("5 dice"), Garamond 16 in bone on wood in a thin muted rim (a seat tag, as the status strip's), as
## tall as a die; it replaces Stage 11g's "+N" (Ben's card after 11f, "2 dice + '+N' (Rec.)"): the row shows the dice
## that fit beside it (rival_places), the seat's card shows them all. meta "more": the seat's whole count.
const MORE_PAD := TAG_RIM_PT + TAG_ROOM_PT + 0.2   # points: the words to the tag's edge, each side (0.38.0e item 7: the rim and 4 pt clear)


func _more_words(n: int) -> String:
	return "%d dice" % n


## The more tag's width, points (its words at Garamond 16 and MORE_PAD each side).
func _more_w(n: int) -> float:
	return ceilf(garamond.get_string_size(_more_words(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x) / pt_k + 2.0 * MORE_PAD


## How many of a seat's n dice its row of w points shows: all where they fit at RIVAL_D, else as many as fit beside the
## "N dice" tag (_more_tag), in pixels as the row lays them out.
func rival_places(n: int, w: float) -> int:
	if n <= int(floor((w + RIVAL_GAP) / (RIVAL_D + RIVAL_GAP))):
		return n
	var left: float = w - _more_w(n)
	return maxi(0, int(floor((left) / (RIVAL_D + RIVAL_GAP))))


## 0.38.0e item 7 (Ben's card "4 pt room + plain tag (Recommended)"): the plain status tag (the "Your turn" piece: wood
## in a rim of its words' color, bone here), MORE_H tall so the words' ink keeps 4 pt from the rim; it stands in a
## place as tall as a die (the row keeps its height) and reaches (MORE_H - RIVAL_D) / 2 over and under it.
const MORE_H := 27.0


func _more_tag(n: int) -> Control:
	var place := Control.new()
	place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.custom_minimum_size = Vector2(_more_w(n) * pt_k, rival_px(RIVAL_D))
	place.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(box, "inset_wood", Vector2.ZERO, BONE, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	box.set_meta("tag", true)
	box.set_meta("more", n)
	var l := _garamond_label(_more_words(n), 16, BONE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(l)
	box.set_meta("label", l)
	place.add_child(box)
	var hpx: float = round(MORE_H * pt_k)
	box.position = Vector2(0, (rival_px(RIVAL_D) - hpx) / 2.0)
	box.size = Vector2(_more_w(n) * pt_k, hpx)
	place.set_meta("more", n)   # the row's child the tests and the flights find (its box keeps meta "more" for rule 165)
	place.set_meta("label", l)
	return place


## The Sin window (v2): the art masked to its arch, no square frame; the state is drawn as an arch outline.
## States: normal, active (its seat colour), active_purgatory, purgatory, target, choose, dimmed, hit.
func _arch_window(i: int, sz: Vector2, state: String) -> Button:
	var sn: String = s.seats[i].sin
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not Sins.INFO.has(sn)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	var held_a := _held_alpha(i)
	if real_art and sn != "":
		art.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sn)
		# Stage 9 (D, living portraits at the table): the window of the seat whose turn it is moves as on the Sin pick
		# (ui/sin_live.gd: its frames, Wrath's puppet), with the Sin pick's tiers and holds; held (still, headless, Reduce
		# Motion) it shows its still, as every other seat does (hold_tex). Not while the Master holds the seat: a held
		# window is his (opaque once his look is in); on the fall itself it keeps moving under his look as it fades in.
		if i == s.turn and view == "turn" and held_a < 1.0:
			art.hold_tex = true
			art.live_sin = sn
			art.live_hold = not animate or reduce_motion
			art.live = true
			table_live = sn
			table_live_win = weakref(art)
	else:
		art.fill = Color("2b2230")
		var nl := _cinzel_label(sin_name(i).to_upper() if sn != "" else "", 13, MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(nl)
	b.add_child(art)
	var edge := _Arch.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge.outline_only = true
	b.set_meta("edge", edge)   # the "tap this next" cue pulses it (_cue_update)
	match state:
		"active":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
			edge.glow = true
		"active_purgatory":
			edge.edge = DANGER
			edge.width = px(3)
			edge.glow = true
		"purgatory":
			edge.edge = DANGER
			edge.width = px(1.5)
		"target":
			edge.edge = TARGETABLE
			edge.width = px(3)
		"choose":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
		"hit":
			edge.edge = DANGER
			edge.width = px(2)
	var held: _Held = null
	if held_a >= 0.0:
		held = _Held.new()
		if real_art and sn != "":
			held.tex = PerfReadout.load_timed(purgatory_path(sn))
			if held.tex == null:
				push_error("the Purgatory window %s did not load: the seat shows a dark arch" % purgatory_path(sn))
		held.set_anchors_preset(Control.PRESET_FULL_RECT)
		held.mouse_filter = Control.MOUSE_FILTER_IGNORE
		held.modulate.a = held_a
		b.add_child(held)
		b.set_meta("held", held)
	b.add_child(edge)
	if state == "dimmed":
		art.modulate = Color(1, 1, 1, 0.4)
	# 0.38.0c fix round: no 0.55 darkening in Purgatory; the Purgatory window (held) is the look
	# not a target while one is armed (Stage 10b4); since Stage 10c (Ben's card "Dim targets only (Rec.)") the window of the
	# player using the ability stays lit (act.by: the player whose turn it is, or Wrath for a Spark on another's turn)
	if dim_untargeted and pt_on and i != int(act.get("by", s.turn)) and ["normal", "active", "purgatory", "active_purgatory", "hit"].has(state):
		art.modulate *= Color(ARMED_DIM, ARMED_DIM, ARMED_DIM)
		b.set_meta("armed_dim", true)
	if held != null:
		# the Purgatory window takes the window's dims (dimmed, not a target while one is armed); its own opacity is the
		# fade's. Fully up, it is the one picture drawn in the window (the plain one under it is hidden), except on the
		# escape roll, where it fades off the plain window.
		held.self_modulate = art.modulate
		var releasing: bool = i == s.turn and animate and view == "turn" and _master_kind(i) == "free"
		art.visible = held_a < 1.0 or releasing
		if not art.visible and table_live_win != null and table_live_win.get_ref() == art:
			push_error("a held window's art was set to move (table_live) and is hidden")
	b.pressed.connect(_on_window.bind(i))
	b.set_meta("key", "sin%d" % i)
	b.set_meta("button", b)
	b.set_meta("sin", sn)
	b.set_meta("state", state)
	b.set_meta("arch", true)
	btn["sin%d" % i] = b
	return b


## The window art in its arch (the art's corners are already clear), or a flat arch; or only the arch's outline.
## The "tap this next" cue on a rounded box (a token, the bottom button): an outline whose glow grows and shrinks.
class _Ring extends Control:
	var col := Color.WHITE
	var radius := 10
	var k := 1.0
	var pulse := 0.0:
		set(v):
			pulse = v
			queue_redraw()
	var rest := 0.0:    # the still form (Reduce Motion): a fixed 2 pt outline
		set(v):
			rest = v
			queue_redraw()
	func _draw() -> void:
		var a: float = maxf(pulse, rest)
		if a <= 0.0:
			return
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.border_color = Color(col, maxf(0.9 * pulse, rest))
		sb.set_border_width_all(maxi(1, int(round(2.0 * k))))
		sb.set_corner_radius_all(mini(radius, int(size.y / 2.0)))   # a kit piece asks for more than it has: a pill's round ends
		sb.shadow_color = Color(col, 0.5 * pulse)
		sb.shadow_size = int(round(10.0 * k * pulse))
		draw_style_box(sb, Rect2(Vector2.ZERO, size))


class _Arch extends Control:
	var tex: Texture2D
	var fill := Color(0, 0, 0, 0)
	var edge := Color(0, 0, 0, 0)
	var width := 0.0
	var glow := false
	var outline_only := false
	var pulse := 0.0:   # the "tap this next" cue: 0 to 1, a glow that grows out of the edge
		set(v):
			pulse = v
			queue_redraw()
	var rest := 0.0:    # its still form (Reduce Motion): a thicker edge with a fixed glow
		set(v):
			rest = v
			queue_redraw()
	func arch(inset: float) -> PackedVector2Array:
		var r: float = size.x / 2.0 - inset
		var c := Vector2(size.x / 2.0, size.x / 2.0)
		var pts := PackedVector2Array()
		pts.append(Vector2(inset, size.y - inset))
		for k in 33:
			var a: float = PI + PI * k / 32.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		pts.append(Vector2(size.x - inset, size.y - inset))
		return pts
	## A Sin's living portrait (ui/sin_live.gd), on the Sin pick only: live_sin's frames drawn in place of tex, moving
	## while it is the Sin in view (SinLive.focused) unless live_hold (still, headless, Reduce Motion), else its idle
	## frame 0. Its still (tex) if the Sin's frames are missing. The frame due now alone (Stage 11a: no blend). A puppet Sin (Wrath, Stage 2) draws its puppet node (ui/sin_puppet.gd) while it moves, behind this
	## window's own drawing (the edge); else its still. The node is made when its layers are in and freed when it stops.
	var live_sin := ""
	var live := false:
		set(v):
			live = v
			set_process(v)
	var live_hold := true
	var hold_tex := false   # the table (Stage 9): held, it draws its still (tex), not the frames' rest frame
	var puppet: Node2D
	## Stage 10a (Ben, after 0.34.0: "portraits have a bit of fuzz when they animate"): a window is drawn smaller than its
	## art (at 4 players on an iPhone about 255 px from a 640 x 820 frame), and without mipmaps each new frame aliased in
	## its own way, so the picture crawled as it moved. The frames and the stills are imported with mipmaps and drawn with
	## them; the puppet's layers (children, filter inherited) and the blend shader's next frame (filter_linear_mipmap)
	## too. tests/table_stage9_11_test.gd's test_stage10a fails if a frame, a still or this filter loses them.
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _process(d: float) -> void:
		var moving: bool = live and not live_hold and SinLive.focused == live_sin and is_visible_in_tree()
		if moving:
			SinLive.advance(d)
			queue_redraw()
		_sync_puppet(moving)
	func _sync_puppet(moving: bool) -> void:
		var lp = SinLive.of(live_sin) if live and live_sin != "" else null
		var show: bool = moving and lp != null and lp.puppet and not lp.broken and lp.ready()
		if show and puppet == null:
			puppet = lp.make_puppet()
			if puppet != null:
				puppet.show_behind_parent = true
				add_child(puppet)
			queue_redraw()
		elif not show and puppet != null:
			puppet.queue_free()
			puppet = null
			queue_redraw()
		if puppet != null:
			puppet.scale = size / Vector2(lp.spec.size[0], lp.spec.size[1])
			puppet.pose(lp.puppet_t())
	func _draw() -> void:
		if not outline_only:
			var lp = SinLive.of(live_sin) if live and live_sin != "" else null
			if lp != null and not lp.broken and lp.puppet and puppet != null:
				pass   # the puppet node draws the picture
			elif lp != null and not lp.broken and not (hold_tex and live_hold and tex != null):
				var f: Array = lp.now() if not live_hold and SinLive.focused == live_sin else lp.still()
				draw_texture_rect(f[0], Rect2(Vector2.ZERO, size), false)
			elif tex != null:
				draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			elif fill.a > 0.0:
				draw_colored_polygon(arch(0.0), fill)
		if width > 0.0 and edge.a > 0.0:
			var p := arch(width / 2.0)
			p.append(p[0])
			if glow:
				var g := arch(-width * 0.5)
				g.append(g[0])
				draw_polyline(g, Color(edge, 0.3), width * 1.6, true)
			draw_polyline(p, edge, width, true)
			if pulse > 0.0:
				var q := arch(-width * (0.5 + 2.0 * pulse))
				q.append(q[0])
				draw_polyline(q, Color(edge, 0.55 * pulse), width * (1.0 + 3.0 * pulse), true)
			if rest > 0.0:
				var q2 := arch(-width * 0.5)
				q2.append(q2[0])
				draw_polyline(q2, Color(edge, 0.45), width * 2.4, true)
				draw_polyline(p, edge, width * 1.4, true)


## The "tap this next" cue (Ben, 2026-11-29): one cue everywhere, the edge pulse. On the turn screen, after every redraw,
## _cue_targets names what to tap next: the target windows of an armed ability (c), the usable tokens (a), or the bottom
## button when it confirms (Feast, Superiority, a Grasp copy; Roll with Hubris or Glance) or is the only thing left (b).
## A new moment pulses them (CUE cycles of cue_cycle s); any tap stops it (the page is rebuilt and the moment, unchanged,
## does not pulse again); with nothing tapped for cue_idle s it pulses again, at most CUE_IDLE_MAX times a moment. With
## Reduce Motion on, nothing moves: the targets keep their still form (a thicker edge) while the moment lasts.
var cue_cycle := 0.9
var cue_cycles := 3
var cue_idle := 4.0
const CUE_IDLE_MAX := 3
var cue_key := ""          # the moment the cue is for ("" for none)
var cue_left := 0          # idle repeats left in this moment
var cue_runs := 0          # pulses run in this moment (the tests read it)
var cue_nodes: Array = []  # what pulses now (a _Ring or a window's _Arch)
var cue_tweens: Array = []
var cue_wait_gen := 0
var reduce_motion := false # the phone's Reduce Motion or the Menu's switch (read at start, on every resume and on a flip)
var reduce_setting := false  # Stage 8b: the Menu's Reduce motion switch (saved in settings_path)
var perf_setting := false    # Stage 10a: the performance readout, switched on the Test notes card (saved in settings_path)
var perf: CanvasLayer        # the readout (PerfReadout), off unless perf_setting
static var settings_path := "user://settings.cfg"   # the tests point it elsewhere


func _read_reduce_motion() -> void:
	if fake_reduce:
		reduce_motion = true
		return
	reduce_motion = reduce_setting or reduce_from(DisplayServer.accessibility_should_reduce_animation())


## The engine's answer about Reduce Motion as on or off. It is an int, not a bool: 1 on, 0 off, -1 unknown (the
## platform does not report it: in Godot 4.7 only macOS, Windows and Android do, so an iPhone always says -1). Only 1 is
## on. Assigned straight to a bool, -1 reads as true, and build 157 (0.32.0) held the whole menu still on an iPhone
## with Reduce Motion off. A setting the platform cannot report is not taken as on.
static func reduce_from(answer: int) -> bool:
	return answer == 1


## What to tap next, as [moment, controls]; ["", []] for nothing; ["hold", []] while a card is up or a roll is landing.
func _cue_targets() -> Array:
	if s == null or view != "turn" or not v2_on or s.phase == Rules.OVER:
		return ["", []]
	if holding or sin_card.visible or seat_card.visible or ledger_card.visible or game_menu.visible or log_card.visible or rules_page.visible or confirm_card.visible or notes_card.visible or settings_card.visible or main_menu.visible:
		return ["hold", []]
	if not act.is_empty():
		if act.by != s.turn:
			return ["", []]
		var wins := []
		for i in s.seats.size():
			# Stage 12f: with a card up its PICKs are what to tap (the windows are under the card's blocker)
			var key := ("pick%d" if card_up else "target%d") % i
			if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled and btn[key].is_inside_tree():
				wins.append(btn[key])
		if not wins.is_empty():
			return ["c:%s:%d" % [act.key, s.turn_count], wins]
		for key in ["confirm", "roll"]:
			if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
				return ["b:%s:%s:%d" % [key, act.key, s.turn_count], [btn[key]]]
		return ["", []]
	var tokens := []
	for key in btn:
		var b = btn[key]
		if is_instance_valid(b) and str(b.get_meta("token", "")) == "on" and not b.disabled:
			tokens.append(b)
	if not tokens.is_empty():
		return ["a:%d:%s" % [s.turn_count, s.phase], tokens]
	for key in ["roll", "settle", "pass"]:
		if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
			return ["b:%s:%d" % [key, s.turn_count], [btn[key]]]
	return ["", []]


## The thing that pulses on a control: a target window's arched edge, else a ring around the box (made once).
func _cue_pulser(c: Control) -> Control:
	if c.has_meta("edge"):
		return c.get_meta("edge")
	if c.has_meta("cue_ring") and is_instance_valid(c.get_meta("cue_ring")):
		return c.get_meta("cue_ring")
	var r := _Ring.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.col = GOLD if c.get_meta("key", "") != "" and ["roll", "settle", "pass", "confirm"].has(str(c.get_meta("key", ""))) else BONE
	r.radius = 100000 if c.has_meta("piece") else px(10)   # around a kit piece: its round ends
	r.k = pt_k if pt_on or v2_on else 1.0
	r.set_meta("cue", true)
	c.add_child(r)
	c.set_meta("cue_ring", r)
	return r


func _cue_update() -> void:
	var t: Array = _cue_targets()
	var key: String = t[0]
	if key == "hold":
		_cue_stop()
		return
	cue_nodes = []
	for c in t[1]:
		cue_nodes.append(_cue_pulser(c))
	if key == "":
		cue_key = ""
		return
	if reduce_motion:
		for n in cue_nodes:
			n.rest = 1.0   # the still form, while the moment lasts
	if key != cue_key:
		cue_key = key
		cue_left = CUE_IDLE_MAX
		cue_runs = 0
		_cue_pulse()
	_cue_wait()


func _cue_pulse() -> void:
	if not animate or reduce_motion:
		return
	cue_runs += 1
	for n in cue_nodes:
		if not is_instance_valid(n):
			continue
		var tw: Tween = n.create_tween()
		for i in cue_cycles:
			tw.tween_property(n, "pulse", 1.0, cue_cycle / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "pulse", 0.0, cue_cycle / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		cue_tweens.append(tw)


func _cue_stop() -> void:
	for tw in cue_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	cue_tweens = []
	for n in cue_nodes:
		if is_instance_valid(n):
			n.pulse = 0.0
	cue_wait_gen += 1


## Nothing tapped for cue_idle seconds after the pulse: it pulses again (at most CUE_IDLE_MAX times a moment).
func _cue_wait() -> void:
	cue_wait_gen += 1
	if not animate or reduce_motion or cue_left <= 0:
		return
	var g := cue_wait_gen
	var key := cue_key
	_after(cue_cycle * cue_cycles + cue_idle, func():
		if g != cue_wait_gen or key != cue_key or cue_left <= 0 or cue_nodes.is_empty():
			return
		cue_left -= 1
		_cue_pulse()
		_cue_wait())


## Any touch stops the pulse at once (a tap that rebuilds the page stops it too, and restarts the idle wait). On the main
## menu any touch also ends the room's entrance at once (Room.touched).
## The skip (Ben, 2026-12-01): a touch while the entrance is shown only skips it. It and the rest of that touch, to its
## release, are marked handled here, before the menu's buttons see them (the engine sends a touch to every _input before
## the GUI, and a handled one goes no further), so the skip never also presses PLAY or a link. On a phone one touch comes
## as a screen touch then an emulated mouse press, and its two releases: the presses are counted and the skip holds until
## each is released. Buttons answer from the next touch on. Losing the app's focus ends it (a release may never come).
func _input(ev: InputEvent) -> void:
	var pointer: bool = ev is InputEventMouseButton or ev is InputEventScreenTouch
	if skip_tap and (pointer or ev is InputEventMouseMotion or ev is InputEventScreenDrag):
		get_viewport().set_input_as_handled()
		if pointer:
			skip_downs += 1 if ev.pressed else -1
			if skip_downs <= 0:
				skip_tap = false   # that touch is over
				skip_downs = 0
		return
	if not (pointer and ev.pressed):
		return
	if tip_strip != null:
		_tip_close()   # Stage 10e: the next tap anywhere closes a tip; the tap itself goes on to what it was on
	if not cue_tweens.is_empty():
		_cue_stop()
	var landed: bool = pops_land()   # 0.38.0d: a tap lands every pop playing, and still goes on to what it touched
	if master_skip():   # Stage 10b4: after his first fall in a match, a tap sends the Master back early
		return          # ... and the touch still does what it touched (his own skip, as before Stage 12c)
	# Stage 12c: a tap skips every moment playing on the turn page; that tap does nothing else (as the reveal's skip)
	if view == "turn" and not cards_up() and (main_menu == null or not main_menu.visible) and skip_moments():
		if landed:
			return   # the pops' own moments (a seat's matching pop) land with them; nothing waits on a pop, so the tap goes on
		skips += 1
		skip_tap = true
		skip_downs = 1
		get_viewport().set_input_as_handled()
		return
	if room != null and main_menu != null and main_menu.visible:
		var skipping: bool = room.entering()
		room.touched()
		if skipping:
			skip_tap = true
			skip_downs = 1
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		skip_tap = false   # a skip's release may never come: the next touch is a touch
		skip_downs = 0
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()   # the app goes to the background, or is closed (Ben's card, 2026-12-08); iOS may kill it there unasked
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_read_reduce_motion()
		if s != null and is_inside_tree():
			_refresh()


var page_gen := 0         # counts turn-screen builds: a reveal timer from an older build does nothing
var reveal_clock: Tween   # runs from a new roll until its last die lands (_after): the rest of the wait, if built again
var reveal_total := 0.0   # that wait
var reveal_turn := -1     # the turn (s.turn_count) that roll belongs to
var holding := false      # a new roll is still landing: plates, crown and FINAL ROUND show what they did before it
var roll_purg := false    # the turn player was in Purgatory before their roll
var locked: Array = []    # the buttons switched off until the roll has landed
var reveal_block: Control # lies over the table and the controls until then
var final_shown := ""     # the FINAL ROUND banner's words as last shown ("" for none)
var feast_index := -1    # the die Feast gave up (its place in the row), for its burn and the gap that closes after it
var reveal_at := 0.0      # seconds until the last die of a new roll has landed
var score_label: Label    # the table's big number
var last_move_to := Rect2()  # where the last die to move was sent (the tests read it)
var later: Array = []     # the counts and pops to start once the turn screen is in the tree
var plate_long := false   # this row's plates say PLAYER n (every one fits), else Pn: one form for the whole row


## Do all the plates have room for PLAYER n beside the score (and the leader's crown)?
func _plates_fit() -> bool:
	var fs13 := fpx(13)
	for i in s.seats.size():
		var need: float = cinzel_bold.get_string_size(seat_name(i).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs13).x + cinzel_bold.get_string_size(str(s.seats[i].points), HORIZONTAL_ALIGNMENT_LEFT, -1, fs13).x + px(3) + 2.0 * px(PLATE_RIM) + px(4) + px(14)
		if need > lay.cols[i].plate.size.x * pt_k:
			return false
	return true


## Plate (v2): the name and the score, 13. The leader's: the kit's wood in a rim of the leader's silver, a small crown and
## silver words; in Purgatory, the kit's red wood.
const PLATE_RIM := 6.0   # the leader's plate: its words start this far in, points (on the wood, inside the rim)
func _plate_v2(i: int) -> Control:
	var p = s.seats[i]
	var leader := _leader(true) == i
	var purg: bool = _shown_purg(i)
	# 0.38.0d (D27): the leader's silver rim sat inside the active seat's turn rim (two frames) and took its seat color
	# from the name; on the active seat the leader keeps the crown alone, in the seat's one rim
	var rimmed: bool = leader and i != active_seat
	var pc := PanelContainer.new()
	# 0.38.0b: the seat's tag always shows whole. Where the plate is short (the leader's crown beside a four-digit score:
	# 3 to 4 pt on the four phones, 7.6 on the SE), its spacing closes first, never its letters: the name's gap to the
	# score, the crown's gap to the name, then the words' inset from the rim, each only as far as needed (_plate_spacing)
	var wide: bool = plate_long
	var tag_words: String = seat_name(i).to_upper() if wide else seat_tag(i)
	var sp: Array = _plate_spacing(i, leader, tag_words)   # [name to score, crown to name, inset], pixels
	var side: float = sp[2]
	pc.set_meta("plate_step", 0 if sp[0] == px(PLATE_WIDE[0]) else (2 if sp == [px(PLATE_TIGHT[0]), px(PLATE_TIGHT[1]), px(PLATE_TIGHT[2])] else 1))   # 0 widest, 1 between, 2 tightest (tests' messages)
	if rimmed:
		Kit.panel(pc, "inset_wood", Vector2(side, 0), LEADER, 1.0, Color.WHITE, Kit.SLIM_PLATE * pt_k)   # the kit: wood in a thin rim of the leader's silver
	elif purg:
		pc.add_theme_stylebox_override("panel", Kit.fill("inset_danger", Color.WHITE, Vector2(side, 0)))   # the kit: red wood
		pc.set_meta("piece", "inset_danger")
	else:
		# a plain plate is words only: no box. Stage 7e A4 tried the quietest piece (inset_wood, no rim) here and stopped:
		# it takes the 4-player table over the 26-box limit (Purgatory 27, Spark armed out of turn 27, nine dice 29)
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, Vector2(side, 0)))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Stage 11d2 (Ben's card "Plates: each name and score centered under its window, 8 pt apart"): the name (with the
	# leader's crown 3 before it) and the score are one group, centered under the window, PLATE_GAP apart
	var nr := HBoxContainer.new()
	nr.add_theme_constant_override("separation", sp[0])
	nr.alignment = BoxContainer.ALIGNMENT_CENTER
	nr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(nr)
	var who := HBoxContainer.new()
	who.add_theme_constant_override("separation", sp[1])
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nr.add_child(who)
	if leader:
		var cr := _Crown.new()
		cr.color = LEADER
		cr.custom_minimum_size = Vector2(px(11), px(8))
		cr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		who.add_child(cr)
	var nm := _cinzel_label(tag_words, 13, LEADER if rimmed else (Kit.SEATS_ON_RED[i] if purg else SEAT_COLORS[i]), true)   # 0.38.0e item 11: the seat's color on red
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.clip_text = true
	# what the plate leaves the name: its width less the margins, the gap, the score and the crown. A tag that does not
	# fit there even at 13 and the closest step shows as many of its letters as fit (2, then 1), so it is never cut
	# (Ben, 2026-11-29); since 0.38.0b no phone reaches that with a seat number (P2), and it logs an error if one does
	var room_px: float = _plate_room(i, leader, sp)
	if not _fit_name(nm, 13, room_px) and not wide:
		var tg := seat_tag(i)
		for n in [2, 1]:
			nm.text = tg.left(n)
			if _fit_name(nm, 13, room_px):
				break
		if tg == "P%d" % (i + 1):   # the seat number: whole on every phone since 0.38.0b (a three-letter name may still shorten on the SE)
			push_error("the plate of seat %d: ‘%s’ does not fit beside %s (%.0f of %.0f px); shown as ‘%s’" % [i + 1, tg, str(_shown_pts(i)), _cinzel_w(tg, 13), room_px, nm.text])
	nm.custom_minimum_size.x = minf(ceilf(_cinzel_w(nm.text, 13)) + 1.0, room_px)   # its own width (centered with the score), at most the room
	who.add_child(nm)
	var pts := _cinzel_label(str(_shown_pts(i)), 13, LEADER if rimmed else BONE, true)
	pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nr.add_child(pts)
	pc.set_meta("points", pts)
	pc.set_meta("leader", leader)
	return pc


const PLATE_GAP := 8.0   # Stage 11d2: a plate's name and score, centered under the window, this far apart (points)
## A plate's spacing in points, [name to score, crown to name, words' inset from the rim]: the widest (a plain plate's
## inset is at most 5) and the tightest. The tightest leaves 2 pt between the leader's 2 pt rim and its words (0.38.0b).
const PLATE_WIDE := [PLATE_GAP, 3.0, PLATE_RIM]
const PLATE_TIGHT := [4.0, 2.0, 4.0]


## 0.38.0e fix round step 7 (Ben's cards "Gaps use all room (Rec.)" and "Build it, rewrite rule (Recommended)"; until
## then a plate jumped whole steps, 8 then 5 then 4 pt, and a leader's "P2 1040" kept about 8 px unused): a plate's
## spacing in pixels, [name to score, crown to name, inset]. The widest where its tag fits whole; else each closes only by
## the pixels still short, name to score first, then the crown's gap (the leader's), then the inset (2 px a pixel of
## inset), never under PLATE_TIGHT. Guard: fix038f_test test_crown_plate_gaps; a tag still short at the tightest is
## shortened and logged by _plate_v2.
func _plate_spacing(i: int, leader: bool, words: String) -> Array:
	var sp: Array = [px(PLATE_WIDE[0]), px(PLATE_WIDE[1]), px(float(PLATE_WIDE[2]) if leader else minf(5.0, PLATE_WIDE[2]))]
	var lo: Array = [px(PLATE_TIGHT[0]), px(PLATE_TIGHT[1]), px(PLATE_TIGHT[2])]
	var short: int = int(ceil(_cinzel_w(words, 13) - _plate_room(i, leader, sp)))
	for k in [0, 1, 2]:
		if short <= 0:
			break
		if k == 1 and not leader:
			continue   # a plain plate has no crown
		var per: int = 2 if k == 2 else 1   # an inset pixel is taken on both sides
		var take: int = mini(int(ceil(float(short) / per)), sp[k] - lo[k])
		if take > 0:
			sp[k] -= take
			short -= take * per
	return sp


## The pixels a plate's name has at spacing sp (pixels, as _plate_spacing gives): the plate less its insets, the gap, the
## score and the crown.
func _plate_room(i: int, leader: bool, sp: Array) -> float:
	return lay.cols[i].plate.size.x * pt_k - 2.0 * sp[2] - sp[0] - _cinzel_w(str(_shown_pts(i)), 13) - (px(11) + sp[1] if leader else 0) - 2.0


## The strip under a window (v2): one thing at a time, in this order. Spark of Rage on another's turn (a button);
## what firing would do, framed in the targetable colour; why it cannot be picked; Choosing; what the last
## ability did to this seat; else the seat's status.
const STRIP_RIM := 4.0   # a framed strip: its words start this far in, points (on the wood, inside the thin rim)
## 0.38.0e item 7 (Ben's card "4 pt room + plain tag (Recommended)"): every status tag keeps TAG_ROOM_PT between its
## words' ink and its drawn rim's inner edge. TAG_RIM_PT is that rim at Kit.SLIM_STRIP: rim_tint.png's opaque band (36
## texture pixels) x 0.09, 3.24 pt; measured on the drawn pixels of c10's '5 dice' tag (lit to 3.0 pt, its lip's last
## pixel 3.3 pt; kit.gd's comment said 2.5 pt until 0.38.0e). A new rim picture means measuring again (tests/screen_standards_test.gd
## rule 165 guards it on the four phones).
const TAG_RIM_PT := 3.3
const TAG_ROOM_PT := 4.0
## 0.38.0e item 7: the least gap between two seats' tags when one or both have grown into the gap between their columns,
## points. Posture B (starting value): it matches TAG_ROOM_PT, so a grown tag sits as far from its neighbor as its words
## sit from its own rim. Test: fix038e_test test_tag_grow ("You choose" grown on the 15 Pro Max, within its column and
## the reach this leaves, on the four phones). If two tags read as one, raise it.
const TAG_APART_PT := 4.0


## How far a seat's strip may widen on each side, points: its column's spare width, then half the gap to the next
## column less half of TAG_APART_PT (every seat's tag may grow, so each takes half the gap).
func _strip_grow_room(i: int) -> float:
	var c: Dictionary = lay.cols[i]
	var spare: float = (c.column.size.x - c.strip.size.x) / 2.0
	if lay.cols.size() < 2:
		return spare
	var gap: float = lay.cols[1].column.position.x - lay.cols[0].column.end.x
	return spare + maxf(0.0, (gap - TAG_APART_PT) / 2.0)


## The ink of one line of text above and below its baseline, pixels (x up, y down), from its glyphs' own drawn boxes
## (the text server's glyph size and offset at this size; not the font's ascent, which is the same for "In" and "Pg").
func _ink_v(t: String, f: Font, fs: int) -> Vector2:
	var ts := TextServerManager.get_primary_interface()
	var tl := TextLine.new()
	tl.add_string(t, f, fs)
	var ink := Vector2.ZERO
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var gs: Vector2 = ts.font_get_glyph_size(g.font_rid, Vector2i(fs, 0), g.index)
		var go: Vector2 = ts.font_get_glyph_offset(g.font_rid, Vector2i(fs, 0), g.index)
		if gs.y > 0.0:
			ink.x = maxf(ink.x, -go.y)
			ink.y = maxf(ink.y, go.y + gs.y)
	return ink


## 0.38.0e items 2, 3 and 7: a tag's words (one line, or two hand-broken lines) set in a tag hpt points tall, its ink
## centered in it; two lines are pulled together only as far as their ink needs to keep TAG_ROOM_PT inside rim_pt
## (never spread). A label centers its line boxes, so a descender on the last line sat the ink low ('In / Purgatory'
## ran 0.6 pt past its rim): the shift is made by moving the font's trims (_tight, base font and its trims in ems) from
## top to bottom, so each line keeps its height. The ink is the glyphs' own (_ink_v).
func _center_tag_ink(l: Label, hpt: float, base: Font, top_em: float, bot_em: float, rim_pt: float) -> void:
	var parts: PackedStringArray = l.text.split("\n")
	if parts.size() > 2:
		return
	var fs: int = l.get_theme_font_size("font_size")
	var trim_t: int = int(round(fs * top_em))
	var trim_b: int = int(round(fs * bot_em))
	var a: Vector2 = _ink_v(parts[0], base, fs)
	var b: Vector2 = _ink_v(parts[-1], base, fs)
	var line_h: float = base.get_ascent(fs) + base.get_descent(fs) - trim_t - trim_b
	var hpx: float = hpt * pt_k
	var avail: float = hpx - 2.0 * (rim_pt + TAG_ROOM_PT) * pt_k
	var two: bool = parts.size() == 2
	var ls: int = mini(0, int(floor(avail - (a.x + line_h + b.y)))) if two else 0
	var ink_h: float = (a.x + line_h + ls + b.y) if two else (a.x + a.y)
	if ink_h > avail + 0.5:
		push_error("the tag ‘%s’: its ink needs %.1f px, %.1f px inside the rim and its room" % [l.text.replace("\n", " / "), ink_h, avail])
	var block: float = (2.0 * line_h + ls) if two else line_h
	var base1: float = (hpx - block) / 2.0 + base.get_ascent(fs) - trim_t   # the first line's baseline from the label's top
	var d: int = int(round((base1 - a.x) - (hpx - ink_h) / 2.0))   # pixels the ink moves up
	if ls != 0:
		l.add_theme_constant_override("line_spacing", ls)
	if d != 0:
		l.add_theme_font_override("font", _tight(base, fs, float(trim_t + d) / fs, float(trim_b - d) / fs))


func _strip(i: int, info: Dictionary, focus: int) -> Control:
	var p = s.seats[i]
	if felt_target:
		info = {}   # Stage 10d: what firing does is on the target card; the strip keeps the seat's status
	var sz: Vector2 = lay.cols[i].strip.size
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := Color(0, 0, 0, 0)
	var words := ""
	var col := BONE
	var other_armed: bool = not act.is_empty() and not (act.key == "spark" and act.by == i)
	var status := false   # 0.38.0b fault 8: the seat's status (Superiority armed, Slowed, 1 die out), framed
	if p.sin == "wrath" and not p.cpu and i != s.turn and not info.get("choose", false) and not other_armed:   # Stage 13b: a CPU Wrath does not Spark out of turn (Stage 13c)
		var why := Rules.block(s, "spark", {"by": i})
		var armed_here: bool = not act.is_empty() and act.key == "spark" and act.by == i
		if why == "" or armed_here:
			box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			Kit.button(b, "pill_pewter", sz.y * pt_k)   # pewter when idle as when armed: gold is only for the one thing to press now
			# Stage 10d (Ben's card "All of it (Rec.)"): the die it would Spark named on the button ("Spark P1's 6"), on two
			# lines where one does not fit; a tap Sparks it at once, with a warm glow round the button
			var named: int = -1 if armed_here else spark_named(i)
			# 0.38.0c (audit row 13): the idle button says whose Spark it is ("P3 Spark"; "Your Spark" for the one person at
			# a CPU table, as tag_to says "you"); it sits under that seat's plate, on another player's turn
			var said := "Cancel" if armed_here else ("Your Spark" if tag_to(i) == "you" else "%s Spark" % seat_tag(i))
			var shown := said if _cinzel_w(said, 13) <= px(sz.x - 16.0) else said.replace(" Spark", "\nSpark")
			if named >= 0:
				# Stage 13d2 (Ben's card after 13d, "Spark the 6 (Recommended)"): "Spark the 6" (or the 5); the Sin's name did
				# not fit at the 13 pt floor ("Gluttony's 6" ran past the pill's rim on both phones). On a CPU's turn the
				# beat's hint names the Sin (beat_hint); the die is the one ringed on the table (spark_ring)
				said = "Spark the %d" % s.seats[named].last_roll[_spark_die(named)]
				shown = said if _cinzel_w(said, 13) <= px(sz.x - 16.0) else said.replace("Spark ", "Spark\n")
			var bl := _cinzel_label(shown, 13, BONE, true)
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			bl.set_anchors_preset(Control.PRESET_FULL_RECT)
			bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(bl)
			if named >= 0:
				var glow := _Ring.new()
				glow.col = SPARK_EMBER
				glow.radius = 100000
				glow.k = pt_k
				glow.pulse = 0.6
				glow.set_anchors_preset(Control.PRESET_FULL_RECT)
				glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				glow.set_meta("spark_button_glow", true)
				b.add_child(glow)
				b.pressed.connect(_on_spark_named.bind(i, named))
			else:
				b.pressed.connect(_on_ability.bind("spark", i))
			b.set_meta("key", "spark_out")
			b.set_meta("words", said)
			btn["spark_out"] = b
			if armed_here and felt_target:
				# Stage 12f: Cancel is on the target card. Stage 12h (chat's call after 12f-1): the strip's Cancel is hidden
				# while that card is up (12f drew it dimmed under the card: two Cancels); the strip is built again when the
				# card closes, and the button is back
				b.disabled = true
				b.visible = false
			elif armed_here:
				btn["back"] = b
			box.add_child(b)
			return box
	if info.has("badge") and str(info.badge) != "":
		words = str(info.badge)
		frame = TARGETABLE
	elif info.has("why"):
		words = str(info.why)
		col = MUTED
	elif info.get("choose", false):
		# Stage 13b: the one human is "you". 0.38.0b fault 12: "P2 is choosing" (87 to 88 pt in Garamond 16) broke into
		# two lines in the 84 pt strip on every phone; "P2 chooses" (67) and "You choose" (69) take one. The choice card's
		# label keeps "Player 2 is choosing" / "You are choosing" (the test notes quote it)
		words = "You choose" if i == lone_human() else "%s chooses" % seat_tag(i)
		col = SEAT_COLORS[i]
		status = true   # 0.38.0e item 13 (Ben's card "Framed tag like 'Your turn' (Recommended)"): the framed status tag
	elif flash.has(i) and (i != focus or hit_by != focus):
		# 0.38.0c (audit row 6): the turn player's own strip shows what another player did to them (a Spark out of turn:
		# "−20 · 6 → 4"), as any other seat's does
		words = str(flash[i])
		col = DANGER if is_loss(words) else BONE
		status = true   # 0.38.0c (audit row 13): a result on a seat ("−50", "Swapped", "Lent to P3") wears the one seat tag
		if i == focus and practice == null and not p.cpu:
			box.set_meta("ribbon", "Your turn")   # 0.38.0d (c42, c44): another's Spark on your turn leaves your ribbon
	else:
		words = _status(i)
		status = words != "" and s.winner != i and not p.purgatory
		if s.winner == i:
			col = GOLD
		elif i == focus:
			var turn_words := "Your turn"
			if practice != null:
				turn_words = practice.turn_words(i)   # Stage 10e: a rival's turn says "Sloth" (Stage 13c: the Sin's name alone)
			elif p.cpu:
				turn_words = cpu_words(i)   # Stage 13b: a CPU's turn has no "Your turn" ribbon; its strip says who plays
			col = SEAT_COLORS[i]
			if turn_words == "Your turn":
				# Stage 12g (Ben's card after 12e, "'Your turn', Garamond 16 (Rec.)"): the words are the ribbon under the
				# seat's panel (_ribbon). 0.38.0c (audit row 19): the ribbon stays when the seat has a status ("Superiority
				# armed" took its place, and the ribbon went); the status keeps its tag in the strip under it
				box.set_meta("ribbon", turn_words)
				if p.purgatory and words == "":
					words = "In Purgatory"   # 0.38.0d (D32, b22, b23): the ribbon says whose turn, the strip why
					col = Kit.DANGER_ON_WOOD
					status = true   # 0.38.0e item 2 (Ben's card "Framed tag in red (Recommended)"): a second tag under the ribbon
			elif words == "":
				words = turn_words
		elif p.purgatory:
			words = "In Purgatory" if words == "" else "In Purgatory · " + words
			col = Kit.DANGER_ON_WOOD
			status = true   # 0.38.0e item 2: red words in a red rim, as the Purgatory plate
	# the kit: what firing would do on wood in a rim of the targetable color; a seat's status (0.38.0b fault 8: "Slowed"
	# and "Superiority armed" floated as plain words under the plate) on the same wood in a rim of its words' color, as
	# the "Your turn" ribbon (since 0.38.0e "In Purgatory" in red and "P2 chooses" in the seat's color too); every other
	# strip is words only
	var room_pt: float = sz.x - 8.0
	if status and words != "" and frame.a == 0:
		frame = DANGER if col == Kit.DANGER_ON_WOOD else col   # 0.38.0e item 2: a red rim, as the Purgatory plate
	if frame.a > 0:
		Kit.panel(box, "inset_wood", Vector2(px(STRIP_RIM), 0), frame, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		room_pt = sz.x - 2.0 * (TAG_RIM_PT + TAG_ROOM_PT)   # 0.38.0e item 7: the words' room inside the rim, 4 pt clear
		# 0.38.0e item 7 ("tags grow wider where needed"): words that miss one line of Garamond 16 by no more than the
		# column's spare width allow take one line, the tag widened evenly into it (the caller places it by meta
		# grow_pt); else they wrap inside the tag as before (item 2: "it wraps to two inside the tag")
		var need: float = garamond.get_string_size(words.left(1).to_upper() + words.substr(1), HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x / pt_k
		var grow: float = (need - room_pt) / 2.0 + 0.1
		if words != "" and not words.contains("\n") and need > room_pt and grow <= _strip_grow_room(i):
			box.set_meta("grow_pt", grow)
			room_pt += 2.0 * grow
		if status:
			box.set_meta("status_box", true)
	else:
		# words only: the whole strip's width, no margin (Stage 7e, audit 3.5: "In Purgatory" broke into two lines)
		box.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 10, Vector2.ZERO))
		room_pt = sz.x
	if words != "":
		words = words.left(1).to_upper() + words.substr(1)
		var plain: bool = (frame == TARGETABLE and act_key() == "bite") or words.begins_with("Lent to ")   # 0.38.0d (B2)
		var l := _fit_label(words, room_pt, col, frame.a > 0, plain, sz.y)
		l.set_meta("badge_text", true)
		box.add_child(l)
		box.set_meta("label", l)
		box.set_meta("badge", words)
		if frame == TARGETABLE:
			box.set_meta("badge_box", true)
	box.set_meta("strip", true)
	return box


## Short words in a strip: Garamond 16 on one line. In a framed strip, words that take two lines are Cinzel Bold 13,
## broken where the two lines come out most even (Stage 7e, audit 3.6: two lines of 16 sat 4 to 5 px from the rim, and
## "Pay 50 or a die" left "die" alone); if no break fits, Garamond 16 on two lines as before. Words that would take three
## lines of 16: Cinzel Bold 13. An unframed strip's short words within a point of its width stay on one line.
func _fit_label(words: String, wpt: float, col: Color, framed := false, plain := false, hpt := 0.0) -> Label:
	var l: Label
	if plain and framed and not words.contains("\n") and _lines_of(words, wpt, 16.0) > 1 and _balanced_g(words, wpt) != words:
		# 0.38.0d (Ben's card, fix round B, "Plain style everywhere"): Bite's preview and the lender's tag keep the plain
		# seat-tag style on two lines, Garamond 16 broken where the lines come out most even ("You +30, / P2 −30" at
		# 4 players, as one line of it reads at 3)
		l = _garamond_label(_balanced_g(words, wpt), 16, col)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # broken by hand, each line measured to fit
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return l
	var one: float = garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
	if _lines_of(words, wpt, 16.0) == 1:
		l = _garamond_label(words, 16, col)
	elif not framed and not words.contains(" · ") and one <= px(wpt + 1.0):
		l = _garamond_label(words, 16, col)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # a few tenths over at most: kept whole, in the gap beside the strip
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return l
	elif framed and not words.contains("\n") and _balanced(words, 13.0, wpt) != words:   # words broken by their maker stay so
		l = _cinzel_label(_balanced(words, 13.0, wpt), 13, col, true)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # broken by hand, each line measured to fit
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return l
	elif _lines_of(words, wpt, 16.0) > 2:
		l = _cinzel_label(words, 13, col, true)
	elif not words.contains("\n") and _balanced_g(words, wpt) != words:
		# two lines of 16 broken where they come out most even, so no word is left alone ("Lent a die / to P3", Stage
		# 10b4: it wrapped as "Lent a die to / P3")
		l = _garamond_label(_balanced_g(words, wpt), 16, col)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # broken by hand, each line measured to fit
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if framed and hpt > 0.0:
			# 0.38.0e items 2 and 7: two lines of 16 inside a 44 pt tag ran into the 4 pt room ('Superiority / armed',
			# c35; 'In / Purgatory', b20 to b23, its descender 0.6 pt past the rim): the lines are pulled together and
			# their ink centered, from the glyphs' own ink (_ink_v)
			_center_tag_ink(l, hpt, garamond, 0.12, 0.08, TAG_RIM_PT)   # _garamond_label's trims
		return l
	else:
		l = _garamond_label(words, 16, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return l


## The words broken into two lines of Cinzel Bold at this size where the longer line is shortest, when both lines fit
## the width (points); else as they are (the label wraps them).
func _balanced(words: String, pts: float, wpt: float) -> String:
	var parts := words.split(" ")
	var best := words
	var best_w := INF
	for k in range(1, parts.size()):
		var a := " ".join(parts.slice(0, k))
		var b := " ".join(parts.slice(k))
		var w: float = maxf(_cinzel_w(a, pts), _cinzel_w(b, pts))
		if w <= px(wpt) and w < best_w:
			best_w = w
			best = a + "\n" + b
	return best


## As _balanced, in EB Garamond 16: the two-line break where the longer line is shortest, when both lines fit the width
## (points), the first line the longer where such a break fits ("Lent a die / to P3", not "Lent a / die to P3"); else
## the words as they are.
func _balanced_g(words: String, wpt: float) -> String:
	var parts := words.split(" ")
	var best := words
	var best_w := INF
	var best_top := false
	for k in range(1, parts.size()):
		var a := " ".join(parts.slice(0, k))
		var b := " ".join(parts.slice(k))
		var wa: float = garamond.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
		var wb: float = garamond.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
		var w: float = maxf(wa, wb)
		var top: bool = wa >= wb
		if w <= px(wpt) and ((top and not best_top) or (top == best_top and w < best_w)):
			best_top = top
			best_w = w
			best = a + "\n" + b
	return best


## Lines these words take at this width (points) in Garamond at this size, wrapped word by word (explicit breaks kept).
func _lines_of(words: String, wpt: float, size_pt: float) -> int:
	var fs := fpx(size_pt)
	var n := 0
	for para in words.split("\n"):
		var line := ""
		n += 1
		for wd in para.split(" "):
			var t: String = wd if line == "" else line + " " + wd
			if garamond.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > px(wpt) and line != "":
				n += 1
				line = wd
			else:
				line = t
	return n


## The table (v2): one surface (TableSurface) with the active player's name and Sin, the score, the line under it, the
## pot, and their dice along the bottom.
func _table_v2(i: int) -> Control:
	var p = s.seats[i]
	var t := Panel.new()
	t.name = "TableSurface"
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_stylebox_override("panel", _box(TABLE_FILL, TABLE_RIM, px(2), 18, Vector2.ZERO))
	t.set_meta("surface", true)
	_felt(t)   # the felt and its wood rim replace the placeholder fill (Stage 6)
	# Stage 10b4 dimmed the felt (and with it the score and the ledger) while an ability with targets was armed; since
	# Stage 10c (Ben's card "Dim targets only (Rec.)") it stays lit
	table_node = t
	master_rise = null
	var mk := _master_kind(i)
	if mk != "":
		master_rise = _master_node(mk)   # put into the score bar once it is made (_put_master)
	# no name line since Stage 11d2 (the lit window and the strip's "Your turn" say whose turn it is)
	# Stage 12g: the score bar (_score_bar): POT, THIS TURN (the turn's total change after the roll, Stage 11a's "The
	# turn's total change (Rec.)"; before it, POINTS and the player's points) and TOTAL with its › (it opens the ledger
	# card). In Purgatory THIS TURN is 0 and the total is red, with no › (nothing changes a player's points after a roll in
	# Purgatory, so there is no ledger); before the roll TOTAL shows a dash.
	# 0.38.0c (audit row 4): one meaning per column. THIS TURN is the turn's change (0 before the roll), TOTAL is the
	# player's banked score at every phase (before the roll too: it was POINTS in the middle and a dash under TOTAL)
	var big := "0"
	var line := str(p.points)
	var rolled := false
	if s.phase == Rules.FATE or s.phase == Rules.SWAP:
		pass
	elif p.purgatory:
		big = "0"
		line = str(p.points)
		rolled = true
	else:
		big = _sgn(p.points - roll_before)
		line = str(p.points)
		rolled = true
	var with_total: bool = rolled and not p.purgatory
	var tappable: bool = with_total and i == s.turn and act.is_empty() and not felt_target
	var score: Label = _score_bar(t, big, line, rolled, p.purgatory, tappable)
	if master_rise != null:
		_put_master(master_rise)
	if with_total and i == s.turn:
		# a change after the roll (Feast, a die bought, an ability's cost or gain) counts from what was shown to the new
		# total change, as it happens (Stage 11a); the roll's own count is _count_score's (the turn's first showing here)
		var now_big: int = p.points - roll_before
		if not pops_now.is_empty():
			# 0.38.0d: the changes pop where they happened and fly in, one after another (_pops_play)
			score.text = _sgn(big_seen)
			_pops_play(score, big_seen)
		elif big_turn == s.turn_count and big_seen != now_big and animate:
			_count_change(score, big_seen, now_big)
		big_turn = s.turn_count
		big_seen = now_big
	if tappable:
		# the tap area: TOTAL's whole section, 44 or more each way (Ben's card in 11d2: "opened by a tap on the number or
		# total (it must look tappable)"; Stage 12g: the total's section with its ›)
		var tb := Button.new()
		tb.focus_mode = Control.FOCUS_NONE
		_flat(tb)
		tb.pressed.connect(_on_ledger_open)
		tb.set_meta("key", "ledger_open")
		tb.set_meta("words", "This turn, line by line")
		btn["ledger_open"] = tb
		var tr: Rect2 = lay.t_total
		_put(t, tb, Rect2(tr.position, Vector2(maxf(44.0, tr.size.x), maxf(44.0, tr.size.y))))
	banner = null
	if p.purgatory and s.phase == Rules.END:
		banner = _cinzel_label("PURGATORY", 40, DANGER, true)
		banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Kit.gilt(banner, true)   # engraved in red
		# placed by its ink from the outlines (Stage 11d3: _purg_cap_ink): its capitals midway between the bar's foot and
		# the dice (Stage 12g: the band)
		var br: Rect2 = lay.t_band
		var cap_ink: Array = _purg_cap_ink()
		br.position.y = (lay.t_mid as Rect2).get_center().y - float(cap_ink[1]) / 2.0 - float(cap_ink[0])
		_put(t, banner, br)
	# Stage 8b (Ben's card "Fade the header while he's up (Rec.)"): the big number and the line under it fade as he rises
	# and come back as he sinks (_MasterRise.hides follows his rise; PURGATORY is not among them and stays in front of
	# him). Under Reduce Motion too (Ben's card "Fade header, keep glow (Rec.)": it is a fade, not a move); still and
	# headless he is not on the table at all. Stage 12g: the number and the total are the bar's; since Stage 12h he stands
	# behind them again, over the bar's wood (_master_rect, _put_master), and POT stays.
	if master_rise != null:
		master_rise.hides = [score] + _total_words()
		master_rise.pose()
	# the dice: 1 to 5 at the table's size, left to right from the same place; 6 or more in the same row, smaller
	var faces: Array = []
	var empty := 0
	# dice that arrive next turn (lent by a Strike, a Deal or Charm this turn): dashed slots, labelled;
	# before the roll, a die held from another player and not yet rolled waits in one too (Ben, Stage 7e B2)
	var incoming: Array = []
	if s.phase == Rules.FATE:
		empty = p.dice - (1 if p.glance > 0 else 0)
		if p.glance > 0:
			faces = [p.glance]
		elif i == s.turn and not act.is_empty() and act.by == s.turn and act_key() == "glance":
			# 0.38.0c (audit row 5): Glance armed: the die it will copy is in the tray already (the line says from whom)
			var gp := Rules.glance_pick(s, s.turn)
			if not gp.is_empty() and empty > 0:
				faces = [Rules.glance_face(s, s.turn, s.seats[gp[0]].last_roll[gp[1]])]
				empty -= 1
		for l in s.loans:
			if l.taker == i and not l.get("rolled", false) and empty > 0:
				incoming.append(l.owner)
				empty -= 1
	else:
		faces = p.last_roll
	if s.phase != Rules.FATE:
		var n_in: int = maxi(0, p.dice - faces.size() - p.bought)
		var fresh_loans: Array = s.loans.filter(func(l): return l.taker == i and l.fresh)
		for l in fresh_loans.slice(maxi(0, fresh_loans.size() - n_in)):
			incoming.append(l.owner)
		for ar in arrivals:
			if ar.seat == i and incoming.size() < n_in:
				incoming.append(ar.from)
		if incoming.size() < n_in:
			# every die added after the roll is bought, lent (FROM Pn) or taken (FROM Pn); the old unlabeled NEXT TURN slot
			# was reached by no legal move and is gone (Ben, after Stage 8b: "Delete as dead"), so this is a bug if it shows
			push_error("the table: seat %d holds %d dice after its roll with no label (%d rolled, %d bought, %d arriving)" % [i, n_in - incoming.size(), faces.size(), p.bought, incoming.size()])
	var count: int = faces.size() + empty + p.bought + incoming.size()
	var room: float = lay.t_dice.size.x
	var gpt := 8.0
	var dpt: float = lay.die
	# 0.38.0b: a labeled slot (NEW, FROM Pn) is as wide as its words need with SLOT_PAD each side (_slot_form), so the
	# row is sized with those widths, not count dice
	if count > 5:
		gpt = 6.0
		dpt = minf(dpt, floorf((room - (count - 1) * gpt) / float(count)))
	# 0.38.0b (Ben's card after fault 4): the dice keep the row's size and the words give way. FROM over Pn only where
	# it fits at the die's height or less and the row still fits; else the slot says just Pn (or YOU). The gaps give
	# way first (to SLOT_GAP_MIN); the dice only where a word is wider than a die (YOU or NEW at nine places)
	var long_words: Array = incoming.map(func(o): return "FROM\n%s" % tag_to(o).to_upper())
	var news: Array = []
	for k in p.bought:
		news.append("NEW")
	var long_ok: bool = true
	for w in long_words:
		long_ok = long_ok and _slot_form(w, dpt).y <= dpt
	long_ok = long_ok and _row_pt(count, dpt, SLOT_GAP_MIN, news + long_words) <= room + 0.01
	var from_words: Array = long_words if long_ok else incoming.map(func(o): return tag_to(o).to_upper())
	var slot_words: Array = news + from_words
	while not slot_words.is_empty() and gpt > SLOT_GAP_MIN and _row_pt(count, dpt, gpt, slot_words) > room + 0.01:
		gpt -= 1.0
	while dpt > 12.0 and _row_pt(count, dpt, gpt, slot_words) > room + 0.01:
		dpt -= 1.0
	if _row_pt(count, dpt, gpt, slot_words) > room + 0.01:
		push_error("the table: %d dice of %.0f pt do not fit the felt’s %.1f (_frames sizes the die so five fit)" % [count, dpt, room])
	var d: int = px(dpt)
	var flow := HBoxContainer.new()
	flow.add_theme_constant_override("separation", px(gpt))
	flow.alignment = BoxContainer.ALIGNMENT_CENTER   # Stage 12g: centered across the felt (Ben's card after the board mockup)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.set_meta("dice_row", true)
	# a row of smaller dice (six or more) keeps the row's foot, so its dice stay on the figure from the felt's bottom
	# 0.38.0b: a labeled slot taller than the dice (FROM over Pn in a row of eight or more places) raises the row's top;
	# its foot stays, and every place stands on it (SHRINK_END below)
	var row_h: float = dpt
	for sw in slot_words:
		row_h = maxf(row_h, _slot_form(sw, dpt).y)
	var row_r: Rect2 = Rect2(lay.t_dice.position + Vector2(0, lay.t_dice.size.y - row_h), Vector2(lay.t_dice.size.x, row_h)) if lay.roomy else lay.t_dice
	if not lay.roomy and row_h > dpt:
		row_r = Rect2(row_r.position + Vector2(0, row_r.size.y / 2.0 + dpt / 2.0 - row_h), Vector2(row_r.size.x, row_h))
	_put(t, flow, row_r)
	var mine: Array = []
	for l in s.loans:
		if l.taker == i and l.get("rolled", false):
			mine.append(l)   # ringed and tagged: only a die that is in a roll made with it
	for k in incoming.size():
		for l in mine:
			if l.fresh and l.owner == incoming[k]:
				mine.erase(l)   # taken this turn: it waits in a dashed slot, not on a rolled die
				break
	var shown_dice := []
	var gone_at := -1
	var gone_face := 0
	for fl in flies:
		if fl.get("from", "") == "gone" and animate:   # the place it leaves stays open while it burns (fades, with Reduce Motion on), then closes (_move)
			gone_at = int(fl.index)
			gone_face = int(fl.get("face", 0))
	# Feast armed (or a Grasp copy of it): the die it will give up is marked before Confirm, with the points it gains
	var feast_j: int = _feast_die(i) if not act.is_empty() and act.by == i and act_key() == "feast" and s.phase != Rules.FATE else -1
	# Stage 10d: the die Wrath's Spark names on another's turn is ringed in the ember color
	var spark_j := -1
	for w in s.seats.size():
		if spark_named(w) == i:
			spark_j = _spark_die(i)
	var fi := 0
	for f in faces:
		if fi == gone_at:
			# Feast: the place of the die given up stays open while it burns away, then closes (the others do not jump).
			# Until its burn starts (_move, on the next frame, once the row is laid out) the place still shows the die's
			# face, so it does not blink out for a frame (Stage 8f)
			var hole := Control.new()
			hole.custom_minimum_size = Vector2(d, d)
			hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hole.set_meta("gone", true)
			if gone_face >= 1 and gone_face <= 6:
				var ghost := _Face.new()
				ghost.face = gone_face
				ghost.dim = gone_face <= int(s.cfg.low_max)
				ghost.set_anchors_preset(Control.PRESET_FULL_RECT)
				ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
				hole.add_child(ghost)
			flow.add_child(hole)
		fi += 1
		var dd := _die(f, d)
		if dd.has_meta("pips") and dd.get_meta("pips") is _Face:
			var art: _Face = dd.get_meta("pips")   # the die's shadow on the felt (Stage 8; the table's dice only)
			art.shadow = SHADOW_ALPHA
			art.shadow_drop = SHADOW_DROP
			art.shadow_soft = SHADOW_SOFT
		if p.purgatory and s.phase != Rules.FATE and f <= int(s.cfg.low_max):
			_carve(dd, 1.0)   # his carved die (Stage 8b); the fall's sequence turns it from the player's (_purgatory_sequence)
			_ring(dd, PURG_EDGE, px(2))
		elif last_r.get("escaped", false) and f <= int(s.cfg.low_max):
			_ring(dd, BONE, px(2), true)
			if master_rise != null and master_rise.get_meta("kind", "") == "free":
				_carve(dd, 1.0)   # it lands as his, and turns back with the release (_master_free)
		if fi - 1 == feast_j:
			_feast_tag(dd)
		if fi - 1 == spark_j:
			_ring(dd, SPARK_EMBER, px(2), true)
			dd.set_meta("spark_ring", true)
		shown_dice.append(dd)
		flow.add_child(dd)
	for k in empty:
		var dd := _die(0, d)
		shown_dice.append(dd)
		flow.add_child(dd)
	# the borrowed dice are the last ones rolled (or waiting)
	for k in mine.size():
		var idx: int = shown_dice.size() - mine.size() + k
		if idx >= 0 and idx < shown_dice.size():
			_loan_tag(shown_dice[idx], mine[k])
	for k in p.bought:
		var bd := _die(-1, d)
		bd.set_meta("bought", true)   # a bought die's slot: the first open one after the dice (where the buy flies to)
		flow.add_child(bd)
	for k in incoming.size():
		var o: int = incoming[k]
		var dd := _die(-1, d, from_words[k])   # FROM YOU: the person's die on a CPU's row (Stage 13b); just YOU when crowded
		dd.set_meta("arriving", o)
		flow.add_child(dd)
	for dd in flow.get_children():
		dd.size_flags_vertical = Control.SIZE_SHRINK_CENTER if row_h <= dpt else Control.SIZE_SHRINK_END
	if gone_at >= faces.size() and gone_at >= 0:
		var gap2 := Control.new()
		gap2.custom_minimum_size = Vector2(d, d)
		gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap2.set_meta("gone", true)
		if gone_face >= 1 and gone_face <= 6:
			var ghost2 := _Face.new()   # its face until the burn starts, as above
			ghost2.face = gone_face
			ghost2.dim = gone_face <= int(s.cfg.low_max)
			ghost2.set_anchors_preset(Control.PRESET_FULL_RECT)
			ghost2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gap2.add_child(ghost2)
		flow.add_child(gap2)
		flow.move_child(gap2, faces.size())
	if gone_at >= 0:
		# Stage 8e: while Feast's die flies, the row's spacing is its own children (a gap between each two), so the open
		# place and one gap beside it can shrink to nothing together (_fly) and the row closes with no step at the end.
		# A BoxContainer puts its separation between every two shown children, even one of no width, which left a step.
		flow.add_theme_constant_override("separation", 0)
		var kids: Array = flow.get_children()
		var hole_k: int = kids.find(kids.filter(func(c): return c.has_meta("gone"))[0])
		for k in range(kids.size() - 1, 0, -1):
			var gp := Control.new()
			gp.custom_minimum_size = Vector2(px(gpt), 0)
			gp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gp.set_meta("row_gap", true)
			if k == hole_k + 1 or (hole_k == kids.size() - 1 and k == hole_k):
				gp.set_meta("gone_gap", true)   # the gap after the open place (before it, when it is last) closes with it
			flow.add_child(gp)
			flow.move_child(gp, k)
	score_label = score
	tray = flow
	panels[i].roll = flow
	panels[i].node = t
	panels[i].active = true
	panels[i].table = t
	later.append(_pop_dice.bind(i, faces if s.phase != Rules.FATE else [], flow))
	return t


## Stage 12g: the score bar on the felt (lay.t_bar, _bar_frames), built as the 12e mockup drew it: inset_wood in a muted
## rim, three sections with a hairline between them, in each its label (Cinzel Bold BAR_LABEL_PT, label ink) and its
## value centered across the section by their ink (_center_ink). Sets score_label (THIS TURN's number), text and
## total_box (the total and its ›, which the reveal fades in at its punch), pot_chip (POT's section: a die forms in or
## burns away from the pot there, under its words) and pot_label (POT's number). Returns the number.
func _score_bar(t: Control, big: String, line: String, rolled: bool, purg: bool, tappable: bool) -> Label:
	var b0: Vector2 = (lay.t_bar as Rect2).position
	var bar := Panel.new()
	bar.name = "ScoreBar"
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(bar, "inset_wood", Vector2.ZERO, Color(Kit.MUTED, 0.8), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	bar.set_meta("score_bar", true)
	_put(t, bar, lay.t_bar)
	score_bar = bar
	var bh: float = (lay.t_bar as Rect2).size.y
	for x in [(lay.t_mid_sec as Rect2).position.x, (lay.t_total as Rect2).position.x]:
		var rule := ColorRect.new()   # the hairline between two sections
		rule.color = Color(Kit.MUTED, 0.45)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule.set_meta("bar_rule", true)
		_put(bar, rule, Rect2(Vector2(x - b0.x, 10.0), Vector2(maxf(1.0, pt_k * 0.5) / pt_k, bh - 20.0)))
	var label_y: float = float(lay.t_label_y) - b0.y
	var sections := [[lay.t_pot, "POT"], [lay.t_mid_sec, "THIS TURN"], [lay.t_total, "TOTAL"]]
	var hosts: Array = []
	for sec in sections:
		var r: Rect2 = sec[0]
		var host := Control.new()   # the section: its words are its children
		host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(bar, host, Rect2(r.position - b0, r.size))
		var lab := _cinzel_label(sec[1], BAR_LABEL_PT, Kit.ink("label"), true)
		lab.set_meta("bar_label", sec[1])
		_bar_text(host, lab, Rect2(0.0, label_y, r.size.x, BAR_LABEL_H))
		hosts.append(host)
	var vy: float = (lay.t_score as Rect2).position.y - b0.y
	var vh: float = (lay.t_score as Rect2).size.y
	# POT
	var pot: Control = hosts[0]
	pot.name = "pot"
	pot.set_meta("key", "pot")
	pot_label = _cinzel_label(str(s.supply), BAR_SIDE_PT, Kit.ink("plate"), true)
	pot_label.set_meta("pot_value", true)
	_bar_text(pot, pot_label, Rect2(0.0, vy, BAR_POT_W, vh))
	pot_chip = pot
	# THIS TURN: the number
	var mid: Control = hosts[1]
	var mw: float = (lay.t_mid_sec as Rect2).size.x
	var score := _cinzel_label(big, float(lay.score_pt), Kit.ink("score"), true)   # warm bone at every phase (docs/layout-v2.md "Type rules"; 0 before the roll)
	score.set_meta("score", true)
	_bar_text(mid, score, Rect2(0.0, vy, mw, vh))
	if cinzel_bold.get_string_size(big, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(lay.score_pt)).x > px(mw) + 0.5:
		push_error("the table: the score ‘%s’ is wider than its %.0f pt section" % [big, mw])
	# TOTAL: the total centered, its › to its right in the room left over (after the roll)
	var tot: Control = hosts[2]
	var tv := Control.new()   # the total's value row: the total and its ›
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.set_meta("total_value", true)
	_put(tot, tv, Rect2(0.0, vy, BAR_TOTAL_W, vh))
	# 0.38.0c (audit rows 4 and 15): the banked score at every phase, never red (red is for a loss; Purgatory loses nothing)
	text = _cinzel_label(line, BAR_SIDE_PT, Kit.ink("plate"), true)
	text.set_meta("from_line", true)
	_bar_text(tv, text, Rect2(0.0, 0.0, BAR_TOTAL_W, vh))
	total_box = tv
	total_arrow = null
	if rolled and not purg:
		var arrow := _cinzel_label(TOTAL_TAP.strip_edges(), BAR_SIDE_PT, MUTED, true)
		arrow.set_meta("total_arrow", true)
		total_arrow = arrow
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var span: Vector3 = _ink_span(text.get_theme_font("font"), text.text, fpx(BAR_SIDE_PT))
		var aspan: Vector3 = _ink_span(arrow.get_theme_font("font"), arrow.text, fpx(BAR_SIDE_PT))
		var ink_right: float = (px(BAR_TOTAL_W) + (span.y - span.x)) / 2.0   # the total's ink is centered: its right edge
		# the › centered in the room from the total's ink to BAR_ARROW_GAP short of the section's right edge
		var room_mid: float = (ink_right + px(BAR_TOTAL_W - BAR_ARROW_GAP)) / 2.0
		var ax: float = room_mid - (aspan.x + aspan.y) / 2.0   # the label's left, so its ink's middle is there
		_put(tv, arrow, Rect2(Vector2(ax / pt_k, 0.0), Vector2(aspan.z / pt_k + 1.0, vh)))
		arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if ax + aspan.x < ink_right + px(BAR_ARROW_GAP) - 0.5:
			push_error("the table: the total ‘%s’ and its › are wider than TOTAL’s %.0f pt section" % [text.text, BAR_TOTAL_W])
		if not tappable:
			arrow.modulate.a = Kit.OFF   # an ability armed or a card up: the › is off (the ledger takes no tap meanwhile)
	return score


var score_bar: Control   # Stage 12g: the score bar (the tests read it)
var total_arrow: Label   # Stage 12g: the › beside the total, or null


## The total's own words in the score bar (the total and its ›): what fades with the big number while the Master or a
## moment's words are up (their self_modulate: a container's would not reach them).
func _total_words() -> Array:
	return [text, total_arrow].filter(func(n): return n != null and is_instance_valid(n))


## A label in a bar section's row: centered across it by its ink (_center_ink), and in its row's height.
func _bar_text(host: Control, l: Label, r: Rect2) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(host, l, r)
	_center_ink(l)


## A centered label's ink centered in its box: Godot centers the line's advance, so a glyph's side bearings put the ink
## off center by half their difference; the label is moved by that much (from its text now; a number that counts keeps
## its final text's offset, the digits' bearings being alike). Stage 12g (Ben: "just needed centered text").
func _center_ink(l: Label) -> void:
	var sp: Vector3 = _ink_span(l.get_theme_font("font"), l.text, l.get_theme_font_size("font_size"))
	if sp.z <= 0.0:
		return
	var off: float = sp.z / 2.0 - (sp.x + sp.y) / 2.0   # the advance's middle less the ink's middle
	l.position.x += off
	l.set_meta("ink_off", off)


## A one-line text's ink down its line, pixels: x the ink's top from the line's top (the label draws its baseline the
## font's ascent below the line's top), y its height. Vector2.ZERO if the font gives no outlines. As _text_ink.
func _ink_rows(font: Font, size_px: int, txt: String) -> Vector2:
	if txt == "" or font == null:
		return Vector2.ZERO
	var tl := TextLine.new()
	tl.add_string(txt, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var y0 := INF
	var y1 := -INF
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		for q in c.get("points", PackedVector3Array()):
			y0 = minf(y0, q.y)
			y1 = maxf(y1, q.y)
	if y0 == INF:
		push_error("the table: no outlines for ‘%s’; its ink is taken as its line" % txt)
		return Vector2(0.0, font.get_height(size_px))
	return Vector2(font.get_ascent(size_px) + y0, y1 - y0)


## A text's ink across its line, pixels from the pen's start: x its left, y its right, z the line's advance (Vector3.ZERO
## if the font gives no outlines). From the glyphs' outlines, as _ink_left.
func _ink_span(font: Font, txt: String, size_px: int) -> Vector3:
	if txt == "" or font == null:
		return Vector3.ZERO
	var tl := TextLine.new()
	tl.add_string(txt, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var x0 := INF
	var x1 := -INF
	var pen := 0.0
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		var ox: float = pen + float(g.get("offset", Vector2.ZERO).x)
		for q in c.get("points", PackedVector3Array()):
			x0 = minf(x0, ox + q.x)
			x1 = maxf(x1, ox + q.x)
		pen += float(g.get("advance", 0.0)) * int(g.get("repeat", 1))
	if x0 == INF:
		push_error("the table: no outlines for ‘%s’; it is centered by its box" % txt)
		return Vector3.ZERO
	return Vector3(x0, x1, pen)


## Dice with pips (v2): a scoring die (4 to 6) bone with dark pips; 1 to 3 outlined with muted pips; an unrolled die an
## empty outline; a die bought or arriving (face -1) a dashed outline with its label.
## 0.38.0b: a labeled dashed slot's size in points at a die of dpt points, [width, height]: its words as given (FROM
## over Pn, NEW) at 13, the type's floor, with SLOT_PAD clear each side and SLOT_PAD_Y above and below; as wide and as
## tall as the die, or as the words need where that is more (only in a row of eight or more places).
## A one-line word (NEW, or Pn / YOU in a crowded row) keeps SLOT_PAD_ONE each side, so a seat's tag fits a die of 25,
## the die at nine places (Ben's card: the crowded slot no bigger than a die).
const SLOT_PAD := 5.0
const SLOT_PAD_ONE := 4.0
const SLOT_PAD_Y := 3.0
const SLOT_GAP_MIN := 4.0
func _slot_form(label: String, dpt: float) -> Vector2:
	var w := 0.0
	for ln in label.split("\n"):
		w = maxf(w, _cinzel_w(ln, 13) / pt_k)
	var pad: float = SLOT_PAD if "\n" in label else SLOT_PAD_ONE
	return Vector2(maxf(dpt, ceilf(w + 2.0 * pad)), maxf(dpt, ceilf(_slot_lines_h(label) + 2.0 * SLOT_PAD_Y)))


## The height in points of a slot's words at 13 (as _cinzel_label draws them, line height trimmed).
func _slot_lines_h(words: String) -> float:
	var l := _cinzel_label(words, 13, MUTED, true)
	add_child(l)   # measured in the tree, as it is drawn (out of it the trimmed font's line height is not applied)
	var hgt: float = l.get_minimum_size().y / pt_k
	remove_child(l)
	l.free()
	return hgt


## A felt row's width in points: count places of dpt, gpt apart, the labeled slots (slot_words) as wide as _slot_form.
func _row_pt(count: int, dpt: float, gpt: float, slot_words: Array) -> float:
	var w: float = count * dpt + maxi(0, count - 1) * gpt
	for sw in slot_words:
		w += _slot_form(sw, dpt).x - dpt
	return w


func _die_v2(face: int, d: int, label: String) -> Control:
	var pc := Panel.new()
	pc.custom_minimum_size = Vector2(d, d)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var radius: float = 4.0 if d < px(30) else 10.0
	if face == -1 and label != "":
		# 0.38.0b: the words fit inside the dashed box with SLOT_PAD clear each side: the box widens where they need it
		# (the 0.38.0 recheck: FROM P2 and FROM YOU at 13, the type's floor, ran into the box's sides)
		# counted in pixels (a seat's tag at nine places is 24.8 points of a 25-point die: no pixel to spare)
		var ink := 0.0
		for ln in label.split("\n"):
			ink = maxf(ink, _cinzel_w(ln, 13))
		var pad: float = SLOT_PAD if "\n" in label else SLOT_PAD_ONE
		pc.custom_minimum_size = Vector2(maxf(d, ceilf(ink + 2.0 * pad * pt_k)), maxf(d, ceilf((_slot_lines_h(label) + 2.0 * SLOT_PAD_Y) * pt_k)))
	pc.size = pc.custom_minimum_size
	if face == -1:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var arriving: bool = label != "NEW"   # FROM Pn, or just Pn / YOU in a crowded row
		var dash := _Dashed.new()
		dash.color = MUTED   # FROM Pn is orange only until its die forms (_move; Ben, Stage 7e A4)
		dash.radius = px(radius)
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(dash)
		var nl := _cinzel_label(label, 13, MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(nl)
		pc.set_meta("face", -1)
		pc.set_meta("ghost", true)
		if arriving:
			pc.set_meta("arrive_marks", [dash, nl])
		return pc
	var shown: int = face if face > -2 else -2 - face
	var high: bool = shown > int(s.cfg.low_max) and face > 0
	if face == 0:
		# unrolled: an empty outline (the hollow look)
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), LINE2, maxi(1, px(1.5)), radius, Vector2.ZERO))
	else:
		# the painted face (Stage 8): its own ivory, silver edge and rim. The panel stays a see-through box with no
		# outline, so a ring (Purgatory, a borrowed die, the escape) is the die's own outline, drawn over the face
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, radius, Vector2.ZERO))
		var art := _Face.new()
		art.face = shown
		art.dim = not high   # a 1, 2 or 3 scores nothing: the face darkened and grayed (_Face.DIM_LIGHT, DIM_GRAY)
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.show_behind_parent = true
		pc.add_child(art)
		pc.set_meta("pips", art)
	pc.set_meta("face", shown)
	return pc


## The players' painted dice faces (Stage 8; Ben's card "Painted ivory, SpriteCook"): cut from SpriteCook sheet
## 2bb095a0 by tools/player_dice_cut.py, each face brought to the six's mean light (Ben, "Use, light evened (Rec.)"),
## the thin dark rim kept ("Keep it (Rec.)"). 256 px with mipmaps, drawn from 24 pt (the rival rows) to 72 pt.
const PLAYER_DICE := [preload("res://assets/art/runtime/dice/player/1.png"), preload("res://assets/art/runtime/dice/player/2.png"),
	preload("res://assets/art/runtime/dice/player/3.png"), preload("res://assets/art/runtime/dice/player/4.png"),
	preload("res://assets/art/runtime/dice/player/5.png"), preload("res://assets/art/runtime/dice/player/6.png")]
## Stage 8h: a lent die while it burns away and forms (_move): the painted 1 with its pip painted over (tools/blank_die.py).
const BLANK_DIE := preload("res://assets/art/runtime/dice/player/blank.png")


## A die's painted face, square, in the die's rect (cut: the height kept clear at its foot, for a loan tag; the face
## is drawn smaller above it, as the drawn pips were). A die that scores nothing (1, 2 or 3) is the same face, opaque,
## at DIM_LIGHT of its light and DIM_GRAY of the way to gray (Ben, after Stage 8c: "Dim less, gray it (Rec.)", so it
## does not read muddy and its pips stay crisp; until then it was the face at Kit.OFF's opacity over the felt).
class _Face extends Control:
	const DIM_LIGHT := 0.6   # Ben's "about 60% light"
	const DIM_GRAY := 0.5    # how far toward gray: the chat's pick, shown to Ben with the crops (Stage 8d)
	const DIM_SHADER := "shader_type canvas_item;
uniform float light = 0.6;
uniform float gray = 0.5;
void fragment() {
	vec3 c = COLOR.rgb;
	float y = dot(c, vec3(0.2126, 0.7152, 0.0722));
	COLOR.rgb = mix(c, vec3(y), gray) * light;
}
"
	static var _dim_mat: ShaderMaterial
	var face := 1
	var dim := false:
		set(v):
			dim = v
			material = _dim_material() if v else null
			queue_redraw()
	static func _dim_material() -> ShaderMaterial:
		if _dim_mat == null:
			var sh := Shader.new()
			sh.code = DIM_SHADER
			_dim_mat = ShaderMaterial.new()
			_dim_mat.shader = sh
			_dim_mat.set_shader_parameter("light", DIM_LIGHT)
			_dim_mat.set_shader_parameter("gray", DIM_GRAY)
		return _dim_mat
	var cut := 0.0:
		set(v):
			cut = v
			queue_redraw()
	## Session 11 (review_s10, c16): the height kept clear at its top, inside a borrowed die's ring (_loan_tag); until
	## then the smaller face stood from the die's top edge, under the ring, and was cut flat there.
	var head := 0.0:
		set(v):
			head = v
			queue_redraw()
	## The face's square at rest, in this control: as wide as it can be between head and cut, centered there.
	func face_rect() -> Rect2:
		var h: float = size.y - cut - head
		var side: float = minf(size.x, h)
		return Rect2(Vector2((size.x - side) / 2.0, head + (h - side) / 2.0), Vector2(side, side))
	## Stage 8b: 0 the player's face, 1 the Master's carved face (TableScreen._carve), drawn over it by a child (_Carved)
	## at this opacity, so the face's dimming does not reach his.
	var carved := 0.0:
		set(v):
			carved = clampf(v, 0.0, 1.0)
			if carved > 0.0 and _carved_node == null:
				_carved_node = _Carved.new()
				_carved_node.set_anchors_preset(Control.PRESET_FULL_RECT)
				add_child(_carved_node)
			if _carved_node != null:
				_carved_node.modulate.a = carved
				_carved_node.visible = carved > 0.0
				_carved_node.queue_redraw()
			queue_redraw()
	var _carved_node: Control
	## Stage 8: the face's pose while it falls and settles (TableScreen._die_pose sets it), drawn here so the die's box,
	## which the row lays out, never moves. rise: pixels above its place; tilt: radians; squash: its scale; air: 0 at
	## rest to 1 at the top of the fall (the shadow shrinks and fades as the face rises).
	var rise := 0.0
	var tilt := 0.0
	var squash := Vector2.ONE
	var air := 0.0
	## Its shadow on the felt (table dice only; 0: none): darkness, drop and blur in fractions of the face's side.
	var shadow := 0.0
	var shadow_drop := 0.06
	var shadow_soft := 0.12
	func pose(r: float, t: float, sq: Vector2, a: float) -> void:
		rise = r
		tilt = t
		squash = sq
		air = a
		queue_redraw()
		if _carved_node != null:
			_carved_node.queue_redraw()
	## Draws tex on ci (this face or its _Carved child) in the face's place and pose.
	func paint(ci: CanvasItem, tex: Texture2D) -> void:
		var fr := face_rect()
		var side: float = fr.size.x
		var o: Vector2 = fr.position
		var mid: Vector2 = o + Vector2(side, side) / 2.0
		if at_rest():
			ci.draw_texture_rect(tex, Rect2(o, Vector2(side, side)), false)
			return
		ci.draw_set_transform(mid + Vector2(0, -rise), tilt, squash)
		ci.draw_texture_rect(tex, Rect2(-Vector2(side, side) / 2.0, Vector2(side, side)), false)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	func at_rest() -> bool:
		return rise == 0.0 and tilt == 0.0 and squash == Vector2.ONE and air == 0.0
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _draw() -> void:
		if face < 1 or face > 6:
			push_error("_Face: no painted face for %d" % face)
			return
		var fr := face_rect()
		var side: float = fr.size.x
		var o: Vector2 = fr.position
		var mid: Vector2 = o + Vector2(side, side) / 2.0
		if shadow > 0.0:
			# on the felt under the face's resting place: smaller and fainter while the face is in the air
			var k: float = 1.0 - 0.3 * air
			var half: float = side * 0.5 * k
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0, 0, 0, shadow * 0.55 * (1.0 - 0.6 * air))
			sb.shadow_color = Color(0, 0, 0, shadow * (1.0 - 0.6 * air))
			sb.shadow_size = int(round(side * shadow_soft * (1.0 + air)))
			sb.set_corner_radius_all(int(side * 0.16 * k))
			draw_style_box(sb, Rect2(mid + Vector2(-half, -half + side * shadow_drop), Vector2(half, half) * 2.0))
		if carved >= 1.0:
			return   # his carved face covers it whole (_Carved)
		paint(self, PLAYER_DICE[face - 1])


## Stage 8f (Ben's cards "Smoke and embers (Rec.)" and "Cast in a flare (Rec.)"): a die burning away or forming, drawn in
## code, no pictures: mode "burn": the die's face warms toward the candlelight and fades, shrinking a little, under a
## wisp of smoke (the kit's warm muted) and a few embers that rise; mode "form": a flare (a soft glow of the candlelight
## with a pale gold leaf core) and embers bursting out a little, and, for a moved die (face > 0), its face forming in it,
## a touch larger, meeting its place with a small squash and settling (TableScreen.settle_curve), then sinking into the
## place (the pot, a dashed slot). A rolled die's flare has no face: the die itself forms under it (_die_pose).
## core: the die's square in this node; everything is drawn inside this node's rect (each dot clamped into it), which
## _ember_box has kept clear of the score, its line and the buttons. t: 0 to 1 over the effect. plain (Reduce Motion):
## the face only, fading out (burn) or in (form), no embers, smoke, flare or settle. The same seed draws the same.
class _Ember extends Control:
	var mode := "form"
	var face := 0
	var pill := false    # Stage 11e: core is a token's whole rect, and the flare is its pill shape (form, face 0 only)
	var blank := false   # Stage 8h: a lent die, drawn as a plain ivory die with no pips (BLANK_DIE); Stage 8i: a bought die too
	var dim := 1.0       # Stage 8i: the share of its light a die is drawn at (POT_DIE_LIGHT in the pot's dish)
	var light_k := 1.0   # Stage 8i: the share of their light its flare and embers are drawn at (POT_FLARE_LIGHT there)
	var plain := false
	var core := Rect2()
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()
			if light != null:
				light.queue_redraw()
	var embers := 9
	var puffs := 4
	var rise := 0.55
	var flare := 1.3
	var spread := 0.45
	var ember_r := 0.04
	var glow := 0.5
	var form_part := 0.42
	var cast_scale := 1.05
	var squash := Vector2(1.045, 0.95)
	var rebound := 0.15
	var candle := Color(1.0, 0.62, 0.30)
	var seed := 1
	var drawn := Rect2()   # the union of everything drawn so far, in this node (the tests read it)
	var light: _EmberLight   # the glow and the embers, drawn added to what is under them (light, not paint)
	static var _add_mat: CanvasItemMaterial

	## The settle's shape over w (0 to 1): 1 (the squash, all of it) at w 0, back to 0 at w 0.5, then past it by rebound
	## (-rebound at w 0.75), then 0 at w 1 and after. rebound is the part of the squash it comes back past square by
	## (Stage 8f: a value of its own; the old curve fixed it near a third). Used by the rolled dice too (_die_pose).
	static func settle_curve(w: float, rebound: float) -> float:
		if w >= 1.0:
			return 0.0
		if w < 0.5:
			return cos(w / 0.5 * PI * 0.5)
		return -rebound * sin((w - 0.5) / 0.5 * PI)

	## How far past the die's square its effect reaches, [left, top, right, bottom], for a die of this side.
	func reach(side: float) -> Array:
		var out: float = maxf(flare * 0.5, 0.3 + spread) * side - side * 0.5 + ember_r * side
		var up: float = rise * side + 0.3 * side
		return [out, maxf(out, up), out, out]

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if plain or light_k <= 0.0:
			return   # no light: Reduce Motion, or the pot's dish (Stage 8i, POT_FLARE_LIGHT 0)
		light = _EmberLight.new()
		light.of = self
		light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		light.set_anchors_preset(Control.PRESET_FULL_RECT)
		if _add_mat == null:
			_add_mat = CanvasItemMaterial.new()
			_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		light.material = _add_mat
		light.modulate = Color(light_k, light_k, light_k)   # added light: its color scaled is its light scaled (Stage 8i)
		add_child(light)

	## A dot of radius rad at c, kept inside this node's rect (its radius no more than half the rect, its center moved in).
	func dot(on: CanvasItem, c: Vector2, rad: float, col: Color) -> void:
		if col.a <= 0.003 or rad <= 0.2:
			return
		rad = minf(rad, minf(size.x, size.y) * 0.5)
		c = Vector2(clampf(c.x, rad, size.x - rad), clampf(c.y, rad, size.y - rad))
		on.draw_circle(c, rad, col)
		var r := Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0)
		drawn = r if drawn.size == Vector2.ZERO else drawn.merge(r)

	func _face_draw(alpha: float, sc: Vector2, warm: float) -> void:
		if face < 1 or face > 6 or alpha <= 0.003:
			return
		var side: float = core.size.x
		var col: Color = Color.WHITE.lerp(candle, warm)
		if face <= 3 and not blank:
			col = Color(col.r * 0.6, col.g * 0.6, col.b * 0.6)   # a die that scores nothing is drawn darker, as on the felt
		col = Color(col.r * dim, col.g * dim, col.b * dim)
		col.a = alpha
		draw_set_transform(core.get_center(), 0.0, sc)
		draw_texture_rect(BLANK_DIE if blank else PLAYER_DICE[face - 1], Rect2(-Vector2(side, side) / 2.0, Vector2(side, side)), false, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var hs: Vector2 = Vector2(side, side) * sc / 2.0
		var r := Rect2(core.get_center() - hs, hs * 2.0)
		drawn = r if drawn.size == Vector2.ZERO else drawn.merge(r)

	func _draw() -> void:
		var side: float = core.size.x
		if mode == "burn":
			if plain:
				_face_draw(1.0 - t, Vector2.ONE, 0.0)
				return
			_face_draw(1.0 - smoothstep(0.2, 0.75, t), Vector2.ONE * (1.0 - 0.1 * t), smoothstep(0.0, 0.45, t) * 0.85)
			var rng := RandomNumberGenerator.new()
			rng.seed = seed
			for i in puffs:
				var t0: float = 0.12 + 0.35 * float(i) / maxf(1.0, puffs)
				var dx: float = (rng.randf() - 0.5) * 0.3 * side
				var ph: float = rng.randf() * TAU
				var u: float = clampf((t - t0) / (1.0 - t0), 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var c: Vector2 = core.get_center() + Vector2(dx + sin(u * 3.0 + ph) * 0.06 * side, -0.1 * side - rise * side * u)
				var col: Color = Kit.MUTED
				col.a = 0.22 * sin(PI * u)
				dot(self, c, side * (0.12 + 0.16 * u), col)
		elif face > 0:
			var f: float = clampf(form_part, 0.05, 0.95)
			if plain:
				_face_draw(smoothstep(0.0, f, t) * (1.0 - smoothstep(f + 0.2, 1.0, t)), Vector2.ONE, 0.0)
				return
			var sc := Vector2.ONE
			if t < f:
				var e: float = (t / f) * (t / f)
				sc = Vector2.ONE * lerpf(cast_scale, 1.0, e)
			else:
				sc = Vector2.ONE + (squash - Vector2.ONE) * settle_curve((t - f) / (1.0 - f), rebound)
			_face_draw(smoothstep(0.0, f, t) * (1.0 - smoothstep(f + 0.2, 1.0, t)), sc, (1.0 - smoothstep(0.0, f, t)) * 0.5)

	## The light: drawn by _EmberLight, added over what is under it.
	func draw_light(on: CanvasItem) -> void:
		var side: float = core.size.x
		var mid: Vector2 = core.get_center()
		var rng := RandomNumberGenerator.new()
		rng.seed = seed * 31 + 7
		if mode == "form" and pill:
			_pill_light(on)
		elif mode == "form":
			# the flare: up to its brightest at 0.35 of the way, gone by 0.9
			var g: float = glow * (smoothstep(0.0, 0.35, t) if t < 0.35 else 1.0 - smoothstep(0.35, 0.9, t))
			for k in 5:
				var rr: float = flare * side * 0.5 * (1.0 - float(k) / 5.0)
				var col: Color = candle.lerp(Kit.GILT_TOP, float(k) / 5.0)
				col.a = g * 0.22
				dot(on, mid, rr, col)
			for i in embers:
				var t0: float = rng.randf() * 0.15
				var ang: float = rng.randf() * TAU
				var r0: float = rng.randf() * 0.25 * side
				var sz: float = (0.7 + 0.6 * rng.randf()) * ember_r * side
				var u: float = clampf((t - t0) / 0.75, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var out: float = r0 + spread * side * (1.0 - (1.0 - u) * (1.0 - u))
				var c: Vector2 = mid + Vector2(cos(ang), sin(ang)) * out + Vector2(0, -0.15 * side * u)
				var col: Color = Kit.GILT_TOP.lerp(Kit.GOLD, u).lerp(candle, u * u)
				col.a = (1.0 - u) * 0.9
				dot(on, c, sz * (1.0 - 0.5 * u), col)
		else:
			# the burn's embers: from the die's face, rising and flickering out
			for i in embers:
				var t0: float = rng.randf() * 0.4
				var start: Vector2 = core.position + Vector2(rng.randf(), 0.3 + 0.7 * rng.randf()) * side
				var up: float = rise * side * (0.6 + 0.4 * rng.randf())
				var ph: float = rng.randf() * TAU
				var sz: float = (0.7 + 0.6 * rng.randf()) * ember_r * side
				var u: float = clampf((t - t0) / (1.0 - t0), 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var c: Vector2 = start + Vector2(sin(u * TAU + ph) * 0.08 * side, -up * u)
				var col: Color = Kit.GILT_TOP.lerp(candle, u)
				col.a = (1.0 - u) * (0.75 + 0.25 * sin(u * 40.0 + ph))
				dot(on, c, sz * (1.0 - 0.6 * u), col)


	## Stage 11e: the pill flare (a token forging in): the round flare's five layers and timing, each a pill the token's
	## shape (corner radius half its height), grown or shrunk from the token's rect by what the round flare's layer is
	## past or short of the die's edge, with the height as the die's side; the embers burst out from along the pill's
	## length. Each layer is cut to this node's rect (the box _ember_box kept clear of the score and the other buttons).
	func _pill_light(on: CanvasItem) -> void:
		var h: float = core.size.y
		var mid: Vector2 = core.get_center()
		var rng := RandomNumberGenerator.new()
		rng.seed = seed * 31 + 7
		var g: float = glow * (smoothstep(0.0, 0.35, t) if t < 0.35 else 1.0 - smoothstep(0.35, 0.9, t))
		var sb := StyleBoxFlat.new()
		sb.anti_aliasing = true
		for k in 5:
			var grow: float = (flare * (1.0 - float(k) / 5.0) - 1.0) * h * 0.5
			var r: Rect2 = core.grow(grow).intersection(Rect2(Vector2.ZERO, size))
			if r.size.x <= 0.5 or r.size.y <= 0.5 or g <= 0.003:
				continue
			var col: Color = candle.lerp(Kit.GILT_TOP, float(k) / 5.0)
			col.a = g * 0.22
			sb.bg_color = col
			sb.set_corner_radius_all(int(r.size.y * 0.5))
			on.draw_style_box(sb, r)
			drawn = r if drawn.size == Vector2.ZERO else drawn.merge(r)
		var run: float = maxf(0.0, core.size.x - h)   # the pill's straight length, between its round ends
		for i in embers:
			var t0: float = rng.randf() * 0.15
			var ang: float = rng.randf() * TAU
			var along: float = (rng.randf() - 0.5) * run
			var sz: float = (0.7 + 0.6 * rng.randf()) * ember_r * h
			var u: float = clampf((t - t0) / 0.75, 0.0, 1.0)
			if u <= 0.0 or u >= 1.0:
				continue
			var dir := Vector2(cos(ang), sin(ang))
			var out: float = h * 0.4 + spread * h * (1.0 - (1.0 - u) * (1.0 - u))
			var c: Vector2 = mid + Vector2(along, 0.0) + dir * out + Vector2(0, -0.15 * h * u)
			var col: Color = Kit.GILT_TOP.lerp(Kit.GOLD, u).lerp(candle, u * u)
			col.a = (1.0 - u) * 0.9
			dot(on, c, sz * (1.0 - 0.5 * u), col)


class _EmberLight extends Control:
	var of: _Ember
	func _draw() -> void:
		if of != null and is_instance_valid(of):
			of.draw_light(self)


const PASSIVE_OFF := "Off in Purgatory"   # an always-on token's words while its player is in Purgatory (on two lines: one is wider than a token)
## 0.38.0c (audit row 15; this replaces Ben's card after 11h, "'Purgatory' (Rec.)"): an off token in Purgatory keeps its
## price line, dimmed as any off token; Purgatory is not a price. The hint says Purgatory (purg_line) and a tap on the
## token says why ("No abilities in Purgatory"). PURG_SUB stays as the word the tests check is not on a token.
const PURG_SUB := "Purgatory"


## The tokens (v2): the Sin's two abilities and Buy a die, in one row, name and cost only. Armed: a gold outline
## (Armed), or the gold Confirm; Cancel takes Buy a die's place. Off: dimmed. Returns whether any ability can be used.
func _tokens() -> bool:
	var p = s.seats[s.turn]
	var any := false
	var mine: bool = not act.is_empty() and act.by == s.turn
	var slots: Array = []
	if Sins.INFO.has(p.sin) and _asleep_plate(s.turn):
		slots.append(_awake_plate(s.turn))
	elif Sins.INFO.has(p.sin):
		for tk in ["t1", "t2"]:
			var key: String = Sins.INFO[p.sin][tk].key
			var name: String = Sins.ability_name(key)
			var short: String = SHORT.get(key, name)
			if Sins.PASSIVE.has(key):
				if p.purgatory:
					# neither pays in Purgatory (game/rules.gd: tribute_seat, settle): the token says so in place of "Always on"
					slots.append(_token(key, short, PASSIVE_OFF.replace(" in ", " in\n"), "passive", Callable(), name + " · " + PASSIVE_OFF, "%s: pays nothing while you are in Purgatory." % name))
					continue
				if _sleeps(key) and not Rules.awake(s):
					# Stage 11d1: round 1 is roll and buy only; Slow Drip sleeps with the rest (Tribute counts from round 1)
					var asleep := _short(key, Rules.asleep_text(s.cfg))
					slots.append(_token(key, short, asleep, "passive", Callable(), name + " · " + asleep, "%s: %s" % [name, Rules.asleep_text(s.cfg)]))
					continue
				var out := _row_out(key)
				slots.append(_token(key, short, "Always on", "passive", Callable(), name + " · " + out.left(1).to_upper() + out.substr(1), "%s: %s." % [name, out.trim_prefix("Always on: ")]))
				continue
			if mine and act.key == key:
				# one cancel rule (Ben, 2026-11-29): a second tap on any armed token backs out, as Cancel does; Feast,
				# Superiority and a Grasp copy of Feast or Slow Drip confirm on the bottom button (_confirm_primary)
				slots.append(_token(key, short, "Armed", "armed", _on_ability.bind(key, s.turn), name + " · Armed", _armed_hint()))
				any = true
				continue
			var why := Rules.block(s, key)
			var reason := ""
			var detail := ""
			if not act.is_empty():
				why = "armed"
				reason = _armed_reason()
				detail = reason + "."
			elif why != "":
				reason = _short(key, why)
				detail = why
			else:
				var o2 := _row_out(key)
				detail = o2.left(1).to_upper() + o2.substr(1) + "."
			var words := name + " · " + (reason.left(1).to_upper() + reason.substr(1) if why != "" else _row_out(key).left(1).to_upper() + _row_out(key).substr(1))
			# in Purgatory a token that cannot be used says so, not its cost (Stage 11a, carried from 10d3: it read "Feast
			# FREE", switched off; "Purgatory" since 11h, PURG_SUB); Glance, which works there (Rules.PURGATORY_OK), keeps its line, also when another
			# reason blocks it (no one has rolled, used this turn): Purgatory is not why
			# 0.38.0d (d24): a used ability's token says Used (a free Bite went back to "20 points" once used)
			var sub: String = "Used" if p.used.has(key) else _cost_words(key)
			var tok := _token(key, short, sub, "off" if why != "" else "on", _on_ability.bind(key, s.turn), words, "%s: %s" % [name, detail])
			slots.append(tok)
			_cost_change(key, tok)
			any = any or why == ""
	if mine and not card_up:
		slots.append(_token("back", "Cancel", "", "cancel", _on_back, "Cancel", "Cancel: nothing is used."))
	else:
		var off := Rules.max_buy(s) == 0 or not act.is_empty()
		var line := "−%d, %s next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)]
		var detail := ""
		if not act.is_empty():
			line = _armed_reason()
		elif p.purgatory:
			line = "No buying in Purgatory"
		elif s.phase == Rules.FATE or s.phase == Rules.SWAP:
			line = "After your roll"
		elif Rules.fed_this_turn(s, s.turn):
			line = "Not on a Feast turn"   # Stage 11d1c (Ben's card "Both (Rec.)"): no die bought on a turn you Feast
		elif p.bought >= int(s.cfg.buys_a_turn):
			line = "Bought this turn"
		elif s.supply < 1:
			line = "The pot is empty"
		elif p.points < int(s.cfg.die_cost):
			line = "Need %d" % int(s.cfg.die_cost)
		detail = "Buy a die: %s." % (line if off else "%d points, and you roll %s from your next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)])
		if act.is_empty() and Rules.fed_this_turn(s, s.turn):
			detail = "Buy a die: " + Rules.FED_NO_BUY
		slots.append(_token("buy", "Buy a die", _cost_words("buy"), "off" if off else "on", _on_buy, "Buy a die · " + line, detail))
		any = any or not off
	for b in slots:
		token_row.add_child(b)
	return any


## Whether an ability sleeps until abilities open (Stage 11d1: round 1 is roll and buy only): every ability but an
## always-on one, and Slow Drip of those (Tribute counts from round 1).
static func _sleeps(key: String) -> bool:
	return not Sins.PASSIVE.has(key) or key == "drip"


## Round 1 (Stage 11d2; Ben's card "Round 1: B, one plate across both ability slots ("Wrath awakens in round 2"), with
## the two hint lines as mocked", build/main_screen/stage11c/mockups/lock_*.png): while abilities sleep, the Sin's two
## ability slots are one plate, unless one of its two is live (Greed's Tribute counts from round 1: its tokens stay as
## they are; a question for Ben in build/main_screen/handoff_stage_11d2.md).
func _asleep_plate(i: int) -> bool:
	if Rules.awake(s) or not Sins.INFO.has(s.seats[i].sin):
		return false
	for tk in ["t1", "t2"]:
		if not _sleeps(str(Sins.INFO[s.seats[i].sin][tk].key)):
			return false
	return true


## The round-1 plate: the kit's rimless wood (not a button, as an "Always on" token), "WRATH AWAKENS" in gold label ink
## over "IN ROUND 2" warm muted, Cinzel Bold 13, as wide as the two slots it takes and the gap between them.
func _awake_plate(i: int) -> Button:
	var round_n := int(s.cfg.abilities_round)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# two slots and their gap against one slot (Buy a die): the row is three slots px(8) apart, in the row's own pixels
	var gap: float = px(8)
	var one: float = (lay.tokens.size.x * pt_k - 2.0 * gap) / 3.0
	b.size_flags_stretch_ratio = (2.0 * one + gap) / one
	b.custom_minimum_size = Vector2(0, lay.tokens.size.y * pt_k)
	Kit.button(b, "inset_wood", lay.tokens.size.y * pt_k, null, false, true)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var name := sin_name(i)
	for pair in [["%s AWAKENS" % name.to_upper(), Kit.ink("label")], ["IN ROUND %d" % round_n, MUTED]]:
		var l := _cinzel_label(pair[0], 13, pair[1], true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	b.gui_input.connect(_on_token_input.bind("asleep"))
	b.set_meta("key", "asleep")
	b.set_meta("words", "%s awakens in round %d" % [name, round_n])
	b.set_meta("detail", Rules.asleep_text(s.cfg))
	b.set_meta("token", "passive")
	btn["asleep"] = b
	return b


## Stage 10b4, quick win 3 (Ben's card "Flash and say why (Rec.)"): when one of the turn player's Vengeful Strike, Lethargic
## Aura, Superiority or Voracious Bite goes Free or back to its cost within their turn, its token pulses (once the roll
## has landed; not while motion is held) and the hint says why (cost_line).
func _cost_change(key: String, tok: Button) -> void:
	if not Rules.FREE_KEYS.has(key) or s.seats[s.turn].purgatory:
		return   # in Purgatory no ability can be used: its cost says nothing (the hint is Purgatory's)
	var free := Rules.free_attack(s, s.turn, key)
	if cost_seen.get("turn", -1) != s.turn_count:
		cost_seen = {"turn": s.turn_count}
	var was = cost_seen.get(key)
	cost_seen[key] = free
	if was == null or was == free:
		return
	cost_line = free_why(key)
	tok.set_meta("cost_flash", true)
	if free and not was:
		# Stage 11d3 (Ben's card "Only on a change (Rec.)"): paid to free: the gold glow with embers, FREE ATTACKS over why
		cost_line = free_line(key)
		free_head = true
		free_key = key
		if animate:
			_free_glow(tok)
		return
	if motion_held():
		return
	var tw := tok.create_tween()
	tw.tween_interval(maxf(0.0, reveal_at))
	for k in 2:
		tw.tween_property(tok, "self_modulate", Color(1.6, 1.4, 1.0), COST_FLASH_S / 2.0)
		tw.tween_property(tok, "self_modulate", Color.WHITE, COST_FLASH_S / 2.0)


## Why a free attack costs what it does now, for the turn player: "Free: the final round.", "Free: within 150 of the
## leader.", or its cost and why it is not free.
func free_why(key: String) -> String:
	# session 11 (review_s10, b02): the short name, as the hint's free line says it (free_line), and a tie for the most
	# points said as a tie: a tied player is a leader in the rules, but no plate wears the crown on a tie
	var name: String = SHORT.get(key, Sins.ability_name(key))
	if Rules.free_attack(s, s.turn, key):
		if Rules.final_leader(s) >= 0:
			return "%s is free: it is the final round." % name
		return "%s is free: you are within %d of the leader." % [name, int(s.cfg.get("free_gap", 150))]
	var top := 0
	var at_top := 0
	for q in s.seats:
		top = maxi(top, q.points)
	for q in s.seats:
		at_top += 1 if q.points == top else 0
	var why := "you are more than %d behind the leader" % int(s.cfg.get("free_gap", 150))
	if s.seats[s.turn].points >= top:
		why = "you are tied for the lead" if at_top > 1 else "you lead"
	return "%s costs %d again: %s." % [name, Sins.cost(s.cfg, key), why]


## 0.38.0c (audit row 19): why an attack is free now, for the turn player ("" when it is not): the armed hint's tail.
func free_reason(key: String) -> String:
	if not Rules.FREE_KEYS.has(key) or not Rules.free_attack(s, s.turn, key):
		return ""
	if Rules.final_leader(s) >= 0:
		return "Free: it is the final round."
	return "Free: you are within %d of the leader." % int(s.cfg.get("free_gap", 150))


## A token's cost: Free, or its points now.
func _cost_words(key: String) -> String:
	if key == "buy":
		return "%d points" % int(s.cfg.die_cost)
	if Sins.tier(key) == 2:
		var c: int = Rules.cost_now(s, s.turn, key)
		return "Free" if c == 0 else "%d points" % c
	return "Free"


## A token: the name over the cost (Cinzel Bold 13), on a kit piece. States: on, off (dimmed, a tap says why), armed
## (the gold pill, gold words), cancel, passive (always on: a rimless inset). A long press puts its detail in the hint.
func _token(key: String, name: String, sub: String, state: String, then: Callable, words: String, detail: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, lay.tokens.size.y * pt_k)
	b.disabled = ["off", "passive"].has(state)   # an armed token can be tapped: it backs out
	var name_col := BONE
	var sub_col := MUTED
	# the kit (ui/kit.gd): pewter for every token, the gold pill for the armed one, a rimless inset for "Always on"
	var piece := "pill_pewter"
	match state:
		"armed", "confirm":
			piece = "pill_gold"
			name_col = GOLD
			sub_col = GOLD
		"passive":
			piece = "inset_wood"
			name_col = MUTED
	if state == "passive":
		# 0.38.0c (audit row 13): "Always on" is a seat tag's slim wood in a thin muted rim, filling its slot as the pewter
		# tokens beside it do (it sat smaller and rimless inside its slot, out of line with the row)
		Kit.button(b, piece, lay.tokens.size.y * pt_k, Color(Kit.MUTED, 0.8), false, true, Kit.SLIM_STRIP * pt_k)
	else:
		Kit.button(b, piece, lay.tokens.size.y * pt_k, null, false, true)   # an off token dims whole (below)
	if state == "off":
		b.modulate = Color(1, 1, 1, 0.45)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	b.set_meta("lettering", v)   # 0.38.0d part 6: the words a pop paid with this token dims (_token_dim_at)
	var n := _cinzel_label(name, 13, name_col, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(n)
	if sub != "":
		var l := _cinzel_label(sub, 13, sub_col, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	if then.is_valid():
		b.pressed.connect(_on_token_pressed.bind(then))
	b.gui_input.connect(_on_token_input.bind(key))
	b.set_meta("key", key)
	b.set_meta("words", words)
	b.set_meta("detail", detail)
	b.set_meta("token", state)
	btn[key] = b
	return b


## A tap on a token: its action, unless the press was a long one (that showed the detail).
func _on_token_pressed(then: Callable) -> void:
	if long_done:
		long_done = false
		return
	then.call()


## Long press on any token, and a tap on a dimmed one: the detail or the reason in the hint.
func _on_token_input(ev: InputEvent, key: String) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		press_key = key
		long_done = false
		_after(0.45, _token_long.bind(key))
	else:
		if press_key == key and not long_done and btn.has(key) and is_instance_valid(btn[key]) and btn[key].disabled:
			token_tell(key)
		press_key = ""


func _token_long(key: String) -> void:
	if press_key == key and not long_done:
		long_done = true
		token_tell(key)


## Puts a token's detail (what it does, or why it is off) in the hint line, until the next redraw.
func token_tell(key: String) -> void:
	if not btn.has(key) or title == null or not is_instance_valid(title):
		return
	title.text = str(btn[key].get_meta("detail", ""))
	title.add_theme_color_override("font_color", BONE)
	_hint_two_lines()


## The bottom button (v2): the turn's action; none while an armed ability waits for a window, a choice or a confirm.
func _bottom_v2() -> Control:
	var p = s.seats[s.turn]
	var k := act_key() if not act.is_empty() and act.by == s.turn else ""
	if s.phase == Rules.FATE:
		if k == "hubris":
			var bar := Rules.hubris_target(s)
			var b := _primary_v2("roll", "Roll with Hubris", _on_roll)
			b.set_meta("words", "Roll with Hubris · Beat %d: about %d%%. Win: +%d. Lose: 0." % [bar, hubris_odds(p.dice, bar, p.lethargic), int(s.cfg.hubris_win_add)])
			return b
		if k == "glance":
			var gp := Rules.glance_pick(s, s.turn)
			var g: String = "One die shows %d, from %s %d." % [Rules.glance_face(s, s.turn, s.seats[gp[0]].last_roll[gp[1]]), poss_to(gp[0]), s.seats[gp[0]].last_roll[gp[1]]] if not gp.is_empty() else ""
			var b2 := _primary_v2("roll", "Roll with Glance", _on_roll)
			b2.set_meta("words", "Roll with Glance · " + g)
			return b2
		if not act.is_empty():
			return _confirm_primary()
		var n: int = p.dice - (1 if p.glance > 0 else 0)
		return _primary_v2("roll", ("Roll to escape" if p.purgatory else "Roll %s" % dice_text(n)) + (" + copied %d" % p.glance if p.glance > 0 else ""), _on_roll)
	if not act.is_empty():
		return _confirm_primary()
	if s.phase == Rules.SWAP:
		return _primary_v2("settle", "Score the roll", _on_settle)
	return _primary_v2("pass", "End turn", _on_pass)


## Feast, Superiority and a Grasp copy of Feast or Slow Drip, armed: the bottom button confirms, as Roll with Hubris does
## ("Feast: lose the 4, +90"). null for any other armed ability (it waits for a window or a choice).
func _confirm_primary() -> Button:
	if act.is_empty() or act.by != s.turn:
		return null
	var k := act_key()
	var words := ""
	# 0.38.0c (audit row 7): a Grasp copy says its net gain, Grasp's cost taken off ("Feast: lose the 4, +50 after Grasp")
	var grasp: int = Rules.cost_now(s, s.turn, "grasp") if act.key == "grasp" else 0
	var after: String = " after Grasp" if grasp > 0 else ""
	match k:
		"feast":
			var j := _feast_die(s.turn)
			if j < 0:
				return null
			# fix round R2 (Ben's card, 2026-12-14): a Grasp copy drops "Feast:" (the FEAST label line above says it), so the
			# label and Cancel stay inside the board's frame: "Lose the 4, +50 after Grasp"
			if grasp > 0:
				words = "Lose the %d, %s%s" % [s.seats[s.turn].last_roll[j], _signed_line(int(s.cfg.feast_gain) - grasp), after]
			else:
				words = "Lose the %d, %s" % [s.seats[s.turn].last_roll[j], _signed_line(int(s.cfg.feast_gain))]   # 0.38.0d (D24): FEAST is the label above
		"superiority":
			var c: int = Rules.cost_now(s, s.turn, "superiority")
			words = "Superiority: free" if c == 0 else "Superiority: −%d" % c
		"drip":
			words = "Slow Drip: %s%s" % [_signed_line(int(s.cfg.drip_gain) - grasp), after]
		_:
			return null
	var b := _primary_v2("confirm", words, _on_confirm)
	b.set_meta("words", words)
	_fit_words(b, 20)
	return b


## Words on the bottom button that may be long: their size steps down to fit the button (never under 13).
func _fit_words(b: Button, pts: float) -> void:
	if lay.has("bottom"):
		_fit_name(b, pts, frame_words_px(lay.bottom.size.x * pt_k, lay.bottom.size.y * pt_k), true)


## 0.38.0b fault 11: the pixels a gold frame's words may take: the wood between its fleur ends less FRAME_CLEAR points
## each side ("Roll with Hubris" filled the wood and sat about 5 pt from the rim on every phone); a longer label steps
## down a size sooner. w_px, h_px: the frame's size in pixels. Used by the bottom button and the Hubris card's Roll.
const FRAME_CLEAR := 8.0
const CARD_CLEAR_MIN := 5.0   # fix round R2: a band card's gold label at its least size, beside Cancel (Ben's 5 pt)


func frame_words_px(w_px: float, h_px: float) -> float:
	return w_px - 2.0 * Kit.wood("frame_gold", h_px) - 2.0 * px(FRAME_CLEAR)


## The bottom button's look: the kit's gold frame with the shine, gold words in Cinzel Bold 20 (stepped down to fit).
func _primary_v2(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(20))
	_kit_primary(b, lay.bottom.size.y * pt_k)
	_fit_words(b, 20)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## The card on the table, in its band (never over the pot, the score, the line or the dice): Strike's or Deal's two
## choices, written for the player who chooses, or Jealous Grasp's copies; in the chooser's seat colour, as wide as
## what is on it. card_hint: the hint while it is up (what happened, not the choice again). null when neither is up.
var card_hint := ""


func _table_card() -> Control:
	card_hint = ""
	if act.is_empty() or view != "turn":
		return null
	var a: Dictionary = act.args
	var k := act_key()
	var who_i := -1
	var head := ""
	var items: Array = []   # [key, name, sub, off, then, words, (the widest sub a name could make)]
	var head_px: float = _cinzel_w("MMMMMMMM", 13) + 2.0   # the head's one fixed width: the widest 8-letter name's at 13
	if act.key == "grasp" and not a.has("key") and act.by == s.turn:
		var opts := _grasp_options()
		if opts.size() < 2:
			return null
		who_i = -2
		head = _armed_title("grasp") + " · COPY"
		for x in opts:
			items.append(["copy_" + x, SHORT.get(x, x), "", false, _on_grasp_key.bind(x), "Copy %s · %s" % [SHORT.get(x, x), _row_out(x)]])
		var c: int = Rules.cost_now(s, s.turn, "grasp")
		# 0.38.0c (audit row 16): what to do first
		card_hint = "Tap an ability to copy.%s It works as it does for its owner." % ((" It costs %d." % c) if c > 0 else "")
	elif ["strike", "deal"].has(k) and a.has("target") and not a.has("choice"):
		who_i = a.target
		head = seat_name(who_i)
		var no_points := Rules.block(s, act.key, act_args({"choice": "points"}))
		var no_die := Rules.block(s, act.key, act_args({"choice": "die"}))
		var loss: int = int(s.cfg.strike_loss) if k == "strike" else int(s.cfg.deal_pay)
		var pn: String = ("Lose %d" if k == "strike" else "Pay %d") % loss
		# Stage 7f (Ben's card 3, "Clearer second lines"): the words are the card's, exactly. Strike: "Lose 50" with no
		# second line, and "Lend a die" over "for P3's next 2 turns"; Cut a Deal: "Pay 50" with no second line, and
		# "Lend a die" over "for P1's next turn". The seat named is the one whose turns the die is lent for, the player
		# using the ability (the rules: "lend you a die for your next 2 turns"), by its tag (seat_tag: Pn, or a typed
		# name's 3 letters). Kept from Stage 7e (Ben's cards C1 and C3): the card is in the band on every table, the
		# score and its line in view; the chooser's name over their tag when the name does not fit.
		var n: int = int(s.cfg[k + "_rounds"])
		var ps: String = "" if no_points == "" else _short(k, no_points)
		# the die line, and the widest one a tag could make (3 letters): the buttons are as wide as that, so a name
		# never moves a button (Ben, 2026-11-29)
		var ds: Array = [loan_words(n, seat_tag(act.by) + "’s"), loan_words(n, "MMM’s")] if no_die == "" else ["2 dice left", "2 dice left"]
		var band_px: float = px(lay.card.size.x)
		var tag_px: float = _cinzel_w("MMM", 13) + 2.0
		var pick := [seat_tag(who_i), tag_px]
		var found := false
		for hd in [[seat_name(who_i), head_px], [seat_tag(who_i), tag_px]]:
			if not found and _card_w(hd[1], [[pn, ps], ["Lend a die", ds[1]]]) <= band_px:
				pick = hd
				found = true
		head = seat_name(who_i)   # Stage 12f: the label line has the band's width: the name, never the tag
		head_px = pick[1]
		items.append(["choose_points", pn, ps, no_points != "", _on_choice.bind("points"), pn + (" · " + ps if ps != "" else "")])
		items.append(["choose_die", "Lend a die", ds[0], no_die != "", _on_choice.bind("die"), "Lend a die · " + ds[0], ds[1]])
		card_hint = "%s used %s on %s." % [name_to(act.by, true), Sins.ability_name(act.key), name_to(who_i)]
	elif k == "bite" and act.by == s.turn and not a.has("target"):
		# Stage 12f (Ben's card "Big card for these (Rec.)": only Bite uses band tiles): one tile a player it can take
		# from, the whole tile the Pick (tag and points over "Take n"); a player it cannot reach has no tile
		who_i = -2
		head = _armed_title(k)
		for i in _bite_seats():
			var tw := Rules.bite_steal_for(s, act.by, i)
			items.append(["pick%d" % i, "%s · %d" % [seat_tag(i), s.seats[i].points], "Steal %d" % tw, false, _on_target.bind(i), "%s · Steal %d" % [seat_tag(i), tw], "", i])
	elif act.by == s.turn and (["feast", "superiority", "drip"].has(k) or (k == "glance" and s.phase == Rules.FATE)):
		# Stage 12f (Ben's card "18 pt, band cards, 'Continue' (Rec.)"): the confirm on a small band card, with Cancel
		who_i = -2
		head = _armed_title(k)
		var gold: Button = _bottom_v2() if k == "glance" else _confirm_primary()
		if gold == null:
			return null
		items.append(["gold", gold])
	else:
		return null
	var col: Color = SEAT_COLORS[who_i] if who_i >= 0 else Kit.ink("label")
	var band: Rect2 = _band_rect()
	var card := VBoxContainer.new()
	card.set_meta("table_card", true)
	card.set_meta("band_card", k)
	card.add_theme_constant_override("separation", px(BAND_GAP))
	card.alignment = BoxContainer.ALIGNMENT_BEGIN
	# the label line: who chooses, in their seat color, or the ability's name in gold label ink (Cinzel Bold 13)
	var label: String = ("You are choosing" if who_i == lone_human() else "%s is choosing" % head) if who_i >= 0 else head   # Stage 13b: the one human is "you"
	var hl := _cinzel_label(label, 13, col, true)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hl.custom_minimum_size = Vector2(0, BAND_LABEL_H * pt_k)
	hl.clip_text = true
	hl.set_meta("band_label", true)
	_fit_name(hl, 13, px(band.size.x))
	if band.size.y >= BAND_LABEL_H + BAND_GAP + CARD_H:
		card.add_child(hl)
	elif lay.roomy:   # a tight table (the SE's, not a supported size) drops it: its band is the tiles' row (_tight_frames)
		push_error("the band card’s label line does not fit above its tiles (%.1f pt of %.1f)" % [band.size.y, BAND_LABEL_H + BAND_GAP + CARD_H])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(row)
	var tiles: Array = items.filter(func(it): return str(it[0]) != "gold")
	var cancel_w: float = _band_cancel_w()
	# a choice's and a copy's tiles are as wide as their words: where they, Cancel and the 8 pt gaps are wider than the
	# band (Strike's choice on the SE: 333 of 323), the gaps close to 4 and Cancel keeps 12 pt around its word
	if k != "bite" and not tiles.is_empty():
		var tw_px: float = 0.0
		for it in tiles:
			tw_px += _card_button_w(it[1], it[6] if it.size() > 6 and str(it[6]) != "" else it[2])
		if tw_px + cancel_w + px(8.0 * tiles.size()) > px(band.size.x):
			row.add_theme_constant_override("separation", px(4))
			cancel_w = ceilf(_cinzel_w("Cancel", 13) + px(12))
			if tw_px + cancel_w + px(4.0 * tiles.size()) > px(band.size.x) + 0.5:
				push_error("the band card’s tiles and Cancel are wider than the band (%.1f pt of %.1f)" % [(tw_px + cancel_w) / pt_k + 4.0 * tiles.size(), band.size.x])
	# 0.38.0d (D25): one size for the tiles and Cancel where the band holds them all at the widest one's width
	var same_w: float = 0.0
	if k != "bite" and not tiles.is_empty():
		var widest: float = cancel_w
		for it in tiles:
			widest = maxf(widest, _card_button_w(it[1], it[6] if it.size() > 6 and str(it[6]) != "" else it[2]))
		if widest * (tiles.size() + 1) + float(row.get_theme_constant("separation")) * tiles.size() <= px(band.size.x):
			same_w = widest
			cancel_w = widest
	card.set_meta("same_w", same_w)
	# Bite's tiles share the width left by Cancel
	var even_w: float = 0.0
	if k == "bite" and not tiles.is_empty():
		even_w = (band.size.x - cancel_w / pt_k - 8.0 * tiles.size()) / tiles.size()
	for it in items:
		if str(it[0]) == "gold":
			var g: Button = it[1]
			g.custom_minimum_size = Vector2(0, CARD_H * pt_k)
			g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			Kit.button(g, "frame_gold", CARD_H * pt_k)
			# fix round R2 (Ben's card, 2026-12-14: the label at least 5 pt clear of its fleurs): stepped down for FRAME_CLEAR,
			# and at the least size it must keep CARD_CLEAR_MIN, else it widens the button past the band and pushes Cancel out
			# of the board's frame (c73): said loudly, never silently
			var room_px: float = frame_words_px(px(band.size.x - 8.0) - cancel_w, CARD_H * pt_k)
			if not _fit_name(g, 16, room_px, true) and _cinzel_w(g.text, 13) > room_px + 2.0 * px(FRAME_CLEAR - CARD_CLEAR_MIN):
				push_error("the band card’s gold label ‘%s’ is under %.0f pt from its fleurs beside Cancel at 13 pt" % [g.text, CARD_CLEAR_MIN])
			row.add_child(g)
			continue
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = it[3]
		var tcol: Color = SEAT_COLORS[int(it[7])] if it.size() > 7 else col
		var w: float = px(even_w) if even_w > 0.0 else (same_w if same_w > 0.0 else _card_button_w(it[1], it[6] if it.size() > 6 and str(it[6]) != "" else it[2]))
		b.custom_minimum_size = Vector2(w, CARD_H * pt_k)
		Kit.button(b, "inset_wood", CARD_H * pt_k, LINE2 if it[3] else tcol, false, true, Kit.SLIM_STRIP * pt_k)   # a thin rim in the seat's color
		if it[3]:
			b.modulate = Color(1, 1, 1, 0.45)
		var bv := VBoxContainer.new()
		bv.set_anchors_preset(Control.PRESET_FULL_RECT)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", 0)
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bv)
		var top_words: String = it[1]
		if even_w > 0.0 and _cinzel_w(top_words, 13) > w - px(12):
			top_words = seat_tag(int(it[7]))   # a long tag and points: the tag alone
		var nl := _cinzel_label(top_words, 13, tcol if it.size() > 7 else Kit.ink("ability"), true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(nl)
		if str(it[2]) != "":
			var l := _garamond_label(it[2], 16, BONE if it.size() > 7 else MUTED)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(l)
		b.pressed.connect(it[4])
		b.set_meta("key", it[0])
		b.set_meta("words", it[5])
		btn[it[0]] = b
		row.add_child(b)
	if cpu_turn() and person_choosing():
		return card   # Stage 13b: the CPU's Strike or Cut a Deal: Cancel is the attacker's, not the person's who answers
	var cancel := _pb_button("back", "Cancel", _on_back, "outline", CARD_H)
	cancel.add_theme_font_size_override("font_size", fpx(13))
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cancel.custom_minimum_size.x = cancel_w
	cancel.set_meta("words", "Cancel")
	row.add_child(cancel)
	return card


## Stage 12f: the band card's frame, layout points on the page: across the felt BAND_CARD_IN in from its inner edge, a
## label line, its gap and a row of tiles tall at most. Stage 12g: centered in the band between the score bar and the
## dice, BAND_DICE_GAP clear of both, the label line dropped first where the band is shorter.
func _band_rect() -> Rect2:
	var tbl: Rect2 = lay.table
	var x0: float = RIM_PT + BAND_CARD_IN if lay.roomy else lay.t_band.position.x   # a tight table: its band as it is
	var mid: Rect2 = lay.t_mid
	var room: float = mid.size.y - 2.0 * BAND_DICE_GAP
	var h: float = maxf(minf(BAND_LABEL_H + BAND_GAP + CARD_H, room), CARD_H)
	return Rect2(tbl.position + Vector2(x0, mid.get_center().y - h / 2.0), Vector2(tbl.size.x - 2.0 * x0, h))


## Stage 12g: where Hubris's card and the target cards start (page points): BAND_DICE_GAP under the score bar, so the bar
## stays in view over them. On a tight table (the SE's, not a supported size) the bar's own top: under it a target card of
## three rows does not fit (188 pt of 147), and the call after 12f was that the SE's big card may start higher.
func _under_bar() -> float:
	if not lay.roomy:
		return lay.table.position.y + (lay.t_bar as Rect2).position.y
	return lay.table.position.y + (lay.t_bar as Rect2).end.y + BAND_DICE_GAP


## Cancel's width on a band card (pixels): its word at 13 with room for the pill's ends, never under 64 points.
func _band_cancel_w() -> float:
	return ceilf(maxf(_cinzel_w("Cancel", 13) + px(20), px(64)))


## An armed ability's name on a card, with its cost now or FREE ("VORACIOUS BITE · FREE").
func _armed_title(k: String) -> String:
	var cost: int = 0 if act.key == "grasp" else Rules.cost_now(s, act.by, act.key)
	var t: String = Sins.ability_name(k).to_upper()
	# the confirm cards (Feast, Superiority, Slow Drip) say the price on their gold button ("Superiority: free"), so
	# their label is the name alone (0.38.0b fault 9: "SUPERIORITY · FREE" sat over "Superiority: free")
	if ["feast", "superiority", "drip"].has(k):
		return t
	if cost > 0:
		t += " · %d" % cost
	elif Rules.free_attack(s, act.by, act.key):
		t += " · FREE"
	return t


## The players Bite can take from now (its tiles).
func _bite_seats() -> Array:
	var out := []
	for i in s.seats.size():
		if _arm_info(i).get("target", false):
			out.append(i)
	return out


const BAND_CARD_IN := 6.0    # Stage 12f: a band card's sides this far in from the felt's inner edge
const BAND_LABEL_H := 16.0   # its label line (Cinzel Bold 13)
const BAND_GAP := 4.0        # between the label line and the tiles


## A choice button's width on the band card (pixels): its name or its second line, whichever is wider, with room for its
## rim, and never under 64 points.
func _card_button_w(name_w: String, sub: String) -> float:
	var w: float = maxf(cinzel_bold.get_string_size(name_w, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x, garamond.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x if sub != "" else 0.0)
	return ceilf(maxf(w + px(20), px(64)))


## The band card's width (pixels) with this head width and these buttons ([name, second line] each).
func _card_w(head_w: float, buttons: Array) -> float:
	var w: float = head_w
	for b in buttons:
		w += px(8) + _card_button_w(b[0], b[1])
	return w


## Puts the card in the table's band, as wide as what is on it (at most the band), centred.
func _place_card(ui: Control, card: Control) -> void:
	_put(ui, card, _band_rect())   # Stage 12f: across the band, its label over its tiles


## The one phrase for how long a lent die stays: "for your next 2 turns", "for their next turn" (the cards' words).
func loan_words(n: int, whose := "your") -> String:
	return "for %s next turn" % whose if n == 1 else "for %s next %d turns" % [whose, n]


## Layout points to viewport units on the turn screen (the tests measure with it).
func pt(n: float) -> float:
	return n * pt_k


## Outlined or filled shapes drawn under a node, by kind (the tests and the captures count them): die, plate, box (every
## other rounded rectangle or painted kit piece: tokens, buttons, strips, the table, cards), dashed (a die waiting), arch (a
## window's drawn outline). rounded_rects: die + plate + box + dashed.
func shape_counts(root: Node) -> Dictionary:
	var out := {"die": 0, "plate": 0, "box": 0, "dashed": 0, "arch": 0}   # 0.38.0d part 8: no circles (the info mark, the last, is gone)
	for c in root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		if c is _Dashed:
			out.dashed += 1
			continue
		if c is _Arch:
			if c.outline_only and c.width > 0.0 and c.edge.a > 0.0:
				out.arch += 1
			continue
		if c.has_meta("surface_art"):
			out.box += 1   # the table's drawn felt and rim: still the one rounded rectangle the table is (docs/layout-v2.md)
			continue
		if c is Panel and c.has_meta("face") and c.has_meta("pips") and c.get_meta("pips") is _Face:
			out.die += 1   # a painted die is one die, ringed or not (its ring is its own outline: docs/layout-v2.md)
			continue
		var sb = null
		if c is Button:
			sb = c.get_theme_stylebox("disabled" if c.disabled else "normal")
		elif c is Panel or c is PanelContainer:
			sb = c.get_theme_stylebox("panel")
		elif c is Label:
			sb = c.get_theme_stylebox("normal")   # Stage 12g: the hint's strip is its label's own stylebox
		if sb is Kit.Piece:
			# a painted piece is the one box it takes the place of (docs/layout-v2.md)
			if c.has_meta("leader"):
				out.plate += 1
			else:
				out.box += 1
		elif sb is StyleBoxFlat and sb.corner_radius_top_left > 0 and (sb.bg_color.a > 0.01 or (sb.border_width_left > 0 and sb.border_color.a > 0.01)):
			if c.has_meta("face"):
				out.die += 1
			elif c.has_meta("leader"):
				out.plate += 1
			else:
				out.box += 1
	out.rounded_rects = out.die + out.plate + out.box + out.dashed
	return out


# ---- layout v2, Phase B: every other page (docs/layout-v2.md): the pass page, the win screen, the Sin card, setup,
# the Sin pick, the log, the confirm, the Menu, Test notes and the title. Each is built again at
# every redraw, in layout points, in one column at most 430 wide; buttons 52 tall (44 for small ones).

var news: Array = []            # a seat: what happened to them since their last turn (the pass page shows the last 3)
var copy_words := "Copy log"    # the log card's copy button
var confirm_words := ["", "", "", "Keep playing", "danger"]   # the confirm card: title, words, the go-on button, the other button, the go-on button's kind
var sin_show: Array = []        # the Sin card: title, sin, words
# Stage 10d: layout A's cards
var seat_card: Control          # a portrait tapped, nothing armed: that player now, since their last turn, their Sin card
var seat_show := -1             # ... whose
var seat_words := ""            # its words as shown, joined (the tests read it)
var ledger_card: Control        # TOTAL tapped: the turn explained line by line
var ledger_words := ""          # its rows as shown, " | " between (the tests read it)
var ledger_scroll: ScrollContainer   # its rows, scrolling inside the felt when they are longer than it
var card_up := false           # Stage 12f: a card is up on the turn page (its buttons only, and the Menu, take taps)
var card_layer: Control         # Stage 12f: the layer the cards and their blocker sit on, over the controls
const CARD_UNDER_DIM := 0.45    # Stage 12f: what is under a card up is drawn at this opacity (an off token's own)


## Stage 12f (Ben's decision for 12f: every card holds its own buttons; while a card is up everything under it dims and
## takes no tap, the Menu stays live, and a tap outside the card does nothing): the blocker, under the card on its layer.
func _card_block() -> void:
	var bl := _CardBlock.new()
	bl.name = "card_block"
	bl.set_meta("card_block", true)
	# Stage 13b: under a CPU's own card the seat windows stay live for the seat card; ui/cpu_play.gd takes every other
	# tap there (and the card's own buttons are off, _cpu_dim)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE if cpu_turn() and not person_acting() else Control.MOUSE_FILTER_STOP
	bl.set_anchors_preset(Control.PRESET_FULL_RECT)
	if help_btn != null and is_instance_valid(help_btn):
		bl.hole = Rect2(help_btn.position, help_btn.size)   # the Menu: on the controls layer, which has the same origin
	card_layer.add_child(bl)
	card_layer.move_child(bl, 0)


## Takes every tap on the page but over the hole (the Menu): the engine asks _has_point before it gives a Control a tap.
class _CardBlock extends Control:
	var hole := Rect2()
	func _has_point(p: Vector2) -> bool:
		return not hole.has_point(p)


var felt_card: Control          # the card on the felt now: the target card or the Hubris card (null for none)
var felt_seen := ""             # the moment the felt card shown last was for ("" for none): the same moment does not move again
var felt_words: Array = []      # its title, sentence and lines (the tests read them)
var felt_marks: Control         # the Hubris card's ten marks
var felt_rich: Array = []       # the Hubris card's three sentences with emphasis (RichTextLabel; the tests read their BBCode)
var target_rows: Array = []     # the target card's rows: {seat, words, node}
var felt_target := false        # the target card is up: the strips show each seat's status (the card holds what firing does)


## A line for this seat's pass page and seat card: {by (the seat it came from, -1 for none), you (the pass page's words,
## second person), they (the seat card's, third person: Ben's card "Third person on the seat card (Rec.)"), change (the
## points or what it did: "-50", "Slowed"; "" for none)}. A plain String is the same words for both (older callers).
func _news(i: int, entry) -> void:
	if i < 0 or i >= news.size():
		return
	var e: Dictionary = entry if entry is Dictionary else {"by": -1, "you": str(entry), "they": str(entry), "change": ""}
	news[i].append(e)
	if news[i].size() > 6:
		news[i].pop_front()


## A news entry's words in one sentence, for the pass page (you) or the seat card (they): "Player 1 struck you: -50."
static func news_line(e, voice := "you") -> String:
	if not (e is Dictionary):
		return str(e)
	var w: String = str(e.get(voice, e.get("you", "")))
	var c: String = str(e.get("change", ""))
	if c != "":
		w += ": " + c
	return w if w.ends_with(".") else w + "."


## What an ability did to seat i, as a news entry: who did it and the verb, in both voices, and the change (the flash's
## words). The verb is the ability's; an ability with no verb here says its name ("Player 3's Feast").
func news_hit(by: int, k: String, r: Dictionary, i: int, change: String) -> Dictionary:
	var e := _news_hit(seat_name(by), k, r, i, change)
	e["by"] = by
	e["tag_you"] = _news_hit(seat_tag(by), k, r, i, change).you   # the pass page's rows: "P1 struck you"
	return e


func _news_hit(b: String, k: String, r: Dictionary, i: int, change: String) -> Dictionary:
	var verbs := {"strike": ["%s struck you", "%s struck them"], "deal": ["%s cut a deal with you", "%s cut a deal with them"],
		"bite": ["%s bit you", "%s bit them"], "aura": ["%s slowed you", "%s slowed them"],
		"whisper": ["%s swapped a die with you", "%s swapped a die with them"]}
	var you := "%s’s %s" % [b, SHORT.get(k, Sins.ability_name(k))]
	var they := you
	if k == "spark" and r.get("target", -1) == i:
		you = "%s sparked your %d" % [b, int(r.get("was", 0))]
		they = "%s sparked their %d" % [b, int(r.get("was", 0))]
	elif verbs.has(k) and r.get("target", -1) == i:
		you = verbs[k][0] % b
		they = verbs[k][1] % b
	# the change, without what the verb already says
	var bits: Array = []
	for part in change.split(" · ", false):
		if (k == "aura" and part == "slowed") or (k == "whisper" and part == "swapped"):
			continue
		if k == "spark" and part.contains("→"):
			bits.append("rerolled a %s" % part.get_slice("→", 1).strip_edges())
			continue
		bits.append(part)
	if k == "aura" and bits.is_empty():
		bits.append("Slowed")
	return {"you": you, "they": they, "change": " · ".join(bits)}


## Frees a card's content (its background and the title's moving parts stay).
func _pb_clear(card: Control) -> void:
	for c in card.get_children():
		if c.has_meta("bleed") or c.has_meta("keep"):
			continue
		card.remove_child(c)
		c.queue_free()


## The page's column: at most 430 wide, centred, from y (points) to 8 above the safe area's bottom.
func _pb_col(parent: Control, y := 6.0, gap := 12.0) -> VBoxContainer:
	var cw: float = minf(lay.w - 32.0, CONTROLS_MAX)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	_put(parent, v, Rect2((lay.w - cw) / 2.0, y, cw, lay.h - y - 8.0))
	return v


func _pb_width() -> float:
	return minf(lay.w - 32.0, CONTROLS_MAX)


func _pb_spacer(v: Control) -> void:
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)


## On a page set in CENTERED: a second spacer at this place in the column shares the free height with the one above
## the buttons, so what is between them sits centered; the candlelight follows the subject when the column lays it out
## (its rect-changed signal; no timing). A page name missing from CENTERED is an error, not a silent top-align.
func _even_gaps(root: Control, v: VBoxContainer, at: int, subject: Control, page: String) -> void:
	if not CENTERED.has(page):
		push_error("_even_gaps: page %s is not in CENTERED" % page)
		return
	if not CENTERED[page]:
		return
	v.set_meta("centered", true)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	v.move_child(sp, at)
	# only the page's own light moves: it is not rebuilt, so a card already over the page (setup, Test notes) keeps its
	# light as the one in front (page_glow; Stage 7f: a rebuild here took it over)
	subject.item_rect_changed.connect(func():
		if is_instance_valid(root) and is_instance_valid(subject) and subject.is_inside_tree():
			_move_light(root, Rect2((subject.global_position - root.global_position) / pt_k, subject.size / pt_k)))


## Moves the pool of the candlelight already behind this page onto spot (layout points), as _candlelight places it.
func _move_light(root: Control, spot: Rect2) -> void:
	if not spot.has_area():
		return
	for c in root.get_children():
		if c is _BoardLight and c.material is ShaderMaterial:
			c.set_meta("spot", spot)
			c.material.set_shader_parameter("center_px", spot.get_center() * pt_k + Vector2(safe_l, safe_t))
			c.material.set_shader_parameter("reach_px", spot.size * 0.5 * pt_k * BOARD_POOL_REACH)
			return
	push_error("_move_light: no candlelight behind the page to move")


const PB_LINE := 22.0   # a sentence's line on a page, points (Garamond 16), as the pages' own sums take it


## A title (Cinzel Bold) or a sentence (Garamond 16, wrapped).
## At 20 points or more it is a heading (Stage 7c): a page's or a card's title in gold leaf, or, given a color (a
## player's name), engraved in that color. Under 20 it is a label or a name in the color given, flat.
func _pb_title(words: String, col := BONE, pt := 20.0) -> Label:
	var l := _cinzel_label(words, pt, col, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if pt >= 20.0:
		Kit.gilt(l, not col.is_equal_approx(BONE))
	return l


## Stage 12b (Ben after 0.36.0: "Mostly text on cards. Some were left oriented"): a card's title, heading, sentence or
## single line is centered inside the card's inner edge (the label spans the column, so its ink is centered with it).
func _centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _pb_text(words: String, col := BONE) -> Label:
	var l := _garamond_label(words, 16, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return _wrap_even(l)


## 0.38.0b faults 5 and 6 and the rules-text wrap: a wrapped label whose lines are decided in layout points, with no
## lone word left on its last line. Each time its width changes the words are broken where a line fits both the
## iPhone's own type at the iPhone's scale (WRAP_REF_K pixels a point, the label's width in whole points) and this
## phone's own type at the label's own pixels: so the iPhone 17 (the same 393 points, its type a pixel smaller for its
## scale) breaks where the iPhone does, no phone's own wrap ever adds a line, and the lines fill the panel (0.38.0b's
## first take broke in 98% of the width, which gave Wrath's Vengeful Strike a fourth line). Then, if the last line is
## one word alone, one word of the line before comes down to it (_one_down); the lines above keep their fill (0.38.0e
## item 16, Ben's card "Fill lines normally (Recommended)": "a lone last word is avoided only by moving one word down,
## never a phrase"; it replaces the WRAP_LONE third, which moved whole phrases: "Not a / player in Purgatory."). Ben's
## card (2026-12-14, "Fill each phone"): the iPhone and iPhone 17 wrap alike, the Max phones may take fewer lines. The
## breaks are newlines in the text; autowrap stays on as the guard. A text set again by its maker is taken as the new
## words. U+00A0 (no_widow, D5's groups) never breaks.
const WRAP_REF_K := 3.0
## joins_only (the hint line, whose words the game and its tests read back): no newlines; its last two words are joined
## with U+00A0, so the phone fills its lines and never leaves the last word alone. (Until 0.38.0e the whole last line
## was joined: a near-full joined line pushed the CPU Grasp hint to three lines when the phone broke its first line one
## word earlier than the reference.)
func _wrap_even(l: Label, joins_only := false) -> Label:
	l.set_meta("wrap_joins", joins_only)
	l.set_meta("wrap_unit", pt_k if pt_on else size.x / float(LEVELS[level].u))   # pixels a point where it is made (as px)
	l.set_meta("wrap_words", l.text)
	l.set_meta("wrap_out", l.text)
	l.resized.connect(_rebreak.bind(l))
	l.minimum_size_changed.connect(_rebreak.bind(l))   # its text set again (the hint line is set after it is placed)
	return l


func _rebreak(l: Label) -> void:
	if not is_instance_valid(l) or l.size.x < 2.0:
		return
	if l.text != str(l.get_meta("wrap_out")):
		l.set_meta("wrap_words", l.text)   # set again by its maker
	var unit: float = l.get_meta("wrap_unit")
	var sb: StyleBox = l.get_theme_stylebox("normal")
	var inner: float = l.size.x - (sb.get_minimum_size().x if sb != null else 0.0)   # inside its own frame (the hint's strip)
	# the width in whole points: a label's pixels round its width by up to half a pixel, a few tenths of a point
	var fs: int = l.get_theme_font_size("font_size")
	var out: String = wrap_lines(str(l.get_meta("wrap_words")), l.get_theme_font("font"), fs / unit, roundf(inner / unit), bool(l.get_meta("wrap_joins", false)), fs, inner)
	l.set_meta("wrap_out", out)
	if out != l.text:
		l.text = out


## The words broken into lines for a width of wpt points at size_pt, as _wrap_even decides them (see there); with
## own_fs, each line also fits own_px pixels at the phone's own pixel size own_fs.
static func wrap_lines(words: String, f: Font, size_pt: float, wpt: float, joins := false, own_fs := 0, own_px := 0.0) -> String:
	if f == null or wpt <= 0.0:
		return words
	var fs: int = maxi(1, int(round(size_pt * WRAP_REF_K)))
	var room: float = wpt * WRAP_REF_K
	var paras: Array = []
	for para in words.split("\n"):
		var lines: Array = _greedy(para, f, fs, room, own_fs, own_px)
		if lines.size() >= 2:
			if joins:
				# the phone breaks a joined text itself: only its last two words are kept together, so the last is
				# never alone and every line before can still fill
				var at: int = para.rfind(" ")
				paras.append(para.substr(0, at) + "\u00A0" + para.substr(at + 1) if at > 0 else para)
				continue
			# a last line held together by U+00A0 (no_widow's join, a joined phrase) is two words or more, not a lone
			# word: _greedy splits on plain spaces only, so it must be looked for here too (session #14's flags: "brings
			# up / your choice card.", "left in / it.": Ben's card "Fix now (Recommended)")
			var last_line: String = str(lines[-1])
			if not last_line.contains(" ") and not last_line.contains("\u00A0"):
				lines = _one_down(lines, f, fs, room, own_fs, own_px)
		paras.append("\n".join(lines))
	return "\n".join(paras)


## The lone-word fix (0.38.0e item 16): the last word of the line before comes down to a last line of one word, if the
## two fit (room at fs, and own_room at own_fs); else the lines as they were. One word only, never a phrase.
static func _one_down(lines: Array, f: Font, fs: int, room: float, own_fs := 0, own_room := 0.0) -> Array:
	var above: PackedStringArray = str(lines[-2]).split(" ", false)
	if above.size() < 2:
		return lines
	var last: String = above[-1] + " " + str(lines[-1])
	if f.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		return lines
	if own_fs > 0 and f.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, own_fs).x > own_room:
		return lines
	var out: Array = lines.slice(0, lines.size() - 2)
	out.append(" ".join(above.slice(0, above.size() - 1)))
	out.append(last)
	return out


## Greedy lines: a word goes on the line while the line fits room at fs and, with own_fs, own_room at own_fs.
static func _greedy(para: String, f: Font, fs: int, room: float, own_fs := 0, own_room := 0.0) -> Array:
	var lines: Array = []
	var cur := ""
	for w in para.split(" ", false):
		var t: String = w if cur == "" else cur + " " + w
		var over: bool = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room
		if own_fs > 0:
			over = over or f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, own_fs).x > own_room
		if cur != "" and over:
			lines.append(cur)
			cur = w
		else:
			cur = t
	lines.append(cur)
	return lines


## A wrapped label given its width (layout points) where it is made (Stage 10d). A card placed on its own (not in a page's
## column) is never fitted again by a parent: a wrapped label with no width first reports one word a line, the panel grows
## to that height and never shrinks back. With its width set, its first height is its real one.
func _wpt(l: Label, wpt: float) -> Label:
	l.custom_minimum_size.x = px(wpt)
	return l


## A button, on a kit piece (ui/kit.gd): main (the gold frame with the shine: the one thing to press), outline (the
## pewter pill), chosen (a picked option: the pewter pill, lit), danger (the red pill). Off: the piece at 45%. Cinzel Bold 16.
func _pb_button(key: String, label: String, then: Callable, kind := "outline", h := 52.0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.custom_minimum_size = Vector2(0, h * pt_k)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(16))
	match kind:
		"main":
			_kit_primary(b, h * pt_k)
		"chosen":
			# lit, and a bone rim over the pewter: chosen by shape and light, not a shade lighter alone (Stage 7e, Ben's
			# card C3: the chosen player count was only a little lighter than the other two)
			Kit.button(b, "pill_pewter", h * pt_k, BONE, true)
			_kit_ink(b, BONE)
			_chosen_glow(b)   # Stage 13e session 2: every chosen control glows as the active seat's plate does
		"danger":
			Kit.button(b, "pill_danger", h * pt_k)
			_kit_ink(b, BONE)
		_:
			Kit.button(b, "pill_pewter", h * pt_k)
			_kit_ink(b, BONE)
	b.set_meta("kind", kind)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


func _pb_row(items: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", px(8))
	for c in items:
		r.add_child(c)
	return r


## A card in the middle of a dimmed screen (the Menu, the confirm, Test notes): returns its column.
func _pb_compact(parent: Control) -> VBoxContainer:
	var holder: Container = CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 0.38.0c (audit row 14: the Menu and the restart card left the tray's dice and NEW cut in half under their foot): on
	# the turn page a compact card stands over the felt's height and is at least as tall as it, so nothing on the felt
	# shows half under it; elsewhere it is centered on the screen. Across, it is always centered on the screen's width
	# (fix round R1: centered on the felt, which is narrower than the card, the CenterContainer grew to the right and the
	# card sat about 17 px right of center on every phone).
	# 0.38.0d part 4 (D28): the win and Draw page has no felt (its lay keeps the turn page's table rect, which put the
	# card across the win title)
	var won: bool = s != null and (s.winner >= 0 or not s.draw.is_empty())
	var on_felt: bool = view == "turn" and s != null and not won and page != null and is_instance_valid(page) and not main_menu.visible and lay.has("table")
	var tbl: Rect2 = lay.table if on_felt else Rect2()
	var over_win: bool = not on_felt and s != null and (s.winner >= 0 or not s.draw.is_empty()) and title != null and is_instance_valid(title) \
			and title.is_visible_in_tree() and page != null and is_instance_valid(page) and page.is_ancestor_of(title) and not main_menu.visible
	if over_win:
		# 0.38.0d (D28, e42b): on the win page the card hangs 12 under the win title, never across its letters
		holder.queue_free()   # a column instead: the card at its top, centered across (a CenterContainer centers it down too)
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder = col
		# the title sits in the page's column, which its container lays out later in the frame (on a redraw the title
		# is new and not yet placed): the card's column follows the title's rect whenever it is set, before it is drawn
		var hang := func() -> void:
			if not is_instance_valid(col) or not is_instance_valid(title) or not is_instance_valid(parent):
				return
			# 0.38.0d part 8 (D28, chat: "12 pt from the foot of the title's drawn letters to the card's drawn rim"): from
			# the title's glyph ink (_ink_rect; its line box held the font's descent) to the panel's metal (Kit.panel_metal:
			# the picture's clear rows and dark outline sit above it), not box to box
			if title.get_line_count() != 1:
				push_error("D28: the win title is on %d lines; the card hangs from its box" % title.get_line_count())
			var foot: float = (title.get_global_transform() * _ink_rect(title)).end.y if title.get_line_count() == 1 else title.get_global_rect().end.y
			var below: float = (foot - parent.get_global_rect().position.y) / pt_k + 12.0 - Kit.panel_metal(Vector2(INF, INF), pt_k) / pt_k
			_put(parent, col, Rect2(0, below, lay.w, maxf(0.0, lay.h - below)))
		hang.call()
		title.item_rect_changed.connect(hang)
	else:
		_put(parent, holder, Rect2(0, tbl.position.y, lay.w, tbl.size.y) if on_felt else Rect2(0, 0, lay.w, lay.h))
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	if on_felt:
		pc.custom_minimum_size = Vector2(0, (lay.table as Rect2).size.y * pt_k)
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # in the win page's column (D28): centered across
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(lay.w - 72.0, 360.0) * pt_k, 0)
	v.add_theme_constant_override("separation", px(10))
	if on_felt:
		v.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(v)
	return v


## The window art of a seat or a Sin, in its arch, not a button.
func _pb_art(sin: String, w: float) -> Control:
	var a := _Arch.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		a.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		a.fill = Color("2b2230")
	a.custom_minimum_size = Vector2(w, w / WINDOW_RATIO) * pt_k
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(a)
	return c


## The pass-the-phone page (Phase B): Menu; "Pass the phone to", the player's window, name and a line about them; what
## happened to them since their last turn (up to 3 lines); the one button, whole at every size.
func _page_pass(seat: int, sub: String, key: String, label: String, then: Callable, lines: Array = []) -> void:
	pt_on = true
	lay = _frames()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	help_btn = _pb_button("menu", "Menu", _on_menu, "outline", 44)
	help_btn.add_theme_font_size_override("font_size", fpx(13))
	_put(root, help_btn, Rect2(lay.w - 16.0 - 64.0, 6, 64, 44))   # 0.38.0d (D26): the table's Menu size (it was 72 wide)
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_pass): PASS THE PHONE TO in
	# gold leaf over a short gold rule, the big arched portrait in a gold edge with its glow, PLAYER n engraved in the
	# seat's color, "Sin · n points", then up to three since-your-last-turn lines in a framed panel; centered in the
	# free height (even_gaps), I'm Player n at the foot.
	var v := _pb_col(root, 58.0)
	title = _pb_title("Pass the phone to")
	title.uppercase = true
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", px(10))
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(title)
	var rule_c := CenterContainer.new()
	rule_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rule := _ledger_rule(Color(GOLD, 0.6), 1.0)
	rule.custom_minimum_size.x = px(PASS_RULE_W)
	rule_c.add_child(rule)
	head.add_child(rule_c)
	v.add_child(head)
	var news_h: float = _pass_news_h(lines)
	var fixed: float = 28.0 + 10.0 + 1.0 + 48.0 + 26.0 + (news_h + 12.0 if not lines.is_empty() else 0.0) + 52.0 + 12.0 * 5 + 2.0 * PASS_EDGE
	var art_h: float = clampf(lay.h - 66.0 - fixed - 20.0, 80.0, PASS_ART_MAX_H)
	var art_w: float = minf(art_h * WINDOW_RATIO, _pb_width() - 2.0 * PASS_EDGE)
	var art := _pass_portrait(s.seats[seat].sin, art_w)
	art.set_meta("subject", true)
	v.add_child(art)
	_page_bg(root, Rect2((lay.w - art_w) / 2.0, 58.0 + 40.0 + 12.0, art_w, art_w / WINDOW_RATIO))   # the candlelight, on the window
	var nm := _cinzel_label(seat_name(seat), 40, SEAT_COLORS[seat], true)
	nm.uppercase = true
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.gilt(nm, true)   # the player's name, engraved in their seat color
	_fit_name(nm, 40, _pb_width() * pt_k)
	v.add_child(nm)
	pass_name = nm
	text = _garamond_label(sub, 20, MUTED)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)
	if not lines.is_empty():
		v.add_child(_pass_news(lines))
	_pb_spacer(v)
	_even_gaps(root, v, 0, art, "pass")
	buttons = _pb_button(key, label, then, "main")
	_fit_name(buttons, 16, frame_words_px(_pb_width() * pt_k, 52.0 * pt_k), true)   # "I'm <name>" on the wood, between the fleur ends
	v.add_child(buttons)
	pt_on = false


const PASS_RULE_W := 120.0     # Stage 12j: the gold rule under PASS THE PHONE TO (the 12e mockup's)
const PASS_EDGE := 4.0         # the portrait's gold edge stands this far outside it
const PASS_ART_MAX_H := 300.0  # the portrait's tallest


## The pass page's portrait: the Sin's window in its arch with a gold edge and its glow PASS_EDGE outside it.
func _pass_portrait(sin: String, w: float) -> Control:
	var h: float = w / WINDOW_RATIO
	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(w + 2.0 * PASS_EDGE, h + 2.0 * PASS_EDGE) * pt_k
	var a := _Arch.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		a.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		a.fill = Color("2b2230")
	a.position = Vector2(PASS_EDGE, PASS_EDGE) * pt_k
	a.size = Vector2(w, h) * pt_k
	box.add_child(a)
	var edge := _Arch.new()
	edge.outline_only = true
	edge.edge = GOLD.darkened(0.15)
	edge.width = px(3)
	edge.glow = true
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.size = box.custom_minimum_size
	box.add_child(edge)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(box)
	return c


const PASS_ROW := 26.0   # a "since your last turn" row on the pass page, points (Garamond 16 since Stage 12j)


## The pass page's "since your last turn" (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the mockup
## build/main_screen/stage10c/mockups/iphone/pass.png): SINCE YOUR LAST TURN (a 13 label in gold ink), then a row a line,
## up to three: a dot in the color of the seat it came from, what happened in Garamond 20 ("P1 struck you"), and the
## change at the right (danger red for a loss, else bone). The column is as wide as the page's at most 300.
func _pass_news(lines: Array) -> Control:
	# Stage 12j: in a framed panel (the seat card's), each line in Garamond 16 ("you")
	var cw: float = minf(_pb_width(), PASS_NEWS_W)
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "inset_wood", Vector2(12.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	pc.set_meta("pass_news", true)
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = px(cw - 24.0)
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(v)
	var head := _cinzel_label("SINCE YOUR LAST TURN", 13, Kit.ink("label"), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	for e in lines:
		var d: Dictionary = e if e is Dictionary else {"by": -1, "you": str(e), "they": str(e), "change": ""}
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = px(PASS_ROW)
		row.add_theme_constant_override("separation", px(8))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var by: int = int(d.get("by", -1))
		var dot := _garamond_label("\u25CF", 16, SEAT_COLORS[by] if by >= 0 and by < SEAT_COLORS.size() else MUTED)
		dot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dot.modulate.a = 1.0 if by >= 0 else 0.0
		row.add_child(dot)
		var words: String = str(d.get("tag_you", d.get("you", "")))
		var wl := _garamond_label(words, 16, BONE)
		wl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long line (an older entry's full sentence) takes a second line, never cut
		wl.custom_minimum_size.x = 1
		wl.set_meta("news", true)
		wl.set_meta("news_words", news_line(d, "you"))
		row.add_child(wl)
		var ch: String = str(d.get("change", ""))
		if ch != "":
			var cl := _garamond_label(ch.replace("-", "\u2212"), 16, DANGER if is_loss(ch) else BONE)
			cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(cl)
		v.add_child(row)
	return holder


const PASS_NEWS_W := 320.0   # the since-your-last-turn panel's widest, points


## The since-your-last-turn panel's height in points (lines short enough for one line each, as PASS_ROW holds them).
func _pass_news_h(lines: Array) -> float:
	if lines.is_empty():
		return 0.0
	return 16.0 + 16.0 + 2.0 + (PASS_ROW + 2.0) * lines.size()


## The win screen (Phase B, on the pass page's layout; Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c, the
## designs build/main_screen/stage10c/mockups/<device>/win.png and draw.png): the winner's window large and lit (an edge
## in their seat color with its glow; it lights up from dim as the page comes in), "PLAYER n WINS", their points and the
## rule in one line, then THE MATCH: a row a player, highest first (Pn · SIN and points, then BEST, TOOK, LOST and FALLS,
## read from the match log: MatchLog.stats), the most taken and the most falls in one line, then the three ways out and
## Rematch. A draw (Stage 10b: shared, no winner) has the Master in place of the window, laughing between the tied
## players' windows (he rises, laughs once and stays, his eyes lit), DRAW, the tied players and the rule, then the same
## summary.
func _page_win() -> void:
	pt_on = true
	lay = _frames()
	var w: int = s.winner
	var drawn: bool = not s.draw.is_empty()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	var v := _pb_col(root, 6.0)
	var n: int = s.seats.size()
	var pw: float = _pb_width()
	# the sums of the page's fixed parts, points: title 46, one line of words (two on a draw), THE MATCH's label and a row
	# a player, the line under them (room for two lines), the two rows of buttons, the column's gaps
	# 0.38.0c (audit row 20): and the key's line under the table
	var fixed: float = 46.0 + PB_LINE * (2.0 if drawn else 1.0) + WIN_HEAD_PT + WIN_ROW_PT * n + PB_LINE + PB_LINE * 2.0 + 52.0 * 2.0 + 12.0 * (9.0 if drawn else 8.0)
	var art_h: float = clampf(lay.h - 14.0 - fixed - 20.0, 80.0, 300.0)
	var art_w: float = minf(art_h * WINDOW_RATIO, pw)
	if drawn:
		var top := _draw_master_row(pw, art_h)
		v.add_child(top)
		_page_bg(root, Rect2((lay.w - pw) / 2.0, 6.0, pw, art_h))   # the candlelight, on the Master
	else:
		var art := _pb_art(s.seats[w].sin, art_w)
		art.set_meta("subject", true)
		var arch: _Arch = art.get_child(0)
		arch.edge = SEAT_COLORS[w]
		arch.width = WIN_EDGE_PT * pt_k
		arch.glow = true   # lit: a thin edge in the seat's color with its glow, not pulsing
		arch.set_meta("win_lit", true)
		win_window = arch
		v.add_child(art)
		_page_bg(root, Rect2((lay.w - art_w) / 2.0, 6.0, art_w, art_w / WINDOW_RATIO))   # the candlelight, on the winner's window
		var wkey := "%d:%d" % [w, s.turn_count]
		if animate and win_seen != wkey:
			# once a match's end: a redraw of the page (the Menu opened and closed) does not light it again
			arch.modulate = Color(0.45, 0.45, 0.45)
			arch.create_tween().tween_property(arch, "modulate", Color.WHITE, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			if not reduce_motion:
				_win_burst(arch, root)
		win_seen = wkey
	# "You win" for the one person at a CPU table (Stage 13b, fourth session); a CPU's win keeps its seat name
	title = _cinzel_label("Draw" if drawn else ("You win" if w == lone_human() else "%s wins" % seat_name(w)), 40, Kit.ink("title"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.gilt(title)   # the win title: gold leaf (Ben, 2026-12-06); the winner's window and the standings carry the seat color
	_fit_name(title, 40, pw * pt_k)
	v.add_child(title)
	if drawn:
		var tied := _pb_text("%s share %d points." % [_and_list(s.draw.map(func(i): return seat_name(i))), s.seats[s.draw[0]].points])
		tied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(tied)
	var said: String = ("A tie for the highest score of %d or more is a draw." % int(s.cfg.win)) if drawn else ("%d points. The highest score of %d or more wins." % [s.seats[w].points, int(s.cfg.win)])
	var rule := _pb_text(said, MUTED)
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.set_meta("win_rule", true)
	v.add_child(rule)
	var order: Array = range(n)
	order.sort_custom(func(a, b): return s.seats[a].points > s.seats[b].points or (s.seats[a].points == s.seats[b].points and a < b))
	var st: Array = win_stats()
	var table := _win_table(order, st, pw)
	v.add_child(table)
	# 0.38.0c (audit row 20): the columns said in one line, in their order (BEST, TOOK, LOST and FALLS were never explained)
	var key := _pb_text(WIN_KEY, MUTED)
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.set_meta("win_key", true)
	v.add_child(key)
	var foot := _pb_text(win_foot(st), MUTED)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.set_meta("win_foot", true)
	if practice != null:
		foot.text = "Practice done. Tips will help in your first real match."   # Stage 10e (s34)
	foot.visible = foot.text != ""
	v.add_child(foot)
	_pb_spacer(v)
	if practice != null:
		# Stage 10e (s34): Play a real match (the one gold control), Practice again and Main menu
		buttons = _pb_button("practice_real", "Play a real match", end_practice.bind("setup"), "main")
		v.add_child(buttons)
		v.add_child(_pb_row([_pb_button("practice_again", "Practice again", _on_practice_again), _pb_button("practice_main", "Main menu", end_practice)]))
		pt_on = false
		return
	# Stage 10b4, quick win 8 (Ben's card "Rematch gold (Rec.)"): Menu opens the game's Menu, where Restart match now is
	var trio := [_pb_button("log_win", "Match log", _on_log), _pb_button("end_sins", "Change Sins", to_sin_selection), _pb_button("end_menu", "Menu", _on_menu)]
	# the three share the width; where a word is not 6 points clear of the pill's rim at 16, all three go to 13, a size
	# the page already has, so the page keeps its sizes (Stage 7e, audit 3.4: "Match log" ran to its rim)
	var each_px: float = (pw * pt_k - 2.0 * px(8)) / 3.0
	var room: float = each_px - 2.0 * Kit.wood("pill_pewter", 52.0 * pt_k) - 2.0 * px(6)
	var trio_pt := 13.0 if trio.any(func(b): return _cinzel_w(b.text, 16.0) > room) else 16.0
	for b in trio:
		b.add_theme_font_size_override("font_size", fpx(trio_pt))
	v.add_child(_pb_row(trio))
	# Rematch (Stage 10b4, quick win 8): the same players and Sins again, the one gold control on the page (it was the red
	# Restart match, Stage 7e A4; Restart match is in the Menu)
	buttons = _pb_button("end_rematch", "Rematch", restart_match, "main")
	v.add_child(buttons)
	pt_on = false


const WIN_HEAD_PT := 22.0   # THE MATCH's label row on the win screen, points
var win_seen := ""          # the match end (winner and turn) whose window has lit up already
var win_burst: Array = []   # the ember burst's effects on the win page (tests read them)


## Stage 10d2 (Ben's card "Add it (Rec.)", after step 3; the mock build/main_screen/stage10c/mockups/<device>/win_t0300.png):
## a brief ember burst around the winner's window as it lights, once: Stage 8f's flare with its embers bursting out and no
## die (_Ember "form", face 0), WIN_BURST_N of them around the arch's edge, each WIN_BURST_K of the window's width across,
## on the page over the window. Not under Reduce Motion (the caller skips it), still or headless.
func _win_burst(arch: Control, host: Control) -> void:
	win_burst = []
	var gen := page_gen
	var aw: WeakRef = weakref(arch)
	var hw: WeakRef = weakref(host)
	get_tree().process_frame.connect(func():
		var a = aw.get_ref()
		var h = hw.get_ref()
		if gen != page_gen or a == null or h == null or not a.is_inside_tree():
			return
		var g: Rect2 = a.get_global_rect()
		var side: float = g.size.x * WIN_BURST_K
		var c: Vector2 = g.get_center()
		var rx: float = g.size.x / 2.0
		var ry: float = g.size.y / 2.0
		for k in WIN_BURST_N:
			# round the arch from its left foot over the top to its right foot
			var ang: float = PI + PI * float(k) / float(WIN_BURST_N - 1)
			var at := Vector2(c.x + cos(ang) * rx, c.y + sin(ang) * ry * 0.9 + ry * 0.25)
			var e := _ember(Rect2(at - Vector2(side, side) / 2.0, Vector2(side, side)), "form", 0, false, h)
			e.set_meta("win_burst", true)
			win_burst.append(e), CONNECT_ONE_SHOT)
const DRAW_ROW_GAP_PT := 8.0   # a three-way Draw: the gap over the row of windows under the Master (twice it between them), points
const WIN_ROW_PT := 32.0    # a player's row there
const WIN_EDGE_PT := 2.0    # the winner's window's lit edge
## 0.38.0c (audit row 20, "scores sit straight after each name, so they don't line up in a column"): the score is a column
## of its own, SCORE, right-aligned as the others, and a key line under the table says what the others count
const WIN_COLS := ["SCORE", "BEST", "TOOK", "LOST", "FALLS"]
const WIN_KEY := "The table shows each player’s best roll, points taken and lost, and falls into Purgatory."

var win_window: Control   # the winner's lit window (the tests read it)
var win_master: Control   # the Master on the Draw screen (the tests read it)


## Each seat's summary for the win screen, from this match's log (MatchLog.stats): no state of its own, so a saved match
## brings it back with its log and the save file keeps its shape.
func win_stats() -> Array:
	var whos := []
	var plain := []
	for i in s.seats.size():
		whos.append(who(i))
		plain.append(seat_name(i))
	return log.stats(whos, plain)


## The line under the summary: "Most taken from others: Player 2. Most falls: Player 3." Each part only when someone has
## more than 0; a tie names them all.
func win_foot(st: Array) -> String:
	var parts := []
	for pair in [["took", "Most taken from others"], ["falls", "Most falls"]]:
		var most := 0
		for e in st:
			most = maxi(most, int(e[pair[0]]))
		if most <= 0:
			continue
		var who_n := []
		for i in st.size():
			if int(st[i][pair[0]]) == most:
				who_n.append("you" if i == lone_human() else seat_name(i))   # Stage 13c: "you" only for the one person at a CPU table (never the turn player: the summary is the whole match's)
		parts.append("%s: %s." % [pair[1], _and_list(who_n)])
	return " ".join(parts)


## THE MATCH: a label row (THE MATCH, SCORE, BEST, TOOK, LOST, FALLS) and a row a player in order: "Pn · SIN" in the
## seat's color, their points (Cinzel Bold 16, right-aligned in SCORE since 0.38.0c), then the four numbers (Garamond 18;
## a loss in danger red). Each number column is as wide as its widest word, and the name gets what is left, its words
## fitted down (never under 13) to it.
func _win_table(order: Array, st: Array, pw: float) -> VBoxContainer:
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", 0)
	t.set_meta("win_table", true)
	var cells := []   # for each row: [score, best, took, lost, falls] words
	for i in order:
		var e: Dictionary = st[i]
		# nothing taken reads 0, as nothing lost does (Stage 10d3: it read +0; the screen never writes +0, _sgn)
		cells.append([str(s.seats[i].points), str(e.best), ("+%d" % int(e.took)) if int(e.took) > 0 else "0", ("−%d" % int(e.lost)) if int(e.lost) > 0 else "0", str(e.falls)])
	var col_w := []
	for c in WIN_COLS.size():
		var most: float = cinzel_bold.get_string_size(WIN_COLS[c], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x
		for r in cells:
			most = maxf(most, (cinzel_bold.get_string_size(r[c], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)) if c == 0 else garamond.get_string_size(r[c], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(18))).x)
		# each column is its widest words plus the row's own 6 pt gap (0.38.0c: 10 left the widest name, a three-letter
		# tag with GLUTTONY, 9 pt too wide at the 13 pt floor once SCORE got its column; table_review_test's name fit)
		col_w.append(most + px(6))
	var cols_px: float = 0.0
	for x in col_w:
		cols_px += x
	var name_px: float = pw * pt_k - cols_px
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 0)
	head.custom_minimum_size.y = px(WIN_HEAD_PT)
	var hl := _cinzel_label("THE MATCH", 13, Kit.ink("label"), true)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(hl)
	for c in WIN_COLS.size():
		var l := _cinzel_label(WIN_COLS[c], 13, Kit.ink("label"), true)
		l.custom_minimum_size.x = col_w[c]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.add_child(l)
	t.add_child(head)
	for r in order.size():
		var i: int = order[r]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(6))
		row.custom_minimum_size.y = px(WIN_ROW_PT)
		row.set_meta("win_row", i)
		var nl := _cinzel_label("%s · %s" % ["YOU" if i == lone_human() else seat_tag(i), sin_name(i).to_upper()], 16, SEAT_COLORS[i], true)   # Stage 13c
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.clip_text = true
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_fit_name(nl, 16, name_px - px(6))
		# clipped text asks for no width of its own: it is given the width its fitted words take (no more than allowed)
		nl.custom_minimum_size.x = minf(nl.get_meta("name_max_px"), nl.get_theme_font("font").get_string_size(nl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nl.get_theme_font_size("font_size")).x + px(2))
		row.add_child(nl)
		var nums := HBoxContainer.new()
		nums.add_theme_constant_override("separation", 0)
		var pl: Label = null
		for c in WIN_COLS.size():
			var words: String = cells[r][c]
			var l: Label
			if c == 0:
				l = _cinzel_label(words, 16, Kit.ink("plate"), true)
				pl = l
			else:
				l = _garamond_label(words, 18, DANGER if WIN_COLS[c] == "LOST" and words != "0" else BONE)
			l.custom_minimum_size.x = col_w[c]
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.set_meta("win_cell", WIN_COLS[c])
			nums.add_child(l)
		row.add_child(nums)
		t.add_child(row)
		panels[i] = {"node": row, "points": pl}
		# Notice for list rows (10c's motion language): each row fades and rises in, 0.04 s after the one above
		if animate:
			row.modulate.a = 0.0
			var tw := row.create_tween()
			tw.tween_interval(0.25 + 0.04 * r)
			tw.tween_property(row, "modulate:a", 1.0, NOTICE_IN)
	return t


## The Draw screen's top (the design draw.png): the Master, head and shoulders as on the felt in Purgatory (_MasterRise),
## standing in the middle of a band art_h high, and the tied players' windows at its two sides on the band's foot (half
## of them, rounded up, on the left; more than one a side stack upward). He rises, laughs once and stays up, his eye
## sockets left lit; still or headless he is simply up, eyes lit.
const DRAW_SCROLL_GAP_PT := 6.0   # the violin scroll's end to the right-hand tied window (the windows' own stacking gap)


func _draw_master_row(pw: float, art_h: float) -> Control:
	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(pw, art_h) * pt_k
	box.set_meta("draw_top", true)
	var tied: Array = s.draw
	# Stage 10d2 3b (Ben's card "Balance them (Rec.)", after step 3): the tied windows are placed evenly, never stacked on
	# one side: two tied, one each side of him; three, a row under him; four, two on each side
	var row: bool = tied.size() == 3
	var left_n: int = int(ceil(tied.size() / 2.0))
	var per_side: int = maxi(left_n, tied.size() - left_n)
	var ww: float = minf(62.0, (art_h - 6.0 * (per_side - 1)) / per_side * WINDOW_RATIO)
	if row:
		ww = minf(62.0, art_h * 0.3 * WINDOW_RATIO)
	var wh: float = ww / WINDOW_RATIO
	var bw: float = _MasterRise.BUST.get_width()
	var bh: float = _MasterRise.BUST.get_height()
	var m_h: float = art_h - (wh + DRAW_ROW_GAP_PT if row else 0.0)   # his height: over the row, or the band's
	var mw: float = minf(pw - (0.0 if row else 2.0 * ww * 0.6), m_h * bw / bh)
	if not row:
		# 0.38.0e item 15 (Ben's card "Keep windows clear of it (Recommended)"): his violin's scroll and pegs show whole.
		# He stays centered (the page's balance) and is only as wide as keeps the scroll's right end DRAW_SCROLL_GAP_PT
		# left of the right-hand windows; with two or four tied it had run under the right window
		var reach: float = _MasterRise.SCROLL.end.x / bw - 0.5   # the scroll's end from his middle, in his widths
		mw = minf(mw, (pw / 2.0 - ww - DRAW_SCROLL_GAP_PT) / reach)
	var mh: float = mw * bh / bw
	var m: Control = _master_node("draw")
	m.position = Vector2((pw - mw) / 2.0, m_h - mh) * pt_k
	m.size = Vector2(mw, mh) * pt_k
	box.add_child(m)
	win_master = m
	for k in tied.size():
		var i: int = tied[k]
		var a := _Arch.new()
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if real_art and s.seats[i].sin != "":
			a.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % s.seats[i].sin)
		else:
			a.fill = Color("2b2230")
		a.edge = SEAT_COLORS[i]
		a.width = 2.0 * pt_k
		a.glow = true
		a.set_meta("draw_window", i)
		var left: bool = k < left_n
		var slot: int = k if left else k - left_n
		var x: float = 0.0 if left else pw - ww
		var y: float = art_h - wh - slot * (wh + 6.0)
		if row:
			x = pw / 2.0 + (k - 1) * (ww + DRAW_ROW_GAP_PT * 2.0) - ww / 2.0
			y = art_h - wh
		a.position = Vector2(x, y) * pt_k
		a.size = Vector2(ww, wh) * pt_k
		box.add_child(a)
	_draw_master_laugh(m)
	return box


## The Draw's Master: up out of the dark (_master_rise: Reduce Motion fades him only), then one laugh as in Purgatory
## (Reduce Motion: the eyes glow, nothing moves), and he stays, his eyes lit. Not animated: up, eyes lit.
func _draw_master_laugh(m: Control) -> void:
	if not animate:
		m.rise = 1.0
		m.glow = 1.0
		return
	m.rise = 0.0
	# as _master_rise, but his breath of smoke and embers is drawn in the page (the table's effects layer is not there),
	# over him at his foot
	m.back = 0.0 if reduce_motion else 1.0 - MASTER_ENTER_SCALE
	var rt := m.create_tween()
	rt.tween_interval(0.1)
	rt.tween_property(m, "rise", 1.0, MASTER_RISE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not reduce_motion:
		var gen0 := page_gen
		var mw: WeakRef = weakref(m)
		_after(0.1, func():
			var n = mw.get_ref()
			if gen0 != page_gen or n == null or not n.is_inside_tree():
				return
			var g: Rect2 = n.get_global_rect()
			var side: float = g.size.x / 3.0
			for k in 3:
				var e := _ember(Rect2(g.position.x + side * k, g.end.y - side * 1.15, side, side), "burn", 0, false, n.get_parent())
				n.get_parent().move_child(e, -1)   # in front of him
				e.set_meta("master_smoke", true))
	var at: float = 0.1 + MASTER_RISE_S
	var gen := page_gen
	_after(at, func(): if gen == page_gen: _dice_fx("bust", 0, 0.05, LAUGH_DB))
	var tw := m.create_tween()
	tw.tween_interval(at)
	var moves: bool = not reduce_motion
	tw.tween_method(func(v: float):
		var c: float = 0.5 - 0.5 * cos(TAU * v)
		m.glow = c if v < 0.5 else 1.0   # the eyes come up with the laugh and stay lit
		if moves:
			m.laugh = c, 0.0, 1.0, MASTER_LAUGH_S)
	tw.tween_callback(func(): m.laugh = 0.0; m.glow = 1.0)


## "Player 1 and Player 2", "Player 1, Player 2 and Player 3".
static func _and_list(names: Array) -> String:
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


## The main menu, over the room: each piece at its rect of the room's slot table (Room.layout, the ui_* slots: points of
## a 393-wide screen from the screen's top-left). No piece has a box: the room is the picture, and it draws the
## lettering itself (the title, "PLAY", the links' words with their rule and ornament: painted pieces in its slots).
## - Play: a tap area over the word and its gold frame (a Button under the key play that draws nothing; the room draws
##   the frame). Since Stage 11b the dice are not in it (Ben's card "Separate them (Rec.)"): a touch on them does nothing.
## - The links: each a tap area that draws nothing, over its piece in the room. A link that is off (Last match with no
##   last match) is told to the room, which dims its piece and leaves out its rule and ornament.
## - The version beneath, above the home bar: live text.
## Nothing moves between states: every tap area has the same rect with or without a last match.
## Test notes is a switch of the build, never changed while the app runs: on, three links across the row; off (the
## released game), HOW TO PLAY and LAST MATCH centered as a pair (Room.layout's notes; Ben, 2026-11-30).
func _fill_main() -> void:
	# what was held is gone with the old tap areas: every press is let go
	press_slot = ""
	room.press_clear()
	var was_k := pt_k
	var was_real := real_k
	pt_k = (size.x + safe_l + safe_r) / Room.W   # this fill is in the room's points
	real_k = (size.x + safe_l + safe_r) / screen_points(size + Vector2(safe_l + safe_r, safe_t + safe_b)).x
	var tbl: Dictionary = Room.layout(safe_t / pt_k, safe_b / pt_k, (size.y + safe_t + safe_b) / pt_k)
	var o: Vector2 = Vector2(safe_l, safe_t) / pt_k   # this screen sits inside the safe area
	var at := func(name: String) -> Rect2:
		var r: Rect2 = Room.slot_of(tbl, name).rect
		return Rect2(r.position - o, r.size)
	menu_col = Control.new()
	menu_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(main_menu, menu_col, Rect2(0, 0, size.x / pt_k, size.y / pt_k))
	# Play: the tap area over the word and its gold frame (the room draws both); a Button under the key "play", so a tap is a tap
	var play := _pb_button("play", "", _on_play)
	_flat(play)
	play.set_meta("words", "PLAY")
	_put(menu_col, play, at.call("ui_play"))
	_press_wire(play, "ui_play")
	# the links, in the table's order: the same three in every build (Stage 12i; Test notes is a row of the Settings
	# sheet in a test build)
	var links: Array = [["main_rules", "HOW TO PLAY", _on_main_rules, true], ["last_log", "LAST MATCH", _on_last_log, last_log != null],
		["settings", "SETTINGS", _on_settings, true]]
	for i in links.size():
		var it: Array = links[i]
		var b := _pb_button(it[0], "", it[2])
		_flat(b)
		b.disabled = not it[3]
		b.set_meta("words", it[1])
		_put(menu_col, b, at.call(Room.LINKS[i]))
		_press_wire(b, Room.LINKS[i])
		room.set_link(Room.LABELS[i], it[3])
	menu_version = _garamond_label("Version %s%s" % [Version.VERSION, (" (%s)" % Version.BUILD) if Version.BUILD != "" else ""], VERSION_PT, VERSION_INK)
	menu_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_version.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	menu_version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(menu_col, menu_version, at.call("ui_version"))
	pt_k = was_k
	real_k = was_real
	_menu_look()


## A button with no box in any state (the main menu's: its words, or nothing, over the room).
func _flat(b: Button) -> void:
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	if b.has_meta("piece"):
		b.remove_meta("piece")


## Setup (Sin selection): option B (Stage 11d2; Ben's card "Setup screen: B (players, then names, then Deal / Pick Sins
## and How to play / Main menu at the bottom)"; mock build/main_screen/stage11c/mockups/setup_*.png). At the top the
## players (the three counts across the column) and the names (one field a row); at the bottom, in reach of the thumb,
## the sentence on the two ways to start, Deal them out and Pick Sins, then How to play and Main menu side by side. The
## rules are their own page (_fill_rules), so nothing here scrolls.
func _fill_howto() -> void:
	var v := _pb_col(howto)
	v.add_child(_pb_title("New match"))
	v.add_child(_pb_text(SETUP_LINE, MUTED))
	var how := _pb_text(START_LINE, MUTED)
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	names_cols = 1 if _setup_h(1, v.get_child(0), v.get_child(1), how) <= lay.h - 6.0 - 8.0 else 2
	# the players and the names are one block, the page's subject: the candlelight sits on it
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 0)
	block.set_meta("subject", true)
	var label := func(words: String) -> Label:
		var l := _cinzel_label(words, 13, Kit.ink("label"), true)
		l.custom_minimum_size.y = px(SETUP_LABEL_ROW)
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		return l
	block.add_child(_pb_gap(SETUP_TOP_GAP))
	block.add_child(label.call("PEOPLE"))
	count_row = HBoxContainer.new()
	count_row.add_theme_constant_override("separation", px(SETUP_COUNT_GAP))
	for n in PEOPLE_CHOICES:
		# Stage 13d2 (option A, the 13d mock): each count SETUP_COUNT_W wide, centered in its quarter of the column
		var cell := CenterContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var cb := _pb_button("people%d" % n, str(n), _on_people.bind(n), "chosen" if n == setup_people() else "outline")
		cb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cb.custom_minimum_size.x = px(SETUP_COUNT_W)
		cell.add_child(cb)
		count_row.add_child(cell)
	block.add_child(count_row)
	block.add_child(_pb_gap(SETUP_SECTION_GAP))
	block.add_child(label.call("NAMES (OPTIONAL)"))
	block.add_child(_name_fields())
	v.add_child(block)
	_pb_spacer(v)
	_even_gaps(howto, v, 2, block, "setup")
	if last_log != null:
		# not in the mock (it had no finished match): Last match on a row of its own above the two ways to start (a
		# question for Ben in build/main_screen/handoff_stage_11d2.md)
		sins_log_btn = _pb_button("last_log", "Last match", _on_last_log)
		v.add_child(sins_log_btn)
	v.add_child(how)
	v.add_child(_pb_gap(SETUP_START_GAP - 2.0 * 12.0))   # the column's own two gaps of 12 make up the rest
	deal_btn = _pb_button("deal", "Deal them out", _on_deal)
	pick_btn = _pb_button("pick", "Pick Sins", _on_pick_sins, "main")
	start_row = _pb_row([deal_btn, pick_btn])
	v.add_child(start_row)
	sins_menu_btn = _pb_button("sins_menu", "Main menu", _ask_main_from_sins)
	side_row = _pb_row([_pb_button("setup_rules", "How to play", _on_help.bind("setup")), sins_menu_btn])
	side_row.add_theme_constant_override("separation", px(SETUP_COUNT_GAP))
	v.add_child(side_row)
	# the candlelight (Ben, 2026-12-06: "Yes, both (Rec.)"), on the block: placed now from its rows' own sums, and moved
	# onto the block where the column lays it out (its rect-changed signal; no timing)
	var head: Label = v.get_child(0)
	var line: Label = v.get_child(1)
	var line_h: float = line.get_theme_font("font").get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, _pb_width() * pt_k, line.get_theme_font_size("font_size")).y
	var top: float = 6.0 + (head.get_theme_font("font").get_height(head.get_theme_font_size("font_size")) + line_h) / pt_k + 2.0 * 12.0
	var block_h: float = SETUP_TOP_GAP + 2.0 * SETUP_LABEL_ROW + 52.0 + SETUP_SECTION_GAP + _names_h()
	_page_bg(howto, Rect2((lay.w - _pb_width()) / 2.0, top, _pb_width(), block_h))
	block.item_rect_changed.connect(func():
		if is_instance_valid(howto) and is_instance_valid(block) and block.is_inside_tree():
			_move_light(howto, Rect2((block.global_position - howto.global_position) / pt_k, block.size / pt_k)))


## Setup option B's spacing, points (the 11c mock, src/mock.html "setup_B"): 28 from the sentence to PEOPLE, each
## label's row 25 (13 pt capitals, the gap under them included), the counts 78 wide in quarters 12 apart (Stage 13d2's
## four counts, the 13d mock; 88 in thirds before), 32 from the counts to NAMES, the sentence on starting 28 over Deal
## them out; the column's 12 between rows is part of each.
const SETUP_TOP_GAP := 28.0 - 12.0
const SETUP_LABEL_ROW := 25.0
const SETUP_COUNT_GAP := 12.0
const SETUP_COUNT_W := 78.0
const SETUP_SECTION_GAP := 32.0
const SETUP_START_GAP := 28.0
const START_LINE := "Deal at random, or let each person pick. CPUs are dealt."   # Stage 13d2


## An empty row of the given height (points) in a page's column.
func _pb_gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = px(maxf(0.0, h))
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


const SETUP_LINE := "Choose how many people play. CPUs take the other seats."   # Stage 13d2
const RULES_DICE := {1: [4, 5, 6], 2: [1, 2, 3], 3: [4, -1]}   # the rules about dice, and the dice drawn beside them


## How to play (Ben, 2026-11-29): one rule a card, the 8 of HOWTO in order, words unchanged; tapped or swiped through,
## Back and Next under it, "3 / 8", and Done. The rules about dice have the dice drawn (in code) above the words.
func _fill_rules() -> void:
	var v := _pb_col(rules_page)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", px(8))
	var t := _pb_title("How to play")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var count := _cinzel_label("%d / %d" % [rules_i + 1, HOWTO.size()], 16, MUTED, true)
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rules_count = count
	head.add_child(count)
	v.add_child(head)
	var card := PanelContainer.new()
	Kit.panel(card, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(_on_rules_card_input)
	card.set_meta("rules_card", rules_i)
	rules_card = card
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", px(20))
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(col)
	if RULES_DICE.has(rules_i):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", px(12))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for f in RULES_DICE[rules_i]:
			var cell := VBoxContainer.new()
			cell.add_theme_constant_override("separation", px(6))
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var d := _die(f, px(48))
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if rules_i == 2:
				_carve(d, 1.0)   # Stage 8b: Purgatory's dice are the Master's, here too
				_ring(d, PURG_EDGE, px(2))
			cell.add_child(d)
			if rules_i == 1:
				var sc := _cinzel_label(str(Rules.face_score(s.cfg, f)), 16, BONE, true)
				sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				cell.add_child(sc)
			row.add_child(cell)
		row.set_meta("rules_dice", RULES_DICE[rules_i])
		col.add_child(row)
	var words := _garamond_label(HOWTO[rules_i], 20, BONE)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wrap_even(words)   # 0.38.0b: the same lines on every phone, no lone last word ("roll.")
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rules_words = words
	col.add_child(words)
	if rules_i == 0 and practice == null and not match_under_way():
		# Stage 10e (Ben's card "New here? on the first Play, plus a pill on How to play (Rec.)")
		var pp := _pb_button("rules_practice", "Practice match", _on_rules_practice, "outline", 44.0)
		pp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pp.custom_minimum_size.x = px(200)
		col.add_child(pp)
	v.add_child(card)
	var back := _pb_button("rules_back", "Back", _on_rules_step.bind(-1))
	back.disabled = rules_i == 0
	var next := _pb_button("rules_next", "Next", _on_rules_step.bind(1))
	next.disabled = rules_i == HOWTO.size() - 1
	v.add_child(_pb_row([back, next]))
	v.add_child(_pb_button("rules_done", "Done", _on_rules_done, "main"))
	card.set_meta("subject", true)
	var top: float = 6.0 + 26.0 + 12.0   # the candlelight, on the rule's card: under the title, over the two rows of buttons
	_page_bg(rules_page, Rect2((lay.w - _pb_width()) / 2.0, top, _pb_width(), lay.h - 8.0 - 2.0 * (52.0 + 12.0) - top))


## Setup: a name field for each seat, two to a row, empty by default ("Player n" shows in it, greyed), up to NAME_MAX
## characters, Cinzel Bold. A name is kept as it is typed; nothing is redrawn, so the keyboard stays up.
const NAME_H := 44.0
const NAME_GAP := 12.0   # Stage 11d2 (setup option B): one field a row, 12 apart (8 apart, two a row, until then)


## One name field a row (setup option B); two a row, 8 apart as before Stage 11d2, only where one a row does not fit the
## page (the SE at 4 players with Last match on it: a question for Ben in build/main_screen/handoff_stage_11d2.md).
var names_cols := 1


func _names_h(cols := -1) -> float:
	if cols < 0:
		cols = names_cols
	var rows: int = int(ceil(seats / float(cols)))
	return rows * NAME_H + (rows - 1) * (NAME_GAP if cols == 1 else 8.0)


## Setup's column height (points) with the names cols a row: the rows' own heights and the column's gaps of 12.
func _setup_h(cols: int, head: Label, line: Label, how: Label) -> float:
	var font_h := func(l: Label) -> float:
		return l.get_theme_font("font").get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, _pb_width() * pt_k, l.get_theme_font_size("font_size")).y / pt_k
	var rows: Array = [font_h.call(head), font_h.call(line),
		SETUP_TOP_GAP + 2.0 * SETUP_LABEL_ROW + 52.0 + SETUP_SECTION_GAP + _names_h(cols),
		0.0,   # the free height
		font_h.call(how), SETUP_START_GAP - 2.0 * 12.0, 52.0, 52.0]
	if last_log != null:
		rows.append(52.0)
	var sum := 0.0
	for r in rows:
		sum += r
	return sum + 12.0 * (rows.size() - 1)


var name_fields := {}   # seat -> its name field on setup


func _name_fields() -> GridContainer:
	name_fields = {}
	var g := GridContainer.new()
	g.columns = names_cols
	g.add_theme_constant_override("h_separation", px(8.0))
	g.add_theme_constant_override("v_separation", px(NAME_GAP if names_cols == 1 else 8.0))
	for i in seats:
		if i >= setup_people():
			g.add_child(_cpu_row(i))   # Stage 13d2: a CPU's seat
			continue
		var e := LineEdit.new()
		e.max_length = NAME_MAX
		e.text = str(player_names[i])
		e.placeholder_text = "Player %d" % (i + 1)
		e.custom_minimum_size = Vector2(0, NAME_H * pt_k)
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.add_theme_font_override("font", cinzel_bold)
		e.add_theme_font_size_override("font_size", fpx(16))
		e.add_theme_color_override("font_color", BONE)
		e.add_theme_color_override("font_placeholder_color", MUTED)
		e.add_theme_color_override("caret_color", GOLD)
		var pad := Vector2(Kit.wood("pill_pewter", NAME_H * pt_k) + px(4), 0)
		for st in ["normal", "read_only"]:
			e.add_theme_stylebox_override(st, Kit.style("pill_pewter", Color.WHITE, pad))
		e.add_theme_stylebox_override("focus", Kit.style("rim_tint", BONE, pad))   # drawn over the pill while it is typed in: its rim in bone
		e.set_meta("piece", "pill_pewter")
		e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
		e.select_all_on_focus = true
		e.text_changed.connect(_on_name.bind(i))
		e.text_submitted.connect(func(_t): e.release_focus())
		e.set_meta("key", "name%d" % i)
		name_fields[i] = e   # not in btn: btn holds buttons only
		g.add_child(e)
	return g


## Stage 13d2 (option A; the 13d mock): a CPU's seat in setup's names list, "Player 2 · CPU" in warm muted, Cinzel Bold
## 16 as a name field's words, no pill (a pill read as a field at 1:1 in the mock), not tapped; a field's height, so the
## list does not move when the count changes.
## Drawn as a button with no box (the mock's way): a Label of the same size sat 2 px high in the names grid (11.3 pt
## under a field, not 12: tests/table_stage9_11_test.gd's test_stage11d2_setup); a box-less button lays out as the
## fields do. Not in btn and ignoring the mouse: nothing to tap.
func _cpu_row(i: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = "Player %d · CPU" % (i + 1)
	b.custom_minimum_size = Vector2(0, NAME_H * pt_k)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(16))
	_flat(b)
	for st in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, MUTED)
	b.disabled = true
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_meta("cpu_row", i)
	return b


func _on_name(t: String, i: int) -> void:
	while player_names.size() <= i:
		player_names.append("")
	player_names[i] = t.left(NAME_MAX)
	_log_header(picked)   # the header names the players as they are now


var rules_card: Control
var rules_words: Label
var rules_count: Label


## The Sin pick (picker v2, Ben approved the mockup 2026-12-03): one Sin at a time, large, in the candlelit room (a
## second Room, its lettering and dice hidden); a swipe or the arrows move between the seven, the dots say where. On
## screen: whose pick, Back, the Sin's name, each power's name and one short line (pick_short, its numbers from the
## config), Rules, and Take on the painted frame. A taken Sin is dimmed with TAKEN BY Pn on it and Take is off. A tap on
## the window or Rules opens the full rules (sin_card_words) on the painted panel. Every Sin's window is a living
## portrait (ui/sin_live.gd, 0.33.0); only the one in view moves, the others show their idle frame 0.
const PICK_VEIL := 0.30     # the room behind, darkened by this much
const PICK_SCRIM := 0.80    # ... and under the words, to this
const PICK_SLIDE_S := 0.30  # a swipe or an arrow: the slide to the next Sin
const PICK_SWIPE := 0.15    # a drag past this share of a page goes on to the next Sin
var pick_room: Control
var table_live := ""          # Stage 9: the Sin of the turn screen's moving window ("" for none)
var table_live_win: WeakRef   # ... and that window (_Arch)
var pick_x := 0.0           # the carousel's place, in Sins (0 to 6); between two while it slides
var pick_strip: Control
var pick_pages: Array = []  # the seven pages; only the one in view is shown, its neighbours too while it moves
var pick_page_w := 0.0      # a page's width, pixels
var pick_drag_at := -1.0    # the pointer's x when it went down on the carousel (-1: up)
var pick_drag_from := 0.0
var pick_moved := false
var pick_rules := false     # the full rules are up
var pick_tween: Tween
var pick_texts := {}        # the evidence tool and the tests: a text's name -> its Control
var pick_arrows: Array = []


## A power's short line on the Sin pick, its numbers read from cfg (so a tuning change is shown), in the cards' word
## "player". At most 8 words each, as approved (build/art_pass/review/picker_v2/power_lines.md); the full words are on
## the rules sheet.
static func pick_short(key: String, cfg: Dictionary) -> String:
	match key:
		"spark":
			var faces: Array = []
			for f in range(int(cfg.spark_min), 7):
				faces.append(str(f))
			var said: String = faces[0] if faces.size() == 1 else ",\u00a0".join(faces.slice(0, -1)) + "\u00a0or\u00a0" + faces[-1]   # the group kept whole (D5)
			return "Force a player’s %s to reroll." % said
		"strike":
			return "Player chooses: lose %d or lend a die." % int(cfg.strike_loss)
		"tribute":
			return "Gain %s of others’ gains from abilities." % Rules.part_word(int(cfg.tribute_part))   # 8 words at most (picker_test)
		"deal":
			return "Player chooses: pay %d or lend a die." % int(cfg.deal_pay)
		"whisper":
			return "Swap your lowest die for a player’s highest."
		"charm":
			return "Borrow a player’s die for your next turn."
		"glance":
			return "Copy the highest die shown, one pip less."
		"grasp":
			return "Copy a player’s Spark, Whisper, Feast or Drip."
		"hubris":
			return "Beat the roll before yours: +%d. Miss: your roll scores 0." % int(cfg.hubris_win_add)   # 0.38.0e item 12
		"superiority":
			return "The first player who uses an ability on you loses %d." % int(cfg.superiority_loss)
		"feast":
			return "Lose your lowest-scoring die, gain %d." % int(cfg.feast_gain)
		"bite":
			return "Steal %d plus a fifth of their lead." % int(cfg.bite_steal)
		"drip":
			return "Rolls under %d gain %d more." % [int(cfg.drip_under), int(cfg.drip_gain)]
		"aura":
			return "Slow a player: on their next roll, one die rolls twice and keeps the lower."
	push_error("pick_short: no short line for %s" % key)   # loud: a new ability needs its line
	return ""


## A fill that reaches the screen's edges on purpose (under the safe zones too), at r (points), redrawn with the
## picker: in a holder of no size, as the card keeps its own children marked bleed from one redraw to the next.
func _pick_bleed(n: Control, r: Rect2) -> void:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, holder, Rect2())
	n.set_meta("bleed", true)
	_put(holder, n, r)


## The picker's room without the menu's lettering and dice (the room sets them again as it draws: hidden after each).
func _pick_room_bare() -> void:
	for nm in pick_room.nodes:
		if nm.begins_with("ui_") or nm.begins_with("dice_"):
			pick_room.nodes[nm].visible = false
	for nm in pick_room.letters:
		if pick_room.letters[nm].rule != null:
			pick_room.letters[nm].rule.visible = false


## The Sin in view: the one chosen, else the first free one.
func _pick_i() -> int:
	if pick_sel == "" or not Config.SINS.has(pick_sel):
		for sn in Config.SINS:
			if not picks.has(sn):
				pick_sel = sn
				break
	return maxi(0, Config.SINS.find(pick_sel))


## A label in the Take frame's lettering (Cinzel Bold 18, gold; muted when off), centered in its rect.
func _frame_label(words: String, on := true) -> Label:
	var l := _cinzel_label(words, 18, GOLD if on else MUTED, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A button on a kit piece at r (points): the piece (the gold frame, or the pewter pill for Back and Close: Ben,
## 2026-12-06, "Pewter (Rec.)"; only Take stays gold), its label and a flat button over both. Off: the piece dimmed, the
## label muted.
func _frame_button(parent: Control, key: String, words: String, then: Callable, r: Rect2, on := true, piece := "frame_gold") -> Button:
	var fr := Panel.new()
	Kit.panel(fr, piece)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not on:
		fr.modulate = Color(0.5, 0.5, 0.5)
	_put(parent, fr, r)
	if on and piece == "frame_gold":
		_kit_shine(fr)   # Take: this page's one control to press
	var l := _frame_label(words, on)
	if on and piece != "frame_gold":
		l.add_theme_color_override("font_color", BONE)   # pewter: bone words (gold is Take's alone)
	_put(parent, l, r)
	var b := _pb_button(key, "", then)
	_flat(b)
	b.disabled = not on
	b.set_meta("label", l)
	b.set_meta("frame", fr)
	if on:
		# held: the piece 15% darker, as every kit button
		b.button_down.connect(func(): fr.modulate = Color(Kit.PRESSED, Kit.PRESSED, Kit.PRESSED))
		b.button_up.connect(func(): fr.modulate = Color.WHITE)
	_put(parent, b, r)
	return b


func _fill_pick() -> void:
	pick_texts = {}
	var W: float = lay.w
	var H: float = lay.h
	var i := _pick_i()
	pick_x = float(i)
	var sin: String = Config.SINS[i]
	var by: int = picks.find(sin)
	var top := 6.0
	var take_h := 64.0
	var take_y: float = H - 8.0 - take_h
	var rules_y: float = take_y - 6.0 - 44.0
	# 0.38.0d part 4 (Ben's card "Full agreed wording (Recommended)"): an ability's line wraps where it is longer than
	# the page (Aura's 15 words on every phone); each line's height is measured, and the block is as tall as the
	# tallest Sin's, so every page of the carousel keeps one layout (the name and arrows at one height)
	var line_h := {}
	var text_h := 0.0
	for sn0 in Config.SINS:
		var bh := 44.0 + 8.0
		for t0 in ["t1", "t2"]:
			var key0: String = str(Sins.INFO[sn0][t0].key)
			var lh: float = maxf(22.0, _text_h(_garamond_label(pick_short(key0, s.cfg), 16, BONE), W - 32.0))
			line_h["%s_%s" % [sn0, t0]] = lh
			bh += 24.0 + lh
		text_h = maxf(text_h, bh + 12.0)
	var text_y: float = rules_y - 6.0 - text_h
	var pips_y: float = text_y - 8.0 - 10.0
	var strip_top: float = top + 44.0 + 8.0
	var avail: float = pips_y - 8.0 - strip_top
	var pw: float = minf(W - 24.0, avail * WINDOW_RATIO)
	var ph: float = pw / WINDOW_RATIO
	var por_y: float = strip_top + (avail - ph) / 2.0
	var full := Rect2(0, -safe_t / pt_k, W, H + (safe_t + safe_b) / pt_k)
	# the room darker, and darker still under the words
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, PICK_VEIL)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pick_bleed(veil, full)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, PICK_SCRIM))
	g.add_point(0.45, Color(0, 0, 0, PICK_SCRIM))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 256
	var scrim := TextureRect.new()
	scrim.texture = gt
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sc_top: float = por_y + ph - 150.0
	_pick_bleed(scrim, Rect2(0, sc_top, W, H - sc_top + safe_b / pt_k))
	# the carousel: seven pages side by side, a screen wide each, slid by pick_x
	var clip := Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_STOP
	_put(pick_card, clip, Rect2(0, strip_top, W, text_y + text_h - strip_top))
	clip.gui_input.connect(_on_pick_input)
	pick_strip = Control.new()
	pick_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(pick_strip)
	pick_page_w = W * pt_k
	pick_pages = []
	for k in Config.SINS.size():
		var sn: String = Config.SINS[k]
		var page := Control.new()
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(pick_strip, page, Rect2(W * k, 0, W, text_y + text_h - strip_top))
		pick_pages.append(page)
		var art := _Arch.new()
		art.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sn)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(page, art, Rect2((W - pw) / 2.0, por_y - strip_top, pw, ph))
		art.live_sin = sn
		art.live_hold = not animate or reduce_motion
		art.live = true
		var tk: int = picks.find(sn)
		if tk >= 0:
			art.modulate = Color(0.36, 0.34, 0.34)
			var plate := PanelContainer.new()
			plate.add_theme_stylebox_override("panel", Kit.style("pill_pewter", Color.WHITE, Vector2(px(16), px(8)), null, pt_k))   # 0.38.0d (D29): the kit's pewter pill
			plate.set_meta("piece", "pill_pewter")
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tl := _cinzel_label("TAKEN BY %s" % seat_tag(tk), 18, BONE, true)
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			plate.add_child(tl)
			_put(page, plate, Rect2((W - 220.0) / 2.0, por_y - strip_top + ph * 0.62, 220.0, 48.0))
			if k == i:
				pick_texts["taken plate (Cinzel Bold 18)"] = tl
		var y: float = text_y - strip_top
		var nm := _cinzel_label(sn.to_upper(), 30, Kit.ink("title"), true)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Kit.gilt(nm)   # the Sin's name, the page's heading: gold leaf
		_put(page, nm, Rect2(60, y, W - 120, 44))
		if k == i:
			pick_texts["Sin name (Cinzel Bold 30)"] = nm
		y += 44.0 + 8.0
		for t in ["t1", "t2"]:
			var ab: Dictionary = Sins.INFO[sn][t]
			var an := _cinzel_label(str(ab.name).to_upper(), 16, Kit.ink("ability"), true)   # 0.38.0d (D22): all caps, as on the sheets
			an.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_put(page, an, Rect2(16, y, W - 32, 20))
			var al := _garamond_label(pick_short(ab.key, s.cfg), 16, BONE)
			al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			al.set_meta("short", ab.key)
			var lh2: float = float(line_h["%s_%s" % [sn, t]])
			if lh2 > 22.0:
				al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # only a line that needs two (0.38.0d part 4), as the awaken card's
			_put(page, al, Rect2(16, y + 24, W - 32, lh2))
			if k == i:
				pick_texts["power name %s (Cinzel Bold 16)" % t] = an
				pick_texts["power line %s (Garamond 16)" % t] = al
			y += 24.0 + lh2 + 12.0
	_pick_set_x(pick_x)
	SinLive.focus(sin if animate and not reduce_motion else "")   # only the Sin in view has its frames in memory
	# the arrows, beside the name
	pick_arrows = []
	for d in [-1, 1]:
		var to: int = i + d
		var ab := _pb_button("pick_prev" if d < 0 else "pick_next", "", _pick_go.bind(to))
		_flat(ab)
		var ch := _Chev.new()
		ch.dir = d
		ch.col = BONE   # bone, not gold: gold is the one control to press now, Take (Ben, Stage 7e A4)
		ch.w = px(2.5)
		ch.set_anchors_preset(Control.PRESET_FULL_RECT)
		ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ab.add_child(ch)
		pick_arrows.append(ab)
		ab.visible = to >= 0 and to < Config.SINS.size()
		_put(pick_card, ab, Rect2(12.0 if d < 0 else W - 12.0 - 44.0, text_y, 44, 44))
	# where in the seven: a dot each, a taken one hollow
	var pips := _PickPips.new()
	pips.cur = i
	pips.taken = []
	for sn in Config.SINS:
		pips.taken.append(picks.has(sn))
	pips.k = pt_k
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, pips, Rect2(0, pips_y, W, 10))
	# top: whose pick, Back on the frame (its ends kept, so the title has the width left of it)
	var back_w := 124.0
	# Stage 13d2 (chat's call): one person at setup is "YOU" here (the setup table has no CPUs yet, so lone_human
	# does not apply); two or more people keep the seat names
	pick_title = _cinzel_label("YOU" if people == 1 else seat_name(picks.size()).to_upper(), 16, BONE, true)
	pick_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pick_title.clip_text = true
	_fit_name(pick_title, 16, (W - 16.0 - back_w - 8.0 - 16.0) * pt_k)
	_put(pick_card, pick_title, Rect2(16, top, W - 16.0 - back_w - 8.0 - 16.0, 44))
	pick_texts["PLAYER N (Cinzel Bold 16)"] = pick_title
	pick_back_btn = _frame_button(pick_card, "pick_back", "BACK", _on_pick_back, Rect2(W - 16.0 - back_w, top, back_w, 44), true, "pill_pewter")
	pick_texts["Back (Cinzel Bold 18)"] = pick_back_btn.get_meta("label")
	# Rules: the word, and the menu's rule and fleur under it
	var rb := _pb_button("pick_rules", "", _on_pick_rules)
	_flat(rb)
	_put(pick_card, rb, Rect2((W - 140.0) / 2.0, rules_y, 140, 44))
	var rl := _cinzel_label("RULES", 15, BONE, true)   # bone (Ben, Stage 7e A4)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, rl, Rect2((W - 140.0) / 2.0, rules_y + 6, 140, 20))
	pick_texts["Rules (Cinzel Bold 15)"] = rl
	var fl := TextureRect.new()
	fl.texture = PerfReadout.load_timed("res://assets/art/ui/divider_fleur.png")
	fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fl.stretch_mode = TextureRect.STRETCH_SCALE
	fl.modulate = Color(0.75, 0.75, 0.75)
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, fl, Rect2((W - 72.0) / 2.0, rules_y + 28, 72, 72.0 * 109.0 / 464.0))
	# Take, on the painted frame
	# taken: TAKEN on the pewter pill, dimmed, not a dimmed gold frame (Ben, Stage 7e C3: pewter or a plain label)
	take_btn = _frame_button(pick_card, "take", "TAKE %s" % sin.to_upper() if by < 0 else "TAKEN", _on_take_sin, Rect2(16, take_y, W - 32, take_h), by < 0, "frame_gold" if by < 0 else "pill_pewter")
	pick_texts["Take label (Cinzel Bold 18)"] = take_btn.get_meta("label")
	sin_words = ""
	if pick_rules:
		_fill_pick_rules(sin)


## The full rules of the Sin in view, over the picker, on the painted panel: its name, each power's name and its cost
## and card words (sin_card_words, the same words as a tapped window in a match); Close on the Take frame.
func _fill_pick_rules(sin: String) -> void:
	var W: float = lay.w
	var H: float = lay.h
	# the Sin pick's own words go while the sheet is up (under its shade they were a ghost behind the sheet's own words);
	# the room and the windows stay, shaded
	for l in pick_card.find_children("*", "Label", true, false):
		l.visible = false
	for b in _buttons_in(pick_card):
		b.self_modulate.a = 0.0   # their words and pieces; still there for the next page, under the close catcher
		for c in b.get_children():
			if c is CanvasItem:
				c.visible = false
		# 0.38.0c (audit a21): a frame button's piece is its own Panel beside it (_frame_button): BACK's pewter pill
		# showed as an empty ghost pill through the shade, and TAKE's gold frame went under Close
		if b.has_meta("frame") and is_instance_valid(b.get_meta("frame")):
			b.get_meta("frame").visible = false
	var full := Rect2(0, -safe_t / pt_k, W, H + (safe_t + safe_b) / pt_k)
	var dim := _pb_button("pick_rules_close_bg", "", _on_pick_rules_close)   # a tap outside the sheet closes it, as before 12j
	_flat(dim)
	_pick_bleed(dim, full)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, PICK_RULES_SHADE)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pick_bleed(shade, full)
	var cw: float = _pb_width()
	var r := Rect2((W - cw) / 2.0, 6.0, cw, H - 6.0 - 8.0)
	var hold := Control.new()   # a tap on the sheet itself (its title, portrait, panels, the gaps between) does not close it
	hold.mouse_filter = Control.MOUSE_FILTER_STOP
	hold.set_meta("rules_sheet", true)
	_put(pick_card, hold, r)
	var got := _sin_sheet(pick_card, r, sin, sin.capitalize(), seats, "pick_rules_close", _on_pick_rules_close)
	pick_texts["rules: Sin name (Cinzel Bold 20)"] = got.title
	for n in got.names.size():
		pick_texts["rules: power name %d (Cinzel Bold 16)" % (n + 1)] = got.names[n]
		pick_texts["rules: card words %d (Garamond 16)" % (n + 1)] = got.texts[n]
	pick_texts["rules: Close (Cinzel Bold 18)"] = got.close.get_meta("label")


func _on_pick_rules() -> void:
	pick_rules = true
	_refresh()


func _on_pick_rules_close() -> void:
	pick_rules = false
	_refresh()


## The carousel at x (in Sins): the strip slid there, the pages it shows visible and no other, the arrows faded while
## the names slide under them.
func _pick_set_x(x: float) -> void:
	pick_x = x
	if pick_strip == null or not is_instance_valid(pick_strip):
		return
	pick_strip.position.x = -x * pick_page_w
	for k in pick_pages.size():
		if is_instance_valid(pick_pages[k]):
			pick_pages[k].visible = absf(k - x) < 0.999
	var off: float = absf(x - roundf(x))
	for a in pick_arrows:
		if is_instance_valid(a):
			a.modulate.a = clampf(1.0 - off * 6.0, 0.0, 1.0)


## Slide to the Sin at i, then show it (its name on Take, the dots).
func _pick_go(i: int) -> void:
	i = clampi(i, 0, Config.SINS.size() - 1)
	if pick_tween != null and pick_tween.is_valid():
		pick_tween.kill()
	var done := func() -> void:
		pick_sel = Config.SINS[i]
		_refresh()
	if not animate or reduce_motion:   # Reduce Motion: the next Sin in place, no slide (Stage 7e card E1, "drop moves")
		done.call()
		return
	pick_tween = create_tween()
	pick_tween.tween_method(_pick_set_x, pick_x, float(i), PICK_SLIDE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	pick_tween.tween_callback(done)


## The carousel under a finger (the mouse events the phone makes from touches): it follows the drag; let go past
## PICK_SWIPE of a page it goes on to the next Sin, else back. A tap that does not move opens the rules.
func _on_pick_input(e: InputEvent) -> void:
	if pick_rules:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			pick_drag_at = e.position.x
			pick_drag_from = pick_x
			pick_moved = false
			if pick_tween != null and pick_tween.is_valid():
				pick_tween.kill()
		elif pick_drag_at >= 0.0:
			var dx: float = e.position.x - pick_drag_at
			pick_drag_at = -1.0
			if not pick_moved:
				_on_pick_rules()
				return
			var to: int = int(round(pick_drag_from))
			if dx < -pick_page_w * PICK_SWIPE:
				to += 1
			elif dx > pick_page_w * PICK_SWIPE:
				to -= 1
			_pick_go(to)
	elif e is InputEventMouseMotion and pick_drag_at >= 0.0:
		var dx2: float = e.position.x - pick_drag_at
		if absf(dx2) > px(8):
			pick_moved = true
		if pick_moved:
			_pick_set_x(clampf(pick_drag_from - dx2 / pick_page_w, -PICK_SWIPE, Config.SINS.size() - 1.0 + PICK_SWIPE))


## An arrow's chevron.
class _Chev extends Control:
	var dir := 1
	var col := Color.WHITE
	var w := 3.0
	func _draw() -> void:
		var c: Vector2 = size / 2.0
		var a: float = size.y * 0.2
		var pts := PackedVector2Array([c + Vector2(-a * 0.5 * dir, -a), c + Vector2(a * 0.5 * dir, 0), c + Vector2(-a * 0.5 * dir, a)])
		draw_polyline(pts, col, w, true)


## The Sin pick's dots: the one in view filled gold, a taken one a hollow ring, the rest filled.
class _PickPips extends Control:
	var cur := 0
	var taken: Array = []
	var k := 1.0
	func _draw() -> void:
		var n: int = taken.size()
		var step: float = 16.0 * k
		var x0: float = size.x / 2.0 - step * (n - 1) / 2.0
		for j in n:
			var p := Vector2(x0 + step * j, size.y / 2.0)
			if j == cur:
				draw_circle(p, 4.5 * k, Color("d8b15a"))
			elif taken[j]:
				draw_arc(p, 3.0 * k, 0, TAU, 16, Color(0.6, 0.57, 0.55, 0.8), 1.2 * k, true)
			else:
				draw_circle(p, 3.0 * k, Color(0.73, 0.69, 0.65, 0.85))


## A wrapped label's height in points at this width (points): its lines at its own font and size, as the label sets them.
func _text_h(l: Label, wpt: float) -> float:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var one: float = f.get_height(fs)
	var hh: float = f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, px(wpt), fs, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
	var lines: int = maxi(1, int(round(hh / one)))
	l.free()
	return (lines * one + (lines - 1) * l_spacing()) / pt_k


## A label's line spacing (the theme's), in pixels.
func l_spacing() -> float:
	var l := Label.new()
	var v: float = l.get_theme_constant("line_spacing")
	l.free()
	return v


## The Sin card's words, the same on the Sin pick and a tapped window: [name, what it costs and when, the card's text]
## for each ability, at a table of n players.
func sin_card_words(sin: String, n: int) -> Array:
	var out := []
	if not Sins.INFO.has(sin):
		return out
	var t1: Dictionary = Sins.INFO[sin].t1
	var t2: Dictionary = Sins.INFO[sin].t2
	out.append([t1.name, "" if Sins.PASSIVE.has(t1.key) else "Free.", Sins.text(t1.key, n)])
	var price := "Costs %d." % Sins.cost(s.cfg, t2.key)   # Stage 11d1: both open in round 2; the free line is on the card
	out.append([t2.name, price, Sins.text(t2.key, n)])
	return out


var sin_words := ""   # the Sin card's words as shown, joined (the tests read it)
var seat_fit := {}         # Stage 12j: the seat card's numbers, points: {"need", "room", "scrolls"}
var sin_sheet_fit := {}   # Stage 12j: the last Sin sheet's numbers, points: {"need", "room", "scrolls", "art_w", "art_h"}


## Stage 12j: an ability's cost badge on a Sin sheet, in the action buttons' cost words: FREE, "50 POINTS", or ALWAYS ON
## for a power that is never used (Tribute, Slow Drip). The base price: a free attack late in the match is the card's
## own words ("Free in the final round, ...").
func sin_badge(key: String) -> String:
	if Sins.PASSIVE.has(key):
		return "ALWAYS ON"
	var c: int = Sins.cost(s.cfg, key) if Sins.tier(key) == 2 else 0
	return "FREE" if c == 0 else "COSTS %d" % c   # 0.38.0c (audit row 16): "50 POINTS" beside "A player loses 50" read as the loss


const PICK_RULES_SHADE := 1.0   # Stage 12j: the Sin pick under its rules sheet (the sheet has no panel of its own now); 0.38.0d (D34): covered fully (0.94 let it show through)
const SEAT_CARD_ART := 100.0   # Stage 12j: the seat card's portrait, points wide (the 12e mockup's)
const SIN_ART_K := 0.62     # Stage 12j: the Sin sheet's portrait, its width as a share of the column (the 12e mockup's)
const SIN_SHEET_CLOSE := 52.0   # ... its Close, the gold frame


## Stage 12j (Ben's cards after 12e: set A, "a big portrait on top with each ability in its own framed panel and a cost
## badge"; the mockup is scratch/stage12e/mock.gd _mock_sin_card): the Sin card and the Sin pick's rules sheet, one
## build. In r (points): the title in gold leaf, fixed at the top; the arched portrait with a gold edge; each ability in a
## framed wood panel (its name in Cinzel gold, the cost badge at the right in Cinzel Bold 13 gold, the card's words in
## Garamond 16); Close on the gold frame, fixed at the foot. Where the portrait and the panels do not fit between the two
## they scroll (the portrait and the type are never made smaller); sin_sheet_fit says which. Returns the column (the
## ScrollContainer's content) and the Close button.
func _sin_sheet(parent: Control, r: Rect2, sin: String, head: String, n: int, close_key: String, close_then: Callable) -> Dictionary:
	var cw: float = r.size.x
	var title := _centered(_pb_title(head.to_upper()))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF   # one line: wrapped before it has a width, it took a word a line and its centered words fell behind the portrait
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(parent, title, Rect2(r.position.x, r.position.y, cw, 30.0))
	var close_r := Rect2(r.position.x, r.end.y - SIN_SHEET_CLOSE, cw, SIN_SHEET_CLOSE)
	var top: float = r.position.y + 30.0 + 6.0
	var room: float = close_r.position.y - 12.0 - top
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER   # it scrolls by drag; no bar on a phone
	sc.set_meta("sin_scroll", true)
	_put(parent, sc, Rect2(r.position.x, top, cw, room))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(8))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size = Vector2(cw * pt_k, 0)
	sc.add_child(v)
	var aw: float = cw * SIN_ART_K
	var ah: float = aw / WINDOW_RATIO
	var art_row := Control.new()
	art_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_row.custom_minimum_size = Vector2(cw, ah + 4.0) * pt_k
	v.add_child(art_row)
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		art.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		art.fill = Color("2b2230")
	art.position = Vector2((cw - aw) / 2.0, 0.0) * pt_k
	art.size = Vector2(aw, ah) * pt_k
	art_row.add_child(art)
	var edge := _Arch.new()
	edge.outline_only = true
	edge.edge = GOLD.darkened(0.2)
	edge.width = px(2)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.position = art.position
	edge.size = art.size
	art_row.add_child(edge)
	var need: float = ah + 4.0
	var all: Array = [head]
	var t1: Dictionary = Sins.INFO[sin].t1 if Sins.INFO.has(sin) else {}
	var t2: Dictionary = Sins.INFO[sin].t2 if Sins.INFO.has(sin) else {}
	var keys: Array = [t1.get("key", ""), t2.get("key", "")]
	var k := 0
	var names: Array = []
	var texts: Array = []
	for ab in sin_card_words(sin, n):
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Kit.panel(pc, "inset_wood", Vector2(12.0, 10.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		pc.set_meta("ability_panel", str(ab[0]))
		v.add_child(pc)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", px(6))
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(col)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(8))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(row)
		var nm := _cinzel_label(str(ab[0]).to_upper(), 16.0, Kit.ink("ability"), true)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(nm)
		var badge: String = sin_badge(str(keys[k]))
		var bl := _cinzel_label(badge, 13.0, GOLD, true)
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bl.set_meta("cost_badge", true)
		row.add_child(bl)
		var tl := _wpt(_pb_text(str(ab[2])), cw - 24.0)
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(tl)
		names.append(nm)
		texts.append(tl)
		var name_h: float = _text_h(_cinzel_label(str(ab[0]).to_upper(), 16.0, GOLD, true), cw - 24.0 - _cinzel_w(badge, 13) / pt_k - 8.0)
		need += 8.0 + 10.0 + maxf(name_h, 18.0) + 6.0 + _text_h(_pb_text(str(ab[2])), cw - 24.0) + 10.0
		all.append(ab[0])
		all.append(badge)
		all.append(ab[2])
		k += 1
	sin_words = " ".join(all)
	# 0.38.0d (D34): the sheet fits its words: the column takes what it needs (up to the room), Close follows 12 under it,
	# and the whole sheet is centered in its height (it left about 150 pt empty above Close, a21 and b04)
	var used: float = minf(need, room)
	var shift: float = maxf(0.0, room - used) / 2.0
	var title_y: float = title.position.y
	title.position.y = title_y + shift * pt_k
	_put(parent, sc, Rect2(r.position.x, top + shift, cw, used))
	close_r = Rect2(r.position.x, top + shift + used + 12.0, cw, SIN_SHEET_CLOSE)
	var close := _frame_button(parent, close_key, "CLOSE", close_then, close_r)
	sin_sheet_fit = {"need": need, "room": room, "scrolls": need > room + 0.5, "art_w": aw, "art_h": ah}
	# 0.38.0d part 8 (D34, chat: "12 pt from the last ability panel's drawn rim to Close's drawn frame"): need above is
	# an estimate from each piece's words (the panels' wood and the wrapped lines at the label's width, not the panel's),
	# and it ran 6 to 7 pt over on every phone, 25 pt on the iPhone Max's Wrath sheet. Once the column is laid out its own
	# least height is the sheet's height: the box, Close and the centering follow it whenever it changes (only the height
	# moves, so the words' widths, and with them the column's height, stay as they are). Guard: fix038d_test
	# test_sheet_gap.
	var close_nodes: Array = [close, close.get_meta("frame"), close.get_meta("label")]
	var refit := func() -> void:
		if not is_instance_valid(v) or not is_instance_valid(sc) or not is_instance_valid(close) or v.size.x < 1.0:
			return
		var real: float = v.get_combined_minimum_size().y / pt_k
		var u: float = minf(real, room)
		var sh: float = maxf(0.0, room - u) / 2.0
		if is_instance_valid(title):
			title.position.y = title_y + sh * pt_k
		sc.custom_minimum_size.y = u * pt_k
		sc.position.y = (top + sh) * pt_k
		sc.size.y = u * pt_k
		for cn in close_nodes:
			if is_instance_valid(cn):
				cn.position.y = (top + sh + u + 12.0) * pt_k
		sin_sheet_fit.need = real
		sin_sheet_fit.scrolls = real > room + 0.5
	v.minimum_size_changed.connect(refit)
	v.resized.connect(refit)
	return {"title": title, "col": v, "scroll": sc, "close": close, "names": names, "texts": texts}



## Stage 12j: the Sin sheet (_sin_sheet) over the candlelight, from the column's top to 8 above the safe bottom.
func _fill_sin_card() -> void:
	var cw: float = _pb_width()
	var r := Rect2((lay.w - cw) / 2.0, 6.0, cw, lay.h - 6.0 - 8.0)
	var got := _sin_sheet(sin_card, r, str(sin_show[1]) if sin_show.size() > 1 else "", str(sin_show[0]) if sin_show.size() > 0 else "", s.seats.size(), "close", _on_close)
	close_btn = got.close
	sin_title = got.title
	sin_text = got.texts[-1] if not got.texts.is_empty() else null
	# the candlelight (Ben, 2026-12-06: "Yes, both (Rec.)") on the portrait
	got.scroll.set_meta("subject", true)
	_page_bg(sin_card, Rect2(r.position.x, r.position.y + 36.0, cw, float(sin_sheet_fit.art_h)))


# ---- Stage 10d, first half: layout A's cards (MAIN_SCREEN_STAGES.md, Ben's cards "After 10c"; the designs are
# build/main_screen/stage10c/mockups/: target, seatcard, ledgercard, spark, hubris)

const SPARK_EMBER := Color(1.0, 0.56, 0.22)   # Spark on another's turn: the ring on the die it names, the glow on its button and Wrath's window


## A card put up takes the Notice motion (Ben's card "As proposed (Rec.)", after 10c): it fades in over NOTICE_IN, and the
## part that holds its words (meta "riser", else the card) rises NOTICE_RISE_PT into place, easing out. Reduce Motion: the
## fade only. Still or headless: nothing.
func _notice_in(card: Control) -> void:
	if not animate or card == null:
		return
	_moment()   # Stage 10d2: the card's own fade: no Quiet crossfade over it
	card.modulate.a = 0.0
	var t := card.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(card, "modulate:a", 1.0, NOTICE_IN)
	if reduce_motion:
		return
	var r: Control = card
	if card.has_meta("riser") and is_instance_valid(card.get_meta("riser")):
		r = card.get_meta("riser")
	var home: float = r.position.y
	r.position.y = home + NOTICE_RISE_PT * pt_k
	t.tween_property(r, "position:y", home, NOTICE_IN)


## A card over the table closes with a NOTICE_OUT fade (its buttons off while it fades), then the table is drawn again.
## Still or headless it goes at once.
func _notice_close(card: Control) -> void:
	if not animate or not card.visible:
		card.visible = false
		_refresh()
		return
	for b in _buttons_in(card):
		b.disabled = true
	var t := card.create_tween()
	t.tween_property(card, "modulate:a", 0.0, NOTICE_OUT)
	t.tween_callback(func():
		card.visible = false
		card.modulate.a = 1.0
		_refresh())


## A card's column over the turn screen's table (the seat card, the ledger card): the kit's pewter panel, as wide as the
## table, its foot on the table's foot, growing up as its words need. Returns its column; the card's riser is the holder.
func _pb_low(card: Control) -> VBoxContainer:
	var holder := VBoxContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_constant_override("separation", 0)
	var top := 6.0
	_put(card, holder, Rect2(lay.table.position.x, top, lay.table.size.x, lay.table.end.y - top))
	_pb_spacer(holder)
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(10))
	pc.add_child(v)
	card.set_meta("riser", holder)
	return v


func _on_seat_sin() -> void:
	seat_card.visible = false
	_on_sin(seat_show)


func _on_seat_close() -> void:
	_notice_close(seat_card)


func _on_ledger_open() -> void:
	ledger_card.visible = true
	_refresh()


func _on_ledger_close() -> void:
	_notice_close(ledger_card)


## The seat card's NOW lines: what holds for this player now, in full sentences.
func _seat_now(i: int) -> Array:
	var p = s.seats[i]
	var out := []
	if p.purgatory:
		out.append("In Purgatory: they roll at least one 1,\u00a02\u00a0or\u00a03 on their next roll to get out.")
	if p.lethargic:
		var by := ""
		for j in s.seats.size():
			if j != i and s.seats[j].sin == "sloth":
				by = " (%s Lethargic Aura)" % poss_to(j)
		out.append("Slowed: on their next turn one die is rolled twice and the lower kept%s." % by)
	if p.sin == "pride" and p.armed and not p.purgatory:
		out.append("Superiority armed: the first player to use an ability on them loses %d." % int(s.cfg.superiority_loss))
	for l in s.loans:
		if l.owner == i:
			out.append("Lent a die to %s." % name_to(l.taker))
		elif l.taker == i:
			# 0.38.0e item 3 ("The turns left go to the hint and the seat card"): the turns it still rolls with it, as the
			# lending lines count them (loan_words); on its own turn, the turn under way counts (pass_turn uses one up).
			# Session 5 (design-skills:ux-writing, design:ux-copy): the NOW lines' "label: sentence" form, in the turn hint's
			# own words ("It goes back after ..."), and Charm's verb, borrow
			var when := "after their next turn" if int(l.left) == 1 else "after their next %d turns" % int(l.left)
			if i == s.turn and not l.fresh:
				var more: int = int(l.left) - 1
				when = "after this turn" if more <= 0 else ("after their next turn" if more == 1 else "after %d more turns" % more)
			out.append("Borrowing %s die: it goes back %s." % [poss_to(l.owner), when])
	if p.sin == "wrath" and p.spark_used:
		out.append("Spark of Rage is used this round.")
	return out


## The seat card (Ben's card "Seat card on a portrait (Rec.)"): the player's window, name and standing, what holds for them
## now, what happened to them since their last turn (the pass page's lines), then Sin card and Close.
func _fill_seat_card() -> void:
	var i := seat_show
	if i < 0 or i >= s.seats.size():
		return
	var p = s.seats[i]
	# Stage 12j (Ben's card after 12j step 2, "Full height, no scroll (Rec.)"): the card takes the Sin card's full height,
	# from 8 under the Menu's foot to the Sin card's foot (8 above the safe bottom), over the dimmed hint and buttons:
	# the same place every time, never under the windows. Its words sit at the top, Sin card and Close at its foot.
	# Stage 12j (Ben's card after 12j steps 2b-4, "Fit its words (Rec.)"): its top stays 8 under the Menu's foot, and it is
	# only as tall as its words need, up to that full height (set at the end, once the words are measured).
	var full := _seat_rect()
	var pcard := PanelContainer.new()
	Kit.panel(pcard, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	_put(seat_card, pcard, full)
	seat_card.set_meta("riser", pcard)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	pcard.add_child(col)
	var inner: float = lay.table.size.x - 2.0 * Kit.PANEL_PAD.x
	var all: Array = []
	# everything but the buttons scrolls where it is taller than the room under the Menu (the SE with NOW and news lines);
	# its type and portrait keep their size
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.set_meta("seat_scroll", true)
	col.add_child(sc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(10))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size.x = px(inner)
	sc.add_child(v)
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_seat): the small arched
	# portrait, the name engraved in the seat's color, the Sin, two framed tiles (points, dice), LAST ROLL in a framed
	# tray, then what holds now and what happened since their last turn in framed rows, Sin card and Close
	v.add_child(_pb_art(str(p.sin), SEAT_CARD_ART))
	var nm := _centered(_pb_title(seat_name(i).to_upper(), SEAT_COLORS[i], 24.0))   # engraved in the seat's color, as on the pass page
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(nm)
	var sl := _centered(_wpt(_pb_text(sin_name(i), MUTED), inner))
	v.add_child(sl)
	all.append_array([nm.text, sl.text])
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", px(10))
	tiles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for t in [[str(p.points), "POINTS"], [str(p.dice), "DIE" if p.dice == 1 else "DICE"]]:
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Kit.panel(pc, "inset_wood", Vector2(8.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		pc.set_meta("seat_tile", t[1])
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", px(4))
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(_centered(_cinzel_label(t[0], 24.0, Kit.ink("plate"), true)))
		tv.add_child(_centered(_cinzel_label(t[1], 13.0, Kit.ink("label"), true)))
		pc.add_child(tv)
		tiles.add_child(pc)
		all.append_array(t)
	v.add_child(tiles)
	# Stage 11g: every die of their last roll (and a lent die waiting for them), as their row shows it, wrapping; the row
	# itself shows at most what fits, then "+N" (Ben's card after 11f, "2 dice + '+N' (Rec.)": "the full set is on the
	# seat's card"). LAST ROLL centered (Ben's card after 0.37.0, "Keep for now (Rec.)", kept in this redesign).
	var faces: Array = p.last_roll
	var rolled_in := 0
	var waiting := 0
	for l in s.loans:
		if l.taker == i:
			if l.get("rolled", false):
				rolled_in += 1
			else:
				waiting += 1
	if faces.size() + waiting > 0:
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(6))
		blk.add_child(_centered(_wpt(_pb_title("LAST ROLL", Kit.ink("label"), 13.0), inner)))
		var tray := PanelContainer.new()
		tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		Kit.panel(tray, "inset_wood", Vector2(12.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		tray.set_meta("seat_tray", true)
		var flow := HFlowContainer.new()
		flow.alignment = FlowContainer.ALIGNMENT_CENTER   # Stage 12b: each row of dice centered under its heading
		flow.add_theme_constant_override("h_separation", px(RIVAL_GAP))
		flow.add_theme_constant_override("v_separation", px(RIVAL_GAP))
		flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flow.set_meta("seat_card_dice", true)
		var n_dice: int = faces.size() + waiting
		# 0.38.0b: counted in the pixels the dice are drawn at (each die and gap rounded on its own, as the flow lays
		# them out), not in points rounded once: 3 x 24 + 2 x 3 points rounded as a whole came out a pixel or two under
		# three rounded dice and gaps on the Max, the iPhone 17 and the 15 Pro Max, so the flow put the third die on a
		# second row (the same class as 13c's seat rows, rival_px)
		var dpx: int = px(RIVAL_D)
		var gpx: int = px(RIVAL_GAP)
		var room_px: int = px(inner) - 2 * px(12.0)
		var per_row: int = maxi(1, int(float(room_px + gpx) / float(dpx + gpx)))
		var in_row: int = mini(n_dice, per_row)
		flow.custom_minimum_size.x = in_row * dpx + (in_row - 1) * gpx
		# its rows' height set here: an HFlow reports none until it is first laid out, so the card's need came out a row short
		var n_rows: int = int(ceil(float(n_dice) / per_row))
		flow.custom_minimum_size.y = n_rows * dpx + (n_rows - 1) * gpx
		flow.set_meta("per_row", per_row)
		for j in faces.size():
			flow.add_child(_rival_die(i, faces, j, rolled_in, RIVAL_D, dpx))
		for k in waiting:
			var wd := _die(-1, dpx, "")
			wd.set_meta("waiting", true)
			flow.add_child(wd)
		tray.add_child(flow)
		blk.add_child(tray)
		v.add_child(blk)
		all.append("LAST ROLL " + " ".join(faces.map(func(f): return str(f))))
	for sec in [["NOW", _seat_now(i)], ["SINCE THEIR LAST TURN", news[i] if i < news.size() else []]]:
		if sec[1].is_empty():
			continue
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Kit.panel(pc, "inset_wood", Vector2(12.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		pc.set_meta("seat_lines", sec[0])
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(2))
		blk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		blk.add_child(_centered(_wpt(_pb_title(sec[0], Kit.ink("label"), 13.0), inner - 24.0)))
		all.append(sec[0])
		for line in sec[1]:
			var said: String = news_line(line, "they") if sec[0] != "NOW" else str(line)
			blk.add_child(_centered(_wpt(_pb_text(said), inner - 24.0)))
			all.append(said)
		pc.add_child(blk)
		v.add_child(pc)
	_pb_spacer(col)
	col.get_child(-1).custom_minimum_size.y = px(SEAT_BTN_GAP)
	var sb := _pb_button("seat_sin", "Sin card", _on_seat_sin, "outline")
	var cb := _pb_button("seat_close", "Close", _on_seat_close, "main")
	col.add_child(_pb_row([sb, cb]))
	seat_words = " ".join(all)
	# the room: the full height less what the card holds besides its words (the panel's margins, SEAT_BTN_GAP and the
	# buttons, measured with the scroll at no height; the last panel stays at least SEAT_BTN_GAP from Sin card and Close).
	# It scrolls only where its words are taller (the SE-shaped screen).
	pcard.custom_minimum_size = Vector2.ZERO   # _put gave it the full height; measured without it
	var rest: float = pcard.get_combined_minimum_size().y / pt_k
	var room: float = full.size.y - rest
	var need: float = v.get_combined_minimum_size().y / pt_k
	sc.custom_minimum_size.y = px(minf(need, room))
	if need <= room + 0.5:
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# no height of its own: the panel is as tall as what it holds (a Control never stays under its minimum size), so it
	# follows its words when they settle after the first layout (an HFlow of dice measures its rows only once laid out)
	pcard.custom_minimum_size = Vector2(full.size.x * pt_k, 0.0)
	pcard.size = Vector2(full.size.x * pt_k, 0.0)
	seat_fit = {"need": need, "room": room, "scrolls": need > room + 0.5, "full": full}


const SEAT_BTN_GAP := 12.0   # Stage 12j: the least gap between the seat card's last panel and Sin card / Close


## The seat card's place (layout points): the table's width, from 8 under the Menu's foot to the Sin card's foot.
func _seat_rect() -> Rect2:
	var top: float = lay.bar.position.y + 44.0 + 8.0
	return Rect2(lay.table.position.x, top, lay.table.size.x, lay.h - 8.0 - top)


## How each die of a roll scored, in a sentence: "The 4 scores 40, the 5 scores 50; the 1 scores nothing.", the same faces
## together ("the two 5s score 50 each").
func roll_words(faces: Array) -> String:
	var order := []
	var cnt := {}
	for f in faces:
		if not cnt.has(f):
			order.append(f)
			cnt[f] = 0
		cnt[f] += 1
	var nums := ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
	var hi := []
	var lo := []
	for f in order:
		var c: int = cnt[f]
		var name: String = "the %d" % f if c == 1 else "the %s %ds" % [nums[mini(c, 9)], f]
		var sc := Rules.face_score(s.cfg, f)
		if sc > 0:
			hi.append(name + (" scores %d" % sc if c == 1 else " score %d each" % sc))
		else:
			lo.append([name, c])
	var lo_s := ""
	if not lo.is_empty():
		var names: Array = lo.map(func(x): return x[0])
		lo_s = names[0] if names.size() == 1 else ", ".join(names.slice(0, -1)) + " and " + names[-1]
		lo_s += " scores nothing" if lo.size() == 1 and lo[0][1] == 1 else " score nothing"
	var out: String = ", ".join(hi)
	if lo_s != "":
		out = lo_s if out == "" else out + "; " + lo_s
	return (out.left(1).to_upper() + out.substr(1) + ".") if out != "" else ""


## The ledger card (Ben's card "Ledger card on TOTAL (Rec.)"): the turn explained line by line: From, the roll with each
## die's score, each later change with what it was, the rule and TOTAL; Match log and Close.
## Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_ledger): THIS TURN in gold leaf,
## each row a label in Garamond 20 (Roll with its dice) and its amount in Cinzel Bold 20 (a gain gold, a loss danger red),
## its explaining line in Garamond 16 muted, a faint rule between rows, a gold rule, TOTAL with the big number. The panel
## stands on the table's foot, as tall as its rows, up to 8 under the Menu's foot; a turn that does not fit there takes
## the seat card's full height (_seat_rect) over the hint and buttons, and only then do its rows scroll.
func _fill_ledger_card() -> void:
	var i: int = s.turn
	var lg := ledger(i)
	var inner: float = lay.table.size.x - 2.0 * Kit.PANEL_PAD.x
	var parts: Array = []
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", px(8))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := _wpt(_centered(_pb_title("THIS TURN")), inner)
	v.add_child(t)
	parts.append(t.text)
	var rows: Array = []   # each row's [label, amount (signed, or the From total), why lines, dice faces]
	rows.append(["From", str(lg.from), [], []])
	var faces: Array = last_r.get("faces", s.seats[i].last_roll)
	var note := _roll_note(i)
	var notes := [roll_words(faces)]
	if note != "":
		notes.append_array(note.split(" · ", false))   # 0.38.0d: each a whole sentence (_roll_note)
	rows.append(["Roll", _signed_line(int(lg.rows[0][1])), notes, faces])
	for st in turn_steps:
		rows.append([str(st[0]), ledger_amount(st), [str(st[2]) if st.size() > 2 else ""], []])
	for k in rows.size():
		var row: Array = rows[k]
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(2))
		blk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", px(8))
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var a := _garamond_label(str(row[0]), 20, BONE)
		a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.add_child(a)
		# the roll's dice beside its label, wrapping where a long roll is wider than the row (they take the free width)
		var gap := HFlowContainer.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gap.add_theme_constant_override("h_separation", px(3))
		gap.add_theme_constant_override("v_separation", px(3))
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for f in row[3]:
			var dd := _die(int(f), px(LEDGER_DIE_PT), "")
			dd.custom_minimum_size = Vector2.ONE * px(LEDGER_DIE_PT)
			dd.set_meta("ledger_die", true)
			gap.add_child(dd)
		gap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		# one row of dice counted before the first layout (an HFlow reports no height until then); a roll long enough to
		# wrap is measured a row short and its rows scroll
		if not row[3].is_empty():
			gap.custom_minimum_size.y = px(LEDGER_DIE_PT)
		r.add_child(gap)
		var amt: String = str(row[1])
		var col: Color = BONE if k == 0 or amt == "Free" else (DANGER if amt.begins_with("−") else GOLD)
		var b := _cinzel_label(amt, 20.0, col, true)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.set_meta("ledger_amount", amt)
		r.add_child(b)
		blk.add_child(r)
		var shown_label: String = str(row[0])
		if k == 1:
			shown_label = "Roll: " + ", ".join(faces.map(func(f): return str(f)))   # the words the tests and the audit read
		parts.append(shown_label + " " + amt)
		for w in row[2]:
			if str(w) != "":
				blk.add_child(_wpt(_pb_text(str(w), MUTED), inner))
				parts.append(str(w))
		v.add_child(blk)
		if k < rows.size() - 1:
			v.add_child(_ledger_rule(Color(MUTED, 0.3), 0.5))
	v.add_child(_ledger_rule(Color(GOLD, 0.5), 1.0))
	var tr := HBoxContainer.new()
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := _cinzel_label("TOTAL", LEDGER_TOTAL_WORD_PT, Kit.ink("label"), true)
	tw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tw.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tr.add_child(tw)
	var tv := _cinzel_label(str(lg.total), LEDGER_TOTAL_PT, Kit.ink("score"), true)
	tv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(tv)
	tr.set_meta("ledger_total", true)
	v.add_child(tr)
	parts.append("TOTAL %d" % int(lg.total))
	ledger_words = " | ".join(parts)
	# the place: on the table's foot up to 8 under the Menu's foot, else the full height (the seat card's place)
	var full := _seat_rect()
	var fixed: float = 2.0 * Kit.PANEL_PAD.y + 10.0 + LEDGER_LOG_H + 10.0 + 52.0
	# measured in the tree (a wrapped label off it reports no height), then moved into its scroll below
	ledger_card.add_child(v)
	var rows_h: float = v.get_combined_minimum_size().y / pt_k
	ledger_card.remove_child(v)
	var over_table: bool = rows_h + fixed <= lay.table.end.y - full.position.y
	var reach := Rect2(lay.table.position.x, full.position.y, lay.table.size.x, (lay.table.end.y if over_table else full.end.y) - full.position.y)
	var holder := VBoxContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_constant_override("separation", 0)
	_put(ledger_card, holder, reach)
	# a BoxContainer lays its children out in whole pixels: with a whole-pixel height its last child (the card) ends on
	# the holder's foot, and not up to two pixels short of it (seen after Stage 12g's 6 pt shorter table)
	holder.size.y = roundf(holder.size.y)
	holder.custom_minimum_size.y = holder.size.y
	_pb_spacer(holder)
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	holder.add_child(pc)
	ledger_card.set_meta("riser", holder)
	ledger_card.set_meta("full", not over_table)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", px(10))
	pc.add_child(outer)
	var room: float = reach.size.y - fixed
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.custom_minimum_size.y = px(minf(rows_h, room))
	if not over_table:
		wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL   # full height: the rows at the top, the buttons at the foot
	outer.add_child(wrap)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(sc)
	sc.add_child(v)
	ledger_scroll = sc
	ledger_fade = null
	ledger_bar = null
	# Stage 12i: the match log mid-match (it left the Menu in 12h): the same log card the win screen's Match log opens,
	# over this card; its Close comes back here. Pewter, 44 tall, over Close (the gold one, the thing to press).
	outer.add_child(_pb_button("ledger_log", "Match log", _on_log, "outline", LEDGER_LOG_H))
	outer.add_child(_pb_button("ledger_close", "Close", _on_ledger_close, "main"))
	ledger_card.set_meta("scrolls", rows_h > room + 0.5)
	ledger_card.set_meta("rows_room", [rows_h, room])   # points: the rows' height and the room they have (tests, the handoff)
	if rows_h <= room + 0.5:
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		return
	# dragged, as a phone scrolls, with the engine's bar hidden; the cue (Ben's card "Add a fade cue (Rec.)", 10d2)
	var cue := _scroll_cue(sc, v, wrap)
	ledger_fade = cue.fade
	ledger_bar = cue.bar


const LEDGER_DIE_PT := 22.0   # Stage 12j: the ledger's Roll row dice (the 12e mockup's)


## A rule across the ledger's rows (a hairline of this color and height in points).
func _ledger_rule(col: Color, hpt: float) -> ColorRect:
	var rule := ColorRect.new()
	rule.color = col
	rule.custom_minimum_size = Vector2(0, maxf(1.0, px(hpt)))
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


## Stage 12j: the scroll cue the ledger card has had since 10d2, for every list that scrolls (the ledger's rows, the log's
## moves, Test notes' sections): the list fades out over LEDGER_FADE_PT at each edge with more beyond it (a shader on
## the list, which every piece of it shares: use_parent_material), and a thin bar in the kit's warm muted shows beside
## it while it is dragged. sc fills wrap, a plain Control as tall as the list's window. Returns {fade, bar}.
func _scroll_cue(sc: ScrollContainer, content: Control, wrap: Control) -> Dictionary:
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var mat := ShaderMaterial.new()
	mat.shader = _ledger_fade_shader()
	content.material = mat
	for n in content.find_children("*", "CanvasItem", true, false):
		(n as CanvasItem).use_parent_material = true
	var bar := Panel.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(MUTED, 0.8)
	bs.set_corner_radius_all(int(ceil(LEDGER_BAR_PT * pt_k / 2.0)))
	bar.add_theme_stylebox_override("panel", bs)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.modulate.a = 0.0
	wrap.add_child(bar)
	var sync := _EveryFrame.new()
	sync.each = _cue_edges.bind(sc, mat, bar)
	wrap.add_child(sync)
	sc.scroll_started.connect(_cue_drag.bind(sc, mat, bar, true))
	sc.scroll_ended.connect(_cue_drag.bind(sc, mat, bar, false))
	_cue_edges(sc, mat, bar)
	return {"fade": mat, "bar": bar}


const LEDGER_LOG_H := 44.0        # Stage 12i: the ledger card's Match log button
const LEDGER_TOP_PT := 6.0        # the ledger card's top at its tallest: the page's own top margin under the safe area (_frames' y0)
var ledger_fade: ShaderMaterial   # the ledger card's fade on its scrolling rows (null when they do not scroll)
var ledger_bar: Panel             # the thin bar beside them, shown while they are dragged


## A node that calls `each` once a frame while it is in the tree (the ledger card's fade follows its rows' window, which
## moves while the card rises in).
class _EveryFrame extends Node:
	var each: Callable
	func _process(_d: float) -> void:
		if each.is_valid():
			each.call()


## The rows fade out toward an edge of their window (canvas y, the same space as get_global_rect) where more lie beyond.
func _ledger_fade_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform float top_y = 0.0;
uniform float foot_y = 100000.0;
uniform float fade_px = 1.0;
uniform float fade_top = 0.0;
uniform float fade_foot = 0.0;
varying float wy;
void vertex() {
	wy = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}
void fragment() {
	float a = 1.0;
	a *= mix(1.0, smoothstep(top_y, top_y + fade_px, wy), fade_top);
	a *= mix(1.0, 1.0 - smoothstep(foot_y - fade_px, foot_y, wy), fade_foot);
	COLOR.a *= a;
}
"""
	return sh


## Which edges of the ledger card's rows have more beyond them: [above, below].
func ledger_edges() -> Array:
	return scroll_edges(ledger_scroll)


## Which edges of a scrolling list have more beyond them: [above, below].
static func scroll_edges(sc: ScrollContainer) -> Array:
	if sc == null or not is_instance_valid(sc):
		return [false, false]
	var sb := sc.get_v_scroll_bar()
	return [sb.value > 0.5, sb.value < sb.max_value - sb.page - 0.5]


## The cue for where a list is: each edge with more beyond it fades out over LEDGER_FADE_PT, and the bar beside it is as
## long as the part in view is of the whole, at its place. Every frame while the list is up (_EveryFrame).
func _cue_edges(sc: ScrollContainer, mat: ShaderMaterial, bar: Panel) -> void:
	if mat == null or sc == null or not is_instance_valid(sc):
		return
	var e := scroll_edges(sc)
	var r: Rect2 = sc.get_global_rect()
	mat.set_shader_parameter("top_y", r.position.y)
	mat.set_shader_parameter("foot_y", r.end.y)
	mat.set_shader_parameter("fade_px", minf(LEDGER_FADE_PT * pt_k, r.size.y * 0.45))
	mat.set_shader_parameter("fade_top", 1.0 if e[0] else 0.0)
	mat.set_shader_parameter("fade_foot", 1.0 if e[1] else 0.0)
	if bar == null or not is_instance_valid(bar):
		return
	var sb := sc.get_v_scroll_bar()
	var h: float = sc.size.y
	var whole: float = maxf(1.0, sb.max_value - sb.min_value)
	var bh: float = h * clampf(sb.page / whole, 0.1, 1.0)
	var by: float = (h - bh) * clampf(sb.value / maxf(1.0, whole - sb.page), 0.0, 1.0)
	var w: float = LEDGER_BAR_PT * pt_k
	# in the panel's right margin: a third of the way from the list's edge to the panel's rim
	bar.position = Vector2(sc.size.x + Kit.PANEL_PAD.x * pt_k * 0.35 - w / 2.0, by)
	bar.size = Vector2(w, bh)


## The bar shows while the list is dragged and goes when the drag ends: a Quiet fade either way (Reduce Motion keeps it);
## still or headless it shows and goes at once.
func _cue_drag(sc: ScrollContainer, mat: ShaderMaterial, bar: Panel, on: bool) -> void:
	if bar == null or not is_instance_valid(bar):
		return
	_cue_edges(sc, mat, bar)
	if not animate:
		bar.modulate.a = 1.0 if on else 0.0
		return
	var t := bar.create_tween()
	if not on:
		t.tween_interval(0.3)
	t.tween_property(bar, "modulate:a", 1.0 if on else 0.0, QUIET_S)


## The seats the target card has a row for, when an ability that picks a player is armed on the turn screen: every seat
## whose window takes part (a target, or refused with a reason), when at least one can be picked. [] otherwise.
func _target_seats() -> Array:
	if act.is_empty() or view != "turn" or s.phase == Rules.OVER:
		return []
	if act_key() == "bite" and act.by == s.turn:
		return []   # Stage 12f: Bite's targets are tiles on its band card (_table_card)
	var out := []
	var any := false
	for i in s.seats.size():
		var ai := _arm_info(i)
		if ai.get("target", false):
			any = true
			out.append(i)
		elif ai.has("why"):
			out.append(i)
	return out if any else []


## The target card's sentence: what the ability does, in full.
func _target_sentence(k: String) -> String:
	var cfg: Dictionary = s.cfg
	match k:
		"strike":
			return "They choose: lose %d, or lend you a die %s." % [int(cfg.strike_loss), loan_words(int(cfg.strike_rounds))]
		"deal":
			return "They choose: pay you %d, or lend you a die %s." % [int(cfg.deal_pay), loan_words(int(cfg.deal_rounds))]
		"bite":
			return "Steal %d of their points, plus a fifth of their lead over you, %d\u00a0at\u00a0most." % [int(cfg.bite_steal), int(cfg.bite_max)]
		"aura":
			return "Next turn they roll one die twice and keep the lower. You gain %d." % int(cfg.aura_gain)
		"spark":
			# 0.38.0d (c41): out of turn the sheet says whose Spark it is (the turn player's ribbon stays theirs)
			var by_w: int = int(act.get("by", s.turn))   # an act armed on its own turn has no "by"
			var who_w: String = ("%s Spark. " % poss_to(by_w, true)) if by_w != s.turn else ""
			if Rules.spark_loss(cfg) <= 0:
				return who_w + "They reroll their 6, or their 5 if they have no 6. On a 1,\u00a02\u00a0or\u00a03 it scores 0."
			return who_w + "They reroll their 6, or their 5 if they have no 6. On a 1,\u00a02\u00a0or\u00a03 they lose %d." % Rules.spark_loss(cfg)
		"whisper":
			if Rules.whisper_costs(s, act.by, act.key == "grasp"):
				return "Your lowest die swaps for their highest before your roll is scored. Your roll would fall: it costs %d." % int(cfg.whisper_save_cost)
			return "Your lowest die swaps for their highest before your roll is scored."
		"charm":
			return "They lend you one of their dice %s." % loan_words(int(cfg.charm_rounds))
	return ""


## A target card row's words: what picking this player does, or why they cannot be picked.
func _target_row_words(k: String, i: int, info: Dictionary) -> String:
	if info.has("why"):
		return str(info.why)
	var q = s.seats[i]
	var sup: int = int(s.cfg.superiority_loss) if q.sin == "pride" and q.armed and not q.purgatory else 0
	# 0.38.0d (D10): every row says what picking this player does, verb first ("Costs them 50 or lends a die")
	if sup > 0:
		return "Costs %s %d too (Superiority)" % (["you", sup] if act.by == s.turn else [sin_name(act.by), sup])
	match k:
		"strike":
			return "Costs them %d or lends you a die" % int(s.cfg.strike_loss)
		"deal":
			return "Pays you %d or lends you a die" % int(s.cfg.deal_pay)
		"bite":
			return "Steals %d" % Rules.bite_steal_for(s, act.by, i)
		"aura":
			return "Slows their next roll"
		"charm":
			return "Lends you a die"
		"spark":
			var sd: int = _spark_die(i)
			return "Rerolls their %d" % s.seats[i].last_roll[sd] if sd >= 0 else ""
		"whisper":
			var best := Rules.whisper_best(s, act.by, i, act.key == "grasp")
			if not best.is_empty():
				var gave: int = s.seats[act.by].last_roll[best[0]]
				var got: int = s.seats[i].last_roll[best[1]]
				if Rules.whisper_costs(s, act.by, act.key == "grasp"):
					if not Rules.whisper_saves(s, act.by, gave, got, act.key == "grasp"):
						return "Costs %d, still falls" % int(s.cfg.whisper_save_cost)
					return "Swaps your %d for their %d: −%d" % [gave, got, int(s.cfg.whisper_save_cost)]
				var gain: int = Rules.face_score(s.cfg, got) - Rules.face_score(s.cfg, gave)
				return "Swaps your %d for their %d%s" % [gave, got, (": +%d" % gain) if gain > 0 else ""]
	# Spark, Whisper and the rest: the words the windows' badges have said since Stage 7e (Reroll 6, +60: your 1 for 6),
	# capitalized
	var bw := str(info.get("badge", ""))
	return bw.left(1).to_upper() + bw.substr(1)


## The target card (Ben's card "Target card from the button (Rec.)"): on the felt, under the name line, while an ability that
## picks a player is armed: the ability and its cost, what it does, then a row for each player: their window, tag and
## points in their seat color, what picking them does or why not, and PICK (pewter; off with a reason, lit once picked).
## The windows still take the tap. Its rows are the ones the windows show; nothing is decided here.
func _target_card(seats_in: Array, r: Rect2) -> Control:
	var k := act_key()
	var cost: int = 0 if act.key == "grasp" else Rules.cost_now(s, act.by, act.key)
	# Stage 12h (chat's call after 12f-1): the ability's name on one line, its cost or FREE a badge beside it in the
	# tokens' cost line (Cinzel Bold 13, gold as on the armed token); title_w keeps the old words for the tests and the log
	var name_w: String = Sins.ability_name(k).to_upper()
	if k == "spark" and act.by != s.turn:
		# 0.38.0e item 5 (Ben's card "Title it 'Player 3’s Spark' (Recommended)"): out of turn the title names the chooser
		name_w = (seat_name(act.by) + "’s Spark").to_upper()
	var badge_w := ""
	if cost > 0:
		badge_w = "%d POINTS" % cost
	elif act.key != "grasp":
		badge_w = "FREE"   # 0.38.0d (D11): one header pattern, FREE included (Whisper and Spark had no badge)
	var title_w: String = name_w + (" · %d" % cost if cost > 0 else (" · FREE" if badge_w != "" else ""))
	var sentence := _target_sentence(k)
	var n: int = seats_in.size()
	# its height: the header (the title and Cancel, 44), the sentence, the rows; where the card is short the rows are 44
	# (a PICK's height), then the sentence goes, then the gaps close to 4. Stage 12h: always the kit's pewter panel, as
	# every other card (the slim strip edge of 10d2 lost its corner frame); where the kit's 30 top and bottom do not fit,
	# Hubris's 18 (HUBRIS_PAD_Y).
	var head_w := func(iw: float) -> float:   # the room left of Cancel
		return iw - CARD_CANCEL_W - 10.0
	var title_one := func(iw: float) -> bool:
		return _cinzel_w(name_w, 20) + (px(TARGET_BADGE_GAP) + _cinzel_w(badge_w, 13) if badge_w != "" else 0.0) <= px(head_w.call(iw))
	var plan := func(pad: Vector2) -> Dictionary:
		var iw: float = r.size.x - 2.0 * pad.x
		var ih: float = r.size.y - 2.0 * pad.y
		var th: float = 44.0 if _cinzel_w(name_w, 20) <= px(head_w.call(iw)) else maxf(_text_h(_pb_title(title_w), head_w.call(iw)), 44.0)
		var sh: float = _text_h(_pb_text(sentence), iw) if sentence != "" else 0.0
		var need := func(with_s: bool, rh: float, g: float) -> float:
			return th + (g + sh if with_s else 0.0) + n * (g + rh)
		var rh := 52.0
		var g := 8.0
		var ws: bool = sentence != ""
		if need.call(ws, rh, g) > ih:
			rh = 44.0
		if ws and need.call(true, rh, g) > ih:
			ws = false
			if need.call(false, 52.0, g) <= ih:
				rh = 52.0
		if need.call(ws, rh, g) > ih:
			g = 4.0
		return {"pad": pad, "iw": iw, "ih": ih, "row_h": rh, "gap": g, "with_s": ws, "need": need.call(ws, rh, g)}
	var pl: Dictionary = plan.call(Kit.PANEL_PAD)
	var short: bool = pl.need > pl.ih
	if short:
		pl = plan.call(Vector2(Kit.PANEL_PAD.x, HUBRIS_PAD_Y))
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", (pl.pad as Vector2) * pt_k, null, pt_k)
	pc.set_meta("felt_card", "target")
	pc.set_meta("short_pad", short)
	var inner_w: float = pl.iw
	var row_h: float = pl.row_h
	var gap: float = pl.gap
	var with_sentence: bool = pl.with_s
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	pc.add_child(v)
	# Stage 12f: Cancel in the header, beside the title (a Cancel row at the foot did not fit the iPhone at 4 players)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", px(10))
	head.custom_minimum_size = Vector2(0, 44.0 * pt_k)
	head.set_meta("target_head", true)
	# the name and its badge side by side where both fit beside Cancel (Charm); else the badge under the name, both in the
	# header's 44 (Strike, Aura: 273 and 267 of 215 pt on the iPhone; the type is not shrunk: the brief's rule)
	var name_one: bool = _cinzel_w(name_w, 20) <= px(head_w.call(inner_w))
	if name_one:
		var beside: bool = title_one.call(inner_w)
		var tb: BoxContainer = HBoxContainer.new() if beside else VBoxContainer.new()
		tb.alignment = BoxContainer.ALIGNMENT_CENTER
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.add_theme_constant_override("separation", px(TARGET_BADGE_GAP) if beside else 0)
		tb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tb.set_meta("badge_beside", beside)
		var t := _pb_title(name_w)
		t.autowrap_mode = TextServer.AUTOWRAP_OFF
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t.set_meta("target_title", true)
		tb.add_child(t)
		if badge_w != "":
			var bl := _cinzel_label(badge_w, 13, GOLD, true)
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bl.set_meta("target_badge", true)
			tb.add_child(bl)
			if not beside:
				tb.add_theme_constant_override("separation", _under_gap(t, bl))
		head.add_child(tb)
	else:
		# a name wider than the room on its own (none today)
		push_error("the target card: ‘%s’ does not fit one line beside Cancel (%.0f of %.0f pt)" % [name_w, _cinzel_w(name_w, 20) / pt_k, head_w.call(inner_w)])
		var t2 := _wpt(_pb_title(title_w), head_w.call(inner_w))
		t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(t2)
	var cancel := _pb_button("back", "Cancel", _on_back, "outline", 44.0)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_END
	cancel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cancel.custom_minimum_size.x = CARD_CANCEL_W * pt_k
	cancel.set_meta("words", "Cancel")
	head.add_child(cancel)
	v.add_child(head)
	if pl.need > pl.ih:
		push_error("the target card: %d rows do not fit the felt even with 18 pt top and bottom (%.0f of %.0f pt)" % [n, pl.need, pl.ih])
	felt_words = [title_w, sentence if with_sentence else ""]
	if with_sentence:
		var sl := _wpt(_pb_text(sentence, MUTED), inner_w)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(sl)
	target_rows = []
	var pick_w := 84.0
	for i in seats_in:
		var info := _arm_info(i)
		var words := _target_row_words(k, i, info)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(10))
		row.custom_minimum_size = Vector2(0, row_h * pt_k)
		row.set_meta("target_row", i)
		var art_w: float = 34.0 * row_h / 52.0
		# the window beside the words where both fit on one line; else the words have the row
		var room: float = inner_w - pick_w - 10.0
		var words_w: float = room
		if garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x <= px(room - art_w - 10.0):
			words_w = room - art_w - 10.0
			var art := _pb_art(str(s.seats[i].sin), art_w)
			if info.has("why"):
				art.modulate = Color(1, 1, 1, 0.4)
			row.add_child(art)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 0)
		var nm := _cinzel_label("%s · %d" % [seat_tag(i), s.seats[i].points], 16, SEAT_COLORS[i], true)
		col.add_child(nm)
		var wl := _wpt(_garamond_label(words, 16, MUTED if info.has("why") else BONE), words_w)
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(wl)
		row.add_child(col)
		var b := _pb_button("pick%d" % i, "Pick", _on_target.bind(i), "outline", 44.0)
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.custom_minimum_size.x = pick_w * pt_k
		if info.has("why"):
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.45)
		b.set_meta("words", "%s · %s" % [seat_tag(i), words])
		row.add_child(b)
		v.add_child(row)
		target_rows.append({"seat": i, "words": words, "node": row})
	return pc


const TARGET_BADGE_GAP := 8.0   # Stage 12h: between the target card's name and its cost badge, points
const TARGET_UNDER_INK := 4.0   # 0.38.0e step 8 (Ben's card "4 pt between ink (Rec.)"): the name's ink to the cost's under it, points


## 0.38.0e step 8 (Ben's cards "4 pt between ink (Rec.)", session #15, and "Build 4 pt (Recommended)", session #20): the
## separation (pixels) that puts the cost's ink TARGET_UNDER_INK under the name's, the two stacked one line each at their
## own height (a VBox at its children's minimum, no stylebox): the name's line foot below its ink, plus the cost's line top
## above its ink, taken from the glyphs' outlines (_line_ink), so a new font, size or text needs nothing. Logs an error if
## the two lines no longer fit the header's 44 pt.
func _under_gap(name_l: Label, cost_l: Label) -> int:
	var nf: Font = name_l.get_theme_font("font")
	var cf: Font = cost_l.get_theme_font("font")
	var nh: float = nf.get_height(name_l.get_theme_font_size("font_size"))
	var ch: float = cf.get_height(cost_l.get_theme_font_size("font_size"))
	var now: float = (nh - _line_ink(name_l).end.y) + _line_ink(cost_l).position.y
	var sep := int(round(TARGET_UNDER_INK * pt_k - now))
	if nh + sep + ch > 44.0 * pt_k + 0.5:
		push_error("the target card: ‘%s’ over ‘%s’ with %.0f pt between their ink is %.1f pt, over the header’s 44" % [name_l.text, cost_l.text, TARGET_UNDER_INK, (nh + sep + ch) / pt_k])
	return sep


## Hubris's odds as words for the ten marks: n in 10 to win and the rest to lose, "Under 1 in 10" and "Over 9 in 10" at
## the ends, so the two lines always add up to the marks.
func odds_words(pct: int) -> Array:
	var n: int = int(round(pct / 10.0))
	if n == 0 and pct > 0:
		return ["Under 1 in 10", "Over 9 in 10"]
	if n == 10 and pct < 100:
		return ["Over 9 in 10", "Under 1 in 10"]
	return ["About %d in 10" % n, "About %d in 10" % (10 - n)]


## The Hubris card (Ben's card "Marks + words (Rec.)"): on the felt from the line under the score while Hubris is armed before the
## roll: HUBRIS, what the roll must beat and with how many dice, ten marks with the chance to win filled, and the two
## outcomes in words.
func _hubris_card(r: Rect2) -> Control:
	var p = s.seats[s.turn]
	var bar := Rules.hubris_target(s)
	var n_seats: int = s.seats.size()
	var prev: int = (s.turn + n_seats - 1) % n_seats
	var pct := hubris_odds(p.dice, bar, p.lethargic)
	var ow := odds_words(pct)
	# Stage 12f: the big card holds its own buttons, with HUBRIS_PAD_Y top and bottom (the kit's 30 left no gaps)
	var pad := Vector2(Kit.PANEL_PAD.x, HUBRIS_PAD_Y)
	var inner_w: float = r.size.x - 2.0 * pad.x
	var sentence := "With your %s." % dice_text(p.dice)
	if not s.seats[prev].last_roll.is_empty() and bar == int(s.seats[prev].last_score):
		# 0.38.0d (D15): a sentence (it opened with a parenthetical)
		sentence = "Roll your %s to beat %s’s last roll." % [dice_text(p.dice), seat_name(prev)]
		if _text_h(_pb_text(sentence), inner_w) > PB_LINE:
			sentence = "Roll your %s to beat %s’s last roll." % [dice_text(p.dice), seat_tag(prev)]   # a long name: its tag, on one line
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", pad * pt_k, null, pt_k)
	pc.set_meta("felt_card", "hubris")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(HUBRIS_GAP))
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(v)
	var t := _wpt(_pb_title("HUBRIS"), inner_w)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var beat := _cinzel_label("BEAT %d" % bar, 40, Kit.ink("score"), true)
	beat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	beat.set_meta("hubris_beat", true)
	v.add_child(beat)
	var sl := _wpt(_pb_text(sentence), inner_w)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sl)
	var marks := _Marks.new()
	marks.count = 10
	marks.filled = int(round(pct / 10.0))
	marks.on = GOLD
	marks.off = MUTED
	marks.k = pt_k
	marks.custom_minimum_size = Vector2(0, HUBRIS_METER * pt_k)
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(marks)
	felt_marks = marks
	var win := "%s: the roll scores %d more." % [ow[0], int(s.cfg.hubris_win_add)]
	var lose := "%s: it scores 0." % ow[1]
	var chance: String = ow[0].trim_prefix("About ")
	# the emphasis as mocked (Stage 10d2): the chance to win in bold gold, the 80 in bold, the 0 red
	var win_bb := "%s[b][color=#%s]%s[/color][/b]: the roll scores [b]%d more[/b]." % [ow[0].trim_suffix(chance), GOLD.to_html(false), chance, int(s.cfg.hubris_win_add)]
	var lose_bb := "%s: it scores [color=#%s]0[/color]." % [ow[1], DANGER.to_html(false)]
	felt_rich = []
	for bb in [win_bb, lose_bb]:
		var l := _rich_text(bb, 16, BONE, inner_w)
		l.set_meta("rich", true)
		v.add_child(l)
		felt_rich.append(l)
	felt_words = ["HUBRIS", "BEAT %d" % bar, sentence, win, lose]
	# Cancel (pewter) and Roll with Hubris (the gold frame: the one thing to press), 44 tall, clear of the panel's corners
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	var edge := MarginContainer.new()
	# Stage 12h (chat's call after 12f-1): Roll with Hubris's right fleur ends HUBRIS_FLEUR_CLEAR clear of the corner
	# ornament's metal (Kit.panel_reach: how far in it reaches at its widest); at HUBRIS_BTN_IN it was about 2 pt clear
	var right_in: float = maxf(HUBRIS_BTN_IN, Kit.panel_reach(r.size * pt_k, pt_k) / pt_k + HUBRIS_FLEUR_CLEAR)
	edge.add_theme_constant_override("margin_left", px(HUBRIS_BTN_IN - pad.x))
	edge.add_theme_constant_override("margin_right", px(right_in - pad.x))
	edge.set_meta("hubris_right_in", right_in)
	edge.add_child(row)
	var cancel := _pb_button("back", "Cancel", _on_back, "outline", 44.0)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	cancel.custom_minimum_size.x = CARD_CANCEL_W * pt_k
	cancel.set_meta("words", "Cancel")
	row.add_child(cancel)
	var roll := Button.new()
	roll.focus_mode = Control.FOCUS_NONE
	roll.text = "Roll with Hubris"
	roll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll.custom_minimum_size.y = 44.0 * pt_k
	_kit_primary(roll, 44.0 * pt_k)
	var roll_w: float = inner_w - (HUBRIS_BTN_IN - pad.x) - (right_in - pad.x) - CARD_CANCEL_W - 8.0
	_fit_name(roll, 16, frame_words_px(px(roll_w), 44.0 * pt_k), true)
	roll.pressed.connect(_on_roll)
	roll.set_meta("key", "roll")
	roll.set_meta("words", "Roll with Hubris · Beat %d: about %d%%. Win: +%d. Lose: 0." % [bar, pct, int(s.cfg.hubris_win_add)])
	btn["roll"] = roll
	row.add_child(roll)
	v.add_child(edge)
	var need: float = _text_h(_pb_title("HUBRIS"), inner_w) + HUBRIS_BEAT_H + _text_h(_pb_text(sentence), inner_w) + HUBRIS_METER + _text_h(_pb_text(win), inner_w) + _text_h(_pb_text(lose), inner_w) + 44.0 + 6.0 * HUBRIS_GAP
	pc.set_meta("need_pt", need)
	if need > r.size.y - 2.0 * pad.y:
		push_error("the Hubris card does not fit the felt (%.0f of %.0f pt)" % [need, r.size.y - 2.0 * pad.y])
	return pc


const HUBRIS_PAD_Y := 18.0    # Stage 12f: the Hubris card's padding top and bottom, points (the kit's panel has 30)
const HUBRIS_GAP := 4.0       # between its lines
const HUBRIS_METER := 16.0    # the ten marks' height
const HUBRIS_BEAT_H := 36.0   # BEAT n's line (Cinzel Bold 40)
const HUBRIS_BTN_IN := 30.0   # its buttons this far in from the panel's sides, clear of the corner ornaments
const HUBRIS_FLEUR_CLEAR := 6.0   # Stage 12h: Roll with Hubris's right fleur at least this far from the corner ornament's metal
const CARD_CANCEL_W := 84.0   # Cancel on a card (a PICK's width)


## Ten marks in a row: the first `filled` gold, the rest outlined (drawn: not one more box on the table).
class _Marks extends Control:
	var count := 10
	var filled := 0
	var on := Color.WHITE
	var off := Color.GRAY
	var k := 1.0
	func _draw() -> void:
		var gap: float = 6.0 * k
		var side: float = minf(size.y, (size.x - gap * (count - 1)) / count)
		var x0: float = (size.x - (side * count + gap * (count - 1))) / 2.0
		for j in count:
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(int(round(4.0 * k)))
			if j < filled:
				sb.bg_color = on
			else:
				sb.bg_color = Color(0, 0, 0, 0)
				sb.border_color = Color(off, 0.8)
				sb.set_border_width_all(maxi(1, int(round(1.5 * k))))
			draw_style_box(sb, Rect2(x0 + j * (side + gap), (size.y - side) / 2.0, side, side))


## The felt's card for this build of the turn screen, placed on the controls layer, and its Notice motion: it rises in
## when it is new; the one it replaces fades out where it was (a ghost of the last page's card, its buttons off).
func _felt_cards(ui: Control, seats_in: Array) -> void:
	var old: Control = felt_card if felt_card != null and is_instance_valid(felt_card) else null
	felt_card = null
	felt_words = []
	felt_marks = null
	felt_rich = []
	target_rows = []
	var key := ""
	var tbl: Rect2 = lay.table
	# the foot: the hint's foot where the hint is under the table (every layout today), else the table's
	var foot: float = lay.hint.end.y if lay.hint.position.y >= tbl.end.y - 0.5 else tbl.end.y
	if not seats_in.is_empty():
		# under the score (Ben's card "Start under the score (Rec.)", after 10d's first half): Stage 12g, under the score
		# bar (_under_bar), so the bar stays in view
		var top: float = _under_bar()
		var r := Rect2(tbl.position.x, top, tbl.size.x, foot - top)
		felt_card = _target_card(seats_in, r)
		_put(ui, felt_card, r)
		key = "target:%s:%d:%d" % [act.key, int(act.by), s.turn_count]
	elif s.phase == Rules.FATE and not act.is_empty() and act.by == s.turn and act_key() == "hubris":
		var top2: float = _under_bar()   # Stage 12g: under the score bar, as the target card
		var r2 := Rect2(tbl.position.x, top2, tbl.size.x, foot - top2)
		felt_card = _hubris_card(r2)
		_put(ui, felt_card, r2)
		key = "hubris:%d" % s.turn_count
	if felt_card != null and title != null and is_instance_valid(title) and title.has_meta("hint"):
		title.visible = false   # the card is over the hint's place and says what it would
	if key != felt_seen and animate:
		if felt_card != null:
			_notice_in(felt_card)
		if old != null and felt_seen != "":
			var par := old.get_parent()
			if par != null:
				par.remove_child(old)
			ui.add_child(old)
			old.set_meta("felt_ghost", true)
			_moment()   # its own NOTICE_OUT fade, below
			old.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for b in _buttons_in(old):
				b.disabled = true
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tw := old.create_tween()
			tw.tween_property(old, "modulate:a", 0.0, NOTICE_OUT)
			tw.tween_callback(old.queue_free)
	felt_seen = key


## Spark of Rage on another player's turn, named (Ben's card "All of it (Rec.)"): the seat Wrath's strip names, the turn
## player, when Wrath (seat i, not the turn player) may Spark their roll of this turn now and it shows a 5 or 6; -1 if
## not. Other targets (a rival's older roll) keep the old way: Spark arms and a window is tapped.
func spark_named(i: int) -> int:
	if s == null or i < 0 or i >= s.seats.size() or i == s.turn or view != "turn" or not act.is_empty():
		return -1
	if s.seats[i].sin != "wrath" or (s.phase != Rules.GAMBIT and s.phase != Rules.END):
		return -1
	var t: int = s.turn
	var j := _spark_die(t)
	if j < 0 or Rules.block(s, "spark", {"by": i, "target": t, "index": j}) != "":
		return -1
	# named only when the turn player is its one target: with another player's roll open to it too, naming one would
	# hide the other, so it arms and a player is picked as before
	for o in s.seats.size():
		if o != i and o != t:
			var jo := _spark_die(o)
			if jo >= 0 and Rules.block(s, "spark", {"by": i, "target": o, "index": jo}) == "":
				return -1
	return t


## SPARK P1's 6 tapped: Spark of Rage on that die, at once.
func _on_spark_named(by: int, t: int) -> void:
	if spark_named(by) != t:
		_refresh()
		return
	_on_ability("spark", by, {"target": t, "index": _spark_die(t)})
	_step()


## The ember glow on Wrath's window while its Spark is named in the strip: a warm light round the arch and a few embers
## rising over it. Drawn, no picture; held still (the embers at rest) while motion is held.
class _SparkGlow extends Control:
	var col := Color(1.0, 0.56, 0.22)
	var k := 1.0
	var t := 0.0
	var moving := false
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _ready() -> void:
		set_process(moving)
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _arch(inset: float) -> PackedVector2Array:
		var r: float = size.x / 2.0 - inset
		var c := Vector2(size.x / 2.0, size.x / 2.0)
		var pts := PackedVector2Array()
		pts.append(Vector2(inset, size.y - inset))
		for n in 33:
			var a: float = PI + PI * n / 32.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		pts.append(Vector2(size.x - inset, size.y - inset))
		pts.append(pts[0])
		return pts
	## 0.38.0e item 6 (Ben's card "Soft glow on the arch (Recommended)"): a feathered glow round the whole window, its arch,
	## sides and feet, in place of three flat bands (1.5, 4 and 6.5 points out, at 0.30, 0.22 and 0.14). Thin outlines
	## FEATHER_STEP apart from the window's edge to FEATHER_REACH points out, each fainter by a smooth falloff from
	## FEATHER_PEAK, the old inner band's strength (smoothstep, so it fades out with no edge). Posture B (starting values, Ben judges the 2x crops on the phone):
	## reach the old bands' outer edge (7.75), peak 0.30; if it reads as a hard line, lower the peak or widen the reach.
	const FEATHER_REACH := 7.75
	const FEATHER_STEP := 0.75
	const FEATHER_PEAK := 0.30
	func _draw() -> void:
		var n_steps: int = int(ceil(FEATHER_REACH / FEATHER_STEP))
		for n in n_steps:
			var d: float = (n + 0.5) * FEATHER_STEP
			var fall: float = 1.0 - smoothstep(0.0, FEATHER_REACH, d)
			draw_polyline(_arch(-d * k), Color(col, FEATHER_PEAK * fall), FEATHER_STEP * k, true)
		for e in 7:
			var ph: float = fmod(t * 0.3 + e / 7.0, 1.0) if moving else fmod(e * 0.37, 1.0)
			var x: float = size.x * (0.15 + 0.7 * fmod(e * 0.618, 1.0))
			var y: float = size.x * 0.22 - ph * size.x * 0.32
			draw_circle(Vector2(x, y), 1.6 * k, Color(col.lightened(0.35), 0.85 * sin(ph * PI)))


## The match log card: every move, newest first, scrolling; Copy log and Close.
func _fill_log_card() -> void:
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_log): MATCH LOG in gold leaf on
	# the Menu's line, its explaining line, the moves as small framed cards on the kit's panel, scrolling inside it with
	# the scroll cue (_scroll_cue), and Copy log and Close fixed under it. The same from the win screen, Last match and
	# the ledger card's Match log (mid-match the Menu stays live at the title's right: nothing here takes its taps).
	var cw: float = _pb_width()
	var x0: float = (lay.w - cw) / 2.0
	var title := _centered(_pb_title("MATCH LOG"))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(log_card, title, Rect2(x0, 6.0, cw, 44.0))
	var sub_words := "Every move, newest first. R is the round."   # Stage 12j (Ben's card after 12j steps 2b-4, "Drop 'in brackets' (Rec.)")
	var sub := _wpt(_centered(_pb_text(sub_words, MUTED)), cw)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: float = _text_h(_pb_text(sub_words, MUTED), cw)
	_put(log_card, sub, Rect2(x0, 6.0 + 44.0 + 6.0, cw, sh))
	var foot: float = lay.h - 8.0 - 52.0
	var ftop: float = 6.0 + 44.0 + 6.0 + sh + 10.0
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(frame, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	_put(log_card, frame, Rect2(x0, ftop, cw, foot - 12.0 - ftop))
	frame.set_meta("subject", true)
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(wrap)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.set_meta("log_scroll", true)
	wrap.add_child(sc)
	log_scroll = sc
	log_list = VBoxContainer.new()
	log_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_list.add_theme_constant_override("separation", px(LOG_CARD_GAP))
	log_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.add_child(log_list)
	_fill_log(cw - 2.0 * Kit.PANEL_PAD.x)
	log_cue = _scroll_cue(sc, log_list, wrap)
	copy_btn = _pb_button("copy_log", copy_words, _on_copy_log)
	log_close_btn = _pb_button("close_log", "Close", _on_close_log, "main")
	_put(log_card, _pb_row([copy_btn, log_close_btn]), Rect2(x0, foot, cw, 52.0))
	_page_bg(log_card, Rect2(x0, ftop, cw, foot - 12.0 - ftop))


const LOG_CARD_GAP := 6.0   # Stage 12j: between two of the log's move cards
var log_scroll: ScrollContainer   # Stage 12j: the log's moves (the tests scroll it)
var log_cue := {}                 # its scroll cue: {fade, bar}


## The log card's list: the shown log's header, then its moves newest first, each a small framed card (Stage 12j): a head
## in Cinzel Bold 13 gold ("R4 · PLAYER 1 (WRATH)", MATCH for the header), the move in Garamond 16, then its change and
## total (and any other player's) in muted Garamond 16. Each card keeps its line as the copy writes it (meta "line").
func _fill_log(iw: float) -> void:
	var lg = shown_log if shown_log != null else log
	if lg.header != "":
		log_list.add_child(_log_entry("MATCH", lg.header, "", lg.header, iw))
	for i in range(lg.entries.size() - 1, -1, -1):
		var e: Dictionary = lg.entries[i]
		var parts := ["%s, total %d" % [MatchLog.signed(int(e.delta)), int(e.total)]]
		for o in e.get("others", []):
			parts.append("%s %s, total %d" % [o[0], MatchLog.signed(int(o[1])), int(o[2])])
		var text: String = str(e.text)
		var at: String = MatchLog.clock_text(float(e.at)) if e.has("at") else ""   # Stage 13e: its time into the match
		log_list.add_child(_log_entry("R%d · %s" % [int(e.round), str(e.who).to_upper()], text.left(1).to_upper() + text.substr(1), "; ".join(parts), MatchLog.line(e, true), iw, at))
	if lg.entries.is_empty():
		var none := _wpt(_pb_text("Nothing has happened yet.", MUTED), iw)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12c: a single line, centered (lists stay left)
		none.set_meta("line", none.text)
		log_list.add_child(none)


## at (Stage 13e): the move's time into the match ("1:05"), in muted Cinzel Bold 13 at the head row's right, beside the
## round and the player (the head wraps in what is left); "" for the header and for an entry saved before the times.
func _log_entry(head: String, move: String, change: String, line: String, iw: float, at := "") -> PanelContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "inset_wood", Vector2(10.0, 8.0) * pt_k, Color(Kit.MUTED, 0.6), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	pc.set_meta("line", line)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(v)
	var h := _cinzel_label(head, 13.0, Kit.ink("label"), true)
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.set_meta("log_head", true)
	if at == "":
		_wpt(h, iw - 20.0)
		v.add_child(h)
	else:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(8))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tl := _cinzel_label(at, 13.0, MUTED, true)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tl.set_meta("log_time", true)
		var tw: float = ceilf(_cinzel_w(at, 13.0) / pt_k) + 1.0   # points (_cinzel_w measures pixels)
		tl.custom_minimum_size.x = px(tw)
		_wpt(h, iw - 20.0 - 8.0 - tw)
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(h)
		row.add_child(tl)
		v.add_child(row)
	v.add_child(_wpt(_pb_text(move), iw - 20.0))
	if change != "":
		v.add_child(_wpt(_pb_text(change, MUTED), iw - 20.0))
	return pc


func _fill_confirm() -> void:
	var v := _pb_compact(confirm_card)
	confirm_title = _pb_title(str(confirm_words[0]))
	confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12b: a card's title and sentences centered
	v.add_child(confirm_title)
	confirm_text = _pb_text(str(confirm_words[1]))
	confirm_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(confirm_text)
	confirm_yes_btn = _pb_button("confirm_yes", str(confirm_words[2]), _on_confirm_yes, str(confirm_words[4]))
	v.add_child(confirm_yes_btn)
	confirm_no_btn = _pb_button("confirm_no", str(confirm_words[3]), _on_confirm_no)
	v.add_child(confirm_no_btn)


func _fill_game_menu() -> void:
	var v := _pb_compact(game_menu)
	var t := _pb_title("Menu")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	# Stage 12h (the brief for 12h): How to play, Restart match, Return to main menu, Close, each 44 tall; Close is last
	# (Stage 12i: what was under it moved to Settings). Match log and
	# Back to Sin selection are gone from here (the log: the win screen's Match log and the main menu's Last match).
	# Return to main menu saves the match and goes at once (Stage 12i, return_to_main); Restart still asks first.
	var items: Array = [["menu_rules", "How to play", _on_menu_rules], ["menu_restart", "Restart match", _ask_restart],
			["menu_main", "Return to main menu", return_to_main], ["menu_close", "Close", _on_menu_close]]
	if s != null and s.phase == Rules.OVER:
		# 0.38.0e item 14 (Ben's card "'Change Sins' + no Restart there (Recommended)"): from the win page Rematch is on
		# the page, so the Menu leaves Restart match out; mid-match it keeps it
		items.remove_at(1)
	if practice != null:
		# Stage 10e: in the practice, Leave practice ("Leave the practice?", as Skip) stands for the ways out
		items = [["menu_rules", "How to play", _on_menu_rules], ["menu_leave", "Leave practice", practice.ask_leave], ["menu_close", "Close", _on_menu_close]]
	for it in items:
		v.add_child(_pb_button(it[0], it[1], it[2], "outline", MENU_BTN_H))
	# Stage 12i: Show tips again and Reduce motion moved to the main menu's Settings sheet (_fill_settings), and the divider
	# over them went with them


const MENU_BTN_H := 44.0   # Stage 12h: the in-match Menu's buttons


## Stage 12i: the Settings sheet (Ben's card "C, bottom sheet (Rec.)"; mockup C, scratch/stage12h/settings_mock.gd
## _mock_c): from SETTINGS on the main menu, over the room dimmed at SETTINGS_DIM. The pewter panel from 8 pt in from
## each side, standing on the safe bottom and reaching the screen's foot; inside, the title, then a row each: Reduce
## motion (an On/Off pill), Show tips again (Show), in a test build Test notes (Open), then LATER and the rows still to
## come, dimmed (Sound, Music, Restore purchases), then Done in the gold frame. A row with a line under its label is
## SETTINGS_ROW_SUB tall, a later row SETTINGS_ROW_LATER. A tap outside the sheet does nothing (the dim takes it); Done
## closes it (_on_settings_done). Its height is settings_height().
const SETTINGS_DIM := 0.45
const SETTINGS_PAD_Y := 22.0
const SETTINGS_TITLE_H := 30.0
const SETTINGS_TITLE_GAP := 6.0
const SETTINGS_ROW_SUB := 66.0
const SETTINGS_ROW_LATER := 52.0
const SETTINGS_LATER_LABEL := 20.0
## Space over LATER, so it sits as far under the row above as one row's label sits under the line above it (measured at
## 1:1 on the iPhone, a second line's baseline to the next cap top: 27.7 pt between two rows, 19.7 to LATER without it).
const SETTINGS_LATER_GAP := 8.0
const SETTINGS_DONE_GAP := 12.0
const SETTINGS_CTRL_H := 44.0
const SETTINGS_ACTION_W := 88.0
const SETTINGS_SWITCH_W := SETTINGS_ACTION_W   # 0.38.0d (D20): it was 72, narrower than Show and Open
## 0.38.0c (audit row 9): the rows still to come (Sound, Music, Restore purchases) are hidden until they work; "Restore
## purchases: Later" read as broken. The sheet lays them out again when this lists them.
const SETTINGS_LATER: Array = []


## The sheet's height, layout points: 268 without the Test notes row, 334 with it (0.38.0c: no Later rows) (it stands SETTINGS_FOOT over the safe bottom).
static func settings_height(notes_row: bool) -> float:
	var live: int = 3 if notes_row else 2
	var later: float = 0.0 if SETTINGS_LATER.is_empty() else SETTINGS_LATER_GAP + SETTINGS_LATER_LABEL + SETTINGS_LATER.size() * SETTINGS_ROW_LATER
	return SETTINGS_PAD_Y + SETTINGS_TITLE_H + SETTINGS_TITLE_GAP + live * SETTINGS_ROW_SUB + later + SETTINGS_DONE_GAP + SETTINGS_CTRL_H + SETTINGS_PAD_Y


## 0.38.0c fault 15: the sheet stands this far over the safe bottom (Stage 12i took it to the screen's foot, and its rim
## then lay in the home bar's area; Ben's card after the 0.38.0 recheck)
const SETTINGS_FOOT := 8.0


func _fill_settings() -> void:
	var hh: float = settings_height(test_notes)
	var w: float = lay.w - 16.0
	var x := 8.0
	var y: float = lay.h - SETTINGS_FOOT - hh
	var sheet := Control.new()
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.name = "SettingsSheet"
	_put(settings_card, sheet, Rect2(0, y, lay.w, hh))
	settings_sheet = sheet
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", Kit.style("panel_pewter", Color.WHITE, Vector2.ZERO, null, pt_k))
	_put(sheet, panel, Rect2(x, 0, w, hh))
	var px0: float = x + Kit.PANEL_PAD.x
	var inner: float = w - 2.0 * Kit.PANEL_PAD.x
	var cy: float = SETTINGS_PAD_Y
	var title := _pb_title("Settings", BONE, 22.0)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(sheet, title, Rect2(px0, cy, inner, SETTINGS_TITLE_H))
	cy += SETTINGS_TITLE_H + SETTINGS_TITLE_GAP
	# Reduce motion: the game's own switch (Stage 8b), saved between launches. While the phone itself says on, it shows
	# on and cannot be turned off here.
	var sys: bool = reduce_from(DisplayServer.accessibility_should_reduce_animation())
	var on: bool = reduce_setting or sys
	var rows: Array = [["set_motion", "Reduce motion", "Fewer moving pictures. Fades stay.", "On" if on else "Off", _on_menu_motion, SETTINGS_SWITCH_W, "chosen" if on else "outline", sys],
		["set_tips", "Show tips again", "Every tip shows once more.", "Show", _on_tips_again, SETTINGS_ACTION_W, "outline", false]]
	if test_notes:
		rows.append(["set_notes", "Test notes", "What to check in this build.", "Open", _on_notes, SETTINGS_ACTION_W, "outline", false])
	for i in rows.size():
		var r: Array = rows[i]
		if i > 0:
			_settings_hair(sheet, px0, cy, inner)
		var name := _garamond_label(r[1], 17, BONE)
		name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, name, Rect2(px0, cy + 6.0, inner - 100.0, 26.0))
		var sub := _garamond_label(r[2], 16, MUTED)
		sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, sub, Rect2(px0, cy + 34.0, inner - 100.0, 24.0))
		var b := _pb_button(r[0], r[3], r[4], r[6], SETTINGS_CTRL_H)
		b.disabled = r[7]
		b.set_meta("row", r[1])
		_put(sheet, b, Rect2(px0 + inner - r[5], cy + (SETTINGS_ROW_SUB - SETTINGS_CTRL_H) / 2.0, r[5], SETTINGS_CTRL_H))
		cy += SETTINGS_ROW_SUB
	if not SETTINGS_LATER.is_empty():
		cy += SETTINGS_LATER_GAP
		var later := _cinzel_label("LATER", 13, GOLD, true)
		later.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, later, Rect2(px0, cy, inner, SETTINGS_LATER_LABEL))
		cy += SETTINGS_LATER_LABEL
	for i in SETTINGS_LATER.size():
		if i > 0:
			_settings_hair(sheet, px0, cy, inner)
		var l := _garamond_label(SETTINGS_LATER[i], 17, MUTED)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_meta("later", true)
		_put(sheet, l, Rect2(px0, cy, inner - 100.0, SETTINGS_ROW_LATER))
		var soon := _cinzel_label("Later", 13, MUTED, true)
		soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		soon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, soon, Rect2(px0 + inner - SETTINGS_ACTION_W, cy, SETTINGS_ACTION_W, SETTINGS_ROW_LATER))
		cy += SETTINGS_ROW_LATER
	cy += SETTINGS_DONE_GAP
	var done := _pb_button("settings_done", "Done", _on_settings_done, "main", SETTINGS_CTRL_H)
	_put(sheet, done, Rect2(px0 + 30.0, cy, inner - 60.0, SETTINGS_CTRL_H))
	if absf(cy + SETTINGS_CTRL_H + SETTINGS_PAD_Y - hh) > 0.01:
		push_error("_fill_settings: the rows add up to %.2f, settings_height says %.2f" % [cy + SETTINGS_CTRL_H + SETTINGS_PAD_Y, hh])


## A hairline between two of the sheet's rows (the mock's: muted at 0.35, half a point, at least a pixel).
func _settings_hair(parent: Control, x: float, y: float, w: float) -> void:
	var c := ColorRect.new()
	c.color = Color(MUTED, 0.35)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(parent, c, Rect2(x, y, w, maxf(0.5, 1.0 / pt_k)))


## Test notes: the file on a card, in its shape (notes_items): the heading in gold Cinzel, a section's label in bone
## Cinzel, each item a bullet with its words hung clear of the dot, an item's lead phrase in gold Cinzel 13 over its
## sentence in bone Garamond 16. The list scrolls when it is longer than the card. Gold here is small and not a
## button: the one gold frame is still Close.
## A sentence whose last two words are joined by a no-break space, so a wrap never leaves its last word alone on a line
## (Stage 11a, carried from 10d3: "again." alone on the Test notes card). The text server keeps U+00A0 unbroken
## (tests/table_stage9_11_test.gd's test_stage11a_notes measures every note's last line).
static func no_widow(text: String) -> String:
	var at: int = text.rfind(" ")
	if at <= 0 or text.count(" ") < 3:
		return text
	# Stage 12j: a hyphen in the last word is a break too ("left-aligned." ended a line alone as "aligned."): there it is
	# the non-breaking hyphen (U+2011, in EB Garamond)
	return text.substr(0, at) + "\u00A0" + text.substr(at + 1).replace("-", "\u2011")


func _fill_notes() -> void:
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_notes): TEST NOTES in gold leaf,
	# the version line in Cinzel Bold 13 gold, then each section in its own framed panel (its label in Cinzel Bold 16 gold,
	# each note's lead phrase in Cinzel Bold 13 gold over its sentence in Garamond 16), scrolling between the fixed title
	# and the foot with the scroll cue (_scroll_cue); Performance readout (pewter) and Close (gold) fixed at the foot.
	var cw: float = _pb_width()
	var x0: float = (lay.w - cw) / 2.0
	var t := _centered(_pb_title("Test notes"))
	t.uppercase = true
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(notes_card, t, Rect2(x0, 6.0, cw, 44.0))
	notes_shown = notes_items(notes_words())
	var y: float = 6.0 + 44.0 + 4.0
	var k := 0
	if not notes_shown.is_empty() and str(notes_shown[0].kind) == "head":
		var hd := _wpt(_centered(_cinzel_label(str(notes_shown[0].words), 13.0, Kit.ink("label"), true)), cw)
		hd.uppercase = true
		hd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hd.set_meta("note", "head")
		var hh: float = _text_h(_cinzel_label(str(notes_shown[0].words).to_upper(), 13.0, GOLD, true), cw)
		_put(notes_card, hd, Rect2(x0, y, cw, hh))
		y += hh + 12.0
		k = 1
	var foot: float = lay.h - 8.0 - 52.0 - 8.0 - NOTES_PERF_H
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(notes_card, wrap, Rect2(x0, y, cw, foot - 12.0 - y))
	notes_scroll = ScrollContainer.new()
	notes_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	notes_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(notes_scroll)
	notes_list = VBoxContainer.new()
	notes_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes_list.add_theme_constant_override("separation", px(8))
	notes_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notes_scroll.add_child(notes_list)
	var iw: float = cw - 2.0 * NOTES_PAD
	var sec: VBoxContainer = null
	var rows: Array = screen_now_rows() + notes_shown.slice(k)   # the screen readout's own panel first (Duo plan step 1)
	k = 0
	while k < rows.size():
		var it: Dictionary = rows[k]
		var ends_screen: bool = k > 0 and rows[k - 1].get("screen", false) and not it.get("screen", false)   # the readout's panel holds only the readout
		if str(it.kind) == "label" or sec == null or ends_screen:
			var pc := PanelContainer.new()
			pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			Kit.panel(pc, "inset_wood", Vector2(NOTES_PAD, 10.0) * pt_k, Color(Kit.MUTED, 0.6), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
			pc.set_meta("notes_section", true)
			notes_list.add_child(pc)
			sec = VBoxContainer.new()
			sec.add_theme_constant_override("separation", px(8))
			sec.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pc.add_child(sec)
		var node: Control
		match str(it.kind):
			"label":
				node = _wpt(_cinzel_label(str(it.words), 16.0, Kit.ink("label"), true), iw)
				(node as Label).uppercase = true
				(node as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			"item":
				var col := VBoxContainer.new()
				col.add_theme_constant_override("separation", px(2))
				col.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if str(it.lead) != "":
					var ld := _wpt(_cinzel_label(str(it.lead), 13.0, Kit.ink("label"), true), iw)
					ld.uppercase = true
					ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					col.add_child(ld)
				col.add_child(_wpt(_pb_text(no_widow(str(it.words))), iw))
				node = col
			_:
				node = _wpt(_pb_text(no_widow(str(it.words))), iw)
		node.set_meta("screen_note" if it.get("screen", false) else "note", str(it.kind))   # "note" stays one node a line of the file
		sec.add_child(node)
		k += 1
	notes_cue = _scroll_cue(notes_scroll, notes_list, wrap)
	wrap.set_meta("full_h", (foot - 12.0 - y) * pt_k)
	notes_list.sort_children.connect(_notes_trim.bind(wrap))   # after the list places its sections
	# Stage 10a: the performance readout's switch, pewter, lit with a bone rim while on (as the Menu's Reduce motion)
	var perf_b := _pb_button("notes_perf", "Performance readout: %s" % ("On" if perf_setting else "Off"), _on_notes_perf, "chosen" if perf_setting else "outline", NOTES_PERF_H)
	_put(notes_card, perf_b, Rect2(x0, foot, cw, NOTES_PERF_H))
	notes_close_btn = _pb_button("notes_close", "Close", _on_notes_close, "main")
	_put(notes_card, notes_close_btn, Rect2(x0, lay.h - 8.0 - 52.0, cw, 52.0))
	wrap.set_meta("subject", true)
	_page_bg(notes_card, Rect2(x0, y, cw, foot - 12.0 - y))   # the candlelight, on the notes


## 0.38.0c fault 16: the notes' window as laid out (full_h, pixels) ends where it is, unless its foot falls on a section
## above that section's first line (its top rim, an empty frame under the scroll cue's fade, on the 15 Pro Max): then
## it ends at the section before (the gap left over sits above the Performance readout). Run when the list is laid out.
func _notes_trim(wrap: Control) -> void:
	if not is_instance_valid(wrap) or not is_instance_valid(notes_list):
		return
	var full: float = wrap.get_meta("full_h")
	var cut: float = full
	var sep: float = notes_list.get_theme_constant("separation")
	for pc in notes_list.get_children():
		var c := pc as Control
		if c == null or c.position.y >= full or c.position.y + c.size.y <= full:
			continue
		var first: Array = c.find_children("*", "Label", true, false)
		if first.is_empty():
			break
		var l: Label = first[0]
		var line_foot: float = c.position.y + (l.get_global_rect().position.y - c.get_global_rect().position.y) + l.get_line_height()
		if full < line_foot and c.position.y - sep > 0.0:
			cut = c.position.y - sep
		break
	wrap.set_meta("cut_h", cut)
	if absf(wrap.size.y - cut) > 0.5:
		wrap.custom_minimum_size.y = cut   # _put set its minimum to the full height
		wrap.size = Vector2(wrap.size.x, cut)


const NOTES_PAD := 12.0       # Stage 12j: inside a Test notes section's frame, each side
const NOTES_PERF_H := 44.0    # Stage 12j: the Performance readout switch
var notes_cue := {}           # Test notes' scroll cue: {fade, bar}


## How many of Test notes' notes (a note, or a sentence) are whole in the list's window as it is scrolled now.
func notes_in_view() -> int:
	if notes_scroll == null or not is_instance_valid(notes_scroll):
		return 0
	var win: Rect2 = notes_scroll.get_global_rect().grow(0.5)
	var n := 0
	for c in notes_list.find_children("*", "Control", true, false):
		if c.has_meta("note") and ["item", "line"].has(str(c.get_meta("note"))) and win.encloses(c.get_global_rect()):
			n += 1
	return n


# ---- Stage 11d3: the moments (build/main_screen/stage11c/mockups/src/mock.html, SC.awaken, SC.hit, SC.cross,
# SC.final_open, SC.free, SC.escape; Ben's cards in MAIN_SCREEN_STAGES.md, "11c decided" and "After 11d3 step 1").
# Overlays only: every piece is on the page's moments layer (over the board and the controls) or is a fade of a piece
# that is already there; no board piece is moved. The times inside each moment's update are the mock's (T seconds from
# the moment's start). Each moment is driven by one tween on the game's own clock (_drive), so the tests step it.
# Reduce Motion: fades only (no rise, scale, flare or embers). Still and headless: none (animate off).

## A moment's driver: f(T) for T from 0 to secs, after delay, on host's own tween (freed with the page).
func _drive(host: Node, secs: float, f: Callable, delay := 0.0) -> Tween:
	var tw := host.create_tween()
	moment_tweens.append(tw)   # Stage 10e: moment_busy
	_skippable(tw, moment_full)   # Stage 12c: a tap skips it (Stage 13b: and a CPU's runs at CPU_MOMENT_SPEED)
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_method(f, 0.0, secs, secs)
	return tw


var hit_by := -1                # Stage 13c: who made the hits now due (_show_result), for their length (_hit_start)
var spark_beat := false         # Stage 13c: the Spark beat is on (ui/cpu_play.gd sets it): Go on in the bottom button's place


## Stage 13c: the Spark beat's Go on: the kit's pewter pill at the bottom slot's size, live on the CPU's turn (gold stays
## off it: the other choice, the person's Spark, is pewter too, and gold marks only the one thing to press now). A tap
## ends the beat (ui/cpu_play.gd's go_on).
func _go_on() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = "Go on"
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(20))
	Kit.button(b, "pill_pewter", lay.bottom.size.y * pt_k)
	_kit_ink(b, BONE)
	b.pressed.connect(func():
		if cpu_play != null:
			cpu_play.go_on())
	b.set_meta("key", "go_on")
	b.set_meta("words", "Go on")
	btn["go_on"] = b
	return b


## Stage 13d (Ben's card after 13c, "Add a hint (Recommended)"): the hint bar during the Spark beat, "Spark Pride's 6,
## or Go on.", naming the CPU by its Sin (its label under the portrait) and the face Spark would take. Spark takes one
## die, the turn player's highest 5 or 6 (_spark_die), so with a 5 and a 6 showing the line names the 6, the die the
## tap would reroll, not both. Empty once the person's named Spark has rerolled it: the screen redraws before
## ui/cpu_play.gd ends the beat (its next frame), and the line would name a die that is gone.
func beat_hint() -> String:
	var j := _spark_die(s.turn)
	var w: int = Cpu.spark_spot(s)[0]
	if j < 0 or w < 0 or Rules.block(s, "spark", {"by": w}) != "":
		return ""
	return "Spark %s’s %d, or Go on." % [sin_name(s.turn), int(s.seats[s.turn].last_roll[j])]


var moment_full := false        # Stage 13b: the moment being started runs at full length on a CPU's turn too (a hit on a person: _hit_start)
var moment_tweens: Array = []   # Stage 10e: the tweens of the moments and the Master now playing (moment_busy)
var skip_tweens: Array = []     # Stage 12c: every tween a tap skips (skip_moments): the moments', the Master's, Purgatory's
var skipping := false           # Stage 12c: skip_moments is ending them: a shake or an ember started now ends at once
var skips := 0                  # Stage 12c: taps that skipped a moment (the tests read it)


## Stage 12c: a tween a tap skips (skip_moments). Returns it.
func _skippable(tw: Tween, full := false) -> Tween:
	skip_tweens.append(tw)
	# Stage 13b (decided before 13a: a CPU's moments at about half length, the person's own and any CPU hit on a person
	# at full length): every moment's tween comes through here (_drive and the Master's, Purgatory's and the hit's own),
	# so its speed is set once, here. Tween.speed_scale is honored by the tests' custom_step too.
	var k: float = CPU_MOMENT_SPEED if cpu_turn() and not full else 1.0
	tw.set_speed_scale(k)
	tw.set_meta("speed", k)   # Tween has no getter for it: the tests read this
	return tw


## Stage 12c: is a moment playing on the turn page that a tap skips: the roll's reveal, the awakening's sequence, or any
## skippable tween (Purgatory, the hit, crossing 1000, the final-round opener, a token going free, the escape, the Master)?
func moment_playing() -> bool:
	if view != "turn":
		return false
	if holding or not rev.is_empty() or awaken_state == "play":
		return true
	var live: Array = []
	for tw in skip_tweens:
		if tw != null and tw.is_valid():
			live.append(tw)
	skip_tweens = live
	return not live.is_empty()


## Stage 12c (Ben's decision for 12c: a tap skips every moment, not only the roll's reveal): every moment playing jumps to
## its end state: the reveal ends (skip_reveal), then each skippable tween runs to its end at once (custom_step), the
## tweens those start included (a moment's callback may start the next: the card after the awakening, the final box after
## crossing 1000). Returns false if nothing was playing. A tween still live after SKIP_ROUNDS is logged: a moment
## that starts itself again forever would otherwise hang the tap.
const SKIP_ROUNDS := 8
func skip_moments() -> bool:
	if not moment_playing():
		return false
	skipping = true
	if holding or not rev.is_empty():
		skip_reveal()
	for _r in SKIP_ROUNDS:
		var live: Array = []
		for tw in skip_tweens:
			if tw != null and tw.is_valid():
				live.append(tw)
		skip_tweens = []
		if live.is_empty():
			break
		for tw in live:
			if tw.is_valid():
				tw.custom_step(100.0)
	for tw in skip_tweens:
		if tw != null and tw.is_valid():
			push_error("Stage 12c: a moment’s tween still runs after a skip")
	if awaken_state == "play":
		_on_awaken_tap()   # its sequence ended before its own callback could bring the card (a redraw): the card now
	skipping = false
	return true


## Stage 10e: is a moment still playing on the turn page: a roll still landing, the awakening's sequence or its card
## leaving, the Master up or on his way (Purgatory, the escape, crossing 1000), or a moment's own tween (_drive)? The
## practice (ui/practice.gd) shows its next card only once this is false, so no card sits over a moment. A tween that has
## finished, or whose node has gone, is no longer valid (Tween.is_valid), so nothing here depends on a moment's length.
func moment_busy() -> bool:
	if holding or awaken_state == "play" or awaken_state == "leaving":
		return true
	var live: Array = []
	for tw in moment_tweens:
		if tw != null and tw.is_valid():
			live.append(tw)
	moment_tweens = live
	return not live.is_empty()


# ---- Stage 13b: CPU seats (ui/cpu_play.gd plays their turns; game/cpu.gd decides)

## A CPU's turn is on the table (the match not over).
func cpu_turn() -> bool:
	return s != null and s.phase != Rules.OVER and s.turn < s.seats.size() and s.seats[s.turn].cpu


## Who is playing a CPU's turn, under its portrait: the Sin's name, "Gluttony" (Stage 13c). Until 13c it was "Wrath is
## playing", which took two lines: the strip is 84.25 pt and "<Sin> is playing" in Garamond 16 is 88.6 (Lust) to 118.2
## (Gluttony); the Sin's name alone is at most 57.7 (Gluttony). Ben's card after 13b asked for one line.
func cpu_words(i: int) -> String:
	return sin_name(i)


## A person is choosing their answer to a Strike or a Cut a Deal (the choice card is theirs to tap, a CPU's turn or not).
func person_choosing() -> bool:
	if act.is_empty() or not (act.key == "strike" or act.key == "deal") or not act.args.has("target"):
		return false
	return not s.seats[int(act.args.target)].cpu and not act.args.has("choice")


## A person acts on a CPU's turn: they choose their answer to its Strike or Cut a Deal, or their Wrath's Spark of Rage
## is armed out of turn (the only move armed by a seat not the turn's). Their card and taps are theirs, not the CPU's.
func person_acting() -> bool:
	return person_choosing() or (not act.is_empty() and s != null and int(act.by) != s.turn)


## Stage 13b: while a CPU plays, the person's buttons under n are drawn dimmed (as under a card, CARD_UNDER_DIM) and
## switched off; ui/cpu_play.gd also takes the taps there (to speed the turn up). opaque (a CPU's own card): darkened
## by the same amount and kept opaque, as a card faded by its opacity let the felt's dice show through its rows.
func _cpu_dim(n: Node, opaque := false) -> void:
	var all: Array = n.find_children("*", "BaseButton", true, false)
	if n is BaseButton:
		all.append(n)
	for b in all:
		b.disabled = true
		b.set_meta("cpu_lock", true)
	# no shine on a CPU-locked gold frame: the shine marks the one control to press now (ui/kit.gd), and its band, an
	# add of pale gold's difference from the frame, showed blue over the dimmed End turn (Stage 13b). The frame stays.
	for sh in n.find_children("*", "Control", true, false) + [n]:
		if sh.has_meta("kit_shine"):
			sh.visible = false
	if n is Control and opaque:
		n.modulate = Color(CARD_UNDER_DIM, CARD_UNDER_DIM, CARD_UNDER_DIM, 1.0)
	elif n is Control and n.modulate.a > 0.5:
		n.modulate.a = CARD_UNDER_DIM
		n.set_meta("rest_a", CARD_UNDER_DIM)   # the roll's reveal and the turn's start fade it back to this, not to 1


## The opacity a node rests at once a fade-in ends: 1, or what _cpu_dim set (a fade to 1 undid the CPU's dimming of the
## person's bottom button when the roll's reveal brought it back: seen in Stage 13b's still 1, End turn at full light).
func _rest_a(n: Node) -> float:
	return float(n.get_meta("rest_a", 1.0))


## Stage 13b: a 4-seat match where CPUs play every seat but humans (seat numbers from 0), the Sins dealt at random (a
## test's fixed Sins, sins, seat by seat), on its first turn with no pass page. Until setup (Stage 13d) only the tests
## and the evidence tools start one (tools: cpu=1).
func start_cpu_match(humans: Array = [0]) -> void:
	if practice != null:
		return
	seats = 4
	cpu_seats = []
	for i in seats:
		if not humans.has(i):
			cpu_seats.append(i)
	people = seats - cpu_seats.size()
	new_match([], false)
	for c in [main_menu, rules_page, howto, game_menu, confirm_card, log_card]:
		c.visible = false
	_open_cpu_match(true)   # Stage 13d2: the same start as setup's (dealt, so it saves); the first turn at once, as before


## The node that plays the CPUs' turns, made once (start_cpu_match, continue_match).
func _ensure_cpu_play() -> void:
	if cpu_play == null:
		cpu_play = CpuPlay.new(self)
		add_child(cpu_play)
		_bleed(cpu_play)
		move_child(cpu_play, view_root.get_index() + 1)   # over the table, under every card (as the practice)


# ---- Stage 10e: the practice match (ui/practice.gd) and the tips

## The practice's table: a 3-player match on st (the practice built it), dealt, on the turn player's page next.
func practice_table(st) -> void:
	seats = st.seats.size()
	player_names = ["", "", "", ""]
	new_match([], false)   # the screen's own state for a new match
	s = st
	if s.rng == null:
		s.rng = rng
	log = MatchLog.new()
	_log_header(false)
	picked = false
	dealt = true
	fresh = false
	howto.visible = false
	view = "handover"


## The practice starts (or comes back at a saved step, got from Practice.saved) over this screen. The table's player
## names and size are kept and put back when it ends; a saved real match is not touched.
func start_practice(got := {}) -> void:
	if practice != null:
		return
	var pr = Practice.new(self)
	pr.kept_names = player_names.duplicate()
	pr.kept_seats = seats
	practice = pr
	add_child(pr)
	_bleed(pr)
	move_child(pr, view_root.get_index() + 1)   # over the table, under every card (the Menu, the confirm card)
	_tip_close()
	for c in [main_menu, rules_page, howto, game_menu, confirm_card, log_card]:
		c.visible = false
	if got.is_empty():
		Practice.clear()
		pr.begin()
	else:
		pr.resume(got)


## The practice ends: to the main menu (Leave, Main menu), the setup page (Play a real match) or nowhere (Practice
## again starts it once more). Its save stays when it was left part way (Practice.finished deletes it at the end).
func end_practice(to := "main") -> void:
	var pr = practice
	if pr == null:
		return
	practice = null
	player_names = pr.kept_names
	seats = pr.kept_seats
	bleeds.erase(pr)
	remove_child(pr)
	pr.queue_free()
	new_match()
	if to == "main":
		menu_back = true
		main_menu.visible = true
	elif to == "setup":
		main_menu.visible = false
	_refresh()


func _on_practice_again() -> void:
	end_practice("none")
	start_practice()


## How to play's Practice match pill: the practice, at its saved step if it was left part way.
func _on_rules_practice() -> void:
	_set_setting("practice", "offered", true)
	rules_page.visible = false
	start_practice(Practice.saved(self))
	_refresh()


## The practice played to its end: every tip counts as seen (Ben's card "No, the practice counts as seen (Rec.)").
func tips_all_seen() -> void:
	var c := ConfigFile.new()
	c.load(settings_path)
	for k in TIPS:
		c.set_value("prompts", k, true)
		tips_seen[k] = true
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])


## Settings' Show tips again (the in-match Menu's until Stage 12i): [prompts] is cleared, so each tip shows once more;
## the sheet closes, as Done closes it.
func _on_tips_again() -> void:
	var c := ConfigFile.new()
	c.load(settings_path)
	if c.has_section("prompts"):
		c.erase_section("prompts")
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])
	tips_seen = {}
	_on_settings_done()


func _process(delta: float) -> void:
	_tick_clock(delta)
	if tips and s != null and practice == null and tips_seen.size() < TIPS.size():
		_tip_check()


## Stage 13e: the match log's clock (MatchLog.clock, the times in the log) runs while a match is under way and on
## screen: not once it is over, not under the main menu (Return to main menu leaves it saved), not in the practice (its
## log is not kept). The frames stop while the app is in the background, so that time is not counted. Real time, not the
## game's clock (_after): the playtest measures how long a turn takes a person.
func _tick_clock(delta: float) -> void:
	if s == null or log == null or practice != null or s.phase == Rules.OVER or (main_menu != null and main_menu.visible):
		return
	log.clock += delta


## The tip whose moment is now, if it has not been seen on this phone: shown, and saved as seen. Not in the practice,
## not over a card or the main menu, not while a moment plays.
func _tip_check() -> void:
	if not tips or practice != null or s == null or tip_strip != null:
		return
	if view != "turn" or s.phase == Rules.OVER or main_menu == null or main_menu.visible:
		return
	for c in [game_menu, confirm_card, rules_page, log_card, howto, sin_card, seat_card, ledger_card, notes_card, settings_card]:
		if c != null and c.visible:
			return
	if moment_busy() or (_awaken_on() and awaken_state != "done"):
		return
	var shown := func(k): return btn.has(k) and is_instance_valid(btn[k]) and btn[k].is_visible_in_tree()
	var me = s.seats[s.turn]
	for k in TIPS:
		if tips_seen.has(k):
			continue
		var words := ""
		match k:
			"roll":
				if s.phase == Rules.FATE and shown.call("roll") and not me.purgatory:
					words = "Roll your dice. 4,\u00a05\u00a0and\u00a06 score %d,\u00a0%d\u00a0and\u00a0%d; 1,\u00a02\u00a0and\u00a03 score nothing." % [Rules.face_score(s.cfg, 4), Rules.face_score(s.cfg, 5), Rules.face_score(s.cfg, 6)]
			"window":
				# 0.38.0d part 8: a person's first turn after the roll tip was seen (any turn, if it was seen before this
				# screen), nothing armed (no card is open: checked above)
				if tips_seen.has("roll") and s.turn_count > int(tip_turns.get("roll", -1)) and act.is_empty() and not me.cpu:
					words = "Tap a Sin’s window to see their card."
			"buy":
				if shown.call("buy") and not btn.buy.disabled:
					words = "A die costs %d and rolls from your next turn. One a turn." % int(s.cfg.die_cost)
			"awaken":
				# Ben's cards "Show it after the roll (Rec.)" and "When buttons light (Rec.)" (session #15): the first time
				# one of the turn player's own ability buttons is lit (shown and not disabled), not on the round alone; so
				# Pride's Hubris and Envy's Glance show it before the roll, the other Sins after it. Not while the awakening
				# plays (checked above).
				var lit := false
				if s.round_number >= int(s.cfg.get("abilities_round", 2)) and Sins.INFO.has(me.sin):
					for tk in ["t1", "t2"]:
						var ak: String = Sins.INFO[me.sin][tk].key
						lit = lit or (shown.call(ak) and not btn[ak].disabled)
				if lit:
					words = "Abilities are open: one a turn. Tap an ability to arm it, or a Sin’s window to read it."
			"ability":
				if not act.is_empty() and range(s.seats.size()).any(func(i): return shown.call("pick%d" % i) or shown.call("target%d" % i)):
					# Ben's card "Shorter, one line (Recommended)" (session #17): one line, so the strip fits the main
					# button's frame (_tip_show); "Nothing is spent until you pick." made it two lines, too tall there
					words = "Pick a player, or tap Cancel."
			"fall":
				if me.purgatory and s.phase != Rules.FATE:
					words = "Purgatory: %d%% or more of the dice showed 1,\u00a02\u00a0or\u00a03. Next turn, roll at least one 1,\u00a02\u00a0or\u00a03 to get out." % int(s.cfg.fall_pct)
			"hit":
				if not tip_hit.is_empty():
					# seats named as the result lines name them, never by Sin (Ben's card "Your Strike took 50 (Rec.)",
					# session #15; docs/screen-checklist.md: short names for seats): "Your Strike took 50 from Player 2."
					words = "%s %s took %d from %s. A hit flashes the window and the score." % [poss_to(tip_hit[0], true), SHORT.get(tip_hit[1], Sins.ability_name(tip_hit[1])), -int(tip_hit[3]), name_to(tip_hit[2])]
			"final":
				var fl: int = Rules.final_leader(s)
				if fl >= 0:
					words = "Final round: everyone after %s gets one last turn. Beat %d to win." % [name_to(fl), s.seats[fl].points]
		# the window tip never shares a turn with another tip, either way round
		if words != "" and tip_last_turn == s.turn_count and (k == "window" or tip_turns.get("window", -2) == s.turn_count):
			continue
		if words != "":
			_tip_show(k, words)
			return
	tip_hit = []


const TIP_GAP := 6.0   # points between the tip strip's corner ornaments and its words, the same on both sides (Stage 11e)
const TIP_GAP_Y := 2.0   # ... and between its rim and its words' line box, above and below


## The tip strip (the storyboard's p1 to p7, and the window tip): the tip's words on the kit's pewter panel (0.38.0d part
## 8: no "i" coin; the words take its room, TIP_GAP from the ornaments on both sides), over the hint line (the ability tip in the main button's frame under the ability buttons, empty while a player is picked and clear of the target card: Ben's cards "In the empty space (Rec.)", session #15, and "Shorter, one line (Recommended)", session #17). It takes no taps; the next tap anywhere closes it.
func _tip_show(k: String, words: String) -> void:
	tips_seen[k] = true
	if s != null:
		tip_turns[k] = s.turn_count
		tip_last_turn = s.turn_count
	_set_setting("prompts", k, true)
	tip_key = k
	if k == "hit":
		tip_hit = []
	var was_on := pt_on
	pt_on = true
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w_pt: float = lay.w - 2.0 * 16.0
	var l := _garamond_label(words, 16, BONE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(l)
	pt_on = was_on
	pc.set_meta("tip", k)
	pc.set_meta("words", words)
	add_child(pc)
	move_child(pc, view_root.get_index() + 1)
	# Stage 11e: the coin and the words sit inside the frame's inner edge, TIP_GAP clear of the corner ornaments on both
	# sides (they ran under the right one) and TIP_GAP_Y clear of the rim above and below (a third line sat on it). The ornaments shrink with a short strip (Kit.panel_reach), and the strip's
	# height comes from the words' wrap, so the first pass takes the ornaments at the strip's tallest (full size) and the
	# second at the height that gave: the words can only get wider, so the strip only gets shorter and its ornaments
	# smaller, and the words stay inside.
	var h := 0.0
	for pass_n in 2:
		var sz := Vector2(w_pt * pt_k, h if pass_n > 0 else INF)
		var side: float = Kit.panel_reach(sz, pt_k) + TIP_GAP * pt_k
		Kit.panel(pc, "panel_pewter", Vector2(side, Kit.panel_rim(sz, pt_k) + TIP_GAP_Y * pt_k), null, pt_k)
		l.custom_minimum_size.x = w_pt * pt_k - 2.0 * side   # 0.38.0d part 8: the words take the coin's room
		for c in [l, pc]:
			c.update_minimum_size()   # the row's and the panel's cached minimum sizes would keep the words' last wrap
		h = pc.get_combined_minimum_size().y
	var y: float = (lay.hint.end.y * pt_k - h) if k != "ability" else lay.bottom.position.y * pt_k
	pc.position = Vector2(16.0 * pt_k, maxf(0.0, y))
	pc.size = Vector2(w_pt * pt_k, h)
	tip_strip = pc
	if k == "ability" and not act.is_empty():
		# the frame must stay empty and tall enough while a player is picked: say so loudly if a new state or longer
		# words break that (fix038f_test test_pick_tip_place measures it on four phones)
		if (y + h) / pt_k > lay.h + 0.5:
			push_error("the pick tip: its foot %.1f pt is below the safe area's %.1f pt" % [(y + h) / pt_k, lay.h])
		var tip_r := Rect2(pc.position, pc.size).grow(-0.5 * pt_k)
		for bk in btn:
			var b = btn[bk]
			if b is Control and is_instance_valid(b) and b.is_visible_in_tree() and b.size.y < size.y * 0.9 and Rect2(b.global_position - global_position, b.size).intersects(tip_r):
				push_error("the pick tip lies over the visible button %s" % bk)
	if animate:
		pc.modulate.a = 0.0
		pc.create_tween().tween_property(pc, "modulate:a", 1.0, NOTICE_IN)


func _tip_close() -> void:
	if tip_strip != null and is_instance_valid(tip_strip):
		tip_strip.queue_free()
	tip_strip = null
	tip_key = ""


## The felt's fill on the table (_felt: the table's first child), whose index a piece drawn on the felt goes after.
func _felt_fill_index() -> int:
	for c in table_node.get_children():
		if c.has_meta("surface_art"):
			return c.get_index()
	push_error("the table has no felt fill")
	return -1


## The table's rect on the page (points) and a rect given in the table's own points, on the page.
func _on_table(r: Rect2) -> Rect2:
	return Rect2(lay.table.position + r.position, r.size)


## The felt's wash (the mock: the table's inside from 8 pt in, down to 12 pt above the dice), on the page.
func _wash_rect() -> Rect2:
	return _on_table(Rect2(8.0, 8.0, lay.table.size.x - 16.0, lay.t_dice.position.y - 12.0))


## The top of a block of words block_h tall, centered in the band between the score bar and the dice (page points;
## Stage 12g: centered between the big number's top and the dice until then, over the score's place, which fades while
## they are up, as the bar's number and total still do).
func _block_top(block_h: float) -> float:
	return lay.table.position.y + (lay.t_mid as Rect2).get_center().y - block_h / 2.0


## A gold-leaf title (Cinzel Bold, gilt) across the table, centered, at page points y.
func _moment_title(words: String, size_pt: float, y: float) -> Label:
	var l := _cinzel_label(words, size_pt, Kit.ink("title"), true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.gilt(l)
	_put(moment_layer, l, Rect2(lay.table.position.x, y, lay.table.size.x, size_pt * 1.2))
	return l


## A Garamond line across the table (16 pt in from its sides), centered, wrapping, at page points y, h tall.
func _moment_line(words: String, size_pt: float, col: Color, y: float, h: float) -> Label:
	var l := _garamond_label(words, size_pt, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(moment_layer, l, Rect2(lay.table.position.x + 16.0, y, lay.table.size.x - 32.0, h))
	return l


func _moment_piece(n: Control, r: Rect2) -> Control:
	_put(moment_layer, n, r)
	if "k" in n:
		n.k = pt_k
	return n


## The table's big number and the line under it fade while a moment's words are over their place (their self_modulate,
## as the Master's hides): a = how far the words are up.
func _hide_header(a: float) -> void:
	for n in [score_label] + _total_words():
		if n != null and is_instance_valid(n):
			n.self_modulate.a = 1.0 - a


## How far a fade is in at T: 0 before t0, up over d, held, then down over d2 from t1 (the mocks' in-and-out curves).
static func _inout(T: float, t0: float, d: float, t1: float, d2: float) -> float:
	if T < t0:
		return 0.0
	var a: float = minf(1.0, (T - t0) / d) if d > 0.0 else 1.0
	if T > t1:
		a = minf(a, maxf(0.0, 1.0 - (T - t1) / d2))
	return a


## Stage 12c: a moment's one punch at T, starting at t0 (seconds from the moment's start): 1 before and after, up to
## MOMENT_PUNCH_SCALE and back over MOMENT_PUNCH_S, the reveal's curve (_reveal_pose). 1 with Reduce Motion on.
func _punch_at(T: float, t0: float) -> float:
	var u: float = (T - t0) / maxf(0.001, MOMENT_PUNCH_S)
	if reduce_motion or u <= 0.0 or u >= 1.0:
		return 1.0
	return 1.0 + (MOMENT_PUNCH_SCALE - 1.0) * sin(PI * u)


# ---- 1. The awakening (card A): each player's own first turn of round 2 (cfg.abilities_round)

## Is the awakening to play, or still up (its sequence or its card), on this turn page? Before the roll of the turn
## player's one turn in the round abilities open (every player has exactly one turn a round), with motion on.
## Stage 11d3c (Ben's card "Show the card (Rec.)"): with motion off (still, headless) the card alone shows, at once.
func _awaken_on() -> bool:
	if view != "turn" or s == null or s.phase != Rules.FATE:
		return false
	var r := int(s.cfg.abilities_round)
	if r <= 1 or s.round_number != r or not Sins.INFO.has(s.seats[s.turn].sin):
		return false
	return awaken_seen != s.turn_count or (awaken_state != "done" and awaken_state != "leaving")


## The board under the awakening (Stage 11d3c, Ben's card "Fix all three (Rec.)"): the big number, the line under it,
## POT and the dice slots. num: how far the number and its line are out; rest: how far POT and the slots are out. All of
## it is out before the card comes in and comes back only once the card has gone, so no frame shows the board under it.
func _awaken_board(num: float, rest: float) -> void:
	for n in [score_label, total_box]:
		if n != null and is_instance_valid(n):
			n.modulate.a = 1.0 - num
	for n in [pot_chip, tray]:
		if n != null and is_instance_valid(n):
			n.modulate.a = 1.0 - rest


## The two ability keys of the turn player's Sin, and those of them that forge in (the ones that slept in round 1:
## Greed's Tribute counts from round 1, so only Cut a Deal forges; Ben's card "Deal forges, card both (Rec.)").
func _awaken_keys() -> Array:
	var sin: String = s.seats[s.turn].sin
	return [str(Sins.INFO[sin].t1.key), str(Sins.INFO[sin].t2.key)]


## Starts the awakening on the page just built, or shows its card at once when the page was built again while it played.
## A catcher over the whole page takes every tap while it is up: during the sequence a tap brings the card at once; on
## the card its Continue ends it (Stage 12f; a tap there did before), and a player the Master holds sees him rise after it (Ben's card "Awakening
## first (Rec.)": _master_kind holds the watch back until then).
func _awaken_start() -> void:
	var again: bool = awaken_seen == s.turn_count and awaken_state != ""
	awaken_seen = s.turn_count
	_moment()
	# Stage 12f: the catcher skips the sequence to the card; on the card only its Continue ends it (a tap elsewhere does
	# nothing), and the Menu stays live through it (_AwakenCatch's hole)
	var catcher := _AwakenCatch.new()
	catcher.focus_mode = Control.FOCUS_NONE
	_flat(catcher)
	catcher.set_meta("key", "awaken_ok")
	catcher.set_meta("words", "Tap to play")
	catcher.set_meta("awaken_catch", true)
	catcher.pressed.connect(_on_awaken_catch)
	if help_btn != null and is_instance_valid(help_btn):
		catcher.hole = Rect2(help_btn.position, help_btn.size)
	btn["awaken_ok"] = catcher
	_put(moment_layer, catcher, Rect2(0, 0, lay.w, lay.h))
	if again or not animate:
		awaken_state = "card"
		_awaken_board(1.0, 1.0)
		_awaken_card(false)
		return
	awaken_state = "play"
	var moves: bool = not reduce_motion
	var win: Rect2 = lay.cols[s.turn].window
	var flare: Control = null
	var wsp: Control = null
	if moves:
		var fr: float = win.size.x * 1.1
		var wc := Vector2(win.get_center().x, win.position.y + win.size.y * 0.45)
		flare = _moment_piece(Moments.Flare.new(), Rect2(wc - Vector2(fr, fr), Vector2(fr, fr) * 2.0))
		wsp = _moment_piece(Moments.Sparks.new(), Rect2(wc - Vector2(win.size.x * 0.7, win.size.x * 0.6), Vector2(win.size.x * 1.4, win.size.x)))
		wsp.count = 16
		wsp.dot = 1.8 * pt_k
		wsp.rise = 30.0 * pt_k
		wsp.seed = 4
	var wash: Control = _moment_piece(Moments.Wash.new(), _wash_rect())
	wash.radius = 12.0 * pt_k
	var top: float = _block_top(40.0 * 1.2 + 6.0 + 24.0)
	var name := _moment_title(sin_name(s.turn).to_upper(), 40.0, top)
	var under := _moment_line("awakens", 20.0, MUTED, top + 40.0 * 1.2 + 6.0, 28.0)
	var nsp: Control = null
	if moves:
		nsp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 110.0, top - 20.0, 220.0, 90.0))
		nsp.count = 22
		nsp.dot = 1.8 * pt_k
		nsp.rise = 40.0 * pt_k
		nsp.seed = 13
	# the tokens that forge in: hidden until their time (AWAKEN_FORGE_AT, then AWAKEN_FORGE_GAP later)
	var forging: Array = []
	var base: Array = []   # each token's own alpha (an off token is dimmed): the forge brings it to that
	for key in _awaken_keys():
		if _sleeps(key) and btn.has(key) and is_instance_valid(btn[key]):
			forging.append(btn[key])
			base.append(btn[key].modulate.a)
			btn[key].modulate.a = 0.0
	var lifts := {}
	var gen := page_gen
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		if flare != null:
			# Stage 12c: in over the first 0.28 of AWAKEN_FLARE_S, out over the rest (the 11d3 curve, 0.25 and 0.65 of 0.9)
			var fs: float = maxf(0.01, AWAKEN_FLARE_S)
			flare.a = 0.0 if T >= fs else (T / (fs * 0.28) if T < fs * 0.28 else maxf(0.0, 1.0 - (T - fs * 0.28) / (fs * 0.72)))
			wsp.a = flare.a
			wsp.t = T / fs
		# the name rises AWAKEN_RISE_PT from AWAKEN_NAME_AT over AWAKEN_NAME_IN, lands with the punch, and goes from
		# AWAKEN_NAME_OUT_AT over AWAKEN_NAME_OUT (the mock: by = top + 14 - 14 k)
		var k: float = clampf((T - AWAKEN_NAME_AT) / AWAKEN_NAME_IN, 0.0, 1.0)
		var o: float = _inout(T, AWAKEN_NAME_AT, AWAKEN_NAME_IN, AWAKEN_NAME_OUT_AT, AWAKEN_NAME_OUT)
		wash.a = o
		name.modulate.a = o
		under.modulate.a = o
		# the number and its line go as the name comes; POT and the slots as it goes: all out before the card
		_awaken_board(k, clampf((T - AWAKEN_NAME_OUT_AT) / AWAKEN_NAME_OUT, 0.0, 1.0))
		if moves:
			var dy: float = (AWAKEN_RISE_PT * (1.0 - k)) * pt_k
			name.position.y = top * pt_k + dy
			under.position.y = (top + 40.0 * 1.2 + 6.0) * pt_k + dy
			var pk: float = _punch_at(T, AWAKEN_NAME_AT + AWAKEN_NAME_IN)
			for n in [name, under]:
				n.pivot_offset = n.size / 2.0
				n.scale = Vector2(pk, pk)
			nsp.a = o
			nsp.t = T / (AWAKEN_NAME_OUT_AT + AWAKEN_NAME_OUT)
		for n in forging.size():
			var b: Control = forging[n]
			if not is_instance_valid(b):
				continue
			var t0: float = AWAKEN_FORGE_AT + AWAKEN_FORGE_GAP * n
			var f: float = clampf((T - t0) / AWAKEN_FORGE_S, 0.0, 1.0)
			b.modulate.a = f * float(base[n])
			if moves:
				b.pivot_offset = b.size / 2.0
				b.scale = Vector2.ONE * (1.08 - 0.08 * f)
				if T >= t0 and not lifts.has(n):
					lifts[n] = true
					# Stage 11e: a flare in the token's own pill shape, round its whole rect (it was the dice's round flare at the
					# token's middle, a pale disc; POLISH.md, 11d3 part 2), at its resting size: it is scaled up as it forges
					var rest: Vector2 = b.size * b.get_global_transform().get_scale() / b.scale
					_ember(Rect2(b.get_global_rect().get_center() - rest / 2.0, rest), "form", 0, false, null, true)
	update.call(0.0)
	var tw := _drive(moment_layer, AWAKEN_CARD_AT, update)
	tw.tween_callback(func():
		if gen == page_gen and awaken_state == "play":
			awaken_state = "card"
			_awaken_card(true))


## A tap while the awakening is up: during its sequence the card comes at once; on the card, the turn goes on: the card
## fades out (NOTICE_OUT), then the board fades back in (NOTICE_IN), then the page is drawn without it (dropping the page as
## it was, so nothing crossfades over the board). Taps in between do nothing. Motion off: at once.
## Stage 12f: a tap anywhere while the awakening plays brings its card at once; once the card is up only its Continue
## ends it.
func _on_awaken_catch() -> void:
	if awaken_state == "play":
		_on_awaken_tap()


## A Button that takes no tap over its hole (the Menu): the engine asks _has_point before it gives a Control a tap.
class _AwakenCatch extends Button:
	var hole := Rect2()
	func _has_point(p: Vector2) -> bool:
		return not hole.has_point(p) and Rect2(Vector2.ZERO, size).has_point(p)


func _on_awaken_tap() -> void:
	if awaken_state == "play":
		awaken_state = "card"
		_refresh()
	elif awaken_state == "card":
		if not animate or awaken_card == null or not is_instance_valid(awaken_card):
			awaken_state = "done"
			_refresh()
			return
		awaken_state = "leaving"
		var gen := page_gen
		var card := awaken_card
		var tw := card.create_tween()
		tw.tween_property(card, "modulate:a", 0.0, NOTICE_OUT)
		tw.tween_method(func(v: float): if gen == page_gen: _awaken_board(1.0 - v, 1.0 - v), 0.0, 1.0, NOTICE_IN)
		tw.tween_callback(func():
			if gen != page_gen or awaken_state != "leaving":
				return
			awaken_state = "done"
			awaken_closed = true
			_refresh())


## Card A (the 11c mock): "WRATH AWAKENS" in gold leaf 20, each ability's name and price (Cinzel Bold 13, the ability
## ink) over its short line (pick_short), then "One ability a turn." (warm muted) and Continue (Stage 12f), on the pewter panel,
## over the felt. A key that worked in round 1 (Tribute) says ALREADY WORKING in place of its price.
func _awaken_card(fade: bool) -> void:
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(moment_layer, holder, Rect2(lay.table.position.x, lay.table.position.y, lay.table.size.x, lay.table.size.y))
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	pc.set_meta("awaken_card", true)
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size = Vector2((lay.table.size.x - 12.0 - 2.0 * Kit.PANEL_PAD.x) * pt_k, 0)
	v.add_theme_constant_override("separation", px(4))
	pc.add_child(v)
	var head := _cinzel_label("%s AWAKENS" % sin_name(s.turn).to_upper(), 20, Kit.ink("title"), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.gilt(head)
	v.add_child(head)
	var words: Array = [head.text]
	for key in _awaken_keys():
		var price := ""
		if not _sleeps(key):
			price = "ALREADY WORKING"
		elif Sins.PASSIVE.has(key):
			price = "ALWAYS ON"
		else:
			# today's price, as its token reads it (Stage 11d3c, Ben's card "Today's price (Rec.)")
			var c: int = Rules.cost_now(s, s.turn, key) if Sins.tier(key) == 2 else Sins.cost(s.cfg, key)
			price = "FREE" if c == 0 else str(c)
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, px(4))
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(gap)
		var nl := _cinzel_label("%s · %s" % [Sins.ability_name(key).to_upper(), price], 13, Kit.ink("ability"), true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12b: as the card's head and tail
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(nl)
		var sl := _garamond_label(pick_short(key, s.cfg), 16, BONE)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(sl)
		words.append(nl.text)
		words.append(sl.text)
	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0, px(6))
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap2)
	var tail := _garamond_label("One ability a turn.", 16, MUTED)
	tail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(tail)
	words.append(tail.text)
	# Stage 12f (Ben's card "18 pt, band cards, 'Continue' (Rec.)"): the card's own button ends it
	var gap3 := Control.new()
	gap3.custom_minimum_size = Vector2(0, px(8))
	gap3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap3)
	var go := _pb_button("awaken_ok", "Continue", _on_awaken_tap, "main", 44.0)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.custom_minimum_size.x = AWAKEN_GO_W * pt_k
	go.set_meta("words", "Continue")
	v.add_child(go)
	words.append(go.text)
	pc.set_meta("words", "\n".join(words))
	awaken_card = pc
	if fade:
		pc.modulate.a = 0.0
		pc.create_tween().tween_property(pc, "modulate:a", 1.0, NOTICE_IN)


const AWAKEN_GO_W := 160.0   # Stage 12f: the awakening card's Continue (the gold frame), points


# ---- 2. The hit (a loss to another player's ability, the turn player's own seat included since 11d3c; a gain keeps the gold plate
# flash: Ben's card "Keep gold flash (Rec.)")

## The hit on seat i for change (below 0): the window's rim and the plate glow red, fading over HIT_GLOW_S; the plate
## counts down over HIT_COUNT_S in red (_show_points); the change floats up HIT_RISE_PT from just above the plate (its
## drawing's whole reach, the shadow included, ending at the plate's top edge: 0.38.0d parts 3 and 5) over
## HIT_FLOAT_S, fading from 0.55 of it; the strip's words come in at HIT_STRIP_AT. Reduce Motion: no float rise.
## delay: seconds until it starts (a roll still landing, Stage 11d3c). The plate's label and the strip are held weakly:
## the plates are drawn again when a roll lands (_reveal_now), freeing the label this hit first measured.
func _hit_start(i: int, change: int, delay := 0.0) -> void:
	if i >= panels.size() or not panels[i].has("window"):
		return
	_moment()
	var c: Dictionary = lay.cols[i]
	var gain: bool = change > 0   # 0.38.0d: a gain for this seat (Tribute) pops in bone with a gold glow
	var rim: Control = _moment_piece(Moments.RimGlow.new(), c.window)
	rim.col = GOLD if gain else DANGER
	var pr: Rect2 = Rect2(c.plate.position, c.plate.size).grow(10.0)
	var glow: Control = _moment_piece(Moments.PillGlow.new(), pr)
	glow.col = GOLD if gain else DANGER
	glow.inner = 0.6
	var amount := _pop_label(MatchLog.signed(change), BONE if gain else DANGER)   # 0.38.0d part 5: the pops' one look
	amount.set_meta("hit_amount", i)
	amount.modulate.a = 0.0
	# 0.38.0d part 2 (chat's review of the pop strips): the matching pop sits at the seat's plate, as Ben's card "Matching
	# pop (Recommended)" says, and rises from there; until then it sat over the window's "i" mark (Stage 11e), on the
	# glass. Its dark puff went in part 5 (Ben's card "A: outlined, no backing (Recommended)")
	moment_layer.add_child(amount)
	var strip: Control = panels[i].get("strip")
	if strip != null and is_instance_valid(strip):
		strip.modulate.a = 0.0
	var strip_ref: WeakRef = weakref(strip)
	var gen := page_gen
	var home := {}
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		var a: float = maxf(0.0, 1.0 - T / HIT_GLOW_S)
		rim.a = a
		glow.a = a
		var plate_n: Control = panels[i].get("plate") if i < panels.size() else null   # the plate as drawn now
		# 0.38.0d part 7 (chat's measure of e6604d9: the reach ended 2 px over the pewter rim on the iPhone): the plate's top
		# edge is its seat panel's drawn rim, SEAT_PAD above the name-and-score line (the "plate" node), not that line's top
		var rim_n: Control = panels[i].get("seat_panel") if i < panels.size() else null
		if home.is_empty() and (rim_n == null or not is_instance_valid(rim_n)):
			push_error("hit on seat %d: no seat panel to place its pop above" % i)
		if plate_n != null and is_instance_valid(plate_n) and plate_n.is_inside_tree() and plate_n.size.x > 0.0 \
				and rim_n != null and is_instance_valid(rim_n) and rim_n.is_inside_tree():
			# 0.38.0d part 3 (Ben's card "Above plate, one at a time (Recommended)"): over the plate's middle, its drawing's
			# whole reach (its ink, outline and shadow, at the punch's largest) ending at the plate's top edge, so the plate's name
			# and its counting score are never under it; it rises from there over the window. Measured every frame once
			# laid out: a plate drawn again when a roll lands (_reveal_now) has no size on its first frame (Stage 11d3c)
			var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
			var g: Rect2 = inv * plate_n.get_global_rect()
			# 0.38.0d part 6: centered across the plate by its ink, sign included (_pop_place)
			amount.size = amount.get_minimum_size()
			var reach: float = _pop_reach(amount).y * MOMENT_PUNCH_SCALE   # its drawing's reach down, at the punch's largest
			home["x"] = g.get_center().x
			home["y"] = (inv * rim_n.get_global_rect()).position.y - reach
		if not home.is_empty():
			# Stage 12c: the change pops in at HIT_FLOAT_AT (the moment's punch), a beat after the glow, then floats up
			var tf: float = T - HIT_FLOAT_AT
			var rise: float = 0.0 if reduce_motion or tf < 0.0 else minf(1.0, tf / HIT_FLOAT_S) * HIT_RISE_PT * pt_k
			amount.modulate.a = 0.0 if tf < 0.0 else (1.0 if tf < 0.55 * HIT_FLOAT_S / 0.9 else maxf(0.0, 1.0 - (tf - 0.55 * HIT_FLOAT_S / 0.9) / (0.4 * HIT_FLOAT_S / 0.9)))
			if reduce_motion and tf >= 0.0 and tf < POP_S:
				amount.modulate.a = minf(amount.modulate.a, tf / POP_S)   # session 11: fades in, as every pop does under Reduce Motion
			_pop_place(amount, Vector2(home.x, home.y - rise), _punch_at(T, HIT_FLOAT_AT))
		var st: Control = strip_ref.get_ref()
		if st != null:
			st.modulate.a = clampf((T - HIT_STRIP_AT) / 0.15, 0.0, 1.0)
	if delay > 0.0:
		rim.a = 0.0
		glow.a = 0.0
	else:
		update.call(0.0)
	# Stage 13b: a hit on a person runs at full length, a CPU's turn or not; Stage 13c: so does a person's own hit on a CPU
	# (their Spark of Rage on a CPU's roll ran at the CPU's half length: "a person's moments at full length")
	moment_full = hit_full(i)
	var hit_tw := _drive(moment_layer, hit_length(), update, delay)
	moment_full = false
	hit_tw.tween_callback(func():
		if is_instance_valid(amount):
			amount.modulate.a = 0.0)   # its end state exactly (the fade's last step can leave a trace of it)


## Stage 12c: the hit's length, from its start to its last change (the strip's words in, or the float gone).
func hit_length() -> float:
	return maxf(HIT_STRIP_AT + 0.15, HIT_FLOAT_AT + HIT_FLOAT_S * 0.95 / 0.9)


# ---- 3. Crossing 1000: the final round starts

## The players who still get a turn in this round after the turn player's (the round ends with the last seat's turn).
func _turns_left() -> Array:
	var out: Array = []
	for i in range(s.turn + 1, s.seats.size()):
		out.append(i)
	return out


## Names joined as the cards join them: "Player 2", "Player 2 and Player 3", "Player 2, Player 3 and Player 4".
func _names_said(seats_in: Array) -> String:
	var n: Array = seats_in.map(func(i): return seat_name(i))
	if n.size() <= 1:
		return "" if n.is_empty() else str(n[0])
	return ", ".join(n.slice(0, -1)) + " and " + str(n[-1])


## The line under FINAL ROUND when it starts: the mock's "Wrath has 1040. Everyone else gets one last turn." when every
## other player still has a turn; else who does (or that the round ends with this turn).
func cross_line(w: int, pts: int) -> String:
	var left := _turns_left()
	var first := "%s has %d." % [seat_name(w), pts]   # the player, as the hint names them (Ben's card "Player names (Rec.)")
	if left.size() == s.seats.size() - 1:
		return first + " Everyone else gets one last turn."
	if left.is_empty():
		return first + " The round ends with this turn."
	return first + " %s %s one last turn." % [_names_said(left), "gets" if left.size() == 1 else "each get"]


## Who still plays, for the hint: "Players 2, 3 and 4" when every one of them has the default name, else the names as
## the cards join them ("Ann, Player 3 and Bo").
func _players_said(seats_in: Array) -> String:
	var plain := seats_in.all(func(i): return str(player_names[i] if i < player_names.size() else "").strip_edges() == "")
	if not plain or seats_in.size() <= 1:
		return _names_said(seats_in)
	var n: Array = seats_in.map(func(i): return str(i + 1))
	return "Players " + ",\u00a0".join(n.slice(0, -1)) + "\u00a0and\u00a0" + str(n[-1])   # the group kept whole (D5)


## The hint after it, one line (Ben's card "Fix all three (Rec.)"): the mock's "Players 2, 3 and 4 each get one last turn
## to beat 1040." ("" when no one is left). The longer forms first; fits(text) says whether a form fits the hint's one
## line, and the first that fits is used (the last, the shortest, if none does).
func cross_hint(pts: int, fits := Callable()) -> String:
	var left := _turns_left()
	if left.is_empty():
		return ""
	var who := _players_said(left)
	var forms: Array = ["%s %s one last turn to beat %d." % [who, "gets" if left.size() == 1 else "each get", pts],
		"%s: one last turn to beat %d." % [who, pts],
		("One last turn to beat %d." if left.size() == 1 else "One last turn each to beat %d.") % pts]
	if fits.is_valid():
		for f in forms:
			if fits.call(f):
				return f
	return forms[0] if not fits.is_valid() else forms[-1]


## Stage 12g: the hint's strip holds two lines of its words (HINT_H tall, 52 since 0.38.0c); a third would cross its
## rim. Loud, not hidden.
func _hint_two_lines() -> void:
	if title != null and is_instance_valid(title) and title.text != "" and title.get_line_count() > 2:
		push_error("the hint: ‘%s’ takes %d lines in its strip" % [title.text, title.get_line_count()])


## Whether words fit the hint's one line (its own font, size and width).
func hint_fits(words: String) -> bool:
	if title == null or not is_instance_valid(title):
		return true
	var f: Font = title.get_theme_font("font")
	var fs: int = title.get_theme_font_size("font_size")
	# the room inside its strip (Stage 12g: the words sit HINT_PAD in from each side)
	var sb := title.get_theme_stylebox("normal")
	var room: float = title.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
	return f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room


## When the count has landed (or, on an escape roll, when the escape has played: Ben's card "FREE, then FINAL (Rec.)"):
## the Master rises on the felt with gold eyes (0.35 to 0.85 s), the felt washed; at 0.9 s FINAL ROUND in gold leaf over
## a dark band with its line and embers; out from 1.8 to 2.2 s; then the top bar's FINAL ROUND plank comes in and the
## hint says who still plays (cross_hold kept the plank back until then).
func _cross_start(w: int, pts: int, at: float) -> void:
	_moment()
	var moves: bool = not reduce_motion
	var gen := page_gen
	var m: Control = _master_node("cross")
	m.eye_col = CROSS_EYE_COL
	m.rise = 0.0
	_put(table_node, m, _master_rect(false))
	# first on the felt, over its fill: the words are drawn over him (Stage 11d3c: 11d3 put him under the fill, unseen)
	table_node.move_child(m, _felt_fill_index() + 1)
	m.hides = [score_label] + _total_words()
	m.pose()
	cross_node = m
	_master_rise(m, at + CROSS_MASTER_AT, false)
	var tws := m.create_tween()
	moment_tweens.append(tws)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tws)
	tws.tween_interval(at + CROSS_OUT_AT)
	_master_sink_on(tws, m, false)
	var wash: Control = _moment_piece(Moments.Wash.new(), _wash_rect())
	wash.most = 0.55
	wash.radius = 12.0 * pt_k
	var line := cross_line(w, pts)
	var top: float = _block_top(40.0 * 1.2 + 6.0 + 44.0)
	var band: Control = _moment_piece(Moments.Band.new(), Rect2(lay.table.position.x, top - 10.0, lay.table.size.x, 40.0 * 1.2 + 6.0 + 44.0 + 20.0))
	var title_l := _moment_title("FINAL ROUND", 40.0, top)
	var line_l := _moment_line(line, 16.0, BONE, top + 40.0 * 1.2 + 6.0, 44.0)
	line_l.set_meta("cross_line", true)
	var sp: Control = null
	if moves:
		sp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 150.0, top - 10.0, 300.0, 70.0))
		sp.count = 18
		sp.dot = 1.8 * pt_k
		sp.rise = 30.0 * pt_k
		sp.seed = 11
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		var up: float = clampf((T - CROSS_MASTER_AT) / 0.5, 0.0, 1.0)
		var down: float = 1.0 if T <= CROSS_OUT_AT else maxf(0.0, 1.0 - (T - CROSS_OUT_AT) / CROSS_OUT_S)
		wash.a = up * down
		m.glow = up * down
		if moves:
			# a small laugh while FINAL ROUND is up (the mock's tilt), over 0.5 s from CROSS_LAUGH_AT
			m.laugh = 0.5 - 0.5 * cos(TAU * clampf((T - CROSS_LAUGH_AT) / 0.5, 0.0, 1.0)) if T > CROSS_LAUGH_AT and T < CROSS_LAUGH_AT + 0.5 else 0.0
			title_l.pivot_offset = title_l.size / 2.0
			var pk: float = _punch_at(T, CROSS_TITLE_AT)
			title_l.scale = Vector2(pk, pk)
		# Stage 12c: FINAL ROUND in over 0.15 with its punch, its line a beat later
		var b: float = clampf((T - CROSS_TITLE_AT) / 0.15, 0.0, 1.0) * down
		band.a = b
		title_l.modulate.a = b
		line_l.modulate.a = clampf((T - CROSS_LINE_AT) / 0.2, 0.0, 1.0) * down
		if sp != null:
			sp.a = b
			sp.t = T / CROSS_S
	update.call(0.0)
	var tw := _drive(moment_layer, CROSS_S, update, at)
	tw.tween_callback(func():
		if gen != page_gen:
			return
		cross_hold = false
		if final_box != null and is_instance_valid(final_box):
			_final_banner()
			final_box.modulate.a = 0.0
			_skippable(final_box.create_tween()).tween_property(final_box, "modulate:a", 1.0, 0.25)
		var h := cross_hint(pts, hint_fits)
		if h != "" and title != null and is_instance_valid(title) and act.is_empty():
			# the hint says who still plays; a FREE ATTACKS head from this draw goes (its why is replaced)
			for c in title.get_parent().get_children():
				if c.has_meta("free_head"):
					c.queue_free()
			title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			title.text = h
			if title.get_line_count() > 1:
				push_error("the hint: ‘%s’ wraps after crossing 1000" % h))


# ---- 4. FINAL ROUND opening each remaining turn

## The line under FINAL ROUND as a turn opens in the final round: the turn player holding the top score alone, level
## with another, or behind (Ben's card "Lead / tie lines (Rec.)"; the mock's "Your last turn. Beat 1040 (Player 2) to win.").
func final_open_line() -> String:
	var me = s.seats[s.turn]
	var w := Rules.final_leader(s)
	var top: int = s.seats[w].points
	if not me.purgatory and me.points == top:
		for j in s.seats.size():
			var q = s.seats[j]
			if j != s.turn and not q.purgatory and q.points == top:
				return "Your last turn. Level with %s at %d. Beat it to win." % [seat_name(j), top]
		return "Your last turn. You lead with %d. Hold on." % top
	return "Your last turn. Beat %d (%s) to win." % [top, seat_name(w)]


func _final_open_on() -> bool:
	return animate and view == "turn" and s.phase == Rules.FATE and Rules.final_leader(s) >= 0 and final_open_seen != s.turn_count and not _awaken_on()


## The felt darkened (0.9), FINAL ROUND in gold leaf 40 and its line (Garamond 20) in over 0.25 s, held to 1.0 s, then
## out by 1.3 s shrinking to 0.6 (Reduce Motion: no shrink); embers.
func _final_open_start() -> void:
	final_open_seen = s.turn_count
	_moment()
	var moves: bool = not reduce_motion
	var gen := page_gen
	var wash: Control = _moment_piece(Moments.Wash.new(), _wash_rect())
	wash.most = 0.9
	wash.radius = 12.0 * pt_k
	var top: float = _block_top(40.0 * 1.2 + 8.0 + 56.0)
	var title_l := _moment_title("FINAL ROUND", 40.0, top)
	var line_l := _moment_line(final_open_line(), 20.0, BONE, top + 40.0 * 1.2 + 8.0, 56.0)
	line_l.set_meta("final_open_line", true)
	var sp: Control = null
	if moves:
		sp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 140.0, top - 10.0, 280.0, 70.0))
		sp.count = 16
		sp.dot = 1.8 * pt_k
		sp.rise = 26.0 * pt_k
		sp.seed = 5
	var holds_header: bool = master_rise == null or not is_instance_valid(master_rise)
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		# Stage 12c: the title in with its punch, its line a beat later (FINAL_LINE_AT), held to FINAL_OUT_AT, out by FINAL_OPEN_S
		var out_s: float = maxf(0.01, FINAL_OPEN_S - FINAL_OUT_AT)
		var a: float = _inout(T, 0.0, 0.2, FINAL_OUT_AT, out_s)
		wash.a = a
		title_l.modulate.a = a
		line_l.modulate.a = _inout(T, FINAL_LINE_AT, 0.2, FINAL_OUT_AT, out_s)
		if holds_header:
			_hide_header(a)
		if moves:
			var sc: float = 1.0 - 0.4 * clampf((T - FINAL_OUT_AT) / out_s, 0.0, 1.0)
			for n in [title_l, line_l]:
				n.pivot_offset = n.size / 2.0
				n.scale = Vector2.ONE * sc * (_punch_at(T, 0.05) if n == title_l else 1.0)
			sp.a = a
			sp.t = T / FINAL_OPEN_S
	update.call(0.0)
	_drive(moment_layer, FINAL_OPEN_S, update)


# ---- 5. Free attacks (Ben's card "Only on a change (Rec.)": when a token goes from paid to free, never at the awakening)

## The hint's second line when an attack has just gone free (the mock's "Final round: Strike costs nothing this turn.").
## short: the same in fewer words ("Final round: Superiority is free."), where the mock's do not fit the hint's one line.
func free_line(key: String, short := false) -> String:
	var name: String = SHORT.get(key, Sins.ability_name(key))
	var why: String = "Final round" if Rules.final_leader(s) >= 0 else "Within %d of the leader" % int(s.cfg.get("free_gap", 150))
	return "%s: %s is free." % [why, name]   # 0.38.0d (D1): one wording everywhere ("costs nothing this turn" is gone)


## The token glows gold once (a sine pulse over FREE_GLOW_S) with embers over 0.6 s, once the roll has landed. Reduce
## Motion: the glow alone.
func _free_glow(tok: Button) -> void:
	var gen := page_gen
	var go := func():
		if gen != page_gen or not is_instance_valid(tok) or not tok.is_inside_tree():
			return
		_moment()
		var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
		var g: Rect2 = tok.get_global_rect()
		var r := Rect2(inv * g.position, g.size)
		var reach: float = 12.0 * pt_k
		var glow := Moments.PillGlow.new()
		glow.col = Color(1.0, 214.0 / 255.0, 120.0 / 255.0)
		glow.k = pt_k
		glow.inner = 0.4
		glow.set_meta("free_glow", true)
		moment_layer.add_child(glow)
		glow.position = r.position - Vector2(reach, reach)
		glow.size = r.size + Vector2(reach, reach) * 2.0
		var sp: Control = null
		if not reduce_motion:
			sp = Moments.Sparks.new()
			sp.count = 10
			sp.dot = 1.8 * pt_k
			sp.rise = 18.0 * pt_k
			sp.seed = 21
			moment_layer.add_child(sp)
			sp.position = Vector2(r.get_center().x - r.size.x * 0.45, r.position.y - 20.0 * pt_k)
			sp.size = Vector2(r.size.x * 0.9, 30.0 * pt_k)
		var update := func(T: float) -> void:
			glow.a = 0.0 if T >= FREE_GLOW_S else sin(T / FREE_GLOW_S * PI)
			if sp != null:
				sp.a = maxf(0.0, 1.0 - T / 0.6)
				sp.t = T / 0.6
		update.call(0.0)
		_drive(moment_layer, maxf(FREE_GLOW_S, 0.6), update)
	if holding:
		revealed.connect(go, CONNECT_ONE_SHOT)   # Stage 12b: when the tokens light (_reveal_now), whichever reveal plays
	else:
		get_tree().process_frame.connect(go, CONNECT_ONE_SHOT)   # the row is laid out by then


## Puts "FREE ATTACKS" (Cinzel Bold 13, gold) over the hint's line, which says why (the mock's two lines).
func _free_head() -> void:
	var r: Rect2 = lay.hint
	var hd := _cinzel_label("FREE ATTACKS", 13, GOLD, true)
	hd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hd.set_meta("free_head", true)
	# 0.38.0c fault 14 (the long line ran to about 3.6 pt from the wood's sides on the iPhone): the long words only where
	# their ink keeps FREE_LINE_CLEAR from the wood each side, else the short ones (free_fits)
	var key := str(title.get_meta("free_key", ""))
	if key != "" and not free_fits(free_line(key), r.size.x):
		title.text = free_line(key, true)
	# the hint keeps its rect (no board piece moves); the head's ink and the line's share the wood's height in three even
	# gaps (above the head, between, under the line), placed by their ink from the glyphs' outlines (_ink_rows)
	var hi: Vector2 = _ink_rows(hd.get_theme_font("font"), hd.get_theme_font_size("font_size"), hd.text.to_upper())
	var li: Vector2 = _ink_rows(title.get_theme_font("font"), title.get_theme_font_size("font_size"), title.text)
	var wood_in: float = Kit.SLIM_WOOD * Kit.SLIM_STRIP   # the strip's rim, points (_free_head's strip is the slim inset_wood)
	var gap: float = (r.size.y - 2.0 * wood_in - (hi.y + li.y) / pt_k) / 3.0
	var head_ink: float = r.position.y + wood_in + gap
	hd.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_put(title.get_parent(), hd, Rect2(r.position.x, head_ink - hi.x / pt_k, r.size.x, 18.0))
	hd.set_meta("free_gap", gap)
	title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var sb := title.get_theme_stylebox("normal")
	if sb != null:
		sb.set_content_margin(SIDE_TOP, (head_ink + hi.y / pt_k + gap - r.position.y) * pt_k - li.x)
		sb.set_content_margin(SIDE_BOTTOM, 0.0)
	if gap < 2.0 or title.get_line_count() > 1:
		push_error("the hint: ‘%s’ under FREE ATTACKS: %d line(s), gaps of %.1f pt" % [title.text, title.get_line_count(), gap])


## Whether the long free-attack line keeps FREE_LINE_CLEAR from the hint strip's wood each side in a strip w_pt wide,
## its ink measured at the reference scale (WRAP_REF_K, as wrap_lines decides lines: phones of one width agree).
const FREE_LINE_CLEAR := 12.0


func free_fits(words: String, w_pt: float) -> bool:
	var fs: int = int(round(16.0 * WRAP_REF_K))
	var sp: Vector3 = _ink_span(title.get_theme_font("font") if is_instance_valid(title) else garamond, words, fs)
	var wood_in: float = Kit.SLIM_WOOD * Kit.SLIM_STRIP
	return (sp.y - sp.x) / WRAP_REF_K <= w_pt - 2.0 * (wood_in + FREE_LINE_CLEAR)


# ---- 6. The escape

## From the release (_master_free): a pale flare on the window (0.1 to 1.2 s) with embers, FREE in gold leaf over a dark
## band on the felt where PURGATORY stood, rising 10 pt, in 0.3 to 0.6 s, out 1.3 to 1.8 s. The window's held look
## fades as _master_free has it.
func _escape_start(at: float) -> void:
	var moves: bool = not reduce_motion
	var gen := page_gen
	var win: Rect2 = lay.cols[s.turn].window
	var flare: Control = null
	var wsp: Control = null
	if moves:
		var fr: float = win.size.x
		var wc := Vector2(win.get_center().x, win.position.y + win.size.y * 0.5)
		flare = _moment_piece(Moments.Flare.new(), Rect2(wc - Vector2(fr, fr), Vector2(fr, fr) * 2.0))
		flare.col = Color(1.0, 0.97, 0.88)
		wsp = _moment_piece(Moments.Sparks.new(), Rect2(wc - Vector2(win.size.x * 0.75, win.size.x * 0.6), Vector2(win.size.x * 1.5, win.size.x)))
		wsp.count = 18
		wsp.dot = 1.8 * pt_k
		wsp.rise = 20.0 * pt_k
		wsp.seed = 17
	# FREE where PURGATORY stood: the band's middle (Stage 12g)
	var mid: float = lay.table.position.y + (lay.t_mid as Rect2).get_center().y
	var top: float = mid - 40.0 * 1.2 / 2.0
	var band: Control = _moment_piece(Moments.Band.new(), Rect2(lay.table.position.x, top - 8.0, lay.table.size.x, 58.0))
	var word := _moment_title("FREE", 40.0, top)
	word.set_meta("escape_word", true)
	var sp: Control = null
	if moves:
		sp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 90.0, top - 14.0, 180.0, 64.0))
		sp.count = 14
		sp.dot = 1.8 * pt_k
		sp.rise = 30.0 * pt_k
		sp.seed = 23
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		if flare != null:
			var fs: float = maxf(0.4, ESCAPE_FLARE_S)
			var a: float = 0.0 if T < 0.1 or T >= fs else ((T - 0.1) / 0.25 if T < 0.35 else maxf(0.0, 1.0 - (T - 0.35) / (fs - 0.35)))
			flare.a = a
			wsp.a = a
			wsp.t = T / fs
		# Stage 12c: FREE in from ESCAPE_WORD_AT over ESCAPE_WORD_IN, its punch as it lands, out from ESCAPE_OUT_AT
		var k: float = clampf((T - ESCAPE_WORD_AT) / ESCAPE_WORD_IN, 0.0, 1.0)
		var o: float = _inout(T, ESCAPE_WORD_AT, ESCAPE_WORD_IN, ESCAPE_OUT_AT, maxf(0.01, ESCAPE_S - ESCAPE_OUT_AT))
		band.a = o
		word.modulate.a = o
		if moves:
			word.position.y = (top + ESCAPE_RISE_PT * (1.0 - k)) * pt_k
			word.pivot_offset = word.size / 2.0
			var pk: float = _punch_at(T, ESCAPE_WORD_AT + ESCAPE_WORD_IN)
			word.scale = Vector2(pk, pk)
			sp.a = o
			sp.t = T / ESCAPE_S
	update.call(0.0)
	_moment()
	_drive(moment_layer, ESCAPE_S, update, at)


# ---- Stage 8b: the Master owns Purgatory (build/main_screen/master_purgatory.md, Ben's cards after Stage 6b) ----

## Purgatory's dice edge: dim red (Ben's card "His carved dice (Rec.)": "a dim red edge"), no glow.
const PURG_EDGE := Color(0.62, 0.20, 0.20)


## Which of his moments the table shows now, for the turn player i, or "": "fall" (the roll that sends them in: he rises,
## laughs and sinks back), "watch" (their escape roll is next: he rises and watches), "fail" (the escape failed: he
## laughs and sinks back) or "free" (a 1, 2 or 3 freed them: he starts and lets go). Each plays once a turn (seen_*); a
## redraw after it shows the table without him. Still and headless: never (nothing moves there; the window's look and
## the carved dice say who he holds).
func _master_kind(i: int) -> String:
	if not animate or i != s.turn:
		return ""
	var p = s.seats[i]
	if s.phase == Rules.FATE:
		return "watch" if p.purgatory and not _awaken_on() else ""   # Stage 11d3: after the awakening's card
	if last_r.is_empty():
		return ""
	if p.purgatory and s.phase == Rules.END:
		if roll_purg:
			return "fail" if seen_escape != s.turn_count else ""
		return "fall" if seen_purg != s.turn_count else ""
	if last_r.get("escaped", false) and seen_escape != s.turn_count:
		return "free"
	return ""


## His rect on the table (points, from the table's top-left): standing on the floor at the dice's top (MASTER_GAP_PT
## clear), as wide as MASTER_W of the felt at most, at his cut's shape, centered on the felt. Stage 12h (Ben's card after
## 12g, "Behind the bar (Rec.)"): in Purgatory he stands from the score bar's top down to the dice, about his size before
## the bar came (12f), drawn over the bar's wood and under its words (_put_master); PURGATORY stays in front of him.
## Where MASTER_W of the felt is reached before the bar's top (the iPhone and the Max), he is that wide and his top is
## lower: he stands on the floor, never higher than the bar's top.
## over_bar false (crossing 1000, which is drawn under the bar): he stands in the band, his head MASTER_GAP_PT under the
## bar's foot, as in Stage 12g.
func _master_rect(over_bar := true) -> Rect2:
	var bw: float = float(_MasterRise.BUST.get_width())
	var aspect: float = bw / float(_MasterRise.BUST.get_height())
	var floor_y: float = lay.t_dice.position.y - MASTER_GAP_PT
	var x0: float = lay.t_dice.position.x
	var iw: float = lay.t_dice.size.x
	var top: float = (lay.t_bar as Rect2).position.y if over_bar else (lay.t_mid as Rect2).position.y + MASTER_GAP_PT
	var w: float = minf(iw * MASTER_W, (floor_y - top) * aspect)
	if w <= 20.0:
		push_error("the Master: no room on the felt between the score bar and the dice")
		return Rect2(x0, floor_y, iw, 0.0)
	var h: float = w / aspect
	return Rect2(x0 + (iw - w) / 2.0, floor_y - h, w, h)


## Stage 12h: the Purgatory Master goes into the score bar as its first child, so the bar's wood is under him and its
## words (POT, and THIS TURN and TOTAL, which fade while he is up: _MasterRise.hides) and hairlines are over him; every
## node put on the table after the bar (PURGATORY, the dice, the cards) is over him too.
func _put_master(m: Control) -> void:
	var bar: Control = score_bar
	if bar == null or not is_instance_valid(bar):
		push_error("the Master: no score bar to stand behind; he is put on the felt")
		_put(table_node, m, _master_rect())
		return
	var r: Rect2 = _master_rect()
	_put(bar, m, Rect2(r.position - (lay.t_bar as Rect2).position, r.size))
	bar.move_child(m, 0)


func _master_node(kind: String) -> Control:
	var m := _MasterRise.new()
	m.set_meta("kind", kind)
	m.light = MASTER_LIGHT
	m.pt = pt_k
	m.heave_px = MASTER_HEAVE_PT
	m.jaw_deg = MASTER_JAW_DEG
	m.jaw_drop = MASTER_JAW_DROP
	m.head_deg = MASTER_HEAD_DEG
	m.eye_glow = MASTER_EYE_GLOW
	m.eye_col = MASTER_EYE_COL
	m.squash = MASTER_FLINCH
	# up already when he was watching (a redraw while he watches, or the escape roll's page); else not yet out of the dark
	var up: bool = kind == "fail" or kind == "free" or (kind == "watch" and seen_watch == s.turn_count)
	m.rise = 1.0 if up else 0.0
	return m


## He comes up out of the dark at `at` (seconds from now), over MASTER_RISE_S, easing out: from black and unseen to his
## light, and from MASTER_ENTER_SCALE of his size to his size, where he stands (nothing slides), with a breath of smoke
## and embers at his foot. Reduce Motion: he only fades in (no growth, no embers: Ben's card E1, "Keep fades, drop moves").
## smoke false (Stage 11d3c, crossing 1000): his embers without the smoke's puffs, which rise over the big number.
func _master_rise(m: Control, at: float, smoke := true) -> void:
	m.back = 0.0 if reduce_motion else 1.0 - MASTER_ENTER_SCALE
	var tw := m.create_tween()
	moment_tweens.append(tw)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw)
	tw.tween_interval(at)
	tw.tween_property(m, "rise", 1.0, MASTER_RISE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not reduce_motion:
		_master_smoke_at(m, at, true, smoke)


## The laugh at `at` (Ben's card "Slow and small (Rec.)"): once, over MASTER_LAUGH_S, his head tilts back with the jaw
## opening a little and his shoulders heave, his eye sockets glowing ember-red, then all of it eases back (one smooth
## rise and fall, no shake); the laugh's sound at its start (behind SOUND_ON); then MASTER_HOLD_S, then he recedes.
## Reduce Motion (Ben's card "Fade header, keep glow (Rec.)"): no tilt, no heave, no jaw, but the eyes glow once on the
## same curve (light, not movement), the sound at its moment, then he fades out.
func _master_laugh(m: Control, at: float) -> void:
	var gen := page_gen
	_skippable(_after(at, func(): if gen == page_gen: _dice_fx("bust", 0, 0.05, LAUGH_DB)))
	var tw := m.create_tween()
	moment_tweens.append(tw)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw)
	tw.tween_interval(at)
	var moves: bool = not reduce_motion
	tw.tween_method(func(v: float):
		var c: float = 0.5 - 0.5 * cos(TAU * v)
		m.glow = c
		if moves:
			m.laugh = c, 0.0, 1.0, MASTER_LAUGH_S)
	tw.tween_callback(func(): m.laugh = 0.0; m.glow = 0.0)
	tw.tween_interval(MASTER_HOLD_S)
	_master_sink_on(tw, m)


## He recedes into the dark where he is: to MASTER_EXIT_SCALE of his size and to black and unseen, over MASTER_SINK_S,
## leaving a wisp of smoke. Reduce Motion: he only fades out.
## Stage 10b4, quick win 7 (Ben's card "Tap skips after the first time (Rec.)"): while the Master is up on the table and
## this is not his first fall of the match (his later falls and every escape roll), a touch sends him back at once: his
## tweens go with his node, the words he hid come back, and he leaves a wisp of smoke (none under Reduce Motion). The
## touch still does what it touched. Returns true if he was sent back.
func master_skip() -> bool:
	var m = master_rise
	if m == null or not is_instance_valid(m) or not m.is_inside_tree() or m.rise <= 0.0:
		return false
	var kind := str(m.get_meta("kind", ""))
	if master_falls < 1 or (kind == "fall" and master_falls < 2):
		return false
	if not reduce_motion:
		_master_smoke_at(m, 0.0, false)
	for n in m.hides:
		if n != null and is_instance_valid(n):
			n.self_modulate.a = 1.0
	m.hides = []
	master_rise = null
	m.get_parent().remove_child(m)
	m.queue_free()   # the tweens bound to him stop with him
	return true


## smoke false (Stage 11d3c: crossing 1000 and the escape): no wisp, whose puffs rise over the big number and the moment's
## words (the "grey circles" Ben saw in the 11d3 strips).
func _master_sink_on(tw: Tween, m: Control, smoke := true) -> void:
	tw.tween_callback(func():
		m.back = 0.0 if reduce_motion else 1.0 - MASTER_EXIT_SCALE
		if not reduce_motion and smoke:
			_master_smoke_at(m, 0.0, false))
	tw.tween_property(m, "rise", 0.0, MASTER_SINK_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)


## His breath of smoke and embers as he comes (embers true), or the wisp of smoke he leaves: Stage 8f's burn with no die
## (_Ember, face 0), three across his foot, each a third of his width, at `at` seconds from now; none after a redraw.
func _master_smoke_at(m: Control, at: float, embers: bool, puffs := true) -> void:
	var gen := page_gen
	var mw: WeakRef = weakref(m)
	var go := func():
		var n = mw.get_ref()
		if gen != page_gen or n == null:
			return
		var g: Rect2 = n.get_global_rect()
		var side: float = g.size.x / 3.0
		for k in 3:
			var core := Rect2(g.position.x + side * k, g.end.y - side * 1.15, side, side)
			var e := _ember(core, "burn", 0)
			e.set_meta("master_smoke", true)
			if not embers:
				e.embers = 0
			if not puffs:
				e.puffs = 0
	if at <= 0.0:
		go.call()
	else:
		_skippable(_after(at, go))


## The release: at the landing of the first die that freed the player (a 1, 2 or 3, the rules as built) he starts, with
## a flash of red and the start's sound (dice poker's _flinch(), behind SOUND_ON); from the start's end he sinks and the
## window loses his look over HELD_FADE_S, and the freeing dice, which landed as his, turn back to the player's, one by
## one (ANIM_PURG_STEP) in small flares. Reduce Motion: no squash and no flares; he and the look fade.
func _master_free(m: Control) -> void:
	var faces: Array = last_r.get("faces", [])
	var j := 0
	for k in faces.size():
		if int(faces[k]) <= int(s.cfg.low_max):
			j = k
			break
	var land: float = j * _die_step(faces.size()) + ANIM_DIE * DIE_FORM_PART
	var gen := page_gen
	_skippable(_after(land, func():
		if gen == page_gen:
			_dice_fx("skull", 0, 0.05, START_DB)
			_dice_fx("snuff", 0, 0.05, START_DB - 6.0)))
	var tw := m.create_tween()
	moment_tweens.append(tw)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw)
	tw.tween_interval(land)
	tw.tween_property(m, "flash", 1.0, 0.06)
	if not reduce_motion:
		tw.parallel().tween_property(m, "flinch", 1.0, MASTER_FLINCH_IN)
		tw.tween_property(m, "flinch", 0.0, MASTER_FLINCH_OUT).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(m, "flash", 0.0, 0.45)
	else:
		tw.tween_property(m, "flash", 0.0, 0.45)
	var release: float = land + MASTER_FLINCH_IN + 0.1
	escape_end = release + ESCAPE_S   # Stage 11d3: crossing 1000 on this roll waits for the escape
	_escape_start(release)
	# Stage 11e (POLISH.md, 11d3c): the big number and the total stay down while FREE is up (gone ESCAPE_S after the
	# release), then fade in over NOTICE_IN; before, they came back as he sank, under FREE
	m.hold = 1.0
	var twn := m.create_tween()
	moment_tweens.append(twn)   # the practice waits for it too (moment_busy)
	_skippable(twn)
	twn.tween_interval(release + ESCAPE_S)
	twn.tween_property(m, "hold", 0.0, NOTICE_IN)
	var tw2 := m.create_tween()
	moment_tweens.append(tw2)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tw2)
	tw2.tween_interval(release)
	_master_sink_on(tw2, m, false)   # Stage 11d3c: no wisp over the escape's FREE and the number
	var held: Control = own_win.get_meta("held") if own_win != null and own_win.has_meta("held") else null
	if held != null:
		var twh := _skippable(held.create_tween())
		twh.tween_interval(release)
		twh.tween_property(held, "modulate:a", 0.0, HELD_FADE_S)
	if tray == null:
		return
	var k := 0
	for d in tray.get_children():
		var art = d.get_meta("pips") if d.has_meta("pips") else null
		if art is _Face and art.carved > 0.0:
			var twc: Tween = _skippable(art.create_tween())
			twc.tween_interval(release + k * ANIM_PURG_STEP)
			if not reduce_motion:
				twc.tween_callback(_flare_at.bind(weakref(d), page_gen))
			twc.tween_property(art, "carved", 0.0, CARVE_S)
			k += 1


## How a seat's window shows him (Ben's card "A: Master in glass (Rec.)"): -1 not at all, else the look's opacity now:
## 1 while the seat is held; 0 on the roll that sends the turn player in (the fall's sequence brings it in); 1 on the
## escape roll that frees them (the release takes it away).
func _held_alpha(i: int) -> float:
	var p = s.seats[i]
	if i == s.turn and animate and view == "turn":
		var mk := _master_kind(i)   # the page being built (master_rise is still the last page's here)
		if mk == "fall":
			return 0.0
		if mk == "free":
			return 1.0
	return 1.0 if p.purgatory else -1.0


## A die drawn as the Master's carved die (Stage 8b): carved 1 is his, 0 the player's (the fall turns it, the release
## turns it back). Only a painted face takes it.
func _carve(d: Control, carved: float) -> void:
	var art = d.get_meta("pips") if d.has_meta("pips") else null
	if art is _Face:
		art.carved = carved
		d.set_meta("carved", true)


## His carved face over a player's face (_Face.carved), drawn in the face's own place and pose, at full light: the
## face's dimming (a 1, 2 or 3 scores nothing) is the face's material and is not his. His faces are the Master's carved
## bone-and-gold dice, the home menu's (assets/art/runtime/dice/1.png to 6.png, the room's; no skull face, no new art).
## Their import has no mipmaps (the room draws them large), so tex() makes a copy with mipmaps once, for the rival rows'
## 24 pt; the room's own import is not changed.
class _Carved extends Control:
	static var _carved_tex: Array = []
	static func tex(face: int) -> Texture2D:
		if _carved_tex.is_empty():
			for f in range(1, 7):
				var src: Texture2D = PerfReadout.load_timed("res://assets/art/runtime/dice/%d.png" % f)
				var img: Image = src.get_image()
				if img.is_compressed():
					img.decompress()
				img.generate_mipmaps()
				_carved_tex.append(ImageTexture.create_from_image(img))
		return _carved_tex[clampi(face, 1, 6) - 1]

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var f = get_parent()
		if f is _Face:
			f.paint(self, tex(f.face))


## A seat's window while it is in Purgatory (0.38.0c fix round, Ben's card 2026-12-14: "The seven Purgatory windows go
## into the game in this round"): its Sin's own Purgatory window, assets/art/runtime/sins/<sin>_purgatory.png (640 x 820,
## the window art's size and arch; build/main_screen/art039/record.md), drawn over the window's art, under its edge, at
## the layer's opacity (_held_alpha: faded in on the fall, out on the escape, the timings of Stage 8b's look). Before it
## this layer was look A: the Sin's glass gone to night with the Master's full picture standing in it, over the window
## darkened to 0.55. tex null (real_art off): a dark flat arch.
class _Held extends Control:
	var tex: Texture2D
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # drawn smaller than its 640 x 820, as the window art
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			return
		var r: float = size.x / 2.0
		var pts := PackedVector2Array([Vector2(0, size.y)])
		for k in 33:
			var a: float = PI + PI * k / 32.0
			pts.append(Vector2(r, r) + Vector2(cos(a), sin(a)) * r)
		pts.append(Vector2(size.x, size.y))
		draw_colored_polygon(pts, Color(0.1, 0.08, 0.1))


## The seat's Purgatory window: the path its layer loads (the tests read it).
static func purgatory_path(sin: String) -> String:
	return "res://assets/art/runtime/sins/%s_purgatory.png" % sin


## The Master on the felt (Stage 8b): the hand cut (tools/master_cut.py: bust, skull, jaw), the skull on the bust and the
## jaw on the skull, posed from a few numbers so the same numbers draw the same picture: rise 0 (in the dark: black and
## unseen, at 1 - back of his size) to 1 (at his light and size), always standing where he stands; laugh 0 to 1 (the
## shoulders heaved, the skull tilted back, the jaw a little open); glow 0 to 1 (the eye sockets lit); flinch 0 to 1 (squashed to
## squash from his foot); flash 0 to 1 (red); fade (his opacity on top). His foot fades into the felt. Light: his light
## (MASTER_LIGHT).
class _MasterRise extends Control:
	const BUST := preload("res://assets/art/master/purgatory/bust.png")
	## The violin's scroll and pegs in BUST's pixels (opaque, right of the bow hand), measured on bust.png in 0.38.0e; a
	## new bust picture means measuring again (fix038e_test test_draw_scroll measures it itself and fails if it moves).
	const SCROLL := Rect2(800, 372, 124, 120)
	const SKULL := preload("res://assets/art/master/purgatory/skull.png")
	const JAW := preload("res://assets/art/master/purgatory/jaw.png")
	# in the bust's pixels (tools/master_cut.py prints them; keep in step)
	const SKULL_AT := Vector2(377, 132)
	const JAW_AT := Vector2(376, 250)
	const NECK := Vector2(438, 300)
	const HINGE := Vector2(487, 256)
	const FOOT_SHADER := "shader_type canvas_item;
uniform float from = 0.78;
void fragment() { COLOR.a *= 1.0 - smoothstep(from, 1.0, UV.y); }
"
	var fig := Node2D.new()
	var bust := Sprite2D.new()
	var skull := Sprite2D.new()
	var jaw := Sprite2D.new()
	# his eye sockets in the skull piece's pixels (centers and half sizes, read from skull.png on a 10 px grid,
	# scratch/stage8b/skull_grid.png): the glow is drawn over them, added light, inside each socket
	const EYES := [[Vector2(47, 49), Vector2(16, 13)], [Vector2(120, 56), Vector2(13, 11)]]
	var eyes: Array = []
	var light := 1.0
	var heave_px := 2.5      # points
	var pt := 1.0            # pixels a point (TableScreen.pt_k)
	var jaw_deg := 4.0
	var jaw_drop := 5.0
	var head_deg := 6.0
	var eye_glow := 1.0
	var eye_col := Color(0.92, 0.19, 0.04)
	var squash := Vector2(1.05, 0.96)
	var back := 0.06         # how much smaller he is at rise 0 (set for the way in or the way out)
	var rise := 0.0:
		set(v):
			rise = v
			_apply()
	var laugh := 0.0:
		set(v):
			laugh = v
			_apply()
	var glow := 0.0:         # the eye sockets' glow, 0 to 1 (the laugh sets it; under Reduce Motion it comes alone)
		set(v):
			glow = v
			_apply()
	var flinch := 0.0:
		set(v):
			flinch = v
			_apply()
	var flash := 0.0:
		set(v):
			flash = v
			_apply()
	var fade := 1.0:
		set(v):
			fade = v
			_apply()
	## The table's words that fade while he is up (TableScreen._table_v2 sets them, with Reduce Motion on too): their
	## self_modulate's alpha is 1 - rise, so they go as he rises and come back as he sinks. self_modulate, not modulate:
	## the page's reveal fades the same labels in by their modulate (_refresh), and the two multiply.
	var hides: Array = []
	## Stage 11e (POLISH.md, 11d3c): the escape keeps the words he hid down while FREE is up, as the mock shows: they
	## come back by 1 - max(rise, hold), and _master_free lets hold go once FREE has gone.
	var hold := 0.0:
		set(v):
			hold = v
			_apply()
	func pose() -> void:
		_apply()
	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var W := Vector2(BUST.get_width(), BUST.get_height())
		bust.texture = BUST
		bust.centered = false
		bust.offset = -Vector2(W.x / 2.0, W.y)   # the bust's origin: the middle of its foot
		var mat := ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = FOOT_SHADER
		bust.material = mat
		skull.texture = SKULL
		skull.centered = false
		skull.position = NECK - Vector2(W.x / 2.0, W.y)
		skull.offset = SKULL_AT - NECK
		jaw.texture = JAW
		jaw.centered = false
		jaw.offset = JAW_AT - HINGE
		skull.add_child(jaw)
		var grad := Gradient.new()
		grad.set_color(0, Color.WHITE)
		grad.set_color(1, Color(1, 1, 1, 0))
		grad.add_point(0.45, Color(1, 1, 1, 0.75))
		var gt := GradientTexture2D.new()
		gt.gradient = grad
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 64
		gt.height = 64
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		for e in EYES:
			var sp := Sprite2D.new()
			sp.texture = gt
			sp.material = add
			sp.position = SKULL_AT - NECK + e[0]
			sp.scale = e[1] * 2.0 / 64.0
			sp.visible = false
			skull.add_child(sp)
			eyes.append(sp)
		bust.add_child(skull)
		fig.add_child(bust)
		add_child(fig)
	## Posed when it is laid out: a size set before it is in the tree sends no resized, so both are caught here.
	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED or what == NOTIFICATION_READY:
			_apply()
	## For each of the cut's columns, its highest drawn pixel (alpha over a quarter) as a share of the cut's height (1:
	## none), from the picture itself, once.
	static var _tops := PackedFloat32Array()
	static func tops() -> PackedFloat32Array:
		if _tops.is_empty():
			var img: Image = BUST.get_image()
			if img.is_compressed():
				img.decompress()
			var w := img.get_width()
			var h := img.get_height()
			_tops.resize(w)
			for x in w:
				_tops[x] = 1.0
				for y in h:
					if img.get_pixel(x, y).a > 0.25:
						_tops[x] = float(y) / h
						break
		return _tops
	## The rect he covers now, in this node (the tests and the contrast tool read it).
	func covered() -> Rect2:
		var k: float = size.x / BUST.get_width()
		var h: float = BUST.get_height() * k
		return Rect2(0.0, size.y - h, size.x, h) if fade > 0.0 and rise > 0.0 else Rect2()
	func _apply() -> void:
		if size.x <= 0.0:
			return
		var k: float = size.x / BUST.get_width()
		var h: float = BUST.get_height() * k
		var sq: Vector2 = Vector2.ONE.lerp(squash, flinch)
		fig.position = Vector2(size.x / 2.0, size.y)   # he stands where he stands: nothing slides
		fig.scale = Vector2(k, k) * sq * lerpf(1.0 - back, 1.0, rise)
		bust.position = Vector2(0.0, -laugh * heave_px * pt / k)
		skull.rotation = deg_to_rad(-head_deg * laugh)
		jaw.position = HINGE - NECK + Vector2(0.0, jaw_drop * laugh)
		jaw.rotation = deg_to_rad(jaw_deg * laugh)
		for e in eyes:
			e.visible = glow > 0.0
			e.modulate = Color(eye_col.r, eye_col.g, eye_col.b, eye_glow * glow)
		var c := Color(light, light, light).lerp(Color(1.0, 0.42, 0.36) * light, flash * 0.6) * rise   # out of the dark
		fig.modulate = Color(c.r, c.g, c.b, fade * rise)
		fig.visible = rise > 0.0 and fade > 0.0
		for n in hides:
			if n != null and is_instance_valid(n):
				n.self_modulate.a = 1.0 - maxf(rise, hold)

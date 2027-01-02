## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the constants, the shared variables, the signals and the static test switches; no functions.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/pieces.gd extends this file.
extends Control

signal fed(sound: String, ms: int, db: float)   # a sound or a haptic was asked for (_feedback): the evidence tool writes a clip's sound track from it

const Rules = preload("res://game/rules.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")
const MatchLog = preload("res://ui/match_log.gd")
const Version = preload("res://ui/version.gd")

const CINZEL_FILE := preload("res://assets/fonts/Cinzel-Rounded.ttf")    # titles, names, scores, dice, short button labels (#125: the rounded letters Ben picked, drawn over Cinzel, one weight; tools/rounded_font.py)
const GARAMOND_FILE := preload("res://assets/fonts/EBGaramond.ttf")    # every sentence and hint (OFL, added in 0.28.0)
const Room = preload("res://ui/room.gd")   # the main menu's picture: the room, drawn in its own viewport
const Kit = preload("res://ui/kit.gd")     # the painted kit: the one set of pieces every control, strip, plate and card is drawn from
const SoftLight = preload("res://ui/soft_light.gd")   # #86: the soft light the glows, embers and smoke are drawn with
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
const LEADER := Color("c9cfdb")       # the leader's crown, score and plate rim, nothing else (the name keeps its seat color: #112)
const TARGETABLE := Color("3fd6c1")   # the rim of a strip that says what firing would do (the window's outline is its seat's color, #116)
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
	"Roll all your dice once a turn. 4,\u00a05,\u00a0and\u00a06 score 40,\u00a050,\u00a0and\u00a060. 1,\u00a02,\u00a0and\u00a03 score nothing.\n\nWhen a player reaches 1000, finish the round. Then the highest score wins. A\u00a0tie is a\u00a0draw.\n\nEnd your turn, then pass the phone to the next player.",
	"After you roll, you can buy one die a turn for 50 points, unless\u00a0you\u00a0Feast. In rounds 3,\u00a05,\u00a07, and so on, the player in last place gets a free\u00a0die.\n\nEach Sin has two abilities. Both awaken in round\u00a02. Tap a Sin’s window to read them. You can use one each turn, when its button lights up.\n\nTalk and make deals. Promises are not\u00a0binding.",
	"Too many low dice (1,\u00a02,\u00a0or\u00a03) send you to Purgatory: 2\u00a0of\u00a02, 3\u00a0of\u00a03, 3\u00a0of\u00a04, 4\u00a0of\u00a05, or\u00a05\u00a0of\u00a06.\n\nYou score nothing and your turn ends. Roll a 1,\u00a02,\u00a0or\u00a03 next turn to get out.",
	"Starts when a player reaches 700.\n\nVengeful Strike, Voracious Bite, Lethargic Aura, and Superiority are free.\n\nGetting sent to Purgatory costs\u00a0a\u00a0die\u00a0or\u00a050\u00a0points.\n\nEveryone gets at least 2 turns in Danse Macabre, even if someone has\u00a01000.",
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
## #86 (Ben's cards "Thrown onto the table (Recommended)", "Reroll thrown, swap not (Recommended)"): the turn player's
## rolled dice fly in from under the table's near rim for THROW_PART of ANIM_DIE, then land with one small hop over the
## rest. Its own share: DIE_FORM_PART also times the reveal's start, the pot's dice and the Master's release.
@export var THROW_PART := 0.6
@export var THROW_HOP := 0.13       # the hop after it lands, in die heights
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
## #86 (Ben's card "Fly into THIS TURN (Recommended)"): a number leaves its die at its pop and lands in THIS TURN this
## much later, which steps and jumps LAND_JUMP as it lands. The last landing and the punch fit in the time the reveal
## had (POP_S, PUNCH_S and AFTER_FADE after the last pop): the tokens light while the punch ends.
@export var POINT_FLY_S := 0.3
@export var POINT_SCALE := 0.8      # its size against a later pop's (POP_TEXT_PT)
@export var COST_READ_S := 0.12    # #86: the roll's own score stands this long before a paid Whisper's 50 comes off it
@export var LAND_JUMP := 1.08
@export var LAND_JUMP_S := 0.12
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
## behind PURGATORY across the felt, over the score bar and its words since #77 (_put_master; card "Much bigger (Rec.)"), head and shoulders, laughs (the free hand cut of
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
## Purgatory across the whole screen (#119; Ben's cards "Full screen, End turn on top (Recommended)", #110, "Start it
## (Recommended)", #118; the figures are the approved clips', #109): his picture's height and its foot as shares of the
## screen's height, upright and sideways. Where PURGATORY would cross his teeth he stands higher (_full_rect).
@export var PURG_FULL_UP := Vector2(0.82, 1.0)
@export var PURG_FULL_SIDE := Vector2(1.06, 0.95)
@export var PURG_VEIL := 0.72        # the dark over the table behind him
@export var PURG_BAND := 0.8         # the dark band behind PURGATORY, in front of him, at its middle
@export var PURG_BAND_PT := 68.0     # ... and its height
@export var PURG_BIG_SHARE := 0.66   # Ben's card "Larger (Recommended)": PURGATORY's width while he is up, a share of the screen's (never smaller than on the table)
@export var PURG_BIG_PT := 72.0      # ... and its letters at most (40 on the table)
@export var PURG_GROW_S := 0.45      # a failed escape: from where he watched to the whole screen, as his laugh starts
@export var MASTER_GAP_PT := 6.0     # clear of the pot's dish above and the dice below
@export var MASTER_RISE_S := 0.78    # (0.52 until 2026-12-23; Ben's card "As in the 1.5 clip (Recommended)": his moves 1.5 times as long, his fade 1 s) he comes up out of the dark as the window takes his look (0.4 until Stage 9: Ben's card after 8b, "About 1.3x (Rec.)", scaled the four timings)
@export var MASTER_ENTER_SCALE := 0.94   # ... from this share of his size, up to his size (toward the viewer)
@export var MASTER_LAUGH_S := 1.35   # x 1.5 with the rise, 2026-12-23 (0.9 since Stage 12c, 1.43 before; 1.1 until Stage 9, x 1.3) the laugh: his head goes back and comes forward again over this long, once
@export var MASTER_HEAVE_PT := 2.5   # his shoulders heave up this far at its top, once
@export var MASTER_JAW_DEG := 4.0    # the jaw opens this far about its hinge at its top
@export var MASTER_JAW_DROP := 5.0   # and drops this far (the cut's pixels)
@export var MASTER_HEAD_DEG := 6.0   # the skull tilts back this far at its top
@export var MASTER_EYE_GLOW := 1.0   # his eye sockets' glow at its top (added light, 0 to 1; 0.85 with the candle color)
@export var MASTER_EYE_COL := Color(0.92, 0.19, 0.04)   # Ben's card "Ember red (Rec.)": the mean color of Wrath's painted eyes (his first window's, until 2026-12-26: 234, 49, 11)
@export var MASTER_HOLD_S := 0.15   # Stage 12c (was 0.455); after the laugh, before he recedes (0.35 until Stage 9, x 1.3)
@export var MASTER_SINK_S := 1.0     # he recedes into the dark, on every exit (Ben, 2026-12-23: "the master fade needs to be 1 second", card "Every exit"; 0.45 since Stage 12c)
@export var MASTER_EXIT_SCALE := 0.95    # ... drawing back to this share of his size
@export var MASTER_FLINCH := Vector2(1.05, 0.96)   # the start (dice poker's _flinch()): squashed, then back
@export var MASTER_FLINCH_IN := 0.12   # x 1.5 with the rise, 2026-12-23 (was 0.08)
@export var MASTER_FLINCH_OUT := 0.6   # ... (was 0.4)
@export var DRAW_RISE_S := 0.52      # the Draw page's Master: his rise and his laugh, on their own since 2026-12-23 (Ben's card "Back to the old speed"; they were MASTER_RISE_S and MASTER_LAUGH_S)
@export var DRAW_LAUGH_S := 0.9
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
@export var MASTER_SMOKE_S := 1.2     # the smoke at the Master's foot, as he comes and as he goes
# the awakening (Ben's card "Big window first (Recommended)"): the Sin's window grows from its place to the middle of the
# table over AWAKEN_BIG_IN, stays lit until AWAKEN_BIG_OUT_AT and is back in its place AWAKEN_BIG_OUT later; then the
# ability tokens forge, then the card
@export var AWAKEN_BIG_IN := 0.3
@export var AWAKEN_BIG_OUT_AT := 1.25
@export var AWAKEN_BIG_OUT := 0.3
@export var AWAKEN_NAME_AT := 0.2     # the Sin's name starts to come in, under its window ...
@export var AWAKEN_NAME_IN := 0.3     # ... rising AWAKEN_RISE_PT over this long, then its punch
@export var AWAKEN_RISE_PT := 14.0    # the Sin's name rises this far as it comes in
@export var AWAKEN_NAME_OUT_AT := 1.25   # the name and the wash go as the window goes back ...
@export var AWAKEN_NAME_OUT := 0.3    # ... over this long
@export var AWAKEN_FORGE_AT := 1.55   # the first ability token forges in once the window is back ...
@export var AWAKEN_FORGE_GAP := 0.18  # ... the second this much later, a beat
@export var AWAKEN_FORGE_S := 0.3     # each over this long
@export var AWAKEN_BOARD_AT := 2.05   # POT and the dice slots go from this time ...
@export var AWAKEN_BOARD_OUT := 0.3   # ... over this long, gone before the card comes
@export var AWAKEN_CARD_AT := 2.4     # the awakening's card comes up this long after the turn page (was 1.45)
@export var DANSE_CARD_GAP := 0.1     # the card on what Danse Macabre changes comes up this long after the turn page is in (TURN_START_S)
@export var HIT_GLOW_S := 0.5         # the hit: the window's rim and the plate glow red at 0, fading over this long
@export var HIT_FLOAT_AT := 0.15      # ... the change pops in over the plate (the punch) and floats up from this time (was 0)
@export var HIT_FLOAT_S := 0.75       # ... over this long (was 0.9)
@export var HIT_RISE_PT := 30.0       # ... this far
@export var HIT_COUNT_AT := 0.3       # ... the plate counts down in red from this time (was 0)
@export var HIT_COUNT_S := 0.45       # ... over this long (was 0.6)
@export var HIT_STRIP_AT := 0.75      # ... and the strip's words come in at this time (was 0.95)
@export var CROSS_MASTER_AT := 0.1    # Danse Macabre starting (700), from the count's landing: the Master rises with gold eyes (was 0.35)
## ... then in order, each from the end of the one before (_cross_start): his rise (MASTER_RISE_S), his laugh in full view,
## and he goes (MASTER_SINK_S); then DANSE MACABRE comes and the room dies (ui/table/dying_room.gd: NAME_*, ROT_*).
@export var CROSS_LAUGH_S := 0.75     # his laugh, once he is fully up (Ben's card "B, 0.75 seconds"; 0.5 until 2026-12-23, behind the words)
@export var CROSS_GONE_S := 0.05      # the page stands this long without him before the name, and without the name before its picture is taken (dying_room.gd)
@export var CROSS_EYE_COL := Color(1.0, 214.0 / 255.0, 120.0 / 255.0)   # the Master's eyes as Danse Macabre starts (the mock's gold)
@export var FINAL_LINE_AT := 0.15     # DANSE MACABRE opening a turn: the title in with its punch at 0, its line a beat later (was with the title)
@export var FINAL_OUT_AT := 1.6       # ... held to this (1.0, and gone at 1.3, until Ben's card "About 2 seconds (Recommended)", 2026-12-29)
@export var FINAL_GONE_AT := 1.85     # ... out by this; only then the score bar, whose place they take, comes back
@export var FINAL_OPEN_S := 2.0       # ... by this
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
## Test only: screen insets [left, top, right, bottom] in viewport units in place of the device's own (a half turn; #80).
static var fake_insets: Array = []
## Points and insets (top, bottom, left, right) of the devices the turn screen is laid out for (docs/layout-v2.md).
## Portrait only (Ben, 2026-11-29) until #80 (Ben, 2026-12-21: "Landscape too"): the sideways sizes are the *_side ones.
const DEVICES := {
	"iphone": {"w": 393.0, "h": 852.0, "t": 59.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone_max": {"w": 440.0, "h": 956.0, "t": 62.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone17": {"w": 402.0, "h": 874.0, "t": 62.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone15_max": {"w": 430.0, "h": 932.0, "t": 59.0, "b": 34.0, "l": 0.0, "r": 0.0},   # Ben's own phone: not a supported size, for the home screen's stills only (tools/room_shots.gd)
	"mini_p": {"w": 744.0, "h": 1133.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_p": {"w": 1032.0, "h": 1376.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_half": {"w": 688.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_third": {"w": 459.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"mini_half": {"w": 372.0, "h": 1133.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"duo_folded": {"w": 466.0, "h": 678.0, "t": 0.0, "b": 34.0, "l": 0.0, "r": 84.0},   # Ben's Duo, iOS safe area read on 0.38.0 and 0.40.0 build 175 (docs/RECEIPTS.md "#51: Ben's Duo readings")
	"duo_open": {"w": 669.0, "h": 951.0, "t": 0.0, "b": 34.0, "l": 0.0, "r": 0.0},   # the same readings, open and upright
	"ipad": {"w": 820.0, "h": 1180.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},   # Ben's base 11-inch iPad (Ben's card, 2026-12-20: "820 x 1180 points (Recommended)"), the other iPads' insets; for the captures, not in SUPPORTED
	# #80: held sideways, and iPad windows. The phones' insets are guesses until a build is read on them (docs/RECEIPTS.md "#80")
	"iphone_side": {"w": 852.0, "h": 393.0, "t": 0.0, "b": 21.0, "l": 59.0, "r": 59.0},
	"iphone_max_side": {"w": 956.0, "h": 440.0, "t": 0.0, "b": 21.0, "l": 62.0, "r": 62.0},
	"duo_folded_side": {"w": 678.0, "h": 466.0, "t": 0.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"duo_open_side": {"w": 951.0, "h": 669.0, "t": 0.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"ipad_side": {"w": 1180.0, "h": 820.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_side": {"w": 1376.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"win_square": {"w": 700.0, "h": 700.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"win_strip": {"w": 1376.0, "h": 486.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"win_small": {"w": 500.0, "h": 500.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"mini_side": {"w": 1133.0, "h": 744.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
}
## The test sizes that stand for an iPad or a window on one (device_word).
const IPADS := ["mini_p", "mini_half", "mini_side", "pro_p", "pro_half", "pro_third", "pro_side", "ipad", "ipad_side", "win_square", "win_strip", "win_small"]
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
var dice_swapped := false    # #86: the last ability used swapped or copied a die (_step); a roll clears it: such a die is not thrown (_pop_dice)
var seen_rolls := []         # a seat: the last roll shown at the last redraw (null: that seat's dice not drawn yet)
var counting := {}           # a seat: its points still counting to the new total (a Tween)
var seats := 4               # players in the next match: chosen on the How to play card before the first turn
var player_names: Array = ["", "", "", ""]   # typed on setup, up to NAME_MAX; "" is "Player n". Kept across matches
const NAME_MAX := 8   # Ben, 2026-11-29 (it was 10)
var fresh := true            # no turn has begun: the number of players can still be changed
var s                        # the match (game/state.gd)
var rng = null               # set before the screen enters the tree to script the dice; else random
var sins: Array = []         # set to fix the Sins; else dealt at random
var safe_moving := false       # _apply_safe is moving the screen's sides: one rebuild once all four are set
var safe_seen := Rect2i()       # the display's safe rect at the last look (_watch_safe)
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
var final_row: HBoxContainer   # the red bar's words in a row
var final_pad: Control       # ... the room its words leave for the menu's lines where they need it (_final_banner)
var final_box: Control       # FINAL ROUND · BEAT 1040, under the top bar
var final_label: Label      # its first words, FINAL ROUND, small in gold leaf
var final_beat: Label       # ... and its last, BEAT 1040 or YOU LEAD, large (#116)
## #116 (Ben's card "Red (Recommended)", 2026-12-25): the bar's sizes, points: its first words, its last, the least the last
## go down to where a long name does not fit, and the gap between the two.
const FINAL_PT := 13.0
const FINAL_BEAT_PT := 20.0
const FINAL_BEAT_LEAST := 13.0
const FINAL_GAP := 10.0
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
## happens; saved under [prompts] in settings_path, one key a tip. Since 2027-01-01 each person sees them during the first
## match ("<tip>_<seat>" in tips_seen; the last-round tip is the table's, once), and they are said in the message bar.
## 0.38.0d part 8 (Ben's card "One more first-match tip (Recommended)"): "window", after "roll".
const TIPS := ["roll", "window", "buy", "awaken", "ability", "fall", "hit", "final"]
var tips := false               # this screen shows the tips: ui/main.gd sets it (as saves), so no test or tool table shows them unasked
var tips_seen := {}             # tip key -> true: seen in an earlier match, by everyone; "<tip>_<seat>": by that seat in this one
var tip_turns := {}             # 0.38.0d part 8: tip key -> the turn (s.turn_count) it showed in on this screen
var tip_last_turn := -1         # ... and the turn the last tip showed in (the window tip shares a turn with no other)
var tip_bar := ""               # the tip the message bar says now ("": none), and what the bar says without it
var tip_under := ""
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
var cpu_aim := -1               # the seat a CPU is about to act on, its window lit (ui/cpu_play.gd _say); -1 for none
var cpu_pick := ""              # what a CPU chose on its Strike or Cut a Deal card ("points", "die"), shown before it counts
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
var pot_label: Label            # the spare dice, on Buy a die's second line ("50 · 5 left")
var tray: Control               # the active player's dice
var banner: Label               # PURGATORY in the active panel
var pick_sel := ""              # the Sin tapped on the pick screen, not yet taken
var arrivals: Array = []        # round 4: dice taken this turn that the taker rolls from next turn: {seat, from}
var returned := ""              # the pass page's line when a lent die went back at the end of the turn
var take_btn: Button
var final_seen := ""            # the final round's leader and score last written in the match log
var purg_layer: Control         # #119: the Master over the whole screen with his veil, PURGATORY and End turn: over the board and the controls, under every card
var purg_word: Control          # #119: what carries PURGATORY from its larger place under him to its place on the table (_purg_at)
var purg_lifted: Control        # End turn while it is on that layer and the dice still land (it takes no tap until _reveal_now), or null
var moment_layer: Control       # Stage 11d3: the turn page's moments, over the board and the controls
var awaken_seen := -1           # Stage 11d3: the turn whose awakening has started
var awaken_state := ""          # ... "play" (its sequence), "card" (its card up), "leaving" (the card fading out), "done"
var awaken_closed := false      # ... its card has gone: the redraw after it drops the page as it was (no Quiet crossfade)
var awaken_card: Control        # ... its card (the tests read its words)
var hit_due := {}               # Stage 11d3: seat -> its loss from the ability just shown (_show_result), for the hit
var hit_reveal := {}            # ... the same, kept until a roll still landing has landed (_reveal_now counts them)
var cross_due := {}             # Stage 11d3: {w, pts, turn} when Danse Macabre has just started, at 700 (_final_round)
var cross_hold := false         # ... the red bar and the dead room wait for its moment
var cross_run := false          # ... which has not ended yet, the dying room included: the turn's card waits for it (_awaken_on)
var danse_seen := false         # ... and has been queued: it plays once a match (saved)
var reach_due := {}             # {w, pts, turn} when a player has just reached 1000 and nobody else is on it (_final_round)
var reach_hold := false         # ... the red bar alone waits for its short moment (ui/table/overtake.gd)
var cross_node: Control         # ... the Master on the felt for it
var escape_end := -1.0          # Stage 11d3: on this page, seconds from its build until the escape has played (-1: none)
var final_open_seen := -1       # Stage 11d3: the turn whose FINAL ROUND opening has played
var room_seen: Array = []       # the seats the room has died in front of, or is about to: once a person (saved; ui/table/final_look.gd, _room_lives)
var free_head := false          # Stage 11d3: an attack went free on this draw: FREE ATTACKS over the hint
var free_key := ""              # ... which
var title: Label             # the page's heading: the hint line on the turn screen, the title of a page
var text: Label              # under the score: the total on its pill or the Purgatory line (the turn screen); the instruction on a page
var total_box: Control       # the turn screen's total as drawn: since Stage 12g the score bar's total with its › (_score_bar)
var buttons: Control         # the page's buttons at the bottom
var safe_l := 0.0              # the safe area's insets, in viewport units (_apply_safe): this whole screen sits inside them,
var safe_t := 0.0              # ... and only the backgrounds and dimmers (bleeds) reach out under the status bar and home bar
var safe_r := 0.0
var corner_r := 0.0            # upright, the right inset the system reports though the pages use the full width: a camera is in the top right corner (_top_right_in)
var safe_b := 0.0
var safe_set := false          # the insets have been applied once (a screen with none is never moved)
var bleeds: Array = []         # the fills that reach the screen's edges
var safe_bars: CanvasLayer     # fake_safe: the unsafe zones in translucent red
var page_top := MARGIN_TOP   # the page's margins inside the safe area
var page_bottom := MARGIN_BOTTOM
const CPU_DID_PT := 24.0
var did_label: Label = null   # what the computer did this turn, where the buttons stand on a person's
var howto: Control           # the How to play card, over everything
var help_btn: Button
var sin_card: Control        # a Sin's two abilities, over everything
var sin_title: Label
var sin_text: Control
var close_btn: Button
var log_card: Control        # the match log, over everything
var log_list: VBoxContainer
var copy_btn: Button
var log_close_btn: Button


## A name, or words holding one, drawn in Cinzel Bold no wider than max_px (Ben, 2026-11-29): from pts its size steps
## down 1 point at a time until it fits, never under 13, so a name never widens the page or moves anything else.
## c is a Label (its font and size are set) or a Button. Returns true if it fits.
## on_scale: step down only through TYPE_SCALE's sizes (0.38.0c: fault 11's clear room stepped the Hubris card's Roll
## from 16 to 14, a sixth size on that screen; docs/layout-v2.md "Type": at most five sizes, from 13, 16, 20, 24, 40, 56).
const TYPE_SCALE := [56.0, 40.0, 24.0, 20.0, 16.0, 13.0]


var glance_from: Array = []   # 0.38.0c: [seat, face] Glance copied on this roll, or [] (roll_line)


## A tap on the card turns to the next one; a swipe left or right turns to the next or the last.
var rules_press := Vector2.INF


const NOTES_LEAD_MAX := 28   # an item's lead phrase (the words before its first ": ") is at most this long, else it has none


const LEAVE := "The current match ends here. You can read its log under LAST\u00a0MATCH on the main menu until the first roll of the next match."   # 0.38.0d (D14)


const SUPERIORITY_ROW := "Superiority"   # F3: the loss's row label (the tests read it)



var pass_name: Label   # the pass-the-phone page's name


var last_land := -INF   # _pop_dice: the last landing given a sound in this roll (seconds from its start)
var land_tweens: Array = []   # Stage 12b: the table's dice landing now (a tap skips them with the reveal)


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


## The pops of seat i's new roll on the table: one for each die on the tray that scores, in row order, with its time
## from the landing. Stage 12c (Ben's decision 3): a Whisper swap that saved a falling roll paid its cost with the roll
## (the turn's last step, _turn_step): the pops count the dice, then the cost is its own last step, a beat after the last
## pop (pop_cost: the number drops by it in red, with a tick), then the punch. [] when the dice's points still do not add
## up to the number shown with that (then the number counts as before, _count_score).
var pop_cost := {}   # Stage 12c: {"n": the cost, "at": its time from the landing} for the reveal being planned; {} for none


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


## 0.38.0d part 6 (Ben, 2026-12-15: "its also not centered"): every pop starts centered on its source by the box of its
## whole number's ink, sign included (not by its Label's box, whose line holds the font's ascent and descent: the ink
## sat 1.6 pt above the box's middle). The ink of label l's glyphs (one line; their outlines, without the pop's outline
## or shadow) in l's own pixels before its scale, where l lays its line out: Label.get_character_bounds of its first
## character gives the line's left and top, and the baseline is that top plus the line's ascent (checked on 4.7.2:
## scratch/build038d/s7/bounds_probe.gd, the bounds' height is the line's). From the outlines, so a new font, size or
## alignment needs nothing; the outlines are cached by font, size and text.
var ink_cache := {}


## Item 1's extension (chat's Q2 answer): while THIS TURN counts instead of popping (the roll's even count, _count_score;
## a change that counts, _count_change), TOTAL and the turn player's plate count with it. {gen, shown} while one counts.
var count_run := {}


## The kit (ui/kit.gd): the gold frame with fleur ends, gold words and the shine. The one control to press now, on
## every page (Ben, 2026-12-06: every primary button gets its fleur ends). h: the button's height, viewport units.
var shine_still := -1.0   # where the shine's band stands while held: -1 for none; the contrast check sets 0.5, its brightest over the words


var tight_fonts := {}   # [font, size, trims] -> the font with the empty line height above and below trimmed


## A die's tag (Stage 7c; Ben, 2026-12-06): the kit's wood in a thin rim of the tag's color (bone for Feast's, orange
## for a borrowed die's), its words in bone. Not a button. TAG_PAD_Y: points between the words and the rim, above and
## below (Stage 7e, audit 3.3: the letters sat on the rim).
const TAG_PAD_Y := 2.0


const DIE_TAG_UNDER := 30.0  # points under a die a tag needs (GONE +n, a lender's), with a little air: on a short and wide screen the dice sit this far over the hint (_frames; tests/duo_test.gd)
const FEAST_TAG_GAP := 7.0   # ... and the tag of the die Feast takes, clear of the bone frame 4 points outside the die
const LOAN_TAG_GAP := 3.0   # points between a borrowed die and its loan tag under it


## A slim piece's drawn rim in its texture's pixels: rim_tint.png's opaque band (0.38.0e, measured on drawn pixels; see
## TAG_RIM_PT). tests/screen_standards_test.gd's RIM_TEX_PX is its copy.
const RIM_TEX_PX := 36.0



const TABLE_MAX := 360.0     # the table is at most this tall; spare height sits between it and the controls
const CONTROLS_MAX := 430.0  # the controls column is at most this wide (portrait), centred
const ROOMY_MIN := 229.5     # a table this tall or taller uses the roomy layout (name line, score row, line, band, dice)
const SCORE_ROOMY := 40.0    # the score on a roomy table: 56 until the words around it grew (Ben's card "Yes, fix the crown (Recommended)", 2027-01-01)
const SCORE_TIGHT := 40.0    # the score on a tight table (beside its line in a 120-wide box)
## #116 (Ben's card "Build it (Recommended)", 2026-12-25, after the trial pictures): on a roomy table the dice are sized for
## how many the turn is rolled with (_room_die), at most this share of the table's width (72 on the iPhone),
## and stand this far from the felt's foot: a borrowed die's tag needs it, 2 clear of the rim (22 in the trial, where the tag cut into the rim;
## so three or four dice are 65 on the iPhone, not the trial's 72).
const DIE_PART := 0.2
const DICE_FOOT_PT := 30.0
const DIE_MAX := 72.0        # the table's dice are never bigger than this (layout B's cap; on an iPad they would reach 109)
## The seat row under the windows (Stage 11g; Ben's card after 11f, "A (Rec.)": "rival dice in one row, no reserved second
## row; the table takes the 27 pt. The strip, the art and Spark's 44 pt tap stay"): plate 22, one row of rival dice
## (RIVAL_D), the strip 44, 4 between them. Until 11g the dice held two rows (51), 129 in all.
const RIVAL_D := 24.0        # a rival die, and the one row they sit in
const RIVAL_GAP := 3.0       # between two rival dice
## Stage 12g (Ben's card after 12e, "Rival trays, raise limit (Rec.)"): a rival's plate and dice sit in one framed panel,
## SEAT_PANEL tall, from SEAT_PANEL_TOP under the window: the plate SEAT_PAD in, PANEL_GAP, the tray, SEAT_PAD and 1 to the
## panel's foot; the strip is STRIP_GAP under it. The panels cost the table SEAT_MORE (6) of height. The active seat's
## panel is the plate alone (its dice are on the felt).
const SEAT_PANEL_TOP := 2.0
const SEAT_PAD := 4.0
const PANEL_GAP := 2.0
## The match page's larger words (Ben's card "Yes, fix the crown (Recommended)", 2027-01-01): a plate's name and score, a token's two lines, the round's
## sign, and the message; HINT_PT_NARROW in a column too narrow for two lines at HINT_PT (the folded Duo held sideways).
const PLATE_PT := 16
const TOKEN_PT := 15
const TOP_PT := 15
const HINT_PT := 20
const HINT_PT_NARROW := 17
const HINT_PT_LEAST := 16     # words that need a third line step down to these two until they take two (_hint_size)
const HINT_NARROW_W := 320.0
const PLATE_H := 25.0         # a plate, as tall as its words need
const SEAT_PANEL := SEAT_PAD + PLATE_H + PANEL_GAP + RIVAL_D + SEAT_PAD + 1.0   # 57
const SEAT_PANEL_IN := 3.0    # the plate and the tray from the panel's sides (the thin rim is 2.5)
const STRIP_GAP := 5.0
const SEAT_UNDER := SEAT_PANEL_TOP + SEAT_PANEL + STRIP_GAP + 44.0   # 108: 102 until Stage 12g
const SEAT_MORE := SEAT_UNDER - (4.0 + PLATE_H + 4.0 + RIVAL_D + 4.0 + 44.0)   # 6: what the panels take from the table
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

## Behind the board and the pages: a pool of light on the wall, centered on the felt table (Stage 6b, Ben, 2026-12-05,
## "Candlelight only") or on the page's subject. The only motion is a very slow, small swell in the pool's strength
## (_BoardLight), held while still, headless or with Reduce Motion on. Its colors and the curtains: the plum look, below.
const BOARD_POOL_COL := Color(1.0, 0.62, 0.30)   # the candlelight's color, on what it lights over the table (dice, embers)
const BOARD_POOL_REACH := Vector2(0.62 / 1.1, 0.62)   # the pool's ellipse: the whole screen times this (#125, as the approved picture; the table's size until then)
const BOARD_POOL_SWELL := 0.08     # the swell: the pool's strength goes 8% up and down at most
## The plum look (#125; Ben, 2026-12-26: "Black stone for normal, plum for final round"; tools/plum_look.py makes the
## pictures and prints the colors): a plum wall lit in its middle, a red curtain along all four edges, and a plum
## board with a pair of roses in each lower corner.
const WALL_COL := Color(0.2902, 0.1176, 0.1804)    # the wall at the pool's middle ...
const WALL_EDGE := Color(0.1725, 0.0706, 0.1216)   # ... and past its reach
const CURTAIN_PICS := ["res://assets/art/look/curtain_left.png", "res://assets/art/look/curtain_right.png"]
const CURTAIN_PT := Vector2(46.0 / 3.0, 852.0)     # a curtain's strip on the screen; longer on a taller screen, cut at the foot of a shorter one
const FELT_COL := Color(0.2255, 0.1054, 0.1666)
const ROSE_PICS := ["res://assets/art/look/roses_left.png", "res://assets/art/look/roses_right.png"]
## A pair of roses' width, a share of the board's: the approved pictures' two, on the iPhone's board (its sides 1.245 to
## 1) and on the folded Duo's (2.326 to 1), and between them by the board's shape.
const ROSE_SHARE := [[1.245, 0.1931], [2.326, 0.2495]]
const ROSE_TALL := 0.456           # ... and no taller than this share of the board, as on the folded Duo (a wider board still: a strip of a window)
const FRAME_GOLD := Color(1.75, 1.12, 0.46)        # the gold the board's pewter frame is lit with
## The final round, Danse Macabre: the same room dead (Ben, 2026-12-26: "an ashen version that's more "dead" for the final
## round"; tools/ashen_look.py makes the pictures and prints the colors; ui/table/final_look.gd says when it shows).
const FINAL_NAME := "DANSE MACABRE"   # in the large titles, the top bar and the match log; sentences keep "the final round" (Ben's card "Titles only (Recommended)", 2026-12-28)
const ASH_WALL := Color(0.2353, 0.2157, 0.2314)
const ASH_WALL_EDGE := Color(0.1294, 0.1176, 0.1294)
const ASH_FELT := Color(0.1806, 0.1694, 0.1912)
const ASH_FRAME := Color(0.92, 0.88, 0.86)
const ASH_CURTAIN_PICS := ["res://assets/art/look/ash_curtain_left.png", "res://assets/art/look/ash_curtain_right.png"]
const ASH_ROSE_PICS := ["res://assets/art/look/ash_roses_left.png", "res://assets/art/look/ash_roses_right.png"]
const LEADER_LIGHT := Color(0.79, 0.83, 0.92)      # the soft light behind the leader's window
@export var LOOK_FADE_S := 0.5     # one look giving way to the other (Ben's card "Plain fade (Recommended)", 2026-12-28: "about half a second")
var look_on := false               # the look on the screen: is it the final round's ...
var look_lead: Array = []          # ... and the seats drawn as leading (two or more on a tie)
var look_pts: Array = []           # ... every seat's points when it was last what the match asks for (ui/table/overtake.gd)
var look_hits := {}                # ... and what other players' abilities have taken or given since: seat -> points
var look_page := []                # ... and the page it was last chosen for (ui/table/final_look.gd)
var look_lights: Control           # the leaders' light, under the windows
var look_roses: Control            # ... and their roses, over the board and the top bar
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
const BAR_LABEL_H := 18.0
const BAR_VALUE_H := 44.0         # the values' row under it (the number at 40 in it)
const BAR_FOOT := 6.0             # under the values' row
const BAR_H := BAR_LABEL_TOP + BAR_LABEL_H + BAR_VALUE_H + BAR_FOOT   # 90
const BAR_LABEL_PT := 15.0        # the labels, Cinzel Bold in label ink
const BAR_SIDE_PT := 20.0         # POT's and TOTAL's values, Cinzel Bold
const BAR_ARROW_AT := 12.0        # the › this far from the total's ink, to its middle
const BAR_ARROW_GAP := 4.0        # the › at least this far from the total's ink and from the section's right edge
const HINT_PAD := 16.0           # the hint's words this far in from its strip's sides (Ben, 2026-12-26, #118: "New text is really tight against the edges of the badges"; 10 before)
const SIN_PAD := Vector2(16.0, 12.0)   # the Sin card's words from their panel's sides, and its top and foot (the same words of Ben's; 12, 10 before)
## 0.38.0c (audit row 18): the hint's strip is as tall as two lines of its words need with room above and below them
## (it was 44, and a two-line hint's letters ran to its rims: c36, c70, c72, c82). The same height for one line, so the
## page does not move when the hint takes a second line; the table gives the 8.
const HINT_NEED := 52.0       # the message bar in the sum of the least page, but on the match's own (turn_board.gd, _frames)
const HINT_H := 62.0
# #80, the game held sideways (docs/layout-v2.md): chosen from the room there is, never from a device's name; but one
# (#106): the table in the middle with the players around it is for a phone (the unfolded Duo), and an iPad with as much
# room keeps its own layout, because Ben asked for it on the Duo and for no other screen (device_word tells the two apart)
const NARROW_W := 390.0        # an upright window narrower than this is drawn smaller; the narrowest phone laid out for is 393
const SIDE_LEAST := 640.0      # the narrowest sideways layout (the controls' 300, the gaps and a 300 table)
const SIDE_SHORT := 560.0        # a sideways safe area lower than this takes its pages in two halves: New match, the tallest one-column page, needs about this much
const EDGE_TOP := 10.0          # #81: the least kept clear at the screen's top, points: with the layout's own 6, about the side margins' 16 (Ben, 2026-12-23: "We shouldn't have UI up against it")
const EDGE_FOOT := 8.0          # ... and at its foot, with the layout's own 8
const SIDE_MID := 32.0           # the room in the center between two equal halves (Ben's card "As pictured (Recommended)", 2026-12-23)
const SIDE_HALF := 328.0         # a half's least width at 1:1 (more where the page is drawn smaller, its words held readable): four players' columns, each 75.9 wide, and their gaps
const SIDE_CTL := 300.0          # the right column's least where equal halves do not fit (the folded Duo): the table keeps SIDE_HALF, the center the rest up to SIDE_MID
const AROUND_MID := 430.0       # #106, the table in the middle: its width and its controls' (Ben's card "Looks right (Recommended)", 2026-12-24)
const AROUND_GAP := 24.0        # ... from it to the players at its sides
const AROUND_SEAT := 150.0      # ... and a player's panel's least width
const SIDE_PAGE_W := 860.0       # a two-half page's most width
const SIDE_GAP := 24.0           # between its halves where equal ones do not fit; else SIDE_MID
const SIDE_LEFT := 0.42          # the left half's share there; else a half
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
const SCORE_INK := {56: [7.2, 41.1], 40: [5.9, 29.3]}   # the score, used only if the font gives no outlines (_number_ink; #125: its figures for the rounded letters) (centered in its row, 4 taller than its size): [its digits' top from the row's top, their height]
## The cleaner board (Stage 11d2; Ben's cards after the 11c renders, build/main_screen/handoff_stage_11c.md section 8):
## under the big number the player's new total on a small pewter pill, "830 ›" (Garamond 20, bone; "Small pewter pill
## (Rec.)"): pewter means tappable, and a tap on the number or the pill opens the ledger card. Before the roll the
## points alone ("Points alone (Rec.)"); in Purgatory "740, no score this turn" in red in the pill's row, no pill.
const TOTAL_ROW := 30.0           # the pill's height (its tap area is the number and the pill together, 44 or more)
const TOTAL_PT := 20.0            # the total's size on the pill, and the Purgatory line's
const TOTAL_PAD := 12.0           # the pill's words from its ends
const TOTAL_TAP := " ›"      # the tappable look after the total: a single right angle quote ("830 ›")
const BLOCK_POT_GAP := 16.0       # the number's and the total's boxes stop this far short of the pot
const TOLL_CLEAR := 8.0           # the price's two buttons: this far under the score bar (half that on a tight table), and their words this far in from their sides
const TOLL_LOW := 60.0            # a table whose room over the dice is lower than this is a tight one here
const TOLL_TIGHT := 100.0         # ... lower than this they are the small ones, the die beside its words
const TOLL_ART := 0.42            # ... the die and the −50 drawn on them, this share of their height,
const TOLL_ART_MAX := 64.0        # ... at most this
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


var _light_shader: Shader


var _felt_sh: Shader
var press_key := ""          # a token held down (long press)
var long_done := false       # ... and its long press has shown the detail: the release does nothing


var turn_start_due := false   # "I'm Player n" was tapped: the next turn page plays the turn start
var resume_as_was := -1       # Stage 12j: the turn (turn_count) Continue opened on, already rolled: shown as it was
var view_as_was := false      # ... the next redraw is that turn's page: no fade in (_transitions)


const PLAQUE_H := 36.0     # Stage 12g: the round's plaque (30 until it opened the menu)
const PLAQUE_PAD := 12.0
const SIGN_LINES := 34.0   # the sign's right end, which holds its three menu lines
var round_plaque: Control   # Stage 12g: the plaque behind the round line (hidden with it in the final round)


## A seat (v2): a column of fixed frames, the arched window, the plate, the rival dice, the strip. Nothing on the art.
var active_seat := -1   # 0.38.0d (D27): the seat whose panel wears the turn rim now (its plate has no rim of its own)


## The one line RIBBON_GAP under the active seat's plate: the Sin's name while a computer or a rival plays. A person's
## "Your turn" stood there until 2027-01-01 (Ben's card "Yes, fix the crown (Recommended)"). Page points.
const RIBBON_H := 26.0
const RIBBON_GAP := 4.0


## Stage 13e session 2: every "chosen" button wears it (_pb_button: the people count, the Settings sheet's Reduce motion
## On, Test notes' Performance readout On), so chosen looks alike everywhere.
## Stage 13e (Ben's card after 13d2, "Make it clearer (Recommended)"): the chosen people count is lit as the active
## seat's plate is: its face lit (the "chosen" kind, Kit.LIT) and a glow round it, here in bone (a count has no seat
## color), drawn behind the button (show_behind_parent) so the words and the rim stay on top. Its reach is held under
## half the counts' gap (SETUP_COUNT_GAP 12), so it never reaches the next count's rim.
const CHOSEN_GLOW_REACH := 5.0
const CHOSEN_GLOW_ALPHA := 0.5


## 0.38.0c (audit row 22: "+3" after two dice read as 3 points): the tag that ends a crowded seat row says how many dice
## the seat holds ("5 dice"), Garamond 16 in bone on wood in a thin muted rim (a seat tag, as the status strip's), as
## tall as a die; it replaces Stage 11g's "+N" (Ben's card after 11f, "2 dice + '+N' (Rec.)"): the row shows the dice
## that fit beside it (rival_places), the seat's card shows them all. meta "more": the seat's whole count.
const MORE_PAD := TAG_RIM_PT + TAG_ROOM_PT + 0.2   # points: the words to the tag's edge, each side (0.38.0e item 7: the rim and 4 pt clear)


## 0.38.0e item 7 (Ben's card "4 pt room + plain tag (Recommended)"): the plain status tag (wood
## in a rim of its words' color, bone here), MORE_H tall so the words' ink keeps 4 pt from the rim; it stands in a
## place as tall as a die (the row keeps its height) and reaches (MORE_H - RIVAL_D) / 2 over and under it.
const MORE_H := 27.0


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


var page_gen := 0         # counts turn-screen builds: a reveal timer from an older build does nothing
@export var TOLL_IN_S := 0.3   # the price of a trip to Purgatory in Danse Macabre: its two buttons come in over this, once the Master has gone
const TOLL_ROW := "Purgatory"   # the price paid in points, in turn_steps
@export var TOLL_LOOK_S := 0.8 # a Spark of Rage rerolled a die of the player who owes: the row is in view this long after it lands, then the buttons come back over it
var toll_row: Control     # those buttons, on the table (_toll_choice), or null
var toll_out: Control     # the same buttons once one is paid, as they leave (_toll_leave), or null
var reveal_clock: Tween   # runs from a new roll until its last die lands (_after): the rest of the wait, if built again
var reveal_total := 0.0   # that wait
var reveal_turn := -1     # the turn (s.turn_count) that roll belongs to
var holding := false      # a new roll is still landing: plates, crown and FINAL ROUND show what they did before it
var roll_purg := false    # the turn player was in Purgatory before their roll
var locked: Array = []    # the buttons switched off until the roll has landed
var reveal_block: Control # lies over the table and the controls until then
var final_shown := ""     # the FINAL ROUND banner's words as last shown ("" for none)
var feast_index := -1    # the die Feast gave up, or a fall was paid with (its place in the row), for its burn and the gap that closes after it
var reveal_at := 0.0      # seconds until the last die of a new roll has landed
var score_label: Label    # the table's big number
var last_move_to := Rect2()  # where the last die to move was sent (the tests read it)
var later: Array = []     # the counts and pops to start once the turn screen is in the tree
var plate_long := false   # this row's plates say PLAYER n (every one fits), else Pn: one form for the whole row


## Plate (v2): the name and the score, 13. The leader's: the kit's wood in a rim of the leader's silver, a small crown and
## silver words; in Purgatory, the kit's red wood.
const PLATE_RIM := 6.0   # the leader's plate: its words start this far in, points (on the wood, inside the rim)


const CPU_ASKED := 0.8   # a CPU's choice card (#117, as in the clip Ben approved): both answers while it chooses
const CPU_NOT := 0.4     # ... and the one it did not choose
const PLATE_GAP := 8.0   # Stage 11d2: a plate's name and score, centered under the window, this far apart (points)
## A plate's spacing in points, [name to score, crown to name, words' inset from the rim]: the widest (a plain plate's
## inset is at most 5) and the tightest. The tightest leaves 2 pt between the leader's 2 pt rim and its words (0.38.0b).
const PLATE_WIDE := [PLATE_GAP, PLATE_RIM]
const PLATE_TIGHT := [4.0, 4.0]
## Only for a plate whose name is still cut at PLATE_TIGHT (#117, Ben's card "Close the gaps (Recommended)"): the folded
## Duo held sideways showed "P" for "P2" beside a leader's four-figure score. Every other plate keeps the gaps above.
## Guard: tests/plate_name_test.gd, every screen, scores to 1995.
const PLATE_LAST := [3.0, 3.5]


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
const SPARK_SAME := "No change"   # #113 (Ben's card): the tag when a Spark lands the die on the same number


var score_bar: Control   # Stage 12g: the score bar (the tests read it)
var total_arrow: Label   # Stage 12g: the › beside the total, or null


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


## The players' painted dice faces (Stage 8; Ben's card "Painted ivory, SpriteCook"): cut from SpriteCook sheet
## 2bb095a0 by tools/player_dice_cut.py, each face brought to the six's mean light (Ben, "Use, light evened (Rec.)"),
## the thin dark rim kept ("Keep it (Rec.)"). 256 px with mipmaps, drawn from 24 pt (the rival rows) to 72 pt.
const PLAYER_DICE := [preload("res://assets/art/runtime/dice/player/1.png"), preload("res://assets/art/runtime/dice/player/2.png"),
	preload("res://assets/art/runtime/dice/player/3.png"), preload("res://assets/art/runtime/dice/player/4.png"),
	preload("res://assets/art/runtime/dice/player/5.png"), preload("res://assets/art/runtime/dice/player/6.png")]
## Stage 8h: a lent die while it burns away and forms (_move): the painted 1 with its pip painted over (tools/blank_die.py).
const BLANK_DIE := preload("res://assets/art/runtime/dice/player/blank.png")


## What gets a player out of Purgatory, the hint's second sentence (purg_line; _hint_two_lines breaks before it).
const PURG_SHORT := "You’re in Purgatory. Roll a 1,\u00a02,\u00a0or\u00a03 to get out."   # after Glance's or Hubris's sentence, so the hint keeps to two lines (Ben's card "Use both (Recommended)", 2026-12-26, #118)
const PURG_FELL := "You’re in Purgatory. Roll a 1,\u00a02,\u00a0or\u00a03 next turn to get out."   # the fall, in the message bar
const PURG_NEXT := " Next turn, roll at least one 1,\u00a02,\u00a0or\u00a03 to get out."   # "1, 2 or 3" kept on one line (D4)
const PASSIVE_OFF := "Off in Purgatory"   # an always-on token's words while its player is in Purgatory (on two lines: one is wider than a token)
## 0.38.0c (audit row 15; this replaces Ben's card after 11h, "'Purgatory' (Rec.)"): an off token in Purgatory keeps its
## price line, dimmed as any off token; Purgatory is not a price. The hint says Purgatory (purg_line) and a tap on the
## token says why ("No abilities in Purgatory"). PURG_SUB stays as the word the tests check is not on a token.
const PURG_SUB := "Purgatory"


## 0.38.0b fault 11: the pixels a gold frame's words may take: the wood between its fleur ends less FRAME_CLEAR points
## each side ("Roll with Hubris" filled the wood and sat about 5 pt from the rim on every phone); a longer label steps
## down a size sooner. w_px, h_px: the frame's size in pixels. Used by the bottom button and the Hubris card's Roll.
const FRAME_CLEAR := 8.0
const CARD_CLEAR_MIN := 5.0   # fix round R2: a band card's gold label at its least size, beside Cancel (Ben's 5 pt)


## The card on the table, in its band (never over the pot, the score, the line or the dice): Strike's or Deal's two
## choices, written for the player who chooses, or Jealous Grasp's copies; in the chooser's seat colour, as wide as
## what is on it. card_hint: the hint while it is up (what happened, not the choice again). null when neither is up.
var card_hint := ""


const BAND_CARD_IN := 6.0    # Stage 12f: a band card's sides this far in from the felt's inner edge
const BAND_LABEL_H := 16.0   # its label line (Cinzel Bold 13)
const BAND_GAP_MORE := 5.0   # #108 (Ben's card "About 12 points (Recommended)"): what brings its letters to about 12 from the tiles
const BAND_GAP := 4.0 + BAND_GAP_MORE   # between the label line and the tiles (tests/text_room_test.gd measures it)
const BAND_GAP_WIDE := BAND_GAP + 12.0   # #109 (Ben's card "24 sideways only (Recommended)"): its letters 24 from the tiles, sideways where the table has the height
var band_gap := BAND_GAP      # this screen's, set by _frames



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


var side_panel: Control         # #80: sideways, the turn player's abilities beside the table (null for none; cards.gd _side_abilities)
var felt_card: Control          # the card on the felt now: the target card or the Hubris card (null for none)
var felt_seen := ""             # the moment the felt card shown last was for ("" for none): the same moment does not move again
var felt_words: Array = []      # its title, sentence and lines (the tests read them)
var felt_marks: Control         # the Hubris card's ten marks
var felt_rich: Array = []       # the Hubris card's three sentences with emphasis (RichTextLabel; the tests read their BBCode)
var target_rows: Array = []     # the target card's rows: {seat, words, node}
var felt_target := false        # the target card is up: the strips show each seat's status (the card holds what firing does)


const PB_LINE := 22.0   # a sentence's line on a page, points (Garamond 16), as the pages' own sums take it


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


const PASS_RULE_W := 120.0     # Stage 12j: the gold rule under PASS THE PHONE TO (the 12e mockup's)
const PASS_EDGE := 4.0         # the portrait's gold edge stands this far outside it
const PASS_ART_MAX_H := 300.0  # the portrait's tallest


const PAGE_LINES := 8.0   # #117 (Ben's card "Pages outside the match (Recommended)"): between a match log entry's lines, about 12 from letters to letters (2 before)
const PAGE_TITLE := 12.0   # ... an ability's name to its words on a Sin card and the pick page's rules sheet (6 before)
const PAGE_TITLE_SHORT := 8.0   # ... and on the Duo's Sin cards, folded or sideways (_sin_sheet, #118)
const PASS_HEAD := 4.0   # ... and the gap under SINCE YOUR LAST TURN: 6 more in all, with the 2 the column puts around it
const PASS_ROW := 26.0   # a "since your last turn" row on the pass page, points (Garamond 16 since Stage 12j)


const PASS_NEWS_W := 320.0   # the since-your-last-turn panel's widest, points


const WIN_HEAD_PT := 36.0   # THE MATCH's label row on the win screen, points: its headings take two rows
var win_seen := ""          # the match end (winner and turn) whose window has lit up already
var win_burst: Array = []   # the ember burst's effects on the win page (tests read them)
const DRAW_ROW_GAP_PT := 8.0   # a three-way Draw: the gap over the row of windows under the Master (twice it between them), points
const WIN_ROW_PT := 32.0    # a player's row there
const WIN_EDGE_PT := 2.0    # the winner's window's lit edge
## 0.38.0c (audit row 20, "scores sit straight after each name, so they don't line up in a column"): the score is a column
## of its own, SCORE, right-aligned as the others
const WIN_COLS := ["SCORE", "BEST\nROLL", "POINTS\nTAKEN", "TIMES IN\nPURGATORY"]   # they say it themselves (Ben's card "Approve the list (Recommended)", 2027-01-01)
const WIN_NAME_GAP := 2.0   # from a name to the numbers, points (6 until PURGATORY's column, 2026-12-29: long names keep the room they had)

## #117 (Ben's card "Build it (Recommended)", 2026-12-25): where the win page's sums leave the winner's window shorter than
## this (points: the folded Duo, the unfolded Duo sideways), it takes the height the page leaves empty (_win_grow), up to
## WIN_ART_MOST; so do small and square iPad windows. The other screens' windows are 182 or taller already.
const WIN_ART_SMALL := 160.0
const WIN_ART_MOST := 300.0
var win_window: Control   # the winner's lit window (the tests read it)
var win_master: Control   # the Master on the Draw screen (the tests read it)


## The Draw screen's top (the design draw.png): the Master, head and shoulders as on the felt in Purgatory (_MasterRise),
## standing in the middle of a band art_h high, and the tied players' windows at its two sides on the band's foot (half
## of them, rounded up, on the left; more than one a side stack upward). He rises, laughs once and stays up, his eye
## sockets left lit; still or headless he is simply up, eyes lit.
const DRAW_GLOW_PT := 3.0         # a tied window's glow past its frame (_Arch: 1.3 of its 2 pt edge)
const DRAW_SCROLL_GAP_PT := 6.0   # the violin scroll's end to the right-hand tied window (the windows' own stacking gap)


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
const START_LINE := "Deal the Sins at random, or let each person pick. CPUs\u00A0are\u00A0always\u00A0dealt\u00A0theirs."   # Stage 13d2; its last sentence stays on one line (#83)


const SETUP_LINE := "Choose how many people play. CPUs take the other seats."   # Stage 13d2
const RULES_HEAD := {0: "GOAL AND SCORING", 1: "DICE AND ABILITIES", 2: "PURGATORY", 3: FINAL_NAME}   # the card with a title of its own over its lines (Ben's card "Short lines (Recommended)", 2026-12-29)
const RULES_LOW := 720.0    # a page lower than this, and wider than tall, has its rule side by side (_fill_rules)
const RULES_WIDE := 680.0   # ... and is at most this wide
const RULES_SIDE := 200.0   # the title, the dice and Practice match beside the words
const RULES_DICE := {0: [4, 5, 6], 2: [1, 2, 3]}   # the rules about dice, and the dice drawn beside them


## Setup: a name field for each seat, two to a row, empty by default ("Player n" shows in it, greyed), up to NAME_MAX
## characters, Cinzel Bold. A name is kept as it is typed; nothing is redrawn, so the keyboard stays up.
const NAME_H := 44.0
const NAME_GAP := 12.0   # Stage 11d2 (setup option B): one field a row, 12 apart (8 apart, two a row, until then)


## One name field a row (setup option B); two a row, 8 apart as before Stage 11d2, only where one a row does not fit the
## page (the SE at 4 players with Last match on it: a question for Ben in build/main_screen/handoff_stage_11d2.md).
var names_cols := 1


var name_fields := {}   # seat -> its name field on setup


var rules_card: Control
var rules_words: Label
var rules_count: Label


## The Sin pick (picker v2, Ben approved the mockup 2026-12-03): one Sin at a time, large, on the plum wall
## with its curtains (#126, Ben's card, 2026-12-27; a second candlelit room before); a swipe or the arrows move between the seven, the dots say where. On
## screen: whose pick, Back, the Sin's name, each power's name and one short line (pick_short, its numbers from the
## config), Rules, and Take on the painted frame. A taken Sin is dimmed with TAKEN BY Pn on it and Take is off. A tap on
## the window or Rules opens the full rules (sin_card_words) on the painted panel. Every Sin's window is a living
## portrait (ui/sin_live.gd, 0.33.0); only the one in view moves, the others show their idle frame 0.
const PICK_TITLE_CLEAR := 12.0   # whose pick it is, clear of the curtain by this many points
const PICK_SLIDE_S := 0.30  # a swipe or an arrow: the slide to the next Sin
const PICK_SWIPE := 0.15    # a drag past this share of a page goes on to the next Sin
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


var sin_words := ""   # the Sin card's words as shown, joined (the tests read it)
var seat_fit := {}         # Stage 12j: the seat card's numbers, points: {"need", "room", "scrolls"}
var over_match := false   # the Sin card being filled lies over the match, whose sign it covers (cards.gd, _cards)
var sin_sheet_fit := {}   # Stage 12j: the last Sin sheet's numbers, points: {"need", "room", "scrolls", "art_w", "art_h", "k" (pixels to a point)}


const SEAT_CARD_ART := 100.0   # Stage 12j: the seat card's portrait, points wide (the 12e mockup's)
const SIN_ART_K := 0.62     # Stage 12j: the Sin sheet's portrait, its width as a share of the column (the 12e mockup's)
const SIN_ART_ROOM := 0.52  # ... and at most this share of the height between the title and Close: on a short, wide screen (the folded Duo) the column's width alone made it so tall that the abilities ran off the foot
const SIN_SHEET_CLOSE := 52.0   # ... its Close, the gold frame



const SPARK_EMBER := Color(1.0, 0.56, 0.22)   # Spark on another's turn: the ring on the die it names, the glow on its button and Wrath's window


const SEAT_BTN_GAP := 12.0   # Stage 12j: the least gap between the seat card's last panel and Sin card / Close


const LEDGER_DIE_PT := 22.0   # Stage 12j: the ledger's Roll row dice (the 12e mockup's)


const LEDGER_LOG_H := 44.0        # Stage 12i: the ledger card's Match log button
const LEDGER_TOP_PT := 6.0        # the ledger card's top at its tallest: the page's own top margin under the safe area (_frames' y0)
var ledger_fade: ShaderMaterial   # the ledger card's fade on its scrolling rows (null when they do not scroll)
var ledger_bar: Panel             # the thin bar beside them, shown while they are dragged


const TARGET_BADGE_GAP := 8.0   # Stage 12h: between the target card's name and its cost badge, points
const TARGET_UNDER_INK := 4.0   # 0.38.0e step 8 (Ben's card "4 pt between ink (Rec.)"): the name's ink to the cost's under it, points


const HUBRIS_PAD_Y := 18.0    # Stage 12f: the Hubris card's padding top and bottom, points (the kit's panel has 30)
const PICK_PAD_LOW := 12.0     # ... and the player card's least, where its rows need more than the 18 leave
## #109: between its lines, from letters to letters, points (Ben: "24 looks the best in terms of text spacing"); less where
## the card's place is too low for it, in whole points (_hubris_gap: less on the folded Duo sideways, 12 on it upright, Ben's
## card "12 points (Recommended)", 2026-12-25).
const HUBRIS_ROOM := 24.0
const HUBRIS_ROOM_AROUND := 21.0   # the unfolded Duo sideways ("21 points here": about the same room at the frame)
const HUBRIS_OVER := 0.5   # points its lines may miss a whole gap by, shared between the gaps (0.3 on the folded Duo upright)
const TEXT_ROOM := 12.0       # #108 (Ben's cards "Every screen (Recommended)", "About 12 points (Recommended)"): from a text's letters to what is over or under it
const TEXT_ROOM_WIDE := 24.0   # #109 (Ben's card "24 where it fits (Recommended)"): the awakening's name (_awaken_room)
const HUBRIS_METER := 16.0    # the ten marks' height
const HUBRIS_BTN_IN := 30.0   # its buttons this far in from the panel's sides, clear of the corner ornaments
const HUBRIS_FLEUR_CLEAR := 6.0   # Stage 12h: Roll with Hubris's right fleur at least this far from the corner ornament's metal
const CARD_CANCEL_W := 84.0   # Cancel on a card (a PICK's width)


const LOG_CARD_GAP := 6.0   # Stage 12j: between two of the log's move cards
var log_scroll: ScrollContainer   # Stage 12j: the log's moves (the tests scroll it)
var log_cue := {}                 # its scroll cue: {fade, bar}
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


## 0.38.0c fault 15: the sheet stands this far over the safe bottom (Stage 12i took it to the screen's foot, and its rim
## then lay in the home bar's area; Ben's card after the 0.38.0 recheck)
const SETTINGS_FOOT := 8.0


const NOTES_PAD := 12.0       # Stage 12j: inside a Test notes section's frame, each side
const NOTES_PERF_H := 44.0    # Stage 12j: the Performance readout switch
var notes_cue := {}           # Test notes' scroll cue: {fade, bar}


var hit_by := -1                # Stage 13c: who made the hits now due (_show_result), for their length (_hit_start)
var slid := false              # this redraw's match page stands elsewhere and glides there (even_page.gd, _slide): no old page fades over it
var spark_beat := false         # Stage 13c: the Spark beat is on (ui/cpu_play.gd sets it): Go on in the bottom button's place


var moment_full := false        # Stage 13b: the moment being started runs at full length on a CPU's turn too (a hit on a person: _hit_start)
var moment_tweens: Array = []   # Stage 10e: the tweens of the moments and the Master now playing (moment_busy)
var skip_tweens: Array = []     # Stage 12c: every tween a tap skips (skip_moments): the moments', the Master's, Purgatory's
var skipping := false           # Stage 12c: skip_moments is ending them: a shake or an ember started now ends at once
var skips := 0                  # Stage 12c: taps that skipped a moment (the tests read it)
## #101 (Ben on 0.42.0: "I can mash the screen to essentially skip the whole game"; card "Skip one at a time
## (Recommended)": "make the big button ignore taps for a moment after it changes"): how long the bottom button takes no
## tap once it has become another button. A starting value: Ben judges it on the phone.
@export var BIG_HOLD_S := 0.4
const BIG_KEYS := ["go_on", "confirm", "roll", "settle", "pass"]   # what can stand in the bottom button's place
var big_key := ""               # the bottom button last seen live, and its turn (_big_watch)
var big_held := false           # it came less than BIG_HOLD_S ago
var big_id := 0                 # the hold now running (an older one's timer ends nothing)


## Stage 12c (Ben's decision for 12c: a tap skips every moment, not only the roll's reveal): every moment playing jumps to
## its end state: the reveal ends (skip_reveal), then each skippable tween runs to its end at once (custom_step), the
## tweens those start included (a moment's callback may start the next: the card after the awakening, the final box after
## crossing 1000). Returns false if nothing was playing. A tween still live after SKIP_ROUNDS is logged: a moment
## that starts itself again forever would otherwise hang the tap.
const SKIP_ROUNDS := 8


const TIP_GAP := 6.0   # points between the tip strip's corner ornaments and its words, the same on both sides (Stage 11e)
const TIP_GAP_Y := 2.0   # ... and between its rim and its words' line box, above and below


const AWAKEN_GO_W := 160.0   # Stage 12f: the awakening card's Continue (the gold frame), points


## Whether the long free-attack line keeps FREE_LINE_CLEAR from the hint strip's wood each side in a strip w_pt wide,
## its ink measured at the reference scale (WRAP_REF_K, as wrap_lines decides lines: phones of one width agree), and fits
## the line at the size it is drawn (hint_fits: a page drawn under 1:1 holds its words larger).
const FREE_LINE_CLEAR := 12.0



## Purgatory's dice edge: dim red (Ben's card "His carved dice (Rec.)": "a dim red edge"), no glow.
const PURG_EDGE := Color(0.62, 0.20, 0.20)

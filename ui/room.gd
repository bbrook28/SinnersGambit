## The room: the home screen's picture, "you sit at the Master's table" (Ben approved the layout on 2026-11-30; the
## slot sheet is build/table_blockout/slot_sheet.md). 2D layers with parallax, drawn in their own SubViewport so glow,
## grade and shake reach only the room; the menu's tap areas and the version line are drawn over it by
## ui/table_screen.gd (_fill_main), at the ui_* rects of the same table.
## - The lettering (Ben, 2026-11-30: "A, gilded") is painted pieces in room slots, one file each with its letter mask
##   beside it (<slot>_mask.png): the title behind the Master, "PLAY" on the table under its pools and the dice, and the
##   three links, which are drawn after the vignette so it does not darken them (Ben, 2026-12-01: "Lift edge darkening").
##   A piece's picture reaches LETTER_BLEED past its slot's rect and its file has that shape. LETTER_SHADER lights
##   them: each link has its own gain (LINK_GAIN), a link that is off is dimmed and has no rule and ornament, the
##   edges that face a candle take a glint that follows its flame, a held piece is brighter; every one of these by the
##   dice's headroom rule, so the gold keeps its color. The shine that crosses "PLAY" is the one light let past that rule.
## - layout_for(screen, safe zones) is the one place the picture's scale is worked out, for the drawing (fit) and for the
##   owner's tap areas alike: one even scale (k) for every size, by the screen's width, or by its safe height where that is
##   less (#66, Ben's card "Yes, build it (Recommended)"). layout() is the slot table in the design's points: 393 wide in
##   the middle, and as much more on each side as the screen has (full-screen slots, the windows' row and the candles use
##   it). The back wall's windows and the title hang from the safe top; the table, the Master, the candles, the dice and everything
##   tapped stand on the safe bottom, but never higher than TABLE_UNDER_TOP. Every room slot is built as a node of that name at that rect, with its depth and blend as meta; a
##   slot's picture is swapped by replacing its file (the path is in the table).
## - The table is the fixed plane (depth 0), where the player sits; the back wall is depth 1. One camera moves every
##   slot: the drift by its depth, the push-in on Play by 1 minus its depth (the table grows most), a shake the same at
##   every depth. Full-screen slots carry overscan for that travel.
## - The light is drawn here, over the one light that is painted: the Master's picture has candle light from below
##   painted in (Ben, 2026-12-01), and MASTER_SHADER's light sits on top of it. The windows are dim and sink to black
##   at the table; the Master is dimmed and lit warm where a candle is near; three warm pools lie on the table, the dice's the
##   strongest; a soft shadow under each die; a vignette over all. The candles' pools and the light on the Master follow
##   the flames; the dice's pool is steady.
## - One clock (clock) feeds every shader and motion function: no tweens, no shader TIME. While hold is set (Reduce Motion,
##   TableScreen.still, headless) it stays at zero, where every slot sits exactly at its rect, and the dust is stopped.
## - Press feedback (press, press_look): a tappable thing held down dips, shrinks and is brighter, at once; let go, it is
##   back at rest in PRESS_BACK_S. The room keeps this for all four tappable things: the lettering (and PLAY's gold
##   frame) is drawn here, from the same clock (the owner's version line follows on applied). While hold is set it is the brighter look
##   only, and the room asks for one new draw (a held room is drawn once).
## - A die's slot node stays at its rect and rest turn; what moves is its picture (dice_pics), about its own center.
## - Motion (Ben, 2026-11-30; the timings are build/table_blockout/paper_round.md's, "Timing of every motion"), all of it
##   a function of the clock and a start mark: the entrance (enter_at: once, at the first showing; used up even when the
##   room is held, so it never plays again and a held frame is the settled one), the idle (the shine crosses "PLAY"),
##   and the Master's conjure and throw on Play (conjure_at: he blends out of his bowing, the dice form in his palm;
##   push_at, at his release: they fly from his hand to the viewer as the camera pushes in). The Master bows (from
##   BOW_AT in the entrance, else from when the clock starts; master_frame), sways and breathes, and the flames, their
##   glows and pools and their light on him go on as before. The room only says when a sound is due (cue); the owner
##   plays it. While hold is set none of this happens.
## - Since #59 (the dice conjure plan's step 1, docs/RECEIPTS.md "#58: dice conjure plan"; Ben, 2026-12-21: "im leaning
##   towards removing the dice everywhere so the buttons have more room to breathe", card "Yes, remove them
##   (Recommended)") the main menu's table has no dice and no dice pool, at rest and in the entrance: the dice are shown
##   only in his hand and in the throw after Play. The Sin pick's room too (Ben's card "Remove the pool too"). The dice's
##   slots (DICE) are how the three stand to each other in his palm and in the air; none lies on the table any more.
## - Play (the dice plan's step 3, docs/RECEIPTS.md "#61: dice plan steps 2-3 rewritten"; Ben's card "He conjures, then
##   throws"): PLAY and the links fade, his picture blends into ui/master_throw.gd's frames, the dice form in his open palm
##   in the match's flare, and leave it on the frames' release. A conjure cut short (_sync) says so (cut).
## - The dice are still until Play is pressed (Ben, 2026-12-10, Stage 11a: "the issue is the dice are animated with it,
##   when they should only do their roll animation after play is pressed"). Since Stage 11b only the word PLAY is the
##   button (Ben's card after 0.35.1, "Separate them (Rec.)", which replaces 11a's "One button, dice still"): the word sits
##   on the kit's gold frame (Kit's frame_gold, the one control to press now; PLAY_FRAME), which is Play's tap area, and
##   the dice are decoration that no touch reaches or moves. At rest the dice do not move (only the candlelight on
##   them does); nothing rolls in, rocks or rattles, and the menu makes no dice sound before Play. Their one motion is the
##   Master's throw after Play's release, and the match opens when it ends (pushed). Held, it is not shown; its haptic
##   and sound are still asked for (the owner, _throw).
extends Control

signal pushed   # the push-in on Play has ended
signal cut      # the conjure or the throw was stopped before its end (the room held or off screen): pushed will not come
signal applied  # everything is where the clock says: the owner sets its lettering from the same values
signal cue(sound: String, db: float)   # a sound is due now: the dice thrown (Play)
signal skipped  # a touch ended the entrance

const PerfReadout = preload("res://ui/perf_readout.gd")   # Stage 10a: main-thread loads are timed for the readout
const Kit = preload("res://ui/kit.gd")   # Stage 11b: PLAY's gold frame is the kit's
const SoftLight = preload("res://ui/soft_light.gd")
const MasterThrow = preload("res://ui/master_throw.gd")   # his conjure-and-throw frames and where his palm is on each
const SINS := ["envy", "gluttony", "greed", "pride", "wrath", "sloth", "lust"]   # the back wall, left to right
const ART := "res://assets/art/room/"
## The back wall: seven floor-to-ceiling windows, one a Sin, in a carved stone frame (#69 and #70; Ben's cards "Carved stone
## frame (Recommended)", "Version A (Recommended)", "Make it only 12 percent brighter"; "Seen. Looks good!" on the calm
## light). tools/menu_wall.py makes the two files, unlit: the stone's and the glass's own colors (opacity 0.5 stone, 1.0
## glass), and the light the glass throws on the stone. WALL_SHADER lights them, by this screen's table and candles, so
## the one pair serves every size. The picture is as wide as the screen and keeps its shape; its numbers are in points of
## a W wide screen, and tools/menu_wall.py's must be the same (test_room checks the files' shape against them).
const WALL_ART := ART + "sin_wall.png"
const WALL_SPILL_ART := ART + "sin_wall_spill.png"
const WALL_PLAIN_ART := ART + "sin_wall_plain.png"   # no windows: the Sin pick's (plain_wall)
const WALL_PAD := 14.0       # stone past the screen on the left, the right and the top, for the camera's travel
const WALL_LOW := 640.0      # the picture's foot
const WALL_TOP := 17.0       # the windows' tops in the picture
const WALL_SPILL := 0.4      # the spill's file holds this much of it
## The windows' tops on the screen: WALL_TOP on a phone with a deep safe top, higher where the title stands higher, but never under WALL_TOP_MIN
## (the folded Duo's, as in Ben's pictures).
const WALL_TOP_MIN := 7.0
const WALL_UNDER_SAFE := 38.0   # ... else this far above the safe top
## The windows' light: each wavers on its own, so faintly that it is barely noticed (Ben's card "Nearly still, each its
## own"): the table candles' flicker (flicker) at WALL_PACE of its speed, WALL_SWING each way, WALL_APART seconds from one window to the next.
const WALL_SWING := 0.05
const WALL_PACE := 0.35
const WALL_APART := 7.3
## The wall is darker right behind the title where the title lies on the faces, the windows' brightest part (#71, Ben's card
## "Darken behind it (Recommended)", for the small iPhone and the Duo). How much goes by how far under the windows' tops
## the title starts, in the wall picture's points: at TITLE_CLEAR or more (the taller iPhones: 69 and up) not at all, at
## TITLE_ON_FACES or less all of TITLE_SHADE. TITLE_SHADE is measured, as TITLE_GAIN is.
const TITLE_CLEAR := 68.0
const TITLE_ON_FACES := 43.0
const TITLE_SHADE := 0.24
## The Master bowing (Ben, 2026-12-01): a 24-frame loop holding one bow cycle, out and back, a MASTER_GRID grid of square
## frames in one file (the frames of the relit picture, SpriteCook 2d872987, their outline taken in by one pixel). A grid,
## not a strip: 24 frames of 1280 px side by side are 30,720 px wide, over the 8,192 px a texture may be on older iPhones' GPUs.
const MASTER_ART := "res://assets/art/master/master_fiddle_bow_24f.png"
const MASTER_GRID := Vector2i(6, 4)   # columns and rows of frames, read left to right, top to bottom
## The bowing's speed, frames a second: one cycle in 1.5 s, the cycle Ben picked (the old two-cycle loop at 8 a second;
## Ben, 2026-12-01). tools/room_shots.gd's fps= sets bow_fps for a clip at another speed.
const BOW_FPS := 16.0
const W := 393.0           # the width every point is of
const DRIFT := 6.0         # the camera's drift, points at depth 1
const DRIFT_X_S := 24.0    # ... across
const DRIFT_Y_S := 31.0    # ... up and down
const SHAKE := 4.0         # the most a shake moves it
const PUSH := 0.06         # the push-in on Play, at depth 0 (the table)
const PUSH_S := 0.7        # ... and how long it takes (0.4 before #92, Ben's card "Dice fly past you (Recommended)")
const SWAY := 0.6          # the Master: degrees each way, about his bottom center (under the table)
const SWAY_S := 12.0
const BREATH := 0.015      # ... taller by this much
const BREATH_S := 8.0
const RISE := 6.0          # ... and up by this many points
const RISE_S := 16.0
const BODY_CUT := Rect2(0, 159, 218, 621)   # the part of candle_body.png the slot shows (the file keeps the flame's room above it)
const BODY_WICK := Vector2(113, 160)        # the wick in candle_body.png
const FLAME_WICK := Vector2(54, 160)        # ... and in candle_flame.png (99 x 168)
const FLAME_PX := Vector2(99, 168)
## Named places on the Master's picture, in its own 998 pixels. Measured on the picture in use (the relit Master, v2 of
## the art pass, 2026-12-01: each mark's surroundings found again by build/art_pass/master_check.py); a new picture
## needs them measured again.
const MARKS := {"crown": Vector2(500, 59), "eye socket L": Vector2(468, 183), "eye socket R": Vector2(535, 183),
	"fiddle": Vector2(600, 357), "bow hand": Vector2(331, 604)}
const MASTER_PT := 546.0   # the Master's square
const TABLE_DROP := 246.0  # the table's far edge, above the safe bottom
## ... and never less than this under the safe top: what it is on the iPhone (393 x 852), so on every screen the wreath
## laps the title as little as it does there (#66, Ben's card "Same as iPhone today (Recommended)").
const TABLE_UNDER_TOP := 513.0
const LAST_GAP := 10.0     # under the links where there is no version line
## The candles: center x, height, and how far below the table's far edge the foot stands. A mirrored pair of one size
## (#57, "Every screen (Recommended)"; #58, "Mirror both, farther out (Recommended)"; #66, "Small on every screen
## (Recommended)"). On a wider screen each stands farther out by what the screen has past W on its side, up to CANDLE_OUT.
const CANDLES := {"left": [W / 2.0 - 160.0, 145.0, 46.0], "right": [W / 2.0 + 160.0, 145.0, 46.0]}
const CANDLE_OUT := 133.0
## The dice: face file, size, turn at rest (degrees), center x, center below the table's far edge. In drawing order.
## All three 72 points (Ben, 2026-12-03: the art pass's pip dice, take 2, with the red skull, take 1, "all three at 72 pt";
## before, 78, 74 and 58 for the old ivory set). Laid out as option D of build/art_pass/dice/wired/options/options_sheet.png
## (Ben, 2026-12-03): the skull in the middle, the five and the two spread out to each side, every pip and the whole
## skull showing (before: five at 172, two at 236, skull at 42 below the edge, over their pips).
const DICE := [["dice_five", "5", 72.0, -14.0, 146.0, 76.0], ["dice_two", "2", 72.0, 10.0, 262.0, 94.0], ["dice_skull", "skull", 72.0, 18.0, 208.0, 50.0]]
const DICE_ART := "res://assets/art/runtime/dice/%s.png"
const TITLE_PT := [53.5, 70.5]   # the title's two lines ("GAMBIT" 300 pt wide, "SINNERS'" at 0.76 of its size)
const TITLE_GAP := 8.0     # between the first line's foot and the second line's capitals
const PLAY_PT := 34.0      # "PLAY" under the dice
## Stage 11b: PLAY's button, the kit's gold frame under the word, and Play's tap area: x and width, and its top and height.
## Centered on the word (its slot, 4 under the frame's top, 40 tall); 48 tall so the word's capitals (27 pt) clear its
## rim; 180 wide so the fleur ends (Kit.FRAME_WOOD of its height each) leave the word's 90 pt on the wood. Since #59
## (Ben's cards "Up to where the dice were (Recommended)", "Move everything up but ensure they have enough padding
## between them", "From the table's edge (Recommended)", "20 pt each (Recommended)") its top is measured down from the
## table's far edge, so its middle is where the dice's middle was at rest (it was 114 above the safe bottom), and the
## links' row and the version line follow it MENU_GAP apart; never lower than the safe bottom allows (layout).
const PLAY_FRAME := Rect2(106.5, 48.0, 180.0, 48.0)
const MENU_GAP := 20.0     # between PLAY's frame, the links' row and the version line (#59; they touched before)
const LINK_ROW_H := 44.0   # the links' tap row
const PLAY_LABEL_H := 40.0 # PLAY's painted word, its slot's height drawn 1:1
const VERSION_H := 22.0    # the version line
const TAP_MIN := 44.0      # a tap area is this tall at least, in the phone's own points (layout's real)
const LINK_PT := 13.0      # the three links' words
const LINK_WORD := Rect2(0, 4, 0, 20)     # a link's word in its tap area: from its top, and its height (centered on the anchor's x)
const LINK_RULE := Rect2(-36, 25, 72, 72.0 * 109.0 / 464.0)   # ... and its rule and ornament (divider_fleur.png, 464 x 109), from the anchor's x and the tap area's top
## The three links' tap areas: their left edges and the right end, and each word's center. A tap area runs from the
## middle of one gap between the words to the middle of the next (the words in Cinzel Bold 13 pt; measured by
## build/room_tools/blockout_table.py, which made the sheet). Stage 12h (Ben's card "Yes, center it now (Rec.)"): LAST
## MATCH is centered on the screen (W / 2; with equal gaps its ink sat 6.3 pt right of it, HOW TO PLAY being the wider
## word); the outer two stay, so the gaps between the words' ink are about 42 and 55 pt. The inner edges are about those
## gaps' middles (ink measured on the iPhone's main menu: HOW TO PLAY ends at 111.3, LAST MATCH is 85.0 wide, TEST NOTES
## started at 294.0); test_room in tests/table_core_test.gd holds these numbers. Stage 12i (Ben's card "A: in the link
## row (Rec.)"): SETTINGS is the third link, in TEST NOTES' place, in every build (TEST NOTES moved into the Settings
## sheet, test builds only); its piece is centered on the third anchor like the others. The second inner edge is the
## middle of the gap between LAST MATCH's and SETTINGS' letter faces (their masks as drawn on 1179 x 2556, 1206 x 2622 and
## 1320 x 2868: 239.2 and 302.3 to 302.6, middles 270.7 to 270.9; scratch/stage12i/ink_centers.py); test_room holds it.
## 0.38.0b fault 7: SETTINGS sat on TEST NOTES' old anchor, 6.7 pt further from the middle than HOW TO PLAY (the three
## rules under the words were 132.05 and 138.7 apart). Its anchor now mirrors HOW TO PLAY's (W less it), so the three
## rules are evenly spaced with LAST MATCH centered; its piece moved 6.675 left, so its ink starts at about 295.7 and the
## second inner edge is the new middle of the gap, (239.2 + 295.7) / 2.
const LINK_EDGES := [16.0, 132.67, 267.45, 377.0]
const LINK_MID := [64.45, W / 2.0, W - 64.45]
## Every build has the same three links (Stage 12i): the release build's two-link pair is gone.
const LINKS := ["ui_how_to_play", "ui_last_match_log", "ui_settings"]
## The painted lettering (Ben, 2026-11-30: "A, gilded"; build/table_blockout/lettering_paper.md, section 2). Each piece
## is a room slot whose file is assets/art/room/<slot>.png, with its letter faces in <slot>_mask.png (white on black, the
## same canvas). The picture reaches LETTER_BLEED past the slot's rect on every side, and the file has that shape, so a
## piece's outline has room and a piece is swapped by replacing its two files (build/room_tools/lettering_slots.py made
## these from the options sheet's pieces: the painted letters as wide as the Cinzel Bold letters they replaced, the same
## center).
const LETTER_BLEED := 8.0
const LABELS := ["ui_how_to_play_label", "ui_last_match_label", "ui_settings_label"]   # the links' pieces, in LINKS' order
const LINK_LABEL_W := 104.0   # a link's piece: this wide, centered on the link's anchor, LINK_WORD's rows of its tap area
## What a press on a tap area moves: the piece under it (the title is not tapped).
const LETTER_TAP := {"ui_play_label": "ui_play", "ui_how_to_play_label": "ui_how_to_play", "ui_last_match_label": "ui_last_match_log", "ui_settings_label": "ui_settings"}
## The title's depth: with the back wall it hangs in front of, so it does not slide against the windows and the push-in on
## Play (which grows what is near) leaves it be, as it left the live title. It is drawn behind the Master.
const TITLE_DEPTH := 1.0
const RULE_ART := "res://assets/art/ui/divider_fleur.png"   # under each link that is on: a thin rule with a fleur
const RULE_TINT := 0.75      # ... at this much of the picture's own light
## Each link's gain (LETTER_SHADER's: every pixel raised by the headroom rule), set by measurement so that the three
## are as light as each other on the screen. Ben's marks, 2026-12-01: every live link 6.0 : 1 or more against the mean
## under it, the three within 5% of each other in face brightness, no link's gain above LINK_GAIN_MOST, and each link's
## faces 12% or more brighter when held (more gain leaves a link less room for the press). The numbers are drawn ones:
## tools/room_shots.gd with build/room_tools/menu_contrast.py (contrast.txt) and pressed_letters.py, at the three
## supported sizes and 430 x 932. A new link piece or a new table
## picture needs them measured again; menu_contrast.py says NOT MET when a mark is missed.
## - The links are drawn after the vignette (layout), so it does not darken the outer two (Ben, 2026-12-01: "Lift edge
##   darkening"; before, they were under it and their gains ran to 2.5).
## - The gains are plain numbers, not worked out from the files: a level read from each file (the whole letter faces,
##   or the faces without their edge) left the three 5% to 11% apart on the screen, because the letters are bevelled
##   and the three files differ in where their light lies.
## - The links' files are 9 to 11 pixels a point and are drawn at about 3: they have mipmaps and are drawn with them
##   (_build). Without, a screen pixel read only part of what it covers and a link's light changed more from one screen
##   size to the next (it still does by a few percent, which the 5% has to hold). "PLAY" (about 10 pixels a point) and
##   the title (about 6) have them too, by Ben's word after round 5: all eight files (each piece and its mask) are
##   imported with mipmaps, and the table tests (tests/table_*_test.gd) fail if one is not.
## 0.38.0b fault 7: SETTINGS moved 6.675 pt left and its faces read 0.430 on the 15 Pro Max (5.9% under HOW TO PLAY):
## its gain went from 1.07 to 1.10, measured: the three within 3.9%, held +14.2%.
const LINK_GAIN := {"ui_how_to_play_label": 1.0, "ui_last_match_label": 1.05, "ui_settings_label": 1.10}
const LINK_GAIN_MOST := 1.3
## The title's own gain, by the same rule (Ben, 2026-12-01: "a brightness gain for the title only in the lettering shader
## to reach 4.5 : 1"). The title is worn gold leaf (t3 of the art pass), darker than the first title: at its file's own
## light it was 4.1 : 1 against the mean under it then. This is the lowest gain, in steps of 0.01, at which menu_contrast.py
## says the title is 4.5 : 1 or more on the ring mean and the under mean at all four sizes. It is a measured number: a
## new title piece or a new wall behind it needs it measured again. PLAY has no gain of its own (1).
## #71, over the floor-to-ceiling windows: 1.07 gave 4.2, 1.13 gives 4.5 or more on the taller iPhones. On the small iPhone
## and the Duo the wall behind the title is darker as well (TITLE_SHADE): 4.8 or more.
const TITLE_GAIN := 1.13
## A link that is off (LAST MATCH with no last match): the same file at this much of its light, and no rule and ornament.
## 3.0 : 1 to 3.5 : 1 against the mean under it at the four sizes (same measure). This is under requirement 136's
## 4.5 : 1 on purpose: Ben's exception for a link that is off (2026-12-01: "Dim to about 3:1";
## docs/standing-requirements.md, 136).
const LINK_OFF_DIM := 0.6
## The candles' glint on the gold: a face's edge that looks at a candle (no face GLINT_EDGE points toward it) is brighter
## by GLINT times that candle's flame, by the headroom rule, leaning toward the candles' color.
const GLINT := 0.6
const GLINT_EDGE := 0.8
## The menu shown again (from a match or a card): the lettering fades in over this stretch of the clock, sine. Not at
## the app's first showing, where the entrance brings it in.
const MENU_IN := [0.25, 0.85]
## Press feedback on a tappable thing (Ben, 2026-11-30): held down it dips, shrinks about its tap area's center and is
## brighter, in the same frame; let go (or the finger slid off) it is back at rest in PRESS_BACK_S, ease-out.
const PRESS_DIP := 2.0       # points down
const PRESS_SCALE := 0.97
const PRESS_LIGHT := 1.25    # 25% brighter
const PRESS_BACK_S := 0.12
## The dice held down (Ben, 2026-11-30: they must brighten toward warm candlelight and keep their parchment color).
## Their parchment is near full red in the file (0.94, 0.78, 0.49), so a plain 1.25 times ran the red into the screen's
## limit while green and blue went on rising: paler and colder. DIE_SHADER gives each pixel as much of the press's light
## as it has room for with its three channels kept in step (its own color; never darker than the file), and leans it
## toward the candles' color by PRESS_WARM where it took the full press, less where it took less. A pixel already at the
## limit stays as it is. At rest (light 1) the picture is the file's, untouched.
const PRESS_WARM := 0.25
const CANDLE_WARM := Color(1.0, 0.78, 0.5)   # the candles' light, as on the Master (MASTER_SHADER's warm)
const DIE_SHADER := "shader_type canvas_item;
uniform float light = 1.0;
uniform float full = 1.25;
uniform float lean = 0.25;
uniform float alpha = 1.0;   // under 1 while it forms in the Master's palm
uniform vec3 warm : source_color = vec3(1.0, 0.78, 0.5);
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float m = max(c.r, max(c.g, c.b));
	float k = min(light, 1.0 / max(m, 0.0001));
	float a = clamp((k - 1.0) / max(full - 1.0, 0.0001), 0.0, 1.0);
	COLOR = vec4(c.rgb * k * mix(vec3(1.0), warm, lean * a), c.a * alpha);
}"
## A painted piece of lettering. Its level, the glint and the press go by the dice's headroom rule (DIE_SHADER): a pixel
## takes as much as it has room for with its three channels in step, so gold stays gold at the screen's limit. The shine
## alone is let past that rule (Ben, 2026-12-01: "Stronger, pale gold"): it multiplies what the rule gave, and a channel
## that reaches the screen's limit stops there while the others go on, so the band pales where the gold is brightest.
## - gain: the piece's own level (a link's, LINK_GAIN); dim: under 1 for a link that is off, a plain darkening.
## - glint: the faces' edges that look at a candle (the mask is the faces; c0, c1 are the wicks in the picture's points),
##   times that candle's flame (level0, level1, as on the Master and the table's pools).
## - light: the press (1 at rest, full when held).
## What a pixel took over its rest level leans it toward the candles' color, by lean at the press's full.
## - shine_at: the band crossing the piece (-1: none), measured across shine_left to shine_left + shine_wide (the piece's
##   inked width, in the picture's points), on the faces only: brighter by shine_gain at its middle, not held to the rule.
## alpha: the entrance's and the throw's fades (a uniform: the picture's own modulate is not read here).
const LETTER_SHADER := "shader_type canvas_item;
uniform sampler2D mask : filter_linear_mipmap;
uniform vec2 size_pt = vec2(100.0, 100.0);
uniform vec2 c0;
uniform vec2 c1;
uniform float level0 = 1.0;
uniform float level1 = 1.0;
uniform float glint = 0.0;
uniform float edge_pt = 0.8;
uniform float gain = 1.0;
uniform float dim = 1.0;
uniform float light = 1.0;
uniform float full = 1.25;
uniform float lean = 0.25;
uniform vec3 warm : source_color = vec3(1.0, 0.78, 0.5);
uniform float alpha = 1.0;
uniform float shine_at = -1.0;
uniform float shine_left = 0.0;
uniform float shine_wide = 1.0;
uniform float shine_band = 0.3;
uniform float shine_gain = 0.35;
varying vec2 lp;
void vertex() {
	lp = VERTEX;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float face = texture(mask, UV).r;
	float g = 0.0;
	for (int i = 0; i < 2; i++) {
		vec2 d = (i == 0 ? c0 : c1) - lp;
		vec2 toward = d / max(length(d), 0.001) * edge_pt / size_pt;
		g += (i == 0 ? level0 : level1) * clamp(face - texture(mask, UV + toward).r, 0.0, 1.0);
	}
	float band = (1.0 - smoothstep(0.0, shine_band * 0.5, abs((lp.x - shine_left) / shine_wide - shine_at))) * step(-0.5, shine_at);
	float most = 1.0 / max(max(c.r, max(c.g, c.b)), 0.0001);
	float rest = min(gain, most);
	float k = min(gain * light * (1.0 + glint * g), most);
	float took = clamp((k / rest - 1.0) / max(full - 1.0, 0.0001), 0.0, 1.0);
	vec3 lit = c.rgb * k * dim * mix(vec3(1.0), warm, lean * took);
	COLOR = vec4(min(lit * (1.0 + shine_gain * band * face), vec3(1.0)), c.a * alpha);
}"
## The entrance: once, at the room's first showing with motion on. Seconds from its start. The back wall is there, dark, and
## everything else comes out of the dark. One thing at a time (Ben, 2026-12-01): the lights fade up, the Master bowing
## from their start; the lights reach full; a beat; then the lettering (#59: no dice, and no dice pool).
## A tap anywhere skips to the end (touched).
## Every time of the entrance is its first paced time (lights full 1.20, the dice up 2.34) times INTRO_K, so the dice
## are up at 1.15 s (Ben, 2026-12-01: faster, the dice almost finished landing at about 1.15 s, when they still rolled
## in). The bow is not scaled: it starts at 0 and plays at BOW_FPS.
const INTRO_K := 1.15 / 2.34
const ENTER_FLAMES := [[0.20 * INTRO_K, 0.45 * INTRO_K], [0.45 * INTRO_K, 0.70 * INTRO_K]]   # the left flame lights, then the right: from, to (0.10 to 0.22, 0.22 to 0.34)
const FLAME_OVER := 1.70158                          # ... growing from the wick, ease-out with a small overshoot (a tenth)
const LIGHTS_FULL := 1.20 * INTRO_K                 # every light of the entrance is full here (0.59): the flames' and the Master's own
const ENTER_MASTER := [0.50 * INTRO_K, LIGHTS_FULL]  # the Master's own light, 0 to its level, sine (0.25 to 0.59)
## The stained glass: masked out (the dark behind it shows) until the left flame starts, then up to its rest with the
## other lights, sine (Ben, 2026-12-01: "dark until the candles light"; 0.10 to 0.59). Its glass and the light behind it.
const ENTER_GLASS := [ENTER_FLAMES[0][0], LIGHTS_FULL]
## The Master bows from the entrance's start, as the lights begin to fade up, on frame 0 (Ben, 2026-12-01: he was seen
## paused before he began when the bowing waited for his own light to reach a quarter, at 0.73 s).
const BOW_AT := 0.0
const BEAT_S := 0.50 * INTRO_K   # after the lights are full, nothing new for this long (0.25)
const DICE_AT := LIGHTS_FULL + BEAT_S   # the lettering's start (0.84); before #59 the dice and their pool came up from here ...
const DICE_IN := DICE_AT + 0.64 * INTRO_K   # ... to here (1.15), where the last die used to land when they rolled in
## The lettering comes right after the beat (#59, Ben's cards "Bring lettering forward (Recommended)" and "After the
## pause (Recommended)"): the same fades as before, which began 0.01 after DICE_IN, now begin at DICE_AT, so the
## entrance ends 0.32 s sooner (1.43 before).
const ENTER_TEXT := [DICE_AT, DICE_AT + 0.40 * INTRO_K]   # the title, links and version fade in, sine (0.84 to 1.04)
const ENTER_PLAY := [DICE_AT + 0.20 * INTRO_K, DICE_AT + 0.55 * INTRO_K]   # "PLAY" fades in, sine (0.94 to 1.11)
const ENTER_S := ENTER_PLAY[1]   # the entrance's end (1.11) the first shine starts here
## What the timing table does not list at the entrance's start comes out of the dark "With the flames" (Ben's card
## answer, 2026-11-30): each candle's body with its own flame, the table's surface and the haze and dust with the two
## flames together.
## The idle: the dice are still (Stage 11a); only the shine moves on the table.
const IDLE_S := 5.5          # the shine crosses "PLAY" every 5.5 s
const SHINE_S := 1.1        # the shine: a band SHINE_BAND of the word wide crosses it left to right in this long,
const SHINE_BAND := 0.30
const SHINE_LIGHT := 0.18    # ... its faces' values times 1 plus this at its middle, past the headroom rule (LETTER_SHADER). Set so the faces there are about 30% lighter in relative luminance (Ben, 2026-12-01; measured by build/room_tools/pressed_letters.py: shine.txt)
## The conjure, from Play's release (conjure_at), in seconds from it. His frames play at BOW_FPS from the start, the blend
## out of his bowing over the first BLEND_S of them (Ben's cards, #61: "Quick blend (Recommended)", "About 1 s
## (Recommended)").
const BLEND_S := 0.10
const MENU_OUT := [0.0, 0.15]   # PLAY, the links and the version fade out (#58, "Above the table (Recommended)": as the conjure starts)
const FORM_AT := MasterThrow.OPEN / BOW_FPS        # the dice form in his palm from here (0.38) ...
const RELEASE_S := MasterThrow.RELEASE / BOW_FPS   # ... to here (0.69), where they leave it: push_at
const FORM_PART := 0.42      # of that stretch a die takes to come in under its flare (the match's DIE_FORM_PART)
const HAND_DIE_PT := 18.0    # a die in his palm (Ben's card, #63: "18 pt (Recommended)")
## The throw, from his release: over PUSH_S, with the camera's push-in. The roll's sound is at the release ("At his throw
## (Recommended)"). No shadows on the table: the dice do not come off it.
const THROW_SCALE := 16.0     # the dice fly toward the viewer and past the camera, from their size in his hand to this, one turn
const THROW_TURNS := 1.0
const THROW_GONE := 0.88     # ... passing it, they go dark from this share of the throw to its end (not see-through: they lie over each other)
const THROW_TRAIL := 9       # soft warm lights behind each die, THROW_TRAIL_GAP of the throw apart
const THROW_TRAIL_GAP := 0.03
const THROW_DARK := [0.25, 0.92]   # the room behind them goes dark over this share of the throw
const TEXT_OUT_AT := 0.25    # the title fades out from here to the throw's end
## The throw carries the dice's middle to the "Screen's middle" (Ben's card answer, 2026-11-30): throw_to.

const NOISE := """
float hash(vec2 p) {
	// no sin of a large number: that hash gave one corner two values on this GPU, and the noise showed its cells
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
"""
## The back wall, lit. p is the place in the room's points; the picture is sampled past its edges as its last pixels (a
## screen taller than any phone: the dark at the windows' feet goes on).
## - the glass: brightest at the faces, sinking to black at the table's far edge (table_y), times its window's light.
## - the stone: a dim light that weakens downward, the candles' warmth round their flames (steady: the wall does not
##   flicker with them), and the glass's own color thrown on it, which wavers with the window.
## A grain of one step keeps the slow gradients from showing bands.
const WALL_SHADER := "shader_type canvas_item;
uniform sampler2D wall : source_color, filter_linear_mipmap;
uniform sampler2D spill : source_color, filter_linear;
uniform vec2 origin;       // this rect's top left, and its size
uniform vec2 size_pt;
uniform vec2 pic_at;       // the picture's top left, and its size
uniform vec2 pic_size;
uniform float left;        // the screen's left edge, and a window's share of its width
uniform float step_pt;
uniform float top;         // the windows' tops
uniform float table_y;
uniform float spill_scale = 0.4;
uniform vec2 c0;           // the wicks
uniform vec2 c1;
uniform float level[7];    // each window's light, 1 at rest
uniform vec3 dark : source_color;
uniform float shown = 1.0;   // the entrance: 0 is the dark alone, 1 is at rest (ENTER_GLASS)
uniform float windows = 1.0;   // 0: the picture has none, so none of their light is on the stone
uniform vec2 title_at;       // the title's middle, and half its size
uniform vec2 title_half;
uniform float shade = 0.0;   // how much darker the wall is behind it (title_shade)
" + NOISE + "
void fragment() {
	vec2 p = origin + UV * size_pt;
	vec2 at = clamp((p - pic_at) / pic_size, vec2(0.0), vec2(1.0));
	vec4 w = texture(wall, at);
	float glass = clamp(w.a * 2.0 - 1.0, 0.0, 1.0);
	float lv = level[clamp(int(floor((p.x - left) / step_pt)), 0, 6)];
	float q = (p.y - top) / (table_y - top);
	float fall = (1.0 - 0.8 * pow(clamp((q - 0.14) / 0.75, 0.0, 1.0), 0.8)) * clamp((1.0 - q) / 0.10, 0.0, 1.0);
	vec2 a = (p - c0 + vec2(0.0, 31.0)) / vec2(60.0, 95.0);
	vec2 b = (p - c1 + vec2(0.0, 31.0)) / vec2(60.0, 95.0);
	vec3 lit = vec3(0.286, 0.260, 0.273) * (1.0 - 0.35 * clamp(p.y / table_y, 0.0, 1.0));
	lit += (exp(-dot(a, a)) + exp(-dot(b, b))) * vec3(0.34, 0.20, 0.10);
	lit += texture(spill, at).rgb / spill_scale * fall * lv * windows;
	vec3 c = w.rgb * mix(lit, vec3(0.66 * fall * lv), glass);
	c *= 1.0 - shade * (1.0 - smoothstep(0.0, 30.0, length(max(abs(p - title_at) - title_half, vec2(0.0)))));
	c += (hash(FRAGCOORD.xy) - 0.5) / 255.0;
	COLOR = vec4(mix(dark, c, shown), 1.0);
}"
## The Master by candle light, lit from below. Two parts:
## - light: dimmed, and brought back toward his painted colors where a candle is near: all of him a little, more on the
##   edges that face the candle (a neighbor toward it is empty). Never over his picture's own level.
## - lift: the light from below, over his picture's level (up to 1 + boost) and warmer. It rises from nothing at his eyes
##   (rise_from) to its full at the table's far edge (rise_to), so the skull and the hood take none of it; within that it
##   is stronger near a candle and on undersides: where the picture above a place is lighter than the place itself (the
##   shade under the jaw, the fiddle, a sleeve, a hand), which is where light from below would fall.
## lp is the place on him in points, so a frame strip works as one picture.
## blend: how far his picture has gone over into the frame next_cell of the file next (the conjure's start, BLEND_S). The
## two are mixed as one picture before the light, so nothing of him is see-through on the way.
const MASTER_SHADER := "shader_type canvas_item;
uniform sampler2D next : source_color, filter_linear;
uniform vec4 next_cell = vec4(0.0, 0.0, 1.0, 1.0);   // the frame's left, top, width, height, in shares of the file
uniform vec2 next_px = vec2(0.001);                  // a pixel of the file, as TEXTURE_PIXEL_SIZE
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0);        // the frame shown now, as next_cell
uniform float blend = 0.0;
uniform vec2 size_pt;
uniform vec2 c0;
uniform vec2 c1;
uniform float level0 = 1.0;
uniform float level1 = 1.0;
uniform float dim = 0.5;
uniform float reach = 120.0;
uniform float texel_pt = 1.83;
uniform float rise_from = 0.19;
uniform float rise_to = 0.74;
uniform float boost = 0.45;
uniform vec3 warm : source_color = vec3(1.0, 0.78, 0.5);
uniform float own = 1.0;
varying vec2 lp;
float luma(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}
void vertex() {
	lp = VERTEX;
}
vec4 mixed(vec4 a, vec4 b) {
	float al = mix(a.a, b.a, blend);
	return vec4(mix(a.rgb * a.a, b.rgb * b.a, blend) / max(al, 0.0001), al);
}
// a place in a frame of a file, never past the middle of the frame's outermost pixels: past them lies the next frame
vec2 inside(vec2 uv, vec4 frame, vec2 px) {
	return clamp(uv, frame.xy + 0.5 * px, frame.xy + frame.zw - 0.5 * px);
}
// his picture px pixels from here
#define NOW(px) texture(TEXTURE, inside(UV + (px) * TEXTURE_PIXEL_SIZE, cell, TEXTURE_PIXEL_SIZE))
#define HIM(px) (blend > 0.0 ? mixed(NOW(px), texture(next, inside(next_cell.xy + lp / size_pt * next_cell.zw + (px) * next_px, next_cell, next_px))) : NOW(px))
void fragment() {
	vec4 c = HIM(vec2(0.0));
	// he is drawn larger than his files. Their edges are cleaned (tools/master_edge.py), but thin pieces, the bow's hair
	// above all, stay hard there, and their steps would show against the lit wall.
	// His outline is taken from the mean of the pixels round here instead, over about a pixel and a half of the file.
	float soft_a = 0.25 * (HIM(vec2(-0.8, -0.8)).a + HIM(vec2(0.8, -0.8)).a + HIM(vec2(-0.8, 0.8)).a + HIM(vec2(0.8, 0.8)).a);
	c.a = smoothstep(0.2, 0.8, soft_a);
	float rise = smoothstep(rise_from, rise_to, lp.y / size_pt.y);
	vec2 up = vec2(0.0, -texel_pt);
	vec4 a1 = HIM(up * 5.0);
	vec4 a2 = HIM(up * 12.0);
	float under = clamp((max(luma(a1.rgb) * a1.a, luma(a2.rgb) * a2.a) - luma(c.rgb)) * 3.0, 0.0, 1.0);
	float light = 0.0;
	float near = 0.0;
	for (int i = 0; i < 2; i++) {
		vec2 d = (i == 0 ? c0 : c1) - lp;
		float dist = length(d);
		vec2 dir = d / max(dist, 0.001) * texel_pt;
		float near_edge = clamp(c.a - HIM(dir * 6.0).a, 0.0, 1.0);
		float wide_edge = clamp(c.a - HIM(dir * 17.0).a, 0.0, 1.0);
		float g = (i == 0 ? level0 : level1) * exp(-dist * dist / (2.0 * reach * reach));
		light += g * (0.35 + near_edge + 0.6 * wide_edge);
		near += g;
	}
	light = clamp(light, 0.0, 1.0);
	float lift = rise * clamp(near * (0.55 + 0.9 * under), 0.0, 1.0);
	COLOR = vec4(c.rgb * (mix(dim * own, 1.0, clamp(light + 0.5 * lift, 0.0, 1.0)) + boost * lift) * mix(vec3(1.0), warm, clamp(0.5 * light + 0.5 * lift, 0.0, 1.0)), c.a);
}"
## The light on the table: three warm pools, added. The dice's is the strongest and steady; the candles' lie at their
## feet and follow their flames (level0, level1). p is the place on the table in points from its far edge's left end.
const TABLE_LIGHT_SHADER := "shader_type canvas_item;
render_mode blend_add;
uniform vec2 origin;
uniform vec2 size_pt;
uniform vec2 dice_at;
uniform vec2 dice_r = vec2(70.0, 42.0);
uniform float dice_level = 0.5;
uniform float dice_on = 1.0;
uniform vec2 foot0;
uniform vec2 foot1;
uniform vec2 r0 = vec2(36.0, 11.0);
uniform vec2 r1 = vec2(30.0, 9.5);
uniform float candle_level = 0.2;
uniform float level0 = 1.0;
uniform float level1 = 1.0;
uniform vec3 warm : source_color = vec3(1.0, 0.6, 0.25);
void fragment() {
	vec2 p = origin + UV * size_pt;
	vec2 q = (p - dice_at) / dice_r;
	vec2 q0 = (p - foot0) / r0;
	vec2 q1 = (p - foot1) / r1;
	float sum = exp(-dot(q, q) * 0.5) * dice_level * dice_on + (exp(-dot(q0, q0) * 0.5) * level0 + exp(-dot(q1, q1) * 0.5) * level1) * candle_level;
	COLOR = vec4(warm * sum, 1.0);
}"
## The soft shadow under a die.
const SHADOW_SHADER := "shader_type canvas_item;
uniform float strength = 0.6;
void fragment() {
	vec2 q = (UV - vec2(0.5)) * 2.0;
	COLOR = vec4(0.02, 0.012, 0.01, strength * exp(-dot(q, q) * 2.6) * (1.0 - smoothstep(0.75, 1.0, length(q))));
}"
## The vignette: dark toward the screen's corners. Not over the windows' upper part (down to win_foot), or the outer ones are
## darker than the rest (#66, Ben's card "Light all seven evenly (Recommended)"). Its shape is as wide as the screen.
const VIGNETTE_FROM := 330.0   # it begins here, under the windows' faces and what they hold, and is whole 40 points lower
const VIGNETTE_SHADER := "shader_type canvas_item;
uniform vec2 origin;
uniform vec2 size_pt;
uniform float tall;
uniform float win_foot;
void fragment() {
	vec2 p = origin + UV * size_pt;
	vec2 c = (p - vec2(196.5, tall * 0.56)) / vec2(196.5 * 1.25, tall * 0.62);
	float a = smoothstep(0.35, 1.25, dot(c, c));
	a *= smoothstep(win_foot, win_foot + 40.0, p.y);
	COLOR = vec4(0.0, 0.0, 0.0, clamp(a, 0.0, 1.0));
}"
## The room's haze: a thin veil that drifts (40 s).
const VEIL_SHADER := "shader_type canvas_item;
uniform float t = 0.0;
uniform vec2 size_pt;
uniform vec3 base : source_color = vec3(0.55, 0.5, 0.62);
" + NOISE + "
void fragment() {
	vec2 p = UV * size_pt;
	vec2 drift = vec2(cos(6.28318 * t / 40.0), sin(6.28318 * t / 40.0)) * 0.8;
	// it thins out over its last 40 points: nothing of it lies on the table
	COLOR = vec4(base, 0.07 * vnoise(p / vec2(120.0, 70.0) + drift) * mix(0.5, 1.0, UV.y) * clamp((size_pt.y - p.y) / 40.0, 0.0, 1.0));
}"
## A candle's glow: a soft disc of added light, as bright as its flame (level).
const GLOW_SHADER := "shader_type canvas_item;
render_mode blend_add;
uniform float level = 1.0;
uniform vec3 light : source_color = vec3(1.0, 0.62, 0.25);
void fragment() {
	float r = clamp(1.0 - length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	COLOR = vec4(light, r * r * 0.5 * level);
}"
## With glow on (HDR 2D) the room's viewport holds linear light, and a TextureRect shows it as it is: this puts it back
## in sRGB for the screen (measured: without it every plain picture in the room came out dark). Every color a room shader
## reads is marked source_color, so it is in the same light as the plain pictures either way.
const BACK_COLOR := Color(0.018, 0.016, 0.024)   # the dark the back wall comes out of (ENTER_GLASS), and what lies past the overscan
const MASTER_DIM := 0.5    # the Master away from the candles: this much of his picture's light
const MASTER_REACH := 120.0  # a candle's light on him falls off over this many points
const MASTER_BOOST := 0.15   # the light from below at its most: this much over his picture's own level. 0.45 with the old, evenly lit
# picture; 0.15 since the relit one, which has that light painted in (Ben, 2026-12-01, from stills and clips at 0.45, 0.30, 0.15)
const CANDLE_SHADOW := 0.75  # the contact shadow where a candle's base meets the table: its darkest
const DICE_POOL := Vector2(204.0, 78.0)   # the dice's pool on the table: its center, from the far edge's left end
const SRGB_SHADER := "shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 lo = c.rgb * 12.92;
	vec3 hi = 1.055 * pow(max(c.rgb, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055;
	COLOR = vec4(mix(lo, hi, step(vec3(0.0031308), c.rgb)), 1.0);
}"

var clock := 0.0             # the one room clock, seconds; zero while hold is set
var hold := DisplayServer.get_name() == "headless"   # no motion at all: Reduce Motion, TableScreen.still, headless (the owner sets it)
var active := true           # the room is on screen (the owner sets it): off, nothing is drawn or moved
var running := false         # the clock is running
var glow := false            # switch (off by default): HDR 2D and glow on the room's viewport
var safe_top := 0.0          # the screen's unsafe zones, in this node's units (the owner sets them)
var safe_bottom := 0.0
var real_pt := 0.0           # this node's units in one of the phone's own points (the owner sets it; 0: the screen is W of them wide)
var k := 1.0                 # this node's units a point of the design (layout_for)
var table := {}              # layout() for this screen
var nodes := {}              # slot name -> its node
var rigs := {}               # slot name -> the node the camera moves (the slot's parent)
var marks := {}              # anchor name -> its node (it moves with what it is on)
var cam := Vector2.ZERO      # the camera's drift now, points at depth 1
var jolt := Vector2.ZERO     # the shake's offset now, points at every depth
var push := 0.0              # the push-in now, 0 to 1
var conjure_at := -1.0       # the clock when Play was tapped: his conjure starts (-1: none); it stays set through the throw
var push_at := -1.0          # the clock when the dice leave his hand: the throw and the push-in (-1: not yet)
var trauma := 0.0            # a shake, 1 to 0
var vp: SubViewport
var stage: Control
var view: TextureRect
var env_node: WorldEnvironment
var dust: CPUParticles2D
var timed: Array = []        # the materials that read the clock
var missing: Array = []      # the pictures a slot named that are not there (the test fails on any)
var glow_mats: Array = []
var plain_wall := false   # no windows on the back wall; set before the room is in the tree (the Sin pick's)
var wall_mat: ShaderMaterial     # the back wall (shown: the entrance's glass; level: each window's light)
var master_frames := 1
var bow_fps := BOW_FPS           # the bowing's speed now (the evidence tool may set another)
var bow_at := -1.0               # the clock when the bowing started, on frame 0 (-1: not yet; frame 0 shows)
## The bow's position (bow_pos) is what the frame is read from, not the clock, so the bow can stop while the rest of the
## room goes on (the Master paused behind the Sin pick; Ben, 2026-12-05). This is the place the menu music will drive
## (CLAUDE.md, the menu music rule): its playback position replaces bow_pos, and a pause is the music stopping.
var bow_carry := 0.0             # seconds of bowing from before bow_at (a pause, or the room off screen), carried on from
var bow_paused := false          # the bow holds bow_carry: its frame does not change; the clock and the flames go on
var built := ""              # the screen the slots were built for


var candle_mats: Array = []      # the materials that take the flames' brightness (level0, level1)
## Makes one die's forming flare for a die this many points across: the owner's, so it is the match's own look and tuning
## (_room_flare in ui/table/shared.gd). Set before the room is built. The flare: core (the die's square in it), t (0 to 1).
var flare_maker := Callable()
var throw_dark: ColorRect        # over the room, under the dice: the throw's dark
var trail: Trail                 # the dice's warm light behind them
var flares: Array = []           # one a die, in DICE's order (none without a maker: a room that never throws)
var bow_tex: Texture2D           # the Master's bowing file
var throw_tex: Texture2D         # ... and his conjure-and-throw file
var dice_pics := {}              # a die's slot name -> its picture (what moves; the slot node stays at its rect)
var pressed := {}                # a tappable thing's slot name (ui_play, a link's) -> {on, off_at: the clock when let go}
var redraws := 0                 # new draws asked for while held (the test reads it)
var enter_at := -2.0             # the entrance: the clock at its start; -1: done; -2: the room has not been shown yet
var shine0 := 0.0                # the clock at the first shine (then every IDLE_S)
var master_mat: ShaderMaterial   # the Master's light (own: his own light, 0 to 1)
var table_mat: ShaderMaterial    # the table's pools (dice_on: the dice's, 0 to 1)
var table_pic: TextureRect       # the table's painted top
var letters := {}                # a lettering slot's name -> {look: what a press moves, pic: its picture, mat: its material, rule: a link's rule and ornament or null, tap: its tap area's slot or "", gain}
var letter_mats: Array = []      # the lettering's materials: they take the flames' brightness (level0, level1) for the glint
var links_off := {}              # a link's piece (its slot name) that is off: dimmed, no rule and ornament (the owner sets it: set_link)
var fade_at := -1.0              # the clock when the menu was shown again (-1: no fade): the lettering fades in over MENU_IN
var fade_due := false            # ... asked for while the room was not running (letters_in)


## The slot table (ported from build/room_tools/blockout_table.py, the script behind the slot sheet). t, b: the safe top
## and bottom; H and wide: the screen's height and width; all in the design's points: W of them are the middle of the
## screen, so its left edge is at (W - wide) / 2. real: one of the phone's own points, in these (over 1 where the picture is
## drawn small: the links' words and the tap areas then keep their size on the phone, #56, Ben's card "Held at 13 pt
## (Recommended)"). Returns {slots, anchors, motion, table_y, mid, left, version}; version: there is room for the version
## line: upright, over the home bar's strip (#57, Ben's card "Hide it there (Recommended)"; #84, "Hide it sideways (Recommended)").
## A slot: name, rect, pivot, depth, blend, kind, src, room (false: UI), full (it fills the screen and carries overscan),
## turn (degrees at rest), zoom (a link's piece: how much larger than its rect it is drawn, about its center).
static func layout(t := 59.0, b := 34.0, H := 852.0, wide := W, real := 1.0) -> Dictionary:
	var s: Array = []
	var a := {}
	var add := func(name: String, rect: Rect2, pivot: String, depth: float, blend: String, kind: String, src := "", room := true, full := false, turn := 0.0) -> void:
		s.append({"name": name, "rect": rect, "pivot": pivot, "depth": depth, "blend": blend, "kind": kind, "src": src, "room": room, "full": full, "turn": turn, "zoom": 1.0})
	var left := (W - wide) / 2.0
	var play_k := maxf(1.0, TAP_MIN * real / PLAY_FRAME.size.y) if is_side(wide, H) else 1.0   # #80, sideways: PLAY held to a finger's height, growing down from its top
	var held := PLAY_FRAME.size.y * (play_k - 1.0)   # ... the table stands higher by what it grows
	var ty := maxf(H - b - TABLE_DROP - held, t + TABLE_UNDER_TOP)   # the table's far edge
	add.call("back", Rect2(left, 0, wide, H), "center", 1.0, "opaque", "back", WALL_ART, true, true)
	add.call("chandelier", Rect2(136.5, t + 50.0, 120, 36), "top center", 0.8, "mix", "empty")
	a["chandelier hang"] = Vector2(196.5, t + 50.0)
	add.call("fx_back", Rect2(left, 0, wide, H), "center", 0.7, "per effect", "empty", "", true, true)
	add.call("ui_title", Rect2(16, t + 32.0, 361, (TITLE_PT[0] + TITLE_PT[1]) * 0.78 + 8.0), "center", TITLE_DEPTH, "mix", "lettering", ART + "ui_title.png")   # behind the Master
	var ms := MASTER_PT
	var mx := -89.0
	var mt := ty - 402.0
	add.call("master", Rect2(mx, mt, ms, ms), "bottom center", 0.4, "mix", "master", MASTER_ART)
	add.call("table_top", Rect2(left, ty, wide, H - ty), "top center", 0.0, "mix", "table", ART + "table_top.png", true, true)
	# "PLAY" on the table: gilding on the wood, under the pools, the candles and the dice
	# the menu's column (#59): PLAY's frame from the table's far edge, then the links' row and the version line, MENU_GAP apart
	var play_y := ty + PLAY_FRAME.position.y
	var link_y := play_y + PLAY_FRAME.size.y + MENU_GAP
	var grow := PLAY_FRAME.size.y * (play_k - 1.0)
	play_y += grow / 2.0
	link_y += grow
	var ver_y := link_y + LINK_ROW_H + MENU_GAP
	add.call("ui_play_label", Rect2(W / 2.0 - 110.0 * play_k, play_y + 24.0 - 20.0 * play_k, 220.0 * play_k, PLAY_LABEL_H * play_k), "center", 0.0, "mix", "lettering", ART + "ui_play_label.png")
	# #80, sideways: drawn small on a wide screen, the links spread by as much as their words are held larger
	var sp: float = clampf(real, 1.0, maxf(1.0, (wide - 32.0) / (LINK_EDGES[3] - LINK_EDGES[0]))) if is_side(wide, H) else 1.0
	var edges: Array = LINK_EDGES.map(func(e): return W / 2.0 + (e - W / 2.0) * sp)
	var mids: Array = LINK_MID.map(func(e): return W / 2.0 + (e - W / 2.0) * sp)
	add.call("table_light", Rect2(left, ty, wide, H - ty), "top center", 0.0, "add", "table_light", "", true, true)
	for side in CANDLES:
		var c: Array = CANDLES[side]
		var ck: float = c[1] / BODY_CUT.size.y
		var cw: float = BODY_CUT.size.x * ck
		var x: float = c[0] + (-1.0 if side == "left" else 1.0) * clampf(-left, 0.0, CANDLE_OUT) - cw / 2.0
		var by: float = ty + c[2]
		add.call("candle_%s_body" % side, Rect2(x, by - c[1], cw, c[1]), "bottom center", 0.0, "mix", "candle_body", ART + "candle_body.png")
		var wx: float = x + (BODY_WICK.x * ck if side == "left" else cw - BODY_WICK.x * ck)
		var wyk: float = by - 620.0 * ck
		a["wick %s" % side] = Vector2(wx, wyk)
		add.call("candle_%s_flame" % side, Rect2(wx - FLAME_WICK.x * ck, wyk - FLAME_WICK.y * ck, FLAME_PX.x * ck, FLAME_PX.y * ck), "the wick", 0.0, "add", "flame", ART + "candle_flame.png")
		var g: float = 150.0 * ck
		add.call("candle_%s_glow" % side, Rect2(wx - g, wyk - g * 1.2, g * 2.0, g * 2.0), "center", 0.0, "add", "glow")
	for d in DICE:
		add.call(d[0], Rect2(d[4] - d[2] / 2.0, ty + d[5] - d[2] / 2.0, d[2], d[2]), "center", 0.0, "mix", "die", DICE_ART % d[1], true, false, d[3])
		a[str(d[0]).replace("_", " ")] = Vector2(d[4], ty + d[5])
	add.call("fx_front", Rect2(left, 0, wide, H), "center", 0.0, "per effect", "empty", "", true, true)
	add.call("haze_dust", Rect2(left, 0, wide, ty), "center", 0.2, "mix", "haze_dust", "", true, true)   # above the table's far edge only
	add.call("fx_room_top", Rect2(left, 0, wide, H), "center", 0.0, "mix", "empty", "", true, true)   # the vignette
	# the three links, each with its rule and ornament: after the vignette, which would darken the outer two (Ben,
	# 2026-12-01: "Lift edge darkening"). Nothing else in the room reaches their rows: they are at the table's depth, and
	# the dice, their pool and the candles are further up it.
	for i in mids.size():
		add.call(LABELS[i], Rect2(mids[i] - LINK_LABEL_W / 2.0, link_y + LINK_WORD.position.y, LINK_LABEL_W, LINK_WORD.size.y), "center", 0.0, "mix", "lettering", ART + LABELS[i] + ".png")
		s[-1].zoom = maxf(1.0, real)
	# Play's tap area: the word's gold frame alone (Stage 11b, Ben's card "Separate them (Rec.)"); the dice are not in it
	# (a tap area too low for TAP_MIN of the phone's points grows about its middle, into the gaps beside it)
	var play_h := maxf(PLAY_FRAME.size.y, TAP_MIN * real)
	var link_h := maxf(LINK_ROW_H, TAP_MIN * real)
	var play_w := PLAY_FRAME.size.x * play_k
	add.call("ui_play", Rect2(W / 2.0 - play_w / 2.0, play_y + (PLAY_FRAME.size.y - play_h) / 2.0, play_w, play_h), "center", 0.0, "mix", "ui", "", false)
	for i in mids.size():
		add.call(LINKS[i], Rect2(edges[i], link_y + (LINK_ROW_H - link_h) / 2.0, edges[i + 1] - edges[i], link_h), "center", 0.0, "mix", "ui", "", false)
		a["link %d" % i] = Vector2(mids[i], link_y + LINK_ROW_H / 2.0)
	add.call("ui_version", Rect2(96.5, ver_y, 200, VERSION_H), "center", 0.0, "mix", "ui", "", false)
	var mk := ms / 998.0
	for n in MARKS:
		a[n] = Vector2(mx, mt) + MARKS[n] * mk
	# the Master's motion box: his square at every moment of his sway, breath and rise (his foot is hidden by the table)
	var lean := ms * (1.0 + BREATH) * sin(deg_to_rad(SWAY))
	var dip := ms / 2.0 * sin(deg_to_rad(SWAY))
	var up := RISE + ms * BREATH + dip
	var motion := Rect2(mx - lean, mt - up, ms + 2.0 * lean, ms + up + dip)
	return {"slots": s, "anchors": a, "motion": motion, "table_y": ty, "mid": H / 2.0, "left": left, "version": has_version(b, wide, H)}


## Is there a version line: upright, on a screen with a home bar's strip under it (layout's version).
static func has_version(bottom: float, wide: float, tall: float) -> bool:
	return bottom > 0.0 and not is_side(wide, tall)


## Wider than tall, by more than rounding: a square iPad window comes as 1920 x 1919.99992 from the screen, which adds its
## insets back up, and as 1920 x 1920 from the room (#84). A square is upright, as the table's (turn_board.gd's land).
static func is_side(wide: float, tall: float) -> bool:
	return wide > tall * 1.001


## Where the back wall's picture lies on a layout: as wide as the screen with WALL_PAD past it (in its own points), its
## windows' tops at `top`. t: the safe top. Returns {rect, top}.
static func wall_at(t: float, left: float, wide: float) -> Dictionary:
	var q := wide / W   # the picture's points, in the room's
	var top := clampf(t - WALL_UNDER_SAFE, WALL_TOP_MIN, WALL_TOP)
	return {"rect": Rect2(left - WALL_PAD * q, top - (WALL_TOP + WALL_PAD) * q, wide + 2.0 * WALL_PAD * q, (WALL_LOW + WALL_PAD) * q), "top": top}


## How much darker the wall is behind the title, 0 to TITLE_SHADE. title_y: the title's top on the screen; at: wall_at's.
static func title_shade(title_y: float, at: Dictionary) -> float:
	var under: float = (title_y - at.top) * (WALL_LOW + WALL_PAD) / at.rect.size.y
	return TITLE_SHADE * clampf((TITLE_CLEAR - under) / (TITLE_CLEAR - TITLE_ON_FACES), 0.0, 1.0)


## The slot table for a screen: full: its size; top, bottom: its safe zones; pt: one of the phone's own points; all in the
## caller's units. The scale is the screen's width over W, or less where the safe height is too short for the picture from
## the title to its last line. Returns layout()'s table with k, the caller's units a point.
static func layout_for(full: Vector2, top: float, bottom: float, pt: float) -> Dictionary:
	var tall := TABLE_UNDER_TOP + PLAY_FRAME.end.y + MENU_GAP + LINK_ROW_H + (MENU_GAP + VERSION_H if has_version(bottom, full.x, full.y) else LAST_GAP)
	var kk := minf(full.x / W, (full.y - top - bottom) / tall)
	if is_side(full.x, full.y):
		# #80, sideways: what is held to a finger's height in the phone's own points as the rest shrinks is counted at that
		# size: PLAY, then the links' tap areas, whose lower half reaches past their row and the gap under it (#84)
		var rest := tall
		var held := 0.0
		if PLAY_FRAME.size.y * kk < TAP_MIN * pt:
			rest -= PLAY_FRAME.size.y
			held += TAP_MIN * pt
			kk = minf(full.x / W, (full.y - top - bottom - held) / rest)
		if (LINK_ROW_H / 2.0 + LAST_GAP) * kk < TAP_MIN / 2.0 * pt:
			rest -= LINK_ROW_H / 2.0 + LAST_GAP
			held += TAP_MIN / 2.0 * pt
			kk = minf(full.x / W, (full.y - top - bottom - held) / rest)
	var tbl := layout(top / kk, bottom / kk, full.y / kk, full.x / kk, pt / kk)
	tbl["k"] = kk
	return tbl


## A die of DICE at rest on a table whose far edge is at ty: the upright box round it, turned.
static func die_bounds(d: Array, ty: float) -> Rect2:
	var a: float = deg_to_rad(d[3])
	var half: float = d[2] / 2.0 * (absf(cos(a)) + absf(sin(a)))
	return Rect2(d[4] - half, ty + d[5] - half, half * 2.0, half * 2.0)


## One slot of a table, by name ({} if it has none).
static func slot_of(tbl: Dictionary, name: String) -> Dictionary:
	for sl in tbl.slots:
		if sl.name == name:
			return sl
	return {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp = SubViewport.new()
	vp.name = "room_viewport"
	vp.own_world_3d = true          # its own Environment: glow reaches only the room
	vp.gui_disable_input = true
	# A Control that is not rotated has its drawn origin rounded to a whole unit of its parent while this is on (the
	# engine's Control::_update_canvas_item_transform; on by default). The stage is scaled, so a unit here is a point,
	# about 3 pixels: the camera's drift then moved every layer in whole-point jumps. Off for the room's viewport only.
	vp.gui_snap_controls_to_pixels = false
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	stage = Control.new()
	stage.name = "stage"
	vp.add_child(stage)
	view = TextureRect.new()
	view.name = "view"
	view.texture = vp.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	resized.connect(fit)
	fit()


## The owner's switches. Each takes effect at once.
func set_safe(top: float, bottom: float, pt := 0.0) -> void:
	if top != safe_top or bottom != safe_bottom or pt != real_pt:
		safe_top = top
		safe_bottom = bottom
		real_pt = pt
		fit()


func set_hold(v: bool) -> void:
	if v != hold:
		hold = v
		_sync()


func set_active(v: bool) -> void:
	if v != active:
		active = v
		_sync()


func set_glow(v: bool) -> void:
	glow = v
	if vp == null:
		return
	vp.use_hdr_2d = v   # without HDR 2D on this viewport glow does nothing (build/room_blockout/probe_pc.txt)
	if v and env_node == null:
		var env := Environment.new()
		env.background_mode = Environment.BG_CANVAS
		env.glow_enabled = true
		env.glow_intensity = 0.8
		env.glow_hdr_threshold = 1.0
		env_node = WorldEnvironment.new()
		env_node.environment = env
		vp.add_child(env_node)
	elif not v and env_node != null:
		env_node.queue_free()
		env_node = null
	var sm: ShaderMaterial = null
	if v:
		sm = ShaderMaterial.new()
		sm.shader = _shader(SRGB_SHADER)
	view.material = sm
	_apply()
	_sync()


## Builds the slots for this node's size and the safe zones, when either has changed.
var builds := 0   # how many times the room has been built (_build), for the tests


func fit() -> void:
	if vp == null or size.x <= 0.0 or size.y <= 0.0:
		return
	# the room's own pixels: this node's size on the screen (the window's stretch), so the art is not drawn soft
	var px: Vector2 = size * get_viewport().get_stretch_transform().get_scale()
	var key := "%s %s %.3f %.3f %.4f" % [str(size), str(px), safe_top, safe_bottom, real_pt]
	if key == built:
		return
	built = key
	vp.size = Vector2i(maxi(1, int(round(px.x))), maxi(1, int(round(px.y))))
	table = layout_for(size, safe_top, safe_bottom, real_pt if real_pt > 0.0 else size.x / W)
	k = table.k
	stage.scale = Vector2.ONE * (px.x / size.x * k)
	stage.position = Vector2(-float(table.left), 0.0) * stage.scale   # the design's W points in the middle of the screen
	_build()
	_sync()


func _shader(code: String) -> Shader:
	var sh := Shader.new()
	sh.code = code
	return sh


func _mat(code: String, reads_clock := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader(code)
	if reads_clock:
		timed.append(m)
	return m


func _add_mat() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


## A slot's file as a texture (null, with an error, if it is not there: a missing picture must not pass unseen).
func _tex(path: String) -> Texture2D:
	var t: Texture2D = PerfReadout.load_timed(path, "room " + path.get_file().get_basename()) if ResourceLoader.exists(path) else null
	if t == null:
		missing.append(path)
		push_error("room: no picture at %s" % path)
	return t


## The frame size of a file that is a grid (columns, rows) of square frames; a file of another shape is an error, not a
## stretched picture.
func _square_grid(tex: Texture2D, src: String, grid: Vector2i) -> Vector2:
	if tex == null:
		return Vector2.ZERO
	var cell := tex.get_size() / Vector2(grid)
	if absf(cell.x - cell.y) > 0.5:
		missing.append(src)
		push_error("room: %s is not a %d x %d grid of square frames (%s)" % [src, grid.x, grid.y, str(tex.get_size())])
	return cell


func _fill(parent: Control, n: Control, grow := 0.0) -> Control:
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(n)
	n.position = Vector2(-grow, -grow)
	n.size = parent.size + Vector2(grow, grow) * 2.0
	return n


func _picture(parent: Control, tex: Texture2D, flip := false) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.flip_h = flip
	_fill(parent, tr)
	return tr


## The overscan a full-screen slot carries on each side: the camera's travel at its depth.
static func over_of(sl: Dictionary) -> float:
	return DRIFT * float(sl.depth) + SHAKE if sl.full else 0.0


func _build() -> void:
	builds += 1   # Stage 10a: a whole rebuild (a few hundred ms on a PC); tests/table_stage9_11_test.gd counts them
	for c in stage.get_children():
		stage.remove_child(c)
		c.queue_free()
	nodes = {}
	rigs = {}
	marks = {}
	timed = []
	glow_mats = []
	wall_mat = null
	candle_mats = []
	letters = {}
	letter_mats = []
	dice_pics = {}
	flares = []
	missing = []
	dust = null
	var H: float = size.y / k
	var far := ColorRect.new()   # behind everything, past the overscan
	far.color = BACK_COLOR
	far.position = Vector2(table.left, 0.0) - Vector2.ONE * (DRIFT + SHAKE) * 2.0
	far.size = Vector2(size.x / k, H) + Vector2.ONE * (DRIFT + SHAKE) * 4.0
	far.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(far)
	for sl in table.slots:
		if not sl.room:
			continue
		if sl.name == DICE[0][0]:
			throw_dark = ColorRect.new()
			throw_dark.name = "throw_dark"
			throw_dark.color = BACK_COLOR
			throw_dark.position = far.position
			throw_dark.size = far.size
			throw_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			throw_dark.visible = false
			stage.add_child(throw_dark)
			trail = Trail.new()
			trail.name = "throw_trail"
			trail.visible = false
			stage.add_child(trail)
		var rig := Control.new()
		rig.name = "rig_" + sl.name
		rig.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(rig)
		var n := Control.new()
		n.name = sl.name
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.position = sl.rect.position
		n.size = sl.rect.size
		n.set_meta("depth", sl.depth)
		n.set_meta("blend", sl.blend)
		n.set_meta("src", sl.src)
		rig.add_child(n)
		nodes[sl.name] = n
		rigs[sl.name] = rig
		var over: float = over_of(sl)   # past its rect on every side, for the camera's travel
		match sl.kind:
			"back":
				var m := _mat(WALL_SHADER)
				var at := wall_at(safe_top / k, table.left, sl.rect.size.x)
				m.set_shader_parameter("wall", _tex(WALL_PLAIN_ART if plain_wall else sl.src))
				m.set_shader_parameter("windows", 0.0 if plain_wall else 1.0)
				var tr: Rect2 = slot_of(table, "ui_title").rect
				m.set_shader_parameter("title_at", tr.get_center())
				m.set_shader_parameter("title_half", tr.size / 2.0)
				m.set_shader_parameter("shade", 0.0 if plain_wall else title_shade(tr.position.y, at))
				m.set_shader_parameter("spill", _tex(WALL_SPILL_ART))
				m.set_shader_parameter("origin", sl.rect.position - Vector2(over, over))
				m.set_shader_parameter("size_pt", sl.rect.size + Vector2(over, over) * 2.0)
				m.set_shader_parameter("pic_at", at.rect.position)
				m.set_shader_parameter("pic_size", at.rect.size)
				m.set_shader_parameter("left", table.left)
				m.set_shader_parameter("step_pt", sl.rect.size.x / SINS.size())
				m.set_shader_parameter("top", at.top)
				m.set_shader_parameter("table_y", table.table_y)
				m.set_shader_parameter("spill_scale", WALL_SPILL)
				m.set_shader_parameter("c0", table.anchors["wick left"])
				m.set_shader_parameter("c1", table.anchors["wick right"])
				m.set_shader_parameter("dark", BACK_COLOR)
				wall_mat = m
				var art := ColorRect.new()
				art.material = m
				_fill(n, art, over)
			"table":
				# the table's painted top: the file's top row is the lip of its far edge, drawn at the slot's own top (no
				# overscan there: the edge is where it is drawn). It is as wide as the slot with its overscan and keeps the
				# file's shape, so it is never stretched: what of its height the screen does not need hangs below the
				# screen. A file too short to reach the screen's bottom fails test_room. No light is added to it here: the
				# pools are table_light's, over it.
				var tex := _tex(sl.src)
				var art := _picture(n, tex)
				art.name = "picture"
				var wide: float = n.size.x + over * 2.0
				art.position = Vector2(-over, 0.0)
				art.size = Vector2(wide, wide * tex.get_height() / float(tex.get_width()) if tex != null else n.size.y + over)
				table_pic = art
			"lettering":
				# a painted piece: its picture reaches LETTER_BLEED past the slot's rect, and its file has that shape. What a
				# press moves (look) turns about the piece's tap area's center.
				var tex := _tex(sl.src)
				var mask := _tex(sl.src.trim_suffix(".png") + "_mask.png")
				var tap: String = LETTER_TAP.get(sl.name, "")
				var look := Control.new()
				look.name = "look"
				_fill(n, look)
				if tap != "":
					look.pivot_offset = slot_of(table, tap).rect.get_center() - sl.rect.position
				if sl.name == "ui_play_label":
					# Stage 11b: PLAY's button, the kit's gold frame under the word, in what a press moves (so it dips and
					# shrinks with the word) at Play's tap area; drawn before the word, so the word lies on its wood
					var frame := Panel.new()
					frame.name = "frame"
					frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
					Kit.panel(frame, "frame_gold")
					look.add_child(frame)
					var fr: Rect2 = slot_of(table, "ui_play").rect
					frame.position = fr.position - sl.rect.position
					frame.size = fr.size
				var pic := _picture(look, tex)
				pic.name = "picture"
				# #80: PLAY drawn larger than its slot's own size takes its see-through margin with it, or the word is stretched
				var bleed: float = LETTER_BLEED * (sl.rect.size.y / PLAY_LABEL_H if sl.name == "ui_play_label" else 1.0)
				pic.position = -Vector2.ONE * bleed
				pic.size = sl.rect.size + Vector2.ONE * bleed * 2.0
				var lm := _mat(LETTER_SHADER)
				lm.set_shader_parameter("mask", mask)
				lm.set_shader_parameter("size_pt", pic.size)
				lm.set_shader_parameter("c0", table.anchors["wick left"] - sl.rect.position - pic.position)
				lm.set_shader_parameter("c1", table.anchors["wick right"] - sl.rect.position - pic.position)
				lm.set_shader_parameter("glint", GLINT)
				lm.set_shader_parameter("edge_pt", GLINT_EDGE)
				lm.set_shader_parameter("full", PRESS_LIGHT)
				lm.set_shader_parameter("lean", PRESS_WARM)
				lm.set_shader_parameter("warm", CANDLE_WARM)
				lm.set_shader_parameter("shine_band", SHINE_BAND)
				lm.set_shader_parameter("shine_gain", SHINE_LIGHT)
				var link: bool = LABELS.has(sl.name)
				var gain: float = LINK_GAIN[sl.name] if link else (TITLE_GAIN if sl.name == "ui_title" else 1.0)
				# a piece's file has more pixels than the screen draws (a link's and PLAY's about three times, the title's
				# nearly twice): it is drawn with its mipmaps (LINK_GAIN). The shader reads the mask the same way.
				pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				lm.set_shader_parameter("gain", gain)
				if sl.name == "ui_play_label":
					# the shine is measured across the piece's inked width: what of the file is not see-through
					var inked := Rect2(Vector2.ZERO, pic.size)
					var img: Image = tex.get_image() if tex != null else null
					if img != null and not img.is_empty():
						var used: Rect2i = img.get_used_rect()
						if used.size.x > 0:
							inked = Rect2(Vector2(used.position) / Vector2(img.get_size()) * pic.size, Vector2(used.size) / Vector2(img.get_size()) * pic.size)
					lm.set_shader_parameter("shine_left", inked.position.x)
					lm.set_shader_parameter("shine_wide", inked.size.x)
					pic.set_meta("inked", inked)
				pic.material = lm
				letter_mats.append(lm)
				var rule: TextureRect = null
				if link:
					# its rule and ornament, under the word: from the link's anchor and its tap area's top
					rule = TextureRect.new()
					rule.name = "rule"
					rule.texture = _tex(RULE_ART)
					rule.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					rule.stretch_mode = TextureRect.STRETCH_SCALE
					rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
					look.add_child(rule)
					rule.position = Vector2(sl.rect.size.x / 2.0 + LINK_RULE.position.x, LINK_RULE.position.y - LINK_WORD.position.y)
					rule.size = LINK_RULE.size
				letters[sl.name] = {"look": look, "pic": pic, "mat": lm, "rule": rule, "tap": tap, "gain": gain}
			"table_light":
				var m := _mat(TABLE_LIGHT_SHADER)
				m.set_shader_parameter("origin", Vector2(sl.rect.position.x - over, 0.0))
				m.set_shader_parameter("size_pt", sl.rect.size + Vector2(over * 2.0, over))
				m.set_shader_parameter("dice_at", DICE_POOL)
				for i in 2:
					var side: String = ["left", "right"][i]
					var body: Rect2 = slot_of(table, "candle_%s_body" % side).rect
					m.set_shader_parameter("foot%d" % i, Vector2(body.get_center().x, body.end.y - 6.0 - sl.rect.position.y))
				candle_mats.append(m)
				table_mat = m
				var art := ColorRect.new()
				art.material = m
				_fill(n, art, over)
				art.position.y = 0.0
				art.size.y = n.size.y + over
			"master":
				var tex := _tex(sl.src)
				bow_tex = tex
				throw_tex = _tex(MasterThrow.THROW_ART)
				_square_grid(throw_tex, MasterThrow.THROW_ART, MasterThrow.THROW_GRID)
				master_frames = 1
				if tex != null:
					var cell := _square_grid(tex, sl.src, MASTER_GRID)
					master_frames = MASTER_GRID.x * MASTER_GRID.y
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = Rect2(Vector2.ZERO, cell)
					tex = at
				# dimmed, and lit by the candles where they are near
				var mm := _mat(MASTER_SHADER)
				mm.set_shader_parameter("size_pt", sl.rect.size)
				mm.set_shader_parameter("c0", table.anchors["wick left"] - sl.rect.position)
				mm.set_shader_parameter("c1", table.anchors["wick right"] - sl.rect.position)
				mm.set_shader_parameter("dim", MASTER_DIM)
				mm.set_shader_parameter("reach", MASTER_REACH)
				mm.set_shader_parameter("texel_pt", (tex.get_height() if tex != null else 998) / sl.rect.size.y)
				# the light from below: none at his eyes and above, its full at the table's far edge
				mm.set_shader_parameter("rise_from", MARKS["eye socket L"].y / 998.0)
				mm.set_shader_parameter("rise_to", (table.table_y - sl.rect.position.y) / sl.rect.size.y)
				mm.set_shader_parameter("boost", MASTER_BOOST)
				if throw_tex != null:
					mm.set_shader_parameter("next", throw_tex)
					mm.set_shader_parameter("next_px", Vector2.ONE / throw_tex.get_size())
				_picture(n, tex).material = mm
				candle_mats.append(mm)
				master_mat = mm
			"candle_body":
				# its contact shadow on the table: a soft dark ellipse under the base, a little wider than it, drawn
				# before the body so only its rim shows around the foot
				var shade := ColorRect.new()
				shade.name = "shadow"
				var sm := _mat(SHADOW_SHADER)
				sm.set_shader_parameter("strength", CANDLE_SHADOW)
				shade.material = sm
				shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
				n.add_child(shade)
				shade.size = Vector2(sl.rect.size.x * 1.5, sl.rect.size.x * 0.42)
				shade.position = Vector2(sl.rect.size.x / 2.0, sl.rect.size.y - sl.rect.size.x * 0.1) - shade.size / 2.0
				var at := AtlasTexture.new()
				at.atlas = _tex(sl.src)
				at.region = BODY_CUT
				_picture(n, at, sl.name.contains("right"))
			"flame":
				var right: bool = sl.name.contains("right")
				var tr := _picture(n, _tex(sl.src), right)
				tr.material = _add_mat()
				var ck: float = sl.rect.size.x / FLAME_PX.x
				# mirrored, the wick in the file is FLAME_PX.x - FLAME_WICK.x from the left: the picture is set so it sits on the anchor
				tr.position.x = (FLAME_WICK.x - (FLAME_PX.x - FLAME_WICK.x)) * ck if right else 0.0
				n.pivot_offset = FLAME_WICK * ck
			"glow":
				var m := _mat(GLOW_SHADER)
				glow_mats.append(m)
				var art := ColorRect.new()
				art.material = m
				_fill(n, art)
			"die":
				var shade := ColorRect.new()   # its soft shadow on the table, under it and a little toward the player
				shade.name = "shadow"
				shade.material = _mat(SHADOW_SHADER)
				shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
				n.add_child(shade)
				shade.size = sl.rect.size * 1.5
				shade.position = sl.rect.size * Vector2(0.5, 0.57) - shade.size / 2.0
				shade.pivot_offset = shade.size / 2.0
				shade.set_meta("rest", shade.position)
				var pic := _picture(n, _tex(sl.src))
				pic.name = "picture"
				pic.pivot_offset = sl.rect.size / 2.0
				var dm := _mat(DIE_SHADER)   # its light when held down (press_look): warm, and its own color kept
				dm.set_shader_parameter("full", PRESS_LIGHT)
				dm.set_shader_parameter("lean", PRESS_WARM)
				dm.set_shader_parameter("warm", CANDLE_WARM)
				pic.material = dm
				dice_pics[sl.name] = pic
				n.rotation = deg_to_rad(sl.turn)
			"haze_dust":
				var m := _mat(VEIL_SHADER, true)
				m.set_shader_parameter("size_pt", sl.rect.size + Vector2(over, over) * 2.0)
				var art := ColorRect.new()
				art.material = m
				_fill(n, art, over)
				dust = CPUParticles2D.new()
				dust.name = "dust"
				dust.amount = 26
				dust.lifetime = 14.0      # each mote lives 14 s
				dust.preprocess = 14.0
				dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
				dust.emission_rect_extents = sl.rect.size / 2.0
				dust.position = sl.rect.size / 2.0
				dust.direction = Vector2(0.2, -1)
				dust.spread = 25.0
				dust.gravity = Vector2(0, -1.5)
				dust.initial_velocity_min = 2.0
				dust.initial_velocity_max = 5.0
				dust.scale_amount_min = 0.7
				dust.scale_amount_max = 1.4
				dust.color = Color(0.95, 0.88, 0.7, 0.22)
				dust.emitting = false
				n.add_child(dust)
			"empty":
				if sl.blend == "add":
					n.material = _add_mat()
				if sl.name == "fx_room_top":   # the vignette, over everything in the room
					var vm := _mat(VIGNETTE_SHADER)
					var thin: float = W / sl.rect.size.x   # its shape is drawn for W across: stretched to the screen's width
					vm.set_shader_parameter("origin", Vector2(-over * thin, -over))
					vm.set_shader_parameter("size_pt", (sl.rect.size + Vector2(over, over) * 2.0) * Vector2(thin, 1.0))
					vm.set_shader_parameter("tall", H)
					vm.set_shader_parameter("win_foot", VIGNETTE_FROM)
					var art := ColorRect.new()
					art.name = "vignette"
					art.material = vm
					_fill(n, art, over)
				if sl.name == "fx_front" and flare_maker.is_valid():   # over the dice, at their depth: the flares they form in
					for d in DICE:
						var fl: Control = flare_maker.call(HAND_DIE_PT)
						fl.visible = false
						n.add_child(fl)
						flares.append(fl)
		n.scale = Vector2.ONE * float(sl.zoom)
		if sl.pivot == "center":
			n.pivot_offset = sl.rect.size / 2.0
		elif sl.pivot.begins_with("top center"):
			n.pivot_offset = Vector2(sl.rect.size.x / 2.0, 0)
		elif sl.pivot == "bottom center":
			n.pivot_offset = Vector2(sl.rect.size.x / 2.0, sl.rect.size.y)
	# the anchors: each a node on the thing it belongs to, so it moves with it (the links' are the menu's, not the room's)
	for name in table.anchors:
		var on := "master"
		if name.begins_with("link "):
			continue
		if name == "chandelier hang":
			on = "chandelier"
		elif name.begins_with("wick "):
			on = "candle_%s_flame" % name.get_slice(" ", 1)
		elif name.begins_with("dice "):
			on = name.replace(" ", "_")
		var mk := Control.new()
		mk.name = "anchor_" + name.replace(" ", "_")
		mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mk.position = table.anchors[name] - nodes[on].position
		# a die's anchor is on its picture (its center), so it follows the die when it moves
		(dice_pics[on] if dice_pics.has(on) else nodes[on]).add_child(mk)
		marks[name] = mk
	_apply()


## Starts or stops the clock, the drawing and the dust to match hold and active.
func _sync() -> void:
	if vp == null:
		return
	var was := running
	var stopped := false   # a conjure or a throw under way is cut short here
	running = active and not hold and is_inside_tree()
	if not active:
		pressed = {}
	if hold or not active:
		# off screen, the bow keeps its place and carries on from it when shown again; held, it is on frame 0
		bow_carry = 0.0 if hold else bow_pos()
		clock = 0.0
		stopped = conjure_at >= 0.0 or push_at >= 0.0
		conjure_at = -1.0
		push_at = -1.0
		trauma = 0.0
		fade_at = -1.0
		bow_at = -1.0     # held: frame 0; the bowing starts again when the clock runs
		if enter_at >= 0.0:
			enter_at = -1.0   # cut short: it does not start again
		for name in pressed:
			pressed[name].off_at = -1.0   # the clock is back at zero: what was let go is at rest
	if active and enter_at == -2.0:
		# the first showing: the entrance, with motion on; held, it is used up all the same (the held frame is the settled one)
		if running:
			enter_at = clock
			bow_at = clock + BOW_AT
			bow_carry = 0.0   # the entrance's bow starts on frame 0
			shine0 = clock + ENTER_S
		else:
			enter_at = -1.0
	elif running and not was:
		_idle_from(clock)   # shown again, or motion back on: no entrance
	if active:
		if fade_due and running and enter_at < 0.0:
			fade_at = clock
		fade_due = false
	_apply()
	set_process(running)
	if dust != null:
		dust.emitting = running   # stopped outright with the clock: no mote is drawn
		dust.visible = running
	if running:
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	elif active:
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE   # a still room is drawn once, and again when something changes
	else:
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if stopped:
		cut.emit()


func _process(delta: float) -> void:
	if not running:
		return
	var before := clock
	clock += delta
	trauma = maxf(0.0, trauma - delta * 1.5)
	if conjure_at >= 0.0 and push_at < 0.0 and clock >= conjure_at + RELEASE_S:
		push_at = conjure_at + RELEASE_S   # the moment itself, not this frame's clock: a late frame does not lengthen it
	_cues(before, clock)
	if enter_at >= 0.0 and clock - enter_at >= ENTER_S:
		enter_at = -1.0
	_apply()
	if push_at >= 0.0 and clock - push_at >= PUSH_S:
		pushed.emit()


## The sound whose moment lies between two readings of the clock: the dice thrown (Play). The menu has no other dice
## sound (Stage 11a: the dice are still until Play).
func _cues(before: float, now: float) -> void:
	if push_at >= 0.0 and before < push_at and push_at <= now:
		cue.emit("dice_roll", 0.0)


## The idle counted from a moment with no entrance before it: the shine a whole IDLE_S later.
func _idle_from(at: float) -> void:
	enter_at = -1.0
	if bow_at < 0.0 or bow_at > at:
		bow_at = at   # bowing from now, if it had not started (an entrance skipped before BOW_AT, or the clock just started)
	shine0 = at + IDLE_S


## Is the entrance playing?
func entering() -> bool:
	return enter_at >= 0.0


## A touch anywhere (the owner calls this on every touch down): the entrance, if it is playing, is at its end at once
## (lights full, the Master bowing, the dice up, the lettering there), and skipped is emitted.
func touched() -> void:
	if running and enter_at >= 0.0:
		_idle_from(clock)
		_apply()
		skipped.emit()


## The Master's frame now: frame 0 until the bowing starts, then bow_fps frames a second round the loop, read from the
## bow's position.
func master_frame() -> int:
	if master_frames <= 1:
		return 0
	return int(bow_pos() * bow_fps) % master_frames


## Seconds into his conjure and throw now (-1: none). A throw marked without a conjure (the evidence tool sets push_at) is
## taken as one whose release is at push_at.
func throw_age() -> float:
	if conjure_at >= 0.0:
		return clock - conjure_at
	return clock - push_at + RELEASE_S if push_at >= 0.0 else -1.0


## His conjure-and-throw frame now (-1: he bows). The last one stays until the room is left.
func throw_frame() -> int:
	var age := throw_age()
	return mini(int(age * BOW_FPS + 0.0001), MasterThrow.SOURCE_FRAMES.size() - 1) if age >= 0.0 else -1


## The bow's position now, seconds of bowing: what it carried, plus the clock since bow_at while it is not paused.
func bow_pos() -> float:
	if bow_paused or bow_at < 0.0 or clock < bow_at:
		return bow_carry
	return bow_carry + clock - bow_at


## The bow is paused at another room's place (the Sin pick's room takes the home room's frame, so the Master shown
## behind the Sin pick is held where he was).
func hold_bow_at(pos: float) -> void:
	bow_paused = true
	bow_carry = maxf(pos, 0.0)
	_apply()
	_redraw()


## Stage 12j: the room is shown again from a match (Return to main menu and the other ways back): no entrance. Not yet
## shown, the entrance is used up before it starts (enter_at -1, so the first showing is the idle, _sync); playing, it is
## at its end at once. The app's first showing never calls this, so the launch keeps the entrance.
func no_entrance() -> void:
	if enter_at == -2.0:
		enter_at = -1.0
	else:
		end_entrance()


## The entrance is at its end at once (Play does this before the throw: the dice never fly from where they have not
## rolled to).
func end_entrance() -> void:
	if enter_at >= 0.0:
		_idle_from(clock)
		_apply()


static func _sine(u: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(u, 0.0, 1.0))


## How far the clock is through a stretch [from, to]: 0 to 1.
static func _span(t: float, stretch: Array) -> float:
	return clampf((t - stretch[0]) / (stretch[1] - stretch[0]), 0.0, 1.0)


## The entrance's values now. flame: each flame's size (0 to 1, with its overshoot); lit: each candle's light (its glow,
## its pool, its light on the Master, and its body); master: his own light; ambient: the table's surface and the haze
## and dust (the two flames together); glass: the stained glass; pool: the old dice pool's rise (no longer
## shown since #59, _apply); text, play: the lettering. All 1
## when no entrance is playing.
func enter_now() -> Dictionary:
	if enter_at < 0.0:
		return {"flame": [1.0, 1.0], "lit": [1.0, 1.0], "master": 1.0, "ambient": 1.0, "glass": 1.0, "pool": 1.0, "text": 1.0, "play": 1.0}
	var e := clock - enter_at
	var flame := []
	var lit := []
	for i in 2:
		var x: float = _span(e, ENTER_FLAMES[i]) - 1.0
		var g: float = 1.0 + (FLAME_OVER + 1.0) * x * x * x + FLAME_OVER * x * x if x > -1.0 else 0.0   # unlit: exactly nothing
		flame.append(maxf(g, 0.0))
		lit.append(clampf(g, 0.0, 1.0))
	return {"flame": flame, "lit": lit, "master": _sine(_span(e, ENTER_MASTER)),
		"ambient": (lit[0] + lit[1]) / 2.0, "glass": _sine(_span(e, ENTER_GLASS)),
		"pool": _sine(_span(e, [DICE_AT, DICE_IN])),
		"text": _sine(_span(e, ENTER_TEXT)), "play": _sine(_span(e, ENTER_PLAY))}


## The title fading out in the throw: 1 to 0 from TEXT_OUT_AT to its end.
func _text_out() -> float:
	if push_at < 0.0:
		return 1.0
	return 1.0 - _sine(_span(clock - push_at, [TEXT_OUT_AT, PUSH_S]))


## PLAY, the links and the version fading out as the conjure starts: 1 to 0 over MENU_OUT.
func _menu_out() -> float:
	var age := throw_age()
	return 1.0 - _sine(_span(age, MENU_OUT)) if age >= 0.0 else 1.0


## The menu is shown again (the owner says so, not at the app's first showing): the lettering fades in over MENU_IN.
## While hold is set, or in the entrance, it is there at once. The owner may say so before or after it shows the room.
func letters_in() -> void:
	if running:
		if enter_at < 0.0:
			fade_at = clock
			_apply()
	else:
		fade_due = true   # the room is not on screen yet: taken up as it starts to run (_sync), dropped if it is held then


## That fade now, 0 to 1 (1: none).
func _menu_fade() -> float:
	if fade_at < 0.0 or hold:
		return 1.0
	return _sine(_span(clock - fade_at, MENU_IN))


## How much of the title shows now (0 to 1): the entrance's fade, the throw's fade, and the fade of a
## menu shown again.
func text_alpha() -> float:
	return float(enter_now().text) * _text_out() * _menu_fade()


## ... and of the links and the version (the owner's line).
func links_alpha() -> float:
	return float(enter_now().text) * _menu_out() * _menu_fade()


## ... and of "PLAY".
func play_alpha() -> float:
	return float(enter_now().play) * _menu_out() * _menu_fade()


## A link's piece is on (it can be tapped) or off: off, it is dimmed and has no rule and ornament. name: its slot (LABELS).
func set_link(name: String, on: bool) -> void:
	if links_off.has(name) == on:
		if on:
			links_off.erase(name)
		else:
			links_off[name] = true
		_apply()
		_redraw()


## Where the shine's middle is on "PLAY" now, in the word's widths from its left edge (it starts and ends half a band
## outside the word); -1 while there is none.
func shine_pos() -> float:
	if not running or clock < shine0:
		return -1.0
	var u: float = fmod(clock - shine0, IDLE_S) / SHINE_S
	return -SHINE_BAND / 2.0 + (1.0 + SHINE_BAND) * u if u < 1.0 else -1.0


## The middle of the three dice at rest.
func dice_mid() -> Vector2:
	var box: Rect2 = slot_of(table, DICE[0][0]).rect
	for d in DICE:
		box = box.merge(slot_of(table, d[0]).rect)
	return box.get_center()


## Where the throw carries the dice's middle: the screen's middle.
func throw_to() -> Vector2:
	return Vector2(W / 2.0, size.y / k / 2.0)


## A shake of the room (0 to 1): nothing happens while the clock is held.
func shake(amount := 1.0) -> void:
	if running:
		trauma = minf(1.0, trauma + amount)


## Play was tapped: the Master conjures the dice and throws them (RELEASE_S), the camera pushes in with their flight
## (PUSH_S), then pushed is emitted. The owner asks only while running.
func push_in() -> void:
	if running and conjure_at < 0.0:
		if flares.is_empty():
			push_error("room: Play with no flares for the dice to form in (flare_maker)")
		end_entrance()
		conjure_at = clock


func end_push() -> void:
	conjure_at = -1.0
	push_at = -1.0
	_apply()


## A tappable thing is held down (on) or let go: its look changes at once (the owner calls this on touch down, on
## release, and when the finger slides off or back on). name: its slot (ui_play, or a link's).
func press(name: String, on: bool) -> void:
	if bool(pressed.get(name, {}).get("on", false)) == on:
		return
	pressed[name] = {"on": on, "off_at": clock if running else -1.0}
	_apply()
	_redraw()


## Every press is let go, at rest at once (the owner rebuilt what was held).
func press_clear() -> void:
	if pressed.is_empty():
		return
	pressed = {}
	_apply()
	_redraw()


## How far a thing is pressed now, 1 (held) to 0 (at rest).
func press_amount(name: String) -> float:
	var p: Dictionary = pressed.get(name, {})
	if p.is_empty():
		return 0.0
	if p.on:
		return 1.0
	if not running or p.off_at < 0.0:
		return 0.0
	var u: float = clampf((clock - p.off_at) / PRESS_BACK_S, 0.0, 1.0)
	return pow(1.0 - u, 3.0)   # ease-out


## A thing's pressed look now: {dip: points down, scale, light: 1 is its own}. While hold is set, the brighter look only.
func press_look(name: String) -> Dictionary:
	var a := press_amount(name)
	if hold:
		return {"dip": 0.0, "scale": 1.0, "light": 1.0 + (PRESS_LIGHT - 1.0) * a}
	return {"dip": PRESS_DIP * a, "scale": 1.0 + (PRESS_SCALE - 1.0) * a, "light": 1.0 + (PRESS_LIGHT - 1.0) * a}


## A held room is drawn once: after a change that is not the clock's, it is drawn once more.
func _redraw() -> void:
	if vp != null and active and not running:
		redraws += 1
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE


## The camera's drift at time t, points at depth 1.
static func _cam_at(t: float) -> Vector2:
	return Vector2(DRIFT * sin(TAU * t / DRIFT_X_S), DRIFT * sin(TAU * t / DRIFT_Y_S))


## The Master's pose at time t: {turn: radians, scale: his breath, rise: points up}, about his bottom center.
static func _master_pose(t: float) -> Dictionary:
	return {"turn": deg_to_rad(SWAY * sin(TAU * t / SWAY_S)), "scale": Vector2(1.0, 1.0 + BREATH * (0.5 - 0.5 * cos(TAU * t / BREATH_S))),
		"rise": RISE * (0.5 - 0.5 * cos(TAU * t / RISE_S))}


## The middle of his palm at time t on one of his throw frames, in the room's points, before the push-in and any shake:
## it goes with his sway, breath and rise, and with the camera's drift at his depth.
func hand_at(t: float, frame: int) -> Vector2:
	var sl: Dictionary = slot_of(table, "master")
	var foot := Vector2(sl.rect.size.x / 2.0, sl.rect.size.y)
	var p: Vector2 = MasterThrow.HAND[clampi(frame, 0, MasterThrow.HAND.size() - 1)] * sl.rect.size.x / MasterThrow.FRAME_PX
	var pose := _master_pose(t)
	return sl.rect.position + foot - Vector2(0.0, pose.rise) + ((p - foot) * Vector2(pose.scale)).rotated(pose.turn) + _cam_at(t) * float(sl.depth)


## How far the dice have formed in his palm, 0 to 1 (0 before FORM_AT, 1 from the release).
func formed() -> float:
	var age := throw_age()
	return _span(age, [FORM_AT, RELEASE_S]) if age >= 0.0 else 0.0


## A die now, about its rest: {offset: its picture, points in the room; turn: degrees; scale: Vector2; light; alpha;
## shade_a: its table shadow's strength}. i: its place in DICE. At rest it does not move (Stage 11a). After Play the three
## stand about his palm as they do in DICE, small (HAND_DIE_PT), then fly from there to throw_to, growing, with one turn.
func die_pose(i: int) -> Dictionary:
	var age := throw_age()
	if age < 0.0:
		return {"offset": Vector2.ZERO, "turn": 0.0, "scale": Vector2.ONE, "light": 1.0, "alpha": 1.0, "shade_a": 1.0}
	var v: float = clampf((clock - push_at) / PUSH_S, 0.0, 1.0) if push_at >= 0.0 else 0.0
	var f := _flight(i, v)
	var c: Vector2 = slot_of(table, DICE[i][0]).rect.get_center()
	return {"offset": f.at - c, "turn": 360.0 * THROW_TURNS * v, "scale": Vector2.ONE * f.scale, "light": 1.0 - smoothstep(THROW_GONE, 1.0, v),
		"alpha": smoothstep(0.0, FORM_PART, formed()), "shade_a": 0.0}


## Where a die is at this share of the throw, points in the room, and its picture's scale. It grows by the same factor in
## every equal stretch of time, as a thing coming straight at the viewer seems to.
func _flight(i: int, v: float) -> Dictionary:
	var c: Vector2 = slot_of(table, DICE[i][0]).rect.get_center()
	var small: float = HAND_DIE_PT / float(DICE[i][2])
	var from: Vector2 = hand_at(push_at, MasterThrow.RELEASE) if push_at >= 0.0 else hand_at(clock, throw_frame())
	var z: float = small * pow(THROW_SCALE / small, v)
	var mid: Vector2 = from.lerp(throw_to(), 1.0 - pow(1.0 - v, 2.0))
	return {"at": mid + (c - dice_mid()) * z, "scale": z}


## A flame at the clock: [turn in degrees, taller by, brightness]. The slow waver (7.3, 11.9, 17.1 s) and a small quick
## flicker of periods that share no multiple, so it does not repeat; each candle has its own. All zero at clock zero.
func flame_at(i: int, t: float) -> Array:
	var sgn: float = 1.0 if i == 0 else -1.0
	var waver: float = sgn * (1.6 * sin(TAU * t / 7.3) + 1.1 * sin(TAU * t / 11.9) + 0.8 * sin(TAU * t / 17.1))
	var fl: float = flicker(i, t)
	return [waver + 1.2 * fl, 0.04 * fl, 0.08 * fl]


## A candle's flicker at time t, from -1 to 1 (0 at rest): the room's flames.
static func flicker(i: int, t: float) -> float:
	var q: Array = [0.83, 0.31, 1.37] if i == 0 else [0.71, 0.37, 1.19]
	return 0.5 * sin(TAU * t / q[0]) + 0.3 * sin(TAU * t / q[1]) + 0.2 * sin(TAU * t / q[2])


## Each window's light at time t, 1 at rest: WALL_SWING each way. While the room is held (Reduce Motion) every one is at rest.
func window_light(t: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in SINS.size():
		out.append(1.0 + WALL_SWING * flicker(i + 2, t * WALL_PACE + WALL_APART * i) if running else 1.0)
	return out


## Frame i of a file that is a grid of frames, in its pixels.
static func _frame_rect(tex: Texture2D, grid: Vector2i, i: int) -> Rect2:
	var cell := tex.get_size() / Vector2(grid)
	return Rect2(Vector2(i % grid.x, floori(i / float(grid.x))) * cell, cell)


## Puts everything where the clock says: the camera on every slot, the Master, the flames, and the clock in the shaders.
func _apply() -> void:
	if nodes.is_empty():
		applied.emit()   # not built yet: the owner's lettering still follows the clock and the entrance
		return
	var t := clock
	var en := enter_now()
	# the camera: the drift moves a slot by its depth (the table, depth 0, not at all); the push-in grows it by 1 minus
	# its depth about the screen's center (the table most, the back wall not at all); a shake moves every slot alike
	cam = _cam_at(t)
	jolt = SHAKE * trauma * trauma * Vector2(sin(t * 47.0), sin(t * 61.0 + 1.3))
	var u: float = clampf((t - push_at) / PUSH_S, 0.0, 1.0) if push_at >= 0.0 else 0.0
	push = u * u * (3.0 - 2.0 * u)
	var c := Vector2(W / 2.0, size.y / k / 2.0)
	for name in rigs:
		var d: float = nodes[name].get_meta("depth")
		var z: float = 1.0 + PUSH * push * (1.0 - d)
		rigs[name].scale = Vector2(z, z)
		rigs[name].position = c * (1.0 - z) + cam * d + jolt
	for m in timed:
		m.set_shader_parameter("t", t)
	var ms: Control = nodes.master
	var rest: Rect2 = slot_of(table, "master").rect
	var him := _master_pose(t)
	ms.rotation = him.turn
	ms.scale = him.scale
	ms.position.y = rest.position.y - float(him.rise)
	if master_frames > 1:
		# his picture: bowing; on Play the bowing frame goes over into the throw's frames (blend), then they play alone
		var at: AtlasTexture = ms.get_child(0).texture
		var tf: int = throw_frame() if throw_tex != null else -1
		var blend: float = _span(throw_age(), [0.0, BLEND_S]) if tf >= 0 else 0.0
		var alone: bool = blend >= 1.0
		at.atlas = throw_tex if alone else bow_tex
		at.region = _frame_rect(at.atlas, MasterThrow.THROW_GRID if alone else MASTER_GRID, tf if alone else master_frame())
		var sheet: Vector2 = at.atlas.get_size()
		master_mat.set_shader_parameter("cell", Vector4(at.region.position.x / sheet.x, at.region.position.y / sheet.y, at.region.size.x / sheet.x, at.region.size.y / sheet.y))
		if tf >= 0 and not alone:
			var next := _frame_rect(throw_tex, MasterThrow.THROW_GRID, tf)
			var file: Vector2 = throw_tex.get_size()
			master_mat.set_shader_parameter("next_cell", Vector4(next.position.x / file.x, next.position.y / file.y, next.size.x / file.x, next.size.y / file.y))
		master_mat.set_shader_parameter("blend", 0.0 if alone else blend)
	var energy: float = 1.6 if glow else 1.0   # over 1 only in HDR: what glow picks up
	for i in 2:
		var side: String = ["left", "right"][i]
		var f := flame_at(i, t)
		var fn: Control = nodes["candle_%s_flame" % side]
		fn.rotation = deg_to_rad(f[0])
		fn.scale = Vector2(1.0, 1.0 + f[1]) * float(en.flame[i])   # in the entrance it grows from the wick (its pivot)
		fn.modulate = Color(energy, energy, energy, 1.0) * (1.0 + f[2])
		fn.modulate.a = 1.0
		glow_mats[i].set_shader_parameter("level", (1.0 + f[2] * 2.0) * energy * float(en.lit[i]))
		for cm in candle_mats + letter_mats:
			cm.set_shader_parameter("level%d" % i, (1.0 + f[2] * 2.0) * float(en.lit[i]))
		var body_light: float = en.lit[i]
		nodes["candle_%s_body" % side].modulate = Color(body_light, body_light, body_light, 1.0)
	# the entrance's other lights: the Master's own, the dice's pool, the table's surface, the haze and dust
	var amb: float = en.ambient
	if master_mat != null:
		master_mat.set_shader_parameter("own", float(en.master))
	# no dice pool on the table, at rest or in the entrance (#59)
	if table_mat != null:
		table_mat.set_shader_parameter("dice_on", 0.0)
	if table_pic != null:
		table_pic.modulate = Color(amb, amb, amb, 1.0)   # out of the dark with the flames; at rest the file's own colors
	nodes.haze_dust.modulate.a = amb
	if wall_mat != null:
		wall_mat.set_shader_parameter("shown", float(en.glass))
		wall_mat.set_shader_parameter("level", window_light(t))
	# the dice: each picture about its rest (its slot node keeps its rect and rest turn). A die is not drawn at all until
	# it forms in the Master's palm (#59; its light at 0 would be a black die, not none), at its full light
	var form := formed()
	var showing := form > 0.0
	for i in DICE.size():
		var pic: Control = dice_pics.get(DICE[i][0])
		if pic == null:
			continue
		nodes[DICE[i][0]].visible = showing
		var pose := die_pose(i)
		var back: float = -deg_to_rad(DICE[i][3])   # the slot node is turned: the offsets are the room's
		pic.position = Vector2(pose.offset).rotated(back)
		pic.rotation = deg_to_rad(pose.turn)
		pic.scale = pose.scale
		pic.material.set_shader_parameter("light", float(pose.light))   # not modulate: a plain multiply clips the channels unevenly (DIE_SHADER)
		pic.material.set_shader_parameter("alpha", float(pose.alpha))
		nodes[DICE[i][0]].get_child(0).modulate.a = pose.shade_a   # its shadow on the table: none in his hand or in the air
		if i < flares.size():
			var fl: Control = flares[i]
			fl.visible = showing and form < 1.0
			if fl.visible:
				fl.position = slot_of(table, DICE[i][0]).rect.get_center() + Vector2(pose.offset) - fl.core.get_center()
				fl.t = form
	# the throw's dark, over all but the dice, and the warm light behind them
	var dark: float = smoothstep(THROW_DARK[0], THROW_DARK[1], u)
	throw_dark.visible = dark > 0.0
	throw_dark.modulate.a = dark
	nodes.haze_dust.modulate.a = amb * (1.0 - dark)
	trail.visible = u > 0.0
	if trail.visible:
		trail.spots = []
		for i in DICE.size():
			for n in range(THROW_TRAIL, 0, -1):
				var back_v: float = u - n * THROW_TRAIL_GAP
				if back_v >= 0.0:
					var f := _flight(i, back_v)
					trail.spots.append([f.at, float(DICE[i][2]) * f.scale * 1.25, (1.0 - float(n) / (THROW_TRAIL + 1)) * (1.0 - smoothstep(THROW_GONE, 1.0, u))])
		trail.queue_redraw()
	# the lettering: the press (the piece dips, shrinks about its tap area's center and is brighter), a link's off state,
	# the entrance's and the throw's fades, and the shine on "PLAY"
	var text_a := text_alpha()
	var links_a := links_alpha()
	for name in letters:
		var lt: Dictionary = letters[name]
		var look := {"dip": 0.0, "scale": 1.0, "light": 1.0} if lt.tap == "" else press_look(lt.tap)
		lt.look.scale = Vector2.ONE * float(look.scale)
		lt.look.position = Vector2(0.0, look.dip)
		var off: bool = links_off.has(name)
		var m: ShaderMaterial = lt.mat
		m.set_shader_parameter("light", float(look.light))
		m.set_shader_parameter("dim", LINK_OFF_DIM if off else 1.0)
		m.set_shader_parameter("alpha", play_alpha() if name == "ui_play_label" else (links_a if lt.rule != null else text_a))
		if name == "ui_play_label":
			m.set_shader_parameter("shine_at", shine_pos())
			# the frame: the kit's pressed look (15% darker, Kit.PRESSED) as the press goes in, and the word's fades
			var fp: float = lerpf(1.0, Kit.PRESSED, press_amount(lt.tap))
			lt.look.get_node("frame").modulate = Color(fp, fp, fp, play_alpha())
		if lt.rule != null:
			var rl: float = RULE_TINT * float(look.light)   # under 1 when held too: a plain multiply never clips it
			lt.rule.visible = not off
			lt.rule.modulate = Color(rl, rl, rl, links_a)
	applied.emit()


## Where an anchor is now, in this node's units (the room's own, from its top-left).
func anchor_at(name: String) -> Vector2:
	if not marks.has(name):
		return Vector2.ZERO
	return marks[name].get_global_transform() * Vector2.ZERO / stage.scale.x * k


## The dice's warm light behind them in the throw. spots: [place, reach, strength], farthest first.
class Trail extends Control:
	var spots: Array = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		material = CanvasItemMaterial.new()
		material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	func _draw() -> void:
		for q in spots:
			SoftLight.glow(self, q[0], q[1], Color(1.0, 0.62, 0.28, 0.20 * float(q[2])))

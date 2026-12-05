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
## - layout(t, b, H) is the one slot table: every number is points of a 393-wide screen, scaled by width. The arcade and
##   the title hang from the safe top; the table, the Master, the candles, the dice and everything tapped stand on the
##   safe bottom. Every room slot is built as a node of that name at that rect, with its depth and blend as meta; a
##   slot's picture is swapped by replacing its file (the path is in the table).
## - The table is the fixed plane (depth 0), where the player sits; the back wall is depth 1. One camera moves every
##   slot: the drift by its depth, the push-in on Play by 1 minus its depth (the table grows most), a shake the same at
##   every depth. Full-screen slots carry overscan for that travel.
## - The light is drawn here, over the one light that is painted: the Master's picture has candle light from below
##   painted in (Ben, 2026-12-01), and MASTER_SHADER's light sits on top of it. The arcade is dim and each window sinks to black toward its
##   lower end; the Master is dimmed and lit warm where a candle is near; three warm pools lie on the table, the dice's the
##   strongest; a soft shadow under each die; a vignette over all. The candles' pools and the light on the Master follow
##   the flames; the dice's pool is steady.
## - One clock (clock) feeds every shader and motion function: no tweens, no shader TIME. While hold is set (Reduce Motion,
##   TableScreen.still, headless) it stays at zero, where every slot sits exactly at its rect, and the dust is stopped.
## - Press feedback (press, press_look): a tappable thing held down dips, shrinks and is brighter, at once; let go, it is
##   back at rest in PRESS_BACK_S. The room keeps this for all four tappable things: the dice and the lettering are both
##   drawn here, from the same clock (the owner's version line follows on applied). While hold is set it is the brighter look
##   only, and the room asks for one new draw (a held room is drawn once).
## - A die's slot node stays at its rect and rest turn; what moves is its picture (dice_pics), about its own center.
## - Motion (Ben, 2026-11-30; the timings are build/table_blockout/paper_round.md's, "Timing of every motion"), all of it
##   a function of the clock and a start mark: the entrance (enter_at: once, at the first showing; used up even when the
##   room is held, so it never plays again and a held frame is the settled one), the idle (one die rocks, the shine
##   crosses "PLAY", and once after RATTLE_AFTER without a touch all three dice rattle), and the throw on Play (push_at:
##   the dice lift and fly up the screen as the camera pushes in). The Master bows (from BOW_AT in the entrance, else
##   from when the clock starts; master_frame), sways and breathes, and the flames, their
##   glows and pools and their light on him go on as before; nothing on the table itself moves but the dice. The room
##   only says when a sound is due (cue); the owner plays it. While hold is set none of this happens.
## - Held with sounds (sounds, the owner sets it for Reduce Motion; Ben, 2026-12-01: "Reduce Motion should only remove
##   movement, never sound or haptics", and "Yes, play them" for the entrance's and the rattle's sounds): nothing moves
##   and the clock stays at zero, but the sounds of the entrance and of the idle rattle are still due at their own
##   moments, counted on a clock of their own (sound_clock, _quiet). Not while still or headless: no time passes there.
extends Control

signal pushed   # the push-in on Play has ended
signal applied  # everything is where the clock says: the owner sets its lettering from the same values
signal cue(sound: String, db: float)   # a sound is due now: the dice rolling in, landing, rattling or thrown
signal skipped  # a touch ended the entrance (shown, or only heard): the owner stops its sounds that are still playing

const SINS := ["envy", "gluttony", "greed", "pride", "wrath", "sloth", "lust"]   # the back wall, left to right
const ART := "res://assets/art/room/"
const SIN_ART := "res://assets/art/runtime/sins/%s.png"
## The Master bowing (Ben, 2026-12-01): a 24-frame loop holding one bow cycle, out and back, a MASTER_GRID grid of square
## frames in one file (the frames of the relit picture, SpriteCook 2d872987, their outline taken in by one pixel). A grid,
## not a strip: 24 frames of 640 px side by side are 15,360 px wide, over the 8,192 px a texture may be on older iPhones' GPUs.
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
const PUSH_S := 0.4        # ... and how long it takes
const SWAY := 0.6          # the Master: degrees each way, about his bottom center (under the table)
const SWAY_S := 12.0
const BREATH := 0.015      # ... taller by this much
const BREATH_S := 8.0
const RISE := 6.0          # ... and up by this many points
const RISE_S := 16.0
const WINDOW_S := [9.0, 11.7, 10.3, 13.0, 9.7, 12.3, 11.0]   # each window's backing: seconds a brightness cycle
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
## The candles: center x, height, and how far below the table's far edge the foot stands. The right one is smaller and
## stands further onto the table: its flame is below the Master's fiddle hand and right of his wrist.
const CANDLES := {"left": [52.0, 190.0, 30.0], "right": [356.0, 145.0, 46.0]}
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
const LINK_PT := 13.0      # the three links' words
const LINK_WORD := Rect2(0, 4, 0, 20)     # a link's word in its tap area: from its top, and its height (centered on the anchor's x)
const LINK_RULE := Rect2(-36, 25, 72, 72.0 * 109.0 / 464.0)   # ... and its rule and ornament (divider_fleur.png, 464 x 109), from the anchor's x and the tap area's top
## The three links' tap areas: their left edges and the right end, and each word's center. A tap area runs from the
## middle of one gap between the words to the middle of the next (the words in Cinzel Bold 13 pt with the same gap
## between them; measured by build/room_tools/blockout_table.py, which made the sheet).
const LINK_EDGES := [16.0, 135.887, 270.462, 377.0]
const LINK_MID := [64.45, 203.175, 335.225]
## A build without Test notes (TableScreen.test_notes off: the released game; Ben, 2026-11-30): HOW TO PLAY and LAST
## MATCH sit centered as a pair, the same gap between the words, each tap area half a gap past its word on the outside.
## Which of the two a build has is decided once, by that switch: it is never changed while the app runs.
const PAIR_EDGES := [57.775, 200.65, 335.225]
const PAIR_MID := [129.213, 267.938]
const LINKS := ["ui_how_to_play", "ui_last_match_log", "ui_test_notes"]
## The painted lettering (Ben, 2026-11-30: "A, gilded"; build/table_blockout/lettering_paper.md, section 2). Each piece
## is a room slot whose file is assets/art/room/<slot>.png, with its letter faces in <slot>_mask.png (white on black, the
## same canvas). The picture reaches LETTER_BLEED past the slot's rect on every side, and the file has that shape, so a
## piece's outline has room and a piece is swapped by replacing its two files (build/room_tools/lettering_slots.py made
## these from the options sheet's pieces: the painted letters as wide as the Cinzel Bold letters they replaced, the same
## center).
const LETTER_BLEED := 8.0
const LABELS := ["ui_how_to_play_label", "ui_last_match_label", "ui_test_notes_label"]   # the links' pieces, in LINKS' order
const LINK_LABEL_W := 104.0   # a link's piece: this wide, centered on the link's anchor, LINK_WORD's rows of its tap area
## What a press on a tap area moves: the piece under it (the title is not tapped).
const LETTER_TAP := {"ui_play_label": "ui_play", "ui_how_to_play_label": "ui_how_to_play", "ui_last_match_label": "ui_last_match_log", "ui_test_notes_label": "ui_test_notes"}
## The title's depth: with the arcade it hangs in front of, so it does not slide against the windows and the push-in on
## Play (which grows what is near) leaves it be, as it left the live title. It is drawn behind the Master.
const TITLE_DEPTH := 1.0
const RULE_ART := "res://assets/art/ui/divider_fleur.png"   # under each link that is on: a thin rule with a fleur
const RULE_TINT := 0.75      # ... at this much of the picture's own light
## Each link's gain (LETTER_SHADER's: every pixel raised by the headroom rule), set by measurement so that the three
## are as light as each other on the screen. Ben's marks, 2026-12-01: every live link 6.0 : 1 or more against the mean
## under it, the three within 5% of each other in face brightness, no link's gain above LINK_GAIN_MOST, and each link's
## faces 12% or more brighter when held (more gain leaves a link less room for the press). The numbers are drawn ones:
## tools/room_shots.gd with build/room_tools/menu_contrast.py (contrast.txt) and pressed_letters.py, at the three
## supported sizes and 430 x 932, in a build with Test notes and in one without. A new link piece or a new table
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
##   imported with mipmaps, and tests/table_test.gd fails if one is not.
const LINK_GAIN := {"ui_how_to_play_label": 1.0, "ui_last_match_label": 1.05, "ui_test_notes_label": 1.07}
const LINK_GAIN_MOST := 1.3
## The title's own gain, by the same rule (Ben, 2026-12-01: "a brightness gain for the title only in the lettering shader
## to reach 4.5 : 1"). The title is worn gold leaf (t3 of the art pass), darker than the first title: at its file's own
## light it is 4.1 : 1 against the mean under it. This is the lowest gain, in steps of 0.01, at which menu_contrast.py
## says the title is 4.5 : 1 or more on the ring mean and the under mean at all four sizes. It is a measured number: a
## new title piece or a new arcade behind it needs it measured again. PLAY has no gain of its own (1).
const TITLE_GAIN := 1.07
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
uniform vec3 warm : source_color = vec3(1.0, 0.78, 0.5);
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float m = max(c.r, max(c.g, c.b));
	float k = min(light, 1.0 / max(m, 0.0001));
	float a = clamp((k - 1.0) / max(full - 1.0, 0.0001), 0.0, 1.0);
	COLOR = vec4(c.rgb * k * mix(vec3(1.0), warm, lean * a), c.a);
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
## The entrance: once, at the room's first showing with motion on. Seconds from its start. The arcade is there, dim, and
## everything else comes out of the dark. One thing at a time (Ben, 2026-12-01): the lights fade up, the Master bowing
## from their start; the lights reach full; a beat; the dice come in (their
## sounds with them); then the lettering. A tap anywhere skips to the end (touched).
## Every time of the entrance is its first paced time (lights full 1.20, the last die down 2.34) times INTRO_K, so the
## last die lands at 1.15 s (Ben, 2026-12-01: faster, the dice almost finished landing at about 1.15 s). The bow is not
## scaled: it starts at 0 and plays at BOW_FPS.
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
const ROLL_AT := LIGHTS_FULL + BEAT_S   # the dice roll in from past the right edge and settle (0.84); the roll's sound here
const ROLL_S := 0.50 * INTRO_K   # ... each this long (0.25), ease-out; each one's landing sound as it lands
const ROLL_GAP := 0.07 * INTRO_K   # ... started this far apart (0.034)
const ROLL_TURNS := 1.25
const ROLL_ORDER := [0, 2, 1]   # five, skull, two (their places in DICE): the order they roll in, and rock
const DICE_IN := ROLL_AT + ROLL_GAP * 2.0 + ROLL_S   # the last die lands (1.15): ROLL_ORDER's three dice, two gaps
const LAND_SQUASH := 0.06    # on landing, for LAND_S
const LAND_S := 0.10 * INTRO_K   # (0.049)
const ENTER_TEXT := [DICE_IN + 0.01 * INTRO_K, DICE_IN + 0.41 * INTRO_K]   # the title, links and version fade in, sine (1.15 to 1.35)
const ENTER_PLAY := [DICE_IN + 0.21 * INTRO_K, DICE_IN + 0.56 * INTRO_K]   # "PLAY" fades in, sine (1.25 to 1.43)
const ENTER_S := ENTER_PLAY[1]   # the entrance's end (1.43): the first shine starts here
## What the timing table does not list at the entrance's start comes out of the dark "With the flames" (Ben's card
## answer, 2026-11-30): each candle's body with its own flame, the table's surface and the haze and dust with the two
## flames together. The dice's pool rises as the dice roll in.
## The idle.
const IDLE_S := 5.5          # one die rocks every 5.5 s, in ROLL_ORDER; the shine crosses "PLAY" every 5.5 s
const SHINE_AFTER := 2.75    # ... the shine this long after the rock
const ROCK := [3.0, 1.5, 2.0, 0.6]      # degrees each way, points of lift, fading swings, seconds
const RATTLE := [5.0, 2.5, 3.0, 0.45]   # the idle nudge: all three dice
const RATTLE_AFTER := 8.0    # ... once, this long after the last touch (or the entrance's end)
const RATTLE_DB := -8.0      # ... with the roll's sound at this level
const ROCK_CLEAR := 1.0      # a rock that would start less than this before or after the rattle's start is skipped (Ben, 2026-11-30: the 10.65 s rock ran into the 10.40 s rattle)
const SHINE_S := 1.1         # the shine: a band SHINE_BAND of the word wide crosses it left to right in this long,
const SHINE_BAND := 0.30
const SHINE_LIGHT := 0.18    # ... its faces' values times 1 plus this at its middle, past the headroom rule (LETTER_SHADER). Set so the faces there are about 30% lighter in relative luminance (Ben, 2026-12-01; measured by build/room_tools/pressed_letters.py: shine.txt)
## The throw, on Play's release: over PUSH_S, with the camera's push-in.
const LIFT_S := 0.10         # the dice lift to LIFT_SCALE and their shadows spread
const LIFT_SCALE := 1.18
const THROW_SCALE := 2.2     # ... then fly up the screen toward the viewer, to this size, one turn
const THROW_TURNS := 1.0
const THROW_SOUND_AT := 0.10
const TEXT_OUT_AT := 0.25    # the lettering fades out from here to the throw's end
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
## A window's backing: light added behind the glass, only where the glass art is (its alpha), brighter and dimmer over
## its own period.
const BACKING_SHADER := "shader_type canvas_item;
render_mode blend_add;
uniform sampler2D glass : filter_linear;
uniform float t = 0.0;
uniform float period = 11.0;
uniform vec3 light : source_color = vec3(1.0, 0.82, 0.55);
uniform float dim = 1.0;
uniform float fade_from = 0.42;
uniform float shown = 1.0;   // the entrance: 0 masks it out, 1 is at rest (ENTER_GLASS)
void fragment() {
	float level = (0.42 + 0.12 * sin(6.28318 * t / period)) * dim;
	float sink = 1.0 - smoothstep(fade_from, 1.0, UV.y);
	COLOR = vec4(light, texture(glass, UV).a * level * mix(1.0, 0.7, UV.y) * sink * shown);
}"
## A window's glass: dim, and sinking into the dark toward its lower end (darker and clearer together, so the arcade has
## no lower edge and does not read as a strip behind the Master).
const GLASS_SHADER := "shader_type canvas_item;
uniform float dim = 0.45;
uniform float fade_from = 0.42;
uniform float shown = 1.0;   // the entrance: 0 masks it out (the dark behind shows), 1 is at rest (ENTER_GLASS)
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float sink = 1.0 - smoothstep(fade_from, 1.0, UV.y);
	COLOR = vec4(c.rgb * dim * sink, c.a * sink * shown);
}"
## The dark behind the arcade: near-black, a few percent lighter around the windows, with a grain of one step so the slow
## gradient shows no bands.
const BACK_SHADER := "shader_type canvas_item;
uniform vec2 origin;
uniform vec2 size_pt;
uniform float win_y = 202.0;
" + NOISE + "
void fragment() {
	vec2 p = origin + UV * size_pt;
	float near = exp(-pow((p.y - win_y) / 120.0, 2.0));
	vec3 c = vec3(0.018, 0.016, 0.024) + vec3(0.03, 0.027, 0.036) * near;
	c += (hash(FRAGCOORD.xy) - 0.5) / 255.0;
	COLOR = vec4(c, 1.0);
}"
## The Master by candle light, lit from below. Two parts:
## - light: dimmed, and brought back toward his painted colors where a candle is near: all of him a little, more on the
##   edges that face the candle (a neighbor toward it is empty). Never over his picture's own level.
## - lift: the light from below, over his picture's level (up to 1 + boost) and warmer. It rises from nothing at his eyes
##   (rise_from) to its full at the table's far edge (rise_to), so the skull and the hood take none of it; within that it
##   is stronger near a candle and on undersides: where the picture above a place is lighter than the place itself (the
##   shade under the jaw, the fiddle, a sleeve, a hand), which is where light from below would fall.
## lp is the place on him in points, so a frame strip works as one picture.
const MASTER_SHADER := "shader_type canvas_item;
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
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float rise = smoothstep(rise_from, rise_to, lp.y / size_pt.y);
	vec2 up = vec2(0.0, -TEXTURE_PIXEL_SIZE.y * texel_pt);
	vec4 a1 = texture(TEXTURE, UV + up * 5.0);
	vec4 a2 = texture(TEXTURE, UV + up * 12.0);
	float under = clamp((max(luma(a1.rgb) * a1.a, luma(a2.rgb) * a2.a) - luma(c.rgb)) * 3.0, 0.0, 1.0);
	float light = 0.0;
	float near = 0.0;
	for (int i = 0; i < 2; i++) {
		vec2 d = (i == 0 ? c0 : c1) - lp;
		float dist = length(d);
		vec2 dir = d / max(dist, 0.001) * TEXTURE_PIXEL_SIZE * texel_pt;
		float near_edge = clamp(c.a - texture(TEXTURE, UV + dir * 6.0).a, 0.0, 1.0);
		float wide_edge = clamp(c.a - texture(TEXTURE, UV + dir * 17.0).a, 0.0, 1.0);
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
## The vignette: dark toward the screen's corners and above the arcade.
const VIGNETTE_SHADER := "shader_type canvas_item;
uniform vec2 origin;
uniform vec2 size_pt;
uniform float tall;
uniform float win_top;
void fragment() {
	vec2 p = origin + UV * size_pt;
	vec2 c = (p - vec2(196.5, tall * 0.56)) / vec2(196.5 * 1.25, tall * 0.62);
	float a = smoothstep(0.35, 1.25, dot(c, c));
	a = max(a, (1.0 - smoothstep(0.0, win_top * 0.9, p.y)) * 0.9);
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
const BACK_COLOR := Color(0.018, 0.016, 0.024)   # the dark behind the arcade, past the overscan
const WINDOW_DIM := 0.45   # the arcade: this much of the glass's own light
const BACKING_DIM := 0.4   # ... and of the light behind it
const WINDOW_FADE := 0.42  # a window keeps that level down to this share of its height, then sinks to black at its lower end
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
var notes := true            # the build has the Test notes link (the owner sets it from TableScreen.test_notes)
var k := 1.0                 # this node's units a point
var table := {}              # layout() for this screen
var nodes := {}              # slot name -> its node
var rigs := {}               # slot name -> the node the camera moves (the slot's parent)
var marks := {}              # anchor name -> its node (it moves with what it is on)
var cam := Vector2.ZERO      # the camera's drift now, points at depth 1
var jolt := Vector2.ZERO     # the shake's offset now, points at every depth
var push := 0.0              # the push-in now, 0 to 1
var push_at := -1.0          # the clock when Play was tapped (-1: none)
var trauma := 0.0            # a shake, 1 to 0
var vp: SubViewport
var stage: Control
var view: TextureRect
var env_node: WorldEnvironment
var dust: CPUParticles2D
var timed: Array = []        # the materials that read the clock
var missing: Array = []      # the pictures a slot named that are not there (the test fails on any)
var glow_mats: Array = []
var window_mats: Array = []      # each window's glass and backing (their shown: the entrance's glass)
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
var dice_pics := {}              # a die's slot name -> its picture (what moves; the slot node stays at its rect)
var pressed := {}                # a tappable thing's slot name (ui_play, a link's) -> {on, off_at: the clock when let go}
var redraws := 0                 # new draws asked for while held (the test reads it)
var enter_at := -2.0             # the entrance: the clock at its start; -1: done; -2: the room has not been shown yet
var rock0 := 0.0                 # the clock at the first rock (then every IDLE_S)
var shine0 := 0.0                # ... and at the first shine
var touch_at := 0.0              # the clock at the last touch (or the entrance's end)
var rattle_at := -1.0            # the clock at the rattle's start (-1: none yet)
var rattled := false             # the rattle has played since the last touch
var rock_n := -1                 # the rock the clock is in or past (rock0 + rock_n * IDLE_S is its start); -1: none looked at yet
var rock_skip := -1              # ... and that rock, if it is skipped (ROCK_CLEAR): settled once, as it comes due, so a later touch never starts it half way
var master_mat: ShaderMaterial   # the Master's light (own: his own light, 0 to 1)
var table_mat: ShaderMaterial    # the table's pools (dice_on: the dice's, 0 to 1)
var table_pic: TextureRect       # the table's painted top
var letters := {}                # a lettering slot's name -> {look: what a press moves, pic: its picture, mat: its material, rule: a link's rule and ornament or null, tap: its tap area's slot or "", gain}
var letter_mats: Array = []      # the lettering's materials: they take the flames' brightness (level0, level1) for the glint
var links_off := {}              # a link's piece (its slot name) that is off: dimmed, no rule and ornament (the owner sets it: set_link)
var fade_at := -1.0              # the clock when the menu was shown again (-1: no fade): the lettering fades in over MENU_IN
var fade_due := false            # ... asked for while the room was not running (letters_in)
var sounds := false              # while held, the entrance's and the rattle's sounds still come at their moments (the owner sets it: Reduce Motion)
var quiet := false               # the room is on screen, held, and counting those sounds (_sync)
var sound_clock := 0.0           # their clock, seconds: it runs only while quiet
var quiet_enter := -1.0          # the sound clock at the start of the entrance that is not shown (-1: none)
var quiet_touch := 0.0           # ... at the last touch (or that entrance's end)
var quiet_rattled := false       # the rattle's sound has come since the last touch


## The slot table (ported from build/room_tools/blockout_table.py, the script behind the slot sheet). t, b: the safe top
## and bottom; H: the screen's height; all in points of a 393-wide screen. Returns {slots, anchors, motion, table_y, mid}.
## A slot: name, rect, pivot, depth, blend, kind, src, room (false: UI), full (it fills the screen and carries overscan),
## turn (degrees at rest). notes: the build has the Test notes link (three links); without it, two, centered as a pair.
static func layout(t := 59.0, b := 34.0, H := 852.0, notes := true) -> Dictionary:
	var s: Array = []
	var a := {}
	var add := func(name: String, rect: Rect2, pivot: String, depth: float, blend: String, kind: String, src := "", room := true, full := false, turn := 0.0) -> void:
		s.append({"name": name, "rect": rect, "pivot": pivot, "depth": depth, "blend": blend, "kind": kind, "src": src, "room": room, "full": full, "turn": turn})
	var bot := H - b
	var ty := bot - TABLE_DROP   # the table's far edge
	var wy := t + 37.0
	var ww := 62.0
	var wh := ww * 760.0 / 222.0
	add.call("back", Rect2(0, 0, W, H), "center", 1.0, "opaque", "back", "", true, true)
	for i in SINS.size():
		var r := Rect2(-29.5 + i * 65.0, wy, ww, wh)   # seven, the outer two half cut by the screen
		add.call("window_%s_backing" % SINS[i], r, "center", 1.0, "add", "backing", SIN_ART % SINS[i])
		add.call("window_%s_glass" % SINS[i], r, "center", 1.0, "mix", "glass", SIN_ART % SINS[i])
		add.call("window_%s_front" % SINS[i], r, "center", 1.0, "add", "empty")
		a["window %s" % SINS[i]] = r.get_center()
	add.call("chandelier", Rect2(136.5, t + 50.0, 120, 36), "top center", 0.8, "mix", "empty")
	a["chandelier hang"] = Vector2(196.5, t + 50.0)
	add.call("fx_back", Rect2(0, 0, W, H), "center", 0.7, "per effect", "empty", "", true, true)
	add.call("ui_title", Rect2(16, t + 32.0, 361, (TITLE_PT[0] + TITLE_PT[1]) * 0.78 + 8.0), "center", TITLE_DEPTH, "mix", "lettering", ART + "ui_title.png")   # behind the Master
	var ms := MASTER_PT
	var mx := -89.0
	var mt := ty - 402.0
	add.call("master", Rect2(mx, mt, ms, ms), "bottom center", 0.4, "mix", "master", MASTER_ART)
	add.call("table_top", Rect2(0, ty, W, H - ty), "top center", 0.0, "mix", "table", ART + "table_top.png", true, true)
	# "PLAY" on the table: gilding on the wood, under the pools, the candles and the dice
	add.call("ui_play_label", Rect2(86.5, bot - 110.0, 220, 40), "center", 0.0, "mix", "lettering", ART + "ui_play_label.png")
	var edges: Array = LINK_EDGES if notes else PAIR_EDGES
	var mids: Array = LINK_MID if notes else PAIR_MID
	add.call("table_light", Rect2(0, ty, W, H - ty), "top center", 0.0, "add", "table_light", "", true, true)
	for side in CANDLES:
		var c: Array = CANDLES[side]
		var ck: float = c[1] / BODY_CUT.size.y
		var cw: float = BODY_CUT.size.x * ck
		var x: float = c[0] - cw / 2.0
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
	add.call("fx_front", Rect2(0, 0, W, H), "center", 0.0, "per effect", "empty", "", true, true)
	add.call("haze_dust", Rect2(0, 0, W, ty), "center", 0.2, "mix", "haze_dust", "", true, true)   # above the table's far edge only
	add.call("fx_room_top", Rect2(0, 0, W, H), "center", 0.0, "mix", "empty", "", true, true)   # the vignette
	# the three links, each with its rule and ornament: after the vignette, which would darken the outer two (Ben,
	# 2026-12-01: "Lift edge darkening"). Nothing else in the room reaches their rows: they are at the table's depth, and
	# the dice, their pool and the candles are further up it.
	for i in mids.size():
		add.call(LABELS[i], Rect2(mids[i] - LINK_LABEL_W / 2.0, bot - 66.0 + LINK_WORD.position.y, LINK_LABEL_W, LINK_WORD.size.y), "center", 0.0, "mix", "lettering", ART + LABELS[i] + ".png")
	# Play's tap area: the dice and the word. The sheet's rect, grown to take in each die at rest, turned, so a die never
	# lies outside it (Ben, 2026-12-03: grow the tap area to cover all three dice rather than move them)
	var play := Rect2(86.5, ty + 14.0, 220, bot - 70.0 - (ty + 14.0))
	for d in DICE:
		play = play.merge(die_bounds(d, ty))
	add.call("ui_play", play, "center", 0.0, "mix", "ui", "", false)
	for i in mids.size():
		add.call(LINKS[i], Rect2(edges[i], bot - 66.0, edges[i + 1] - edges[i], 44), "center", 0.0, "mix", "ui", "", false)
		a["link %d" % i] = Vector2(mids[i], bot - 44.0)
	add.call("ui_version", Rect2(96.5, bot - 22.0, 200, 22), "center", 0.0, "mix", "ui", "", false)
	var mk := ms / 998.0
	for n in MARKS:
		a[n] = Vector2(mx, mt) + MARKS[n] * mk
	# the Master's motion box: his square at every moment of his sway, breath and rise (his foot is hidden by the table)
	var lean := ms * (1.0 + BREATH) * sin(deg_to_rad(SWAY))
	var dip := ms / 2.0 * sin(deg_to_rad(SWAY))
	var up := RISE + ms * BREATH + dip
	var motion := Rect2(mx - lean, mt - up, ms + 2.0 * lean, ms + up + dip)
	return {"slots": s, "anchors": a, "motion": motion, "table_y": ty, "mid": H / 2.0}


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
func set_safe(top: float, bottom: float) -> void:
	if top != safe_top or bottom != safe_bottom:
		safe_top = top
		safe_bottom = bottom
		fit()


func set_notes(v: bool) -> void:
	if v != notes:
		notes = v
		fit()


func set_hold(v: bool) -> void:
	if v != hold:
		hold = v
		_sync()


func set_active(v: bool) -> void:
	if v != active:
		active = v
		_sync()


## While held, the sounds of the entrance and the rattle still come (the owner: Reduce Motion on, not still or headless).
func set_sounds(v: bool) -> void:
	if v != sounds:
		sounds = v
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
func fit() -> void:
	if vp == null or size.x <= 0.0 or size.y <= 0.0:
		return
	k = size.x / W
	# the room's own pixels: this node's size on the screen (the window's stretch), so the art is not drawn soft
	var px: Vector2 = size * get_viewport().get_stretch_transform().get_scale()
	var key := "%s %s %.3f %.3f %s" % [str(size), str(px), safe_top, safe_bottom, str(notes)]
	if key == built:
		return
	built = key
	vp.size = Vector2i(maxi(1, int(round(px.x))), maxi(1, int(round(px.y))))
	stage.scale = Vector2.ONE * (px.x / W)
	table = layout(safe_top / k, safe_bottom / k, size.y / k, notes)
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
	var t: Texture2D = load(path) if ResourceLoader.exists(path) else null
	if t == null:
		missing.append(path)
		push_error("room: no picture at %s" % path)
	return t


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
	for c in stage.get_children():
		stage.remove_child(c)
		c.queue_free()
	nodes = {}
	rigs = {}
	marks = {}
	timed = []
	glow_mats = []
	window_mats = []
	candle_mats = []
	letters = {}
	letter_mats = []
	dice_pics = {}
	missing = []
	dust = null
	var H: float = size.y / k
	var far := ColorRect.new()   # behind everything, past the overscan
	far.color = BACK_COLOR
	far.position = -Vector2.ONE * (DRIFT + SHAKE) * 2.0
	far.size = Vector2(W, H) + Vector2.ONE * (DRIFT + SHAKE) * 4.0
	far.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(far)
	for sl in table.slots:
		if not sl.room:
			continue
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
				var m := _mat(BACK_SHADER)
				m.set_shader_parameter("origin", sl.rect.position - Vector2(over, over))
				m.set_shader_parameter("size_pt", sl.rect.size + Vector2(over, over) * 2.0)
				m.set_shader_parameter("win_y", table.anchors["window pride"].y)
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
				# press moves (look) turns about the piece's tap area's center, as the dice do about Play's.
				var tex := _tex(sl.src)
				var mask := _tex(sl.src.trim_suffix(".png") + "_mask.png")
				var tap: String = LETTER_TAP.get(sl.name, "")
				var look := Control.new()
				look.name = "look"
				_fill(n, look)
				if tap != "":
					look.pivot_offset = slot_of(table, tap).rect.get_center() - sl.rect.position
				var pic := _picture(look, tex)
				pic.name = "picture"
				pic.position = -Vector2.ONE * LETTER_BLEED
				pic.size = sl.rect.size + Vector2.ONE * LETTER_BLEED * 2.0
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
				m.set_shader_parameter("origin", Vector2(-over, 0.0))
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
			"backing":
				var m := _mat(BACKING_SHADER, true)
				m.set_shader_parameter("glass", _tex(sl.src))
				m.set_shader_parameter("period", WINDOW_S[SINS.find(sl.name.get_slice("_", 1))])
				m.set_shader_parameter("dim", BACKING_DIM)
				m.set_shader_parameter("fade_from", WINDOW_FADE)
				window_mats.append(m)
				var art := ColorRect.new()
				art.material = m
				_fill(n, art)
			"glass":
				var m := _mat(GLASS_SHADER)
				m.set_shader_parameter("dim", WINDOW_DIM)
				m.set_shader_parameter("fade_from", WINDOW_FADE)
				window_mats.append(m)
				_picture(n, _tex(sl.src)).material = m
			"master":
				var tex := _tex(sl.src)
				master_frames = 1
				if tex != null:
					# a MASTER_GRID grid of square frames; a file of another shape is an error, not a stretched picture
					var cell := Vector2(tex.get_width() / float(MASTER_GRID.x), tex.get_height() / float(MASTER_GRID.y))
					if absf(cell.x - cell.y) > 0.5:
						missing.append(sl.src)
						push_error("room: %s is not a %d x %d grid of square frames (%s)" % [sl.src, MASTER_GRID.x, MASTER_GRID.y, str(tex.get_size())])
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
					vm.set_shader_parameter("origin", -Vector2(over, over))
					vm.set_shader_parameter("size_pt", sl.rect.size + Vector2(over, over) * 2.0)
					vm.set_shader_parameter("tall", H)
					vm.set_shader_parameter("win_top", slot_of(table, "window_envy_glass").rect.position.y)
					var art := ColorRect.new()
					art.name = "vignette"
					art.material = vm
					_fill(n, art, over)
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
		if name.begins_with("window "):
			on = "window_%s_glass" % name.get_slice(" ", 1)
		elif name == "chandelier hang":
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
	var was_quiet := quiet
	running = active and not hold and is_inside_tree()
	quiet = active and hold and sounds and is_inside_tree()
	if not active:
		pressed = {}
	if hold or not active:
		# off screen, the bow keeps its place and carries on from it when shown again; held, it is on frame 0
		bow_carry = 0.0 if hold else bow_pos()
		clock = 0.0
		push_at = -1.0
		trauma = 0.0
		rattle_at = -1.0
		rattled = false
		touch_at = 0.0
		rock_n = -1
		rock_skip = -1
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
			rock0 = shine0 + SHINE_AFTER
			touch_at = clock + ENTER_S
			rock_n = -1
			rock_skip = -1
		else:
			enter_at = -1.0
			if quiet:
				# held with sounds: the entrance is not shown, but its sounds are due as if it were, then the rattle's
				sound_clock = 0.0
				quiet_enter = 0.0
				quiet_touch = ENTER_S
				quiet_rattled = false
	elif running and not was:
		_idle_from(clock)   # shown again, or motion back on: no entrance
	if quiet and not was_quiet and quiet_enter < 0.0:
		quiet_touch = sound_clock   # shown again held, or held from now: the rattle's sound waits RATTLE_AFTER from here
		quiet_rattled = false
	if not quiet:
		quiet_enter = -1.0   # an entrance's sounds cut short do not start again
	if active:
		if fade_due and running and enter_at < 0.0:
			fade_at = clock
		fade_due = false
	_apply()
	set_process(running or quiet)
	if dust != null:
		dust.emitting = running   # stopped outright with the clock: no mote is drawn
		dust.visible = running
	if running:
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	elif active:
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE   # a still room is drawn once, and again when something changes
	else:
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _process(delta: float) -> void:
	if not running:
		if quiet:
			_quiet(delta)
		return
	var before := clock
	clock += delta
	trauma = maxf(0.0, trauma - delta * 1.5)
	_cues(before, clock)
	if enter_at >= 0.0 and clock - enter_at >= ENTER_S:
		enter_at = -1.0
	if not rattled and enter_at < 0.0 and push_at < 0.0 and clock >= touch_at + RATTLE_AFTER:
		rattled = true
		rattle_at = touch_at + RATTLE_AFTER
		cue.emit("dice_roll", RATTLE_DB)
	_apply()
	if push_at >= 0.0 and clock - push_at >= PUSH_S:
		pushed.emit()


## The sounds whose moment lies between two readings of the clock: the dice rolling in and each landing (the entrance),
## and the dice thrown (Play).
func _cues(before: float, now: float) -> void:
	if enter_at >= 0.0:
		_enter_cues(before, now, enter_at)
	if push_at >= 0.0 and before < push_at + THROW_SOUND_AT and push_at + THROW_SOUND_AT <= now:
		cue.emit("dice_roll", 0.0)


## The entrance's sounds between two readings of a clock, for an entrance that started at start on it: the dice rolling
## in, and each landing.
func _enter_cues(before: float, now: float, start: float) -> void:
	if before < start + ROLL_AT and start + ROLL_AT <= now:
		cue.emit("dice_roll", 0.0)
	for n in ROLL_ORDER.size():
		var land: float = start + ROLL_AT + ROLL_GAP * n + ROLL_S
		if before < land and land <= now:
			cue.emit("die_land", 0.0)


## Held with sounds (quiet): the sound clock goes on by delta and the sounds whose moment has come are asked for, at the
## moments they have with motion on: the entrance's at the first showing, then the rattle's once, RATTLE_AFTER after the
## last touch (or the entrance's end). Nothing is moved or drawn.
func _quiet(delta: float) -> void:
	var before := sound_clock
	sound_clock += delta
	if quiet_enter >= 0.0:
		_enter_cues(before, sound_clock, quiet_enter)
		if sound_clock - quiet_enter >= ENTER_S:
			quiet_enter = -1.0
	if not quiet_rattled and quiet_enter < 0.0 and sound_clock >= quiet_touch + RATTLE_AFTER:
		quiet_rattled = true
		cue.emit("dice_roll", RATTLE_DB)


## The idle counted from a moment with no entrance before it: a rock SHINE_AFTER later, the shine a whole IDLE_S later,
## and the rattle RATTLE_AFTER later if nothing is touched.
func _idle_from(at: float) -> void:
	enter_at = -1.0
	if bow_at < 0.0 or bow_at > at:
		bow_at = at   # bowing from now, if it had not started (an entrance skipped before BOW_AT, or the clock just started)
	rock0 = at + SHINE_AFTER
	shine0 = at + IDLE_S
	touch_at = at
	rattled = false
	rock_n = -1
	rock_skip = -1


## Is the entrance playing?
func entering() -> bool:
	return enter_at >= 0.0


## A touch anywhere (the owner calls this on every touch down): the entrance, if it is playing, is at its end at once
## (lights full, the Master bowing, the dice in place, the lettering there; none of its sounds still due), and skipped
## is emitted so the owner stops the ones still playing. The rattle waits RATTLE_AFTER from now.
func touched() -> void:
	var skip := false
	if quiet:
		skip = quiet_enter >= 0.0
		quiet_enter = -1.0   # the entrance's sounds stop here too
		quiet_touch = sound_clock
		quiet_rattled = false
	if running:
		if enter_at >= 0.0:
			skip = true
			_idle_from(clock)
			_apply()
		touch_at = clock
		rattled = false
	if skip:
		skipped.emit()


## Is the entrance under way, shown or only heard (its sounds due while held with sounds)?
func intro_sounding() -> bool:
	return enter_at >= 0.0 or quiet_enter >= 0.0


## The Master's frame now: frame 0 until the bowing starts, then bow_fps frames a second round the loop, read from the
## bow's position.
func master_frame() -> int:
	if master_frames <= 1:
		return 0
	return int(bow_pos() * bow_fps) % master_frames


## The bow's position now, seconds of bowing: what it carried, plus the clock since bow_at while it is not paused.
func bow_pos() -> float:
	if bow_paused or bow_at < 0.0 or clock < bow_at:
		return bow_carry
	return bow_carry + clock - bow_at


## The bow stops where it is (on) or carries on from there (off); nothing else in the room stops.
func set_bow_paused(v: bool) -> void:
	if v == bow_paused:
		return
	if v:
		bow_carry = bow_pos()
	else:
		bow_at = clock   # counted again from now, on from what it carried
	bow_paused = v
	_apply()
	_redraw()


## The bow is paused at another room's place (the Sin pick's room takes the home room's frame, so the Master shown
## behind the Sin pick is held where he was).
func hold_bow_at(pos: float) -> void:
	bow_paused = true
	bow_carry = maxf(pos, 0.0)
	_apply()
	_redraw()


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
## and dust (the two flames together); glass: the stained glass; pool: the dice's pool; text, play: the lettering. All 1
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
		"pool": _sine(_span(e, [ROLL_AT, DICE_IN])),
		"text": _sine(_span(e, ENTER_TEXT)), "play": _sine(_span(e, ENTER_PLAY))}


## The lettering fading out in the throw: 1 to 0 from TEXT_OUT_AT to its end.
func _text_out() -> float:
	if push_at < 0.0:
		return 1.0
	return 1.0 - _sine(_span(clock - push_at, [TEXT_OUT_AT, PUSH_S]))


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


## How much of the title, the links and the version shows now (0 to 1): the entrance's fade, the throw's fade, and the
## fade of a menu shown again.
func text_alpha() -> float:
	return float(enter_now().text) * _text_out() * _menu_fade()


## ... and of "PLAY".
func play_alpha() -> float:
	return float(enter_now().play) * _text_out() * _menu_fade()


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


## Settles, as each rock comes due, whether it plays: a rock that would start less than ROCK_CLEAR before or after the
## rattle's start is skipped, so the two never run into each other (a rock is shorter than ROCK_CLEAR). The rattle's
## start is the one that has played (rattle_at) and the one now due (RATTLE_AFTER after the last touch). The die whose
## turn it was is passed over: the next rock is the next die's.
func _rock_latch() -> void:
	if not running or enter_at >= 0.0 or clock < rock0:
		return
	var n: int = int(floor((clock - rock0) / IDLE_S))
	if n == rock_n:
		return
	rock_n = n
	var at: float = rock0 + n * IDLE_S
	var near: bool = rattle_at >= 0.0 and absf(at - rattle_at) < ROCK_CLEAR
	if not rattled and absf(at - (touch_at + RATTLE_AFTER)) < ROCK_CLEAR:
		near = true
	rock_skip = n if near else -1


## A swing that fades: n swings as u goes 0 to 1, ending at rest.
static func _swing(u: float, n: float) -> float:
	return sin(TAU * n * u) * (1.0 - u) if u >= 0.0 and u < 1.0 else 0.0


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


## Play was tapped: the dice are thrown and the camera pushes in over PUSH_S, then pushed is emitted. The owner asks only
## while running.
func push_in() -> void:
	if running and push_at < 0.0:
		end_entrance()
		push_at = clock


func end_push() -> void:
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


## A die now, about its rest: {offset: its picture, points in the room; turn: degrees; scale: Vector2; light; ground:
## where its shadow lies on the table, points; shade: the shadow's size; shade_a: its strength}. i: its place in DICE.
## Every motion is zero at its own end, so the die ends exactly at its rest rect and turn.
func die_pose(i: int) -> Dictionary:
	var sl: Dictionary = slot_of(table, DICE[i][0])
	var c: Vector2 = sl.rect.get_center()
	var offset := Vector2.ZERO
	var ground := Vector2.ZERO
	var turn := 0.0
	var grow := Vector2.ONE
	var shade := 1.0
	var shade_a := 1.0
	if enter_at >= 0.0:
		# the entrance: it rolls in along the table from past the right edge, then a squash on landing
		var e: float = clock - enter_at - ROLL_AT - ROLL_GAP * ROLL_ORDER.find(i)
		var left: float = pow(1.0 - clampf(e / ROLL_S, 0.0, 1.0), 3.0)   # ease-out: what is left of the way
		ground.x += (W + sl.rect.size.x - c.x) * left
		turn += 360.0 * ROLL_TURNS * left
		var sq: float = LAND_SQUASH * sin(PI * clampf((e - ROLL_S) / LAND_S, 0.0, 1.0))
		grow *= Vector2(1.0 + sq, 1.0 - sq)
	if running and enter_at < 0.0:
		# the idle: one die rocks every IDLE_S, in ROLL_ORDER; the rattle is all three
		if clock >= rock0:
			var n: int = int(floor((clock - rock0) / IDLE_S))
			if ROLL_ORDER[n % ROLL_ORDER.size()] == i and n == rock_n and n != rock_skip:
				var s: float = _swing((clock - rock0 - n * IDLE_S) / ROCK[3], ROCK[2])
				turn += ROCK[0] * s
				offset.y -= ROCK[1] * absf(s)
		if rattle_at >= 0.0:
			var s2: float = _swing((clock - rattle_at) / RATTLE[3], RATTLE[2]) * (-1.0 if i == 1 else 1.0)
			turn += RATTLE[0] * s2
			offset.y -= RATTLE[1] * absf(s2)
	# pressed: Play's thing is the dice and the word, and they shrink about the tap area's center
	var look := press_look("ui_play")
	var mid: Vector2 = slot_of(table, "ui_play").rect.get_center()
	offset += (c - mid) * (float(look.scale) - 1.0) + Vector2(0.0, look.dip)
	grow *= float(look.scale)
	if push_at >= 0.0:
		# the throw: a lift, the shadows spreading; then up the screen toward the viewer, one turn, the shadows left behind
		var u: float = clock - push_at
		var lift: float = 1.0 - pow(1.0 - clampf(u / LIFT_S, 0.0, 1.0), 2.0)
		var v: float = clampf((u - LIFT_S) / (PUSH_S - LIFT_S), 0.0, 1.0)
		var z: float = lerpf(lerpf(1.0, LIFT_SCALE, lift), THROW_SCALE, v)
		var g: Vector2 = dice_mid()
		offset += (c - g) * (z - 1.0) + (throw_to() - g) * (1.0 - pow(1.0 - v, 2.0))
		grow *= z
		turn += 360.0 * THROW_TURNS * v
		shade = 1.0 + 0.35 * lift + 0.4 * v
		shade_a = (1.0 - 0.4 * lift) * (1.0 - v)
	return {"offset": offset + ground, "turn": turn, "scale": grow, "light": float(look.light), "ground": ground, "shade": shade, "shade_a": shade_a}


## A flame at the clock: [turn in degrees, taller by, brightness]. The slow waver (7.3, 11.9, 17.1 s) and a small quick
## flicker of periods that share no multiple, so it does not repeat; each candle has its own. All zero at clock zero.
func flame_at(i: int, t: float) -> Array:
	var sgn: float = 1.0 if i == 0 else -1.0
	var waver: float = sgn * (1.6 * sin(TAU * t / 7.3) + 1.1 * sin(TAU * t / 11.9) + 0.8 * sin(TAU * t / 17.1))
	var fl: float = flicker(i, t)
	return [waver + 1.2 * fl, 0.04 * fl, 0.08 * fl]


## A candle's flicker at time t, from -1 to 1 (0 at rest): the room's flames, and the turn screen's candle glow over the
## baked room (TableScreen._board_bg), so the two flicker alike.
static func flicker(i: int, t: float) -> float:
	var q: Array = [0.83, 0.31, 1.37] if i == 0 else [0.71, 0.37, 1.19]
	return 0.5 * sin(TAU * t / q[0]) + 0.3 * sin(TAU * t / q[1]) + 0.2 * sin(TAU * t / q[2])


## Puts everything where the clock says: the camera on every slot, the Master, the flames, and the clock in the shaders.
func _apply() -> void:
	if nodes.is_empty():
		applied.emit()   # not built yet: the owner's lettering still follows the clock and the entrance
		return
	var t := clock
	var en := enter_now()
	# the camera: the drift moves a slot by its depth (the table, depth 0, not at all); the push-in grows it by 1 minus
	# its depth about the screen's center (the table most, the arcade not at all); a shake moves every slot alike
	cam = Vector2(DRIFT * sin(TAU * t / DRIFT_X_S), DRIFT * sin(TAU * t / DRIFT_Y_S))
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
	ms.rotation = deg_to_rad(SWAY * sin(TAU * t / SWAY_S))
	ms.scale = Vector2(1.0, 1.0 + BREATH * (0.5 - 0.5 * cos(TAU * t / BREATH_S)))
	ms.position.y = rest.position.y - RISE * (0.5 - 0.5 * cos(TAU * t / RISE_S))
	if master_frames > 1:
		var at: AtlasTexture = ms.get_child(0).texture
		var fi := master_frame()
		at.region.position = Vector2((fi % MASTER_GRID.x) * at.region.size.x, floori(fi / float(MASTER_GRID.x)) * at.region.size.y)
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
	if table_mat != null:
		table_mat.set_shader_parameter("dice_on", float(en.pool))
	if table_pic != null:
		table_pic.modulate = Color(amb, amb, amb, 1.0)   # out of the dark with the flames; at rest the file's own colors
	nodes.haze_dust.modulate.a = amb
	for wm in window_mats:
		wm.set_shader_parameter("shown", float(en.glass))
	# the dice: each picture about its rest (its slot node keeps its rect and rest turn)
	_rock_latch()
	for i in DICE.size():
		var pic: Control = dice_pics.get(DICE[i][0])
		if pic == null:
			continue
		var pose := die_pose(i)
		var back: float = -deg_to_rad(DICE[i][3])   # the slot node is turned: the offsets are the room's
		pic.position = Vector2(pose.offset).rotated(back)
		pic.rotation = deg_to_rad(pose.turn)
		pic.scale = pose.scale
		pic.material.set_shader_parameter("light", float(pose.light))   # not modulate: a plain multiply clips the channels unevenly (DIE_SHADER)
		var shade: Control = nodes[DICE[i][0]].get_child(0)   # its shadow stays on the table
		shade.position = Vector2(shade.get_meta("rest")) + Vector2(pose.ground).rotated(back)
		shade.scale = Vector2.ONE * float(pose.shade)
		shade.modulate.a = pose.shade_a
	# the lettering: the press (the piece dips, shrinks about its tap area's center and is brighter), a link's off state,
	# the entrance's and the throw's fades, and the shine on "PLAY"
	var text_a := text_alpha()
	for name in letters:
		var lt: Dictionary = letters[name]
		var look := {"dip": 0.0, "scale": 1.0, "light": 1.0} if lt.tap == "" else press_look(lt.tap)
		lt.look.scale = Vector2.ONE * float(look.scale)
		lt.look.position = Vector2(0.0, look.dip)
		var off: bool = links_off.has(name)
		var m: ShaderMaterial = lt.mat
		m.set_shader_parameter("light", float(look.light))
		m.set_shader_parameter("dim", LINK_OFF_DIM if off else 1.0)
		m.set_shader_parameter("alpha", play_alpha() if name == "ui_play_label" else text_a)
		if name == "ui_play_label":
			m.set_shader_parameter("shine_at", shine_pos())
		if lt.rule != null:
			var rl: float = RULE_TINT * float(look.light)   # under 1 when held too: a plain multiply never clips it
			lt.rule.visible = not off
			lt.rule.modulate = Color(rl, rl, rl, text_a)
	applied.emit()


## Where an anchor is now, in this node's units (the room's own, from its top-left).
func anchor_at(name: String) -> Vector2:
	if not marks.has(name):
		return Vector2.ZERO
	return marks[name].get_global_transform() * Vector2.ZERO / stage.scale.x * k

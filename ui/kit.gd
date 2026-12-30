## The painted kit (Stage 7b; Ben's card answers, 2026-12-06: "Yes, with my fixes (Rec.)"): the one set of pieces every
## control, strip, plate and card of the game is drawn from. Preloaded as Kit by ui/table_screen.gd; no screen has a
## look of its own. The pictures are made by tools/kit_pieces.py from the Sin pick's Take frame and rules panel
## (assets/art/ui/picker/), into assets/art/ui/kit/.
## Since #125 (Ben, 2026-12-26: "Black stone for normal, plum for final round") "wood" here and in ui/table/ means the
## pieces' fill: black stone, red stone on a danger piece. The names (inset_wood, SLIM_WOOD) stayed.
##
## The pieces:
## - frame_gold: wood in a gold rim with fleur ends. The one control to press now, on every page.
## - pill_gold: the same without the fleurs. The armed token.
## - pill_pewter: wood in a pewter rim. Every other button and token.
## - pill_danger: red wood in a pewter rim. A button that loses the match in play (Restart and the like).
## - inset_wood, inset_danger: the wood alone, no rim. Not a button: "Always on", a plate, a tag.
## - rim_tint: the rim alone, near white, drawn over an inset in a color (a seat's, the targetable teal, the leader's).
## - panel_pewter: the rules panel in pewter, nine-sliced. Every card.
## A piece is a StyleBox (Piece), so a Button, a Panel or a PanelContainer wears it in its own rect and no frame moves.
## States: pressed is the piece 15% darker (PRESSED); off is the piece at 45% (OFF); chosen is the piece lit (LIT).
## The shine (Shine) crosses the gold frame only.
##
## The text styles (Stage 7c; Ben's card answers, 2026-12-06, written out in docs/layout-v2.md, "Type rules"): every
## screen reads its inks from here (INK, ink, SEATS) and its gold leaf from gilt. No screen has a text color of its own.
extends RefCounted

const DIR := "res://assets/art/ui/kit/"
const PerfReadout = preload("res://ui/perf_readout.gd")   # Stage 10a: main-thread loads are timed for the readout
const ASH_DIR := "res://assets/art/ui/kit_ash/"   # the final round's set (tools/ashen_look.py): the same pieces in dark plum glass
const ASH_SAME := ["rim_tint", "panel_pewter_rim"]   # metal alone: the same picture in both sets
const NAMES := ["frame_gold", "pill_gold", "pill_pewter", "pill_danger", "inset_wood", "inset_danger", "rim_tint", "panel_pewter", "panel_pewter_rim"]
const PILL_CAP := 112.0       # a pill's round end, pixels of its picture: kept, the middle stretches
const FRAME_CAP := 200.0      # the gold frame's end (the fleur and the round end), pixels
const FRAME_WOOD := 0.58      # where the gold frame's wood starts, from its end, in button heights (the words stay on the wood)
const PILL_WOOD := 0.16       # ... and a pill's (its rim)
const PANEL_MARGIN := 112.0   # the panel's corners and rim, pixels: kept at their size
const ART_PT := 64.0 / 219.0  # points per pixel of the panel: the Take frame's scale (64 pt tall)
const PANEL_PAD := Vector2(26.0, 30.0)   # inside the panel's rim and corners, points
const PANEL_REACH := 96.0     # how far in from the panel's side its corner ornaments' metal reaches at its widest, pixels of the picture (92 measured on panel_pewter.png's wood rows, plus its shadow; kit_test re-measures it)
const PANEL_METAL := 7.0      # 0.38.0d part 8: rows from the panel picture's top to its metal's first light row at its middle column (above it: clear rows and a dark outline that does not show on a dark page); what the eye takes as the card's edge (kit_test re-measures it)
const PANEL_RIM := 48.0       # the panel's top and bottom rim, pixels of the picture: its wood starts 42 rows in at the top and 47 at the bottom (kit_test re-measures it)
const SLIM_ROW := 80.0        # a slim piece's corner: this many of the pill's rows (its round end's top), the rest of the end stretches
const SLIM_STRIP := 0.09      # a slim piece's scale, points a pixel: a strip and a choice button (its rim drawn about 3.0 pt lit, 3.3 pt to the lip: rim_tint.png's 36-pixel band x 0.09, measured in 0.38.0e and kept as TableScreen.TAG_RIM_PT; 10 pt corners)
const SLIM_PLATE := 0.08      # ... and a plate (22 pt tall: a 2 pt rim)
const SLIM_TAG := 0.05        # ... and a die's tag (about 12 pt tall: a rim a little over 1 pt, 4 pt corners)
const SLIM_GRAIN := ART_PT / SLIM_STRIP   # a slim piece's wood: this many times its rim's scale, so a strip's and a choice button's wood is at the panel's size (a plate's, drawn smaller, is 11% under it)
const SLIM_WOOD := 40.0       # where a slim piece's wood starts, pixels from its edge (the rim and its shadow)
const OFF := 0.45
const PRESSED := 0.85
const LIT := 1.3

# ---- The text styles: one ink for each job a text does.
const BONE := Color("efe6d2")        # sentences (cream), words on pewter buttons and tokens, a plate's score, POT
const WARM_BONE := Color("f2e2bd")   # the big score on the table
const GOLD := Color("d8b15a")        # labels, an ability's name on a card, the gold frame's own words; gold leaf's base
const MUTED := Color("c2b49a")       # secondary words: warm, not gray
const DANGER := Color("ff5c57")      # Purgatory, a loss, an off-limits reason
const BORROWED := Color("ff9f43")    # a borrowed or arriving die
const SEATS := [Color("f08ba4"), Color("7fb5db"), Color("34c771"), Color("bb94ff")]   # rose, sapphire, emerald, amethyst: told apart with deuteranopia and protanopia simulated (tools/seat_colors.py)
## 0.38.0e (a11y-enforcer:contrast; the 95th percentile of the drawn wood, as tools/audit_contrast.py takes it): a seat's
## name on the red Purgatory plate (inset_danger, 95th percentile #850f0f) keeps its seat color where it is 4.5 : 1 or
## more (sapphire 4.60, emerald 4.61), else the same hue lighter until 4.8 (rose 4.31 -> #f299af 4.80, amethyst 4.24 ->
## #c5a3ff 4.85) (item 11, Ben's card "Keep the seat color (Recommended)"); DANGER on the plain wood is 3.84 there, so a
## red status tag's words ("In Purgatory") are DANGER lighter until 4.8 on #61270d (item 2, #ff817d 4.82). New wood
## pictures or seat colors mean measuring again. On the black and red stone of #125 (95th percentile #1b151b, #760e14):
## the four seat colors on red 4.77 or more, these two lighter ones 5.40 and 5.46, DANGER_ON_WOOD on black 7.43 and on
## red 4.71. All pass, so the colors stayed.
const SEATS_ON_RED := [Color("f299af"), Color("7fb5db"), Color("34c771"), Color("c5a3ff")]
const DANGER_ON_WOOD := Color("ff817d")
const INK := {
	"title": GOLD,      # a page's or a card's title, FINAL ROUND, the win title: drawn in gold leaf (gilt)
	"label": GOLD,      # the round line, a section label (PLAYERS, the Test notes labels and leads)
	"ability": GOLD,    # an ability's name on a card (a Sin's card, a choice card, the Sin pick)
	"frame": GOLD,      # the gold frame's own words, the armed token's
	"button": BONE,     # words on a pewter or red button and on a token
	"plate": BONE,      # a plate's score, the standings' scores, POT n
	"body": BONE,       # a sentence
	"score": WARM_BONE, # the turn's big score
	"muted": MUTED,     # a secondary sentence or word, a token's second line, a count
	"danger": DANGER,
	"borrowed": BORROWED,
}
const GILT_TOP := Color("ffe9a8")    # gold leaf: pale at the capitals' top ...
const GILT_MID := Color("e2b85c")
const GILT_LOW := Color("a8742c")    # ... deep at their foot
const GILT_SHADOW := Color(0.04, 0.02, 0.01, 0.85)   # the engraving's depth, under the letters
const FRAME_SHINE := 0.8             # the shine on the gold frame: how far its metal goes to pale gold at the band's middle (0.8 was chat's recommendation; Ben approved it on 2026-12-06, Stage 7e card A1; the main menu's own shine, Room.SHINE_LIGHT, stays as it is)

static var _tex := {}


## The ink of a text's job. A job that is not in INK is an error, said loudly: no text falls back to a color of its own.
static func ink(role: String) -> Color:
	if not INK.has(role):
		push_error("Kit: no ink for the text style ‘%s’ (one of %s)" % [role, str(INK.keys())])
		return Color.MAGENTA
	return INK[role]


static var _gilt_sh: Shader


## Gold leaf on live text (the mockup Ben approved: scratch/stage7c/type_screen.gd, local only, not in git). Room.LETTER_SHADER lights a painted
## picture through a mask of its letters; live text has no picture, so the glyphs are the mask: the leaf is a gradient
## down each line (pale at the capitals' top, deep at their foot) with a fine grain, the edges of each letter that face
## up and left take a glint and the edges facing down and right a shade, and no channel is pushed past 1.
## own = 1: the three tones are made from the text's own color (a seat's, danger red). It does not move.
static func gilt_shader() -> Shader:
	if _gilt_sh == null:
		_gilt_sh = Shader.new()
		_gilt_sh.code = "shader_type canvas_item;
uniform vec3 top : source_color = vec3(1.0, 0.91, 0.66);
uniform vec3 mid : source_color = vec3(0.89, 0.72, 0.36);
uniform vec3 low : source_color = vec3(0.66, 0.45, 0.17);
uniform float own = 0.0;
uniform float y0 = 0.0;        // the first line's top, the label's own pixels
uniform float line_h = 40.0;   // a line's height
uniform float cap0 = 0.2;      // where the capitals start and end, shares of the line
uniform float cap1 = 0.85;
uniform float edge_px = 1.5;
uniform float glint = 0.55;
uniform float shade = 0.45;
uniform float grain = 0.07;
varying vec2 lp;
varying vec4 ink;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void vertex() {
	lp = VERTEX;
	ink = COLOR;
}
void fragment() {
	float a = texture(TEXTURE, UV).a;
	vec3 t = mix(top, mix(ink.rgb, vec3(1.0), 0.45), own);
	vec3 m = mix(mid, ink.rgb, own);
	vec3 l = mix(low, ink.rgb * 0.62, own);
	float v = clamp((mod(lp.y - y0, line_h) / line_h - cap0) / (cap1 - cap0), 0.0, 1.0);
	vec3 c = v < 0.5 ? mix(t, m, v * 2.0) : mix(m, l, v * 2.0 - 1.0);
	c *= 1.0 + grain * (hash(floor(lp * 0.5)) - 0.5) * 2.0;
	vec2 d = TEXTURE_PIXEL_SIZE * edge_px;
	float lit = clamp(a - texture(TEXTURE, UV - d).a, 0.0, 1.0);     // the edge facing up and left
	float dark = clamp(a - texture(TEXTURE, UV + d).a, 0.0, 1.0);    // the edge facing down and right
	float most = 1.0 / max(max(c.r, max(c.g, c.b)), 0.0001);
	c *= min(1.0 + glint * lit, most);
	c *= 1.0 - shade * dark;
	COLOR = vec4(c, ink.a * a);
}"
	return _gilt_sh


## Draws a heading in gold leaf (own: engraved in its own color instead: a player's name, PURGATORY).
## The engraving's depth is its own pass: a second label under the heading (meta "gilt_shadow"), the same words a
## little lower in GILT_SHADOW, kept the same as the heading at each of its redraws. It is not a text of its own: a
## check that walks every Label skips it by that meta. The heading remembers its leaf (meta "gilt": gold or own).
static func gilt(l: Label, own := false) -> void:
	if l.has_meta("gilt"):
		return
	if not own:
		l.add_theme_color_override("font_color", INK.title)
	var m := ShaderMaterial.new()
	m.shader = gilt_shader()
	m.set_shader_parameter("top", GILT_TOP)
	m.set_shader_parameter("mid", GILT_MID)
	m.set_shader_parameter("low", GILT_LOW)
	m.set_shader_parameter("own", 1.0 if own else 0.0)
	l.material = m
	l.set_meta("gilt", "own" if own else "gold")
	var sh := Label.new()
	sh.name = "GiltShadow"
	sh.show_behind_parent = true
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sh.set_meta("gilt_shadow", true)
	sh.add_theme_color_override("font_color", GILT_SHADOW)
	l.add_child(sh)
	var same := func() -> void:
		var fs: int = l.get_theme_font_size("font_size")
		m.set_shader_parameter("edge_px", clampf(fs / 40.0, 1.0, 2.5))
		var lh: float = float(l.get_line_height())
		var tall: float = lh * maxi(1, l.get_line_count())
		var y := 0.0
		if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
			y = (l.size.y - tall) * 0.5
		elif l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
			y = l.size.y - tall
		m.set_shader_parameter("y0", y)
		m.set_shader_parameter("line_h", maxf(lh, 1.0))
		if sh.get_theme_font("font") != l.get_theme_font("font"):
			sh.add_theme_font_override("font", l.get_theme_font("font"))
		if sh.get_theme_font_size("font_size") != fs:
			sh.add_theme_font_size_override("font_size", fs)
		for k in ["text", "horizontal_alignment", "vertical_alignment", "autowrap_mode", "clip_text", "uppercase", "visible_ratio", "text_overrun_behavior"]:
			if sh.get(k) != l.get(k):
				sh.set(k, l.get(k))
		var at := Vector2(0, maxi(1, roundi(fs / 26.0)))
		if sh.position != at:
			sh.position = at
		if sh.size != l.size:
			# Stage 12h: a size is clamped to the cached minimum size, and a Label does not always drop that cache when its
			# autowrap changes (a title made wrapped, then set to one line: the shadow kept its wrapped height, 867 px
			# under a 55 px title, and its centered words drew 135 pt lower). Refresh the cache first.
			sh.update_minimum_size()
			sh.size = l.size
			# (before its first layout the heading is 0 x 0, under any label's minimum: nothing to match yet)
			var least := sh.get_combined_minimum_size()
			if not sh.size.is_equal_approx(l.size) and l.size.x >= least.x and l.size.y >= least.y:   # a place between pixels rounds in the last digit
				push_error("Kit.gilt: the shadow of ‘%s’ is %s, its heading %s" % [l.text, sh.size, l.size])
	same.call()
	l.draw.connect(same)


## A piece's picture, loaded once. A missing picture is an error, said loudly: nothing falls back to a flat box.
static func tex(piece: String) -> Texture2D:
	if not _tex.has(piece):
		var t: Texture2D = PerfReadout.load_timed(DIR + piece + ".png", "kit " + piece) if NAMES.has(piece) else null
		if t == null:
			push_error("Kit: no picture for the piece ‘%s’ (%s%s.png; make it with tools/kit_pieces.py)" % [piece, DIR, piece])
		_tex[piece] = t
	return _tex[piece]


## A piece as a StyleBox.
## - Pills, the frame and the insets: three slices, scaled to the box's height, the ends kept.
## - The panel (panel_k > 0): nine slices, its corners and rim at panel_k viewport units a pixel; its wood and its
##   sides repeat at that size and are never stretched (_nine).
## - rim: a second picture over the first in rim_tone (rim_tint over an inset).
## - slim (slim > 0): a pill, an inset or the rim drawn as nine slices with small corners, so a strip, a plate or a
##   choice button has a thin rim and its words have the box (a pill's rim at a strip's 44 pt took the words' room).
##   Its wood repeats at the panel's size (SLIM_GRAIN); its thin rim stretches along its length.
class Piece extends StyleBox:
	var piece := ""
	var tex: Texture2D
	var cap_px := 112.0
	var panel_k := 0.0
	var tone := Color.WHITE
	var rim: Texture2D
	var rim_tone := Color.WHITE
	var inner := 0.0         # pixels cut from every side of the picture (an inset drawn to fill its box: Kit.fill)
	var slim := 0.0          # slim when > 0: the pill's corners at this many viewport units a pixel, its sides stretched
	var row_px := 80.0       # ... a slim corner's rows (Kit.SLIM_ROW)

	## Which set the pieces are drawn from (ui/table/final_look.gd sets it). A piece asks as it is drawn, so a page already
	## on the screen changes its set with a redraw.
	static var ashen := false
	static var _ash := {}

	## The picture a piece wears now: its everyday one, or its ashen twin while the final round's look is on.
	static func worn(piece: String, everyday: Texture2D) -> Texture2D:
		if not ashen or ASH_SAME.has(piece) or everyday == null:
			return everyday
		if not _ash.has(piece):
			var t: Texture2D = PerfReadout.load_timed(ASH_DIR + piece + ".png", "kit ash " + piece)
			if t == null:
				push_error("Kit: no ashen picture for the piece ‘%s’ (make it with tools/ashen_look.py)" % piece)
				t = everyday
			_ash[piece] = t
		return _ash[piece]

	func _draw(ci: RID, rect: Rect2) -> void:
		if tex == null:
			return
		var pic: Texture2D = worn(piece, tex)
		if panel_k > 0.0:
			_nine(ci, rect, pic, tone, cap_px, cap_px, panel_k, panel_k, true)
			return
		if slim > 0.0:
			_nine(ci, rect, pic, tone, cap_px, row_px, slim, slim * SLIM_GRAIN, false)
			if rim != null:
				_nine(ci, rect, rim, rim_tone, cap_px, row_px, slim)
			return
		_three(ci, rect, pic, tone)
		if rim != null:
			_three(ci, rect, rim, rim_tone)

	func _three(ci: RID, rect: Rect2, t: Texture2D, col: Color) -> void:
		var ts: Vector2 = t.get_size()
		var sh: float = ts.y - 2.0 * inner                 # the rows drawn
		var k: float = rect.size.y / sh
		var cap: float = minf(cap_px, ts.x * 0.5)
		var cw: float = cap - inner                        # an end's columns drawn
		var dw: float = minf(cw * k, rect.size.x * 0.5)    # a box narrower than two ends: the ends meet
		var p: Vector2 = rect.position
		var id: RID = t.get_rid()
		RenderingServer.canvas_item_add_texture_rect_region(ci, Rect2(p, Vector2(dw, rect.size.y)), id, Rect2(inner, inner, cw, sh), col)
		if rect.size.x - 2.0 * dw > 0.0:
			RenderingServer.canvas_item_add_texture_rect_region(ci, Rect2(p + Vector2(dw, 0), Vector2(rect.size.x - 2.0 * dw, rect.size.y)), id, Rect2(cap, inner, ts.x - 2.0 * cap, sh), col)
		RenderingServer.canvas_item_add_texture_rect_region(ci, Rect2(p + Vector2(rect.size.x - dw, 0), Vector2(dw, rect.size.y)), id, Rect2(ts.x - cap, inner, cw, sh), col)

	## Nine slices: the corners (mx by my pixels of the picture) at k viewport units a pixel, the sides and the middle
	## between them. A box smaller than two corners: the corners shrink to meet.
	## g > 0 (Ben, 2026-12-06: "Tile the wood (Rec.)"): the middle is not stretched, its wood repeats at g viewport units
	## a pixel (the wood's own size), mirrored at every join so the grain runs on (spans). edges: the sides repeat along
	## their length the same way (the panel, whose rim is at the wood's scale); else they stretch (a slim piece's rim).
	func _nine(ci: RID, rect: Rect2, t: Texture2D, col: Color, mx: float, my: float, k: float, g := 0.0, edges := false) -> void:
		var ts: Vector2 = t.get_size()
		var f: float = minf(1.0, minf(rect.size.x * 0.5 / (mx * k), rect.size.y * 0.5 / (my * k)))
		var cx: float = mx * k * f
		var cy: float = my * k * f
		var xs := [0.0, mx, ts.x - mx, ts.x]
		var ys := [0.0, my, ts.y - my, ts.y]
		var dx := [0.0, cx, rect.size.x - cx, rect.size.x]
		var dy := [0.0, cy, rect.size.y - cy, rect.size.y]
		var id: RID = t.get_rid()
		for j in 3:
			for i in 3:
				var to := Rect2(rect.position + Vector2(dx[i], dy[j]), Vector2(dx[i + 1] - dx[i], dy[j + 1] - dy[j]))
				if to.size.x <= 0.0 or to.size.y <= 0.0:
					continue
				var from := Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j])
				var gx: float = g if i == 1 and (j == 1 or edges) else 0.0
				var gy: float = g if j == 1 and (i == 1 or edges) else 0.0
				if gx <= 0.0 and gy <= 0.0:
					RenderingServer.canvas_item_add_texture_rect_region(ci, to, id, from, col)
					continue
				for q in tiles(to, from, gx, gy):
					var d: Rect2 = q[0]
					var u: Rect2 = q[1]   # the picture's pixels; a mirrored tile's size is negative
					RenderingServer.canvas_item_add_polygon(ci,
						PackedVector2Array([d.position, Vector2(d.end.x, d.position.y), d.end, Vector2(d.position.x, d.end.y)]),
						PackedColorArray([col]),
						PackedVector2Array([u.position / ts, Vector2(u.end.x, u.position.y) / ts, u.end / ts, Vector2(u.position.x, u.end.y) / ts]), id)

	## The tiles that fill the box to with the picture's part from: each [where it is drawn, which pixels it shows].
	## gx, gy: viewport units a pixel along x and y (0: that way is stretched over the whole box, as before).
	## The tests read this.
	static func tiles(to: Rect2, from: Rect2, gx: float, gy: float) -> Array:
		var out := []
		for r in spans(to.size.y, from.size.y * gy):
			for c in spans(to.size.x, from.size.x * gx):
				out.append([Rect2(to.position + Vector2(c[0], r[0]), Vector2(c[1], r[1])),
					Rect2(from.position + Vector2(c[2], r[2]) * from.size, Vector2(c[3] - c[2], r[3] - r[2]) * from.size)])
		return out

	## One way of the tiling: the pieces that fill a length with a tile this long, each [where it starts, how long, the
	## tile's part it starts at, the part it ends at] (parts 0 to 1; ending before it starts is a mirrored piece).
	## The wood runs on across every join, and the first piece starts and the last ends as the picture does, so both
	## meet the corners: whole tiles, every other one mirrored, an odd number of them; what is left over is two equal
	## pieces that run back from the tile's end and out to it again. Nothing is drawn larger or smaller than the tile,
	## but for a length shorter than one tile, where the tile is squeezed to fit (as it always was), and tile 0 (stretch).
	static func spans(length: float, tile: float) -> Array:
		if tile <= 0.0 or length <= tile:
			return [[0.0, length, 0.0, 1.0]] if length > 0.0 else []
		var n: int = int(floor(length / tile + 0.0001))
		if n % 2 == 0:
			n -= 1
		var out := []
		for i in n:
			out.append([i * tile, tile, 0.0, 1.0] if i % 2 == 0 else [i * tile, tile, 1.0, 0.0])
		var half: float = (length - n * tile) * 0.5
		if half > 0.0005:
			out.append([n * tile, half, 1.0, 1.0 - half / tile])
			out.append([n * tile + half, half, 1.0 - half / tile, 1.0])
		return out


## The StyleBox of a piece. pad: its content margins (x, y), viewport units. rim_tone: a color for rim_tint over it
## (null for none). pt_k: viewport units a point (the panel's scale). slim: viewport units a pixel for a slim piece.
static func style(piece: String, tone := Color.WHITE, pad := Vector2.ZERO, rim_tone = null, pt_k := 1.0, slim := 0.0) -> Piece:
	var sb := Piece.new()
	sb.piece = piece
	sb.slim = slim
	sb.row_px = SLIM_ROW
	sb.tex = tex(piece)
	sb.tone = tone
	if piece == "frame_gold":
		sb.cap_px = FRAME_CAP
	elif piece == "panel_pewter" or piece == "panel_pewter_rim":   # the rim: its metal alone (Stage 12g, the felt's frame)
		sb.cap_px = PANEL_MARGIN
		sb.panel_k = ART_PT * pt_k
	else:
		sb.cap_px = PILL_CAP
	if rim_tone != null:
		sb.rim = tex("rim_tint")
		sb.rim_tone = rim_tone
	sb.set_content_margin(SIDE_LEFT, pad.x)
	sb.set_content_margin(SIDE_RIGHT, pad.x)
	sb.set_content_margin(SIDE_TOP, pad.y)
	sb.set_content_margin(SIDE_BOTTOM, pad.y)
	return sb


## An inset (inset_wood, inset_danger) drawn to fill its box: the picture's clear margin, where a pill has its rim, is
## cut off. For a plate or a tag, which is small; the "Always on" token keeps the margin, so it sits inside its slot.
const INSET_MARGIN := 38.0   # pixels: the pill's rim and shadow around the wood (tools/kit_pieces.py: 109.5 - 71.5)


static func fill(piece: String, tone := Color.WHITE, pad := Vector2.ZERO) -> Piece:
	var sb := style(piece, tone, pad)
	sb.inner = INSET_MARGIN
	return sb


## Where a piece's words may start, from its end, for a box h tall (viewport units): on the wood, inside the rim.
static func wood(piece: String, h: float) -> float:
	return h * (FRAME_WOOD if piece == "frame_gold" else PILL_WOOD)


## Dresses a button in a piece: at rest, pressed (15% darker) and disabled (the piece at 45%; the words keep their own
## disabled color). h: the button's height, viewport units (its margins come from it). rim_tone: as in style.
## lit: the chosen look. The button remembers its piece (meta "piece": the tests and the box count read it).
## whole: the caller dims the whole button when it is off (a token, a choice), so its disabled look is its rest look.
## slim: viewport units a pixel for a slim piece (0: the pill at the button's height).
static func button(b: Button, piece: String, h: float, rim_tone = null, lit := false, whole := false, slim := 0.0) -> void:
	var pad := Vector2(SLIM_WOOD * slim if slim > 0.0 else wood(piece, h), 0)
	var at_rest := Color(LIT, LIT, LIT) if lit else Color.WHITE
	var rest := style(piece, at_rest, pad, rim_tone, 1.0, slim)
	b.add_theme_stylebox_override("normal", rest)
	b.add_theme_stylebox_override("hover", rest)
	b.add_theme_stylebox_override("pressed", style(piece, Color(at_rest.r * PRESSED, at_rest.g * PRESSED, at_rest.b * PRESSED), pad, _darker(rim_tone), 1.0, slim))
	b.add_theme_stylebox_override("disabled", rest if whole else style(piece, Color(1, 1, 1, OFF), pad, _faded(rim_tone), 1.0, slim))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.set_meta("piece", piece)
	if lit:
		b.set_meta("lit", true)


static func _darker(c):
	return null if c == null else Color(c.r * PRESSED, c.g * PRESSED, c.b * PRESSED, c.a)


static func _faded(c):
	return null if c == null else Color(c.r, c.g, c.b, c.a * OFF)


## How far in from its left or right side the panel's corner ornaments reach, viewport units, on a panel sz big
## (viewport units) at pt_k viewport units a point: its corners shrink to meet on a box under two corners (Piece._nine),
## and their ornaments with them. Words kept this far in from each side stay inside the frame's inner edge.
static func panel_reach(sz: Vector2, pt_k := 1.0) -> float:
	return PANEL_REACH * _panel_k(sz, pt_k)


## ... and how far down from its top, or up from its bottom, its rim reaches.
static func panel_rim(sz: Vector2, pt_k := 1.0) -> float:
	return PANEL_RIM * _panel_k(sz, pt_k)


## ... and how far down from its rect's top its drawn metal starts (the card's edge as seen).
static func panel_metal(sz: Vector2, pt_k := 1.0) -> float:
	return PANEL_METAL * _panel_k(sz, pt_k)


## Viewport units a pixel of the panel's corners on a panel sz big.
static func _panel_k(sz: Vector2, pt_k: float) -> float:
	var k: float = ART_PT * pt_k
	return k * minf(1.0, minf(sz.x * 0.5 / (PANEL_MARGIN * k), sz.y * 0.5 / (PANEL_MARGIN * k)))


## Dresses a Panel or a PanelContainer in a piece.
static func panel(p: Control, piece: String, pad := Vector2.ZERO, rim_tone = null, pt_k := 1.0, tone := Color.WHITE, slim := 0.0) -> void:
	p.add_theme_stylebox_override("panel", style(piece, tone, pad, rim_tone, pt_k, slim))
	p.set_meta("piece", piece)


## The shine on the gold frame (Ben, 2026-12-06: "Wood + rim + shine (Rec.)"): the main menu's pale-gold band, the one
## that crosses PLAY, crossing the button's gold metal left to right every few seconds. The room's numbers (how wide,
## how long, how often) are passed in by the screen from ui/room.gd, so the two stay in step; how strong is the kit's
## own (FRAME_SHINE, 0.8: chat recommended it and Ben approved it on 2026-12-06; the main menu's shine as it is).
## One clock, no tween and no shader TIME: the band's place is worked out from the engine's ticks (Time.get_ticks_msec,
## as the candlelight behind the board does), so every button is in step and a redraw does not restart it.
## Held (Reduce Motion, headless, TableScreen.still): no band, or the band at still_at (the contrast check's brightest).
class Shine extends Control:
	var tex: Texture2D
	var cap_px := 200.0
	var band := 0.3
	var cross_s := 1.1
	var every_s := 5.5
	var gain := 0.8
	var still_at := -1.0
	var at := -1.0
	var held := true:
		set(v):
			held = v
			set_process(not v)
			_place(0.0)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# anchors and offsets: set_anchors_preset alone keeps the size the control has now, and the button gets its
		# size after this (until Stage 7c the shine was drawn at that stale size: its lower rim's light across the words)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if material != null:
			material.set_shader_parameter("band", band)
			material.set_shader_parameter("gain", gain)
		resized.connect(_wide)
		_wide()
		set_process(not held)
		_place(0.0)

	func _wide() -> void:
		if material != null:
			material.set_shader_parameter("wide", maxf(size.x, 1.0))

	func _process(_d: float) -> void:
		_place(Time.get_ticks_msec() / 1000.0)

	func _place(t: float) -> void:
		at = still_at if held else pos_at(t)
		if material != null:
			material.set_shader_parameter("at", at)

	## The band's middle at time t, in the button's widths from its left edge (it starts and ends half a band outside);
	## -1 between two crossings.
	func pos_at(t: float) -> float:
		var u: float = fmod(t, every_s) / cross_s
		return -1.0 if u >= 1.0 else lerpf(-band * 0.5, 1.0 + band * 0.5, u)

	func _draw() -> void:
		if tex == null:
			return
		var pic: Texture2D = Piece.worn("frame_gold", tex)
		var ts: Vector2 = pic.get_size()
		var k: float = size.y / ts.y
		var dw: float = minf(cap_px * k, size.x * 0.5)
		draw_texture_rect_region(pic, Rect2(0, 0, dw, size.y), Rect2(0, 0, cap_px, ts.y))
		if size.x - 2.0 * dw > 0.0:
			draw_texture_rect_region(pic, Rect2(dw, 0, size.x - 2.0 * dw, size.y), Rect2(cap_px, 0, ts.x - 2.0 * cap_px, ts.y))
		draw_texture_rect_region(pic, Rect2(size.x - dw, 0, dw, size.y), Rect2(ts.x - cap_px, 0, cap_px, ts.y))


static var _shine_sh: Shader


## The shine's shader: the frame's picture drawn again, added over it, only inside the band and only on its metal (the
## bright gold; the wood under the words takes none, so the words' contrast does not change). At the band's middle the
## metal goes gain of the way to pale gold, so it is never lighter than pale (Stage 7c: adding a share of the metal's
## own color, as before, could not be seen on gold that is already bright). metal: the picture's wood is never lighter
## than METAL_FROM (measured on frame_gold.png; a new picture means measuring it again), so nothing under it is lit.
static func shine_shader() -> Shader:
	if _shine_sh == null:
		_shine_sh = Shader.new()
		_shine_sh.code = "shader_type canvas_item;
render_mode blend_add;
uniform float at = -1.0;        // the band's middle, in the button's widths (-1: none)
uniform float band = 0.3;       // the band's width, in the button's widths
uniform float gain = 0.8;       // how far the metal goes to pale at the band's middle (0 none, 1 all the way)
uniform float wide = 100.0;     // the button's width, viewport units
uniform float metal_from = 0.34;   // the picture's wood is darker than this; the gold's lit faces are lighter
uniform float metal_to = 0.5;
uniform vec3 pale : source_color = vec3(1.0, 0.93, 0.74);
varying float x;
void vertex() {
	x = VERTEX.x;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float b = (1.0 - smoothstep(0.0, band * 0.5, abs(x / wide - at))) * step(-0.5, at);
	float lum = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
	float metal = smoothstep(metal_from, metal_to, lum);
	COLOR = vec4(max(pale - c.rgb, vec3(0.0)) * gain * b * metal, c.a);
}"
	return _shine_sh


## Puts the shine on a control that wears the gold frame. Returns it (the control keeps it under the meta "shine").
static func shine(b: Control, held: bool, still_at := -1.0) -> Shine:
	var sh := Shine.new()
	sh.tex = tex("frame_gold")
	sh.cap_px = FRAME_CAP
	sh.still_at = still_at
	sh.held = held
	sh.set_meta("kit_shine", true)
	var m := ShaderMaterial.new()
	m.shader = shine_shader()
	sh.material = m
	b.add_child(sh)
	b.set_meta("shine", sh)
	return sh

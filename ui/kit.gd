## The painted kit (Stage 7b; Ben's card answers, 2026-12-06: "Yes, with my fixes (Rec.)"): the one set of pieces every
## control, strip, plate and card of the game is drawn from. Preloaded as Kit by ui/table_screen.gd; no screen has a
## look of its own. The pictures are made by tools/kit_pieces.py from the Sin pick's Take frame and rules panel
## (assets/art/ui/picker/), into assets/art/ui/kit/.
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
extends RefCounted

const DIR := "res://assets/art/ui/kit/"
const NAMES := ["frame_gold", "pill_gold", "pill_pewter", "pill_danger", "inset_wood", "inset_danger", "rim_tint", "panel_pewter"]
const PIC_H := 219.0          # a pill's or the frame's height, pixels (the Take frame's)
const PILL_CAP := 112.0       # a pill's round end, pixels of its picture: kept, the middle stretches
const FRAME_CAP := 200.0      # the gold frame's end (the fleur and the round end), pixels
const FRAME_WOOD := 0.58      # where the gold frame's wood starts, from its end, in button heights (the words stay on the wood)
const PILL_WOOD := 0.16       # ... and a pill's (its rim)
const PANEL_MARGIN := 112.0   # the panel's corners and rim, pixels: kept at their size
const ART_PT := 64.0 / 219.0  # points per pixel of the panel: the Take frame's scale (64 pt tall)
const PANEL_PAD := Vector2(26.0, 30.0)   # inside the panel's rim and corners, points
const SLIM_ROW := 80.0        # a slim piece's corner: this many of the pill's rows (its round end's top), the rest of the end stretches
const SLIM_STRIP := 0.09      # a slim piece's scale, points a pixel: a strip and a choice button (a 2.5 pt rim, 10 pt corners; two lines of 16 clear it in a 44 pt strip)
const SLIM_PLATE := 0.08      # ... and a plate (22 pt tall: a 2 pt rim)
const SLIM_GRAIN := ART_PT / SLIM_STRIP   # a slim piece's wood: this many times its rim's scale, so a strip's and a choice button's wood is at the panel's size (a plate's, drawn smaller, is 11% under it)
const SLIM_WOOD := 40.0       # where a slim piece's wood starts, pixels from its edge (the rim and its shadow)
const OFF := 0.45
const PRESSED := 0.85
const LIT := 1.3

static var _tex := {}


## A piece's picture, loaded once. A missing picture is an error, said loudly: nothing falls back to a flat box.
static func tex(piece: String) -> Texture2D:
	if not _tex.has(piece):
		var t: Texture2D = load(DIR + piece + ".png") if NAMES.has(piece) else null
		if t == null:
			push_error("Kit: no picture for the piece '%s' (%s%s.png; make it with tools/kit_pieces.py)" % [piece, DIR, piece])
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

	func _draw(ci: RID, rect: Rect2) -> void:
		if tex == null:
			return
		if panel_k > 0.0:
			_nine(ci, rect, tex, tone, cap_px, cap_px, panel_k, panel_k, true)
			return
		if slim > 0.0:
			_nine(ci, rect, tex, tone, cap_px, row_px, slim, slim * SLIM_GRAIN, false)
			if rim != null:
				_nine(ci, rect, rim, rim_tone, cap_px, row_px, slim)
			return
		_three(ci, rect, tex, tone)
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
	elif piece == "panel_pewter":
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


## Dresses a Panel or a PanelContainer in a piece.
static func panel(p: Control, piece: String, pad := Vector2.ZERO, rim_tone = null, pt_k := 1.0, tone := Color.WHITE, slim := 0.0) -> void:
	p.add_theme_stylebox_override("panel", style(piece, tone, pad, rim_tone, pt_k, slim))
	p.set_meta("piece", piece)


## The piece a control wears ("" for none).
static func piece_of(c: Control) -> String:
	return str(c.get_meta("piece", ""))


## The shine on the gold frame (Ben, 2026-12-06: "Wood + rim + shine (Rec.)"): the main menu's pale-gold band, the one
## that crosses PLAY, crossing the button's gold metal left to right every few seconds. The room's numbers (how wide,
## how long, how often, how strong) are passed in by the screen from ui/room.gd, so the two stay in step.
## One clock, no tween and no shader TIME: the band's place is worked out from the engine's ticks (Time.get_ticks_msec,
## as the candlelight behind the board does), so every button is in step and a redraw does not restart it.
## Held (Reduce Motion, headless, TableScreen.still): no band, or the band at still_at (the contrast check's brightest).
class Shine extends Control:
	var tex: Texture2D
	var cap_px := 200.0
	var band := 0.3
	var cross_s := 1.1
	var every_s := 5.5
	var gain := 0.18
	var still_at := -1.0
	var at := -1.0
	var held := true:
		set(v):
			held = v
			set_process(not v)
			_place(0.0)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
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
		var ts: Vector2 = tex.get_size()
		var k: float = size.y / ts.y
		var dw: float = minf(cap_px * k, size.x * 0.5)
		draw_texture_rect_region(tex, Rect2(0, 0, dw, size.y), Rect2(0, 0, cap_px, ts.y))
		if size.x - 2.0 * dw > 0.0:
			draw_texture_rect_region(tex, Rect2(dw, 0, size.x - 2.0 * dw, size.y), Rect2(cap_px, 0, ts.x - 2.0 * cap_px, ts.y))
		draw_texture_rect_region(tex, Rect2(size.x - dw, 0, dw, size.y), Rect2(ts.x - cap_px, 0, cap_px, ts.y))


static var _shine_sh: Shader


## The shine's shader: the frame's picture drawn again, added over it, only inside the band and only on its metal (the
## bright gold; the dark wood under the words takes none, so the words' contrast does not change).
static func shine_shader() -> Shader:
	if _shine_sh == null:
		_shine_sh = Shader.new()
		_shine_sh.code = "shader_type canvas_item;
render_mode blend_add;
uniform float at = -1.0;        // the band's middle, in the button's widths (-1: none)
uniform float band = 0.3;       // the band's width, in the button's widths
uniform float gain = 0.18;      // how much lighter the metal is at the band's middle
uniform float wide = 100.0;     // the button's width, viewport units
uniform vec3 pale : source_color = vec3(1.0, 0.93, 0.74);
varying float x;
void vertex() {
	x = VERTEX.x;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float b = (1.0 - smoothstep(0.0, band * 0.5, abs(x / wide - at))) * step(-0.5, at);
	float lum = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
	float metal = smoothstep(0.16, 0.42, lum);
	COLOR = vec4(mix(c.rgb, pale, 0.5) * gain * b * metal, c.a);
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

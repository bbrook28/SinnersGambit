## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the nested drawing classes (reached from outside as TableScreen._Name).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/statics.gd extends this file.
extends "res://ui/table/base.gd"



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
				SoftLight.ember(self, c + Vector2(sin(float(j) * 2.1) * 2.0, 0.0), 2.0 + 1.5 * fade, col)




## The leader's silver frame on their window (Ben's cards, 2027-01-01: "Yes, everywhere (Recommended)" and "Build and commit"
## on the plain frame; "Remove the fleur de lis, they look bad"): a thin painted band along the arch, square at the foot, no
## ornaments (SpriteCook; PIC is the same left and right of its middle). Inside it, the color the window's own edge has now
## (edge_of: the turn's, a target's), which the band covers. All of it grows and shrinks with the window.
class _LeaderArch extends Control:
	const PIC := preload("res://assets/art/look/leader_frame.png")
	const PIC_WINDOW := Rect2(16, 16, 640, 820)   # where the window is in the picture: what is round it is the band's soft edge
	const AT_W := 78.0              # the window's width the two sizes below are for
	const EDGE_AT := 4.9            # the edge color's line: its middle from the window's edge, and its width
	const EDGE_WIDE := 2.6
	var edge_of: _Arch
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	## Where the picture is drawn in this control.
	func drawn() -> Rect2:
		var f := size / PIC_WINDOW.size
		return Rect2(-PIC_WINDOW.position * f, PIC.get_size() * f)
	func _draw() -> void:
		if edge_of != null and is_instance_valid(edge_of) and edge_of.width > 0.0 and edge_of.edge.a > 0.0:
			var w := _Arch.new()
			w.size = size
			var p := w.arch(EDGE_AT * size.x / AT_W)
			w.free()
			p.append(p[0])
			p.append(p[1])
			draw_polyline(p, edge_of.edge, EDGE_WIDE * size.x / AT_W, true)
		draw_texture_rect(PIC, drawn(), false)


## The round sign's three lines, at its right end (left: at its left): a tap anywhere on the sign opens the menu (Ben's card: "C but make sure
## it's visible", 2027-01-01). A thin rule parts them from the words.
class _MenuLines extends Control:
	const WIDE := 19.0
	const THICK := 3.0
	const STEP := 6.0
	var k := 1.0
	var left := false
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var c := size / 2.0
		for i in 3:
			draw_rect(Rect2(c.x - WIDE / 2.0 * k, c.y + ((i - 1) * STEP - THICK / 2.0) * k, WIDE * k, THICK * k), Kit.BONE)
		draw_rect(Rect2(size.x - 1.0 * k if left else 0.0, c.y - 11.0 * k, 1.0 * k, 22.0 * k), Color(Kit.BONE, 0.45))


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


## A hairline between a rival panel's plate and its tray (Stage 12g).
class _SeatRule extends Control:
	var col := Color.WHITE
	func _draw() -> void:
		draw_line(Vector2(0, size.y / 2.0), Vector2(size.x, size.y / 2.0), col, maxf(1.0, size.y))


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
	const GLOW_OUT := 1.3   # how far outside its rect the lit edge (glow) is drawn, in widths: _draw's 0.5 + 1.6 / 2
	## Where the red border along the screen's top ends, a point's room under it counted, in the canvas's own pixels
	## (_candlelight sets it): a lit window near it keeps its place and its glow is drawn thinner, all the way round (Ben's
	## card "Glow at the top border", 2026-12-31: "I'd trim the glow there, not move the page"). Guard: plum_look_test.
	static var border_foot := -INF
	var tex: Texture2D
	var fill := Color(0, 0, 0, 0)
	var edge := Color(0, 0, 0, 0)
	var width := 0.0
	var glow := false:
		set(v):
			glow = v
			set_notify_transform(v)
			queue_redraw()
	var _glow_drawn := 0.0
	## How far outside its rect the glow is drawn here, pixels: GLOW_OUT widths, or what the border over it leaves.
	func glow_out() -> float:
		var full: float = width * GLOW_OUT
		if not is_inside_tree():
			return full
		var at: Transform2D = get_global_transform()
		return clampf((at.origin.y - border_foot) / maxf(0.001, at.get_scale().y), 0.0, full)
	func _notification(what: int) -> void:
		if what == NOTIFICATION_TRANSFORM_CHANGED and glow and not is_equal_approx(glow_out(), _glow_drawn):
			queue_redraw()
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
	## frame 0. Its still (tex) if the Sin's frames are missing. The frame due now alone (Stage 11a: no blend).
	var live_sin := ""
	var live := false:
		set(v):
			live = v
			set_process(v)
	var live_hold := true
	var hold_tex := false   # the table (Stage 9): held, it draws its still (tex), not the frames' rest frame
	## Stage 10a (Ben, after 0.34.0: "portraits have a bit of fuzz when they animate"): a window is drawn smaller than its
	## art (at 4 players on an iPhone about 255 px from a 640 x 820 frame), and without mipmaps each new frame aliased in
	## its own way, so the picture crawled as it moved. The frames and the stills are imported with mipmaps and drawn with
	## them. tests/table_stage9_11_test.gd's test_stage10a fails if a frame, a still or this filter loses them.
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _process(d: float) -> void:
		var moving: bool = live and not live_hold and SinLive.focused == live_sin and is_visible_in_tree()
		if moving:
			SinLive.advance(d)
			queue_redraw()
	func _draw() -> void:
		if not outline_only:
			var lp = SinLive.of(live_sin) if live and live_sin != "" else null
			if lp != null and not lp.broken and not (hold_tex and live_hold and tex != null):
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
				# a band from 0.3 widths inside its rect to glow_out() outside
				_glow_drawn = glow_out()
				var band: float = width * 0.3 + _glow_drawn
				var g := arch(width * 0.3 - band / 2.0)
				g.append(g[0])
				draw_polyline(g, Color(edge, 0.3), band, true)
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

	## #86: a soft light (or puff, tex) of this reach at c, kept inside this node's rect as dot does.
	func soft(on: CanvasItem, c: Vector2, reach_px: float, col: Color, tex: Texture2D = null) -> void:
		if col.a <= 0.003 or reach_px <= 0.2:
			return
		reach_px = minf(reach_px, minf(size.x, size.y) * 0.5)
		c = Vector2(clampf(c.x, reach_px, size.x - reach_px), clampf(c.y, reach_px, size.y - reach_px))
		SoftLight.glow(on, c, reach_px, col, tex)
		var r := Rect2(c - Vector2(reach_px, reach_px), Vector2(reach_px, reach_px) * 2.0)
		drawn = r if drawn.size == Vector2.ZERO else drawn.merge(r)

	## #86: an ember of radius rad at c, its halo inside this node's rect, with its tail unless the tail would leave it.
	func spark(on: CanvasItem, c: Vector2, rad: float, col: Color, tail: Vector2) -> void:
		if col.a <= 0.003 or rad <= 0.2:
			return
		var h: float = minf(rad * SoftLight.EMBER_HALO, minf(size.x, size.y) * 0.5)
		c = Vector2(clampf(c.x, h, size.x - h), clampf(c.y, h, size.y - h))
		var r := Rect2(c - Vector2(h, h), Vector2(h, h) * 2.0)
		var far := Rect2(c + tail - Vector2(h, h), Vector2(h, h) * 2.0)
		if Rect2(Vector2.ZERO, size).encloses(far):
			r = r.merge(far)
		else:
			tail = Vector2.ZERO
		SoftLight.ember(on, c, rad, col, tail)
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
				var dx: float = (SoftLight.lane((i * 3 + 1) % 4 if puffs == 4 else i, puffs, rng.randf()) - 0.5) * 0.3 * side
				var ph: float = rng.randf() * TAU
				var u: float = clampf((t - t0) / (1.0 - t0), 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var c: Vector2 = core.get_center() + Vector2(dx * (0.5 + 0.9 * u) + sin(u * 5.0 + ph) * (0.03 + 0.1 * u) * side, -0.1 * side - rise * side * u)
				var col: Color = Kit.MUTED
				col.a = 0.56 * sin(PI * u)
				var reach_px: float = minf(side * (0.16 + 0.16 * u), minf(size.x, size.y) / 3.0)
				var box := Vector2(reach_px, reach_px) * 1.5   # a leaning wisp stays inside this
				c = c.clamp(box, size - box)
				SoftLight.wisp(self, c, reach_px, sin(u * 5.0 + ph + 0.8) * 0.45, col)
				var wr := Rect2(c - box, box * 2.0)
				drawn = wr if drawn.size == Vector2.ZERO else drawn.merge(wr)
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
			# #86: a wide candlelit light and a smaller pale gold one, together as strong as the five discs they replace
			soft(on, mid, flare * side * 0.5, Color(candle, g * 0.8))
			soft(on, mid, flare * side * 0.4, Color(Kit.GILT_TOP, g * 0.45))
			for i in embers:
				var t0: float = rng.randf() * 0.15
				var ang: float = rng.randf() * TAU
				var r0: float = rng.randf() * 0.25 * side
				ang = SoftLight.lane(i, embers, ang / TAU) * TAU
				t0 = fposmod(t0 / 0.15 * 0.3 + i * 0.618034, 1.0) * 0.15
				r0 = fposmod(r0 / (0.25 * side) * 0.3 + i * 0.754878, 1.0) * 0.25 * side
				var sz: float = (0.7 + 0.6 * rng.randf()) * ember_r * side
				var u: float = clampf((t - t0) / 0.75, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var out: float = r0 + spread * side * (1.0 - (1.0 - u) * (1.0 - u))
				var c: Vector2 = mid + Vector2(cos(ang), sin(ang)) * out + Vector2(0, -0.15 * side * u)
				var col: Color = Kit.GILT_TOP.lerp(Kit.GOLD, u).lerp(candle, u * u)
				col.a = (1.0 - u) * 0.9
				spark(on, c, sz * (1.0 - 0.5 * u), col, -Vector2(cos(ang), sin(ang)) * spread * side * 0.35 * (1.0 - u))
		else:
			# the burn's embers: from the die's face, rising and flickering out
			for i in embers:
				var t0: float = rng.randf() * 0.4
				var rx: float = rng.randf()
				var ry: float = rng.randf()
				var ap: Vector3 = SoftLight.apart(i, embers, 0.5, Vector3(rx, ry, t0 / 0.4))
				t0 = ap.z * 0.4
				var start: Vector2 = core.position + Vector2(ap.x, 0.3 + 0.7 * ap.y) * side
				var up: float = rise * side * (0.6 + 0.4 * rng.randf())
				var ph: float = rng.randf() * TAU
				var sz: float = (0.7 + 0.6 * rng.randf()) * ember_r * side
				var u: float = clampf((t - t0) / (1.0 - t0), 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var c: Vector2 = start + Vector2(sin(u * TAU + ph) * 0.08 * side, -up * u)
				var col: Color = Kit.GILT_TOP.lerp(candle, u)
				col.a = (1.0 - u) * (0.75 + 0.25 * sin(u * 40.0 + ph))
				spark(on, c, sz * (1.0 - 0.6 * u), col, Vector2(0.0, minf(up * u, sz * 5.0)))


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
		# #86: the round flare's two soft lights, each drawn out to the token's shape
		for part in [[1.0, Color(candle, g * 0.7)], [0.8, Color(Kit.GILT_TOP, g * 0.55)]]:
			var grow: float = (flare * float(part[0]) - 1.0) * h * 0.5
			var r: Rect2 = core.grow(grow).intersection(Rect2(Vector2.ZERO, size))
			if r.size.x <= 0.5 or r.size.y <= 0.5 or g <= 0.003:
				continue
			SoftLight.pill(on, r, part[1])
			drawn = r if drawn.size == Vector2.ZERO else drawn.merge(r)
		var run: float = maxf(0.0, core.size.x - h)   # the pill's straight length, between its round ends
		for i in embers:
			var t0: float = rng.randf() * 0.15
			var ang: float = rng.randf() * TAU
			var along: float = (rng.randf() - 0.5) * run
			ang = SoftLight.lane(i, embers, ang / TAU) * TAU
			t0 = fposmod(t0 / 0.15 * 0.3 + i * 0.618034, 1.0) * 0.15
			along = cos(ang) * run * 0.5
			var sz: float = (0.7 + 0.6 * rng.randf()) * ember_r * h
			var u: float = clampf((t - t0) / 0.75, 0.0, 1.0)
			if u <= 0.0 or u >= 1.0:
				continue
			var dir := Vector2(cos(ang), sin(ang))
			var out: float = h * 0.4 + spread * h * (1.0 - (1.0 - u) * (1.0 - u))
			var c: Vector2 = mid + Vector2(along, 0.0) + dir * out + Vector2(0, -0.15 * h * u)
			var col: Color = Kit.GILT_TOP.lerp(Kit.GOLD, u).lerp(candle, u * u)
			col.a = (1.0 - u) * 0.9
			spark(on, c, sz * (1.0 - 0.5 * u), col, -dir * spread * h * 0.35 * (1.0 - u))


class _EmberLight extends Control:
	var of: _Ember
	func _draw() -> void:
		if of != null and is_instance_valid(of):
			of.draw_light(self)


## Takes every tap on the page but over the hole (the Menu): the engine asks _has_point before it gives a Control a tap.
class _CardBlock extends Control:
	var hole := Rect2()
	func _has_point(p: Vector2) -> bool:
		return not hole.has_point(p)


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


## A node that calls `each` once a frame while it is in the tree (the ledger card's fade follows its rows' window, which
## moves while the card rises in).
class _EveryFrame extends Node:
	var each: Callable
	func _process(_d: float) -> void:
		if each.is_valid():
			each.call()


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
			SoftLight.ember(self, Vector2(x, y), 1.6 * k, Color(col.lightened(0.35), 0.85 * sin(ph * PI)), Vector2(0.0, 6.0 * k * ph))


## #86, thrown onto the table (Ben's card): the rolled dice in the air. Each die is a small solid die (six painted faces,
## turned in code) that comes up from under the table's near rim, arcs over the open felt and drops into its place, where
## its own face takes over (_die_land). This node is the felt's open part (_throw_box) and cuts off what leaves it, so a
## die never crosses the score bar or the rim. Drawn only while a die is in the air; takes no taps.
class _Throw extends Control:
	const SPIN := 4.7          # radians a die turns through on its way, on top of a quarter turn each way
	const FACE_CUT := 0.16     # a face's corners, cut as the painted dice are rounded
	const BONE_COL := Color(0.80, 0.70, 0.54)
	var dice: Array = []       # {die: the die in the row, face, carved, dim, u: 0 to 1 in the air (below 0: not yet), side, hand: 0..1 across, turn: -1 or 1}
	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _draw() -> void:
		for pass_n in 2:   # every shadow, then every die
			for q in dice:
				var u: float = q.u
				if u <= 0.0 or u >= 1.0 or not is_instance_valid(q.die):
					continue
				var side: float = q.side
				var to: Vector2 = get_global_transform().affine_inverse() * (q.die.get_global_rect().get_center())
				var from := Vector2(lerpf(size.x * 0.5, to.x, 0.45) + float(q.turn) * side * 0.4, size.y + side * 0.8)
				var ground: Vector2 = from.lerp(to, u)
				var up: float = 4.0 * u * (1.0 - u)
				var lift: float = side * 1.5 * up
				if pass_n == 0:
					var reach: float = side * (0.75 + 0.35 * up)
					SoftLight.glow(self, ground + Vector2(0.0, side * 0.06), reach, Color(0, 0, 0, 0.75 * (1.0 - 0.55 * up)))
				else:
					_cube(ground - Vector2(0.0, lift), side * lerpf(1.3, 1.0, u * u), q)
	## The die turned: at u 1 its face is square to the table, exactly the painted face's place and size.
	func _cube(at: Vector2, side: float, q: Dictionary) -> void:
		var left: float = 1.0 - float(q.u)
		var b := Basis(Vector3(1.0, 0.35 * float(q.turn), 0.0).normalized(), -SPIN * left) * Basis(Vector3(0, 0, 1), 0.9 * float(q.turn) * left)
		var f: int = q.face
		var rest: Array = [1, 2, 3, 4, 5, 6].filter(func(n): return n != f and n != 7 - f)
		var sides := [[f, Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [7 - f, Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)],
			[rest[0], Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], [7 - rest[0], Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
			[rest[1], Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], [7 - rest[1], Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)]]
		var h: float = side * 0.5
		var quads: Array = []
		var all := PackedVector2Array()
		for s6 in sides:
			var n: Vector3 = b * (s6[1] as Vector3)
			if n.z <= 0.01:
				continue
			var ax: Vector3 = b * (s6[2] as Vector3)
			var ay: Vector3 = b * (s6[3] as Vector3)
			var pts := PackedVector2Array()
			var uvs := PackedVector2Array()
			for e in [[-1, -1, 1, 0], [1, -1, 0, 1], [1, 1, -1, 0], [-1, 1, 0, -1]]:
				var corner := Vector2(e[0], e[1])
				var along := Vector2(e[2], e[3]) * FACE_CUT * 2.0
				var before := Vector2(-e[3], e[2]) * FACE_CUT * 2.0
				for p in [corner + before, corner + along]:
					var v: Vector3 = (n + ax * p.x + ay * p.y) * h
					pts.append(at + Vector2(v.x, v.y))
					uvs.append((p + Vector2.ONE) * 0.5)
			var lit: float = clampf(0.45 + 0.55 * n.z - 0.12 * n.y, 0.3, 1.0)
			quads.append([pts, Color(lit, lit, lit), uvs, int(s6[0])])
			all.append_array(pts)
		# the body behind the faces, so no felt shows where their cut corners meet, with a smooth outer edge
		var body: PackedVector2Array = Geometry2D.convex_hull(all)
		draw_colored_polygon(body, BONE_COL * Color(0.5, 0.5, 0.5))
		draw_polyline(body, BONE_COL * Color(0.5, 0.5, 0.5), 2.0, true)
		for w in quads:
			draw_polygon(w[0], PackedColorArray([w[1]]), w[2], _Carved.tex(w[3]) if q.carved else PLAYER_DICE[w[3] - 1])


## A Button that takes no tap over its hole (the Menu): the engine asks _has_point before it gives a Control a tap.
class _AwakenCatch extends Button:
	var hole := Rect2()
	func _has_point(p: Vector2) -> bool:
		return not hole.has_point(p) and Rect2(Vector2.ZERO, size).has_point(p)


## His carved face over a player's face (_Face.carved), drawn in the face's own place and pose, at full light: the
## face's dimming (a 1, 2 or 3 scores nothing) is the face's material and is not his. His faces are the Master's carved
## bone-and-gold dice, the home menu's (assets/art/runtime/dice/1.png to 6.png, the room's; no skull face, no new art).
## Their import has no mipmaps (the room draws them large), so tex() makes a copy with mipmaps once, for the rival rows'
## 24 pt; the room's own import is not changed.
class _Carved extends Control:
	const RED := Color(0.86, 0.22, 0.24)   # over his bone and gold: the dice that send you to Purgatory are red, as gold means points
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
		self_modulate = RED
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


## The leader's roses in the final round (Ben, 2026-12-26: "one large rose looks best"): laid along the arch of the window
## this control covers, reaching over its top and down its sides. The figures are the painting's own (2048 across): the
## middle of its half circle and its radius, which meets the arch at ON_ARCH of the window's half width. Then all of it is
## drawn at SHARE of that, from the middle of the window's foot, so the top rose stays clear of the red bar (Ben's card
## "Smaller (Recommended)", 2026-12-29; danse_test test_roses_clear measures the gap on every device).
class _Roses extends Control:
	const PIC := preload("res://assets/art/look/rose_crown.png")
	const MID := Vector2(1024, 1185)
	const RADIUS := 746.0
	const ACROSS := 2048.0
	const ON_ARCH := 0.974
	const SHARE := 0.925
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func drawn() -> Rect2:
		var k: float = size.x * 0.5 * ON_ARCH / RADIUS
		var foot := Vector2(size.x * 0.5, size.y)
		var at: Vector2 = Vector2(size.x, size.x) * 0.5 - MID * k
		return Rect2(foot + (at - foot) * SHARE, Vector2(ACROSS, ACROSS) * k * SHARE)
	func _draw() -> void:
		draw_texture_rect(PIC, drawn(), false)


## Two chains over a Purgatory window in the final round, where every window but the leader's wears the Purgatory picture
## (Ben's card "Chains (Recommended)", 2026-12-27).
class _Chains extends Control:
	const PIC := preload("res://assets/art/look/chains.png")
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		draw_texture_rect(PIC, Rect2(Vector2.ZERO, size), false)


## The soft light behind the leader's window: this control's rect is its reach, SPREAD of the window's each way.
class _LeaderLight extends ColorRect:
	const SPREAD := 0.45
	const LIGHT := "shader_type canvas_item;
render_mode blend_add;
uniform vec3 light;
void fragment() {
	COLOR = vec4(light * pow(max(0.0, 1.0 - length((UV - 0.5) * 2.0)), 1.6) * 0.85, 1.0);
}"
	static var _sh: Shader
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_meta("bleed", true)   # light, nothing to read or tap: by the screen's edge it runs past it on purpose
		if _sh == null:
			_sh = Shader.new()
			_sh.code = LIGHT
		material = ShaderMaterial.new()
		material.shader = _sh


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
	const TEETH := 0.45   # the foot of his upper teeth, a share of BUST's height (skull.png's teeth end there; a new cut means measuring again)
	# in the bust's pixels (tools/master_cut.py prints them; keep in step)
	const SKULL_AT := Vector2(377, 132)
	const JAW_AT := Vector2(376, 250)
	const NECK := Vector2(438, 300)
	const HINGE := Vector2(487, 256)
	## The hood and the roses turn with the skull (#119, Ben's card "Hood moves too (Recommended)"): bust.png is drawn on a
	## grid whose corners carry their share of the skull's turn about NECK (hood_share) as custom data, never in their color:
	## COLOR arrives with his light and fade in it, and must leave as it came. The figures are places on bust.png (tools/master_cut.py); a new cut means measuring again.
	const HOOD_CELL := 10            # the grid's step, in the bust's pixels
	const HOOD_LEFT := Vector2(230, 390)    # left of NECK: all of the turn above the first height, none under the second (the shoulder)
	const HOOD_RIGHT := Vector2(200, 262)   # right of it: the violin starts there
	const HOOD_SIDES := Vector2(390, 500)   # from the left side's heights to the right side's
	const BOW := [Vector2(655, 165), Vector2(555, 310)]   # the bow stick's upper edge
	const BOW_CLEAR := Vector2(8, 40)       # how far from it: none of the turn, all of it
	const FOOT_SHADER := "shader_type canvas_item;
uniform float from = 0.78;
uniform float turn = 0.0;
uniform vec2 neck = vec2(0.0);
void vertex() {
	float a = turn * CUSTOM0.r;
	vec2 d = VERTEX - neck;
	VERTEX = neck + vec2(d.x * cos(a) - d.y * sin(a), d.x * sin(a) + d.y * cos(a));
}
void fragment() { COLOR.a *= 1.0 - smoothstep(from, 1.0, UV.y); }
"
	static var _grid: ArrayMesh
	## How much of the skull's turn the picture takes at p (bust.png's pixels), 0 to 1.
	static func hood_share(p: Vector2) -> float:
		var side: Vector2 = HOOD_LEFT.lerp(HOOD_RIGHT, smoothstep(HOOD_SIDES.x, HOOD_SIDES.y, p.x))
		var along: Vector2 = (BOW[1] - BOW[0]).normalized()
		var off: float = along.cross(p - BOW[0])   # over 0: on his side of the bow
		return (1.0 - smoothstep(side.x, side.y, p.y)) * smoothstep(BOW_CLEAR.x, BOW_CLEAR.y, off)
	## Where p goes at this laugh, the skull's turn being deg at its height (as the shader has it; the tests read it).
	static func hood_bend(p: Vector2, at_laugh: float, deg: float) -> Vector2:
		return NECK + (p - NECK).rotated(deg_to_rad(-deg * at_laugh) * hood_share(p))
	static func grid() -> ArrayMesh:
		if _grid == null:
			var W := Vector2(BUST.get_width(), BUST.get_height())
			var nx := int(ceil(W.x / HOOD_CELL))
			var ny := int(ceil(W.y / HOOD_CELL))
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.set_custom_format(0, SurfaceTool.CUSTOM_R_FLOAT)
			for j in ny + 1:
				for i in nx + 1:
					var p := Vector2(minf(i * HOOD_CELL, W.x), minf(j * HOOD_CELL, W.y))
					st.set_custom(0, Color(hood_share(p), 0.0, 0.0))
					st.set_uv(p / W)
					st.add_vertex(Vector3(p.x - W.x / 2.0, p.y - W.y, 0.0))   # the bust's origin: the middle of its foot
			for j in ny:
				for i in nx:
					var a: int = j * (nx + 1) + i
					for n in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
						st.add_index(n)
			_grid = st.commit()
		return _grid
	## The hood's turn now, degrees.
	func hood_deg() -> float:
		return rad_to_deg(float((bust.material as ShaderMaterial).get_shader_parameter("turn")))
	var fig := Node2D.new()
	var bust := MeshInstance2D.new()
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
	## #119: what comes and goes with him when he fills the screen (his veil, the band behind PURGATORY): their
	## self_modulate's alpha is his rise times grown (0 while he still stands small on the felt, 1 at full).
	var veils: Array = []
	var on_rise := Callable()   # #119: called with his rise at every pose (PURGATORY goes back to its place as he sinks)
	var grown := 1.0:
		set(v):
			grown = v
			_apply()
	func pose() -> void:
		_apply()
	func _init() -> void:
		clip_contents = false   # #119: his laugh lifts him past his rect by a few pixels; cropped, his top leaf was cut flat
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var W := Vector2(BUST.get_width(), BUST.get_height())
		bust.texture = BUST
		bust.mesh = grid()
		var mat := ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = FOOT_SHADER
		mat.set_shader_parameter("neck", NECK - Vector2(W.x / 2.0, W.y))
		mat.set_shader_parameter("turn", 0.0)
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
		(bust.material as ShaderMaterial).set_shader_parameter("turn", skull.rotation)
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
				n.self_modulate.a = 1.0 - rise
		for n in veils:
			if n != null and is_instance_valid(n):
				n.self_modulate.a = rise * grown
		if on_rise.is_valid():
			on_rise.call(rise)

## The room: the home screen's picture (Ben approved the slot sheet on 2026-11-29). 2D layers with parallax, drawn in
## their own SubViewport so glow, grade and shake reach only the room; the menu's title and buttons are drawn over it by
## ui/table_screen.gd (_fill_main), at the ui_* rects of the same table.
## - layout(t, b, H) is the one slot table: every number is points of a 393-wide screen, laid out from the safe top and
##   the safe bottom and scaled by width. Every room slot is built as a node of that name at that rect, with its depth
##   and blend as meta; a slot's picture is swapped by replacing its file (the path is in the table).
## - One camera offset moves every slot by its depth: drift, shake and the push-in on Play. Full-screen slots carry
##   overscan for that travel.
## - One clock (clock) feeds every shader and motion function: no tweens, no shader TIME. While hold is set (Reduce Motion,
##   TableScreen.still, headless) it stays at zero, where every slot sits exactly at its rect, and the dust is stopped.
extends Control

signal pushed   # the push-in on Play has ended

const SINS := ["envy", "gluttony", "greed", "pride", "wrath", "sloth", "lust"]   # the back wall, left to right
const ART := "res://assets/art/room/"
const SIN_ART := "res://assets/art/runtime/sins/%s.png"
const MASTER_ART := "res://assets/art/master/master_fiddle.png"
const W := 393.0           # the width every point is of
const DRIFT := 6.0         # the camera's drift, points at depth 1
const DRIFT_X_S := 24.0    # ... across
const DRIFT_Y_S := 31.0    # ... up and down
const SHAKE := 4.0         # the most a shake moves it
const PUSH := 0.06         # the push-in on Play, at depth 1
const PUSH_S := 0.4        # ... and how long it takes
const TRAVEL := DRIFT + SHAKE   # the overscan a full-screen slot carries, at depth 1
const SWAY := 1.2          # the Master: degrees each way, about his bottom center
const SWAY_S := 12.0
const BREATH := 0.03       # ... taller by this much
const BREATH_S := 8.0
const RISE := 6.0          # ... and up by this many points
const RISE_S := 16.0
const STRIP_FPS := 8.0     # a frame strip of the Master's cut (frames side by side in one file), frames a second
const TILE := W / 2.0      # a tile's width: 2 across
const FLOOR_NARROW := 0.28 # the floor's back edge against its front edge
const WINDOW_S := [9.0, 11.7, 10.3, 13.0, 9.7, 12.3, 11.0]   # each window's backing: seconds a brightness cycle
const BODY_CUT := Rect2(0, 159, 218, 621)   # the part of candle_body.png the slot shows (the file keeps the flame's room above it)
const BODY_WICK := Vector2(113, 160)        # the wick in candle_body.png
const FLAME_WICK := Vector2(54, 160)        # ... and in candle_flame.png (99 x 168)
const FLAME_PX := Vector2(99, 168)
## Named places on the Master's picture, in its own 998 pixels.
const MARKS := {"crown": Vector2(500, 60), "eye socket L": Vector2(468, 185), "eye socket R": Vector2(535, 185),
	"fiddle": Vector2(600, 360), "bow hand": Vector2(330, 610)}
const HAZE_ABOVE := 14.0   # the hem haze is fully opaque from this far above the Master's cut edge
const HAZE_BELOW := 16.0   # ... to this far below it
const HAZE_SIDE := 25.0    # ... and fades over this much at each side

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
## A tile, 2 across. stars > 0: star twinkle. A star is found by brightness in the tile. Its twinkle is a mix of three
## fixed periods (7, 11 and 19 s) whose weights and phases come from smooth noise sampled at the un-wrapped position (p,
## room points), not the wrapped tile UV: the two copies of the tile never pulse in step, and no star is split by a cell
## edge. (A period read straight from the noise would let the pixels of one star drift apart as the clock grows.)
const TILE_SHADER := "shader_type canvas_item;
uniform sampler2D tile : source_color, repeat_enable, filter_linear_mipmap;
uniform float t = 0.0;
uniform vec2 origin;
uniform vec2 size_pt;
uniform float tile_pt = 196.5;
uniform float stars = 0.0;
uniform float star_from = 0.5;
" + NOISE + "
void fragment() {
	vec2 p = origin + UV * size_pt;
	vec3 c = texture(tile, p / tile_pt).rgb;
	if (stars > 0.0) {
		float star = smoothstep(star_from, star_from + 0.2, dot(c, vec3(0.299, 0.587, 0.114)));
		vec2 q = p / 40.0;
		float w1 = vnoise(q + 11.3);
		float w2 = vnoise(q + 47.9);
		float w3 = vnoise(q + 83.1);
		float s = w1 * sin(6.28318 * (t / 7.0 + vnoise(q + 5.7))) + w2 * sin(6.28318 * (t / 11.0 + vnoise(q + 29.4))) + w3 * sin(6.28318 * (t / 19.0 + vnoise(q + 61.8)));
		c *= 1.0 + stars * star * s / max(w1 + w2 + w3, 0.001);
	}
	COLOR = vec4(c, 1.0);
}"
## The floor: the wood tile laid flat, 2 across at the front edge, narrowing to FLOOR_NARROW at the wall. Its top edge is
## at depth d0 (with the wall) and its front edge at depth d1: each row slides with the camera by its own depth.
const FLOOR_SHADER := "shader_type canvas_item;
uniform sampler2D tile : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 origin;
uniform vec2 size_pt;
uniform float top_y;
uniform float tall;
uniform float tile_pt = 196.5;
uniform float narrow = 0.28;
uniform float d0 = 0.25;
uniform float d1 = 1.0;
uniform vec2 cam = vec2(0.0);
uniform float push = 0.0;
void fragment() {
	vec2 p = origin + UV * size_pt;
	float v = (p.y - top_y) / (tall + cam.y * (d1 - d0));
	float w = mix(narrow, 1.0, v);
	float d = mix(d0, d1, clamp(v, 0.0, 1.0));
	float x = (p.x - 196.5 - cam.x * (d - d0)) / (w * (1.0 + push * (d - d0)));
	vec3 c = texture(tile, vec2(x / tile_pt, -tall / ((1.0 - narrow) * tile_pt * w))).rgb;
	COLOR = vec4(c * mix(0.6, 1.0, clamp(v, 0.0, 1.0)), 1.0);
}"
## A window's backing: light added behind the glass, only where the glass art is (its alpha), brighter and dimmer over
## its own period.
const BACKING_SHADER := "shader_type canvas_item;
render_mode blend_add;
uniform sampler2D glass : filter_linear;
uniform float t = 0.0;
uniform float period = 11.0;
uniform vec3 light : source_color = vec3(1.0, 0.82, 0.55);
void fragment() {
	float level = 0.42 + 0.12 * sin(6.28318 * t / period);
	COLOR = vec4(light, texture(glass, UV).a * level * mix(1.0, 0.7, UV.y));
}"
## The hem haze: a mound over the Master's cut edge. Its edge does not move; only what is inside it drifts (40 s).
const HAZE_SHADER := "shader_type canvas_item;
uniform float t = 0.0;
uniform vec2 size_pt;
uniform float solid_from = 30.0;
uniform float solid_to = 60.0;
uniform float side = 25.0;
uniform vec3 base : source_color = vec3(0.075, 0.065, 0.09);
" + NOISE + "
void fragment() {
	vec2 p = UV * size_pt;
	float ay = p.y < solid_from ? pow(p.y / solid_from, 1.6) : (p.y <= solid_to ? 1.0 : max(0.0, (size_pt.y - p.y) / (size_pt.y - solid_to)));
	float ax = clamp(min(p.x, size_pt.x - p.x) / side, 0.0, 1.0);
	vec2 drift = vec2(cos(6.28318 * t / 40.0), sin(6.28318 * t / 40.0)) * 0.7;
	float n = vnoise(p / vec2(34.0, 19.0) + drift);
	COLOR = vec4(base * (0.75 + 0.6 * n), ay * ax);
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
	COLOR = vec4(base, 0.07 * vnoise(p / vec2(120.0, 70.0) + drift) * mix(0.5, 1.0, UV.y));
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
var hem_haze := true         # switch: the hem haze over the Master's cut edge
var glow := false            # switch (off by default): HDR 2D and glow on the room's viewport
var safe_top := 0.0          # the screen's unsafe zones, in this node's units (the owner sets them)
var safe_bottom := 0.0
var k := 1.0                 # this node's units a point
var table := {}              # layout() for this screen
var nodes := {}              # slot name -> its node
var rigs := {}               # slot name -> the node the camera moves (the slot's parent)
var marks := {}              # anchor name -> its node (it moves with what it is on)
var cam := Vector2.ZERO      # the camera's offset now, points at depth 1
var push := 0.0              # the push-in now, 0 to 1
var push_at := -1.0          # the clock when Play was tapped (-1: none)
var trauma := 0.0            # a shake, 1 to 0
var vp: SubViewport
var stage: Control
var view: TextureRect
var env_node: WorldEnvironment
var dust: CPUParticles2D
var timed: Array = []        # the materials that read the clock
var floor_mat: ShaderMaterial
var glow_mats: Array = []
var master_frames := 1
var built := ""              # the screen the slots were built for


## The slot table (ported from build/room_tools/blockout3.py, the script behind the approved sheet). t, b: the safe top and
## bottom; H: the screen's height; all in points of a 393-wide screen. Returns {slots, anchors, motion, cut_up, mb}.
## A slot: name, rect, pivot, depth (depth_to: the floor's front edge), blend, kind, src, room (false: UI), full.
static func layout(t := 59.0, b := 34.0, H := 852.0) -> Dictionary:
	var s: Array = []
	var a := {}
	var add := func(name: String, rect: Rect2, pivot: String, depth: float, blend: String, kind: String, src := "", room := true, full := false, depth_to := -1.0) -> void:
		s.append({"name": name, "rect": rect, "pivot": pivot, "depth": depth, "depth_to": depth if depth_to < 0.0 else depth_to, "blend": blend,
			"kind": kind, "src": src, "room": room, "full": full})
	var ty := t + 4.0
	var wy := ty + 44.0 + 45.0
	var ww := 51.0
	var wh := ww * 760.0 / 222.0
	var col_y := H - b - 160.0
	var ms := 283.0
	var mb := col_y - 29.0
	var mt := mb - ms
	var mx := (W - ms) / 2.0
	var floor_y := mb - 69.0
	add.call("ceiling", Rect2(0, 0, W, wy - 6.0), "top center", 0.15, "opaque", "tile", ART + "sg-vault.webp", true, true)
	add.call("wall", Rect2(0, wy - 6.0, W, floor_y - (wy - 6.0)), "center", 0.25, "opaque", "tile", ART + "sg-wall.webp", true, true)
	for i in SINS.size():
		var x := 6.0 + i * 55.0
		var r := Rect2(x, wy, ww, wh)
		add.call("window_%s_backing" % SINS[i], r, "center", 0.25, "add", "backing", SIN_ART % SINS[i])
		add.call("window_%s_glass" % SINS[i], r, "center", 0.25, "mix", "picture", SIN_ART % SINS[i])
		add.call("window_%s_front" % SINS[i], r, "center", 0.25, "add", "empty")
		a["window %s" % SINS[i]] = r.get_center()
	add.call("chandelier", Rect2(136.5, ty + 46.0, 120, 36), "top center", 0.45, "mix", "empty")
	a["chandelier hang"] = Vector2(196.5, ty + 46.0)
	add.call("floor", Rect2(0, floor_y, W, H - floor_y), "top center", 0.25, "opaque", "floor", ART + "sg-wood.webp", true, true, 1.0)
	add.call("fx_back", Rect2(0, 0, W, H), "center", 0.6, "per effect", "empty", "", true, true)
	add.call("master", Rect2(mx, mt, ms, ms), "bottom center", 0.8, "mix", "master", MASTER_ART)
	add.call("hem_haze", Rect2(30, mb - 44.0, 333, 80), "top center", 0.8, "mix", "haze")
	var ck := 26.0 / 218.0
	for side in ["left", "right"]:
		var x: float = 16.0 if side == "left" else W - 16.0 - 26.0
		var bh: float = BODY_CUT.size.y * ck
		add.call("candle_%s_body" % side, Rect2(x, mb + 14.0 - bh, 26, bh), "bottom center", 0.8, "mix", "candle_body", ART + "candle_body.png")
		var wx: float = x + (BODY_WICK.x * ck if side == "left" else 26.0 - BODY_WICK.x * ck)
		var wyk: float = mb + 14.0 - 620.0 * ck
		a["wick %s" % side] = Vector2(wx, wyk)
		add.call("candle_%s_flame" % side, Rect2(wx - FLAME_WICK.x * ck, wyk - FLAME_WICK.y * ck, FLAME_PX.x * ck, FLAME_PX.y * ck), "the wick", 0.8, "add", "flame", ART + "candle_flame.png")
		add.call("candle_%s_glow" % side, Rect2(wx - 16.0, wyk - 22.0, 32, 32), "center", 0.8, "add", "glow")
	add.call("fx_front", Rect2(0, 0, W, H), "center", 0.9, "per effect", "empty", "", true, true)
	add.call("haze_dust", Rect2(0, 0, W, H), "center", 1.0, "mix", "haze_dust", "", true, true)
	add.call("fx_room_top", Rect2(0, 0, W, H), "center", 1.0, "per effect", "empty", "", true, true)
	add.call("ui_title_backing", Rect2(16, ty - 2.0, 361, 48), "center", 0.0, "mix", "ui", "", false)
	add.call("ui_title", Rect2(16, ty, 361, 44), "center", 0.0, "mix", "ui", "", false)
	add.call("ui_play", Rect2(16, col_y, 361, 56), "center", 0.0, "mix", "ui", "", false)
	add.call("ui_how_to_play", Rect2(16, col_y + 64.0, 176.5, 44), "center", 0.0, "mix", "ui", "", false)
	add.call("ui_last_match_log", Rect2(200.5, col_y + 64.0, 176.5, 44), "center", 0.0, "mix", "ui", "", false)
	add.call("ui_test_notes", Rect2(16, col_y + 116.0, 145, 44), "center", 0.0, "mix", "ui", "", false)
	add.call("ui_version", Rect2(177, col_y + 116.0, 200, 44), "center", 0.0, "mix", "ui", "", false)
	var mk := ms / 998.0
	for n in MARKS:
		a[n] = Vector2(mx, mt) + MARKS[n] * mk
	a["floor contact"] = Vector2(196.5, mb)
	var half := ms / 2.0
	var dx := ms * sin(deg_to_rad(SWAY))
	var up := RISE + ms * BREATH + half * sin(deg_to_rad(SWAY))
	var motion := Rect2(mx - ceilf(dx) - 1.0, mt - ceilf(up) - 1.0, ms + 2.0 * (ceilf(dx) + 1.0), ms + ceilf(up) + 1.0)
	return {"slots": s, "anchors": a, "motion": motion, "cut_up": RISE + half * sin(deg_to_rad(SWAY)), "mb": mb}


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


func set_hold(v: bool) -> void:
	if v != hold:
		hold = v
		_sync()


func set_active(v: bool) -> void:
	if v != active:
		active = v
		_sync()


func set_hem_haze(v: bool) -> void:
	hem_haze = v
	if nodes.has("hem_haze"):
		nodes.hem_haze.visible = v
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
	var key := "%s %s %.3f %.3f" % [str(size), str(px), safe_top, safe_bottom]
	if key == built:
		return
	built = key
	vp.size = Vector2i(maxi(1, int(round(px.x))), maxi(1, int(round(px.y))))
	stage.scale = Vector2.ONE * (px.x / W)
	table = layout(safe_top / k, safe_bottom / k, size.y / k)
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


func _build() -> void:
	for c in stage.get_children():
		stage.remove_child(c)
		c.queue_free()
	nodes = {}
	rigs = {}
	marks = {}
	timed = []
	glow_mats = []
	floor_mat = null
	dust = null
	var H: float = size.y / k
	var back := ColorRect.new()   # behind everything, past the overscan
	back.color = Color(0.03, 0.025, 0.04)
	back.position = Vector2(-TRAVEL, -TRAVEL) * 2.0
	back.size = Vector2(W, H) + Vector2(TRAVEL, TRAVEL) * 4.0
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(back)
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
		n.set_meta("depth_to", sl.depth_to)
		n.set_meta("blend", sl.blend)
		n.set_meta("src", sl.src)
		rig.add_child(n)
		nodes[sl.name] = n
		rigs[sl.name] = rig
		var over: float = TRAVEL * sl.depth_to if sl.full else 0.0   # past its rect on every side, for the camera's travel
		match sl.kind:
			"tile":
				var m := _mat(TILE_SHADER, sl.name == "ceiling")
				m.set_shader_parameter("tile", _tex(sl.src))
				m.set_shader_parameter("origin", sl.rect.position - Vector2(over, over))
				m.set_shader_parameter("size_pt", sl.rect.size + Vector2(over, over) * 2.0)
				m.set_shader_parameter("tile_pt", TILE)
				m.set_shader_parameter("stars", 0.45 if sl.name == "ceiling" else 0.0)
				var art := ColorRect.new()
				art.material = m
				_fill(n, art, over)
			"floor":
				floor_mat = _mat(FLOOR_SHADER)
				floor_mat.set_shader_parameter("tile", _tex(sl.src))
				floor_mat.set_shader_parameter("origin", sl.rect.position - Vector2(over, over))
				floor_mat.set_shader_parameter("size_pt", sl.rect.size + Vector2(over, over) * 2.0)
				floor_mat.set_shader_parameter("top_y", sl.rect.position.y)
				floor_mat.set_shader_parameter("tall", sl.rect.size.y)
				floor_mat.set_shader_parameter("tile_pt", TILE)
				floor_mat.set_shader_parameter("narrow", FLOOR_NARROW)
				floor_mat.set_shader_parameter("d0", sl.depth)
				floor_mat.set_shader_parameter("d1", sl.depth_to)
				var art := ColorRect.new()
				art.material = floor_mat
				_fill(n, art, over)
			"backing":
				var m := _mat(BACKING_SHADER, true)
				m.set_shader_parameter("glass", _tex(sl.src))
				m.set_shader_parameter("period", WINDOW_S[SINS.find(sl.name.get_slice("_", 1))])
				var art := ColorRect.new()
				art.material = m
				_fill(n, art)
			"picture":
				_picture(n, _tex(sl.src))
			"master":
				var tex := _tex(sl.src)
				master_frames = maxi(1, int(round(tex.get_width() / float(tex.get_height())))) if tex != null else 1
				if master_frames > 1:
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = Rect2(0, 0, tex.get_height(), tex.get_height())
					tex = at
				_picture(n, tex)
				n.pivot_offset = Vector2(sl.rect.size.x / 2.0, sl.rect.size.y)
			"haze":
				var m := _mat(HAZE_SHADER, true)
				m.set_shader_parameter("size_pt", sl.rect.size)
				var cut: float = table.mb - sl.rect.position.y
				m.set_shader_parameter("solid_from", cut - HAZE_ABOVE)
				m.set_shader_parameter("solid_to", cut + HAZE_BELOW)
				m.set_shader_parameter("side", HAZE_SIDE)
				var art := ColorRect.new()
				art.material = m
				_fill(n, art)
				n.visible = hem_haze
			"candle_body":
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
		if sl.pivot == "center":
			n.pivot_offset = sl.rect.size / 2.0
		elif sl.pivot.begins_with("top center"):
			n.pivot_offset = Vector2(sl.rect.size.x / 2.0, 0)
		elif sl.pivot == "bottom center":
			n.pivot_offset = Vector2(sl.rect.size.x / 2.0, sl.rect.size.y)
	# the anchors: each a node on the thing it belongs to, so it moves with it
	for name in table.anchors:
		var on := "master"
		if name.begins_with("window "):
			on = "window_%s_glass" % name.get_slice(" ", 1)
		elif name == "chandelier hang":
			on = "chandelier"
		elif name.begins_with("wick "):
			on = "candle_%s_flame" % name.get_slice(" ", 1)
		var mk := Control.new()
		mk.name = "anchor_" + name.replace(" ", "_")
		mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mk.position = table.anchors[name] - nodes[on].position
		nodes[on].add_child(mk)
		marks[name] = mk
	_apply()


## Starts or stops the clock, the drawing and the dust to match hold and active.
func _sync() -> void:
	if vp == null:
		return
	running = active and not hold and is_inside_tree()
	if hold or not active:
		clock = 0.0
		push_at = -1.0
		trauma = 0.0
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


func _process(delta: float) -> void:
	clock += delta
	trauma = maxf(0.0, trauma - delta * 1.5)
	_apply()
	if push_at >= 0.0 and clock - push_at >= PUSH_S:
		pushed.emit()


## A shake of the room (0 to 1): nothing happens while the clock is held.
func shake(amount := 1.0) -> void:
	if running:
		trauma = minf(1.0, trauma + amount)


## Play was tapped: the camera pushes in over PUSH_S, then pushed is emitted. The owner asks only while running.
func push_in() -> void:
	if running and push_at < 0.0:
		push_at = clock


func end_push() -> void:
	push_at = -1.0
	_apply()


## A flame at the clock: [turn in degrees, taller by, brightness]. The slow waver (7.3, 11.9, 17.1 s) and a small quick
## flicker of periods that share no multiple, so it does not repeat; each candle has its own. All zero at clock zero.
func flame_at(i: int, t: float) -> Array:
	var q: Array = [0.83, 0.31, 1.37] if i == 0 else [0.71, 0.37, 1.19]
	var sgn: float = 1.0 if i == 0 else -1.0
	var waver: float = sgn * (1.6 * sin(TAU * t / 7.3) + 1.1 * sin(TAU * t / 11.9) + 0.8 * sin(TAU * t / 17.1))
	var fl: float = 0.5 * sin(TAU * t / q[0]) + 0.3 * sin(TAU * t / q[1]) + 0.2 * sin(TAU * t / q[2])
	return [waver + 1.2 * fl, 0.04 * fl, 0.08 * fl]


## Puts everything where the clock says: the camera on every slot, the Master, the flames, and the clock in the shaders.
func _apply() -> void:
	if nodes.is_empty():
		return
	var t := clock
	cam = Vector2(DRIFT * sin(TAU * t / DRIFT_X_S), DRIFT * sin(TAU * t / DRIFT_Y_S))
	cam += SHAKE * trauma * trauma * Vector2(sin(t * 47.0), sin(t * 61.0 + 1.3))
	var u: float = clampf((t - push_at) / PUSH_S, 0.0, 1.0) if push_at >= 0.0 else 0.0
	push = u * u * (3.0 - 2.0 * u)
	var c := Vector2(W / 2.0, size.y / k / 2.0)
	for name in rigs:
		var d: float = nodes[name].get_meta("depth")
		var z: float = 1.0 + PUSH * push * d
		rigs[name].scale = Vector2(z, z)
		rigs[name].position = c * (1.0 - z) + cam * d
	if floor_mat != null:
		floor_mat.set_shader_parameter("cam", cam)
		floor_mat.set_shader_parameter("push", PUSH * push)
	for m in timed:
		m.set_shader_parameter("t", t)
	var ms: Control = nodes.master
	var rest: Rect2 = slot_of(table, "master").rect
	ms.rotation = deg_to_rad(SWAY * sin(TAU * t / SWAY_S))
	ms.scale = Vector2(1.0, 1.0 + BREATH * (0.5 - 0.5 * cos(TAU * t / BREATH_S)))
	ms.position.y = rest.position.y - RISE * (0.5 - 0.5 * cos(TAU * t / RISE_S))
	if master_frames > 1:
		var at: AtlasTexture = ms.get_child(0).texture
		at.region.position.x = (int(t * STRIP_FPS) % master_frames) * at.region.size.x
	var energy: float = 1.6 if glow else 1.0   # over 1 only in HDR: what glow picks up
	for i in 2:
		var side: String = ["left", "right"][i]
		var f := flame_at(i, t)
		var fn: Control = nodes["candle_%s_flame" % side]
		fn.rotation = deg_to_rad(f[0])
		fn.scale = Vector2(1.0, 1.0 + f[1])
		fn.modulate = Color(energy, energy, energy, 1.0) * (1.0 + f[2])
		fn.modulate.a = 1.0
		glow_mats[i].set_shader_parameter("level", (1.0 + f[2] * 2.0) * energy)


## Where an anchor is now, in this node's units (the room's own, from its top-left).
func anchor_at(name: String) -> Vector2:
	if not marks.has(name):
		return Vector2.ZERO
	return marks[name].get_global_transform() * Vector2.ZERO / stage.scale.x * k

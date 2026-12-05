## A Sin's window as a puppet (Stage 2, 2026-12-05; Ben asked for the puppet rig after the raw frames' moving glass, Wrath
## first). Layers cut from the Sin's still, stacked in their file order, each moved by a function of one clock t, so a
## pose depends on t only (the same t draws the same picture, on any device and after any pause).
## The set is assets/art/runtime/sins/live/<sin>/puppet.json (written for Wrath by tools/puppet_layers_copy.py):
##   "size": the still's pixels; "span_s": the timeline's length, a whole number of every idle cycle, so it repeats with
##   no jump; "step_fps": the pose rate on the step tier (ui/sin_live.gd); "layers": in drawing order, each with "file",
##   "role", "at" (its top-left in the still's pixels: a layer file is cropped to its visible pixels) and, by role:
##     background  never moves (checked each pose; an error if it does);
##     body        breathes: scale y from "pivot" (the waist);
##     arm         hangs on "pivot" (a shoulder) where the body carries it; the gesture lifts it and its fist trembles
##                 ("tremble_sign" mirrors the two arms);
##     head        on "pivot" (the neck) where the body carries it; tilts, the gesture lifts the chin; "glow" names an eye
##                 mask cut to the head's box: the head drawn again through it, brightened.
##   "motion": the numbers (seconds, pixels, degrees), and "seed" for the gestures' start times.
## A new Sin with other parts adds a role here; build/main_screen/puppet_next.md lists what the other six would need.
extends Node2D

const GLOW_SHADER := """shader_type canvas_item;
uniform sampler2D mask;
uniform float bright = 1.0;
varying vec4 tint;   // modulate (a taken Sin is dimmed), as ui/sin_live.gd's blend shader does
void vertex() { tint = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(min(c.rgb * bright, vec3(1.0)), texture(mask, UV).a * c.a) * tint;
}
"""
static var glow_shader: Shader

var m := {}                 # the motion values
var span := 840.0
var gestures: Array = []    # the gestures' start times in [0, span)
var bg: Sprite2D
var body: Sprite2D
var body_pivot := Vector2.ZERO
var arms: Array = []        # [sprite, pivot, sign]
var head: Sprite2D
var head_pivot := Vector2.ZERO
var glow_mat: ShaderMaterial
var bg_rest := Transform2D.IDENTITY


## Builds the stack from a puppet.json's data and its layers' textures (file name -> Texture2D). Returns "" or what is
## wrong (the caller shows the still and reports it).
func build(spec: Dictionary, tex: Dictionary) -> String:
	m = spec.get("motion", {})
	span = float(spec.get("span_s", 840.0))
	for k in ["breath_s", "tilt_s", "glow_s"]:
		var c := float(m.get(k, 1.0))
		if c <= 0.0 or absf(span / c - roundf(span / c)) > 1e-6:
			return "span_s %s is not a whole number of %s (%s)" % [span, k, c]
	for L in spec.get("layers", []):
		var t: Texture2D = tex.get(L.file)
		if t == null:
			return "no texture for " + str(L.file)
		var s := Sprite2D.new()
		s.texture = t
		s.centered = false
		s.name = String(L.file).get_basename()
		var at := Vector2(L.at[0], L.at[1])
		var pv := Vector2(L.pivot[0], L.pivot[1]) if L.has("pivot") else Vector2.ZERO
		s.offset = at - pv
		s.position = pv
		add_child(s)
		match String(L.role):
			"background":
				bg = s
				bg_rest = s.transform
			"body":
				body = s
				body_pivot = pv
			"arm":
				arms.append([s, pv, float(L.get("tremble_sign", 1))])
			"head":
				head = s
				head_pivot = pv
				if L.has("glow"):
					var mask: Texture2D = tex.get(L.glow)
					if mask == null:
						return "no texture for " + str(L.glow)
					var g := Sprite2D.new()
					g.texture = t
					g.centered = false
					g.offset = s.offset
					g.name = "glow"
					if glow_shader == null:
						glow_shader = Shader.new()
						glow_shader.code = GLOW_SHADER
					glow_mat = ShaderMaterial.new()
					glow_mat.shader = glow_shader
					glow_mat.set_shader_parameter("mask", mask)
					g.material = glow_mat
					s.add_child(g)   # follows the head exactly
			_:
				return "unknown role " + str(L.role)
	if bg == null or body == null or head == null:
		return "a puppet needs a background, a body and a head"
	var rng := RandomNumberGenerator.new()
	rng.seed = int(m.get("seed", 7))
	var every: Array = m.get("gesture_every", [8.0, 12.0])
	var gs := float(m.get("gesture_s", 2.0))
	var at_s := rng.randf_range(every[0], every[1])
	while at_s + gs < span:   # none crosses the repeat
		gestures.append(at_s)
		at_s += rng.randf_range(every[0], every[1])
	pose(0.0)
	return ""


static func _ease(u: float) -> float:
	u = clampf(u, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


## The gesture's strength at t (already within the span): 0 at idle, 1 at its peak.
func gesture_amount(t: float) -> float:
	var gs := float(m.get("gesture_s", 2.0))
	var gi := float(m.get("gesture_in", 0.4))
	var go := float(m.get("gesture_out", 0.6))
	for g in gestures:
		var u: float = t - g
		if u >= 0.0 and u < gs:
			if u < gi:
				return _ease(u / gi)
			if u > gs - go:
				return _ease((gs - u) / go)
			return 1.0
	return 0.0


## Poses the stack at clock t (seconds). t = 0 gives back the still (the glow's cycle starts at its middle, 1.0).
func pose(t: float) -> void:
	t = fposmod(t, span)
	var g := gesture_amount(t)
	var br: float = float(m.get("breath_scale", 0.008)) * (0.5 - 0.5 * cos(TAU * t / float(m.get("breath_s", 4.0))))
	body.scale = Vector2(1.0, 1.0 + br)
	head.position = _carried(head_pivot)
	head.rotation = deg_to_rad(float(m.get("tilt_deg", 1.0)) * sin(TAU * t / float(m.get("tilt_s", 7.0))) + float(m.get("chin_deg", -2.0)) * g)
	var rise := Vector2(0.0, -float(m.get("shoulder_rise", 3.0)) * g)
	var hz := float(m.get("tremble_hz", 12.0))
	var tr: Vector2 = float(m.get("tremble_px", 1.5)) * g * Vector2(sin(TAU * hz * t), sin(TAU * hz * 1.37 * t + 1.1))
	for a in arms:
		a[0].position = _carried(a[1]) + rise + tr * a[2]
	if glow_mat != null:
		var lo := float(m.get("glow_lo", 0.85))
		var hi := float(m.get("glow_hi", 1.15))
		var idle_glow: float = (lo + hi) / 2.0 + (hi - lo) / 2.0 * sin(TAU * t / float(m.get("glow_s", 3.0)))
		glow_mat.set_shader_parameter("bright", lerpf(idle_glow, float(m.get("glow_flare", 1.6)), g))
	if bg.transform != bg_rest:
		push_error("sin_puppet: the background moved")


## Where a point of the still is now, carried by the body's breathing.
func _carried(p: Vector2) -> Vector2:
	return body_pivot + Vector2((p - body_pivot).x * body.scale.x, (p - body_pivot).y * body.scale.y)

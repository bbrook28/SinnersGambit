## Lust's window as a living portrait, on the Sin pick (picker v2, Ben approved the mockup 2026-12-03; the frames are
## assets/art/runtime/sins/lust_live/, the same size as lust_window.png). The idle plays all the time, forward then back
## (its last frame does not return to its first, so a plain loop would jump); every so often, at a gap of GAP seconds
## rounded up to whole idle cycles, the gesture plays once from idle frame 0. Its last 3 frames dissolve back to idle
## frame 0 (STOPGAP from the art: the gesture's own end does not return to the idle; the real fix is a gesture drawn to
## end on idle frame 0). The timeline repeats once its gestures are used up, at the end of a gesture (idle frame 0), so
## the repeat does not jump.
## Two tiers (Ben's brief, 2026-12-03, "as approved for the living portraits"): "blend" (newer phones) draws the frame
## due now mixed with the next one by how far the clock is between them (BLEND, at the screen's rate); "step" (A10 and
## older) draws the frame due now. One clock for every drawing of it, advanced once a process frame (advance).
extends RefCounted

const DIR := "res://assets/art/runtime/sins/lust_live/"
const IDLE_N := 24        # idle_00 .. idle_23
const GESTURE_N := 27     # gesture_00 .. gesture_26, the dissolve included
const FPS := 8.0          # the frames' rate (the idle: 24 frames in 3 s)
const GAP := [5.0, 9.0]   # seconds of idle between gestures, uniform, then rounded up to whole idle cycles
const SEED := 7
const SPAN_S := 600.0     # the timeline's gestures cover this long, then it repeats
const BLEND := """shader_type canvas_item;
uniform sampler2D next_frame : filter_linear;
uniform float mix_t = 0.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() { COLOR = mix(texture(TEXTURE, UV), texture(next_frame, UV), mix_t) * tint; }
"""

static var t := 0.0                          # the clock, seconds
static var last_frame := -1                  # the process frame the clock last moved on
static var tier := ""                        # "blend" or "step": set from the device the first time it is asked
static var idle: Array[Texture2D] = []       # one forward-and-back cycle
static var gesture: Array[Texture2D] = []
static var starts: Array[int] = []           # gesture starts, in frames
static var period := 0                       # the timeline's length, in frames
static var shader: Shader


## Does a device of this OS and model get the blend tier? On iOS the model name says the chip: iPhone9,x and iPod9,1
## are the A10, iPad7,x the A10 and A10X; anything older is lower. Any other name (the simulator) and any other OS: blend.
static func blend_for(os_name: String, model: String) -> bool:
	if os_name != "iOS":
		return true
	var m := RegEx.create_from_string("^(iPhone|iPad|iPod)(\\d+),").search(model)
	if m == null:
		return true
	var n := int(m.get_string(2))
	match m.get_string(1):
		"iPhone":
			return n >= 10   # iPhone10,x: the A11 (iPhone 8, X)
		"iPad":
			return n >= 8    # iPad8,x: the A12X
		"iPod":
			return n >= 10
	return true


static func blend() -> bool:
	if tier == "":
		tier = "blend" if blend_for(OS.get_name(), OS.get_model_name()) else "step"
	return tier == "blend"


static func blend_shader() -> Shader:
	if shader == null:
		shader = Shader.new()
		shader.code = BLEND
	return shader


static func _load() -> void:
	if not idle.is_empty():
		return
	var fwd: Array[Texture2D] = []
	for i in IDLE_N:
		fwd.append(_frame("idle_%02d.png" % i))
	idle = fwd.duplicate()
	for i in range(fwd.size() - 2, 0, -1):
		idle.append(fwd[i])
	for i in GESTURE_N:
		gesture.append(_frame("gesture_%02d.png" % i))
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var f := 0   # the end of the last gesture: the idle is at frame 0 here, and again every idle.size() frames
	while f < SPAN_S * FPS:
		var gap: float = rng.randf_range(GAP[0], GAP[1]) * FPS
		f += int(ceil(gap / idle.size())) * idle.size()
		starts.append(f)
		f += gesture.size()
	period = f


static func _frame(file: String) -> Texture2D:
	var tx: Texture2D = load(DIR + file)
	if tx == null:
		push_error("lust_live: missing frame %s%s" % [DIR, file])   # loud: a missing frame would draw nothing
		tx = load("res://assets/art/runtime/sins/lust_window.png")
	return tx


## Moves the clock by delta, once a process frame however many drawings ask.
static func advance(delta: float) -> void:
	var pf := Engine.get_process_frames()
	if pf == last_frame:
		return
	last_frame = pf
	t += delta


## The frame due at frame n of the timeline.
static func at(n: int) -> Texture2D:
	_load()
	n = posmod(n, period)
	var idle_n := n
	for s in starts:
		if n < s:
			break
		if n < s + gesture.size():
			return gesture[n - s]
		idle_n = n - (s + gesture.size())   # the idle starts again from frame 0 after each gesture
	return idle[idle_n % idle.size()]


## [the frame to draw, the frame after it, how far between them (0 on the step tier)].
static func now() -> Array:
	var x: float = t * FPS
	var n := int(floor(x))
	return [at(n), at(n + 1), x - n if blend() else 0.0]


## Held (still, headless, Reduce Motion): idle frame 0.
static func still() -> Array:
	return [at(0), at(0), 0.0]

## The Sins' windows as living portraits, on the Sin pick (0.33.0; Ben, 2026-12-04: "Ship what works"). Replaces Lust's
## own player (ui/lust_live.gd, picker v2). Each Sin's frames are assets/art/runtime/sins/live/<sin>/, with its play list
## play.json, the approved clip's byte for byte: "fps", "idle" (one forward-and-back cycle, by file name), "gesture" (file
## names as they play, holds included; empty for Greed, whose idle loops forever) and "resume_idle_at" (the idle frame the
## idle goes on from after the gesture; the gesture starts and ends on gesture_00, which stands for idle frame 0).
## The timeline: the idle loops; every GAP seconds, rounded up to the moment the idle is back at its frame 0, the gesture
## plays once, then the idle goes on from resume_idle_at. The timeline starts as if a gesture had just ended (idle at
## resume_idle_at) and repeats at the end of a gesture, so its repeat is the same seam as any gesture's end.
## Two tiers (Ben's brief, 2026-12-03, kept from picker v2): "blend" (newer phones) draws the frame due now mixed with the
## next by how far the clock is between them; "step" (A10 and older) draws the frame due now.
## Memory: a frame is 640 x 820 RGBA, 2.1 MB in memory, and a Sin has up to 48, so only the Sin in view has its frames in
## memory: focus(sin) loads that Sin's on a thread and lets every other Sin's go. Until they are all in, its window draws
## its rest frame (idle_00, which each Sin keeps loaded) and its clock waits, so it starts at the frame after idle_00.
## A frame that cannot be found is an error (push_error) and that Sin's window falls back to its still (<sin>_window.png).
## A Sin whose folder has puppet.json in place of play.json is a puppet (ui/sin_puppet.gd; Wrath since Stage 2,
## 2026-12-05): its files are the puppet's layers, loaded and let go by focus the same way, and its clock is the same t.
## The window draws the puppet posed at puppet_t() while it moves, else its still (rest is the still for a puppet). On the
## step tier the pose moves in steps of 1 / step_fps (as the frames did on those phones); on the blend tier every frame.
extends RefCounted

const Config = preload("res://game/config.gd")
const SinPuppet = preload("res://ui/sin_puppet.gd")
const PerfReadout = preload("res://ui/perf_readout.gd")   # Stage 10a: main-thread loads are timed for the readout
const ROOT := "res://assets/art/runtime/sins/live/"
const GAP := [5.0, 9.0]   # seconds of idle between gestures, uniform (Lust's rule from picker v2), then rounded up as above
const SEED := 7
const SPAN_S := 600.0     # the timeline's gestures cover this long, then it repeats
const BLEND := """shader_type canvas_item;
uniform sampler2D next_frame : filter_linear_mipmap;   // Stage 10a: as the frame due now is drawn (the window's mipmaps)
uniform float mix_t = 0.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() { COLOR = mix(texture(TEXTURE, UV), texture(next_frame, UV), mix_t) * tint; }
"""

static var tier := ""            # "blend" or "step": set from the device the first time it is asked
static var shader: Shader
static var players := {}         # sin -> its player
static var focused := ""         # the Sin whose frames are loaded or loading ("" for none)
static var last_frame := -1      # the process frame the clock and the loads last moved on

var sin := ""
var fps := 8.0
var idle: PackedStringArray = []
var gesture: PackedStringArray = []
var resume := 0
var starts: Array[int] = []      # gesture starts, in frames
var period := 0                  # the timeline's length, in frames
var t := 0.0                     # the clock, seconds
var rest: Texture2D              # idle_00, always loaded
var broken := false              # a file is missing: the window draws its still
var frames := {}                 # file name -> Texture2D, while this Sin is focused
var pending := {}                # path -> file name, threaded loads not yet collected
var puppet := false              # a puppet (puppet.json), not frames
var spec := {}                   # the puppet's puppet.json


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


## The player of a Sin, made the first time it is asked (its play list read and its timeline laid out).
static func of(s: String) -> RefCounted:
	if not players.has(s):
		var p = load("res://ui/sin_live.gd").new()
		p._setup(s)
		players[s] = p
	return players[s]


## Stage 10a: at launch, every Sin's still and rest frame are read on a loading thread, so the Sin pick and the first
## table read none of them on the main thread (each was about 11 ms on a PC, about 150 ms in all on the Sin pick's first
## opening). load() of a path still loading waits for its thread; once loaded it is a hit in the cache. The requests
## keep their pictures in memory (about 40 MB with mipmaps): the Sin pick and the table show them anyway.
static var warmed := false
static func warm() -> void:
	if warmed:
		return
	warmed = true
	for s in Config.SINS:
		var paths: Array = ["res://assets/art/runtime/sins/%s_window.png" % s]
		var pl: String = ROOT + str(s) + "/play.json"
		if ResourceLoader.exists(pl):
			var j = load(pl)   # a few hundred bytes: its first frame's name
			if j is JSON and j.data is Dictionary and j.data.get("idle") is Array and not j.data.idle.is_empty():
				paths.append(ROOT + str(s) + "/" + str(j.data.idle[0]))
		for p in paths:
			if ResourceLoader.exists(p) and not ResourceLoader.has_cached(p):
				ResourceLoader.load_threaded_request(p, "Texture2D")


## Loads s's frames (on a thread) and lets every other Sin's go; "" lets them all go. The Sin newly in view starts its
## clock from 0.
static func focus(s: String) -> void:
	if s == focused:
		return
	for k in players:
		if k != s:
			players[k].frames.clear()
	focused = s
	if s != "":
		var p = of(s)
		p.t = 0.0
		p._request()


## Once a process frame however many windows ask: collects the threaded loads, then moves the focused Sin's clock by
## delta once all its frames are in.
static func advance(delta: float) -> void:
	var pf := Engine.get_process_frames()
	if pf == last_frame:
		return
	last_frame = pf
	for k in players:
		players[k]._collect()
	if focused != "" and of(focused).ready():
		of(focused).t += delta


func _setup(s: String) -> void:
	sin = s
	var pp := ROOT + s + "/puppet.json"
	if ResourceLoader.exists(pp):
		_setup_puppet(pp)
		return
	var path := ROOT + s + "/play.json"
	var j = PerfReadout.load_timed(path, s + " play list") if ResourceLoader.exists(path) else null
	if not (j is JSON) or not (j.data is Dictionary) or not j.data.has("idle"):
		push_error("sin_live: no play list at %s" % path)   # loud: the window shows its still
		broken = true
		return
	var d: Dictionary = j.data
	fps = float(d.get("fps", 8))
	idle = PackedStringArray(d.idle)
	var g = d.get("gesture")
	gesture = PackedStringArray(g) if g is Array else PackedStringArray()
	resume = int(d.get("resume_idle_at", 0)) if not gesture.is_empty() else 0
	for f in _files():
		if not ResourceLoader.exists(ROOT + s + "/" + f):
			push_error("sin_live: missing frame %s%s/%s" % [ROOT, s, f])   # loud: the window shows its still
			broken = true
			return
	rest = PerfReadout.load_timed(ROOT + s + "/" + idle[0], s + " rest frame")
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED + Config.SINS.find(s)   # each Sin its own gaps
	var L := idle.size()
	if gesture.is_empty():
		period = L
		return
	var f := 0
	var pos := resume   # the idle frame at f
	while f < SPAN_S * fps:
		var gap: float = rng.randf_range(GAP[0], GAP[1]) * fps
		var m0: int = posmod(L - pos, L)   # frames until the idle is back at its frame 0
		f += m0 + int(ceil(maxf(0.0, gap - m0) / L)) * L
		starts.append(f)
		f += gesture.size()
		pos = resume
	period = f


func _setup_puppet(path: String) -> void:
	puppet = true
	var j = PerfReadout.load_timed(path, sin + " puppet set")
	if not (j is JSON) or not (j.data is Dictionary) or not (j.data.get("layers") is Array):
		push_error("sin_live: bad puppet set at %s" % path)   # loud: the window shows its still
		broken = true
		return
	spec = j.data
	fps = float(spec.get("step_fps", 8))
	for f in _files():
		if not ResourceLoader.exists(ROOT + sin + "/" + f):
			push_error("sin_live: missing layer %s%s/%s" % [ROOT, sin, f])   # loud: the window shows its still
			broken = true
			return
	rest = PerfReadout.load_timed(String(spec.get("still", "res://assets/art/runtime/sins/%s_window.png" % sin)), sin + " still")


## The puppet's clock now: t on the blend tier, t in steps of 1 / step_fps on the step tier.
func puppet_t() -> float:
	return t if blend() else floor(t * fps) / fps


## A new puppet node posed at puppet_t(), from the loaded layers; null (and broken, loud) if the set is wrong.
func make_puppet() -> Node2D:
	if not puppet or not ready():
		return null
	var n = SinPuppet.new()
	var err: String = n.build(spec, frames)
	if err != "":
		push_error("sin_live: %s's puppet: %s" % [sin, err])   # loud: the window shows its still
		broken = true
		n.free()
		return null
	n.pose(puppet_t())
	return n


## Every file the play list (or the puppet set) names, once each.
func _files() -> PackedStringArray:
	var out := PackedStringArray()
	if puppet:
		for L in spec.get("layers", []):
			for k in ["file", "glow"]:
				if L.has(k) and not out.has(L[k]):
					out.append(L[k])
		return out
	for f in idle + gesture:
		if not out.has(f):
			out.append(f)
	return out


func _request() -> void:
	if broken:
		return
	for f in _files():
		if frames.has(f):
			continue
		var path := ROOT + sin + "/" + f
		if not pending.has(path):
			ResourceLoader.load_threaded_request(path, "Texture2D")
			pending[path] = f
	_collect()


## Collects the threaded loads that are done; kept only while this Sin is focused (else collected and let go).
func _collect() -> void:
	for path in pending.keys():
		var st := ResourceLoader.load_threaded_get_status(path)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		var f: String = pending[path]
		pending.erase(path)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var t0 := Time.get_ticks_usec()
			var tx = ResourceLoader.load_threaded_get(path)
			PerfReadout.note_load(sin + " frame (collect)", t0)
			if focused == sin and tx is Texture2D:
				frames[f] = tx
		else:
			push_error("sin_live: frame failed to load %s" % path)   # loud: the window shows its still
			broken = true


## Loads every frame now, on this thread (the tests and the evidence tools).
func load_now() -> void:
	if broken:
		return
	focused = sin
	for path in pending.keys():   # threaded loads still in flight (from an earlier focus): waited for here, else ready() stays false
		ResourceLoader.load_threaded_get(path)
	pending.clear()
	for f in _files():
		frames[f] = load(ROOT + sin + "/" + f)


func ready() -> bool:
	return not broken and pending.is_empty() and frames.size() == _files().size()


## The file due at frame n of the timeline.
func name_at(n: int) -> String:
	n = posmod(n, period)
	var k := resume + n
	for s in starts:
		if n < s:
			break
		if n < s + gesture.size():
			return gesture[n - s]
		k = resume + (n - s - gesture.size())
	return idle[k % idle.size()]


func tex_at(n: int) -> Texture2D:
	return frames.get(name_at(n), rest)


## [the frame to draw, the frame after it, how far between them (0 on the step tier)]; the rest frame until every frame
## is in. A puppet's window draws the puppet node instead, and this, its still, under it while it is not shown.
func now() -> Array:
	if puppet or not ready():
		return still()
	var x: float = t * fps
	var n := int(floor(x))
	return [tex_at(n), tex_at(n + 1), x - n if blend() else 0.0]


## Held (still, headless, Reduce Motion), or not in view: idle frame 0.
func still() -> Array:
	return [rest, rest, 0.0]

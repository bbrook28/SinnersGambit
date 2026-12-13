## Stage 10a: the hidden performance readout (MAIN_SCREEN_STAGES.md, 10a step 3). Off by default; turned on and off on
## the Test notes card (TableScreen: "Performance readout"), saved with the other settings. Drawn small in the top-left
## corner of the safe area, over everything, and takes no taps.
## What it shows (the numbers Ben reads on the phone):
## - FRAME: the time between frames (the machine's clock, not the engine's smoothed delta) over the last WINDOW frames:
##   the mean, the 95th percentile and the worst, in ms.
## - WORST: the longest frame since the readout was turned on, the screen it was on (TableScreen.perf_where) and what
##   loaded on the main thread during it, if anything; and how many frames since then took HITCH_MS or longer.
## - TEX: the texture memory in use now and its peak since on; MEM: the static memory, where the build reports it.
## - LOAD: the main-thread loads timed by note_load (each a piece of art read while the game runs): how many since on,
##   the last one and the slowest, each with what it was and its cost.
## Every number restarts when the readout is turned on.
extends CanvasLayer

const WINDOW := 300      # frames in FRAME's numbers: about 2.5 s at 120 Hz, 5 s at 60 Hz
const HITCH_MS := 50.0   # a frame this long or longer counts as a hitch
const SHOW_EVERY := 0.25 # seconds between redraws of the words (the numbers are kept every frame)

## The main-thread loads since the readout was last cleared, oldest first: {what, ms, frame}. note_load adds one even
## while the readout is off (a few bytes each, the newest LOADS_KEPT kept), so a load during launch is counted too.
static var loads: Array = []
const LOADS_KEPT := 64
static var load_count := 0
static var slowest := {}

var host: Control        # the screen: its global rect is the safe area, perf_where() names the screen
var label: Label
var back: ColorRect
var times := PackedFloat32Array()
var at := 0
var last_us := 0
var worst := 0.0
var worst_where := ""
var worst_load := ""
var hitches := 0
var tex_peak := 0.0
var since_show := 0.0


## Times a load on the main thread: call with what it was and the Time.get_ticks_usec() from before it.
static func note_load(what: String, since_us: int) -> void:
	var ms: float = (Time.get_ticks_usec() - since_us) / 1000.0
	var e := {"what": what, "ms": ms, "frame": Engine.get_process_frames()}
	loads.append(e)
	if loads.size() > LOADS_KEPT:
		loads.pop_front()
	load_count += 1
	if slowest.is_empty() or ms > float(slowest.ms):
		slowest = e


## load(path), timed and noted (note_load) when it is a real read, not a hit in the resource cache.
static func load_timed(path: String, what := "") -> Resource:
	var t0 := Time.get_ticks_usec()
	var cached := ResourceLoader.has_cached(path)
	var r := load(path)
	if not cached:
		note_load(what if what != "" else path.get_file().get_basename(), t0)
	return r


static func clear_loads() -> void:
	loads.clear()
	load_count = 0
	slowest = {}


func _init() -> void:
	layer = 120
	back = ColorRect.new()
	back.color = Color(0, 0, 0, 0.62)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	label = Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", Color(0.92, 0.95, 0.85))
	add_child(label)
	visible = false
	set_process(false)


## Turns it on (every number restarts) or off.
func set_on(on: bool) -> void:
	visible = on
	set_process(on)
	if on:
		times = PackedFloat32Array()
		times.resize(WINDOW)
		times.fill(0.0)
		at = 0
		last_us = 0
		worst = 0.0
		worst_where = ""
		worst_load = ""
		hitches = 0
		tex_peak = 0.0
		since_show = SHOW_EVERY
		clear_loads()


func _process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if last_us > 0:
		var ms: float = (now - last_us) / 1000.0
		times[at % WINDOW] = ms
		at += 1
		if ms >= HITCH_MS:
			hitches += 1
		if ms > worst:
			worst = ms
			worst_where = host.perf_where() if host != null and host.has_method("perf_where") else ""
			# what loaded on the main thread in the frame just ended (the frame number moved on since)
			var pf := Engine.get_process_frames()
			var names: Array = []
			for e in loads:
				if int(e.frame) >= pf - 1:
					names.append("%s %.0f" % [e.what, e.ms])
			worst_load = ", ".join(names)
	last_us = now
	tex_peak = maxf(tex_peak, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0)
	since_show += _d
	if since_show >= SHOW_EVERY:
		since_show = 0.0
		_show()


func words() -> String:
	var n: int = mini(at, WINDOW)
	var v: Array = []
	for k in n:
		v.append(times[k])
	v.sort()
	var mean := 0.0
	for x in v:
		mean += x
	mean /= maxf(1.0, n)
	var p95: float = v[mini(n - 1, int(n * 0.95))] if n > 0 else 0.0
	var top: float = v[-1] if n > 0 else 0.0
	var tex: float = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
	var stat: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var lines: Array = []
	lines.append("FRAME %d: mean %.1f  p95 %.1f  worst %.1f ms" % [n, mean, p95, top])
	lines.append("WORST %.0f ms (%s%s)  hitches %d" % [worst, worst_where, (", " + worst_load) if worst_load != "" else "", hitches])
	lines.append("TEX %.0f MB  peak %.0f%s" % [tex, tex_peak, ("   MEM %.0f MB" % stat) if stat > 0.0 else ""])
	var last: Dictionary = loads[-1] if not loads.is_empty() else {}
	lines.append("LOAD %d: last %s  slowest %s" % [load_count,
		("%s %.0f ms" % [last.what, last.ms]) if not last.is_empty() else "-",
		("%s %.0f ms" % [slowest.what, slowest.ms]) if not slowest.is_empty() else "-"])
	return "\n".join(lines)


func _show() -> void:
	label.text = words()
	var r: Rect2 = host.get_global_rect() if host != null else Rect2(Vector2.ZERO, Vector2(1080, 1920))
	var k: float = host.pt_k if host != null and "pt_k" in host else 2.75
	label.add_theme_font_size_override("font_size", int(round(10.0 * k)))
	label.position = r.position + Vector2(4.0, 2.0) * k
	label.reset_size()
	back.position = label.position - Vector2(3.0, 1.0) * k
	back.size = label.size + Vector2(6.0, 2.0) * k

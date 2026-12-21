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
## Duo diagnostics step 1 (#49; plan in docs/RECEIPTS.md "#48: Duo diagnostics plan"; Ben, 2026-12-21: "I want to see
## the raw `DisplayServer.get_display_safe_area()` rect, the viewport size, and the exact right-side padding pixels
## we’re applying"). Three lines under the four above, read live at each redraw, nothing in the layout changed:
## - OS SAFE: the display's safe rect as the OS reports it (screen pixels), the window and the screen in pixels, and the
##   pixels a point. Under the tests' stand-in device (host.fake_device) these come from host.DEVICES at 3 pixels a point,
##   as the Test notes card's "This screen" rows do, marked "(stand-in)".
## - VIEWPORT: the game's viewport in its own units (what the layout is drawn in).
## - PAD: the safe-area padding the screen applies (host.safe_l/t/r/b, set by _apply_safe in ui/table/menus.gd) in
##   viewport units, and the right one again in screen pixels and points.
## Duo diagnostics step 2 (#49; Ben, 2026-12-21: "Add a quick debug toggle (or separate test button) flush against the
## right edge so I can mash it and swipe from that edge on-device to verify whether touches get swallowed by an
## invisible system gesture zone or register cleanly in-game"; cards "With the readout (Recommended)", "Only over dead
## space (Recommended)"): a tinted strip over the right padding, the screen's edge to the safe area, top to bottom,
## shown only while the readout is on and the right padding is not 0. It lets every touch through (MOUSE_FILTER_IGNORE:
## the game gets what it would without it) and counts touches itself in _input, only InputEventScreenTouch and
## InputEventScreenDrag, so a touch's emulated mouse event is not counted twice. It flashes on each touch inside it.
## - EDGE: touches that started in the strip, taps (started and lifted inside it), swipes out of it to the left (once a
##   touch), and the nearest any touch came to the screen's right edge, in screen pixels.
## Duo diagnostics step 3 (#49; Ben's card "Add them (Recommended)", 2026-12-21, on his "any Godot/iOS export settings
## that hide system bars or defer screen edges"): IOS: the two project settings as this build has them,
## display/window/ios/suppress_ui_gesture and display/window/ios/hide_home_indicator (both in Godot 4.7.2, default on;
## project.godot sets neither). "?" if a later Godot no longer has one.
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
var strip: ColorRect      # Duo diagnostics step 2: the right-edge strip (over the right padding only)
var edge_starts := 0
var edge_taps := 0
var edge_swipes := 0
var edge_nearest := -1.0  # screen pixels from the right edge, the nearest any touch came (-1: none yet)
var edge_touch := {}      # touch index -> {in_strip: started in it, left: has left it to the left}
var flash_tw: Tween
const STRIP_TINT := Color(1.0, 0.25, 0.65, 0.22)
const STRIP_FLASH := Color(1.0, 0.25, 0.65, 0.6)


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
	strip = ColorRect.new()
	strip.color = STRIP_TINT
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.visible = false
	add_child(strip)   # first: the words are drawn over it where they reach into the padding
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
		edge_starts = 0
		edge_taps = 0
		edge_swipes = 0
		edge_nearest = -1.0
		edge_touch = {}
	_place_strip()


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
	lines.append_array(screen_lines())
	return "\n".join(lines)


## The display as the OS reports it, or the tests' stand-in for it: {safe (Rect2, screen px), win, screen (px),
## scale (px a point), stand_in (bool)}.
func os_now() -> Dictionary:
	if host != null and "fake_device" in host and host.fake_device != "" and host.DEVICES.has(host.fake_device):
		var d: Dictionary = host.DEVICES[host.fake_device]
		var px := Vector2(d.w, d.h) * 3.0
		return {"safe": Rect2(d.l * 3.0, d.t * 3.0, (d.w - d.l - d.r) * 3.0, (d.h - d.t - d.b) * 3.0),
			"win": px, "screen": px, "scale": 3.0, "stand_in": true}
	return {"safe": Rect2(DisplayServer.get_display_safe_area()), "win": Vector2(DisplayServer.window_get_size()),
		"screen": Vector2(DisplayServer.screen_get_size()), "scale": DisplayServer.screen_get_scale(), "stand_in": false}


## Screen pixels a viewport unit across: through the window under the stretch, as safe_insets() scales the other way;
## under the stand-in, through the device's points (3 px each).
func px_per_unit(os: Dictionary) -> float:
	if host == null:
		return 0.0
	if bool(os.stand_in):
		var d: Dictionary = host.DEVICES[host.fake_device]
		var full: float = host.get_parent_area_size().x
		return float(d.w) / full * 3.0 if full > 0.0 else 0.0
	var vp: Vector2 = host.get_viewport_rect().size
	var win: Vector2 = os.win
	return win.x / vp.x if vp.x > 0.0 else 0.0


## The applied right padding (host.safe_r, viewport units) in screen pixels.
func pad_r_px(os: Dictionary) -> float:
	if host == null or not ("safe_r" in host):
		return 0.0
	return host.safe_r * px_per_unit(os)


## The strip's rect in viewport units: the right padding, from the screen's right edge to the safe area's, top to bottom
## (the host is the safe area; its insets reach back out to the screen's edges). Empty when there is no right padding.
func strip_rect() -> Rect2:
	if host == null or not ("safe_r" in host) or host.safe_r <= 0.0:
		return Rect2()
	var r: Rect2 = host.get_global_rect()
	return Rect2(r.end.x, r.position.y - host.safe_t, host.safe_r, r.size.y + host.safe_t + host.safe_b)


func _place_strip() -> void:
	var sr := strip_rect()
	strip.visible = visible and sr.size.x > 0.0
	strip.position = sr.position
	strip.size = sr.size


func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	var drag := event as InputEventScreenDrag
	if not visible or (touch == null and drag == null):
		return
	var pos: Vector2 = touch.position if touch != null else drag.position
	var sr := strip_rect()
	var inside := sr.size.x > 0.0 and sr.has_point(pos)
	var right_edge: float = host.get_global_rect().end.x + host.safe_r if host != null and "safe_r" in host else 0.0
	var from_edge: float = maxf(0.0, right_edge - pos.x) * px_per_unit(os_now())
	if edge_nearest < 0.0 or from_edge < edge_nearest:
		edge_nearest = from_edge
	var i: int = touch.index if touch != null else drag.index
	if touch != null:
		if touch.pressed:
			edge_touch[i] = {"in_strip": inside, "left": false}
			if inside:
				edge_starts += 1
				_flash()
		else:
			var t: Dictionary = edge_touch.get(i, {})
			if bool(t.get("in_strip", false)) and not bool(t.get("left", false)) and inside:
				edge_taps += 1
			edge_touch.erase(i)
	else:
		var t: Dictionary = edge_touch.get(i, {})
		if bool(t.get("in_strip", false)) and not bool(t.get("left", false)) and pos.x < sr.position.x:
			t.left = true
			edge_swipes += 1
		elif inside:
			_flash()


func _flash() -> void:
	if flash_tw != null and flash_tw.is_valid():
		flash_tw.kill()
	strip.color = STRIP_FLASH
	flash_tw = create_tween()
	flash_tw.tween_property(strip, "color", STRIP_TINT, 0.25)


func screen_lines() -> Array:
	var os := os_now()
	var sf: Rect2 = os.safe
	var win: Vector2 = os.win
	var scr: Vector2 = os.screen
	var sc: float = os.scale
	var vp: Vector2 = host.get_viewport_rect().size if host != null else Vector2.ZERO
	var out: Array = []
	out.append("OS SAFE %d,%d %d×%d px  win %d×%d  screen %d×%d  %s px/pt%s" % [int(sf.position.x), int(sf.position.y),
		int(sf.size.x), int(sf.size.y), int(win.x), int(win.y), int(scr.x), int(scr.y), String.num(sc, 2),
		" (stand-in)" if bool(os.stand_in) else ""])
	out.append("VIEWPORT %s×%s" % [String.num(vp.x, 1), String.num(vp.y, 1)])
	if host != null and "safe_r" in host:
		var rpx := pad_r_px(os)
		out.append("PAD L %s T %s R %s B %s  right %d px = %s pt" % [String.num(host.safe_l, 1), String.num(host.safe_t, 1),
			String.num(host.safe_r, 1), String.num(host.safe_b, 1), int(round(rpx)), String.num(rpx / sc if sc > 0.0 else rpx, 1)])
	else:
		out.append("PAD -")
	out.append("EDGE starts %d  taps %d  swipes out %d  nearest %s" % [edge_starts, edge_taps, edge_swipes,
		("%d px" % int(round(edge_nearest))) if edge_nearest >= 0.0 else "-"])
	out.append("IOS suppress gesture %s  hide home indicator %s" % [_setting_word("display/window/ios/suppress_ui_gesture"),
		_setting_word("display/window/ios/hide_home_indicator")])
	return out


static func _setting_word(path: String) -> String:
	if not ProjectSettings.has_setting(path):
		return "?"
	return "on" if bool(ProjectSettings.get_setting(path)) else "off"


func _show() -> void:
	label.text = words()
	var r: Rect2 = host.get_global_rect() if host != null else Rect2(Vector2.ZERO, Vector2(1080, 1920))
	var k: float = host.pt_k if host != null and "pt_k" in host else 2.75
	label.add_theme_font_size_override("font_size", int(round(10.0 * k)))
	label.position = r.position + Vector2(4.0, 2.0) * k
	label.reset_size()
	back.position = label.position - Vector2(3.0, 1.0) * k
	back.size = label.size + Vector2(6.0, 2.0) * k
	_place_strip()

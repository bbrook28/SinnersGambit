## Frame time on the turn screen at 4 players while the dice move (Stage 8f: measured against Stage 8e's code): a
## five-dice roll, Feast's die to the pot, a die bought out of it, then Strike lending a die from another seat, ROUNDS
## times, on the 393 x 852 iPhone shape (884 x 1920 view), drawn in a window with vsync off and no frame cap.
## Each frame: the wall time since the last frame (everything the engine does in a frame, the effects' drawing
## included) and the view's measured render time (CPU and GPU). Prints the mean, the 95th percentile and the worst of
## each, and how many frames took longer than 16.7 ms, over every frame from the first tap of a round
## to 1.6 s after its last.
##   godot --path . --audio-driver Dummy --script res://tools/frame_time.gd -- [rounds=6] [out=PATH] [tier=step|blend]
## Stage 9: since the active seat's window moves (Gluttony's frames, then Wrath's puppet), each counted frame also reads
## the texture memory in use and the static memory; the mean and the peak of each are printed. tier= sets the living
## portraits' tier (SinLive.tier: step as on A10 and older phones, blend as on newer), else the PC's (blend).
## A PC's numbers, not a phone's: compare one code against another on the same machine, never against a budget.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")


class Faces:
	var queue: Array = []
	var at := 0
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		var v: int = queue[at % queue.size()]
		at += 1
		return v


var h
var vp: SubViewport
var rows: Array = []   # [wall ms, render cpu ms, render gpu ms]
var mem: Array = []    # [texture MB, static MB] each counted frame
var counting := false
var last_us := 0


func _initialize() -> void:
	var rounds := 6
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("rounds="):
			rounds = int(a.substr(7))
		if a.begins_with("out="):
			out = a.substr(4)
		if a.begins_with("tier="):
			TableScreen.SinLive.tier = a.substr(5)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	TableScreen.fake_device = "iphone"
	var box := SubViewportContainer.new()
	box.stretch = true
	box.size = Vector2(884.0, 1920.0)
	root.add_child(box)
	vp = SubViewport.new()
	vp.size = Vector2i(884, 1920)
	box.add_child(vp)
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	process_frame.connect(_on_frame)
	for r in rounds:
		await _round()
	var lines: Array = ["frames %d over %d rounds" % [rows.size(), rounds]]
	var names := ["wall", "render cpu", "render gpu"]
	for k in 3:
		var v: Array = rows.map(func(x): return float(x[k]))
		v.sort()
		var mean := 0.0
		for x in v:
			mean += x
		mean /= maxf(1.0, v.size())
		lines.append("%-10s mean %.3f ms  p95 %.3f ms  worst %.3f ms" % [names[k], mean, v[int(v.size() * 0.95)] if not v.is_empty() else 0.0, v[-1] if not v.is_empty() else 0.0])
	lines.append("frames over 16.7 ms: %d" % rows.filter(func(x): return float(x[0]) > 16.7).size())
	for k in 2:
		var mv: Array = mem.map(func(x): return float(x[k]))
		var mm := 0.0
		for x in mv:
			mm += x
		lines.append("%-10s mean %.1f MB  peak %.1f MB" % [["texture", "static"][k], mm / maxf(1.0, mv.size()), mv.max() if not mv.is_empty() else 0.0])
	lines.append("tier: %s" % TableScreen.SinLive.tier)
	for l in lines:
		print("frame_time: ", l)
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
	quit(0)


func _on_frame() -> void:
	var now := Time.get_ticks_usec()
	if counting and last_us > 0:
		var rid := vp.get_viewport_rid()
		rows.append([(now - last_us) / 1000.0,
			RenderingServer.viewport_get_measured_render_time_cpu(rid), RenderingServer.viewport_get_measured_render_time_gpu(rid)])
		mem.append([Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0])
	last_us = now


## One round on a fresh table: the round as motion_clips.gd sets it (round 4, every seat with points and a last roll).
func _round() -> void:
	if h != null:
		h.queue_free()
		await process_frame
	h = TableScreen.new()
	h.rng = Faces.new([6, 4, 5, 5, 6])
	h.sins = ["gluttony", "wrath", "lust", "pride"]
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.size = Vector2(884.0, 1920.0)
	vp.add_child(h)
	await process_frame
	h.animate = true
	tap("deal")
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in 4:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = 3
	h.s.seats[0].dice = 5
	h.s.round_number = 4
	h.s.turn_count = 12
	h._refresh()
	if h.safe_bars != null:
		h.safe_bars.visible = false
	tap("ready")
	await hold(0.5)
	counting = true
	tap("roll")
	await hold(1.6)
	# Stage 11e: a buy then Bite (no buy on a Feast turn since 11d1c: the buy after the Feast did nothing)
	tap("buy")
	await hold(1.2)
	tap("bite")
	tap("target1")
	await hold(1.6)
	# Wrath's turn: Strike on Gluttony (seat 1 here is Wrath), who lends a die
	tap("pass")
	tap("ready")
	await hold(0.4)
	tap("roll")
	await hold(1.4)
	tap("strike")
	tap("target0")
	await hold(0.3)
	tap("choose_die")
	await hold(1.6)
	counting = false


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("frame_time: no button " + key)


## Seconds of frames, by the clock (no frame cap here, so a count of frames would not be time).
func hold(seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame

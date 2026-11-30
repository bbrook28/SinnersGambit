## Evidence for the home screen's room (ui/room.gd), drawn at a phone's own pixels in an off-screen viewport (the
## window is clamped to the monitor) with the fake safe areas. Needs a window (not --headless).
## godot --path . --script res://tools/room_shots.gd                      -> build/room_shots/*.png: the menu at the three supported sizes
##   and at 430 x 932 (Ben's own phone), with a last match, and two crops of the Master at 1320 x 2868, one screen pixel to one pixel
## godot --path . --fixed-fps 60 --script res://tools/room_shots.gd -- clip=motion   -> build/room_shots/clip_motion/%04d.jpg (10 s)
## godot --path . --fixed-fps 60 --script res://tools/room_shots.gd -- clip=reduce   -> build/room_shots/clip_reduce/%04d.jpg (Reduce Motion on)
##   then: ffmpeg -framerate 60 -i build/room_shots/clip_motion/%04d.jpg -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" -pix_fmt yuv420p -crf 18 build/room_shots/menu_motion.mp4
## godot --path . --script res://tools/room_shots.gd -- snap=1            -> build/room_shots/snap_check.txt (where a rig is drawn, Control snapping on and off)
## godot --path . --script res://tools/room_shots.gd -- perf=1            -> build/room_shots/perf_pc.txt (frame time, video memory)
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Room = preload("res://ui/room.gd")
const DIR := "res://build/room_shots"
const PX := {"iphone": Vector2i(1179, 2556), "iphone17": Vector2i(1206, 2622), "iphone15_max": Vector2i(1290, 2796), "iphone_max": Vector2i(1320, 2868)}
const STILLS := ["iphone", "iphone17", "iphone15_max", "iphone_max"]   # the three supported sizes and Ben's own phone
## The two crops of the Master (is he soft at 1.84 times his pixels?): the middle of each in his picture's own 998 pixels.
const CROPS := {"skull": Vector2(488, 215), "robe_trim": Vector2(330, 430)}
const CROP_PX := 640

var vp: SubViewport
var h
var lines: PackedStringArray = []
var bars := false   # bars=1: the unsafe zones drawn as red bars over the stills (off: the picture as the phone shows it)
var tag := ""   # tag=<word>: added to every still's file name (menu<tag>_<size>.png)


func _initialize() -> void:
	var clip := ""
	var perf := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
		if a == "perf=1":
			perf = true
		if a.begins_with("tag="):
			tag = a.substr(4)
		if a == "bars=1":
			bars = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	root.size = Vector2i(393, 852)
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()   # the phone's picture, small, in the window
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_SCALE
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	if OS.get_cmdline_user_args().has("snap=1"):
		await _snap()
	elif clip != "":
		await _clip(clip)
	elif perf:
		await _perf()
	else:
		await _shots()
	quit(0)


## The menu at a device's pixels. still: nothing moves (the clock at zero).
func _menu(device: String, still: bool) -> void:
	if h != null:
		h.get_parent().queue_free()
		await process_frame
	TableScreen.still = still
	TableScreen.fake_device = device
	vp.size = PX[device]
	var frame := Control.new()
	frame.size = Vector2(PX[device])
	vp.add_child(frame)
	h = TableScreen.new()
	h.menu_first = true
	frame.add_child(h)
	for i in 8:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = bars


func _save(name: String) -> void:
	for i in 4:
		await process_frame
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [DIR, name]))
	print("shot ", name, " ", vp.size)


func _shots() -> void:
	for device in STILLS:
		await _menu(device, true)
		await _save("menu%s_%dx%d" % [tag, PX[device].x, PX[device].y])
		if not h.room.missing.is_empty():
			print("MISSING pictures: ", h.room.missing)
		if device == "iphone":
			h.last_log = h.log   # the menu with a last match to show
			h._refresh()
			await _save("menu%s_1179x2556_last_log" % tag)
		if device == "iphone_max":
			await _crops()


## The Master at 1320 x 2868, cut out of the still with no scaling: one pixel of the phone's screen is one pixel here.
func _crops() -> void:
	var img: Image = vp.get_texture().get_image()
	var room = h.room
	var mr: Rect2 = Room.slot_of(room.table, "master").rect
	var px_pt: float = float(vp.size.x) / Room.W
	for name in CROPS:
		var mid: Vector2 = (mr.position + CROPS[name] * mr.size.x / 998.0) * px_pt
		var at := Vector2i(clampi(int(mid.x) - CROP_PX / 2, 0, img.get_width() - CROP_PX), clampi(int(mid.y) - CROP_PX / 2, 0, img.get_height() - CROP_PX))
		img.get_region(Rect2i(at, Vector2i(CROP_PX, CROP_PX))).save_png(ProjectSettings.globalize_path("%s/crop%s_%s_1320x2868.png" % [DIR, tag, name]))
		print("crop ", name, " at ", at, ": the Master is drawn at %.3f times his file's pixels" % (mr.size.x * px_pt / 998.0))


func _clip(kind: String) -> void:
	var dir := "%s/clip_%s" % [DIR, kind]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + "/" + f))
	await _menu("iphone", false)
	if kind == "reduce":
		h.reduce_motion = true
		h._refresh()
	print("clip ", kind, ": room running ", h.room.running, ", hold ", h.room.hold)
	for i in 600:
		await process_frame
		vp.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%04d.jpg" % [dir, i + 1]), 0.92)
	print("clip ", kind, ": 600 frames, clock ", h.room.clock)


## snap=1 -> build/room_shots/snap_check.txt: where a rig is DRAWN as the camera moves a pixel at a time (a third of a
## point at 1179 wide), with the room viewport's Control snapping on (the engine's default) and off (as the room sets it).
## A magenta square rides a window's rig (depth 1, clear of the Master); its left edge is found in the room viewport's own picture.
func _snap() -> void:
	await _menu("iphone", true)
	var room = h.room
	var probe := ColorRect.new()
	probe.color = Color(1, 0, 1)
	probe.position = Vector2(100, 130)
	probe.size = Vector2(6, 6)
	var rig: Control = room.rigs.window_pride_glass
	room.rigs.fx_room_top.add_sibling(probe)   # drawn over everything
	var px_pt: float = room.stage.scale.x
	say("room viewport %s, %.3f pixels a point; the probe follows a window's rig (depth 1) at x 100 pt" % [str(room.vp.size), px_pt])
	for snap in [true, false]:
		room.vp.gui_snap_controls_to_pixels = snap
		var ok := 0
		var seen := {}
		var rows: PackedStringArray = []
		for i in range(0, 13):
			var off: float = i / px_pt   # the rig's offset wanted, points: i pixels
			room.clock = Room.DRIFT_X_S / TAU * asin(off / Room.DRIFT)
			room._apply()
			probe.position = Vector2(100, 130) + rig.position
			room.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			for k in 3:
				await process_frame
			var img: Image = room.vp.get_texture().get_image()
			var got := -1
			for x in img.get_width():
				for y in range(int(125 * px_pt), int(140 * px_pt), 2):
					var c: Color = img.get_pixel(x, y)
					if c.r > 0.6 and c.b > 0.6 and c.g < 0.35:
						got = x
						break
				if got >= 0:
					break
			var want: int = int(floor((100.0 + rig.position.x) * px_pt + 0.5))
			if i > 0:   # the first step may still hold the other mode's transform
				seen[got] = true
				if got == want:
					ok += 1
			rows.append("%.3f pt -> px %d (exact %d)" % [rig.position.x, got, want])
		say("snap %s: %d of 12 one-pixel steps drawn at the exact pixel, %d different places | %s" % ["ON " if snap else "OFF", ok, seen.size(), ", ".join(rows)])
	room.vp.gui_snap_controls_to_pixels = false
	var f := FileAccess.open(DIR + "/snap_check.txt", FileAccess.WRITE)
	f.store_string("
".join(lines) + "
")
	f.close()


func say(t: String) -> void:
	print(t)
	lines.append(t)


func _perf() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	say("Godot %s | renderer %s | adapter %s (PC numbers, not a phone's)" % [Engine.get_version_info().string,
		ProjectSettings.get_setting("rendering/renderer/rendering_method"), RenderingServer.get_video_adapter_name()])
	for device in ["iphone", "iphone_max"]:
		for cfg in [["motion on, glow off", false, false], ["motion on, glow on", false, true], ["held still (Reduce Motion), glow off", true, false]]:
			await _menu(device, false)
			h.reduce_motion = cfg[1]
			h._refresh()
			h.room.set_glow(cfg[2])
			var rid: RID = h.room.vp.get_viewport_rid()
			RenderingServer.viewport_set_measure_render_time(rid, true)
			for i in 60:
				await process_frame
			var cpu := 0.0
			var gpu := 0.0
			var worst := 0.0
			var t0 := Time.get_ticks_usec()
			var last := t0
			for i in 600:
				await process_frame
				cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
				gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
				var now := Time.get_ticks_usec()
				worst = maxf(worst, (now - last) / 1000.0)
				last = now
			say("%dx%d %s | room viewport cpu %.3f ms, gpu %.3f ms | whole frame avg %.3f ms, worst %.3f ms | draw calls %d | texture mem %.1f MB, video mem %.1f MB | room clock %.1f" % [
				PX[device].x, PX[device].y, cfg[0], cpu / 600.0, gpu / 600.0, (Time.get_ticks_usec() - t0) / 1000.0 / 600.0, worst,
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, h.room.clock])
	var f := FileAccess.open(DIR + "/perf_pc.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()

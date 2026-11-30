## Evidence for the home screen's room (ui/room.gd), drawn at a phone's own pixels in an off-screen viewport (the
## window is clamped to the monitor) with the fake safe areas. Needs a window (not --headless).
## godot --path . --script res://tools/room_shots.gd                      -> build/room_shots/*.png (the three sizes, hem haze off, glow on)
## godot --path . --fixed-fps 60 --script res://tools/room_shots.gd -- clip=motion   -> build/room_shots/clip_motion/%04d.jpg (10 s)
## godot --path . --fixed-fps 60 --script res://tools/room_shots.gd -- clip=reduce   -> build/room_shots/clip_reduce/%04d.jpg (Reduce Motion on)
##   then: ffmpeg -framerate 60 -i build/room_shots/clip_motion/%04d.jpg -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" -pix_fmt yuv420p -crf 18 build/room_shots/menu_motion.mp4
## godot --path . --script res://tools/room_shots.gd -- perf=1            -> build/room_shots/perf_pc.txt (frame time, video memory)
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const DIR := "res://build/room_shots"
const PX := {"iphone": Vector2i(1179, 2556), "iphone17": Vector2i(1206, 2622), "iphone_max": Vector2i(1320, 2868)}

var vp: SubViewport
var h
var lines: PackedStringArray = []


func _initialize() -> void:
	var clip := ""
	var perf := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
		if a == "perf=1":
			perf = true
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
	if clip != "":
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


func _save(name: String) -> void:
	for i in 4:
		await process_frame
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [DIR, name]))
	print("shot ", name, " ", vp.size)


func _shots() -> void:
	for device in TableScreen.SUPPORTED:
		await _menu(device, true)
		await _save("menu_%dx%d" % [PX[device].x, PX[device].y])
		if device == "iphone":
			h.room.set_hem_haze(false)
			await _save("menu_1179x2556_hem_haze_off")
			h.room.set_hem_haze(true)
			h.room.set_glow(true)
			await _save("menu_1179x2556_glow_on")
			h.room.set_glow(false)
			h.last_log = h.log   # the menu with a last match to show
			h._refresh()
			await _save("menu_1179x2556_last_log")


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

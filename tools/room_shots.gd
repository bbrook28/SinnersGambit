## Evidence for the home screen's room (ui/room.gd), drawn at a phone's own pixels in an off-screen viewport (the
## window is clamped to the monitor) with the fake safe areas. Needs a window (not --headless).
## godot --path . --script res://tools/room_shots.gd                      -> build/room_shots/*.png: the menu at the three supported sizes
##   and at 430 x 932 (Ben's own phone), each with and without a last match and with Test notes on and off, and two crops of
##   the Master at 1320 x 2868, one screen pixel to one pixel;
##   build/room_shots/brightness.txt: the mean and peak brightness of the dice's box against the other areas;
##   build/room_shots/contrast.txt: the contrast of each piece of lettering against what is under it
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
		if not h.room.missing.is_empty():
			print("MISSING pictures: ", h.room.missing)
		# the four states: with and without a last match, Test notes on and off
		for st in [[false, true], [true, true], [false, false], [true, false]]:
			TableScreen.test_notes = st[1]
			h.last_log = h.log if st[0] else null
			h._refresh()
			var state: String = ("a last match" if st[0] else "no last match") + (", Test notes on" if st[1] else ", Test notes off")
			await _save("menu%s_%dx%d%s%s" % [tag, PX[device].x, PX[device].y, "_last_match" if st[0] else "", "" if st[1] else "_notes_off"])
			if st[1]:
				_brightness(device, state)
				await _contrast(device, state)
			if device == "iphone_max" and st == [false, true]:
				await _crops()
		TableScreen.test_notes = true
	for nm in [["brightness", lines], ["contrast", clines]]:
		var f := FileAccess.open("%s/%s%s.txt" % [DIR, nm[0], tag], FileAccess.WRITE)
		f.store_string("\n".join(nm[1]) + "\n")
		f.close()


var clines: PackedStringArray = []


func csay(t: String) -> void:
	print(t)
	clines.append(t)


## A color's relative luminance (WCAG 2: the sRGB values made linear).
func _rel(c: Color) -> float:
	var lin := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * lin.call(c.r) + 0.7152 * lin.call(c.g) + 0.0722 * lin.call(c.b)


## The contrast of each piece of lettering against what is under it (requirements 58 and 136), from the drawn pixels:
## the still with the lettering, and the same still without it. A piece's ink is where the picture with the lettering
## is the lettering's own color (each channel within 0.06: the letters' solid middles, not their blended edges); what is
## under it is the picture without the lettering at those pixels. The contrast is WCAG's (L1 + 0.05) / (L2 + 0.05), given
## against the mean of what is under the ink and against its brightest part (the level only 5% of those pixels pass).
## For the title's two lines, also where the capitals' ink starts and ends, against where the code sets it.
func _contrast(device: String, state: String) -> void:
	var with: Image = vp.get_texture().get_image()
	h.menu_col.visible = false
	for i in 4:
		await process_frame
	var bare: Image = vp.get_texture().get_image()
	h.menu_col.visible = true
	for i in 4:
		await process_frame
	var u: float = float(vp.size.x) / Room.W
	var pieces := [["title, SINNERS'", h.menu_title], ["title, GAMBIT", h.menu_title2], ["PLAY", h.menu_play]]
	for key in h.menu_links:
		pieces.append(["link %s%s" % [h.menu_links[key].word.text, "" if h.menu_links[key].rule != null else " (off)"], h.menu_links[key].word])
	pieces.append(["version", h.menu_version])
	csay("%s, %d x %d, %s:" % [device, vp.size.x, vp.size.y, state])
	for p in pieces:
		var l: Label = p[1]
		var ink: Color = l.get_theme_color("font_color")
		var r: Rect2 = l.get_global_rect()
		var under: Array = []
		var top := -1
		var bottom := -1
		for y in range(maxi(0, int(r.position.y)), mini(with.get_height(), int(ceil(r.end.y)))):
			for x in range(maxi(0, int(r.position.x)), mini(with.get_width(), int(ceil(r.end.x)))):
				var c: Color = with.get_pixel(x, y)
				if absf(c.r - ink.r) < 0.06 and absf(c.g - ink.g) < 0.06 and absf(c.b - ink.b) < 0.06:
					var b: Color = bare.get_pixel(x, y)
					if absf(b.r - ink.r) < 0.06 and absf(b.g - ink.g) < 0.06 and absf(b.b - ink.b) < 0.06:
						continue   # the picture is this color here without the lettering too: not ink
					under.append(_rel(b))
					if top < 0:
						top = y
					bottom = y
		if under.is_empty():
			csay("  %-24s no ink found" % p[0])
			continue
		under.sort()
		var mean := 0.0
		for v in under:
			mean += v
		mean /= under.size()
		var hi: float = under[int((under.size() - 1) * 0.95)]
		var li: float = _rel(ink)
		var line := "  %-24s ink #%s  contrast %.1f : 1 against the mean under it, %.1f : 1 against the brightest under it  (%d ink pixels)" % [
			p[0], ink.to_html(false), (li + 0.05) / (mean + 0.05), (maxf(li, hi) + 0.05) / (minf(li, hi) + 0.05), under.size()]
		if l.has_meta("cap_top"):
			var want: float = float(l.get_meta("cap_top")) + h.global_position.y / u   # the screen sits inside the safe area
			line += "  capitals drawn from %.1f to %.1f pt, set to start at %.1f" % [top / u, (bottom + 1) / u, want]
		csay(line)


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


## The still frame's brightness, area by area (requirement: Play is the brightest thing in the lower half). The dice's box
## is the three dice slots' bounds. The others do not overlap it: the table to its left and to its right (the same rows;
## the candles' feet stand in them), the Master's robe above the table's far edge on each side (the dice's box's size,
## between the candles), and each link's tap area. Brightness is the luma of the screen's own values (0 to 1): the mean,
## the peak as the level only the brightest 0.5% of the area's pixels pass, and the single brightest pixel.
func _brightness(device: String, state: String) -> void:
	var img: Image = vp.get_texture().get_image()
	var tb: Dictionary = h.room.table
	var u: float = float(vp.size.x) / Room.W
	var box: Rect2 = Room.slot_of(tb, "dice_five").rect.merge(Room.slot_of(tb, "dice_two").rect).merge(Room.slot_of(tb, "dice_skull").rect)
	var ty: float = tb.table_y
	var left_end: float = Room.slot_of(tb, "candle_left_body").rect.end.x
	var right_start: float = Room.slot_of(tb, "candle_right_body").rect.position.x
	var areas := [["the dice's box", box],
		["table, left of it", Rect2(0, box.position.y, box.position.x, box.size.y)],
		["table, right of it", Rect2(box.end.x, box.position.y, Room.W - box.end.x, box.size.y)],
		["robe above the edge, left", Rect2(left_end, ty - box.size.y, box.size.x, box.size.y)],
		["robe above the edge, right", Rect2(right_start - box.size.x, ty - box.size.y, box.size.x, box.size.y)]]
	for nm in Room.LINKS:
		areas.append([nm, Room.slot_of(tb, nm).rect])
	var lower := Rect2(0, tb.mid, Room.W, float(vp.size.y) / u - tb.mid)
	say("%s, %d x %d, %s (the still frame; Reduce Motion, still and headless hold this frame):" % [device, vp.size.x, vp.size.y, state])
	var got := []
	for a in areas:
		var m := _measure(img, a[1], u, Rect2())
		got.append(m)
		say("  %-28s mean %.3f  peak %.3f  brightest pixel %.3f   (%s pt)" % [a[0], m[0], m[1], m[2], str(a[1])])
	var rest := _measure(img, lower, u, box)
	say("  %-28s mean %.3f  peak %.3f  brightest pixel %.3f   (for reference: it holds the candles and, where it is below the middle, the right flame)" % ["lower half, less the box", rest[0], rest[1], rest[2]])
	var mean_ok := true
	var peak_ok := true
	for i in range(1, got.size()):
		mean_ok = mean_ok and got[0][0] > got[i][0]
		peak_ok = peak_ok and got[0][1] > got[i][1]
	say("  the dice's box is the highest of the listed areas on mean: %s; on peak: %s" % ["yes" if mean_ok else "NO", "yes" if peak_ok else "NO"])
	# "PLAY" is part of Play and may be brighter than the links (Ben, 2026-11-30): listed, not one of the areas above
	var pl := _measure(img, Room.slot_of(tb, "ui_play_label").rect, u, Rect2())
	say("  %-28s mean %.3f  peak %.3f  brightest pixel %.3f   (for reference: the word under the dice, not one of the areas compared)" % ["ui_play_label (PLAY)", pl[0], pl[1], pl[2]])


## [mean, the level the brightest 0.5% pass, the brightest pixel] of the luma in a rect (points) of the picture, leaving out skip.
func _measure(img: Image, r: Rect2, u: float, skip: Rect2) -> Array:
	var x0: int = clampi(int(round(r.position.x * u)), 0, img.get_width())
	var x1: int = clampi(int(round(r.end.x * u)), 0, img.get_width())
	var y0: int = clampi(int(round(r.position.y * u)), 0, img.get_height())
	var y1: int = clampi(int(round(r.end.y * u)), 0, img.get_height())
	var sk := Rect2i(int(round(skip.position.x * u)), int(round(skip.position.y * u)), int(round(skip.size.x * u)), int(round(skip.size.y * u)))
	var hist := PackedInt32Array()
	hist.resize(256)
	var sum := 0.0
	var n := 0
	var top := 0.0
	for y in range(y0, y1):
		for x in range(x0, x1):
			if sk.has_point(Vector2i(x, y)):
				continue
			var c: Color = img.get_pixel(x, y)
			var l: float = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			sum += l
			n += 1
			top = maxf(top, l)
			hist[clampi(int(l * 255.0), 0, 255)] += 1
	if n == 0:
		return [0.0, 0.0, 0.0]
	var over := 0
	var peak := 0.0
	for i in range(255, -1, -1):
		over += hist[i]
		if over >= n * 0.005:
			peak = i / 255.0
			break
	return [sum / n, peak, top]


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

## Evidence for the home screen's room (ui/room.gd), drawn at a phone's own pixels in an off-screen viewport (the
## window is clamped to the monitor) with the fake safe areas. Needs a window (not --headless).
## godot --path . --script res://tools/room_shots.gd                      -> build/room_shots/*.png: the menu at the three supported sizes
##   and at 430 x 932 (Ben's own phone), each with and without a last match and with Test notes on and off, and two crops of
##   the Master and two of the table's far edge (a square and the whole width) at 1320 x 2868, one screen pixel to one pixel;
##   build/room_shots/brightness.txt: the mean and peak brightness of the dice's box against the other areas;
##   build/room_shots/contrast.txt: the contrast of the version line against what is under it, and
##   build/room_shots/contrast_frames/: each still (all four states: the pair of links of a build without Test notes
##   too) with and without the painted lettering and places.json (where each piece is drawn and its mask)
##   then: python build/room_tools/menu_contrast.py   (adds the painted pieces' contrast to contrast.txt: their letter
##   faces against the ring around them and against what is under them, at the four sizes)
## godot --path . --audio-driver Dummy --script res://tools/room_shots.gd -- letters=1   -> build/room_shots/letters_*_1320x2868.png:
##   the painted lettering at 1320 x 2868, one screen pixel to one pixel: the title, the lower table (no last match, and a
##   last match), the three links' row with each pixel as 3 x 3 (links_3x), "PLAY" and each link held, and the shine half
##   way across "PLAY", the same frame without it and the two side by side, then the same pair with the band's middle on
##   the word's fullest columns (shine_letter: for the numbers) (the held ones and the shine with motion on)
##   and letters_glint.txt: what the candles' glint changes on each piece, in numbers
##   then (after pressed=1 too): python build/room_tools/pressed_letters.py   (pressed_letters.txt: each piece's letter
##   faces at rest and held in the still frame; shine.txt: PLAY's faces at the shine's middle against the frame without it)
## godot --path . --fixed-fps 60 --audio-driver Dummy --script res://tools/room_shots.gd -- clip=motion   -> build/room_shots/clip_motion/%04d.jpg
##   and clip_motion_sounds.txt: the app from a cold launch at 430 x 932 (Ben's own phone), a last match kept and Test notes on.
##   The full entrance, 20 s of idle, a press and hold on each of the four tappable things (the finger then slides off,
##   so nothing opens), then Play through the throw into the next screen. The touches go through the viewport as a
##   phone's would; the white ring is the finger (the tool's, not the game's).
## godot --path . --fixed-fps 60 --audio-driver Dummy --script res://tools/room_shots.gd -- clip=reduce   -> clip_reduce/: the same touches with Reduce Motion on from the first frame
##   then: python3 build/room_tools/mux_clip.py . motion   (the frames and the sounds the game asked for, at their frames, as menu_motion.mp4)
##   fps=<n>: the Master bows at n frames a second (the build plays Room.BOW_FPS). out=<name>: the
##   frames in clip_<name>/ and the list in clip_<name>_sounds.txt (mux with <name>). skip=<s>: a skip clip: a tap on Play s
##   seconds into the entrance (it only skips: the menu is finished at once and the entrance's sounds stop, the list
##   says "stop" there), then 3 s later a tap on Play that throws. For example:
##   godot --path . --fixed-fps 60 --audio-driver Dummy --script res://tools/room_shots.gd -- clip=motion fps=8 out=motion_8fps
##   godot --path . --fixed-fps 60 --audio-driver Dummy --script res://tools/room_shots.gd -- clip=motion skip=1.9 out=motion_skip
## godot --path . --audio-driver Dummy --script res://tools/room_shots.gd -- pressed=1   -> build/room_shots/pressed_<thing>_1290x2796[_still].png:
##   each of the four tappable things held down at 430 x 932, with motion on (the dip, the shrink, brighter) and with still
##   on (brighter only), and pressed_brightness.txt: the dice's box and each link's area, at rest and held, in the still frame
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
var bow_fps := 0.0   # fps=<n>: the Master's bowing speed in a clip (0: the room's own, Room.BOW_FPS)
var skip_at := -1.0  # skip=<s>: the skip clip (see the top of the file)
var out_name := ""   # out=<name>: the clip's folder and list are named for it (else the clip's kind)


## The finger in a clip or a pressed still: a ring over the phone's picture where a touch is down.
class Finger extends Control:
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 44.0, Color(1, 1, 1, 0.16))
		draw_arc(Vector2.ZERO, 46.0, 0.0, TAU, 48, Color(1, 1, 1, 0.9), 5.0, true)


var finger: Control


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
		if a.begins_with("fps="):
			bow_fps = float(a.substr(4))
		if a.begins_with("skip="):
			skip_at = float(a.substr(5))
		if a.begins_with("out="):
			out_name = a.substr(4)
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
	elif OS.get_cmdline_user_args().has("edge=1"):
		await _edge()
	elif OS.get_cmdline_user_args().has("pressed=1"):
		await _pressed()
	elif OS.get_cmdline_user_args().has("letters=1"):
		await _letters()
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
			await _contrast(device, state, st[1])   # both builds: the three links, and the pair without Test notes
			if device == "iphone_max" and st == [false, true]:
				await _crops()
		TableScreen.test_notes = true
	for nm in [["brightness", lines], ["contrast", clines]]:
		var f := FileAccess.open("%s/%s%s.txt" % [DIR, nm[0], tag], FileAccess.WRITE)
		f.store_string("\n".join(nm[1]) + "\n")
		f.close()
	var pf := FileAccess.open("%s/contrast_frames/places%s.json" % [DIR, tag], FileAccess.WRITE)
	pf.store_string(JSON.stringify(places, "  "))
	pf.close()


var clines: PackedStringArray = []


func csay(t: String) -> void:
	print(t)
	clines.append(t)


## A color's relative luminance (WCAG 2: the sRGB values made linear).
func _rel(c: Color) -> float:
	var lin := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * lin.call(c.r) + 0.7152 * lin.call(c.g) + 0.0722 * lin.call(c.b)


var places := {}   # a still's name -> {px_per_pt, pieces: {slot: {at: its picture's rect in the still, mask, off}}}


## The lettering's contrast (requirements 58 and 136), from the drawn pixels.
## - The version line (live text): its ink is where the still is its own color (each channel within 0.06: the letters'
##   solid middles, not their blended edges); what is under it is the still without it at those pixels. WCAG's
##   (L1 + 0.05) / (L2 + 0.05), against the mean of what is under the ink and against its brightest part (the level only
##   5% of those pixels pass).
## - The painted pieces have no one ink color: this saves the still with them and without them, and where each is drawn
##   with its mask, for build/room_tools/menu_contrast.py (see the top of this file).
func _contrast(device: String, state: String, notes: bool) -> void:
	var room = h.room
	var name := "%dx%d%s%s" % [vp.size.x, vp.size.y, "_last_match" if h.last_log != null else "", "" if notes else "_notes_off"]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/contrast_frames"))
	var with: Image = vp.get_texture().get_image()
	with.save_png(ProjectSettings.globalize_path("%s/contrast_frames/%s%s_with.png" % [DIR, name, tag]))
	h.menu_version.visible = false
	for i in 4:
		await process_frame
	var bare: Image = vp.get_texture().get_image()
	var u: float = float(vp.size.x) / Room.W
	var here := {}
	for nm in room.letters:
		var pic: Control = room.letters[nm].pic
		var r: Rect2 = pic.get_global_rect()
		here[nm] = {"at": [r.position.x, r.position.y, r.size.x, r.size.y], "mask": ProjectSettings.globalize_path(str(room.nodes[nm].get_meta("src")).trim_suffix(".png") + "_mask.png"),
			"off": room.links_off.has(nm), "gain": room.letters[nm].gain}
		room.nodes[nm].visible = false
	room.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in 4:
		await process_frame
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/contrast_frames/%s%s_bare.png" % [DIR, name, tag]))
	for nm in room.letters:
		room.nodes[nm].visible = true
	h.menu_version.visible = true
	room.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in 4:
		await process_frame
	places[name] = {"px_per_pt": u, "state": state, "device": device, "notes": notes, "pieces": here}
	csay("%s, %d x %d, %s:" % [device, vp.size.x, vp.size.y, state])
	var l: Label = h.menu_version
	var ink: Color = l.get_theme_color("font_color")
	var r: Rect2 = l.get_global_rect()
	var under: Array = []
	for y in range(maxi(0, int(r.position.y)), mini(with.get_height(), int(ceil(r.end.y)))):
		for x in range(maxi(0, int(r.position.x)), mini(with.get_width(), int(ceil(r.end.x)))):
			var c: Color = with.get_pixel(x, y)
			if absf(c.r - ink.r) < 0.06 and absf(c.g - ink.g) < 0.06 and absf(c.b - ink.b) < 0.06:
				var b: Color = bare.get_pixel(x, y)
				if absf(b.r - ink.r) < 0.06 and absf(b.g - ink.g) < 0.06 and absf(b.b - ink.b) < 0.06:
					continue   # the picture is this color here without the lettering too: not ink
				under.append(_rel(b))
	if under.is_empty():
		csay("  %-24s no ink found" % "version")
		return
	under.sort()
	var mean := 0.0
	for v in under:
		mean += v
	mean /= under.size()
	var hi: float = under[int((under.size() - 1) * 0.95)]
	var li: float = _rel(ink)
	csay("  %-24s ink #%s  contrast %.1f : 1 against the mean under it, %.1f : 1 against the brightest under it  (%d ink pixels)" % [
		"version", ink.to_html(false), (li + 0.05) / (mean + 0.05), (maxf(li, hi) + 0.05) / (minf(li, hi) + 0.05), under.size()])


## letters=1: see the top of the file.
func _letters() -> void:
	var cut := func(img: Image, name: String, from_y: int, tall: int) -> void:
		img.get_region(Rect2i(0, from_y, img.get_width(), mini(tall, img.get_height() - from_y))).save_png(ProjectSettings.globalize_path("%s/letters_%s_1320x2868.png" % [DIR, name]))
		print("crop letters_", name)
	await _menu("iphone_max", true)
	var u: float = float(vp.size.x) / Room.W
	var ty: int = int(round(float(h.room.table.table_y) * u)) - 40
	for last in [false, true]:
		h.last_log = h.log if last else null
		h._refresh()
		for i in 6:
			await process_frame
		var img: Image = vp.get_texture().get_image()
		if not last:
			cut.call(img, "title", 0, 760)
		cut.call(img, "lower_last_match" if last else "lower", ty, 99999)
		if last:
			# the three links side by side at rest, each screen pixel as 3 x 3 (nothing smoothed), for their color: the rows of
			# their tap areas, the whole width
			var row: Rect2 = Room.slot_of(h.room.table, "ui_how_to_play").rect
			var links: Image = img.get_region(Rect2i(0, int(row.position.y * u), img.get_width(), int(ceil(row.size.y * u))))
			links.resize(links.get_width() * 3, links.get_height() * 3, Image.INTERPOLATE_NEAREST)
			links.save_png(ProjectSettings.globalize_path("%s/letters_links_3x_1320x2868.png" % DIR))
			print("crop letters_links_3x")
	# the glint, in numbers: the still with it and without it (GLINT 0), piece by piece: how many of the picture's pixels
	# it changes and by how much (luma, 0 to 1), and the same for a flame at its brightest flicker against its dimmest
	var out: PackedStringArray = ["The candles' glint on the lettering at 1320 x 2868, a last match (Room.GLINT %.2f, GLINT_EDGE %.1f pt). Luma is 0 to 1." % [Room.GLINT, Room.GLINT_EDGE]]
	var room0 = h.room
	var grab := func(glint: float, level: float) -> Image:
		for m in room0.letter_mats:
			m.set_shader_parameter("glint", glint)
			m.set_shader_parameter("level0", level)
			m.set_shader_parameter("level1", level)
		room0.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		for i in 4:
			await process_frame
		return vp.get_texture().get_image()
	var none: Image = await grab.call(0.0, 1.0)
	var rest: Image = await grab.call(Room.GLINT, 1.0)
	var low: Image = await grab.call(Room.GLINT, 0.84)
	var high: Image = await grab.call(Room.GLINT, 1.16)
	await grab.call(Room.GLINT, 1.0)
	var luma := func(c: Color) -> float: return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
	for nm in room0.letters:
		var r: Rect2 = room0.letters[nm].pic.get_global_rect()
		var n := 0
		var sum := 0.0
		var most := 0.0
		var n2 := 0
		var most2 := 0.0
		for y in range(maxi(0, int(r.position.y)), mini(none.get_height(), int(r.end.y))):
			for x in range(maxi(0, int(r.position.x)), mini(none.get_width(), int(r.end.x))):
				var d: float = luma.call(rest.get_pixel(x, y)) - luma.call(none.get_pixel(x, y))
				if absf(d) > 0.004:
					n += 1
					sum += d
					most = maxf(most, d)
				var d2: float = absf(luma.call(high.get_pixel(x, y)) - luma.call(low.get_pixel(x, y)))
				if d2 > 0.004:
					n2 += 1
					most2 = maxf(most2, d2)
		out.append("  %-22s with the glint against without: %d pixels change (over 1/255), by %.3f on average, %.3f at the most; a flame at its brightest flicker against its dimmest: %d pixels change, %.3f at the most" % [nm, n, sum / maxi(1, n), most, n2, most2])
	var gf := FileAccess.open(DIR + "/letters_glint.txt", FileAccess.WRITE)
	gf.store_string("
".join(out) + "
")
	gf.close()
	for l in out:
		print(l)
	# with motion on: a press dips and shrinks the piece as well as lighting it, and the shine crosses "PLAY"
	await _launch("iphone_max", false)
	for i in 12:
		await process_frame
	var room = h.room
	room.end_entrance()
	room.set_process(false)   # the clock is set by hand from here: each frame is the moment asked for
	room.clock = room.shine0 - 1.0
	room._apply()
	for th in [["play", "play_held", "ui_play"], ["main_rules", "how_to_play_held", "ui_how_to_play"], ["last_log", "last_match_held", "ui_last_match_log"], ["settings", "settings_held", "ui_settings"]]:
		_touch(h.btn[th[0]].get_global_rect().get_center(), true)
		finger.visible = false
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		cut.call(vp.get_texture().get_image(), th[1], ty, 99999)
		print("  held: ", th[0], " look ", room.press_look(th[2]))
		_slide(Vector2(60, 420))
		_touch(Vector2(60, 420), false)
		room.pressed = {}   # at rest at once: the next shot is of one thing held, nothing easing back
		room._apply()
	# the shine half way across the word, the same frame without it (its gain at nothing; the clock is not touched), and
	# the two side by side. Then the same pair with the band's middle on the word's fullest columns: half way across, the
	# middle lies in the gap between two letters, so there are few face pixels there to measure the shine by.
	var play_lt: Dictionary = room.letters.ui_play_label
	var pr: Rect2 = play_lt.pic.get_global_rect()
	var inked: Rect2 = play_lt.pic.get_meta("inked")
	var faces: Image = play_lt.mat.get_shader_parameter("mask").get_image()
	if faces.is_compressed():
		faces.decompress()
	var wide_pt: float = play_lt.pic.size.x   # the picture's width in points (inked is in them)
	var full := 0.5
	var most := -1
	for step in range(25, 76):   # the band's middle from a quarter to three quarters of the way across
		var f: float = step / 100.0
		var n := 0
		for x in range(int((inked.position.x + (f - 0.02) * inked.size.x) / wide_pt * faces.get_width()), int((inked.position.x + (f + 0.02) * inked.size.x) / wide_pt * faces.get_width())):
			for y in range(0, faces.get_height(), 4):
				if faces.get_pixel(x, y).r > 0.5:
					n += 1
		if n > most:
			most = n
			full = f
	var shots := {}
	for sh in [["mid", 0.5], ["letter", full]]:
		room.clock = room.shine0 + (float(sh[1]) + Room.SHINE_BAND / 2.0) / (1.0 + Room.SHINE_BAND) * Room.SHINE_S
		room._apply()
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var shine_img: Image = vp.get_texture().get_image()
		var at: float = room.shine_pos()
		cut.call(shine_img, "shine_" + sh[0], ty, 99999)
		print("  the shine at ", at, " of the piece's inked width ", inked)
		play_lt.mat.set_shader_parameter("shine_gain", 0.0)
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var plain_img: Image = vp.get_texture().get_image()
		play_lt.mat.set_shader_parameter("shine_gain", Room.SHINE_LIGHT)
		cut.call(plain_img, "shine_%s_none" % sh[0], ty, 99999)
		shots[sh[0]] = at
		if sh[0] == "mid":
			var tall: int = shine_img.get_height() - ty
			var beside := Image.create(shine_img.get_width() * 2, tall, false, shine_img.get_format())
			beside.blit_rect(shine_img, Rect2i(0, ty, shine_img.get_width(), tall), Vector2i.ZERO)
			beside.blit_rect(plain_img, Rect2i(0, ty, plain_img.get_width(), tall), Vector2i(shine_img.get_width(), 0))
			beside.save_png(ProjectSettings.globalize_path("%s/letters_shine_beside_1320x2868.png" % DIR))
			print("crop letters_shine_beside (left: the shine half way across; right: the same frame without it)")
	# where PLAY is in those crops, for build/room_tools/pressed_letters.py (the shine in numbers: shine.txt)
	var sf := FileAccess.open(DIR + "/letters_shine.json", FileAccess.WRITE)
	sf.store_string(JSON.stringify({"at": [pr.position.x, pr.position.y - ty, pr.size.x, pr.size.y], "mask": ProjectSettings.globalize_path(Room.ART + "ui_play_label_mask.png"),
		"px_per_pt": u, "inked_left": inked.position.x, "inked_wide": inked.size.x, "shots": shots, "band": Room.SHINE_BAND, "gain": Room.SHINE_LIGHT}, "  "))
	sf.close()
	room.set_process(true)
	TableScreen.still = false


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
	# the table's far edge, where the Master's robe meets its lip: a square at the screen's middle, and the whole width
	var ty: int = int(round(float(room.table.table_y) * px_pt))
	var top: int = clampi(ty - CROP_PX / 2, 0, img.get_height() - CROP_PX)
	img.get_region(Rect2i((img.get_width() - CROP_PX) / 2, top, CROP_PX, CROP_PX)).save_png(ProjectSettings.globalize_path("%s/crop%s_far_edge_1320x2868.png" % [DIR, tag]))
	img.get_region(Rect2i(0, top, img.get_width(), CROP_PX)).save_png(ProjectSettings.globalize_path("%s/crop%s_far_edge_wide_1320x2868.png" % [DIR, tag]))
	var tex: Texture2D = room.table_pic.texture
	print("crop far_edge: the table's far edge at y %d px; its picture (%d x %d) is drawn at %.3f times its file's pixels" % [ty, tex.get_width(), tex.get_height(), room.table_pic.size.x * px_pt / tex.get_width()])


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


## The mean color of the brightest tenth (by luma) of a rect (points) of the picture.
func _bright_rgb(img: Image, r: Rect2, u: float) -> Color:
	var px: Array = []
	for y in range(clampi(int(round(r.position.y * u)), 0, img.get_height()), clampi(int(round(r.end.y * u)), 0, img.get_height())):
		for x in range(clampi(int(round(r.position.x * u)), 0, img.get_width()), clampi(int(round(r.end.x * u)), 0, img.get_width())):
			var c: Color = img.get_pixel(x, y)
			px.append([0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b, c])
	px.sort_custom(func(a, b): return a[0] > b[0])
	var n: int = maxi(1, px.size() / 10)
	var sum := Vector3.ZERO
	for i in n:
		sum += Vector3(px[i][1].r, px[i][1].g, px[i][1].b)
	return Color(sum.x / n, sum.y / n, sum.z / n)


## A touch going down or coming up at a place in the phone's picture (its pixels), through the phone's viewport: the
## button under it gets it as on a phone. The ring shows while it is down.
func _touch(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	vp.push_input(e, true)
	_ring(at, down)


## The finger moves while it is down.
func _slide(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = at
	e.global_position = at
	vp.push_input(e, true)
	_ring(at, true)


func _ring(at: Vector2, on: bool) -> void:
	if finger == null or not is_instance_valid(finger):
		var layer := CanvasLayer.new()
		layer.layer = 120
		vp.add_child(layer)
		finger = Finger.new()
		finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(finger)
	finger.position = at
	finger.visible = on


## The app as it opens, at a device's pixels, with nothing awaited: the first frame drawn is the first frame of the launch.
func _launch(device: String, reduce: bool) -> void:
	if h != null:
		h.get_parent().queue_free()
		await process_frame
	TableScreen.still = false
	TableScreen.fake_reduce = reduce
	TableScreen.fake_device = device
	TableScreen.test_notes = true
	vp.size = PX[device]
	var frame := Control.new()
	frame.size = Vector2(PX[device])
	vp.add_child(frame)
	h = TableScreen.new()
	h.menu_first = true
	var made = h
	# as it becomes ready (before its first frame is drawn): a last match is kept, so LAST MATCH is on and all four things can be pressed
	h.ready.connect(func():
		made.last_log = made.log
		if bow_fps > 0.0:
			made.room.bow_fps = bow_fps
		made._refresh()
		if made.safe_bars != null:
			made.safe_bars.visible = bars, CONNECT_ONE_SHOT)
	frame.add_child(h)


## clip=motion / clip=reduce: see the top of the file. Each frame is 1/60 s of the game's clock (--fixed-fps 60).
func _clip(kind: String) -> void:
	var name: String = out_name if out_name != "" else kind
	var dir := "%s/clip_%s" % [DIR, name]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + "/" + f))
	var reduce := kind == "reduce"
	var now := [0]   # the frame being made
	var sounds: Array = ["frame\tseconds\tsound\thaptic ms\tdB"]
	await _launch("iphone15_max", reduce)
	h.fed.connect(func(sound: String, ms: int, db: float): sounds.append("%d\t%.3f\t%s\t%d\t%.1f" % [now[0], now[0] / 60.0, sound if sound != "" else "-", ms, db]))
	# the script: seconds -> what the finger does. Motion: the entrance (Room.ENTER_S) and 20 s of idle first; Reduce Motion: 3 s.
	var away := Vector2(60, 420)   # off every tap area
	var plan := []
	var t: float = 3.0 if reduce else Room.ENTER_S + 20.0 + 0.6
	if skip_at >= 0.0:
		# the skip clip: a whole tap on Play during the entrance only skips it; 3 s later a tap on Play throws
		plan.append([skip_at, "down", "play"])
		plan.append([skip_at + 0.15, "tap_up", "play"])
		t = skip_at + 3.0
	else:
		for key in ["play", "main_rules", "last_log", "settings"]:
			plan.append([t, "down", key])
			plan.append([t + 1.0, "slide", key])   # held for a second, then the finger slides off: nothing opens
			plan.append([t + 1.25, "up", key])
			t += 1.9
	plan.append([t, "down", "play"])
	plan.append([t + 0.15, "tap_up", "play"])
	var frames: int = int(round((t + 0.15 + (0.0 if reduce else Room.RELEASE_S + Room.PUSH_S) + 1.5) * 60.0))
	var notes: Array = []
	var hooked := false
	for i in frames:
		now[0] = i
		if not hooked and h.room != null:
			# the table screen is made ready with the first frame (not while this script starts up): hooked then. A skip stops
			# the entrance's sounds that are playing: the list says where, so the clip's track stops them there too
			hooked = true
			h.room.skipped.connect(func(): sounds.append("%d\t%.3f\tstop\t0\t0.0" % [now[0], now[0] / 60.0]))
			print("clip ", name, ": the Master bows at ", h.room.bow_fps, " frames a second")
		while not plan.is_empty() and plan[0][0] * 60.0 <= i:
			var s: Array = plan.pop_front()
			var at: Vector2 = h.btn[s[2]].get_global_rect().get_center() if h.btn.has(s[2]) and is_instance_valid(h.btn[s[2]]) else away
			match s[1]:
				"down": _touch(at, true)
				"slide": _slide(away)
				"up": _touch(away, false)
				"tap_up": _touch(at, false)
			notes.append("%d\t%.3f\t%s %s" % [i, i / 60.0, s[1], s[2]])
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%04d.jpg" % [dir, i + 1]), 0.9)
		if i == 0:
			print("clip ", kind, ", the first frame: room running ", h.room.running, ", hold ", h.room.hold, ", entering ", h.room.entering(), ", clock ", h.room.clock)
	var f := FileAccess.open("%s/clip_%s_sounds.txt" % [DIR, name], FileAccess.WRITE)
	f.store_string("\n".join(PackedStringArray(sounds)) + "\n\ntouches (frame, seconds, what):\n" + "\n".join(PackedStringArray(notes)) + "\n")
	f.close()
	print("clip ", name, ": ", frames, " frames, ", sounds.size() - 1, " sounds and haptics asked for, menu up: ", h.main_menu.visible)
	TableScreen.fake_reduce = false


## pressed=1: see the top of the file.
func _pressed() -> void:
	var things := [["play", "play"], ["main_rules", "how_to_play"], ["last_log", "last_match"], ["settings", "settings"]]
	var device := "iphone15_max"
	var out: PackedStringArray = []
	for still in [true, false]:
		await _launch(device, false)
		for i in 2:
			await process_frame
		if still:
			TableScreen.still = true   # as the stills are made: nothing moves (the room is held and drawn once)
			h.animate = false
			h._refresh()
		for i in 12:
			await process_frame
		var u: float = float(vp.size.x) / Room.W
		var tb: Dictionary = h.room.table
		var box: Rect2 = Room.slot_of(tb, "dice_five").rect.merge(Room.slot_of(tb, "dice_two").rect).merge(Room.slot_of(tb, "dice_skull").rect)
		var areas := {"play": box, "main_rules": Room.slot_of(tb, "ui_how_to_play").rect, "last_log": Room.slot_of(tb, "ui_last_match_log").rect, "settings": Room.slot_of(tb, "ui_settings").rect}
		await RenderingServer.frame_post_draw
		var rest_img: Image = vp.get_texture().get_image()
		if still:
			# at rest: the picture has stopped changing (#126: 12 frames could fall in the menu's fade, the letters too dim)
			var same := false
			for i in 60:
				for j in 5:
					await process_frame
				await RenderingServer.frame_post_draw
				var next: Image = vp.get_texture().get_image()
				same = next.get_data() == rest_img.get_data()
				rest_img = next
				if same:
					break
			if not same:
				push_error("pressed: the still menu never came to rest, so the numbers at rest are wrong")
		if still:
			rest_img.save_png(ProjectSettings.globalize_path("%s/pressed_none_%dx%d_still.png" % [DIR, vp.size.x, vp.size.y]))
			# where each painted piece is in the still frames, for build/room_tools/pressed_letters.py (pressed_letters.txt)
			var here := {}
			for nm in h.room.letters:
				var pr: Rect2 = h.room.letters[nm].pic.get_global_rect()
				here[nm] = {"at": [pr.position.x, pr.position.y, pr.size.x, pr.size.y], "mask": ProjectSettings.globalize_path(str(h.room.nodes[nm].get_meta("src")).trim_suffix(".png") + "_mask.png"), "gain": h.room.letters[nm].gain}
			var pf := FileAccess.open(DIR + "/pressed_places.json", FileAccess.WRITE)
			pf.store_string(JSON.stringify({"size": "%dx%d" % [vp.size.x, vp.size.y], "pieces": here}, "  "))
			pf.close()
			out.append("430 x 932 (%d x %d), the still frame (still on: the room is held; a press is the brighter look only). Mean and peak brightness of each thing's area, at rest and held down:" % [vp.size.x, vp.size.y])
		for th in things:
			var at: Vector2 = h.btn[th[0]].get_global_rect().get_center()
			_touch(at, true)
			finger.visible = false   # the still shows the look, not the finger
			for i in 6:
				await process_frame
			await RenderingServer.frame_post_draw
			var img: Image = vp.get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path("%s/pressed_%s_%dx%d%s.png" % [DIR, th[1], vp.size.x, vp.size.y, "_still" if still else ""]))
			print("shot pressed ", th[1], " still ", still, ", look ", h.room.press_look(Room.LINKS[things.find(th) - 1] if th[0] != "play" else "ui_play"))
			if still:
				var a := _measure(rest_img, areas[th[0]], u, Rect2())
				var b := _measure(img, areas[th[0]], u, Rect2())
				out.append("  %-12s %s  at rest: mean %.3f  peak %.3f   held: mean %.3f  peak %.3f" % [th[1], "(the dice's box)" if th[0] == "play" else "(its tap area)  ", a[0], a[1], b[0], b[1]])
				if th[0] == "play":
					# the dice's own color, rest against held (Ben, 2026-11-30: warm, their parchment color kept): the mean of
					# the box's brightest tenth (the parchment faces), as red, green, blue and as green and blue over red
					var c0 := _bright_rgb(rest_img, box, u)
					var c1 := _bright_rgb(img, box, u)
					out.append("  the dice's parchment (the brightest tenth of the box): at rest r %.3f g %.3f b %.3f (g/r %.3f, b/r %.3f)   held: r %.3f g %.3f b %.3f (g/r %.3f, b/r %.3f)" % [
						c0.r, c0.g, c0.b, c0.g / c0.r, c0.b / c0.r, c1.r, c1.g, c1.b, c1.g / c1.r, c1.b / c1.r])
			_slide(Vector2(60, 420))
			_touch(Vector2(60, 420), false)
			for i in 12:
				await process_frame
	var f := FileAccess.open(DIR + "/pressed_brightness.txt", FileAccess.WRITE)
	f.store_string("\n".join(out) + "\n")
	f.close()
	for l in out:
		print(l)
	TableScreen.still = false


## edge=1 -> build/room_shots/edge_check.txt and edge_<case>_1320x2868.png: do the table picture's own left and right ends
## ever come onto the screen? The room at 1320 x 2868 with the shake at its most to the right and to the left, at no
## push-in, half of it and all of it. For each case: where the picture's two ends are (points; the screen is 0 to 393),
## and the outermost screen columns over the table's rows compared with the columns just inside them (an end on screen
## would show the dark behind the room, or a see-through end of the lip, in the outermost column).
func _edge() -> void:
	await _menu("iphone_max", true)
	var room = h.room
	var u: float = float(vp.size.x) / Room.W
	var pic: Control = room.table_pic
	var tex: Texture2D = pic.texture
	var timg: Image = tex.get_image()
	# the file's own lip: how far in from each end its first rows are see-through (a rounded end), in file pixels
	var cap := [0, 0]
	for y in range(0, 40):
		for side in 2:
			var n := 0
			while n < 64 and timg.get_pixel(n if side == 0 else timg.get_width() - 1 - n, y).a < 0.5:
				n += 1
			if n < 64:
				cap[side] = maxi(cap[side], n)
	say("the table's picture %d x %d: its lip's see-through ends reach %d px in from the left and %d px in from the right (in its first 40 rows; 64 means a whole see-through row)" % [tex.get_width(), tex.get_height(), cap[0], cap[1]])
	var worst := ""
	var worst_in := -INF
	for pu in [0.0, 0.5, 1.0]:
		for dir in [1.0, -1.0]:
			# the shake at its most: trauma 1 and the clock where sin(47 t) is dir (the jolt's x is SHAKE * dir)
			# (four turns on, so the clock is past PUSH_S and a push-in can have started before it)
			room.clock = ((PI / 2.0 if dir > 0.0 else 3.0 * PI / 2.0) + 8.0 * PI) / 47.0
			room.trauma = 1.0
			# the push-in pu of the way: its eased value is u*u*(3-2u); half way is half
			room.push_at = room.clock - Room.PUSH_S * pu if pu > 0.0 else -1.0
			room._apply()
			room.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			for i in 4:
				await process_frame
			var x0: float = (pic.get_global_transform() * Vector2.ZERO).x / room.stage.scale.x
			var x1: float = (pic.get_global_transform() * Vector2(pic.size.x, 0.0)).x / room.stage.scale.x
			var img: Image = vp.get_texture().get_image()
			var y0: int = int(ceil((room.rigs.table_top.get_global_transform() * Vector2(0.0, float(room.table.table_y) + 14.0)).y / room.stage.scale.x * u))
			var diff := [0.0, 0.0]
			for y in range(y0, img.get_height()):
				for side in 2:
					var a: Color = img.get_pixel(0 if side == 0 else img.get_width() - 1, y)
					var b: Color = img.get_pixel(2 if side == 0 else img.get_width() - 3, y)
					diff[side] = maxf(diff[side], maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b))))
			var name := "edge_push%d_shake_%s" % [int(pu * 100), "right" if dir > 0.0 else "left"]
			var inside: float = maxf(x0, Room.W - x1)   # over 0: an end is on the screen by this many points
			say("%-28s jolt %s push %.3f: the picture runs from %.3f to %.3f pt (an end on screen by %.3f pt: %s); outermost column against two columns in, the largest difference in any channel: left %.3f, right %.3f" % [
				name, str(room.jolt), room.push, x0, x1, inside, "YES" if inside > 0.001 else "no", diff[0], diff[1]])
			if inside > worst_in:
				worst_in = inside
				worst = name
			img.save_png(ProjectSettings.globalize_path("%s/%s_1320x2868.png" % [DIR, name]))
	say("the worst frame: %s (an end nearest the screen: %.3f pt; 0 is exactly at the screen's edge, under 0 is off it)" % [worst, worst_in])
	room.trauma = 0.0
	room.push_at = -1.0
	room.clock = 0.0
	room._apply()
	var f := FileAccess.open(DIR + "/edge_check.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()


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
	var rig: Control = room.rigs.back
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

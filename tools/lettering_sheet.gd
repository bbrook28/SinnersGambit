## The home screen's lettering options sheet (Ben, 2026-11-30): three painted treatments of the title, PLAY and the three
## links, shown on the real menu as stills for Ben to pick from. A tool only: nothing here is part of the shipped menu.
## The painted pieces are not in the game's files: they are read from build/lettering/<treatment>/ (build/ is not in
## git), listed in build/lettering/pieces.json, which build/room_tools/lettering_bake.py writes. Needs a window.
## godot --path . --audio-driver Dummy --script res://tools/lettering_sheet.gd -- refs=1
##   -> build/lettering/refs/menu_3960x8604.png and rects.json: the engine's own Cinzel Bold rendering of the words (the
##   live menu at three times 1320 x 2868, the room hidden, a flat dark ground), and where each piece of lettering is.
##   lettering_bake.py cuts the reference pictures for the generator from it.
## godot --path . --audio-driver Dummy --script res://tools/lettering_sheet.gd -- sheet=A   (or B, C)
##   -> build/lettering/sheet/<A>_<size>[_last_match].png at the four sizes, with LAST MATCH off (no last match) and on;
##   <A>_crop_title_1320x2868.png and <A>_crop_lower[_last_match]_1320x2868.png, one screen pixel to one pixel;
##   <A>_<size>[_last_match]_bare.png, the same still without the painted pieces and the version (for the contrast
##   measure), and <A>_places.json: where each piece is drawn in each still.
## How a piece is placed: its letters (the box of its letter mask, from pieces.json) are scaled and moved onto the box
## of the live Cinzel Bold letters it replaces, so the painted words are the size and at the place of today's words;
## whatever else is in the piece (an outline, a scroll, a stone band) reaches past that box. The title is drawn in the
## room behind the Master; PLAY and the links are drawn in the room on the table, under the candle pools and the dice.
## A link that is off (LAST MATCH with no last match) is the same file dimmed (OFF_DIM), with no rule and ornament.
## The pieces are drawn at their file's own colors: no glint, no press look, no shine (those are not built).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Room = preload("res://ui/room.gd")
const DIR := "res://build/lettering"
const PX := {"iphone": Vector2i(1179, 2556), "iphone17": Vector2i(1206, 2622), "iphone15_max": Vector2i(1290, 2796), "iphone_max": Vector2i(1320, 2868)}
const STILLS := ["iphone", "iphone17", "iphone15_max", "iphone_max"]
const GROUND := Color("14100c")   # the flat ground of the reference pictures
const OFF_DIM := 0.45             # a link that is off: this much of its file's light
const LINK_KEYS := {"main_rules": "how_to_play", "last_log": "last_match", "notes": "test_notes"}

var vp: SubViewport
var h


func _initialize() -> void:
	var sheet := ""
	var refs := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("sheet="):
			sheet = a.substr(6)
		if a == "refs=1":
			refs = true
	root.size = Vector2i(393, 852)
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_SCALE
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	if refs:
		await _refs()
	elif sheet != "":
		await _sheet(sheet)
	quit(0)


## The menu at a size in pixels, laid out as a device, nothing moving. last: a last match is kept (LAST MATCH is on).
func _menu(device: String, px: Vector2i, last: bool) -> void:
	if h != null:
		h.get_parent().queue_free()
		await process_frame
	TableScreen.still = true
	TableScreen.fake_device = device
	TableScreen.test_notes = true
	vp.size = px
	var frame := Control.new()
	frame.size = Vector2(px)
	vp.add_child(frame)
	h = TableScreen.new()
	h.menu_first = true
	frame.add_child(h)
	for i in 8:
		await process_frame
	h.last_log = h.log if last else null
	h._refresh()
	for i in 6:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false


## The live lettering's Labels by piece name.
func _labels() -> Dictionary:
	var out := {"title": [h.menu_title, h.menu_title2], "play": [h.menu_play]}
	for key in h.menu_links:
		out[LINK_KEYS[key]] = [h.menu_links[key].word]
	return out


## The box of a Label's drawn letters in the picture (pixels): where it differs from the same picture without it.
func _ink_box(with: Image, bare: Image, r: Rect2) -> Rect2i:
	var x0 := 1 << 30
	var y0 := 1 << 30
	var x1 := -1
	var y1 := -1
	for y in range(maxi(0, int(r.position.y) - 4), mini(with.get_height(), int(ceil(r.end.y)) + 4)):
		for x in range(maxi(0, int(r.position.x) - 4), mini(with.get_width(), int(ceil(r.end.x)) + 4)):
			var a: Color = with.get_pixel(x, y)
			var b: Color = bare.get_pixel(x, y)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.25:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1) if x1 >= 0 else Rect2i()


## Shows or hides the live lettering that the painted pieces replace (the title, PLAY, the links' words), and the version.
func _live(on: bool, version_on: bool) -> void:
	var labels := _labels()
	for name in labels:
		for l in labels[name]:
			l.visible = on
	h.menu_version.visible = version_on


func _grab() -> Image:
	for i in 4:
		await process_frame
	return vp.get_texture().get_image()


func _write(path: String, data) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, "  "))
	f.close()


func _box_json(r: Rect2i) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]


## refs=1: see the top of the file.
func _refs() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/refs"))
	var px: Vector2i = PX["iphone_max"] * 3
	await _menu("iphone_max", px, true)
	h.room.visible = false
	var ground := ColorRect.new()
	ground.color = GROUND
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.main_menu.add_child(ground)
	h.main_menu.move_child(ground, 0)
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	ground.offset_left = -400
	ground.offset_top = -800
	ground.offset_right = 400
	ground.offset_bottom = 800
	for key in h.menu_links:
		if h.menu_links[key].rule != null:
			h.menu_links[key].rule.visible = false   # the rule and ornament are not part of a painted piece
	_live(true, false)
	var with: Image = await _grab()
	_live(false, false)
	var bare: Image = await _grab()
	_live(true, false)
	var rects := {}
	var labels := _labels()
	for name in labels:
		var box := Rect2i()
		for l in labels[name]:
			var b := _ink_box(with, bare, l.get_global_rect())
			box = b if box.size == Vector2i.ZERO else box.merge(b)
		rects[name] = _box_json(box)
		print("ref ", name, " letters at ", box)
	with.save_png(ProjectSettings.globalize_path("%s/refs/menu_%dx%d.png" % [DIR, px.x, px.y]))
	_write("%s/refs/rects.json" % DIR, rects)


## sheet=<treatment>: see the top of the file.
func _sheet(tr: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/sheet"))
	var pieces: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/pieces.json"))[tr]
	var places := {}
	for device in STILLS:
		for last in [false, true]:
			await _menu(device, PX[device], last)
			var tag := "%s_%dx%d%s" % [tr, PX[device].x, PX[device].y, "_last_match" if last else ""]
			# where today's letters are: the live lettering against the same picture without it
			_live(true, true)
			var with: Image = await _grab()
			_live(false, true)
			var none: Image = await _grab()
			var labels := _labels()
			var u: float = float(vp.size.x) / Room.W
			var room = h.room
			var made: Array = []
			var here := {}
			for name in pieces:
				var p: Dictionary = pieces[name]
				var live := Rect2i()
				for l in labels[name]:
					var b := _ink_box(with, none, l.get_global_rect())
					live = b if live.size == Vector2i.ZERO else live.merge(b)
				var img := Image.load_from_file(ProjectSettings.globalize_path("%s/%s" % [DIR, p.file]))
				var tex := ImageTexture.create_from_image(img)
				var m: Array = p.letters   # the letters' box in the file: x, y, w, h
				# the letters' box onto the live letters' box: one scale (by width), the centers together
				var s: float = float(live.size.x) / float(m[2])
				var c_live: Vector2 = Vector2(live.position) + Vector2(live.size) / 2.0
				var c_file: Vector2 = Vector2(m[0] + m[2] / 2.0, m[1] + m[3] / 2.0)
				var at_px := Rect2(c_live - c_file * s, Vector2(img.get_width(), img.get_height()) * s)
				var off: bool = name == "last_match" and not last
				var pic := TextureRect.new()
				pic.name = "sheet_" + name
				pic.texture = tex
				pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				pic.stretch_mode = TextureRect.STRETCH_SCALE
				pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if off:
					pic.modulate = Color(OFF_DIM, OFF_DIM, OFF_DIM, 1.0)
				# into the room, in points: the title behind the Master, the rest on the table under its pools
				room.stage.add_child(pic)
				room.stage.move_child(pic, room.rigs.master.get_index() if name == "title" else room.rigs.table_light.get_index())
				pic.position = at_px.position / u
				pic.size = at_px.size / u
				made.append(pic)
				here[name] = {"at": [at_px.position.x, at_px.position.y, at_px.size.x, at_px.size.y], "scale": s, "off": off,
					"live_letters": _box_json(live), "file": p.file}
			room.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			var shot: Image = await _grab()
			shot.save_png(ProjectSettings.globalize_path("%s/sheet/%s.png" % [DIR, tag]))
			print("sheet ", tag)
			if device == "iphone_max":
				var tb: Dictionary = room.table
				var ty: int = int(round(float(tb.table_y) * u))
				shot.get_region(Rect2i(0, int(round((h.global_position.y / u + 0.0) * u)), vp.size.x, 760)).save_png(ProjectSettings.globalize_path("%s/sheet/%s_crop_title_1320x2868.png" % [DIR, tr]))
				shot.get_region(Rect2i(0, ty - 40, vp.size.x, vp.size.y - ty + 40)).save_png(ProjectSettings.globalize_path("%s/sheet/%s_crop_lower%s_1320x2868.png" % [DIR, tr, "_last_match" if last else ""]))
			# the same still without the pieces and the version: what is under them
			for pic in made:
				pic.visible = false
			h.menu_version.visible = false
			room.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			var bare: Image = await _grab()
			bare.save_png(ProjectSettings.globalize_path("%s/sheet/%s_bare.png" % [DIR, tag]))
			var vr: Rect2 = h.menu_version.get_global_rect()
			here["version"] = {"at": [vr.position.x, vr.position.y, vr.size.x, vr.size.y], "ink": h.VERSION_INK.to_html(false)}
			here["px_per_pt"] = u
			places[tag] = here
			for pic in made:
				pic.queue_free()
	_write("%s/sheet/%s_places.json" % [DIR, tr], places)

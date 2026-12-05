## Stage 6 (B, build/main_screen/MAIN_SCREEN_STAGES.md): bakes the home room into the still picture behind the turn
## screen's board, one picture per phone shape (BOARD_SHAPES), at that phone's own pixels (3 a point), so it is drawn
## 1 to 1 there and never soft. The room is ui/room.gd as the Sin pick shows it (no lettering, no dice, no rules),
## held (its clock at zero: the settled frame after the entrance, the Master on bow frame 0, the candle flames upright,
## no dust), then darkened to BOARD_BG_LIGHT of its light (mockup 3 of Stage 5: 42%). The same pixels as mockup 3's
## background, baked instead of a second live room.
## Needs a window (not --headless):
## godot --path . --audio-driver Dummy --script res://tools/board_bg_bake.gd
##   -> assets/art/room/board_bg/<shape>.png and bake.json (what each was baked from: the room's art files' sha12, the
##      shape's points and insets, the light). A new room picture (anything under assets/art/room/, the Master's, the
##      Sins' glass) means running this again.
## The run fails (exit 1) on a picture of the wrong size or one that came out black.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Room = preload("res://ui/room.gd")
const PX_PT := 3   # pixels a point of the phones

var failed := false


func _initialize() -> void:
	TableScreen.still = true
	var out_dir: String = TableScreen.BOARD_BG_DIR
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var record := {"tool": "tools/board_bg_bake.gd", "light": TableScreen.BOARD_BG_LIGHT,
		"room_state": "held (clock 0, settled after the entrance), active, lettering and dice hidden, notes off, glow off",
		"sources": _sources(), "shapes": {}}
	for shape in TableScreen.BOARD_SHAPES:
		var d: Dictionary = TableScreen.DEVICES[shape]
		var px := Vector2i(int(d.w) * PX_PT, int(d.h) * PX_PT)
		var vp := SubViewport.new()
		vp.size = px
		vp.transparent_bg = false
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var holder := Control.new()
		holder.size = Vector2(px)
		vp.add_child(holder)
		var room = Room.new()
		room.active = false
		room.hold = true
		room.position = Vector2.ZERO
		room.size = Vector2(px)
		holder.add_child(room)
		room.applied.connect(_bare.bind(room))
		room.set_safe(float(d.t) * PX_PT, float(d.b) * PX_PT)
		room.set_notes(false)
		room.set_hold(true)
		room.set_active(true)
		_bare(room)
		for i in 12:
			await process_frame
		var img: Image = vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		if img.get_size() != px:
			printerr("FAILED: ", shape, " came out ", img.get_size(), ", not ", px)
			failed = true
			break
		_darken(img, TableScreen.BOARD_BG_LIGHT)
		var mean := _mean(img)
		if mean < 0.005:
			printerr("FAILED: ", shape, " is black (mean ", mean, ")")
			failed = true
			break
		var path: String = out_dir + shape + ".png"
		img.save_png(ProjectSettings.globalize_path(path))
		record.shapes[shape] = {"file": path, "pixels": [px.x, px.y], "points": [d.w, d.h], "insets_tb": [d.t, d.b], "mean": snappedf(mean, 0.0001)}
		print("baked ", shape, " ", px, " mean ", snappedf(mean, 0.0001))
		vp.queue_free()
		await process_frame
	if not failed:
		var f := FileAccess.open(ProjectSettings.globalize_path(out_dir + "bake.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(record, "\t"))
		f.close()
	quit(1 if failed else 0)


## As the Sin pick's room: no lettering, no dice, no rules under the links.
func _bare(room) -> void:
	for nm in room.nodes:
		if nm.begins_with("ui_") or nm.begins_with("dice_"):
			room.nodes[nm].visible = false
	for nm in room.letters:
		if room.letters[nm].rule != null:
			room.letters[nm].rule.visible = false


## Each pixel at this share of its light (mockup 3: black at 1 - light over the room, in sRGB, as a ColorRect draws it).
func _darken(img: Image, light: float) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r * light, c.g * light, c.b * light))


func _mean(img: Image) -> float:
	var small := img.duplicate()
	small.resize(64, 128, Image.INTERPOLATE_BILINEAR)
	var t := 0.0
	for y in 128:
		for x in 64:
			var c: Color = small.get_pixel(x, y)
			t += (c.r + c.g + c.b) / 3.0
	return t / (64.0 * 128.0)


## The sha12 of every picture the room draws from, so a later change is seen.
func _sources() -> Dictionary:
	var out := {}
	var files := []
	for dir in ["res://assets/art/room/", "res://assets/art/master/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".png"):
				files.append(dir + f)
	for sin in Room.SINS:
		files.append(Room.SIN_ART % sin)
	for p in files:
		if FileAccess.file_exists(p):
			out[p] = FileAccess.get_sha256(p).left(12)
	return out

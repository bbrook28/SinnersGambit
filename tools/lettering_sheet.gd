## The home screen's lettering: the reference pictures a painted piece is made from (requirement 41, Ben, 2026-11-30:
## "each piece is painted over the engine's Cinzel Bold rendering of the words. Only the material changes."). A tool
## only: nothing here is part of the shipped menu. Needs a window.
## godot --path . --audio-driver Dummy --script res://tools/lettering_sheet.gd -- refs=1
##   -> build/lettering/refs/menu_3960x8604.png and rects.json: the words in Cinzel Bold where the lettering sits (the
##   menu at three times 1320 x 2868, the room hidden, a flat dark ground), and the box of each piece's letters.
##   build/room_tools/lettering_bake.py cuts the reference pictures for the generator from it, and
##   build/room_tools/lettering_slots.py lays a painted piece on its slot's canvas from the same boxes (its letters as
##   wide as these, the same center).
## The shipped menu no longer has these words as text (the pieces are pictures in the room's slots, ui/room.gd), so the
## words are set here, by the rules the live lettering had: the title's two lines in capitals, the first line's
## capitals from the ui_title rect's top, the second's Room.TITLE_GAP under the first's foot; "PLAY" centered in
## ui_play_label; each link's word centered on its anchor, in Room.LINK_WORD's rows of its tap area.
## The options sheet this tool also made (sheet=A|B|C, three treatments on the real menu for Ben to pick from) is in git
## at 3e372e2; Ben picked A, and its stills are kept under build/lettering/sheet/.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Room = preload("res://ui/room.gd")
const DIR := "res://build/lettering"
const PX := Vector2i(1320, 2868)
const GROUND := Color("14100c")   # the flat ground of the reference pictures
const INK := Color("efe6d2")
const TITLE := ["SINNERS'", "GAMBIT"]
const CAP_EM := 0.70              # the height of Cinzel's capitals, in ems (measured from assets/fonts/Cinzel.ttf)
const LINK_WORDS := {"how_to_play": "HOW TO PLAY", "last_match": "LAST MATCH", "settings": "SETTINGS"}   # Stage 12i: SETTINGS in TEST NOTES' place

var vp: SubViewport
var h


func _initialize() -> void:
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
	if OS.get_cmdline_user_args().has("refs=1"):
		await _refs()
	else:
		print("nothing asked for: see the top of tools/lettering_sheet.gd")
	quit(0)


## The box of the letters in the picture (pixels): where it differs from the same picture without them.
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


func _grab() -> Image:
	for i in 4:
		await process_frame
	return vp.get_texture().get_image()


## refs=1: see the top of the file.
func _refs() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/refs"))
	var px: Vector2i = PX * 3
	TableScreen.still = true
	TableScreen.fake_device = "iphone_max"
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
	if h.safe_bars != null:
		h.safe_bars.visible = false
	h.room.visible = false
	h.menu_version.visible = false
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
	# the words, in the room's points, on the menu's own layer (as _fill_main lays its tap areas)
	var was_k: float = h.pt_k
	var was_on: bool = h.pt_on
	h.pt_on = true
	var full: Vector2 = h.size + Vector2(h.safe_l + h.safe_r, h.safe_t + h.safe_b)
	var tbl: Dictionary = Room.layout_for(full, h.safe_t, h.safe_b, full.x / h.screen_points(full).x)
	h.pt_k = tbl.k
	var k: float = h.pt_k
	var o: Vector2 = Vector2(h.safe_l, h.safe_t) / k + Vector2(tbl.left, 0.0)
	var at := func(name: String) -> Rect2:
		var r: Rect2 = Room.slot_of(tbl, name).rect
		return Rect2(r.position - o, r.size)
	var words := {}   # a piece's name -> its Labels
	var tr: Rect2 = at.call("ui_title")
	var cap_y: float = tr.position.y
	words["title"] = []
	for i in TITLE.size():
		var l: Label = h._cinzel_label(TITLE[i], Room.TITLE_PT[i], INK, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		var fs: int = h.fpx(Room.TITLE_PT[i])
		var f: Font = h._tight(h.cinzel_bold, fs, 0.2, 0.25)
		# a Label draws its first line's baseline one ascent under its top: the label is set so the capitals start at cap_y
		var lead: float = f.get_ascent(fs) / k - CAP_EM * fs / k
		h._put(h.menu_col, l, Rect2(tr.position.x, cap_y - lead, tr.size.x, f.get_height(fs) / k))
		cap_y += CAP_EM * fs / k + Room.TITLE_GAP
		words["title"].append(l)
	var play: Label = h._cinzel_label("PLAY", Room.PLAY_PT, INK, true)
	play.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	play.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h._put(h.menu_col, play, at.call("ui_play_label"))
	words["play"] = [play]
	var n := 0
	for key in LINK_WORDS:
		var r: Rect2 = at.call(Room.LINKS[n])
		var ax: float = tbl.anchors["link %d" % n].x - o.x
		var word: Label = h._cinzel_label(LINK_WORDS[key], Room.LINK_PT, INK, true)
		word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var ww: float = h._cinzel_w(LINK_WORDS[key], Room.LINK_PT) / k + 8.0
		h._put(h.menu_col, word, Rect2(ax - ww / 2.0, r.position.y + Room.LINK_WORD.position.y, ww, Room.LINK_WORD.size.y))
		words[key] = [word]
		n += 1
	h.pt_k = was_k
	h.pt_on = was_on
	for name in words:
		for l in words[name]:
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var with: Image = await _grab()
	for name in words:
		for l in words[name]:
			l.visible = false
	var bare: Image = await _grab()
	var rects := {}
	for name in words:
		var box := Rect2i()
		for l in words[name]:
			var b := _ink_box(with, bare, l.get_global_rect())
			box = b if box.size == Vector2i.ZERO else box.merge(b)
		rects[name] = [box.position.x, box.position.y, box.size.x, box.size.y]
		print("ref ", name, " letters at ", box)
	with.save_png(ProjectSettings.globalize_path("%s/refs/menu_%dx%d.png" % [DIR, px.x, px.y]))
	var f := FileAccess.open("%s/refs/rects.json" % DIR, FileAccess.WRITE)
	f.store_string(JSON.stringify(rects, "  "))
	f.close()

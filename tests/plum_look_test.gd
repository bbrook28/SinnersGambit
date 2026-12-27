## The plum look on every screen (Ben, 2026-12-26: "Black stone for normal, plum for final round"; the start card: "plum
## board with roses, gold frame, red curtains, black stone in place of the wood, and the rounded letters made into a
## proper font"). The pictures come from tools/plum_look.py and tools/kit_pieces.py, the letters from tools/rounded_font.py.
## godot --headless --path . --script res://tests/plum_look_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const LOOK := "res://assets/art/look/"
const LETTERS := "res://assets/fonts/Cinzel-Rounded.ttf"


func _initialize() -> void:
	await run("plum_look_test", [test_imports, test_stone, test_repeats, test_board, test_curtains, test_pages, test_letters])
	TableScreen.fake_device = ""


func _img(path: String) -> Image:
	if not ResourceLoader.exists(path):
		return null
	var img: Image = (load(path) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	return img


## The mean color of a picture round a spot (shares of its size), 21 pixels square.
func _at(img: Image, at: Vector2) -> Color:
	var c := Color(0, 0, 0, 0)
	var o := Vector2i(at * Vector2(img.get_size()))
	for y in range(-10, 11):
		for x in range(-10, 11):
			c += img.get_pixel(clampi(o.x + x, 0, img.get_width() - 1), clampi(o.y + y, 0, img.get_height() - 1)) / 441.0
	return c


## Godot draws its own imported copy of a picture or a font (.godot/imported), and a run from the command line does not
## make a new one when the file changes. On 2026-12-26 every test and picture ran on a card panel older than its file.
## Each copy keeps the md5 of the file it was made from: it is still the file's.
func test_imports() -> void:
	var old := []
	var n := 0
	for path in _imports("res://assets/"):
		var cfg := ConfigFile.new()
		if cfg.load(path) != OK:
			old.append(path + " (unreadable)")
			continue
		var made := PackedStringArray(cfg.get_value("deps", "dest_files", []))
		if made.is_empty():
			continue
		n += 1
		var file: String = path.trim_suffix(".import")
		var note: String = made[0].left(made[0].rfind("-") + 33) + ".md5"   # <name>-<md5 of its path>.md5, beside the copy
		if not FileAccess.get_file_as_string(note).contains('source_md5="%s"' % FileAccess.get_md5(file)):
			old.append(file)
	check("%d imported pictures and fonts are their files' own; run godot --headless --path . --import for %s" % [n, str(old)], n > 100 and old.is_empty())


func _imports(dir: String) -> Array:
	var out := []
	if FileAccess.file_exists(dir + ".gdignore"):
		return out
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".import"):
			out.append(dir + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_imports(dir + d + "/"))
	return out


## Black stone where the wood was; the danger pieces keep a red fill.
func test_stone() -> void:
	for name in ["frame_gold", "pill_gold", "pill_pewter", "inset_wood", "panel_pewter"]:
		var c := _at(Kit.tex(name).get_image(), Vector2(0.5, 0.5))
		check("%s is black stone in the middle (%s)" % [name, c.to_html(false)], c.a > 0.99 and c.get_luminance() < 0.13 and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) < 0.06)
	for name in ["pill_danger", "inset_danger"]:
		var c := _at(Kit.tex(name).get_image(), Vector2(0.5, 0.5))
		check("%s is red in the middle (%s)" % [name, c.to_html(false)], c.r > 0.3 and c.r > 4.0 * c.g)


## The game repeats the card panel's sides and middle along their length (ui/kit.gd, _nine), so any change of shade along
## them comes back at every repeat: on 2026-12-26 the corner ornaments' shadow reached into the sides and showed as dark
## ticks down tall cards. Beside the rim, the stone is one shade along each repeated side, and the middle is one shade.
func test_repeats() -> void:
	var img := _img(Kit.DIR + "panel_pewter.png")
	var w := img.get_width()
	var h2 := img.get_height()
	var m := int(Kit.PANEL_MARGIN)
	const RIM := 42   # past the metal and its dark line (tools/kit_pieces.py: the fill starts 38 pixels in)
	var worst := {"left": 0.0, "right": 0.0, "top": 0.0, "bottom": 0.0, "middle": 0.0}
	for d in range(RIM, m):
		for side in ["left", "right", "top", "bottom"]:
			var lo := 999.0
			var hi := 0.0
			for q in range(m, (h2 if side in ["left", "right"] else w) - m):
				var at: Vector2i = {"left": Vector2i(d, q), "right": Vector2i(w - 1 - d, q), "top": Vector2i(q, d), "bottom": Vector2i(q, h2 - 1 - d)}[side]
				var l := img.get_pixelv(at).get_luminance() * 255.0
				lo = minf(lo, l)
				hi = maxf(hi, l)
			worst[side] = maxf(worst[side], hi - lo)
	var a := 999.0
	var b := 0.0
	for y in range(m, h2 - m, 3):
		for x in range(m, w - m, 3):
			var l := img.get_pixel(x, y).get_luminance() * 255.0
			a = minf(a, l)
			b = maxf(b, l)
	worst["middle"] = b - a
	for k in worst:
		check("the card panel's repeated %s keeps one shade (it changes by %.1f of 255, at most 1.5)" % [k, worst[k]], worst[k] <= 1.5)


## The board: plum, in a gold frame, a pair of roses in each lower corner that keeps its shape and stays clear of the
## board's middle and its upper half, on every size.
func test_board() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		var art: Control = h.table_node.get_node_or_null("surface_art")
		var frame: Control = h.table_node.get_node_or_null("felt_frame")
		var m: ShaderMaterial = art.material if art != null else null
		var fill = m.get_shader_parameter("felt_col") if m != null else null
		var rose = m.get_shader_parameter("rose_pt") if m != null else null
		var tex = m.get_shader_parameter("rose_left") if m != null else null
		if rose == null or tex == null or m.get_shader_parameter("rose_right") == null:
			check("%s: the board has its roses" % dev, false)
			continue
		var board: Vector2 = art.size / h.pt_k
		check("%s: the board is plum (%s) in a gold frame (%s)" % [dev, fill.to_html(false), str(frame.self_modulate)],
			fill.r > fill.b and fill.b > fill.g and fill.get_luminance() < 0.2 and frame.self_modulate.r > 2.0 * frame.self_modulate.b)
		check("%s: each pair of roses is %.0f x %.0f of the %.0f x %.0f board, its shape kept" % [dev, rose.x, rose.y, board.x, board.y],
			absf(rose.x / rose.y - float(tex.get_width()) / tex.get_height()) < 0.02 and rose.x >= 40.0 and rose.x <= board.x * 0.26 and rose.y <= board.y * 0.5)


## The curtains: a strip at each side of the whole screen, as wide in points on every size, its folds never squeezed.
func test_curtains() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		var bg: Control = h.page.get_child(0)
		var m: ShaderMaterial = bg.material
		var w = m.get_shader_parameter("curtain_px")
		if w == null or m.get_shader_parameter("curtain_left") == null or m.get_shader_parameter("curtain_right") == null:
			check("%s: the curtains hang" % dev, false)
			continue
		check("%s: each curtain is %.1f points wide (15 to 16)" % [dev, w.x / h.pt_k], w.x / h.pt_k > 15.0 and w.x / h.pt_k < 16.0)
		check("%s: a curtain reaches the foot (%.0f of %.0f)" % [dev, w.y, bg.size.y], w.y >= bg.size.y - 0.5)


## The pages that had the candlelight have the same plum wall and curtains.
func test_pages() -> void:
	await screen(null, 1, true)   # opens on setup
	var wall: Color = h.WALL_EDGE
	check("the wall is plum (%s)" % wall.to_html(false), wall.r > wall.b and wall.b > wall.g and wall.get_luminance() < 0.12)
	var n := 0
	for c in h.find_children("background", "ColorRect", true, false):
		if c.is_visible_in_tree() and c.material is ShaderMaterial:
			n += 1
			check("a page's background (%s) is the plum wall with curtains" % str(c.get_parent().name),
				c.material.get_shader_parameter("page") == wall and c.material.get_shader_parameter("curtain_left") != null)
	check("setup has its background (%d seen)" % n, n >= 1)


## The rounded letters: every title and number is set in them, and they have every sign the old letters had, so no typed
## name falls back to another face. The "1" is not the "I" (Ben's card "Flagged '1' in Cinzel (Recommended)").
func test_letters() -> void:
	await screen(null, 1, true)
	if not ResourceLoader.exists(LETTERS):
		check("the rounded letters are in the game", false)
		return
	var f: FontFile = load(LETTERS)
	for pair in [["titles", h.cinzel], ["names and numbers", h.cinzel_bold], ["the pops", h.pop_font]]:
		check("%s are in the rounded letters" % pair[0], pair[1].base_font == f)
	var lost := ""
	var old: FontFile = load("res://assets/fonts/Cinzel.ttf")
	for ch in old.get_supported_chars():
		if not f.has_char(ch.unicode_at(0)):
			lost += ch
	check("no sign of the old letters is missing (%s)" % lost, lost == "")
	var own := 0
	for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789&+":
		if absf(f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 1000).x - old.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 1000).x) > 1.0:
			own += 1
	check("the letters and digits are the painted ones, not Cinzel's (%d of 38 differ in width)" % own, own >= 34)
	var ts := TextServerManager.get_primary_interface()
	var lean := {}
	for ch in ["1", "I"]:   # how much further the glyph's head reaches left of its middle than right
		var rid: RID = f.get_rids()[0]
		var pts: PackedVector3Array = ts.font_get_glyph_contours(rid, 1000, ts.font_get_glyph_index(rid, 1000, ch.unicode_at(0), 0)).get("points", PackedVector3Array())
		var foot := Vector2(INF, -INF)
		var head := Vector2(INF, -INF)
		for p in pts:
			var up: float = absf(p.y)
			if up < 100.0:
				foot = Vector2(minf(foot.x, p.x), maxf(foot.y, p.x))
			elif up > 520.0:
				head = Vector2(minf(head.x, p.x), maxf(head.y, p.x))
		lean[ch] = foot.y - head.y
	check("the 1 has a flag and no right-hand serif at its head, the I has both (the foot reaches %.0f and %.0f further right than the head)" % [lean["1"], lean["I"]], lean["1"] > 40.0 and absf(lean["I"]) < 25.0)

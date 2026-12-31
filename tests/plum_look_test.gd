## The plum look on every screen (Ben, 2026-12-26: "Black stone for normal, plum for final round"; the start card: "plum
## board with roses, gold frame, red curtains, black stone in place of the wood, and the rounded letters made into a
## proper font"). The pictures come from tools/plum_look.py and tools/kit_pieces.py, the letters from tools/rounded_font.py.
## godot --headless --path . --script res://tests/plum_look_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const LOOK := "res://assets/art/look/"
const Room = preload("res://ui/room.gd")
const LETTERS := "res://assets/fonts/Cinzel-Rounded.ttf"


var DEVS: Array = TableScreen.DEVICES.keys()
## A Sin's window stands clear of the strips at the top and the foot by this many points at least (0.9 on the folded Duo held
## sideways, where 0.44.0 has it), and its glow, drawn thinner where the top strip is near, never reaches one.
const PORTRAIT_CLEAR := 0.5


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("devs="):
			DEVS = Array(a.substr(5).split(","))
	await run("plum_look_test", [test_imports, test_stone, test_repeats, test_board, test_curtains, test_ends_clear, test_pages, test_sin_pick, test_home, test_letters])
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


## The curtains: a strip along all four edges of the whole screen (#163; Ben: "the top and bottom of the match screen should
## have the same border as the sides", his card "Same strip (Recommended)"), as wide in points on every size, its folds never
## squeezed, and nothing of the match page on the strips at its top and foot.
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
		var ends = m.get_shader_parameter("end_px")
		check("%s: the same strip at the top and the foot, from side to side (%s of %.0f)" % [dev, str(ends), bg.size.x],
			ends is Vector2 and is_equal_approx(ends.x, w.x) and ends.y >= bg.size.x - 0.5)
		var scr: Rect2 = bg.get_global_rect()
		for look in ["the round", "Danse Macabre"]:
			if look == "Danse Macabre":
				h.s.seats[1].points = 1040
				h.s.danse = true
				h.s.danse_turns = [1, 1, 1, 1]
				h._refresh()
				bg = h.page.get_child(0)
				scr = bg.get_global_rect()
			var on := []
			for n in [h.round_plaque, h.final_box, h.help_btn, h.table_node, h.title] + _all_buttons(h.buttons):
				if n != null and is_instance_valid(n) and n.is_visible_in_tree():
					var r: Rect2 = n.get_global_rect()
					if r.position.y < scr.position.y + w.x - 0.5 * h.pt_k or r.end.y > scr.end.y - w.x + 0.5 * h.pt_k:   # the red bar on the open Duo upright stands 0.3 into it
						on.append("%s %.1f %.1f" % [n.name, (r.position.y - scr.position.y) / h.pt_k, (scr.end.y - r.end.y) / h.pt_k])
			var windows: Array = h.page.find_children("*", "Control", true, false).filter(func(n): return n is TableScreen._Arch and n.is_visible_in_tree())
			for n in windows:
				if _window_on(n, scr, w.x):
					var r: Rect2 = _lit_rect(n)
					on.append("a Sin's window %.1f %.1f" % [(r.position.y - scr.position.y) / h.pt_k, (scr.end.y - r.end.y) / h.pt_k])
			check("%s, %s: the four Sins' windows are on the page (%d)" % [dev, look, windows.size()], windows.size() >= 4)
			check("%s, %s: nothing on the strips at the top and the foot (%s)" % [dev, look, ", ".join(on)], on.is_empty())


func _all_buttons(n: Node) -> Array:
	return n.find_children("*", "BaseButton", true, false)


## Where a Sin's window draws: its rect, and the glow round it when it is lit (not the "tap this next" cue, which moves).
func _lit_rect(n: Control) -> Rect2:
	return n.get_global_rect().grow(n.glow_out() if n.glow and n.width > 0.0 else 0.0)


## Is a Sin's window, or its glow, on the strips w pixels deep at the top and the foot of the screen?
func _window_on(n: Control, scr: Rect2, w: float, clear := PORTRAIT_CLEAR) -> bool:
	var r: Rect2 = n.get_global_rect()
	var lit: Rect2 = _lit_rect(n)
	var room: float = clear * h.pt_k
	return minf(r.position.y - room, lit.position.y + 0.01) < scr.position.y + w or maxf(r.end.y + room, lit.end.y - 0.01) > scr.end.y - w


## Every other page with the curtains (#163, Ben's card "Yes, all of them (Recommended)"): none of its words, buttons or
## panels on the strips at the top and the foot of the screen, nor a Sin's window or its glow.
func test_ends_clear() -> void:
	for dev in DEVS:
		TableScreen.fake_device = dev
		var bad := []
		await screen([], 1, true, [], tall_of(dev))
		await frames(2)
		bad += _on_ends("setup")
		tap("setup_rules")
		await frames(2)
		bad += _on_ends("How to play")
		tap("rules_done")
		tap("pick")
		await frames(2)
		bad += _on_ends("the Sin pick")
		tap("pick_rules")
		await frames(2)
		bad += _on_ends("a Sin's rules")
		await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
		await frames(2)
		bad += _on_ends("the pass page")
		tap("ready")
		h._on_window(1)
		await frames(2)
		bad += _on_ends("a Sin's card")
		h._refresh()
		await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
		tap("ready")
		h._on_log()
		await frames(2)
		bad += _on_ends("the match log")
		h._on_close_log()
		h._on_notes()
		await frames(2)
		bad += _on_ends("the Test notes")
		h._on_notes_close()
		for i in 4:
			h.s.seats[i].points = [1040, 820, 610, 640][i]
		h.s.winner = 0
		h.s.phase = Rules.OVER
		h._refresh()
		await frames(2)
		bad += _on_ends("the win page")
		if h.win_window == null or not h.win_window.is_visible_in_tree():
			bad.append("the win page: no winner's window to measure")
		h.s.seats[1].points = 1040
		h.s.winner = -1
		h.s.draw = [0, 1]
		h._refresh()
		await frames(2)
		bad += _on_ends("a draw")
		check("%s: nothing on the strips at the top and the foot of any page (%s)" % [dev, "; ".join(bad)], bad.is_empty())
	TableScreen.fake_device = ""


func _on_ends(page: String) -> Array:
	var walls: Array = h.find_children("background", "ColorRect", true, false).filter(func(c): return c.is_visible_in_tree() and c.material is ShaderMaterial and c.material.get_shader_parameter("end_px") != null)
	if walls.is_empty():
		return [page + ": no wall with curtains"]
	var wall: Control = walls[-1]
	var scr: Rect2 = wall.get_global_rect()
	var w: float = wall.material.get_shader_parameter("end_px").x - 0.5 * h.pt_k
	var out := []
	for n in wall.get_parent().find_children("*", "Control", true, false):
		var window: bool = n is TableScreen._Arch
		var drawn: bool = window or (n is Label and n.text != "") or (n is RichTextLabel and n.text != "") or n is BaseButton or n is Panel or n is PanelContainer or n is LineEdit
		if not drawn or not n.is_visible_in_tree() or n.modulate.a < 0.01:
			continue
		var r: Rect2 = _lit_rect(n) if window else n.get_global_rect()
		var up: Node = n.get_parent()
		while up != null and up != h:   # what a scrolling list cuts off is not on the screen
			if up is Control and (up.clip_contents or up is ScrollContainer):
				r = r.intersection(up.get_global_rect())
			up = up.get_parent()
		if not r.has_area() or r.get_area() > scr.get_area() * 0.9:
			continue
		# the winner's window on the open Duo upright stands 0.3 into the strip, where 0.44.0 has it
		if _window_on(n, scr, w, 0.0) if window else (r.position.y < scr.position.y + w or r.end.y > scr.end.y - w):   # w lets the rest stand 0.5 into the strip
			out.append("%s: %s “%s” %.1f from the top, %.1f from the foot" % [page, n.get_class(), "a Sin's window" if window else str(n.get("text")).left(20), (r.position.y - scr.position.y) / h.pt_k, (scr.end.y - r.end.y) / h.pt_k])
	return out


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


## The Sin pick and each Sin's rules page (Ben's cards, 2026-12-27: "New look, more room (Recommended)", "Use the new look
## (Recommended)"): the plum wall and curtains, no second candlelit room behind them, whose pick it is clear of the
## curtain, and nothing of the Sin pick left behind the rules.
func test_sin_pick() -> void:
	for dev in TableScreen.DEVICES:
		TableScreen.fake_device = dev
		await screen([], 1, true, [], tall_of(dev))
		tap("pick")
		await frames(2)
		var rooms: int = h.find_children("*", "Control", true, false).filter(func(c): return c is Room).size()
		check("%s: the home screen's room is the only one (%d), and it is off behind the Sin pick" % [dev, rooms], rooms == 1 and not h.room.active)
		var bg: Control = _wall_of(h.pick_card)
		check("%s: the Sin pick has the plum wall and curtains" % dev, bg != null)
		if bg != null:
			var clear: float = (h.pick_title.get_global_rect().position.x - bg.get_global_rect().position.x) / h.pt_k - h.CURTAIN_PT.x
			check("%s: whose pick it is starts %.1f points clear of the curtain (12 or more)" % [dev, clear], clear > 11.9)
			check("%s: whose pick it is keeps its room (%.0f points), clear of Back" % [dev, h.pick_title.size.x / h.pt_k],
				h.pick_title.size.x / h.pt_k >= 80.0 and h.pick_title.get_global_rect().end.x <= h.pick_back_btn.get_global_rect().position.x)
		tap("pick_rules")
		await frames(2)
		bg = _wall_of(h.pick_card)
		var sheet: Array = h.pick_card.get_children().filter(func(c): return c.has_meta("rules_sheet"))
		check("%s: the rules page has the plum wall and curtains" % dev, bg != null and sheet.size() == 1)
		if sheet.size() == 1:
			var left: Array = h.pick_card.get_children().slice(0, sheet[0].get_index()).filter(func(c): return c is CanvasItem and c.visible and not c is BaseButton and not c.has_meta("bleed") and c.size != Vector2.ZERO)
			check("%s: nothing of the Sin pick shows behind the rules (%s)" % [dev, str(left)], left.is_empty())
		tap("pick_rules_close")
		await frames(2)
		check("%s: the rules closed, the Sin pick is back on its wall" % dev, _wall_of(h.pick_card) != null and h.pick_strip.is_visible_in_tree())
	TableScreen.fake_device = ""


## A page's plum wall with its curtains, the only one on it and shown; null if it has none.
func _wall_of(card: Control) -> Control:
	var got: Array = card.get_children().filter(func(c): return c is ColorRect and c.is_visible_in_tree() and c.material is ShaderMaterial and c.material.get_shader_parameter("curtain_left") != null)
	return got[0] if got.size() == 1 and got[0].material.get_shader_parameter("page") == h.WALL_EDGE else null


## The home screen (Ben's card, 2026-12-27: "Black stone table and rounded letters, as in the pictures"): its table is
## black stone, and each painted word has its light's mask at its own size. The words' files are held by rules_test.
func test_home() -> void:
	var img := _img("res://assets/art/room/table_top.png")
	for at in [Vector2(0.5, 0.2), Vector2(0.25, 0.5), Vector2(0.75, 0.8)]:
		var c := _at(img, at)
		check("the home table is black stone at %s (%s)" % [str(at), c.to_html(false)], c.get_luminance() < 0.13 and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) < 0.06)
	for n in ["ui_title", "ui_play_label", "ui_how_to_play_label", "ui_last_match_label", "ui_settings_label"]:
		var a := _img("res://assets/art/room/%s.png" % n)
		var b := _img("res://assets/art/room/%s_mask.png" % n)
		check("%s and its mask are one size" % n, a.get_size() == b.get_size())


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

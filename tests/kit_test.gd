## The painted kit (ui/kit.gd, Stage 7b): every piece's picture loads; each kind of control wears its piece on setup,
## the pass page, the turn screen, the Menu, the confirm, How to play, the log and the win screen; only
## the one control to press wears the gold frame, and it has the shine; the shine and the candlelight are held while
## still, headless or with Reduce Motion on, and move when they may; the candlelight's pool sits on each page's subject
## (setup and a Sin's card too, since Stage 7c); words stay on the wood; the wood repeats at its own size on a piece
## larger than its picture (Stage 7c) and is never stretched there. The text styles (Stage 7c step 4): the screen's inks
## are the kit's; a page's or a card's title, DANSE MACABRE and the win title are gold leaf; a player's name as a heading
## and PURGATORY are engraved in their own color; the labels are gold, the score warm bone, the die tags the kit's wood.
## godot --headless --path . --script res://tests/kit_test.gd
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Kit = preload("res://ui/kit.gd")
const Room = preload("res://ui/room.gd")
const Rules = preload("res://game/rules.gd")

var _fails := 0
var h
var frame: Control


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func screen(device := "iphone", wide := 786, sins := []) -> void:
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
	TableScreen.fake_device = device
	var d: Dictionary = TableScreen.DEVICES[device]
	var tall := int(round(wide * d.h / d.w))
	h = TableScreen.new()
	h.rng = RandomNumberGenerator.new()
	h.rng.seed = 1
	h.sins = sins
	h.size = Vector2(wide, tall)
	frame = Control.new()
	frame.size = Vector2(wide, tall)
	root.add_child(frame)
	frame.add_child(h)
	await frames()


func frames(n := 3) -> void:
	for i in n:
		await process_frame


func can_tap(key: String) -> bool:
	return h.btn.has(key) and is_instance_valid(h.btn[key]) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled


func tap(key: String) -> void:
	if not can_tap(key):
		check("tap ‘%s’ (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
		return
	h.btn[key].pressed.emit()
	await frames()


func piece(key: String) -> String:
	return str(h.btn[key].get_meta("piece", "")) if h.btn.has(key) and is_instance_valid(h.btn[key]) else "(no %s)" % key


## The visible buttons under a node that wear the gold frame.
func golds(n: Node) -> Array:
	var out := []
	for b in n.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and str(b.get_meta("piece", "")) == "frame_gold":
			out.append(b)
	return out


## Buttons with words of their own whose words are wider than the wood between the piece's ends.
func off_wood(n: Node) -> Array:
	var out := []
	for b in n.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.text == "" or not b.has_meta("piece"):
			continue
		var sb: StyleBox = b.get_theme_stylebox("normal")
		var room: float = b.size.x - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT)
		var w: float = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
		if w > room + 1.0:
			out.append("%s: %.0f in %.0f" % [b.text, w, room])
	return out


## Is the candlelight of the page filled last held at rest, with its pool's middle on the page's subject?
func light_on_subject(n: Node) -> String:
	var g = h.page_glow
	if g == null or not is_instance_valid(g) or not g.is_visible_in_tree():
		return "no light"
	if not g.held or g.is_processing() or g.flick() != 0.0:
		return "not held at rest"
	var sub: Control = null
	for c in n.find_children("*", "Control", true, false):
		if c.has_meta("subject") and c.is_visible_in_tree():
			sub = c
	if sub == null:
		return "no subject"
	var mid: Vector2 = h.global_position + (g.get_meta("spot") as Rect2).get_center() * h.pt_k
	if not sub.get_global_rect().has_point(mid):
		return "the pool’s middle %s is not on the subject %s" % [str(mid), str(sub.get_global_rect())]
	return ""


func _initialize() -> void:
	# Stage 8b: the Menu's Reduce motion switch is saved; the tests keep their own file, empty at the start
	TableScreen.settings_path = "user://kit_test_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	TableScreen.still = true
	await test_pieces()
	test_tiling()
	test_panel_edge()
	var devices: Array = TableScreen.SUPPORTED.duplicate()
	for device in devices:
		await test_pages(device)
		await test_more_pages(device)
		await test_type(device)
	await test_shine()
	await test_looks()
	TableScreen.fake_device = ""
	print("kit_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func test_pieces() -> void:
	var missing := []
	for name in Kit.NAMES:
		var t: Texture2D = Kit.tex(name)
		if t == null or t.get_width() < 200:
			missing.append(name)
	check("every kit piece has its picture (%s)" % ", ".join(missing), missing.is_empty())
	var sb = Kit.style("pill_pewter")
	var slim = Kit.style("inset_wood", Color.WHITE, Vector2.ZERO, Color.RED, 1.0, 0.3)
	var pan = Kit.style("panel_pewter", Color.WHITE, Vector2.ZERO, null, 3.0)
	check("a piece is a StyleBox: a pill in three slices, a slim piece and the panel in nine", sb is StyleBox and sb.piece == "pill_pewter" and sb.panel_k == 0.0 and slim.slim == 0.3 and slim.rim != null and slim.rim_tone == Color.RED and pan.panel_k > 0.0)
	# each picture's own colors (Stage 7e, audit 10.3), so a check that reads a piece's name can trust it: the gold
	# pieces' metal is gold, the pewter pieces' metal gray, the red pieces' wood red and not the brown of the plain wood
	var cols := {}
	for name in Kit.NAMES:
		cols[name] = _piece_colors(name)
	var off := []
	for name in ["frame_gold", "pill_gold"]:
		var m: Color = cols[name][0]
		if m.s < 0.5 or m.h < 0.08 or m.h > 0.16:
			off.append("%s’s metal is not gold (h %.2f, s %.2f)" % [name, m.h, m.s])
	for name in ["pill_pewter", "panel_pewter", "pill_danger"]:
		if cols[name][0].s > 0.1:
			off.append("%s’s metal is not gray (s %.2f)" % [name, cols[name][0].s])
	for name in ["pill_danger", "inset_danger"]:
		var w: Color = cols[name][1]
		if w.r < 2.0 * w.g or absf(w.g - w.b) > 0.03:
			off.append("%s’s stone is not red (%s)" % [name, str(w)])
	var stone: Color = cols["inset_wood"][1]   # #125: black stone in place of the brown wood
	if stone.get_luminance() > 0.13 or maxf(stone.r, maxf(stone.g, stone.b)) - minf(stone.r, minf(stone.g, stone.b)) > 0.06:
		off.append("inset_wood is not black stone (%s)" % str(stone))
	check("each piece’s picture has its own colors: gold metal, gray pewter, red stone on the danger pieces, black stone on the plain one (%s)" % "; ".join(off), off.is_empty())


## Stage 11e: the panel's inner edge as Kit uses it (Kit.panel_reach, Kit.panel_rim: the tip strip keeps its words
## inside them) is measured again on the picture: its top and bottom rim (the first and last row of stone down the
## middle; the metal's shadow lies on the stone's first rows, up to 9 more) and its corner ornaments' metal (lit) on every row of stone, from either side. The stone is where the metal's
## own picture (panel_pewter_rim, the same panel without its fill) is clear: black stone and the metal's shadow are too
## alike to tell by color (#125). A new panel picture that reaches further in fails here; one that reaches much less asks
## for the numbers to be measured again.
func test_panel_edge() -> void:
	var img: Image = Kit.tex("panel_pewter").get_image()
	if img.is_compressed():
		img.decompress()
	var rim: Image = Kit.tex("panel_pewter_rim").get_image()
	if rim.is_compressed():
		rim.decompress()
	var w := img.get_width()
	var hh := img.get_height()
	check("the panel's metal alone is the same size as the panel", rim.get_size() == img.get_size())
	var is_metal := func(x: int, y: int) -> bool: return rim.get_pixel(x, y).a > 0.5
	var is_stone := func(y: int) -> bool: return img.get_pixel(w / 2, y).a > 0.95 and not is_metal.call(w / 2, y)
	var top := 0
	while top < hh and not is_stone.call(top):
		top += 1
	var bottom := 0
	while bottom < hh and not is_stone.call(hh - 1 - bottom):
		bottom += 1
	var reach := 0
	for y in range(top + 9, hh - bottom - 9):   # the rows clear of the metal's shadow
		for x in range(250, -1, -1):
			var l := rim.get_pixel(x, y)
			if is_metal.call(x, y) and maxf(l.r, maxf(l.g, l.b)) - minf(l.r, minf(l.g, l.b)) < 20.0 / 255.0 and (l.r + l.g + l.b) / 3.0 > 45.0 / 255.0:
				reach = maxi(reach, x + 1)
				break
		for x in range(250, -1, -1):
			var r := rim.get_pixel(w - 1 - x, y)
			if is_metal.call(w - 1 - x, y) and maxf(r.r, maxf(r.g, r.b)) - minf(r.r, minf(r.g, r.b)) < 20.0 / 255.0 and (r.r + r.g + r.b) / 3.0 > 45.0 / 255.0:
				reach = maxi(reach, x + 1)
				break
	check("the panel’s rim: stone from row %d at the top and %d at the bottom, inside Kit.PANEL_RIM (%d)" % [top, bottom, int(Kit.PANEL_RIM)],
		maxi(top, bottom) <= Kit.PANEL_RIM and maxi(top, bottom) >= Kit.PANEL_RIM - 12.0)
	check("the panel’s corner ornaments reach %d px in, inside Kit.PANEL_REACH (%d)" % [reach, int(Kit.PANEL_REACH)],
		reach <= Kit.PANEL_REACH and reach >= Kit.PANEL_REACH - 8.0)
	# 0.38.0d part 8 (D28): the metal's first light row at the middle column, Kit.PANEL_METAL
	var metal := 0
	while metal < hh:
		var c := img.get_pixel(w / 2, metal)
		if c.a > 0.95 and (c.r + c.g + c.b) / 3.0 > 0.35:
			break
		metal += 1
	check("the panel’s metal starts at row %d, Kit.PANEL_METAL (%d)" % [metal, int(Kit.PANEL_METAL)], metal == int(Kit.PANEL_METAL))


## A piece picture's colors: [the mean of its brightest tenth (the metal's lit faces), the mean of all of it].
func _piece_colors(name: String) -> Array:
	var img: Image = Kit.tex(name).get_image()
	if img.is_compressed():
		img.decompress()
	var px := []
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				px.append(c)
	var all := Color(0, 0, 0)
	for c in px:
		all += Color(c.r, c.g, c.b, 0) / float(px.size())
	px.sort_custom(func(a, b): return a.get_luminance() > b.get_luminance())
	var top: Array = px.slice(0, maxi(1, px.size() / 10))
	var lit := Color(0, 0, 0)
	for c in top:
		lit += Color(c.r, c.g, c.b, 0) / float(top.size())
	return [Color(lit.r, lit.g, lit.b), Color(all.r, all.g, all.b)]


## The wood repeats at its own size (Ben, 2026-12-06: "Tile the wood (Rec.)"): a length longer than one tile is cut
## into whole tiles, mirrored in turn, and two halves of what is left, so the grain is never stretched, never jumps at a
## join, and starts and ends where the picture's wood does (the corners match). A shorter length is one squeezed piece.
func test_tiling() -> void:
	var bad := []
	for c in [[50.0, 100.0], [100.0, 100.0], [130.0, 100.0], [300.0, 100.0], [355.5, 100.0], [1234.0, 97.0], [80.0, 0.0]]:
		var length: float = c[0]
		var tile: float = c[1]
		var sp: Array = Kit.Piece.spans(length, tile)
		var at := 0.0
		var part := 0.0
		for i in sp.size():
			var a: Array = sp[i]
			if absf(a[0] - at) > 0.01 or absf(a[2] - part) > 0.0001:
				bad.append("%.0f in %.0f: a gap or a jump in the grain at piece %d" % [length, tile, i])
			if tile > 0.0 and length > tile and absf(absf(a[3] - a[2]) * tile - a[1]) > 0.01:
				bad.append("%.0f in %.0f: piece %d is stretched" % [length, tile, i])
			at = a[0] + a[1]
			part = a[3]
		if absf(at - length) > 0.01 or sp[0][2] != 0.0 or absf(part - 1.0) > 0.0001:
			bad.append("%.0f in %.0f: ends at %.1f, the grain from %.2f to %.2f" % [length, tile, at, sp[0][2], part])
		if (tile <= 0.0 or length <= tile) and sp.size() != 1:
			bad.append("%.0f in %.0f: %d pieces for one" % [length, tile, sp.size()])
	check("the wood’s tiles: whole tiles and two halves cover the length, the grain unbroken at every join and matching both ends, none stretched (%s)" % "; ".join(bad.slice(0, 3)), bad.is_empty())
	var cells: Array = Kit.Piece.tiles(Rect2(10, 20, 250, 90), Rect2(112, 112, 100, 60), 1.0, 0.0)
	var area := 0.0
	for c in cells:
		area += absf((c[0] as Rect2).size.x * (c[0] as Rect2).size.y)
	check("a tiled cell: its pieces fill it exactly, and a side with no tile size stretches as before (%d pieces)" % cells.size(), cells.size() >= 3 and absf(area - 250.0 * 90.0) < 0.5
		and cells.all(func(c): return absf((c[0] as Rect2).size.y - 90.0) < 0.01 and absf(absf((c[1] as Rect2).size.y) - 60.0) < 0.01))
	# (Stage 7e, audit 10.4: the check that the panel's and a strip's wood are at the Take frame's scale read back the
	# numbers the call had just been given, so it could not fail; dropped)


## The pages Stage 7c added to the check: setup's and a Sin's card's candlelight, the win screen (the secret pick went
## with Entangling Allure in Stage 11d1).
func test_more_pages(device: String) -> void:
	var bad := []
	await screen(device, 786, ["lust", "wrath", "pride", "envy"])
	var why := light_on_subject(h.howto)
	if why != "":
		bad.append("setup: light: %s" % why)
	await tap("deal")
	await tap("ready")
	# a Sin's card (Stage 10d: a portrait opens the seat card, its Sin card button the Sin's card)
	await tap("sin1")
	await tap("seat_sin")
	why = light_on_subject(h.sin_card)
	if why != "" or not golds(h.sin_card).size() <= 1:
		bad.append("a Sin’s card: light: %s, %d gold frames" % [why, golds(h.sin_card).size()])
	await tap("close")
	# the win screen
	await screen(device)
	await tap("deal")
	await tap("ready")
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h._refresh()
	await frames()
	why = light_on_subject(h.page)
	# Rematch is the one gold control (Stage 10b4, quick win 8); Restart match moved into the Menu, the red plank there
	if piece("end_rematch") != "frame_gold" or piece("log_win") != "pill_pewter" or piece("end_sins") != "pill_pewter" or piece("end_menu") != "pill_pewter" or golds(h.page).size() != 1 or why != "" or h.btn.has("end_restart"):
		bad.append("win: Rematch %s, Match log %s, Sins %s, Menu %s, %d gold frames, light: %s" % [piece("end_rematch"), piece("log_win"), piece("end_sins"), piece("end_menu"), golds(h.page).size(), why])
	bad.append_array(off_wood(h.page))
	check("kit at %s: the candlelight on setup’s fields and a Sin’s card; the win screen wears their pieces (%s)" % [device, " | ".join(bad.slice(0, 5))], bad.is_empty())


func test_pages(device: String) -> void:
	await screen(device)
	var bad := []
	# setup
	if piece("pick") != "frame_gold" or piece("deal") != "pill_pewter" or piece("people%d" % h.setup_people()) != "pill_pewter" or not h.btn["people%d" % h.setup_people()].has_meta("lit") or h.btn["people2" if h.setup_people() != 2 else "people3"].has_meta("lit"):
		bad.append("setup: Pick Sins %s, Deal %s, the chosen count %s" % [piece("pick"), piece("deal"), piece("people%d" % h.setup_people())])
	if golds(h.howto).size() != 1:
		bad.append("setup: %d gold frames" % golds(h.howto).size())
	bad.append_array(off_wood(h.howto))
	for i in h.name_fields:
		if not (h.name_fields[i].get_theme_stylebox("normal") is Kit.Piece):
			bad.append("setup: a name field is not a kit piece")
	# the pass page
	await tap("deal")
	var why := light_on_subject(h.page)
	if piece("ready") != "frame_gold" or piece("menu") != "pill_pewter" or golds(h.page).size() != 1 or why != "":
		bad.append("pass: I’m Player n %s, Menu %s, %d gold frames, light: %s" % [piece("ready"), piece("menu"), golds(h.page).size(), why])
	bad.append_array(off_wood(h.page))
	# the turn screen
	await tap("ready")
	var sh = h.btn.roll.get_meta("shine", null)
	if piece("roll") != "frame_gold" or h.round_plaque.get_meta("piece", "") != "inset_wood" or not h.help_btn.has_meta("sign") or piece("buy") != "pill_pewter" or golds(h.page).size() != 1:
		bad.append("turn: the bottom button %s, the sign %s, Buy a die %s, %d gold frames" % [piece("roll"), h.round_plaque.get_meta("piece", ""), piece("buy"), golds(h.page).size()])
	# the band, the strength and the place as the shader has them, not only the node's fields (Stage 7e, audit 10.4)
	var mat: ShaderMaterial = sh.material if sh != null else null
	var shader_ok: bool = mat != null and absf(float(mat.get_shader_parameter("band")) - Room.SHINE_BAND) < 0.001 and absf(float(mat.get_shader_parameter("gain")) - Kit.FRAME_SHINE) < 0.001 and float(mat.get_shader_parameter("at")) == -1.0
	if sh == null or not shader_ok or not sh.held or sh.is_processing() or sh.at != -1.0 or sh.every_s != Room.IDLE_S or sh.cross_s != Room.SHINE_S or Kit.FRAME_SHINE <= Room.SHINE_LIGHT:
		bad.append("turn: the bottom button’s shine is missing, not held with no band while still, not at the room’s band and timing, or not at the kit’s strength (stronger than the main menu’s)")
	elif sh.size != h.btn.roll.size or sh.position != Vector2.ZERO:
		bad.append("turn: the shine %s is not its button’s size %s" % [str(sh.size), str(h.btn.roll.size)])
	for b in h.page.find_children("*", "Button", true, false):
		if b.has_meta("shine") and str(b.get_meta("piece", "")) != "frame_gold":
			bad.append("turn: a shine on %s" % str(b.get_meta("piece", "")))
	for b in h.token_row.get_children():
		if not (b.get_theme_stylebox("normal") is Kit.Piece):
			bad.append("turn: a token is not a kit piece")
	bad.append_array(off_wood(h.page))
	# the pool's middle on the table as drawn (Stage 7e, audit 10.4: this compared the spot with the frame it was made from)
	var glow_mid: Vector2 = h.global_position + (h.board_glow.get_meta("spot") as Rect2).get_center() * h.pt_k if h.board_glow != null else Vector2(-1, -1)
	if h.board_glow == null or not h.table_node.get_global_rect().grow(-h.pt_k * 20.0).has_point(glow_mid):
		bad.append("turn: the candlelight’s middle %s is not on the table %s" % [str(glow_mid), str(h.table_node.get_global_rect() if h.table_node != null else Rect2())])
	# the Menu, the confirm
	await tap("menu")
	var card: Control = h.btn.menu_rules.get_parent().get_parent()
	if not (card.get_theme_stylebox("panel") is Kit.Piece) or card.get_meta("piece", "") != "panel_pewter" or piece("menu_restart") != "pill_pewter" or not golds(h.game_menu).is_empty():
		bad.append("menu: the card %s, Restart match %s, %d gold frames" % [str(card.get_meta("piece", "")), piece("menu_restart"), golds(h.game_menu).size()])
	bad.append_array(off_wood(h.game_menu))
	await tap("menu_restart")
	if piece("confirm_yes") != "pill_danger" or piece("confirm_no") != "pill_pewter" or not golds(h.confirm_card).is_empty():
		bad.append("confirm: the go-on button %s, Keep playing %s" % [piece("confirm_yes"), piece("confirm_no")])
	await tap("confirm_no")
	# How to play and the log: the candlelight on the card and on the list
	if not can_tap("menu_rules"):
		await tap("menu")
	await tap("menu_rules")
	why = light_on_subject(h.rules_page)
	if why != "" or piece("rules_next") != "frame_gold" or piece("rules_done") != "pill_pewter" or golds(h.rules_page).size() != 1:
		bad.append("how to play: light: %s, Done %s, Next %s" % [why, piece("rules_done"), piece("rules_next")])
	await tap("rules_done")
	h.game_menu.visible = false
	h._on_log()   # Stage 12h: no Match log in the in-match Menu (tests/table_base.gd open_log)
	await process_frame
	why = light_on_subject(h.log_card)
	if why != "" or piece("close_log") != "frame_gold" or piece("copy_log") != "pill_pewter":
		bad.append("log: light: %s, Close %s, Copy log %s" % [why, piece("close_log"), piece("copy_log")])
	bad.append_array(off_wood(h.log_card))
	await tap("close_log")
	check("kit at %s: setup, pass, turn, Menu, confirm, How to play and the log wear their pieces; one gold frame at most on each, with the shine held; words on the wood; the candlelight on each page’s subject (%s)" % [device, " | ".join(bad.slice(0, 5))], bad.is_empty())


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


## The first visible label under a node with these words (null: none).
func label(n: Node, words: String) -> Label:
	for l in n.find_children("*", "Label", true, false):
		if l.text == words and l.is_visible_in_tree() and not l.has_meta("gilt_shadow"):
			return l
	return null


func ink(l) -> Color:
	return l.get_theme_color("font_color") if l != null else Color.BLACK


## What is wrong with a heading's leaf ("" for nothing): want is "gold" or "own"; its shadow is a pass of its own under
## it, the same words at the same size.
func leaf(l: Label, want: String) -> String:
	if l == null:
		return "no label"
	if str(l.get_meta("gilt", "")) != want:
		return "‘%s’ is not in %s leaf (%s)" % [l.text, want, str(l.get_meta("gilt", "flat"))]
	if not (l.material is ShaderMaterial) or l.material.shader != Kit.gilt_shader():
		return "‘%s’ has no leaf shader" % l.text
	var shadows: Array = l.get_children().filter(func(c): return c is Label and c.has_meta("gilt_shadow"))
	if shadows.size() != 1:
		return "‘%s’ has %d shadows" % [l.text, shadows.size()]
	var sh: Label = shadows[0]
	if sh.text != l.text or sh.get_theme_font_size("font_size") != l.get_theme_font_size("font_size") or sh.get_theme_color("font_color") != Kit.GILT_SHADOW or not sh.show_behind_parent or sh.size != l.size or sh.position.y < 1.0 or sh.material != null:
		return "‘%s’: its shadow is not the same words under it" % l.text
	if want == "gold" and ink(l) != Kit.GOLD:
		return "‘%s’ is gold leaf in another ink" % l.text
	return ""


## The text styles (Stage 7c step 4; Ben's card answers, 2026-12-06).
func test_type(device: String) -> void:
	var bad := []
	# the inks and seat colors at the values docs/layout-v2.md records (Stage 7e, audit 10.4 and 10.5: this compared the
	# screen's names with the kit's, which are the same constants, so it could not fail)
	var want := {"bone": [Kit.BONE, "efe6d2"], "warm bone": [Kit.WARM_BONE, "f2e2bd"], "gold": [Kit.GOLD, "d8b15a"], "muted": [Kit.MUTED, "c2b49a"], "danger": [Kit.DANGER, "ff5c57"], "borrowed": [Kit.BORROWED, "ff9f43"],
		"rose": [Kit.SEATS[0], "f08ba4"], "sapphire": [Kit.SEATS[1], "7fb5db"], "emerald": [Kit.SEATS[2], "34c771"], "amethyst": [Kit.SEATS[3], "bb94ff"]}
	for k in want:
		if (want[k][0] as Color).to_html(false) != want[k][1]:
			bad.append("%s is #%s, not #%s" % [k, (want[k][0] as Color).to_html(false), want[k][1]])
	if TableScreen.VERSION_INK.to_html(false) != "c2b49a" or TableScreen.SEAT_COLORS.size() != 4 or TableScreen.SEAT_COLORS[1].to_html(false) != "7fb5db":
		bad.append("the screen’s own inks are not the recorded values")
	if Kit.ink("label") != Kit.GOLD or Kit.ink("button") != Kit.BONE or Kit.ink("plate") != Kit.BONE or Kit.ink("score") != Kit.WARM_BONE or Kit.ink("muted") != Kit.MUTED or Kit.ink("ability") != Kit.GOLD:
		bad.append("an ink is not its job’s")
	await screen(device, 786, ["wrath", "lust", "gluttony", "pride"])
	# setup: the title in gold leaf, PEOPLE a gold label (PLAYERS until Stage 13d2)
	var why := leaf(label(h.howto, "New match"), "gold")
	var players: Label = label(h.howto, "PEOPLE")
	if why != "" or players == null or ink(players) != Kit.GOLD or players.has_meta("gilt"):
		bad.append("setup: %s; PEOPLE %s" % [why, ink(players).to_html(false)])
	# pass the phone: the player's name engraved in their seat color
	await tap("deal")
	why = leaf(h.pass_name, "own")
	if why != "" or ink(h.pass_name) != Kit.SEATS[h.s.turn]:
		bad.append("pass: %s; the name %s" % [why, ink(h.pass_name).to_html(false)])
	# the turn: the round line gold, the score warm bone and flat, the spare dice on Buy a die muted as every price, the gold frame's words gold
	await tap("ready")
	if ink(h.header) != Kit.GOLD or h.header.has_meta("gilt") or ink(h.score_label) != Kit.WARM_BONE or h.score_label.has_meta("gilt") or ink(h.pot_label) != Kit.MUTED or ink(h.btn.roll) != Kit.GOLD:
		bad.append("turn: the round line %s, the score %s, POT %s, Roll %s" % [ink(h.header).to_html(false), ink(h.score_label).to_html(false), ink(h.pot_label).to_html(false), ink(h.btn.roll).to_html(false)])
	if label(h.table_node, "%s · %s" % [h.seat_name(0), h.sin_name(0)]) != null:
		bad.append("turn: a name line on the felt (gone since Stage 11d2)")
	# a card's title: the Menu, the confirm
	await tap("menu")
	why = leaf(label(h.game_menu, "Menu"), "gold")
	await tap("menu_restart")
	var why2 := leaf(h.confirm_title, "gold")
	if why != "" or why2 != "" or ink(h.btn.confirm_yes) != Kit.BONE:
		bad.append("cards: %s %s; the red button’s words %s" % [why, why2, ink(h.btn.confirm_yes).to_html(false)])
	await tap("confirm_no")
	if can_tap("menu_close"):
		await tap("menu_close")
	# a borrowed die's tag: the kit's wood in a thin orange rim, bone words; then PURGATORY engraved in red
	h.s.loans.append({"owner": 1, "taker": 0, "left": 2, "fresh": false})
	h.s.rng = Faces.new([1, 2, 3])
	await tap("roll")
	var tags: Array = h.table_node.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("die_tag"))
	var tsb = tags[0].get_theme_stylebox("panel") if tags.size() == 1 else null
	if not (tsb is Kit.Piece) or tsb.piece != "inset_wood" or tsb.rim_tone != Kit.BORROWED or tsb.slim <= 0.0 or ink(tags[0].get_child(0)) != Kit.BONE:
		bad.append("a borrowed die: %d tags of the kit’s wood in an orange rim with bone words" % tags.size())
	why = leaf(h.banner, "own")
	if why != "" or ink(h.banner) != Kit.DANGER:
		bad.append("PURGATORY: %s" % why)
	# DANSE MACABRE: gold leaf, and its shadow follows the words when they change
	await screen(device, 786, ["wrath", "lust", "gluttony", "pride"])
	await tap("deal")
	await tap("ready")
	Rules.add_points(h.s, 1, 1040)
	h.s.round_number = 9
	h._refresh()
	await frames()
	why = leaf(h.final_label, "gold")
	if why != "" or not h.final_label.is_visible_in_tree() or not h.final_label.text.begins_with("DANSE MACABRE"):
		bad.append("DANSE MACABRE: %s (‘%s’)" % [why, h.final_label.text])
	h.final_label.text = "DANSE"
	await frames()
	why = leaf(h.final_label, "gold")
	if why != "":
		bad.append("DANSE MACABRE, new words: %s" % why)
	# the win title: gold leaf, not the winner's color; the standings' scores bone
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h._refresh()
	await frames()
	why = leaf(h.title, "gold")
	var pts: Label = label(h.page, str(h.s.seats[1].points))
	if why != "" or not h.title.text.ends_with("wins") or pts == null or ink(pts) != Kit.BONE:
		bad.append("win: %s; the winner’s score %s" % [why, ink(pts).to_html(false)])
	# every heading in leaf is one of the kit's; no other text has a material of its own
	for l in h.find_children("*", "Label", true, false):
		if l.material != null and not l.has_meta("gilt"):
			bad.append("‘%s’ has a material that is not the kit’s leaf" % l.text)
	check("type at %s: the inks are the kit’s; titles, DANSE MACABRE and the win title in gold leaf with their shadow under them; a name and PURGATORY engraved in their own color; gold labels, a warm bone score, bone on pewter and red, the die tag the kit’s wood (%s)" % [device, " | ".join(bad.slice(0, 5))], bad.is_empty())


func test_shine() -> void:
	await screen("iphone")
	await tap("deal")
	await tap("ready")
	var sh = h.btn.roll.get_meta("shine", null)
	var ok: bool = sh != null
	if ok:
		# it moves on the engine's clock when it may, and has no band again when held
		sh.held = false
		sh._process(0.0)
		var t: float = Time.get_ticks_msec() / 1000.0
		ok = sh.is_processing() and absf(sh.at - sh.pos_at(t)) < 0.2
		ok = ok and sh.pos_at(0.0) == -Room.SHINE_BAND / 2.0 and sh.pos_at(Room.SHINE_S * 0.5) > 0.4 and sh.pos_at(Room.SHINE_S * 0.5) < 0.6 and sh.pos_at(Room.SHINE_S + 0.1) == -1.0 and sh.pos_at(Room.IDLE_S) == sh.pos_at(0.0)
		sh.held = true
		ok = ok and not sh.is_processing() and sh.at == -1.0
	check("the shine crosses the gold frame once every %.1f s in %.1f s on the engine’s clock, and is gone while held" % [Room.IDLE_S, Room.SHINE_S], ok)
	# Reduce Motion, still and headless all hold the kit's motion and the candlelight
	var was_a: bool = h.animate
	var was_r: bool = h.reduce_motion
	h.animate = true
	h.reduce_motion = false
	var free: bool = not h.motion_held()
	h.reduce_motion = true
	var reduced: bool = h.motion_held()
	h.reduce_motion = false
	h.animate = false
	var still: bool = h.motion_held()
	h.animate = was_a
	h.reduce_motion = was_r
	check("the shine and the candlelight are held with Reduce Motion on, and while still or headless; else they move", free and reduced and still)
	# the contrast check's switch: the band put at a fixed place while held
	h.shine_still = 0.5
	h._refresh()
	await frames()
	sh = h.btn.roll.get_meta("shine", null)
	check("shine_still puts the band at a fixed place while held (the contrast check’s brightest)", sh != null and sh.held and sh.at == 0.5)
	h.shine_still = -1.0


## Stage 7e (audit 10.5): the kit's pressed, off and lit looks as drawn, and the candlelight behind Test notes.
func test_looks() -> void:
	var b := Button.new()
	Kit.button(b, "pill_pewter", 52.0)
	var rest = b.get_theme_stylebox("normal")
	var down = b.get_theme_stylebox("pressed")
	var off = b.get_theme_stylebox("disabled")
	var lit := Button.new()
	Kit.button(lit, "pill_pewter", 52.0, Kit.BONE, true)
	var whole := Button.new()
	Kit.button(whole, "pill_pewter", 52.0, null, false, true)
	check("the kit’s looks: pressed %.0f%% darker, off at %.0f%%, lit %.1f times, chosen with its rim, a token’s off look its rest look" % [100.0 * (1.0 - Kit.PRESSED), 100.0 * Kit.OFF, Kit.LIT],
		rest.tone == Color.WHITE and down.tone.is_equal_approx(Color(Kit.PRESSED, Kit.PRESSED, Kit.PRESSED)) and absf(off.tone.a - Kit.OFF) < 0.001 and off.tone.r == 1.0
		and lit.get_theme_stylebox("normal").tone.is_equal_approx(Color(Kit.LIT, Kit.LIT, Kit.LIT)) and lit.get_meta("lit", false) and lit.get_theme_stylebox("normal").rim_tone == Kit.BONE
		and lit.get_theme_stylebox("pressed").tone.is_equal_approx(Color(Kit.LIT * Kit.PRESSED, Kit.LIT * Kit.PRESSED, Kit.LIT * Kit.PRESSED))
		and whole.get_theme_stylebox("disabled") == whole.get_theme_stylebox("normal") and Kit.PRESSED < 1.0 and Kit.OFF < 1.0 and Kit.LIT > 1.0)
	for n in [b, lit, whole]:
		n.free()
	# Test notes from the main menu: the candlelight lies on the card, held, its pool's middle on the card
	await screen("iphone")
	h.main_menu.visible = true
	h._refresh()
	await frames()
	await tap("settings")   # Stage 12i: Test notes is a row of the Settings sheet
	await tap("set_notes")
	var g = h.page_glow
	var mid: Vector2 = h.global_position + (g.get_meta("spot") as Rect2).get_center() * h.pt_k if g != null and is_instance_valid(g) else Vector2(-1, -1)
	check("Test notes: the candlelight is behind the card, held, its middle on the card (%s in %s)" % [str(mid), str(h.notes_card.get_global_rect())],
		g != null and is_instance_valid(g) and h.notes_card.is_ancestor_of(g) and g.is_visible_in_tree() and g.held and h.notes_card.get_global_rect().has_point(mid))

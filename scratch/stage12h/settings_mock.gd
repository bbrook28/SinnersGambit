## Stage 12h, step 4: Settings home mockups A, B and C (scratch, never shipped). Each is laid over the real main menu
## (tools/table_shots.gd's screen on the device's own pixels) with the kit's own pieces (ui/kit.gd) and the screen's
## fonts; nothing in the game is changed. Per mockup: <X>_menu.png (how the main menu reaches Settings) and
## <X>_settings.png (Settings open), plus <X>.json (text sizes, row heights, tap areas, box count).
## godot --path . --audio-driver Dummy --script res://scratch/stage12h/settings_mock.gd -- device=iphone
##   -> build/main_screen/stage12h/settings_<device>/
## A: one card with rows (label left, its control right).
## B: a full page: a header with a back arrow, grouped sections.
## C: a bottom sheet over the room (the main menu stays in view above it), the same rows as A, grouped as B.
extends "res://tools/audit_shots.gd"

const Kit = preload("res://ui/kit.gd")

var k := 1.0                  # pixels a point on this device
var dp: Dictionary            # the device (points, safe area)
var boxes := 0                # kit pieces drawn by the mockup (cards, strips, buttons)
var taps: Array = []          # [name, w, h] in points, each tap area
var texts: Array = []         # [words, font, points]
var rows_h: Array = []        # each row's height, points
var ov: Control

## The rows every option shows: Reduce motion (a switch), Show tips again (an action), then the later ones, dimmed.
const ROWS := [
	["MOTION", "Reduce motion", "switch", "Fewer moving pictures. Fades stay."],
	["TIPS", "Show tips again", "action", "Every tip shows once more."],
	["SOUND", "Sound", "later", "Later"],
	["SOUND", "Music", "later", "Later"],
	["PURCHASES", "Restore purchases", "later", "Later"],
]


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.real_art = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			dev = a.substr(7)
	dir = "main_screen/stage12h/settings_%s" % dev
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	dp = TableScreen.DEVICES[dev]
	for m in ["A", "B", "C"]:
		for open in [false, true]:
			await _screen([], dev, true)
			for i in 6:
				await process_frame
			k = float(vp.size.x) / float(dp.w)
			boxes = 0
			taps = []
			texts = []
			rows_h = []
			ov = Control.new()
			ov.size = Vector2(vp.size)
			h.get_parent().add_child(ov)
			call("_mock_" + m.to_lower(), open)
			await _save("%s_%s" % [m, "settings" if open else "menu"], m, open)
	print("done: settings mockups for ", dev)
	quit(0)


func _save(name: String, m: String, open: bool) -> void:
	for i in 8:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false
		await process_frame
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://build/%s/%s.png" % [dir, name]))
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/%s/%s.json" % [dir, name]), FileAccess.WRITE)
	f.store_string(JSON.stringify({"mock": m, "open": open, "device": dev, "boxes": boxes, "taps": taps, "texts": texts, "rows_h": rows_h}, " "))
	f.close()


# ---- pieces, in points of the device (from its top-left, the safe area included)

func _r(x: float, y: float, w: float, hh: float) -> Rect2:
	return Rect2(x * k, y * k, w * k, hh * k)


func _panel(r: Rect2, piece: String, rim = null, slim := 0.0) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if piece == "panel_pewter":
		p.add_theme_stylebox_override("panel", Kit.style(piece, Color.WHITE, Vector2.ZERO, null, k))
	else:
		p.add_theme_stylebox_override("panel", Kit.style(piece, Color.WHITE, Vector2.ZERO, rim, k, slim * k))
	p.position = r.position
	p.size = r.size
	ov.add_child(p)
	boxes += 1
	return p


func _label(words: String, pts: float, col: Color, r: Rect2, font := "garamond", align := HORIZONTAL_ALIGNMENT_LEFT, gilt := false) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_override("font", {"garamond": h.garamond, "cinzel": h.cinzel, "cinzel_bold": h.cinzel_bold}[font])
	l.add_theme_font_size_override("font_size", int(round(pts * k)))
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = r.position
	l.size = r.size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if gilt:
		Kit.gilt(l)
	ov.add_child(l)
	texts.append([words, font, pts])
	return l


func _button(words: String, r: Rect2, piece := "pill_pewter", lit := false, col := Kit.BONE, pts := 16.0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.position = r.position
	b.size = r.size
	Kit.button(b, piece, r.size.y, Kit.BONE if lit else null, lit)
	ov.add_child(b)
	boxes += 1
	_label(words, pts, col, r, "cinzel_bold", HORIZONTAL_ALIGNMENT_CENTER)
	taps.append([words, r.size.x / k, r.size.y / k])
	return b


func _dim(alpha := 0.62) -> void:
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, alpha)
	c.size = ov.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(c)


func _hair(x: float, y: float, w: float) -> void:
	var c := ColorRect.new()
	c.color = Color(Kit.MUTED, 0.35)
	c.position = Vector2(x * k, y * k)
	c.size = Vector2(w * k, maxf(1.0, 0.5 * k))
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(c)


## A row: its label (Garamond 17, bone; its line under it Garamond 16, muted) left, its control right (a switch: an On/Off pewter pill 72 x 44, lit with a
## bone rim while on; an action: a pewter pill 88 x 44; later: "Later" in muted, no tap). sub: the line under the label.
func _row(x: float, y: float, w: float, row: Array, with_sub: bool) -> float:
	var hh: float = 66.0 if with_sub else 52.0
	var later: bool = row[2] == "later"
	var lx: float = x
	var col := Kit.MUTED if later else Kit.BONE
	if with_sub and not later:
		_label(row[1], 17, col, _r(lx, y + 6, w - 100, 26))
		_label(row[3], 16, Kit.MUTED, _r(lx, y + 34, w - 100, 24))
	else:
		_label(row[1], 17, col, _r(lx, y, w - 100, hh))
	match row[2]:
		"switch":
			_button("On", _r(x + w - 72, y + (hh - 44) / 2.0, 72, 44), "pill_pewter", true)
		"action":
			_button("Show", _r(x + w - 88, y + (hh - 44) / 2.0, 88, 44))
		"later":
			_label("Later", 13, Kit.MUTED, _r(x + w - 88, y, 88, hh), "cinzel_bold", HORIZONTAL_ALIGNMENT_RIGHT)
	rows_h.append(hh)
	return hh


## How the main menu reaches Settings in A and C: a fourth link, SETTINGS, under the three painted ones, as live text in
## their gold (the room's links are painted pieces: a painted SETTINGS would be made by build/room_tools/lettering_slots.py
## when built). Its tap area is 160 x 44.
func _link_entry() -> void:
	var low := 0.0
	for key in ["main_rules", "last_log", "notes"]:
		if h.btn.has(key) and h.btn[key].is_visible_in_tree():
			low = maxf(low, h.btn[key].get_global_rect().end.y)
	print("links end at ", low / k, " pt; version at ", h.menu_version.get_global_rect().position.y / k if h.menu_version else -1.0)
	var y: float = (low / k if low > 0.0 else dp.h - dp.b - 60.0) + 2.0
	y = minf(y, dp.h - dp.b - 44.0 - 4.0)
	var r := _r((dp.w - 160.0) / 2.0, y, 160, 44)
	_label("SETTINGS", 15, Kit.GOLD, r, "cinzel_bold", HORIZONTAL_ALIGNMENT_CENTER)
	taps.append(["SETTINGS (link)", 160.0, 44.0])


## B's way in: a gear-less pewter pill top right in the safe area, "Settings", 104 x 44.
func _corner_entry() -> void:
	_button("Settings", _r(dp.w - 16 - 104, dp.t + 8, 104, 44), "pill_pewter", false, Kit.BONE, 14.0)


# ---- A: one card with rows

func _mock_a(open: bool) -> void:
	_link_entry()
	if not open:
		return
	_dim()
	var w: float = minf(dp.w - 32.0, 380.0)
	var pad := Kit.PANEL_PAD
	var inner: float = w - 2.0 * pad.x
	var hh: float = pad.y + 30.0 + 8.0 + 2.0 * 66.0 + 3.0 * 52.0 + 12.0 + 44.0 + pad.y
	var x: float = (dp.w - w) / 2.0
	var y: float = (dp.h - hh) / 2.0
	_panel(_r(x, y, w, hh), "panel_pewter")
	var cy: float = y + pad.y
	_label("Settings", 22, Kit.GOLD, _r(x + pad.x, cy, inner, 30), "cinzel", HORIZONTAL_ALIGNMENT_CENTER, true)
	cy += 38.0
	for i in ROWS.size():
		if i > 0:
			_hair(x + pad.x, cy, inner)
		cy += _row(x + pad.x, cy, inner, ROWS[i], i < 2)
	cy += 12.0
	_button("Done", _r(x + pad.x + 30.0, cy, inner - 60.0, 44), "frame_gold", false, Kit.GOLD)


# ---- B: a full page with a header, back arrow and sections

func _mock_b(open: bool) -> void:
	_corner_entry()
	if not open:
		return
	var page := ColorRect.new()   # the pages' dark (the board's), over the room
	page.color = Color("120d10")
	page.size = ov.size
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(page)
	var top: float = dp.t
	# the header: back (a pewter pill with the arrow, 44 x 44), the title centered in gold leaf
	_button("‹", _r(16, top + 8, 44, 44), "pill_pewter", false, Kit.BONE, 22.0)
	_label("Settings", 22, Kit.GOLD, _r(76, top + 8, dp.w - 152, 44), "cinzel", HORIZONTAL_ALIGNMENT_CENTER, true)
	_hair(16, top + 60, dp.w - 32)
	var y: float = top + 76.0
	var x := 16.0
	var w: float = dp.w - 32.0
	var groups: Array = []
	for r in ROWS:
		if groups.is_empty() or groups[-1][0] != r[0]:
			groups.append([r[0], []])
		groups[-1][1].append(r)
	for g in groups:
		_label(g[0], 13, Kit.GOLD, _r(x + 4, y, w, 20), "cinzel_bold")
		y += 24.0
		var gh := 0.0
		for r in g[1]:
			gh += 66.0 if r[2] != "later" else 52.0
		gh += 4.0 * (g[1].size() - 1)
		_panel(_r(x, y, w, gh + 8.0), "inset_wood", Color(Kit.MUTED, 0.6), Kit.SLIM_STRIP)
		var ry: float = y + 4.0
		for j in g[1].size():
			if j > 0:
				_hair(x + 14, ry - 2.0, w - 28)
			ry += _row(x + 14, ry, w - 28, g[1][j], g[1][j][2] != "later") + 4.0
		y += gh + 8.0 + 16.0


# ---- C: a bottom sheet over the room

func _mock_c(open: bool) -> void:
	_link_entry()
	if not open:
		return
	_dim(0.45)
	var w: float = dp.w - 16.0
	var pad := Vector2(Kit.PANEL_PAD.x, 22.0)
	var inner: float = w - 2.0 * pad.x
	var hh: float = pad.y + 30.0 + 6.0 + 2.0 * 66.0 + 20.0 + 3.0 * 52.0 + 12.0 + 44.0 + pad.y
	var x := 8.0
	var y: float = dp.h - dp.b - hh
	_panel(_r(x, y, w, hh + dp.b), "panel_pewter")   # to the screen's foot: the sheet rises from there
	var cy: float = y + pad.y
	_label("Settings", 22, Kit.GOLD, _r(x + pad.x, cy, inner, 30), "cinzel", HORIZONTAL_ALIGNMENT_CENTER, true)
	cy += 36.0
	for i in 2:
		if i > 0:
			_hair(x + pad.x, cy, inner)
		cy += _row(x + pad.x, cy, inner, ROWS[i], true)
	_label("LATER", 13, Kit.GOLD, _r(x + pad.x, cy, inner, 20), "cinzel_bold")
	cy += 20.0
	for i in range(2, ROWS.size()):
		if i > 2:
			_hair(x + pad.x, cy, inner)
		cy += _row(x + pad.x, cy, inner, ROWS[i], false)
	cy += 12.0
	_button("Done", _r(x + pad.x + 30.0, cy, inner - 60.0, 44), "frame_gold", false, Kit.GOLD)

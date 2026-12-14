## Stage 11h, part 2: the fixes after 11h's pre-flight (build/main_screen/MAIN_SCREEN_STAGES.md, "After 11h's pre-flight").
## godot --headless --path . --script res://tests/stage11h_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("stage11h_test", [
		test_purgatory_tokens_fit,
		test_choosing_fits,
	])


## The devices of the pre-flight sweep: the SE and the three supported phones.
const SWEEP := ["se", "iphone", "iphone17", "iphone_max"]


## The pill's rim, read from the kit's rim picture (rim_tint.png: the pill's rim alone, the pills' shape): for each row of the
## picture, how many columns from each end the rim reaches (the end of its first run of opaque pixels), or -1 where the
## rim crosses the whole end (the top and bottom rim). A pill draws its ends at the button's height (Kit.Piece._three).
var rim_rows: Array = []


func _rim_rows() -> Array:
	if not rim_rows.is_empty():
		return rim_rows
	var img := Image.load_from_file(ProjectSettings.globalize_path(Kit.DIR + "rim_tint.png"))
	var cap := int(Kit.PILL_CAP)
	for y in img.get_height():
		var ends := []
		for side in [0, 1]:
			var reach := -1
			var started := false
			for i in cap:
				var x: int = i if side == 0 else img.get_width() - 1 - i
				var a: float = img.get_pixel(x, y).a
				if a > 0.5:
					started = true
				elif started:
					reach = i
					break
			if not started:
				reach = 0
			ends.append(reach)
		rim_rows.append(ends)
	return rim_rows


## A label's ink, global pixels: for each character, its box as the label lays it out (Label.get_character_bounds: the
## pen's place on its line, the line's top) and its glyph's outline (TextServer contours, no drawing needed), on the
## line's baseline (the line's top plus the font's ascent). Lines broken by hand or wrapped alike. line: only that line
## (0 first), -1 all.
func _ink(l: Label, line := -1) -> Rect2:
	var ts := TextServerManager.get_primary_interface()
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var rid: RID = f.get_rids()[0]
	var asc: float = f.get_ascent(fs)
	var at := Vector2(l.get_global_rect().position)
	var box := Rect2()
	var first := true
	var n := 0
	var top := -INF
	for i in l.text.length():
		var ch := l.text.unicode_at(i)
		var r: Rect2 = l.get_character_bounds(i)
		if ch == 10:
			continue
		if r.position.y > top + 0.5:
			if top > -INF:
				n += 1
			top = r.position.y
		if ch == 32 or (line >= 0 and n != line):
			continue
		var gi: int = ts.font_get_glyph_index(rid, fs, ch, 0)
		var c: Dictionary = ts.font_get_glyph_contours(rid, fs, gi)
		for pnt in c.get("points", PackedVector3Array()):
			var q := at + Vector2(r.position.x + pnt.x, r.position.y + asc + pnt.y)
			if first:
				box = Rect2(q, Vector2.ZERO)
				first = false
			else:
				box = box.expand(q)
	return box


## What of a label's words is not inside a pill token's rim: its ink (_ink) on each row of the rim picture it covers,
## against the rim's inner edge on that row at each end. "" when inside.
func _outside_rim(b: Button, l: Label) -> String:
	var rows := _rim_rows()
	var k: float = b.size.y / float(rows.size())
	var ink := _ink(l)
	var br: Rect2 = b.get_global_rect()
	if not ink.has_area():
		return "no ink measured"
	var left: float = ink.position.x - br.position.x
	var right: float = br.end.x - ink.end.x
	var r0: int = clampi(int(floor((ink.position.y - br.position.y) / k)), 0, rows.size() - 1)
	var r1: int = clampi(int(ceil((ink.end.y - br.position.y) / k)), 0, rows.size() - 1)
	for r in range(r0, r1 + 1):
		var e: Array = rows[r]
		if e[0] < 0 or e[1] < 0:
			return "row %d is all rim" % r
		if left < e[0] * k or right < e[1] * k:
			return "row %d: %.1f px in on the left, %.1f on the right; the rim reaches %.1f and %.1f" % [r, left, right, e[0] * k, e[1] * k]
	return ""


## The tightest clearance of a label's ink from the rim, pixels (for the check's words).
func _clear(b: Button, l: Label) -> float:
	var rows := _rim_rows()
	var k: float = b.size.y / float(rows.size())
	var ink := _ink(l)
	var br: Rect2 = b.get_global_rect()
	var m := INF
	for r in range(clampi(int(floor((ink.position.y - br.position.y) / k)), 0, rows.size() - 1), clampi(int(ceil((ink.end.y - br.position.y) / k)), 0, rows.size() - 1) + 1):
		m = minf(m, minf(ink.position.x - br.position.x - rows[r][0] * k, br.end.x - ink.end.x - rows[r][1] * k))
	return m


## Ben's card after 11h, "'Purgatory' (Rec.)": in Purgatory the off tokens read "Purgatory", same size, inside the rim
## ("IN PURGATORY" ran over the pewter rims on every phone, b20 to b23 of the sweep). At 4 players, Gluttony and Pride in
## Purgatory, before the escape roll and after one that fails: every off token's two lines are Cinzel Bold 13 (the name's
## size), and each line's ink is inside the pill's rim on every row it covers (_outside_rim); on the SE the Purgatory line.
func test_purgatory_tokens_fit() -> void:
	for dev in SWEEP:
		for sin in ["gluttony", "pride"]:
			var sins := [sin, "lust", "wrath", "envy"]
			await table_at(dev, 0, [4, 6, 5], sins, func():
				h.s.seats[0].purgatory = true
				h.s.seats[0].last_roll = [1, 2, 3])
			for when in ["before the roll", "after a failed roll"]:
				if when != "before the roll":
					tap("roll")
					await _game_wait(3.0)
				await process_frame
				var seen := []
				var ok := true
				var offs := 0
				for b in h.token_row.get_children():
					if not (b is Button) or not b.visible or str(b.get_meta("token", "")) != "off":
						continue
					offs += 1
					var ls: Array = b.find_children("*", "Label", true, false)
					var sizes := []
					for l in ls:
						sizes.append(l.get_theme_font_size("font_size"))
						var why := _outside_rim(b, l)
						if l == ls[-1]:
							seen.append("%s %s clears the rim by %.1f px" % [b.get_meta("key"), l.text, _clear(b, l)])
						if why != "":
							# the SE is not designed for (CLAUDE.md): there only the Purgatory line must fit; a name over the rim is
							# reported in the check's words (Superiority's, by 3 to 6 px, on every SE turn)
							seen.append("%s %s: %s%s" % [b.get_meta("key"), l.text, why, " (SE, reported)" if dev == "se" else ""])
							if dev != "se":
								ok = false
					# 0.38.0c (audit row 15): the second line is the token's price, not "Purgatory"
					ok = ok and ls.size() == 2 and sizes[0] == sizes[1] and ls[1].text != h.PURG_SUB and ls[1].text == h._cost_words(str(b.get_meta("key")))
					if ls.size() == 2 and ls[1].text == h.PURG_SUB:
						seen.append("%s says %s" % [b.get_meta("key"), ls[1].text])
				check("11h %s, %s in Purgatory, %s: %d off tokens keep their price line at their name’s size, inside the pill’s rim (%s)" % [dev, sin, when, offs, "; ".join(seen)],
					ok and offs >= 2)
	TableScreen.fake_device = ""


## The plain wood's shape (inset_wood.png, drawn by Kit.fill with Kit.INSET_MARGIN cut from every side): for each row of
## the picture, the first and last opaque column, or [-1, -1] where the row has none.
var wood_rows: Array = []


func _wood_rows() -> Array:
	if not wood_rows.is_empty():
		return wood_rows
	var img := Image.load_from_file(ProjectSettings.globalize_path(Kit.DIR + "inset_wood.png"))
	for y in img.get_height():
		var a := -1
		var b := -1
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				if a < 0:
					a = x
				b = x
		wood_rows.append([a, b])
	return wood_rows


## What of a label's ink, grown by m pixels on every side, is not on a plain-wood strip's wood (Kit.Piece._three with
## Kit.INSET_MARGIN: the picture's rows and columns less the margin, at the box's height; the ends kept, the middle
## stretched). "" when on it.
func _off_wood(box: Control, ink: Rect2, m: float) -> String:
	var rows := _wood_rows()
	var inner: float = Kit.INSET_MARGIN
	var tw: float = 814.0
	var k: float = box.size.y / (rows.size() - 2.0 * inner)
	var cap: float = minf(Kit.PILL_CAP, tw * 0.5)
	var br: Rect2 = box.get_global_rect()
	var g := ink.grow(m)
	for y in range(int(floor(g.position.y)), int(ceil(g.end.y)) + 1):
		var r: int = int(inner + (y - br.position.y) / k)
		if r < 0 or r >= rows.size() or rows[r][0] < 0:
			return "row %d (%.0f px down the strip) has no wood" % [r, y - br.position.y]
		# the left end: picture column c is drawn at (c - inner) * k from the box's left; the right end mirrored
		var lx: float = br.position.x + (rows[r][0] - inner) * k
		var rx: float = br.end.x - (tw - 1 - rows[r][1] - inner) * k
		if rows[r][0] >= cap:
			lx = br.position.x
		if g.position.x < lx or g.end.x > rx:
			return "row %d: the ink spans %.0f to %.0f px, the wood %.0f to %.0f" % [r, g.position.x - br.position.x, g.end.x - br.position.x, lx - br.position.x, rx - br.position.x]
	return ""


## The 11h sweep (c12_strike_choice, c22_deal_choice): "P2 is / choosing" wrapped to two lines in its plain-wood pill and
## the g's descender sat on the pill's foot. Its words now fit on one line, or on two lines clear of its edge: every
## line's ink 2 pt (CLEAR_PT) inside the wood on every row it covers. Strike's and Cut a Deal's choice at 4 players, and
## Strike's at 2 and 3, on the iPhone, iPhone 17 and Max; on the SE measured and reported.
const CLEAR_PT := 2.0


func test_choosing_fits() -> void:
	var cases := [["strike", ["gluttony", "lust", "wrath", "pride"], 2, "target1", 1],
		["strike", ["gluttony", "lust", "wrath"], 2, "target1", 1],
		["strike", ["gluttony", "wrath"], 1, "target0", 0],
		["deal", ["greed", "lust", "wrath", "pride"], 0, "target2", 2]]
	for dev in SWEEP:
		for c in cases:
			await table_at(dev, c[2], [6, 5, 4, 2, 1] if c[0] == "deal" else [6, 6, 5], c[1])
			tap("roll")
			tap(c[0])
			tap(c[3])
			await process_frame
			var box: Control = null
			for n in h.find_children("*", "PanelContainer", true, false):
				if n.is_visible_in_tree() and n.has_meta("strip") and str(n.get_meta("badge", "")).ends_with(" chooses"):
					box = n
			var l: Label = box.get_meta("label") if box != null else null
			var out := []
			var lines: int = l.get_line_count() if l != null else 0
			if l != null:
				for i in lines:
					var why := _off_wood(box, _ink(l, i), h.px(CLEAR_PT))
					if why != "":
						out.append("line %d: %s" % [i + 1, why])
			# the SE is not designed for (CLAUDE.md): its overlap is reported in the words, not failed
			check("11h %s, %s at %d players: “%s” is on %d line(s), its ink %s pt inside the wood (%s)" % [dev, c[0], c[1].size(), l.text.replace("\n", " / ") if l != null else "none", lines, CLEAR_PT, ("; ".join(out) + (" (SE, reported)" if dev == "se" else "")) if not out.is_empty() else "clear"],
				l != null and lines >= 1 and lines <= 2 and (out.is_empty() or dev == "se"))
	TableScreen.fake_device = ""

## Stage 11h, part 2: the fixes after 11h's pre-flight (build/main_screen/MAIN_SCREEN_STAGES.md, "After 11h's pre-flight").
## godot --headless --path . --script res://tests/stage11h_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("stage11h_test", [
		test_purgatory_tokens_fit,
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


## A one-line label's ink, global pixels: the outline of every glyph as shaped (TextServer contours, no drawing needed),
## the line centered in the label as Label draws it, its baseline at the label's top plus the line's ascent.
func _ink(l: Label) -> Rect2:
	var ts := TextServerManager.get_primary_interface()
	var line := TextLine.new()
	var fs: int = l.get_theme_font_size("font_size")
	line.add_string(l.text, l.get_theme_font("font"), fs)
	var lr: Rect2 = l.get_global_rect()
	var x0: float = lr.position.x + (lr.size.x - line.get_line_width()) * 0.5 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else lr.position.x
	var base: float = lr.position.y + line.get_line_ascent()
	var pen := 0.0
	var box := Rect2()
	var first := true
	for g in ts.shaped_text_get_glyphs(line.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		for pnt in c.get("points", PackedVector3Array()):
			var q := Vector2(x0 + pen + g.offset.x + pnt.x, base + g.offset.y + pnt.y)
			if first:
				box = Rect2(q, Vector2.ZERO)
				first = false
			else:
				box = box.expand(q)
		pen += g.advance * g.repeat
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
						if l.text == h.PURG_SUB:
							seen.append("%s %s clears the rim by %.1f px" % [b.get_meta("key"), l.text, _clear(b, l)])
						if why != "":
							# the SE is not designed for (CLAUDE.md): there only the Purgatory line must fit; a name over the rim is
							# reported in the check's words (Superiority's, by 3 to 6 px, on every SE turn)
							seen.append("%s %s: %s%s" % [b.get_meta("key"), l.text, why, " (SE, reported)" if dev == "se" and l.text != h.PURG_SUB else ""])
							if dev != "se" or l.text == h.PURG_SUB:
								ok = false
					ok = ok and ls.size() == 2 and sizes[0] == sizes[1] and ls[1].text == h.PURG_SUB
					if ls.size() == 2 and ls[1].text != h.PURG_SUB:
						seen.append("%s says %s" % [b.get_meta("key"), ls[1].text])
				check("11h %s, %s in Purgatory, %s: %d off tokens say Purgatory at their name's size, inside the pill's rim (%s)" % [dev, sin, when, offs, "; ".join(seen)],
					ok and offs >= 2)
	TableScreen.fake_device = ""

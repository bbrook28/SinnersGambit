## Two looks Ben chose on 2027-01-02: the win table's names are all one size ("All the same size (Recommended)"), and two
## lines of one sentence in the sideways ability box stand at half the gap of the others ("A little closer (Recommended)").
## godot --headless --path . --script res://tests/names_lines_test.gd
extends "res://tests/table_base.gd"

const DEVS := ["iphone_side", "iphone_max_side", "duo_folded_side", "iphone", "duo_folded", "ipad"]


func _initialize() -> void:
	await run("names_lines_test", [test_names, test_lines])
	TableScreen.fake_device = ""


func test_names() -> void:
	var small := 0
	for dev in DEVS:
		await table_at(dev, 1, [6, 6, 5, 4], ["wrath", "gluttony", "lust", "pride"])
		h.s.seats[1].points = 1040
		h.s.winner = 1
		h.s.phase = Rules.OVER
		h._refresh()
		await frames()
		var sizes := []
		for l in h.find_children("*", "Label", true, false):
			if l.is_visible_in_tree() and l.has_meta("name_max_px") and l.text.contains(" · "):
				sizes.append(l.get_theme_font_size("font_size"))
		check("%s: the four names on the win page are one size (%s)" % [dev, str(sizes)], sizes.size() == 4 and sizes.min() == sizes.max())
		if not sizes.is_empty() and sizes.max() < h.fpx(16):
			small += 1
	check("a long name is small on one of them at least, so this looks at it (%d)" % small, small > 0)


func test_lines() -> void:
	var seen := 0
	for dev in ["iphone_side", "iphone_max_side", "duo_folded_side"]:
		for sin in TableScreen.Sins.INFO:
			var sins: Array = [sin] + ["wrath", "gluttony", "lust", "pride"].filter(func(k): return k != sin).slice(0, 3)
			await table_at(dev, 0, [4, 5, 6], sins)
			var box: Array = h.side_panel.find_children("*", "Label", true, false)
			h.pt_on = true   # the font sizes of the page, as when the box is built
			var lines: Array = h._box_lines(sin, h.lay.side_box.size.x - 24.0, h._price_words)
			h.pt_on = false
			var gaps := []   # [the gap over the line, is it the same sentence's next line]
			var foot := 0.0
			for i in box.size():
				var fs: int = box[i].get_theme_font_size("font_size")
				var ink: Vector2 = h._ink_v(box[i].text, lines[i][1], fs)
				var base: float = box[i].position.y + box[i].get_theme_font("font").get_ascent(fs)
				if i > 0:
					gaps.append([(base - ink.x - foot) / h.pt_k, lines[i][3] == "same"])
				foot = base + ink.y
			var g: float = h.out_gaps["ability box"]
			for p in gaps:
				seen += 1 if p[1] else 0
			check("%s, %s: a sentence's second line at half the gap, %.1f, the rest at it (%s)" % [dev, sin, g, str(gaps)],
				box.size() == lines.size() and gaps.all(func(p): return absf(p[0] - g * (0.5 if p[1] else 1.0)) < 0.5))
	check("some sentence takes two lines (%d)" % seen, seen > 0)

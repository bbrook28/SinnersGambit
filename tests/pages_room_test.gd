## #117: room between the lines on the pages outside the match, at every test device (Ben's card "Pages outside the match
## (Recommended)", 2026-12-24): the match log, the pass page's SINCE YOUR LAST TURN, a Sin card's and the pick page's
## ability panels, and the Settings rows have about 12 points from letters to letters. Measured from the drawn letters.
## godot --headless --path . --script res://tests/pages_room_test.gd [-- devs=iphone,ipad]
extends "res://tests/table_base.gd"

const ROOM := 12.0
const LESS := 0.7   # what whole pixels take
var devs: Array = TableScreen.DEVICES.keys()
var dev := ""
var seen := {}


func _initialize() -> void:
	var name := "pages_room_test"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("devs="):
			devs = Array(a.substr(5).split(","))
			name += "_" + devs[0]
	await run(name, [test_pages])


func test_pages() -> void:
	for d in devs:
		dev = d
		seen = {}
		await pb_pages(d)
		for what in ["match log", "news", "ability", "settings"]:
			check("%s: the %s rows were measured (%d)" % [d, what, seen.get(what, 0)], seen.get(what, 0) > 0)


## The top and the foot of a text's drawn letters, points.
func room_ink(c: Control) -> Vector2:
	var rich: bool = c is RichTextLabel
	var f: Font = c.get_theme_font("normal_font" if rich else "font")
	var fs: int = c.get_theme_font_size("normal_font_size" if rich else "font_size")
	var ink: Vector2 = h._ink_rows(f, fs, c.get_parsed_text() if rich else c.text)
	var n: int = c.get_line_count()
	var lh: float = c.get_content_height() if rich else (f.get_height(fs) * n + (n - 1) * c.get_theme_constant("line_spacing"))
	var top: float = c.get_global_rect().position.y
	if not rich and c.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		top += (c.size.y - lh) / 2.0
	return Vector2(top + ink.x, top + lh * float(n - 1) / n + ink.y) / h.pt_k


func room_texts(at: Node) -> Array:
	var out := []
	for c in at.find_children("*", "", true, false):
		if (c is Label or c is RichTextLabel) and c.is_visible_in_tree() and c.modulate.a > 0.05:
			if str(c.get_parsed_text() if c is RichTextLabel else c.text).strip_edges() != "":
				out.append(c)
	return out


## Rows of texts, top to bottom: from each to the next one under it.
func room_rows(what: String, rows: Array) -> void:
	for i in rows.size() - 1:
		var gap: float = room_ink(rows[i + 1]).x - room_ink(rows[i]).y
		seen[what] = seen.get(what, 0) + 1
		if gap < ROOM - LESS:
			check("%s, %s: %.1f points from \u201c%s\u201d to the line under it (at least %.0f)" % [dev, what, gap, str(rows[i].text).left(30), ROOM], false)


func pb_at(page: String) -> void:
	await frames(2)
	match page:
		"match log":
			for pc in h.log_list.get_children():
				if pc is PanelContainer:
					room_rows("match log", room_texts(pc).filter(func(t): return t.horizontal_alignment != HORIZONTAL_ALIGNMENT_RIGHT))
		"pass page, three lines of news":
			for pc in h.find_children("*", "PanelContainer", true, false):
				if pc.has_meta("pass_news") and pc.is_visible_in_tree():
					var t: Array = room_texts(pc).filter(func(x): return x.text != "\u25CF")
					room_rows("news", t.slice(0, 2))
		"Sin card", "Sin pick, the rules sheet":
			for pc in h.find_children("*", "PanelContainer", true, false):
				if pc.has_meta("ability_panel") and pc.is_visible_in_tree():
					room_rows("ability", room_texts(pc).filter(func(x): return not x.has_meta("cost_badge") and not x.has_meta("dimmer_line")))   # the dimmer line sits right under the main words (Ben's card "Close the gap (Recommended)", 2026-12-29)
		"Settings":
			var t: Array = room_texts(h.settings_sheet)
			for name in ["Reduce motion", "Show tips again"]:
				for i in t.size() - 1:
					if t[i] is Label and t[i].text == name:
						room_rows("settings", [t[i], t[i + 1]])

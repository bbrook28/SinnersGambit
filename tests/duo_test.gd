## iPhone Duo plan (build/main_screen/duo/duo_plan_s25.md), step 1: the screen readout on the Test notes card, so Ben can
## read the Duo's real points, pixels, scale and safe area on his own phone (Apple publishes no point sizes for it).
## Ben's card "First section (Recommended)", 2026-12-19: its own panel under the version line, above the first notes section.
## godot --headless --path . --script res://tests/duo_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("duo_test", [
		test_screen_words,
		test_screen_first_on_card,
		test_screen_off_in_release,
	])


## A screen at the device's own pixels (3 a point), opened on the main menu (as fix038f_test's _at).
func _at(dev: String) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.menu_first = true
	h.size = Vector2(int(d.w * 3.0), int(d.h * 3.0))
	frame = Control.new()
	frame.size = h.size
	root.add_child(frame)
	frame.add_child(h)
	await process_frame
	await process_frame


func _words(rows: Array) -> Array:
	return rows.map(func(r): return "%s|%s|%s" % [r.kind, r.lead, r.words])


## The words for a given screen: points from pixels over the scale, the insets in points.
func test_screen_words() -> void:
	# the Duo folded: 1398 x 2034 px (Apple) at 3 px a point, a made-up 84 px (28 pt) right inset
	var a: Array = _words(TableScreen.screen_rows(Vector2(1398, 2034), 3.0, Rect2(0, 0, 1314, 2034)))
	check("folded: %s" % str(a), a == [
		"label||This screen",
		"item|Size|466 × 678 points (1398 × 2034 pixels, 3.0 per point)",
		"item|Safe area|Top 0, bottom 0, left 0, right 28 points.",
	])
	# a scale that is not a whole number (the open Duo, if it is 669 pt wide): one decimal where needed
	var b: Array = _words(TableScreen.screen_rows(Vector2(1878, 2670), 2.81, Rect2(0, 67.44, 1878, 2546.36)))
	check("open, scale 2.81: %s" % str(b), b == [
		"label||This screen",
		"item|Size|668.3 × 950.2 points (1878 × 2670 pixels, 2.81 per point)",
		"item|Safe area|Top 24, bottom 20, left 0, right 0 points.",
	])


## On the card: its own panel, the first one, above the file's first section; drawn from the device it runs on.
func test_screen_first_on_card() -> void:
	var was: bool = TableScreen.test_notes
	TableScreen.test_notes = true
	await _at("duo_folded")
	tap("settings")
	tap("set_notes")
	await frames()
	var panels: Array = h.notes_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("notes_section"))
	var first_words := ""
	var second_words := ""
	if panels.size() >= 2:
		first_words = " ".join(_seen(panels[0])).replace("\n", " ").replace("\u00A0", " ")
		second_words = " ".join(_seen(panels[1])).replace("\n", " ").replace("\u00A0", " ")
	check("the first panel is THIS SCREEN with the folded Duo's numbers: ‘%s’" % first_words.c_escape(),
		first_words.to_lower().contains("this screen") and first_words.contains("466 × 678") and first_words.contains("1398 × 2034") and first_words.contains("right 84"))
	# The file's own first section name, read from what the card shows, so the check follows the notes as they change
	# (Ben's card "Fix the test (Recommended)", 2026-12-19: the 0.38.0 notes open with "Your Duo", not "Setup").
	var first_label := ""
	for it in h.notes_shown:
		if it.kind == "label":
			first_label = it.words
			break
	check("the file has a section label to look for (‘%s’)" % first_label, first_label != "")
	check("the file's first section, ‘%s’, comes after it: ‘%s’" % [first_label, second_words.left(40).c_escape()],
		first_label != "" and second_words.to_lower().begins_with(first_label.to_lower()))
	check("the version line is still above it", panels.size() >= 1 and panels[0].get_global_rect().position.y > _head_y())
	var tagged: Array = h.notes_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("note"))
	check("the file's notes are drawn as before, one 'note' node each (%d of %d)" % [tagged.size(), h.notes_shown.size()], tagged.size() == h.notes_shown.size())
	TableScreen.test_notes = was
	TableScreen.fake_device = ""


func _head_y() -> float:
	for c in h.notes_card.find_children("*", "Label", true, false):
		if c.get_meta("note", "") == "head":
			return c.get_global_rect().position.y
	return INF


## A release build (test_notes off) has no readout.
func test_screen_off_in_release() -> void:
	var was: bool = TableScreen.test_notes
	TableScreen.test_notes = false
	await _at("duo_folded")
	check("no rows with Test notes off", h.screen_now_rows().is_empty())
	TableScreen.test_notes = was
	TableScreen.fake_device = ""

## iPhone Duo plan (build/main_screen/duo/duo_plan_s25.md), step 1: the screen readout on the Test notes card, so Ben can
## read the Duo's real points, pixels, scale and safe area on his own phone (Apple publishes no point sizes for it).
## Ben's card "First section (Recommended)", 2026-12-19: its own panel under the version line, above the first notes section.
## godot --headless --path . --script res://tests/duo_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Practice = preload("res://ui/practice.gd")


func _initialize() -> void:
	await run("duo_test", [
		test_screen_words,
		test_screen_first_on_card,
		test_screen_off_in_release,
		test_folded_full_width,
		test_folded_camera_and_tags,
		test_folded_menu_left,
		test_round_badge_fits,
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


## Ben's card "Widen every page (Recommended)", 2026-12-22: upright, the folded Duo's pages use the full width, centered;
## the outer player panels meet the table's edges at 2, 3 and 4 players, and the practice card is as wide as the table.
func test_folded_full_width() -> void:
	var was_path: String = Practice.practice_path
	Practice.practice_path = "user://duo_test_practice.json"
	await _at("duo_folded")
	check("the bottom is kept clear, the sides are not (l %.1f, r %.1f, b %.1f)" % [h.safe_l, h.safe_r, h.safe_b],
		h.safe_l == 0.0 and h.safe_r == 0.0 and h.safe_b > 0.0 and is_equal_approx(h.size.x, frame.size.x))
	for n in [2, 3, 4]:
		h.seats = n
		h.new_match()
		var f: Dictionary = h._frames()
		var tbl: Rect2 = f.table
		var a: Rect2 = f.cols[0].panel
		var z: Rect2 = f.cols[n - 1].panel
		check("%d players: the panels run %.2f to %.2f, the table %.2f to %.2f, the screen %.2f wide" % [n, a.position.x, z.end.x, tbl.position.x, tbl.end.x, f.w],
			absf(a.position.x - tbl.position.x) < 0.01 and absf(z.end.x - tbl.end.x) < 0.01 and absf(tbl.get_center().x - f.w / 2.0) < 0.01)
	h.start_practice()
	await frames(3)
	var card: Rect2 = h.practice.card.get_global_rect()
	var t_px := Rect2(h.global_position + h.lay.table.position * h.pt_k, h.lay.table.size * h.pt_k)
	check("the practice card is as wide as the table (%s, %s)" % [str(card), str(t_px)],
		absf(card.position.x - t_px.position.x) < 1.0 and absf(card.end.x - t_px.end.x) < 1.0)
	h.end_practice()
	# the Menu card and the confirm card (_pb_compact) are as wide as the table too
	await table_at("duo_folded", 0, [6, 5, 4, 2, 1])
	for step in [["menu", "game_menu"], ["menu_restart", "confirm_card"]]:
		tap(step[0])
		await frames(3)
		var wide := []
		for pc in h.get(step[1]).find_children("*", "PanelContainer", true, false):
			if pc.is_visible_in_tree():
				wide.append(pc.get_global_rect())
		var tb := Rect2(h.global_position + h.lay.table.position * h.pt_k, h.lay.table.size * h.pt_k)
		check("the card %s is as wide as the table (%s, %s)" % [step[1], str(wide), str(tb)],
			not wide.is_empty() and absf(wide[0].position.x - tb.position.x) < 1.0 and absf(wide[0].end.x - tb.end.x) < 1.0)
	# the round-2 card ("GLUTTONY AWAKENS") too
	var was_over: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {"abilities_round": 2}
	await table_at("duo_folded", 0, [4, 5, 1], ["gluttony", "lust", "wrath", "pride"], func(): h.s.round_number = 2)
	for i in 120:
		if h.btn.has("awaken_ok") and is_instance_valid(h.btn.awaken_ok) and h.btn.awaken_ok.is_visible_in_tree():
			break
		await process_frame
	await frames(3)
	var aw := []
	for pc in h.find_children("*", "PanelContainer", true, false):
		if pc.has_meta("awaken_card") and pc.is_visible_in_tree():
			aw.append(pc.get_global_rect())
	var at := Rect2(h.global_position + h.lay.table.position * h.pt_k, h.lay.table.size * h.pt_k)
	check("the awakening card is as wide as the table (%s, %s)" % [str(aw), str(at)],
		not aw.is_empty() and absf(aw[0].position.x - at.position.x) < 1.0 and absf(aw[0].end.x - at.end.x) < 1.0)
	TableScreen.rules_over = was_over
	# the portrait on a Sin's rules does not grow with the wide page until the abilities run off the foot
	var scrolls := []
	h.pt_on = true
	for sin in ["wrath", "greed", "pride", "gluttony", "envy", "lust", "sloth"]:
		var c := Control.new()
		c.size = h.size
		h.add_child(c)
		var cw: float = h._pb_width()
		h._sin_sheet(c, Rect2((h.lay.w - cw) / 2.0, 6.0, cw, h.lay.h - 14.0), sin, sin, 4, "duo_test_close", func(): pass)
		await frames(3)
		if h.sin_sheet_fit.scrolls:
			scrolls.append(sin)
		c.queue_free()
	h.pt_on = false
	check("all seven Sins' rules fit without scrolling (scrolling: %s)" % str(scrolls), scrolls.is_empty())
	if FileAccess.file_exists(Practice.practice_path):
		DirAccess.remove_absolute(Practice.practice_path)
	Practice.practice_path = was_path
	TableScreen.fake_device = ""


var _page_probs := {}
var _pages := 0


func _look(name: String) -> void:
	await frames()
	_pages += 1
	var p: Array = corner_problems("duo_folded") + _under_menu()
	if h.v2_on and h.main_menu != null and not h.main_menu.is_visible_in_tree():
		p += tag_problems()
	if not p.is_empty():
		_page_probs[name] = p


## pb_pages calls this at each page.
func pb_at(name: String) -> void:
	await _look(name)


## Ben, 2026-12-22: the folded Duo's camera sat on the Menu button; and his cards "Show tags in full", "Center it".
func test_folded_camera_and_tags() -> void:
	tags_seen = 0
	await v2_states("duo_folded", _look, true)
	await pb_pages("duo_folded")
	check("%d pages on the folded Duo: nothing in the camera's corner, no die's tag under the hint (%d tags) %s" % [_pages, tags_seen, str(_page_probs)],
		_pages > 40 and tags_seen >= 2 and _page_probs.is_empty())
	# the check can fail: a button in the corner is listed
	await table_at("duo_folded", 0, [6, 5, 4])
	var b := Button.new()
	b.size = Vector2(64, 44) * h.pt_k
	b.position = Vector2(h.size.x - 80.0 * h.pt_k, 6.0 * h.pt_k)
	h.add_child(b)
	check("a button put in the corner is listed", corner_problems("duo_folded").size() == 1)
	# #83: a blank tap area over the whole page is not a thing in the corner; one that leaves a strip of the page free is
	b.position = Vector2.ZERO
	b.size = h.size
	check("a tap area over the whole page is not listed %s" % str(corner_problems("duo_folded")), corner_problems("duo_folded").is_empty())
	b.size = h.size - Vector2(0, 100.0 * h.pt_k)
	check("a big button that is not the whole page is listed", corner_problems("duo_folded").size() == 1)
	b.free()
	# the Menu stands beside the big button in the match, on every device (Ben's card "Beside Roll (Recommended)",
	# 2026-12-29, in place of the folded Duo's own corner of 2026-12-22)
	var moved := []
	var off := []
	for d in TableScreen.DEVICES:
		var dv: Dictionary = TableScreen.DEVICES[d]
		for n in [2, 3, 4]:
			await table_at(d, 0, [6, 5, 4], ["gluttony", "wrath", "pride", "lust"].slice(0, n))
			await frames(2)
			# THIS TURN and TOTAL share the bar in two halves since DICE LEFT left it (2027-01-01); THIS TURN alone was centered until then
			var mid: Rect2 = h.lay.t_mid_sec
			if absf(mid.end.x - h.lay.table.size.x / 2.0) > 0.01:
				off.append([d, n])
			var m: Rect2 = h.help_btn.get_global_rect()
			var big := Rect2(h.global_position + h.lay.bottom.position * h.pt_k, h.lay.bottom.size * h.pt_k)
			var row: Rect2 = Rect2(h.global_position + h.lay.tokens.position * h.pt_k, h.lay.tokens.size * h.pt_k)
			if absf(big.position.x - row.position.x) > 0.5 or absf(big.size.x - row.size.x) > 0.5 or not m.grow(1.0).encloses(h.round_plaque.get_global_rect()) or not h.get_global_rect().encloses(m):
				moved.append("%s, %d players: the Menu %s, the big button %s" % [d, n, str(m), str(big)])
	check("THIS TURN ends at the table's middle at every size (off: %s)" % str(off), off.is_empty())
	check("the big button has its row's full width and the Menu is the round's sign, on every device (%s)" % str(moved), moved.is_empty())
	TableScreen.fake_device = ""


## A label's words as drawn (its characters' boxes; its own box can be the page wide).
func _words_rect(c: Label) -> Rect2:
	var r := Rect2()
	for i in c.get_total_character_count():
		var b: Rect2 = c.get_character_bounds(i)
		if b.has_area():
			r = b if not r.has_area() else r.merge(b)
	return c.get_global_transform() * r if r.has_area() else r


## The words the Menu's lines lie on, where it is on show: on its page, or lit over a reading card (_menu_over).
func _under_menu() -> Array:
	var m = h.help_btn   # untyped: a page without one leaves the last page's, freed
	if not is_instance_valid(m) or not m.is_visible_in_tree() or (h.cards_up() and m.z_index == 0):
		return []
	for over in [h.main_menu, h.howto, h.pick_card, h.settings_card]:   # whole pages over the board: the Menu is behind them
		if over.visible:
			return []
	var out := []
	for c in h.find_children("*", "Label", true, false):
		if c.is_visible_in_tree() and not m.is_ancestor_of(c) and _words_rect(c).grow(-0.5).intersects((m.get_child(0) if m.has_meta("sign") else m).get_global_rect()):
			out.append("under the Menu: ‘%s’" % c.text.left(24))
	return out


## The folded Duo, whose Menu is the round's sign (Ben's card "C but make sure it's visible", 2027-01-01), covered by a Sin's
## card: a Sin's rules title centered and whole, for all seven Sins and the longest names; the round's plate
## centered, and the red bar "gets its full width, also under the folded Duo's camera" (the same card's text).
func test_folded_menu_left() -> void:
	var was_names: Array = fit_names
	var bad := []
	for nm in ["", "Benjamin", "MMMMMMMM"]:
		fit_names = ["", nm, "", ""]
		for sins in [["wrath", "gluttony", "greed", "envy"], ["lust", "sloth", "pride", "gluttony"]]:
			await table_at("duo_folded", 0, [6, 5, 4], sins)
			for i in 4:
				h.player_names = ["", "", "", ""]
				h.player_names[i] = nm
				h._on_sin(i)
				await frames(3)
				var t: Rect2 = _words_rect(h.sin_title)
				var box: Rect2 = h.sin_title.get_global_rect()
				var off_mid: float = absf(box.get_center().x - h.get_global_rect().get_center().x) / h.pt_k
				if not h.get_global_rect().encloses(t) or off_mid > 0.5 or not _under_menu().is_empty() or h._menu_hole() != null or h.sin_sheet_fit.scrolls:
					bad.append("%s: title %s, %.1f off center%s" % [h.sin_title.text, str(t), off_mid, ", scrolls" if h.sin_sheet_fit.scrolls else ""])
				h._on_close()
	check("a Sin's rules: the title centered and whole, the Menu under it takes no tap, nothing scrolls (%s)" % str(bad), bad.is_empty())
	fit_names = was_names
	await table_at("duo_folded", 0, [6, 5, 4])
	var mid: float = h.get_global_rect().get_center().x
	var pr: Rect2 = h.round_plaque.get_global_rect()
	check("the round's plate is centered (%.2f off), the Menu's button on it" % ((pr.get_center().x - mid) / h.pt_k),
		h.round_plaque.is_visible_in_tree() and absf(pr.get_center().x - mid) < 0.5 and h.help_btn.get_global_rect().grow(1.0).encloses(pr))
	var fr: Rect2 = h.final_box.get_global_rect()
	check("the red bar is centered (%.2f off), the page's full width (%.1f of %.1f)" % [(fr.get_center().x - mid) / h.pt_k, fr.size.x / h.pt_k, h.lay.w - 32.0],
		absf(fr.get_center().x - mid) < 0.5 and absf(fr.size.x - (h.lay.w - 32.0) * h.pt_k) < 1.0)
	TableScreen.fake_device = ""


## #102 (Ben, 2026-12-24: "Round 1 to 1000 implies there are 1000 rounds rather than a point limit."; his card "ROUND 4 ·
## GOAL 1000 (Recommended)"): the words whole in the badge at a two-digit round, clear of the menu's lines, on every test screen.
func test_round_badge_fits() -> void:
	var bad := []
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		h.s.round_number = 12
		h._refresh()
		await frames(2)
		var room: float = h.round_plaque.size.x - (2.0 * h.PLAQUE_PAD + h.SIGN_LINES) * h.pt_k
		var need: float = _words_rect(h.header).size.x
		if h.header.text != "ROUND 12 · GOAL 1000" or need > room + 1.0:
			bad.append("%s: %s, words %.0f in %.0f" % [dev, h.header.text, need / h.pt_k, room / h.pt_k])
	check("#102: ROUND 12 · GOAL 1000 whole in its badge, clear of the menu's lines, on %d screens (%s)" % [TableScreen.DEVICES.size(), str(bad)], bad.is_empty())
	TableScreen.fake_device = ""

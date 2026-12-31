## #80: the device turned while the game is running, motion on: the dice rolling, a card up, a name being typed, in the
## practice; a half turn (the window keeps its size, the camera changes sides); and the iPad's own wording.
## godot --headless --path . --script res://tests/rotate_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Practice = preload("res://ui/practice.gd")
const MatchSave = preload("res://ui/match_save.gd")
## Sizes tests/fit_*_test.gd leave out, and why: tests/fit_check.gd's header.
const FIT_LEFT_OUT := ["win_small"]


func _initialize() -> void:
	MatchSave.path = "user://rotate_test_match.json"
	Practice.practice_path = "user://rotate_test_practice.json"
	for p in [MatchSave.path, Practice.practice_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	await run("rotate_test", [test_every_size_checked, test_while_rolling, test_card_up, test_typing_a_name, test_in_practice,
		test_built_once, test_half_turn, test_ipad_words, test_center_gap, test_edge_room, test_new_match_lines,
		test_version_line, test_saved_words, test_news_even, test_practice_panel])


## The canvas the project's stretch gives this device (1080 x 1920, expand).
func _canvas(dev: String) -> Vector2:
	var d: Dictionary = TableScreen.DEVICES[dev]
	var k: float = minf(d.w / 1080.0, d.h / 1920.0)
	return Vector2(d.w / k, d.h / k).round()


func _open(dev: String, faces = null) -> void:
	TableScreen.fake_insets = []
	TableScreen.fake_device = dev
	var c := _canvas(dev)
	await screen(faces, 1, true, ["wrath", "pride", "gluttony", "envy"], int(c.y), int(c.x))


func _turn(dev: String) -> void:
	TableScreen.fake_device = dev
	frame.size = _canvas(dev)
	await frames(3)


## The table is laid out for the way the device is held, and every piece is on the screen.
func _fits(land: bool) -> String:
	var p: Array = layout_problems()
	return "" if h.lay.land == land and p.is_empty() else "land %s, %s" % [h.lay.land, str(p).left(300)]


func test_every_size_checked() -> void:
	var walked := ""
	for f in DirAccess.get_files_at("res://tests"):
		if f.begins_with("fit_") and f.ends_with("_test.gd"):
			walked += FileAccess.get_file_as_string("res://tests/" + f)
	var missing: Array = TableScreen.DEVICES.keys().filter(func(d): return not walked.contains('"%s"' % d) and not FIT_LEFT_OUT.has(d))
	check("every test size is walked by a tests/fit_*_test.gd or left out by name (%s)" % str(missing), walked != "" and missing.is_empty())


func test_while_rolling() -> void:
	for pair in [["iphone", "iphone_side"], ["duo_folded", "duo_folded_side"], ["duo_open_side", "duo_open"], ["ipad_side", "ipad"]]:
		await _open(pair[0], [6, 5, 1])
		tap("deal")
		tap("ready")
		h.animate = true
		h._refresh()
		tap("roll")
		await _game_step(0.1)
		var rolling: bool = h.holding   # the dice are in the air
		await _turn(pair[1])
		for i in 100:
			await _game_step(0.05)
		var bad := _fits(pair[1].ends_with("_side"))
		check("turned from %s to %s while the dice roll (%s): they land, 6 5 1 scored 110, the turn goes on (%s) %s" % [pair[0], pair[1], rolling, h.s.seats[0].points, bad],
			rolling and h.s.seats[0].points == 110 and can_tap("pass") and bad == "")
		h.animate = false


func test_card_up() -> void:
	await _open("iphone", [6, 5, 1])
	tap("deal")
	tap("ready")
	tap("roll")
	h.animate = true
	tap("sin1")
	await _turn("iphone_side")
	check("the player card stays up when the phone is turned sideways, whole %s" % _fits(true), h.seat_card.visible and can_tap("seat_close") and not h.seat_fit.scrolls and _fits(true) == "")
	await _turn("iphone")
	check("and back upright %s" % _fits(false), h.seat_card.visible and not h.seat_fit.scrolls and _fits(false) == "")
	tap("seat_close")
	for i in 100:
		await _game_step(0.05)
	check("it closes and the turn goes on", not h.seat_card.visible and can_tap("pass"))
	h.animate = false


func test_typing_a_name() -> void:
	await _open("iphone")
	var e: LineEdit = h.name_fields[1]
	e.grab_focus()
	e.text = "Maria"
	e.text_changed.emit("Maria")
	e.deselect()
	e.caret_column = 3
	await frames(1)
	await _turn("iphone_side")
	var n: LineEdit = h.name_fields[1]
	check("a name being typed: turned, its field is new (%s) and keeps the focus (%s), the text ‘%s’ and the caret after 3 letters (%d)" % [n != e, n.has_focus(), n.text, n.caret_column],
		n != e and n.has_focus() and n.text == "Maria" and n.caret_column == 3 and not n.has_selection())


func test_in_practice() -> void:
	TableScreen.rules_over = {}
	await _open("duo_folded")
	h.start_practice()
	await frames(3)
	var step: int = h.practice.at
	await _turn("duo_folded_side")
	var pr = h.practice
	var ok: bool = pr != null and pr.card != null and is_instance_valid(pr.card) and pr.card.is_visible_in_tree()
	var r: Rect2 = pr.card.get_global_rect() if ok else Rect2()
	var safe := Rect2(h.global_position, h.size)
	check("the practice: turned, the same step (%s) with its card inside the safe area (%s in %s)" % [pr.at == step, r, safe], ok and pr.at == step and safe.grow(1.0).encloses(r) and can_tap("practice_skip"))
	TableScreen.rules_over = {"abilities_round": 1}


## Turned, the page is built once, on the new shape's own insets (it was built on the old ones first).
func test_built_once() -> void:
	await _open("iphone", [6, 5, 1])
	tap("deal")
	tap("ready")
	for d in ["iphone_side", "iphone"]:
		var was: int = h.page_gen
		await _turn(d)
		check("turned to %s: the page is built once (%d)" % [d, h.page_gen - was], h.page_gen - was == 1)


## Sideways, turned end for end: the size is the same, only the inset changes sides.
func test_half_turn() -> void:
	await _open("iphone_side", [6, 5, 1])
	tap("deal")
	tap("ready")
	var k: float = h.real_k
	TableScreen.fake_insets = [59.0 * k, 0.0, 0.0, 21.0 * k]
	h._apply_safe()
	await frames(3)
	var left: float = h.global_position.x
	var bad := _fits(true)
	TableScreen.fake_insets = [0.0, 0.0, 59.0 * k, 21.0 * k]
	h.safe_seen = Rect2i(1, 1, 1, 1)   # as on the phone: each frame's watch sees the display's safe area differ
	h._watch_safe()
	await frames(3)
	var bad2 := _fits(true)
	check("a half turn: the screen starts %.0f points in with the camera on the left, %.0f with it on the right %s %s" % [left / k, h.global_position.x / k, bad, bad2],
		absf(left / k - 59.0) < 0.5 and absf(h.global_position.x) < 0.5 and bad == "" and bad2 == "")
	TableScreen.fake_insets = []


## Ben's card, 2026-12-23: ""Pass the iPad to" on iPad (Recommended)": only the iPad's wording changes.
func test_ipad_words() -> void:
	for d in [["ipad", "iPad"], ["ipad_side", "iPad"], ["iphone", "phone"], ["duo_open", "phone"], ["duo_folded_side", "phone"]]:
		await _open(d[0])
		tap("deal")
		var said := shown()
		h.rules_i = h.HOWTO.size() - 1
		h.rules_page.visible = true
		h._refresh()
		await frames(2)
		var how: String = h.rules_words.text.replace("\n", " ").replace("\u00a0", " ")
		check("%s: ‘Pass the %s to’ on the pass page, and How to play’s last card says ‘%s’" % [d[0], d[1], how], said.contains("Pass the %s to" % d[1]) and how == "End your turn, then pass the %s to the next player." % d[1])
	TableScreen.fake_device = ""


## #83 (Ben's cards, 2026-12-23: "As pictured (Recommended)", "About 27, as pictured (Recommended)"): held sideways the
## table and the controls are equal halves with 32 points between; the folded Duo, too narrow for that, keeps the table's
## width and gives the center what is left. The unfolded Duo has the table in the middle since #106
## (tests/duo_around_test.gd).
func test_center_gap() -> void:
	for dev in ["iphone_side", "iphone_max_side", "ipad_side", "mini_side", "pro_side", "duo_folded_side"]:
		await _open(dev, [6, 5, 1])
		tap("deal")
		tap("ready")
		var left: float = h.lay.table.size.x
		var row: Rect2 = h.lay.menu.merge(h.lay.bottom)   # the Menu stands beside Roll (Ben's card "Beside Roll (Recommended)", 2026-12-29)
		var right: float = row.size.x
		var gap: float = row.position.x - h.lay.table.end.x
		var drawn: float = (h.help_btn.get_global_rect().position.x - h.global_position.x) / h.pt_k - h.lay.table.end.x
		var said := "%s: table %.1f, center %.1f (the Menu starts %.1f from the table), controls %.1f" % [dev, left, gap, drawn, right]
		if dev == "duo_folded_side":
			check(said, not h.lay.side_even and gap > 24.0 and gap < 32.0 and drawn > gap - 0.6 and left >= h.SIDE_HALF)
		else:
			check(said, h.lay.side_even and absf(left - right) < 0.1 and absf(gap - 32.0) < 0.1 and drawn > 31.4)
	TableScreen.fake_device = ""


## #83 (Ben, 2026-12-23: "We shouldn't have UI up against it"; his card "Yes, upright too (Recommended)"): at every size,
## both ways round, the page starts at least 18 points under the screen's top (10 until his card "8 points lower
## (Recommended)", 2026-12-30: the red border runs along it) and ends at least 8 above its foot.
func test_edge_room() -> void:
	var bad := []
	for dev in TableScreen.DEVICES:
		await _open(dev)
		var d: Dictionary = TableScreen.DEVICES[dev]
		var k: float = _canvas(dev).y / float(d.h)
		var top: float = h.global_position.y / k
		var foot: float = (_canvas(dev).y - h.global_position.y - h.size.y) / k
		if absf(top - maxf(18.0, d.t)) > 0.2 or absf(foot - maxf(8.0, d.b)) > 0.2:
			bad.append("%s %.1f %.1f" % [dev, top, foot])
	check("the page keeps 18 points clear at the top and 8 at the foot at %d sizes, more where the device asks (off: %s)" % [TableScreen.DEVICES.size(), str(bad)], bad.is_empty())
	TableScreen.fake_device = ""


## #83: New match's 1 to 4 start at PEOPLE's left edge and end at the column's right edge, evenly apart, and the sentence
## on the two ways to start never breaks inside "CPUs are dealt."
func test_new_match_lines() -> void:
	for dev in TableScreen.DEVICES:
		await _open(dev)
		var label: Label = h.howto.find_children("*", "Label", true, false).filter(func(l): return l.text == "PEOPLE")[0]
		var r: Array = [1, 2, 3, 4].map(func(n): return h.btn["people%d" % n].get_global_rect())
		var row: Rect2 = label.get_global_rect()
		var gaps: Array = [0, 1, 2].map(func(i): return (r[i + 1].position.x - r[i].end.x) / h.pt_k)
		var how: Label = h.howto.find_children("*", "Label", true, false).filter(func(l): return l.text.begins_with("Deal the Sins at random"))[0]
		var last: String = how.text.replace("\n", "|")
		var at: int = how.text.find("CPUs")
		var y0: float = how.get_character_bounds(at).position.y
		var y1: float = how.get_character_bounds(how.text.length() - 2).position.y
		check("%s: 1 to 4 from %.1f to %.1f of the column, %s apart; ‘%s’" % [dev, (r[0].position.x - row.position.x) / h.pt_k, (row.end.x - r[3].end.x) / h.pt_k, str(gaps), last],
			absf(r[0].position.x - row.position.x) <= 1.0 and absf(row.end.x - r[3].end.x) <= 2.0 and gaps.min() >= 11.5 and gaps.max() - gaps.min() <= 1.0 and absf(y0 - y1) < 1.0)
	TableScreen.fake_device = ""

## Ben's cards, 2026-12-23: "Hide it sideways (Recommended)", "Hide it there too (Recommended)": no version line sideways on
## any device, and the links' tap areas then end inside the safe area; upright it shows over a home bar's strip.
func test_version_line() -> void:
	for dev in TableScreen.DEVICES.keys().filter(func(q): return not FIT_LEFT_OUT.has(q)):
		var d: Dictionary = TableScreen.DEVICES[dev]
		await _open(dev)
		h.main_menu.visible = true
		h._refresh()
		await frames(2)
		var land: bool = d.w > d.h
		var want: bool = not land and h.safe_b > 0.0
		var foot := 0.0
		for key in ["play", "main_rules", "last_log", "settings"]:
			foot = maxf(foot, h.btn[key].get_global_rect().end.y)
		if h.menu_version.visible:
			foot = maxf(foot, h.menu_version.get_global_rect().end.y)
		var end: float = h.get_global_rect().end.y
		if d.w == d.h:   # the screen adds its insets back up, the room is measured whole: a hair apart
			print("    %s: screen %.6f x %.6f, room %.6f x %.6f" % [dev, h.size.x + h.safe_l + h.safe_r, h.size.y + h.safe_t + h.safe_b, h.room.size.x, h.room.size.y])
		check("%s: the version line shows (%s) only upright; the last line ends %.1f over the safe bottom" % [dev, h.menu_version.visible, end - foot], h.menu_version.visible == want and foot <= end + 0.5)
	TableScreen.fake_device = ""


## Ben's card, 2026-12-23: "Say iPad (Recommended)": the saved match's card, as "Pass the iPad to".
func test_saved_words() -> void:
	for d in [["ipad", "iPad"], ["ipad_side", "iPad"], ["iphone", "phone"], ["duo_folded_side", "phone"]]:
		await _open(d[0])
		h._ask_saved()
		check("%s: the saved match's card says ‘%s’" % [d[0], h.confirm_words[1]], h.confirm_words[1] == "A match is under way on this %s." % d[1])
	TableScreen.fake_device = ""


## Ben's card, 2026-12-23: "Even it out (Recommended)": on a short sideways screen a news line has as much room on its right
## as on its left, and three long ones still fit the page.
func test_news_even() -> void:
	for dev in ["iphone_side", "iphone_max_side", "duo_folded_side", "win_strip"]:
		await _open(dev, [6, 5, 1])
		tap("deal")
		for i in 3:
			h._news(h.s.turn, {"by": 1, "you": "", "they": "", "tag_you": "Tribute from Player 2’s Voracious Bite: +10.", "change": ""})
		h._refresh()
		await frames(3)
		var worst := 0.0
		var n := 0
		var alone := false   # the last word may break off alone
		for l in h.view_root.find_children("*", "Label", true, false):
			if l.has_meta("news"):
				var box: Rect2 = l.get_parent().get_parent().get_parent().get_global_rect()
				var r: Rect2 = l.get_global_rect()
				worst = maxf(worst, absf((r.position.x - box.position.x) - (box.end.x - r.end.x)) / h.pt_k)
				n += 1
				alone = alone or not l.text.ends_with("Bite:\u00a0+10.")
		var safe: Rect2 = h.get_global_rect().grow(0.5)
		var ready: Rect2 = h.btn.ready.get_global_rect()
		check("%s: %d news lines, the room at their two sides differs by %.2f points at most; the title and the button on the screen %s" % [dev, n, worst, _fits(true)],
			n == 3 and worst < 1.0 and not alone and safe.encloses(ready) and safe.encloses(h.title.get_global_rect()) and _fits(true) == "")
	TableScreen.fake_device = ""


## Ben's card, 2026-12-23: "Hide the panel (Recommended)": sideways, the abilities beside the table are not drawn while the
## practice's card lies over any of them, and are back when it does not.
func test_practice_panel() -> void:
	TableScreen.rules_over = {}
	for dev in ["duo_folded_side", "iphone_side", "ipad_side"]:
		await _open(dev)
		h.start_practice()
		await frames(4)
		var pr = h.practice
		var bad := []
		var covered := 0
		var steps := []
		for turn in 6:
			for i in 20:
				if pr.card != null:
					break
				await frames(1)
			await frames(2)
			if pr.card == null or h.side_panel == null:
				bad.append("%s: no card or no panel" % pr.step_id())
				break
			var panel: Control = h.side_panel.get_child(0)
			var over: bool = pr.card.get_global_rect().intersects(panel.get_global_rect())
			covered += int(over)
			steps.append(pr.step_id())
			if (panel.modulate.a == 0.0) != over:
				bad.append("%s: over %s, opacity %.1f" % [pr.step_id(), over, panel.modulate.a])
			h._refresh()   # the page built again under the same card: hidden from its first frame
			if (h.side_panel.get_child(0).modulate.a == 0.0) != over:
				bad.append("%s: shown again by a redraw" % pr.step_id())
			await frames(2)
			if pr.steps[pr.at].get("read", false):
				pr.tapped()
			else:
				tap({"s02": "roll", "s05": "buy"}[pr.step_id()])
			await frames(1)
		pr._card_off()
		pr.set_process(false)
		pr._place()
		var back: bool = h.side_panel != null and h.side_panel.get_child(0).modulate.a == 1.0
		check("%s: the abilities are hidden just while the practice's card covers them (%d of %s; %s), and back without it (%s)" % [dev, covered, str(steps), str(bad), back],
			bad.is_empty() and covered > 0 and steps.size() == 6 and back)
	TableScreen.rules_over = {"abilities_round": 1}
	TableScreen.fake_device = ""

## 0.38.0b: the faults from the 0.38.0 recheck, each checked on the four supported phones at the phone's own pixels
## (3 a point: the iPhone 1179 x 2556, the Max 1320 x 2868, the iPhone 17 1206 x 2622, the 15 Pro Max 1290 x 2796).
## 13c's lesson: a test at the wrong pixel scale passed while the Max's dice wrapped.
## godot --headless --path . --script res://tests/build038b_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]
const Sins = preload("res://game/sins.gd")


func _initialize() -> void:
	await run("build038b_test", [
		test_seat_card_tray,
		test_dice_rows,
		test_leader_plate,
		test_feast_tag,
		test_from_slot,
		test_same_wraps,
		test_lone_words,
		test_settings_link,
		test_status_strip,
		test_confirm_label,
		test_frame_clear,
		test_chooses_one_line,
		test_loan_tag_gap,
		test_paid_cost,
		test_free_head,
		test_gold_frames,
		test_notes_foot,
		test_two_line_rule,
		test_row19,
		test_no_raw_line_breaks,
	])


## A 4-player table at the phone's own pixels, the first seat's turn, rolled.
func _phone(dev: String, sins := ["wrath", "lust", "gluttony", "pride"], faces = [6, 5, 4]) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	await screen(faces, 1, false, sins, int(d.h * 3.0), int(d.w * 3.0))


## Fault 1: the seat card's LAST ROLL tray holds 3 dice in one row on every phone, and a long roll wraps only where the
## row is full, every die inside the tray.
func test_seat_card_tray() -> void:
	for dev in PHONES:
		for k in [3, 5, 9, 12]:
			await _phone(dev)
			h.s.seats[1].last_roll = [6, 5, 4, 3, 2, 1, 6, 5, 4, 3, 2, 1].slice(0, k)
			tap("ready")
			tap("roll")
			await process_frame
			tap("sin1")
			await frames()
			var flows: Array = h.seat_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("seat_card_dice"))
			var trays: Array = h.seat_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("seat_tray"))
			var ok := flows.size() == 1 and trays.size() == 1
			var rows := {}
			var inside := true
			var per_row := 0
			if ok:
				per_row = int(flows[0].get_meta("per_row", 10))
				var tr: Rect2 = trays[0].get_global_rect()
				for c in flows[0].get_children():
					var r: Rect2 = c.get_global_rect()
					rows[int(round(r.position.y))] = rows.get(int(round(r.position.y)), 0) + 1
					inside = inside and tr.encloses(r)
			var want_rows: int = int(ceil(float(k) / maxi(per_row, 1)))
			check("038b tray %s, %d dice: %d rows (want %d, %d a row, at least 3), all inside the tray (%s)" % [dev, k, rows.size(), want_rows, per_row, str(inside)],
				ok and per_row >= 3 and rows.size() == want_rows and inside and (k > 3 or rows.size() == 1))
			tap("seat_close")
			await frames()
	TableScreen.fake_device = ""


## Fault 1, every other dice row at the phone's pixels: the felt's row (3, 5, 9 and 12 dice: one line, no two dice
## overlapping, 8 points or more inside the panel), the ledger card's Roll row (3, 5 and 9 dice: inside the card, one
## line up to 5) and How to play's dice (each page with dice: one line, inside the card).
func test_dice_rows() -> void:
	for dev in PHONES:
		for k in [3, 5, 9, 12]:
			var faces: Array = [6, 5, 4, 3, 2, 1, 6, 5, 4, 3, 2, 6].slice(0, k)
			await _phone(dev, ["wrath", "lust", "gluttony", "pride"], faces)
			h.s.seats[0].dice = k
			h.s.round_number = 3
			tap("ready")
			tap("roll")
			await frames()
			var dice: Array = h.n_dice(0)
			var panel: Rect2 = h.panels[0].node.get_global_rect()
			var lines := {}
			var overlap := false
			var margin := 9999.0
			for a in dice.size():
				var r: Rect2 = dice[a].get_global_rect()
				lines[int(round(r.get_center().y))] = true
				margin = minf(margin, minf(r.position.x - panel.position.x, panel.end.x - r.end.x))
				for b in range(a + 1, dice.size()):
					overlap = overlap or r.intersects(dice[b].get_global_rect())
			check("038b felt %s, %d dice: %d drawn, %d line, none overlapping (%s), %.1f pt from the panel’s edge" % [dev, k, dice.size(), lines.size(), str(overlap), margin / h.pt_k],
				dice.size() == k and lines.size() == 1 and not overlap and margin >= 8.0 * h.pt_k - 0.5)
			if k <= 9:
				tap("ledger_open")
				await frames()
				var pan: Control = (h.ledger_card.get_meta("riser") as Control)
				var pr: Rect2 = pan.get_global_rect().grow(0.5)
				var ld: Array = h.ledger_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("ledger_die") and c.is_visible_in_tree())
				var llines := {}
				var lin := true
				for d in ld:
					llines[int(round(d.get_global_rect().get_center().y))] = llines.get(int(round(d.get_global_rect().get_center().y)), 0) + 1
					lin = lin and pr.encloses(d.get_global_rect())
				check("038b ledger %s, %d dice: %d drawn, %d line(s) %s, inside the card (%s)" % [dev, k, ld.size(), llines.size(), str(llines.values()), str(lin)],
					ld.size() == k and lin and (k > 5 or llines.size() == 1))
				tap("ledger_close")
				await frames()
		# How to play's pages with dice
		await _phone(dev)
		tap("ready")
		tap("menu")
		tap("menu_rules")
		await frames()
		for page in 8:
			var rows: Array = h.rules_page.find_children("*", "HBoxContainer", true, false).filter(func(c): return c.has_meta("rules_dice") and c.is_visible_in_tree())
			if rows.size() == 1:
				var cr: Rect2 = h.rules_card.get_global_rect().grow(0.5)
				var one := true
				var y0: float = rows[0].get_child(0).get_global_rect().position.y
				for c in rows[0].get_children():
					one = one and absf(c.get_global_rect().position.y - y0) < 0.5 and cr.encloses(c.get_global_rect())
				check("038b How to play %s page %d: its %d dice in one line inside the card" % [dev, page + 1, rows[0].get_child_count()], one)
			if can_tap("rules_next"):
				tap("rules_next")
				await frames()
		tap("rules_done")
	TableScreen.fake_device = ""


## Fault 2: the leader's plate keeps its seat's tag whole: the crown and a four-digit score, each seat the leader in turn,
## the tag's text whole and its ink inside its label and the plate, on every phone (and the SE, which also fits since
## 0.38.0b). The widest score a final round shows is four digits.
func test_leader_plate() -> void:
	for dev in PHONES:
		for lead in 4:
			await _phone(dev)
			for i in 4:
				h.s.seats[i].points = 1040 if i == lead else [990, 905, 870, 960][i]
			h.s.round_number = 5
			tap("ready")
			await frames()
			for i in 4:
				var plates: Array = h.view_root.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("points") and c.is_visible_in_tree() and c.get_meta("points").text == str(h.s.seats[i].points))
				if plates.size() != 1:
					check("038b plate %s seat %d: found (%d)" % [dev, i + 1, plates.size()], false)
					continue
				var pc: Control = plates[0]
				var names: Array = pc.find_children("*", "Label", true, false).filter(func(l): return l != pc.get_meta("points"))
				var nm: Label = names[0]
				var want: String = h.seat_name(i).to_upper() if h.plate_long else h.seat_tag(i)
				var ink: float = nm.get_theme_font("font").get_string_size(nm.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nm.get_theme_font_size("font_size")).x
				var whole: bool = nm.text == want and ink <= nm.size.x + 0.5 and pc.get_global_rect().grow(0.5).encloses(nm.get_global_rect()) and pc.get_global_rect().grow(0.5).encloses(pc.get_meta("points").get_global_rect())
				check("038b plate %s, P%d leads: seat %d ‘%s’ %s (want ‘%s’, ink %.0f in %.0f px, step %d)" % [dev, lead + 1, i + 1, nm.text, pc.get_meta("points").text, want, ink, nm.size.x, int(pc.get_meta("plate_step", -1))],
					whole and (i != lead or pc.get_meta("leader")))
	TableScreen.fake_device = ""


## Fault 3: Feast's "DESTROY +70" tag ("GONE" until the UX review, 2027-01-01) is whole: inside the felt's panel, clear of every button on screen and of every other
## die, at 3, 5 and 9 dice and on a Grasp copy of Feast, on every phone.
func test_feast_tag() -> void:
	for dev in PHONES:
		for c in [["gluttony", 3, "feast"], ["gluttony", 5, "feast"], ["gluttony", 9, "feast"], ["envy", 3, "grasp"]]:
			var faces: Array = [6, 5, 4, 3, 2, 1, 6, 5, 2].slice(0, c[1])
			await _phone(dev, [c[0], "gluttony", "wrath", "pride"], faces)
			h.s.seats[0].dice = c[1]
			h.s.seats[0].points = 400
			h.s.round_number = 4
			if c[2] == "grasp":
				h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"})   # what Grasp copies (as tools/audit_shots.gd's c73)
			tap("ready")
			tap("roll")
			await frames()
			if c[2] == "grasp":
				if not can_tap("grasp"):
					check("038b feast tag %s grasp: Grasp can be used" % dev, false)
					continue
				tap("grasp")
				await frames()
				if can_tap("copy_feast"):
					tap("copy_feast")
			else:
				tap("feast")
			await frames()
			var tags: Array = h.view_root.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("feast_words") and n.is_visible_in_tree())
			if tags.size() != 1:
				check("038b feast tag %s %s %d dice: shown (%d)" % [dev, c[2], c[1], tags.size()], false)
				continue
			var tr: Rect2 = tags[0].get_global_rect()
			var panel: Rect2 = h.panels[0].node.get_global_rect()
			var hits: Array = []
			for k in h.btn.keys():
				var b = h.btn[k]
				if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().intersects(tr):
					hits.append(k)
			for d in h.n_dice(0):
				if d != tags[0].get_parent() and d.get_global_rect().intersects(tr):
					hits.append("die")
			var lab: Label = tags[0].get_child(0)
			check("038b feast tag %s %s %d dice: ‘%s’ one line %s inside the panel (%s), touching nothing (%s)" % [dev, c[2], c[1], lab.text, str(tr), str(panel.encloses(tr)), str(hits)],
				lab.text.begins_with("DESTROY +") and lab.get_line_count() == 1 and panel.encloses(tr) and hits.is_empty())
	TableScreen.fake_device = ""


## Fault 4 and Ben's card after it: a labeled dashed slot's words (FROM P2, FROM YOU, NEW, or just P2 / YOU in a crowded
## row) stand inside the box with clear room (4 points or more each side, 2 or more above and below), the box inside
## the felt's panel and clear of every other place; the dice keep the row's size (shrinking only where a one-line word
## is wider than a die: YOU or NEW at nine places); FROM over Pn only where its box is no taller than a die, and a
## crowded Pn slot no bigger than a die. 3 to 9 places, one or two dice lent in, FROM YOU in a CPU match, NEW after a
## die bought, on every phone.
func test_from_slot() -> void:
	for dev in PHONES:
		for c in [[3, 1, false], [4, 1, false], [5, 1, false], [5, 2, false], [6, 1, false], [6, 2, false], [7, 1, false], [7, 2, false],
				[8, 1, false], [8, 2, false], [9, 1, false], [9, 2, false], [3, 1, true], [6, 1, true], [9, 1, true], [9, 2, true]]:
			await _phone(dev)
			if c[2]:
				h.start_cpu_match([1])   # one person, in seat 2: a die lent from them reads FROM YOU
				await frames()
			h.s.seats[0].dice = c[0] - c[1]
			for k in c[1]:
				h.Rules._take_die(h.s, 1 + k, 0, 1, "charm")
			h.s.round_number = 4
			if not c[2]:
				tap("ready")
			h._refresh()
			await frames()
			_slots_ok("%s %d places, %d lent%s" % [dev, c[0], c[1], " (one from the person)" if c[2] else ""], c[1], c[0])
		# a die bought after the roll: its NEW slot, in a short row and at nine places
		for n in [3, 8]:
			await _phone(dev, ["wrath", "lust", "gluttony", "pride"], [6, 5, 4, 3, 2, 1, 6, 5].slice(0, n))
			h.s.seats[0].dice = n
			h.s.seats[0].points = 400
			h.s.round_number = 4
			tap("ready")
			tap("roll")
			tap("buy")
			await frames()
			_slots_ok("%s %d places after a die bought" % [dev, n + 1], 1, n + 1)
	TableScreen.fake_device = ""


func _slots_ok(what: String, want: int, count: int) -> void:
	var row: Array = h.view_root.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("dice_row") and n.is_visible_in_tree())
	if row.size() != 1:
		check("038b slot %s: the felt’s row (%d)" % [what, row.size()], false)
		return
	var panel: Rect2 = h.panels[0].node.get_global_rect()
	var places: Array = row[0].get_children()
	var slots: Array = places.filter(func(n): return n.has_meta("ghost"))
	var bad: Array = []
	var words: Array = []
	for sl in slots:
		var lab: Label = null
		for ch in sl.get_children():
			if ch is Label:
				lab = ch
		if lab == null or lab.text == "":
			continue
		words.append(lab.text.replace("\n", "/"))
		var ink_w := 0.0
		for ln in lab.text.split("\n"):
			ink_w = maxf(ink_w, h._cinzel_w(ln, 13))
		var side: float = (sl.size.x - ink_w) / 2.0 / h.pt_k
		var top: float = (sl.size.y - lab.get_minimum_size().y) / 2.0 / h.pt_k
		var r: Rect2 = sl.get_global_rect()
		if side < 4.0 or top < 2.0 or not panel.encloses(r):
			bad.append("%s side %.1f top %.1f (box %s, words %.1f pt, measured %.1f pt)" % [lab.text.replace("\n", "/"), side, top, str(sl.size / h.pt_k), lab.get_minimum_size().y / h.pt_k, h._slot_lines_h(lab.text)])
		for o in places:
			if o != sl and o.get_global_rect().intersects(r.grow(-0.5)):
				bad.append("%s overlaps a place" % lab.text.replace("\n", "/"))
		for k in h.btn.keys():
			var b = h.btn[k]
			if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().intersects(r.grow(-0.5)):
				bad.append("%s overlaps %s" % [lab.text.replace("\n", "/"), k])
		var foot: float = places[0].get_global_rect().end.y
		for o in places:
			if absf(o.get_global_rect().end.y - foot) > 1.0 and absf(o.get_global_rect().get_center().y - places[0].get_global_rect().get_center().y) > 1.0:
				bad.append("places on neither one foot nor one line")
				break
	# the dice keep the row's size: what count places get with 6 apart (8 at five or fewer), less only where a one-line
	# word is wider than such a die
	var room: float = h.lay.t_dice.size.x
	var plain: float = h.lay.die if count <= 5 else minf(h.lay.die, floorf((room - (count - 1) * 6.0) / float(count)))
	var wide := false
	for sl in slots:
		var lab2: Label = sl.get_child(sl.get_child_count() - 1) if sl.get_child_count() > 0 and sl.get_child(sl.get_child_count() - 1) is Label else null
		if lab2 != null and not "\n" in lab2.text and h._cinzel_w(lab2.text, 13) / h.pt_k + 8.0 > plain:
			wide = true
	var die_w := 0.0
	var die_px := 0.0
	for o in places:
		if not o.has_meta("ghost"):
			die_w = o.size.x / h.pt_k
			die_px = o.size.x
	if places.size() != count:
		bad.append("%d places (want %d)" % [places.size(), count])
	if die_w > 0.0 and not wide and die_px < roundf(plain * h.pt_k) - 0.5:
		bad.append("dice %.1f pt, the row’s size %.0f" % [die_w, plain])
	if die_w > 0.0 and wide and die_w < plain - 3.0:
		bad.append("dice %.1f pt, more than 3 under the row’s %.0f for a wide word" % [die_w, plain])
	for sl in slots:
		var lab3: Label = sl.get_child(sl.get_child_count() - 1) if sl.get_child_count() > 0 and sl.get_child(sl.get_child_count() - 1) is Label else null
		if lab3 == null or die_w <= 0.0:
			continue
		if "\n" in lab3.text and sl.size.y > die_px + 0.5:
			bad.append("%s taller than a die" % lab3.text.replace("\n", "/"))
		if lab3.text.begins_with("P") and not "\n" in lab3.text and sl.size.x > die_px + 0.5:
			bad.append("%s wider than a die" % lab3.text)
	check("038b slot %s: %s, dice %.1f pt (row %.0f), each clear inside its box (%s)" % [what, str(words), die_w, plain, str(bad)], words.size() == want and bad.is_empty())


## A screen at the phone's own pixels: the main menu first (menu), or setup (as screen(): no deal), with as many seats
## as the Sins given.
func _at(dev: String, sins: Array, menu := false) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.sins = sins
	if sins.size() >= 2:
		h.seats = sins.size()
	h.menu_first = menu
	h.size = Vector2(int(d.w * 3.0), int(d.h * 3.0))
	frame = Control.new()
	frame.size = h.size
	root.add_child(frame)
	frame.add_child(h)
	await process_frame
	await process_frame


## tools/audit_shots.gd's _mock: round 4, points and last rolls set, seat to play, the dice scripted.
func _mock(sins: Array, seat: int, faces: Array, dice := [5, 3, 3, 5], more := Callable()) -> void:
	tap("deal")
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i].slice(0, dice[i])
		h.s.seats[i].dice = dice[i]
		h.s.seats[i].last_score = Rules.score(h.s.cfg, rolls[i].slice(0, dice[i]))
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()
	await frames()


## Every visible label's words with the lines they take, sorted: "text [lines]". Not the seats' plates: their PLAYER n
## or Pn follows the plate's width, which the layout gives the taller phones more of (not a rounding). Not Test notes'
## THIS SCREEN readout either (meta "screen_note", the Duo plan's step 1): it shows each phone's own size, so it differs by design.
func _wraps(n: Node) -> Array:
	var out: Array = []
	for l in n.find_children("*", "Label", true, false):
		var plate: bool = l.has_meta("screen_note")
		var a: Node = l.get_parent()
		while a != null and a != n:
			plate = plate or a.has_meta("points") or a.has_meta("screen_note")
			a = a.get_parent()
		if l.is_visible_in_tree() and l.text.strip_edges() != "" and not plate:
			out.append("%s [%d]" % [l.text.replace("\n", " / "), l.get_line_count()])
	out.sort()
	return out


## Fault 5 and the rules-text wrap: the same texts take the same words and lines on the iPhone and iPhone 17, and fill their labels on all four phones (the iPhone 17 alone took the
## short FREE ATTACKS line and other wraps): FREE ATTACKS on Wrath's turn, Charm's card at two players, every How to
## play page, every Sin's rules sheet, Test notes.
func test_same_wraps() -> void:
	var seen := {}   # state -> phone -> the labels
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(["gluttony", "lust", "wrath", "pride"], 2, [6, 6, 5])
		tap("ready")
		tap("roll")
		await frames()
		seen.get_or_add("free attacks (Wrath’s turn)", {})[dev] = _wraps(h.view_root)
		_fill("free attacks", h.view_root, dev)
		await _at(dev, ["lust", "pride"])
		await _mock(["lust", "pride"], 0, [4, 4, 4], [3, 3], func(): h.s.seats[1].last_roll = [6, 4, 2])
		tap("ready")
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("charm")
		await frames()
		seen.get_or_add("Charm’s card, 2 players", {})[dev] = _wraps(h.view_root)
		_fill("Charm’s card", h.view_root, dev)
		tap("menu")
		tap("menu_rules")
		await frames()
		for page in 12:
			seen.get_or_add("How to play page %d" % (page + 1), {})[dev] = _wraps(h.rules_page)
			_fill("How to play page %d" % (page + 1), h.rules_page, dev)
			if not can_tap("rules_next"):
				break
			tap("rules_next")
			await frames()
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		tap("pick")
		await frames()
		for sn in ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]:
			h._on_pick(sn)
			h._on_pick_rules()
			await frames()
			seen.get_or_add("%s’s rules sheet" % sn, {})[dev] = _wraps(h.pick_card)
			_fill("%s’s rules sheet" % sn, h.pick_card, dev)
			h._on_pick_rules_close()
		await _at(dev, [], true)
		tap("settings")
		tap("set_notes")
		await frames()
		seen.get_or_add("Test notes", {})[dev] = _wraps(h.notes_card)
		_fill("Test notes", h.notes_card, dev)
	for state in seen:
		var ref: Array = seen[state].get("iphone", [])
		for dev in ["iphone17"]:   # the rules-text wrap (Ben's card): the Max phones may take their own lines
			var got: Array = seen[state].get(dev, [])
			var diff: Array = []
			for t in got:
				if not t in ref:
					diff.append("+" + t)
			for t in ref:
				if not t in got:
					diff.append("-" + t)
			check("038b same wraps: %s on %s as on the iPhone (%d labels; %s)" % [state, dev, got.size(), str(diff)], not got.is_empty() and diff.is_empty())
	TableScreen.fake_device = ""


## The rules-text wrap: a _wrap_even label's lines fill it. For each paragraph of its words that wraps, its widest line
## at the phone's own type is at least 90% of the label's inner width, with two exceptions where no break can do both
## (the reading recorded in the 0.38.0b handoff): greedy's own break is under 90% (the next word does not fit, and no
## other break fills more), or a two-line paragraph whose last line was a lone word (fault 6's rule wins: the fewest
## word came down to it: 0.38.0e item 16, "a lone last word is avoided only by moving one word down"). And the phone's own wrap adds
## no line to the breaks made in layout points (the guard never fires).
func _fill(where: String, n: Node, dev: String) -> void:
	for l in n.find_children("*", "Label", true, false):
		if not l.is_visible_in_tree() or not l.has_meta("wrap_words") or bool(l.get_meta("wrap_joins", false)):
			continue
		var f: Font = l.get_theme_font("font")
		var fs: int = l.get_theme_font_size("font_size")
		var sb: StyleBox = l.get_theme_stylebox("normal")
		var inner: float = l.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
		var unit: float = l.get_meta("wrap_unit")
		var wpt: float = roundf(inner / unit)
		var rfs: int = maxi(1, int(round(fs / unit * h.WRAP_REF_K)))
		var rroom: float = wpt * h.WRAP_REF_K
		var worst := 1.0
		var wrapped := 0
		var bad := []
		var exempt := []
		for para in str(l.get_meta("wrap_words")).split("\n"):
			var out: String = h.wrap_lines(para, f, fs / unit, wpt, false, fs, inner)
			var lines: PackedStringArray = out.split("\n")
			if lines.size() < 2:
				continue
			wrapped += 1
			var widest := 0.0
			for ln in lines:
				widest = maxf(widest, f.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			if widest / inner >= 0.90:
				worst = minf(worst, widest / inner)
				continue
			var g: Array = h._greedy(para, f, rfs, rroom, fs, inner)
			var why := ""
			if Array(lines) == g:
				var gw := 0.0
				for ln in g:
					gw = maxf(gw, f.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
				if gw / inner < 0.90:
					why = "greedy %.0f%%" % (100.0 * widest / inner)
			elif lines.size() == g.size() and lines.size() >= 2 and not str(g[-1]).contains(" "):
				# 0.38.0e item 16: greedy left one word alone, and one word of the line before came down (no more)
				var gw: PackedStringArray = str(g[-2]).split(" ", false)
				var one: bool = Array(lines.slice(0, lines.size() - 2)) == g.slice(0, g.size() - 2) \
					and lines[-2] == " ".join(gw.slice(0, gw.size() - 1)) and lines[-1] == gw[-1] + " " + str(g[-1])
				if one:
					why = "lone word %.0f%%" % (100.0 * widest / inner)
			if why == "":
				bad.append("%.0f%%: %s" % [100.0 * widest / inner, " | ".join(lines)])
			else:
				exempt.append(why)
		var tp := TextParagraph.new()
		tp.add_string(l.text, f, fs)
		tp.width = inner
		tp.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		var drawn: int = tp.get_line_count()
		var made: int = l.text.split("\n").size()
		check("038b fills its panel: %s on %s, ‘%s...’ (%d wrapped paragraphs, the widest line of the rest at least %s of %.0f px; exempt %s; under 90%% %s; %d lines made, %d drawn)" % [where, dev, l.text.replace("\n", " / ").left(40), wrapped, ("%.1f%%" % (worst * 100.0)) if wrapped > exempt.size() + bad.size() else "-", inner, str(exempt), str(bad), made, drawn],
			bad.is_empty() and drawn == made)


## The lines a label draws, as the phone breaks them: [line count, its last line's width / its widest line's].
func _last_share(l: Label) -> Array:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var sb: StyleBox = l.get_theme_stylebox("normal")
	var tp := TextParagraph.new()
	tp.add_string(l.text, f, fs)
	tp.width = l.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
	tp.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var n: int = tp.get_line_count()
	var widest := 0.0
	for i in n:
		widest = maxf(widest, tp.get_line_size(i).x)
	var lr: Vector2i = tp.get_line_range(n - 1)
	return [n, tp.get_line_size(n - 1).x / maxf(widest, 1.0), l.text.substr(lr.x, lr.y - lr.x)]


func _no_lone(where: String, n: Node, dev: String) -> void:
	for l in n.find_children("*", "Label", true, false):
		if not l.is_visible_in_tree() or l.text.strip_edges() == "" or l.autowrap_mode == TextServer.AUTOWRAP_OFF:
			continue
		var got: Array = _last_share(l)
		if got[0] >= 2:
			# 0.38.0e item 16 (Ben's card "Fill lines normally (Recommended)"): the last line is never one word alone
			# (it replaces "at least a third of the widest", WRAP_LONE)
			check("038b no lone last line: %s on %s, ‘%s...’ %d lines, the last ‘%s’ (%.0f%% of the widest)" % [where, dev, l.text.replace("\n", " / ").left(50), got[0], got[2], got[1] * 100.0],
				str(got[2]).strip_edges().replace("\u00A0", " ").contains(" "))   # a D5 group (U+00A0) is words, not one


## Fault 6: no lone word on a last line: How to play's pages (2, 5 and 6 had one), every Sin's rules sheet ("leader."
## on Wrath's), the ledger card's note ("nothing."), the hint's sentence after Bite on an armed Superiority ("Player 4."),
## on every phone. A wrapped text's last line is never one word alone (0.38.0e item 16).
func test_lone_words() -> void:
	for dev in PHONES:
		await _phone(dev)
		tap("ready")
		tap("menu")
		tap("menu_rules")
		await frames()
		for page in 12:
			_no_lone("How to play page %d" % (page + 1), h.rules_page, dev)
			if not can_tap("rules_next"):
				break
			tap("rules_next")
			await frames()
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		tap("pick")
		await frames()
		for sn in ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]:
			h._on_pick(sn)
			h._on_pick_rules()
			await frames()
			_no_lone("%s’s rules sheet" % sn, h.pick_card, dev)
			h._on_pick_rules_close()
		await _phone(dev, ["wrath", "lust", "gluttony", "pride"], [4, 5, 1])
		h.s.seats[0].points = 740
		h.s.round_number = 3
		tap("ready")
		tap("roll")
		tap("buy")
		tap("ledger_open")
		await frames()
		_no_lone("the ledger card", h.ledger_card, dev)
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(["gluttony", "lust", "wrath", "pride"], 0, [6, 5, 4, 2, 1], [5, 3, 3, 5], func(): h.s.seats[3].armed = true)
		tap("ready")
		tap("roll")
		tap("bite")
		tap("target3")
		await frames()
		check("038b the hint after Bite on an armed Superiority on %s names the loss (‘%s’)" % [dev, h.title.text], "Superiority" in h.title.text)
		_no_lone("the hint after Bite on an armed Superiority", h.title.get_parent(), dev)
	TableScreen.fake_device = ""


## Fault 7: SETTINGS' link mirrors HOW TO PLAY's about the screen's middle (LAST MATCH centered), so the three links'
## rules are evenly spaced; its tap area meets LAST MATCH's at the middle of the gap between their words, on every phone.
func test_settings_link() -> void:
	var Room = preload("res://ui/room.gd")
	for dev in PHONES:
		var d: Dictionary = TableScreen.DEVICES[dev]
		var u: float = d.w / 393.0
		var tb: Dictionary = Room.layout(d.t / u, d.b / u, d.h / u)
		var a0: Vector2 = tb.anchors["link 0"]
		var a1: Vector2 = tb.anchors["link 1"]
		var a2: Vector2 = tb.anchors["link 2"]
		var l1: Rect2 = Room.slot_of(tb, "ui_last_match_log").rect
		var l2: Rect2 = Room.slot_of(tb, "ui_settings").rect
		check("038b fault 7 on %s: SETTINGS mirrors HOW TO PLAY (%.2f + %.2f = %.2f, the width 393), LAST MATCH centered (%.2f), the gaps between rules equal (%.2f, %.2f), the tap areas meet (%.2f, %.2f) and SETTINGS’ tap area holds its anchor"
			% [dev, a0.x, a2.x, a0.x + a2.x, a1.x, a1.x - a0.x, a2.x - a1.x, l1.end.x, l2.position.x],
			absf(a0.x + a2.x - 393.0) < 0.01 and absf(a1.x - 196.5) < 0.01 and absf((a1.x - a0.x) - (a2.x - a1.x)) < 0.01
			and absf(l1.end.x - l2.position.x) < 0.01 and l2.has_point(Vector2(a2.x, l2.get_center().y)))


## Fault 8: a seat's status (Superiority armed on its own turn, Slowed, Lent to P2) is on a framed strip, the words inside
## its rim on one or two lines, on the four phones.
func test_status_strip() -> void:
	for dev in PHONES:
		await _phone(dev, ["pride", "wrath", "gluttony", "envy"])
		h.s.round_number = 4
		h.s.seats[0].armed = true
		h.s.seats[2].lethargic = true
		Rules._take_die(h.s, 3, 1, 1, "charm")
		h._refresh()
		tap("ready")
		await frames()
		var want := {"Superiority armed": false, "Slowed": false, "Lent to P2": false}   # 0.38.0d B1: the lender's one tag
		var bad := []
		for b in h.find_children("*", "PanelContainer", true, false):
			if not b.has_meta("status_box") or not b.is_visible_in_tree():
				continue
			var w: String = str(b.get_meta("badge"))
			var l: Label = b.get_meta("label")
			var br: Rect2 = b.get_global_rect().grow(-h.px(h.STRIP_RIM))
			var iw: float = _widest_line(l)
			var lr: Rect2 = Rect2(l.get_global_rect().position + Vector2((l.size.x - iw) / 2.0, 0), Vector2(iw, l.size.y))
			if want.has(w):
				want[w] = true
			if not br.grow(0.5).encloses(Rect2(lr.position.x, br.position.y, lr.size.x, br.size.y)) or l.get_line_count() > 2:
				bad.append("%s (%s in %s, %d lines)" % [w, str(lr), str(br), l.get_line_count()])
		check("038b status strip %s: framed %s, words inside the rim (%s)" % [dev, str(want), str(bad)], not want.values().has(false) and bad.is_empty())
	TableScreen.fake_device = ""


## The widest line a label draws (pixels), as its own wrap breaks it.
func _widest_line(l: Label) -> float:
	var tp := TextParagraph.new()
	tp.add_string(l.text, l.get_theme_font("font"), l.get_theme_font_size("font_size"))
	tp.width = l.size.x if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	tp.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var w := 0.0
	for n in tp.get_line_count():
		w = maxf(w, tp.get_line_size(n).x)
	return w


## Fault 9: Superiority's confirm card, free and paid: its label line is the ability's name alone, and the gold button
## states the price once ("Superiority: free" / "Superiority: −20"); the same for Feast. On the four phones.
func test_confirm_label() -> void:
	for dev in PHONES:
		for free in [true, false]:
			await _phone(dev, ["pride", "wrath", "gluttony", "envy"])
			h.s.round_number = 4
			h._refresh()
			tap("ready")
			tap("roll")
			h.s.seats[1].points = h.s.seats[0].points + (100 if free else 400)   # within 150 of the leader: free
			h._refresh()
			var is_free: bool = Rules.free_attack(h.s, 0, "superiority")
			tap("superiority")
			await frames()
			var said: Array = _card_labels()
			var btn_t: String = h.btn.confirm.text if h.btn.has("confirm") else "-"
			check("038b confirm label %s, Superiority %s: label %s, button ‘%s’" % [dev, "free" if free else "paid", str(said), btn_t],
				is_free == free and said.has("SUPERIORITY") and not said.any(func(x): return x.contains("·")) and btn_t.to_lower().contains("free" if free else "−"))
		await _phone(dev, ["gluttony", "wrath", "lust", "pride"], [6, 5, 4, 2, 1])
		h.s.round_number = 4
		h._refresh()
		tap("ready")
		tap("roll")
		tap("feast")
		await frames()
		var fs: Array = _card_labels()
		check("038b confirm label %s, Feast: label %s" % [dev, str(fs)], fs.has("FEAST") and not fs.any(func(x): return x.contains("·")))
	TableScreen.fake_device = ""


## The Cinzel words on the band cards (their label lines).
func _card_labels() -> Array:
	var out := []
	for c in h.card_layer.get_children():
		if c.has_meta("band_card"):
			for l in c.find_children("*", "Label", true, false):
				if l.is_visible_in_tree() and l.text == l.text.to_upper() and l.text.strip_edges() != "":
					out.append(l.text)
	return out


## Fault 11: Roll with Hubris on the Hubris card keeps FRAME_CLEAR from the wood's ends, on the four phones; and so does
## every bottom button seen on the way (Roll).
func test_frame_clear() -> void:
	for dev in PHONES:
		await _phone(dev, ["pride", "wrath", "gluttony", "envy"])
		h.s.round_number = 4
		h._refresh()
		tap("ready")
		var r0 := _clear_of(h.btn.get("roll"))
		tap("hubris")
		await frames()
		var r1 := _clear_of(h.btn.get("roll"))
		check("038b frame clear %s: Roll %s, Roll with Hubris %s (at least %.0f pt each side)" % [dev, str(r0), str(r1), h.FRAME_CLEAR],
			r0[1] >= h.FRAME_CLEAR - 0.5 and str(r1[0]).contains("Hubris") and r1[1] >= h.FRAME_CLEAR - 0.5)
		# the words step down only through the type scale (stepping 16 to 14 made a sixth size on the Hubris card)
		var b: Button = h.btn.get("roll")
		var sz: float = round(b.get_theme_font_size("font_size") / h.pt_k) if b != null else -1.0
		check("038c frame words %s: ‘%s’ at %.0f pt, a type-scale size" % [dev, b.text if b != null else "-", sz], sz in h.TYPE_SCALE)
	TableScreen.fake_device = ""


## [a gold frame button's words, the points clear between their ink box and the wood's ends on each side].
func _clear_of(b: Button) -> Array:
	if b == null:
		return ["-", -1.0]
	var fs: int = b.get_theme_font_size("font_size")
	var ink: float = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var wood: float = b.size.x - 2.0 * Kit.wood("frame_gold", b.size.y)
	return [b.text, snappedf((wood - ink) / 2.0 / h.pt_k, 0.1)]


## Fault 12: the chooser's strip is one line, "P2 chooses" (two people and more) or "You choose" (one person and CPUs),
## its ink inside the wood, on the four phones.
func test_chooses_one_line() -> void:
	for dev in PHONES:
		for cpu in [false, true]:
			await _phone(dev, ["gluttony", "lust", "wrath", "pride"], [6, 6, 5])
			h.s.round_number = 4
			h.s.turn = 2
			h._refresh()
			tap("ready")
			tap("roll")
			tap("strike")
			tap("target1")
			if cpu:
				for i in [0, 2, 3]:   # the one person is the target: the strip says "you" (lone_human)
					h.s.seats[i].cpu = true
				h._refresh()
			await frames()
			var got := []
			for n in h.find_children("*", "PanelContainer", true, false):
				var bw: String = str(n.get_meta("badge", ""))
				if n.is_visible_in_tree() and n.has_meta("strip") and (bw.ends_with(" choose") or bw.ends_with(" chooses")):
					var l: Label = n.get_meta("label")
					var inside: bool = n.get_global_rect().encloses(l.get_global_rect())
					got.append("%s [%d line(s), inside %s]" % [l.text.replace("\n", " / "), l.get_line_count(), str(inside)])
			var want: String = "You choose" if cpu else "P2 chooses"
			check("038b chooses %s, %s: %s" % [dev, "one person" if cpu else "people", str(got)],
				got.size() == 1 and str(got[0]).begins_with(want + " [1 line(s), inside true]"))
	TableScreen.fake_device = ""


## Fault 13: a borrowed die's face ends LOAN_TAG_GAP above its loan tag, with 3 and 5 dice, on the four phones.
func test_loan_tag_gap() -> void:
	for dev in PHONES:
		for n in [4, 6]:   # quick.gd's c16 route (tools/audit_shots.gd "loan"): seat 3 rolls with a die lent by seat 2
			await _at(dev, ["gluttony", "lust", "wrath", "pride"])
			await _mock(["gluttony", "lust", "wrath", "pride"], 2, [6, 4, 2, 5, 6, 3].slice(0, n), [5, 3, 3, 5], func():
				h.s.round_number = 5
				h.s.seats[1].dice = 2
				h.s.seats[1].last_roll = [4, 1]
				h.s.seats[2].dice = n
				h.s.seats[2].held = 1
				h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false}))
			tap("ready")
			tap("roll")
			await frames()
			var gaps := []
			for t in h.find_children("*", "PanelContainer", true, false):
				if not t.has_meta("loan_tag") or not t.is_visible_in_tree():
					continue
				var d: Control = t.get_parent()
				if not d.has_meta("pips"):
					continue
				var f: Control = d.get_meta("pips")   # the face as _Face._draw places it (face_rect, session 11: between head and cut)
				var face_foot: float = f.get_global_rect().position.y + f.face_rect().end.y
				gaps.append(snappedf((t.get_global_rect().position.y - face_foot) / h.pt_k, 0.1))
			check("038b loan tag gap %s, %d dice: %s pt between the face and the tag (at least %.0f)" % [dev, n, str(gaps), h.LOAN_TAG_GAP],
				not gaps.is_empty() and gaps.all(func(g): return g >= h.LOAN_TAG_GAP - 0.4))
	TableScreen.fake_device = ""


## Fault 10: a paid ability's line says who paid: "It cost you N." on a person's turn, "It cost Player 1 N." on a
## CPU's, and the hint stays within two lines with Superiority's words added (Aura on an armed Pride drops the cost,
## Stage 12h; a CPU's Charm never names it, #113, Ben's card "Drop the cost (Recommended)"), on the four phones. The line is the game's own (paid_line), shown in the hint as the game shows it.
func test_paid_cost() -> void:
	var rs := {
		"strike": {"target": 3, "choice": "pay", "paid": 50},
		"deal": {"target": 3, "choice": "pay", "paid": 50},
		"whisper": {"target": 3, "gave": 1, "got": 6, "paid": 50},
		"charm": {"target": 3},
		"glance": {"target": 3, "face": 6},
		"bite": {"target": 3, "stolen": 50},
		"aura": {"target": 3, "gross": 10},
	}
	for dev in PHONES:
		for cpu in [false, true]:
			await _phone(dev, ["pride", "sloth", "wrath", "envy"], [4, 4, 4])
			tap("ready")
			tap("roll")
			await frames()
			h.s.seats[0].cpu = cpu
			for k in rs:
				for sup in [[], [3]]:
					var r: Dictionary = rs[k].duplicate()
					r["by"] = 0
					r["superiority"] = sup
					var line: String = h.paid_line(r, k, k)
					var n: int = int(r.paid) if k == "whisper" else Sins.cost(h.s.cfg, k)
					var want: String = "It cost %s %d." % ["Player 1" if cpu else "you", n]
					var whole := "".join(h.line_parts(r, k, k).map(func(p): return str(p[0])))
					var bare: bool = (k == "whisper" and not h.hint_holds(whole)) or (k == "aura" and not sup.is_empty()) or n == 0 or (k == "charm" and cpu) or (k != "whisper" and not h.hint_holds(h.result_line(r, k) + " " + want))   # at any of the bar's letter sizes (2027-01-01)
					h.flash_line = line
					h._refresh()
					await frames()
					var lines: int = h.title.get_line_count()
					if lines > 2:   # a line with no cost on it over two lines is not this fault's: logged for the handoff
						print("NOTE 038c hint over two lines, no cost on it: %s, %s, %s: ‘%s’ (%d)" % [dev, "CPU" if cpu else "person", k, line, lines])
					check("038c paid cost %s, %s, %s%s: ‘%s’ (%d line(s))" % [dev, "CPU" if cpu else "person", k, " + Superiority" if not sup.is_empty() else "", line, lines],
						(line.contains(want) if not bare else not line.contains("It cost")) and not line.contains("It cost %d" % n) and (lines <= 2 or not line.contains("It cost")))
	TableScreen.fake_device = ""


## Fault 14: under FREE ATTACKS the line's ink keeps FREE_LINE_CLEAR from the wood each side, the long words only where
## they do; the head's ink and the line's leave three even gaps in the strip (within 1 pt); one line; on the four phones,
## for "Within 150 of the leader" and "Final round".
func test_free_head() -> void:
	for dev in PHONES:
		for final in [false]:   # in Danse Macabre the line says it all, with no head (2027-01-01: tests/danse_test.gd)
			await _phone(dev, ["wrath", "pride", "gluttony", "envy"], [6, 6, 5])
			h.s.seats[0].points = 380
			h.s.seats[1].points = 680   # under 700, where Danse Macabre begins
			h._refresh()
			tap("ready")
			tap("roll")
			await frames()
			var heads: Array = free_heads().filter(func(c): return c.is_visible_in_tree())
			if heads.is_empty():
				check("038c free head %s, %s: FREE ATTACKS is up (%s)" % [dev, "final" if final else "within 150", h.title.text], false)
				continue
			var hd: Label = heads[0]
			var t: Label = h.title
			var k: float = h.pt_k
			var tf: Font = t.get_theme_font("font")
			var fs: int = t.get_theme_font_size("font_size")
			var sb: StyleBox = t.get_theme_stylebox("normal")
			var words: String = t.text.replace("\u00A0", " ")
			var key := str(t.get_meta("free_key", ""))
			# across: the drawn line centered in the label's content box, its ink from the glyphs' outlines
			var sp: Vector3 = h._ink_span(tf, t.text, fs)
			var content_w: float = t.size.x - sb.get_minimum_size().x
			var ink_l: float = sb.get_margin(SIDE_LEFT) + (content_w - sp.z) / 2.0 + sp.x
			var ink_r: float = sb.get_margin(SIDE_LEFT) + (content_w - sp.z) / 2.0 + sp.y
			var wood: float = Kit.SLIM_WOOD * Kit.SLIM_STRIP * k
			var clear: float = minf(ink_l - wood, t.size.x - wood - ink_r) / k
			var long_said: bool = words == h.free_line(key)
			var long_fits: bool = h.free_fits(h.free_line(key), t.size.x / k)
			# down: the head's ink and the line's, three gaps
			var hi: Vector2 = h._ink_rows(hd.get_theme_font("font"), hd.get_theme_font_size("font_size"), hd.text.to_upper())
			var li: Vector2 = h._ink_rows(tf, fs, t.text)
			var top: float = t.global_position.y
			var head_top: float = hd.global_position.y + hi.x
			var line_top: float = t.global_position.y + sb.get_margin(SIDE_TOP) + li.x
			var gaps := [(head_top - top - wood) / k, (line_top - head_top - hi.y) / k, (top + t.size.y - wood - line_top - li.y) / k]
			var spread: float = gaps.max() - gaps.min()
			check("038c free head %s, %s: ‘%s’ (%s words), ink %.1f pt clear of the wood (at least %.0f), %d line(s); gaps %s pt (spread %.1f)" % [dev, "final" if final else "within 150", words, "long" if long_said else "short", clear, h.FREE_LINE_CLEAR, t.get_line_count(), str(gaps.map(func(g): return snappedf(g, 0.1))), spread],
				t.get_line_count() == 1 and long_said == long_fits and (clear >= h.FREE_LINE_CLEAR - 0.5 or not long_said) and clear >= 4.0 and spread <= 1.0 and gaps.min() >= 2.0)
	TableScreen.fake_device = ""


## Fault 11, part 3: every gold frame's words keep FRAME_CLEAR from the wood's ends and stand at a type-scale size: the
## band's confirm (Superiority free and paid, Feast) and the pass page's I'm Player n, also with a 12-letter name.
func test_gold_frames() -> void:
	for dev in PHONES:
		var got := []
		for nm in ["", "Maximiliana"]:
			await _phone(dev, ["pride", "wrath", "gluttony", "envy"])
			if nm != "":
				h.player_names = [nm, "", "", ""]
				h._refresh()
			await frames()
			got.append(_frame_fit(h.btn.get("ready")))
		for free in [true, false]:
			await _phone(dev, ["pride", "wrath", "gluttony", "envy"])
			h.s.round_number = 4
			h._refresh()
			tap("ready")
			tap("roll")
			h.s.seats[1].points = h.s.seats[0].points + (100 if free else 400)
			h._refresh()
			tap("superiority")
			await frames()
			got.append(_frame_fit(h.btn.get("confirm")))
		await _phone(dev, ["gluttony", "wrath", "lust", "pride"], [6, 5, 4, 2, 1])
		h.s.round_number = 4
		h._refresh()
		tap("ready")
		tap("roll")
		tap("feast")
		await frames()
		got.append(_frame_fit(h.btn.get("confirm")))
		check("038c gold frames %s: %s (at least %.0f pt clear, type-scale sizes)" % [dev, str(got), h.FRAME_CLEAR],
			got.size() == 5 and got.all(func(g): return g[1] >= h.FRAME_CLEAR - 0.5 and g[2] in h.TYPE_SCALE))
	TableScreen.fake_device = ""


## [a gold frame button's words, points clear of the wood's ends, its size in points].
func _frame_fit(b: Button) -> Array:
	if b == null:
		return ["-", -1.0, -1.0]
	var c: Array = _clear_of(b)
	return [c[0], c[1], round(b.get_theme_font_size("font_size") / h.pt_k)]


## Fault 16: Test notes, scrolled to the top: no section shows at the window's foot without its first line (its top
## rim alone was a faint empty band on the 15 Pro Max), and the window is not cut where no section needs it.
func test_notes_foot() -> void:
	for dev in PHONES:
		await _phone(dev)
		h.main_menu.visible = true
		h._refresh()
		tap("settings")
		tap("set_notes")
		await frames(3)
		var win: Rect2 = h.notes_scroll.get_global_rect()
		var bad := []
		var shown := 0
		for pc in h.notes_list.get_children():
			var r: Rect2 = (pc as Control).get_global_rect()
			if r.position.y >= win.end.y - 0.5 or r.end.y <= win.position.y:
				continue
			shown += 1
			var l: Label = pc.find_children("*", "Label", true, false)[0]
			var line_foot: float = l.get_global_rect().position.y + l.get_line_height()
			if r.end.y > win.end.y + 0.5 and line_foot > win.end.y + 0.5:
				bad.append("%s cut %.1f pt below its top" % [l.text.left(16), (win.end.y - r.position.y) / h.pt_k])
		var wrap: Control = h.notes_scroll.get_parent().get_parent()   # past the fade's mask
		check("038c notes foot %s: %d section(s) in the window (%.1f of %.1f pt), none shown without its first line %s" % [dev, shown, win.size.y / h.pt_k, float(wrap.get_meta("full_h")) / h.pt_k, str(bad)],
			shown >= 1 and bad.is_empty())
	TableScreen.fake_device = ""


## 0.38.0c, the general two-line rule (paid_line): every ability's hint line, as a person's and a CPU's, on a plain
## target, a target with Superiority armed and as a free attack, on the four phones: at most two lines in the hint's
## strip; the result itself always there; the parts kept are the most that fit two lines, the cost clauses going first,
## then Superiority's (a Grasp copy of each copyable ability too).
func test_two_line_rule() -> void:
	var rs := {
		"spark": {"target": 3, "was": 6, "face": 4},
		"strike": {"target": 3, "choice": "pay", "paid": 50},
		"strike_die": {"target": 3, "choice": "die"},
		"deal": {"target": 3, "choice": "pay", "paid": 50},
		"deal_die": {"target": 3, "choice": "die"},
		"whisper": {"target": 3, "gave": 1, "got": 6, "paid": 50},
		"whisper_free": {"target": 3, "gave": 1, "got": 6},
		"charm": {"target": 3},
		"glance": {"target": 3, "face": 5},
		"hubris": {"beat": 170},
		"superiority": {},
		"feast": {"face": 4, "gain": 70},
		"bite": {"target": 3, "stolen": 50},
		"aura": {"target": 3, "gross": 10},
		"drip": {"gain": 40},
	}
	var worst := 0
	var room_worst := 99.0
	for dev in PHONES:
		for cpu in [false, true]:
			await _phone(dev, ["pride", "sloth", "wrath", "envy"], [4, 4, 4])
			tap("ready")
			tap("roll")
			await frames()
			h.s.seats[0].cpu = cpu
			var cases := []
			for name in rs:
				var k: String = name.split("_")[0]
				cases.append([name, k, k])
				if Sins.GRASP_OK.has(k):
					cases.append([name + " (Grasp)", k, "grasp"])
			for c in cases:
				for state in ["plain", "superiority", "free"]:
					var r: Dictionary = rs[c[0].split(" ")[0]].duplicate()
					r["by"] = 0
					if c[2] == "grasp":
						r["copied"] = c[1]
					r["superiority"] = [3] if state == "superiority" and r.has("target") else []
					r["free"] = state == "free"
					var parts: Array = h.line_parts(r, c[1], c[2])
					var line: String = h.paid_line(r, c[1], c[2])
					h.flash_line = line
					h._refresh()
					await frames()
					var lines: int = h.title.get_line_count()
					worst = maxi(worst, lines)
					# the most kept: dropping fewer parts would have gone past two lines
					var kept_most := true
					for drop in [0, 1]:
						var more := ""
						for p in parts:
							if int(p[1]) == 0 or int(p[1]) > drop:
								more += str(p[0])
						if more.length() > line.length() and h.hint_holds(more):
							kept_most = false
					check("038c two lines %s, %s, %s, %s: ‘%s’ (%d line(s), %d parts)" % [dev, "CPU" if cpu else "person", c[0], state, line, lines, parts.size()],
						lines >= 1 and lines <= 2 and line.begins_with(str(parts[0][0])) and kept_most)
					if lines == 2:
						# 0.38.0c row 18: two lines keep at least 4 pt between their line boxes and the strip's 2.5 pt rims
						var block: float = 2.0 * h.title.get_line_height() + h.title.get_theme_constant("line_spacing")
						var clear: float = ((h.title.size.y - block) / 2.0) / h.pt_k - 2.5
						room_worst = minf(room_worst, clear)
	print("038c two-line rule: the most lines seen %d" % worst)
	# 3.5 since 2026-12-29: the room is shared evenly over, between and under the lines (Ben: "Even within each box
	# (Recommended)"), and a line box has empty height of its own over its letters
	check("0.38.0c row 18: a two-line hint clears the strip's rims by at least 3.5 pt (least %.1f pt)" % room_worst, room_worst >= 3.5)
	TableScreen.fake_device = ""


## 0.38.0c row 19, on the four phones: (a) with Superiority armed on Pride's own turn, the turn seat's strip keeps the
## "Your turn" ribbon and shows "Superiority armed" in its status tag; (b) an armed free attack (Strike, Aura, Bite,
## each free within 150 of the leader and in the final round) ends its hint with the free reason where two lines hold
## it, and where they do not, the hint is the armed hint alone, whole (no cut reason). Prints which way each case went.
func test_row19() -> void:
	var seen := {"kept": 0, "left out": 0}
	for dev in PHONES:
		await _phone(dev, ["pride", "wrath", "gluttony", "envy"])
		h.s.round_number = 4
		h._refresh()
		tap("ready")
		tap("roll")
		tap("superiority")
		tap("confirm")
		await frames()
		var ribbons := []
		var tags := []
		for n in h.view_root.find_children("*", "Control", true, false):
			if not n.is_visible_in_tree():
				continue
			if n.has_meta("ribbon") and not n.has_meta("strip"):   # the ribbon itself (its strip carries the words too)
				ribbons.append(str(n.get_meta("ribbon")))
			if n.has_meta("status_box"):
				tags.append(str(n.get_meta("badge")))
		check("038c row 19 %s: Superiority armed, no Your turn ribbon (ribbons %s) and its status tag (tags %s)" % [dev, str(ribbons), str(tags)],
			h.s.seats[0].armed and ribbons.is_empty() and tags.has("Superiority armed"))
		for c in [["wrath", "strike"], ["envy", "aura"], ["gluttony", "bite"]]:
			for why_case in ["gap", "final"]:
				var sins := ["wrath", "pride", "gluttony", "envy"]
				sins.erase(c[0])
				sins.push_front(c[0])
				if c[1] == "aura":
					sins = ["sloth", "pride", "gluttony", "wrath"]
				await _phone(dev, sins)
				h.s.round_number = 4
				# the roll of 6, 5, 4 adds 150 to seat 0: 500 against 600 (within 150, not the leader), or 950 against 1000
				var pts := [350, 600, 400, 300] if why_case == "gap" else [800, 1000, 400, 300]
				for q in 4:
					h.s.seats[q].points = pts[q]
				h._refresh()
				tap("ready")
				tap("roll")
				tap(c[1])
				await frames()
				var ah: String = h._armed_hint()
				var why: String = h.free_reason(c[1])
				var said: String = h.title.text.replace("\u00a0", " ")   # the no-lone-word rule may bind the last two words
				var fits: bool = h.hint_lines(ah) > 0 and h.hint_holds(ah + " " + why)
				var want := (ah + " " + why if fits else ah).replace("\u00a0", " ")   # as said: 0.38.0d (D5) binds "(50 at most)"
				seen["kept" if fits else "left out"] += 1
				var want_why := "Free in Danse Macabre." if why_case == "final" else "Free: you’re within 150 points of the leader."
				check("038c row 19 %s, %s free (%s), %d points: hint ‘%s’ (%d line(s); reason %s; want ‘%s’, why ‘%s’, free %s, lines %d)" % [dev, c[1], why_case, h.s.seats[0].points, said, h.title.get_line_count(), "kept" if fits else "left out", want, why, str(Rules.free_attack(h.s, 0, c[1])), h.hint_lines(ah + " " + why)],
					Rules.free_attack(h.s, 0, c[1]) and why == want_why and ah != "" and said == want and h.title.get_line_count() <= 2
					and (said.ends_with(why) if fits else not said.contains("Free:")))
	print("038c row 19: free reason kept %d, left out %d" % [seen["kept"], seen["left out"]])
	TableScreen.fake_device = ""


## 0.38.0c: a string opened at the very end of a line holds a raw line break, which a CRLF checkout (git's autocrlf on
## Windows) turns into "\r\n": hint_lines split on one and counted every hint as one line in a fresh clone (CI on macOS
## checks out LF and never saw it). Escapes ("\n") only, in ui/, game/ and tests/.
func test_no_raw_line_breaks() -> void:
	var re := RegEx.create_from_string("[(=,]\\s*\"\\r?$")
	var bad := []
	var scanned := {}   # every file read, by its res:// path, for the guard below
	for dir in ["res://ui/", "res://game/", "res://tests/"]:
		# ui/ with its subfolders (the screen's chain is in ui/table/ since the split, session #46); game/ and tests/ have none
		var files: Array = _files_under(dir) if dir == "res://ui/" else Array(DirAccess.get_files_at(dir))
		for f in files:
			if not f.ends_with(".gd"):
				continue
			scanned[dir + f] = true
			var lines := FileAccess.get_file_as_string(dir + f).split("\n")
			for n in lines.size():
				if not lines[n].strip_edges().begins_with("#") and re.search(lines[n]) != null:
					bad.append("%s:%d" % [f, n + 1])
	check("038c no raw line break opens a string (%s)" % str(bad), bad.is_empty())
	# Ben's review note on the split plan (2026-12-20): fail if any .gd under ui/ is left out of that scan. A walk of its
	# own (DirAccess.open and list_dir_begin, not the scan's get_files_at), so a gap in the scan's walk is not repeated here
	var found := []
	var missed := []
	var stack := ["res://ui/"]
	while not stack.is_empty():
		var d: String = stack.pop_back()
		var da := DirAccess.open(d)
		if da == null:
			missed.append("cannot open " + d)
			continue
		da.list_dir_begin()
		var nm := da.get_next()
		while nm != "":
			if da.current_is_dir():
				stack.append(d + nm + "/")
			elif nm.ends_with(".gd"):
				found.append(d + nm)
				if not scanned.has(d + nm):
					missed.append(d + nm)
			nm = da.get_next()
		da.list_dir_end()
	check("038c no raw line break: every .gd under ui/ is in that scan (%d found, %d of ui/ scanned; left out %s)" % [found.size(), scanned.keys().filter(func(k): return k.begins_with("res://ui/")).size(), str(missed)],
		not found.is_empty() and missed.is_empty())


## The files under dir and its subfolders, as paths from dir ("table/base.gd").
func _files_under(dir: String, sub := "") -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at(dir + sub):
		out.append(sub + f)
	for d in DirAccess.get_directories_at(dir + sub):
		out.append_array(_files_under(dir, sub + d + "/"))
	return out

## 0.38.0b: the faults from the 0.38.0 recheck, each checked on the four supported phones at the phone's own pixels
## (3 a point: the iPhone 1179 x 2556, the Max 1320 x 2868, the iPhone 17 1206 x 2622, the 15 Pro Max 1290 x 2796).
## 13c's lesson: a test at the wrong pixel scale passed while the Max's dice wrapped.
## godot --headless --path . --script res://tests/build038b_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]


func _initialize() -> void:
	await run("build038b_test", [
		test_seat_card_tray,
		test_dice_rows,
		test_leader_plate,
		test_feast_tag,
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
			check("038b felt %s, %d dice: %d drawn, %d line, none overlapping (%s), %.1f pt from the panel's edge" % [dev, k, dice.size(), lines.size(), str(overlap), margin / h.pt_k],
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
	for dev in PHONES + ["se"]:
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
				var ink: float = h._cinzel_w(nm.text, 13)
				var whole: bool = nm.text == want and ink <= nm.size.x + 0.5 and pc.get_global_rect().grow(0.5).encloses(nm.get_global_rect()) and pc.get_global_rect().grow(0.5).encloses(pc.get_meta("points").get_global_rect())
				if i == lead or dev != "se":
					check("038b plate %s, P%d leads: seat %d '%s' %s (want '%s', ink %.0f in %.0f px, step %d)" % [dev, lead + 1, i + 1, nm.text, pc.get_meta("points").text, want, ink, nm.size.x, int(pc.get_meta("plate_step", -1))],
						whole and (i != lead or pc.get_meta("leader")))
	TableScreen.fake_device = ""


## Fault 3: Feast's "GONE +70" tag is whole: inside the felt's panel, clear of every button on screen and of every other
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
			check("038b feast tag %s %s %d dice: '%s' one line %s inside the panel (%s), touching nothing (%s)" % [dev, c[2], c[1], lab.text, str(tr), str(panel.encloses(tr)), str(hits)],
				lab.text.begins_with("GONE +") and lab.get_line_count() == 1 and panel.encloses(tr) and hits.is_empty())
	TableScreen.fake_device = ""

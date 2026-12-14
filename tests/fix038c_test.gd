## 0.38.0c fix round (Ben's cards, 2026-12-14): R1 the compact cards centered on the screen's width, R2 the Grasp-Feast
## confirm inside the board's frame, F3 a THIS TURN row for every ability used and for Superiority's loss, the win
## table's names at one size, and the seven Purgatory windows. Each on the four supported phones at the phone's own
## pixels (3 a point), as build038b_test does.
## godot --headless --path . --script res://tests/fix038c_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]
const SINS := ["wrath", "lust", "gluttony", "pride", "greed", "envy", "sloth"]


func _initialize() -> void:
	await run("fix038c_test", [
		test_compact_center,
		test_grasp_confirm,
		test_turn_rows,
		test_win_names,
		test_purgatory_window,
	])


## A screen at the phone's own pixels (setup, as screen(): no deal), as many seats as the Sins given.
func _at(dev: String, sins: Array) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	await screen(null, 1, true, sins, int(d.h * 3.0), int(d.w * 3.0))
	h.rng = Faces.new([])


## tools/audit_shots.gd's _mock: round 4, points and last rolls set, the seat to play, the dice scripted.
func _mock(seat: int, faces: Array, more := Callable(), dice := [5, 3, 3, 5]) -> void:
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


## R1: the compact card's panel, centered on the screen's width within 2 px: [left, right, screen width, ok].
func _centered(card: Control) -> Array:
	var pcs: Array = card.find_children("*", "PanelContainer", true, false).filter(func(p): return p.is_visible_in_tree())
	if pcs.is_empty():
		return [-1.0, -1.0, h.size.x, false]
	var r: Rect2 = pcs[0].get_global_rect()
	var sw: float = h.get_global_rect().size.x
	var x0: float = h.get_global_rect().position.x
	var left: float = r.position.x - x0
	var right: float = x0 + sw - r.end.x
	# within 2 px (under 1 pt at 3 a point): the CenterContainer floors its offset, so a card of fractional width sits up
	# to 2 px left of center (the Max: 33.0 and 34.2); 0.38.0's place came from the same container
	return [snappedf(left, 0.1), snappedf(right, 0.1), sw, absf(left - right) < 2.0 and left > 0.0]


## R1: the Menu card and every confirm through _pb_compact (Restart on the turn page; New match from the main menu's
## saved choice) centered on the screen's width; on the turn page the Menu still stands over the felt's height.
func test_compact_center() -> void:
	for dev in PHONES:
		await _at(dev, ["wrath", "lust", "gluttony", "pride"])
		await _mock(0, [6, 5, 4])
		tap("ready")
		tap("roll")
		tap("menu")
		await frames()
		var m: Array = _centered(h.game_menu)
		var felt: Rect2 = h.table_node.get_global_rect() if h.table_node != null else Rect2()
		var pc: Array = h.game_menu.find_children("*", "PanelContainer", true, false).filter(func(p): return p.is_visible_in_tree())
		var covers: bool = not pc.is_empty() and pc[0].get_global_rect().position.y <= felt.position.y + 1.0 and pc[0].get_global_rect().end.y >= felt.end.y - 1.0
		check("R1 %s Menu card: %s px clear left, %s right of %d (centered within 2 px), over the felt's height %s" % [dev, m[0], m[1], int(m[2]), str(covers)], m[3] and covers)
		tap("menu_restart")
		await frames()
		var c: Array = _centered(h.confirm_card)
		check("R1 %s restart confirm: %s px left, %s right (centered within 2 px)" % [dev, c[0], c[1]], c[3])
	TableScreen.fake_device = ""


## R2: the Grasp copy of Feast confirms with "Lose the 4, +50 after Grasp"; the label's ink keeps at least 5 pt from the
## wood's ends (inside the fleurs), and Cancel and the gold frame sit inside the board's frame, on the four phones.
## Slow Drip's Grasp copy measured the same way (it keeps "Slow Drip: +20 after Grasp" where it fits).
func test_grasp_confirm() -> void:
	for dev in PHONES:
		for copy in ["feast", "drip"]:
			await _at(dev, ["envy", "gluttony" if copy == "feast" else "sloth", "wrath", "pride"])
			# Slow Drip is copied only on a roll under drip_under (150): 6, 4, 2, 1, 1 scores 100
			# a Slow Drip copy picked from two is used at once (it needs no choice): its confirm is up when it is Grasp's one
			# copy, so Spark is logged only before a Feast (the audit's c73)
			await _mock(0, [6, 5, 4, 2, 1] if copy == "feast" else [6, 4, 2, 1, 1], func():
				if copy == "feast":
					h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
				h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": copy}))
			tap("ready")
			tap("roll")
			tap("grasp")
			await frames()
			if h.btn.has("copy_" + copy) and can_tap("copy_" + copy):
				tap("copy_" + copy)
				await frames()
			var g: Button = h.btn.get("confirm")
			var cancel: Button = h.btn.get("back")
			if g == null or cancel == null or not g.is_visible_in_tree():
				check("R2 %s %s copy: the confirm and Cancel are up (%s; options %s, %s: ‘%s’, roll %s)" % [dev, copy, str(h.btn.keys()), str(Rules.grasp_seen(h.s)), copy, Rules.block(h.s, "grasp", {"key": copy}), str(h.s.seats[0].last_roll)], false)
				continue
			var fs: int = g.get_theme_font_size("font_size")
			var ink: float = g.get_theme_font("font").get_string_size(g.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var clear: float = (g.size.x - 2.0 * Kit.wood("frame_gold", g.size.y) - ink) / 2.0 / h.pt_k
			var felt: Rect2 = h.table_node.get_global_rect()
			var inner: Rect2 = felt.grow(-h.RIM_PT * h.pt_k)
			var cr: Rect2 = cancel.get_global_rect()
			var gr: Rect2 = g.get_global_rect()
			var want: String = "Lose the 4, +50 after Grasp" if copy == "feast" else "Slow Drip: +%d after Grasp" % (int(h.s.cfg.drip_gain) - Rules.cost_now(h.s, 0, "grasp"))
			check("R2 %s %s copy: ‘%s’ at %.0f pt, ink %.1f pt clear of the wood’s ends (at least 5), gold %s and Cancel %s inside the board’s frame %s" % [dev, copy, g.text, round(fs / h.pt_k), clear, str(gr.position.round()), str(Rect2(cr.position.round(), cr.size.round())), str(Rect2(inner.position.round(), inner.size.round()))],
				g.text == want and clear >= 5.0 and inner.encloses(cr) and inner.encloses(gr))
	TableScreen.fake_device = ""


## F3: the ledger's rows after an ability: [labels], and whether they add up to THIS TURN.
func _rows() -> Array:
	var led: Dictionary = h.ledger(h.s.turn)
	var run := int(led.from)
	for r in led.rows:
		run += int(r[1])
	return [led.rows.map(func(r): return "%s %s" % [r[0], TableScreen._signed_line(int(r[1]))]), run == int(led.total)]


## The breakdown line under the score bar, or "".
func _breakdown() -> String:
	var bd: Array = h.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("breakdown") and l.is_visible_in_tree())
	return bd[0].text if not bd.is_empty() else ""


## F3: Bite on an armed Pride (the audit's c36): a Bite row and a Superiority −20 row; a free Strike that lends a die (a
## use that changes no points): its row at 0; Superiority armed by Pride herself: its own row. Each adds up, and the
## breakdown under the bar names every row, on the four phones.
func test_turn_rows() -> void:
	for dev in PHONES:
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		tap("ready")
		tap("roll")
		var before: int = h.s.seats[0].points
		tap("bite")
		tap("target3")
		await frames()
		var r: Array = _rows()
		var bd: String = _breakdown()
		var net: int = h.s.seats[0].points - before
		var sup_row: String = "Superiority −%d" % int(h.s.cfg.superiority_loss)
		var bite_row: Array = r[0].filter(func(x): return str(x).begins_with("Bite "))
		var bite_n: int = net + int(h.s.cfg.superiority_loss)
		check("F3 %s Bite on an armed Pride: rows %s (Bite %s, %s, net %d), add up %s, breakdown ‘%s’" % [dev, str(r[0]), TableScreen._signed_line(bite_n), sup_row, net, str(r[1]), bd],
			r[1] and bite_row == ["Bite " + TableScreen._signed_line(bite_n)] and r[0].has(sup_row) and bd.contains(sup_row) and bd.contains(bite_row[0] if not bite_row.is_empty() else "-"))
		# Superiority armed by Pride on her own turn: its own row (0 when free), no loss row
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		await _mock(3, [6, 5, 4, 2, 1])
		tap("ready")
		tap("roll")
		tap("superiority")
		tap("confirm")
		await frames()
		var r2: Array = _rows()
		check("F3 %s Superiority armed: rows %s, one Superiority row, add up %s, breakdown ‘%s’" % [dev, str(r2[0]), str(r2[1]), _breakdown()],
			r2[1] and r2[0].filter(func(x): return str(x).begins_with("Superiority ")).size() == 1 and _breakdown().contains("Superiority "))
	TableScreen.fake_device = ""


## Item 4: every name in the win table at one font size, unless a name does not fit its column at 16 pt (then it alone
## steps down); with the widest names the table can show (a lone person's "YOU · GLUTTONY", and P1 · GLUTTONY as in
## the audit's e41), on the four phones. The win page as the tests build it (table_stage9_11_test's).
func test_win_names() -> void:
	for dev in PHONES:
		for lone in [false, true]:
			await _at(dev, ["gluttony", "lust", "pride", "wrath"])
			tap("deal")
			if lone:
				for i in [1, 2, 3]:
					h.s.seats[i].cpu = true
			h.s.seats[0].points = 1110
			h.s.winner = 0
			h.s.phase = Rules.OVER
			h.view = "turn"
			h._refresh()
			await frames()
			var names: Array = []
			for row in h.page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("win_row")):
				var l: Label = row.get_child(0)
				var at16: float = h._cinzel_w(l.text.to_upper(), 16)
				names.append([l.text, l.get_theme_font_size("font_size"), at16 <= float(l.get_meta("name_max_px")) + 0.5])
			var fit_sizes: Array = names.filter(func(n): return n[2]).map(func(n): return n[1])
			var same: bool = fit_sizes.all(func(z): return z == fit_sizes[0]) and fit_sizes[0] == h.fpx(16) if not fit_sizes.is_empty() else false
			var small_ok: bool = names.filter(func(n): return not n[2]).all(func(n): return n[1] < h.fpx(16))
			check("4 %s win names%s: %s (name, size px, fits at 16); every name that fits at 16 is at 16 (%d px)" % [dev, " (lone person)" if lone else "", str(names), h.fpx(16)],
				names.size() == 4 and same and small_ok)
	TableScreen.fake_device = ""


## Item 5: a seat in Purgatory shows its Sin's <sin>_purgatory.png in its window (the turn player's on the fall and while
## staying; a rival held), the plain window under it hidden; an escaped seat shows <sin>_window.png and no Purgatory
## layer; and every Sin's Purgatory picture loads (640 x 820, the window's size) and is drawn no larger than its pixels.
func test_purgatory_window() -> void:
	for sn in SINS:
		var t: Texture2D = load(TableScreen.purgatory_path(sn))
		var w: Texture2D = load("res://assets/art/runtime/sins/%s_window.png" % sn)
		check("5 %s_purgatory.png loads at %s, the window’s size %s" % [sn, str(t.get_size() if t != null else "-"), str(w.get_size())], t != null and t.get_size() == w.get_size() and t.get_size() == Vector2(640, 820))
	for dev in PHONES:
		# the fall
		await _at(dev, ["wrath", "lust", "envy", "pride"])
		tap("deal")
		h.s.rng = Faces.new([1, 2, 3])
		tap("ready")
		tap("roll")
		await frames()
		check("5 %s fall: %s" % [dev, _window_says(0)], h.s.seats[0].purgatory and _window_says(0) == "purgatory wrath_purgatory.png")
		# staying, and a held rival
		await _at(dev, ["wrath", "lust", "envy", "pride"])
		tap("deal")
		h.s.seats[0].purgatory = true
		h.s.seats[2].purgatory = true
		h.s.seats[2].last_roll = [1, 3, 2]
		h.s.rng = Faces.new([5, 6, 4])   # no 1, 2 or 3: still in Purgatory (one low die frees, the final rule set)
		h._refresh()
		tap("ready")
		tap("roll")
		await frames()
		check("5 %s staying: %s; the held rival: %s; a seat not in Purgatory: %s" % [dev, _window_says(0), _window_says(2), _window_says(1)],
			h.s.seats[0].purgatory and _window_says(0) == "purgatory wrath_purgatory.png" and _window_says(2) == "purgatory envy_purgatory.png" and _window_says(1) == "window lust_window.png")
		# the escape
		await _at(dev, ["wrath", "lust", "envy", "pride"])
		tap("deal")
		h.s.seats[0].purgatory = true
		h._refresh()
		h.s.rng = Faces.new([5, 2, 4])
		tap("ready")
		tap("roll")
		await frames()
		check("5 %s escape: %s" % [dev, _window_says(0)], not h.s.seats[0].purgatory and _window_says(0) == "window wrath_window.png")
		# no larger than its pixels: the Purgatory layer's drawn size
		var held: Control = null
		await _at(dev, ["wrath", "lust", "envy", "pride"])
		tap("deal")
		h.s.seats[2].purgatory = true
		h._refresh()
		tap("ready")
		await frames()
		var b: Button = h.btn.get("sin2")
		held = b.get_meta("held") if b != null and b.has_meta("held") else null
		var drawn: Vector2 = held.get_global_rect().size if held != null else Vector2(-1, -1)
		check("5 %s the Purgatory window drawn %s px from 640 x 820, mipmapped" % [dev, str(drawn.round())],
			held != null and drawn.x <= 641.0 and drawn.y <= 821.0 and held.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	TableScreen.fake_device = ""


## What a seat's window draws at full strength: "purgatory <file>" (its Purgatory layer up, the plain window hidden) or
## "window <file>" (the plain window, no Purgatory layer), else what is wrong.
func _window_says(i: int) -> String:
	var b: Button = h.btn.get("sin%d" % i)
	if b == null:
		return "no window"
	var art: Control = b.get_child(0)
	var held: Control = b.get_meta("held") if b.has_meta("held") else null
	if held != null and held.visible and held.modulate.a >= 0.99:
		var path: String = held.tex.resource_path.get_file() if held.tex != null else "none"
		return ("purgatory " + path) if not art.visible else "purgatory %s over a visible %s" % [path, art.tex.resource_path.get_file()]
	if held != null and held.modulate.a > 0.01:
		return "purgatory layer at %.2f" % held.modulate.a
	return "window " + (art.tex.resource_path.get_file() if art.tex != null else "none")

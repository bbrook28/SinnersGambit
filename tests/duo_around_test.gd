## #106: the unfolded Duo held sideways: the table in the middle, the players around it in turn order (Ben's cards,
## 2026-12-24: "Around the table (Recommended)", "Looks right (Recommended)", "Yes, there (Recommended)", "Drop it there
## (Recommended)", "Break after sentence (Recommended)", "Middle of screen (Recommended)", "As wide as table
## (Recommended)", "Move it aside (Recommended)", "Keep it low (Recommended)"), and no other screen laid out so.
## godot --headless --path . --script res://tests/duo_around_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Practice = preload("res://ui/practice.gd")
const MatchSave = preload("res://ui/match_save.gd")
const DEV := "duo_open_side"
const SINS4 := ["gluttony", "lust", "wrath", "pride"]
## What a learner taps at each lesson that asks for a tap (tests/practice_test.gd play(), Bite at the last turn too).
const TAPS := {"s02": "roll", "s05": "buy", "s08": "pass", "s12": "roll", "s13": "feast", "s14": "confirm", "s15": "pass",
	"s16": "roll", "s19": "pass", "s20": "roll", "s22b": "pass", "s24": "choose_points", "s26a": "roll", "s26": "bite",
	"s27": "pick0", "s28": "pass", "s32": "roll", "s33": "bite", "s33b": "pick0", "s33c": "pass"}


func _initialize() -> void:
	MatchSave.path = "user://duo_around_test_match.json"
	Practice.practice_path = "user://duo_around_test_practice.json"
	for p in [MatchSave.path, Practice.practice_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	await run("duo_around_test", [test_frames, test_only_this_screen, test_badge, test_no_panel, test_fall_hint, test_tags,
		test_rival_dim, test_cpu_name, test_lessons, test_tips, test_tips_off_dice, test_fall_tip])


## The table with this many players, the turn begun.
func _table(n: int, faces := [6, 5, 4], more := Callable()) -> void:
	await table_at(DEV, 0, faces, SINS4.slice(0, n), more)
	await frames(2)


func test_frames() -> void:
	for n in [2, 3, 4]:
		await _table(n)
		var f: Dictionary = h.lay
		var bad := []
		if not (f.get("around", false) and f.land and not f.get("side_col", true)):
			bad.append("around %s, land %s, side_col %s" % [f.get("around"), f.land, f.get("side_col")])
		f.row = f.menu.merge(f.bottom)   # the Menu beside the big button (Ben's card "Beside Roll (Recommended)", 2026-12-29)
		for k in ["table", "hint", "tokens", "row"]:
			if absf(f[k].size.x - 430.0) > 0.01 or absf(f[k].get_center().x - f.w / 2.0) > 0.01:
				bad.append("%s %s is not 430 wide in the middle of %.1f" % [k, f[k], f.w])
		if not (f.table.end.y <= f.hint.position.y and f.hint.end.y <= f.tokens.position.y and f.tokens.end.y <= f.bottom.position.y and f.bottom.end.y <= f.h - 7.99):
			bad.append("the middle column is out of order")
		var cols: Array = f.cols.map(func(c): return c.column)
		var mid: Rect2 = f.table.merge(f.bottom)
		for i in n:
			if cols[i].intersects(mid) or cols[i].position.x < 15.99 or cols[i].end.x > f.w - 15.99 or cols[i].end.y > f.h - 7.99 or cols[i].position.y < f.bar.end.y:
				bad.append("seat %d at %s" % [i + 1, cols[i]])
			for j in i:
				if cols[i].intersects(cols[j]):
					bad.append("seats %d and %d overlap" % [j + 1, i + 1])
			for k in ["window", "panel", "plate", "dice"]:
				if not cols[i].grow(0.01).encloses(f.cols[i][k]):
					bad.append("seat %d's %s leaves its column" % [i + 1, k])
			if f.cols[i].strip.position.x < cols[i].position.x or f.cols[i].strip.end.x > cols[i].end.x or f.cols[i].strip.position.y < cols[i].end.y - 0.01:
				bad.append("seat %d's row is not under it" % (i + 1))
		# the turn goes round the table clockwise: left, then right (top before bottom), then back to the left
		var left: Array = cols.map(func(c): return c.get_center().x < f.w / 2.0)
		if left != [true, false, false, true].slice(0, n) or (n > 2 and cols[1].position.y >= cols[2].position.y) or (n == 4 and cols[0].position.y >= cols[3].position.y):
			bad.append("order %s %s" % [left, cols])
		var p: Array = layout_problems()
		check("%d players: the table in the middle, the players around it, nothing off the screen %s %s" % [n, str(bad), str(p).left(300)], bad.is_empty() and p.is_empty())
	TableScreen.fake_device = ""


func test_only_this_screen() -> void:
	var bad := []
	for dev in TableScreen.DEVICES:
		if dev == DEV:
			continue
		await table_at(dev, 0, [6, 5, 4])
		if h.lay.get("around", true) or h.lay.get("side_col") != h.lay.land:
			bad.append(dev)
	check("no other of the %d test sizes is laid out so, and each held sideways keeps its controls' column (%s)" % [TableScreen.DEVICES.size() - 1, str(bad)], bad.is_empty())
	TableScreen.fake_device = ""


func test_badge() -> void:
	await _table(4)
	var badge: Rect2 = h.round_plaque.get_global_rect()
	var off: float = (badge.get_center().x - h.get_global_rect().get_center().x) / h.pt_k
	var clear: bool = not badge.intersects(h.help_btn.get_global_rect()) and not badge.intersects(h.table_node.get_global_rect())
	for i in 4:
		clear = clear and not badge.intersects(h.panels[i].window.get_global_rect())
	check("the round badge is centered at the top (%.2f points off), clear of the Menu, the windows and the table" % off, absf(off) < 0.5 and clear)
	await _table(4, [6, 5, 4], func(): Rules.add_points(h.s, 1, 400))
	var fin: Rect2 = h.final_label.get_global_rect().merge(h.final_beat.get_global_rect())
	off = (fin.get_center().x - h.get_global_rect().get_center().x) / h.pt_k
	check("‘%s’ is centered there too (%.2f points off), clear of the Menu" % [h.final_shown, off],
		h.final_box.visible and absf(off) < 0.5 and not h.final_box.get_global_rect().intersects(h.help_btn.get_global_rect()))
	# #108 (Ben's card "As wide as table (Recommended)")
	var tbl: Rect2 = h.table_node.get_global_rect()
	fin = h.final_box.get_global_rect()
	check("it is as wide as the table (%.1f of %.1f points)" % [fin.size.x / h.pt_k, tbl.size.x / h.pt_k], absf(fin.size.x - tbl.size.x) < 1.5 and absf(fin.position.x - tbl.position.x) < 1.5)
	var words_w: float = h.final_label.get_parent().get_combined_minimum_size().x
	check("its words fit inside it (%.1f of %.1f points)" % [words_w / h.pt_k, fin.size.x / h.pt_k], words_w <= fin.size.x - 16.0 * h.pt_k)
	TableScreen.fake_device = ""


func test_no_panel() -> void:
	for d in [[DEV, false], ["ipad_side", true], ["iphone_side", true], ["duo_folded_side", true]]:
		await table_at(d[0], 0, [6, 5, 4])
		check("%s: the abilities beside the table: %s" % [d[0], d[1]], (h.side_panel != null) == d[1])
	TableScreen.fake_device = ""


## The hint's drawn lines, as the player reads them.
func _hint_lines() -> Array:
	var t: Label = h.title
	var out := []
	var y := -INF
	for i in t.text.length():
		var c: String = t.text[i]
		if c == "\n":
			continue
		var at: float = t.get_character_bounds(i).position.y
		if at > y + 1.0:
			out.append("")
			y = at
		out[-1] += c
	return out.map(func(l): return l.replace("\u00a0", " ").strip_edges())


func test_fall_hint() -> void:
	var next := "Next turn, roll at least one 1, 2, or 3 to get out."
	await _table(4, [1, 2, 3])
	h.s.seats[1].points = 640   # under 700: no price of Danse Macabre
	tap("roll")
	await frames(2)
	check("a fall: the hint breaks after its first sentence %s" % str(_hint_lines()), _hint_lines() == ["You were sent to Purgatory.", next])
	await _table(4, [6, 6, 5], func(): h.s.seats[0].purgatory = true)
	tap("roll")
	await frames(2)
	check("still in: the same %s" % str(_hint_lines()), _hint_lines() == ["You’re still in Purgatory.", next])
	# Glance's sentence comes first: as many lines as before, never more than two
	for seen in [2, 3]:
		await _table(4, [1, 2, 3])
		h.s.seats[1].points = 640   # under 700: no price of Danse Macabre
		tap("roll")
		h.glance_from = [1, seen]
		h.flash_line = h.roll_line({"faces": [1, 2, 2], "glance": 2, "purgatory": true})
		h._refresh()
		await frames(2)
		var said := " ".join(_hint_lines())
		check("a fall with Glance (%d copied as 2): %s" % [seen, str(_hint_lines())], _hint_lines().size() == 2 and said.contains("copied") and said.ends_with("You’re in Purgatory. Roll a 1, 2, or 3 to get out."))
	# elsewhere it wraps as it did
	await table_at("iphone", 0, [1, 2, 3], SINS4)
	h.s.seats[1].points = 640   # under 700: no price of Danse Macabre
	tap("roll")
	await frames(2)
	check("on the iPhone the hint has no break of its own %s" % str(_hint_lines()), not h.title.text.contains("\n"))
	TableScreen.fake_device = ""


## A seat's tag may widen only inside its own column: seats 1 and 2 have the table between them.
func test_tags() -> void:
	for n in [2, 3, 4]:
		await _table(n)
		var bad := []
		var widest := 0.0
		for words in ["Superiority armed · Lent to P4", "In Purgatory · Lent to P3 · Lent to P4", "−20 points · Tribute +10"]:
			for i in n:
				h.flash[i] = words
			h._refresh()
			await frames(2)
			var tbl: Rect2 = h.table_node.get_global_rect()
			var o: Vector2 = h.global_position
			for i in n:
				var r: Rect2 = h.panels[i].strip.get_global_rect()
				var c: Rect2 = h.lay.cols[i].column.merge(Rect2(h.lay.cols[i].column.position.x, h.lay.cols[i].strip.position.y, 0.0, h.lay.cols[i].strip.size.y))
				var col: Rect2 = Rect2(o + c.position * h.pt_k, c.size * h.pt_k)
				for j in n:
					if j != i and r.intersects(h.panels[j].window.get_global_rect()):
						bad.append("seat %d's tag is on seat %d's portrait" % [i + 1, j + 1])
				if r.end.y > o.y + (h.lay.h - 7.9) * h.pt_k:
					bad.append("seat %d's tag is under the safe bottom" % (i + 1))
				widest = maxf(widest, r.size.x / h.pt_k)
				if r.intersects(tbl) or not col.grow(1.0).encloses(r):
					bad.append("seat %d ‘%s’ %s in %s" % [i + 1, words, r, col])
		check("%d players: the longest tags stay in their seats' columns (widest %.0f points) %s" % [n, widest, str(bad).left(300)], bad.is_empty())
	TableScreen.fake_device = ""


## The practice on this screen, from its start.
func _practice() -> void:
	TableScreen.rules_over = {}
	TableScreen.fake_device = DEV
	await screen(null, 1, true, SINS4, tall_of(DEV))
	h.start_practice()
	await frames(3)


## One step of the practice as a learner takes it. False when it is over.
func _go() -> bool:
	var pr = h.practice
	if pr == null or pr.step_id() == "" or h.s.phase == Rules.OVER:
		return false
	var st: Dictionary = pr.steps[pr.at]
	if str(st.kind) == "card" and pr.card != null:
		if st.get("read", false):
			pr.tapped()
		else:
			tap(TAPS[pr.step_id()])
		await frames(2)
	else:
		if can_tap("awaken_ok"):
			tap("awaken_ok")
		await _game_wait(0.1)
	return true


func test_rival_dim() -> void:
	await _practice()
	for i in 400:
		if h.practice.step_id() == "r1s" and h.s.turn == 2 and h.view == "turn" and h.practice.rival_playing() and h.panels[2].strip.has_meta("label"):
			break
		await _go()
	var pr = h.practice
	# #108 (Ben's card "Remove the box (Recommended)"): the buttons are dimmed themselves, with no dark rectangle round them
	var dim: Color = h.buttons.modulate
	var bad := []
	for i in 4:
		for n in ["node", "window", "plate"]:
			if h.panels[i][n] != null and h.panels[i][n].modulate != Color.WHITE and n != "window":
				bad.append("seat %d's %s is dimmed" % [i + 1, n])
	for k in ["buy", "pass"]:
		if h.btn.has(k) and not pr._has_point(h.btn[k].get_global_rect().get_center() - pr.global_position):
			bad.append("%s takes a tap" % k)
	check("Sloth's turn in the practice (%s): no dark rectangle, the buttons dimmed (%s) and dead, no player dimmed (%s)" % [pr.step_id(), dim, str(bad)],
		pr.step_id() == "r1s" and not pr.dimmer.visible and dim.r < 0.6 and dim.a == 1.0 and bad.is_empty())
	_name_under(2, "the practice")
	for i in 400:
		if pr.step_id() == "r1s" or pr.card == null:
			await _go()
	check("the learner's next card (%s): the buttons are at full light again (%s)" % [pr.step_id(), h.buttons.modulate], pr.card != null and h.buttons.modulate == Color.WHITE)
	TableScreen.rules_over = {"abilities_round": 1}
	TableScreen.fake_device = ""


## #108 (Ben's card "Right under its plate (Recommended)"): the Sin's name of a player the game plays is where "Your turn" is
## for a person: RIBBON_GAP under its plate, centered on it.
func _name_under(i: int, where: String) -> void:
	var c: Dictionary = h.lay.cols[i]
	var l: Control = h.panels[i].strip.get_meta("label") if h.panels[i].strip.has_meta("label") else null
	if l == null:
		check("%s, seat %d: its Sin's name is up" % [where, i + 1], false)
		return
	var r := Rect2((l.get_global_rect().position - h.global_position) / h.pt_k, l.get_global_rect().size / h.pt_k)
	var want := Rect2(c.panel_active.position.x, c.panel_active.end.y + h.RIBBON_GAP, c.panel_active.size.x, h.RIBBON_H)
	check("%s, seat %d: ‘%s’ is where ‘Your turn’ is, under its plate (middle %.1f, wanted %.1f; %.1f off its center)" % [where, i + 1, l.text, r.get_center().y, want.get_center().y, r.get_center().x - want.get_center().x],
		l.text == h.sin_name(i) and absf(r.get_center().y - want.get_center().y) < 1.0 and absf(r.get_center().x - want.get_center().x) < 1.0)


func test_cpu_name() -> void:
	for i in 4:
		await table_at(DEV, i, [6, 5, 4], SINS4, func(): h.s.seats[i].cpu = true)
		await frames(2)
		_name_under(i, "a match")
	# held upright too (Ben's card "Every device (Recommended)", 2026-12-29)
	await table_at("duo_open", 1, [6, 5, 4], SINS4, func(): h.s.seats[1].cpu = true)
	await frames(2)
	_name_under(1, "held upright")
	TableScreen.fake_device = ""


## Every lesson card: as wide as the table, centered on the screen both ways, moved up or down only as far as a control it
## lights needs, and never over a player.
func test_lessons() -> void:
	await _practice()
	var met := []
	var moved := []
	var bad := []
	for i in 4000:
		var pr = h.practice
		if pr != null and pr.card != null and is_instance_valid(pr.card) and (met.is_empty() or met[-1] != pr.step_id()):
			await frames(2)
			var id: String = pr.step_id()
			met.append(id)
			var k: float = h.pt_k
			var c: Rect2 = pr.card.get_global_rect()
			var scr: Rect2 = pr.get_global_rect()
			var tbl: Rect2 = h.table_node.get_global_rect()
			if absf(c.size.x - tbl.size.x) > 1.5 or absf(c.get_center().x - scr.get_center().x) > 0.5 * k:
				bad.append("%s: %.1f wide, %.1f off the middle" % [id, c.size.x / k, (c.get_center().x - scr.get_center().x) / k])
			if not h.get_global_rect().grow(1.0).encloses(c):
				bad.append("%s: off the safe area" % id)
			for j in h.s.seats.size():
				if c.intersects(h.panels[j].window.get_global_rect()) or c.intersects(h.panels[j].seat_panel.get_global_rect()):
					bad.append("%s: over seat %d" % [id, j + 1])
			var off: float = c.get_center().y - scr.get_center().y
			var here := Rect2(Vector2(c.position.x, c.position.y - off), c.size)   # the same card in the middle
			var near := INF   # the room to the nearest control it lights
			var needed := false
			for l in pr.lit_rects:
				var r := Rect2(l.position + scr.position, l.size)
				if c.intersects(r):
					bad.append("%s: over a control it lights" % id)
				needed = needed or here.grow(6.0 * k - 1.0).intersects(r)
				if c.position.x < r.end.x and r.position.x < c.end.x:
					near = minf(near, maxf(r.position.y - c.end.y, c.position.y - r.end.y))
			if needed:
				moved.append(id)
				if absf(near - 6.0 * k) > 1.5:
					bad.append("%s: moved, %.1f points from what it lights, not 6" % [id, near / k])
			elif absf(off) > 0.5 * k:
				bad.append("%s: %.1f points off the middle with nothing to clear" % [id, off / k])
		if not await _go():
			break
	check("%d lesson cards, %d moved aside (%s): as wide as the table, in the middle, clear of what they light and of every player (%s)" % [met.size(), moved.size(), str(moved), str(bad).left(900)],
		met.size() >= 29 and bad.is_empty())
	TableScreen.rules_over = {"abilities_round": 1}
	TableScreen.fake_device = ""


func test_tips() -> void:
	var tips := {"roll": "Roll your dice. 4,\u00a05,\u00a0and\u00a06 score 40,\u00a050,\u00a0and\u00a060; 1,\u00a02,\u00a0and\u00a03 score nothing.",
		"buy": "A die costs 50 points. It rolls from your next turn on. One a turn.", "window": "Tap a Sin’s window to see their card.",
		"awaken": "Abilities are open: one a turn. Tap one to arm it. Tap a Sin’s window to read its card.",
		"ability": "Pick a player, or tap Cancel.",
		"fall": "Purgatory: 70% or more of the dice showed 1, 2, or 3.",
		"hit": "Player 4’s Strike took 50 from Player 2. A hit flashes the window and the score.",
		"final": "Last round. Everyone after Player 4 gets one more turn. Score to beat: 1040."}
	check("every tip is here", TableScreen.TIPS.all(func(k): return tips.has(k)) and tips.size() == TableScreen.TIPS.size())
	await _table(4)
	var full: Rect2 = Rect2(Vector2.ZERO, frame.size)
	for k in tips:
		h._tip_show(k, tips[k])
		await frames(1)
		var c: Rect2 = h.tip_strip.get_global_rect()
		var tbl: Rect2 = h.table_node.get_global_rect()
		var off: Vector2 = (c.get_center() - full.get_center()) / h.pt_k
		var low: float = c.position.y - (h.global_position.y + h.lay.bottom.position.y * h.pt_k)
		check("tip %s: as wide as the table (%.1f of %.1f), %.2f and %.2f points off the middle" % [k, c.size.x / h.pt_k, tbl.size.x / h.pt_k, off.x, off.y],
			absf(c.size.x - tbl.size.x) < 1.5 and absf(off.x) < 0.5 and absf(off.y) < 0.5 if k != "ability"
			else absf(low) < 1.0 and absf(c.size.x - h.lay.bottom.size.x * h.pt_k) < 1.5 and not c.intersects(h.help_btn.get_global_rect()))
		h._tip_close()
	TableScreen.fake_device = ""


## #108 (Ben's card "Move it off dice (Recommended)"): with rolled dice on the table a tip moves up or down only as far as
## clears them; the pick tip stays in the big button's place, beside the Menu.
func test_tips_off_dice() -> void:
	var tips := {"fall": "Purgatory: 70% or more of the dice showed 1, 2, or 3.",
		"buy": "A die costs 50 points. It rolls from your next turn on. One a turn.",
		"final": "Last round. Everyone after Player 4 gets one more turn. Score to beat: 1040."}
	for faces in [[1, 2, 3], [6, 5, 4], [6, 5, 4, 6, 5, 4, 6, 5]]:
		await _table(4, faces)
		tap("roll")
		await frames(3)
		var dice := Rect2()
		for d in h.tray.get_children():
			if d.has_meta("face") and int(d.get_meta("face")) > 0:
				dice = d.get_global_rect() if dice.size == Vector2.ZERO else dice.merge(d.get_global_rect())
		for k in tips:
			h._tip_show(k, tips[k])
			await frames(1)
			var c: Rect2 = h.tip_strip.get_global_rect()
			var mid: float = frame.size.y / 2.0 - c.size.y / 2.0
			var gap: float = 6.0 * h.pt_k
			var bar: float = h.title.get_global_rect().position.y   # the message bar: a tip that fits between it and the dice covers neither (#165)
			var under: float = gap if dice.end.y + c.size.y > bar else minf(gap, (bar - dice.end.y - c.size.y) / 2.0)
			var nearest: float = minf(absf(dice.position.y - gap - c.size.y - mid), absf(dice.end.y + under - mid))
			var free: bool = mid + c.size.y + gap <= dice.position.y or mid >= dice.end.y + gap
			var moved: float = absf(c.position.y - mid)
			check("%d rolled dice, tip %s: clear of them, moved %.1f points, no more than it takes (%.1f)" % [faces.size(), k, moved / h.pt_k, 0.0 if free else nearest / h.pt_k],
				dice.size.x > 0.0 and not c.grow(maxf(1.0, under - 1.5)).intersects(dice) and (dice.end.y + c.size.y > bar or c.end.y < bar - 1.0) and absf(moved - (0.0 if free else nearest)) < 1.5 and Rect2(Vector2.ZERO, frame.size).encloses(c))
			h._tip_close()
	TableScreen.fake_device = ""


## #111 (Ben's card "Short on Duo sideways (Recommended)"): the tip after a fall leaves out how to get out only where the
## message bar, which says it, stays in view under the tip; everywhere else the tip covers the bar and says both.
func test_fall_tip() -> void:
	var why := "Purgatory: 70% or more of the dice showed 1, 2, or 3."
	var next := "Next turn, roll at least one 1, 2, or 3 to get out."
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [1, 2, 3])
		h.s.seats[1].points = 640   # under 700: no price of Danse Macabre
		tap("roll")
		await frames(3)
		for k in TableScreen.TIPS:
			h.tips_seen[k] = true
		h.tips_seen.erase("fall")
		h.tips = true
		h._tip_check()
		h.tips = false
		await frames(1)
		if h.tip_strip == null:
			check("%s: the fall tip is up" % dev, false)
			continue
		var said: String = str(h.tip_strip.get_meta("words")).replace("\u00a0", " ")
		var bar: String = h.title.text.replace("\u00a0", " ")
		var covers: bool = h.tip_strip.get_global_rect().intersects(h.title.get_global_rect())
		check("%s: the fall tip, message bar covered: %s: ‘%s’" % [dev, covers, said],
			h.tip_key == "fall" and covers == (dev != DEV) and said == (why + " " + next if covers else why) and bar.contains(next))
		h._tip_close()
	TableScreen.fake_device = ""

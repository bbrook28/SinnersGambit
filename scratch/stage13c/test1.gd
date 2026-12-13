

# ---- Stage 13c, step 1: the fixes from the 13b review, on each phone at its own pixels (3 a point: the iPhone 1179 x
# 2556, the Max 1320 x 2868; the Max lays out at 3.36 px a layout point, where 13b's third rival die wrapped)

const PHONES := ["iphone", "iphone_max"]


## A 1-person CPU table drawn at the phone's own pixels, round 3, the first seat's turn; rivals show [4, 2, 1].
func _phone_table(dev: String, humans: Array, sins: Array, points: Array, faces = null) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	await screen(faces if faces != null else [4, 4, 1], 1, false, sins, int(d.h * 3.0), int(d.w * 3.0))
	h.start_cpu_match(humans)
	for i in 4:
		h.s.seats[i].points = points[i]
	h.s.round_number = 3
	h.s.turn_count = 8
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	await process_frame
	views = []


## Every rival die on screen now (seat, rect).
func _rival_dice() -> Array:
	var out := []
	for i in 4:
		if h.panels.has(i) and h.panels[i] != null and h.panels[i].roll != null and is_instance_valid(h.panels[i].roll):
			for d in h.panels[i].roll.get_children():
				if d.is_visible_in_tree() and (d.has_meta("face") or d.has_meta("waiting")):
					out.append([i, d.get_global_rect()])
	return out


## Ben's card after 13b, "Fix first in 13c (Recommended)": the Max's rival dice in one row inside the tray, as on the
## iPhone, at 3 dice and at the most a row shows (9 dice: 2 and "+7"). Each die inside its tray's rect (the row's holder,
## the tray as laid out) and its seat's framed panel, all on one line.
func test_tray_one_row() -> void:
	for dev in PHONES:
		for k in [3, 9]:
			await _phone_table(dev, [3], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
			h.s.seats[1].last_roll = [6, 5, 4, 3, 2, 1, 6, 5, 4].slice(0, k)
			h._refresh()
			await process_frame
			var row: Control = h.panels[1].roll
			var tray: Rect2 = row.get_parent().get_global_rect().grow(0.5)
			var panel: Rect2 = Rect2()
			for n in h.view_root.find_children("*", "Panel", true, false):
				if n.has_meta("seat_panel") and int(n.get_meta("seat_panel")) == 1:
					panel = n.get_global_rect()
			var dice: Array = row.get_children().filter(func(c): return c.has_meta("face"))
			var more: Array = row.get_children().filter(func(c): return c.has_meta("more"))
			var inside := true
			var one_line := true
			for d in dice + more:
				var r: Rect2 = d.get_global_rect()
				inside = inside and tray.encloses(r) and panel.encloses(r)
				one_line = one_line and absf(r.get_center().y - dice[0].get_global_rect().get_center().y) < 1.0
			var want: int = 3 if k == 3 else 2
			check("13c tray %s, %d dice: %d dice%s in one row inside the tray %s and the panel (in: %s, one line: %s)" % [dev, k, dice.size(), (" and " + more[0].text) if not more.is_empty() else "", str(tray), str(inside), str(one_line)],
				dice.size() == want and inside and one_line and (k == 3) == more.is_empty())
	TableScreen.fake_device = ""


## The person's choosing chip ("You are choosing", in their strip) and the person's "Your turn" ribbon clear every die
## of every seat row, on both phones (13b's still 4: the chip sat on P4's wrapped third die on the Max).
func test_chip_clear() -> void:
	for dev in PHONES:
		await _phone_table(dev, [3], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
		await _until(func(): return h.person_choosing(), 10.0)
		await process_frame
		var chip: Control = h.panels[3].strip
		var cr: Rect2 = chip.get_global_rect()
		var hits := _rival_dice().filter(func(e): return e[1].intersects(cr))
		check("13c chip %s: '%s' (%s) overlaps no die (%d dice, %d hit)" % [dev, seat_text(3).replace("\n", " "), str(cr), _rival_dice().size(), hits.size()],
			h.person_choosing() and seat_text(3).contains("You are choosing") and _rival_dice().size() >= 6 and hits.is_empty())
		# the person's own turn: the Your turn ribbon under their panel
		await _phone_table(dev, [0], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
		var rb: Array = h.view_root.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("ribbon") and n.is_visible_in_tree())
		var rr: Rect2 = rb[0].get_global_rect() if rb.size() == 1 else Rect2()
		var rhits := _rival_dice().filter(func(e): return e[1].intersects(rr))
		check("13c ribbon %s: 'Your turn' (%s) overlaps no die (%d dice)" % [dev, str(rr), _rival_dice().size()],
			rb.size() == 1 and _rival_dice().size() >= 9 and rhits.is_empty())
	TableScreen.fake_device = ""


## Ben's card after 13b, "One line (Recommended)": the words under a CPU's portrait on its turn are one line on both
## phones for every Sin (Gluttony the longest). Garamond 16 is the floor for a sentence, and "<Sin> is playing" is 88.6
## to 118.2 pt in an 84.25 pt strip, so the words are the Sin's name (open question 1 of handoff_stage_13c.md).
func test_cpu_words_one_line() -> void:
	for dev in PHONES:
		for sn in ["gluttony", "wrath", "greed", "lust", "envy", "pride", "sloth"]:
			var sins := ["wrath", "pride", "gluttony", "envy"]
			sins[0] = sn
			if sn != "wrath":
				sins[sins.find(sn, 1)] = "wrath" if sins.find(sn, 1) > 0 else sins[sins.find(sn, 1)]
			await _phone_table(dev, [3], sins, [300, 200, 200, 400])
			var l = h.panels[0].strip.get_meta("label") if h.panels[0].strip.has_meta("label") else null
			var lines: int = l.get_line_count() if l != null else 0
			var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x / h.pt_k if l != null else 0.0
			check("13c words %s %s: '%s' on %d line(s), %.1f pt in a %.1f pt strip, Garamond %.1f" % [dev, sn, l.text if l != null else "", lines, w, h.lay.cols[0].strip.size.x, l.get_theme_font_size("font_size") / h.pt_k if l != null else 0.0],
				l != null and h.cpu_turn() and l.text == h.sin_name(0) and lines == 1 and w <= h.lay.cols[0].strip.size.x and l.get_theme_font_size("font_size") / h.pt_k >= 16.0 - 0.01)
	TableScreen.fake_device = ""


## Ben's card after 13b, "Say you (Recommended)": with one person the win screen's standings row is "YOU · <SIN>" and its
## footer says "you" where it names them; with two people, seat names as before.
func test_win_you() -> void:
	for people in [[3], [2, 3]]:
		await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], 0)
		h.start_cpu_match(people)
		h.s.seats[3].points = 1100
		h.s.winner = 3
		h.s.phase = Rules.OVER
		h._refresh()
		await process_frame
		var rows: Array = []
		for n in h.view_root.find_children("*", "HBoxContainer", true, false):
			if n.has_meta("win_row"):
				rows.append(" ".join(_seen(n)))
		var st := [{"took": 0, "falls": 1}, {"took": 10, "falls": 0}, {"took": 0, "falls": 0}, {"took": 40, "falls": 1}]
		var foot: String = h.win_foot(st)
		if people.size() == 1:
			check("13c win, one person: the row says YOU · ENVY (%s); the footer says you (%s)" % [str(rows), foot],
				rows.any(func(r): return r.begins_with("YOU · ENVY")) and not rows.any(func(r): return r.begins_with("P4"))
				and foot == "Most taken from others: you. Most falls: Player 1 and you.")
		else:
			check("13c win, two people: the row keeps P4 · ENVY (%s); the footer seat names (%s)" % [str(rows), foot],
				rows.any(func(r): return r.begins_with("P4 · ENVY")) and foot == "Most taken from others: Player 4. Most falls: Player 1 and Player 4.")


## Chat's call after 13b: "Last match" never breaks across two lines in the return confirm (a non-breaking space).
func test_last_match_nbsp() -> void:
	for dev in PHONES:
		await _phone_table(dev, [0], ["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400])
		h.return_to_main()
		await process_frame
		var tl: Label = h.confirm_text
		var broken := false
		for li in tl.get_line_count():
			pass
		var txt: String = tl.text
		check("13c confirm %s: 'Last\\u00a0match' in the words (%s), %d lines" % [dev, str(txt.contains("Last match")), tl.get_line_count()],
			h.confirm_card.visible and txt.contains("Last match") and not txt.contains("Last match"))
	TableScreen.fake_device = ""

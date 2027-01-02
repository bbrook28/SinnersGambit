## #113 (Ben's cards, 2026-12-25, after the screen audit): six fixes. The player hit by Strike or Cut a Deal gets their two
## choices and no Cancel ("Remove it (Recommended)"); Aura's and Spark's rows say what the ability does where the card has
## no room for its sentence; the practice's words and rings match the table; a failed Hubris leaves its dice gray; How to
## play's gold button is Next until the last card; the spare dice are counted on Buy a die (2027-01-01).
## godot --headless --path . --script res://tests/audit_fixes_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Practice = preload("res://ui/practice.gd")


func _initialize() -> void:
	Practice.practice_path = "user://audit_fixes_test_practice.json"
	await run("audit_fixes_test", [
		test_choice_has_no_cancel,
		test_copy_keeps_cancel,
		test_target_rows_say_what_it_does,
		test_spark_row_full_loss,
		test_aura_gain_under_title,
		test_practice_words,
		test_practice_rings,
		test_failed_hubris_gray,
		test_howto_gold,
		test_dice_left,
	])
	TableScreen.fake_device = ""
	if FileAccess.file_exists(Practice.practice_path):
		DirAccess.remove_absolute(Practice.practice_path)


func test_choice_has_no_cancel() -> void:
	for dev in ["iphone", "duo_folded", "duo_open_side"]:
		for pair in [["wrath", "strike"], ["greed", "deal"]]:
			await table_at(dev, 0, [6, 5, 4], [pair[0], "lust", "envy", "gluttony"])
			tap("roll")
			tap(pair[1])
			check("%s, %s: before a player is picked the attacker can still cancel" % [dev, pair[1]], can_tap("back"))
			tap("target1")
			await frames(2)
			check("%s, %s: the player hit has their two choices and no Cancel (%s)" % [dev, pair[1], str(h.btn.keys().filter(func(k): return can_tap(k)))],
				can_tap("choose_points") and can_tap("choose_die") and not can_tap("back") and not _seen(h.view_root).has("Cancel"))
			var r: Rect2 = h.btn.choose_points.get_global_rect().merge(h.btn.choose_die.get_global_rect())
			var off: float = r.get_center().x - h.table_node.get_global_rect().get_center().x
			check("%s, %s: the two choices are centered on the table (%.1f px off)" % [dev, pair[1], off], absf(off) <= 2.0)
			tap("choose_points")
			check("%s, %s: the choice is taken (%s)" % [dev, pair[1], h.event], h.act.is_empty() and h.s.seats[1].points == 780)


## Jealous Grasp's "what to copy" card is the attacker's own: it keeps Cancel.
func test_copy_keeps_cancel() -> void:
	await table_at("iphone", 0, [6, 5, 4], ["envy", "lust", "wrath", "gluttony"], func():
		h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
		h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
	tap("roll")
	tap("grasp")
	await frames(2)
	if h._grasp_options().size() < 2:
		check("Grasp: two abilities to copy (%s)" % str(h._grasp_options()), false)
		return
	check("Grasp’s copy card keeps Cancel (%s)" % str(h.btn.keys().filter(func(k): return can_tap(k))), can_tap("back"))


func test_target_rows_say_what_it_does() -> void:
	for dev in TableScreen.DEVICES:
		for pair in [["sloth", "aura", "Slows their next roll", "One die rolls twice, keeps the lower"], ["wrath", "spark", "Rerolls their 6", "Rerolls their 6; 1 to 3 costs 70"]]:
			await table_at(dev, 0, [6, 5, 4], [pair[0], "lust", "envy", "gluttony"])
			tap("roll")
			tap(pair[1])
			await frames(2)
			var full: bool = h.felt_words[1] != ""   # the card has its sentence: the rows stay short
			var row: Dictionary = h.target_rows.filter(func(r): return int(r.seat) == 3)[0]
			var want: String = pair[2] if full else pair[3]
			var l: Label = row.node.find_children("*", "Label", true, false).filter(func(x): return x.text.replace("\n", " ") == row.words)[0]
			var lines: int = 2 if dev == "duo_folded_side" else 1   # its card ends over the Menu's row since 2026-12-29; #116: portrait_edges_test checks its break
			check("%s, %s: %s, the row says so on %d line(s) (%s, %d lines)" % [dev, pair[1], "with its sentence" if full else "no sentence", lines, row.words, l.get_line_count()],
				row.words == want and l.get_line_count() == lines)


## #115 (Ben's card "Show the full loss (Recommended)"): Spark's row says all the points a 1, 2 or 3 takes: the die's and the
## penalty. The number is what Spark then really takes.
func test_spark_row_full_loss() -> void:
	for case in [["a 6", 1, func(): pass, "Rerolls their 6; 1 to 3 costs 70"],
			["a 5", 2, func(): pass, "Rerolls their 5; 1 to 3 costs 60"],
			["a roll that scored 0 (a failed Hubris)", 1, func(): h.s.seats[1].last_mult = 0, "Rerolls their 6; 1 to 3 costs 10"],
			["a player with 40 points", 1, func(): h.s.seats[1].points = 40, "Rerolls their 6; 1 to 3 costs 40"]]:
		await table_at("iphone", 0, [6, 5, 4, 2], ["wrath", "lust", "envy", "gluttony"], case[2])
		h.s.seats[0].dice = 3
		tap("roll")
		tap("spark")
		await frames(2)
		var i: int = case[1]
		var had: int = h.s.seats[i].points
		check("Spark on %s: the row (%s)" % [case[0], row_words(i)], row_words(i) == case[3])
		tap("pick%d" % i)
		await frames(2)
		var lost: int = had - h.s.seats[i].points
		check("Spark on %s: a 2 then takes what the row said (%d, now showing %s)" % [case[0], lost, str(h.s.seats[i].last_roll)],
			h.s.seats[i].last_roll.has(2) and case[3].ends_with("costs %d" % lost))


## #115 (Ben's card "Add it under the title (Recommended)"): with no room for Aura's sentence, its 10 points stand beside
## FREE or the cost under the name; where the sentence shows, it says them.
func test_aura_gain_under_title() -> void:
	for dev in TableScreen.DEVICES:
		for free in [true, false]:
			await table_at(dev, 0, [6, 5, 4], ["sloth", "lust", "envy", "gluttony"], func():
				if not free:
					h.s.seats[0].points = 830)
			tap("roll")
			tap("aura")
			await frames(2)
			var full: bool = h.felt_words[1] != ""
			var badge: Label = null
			for l in h.felt_card.find_children("*", "Label", true, false):
				if l.has_meta("target_badge"):
					badge = l
			if badge == null:
				# sideways, a name on two lines: its cost under it has no meta
				badge = h.felt_card.find_children("*", "Label", true, false).filter(func(l): return l.text.begins_with("FREE") or l.text.contains(" POINTS"))[0]
			var cost: int = Rules.cost_now(h.s, 0, "aura")
			var base: String = "FREE" if cost == 0 else "%d POINTS" % cost
			var fs: int = badge.get_theme_font_size("font_size")
			var w: float = badge.get_theme_font("font").get_string_size(badge.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var clear: bool = badge.get_global_rect().get_center().x + w / 2.0 <= h.btn.back.get_global_rect().position.x
			check("%s, Aura %s: under its name “%s”, clear of Cancel (sentence “%s”)" % [dev, base, badge.text, h.felt_words[1]],
				badge.text == (base if full else base + " · YOU GAIN 10") and clear and (not full or h.felt_words[1].contains("You gain 10")))
			# the card is as wide as its place: words too wide for its header would push Cancel and Pick off the screen (1.5: its parts
			# are laid out in whole pixels, up to a point over)
			var place: Rect2 = h._side_card_rect() if h.lay.side_col else h.lay.table
			check("%s, Aura %s: the card is no wider than its place (%.1f of %.1f pt)" % [dev, base, h.felt_card.size.x / h.pt_k, place.size.x],
				h.felt_card.size.x <= (place.size.x + 1.5) * h.pt_k)


func _practice(dev: String) -> void:
	TableScreen.fake_device = dev
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
	h.start_practice()
	await frames(3)


## The practice at step id, played there by the lesson's own taps.
func _to_step(id: String) -> bool:
	for n in 60:
		var pr = h.practice
		if pr == null:
			return false
		if pr.step_id() == id:
			await frames(3)
			return true
		var st: Dictionary = pr.steps[pr.at]
		if st.get("read", false):
			pr.tapped()
		elif pr.step_id() == "s02":
			tap("roll")
		elif pr.step_id() == "s05":
			tap("buy")
		await frames(2)
	return false


func test_practice_words() -> void:
	await _practice("iphone")
	check("the practice reaches YOUR POINTS", await _to_step("s04"))
	var pr = h.practice
	check("s04 says where the score is (%s)" % pr.steps[pr.at].body.call(),
		pr.steps[pr.at].body.call() == "TOTAL is your score.")
	check("the practice reaches the bought die", await _to_step("s06"))
	check("s06 uses the table’s words (%s)" % pr.steps[pr.at].body.call(),
		pr.steps[pr.at].body.call() == "More dice can score more points. Everyone buys from the same spare dice, and %d are left." % h.s.supply)


## The scoring lesson's ring stands clear of every word in the score bar: each is whole inside it or whole outside.
func test_practice_rings() -> void:
	for dev in ["iphone", "duo_folded", "duo_open_side", "ipad"]:
		await _practice(dev)
		check("%s: the practice reaches SCORING" % dev, await _to_step("s03"))
		var pr = h.practice
		var ring: Rect2 = pr.lit_rects[0]
		ring.position += pr.get_global_rect().position
		var bad := []
		var inside := []
		for l in h.score_bar.find_children("*", "Label", true, false):
			var sp: Vector3 = h._ink_span(l.get_theme_font("font"), l.text, l.get_theme_font_size("font_size"))
			var r: Rect2 = l.get_global_rect()
			var ink := Rect2(r.get_center().x - (sp.y - sp.x) / 2.0, r.position.y + r.size.y * 0.2, sp.y - sp.x, r.size.y * 0.6)
			if ring.grow(-2.0 * h.pt_k).encloses(ink):
				inside.append(l.text)
			elif ring.grow(2.0 * h.pt_k).intersects(ink):
				bad.append(l.text)
		check("%s: the ring cuts through no word (cut: %s; inside: %s)" % [dev, str(bad), str(inside)], bad.is_empty() and inside.has("THIS TURN") and inside.has("TOTAL"))


func _dims(root: Node) -> Array:
	var out := []
	for d in root.find_children("*", "Control", true, false):
		if d.has_meta("pips") and int(d.get_meta("face", 0)) > 0 and d.get_meta("pips") is ArtPieces._Face:
			out.append([int(d.get_meta("face")), d.get_meta("pips").dim])
	return out


func test_failed_hubris_gray() -> void:
	# Player 4 (Pride) must beat Player 3's last score; [6, 6, 5] scores 170
	for case in [["failed", 500, true], ["won", 50, false]]:
		await table_at("iphone", 3, [6, 6, 5], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[2].last_score = case[1])
		tap("hubris")
		tap("roll")
		await frames(2)
		var got: Array = _dims(h.tray)
		check("Hubris %s: the three dice are %s (%s, scored %d)" % [case[0], "gray" if case[2] else "lit", str(got), h.s.seats[3].last_score],
			got.size() == 3 and got.map(func(x): return x[0]) == [6, 6, 5] and got.all(func(x): return x[1] == case[2]) and (h.s.seats[3].last_score == 0) == case[2])
		# the breakdown TOTAL opens draws its own dice
		h._on_ledger_open()
		await frames(2)
		var led: Array = _dims(h.ledger_card)
		check("Hubris %s: the dice in the TOTAL breakdown are %s too (%s)" % [case[0], "gray" if case[2] else "lit", str(led)],
			led == [[6, case[2]], [6, case[2]], [5, case[2]]])
		# #115 (Ben's card "Gray dice, drop that line (Recommended)"): beside the 0, no line says the dice score
		check("Hubris %s: the breakdown %s what each die scores (%s)" % [case[0], "does not say" if case[2] else "says", h.ledger_words],
			h.ledger_words.contains("score 60 each") != case[2] and h.ledger_words.contains("Hubris lost: you needed to beat 500 and rolled 170.") == case[2])
		h._on_ledger_close()
		await frames(2)
		tap("pass")
		tap("ready")
		await frames(2)
		var row: Array = _dims(h.panels[3].strip if h.panels[3].strip.find_children("*", "Control", true, false).any(func(c): return c.has_meta("pips")) else h.view_root)
		check("Hubris %s: the same dice by their window are %s too (%s)" % [case[0], "gray" if case[2] else "lit", str(row)],
			row.has([5, case[2]]) and row.count([6, case[2]]) >= 2)
	# an ordinary roll keeps its high dice lit
	await table_at("iphone", 3, [6, 5, 1])
	tap("roll")
	await frames(2)
	check("an ordinary roll: the 6 and 5 lit, the 1 gray (%s)" % str(_dims(h.tray)), _dims(h.tray) == [[6, false], [5, false], [1, true]])


func test_howto_gold() -> void:
	TableScreen.fake_device = ""
	await screen()
	tap("menu") if can_tap("menu") else h._on_help("setup")
	if can_tap("menu_rules"):
		tap("menu_rules")
	var bad := []
	var last: int = h.HOWTO.size() - 1
	for i in last + 1:
		var gold: String = "rules_done" if i == last else "rules_next"
		var plain: String = "rules_next" if i == last else "rules_done"
		if h.btn[gold].get_meta("kind") != "main" or h.btn[plain].get_meta("kind") == "main" or not can_tap("rules_done") or can_tap("rules_next") != (i < last):
			bad.append(i + 1)
		if i < last:
			tap("rules_next")
	check("How to play: gold is Next on cards 1 to %d and Done on the last (wrong on %s)" % [last, str(bad)], bad.is_empty())


func test_dice_left() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		tap("roll")
		await frames(2)
		var labs: Array = h.score_bar.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("bar_label")).map(func(l): return l.text)
		var line: Label = h.pot_label
		var w: float = line.get_theme_font("font").get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.get_theme_font_size("font_size")).x
		check("%s: the spare dice are counted on Buy a die, whole (‘%s’, %.0f of %.0f px), and the score bar is THIS TURN and TOTAL, a half each (%s)" % [dev, line.text, w, h.btn.buy.size.x, str(labs)],
			h.btn.buy.is_ancestor_of(line) and line.text == "%d · %d left" % [int(h.s.cfg.die_cost), h.s.supply] and w + 2.0 * h.pt(8) <= h.btn.buy.size.x
			and labs == ["THIS TURN", "TOTAL"] and absf(h.lay.t_mid_sec.size.x - h.lay.t_total.size.x) < 0.01)
	check("How to play never says pot (Ben's card \"Without DICE LEFT (Recommended)\", 2026-12-26, took the label out of card 4)", not " ".join(h.HOWTO).to_lower().contains(" pot"))
	await table_at("iphone", 0, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func(): h.s.supply = 0)
	tap("roll")
	check("with none left, Buy a die says so (%s)" % h.btn.buy.get_meta("words"), h.btn.buy.get_meta("words") == "Buy a die · No dice left")

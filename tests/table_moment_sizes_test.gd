## Table screen tests: the moments at every test device (round 2 of the effects, #89): the awakening's large window, the
## line after DANSE MACABRE and the Master's smoke.
## godot --headless --path . --script res://tests/table_moment_sizes_test.gd [-- devs=iphone,ipad]
extends "res://tests/table_base.gd"

var devs: Array = TableScreen.DEVICES.keys()


func _initialize() -> void:
	var name := "table_moment_sizes_test"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("devs="):
			devs = Array(a.substr(5).split(","))
			name += "_" + devs[0]   # its own files, so several can run side by side
	await run(name, [
		test_round2_sizes,
		test_final_words_off_dice,
	])


## A fresh screen at one of the test devices, its real points and insets.
func _at(dev: String, faces: Array) -> void:
	TableScreen.fake_insets = []
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	var k: float = minf(d.w / 1080.0, d.h / 1920.0)
	await screen(faces, 1, false, ["wrath", "pride", "gluttony", "envy"], int(round(d.h / k)), int(round(d.w / k)))


## The Master's smoke across the whole screen (#119, Ben's cards "Whole screen (Recommended)", "The number is hazy for
## about a fifth of a second", and "Smoke, as in the clip (Recommended)", 2026-12-26; before that it stayed under the
## number). Steps until he has gone and his smoke with him, or until the word shows: frames with smoke, wide (each past
## both sides of the screen), behind (under PURGATORY), hazy (seconds with smoke while the number shows, the longest
## run), at_word (smoke still there as the word starts).
const HAZE_S := 0.4   # 0.38 measured on all 22 screens after a fall, to the last trace of the last wisp

func _smoke_seen(word := "") -> Dictionary:
	var out := {"frames": 0, "wide": true, "behind": true, "hazy": 0.0, "at_word": false}
	var run_s := 0.0
	var scr := Rect2(h.global_position - Vector2(h.safe_l, h.safe_t), h.size + Vector2(h.safe_l + h.safe_r, h.safe_t + h.safe_b))
	for f in 420:
		await _game_step(1.0 / 60.0)
		var all: Array = h.purg_layer.get_children().filter(func(c): return c.has_meta("purg_smoke") and not c.is_queued_for_deletion())
		if word != "" and h.moment_layer != null and is_instance_valid(h.moment_layer) and not h.moment_layer.get_children().filter(func(l): return l is Label and l.text == word and l.modulate.a > 0.01).is_empty():
			out.at_word = not all.is_empty()
			break
		if word == "" and f > 60 and all.is_empty() and (h.master_rise == null or not is_instance_valid(h.master_rise)):
			break
		if all.is_empty():
			run_s = 0.0
			continue
		out.frames += 1
		var num: Label = h.score_label
		var over := false
		for c in all:
			var r: Rect2 = c.get_global_rect()
			out.wide = out.wide and r.position.x <= scr.position.x and r.end.x >= scr.end.x
			out.behind = out.behind and (h.banner == null or not is_instance_valid(h.banner) or h.banner.get_parent() != h.purg_layer or c.get_index() < h.banner.get_index())
			over = over or r.intersects(num.get_global_rect())
		run_s = run_s + 1.0 / 60.0 if over and num.is_visible_in_tree() and num.text != "" and num.modulate.a * num.self_modulate.a > 0.5 else 0.0
		out.hazy = maxf(out.hazy, run_s)
	return out


## Round 2 at every test device (Ben's card "Looks right (Recommended)": "Keep the line centered, on every screen size."):
## the awakening's large window is inside the board's gold frame, or on a short board AWAKEN_BIG_MIN times its own, and on the screen, the line after FREE ATTACKS and DANSE MACABRE is in
## the middle of its box, and the smoke in a fall stays under the big number once that is back.
func test_round2_sizes() -> void:
	for dev in devs:
		TableScreen.rules_over = {}
		await _at(dev, [6, 6, 5])
		for i in 4:
			Rules.add_points(h.s, i, [600, 640, 610, 630][i])
		h.s.round_number = 2
		h.s.turn_count = 4
		h.animate = true
		h._refresh()
		tap("ready")
		await _game_step(0.8)
		var bigs: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("awaken_window"))
		var home: Rect2 = h.lay.cols[0].window
		var big := Rect2(bigs[0].position / h.pt_k, bigs[0].size / h.pt_k) if bigs.size() == 1 else Rect2()
		# #163 (Ben: "the sin windows clip into the top of the board on an unfolded iphone duo"; his card "Smaller window
		# (Recommended)"): clear of the frame's metal, its lit rim counted. A short board has no room for that: 1.5 times its own.
		var short: bool = h.lay.short_wide or h.lay.side_short
		var over: float = big.position.y - 1.3 * bigs[0].width / h.pt_k - (h.lay.table.position.y + h.RIM_PT)
		check("r2 %s: the awakening's window is %s, larger than its own, on the screen, its foot on the table (%.2f times, rim %.1f under the metal; %s from %s, table %s)" % [dev, "1.5 times its own (a short board)" if short else "inside the gold frame", big.size.y / home.size.y, over, str(big), str(home.size), str(h.lay.table)],
			(big.size.y >= home.size.y * h.AWAKEN_BIG_MIN - 0.1 if short else over >= 0.0 and big.size.y >= home.size.y * 1.3) and big.end.y < h.lay.table.end.y and Rect2(0, 0, h.lay.w, h.lay.h).encloses(big))
		print("    %s: %.2f times its own, %.0f pt over the table's top" % [dev, big.size.y / home.size.y, maxf(0.0, h.lay.table.position.y - big.position.y)])
		var words: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.text in ["WRATH", "awakens"])
		_words_fit(dev, words, [40.0, 20.0])
		# #108 (Ben's card "About 12 points (Recommended)"): from the lit rim the window draws outside itself to the name's letters
		var nl: Label = words.filter(func(c): return c.text == "WRATH")[0]
		var nf: Font = nl.get_theme_font("font")
		var nfs: int = nl.get_theme_font_size("font_size")
		var letters: float = nl.position.y + (nl.size.y - nf.get_height(nfs)) / 2.0 + h._ink_rows(nf, nfs, nl.text).x
		var room: float = (letters - (bigs[0].position.y + bigs[0].size.y + 1.3 * bigs[0].width)) / h.pt_k
		# #109 (Ben's card "24 where it fits (Recommended)"): 24, and 12 on the folded Duo, the sideways iPhones and windows as short
		var want: float = 12.0 if dev in ["duo_folded", "duo_folded_side", "iphone_side", "iphone_max_side", "win_square", "win_small", "win_strip"] else 24.0
		check("#109 %s: the awakening's name is about %.0f points under its window's rim (%.1f)" % [dev, want, room], room >= want - 0.5 and room < want + 2.0)
		_game_release()
		TableScreen.rules_over = {"abilities_round": 1}
		await _at(dev, [6, 1, 1])
		h.s.seats[0].points = 940
		last_round(false)
		h.animate = true
		h._refresh()
		tap("ready")
		tap("roll")
		await _game_wait(h.rev_count_at + h.CROSS_MASTER_AT + h.MASTER_RISE_S + h.CROSS_LAUGH_S + h.MASTER_SINK_S + h.CROSS_GONE_S + h.NAME_LAND_AT + h.CROSS_GONE_S + h.ROT_END - h.ROT_FROM + 0.4)   # its words: danse_test, test_dying_words
		await process_frame
		var l: Label = h.title
		var sb: StyleBox = l.get_theme_stylebox("normal")
		var off: float = (sb.get_content_margin(SIDE_TOP) - sb.get_content_margin(SIDE_BOTTOM)) / 2.0 / h.pt_k
		check("r2 %s: the line after DANSE MACABRE is centered in its box (%.1f pt off, lines %d): %s" % [dev, off, l.get_line_count(), l.text],
			l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and absf(off) <= 0.5 and l.text.contains("last turn"))
		_game_release()
		await _at(dev, [1, 2, 3])
		h.animate = true
		h._refresh()
		tap("ready")
		tap("roll")
		var sm: Dictionary = await _smoke_seen()
		check("r2 %s: the Master's smoke after a fall spans the screen (%d frames), behind PURGATORY, and clears the big number %.2f s after it is back" % [dev, sm.frames, sm.hazy],
			sm.frames > 0 and sm.wide and sm.behind and sm.hazy <= HAZE_S)
		_game_release()
		await _at(dev, [5, 2, 6])
		h.s.seats[0].purgatory = true
		h.s.seats[0].last_roll = [1, 2, 3]
		h.s.round_number = 2
		h.s.turn_count = 4
		h.animate = true
		h._refresh()
		tap("ready")
		tap("roll")
		sm = await _smoke_seen("FREE")
		check("r2 %s: the smoke of an escape spans the screen (%d frames), clears the big number %.2f s after it is back, and is gone at FREE" % [dev, sm.frames, sm.hazy],
			sm.frames > 0 and sm.wide and sm.hazy <= HAZE_S and not sm.at_word)
		var free: Array = await _title_up("FREE")
		_words_fit(dev, free, [40.0])
		var dice: float = h.tray.get_children().filter(func(c): return c is Control and c.has_meta("face")).map(func(c): return c.get_global_rect().position.y).min()
		check("r2 %s: FREE is clear of the dice (its foot %.0f, their top %.0f)" % [dev, _foot(free[0]) + h.moment_layer.global_position.y if not free.is_empty() else -1.0, dice],
			not free.is_empty() and _foot(free[0]) + h.moment_layer.global_position.y < dice)
		_game_release()
	TableScreen.fake_device = ""


## DANSE MACABRE and its line stay off the dice, in every wording, at every test device, long typed names too (Ben's cards,
## 2026-12-23: "Correct them (Recommended)", "Same words, higher (Recommended)", "Raise it too (Recommended)"): when
## a last turn opens, over the empty slots. (When someone crosses 1000: danse_test, test_dying_words.)
func test_final_words_off_dice() -> void:
	for dev in devs:
		for long in [false, true]:
			TableScreen.rules_over = {"abilities_round": 1}
			await _final_screen(dev, long, [6, 1, 1])
			tap("ready")
			tap("roll")
			await _game_wait(3.0)
			h.skip_moments()   # the crossing itself: its words are danse_test's (test_dying_words)
			for pts in [[500, 1040], [1060, 1040], [1040, 1040]]:
				h.s.seats[0].points = pts[0]
				h.s.seats[1].points = pts[1]
				_clear_words()
				h._final_open_start()
				_words_off_dice(dev, "a last turn opening", "final_open_line")
				_words_centered(dev)
			_game_release()
	TableScreen.fake_device = ""


func _final_screen(dev: String, long: bool, faces: Array) -> void:
	await _at(dev, faces)
	h.player_names = ["M".repeat(h.NAME_MAX), "W".repeat(h.NAME_MAX), "M".repeat(h.NAME_MAX), "W".repeat(h.NAME_MAX)] if long else ["", "", "", ""]
	h.animate = true
	h._refresh()


func _clear_words() -> void:
	for c in h.moment_layer.get_children():
		h.moment_layer.remove_child(c)
		c.queue_free()


## The words just started: the foot of the line's last row over the top of the dice row, the title's capitals
## inside the table's metal frame (6 points on a small table).
func _words_off_dice(dev: String, what: String, key: String) -> void:
	var line: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta(key))
	var title: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.text == "DANSE MACABRE")
	var rows: Array = h.table_node.find_children("*", "HBoxContainer", true, false).filter(func(c): return c.has_meta("dice_row"))
	if line.size() != 1 or title.size() != 1 or rows.size() != 1:
		check("r2 %s, %s: its words and the dice row are there (%d, %d, %d)" % [dev, what, title.size(), line.size(), rows.size()], false)
		return
	var l: Label = line[0]
	var top: float = h.moment_layer.global_position.y
	var foot: float = top + l.position.y + l.get_character_bounds(l.text.length() - 1).end.y
	var gap: float = (rows[0].global_position.y - foot) / h.pt_k
	var fs: int = title[0].get_theme_font_size("font_size")
	var head: float = (_foot(title[0]) - 0.72 * fs + top - h.table_node.global_position.y) / h.pt_k
	check("r2 %s, %s: the line's %d rows end over the dice (%.1f pt), DANSE MACABRE is inside the table (%.1f pt under its top): %s" % [dev, what, l.get_line_count(), gap, head, l.text.c_escape()],
		gap >= 5.5 and head >= 6.0)


## DANSE MACABRE and its line in the middle of their dark card, by their drawn letters (Ben, 2026-12-29: "Text here is not
## centered in the card"; his card "Move the words up (Recommended)"): as much room over the title's letters as under the
## last row's, and both inside the card.
func _words_centered(dev: String) -> void:
	var cards: Array = h.moment_layer.get_children().filter(func(c): return c is TableScreen.Moments.Wash)
	var title: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.text == "DANSE MACABRE")
	var line: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("final_open_line"))
	if cards.size() != 1 or title.size() != 1 or line.size() != 1:
		check("%s: a last turn's card, title and line are there (%d, %d, %d)" % [dev, cards.size(), title.size(), line.size()], false)
		return
	var t: Label = title[0]
	var tf: Font = t.get_theme_font("font")
	var tfs: int = t.get_theme_font_size("font_size")
	var letters: float = t.position.y + (t.size.y - tf.get_height(tfs)) / 2.0 + h._ink_rows(tf, tfs, t.text).x
	var l: Label = line[0]
	var last: Rect2 = l.get_character_bounds(l.text.length() - 1)
	var row := ""
	for i in l.text.length():
		if absf(l.get_character_bounds(i).position.y - last.position.y) < 1.0:
			row += l.text[i]
	var ink: Vector2 = h._ink_rows(l.get_theme_font("font"), l.get_theme_font_size("font_size"), row)
	var over: float = (letters - cards[0].position.y) / h.pt_k
	var under: float = (cards[0].position.y + cards[0].size.y - l.position.y - last.position.y - ink.x - ink.y) / h.pt_k
	check("%s: a last turn's words are in the middle of their card (%.1f pt over them, %.1f under): %s" % [dev, over, under, l.text.c_escape()],
		absf(over - under) <= 1.0 and over >= 4.0 and under >= 4.0)


## Steps the game until a moment's title is up; it and its line (every label on the moments' layer that shows).
func _title_up(words: String) -> Array:
	for f in 480:
		await _game_step(1.0 / 60.0)
		if h.moment_layer == null or not is_instance_valid(h.moment_layer):
			continue
		var ls: Array = h.moment_layer.get_children().filter(func(c): return c is Label)
		if ls.any(func(l): return l.text == words and l.modulate.a > 0.95):
			await _game_step(h.MOMENT_PUNCH_S)
			return ls.filter(func(l): return l.text == words) + ls.filter(func(l): return l.text != words and l.modulate.a > 0.5)
	return []


## Where a title's capitals end, in its layer's pixels.
func _foot(l: Label) -> float:
	return l.position.y + l.size.y / 2.0 + l.get_theme_font_size("font_size") * 0.36


## A moment's title and its line at the turn screen's own size rule (fpx: their share of the layout, never under their size
## in real points), the title clear of the table's frame and of its line; a title too long for that is the largest that is.
func _words_fit(dev: String, words: Array, pts: Array) -> void:
	var want: Array = pts.map(func(n): return maxi(int(ceil(n * h.real_k - 0.001)), int(round(n * h.pt_k))))
	var got: Array = words.map(func(w): return w.get_theme_font_size("font_size"))
	var wide := INF
	if not words.is_empty():
		wide = words[0].get_theme_font("font").get_string_size(words[0].text, HORIZONTAL_ALIGNMENT_LEFT, -1, got[0]).x
	var room: float = (h.lay.table.size.x - 24.0) * h.pt_k
	if not got.is_empty() and got[0] < want[0] and wide * (got[0] + 1.5) / got[0] > room:
		want[0] = got[0]
	check("r2 %s: ‘%s’ and its line at their layout sizes (%s of %s), inside the table (%.0f of %.0f px), clear of its line" % [dev, words[0].text if not words.is_empty() else "none", str(got), str(want), wide, room],
		got == want and wide <= room and (words.size() < 2 or _foot(words[0]) < words[1].position.y))

## Table screen tests, Stage 12c: the other moments' pacing, a tap skipping every moment, the Whisper's −50 step in the
## roll's reveal, and the two single lines centered (the helpers are in tests/table_base.gd and table_stage12_test.gd).
## godot --headless --path . --script res://tests/table_stage12c_test.gd [-- only=test_name]
extends "res://tests/table_stage12_test.gd"


func _initialize() -> void:
	await run("table_stage12c_test", [
		test_stage12c_skip,
		test_stage12c_lengths,
		test_stage12c_whisper,
		test_stage12c_centered,
	])


## Round 2 on seat's turn, the awakening about to start (as tests/table_moments_test.gd sets it up).
func _round2(sins: Array, seat := 0, faces := [6, 6, 5]) -> void:
	TableScreen.rules_over = {}
	await screen(faces, 1, false, sins)
	for i in sins.size():
		Rules.add_points(h.s, i, [600, 640, 610, 630][i])
	h.s.round_number = 2
	h.s.turn = seat
	h.s.turn_count = 4 + seat
	h.animate = true
	h._refresh()
	tap("ready")
	lit()
	TableScreen.rules_over = {"abilities_round": 1}   # the table tests' rule (tests/table_base.gd run), for what follows


## A press and a release at a place on screen, through the viewport (as a phone's tap).
## Session #39: its frames held (held_frames), so a fade or move the tap starts waits for the test's own clock.
func _tap_at(at: Vector2) -> void:
	touch(at, true)
	await held_frames(1)
	touch(at, false)
	await held_frames(1)


## A tap on the felt (its middle), where no control is.
func _tap_felt() -> bool:
	var at: Vector2 = h.table_node.get_global_rect().get_center()
	var n0: int = h.skips
	touch(at, true)
	var taken: bool = h.skips == n0 + 1 and h.skip_tap
	await held_frames(1)   # session #39: held, as _tap_at
	touch(at, false)
	await held_frames(1)
	return taken


## The next tap after a skip, on a control: it must reach the page (_input does not take it as a skip), then the control is pressed (headless, the window is 64 by 64, so a touch at a control's place lands
## outside it and reaches no control: tap() presses it). Returns false if _input took it.
func _tap_key(key: String) -> bool:
	var at: Vector2 = h.btn[key].get_global_rect().get_center() if h.btn.has(key) else Vector2.ZERO
	var n0: int = h.skips
	touch(at, true)
	var taken: bool = h.skips != n0 or h.skip_tap
	await held_frames(1)   # session #39: held, as _tap_at
	touch(at, false)
	await held_frames(1)
	if not taken and can_tap(key):
		tap(key)
	return not taken


## The moment layer's pieces still showing (alpha over 0.01): the words, washes, bands and glows a moment puts up.
func _showing() -> Array:
	var out := []
	for c in h.moment_layer.get_children():
		if not (c is CanvasItem) or c.is_queued_for_deletion():
			continue
		var a: float = c.modulate.a
		if "a" in c:
			a = minf(a, float(c.a))
		if a > 0.01 and not c.has_meta("awaken_card"):
			out.append(c.get_class() if not (c is Label) else (c as Label).text)
	return out


func _master_up() -> bool:
	for m in [h.master_rise, h.cross_node]:
		if m != null and is_instance_valid(m) and m.is_inside_tree() and m.rise > 0.001:
			return true
	return false


## Each moment, mid-way: one tap on the felt ends it in its end state (nothing of it still playing or showing, the Master
## gone), that tap does nothing else, and the next tap acts (on the bottom button once its short hold is over: #101).
func test_stage12c_skip() -> void:
	# Purgatory, his first fall of the match (his own skip only takes later ones)
	await screen([1, 2, 3], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 300)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_step(0.9)
	var mid_playing: bool = h.moment_playing()
	await _tap_felt()
	var bn: Label = h.banner
	check("12c skip, Purgatory: a tap 0.9 s in (playing %s) ends it: the Master gone (%s), PURGATORY up at rest (%.2f, scale %.2f), the low dice carved, nothing playing (%s), the turn still Player 1’s (%s)" % [str(mid_playing), str(_master_up()), bn.modulate.a if bn != null else -1.0, bn.scale.x if bn != null else -1.0, str(h.moment_playing()), h.view],
		mid_playing and not _master_up() and bn != null and bn.modulate.a == 1.0 and bn.scale == Vector2.ONE and not h.moment_playing() and h.view == "turn" and h.s.turn == 0
		and h.tray.get_children().filter(func(c): return c.has_meta("pips") and c.get_meta("pips").carved > 0.0).all(func(c): return c.get_meta("pips").carved == 1.0))
	await big_ready()
	await _tap_key("pass")
	check("12c skip, Purgatory: the next tap acts (End turn: %s, seat %d)" % [h.view, h.s.turn], h.view == "handover" or h.s.turn == 1)
	_game_release()

	# the awakening (Wrath's first turn of round 2)
	await _round2(["wrath", "pride", "gluttony", "envy"])
	await _game_step(0.4)
	await _tap_felt()
	check("12c skip, the awakening: a tap 0.4 s in brings its card at once (%s), the name gone (%s)" % [h.awaken_state, str(_showing())],
		h.awaken_state == "card" and h.moment_layer.get_children().filter(func(c): return c is Label and c.text == "WRATH" and c.modulate.a > 0.01).is_empty())
	await _game_step(h.NOTICE_IN + 0.05)
	await _tap_at(h.btn.awaken_ok.get_global_rect().get_center())
	check("12c skip, the awakening: the next tap acts on the card (%s)" % h.awaken_state, h.awaken_state == "leaving" or h.awaken_state == "done")
	_game_release()

	# the hit (Wrath's Strike, Player 2 loses 50)
	await screen([6, 6, 5], 1, false, ["wrath", "lust", "gluttony", "pride"])
	give(0, 400)
	give(1, 500)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(h.reveal_at + h.reveal_after() + 0.1)
	tap("strike")
	tap("target1")
	tap("choose_points")
	await _game_step(0.2)
	mid_playing = h.moment_playing()
	await _tap_felt()
	var strip: Control = h.panels[1].strip
	check("12c skip, the hit: a tap 0.2 s in (playing %s) ends it: the plate on 450 in its own ink (%s, %s), the strip’s words in (%.2f), nothing showing (%s) or playing (%s)" % [str(mid_playing), h.panels[1].points.text, str(h.panels[1].points.modulate), strip.modulate.a, str(_showing()), str(h.moment_playing())],
		mid_playing and h.panels[1].points.text == "450" and h.panels[1].points.modulate == Color.WHITE and strip.modulate.a == 1.0 and _showing().is_empty() and not h.moment_playing())
	await big_ready()
	await _tap_key("pass")
	check("12c skip, the hit: the next tap acts (End turn: %s)" % h.view, h.view == "handover" or h.s.turn == 1)
	_game_release()

	# crossing 1000, skipped with the roll's reveal still on (one tap ends both)
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_step(0.6)
	await _tap_felt()
	check("12c skip, crossing 1000: a tap during the reveal ends the reveal and the crossing: the plank in (%s, %.2f), the Master gone (%s), nothing showing (%s) or playing (%s), the number +60 (%s)" % [str(h.final_box.visible), h.final_box.modulate.a, str(_master_up()), str(_showing()), str(h.moment_playing()), h.score_label.text],
		h.final_box.visible and h.final_box.modulate.a == 1.0 and not _master_up() and _showing().is_empty() and not h.moment_playing() and h.score_label.text == "+60")
	await big_ready()
	await _tap_key("pass")
	check("12c skip, crossing 1000: the next tap acts (End turn: %s)" % h.view, h.view == "handover" or h.s.turn == 1)
	_game_release()

	# the final-round opener (the last turn of the final round)
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 500
	h.s.seats[1].points = 1040
	last_round()
	h.animate = true
	h._refresh()
	tap("ready")
	lit()
	await _game_step(0.3)
	mid_playing = h.moment_playing()
	await _tap_felt()
	check("12c skip, the final-round opener: a tap 0.3 s in (playing %s) ends it: nothing showing (%s) or playing (%s), the plank in (%s)" % [str(mid_playing), str(_showing()), str(h.moment_playing()), str(h.final_box.visible)],
		mid_playing and _showing().is_empty() and not h.moment_playing() and h.final_box.visible and h.score_label.self_modulate.a == 1.0)
	var rolled: int = h.s.turn_count
	await big_ready()
	await _tap_key("roll")
	check("12c skip, the final-round opener: the next tap acts (Roll: %s)" % str(h.reveal_at > 0.0), h.reveal_at > 0.0 and h.holding)
	_game_release()

	# a token going free
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	give(1, 700)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_step(h.reveal_at + h.reveal_after() + 0.1)
	mid_playing = h.moment_playing()
	await _tap_felt()
	var glow: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("free_glow"))
	check("12c skip, a token going free: a tap as it glows (playing %s) ends it (glow %.2f), nothing playing (%s), Strike says Free (%s)" % [str(mid_playing), glow[0].a if not glow.is_empty() else -1.0, str(h.moment_playing()), words("strike")],
		mid_playing and glow.size() == 1 and glow[0].a == 0.0 and not h.moment_playing() and words("strike").contains("Free"))
	await _tap_key("strike")
	check("12c skip, a token going free: the next tap acts (Strike armed: %s)" % str(h.felt_card != null and is_instance_valid(h.felt_card)), h.felt_card != null and is_instance_valid(h.felt_card))
	_game_release()

	# the escape (Purgatory left on a roll with a low die)
	await screen([5, 2, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].purgatory = true
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(2 / 60.0)
	tap("roll")
	var release: float = h.escape_end - h.ESCAPE_S
	await _game_step(release + 0.3)
	mid_playing = h.moment_playing()
	await _tap_felt()
	check("12c skip, the escape: a tap as FREE is up (playing %s) ends it: the Master gone (%s), nothing showing (%s) or playing (%s), the number back (%.2f)" % [str(mid_playing), str(_master_up()), str(_showing()), str(h.moment_playing()), h.score_label.self_modulate.a],
		mid_playing and not _master_up() and _showing().is_empty() and not h.moment_playing())
	await big_ready()
	await _tap_key("pass")
	check("12c skip, the escape: the next tap acts (End turn: %s)" % h.view, h.view == "handover" or h.s.turn == 1)
	_game_release()


## Steps the game's clock in 1/30 s steps until no moment plays (at most limit s); returns the time.
func _until_quiet(limit: float) -> float:
	var t := 0.0
	while t < limit and h.moment_playing():
		await _game_step(1.0 / 30.0)
		t += 1.0 / 30.0
	return t


## Each moment's length, from its start (the tap that starts it) to its last change, against Stage 12c's numbers. A
## guard: a change to an export that makes a moment drag again fails here. Purgatory's and the crossing's
## limits were 3.2 and 2.0 then; raised for the Master's 1 s fade (Ben's card "Every exit", 2026-12-23), then for his moves
## 1.5 times as long ("As in the 1.5 clip (Recommended)") and his laugh before the words ("Laugh, then words (Recommended)", "B, 0.75 seconds"), and the crossing's for the name and the dying room
## at the trial clip's own speed ("It should animate exactly like the trial clip", Ben, 2026-12-29). The final-round opener's was 1.4 (his card "About 2 seconds (Recommended)", 2026-12-29).
func test_stage12c_lengths() -> void:
	var out := {}
	# Purgatory: from the roll's tap to the Master gone
	await screen([1, 2, 3], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 300)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	out.purgatory = await _until_quiet(8.0)
	_game_release()
	# the awakening: from the turn's start to its card
	await _round2(["wrath", "pride", "gluttony", "envy"])
	var t := 0.0
	while t < 5.0 and h.awaken_state == "play":
		await _game_step(1.0 / 30.0)
		t += 1.0 / 30.0
	out.awaken_card = t
	_game_release()
	# the hit
	await screen([6, 6, 5], 1, false, ["wrath", "lust", "gluttony", "pride"])
	give(0, 400)
	give(1, 500)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(h.reveal_at + h.reveal_after() + 0.1)
	tap("strike")
	tap("target1")
	tap("choose_points")
	out.hit = await _until_quiet(5.0)
	_game_release()
	# crossing 1000: from the number's landing (rev_count_at) to the plank
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var landed: float = h.rev_count_at
	out.cross = await _until_quiet(12.0) - landed
	_game_release()
	# the final-round opener
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 500
	h.s.seats[1].points = 1040
	last_round()
	h.animate = true
	h._refresh()
	tap("ready")
	lit()
	t = 0.0
	while t < 5.0 and h.dying == null and h.moment_playing():
		await _game_step(1.0 / 30.0)
		t += 1.0 / 30.0
	out.final_open = t
	out.final_rot = await _until_quiet(8.0)   # the room dying for the next player, at the crossing's own speed
	_game_release()
	# the escape: from its last point's landing (rev_count_at) to the end (#86: FREE waits for the points)
	await screen([5, 2, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].purgatory = true
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(2 / 60.0)
	tap("roll")
	var counted: float = h.rev_count_at
	out.escape = await _until_quiet(8.0) - counted
	_game_release()
	var lines := []
	for k in out:
		lines.append("%s %.2f s" % [k, out[k]])
	print("12c lengths: " + ", ".join(lines))
	check("12c lengths: Purgatory (roll’s tap to the Master gone) %.2f s (at most 4.45), the awakening’s card at %.2f s (at most 2.6), the hit %.2f s (at most 1.1), crossing 1000 after the number lands, the plank in and the Master gone, %.2f s (at most 9.3), the final-round opener %.2f s (at most 2.1), the room dying after it %.2f s (3.0 to 4.2), the escape after its last point lands, %.2f s (at most 1.5)" % [out.purgatory, out.awaken_card, out.hit, out.cross, out.final_open, out.final_rot, out.escape],
		out.purgatory <= 4.45 and out.awaken_card <= 2.6 and out.hit <= 1.1 and out.cross <= 9.3 and out.final_open <= 2.1 and out.final_rot > 3.0 and out.final_rot <= 4.2 and out.escape <= 1.5)


## A Lust Whisper swap that saves a falling roll (6, 2, 3 after the swap, 50 paid): the 6 pops (+60), then the −50 is its
## own step (the number drops to +10 in red, with a tick), then the punch on +10 in its own ink.
func test_stage12c_whisper() -> void:
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 100)
	tap("ready")
	tap("roll")
	h.animate = true
	tap("whisper")
	tap("target0")
	var cost: Dictionary = h.rev.get("cost", {})
	var pops: Array = h.rev.get("pops", [])
	check("12c Whisper: the reveal pops the 6 and has the 50 as its own last step (%d pops, cost %s)" % [pops.size(), str(cost)],
		pops.size() == 1 and int(cost.get("n", 0)) == 50 and float(cost.get("at", -1.0)) > float(pops[0].at) if not pops.is_empty() else false)
	if cost.is_empty() or pops.is_empty():
		_game_release()
		return
	var start: float = float(h.rev.start)
	await _game_step(start + float(pops[0].at) + h.POINT_FLY_S + 0.03)   # #86: as its number lands
	var after_pop: String = _score_text()
	var ticks0: int = h.ticks
	await _game_step(float(cost.at) + h.AFTER_FADE - float(pops[0].at) - h.POINT_FLY_S)
	var red: Color = h.score_label.modulate
	check("12c Whisper: +60 with the pop (%s), then the −50 step: +10 in red (%s, %s), with a tick (%d more)" % [after_pop, _score_text(), str(red), h.ticks - ticks0],
		after_pop == "+60" and _score_text() == "+10" and red.g < 0.5 and red.r > 0.9 and h.ticks - ticks0 == 1)
	await _game_step(float(h.rev.span) - float(cost.at) + 0.05)
	_game_release()
	check("12c Whisper: then the punch, and +10 at rest in its own ink (%s, %s), End turn taps" % [_score_text(), str(h.score_label.modulate)],
		_score_text() == "+10" and h.score_label.modulate == Color.WHITE and h.score_label.scale == Vector2.ONE and can_tap("pass") and h.panels[1].points.text == "110")


## Stage 12c, item 4: the log's "Nothing has happened yet." in the middle of its card, the choice card's name in the
## middle of its own box (it sits beside the two choices), on the iPhone and the iPhone Max; measured as 12b's.
func test_stage12c_centered() -> void:
	var report := []
	var ok := true
	for dev in ["iphone", "iphone_max"]:
		await table_at(dev, 0, [6, 5, 4])
		h._on_log()   # Stage 12h: no Match log in the Menu (tests/table_base.gd open_log)
		await _settle()
		var empty: Array = h.log_card.find_children("*", "Label", true, false).filter(func(l): return l.text == "Nothing has happened yet." and l.is_visible_in_tree())
		var o_log: float = _ink_off(empty[0])[0] if not empty.is_empty() else 999.0
		report.append("CENTER12c %s | Log | Nothing has happened yet. | %+.1f pt" % [dev, o_log])
		ok = ok and absf(o_log) <= 1.0
		tap("close_log")
		if can_tap("menu_close"):
			tap("menu_close")
		# the choice card: Wrath's Strike on Player 3, whose choice is up
		await table_at(dev, 0, [6, 5, 4], ["wrath", "gluttony", "lust", "pride"], func():
			for i in 4:
				h.s.seats[i].points = 400)
		tap("roll")
		tap("strike")
		tap("pick2")
		await _settle()
		var o_name := 999.0
		var name_txt := "-"
		if h.btn.has("choose_points"):
			# Stage 12f: the chooser's name is the band card's label line ("Player 3 is choosing"), over the tiles;
			# its ink's middle is measured against the card's middle
			var card: Control = h.btn.choose_points.get_parent().get_parent()
			var hl: Array = card.get_children().filter(func(c): return c is Label and c.has_meta("band_label"))
			if not hl.is_empty():
				var l: Label = hl[0]
				name_txt = l.text
				var r: Rect2 = l.get_global_rect()
				var w: float = minf(l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x, r.size.x)
				var x: float = r.get_center().x
				if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT:
					x = r.position.x + w / 2.0
				elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
					x = r.end.x - w / 2.0
				o_name = (x - card.get_global_rect().get_center().x) / h.pt_k
		report.append("CENTER12c %s | Choice card | %s (in its own box) | %+.1f pt" % [dev, name_txt, o_name])
		ok = ok and absf(o_name) <= 1.0
	TableScreen.fake_device = ""
	for line in report:
		print(line)
	check("12c centered: the log’s empty line and the choice card’s name within 1 pt of their middles on the iPhone and the iPhone Max (%s)" % "; ".join(report), ok and report.size() == 4)

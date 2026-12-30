## Table screen tests, #156 (Ben, 2026-12-30: "we need a transition animation between the sim selection screen and starting a
## match as well as between a match and the win screen"): ui/table/match_show.gd and what plays it, ui/table/page_change.gd.
## godot --headless --path . --script res://tests/match_show_test.gd [-- only=test_name]
extends "res://tests/page_change_test.gd"
const SLOW: float = TableScreen.MatchShow.SLOW   # the scenes' own moments, in seconds since the tap


func _initialize() -> void:
	await run("match_show_test", [
		test_show_starts,
		test_show_lands,
		test_show_opens,
		test_show_not,
		test_show_skip,
		test_show_turned,
		test_show_win,
		test_show_win_played,
		test_show_win_redraw,
		test_show_win_not,
		test_show_practice_win,
	])


## The Sin selection with this many people, motion on, all at rest.
func _setup(people: int, dev := "iphone") -> void:
	TableScreen.fake_device = dev
	await screen(null, 1, true, [], tall_of(dev))
	h.reduce_motion = false
	h.people = people
	h._refresh()
	h.animate = true
	h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	await _game_wait(0.5)


## Every person takes a Sin; the last pick starts the match.
func _pick(people: int) -> void:
	h._on_pick_sins()
	for i in people:
		h._on_pick(["pride", "wrath", "lust", "envy"][i])
		if i == people - 1:
			await _game_wait(0.5)   # the Sin pick stands still
		h._on_take_sin()


func test_show_starts() -> void:
	for people in [1, 2, 4]:
		for how in ["take", "deal"]:
			await _setup(people)
			if how == "take":
				await _pick(people)
			else:
				h._on_deal()
			var want: String = "windows" if people == 1 else "pass"
			check("%d playing, %s: the windows' scene plays (%s, %s), a CPU and the practice wait" % [people, how, _show(), h.view], _show() == want and h.change_dark and h.moment_busy() and h.view == ("turn" if people == 1 else "handover"))
			check("... with the four Sins of this match", h.change_show != null and h.change_show.sins == h.s.seats.map(func(q): return q.sin) and h.change_show.wins.size() == 4)
			await _game_wait(float(h.MatchShow.LAST[want]) + 0.05)
			check("... and is gone at its end", _show() == "" and _still() and not h.from_setup)


## The windows land on the table's own, on every device; on a shared phone where they will stand once the turn is up.
func test_show_lands() -> void:
	for dev in TableScreen.DEVICES:
		for people in [1, 2]:
			await _setup(people, dev)
			h._on_deal()
			if h.change_show == null:
				check("%s, %d playing: the scene plays" % [dev, people], false)
				continue
			var at: Array = h.change_show.seats
			var page_k: float = h.pt_k
			var full := Rect2(Vector2.ZERO, h.size)
			h.change_show.size = h.size   # headless the window is 64 by 64
			var big: Array = range(4).map(func(i): return h.change_show._big(i))
			lit()
			h.animate = false
			if people == 2:
				tap("ready")
			h._refresh()
			await held_frames(2)
			var off := 0.0
			for i in 4:
				var r: Rect2 = h.panels[i].window.get_global_rect()
				off = maxf(off, maxf((r.position - at[i].position).length(), (r.end - at[i].end).length()))
			check("%s, %d playing: the windows land on the table's (%.2f off at most, a point is %.2f)" % [dev, people, off, page_k], off < 0.5 * page_k)
			var least: float = minf(h.lay.gap, float(h.lay.get("side_gap", h.lay.gap)))
			h.box_memo.clear()
			h._refresh()
			var own: float = minf(h.lay.gap, float(h.lay.get("side_gap", h.lay.gap)))
			check("... and leave the table's layout as it is without them (gaps of %.1f, %.1f)" % [least, own], least >= 0.0 and is_equal_approx(least, own))
			var over := false
			for i in 4:
				for j in range(i):
					over = over or big[i].intersects(big[j])
			check("%s: standing large they are whole on the screen, none over another" % dev, not over and big.all(func(r): return full.encloses(r)))


## The new page's own opening waits for the scene, as it does for the dark.
func test_show_opens() -> void:
	await _setup(1)
	h._on_deal()
	await _game_step(1.25 * SLOW)
	check("before the light the turn's opening waits (%d held)" % h.change_held.size(), h.change_dark and h.change_held.size() > 0)
	await _game_step(0.12 * SLOW)
	check("then it starts, under the windows", not h.change_dark and h.change_held.is_empty() and _show() == "windows")
	await _game_wait(1.5)
	check("... and has played to its end", _still() and is_equal_approx(h.page.modulate.a, 1.0) and h.score_label.modulate.a == 1.0)
	check("the pass page's layout is its own again after a shared start", await _pass_layout())


func _pass_layout() -> bool:
	await _setup(2, "ipad_side")
	h._on_deal()
	var now := [h.lay, h.pt_k, h.band_gap]
	lit()
	h.animate = false
	h._refresh()
	return now[0] == h.lay and now[1] == h.pt_k and now[2] == h.band_gap


## What keeps the dimming.
func test_show_not() -> void:
	await _setup(1)
	h.reduce_motion = true
	h._on_deal()
	check("Reduce Motion: the match opens with the dimming", _show() == "" and h.change_dark)
	await _game_wait(0.6)
	h.reduce_motion = false
	h.restart_match()
	check("Restart: the dimming", _show() == "" and h.change_dark)
	await _game_wait(0.6)
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h._refresh()
	lit()
	await _game_wait(0.5)
	tap("end_rematch")
	check("Rematch: the dimming", _show() == "" and h.change_dark and h.page_key.begins_with("match:"))
	await _game_wait(0.6)
	# a saved match continued over the Sin selection (the practice's "Play a real match")
	var was: String = MatchSave.path
	MatchSave.path = "user://page_change_match.json"
	h.saves = true
	Rules.add_points(h.s, 0, 100)
	h.save_now()
	h.saves = false
	h.new_match()
	await _game_wait(0.6)
	h.saves = true
	check("the Sin selection is up (%s)" % h.page_key, h.page_key == "setup")
	check("... Continue over it", h.continue_match() and h.s.seats[0].points == 100)
	check("... the dimming", _show() == "" and h.change_dark)
	await _game_wait(0.6)
	MatchSave.clear()
	MatchSave.path = was


## A tap in the first 0.25 s does nothing; one after it ends the scene and does nothing else, as a mouse and as a phone's.
func test_show_skip() -> void:
	for phone in [false, true]:
		var who: String = "phone" if phone else "mouse"
		var kinds: Array = [true, false] if phone else [false]
		for kind in ["windows", "pass", "win"]:
			if kind == "win":
				await _table()
				Rules.add_points(h.s, 0, 1040)
				h.s.winner = 0
				h.s.phase = Rules.OVER
				h._refresh()
			else:
				await _setup(1 if kind == "windows" else 2)
				h._on_deal()
			var b := _top_button()
			await _game_step(0.1)
			for down in [true, false]:
				for k in kinds:
					_point(k, down)
			check("%s, %s: a second tap at 0.1 s does nothing" % [kind, who], _show() == kind and h.change_dark and b.get_meta("got") == [] and not h.skip_tap)
			await _game_step(0.2)
			for k in kinds:
				_point(k, true)
			check("%s, %s: a tap at 0.3 s ends it" % [kind, who], _show() == "" and _still())
			for k in kinds:
				_point(k, false)
			check("... and reaches nothing (%s)" % str(b.get_meta("got")), b.get_meta("got") == [] and not h.skip_tap)
			_point(false, true)
			_point(false, false)
			check("... the next one does", b.get_meta("got") == ["down", "pressed", "up"])
			b.get_parent().free()
			if kind == "win":
				await _game_step(1.0)
				check("... and the win page's glow still plays (%.2f)" % _with("win_halo")[0].a, _with("win_halo")[0].a > 0.95 and _with("win_row").all(func(r): return r.modulate.a == 0.0))
			_game_release()
			await _game_wait(0.3)


func test_show_turned() -> void:
	for kind in ["windows", "win"]:
		if kind == "win":
			await _win_now()
		else:
			await _setup(1)
			h._on_deal()
		await _game_step(0.6)
		h.size += Vector2(0, 40)
		await held_frames(1)
		check("%s: the screen changes size in the middle: it ends at once, nothing stays held" % kind, _show() == "" and _still())
		_game_release()
		await _game_wait(0.5)


func _win_now() -> void:
	await _table()
	Rules.add_points(h.s, 0, 1040)
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h._refresh()


func test_show_win() -> void:
	await _table()
	var at: Rect2 = h.panels[0].window.get_global_rect()
	Rules.add_points(h.s, 0, 1040)
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h._refresh()
	check("a win: the winner's window alone is copied, from its place at the table", _show() == "win" and h.change_show.wins.filter(func(w): return w != null).size() == 1 and h.change_show.seats[0] == at)
	await _game_step(0.6 * SLOW)
	check("... still there before it rises", h.change_show.wins[0].get_global_rect().is_equal_approx(at))
	await _game_step(0.7 * SLOW)
	check("... on the win page's after it", h.change_show.wins[0].get_global_rect().is_equal_approx(h.win_window.get_global_rect()) and h.change_dark)
	_game_release()
	await _game_wait(4.5)
	check("... then the page is whole", _still() and _with("win_row").all(func(r): return is_equal_approx(r.modulate.a, 1.0)) and h.win_window.self_modulate.is_equal_approx(Color.WHITE))


## The way a player reaches it: the last player of a round rolls and presses End turn, and the leader's 1040 stands.
func test_show_win_played() -> void:
	await _table()
	h.animate = false
	Rules.add_points(h.s, 1, 1040)
	h.s.turn = h.s.seats.size() - 1
	h.s.danse = true
	h.s.danse_turns = h.s.seats.map(func(_q): return int(h.s.cfg.danse_turns))   # everyone has had theirs: this is the last round
	h.awaken_seen = h.s.turn_count
	h.awaken_state = "done"
	h.view = "turn"
	h._refresh()
	tap("roll")
	h.animate = true
	h._refresh()
	await _game_wait(3.0)
	check("a match played to its end: End turn can be pressed (phase %s)" % h.s.phase, can_tap("pass") and _show() == "")
	tap("pass")
	check("... and the winner's window rises (winner %d, scene '%s')" % [h.s.winner, _show()], h.s.phase == Rules.OVER and h.s.winner == 1 and _show() == "win")
	await _game_wait(6.0)
	check("... then the win page is whole", _still() and _with("win_row").all(func(r): return is_equal_approx(r.modulate.a, 1.0)))


## The app coming back redraws the page: while it is still in the dark the glow is still to come.
func test_show_win_redraw() -> void:
	await _win_now()
	await _game_step(0.6)
	h._refresh()
	check("a redraw in the dark: the scene goes on, the glow waits", _show() == "win" and h.change_dark and _with("win_halo").size() == 1 and _with("win_halo")[0].a < 0.05)
	await _game_step(1.42 * SLOW - 0.6 + 1.0)
	check("... and plays (%.2f)" % _with("win_halo")[0].a, _with("win_halo")[0].a > 0.95 and _with("win_embers").size() == 1)
	_game_release()


func test_show_win_not() -> void:
	await _table()
	h.reduce_motion = true
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h._refresh()
	check("Reduce Motion: the win page dims in", _show() == "" and h.change_dark)
	await _table()
	h.s.draw = [0, 1]
	h.s.phase = Rules.OVER
	h._refresh()
	check("a draw: the win page dims in", _show() == "" and h.change_dark)
	await _game_wait(0.6)


func test_show_practice_win() -> void:
	await _table()
	h.animate = false
	h.start_practice()
	h.animate = true
	h._refresh()
	await _game_wait(0.5)
	h.view = "turn"
	h._refresh()
	await _game_wait(0.5)
	h.s.winner = h.practice.ME
	h.s.phase = Rules.OVER
	h._refresh()
	check("the practice's win: the scene plays, its next card waits (%s)" % h.page_key, _show() == "win" and h.moment_busy())
	await _game_wait(float(h.MatchShow.LAST["win"]) + 0.1)
	check("... and ends", _show() == "" and _still())

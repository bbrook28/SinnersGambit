## A later player passes the leader in the final round (ui/table/overtake.gd; Ben's card on the trial clip, 2026-12-27, "Right
## as it is (Recommended)"): the old leader's portrait dies, the new leader's comes back to color, "PLAYER 2 TAKES THE LEAD".
## The look's own tests and the helpers are tests/danse_test.gd's.
## godot --headless --path . --script res://tests/overtake_test.gd [-- only=test_name]
extends "res://tests/danse_test.gd"


func _initialize() -> void:
	await run("overtake_test", [test_played, test_cut, test_still, test_ways, test_not_passed, test_cpu, test_words])
	TableScreen.fake_device = ""


func _crowned() -> Array:
	return range(4).filter(func(i): return h.panels[i].plate.get_meta("leader"))


## At rest with these scores, motion on; then the leader changes without a roll, as after an ability.
func _passed(from: Array, to: Array, seat := 1, dev := "iphone", still := false) -> void:
	await _at(from, seat, Callable(), dev)
	h.reduce_motion = still
	await _moving()
	for i in 4:
		h.s.seats[i].points = to[i]


## To the moment's first frame.
func _to_the_passing() -> bool:
	for f in 600:
		if h.over_lead >= 0:
			return true
		await _game_step(1.0 / 60.0)
	return false


func _clock(t: float) -> void:
	await _game_step(t - h.OVER_FROM)


func _over_gone(what: String, lead: int) -> void:
	await _gone(what, [lead])
	check("... the crown on Player %d alone, the bar ‘%s’ whole, both plates whole" % [lead + 1, h.final_shown], _crowned() == [lead] and h.over_lead == -1 and h.final_beat.modulate.a == 1.0
		and range(4).all(func(i): return h.panels[i].plate.modulate.a == 1.0))


## Player 2 rolls past Player 1: the trial clip's order.
func test_played() -> void:
	await _at([1040, 970, 910, 640], 1)
	h.s.rng = Faces.new([6, 6, 6, 6, 6])
	await _moving()
	tap("roll")
	check("the roll passes the leader (%d)" % h.s.seats[1].points, h.s.seats[1].points > 1040)
	var early := []
	var quiet := []
	for f in 900:
		await _game_step(1.0 / 60.0)
		if h.over_lead >= 0:
			break
		if not h.moment_busy():
			quiet.append(f)
		if h.look_lead != [0] or _crowned() != [0] or h.final_beat.text != "BEAT 1040":
			early.append(f)
	check("until the count has landed all still shows Player 1 leading (%d frames did not)" % early.size(), early.is_empty() and h.over_lead == 1)
	# the practice's next card came up in such a gap, and the old leader's roses then fell over its words (0.45.0)
	check("from the roll to the passing others wait, the count's last moment too (%d frames did not)" % quiet.size(), quiet.is_empty())
	_is("the page under the picture is the new leader's", [1])
	check("the leader's roses wait, the crown and the bar too", h.look_roses.modulate.a == 0.0 and not _crowned().has(1) and h.final_beat.text == "BEAT 1040")
	check("others wait for it, and a tap can skip it", h.moment_busy() and h.moment_playing())
	await _clock(1.1)
	check("Player 2's points stand before anything burns: %s" % h.panels[1].points.text, h.panels[1].points.text == str(h.s.seats[1].points))
	await _game_step(1.28)
	check("at 2.4 s Player 1 has no crown", _crowned().is_empty() and h.panels[0].plate.modulate.a == 1.0)
	check("the roses have fallen, the new ones not yet come, no title", not h.over_old[0].visible and h.over_new.modulate.a < 0.001 and h.dying_words.all(func(w): return not w.visible))
	await _game_step(0.62)
	check("at 3.0 s Player 2 has the roses and the crown", h.over_new.modulate.a == 1.0 and _crowned() == [1] and h.panels[1].plate.modulate.a == 1.0 and h.final_beat.text == "BEAT 1040")
	await _game_step(0.5)
	check("then the title: %s" % " ".join(h.dying_words.map(func(w): return w.text)), h.dying_words.map(func(w): return w.text) == ["PLAYER 2", "TAKES THE LEAD"] and h.dying_words.all(func(w): return w.modulate.a == 1.0))
	await _game_step(1.35)
	check("it goes, and the bar says ‘%s’" % h.final_beat.text, h.dying_words.all(func(w): return not w.visible) and h.final_beat.text == "YOU LEAD")
	await _game_step(0.4)
	await _over_gone("after it", 1)
	_game_release()


## A tap, a redraw or a turned screen in the middle of it: the finished look at once.
func test_cut() -> void:
	for at in [1.4, 2.6, 3.6, 4.6]:   # the old leader dying, the new one's crown, the title, the bar
		for how in ["tap", "redraw", "resize"]:
			await _passed([1040, 970, 910, 640], [1040, 1080, 910, 640])
			check("it plays", await _to_the_passing())
			await _clock(at)
			match how:
				"tap": h.skip_moments()
				"redraw": h._refresh()
				"resize": h._on_resized()
			await _game_step(0.3)
			await _over_gone("a %s at %.1f s" % [how, at], 1)
			_game_release()


## Reduce Motion: fades where they stand; nothing falls, flies or grows.
func test_still() -> void:
	await _passed([1040, 970, 910, 640], [1040, 1080, 910, 640], 1, "iphone", true)
	check("Reduce Motion: it plays", await _to_the_passing())
	var old: Transform2D = h.over_old[0].get_transform()
	var new: Transform2D = h.over_new.get_transform()
	check("no petals", not h.dying.get_children().any(func(c): return c is TableScreen._Motes))
	await _clock(1.55)
	check("the roses fade over (%.2f and %.2f)" % [h.over_old[0].modulate.a, h.over_new.modulate.a], h.over_old[0].modulate.a > 0.1 and h.over_old[0].modulate.a < 0.9 and h.over_new.modulate.a > 0.1 and h.over_new.modulate.a < 0.9)
	check("... where they are", h.over_old[0].get_transform() == old and h.over_new.get_transform() == new)
	await _game_step(1.5)
	var was: Vector2 = h.dying_words[0].scale
	await _game_step(0.5)
	check("the title fades in where it stands", h.dying_words[0].scale == was and h.dying_words[0].modulate.a == 1.0)
	await _game_step(2.0)
	await _over_gone("after it", 1)
	_game_release()


## Every way a new sole leader comes: an ability's points, the leader knocked down, two tied leaders passed.
func test_ways() -> void:
	for c in [["another seat's gain", [1040, 970, 910, 640], [1040, 970, 1100, 640], 2, 1],
			["the leader hit under the second", [1080, 1040, 910, 640], [1000, 1040, 910, 640], 1, 1],
			["two tied leaders passed at once", [1040, 970, 1040, 640], [1040, 1080, 1040, 640], 1, 2]]:
		await _passed(c[1], c[2])
		if c[2][0] < c[1][0]:
			h.hit_due = {0: c[2][0] - c[1][0]}   # another player's ability took it
		var shown: String = h.final_beat.text
		h._refresh()   # as after an ability: the page is drawn again before the moment
		check("%s: the bar and the look wait (%s)" % [c[0], h.final_beat.text], h.final_beat.text == shown and not h.look_lead.has(c[3]) and not _crowned().has(c[3]))
		check("... it plays, %d old leader(s) dying" % c[4], await _to_the_passing() and h.over_old.size() == c[4] and h.dying_words[0].text == "PLAYER %d" % (c[3] + 1))
		await _game_step(4.9)
		await _over_gone("after it", c[3])
		_game_release()


## A tie, a tie broken, a leader who has paid for something and is behind: no title, the plain fade.
func test_not_passed() -> void:
	for c in [["a tie", [1040, 970, 910, 640], [1040, 1040, 910, 640], [0, 1]],
			["a tie broken by one of the two", [1040, 1040, 910, 640], [1040, 1100, 910, 640], [1]],
			["the leader behind after paying", [1010, 970, 910, 640], [960, 970, 910, 640], [1]]]:
		await _passed(c[1], c[2])
		h._refresh()
		var played := false
		for f in 90:
			await _game_step(1.0 / 60.0)
			played = played or h.over_lead >= 0 or h.dying != null
		_is(c[0], c[3])
		check("... with no title, and nothing waits", not played and not h.moment_busy())
		check("... the crown and the bar follow (%s, ‘%s’)" % [_crowned(), h.final_shown], _crowned() == ([] if c[3] == [0, 1] else [1]) and h.final_box.visible and h.final_beat.visible and h.final_beat.text.contains("GOAL") == c[0].contains("paying"))   # nobody over 1000: the goal (from 700, Ben, 2026-12-29)
		_game_release()


func test_cpu() -> void:
	await _passed([1040, 970, 910, 640], [1040, 1080, 910, 640])
	h.s.seats[1].cpu = true
	check("a computer player's passing plays too", await _to_the_passing())
	var speeds: Array = h.moment_tweens.filter(func(tw): return tw != null and tw.is_valid()).map(func(tw): return tw.get_meta("speed", 0.0))
	check("... at the speed of its moments (%s)" % str(speeds), not speeds.is_empty() and speeds.min() == h.CPU_MOMENT_SPEED)
	_game_release()


## On every screen, long typed names too: both lines inside the board, apart, clear of the dice, no line under 13 points.
func test_words() -> void:
	for dev in TableScreen.DEVICES:
		for long in [false, true]:
			fit_names = ["", "W".repeat(TableScreen.new().NAME_MAX), "", ""] if long else []
			await _passed([1040, 970, 910, 640], [1040, 1080, 910, 640], 1, dev)
			await _to_the_passing()
			# the falling roses are painted from code, which the fit check's walk never reaches (tests/fit_check.gd PAINTERS)
			var r: Control = h.over_old[0]
			var shape: Vector2 = r.size * r.scale / TableScreen._Roses.PIC.get_size()
			check("%s: the old leader's roses start in their picture's own shape (%.4f as wide for their height)" % [dev, shape.x / shape.y], absf(shape.x / shape.y - 1.0) <= 0.01)
			await _clock(3.6)
			var board: Rect2 = h.table_node.get_global_rect()
			var a: Rect2 = h.dying_words[0].big(1.0)
			var b: Rect2 = h.dying_words[1].big(1.0)
			var rows: Array = h.table_node.find_children("*", "HBoxContainer", true, false).filter(func(c): return c.has_meta("dice_row"))
			var dice: float = rows[0].global_position.y
			var least: float = minf(h.dying_words[0]._full, h.dying_words[1]._full) / h.real_k
			check("%s%s: %.0f and %.0f of %.0f px wide, %.1f pt apart, %.1f pt over the dice, letters %.1f pt" % [dev, ", long name" if long else "", a.size.x, b.size.x, board.size.x, (b.position.y - a.end.y) / h.pt_k, (dice - b.end.y) / h.pt_k, least],
				board.encloses(a) and board.encloses(b) and a.end.y < b.position.y and (dice - b.end.y) / h.pt_k >= h.WORDS_OVER_DICE - 0.1 and least >= 13.0)
			_game_release()
	fit_names = []

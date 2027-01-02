## Table screen tests, #92 (Ben's cards of 2026-12-24: "Keep it (Recommended)" on the win page, the dice throw and the page
## dimming; "Fade, no overlap (Recommended)" on closing menus): ui/table/page_change.gd. The throw's own check is in
## tests/table_core_test.gd ("the conjure and the throw"). Helpers in tests/table_base.gd.
## godot --headless --path . --script res://tests/page_change_test.gd [-- only=test_name]
extends "res://tests/table_stage12f_test.gd"

const SINS := ["wrath", "pride", "gluttony", "envy"]


func _initialize() -> void:
	await run("page_change_test", [
		test_cards_listed,
		test_cards_fade,
		test_cards_no_overlap,
		test_page_melts,
		test_melt_redrawn,
		test_page_dims,
		test_end_turn_twice,
		test_finger_down,
		test_button_in_dark,
		test_cpu_turns,
		test_continue,
		test_turned,
		test_win,
		test_win_reduce,
	])


## A table on Player 1's turn, motion on, all at rest; a grey picture stands in for the last frame.
func _table(faces := [6, 5, 4]) -> void:
	TableScreen.fake_device = "iphone"
	await screen(faces, 1, false, SINS, 1704, 786)
	tap("ready")
	h.animate = true
	h._refresh()
	h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	await _game_wait(1.2)


## The old page's or card's picture is up (the layer is made at the first change).
func _pic() -> bool:
	return h.change_pic != null and h.change_pic.visible


func _still() -> bool:
	return not _pic() and (h.change_cover == null or not h.change_cover.visible) and not h.change_dark and h.change_held.is_empty()


## _all_cards must hold every card that _transitions looks at (its list has one more place, the main menu's).
func test_cards_listed() -> void:
	await _table()
	check("every card is known to the fades (%d here, %d in _transitions)" % [h._all_cards().size(), h.seen_cards.size() - 1], h._all_cards().size() == h.seen_cards.size() - 1)


func test_cards_fade() -> void:
	await _table()
	for name in ["game_menu", "rules_page", "sin_card", "log_card", "confirm_card", "notes_card", "pick_card"]:
		if name == "pick_card":
			h.picking = true
		h.get(name).visible = true
		h._refresh()
		await _game_wait(0.4)
		h.picking = false
		h.get(name).visible = false
		h._refresh()
		var up: bool = h.change_pic.visible and h.change_pic.modulate.a == 1.0
		var blocks: bool = h.change_dark or h.change_pic.mouse_filter != Control.MOUSE_FILTER_IGNORE
		await _game_step(0.09)
		var mid: float = h.change_pic.modulate.a
		await _game_wait(0.15)
		check("%s closed: gone at once for the game, its picture fades over %.2f s (%.2f half way), takes no tap" % [name, h.ANIM_CARD, mid], up and not blocks and mid > 0.02 and mid < 0.8 and _still())


func test_cards_no_overlap() -> void:
	await _table()
	tap("menu")
	await _game_wait(0.4)
	tap("menu_restart")
	check("Menu to the restart question: the Menu goes at once, no picture over the new card", h.confirm_card.visible and not h.game_menu.visible and not _pic())
	await _game_wait(0.4)
	tap("confirm_no")
	check("back to the Menu: the question goes at once too", h.game_menu.visible and not h.confirm_card.visible and not _pic())
	await _game_wait(0.4)
	tap("menu_close")
	check("the Menu closed: it fades", _pic())
	await _game_step(0.05)
	tap("menu")
	check("the Menu opened again while it still fades: the old picture goes at once", h.game_menu.visible and not _pic())
	await _game_wait(0.4)


## One page of a match gives way to the next by melting, never through the dark (Ben's card "Use the cross-fade (Recommended)",
## 2027-01-01), with Reduce Motion too; what the dimming holds back, the melt does.
func test_page_melts() -> void:
	for reduce in [false, true]:
		await _table()
		h.reduce_motion = reduce
		h.animate = false
		tap("roll")
		tap("pass")
		h.animate = true
		h._refresh()
		await _game_wait(0.5)
		var tag: String = "Reduce Motion" if reduce else "motion on"
		check("%s: on the pass page, all still" % tag, h.view == "handover" and _still())
		tap("ready")
		check("%s: I'm Player 2: the turn is there at once for the game, the old page whole over it, no dark" % tag, h.view == "turn" and _pic() and h.change_pic.modulate.a == 1.0 and not h.change_cover.visible)
		check("... the page under it is at full light, its buttons too", is_equal_approx(h.page.modulate.a, 1.0) and h.token_row.modulate.a == 1.0 and h.score_label.modulate.a == 1.0)
		check("... a CPU and the practice wait for it (moment_busy)", h.moment_busy())
		var rolls: int = h.result_seq
		await _tap_at(_mid(h.btn.roll))
		check("... a tap on Roll in the melt does nothing", h.result_seq == rolls and h.change_dark)
		var dark := false
		for f in 7:
			await _game_step(1.0 / 60.0)
			dark = dark or h.change_cover.visible
		var mid: float = h.change_pic.modulate.a
		check("... half way the two lie over each other (%.2f), never dark" % mid, mid > 0.1 and mid < 0.9 and not dark and not h.change_cover.visible)
		await _game_wait(h.PAGE_MELT_S)
		check("... gone after %.2f s, nothing stays held, taps land" % h.PAGE_MELT_S, _still() and can_tap("roll"))
		h._refresh()
		check("a redraw of the same page does nothing of the kind", _still())
	h.reduce_motion = false


## The page drawn again in the middle of a melt: the old picture goes on fading, and nothing of the first drawing shows over it.
func test_melt_redrawn() -> void:
	await _table()
	h.s.turn = 1
	h.s.turn_count += 1
	h._refresh()
	await _game_step(0.1)
	var a: float = h.change_pic.modulate.a
	h._refresh()
	check("a redraw in the melt: the picture stays as it was (%.2f), no old look over the page" % a, _pic() and is_equal_approx(h.change_pic.modulate.a, a) and h.change_dark and h.ghost_root.get_children().filter(func(n): return not n.is_queued_for_deletion()).is_empty())
	await _game_wait(0.3)
	check("... and it ends", _still())
	h.s.turn = 2
	h.s.turn_count += 1
	h._refresh()
	h.size += Vector2(0, 40)
	await held_frames(1)
	check("the screen turned in a melt: it ends at once, nothing stays held", _still())


## Outside a match the page dims: a restart is a new match.
func test_page_dims() -> void:
	await _table()
	h._on_restart() if h.has_method("_on_restart") else h.restart_match()
	check("a new match: it is there at once for the game, the old page over it, going dark", h.change_pic.visible and h.change_dark and h.change_cover.visible and h.change_cover.modulate.a < 0.05)
	check("... a CPU and the practice wait for it (moment_busy)", h.moment_busy())
	await _game_step(0.21)
	check("dark after %.2f s: the old page is gone, taps land again" % h.PAGE_DARK_S, not h.change_pic.visible and not h.change_dark and h.change_cover.visible and h.change_held.is_empty())
	await _game_wait(0.22)
	check("lit after %.2f s" % (h.PAGE_DARK_S + h.PAGE_LIGHT_S), _still() and is_equal_approx(h.page.modulate.a, 1.0))


func test_end_turn_twice() -> void:
	var was: String = MatchSave.path
	MatchSave.path = "user://page_change_match.json"
	await _table()
	h.saves = true
	tap("roll")
	await _game_wait(3.0)
	var turn: int = h.s.turn
	var count: int = h.s.turn_count
	var at: Vector2 = _mid(h.btn.pass)
	await _tap_at(at)
	var saved := FileAccess.get_file_as_string(MatchSave.path)
	await _tap_at(at)
	check("End turn tapped twice: one turn on (%d to %d)" % [turn, h.s.turn], h.s.turn == (turn + 1) % 4 and h.s.turn_count == count + 1 and h.view == "handover")
	await _game_wait(0.6)
	check("the match is saved at the tap, and the melt writes nothing after it", saved.length() > 100 and saved == FileAccess.get_file_as_string(MatchSave.path))
	MatchSave.clear()
	MatchSave.path = was


## A finger that skipped a moment and is still down as the page goes dark, lifted in the dark: the skip ends with it, so the
## next tap lands (its release was lost before, and every later tap on the win page with it). As a mouse, and as a phone's
## tap: a screen touch, then the mouse press the engine makes from it, then the two releases.
func test_finger_down() -> void:
	for phone in [false, true]:
		await _table()
		tap("roll")
		await _game_step(0.1)
		var kinds: Array = [true, false] if phone else [false]
		for k in kinds:
			_point(k, true)
		var skipped: bool = h.skip_tap and h.skip_downs == kinds.size()
		Rules.add_points(h.s, 0, 1040)
		h.s.winner = 0
		h.s.phase = Rules.OVER
		h._refresh()
		var dark: bool = h.change_dark
		for k in kinds:
			_point(k, false)
		check("%s: a skip's finger lifted in the dark ends the skip (skipped %s, dark %s, still down %d)" % ["phone" if phone else "mouse", skipped, dark, h.skip_downs], skipped and dark and not h.skip_tap and h.skip_downs == 0)
		lit()
		var b := _top_button()
		_point(false, true)
		_point(false, false)
		check("... and the first tap in the light reaches what it is on (%s)" % str(b.get_meta("got")), b.get_meta("got") == ["down", "pressed", "up"] and can_tap("end_rematch"))
		b.get_parent().free()
		await _game_wait(0.5)


## In the dark a new tap reaches no button; a button held since before the dark is let go by its finger's release.
func test_button_in_dark() -> void:
	await _table()
	var b := _top_button()
	h._on_restart() if h.has_method("_on_restart") else h.restart_match()
	_point(false, true)
	_point(false, false)
	check("a tap in the dark reaches no button (%s)" % str(b.get_meta("got")), h.change_dark and b.get_meta("got") == [])
	await _game_wait(0.6)
	_point(false, true)
	h._on_restart() if h.has_method("_on_restart") else h.restart_match()
	var dark: bool = h.change_dark
	_point(false, false)
	check("a button held as the dark comes is let go in it (%s)" % str(b.get_meta("got")), dark and b.get_meta("got") == ["down", "pressed", "up"] and not b.is_pressed())
	b.get_parent().free()
	await _game_wait(0.6)


## A button over everything, where _point touches (headless, the window is 64 by 64); its "got" lists what reached it.
func _top_button() -> Button:
	var over := CanvasLayer.new()
	over.layer = 100
	root.add_child(over)
	var b := Button.new()
	b.size = Vector2(64, 64)
	b.set_meta("got", [])
	b.button_down.connect(func(): b.get_meta("got").append("down"))
	b.button_up.connect(func(): b.get_meta("got").append("up"))
	b.pressed.connect(func(): b.get_meta("got").append("pressed"))
	over.add_child(b)
	return b


func _point(is_touch: bool, down: bool) -> void:
	var at := Vector2(20, 20)
	if not is_touch:
		touch(at, down)
		return
	var e := InputEventScreenTouch.new()
	e.pressed = down
	e.position = at
	root.push_input(e, true)


## Into and out of a computer player's turn the page melts too, and the turn shows none of a person's buttons (Ben's card "Use the
## cross-fade (Recommended)", 2027-01-01); its win has its scene like any other.
func test_cpu_turns() -> void:
	await _table()
	h.s.seats[1].cpu = true
	h.s.turn = 1
	h.s.turn_count += 1
	h._refresh()
	check("into a computer player's turn: it melts, and there are no buttons at the foot", _pic() and not h.change_cover.visible and h.page.modulate.a == 1.0 and not h.token_row.is_visible_in_tree() and not can_tap("roll") and h.buttons.get_children().all(func(c): return not c.visible))
	await _game_step(0.3)
	h.s.turn = 2
	h.s.turn_count += 1
	h.view = "handover"
	h._refresh()
	check("out of it: the same melt", _pic() and not h.change_cover.visible and h.page.modulate.a == 1.0)
	await _game_step(0.3)
	h.s.turn = 1
	h.view = "turn"
	h._refresh()
	await _game_step(0.3)
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h._refresh()
	check("a computer player's win: the scene plays there too", h.change_dark and _show() == "win")
	await _game_wait(1.7)


## Continue draws the page twice (a new table, then the saved match): one light, and nothing of the first shows.
func test_continue() -> void:
	var was: String = MatchSave.path
	MatchSave.path = "user://page_change_match.json"
	await _table()
	h.saves = true
	Rules.add_points(h.s, 0, 630)
	h._refresh()
	await _game_wait(0.5)
	h.return_to_main()
	check("Return to main menu dims, with no second black over it", h.main_menu.visible and h.change_dark and (h.menu_cover == null or not h.menu_cover.visible))
	await _game_wait(0.6)
	check("... and is lit", _still())
	h.main_menu.visible = false
	check("the saved match is back", h.continue_match() and h.s.seats[0].points == 630)
	check("... in one dimming, no old look over it (%d)" % h.ghost_root.get_child_count(), h.change_dark and h.ghost_root.get_children().filter(func(n): return not n.is_queued_for_deletion()).is_empty())
	await _game_wait(0.6)
	check("... and is lit", _still())
	MatchSave.clear()
	MatchSave.path = was


func test_turned() -> void:
	await _table()
	h._on_restart() if h.has_method("_on_restart") else h.restart_match()
	check("a restart dims", h.change_dark and h.change_pic.visible)
	h.size += Vector2(0, 40)
	await held_frames(1)
	check("the screen changes size in the middle: the change ends at once, nothing stays held", _still())
	await _game_wait(0.5)


func _win(reduce: bool) -> void:
	await _table()
	h.reduce_motion = reduce
	Rules.add_points(h.s, 0, 1040)
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h._refresh()
	await _game_step(0.45 if reduce else 1.42 * h.MatchShow.SLOW + 0.25)   # 0.25 s after the new page may start: the dimming's 0.2, the scene's 1.42 of its own time

func _with(meta: String) -> Array:
	return h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta(meta) and not n.is_queued_for_deletion())


func test_win() -> void:
	await _win(false)
	var rows: Array = _with("win_row")
	check("the win page lit: Rematch can be tapped, the scores wait", can_tap("end_rematch") and rows.size() == 4 and rows.all(func(r): return r.modulate.a == 0.0))
	check("the glow and the embers are as large as the window (%s)" % str(h.win_window.size), _with("win_halo").size() == 1 and _with("win_halo")[0].size == h.win_window.size and _with("win_embers").size() == 1 and _with("win_embers")[0].size == h.win_window.size)
	await _game_step(1.0)
	var full: float = _with("win_halo")[0].a
	check("... at its full by 1.2 s (%.2f)" % full, full > 0.95)
	await _game_step(3.0)
	check("then the scores are in, a faint glow stays (%.2f), the embers are gone" % _with("win_halo")[0].a, rows.all(func(r): return is_equal_approx(r.modulate.a, 1.0)) and absf(_with("win_halo")[0].a - 0.32) < 0.01 and _with("win_embers").is_empty() and h.win_window.self_modulate.is_equal_approx(Color.WHITE))
	await _win(false)
	h._refresh()
	check("a redraw in the middle shows the page finished", _with("win_row").all(func(r): return r.modulate.a == 1.0) and _with("win_embers").is_empty() and absf(_with("win_halo")[0].a - 0.32) < 0.01)
	_game_release()


func test_win_reduce() -> void:
	await _win(true)
	check("Reduce Motion: the glow, no embers", _with("win_halo").size() == 1 and _with("win_embers").is_empty())
	await _game_wait(3.5)
	check("... and the scores come in", _with("win_row").all(func(r): return is_equal_approx(r.modulate.a, 1.0)))


## #156 (ui/table/match_show.gd): the scene playing now ("": none).
func _show() -> String:
	return h.change_show.kind if h.change_show != null else ""

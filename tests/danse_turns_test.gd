## The final round's last turns: the room dies again for each other player who is handed the phone (Ben, 2026-12-29: "Other
## players should see the decay too"). ui/table/final_look.gd _room_lives, ui/table/dying_room.gd _open_dies. The look's own
## tests and the helpers are tests/danse_test.gd's; a file of its own keeps both under run_all.sh's time limit.
## godot --headless --path . --script res://tests/danse_turns_test.gd [-- only=test_name]
extends "res://tests/danse_test.gd"


func _initialize() -> void:
	await run("danse_turns_test", [test_handed, test_handed_cut, test_handed_still, test_handed_who, test_handed_once])
	TableScreen.fake_device = ""


## Player `seat` is about to be handed the phone for their last turn: the pass page, with motion.
func _handed(seat := 1, pts := [1040, 830, 610, 640], more := Callable(), dev := "iphone", still := false) -> void:
	await _at(pts, seat, more, dev)
	h.room_seen = []   # the page above was theirs already
	h.view = "handover"
	h.animate = true
	h.reduce_motion = still
	h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	h._refresh()
	await _game_step(1.0)


## The turn opened, to the frame the room starts to die; how long that took.
func _open_to_the_rot() -> float:
	tap("ready")
	for f in 400:
		if h.dying != null:
			return f / 60.0
		await _game_step(1.0 / 60.0)
	return -1.0


## Ben, 2026-12-29: "Other players should see the decay too", then "Their card, then decay (Recommended)".
func test_handed() -> void:
	for dev in ["iphone", "duo_folded", "ipad_side"]:
		for pts in [[1040, 830, 610, 640], [1040, 830, 1040, 640]]:
			var leads: Array = [0] if pts[2] < 1000 else [0, 2]
			await _handed(1, pts, Callable(), dev)
			_is("%s: the pass page before a last turn" % dev, [])
			var arts: Array = h.page.find_children("*", "Control", true, false).filter(func(c): return c is TableScreen._Arch and c.tex != null)
			check("... its portrait in color", arts.size() == 1 and not arts[0].tex.resource_path.contains("purgatory"))
			tap("ready")
			await _game_step(1.4)
			var said: Array = h.moment_layer.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("final_open_line"))
			check("the card is up: ‘%s’" % (said[0].text if said.size() == 1 else "none"), said.size() == 1 and said[0].text.begins_with("Your last turn.") and said[0].modulate.a == 1.0)
			_is("under it", [])
			check("the red bar is there", h.final_box.visible and h.dying == null)
			var hint: String = h.title.text
			await _game_step(h.PAGE_MELT_S + h.FINAL_OPEN_S - 1.4 + 0.3)   # the opening waits for the melt (2027-01-01)
			check("then the room starts to die, the score bar whole", h.dying != null and h.dying_words.is_empty() and h.score_bar.modulate.a == 1.0)
			_is("under the picture that rots away", leads)
			check("the message bar keeps its words (%s)" % h.title.text, h.title.text == hint)
			check("the leader's silver edge waits for the rot", h.dying.get_child(0).material.get_shader_parameter("spared") == false)
			check("a tap can skip it", h.moment_playing() and h.moment_busy())
			await _game_step(h.ROT_END - h.ROT_FROM)
			await _gone("after it", leads)
			_game_release()


## One tap ends the card and the decay together; a redraw or a turned screen leaves the dead room too.
func test_handed_cut() -> void:
	for at in [0.8, 3.0, 5.5]:   # the card, the rot, its end
		for how in ["tap", "redraw", "resize"]:
			await _handed()
			tap("ready")
			await _game_step(at)
			check("the %s plays" % ("card" if at < 2.0 else "rot"), h.moment_playing() and (h.dying != null) == (at > 2.0))
			match how:
				"tap": h.skip_moments()
				"redraw": h._refresh()
				"resize": h._on_resized()
			await _game_step(0.3 if how == "tap" else 1.0)   # a redraw under the card: the plain fade
			await _gone("a %s %.1f s into it" % [how, at], [0])
			_game_release()


func test_handed_still() -> void:
	await _handed(1, [1040, 830, 610, 640], Callable(), "iphone", true)
	_is("Reduce Motion: the pass page", [])
	var secs := await _open_to_the_rot()
	check("the card, then a fade without petals or dust (%.2f s)" % secs, secs > 1.9 and not h.dying.get_children().any(func(c): return c is TableScreen._Motes))
	await _game_step(h.STILL_FADE_S + 0.1)
	await _gone("after it", [0])
	_game_release()


## Ben's card "Each person handed the phone (Recommended)": not a computer player's turn, not the only person's.
func test_handed_who() -> void:
	for c in [["a computer player's turn", [1]], ["the only person's turn", [0, 2, 3]]]:
		await _at([1040, 830, 610, 640], 1, func():
			for i in c[1]:
				h.s.seats[i].cpu = true)
		h.room_seen = []
		h.animate = true
		h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
		h._refresh()
		_is("%s opens dead already" % c[0], [0])
		var died := false
		for f in 200:
			await _game_step(1.0 / 60.0)
			died = died or h.dying != null
			if c[1] == [1] and f > 30:
				break   # the computer goes on to play
		check("... and nothing dies again", not died)
		_game_release()
	await _handed(1, [1040, 830, 610, 640], func(): h.s.seats[0].cpu = true)
	_is("handed over after a computer player crossed, two or more people", [])
	_game_release()
	for held in [true, false]:
		await _handed(1, [1040, 830, 610, 640], func(): h.s.seats[1].purgatory = held)
		var secs := await _open_to_the_rot()
		check("%s sees it (%.2f s)" % ["a player in Purgatory" if held else "a free player", secs], secs > 1.9)
		await _game_step(h.ROT_END)
		await _gone("after it", [0])
		_game_release()


## It dies once a turn: not again on a redraw or after the roll, and not after a crossing on the same turn before the roll.
func test_handed_once() -> void:
	await _handed()
	await _open_to_the_rot()
	await _game_step(5.0)
	h._refresh()
	await _game_step(1.0)
	await _gone("a redraw later in the turn", [0])
	h.s.rng = Faces.new([1, 2, 4, 1, 2])
	tap("roll")
	await _game_step(6.0)
	_is("after the roll", [0])
	_game_release()
	await _crosses(2)
	h.final_open_seen = -1   # as when the points came before the roll: the turn's card has not been up
	await _to_the_rot()
	await _game_step(5.0)
	var back := false
	h._refresh()
	for f in 240:
		await _game_step(1.0 / 60.0)
		back = back or not h.look_on or h.dying != null
	check("1000 crossed before the roll: the room stays dead while the turn's card plays", not back)
	_game_release()

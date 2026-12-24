## Table screen tests, #86 round 1 (Ben's cards of 2026-12-23): the thrown dice, the points flying into THIS TURN, and an
## escape's points before FREE. The helpers are in tests/table_base.gd.
## godot --headless --path . --script res://tests/table_throw_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("table_throw_test", [
		test_throw_rest,
		test_throw_skip,
		test_throw_reduce,
		test_throw_swap,
		test_throw_box,
		test_escape_order,
		test_escape_reduce,
		test_escape_skip,
	])


func _go(n: int, faces: Array) -> void:
	await screen(faces + [1, 1, 1], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].dice = n
	h._refresh()
	h.animate = true
	tap("ready")
	await _game_wait(0.8)
	tap("roll")

func _throws() -> Array:
	return h.table_node.get_children().filter(func(c): return c.has_meta("throw") and not c.is_queued_for_deletion())


func test_throw_rest() -> void:
	await _go(9, [6, 1, 5, 2, 4, 3, 6, 5, 4])
	await _game_wait(3.0)
	var arts: Array = h.tray.get_children().filter(func(c): return c.has_meta("pips")).map(func(c): return c.get_meta("pips"))
	check("at rest: every die at rest, shown, low ones on the shared dim; score scale 1; no number or trail left (%d)" % h.fx_layer.get_children().filter(func(c): return not c.is_queued_for_deletion()).size(),
		arts.all(func(a): return a.at_rest()) and h.tray.get_children().all(func(c): return c.modulate.a == 1.0) and arts.all(func(a): return not a.dim or a.material == TableScreen._Face._dim_material()) and h.score_label.scale == Vector2.ONE and h.fx_layer.get_children().filter(func(c): return not c.is_queued_for_deletion()).is_empty())


func test_throw_skip() -> void:
	for at in [0.05, 0.2, 0.5, 0.9]:
		await _go(3, [6, 5, 4])
		await _game_step(at)
		h.skip_reveal()
		await process_frame
		var bad: int = h.tray.get_children().filter(func(c): return c.modulate.a != 1.0 or (c.has_meta("pips") and not c.get_meta("pips").at_rest())).size()
		var air: int = 0
		for t in _throws(): air += t.dice.filter(func(q): return q.u > 0.0 and q.u < 1.0).size()
		check("skip at %.2f: %d dice not at rest, %d still in the air, %s, End turn %s" % [at, bad, air, _score_text(), str(can_tap("pass"))], bad == 0 and air == 0 and _score_text() == "+150" and can_tap("pass"))
		_game_release()
	await _go(3, [6, 5, 4])
	await _game_step(0.15)
	h._refresh()   # built again mid-air (a rotation)
	await _game_step(2.0)
	_game_release()
	check("redraw mid-air: %s, End turn %s, dice shown" % [_score_text(), str(can_tap("pass"))], _score_text() == "+150" and can_tap("pass") and h.tray.get_children().all(func(c): return c.modulate.a == 1.0))


func test_throw_reduce() -> void:
	await screen([6, 5, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h.reduce_motion = true
	tap("ready")
	tap("roll")
	var moved := 0
	var embers := 0
	for i in 90:
		await _game_step(1.0 / 60.0)
		moved += h.tray.get_children().filter(func(c): return c.has_meta("pips") and not c.get_meta("pips").at_rest()).size()
		embers += h.embers_now().filter(func(e): return e.light != null).size()
	_game_release()
	check("Reduce Motion: %d thrown boxes, %d moved dice, %d lit embers, %s" % [_throws().size(), moved, embers, _score_text()], _throws().is_empty() and moved == 0 and embers == 0 and _score_text() == "+150")


func _air() -> int:
	var n := 0
	for t in _throws(): n += t.dice.size()
	return n

## Through the real buttons. order: the script of taps after the roll has settled; want: dice thrown by the last one.
func _swap(name: String, sins: Array, faces: Array, taps: Array, want: int, set_up := Callable()) -> void:
	await screen(faces, 1, false, sins)
	turns(1)
	give(1, 200)
	if set_up.is_valid(): set_up.call()
	h.animate = true
	tap("ready")
	await _game_wait(0.8)
	for k in taps.size():
		if not can_tap(taps[k]):
			check("%s: no button %s (have %s)" % [name, taps[k], " ".join(h.btn.keys())], false)
			return
		tap(taps[k])
		if k < taps.size() - 1: await _game_wait(2.6)
	var n := _air()
	var cast: int = 0
	await process_frame
	await _game_step(0.05)
	cast = h.embers_now().size()
	check("%s: dice now %s, %d thrown (want %d), %d forming in a flare" % [name, str(h.s.seats[1].last_roll), n, want, cast], n == want)
	await _game_wait(2.5)
	check("%s: at rest after, End turn %s" % [name, str(can_tap("pass"))], h.tray.get_children().all(func(c): return c.modulate.a == 1.0) and can_tap("pass"))


## Ben's card "Reroll thrown, swap not (Recommended)", through the real buttons.
func test_throw_swap() -> void:
	var L := ["wrath", "lust", "gluttony", "pride"]
	var E := ["wrath", "envy", "gluttony", "pride"]
	await _swap("Whisper, ordinary roll", L, [6, 5, 1, 1, 2, 4], ["roll", "whisper", "target0"], 0)
	await _swap("Whisper, falling roll", L, [6, 5, 1, 1, 2, 3], ["roll", "whisper", "target0"], 0)
	await _swap("roll with Glance", E, [6, 1, 1, 1, 2, 3], ["glance", "roll"], 3)
	await _swap("Spark out of turn", L, [6, 5, 1, 6, 6, 5, 2], ["roll", "settle", "spark_out"], 1)
	await _swap("Grasp copying Whisper", E, [6, 5, 1, 1, 5, 4], ["roll", "grasp"] + (["target0"]), 0, func(): h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "whisper"}))


## Every size: the dice are only ever drawn on the open felt, clear of the score bar.
func test_throw_box() -> void:
	for dev in TableScreen.DEVICES:
		TableScreen.fake_device = dev
		var D: Dictionary = TableScreen.DEVICES[dev]
		await screen([6, 5, 4, 6, 5, 1, 1], 1, false, ["gluttony", "pride", "wrath", "envy"], int(round(1080.0 * D.h / D.w)))
		h.s.seats[0].dice = 5
		h._refresh()
		h.animate = true
		tap("ready")
		await _game_wait(0.8)
		tap("roll")
		await _game_step(0.1)
		var t: Array = _throws()
		var ok := t.size() == 1
		var words := "none"
		if ok:
			var r: Rect2 = t[0].get_global_rect()
			var row: Rect2 = h.tray.get_global_rect()
			var bar: Rect2 = h.score_bar.get_global_rect()
			ok = r.grow(1).encloses(row) and not r.grow(-1).intersects(bar) and h.table_node.get_global_rect().encloses(r)
			var die: float = h.tray.get_child(0).size.y
			words = "%.1f dice above the row, %.1f below" % [(row.position.y - r.position.y) / die, (r.end.y - row.end.y) / die]
		check("throw box on %s: %s" % [dev, words], ok)
		_game_release()
	TableScreen.fake_device = ""


func _esc(faces: Array, tall := TALL) -> void:
	await screen(faces + [1, 1, 1], 1, false, ["gluttony", "pride", "wrath", "envy"], tall)
	h.s.seats[0].purgatory = true
	h.s.seats[0].dice = faces.size()
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(0.9)
	tap("roll")
func _word():
	var w: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("escape_word"))
	return w[0] if not w.is_empty() else null


func _watch_escape(faces: Array, tag: String) -> void:
	await _esc(faces)
	var t := 0.0
	var o := {"gone": -1.0, "first": -1.0, "free": -1.0, "free_end": -1.0, "end_turn": -1.0}
	var both := 0; var hidden := 0; var over := 0
	for i in 330:
		await _game_step(1.0 / 60.0); t = (i + 1) / 60.0
		var up: bool = h.master_rise != null and is_instance_valid(h.master_rise) and h.master_rise.rise > 0.0
		var fl := false
		for c in h.fx_layer.get_children():
			if c.has_meta("pop_float") and not c.is_queued_for_deletion() and c.modulate.a > 0.01: fl = true
		if fl and up and h.master_rise.rise > 0.3: over += 1
		if o.gone < 0 and not up: o.gone = t
		if o.first < 0 and _score_text() != "+0" and _score_text() != "0":
			o.first = t
			if h.score_label.self_modulate.a < 0.95: hidden += 1
		var wa: float = _word().modulate.a if _word() != null else 0.0
		if o.free < 0 and wa > 0.0: o.free = t
		if o.free > 0 and o.free_end < 0 and wa == 0.0 and t > o.free + 0.2: o.free_end = t
		if wa > 0.0 and fl: both += 1
		if o.end_turn < 0 and can_tap("pass") and h.btn.pass.modulate.a > 0.99: o.end_turn = t
	_game_release()
	var gone_at: float = h._release_at() + h.MASTER_SINK_S
	check("%s %s: he is gone MASTER_SINK_S after he lets go:  %.2f (want %.2f)" % [tag, str(faces), o.gone, gone_at], absf(o.gone - gone_at) <= 0.04)
	check("%s %s: Master gone %.2f, first point %.2f, FREE %.2f to %.2f, End turn %.2f; frames: points with FREE %d, points over him %d, THIS TURN hidden at the first point %d; ends %s a %.2f" % [tag, str(faces), o.gone, o.first, o.free, o.free_end, o.end_turn, both, over, hidden, _score_text(), h.score_label.self_modulate.a], both == 0 and over == 0 and hidden == 0 and h.score_label.self_modulate.a == 1.0 and o.free > 0.0 and o.end_turn > 0.0 and (o.first < 0.0 or o.first < o.free))


## The first point leaves once the Master has gone, THIS TURN is back for it, and FREE comes after the last.
func test_escape_order() -> void:
	for f in [[5, 2, 6], [2, 5, 6, 4], [5, 6, 4, 2], [6, 6, 5, 4, 1], [6, 6, 6, 6, 6, 6, 6, 6, 1], [1, 2, 3]]:
		await _watch_escape(f, "escape")
	check("his fade is 1 second, as Ben set it on 2026-12-23 (%.2f)" % h.MASTER_SINK_S, is_equal_approx(h.MASTER_SINK_S, 1.0))


func _watch_reduced(f: Array) -> void:
	h.reduce_motion = true
	h.s.seats[0].purgatory = true
	h.s.seats[0].dice = f.size()
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh(); tap("ready"); await _game_wait(0.9); tap("roll")
	var both := 0; var first := -1.0; var free := -1.0; var a := -1.0
	for i in 300:
		await _game_step(1.0 / 60.0)
		var fl: bool = h.fx_layer.get_children().any(func(c): return c.has_meta("pop_float") and not c.is_queued_for_deletion() and c.modulate.a > 0.01)
		var wa: float = _word().modulate.a if _word() != null else 0.0
		if wa > 0 and fl: both += 1
		if free < 0 and wa > 0: free = i / 60.0
		if first < 0 and not _score_text() in ["+0", "0"]: first = i / 60.0; a = h.score_label.self_modulate.a
	_game_release()
	check("reduced %s: first point %.2f (THIS TURN %.2f), FREE %.2f, together %d frames" % [str(f), first, a, free, both], both == 0 and a > 0.9)


func test_escape_reduce() -> void:
	for f in [[5, 2, 6], [6, 6, 5, 4, 1]]:
		await screen(f, 1, false, ["gluttony", "pride", "wrath", "envy"])
		await _watch_reduced(f)


func test_escape_skip() -> void:
	for at in [0.3, 0.9, 1.8]:
		await _esc([6, 6, 5, 4, 1])
		await _game_step(at)
		h.skip_moments()
		await process_frame
		await process_frame
		check("skip at %.1f: %s a %.2f, FREE %.2f, playing %s, End turn %s" % [at, _score_text(), h.score_label.self_modulate.a, _word().modulate.a if _word() != null else 0.0, str(h.moment_playing()), str(can_tap("pass"))], _score_text() == "+210" and h.score_label.self_modulate.a == 1.0 and can_tap("pass") and not h.moment_playing() and (_word() == null or _word().modulate.a == 0.0))
		_game_release()

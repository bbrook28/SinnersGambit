## Table screen tests, Stage 12: the roll's reveal (12b; the helpers are in tests/table_base.gd).
## godot --headless --path . --script res://tests/table_stage12_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const MatchSave = preload("res://ui/match_save.gd")


func _initialize() -> void:
	await run("table_stage12_test", [
		test_stage12b_reveal,
		test_stage12b_reveal_skip,
		test_stage12b_reveal_reduce,
		test_stage12b_reveal_length,
		test_stage12b_turn_cards,
		test_stage12b_cards_resume,
	])


## The pops, the count with them, the dim, the punch and then the tokens (ui/table_screen.gd, "Stage 12b: the roll's
## reveal"), on the game's own clock.
func test_stage12b_reveal() -> void:
	await screen([6, 2, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	tap("ready")
	tap("roll")
	var pops: Array = h.rev.get("pops", [])
	var order: Array = pops.map(func(p): return p.die.get_index())
	var ats: Array = pops.map(func(p): return snappedf(float(p.at), 0.001))
	var st: float = float(h.rev.get("start", -1.0))
	var want0: float = maxf(0.0, float(pops[0].die.get_meta("settle_at")) - st) if pops.size() == 2 else -1.0
	var want1: float = maxf(want0 + h.POP_GAP, float(pops[1].die.get_meta("settle_at")) - st) if pops.size() == 2 else -1.0
	check("12b: a roll of 6, 2, 4 pops the two scoring dice in row order (%s), the first as it has settled, the next POP_GAP on (%s, want %.3f, %.3f)" % [str(order), str(ats), want0, want1],
		pops.size() == 2 and order[0] < order[1] and is_equal_approx(ats[0], snappedf(want0, 0.001)) and is_equal_approx(ats[1], snappedf(want1, 0.001)))
	var span: float = want1 + h.POP_S + h.PUNCH_S
	check("12b: the reveal ends POP_GAP + POP_S + PUNCH_S + AFTER_FADE after it starts (%.3f)" % (h.reveal_at + h.reveal_after()),
		is_equal_approx(h.reveal_at + h.reveal_after(), float(h.rev.start) + span + h.AFTER_FADE))
	var low = h.tray.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) == 2)[0].get_meta("pips")
	var start: float = float(h.rev.start)
	check("12b: the reveal starts as the last die touches the table (%.3f s, it settles at %.3f)" % [start, h.reveal_at],
		is_equal_approx(start, h.reveal_at - h.ANIM_DIE * (1.0 - h.DIE_FORM_PART)))
	await _game_step(start + 0.06)
	var floats: Array = h.fx_layer.get_children().filter(func(c): return c.has_meta("pop_float"))
	var shown_float: int = floats.filter(func(f): return f.modulate.a > 0.0).size()
	var light: float = float(low.material.get_shader_parameter("light")) if low.material is ShaderMaterial else -1.0
	check("12b: just after the landing the first die has popped: +60 (%s), its +60 floats over it (%d shown), the 2 dims (light %.2f), the tokens, button and hint dark (%.2f, %.2f), End turn off" % [_score_text(), shown_float, light, h.token_row.modulate.a, h.title.modulate.a],
		_score_text() == "+60" and shown_float == 1 and light < 1.0 and light > 0.55 and h.token_row.modulate.a == 0.0 and h.title.modulate.a == 0.0 and not can_tap("pass"))
	await _game_step(want1 - want0)
	check("12b: the second pop brings the number to +100 (%s)" % _score_text(), _score_text() == "+100")
	await _game_step(span - want1 - h.PUNCH_S * 0.5 - 0.06 + want0)
	var punch: float = h.score_label.scale.x
	var flash: float = h.total_box.modulate.r
	check("12b: half way through the punch the number is larger (%.3f) and the pill flashes (%.2f), still nothing to tap" % [punch, flash],
		punch > 1.08 and flash > 1.2 and not can_tap("pass"))
	await _game_step(h.PUNCH_S * 0.5 + h.AFTER_FADE + 0.05)
	_game_release()
	floats = h.fx_layer.get_children().filter(func(c): return c.has_meta("pop_float") and not c.is_queued_for_deletion())
	check("12b: then the tokens, button and hint are lit (%.2f, %.2f), End turn taps, the number at rest on +100, the 2 on the shared dim, no float left (%d)" % [h.token_row.modulate.a, h.title.modulate.a, floats.size()],
		h.token_row.modulate.a == 1.0 and h.title.modulate.a == 1.0 and can_tap("pass") and h.score_label.scale == Vector2.ONE and _score_text() == "+100" and low.dim and low.material == TableScreen._Face._dim_material() and floats.is_empty() and h.rev.is_empty())


## A tap on the table while the roll is revealed ends it, the landing included.
func test_stage12b_reveal_skip() -> void:
	await screen([6, 5, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_step(0.1)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	h._on_reveal_tap(ev)
	await process_frame
	var faces: Array = h.tray.get_children().filter(func(c): return c.has_meta("pips")).map(func(c): return c.get_meta("pips"))
	check("12b skip: a tap 0.1 s into the roll ends it at once: +150 (%s), every die at rest and lit, End turn taps, the tokens lit (%.2f)" % [_score_text(), h.token_row.modulate.a],
		_score_text() == "+150" and faces.all(func(a): return a.at_rest()) and h.tray.get_children().all(func(c): return c.modulate.a == 1.0) and can_tap("pass") and h.token_row.modulate.a == 1.0 and h.rev.is_empty())
	_game_release()


## Reduce Motion: fades only (no pop, no rise, no punch); the number still counts with the dice.
func test_stage12b_reveal_reduce() -> void:
	await screen([6, 5, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h.reduce_motion = true
	tap("ready")
	tap("roll")
	var big := 1.0
	var ys := []
	var texts := []
	var n := int(ceil((h.reveal_at + h.reveal_after()) * 60.0))
	for i in n:
		await _game_step(1.0 / 60.0)
		for p in h.rev.get("pops", []):
			var art = p.die.get_meta("pips")
			big = maxf(big, maxf(art.squash.x, h.score_label.scale.x))
		var f: Array = h.fx_layer.get_children().filter(func(c): return c.has_meta("pop_float") and c.modulate.a > 0.0)
		if not f.is_empty():
			ys.append(snappedf(f[0].position.y, 0.5))
		if not texts.has(_score_text()):
			texts.append(_score_text())
	_game_release()
	check("12b Reduce Motion: no die or number grows (largest %.3f), the floats stay put (%d samples, one height), the number counts +60, +110, +150 (%s)" % [big, ys.size(), str(texts)],
		big == 1.0 and (ys.is_empty() or ys.all(func(y): return y == ys[0])) and texts.has("+60") and texts.has("+110") and texts.back() == "+150" and can_tap("pass"))


## The brief's lengths: about 1.2 s for three scoring dice, no more than about 2 s for nine, from the tap on Roll to the
## tokens lit.
func test_stage12b_reveal_length() -> void:
	var out := {}
	for n in [3, 9]:
		var faces := []
		for i in n:
			faces.append(6)
		await screen(faces + [1, 1, 1], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.s.seats[0].dice = n
		h._refresh()
		h.animate = true
		tap("ready")
		tap("roll")
		out[n] = h.reveal_at + h.reveal_after()
	check("12b lengths: three scoring dice %.2f s (about 1.2), nine %.2f s (no more than about 2)" % [out[3], out[9]],
		out[3] <= 1.35 and out[9] <= 2.05)


## Stage 12b, item 1 (Ben after 0.36.0: "Certain cards are persisting between turns and only go away once dismissed"):
## every card that belongs to a turn is gone when the turn ends. The overlays block End turn by taps, so the turn change
## is driven by its own call (_on_pass, what End turn and the practice's rivals call), with the card up.
func test_stage12b_turn_cards() -> void:
	var gone := func(what: String) -> void:
		check("12b stuck cards: %s, then the turn ends: gone on the next player's pass page and turn (seat %d, view %s; seat card %s, Sin card %s, ledger %s, felt card %s, choice card %s, seat_show %d, sin_show %s)" % [what, h.s.turn, h.view, str(h.seat_card.visible), str(h.sin_card.visible), str(h.ledger_card.visible), str(h.felt_card != null and is_instance_valid(h.felt_card)), str(_choice_up()), h.seat_show, str(h.sin_show)],
			h.s.turn == 1 and not h.seat_card.visible and not h.sin_card.visible and not h.ledger_card.visible and not (h.felt_card != null and is_instance_valid(h.felt_card) and h.felt_card.is_inside_tree()) and not _choice_up() and h.seat_show == -1 and h.sin_show.is_empty())
	# a seat's card (a portrait's tap)
	await screen([6, 5, 4,  4, 4, 4], 1, false, ["wrath", "gluttony", "pride", "envy"])
	tap("ready")
	tap("roll")
	tap("sin1")
	check("12b: a portrait's tap opens the seat card", h.seat_card.visible and h.seat_show == 1)
	h._on_pass()
	gone.call("a seat's card up")
	tap("ready")
	gone.call("a seat's card up (after I'm the next player)")
	# a Sin's card (the seat card's Sin card button)
	await screen([6, 5, 4,  4, 4, 4], 1, false, ["wrath", "gluttony", "pride", "envy"])
	tap("ready")
	tap("roll")
	tap("sin1")
	tap("seat_sin")
	check("12b: the seat card's Sin card button opens the Sin's card", h.sin_card.visible and not h.sin_show.is_empty())
	h._on_pass()
	tap("ready")
	gone.call("a Sin's card up")
	# the ledger card (the total's pill)
	await screen([6, 5, 4,  4, 4, 4], 1, false, ["wrath", "gluttony", "pride", "envy"])
	tap("ready")
	tap("roll")
	tap("ledger_open")
	check("12b: the pill opens the ledger card", h.ledger_card.visible)
	h._on_pass()
	tap("ready")
	gone.call("the ledger card up")
	# the target card (Strike armed) and the choice card (Strike on a player: their choice)
	await screen([6, 5, 4,  4, 4, 4], 1, false, ["wrath", "gluttony", "pride", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	check("12b: Strike armed puts the target card on the felt", h.felt_card != null and is_instance_valid(h.felt_card))
	h._on_pass()
	tap("ready")
	gone.call("the target card up")
	await screen([6, 5, 4,  4, 4, 4], 1, false, ["wrath", "gluttony", "pride", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	check("12b: Strike on Player 2 puts their choice card up (%s)" % str(_choice_up()), _choice_up())
	h._on_pass()
	tap("ready")
	gone.call("the choice card up")
	# the awakening's card (each seat's first turn of round 2): it holds the roll, so its turn cannot end under it; it is
	# keyed to the turn, so the next seat's turn shows that seat's own awakening, never the one before
	TableScreen.rules_over = {}
	await screen([6, 6, 5,  4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.round_number = 2
	h.s.turn_count = 4
	h._refresh()
	tap("ready")
	var first: String = str(h.awaken_card.get_meta("words", "")) if h.awaken_card != null and is_instance_valid(h.awaken_card) else ""
	var blocked: bool = not can_tap("pass")
	for n in 4:
		if can_tap("awaken_ok"):
			tap("awaken_ok")
	tap("roll")
	tap("pass")
	tap("ready")
	var next: String = str(h.awaken_card.get_meta("words", "")) if h.awaken_card != null and is_instance_valid(h.awaken_card) and h.awaken_card.is_inside_tree() else ""
	check("12b stuck cards: Wrath's awakening (%s) holds the turn (End turn off: %s); on Pride's turn the awakening up is Pride's own (%s)" % [first.get_slice("\n", 0), str(blocked), next.get_slice("\n", 0)],
		first.begins_with("WRATH AWAKENS") and blocked and not next.contains("WRATH") and (next == "" or next.begins_with("PRIDE AWAKENS")))
	TableScreen.rules_over = {"abilities_round": 1}


## A resume from a save with a turn's card up: the card is not up on the turn that comes back.
func test_stage12b_cards_resume() -> void:
	MatchSave.path = "user://table_stage12_match.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MatchSave.path))
	await screen([6, 5, 4,  4, 4, 4], 1, false, ["wrath", "gluttony", "pride", "envy"])
	h.saves = true
	tap("ready")
	tap("roll")
	tap("sin1")
	h.save_now()
	var up: bool = h.seat_card.visible
	var old: Control = h
	h = TableScreen.new()
	h.menu_first = true
	h.saves = true
	h.rng = RandomNumberGenerator.new()
	h.size = old.size
	old.get_parent().add_child(h)
	old.get_parent().remove_child(old)
	old.free()
	await process_frame
	await process_frame
	var ok: bool = h.continue_match()
	await process_frame
	check("12b stuck cards: saved with the seat card up (%s), Continue opens the turn with no card up (continued %s; seat %s, Sin %s, ledger %s, Menu %s)" % [str(up), str(ok), str(h.seat_card.visible), str(h.sin_card.visible), str(h.ledger_card.visible), str(h.game_menu.visible)],
		up and ok and not h.seat_card.visible and not h.sin_card.visible and not h.ledger_card.visible and not h.game_menu.visible and not h.cards_up())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MatchSave.path))


## A choice card (Strike's or Cut a Deal's) is on the table.
func _choice_up() -> bool:
	return h.find_children("*", "", true, false).any(func(c): return c.has_meta("table_card") and c.is_visible_in_tree() and not c.is_queued_for_deletion())

## Table screen tests, Stage 12f: the action cards. Every card holds its own buttons; while a card is up everything under
## it is dimmed and takes no tap but the Menu, and a tap outside the card does nothing (the helpers are in
## tests/table_base.gd, table_stage12_test.gd and table_stage12c_test.gd).
## godot --headless --path . --script res://tests/table_stage12f_test.gd [-- only=test_name]
extends "res://tests/table_stage12c_test.gd"


func _initialize() -> void:
	await run("table_stage12f_test", [
		test_stage12f_card_up,
		test_stage12f_hubris,
	])


## The middle of a control on screen (viewport units).
func _mid(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


## Hubris armed before the roll on Pride's turn (Player 4 scored 50 last).
func _hubris_up() -> void:
	await screen([6, 1, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.seats[3].last_score = 50
	tap("ready")
	tap("hubris")
	await process_frame


## The card-up rule, on Hubris's card and on Strike's target card: the bottom row is drawn dimmed and switched off, a tap
## on it or on the felt outside the card changes nothing, and the Menu still opens.
func test_stage12f_card_up() -> void:
	await _hubris_up()
	var blocks: Array = h.card_layer.get_children().filter(func(c): return c.has_meta("card_block"))
	check("Hubris armed: a card is up, with its blocker under it on the cards layer", h.card_up and blocks.size() == 1 and h.felt_card != null and h.felt_card.get_parent() == h.card_layer)
	var toks: Array = h.token_row.get_children()
	check("under the card the tokens are off and drawn dimmed (%s)" % str(toks.map(func(b): return [b.get_meta("key", ""), b.disabled, snappedf(b.modulate.a, 0.01)])),
		toks.all(func(b): return b.disabled and b.modulate.a <= 0.46) and not can_tap("hubris"))
	check("no Cancel token and no bottom button under the card: they are on the card", not h.token_row.get_children().any(func(b): return b.get_meta("key", "") == "back")
		and h.felt_card.is_ancestor_of(h.btn.back) and h.felt_card.is_ancestor_of(h.btn.roll))
	# a real tap on the armed token's place, on the felt outside the card, on the dice: nothing changes
	var before: Dictionary = h.act.duplicate(true)
	await _tap_at(_mid(toks[0]))
	await _tap_at(_mid(toks[2]))
	var felt_r: Rect2 = Rect2(h.lay.table.position * h.pt_k, Vector2(h.lay.table.size.x, 20.0) * h.pt_k)
	await _tap_at(felt_r.get_center())
	check("taps on the tokens and on the felt outside the card do nothing (act %s)" % str(h.act), h.act == before and h.card_up and not h.seat_card.visible and not h.ledger_card.visible)
	# the Menu takes its tap through the blocker
	await _tap_at(_mid(h.help_btn))
	check("the Menu still opens while the card is up", h.game_menu.visible)
	h.game_menu.visible = false
	h._refresh()
	await process_frame
	# Cancel on the card, by a real tap: the card goes, the tokens are live again
	await _tap_at(_mid(h.btn.back))
	await process_frame
	check("Cancel on the card backs out: nothing armed, no card, the plain Roll is back (%s)" % h.btn.roll.text, h.act.is_empty() and not h.card_up and h.btn.roll.text == "Roll 3 dice" and can_tap("hubris"))

	# Strike's target card: the windows are under the blocker, its PICKs and its Cancel take the taps
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		Rules.add_points(h.s, i, 200)
	h.s.seats[1].last_roll = [5, 4]
	tap("ready")
	tap("roll")
	await process_frame
	tap("strike")
	await process_frame
	check("Strike armed: the target card is up, Cancel in its header", h.card_up and h.felt_card != null and h.felt_card.is_ancestor_of(h.btn.back)
		and h.felt_card.find_children("*", "Control", true, false).any(func(c): return c.has_meta("target_head") and c.is_ancestor_of(h.btn.back)))
	var win: Control = h.panels[1].window
	await _tap_at(_mid(win))
	check("a real tap on a rival's window does nothing while the card is up (act %s)" % str(h.act.args), not h.act.is_empty() and not h.act.args.has("target"))
	await _tap_at(_mid(h.btn.pick1))
	check("a real tap on the card's PICK fires it: Player 2 is the target", h.act.get("args", {}).get("target", -1) == 1 or (h.act.is_empty() and h.log.entries.size() > 0))


## Hubris's big card: HUBRIS, BEAT n, its sentence, the ten marks, the two outcomes and its own buttons, inside the felt
## between the band's top and the hint's foot; Roll with Hubris on the card rolls with it.
func test_stage12f_hubris() -> void:
	await _hubris_up()
	var c: Control = h.felt_card
	var tbl: Rect2 = h.lay.table
	var top: float = (tbl.position.y + h.lay.t_band.position.y) * h.pt_k
	var foot: float = h.lay.hint.end.y * h.pt_k
	var r: Rect2 = c.get_global_rect()
	check("the card is from the band's top to the hint's foot (%.1f to %.1f; card %.1f to %.1f)" % [top, foot, r.position.y, r.end.y], absf(r.position.y - top) < 1.0 and r.end.y <= foot + 1.0)
	check("its words: HUBRIS, BEAT 50, the sentence, the two outcomes (%s)" % str(h.felt_words), h.felt_words == ["HUBRIS", "BEAT 50", "With your 3 dice.", "About 6 in 10: the roll scores 80 more.", "About 4 in 10: it scores 0."])
	var rb: Rect2 = h.btn.roll.get_global_rect()
	var cb: Rect2 = h.btn.back.get_global_rect()
	check("its buttons are inside the card, 44 tall, Roll with Hubris on the gold frame (%s / %s)" % [str(rb), str(cb)], r.encloses(rb) and r.encloses(cb) and absf(rb.size.y - 44.0 * h.pt_k) < 1.0 and absf(cb.size.y - 44.0 * h.pt_k) < 1.0
		and str(h.btn.roll.get_meta("piece", "")) == "frame_gold")
	var need: float = float(c.get_meta("need_pt"))
	check("what is on it fits inside its 18 pt padding (%.1f of %.1f pt)" % [need, r.size.y / h.pt_k - 36.0], need <= r.size.y / h.pt_k - 36.0)
	var inner: Rect2 = r.grow_individual(-26.0 * h.pt_k, -18.0 * h.pt_k, -26.0 * h.pt_k, -18.0 * h.pt_k)
	var kids: Array = h.felt_card.get_child(0).get_children()
	var last: Rect2 = kids[-1].get_global_rect()
	var first: Rect2 = kids[0].get_global_rect()
	check("as drawn, its lines are inside the padding (first %.1f, last's foot %.1f; inside %.1f to %.1f)" % [first.position.y, last.end.y, inner.position.y, inner.end.y], first.position.y >= inner.position.y - 0.5 and last.end.y <= inner.end.y + 0.5)
	await _tap_at(_mid(h.btn.roll))
	await process_frame
	check("Roll with Hubris on the card rolls with Hubris: 60 beats 50, +140 (%s)" % ledger_text(), h.act.is_empty() and ledger_text().begins_with("Roll +140 incl. Hubris +80 ") and h.log.lines()[0].contains("declared Hubris"))

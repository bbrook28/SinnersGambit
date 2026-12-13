## Table screen tests, Stage 12f: the action cards. Every card holds its own buttons; while a card is up everything under
## it is dimmed and takes no tap but the Menu, and a tap outside the card does nothing (the helpers are in
## tests/table_base.gd, table_stage12_test.gd and table_stage12c_test.gd).
## godot --headless --path . --script res://tests/table_stage12f_test.gd [-- only=test_name]
extends "res://tests/table_stage12c_test.gd"


func _initialize() -> void:
	await run("table_stage12f_test", [
		test_stage12f_card_up,
		test_stage12f_hubris,
		test_stage12f_band,
		test_stage12f_awaken,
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
## between the band's top (since Stage 12g, 4 under the score bar) and the hint's foot; Roll with Hubris on the card rolls with it.
func test_stage12f_hubris() -> void:
	await _hubris_up()
	var c: Control = h.felt_card
	var tbl: Rect2 = h.lay.table
	var top: float = h._under_bar() * h.pt_k   # Stage 12g: 4 under the score bar, which stays in view
	var foot: float = h.lay.hint.end.y * h.pt_k
	var r: Rect2 = c.get_global_rect()
	check("the card is from 4 under the score bar to the hint's foot (%.1f to %.1f; card %.1f to %.1f), the bar in view and clear of it" % [top, foot, r.position.y, r.end.y], absf(r.position.y - top) < 1.0 and r.end.y <= foot + 1.0
		and h.score_bar.is_visible_in_tree() and not r.intersects(h.score_bar.get_global_rect()))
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


## A band card's checks: on the cards layer, inside the felt from the band's top, its tiles 44 tall, clear of the dice
## by BAND_DICE_GAP, Cancel on it.
func _band_ok(name: String) -> bool:
	var cards: Array = h.card_layer.get_children().filter(func(c): return c.has_meta("band_card"))
	if cards.size() != 1:
		check("%s: one band card up (%d)" % [name, cards.size()], false)
		return false
	var c: Control = cards[0]
	var r: Rect2 = c.get_global_rect()
	var felt: Rect2 = Rect2((h.lay.table.position + Vector2(h.RIM_PT, h.RIM_PT)) * h.pt_k, (h.lay.table.size - 2.0 * Vector2(h.RIM_PT, h.RIM_PT)) * h.pt_k)
	var dice_top: float = (h.lay.table.position.y + h.lay.t_dice.position.y) * h.pt_k
	var ok: bool = felt.encloses(r) and r.end.y <= dice_top - h.BAND_DICE_GAP * h.pt_k + 1.0 and _on_card(h.btn.back) and c.is_ancestor_of(h.btn.back)
	var tiles_ok := true
	for b in h._buttons_in(c):
		tiles_ok = tiles_ok and absf(b.size.y - 44.0 * h.pt_k) < 1.0 and r.encloses(b.get_global_rect())
	check("%s: the band card is in the felt, clear of the dice, its buttons 44 tall inside it, Cancel on it (card %s, dice top %.0f)" % [name, str(r), dice_top], ok and tiles_ok and h.card_up)
	return ok and tiles_ok


## The band cards: Strike's choice (a label line over Lose 50, Lend a die and Cancel), Bite's tiles (the whole tile the
## Pick), Feast's, Superiority's and Glance's confirm with Cancel; real taps on them do what the bottom row did.
func test_stage12f_band() -> void:
	# Strike's choice, Player 2 choosing
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		Rules.add_points(h.s, i, 200)
	h.s.seats[1].last_roll = [5, 4]
	tap("ready")
	tap("roll")
	tap("strike")
	tap("pick1")
	await process_frame
	if _band_ok("Strike's choice"):
		var lab: Array = h.card_layer.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("band_label"))
		check("its label says who chooses (%s)" % (lab[0].text if not lab.is_empty() else "none"), not lab.is_empty() and lab[0].text == "Player 2 is choosing")
		await _tap_at(_mid(h.panels[1].window))
		check("a real tap on a window does nothing while the choice is up", h.card_up and not h.act.is_empty() and h.btn.has("choose_points"))
		var pts: int = h.s.seats[1].points
		await _tap_at(_mid(h.btn.choose_points))
		await process_frame
		check("a real tap on Lose 50 makes the choice: Player 2 loses 50 (%d to %d)" % [pts, h.s.seats[1].points], h.act.is_empty() and h.s.seats[1].points == pts - 50 and not h.card_up)

	# Bite's tiles
	await screen([6, 6, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	for i in 4:
		Rules.add_points(h.s, i, 200)
	tap("ready")
	tap("roll")
	tap("bite")
	await process_frame
	check("Bite armed: no big target card; its tiles are on the band", h.felt_card == null and h.btn.has("pick1") and _on_card(h.btn.pick1))
	if _band_ok("Bite"):
		var p1: int = h.s.seats[1].points
		await _tap_at(_mid(h.btn.pick1))
		await process_frame
		check("a real tap on a tile takes from that player (%d to %d)" % [p1, h.s.seats[1].points], h.act.is_empty() and h.s.seats[1].points < p1)

	# Feast's confirm
	await screen([6, 6, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("feast")
	await process_frame
	if _band_ok("Feast"):
		check("Feast's confirm is the gold frame on the card (%s)" % h.btn.confirm.text, _on_card(h.btn.confirm) and str(h.btn.confirm.get_meta("piece", "")) == "frame_gold" and not h.buttons.is_ancestor_of(h.btn.confirm))
		var pts2: int = h.s.seats[0].points
		await _tap_at(_mid(h.btn.confirm))
		await process_frame
		check("a real tap on it feasts (%d to %d)" % [pts2, h.s.seats[0].points], h.act.is_empty() and h.s.seats[0].points > pts2)

	# Superiority's confirm, then Cancel
	await screen([6, 6, 5], 1, false, ["pride", "wrath", "gluttony", "envy"])
	Rules.add_points(h.s, 0, 300)
	tap("ready")
	tap("roll")
	tap("superiority")
	await process_frame
	if _band_ok("Superiority"):
		await _tap_at(_mid(h.btn.back))
		await process_frame
		check("Cancel on Superiority's card backs out, nothing used", h.act.is_empty() and h.s.seats[0].used.is_empty() and not h.card_up)

	# Glance's roll, before the roll
	await screen([6, 6, 5], 1, false, ["envy", "pride", "wrath", "gluttony"])
	h.s.seats[1].last_roll = [6, 4]
	h._refresh()
	tap("ready")
	if can_tap("glance"):
		tap("glance")
		await process_frame
		if _band_ok("Glance"):
			check("Roll with Glance is the gold frame on the card", _on_card(h.btn.roll) and str(h.btn.roll.get_meta("piece", "")) == "frame_gold")
			await _tap_at(_mid(h.btn.roll))
			await process_frame
			check("a real tap on it rolls with Glance", h.act.is_empty() and not h.s.seats[0].last_roll.is_empty())
	else:
		check("Glance can be armed in this set-up", false)


## The awakening's card (Stage 12f, Ben's card "18 pt, band cards, 'Continue' (Rec.)"): a tap while it plays brings the
## card at once; once the card is up only its Continue ends it: a real tap on the felt or on the roll's place does
## nothing, and the Menu still opens.
func test_stage12f_awaken() -> void:
	await _round2(["wrath", "pride", "gluttony", "envy"])
	await _game_step(0.4)
	await _tap_felt()
	await _game_step(h.NOTICE_IN + 0.05)
	var go: Button = h.btn.get("awaken_ok", null)
	check("the awakening: a tap while it plays brings its card (%s), Continue on the card (%s)" % [h.awaken_state, go.text if go != null else "-"],
		h.awaken_state == "card" and go != null and go.text == "Continue" and h.awaken_card != null and h.awaken_card.is_ancestor_of(go))
	var words: String = str(h.awaken_card.get_meta("words", ""))
	check("the awakening card's words end with its one-ability line and Continue (%s)" % words.replace("\n", " / "), words.ends_with("\nOne ability a turn.\nContinue"))
	check("Continue is inside the table (%s)" % str(go.get_global_rect()), h.table_node.get_global_rect().grow(1.0).encloses(go.get_global_rect()))
	await _tap_at(h.table_node.get_global_rect().get_center())
	await _tap_at(Vector2(h.table_node.get_global_rect().get_center().x, h.table_node.get_global_rect().position.y + 4.0 * h.pt_k))
	await _tap_at(_mid(h.btn.roll))
	check("taps on the felt and on the roll's place do nothing while the card is up (%s, phase %s)" % [h.awaken_state, str(h.s.phase)], h.awaken_state == "card" and h.s.phase == Rules.FATE)
	await _tap_at(_mid(h.help_btn))
	check("the Menu still opens over the awakening's card", h.game_menu.visible)
	tap("menu_close")
	await process_frame
	check("the card is still up after the Menu (%s)" % h.awaken_state, h.awaken_state == "card" and h.btn.has("awaken_ok"))
	await _tap_at(_mid(h.btn.awaken_ok))
	check("a real tap on Continue ends it (%s)" % h.awaken_state, h.awaken_state == "leaving" or h.awaken_state == "done")
	await _game_wait(h.NOTICE_OUT + h.NOTICE_IN + 0.1)
	check("once it has gone the turn goes on (%s, roll %s)" % [h.awaken_state, str(can_tap("roll"))], h.awaken_state == "done" and can_tap("roll") and not h.btn.has("awaken_ok"))
	_game_release()

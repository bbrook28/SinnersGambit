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
		test_stage12h_cards,
		test_stage12h_reduce,
		test_stage12h_save,
		test_stage12i_return,
		test_stage12i_settings,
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
		toks.all(func(b): return b.disabled and (b.modulate.a <= 0.46 if b.get_meta("token", "") != "armed" else b.modulate.a == 1.0)) and not can_tap("hubris"))   # 0.38.0c (audit row 11): the armed token keeps full strength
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
	check("a real tap on a rival’s window does nothing while the card is up (act %s)" % str(h.act.args), not h.act.is_empty() and not h.act.args.has("target"))
	await _tap_at(_mid(h.btn.pick1))
	check("a real tap on the card’s PICK fires it: Player 2 is the target", h.act.get("args", {}).get("target", -1) == 1 or (h.act.is_empty() and h.log.entries.size() > 0))


## Hubris's big card: HUBRIS, BEAT n, its sentence, the ten marks, the two outcomes and its own buttons, inside the felt
## between the band's top (since Stage 12g, 4 under the score bar) and the hint's foot; Roll with Hubris on the card rolls with it.
func test_stage12f_hubris() -> void:
	await _hubris_up()
	var c: Control = h.felt_card
	var tbl: Rect2 = h.lay.table
	var top: float = tbl.position.y * h.pt_k   # #109 (Ben's card "Cover it (Recommended)"): from the table's top, over the score bar
	var foot: float = h.lay.hint.end.y * h.pt_k
	var r: Rect2 = c.get_global_rect()
	check("the card is from the table’s top to the hint’s foot (%.1f to %.1f; card %.1f to %.1f), over the score bar" % [top, foot, r.position.y, r.end.y], absf(r.position.y - top) < 1.0 and r.end.y <= foot + 1.0
		and r.encloses(h.score_bar.get_global_rect()))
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
	check("as drawn, its lines are inside the padding (first %.1f, last’s foot %.1f; inside %.1f to %.1f)" % [first.position.y, last.end.y, inner.position.y, inner.end.y], first.position.y >= inner.position.y - 0.5 and last.end.y <= inner.end.y + 0.5)
	await _tap_at(_mid(h.btn.roll))
	await process_frame
	check("Roll with Hubris on the card rolls with Hubris: 60 beats 50, +140 (%s)" % ledger_text(), h.act.is_empty() and ledger_text().begins_with("Roll +140 Hubris won, so the roll scores 80 more. ") and h.log.lines()[0].contains("called Hubris"))


## A band card's checks: on the cards layer, inside the felt from the band's top, its tiles 44 tall, clear of the dice
## by BAND_DICE_GAP, Cancel on it; or none (cancel false): the choice of the player hit (#113, Ben's card "Remove it
## (Recommended)": Cancel would be the attacker's).
func _band_ok(name: String, cancel := true) -> bool:
	var cards: Array = h.card_layer.get_children().filter(func(c): return c.has_meta("band_card"))
	if cards.size() != 1:
		check("%s: one band card up (%d)" % [name, cards.size()], false)
		return false
	var c: Control = cards[0]
	var r: Rect2 = c.get_global_rect()
	var felt: Rect2 = Rect2((h.lay.table.position + Vector2(h.RIM_PT, h.RIM_PT)) * h.pt_k, (h.lay.table.size - 2.0 * Vector2(h.RIM_PT, h.RIM_PT)) * h.pt_k)
	var dice_top: float = (h.lay.table.position.y + h.lay.t_dice.position.y) * h.pt_k
	var cancel_ok: bool = (h.btn.has("back") and _on_card(h.btn.back) and c.is_ancestor_of(h.btn.back)) if cancel else not h.btn.has("back")
	var ok: bool = felt.encloses(r) and r.end.y <= dice_top - h.BAND_DICE_GAP * h.pt_k + 1.0 and cancel_ok
	var tiles_ok := true
	for b in h._buttons_in(c):
		tiles_ok = tiles_ok and absf(b.size.y - 44.0 * h.pt_k) < 1.0 and r.encloses(b.get_global_rect())
	check("%s: the band card is in the felt, clear of the dice, its buttons 44 tall inside it, %s (card %s, dice top %.0f)" % [name, "Cancel on it" if cancel else "no Cancel", str(r), dice_top], ok and tiles_ok and h.card_up)
	return ok and tiles_ok


## The band cards: Strike's choice (a label line over Lose 50 and Lend a die, no Cancel), Bite's tiles (the whole tile the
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
	if _band_ok("Strike’s choice", false):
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
		check("Feast’s confirm is the gold frame on the card (%s)" % h.btn.confirm.text, _on_card(h.btn.confirm) and str(h.btn.confirm.get_meta("piece", "")) == "frame_gold" and not h.buttons.is_ancestor_of(h.btn.confirm))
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
		check("Cancel on Superiority’s card backs out, nothing used", h.act.is_empty() and h.s.seats[0].used.is_empty() and not h.card_up)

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
	check("the awakening card’s words end with its one-ability line and Continue (%s)" % words.replace("\n", " / "), words.ends_with("\nOne ability a turn.\nContinue"))
	check("Continue is inside the table (%s)" % str(go.get_global_rect()), h.table_node.get_global_rect().grow(1.0).encloses(go.get_global_rect()))
	await _tap_at(h.table_node.get_global_rect().get_center())
	await _tap_at(Vector2(h.table_node.get_global_rect().get_center().x, h.table_node.get_global_rect().position.y + 4.0 * h.pt_k))
	await _tap_at(_mid(h.btn.roll))
	check("taps on the felt and on the roll’s place do nothing while the card is up (%s, phase %s)" % [h.awaken_state, str(h.s.phase)], h.awaken_state == "card" and h.s.phase == Rules.FATE)
	await _tap_at(_mid(h.help_btn))
	check("the Menu still opens over the awakening’s card", h.game_menu.visible)
	tap("menu_close")
	await process_frame
	check("the card is still up after the Menu (%s)" % h.awaken_state, h.awaken_state == "card" and h.btn.has("awaken_ok"))
	await _tap_at(_mid(h.btn.awaken_ok))
	check("a real tap on Continue ends it (%s)" % h.awaken_state, h.awaken_state == "leaving" or h.awaken_state == "done")
	await _game_wait(h.NOTICE_OUT + h.NOTICE_IN + 0.1)
	check("once it has gone the turn goes on (%s, roll %s)" % [h.awaken_state, str(can_tap("roll"))], h.awaken_state == "done" and can_tap("roll") and not h.btn.has("awaken_ok"))
	_game_release()


## The first node under n with this meta.
func _with_meta(n: Node, m: String) -> Node:
	for c in n.find_children("*", "", true, false):
		if c.has_meta(m):
			return c
	return null


## Spark out of turn armed: Lust's turn (seat 1), Wrath (seat 2) arms Spark from his strip (the audit's c41).
func _spark_out_armed() -> void:
	await screen([6, 4, 2], 1, false, ["gluttony", "lust", "wrath", "pride"])
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in 4:
		Rules.add_points(h.s, i, [630, 830, 610, 640][i])
		h.s.seats[i].last_roll = rolls[i].slice(0, [5, 3, 3, 5][i])
		h.s.seats[i].dice = [5, 3, 3, 5][i]
	h.s.round_number = 4
	h.s.turn = 1
	h.s.turn_count = 13
	h._refresh()
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("spark_out")
	await process_frame


## Stage 12h, the card fixes left from 12f-1: the target card's name on one line with its cost as a badge, the kit's
## pewter panel on every target card, Wrath's strip Cancel hidden while the target card holds Cancel, Roll with
## Hubris's right fleur clear of the corner ornament.
func test_stage12h_cards() -> void:
	for dev_n in [["iphone", 2], ["iphone", 3], ["iphone", 4], ["iphone_max", 4]]:
		var n: int = dev_n[1]
		TableScreen.fake_device = dev_n[0]
		var sins: Array = ["wrath", "pride", "gluttony", "envy"]
		await screen([4, 5, 1], 1, false, sins, tall_of(dev_n[0]))
		if n != 4:
			h.seats = n
			h.sins = sins.slice(0, n)
			h.new_match(sins.slice(0, n), false)
			h.view = "handover"
		for i in n:
			give(i, 400)
		h._refresh()
		tap("ready")
		tap("roll")
		tap("strike")
		await process_frame
		var fc: Control = h.felt_card
		var t: Label = _with_meta(fc, "target_title") if fc != null else null
		var b: Label = _with_meta(fc, "target_badge") if fc != null else null
		check("12h target card on %s at %d players: the name on one line (%s, %d lines), the cost a badge (%s), the pewter panel (%s)" % [dev_n[0], n, t.text if t else "-", t.get_line_count() if t else -1, b.text if b else "-", str(fc.get_meta("piece", "")) if fc else "-"],
			fc != null and t != null and t.text == "VENGEFUL STRIKE" and t.get_line_count() == 1 and b != null and b.text == "50 POINTS" and str(fc.get_meta("piece", "")) == "panel_pewter"
			and fc.get_global_rect().encloses(t.get_global_rect()) and fc.get_global_rect().encloses(b.get_global_rect()) and not t.get_global_rect().intersects(h.btn.back.get_global_rect()))
		# the title's gold-leaf shadow has the title's own rect, a pixel or two lower (12h step 2's ghost: a shadow left at
		# its wrapped height drew a second "VENGEFUL STRIKE" about 135 pt under the title)
		var gs: Array = t.get_children().filter(func(c): return c is Label and c.has_meta("gilt_shadow")) if t else []
		check("12h target card on %s at %d players: the title’s shadow is the title’s size (%s of %s)" % [dev_n[0], n, str(gs[0].size) if gs.size() == 1 else "-", str(t.size) if t else "-"],
			gs.size() == 1 and gs[0].size == t.size and gs[0].position.y >= 1.0 and gs[0].position.y <= 3.0)
	TableScreen.fake_device = ""
	# Charm's name and badge side by side
	await screen([4, 5, 1], 1, false, ["lust", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	tap("ready")
	tap("roll")
	tap("charm")
	await process_frame
	var tc: Label = _with_meta(h.felt_card, "target_title") if h.felt_card else null
	var bc: Label = _with_meta(h.felt_card, "target_badge") if h.felt_card else null
	check("12h Charm’s card: CHARM and 30 POINTS side by side on one line (%s, %s)" % [tc.text if tc else "-", bc.text if bc else "-"],
		tc != null and bc != null and tc.text == "CHARM" and bc.text == "30 POINTS" and bc.get_global_rect().position.x > tc.get_global_rect().end.x and absf(bc.get_global_rect().get_center().y - tc.get_global_rect().get_center().y) < 2.0 * h.pt_k)

	# Spark out of turn armed: one Cancel, the card's; the strip's is back once the card closes
	await _spark_out_armed()
	var strip_b: Button = null
	for c in h.find_children("*", "Button", true, false):
		if c.get_meta("key", "") == "spark_out":
			strip_b = c
	var cancels: Array = h.find_children("*", "Button", true, false).filter(func(c): return c.is_visible_in_tree() and str(c.get_meta("words", "")) == "Cancel")
	check("12h Spark out of turn armed: the target card is up and holds the one Cancel shown (%d shown; the strip’s hidden: %s)" % [cancels.size(), str(strip_b != null and not strip_b.visible)],
		h.felt_card != null and cancels.size() == 1 and h.felt_card.is_ancestor_of(cancels[0]) and strip_b != null and not strip_b.is_visible_in_tree())
	await _tap_at(_mid(h.btn.back))
	await process_frame
	var spark_now: Button = h.btn.get("spark_out", null)
	check("12h after the card’s Cancel: no card, the strip’s Spark button is shown again (%s)" % (spark_now.get_meta("words", "") if spark_now else "-"),
		h.felt_card == null and h.act.is_empty() and spark_now != null and spark_now.is_visible_in_tree() and not spark_now.disabled)

	# Roll with Hubris: its right fleur at least HUBRIS_FLEUR_CLEAR from the corner ornament's metal, 44 tall
	for dev in ["iphone", "iphone_max"]:
		TableScreen.fake_device = dev
		await _hubris_up()
		var card: Rect2 = h.felt_card.get_global_rect()
		var rb: Rect2 = h.btn.roll.get_global_rect()
		var reach: float = h.Kit.panel_reach(h.felt_card.size, h.pt_k)
		var clear: float = (card.end.x - reach - rb.end.x) / h.pt_k
		check("12h Hubris on %s: Roll with Hubris ends %.1f pt from the corner ornament’s metal (at least %.0f), 44 tall (%.1f), Cancel 44 (%.1f)" % [dev, clear, h.HUBRIS_FLEUR_CLEAR, rb.size.y / h.pt_k, h.btn.back.size.y / h.pt_k],
			clear >= h.HUBRIS_FLEUR_CLEAR - 0.01 and absf(rb.size.y - 44.0 * h.pt_k) < 1.0 and absf(h.btn.back.size.y - 44.0 * h.pt_k) < 1.0)
	TableScreen.fake_device = ""


## Stage 12h: Reduce Motion (the Menu's switch) with a band card up and with the awakening's Continue up: nothing moves,
## the card's buttons work, the Menu stays live.
func test_stage12h_reduce() -> void:
	# Strike's choice (a band card), motion on in the screen but Reduce Motion set
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.set_reduce_setting(true)
	h.animate = true
	for i in 4:
		Rules.add_points(h.s, i, 200)
	h.s.seats[1].last_roll = [5, 4]
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(3.0)
	tap("strike")
	tap("pick1")
	await process_frame
	var cards: Array = h.card_layer.get_children().filter(func(c): return c.has_meta("band_card"))
	var at0: Vector2 = cards[0].get_global_rect().position if not cards.is_empty() else Vector2.ZERO
	var sc0: Vector2 = cards[0].scale if not cards.is_empty() else Vector2.ZERO
	await _game_step(0.5)
	var moved: bool = cards.is_empty() or cards[0].get_global_rect().position != at0 or cards[0].scale != sc0
	check("12h Reduce Motion, Strike’s choice up: the card does not move or grow while it comes in (%s, at %s)" % [str(h.reduce_motion), str(at0)], h.reduce_motion and not cards.is_empty() and not moved)
	await _tap_at(_mid(h.help_btn))
	check("12h Reduce Motion, band card up: the Menu opens", h.game_menu.visible)
	tap("menu_close")
	await process_frame
	var pts: int = h.s.seats[1].points
	if h.btn.has("choose_points"):
		await _tap_at(_mid(h.btn.choose_points))
		await process_frame
	check("12h Reduce Motion: a real tap on Lose 50 makes the choice (%d to %d)" % [pts, h.s.seats[1].points], h.act.is_empty() and h.s.seats[1].points == pts - 50 and not h.card_up)
	h.set_reduce_setting(false)
	_game_release()

	# the awakening under Reduce Motion: its card at once, still; Continue ends it; the Menu opens over it
	TableScreen.rules_over = {}
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.set_reduce_setting(true)
	for i in 4:
		Rules.add_points(h.s, i, [600, 640, 610, 630][i])
	h.s.round_number = 2
	h.s.turn_count = 4
	h.animate = true
	h._refresh()
	tap("ready")
	TableScreen.rules_over = {"abilities_round": 1}
	await _game_step(0.4)
	await _tap_felt()
	await _game_step(h.NOTICE_IN + 0.05)
	var ac: Control = h.awaken_card
	var a0: Vector2 = ac.get_global_rect().position if ac != null else Vector2.ZERO
	await _game_step(0.5)
	check("12h Reduce Motion, the awakening: its card up (%s) and still (%s)" % [h.awaken_state, str(a0)], h.awaken_state == "card" and ac != null and is_instance_valid(ac) and ac.get_global_rect().position == a0 and ac.scale == Vector2.ONE)
	await _tap_at(_mid(h.help_btn))
	check("12h Reduce Motion, the awakening: the Menu opens", h.game_menu.visible)
	tap("menu_close")
	await process_frame
	await _tap_at(_mid(h.btn.awaken_ok))
	await _game_wait(h.NOTICE_OUT + h.NOTICE_IN + 0.1)
	check("12h Reduce Motion, the awakening: a real tap on Continue ends it and the turn goes on (%s)" % h.awaken_state, h.awaken_state == "done" and can_tap("roll"))
	h.set_reduce_setting(false)
	_game_release()


## A relaunch from a save written now (as when the app goes to the background), then Continue and the pass page's Ready.
func _resume_from_save() -> void:
	MatchSave.write(h)
	var dice = h.rng
	h.get_parent().remove_child(h)
	h.free()
	h = TableScreen.new()
	h.menu_first = true
	h.rng = dice
	h.size = Vector2(1080, TALL)
	root.add_child(h)
	await process_frame
	await process_frame
	check("12h resume: continue_match reads the save", h.continue_match())
	await process_frame
	tap("ready")
	await process_frame


## Stage 12h: save and resume with a band card up and with the awakening's Continue up. What the code does: the save
## keeps the ability under way (act), so after a resume the same card is up again with its buttons; the awakening is
## not saved as seen (awaken_seen is not in the file), so its card comes up again on that turn.
func test_stage12h_save() -> void:
	var path_was: String = MatchSave.path
	MatchSave.path = "user://table_stage12f_match.json"
	MatchSave.clear()
	# Strike's choice up, Player 2 choosing
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		Rules.add_points(h.s, i, 200)
	h.s.seats[1].last_roll = [5, 4]
	tap("ready")
	tap("roll")
	tap("strike")
	tap("pick1")
	await process_frame
	var act_was: Dictionary = h.act.duplicate(true)
	await _resume_from_save()
	var lab: Array = h.card_layer.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("band_label"))
	check("12h resume with Strike’s choice up: the same choice card is up (%s), its buttons live (%s), no Cancel" % [lab[0].text if not lab.is_empty() else "none", str(h.btn.has("choose_points"))],
		h.act == act_was and h.card_up and not lab.is_empty() and lab[0].text == "Player 2 is choosing" and h.btn.has("choose_points") and _on_card(h.btn.choose_points) and not h.btn.has("back"))
	var pts: int = h.s.seats[1].points
	await _tap_at(_mid(h.btn.choose_points))
	await process_frame
	check("12h after the resume the choice works: Player 2 loses 50 (%d to %d)" % [pts, h.s.seats[1].points], h.act.is_empty() and h.s.seats[1].points == pts - 50)
	MatchSave.clear()

	# the awakening's card up (round 2, the Sin's first turn with abilities)
	TableScreen.rules_over = {}
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		Rules.add_points(h.s, i, [600, 640, 610, 630][i])
	h.s.round_number = 2
	h.s.turn_count = 4
	h._refresh()
	tap("ready")
	await process_frame
	check("12h the awakening’s card is up before the save (%s)" % h.awaken_state, h.awaken_state == "card" and h.btn.has("awaken_ok"))
	await _resume_from_save()
	check("12h resume with the awakening’s card up: its card is up again, Continue on it (%s)" % h.awaken_state, h.awaken_state == "card" and h.btn.has("awaken_ok") and h.awaken_card != null and h.awaken_card.is_ancestor_of(h.btn.awaken_ok))
	tap("awaken_ok")
	await process_frame
	check("12h after it, Continue ends it and the turn goes on (%s)" % h.awaken_state, (h.awaken_state == "done" or h.awaken_state == "leaving") and can_tap("roll"))
	TableScreen.rules_over = {"abilities_round": 1}
	MatchSave.clear()
	MatchSave.path = path_was


## Everything a resumed match must show the same: whose turn, every seat's points, dice and last roll, the pot, the round,
## the phase and the ability under way.
func _match_sig() -> String:
	return JSON.stringify([h.s.turn, h.s.round_number, h.s.phase, h.s.supply, h.s.seats.map(func(q): return [q.points, q.dice, q.last_roll, q.purgatory]), h.act])


## Real taps on the main menu: Play, then the choice card's button (yes: Continue match; no: New match).
func _play_then(yes: bool) -> void:
	await _tap_at(_mid(h.btn.play))
	await held_frames(1)   # session #39: held, as _tap_at
	if h.confirm_card.visible:
		await _tap_at(_mid(h.btn.confirm_yes if yes else h.btn.confirm_no))
		await held_frames(1)


## Stage 12i: Return to main menu saves the match (no confirm) and the main menu's Play offers Continue match, as after a
## relaunch; New match asks before the save goes. Real taps. Also the edge cases: Return with the Master's fall just
## played, with the awakening's Continue up, and from a pass page.
func test_stage12i_return() -> void:
	var path_was: String = MatchSave.path
	MatchSave.path = "user://table_stage12i_match.json"
	MatchSave.clear()
	var c := ConfigFile.new()
	c.load(TableScreen.settings_path)
	c.set_value("practice", "offered", true)   # Play goes as on a phone that has answered "New here?"
	c.save(TableScreen.settings_path)
	TableScreen.fake_device = "iphone"   # 786 x 1704: the whole screen inside the test window, so a pushed touch reaches Play (as test_press)
	# mid-turn, Strike's choice up: Menu, Return to main menu, Play, Continue match
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.saves = true
	for i in 4:
		Rules.add_points(h.s, i, 200)
	h.s.seats[1].last_roll = [5, 4]
	tap("ready")
	tap("roll")
	tap("strike")
	tap("pick1")
	await process_frame
	var was := _match_sig()
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	check("12i the Menu opens over Strike’s choice (a real tap)", h.game_menu.visible and h.btn.has("menu_main"))
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	check("12i Return to main menu: no confirm, the main menu is up and the match is saved", h.main_menu.visible and not h.confirm_card.visible and not h.game_menu.visible and MatchSave.exists() and h.can_continue())
	await _tap_at(_mid(h.btn.play))
	await process_frame
	check("12i Play with the match saved: the choice card, Continue match (gold) and New match", h.confirm_card.visible and h.confirm_yes_btn.text == "Continue match" and h.confirm_yes_btn.get_meta("kind") == "main" and h.confirm_no_btn.text == "New match")
	await _tap_at(_mid(h.btn.confirm_yes))
	await process_frame
	check("12i Continue match: Player 1’s pass page (the turn it was)", not h.main_menu.visible and h.view == "handover" and pass_to(1))
	await _tap_at(_mid(h.btn.ready))
	await process_frame
	var lab: Array = h.card_layer.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("band_label"))
	check("12i ... then the same seat, points, dice, pot, round and Strike’s choice card, live (%s)" % _match_sig(),
		_match_sig() == was and h.card_up and not lab.is_empty() and lab[0].text == "Player 2 is choosing" and h.btn.has("choose_points") and _on_card(h.btn.choose_points))
	# a relaunch with that save gives the same
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	var dice = h.rng
	h.get_parent().remove_child(h)
	h.free()
	h = TableScreen.new()
	h.menu_first = true
	h.saves = true
	h.rng = dice
	h.size = Vector2(786, 1704)
	root.add_child(h)
	await process_frame
	await process_frame
	await _play_then(true)
	await _tap_at(_mid(h.btn.ready))
	await process_frame
	check("12i a relaunch with the save: Play, Continue match, the same turn and card (%s)" % _match_sig(), _match_sig() == was and h.card_up and h.btn.has("choose_points"))
	# New match with a save: Back keeps it; New match, confirmed, a fresh match
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	await _play_then(false)
	check("12i New match asks first: Start a new match? This ends your saved match.", h.confirm_card.visible and h.confirm_title.text == "Start a new match?" and h.confirm_text.text.replace("\n", " ").replace("\u00a0", " ") == "This ends your saved match." and h.confirm_yes_btn.text == "New match" and h.confirm_no_btn.text == "Back")
	await _tap_at(_mid(h.btn.confirm_no))
	await process_frame
	check("12i Back: the save stays, the choice card is back", MatchSave.exists() and h.confirm_card.visible and h.confirm_yes_btn.text == "Continue match")
	await _tap_at(_mid(h.btn.confirm_no))
	await process_frame
	await _tap_at(_mid(h.btn.confirm_yes))
	await process_frame
	check("12i New match, confirmed: the save is gone, a fresh match’s setup is up", not MatchSave.exists() and not h.confirm_card.visible and not h.main_menu.visible and h.fresh and h.howto.visible)

	# edge: Return just after the fall into Purgatory (the Master's moment is not played again on Continue)
	await screen([1, 2, 3], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.saves = true
	tap("ready")
	tap("roll")
	check("12i edge: Player 1 has fallen", h.s.seats[0].purgatory)
	was = _match_sig()
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	await _play_then(true)
	await _tap_at(_mid(h.btn.ready))
	await process_frame
	check("12i edge, Return after the fall: Continue gives PURGATORY, only End turn, the fall not played again (%s)" % _match_sig(),
		_match_sig() == was and h.banner != null and h.banner.text == "PURGATORY" and can_tap("pass") and not can_tap("roll") and h.seen_purg == h.s.turn_count)
	# the same with motion on: Return while the Master is up in the fall (0.6 s into it), then Continue
	MatchSave.clear()
	await screen([1, 2, 3], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.saves = true
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(0.6)
	tap("roll")
	await _game_wait(2.0)
	var up_then: bool = h.master_rise != null and is_instance_valid(h.master_rise)
	var fall_sig := _match_sig()
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	var menu_then: bool = h.game_menu.visible
	if not menu_then:
		await _tap_at(_mid(h.btn.menu))   # the first tap may only send the Master back (master_skip); the next opens the Menu
		await process_frame
	await _tap_at(_mid(h.btn.menu_main))
	await _game_wait(1.0)
	h.animate = false   # the main menu's throw runs on the room's own clock, which these steps do not drive
	h._refresh()
	await _play_then(true)
	h.animate = true
	h._refresh()
	await _tap_at(_mid(h.btn.ready))
	await _game_wait(3.0)
	check("12i edge, motion on, Return while the Master is up in the fall (up: %s, Menu at the first tap: %s): Continue gives PURGATORY, End turn, the fall not played again (Master %s) (%s)" % [str(up_then), str(menu_then), str(h.master_rise != null and is_instance_valid(h.master_rise)), _match_sig()],
		up_then and _match_sig() == fall_sig and h.banner != null and h.banner.text == "PURGATORY" and can_tap("pass") and h.seen_purg == h.s.turn_count
		and not (h.master_rise != null and is_instance_valid(h.master_rise)))
	h.animate = false
	h._refresh()
	# edge: Return from a pass page
	tap("pass")
	await process_frame
	was = _match_sig()
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	var on_pass: bool = h.game_menu.visible
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	await _play_then(true)
	check("12i edge, Return from Player 2’s pass page (Menu there: %s): Continue gives the same pass page" % str(on_pass), on_pass and _match_sig() == was and pass_to(2))
	MatchSave.clear()

	# edge: Return with the awakening's Continue up (round 2): it comes up again on that turn
	TableScreen.rules_over = {}
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.saves = true
	for i in 4:
		Rules.add_points(h.s, i, [600, 640, 610, 630][i])
	h.s.round_number = 2
	h.s.turn_count = 4
	h._refresh()
	tap("ready")
	await process_frame
	var card_before: bool = h.awaken_state == "card"
	was = _match_sig()
	await _tap_at(_mid(h.btn.menu))
	await process_frame
	var menu_over: bool = h.game_menu.visible
	await _tap_at(_mid(h.btn.menu_main))
	await process_frame
	await _play_then(true)
	await _tap_at(_mid(h.btn.ready))
	await process_frame
	check("12i edge, Return with the awakening’s card up (Menu over it: %s): Continue brings its card back, the match the same" % str(menu_over),
		card_before and menu_over and _match_sig() == was and h.awaken_state == "card" and h.btn.has("awaken_ok"))
	tap("awaken_ok")
	await process_frame
	check("12i ... and its Continue lets the turn go on", can_tap("roll"))
	TableScreen.rules_over = {"abilities_round": 1}
	MatchSave.clear()
	MatchSave.path = path_was
	TableScreen.fake_device = ""


## Stage 12i: SETTINGS, the main menu's third link (in every build), opens the Settings sheet (mockup C). Real taps on the
## iPhone: the sheet's rows (Reduce motion, Show tips again, Test notes in a test build, the LATER rows with no control),
## Done in the gold frame; a tap outside does nothing; Reduce motion saved and shown both ways; Test notes opens over the
## sheet and its Close comes back to it; Show tips again clears [prompts] and closes the sheet. Its place on each phone
## (from 8 pt in, standing on the safe bottom, reaching the screen's foot, under the title and the Master's eyes; on the
## SE it is only laid out, with its controls 44 pt and inside the screen). With motion on it rises and goes back down.
func test_stage12i_settings() -> void:
	TableScreen.fake_device = "iphone"
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.main_menu.visible = true
	h._refresh()
	await process_frame
	check("12i the main menu’s links: How to play, Last match, Settings; no Test notes link (a test build)",
		can_tap("main_rules") and h.btn.has("last_log") and can_tap("settings") and not h.btn.has("notes") and h.btn.settings.get_meta("words") == "SETTINGS")
	await _tap_at(_mid(h.btn.settings))
	await process_frame
	check("12i a tap on SETTINGS opens the sheet over the main menu", h.settings_card.visible and h.main_menu.visible and can_tap("set_motion") and can_tap("set_tips") and can_tap("set_notes") and can_tap("settings_done"))
	var k: float = h.pt_k
	var sizes := {"set_motion": Vector2(88, 44), "set_tips": Vector2(88, 44), "set_notes": Vector2(88, 44)}
	var bad := []
	for key in sizes:
		if (h.btn[key].get_global_rect().size / k - sizes[key]).length() > 0.6:
			bad.append("%s %s" % [key, str(h.btn[key].get_global_rect().size / k)])
	var later: Array = h.settings_card.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("later")).map(func(l): return l.text)
	check("12i the rows: the switch 88 x 44 saying Off (0.38.0d D20: as wide as Show and Open), Show and Open 88 x 44, Done in the gold frame, no Later rows (0.38.0c, audit row 9); 4 controls to tap (%s; later %s; tappable %s)" % ["; ".join(bad), str(later), str(h.btn.keys().filter(func(b): return can_tap(b)))],
		bad.is_empty() and h.btn.set_motion.text == "Off" and h.btn.set_tips.text == "Show" and h.btn.set_notes.text == "Open" and h.btn.settings_done.get_meta("kind") == "main"
		and later.is_empty() and h.btn.keys().filter(func(b): return can_tap(b)).size() == 4)
	# a tap on the dim above the sheet does nothing
	var dim_at := Vector2(h.size.x * 0.5, h.global_position.y + 40.0 * k)
	await _tap_at(dim_at)
	await process_frame
	check("12i a tap outside the sheet leaves it up and the main menu under it", h.settings_card.visible and h.main_menu.visible and not h.confirm_card.visible)
	# Reduce motion both ways, saved
	await _tap_at(_mid(h.btn.set_motion))
	await process_frame
	var c := ConfigFile.new()
	var saved_on: bool = c.load(TableScreen.settings_path) == OK and bool(c.get_value("motion", "reduce", false))
	check("12i Reduce motion On: saved (%s), held (%s), the pill says On, lit" % [str(saved_on), str(h.reduce_motion)], saved_on and h.reduce_motion and h.btn.set_motion.text == "On" and h.btn.set_motion.get_meta("kind") == "chosen" and h.settings_card.visible)
	await _tap_at(_mid(h.btn.set_motion))
	await process_frame
	c = ConfigFile.new()
	c.load(TableScreen.settings_path)
	check("12i ... and Off again: saved, the pill says Off", not bool(c.get_value("motion", "reduce", true)) and not h.reduce_motion and h.btn.set_motion.text == "Off")
	# Test notes over the sheet; its Close comes back to the sheet
	await _tap_at(_mid(h.btn.set_notes))
	await process_frame
	check("12i Test notes opens over the sheet", h.notes_card.visible and h.settings_card.visible and h.notes_card.get_index() > h.settings_card.get_index())
	await _tap_at(_mid(h.btn.notes_close))
	await process_frame
	check("12i its Close comes back to the sheet", not h.notes_card.visible and h.settings_card.visible and can_tap("set_notes"))
	# Show tips again: [prompts] cleared and the sheet closed
	c = ConfigFile.new()
	c.load(TableScreen.settings_path)
	c.set_value("prompts", "roll", true)
	c.save(TableScreen.settings_path)
	h.tips_seen = {"roll": true}
	await _tap_at(_mid(h.btn.set_tips))
	await process_frame
	c = ConfigFile.new()
	c.load(TableScreen.settings_path)
	check("12i Show tips again: [prompts] cleared, the sheet closed, the main menu up", not c.has_section("prompts") and h.tips_seen.is_empty() and not h.settings_card.visible and h.main_menu.visible and can_tap("play"))
	await _tap_at(_mid(h.btn.settings))
	await process_frame
	await _tap_at(_mid(h.btn.settings_done))
	await process_frame
	check("12i Done closes the sheet", not h.settings_card.visible and can_tap("play"))
	check("0.38.0c: the version line is back once the sheet is gone", h.menu_version.visible)
	# its place on each phone, in a test build (with Test notes, 334 pt) and a release build (268 pt; 0.38.0c: 518 and 452 with the Later rows)
	for dev in ["iphone", "iphone_max", "iphone17", "iphone15_max"]:
		for notes in [true, false]:
			TableScreen.fake_device = dev
			TableScreen.test_notes = notes
			await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
			h.main_menu.visible = true
			h._refresh()
			tap("settings")
			await frames(2)
			var d: Dictionary = TableScreen.DEVICES[dev]
			var kk: float = h.pt_k
			var panel: Control = h.settings_sheet.get_child(0)
			var pr: Rect2 = panel.get_global_rect()
			var foot: float = h.global_position.y + h.size.y - h.SETTINGS_FOOT * kk   # 0.38.0c fault 15: 8 pt over the safe bottom
			var want_h: float = 334.0 if notes else 268.0
			var top_pt: float = (pr.position.y - (h.global_position.y - h.safe_t)) / kk   # from the screen's top, points
			var room = h.room
			var title_end: float = (preload("res://ui/room.gd").slot_of(room.table, "ui_title").rect.end.y * room.k + room.get_global_rect().position.y - (h.global_position.y - h.safe_t)) / kk
			var eyes: float = (room.table.anchors["eye socket L"].y * room.k + room.get_global_rect().position.y - (h.global_position.y - h.safe_t)) / kk
			var out: Array = []
			_walk(h.settings_card, Rect2(h.global_position, h.size), h.pt(44) - 1.0, out)
			var lw: float = (h.size.x + h.safe_l + h.safe_r) / kk   # the screen's width in layout points (the larger phones' cards are zoomed, _frames)
			var at_size: bool = absf(pr.position.x / kk - 8.0) < 0.6 and absf(pr.size.x / kk - (lw - 16.0)) < 0.6 and absf(pr.size.y / kk - want_h) < 0.6 and absf(pr.end.y - foot) < 1.0
			var under: bool = (top_pt > title_end and top_pt > eyes)
			var dk: float = d.w / lw   # device points a layout point
			print("12i SHEET %s %s: height %.1f layout pt (%.1f device pt), its top %.1f device pt from the screen’s top; the title ends at %.1f, the Master’s eyes at %.1f; screen %.0f device pt" % [dev, "test build" if notes else "release build", want_h, want_h * dk, top_pt * dk, title_end * dk, eyes * dk, d.h])
			check("12i %s, %s: the sheet from 8 pt in, %d pt tall, 8 pt over the safe bottom%s; every control 44 pt and inside the screen, nothing cut (%s)" % [dev, "test build" if notes else "release build", int(want_h), ", its top under the title and the Master’s eyes", ", ".join(out)],
				at_size and under and out.is_empty() and h.btn.has("set_notes") == notes)
			# 0.38.0c: the version line stands at the screen's foot, under the sheet's lower rim: hidden while it is up
			# (requirement 149; it showed half cut there once the sheet stood clear of the home bar)
			var vr: Rect2 = h.menu_version.get_global_rect()
			check("0.38.0c %s, %s: the version line (its top %.1f px, the sheet’s foot %.1f px) is hidden while the sheet is up" % [dev, "test build" if notes else "release build", vr.position.y, pr.end.y],
				not h.menu_version.is_visible_in_tree())
	TableScreen.test_notes = true
	# with motion on: it rises from the foot, then goes back down on Done
	TableScreen.fake_device = "iphone"
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], 1704, 786)
	h.animate = true
	h.main_menu.visible = true
	h._refresh()
	tap("settings")
	await process_frame
	var y0: float = h.settings_sheet.position.y
	var home: float = y0
	await _game_wait(h.SHEET_IN_S + 0.1)
	home = h.settings_sheet.position.y
	check("12i with motion on the sheet rises from the screen’s foot (from %.0f to %.0f px)" % [y0, home], y0 > home + 100.0)
	tap("settings_done")
	check("12i Done: it goes down first (still up while it goes)", h.settings_card.visible and h.settings_closing)
	await _game_wait(h.SHEET_OUT_S + 0.1)
	check("12i ... then it is gone", not h.settings_card.visible and not h.settings_closing)
	TableScreen.fake_device = ""

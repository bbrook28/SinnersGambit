## Table screen tests, Stage 11d3 part 2: the moments (build/main_screen/stage11c/mockups/src/mock.html, SC.awaken,
## SC.hit, SC.cross, SC.final_open, SC.free, SC.escape; Ben's cards in MAIN_SCREEN_STAGES.md, "11c decided" and "After
## 11d3 step 1"). Each test turns the screen's motion on (h.animate) and steps the game's own clock (_game_step).
## godot --headless --path . --script res://tests/table_moments_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("table_moments_test", [
		test_awaken,
		test_awaken_held_and_greed,
		test_awaken_holds,
		test_hit,
		test_hit_own,
		test_cross,
		test_cross_escape,
		test_final_open,
		test_free, test_free_head_with_strip,
		test_escape,
		test_fall_smoke_hint,
		test_cross_after_free,
	])


## The moment pieces on the page now, by class name in ui/moments.gd (Wash, Band, Flare, Sparks, RimGlow, PillGlow).
func _pieces(kind: String) -> Array:
	if h.moment_layer == null or not is_instance_valid(h.moment_layer):
		return []
	var cls = h.Moments.get(kind)
	return h.moment_layer.get_children().filter(func(c): return is_instance_of(c, cls))


func _meta_in(n: Node, key: String) -> Array:
	if n == null or not is_instance_valid(n):
		return []
	return n.find_children("*", "", true, false).filter(func(c): return c.has_meta(key))


## The board's pieces' places (global rects), to check a moment moves none of them.
func _board_rects() -> Array:
	var out: Array = [h.table_node.get_global_rect(), h.score_label.get_global_rect(), h.token_row.get_global_rect()]
	for p in h.panels:
		out.append(p.plate.get_global_rect())
		out.append(p.window.get_global_rect())
	return out


## A table at round 2 (abilities open there, as built), seat's first turn of it, motion on, after "I'm Player n".
## How far the board under the awakening shows (Stage 11d3c): the most of the big number, the line under it, POT and the
## dice slots, and the score bar (2026-12-22), by their modulate (the awakening's fade) and, for the number, its self_modulate (the Master's hides).
func _board_a() -> float:
	var a := 0.0
	for n in [h.score_bar, h.score_label, h.total_box, h.pot_chip, h.tray]:
		if n != null and is_instance_valid(n):
			var m: float = n.modulate.a * (n.self_modulate.a if n is Label else 1.0)
			a = maxf(a, m)
	return a


## The awakening's card's alpha now (0 when there is none).
func _card_a() -> float:
	if h.awaken_card == null or not is_instance_valid(h.awaken_card) or not h.awaken_card.is_inside_tree():
		return 0.0
	return h.awaken_card.modulate.a


## Steps the game's clock frame by frame for seconds; returns the frames (as "k: card board") where the card showed over
## any of the board (both above 0).
func _card_over_board(seconds: float) -> Array:
	var bad: Array = []
	var n: int = int(ceil(seconds * 60.0))
	for k in n:
		await _game_step(1 / 60.0)
		var c := _card_a()
		var b := _board_a()
		if c > 0.0 and b > 0.0:
			bad.append("%d: card %.2f board %.2f" % [k, c, b])
	return bad


## Steps the game's clock frame by frame for seconds; returns what drew over the big number on any frame (Stage 11d3c,
## the smear Ben saw at crossing 1000 and the escape): the Master's smoke with its puffs, or any effect on the effects layer
## (embers, smoke, flares) whose rect meets the number's.
func _over_number(seconds: float) -> Array:
	var bad: Array = []
	for k in int(ceil(seconds * 60.0)):
		await _game_step(1 / 60.0)
		if h.score_label == null or not is_instance_valid(h.score_label):
			continue
		var r: Rect2 = h.score_label.get_global_rect()
		for c in h.fx_layer.find_children("*", "Control", true, false):
			if not c.is_visible_in_tree():
				continue
			if c.has_meta("pop_float") or c.get_parent().has_meta("pop_float") or c.has_meta("pop_trail"):
				continue   # #86: the roll's own points, which land in the number (Ben's card "Fly into THIS TURN (Recommended)")
			if c.has_meta("master_smoke") and int(c.puffs) > 0:
				bad.append("%d: the Master’s smoke" % k)
			elif c.get_global_rect().intersects(r):
				bad.append("%d: %s %s" % [k, c.get_class(), str(c.get_meta("ember", ""))])
	return bad


func _round2(sins: Array, seat := 0, faces := [6, 6, 5], more := Callable()) -> void:
	TableScreen.rules_over = {}
	await screen(faces, 1, false, sins)
	for i in sins.size():
		Rules.add_points(h.s, i, [600, 640, 610, 630][i])
	h.s.round_number = 2
	h.s.turn = seat
	h.s.turn_count = 4 + seat
	if more.is_valid():
		more.call()
	h.animate = true
	h._refresh()
	tap("ready")
	lit()


func test_awaken() -> void:
	await _round2(["wrath", "pride", "gluttony", "envy"])
	var forge: Array = [h.btn.get("spark"), h.btn.get("strike")]
	var base: Array = [0.45, 0.45]   # both are off before the roll (Spark is never for your own turn; Strike after the roll)
	check("11d3 awakening: it starts on Wrath’s first turn of round 2 (%s), a catcher over the page takes taps, both tokens hidden until they forge (%s)" % [h.awaken_state, str(forge.map(func(b): return b.modulate.a if b != null else -1.0))],
		h.awaken_state == "play" and can_tap("awaken_ok") and forge.all(func(b): return b != null and b.modulate.a == 0.0))
	var name_l: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.text == "WRATH")
	var under: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.text == "awakens")
	var y0: float = name_l[0].position.y if not name_l.is_empty() else -1.0
	await _game_step(0.35)   # Stage 12c: the name lands at 0.45 s (AWAKEN_NAME_AT + AWAKEN_NAME_IN)
	var before := _board_rects()   # once the turn start's lift of the window (0.3 s) is done
	var flare_a: float = _pieces("Flare")[0].a if not _pieces("Flare").is_empty() else -1.0
	var wash_a: float = _pieces("Wash")[0].a if not _pieces("Wash").is_empty() else -1.0
	var name_a: float = name_l[0].modulate.a if not name_l.is_empty() else -1.0
	check("11d3 awakening at 0.35 s: the window flares (%.2f), the felt washed (%.2f), WRATH in gold leaf over awakens coming in (%.2f) and rising (%.1f px), the big number fading (%.2f)" % [flare_a, wash_a, name_a, y0 - (name_l[0].position.y if not name_l.is_empty() else 0.0), h.score_label.modulate.a],
		flare_a > 0.3 and wash_a > 0.2 and name_a > 0.4 and under.size() == 1 and name_l[0].has_meta("gilt") and name_l[0].position.y < y0 and h.score_label.modulate.a < 0.6)
	# round 2 (Ben's card "Big window first (Recommended)"): the Sin's window large in the middle of the table, its own
	# place empty meanwhile; back home before the tokens forge
	var bigs: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("awaken_window"))
	var tb: Rect2 = Rect2(h.lay.table.position * h.pt_k, h.lay.table.size * h.pt_k)
	var br: Rect2 = Rect2(bigs[0].position, bigs[0].size) if bigs.size() == 1 else Rect2()
	var home: Rect2 = Rect2(h.lay.cols[0].window.position * h.pt_k, h.lay.cols[0].window.size * h.pt_k)
	check("r2 awakening at 0.35 s: the Sin’s window is up large (%s, its own %s), on the table (%s), centered, its own place empty (%s)" % [str(br.size.round()), str(home.size.round()), str(tb.encloses(br)), str(not h.panels[0].window.visible)],
		br.size.y > home.size.y * 1.4 and tb.encloses(br) and absf(br.get_center().x - tb.get_center().x) < 1.0 and not h.panels[0].window.visible)
	await _game_step(h.AWAKEN_BIG_OUT_AT + h.AWAKEN_BIG_OUT - 0.35 - 1.0 / 60.0)
	check("r2 awakening: it settles back into its own place (%s of %s)" % [str(Rect2(bigs[0].position, bigs[0].size)), str(home)], bigs[0].position.distance_to(home.position) < 3.0 * h.pt_k and absf(bigs[0].size.x - home.size.x) < 3.0 * h.pt_k)
	await _game_step(h.AWAKEN_FORGE_AT + 0.1 + 1.0 / 60.0 - h.AWAKEN_BIG_OUT_AT - h.AWAKEN_BIG_OUT)   # 0.1 s into the first forge
	check("r2 awakening: the window is its own again (%s), the large one gone (%s)" % [str(h.panels[0].window.visible), str(not bigs[0].visible)], h.panels[0].window.visible and not bigs[0].visible)
	check("11d3 awakening, 0.1 s into the forge: Spark of Rage forging in (%.2f), Vengeful Strike not yet (%.2f), an ember flare under it (%d)" % [forge[0].modulate.a, forge[1].modulate.a, h.embers_now().size()],
		forge[0].modulate.a > 0.1 and forge[0].modulate.a < 0.45 and forge[1].modulate.a == 0.0 and h.embers_now().size() >= 1)
	# Stage 11e: the flare is the token's own pill, round its whole rect (it was the dice's round flare, a disc at its middle)
	var pills: Array = h.embers_now().filter(func(e): return e.pill)
	var rest: Vector2 = forge[0].size * forge[0].get_global_transform().get_scale() / forge[0].scale   # it is scaled up as it forges
	var tok: Rect2 = Rect2(forge[0].get_global_rect().get_center() - rest / 2.0, rest)
	var pe = pills[0] if not pills.is_empty() else null
	var pcore: Rect2 = Rect2(pe.get_meta("box").position + pe.core.position, pe.core.size) if pe != null else Rect2()
	var pdrawn: Rect2 = pe.drawn if pe != null else Rect2()
	check("11e awakening, 0.1 s into the forge: Spark’s flare is a pill on the token’s whole rect at its resting size (core %s, token %s), its light drawn across the token’s width (%.0f of %.0f)" % [str(pcore), str(tok), pdrawn.size.x, tok.size.x],
		pills.size() == 1 and pcore.position.distance_to(tok.position) < 1.0 and pcore.size.distance_to(tok.size) < 1.0 and pdrawn.size.x >= tok.size.x * 0.9)
	await _game_step(h.AWAKEN_CARD_AT - 0.2 - (h.AWAKEN_FORGE_AT + 0.1))
	var bad: Array = await _card_over_board(0.4)   # from 0.2 s before the card to 0.2 s after, every frame
	var card_words: String = str(h.awaken_card.get_meta("words", "")) if h.awaken_card != null and is_instance_valid(h.awaken_card) else ""
	# Ben's card "Today's price (Rec.)": at 600 to 640 everyone is within 150 of the leader, so Strike's token reads Free
	var want: String = "WRATH AWAKENS\nSPARK OF RAGE · FREE\n%s\nVENGEFUL STRIKE · FREE\n%s\nOne ability a turn.\nContinue" % [TableScreen.pick_short("spark", h.s.cfg), TableScreen.pick_short("strike", h.s.cfg)]
	check("11d3c awakening, 0.2 s before the card to 0.2 s after, frame by frame: no frame shows the card over the board (%s)" % ", ".join(bad), bad.is_empty() and _card_a() > 0.0)
	check("11d3 awakening 0.2 s after the card: card A is up (%s), both tokens in (%s), the name gone (%.2f), the board out (%.2f), Strike’s price now %d" % [card_words.replace("\n", " / "), str(forge.map(func(b): return b.modulate.a)), name_l[0].modulate.a, _board_a(), Rules.cost_now(h.s, 0, "strike")],
		h.awaken_state == "card" and card_words == want and Rules.cost_now(h.s, 0, "strike") == 0 and forge.all(func(b): return absf(b.modulate.a - 0.45) < 0.001 and b.scale == Vector2.ONE) and name_l[0].modulate.a == 0.0 and _board_a() == 0.0)
	var after := _board_rects()
	check("11d3 awakening: no board piece moved (%d rects the same)" % before.size(), before == after)
	var catch: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("awaken_catch"))   # Stage 12f: awaken_ok is the card's Continue now
	check("11d3 awakening: the roll waits under the card (the catcher over it)", catch.size() == 1 and catch[0].get_global_rect().encloses(h.btn.roll.get_global_rect()))
	tap("awaken_ok")
	check("11d3c awakening: a tap on the card starts it leaving (%s); the catcher still takes taps" % h.awaken_state, h.awaken_state == "leaving" and can_tap("awaken_ok"))
	tap("awaken_ok")
	check("11d3c awakening: a second tap while it leaves does nothing (%s)" % h.awaken_state, h.awaken_state == "leaving")
	var bad2: Array = await _card_over_board(h.NOTICE_OUT)
	var board_mid: float = _board_a()
	await _game_step(h.NOTICE_IN + 2 / 60.0)
	check("11d3c awakening, the card leaving frame by frame: no frame shows it over the board (%s); the board comes back after it (%.2f, then %.2f)" % [", ".join(bad2), board_mid, _board_a()],
		bad2.is_empty() and _board_a() == 1.0)
	check("11d3 awakening: once the card has gone the turn goes on (%s, catcher %s, card %s, old page %d)" % [h.awaken_state, str(h.btn.has("awaken_ok")), str(h.moment_layer.find_children("*", "", true, false).any(func(c): return c.has_meta("awaken_card"))), h.ghost_root.get_child_count()],
		h.awaken_state == "done" and not h.btn.has("awaken_ok") and not h.moment_layer.find_children("*", "", true, false).any(func(c): return c.has_meta("awaken_card")) and can_tap("roll") and _pieces("Wash").is_empty() and h.ghost_root.get_child_count() == 0)
	_game_release()
	h._refresh()
	check("11d3 awakening: once a turn: drawn again it does not come back", not h.btn.has("awaken_ok"))
	# a tap during the sequence brings the card at once
	await _round2(["wrath", "pride", "gluttony", "envy"])
	await _game_step(0.4)
	tap("awaken_ok")
	check("11d3 awakening: a tap during it brings the card at once (%s)" % h.awaken_state, h.awaken_state == "card" and h.awaken_card != null and is_instance_valid(h.awaken_card) and absf(h.btn.spark.modulate.a - 0.45) < 0.001)
	_game_release()
	TableScreen.rules_over = {"abilities_round": 1}


## Ben's cards "Awakening first (Rec.)" and "Deal forges, card both (Rec.)".
func test_awaken_held_and_greed() -> void:
	await _round2(["wrath", "pride", "gluttony", "envy"], 0, [4, 5, 6], func():
		h.s.seats[0].purgatory = true
		h.s.seats[0].last_roll = [1, 2, 3])
	await _game_step(0.3)
	check("11d3 held at round 2: the awakening first, no Master yet (%s)" % str(h.master_rise), h.awaken_state == "play" and (h.master_rise == null or not is_instance_valid(h.master_rise)))
	tap("awaken_ok")
	tap("awaken_ok")
	await _game_step(h.NOTICE_OUT + h.NOTICE_IN + h.ANIM_VIEW + h.MASTER_RISE_S + 0.2)
	check("11d3 held at round 2: once the card is tapped away the Master rises to watch (%s, rise %.2f)" % [str(h.master_rise.get_meta("kind", "")) if h.master_rise != null else "none", h.master_rise.rise if h.master_rise != null else -1.0],
		h.awaken_state == "done" and h.master_rise != null and h.master_rise.get_meta("kind", "") == "watch" and h.master_rise.rise >= 0.999)
	_game_release()
	await _round2(["wrath", "greed", "gluttony", "envy"], 1)
	var trib: Control = h.btn.get("tribute")
	var deal: Control = h.btn.get("deal")
	check("11d3 Greed: only Cut a Deal forges in (deal %.2f), Tribute stays lit (%.2f)" % [deal.modulate.a if deal != null else -1.0, trib.modulate.a if trib != null else -1.0],
		deal != null and trib != null and deal.modulate.a == 0.0 and trib.modulate.a == 1.0)
	await _game_step(h.AWAKEN_CARD_AT + 0.1)
	var words: String = str(h.awaken_card.get_meta("words", ""))
	check("11d3 Greed: the card lists both, Tribute already working (%s)" % words.replace("\n", " / "),
		words.begins_with("GREED AWAKENS\nTRIBUTE · ALREADY WORKING\n") and words.contains("\nCUT A DEAL · %d\n" % h.Sins.cost(h.s.cfg, "deal")))
	_game_release()
	TableScreen.rules_over = {"abilities_round": 1}


## Not before round 2, not in round 3, not still; Reduce Motion: fades only.
func test_awaken_holds() -> void:
	await _round2(["wrath", "pride", "gluttony", "envy"], 0, [6, 6, 5], func(): h.s.round_number = 3)
	check("11d3 awakening: none in round 3", h.awaken_state == "" and not h.btn.has("awaken_ok"))
	# Ben's card "Show the card (Rec.)": motion off (still, headless): the card alone, at once, over the board; a tap clears it
	TableScreen.rules_over = {}
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.round_number = 2
	give(1, 300)   # Wrath more than 150 behind: Strike has its price (Ben's card "Today's price (Rec.)")
	h._refresh()
	tap("ready")
	var still_words: String = str(h.awaken_card.get_meta("words", "")) if h.awaken_card != null and is_instance_valid(h.awaken_card) else ""
	check("11d3c awakening, motion off: the card at once (%s), no flare, wash or embers (%d, %d, %d), the board out (%.2f), the tokens as they are (%.2f)" % [still_words.get_slice("\n", 0), _pieces("Flare").size(), _pieces("Wash").size(), _pieces("Sparks").size(), _board_a(), h.btn.spark.modulate.a],
		h.awaken_state == "card" and still_words.begins_with("WRATH AWAKENS\n") and still_words.contains("\nVENGEFUL STRIKE · %d\n" % h.Sins.cost(h.s.cfg, "strike")) and _card_a() == 1.0 and can_tap("awaken_ok") and _pieces("Flare").is_empty() and _pieces("Wash").is_empty() and _pieces("Sparks").is_empty() and _board_a() == 0.0 and h.btn.spark.modulate.a > 0.0)
	tap("awaken_ok")
	check("11d3c awakening, motion off: a tap clears it, the board back (%s, %.2f)" % [h.awaken_state, _board_a()],
		h.awaken_state == "done" and not h.btn.has("awaken_ok") and _card_a() == 0.0 and _board_a() == 1.0 and can_tap("roll"))
	await _round2(["wrath", "pride", "gluttony", "envy"], 0, [6, 6, 5], func(): h.reduce_motion = true)
	var name_l: Array = h.moment_layer.get_children().filter(func(c): return c is Label and c.text == "WRATH")
	var y0: float = name_l[0].position.y
	await _game_step(0.6)
	check("11d3 awakening, Reduce Motion: fades only: no flare or embers (%d, %d), the name does not rise (%.1f), but it fades in (%.2f)" % [_pieces("Flare").size(), _pieces("Sparks").size(), name_l[0].position.y - y0, name_l[0].modulate.a],
		_pieces("Flare").is_empty() and _pieces("Sparks").is_empty() and name_l[0].position.y == y0 and name_l[0].modulate.a > 0.5 and h.btn.spark.scale == Vector2.ONE)
	_game_release()
	TableScreen.rules_over = {"abilities_round": 1}


## The hit: a loss only (Ben's card "Keep gold flash (Rec.)").
func test_hit() -> void:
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
	var amount: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("hit_amount"))
	var strip: Control = h.panels[1].strip
	check("11d3 hit: Player 2’s window rim and plate glow red (%d, %d), the strip’s words wait (%.2f), the plate counts in red (%s)" % [_pieces("RimGlow").size(), _pieces("PillGlow").size(), strip.modulate.a, str(h.panels[1].points.modulate)],
		_pieces("RimGlow").size() == 1 and _pieces("PillGlow").size() == 1 and strip.modulate.a == 0.0 and h.panels[1].points.modulate.g < 0.5 and amount.size() == 1 and amount[0].text == "−50")
	await _game_step(1 / 60.0)
	var y0: float = amount[0].position.y
	# 0.38.0d part 3 (Ben's card "Above plate, one at a time (Recommended)"): the float starts just above the plate, over
	# its middle, its drawing's whole reach (its ink, outline and shadow: _pop_reach, part 5) ending at the plate's top
	# edge (in part 2 on the plate; before, over the window's "i" mark, Stage 11e)
	await process_frame
	await _game_step(1 / 60.0)   # the plate laid out (the float follows it from its first laid-out frame)
	var pr: Rect2 = h.panels[1].plate.get_global_rect()
	var inv: Transform2D = h.moment_layer.get_global_transform().affine_inverse()
	# its drawing at its largest (the punch; it pops in at HIT_FLOAT_AT), not yet drawn: no puff behind it (part 5);
	# part 6: placed by the middle of its ink (h.pop_center), centered across the plate
	var ac: Vector2 = h.moment_layer.get_global_transform() * h.pop_center(amount[0])
	var ar := Rect2(ac, Vector2.ZERO)
	var amid: float = h.pop_center(amount[0]).y
	# part 7: the plate's top edge is its seat panel's drawn pewter rim (seat_panel), SEAT_PAD above the plate's line
	var rim_top: float = (inv * h.panels[1].seat_panel.get_global_rect()).position.y
	var room: float = rim_top - (amid + h._pop_reach(amount[0]).y * h.MOMENT_PUNCH_SCALE)
	var backing: int = h.moment_layer.get_children().filter(func(c): return c.get_class() == "Control" and c.has_meta("hit_puff")).size()
	check("038d hit: the −50 starts above Player 2’s plate (its middle %s, the plate %s; its drawing %.1f px clear of the plate’s rim), outlined (%d), nothing behind it (%d)" % [str(ar.get_center().round()), str(pr), room, amount[0].get_theme_constant("outline_size"), backing],
		absf(ar.get_center().x - pr.get_center().x) < h.pt_k and ar.get_center().y < pr.position.y and room >= -0.5 and amount[0].get_theme_constant("outline_size") > 0 and backing == 0)
	await _game_step(0.3)
	var mid := int(h.panels[1].points.text)
	check("11d3 hit at 0.3 s: the plate counting down (%d), −50 rising (%.1f px) and shown (%.2f), the glow fading (%.2f)" % [mid, y0 - amount[0].position.y, amount[0].modulate.a, _pieces("RimGlow")[0].a],
		mid < 500 and mid > 450 and amount[0].position.y < y0 and amount[0].modulate.a == 1.0 and _pieces("RimGlow")[0].a < 0.6)
	await _game_step(0.9)
	check("11d3 hit at 1.2 s: 450 in bone, −50 gone (%.2f), the strip’s words in (%.2f), the glow out" % [amount[0].modulate.a, strip.modulate.a],
		h.panels[1].points.text == "450" and h.panels[1].points.modulate == Color.WHITE and amount[0].modulate.a == 0.0 and strip.modulate.a == 1.0 and _pieces("RimGlow")[0].a == 0.0)
	_game_release()
	check("11d3 hit: none on the player who struck", amount.size() == 1 and int(amount[0].get_meta("hit_amount")) == 1)


## Ben's card "Hit own seat too": a Spark of Rage out of turn hits the turn player's own window and plate.
func test_hit_own() -> void:
	await screen([4, 4, 4,  6, 5, 1,  2])
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(0.6)
	tap("roll")
	await _game_wait(h.reveal_at + h.reveal_after() + 0.2)
	tap("pass")
	await _game_wait(0.6)
	tap("ready")
	await _game_wait(0.6)
	tap("roll")
	await _game_wait(h.reveal_at + h.reveal_after() + 0.2)
	var was: int = h.s.seats[1].points
	tap("spark_out")
	var lost: int = h.s.seats[1].points - was
	var amount: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("hit_amount"))
	var rims: Array = _pieces("RimGlow")
	var wait: float = h.reveal_at
	check("11d3c hit on the turn player’s own seat (Player 2, %d): it waits for the rerolled die to land (%.2f s; glow %.2f)" % [lost, wait, rims[0].a if not rims.is_empty() else -1.0],
		lost < 0 and h.s.turn == 1 and wait > 0.0 and rims.size() == 1 and rims[0].a == 0.0 and amount.size() == 1 and amount[0].modulate.a == 0.0)
	await _game_step(wait + h.HIT_FLOAT_AT + 0.05)   # Stage 12c: the change pops in a beat after the glow
	rims = _pieces("RimGlow")
	check("11d3c hit on the own seat once the die has landed: the window’s rim and the plate glow red (%.2f, %d) on Player 2’s window (%s), the plate counts down in red (%s, %s), %s floats" % [rims[0].a, _pieces("PillGlow").size(), str(rims[0].position == h.lay.cols[1].window.position * h.pt_k), h.panels[1].points.text, str(h.panels[1].points.modulate), amount[0].text],
		rims[0].a > 0.5 and _pieces("PillGlow").size() == 1 and rims[0].position == h.lay.cols[1].window.position * h.pt_k and int(h.panels[1].points.text) > h.s.seats[1].points and h.panels[1].points.modulate.g < 0.5
		and int(amount[0].get_meta("hit_amount")) == 1 and amount[0].text == h.MatchLog.signed(lost) and amount[0].modulate.a == 1.0)
	var ax: float = amount[0].get_global_rect().get_center().x
	var sx: float = h.panels[1].plate.get_global_rect().get_center().x
	check("11d3c hit on the own seat: the float is on the redrawn plate (%.1f vs %.1f)" % [ax, sx], absf(ax - sx) < 2.0 and h.panels[1].plate.size.x > 0.0)
	# Session #11 (Ben's card "Yes, red like THIS TURN (Recommended)", after 0.38.0e item 1 left the plate white): frame by
	# frame, Player 2's plate is red exactly while THIS TURN is (the −70 landing in it), and TOTAL stays bone
	var odd: Array = []
	var red_frames := 0
	for f in 72:   # the 1.2 s to the check below, a frame at a time
		await _game_step(1.0 / 60.0)
		var this_red: bool = h.score_label.modulate == h.COST_RED
		var plate_red: bool = h.panels[1].points.modulate == h.COST_RED
		red_frames += 1 if plate_red else 0
		if this_red != plate_red or h.text.modulate != Color.WHITE:
			odd.append("%d: THIS TURN %s, plate %s, TOTAL %s" % [f, str(h.score_label.modulate), str(h.panels[1].points.modulate), str(h.text.modulate)])
	check("s11 hit on the own seat, frame by frame: the plate red with THIS TURN (%d frames), TOTAL in bone (%s)" % [red_frames, ", ".join(odd.slice(0, 4))],
		odd.is_empty() and red_frames > 0)
	check("11d3c hit on the own seat at 1.2 s after: the plate counted down to %d in bone (%s), the glow and the float out" % [h.s.seats[1].points, h.panels[1].points.text],
		h.panels[1].points.text == str(h.s.seats[1].points) and h.panels[1].points.modulate == Color.WHITE and rims[0].a == 0.0 and amount[0].modulate.a == 0.0)
	_game_release()
	check("11d3c hit: none on Wrath, who used it", amount.size() == 1)


## Danse Macabre starting on a roll: after the count, the Master with gold eyes, DANSE MACABRE, then the plank and the hint.
func test_cross() -> void:
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	last_round(false)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var at: float = h.reveal_at + h.reveal_after()
	await _game_step(h.rev_count_at + 0.05)   # Stage 12c: he starts up 0.1 s after the count lands (CROSS_MASTER_AT)
	check("11d3 crossing: the count has landed, DANSE MACABRE not in the top bar yet (%s), the Master in the dark with gold eyes (%s)" % [str(h.final_box.visible), str(h.cross_node.eye_col) if h.cross_node != null else "none"],
		not h.final_box.visible and h.cross_node != null and h.cross_node.eye_col == h.CROSS_EYE_COL and h.cross_node.rise < 0.1)
	var over: Array = await _over_number(0.4)   # 0.6 s into it
	var felt_i: int = h._felt_fill_index()
	check("11d3c crossing at 0.6 s: the Master rising (%.2f) on the felt, drawn over its fill and under the score bar (his place %d, the fill’s %d), seen (%s)" % [h.cross_node.rise, h.cross_node.get_index(), felt_i, str(h.cross_node.is_visible_in_tree())],
		h.cross_node.rise > 0.3 and h.cross_node.rise < 1.0 and felt_i >= 0 and h.cross_node.get_parent() == h.table_node and h.cross_node.get_index() > felt_i and h.cross_node.get_index() < h.score_bar.get_index() and h.cross_node.is_visible_in_tree() and h.cross_node.modulate.a == 1.0)
	# a frame at a time to the bar: his laugh with nothing over him, he goes, and only then DANSE MACABRE comes and the room dies (danse_test has
	# that part; Ben's card "Laugh, then decay (Recommended)", 2026-12-26)
	var laughs := 0
	var covered: Array = []
	var early := false
	var spent := 0.0
	while spent < 11.0 and not (h.final_box.visible and h.dying == null):
		over += await _over_number(1.0 / 60.0)
		spent += 1.0 / 60.0
		if h.cross_node.laugh > 0.02:
			laughs += 1
			if h.dying != null or h.cross_node.rise < 0.999:
				covered.append("%.2f: rise %.2f" % [spent, h.cross_node.rise])
		if h.dying != null and h.cross_node.rise > 0.0:
			early = true
	check("#89 crossing: he laughs in full view for %.2f s (want %.2f), nothing over him (%s), and has gone before DANSE MACABRE comes" % [laughs / 60.0, h.CROSS_LAUGH_S, ", ".join(covered.slice(0, 4))],
		covered.is_empty() and not early and absf(laughs / 60.0 - h.CROSS_LAUGH_S) < 0.2)
	check("11d3c crossing, frame by frame to the plank: nothing drawn over the big number (%s)" % ", ".join(over.slice(0, 6)), over.is_empty())
	check("11d3 crossing, at the end: the plank in (%s), the hint (%s), no FREE ATTACKS head under it" % [h.final_label.text, h.title.text],
		h.final_box.visible and h.final_label.text.begins_with("DANSE") and h.title.text == "Players 2,\u00a03,\u00a0and\u00a04 each get one last turn to beat 1000." and h.title.get_line_count() == 1
		and not free_heads().any(func(c): return c.visible))
	check("11d3 crossing: he has gone back (%.2f), the big number back (%.2f)" % [h.cross_node.rise, h.score_label.self_modulate.a], h.cross_node.rise == 0.0 and h.score_label.self_modulate.a == 1.0)
	_game_release()
	check("crossing: the line names the player and the score (Ben’s card “Line under title (Recommended)”)", h.cross_words(0, 1000) == "Player 1 has 1000")
	h.s.turn = 1
	check("11d3c crossing: from the second seat (%s)" % h.cross_hint(1000), h.cross_hint(1000) == "Players 3\u00a0and\u00a04 each get one last turn to beat 1000.")
	h.s.turn = 2
	check("11d3 crossing: from the third seat (%s)" % h.cross_hint(1000), h.cross_hint(1000) == "Player 4 gets one last turn to beat 1000.")
	h.s.turn = 3
	check("11d3 crossing: from the last seat", h.cross_hint(1000) == "")
	h.s.turn = 0
	# typed names: listed, and shortened where the hint's one line would wrap (Ben's card "Fix all three (Rec.)")
	var was_names: Array = h.player_names.duplicate()
	h.player_names = ["Ann", "Bo", "Di", "Cy"]
	check("11d3c crossing, short typed names: the whole sentence (%s)" % h.cross_hint(1040, h.hint_fits), h.cross_hint(1040, h.hint_fits) == "Bo, Di, and Cy each get one last turn to beat 1040.")
	h.player_names = ["Ann", "Bo", "", "Cy"]
	check("11d3c crossing, typed names: the line and the hint name them (%s / %s)" % [h.cross_words(0, 1040), h.cross_hint(1040, h.hint_fits)],
		h.cross_words(0, 1040) == "Ann has 1040" and h.cross_hint(1040, h.hint_fits) == "Bo, Player 3, and Cy: one last turn to beat 1040.")   # the first shorter form, since the words sit 16 from the sides (#118)
	h.player_names = ["Ann", "Bartholomew", "Maximiliana", "Konstantin"]
	var long_hint: String = h.cross_hint(1040, h.hint_fits)
	h.title.text = long_hint
	check("11d3c crossing, long typed names: a shorter form on one line (%s, %d lines)" % [long_hint, h.title.get_line_count()],
		h.title.get_line_count() == 1 and long_hint != h.cross_hint(1040))
	h.player_names = was_names
	# Reduce Motion (Ben's card "Skip the laugh (Recommended)", 2026-12-23): he fades in, no laugh and no wait for it
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	last_round(false)
	h.animate = true
	h.reduce_motion = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_step(h.rev_count_at)
	var rm_laugh := 0.0
	var rm_up := -1.0
	var rm_words := -1.0
	for f in 360:
		await _game_step(1.0 / 60.0)
		if h.dying != null:
			rm_words = f / 60.0
			break
		rm_laugh = maxf(rm_laugh, absf(h.cross_node.laugh))
		if rm_up < 0.0 and h.cross_node.rise >= 0.999:
			rm_up = f / 60.0
	await _game_step(h.NAME_STILL_END + h.CROSS_GONE_S + h.STILL_FADE_S + 0.2)
	check("#89 crossing under Reduce Motion: no laugh (%.2f) and no wait for one: he is up at %.2f s and gone at %.2f s, then the plank (%s)" % [rm_laugh, rm_up, rm_words, str(h.final_box.visible)],
		rm_laugh == 0.0 and rm_up >= 0.0 and rm_words >= 0.0 and absf(rm_words - rm_up - h.MASTER_SINK_S - h.CROSS_GONE_S) < h.CROSS_LAUGH_S * 0.5 and h.final_box.visible)
	_game_release()
	h.reduce_motion = false
	# still: no moment, the plank at once
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	last_round(false)
	h._refresh()
	tap("ready")
	tap("roll")
	check("11d3 crossing, motion off: the plank at once, no Master", h.final_box.visible and h.cross_node == null and not h.cross_hold)


## Ben's card "FREE, then FINAL (Rec.)": an escape roll that crosses 1000 plays the escape, then DANSE MACABRE.
func test_cross_escape() -> void:
	await screen([5, 2, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].points = 960
	h.s.seats[0].purgatory = true
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(2 / 60.0)
	tap("roll")
	var escaped: bool = not h.s.seats[0].purgatory and h.s.seats[0].points >= 1000
	var end: float = h.escape_end
	await _game_step(end - 0.05)
	var word: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("escape_word"))
	check("11d3 escape over 1000 (%s, %d): FREE has played (%d), the Master not up yet (%.2f), no plank" % [str(escaped), h.s.seats[0].points, word.size(), h.cross_node.rise if h.cross_node != null else -1.0],
		escaped and end > 0.0 and word.size() == 1 and h.cross_node != null and h.cross_node.rise == 0.0 and not h.final_box.visible)
	await _game_step(0.05 + h.CROSS_MASTER_AT + h.MASTER_RISE_S + h.CROSS_LAUGH_S + h.MASTER_SINK_S + h.CROSS_GONE_S + h.NAME_AT + 0.7)
	check("11d3 escape over 1000: then DANSE MACABRE", h.dying != null and h.dying_words[0].modulate.a == 1.0)
	await _game_step(h.NAME_LAND_AT - h.NAME_AT)
	check("11d3 escape over 1000: then the plank (%s)" % h.final_label.text, h.final_box.visible and h.final_label.text.begins_with("DANSE"))
	_game_release()


## DANSE MACABRE opening each remaining turn, with the lead and tie lines (Ben's card "Lead / tie lines (Rec.)").
func test_final_open() -> void:
	for c in [[500, 1040, "Your last turn. Beat 1040 (Player 2) to win."], [1060, 1040, "Your last turn. You lead with 1060. Hold on."], [1040, 1040, "Your last turn. You’re level with Player 2 at 1040. Beat that to win."]]:
		await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
		h.s.seats[0].points = c[0]
		h.s.seats[1].points = c[1]
		check("Danse Macabre with more turns to come: ‘%s’" % h.final_open_line(), h.final_open_line() == str(c[2]).trim_prefix("Your last turn. "))
		last_round()
		h.animate = true
		h._refresh()
		tap("ready")
		lit()
		var line_l: Array = h.moment_layer.get_children().filter(func(x): return x.has_meta("final_open_line"))
		var title_l: Array = h.moment_layer.get_children().filter(func(x): return x is Label and x.text == "DANSE MACABRE")
		var a_mid := -1.0
		var a_late := -1.0
		var mixed: Array = []   # frames with the words and the score bar both showing: they are in one place
		for f in 126:
			await _game_step(1.0 / 60.0)
			var up: float = maxf(title_l[0].modulate.a, line_l[0].modulate.a) if title_l.size() == 1 and line_l.size() == 1 else 1.0
			if up > 0.0 and h.score_bar.modulate.a > 0.0:
				mixed.append(f)
			if f == 30:
				a_mid = up
			if f == 93:
				a_late = up
		check("11d3 DANSE MACABRE opening (%d vs %d): “%s”, up from 0.5 s (%.2f) to 1.55 s (%.2f), gone by 2.1 s (%.2f), the plank stays" % [c[0], c[1], line_l[0].text if not line_l.is_empty() else "-", a_mid, a_late, line_l[0].modulate.a if not line_l.is_empty() else -1.0],
			line_l.size() == 1 and line_l[0].text == c[2] and a_mid == 1.0 and a_late == 1.0 and line_l[0].modulate.a == 0.0 and h.final_box.visible and h.score_label.self_modulate.a == 1.0)
		check("DANSE MACABRE opening, frame by frame: the score bar never shows with the words (frames %s), and is back after them (%.2f)" % [str(mixed.slice(0, 6)), h.score_bar.modulate.a], mixed.is_empty() and h.score_bar.modulate.a == 1.0)
		_game_release()
		h._refresh()
		check("11d3 DANSE MACABRE opening: once a turn", h.moment_layer.get_children().filter(func(x): return x.has_meta("final_open_line")).is_empty())


## Free attacks: the glow and the hint when a token goes from paid to free (Ben's card "Only on a change (Rec.)").
func test_free() -> void:
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 350)
	give(1, 650)
	h.animate = true
	h._refresh()
	tap("ready")
	check("11d3 free: more than 150 behind, Strike costs (%s), no glow" % words("strike"), not words("strike").contains("Free") and h.moment_layer.get_children().filter(func(c): return c.has_meta("free_glow")).is_empty())
	tap("roll")
	await _game_step(h.reveal_at + h.reveal_after() + 0.05)
	var glow: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("free_glow"))
	await _game_step(0.2)
	var g_mid: float = glow[0].a if not glow.is_empty() else -1.0
	await _game_step(0.5)
	var head: Array = free_heads()
	check("11d3 free: the roll brings Wrath within 150: the token glows once (%.2f, then %.2f), FREE ATTACKS over the why (%s / %s)" % [g_mid, glow[0].a if not glow.is_empty() else -1.0, head[0].text if not head.is_empty() else "-", h.title.text],
		glow.size() == 1 and g_mid > 0.5 and glow[0].a == 0.0 and head.size() == 1 and head[0].text == "FREE ATTACKS" and h.title.text.replace("\u00A0", " ") == "Within 150 points of the leader: Strike is free." and words("strike").contains("Free"))
	_game_release()


## FREE ATTACKS comes and goes with its strip (#163; Ben: "The free attacks title seems to persist even when the badge is
## hidden"): on no frame of the roll is it more in than the strip, and the Menu over the page takes both.
func test_free_head_with_strip() -> void:
	for still in [false, true]:
		await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"])
		give(0, 350)
		give(1, 650)
		h.animate = true
		h.reduce_motion = still
		h._refresh()
		tap("ready")
		tap("roll")
		var alone := []
		var hidden := 0
		for f in 300:
			var strip: float = _in_sight(h.title)
			for hd in free_heads():
				if _in_sight(hd) > strip + 0.001:
					alone.append(f)
			hidden += 1 if strip < 0.01 else 0
			await _game_step(1.0 / 60.0)
		var up: Array = free_heads()
		check("#163 free, Reduce Motion %s: FREE ATTACKS never shows without its strip (hidden for %d frames; alone on %d: %s), both up after" % [str(still), hidden, alone.size(), str(alone.slice(0, 4))],
			alone.is_empty() and (hidden > 10 or still) and up.size() == 1 and _in_sight(up[0]) > 0.99 and _in_sight(h.title) > 0.99)
		_game_release()
		h.game_menu.visible = true
		h._cards()
		check("#163 free, Reduce Motion %s: the Menu over the page takes the strip and FREE ATTACKS" % str(still), _in_sight(h.title) == 0.0 and free_heads().all(func(c): return _in_sight(c) == 0.0))


## How far a node is in, its parents' fades counted; 0 where it or one of them is hidden.
func _in_sight(n: CanvasItem) -> float:
	if not n.is_visible_in_tree():
		return 0.0
	var a := 1.0
	var at: Node = n
	while at is CanvasItem:
		a *= at.modulate.a
		at = at.get_parent()
	return a * n.self_modulate.a


## The escape: FREE in gold leaf on the felt, a pale flare on the window, after the release.
func test_escape() -> void:
	await screen([5, 2, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[0].purgatory = true
	h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(2 / 60.0)
	tap("roll")
	# #86 (Ben's card "Points before FREE (Recommended)"): the window flares as he lets go, the points land, then FREE
	var word: Array = h.moment_layer.get_children().filter(func(c): return c.has_meta("escape_word"))
	var release: float = h._release_at()
	await _game_step(release + 0.35)
	var flare_a: float = _pieces("Flare")[0].a if not _pieces("Flare").is_empty() else -1.0
	var free_from: float = h.escape_end - h.ESCAPE_S
	var over: Array = await _over_number(free_from - release - 0.35)
	check("#86 escape: the points are counted (%s) before FREE shows (%.2f)" % [_score_text(), word[0].modulate.a], _score_text() == "+110" and word[0].modulate.a == 0.0)
	over += await _over_number(0.32)
	var y_in: float = word[0].position.y
	over += await _over_number(0.3)
	check("11d3 escape: FREE in gold leaf comes in and rises (%.1f px, %.2f), a pale flare on the window (%.2f), over a band (%.2f)" % [y_in - word[0].position.y, word[0].modulate.a, flare_a, _pieces("Band")[0].a if not _pieces("Band").is_empty() else -1.0],
		word.size() == 1 and word[0].has_meta("gilt") and word[0].position.y < y_in and word[0].modulate.a == 1.0 and flare_a > 0.2 and _pieces("Band")[0].a == 1.0)
	var r: Rect2 = word[0].get_global_rect()
	check("11d3 escape: FREE sits between the total’s row and the dice (%s, dice at %.0f)" % [str(r), h.tray.get_global_rect().position.y], r.end.y <= h.tray.get_global_rect().position.y + 1.0)
	# #86: the big number stays up under FREE, with the points in it (it replaces Stage 11e's order: hidden until FREE went)
	var seen_num: Array = []
	for f in 72:   # 0.62 s to 1.82 s after FREE's start, a frame at a time
		over += await _over_number(1.0 / 60.0)
		if word[0].modulate.a > 0.0:
			seen_num.append(h.score_label.self_modulate.a)
	check("#86 escape: the big number up while FREE is (least %.2f)" % (seen_num.min() if not seen_num.is_empty() else -1.0), not seen_num.is_empty() and seen_num.min() == 1.0)
	check("11d3 escape: gone by 1.8 s after the release (%.2f)" % word[0].modulate.a, word[0].modulate.a == 0.0)
	await _game_step(0.5)
	check("11e escape: then the big number and the total come back (%.2f, %.2f)" % [h.score_label.self_modulate.a, h.total_box.self_modulate.a], h.score_label.self_modulate.a == 1.0 and h.total_box.self_modulate.a == 1.0)
	check("11d3c escape, frame by frame from the release to 1.8 s: nothing drawn over the big number (%s)" % ", ".join(over.slice(0, 6)), over.is_empty())
	_game_release()


## Round 2 (Ben's cards "Smoke behind him (Recommended)", "Hint waits (Recommended)"): a fall, frame by frame.
func test_fall_smoke_hint() -> void:
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var smoke := 0
	var over_him: Array = []
	var early := -1.0
	var hint_at := -1.0
	for f in 300:
		await _game_step(1.0 / 60.0)
		var m = h.master_rise
		if m == null or not is_instance_valid(m):
			break
		for e in h.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("master_smoke")):
			smoke += 1
			if e.get_parent() != m.get_parent() or e.get_index() > m.get_index():
				over_him.append(f)
		if hint_at < 0.0:
			if h.title.get_theme_color("font_color").a > 0.0:
				hint_at = f / 60.0
				early = m.rise
	check("r2 fall: smoke is drawn (%d) and always behind him (over him on frames %s)" % [smoke, str(over_him.slice(0, 4))], smoke > 0 and over_him.is_empty())
	check("r2 fall: the hint shows only once he is up (at %.2f s, rise %.3f): %s" % [hint_at, early, h.title.text], hint_at > 0.0 and early >= 0.999 and h.title.get_theme_color("font_color").a == 1.0 and h.title.text.begins_with("You were sent to"))
	_game_release()


## Round 2 (Ben's card "Center it (Recommended)"): crossing 1000 on a roll that also set an attack free (FREE ATTACKS was
## over the hint): the line that follows has its ink in the middle of its box.
func test_cross_after_free() -> void:
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	last_round(false)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	var had: bool = not free_heads().is_empty()
	await _game_wait(h.rev_count_at + h.CROSS_MASTER_AT + h.MASTER_RISE_S + h.CROSS_LAUGH_S + h.MASTER_SINK_S + h.CROSS_GONE_S + h.NAME_LAND_AT + h.CROSS_GONE_S + h.ROT_END - h.ROT_FROM + 0.4)
	await process_frame
	var l: Label = h.title
	var sb: StyleBox = l.get_theme_stylebox("normal")
	var top: float = sb.get_content_margin(SIDE_TOP)
	var room: float = l.size.y - top - sb.get_content_margin(SIDE_BOTTOM)
	var line_h: float = l.get_line_height() * l.get_line_count()
	var mid: float = top + room / 2.0 if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER else top + line_h / 2.0
	var off: float = (mid - l.size.y / 2.0) / h.pt_k
	check("r2 crossing: FREE ATTACKS was over the hint before it", had)
	check("r2 crossing after FREE ATTACKS: the line is in the middle of its box (%.1f pt off, one line %s): %s" % [off, str(l.get_line_count() == 1), l.text], absf(off) <= 0.5 and l.text.contains("last turn") and free_heads().is_empty())
	_game_release()

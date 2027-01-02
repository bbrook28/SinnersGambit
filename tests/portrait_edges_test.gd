## #116 (Ben, 2026-12-25: "Sin portraits should never share outline colors"; cards "Own player color (Recommended)" and
## "Red in Purgatory (Recommended)"): a portrait you can pick, and a portrait in Purgatory, is outlined in its player's own
## color, so no two colored outlines on the table match.
## And Spark's target card: every row says the full loss, with no sentence over the rows, on every screen ("Same lines as
## iPhone (Recommended)").
## godot --headless --path . --script res://tests/portrait_edges_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("portrait_edges_test", [
		test_targets_wear_their_color,
		test_purgatory_wears_their_color,
		test_awakening_in_purgatory,
		test_spark_card_has_no_sentence,
		test_spark_card_out_of_turn,
		test_spark_card_two_players,
	])
	TableScreen.fake_device = ""


## The outline of each seat's window: its color, or transparent where it has none (a waiting player's thin dark line is
## part of the art).
func _edges() -> Array:
	var out := []
	for i in h.s.seats.size():
		var e = h.panels[i].sin.get_meta("edge")
		out.append(e.edge if e.width > 0.0 else Color(0, 0, 0, 0))
	return out


## Every word in a seat's column: under its window, whoever's turn it is.
func _seat_words(i: int) -> String:
	return " ".join(_seen(h.panels[i].sin.get_parent())).replace("\n", " ")


func _no_two_alike(edges: Array) -> bool:
	for i in edges.size():
		for j in i:
			if edges[i].a > 0.0 and edges[i].is_equal_approx(edges[j]):
				return false
	return true


func test_targets_wear_their_color() -> void:
	for dev in ["iphone", "duo_folded", "duo_open_side", "ipad"]:
		for pair in [["wrath", "spark"], ["wrath", "strike"], ["gluttony", "bite"], ["sloth", "aura"], ["greed", "deal"], ["lust", "charm"]]:
			var sins: Array = ["wrath", "lust", "envy", "pride", "gluttony"].filter(func(x): return x != pair[0]).slice(0, 3)
			await table_at(dev, 0, [6, 5, 4], [pair[0]] + sins)
			tap("roll")
			if can_tap("settle"):
				tap("settle")   # Lust's Charm comes after the roll is scored
			tap(pair[1])
			await frames(2)
			var picks: Array = range(4).filter(func(i): return h.btn.has("target%d" % i))
			var e: Array = _edges()
			check("%s, %s: each of the %d portraits to pick is outlined in its player’s color (%s)" % [dev, pair[1], picks.size(), str(e.map(func(c): return c.to_html(false)))],
				picks.size() >= 2 and picks.all(func(i): return e[i].is_equal_approx(h.SEAT_COLORS[i])) and _no_two_alike(e))


func test_purgatory_wears_their_color() -> void:
	for dev in ["iphone", "duo_open_side"]:
		for who in [[1, 2], [0, 2], [1, 2, 3]]:
			await table_at(dev, 0, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func():
				for i in who:
					h.s.seats[i].purgatory = true)
			await frames(2)
			var e: Array = _edges()
			check("%s, players %s in Purgatory: each is outlined in their own color (%s)" % [dev, str(who.map(func(i): return i + 1)), str(e.map(func(c): return c.to_html(false)))],
				who.all(func(i): return e[i].is_equal_approx(h.SEAT_COLORS[i])) and _no_two_alike(e))
			check("%s, players %s in Purgatory: the words still say so (%s)" % [dev, str(who.map(func(i): return i + 1)), str(who.map(_seat_words))],
				who.all(func(i): return _seat_words(i).contains("In Purgatory")))


## The awakening's large portrait goes back into its window: the two outlines are the same color.
func test_awakening_in_purgatory() -> void:
	await table_at("iphone", 0, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[0].purgatory = true)
	var a = h._awaken_window()
	check("the awakening’s portrait in Purgatory has its player’s color (%s)" % a.edge.to_html(false), a.edge.is_equal_approx(h.SEAT_COLORS[0]))
	a.free()


func test_spark_card_has_no_sentence() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4], ["wrath", "lust", "envy", "gluttony"])
		tap("roll")
		tap("spark")
		await frames(2)
		var says: Array = h.felt_card.find_children("*", "Label", true, false).map(func(l): return l.text)
		check("%s: Spark’s card has no sentence, its rows say the loss (%s | %s)" % [dev, h.felt_words[1], str(h.target_rows.map(func(r): return r.words))],
			h.felt_words[1] == "" and not says.any(func(t): return t.contains("They reroll")) and h.target_rows.size() == 3
			and row_words(1) == "Rerolls their 6; 1 to 3 costs 70" and row_words(2) == "Rerolls their 5; 1 to 3 costs 60")
		for r in h.target_rows:
			# one line; beside Pick on the folded Duo held sideways there is no room for that: two, broken after the semicolon
			var l: Label = r.node.find_children("*", "Label", true, false).filter(func(x): return x.text.replace("\n", " ") == r.words)[0]
			var want: int = 2 if dev == "duo_folded_side" else 1
			check("%s: Spark’s row for Player %d is on %d line(s), whole after the break (%s)" % [dev, r.seat + 1, want, l.text.c_escape()],
				l.get_line_count() == want and l.text.contains(";\n") == (want == 2))
		var foot: float = h.felt_card.get_global_rect().end.y - h.target_rows[2].node.get_global_rect().end.y
		# the 500 x 500 window alone: its rows are taller than 44, so the card's top and foot take what is left (_target_card)
		var least: float = h.PICK_PAD_LOW if dev == "win_small" else 17.5
		check("%s: the last row ends inside the card (%.0f pt over its foot)" % [dev, foot / h.pt_k], foot >= least * h.pt_k)


## Wrath's Spark on another player's turn: the title says whose it is, so no sentence has to.
func test_spark_card_out_of_turn() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 1, [4, 4, 4], ["gluttony", "lust", "wrath", "pride"])
		await frames(2)
		if not can_tap("spark_out"):
			check("%s: Wrath’s Spark can be tapped before Player 2 rolls (%s)" % [dev, str(h.btn.keys())], false)
			continue
		tap("spark_out")
		await frames(2)
		check("%s: out of turn the card is titled Player 3’s Spark, with no sentence (%s)" % [dev, str(h.felt_words)],
			h.felt_words[0].begins_with("PLAYER 3’S SPARK") and h.felt_words[1] == "")


## At 2 players the penalty is 0: the row names what the die itself was worth, and Spark then takes that.
func test_spark_card_two_players() -> void:
	await table_at("iphone", 0, [6, 5, 4, 2], ["wrath", "lust"])
	h.s.seats[0].dice = 3
	tap("roll")
	tap("spark")
	await frames(2)
	var had: int = h.s.seats[1].points
	var said: String = row_words(1)
	tap("target1")
	await frames(2)
	check("2 players: the row says 60 (%s), a 2 takes %d" % [said, had - h.s.seats[1].points],
		said == "Rerolls their 6; 1 to 3 costs 60" and had - h.s.seats[1].points == 60)

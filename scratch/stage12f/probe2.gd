extends "res://tests/table_base.gd"

func _initialize() -> void:
	TableScreen.still = true
	TableScreen.rules_over = {"abilities_round": 1}
	await table_at("iphone", 3, [6, 5, 4, 2, 1])
	await frames()
	h.pt_on = true
	var k: float = h.pt_k
	for sz in [13, 16, 20, 28, 32, 36, 40]:
		var l: Label = h._cinzel_label("BEAT 170", sz, Color.WHITE, true)
		root.add_child(l)
		await process_frame
		print("cinzel %d: h=%.1f w=%.1f" % [sz, l.get_minimum_size().y / k, l.get_minimum_size().x / k])
	var g: Label = h._garamond_label("About 8 in 10: it scores 0.", 16, Color.WHITE)
	root.add_child(g)
	await process_frame
	print("garamond 16: h=%.1f w=%.1f" % [g.get_minimum_size().y / k, g.get_minimum_size().x / k])
	for w in ["About 2 in 10: the roll scores 80 more.", "About 2 in 10: +80", "About 8 in 10: 0", "(Player 3's last roll) with your 5 dice.", "Take 30", "In Purgatory", "Lose 50 or lend a die", "for MMM's next 2 turns", "Slowed next turn", "Lend you a die"]:
		print("  g16 '%s' w=%.1f" % [w, h.garamond.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, h.fpx(16)).x / k])
	for w in ["MMM · 1000", "P2 · 830", "PLAYER 2", "Cancel", "Roll with Hubris", "Lose 50", "Lend a die", "Pay 50", "VORACIOUS BITE · FREE", "Feast: lose the 4, +90", "Superiority: −40", "Roll with Glance", "MMMMMMMM IS CHOOSING"]:
		print("  c13 '%s' w=%.1f  c16 w=%.1f c20 w=%.1f" % [w, h._cinzel_w(w, 13) / k, h._cinzel_w(w, 16) / k, h._cinzel_w(w, 20) / k])
	print("wood frame_gold 44: %.1f  52: %.1f  pill 44: %.1f" % [Kit.wood("frame_gold", 44.0), Kit.wood("frame_gold", 52.0), Kit.wood("pill_pewter", 44.0)])
	h.pt_on = false
	quit(0)

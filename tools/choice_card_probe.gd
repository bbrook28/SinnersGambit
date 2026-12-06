## Prints the band card's width for each wording at each device (Stage 7e C1); the widths in the comment in TableScreen._table_card come from it.
extends SceneTree
const TableScreen = preload("res://ui/table_screen.gd")

func _initialize() -> void:
	for dev in ["iphone", "se"]:
		TableScreen.fake_device = dev
		TableScreen.still = true
		var h = TableScreen.new()
		h.size = Vector2(1080, 2340 if dev == "iphone" else 1920)
		var f := Control.new()
		f.size = h.size
		root.add_child(f)
		f.add_child(h)
		await process_frame
		await process_frame
		h._on_deal() if h.has_method("_on_deal") else null
		await process_frame
		h.pt_on = true
		h.lay = h._frames()
		var band: float = h.px(h.lay.card.size.x)
		var name8: float = h._cinzel_w("MMMMMMMM", 13) + 2.0
		var tag3: float = h._cinzel_w("MMM", 13) + 2.0
		print("%s: band %.0f px (%.1f pt), pt_k %.3f, head8 %.1f pt, tag %.1f pt" % [dev, band, h.lay.card.size.x, h.pt_k, name8 / h.pt_k, tag3 / h.pt_k])
		for ps in ["You lose 50 points", "−50 points"]:
			print("  Lose 50 / %s: %.1f pt" % [ps, h._card_button_w("Lose 50", ps) / h.pt_k])
		for ds in ["Back after Player 1's next 2 turns", "Player 1's next 2 turns", "P1's next 2 turns", "Next 2 turns"]:
			print("  Lend a die / %s: %.1f pt" % [ds, h._card_button_w("Lend a die", ds) / h.pt_k])
		h.pt_on = false
		f.queue_free()
	quit()

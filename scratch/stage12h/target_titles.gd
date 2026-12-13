## Stage 12h probe: the target card's title widths (name + badge) against the room beside Cancel, and whether the card
## fits, on the iPhone and the Max at 2, 3 and 4 players, for every ability with a target card.
## godot --headless --path . --script res://scratch/stage12h/target_titles.gd
extends "res://tests/table_base.gd"

func _initialize() -> void:
	TableScreen.rules_over = {"abilities_round": 1}
	var cases := [["wrath", "strike"], ["sloth", "aura"], ["lust", "charm"], ["lust", "whisper"], ["wrath", "spark"]]
	for dev in ["iphone", "iphone_max"]:
		TableScreen.fake_device = dev
		for n in [2, 3, 4]:
			for c in cases:
				var sins: Array = [c[0], "pride", "gluttony", "envy"]
				await screen([4, 5, 6, 1, 1, 1], 1, false, sins, tall_of(dev))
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
				if c[1] == "spark":
					pass
				tap(c[1])
				await process_frame
				var fc = h.felt_card
				if fc == null:
					print("%s %d %s: no card" % [dev, n, c[1]])
					continue
				var t = _find(fc, "target_title")
				var b = _find(fc, "target_badge")
				var cancel = h.btn.get("back")
				var room: float = (cancel.get_global_rect().position.x - fc.get_global_rect().position.x) / h.pt_k
				print("%s %d players %s: name %.1f pt, badge %s, gap 8, room beside Cancel to the card's left edge %.1f; card %s; rows %d, sentence '%s', short pad %s, Cancel %s" % [dev, n, c[1],
					t.get_minimum_size().x / h.pt_k if t else -1.0, ("%.1f '%s'" % [b.get_minimum_size().x / h.pt_k, b.text]) if b else "none", room, str(Rect2(fc.get_global_rect().position / h.pt_k, fc.size / h.pt_k)), h.target_rows.size(), h.felt_words[1] if h.felt_words.size() > 1 else "", str(fc.get_meta("short_pad", false)), str(Rect2(cancel.get_global_rect().position / h.pt_k, cancel.size / h.pt_k))])
	quit()

func _find(n: Node, m: String):
	if n.has_meta(m):
		return n
	for c in n.get_children():
		var r = _find(c, m)
		if r != null:
			return r
	return null

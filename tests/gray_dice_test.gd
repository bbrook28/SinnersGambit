## In the score details a die that scores nothing is gray and the title is gold leaf, also when the rows scroll and fade at
## the edge (#177: the fade's material replaced both; Ben's card "Gray dice, drop that line (Recommended)").
extends "res://tests/table_base.gd"


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.settings_path = "user://gray_dice_settings.cfg"
	var scrolled := 0
	for dev in TableScreen.DEVICES:
		for steps in [0, 8]:   # a plain roll, then a turn with enough lines to scroll on most screens
			await table_at(dev, 1, [6, 6, 5, 2], ["gluttony", "pride", "wrath", "lust"], func():
				for q in h.s.seats:
					q.points = 100)
			tap("roll")
			await frames(3)
			for k in steps:
				h.turn_steps.append(["Step %d" % k, 10, "A line that says what happened."])
			tap("ledger_open")
			await frames(3)
			var scrolls: bool = h.ledger_card.get_meta("scrolls")
			scrolled += 1 if scrolls else 0
			var got := []
			for d in h.ledger_card.find_children("*", "Control", true, false):
				if d.has_meta("ledger_die"):
					for f in d.find_children("*", "Control", true, false):
						if "dim" in f and "face" in f:
							var m: Material = f.get_parent().material if f.use_parent_material else f.material
							if f.use_parent_material:
								m = h.ledger_fade
							var light = m.get_shader_parameter("light") if m is ShaderMaterial else null
							got.append([f.face, light != null and float(light) < 1.0])
			check("%s, %s: the 2 is gray, the 6s and the 5 are not (%s)" % [dev, "scrolling" if scrolls else "all in view", str(got)], got == [[6, false], [6, false], [5, false], [2, true]])
			var gold: Array = h.ledger_card.find_children("*", "Label", true, false).filter(func(l): return l.text == "THIS TURN" and l.has_meta("gilt"))
			check("%s, %s: the title keeps its gold leaf" % [dev, "scrolling" if scrolls else "all in view"], gold.size() == 1 and not gold[0].use_parent_material and gold[0].material is ShaderMaterial)
	check("the rows scrolled on some screens (%d)" % scrolled, scrolled >= 10)
	# a list filled again fades out inside a CanvasGroup, where Godot draws no mask: none may be left in it
	h._on_notes()
	await frames(3)
	var old := CanvasGroup.new()
	h.add_child(old)
	var masks := func(n: Node) -> int: return n.find_children("*", "ColorRect", true, false).filter(func(c): return c.clip_children != CanvasItem.CLIP_CHILDREN_DISABLED).size()
	var had: int = masks.call(h.notes_card)
	var was: Array = h.notes_card.find_children("*", "ColorRect", true, false).filter(func(c): return c.clip_children != CanvasItem.CLIP_CHILDREN_DISABLED)
	for c in h.notes_card.get_children():
		h._ghost_take(c, old)
	check("the fading copy of a list holds no mask, and the old one is not drawn (%d before)" % had, had == 1 and masks.call(old) == 0 and was.size() == 1 and was[0].material == null and was[0].self_modulate.a == 0.0 and not old.find_children("*", "ScrollContainer", true, false).is_empty())
	print("gray_dice_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)

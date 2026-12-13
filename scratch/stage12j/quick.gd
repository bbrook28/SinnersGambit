## Stage 12j scratch: the reading cards on one device, with their numbers (a quick look while building).
## godot --path . --audio-driver Dummy --script res://scratch/stage12j/quick.gd -- device=iphone out=main_screen/stage12j/quick [only=sin,seat,...]
extends "res://tools/audit_shots.gd"

var only: Array = []

func _all() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5).split(",")
	if only.is_empty() or only.has("sin"):
		flow = "sin"
		var sins7 := ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]
		for k in 7:
			var four := [sins7[k]]
			for sn in ["wrath", "lust", "gluttony", "pride", "envy"]:
				if four.size() < 4 and not four.has(sn):
					four.append(sn)
			await _table([4, 5, 1], four, dev)
			tap("ready")
			tap("sin0")
			tap("seat_sin")
			await _shot("s_sin_card_%s" % sins7[k])
			print("NUM sin_card %s %s" % [sins7[k], JSON.stringify(h.sin_sheet_fit)])
			print("DBG title '%s' %s vis %s mod %s parent %s" % [h.sin_title.text, h.sin_title.get_global_rect(), h.sin_title.is_visible_in_tree(), h.sin_title.modulate, h.sin_title.get_parent().name])
	if only.is_empty() or only.has("seat"):
		await _seats_part()
	if only.is_empty() or only.has("rules"):
		flow = "rules"
		await _screen([], dev)
		tap("pick")
		for sn in ["wrath", "envy"]:
			h._on_pick(sn)
			h._on_pick_rules()
			await _shot("s_rules_%s" % sn)
			print("NUM rules %s %s" % [sn, JSON.stringify(h.sin_sheet_fit)])
			h._on_pick_rules_close()


func _seats_part() -> void:
	flow = "seat"
	await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"], dev)
	tap("ready")
	tap("roll")
	tap("sin1")
	await _shot("s_seat_plain")
	print("NUM seat_plain %s" % _card_h(h.seat_card))
	tap("seat_close")
	while h.news.size() < 4:
		h.news.append([])
	h.news[2] = [{"you": "Player 1 struck you", "they": "Player 1 struck them", "change": "−50"}, {"you": "Your die came back", "they": "Their die came back"}, {"you": "Player 4's Aura", "they": "Player 4's Aura", "change": "slowed"}]
	h.s.seats[2].purgatory = true
	h.s.seats[2].lethargic = true
	h._refresh()
	tap("sin2")
	await _shot("s_seat_purgatory_lines")
	print("NUM seat_lines %s" % _card_h(h.seat_card))
	tap("seat_close")


func _card_h(card: Control) -> String:
	var r: Control = card.get_meta("riser")
	var pcs: Array = r.get_children().filter(func(c): return c is PanelContainer)
	var pr: Rect2 = pcs[0].get_global_rect() if not pcs.is_empty() else Rect2()
	return JSON.stringify(h.seat_fit) + " panel top %.1f h %.1f, table %.1f..%.1f" % [pr.position.y / h.pt_k, pr.size.y / h.pt_k, h.lay.table.position.y, h.lay.table.end.y]

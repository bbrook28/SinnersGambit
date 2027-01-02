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
	await _more_parts()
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


func _more_parts() -> void:
	if only.has("ledger"):
		flow = "ledger"
		await _mock(GLW, 0, [4, 5, 1])
		tap("ready")
		tap("roll")
		tap("buy")
		tap("ledger_open")
		await _shot("s_ledger_plain")
		print("NUM ledger_plain %s full %s" % [str(h.ledger_card.get_meta("rows_room")), str(h.ledger_card.get_meta("full"))])
		tap("ledger_close")
		for st in [["Feast", 70, "Your die goes to the pot; you gain 70."], ["Bite", 40, "Player 2 loses 40; you gain 40."], ["Superiority", -30, "Player 4 was armed: you lose 30."]]:
			Rules.add_points(h.s, 0, st[1])
			h._turn_step(st[0], st[1], st[2])
		h._refresh()
		tap("ledger_open")
		await _shot("s_ledger_crowded")
		print("NUM ledger_crowded %s full %s" % [str(h.ledger_card.get_meta("rows_room")), str(h.ledger_card.get_meta("full"))])
		tap("ledger_log")
		await _shot("s_log_mid")
		h.help_btn.pressed.emit()
		await _shot("s_menu_over_log")
	if only.has("log"):
		flow = "log"
		await _mock(GLW, 0, [4, 5, 1])
		tap("ready")
		tap("roll")
		tap("buy")
		h._on_log()
		await _shot("s_log_3")
		print("NUM log entries %d" % h.log.entries.size())
		h._on_close_log()
		for k in 30:
			h.log.add(1 + k / 4, h.who(k % 4), "rolled 4, 5, 1, scored 90", 90, 100 + k * 10, [] if k % 3 else [["Player 2", -50, 400]])
		h._on_log()
		await _shot("s_log_30_top")
		h.log_scroll.scroll_vertical = 600
		await _shot("s_log_30_scrolled")
		print("NUM log edges %s" % str(h.scroll_edges(h.log_scroll)))
	if only.has("pass"):
		flow = "pass"
		await _mock(GLW, 1, [4, 5, 1])
		await _shot("s_pass_none")
		h.news[1] = [{"by": 0, "you": "Player 1 struck you", "tag_you": "P1 struck you", "change": "−50"}, {"by": 3, "you": "Player 4's Aura slowed you", "tag_you": "P4's Aura slowed you", "change": "Slowed"}, {"by": 2, "you": "Tribute from P3's Feast", "change": "+10"}]
		h._refresh()
		await _shot("s_pass_three")
	if only.has("notes"):
		flow = "notes"
		await _screen([], dev, true)
		tap("settings")
		tap("set_notes")
		await _shot("s_notes_top")
		print("NUM notes in view %d of %d" % [h.notes_in_view(), h.notes_shown.size()])
		h.notes_scroll.scroll_vertical = 100000
		await _shot("s_notes_scrolled")
	if only.has("seatmenu"):
		flow = "seatmenu"
		await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"], dev)
		tap("ready")
		tap("roll")
		tap("sin1")
		h.help_btn.pressed.emit()
		await _shot("s_menu_over_seat")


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
	h.s.seats[2].last_roll = [1, 2, 3, 2, 6]   # the fullest: LAST ROLL's tray too
	h.s.seats[2].dice = 5
	h._refresh()
	tap("sin2")
	await _shot("s_seat_purgatory_lines")
	print("NUM seat_lines %s" % _card_h(h.seat_card))
	tap("seat_close")


func _card_h(card: Control) -> String:
	var r: Control = card.get_meta("riser")
	var pcs: Array = [r] if r is PanelContainer else r.get_children().filter(func(c): return c is PanelContainer)
	var pr: Rect2 = pcs[0].get_global_rect() if not pcs.is_empty() else Rect2()
	return JSON.stringify(h.seat_fit) + " panel top %.1f h %.1f, table %.1f..%.1f" % [pr.position.y / h.pt_k, pr.size.y / h.pt_k, h.lay.table.position.y, h.lay.table.end.y]

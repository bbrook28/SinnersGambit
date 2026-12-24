## Stage 12g step 3: prints the turn screen's frames (table, bar, band, dice, windows) on each phone at 2, 3 and 4 players.
extends SceneTree
const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
func _initialize() -> void:
	TableScreen.still = true
	for dev in ["se", "iphone", "iphone_max"]:
		for n in [2, 3, 4]:
			TableScreen.fake_device = dev
			var d: Dictionary = TableScreen.DEVICES[dev]
			var frame := Control.new()
			frame.size = Vector2(d.w * 3.0, d.h * 3.0)
			root.add_child(frame)
			var h = TableScreen.new()
			h.sins = ["wrath", "lust", "gluttony", "pride"].slice(0, n)
			h.seats = n
			h.set_anchors_preset(Control.PRESET_FULL_RECT)
			frame.add_child(h)
			await process_frame
			h.btn["deal"].pressed.emit()
			h.btn["ready"].pressed.emit()
			await process_frame
			var L: Dictionary = h.lay
			var keys := ["table", "t_bar", "t_mid", "t_band", "t_dice", "t_score"]
			var line := "%s %dp roomy=%s win=%.1f die=%.0f score=%.0f third=%.2f" % [dev, n, L.roomy, L.win, L.die, L.score_pt, L.room_third]
			for k in keys:
				if L.has(k):
					var r: Rect2 = L[k]
					line += " %s=[%.1f %.1f %.1f %.1f]" % [k, r.position.x, r.position.y, r.size.x, r.size.y]
			if L.roomy:
				line += " need=%.2f" % h._room_need(L.table.size.x)
			print(line)
			frame.queue_free()
			await process_frame
	quit()

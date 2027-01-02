## Stage 12f probe: the turn screen's frames on the iPhone and the Max, 2 to 4 players (layout points).
extends "res://tests/table_base.gd"

func _initialize() -> void:
	TableScreen.still = true
	TableScreen.rules_over = {"abilities_round": 1}
	for dev in ["iphone", "iphone_max"]:
		for sins in [["gluttony", "lust", "wrath", "pride"], ["gluttony", "wrath", "pride"], ["gluttony", "wrath"]]:
			await table_at(dev, 0, [6, 5, 4, 2, 1], sins)
			tap("roll")
			await frames()
			var f: Dictionary = h.lay
			var t: Rect2 = f.table
			print("%s %dp k=%.3f table=%s score=%s from=%s band=%s dice=%s die=%.0f pot=%s hint=%s tokens=%s bottom=%s third=%.1f score_pt=%.0f" % [dev, sins.size(), h.pt_k, t, f.t_score, f.t_from, f.t_band, f.t_dice, f.die, f.t_pot, f.hint, f.tokens, f.bottom, f.room_third, f.score_pt])
	quit(0)

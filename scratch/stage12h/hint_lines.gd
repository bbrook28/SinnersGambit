## Stage 12h probe: which result lines (with Superiority and "It cost N.") take three lines in the hint strip.
## godot --headless --path . --script res://scratch/stage12h/hint_lines.gd
extends "res://tests/table_base.gd"
const Sins = preload("res://game/sins.gd")

func _initialize() -> void:
	for dev in ["iphone", "iphone15_max"]:
		await screen([4, 4, 4], 1, false, ["pride", "sloth", "wrath", "envy"], tall_of(dev))
		tap("ready")
		tap("roll")
		await process_frame
		var rs := {
			"spark": {"target": 3, "was": 6, "face": 1},
			"strike": {"target": 3, "choice": "pay", "paid": 50},
			"deal": {"target": 3, "choice": "pay", "paid": 50},
			"whisper": {"target": 3, "gave": 1, "got": 6, "paid": 50},
			"charm": {"target": 3, "by": 0},
			"glance": {"target": 3, "face": 6},
			"bite": {"target": 3, "stolen": 50},
			"aura": {"target": 3, "gross": 10},
		}
		for k in rs:
			var r: Dictionary = rs[k]
			r["by"] = h.s.turn
			r["superiority"] = [3]
			var line: String = h.result_line(r, k)
			if Sins.tier(k) == 2 and Sins.cost(h.s.cfg, k) > 0:
				line += " It cost %d." % Sins.cost(h.s.cfg, k)
			h.title.text = line
			await process_frame
			print("%s %s lines=%d  %s" % [dev, k, h.title.get_line_count(), line])
	quit()

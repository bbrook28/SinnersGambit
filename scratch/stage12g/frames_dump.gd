## Stage 12g: the turn screen's frames (TableScreen._frames) on every size in docs/layout-v2.md "Frames", 2, 3 and 4
## players, one JSON line each (layout points from the screen's top-left, safe areas included); the score bar's parts in
## place of the old score, pot and pill. Then: python scratch/stage12g/doc_frames.py <this output>. Scratch.
## godot --headless --path . --script res://scratch/stage12g/frames_dump.gd > build/main_screen/stage12g/frames_raw.log
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const DEVS := ["iphone", "se", "iphone_max", "iphone17", "mini_p", "pro_p", "pro_half", "pro_third", "mini_half", "duo_folded", "duo_open"]


func _r(r: Rect2, o: Vector2) -> Array:
	return [snappedf(r.position.x + o.x, 0.1), snappedf(r.position.y + o.y, 0.1), snappedf(r.size.x, 0.1), snappedf(r.size.y, 0.1)]


func _initialize() -> void:
	TableScreen.still = true
	for dev in DEVS:
		for n in [2, 3, 4]:
			TableScreen.fake_device = dev
			var d: Dictionary = TableScreen.DEVICES[dev]
			var tall := int(round(1080.0 * d.h / d.w))
			var frame := Control.new()
			frame.size = Vector2(1080, tall)
			root.add_child(frame)
			var h = TableScreen.new()
			h.sins = ["wrath", "lust", "gluttony", "pride"].slice(0, n)
			h.seats = n
			h.size = Vector2(1080, tall)
			frame.add_child(h)
			await process_frame
			await process_frame
			h.btn["deal"].pressed.emit()
			await process_frame
			var f: Dictionary = h._frames()
			var o: Vector2 = Vector2(h.safe_l, h.safe_t) / h.pt_k
			var out := {"dev": dev, "n": n, "win": snappedf(f.win, 0.1), "roomy": f.roomy, "die": int(f.die), "score_pt": int(f.score_pt), "zones": {}, "seats": []}
			for k in ["bar", "seats", "table", "hint", "tokens", "bottom"]:
				out.zones[k] = _r(f[k], o)
			var tp: Vector2 = f.table.position
			for k in ["bar", "pot", "score", "total", "dice"]:
				out.zones["t_" + k] = _r(Rect2(tp + f["t_" + k].position, f["t_" + k].size), o)
			out.zones["card"] = _r(f.card, o)
			for i in n:
				var c: Dictionary = f.cols[i]
				out.seats.append([_r(c.window, o), _r(c.plate, o), _r(c.dice, o), _r(c.strip, o)])
			print("FRAMES ", JSON.stringify(out))
			frame.queue_free()
			await process_frame
	TableScreen.fake_device = ""
	quit(0)

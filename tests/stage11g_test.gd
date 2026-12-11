## Stage 11g: the seat row (option A) and even spacing on the felt (Ben's cards after 11f, in
## build/main_screen/MAIN_SCREEN_STAGES.md, "After 11f"). The felt's thirds are measured on the drawn pixels by
## tests/stage11d2b_room_test.gd; this file checks the frames and the seat row.
## godot --headless --path . --script res://tests/stage11g_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("stage11g_test", [
		test_seat_row,
	])


## The table's height before Stage 11g (docs/layout-v2.md at 888c1ef to caf161b): the seat row held two rows of rival
## dice, 129 under the windows. [2, 3, 4 players].
const TABLE_BEFORE := {"iphone": [271.2, 271.2, 271.9], "iphone17": [271.2, 271.2, 273.5], "iphone_max": [271.2, 271.2, 281.3]}
const WIN_BEFORE := {"iphone": [108.7, 108.7, 108.0], "iphone17": [110.4, 110.4, 108.0], "iphone_max": [118.1, 118.1, 108.0]}


## Step 1 (Ben's card "A (Rec.)"): "rival dice in one row, no reserved second row; the table takes the 27 pt. The strip,
## the art and Spark's 44 pt tap stay". On the supported phones at 2, 3 and 4 players: under each window the plate (22),
## one row of rival dice (24) and the strip (44), 4 apart; the windows as before; the table 27 taller than before.
func test_seat_row() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 1, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			var f: Dictionary = h.lay
			var rows_ok := true
			for c in f.cols:
				var w: Rect2 = c.window
				var pl: Rect2 = c.plate
				var di: Rect2 = c.dice
				var st: Rect2 = c.strip
				if not (is_equal_approx(pl.size.y, 22.0) and is_equal_approx(di.size.y, 24.0) and is_equal_approx(st.size.y, 44.0)
						and is_equal_approx(pl.position.y, w.end.y + 4.0) and is_equal_approx(di.position.y, pl.end.y + 4.0)
						and is_equal_approx(st.position.y, di.end.y + 4.0) and is_equal_approx(st.end.y, c.column.end.y)):
					rows_ok = false
			check("11g %s %dp: plate 22, one dice row 24, strip 44, 4 apart, under every window" % [dev, n], rows_ok)
			var tb: float = TABLE_BEFORE[dev][n - 2]
			var wb: float = WIN_BEFORE[dev][n - 2]
			check("11g %s %dp: the windows as before (%.1f, before %.1f) and the table 27 taller (%.1f, before %.1f)" % [dev, n, f.win, wb, f.table.size.y, tb],
				absf(f.win - wb) < 0.06 and absf(f.table.size.y - (tb + 27.0)) < 0.06)
			# Spark's button keeps its 44 pt (Wrath out of turn: P3 is Wrath at 3 and 4 players; at 2 there is none)
			if n >= 3:
				await process_frame
				var sb: Rect2 = h.btn["spark_out"].get_global_rect() if can_tap("spark_out") else Rect2()
				var wr: Rect2 = Rect2(f.cols[2].strip.position * h.pt_k, f.cols[2].strip.size * h.pt_k)
				check("11g %s %dp: Spark's button is up, 44 pt tall (%.1f) in Wrath's strip" % [dev, n, sb.size.y / h.pt_k],
					sb.has_area() and sb.size.y / h.pt_k >= 44.0 - 0.05 and absf(sb.size.y - wr.size.y) < 1.0)
	TableScreen.fake_device = ""

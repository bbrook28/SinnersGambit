## Stage 12j scratch: rounded-rectangle counts (shape_counts, the table review's measure) of the whole screen with each
## reading card up, iPhone, 4 players. godot --headless --path . --script res://scratch/stage12j/boxes_probe.gd -- only=probe
extends "res://tests/table_stage12j_test.gd"


func probe() -> void:
	TableScreen.fake_device = "iphone"
	await table_at("iphone", 0, [4, 5, 1, 6, 2])
	tap("roll")
	tap("buy")
	var out := []
	var page: Dictionary = h.shape_counts(h)
	out.append("turn page %d (view_root %d)" % [page.rounded_rects, count_rects()])
	for c in [["seat card", "sin1", "seat_close", "seat_card"], ["Sin card", "seat_sin", "close", "sin_card"], ["ledger card", "ledger_open", "", "ledger_card"], ["log from the ledger", "ledger_log", "close_log", "log_card"]]:
		if c[0] == "Sin card":
			tap("sin1")
		tap(c[1])
		await frames(1)
		var card: Control = h.get(c[3])
		var all: Dictionary = h.shape_counts(h)
		var own: Dictionary = h.shape_counts(card)
		out.append("%s: screen %d, the card's own %d" % [c[0], all.rounded_rects, own.rounded_rects])
		if c[2] != "":
			tap(c[2])
	tap("ledger_close")
	print("BOXES " + " | ".join(out))
	TableScreen.fake_device = ""

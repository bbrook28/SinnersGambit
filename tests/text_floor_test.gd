## Sizes that hold in the phone's own points on short, narrow and wide screens (Ben's cards of the fit plan,
## docs/RECEIPTS.md "#55": "Make it 44 pt (Recommended)", "Raise to minimums (Recommended)", "Find cause, fix in step 5
## (Recommended)"): the practice card's Skip pill 44 pt, and the text drawn after the page itself (FREE ATTACKS, the
## awakening's card) at 13 and 16 pt or more, with at most 5 sizes on the page (type_problems); and the awakening card's size.
## godot --headless --path . --script res://tests/text_floor_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const SIZES := ["iphone", "mini_half", "duo_folded", "duo_open", "ipad"]


func _initialize() -> void:
	await run("text_floor_test", [test_skip_height, test_free_head_text, test_awaken_text, test_awaken_size])


func test_skip_height() -> void:
	for d in SIZES:
		TableScreen.fake_device = d
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(d))
		h.start_practice()
		for n in 200:
			if can_tap("practice_skip"):
				break
			await process_frame
		await frames()
		if not can_tap("practice_skip"):
			check("Skip %s: the practice card is up" % d, false)
			continue
		var sz: Vector2 = h.btn.practice_skip.size / h.pt_k * float(h.lay.zoom)
		check("Skip %s: %.1f x %.1f pt (44 or more each way)" % [d, sz.x, sz.y], sz.x >= 43.99 and sz.y >= 43.99)
		h.end_practice()
	TableScreen.fake_device = ""


func test_free_head_text() -> void:
	for d in SIZES:
		TableScreen.fake_device = d
		await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(d))
		h.s.seats[0].points = 350   # the roll brings them within 150 of the leader (at 700 the heading no longer stands: 2027-01-01)
		h.s.seats[1].points = 650
		h._refresh()
		tap("ready")
		tap("roll")
		await frames()
		var up: bool = free_heads().any(func(c): return c.is_visible_in_tree())
		var bad := type_problems()
		check("FREE ATTACKS %s: up (%s), text sizes %s" % [d, str(up), str(bad)], up and bad.is_empty())
	TableScreen.fake_device = ""


func test_awaken_text() -> void:
	var was: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {"abilities_round": 2}
	for d in SIZES:
		await table_at(d, 0, [4, 5, 1], ["gluttony", "lust", "wrath", "pride"], func(): h.s.round_number = 2)
		await frames()
		var up: bool = h.awaken_card != null and is_instance_valid(h.awaken_card) and h.awaken_card.is_visible_in_tree()
		var bad := type_problems()
		check("awakening card %s: up (%s), text sizes %s" % [d, str(up), str(bad)], up and bad.is_empty())
	TableScreen.rules_over = was
	TableScreen.fake_device = ""


## The awakening's card at every size, all seven Sins (Ben's cards, 2026-12-22: "iPhone proportions (Recommended)", "Right
## size (Recommended)"): never wider than on the iPhone but on the folded Duo, whose cards meet the table's edges; as tall
## as its words; its words inside its frame; the score board gone while it is up and back after Continue.
func test_awaken_size() -> void:
	var was: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {"abilities_round": 2}
	for d in TableScreen.DEVICES:
		var bad: Array = []
		var said := ""
		for sin in ["gluttony", "lust", "wrath", "pride", "greed", "envy", "sloth"]:
			var others: Array = ["gluttony", "lust", "wrath", "pride"].filter(func(x): return x != sin).slice(0, 3)
			await table_at(d, 0, [4, 5, 1], [sin] + others, func(): h.s.round_number = 2)
			await frames()
			if h.awaken_card == null or not is_instance_valid(h.awaken_card) or not h.awaken_card.is_visible_in_tree():
				bad.append("%s: no card" % sin)
				continue
			var c: Rect2 = h.awaken_card.get_global_rect()
			var sz: Vector2 = c.size / h.pt_k
			if sin == "gluttony":
				said = "%.0f x %.0f" % [sz.x, sz.y]
			var most: float = h.lay.table.size.x if h.lay.short_wide else minf(349.0, h.lay.table.size.x - 12.0)
			if h.lay.side_col:   # #80: sideways the card is in the controls' column, where there is one
				most = minf(349.0, h.lay.hint.size.x)
			if absf(sz.x - most) > 0.5:
				bad.append("%s: %.1f pt wide, not %.1f" % [sin, sz.x, most])
			var words: Control = h.awaken_card.get_child(0)
			var over: float = (words.size.y - words.get_combined_minimum_size().y) / h.pt_k
			if over > 0.5:
				bad.append("%s: %.1f pt taller than its words" % [sin, over])
			var inner: Rect2 = c.grow(-Kit.panel_metal(c.size, h.pt_k))
			for l in h.awaken_card.find_children("*", "Label", true, false):
				if not inner.encloses(l.get_global_rect()):
					bad.append("%s: '%s' over the frame" % [sin, l.text])
			if h.score_bar.modulate.a > 0.0:
				bad.append("%s: the score board shows" % sin)
			tap("awaken_ok")
			await frames()
			if h.awaken_state != "done" or not h.score_bar.is_visible_in_tree() or h.score_bar.modulate.a < 1.0:
				bad.append("%s: the score board is not back (%s)" % [sin, h.awaken_state])
		check("awakening card %s, seven Sins: %s layout pt, %s" % [d, said, str(bad.slice(0, 4))], bad.is_empty())
	TableScreen.rules_over = was
	TableScreen.fake_device = ""

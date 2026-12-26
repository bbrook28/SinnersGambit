## The leader's plate shows its whole P1 to P4 beside every score from 1000 to 1995, on every screen (Ben, 2026-12-26,
## card "Close the gaps (Recommended)"; before, the folded Duo held sideways showed "P" for "P2").
## godot --headless --path . --script res://tests/plate_name_test.gd
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("plate_name_test", [test_whole_everywhere])
	TableScreen.fake_device = ""


## The widest score of 1000 to 1995 in the plate's own type.
func widest() -> int:
	var was: bool = h.pt_on
	h.pt_on = true
	var best := 1000
	for v in range(1000, 2000, 5):
		if h._cinzel_w(str(v), 13) > h._cinzel_w(str(best), 13):
			best = v
	h.pt_on = was
	return best


func test_whole_everywhere() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		var score := widest()
		for lead in 4:
			await table_at(dev, 0 if lead > 0 else 1, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func():
				h.s.seats[lead].points = score)
			await frames(2)
			var plate: PanelContainer = h.panels[lead].plate
			var nr: HBoxContainer = plate.get_child(0)
			var who: HBoxContainer = nr.get_child(0)
			var name_l: Label = who.get_child(who.get_child_count() - 1)
			var sb: StyleBox = plate.get_theme_stylebox("panel")
			var left: float = plate.size.x - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT) - nr.get_combined_minimum_size().x
			var inside: bool = h.lay.cols[lead].plate.size.x * h.pt_k + 0.5 >= plate.size.x
			check("%s: the leader’s plate says P%d whole beside %d (‘%s’; gaps %d and %d px, inset %d, %.1f px left)" % [dev, lead + 1, score, name_l.text,
				nr.get_theme_constant("separation"), who.get_theme_constant("separation"), sb.get_margin(SIDE_LEFT), left],
				bool(plate.get_meta("leader")) and name_l.text in ["P%d" % (lead + 1), "PLAYER %d" % (lead + 1)] and name_l.size.x >= name_l.get_theme_font("font").get_string_size(name_l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_l.get_theme_font_size("font_size")).x and left >= -0.5 and inside)

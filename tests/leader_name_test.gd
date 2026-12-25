## #112: the four player colors stay, one per seat whatever the Sin (Ben, 2026-12-25: "Seen and approved"), and the
## leader's P1 to P4 keeps its player's color, while the crown, the score and the rim stay silver (Ben's card "Player's
## color (Recommended)").
## godot --headless --path . --script res://tests/leader_name_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

## The colors Ben approved, written out here so a change in ui/kit.gd is noticed: P1 rose, P2 blue, P3 green, P4 purple.
const SEAT := ["f08ba4", "7fb5db", "34c771", "bb94ff"]
const SILVER := "c9cfdb"
const SINS := ["pride", "sloth", "gluttony", "lust"]


func _initialize() -> void:
	await run("leader_name_test", [test_leader, test_leader_in_purgatory])


func hx(c: Color) -> String:
	return c.to_html(false)


## The plate of the leader, seat lead, on another player's turn: "" when its name is in the player's color and its crown,
## score and rim are silver, else what is wrong.
func wrong(lead: int) -> String:
	var plate: Control = h.panels[lead].plate
	if not plate.get_meta("leader"):
		return "P%d does not lead" % (lead + 1)
	var name_l: Label = plate.find_children("*", "Label", true, false).filter(func(l): return l.text == "P%d" % (lead + 1))[0]
	var crowns: Array = plate.find_children("*", "Control", true, false).filter(func(n): return not n is Label and "color" in n)   # the crown is the plate's one drawn shape with a color
	var got := {"name": hx(name_l.get_theme_color("font_color")), "score": hx(plate.get_meta("points").get_theme_color("font_color")),
		"rim": hx(plate.get_theme_stylebox("panel").rim_tone), "crown": hx(crowns[0].color) if crowns.size() == 1 else "none"}
	return "" if got == {"name": SEAT[lead], "score": SILVER, "rim": SILVER, "crown": SILVER} else str(got)


func test_leader() -> void:
	for lead in 4:
		await table_at("iphone", (lead + 1) % 4, [6, 5, 4], SINS, func(): Rules.add_points(h.s, lead, 300))
		await frames(2)
		check("the leader P%d: the name in its player's color, the crown, score and rim silver %s" % [lead + 1, wrong(lead)], wrong(lead) == "")


## The leader's plate is wood in Purgatory too, so its name keeps the plain color, not the lighter one for red plates.
func test_leader_in_purgatory() -> void:
	for lead in 4:
		await table_at("iphone", (lead + 1) % 4, [6, 5, 4], SINS, func():
			Rules.add_points(h.s, lead, 300)
			h.s.seats[lead].purgatory = true)
		await frames(2)
		check("the leader P%d in Purgatory: the same %s" % [lead + 1, wrong(lead)], wrong(lead) == "")

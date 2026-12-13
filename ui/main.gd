## The game's first screen: the main menu of step 1 (ui/table_screen.gd): 1 to 4 people, CPUs in the other seats.
## Dice poker (ui/dice_screen.gd) stays in the repo, unused.
extends Control

const TableScreen = preload("res://ui/table_screen.gd")


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var t := TableScreen.new()
	t.menu_first = true   # 0.27.0: the app opens on the main menu
	t.saves = true        # Stage 10b part 2: the match under way is saved (ui/match_save.gd)
	t.tips = true         # Stage 10e: the tips show, once a phone each
	t.people = 1          # Stage 13d2: setup opens at 1 person, CPUs in the other seats (solo is the main mode)
	t.people_default = 1
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(t)

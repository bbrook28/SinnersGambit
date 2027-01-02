## The fit check (tests/fit_check.gd says what it holds) at these sizes, in the normal run.
## godot --headless --path . --script res://tests/fit_phones_side_test.gd
extends "res://tests/fit_check.gd"


func own_sizes() -> Array:
	return ["iphone_side", "iphone_max_side", "duo_folded_side", "duo_open_side"]


func own_name() -> String:
	return "_phones_side"

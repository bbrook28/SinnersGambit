## The fit check (tests/fit_check.gd says what it holds) at these sizes, in the normal run.
## godot --headless --path . --script res://tests/fit_phones_test.gd
extends "res://tests/fit_check.gd"


func own_sizes() -> Array:
	return ["iphone", "iphone_max", "iphone17", "iphone15_max", "duo_folded", "duo_open"]


func own_name() -> String:
	return "_phones"

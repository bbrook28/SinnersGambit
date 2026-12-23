## The fit check (tests/fit_check.gd says what it holds) at these sizes, in the normal run.
## godot --headless --path . --script res://tests/fit_ipads_test.gd
extends "res://tests/fit_check.gd"


func own_sizes() -> Array:
	return ["ipad", "mini_p", "pro_p", "ipad_side", "mini_side", "pro_side"]


func own_name() -> String:
	return "_ipads"

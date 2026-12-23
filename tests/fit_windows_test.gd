## The fit check (tests/fit_check.gd says what it holds) at these sizes, in the normal run.
## godot --headless --path . --script res://tests/fit_windows_test.gd
extends "res://tests/fit_check.gd"


func own_sizes() -> Array:
	return ["pro_half", "pro_third", "mini_half", "win_square", "win_strip"]


func own_name() -> String:
	return "_windows"

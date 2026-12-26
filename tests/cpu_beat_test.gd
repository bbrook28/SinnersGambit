## #117: the slowest tests of cpu_screen_test.gd (their functions stay there): the Spark beat and the long matches, run from
## their own file so each stays under run_all.sh's time limit.
## godot --headless --path . --script res://tests/cpu_beat_test.gd [-- only=test_name]
extends "res://tests/cpu_screen_test.gd"


func _initialize() -> void:
	await run("cpu_beat_test", [
		test_three_cpu_turns,
		test_whole_match,
		test_beat_times_out,
		test_beat_slow_frames,
		test_beat_go_on,
		test_beat_arm,
		test_beat_after_tap,
		test_no_beat,
		test_never_wait,
		test_beat_hint_five_six,
		test_beat_hint_one_line,
	])

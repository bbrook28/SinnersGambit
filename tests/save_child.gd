## Run by tests/save_test.gd as its own process (not a test by itself): plays the start of a match on seeded dice with
## saving on, rolls on the third turn, sends the app-to-the-background notification, prints the match as it stands, and
## kills its own process with no cleanup (as iOS kills a backgrounded app).
## godot --headless --path . --script res://tests/save_child.gd -- path=user://<file>
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const MatchSave = preload("res://ui/match_save.gd")


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("path="):
			MatchSave.path = a.trim_prefix("path=")
	TableScreen.settings_path = "user://save_child_settings.cfg"
	var h = TableScreen.new()
	h.saves = true
	h.rng = RandomNumberGenerator.new()
	h.rng.seed = 7
	h.sins = ["wrath", "pride", "gluttony", "envy"]
	h.size = Vector2(1080, 2341)
	root.add_child(h)
	await process_frame
	await process_frame
	_tap(h, "deal")
	for i in 2:
		_tap(h, "ready")
		_tap(h, "roll")
		_tap(h, "pass")
	_tap(h, "ready")
	_tap(h, "roll")
	h._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	print("CHILD STATE " + JSON.stringify(h.s.to_plain()))
	print("CHILD LOG " + JSON.stringify(h.log.lines()))
	print("CHILD RNG " + str(h.rng.state))
	OS.kill(OS.get_process_id())


func _tap(h, key: String) -> void:
	if not h.btn.has(key) or h.btn[key].disabled:
		print("CHILD NO BUTTON " + key)
		return
	h.btn[key].pressed.emit()

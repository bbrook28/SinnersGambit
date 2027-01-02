## Trial (#177): a match with its own rules keeps them when it is reopened.
extends SceneTree
const TS = preload("res://ui/table_screen.gd")
const MS = preload("res://ui/match_save.gd")
const Config = preload("res://game/config.gd")
var fails := 0
func check(n: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + n)
	if not ok: fails += 1
func open():
	var h = TS.new()
	h.saves = true
	h.size = Vector2(1080, 1920)
	root.add_child(h)
	return h
func play(over: Dictionary):
	MS.clear()
	TS.rules_over = over
	var h = open()
	await process_frame
	h.new_match()
	h.dealt = true
	h.s.seats[0].points = 320
	h.save_now()
	var was: Dictionary = h.s.cfg.duplicate()
	h.free()
	TS.rules_over = {}
	h = open()
	await process_frame
	var ok: bool = h.continue_match()
	return [h, was, ok]
func _initialize() -> void:
	TS.settings_path = "user://save_rules_settings.cfg"
	MS.path = "user://save_rules_match.json"
	var r: Array = await play({"win": 1500, "danse_at": 1100, "last_place_every": 0} if Config.DEFAULTS.has("last_place_every") else {"win": 1500, "danse_at": 1100})
	check("a match to 1500 reopens as one to %d, Danse Macabre at %d" % [r[0].s.cfg.win, r[0].s.cfg.danse_at], r[2] and r[0].s.cfg.win == 1500 and r[0].s.cfg.danse_at == 1100)
	check("every rule as it was, and the points (%d)" % r[0].s.seats[0].points, r[0].s.cfg == r[1] and r[0].s.seats[0].points == 320)
	r[0].free()
	r = await play({})
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MS.path)) if FileAccess.file_exists(MS.path) else {}
	check("a normal match reopens with the normal rules, its file names none (%s)" % str(d.get("rules", "no entry")), r[2] and r[0].s.cfg.win == 1000 and r[0].s.cfg == r[1] and d.get("rules") == {})
	for bad in [{"win": "x"}, {"no_such_rule": 3}, [1]]:
		d["rules"] = bad
		MS.write_at(MS.path, d)
		check("a file with the rules %s is refused" % str(bad), MS.read(r[0]).is_empty())
	d.erase("rules")
	MS.write_at(MS.path, d)
	check("a file without rules still opens", not MS.read(r[0]).is_empty())
	r[0].free()
	MS.clear()
	print("save_rules_test: %d failure(s)" % fails)
	quit(1 if fails else 0)

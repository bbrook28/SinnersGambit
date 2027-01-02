## Loads every script (.gd) and scene (.tscn) in the project and fails on any parse or load error.
## Run it first: a script that fails to compile makes every screen that preloads it fall back silently
## (Ben, 2026-11-15: a parse error in ui/table_blockout.gd drew the title screen in every table fixture).
## godot --headless --path . --script res://tests/load_check.gd
extends SceneTree

const SKIP := ["res://.godot", "res://build", "res://android", "res://addons"]

var bad: Array = []
var count := 0


func _initialize() -> void:
	_walk("res://")
	_check_placeholders()
	if bad.is_empty():
		print("LOAD CHECK PASSED: %d scripts and scenes" % count)
		quit(0)
	else:
		printerr("LOAD CHECK FAILED: %d of %d: %s" % [bad.size(), count, ", ".join(bad)])
		quit(1)


func _walk(dir: String) -> void:
	for s in SKIP:
		if dir.trim_suffix("/") == s:
			return
	var d := DirAccess.open(dir)
	if d == null:
		return
	for sub in d.get_directories():
		if not sub.begins_with("."):
			_walk(dir.path_join(sub))
	for f in d.get_files():
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			_check(dir.path_join(f))


func _check(path: String) -> void:
	count += 1
	if path == get_script().resource_path:
		return  # itself: already running
	var r = ResourceLoader.load(path)
	if r == null:
		bad.append(path)
		return
	if r is Script and not r.can_instantiate():
		bad.append(path)
	elif r is PackedScene and not r.can_instantiate():
		bad.append(path)


## Table screen split (plan step 4, docs/RECEIPTS.md #41): the screen is a chain of files, ui/table/base.gd up to
## ui/table_screen.gd. A lower file may call a function of a higher one only through a placeholder in ui/table/hooks.gd,
## which reports an error if it ever runs. Each placeholder must be overridden in exactly one higher file of the chain,
## and hooks.gd must hold no static function (a static call would run the placeholder itself; assert is stripped from
## release builds). Functions are read from the source (a top-level "func name(" starts its line; nested classes'
## functions are indented), not from get_script_method_list(), which lists inherited functions too and an override
## twice, behavior the Godot docs do not promise. The chain itself comes from the scripts' extends links.
func _check_placeholders() -> void:
	var top := RegEx.create_from_string("^(static\\s+)?func\\s+(\\w+)\\s*\\(")
	var chain: Array = []   # ui/table_screen.gd first, base.gd last
	var sc: Script = load("res://ui/table_screen.gd")
	while sc != null:
		chain.append(sc.resource_path)
		sc = sc.get_base_script()
	var at: int = chain.find("res://ui/table/hooks.gd")
	if at < 0:
		bad.append("placeholder guard: ui/table/hooks.gd is not in ui/table_screen.gd's chain %s" % str(chain))
		return
	var placeholders: Array = []
	for line in FileAccess.get_file_as_string(chain[at]).split("\n"):
		var m := top.search(line)
		if m == null:
			continue
		if m.get_string(1) != "":
			bad.append("placeholder guard: static func %s in ui/table/hooks.gd" % m.get_string(2))
		else:
			placeholders.append(m.get_string(2))
	if placeholders.is_empty():
		bad.append("placeholder guard: no placeholder found in ui/table/hooks.gd (if all are gone, remove this guard)")
		return
	var defined := {}   # function name -> the higher files that define it
	for i in at:
		for line in FileAccess.get_file_as_string(chain[i]).split("\n"):
			var m := top.search(line)
			if m != null:
				defined.get_or_add(m.get_string(2), []).append(chain[i].get_file())
	var wrong := 0
	for p in placeholders:
		var by: Array = defined.get(p, [])
		if by.size() != 1:
			wrong += 1
			bad.append("placeholder guard: %s() in ui/table/hooks.gd is overridden %d times in the files above it %s (needs exactly 1)" % [p, by.size(), str(by)])
	if wrong == 0:
		print("placeholder guard: %d placeholders in ui/table/hooks.gd, each overridden once higher in the chain" % placeholders.size())

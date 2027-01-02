## Stage 12j copy of scratch/stage12j/clips.gd: clip=return starts on the main menu as the app does (menu_first), so
## Return is not the room's first showing (12i's clip started on the table, which replayed the entrance).
## Stage 12i scratch clips, in an iPhone-shaped view as tools/motion_clips.gd draws them (884 x 1920 of the window's 1080 x
## 1920, crop=442:960:49:0 after), 30 frames a second, silent.
##   godot --path . --fixed-fps 30 --write-movie build/main_screen/stage12j/clips/sheet.avi --script res://scratch/stage12j/clips.gd -- clip=sheet [reduce=1] [device=iphone_max]
## clip=sheet: the main menu, SETTINGS (the sheet rises), a held look, Done (it goes back down), SETTINGS again, Done.
## clip=return: a match mid-turn (rolled), Menu, Return to main menu (saved, no confirm), Play (Saved match), Continue
## match, the saved turn's pass page, I'm Player 1. Settings and the save go to their own user:// files.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Faces = preload("res://tools/motion_clips.gd").Faces
const Rules = preload("res://game/rules.gd")
const MS = preload("res://ui/match_save.gd")

var h
var vp: SubViewport


func _initialize() -> void:
	var clip := "sheet"
	var device := "iphone"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
		if a.begins_with("device="):
			device = a.substr(7)
	var reduce := OS.get_cmdline_user_args().has("reduce=1")
	TableScreen.fake_device = device
	var box := SubViewportContainer.new()
	box.stretch = true
	box.position = Vector2((1080.0 - 884.0) / 2.0, 0.0)
	box.size = Vector2(884.0, 1920.0)
	root.add_child(box)
	vp = SubViewport.new()
	vp.size = Vector2i(884, 1920)
	box.add_child(vp)
	TableScreen.settings_path = "user://s12j_clips_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	MS.path = "user://s12j_clips_save.json"
	MS.clear()
	var c := ConfigFile.new()
	c.set_value("practice", "offered", true)   # no practice offer card on Play
	if reduce:
		c.set_value("motion", "reduce", true)
	c.save(TableScreen.settings_path)
	h = TableScreen.new()
	h.rng = Faces.new([6, 5, 4])
	h.sins = ["wrath", "gluttony", "lust", "pride"]
	h.menu_first = true
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.size = Vector2(884.0, 1920.0)
	vp.add_child(h)
	await process_frame
	h.animate = true
	if h.safe_bars != null:
		h.safe_bars.visible = false
	print("clips: %s, reduce motion %s, device %s" % [clip, str(h.reduce_setting), device])
	if clip == "sheet":
		await hold(1.5)
		tap("settings")
		await hold(1.6)
		tap("settings_done")
		await hold(1.2)
		tap("settings")
		await hold(1.0)
		tap("settings_done")
		await hold(1.2)
	if clip == "return":
		h.saves = true
		await hold(2.5)   # the launch: the main menu's entrance
		tap("play")
		await hold(1.0)
		tap("deal")
		var pts := [830, 630, 610, 640]
		var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
		for i in 4:
			Rules.add_points(h.s, i, pts[i])
			h.s.seats[i].last_roll = rolls[i]
			h.s.seats[i].dice = 3
		h.s.round_number = 4
		h.s.turn_count = 12
		tap("ready")
		await hold(0.9)
		tap("roll")
		await hold(h.reveal_at + 1.6)
		tap("menu")
		await hold(1.0)
		tap("menu_main")
		print("clips: saved after Return: ", MS.exists())
		await hold(2.0)
		tap("play")
		await hold(1.5)
		tap("confirm_yes")
		await hold(3.0)
		tap("ready")
		await hold(2.0)
		print("clips: after Continue, view %s, seat %d to play, %d points, phase %s" % [str(h.view), h.s.turn, h.s.seats[h.s.turn].points, str(h.s.phase) if "phase" in h.s else "?"])
	MS.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	quit(0)


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("clips: no button " + key)


func hold(seconds: float) -> void:
	for i in int(round(seconds * 30.0)):
		await process_frame

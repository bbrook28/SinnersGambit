## The room's back-wall glass, before and after a lancet changes (Stage 8h: Gluttony's lancet): the main menu and the
## Sin pick (Gluttony in view) at the iPhone's and the iPhone Max's pixels, still, with a 1:1 crop of the arcade, drawn in
## an off-screen viewport. Needs a window (not --headless).
## godot --path . --audio-driver Dummy --script res://tools/glass_shots.gd -- out=build/main_screen/stage8h/glass/after
##   -> <out>/<device>_menu.png, <device>_pick.png and their *_arcade.png crops (the top 44% of the screen: the windows)
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const PX := {"iphone": Vector2i(1179, 2556), "iphone_max": Vector2i(1320, 2868)}

var vp: SubViewport
var h
var out := "res://build/main_screen/stage8h/glass/after"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = "res://" + a.substr(4).trim_prefix("res://")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size = Vector2i(393, 852)
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	for device in PX:
		await _screen(device, true)
		await _shot("%s_menu" % device)
		await _screen(device, false)
		await _shot("%s_pick" % device)
	quit(0)


func _screen(device: String, menu: bool) -> void:
	if h != null:
		h.get_parent().queue_free()
		await process_frame
	TableScreen.still = true
	TableScreen.fake_device = device
	vp.size = PX[device]
	var frame := Control.new()
	frame.size = Vector2(PX[device])
	vp.add_child(frame)
	h = TableScreen.new()
	h.menu_first = menu
	h.sins = []
	frame.add_child(h)
	for i in 3:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false
	if not menu:
		h.seats = 4
		h.new_match()
		h._on_pick_sins()
		h.pick_sel = "gluttony"
		h._refresh()
	for i in 30:
		await process_frame


func _shot(name: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [out, name]))
	var crop := img.get_region(Rect2i(0, 0, img.get_width(), int(img.get_height() * 0.44)))
	crop.save_png(ProjectSettings.globalize_path("%s/%s_arcade.png" % [out, name]))
	print("shot ", name, " ", img.get_size())

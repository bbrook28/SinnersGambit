## Stage 13c: prints each rival seat's dice rect, pt_k and the dice positions, per device (device=NAME).
extends SceneTree
const TableScreen = preload("res://ui/table_screen.gd")
func _initialize() -> void:
	var device := "iphone"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			device = a.substr(7)
	TableScreen.fake_device = device
	TableScreen.still = true
	var full := Vector2(TableScreen.DEVICES[device].w * 3.0, TableScreen.DEVICES[device].h * 3.0)
	var box := SubViewportContainer.new()
	box.stretch = true
	box.size = full
	root.add_child(box)
	var vp := SubViewport.new()
	vp.size = Vector2i(full)
	box.add_child(vp)
	TableScreen.settings_path = "user://probe13c.cfg"
	var h = TableScreen.new()
	h.size = full
	h.sins = ["wrath", "pride", "gluttony", "envy"]
	vp.add_child(h)
	await process_frame
	await process_frame
	h.start_cpu_match([3])
	h.s.round_number = 3
	h.s.turn_count = 8
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	for k in 6:
		await process_frame
	print("device ", device, " pt_k ", h.pt_k)
	for i in 4:
		var c: Dictionary = h.lay.cols[i]
		var roll = h.panels[i].roll
		var out := []
		for d in roll.get_children():
			out.append([d.position, d.size])
		print(i, " dice pt ", c.dice, " roll px ", roll.size, " kids ", out)
	for i in 4:
		print(i, " strip ", h.lay.cols[i].strip, " column ", h.lay.cols[i].column, " panel ", h.lay.cols[i].panel)
	quit(0)

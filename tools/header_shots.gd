## Stage 7c step 4: the table's header block measured on screen (in tools/ since Stage 7e; the gaps NAME_INK_TOP,
## SCORE_INK and LINE_INK_TOP in ui/table_screen.gd come from it). The turn after a roll on one device; the
## picture as it is, then once more with each of the header's texts cleared (the name line, the score, its line, POT n),
## so tools/header_boxes.py finds each text's ink (the pixels that changed), not its line box.
## godot --path . --audio-driver Dummy --script res://tools/header_shots.gd -- device=iphone dir=main_screen/stage7c/header_before_iphone
extends "res://tools/table_shots.gd"


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.real_art = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("dir="):
			dir = a.substr(4)
		if a.begins_with("device="):
			all_device = a.substr(7)
	if all_device == "":
		all_device = "iphone"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	await _table([4, 5, 1])
	# the turn after a roll as tools/table_shots.gd draws it (Stage 7d): 740 before the roll, 4, 5, 1 scores +90 and the
	# die bought costs 50, so 780 by the game's own sums. Until Stage 7e it set 780 by hand after the roll.
	_points(0, 740)
	tap("ready")
	tap("roll")
	tap("buy")
	await _snap("full")
	var t: Control = h.table_node
	var parts := {"score": h.score_label, "line": h.text, "pot": h.pot_label}
	for c in t.get_children():
		if c is Label and c != h.score_label and c != h.text and c != h.banner:
			parts["name"] = c
	var info := {"device": all_device, "pt_k": h.pt_k, "roomy": h.lay.roomy, "rim_pt": h.RIM_PT if h.lay.roomy else h.RIM_TIGHT_PT, "parts": {}}
	var tr: Rect2 = t.get_global_rect()
	info.table = [tr.position.x, tr.position.y, tr.size.x, tr.size.y]
	var dr: Rect2 = h.tray.get_global_rect()
	info.dice = [dr.position.x, dr.position.y, dr.size.x, dr.size.y]
	var first: Control = h.tray.get_child(0)
	var fr: Rect2 = first.get_global_rect()
	info.die0 = [fr.position.x, fr.position.y, fr.size.x, fr.size.y]
	var pr: Rect2 = h.pot_chip.get_global_rect()
	info.pot_dish = [pr.position.x, pr.position.y, pr.size.x, pr.size.y]
	for k in parts:
		var l: Label = parts[k]
		var r: Rect2 = l.get_global_rect()
		info.parts[k] = {"text": l.text, "box": [r.position.x, r.position.y, r.size.x, r.size.y]}
		var was: Color = l.get_theme_color("font_color")
		var mat = l.material
		l.material = null
		l.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		var kids := []
		for ch in l.get_children():
			if ch is CanvasItem and ch.visible:
				kids.append(ch)
				ch.visible = false
		await _snap("no_" + k)
		l.add_theme_color_override("font_color", was)
		l.material = mat
		for ch in kids:
			ch.visible = true
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/%s/info.json" % dir), FileAccess.WRITE)
	f.store_string(JSON.stringify(info, "\t"))
	f.close()
	quit(1 if failed else 0)


func _snap(name: String) -> void:
	for i in 8:
		await process_frame
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://build/%s/%s.png" % [dir, name]))
	print("shot ", name)

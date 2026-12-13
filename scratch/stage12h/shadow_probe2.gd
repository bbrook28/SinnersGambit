extends "res://tools/audit_shots.gd"
## Stage 12h: where the target card's title and its gilt shadow sit (c11's state on the iPhone).
func _initialize() -> void:
	TableScreen.still = true
	TableScreen.real_art = true
	TableScreen.rules_over = {}
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	await _mock(GLW, 2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	for i in 6:
		await process_frame
	for c in h.find_children("*", "Label", true, false):
		if c.text.begins_with("VENGEFUL") or c.text == "50 POINTS":
			print("P ", c.name, " gs=", c.has_meta("gilt_shadow"), " rect ", c.get_global_rect(), " size ", c.size, " min ", c.get_combined_minimum_size(), " lines ", c.get_line_count(), " aw ", c.autowrap_mode, " va ", c.vertical_alignment, " vis ", c.is_visible_in_tree(), " parent ", c.get_parent().name, " ", c.get_parent().get_class())
	quit(0)

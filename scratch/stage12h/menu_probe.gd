extends "res://tests/table_base.gd"
func _initialize() -> void:
	await screen([4, 5, 1])
	tap("ready")
	tap("menu")
	await process_frame
	for k in ["menu_rules", "menu_restart", "menu_main", "menu_close", "menu_tips", "menu_motion"]:
		print(k, " ", h.btn[k].get_global_rect(), " ", h.btn[k].size.y / h.pt_k, " vis ", can_tap(k))
	var div: Array = h.game_menu.find_children("*", "TextureRect", true, false).filter(func(c): return c.has_meta("menu_divider"))
	print("div ", div.map(func(d): return d.get_global_rect()))
	print("acts ", acts(), " ", h.btn.keys().filter(func(k): return can_tap(k)))
	quit()

## Stage 12g: the ink span of the bar's words from the glyphs' outlines, all points against on-curve points only.
extends SceneTree
func _initialize() -> void:
	var h = load("res://ui/table_screen.gd").new()
	root.add_child(h)
	await process_frame
	var f: Font = h.cinzel_bold
	var ts := TextServerManager.get_primary_interface()
	for txt in ["POINTS", "POT", "TOTAL", "THIS TURN", "830", "+90"]:
		var tl := TextLine.new()
		tl.add_string(txt, f, 44)
		var pen := 0.0
		var a := Vector2(INF, -INF)
		var o := Vector2(INF, -INF)
		var tags := {}
		for g in ts.shaped_text_get_glyphs(tl.get_rid()):
			var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
			for q in c.get("points", PackedVector3Array()):
				var x: float = pen + q.x
				a = Vector2(minf(a.x, x), maxf(a.y, x))
				tags[int(q.z)] = true
				if int(q.z) == 1:
					o = Vector2(minf(o.x, x), maxf(o.y, x))
			pen += float(g.advance)
		print("%s adv %.2f all [%.2f %.2f] on-curve [%.2f %.2f] tags %s" % [txt, pen, a.x, a.y, o.x, o.y, tags.keys()])
	quit()

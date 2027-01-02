p='ui/table_screen.gd'
s=open(p,encoding='utf-8').read()
def rep(a,b,n=1):
    global s
    assert s.count(a)==n,(a,s.count(a))
    s=s.replace(a,b)
rep('''	var roll := HFlowContainer.new()
	roll.alignment = FlowContainer.ALIGNMENT_CENTER
	roll.add_theme_constant_override("h_separation", px(3))
	roll.add_theme_constant_override("v_separation", px(3))
	roll.set_anchors_preset(Control.PRESET_FULL_RECT)''','''	# Stage 13c: one row by construction (an HBox, not a flow that wraps), its dice and gaps floored to pixels (rival_px):
	# rival_shown counts the places in points, and dice rounded up one by one made the row wider than its tray on the
	# Max (3.36 px a point: 3 x 81 + 2 x 10 = 263 px in 262.8), so the flow put the third die under the tray
	var roll := HBoxContainer.new()
	roll.alignment = BoxContainer.ALIGNMENT_CENTER
	roll.add_theme_constant_override("separation", rival_px(RIVAL_GAP))
	roll.set_anchors_preset(Control.PRESET_FULL_RECT)''')
rep('''		var pd := _rival_die(i, faces, j, rolled_in, RIVAL_D)''','''		var pd := _rival_die(i, faces, j, rolled_in, RIVAL_D, rival_px(RIVAL_D))''')
rep('''		var bd := _rival_die(i, faces, j, rolled_in, RIVAL_D)''','''		var bd := _rival_die(i, faces, j, rolled_in, RIVAL_D, rival_px(RIVAL_D))''')
rep('''	for k in special_shown - borrowed_shown:
		var wd := _die(-1, px(RIVAL_D), "")''','''	for k in special_shown - borrowed_shown:
		var wd := _die(-1, rival_px(RIVAL_D), "")''')
rep('''	if shown < n_all:
		roll.add_child(_more_tag(n_all - shown))
''','''	if shown < n_all:
		roll.add_child(_more_tag(n_all - shown))
	var row_px: float = roll.get_combined_minimum_size().x
	if row_px > c.dice.size.x * pt_k + 0.01:
		push_error("seat %d: its row of dice is %.1f px in a %.1f px tray" % [i, row_px, c.dice.size.x * pt_k])
''')
rep('''func _rival_die(i: int, faces: Array, j: int, rolled_in: int, dpt: float) -> Control:
	var dd := _die(faces[j], px(dpt))''','''func _rival_die(i: int, faces: Array, j: int, rolled_in: int, dpt: float, dpx := -1) -> Control:
	var dd := _die(faces[j], dpx if dpx > 0 else px(dpt))''')
rep('''## The "+N" tag that ends a crowded seat row (Stage 11g)''','''## A length in the seat row's dice (Stage 13c), floored to pixels, so a row rival_shown fits in points fits in pixels.
func rival_px(n: float) -> int:
	return int(floor(n * pt_k + 0.001))


## The "+N" tag that ends a crowded seat row (Stage 11g)''')
rep('''	l.custom_minimum_size = Vector2(0, px(RIVAL_D))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_meta("more", n)''','''	l.custom_minimum_size = Vector2(0, rival_px(RIVAL_D))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_meta("more", n)''')
rep('''## Who is playing a CPU's turn, as the practice's turn_words says it: "Wrath is playing".
func cpu_words(i: int) -> String:
	return "%s is playing" % sin_name(i)''','''## Who is playing a CPU's turn, under its portrait: the Sin's name, "Gluttony" (Stage 13c). Until 13c it was "Wrath is
## playing", which took two lines: the strip is 84.25 pt and "<Sin> is playing" in Garamond 16 is 88.6 (Lust) to 118.2
## (Gluttony); the Sin's name alone is at most 57.7 (Gluttony). Ben's card after 13b asked for one line.
func cpu_words(i: int) -> String:
	return sin_name(i)''')
rep('''				who_n.append(seat_name(i))
		parts.append("%s: %s." % [pair[1], _and_list(who_n)])''','''				who_n.append(name_to(i))   # Stage 13c: "you" for the one person at a CPU table
		parts.append("%s: %s." % [pair[1], _and_list(who_n)])''')
rep('''		var nl := _cinzel_label("%s · %s" % [seat_tag(i), sin_name(i).to_upper()], 16, SEAT_COLORS[i], true)''','''		var nl := _cinzel_label("%s · %s" % ["YOU" if i == lone_human() else seat_tag(i), sin_name(i).to_upper()], 16, SEAT_COLORS[i], true)   # Stage 13c''')
rep('''const LEAVE := "The match so far ends here. Its log stays under Last match until''','''const LEAVE := "The match so far ends here. Its log stays under Last\\u00a0match until''')
open(p,'w',encoding='utf-8').write(s)
print("ok")

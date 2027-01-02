## The match screen with larger text (Ben's cards "Yes, fix the crown (Recommended)" and "Use the cross-fade (Recommended)",
## 2027-01-01) and the looks he picked after them the same day: the leader's silver outline is round their window and follows
## the lead; the sign at the top opens the menu; the row of buttons has one size of words; a computer's turn shows no buttons,
## and a die it buys only forms in its slot. Where everything stands: tests/spacing_lock_test.gd. A person's bought die: tests/table_stage7_8_test.gd. The cross-fade: tests/page_change_test.gd.
## godot --headless --path . --script res://tests/larger_match_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("larger_match_test", [test_leader_place, test_leader_frame_is_plain, test_leader_moments, test_leader_follows, test_sign_opens_menu, test_row_one_size, test_purgatory_lines, test_cpu_buy])
	TableScreen.fake_device = ""


## The seats whose window has the leader's silver outline.
func _led() -> Array:
	return range(h.panels.size()).filter(func(i): return _outlines(h.panels[i].window) > 0)


func _outline_of(i: int) -> Control:
	return h.panels[i].window.find_children("*", "Control", true, false).filter(func(c): return c is TableScreen._LeaderArch and not c.is_queued_for_deletion())[0]


## Every screen, every seat in the lead: the silver frame is round that window alone, its picture's window lies exactly on
## it, and it stays clear of the screen's wooden border.
func test_leader_place() -> void:
	for dev in TableScreen.DEVICES:
		for lead in 4:
			await table_at(dev, 0, [4, 5, 6], ["wrath", "pride", "gluttony", "envy"], func(): Rules.add_points(h.s, lead, 950 - h.s.seats[lead].points - 300))
			for i in 4:
				if i != lead and h.s.seats[i].points >= h.s.seats[lead].points:
					h.s.seats[i].points = h.s.seats[lead].points - 30
			h._refresh()
			await frames(3)
			var tag := "%s, seat %d leads" % [dev, lead + 1]
			if _led() != [lead]:
				check("%s: the frame is on that window alone (%s)" % [tag, str(_led())], false)
				continue
			var o: Control = _outline_of(lead)
			var bad := []
			var w: Rect2 = h.panels[lead].window.get_global_rect()
			if not o.get_global_rect().is_equal_approx(w):
				bad.append("not round its window")
			var d: Rect2 = o.drawn()
			var f: Vector2 = d.size / o.PIC.get_size()
			if not Rect2(d.position + o.PIC_WINDOW.position * f, o.PIC_WINDOW.size * f).is_equal_approx(Rect2(Vector2.ZERO, o.size)):
				bad.append("the picture's window is not on the window")
			if absf(f.x / f.y - 1.0) > 0.01:
				bad.append("stretched by %.1f%%" % [absf(f.x / f.y - 1.0) * 100.0])
			var scr: Rect2 = h.page.get_child(0).get_global_rect()
			var wood: float = _border_wide()
			if minf(minf(w.position.x - scr.position.x, scr.end.x - w.end.x), w.position.y - scr.position.y) < wood - 0.5:
				bad.append("the frame is in the wooden border")
			check("%s: the silver frame is round that window alone and clear of the border (%s)" % [tag, ", ".join(bad)], bad.is_empty())


## The frame is the plain thin one Ben picked (his cards "Remove the fleur de lis, they look bad" and "Build and commit",
## 2027-01-01): bright silver, the same left and right, an unbroken band along the whole window's edge, and nothing further
## in, so no ornament and nothing over the face.
func test_leader_frame_is_plain() -> void:
	await table_at("iphone", 0, [4, 5, 6], ["wrath", "pride", "gluttony", "envy"], func(): Rules.add_points(h.s, 1, -130))
	var o: Control = _outline_of(1)
	var im: Image = o.PIC.get_image()
	var at: Rect2 = o.PIC_WINDOW
	var n := 0
	var light := 0.0
	var off := 0
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if (c.a > 0.5) != (im.get_pixel(im.get_width() - 1 - x, y).a > 0.5):
				off += 1
			if c.a > 0.5:
				n += 1
				light += c.get_luminance()
	check("the frame is bright silver (%.2f on average, 0.5 or more)" % [light / n], light / n >= 0.5)
	check("the frame is the same left and right (%d of %d pixels differ)" % [off, n], off < n * 0.005)
	# along the window's own outline: the band's middle is solid, and there is nothing 7 points in or 2 points out (of 78)
	var a := TableScreen._Arch.new()
	a.size = at.size
	var u: float = at.size.x / o.AT_W
	var share := {}
	for inset in [2.2, 7.0, -2.0]:
		var pts: PackedVector2Array = a.arch(inset * u)
		pts.append(pts[0])
		var seen := 0
		var all := 0
		for i in pts.size() - 1:
			for t in 20:
				var q: Vector2 = at.position + pts[i].lerp(pts[i + 1], t / 20.0)
				all += 1
				if Rect2(Vector2.ZERO, Vector2(im.get_size())).has_point(q):
					seen += int(im.get_pixelv(Vector2i(q)).a > 0.5)
		share[inset] = seen / float(all)
	a.free()
	check("the band is unbroken along the window's edge (%.3f of it solid)" % share[2.2], share[2.2] > 0.995)
	check("nothing reaches further in or out: no ornaments (%.3f, %.3f)" % [share[7.0], share[-2.0]], share[7.0] == 0.0 and share[-2.0] == 0.0)


## How wide the screen's wooden border is drawn, pixels (turn_board.gd hands it to the page's shader).
func _border_wide() -> float:
	return h.page.get_child(0).material.get_shader_parameter("curtain_px").x


## A finger's tap: whatever is on top there gets it.
func _tap_at(at: Vector2) -> void:
	touch(at, true)
	await frames(1)
	touch(at, false)
	await frames(1)


## The silver gives way to a target's color inside it, and is gone in Danse Macabre, where the roses say who leads (Ben's card
## "A. Roses only (Recommended)").
func test_leader_moments() -> void:
	await table_at("iphone", 0, [4, 5, 6], ["wrath", "pride", "gluttony", "envy"], func(): Rules.add_points(h.s, 1, -130))
	check("the leader's outline knows the window's own edge, whose color it draws inside itself", _led() == [1] and _outline_of(1).edge_of == h.panels[1].window.get_meta("edge"))
	h.s.danse = true
	h.s.danse_turns = [1, 1, 1, 1]
	h._refresh()
	check("Danse Macabre: no silver outline and no silver light (%s)" % str(_led()), _led().is_empty() and h.panels[1].window.get_children().all(func(c): return not c.has_meta("leader_mark") or c.is_queued_for_deletion()))


## The sign at the top is the Menu (Ben's cards "C but make sure it's visible" and "Build and commit (Recommended)"): on every
## screen, in both looks, its three lines are on the sign at its right end, clear of its words; a real tap at the sign's
## middle, at its left end, and on the lines opens the menu; and the big button has its row to itself.
func test_sign_opens_menu() -> void:
	for dev in TableScreen.DEVICES:
		for danse in [false, true]:
			await table_at(dev, 0, [4, 5, 6], ["wrath", "pride", "gluttony", "envy"], func(): Rules.add_points(h.s, 1, 210 if danse else -230))   # 1040, or under 700
			if danse:
				h.s.danse = true
				h.s.danse_turns = [1, 1, 1, 1]
				h._refresh()
			await frames(3)
			var bad := []
			var sign: Control = h.final_box if danse else h.round_plaque
			var b: Rect2 = h.help_btn.get_global_rect()
			var r: Rect2 = sign.get_global_rect()
			if not sign.is_visible_in_tree() or not b.grow(1.0).encloses(r) or b.size.y < 44.0 * h.pt_k - 0.5:
				bad.append("the button %s, the sign %s" % [b, r])
			print("    %s: the button is %.1f points tall, %.1f of the device's own" % [dev, b.size.y / h.pt_k, b.size.y / h.real_k])
			if not h.get_global_rect().grow(0.5).encloses(b):
				bad.append("off the page")
			var lines: Array = h.help_btn.get_children().filter(func(c): return c is TableScreen._MenuLines)
			var lr: Rect2 = lines[0].get_global_rect() if lines.size() == 1 else Rect2()
			if lines.size() != 1 or not lines[0].is_visible_in_tree() or not r.grow(1.0).encloses(Rect2(lr.position.x, r.position.y, lr.size.x, r.size.y)):
				bad.append("its lines %s" % lr)
			# at the sign's right end; at the red bar's left end where a camera is in the top right corner (the folded Duo upright)
			var left: bool = danse and h.corner_r > 0.0
			if absf((lr.position.x - r.position.x) if left else (r.end.x - lr.end.x)) > 1.5 * h.pt_k:
				bad.append("its lines %s are not at the %s end of %s" % [lr, "left" if left else "right", r])
			var room := Vector2(lr.end.x, r.end.x - 4.0 * h.pt_k) if left else Vector2(r.position.x + 4.0 * h.pt_k, lr.position.x)
			for l in [h.final_label, h.final_beat] if danse else [h.header]:
				var words: Rect2 = l.get_global_rect()
				if not danse:
					var wide: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
					words = Rect2(words.get_center().x - wide / 2.0, words.position.y, wide, words.size.y)
				if l.text != "" and (words.end.x > room.y + 0.5 or words.position.x < room.x - 0.5):
					bad.append("‘%s’ %.1f to %.1f, its room %.1f to %.1f" % [l.text, words.position.x, words.end.x, room.x, room.y])
			for c in [h.table_node, h.title, h.panels[0].window, h.panels[1].window, h.panels[2].window, h.panels[3].window]:
				if b.intersects(c.get_global_rect()):
					bad.append("the button is over %s" % c.name)
			for at in [r.get_center(), Vector2(r.position.x + 6.0 * h.pt_k, r.get_center().y), lr.get_center()]:
				await _tap_at(at)
				await frames(1)
				if not h.game_menu.visible:
					bad.append("a tap at %s opens nothing" % at)
				else:
					tap("menu_close")
				await frames(1)
			var row: float = h.lay.bottom.size.x
			if absf(row - (h.lay.tokens.size.x)) > 0.6:
				bad.append("the big button is %.1f wide, its row %.1f" % [row, h.lay.tokens.size.x])
			check("%s%s: the sign opens the menu (%s)" % [dev, ", Danse Macabre" if danse else "", ", ".join(bad)], bad.is_empty())


## The ability row's words are one size, on every screen and for every Sin (Ben's card "All the same size (Recommended)").
func test_row_one_size() -> void:
	for dev in TableScreen.DEVICES:
		var bad := []
		for sin in ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]:
			var others: Array = ["wrath", "greed", "lust", "envy"].filter(func(x): return x != sin).slice(0, 3)
			await table_at(dev, 0, [6, 5, 4], [sin] + others)
			await frames(1)
			var sizes := {}
			for l in h.token_row.find_children("*", "Label", true, false):
				sizes[l.get_theme_font_size("font_size")] = l.text
			if sizes.size() != 1:
				bad.append("%s %s" % [sin, str(sizes)])
		check("%s: one size of words on the row of buttons (%s)" % [dev, ", ".join(bad)], bad.is_empty())


## The Purgatory message breaks after its first sentence wherever that is two lines (Ben's card "Sentence per line
## (Recommended)").
func test_purgatory_lines() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [1, 2, 3], ["gluttony", "lust", "wrath", "pride"], func(): Rules.add_points(h.s, 1, -230))   # under 700: no price of Danse Macabre
		tap("roll")
		await frames(2)
		h._hint_plain()   # measured as the message was when it was broken or not
		var two: bool = h.hint_lines(h.PURG_FELL.replace("Purgatory. ", "Purgatory.\n")) <= 2
		check("%s: ‘%s’ (%d lines)" % [dev, h.title.text.c_escape(), h.title.get_line_count()], h.title.text.begins_with("You’re in Purgatory.\n" if two else "You’re in Purgatory. ") and h.title.get_line_count() <= 2)


## A roll that takes the lead: the outline goes over as the score lands, not at the tap.
func test_leader_follows() -> void:
	await screen([6, 5, 4])
	h.s.seats[0].points = 300
	h.s.seats[1].points = 330
	tap("ready")
	h.animate = true
	h._refresh()
	tap("roll")
	await _game_step(0.1)
	check("the dice still in the air: the outline stays with Player 2 (%s, %d points)" % [str(_led()), h.s.seats[0].points], h.s.seats[0].points == 450 and _led() == [1])
	await _game_wait(4.0)
	check("the score is in: Player 1 has it alone (%s)" % str(_led()), _led() == [0])
	h.s.seats[1].points = 450
	h._refresh()
	check("a tie: nobody does (%s)" % str(_led()), _led().is_empty())


## A computer's turn shows no buttons, so the die it buys burns away nowhere: it forms in its slot.
func test_cpu_buy() -> void:
	await screen([6, 5, 4])
	h.s.seats[0].points = 300
	tap("ready")
	tap("roll")
	h.s.seats[0].cpu = true
	h.animate = true
	h._refresh()
	check("no buttons on a computer's turn", not h.token_row.is_visible_in_tree() and h._pot_token() == null)
	var dice: int = h.s.supply
	h._on_buy()
	await _game_wait(2.0 / 60.0)
	check("it buys: nothing burns (%d)" % h.embers_now().size(), h.s.supply == dice - 1 and h.embers_now().is_empty())
	await _game_wait(h.REFORM_AT + 0.03)
	var forms: Array = h.embers_now().filter(func(c): return c.get_meta("ember", "") == "form")
	var slots: Array = h.tray.get_children().filter(func(c): return c.has_meta("bought"))
	check("... and the die forms in its slot (%d)" % forms.size(), forms.size() == 1 and slots.size() == 1 and ((forms[0].get_meta("box") as Rect2).position + forms[0].core.get_center()).distance_to(slots[0].get_global_rect().get_center()) < 1.5)

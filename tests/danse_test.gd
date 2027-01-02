## The final round's look, Danse Macabre (Ben's cards, 2026-12-26 to 2026-12-28): ui/table/final_look.gd says when it shows,
## ui/table/turn_board.gd draws it, tools/ashen_look.py makes its pictures.
## godot --headless --path . --script res://tests/danse_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const LOOK := "res://assets/art/look/"
const Sins = preload("res://game/sins.gd")
const SEATS := ["gluttony", "lust", "wrath", "pride"]


func _initialize() -> void:
	await run("danse_test", [test_art, test_kit_twins, test_contrast, test_states, test_devices, test_roses_clear, test_pass_page, test_roll_lands, test_leader_falls,
		test_crossing, test_dying, test_dying_cut, test_dying_still, test_dying_cpu, test_dying_words, test_last_player, test_overtaken_waits, test_other_pages, test_new_match, test_names])
	TableScreen.fake_device = ""


## A turn page at rest, with these scores (Player `seat` to play).
func _at(pts: Array, seat := 0, more := Callable(), dev := "iphone") -> void:
	await table_at(dev, seat, [6, 5, 4], SEATS, func():
		for i in 4:
			h.s.seats[i].points = pts[i]
		last_round()
		if more.is_valid():
			more.call())
	await frames(2)


## Motion on, on the page as it is, the turn already open for a while; a small picture stands in for the last frame.
func _moving() -> void:
	h.animate = true
	h.room_seen = range(h.s.seats.size())
	h._refresh()
	h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	await _game_step(3.0)


## What is wrong with the page for these leaders ([]: the everyday look), read off what is drawn.
## on: the dead room, which stands without a leader too, with everyone in Purgatory.
func _off(leads: Array, on := not leads.is_empty()) -> Array:
	var bad := []
	if h.look_on != on or h.look_lead != leads or Kit.Piece.ashen != on:
		bad.append("stored %s %s, pieces %s" % [h.look_on, h.look_lead, Kit.Piece.ashen])
	for c in h.find_children("background", "ColorRect", true, false):
		if c.is_visible_in_tree() and not c.is_queued_for_deletion():
			if c.material.get_shader_parameter("page") != (h.ASH_WALL_EDGE if on else h.WALL_EDGE):
				bad.append("the wall")
			if c.material.get_shader_parameter("curtain_left").resource_path.contains("ash_") != on:
				bad.append("the curtains")
	if h.view != "turn":
		return bad
	var fill: Control = h.table_node.get_node("surface_art")
	if fill.material.get_shader_parameter("felt_col") != (h.ASH_FELT if on else h.FELT_COL) or fill.material.get_shader_parameter("rose_left").resource_path.contains("ash_") != on:
		bad.append("the board")
	if h.table_node.get_node("felt_frame").self_modulate != (h.ASH_FRAME if on else h.FRAME_GOLD):
		bad.append("the frame")
	if h.look_lights.get_child_count() != leads.size() or h.look_roses.get_child_count() != leads.size():
		bad.append("%d lights, %d roses" % [h.look_lights.get_child_count(), h.look_roses.get_child_count()])
	for i in 4:
		var w: Control = h.panels[i].window
		if w.has_meta("gray") != (on and not leads.has(i)):
			bad.append("P%d gray %s" % [i + 1, w.has_meta("gray")])
		if w.has_meta("gray") and w.get_meta("art").visible:
			bad.append("P%d color under the gray" % (i + 1))
		var chained: bool = w.has_meta("held") and w.get_meta("held").get_child_count() == 1
		if chained != (on and h.s.seats[i].purgatory):
			bad.append("P%d chains %s" % [i + 1, chained])
		var over: Array = w.get_children().filter(func(c): return not c.has_meta("leader_mark") and not c.is_queued_for_deletion())   # the outline stands on the edge
		if over[-1] != w.get_meta("edge") and not over[-1].has_meta("spark_glow"):
			bad.append("P%d edge covered" % (i + 1))
		if leads.has(i):
			if not w.get_meta("art").visible:
				bad.append("P%d no color" % (i + 1))
			var want: Color = h.LEADER if i != h.s.turn else TableScreen.SEAT_COLORS[i]
			if w.get_meta("edge").edge != want:
				bad.append("P%d edge" % (i + 1))
	return bad


func _is(what: String, leads: Array) -> void:
	var bad := _off(leads)
	check("%s: %s%s" % [what, "the ashen look, led by %s" % str(leads.map(func(i): return "P%d" % (i + 1))) if not leads.is_empty() else "the everyday look", "" if bad.is_empty() else " (%s)" % ", ".join(bad)], bad.is_empty())


# ---- the pictures

func test_art() -> void:
	for f in ["ash_roses_left", "ash_roses_right", "ash_curtain_left", "ash_curtain_right", "rose_crown", "chains"]:
		var t: Texture2D = load(LOOK + f + ".png")
		check("%s is in the game, with smaller copies for a small window" % f, t != null and t.get_image().has_mipmaps())
	for k in [["ash_roses_left", "roses_left"], ["ash_roses_right", "roses_right"], ["ash_curtain_left", "curtain_left"], ["ash_curtain_right", "curtain_right"]]:
		check("%s is its everyday twin's size" % k[0], load(LOOK + k[0] + ".png").get_size() == load(LOOK + k[1] + ".png").get_size())
	for sin in Sins.INFO:
		check("%s has a gray window its own window's size" % sin, load(TableScreen.purgatory_path(sin)).get_size() == load("res://assets/art/runtime/sins/%s_window.png" % sin).get_size())
	await _at([1040, 830, 610, 640])
	var r: Control = h.look_roses.get_child(0)
	var pic: Vector2 = r.PIC.get_size()
	check("the roses keep their picture's shape", absf(r.drawn().size.x / r.drawn().size.y - pic.x / pic.y) < 0.001)


func test_kit_twins() -> void:
	for p in Kit.NAMES:
		var path: String = Kit.ASH_DIR + p + ".png"
		if Kit.ASH_SAME.has(p):
			check("%s is metal alone, one picture in both looks" % p, not ResourceLoader.exists(path))
			continue
		check("%s has an ashen twin of its size" % p, ResourceLoader.exists(path) and load(path).get_size() == Kit.tex(p).get_size())
	Kit.Piece.ashen = true
	var worn: Texture2D = Kit.Piece.worn("inset_wood", Kit.tex("inset_wood"))
	Kit.Piece.ashen = false
	check("a piece wears its twin while the look is on, its own when it is off", worn != Kit.tex("inset_wood") and Kit.Piece.worn("inset_wood", Kit.tex("inset_wood")) == Kit.tex("inset_wood"))


## Every ink the game writes with on the ashen pieces' middles, against the lightest pixel under words.
func test_contrast() -> void:
	for p in ["inset_wood", "pill_pewter", "pill_gold", "frame_gold", "panel_pewter", "inset_danger", "pill_danger"]:
		var img: Image = load(Kit.ASH_DIR + p + ".png").get_image()
		var twin: Image = Kit.tex(p).get_image()
		var most := 0.0
		var was := 0.0
		for y in range(int(img.get_height() * 0.4), int(img.get_height() * 0.6), 2):
			for x in range(int(img.get_width() * 0.4), int(img.get_width() * 0.6), 2):
				most = maxf(most, _rel_lum(img.get_pixel(x, y)))
				was = maxf(was, _rel_lum(twin.get_pixel(x, y)))
		var inks := {"bone": h.BONE if h != null else Color("efe6d4"), "gold": Kit.ink("title")}
		if not p.contains("danger"):
			inks["muted"] = Kit.MUTED
		for k in inks:
			var c: float = (_rel_lum(inks[k]) + 0.05) / (most + 0.05)
			var c0: float = (_rel_lum(inks[k]) + 0.05) / (was + 0.05)
			check("%s words on the ashen %s: %.1f to 1 (everyday %.1f), 4.5 or more or no lower than everyday" % [k, p, c, c0], c >= 4.5 or c >= c0 - 0.05)


# ---- each state, as it stands

func test_states() -> void:
	await _at([630, 690, 610, 640], 0, func(): last_round(false))
	_is("before Danse Macabre", [])
	await _at([630, 830, 610, 640])
	_is("nobody at 1000: the highest score leads", [1])
	await _at([1040, 830, 610, 640])
	_is("Player 1 leads on their own turn", [0])
	await _at([630, 1040, 610, 640])
	_is("Player 2 leads on Player 1's turn", [1])
	await _at([1010, 1040, 610, 640])
	_is("Player 1 over 1000 but behind", [1])
	await _at([1040, 1040, 610, 640], 2)
	_is("two tied on 1040", [0, 1])
	await _at([630, 1040, 610, 640], 0, func(): h.s.seats[2].purgatory = true)
	_is("Player 3 in Purgatory", [1])
	await _at([630, 1040, 610, 640], 0, func(): h.s.seats[0].purgatory = true)
	_is("the turn player in Purgatory", [1])
	await _at([630, 1040, 610, 640], 0, func(): h.s.seats[1].purgatory = true)
	_is("the only one over 1000 is in Purgatory: the next highest leads", [3])


func test_devices() -> void:
	for dev in TableScreen.DEVICES:
		await _at([630, 1040, 610, 640], 0, Callable(), dev)
		_is(dev, [1])
		var win: Rect2 = h.panels[1].window.get_global_rect()
		var r: Control = h.look_roses.get_child(0)
		check("%s: the roses lie on the leader's window" % dev, r.get_global_rect().position.distance_to(win.position) < 1.0 and absf(r.size.x - win.size.x) < 1.0)
		var over := Rect2(r.global_position + r.drawn().position, r.drawn().size)
		check("%s: over the top bar, under every card and the Master" % dev, h.look_roses.get_index() > h.final_box.get_parent().get_index() and h.look_roses.get_index() < h.purg_layer.get_index() and h.look_roses.get_index() < h.card_layer.get_index() and over.has_area())


## Ben, 2026-12-29: "the crown on the player portrait touches the banner above it", then "Smaller (Recommended)": wherever
## the red bar is over the leader's window, the top rose's petals stay under it. Fewer players can have larger windows.
func test_roses_clear() -> void:
	var img: Image = load(LOOK + "rose_crown.png").get_image()
	if img.is_compressed():
		img.decompress()
	var top := img.get_height()
	for y in img.get_height():
		if range(img.get_width()).any(func(x): return img.get_pixel(x, y).a > 0.5):
			top = y
			break
	var over := 0
	for dev in TableScreen.DEVICES:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [6, 5, 4], SEATS.slice(0, n), func():
				for i in n:
					h.s.seats[i].points = 1040 if i == 1 else 630
				last_round())
			await frames(2)
			var r: Control = h.look_roses.get_child(0)
			var d: Rect2 = r.get_global_transform() * r.drawn()
			var bar: Rect2 = h.final_box.get_global_rect()
			if d.position.x > bar.end.x or d.end.x < bar.position.x or r.get_global_rect().get_center().y < bar.position.y:
				continue
			over += 1
			var gap: float = (d.position.y + d.size.y * top / img.get_height() - bar.end.y) / (h.pt_k * r.get_global_transform().get_scale().y)
			check("%s, %d players: the leader's roses are %.1f points under the red bar, 1.5 or more" % [dev, n, gap], gap >= 1.5)
	check("the bar was over the leader's window on some of them (%d)" % over, over >= 12)


func test_pass_page() -> void:
	for lead in [0, 1]:
		await _at([1040 if lead == 0 else 630, 1040 if lead == 1 else 830, 610, 640])
		h.view = "handover"
		h._refresh()
		await frames(2)
		_is("the pass page, Player %d leading" % (lead + 1), [lead])
		var arts: Array = h.page.find_children("*", "Control", true, false).filter(func(c): return c is TableScreen._Arch and c.tex != null)
		check("... its portrait is %s" % ("in color" if lead == 0 else "gray"), arts.size() == 1 and arts[0].tex.resource_path.contains("purgatory") == (lead == 1))


# ---- when it changes, with motion on

## Player 1 rolls level with the leader: nothing changes until the dice and the count have landed. (Rolling past them has a
## moment of its own: tests/overtake_test.gd.)
func test_roll_lands() -> void:
	await _at([920, 1040, 610, 640])
	h.s.rng = Faces.new([6, 6, 1])
	await _moving()
	_is("before the roll", [1])
	tap("roll")
	check("the roll ties the leader (%d)" % h.s.seats[0].points, h.s.seats[0].points == 1040)
	_is("as the dice start to fall", [1])
	await _game_step(h.reveal_at * 0.6)
	_is("while they fall", [1])
	var dice: Array = h.tray.get_children()
	var hint: String = h.title.text
	var gen: int = h.page_gen
	var picture := false
	for f in 600:
		await _game_step(1.0 / 60.0)
		if h.look_lead == [0, 1]:
			picture = h.change_pic.visible
			break
		if h.look_lead != [1]:
			break
	_is("once all is still", [0, 1])
	check("nothing was rebuilt or rolled again: the same page, dice, and message (%s)" % h.title.text, h.page_gen == gen and h.tray.get_children() == dice and not h.holding and (hint == "" or h.title.text != ""))
	check("the last look fades out over it", picture)
	await _game_step(h.LOOK_FADE_S * 0.5)
	var mid: float = h.change_pic.modulate.a
	await _game_step(h.LOOK_FADE_S * 0.6)
	check("... in %.1f seconds (%.2f half way)" % [h.LOOK_FADE_S, mid], mid > 0.2 and mid < 0.8 and not h.change_pic.visible and not h.moment_busy())
	_game_release()


## The only one over 1000 is hit under it and still leads: the room stays dead (Ben's card "Stays on to the end").
func test_leader_falls() -> void:
	await _at([630, 1040, 610, 640])
	await _moving()
	_is("before the hit", [1])
	h.s.seats[1].points = 960
	h.hit_due = {1: -80}
	h._refresh()
	_is("as the hit starts", [1])
	await _game_step(6.0)
	_is("after it", [1])
	check("the red bar: ‘%s’" % h.final_shown, h.final_shown == "DANSE MACABRE · GOAL 1000")
	_game_release()


## 1000 is crossed: everyday while the Master laughs, ashen after him.
func test_crossing() -> void:
	await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 940
	last_round(false)
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_step(h.rev_count_at + 1.0)
	check("the crossing plays", h.cross_hold)
	_is("while it plays", [])
	await _game_step(10.0)
	_is("after it", [0])
	check("the message bar says the last turns (%s)" % h.title.text, h.title.text.to_lower().contains("one last turn"))
	_game_release()


## Player `w` crosses 1000 on `pts`, on this device: the page as it is when the Master rises, a small picture for its last frame.
func _crosses(w := 0, pts := 1040, dev := "iphone", still := false) -> void:
	var all := [630, 830, 610, 640]
	all[w] = pts
	await _at(all, w, Callable(), dev)
	h.room_seen = range(4)
	h.animate = true
	h.reduce_motion = still
	h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	h.cross_hold = true
	h._refresh()
	h.cross_hold = true
	h.final_shown = ""
	h._final_banner()
	h._look_set([false, []])
	h._look_paint()
	h._cross_start(w, pts, 0.0)


## The Master's part of it, to the frame the name starts.
func _to_the_name() -> void:
	for f in 400:
		if h.dying != null:
			return
		await _game_step(1.0 / 60.0)


## ... and on to the frame the room starts to die.
func _to_the_rot() -> void:
	await _to_the_name()
	for f in 400:
		if h.dying != null and h.dying_words.is_empty():
			return
		await _game_step(1.0 / 60.0)


func _gone(what: String, leads: Array) -> void:
	await frames(2)
	_is(what, leads)
	check("... nothing left over the page, nothing waits, the red bar whole", h.dying == null and h.change_layer.get_children().all(func(c): return not c.visible or c.is_queued_for_deletion())
		and h.change_pic.texture == null and not h.moment_busy() and not h.moment_playing() and h.final_box.visible and h.final_box.modulate.a == 1.0 and h.final_label.modulate.a == 1.0 and h.look_roses.modulate.a == 1.0)


## Ben, 2026-12-29: "I think the Danse macabre title should come first and then the decay", the decay "After it lands
## (Recommended)"; the words' 1.5 s and their flight are the trial clip's.
func test_dying() -> void:
	await _crosses()
	_is("while the Master laughs", [])
	await _to_the_name()
	check("DANSE MACABRE starts once the Master has gone", h.dying != null and h.cross_node.rise == 0.0)
	check("others wait for it, and a tap can skip it", h.moment_busy() and h.moment_playing())
	await _game_step(h.NAME_AT + 0.5)
	var words: Array = h.dying_words
	var was: String = h.title.text
	check("%s, large, and under them ‘%s’, the round's sign still there, no red bar" % [" ".join(words.map(func(w): return w.text)), h.dying_line.text],
		words.map(func(w): return w.text) == ["DANSE", "MACABRE"] and words.all(func(w): return w.modulate.a == 1.0) and h.dying_line.modulate.a == 1.0 and h.dying_line.text == "Player 1 has 1040"
		and h.header.visible and h.header.modulate.a == 1.0 and not h.final_box.visible)
	check("over the living room", not h.look_on and not Kit.Piece.ashen and h.change_pic.texture == null)
	await _game_step(h.NAME_FLY_AT - h.NAME_AT - 0.6)
	check("they stand for %.1f s, the bar still away" % (h.NAME_FLY_AT - h.NAME_AT), words.all(func(w): return w.modulate.a == 1.0) and h.dying_line.modulate.a == 1.0 and not h.final_box.visible)
	var off := [INF, INF]
	var line := 1.0
	var early := false
	for f in 90:   # to the last frame before they are the bar's own
		await _game_step(1.0 / 60.0)
		if h.dying_words.is_empty() or not words[0].visible:
			break
		early = early or h.look_on
		var homes: Array = h._bar_words()
		line = h.dying_line.modulate.a
		for i in homes.size():
			var w: Control = words[i]
			var k: float = float(w._size) / w._full
			off[i] = (w.position + w._ink.position * k * w.scale).distance_to(homes[i].position) + (w._ink.size * k * w.scale).distance_to(homes[i].size)
	check("they fly onto the bar's own words (%.1f and %.1f px off), the line gone, nothing dead yet" % off, off.max() < 2.0 and line == 0.0 and not early)
	check("the bar stands with its own words, the round's sign gone", h.final_box.visible and h.final_box.modulate.a == 1.0 and h.final_label.modulate.a == 1.0 and not h.header.visible and not h.look_on)
	await _to_the_rot()
	_is("then the room dies, under the picture that rots away", [0])
	check("the leader's own window goes on living under it", h.dying.get_child(0).material.get_shader_parameter("spared") == true)
	check("the bar stays, the message bar has its new words (%s), the leader's roses not there yet" % h.title.text, h.final_box.visible and h.final_label.modulate.a == 1.0 and h.look_roses.modulate.a == 0.0 and h.title.text != was and h.title.text.to_lower().contains("one last turn"))
	check("others still wait, a tap can still skip", h.moment_busy() and h.moment_playing())
	await _game_step(h.ROT_END - h.ROT_FROM - 0.1)
	check("the roses are in before it ends (%.2f), the last petals nearly out" % h.look_roses.modulate.a, h.dying != null and h.look_roses.modulate.a == 1.0 and h.dying.get_child(1).modulate.a < 0.1)
	await _game_step(0.2)
	await _gone("after it", [0])
	_game_release()


## A tap, a redraw or a turned screen in the middle of it: the finished look, at once.
func test_dying_cut() -> void:
	for at in [-1.0, 0.8, 2.0, 3.0, 5.5]:   # the Master, the name up, flying, the rot, its end
		for how in ["tap", "redraw", "resize"]:
			if at < 0.0 and how != "tap":
				continue
			await _crosses()
			if at < 0.0:
				await _game_step(0.5)
			else:
				await _to_the_name()
				await _game_step(at)
				check("it plays at %.1f s, the %s" % [at, "name" if at < 2.3 else "rot"], h.dying != null and h.dying_words.is_empty() == (at > 2.3))
			match how:
				"tap": h.skip_moments()
				"redraw": h._refresh()
				"resize": h._on_resized()
			await _game_step(0.3)   # a redraw fades the page before it out (_ghost_take)
			await _gone("a %s %s" % [how, "while the Master is up" if at < 0.0 else "%.1f s into it" % at], [0])
			_game_release()


## Reduce Motion: the words fade in and out where they stand, then the room fades; nothing falls or flies.
func test_dying_still() -> void:
	await _crosses(0, 1040, "iphone", true)
	await _to_the_name()
	await _game_step(h.NAME_AT + 0.6)
	var words: Array = h.dying_words
	var was: Array = words.map(func(w): return [w.position, w.scale])
	check("Reduce Motion: the words and the line are up over the living room", words.all(func(w): return w.modulate.a == 1.0) and h.dying_line.modulate.a == 1.0 and not h.look_on)
	await _game_step(h.NAME_FLY_AT - h.NAME_AT - 0.6 + 0.15)
	check("they fade where they stand (%.2f)" % words[0].modulate.a, words[0].modulate.a < 0.9 and words.map(func(w): return [w.position, w.scale]) == was)
	await _to_the_rot()
	check("then a fade, no petals or dust", h.look_on and not h.dying.get_children().any(func(c): return c is TableScreen._Motes))
	await _game_step(h.STILL_FADE_S + 0.1)
	await _gone("after it", [0])
	_game_release()


## A computer player's crossing runs at the speed of all its moments (CPU_MOMENT_SPEED, decided before Stage 13a).
func test_dying_cpu() -> void:
	await _crosses()
	h.s.seats[0].cpu = true
	await _to_the_name()
	var speeds: Array = h.moment_tweens.filter(func(tw): return tw != null and tw.is_valid()).map(func(tw): return tw.get_meta("speed", 0.0))
	check("a computer player's runs at %s times the speed" % str(speeds), h.cpu_turn() and not speeds.is_empty() and speeds.min() == h.CPU_MOMENT_SPEED)
	_game_release()


## On every screen, with long typed names too: the words inside the board, the line on one row, clear of them and of the dice.
func test_dying_words() -> void:
	for dev in TableScreen.DEVICES:
		for long in [false, true]:
			fit_names = ["W".repeat(TableScreen.new().NAME_MAX), "", "", ""] if long else []
			await _crosses(0, 1040, dev)
			await _to_the_name()
			await _game_step(h.NAME_AT + 0.6)
			var board: Rect2 = h.table_node.get_global_rect()
			var a: Rect2 = h.dying_words[0].big(1.0)
			var b: Rect2 = h.dying_words[1].big(1.0)
			var l: Label = h.dying_line
			var f: Font = l.get_theme_font("font")
			var fs: int = l.get_theme_font_size("font_size")
			var ink: Rect2 = TableScreen._Word.ink_of(f, fs, l.text)
			var base: float = l.global_position.y + (l.size.y - f.get_height(fs)) / 2.0 + f.get_ascent(fs)
			var rows: Array = h.table_node.find_children("*", "HBoxContainer", true, false).filter(func(c): return c.has_meta("dice_row"))
			var dice: float = rows[0].global_position.y
			check("%s%s: the words in the board (%.0f of %.0f px wide), the line %.1f pt under them and %.1f pt over the dice, %.0f of %.0f px, %.1f pt high letters" % [dev, ", long name" if long else "", b.size.x, board.size.x,
				(base + ink.position.y - b.end.y) / h.pt_k, (dice - base - ink.end.y) / h.pt_k, ink.size.x, l.size.x, fs / h.pt_k],
				board.encloses(a) and board.encloses(b) and a.end.y < b.position.y and base + ink.position.y > b.end.y and (dice - base - ink.end.y) / h.pt_k >= h.WORDS_OVER_DICE - 0.6 and ink.size.x <= l.size.x and l.get_line_count() == 1)
			_game_release()
	fit_names = []


## The last player crosses: the message bar says the round ends (Ben's card "Message bar (Recommended)", 2026-12-28).
func test_last_player() -> void:
	await _at([630, 830, 610, 960], 3)
	await _moving()
	h.s.rng = Faces.new([6, 6, 6])
	tap("roll")
	check("Player 4 crosses 1000 (%d)" % h.s.seats[3].points, h.s.seats[3].points >= 1000)
	await _game_step(14.0)
	_is("Player 4 leads", [3])
	check("the message bar: ‘%s’, on one line" % h.title.text, h.title.text == "The round ends with this turn." and h.title.get_line_count() == 1)
	_game_release()


## A computer player and the practice wait for a change that is due.
func test_overtaken_waits() -> void:
	await _at([630, 1040, 610, 640])
	await _moving()
	check("at rest nothing waits", not h.moment_busy())
	h.s.seats[2].points = 1040
	check("a change is due: the others wait for it", h.moment_busy())
	await _game_step(2.0 / 60.0)
	_is("the next frame", [1, 2])
	check("... and for its fade", h.moment_busy())
	await _game_step(1.0)
	check("then they go on", not h.moment_busy())
	_game_release()


# ---- what is not the final round's

func test_other_pages() -> void:
	await _at([1040, 830, 610, 640])
	_is("the turn page", [0])
	h.main_menu.visible = true
	h._refresh()
	check("the main menu wears the everyday pieces", not Kit.Piece.ashen and not h.look_on)
	h.main_menu.visible = false
	h._refresh()
	await frames(2)
	_is("back from it", [0])
	h.s.phase = Rules.OVER
	h.s.winner = 0
	h._refresh()
	await frames(2)
	check("the win page wears the everyday look", not Kit.Piece.ashen and not h.look_on)


func test_new_match() -> void:
	await _at([1040, 830, 610, 640])
	_is("the match", [0])
	h.new_match()
	h.view = "handover"
	h._refresh()
	await frames(2)
	_is("a new one", [])


## The name in the title, the bar and the log; plain words in sentences (Ben's card "Titles only (Recommended)").
func test_names() -> void:
	await _at([630, 1040, 610, 640])
	check("the bar: %s" % h.final_shown, h.final_shown == "DANSE MACABRE · BEAT 1040")
	check("the log: %s" % str(h.log.entries.map(func(e): return e.text)), h.log.entries.any(func(e): return e.text == "DANSE MACABRE: on 1040") and h.log.entries.any(func(e): return e.text == "the score to beat is 1040"))
	check("a sentence: %s" % h.free_line("strike"), h.free_line("strike") == "Strike is free in Danse Macabre.")
	for dev in TableScreen.DEVICES:
		await _at([630, 1040, 610, 640], 0, Callable(), dev)
		h.animate = true
		var t: Label = h._moment_title(h.FINAL_NAME, 40.0, 100.0)
		var w: float = t.get_theme_font("font").get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.get_theme_font_size("font_size")).x
		check("%s: the title fits the board with room (%.0f of %.0f points)" % [dev, w / h.pt_k, t.size.x / h.pt_k], w <= t.size.x - 23.9 * h.pt_k)

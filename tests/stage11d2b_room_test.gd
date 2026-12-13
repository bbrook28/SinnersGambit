## Stage 11d2b: the board's room, measured from the rendered pixels (Ben, after 11d2: "do you not feel that this is far
## too cramped?"; the figures are build/main_screen/MAIN_SCREEN_STAGES.md, "After 11d2"). They are minimums:
## - 32 pt from the felt's inner edge (inside the wood rim) to the big number's ink, on the left and on the top;
## - 16 pt from the foot of the number's ink to the top of the total's pill (in Purgatory: the "no score" line's ink);
## - POT's ring 32 pt in from the felt's top and right inner edges, its middle level with the number's (within 1 pt);
## - the dice 32 pt from the felt's left and bottom inner edges.
## On the iPhone and the iPhone Max, at 2, 3 and 4 players, in four states: before the roll (the points alone), after a
## roll (the pill), nine dice, and Purgatory.
## How it measures: each state is drawn in an off-screen viewport at the phone's pixels (3 a point), then drawn again with
## one piece hidden (the number, the pill or line, the pot, the dice row); the pixels that change are that piece's ink
## (its antialiased edge and any shadow included, so a gap is never measured larger than it looks). The felt's inner edge
## is the table's frame less the rim (TableScreen.RIM_PT), which is where the felt's shader draws it.
## Drawing needs a renderer: run_all.sh runs this headless, so it starts itself again with a window (a second Godot, as
## tests/save_test.gd does for its relaunch) and passes on that run's lines. A run that draws nothing fails.
## -- out=PATH (under build/): also saves each state's picture and measures.json there (the Stage 11d2b evidence).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
const ROOM := 32.0       # the felt's inner edge to the number, the pot and the dice
const PILL_GAP := 16.0   # the number's ink to the pill
const LEVEL := 1.0       # the pot's middle and the number's middle, at most this far apart
const PURG_GAP := 8.0    # PURGATORY's capitals clear of the Purgatory line's ink and of the dice (Ben's card after 11d2b)
## A pixel is a piece's ink where the piece makes it lighter, by more than this (of full scale) in a channel: the letters',
## the ring's, the pill's and the dice faces' antialiased edges count; a shadow the piece casts on the felt (darker) does
## not. Checked at 1:1 on the iPhone Max: a rolled die's face ends on its frame and its shadow reaches about 3.5 pt
## under it (the handoff gives the shadow's reach).
const INK := 0.1
const NEAR := 15.0       # the search for a piece's ink: its frame grown by this (pt), clipped to the table
const DEVICES := ["iphone", "iphone_max"]
const STATES := ["pre", "roll", "nine", "purg"]

var _fails := 0
var vp: SubViewport
var h
var out := ""
var measures: Array = []


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	if DisplayServer.get_name() == "headless":
		_relaunch()
		return
	await _measure_all()
	print("stage11d2b_room_test: %d failed" % _fails)
	quit(1 if _fails > 0 else 0)


## Headless (run_all.sh): the same script again in a Godot with a window, its lines passed on. No lines is a failure.
func _relaunch() -> void:
	var lines: Array = []
	var args := ["--path", ProjectSettings.globalize_path("res://"), "--audio-driver", "Dummy", "--script",
		"res://tests/stage11d2b_room_test.gd", "--"] + Array(OS.get_cmdline_user_args())
	var code := OS.execute(OS.get_executable_path(), PackedStringArray(args), lines, true)
	var text := "\n".join(lines)
	var seen := 0
	for l in text.split("\n"):
		if l.begins_with("PASS ") or l.begins_with("FAIL ") or l.contains("SCRIPT ERROR") or l.contains("Parse Error") or l.contains("ERROR"):
			print(l)
			if l.begins_with("PASS ") or l.begins_with("FAIL "):
				seen += 1
	check("the drawing run measured something (exit %d, %d lines)" % [code, seen], seen > 0 and code != -1)
	print("stage11d2b_room_test: %d failed" % (_fails + (1 if code != 0 else 0)))
	quit(1 if _fails > 0 or code != 0 else 0)


func _measure_all() -> void:
	TableScreen.still = true
	TableScreen.real_art = true
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	root.add_child(vp)
	if out != "":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + out))
	for dev in DEVICES:
		for n in [2, 3, 4]:
			for st in STATES:
				await _board(dev, n, st)
				await _measure(dev, n, st)
	if out != "":
		var f := FileAccess.open(ProjectSettings.globalize_path("res://build/%s/measures.json" % out), FileAccess.WRITE)
		f.store_string(JSON.stringify(measures, " "))
		f.close()


## The state on screen: Player 1 to play at round 4, 740 points before the roll.
func _board(dev: String, n: int, st: String) -> void:
	if h != null:
		h.get_parent().queue_free()
		h = null
		await process_frame
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	vp.size = Vector2i(roundi(d.w * 3.0), roundi(d.h * 3.0))
	var frame := Control.new()
	frame.size = Vector2(vp.size)
	vp.add_child(frame)
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.sins = ["wrath", "lust", "gluttony", "pride"].slice(0, n)
	h.seats = n
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.add_child(h)
	await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false
	h.btn["deal"].pressed.emit()
	var pts := [740, 830, 610, 640]
	var rolls := [[], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
	h.s.round_number = 4
	var faces := [4, 5, 1]
	if st == "purg":
		faces = [1, 2, 3]
	if st == "nine":
		faces = [4, 5, 6, 6, 2, 1, 3, 5, 4]
		h.s.seats[0].dice = 9
	h.s.rng = Faces.new(faces)
	h._refresh()
	h.btn["ready"].pressed.emit()
	if st != "pre":
		h.btn["roll"].pressed.emit()


func _grab() -> Image:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	return vp.get_texture().get_image()


## The pixels inside r that a lights over b (sgn -1: that a darkens), as a rect (pixels); an empty Rect2 if none.
func _ink(a: Image, b: Image, r: Rect2i, sgn := 1.0) -> Rect2:
	var x0 := 1 << 30
	var y0 := 1 << 30
	var x1 := -1
	var y1 := -1
	r = r.intersection(Rect2i(Vector2i.ZERO, a.get_size()))
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			if maxf(maxf(sgn * (p.r - q.r), sgn * (p.g - q.g)), sgn * (p.b - q.b)) > INK:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	if x1 < 0:
		return Rect2()
	return Rect2(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


## One piece's ink: the picture with it hidden, against the picture with it shown.
var shade := Rect2()   # the last piece's shadow: what it darkens (reported, not checked)


func _piece(full: Image, nodes: Array, r: Rect2i) -> Rect2:
	var live: Array = nodes.filter(func(n): return n != null and is_instance_valid(n) and n.is_visible_in_tree())
	if live.is_empty():
		return Rect2()
	var near := Rect2()
	for n in live:
		var nr: Rect2 = n.get_global_rect().grow(NEAR * h.pt_k)
		near = nr if not near.has_area() else near.merge(nr)
	for n in live:
		n.visible = false
	var without: Image = await _grab()
	for n in live:
		n.visible = true
	var area := r.intersection(Rect2i(near.position.floor(), near.size.ceil()))
	shade = _ink(full, without, area, -1.0)
	return _ink(full, without, area)


func _measure(dev: String, n: int, st: String) -> void:
	var tag := "%s %dp %s" % [dev, n, st]
	var full: Image = await _grab()
	var t: Control = h.table_node
	var k: float = h.pt_k
	var tr: Rect2 = t.get_global_rect()
	var area := Rect2i(tr.position.floor(), tr.size.ceil())
	var inner: Rect2 = tr.grow(-TableScreen.RIM_PT * k)
	var score: Control = null
	for c in t.get_children():
		if c.has_meta("score"):
			score = c
	var dice_row: Control = null
	for c in t.get_children():
		if c.has_meta("dice_row") or (c is HBoxContainer and c.position.distance_to(h.lay.t_dice.position * k) < 1.0):
			dice_row = c
	var num: Rect2 = await _piece(full, [score], area)
	var total: Rect2 = await _piece(full, [h.total_box], area) if st != "pre" else Rect2()
	var pot: Rect2 = await _piece(full, [h.pot_chip], area)
	var dice: Rect2 = await _piece(full, [dice_row], area)
	var dice_shade: Rect2 = shade
	var banner: Rect2 = await _piece(full, [h.banner], area) if st == "purg" else Rect2()
	var g := {}
	g.num_left = (num.position.x - inner.position.x) / k
	g.num_top = (num.position.y - inner.position.y) / k
	if st != "pre":
		g.num_total = (total.position.y - num.end.y) / k
	g.pot_top = (pot.position.y - inner.position.y) / k
	g.pot_right = (inner.end.x - pot.end.x) / k
	g.pot_level = absf(pot.get_center().y - num.get_center().y) / k
	g.dice_left = (dice.position.x - inner.position.x) / k
	g.dice_bottom = (inner.end.y - dice.end.y) / k
	if st == "purg":
		g.total_banner = (banner.position.y - total.end.y) / k
		g.banner_dice = (dice.position.y - banner.end.y) / k
	if dice_shade.has_area():
		g.dice_shadow_bottom = (inner.end.y - dice_shade.end.y) / k   # reported only: the dice's shadow is not their ink
	for key in g:
		g[key] = snappedf(g[key], 0.1)
	check("%s: every piece drew (number %s, pot %s, dice %s%s)" % [tag, num.size, pot.size, dice.size, "" if st == "pre" else ", total %s" % total.size],
		num.has_area() and pot.has_area() and dice.has_area() and (st == "pre" or total.has_area()) and (st != "purg" or banner.has_area()))
	check("%s: the number's ink %.1f pt from the felt's left (32)" % [tag, g.num_left], g.num_left >= ROOM - 0.05)
	check("%s: the number's ink %.1f pt from the felt's top (32)" % [tag, g.num_top], g.num_top >= ROOM - 0.05)
	if st != "pre":
		check("%s: %s %.1f pt under the number's ink (16)" % [tag, "the Purgatory line's ink" if st == "purg" else "the total's pill", g.num_total], g.num_total >= PILL_GAP - 0.05)
	check("%s: POT's ring %.1f pt from the felt's top (32)" % [tag, g.pot_top], g.pot_top >= ROOM - 0.05)
	check("%s: POT's ring %.1f pt from the felt's right (32)" % [tag, g.pot_right], g.pot_right >= ROOM - 0.05)
	check("%s: POT's middle %.1f pt off the number's middle (1)" % [tag, g.pot_level], g.pot_level <= LEVEL + 0.05)
	check("%s: the dice %.1f pt from the felt's left (32)" % [tag, g.dice_left], g.dice_left >= ROOM - 0.05)
	check("%s: the dice %.1f pt from the felt's bottom (32)" % [tag, g.dice_bottom], g.dice_bottom >= ROOM - 0.05)
	if st == "purg":
		check("%s: PURGATORY %.1f clear of the line and %.1f of the dice (8)" % [tag, g.total_banner, g.banner_dice], g.total_banner >= PURG_GAP - 0.05 and g.banner_dice >= PURG_GAP - 0.05)
	# Stage 11g (Ben's card after 11f, "Even spacing (Rec.)"): the felt's spare height, past what the pieces at full size and
	# the figures above need, in thirds: above the number and POT (POT's ring past its 32, on the pixels), below the dice
	# (the dice past their 32, on the pixels), and between the pill's row and the dice (from the frames: the dice's top
	# less the pill row's top, less the least that gap may be, _room_mid_need: PURGATORY or a choice card). Each within
	# 1 pt of a third of the spare (the frames' share, lay.room_third, checked against the table's height too).
	var spare: float = h.lay.table.size.y - (h._room_need(h.lay.table.size.x) - 0.01)
	var third: float = spare / 3.0
	g.third = third
	g.top_third = g.pot_top - ROOM
	g.bottom_third = g.dice_bottom - ROOM
	g.mid_third = h.lay.t_dice.position.y - h.lay.t_from.position.y - h._room_mid_need()
	for key in ["third", "top_third", "bottom_third", "mid_third"]:
		g[key] = snappedf(g[key], 0.1)
	check("%s: the spare %.1f pt in thirds of %.1f: above POT %.1f, between the pill's row and the dice %.1f, below the dice %.1f (each within 1)" % [tag, spare, third, g.top_third, g.mid_third, g.bottom_third],
		spare > 1.0 and absf(h.lay.room_third - third) < 0.05 and absf(g.top_third - third) <= 1.0 and absf(g.mid_third - third) <= 1.0 and absf(g.bottom_third - third) <= 1.0)
	# Stage 11d3 (Ben's card after 11d2b, "Shorter windows (Rec.)"): the board is the 4-player one at every count, and at 2
	# and 3 players the windows stay taller than 4 players' 108
	check("%s: the number %d and the dice %d (56 and 49 at every player count)" % [tag, h.lay.score_pt, h.lay.die], is_equal_approx(h.lay.score_pt, 56.0) and is_equal_approx(h.lay.die, 49.0))
	if n < 4:
		check("%s: the windows %.1f tall, taller than 4 players' 108" % [tag, h.lay.win], h.lay.win > 108.0)
	var pk := func(r: Rect2) -> Array: return [snappedf(r.position.x / k, 0.1), snappedf(r.position.y / k, 0.1), snappedf(r.size.x / k, 0.1), snappedf(r.size.y / k, 0.1)]
	measures.append({"device": dev, "players": n, "state": st, "gaps": g, "pt_k": k, "die": h.lay.die, "score_pt": h.lay.score_pt,
		"inner": pk.call(inner), "number": pk.call(num), "total": pk.call(total), "pot": pk.call(pot), "dice": pk.call(dice), "banner": pk.call(banner)})
	if out != "":
		full.save_png(ProjectSettings.globalize_path("res://build/%s/%s_%dp_%s.png" % [out, dev, n, st]))

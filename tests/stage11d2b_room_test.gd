## Stage 11d2b: the board's room, measured from the rendered pixels (Ben, after 11d2: "do you not feel that this is far
## too cramped?"; the figures are build/main_screen/MAIN_SCREEN_STAGES.md, "After 11d2"). Since Stage 12g the number, its
## total and POT are in the score bar (Ben, after 12f-1, of the 12e bar: "look at the picture. we already had it, just
## needed centered text"). The figures, minimums unless said:
## - the bar 12 pt in from the felt's inner edge (left, top, right; within 1 px over);
## - in each of the bar's three sections (POT, THIS TURN, TOTAL) its label's ink and its value's ink centered across the
##   section, within 1 px; the › clear of the total's ink and of the section's right edge by 4 pt;
## - the dice 32 pt from the felt's bottom inner edge and at least 32 from its sides, centered across it (within 1 px);
## - the band from the bar's ink to the dice's ink at least the band's least (_room_mid_need: a band card clear of both);
## - PURGATORY 8 pt clear of the bar and of the dice;
## - the spare height: two thirds to the band, one third under the dice (within 1 pt).
## On the iPhone and the iPhone Max, at 2, 3 and 4 players, in five states: before the roll (the points alone), after a
## roll, after a roll that takes the total to four digits, nine dice, and Purgatory.
## How it measures: each state is drawn in an off-screen viewport at the phone's pixels (3 a point), then drawn again with
## one piece hidden (a label, the bar, the dice row); the pixels that change are that piece's ink (its antialiased edge
## included, so a gap is never measured larger than it looks). The felt's inner edge is the table's frame less the rim
## (TableScreen.RIM_PT), which is where the felt's frame draws it.
## Drawing needs a renderer: run_all.sh runs this headless, so it starts itself again with a window (a second Godot, as
## tests/save_test.gd does for its relaunch) and passes on that run's lines. A run that draws nothing fails.
## -- out=PATH (under build/): also saves each state's picture and measures.json there (the evidence).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
const ROOM := 32.0       # the felt's inner edge to the dice
const BAR := 12.0        # the felt's inner edge to the score bar (12e's mockup)
const PX := 1.0          # centering: a value's ink middle from its section's middle, at most this many pixels
## ... and a label's (Cinzel Bold 13): their glyphs are drawn on whole pixels, so a label whose ink the outlines put 0.2 px
## off its middle (POINTS) is drawn 1.0 px off on the iPhone and 1.1 on the Max (Stage 12g; handoff_stage_12g.md)
const LABEL_PX := 1.5
const PURG_GAP := 8.0    # PURGATORY's capitals clear of the bar and of the dice (Ben's card after 11d2b)
## A pixel is a piece's ink where the piece makes it lighter, by more than this (of full scale) in a channel: the letters',
## the ring's, the pill's and the dice faces' antialiased edges count; a shadow the piece casts on the felt (darker) does
## not. Checked at 1:1 on the iPhone Max: a rolled die's face ends on its frame and its shadow reaches about 3.5 pt
## under it (the handoff gives the shadow's reach).
const INK := 0.1
## The bar's words are measured to their faintest antialiased edge (a curved letter's edge fades sooner than a straight
## stem's, so at INK a word reads up to a pixel off its middle when it is not): any change over WORD_INK.
const WORD_INK := 0.02
const NEAR := 15.0       # the search for a piece's ink: its frame grown by this (pt), clipped to the table
const DEVICES := ["iphone", "iphone_max"]
const STATES := ["pre", "roll", "big", "nine", "purg"]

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
	if st == "big":
		Rules.add_points(h.s, 0, 960 - 740)   # a total of four digits after the roll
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
func _ink(a: Image, b: Image, r: Rect2i, sgn := 1.0, least := INK) -> Rect2:
	var x0 := 1 << 30
	var y0 := 1 << 30
	var x1 := -1
	var y1 := -1
	r = r.intersection(Rect2i(Vector2i.ZERO, a.get_size()))
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			if maxf(maxf(sgn * (p.r - q.r), sgn * (p.g - q.g)), sgn * (p.b - q.b)) > least:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	if x1 < 0:
		return Rect2()
	return Rect2(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


## One piece's ink: the picture with it hidden, against the picture with it shown.
var shade := Rect2()   # the last piece's shadow: what it darkens (reported, not checked)


func _piece(full: Image, nodes: Array, r: Rect2i, least := INK) -> Rect2:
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
	return _ink(full, without, area, 1.0, least)


func _measure(dev: String, n: int, st: String) -> void:
	var tag := "%s %dp %s" % [dev, n, st]
	var full: Image = await _grab()
	var t: Control = h.table_node
	var k: float = h.pt_k
	var tr: Rect2 = t.get_global_rect()
	var area := Rect2i(tr.position.floor(), tr.size.ceil())
	var inner: Rect2 = tr.grow(-TableScreen.RIM_PT * k)
	var on_t := func(r: Rect2) -> Rect2: return Rect2(tr.position + r.position * k, r.size * k)
	var dice_row: Control = null
	for c in t.get_children():
		if c.has_meta("dice_row"):
			dice_row = c
	var bar: Rect2 = await _piece(full, [h.score_bar], area)
	var dice: Rect2 = await _piece(full, [dice_row], area)
	var dice_shade: Rect2 = shade
	var banner: Rect2 = await _piece(full, [h.banner], area) if st == "purg" else Rect2()
	var g := {}
	g.bar_left = (bar.position.x - inner.position.x) / k
	g.bar_top = (bar.position.y - inner.position.y) / k
	g.bar_right = (inner.end.x - bar.end.x) / k
	g.dice_left = (dice.position.x - inner.position.x) / k
	g.dice_right = (inner.end.x - dice.end.x) / k
	g.dice_bottom = (inner.end.y - dice.end.y) / k
	g.band = (dice.position.y - bar.end.y) / k
	if st == "purg":
		g.bar_banner = (banner.position.y - bar.end.y) / k
		g.banner_dice = (dice.position.y - banner.end.y) / k
	if dice_shade.has_area():
		g.dice_shadow_bottom = (inner.end.y - dice_shade.end.y) / k   # reported only: the dice's shadow is not their ink
	# the bar's words: each label and value against its section's middle, pixels (the total's › separately)
	var words := {}
	var labels: Array = h.score_bar.find_children("*", "Label", true, false)
	var secs := {"DICE LEFT": h.lay.t_pot, "THIS TURN": h.lay.t_mid_sec, "POINTS": h.lay.t_mid_sec, "TOTAL": h.lay.t_total}
	var arrow: Label = null
	for l in labels:
		if l.has_meta("total_arrow"):
			arrow = l
			continue
		var sec: Rect2 = h.lay.t_total
		var name := ""
		if l.has_meta("bar_label"):
			name = str(l.get_meta("bar_label"))
			sec = secs[name]
		elif l.has_meta("pot_value"):
			name = "POT’s value"
			sec = h.lay.t_pot
		elif l.has_meta("score"):
			name = "the number"
			sec = h.lay.t_mid_sec
		elif l.has_meta("from_line"):
			name = "the total"
		else:
			continue
		var ink: Rect2 = await _piece(full, [l], area, WORD_INK)
		var mid: float = on_t.call(sec).get_center().x
		words[name] = [ink, ink.get_center().x - mid, l.text, LABEL_PX if l.has_meta("bar_label") else PX]
	var total_ink: Rect2 = words.get("the total", [Rect2()])[0]
	var arrow_ink: Rect2 = await _piece(full, [arrow], area, WORD_INK) if arrow != null else Rect2()
	for key in g:
		g[key] = snappedf(g[key], 0.1)
	check("%s: every piece drew (bar %s, dice %s, %d words%s)" % [tag, bar.size, dice.size, words.size(), "" if arrow == null else ", the › %s" % arrow_ink.size],
		bar.has_area() and dice.has_area() and words.size() == 6 and words.values().all(func(w): return (w[0] as Rect2).has_area()) and (st != "purg" or banner.has_area())
		and (arrow != null) == (st != "pre" and st != "purg") and (arrow == null or arrow_ink.has_area()))
	# the bar's frame is BAR in (lay.t_bar); its drawn edge lands within a pixel inside it and two over it (the Max's 3.36
	# pixels a point put the frame between pixels)
	check("%s: the bar %.1f, %.1f, %.1f pt from the felt’s left, top and right (12: 1 px under, 2 over)" % [tag, g.bar_left, g.bar_top, g.bar_right],
		[g.bar_left, g.bar_top, g.bar_right].all(func(v): return v >= BAR - 1.0 / k - 0.01 and v <= BAR + 2.0 / k + 0.01))
	for name in words:
		var w: Array = words[name]
		check("%s: %s (‘%s’) %.2f px off its section’s middle (%.1f)" % [tag, name, w[2], w[1], w[3]], absf(w[1]) <= w[3])
	if arrow != null and total_ink.has_area():
		var sec_r: Rect2 = on_t.call(h.lay.t_total)
		var gap_l: float = (arrow_ink.position.x - total_ink.end.x) / k
		var gap_r: float = (sec_r.end.x - arrow_ink.end.x) / k
		g.arrow_from_total = snappedf(gap_l, 0.1)
		g.arrow_from_edge = snappedf(gap_r, 0.1)
		check("%s: the › %.1f pt from the total’s ink and %.1f from TOTAL’s right edge (4 each)" % [tag, gap_l, gap_r], gap_l >= 4.0 - 0.05 and gap_r >= 4.0 - 0.05)
	# centered: from the dice's own frames (a dim die's edge is fainter, so its ink reads narrower than a bright one's)
	var faces: Array = dice_row.get_children().filter(func(c): return c is Control and c.visible and not c.has_meta("row_gap"))
	var row_l: float = (faces[0] as Control).get_global_rect().position.x
	var row_r: float = (faces[-1] as Control).get_global_rect().end.x
	g.dice_off = ((row_l + row_r) / 2.0 - inner.get_center().x) / k
	check("%s: the dice %.1f and %.1f pt from the felt’s sides (32), centered (their frames’ middle %.2f px off the felt’s)" % [tag, g.dice_left, g.dice_right, g.dice_off * k],
		g.dice_left >= ROOM - 0.05 and g.dice_right >= ROOM - 0.05 and absf(g.dice_off * k) <= PX)
	check("%s: the dice %.1f pt from the felt’s bottom (32)" % [tag, g.dice_bottom], g.dice_bottom >= ROOM - 0.05)
	var least: float = h._room_mid_need()
	check("%s: the band %.1f pt from the bar’s ink to the dice’s ink (at least %.1f)" % [tag, g.band, least], g.band >= least - 0.05)
	if st == "purg":
		check("%s: PURGATORY %.1f clear of the bar and %.1f of the dice (8)" % [tag, g.bar_banner, g.banner_dice], g.bar_banner >= PURG_GAP - 0.05 and g.banner_dice >= PURG_GAP - 0.05)
	# the felt's spare height, past what the bar, the band's least and the dice need (_room_need): two thirds to the band
	# (from the frames: the dice's top less the bar's foot, less the band's least), one third under the dice (the dice past
	# their 32, on the pixels); each within 1 pt, and the frames' share (lay.room_third) checked against the table's height
	var spare: float = h.lay.table.size.y - (h._room_need(h.lay.table.size.x) - 0.01)
	var third: float = spare / 3.0
	g.third = snappedf(third, 0.1)
	g.band_spare = snappedf(h.lay.t_dice.position.y - (h.lay.t_bar as Rect2).end.y - least, 0.1)
	g.bottom_third = snappedf(g.dice_bottom - ROOM, 0.1)
	check("%s: the spare %.1f pt: %.1f to the band (two thirds, %.1f), %.1f under the dice (a third, %.1f; each within 1)" % [tag, spare, g.band_spare, 2.0 * third, g.bottom_third, third],
		spare > 1.0 and absf(h.lay.room_third - third) < 0.05 and absf(g.band_spare - 2.0 * third) <= 1.0 and absf(g.bottom_third - third) <= 1.0)
	check("%s: the number %d and the dice %d (56 and 49 at every player count)" % [tag, h.lay.score_pt, h.lay.die], is_equal_approx(h.lay.score_pt, 56.0) and is_equal_approx(h.lay.die, 49.0))
	# Stage 11d3 (Ben's card after 11d2b, "Shorter windows (Rec.)"): the windows give the table what the board needs.
	# Stage 12g: with the bar and the band card's room the iPhone's windows are 106.3 at every count (108 at 4 players
	# before; taller than 108 at 2 and 3 players was checked here until then: handoff_stage_12g.md, open question)
	check("%s: the windows %.1f tall, not under the layout’s floor of 100" % [tag, h.lay.win], h.lay.win >= 100.0)
	var pk := func(r: Rect2) -> Array: return [snappedf(r.position.x / k, 0.1), snappedf(r.position.y / k, 0.1), snappedf(r.size.x / k, 0.1), snappedf(r.size.y / k, 0.1)]
	var wd := {}
	for name in words:
		wd[name] = {"ink": pk.call(words[name][0]), "off_px": snappedf(words[name][1], 0.01), "text": words[name][2]}
	measures.append({"device": dev, "players": n, "state": st, "gaps": g, "pt_k": k, "die": h.lay.die, "score_pt": h.lay.score_pt, "win": h.lay.win,
		"inner": pk.call(inner), "bar": pk.call(bar), "dice": pk.call(dice), "banner": pk.call(banner), "arrow": pk.call(arrow_ink), "words": wd})
	if out != "":
		full.save_png(ProjectSettings.globalize_path("res://build/%s/%s_%dp_%s.png" % [out, dev, n, st]))

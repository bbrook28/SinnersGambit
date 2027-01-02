## Purgatory across the whole screen (Ben's cards "Full screen, End turn on top (Recommended)", 2026-12-25, #110, and
## "Start it (Recommended)", 2026-12-26, #118): on a fall and on a failed escape the Master fills the screen over a dark
## veil, PURGATORY on a dark band in front of him and End turn in front of both. While he watches the escape roll he keeps
## his place on the felt. Played by taps on every screen.
## godot --headless --path . --script res://tests/purgatory_full_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const TEETH := 0.45   # the foot of his upper teeth, a share of his picture's height (bust.png with skull.png on it)
const EYES := 0.312   # his eye sockets


func _initialize() -> void:
	await run("purgatory_full_test", [test_hood, test_fall, test_failed_escape, test_escape, test_reduce_motion, test_skip])


## A roll by seat 0 on this screen, before its first frame; escape: from Purgatory.
func _roll(dev: String, faces: Array, escape := false, reduced := false) -> void:
	await table_at(dev, 0, faces, ["gluttony", "pride", "wrath", "envy"])
	h.s.seats[1].points = 640   # under 700: End turn, not the price of Danse Macabre (tests/toll_test.gd has that)
	h.reduce_motion = reduced
	if escape:
		h.s.seats[0].purgatory = true
		h.s.seats[0].last_roll = [1, 2, 3]
	h.animate = true
	h._refresh()
	if can_tap("ready"):
		tap("ready")
	if escape:
		await _game_wait(h.ANIM_VIEW + h.MASTER_RISE_S + 0.2)
	tap("roll")


## The whole screen, past the safe area.
func _screen() -> Rect2:
	return Rect2(h.global_position - Vector2(h.safe_l, h.safe_t), h.size + Vector2(h.safe_l + h.safe_r, h.safe_t + h.safe_b))


## Steps until he stands over the whole screen at full and the hit's shake and punch are over, for 6 s at most.
func _until_full() -> bool:
	for f in 360:
		await _game_step(1.0 / 60.0)
		var m = h.master_rise
		if m != null and is_instance_valid(m) and m.rise >= 0.999 and m.size.y > _screen().size.y * 0.8 and m.grown >= 0.999 and h.banner.modulate.a >= 0.999 \
				and not h.purg_word.get_child(0).has_meta("shake_home") and h.banner.scale.is_equal_approx(Vector2.ONE):
			return true
	return false


## What is wrong with the picture while he is up, [] if nothing.
func _wrong() -> Array:
	var bad := []
	var scr := _screen()
	var m: Control = h.master_rise
	var r: Rect2 = m.get_global_rect()
	var layer: Control = h.purg_layer
	var kids: Array = layer.get_children()
	var veils: Array = kids.filter(func(c): return c.has_meta("purg_veil"))
	if veils.size() != 1 or not veils[0].get_global_rect().grow(1.0).encloses(scr) or veils[0].self_modulate.a < 0.999:
		bad.append("the veil")
	if not layer.is_ancestor_of(h.banner) or h.purg_word.get_parent() != layer or m.get_parent() != layer or h.btn["pass"].get_parent() != layer:
		return bad + ["not on one layer"]
	if not (veils[0].get_index() < m.get_index() and m.get_index() < h.purg_word.get_index() and h.purg_word.get_index() < h.btn["pass"].get_index()):
		bad.append("the order")
	# over the board and the controls, under every card and the moments
	if not (layer.get_index() > h.buttons.get_parent().get_index() and layer.get_index() < h.card_layer.get_index() and layer.z_index == 0 and h.btn["pass"].z_index == 0):
		bad.append("the layer's place")
	var word: Rect2 = _ink()
	var ink: float = word.position.y
	if r.position.y + r.size.y * TEETH > ink + 1.0:
		bad.append("PURGATORY over his teeth (%.0f px)" % (r.position.y + r.size.y * TEETH - ink))
	if r.position.y + r.size.y * EYES < scr.position.y + 0.05 * scr.size.y or r.end.y < scr.position.y + 0.8 * scr.size.y:
		bad.append("he stands off the screen")
	if absf(r.get_center().x - scr.get_center().x) > 1.0:
		bad.append("not in the middle")
	var bands: Array = h.banner.get_children().filter(func(c): return c.has_meta("purg_band"))
	if bands.size() != 1 or bands[0].get_global_rect().position.x > scr.position.x or bands[0].get_global_rect().end.x < scr.end.x or not bands[0].show_behind_parent:
		bad.append("the band")
	# PURGATORY larger, in the middle, on its line of the board; End turn at its place, live, the Menu beside it (Ben's card "Beside Roll (Recommended)", 2026-12-29); nothing else takes a tap
	var home: Rect2 = _home()
	var want: float = maxf(home.size.x, minf(0.66 * scr.size.x, home.size.x * 72.0 * h.pt_k / _home_fs()))
	if absf(word.size.x - want) > 0.02 * want + 1.0:
		bad.append("PURGATORY %.0f wide, not %.0f" % [word.size.x, want])
	if absf(word.get_center().x - scr.get_center().x) > 1.5 or absf(word.get_center().y - home.get_center().y) > 1.5:
		bad.append("PURGATORY off its place %s" % str(word.get_center() - Vector2(scr.get_center().x, home.get_center().y)))
	if not Rect2(h.global_position, h.size).encloses(word):
		bad.append("PURGATORY past the safe area")
	if word.intersects(h.btn["pass"].get_global_rect()):
		bad.append("PURGATORY over End turn")
	if absf(h.banner.get_global_transform().get_scale().x - 1.0) > 0.01:
		bad.append("PURGATORY is a stretched picture of the smaller letters")
	var b: Control = h.btn["pass"]
	if b.global_position.distance_to(h.global_position + h.lay.bottom.position * h.pt_k) > 1.0 or not can_tap("pass") or b.mouse_filter != Control.MOUSE_FILTER_STOP or b.modulate.a < 0.999:
		bad.append("End turn")
	for c in layer.find_children("*", "Control", true, false):
		if c != b and c != h.help_btn and not b.is_ancestor_of(c) and c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			bad.append("%s takes taps" % c.name)
	return bad


## PURGATORY's capitals on the screen now: their width, their top and foot.
func _ink() -> Rect2:
	var b: Label = h.banner
	var fs: int = b.get_theme_font_size("font_size")
	var w: float = b.get_theme_font("font").get_string_size("PURGATORY", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var cap: Array = h._purg_cap_ink()
	var k: float = h.pt_k * fs / _home_fs()   # the ink's figures are the table's word's, in points
	return b.get_global_transform() * Rect2(b.size.x / 2.0 - w / 2.0, float(cap[0]) * k, w, float(cap[1]) * k)


## The size of its letters on the table, pixels (fpx has the page's scale only while the page is laid out).
func _home_fs() -> int:
	var was: bool = h.pt_on
	h.pt_on = true
	var fs: int = h.fpx(40.0)
	h.pt_on = was
	return fs


## ... and on the table, when he has gone: 40 pt, its capitals midway between the score bar and the dice.
func _home() -> Rect2:
	var fs: int = _home_fs()
	var w: float = h._tight(h.cinzel_bold, fs, 0.2, 0.25).get_string_size("PURGATORY", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var tall: float = float(h._purg_cap_ink()[1]) * h.pt_k
	var at: Vector2 = h.table_node.global_position + Vector2((h.lay.t_band as Rect2).get_center().x, (h.lay.t_mid as Rect2).get_center().y) * h.pt_k
	return Rect2(at - Vector2(w, tall) / 2.0, Vector2(w, tall))


## When he has gone: no veil and no band left, the word and End turn there.
func _left() -> Array:
	var bad := []
	var now: Rect2 = _ink()
	if now.position.distance_to(_home().position) > 1.5 or now.end.distance_to(_home().end) > 1.5 or not h.banner.get_global_transform().get_scale().is_equal_approx(Vector2.ONE):
		bad.append("PURGATORY not back in its place: %s, not %s" % [str(now), str(_home())])
	for c in h.purg_layer.get_children() + h.banner.get_children():
		if (c.has_meta("purg_veil") or c.has_meta("purg_band")) and c.self_modulate.a > 0.0:
			bad.append("dark left")
	if h.banner.modulate.a < 0.999 or not can_tap("pass"):
		bad.append("the word or End turn")
	return bad


## Ben, 2026-12-26: "it highlights the fact that the hood doesn't move when the head does"; card "Hood moves too
## (Recommended)": "The hood and roses tilt with the skull, fading to no movement at the shoulders and violin." Points of
## bust.png (read on a 50 px grid), each with its share of the skull's turn, and how far it goes at the laugh's height.
func test_hood() -> void:
	var M = TableScreen._MasterRise
	var bad := []
	for p in [Vector2(290, 125), Vector2(350, 90), Vector2(400, 55), Vector2(452, 3), Vector2(485, 50), Vector2(550, 85), Vector2(560, 145), Vector2(536, 170), Vector2(385, 160)]:
		if M.hood_share(p) < 0.98:
			bad.append("the hood at %s follows only %.2f" % [str(p), M.hood_share(p)])
	# the bow, the violin past his chin, the shoulders, the hand
	for p in [Vector2(665, 165), Vector2(620, 215), Vector2(590, 262), Vector2(640, 305), Vector2(560, 300), Vector2(520, 268), Vector2(420, 380), Vector2(200, 380), Vector2(300, 420), Vector2(730, 400)]:
		var far: float = (M.hood_bend(p, 1.0, 6.0) - p).length()
		if far > 0.75:
			bad.append("%s moves %.1f px" % [str(p), far])
	# where he is painted, no tear and no fold: neighbors 4 px apart stay between half and one and a half times that apart
	var img: Image = M.BUST.get_image()
	if img.is_compressed():
		img.decompress()
	for y in range(0, 576, 4):
		for x in range(0, 936, 4):
			if img.get_pixel(x, y).a < 0.1:
				continue
			var a: Vector2 = M.hood_bend(Vector2(x, y), 1.0, 6.0)
			var dx: float = (M.hood_bend(Vector2(x + 4, y), 1.0, 6.0) - a).length() / 4.0
			var dy: float = (M.hood_bend(Vector2(x, y + 4), 1.0, 6.0) - a).length() / 4.0
			if bad.size() < 6 and (dx < 0.5 or dx > 1.5 or dy < 0.5 or dy > 1.5):
				bad.append("the picture tears at %d, %d (%.2f, %.2f)" % [x, y, dx, dy])
	check("the hood and roses turn with the skull; the bow, violin and shoulders stay %s" % str(bad), bad.is_empty())
	# his light and his fade reach the picture in the shader's COLOR: moving the hood must leave it alone (2026-12-26: his
	# body stayed at full strength while his skull faded)
	var code: String = M.FOOT_SHADER
	var vert: String = code.substr(code.find("void vertex"), code.find("void fragment") - code.find("void vertex"))
	var arr: Array = M.grid().surface_get_arrays(0)
	var off := 0.0
	for i in arr[Mesh.ARRAY_VERTEX].size():
		var v = arr[Mesh.ARRAY_VERTEX][i]
		off = maxf(off, absf(arr[Mesh.ARRAY_CUSTOM0][i] - M.hood_share(Vector2(v.x + M.BUST.get_width() / 2.0, v.y + M.BUST.get_height()))))
	check("the hood's share is custom data (%.4f off), and moving it leaves his light and fade alone" % off, off < 0.001 and vert != "" and not vert.contains("COLOR") and arr[Mesh.ARRAY_COLOR] == null)
	await _roll("iphone", [1, 2, 3])
	var most := 0.0
	var apart := 0.0
	for f in 360:
		await _game_step(1.0 / 60.0)
		var m = h.master_rise
		if m != null and is_instance_valid(m):
			most = maxf(most, absf(m.hood_deg()))
			apart = maxf(apart, absf(m.hood_deg() - rad_to_deg(m.skull.rotation)))
	check("played: the hood turns %.1f degrees with the skull, never apart from it (%.2f)" % [most, apart], absf(most - h.MASTER_HEAD_DEG) < 0.05 and apart < 0.01)
	_game_release()
	TableScreen.fake_device = ""


func test_fall() -> void:
	for dev in TableScreen.DEVICES:
		await _roll(dev, [1, 2, 3])
		var early: bool = h.btn["pass"].mouse_filter == Control.MOUSE_FILTER_IGNORE   # the reveal's tap goes through it
		var full: bool = await _until_full()
		var bad: Array = _wrong() if full else ["never full screen"]
		check("%s fall: he fills the screen, PURGATORY and End turn in front %s" % [dev, str(bad)], bad.is_empty())
		await _game_step(h.MASTER_LAUGH_S + h.MASTER_HOLD_S + h.MASTER_SINK_S + 0.5)
		var after: Array = _left() if full else ["never full screen"]
		check("%s fall: the dark goes with him %s, End turn takes no tap until the dice land (%s)" % [dev, str(after), str(early)], after.is_empty() and early)
		_game_release()
	TableScreen.fake_device = ""


func test_failed_escape() -> void:
	for dev in ["iphone", "iphone_side", "duo_folded", "duo_folded_side", "duo_open_side", "ipad", "ipad_side", "mini_half"]:
		await _roll(dev, [6, 4, 6], true)
		var m: Control = h.master_rise
		var from: Rect2 = m.get_global_rect()
		var small: Rect2 = h._master_rect()
		var kept: bool = from.position.distance_to(h.table_node.global_position + small.position * h.pt_k) < 1.0 and absf(from.size.x - small.size.x * h.pt_k) < 1.0
		await _game_step(maxf(0.0, h.reveal_at - 0.05))
		kept = kept and m.size.is_equal_approx(from.size)
		var full: bool = await _until_full()
		var bad: Array = _wrong() if full else ["never full screen"]
		check("%s failed escape: he watches the dice from the felt (%s), then fills the screen %s" % [dev, str(kept), str(bad)], kept and bad.is_empty())
		await _game_step(h.MASTER_LAUGH_S + h.MASTER_HOLD_S + h.MASTER_SINK_S + 0.5)
		var after: Array = _left() if full else ["never full screen"]
		check("%s failed escape: the dark goes with him %s" % [dev, str(after)], after.is_empty())
		_game_release()
	TableScreen.fake_device = ""


## The escape: he stays on the felt; his smoke leaves across the whole screen, under FREE.
func test_escape() -> void:
	for dev in ["iphone", "duo_open_side", "ipad"]:
		await _roll(dev, [2, 5, 6], true)
		var w: float = h.master_rise.size.x
		var wide := false
		for f in 240:
			await _game_step(1.0 / 60.0)
			for c in h.purg_layer.get_children():
				if c.has_meta("purg_smoke") and c.get_global_rect().position.x <= _screen().position.x and c.get_global_rect().end.x >= _screen().end.x:
					wide = true
		var m = h.master_rise
		check("%s escape: he keeps his size on the felt, smoke across the whole screen (%s)" % [dev, str(wide)],
			wide and m != null and is_instance_valid(m) and is_equal_approx(m.size.x, w) and m.get_parent() == h.table_node)
		_game_release()
	TableScreen.fake_device = ""


## Reduce Motion (Ben's card "Keep fades, drop moves"): he fades out small and in large; he never grows, no smoke.
func test_reduce_motion() -> void:
	await _roll("iphone", [6, 4, 6], true, true)
	var sizes := {}
	var smoke := 0
	var seen_mid := false
	for f in 150:
		await _game_step(1.0 / 60.0)
		var m = h.master_rise
		if m == null or not is_instance_valid(m):
			break
		sizes[int(m.size.x)] = true
		seen_mid = seen_mid or (m.fade > 0.0 and m.fade < 1.0)
		smoke += h.purg_layer.get_children().filter(func(c): return c.has_meta("purg_smoke")).size()
	check("reduce motion, failed escape: two sizes only (%s), a fade between them (%s), no smoke (%d)" % [str(sizes.keys()), str(seen_mid), smoke], sizes.size() == 2 and seen_mid and smoke == 0)
	_game_release()
	TableScreen.fake_device = ""


## A tap sends him back on a later fall (Stage 10b4): the dark goes at once with him.
func test_skip() -> void:
	await _roll("iphone", [1, 2, 3])
	h.master_falls = 2
	var full: bool = await _until_full()
	var sent: bool = h.master_skip()
	var after: Array = _left() if full else ["never full screen"]
	check("a tap on a later fall sends him and the dark back at once (%s) %s" % [str(sent), str(after)], full and sent and after.is_empty())
	_game_release()
	TableScreen.fake_device = ""

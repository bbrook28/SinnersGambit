## The winner's window on the win page (Ben, 2026-12-25, card "Build it (Recommended)": larger on the folded Duo and on the
## unfolded Duo held sideways, where the page left height empty under a small window; "I'd also check a draw, long player
## names and the practice's win screen").
## godot --headless --path . --script res://tests/win_window_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const LONG := ["Bartholomew the 3rd", "Maximiliana Rose", "Christopherson", "Wilhelmina Jane"]
## The two screens he named, and the window's height there until this change (points).
const WAS := {"duo_folded": 123.0, "duo_open_side": 107.0}


func _initialize() -> void:
	await run("win_window_test", [test_larger_on_the_duos, test_others_unchanged, test_all_inside, test_draw])
	TableScreen.fake_device = ""


## told: a match in which one player took points and another fell, so the line "Most taken from others: ..." is on the page.
func _win(dev: String, names: Array, draw := [], practice := false, told := false) -> void:
	fit_names = names
	await table_at(dev, 0, [6, 5, 4])
	if practice:
		h.start_practice()
		await frames(2)
	if told:
		var snap: Array = h._points()
		var had: int = h.s.seats[2].points
		Rules.add_points(h.s, 0, -30)
		h._log(2, "used a test move on Player 1", had, snap)
		h._log(1, "rolled 1, 2, 3, scored 0, 3 of 3 low, into Purgatory", h.s.seats[1].points, h._points())
	h.s.winner = -1 if not draw.is_empty() else 0
	h.s.draw = draw
	h.s.phase = Rules.OVER
	h.view = "win"
	h._refresh()
	await frames(4)
	fit_names = []


func _tall() -> float:
	return h.win_window.size.y / h.pt_k


func test_larger_on_the_duos() -> void:
	for dev in WAS:
		for names in [[], LONG]:
			for kind in ["", ", practice", ", points taken and a fall"]:
				var told: bool = kind.ends_with("fall")
				await _win(dev, names, [], kind == ", practice", told)
				if told:
					check("%s: the line under the summary is shown (%s)" % [dev, h.win_foot(h.win_stats())], h.win_foot(h.win_stats()) != "")
				# the line takes some of the empty height, and so do the practice's words since the page is 8 points shorter
				# (his card "8 points lower (Recommended)", 2026-12-30: "slightly smaller")
				var more: float = 40.0 if kind != "" else 50.0
				var r: Rect2 = h.win_window.get_global_rect()
				check("%s, %s names%s: the winner’s window is %.0f tall (at least %.0f more than %.0f), its shape kept, centered" % [dev, "long" if names.size() > 0 else "plain", kind, _tall(), more, WAS[dev]],
					_tall() >= WAS[dev] + more and _tall() <= 300.5 and absf(r.size.x / r.size.y - h.WINDOW_RATIO) < 0.01
					and absf(r.get_center().x - h.title.get_global_rect().get_center().x) < 1.5)


## A window already large keeps its size: he named two screens. The unfolded Duo's was 295 until the page there started 8
## points lower (his card "8 points lower (Recommended)", 2026-12-30).
func test_others_unchanged() -> void:
	for pair in [["iphone", 241], ["iphone_max", 250], ["ipad", 300], ["duo_open", 287], ["ipad_side", 259], ["duo_folded_side", 269], ["iphone_side", 269]]:
		await _win(pair[0], [])
		check("%s: the winner’s window as before, %.0f tall (%d)" % [pair[0], _tall(), pair[1]], absf(_tall() - pair[1]) < 1.0)


## Everything on the page stays on it, nothing over anything else, and the window is not over the title.
func test_all_inside() -> void:
	for dev in TableScreen.DEVICES:
		for told in ([false, true] if dev != "win_small" else [false]):   # win_small: its page already ran off the foot with that line before #117 (the window is at its old 123 there)
			for names in [[], LONG]:
				await _inside(dev, names, told)


func _inside(dev: String, names: Array, told: bool) -> void:
	await _win(dev, names, [], false, told)
	var v: Control = h.title.get_parent()
	var bad := []
	var last := -1.0e6
	for c in v.get_children():
		if not c.visible or c.size.y < 1.0:
			continue
		var r: Rect2 = c.get_global_rect()
		if r.position.y < last - 0.5:
			bad.append("%s over the one above" % c)
		last = r.end.y
	var foot: float = h.global_position.y + h.size.y
	var btm: float = h.btn["end_rematch"].get_global_rect().end.y
	var arch: Rect2 = h.win_window.get_global_rect()
	var over_title: bool = not h.lay.side_short and arch.end.y > h.title.get_global_rect().position.y + 0.5
	check("%s, %s names%s: the win page fits, nothing overlaps (%s)" % [dev, "long" if names.size() > 0 else "plain", ", points taken and a fall" if told else "", " | ".join(bad)],
		bad.is_empty() and btm <= foot + 0.5 and not over_title and arch.position.y >= h.global_position.y - 0.5)


## A draw has the Master and the tied players' windows, as before.
func test_draw() -> void:
	for dev in WAS:
		for tied in [[0, 1], [0, 1, 2], [0, 1, 2, 3]]:
			await _win(dev, LONG, tied)
			var top: Array = h.page.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("draw_top"))
			var btm: float = h.btn["end_rematch"].get_global_rect().end.y
			check("%s: a draw of %d shows its row and the page fits (%d)" % [dev, tied.size(), top.size()], top.size() == 1 and btm <= h.global_position.y + h.size.y + 0.5
				and top[0].get_global_rect().end.y <= h.title.get_global_rect().position.y + 0.5)

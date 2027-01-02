## The final round's bar (Ben, 2026-12-25, card "Red (Recommended)": red "with a metal rim to match the other signs", the
## number to beat large): red plate, the round plaque's rim, as tall as the Menu, its words whole on every screen.
## godot --headless --path . --script res://tests/final_bar_test.gd
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("final_bar_test", [test_look, test_words, test_fits])
	TableScreen.fake_device = ""


## Player `seat` on 1040, the final round's leader; Player 1 to play.
func _final(dev: String, seat: int, names := []) -> void:
	fit_names = names
	await table_at(dev, 0, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func():
		h.s.seats[seat].points = 1040)
	await frames(2)
	fit_names = []


func test_look() -> void:
	for dev in ["iphone", "duo_folded", "duo_open_side", "ipad"]:
		await _final(dev, 1)
		var sb = h.final_box.get_theme_stylebox("panel")
		var plaque = h.round_plaque.get_theme_stylebox("panel")
		check("%s: the bar is the red plate in the round sign’s metal rim (%s)" % [dev, sb.piece], h.final_box.is_visible_in_tree() and sb.piece == "inset_danger" and sb.rim != null
			and sb.rim_tone.is_equal_approx(plaque.rim_tone))
		var bar: float = h.final_box.size.y / h.pt_k
		check("%s: as tall as its place beside the Menu (%.1f of %.1f)" % [dev, bar, h.lay.round.size.y], absf(bar - h.lay.round.size.y) < 0.5)
		# 20 and 13 in the layout's points, or in the device's own where the page is drawn under 1:1 (fpx, ui/table/shared.gd)
		var unit: float = maxf(h.pt_k, h.real_k)
		check("%s: the number is larger than DANSE MACABRE (%d over %d)" % [dev, h.final_beat.get_theme_font_size("font_size"), h.final_label.get_theme_font_size("font_size")],
			absf(h.final_beat.get_theme_font_size("font_size") / unit - 20.0) < 0.6 and absf(h.final_label.get_theme_font_size("font_size") / unit - 13.0) < 0.6)


func test_words() -> void:
	await _final("iphone", 1)
	check("another leads: %s / %s" % [h.final_label.text, h.final_beat.text], h.final_label.text == "DANSE MACABRE" and h.final_beat.text == "BEAT 1040")
	await _final("iphone", 0)
	check("on the leader’s own turn: %s / %s" % [h.final_label.text, h.final_beat.text], h.final_label.text == "DANSE MACABRE" and h.final_beat.text == "YOU LEAD")
	await table_at("iphone", 0, [6, 5, 4])
	check("no final round: the bar is hidden, the round’s sign is up", not h.final_box.visible and h.round_plaque.visible)


func test_fits() -> void:
	for dev in TableScreen.DEVICES:
		for lead in [0, 1]:
			await _final(dev, lead)
			var box: Rect2 = h.final_box.get_global_rect()
			var words: Rect2 = h.final_label.get_global_rect().merge(h.final_beat.get_global_rect())
			check("%s: DANSE MACABRE keeps both its words (‘%s’), the number larger than them (%.1f over 13)" % [dev, h.final_shown, h.final_beat.get_theme_font_size("font_size") / h.pt_k],
				h.final_label.text == "DANSE MACABRE" and h.final_beat.get_theme_font_size("font_size") / h.pt_k > 14.0)
			check("%s: ‘%s’ inside the bar with room (%.1f of %.1f), clear of the menu's lines" % [dev, h.final_shown, words.size.x / h.pt_k, box.size.x / h.pt_k],
				words.position.x >= box.position.x + 7.5 * h.pt_k and words.end.x <= box.end.x - 7.5 * h.pt_k and words.position.y >= box.position.y - 0.5 and words.end.y <= box.end.y + 0.5
				and words.end.x <= h.help_btn.get_global_rect().end.x - h.SIGN_LINES * h.pt_k + 0.5 and not box.intersects(h.table_node.get_global_rect()))

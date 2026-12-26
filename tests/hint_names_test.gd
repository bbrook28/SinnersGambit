## #118: typed names in the message bar: whole where the message fits its two lines, else the short names of the plates
## (Ben's card "Only when needed (Recommended)", 2026-12-26). Its own file, beside cpu_shows_test.gd (whose checks it
## uses), to keep each under run_all.sh's time limit.
## godot --headless --path . --script res://tests/hint_names_test.gd [-- only=test_name]
extends "res://tests/cpu_shows_test.gd"


func _initialize() -> void:
	await run("hint_names_test", [
		test_short_only_when_needed,
		test_names_swapped_whole,
		test_real_names_reasons,
		test_real_names_others,
		test_widest_names_reasons,
		test_widest_names_others,
	])


func _bar_says(w: String) -> String:
	h.flash_line = w
	h._refresh()
	await process_frame
	return h.title.text.replace("\u00A0", " ").replace("\n", " ")


func test_short_only_when_needed() -> void:
	fit_names = ["Matthew", "Benjamin", "Mohammed", ""]
	var die := "Your die copied %s 6 as a 5. You’re in Purgatory. Roll a 1, 2 or 3 to get out."
	for row in [["duo_folded_side", "MOH’s"], ["ipad", "Mohammed’s"]]:
		await table_at(row[0], 0, [6, 5, 4])
		h.glance_from = [2, 6]
		var w: String = h.roll_line({"faces": [1, 2, 2], "glance": 5, "purgatory": true})
		h.glance_from = []
		var got: String = await _bar_says(w)
		check("%s: a die copied from Mohammed: ‘%s’" % [row[0], got], got == die % row[1])
		h.flash_line = ""
	fit_names = []
	TableScreen.fake_device = ""


## Whole names only, never a word inside another or an ability's name; the plates' own short names.
func test_names_swapped_whole() -> void:
	for row in [
		[["Benjamin", "Benedict", "", ""], "Player 4 uses Vengeful Strike on Benjamin.", "Player 4 uses Vengeful Strike on BE1."],
		[["Strike", "", "", ""], "Player 4 uses Vengeful Strike on Strike.", "Player 4 uses Vengeful Strike on STR."],
		[["Annabel", "Anna", "", ""], "Annabel’s die beat Anna.", "AN1’s die beat AN2."],
		[["Roll", "", "", ""], "Rolls: Roll rolled.", "Rolls: ROL rolled."],
		[["Matthew", "Matthew", "", ""], "Your die copied Matthew’s 6.", "Your die copied MAT’s 6."],
		[["A.*b(c", "Bo", "", ""], "A.*b(c and Bo and you.", "A.* and BO and you."],
		[["", "", "", ""], "Player 4 uses Feast.", "Player 4 uses Feast."],
	]:
		fit_names = row[0]
		await table_at("ipad", 0, [6, 5, 4])
		h.player_names = row[0].duplicate()
		check("Short names: ‘%s’ is ‘%s’" % [row[1], h.short_names(row[1])], h.short_names(row[1]) == row[2])
	fit_names = []
	TableScreen.fake_device = ""


func test_real_names_reasons() -> void:
	fit_names = ["Matthew", "Benjamin", "Mohammed", ""]
	await test_reason_fits()
	fit_names = []


func test_real_names_others() -> void:
	fit_names = ["Matthew", "Benjamin", "Mohammed", ""]
	await test_other_lines_fit()
	fit_names = []


## Eight of the widest letters, the most a name can take.
func test_widest_names_reasons() -> void:
	fit_names = ["WWWWWWWW", "MMMMMMMM", "WMWMWMWM", ""]
	await test_reason_fits()
	fit_names = []


func test_widest_names_others() -> void:
	fit_names = ["WWWWWWWW", "MMMMMMMM", "WMWMWMWM", ""]
	await test_other_lines_fit()
	fit_names = []

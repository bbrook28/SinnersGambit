## #118: typed names in the message bar: whole where the message fits its two lines, else the short names of the plates
## (Ben's card "Only when needed (Recommended)", 2026-12-26). Its own file, beside cpu_shows_test.gd (whose checks it
## uses), to keep each under run_all.sh's time limit.
## godot --headless --path . --script res://tests/hint_names_test.gd [-- only=test_name]
extends "res://tests/cpu_shows_test.gd"


func _initialize() -> void:
	await run("hint_names_test", [
		test_short_only_when_needed,
		test_names_swapped_whole,
		test_short_before_dropping,
		test_free_lines,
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
	var die := "Your die copied %s 6 as a 5. You’re in Purgatory. Roll a 1, 2, or 3 to get out."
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


## A result drops its cost or Superiority sentence only where the line is still too long with the short names (Ben's card
## "Short name first (Recommended)", 2026-12-26, #118), at every letter size the bar may take (2027-01-01).
func test_short_before_dropping() -> void:
	for nm in ["Mohammed", "WWWWWWWW"]:
		fit_names = ["Matthew", nm, "", ""]
		for dev in TableScreen.DEVICES:
			await table_at(dev, 0, [6, 5, 4], ["gluttony", "pride", "greed", "lust"])
			var bad := []
			for r in [{"key": "bite", "gross": 50, "stolen": 50}, {"key": "aura", "gross": 10}, {"key": "charm"}, {"key": "strike", "gross": 0, "choice": "die"}, {"key": "whisper", "gave": 1, "got": 6, "gross": 60, "paid": 0}]:
				r.merge({"by": 0, "target": 1, "superiority": [1]})
				var parts: Array = h.line_parts(r, r.key, r.key)
				var got: String = await _bar_says(h.paid_line(r, r.key, r.key))
				var want := ""
				var holds := func(w: String) -> bool: return h.title.get_meta("sizes").any(func(fs): return h.hint_lines(w, fs) <= 2)
				for drop in [0, 1, 2]:
					want = "".join(parts.filter(func(p): return int(p[1]) == 0 or int(p[1]) > drop).map(func(p): return str(p[0])))
					if holds.call(want):
						break
					want = h.short_names(want)
					if holds.call(want):
						break
				if got != want.replace("\u00A0", " ") or h.title.get_line_count() > 2:
					bad.append([got, want])
				if dev == "duo_folded_side" and nm == "Mohammed" and r.key == "bite" and got != "You stole 50 from MOH. You lose 20 to MOH’s Superiority. It cost you 20.":
					bad.append(got)
			h.flash_line = ""
			check("%s, %s: the short name before a dropped sentence %s" % [dev, nm, str(bad)], bad.is_empty())
	fit_names = []
	TableScreen.fake_device = ""


## The free attacks' reasons (Ben's card "Use all five (Recommended)", 2026-12-26, #118), whole on every screen.
func test_free_lines() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4], ["gluttony", "pride", "greed", "lust"])
		for i in 4:
			h.s.seats[i].points = [500, 600, 400, 300][i]
		var why: String = h.free_why("bite")
		var off := ""
		await _bar_says(why)
		off = _hint_off(why)
		h.flash_line = ""
		check("%s: ‘%s’, ‘%s’ %s" % [dev, why, h.free_reason("bite"), off], why == "Bite is free because you’re within 150 points of the leader." and h.free_reason("bite") == "Free: you’re within 150 points of the leader." and off == "")
	var c: Dictionary = h.s.cfg
	h.s.seats[1].points = 10
	check("A player who can’t pay: ‘%s’" % Rules.block(h.s, "deal", {"target": 1, "choice": "points"}), Rules.cannot_pay_text(c) == "They don’t have 50 points." and h._short("deal", Rules.cannot_pay_text(c)) == "Can’t pay")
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

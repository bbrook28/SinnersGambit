## The banner under FREE ATTACKS when a roll brings a player close enough to the leader for an attack to turn free: "Within
## 150 points of the leader: Bite is free.", with today's shorter words only where those do not fit (Ben's card
## 'Add "points" (Recommended)', 2026-12-26, #119). Played by taps on every screen, for each ability that can turn free.
## godot --headless --path . --script res://tests/free_banner_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const SINS := {"strike": "wrath", "aura": "sloth", "superiority": "pride", "bite": "gluttony"}
const NAMES := {"strike": "Strike", "aura": "Aura", "superiority": "Superiority", "bite": "Bite"}
const SIDE_ROOM := 13.0   # points


func _initialize() -> void:
	await run("free_banner_test", [test_near_the_leader, test_final_round])


## The bar's words once a roll has made the attack free, from seat 0's points before it and the leader's.
func _banner(dev: String, key: String, mine: int, top: int) -> String:
	var sins: Array = [SINS[key]]
	for sin in ["greed", "lust", "envy"]:
		sins.append(sin)
	await table_at(dev, 0, [6, 6, 5], sins, func():
		var pts := [mine, top, 300, 300]
		for i in 4:
			h.s.seats[i].points = pts[i])
	tap("roll")
	await process_frame
	await process_frame
	return h.title.text.replace("\u00A0", " ").replace("\n", " ")


func test_near_the_leader() -> void:
	check("the four abilities that can turn free are the ones played here", SINS.keys() == Rules.FREE_KEYS)
	for dev in TableScreen.DEVICES:
		var bad := []
		var short := []
		for key in Rules.FREE_KEYS:
			var got: String = await _banner(dev, key, 350, 650)   # under 700, where all four are free for everyone
			var whole := "Within 150 points of the leader: %s is free." % NAMES[key]
			var fits: bool = h.hint_fits(whole)
			if not fits:
				short.append(key)
			var want := whole if fits else "Within 150 of the leader: %s is free." % NAMES[key]
			var heads: Array = free_heads().filter(func(c): return c.is_visible_in_tree())
			# one line, its words at least SIDE_ROOM from the strip's sides (HINT_PAD but where the shorter words need a little of it)
			var side: float = (h.title.size.x - h.title.get_theme_font("font").get_string_size(got, HORIZONTAL_ALIGNMENT_LEFT, -1, h.title.get_theme_font_size("font_size")).x) / 2.0 / h.pt_k
			if got != want or heads.size() != 1 or h.title.get_line_count() != 1 or side < SIDE_ROOM:
				bad.append([key, got, want, heads.size(), h.title.get_line_count(), snappedf(side, 0.1)])
			var sb: StyleBox = h.title.get_theme_stylebox("normal")
			h._free_head_off()
			if absf(sb.get_content_margin(SIDE_LEFT) - h.HINT_PAD * h.pt_k) > 0.1 or absf(sb.get_content_margin(SIDE_RIGHT) - h.HINT_PAD * h.pt_k) > 0.1:
				bad.append([key, "the bar's own side room is not back after the banner"])
		check("%s: the banner says points where that fits (today's words for %s) %s" % [dev, str(short), str(bad)], bad.is_empty())
		if dev in ["iphone", "duo_folded"]:
			check("%s: all four whole" % dev, short.is_empty())
		if dev == "duo_folded_side":
			check("%s: too narrow for any of them" % dev, short.size() == 4)
	TableScreen.fake_device = ""


## A roll that brings a player to 700 or more starts Danse Macabre, where every attack is free (Ben's card "A player
## reached 700 (Recommended)", 2026-12-29). The bar says so in its own words, with no FREE ATTACKS over them (his card
## "Approve the list (Recommended)", 2027-01-01, line 29).
func test_final_round() -> void:
	for key in Rules.FREE_KEYS:
		var got: String = await _banner("iphone", key, 940, 700)
		check("Danse Macabre: %s" % got, got == "%s is free in Danse Macabre." % NAMES[key]
			and free_heads().filter(func(c): return c.is_visible_in_tree()).is_empty())
	TableScreen.fake_device = ""

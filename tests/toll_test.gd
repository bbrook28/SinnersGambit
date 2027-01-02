## The price of being sent to Purgatory in Danse Macabre, on the screen (Ben's cards, 2026-12-29: "Same turn, after he
## leaves (Recommended)", "Bigger, on the table"; then his "I like the bigger buttons better"): large on the table over the
## dice once the Master has gone, for a person and a computer player. The rules themselves: tests/danse_rules_test.gd. The table's helpers and the save's are cpu_screen_test.gd's.
## godot --headless --path . --script res://tests/toll_test.gd [-- only=test_name]
extends "res://tests/cpu_screen_test.gd"

const SIZES := ["iphone", "iphone_side", "duo_folded", "duo_folded_side", "duo_open", "duo_open_side", "ipad", "ipad_side"]
const DT := 1.0 / 60.0
const SINS := ["gluttony", "wrath", "envy", "pride"]   # Player 2 not Lust, who swaps before a roll scores


func _initialize() -> void:
	await run("toll_test", [test_sizes, test_die, test_points, test_spark, test_spark_beat, test_early_taps, test_skip, test_reduce_motion, test_off, test_everyday, test_escape_free, test_continue, test_cpu, test_cpu_die])


## Player 1 (830 points before the change of seat 1) rolls these dice with motion on.
func _fall(dev: String, faces := [1, 2, 3, 3], points := 830) -> void:
	await table_at(dev, 1, faces, SINS)
	h.s.seats[1].points = points
	in_danse()
	h.animate = true
	h._refresh()
	tap("roll")


## Headless the window is 64 x 64, and a finger’s tap outside it reaches no button.
func _tap_at(at: Vector2) -> void:
	root.size = Vector2i(1080, TALL)
	await finger(at)


func _shown() -> bool:
	return h.toll_row != null and is_instance_valid(h.toll_row) and h.toll_row.modulate.a >= 0.999


func _up() -> bool:
	return can_tap("toll_die") and _shown() and h.btn.toll_die.mouse_filter == Control.MOUSE_FILTER_STOP


func _roses() -> float:
	var a = h.table_node.get_node("surface_art").material.get_shader_parameter("rose_a")
	return 1.0 if a == null else a


func _cleared() -> bool:
	return h.tray.modulate.a <= 0.001 and _roses() <= 0.001 and (h.banner == null or not h.banner.visible)


func _back() -> bool:
	return h.tray.modulate.a >= 0.999 and _roses() >= 0.999 and (h.banner == null or (h.banner.visible and h.banner.self_modulate.a >= 0.999))


func _master_up() -> bool:
	return h.master_rise != null and is_instance_valid(h.master_rise) and h.master_rise.rise > 0.0


## Steps to the choice, and what was wrong on the way: any sign of it, or a tap taken, while the Master is up.
func _to_choice() -> Array:
	var bad := []
	var saw := [false]
	var t: float = await _until(func():
		if _master_up():
			saw[0] = true
			if h.toll_row != null and (h.toll_row.modulate.a > 0.0 or h.btn.toll_points.mouse_filter == Control.MOUSE_FILTER_STOP) and bad.is_empty():
				bad.append("the choice shows while he is up (%.2f)" % h.master_rise.rise)
		return _up(), 15.0, DT)
	if not saw[0]:
		bad.append("the Master never came")
	if t < 0.0:
		bad.append("the choice never came in")
	elif _master_up():
		bad.append("he is still up")
	return [t, bad]


## Both buttons between the score bar and the dice's foot, unseen while the Master is up, at least 44 points tall,
## their words inside them, the dice, the roses, PURGATORY and End turn gone.
func test_sizes() -> void:
	for dev in SIZES:
		await _fall(dev)
		var got: Array = await _to_choice()
		var t: float = got[0]
		var bad: Array = got[1]
		if t < 0.0:
			check("%s: the choice comes in" % dev, false)
			continue
		var a: Rect2 = h.btn.toll_die.get_global_rect()
		var b: Rect2 = h.btn.toll_points.get_global_rect()
		var place := Rect2(h.table_node.global_position + h.lay.t_toll.position * h.pt_k, h.lay.t_toll.size * h.pt_k)
		if not place.grow(1.0).encloses(a) or not place.grow(1.0).encloses(b):
			bad.append("outside their place %s: %s %s" % [place, a, b])
		if a.intersects(b) or absf(a.size.x - b.size.x) > 1.0:
			bad.append("not two equal buttons side by side")
		if a.size.y < 80.0 * h.pt_k:   # 90 until the larger words took height from the table (2027-01-01)
			bad.append("%.1f points tall" % (a.size.y / h.pt_k))
		if not _cleared():
			bad.append("the dice, the roses or PURGATORY are there too")
		var die: Rect2 = h.toll_row.get_meta("die_art").get_global_rect()
		var num: Rect2 = h.toll_row.get_meta("points_art").get_global_rect()
		if not a.encloses(die) or not b.encloses(num) or h.toll_row.get_meta("points_art").text != "−50":
			bad.append("the die or the −50 is not whole on its button: %s %s" % [die, num])
		for l in h.btn.toll_die.find_children("*", "Label", true, false):
			if l.get_global_rect().intersects(die.grow(-1.0)):
				bad.append("words over the die")
		if can_tap("pass"):
			bad.append("End turn is there too")
		for k in ["toll_die", "toll_points"]:
			for l in h.btn[k].find_children("*", "Label", true, false):
				var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				if w > h.btn[k].size.x - 12.0 * h.pt_k or not h.btn[k].get_global_rect().grow(1.0).encloses(l.get_global_rect()):
					bad.append("‘%s’ %.0f wide of %.0f, at %s in %s" % [l.text, w, h.btn[k].size.x, l.get_global_rect(), h.btn[k].get_global_rect()])
		check("%s: the two buttons, in after %.2f s %s" % [dev, t, bad], bad.is_empty())


func test_die() -> void:
	await _fall("iphone")
	await _until(_up, 12.0, DT)
	var bar: String = h.title.text.replace("\u00A0", " ").replace("\n", " ")
	check("the bar says the price (‘%s’)" % bar, bar == "You were sent to Purgatory. The Master takes a die or 50 points.")
	var on: Rect2 = h.toll_row.get_meta("die_art").get_global_rect()
	await _tap_at(centre("toll_die"))
	await _game_step(0.1)
	check("a die: 4 to 3, the points stay (%d, %d)" % [h.s.seats[1].dice, h.s.seats[1].points], h.s.seats[1].dice == 3 and h.s.seats[1].points == 830)
	var burns: Array = h.embers_now().filter(func(e): return e.get_meta("ember") == "burn")
	check("... it burns away on its button", burns.size() == 1 and burns[0].get_global_rect().has_point(on.get_center()) and h.toll_out.get_meta("die_art").modulate.a == 0.0)
	check("... the dice still out of view", _cleared())
	var back: float = await _until(_back, 3.0, DT)
	await _game_step(0.05)
	check("... then the three dice, the roses and PURGATORY are back (%.2f s), the buttons gone" % back, back >= 0.0 and h.tray.get_child_count() == 3 and h.table_node.find_children("TollChoice*", "", true, false).is_empty())
	check("... the log says so", _log_lines()[-1].contains("gave the Master a die"))
	await _until(func(): return can_tap("pass"), 3.0, DT)
	check("... and End turn is back, the choice gone", can_tap("pass") and not h.btn.has("toll_die"))
	await _game_step(0.6)
	await _tap_at(centre("pass"))
	await _game_step(0.1)
	check("... and ends the turn", h.s.turn == 2)


func embers() -> int:
	return h.embers_now().filter(func(e): return e.get_meta("ember") == "burn").size()


func test_points() -> void:
	await _fall("iphone")
	await _until(_up, 12.0, DT)
	await _tap_at(centre("toll_points"))
	await _game_step(0.1)
	check("50 points: 830 to 780, the dice stay (%d, %d)" % [h.s.seats[1].points, h.s.seats[1].dice], h.s.seats[1].points == 780 and h.s.seats[1].dice == 4)
	check("... nothing burns", embers() == 0)
	check("... the log says so", _log_lines()[-1].contains("gave the Master 50 points"))
	var steps: Array = h.turn_steps
	check("... and so does the score ledger (%s)" % str(steps), steps.size() > 0 and int(steps[-1][1]) == -50)
	check("... and THIS TURN reads it (%s)" % h.score_label.text, h.score_label.text == "−50")
	await _until(func(): return can_tap("pass"), 3.0, DT)
	check("... End turn is back", can_tap("pass"))


## Wrath's Spark of Rage on the roll while the price is owed: the dice are back for the reroll, then the buttons again.
func test_spark() -> void:
	await table_at("iphone", 1, [1, 2, 3, 6], ["wrath", "gluttony", "lust", "pride"])
	h.s.danse = true
	h.s.danse_turns.fill(1)   # no card at the turn's start: tap() below presses Roll past it, a finger cannot (danse_words_test)
	for i in [2, 3]:
		h.s.seats[i].last_roll = [1, 2, 3]   # no other roll Spark could take
	h.animate = true
	h._refresh()
	tap("roll")
	await _until(_up, 12.0, DT)
	check("owed, the buttons in, Spark still offered on the 6", h.s.toll and _cleared() and h.spark_named(0) == 1)
	h.rng.queue = [2]
	h._on_spark_named(0, 1)
	await _game_step(0.3)
	check("the reroll: the dice in view, the buttons out and off", h.tray.modulate.a >= 0.999 and not _up() and h.btn.toll_die.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	var t: float = await _until(_up, 6.0, DT)
	check("... then the buttons are back (%.2f s), the die on it the one owed" % t, t >= 0.5 and _cleared() and Rules.toll_index(h.s) == 3)
	await _tap_at(centre("toll_points"))
	check("... and one can be paid", not h.s.toll)


## A computer player owes while a person's Wrath is asked to Spark its roll: the dice they decide on stay in view, the
## buttons come after.
func test_spark_beat() -> void:
	await _cpu_table(["gluttony", "pride", "lust", "wrath"], [710, 200, 200, 400], 3, [1, 2, 3, 6])
	h.s.seats[0].dice = 4
	h.animate = true
	h._refresh()
	var up: float = await _until(func(): return h.spark_beat, 15.0, DT)
	check("asked to Spark while the price is owed (%.2f s): the dice in view, no buttons" % up, up >= 0.0 and h.s.toll and h.toll_row == null and h.tray.modulate.a >= 0.999 and _roses() >= 0.999)
	await _until(func(): return not h.spark_beat, 5.0, DT)
	var t: float = await _until(_shown, 3.0, DT)
	check("... then the buttons are in (%.2f s)" % t, t >= 0.0 and h.s.toll and _cleared())
	await _until(func(): return not h.s.toll, 15.0, DT)
	check("... and it pays", not h.s.toll)


## Fast taps at one place from the roll on: none of them pays before the choice is seen.
func test_early_taps() -> void:
	await _fall("iphone")
	var then: Dictionary = h._page_with("toll")   # the places the page takes for the price
	var at: Vector2 = h.global_position + (then.table.position + then.t_toll.position + then.t_toll.size * Vector2(0.25, 0.5)) * h.pt_k   # on "Lose a die"
	var paid_unseen := false
	for i in 40:
		var seen: bool = _up()
		await _tap_at(at)
		if not seen and not h.s.toll:
			paid_unseen = true
		if not h.s.toll:
			break
		await _game_step(0.1)
	check("a tap pays only once the choice is in", not paid_unseen and not h.s.toll)
	check("... and does not end the turn as well", h.s.turn == 1)


## One tap sends the Master away early, on his first trip of the match and on a later one: the choice comes in then.
func test_skip() -> void:
	for falls in [0, 1]:
		await _fall("iphone")
		h.master_falls += falls
		await _until(func(): return _master_up() and h.master_rise.rise >= 1.0, 12.0, DT)
		await _tap_at(h.table_node.global_position + Vector2(20.0, 20.0))
		check("trip %d: the tap that sends him away pays nothing" % (falls + 1), h.s.toll and not _master_up())
		var t: float = await _until(_up, 3.0, DT)
		check("trip %d: then the choice comes in (%.2f s)" % [falls + 1, t], t >= 0.0 and t < 0.6)


func test_reduce_motion() -> void:
	await table_at("iphone", 1, [1, 2, 3, 3], SINS)
	in_danse()
	h.reduce_motion = true
	h.animate = true
	h._refresh()
	tap("roll")
	var got: Array = await _to_choice()
	check("Reduce Motion: the choice after he has gone (%.2f s) %s" % got, got[1].is_empty())
	await _tap_at(centre("toll_points"))
	check("... and it takes a tap", not h.s.toll)
	h.reduce_motion = false


func test_off() -> void:
	await _fall("iphone", [1, 2, 3, 3], 40)
	h.s.danse = true
	h.s.toll = true
	h._refresh()
	await _until(func(): return can_tap("toll_die"), 12.0, DT)
	check("under 50 points: that way is off and says ‘%s’" % h.btn.toll_points.get_meta("words"), h.btn.toll_points.disabled and str(h.btn.toll_points.get_meta("words")).ends_with("Need 50"))
	await _fall("iphone", [1, 2])
	await _until(func(): return can_tap("toll_points"), 12.0, DT)
	check("two dice left: the die is off and says ‘%s’" % h.btn.toll_die.get_meta("words"), h.btn.toll_die.disabled and str(h.btn.toll_die.get_meta("words")).ends_with("2 dice left"))
	await _until(func(): return h.btn.toll_points.mouse_filter == Control.MOUSE_FILTER_STOP, 4.0, DT)
	await _tap_at(centre("toll_die"))
	check("... and a tap on it does nothing", h.s.toll and h.s.seats[1].dice == 2)
	await _fall("iphone", [1, 2], 40)
	h.s.danse = true
	h.s.toll = true
	h._refresh()
	await _until(func(): return can_tap("pass"), 12.0, DT)
	check("neither way possible: End turn as usual", can_tap("pass") and not h.btn.has("toll_die"))


## Nobody on 700: Purgatory costs the turn, as before.
func test_everyday() -> void:
	await table_at("iphone", 0, [1, 2, 3, 3], SINS)
	h.s.seats[1].points = 640
	h.animate = true
	h._refresh()
	tap("roll")
	await _until(func(): return can_tap("pass"), 12.0, DT)
	check("before Danse Macabre no price", not h.s.danse and h.s.seats[0].purgatory and can_tap("pass") and not h.btn.has("toll_die"))


## An escape roll that fails is no new trip: no price.
func test_escape_free() -> void:
	await table_at("iphone", 1, [4, 5, 6], SINS)
	h.s.seats[1].purgatory = true
	h.s.danse = true
	h.animate = true
	h._refresh()
	await _game_step(1.5)
	tap("roll")
	await _until(func(): return can_tap("pass"), 12.0, DT)
	check("a failed escape costs nothing more", h.s.danse and h.s.seats[1].purgatory and can_tap("pass") and not h.btn.has("toll_die"))


## Left in the middle of the choice: Continue brings it back, and End turn does not go round it.
func test_continue() -> void:
	await _cpu_table(["gluttony", "pride", "wrath", "envy"], [830, 200, 200, 400], 0, [1, 2, 3])
	var was := _save_on()
	tap("roll")
	check("before leaving, the price is owed", h.s.toll)
	var o: Dictionary = await _save_and_continue()
	await _until(func(): return can_tap("toll_points"), 5.0)
	check("Continue brings the choice back (view %s)" % h.view, o.saved and o.continued and h.s.toll and can_tap("toll_points") and not can_tap("pass"))
	if can_tap("toll_points"):
		tap("toll_points")
	check("... it can be paid, and End turn is back", h.s.seats[0].points == 780 and can_tap("pass"))
	MatchSave.clear()
	MatchSave.path = was


## A computer player: the two answers bright and only to be read, its pick lit, then paid, then its turn ends.
func _cpu_pays(points: Array, faces: Array, want: String) -> void:
	await _cpu_table(["gluttony", "pride", "wrath", "envy"], points, 3, faces)
	h.animate = true
	h._refresh()
	var dice: int = h.s.seats[0].dice
	var a: float = await _until(func(): return h.btn.has("toll_die") and h.s.toll and _shown() and not _master_up(), 15.0, DT)
	check("a computer player’s choice is seen (%.2f s)" % a, a >= 0.0)
	await _tap_at(centre("toll_die"))
	check("... a tap on it does nothing", h.s.toll)
	var b: float = await _until(func(): return h.cpu_pick != "", 6.0, DT)
	var pick: String = h.cpu_pick
	var other: String = "points" if pick == "die" else "die"
	check("... then its pick is lit (%s, %.2f s)" % [pick, b], pick == want and h.btn["toll_" + pick].modulate == Color.WHITE and h.btn["toll_" + other].modulate.r < 0.5)
	await _until(func(): return not h.s.toll, 6.0, DT)
	var lost: int = points[0] - h.s.seats[0].points
	check("... then it pays (%d points, %d dice; ‘%s’)" % [lost, dice - h.s.seats[0].dice, h.flash_line], [lost, dice - h.s.seats[0].dice] == ([0, 1] if want == "die" else [50, 0]) and h.flash_line.begins_with("The Master took"))
	var c: float = await _until(func(): return h.s.turn == 1, 15.0, DT)
	check("... and its turn ends (%.2f s)" % c, c >= 0.0)


func test_cpu() -> void:
	await _cpu_pays([710, 200, 200, 400], [1, 2, 3], "points")   # turns enough left to roll the die for more than 50


func test_cpu_die() -> void:
	await _cpu_pays([830, 200, 200, 400], [1, 2, 3], "die")   # the match is nearly over

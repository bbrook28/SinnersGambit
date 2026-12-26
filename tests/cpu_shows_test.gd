## #117: what a computer player shows of itself: its answer to a Strike or a Cut a Deal on the choice card, and why it makes
## a move (Ben's cards "Put it in (Recommended)" and "Reason, but quicker (Recommended)"). Its own file, beside
## cpu_screen_test.gd (whose helpers it uses), to keep each under run_all.sh's time limit.
## godot --headless --path . --script res://tests/cpu_shows_test.gd [-- only=test_name]
extends "res://tests/cpu_screen_test.gd"


func _initialize() -> void:
	await run("cpu_shows_test", [
		test_answer_cpu_to_cpu,
		test_answer_waits_and_saves,
		test_reason_line,
		test_reason_words,
		test_spark_no_reason,
		test_whisper_light_ends,
		test_envy_reasons,
		test_bite_tags,
		test_reason_fits,
	])


## A CPU's Strike on another CPU: the same bright card, on the CPU's turn; the turn goes on after it.
func test_answer_cpu_to_cpu() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 400, 200, 100], 3, [4, 4, 1])
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [4, 2, 1]
	var up: float = await _until(func(): return not h.act.is_empty() and h.act.args.has("target"), 12.0, 1.0 / 60.0)
	check("CPU Strike on a CPU: made after %.2f s on Player 2 (%s)" % [up, str(h.act)], up >= 0.0 and int(h.act.args.get("target", -1)) == 1)
	if up < 0.0:
		return
	await _answer_shown("CPU Strike on a CPU", 1, "")
	var took: float = await _until(func(): return h.s.turn == 1, 10.0)
	check("CPU Strike on a CPU: its turn went on to its end (%.2f s)" % took, took >= 0.0)


## The CPU's answer waits while a card is open over the table, and comes back after Return to main menu and Continue.
func test_answer_waits_and_saves() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [300, 400, 200, 100], 0, [4, 4, 1])
	var was := _save_on()
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.s.rng = RandomNumberGenerator.new()
	h._on_ability("strike", 0)
	h._on_target(1)
	tap("menu")
	await _until(func(): return false, 3.0)
	check("The CPU’s answer waits while the Menu is open", not h.act.is_empty() and h.cpu_pick == "" and h.s.seats[1].points == 400 and h.s.loans.is_empty())
	h.game_menu.visible = false
	var o: Dictionary = await _save_and_continue()
	var up: bool = not h.act.is_empty() and h.act.args.has("target")
	var took: float = await _until(func(): return h.act.is_empty(), 6.0)
	check("Saved while the CPU chooses: Continue (%s) brings its card back (%s) and it answers (%.2f s; points %d, loans %d)" % [str(o.continued), str(up), took, h.s.seats[1].points, h.s.loans.size()],
		o.continued and up and took >= 0.0 and (h.s.seats[1].points == 350 or h.s.loans.size() == 1))
	MatchSave.clear()
	MatchSave.path = was


## Before a move a CPU says what it does and why, 1 s (Ben's card "Reason, but quicker (Recommended)"), its target alone lit.
func test_reason_line() -> void:
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [200, 250, 250, 400], 3, [5, 4, 1])
	var dt := 1.0 / 60.0
	await _until(func(): return not h.act.is_empty(), 10.0, dt)
	var line: String = h.title.text.replace("\u00A0", " ")
	check("Reason: ‘%s’, only Player 4 lit (%s), no card" % [line, str(_lit())], line == "Player 1: Lethargic Aura on you. You have the most points." and _lit() == [3] and h.felt_card == null)
	var held: float = await _until(func(): return h.act.is_empty(), 5.0, dt)
	check("Reason: held %.3f s (1.0), nobody lit after (%s)" % [held, str(_lit())], held >= 1.0 - dt and held <= 1.0 + 4.0 * dt and _lit() == [])


## A CPU's Spark on its own turn (Wrath with no points for a Strike) says no reason (Ben's card "Leave it out
## (Recommended)"); its target is lit.
func test_spark_no_reason() -> void:
	await _cpu_table(["wrath", "pride", "gluttony", "envy"], [0, 400, 200, 100], 3, [4, 1, 2])
	h.s.seats[1].last_roll = [6, 6, 2]
	h.s.seats[2].last_roll = [4, 2, 1]
	h.s.seats[3].last_roll = [4, 2, 1]
	var dt := 1.0 / 60.0
	var up: float = await _until(func(): return not h.act.is_empty() or h.s.turn != 0, 12.0, dt)
	var key: String = str(h.act.get("key", ""))
	check("Own-turn Spark: the CPU used it (%s, %.2f s)" % [key, up], key == "spark")
	check("Own-turn Spark: no reason in the hint bar (‘%s’), its target lit (%s)" % [h.title.text, str(_lit())], h.title.text == "" and _lit() == [1])
	await _until(func(): return h.act.is_empty(), 5.0, dt)
	check("Own-turn Spark: used (%s), nobody lit after (%s)" % [str(h.s.seats[0].used), str(_lit())], h.act.is_empty() and _lit() == [])


## Lust's Whisper: its target is lit while the reason is up and not after it.
func test_whisper_light_ends() -> void:
	await _cpu_table(["lust", "pride", "gluttony", "envy"], [200, 250, 250, 400], 3, [5, 4, 1])
	h.s.seats[1].last_roll = [6, 6, 2]
	h.s.seats[2].last_roll = [4, 2, 1]
	h.s.seats[3].last_roll = [4, 2, 1]
	var dt := 1.0 / 60.0
	await _until(func(): return not h.act.is_empty(), 12.0, dt)
	var key: String = str(h.act.get("key", ""))
	check("Whisper: said and one player lit (%s, %s, ‘%s’)" % [key, str(_lit()), h.title.text], key == "whisper" and _lit().size() == 1 and h.title.text.replace("\u00A0", " ").contains("gains the most"))
	await _until(func(): return h.act.is_empty(), 5.0, dt)
	await _until(func(): return not h.moment_busy(), 5.0, dt)
	check("Whisper: nobody lit once it is made (%s)" % str(_lit()), h.act.is_empty() and _lit() == [])


## Envy's moves say why too (Ben's card "Add reasons (Recommended)"): Glance with the die shown and the die it makes,
## which is the die then rolled; in Purgatory that it is for getting out; a Grasp of Feast or Slow Drip.
func test_envy_reasons() -> void:
	await _cpu_table(["envy", "pride", "gluttony", "sloth"], [200, 250, 250, 400], 3, [4, 4, 1])
	h.s.seats[1].last_roll = [6, 2, 1]
	h.s.seats[2].last_roll = [5, 2, 1]
	h.s.seats[3].last_roll = [4, 2, 1]
	var dt := 1.0 / 60.0
	await _until(func(): return h.flash_line != "", 5.0, dt)
	var line: String = h.title.text.replace("\u00A0", " ").replace("\n", " ")
	check("Glance: ‘%s’" % line, line == "Player 1: Green-Eyed Glance. A player shows a 6, so one die will be a 5.")
	await _until(func(): return not h.s.seats[0].last_roll.is_empty(), 10.0, dt)
	check("Glance: a die is that 5 (%s)" % str(h.s.seats[0].last_roll), h.s.seats[0].last_roll.has(5))
	h.cpu_play.set_process(false)
	h.s.seats[0].purgatory = true
	var w: String = h.cpu_play._why("glance", {})
	check("Glance in Purgatory: ‘%s’" % w, w == "Player 1: Green-Eyed Glance. It copies a low die to get out.")
	h.s.seats[0].purgatory = false
	for k in ["feast", "drip"]:
		w = h.cpu_play._why("grasp", {"key": k})
		check("Grasp of %s: ‘%s’" % [k, w], w == "Player 1: Jealous Grasp. It is the copy that gains the most.")


## The tags with what a Bite would bring ("You +30, P2 −50") are for the person choosing: not on a CPU's turn (Ben's card
## "Hide them (Recommended)"), still on a person's.
func test_bite_tags() -> void:
	for person in [false, true]:
		await _cpu_table(["gluttony", "pride", "wrath", "envy"], [200, 400, 250, 250], 0 if person else 3, [5, 4, 1])
		if person:
			tap("roll")
			await _until(func(): return not h.moment_busy(), 10.0)
			h._on_ability("bite", 0)
		else:
			await _until(func(): return not h.act.is_empty(), 10.0, 1.0 / 60.0)
		var tags: Array = h.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("badge") and c.is_visible_in_tree()).map(func(c): return str(c.get_meta("badge"))).filter(func(x): return x.to_lower().begins_with("you"))
		check("Bite, %s: tags %s, lit %s" % ["a person choosing" if person else "a CPU choosing", str(tags), str(_lit())],
			str(h.act.get("key", "")) == "bite" and (tags.size() == 3 if person else tags.is_empty() and _lit() == [1]))


## The reason says "the most points" only of a player who has them: not when the CPU itself leads.
func test_reason_words() -> void:
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [400, 250, 200, 300], 3, [5, 4, 1])
	h.cpu_play.set_process(false)
	var w: String = h.cpu_play._why("aura", {"target": 3})
	check("Reason, the CPU leads: ‘%s’" % w, not w.contains("most points") and w.contains("closest behind"))
	h.s.seats[0].points = 200
	w = h.cpu_play._why("aura", {"target": 1})
	check("Reason, not on the leader: ‘%s’" % w, not w.contains("most points"))


func _why_of(key: String, a: Dictionary) -> String:
	return h.cpu_play._why(key, a) if h.cpu_play != null else preload("res://ui/cpu_play.gd").new(h)._why(key, a)


## Every reason a CPU can give is whole in the hint's two lines, on every screen.
func test_reason_fits() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		var said := {}
		for me in [0, 3]:
			h.s.turn = me
			for set_pts in [[100, 200, 300, 150], [500, 200, 300, 450]]:
				for i in 4:
					h.s.seats[i].points = set_pts[i]
				for k in ["strike", "deal", "bite", "aura", "charm", "whisper", "grasp"]:
					for o in 4:
						if o != me:
							said[_why_of(k, {"target": o})] = true
				h.s.seats[1].last_roll = [6, 2, 1]   # a die for Glance to copy, high and low
				for k in ["feast", "drip"]:
					said[_why_of("grasp", {"key": k})] = true
				for low in [true, false]:
					h.s.seats[me].purgatory = low
					said[_why_of("glance", {})] = true
				for k in ["feast", "superiority", "hubris", "buy"]:
					said[_why_of(k, {})] = true
		h.s.turn = 0
		var bad := []
		for w in said:
			h.flash_line = w
			h._refresh()
			await process_frame
			if h.title.text.replace("\u00A0", " ").replace("\n", " ") != w.replace("\u00A0", " ") or h.title.get_line_count() > 2 or h.title.get_visible_line_count() < h.title.get_line_count():
				bad.append([w, h.title.text, h.title.get_line_count()])
		h.flash_line = ""
		check("%s: all %d reasons whole in two lines %s" % [dev, said.size(), str(bad.slice(0, 3))], bad.is_empty() and said.keys().any(func(x): return x.contains("so one die will")) and said.keys().any(func(x): return x.contains("to get out")))
	TableScreen.fake_device = ""

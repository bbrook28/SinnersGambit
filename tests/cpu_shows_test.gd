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
		test_reason_every,
		test_refusal_labels,
		test_spark_no_reason,
		test_whisper_light_ends,
		test_envy_reasons,
		test_bite_tags,
		test_reason_fits, test_sin_card_room,
		test_other_lines_fit,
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
	check("Reason: ‘%s’, only Player 4 lit (%s), no card" % [line, str(_lit())], line == "Player 1 uses Lethargic Aura on you because you have the most points." and _lit() == [3] and h.felt_card == null)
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
	check("Glance: ‘%s’" % line, line == "Player 1 uses Green-Eyed Glance to copy a 6 as a 5.")
	await _until(func(): return not h.s.seats[0].last_roll.is_empty(), 10.0, dt)
	check("Glance: a die is that 5 (%s)" % str(h.s.seats[0].last_roll), h.s.seats[0].last_roll.has(5))
	h.cpu_play.set_process(false)
	h.s.seats[0].purgatory = true
	var w: String = h.cpu_play._why("glance", {})
	check("Glance in Purgatory: ‘%s’" % w, w == "Player 1 uses Green-Eyed Glance to copy a low die and get out of Purgatory.")
	h.s.seats[0].purgatory = false
	for k in ["feast", "drip"]:
		w = h.cpu_play._why("grasp", {"key": k})
		check("Grasp of %s: ‘%s’" % [k, w], w == "Player 1 uses Jealous Grasp to copy %s, which is worth the most right now." % h.Sins.ability_name(k))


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


## Every reason a CPU can give, word for word (Ben, 2026-12-26: "Read and approved", scratch/s118/text_lines_v2.md 1 to 16).
func test_reason_every() -> void:
	await _cpu_table(["gluttony", "pride", "wrath", "envy"], [200, 400, 250, 100], 3, [5, 4, 1])
	h.cpu_play.set_process(false)
	h.s.phase = Rules.GAMBIT   # after the roll: a block is then the picked player's own
	var lead: Array = [200, 400, 250, 100]
	var own: Array = [500, 400, 250, 450]
	for c in [
		[lead, -1, "bite", {"target": 1}, "Player 1 uses Voracious Bite on Player 2, who has the most points."],
		[own, 3, "bite", {"target": 1}, "Player 1 uses Voracious Bite on Player 2 because second place can’t be picked."],
		[lead, 1, "bite", {"target": 2}, "Player 1 uses Voracious Bite on Player 3 because the leader can’t be picked."],
		[lead, -1, "bite", {"target": 2}, "Player 1 uses Voracious Bite on Player 3, the best target this turn."],
		[lead, -1, "bite", {"target": 3}, "Player 1 uses Voracious Bite on you because you’re the best target this turn."],
		[own, -1, "bite", {"target": 3}, "Player 1 uses Voracious Bite on you because you’re in second place."],
		[[500, 450, 250, 100], -1, "bite", {"target": 1}, "Player 1 uses Voracious Bite on Player 2, who is in second place."],
		[[200, 300, 250, 400], -1, "bite", {"target": 3}, "Player 1 uses Voracious Bite on you because you have the most points."],
		[lead, -1, "whisper", {"target": 2}, "Player 1 uses Whisper of Desire on Player 3 for the swap that gains the most."],
		[lead, -1, "feast", {}, "Player 1 uses Feast because 70 points now are worth more than the die."],
		[own, -1, "superiority", {}, "Player 1 uses Superiority because they’re in the lead and likely to be attacked."],
		[lead, -1, "superiority", {}, "Player 1 uses Superiority in case someone attacks."],
		[lead, -1, "buy", {}, "Player 1 buys a die, which should earn back the 50 points it costs."],
	]:
		for i in 4:
			h.s.seats[i].points = c[0][i]
		h.s.seats[0].last_target.clear()
		if int(c[1]) >= 0:
			h.s.seats[0].last_target["bite"] = int(c[1])
		var w: String = h.cpu_play._why(c[2], c[3]).replace("\u00A0", " ")
		check("Reason: ‘%s’" % w, w == c[4])
	var bar: int = Rules.hubris_target(h.s)
	var hu: String = h.cpu_play._why("hubris", {})
	check("Reason: ‘%s’" % hu, hu == "Player 1 calls Hubris because the odds of beating %d are good." % bar)


## A refusal's words become its button's short line in _short, which knows them by their wording: a reworded refusal that
## _short no longer knows would show its whole sentence on the button.
func test_refusal_labels() -> void:
	await _cpu_table(["gluttony", "pride", "wrath", "envy"], [200, 400, 250, 100], 0, [5, 4, 1])
	for c in [
		["bite", "You need 20 points to use it.", "Need 20"],
		["bite", "You can’t pick the same player twice in a row.", "Not twice in a row"],
		["grasp", "You can’t copy the same ability twice in a row.", "Not twice in a row"],
		["feast", "You used it last turn. You can use it again next turn.", "Next turn"],
		["feast", "You’ve already used your one ability this turn.", "one ability a turn"],
		["feast", "You can’t Feast on a turn you bought a die.", "Not after a buy"],
		["feast", "Every player has to keep at least 2 dice.", "2 dice left"],
		["deal", "They don’t have 50 points or a spare die.", "Can’t pay"],
		["charm", "You can’t pick a player in Purgatory.", "In Purgatory"],
		["whisper", "A swap can’t take you to 1000.", "To 1000"],
		["whisper", "You need 50 points to swap a roll that sends you to Purgatory.", "Need 50"],
		["whisper", "No other player shows a die higher than your lowest.", "No higher die"],
		["grasp", "There’s no ability to copy this round.", "Nothing to copy"],
	]:
		var got: String = h._short(c[0], c[1])
		check("Button line for ‘%s’: %s" % [c[1], got], got == c[2])
	# the rules say these very words
	h.s.seats[0].points = 10
	h.s.phase = Rules.GAMBIT
	h.s.seats[0].last_roll = [5, 4, 1]
	check("Rules, no points: ‘%s’" % Rules.block(h.s, "bite", {"target": 1}), Rules.block(h.s, "bite", {"target": 1}) == "You need 20 points to use it.")
	h.s.seats[0].dice = 2
	check("Rules, 2 dice: ‘%s’" % Rules.block(h.s, "feast"), Rules.block(h.s, "feast") == "Every player has to keep at least 2 dice.")


## The reason says "the most points" only of a player who has them: not when the CPU itself leads.
func test_reason_words() -> void:
	await _cpu_table(["sloth", "pride", "gluttony", "envy"], [400, 250, 200, 300], 3, [5, 4, 1])
	h.cpu_play.set_process(false)
	var w: String = h.cpu_play._why("aura", {"target": 3})
	check("Reason, the CPU leads: ‘%s’" % w, not w.contains("most points") and w.contains("second place"))
	h.s.seats[0].points = 200
	w = h.cpu_play._why("aura", {"target": 1})
	check("Reason, not on the leader: ‘%s’" % w, not w.contains("most points"))


func _why_of(key: String, a: Dictionary) -> String:
	return h.cpu_play._why(key, a) if h.cpu_play != null else preload("res://ui/cpu_play.gd").new(h)._why(key, a)


## So are the longest hints, refusals and results of the 2026-12-26 wording (#118).
func test_other_lines_fit() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		h.s.phase = Rules.GAMBIT
		var c: Dictionary = h.s.cfg
		var said: Array = []
		for why in [Rules.TWO_RUNNING, Rules.ONE_A_TURN, Rules.SAME_PLAYER, Rules.NO_CHARM_PURGATORY, Rules.cost_text(c, "strike"), Rules.min_dice_text(c)]:
			said.append("Vengeful Strike: " + why)
		for why in [Rules.TWO_RUNNING, Rules.NO_HIGHER_DIE, Rules.whisper_cross_text(c), Rules.whisper_save_text(c)]:
			said.append("Whisper of Desire: " + why)
		said.append_array(["Jealous Grasp: " + Rules.SAME_COPY, "Jealous Grasp: " + Rules.NO_COPY, "Cut a Deal: " + Rules.no_deal_text(c), "Buy a die: " + Rules.FED_NO_BUY,
			"Feast: " + Rules.BOUGHT_NO_FEAST, "Tribute pays nothing while you’re in Purgatory."])
		for k in ["feast", "superiority", "bite", "aura", "whisper", "spark", "strike", "deal", "charm", "hubris", "glance", "grasp"]:
			h.act = {"key": k, "by": 0, "args": {}}
			said.append(h._armed_hint())
		h.act = {"key": "whisper", "by": 0, "args": {}}
		h.s.seats[0].last_roll = [1, 2, 3]
		said.append(h._armed_hint())
		h.act = {}
		h.s.seats[0].last_roll = [6, 5, 4]
		for i in [0, 1]:
			said.append(h.result_line({"key": "aura", "by": 0 if i == 1 else 1, "target": i, "gross": 10}, "aura"))
			said.append(h.result_line({"key": "whisper", "by": i, "target": 3, "gave": 1, "got": 6, "gross": 60, "paid": 0}, "whisper"))
			said.append(h.result_line({"key": "glance", "by": i, "target": 3, "face": 5}, "glance"))
			said.append(h.result_line({"key": "spark", "by": 2, "target": i, "was": 6, "face": 2, "change": -60, "lost": 10}, "spark"))
		said.append(h.result_line({"key": "hubris", "by": 0, "beat": 120}, "hubris"))
		var bad := []
		for w in said:
			if w == "":
				continue
			h.flash_line = w
			h._refresh()
			await process_frame
			var off := _hint_off(w)
			if off != "":
				bad.append([w, off])
		# a roll in Purgatory with Glance's or Hubris's sentence before it (Ben's card "Use both (Recommended)", 2026-12-26)
		for low in [[1, 2, 2], [6, 6, 5]]:
			h.glance_from = [3, 6]
			var gl: String = h.roll_line({"faces": low, "glance": 5, "purgatory": true})
			h.glance_from = []
			var hu: String = h.roll_line({"faces": low, "hubris": "lost", "beat": 120, "purgatory": true})
			for pair in [[gl, "Your die copied Player 4’s 6 as a 5. You’re in Purgatory. Roll a 1, 2, or 3 to get out."], [hu, "Your roll didn’t beat 120. You’re in Purgatory. Roll a 1, 2, or 3 to get out."]]:
				h.flash_line = pair[0]
				h._refresh()
				await process_frame
				if pair[0].replace("\u00A0", " ") != pair[1] or _hint_off(pair[0]) != "":
					bad.append([pair[0], _hint_off(pair[0])])
		h.flash_line = ""
		check("%s: all %d hints, refusals and results whole and clear of the bar’s edges %s" % [dev, said.size(), str(bad)], bad.is_empty() and said.size() > 35)
	TableScreen.fake_device = ""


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
				for ph in [h.s.phase, Rules.GAMBIT]:   # no one can be picked yet, and someone can: both kinds of reason
					var was_ph = h.s.phase
					h.s.phase = ph
					for k in ["strike", "deal", "bite", "aura", "charm", "whisper", "grasp"]:
						for o in 4:
							if o != me:
								said[_why_of(k, {"target": o})] = true
					h.s.phase = was_ph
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
			var off := _hint_off(w)
			if off != "":
				bad.append([w, off])
		h.flash_line = ""
		check("%s: all %d reasons whole and clear of the bar’s edges %s" % [dev, said.size(), str(bad)], bad.is_empty() and said.keys().any(func(x): return x.replace("\u00A0", " ").contains("to copy a 6")) and said.keys().any(func(x): return x.contains("get out of Purgatory")))
	TableScreen.fake_device = ""


## What is wrong with the hint as drawn, "" when nothing is (Ben, 2026-12-26, #118: "New text is really tight against the
## edges of the badges"): two lines at most (his card "Message bar only (Recommended)"), its words whole, their letters at their normal spacing, 16 points clear of the bar's sides and 6
## of its top and foot. win_small (a 500 x 500 iPad window) has no room for the
## 6: its page is full, and its words are held larger than the page is drawn.
func _hint_off(w: String) -> String:
	var t: Label = h.title
	var k: float = h.pt_k
	# short names only in a message whose full names need a third line (Ben's card "Only when needed (Recommended)")
	var due: String = h.short_names(w) if h.hint_lines(w) > 2 else w
	if t.text.replace("\u00A0", " ").replace("\n", " ") != due.replace("\u00A0", " ") or t.get_visible_line_count() < t.get_line_count():
		return "not whole: %s" % t.text
	var f: Font = t.get_theme_font("font")
	var fs: int = t.get_theme_font_size("font_size")
	if f is FontVariation and f.spacing_glyph < 0:
		return "its letters are squeezed"
	var n: int = t.get_line_count()
	var side: float = t.size.x / k
	if n == t.text.count("\n") + 1:
		for l in t.text.split("\n"):
			side = minf(side, (t.size.x - f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / 2.0 / k)
	else:
		side = t.get_theme_stylebox("normal").get_margin(SIDE_LEFT) / k
	if side < 15.9:
		return "%.1f from the sides" % side
	var up: float = (t.size.y - n * f.get_height(fs)) / 2.0 / k
	if n > 2 or up < 6.0 and TableScreen.fake_device != "win_small":
		return "%d lines, %.1f from the top and foot" % [n, up]
	var r: Rect2 = t.get_global_rect()
	if absf(r.size.y / k - h.lay.hint.size.y) > 0.5:
		return "the bar is %.1f tall, not its %.1f" % [r.size.y / k, h.lay.hint.size.y]
	if h.side_panel != null and is_instance_valid(h.side_panel):
		var gap: float = (r.position.y - h.side_panel.get_child(0).get_global_rect().end.y) / k
		if gap < 7.9:
			return "the bar is %.1f under the abilities" % gap
	return ""


## The Sin card's words, 16 points clear of their panel's sides and 12 of its top and foot (Ben, 2026-12-26, #118: the same
## words, and his card "Both (Recommended)").
func test_sin_card_room() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4], ["wrath", "gluttony", "greed", "envy"])
		var bad := []
		var seen := 0
		for i in 4:
			h._on_sin(i)
			for j in 3:
				await process_frame
			for pc in h.sin_card.find_children("*", "PanelContainer", true, false):
				if not pc.has_meta("ability_panel"):
					continue
				seen += 1
				var p: Rect2 = pc.get_global_rect()
				var c: Rect2 = pc.get_child(0).get_global_rect()
				var side: float = minf(c.position.x - p.position.x, p.end.x - c.end.x) / h.sin_sheet_fit.k
				var up: float = minf(c.position.y - p.position.y, p.end.y - c.end.y) / h.sin_sheet_fit.k
				if side < 15.9 or up < 11.9:
					bad.append("%s: %.1f, %.1f" % [pc.get_meta("ability_panel"), side, up])
			if h.sin_sheet_fit.scrolls and dev != "win_small":   # win_small's sheets scrolled before #118 too
				bad.append("%s scrolls" % h.s.seats[i].sin)
			h._on_close()
		check("%s: the Sin card’s words are clear of their panels’ edges (%d) %s" % [dev, seen, str(bad)], bad.is_empty() and seen == 8)
	TableScreen.fake_device = ""

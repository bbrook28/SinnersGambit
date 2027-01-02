## Stage 10e: the practice match (ui/practice.gd) and the tips in real matches. The practice is played through as a
## learner would, by taps: the lessons come in the storyboard's order, a tap off target does nothing but pulse the ring,
## Strike's choice goes on either way, the last roll wins 1070 to 1040, and the tips show once a phone, count as seen
## after the practice and come back with the Menu's Show tips again. A practice left part way comes back at its lesson,
## and a saved real match is never touched by it.
## godot --headless --path . --script res://tests/practice_test.gd   (only=<test name> runs one)
extends "res://tests/table_base.gd"

const Practice = preload("res://ui/practice.gd")
const MatchSave = preload("res://ui/match_save.gd")

## The steps a learner meets, in order, when End turn is tapped at the last turn (no Bite there).
const ORDER := ["s01", "s02", "s03", "s04", "s05", "s06", "s07", "s08", "r1s", "r1p", "r2w", "s10", "s12", "s13", "s14", "s15",
	"r2s", "r2p", "r3w", "s16", "s18", "s19", "r3s", "r3p", "r4w", "s20", "s22", "s22b", "r4s", "r4p", "s23", "s24", "s25", "r5w", "s26a",
	"s26", "s27", "s28", "s29", "s29b", "r8w", "s32", "s33", "r8s", "r8p"]   # then "end", a wait for the match to end

var only := ""
var at_bite: Array = []   # everyone's points as the Bite is offered (s26)
var at_jump := {}         # the dice held, in the pot and gone, and the card's words, some rounds later (s29)
var stolen := -1   # the Bite lesson's "STOLE n", read at s28 by play()


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.settings_path = "user://practice_test_settings.cfg"
	MatchSave.path = "user://practice_test_match.json"
	Practice.practice_path = "user://practice_test_practice.json"
	TableScreen.rules_over = {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5)
	_wipe()
	for t in ["test_order_and_win", "test_off_target", "test_strike_words", "test_strike_lend", "test_final_bite", "test_tips", "test_entry",
			"test_resume", "test_old_save", "test_leave", "test_rival_pace", "test_tip_fit", "test_rival_waits_for_cards", "test_last_lesson_name", "test_last_lesson_opens"]:
		if only == "" or only == t:
			print("-- " + t)
			await call(t)
	_wipe()
	print("practice_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func _wipe() -> void:
	for f in [TableScreen.settings_path, MatchSave.path, Practice.practice_path]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


## A screen as the app opens it (main menu, saving on), the practice started from it.
func practice_screen(saves := false) -> void:
	if h != null:
		h.queue_free()
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.saves = saves
	h.menu_first = true
	h.size = Vector2(1080, TALL)
	root.add_child(h)
	await process_frame
	await process_frame


## Plays the practice by taps to its end (or to the step stop). strike: "points" or "die"; bite: Bite at the last turn.
## Returns the step ids met, in order.
func play(strike := "points", bite := false, stop := "") -> Array:
	var met: Array = []
	var pr = h.practice
	for n in 4000:
		if h.practice == null or not is_instance_valid(pr):
			break
		var id: String = pr.step_id()
		if id == stop:
			break
		if met.is_empty() or met[-1] != id:
			met.append(id)
		if id == "" or id == "end" and h.s.phase == Rules.OVER:
			break
		var st: Dictionary = pr.steps[pr.at]
		if str(st.kind) == "wait":
			if can_tap("awaken_ok"):
				tap("awaken_ok")
			await _game_wait(0.05)
			continue
		if str(st.kind) != "card" or pr.card == null:
			await _game_wait(0.1)   # a rival's turn plays on the game's clock
			continue
		if id == "s26":
			at_bite = h.s.seats.map(func(q): return q.points)
		if id == "s29":
			var dice := 0
			for q in h.s.seats:
				dice += q.dice
			at_jump = {"dice": dice + h.s.supply + h.s.gone, "words": str(pr.card.get_meta("words")), "round": h.s.round_number, "turns": h.s.turn_count}
		if id == "s29b":
			check("the lesson on Danse Macabre (%s)" % str(pr.card.get_meta("words")).replace("\u00a0", " "), str(pr.card.get_meta("words")).replace("\u00a0", " ").contains("DANSE MACABRE\nThis starts when a player reaches 700.\nBite, Strike, Aura, and Superiority are free.\nGoing to Purgatory also costs you a die or 50 points."))
		if id == "s28":
			stolen = pr._stolen()
		if st.get("read", false):
			pr.tapped()
		else:
			match id:
				"s02", "s12", "s16", "s20", "s26a", "s32":
					tap("roll")
				"s05":
					tap("buy")
				"s08", "s15", "s19", "s22b", "s28", "s33c":
					tap("pass")
				"s13":
					tap("feast")
				"s14":
					tap("confirm")
				"s24":
					tap("choose_points" if strike == "points" else "choose_die")
				"s26":
					tap("bite")
				"s27", "s33b":
					tap("pick0")
				"s33":
					tap("bite" if bite else "pass")
				_:
					check("a step the driver knows (%s)" % id, false)
					break
		await process_frame
		await process_frame
	if not met.is_empty() and met[-1] == "end":
		met.pop_back()   # the last wait (the match ending) is met or not depending on the frame the driver looks in
	return met


func test_order_and_win() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	check("the practice starts on the learner’s turn, Wrath has rolled", h.practice != null and h.s.turn == Practice.ME and h.view == "turn" and h.s.seats[0].last_roll == [5, 5, 3])
	check("four players: Wrath, Gluttony, Sloth, Pride", h.s.seats.map(func(q): return q.sin) == ["wrath", "gluttony", "sloth", "pride"])
	check("the first card says who plays the rest (%s)" % str(h.practice.steps[0].body.call()), str(h.practice.steps[0].body.call()).begins_with("You’re Gluttony (P2). The computer plays the others."))
	check("the main menu is down", not h.main_menu.visible)
	var met := await play()
	check("the steps in the storyboard’s order (met %s)" % str(met), met == ORDER)
	check("the match is over, the learner wins", h.s.phase == Rules.OVER and h.s.winner == Practice.ME)
	check("1070 against 1040 (you %d, Wrath %d)" % [h.s.seats[1].points, h.s.seats[0].points], h.s.seats[1].points == 1070 and h.s.seats[0].points == 1040)
	check("at the Bite lesson Wrath leads, then you, and Pride is behind you (%s)" % str(at_bite), at_bite.size() == 4 and at_bite[0] == at_bite.max() and at_bite[3] < at_bite[1])
	check("some rounds later: round 8, 28 turns played, all 18 dice accounted for (%s)" % str(at_jump), at_jump.get("dice", 0) == 4 * 3 + int(h.s.cfg.spare_dice) and at_jump.get("round", 0) == 8 and at_jump.get("turns", 0) >= 28)
	check("... its card says where you are", str(at_jump.get("words", "")).contains("It’s now round 8. You have 860 points and 5 dice. Wrath leads with 930."))
	check("Pride ends behind you, on 710 (%d), and never fell" % h.s.seats[3].points, h.s.seats[3].points == 710 and int(h.win_stats()[3].falls) == 0)
	check("the win page has Play a real match (gold), Practice again, Main menu", can_tap("practice_real") and can_tap("practice_again") and can_tap("practice_main"))
	check("... and the practice’s line", _texts(h).has("You’ve finished the practice."))
	# Stage 11e (Ben's card "Fix it (Rec.)"): TOOK and LOST count the Bite and the Strike as in a real match, the jump to
	# round 8 included (its points are set, the log goes on)
	var ws: Array = h.win_stats()
	var strike_loss: int = int(h.s.cfg.strike_loss)
	check("the Bite stole something (%d)" % stolen, stolen > 0)
	check("Gluttony TOOK the Bite’s %d (stats %s)" % [stolen, str(ws)], int(ws[Practice.ME].took) == stolen)
	check("Wrath LOST the Bite’s %d" % stolen, int(ws[0].lost) == stolen)
	check("Wrath TOOK Strike’s %d, Gluttony LOST it" % strike_loss, int(ws[0].took) == strike_loss and int(ws[Practice.ME].lost) == strike_loss)
	var cells := {}
	for l in h.page.find_children("*", "Label", true, false):
		if l.has_meta("win_cell"):
			var row: Node = l.get_parent().get_parent()
			cells["%d:%s" % [int(row.get_meta("win_row")), l.get_meta("win_cell")]] = l.text
	check("the page reads Gluttony TOOK +%d (%s)" % [stolen, str(cells)], cells.get("%d:POINTS\nTAKEN" % Practice.ME, "") == "+%d" % stolen)
	check("the page has no LOST column (Ben, 2026-12-29)", not cells.has("0:LOST") and cells.has("0:TIMES IN\nPURGATORY"))
	var c := ConfigFile.new()
	c.load(TableScreen.settings_path)
	check("every tip counts as seen after the practice", TableScreen.TIPS.all(func(k): return bool(c.get_value("prompts", k, false))))
	check("no practice save once it is done", not FileAccess.file_exists(Practice.practice_path))
	tap("practice_real")
	await process_frame
	check("Play a real match: the setup page, the practice gone", h.practice == null and not h.main_menu.visible and h.howto.visible and h.s.seats.size() == 4)


func test_off_target() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	var pr = h.practice
	pr.tapped()   # the first card (a read) goes on
	await process_frame
	await process_frame
	check("on the Roll lesson", pr.step_id() == "s02" and pr.card != null)
	var before: int = pr.pulses
	var pts: Array = h.s.seats.map(func(q): return q.points)
	# a tap on the felt, nowhere near Roll: the practice takes it, and nothing happens but one pulse
	var away := Vector2(h.size.x / 2.0, h.size.y * 0.3)
	check("the practice takes a tap off target", pr._has_point(away - pr.global_position + h.global_position))
	pr._gui_input(_press(away))
	await process_frame
	check("a tap off target pulses the ring once", pr.pulses == before + 1)
	check("... and changes nothing (still before the roll, same step, same points)", h.s.phase == Rules.FATE and pr.step_id() == "s02" and h.s.seats.map(func(q): return q.points) == pts)
	var roll: Control = h.btn.roll
	var mid: Vector2 = roll.get_global_rect().get_center() - pr.get_global_rect().position
	check("a tap on the lit Roll reaches the table", not pr._has_point(mid))
	var b: Control = h.btn.menu
	check("the Menu is always open", not pr._has_point(b.get_global_rect().get_center() - pr.get_global_rect().position))
	check("the lit control has a ring", pr.lit_rects.size() == 1)
	tap("roll")
	await process_frame
	await process_frame
	check("Roll goes on", pr.step_id() == "s03")
	before = pr.pulses
	pr.tapped()
	await process_frame
	await process_frame
	check("a tap on a read card goes on, with no pulse", pr.step_id() == "s04" and pr.pulses == before)


func _press(p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	e.global_position = p
	return e


## On a rival's turn the message bar calls the learner "you", and the rival by name (0.45.0 said "You used Vengeful Strike on
## Player 2." to Player 2).
func test_strike_words() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	await play("points", false, "s24")
	await frames(2)
	check("Wrath strikes you: ‘%s’" % h.title.text, h.s.turn == 0 and h.title.text == "Player 1 used Vengeful Strike on you.")
	await play("points", false, "s25")
	await frames(2)
	check("... then you lose 50, and the cost is Wrath's: ‘%s’" % h.flash_line, h.flash_line == "You chose to lose 50. It cost Player 1 50." and h.title.text == h.flash_line)
	await play("points", false, "s26a")
	await frames(2)
	check("your own turn: you are still you (%d)" % h.you_seat(), h.s.turn == Practice.ME and h.you_seat() == Practice.ME)
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	await play("die", false, "s25")
	await frames(2)
	check("... or you lend Wrath a die: ‘%s’" % h.flash_line, h.flash_line.begins_with("You lent Player 1 a die for Player 1’s next 2 turns.") and not h.flash_line.contains(" you "))
	check("an armed Pride's price names Wrath too: ‘%s’" % h.sup_clause(0, 3), h.sup_clause(0, 3) == " Player 1 loses 20 to Player 4’s Superiority." and h.sup_clause(Practice.ME, 3) == " You lose 20 to Player 4’s Superiority.")


func test_strike_lend() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	var met := await play("die")
	check("Lend a die: the practice goes on to its end (met %s)" % str(met), met == ORDER)
	check("... and still wins (you %d, Wrath %d)" % [h.s.seats[1].points, h.s.seats[0].points], h.s.winner == Practice.ME and h.s.seats[1].points > h.s.seats[0].points)


func test_final_bite() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	var met := await play("points", true)
	var want: Array = ORDER.duplicate()
	want.insert(want.find("r8s"), "s33c")
	want.insert(want.find("s33c"), "s33b")
	check("a Bite at the last turn: pick, then End turn (met %s)" % str(met), met == want)
	check("a free Bite widens the win (you %d, Wrath %d)" % [h.s.seats[1].points, h.s.seats[0].points], h.s.winner == Practice.ME and h.s.seats[1].points == 1090)


## Tips: each once a phone, in a real match; the Menu's Show tips again brings them back.
func test_tips() -> void:
	_wipe()
	await screen([4, 5, 6, 1])
	tap("ready")
	await process_frame
	await process_frame
	check("a test’s or a tool’s table shows no tip (only ui/main.gd’s screen does)", h.tip_strip == null and not FileAccess.file_exists(TableScreen.settings_path))
	await screen([4, 5, 6, 1])
	h.tips = true   # as ui/main.gd's screen
	tap("ready")
	await process_frame
	check("the roll tip on the first turn", h.tip_key == "roll" and h.tip_strip != null)
	check("... in its words", str(h.tip_strip.get_meta("words")).begins_with("Roll your dice. A 4,\u00a05,\u00a0or\u00a06 scores ten times its number."))
	var c := ConfigFile.new()
	c.load(TableScreen.settings_path)
	check("... saved as seen", bool(c.get_value("prompts", "roll", false)))
	check("the tip takes no taps", h.tip_strip.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	h._input(_press(Vector2(10, 10)))
	await process_frame
	check("the next tap closes it", h.tip_strip == null or h.tip_key == "buy")
	# a new screen on the same phone: the roll tip is not shown again
	await screen([4, 5, 6, 1])
	h.tips = true   # as ui/main.gd's screen
	tap("ready")
	await process_frame
	check("a tip shows once a phone", h.tip_key != "roll")
	# Stage 12i: Show tips again is in the main menu's Settings sheet; it closes the sheet
	h.main_menu.visible = true
	h._refresh()
	tap("settings")
	tap("set_tips")
	check("Show tips again closes the Settings sheet", not h.settings_card.visible)
	h.main_menu.visible = false
	h._refresh()
	await process_frame
	await process_frame
	await process_frame
	c = ConfigFile.new()
	c.load(TableScreen.settings_path)
	check("Show tips again clears [prompts]", not c.has_section("prompts") or c.get_section_keys("prompts").size() <= 1)
	# 0.38.0d part 8: the window tip showed in this turn (the roll tip was seen on the screen before), and no other tip
	# shares its turn, so the roll tip shows again on the next turn
	h._tip_close()
	tap("roll")
	tap("pass")
	tap("ready")
	await process_frame
	check("... and the roll tip shows again (on the next turn: %s)" % h.tip_key, h.tip_key == "roll")


## Stage 11e: a tip's words (its coin until 0.38.0d part 8) sit inside the tip frame's inner edge (clear of its corner ornaments, which shrink
## with a short strip: Kit.panel_reach), the same distance from it on both sides, on every phone, the SE included, for
## the longest words each tip can have. (They ran under the right ornament in p1 and p2.)
func test_tip_fit() -> void:
	var tips := [["roll", "Roll your dice. A 4,\u00a05,\u00a0or\u00a06 scores ten times its number. Lower dice score nothing."],
		["buy", "A new die costs 50 points. You roll it from your next turn on. You can buy one each turn."],
		["window", "Tap a Sin’s window to see their card."],
		["awaken", "Your abilities are awake. You can use one each turn."],
		["ability", "Pick a player, or tap Cancel."],
		["fall", "Purgatory: 70% or more of the dice showed 1, 2, or 3. Next turn, one 1, 2, or 3 gets you out."],
		["hit", "Player 4’s Strike took 50 from Player 2. A hit flashes the window and the score."],
		["final", "Last round. Everyone after Player 4 gets one more turn. Score to beat: 1040."]]
	for dev in ["iphone", "iphone17", "iphone_max"]:
		await table_at(dev, 0, [4, 5, 1])
		await process_frame
		for t in tips:
			h._tip_show(t[0], t[1])
			await process_frame
			var pc: Control = h.tip_strip
			var l: Label = pc.get_child(0)   # 0.38.0d part 8: the words alone, no coin
			var reach: float = Kit.panel_reach(pc.size, h.pt_k)
			var left: float = l.global_position.x - pc.global_position.x - reach
			var right: float = pc.global_position.x + pc.size.x - (l.global_position.x + l.size.x) - reach
			var lines: int = l.get_line_count()
			check("%s, tip %s: the strip is as tall as its words (strip %.0f, words %.0f px)" % [dev, t[0], pc.size.y, l.size.y], pc.size.y <= l.size.y + 2.0 * (Kit.panel_rim(Vector2(pc.size.x, INF), h.pt_k) + h.TIP_GAP_Y * h.pt_k) + 1.0)
			var rim: float = Kit.panel_rim(pc.size, h.pt_k)
			var top: float = l.global_position.y - pc.global_position.y - rim
			var bottom: float = pc.global_position.y + pc.size.y - (l.global_position.y + l.size.y) - rim
			check("%s, tip %s: the words’ lines inside the rim above and below (%.1f, %.1f px)" % [dev, t[0], top, bottom], top >= h.TIP_GAP_Y * h.pt_k - 0.5 and bottom >= h.TIP_GAP_Y * h.pt_k - 0.5)
			check("%s, tip %s: inside the frame’s inner edge (left %.1f, right %.1f px past the ornaments, %d lines)" % [dev, t[0], left, right, lines],
				left >= h.TIP_GAP * h.pt_k - 0.5 and right >= h.TIP_GAP * h.pt_k - 0.5 and absf(left - right) <= 1.0)
			check("%s, tip %s: the words take their whole line box (no line cut)" % [dev, t[0]], l.get_visible_line_count() == lines and l.size.y >= l.get_minimum_size().y - 0.5)
			h._tip_close()
	TableScreen.fake_device = ""


## "New here?" on the first Play, once; How to play's first card has the Practice match pill.
func test_entry() -> void:
	_wipe()
	await practice_screen(true)
	h._on_play()
	await process_frame
	check("the first Play asks New here?", h.confirm_card.visible and h.confirm_words[0] == "New here?")
	tap("confirm_no")
	await process_frame
	check("Not now: the setup page, no practice", h.practice == null and not h.main_menu.visible)
	h.to_main_menu()
	h._on_play()
	await process_frame
	check("New here? is asked once", not h.confirm_card.visible)
	h.to_main_menu()
	h._on_help("main")
	await process_frame
	check("How to play’s first card has the Practice match pill", can_tap("rules_practice"))
	tap("rules_practice")
	await process_frame
	check("the pill starts the practice", h.practice != null and h.practice.step_id() == "s01")
	h.end_practice()


## A practice left part way: saved at its lesson's first turn, and the next Play offers it back; a real match's save is
## never touched by it.
func test_resume() -> void:
	_wipe()
	await practice_screen(true)
	MatchSave.write_at(MatchSave.path, {"marker": "a real match"})
	var real := FileAccess.get_file_as_string(MatchSave.path)
	h.start_practice()
	await process_frame
	await play("points", false, "s18")
	var got := Practice.saved(h)
	check("saved at the Purgatory lesson’s first turn", got.get("step", "") == "s16" and got.get("lesson", 0) == 5)
	check("the real match’s save is untouched", FileAccess.get_file_as_string(MatchSave.path) == real)
	# killed: a new screen, Play offers the practice back (the real save is broken here, so it is not offered first)
	DirAccess.remove_absolute(MatchSave.path)
	await practice_screen(true)
	h._on_play()
	await process_frame
	check("Play offers the practice back", h.confirm_card.visible and h.confirm_words[0] == "Practice match" and str(h.confirm_words[1]).begins_with("You stopped at lesson 5 of 7"))
	tap("confirm_yes")
	await process_frame
	await process_frame
	check("Continue practice: back at the start of that turn", h.practice != null and h.practice.step_id() == "s16" and h.s.turn == Practice.ME and h.s.phase == Rules.FATE)
	var met := await play()
	check("... and on to the end", h.s.phase == Rules.OVER and h.s.winner == Practice.ME and met[0] == "s16")


## A practice saved with 3 players (version 1) is not taken up; one saved now comes back with 4 at its lesson.
func test_old_save() -> void:
	_wipe()
	await practice_screen(true)
	h.start_practice()
	await process_frame
	await play("points", false, "s18")
	var got := Practice.saved(h)
	check("a practice saved now comes back at its lesson with 4 players", got.get("step", "") == "s16" and got.match.state.seats.size() == 4)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Practice.practice_path))
	d.practice_version = 1
	var f := FileAccess.open(Practice.practice_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	check("a version 1 file is ignored", Practice.saved(h).is_empty())


func test_leave() -> void:
	_wipe()
	await practice_screen(true)
	h.start_practice()
	await process_frame
	await play("points", false, "s05")
	await process_frame
	tap("practice_skip")
	await process_frame
	check("Skip asks Leave the practice?", h.confirm_card.visible and h.confirm_words[0] == "Leave the practice?")
	tap("confirm_no")
	await process_frame
	check("Stay keeps the lesson", h.practice != null and h.practice.step_id() == "s05")
	tap("menu")
	check("the Menu has Leave practice", can_tap("menu_leave") and not can_tap("menu_restart"))
	tap("menu_leave")
	tap("confirm_yes")
	await process_frame
	check("Leave: the main menu, the practice gone", h.practice == null and h.main_menu.visible)
	check("... its place kept", Practice.saved(h).get("step", "") == "s01")
	check("... and the table as it was (4 players)", h.seats == 4)


## A rival's turn (Ben's card "1.5 s as approved (Rec.)"): it rolls RIVAL_BEFORE_S after it opens and ends RIVAL_AFTER_S
## after the roll has landed (a still table lands at once; with motion on the landing adds about 0.7 s, measured by
## scratch/stage11e/rival_time.gd), and taps do not rush it (#101).
func test_rival_pace() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	await play("points", false, "r1s")
	var pr = h.practice
	check("on Sloth’s first turn", pr.step_id() == "r1s")
	var frames := 0
	# frame by frame (the phase "landed" lasts one frame on a still table, where the dice land at once)
	while str(pr.rival.get("phase", "")) != "landed" and frames < 2000:
		await process_frame
		frames += 1
	check("Sloth rolls", str(pr.rival.get("phase", "")) == "landed" and not h.s.seats[2].last_roll.is_empty())
	# the dice still landing: the turn waits for them, however long
	h.holding = true
	await _game_wait(1.0)
	await process_frame
	check("the turn waits while the dice land", pr.step_id() == "r1s")
	h.holding = false
	# the landed tick (the practice's _process runs this same call each frame), run here so the wait below is all on the
	# game's clock: a tween made during a real frame is advanced by that frame's whole time before the clock starts
	# (Godot steps tweens after the nodes' _process), so a slow frame shortened what this measured (run 68's runner:
	# 0.40 s; forced 10 fps frames: 0.37 s)
	pr._rival_tick()
	check("the wait after the roll starts once the dice have landed", str(pr.rival.get("phase", "")) == "pass" and not pr.rival.ready)
	var waited := 0.0
	while not pr.rival.get("ready", true) and waited < 5.0:
		await _game_wait(1.0 / 60.0)   # the game's own clock (its step is 1/60 s), no frames in between
		waited += 1.0 / 60.0
	# it ends in the 1/60 s step that reaches RIVAL_AFTER_S (the tween's summed steps can fall a hair short of it, so
	# that may be the step after: 0.467 s)
	var step := 1.0 / 60.0
	check("then ends %.3f s after the landing, in the step that reaches RIVAL_AFTER_S %.2f" % [waited, Practice.RIVAL_AFTER_S],
		waited >= Practice.RIVAL_AFTER_S - 0.001 and waited <= Practice.RIVAL_AFTER_S + step + 0.001)
	await frames(2)   # held, as the taps’ frames below: a real frame’s time would come off the pause measured at the end
	check("... Pride’s turn next", pr.step_id() == "r1p")
	# #101 (Ben's card "Same as the match"): a tap skips one animation there too, and the "Tap to speed up." hint goes
	var hint: String = h.title.text
	for i in 5:
		pr.tapped()
		await frames(1)
	check("#101: taps in a rival’s pause do not rush it (still %s, %s)" % [pr.step_id(), str(pr.rival.get("phase", ""))], pr.step_id() == "r1p" and str(pr.rival.get("phase", "")) == "roll")
	check("#101: the hint bar no longer offers a speed-up, nor asks for a tap on a rival’s turn (‘%s’)" % hint, hint == "")
	waited = 0.0
	while pr.step_id() == "r1p" and waited < 6.0:
		await _game_wait(0.1)
		waited += 0.1
	check("... and it ends on its own (%.1f s)" % waited, pr.step_id() != "r1p" and waited >= Practice.RIVAL_BEFORE_S + Practice.RIVAL_AFTER_S - 0.05)


## Stage 12b, item 1 (Ben after 0.36.0: "Certain cards are persisting between turns and only go away once dismissed"):
## a rival does not play on under the Menu (or a card opened from it), so the card is never still up on the learner's
## next turn; once it closes the rival goes on.
func test_rival_waits_for_cards() -> void:
	_wipe()
	await practice_screen()
	h.start_practice()
	await process_frame
	await play("points", false, "r1s")
	var pr = h.practice
	var seat: int = h.s.turn
	tap("menu")
	check("12b: the Menu opens on a rival’s turn (%s)" % pr.step_id(), h.game_menu.visible and pr.step_id() == "r1s")
	pr.tapped()   # a tap does not get past the Menu either
	await _game_wait(3.0)
	await process_frame
	check("12b: with the Menu up the rival waits: still their turn (seat %d, step %s), not rolled (%s)" % [h.s.turn, pr.step_id(), str(h.s.seats[seat].last_roll)],
		h.s.turn == seat and pr.step_id() == "r1s" and h.game_menu.visible)
	tap("menu_rules")
	await _game_wait(2.0)
	check("12b: How to play from the Menu: the rival still waits (seat %d)" % h.s.turn, h.s.turn == seat and h.rules_page.visible)
	tap("rules_done")
	tap("menu_close")
	var frames := 0
	while h.s.turn == seat and frames < 600:
		await _game_wait(0.1)
		frames += 1
	check("12b: once the Menu closes the rival plays on and passes (seat %d, step %s), and no card is up on the next turn" % [h.s.turn, pr.step_id()],
		h.s.turn != seat and not h.cards_up())


## The last lesson: first the card that says where you are, over the board as it was, then the Master's laugh, DANSE MACABRE,
## and the dying room at their full length, then the DANSE MACABRE card (Ben's cards "Yes, as in the clip (Recommended)",
## 2027-01-01, and "Keep the big moment", 2026-12-30). No FREE ATTACKS plays over the laugh. Coming back to the lesson plays it
## again. Then Wrath's 1000 has its short moment.
func test_last_lesson_opens() -> void:
	for back in [false, true]:
		_wipe()
		await practice_screen(true)
		h.start_practice()
		await process_frame
		h.practice._go(h.practice._index("jump"))
		if back:
			var got: Dictionary = Practice.saved(h)
			check("the practice was saved at the lesson", str(got.get("step", "")) == "jump")
			h.end_practice()
			h.animate = true
			h.start_practice(got)
		else:
			h.animate = true
			h.practice._go(h.practice._index("jump"))
		var pr = h.practice
		h.frame_from = func(): return Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
		var titles := []
		for f in 300:
			await _game_step(1.0 / 60.0)
			if pr.card != null:
				break
		check("%s: SOME ROUNDS LATER first, before anything plays (%s)" % ["come back to" if back else "played to", pr.step_id()],
			pr.step_id() == "s29" and pr.card != null and not h.s.danse and not h.look_on and h.cross_node == null and h.dying == null)
		pr.tapped()
		var free_up := false
		var laughed := false
		var died := false
		var early := false
		var card_at := -1.0
		for f in 1200:
			await _game_step(1.0 / 60.0)
			free_up = free_up or not free_heads().is_empty() or h.title.text.contains(" is free")
			laughed = laughed or (h.cross_node != null and is_instance_valid(h.cross_node) and h.cross_node.rise > 0.9)
			if h.dying != null:
				var said := " ".join(h.dying_words.map(func(w): return w.text))
				if said != "" and not titles.has(said):
					titles.append(said)
				died = died or said == ""
			if pr.card != null:
				early = h.moment_busy()
				card_at = f / 60.0
				break
		check("%s: the laugh, %s, the room dies, then the DANSE MACABRE card (%s, after %.1f s), no FREE ATTACKS over it (%s)" % ["come back to" if back else "played to", str(titles), pr.step_id(), card_at, str(free_up)],
			laughed and died and not early and not free_up and titles == ["DANSE MACABRE"] and pr.step_id() == "s29b" and card_at > 8.0 and h.look_on and h.look_lead == [0])
		pr.tapped()
		titles = []
		var bar := []   # what the red bar says from Wrath's turn to yours
		for f in 1200:
			await _game_step(1.0 / 60.0)
			if bar.is_empty() or bar[-1] != h.final_shown:
				bar.append(h.final_shown)
			if not h.dying_words.is_empty():
				var said := " ".join(h.dying_words.map(func(w): return w.text))
				if not titles.has(said):
					titles.append(said)
			if pr.step_id() == "s32" and pr.card != null:
				break
		# "you" is the learner: on Wrath's turn it said YOU LEAD (Ben's card "Say P1 LEADS (Recommended)", 2027-01-01)
		check("... the red bar names Wrath as the leader: %s" % str(bar), bar == ["DANSE MACABRE", "DANSE MACABRE · P1 LEADS", "DANSE MACABRE · BEAT 1040"])
		check("Wrath's 1000: %s, then your last turn's card" % str(titles), titles == ["PLAYER 1 REACHES 1000"] and pr.step_id() == "s32" and pr.card != null)
		_game_release()


## The last lesson's line names the round as the red bar above it does (Ben's card "DANSE MACABRE (Recommended)", 2026-12-29),
## and that longest of the lesson names stays clear of the Skip pill in the same row, at every size.
func test_last_lesson_name() -> void:
	for dev in TableScreen.DEVICES:
		_wipe()
		TableScreen.fake_device = dev
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
		h.start_practice()
		await process_frame
		var pr = h.practice
		pr._go(pr._index("jump"))
		for i in 5:
			await process_frame
		if pr.step_id() != "s29" or pr.card == null:
			check("%s: the last lesson's first card is up (%s)" % [dev, pr.step_id()], false)
			continue
		var skip: Button = pr.card.get_meta("skip")
		var line: Label = skip.get_parent().get_child(0)
		var gap: float = (skip.global_position.x - line.global_position.x - line.get_minimum_size().x) / h.pt_k
		check("%s: ‘%s’ names the round as the red bar does" % [dev, line.text], line.text.replace("\n", " · ") == "LESSON 7 OF 7 · " + h.FINAL_NAME)
		check("%s: ... %.1f points clear of Skip (8 or more)" % [dev, gap], gap >= 8.0)
		check("%s: ... in %d line(s), open enough to read, no taller than Skip" % [dev, line.get_line_count()], line.get_line_count() == (2 if dev in ["mini_half", "pro_third", "iphone", "iphone_max", "iphone17", "iphone15_max"] else 1) and line.get_theme_constant("line_spacing") >= 4.0 * h.pt_k and line.get_minimum_size().y <= skip.size.y)
	TableScreen.fake_device = ""

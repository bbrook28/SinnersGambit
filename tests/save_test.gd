## Save and resume (Stage 10b part 2; Ben's card, 2026-12-08: "Save and resume (Rec.)"): the match is saved after each
## turn and when the app goes to the background; after a kill and a relaunch, continue_match() returns to the exact turn on
## a pass page so no secret shows. Old or broken files are ignored, never a crash.
## A "kill" here frees the screen with no notification (nothing is saved on the way out), and one test kills a real
## second process (tests/save_child.gd). A "relaunch" is a new screen opened as ui/main.gd opens it.
## godot --headless --path . --script res://tests/save_test.gd
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const MatchSave = preload("res://ui/match_save.gd")
const Rules = preload("res://game/rules.gd")
const State = preload("res://game/state.gd")
const Version = preload("res://ui/version.gd")
const Practice = preload("res://ui/practice.gd")

var _fails := 0
var h

## The fields a save holds (game/state.gd's State and Seat variables, but cfg and rng), written out so dropping one from
## the save fails test_round_trip. A new field goes here as well as in game/state.gd.
const SAVED_MATCH := ["seats", "supply", "gone", "given", "given_to", "turn", "round_number", "turn_count", "phase", "winner", "draw", "loans",
	"t1_log", "cpu_hits", "danse", "danse_turns", "toll"]
const SAVED_SEAT := ["sin", "cpu", "points", "dice", "held", "bought", "purgatory", "last_roll", "last_score", "last_mult",
	"used_t1", "used_t2", "used", "spark_used", "hubris", "glance", "armed", "lethargic", "slowed", "last_target", "last_grasp",
	"last_used"]


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()   # past the script every die shows 4


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func _initialize() -> void:
	TableScreen.settings_path = "user://save_test_settings.cfg"
	MatchSave.path = "user://save_test_match.json"
	MatchSave.clear()
	Practice.practice_path = "user://save_test_practice.json"   # never the phone's own practice
	Practice.clear()
	# Stage 10e: a phone that has answered "New here?" (tests/practice_test.gd tests that card), so Play goes as before
	var c := ConfigFile.new()
	c.set_value("practice", "offered", true)
	c.save(TableScreen.settings_path)
	await test_round_trip()
	await test_after_turn()
	await test_mid_turn()
	await test_purgatory()
	await test_final_round()
	await test_leaving()
	await test_broken()
	await test_real_kill()
	await test_continue_card()
	await test_log_times()
	MatchSave.clear()
	print("save_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


# ---- helpers

## A table on these dice (a Faces, a seed, or random), Sins dealt as given, saving on.
func screen(dice, sins := ["wrath", "pride", "gluttony", "envy"], deal := true, saves := true) -> void:
	_drop()
	h = TableScreen.new()
	h.saves = saves
	h.rng = dice if dice != null else RandomNumberGenerator.new()
	h.sins = sins
	h.size = Vector2(1080, 2341)
	root.add_child(h)
	await process_frame
	await process_frame
	if deal:
		tap("deal")


## Kill: the screen goes with no notification, so only what was already saved is left.
func _drop() -> void:
	if h != null and is_instance_valid(h):
		h.get_parent().remove_child(h)
		h.free()
	h = null


## Relaunch as the app opens (main menu first, saving on), then Continue. Returns what continue_match() returned.
func relaunch(dice) -> bool:
	_drop()
	h = TableScreen.new()
	h.menu_first = true
	h.saves = true
	h.rng = RandomNumberGenerator.new()   # the launch's own table deals its Sins from it
	h.size = Vector2(1080, 2341)
	root.add_child(h)
	await process_frame
	await process_frame
	check("relaunch: the app opens on the main menu", h.main_menu.visible)
	if dice != null:
		h.rng = dice   # a test's scripted dice go on from where they were (the game restores its own random state)
	return h.continue_match()


## The app goes to the background.
func background() -> void:
	h._notification(Node.NOTIFICATION_APPLICATION_PAUSED)


func can_tap(key: String) -> bool:
	return h.btn.has(key) and is_instance_valid(h.btn[key]) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled


func tap(key: String) -> void:
	if not can_tap(key):
		check("tap ‘%s’ (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
		return
	h.btn[key].pressed.emit()


func turns(n := 1) -> void:
	for i in n:
		tap("ready")
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")


func give(seat: int, points: int) -> void:
	var had: int = h.s.seats[seat].points
	Rules.add_points(h.s, seat, points)
	if seat == h.s.turn and (h.s.phase == Rules.GAMBIT or h.s.phase == Rules.END):
		h.roll_before += h.s.seats[seat].points - had
		h.roll_after += h.s.seats[seat].points - had
	h._refresh()


func shown() -> String:
	return " ".join(_seen(h.view_root))


func _seen(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is CanvasItem and not c.visible:
			continue
		if (c is Label or c is Button) and c.text != "":
			out.append(c.text)
		out.append_array(_seen(c))
	return out


## The pass page is up, for this player (1-based).
func pass_to(n: int) -> bool:
	return can_tap("ready") and shown().contains("Pass the %s to" % h.device_word()) and h.pass_name.text == "Player %d" % n


## Everything a resumed match must have the same: the rules' state, the log, and the screen's match variables.
func picture() -> String:
	var sc := {}
	for k in MatchSave.SCREEN:
		if k != "view" and k != "fresh" and k != "act" and k != "news":
			sc[k] = h.get(k)
	return JSON.stringify([h.s.to_plain(), h.log.to_plain(), sc])


# ---- the tests

## Any match state survives the file: a random match, saved and read back after every turn.
func test_round_trip() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	await screen(r, ["lust", "greed", "wrath", "envy"])
	var same := true
	var bad := ""
	for i in 24:
		turns(1)
		var got := MatchSave.read(h)
		if got.is_empty() or JSON.stringify(got.state.to_plain()) != JSON.stringify(h.s.to_plain()) or JSON.stringify(got.log.to_plain()) != JSON.stringify(h.log.to_plain()):
			same = false
			bad = "turn %d" % h.s.turn_count
			break
		if h.s.phase == Rules.OVER:
			break
	check("a saved match reads back field for field, every turn of 24 (%s)" % bad, same)
	# #43 (rules as tests, step 1): compared with a list written out here, not with State.fields(), which to_plain is
	# built from (so that check could never fail: a field wrongly put in NOT_SAVED left both lists at once). A field added
	# to State or Seat fails here until it is added to the list below, on purpose.
	var keys: Array = h.s.to_plain().keys()
	var seat_keys: Array = h.s.to_plain().seats[0].keys()
	keys.sort()
	seat_keys.sort()
	var want: Array = SAVED_MATCH.duplicate()
	var seat_want: Array = SAVED_SEAT.duplicate()
	want.sort()
	seat_want.sort()
	check("every field of the match is in the file (match keys %s)" % str(keys), keys == want)
	check("every field of a seat is in the file (seat keys %s)" % str(seat_keys), seat_keys == seat_want)


## After each turn: saved at the pass; killed with no notification; the next turn's pass page comes back.
func test_after_turn() -> void:
	var dice := Faces.new([])
	await screen(dice)
	turns(2)
	var before := picture()
	await relaunch(dice)
	check("after two turns, killed with no background save: Continue opens Player 3’s pass page", pass_to(3) and h.view == "handover")
	check("... with the match as it was: points, dice, log, round (%s)" % str(h.s.seats.map(func(q): return q.points)), picture() == before and h.log.entries.size() == 2)
	turns(2)
	check("the match plays on from there: round 2, Player 1’s turn", h.s.round_number == 2 and pass_to(1))


## Mid-turn: rolled and bought a die, then the app goes to the background and is killed.
func test_mid_turn() -> void:
	var dice := Faces.new([4, 5, 6,  4, 4, 4,  5, 5, 5])
	await screen(dice)
	turns(1)
	tap("ready")
	tap("roll")
	tap("buy")
	var before := picture()
	var pts: int = h.s.seats[1].points
	background()
	check("the app to the background writes the save", MatchSave.exists())
	await relaunch(dice)
	check("mid-turn: Continue opens the pass page of the player whose turn it was (Player 2), not their dice", pass_to(2) and not h.btn.has("buy"))
	check("... the pass page names their points (%s)" % shown(), shown().contains("%d points" % pts))
	tap("ready")
	check("then the turn as it was: rolled, the die bought, the same points, log and ledger (%s)" % h.turn_steps,
		picture() == before and h.s.phase == Rules.GAMBIT and h.s.seats[1].bought == 1 and h.turn_steps.size() == 1 and can_tap("pass") and not can_tap("roll"))
	check("... and no second die can be bought this turn", not can_tap("buy"))
	tap("pass")
	check("the turn passes on to Player 3", pass_to(3))


## Purgatory: killed after the fall, and before the escape roll.
func test_purgatory() -> void:
	var dice := Faces.new([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 4, 5])
	await screen(dice)
	tap("ready")
	tap("roll")
	check("Player 1 falls into Purgatory", h.s.seats[0].purgatory and h.s.phase == Rules.END)
	background()
	await relaunch(dice)
	check("killed after the fall: Continue opens Player 1’s pass page, which says in Purgatory (%s)" % shown(), pass_to(1) and shown().contains("in Purgatory"))
	tap("ready")
	check("... then the turn as it was: PURGATORY, only End turn, the fall not played again",
		h.banner != null and h.banner.text == "PURGATORY" and h.s.phase == Rules.END and can_tap("pass") and not can_tap("roll") and h.seen_purg == h.s.turn_count)
	tap("pass")
	turns(3)
	check("back to Player 1, in Purgatory, before the escape roll", pass_to(1) and h.s.seats[0].purgatory)
	await relaunch(dice)
	check("killed before the escape roll (saved at the pass): Continue opens Player 1’s pass page in Purgatory", pass_to(1) and shown().contains("in Purgatory"))
	tap("ready")
	check("... and the roll is the escape roll", can_tap("roll") and h.btn.roll.text == "Roll to escape")
	tap("roll")
	check("one low die frees them (%s, queue %s)" % [str(h.s.seats[0].last_roll), str(dice.queue)], not h.s.seats[0].purgatory)


## The final round: killed with someone on the goal; the banner comes back, the log does not repeat it, and the round ends
## the match, which deletes the save.
func test_final_round() -> void:
	var dice := Faces.new([])
	await screen(dice)
	turns(1)
	tap("ready")
	tap("roll")
	give(1, 1000)
	h.s.danse_turns.fill(int(h.s.cfg.danse_turns))   # everyone has had their turns in it: this round is the last
	tap("pass")
	var finals: int = h.log.entries.filter(func(e): return e.text.begins_with("DANSE MACABRE")).size()
	check("Player 2 on %d: the final round has begun (DANSE MACABRE in the log once)" % h.s.seats[1].points, finals == 1)
	background()
	await relaunch(dice)
	check("killed in the final round: Continue opens Player 3’s pass page", pass_to(3))
	tap("ready")
	check("... the DANSE MACABRE banner is up (%s)" % h.final_shown, h.final_shown.begins_with("DANSE MACABRE"))
	check("... and the log does not say DANSE MACABRE again", h.log.entries.filter(func(e): return e.text.begins_with("DANSE MACABRE")).size() == 1)
	tap("roll")
	tap("pass")
	turns(1)
	check("the round ends the match: Player 2 wins", h.s.phase == Rules.OVER and h.s.winner == 1)
	check("a finished match leaves no save (no Continue)", not MatchSave.exists() and not h.can_continue())


## Leaving a match deletes its save; a table that was never dealt keeps a saved match; a screen that does not save
## writes nothing.
func test_leaving() -> void:
	await screen(Faces.new([]))
	turns(1)
	check("saved after the turn", MatchSave.exists())
	tap("ready")
	tap("roll")
	var st_was := JSON.stringify(h.s.to_plain())
	var log_was := JSON.stringify(h.log.to_plain())
	h.return_to_main()
	check("Stage 12i: the Menu’s Return to main menu keeps the match: saved mid-turn, Continue offered, the main menu up", MatchSave.exists() and h.can_continue() and h.main_menu.visible)
	var got := MatchSave.read(h)
	check("... the save is the match as it was when Return was tapped", not got.is_empty() and JSON.stringify(got.state.to_plain()) == st_was and JSON.stringify(got.log.to_plain()) == log_was)
	h.to_main_menu()
	check("... Sin selection’s Main menu then (nothing dealt) keeps it", MatchSave.exists())
	h.continue_match()
	h.to_main_menu()
	check("continued, then left by to_main_menu (the win screen’s Main menu, a finished match’s way out): the save is gone", not MatchSave.exists())
	await screen(Faces.new([]))
	turns(1)
	h.restart_match()
	check("Restart match: the save is gone", not MatchSave.exists())
	turns(1)
	h.to_sin_selection()
	check("Back to Sin selection: the save is gone", not MatchSave.exists())
	await screen(Faces.new([]))
	turns(1)
	await relaunch(null)
	h.restart_match()   # Restart match, confirmed
	check("continued, then restarted: the save is gone", not MatchSave.exists())
	await screen(Faces.new([]))
	turns(1)
	_drop()
	h = TableScreen.new()
	h.menu_first = true
	h.saves = true
	h.size = Vector2(1080, 2341)
	root.add_child(h)
	await process_frame
	await process_frame
	background()
	h.to_main_menu()   # Sin selection's Main menu with nothing dealt
	check("at launch, the app to the background and Sin selection’s Main menu keep the saved match", MatchSave.exists() and h.can_continue())
	MatchSave.clear()
	await screen(Faces.new([]), ["wrath", "pride", "gluttony", "envy"], true, false)
	turns(1)
	background()
	check("a screen that does not save (every other test and tool) writes nothing", not MatchSave.exists())


## Old, broken and impossible files: ignored (Continue not offered, continue_match false), never a crash; the main menu
## stays as it is.
func test_broken() -> void:
	await screen(Faces.new([]))
	turns(1)
	var good := FileAccess.get_file_as_string(MatchSave.path)
	var d: Dictionary = JSON.parse_string(good)
	var cases := {
		"no file": null,
		"empty file": "",
		"not JSON": "this is not a save {",
		"cut in half (killed while writing)": good.substr(0, good.length() / 2),
		"a JSON list": "[1, 2, 3]",
		"an older save version": _with(d, ["save_version"], 0),
		"a version 2 save, from before Stage 11d1 (the tithe and Allure)": _with(d, ["save_version"], 2),
		"a negative count of dice gone from the game": _with(d, ["state", "gone"], -1),
		"another game version": _with(d, ["game_version"], "0.0.1"),
		"a seat field missing": _without(d, ["state", "seats", 0], "points"),
		"a field of another type": _with(d, ["state", "turn"], "two"),
		"a turn out of range": _with(d, ["state", "turn"], 9),
		"five seats": _with(d, ["screen", "seats"], 5),
		"a die face of 7": _with(d, ["state", "seats", 0, "last_roll"], [7, 1, 1]),
		"two seats with one Sin": _with(d, ["state", "seats", 1, "sin"], "wrath"),
		"a finished match": _with(d, ["state", "winner"], 0),
		"an unknown page": _with(d, ["screen", "view"], "nowhere"),
		"a malformed log": _with(d, ["log", "entries"], [{"round": "x"}]),
		"the screen missing": _without(d, [], "screen"),
	}
	for name in cases:
		MatchSave.clear()
		if cases[name] != null:
			var f := FileAccess.open(MatchSave.path, FileAccess.WRITE)
			f.store_string(cases[name])
			f.close()
		var before := picture()
		var ok: bool = h.continue_match()
		check("%s: ignored (no Continue, nothing changed)" % name, not ok and not h.can_continue() and picture() == before)
	var f2 := FileAccess.open(MatchSave.path, FileAccess.WRITE)
	f2.store_string(good)
	f2.close()
	check("the good file still continues", h.can_continue())


func _with(d: Dictionary, keys: Array, v) -> String:
	var c: Dictionary = d.duplicate(true)
	var n = c
	for i in keys.size() - 1:
		n = n[keys[i]]
	n[keys[-1]] = v
	return JSON.stringify(c)


func _without(d: Dictionary, keys: Array, k: String) -> String:
	var c: Dictionary = d.duplicate(true)
	var n = c
	for key in keys:
		n = n[key]
	n.erase(k)
	return JSON.stringify(c)


## A real kill: tests/save_child.gd plays on seeded dice in its own process, rolls on the third turn, goes to the
## background and kills itself. This process continues the match: the same turn, state, log and dice to come.
func test_real_kill() -> void:
	MatchSave.clear()
	var out := []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script",
		"res://tests/save_child.gd", "--", "path=" + MatchSave.path], out, true)
	var text := "\n".join(out)
	var state := _after_tag(text, "CHILD STATE ")
	var lines := _after_tag(text, "CHILD LOG ")
	var rng := _after_tag(text, "CHILD RNG ")
	check("the child process played, saved and was killed (no line after its kill; no missing button)", state != "" and rng != "" and not text.contains("CHILD NO BUTTON") and MatchSave.exists())
	var ok := await relaunch(null)
	check("after the kill, Continue opens Player 3’s pass page", ok and pass_to(3))
	check("... with the match exactly as the killed process had it", JSON.stringify(h.s.to_plain()) == state and JSON.stringify(h.log.lines()) == lines)
	check("... and the dice go on as they would have (the random state is restored: %s)" % rng, str(h.rng.state) == rng)
	tap("ready")
	check("... rolled, as it was", h.s.phase == Rules.GAMBIT and can_tap("pass"))


func _after_tag(text: String, tag: String) -> String:
	for line in text.split("\n"):
		var at := line.find(tag)
		if at >= 0:
			return line.substr(at + tag.length()).strip_edges()
	return ""


## A launch as the app opens it (main menu first, saving on), with nothing continued yet.
func launch() -> void:
	_drop()
	h = TableScreen.new()
	h.menu_first = true
	h.saves = true
	h.rng = RandomNumberGenerator.new()
	h.size = Vector2(1080, 2341)
	root.add_child(h)
	await process_frame
	await process_frame


## Stage 10b3 (Ben's cards, 2026-12-08: "Play opens a choice card (Rec.)", "Ask first (Rec.)"): with a match saved, Play
## asks Continue match or New match; New match asks "Start a new match? This ends your saved match." before the save goes.
func test_continue_card() -> void:
	MatchSave.clear()
	await launch()
	tap("play")
	check("continue card: no save, Play goes straight to the setup page", not h.confirm_card.visible and not h.main_menu.visible and h.fresh)
	await screen(Faces.new([]))
	turns(1)
	var before := picture()
	await launch()
	tap("play")
	check("continue card: with a save, Play opens the choice card over the main menu", h.confirm_card.visible and h.main_menu.visible)
	check("continue card: its buttons are Continue match (gold) and New match", h.confirm_yes_btn.text == "Continue match"
		and h.confirm_yes_btn.get_meta("kind") == "main" and h.confirm_no_btn.text == "New match")
	tap("confirm_yes")
	check("continue card: Continue match returns to the saved turn’s pass page", not h.confirm_card.visible and not h.main_menu.visible and pass_to(2))
	check("continue card: the same match as saved", picture() == before)
	await launch()
	tap("play")
	tap("confirm_no")
	check("new match: asks first, with the words of Ben’s card", h.confirm_card.visible and h.confirm_title.text == "Start a new match?"
		and h.confirm_text.text == "This ends your saved match." and h.confirm_yes_btn.text == "New match" and h.confirm_no_btn.text == "Back")
	check("new match: the save is still there while it asks", MatchSave.exists())
	tap("confirm_no")
	check("new match: Back returns to the choice card", h.confirm_card.visible and h.confirm_yes_btn.text == "Continue match" and MatchSave.exists())
	tap("confirm_no")
	tap("confirm_yes")
	check("new match: confirmed, the save is gone and the setup page is up", not MatchSave.exists() and not h.confirm_card.visible
		and not h.main_menu.visible and h.fresh)
	await launch()
	tap("play")
	check("new match: on the next launch Play asks nothing", not h.confirm_card.visible and not h.main_menu.visible)
	_drop()


## Stage 13e (Ben's card before 13a, "Add times to log (Rec.)"): each log entry keeps its time into the match; a save keeps
## the times and the clock, and Continue goes on from there; a save from before the times (version 4 all the same, no
## "at" and no "clock") still loads, its entries with no time; a time that is not a number is refused.
func test_log_times() -> void:
	var dice := Faces.new([])
	await screen(dice)
	tap("ready")
	h.log.clock = 65.4
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.log.clock = 71.0
	tap("pass")
	var at: Array = h.log.entries.map(func(e): return e.get("at"))
	check("13e log times: each entry has its time into the match (%s)" % str(at), at.size() >= 1 and is_equal_approx(float(at[0]), 65.4))
	check("13e log times: the timed line puts it after the round, the plain line is as before (%s)" % h.log.lines(true)[0],
		h.log.lines(true)[0].begins_with("R1 1:05 Player 1 (Wrath): rolled") and h.log.lines()[0].begins_with("R1 Player 1 (Wrath): rolled"))
	await relaunch(dice)
	var at2: Array = h.log.entries.map(func(e): return e.get("at"))
	check("13e log times: Continue keeps every entry’s time and the clock goes on from the save (%s, clock %.1f)" % [str(at2), h.log.clock],
		at2 == at and h.log.clock >= 71.0 - 0.001 and h.log.entries[0].at is float)
	# a save made before the times: no "at", no "clock"
	var d := MatchSave.to_dict(h)
	d.log.erase("clock")
	for e in d.log.entries:
		e.erase("at")
	var old := MatchSave.from_dict(JSON.parse_string(JSON.stringify(d)), h, "a pre-13e save")
	check("13e log times: a version-4 save from before the times loads; its entries show no time and the clock is 0",
		not old.is_empty() and old.log.lines(true) == old.log.lines() and old.log.clock == 0.0)
	for e in d.log.entries:
		e["at"] = "late"
	check("13e log times: an entry whose time is not a number is refused (an error is logged on purpose)",
		MatchSave.from_dict(JSON.parse_string(JSON.stringify(d)), h, "a test file with a bad time").is_empty())
	# the clock: on while the match is on screen, held on the main menu and once the match is over
	var c0: float = h.log.clock
	h._tick_clock(0.5)
	var on: bool = is_equal_approx(h.log.clock, c0 + 0.5)
	h.main_menu.visible = true
	h._tick_clock(0.5)
	var menu_held: bool = is_equal_approx(h.log.clock, c0 + 0.5)
	h.main_menu.visible = false
	h.s.phase = Rules.OVER
	h._tick_clock(0.5)
	check("13e log times: the clock runs on the table (%s), not under the main menu (%s), not once the match is over (%s)" % [on, menu_held, is_equal_approx(h.log.clock, c0 + 0.5)],
		on and menu_held and is_equal_approx(h.log.clock, c0 + 0.5))
	MatchSave.clear()

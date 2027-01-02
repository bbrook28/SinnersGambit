## The bugs of the sweep of 2026-12-26 and 27 (docs/RECEIPTS.md "#132"), each played on the table as a person meets it:
## what a restarted match keeps, a moment cut short by a redraw, the saved match after the practice, the match log's
## numbers, and Whisper of Desire's limit at the goal.
## godot --headless --path . --script res://tests/sweep_bugs_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const MatchSave = preload("res://ui/match_save.gd")
const MatchLog = preload("res://ui/match_log.gd")
const Config = preload("res://game/config.gd")


func _initialize() -> void:
	await run("sweep_bugs_test", [test_restart_cpu_solo, test_restart_cpu_three_people, test_restart_like_fresh, test_restart_master,
		test_awaken_cut_menu, test_awaken_cut_turned, test_cross_cut, test_practice_keeps_save, test_practice_new_match,
		test_grasp_whisper_cost, test_whisper_limit, test_whisper_limit_shown, test_slowed_lust, test_best_with_superiority, test_swap_costs_all_points, test_same_names])


func _until(f: Callable, limit: float) -> bool:
	var t := 0.0
	while t < limit:
		if f.call():
			return true
		await _game_step(0.1)
		t += 0.1
	return f.call()


## The person's turn: roll, no swap, End turn.
func _person() -> void:
	if can_tap("ready"):
		tap("ready")
	await _until(func(): return can_tap("roll"), 30)
	tap("roll")
	await _until(func(): return can_tap("settle") or can_tap("pass"), 20)
	if can_tap("settle"):
		tap("settle")
	await _until(func(): return can_tap("pass"), 20)
	tap("pass")


func _table(people: Array, sins := ["gluttony", "pride", "greed", "envy"]) -> void:
	TableScreen.rules_over = {}
	await screen(null, 7, false, sins)
	h.start_cpu_match(people)


func _where() -> String:
	return "turn %d, the computer's step '%s', view %s" % [h.s.turn_count, h.cpu_play.phase if h.cpu_play != null else "-", h.view]


# ---- a restarted match

## Restart while the first computer plays: turn 1 of the new match has the number of the turn it was playing.
func test_restart_cpu_solo() -> void:
	for step in ["pass", "swap"]:
		await _table([0])
		await _person()
		var met: bool = await _until(func(): return h.s.turn_count == 1 and h.cpu_play.phase == step, 30)
		h._on_menu()
		h.restart_match()
		await _person()
		var on: bool = await _until(func(): return h.s.turn_count >= 2, 60)
		check("Restart at the first computer's step '%s' (met %s): it plays the new match (%s)" % [step, met, _where()], met and on)


func test_restart_cpu_three_people() -> void:
	await _table([0, 1, 2])
	for i in 3:
		await _person()
	await _until(func(): return h.s.turn_count >= 4, 60)
	h.restart_match()
	for i in 3:
		await _person()
	var on: bool = await _until(func(): return h.s.turn_count >= 4, 60)
	check("three people and a computer, Restart after its first turn: it plays again (%s)" % _where(), on)


## What may differ from a fresh match after Restart: counters that only go up, the page's own name, and the last match's
## names and points, kept on purpose. Anything else is a leftover: reset it in new_match (ui/table/shared.gd), do not
## add it here.
const KEPT := ["page_key", "page_gen", "cue_wait_gen", "big_id", "result_seq", "last_names", "last_points"]
## Leftovers a run may not reach, set by hand.
const SET := {"seen_purg": 0, "seen_watch": 0, "seen_escape": 0, "returned": "Your die came back.", "arrivals": [{"seat": 0, "from": 1}],
	"cpu_pick": "die", "spark_beat": true, "cross_hold": true, "roll_purg": true, "dice_swapped": true, "seen_supply": 1, "feast_index": 2, "hint_override": "Old words.", "final_shown": "DANSE MACABRE · BEAT 1000",
	"felt_seen": "old", "win_seen": "0:9", "big_key": "roll:0", "resume_as_was": 0, "turn_start_due": true}


func _is_plain(v) -> bool:
	if typeof(v) in [TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID]:
		return false
	if v is Array:
		return v.all(func(x): return _is_plain(x))
	if v is Dictionary:
		return v.values().all(func(x): return _is_plain(x))
	return true


func _values() -> Dictionary:
	var out := {}
	for p in h.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not p.usage & PROPERTY_USAGE_EDITOR and not KEPT.has(p.name) and _is_plain(h.get(p.name)):
			out[p.name] = var_to_str(h.get(p.name))
	return out


## Every plain value of the screen after Restart is a fresh match's, wherever in the match it was tapped.
func test_restart_like_fresh() -> void:
	await _table([0], ["greed", "lust", "wrath", "envy"])
	var fresh := _values()
	check("the comparison reads the screen (%d values)" % fresh.size(), fresh.size() > 100 and SET.keys().all(func(k): return fresh.has(k)))
	for step in ["swap_target", "buy"]:
		await _table([0], ["greed", "lust", "wrath", "envy"])
		await _person()
		await _until(func(): return h.s.turn_count >= 4, 200)
		await _person()
		var met: bool = await _until(func(): return h.cpu_play.phase == step or h.s.turn_count >= 8, 200) and h.s.turn_count < 8
		for k in SET:
			h.set(k, SET[k])
		h.restart_match()
		var now := _values()
		var left := []
		for k in now:
			if not fresh.has(k) or now[k] != fresh[k]:
				left.append("%s = %s" % [k, now[k].left(40).replace("\n", " ")])
		check("Restart at a computer's step '%s' of round 2 (met %s) leaves nothing of the old match (%s)" % [step, met, "; ".join(left)], met and left.is_empty())
	# with motion on, while the person's dice are still landing: the new match does not wait for them
	await _table([0], ["greed", "lust", "wrath", "envy"])
	h.animate = true
	h._refresh()
	await _until(func(): return can_tap("roll"), 5.0)
	tap("roll")
	await _game_step(0.1)
	var landing: bool = h.holding
	h.restart_match()
	check("Restart while the dice land (%s): the new match has none landing (holding %s, reveal %s)" % [landing, h.holding, h.rev], landing and not h.holding and h.rev.is_empty())
	_game_release()


func _fall() -> bool:
	if can_tap("ready"):
		tap("ready")
	h.animate = true
	h._refresh()
	await _until(func(): return can_tap("roll"), 5.0)
	tap("roll")
	return await _until(func(): return h.master_rise != null and is_instance_valid(h.master_rise), 4.0)


func test_restart_master() -> void:
	TableScreen.rules_over = {"abilities_round": 1}
	await screen([1, 1, 1, 1, 1, 1], 1, false)
	var first: bool = await _fall()
	h.restart_match()
	var again: bool = await _fall()
	check("a fall on the first turn shows the Master (%s), and the same fall after Restart does too (%s)" % [first, again], first and again)
	_game_release()


# ---- a moment cut short by a redraw

## A computer's awakening card up, tapped away, then what(): the computer must play on.
func _awaken_cut(name: String, what: Callable) -> void:
	TableScreen.rules_over = {}
	await screen([5, 4, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.start_cpu_match([3])
	h.s.round_number = 2
	h.s.turn = 0
	h.s.turn_count = 4
	h.awaken_seen = -1
	h.awaken_state = ""
	h.animate = true
	h._refresh()
	await _until(func(): return h.awaken_state == "card" and is_instance_valid(h.awaken_card) and h.awaken_card.modulate.a >= 0.999, 15)
	h.cpu_play.tapped()
	await _game_step(0.1)
	var leaving: bool = h.awaken_state == "leaving"
	await what.call()
	var on: bool = await _until(func(): return h.s.turn_count > 4, 40)
	check("%s while the awakening card fades out (it was: %s): the computer plays on (%s)" % [name, leaving, _where()], leaving and on)
	_game_release()


func test_awaken_cut_menu() -> void:
	await _awaken_cut("the Menu opened and closed", func():
		h._on_menu()
		await _game_step(1.0)
		h._on_menu_close())


func test_awaken_cut_turned() -> void:
	var was: Vector2i = root.size
	await _awaken_cut("the phone turned", func():
		root.size = Vector2i(2340, 1080)
		h.size = Vector2(2340, 1080)
		h._on_resized())
	root.size = was


func test_cross_cut() -> void:
	for cut in [false, true]:
		await screen([6, 1, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
		h.s.seats[0].points = 940
		h.animate = true
		h._refresh()
		tap("ready")
		tap("roll")
		await _game_step(h.rev_count_at)
		await _game_step(1.2)
		var playing: bool = h.cross_hold and not h.final_box.visible
		if cut:
			h._refresh()
		await _game_step(10.0)
		var bar: bool = h.final_box.visible
		tap("pass")
		await _game_step(3.0)
		if can_tap("ready"):
			tap("ready")
		await _game_step(4.0)
		check("crossing 1000%s: no DANSE MACABRE bar while its moment plays (%s), there after it (%s) and on the next turn (%s)" % [", redrawn half way" if cut else "", playing, bar, h.final_box.visible],
			playing and bar and h.final_box.visible)
		_game_release()


# ---- the saved match after the practice

func _end_practice_page() -> void:
	h.main_menu.visible = false
	h.start_practice()
	await frames()
	h.s.phase = Rules.OVER
	h.s.winner = 0
	h.view = "turn"
	h._refresh()
	await frames()
	tap("practice_real")
	await frames()


## A match on 777 points saved, then the practice's end page and its "Play a real match".
func _after_practice() -> void:
	TableScreen.rules_over = {}
	MatchSave.path = "user://sweep_bugs_match.json"
	MatchSave.clear()
	await screen(null, 5, false, ["gluttony", "pride", "greed", "envy"])
	h.saves = true
	h.start_cpu_match([0])
	h.s.seats[0].points = 777
	h.return_to_main()
	await _end_practice_page()


func _saved_points() -> int:
	var got: Dictionary = MatchSave.read(h)
	return int(got.state.seats[0].points) if not got.is_empty() else -1


func _save_done(was: String) -> void:
	h.saves = false
	MatchSave.clear()
	MatchSave.path = was


func _asks(head: String) -> bool:
	return h.confirm_card.visible and str(h.confirm_words[0]) == head


func test_practice_keeps_save() -> void:
	var was: String = MatchSave.path
	await _after_practice()
	check("Play a real match with a match saved asks as Play does (%s), the match still saved (%d points)" % [str(h.confirm_words), _saved_points()],
		_asks("Saved match") and h.confirm_words.has("Continue match") and h.confirm_words.has("New match") and h.practice == null and _saved_points() == 777)
	if h.confirm_card.visible:
		h._on_confirm_yes()
		await frames()
	check("Continue match opens it (%d points, main menu %s, setup %s)" % [h.s.seats[0].points, h.main_menu.visible, h.howto.visible],
		h.s.seats[0].points == 777 and not h.main_menu.visible and not h.howto.visible and not h.confirm_card.visible)
	_save_done(was)


func test_practice_new_match() -> void:
	var was: String = MatchSave.path
	await _after_practice()
	if h.confirm_card.visible:
		h._on_confirm_no()
	check("New match asks first, the match still saved (%d)" % _saved_points(), _asks("Start a new match?") and _saved_points() == 777)
	if h.confirm_card.visible:
		h._on_confirm_no()
	check("Back returns to the choice, nothing lost (%d)" % _saved_points(), _asks("Saved match") and _saved_points() == 777)
	if h.confirm_card.visible:
		h._on_confirm_no()
		h._on_confirm_yes()
		await frames()
	check("New match confirmed: the save is gone and setup is up (%d, setup %s, main menu %s)" % [_saved_points(), h.howto.visible, h.main_menu.visible],
		_saved_points() == -1 and h.howto.visible and not h.main_menu.visible and not h.confirm_card.visible)
	await _end_practice_page()
	check("with nothing saved it opens setup and asks nothing", h.howto.visible and not h.main_menu.visible and not h.confirm_card.visible and h.practice == null)
	_save_done(was)


# ---- Whisper of Desire at the goal

func _rules(sins: Array, faces := []) -> Object:
	return Rules.new_match(Config.merged({"seats": 4, "abilities_round": 1}), Faces.new(faces), sins)


## Envy's copy: refused with nothing paid, or paid and swapped, never paid for nothing. armed: the die is Pride's, whose
## Superiority takes 20 (Ben's card, 2026-12-27: "Count the 20 (Recommended)").
func test_grasp_whisper_cost() -> void:
	for armed in [false, true]:
		for pts in range(900, 1101, 10):
			var s = _rules(["lust", "envy", "greed", "pride"])
			var cost: int = int(s.cfg.grasp_cost)
			var toll: int = int(s.cfg.superiority_loss) if armed else 0
			s.turn = 1
			s.turn_count = 1
			s.phase = Rules.GAMBIT
			s.t1_log = [{"turn": 0, "key": "whisper"}]
			s.seats[1].points = pts
			s.seats[1].last_roll = [1, 4, 4]
			s.seats[3].last_roll = [6, 5, 1]
			s.seats[3].armed = armed
			var a := {"key": "whisper", "mine": 0, "target": 3, "theirs": 0}
			var why: String = Rules.block(s, "grasp", a)
			var ends: int = pts - cost - toll + 60
			var crosses: bool = pts - cost < 1000 and ends >= 1000
			Rules.use(s, "grasp", a)
			var fine: bool = (why == Rules.whisper_cross_text(s.cfg) and s.seats[1].points == pts) if crosses else (why == "" and s.seats[1].last_roll[0] == 6 and s.seats[1].points == ends)
			if not fine or pts in [900, 960, 970, 980, 1000, 1100]:
				check("Envy on %d copies Whisper%s: %s (‘%s’, now %d)" % [pts, ", Superiority armed" if armed else "", "refused, nothing paid" if crosses else "ends on %d" % ends, why, s.seats[1].points], fine)


## Lust (Ben's cards, 2026-12-27: "Count the 50 (Recommended)", "Count the 20 (Recommended)"): refused only if the swap
## would really end on 1000 or more. Every total from 840 to 999.
func test_whisper_limit() -> void:
	for armed in [false, true]:
		for falling in [true, false]:
			var wrong := []
			var edge := -1   # the lowest total refused
			for pts in range(840, 1000):
				var s = _rules(["lust", "envy", "greed", "pride"], [1, 2, 3] if falling else [1, 4, 4])
				var toll: int = int(s.cfg.superiority_loss) if armed else 0
				s.seats[0].points = pts
				s.seats[3].last_roll = [6, 1, 1]
				s.seats[3].armed = armed
				Rules.roll(s)
				var a := {"mine": 0, "target": 3, "theirs": 0}
				var plain: int = pts + (0 if falling else 80)
				var ends: int = pts - toll + (60 - 50 if falling else 140)
				var refused: bool = plain < 1000 and ends >= 1000
				var why: String = Rules.block(s, "whisper", a)
				var best: Array = Rules.whisper_best(s, 0, 3)
				Rules.use(s, "whisper", a)
				if refused and edge < 0:
					edge = pts
				if not ((why == Rules.whisper_cross_text(s.cfg) and best != [0, 0] and s.phase == Rules.SWAP and s.seats[0].points == pts) if refused else (why == "" and best == [0, 0] and s.seats[0].points == ends)):
					wrong.append(pts)
			var want: int = (-1 if armed else 990) if falling else (880 if armed else 860)
			check("Lust, a roll that %s%s: refused from %d on (%d), every total from 840 to 999 right (wrong: %s)" % ["falls" if falling else "scores 80", ", Superiority armed" if armed else "", want, edge, str(wrong)],
				edge == want and wrong.is_empty())


## On screen, on 820 with 120 rolled, only the 1 to swap: Pride's 6, Superiority armed, ends on 980 and can be taken;
## Gluttony's 6 ends on 1000 and cannot. The log does not call that swap refused and then show it.
func test_whisper_limit_shown() -> void:
	for armed in [true, false]:
		TableScreen.rules_over = {"abilities_round": 1}
		await screen([1, 6, 6], 1, false, ["lust", "pride", "gluttony", "envy"])
		h.s.seats[0].points = 820
		h.s.seats[1].armed = armed
		h.s.seats[1].last_roll = [6, 1, 1]
		h.s.seats[2].last_roll = [6, 1, 1]
		h.s.seats[3].last_roll = [1, 1, 1]
		h._refresh()
		tap("ready")
		tap("roll")
		if armed:
			check("the swap is open", can_tap("whisper"))
			tap("whisper")
			check("Pride can be picked (%s), Gluttony cannot (%s)" % [can_tap("target1"), can_tap("target2")], can_tap("target1") and not can_tap("target2"))
			if can_tap("target1"):
				tap("target1")
			check("she ends on 980 (%d)" % h.s.seats[0].points, h.s.seats[0].points == 980)
		else:
			check("no swap is open", not can_tap("whisper"))
			tap("settle")
		var said: bool = h.log.lines().any(func(l): return l.contains("Whisper of Desire refused: a 1 for a 6"))
		check("Superiority %sarmed: the log %s" % ["" if armed else "not ", "does not call the swap refused" if armed else "says the swap was refused"], said != armed)


# ---- the match log

## Lust, slowed by Lethargic Aura, is offered a swap; the log's line of the roll must say it was slowed, however it ends.
func _slowed(swap: bool, saved := false) -> void:
	TableScreen.rules_over = {"abilities_round": 1}
	await screen([5, 2, 4, 4], 1, false, ["lust", "sloth", "gluttony", "envy"])   # the first die rolled twice: 5, then 2
	h.s.seats[0].lethargic = true
	for i in [1, 2, 3]:
		h.s.seats[i].last_roll = [6, 6, 6]
	h._refresh()
	tap("ready")
	tap("roll")
	check("a slowed Lust is asked to swap or score", can_tap("settle") and h.s.phase == Rules.SWAP)
	if saved:
		var got: Dictionary = MatchSave.from_dict(JSON.parse_string(JSON.stringify(MatchSave.to_dict(h))), h, "the test")
		check("the match saved at the swap reads back", not got.is_empty())
		if not got.is_empty():
			h.s = got.state
			h.s.rng = h.rng
			h._refresh()
	if swap:
		tap("whisper")
		if can_tap("target1"):
			tap("target1")
	else:
		tap("settle")
	var said := ""
	for e in h.log.entries:
		if str(e.text).begins_with("rolled"):
			said = str(e.text)
	check("... %s%s: the log says the roll was slowed (‘%s’)" % ["swaps" if swap else "scores", ", saved and read back" if saved else "", said], said.contains("Lethargic Aura"))


func test_slowed_lust() -> void:
	await _slowed(true)
	await _slowed(false, true)
	await _slowed(false)
	var plain: Dictionary = h.s.to_plain()
	for sd in plain.seats:
		sd.erase("slowed")
	var why: String = h.s.get_script().new().from_plain(plain)
	check("a match saved before the roll kept that it was slowed still loads (‘%s’)" % why, why == "")
	tap("pass")
	turns(3)
	var n: int = h.log.entries.size()
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	var next: Array = h.log.entries.slice(n).filter(func(e): return str(e.text).begins_with("rolled"))
	check("Lust's next roll, not slowed, does not say it was (%s)" % str(next.map(func(e): return e.text)), next.size() == 1 and not str(next[0].text).contains("Lethargic Aura"))


func test_best_with_superiority() -> void:
	for falling in [false, true]:
		for armed in [false, true]:
			TableScreen.rules_over = {"abilities_round": 1}
			await screen([2, 1, 3] if falling else [2, 4, 5], 1, false, ["lust", "pride", "gluttony", "envy"])
			h.s.seats[0].points = 300
			h.s.seats[1].points = 300
			h.s.seats[1].last_roll = [6, 1, 1]
			h.s.seats[1].armed = armed
			for i in [2, 3]:
				h.s.seats[i].last_roll = [1, 1, 1]
			h._refresh()
			tap("ready")
			var n: int = h.log.entries.size()
			tap("roll")
			tap("whisper")
			if can_tap("target1"):
				tap("target1")
			var sum := 300
			var steady := true
			for e in h.log.entries.slice(n):
				if str(e.who).contains("Lust"):
					sum += int(e.delta)
					steady = steady and sum == int(e.total)
			var name := "Lust swaps%s, Superiority %sarmed" % [" on a falling roll" if falling else "", "" if armed else "not "]
			check("%s: each log line's change leads to its total, and they end on the points (%d, %d)" % [name, sum, h.s.seats[0].points], steady and sum == h.s.seats[0].points)
			check("%s: BEST is what the roll scored, %d (says %d)" % [name, h.s.seats[0].last_score, h.win_stats()[0].best], int(h.win_stats()[0].best) == h.s.seats[0].last_score)


## 60 points, a falling roll, Superiority armed: it takes 20 and the swap the 40 left, not 50 (points never go under 0).
func test_swap_costs_all_points() -> void:
	TableScreen.rules_over = {"abilities_round": 1}
	await screen([2, 1, 3], 1, false, ["lust", "pride", "gluttony", "envy"])
	h.s.seats[0].points = 60
	h.s.seats[1].last_roll = [6, 1, 1]
	h.s.seats[1].armed = true
	for i in [2, 3]:
		h.s.seats[i].last_roll = [1, 1, 1]
	h._refresh()
	tap("ready")
	tap("roll")
	tap("whisper")
	if can_tap("target1"):
		tap("target1")
	var totals: Array = h.log.entries.filter(func(e): return str(e.who).contains("Lust")).map(func(e): return int(e.total))
	var lg: Dictionary = h.ledger(0)
	var sum: int = int(lg.from)
	for r in lg.rows:
		sum += int(r[1])
	check("a swap that takes the last points: the log's totals never go under 0 (%s) and the ledger adds up (%d, %d points)" % [str(totals), sum, h.s.seats[0].points],
		totals.min() == 0 and totals[-1] == 60 and sum == h.s.seats[0].points and h.s.seats[0].points == 60)


## Two players typed the same name: the points taken are counted on the one they were taken from.
func test_same_names() -> void:
	for t in [2, 3]:
		TableScreen.rules_over = {"abilities_round": 1}
		await screen([4, 4, 4], 1, false, ["gluttony", "wrath", "sloth", "envy"])
		h.player_names = ["Ann", "Bo", "Sam", "Sam"]
		for i in [1, 2, 3]:
			h.s.seats[i].points = 300
		h.s.seats[0].points = 100
		h._refresh()
		tap("ready")
		tap("roll")
		tap("bite")
		if can_tap("target%d" % t):
			tap("target%d" % t)
		var took: int = 300 - h.s.seats[t].points
		var want := [0, 0, 0, 0]
		want[t] = took
		var lost: Array = h.win_stats().map(func(x): return int(x.lost))
		check("two players named Sam, Player %d bitten for %d: LOST is theirs (%s)" % [t + 1, took, str(lost)], took > 0 and lost == want)
		var back := MatchLog.new()
		var why: String = back.from_plain(MatchSave._ints(JSON.parse_string(JSON.stringify(h.log.to_plain()))))
		var four := range(4)
		var after: Array = back.stats(four.map(func(i): return h.who(i)), four.map(func(i): return h.seat_name(i))).map(func(x): return int(x.lost)) if why == "" else [why]
		check("... and after the log was saved and read back (%s)" % str(after), after == want)
	# an entry saved before the seat was kept with the change is read by the name, as it was
	var old := MatchLog.new()
	old.add(1, "Ann (Gluttony)", "used Voracious Bite on Bo", 20, 120, [["Bo", -20, 80]])
	check("a log entry with no seat is still counted, by its name", int(old.stats(["Ann (Gluttony)", "Bo (Wrath)"], ["Ann", "Bo"])[1].lost) == 20)

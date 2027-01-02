## Stage 13e: whole matches with CPUs on the table screen, played to their end on the game's own clock (_game_step): three
## with one person and three CPUs (one of them saved and continued in the middle), one with two people and two CPUs. The
## person's turns are played by game/cpu.gd through the screen's own taps (as cpu_screen_test's test_whole_match). A
## match that stops moving fails loudly (a step or a whole match over its limit is a FAIL with where it stood), and each
## match's log is held against what the rules did: one roll a turn, the dice bought and the abilities the rules took
## (sampled from the seats each step), and its times never going back.
## godot --headless --path . --script res://tests/cpu_match_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Cpu = preload("res://game/cpu.gd")
const MatchSave = preload("res://ui/match_save.gd")
const MatchLog = preload("res://ui/match_log.gd")

const SAVE_AT := "user://cpu_match_test_match.json"
const STEP_LIMIT := 60.0     # game seconds a CPU turn, or a person's move, may take before the match counts as stuck
const MOVES_LIMIT := 400     # turns a match may take before it counts as stuck

var moves := {}              # what the rules did, "turn_count:seat:what" -> true (sampled every step, _sample)
var stuck := ""              # where a match stopped moving, or ""


func _initialize() -> void:
	await run("cpu_match_test", [
		test_solo_a,
		test_solo_b_saved,
		test_solo_c,
		test_two_people,
	])


func test_solo_a() -> void:
	await _match("solo A", 7, ["wrath", "lust", "gluttony", "envy"], [0], -1)


func test_solo_b_saved() -> void:
	await _match("solo B, saved", 11, ["pride", "greed", "sloth", "wrath"], [2], 3)


func test_solo_c() -> void:
	await _match("solo C", 23, ["envy", "wrath", "lust", "pride"], [3], -1)


func test_two_people() -> void:
	await _match("two people", 5, ["gluttony", "wrath", "greed", "envy"], [0, 2], -1)


## One whole match: these Sins, the people in these seats, rules as built (abilities from round 2), the seed's dice. With
## save_round >= 0 the match is left for the main menu and continued at the first CPU turn of that round.
func _match(label: String, seed_value: int, sins: Array, people: Array, save_round: int) -> void:
	TableScreen.fake_device = ""
	await screen(null, seed_value, false, sins)
	TableScreen.rules_over = {}
	h.start_cpu_match(people)
	moves = {}
	own = {}
	last_tc = -1
	stuck = ""
	var was_path: String = MatchSave.path
	var saved := {}
	if save_round >= 0:
		MatchSave.path = SAVE_AT
		MatchSave.clear()
		h.saves = true
	var turns := 0
	var cpu_times: Array = []
	while h.s.phase != Rules.OVER and stuck == "":
		turns += 1
		if turns > MOVES_LIMIT:
			stuck = "over %d turns, round %d" % [MOVES_LIMIT, h.s.round_number]
			break
		if save_round >= 0 and saved.is_empty() and h.s.round_number == save_round and h.cpu_turn():
			saved = await _save_and_continue()
		if h.cpu_turn():
			var tc: int = h.s.turn_count
			var took: float = await _until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER or h.person_choosing(), STEP_LIMIT)
			if took >= 0.0 and h.person_choosing():
				var t: int = int(h.act.args.target)
				_tap_or_stuck("choose_points" if Cpu.choice(h.s, t, h.act.key, Cpu.bot()) == "points" else "choose_die")
				var more: float = await _until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER, STEP_LIMIT)
				took = -1.0 if more < 0.0 else took + more
			if took < 0.0 and stuck == "":
				stuck = "a CPU turn over %.0f s: round %d, Player %d, step %s, view %s" % [STEP_LIMIT, h.s.round_number, h.s.turn + 1, h.cpu_play.phase, h.view]
			cpu_times.append(took)
		else:
			await _person_turn()
	if save_round >= 0:
		MatchSave.clear()
		MatchSave.path = was_path
		h.saves = false
	check("13e %s: no step stuck (%s)" % [label, stuck if stuck != "" else "none"], stuck == "")
	check("13e %s: played to its end on the game clock: round %d, %s; %d CPU turns, longest %.2f s" % [label, h.s.round_number, "Player %d wins" % (h.s.winner + 1) if h.s.winner >= 0 else "a draw %s" % str(h.s.draw), cpu_times.size(), cpu_times.max() if not cpu_times.is_empty() else 0.0],
		h.s.phase == Rules.OVER and (h.s.winner >= 0 or not h.s.draw.is_empty()) and cpu_times.size() > 10)
	if save_round >= 0:
		check("13e %s: saved on round %d’s CPU turn and continued (%s)" % [label, save_round, str(saved)],
			saved.get("saved", false) and saved.get("continued", false) and saved.get("view", "") == "turn" and saved.get("kinds", []) == h.s.seats.map(func(q): return q.cpu))
	_log_against_rules(label)


## The log against the rules: a roll entry for every turn the rules counted, one entry a die bought, one entry an ability
## the rules took (a Jealous Grasp and the ability it copies are one move), the match's end once; the times never go back
## and the last is later than the first.
func _log_against_rules(label: String) -> void:
	var es: Array = h.log.entries
	var texts: Array = es.map(func(e): return str(e.text))
	var rolls: int = texts.filter(func(x): return x.begins_with(MatchLog.ROLLED)).size()
	var buys: int = texts.filter(func(x): return x.begins_with("bought a die")).size()
	var ends: int = texts.filter(func(x): return x.begins_with("wins at the end") or x.begins_with("draw at the end")).size()
	var r_buys: int = moves.keys().filter(func(k): return k.ends_with(":buy")).size()
	var r_uses: int = moves.keys().filter(func(k): return not (k.ends_with(":buy") or k.ends_with(":toll"))).size()
	var r_tolls: int = moves.keys().filter(func(k): return k.ends_with(":toll")).size()
	var tolls: int = texts.filter(func(x): return x.begins_with("gave the Master")).size()
	check("13e %s: the log’s prices paid to the Master %d = the rules’ %d" % [label, tolls, r_tolls], tolls == r_tolls)
	var given: int = texts.filter(func(x): return x.begins_with("the Master has gifted")).size()
	check("13e %s: the log’s last-place dice %d = the rules’ %d" % [label, given, h.s.given], given == h.s.given and given > 0)
	var other: Array = texts.filter(func(x): return not (x.begins_with("the Master has gifted") or x.begins_with(MatchLog.ROLLED) or x.begins_with("bought a die") or x.begins_with("wins at the end") or x.begins_with("draw at the end") \
		or x.begins_with("Tribute:") or x.begins_with("DANSE MACABRE") or x.begins_with("the score to beat") or x.begins_with("Whisper of Desire refused") or x.begins_with("tried ") or x.begins_with("gave the Master")))
	check("13e %s: the log’s rolls %d = the rules’ turns %d; buys %d = %d; end lines %d" % [label, rolls, h.s.turn_count + 1, buys, r_buys, ends],
		rolls == h.s.turn_count + 1 and buys == r_buys and ends == 1)
	if other.size() != r_uses:
		print("cpu_match_test %s: ability lines %s; rules’ uses %s" % [label, str(other), str(moves.keys().filter(func(k): return not k.ends_with(":buy")))])
	check("13e %s: the log’s ability moves %d = the rules’ %d" % [label, other.size(), r_uses], other.size() == r_uses)
	var ats: Array = es.map(func(e): return float(e.get("at", -1.0)))
	var rising := true
	for i in range(1, ats.size()):
		if ats[i] < ats[i - 1]:
			rising = false
	check("13e %s: the log’s times never go back (%d entries, %.1f s to %.1f s)" % [label, ats.size(), ats[0] if not ats.is_empty() else -1.0, ats[-1] if not ats.is_empty() else -1.0],
		rising and not ats.is_empty() and ats[0] >= 0.0 and ats[-1] > ats[0])


## What the rules have done this turn, noted once each: the turn player's abilities (Grasp's copy is one move with Grasp),
## dice bought, and any Wrath's Spark of Rage out of turn (spark_used on a seat whose turn it is not).
func _sample() -> void:
	var s = h.s
	if s == null:
		return
	var p = s.seats[s.turn]
	var keys: Array = p.used.keys()
	for k in keys:
		if k == "spark":
			continue   # a Spark is counted once, from spark_used (below), wherever it was fired
		if k == "grasp" or not keys.has("grasp"):
			moves["%d:%d:%s" % [s.turn_count, s.turn, k]] = true
	if s.toll:
		moves["%d:%d:toll" % [s.turn_count, s.turn]] = true
	for b in p.bought:
		moves["%d:%d:%d:buy" % [s.turn_count, s.turn, b]] = true
	if s.turn_count != last_tc:
		last_tc = s.turn_count
		own[s.turn] = int(own.get(s.turn, 0)) + 1
	# spark_used stays on from the Spark until that seat's own next turn begins: one Spark for each of its own turns
	for i in s.seats.size():
		if s.seats[i].spark_used:
			moves["spark:%d:%d" % [i, int(own.get(i, 0))]] = true


var own := {}        # seat -> its turns seen so far (_sample)
var last_tc := -1


## Steps the game's clock until done() or for at most secs (-1: not done), noting what the rules did at every step.
func _until(done: Callable, secs: float, dt := 0.05) -> float:
	var t := 0.0
	while t < secs:
		_sample()
		if done.call():
			return t
		await _game_step(dt)
		t += dt
	_sample()
	return t if done.call() else -1.0


func _tap_or_stuck(key: String) -> void:
	if not can_tap(key):
		if stuck == "":
			stuck = "cannot tap %s: round %d, Player %d, view %s, act %s, awakening %s, cards up %s" % [key, h.s.round_number, h.s.turn + 1, h.view, str(h.act.get("key", "-")), h.awaken_state, str(h.cards_up())]
		return
	tap(key)


## Return to the main menu (the save), then Continue, stepping a frame between.
func _save_and_continue() -> Dictionary:
	h.return_to_main()
	var out := {"saved": MatchSave.exists(), "menu": h.main_menu.visible}
	await _until(func(): return false, 0.1)
	out["continued"] = h.continue_match()
	out["view"] = h.view
	out["kinds"] = h.s.seats.map(func(q): return q.cpu)
	return out


## A person's turn played by game/cpu.gd through the screen: the pass page (two people), Roll, Lust's swap or Settle, the
## ability, the buy, End turn. A move that does not come within STEP_LIMIT marks the match stuck.
func _person_turn() -> void:
	var s = h.s
	if h.view == "handover":
		_tap_or_stuck("ready")
		await _until(func(): return false, 0.1)
	if stuck != "" or s.phase == Rules.OVER:
		return
	# the awakening's card (round 2; motion off in the tests, so the card shows at once) is the person's to close
	if h._awaken_on():
		h._on_awaken_tap()
	var me: int = s.turn
	var tc: int = s.turn_count
	var pre: Array = h.cpu_play._plan(func(b): Cpu.before_roll(s, b))
	if not pre.is_empty():
		h._on_ability(pre[0], me)
	_tap_or_stuck("roll")
	if await _until(func(): return not h.moment_busy(), STEP_LIMIT) < 0.0:
		stuck = "the person’s roll never landed: round %d, Player %d" % [s.round_number, me + 1]
		return
	if s.phase == Rules.SWAP:
		var w: Array = h.cpu_play._plan(func(b): Cpu.whisper(s, b))
		if w.is_empty():
			_tap_or_stuck("settle")
		else:
			h._on_ability("whisper", me)
			h._on_target(int(w[1].target))
	await _until(func(): return not h.moment_busy() and h.act.is_empty(), STEP_LIMIT)
	if s.phase == Rules.OVER or s.turn_count != tc:
		return
	var g: Array = h.cpu_play._plan(func(b): Cpu.gambit(s, b))
	if not g.is_empty():
		h._on_ability(g[0], me)
		if g[0] == "grasp" and not h.act.get("args", {}).has("key"):
			h._on_grasp_key(str(g[1].key))
		if not h.act.is_empty():
			if g[1].has("target"):
				h._on_target(int(g[1].target))
			else:
				h._on_confirm()
		if await _until(func(): return not h.moment_busy(), STEP_LIMIT) < 0.0:
			stuck = "the person’s %s never ended: round %d, Player %d" % [g[0], s.round_number, me + 1]
			return
		# a Strike or Cut a Deal on the other person: that person answers on its choice card
		if h.person_choosing():
			var t: int = int(h.act.args.target)
			_tap_or_stuck("choose_points" if Cpu.choice(s, t, h.act.key, Cpu.bot()) == "points" else "choose_die")
			await _until(func(): return not h.moment_busy() and h.act.is_empty(), STEP_LIMIT)
		# #117: on a CPU: it answers on its own card
		elif h.cpu_choosing() and await _until(func(): return not h.moment_busy() and h.act.is_empty(), STEP_LIMIT) < 0.0:
			stuck = "the CPU never answered the person’s %s: round %d, Player %d" % [g[0], s.round_number, me + 1]
			return
	if Cpu.wants_buy(s, Cpu.bot()):
		h._on_buy()
	_sample()
	if Rules.owes(s):   # sent to Purgatory in Danse Macabre: the price first, as a computer player picks it
		_tap_or_stuck("toll_" + Cpu.toll(s))
		await _until(func(): return not h.moment_busy(), STEP_LIMIT)
	_tap_or_stuck("pass")
	await _until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER, STEP_LIMIT)

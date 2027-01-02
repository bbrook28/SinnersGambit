## Save and resume (Stage 10b part 2; Ben's card, 2026-12-08: "Save and resume (Rec.)"): the match under way on the
## table screen (ui/table_screen.gd), as one JSON file. The screen writes it after each turn and when the app goes to the
## background, and deletes it when the match ends or is left; continue_match() reads it back and opens the pass page of
## the turn it was saved on.
##
## What a file holds: SAVE_VERSION and the game's version (a file of another one is old and ignored), the match
## (State.to_plain: every field of State and Seat but cfg and rng), the match log, the screen's own match variables
## (SCREEN), and the dice's random state (in the game; a test's scripted dice have none).
## read() checks all of it before anything is used: a missing file is nothing to say; an old, broken or impossible one
## is ignored with push_error, never a crash.
##
## Seats played by a CPU (Stage 13d): each seat's kind is Seat.cpu, a field of the match, so it is saved with State and
## needs no line here; continue_match() rebuilds the screen's cpu_seats from it and lets ui/cpu_play.gd pick up a CPU's
## turn where its state stands (CpuPlay.resume).
##
## The screen variables are listed by hand (SCREEN): a new variable that the turn screen needs to draw a match must be
## added here, and SAVE_VERSION raised when the file's shape changes. The match's own fields are not listed: State and
## Seat save every field they have.
extends RefCounted

const State = preload("res://game/state.gd")
const Config = preload("res://game/config.gd")
const Rules = preload("res://game/rules.gd")
const MatchLog = preload("res://ui/match_log.gd")
const Version = preload("res://ui/version.gd")

const SAVE_VERSION := 7   # 7 since #158: the screen's danse_seen and room_seen (Danse Macabre's moments at 700); 6 since #148: State.danse, danse_turns and toll (Danse Macabre from 700); 5 since #122: State.given and given_to (the last-place die); 4 since Stage 13d: Seat.cpu and State.cpu_hits in every file, CPU matches saved; 3 since Stage 11d1: Seat.tier2 and Seat.tithed gone, State.gone added (2 since Stage 10b4: Seat.tithed)
static var path := "user://match_save.json"   # the tests point it elsewhere

## The table screen's variables that belong to the match, saved as they are (types checked against the screen's own).
const SCREEN := ["seats", "player_names", "picked", "fresh", "view", "note", "event", "last_r", "act", "shares",
	"roll_before", "roll_after", "roll_purg", "turn_steps", "swap_refused", "arrivals", "returned", "final_seen", "news",
	"flash", "flash_line", "danse_seen", "room_seen"]
const VIEWS := ["handover", "turn"]   # Stage 11d1: the ability and handback pages went with Entangling Allure
const PHASES := [Rules.FATE, Rules.SWAP, Rules.GAMBIT, Rules.END]   # not OVER: a finished match is never saved


## Writes the screen's match. A temporary file is renamed over the old one, so a kill while writing leaves the old file
## whole. Returns false (and logs why) if it could not be written.
static func write(t) -> bool:
	return write_at(path, to_dict(t))


## The screen's match as the file holds it (Stage 10e: the practice's save, ui/practice.gd, holds one of these too).
static func to_dict(t) -> Dictionary:
	var screen := {}
	for k in SCREEN:
		screen[k] = t.get(k)
	screen["flash"] = _str_keys(t.flash)
	var d := {"save_version": SAVE_VERSION, "game_version": Version.VERSION, "state": t.s.to_plain(),
		"log": t.log.to_plain(), "screen": screen, "rules": _own_rules(t.s.cfg)}
	if t.rng is RandomNumberGenerator:
		# as strings: a 64-bit state does not survive a JSON number
		d["rng"] = {"seed": str(t.rng.seed), "state": str(t.rng.state)}
	return d


## Writes d as JSON at at: a temporary file renamed over the old one.
static func write_at(at: String, d: Dictionary) -> bool:
	var tmp := at + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("match save: could not open %s (%d)" % [tmp, FileAccess.get_open_error()])
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	var err := DirAccess.rename_absolute(tmp, at)
	if err != OK:
		push_error("match save: could not rename %s to %s (%d)" % [tmp, at, err])
		return false
	return true


static func exists() -> bool:
	return FileAccess.file_exists(path)


static func clear() -> void:
	if FileAccess.file_exists(path):
		var err := DirAccess.remove_absolute(path)
		if err != OK:
			push_error("match save: could not delete %s (%d)" % [path, err])


## The saved match, checked: {"state": State (rng not set), "log": MatchLog, "screen": {...}, "rng": [seed, state] or
## []}. Empty if there is no file; empty and logged if the file is old, broken or describes a match that cannot be.
static func read(t) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_error("match save: %s is not a saved match (broken JSON); ignored" % path)
		return {}
	return from_dict(parsed, t, path)


## A match as to_dict made it, checked (read's checks): empty, and logged as from `where`, if it is old or broken.
static func from_dict(parsed: Dictionary, t, where: String) -> Dictionary:
	var d: Dictionary = _ints(parsed)
	if d.get("save_version") != SAVE_VERSION or d.get("game_version") != Version.VERSION:
		push_error("match save: %s is from save version %s, game %s (this is %d, %s); ignored" % [where,
			str(d.get("save_version")), str(d.get("game_version")), SAVE_VERSION, Version.VERSION])
		return {}
	var got = _check(d, t)
	if got is String:
		push_error("match save: %s is broken (%s); ignored" % [where, got])
		return {}
	return got


## The rule numbers this match plays with that a normal match does not: only these are in the file, so a normal match's
## file names none, and a number changed in game/config.gd needs nothing here.
static func _own_rules(cfg: Dictionary) -> Dictionary:
	var out := {}
	for k in cfg:
		if k != "seats" and cfg[k] != Config.DEFAULTS.get(k):
			out[k] = cfg[k]
	return out


## The checked pieces, or a String saying what is wrong.
static func _check(d: Dictionary, t):
	if not (d.get("state") is Dictionary and d.get("log") is Dictionary and d.get("screen") is Dictionary):
		return "no state, log, or screen"
	var sc: Dictionary = d.screen
	for k in SCREEN:
		if not sc.has(k):
			return "the screen has no %s" % k
		if typeof(sc[k]) != typeof(t.get(k)):
			return "screen.%s is %s, not %s" % [k, type_string(typeof(sc[k])), type_string(typeof(t.get(k)))]
	var n: int = sc.seats
	if n < 2 or n > 4:
		return "%d seats" % n
	var st := State.new()
	var why := st.from_plain(d.state)
	if why != "":
		return why
	var rules = d.get("rules", {})   # a file without them: a normal match
	if not rules is Dictionary:
		return "its rules are %s" % type_string(typeof(rules))
	for k in rules:
		if k == "seats" or not Config.DEFAULTS.has(k) or typeof(rules[k]) != typeof(Config.DEFAULTS[k]):
			return "the rule %s is %s" % [k, str(rules[k])]
	var own: Dictionary = rules.duplicate()
	own["seats"] = n
	st.cfg = Config.merged(own)
	why = _check_state(st, n)
	if why != "":
		return why
	var lg := MatchLog.new()
	why = lg.from_plain(d.log)
	if why != "":
		return why
	if not VIEWS.has(sc.view):
		return "view %s" % sc.view
	if sc.shares.size() != n or sc.news.size() != n:
		return "shares or news are not one a seat"
	if sc.room_seen.any(func(i): return not i is int or i < 0 or i >= n):
		return "the room died for seats %s" % str(sc.room_seen)
	var flash := {}
	for k in sc.flash:
		if not str(k).is_valid_int() or int(k) < 0 or int(k) >= n:
			return "flash seat %s" % str(k)
		flash[int(k)] = sc.flash[k]
	sc["flash"] = flash
	var act: Dictionary = sc.act
	if not act.is_empty():
		if not (Rules.NEEDS.has(act.get("key")) and act.get("by") is int and act.by >= 0 and act.by < n
				and act.get("args") is Dictionary):
			return "the ability under way is malformed: %s" % str(act)
	var rng := []
	if d.has("rng"):
		var r = d.rng
		if not (r is Dictionary and str(r.get("seed", "")).is_valid_int() and str(r.get("state", "")).is_valid_int()):
			return "the dice’s random state is malformed"
		rng = [str(r.seed).to_int(), str(r.state).to_int()]
	return {"state": st, "log": lg, "screen": sc, "rng": rng}


## A match that the rules could have reached: seats, Sins, dice faces, loans and the phase in range.
static func _check_state(st, n: int) -> String:
	if st.seats.size() != n:
		return "%d seats in the match, %d on the screen" % [st.seats.size(), n]
	if not PHASES.has(st.phase):
		return "phase %s" % st.phase
	if st.turn < 0 or st.turn >= n or st.round_number < 1 or st.supply < 0 or st.turn_count < 0 or st.gone < 0 or st.given < 0 or st.given_to < -1 or st.given_to >= n:
		return "turn %d, round %d, supply %d, gone %d, given %d (to %d)" % [st.turn, st.round_number, st.supply, st.gone, st.given, st.given_to]
	if st.danse_turns.size() != n or st.danse_turns.any(func(k): return not k is int or k < 0) or (st.toll and not (st.danse and st.phase == Rules.END and st.seats[st.turn].purgatory)):
		return "Danse Macabre %s, turns %s, a price owed %s in phase %s" % [st.danse, str(st.danse_turns), st.toll, st.phase]
	var sins := []
	for i in n:
		var p = st.seats[i]
		if p.sin != "" and (not Config.SINS.has(p.sin) or sins.has(p.sin)):
			return "seat %d’s Sin %s" % [i, p.sin]
		sins.append(p.sin)
		if p.points < 0 or p.dice < 0 or p.held < 0 or p.held > p.dice:
			return "seat %d: %d points, %d dice, %d held" % [i, p.points, p.dice, p.held]
		for f in p.last_roll:
			if not (f is int and f >= 1 and f <= 6):
				return "seat %d’s last roll %s" % [i, str(p.last_roll)]
	for l in st.loans:
		if not (l is Dictionary and l.get("owner") is int and l.get("taker") is int and l.get("left") is int
				and l.owner >= 0 and l.owner < n and l.taker >= 0 and l.taker < n):
			return "a loan %s" % str(l)
	for e in st.t1_log:
		if not (e is Dictionary and e.get("turn") is int and e.get("key") is String):
			return "a Tier 1 log entry %s" % str(e)
	if st.winner != -1 or not st.draw.is_empty():
		return "a finished match"
	return ""


## JSON's numbers are all floats: every whole one back to an int (the match holds no other numbers).
static func _ints(v):
	if v is float and is_finite(v) and v == floorf(v):
		return int(v)
	if v is Array:
		return v.map(func(x): return _ints(x))
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _ints(v[k])
		return out
	return v


static func _str_keys(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		out[str(k)] = d[k]
	return out

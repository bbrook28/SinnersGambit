## One match of the step 1 game. Plain data; game/rules.gd changes it.
extends RefCounted


class Seat:
	var sin := ""              # a name from Config.SINS ("" in tests: no abilities)
	var cpu := false           # a CPU plays this seat (game/cpu.gd; Stage 13b); else a person
	var points := 0            # never below 0
	var dice := 0              # dice this player rolls each turn: their own and any they hold from another player
	var held := 0              # of those, dice taken from another player for a time (Vengeful Strike, Cut a Deal, Charm)
	var bought := 0            # dice this player has bought this turn: at most cfg.buys_a_turn
	var purgatory := false
	var last_roll: Array = []  # the faces of the last roll; stays until this player rolls again
	var last_score := 0        # points that roll scored (0 in Purgatory)
	var last_mult := 1         # what each scoring die of that roll was worth: 0 (Purgatory, a failed Hubris) or 1 (2 if cfg.hubris_win_pct is 200)
	# abilities
	var used_t1 := false       # used a Tier 1 this turn
	var used_t2 := false       # used a Tier 2 this turn
	var used := {}             # the abilities used on this turn of theirs (key -> true): each at most once a turn
	var spark_used := false    # Wrath: Spark of Rage used since their last turn began (once a round)
	var hubris := false        # Pride: declared for the coming roll
	var glance := 0            # Envy: the copied face that stands in for one die, not rolled, in the coming roll (0: none)
	var armed := false         # Pride: Superiority is paid for, until it fires or their next turn
	var lethargic := false     # Lethargic Aura: on their next roll one die is rolled twice and the lower kept
	var slowed := false        # ... and it was, on the roll now on the table: kept until that roll is scored (Lust may swap, or the match be saved, in between)
	var last_target := {}      # ability key -> the seat it last hit ("not the same target twice running")
	var last_grasp := ""       # Envy: the ability Jealous Grasp copied last ("not the same one twice running")
	var last_used := {}        # ability key -> turn_count at its last use (strike, deal, bite, grasp: at a two-player table "twice running" is two of your turns running; feast: never on two turns running; glance too while cfg.glance_rest is on)


var cfg: Dictionary
var rng                    # anything with randi_range(a, b)
var seats: Array = []      # Seat, in turn order
var supply := 0            # dice no one holds
var gone := 0              # dice that left the game (Feast, since Stage 11d1)
var given := 0             # dice given to the player with the fewest points, from outside the pot (Rules.last_place_die)
var given_to := -1         # the seat that got one as this turn began, or -1
var turn := 0              # the seat whose turn it is
var round_number := 1      # goes up each time the turn comes back to seat 0
var turn_count := 0        # turns passed so far
var phase := "fate"        # a Rules phase: FATE, SWAP, GAMBIT, END or OVER
var winner := -1           # the winning seat, or -1 (also on a draw)
var draw: Array = []       # a drawn match: the seats tied on the highest score, in seat order (Stage 10b); else []
var loans: Array = []      # dice taken for a time: {owner, taker, left (the taker's turns still to end), fresh (taken this turn), rolled (in a roll the taker made; shown only)}
var t1_log: Array = []     # Tier 1 abilities used: {turn (turn_count then), key}; Jealous Grasp reads the last round of it
var danse := false         # Danse Macabre has started (Rules.danse_check); it never goes off
var danse_turns: Array = []   # turns each seat has had in it, by seat (counted at the roll)
var toll := false          # the turn player fell in it and has not paid yet (Rules.owes says whether they still can)
var cpu_hits: Array = []   # the seats a CPU's attack hit this round, once a hit (Rules._note_cpu_hit; emptied when the round turns): game/cpu.gd aims no attack at them (Stage 13b)


# ---- the match as plain data, for the save file (Stage 10b part 2; ui/match_save.gd writes and checks it)
# Every script variable of State and Seat is saved but cfg and rng (the save rebuilds them), so a field added to either
# class is saved with no change here. A file that lacks a field, or holds a value of another type than the field's, is
# refused by from_plain (the caller logs it and ignores the file).

const NOT_SAVED := ["cfg", "rng"]
## Fields added since the last save version without a new one: a file that lacks one keeps the field's default. Any other
## missing field is refused. slowed (#132): a file without it only leaves Lethargic Aura out of one line of the log.
const ADDED := ["slowed"]


## The names of an object's own script variables, in declaration order.
static func fields(o: Object) -> Array:
	var out := []
	for prop in o.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not NOT_SAVED.has(prop.name):
			out.append(prop.name)
	return out


func to_plain() -> Dictionary:
	var d := {}
	for k in fields(self):
		if k == "seats":
			d[k] = seats.map(func(p): return _plain_of(p))
		else:
			d[k] = _copy(get(k))
	return d


static func _plain_of(o: Object) -> Dictionary:
	var d := {}
	for k in fields(o):
		d[k] = _copy(o.get(k))
	return d


static func _copy(v):
	return v.duplicate(true) if v is Array or v is Dictionary else v


## Fills this (new) State from to_plain's data, numbers already ints. Returns "" or why the data is refused; on a
## refusal this State is left half filled and must be dropped.
func from_plain(d: Dictionary) -> String:
	var why := _fill(self, d, "match")
	if why != "":
		return why
	var list: Array = []
	for i in d.seats.size():
		var sd = d.seats[i]
		if not sd is Dictionary:
			return "seat %d is not a dictionary" % i
		var p := Seat.new()
		why = _fill(p, sd, "seat %d" % i)
		if why != "":
			return why
		list.append(p)
	seats = list
	return ""


static func _fill(o: Object, d: Dictionary, what: String) -> String:
	for k in fields(o):
		if not d.has(k):
			if ADDED.has(k):
				continue
			return "%s has no %s" % [what, k]
		var want: int = typeof(o.get(k))
		if typeof(d[k]) != want:
			return "%s.%s is %s, not %s" % [what, k, type_string(typeof(d[k])), type_string(want)]
		if k != "seats":
			o.set(k, _copy(d[k]))
	return ""

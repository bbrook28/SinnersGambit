## The match log of the step 1 table (ui/table_screen.gd): one entry a move, and each player's ability totals.
## Display only: it records what the rules did and never changes the match.
extends RefCounted

var header := ""          # the first line on screen and in the copy: version, players, how the Sins were given out
var entries: Array = []   # {round, who, text, delta, total, others}, oldest first
var tally := {}           # seat -> {ability name -> {uses, mine, others}}
## Stage 13e (Ben's card before 13a, "Add times to log (Rec.)"): seconds into the match, counted by the table screen
## while the match is under way and on screen (TableScreen._process: not on the main menu, not once it is over, not
## while the app is in the background, where iOS stops the frames). Each entry keeps the clock it was made at ("at"),
## so the playtest's Copy log gives each turn's length as the difference of two times. Time into the match, not into
## the turn: one number an entry measures every span (a turn, the CPUs' turns between two of the person's, the pass
## page) from the log alone, where time into the turn would lose the gaps between turns. Display only.
var clock := 0.0


## One move. who: "Player 1 (Wrath)". delta: what it did to that player's points; total: their points after it.
## others: [[name, delta, total, seat], ...] for each other player whose points the move changed (seat since #132: two
## players may have typed the same name).
func add(round_number: int, who: String, text: String, delta: int, total: int, others := []) -> void:
	entries.append({"round": round_number, "who": who, "text": text, "delta": delta, "total": total, "others": others, "at": snappedf(clock, 0.1)})


## One use of an ability by a seat: the points it gave the user, and what it did to the other players' points.
func count(seat: int, ability: String, mine: int, others := 0) -> void:
	if not tally.has(seat):
		tally[seat] = {}
	if not tally[seat].has(ability):
		tally[seat][ability] = {"uses": 0, "mine": 0, "others": 0}
	var t: Dictionary = tally[seat][ability]
	t.uses += 1
	t.mine += mine
	t.others += others


## Points an ability brought a seat after the use that was counted (a die taken by Charm, scored when it is rolled):
## added to its total, not to its uses.
func credit(seat: int, ability: String, mine: int) -> void:
	if not tally.has(seat):
		tally[seat] = {}
	if not tally[seat].has(ability):
		tally[seat][ability] = {"uses": 0, "mine": 0, "others": 0}
	tally[seat][ability].mine += mine


static func signed(n: int) -> String:
	return "+%d" % n if n >= 0 else "−%d" % -n   # the true minus sign (U+2212; Stage 11d2b, Ben's card "Minus sign (Rec.)")


## An entry as one line of plain text: the same words on screen and in the copy. Another player's change goes in the
## same bracket: "[+0, total 70; Player 2 -50, total 430]". timed (Stage 13e): its time into the match after the round,
## "R2 1:05 Player 1 (Wrath): ..." (the card and Copy log); an entry from a save made before the times has none.
static func line(e: Dictionary, timed := false) -> String:
	var parts := ["%s, total %d" % [signed(e.delta), e.total]]
	for o in e.get("others", []):
		parts.append("%s %s, total %d" % [o[0], signed(o[1]), o[2]])
	var at := (" " + clock_text(float(e.at))) if timed and e.has("at") else ""
	return "R%d%s %s: %s [%s]" % [e.round, at, e.who, e.text, "; ".join(parts)]


## Seconds into the match as minutes and whole seconds, "1:05" (an hour and more: "61:05").
static func clock_text(sec: float) -> String:
	var n: int = maxi(0, int(floor(sec)))
	return "%d:%02d" % [n / 60, n % 60]


## Every move, oldest first (timed: with its time, as the card and Copy log show it).
func lines(timed := false) -> Array:
	return entries.map(func(e): return line(e, timed))


## One line a player: their points, then uses and points for each ability they used.
func totals(names: Array, points: Array) -> Array:
	var out := []
	for i in names.size():
		var parts := []
		var mine: Dictionary = tally.get(i, {})
		var keys: Array = mine.keys()
		keys.sort()
		for k in keys:
			var t: Dictionary = mine[k]
			parts.append("%s x%d %s%s" % [k, t.uses, signed(t.mine), " (others %s)" % signed(t.others) if t.others != 0 else ""])
		out.append("%s, %d points: %s" % [names[i], points[i], "; ".join(parts) if not parts.is_empty() else "no abilities used"])
	return out


## The whole match as plain text: the header, one line a move, oldest first, then the totals.
func copy_text(names: Array, points: Array) -> String:
	return "\n".join(([header] if header != "" else []) + lines(true) + ["Totals"] + totals(names, points))


## The words of a roll's entry (TableScreen._log_roll) that stats reads: a roll's entry starts with ROLLED, and a fall,
## says FELL (Stage 11d1: "3 of 4 low, into Purgatory" when not every die is low). tests/table_stage9_11_test.gd (test_stage10d2_win) plays a match through to the
## win screen and fails if a change to those words stops the summary counting.
const ROLLED := "rolled "
const FELL := "into Purgatory"


## Each seat's summary for the win screen (Stage 10d2), read from the entries alone, so the save file needs no new field:
## best, the most one roll of theirs added to their points (the roll's entry: the roll and what changed it as it scored);
## took, the points other players lost to their moves (each other player's loss in the bracket of an entry of theirs:
## Strike, a paid Deal, Spark, Bite and the rest); lost, the points they lost to other players' moves (the same losses,
## counted on the loser); falls, their rolls that sent them into Purgatory. whos: who(i) for each
## seat, as the entries name the mover; plain: seat_name(i), as the bracket names the others: read only for an entry
## saved before the seat was kept with it.
func stats(whos: Array, plain: Array) -> Array:
	var out := []
	for i in whos.size():
		out.append({"best": 0, "took": 0, "lost": 0, "falls": 0})
	for e in entries:
		var by: int = whos.find(e.who)
		if by < 0:
			continue
		if str(e.text).begins_with(ROLLED):
			out[by].best = maxi(out[by].best, int(e.delta))
			if str(e.text).contains(FELL):
				out[by].falls += 1
		for o in e.get("others", []):
			var j: int = int(o[3]) if o.size() > 3 else plain.find(o[0])
			if j >= out.size():
				push_error("the match log: no seat %d at this table (%s)" % [j, str(o)])
				continue
			var d: int = int(o[1])
			if j >= 0 and j != by and d < 0:
				out[by].took -= d
				out[j].lost -= d
	return out


## The log as plain data for the save file (Stage 10b part 2). The tally's seat keys go as strings in JSON.
func to_plain() -> Dictionary:
	var t := {}
	for seat in tally:
		t[str(seat)] = tally[seat].duplicate(true)
	return {"header": header, "entries": entries.duplicate(true), "tally": t, "clock": snappedf(clock, 0.1)}


## Fills this (new) log from to_plain's data, numbers already ints. Returns "" or why the data is refused.
func from_plain(d: Dictionary) -> String:
	if not (d.get("header") is String and d.get("entries") is Array and d.get("tally") is Dictionary):
		return "the log has no header, entries, or tally"
	for e in d.entries:
		if not (e is Dictionary and e.get("round") is int and e.get("who") is String and e.get("text") is String
				and e.get("delta") is int and e.get("total") is int and e.get("others", []) is Array
				and (not e.has("at") or ((e.at is int or e.at is float) and float(e.at) >= 0.0))):
			return "a log entry is malformed: %s" % str(e)
	# Stage 13e: a save made before the times (save version 4 all the same) has no clock and no entry times: it loads,
	# its entries show no time, and the clock goes on from the last time saved (0 if none)
	var c = d.get("clock", 0.0)
	if not ((c is int or c is float) and float(c) >= 0.0):
		return "the log’s clock is malformed"
	var t := {}
	for k in d.tally:
		if not (str(k).is_valid_int() and d.tally[k] is Dictionary):
			return "the log’s tally is malformed"
		for ab in d.tally[k]:
			var u = d.tally[k][ab]
			if not (u is Dictionary and u.get("uses") is int and u.get("mine") is int and u.get("others") is int):
				return "the log’s tally is malformed"
		t[int(k)] = d.tally[k].duplicate(true)
	header = d.header
	entries = d.entries.duplicate(true)
	tally = t
	clock = float(c)
	for e in entries:
		if e.has("at"):
			e.at = float(e.at)   # the save's reader makes a whole number an int: back to the float add() stores
			clock = maxf(clock, e.at)
	return ""

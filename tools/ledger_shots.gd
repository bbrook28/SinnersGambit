## Stage 11e: the felt's ledger column is gone since 11d2; each state is shot twice, the board and then the ledger card
## (the pill's "830 >" opened: <name>_card), whose rows tools/audit_sums.py adds up (the state's ledger_words). Feast then
## a buy is now a buy then Bite (no buy on a Feast turn since 11d1c), in the worst case too.
## Stage 8g: the states the score ledger changed, at 2, 3 and 4 players on one device, each a picture and the audit's JSON
## (tools/audit_shots.gd: every visible control's rect, text, font and metas, and the match's numbers), for crops, the
## sums check (tools/audit_sums.py) and, with bright=1 contrast=1, the contrast measure (tools/audit_contrast.py).
## godot --path . --audio-driver Dummy --script res://tools/ledger_shots.gd -- device=iphone [bright=1] [contrast=1]
##   [out=main_screen/stage8g/after] [only=buy_bite,strike_card,worst]  -> build/<out>/<shots|bright>_<device>/
## The states (the stage's list): a plain roll, a buy, Feast then a buy, Bite, Slow Drip, a Hubris loss, Purgatory (no
## ledger, the sentence; Stage 8h deleted version A, the ledger), Strike's choice card up, and the worst case (the most
## changes in one turn: Slowed by Aura, Feast, a die bought, then Wrath's Spark on the roll; at 2 players, with no room
## for Sloth, without Slowed, and since Stage 11d1 without the Spark, which is only on Wrath's own turn there). only=: the states named (their flow names, without the player count), the rest skipped.
extends "res://tools/audit_shots.gd"


func _all() -> void:
	for n in [2, 3, 4]:
		await _states(n)


## The Sins for this table size: the ones a state needs first, then others to fill the seats.
func _sins(need: Array, n: int) -> Array:
	var out: Array = need.slice(0, n)
	for sn in ["lust", "pride", "envy", "greed", "sloth", "wrath", "gluttony"]:
		if out.size() >= n:
			break
		if not out.has(sn):
			out.append(sn)
	return out


## Whether this state is captured (only=, else every one).
func _want(state: String) -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			return state in a.substr(5).split(",")
	return true


func _states(n: int) -> void:
	var p := "p%d_" % n
	await _first(n, p)
	if _want("buy_bite"):
		flow = p + "buy_bite"
		await _mock(_sins(["gluttony", "wrath"], n), 0, [6, 5, 4, 2, 1])
		tap("ready")
		tap("roll")
		tap("buy")
		tap("bite")
		tap("target1")
		await _both(p + "03_buy_then_bite")
	await _middle(n, p)
	if _want("strike_card"):
		flow = p + "strike_card"
		await _mock(_sins(["wrath", "gluttony"], n), 0, [6, 6, 5], Callable(), [3, 3, 3, 3])
		tap("ready")
		tap("roll")
		tap("strike")
		tap("target1")
		await _both(p + "08_strike_choice")
	if _want("worst"):
		flow = p + "worst"
		var need := ["gluttony", "wrath", "sloth"] if n >= 3 else ["gluttony", "wrath"]
		await _mock(_sins(need, n), 0, [6, 5, 4, 2, 1, 3, 6], func():
			if n >= 3:
				h.s.seats[0].lethargic = true)
		tap("ready")
		tap("roll")
		tap("buy")
		tap("bite")
		tap("target1")
		if n >= 3:   # Stage 11d1: at 2 players Spark of Rage is only on Wrath's own turn
			tap("spark_out")
			tap("target0")
		await _both(p + "09_worst_case")


## The board, then the ledger card over it where the pill can be tapped (not in Purgatory, not under a choice card).
func _both(name: String) -> void:
	await _shot(name)
	if h.btn.has("ledger_open") and is_instance_valid(h.btn.ledger_open) and h.btn.ledger_open.is_visible_in_tree() and not h.btn.ledger_open.disabled:
		tap("ledger_open")
		await _shot(name + "_card")
		tap("ledger_close")


## A plain roll and a buy.
func _first(n: int, p: String) -> void:
	if not _want("roll"):
		return
	flow = p + "roll"
	await _mock(_sins(["gluttony", "wrath"], n), 0, [6, 5, 4], Callable(), [3, 3, 3, 3])
	tap("ready")
	tap("roll")
	await _both(p + "01_roll")
	tap("buy")
	await _both(p + "02_buy")


## Bite, Slow Drip, a Hubris loss and Purgatory.
func _middle(n: int, p: String) -> void:
	if _want("bite"):
		await _bite(n, p)
	if _want("drip"):
		await _drip(n, p)
	if _want("hubris_lost"):
		await _hubris(n, p)
	if _want("purgatory"):
		flow = p + "purgatory"
		await _mock(_sins(["gluttony", "wrath"], n), 0, [1, 2, 3], Callable(), [3, 3, 3, 3])
		tap("ready")
		tap("roll")
		await _both(p + "07_purgatory")


func _bite(n: int, p: String) -> void:
	flow = p + "bite"
	await _mock(_sins(["gluttony", "wrath"], n), 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("bite")
	tap("target1")
	await _both(p + "04_bite")


func _drip(n: int, p: String) -> void:
	flow = p + "drip"
	await _mock(_sins(["sloth", "wrath"], n), 0, [6, 4, 2], Callable(), [3, 3, 3, 3])
	tap("ready")
	tap("roll")
	await _both(p + "05_slow_drip")


func _hubris(n: int, p: String) -> void:
	flow = p + "hubris_lost"
	# Pride rolls 150 against the 170 on the table: Hubris lost
	await _mock(_sins(["pride", "wrath"], n), 0, [6, 5, 4, 2, 1], func():
		for k in range(1, n):
			h.s.seats[k].last_roll = [6, 6, 5]
			h.s.seats[k].last_score = 170
		h.s.seats[0].armed = true)
	tap("ready")
	tap("hubris")
	tap("roll")
	await _both(p + "06_hubris_lost")

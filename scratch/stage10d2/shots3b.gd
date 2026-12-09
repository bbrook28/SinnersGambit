## Stage 10d2 step 3b: the Draw screens, on one device, with audit_shots' pictures and JSON. The match log is
## filled with entries in the shapes the game writes (so the summary has numbers); the tests play the real moves.
## godot --path . --audio-driver Dummy --script res://scratch/stage10d2/shots3.gd -- device=iphone out=main_screen/stage10d2/after3
extends "res://tools/audit_shots.gd"


func _fill_log() -> void:
	if not h.log.has_method("stats"):
		return
	var L = h.log
	var n: int = h.s.seats.size()
	var pts := [0, 0, 0, 0]
	for r in 6:
		for i in n:
			var sc: int = [120, 90, 150, 60, 200, 80][(r + i) % 6]
			pts[i] += sc
			var fell: bool = (r == 2 and i == 1) or (r == 4 and i == n - 1)
			L.add(r + 1, h.who(i), "rolled 5, 5, 1, scored %d%s" % [sc, ", into Purgatory" if fell else ""], 0 if fell else sc, pts[i])
		L.add(r + 1, h.who(0), "used Vengeful Strike on %s" % h.seat_name(1), 0, pts[0], [[h.seat_name(1), -50, pts[1] - 50]])
		pts[1] -= 50
		if n > 2:
			L.add(r + 1, h.who(2), "used Spark of Rage on %s" % h.seat_name(0), 0, pts[2], [[h.seat_name(0), -40, pts[0] - 40]])
			pts[0] -= 40


func _all() -> void:
	for n in []:
		flow = "win%d" % n
		var faces := [6, 5, 4]
		for k in n - 1:
			faces.append_array([2, 2, 6])
		await _mock(GLW.slice(0, n), 0, faces, Callable(), [3, 3, 3, 3])
		_points(0, 960)
		_fill_log()
		h._refresh()
		for k in n:
			if k > 0:
				tap("pass")
			tap("ready")
			tap("roll")
			if h.btn.has("settle") and not h.btn.settle.disabled:
				tap("settle")
		tap("pass")
		await _shot("s2%d_win" % n)
	for tie in [2, 3, 4]:
		flow = "draw%d" % tie
		await _mock(GLW, 3, [1, 2, 4], Callable(), [3, 3, 3, 3])
		_points(0, 1040)
		_points(1, 1040 if tie >= 3 else 700)
		_points(3, 1000)
		if tie == 4:
			_points(2, 1040)
		_fill_log()
		h._refresh()
		tap("ready")
		tap("roll")
		tap("pass")
		await _shot("s3%d_draw" % tie)

## 0.38.0e (Ben's 16 cards from the 0.38.0d review, 2026-12-17, MAIN_SCREEN_STAGES.md "0.38.0d final reviewed and Ben's
## cards"; brief build/main_screen/brief_038e.md). Each on the four supported phones at the phone's own pixels (3 a point),
## as fix038d_test does.
## godot --headless --path . --script res://tests/fix038e_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]


func _initialize() -> void:
	await run("fix038e_test", [
		test_total_steps,
		test_reduce_light,
	])


## A screen at the phone's own pixels (setup, as screen(): no deal), as many seats as the Sins given.
func _at(dev: String, sins: Array) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	await screen(null, 1, true, sins, int(d.h * 3.0), int(d.w * 3.0))
	h.rng = Faces.new([])


## tools/audit_shots.gd's _mock: round 4, points and last rolls set, the seat to play, the dice scripted.
func _mock(seat: int, faces: Array, more := Callable(), dice := [5, 3, 3, 5]) -> void:
	tap("deal")
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i].slice(0, dice[i])
		h.s.seats[i].dice = dice[i]
		h.s.seats[i].last_score = Rules.score(h.s.cfg, rolls[i].slice(0, dice[i]))
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()
	await frames()


## Motion on, Ready and Roll, and the roll's reveal run to its end (the pops start from a page the roll has landed on).
func _rolled() -> void:
	h.animate = true
	tap("ready")
	tap("roll")
	await frames(1)
	h.skip_reveal()
	await _game_wait(1.0)
	await frames()


## A signed number as shown ("+90", "−50", "0") as an int.
func _num(t: String) -> int:
	return int(t.replace("−", "-").replace("+", ""))


## The pops' states (tools/pop_strips.gd): c36 Bite on an armed Pride (+20, then Superiority −20), c06 Feast (+70), b03
## Buy a die on Wrath's turn (−50). Each set up, rolled and tapped to its pops' first frame.
func _pops_state(dev: String, st: String, reduce: bool) -> void:
	match st:
		"c36":
			await _at(dev, ["gluttony", "lust", "wrath", "pride"])
			await _mock(0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
		"c06":
			await _at(dev, ["gluttony", "lust", "wrath", "pride"])
			await _mock(0, [6, 5, 4, 2, 1])
		"b03":
			await _at(dev, ["wrath", "lust", "gluttony", "pride"])
			await _mock(0, [4, 5, 1])
	await _rolled()
	h.reduce_motion = reduce
	match st:
		"c36":
			tap("bite")
			tap("target3")
		"c06":
			tap("feast")
			tap("confirm")
		"b03":
			tap("buy")
	await frames(1)


## Item 1 (Ben's card "Step as each pop lands (Recommended)"): while the pops play, TOTAL and the turn player's own plate
## change at the moment THIS TURN takes each amount, so TOTAL − THIS TURN is the banked score (the points before the roll)
## on every frame, and the plate shows TOTAL; Reduce Motion the same (each changes as THIS TURN takes the amount). b03,
## c36 and c06 on the four phones, every 1/60 s from the tap to the last landing.
func test_total_steps() -> void:
	for dev in PHONES:
		for st in ["b03", "c36", "c06"]:
			for reduce in [false, true]:
				await _pops_state(dev, st, reduce)
				var span: float = float(h.pop_run.get("span", 0.0))
				var base: int = h.roll_before
				var bad: Array = []
				var frames_n := 0
				var steps_seen := {}
				var t := 0.0
				while t < span + 0.1 and frames_n < 400:
					var this_turn: int = _num(h.score_label.text)
					var total: int = _num(h.text.text)
					var plate: int = _num(h.panels[h.s.turn].points.text)
					steps_seen[total] = true
					if total - this_turn != base or plate != total:
						bad.append("%.2f: THIS TURN %s TOTAL %s plate %s" % [t, h.score_label.text, h.text.text, h.panels[h.s.turn].points.text])
					await _game_step(1.0 / 60.0)
					t += 1.0 / 60.0
					frames_n += 1
				_game_release()
				var end_total: int = _num(h.text.text)
				check("total steps %s %s%s: %d frames, TOTAL − THIS TURN = %d and the plate = TOTAL on each (first misses %s); TOTAL went through %d values, ends %d (points %d)" % [dev, st, " reduce" if reduce else "", frames_n, base, str(bad.slice(0, 3)), steps_seen.size(), end_total, h.s.seats[h.s.turn].points],
					span > 0.0 and bad.is_empty() and steps_seen.size() > 1 and end_total == h.s.seats[h.s.turn].points)
				h.reduce_motion = false
	TableScreen.fake_device = ""


## Item 8 (Ben's card "A short light on THIS TURN (Recommended)"): under Reduce Motion, as THIS TURN takes each amount its
## number brightens briefly (its modulate only: no scale, no movement) and is back to plain before the next pop lands.
## c36 reduce on the four phones: the +20 lands at POP_HOLD_S, the −20 POP_HOLD_S after its own start.
func test_reduce_light() -> void:
	for dev in PHONES:
		await _pops_state(dev, "c36", true)
		var land: float = h.POP_HOLD_S
		var gap: float = float(h.pop_run.pops[1].at)   # the −20 waits for the seat's earlier pops (fix038d part 3)
		var samples := {}
		var t := 0.0
		for at in [land - 0.03, land + 0.05, land + h.REDUCE_LIGHT_S + 0.03, gap + land + 0.05]:
			await _game_step(at - t)
			t = at
			var m: Color = h.score_label.modulate
			samples[snappedf(at, 0.01)] = [snappedf(m.r, 0.01), snappedf(m.v, 0.01), h.score_label.scale]
		_game_release()
		var v: Array = samples.values()
		check("reduce light %s: THIS TURN's modulate before, just after the +20, after its light, just after the −20: %s" % [dev, str(samples)],
			v[0][0] <= 1.0 and v[1][1] > 1.1 and v[2][0] <= 1.0 and v[3][1] > 1.1 and v.all(func(x): return x[2] == Vector2.ONE))
		h.reduce_motion = false
	TableScreen.fake_device = ""


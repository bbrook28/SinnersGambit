## Stage 13d2: setup option A (Ben's card after 13d, "A: People 1-4 (Recommended)"): PEOPLE 1 to 4 on a 4-seat table,
## the people in the first seats, CPUs in the rest ("Player N · CPU" in the names list); Deal them out deals everyone,
## Pick Sins lets each person pick and deals the CPUs from the Sins left; no pass page with one person, the pass page
## only between two people; Restart keeps the people and the CPUs; setup opens at the game's default count (1).
## godot --headless --path . --script res://tests/setup_people_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("setup_people_test", [
		test_counts,
		test_pick_one,
		test_pick_two,
		test_two_people_pass,
		test_people_apart_pass,
		test_solo_restart,
		test_default_one,
		test_back_to_setup,
		test_practice_untouched,
	])


var views: Array = []   # every view seen while stepping


func _until(done: Callable, secs: float, dt := 0.05) -> float:
	var t := 0.0
	while t < secs:
		if done.call():
			return t
		await _game_step(dt)
		t += dt
		if not views.has(h.view):
			views.append(h.view)
	return t if done.call() else -1.0


func _kinds() -> Array:
	return h.s.seats.map(func(q): return q.cpu)


func _cpu_rows() -> Array:
	var ls: Array = h.howto.find_children("*", "Button", true, false).filter(func(l): return l.has_meta("cpu_row") and l.is_visible_in_tree())
	ls.sort_custom(func(a, b): return int(a.get_meta("cpu_row")) < int(b.get_meta("cpu_row")))
	return ls.map(func(l): return l.text)


## Each count, 1 to 4: setup shows that many name fields, then the CPUs' rows; Deal them out gives a 4-seat match with
## the people in the first seats and CPUs after; one person goes straight to the first turn, two or more to Player 1's
## pass page; 4 people is the pass-and-play match with no CPUs. The match is dealt (it saves: match_under_way).
func test_counts() -> void:
	for n in [1, 2, 3, 4]:
		await screen([4, 4, 1], 1, true)
		tap("people%d" % n)
		var want_rows: Array = range(n, 4).map(func(i): return "Player %d · CPU" % (i + 1))
		var lit: Array = [1, 2, 3, 4].filter(func(k): return h.btn["people%d" % k].has_meta("lit"))
		check("13d2 setup at %d: %d name fields, CPU rows %s, count lit %s" % [n, h.name_fields.size(), _cpu_rows(), lit],
			h.name_fields.size() == n and _cpu_rows() == want_rows and lit == [n] and h.seats == 4)
		# Stage 13e: the chosen count alone has the glow, drawn behind it, wholly inside the gap to the next count
		var glows: Array = [1, 2, 3, 4].filter(func(k): return h.btn["people%d" % k].get_children().any(func(c): return c.has_meta("chosen_glow")))
		var g: Control = null
		for c in h.btn["people%d" % n].get_children():
			if c.has_meta("chosen_glow"):
				g = c
		var ok_g: bool = g != null and g.show_behind_parent and g.mouse_filter == Control.MOUSE_FILTER_IGNORE and g.size.is_equal_approx(h.btn["people%d" % n].size) \
			and g.reach * 2.0 < h.SETUP_COUNT_GAP
		check("13e setup at %d: the glow on count %s only, behind it, under half the gap" % [n, glows], glows == [n] and ok_g)
		tap("deal")
		var want: Array = range(4).map(func(i): return i >= n)
		var opened: bool = (h.view == "turn" and can_tap("roll")) if n == 1 else pass_to(1)
		check("13d2 Deal at %d: seats %s (people first, CPUs after), cpu_seats %s, %s, under way %s" % [n, _kinds(), h.cpu_seats, "no pass page" if n == 1 else "Player 1’s pass page", h.match_under_way()],
			_kinds() == want and h.cpu_seats == range(n, 4) and opened and h.match_under_way() and (n < 4 or h.cpu_play == null))


## One person picks one Sin; the three CPUs are dealt three others, all different; the turn opens at once.
func test_pick_one() -> void:
	await screen([4, 4, 1], 1, true, [])
	tap("people1")
	tap("pick")
	var title: String = h.pick_title.text if h.pick_title != null else ""
	check("13d2 Pick with 1 person: the Sin pick’s title says YOU (%s)" % title, h.picking and title == "YOU")
	pick("pride")
	var sins: Array = h.s.seats.map(func(q): return q.sin)
	var distinct := {}
	for x in sins:
		distinct[x] = true
	check("13d2 Pick with 1 person: Pride for Player 1, the CPUs dealt from the rest (%s), no pass page" % ", ".join(sins),
		not h.pick_card.visible and sins[0] == "pride" and distinct.size() == 4 and _kinds() == [false, true, true, true] and h.view == "turn" and can_tap("roll") and h.picked)


## Two people pick in seat order; the two CPUs are dealt from the five left; Player 1's pass page opens the match.
func test_pick_two() -> void:
	await screen([4, 4, 1], 1, true, [])
	tap("people2")
	tap("pick")
	pick("pride")
	var second: String = h.pick_title.text if h.pick_title != null else ""
	check("13d2 Pick with 2 people: the second pick is Player 2’s (%s)" % second, h.picking and second == "PLAYER 2")
	pick("lust")
	var sins: Array = h.s.seats.map(func(q): return q.sin)
	var distinct := {}
	for x in sins:
		distinct[x] = true
	check("13d2 Pick with 2 people: Pride and Lust, the CPUs dealt from the rest (%s), Player 1’s pass page" % ", ".join(sins),
		sins[0] == "pride" and sins[1] == "lust" and distinct.size() == 4 and _kinds() == [false, false, true, true] and pass_to(1))


## Two people and two CPUs: Player 1's turn ends on Player 2's pass page (between two people); Player 2's turn goes to
## the CPUs with no pass page, and their turns end on Player 1's: Player 2 held the phone last (#98, Ben: "I also noticed
## a bug where the pass to player screen stops showing when it goes from the last player in the rotation to the first").
func test_two_people_pass() -> void:
	await screen([4, 4, 1], 1, true)
	tap("people2")
	tap("deal")
	tap("ready")
	tap("roll")
	tap("pass")
	check("13d2 two people: Player 1’s turn ends on Player 2’s pass page", pass_to(2))
	tap("ready")
	tap("roll")
	tap("pass")
	views = []
	var took: float = await _until(func(): return h.s.turn == 3, 40.0)
	check("13d2 two people: no pass page into the CPUs’ turns or between them (%.1f s, views %s)" % [took, views],
		took >= 0.0 and not views.has("handover"))
	took = await _until(func(): return h.s.turn == 0, 40.0)
	check("#98 two people: the last CPU’s turn ends on Player 1’s pass page (%.1f s, view %s)" % [took, h.view], took >= 0.0 and pass_to(1))
	tap("ready")
	check("#98 two people: Player 1’s turn opens from it", h.s.turn == 0 and h.view == "turn" and can_tap("roll"))


## #98: the page is for the person before in the turn order, whoever sits between: people in seats 1 and 3.
func test_people_apart_pass() -> void:
	await screen([4, 4, 1], 1, true)
	h.start_cpu_match([0, 2])
	if h.view == "handover":
		tap("ready")
	for who in [2, 0]:
		tap("roll")
		tap("pass")
		check("#98 people in seats 1 and 3: the CPU after a person’s turn opens with no pass page (view %s)" % h.view, h.cpu_turn() and h.view == "turn")
		var took: float = await _until(func(): return h.s.turn == who, 40.0)
		check("#98 people in seats 1 and 3: then Player %d’s pass page (%.1f s, view %s)" % [who + 1, took, h.view], took >= 0.0 and pass_to(who + 1))
		tap("ready")
		if h._awaken_on():
			h._on_awaken_tap()


## Solo: Restart keeps the person and the three CPUs and their Sins, and opens on the turn (no pass page).
func test_solo_restart() -> void:
	await screen([4, 4, 1], 1, true)
	tap("people1")
	tap("deal")
	var sins: Array = h.s.seats.map(func(q): return q.sin)
	tap("roll")
	tap("menu")
	tap("menu_restart")
	tap("confirm_yes")
	check("13d2 solo Restart: same seats %s and Sins, on the turn with no pass page (view %s)" % [_kinds(), h.view],
		_kinds() == [false, true, true, true] and h.s.seats.map(func(q): return q.sin) == sins and h.view == "turn" and can_tap("roll") and h.s.seats[0].last_roll.is_empty())


## The game's screen (ui/main.gd: people and people_default 1): Play opens setup at 1 person, and after the main menu
## it opens at 1 again whatever count was chosen before.
func test_default_one() -> void:
	await screen([4, 4, 1], 1, true)
	h.people = 1
	h.people_default = 1
	tap("sins_menu")
	tap("play")
	check("13d2 the game’s setup opens at 1 person (rows %s)" % [_cpu_rows()], h.howto.is_visible_in_tree() and h.btn.people1.has_meta("lit") and h.name_fields.size() == 1 and _cpu_rows().size() == 3)
	tap("people3")
	tap("sins_menu")
	tap("play")
	check("13d2 after Main menu, Play opens setup at 1 person again", h.btn.people1.has_meta("lit") and h.name_fields.size() == 1)
	tap("deal")
	tap("menu")
	tap("menu_main")
	tap("play")
	check("13d2 a solo match left for the main menu: Play opens setup at 1 person, no CPU on the table under it (%s)" % [_kinds()],
		h.howto.is_visible_in_tree() and h.btn.people1.has_meta("lit") and h.cpu_seats.is_empty() and not _kinds().has(true))


## Back to Sin selection (the winner screen's Sins) shows the match's count of people again, and its CPUs go until the
## next start.
func test_back_to_setup() -> void:
	await screen([4, 4, 1], 1, true)
	tap("people2")
	tap("deal")
	h.to_sin_selection()
	check("13d2 back to setup after a 2-person match: 2 lit, CPUs’ rows, no CPU on the setup table", h.btn.people2.has_meta("lit") and _cpu_rows() == ["Player 3 · CPU", "Player 4 · CPU"] and h.cpu_seats.is_empty() and not _kinds().has(true))
	tap("deal")
	check("13d2 and Deal starts it again with the same seats", _kinds() == [false, false, true, true] and pass_to(1))


## The practice from setup (How to play's Practice match) at 1 person: no CPU seat in it, the CPU player idle.
func test_practice_untouched() -> void:
	await screen([4, 4, 1], 1, true)
	h.people = 1
	h.people_default = 1
	tap("people1")
	tap("setup_rules")
	tap("rules_practice")
	await _game_step(0.5)
	check("13d2 the practice from setup at 1 person: %d seats, none a CPU, no CPU player (%s)" % [h.s.seats.size(), _kinds()],
		h.practice != null and h.s.seats.size() == 4 and not _kinds().has(true) and h.cpu_seats.is_empty() and h.cpu_play == null)
	h.practice.queue_free()

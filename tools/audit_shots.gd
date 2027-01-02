## Stage 7d audit (in tools/ since Stage 7e; never shipped): every screen and state the game can show, on one device at its own pixels
## (3 a point, its safe area kept clear), each with: the picture, a JSON of every visible control (rect, text, font,
## size, ink, piece, button or not, clipping numbers) and the match's own numbers (dice, points, pot, phase), and with
## contrast=1 a second picture with every text cleared by color (Stage 7's method) for the contrast measure.
## Nothing is set by hand after a roll (tools/table_shots.gd's _points guard); other fields are set before "I'm Player n".
## godot --path . --audio-driver Dummy --script res://tools/audit_shots.gd -- device=iphone [bright=1] [contrast=1] [awaken=1]
##   [out=main_screen/stage7e]  -> build/<out>/<shots|bright>_<device>/ (out default main_screen/stage7d)
## All four sizes: bash tools/audit_all.sh; then python tools/audit_sums.py build/<out> and tools/audit_contrast.py.
extends "res://tools/table_shots.gd"

const SinLive = preload("res://ui/sin_live.gd")

var dev := "iphone"
var bright := false
var contrast := false
var missing: Array = []    # buttons a flow wanted and did not find: [state flow, key]
var flow := ""
var index: Array = []
var out := "main_screen/stage7d"   # -- out=PATH under build/ (Stage 7e: main_screen/stage7e)


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.real_art = true
	TableScreen.rules_over = {}   # the rules as built (Stage 11d1: the tithe that was turned off here is gone); every state that uses an ability is on a round-4 or later table (_mock, _table)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			dev = a.substr(7)
		if a == "bright=1":
			bright = true
		if a == "contrast=1":
			contrast = true
		if a == "awaken=1":
			keep_awaken = true
		if a.begins_with("out="):
			out = a.substr(4)
	if bright:
		screen_script = load("res://tools/bright.gd")
	dir = "%s/%s_%s" % [out, "bright" if bright else "shots", dev]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/" + dir))
	for f in DirAccess.get_files_at("res://build/" + dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("res://build/%s/%s" % [dir, f]))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	await _all()
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/%s/_index.json" % dir), FileAccess.WRITE)
	f.store_string(JSON.stringify({"device": dev, "bright": bright, "shots": index, "missing": missing}, " "))
	f.close()
	print("done: ", index.size(), " shots, ", missing.size(), " missing buttons")
	for m in missing:
		print("MISSING ", m)
	quit(0)


func tap(key: String, _keep := false) -> void:
	if not h.btn.has(key) or h.btn[key].disabled:
		missing.append([flow, key, str(h.btn.keys())])
		return
	h.btn[key].pressed.emit()


## The mock's table at 4 (or fewer) players: round 4, points and last rolls set before the turn; seat to play.
func _mock(sins: Array, seat: int, faces: Array, more := Callable(), dice := [5, 3, 3, 5]) -> void:
	await _screen(sins, dev)
	tap("deal")
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in h.s.seats.size():
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i].slice(0, dice[i])
		h.s.seats[i].dice = dice[i]
		h.s.seats[i].last_score = Rules.score(h.s.cfg, rolls[i].slice(0, dice[i]))
	# the supply holds what is left of 18 dice at 4 players (never under 0): a real count, not the start's 6
	var held := 0
	for st in h.s.seats:
		held += st.dice
	h.s.supply = maxi(0, h.s.seats.size() * 3 + 6 - held)
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()


const GLW := ["gluttony", "lust", "wrath", "pride"]


func _all() -> void:
	# --- the pages before a match
	flow = "main"
	await _screen([], dev, true)
	await _shot("a01_main_menu")
	# Stage 12i: SETTINGS opens the Settings sheet; Test notes is its row in a test build (Close comes back to the sheet)
	tap("settings")
	await _shot("a01s_settings")
	tap("set_motion")
	await _shot("a01t_settings_reduce_on")
	tap("set_motion")
	tap("set_notes")
	await _shot("a02_test_notes_top")
	# 0.38.0c sweep (checklist section 6, "Test notes, every section top to bottom"): each page between the top and the
	# end, scrolled by the list's own height less a quarter, so every line is whole in at least one shot
	if h.notes_scroll != null:
		var page: int = int(h.notes_scroll.size.y * 0.75)
		var bar: VScrollBar = h.notes_scroll.get_v_scroll_bar()
		var n := 1
		# 0.38.0d part 8: a page is shot only while the next scroll stops short of the end (the end is a03's): the old
		# test (scroll + height < max_value) never failed on the iPhone Max and 17 once the list was at its end, and wrote
		# page02 to page29 and a03 as 29 byte-identical shots there, and page02 as a03's twin on the other two phones
		var last: int = int(bar.max_value - bar.page)
		while page > 0 and h.notes_scroll.scroll_vertical + page < last and n < 30:
			h.notes_scroll.scroll_vertical += page
			await _shot("a02_test_notes_page%02d" % n)
			n += 1
		h.notes_scroll.scroll_vertical = 100000
	await _shot("a03_test_notes_end")
	tap("notes_close")
	tap("settings_done")
	# the release build: the same three links on the main menu, and Settings without the Test notes row
	TableScreen.test_notes = false
	h._refresh()
	await _shot("a01r_main_menu_release")
	tap("settings")
	await _shot("a01u_settings_release")
	tap("set_motion")
	await _shot("a01v_settings_release_reduce_on")
	tap("set_motion")
	tap("settings_done")
	TableScreen.test_notes = true
	h._refresh()
	tap("main_rules")
	await _shot("a04_how_to_play_1")
	for i in 12:
		if not h.btn.has("rules_next") or h.btn.rules_next.disabled:
			break
		h.btn.rules_next.pressed.emit()
		await _shot("a04_how_to_play_%d" % (i + 2))
	flow = "setup"
	await _screen([], dev)
	await _shot("a10_setup_4")   # Stage 13d2: setup's counts are of people (a tool's screen opens at 4, every seat a person)
	tap("people2")
	await _shot("a11_setup_2")   # 2 people, CPUs in seats 3 and 4
	tap("people3")
	await _shot("a12_setup_3")
	tap("people1")
	await _shot("a13_setup_1")   # Stage 13d2: one person, the game's default
	tap("people4")
	flow = "pick"
	tap("pick")
	for sn in ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]:
		h._on_pick(sn)
		await _shot("a20_pick_%s" % sn)
	h._on_pick("wrath")
	h._on_pick_rules()
	await _shot("a21_pick_rules_sheet")
	h._on_pick_rules_close()
	# 0.38.0c sweep (checklist section 6, "every Sin's rules sheet"): the other six
	for sn in ["greed", "lust", "envy", "pride", "gluttony", "sloth"]:
		h._on_pick(sn)
		h._on_pick_rules()
		await _shot("a21_pick_rules_%s" % sn)
		h._on_pick_rules_close()
	h._on_pick("greed")
	tap("take")
	h._on_pick("greed")
	await _shot("a22_pick_taken_by_p1")
	h._on_pick("lust")
	await _shot("a23_pick_player2")

	# --- the turn screen, 4 players
	flow = "turn_wrath"
	await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"], dev)
	_points(0, 740)
	h._refresh()   # the pass page drawn again with 740 (Stage 7e, audit 2.7: it showed the 780 the table had set)
	await _shot("b00_pass_first")
	tap("ready")
	await _shot("b01_before_roll")
	tap("roll")
	await _shot("b02_after_roll")
	tap("buy")
	await _shot("b03_after_buy")
	tap("ledger_open")   # Stage 10d: TOTAL opens the turn explained
	await _shot("b03b_ledger_card")
	tap("ledger_close")
	tap("sin1")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	await _shot("b04a_seat_card")
	tap("seat_sin")
	await _shot("b04_sin_card")
	tap("close")
	tap("menu")
	await _shot("b05_menu")
	# Stage 12i: Return to main menu has no confirm (it saves the match), so there is no b06
	tap("menu_rules")
	await _shot("b07_how_to_play_in_match")
	tap("rules_done")
	tap("menu_restart")
	await _shot("b08_confirm_restart")
	tap("confirm_no")
	tap("menu_close")
	tap("pass")
	await _shot("b09_pass_next")

	flow = "final_round"
	await _table([4, 5, 1], ["wrath", "lust", "gluttony", "pride"], dev)
	_points(0, 690)
	_points(1, 1040)
	h.s.seats[1].last_roll = [5, 6, 6]
	_points(2, 905)
	_points(3, 870)
	h.s.round_number = 9
	h._refresh()
	tap("ready")
	await _shot("b10_final_before_roll")
	tap("roll")
	await _shot("b11_final_after_roll")
	tap("strike")
	await _shot("b12_final_strike_armed_free")

	flow = "purgatory"
	await _table([1, 2, 3], ["wrath", "lust", "gluttony", "pride"], dev)
	_points(0, 640)   # everyone under 700: no price of Danse Macabre
	_points(1, 640)
	h._refresh()
	tap("ready")
	tap("roll")
	await _shot("b20_fall_into_purgatory")
	# 0.38.0d part 8: b21 is the fallen player's own pass page (Player 1, after the other three turns), which says they
	# are in Purgatory; the pass to Player 2 right after the fall was the same page as b09 on every phone (no fall in it)
	# session 10: each turn is driven by the step that waits (Lust's roll stops in the swap step, "Score the roll"; the
	# old loop tapped pass, ready, roll three times and stalled there), until Player 1's pass page is up
	h.s.rng = Faces.new([4, 5, 6])
	var steps := 0
	while not (h.view == "handover" and h.s.turn == 0) and steps < 40:
		steps += 1
		var did := false
		for k in ["settle", "pass", "ready", "roll"]:
			if h.btn.has(k) and is_instance_valid(h.btn[k]) and not h.btn[k].disabled and h.btn[k].is_visible_in_tree():
				h.btn[k].pressed.emit()
				did = true
				break
		if not did:
			break
		await process_frame
	if not (h.view == "handover" and h.s.turn == 0):
		missing.append([flow, "b21: Player 1's pass page", "view %s, turn %d, buttons %s" % [h.view, h.s.turn, str(h.btn.keys())]])
	await _shot("b21_pass_after_fall")
	await _table([5, 6, 4], ["wrath", "lust", "gluttony", "pride"], dev)
	_points(0, 470)
	h.s.seats[0].purgatory = true
	h.s.seats[2].purgatory = true
	h.s.seats[2].last_roll = [1, 3, 2]   # a roll that scores nothing, as a fall into Purgatory is (audit 2.7: it kept a 5)
	h.s.seats[2].last_score = 0
	h._refresh()
	tap("ready")
	await _shot("b22_in_purgatory_before_roll")
	tap("roll")
	await _shot("b23_escape_failed")
	await _table([5, 2, 4], ["wrath", "lust", "gluttony", "pride"], dev)
	_points(0, 470)
	h.s.seats[0].purgatory = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _shot("b24_escaped")

	flow = "nine_dice"
	await _mock(["wrath", "lust", "gluttony", "pride"], 0, [4, 5, 6, 6, 2, 1, 3, 5, 4], Callable(), [9, 3, 3, 3])
	tap("ready")
	tap("roll")
	await _shot("b30_nine_dice")

	# --- abilities
	flow = "bite"
	await _mock(GLW, 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("c01_gluttony_turn")
	tap("bite")
	await _shot("c02_bite_armed")
	tap("target1")
	await _shot("c03_bite_result")
	flow = "bite_twice"
	await _mock(GLW, 0, [6, 5, 4, 2, 1], func(): h.s.seats[0].last_target["bite"] = 2)
	tap("ready")
	tap("roll")
	tap("bite")
	await _shot("c04_bite_armed_p3_refused")
	flow = "feast"
	await _mock(GLW, 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("feast")
	await _shot("c05_feast_confirm")
	tap("confirm")
	await _shot("c06_feast_result")
	# Stage 11e: no die is bought on a Feast turn (11d1c), so c07 is a buy then Bite (it was Feast then a buy)
	flow = "buy_bite"
	await _mock(GLW, 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	tap("buy")
	tap("bite")
	tap("target1")
	await _shot("c07_buy_then_bite")
	flow = "strike"
	await _mock(GLW, 2, [6, 6, 5])
	tap("ready")
	tap("roll")
	await _shot("c10_wrath_turn")
	tap("strike")
	await _shot("c11_strike_armed")
	# Stage 10d2: the target card at 2 and 3 players too (the slim edge where the heavy frame does not fit), then back
	for n in [2, 3]:
		await _mock(GLW.slice(0, n) if n == 3 else ["gluttony", "wrath"], 1 if n == 2 else 2, [6, 6, 5], Callable(), [5, 3, 3, 5].slice(0, n))
		tap("ready")
		tap("roll")
		tap("strike")
		await _shot("c11%s_strike_armed_%dp" % ["a" if n == 2 else "b", n])
	await _mock(GLW, 2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	await _shot("c12_strike_choice")
	tap("choose_points")
	await _shot("c13_strike_result_points")
	flow = "strike_die"
	await _mock(GLW, 2, [6, 6, 5])
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_die")
	await _shot("c14_strike_result_die")
	tap("pass")
	tap("ready")
	await _shot("c15_lender_next_turn")
	flow = "loan"
	await _mock(GLW, 2, [6, 4, 2, 5], func():
		h.s.round_number = 5
		h.s.seats[1].dice = 2
		h.s.seats[1].last_roll = [4, 1]
		h.s.seats[2].dice = 4
		h.s.seats[2].held = 1
		h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false}))
	tap("ready")
	tap("roll")
	await _shot("c16_loan_tag")
	flow = "deal"
	await _mock(["greed", "lust", "wrath", "pride"], 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("roll")
	await _shot("c20_greed_turn")
	tap("deal")
	await _shot("c21_deal_armed")
	tap("target2")
	await _shot("c22_deal_choice")
	tap("choose_points")
	await _shot("c23_deal_result_points")
	flow = "tribute"
	await _mock(["gluttony", "greed", "wrath", "pride"], 0, [6, 4, 2])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("confirm")
	await _shot("c24_feast_with_greed_at_table_tribute")
	flow = "hubris"
	await _mock(GLW, 3, [6, 6, 5, 2, 1], func():
		h.s.seats[2].last_roll = [6, 6, 5]
		h.s.seats[2].last_score = 170)   # Pride not armed: her Superiority ends when her turn starts (Rules.pass_turn)
	tap("ready")
	await _shot("c30_pride_before_roll")
	tap("hubris")
	await _shot("c31_hubris_armed")
	tap("roll")
	await _shot("c32_hubris_failed_or_won")
	flow = "hubris_win"
	await _mock(GLW, 3, [6, 6, 5, 2, 1], func():
		h.s.seats[2].last_roll = [4, 1, 1]
		h.s.seats[2].last_score = 40)
	tap("ready")
	tap("hubris")
	tap("roll")
	await _shot("c33_hubris_won")
	flow = "superiority"
	await _mock(GLW, 3, [6, 6, 5, 2, 1])
	tap("ready")
	tap("roll")
	tap("superiority")
	await _shot("c34_superiority_confirm")
	tap("confirm")
	await _shot("c35_superiority_armed")
	flow = "superiority_fires"
	await _mock(GLW, 0, [6, 5, 4, 2, 1], func(): h.s.seats[3].armed = true)
	tap("ready")
	tap("roll")
	tap("bite")
	tap("target3")
	await _shot("c36_bite_on_armed_pride")
	flow = "spark"
	await _mock(GLW, 1, [6, 4, 2])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	await _shot("c40_lust_turn_spark_idle")
	tap("spark_out")
	await _shot("c41_spark_out_of_turn_armed")   # named result until Stage 7e (audit 2.7): it is the armed state
	tap("target1")
	await _shot("c42_spark_out_of_turn_result")
	# Stage 10d: the turn player is Wrath's one target (no other 5 or 6 shown): the button names the die and Sparks it
	flow = "spark_named"
	await _mock(GLW, 1, [6, 4, 2], func():
		h.s.seats[0].last_roll = [4, 3, 2, 2, 1]
		h.s.seats[3].last_roll = [4, 4, 3])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	await _shot("c43_spark_named")
	tap("spark_out")
	await _shot("c44_spark_named_result")
	flow = "spark_own"
	await _mock(["wrath", "lust", "gluttony", "pride"], 0, [4, 5, 1], func(): h.s.seats[1].last_roll = [2, 2, 6])
	tap("ready")
	tap("roll")
	tap("spark")
	await _shot("c42_spark_armed_own_turn")
	tap("target1")
	await _shot("c43_spark_result_own_turn")
	flow = "whisper"
	await _mock(GLW, 1, [1, 4, 2])
	tap("ready")
	tap("roll")
	await _shot("c50_lust_swap_phase")
	tap("whisper")
	await _shot("c51_whisper_armed")
	tap("target3")
	await _shot("c52_whisper_result")
	flow = "charm"
	await _mock(["lust", "pride", "gluttony", "envy"], 0, [4, 4, 4], func():
		h.s.seats[1].last_roll = [6, 4, 2]
		h.s.seats[2].last_roll = [4, 3, 1])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("charm")
	await _shot("c60_charm_armed")
	tap("target1")
	await _shot("c61_charm_result")
	flow = "glance"
	await _mock(["envy", "lust", "wrath", "pride"], 0, [6, 5, 4, 2, 1])
	tap("ready")
	tap("glance")
	await _shot("c70_glance_armed")
	tap("roll")
	await _shot("c71_glance_rolled")
	flow = "grasp"
	await _mock(["envy", "gluttony", "wrath", "pride"], 0, [6, 5, 4, 2, 1], func():
		h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
		h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
	tap("ready")
	tap("roll")
	tap("grasp")
	await _shot("c72_grasp_two_to_copy")
	tap("copy_feast")
	await _shot("c73_grasp_feast_confirm_or_result")
	if h.btn.has("confirm") and not h.btn.confirm.disabled:
		tap("confirm")
		await _shot("c74_grasp_feast_result")
	flow = "sloth"
	await _mock(["gluttony", "lust", "sloth", "pride"], 2, [6, 4, 2])
	tap("ready")
	tap("roll")
	await _shot("c80_sloth_turn_drip")
	tap("aura")
	await _shot("c81_aura_armed")
	tap("target1")
	await _shot("c82_aura_result")
	tap("pass")
	tap("ready")
	await _shot("c83_pride_turn_after_sloth")

	# --- 2 and 3 players
	for n in [2, 3]:
		flow = "players%d" % n
		await _mock(GLW.slice(0, n), 0, [6, 5, 4], Callable(), [3, 3, 3, 3])
		await _shot("d%d0_pass" % n)
		tap("ready")
		await _shot("d%d1_before_roll" % n)
		tap("roll")
		await _shot("d%d2_after_roll" % n)
		tap("bite")
		await _shot("d%d3_bite_armed" % n)
		tap("target1")
		await _shot("d%d4_bite_result" % n)
		tap("menu")
		await _shot("d%d5_menu" % n)
	flow = "charm2"
	await _mock(["lust", "pride"], 0, [4, 4, 4], func(): h.s.seats[1].last_roll = [6, 4, 2], [3, 3])
	tap("ready")
	tap("roll")
	if h.btn.has("settle") and not h.btn.settle.disabled:
		tap("settle")
	tap("charm")
	await _shot("d26_charm_two_players")

	# --- a played ending at 2, 3 and 4 players: the round played whole from its first seat, who reaches 1000 (960 + 150),
	# so the log has every final-round move (Stage 7e, audit 2.7: only the last turn was played); the last seat passes
	for n in [4, 3, 2]:
		flow = "win%d" % n
		var faces := [6, 5, 4]
		for k in n - 1:
			faces.append_array([2, 2, 6])
		await _mock(GLW.slice(0, n), 0, faces, Callable(), [3, 3, 3, 3])
		_points(0, 960)
		h.s.danse_turns.fill(int(h.s.cfg.danse_turns))   # this round is the last
		h._refresh()
		for k in n:
			if k > 0:
				tap("pass")
			tap("ready")
			tap("roll")
			if h.btn.has("settle") and not h.btn.settle.disabled:
				tap("settle")
		await _shot("e%d0_last_turn_final_round" % n)
		tap("pass")
		await _shot("e%d1_win" % n)
		if n == 4:
			tap("log_win")
			await _shot("e42_win_log")
			tap("close_log")
			tap("end_menu")   # the Menu since Stage 10b4: Restart match is in it
			await _shot("e42b_win_menu")
			tap("menu_main")
			if h.btn.has("confirm_yes") and h.btn.confirm_yes.is_visible_in_tree():
				tap("confirm_yes")
			await _shot("e43_main_menu_after_match")
			tap("last_log")
			# 0.38.0c: e44 is the same log card with the same log as e42 (Last match opens the match just ended), so the two
			# pictures are byte-identical by design (listed in the sweep); this records that it came from the main menu
			if not (h.main_menu.visible and h.log_card.visible and h.shown_log == h.last_log):
				missing.append([flow, "e44: the Last match card from the main menu", "not shown"])
			await _shot("e44_last_match")
	# a tie for the win: a draw since Stage 10b (it went to the later seat)
	flow = "tie"
	await _mock(GLW, 3, [1, 2, 4], Callable(), [3, 3, 3, 3])
	_points(0, 1040)
	_points(3, 1000)
	h._refresh()
	tap("ready")
	tap("roll")
	await _shot("e50_tie_last_turn")
	tap("pass")
	await _shot("e51_tie_win")


func _state() -> Dictionary:
	if h.s == null:
		return {}
	var seats: Array = []
	for st in h.s.seats:
		seats.append({"sin": st.sin, "points": st.points, "dice": st.dice, "held": st.held, "bought": st.bought, "purgatory": st.purgatory,
			"last_roll": st.last_roll, "last_score": st.last_score, "armed": st.armed, "hubris": st.hubris, "glance": st.glance})
	return {"seats": seats, "supply": h.s.supply, "turn": h.s.turn, "round": h.s.round_number, "phase": h.s.phase, "winner": h.s.winner,
		"draw": str(h.s.draw), "roll_before": h.roll_before, "view": h.view, "shares": str(h.shares), "flash_line": h.flash_line,
		"log": h.log.entries.size(), "log_last": str(h.log.entries[-1]) if h.log.entries.size() > 0 else "",
		"ledger_words": h.ledger_words if h.ledger_card != null and h.ledger_card.visible else ""}   # Stage 11e: the ledger card's rows, for tools/audit_sums.py


func _walk(n: Node, alpha: float, off: bool, piece: String, out: Array, top := -1, clip := Rect2(-1e6, -1e6, 2e6, 2e6)) -> void:
	for c in n.get_children():
		var tp: int = top
		if n == h:
			tp = c.get_index()   # which of the screen's layers this is in: a card or page over it covers it
		var cl: Rect2 = clip
		if c is Control and (c is ScrollContainer or c.clip_contents):
			cl = cl.intersection(c.get_global_rect())
		if c is CanvasItem and not c.visible:
			continue
		var a: float = alpha
		var o: bool = off
		var pc: String = piece
		if c is CanvasItem:
			a *= c.modulate.a * c.self_modulate.a
		if c is BaseButton and c.disabled:
			o = true
		if c.has_meta("piece"):
			pc = str(c.get_meta("piece"))
		if c is Control and c.is_visible_in_tree():
			var r: Rect2 = c.get_global_rect()
			var seen: Rect2 = r.intersection(clip)   # what a scrolling list or a clipping box leaves in sight
			var it := {"cls": c.get_class(), "name": str(c.name), "x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y,
				"top": tp, "seen_w": seen.size.x, "seen_h": seen.size.y, "clipped": clip.size.x < 1e5,
				"alpha": snappedf(a, 0.01), "off": o or a < 0.99, "piece": pc, "path": str(h.get_path_to(c)),
				"mouse": c.mouse_filter}
			for m in c.get_meta_list():
				if not ["piece"].has(m):
					it["m_" + m] = str(c.get_meta(m)).left(60)
			if c is BaseButton:
				it.button = true
				it.disabled = c.disabled
			if c is Button or c is Label:
				it.text = c.text
				it.font_px = c.get_theme_font_size("font_size")
				var ink: Color = c.get_theme_color("font_color")
				if c is Button and c.disabled:
					ink = c.get_theme_color("font_disabled_color")
				it.ink = "#" + ink.to_html(false)
				var fnt = c.get_theme_font("font")
				it.garamond = fnt is FontVariation and fnt.base_font == TableScreen.GARAMOND_FILE
				it.bold = fnt == h.cinzel_bold
				if c is Label:
					var ms: Vector2 = c.get_minimum_size()
					it.min_w = ms.x
					it.min_h = ms.y
					it.lines = c.get_line_count()
					it.vis_lines = c.get_visible_line_count()
					it.wrap = c.autowrap_mode
					it.clip = c.clip_text
					it.ratio = c.visible_ratio
					if fnt != null and c.text != "":
						it.str_w = fnt.get_string_size(c.text.split("\n")[0], HORIZONTAL_ALIGNMENT_LEFT, -1, it.font_px).x
			if c is TextureRect and c.texture != null:
				it.tex = c.texture.resource_path
			# Stage 8 (the dice in every state, tools/audit_dice.py): a die's own look and its pips as drawn
			if c.has_meta("face") and c is Panel:
				var sb = c.get_theme_stylebox("panel")
				if sb is StyleBoxFlat:
					it.die_fill = "#" + sb.bg_color.to_html(true)
					it.die_border = sb.border_width_left
					it.die_border_col = "#" + sb.border_color.to_html(true)
			if c is TableScreen._Face:   # a die's painted face (Stage 8): the face drawn and whether it is dimmed
				it.pip_face = c.face
				it.pip_n = c.face   # the painted face for n has n pips (checked on the art: tools/player_dice_cut.py)
				it.face_dim = c.dim
				if c.material is ShaderMaterial:   # the dim (Stage 8d): the face's light and how far toward gray
					it.face_light = c.material.get_shader_parameter("light")
					it.face_gray = c.material.get_shader_parameter("gray")
				it.face_alpha = c.modulate.a * c.self_modulate.a
				it.face_cut = c.cut
			out.append(it)
		_walk(c, a, o, pc, out, tp, cl)


func _shot(name: String) -> void:
	_clear_awaken()   # Stage 10e: the awakening's card cleared unless awaken=1 (tools/table_shots.gd)
	for i in 8:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false
		await process_frame
	var img := vp.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://build/%s/%s.png" % [dir, name]))
	var items: Array = []
	_walk(h, 1.0, false, "", items)
	var d: Dictionary = TableScreen.DEVICES[dev]
	var cover := -1   # the topmost full-screen card or page that is up: layers under it are covered
	for ov in [h.howto, h.sin_card, h.seat_card, h.ledger_card, h.log_card, h.pick_card, h.main_menu, h.game_menu, h.settings_card, h.confirm_card, h.notes_card, h.rules_page]:
		if ov != null and ov.visible and ov.get_parent() == h:
			cover = maxi(cover, ov.get_index())
	# 0.38.0c (checklist section 5, "each shot's json lists only labels that are on screen"): what lies under the topmost
	# full-screen card or page is left out (e44's listed setup's labels under the Last match card)
	items = items.filter(func(x): return int(x.top) >= cover)
	var info := {"shot": name, "flow": flow, "device": dev, "cover": cover, "size": [img.get_width(), img.get_height()], "pt": [d.w, d.h], "safe": [d.t, d.b, d.l, d.r],
		"state": _state(), "items": items, "missing_so_far": missing.size()}
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/%s/%s.json" % [dir, name]), FileAccess.WRITE)
	f.store_string(JSON.stringify(info, " "))
	f.close()
	index.append(name)
	if contrast:
		var undo: Array = []
		for n in h.find_children("*", "Control", true, false):
			if not n.is_visible_in_tree():
				continue
			if n.has_meta("gilt_shadow"):
				undo.append([n, "font_color", n.has_theme_color_override("font_color"), n.get_theme_color("font_color")])
				n.add_theme_color_override("font_color", Color(0, 0, 0, 0))
				continue
			var keys: Array = []
			if n is Label and n.text.strip_edges() != "":
				keys = ["font_color", "font_shadow_color", "font_outline_color"]
			elif n is Button and n.text.strip_edges() != "":
				keys = ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color", "font_focus_color", "font_hover_pressed_color"]
			for k in keys:
				undo.append([n, k, n.has_theme_color_override(k), n.get_theme_color(k)])
				n.add_theme_color_override(k, Color(0, 0, 0, 0))
		for i in 8:
			await process_frame
		vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://build/%s/%s_without.png" % [dir, name]))
		# put the text back: the flow goes on from this screen
		for u in undo:
			if is_instance_valid(u[0]):
				if u[2]:
					u[0].add_theme_color_override(u[1], u[3])
				else:
					u[0].remove_theme_color_override(u[1])
		for i in 2:
			await process_frame
	print("shot ", name)

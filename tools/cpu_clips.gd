## Stage 13b's evidence: a CPU's turn on screen, at real speed, on the 393 x 852 iPhone (device=iphone_max for the Max),
## in an iPhone-shaped view as tools/motion_clips.gd draws it (884 x 1920 of the 1080 x 1920 viewport; crop the movie
## with ffmpeg crop=442:960:49:0). A 1-person, 3-CPU match started with TableScreen.start_cpu_match (the only way until
## setup, Stage 13d). The person is Player 4 unless said.
##   godot --path . --fixed-fps 30 --write-movie <out>.avi --script res://tools/cpu_clips.gd -- clip=NAME [device=iphone_max] [frames=<dir>]
## clip=plain: Wrath (a CPU) rolls, buys a die and ends its turn (round 1 as built: no abilities).
## clip=ability: Gluttony (a CPU) Bites Pride (a CPU, the leader), a CPU's hit at half length.
## clip=attack: Gluttony (a CPU) Bites the person (Envy, the leader), the hit at full length.
## clip=strike: Wrath (a CPU) Strikes the person; the choice card comes up and waits; the person taps Lose 50 after 1.5 s.
## clip=three: the person (Player 1) ends their turn; three CPU turns in a row; the person's turn comes back.
## clip=awaken: round 2's first turn, Wrath (a CPU) awakens (the CPU taps the card away, as the practice's rivals do).
## clip=purgatory: Gluttony (a CPU) rolls three low dice and falls; the two other CPUs and the person (Player 4) play;
##   Gluttony's escape roll (a 2 scripted in it) frees it.
## clip=cross: Wrath (a CPU, on 960) crosses 1000: the count, then FINAL ROUND.
## clip=awaken_p, purgatory_p, cross_p: the same with the person in Player 1's seat (their taps made by the tool), for
##   the length of the same moment at full speed.
## clip=stills: PNGs at the device's pixels (3 a point) in <frames dir>: a CPU mid-move (its hint, the seat strip, the
##   person's buttons dimmed), the Menu open and a seat card opened from a window during the CPU's turn, the choice card
##   over the CPU's Strike ("You are choosing"), the hint's result line naming you after Lose 50 (4b), the CPU's own
##   target card (3a), the first frame of the person's turn returning, the main menu after Return to main menu (the match saved) and Play's Continue match / New match card (7, 7b), a CPU's
##   row holding the person's die (FROM YOU, 8; rolled with, YOU on its ring, 8b) and the person's win (You win, 9).
## Stage 13c (Spark out of turn, the Spark beat, choice cards on a CPU):
## clip=beat_out: the person's Wrath (Player 4) on Pride's (a CPU) turn; Pride rolls a 6: the 2 s beat with Go on, timed out.
## clip=go_on: the same, the person taps Go on 0.8 s into the beat.
## clip=beat_spark: the same, the person taps their named Spark 0.8 s into the beat (fired at once).
## clip=beat_arm: the same with a second 6 open to the Spark (Player 2's), so the button arms; aimed at Pride 1 s later.
## clip=beat_glut (Stage 13d): beat_out with Gluttony (the longest Sin name) as the CPU, for the beat's hint on one line.
## clip=spark_you: the person (Envy, Player 1, the leader) rolls a 6; Wrath (a CPU) Sparks it on the person's turn.
## clip=spark_cpu: Wrath (a CPU, Player 2) Sparks Pride's (a CPU, Player 1, the leader) 6.
## clip=strike_cpu: the person (Wrath, Player 1) Strikes Pride (a CPU); it answers at once.
## clip=deal_cpu: the person (Greed, Player 1) Cuts a Deal with Pride (a CPU); it answers at once.
## clip=two_people: people in seats 1 and 3; Wrath (a CPU, Player 2) Strikes a person: the card names the seat.
## pics=1 with any of these: stills at the device's pixels (3 a point) at their moments in <frames dir>, no movie frames.
## clip=match: a whole match, the person played by game/cpu.gd through the screen (no movie needed): the game time of each
##   CPU turn, by kind, goes to <frames dir or build/main_screen/stage13b>/turn_times.txt.
## clip=match_b (Stage 13e): the same with a CPU Wrath (Player 2) and the person as Envy (Player 1), so the CPU's Spark
##   of Rage on the person's roll is measured too (clip=match's person holds Wrath: the beat).
## clip=match_c (0.38.0c): the same with Pride (the person), Greed, Sloth and Wrath, so match and match_c between them
##   seat all seven Sins.
## Stage 13e: with clip=match or match_b, timeline.txt (beside turn_times.txt) has one row a frame: frame, turn_count,
##   seat, cpu_turn, cpu_play's step, moment_busy, a CPU-turn moment at full length (a hit on the person), the Spark
##   beat, the step's wait running (cpu_play.due false), the awakening's state, cpu_sparks, the hint; summed by
##   scratch/stage13e/turn_times2.py.
## frames=<dir> saves every frame of the view as <dir>/NNN.png and each frame's hint and whose turn in <dir>/hints.txt
## (Stage 13e: with the awakening's state and its card's opacity, for the CPU's card hold),
## and each span of frames with a moment playing (moment_busy) in <dir>/moments.txt (frame from, frames, seconds, turn,
## CPU's turn or not).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
const Cpu = preload("res://game/cpu.gd")


## Scripted dice, then a seeded random stream.
class Faces:
	var queue: Array = []
	var rng := RandomNumberGenerator.new()
	func _init(f: Array, sd := 13) -> void:
		queue = f.duplicate()
		rng.seed = sd
	func randi_range(a: int, b: int) -> int:
		return rng.randi_range(a, b) if queue.is_empty() else queue.pop_front()
	func randf() -> float:
		return rng.randf()


var h
var vp: SubViewport
var frames_dir := ""
var shot := 0
var hints: Array = []
var clip := "plain"
var device := "iphone"
var pics := false   # stills at the device's pixels (clip=stills, or pics=1 with a Stage 13c clip)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
		if a.begins_with("device="):
			device = a.substr(7)
		if a == "pics=1":
			pics = true
		if a.begins_with("frames="):
			frames_dir = ProjectSettings.globalize_path("res://" + a.substr(7).trim_prefix("res://"))
			DirAccess.make_dir_recursive_absolute(frames_dir)
	TableScreen.fake_device = device
	var full := Vector2(884, 1920)
	pics = pics or clip == "stills"
	if pics:
		full = Vector2(TableScreen.DEVICES[device].w * 3.0, TableScreen.DEVICES[device].h * 3.0)
	var box := SubViewportContainer.new()
	box.stretch = true
	box.position = Vector2((1080.0 - 884.0) / 2.0, 0.0) if not pics else Vector2.ZERO
	box.size = full
	root.add_child(box)
	vp = SubViewport.new()
	vp.size = Vector2i(full)
	box.add_child(vp)
	TableScreen.settings_path = "user://cpu_clips_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	var c := ConfigFile.new()
	c.set_value("practice", "offered", true)
	c.save(TableScreen.settings_path)
	h = TableScreen.new()
	h.size = full
	var setup: Array = {
		"plain": [["wrath", "pride", "gluttony", "envy"], [0, 0, 0, 0], [5, 4, 1], 3, 1],
		"ability": [["gluttony", "pride", "sloth", "envy"], [200, 400, 250, 250], [5, 4, 1], 3, 3],
		"attack": [["gluttony", "pride", "sloth", "envy"], [200, 250, 250, 400], [5, 4, 1], 3, 3],
		"strike": [["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], [4, 4, 1], 3, 3],
		"stills": [["wrath", "pride", "gluttony", "envy"], [300, 200, 200, 400], [4, 4, 1], 3, 3],
		"three": [["envy", "wrath", "gluttony", "sloth"], [300, 320, 280, 260], [5, 4, 1, 6, 5, 2, 4, 4, 1, 6, 6, 3], 0, 3],
		"match": [["wrath", "lust", "gluttony", "envy"], [0, 0, 0, 0], [], 0, 1],
		"match_b": [["envy", "wrath", "gluttony", "lust"], [0, 0, 0, 0], [], 0, 1],
		"match_c": [["pride", "greed", "sloth", "wrath"], [0, 0, 0, 0], [], 0, 1],
		"awaken": [["wrath", "pride", "gluttony", "envy"], [120, 100, 90, 80], [5, 4, 1], 3, 2],
		"awaken_p": [["wrath", "pride", "gluttony", "envy"], [120, 100, 90, 80], [5, 4, 1], 0, 2],
		"purgatory": [["gluttony", "pride", "sloth", "envy"], [300, 280, 260, 240], [1, 2, 3], 3, 3],
		"purgatory_p": [["gluttony", "pride", "sloth", "envy"], [300, 280, 260, 240], [1, 2, 3], 0, 3],
		"cross": [["wrath", "pride", "gluttony", "envy"], [960, 500, 400, 300], [6, 6, 5], 3, 3],
		"cross_p": [["wrath", "pride", "gluttony", "envy"], [960, 500, 400, 300], [6, 6, 5], 0, 3],
		"beat_out": [["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1], 3, 3],
		"go_on": [["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1], 3, 3],
		"beat_spark": [["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1], 3, 3],
		"beat_arm": [["pride", "gluttony", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1], 3, 3],
		"beat_glut": [["gluttony", "pride", "envy", "wrath"], [200, 200, 200, 200], [6, 4, 1], 3, 3],
		"spark_you": [["envy", "wrath", "gluttony", "pride"], [400, 200, 200, 200], [6, 4, 1], 0, 3],
		"spark_cpu": [["pride", "wrath", "gluttony", "envy"], [400, 200, 200, 200], [6, 4, 1], 3, 3],
		"strike_cpu": [["wrath", "pride", "gluttony", "envy"], [300, 400, 200, 100], [4, 4, 1], 0, 3],
		"deal_cpu": [["greed", "pride", "gluttony", "envy"], [300, 400, 200, 100], [4, 4, 1], 0, 3],
		"two_people": [["pride", "wrath", "envy", "gluttony"], [100, 300, 400, 200], [4, 4, 1], 0, 3],
	}.get(clip, [])
	if setup.is_empty():
		push_error("cpu_clips: clip=plain, ability, attack, strike, three or match")
		quit(1)
		return
	h.rng = Faces.new(setup[2])
	h.sins = setup[0]
	vp.add_child(h)
	await process_frame
	await process_frame
	h.start_cpu_match([0, 2] if clip == "two_people" else [int(setup[3])])
	if int(setup[4]) > 1:
		h.s.round_number = int(setup[4])
		h.s.turn_count = 4 * (int(setup[4]) - 1)
	if clip.begins_with("awaken"):
		h.awaken_seen = -1   # round 2's first turn as if it had just opened: the awakening plays
		h.awaken_state = ""
		h.awaken_closed = false
	for i in 4:
		h.s.seats[i].points = setup[1][i]
	if clip == "strike" or clip == "stills":
		for i in [1, 2, 3]:
			h.s.seats[i].last_roll = [4, 2, 1]
	if ["beat_out", "go_on", "beat_spark", "beat_arm", "beat_glut", "spark_you", "spark_cpu", "strike_cpu", "deal_cpu"].has(clip):
		for i in 4:
			h.s.seats[i].last_roll = [4, 2, 1]   # no older 5 or 6 open to a Spark
		if clip == "beat_arm":
			h.s.seats[1].last_roll = [6, 2, 1]   # a second roll open to it: the person's Spark arms
	if clip == "two_people":
		h.s.turn = 1   # Wrath (a CPU) plays first
		h.s.turn_count += 1
		for i in [0, 2, 3]:
			h.s.seats[i].last_roll = [4, 2, 1]
	h._refresh()
	await hold(0.6)
	match clip:
		"plain", "ability", "attack":
			await until(func(): return h.s.turn != 0, 15.0)
			await hold(1.0)
		"strike":
			await until(func(): return h.person_choosing(), 15.0)
			await hold(1.5)
			h.btn["choose_points"].pressed.emit()
			await until(func(): return h.s.turn != 0, 15.0)
			await hold(1.0)
		"three":
			await hold(0.6)
			tap("roll")
			await hold(1.4)
			if h.btn.has("settle") and not h.btn.settle.disabled:
				tap("settle")
			tap("pass")
			await until(func(): return h.s.turn == 0, 40.0)
			await hold(1.5)
		"awaken", "cross":
			await until(func(): return h.s.turn != 0, 20.0)
			await hold(1.0)
		"purgatory":
			await until(func(): return h.s.turn == 3, 30.0)
			await _person_turn()
			h.rng.queue = [2, 5, 6, 5]   # the escape roll: one low die frees it
			await until(func(): return h.s.turn == 1, 30.0)
			await hold(1.0)
		"awaken_p", "cross_p":
			await until(func(): return h.s.phase == Rules.FATE and not h.moment_busy() and h._awaken_on() == false or h.awaken_state == "card", 20.0)
			if h.awaken_state == "card":
				await hold(1.0)   # the person reads the card a second, then taps Continue
				h._on_awaken_tap()
				await until(func(): return not h.moment_busy(), 10.0)
			await _person_turn()
			await until(func(): return not h.moment_busy(), 10.0)
			await hold(1.0)
		"purgatory_p":
			await _person_turn()
			await until(func(): return h.s.turn == 0, 30.0)
			h.rng.queue = [2, 5, 6, 5]
			await _person_turn()
			await until(func(): return not h.moment_busy(), 10.0)
			await hold(1.0)
		"stills":
			await until(func(): return h.cpu_play.phase == "landed" and not h.moment_busy(), 15.0)
			await hold(0.2)
			await _still("1_cpu_mid_move_hint_empty")
			# Stage 13c: the CPU's driver paused for two hand-set shots: P2's row at the most dice a row shows (9: two and
			# "+7", as audit shot b30), and Gluttony as the CPU playing (seats 1 and 3 swap Sins for the shot), then put back
			h.cpu_play.set_process(false)
			var roll_was: Array = h.s.seats[1].last_roll.duplicate()
			h.s.seats[1].last_roll = [6, 5, 4, 3, 2, 1, 6, 5, 4]
			h._refresh()
			await hold(1.5)   # past the row's pop flares
			await _still("1b_nine_dice_row")
			h.s.seats[1].last_roll = roll_was
			h.s.seats[0].sin = "gluttony"
			h.s.seats[2].sin = "wrath"
			h._refresh()
			await hold(1.5)   # past the row's pop flares
			await _still("1c_gluttony_playing")
			h.s.seats[0].sin = "wrath"
			h.s.seats[2].sin = "gluttony"
			h._refresh()
			await hold(0.2)
			h.cpu_play.set_process(true)
			h.btn["menu"].pressed.emit()
			await hold(0.6)
			await _still("2_menu_on_cpu_turn")
			h.btn["menu_close"].pressed.emit()
			await until(func(): return h.cpu_play.phase == "aim" and not h.act.is_empty(), 15.0)
			await hold(0.2)
			await _still("3a_cpu_target_card")
			h._on_window(2)
			await hold(0.6)
			await _still("3_seat_card_on_cpu_turn")
			h.seat_card.visible = false
			h._refresh()
			await until(func(): return h.person_choosing(), 15.0)
			await hold(0.8)
			await _still("4_choice_card_you_are_choosing")
			h.btn["choose_points"].pressed.emit()
			await until(func(): return h.flash_line != "", 5.0)
			await hold(0.3)
			await _still("4b_hint_result_names_you")
			await until(func(): return h.s.turn == 3, 30.0)
			await _still("5_person_turn_first_frame")
			await hold(0.8)
			await _still("6_person_turn_settled")
			# 0.38.0c (the audit's still 7 fault): Return to main menu has no confirm since Stage 12i: it saves the match. The
			# real path, with saving on (a file of the tool's own): the menu after the return, then Play's choice card,
			# then Continue match back to this turn.
			var MatchSave = load("res://ui/match_save.gd")
			MatchSave.path = "user://cpu_clips_match.json"
			h.saves = true
			h.return_to_main()
			await hold(0.6)
			await _still("7_return_saved_menu")
			h._on_play()
			await hold(0.6)
			await _still("7b_play_saved_choice")
			h._on_continue_saved()
			await until(func(): return not h.main_menu.visible and h.s.seats.size() == 4, 10.0)
			await hold(0.6)
			h.saves = false
			DirAccess.remove_absolute(ProjectSettings.globalize_path(MatchSave.path))
			# Stage 13b, fourth session: Player 1 (a CPU) holds the person's die, before its roll (FROM YOU) and once rolled
			# with (its ring's YOU); then the person's win (You win). Set on the state, shot before the CPU's beat ends.
			h.s.turn = 0
			h.s.phase = Rules.FATE
			h.s.seats[0].last_roll = []
			Rules._take_die(h.s, 3, 0, 2, "charm")
			# 0.38.0c (audit row 2): a legal state: a die held at the taker's Fate was taken on an earlier turn (not fresh, so
			# it is rolled now and counted in "Roll 5 dice"), and a die bought on an earlier turn is no longer NEW (Rules
			# resets bought at the seat's turn; this still sets the turn by hand)
			h.s.seats[0].bought = 0
			h.s.loans[-1].fresh = false
			h._refresh()
			await hold(0.4)
			await _still("8_borrowed_die_from_you")
			h.s.loans[-1].rolled = true
			h.s.loans[-1].fresh = false
			h.s.seats[0].last_roll = [4, 2, 1, 5]
			h.s.phase = Rules.GAMBIT
			h._refresh()
			await hold(1.5)   # a roll set by hand starts its reveal: at 0.4 s the controls below the felt were not in yet
			await _still("8b_borrowed_die_rolled_you")
			# Stage 13c: a hand-set log line in which the person took 90 from Player 1, so the footer names them ("you")
			h.log.entries.append({"round": h.s.round_number, "who": h.who(3), "text": "used Vengeful Strike on Player 1 (hand-set for this still)", "delta": 0, "total": 1060, "others": [[h.seat_name(0), -90]]})
			h.s.seats[3].points = 1060
			h.s.winner = 3
			h.s.phase = Rules.OVER
			h._refresh()
			await hold(1.5)
			await _still("9_win_you_win")
		"match", "match_b", "match_c":
			await _match()
		"beat_out", "go_on", "beat_spark", "beat_arm", "beat_glut":
			await until(func(): return h.spark_beat, 15.0)
			await hold(0.8)
			await _pic("13d_beat_gluttony" if clip == "beat_glut" else "13c_beat_go_on")
			if clip == "go_on":
				h.btn["go_on"].pressed.emit()
			elif clip == "beat_spark":
				h.btn["spark_out"].pressed.emit()
				await until(func(): return h.flash_line != "", 5.0)
				await hold(0.3)
				await _pic("13c_beat_spark_fired")
				# Stage 13d: the person's own Spark line ("You rerolled Player 1's 6: ...") once it is on the hint strip
				await until(func(): return h.title.text.contains("rerolled") and not h.moment_busy() and h.title.is_visible_in_tree(), 5.0)
				await _pic("13d_person_spark_line")
			elif clip == "beat_arm":
				h.btn["spark_out"].pressed.emit()
				await hold(1.0)
				await _pic("13c_beat_spark_armed")
				h._on_window(0)
				await until(func(): return h.flash_line != "", 5.0)
				await hold(0.3)
				await _pic("13c_beat_arm_aimed")
			await until(func(): return h.s.turn != 0, 15.0)
			await hold(1.0)
		"spark_you":
			await hold(0.4)
			tap("roll")
			await until(func(): return h.s.phase != Rules.FATE and not h.moment_busy(), 10.0)
			if h.btn.has("settle") and not h.btn.settle.disabled:
				tap("settle")
			await until(func(): return h.cpu_play.cpu_sparks > 0, 10.0)
			await until(func(): return not h.moment_busy(), 10.0)
			await hold(0.3)
			await _pic("13c_cpu_spark_on_you")
			await hold(1.5)
		"spark_cpu":
			await until(func(): return h.cpu_play.cpu_sparks > 0, 15.0)
			await hold(0.4)   # its line is up until the CPU's next step (about 0.7 s): shot while it shows
			await _pic("13c_cpu_spark_on_cpu")
			await until(func(): return h.s.turn != 0, 15.0)
			await hold(1.0)
		"strike_cpu", "deal_cpu":
			var key := "strike" if clip == "strike_cpu" else "deal"
			await hold(0.4)
			tap("roll")
			await until(func(): return h.s.phase != Rules.FATE and not h.moment_busy(), 10.0)
			if h.btn.has("settle") and not h.btn.settle.disabled:
				tap("settle")
			await hold(0.6)
			h._on_ability(key, 0)
			await hold(0.8)
			h._on_target(1)
			await until(func(): return not h.moment_busy(), 10.0)
			await hold(0.3)
			await _pic("13c_%s_on_cpu_answer" % key)
			await hold(1.5)
		"two_people":
			await until(func(): return h.person_choosing(), 15.0)
			await hold(0.8)
			await _pic("13c_two_people_card")
			await hold(0.7)
			h.btn["choose_points"].pressed.emit()
			await until(func(): return h.s.turn != 1, 15.0)
			await hold(1.0)
	_finish()


## Stage 13c: a still at a clip's moment when pics=1 (else nothing: the movie has it).
func _pic(name: String) -> void:
	if pics:
		await _still(name)


## The whole match (clip=match): the CPUs play themselves; the person's turns are game/cpu.gd's moves made through the
## screen. Each CPU turn's time (frames at 30 a second) and kind: attack_person (a CPU attack that hit Player 1),
## ability (any other ability), plain.
func _match() -> void:
	var rows: Array = []
	var guard := 0
	while h.s.phase != Rules.OVER and guard < 400:
		guard += 1
		if h.cpu_turn():
			var tc: int = h.s.turn_count
			var seat: int = h.s.turn
			var log_from: int = h.log.entries.size()
			var f0 := shot_clock
			var purg_at_start: bool = h.s.seats[seat].purgatory
			await until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER or h.person_choosing(), 60.0)
			if h.person_choosing():
				await hold(1.0)
				var t: int = int(h.act.args.target)
				h.btn["choose_points" if Cpu.choice(h.s, t, h.act.key, Cpu.bot()) == "points" else "choose_die"].pressed.emit()
				await until(func(): return h.s.turn_count != tc or h.s.phase == Rules.OVER, 60.0)
			var kind := "plain"
			for e in h.log.entries.slice(log_from):
				var tx: String = str(e.text)
				if tx.begins_with("used ") or tx.contains(" used "):
					kind = "attack_person" if tx.contains("Player 1") or str(e.get("others", [])).contains("Player 1") else ("ability" if kind == "plain" else kind)
			var text_all := " ".join(h.log.entries.slice(log_from).map(func(e): return str(e.get("text", ""))))
			var bought: bool = text_all.contains("bought")
			var purg: bool = purg_at_start or text_all.contains("Purgatory")
			rows.append("%d %d %s %.2f buy=%s purgatory=%s" % [tc, seat, kind, (shot_clock - f0) / 30.0, str(bought), str(purg)])
		else:
			await _person_turn()
	var dir: String = frames_dir if frames_dir != "" else ProjectSettings.globalize_path("res://build/main_screen/stage13b")
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir + "/turn_times.txt", FileAccess.WRITE)
	f.store_string("# turn_count seat kind seconds (game time at 30 frames a second; winner Player %d)\n" % (h.s.winner + 1) + "\n".join(rows) + "\n")
	var tl := FileAccess.open(dir + "/timeline.txt", FileAccess.WRITE)
	tl.store_string("# frame turn_count seat cpu_turn step busy full beat waiting awaken sparks | hint (30 frames a second; Stage 13e)\n" + "\n".join(timeline) + "\n")
	# 0.38.0c (the real-match check): the win screen as drawn and the match log as Copy log gives it, to check the log's
	# times, BEST and the win table against what happened
	await hold(4.0)
	vp.get_texture().get_image().save_png(dir + "/win_screen.png")
	h._on_copy_log()
	var lf := FileAccess.open(dir + "/match_log.txt", FileAccess.WRITE)
	lf.store_string(str(h.copied) + "\n")


func _person_turn() -> void:
	var s = h.s
	var me: int = s.turn
	await hold(0.5)
	# round 2's awakening card waits for the person's tap (Continue), as in awaken_p; left up, it held every later turn
	await until(func(): return not h.moment_busy() or h.awaken_state == "card", 10.0)
	if h.awaken_state == "card":
		await hold(1.0)
		h._on_awaken_tap()
		await until(func(): return not h.moment_busy(), 10.0)
	var pre: Array = h.cpu_play._plan(func(b): Cpu.before_roll(s, b))
	if not pre.is_empty():
		h._on_ability(pre[0], me)
	tap("roll")
	await until(func(): return not h.moment_busy(), 10.0)
	if s.phase == Rules.SWAP:
		var w: Array = h.cpu_play._plan(func(b): Cpu.whisper(s, b))
		if w.is_empty():
			tap("settle")
		else:
			h._on_ability("whisper", me)
			h._on_target(int(w[1].target))
	if s.phase == Rules.OVER:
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
		await until(func(): return not h.moment_busy(), 10.0)
	if Cpu.wants_buy(s, Cpu.bot()):
		h._on_buy()
	tap("pass")


var shot_clock := 0   # frames since the start (30 a second)
var timeline: Array = []   # Stage 13e: clip=match's frame rows (timeline.txt)


var busy_from := -1
var busy_rows: Array = []


func _process(_delta: float) -> bool:
	shot_clock += 1
	if h != null and is_instance_valid(h) and h.safe_bars != null:
		h.safe_bars.visible = false   # the fake device's red unsafe zones are a debug view (the other evidence tools hide them too)
	if clip.begins_with("match") and h != null and is_instance_valid(h) and h.s != null and h.cpu_play != null:
		# Stage 13e: one row a frame for the turn-times table (scratch/stage13e/turn_times2.py)
		var full := false
		if h.cpu_turn() and h.moment_busy():
			for tw in h.skip_tweens:
				if tw != null and tw.is_valid() and float(tw.get_meta("speed", 1.0)) == 1.0:
					full = true
		var hint: String = h.title.text if h.title != null and is_instance_valid(h.title) and h.title.is_visible_in_tree() else ""
		timeline.append("%d %d %d %d %s %d %d %d %d %s %d | %s" % [shot_clock, h.s.turn_count, h.s.turn, int(h.cpu_turn()), h.cpu_play.phase if h.cpu_play.phase != "" else "-",
			int(h.moment_busy()), int(full), int(h.spark_beat), int(h.cpu_turn() and not h.cpu_play.due), h.awaken_state if h.awaken_state != "" else "-", h.cpu_play.cpu_sparks, hint.replace("\n", " ")])
	if frames_dir == "" or h == null or not is_instance_valid(h) or clip.begins_with("match") or pics:
		return false
	if h.s != null:
		var busy: bool = h.moment_busy()
		if busy and busy_from < 0:
			busy_from = shot
		elif not busy and busy_from >= 0:
			busy_rows.append("%d %d %.2f turn=%d cpu=%s" % [busy_from, shot - busy_from, (shot - busy_from) / 30.0, h.s.turn, str(h.cpu_turn())])
			busy_from = -1
	vp.get_texture().get_image().save_png("%s/%03d.png" % [frames_dir, shot])
	var hint: String = h.title.text if h.title != null and is_instance_valid(h.title) else ""
	var card_a: float = h.awaken_card.modulate.a if h.awaken_card != null and is_instance_valid(h.awaken_card) else -1.0
	hints.append("%d turn=%d cpu=%s phase=%s awaken=%s card_a=%.2f hint=%s" % [shot, h.s.turn if h.s != null else -1, str(h.cpu_turn()), str(h.cpu_play.phase) if h.cpu_play != null else "", h.awaken_state if h.awaken_state != "" else "-", card_a, hint.replace("\n", " ")])
	shot += 1
	return false


func _finish() -> void:
	if frames_dir != "" and not clip.begins_with("match") and not pics:
		var f := FileAccess.open(frames_dir + "/hints.txt", FileAccess.WRITE)
		f.store_string("\n".join(hints) + "\n")
		var m := FileAccess.open(frames_dir + "/moments.txt", FileAccess.WRITE)
		m.store_string("# frame_from frames seconds turn cpu (a span with moment_busy true)\n" + "\n".join(busy_rows) + "\n")
	quit(0)


## A still of the view now, at the viewport's pixels, after the frame is drawn.
func _still(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("%s/%s_%s.png" % [frames_dir, name, device])
	print("still ", name, " hint=", h.title.text if h.title != null and is_instance_valid(h.title) else "")


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("cpu_clips: no button " + key)


func hold(seconds: float) -> void:
	for i in int(round(seconds * 30.0)):
		await process_frame


func until(done: Callable, secs: float) -> void:
	for i in int(round(secs * 30.0)):
		if done.call():
			return
		await process_frame
	# what the screen was doing, so a stalled run says why (Stage 13b, fourth session)
	var st := "view=%s" % h.view
	if h.s != null:
		st += " turn=%d round=%d phase=%s cpu_turn=%s cpu_play=%s choosing=%s moment=%s act=%s hint=%s" % [h.s.turn, h.s.round_number, str(h.s.phase), str(h.cpu_turn()),
			str(h.cpu_play.phase) if h.cpu_play != null else "", str(h.person_choosing()), str(h.moment_busy()), str(h.act), h.title.text.replace("\n", " ") if h.title != null and is_instance_valid(h.title) else ""]
	push_error("cpu_clips: waited %.0f s (%s)" % [secs, st])

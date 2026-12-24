## Stage 8f's motion clips for Ben (the Master moves the dice): a roll of five dice, the pot (Feast's die to the pot, then
## a die bought out of it), a Strike loan (Wrath strikes Gluttony, who lends a die) and a bust (Purgatory), on the 393 x
## 852 iPhone, recorded by Godot's movie writer at 30 frames a second, silent (the dice sounds are off behind the table
## screen's SOUND_ON, as in the build).
##   godot --path . --fixed-fps 30 --write-movie build/main_screen/stage8f/clips/roll.avi --script res://tools/motion_clips.gd -- clip=roll
##   (clip=roll, pot, strike or bust), then for each:
##   ffmpeg -y -i roll.avi -vf crop=442:960:49:0 -c:v libx264 -pix_fmt yuv420p -crf 18 -an roll.mp4
## The movie writer needs a window (not --headless): the screen's motion is on there as on a phone.
## (Stage 8e's feel takes, take=a|b, set the fall's values, which Stage 8f removed with the fall.)
## Stage 8h: embers=8f sets the Embers values back to Stage 8f's (EMBERS_8F), for the roll clip beside today's stronger
## ones; only the exported values are set.
## Stage 8i: frames=<dir> also saves every frame of the iPhone-shaped view (884 x 1920) as <dir>/NNN.png, with the pot's
## number's rect in that view's pixels in <dir>/pot_label.txt (frame x y w h); potlabel=0 hides the number's ink (its
## color alpha 0), for a run that shows what is under it. tools/pot_contrast.py compares the two runs. KEY=value (an
## exported value's name in capitals) sets it first, as POT_FLARE_LIGHT=0.2.
## Stage 8b (the Master owns Purgatory): clip=fall (the roll that sends Player 1 in: he rises, laughs and sinks back),
## escape_fail (Player 1 in Purgatory: he rises to watch, the escape roll has no 1, 2 or 3, he laughs and sinks) and
## escape_free (a 2 frees them: he starts, sinks, the window and the dice turn back). reduce=1 turns the Menu's Reduce
## motion on for the clip (through the switch itself, saved to a scratch settings file, not the game's).
## With frames=<dir>, <dir>/labels.txt has each frame's table words and the Master: "frame name x y w h alpha" in the
## view's pixels (name: banner, score, line, name, hint, master; alpha: what the word is drawn at now, its modulate and
## self_modulate; the master's rect is what he covers now). inks=0 hides those words (not the Master), for the run that
## shows what is under them: tools/master_contrast.py compares the two runs.
## Stage 9: clip=pass, four seats (Pride, Wrath's puppet, Lust, Greed), each takes a turn in seat order through the pass
## page: the window of the seat whose turn it is moves, and hands over to the next seat's.
## (Stage 10b4's tithe clips, tithe_in and tithe_free, went with the Master's tithe in Stage 11d1.)
## Stage 10d: clip=target, the strike clip through the target card: Strike armed puts the card on the felt (its Notice
## motion), it is cancelled and armed again (the fade out, the fade in), then PICK on Player 2's row and the die lent.
## Stage 10d2, step 5: clip=turn, a whole turn for the Quiet crossfade: Wrath rolls, buys a die, arms Strike (the target
## card), picks Player 2, the choice card comes up, Player 2 lends a die, End turn, the pass page. Every one of those
## starts a motion of its own, so none crossfades. clip=quiet: Gluttony arms Feast, cancels it, arms it again (each a
## Quiet crossfade: no card, no motion of its own) and uses it (its die burns away and leaves the game: no crossfade).
## Stage 10d2, step 6: clip=win (Player 4 ends the round with Player 1 on 1040: the win screen, the window lighting with
## its ember burst), draw (Player 4 on 1000 rolls 40: a Draw of two, the Master rising between the windows) and draw3
## (Player 2 on 1040 too: a Draw of three, the row under him). The match log has only this clip's turns.
## Stage 12b: clip=roll dice=N rolls the first N of ROLL_FACES (3: two scoring dice, 5: three, as before, 9: six), for
## the roll's reveal at 3, 5 and 9 dice; REVEAL_POPS=0 shows the even count it replaced (the landing stays 12b's).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


## Stage 12f: clip=hubris (Pride arms Hubris before the roll: the big card with its own Cancel and Roll with Hubris, then
## the roll from the card) and clip=choice (Wrath's Strike: the target card, PICK on Player 2's row, the band card's
## Lose 50 / Lend a die / Cancel, Lend a die).
## Stage 8f's Embers values (the table screen's defaults until Stage 8h made them stronger).
const EMBERS_8F := {"EMBER_COUNT": 9, "SMOKE_PUFFS": 4, "SMOKE_RISE": 0.55, "FLARE_SIZE": 1.3, "EMBER_SPREAD": 0.45, "EMBER_SIZE": 0.04, "FLARE_GLOW": 0.5}

var h
var vp: SubViewport
var frames_dir := ""
var hide_pot := false
var hide_inks := false   # Stage 8b: inks=0
var words_log: Array = []
var shot := 0
var label_log: Array = []
var device := "iphone"   # Stage 8i: device=iphone_max draws the Max's insets (its shape is the iPhone's within a pixel here)
var roll_n := 0   # Stage 12b: dice=N for the roll clip
var seats := 4   # Stage 8i: seats=3 plays the clip at 3 players (the first three Sins)
var sets := {}   # Stage 8i: KEY=value args set the table screen's exported values (POT_DIE_LIGHT=0.4, say)
var roll_frame := -1
const ROLL_FACES := [6, 4, 2, 5, 1, 6, 3, 5, 4]
var lands: Array = []


func _initialize() -> void:
	var clip := "roll"
	var embers := "today"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
		if a.begins_with("embers="):
			embers = a.substr(7)
		if a.begins_with("frames="):
			frames_dir = ProjectSettings.globalize_path("res://" + a.substr(7).trim_prefix("res://"))
			DirAccess.make_dir_recursive_absolute(frames_dir)
		if a.begins_with("device="):
			device = a.substr(7)
		if a.begins_with("seats="):
			seats = int(a.substr(6))
		if a.begins_with("dice="):
			roll_n = int(a.substr(5))
		if a == "potlabel=0":
			hide_pot = true
		if a == "inks=0":
			hide_inks = true
		if a.contains("=") and a.left(1) == a.left(1).to_upper() and a.left(1) != a.left(1).to_lower():
			sets[a.get_slice("=", 0)] = float(a.get_slice("=", 1))
	var reduce := OS.get_cmdline_user_args().has("reduce=1")
	var faces: Array = {"roll": [6, 4, 2, 5, 1], "pot": [6, 4, 5], "strike": [6, 5, 4], "bust": [1, 2, 3], "fall": [1, 2, 3],
		"escape_fail": [4, 6, 5], "escape_free": [5, 2, 6], "pass": [6, 4, 5], "target": [6, 5, 4], "turn": [6, 5, 4], "quiet": [6, 5, 4], "win": [2, 2, 6], "draw": [1, 2, 4], "draw3": [1, 2, 4], "hubris": [6, 5, 5], "choice": [6, 5, 4]}.get(clip, [])
	if clip == "roll" and roll_n > 0:
		faces = ROLL_FACES.slice(0, roll_n)
	if faces.is_empty():
		push_error("motion_clips: clip=roll, pot, strike or bust")
		quit(1)
		return
	TableScreen.fake_device = device   # the iPhone's points and safe area (its red bars hidden below)
	# the project's window is 540 x 960 (its override wins over --resolution), a shorter shape than the iPhone's: the
	# screen is drawn in an iPhone-shaped view (884 x 1920 of the 1080 x 1920 viewport, 442 x 960 in the window), centered,
	# and the clip is cropped to it (ffmpeg crop=442:960:49:0)
	var box := SubViewportContainer.new()
	box.stretch = true
	box.position = Vector2((1080.0 - 884.0) / 2.0, 0.0)
	box.size = Vector2(884.0, 1920.0)
	root.add_child(box)
	vp = SubViewport.new()
	vp.size = Vector2i(884, 1920)
	box.add_child(vp)
	TableScreen.settings_path = "user://motion_clips_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	h = TableScreen.new()
	h.rng = Faces.new(faces)
	for k in sets:
		if not (k in h):
			push_error("motion_clips: no value " + k)
		h.set(k, sets[k])
	if embers == "8f":
		for k in EMBERS_8F:
			h.set(k, EMBERS_8F[k])
	# the strike clip: Wrath (seat 1) on the leader's 830 is to play, and Gluttony (seat 2) lends a die
	h.sins = ["wrath", "gluttony", "lust", "pride"] if ["strike", "target", "turn", "choice"].has(clip) else ["gluttony", "lust", "wrath", "pride"]
	if clip == "pass":   # Stage 9: a frames Sin, Wrath's puppet, Lust (the most frames) and Greed (idle only)
		h.sins = ["pride", "wrath", "lust", "greed"]
	# the frame each die meets the felt, from the screen's own ask for its haptic (asked for with sound off too)
	h.fed.connect(func(sound: String, _ms: int, _db: float): if sound == "die_land" and roll_frame >= 0: lands.append(Engine.get_process_frames()))
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.size = Vector2(884.0, 1920.0)
	vp.add_child(h)
	await process_frame
	h.animate = true
	tap("deal")
	if seats != 4:   # as the tests' table_at does
		h.seats = seats
		h.sins = h.sins.slice(0, seats)
		h.new_match(h.sins.duplicate(), false)
		h.view = "handover"
	# round 4 of a match, as the tests' table (table_at): every seat has points and a last roll
	var pts := [830, 630, 610, 640] if ["strike", "target", "turn", "choice"].has(clip) else [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in seats:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = 3
	h.s.seats[0].dice = faces.size()
	h.s.round_number = 4
	h.s.turn_count = 12
	if clip == "win" or clip.begins_with("draw"):
		# Stage 10d2, step 6: the last seat of the round plays with Player 1 on 1040; its End turn ends the match (a win),
		# or (draw: Player 4 on 1000 rolls 40; draw3: Player 2 on 1040 too) a Draw of two or three
		Rules.add_points(h.s, 0, 1040 - h.s.seats[0].points)
		if clip.begins_with("draw"):
			Rules.add_points(h.s, 3, 1000 - h.s.seats[3].points)
		if clip == "draw3":
			Rules.add_points(h.s, 1, 1040 - h.s.seats[1].points)
		h.s.seats[0].dice = 3
		h.s.turn = 3
		h.s.turn_count = 15
	if clip == "hubris":   # Stage 12f: Hubris's card, on Pride's turn, to beat Player 4's last 50
		h.sins = ["pride", "lust", "wrath", "gluttony"]
		h.new_match(h.sins.duplicate(), false)
		h.view = "handover"
		for i in seats:
			Rules.add_points(h.s, i, pts[i])
			h.s.seats[i].last_roll = rolls[i]
			h.s.seats[i].dice = 3
		h.s.round_number = 4
		h.s.turn_count = 12
		h.s.seats[3].last_score = 50
	if clip.begins_with("escape"):
		h.s.seats[0].purgatory = true
		h.s.seats[0].last_roll = [1, 2, 3]
	if reduce:
		h.set_reduce_setting(true)
	h._refresh()
	if h.safe_bars != null:
		h.safe_bars.visible = false
	tap("ready")
	await hold(0.9)
	if clip == "hubris":   # Stage 12f: armed, its card up with its own buttons; Roll with Hubris on the card rolls
		tap("hubris")
		await hold(2.4)
	roll_frame = Engine.get_process_frames()
	tap("roll")
	var wait: float = h.reveal_at
	await hold(1.6 + wait)
	var last: int = lands[0 if lands.is_empty() else lands.size() - 1] if not lands.is_empty() else -1
	print("motion_clips: embers=%s (%d embers, flare %.2f, glow %.2f)" % [embers, h.EMBER_COUNT, h.FLARE_SIZE, h.FLARE_GLOW])
	print("motion_clips: clip=%s: %d dice, roll tapped at clip frame %d, the score waits %.3f s (%.1f frames), the last die met the felt at clip frame %d (%d frames after the tap), %d dice" % [clip, faces.size(), roll_frame, wait, wait * 30.0, last, last - roll_frame, lands.size()])
	if clip == "pot":
		# the fed die goes into the pot's dish; since 11d1c no die is bought on a Feast turn, so the die out of the pot
		# (a buy) is clip=turn's (Stage 11e: the buy after the Feast here did nothing)
		tap("feast")
		await hold(0.6)
		tap("confirm")
		await hold(1.8)
	if clip == "strike":
		tap("strike")
		await hold(0.6)
		tap("target1")
		await hold(0.6)
		tap("choose_die")
		await hold(1.8)
	if clip == "target":
		tap("strike")
		await hold(1.4)
		tap("back")   # Cancel, on the card (Stage 12f)
		await hold(0.8)
		tap("strike")
		await hold(1.4)
		tap("pick1")
		await hold(0.8)
		tap("choose_die")
		await hold(1.8)
	if clip == "choice":   # Stage 12f: Strike, PICK on Player 2's row, the band card's choice, Lend a die
		tap("strike")
		await hold(1.4)
		tap("pick1")
		await hold(2.4)
		tap("choose_die")
		await hold(1.8)
	if clip == "turn":
		tap("buy")
		await hold(1.2)
		tap("strike")
		await hold(1.0)
		tap("pick1")
		await hold(1.0)
		tap("choose_die")
		await hold(1.6)
		tap("pass")
		await hold(1.2)
	if clip == "quiet":
		for k in ["feast", "back", "feast", "confirm"]:
			tap(k)
			await hold(1.0)
		await hold(0.6)
	if clip == "bust":
		await hold(0.6)
	if clip == "win" or clip.begins_with("draw"):
		if h.btn.has("settle") and is_instance_valid(h.btn.settle) and not h.btn.settle.disabled:
			tap("settle")
			await hold(0.6)
		tap("pass")
		await hold(4.5)
	if clip == "pass":
		# Stage 9: the turn passes from seat to seat (End turn, the pass page, I'm Player n), each new seat's window moving
		for k in 3:
			if h.btn.has("settle") and is_instance_valid(h.btn.settle) and not h.btn.settle.disabled:
				tap("settle")
				await hold(0.6)
			tap("pass")
			await hold(1.2)
			tap("ready")
			await hold(2.5)
			tap("roll")
			await hold(h.reveal_at + 1.4)
	if clip == "fall" or clip.begins_with("escape"):
		# Stage 9: the tail follows his laugh, hold and recede (1.95 s together in Stage 8b, 1.8 s tail then)
		await hold(1.8 + maxf(0.0, h.MASTER_LAUGH_S + h.MASTER_HOLD_S + h.MASTER_SINK_S - 1.95))
	quit(0)


## Stage 8i: frames=<dir>: the view's frame and the pot's number's rect (its ink hidden with potlabel=0).
func _process(_delta: float) -> bool:
	if frames_dir == "" or h == null or not is_instance_valid(h):
		return false
	if h.pot_label != null and is_instance_valid(h.pot_label):
		if hide_pot:
			h.pot_label.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		var r: Rect2 = h.pot_label.get_global_rect()
		label_log.append("%d %.1f %.1f %.1f %.1f" % [shot, r.position.x, r.position.y, r.size.x, r.size.y])
	_log_words()
	vp.get_texture().get_image().save_png("%s/%03d.png" % [frames_dir, shot])
	shot += 1
	return false


func _finalize() -> void:
	if frames_dir != "":
		var f := FileAccess.open(frames_dir + "/pot_label.txt", FileAccess.WRITE)
		f.store_string("
".join(label_log) + "
")
		var g := FileAccess.open(frames_dir + "/labels.txt", FileAccess.WRITE)
		g.store_string("
".join(words_log) + "
")


## Stage 8b: the table's words and the Master this frame (labels.txt), each hidden with inks=0.
func _log_words() -> void:
	var words := {"banner": h.banner, "score": h.score_label, "line": h.text, "hint": h.title}
	if h.master_rise != null and is_instance_valid(h.master_rise):
		for n in h.master_rise.hides:
			if n != null and is_instance_valid(n) and n != h.score_label and n != h.text:
				words["name"] = n
	for k in words:
		var n = words[k]
		if n == null or not is_instance_valid(n) or not n.is_visible_in_tree() and not hide_inks:
			continue
		if hide_inks:
			n.visible = false
		var r: Rect2 = n.get_global_rect()
		var a: float = n.modulate.a * n.self_modulate.a
		words_log.append("%d %s %.1f %.1f %.1f %.1f %.3f" % [shot, k, r.position.x, r.position.y, r.size.x, r.size.y, a])
	if h.master_rise != null and is_instance_valid(h.master_rise):
		var m = h.master_rise
		var c: Rect2 = m.covered()
		var g: Transform2D = m.get_global_transform()
		var gr := Rect2(g * c.position, c.size * g.get_scale())
		words_log.append("%d master %.1f %.1f %.1f %.1f %.3f" % [shot, gr.position.x, gr.position.y, gr.size.x, gr.size.y, m.fade * m.rise])


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("motion_clips: no button " + key)


func hold(seconds: float) -> void:
	for i in int(round(seconds * 30.0)):
		await process_frame

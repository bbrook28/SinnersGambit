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
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


## Stage 8f's Embers values (the table screen's defaults until Stage 8h made them stronger).
const EMBERS_8F := {"EMBER_COUNT": 9, "SMOKE_PUFFS": 4, "SMOKE_RISE": 0.55, "FLARE_SIZE": 1.3, "EMBER_SPREAD": 0.45, "EMBER_SIZE": 0.04, "FLARE_GLOW": 0.5}

var h
var vp: SubViewport
var frames_dir := ""
var hide_pot := false
var shot := 0
var label_log: Array = []
var device := "iphone"   # Stage 8i: device=iphone_max draws the Max's insets (its shape is the iPhone's within a pixel here)
var seats := 4   # Stage 8i: seats=3 plays the clip at 3 players (the first three Sins)
var sets := {}   # Stage 8i: KEY=value args set the table screen's exported values (POT_DIE_LIGHT=0.4, say)
var roll_frame := -1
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
		if a == "potlabel=0":
			hide_pot = true
		if a.contains("=") and a.left(1) == a.left(1).to_upper() and a.left(1) != a.left(1).to_lower():
			sets[a.get_slice("=", 0)] = float(a.get_slice("=", 1))
	var faces: Array = {"roll": [6, 4, 2, 5, 1], "pot": [6, 4, 5], "strike": [6, 5, 4], "bust": [1, 2, 3]}.get(clip, [])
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
	h.sins = ["wrath", "gluttony", "lust", "pride"] if clip == "strike" else ["gluttony", "lust", "wrath", "pride"]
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
	var pts := [830, 630, 610, 640] if clip == "strike" else [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in seats:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = 3
	h.s.seats[0].dice = faces.size()
	h.s.round_number = 4
	h.s.turn_count = 12
	h._refresh()
	if h.safe_bars != null:
		h.safe_bars.visible = false
	tap("ready")
	await hold(0.9)
	roll_frame = Engine.get_process_frames()
	tap("roll")
	var wait: float = h.reveal_at
	await hold(1.6 + wait)
	var last: int = lands[0 if lands.is_empty() else lands.size() - 1] if not lands.is_empty() else -1
	print("motion_clips: embers=%s (%d embers, flare %.2f, glow %.2f)" % [embers, h.EMBER_COUNT, h.FLARE_SIZE, h.FLARE_GLOW])
	print("motion_clips: clip=%s: %d dice, roll tapped at clip frame %d, the score waits %.3f s (%.1f frames), the last die met the felt at clip frame %d (%d frames after the tap), %d dice" % [clip, faces.size(), roll_frame, wait, wait * 30.0, last, last - roll_frame, lands.size()])
	if clip == "pot":
		tap("feast")
		await hold(0.6)
		tap("confirm")
		await hold(1.6)
		tap("buy")
		await hold(1.8)
	if clip == "strike":
		tap("strike")
		await hold(0.6)
		tap("target1")
		await hold(0.6)
		tap("choose_die")
		await hold(1.8)
	if clip == "bust":
		await hold(0.6)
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
	vp.get_texture().get_image().save_png("%s/%03d.png" % [frames_dir, shot])
	shot += 1
	return false


func _finalize() -> void:
	if frames_dir != "":
		var f := FileAccess.open(frames_dir + "/pot_label.txt", FileAccess.WRITE)
		f.store_string("
".join(label_log) + "
")


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("motion_clips: no button " + key)


func hold(seconds: float) -> void:
	for i in int(round(seconds * 30.0)):
		await process_frame

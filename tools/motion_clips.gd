## Stage 8's motion clips for Ben: a roll, a pot flight (Feast's die to the pot, then a bought die out of it) and a bust
## (Purgatory), on the 393 x 852 iPhone, recorded by Godot's movie writer at 30 frames a second (silent while the table
## screen's SOUND_ON is off, as in the build since Stage 8e).
##   godot --path . --fixed-fps 30 --write-movie build/main_screen/stage8e/clips/roll_today.avi --script res://tools/motion_clips.gd -- clip=roll take=today
##   (clip=roll, pot or bust; take=today, a or b: TAKES, Stage 8e), then for each:
##   ffmpeg -y -i roll.avi -vf crop=442:960:49:0 -c:v libx264 -pix_fmt yuv420p -crf 18 -c:a aac -b:a 160k roll.mp4
## The movie writer needs a window (not --headless): the screen's motion is on there as on a phone.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


## Stage 8e (Ben's card, "Too fast / light"): two takes of the roll's feel, set only through the table screen's exported
## Motion values, about 1.3x (a) and 1.6x (b) today's dice timings (ANIM_DIE, ANIM_DIE_STEP), each with a higher drop
## (DIE_LIFT, DIE_START_SCALE), a heavier landing (a deeper DIE_SQUASH) and a smaller, slower settle (DIE_TILT_BACK
## smaller; the settle is the part of ANIM_DIE after DIE_FALL_PART, so it is longer). today: the values in the game now.
const TAKES := {
	"today": {"ANIM_DIE": 0.34, "ANIM_DIE_STEP": 0.08, "DIE_LIFT": 0.55, "DIE_START_SCALE": 1.16, "DIE_TILT_BACK": 0.18, "DIE_SQUASH": Vector2(1.07, 0.91)},
	"a": {"ANIM_DIE": 0.442, "ANIM_DIE_STEP": 0.104, "DIE_LIFT": 0.75, "DIE_START_SCALE": 1.20, "DIE_TILT_BACK": 0.12, "DIE_SQUASH": Vector2(1.09, 0.88)},
	"b": {"ANIM_DIE": 0.544, "ANIM_DIE_STEP": 0.128, "DIE_LIFT": 0.95, "DIE_START_SCALE": 1.24, "DIE_TILT_BACK": 0.08, "DIE_SQUASH": Vector2(1.11, 0.86)},
}

var h
var roll_frame := -1
var lands: Array = []


func _initialize() -> void:
	var clip := "roll"
	var take := "today"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
		if a.begins_with("take="):
			take = a.substr(5)
	if not TAKES.has(take):
		push_error("motion_clips: take=today, a or b")
		quit(1)
		return
	var faces: Array = {"roll": [6, 4, 2, 5, 1], "pot": [6, 4, 5], "bust": [1, 2, 3]}.get(clip, [])
	if faces.is_empty():
		push_error("motion_clips: clip=roll, pot or bust")
		quit(1)
		return
	TableScreen.fake_device = "iphone"   # the iPhone's points and safe area (its red bars hidden below)
	# the project's window is 540 x 960 (its override wins over --resolution), a shorter shape than the iPhone's: the
	# screen is drawn in an iPhone-shaped view (884 x 1920 of the 1080 x 1920 viewport, 442 x 960 in the window), centered,
	# and the clip is cropped to it (ffmpeg crop=442:960:49:0)
	var box := SubViewportContainer.new()
	box.stretch = true
	box.position = Vector2((1080.0 - 884.0) / 2.0, 0.0)
	box.size = Vector2(884.0, 1920.0)
	root.add_child(box)
	var vp := SubViewport.new()
	vp.size = Vector2i(884, 1920)
	box.add_child(vp)
	h = TableScreen.new()
	h.rng = Faces.new(faces)
	h.sins = ["gluttony", "lust", "wrath", "pride"]
	for k in TAKES[take]:
		if not k in h:
			push_error("motion_clips: the table screen has no %s" % k)
			quit(1)
			return
		h.set(k, TAKES[take][k])
	# the frame of each landing, from the screen's own ask for its haptic (asked for with sound off too)
	h.fed.connect(func(sound: String, _ms: int, _db: float): if sound == "die_land" and roll_frame >= 0: lands.append(Engine.get_process_frames()))
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.size = Vector2(884.0, 1920.0)
	vp.add_child(h)
	await process_frame
	h.animate = true
	tap("deal")
	# round 4 of a match, as the tests' table (table_at): every seat has points and a last roll
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in 4:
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
	await hold(2.2 + wait - 0.66)   # today's five dice land in 0.66 s: a slower take gets the difference
	var last: int = lands[-1] if not lands.is_empty() else -1
	print("motion_clips: clip=%s take=%s: %d dice, roll tapped at clip frame %d, the score waits %.3f s (%.1f frames), the last landing at clip frame %d (%d frames after the tap), %d landings" % [clip, take, faces.size(), roll_frame, wait, wait * 30.0, last, last - roll_frame, lands.size()])
	if clip == "pot":
		tap("feast")
		await hold(0.6)
		tap("confirm")
		await hold(1.6)
		tap("buy")
		await hold(1.8)
	if clip == "bust":
		await hold(0.6)
	quit(0)


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("motion_clips: no button " + key)


func hold(seconds: float) -> void:
	for i in int(round(seconds * 30.0)):
		await process_frame

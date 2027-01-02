## Stage 11d3, part 2: evidence of the moments (the awakening, the hit, crossing 1000, FINAL ROUND opening a turn, free
## attacks, the escape) on a phone's own pixels (3 per point: the iPhone 1179 x 2556, the iPhone Max 1320 x 2868), drawn
## off screen at a fixed 30 frames a second, so the frames keep the game's own times.
##   godot --path . --fixed-fps 30 --script res://tools/moment_shots.gd -- moment=awaken device=iphone out=build/main_screen/stage11d3/moments/frames
## moment=awaken|hit|cross|final_open|free|escape; device=iphone|iphone_max. Stage 11d3c adds awaken_still (the awakening's
## card with motion off, one still) and hit_own (the hit on the turn player's own seat: a Spark of Rage out of turn on
## Player 2's 6, T 0 at the tap; no storyboard, so moment_strips.py skips it). Saves <out>/<moment>_<device>/NNN.png from
## the moment's start (frame 0 = T 0, as the 11c mocks count T) and t0.txt with the frame the moment started on.
## all=1 saves every frame (the clips), else only the frames at the mock's storyboard times (TIMES) and 0.1 s around them.
## Stage 12c: reduce=1 turns the phone's Reduce Motion on (TableScreen.fake_reduce); crossing 1000's T 0 is when the
## count has landed (rev_count_at), which Stage 12b's reveal moved.
## Needs a window (not --headless): the screen's motion is on there as on a phone. Then
##   python tools/moment_strips.py build/main_screen/stage11d3/moments
## puts each moment's frames under its 11c storyboard frames, and makes the clips.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

## The 11c storyboards' frame times (build/main_screen/stage11c/mockups/iphone/<moment>_tNNNN.png), seconds.
const TIMES := {"awaken": [0.0, 0.5, 1.1, 1.5, 2.5], "hit": [0.0, 0.25, 0.6, 1.0], "cross": [0.2, 0.6, 1.2, 2.4],
	"final_open": [0.1, 0.6, 1.3], "free": [0.25, 0.8], "escape": [0.0, 0.3, 0.6, 1.5],
	"awaken_still": [0.1], "hit_own": [0.0, 0.3, 0.5, 0.7, 1.0, 1.5]}


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


var h
var vp: SubViewport
var out := ""
var moment := "awaken"
var all := false
var frame := 0          # frames drawn since the tool started
var t0 := -1            # the frame the moment's T 0 is on
var wanted := {}        # frame numbers (from t0) to save


func _initialize() -> void:
	var device := "iphone"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("moment="):
			moment = a.substr(7)
		if a.begins_with("device="):
			device = a.substr(7)
		if a.begins_with("out="):
			out = a.substr(4)
		if a == "all=1":
			all = true
		if a == "reduce=1":
			TableScreen.fake_reduce = true   # Stage 12c: the phone's Reduce Motion on, from the first frame
	if not TIMES.has(moment) or out == "":
		push_error("moment_shots: moment=awaken|hit|cross|final_open|free|escape|awaken_still|hit_own out=<dir>")
		quit(1)
		return
	out = ProjectSettings.globalize_path("res://" + out) + "/%s_%s%s" % [moment, device, "_all" if all else ""]
	DirAccess.make_dir_recursive_absolute(out)
	for t in TIMES[moment]:
		for d in [-3, 0, 3]:
			wanted[int(round(t * 30.0)) + d] = true
	var dev: Dictionary = TableScreen.DEVICES[device]
	TableScreen.fake_device = device
	TableScreen.settings_path = "user://moment_shots_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	vp = SubViewport.new()
	vp.size = Vector2i(int(dev.w * 3.0), int(dev.h * 3.0))
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var faces: Array = {"awaken": [6, 6, 5], "hit": [6, 5, 4], "cross": [4, 5, 1], "final_open": [6, 6, 5], "free": [6, 6, 5], "escape": [5, 2, 6],
		"awaken_still": [6, 6, 5], "hit_own": [6, 5, 1, 2]}[moment]
	var awakens: bool = moment == "awaken" or moment == "awaken_still"
	TableScreen.rules_over = {} if awakens else {"abilities_round": 1}
	h = TableScreen.new()
	h.rng = Faces.new(faces)
	h.sins = ["gluttony", "pride", "wrath", "envy"] if moment == "hit" or moment == "escape" else ["wrath", "lust", "gluttony", "pride"]
	h.size = Vector2(vp.size)
	vp.add_child(h)
	await process_frame
	h.animate = moment != "awaken_still"   # Ben's card "Show the card (Rec.)": the card with motion off
	tap("deal")
	# the 11c mocks' table: Player 1 740, Player 2 830, Player 3 610, Player 4 640
	var pts := [740, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	for i in 4:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = 3
	h.s.round_number = 2 if awakens else 4
	h.s.turn_count = 4 if awakens else 12
	match moment:
		"cross":
			Rules.add_points(h.s, 0, 950 - 740)
		"final_open":
			Rules.add_points(h.s, 1, 1040 - 830)
		"free":
			Rules.add_points(h.s, 0, 400 - 740)
			Rules.add_points(h.s, 1, 700 - 830)
		"escape":
			h.s.seats[0].purgatory = true
			h.s.seats[0].last_roll = [1, 2, 3]
		"hit_own":
			h.s.turn = 1   # Player 2's turn: Wrath (Player 1) Sparks their 6 out of turn
			h.s.turn_count = 13
			h.s.seats[0].last_roll = [4, 2, 1]
			h.s.seats[2].last_roll = [1, 3, 4]   # no 5 or 6 but Player 2's: the Spark names that die and fires at once
			h.s.seats[3].last_roll = [2, 4, 4]
	h._refresh()
	if h.safe_bars != null:
		h.safe_bars.visible = false
	match moment:
		"awaken_still":
			t0 = frame + 1
			tap("ready")
			await hold(0.4)
		"hit_own":
			tap("ready")
			await hold(0.8)
			tap("roll")
			await hold(h.reveal_at + h.SCORE_COUNT + 0.4)
			if h.btn.has("settle"):
				tap("settle")   # Lust's turn: score the roll (no Whisper), then Wrath's Spark shows
				await hold(h.reveal_at + h.SCORE_COUNT + 0.4)
			t0 = frame + 1
			tap("spark_out")
			await hold(1.8)
		"awaken", "final_open":
			t0 = frame + 1
			tap("ready")
			await hold(3.4 if moment == "awaken" else 1.8)
			if moment == "awaken":
				tap("awaken_ok")
				await hold(0.6)
		"hit":
			tap("ready")
			await hold(0.5)
			tap("roll")
			await hold(h.reveal_at + h.SCORE_COUNT + 0.4)
			tap("bite")
			await hold(0.6)
			tap("target1")
			await hold(0.2)
			if h.btn.has("confirm"):
				tap("confirm")
			t0 = frame + 1
			await hold(1.6)
		"cross", "free", "escape":
			tap("ready")
			await hold(0.8)
			var at := frame + 1
			tap("roll")
			if moment == "cross":
				# Stage 12c: from when the count has landed (rev_count_at: the reveal's punch since Stage 12b)
				t0 = at + int(round(h.rev_count_at * 30.0))
				await hold(h.reveal_at + h.SCORE_COUNT + 3.0)
			elif moment == "free":
				t0 = at + int(round(h.reveal_at * 30.0))
				await hold(h.reveal_at + 1.4)
			else:
				t0 = at + int(round((h.escape_end - h.ESCAPE_S) * 30.0))
				await hold(h.escape_end + 0.4)
	var f := FileAccess.open(out + "/t0.txt", FileAccess.WRITE)
	f.store_string("%d\n%s\n" % [t0, h.title.text if h.title != null and is_instance_valid(h.title) else ""])
	f.close()
	print("moment_shots: %s on %s, t0 frame %d, %d frames, hint: %s" % [moment, device, t0, frame, h.title.text if h.title != null and is_instance_valid(h.title) else ""])
	quit(0)


func _process(_delta: float) -> bool:
	frame += 1
	if t0 >= 0 and frame >= t0:
		var k: int = frame - t0
		if all or wanted.has(k):
			var img: Image = vp.get_texture().get_image()
			if all:
				img.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_BILINEAR)
			img.save_png("%s/%03d.png" % [out, k])
	return false


func tap(key: String) -> void:
	if h.btn.has(key) and is_instance_valid(h.btn[key]) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("moment_shots: no button %s (on screen: %s)" % [key, ", ".join(h.btn.keys())])


func hold(seconds: float) -> void:
	for i in int(round(seconds * 30.0)):
		await process_frame

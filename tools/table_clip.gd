## A clip of the step 1 table with its transitions on, for Ben: one frame saved per engine frame, at a fixed 30 a second.
## godot --path . --resolution 1080x2340 --fixed-fps 30 --script res://tools/table_clip.gd   ->  build/table_clip/*.png
## then: ffmpeg -framerate 30 -i build/table_clip/%04d.png -vf scale=540:-2 -pix_fmt yuv420p build/table_clip.mp4
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")

var h
var n := 0
const DIR := "res://build/table_clip"


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/" + f))
	h = TableScreen.new()
	# P1 Wrath 4,5,1; P2 Lust 6,5,3 (scores as it is); P1's Spark on Lust's 6 rerolls it to 2
	h.rng = Faces.new([4, 5, 1,  6, 5, 3,  2])
	h.sins = ["wrath", "lust", "gluttony", "pride"]
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(h)
	h.animate = true
	await hold(1.0)
	tap("deal")
	await hold(0.8)
	tap("ready")
	await hold(0.8)
	tap("roll")
	await hold(1.0)
	tap("buy")
	await hold(1.0)
	tap("pass")
	await hold(0.8)
	tap("ready")
	await hold(0.6)
	tap("roll")
	await hold(0.8)
	tap("settle")
	await hold(1.0)
	tap("spark_out")
	await hold(0.8)
	tap("d1_0")
	await hold(1.4)
	tap("result_ok")   # 0.27.0: the result card after an ability
	await hold(0.8)
	tap("sin1")
	await hold(0.8)
	tap("close")
	await hold(0.6)
	print("frames ", n)
	quit(0)


func tap(key: String) -> void:
	if h.btn.has(key) and not h.btn[key].disabled:
		h.btn[key].pressed.emit()
	else:
		push_error("no button " + key)


## Saves every frame for this many seconds of game time.
func hold(seconds: float) -> void:
	for i in int(seconds * 30):
		await process_frame
		n += 1
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%04d.png" % [DIR, n]))

## Dice plan step 2 (docs/RECEIPTS.md "#61: dice plan steps 2-3 rewritten", "#62"): the Master's conjure-and-throw frames
## file is the grid ui/master_throw.gd says, and its hand table has one point per frame up to the release, each above the
## table's far edge (the table hides the hand there, so dice drawn at a hidden hand would float on the wood).
## godot --headless --path . --script res://tests/master_throw_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const Throw = preload("res://ui/master_throw.gd")
const Room = preload("res://ui/room.gd")


func _initialize() -> void:
	await run("master_throw_test", [
		test_grid_of_square_frames,
		test_hand_point_per_frame_to_release,
		test_hand_above_table_edge,
		test_release_time,
	])


## As ui/room.gd does for the bowing file: a THROW_GRID grid of square FILE_PX frames, none of them empty,
## and no side over the 8,192 px older iPhones can draw.
func test_grid_of_square_frames() -> void:
	var tex: Texture2D = load(Throw.THROW_ART)
	check("frames file loads (%s)" % Throw.THROW_ART, tex != null)
	if tex == null:
		return
	var want := Vector2(Throw.THROW_GRID) * Throw.FILE_PX
	check("file is %s (is %s)" % [str(want), str(tex.get_size())], tex.get_size() == want)
	check("no side over 8192 px", maxf(want.x, want.y) <= 8192.0)
	check("the grid holds the %d frames" % Throw.SOURCE_FRAMES.size(), Throw.SOURCE_FRAMES.size() <= Throw.THROW_GRID.x * Throw.THROW_GRID.y)
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	var empty := []
	for k in Throw.SOURCE_FRAMES.size():
		var cell := Rect2i(Vector2i(k % Throw.THROW_GRID.x, k / Throw.THROW_GRID.x) * int(Throw.FILE_PX), Vector2i(int(Throw.FILE_PX), int(Throw.FILE_PX)))
		if img.get_region(cell).is_invisible():
			empty.append(k)
	check("no empty frame (empty: %s)" % str(empty), empty.is_empty())


func test_hand_point_per_frame_to_release() -> void:
	check("RELEASE %d is a frame of the grid" % Throw.RELEASE, Throw.RELEASE >= 0 and Throw.RELEASE < Throw.SOURCE_FRAMES.size())
	check("HAND has %d points, one per frame to the release (%d)" % [Throw.HAND.size(), Throw.RELEASE + 1], Throw.HAND.size() == Throw.RELEASE + 1)
	var out := []
	for p in Throw.HAND:
		if not Rect2(0, 0, Throw.FRAME_PX, Throw.FRAME_PX).has_point(p):
			out.append(p)
	check("every hand point inside its frame (outside: %s)" % str(out), out.is_empty())


## The table's far edge in frame pixels, from the room's own layout (not a copied number): where the table_top slot
## starts, down the Master's square.
func test_hand_above_table_edge() -> void:
	var lay: Dictionary = Room.layout()
	var master := Rect2()
	var table_y := -1.0
	for sl in lay.slots:
		if sl.name == "master":
			master = sl.rect
		elif sl.name == "table_top":
			table_y = sl.rect.position.y
	check("room has the Master and the table", master.size.y > 0.0 and table_y >= 0.0)
	var row := (table_y - master.position.y) / master.size.y * Throw.FRAME_PX
	var low := []
	for i in Throw.HAND.size():
		if Throw.HAND[i].y >= row:
			low.append(i)
	check("every hand point above the table edge, row %.1f (below: %s)" % [row, str(low)], low.is_empty())


## The release about 0.6 s into his move at the bowing speed (Ben's card "About 1 s (Recommended)").
func test_release_time() -> void:
	var t: float = Throw.RELEASE / Room.BOW_FPS
	check("release at %.2f s, within 0.5-0.7 s" % t, t >= 0.5 and t <= 0.7)

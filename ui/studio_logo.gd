## The Polite Giant studio logo, played when the game opens (Ben, 2026-12-28: "Built in the game (Recommended)"): the words
## come in, the hat lands on the A, the Master's hands drag the logo under, and another hand takes the hat. All of it is
## pictures moved by a table, both in assets/logo/ and both made by tools/logo/bake.py: the motion is changed there.
## One clock runs it, so a test or a picture can stand it anywhere. Silent for now (Ben's card, 2026-12-28).
## With Reduce Motion on the finished logo fades in, holds and fades out ("Still logo, fades (Recommended)").
## ui/main.gd puts it over the menu, which waits until `finished`. Until then every touch and key stops here.
extends Control

signal finished   # sent once: the screen is black and the menu may start (or there was nothing to play)

const DIR := "res://assets/logo/"
const WIDE := 0.84          # the logo's width on an upright screen, as in the approved clip
const AIR := 0.12           # of the screen's height, kept clear over the highest thing that moves: a low screen draws the logo smaller
const STEP_MOST := 0.05     # s: a frame that comes late (the game is still loading) slows the logo down, it never skips part of it

const STILL_S := 1.8        # the still logo: all of it, and each of its two fades
const STILL_FADE_S := 0.3
const SKIP_S := 0.15        # a tap: how fast what is on the screen goes to black

var still := false          # Reduce Motion: set before it is added
var may_skip := false       # a tap ends it: set before it is added
var skip_at := -1.0         # the clock at that tap (-1: none)
var downs := 0              # presses not yet released (a phone's touch is two: the screen touch and the emulated mouse press)
var folder := DIR           # a test points it elsewhere
var clock := 0.0            # s
var fps := 60.0
var frames := 0             # 0: nothing to play
var bounds := Rect2()       # the finished logo, in its own units
var ground := 0.0           # the line the letters stand on; everything under it is black
var top := 0.0              # how high the action reaches, in the same units
var enter := {}             # "right", "top": where a piece's own edge is, and how far past the screen's edge it starts
var logo := {}              # how the whole logo moves
var pieces: Array[Dictionary] = []   # in the order they are drawn
var over := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	clip_contents = true
	resized.connect(queue_redraw)
	if not _read():
		frames = 0
		pieces.clear()


## The table and its pictures. False, with the reason in the log, if any of it is missing: the game goes on without the logo.
func _read() -> bool:
	var path := folder + "motion.json"
	var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not got is Dictionary or not got.has_all(["fps", "frames", "bounds", "ground", "top", "right", "above", "logo", "pieces"]):
		push_error("ui/studio_logo.gd: %s is missing or not a motion table; the studio logo is left out" % path)
		return false
	var t: Dictionary = got
	fps = t.fps
	frames = int(t.frames)
	bounds = Rect2(t.bounds[0], t.bounds[1], t.bounds[2] - t.bounds[0], t.bounds[3] - t.bounds[1])
	ground = t.ground
	top = t.top
	enter = {"right": Vector2(t.right.edge, t.right.spare), "top": Vector2(t.above.edge, t.above.spare)}
	logo = _moves(t.logo)
	for p: Dictionary in t.pieces:
		var tex := load(folder + str(p.file)) as Texture2D if ResourceLoader.exists(folder + str(p.file)) else null
		if tex == null:
			push_error("ui/studio_logo.gd: the picture %s is missing; the studio logo is left out" % (folder + str(p.file)))
			return false
		var one := _moves(p)
		one.merge({"name": p.name, "tex": tex, "rect": Rect2(p.rect[0], p.rect[1], p.rect[2], p.rect[3]), "on_logo": p.on_logo, "way": p.way})
		pieces.append(one)
	return true


func _moves(d: Dictionary) -> Dictionary:
	var at: Array[Transform2D] = []
	var ahead := PackedFloat32Array()
	for r: Array in d.rows:
		at.append(Transform2D(Vector2(r[0], r[2]), Vector2(r[1], r[3]), Vector2(r[4], r[5])))
		ahead.append(r[6] if r.size() > 6 else 0.0)
	return {"first": int(d.first), "at": at, "ahead": ahead}


func _process(delta: float) -> void:
	if over:
		return
	# a skip waits for its touch to be let go, so no part of that touch reaches the menu
	if (clock - skip_at >= SKIP_S and downs == 0) if skip_at >= 0.0 else clock >= length():
		over = true
		queue_redraw()
		finished.emit()
		return
	clock += minf(delta, STEP_MOST)
	queue_redraw()


## Every touch, mouse and key event ends here while the logo is up: this node is after the menu in the tree, so it is asked first.
func _input(ev: InputEvent) -> void:
	if over:
		return
	get_viewport().set_input_as_handled()
	if ev is InputEventMouseButton or ev is InputEventScreenTouch:
		downs = maxi(0, downs + (1 if ev.pressed else -1))
		if ev.pressed and may_skip and skip_at < 0.0:
			skip_at = clock


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		downs = 0   # the release may never come


## Seconds it takes when nobody taps.
func length() -> float:
	return 0.0 if frames == 0 else STILL_S if still else frames / fps


## Has all of it been shown? (Not when it was skipped, nor when it could not be read.)
func shown() -> bool:
	return over and frames > 0 and skip_at < 0.0


## The frame of the table now; the still logo is the one just before the hands come.
func _frame() -> float:
	return float(logo.first) - 1.0 if still else clock * fps


## How bright it is, 0 to 1.
func light() -> float:
	var v := 1.0
	if still:
		v = clampf(minf(clock, STILL_S - clock) / STILL_FADE_S, 0.0, 1.0)
	if skip_at >= 0.0:
		v *= clampf(1.0 - (clock - skip_at) / SKIP_S, 0.0, 1.0)
	return v


## Logo units to this screen: the finished logo in the middle.
func place() -> Transform2D:
	var mid := bounds.get_center()
	var k := minf(size.x * WIDE / bounds.size.x, size.y * (0.5 - AIR) / (mid.y - top))
	return Transform2D(Vector2(k, 0), Vector2(0, k), size / 2.0 - mid * k)


## Where a piece is on the screen at the clock, or null while it is not there.
func where(p: Dictionary) -> Variant:
	var f := _frame()
	var own: Variant = _at(p, f, p.on_logo)
	if own == null:
		return null
	var m: Transform2D = own[0]
	var to := place()
	if p.way != "":
		var e: Vector2 = enter[p.way]
		var off := to.affine_inverse() * (Vector2(size.x, 0) if p.way == "right" else Vector2.ZERO)   # the screen's edge, in logo units
		m.origin += Vector2(off.x - e.x + e.y, 0) * own[1] if p.way == "right" else Vector2(0, off.y - e.x - e.y) * own[1]
	if p.on_logo:
		var whole: Variant = _at(logo, f, true)
		if whole != null:
			m = whole[0] * m
	return to * m


## A row of the table, between two of its frames on a screen that shows more than the table's 60 a second.
func _at(d: Dictionary, f: float, stays: bool) -> Variant:
	var n: int = d.at.size()
	var i := floori(f + 0.0001) - int(d.first)
	if i < 0 or (i >= n and not stays):
		return null
	if i >= n - 1:
		return [d.at[n - 1], d.ahead[n - 1]]
	var u := clampf(f - float(i + int(d.first)), 0.0, 1.0)
	var a: Transform2D = d.at[i]
	var b: Transform2D = d.at[i + 1]
	return [Transform2D(a.x.lerp(b.x, u), a.y.lerp(b.y, u), a.origin.lerp(b.origin, u)), lerpf(d.ahead[i], d.ahead[i + 1], u)]


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
	var v := light()
	if over or clock >= length() or v <= 0.0:
		return
	for p in pieces:
		var m: Variant = where(p)
		if m != null:
			draw_set_transform_matrix(m)
			draw_texture_rect(p.tex, p.rect, false, Color(v, v, v))   # darker, not see-through: the pieces lie over each other
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var line := (place() * Vector2(0, ground)).y + 1.0
	draw_rect(Rect2(0, line, size.x, maxf(0.0, size.y - line)), Color.BLACK)

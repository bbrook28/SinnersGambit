extends Control
## How a match opens and ends (#156; Ben's cards "Windows take seats (Recommended)", "All take their seats" and "Build it
## (Recommended)", 2026-12-30), drawn over the page change (ui/table/page_change.gd) from one time, t. Its moments are
## the approved clips' seconds, played SLOW times longer (Ben, 2026-12-30: "a little fast"; card "Half slower"):
## - "windows": the chosen Sins' windows light up in the dark, then shrink into their places as the table fades up under them.
## - "pass": the same on a shared phone; they take their seats in the dark, then the pass page fades up.
## - "win": the others' portraits go dark one by one, and the winner's window grows from its place at the table into the
##   win page's.
## It draws copies: the pages under it are finished and never touched here, so it can stop at any moment.

signal old_gone     # the old page's picture is no longer needed
signal lights_up    # the new page may start its own opening

const Soft = preload("res://ui/soft_light.gd")
const Arch = preload("res://ui/table/pieces.gd")._Arch
const SLOW := 1.5
const LAST := {"windows": 1.66 * SLOW, "pass": 2.0 * SLOW, "win": 1.6 * SLOW}   # seconds since the tap
const EARLY_S := 0.25                # no tap skips it before this many seconds since the tap (Ben's card "Ignore them (Recommended)")
const BIG_EDGE := 3.5                # a window's lit edge, points: standing large, and in its place
const SEAT_EDGE := 2.0

var kind := ""
var since := 0.0                     # seconds since the tap
var t := 0.0                         # the scene's own time: since / SLOW
var pt := 1.0                        # viewport units a layout point
var ratio := 0.78                    # a window's width by its height
var sins: Array = []                 # by seat
var colors: Array = []
var seats: Array = []                # Rect2 by seat: its window at the table
var winner := -1
var home := Callable()               # "win": where the winner's window stands on the win page, as it is laid out now
var cover: ColorRect                 # the page change's dark
var wins: Array = []                 # the copies, by seat (null: none)
var _gone := false
var _lit := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in sins.size():
		if kind == "win" and i != winner:
			wins.append(null)
			continue
		var a := Arch.new()
		a.tex = load("res://assets/art/runtime/sins/%s_window.png" % sins[i])
		a.edge = colors[i]
		a.glow = true
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		a.modulate.a = 0.0
		add_child(a)
		wins.append(a)


## Draws the moment now. At LAST[kind] everything it stands for has happened, so skipping it is at(LAST[kind]).
func at(now: float) -> void:
	since = now
	t = now / SLOW
	match kind:
		"windows":
			_seats(1.1, 1.5, 1.33, 1.52, 1.66)
		"pass":
			_seats(1.6, 1.95, 1.75, 1.5, 1.75)
		"win":
			_win()
	queue_redraw()


func _k(a: float, b: float) -> float:
	return clampf((t - a) / (b - a), 0.0, 1.0)


func _ease(a: float, b: float) -> float:
	var x := _k(a, b)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


func _drop_old(from: float) -> void:
	if t >= from and not _gone:
		_gone = true
		old_gone.emit()


func _light(from: float) -> void:
	if t >= from and not _lit:
		_lit = true
		lights_up.emit()


func _put(a: Control, r: Rect2, edge: float) -> void:
	a.position = r.position
	a.size = r.size
	a.width = edge * pt
	a.queue_redraw()


func _between(a: Rect2, b: Rect2, u: float) -> Rect2:
	return Rect2(a.position.lerp(b.position, u), a.size.lerp(b.size, u))


## Where window i stands large: two by two upright, a row sideways.
func _big(i: int) -> Rect2:
	var n: int = wins.size()
	var cols: int = 2 if size.y > size.x else n
	var rows: int = ceili(n / float(cols))
	var gap: float = 22.0 * pt
	var h: float = minf((size.y * 0.80 - gap * (rows - 1)) / rows, ((size.x * 0.84 - gap * (cols - 1)) / cols) / ratio)
	var w: float = h * ratio
	var all := Vector2(w * cols + gap * (cols - 1), h * rows + gap * (rows - 1))
	@warning_ignore("integer_division")
	var cell := Vector2(i % cols, i / cols)
	return Rect2(size / 2.0 - all / 2.0 + cell * Vector2(w + gap, h + gap), Vector2(w, h))


## The windows light up, one just after the other, and shrink into their seats. The dark lifts from up to lit, the new page
## starts its opening at opens, the copies fade over the page from off to out.
func _seats(up: float, lit: float, opens: float, off: float, out: float) -> void:
	cover.modulate.a = _ease(0.0, 0.25) * (1.0 - _ease(up, lit))
	_drop_old(0.25)
	_light(opens)
	for i in wins.size():
		var on: float = _ease(0.2 + 0.04 * i, 0.5 + 0.04 * i)
		var u: float = _ease(0.72 + 0.05 * i, 1.2 + 0.05 * i)
		_put(wins[i], _between(_big(i).grow(-6.0 * pt * (1.0 - on)), seats[i], u), lerpf(BIG_EDGE, SEAT_EDGE, u))
		var v: float = on * (1.0 + 0.3 * sin(PI * _k(0.3, 0.8)))
		wins[i].modulate = Color(v, v, v, on * (1.0 - _ease(off, out)))


func _win() -> void:
	cover.modulate.a = _ease(0.45, 0.85) * (1.0 - _ease(1.05, 1.45))
	_drop_old(0.9)
	_put(wins[winner], _between(seats[winner], home.call(), _ease(0.7, 1.25)), SEAT_EDGE)
	wins[winner].modulate = Color(1, 1, 1, _ease(0.15, 0.4) * (1.0 - _ease(1.45, 1.6)))
	_light(1.42)


## Under the copies: their light on the dark, and the others' windows going dark on the old page.
func _draw() -> void:
	if kind != "win":
		for a in wins:
			Soft.glow(self, a.position + a.size / 2.0, a.size.y * 0.85, Color(a.edge, 0.34 * a.modulate.a * (1.0 - 0.75 * _ease(0.72, 1.3))))
		return
	var j := 0
	for i in seats.size():
		if i == winner:
			continue
		var c: float = _ease(0.05 + 0.15 * j, 0.25 + 0.15 * j) * (1.0 - _k(0.85, 0.9))
		j += 1
		if c > 0.0:
			draw_colored_polygon(_arch(seats[i]), Color(0.02, 0.015, 0.02, 0.84 * c))
	var w: Control = wins[winner]
	Soft.glow(self, w.position + w.size / 2.0, w.size.y * 0.85, Color(w.edge, 0.3 * w.modulate.a))


func _arch(r: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(r.position.x, r.end.y)])
	var c := r.position + Vector2(r.size.x, r.size.x) / 2.0
	for q in 33:
		out.append(c + Vector2.from_angle(PI + PI * q / 32.0) * r.size.x / 2.0)
	out.append(r.end)
	return out

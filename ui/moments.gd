## Stage 11d3: the drawn pieces of the moments (the awakening, the hit, crossing 1000, FINAL ROUND opening a turn, free
## attacks, the escape), as Stage 11c mocked them (build/main_screen/stage11c/mockups/src/mock.html, "SC.awaken" and the
## rest; the storyboards are build/main_screen/stage11c/mockups/storyboard_*_iphone.png). Drawn in code, no pictures.
## Each piece has one strength, a (0 to 1), which the table screen's tweens drive (on the game's own clock); a piece
## takes no taps. The words (gold leaf titles, lines) are the table screen's own labels; these are only the light.
## Preloaded as Moments by ui/table_screen.gd.
extends RefCounted

const Soft = preload("res://ui/soft_light.gd")   # #86: the soft light every glow and ember is drawn with


## A dark wash over the felt (the mock's rgba(30,8,10,a) rounded box over the table's inside), so a title reads.
class Wash extends Control:
	var col := Color(30.0 / 255.0, 8.0 / 255.0, 10.0 / 255.0)
	var most := 0.5        # its alpha at a = 1
	var radius := 12.0     # pixels
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if a <= 0.0:
			return
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(col, most * a)
		sb.set_corner_radius_all(int(radius))
		draw_style_box(sb, Rect2(Vector2.ZERO, size))


## A band of dark across the felt behind a title (the mock's linear gradient: clear, then most at 30% to 70%, then clear).
class Band extends Control:
	var col := Color(10.0 / 255.0, 4.0 / 255.0, 4.0 / 255.0)
	var most := 0.75
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if a <= 0.0:
			return
		var stops := [[0.0, 0.0], [0.3, 1.0], [0.7, 1.0], [1.0, 0.0]]
		var cols := PackedColorArray()
		var pts := PackedVector2Array()
		# drawn as horizontal strips: a vertical gradient in four stops
		for k in stops.size() - 1:
			var y0: float = size.y * stops[k][0]
			var y1: float = size.y * stops[k + 1][0]
			var c0 := Color(col, most * a * stops[k][1])
			var c1 := Color(col, most * a * stops[k + 1][1])
			pts = PackedVector2Array([Vector2(0, y0), Vector2(size.x, y0), Vector2(size.x, y1), Vector2(0, y1)])
			cols = PackedColorArray([c0, c0, c1, c1])
			draw_polygon(pts, cols)


## A soft round flare (the mock's flare(): a radial glow of warm light), added to what is under it.
class Flare extends Control:
	var col := Color(1.0, 0.78, 0.45)
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()
	static var _add: CanvasItemMaterial

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _add == null:
			_add = CanvasItemMaterial.new()
			_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = _add

	func _draw() -> void:
		if a <= 0.0:
			return
		var c: Vector2 = size / 2.0
		var r: float = minf(size.x, size.y) / 2.0
		Soft.glow(self, c, r, Color(col, a * 0.82))   # #86: one soft light, as much light in all as the 14 discs it replaces


## Embers drifting up in a band (the mock's sparks(x, y, n, spread, a, seed, rise)): n small gold dots spread across the
## node's width, each rising `rise` (pixels) over its own life and fading in and out; t runs 0 to 1 over the piece's time.
class Sparks extends Control:
	var count := 14
	var rise := 30.0
	var dot := 1.8          # pixels
	var seed := 1
	var col := Color(1.0, 0.84, 0.47)
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _h(i: int, k: int) -> float:
		var x: float = sin(float(seed * 131 + i * 17 + k * 7) * 12.9898) * 43758.5453
		return x - floorf(x)

	func _draw() -> void:
		if a <= 0.0:
			return
		for i in count:
			var ph: float = fmod(t + _h(i, 1), 1.0)
			var x: float = size.x * _h(i, 2)
			var y: float = size.y * (0.35 + 0.65 * _h(i, 3)) - rise * ph
			var r: float = dot * (0.6 + 0.8 * _h(i, 4))
			Soft.ember(self, Vector2(x, y), r, Color(col, a * sin(ph * PI)), Vector2(0.0, minf(rise * ph, r * 5.0)))


## The Master's smoke (Ben's card "Smoke behind him (Recommended)"): soft wisps along his foot, rising a little way and
## thinning out; drawn behind him, so it shows round his edges and never over his face. t runs 0 to 1 over its time.
class Smoke extends Control:
	const WISPS := 30
	var col := Color(0.72, 0.66, 0.60)
	var most := 0.62       # a wisp's strength at its thickest
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in WISPS:
			var t0: float = rng.randf() * 0.4
			var x: float = size.x * (0.1 + 0.8 * (i + rng.randf()) / WISPS)
			var big: float = size.y * (0.24 + 0.14 * rng.randf())
			var ph: float = rng.randf() * TAU
			var u: float = clampf((t - t0) / 0.6, 0.0, 1.0)
			if u <= 0.0 or u >= 1.0:
				continue
			var c := Vector2(x + sin(u * 3.0 + ph) * size.y * 0.06, size.y * (0.72 - 0.38 * u))
			Soft.wisp(self, c, big * (0.7 + 0.5 * u), sin(u * 2.5 + ph) * 0.5, Color(col, most * sin(PI * u)))


## A window's rim lit in a color (the hit's red: the mock's box-shadow of 2 px and a 14 px glow on the arch).
class RimGlow extends Control:
	var col := Color(1.0, 0.36, 0.34)
	var k := 1.0           # pixels a point
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _arch(inset: float) -> PackedVector2Array:
		var r: float = size.x / 2.0 - inset
		var c := Vector2(size.x / 2.0, size.x / 2.0)
		var pts := PackedVector2Array()
		pts.append(Vector2(inset, size.y - inset))
		for n in 33:
			var ang: float = PI + PI * n / 32.0
			pts.append(c + Vector2(cos(ang), sin(ang)) * r)
		pts.append(Vector2(size.x - inset, size.y - inset))
		pts.append(pts[0])
		return pts

	func _draw() -> void:
		if a <= 0.0:
			return
		draw_polyline(_arch(0.0), Color(col, a), 2.0 * k, true)
		# #86: thin outlines close together, fading smoothly to nothing at the reach the four bands had (12.5 points)
		var step := 0.75
		for n in int(ceil(12.5 / step)):
			var d: float = (n + 0.5) * step
			draw_polyline(_arch(-d * k), Color(col, 0.26 * a * Soft.soft_at(d / 12.5)), step * k * 1.15, true)


## A pill's glow (a plate's red, a token's gold): a soft rounded light around and over a rect, added to what is under it.
class PillGlow extends Control:
	var col := Color(1.0, 0.84, 0.47)
	var k := 1.0           # pixels a point
	var inner := 0.0       # the light over the pill itself, at a = 1 (the free token's inset glow)
	var reach := 10.0      # points of glow past the pill's edge
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()
	static var _add: CanvasItemMaterial

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _add == null:
			_add = CanvasItemMaterial.new()
			_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = _add

	func _draw() -> void:
		if a <= 0.0:
			return
		var g: float = reach * k
		var body := Rect2(Vector2(g, g), size - Vector2(2.0 * g, 2.0 * g))
		var whole := Rect2(Vector2.ZERO, size)   # #86: one soft light round the pill, from its edge out to the reach
		Soft.pill(self, whole, Color(col, a * 0.10), Soft.rim_tex(body.size.y / maxf(1.0, whole.size.y)))
		if inner > 0.0:
			var sb2 := StyleBoxFlat.new()
			sb2.bg_color = Color(col, a * inner * 0.25)
			sb2.set_corner_radius_all(int(body.size.y / 2.0))
			draw_style_box(sb2, body)

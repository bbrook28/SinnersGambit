extends RefCounted
## #86, soft and painterly (Ben's card): every glow, ember and smoke puff is drawn with one of these small pictures, made
## in code once, in place of flat discs. The light's strength at u (0 at its middle to 1 at its reach) is (1 - u*u)^1.5: as
## wide as the stacked discs it replaces, with no edge at the reach. Its users scale it to the discs' total light.
const SOFT_PX := 64
const EMBER_HALO := 2.4   # an ember's halo, in its radius
static var _soft: ImageTexture
static var _wisp: ImageTexture
static var _rims := {}


## Makes the pictures while the game loads (ui/table/shared.gd), so the first glow of a match has nothing to wait for.
static func warm_up() -> void:
	soft_tex()
	wisp_tex()

static func soft_at(u: float) -> float:
	var v: float = clampf(1.0 - u * u, 0.0, 1.0)
	return v * sqrt(v)


static func soft_tex() -> Texture2D:
	if _soft == null:
		_soft = _radial(func(u: float, _x: int, _y: int) -> float: return soft_at(u))
	return _soft


## A puff of smoke: the soft light's shape broken up by slow noise, so overlapping puffs read as wisps.
static func wisp_tex() -> Texture2D:
	if _wisp == null:
		var n := FastNoiseLite.new()
		n.seed = 7
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = 0.028
		n.fractal_octaves = 2
		_wisp = _radial(func(u: float, x: int, y: int) -> float: return soft_at(u) * clampf(0.6 + 0.9 * n.get_noise_2d(x, y), 0.0, 1.0))
	return _wisp


## A light round a shape's edge: nothing inside `inside` (a share of the reach), brightest at it, gone at the reach.
static func rim_tex(inside: float) -> Texture2D:
	var key: int = clampi(int(round(inside * 50.0)), 0, 49)
	if not _rims.has(key):
		var from: float = key / 50.0
		_rims[key] = _radial(func(u: float, _x: int, _y: int) -> float:
			return soft_at((u - from) / (1.0 - from)) * smoothstep(from - 0.03, from, u) if u > from - 0.03 else 0.0)
	return _rims[key]


static func _radial(f: Callable) -> ImageTexture:
	var img := Image.create(SOFT_PX, SOFT_PX, false, Image.FORMAT_RGBA8)
	var half: float = SOFT_PX / 2.0
	for y in SOFT_PX:
		for x in SOFT_PX:
			var u: float = Vector2(x + 0.5 - half, y + 0.5 - half).length() / (half - 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, f.call(u, x, y) if u < 1.0 else 0.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## A soft round light of this reach at c.
static func glow(on: CanvasItem, c: Vector2, reach: float, col: Color, tex: Texture2D = null) -> void:
	on.draw_texture_rect(tex if tex != null else soft_tex(), Rect2(c - Vector2(reach, reach), Vector2(reach, reach) * 2.0), false, col)


## A soft light in the shape of a pill filling r: the round light's two halves with its middle column drawn out between.
static func pill(on: CanvasItem, r: Rect2, col: Color, tex: Texture2D = null) -> void:
	var t: Texture2D = tex if tex != null else soft_tex()
	var cap: float = minf(r.size.y, r.size.x) / 2.0
	var h: float = SOFT_PX / 2.0
	on.draw_texture_rect_region(t, Rect2(r.position, Vector2(cap, r.size.y)), Rect2(0, 0, h, SOFT_PX), col)
	if r.size.x > cap * 2.0:
		on.draw_texture_rect_region(t, Rect2(r.position + Vector2(cap, 0), Vector2(r.size.x - cap * 2.0, r.size.y)), Rect2(h - 0.5, 0, 1, SOFT_PX), col)
	on.draw_texture_rect_region(t, Rect2(Vector2(r.end.x - cap, r.position.y), Vector2(cap, r.size.y)), Rect2(h, 0, h, SOFT_PX), col)


## A wisp of smoke at c: the puff drawn tall (1.4 its reach, 0.85 across) and leaning, so a row of them reads as a thread.
static func wisp(on: CanvasItem, c: Vector2, reach: float, lean: float, col: Color) -> void:
	on.draw_set_transform(c, lean, Vector2.ONE)
	var half := Vector2(reach * 0.85, reach * 1.4)
	on.draw_texture_rect(wisp_tex(), Rect2(-half, half * 2.0), false, col)
	on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## An ember: a bright small middle in a soft halo, with a faint tail (tail: from its middle back along its way, pixels).
static func ember(on: CanvasItem, c: Vector2, r: float, col: Color, tail := Vector2.ZERO) -> void:
	if tail.length() > r:
		on.draw_set_transform(c + tail * 0.5, tail.angle(), Vector2.ONE)
		var half := Vector2(tail.length() * 0.5 + r, r * 0.9)
		on.draw_texture_rect(soft_tex(), Rect2(-half, half * 2.0), false, Color(col, col.a * 0.3))
		on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	glow(on, c, r * EMBER_HALO, Color(col, col.a * 0.25))
	glow(on, c, r * 1.25, Color(col.lightened(0.12), col.a))


## Point i of a run of points that keep apart in three measures at once (0 to 1 each): the R3 sequence, each point moved
## a little by shake so no grid shows.
static func apart(i: int, n: int, from: float, shake: Vector3) -> Vector3:
	var g := Vector3(0.8191725134, 0.6710436067, 0.5497004779)
	var j: float = 0.35 / pow(float(maxi(1, n)), 1.0 / 3.0)
	var p: Vector3 = Vector3.ONE * from + g * float(i + 1) + (shake - Vector3.ONE * 0.5) * j
	return Vector3(fposmod(p.x, 1.0), fposmod(p.y, 1.0), fposmod(p.z, 1.0))


## Place i of n round a ring or along a line (0 to 1): each has its own stretch, and sits anywhere in its middle 60%.
static func lane(i: int, n: int, shake: float) -> float:
	return (i + 0.2 + 0.6 * shake) / float(maxi(1, n))

## The Polite Giant studio logo that opens the game (ui/studio_logo.gd, assets/logo/, made by tools/logo/bake.py): on every
## test device its pieces start outside the screen, the action fits, and it ends all black; it ends once, and at once when
## its files are missing; the export takes its motion table along.
extends SceneTree

const Logo = preload("res://ui/studio_logo.gd")
const TableScreen = preload("res://ui/table_screen.gd")

var _fails := 0


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func _initialize() -> void:
	var l = await _logo(Vector2(1080, 1920))
	check("the table and its 17 pieces are read", l.pieces.size() == 17 and l.frames > 300)
	_pictures(l)
	for dev in TableScreen.DEVICES:
		var d: Dictionary = TableScreen.DEVICES[dev]
		_fits(l, dev, Vector2(d.w, d.h))
	_turned(l)
	_ends(l)
	l.queue_free()
	await _missing()
	_export()
	quit(1 if _fails > 0 else 0)


func _logo(size: Vector2, folder := "") -> Control:
	var l := Logo.new()
	if folder != "":
		l.folder = folder
	l.size = size
	root.add_child(l)
	await process_frame
	l.set_process(false)   # the test moves the clock
	return l


## No picture is stretched, and each is made for being drawn smaller than it is.
func _pictures(l) -> void:
	var bad := []
	for p in l.pieces:
		var t: Vector2 = p.tex.get_size()
		if absf((p.rect.size.x / t.x) / (p.rect.size.y / t.y) - 1.0) > 0.01:
			bad.append("%s stretched" % p.name)
		if not FileAccess.get_file_as_string(p.tex.resource_path + ".import").contains("mipmaps/generate=true"):
			bad.append("%s without mipmaps" % p.name)
	check("no piece is stretched, all have mipmaps %s" % [bad], bad.is_empty())


func _box(l, p: Dictionary) -> Variant:
	var m: Variant = l.where(p)
	return null if m == null else m * Rect2(p.rect)


func _fits(l, dev: String, size: Vector2) -> void:
	l.size = size
	var scr := Rect2(Vector2.ZERO, size)
	var line: float = (l.place() * Vector2(0, l.ground)).y
	var bad := []
	for p in l.pieces:
		if p.way != "":
			l.clock = p.first / l.fps
			var ahead: float = p.ahead[0]
			p.ahead[0] = 1.0   # where its way in begins; the first frame drawn is already a step along it
			var b: Rect2 = _box(l, p)
			p.ahead[0] = ahead
			if b.intersects(scr) or ahead < 0.5:
				bad.append("%s starts on the screen" % p.name)
	var landed := int(l.logo.first)   # from here on nothing comes in from off screen
	for f in range(landed, l.frames):
		l.clock = f / l.fps
		for p in l.pieces:
			var b: Variant = _box(l, p)
			if b != null and b.position.y < line and (b.position.y < 0.0 or b.position.x < 0.0 or b.end.x > size.x):
				bad.append("%s off the screen at frame %d: %s" % [p.name, f, b])
	l.clock = landed / l.fps
	var still: Rect2 = l.place() * l.bounds
	if not still.get_center().is_equal_approx(size / 2.0) or still.size.x > size.x * 0.841:
		bad.append("the finished logo is %s" % still)
	l.clock = (l.frames - 1) / l.fps
	for p in l.pieces:
		var b: Variant = _box(l, p)
		if b != null and b.position.y < line:
			bad.append("%s still shows at the end" % p.name)
	check("%s: comes in from outside, fits, ends black %s" % [dev, bad.slice(0, 4)], bad.is_empty())


## The screen turned while it plays: the logo is in the middle of the new shape.
func _turned(l) -> void:
	l.clock = 1.6
	l.size = Vector2(2000, 1000)
	check("turned, it is placed again", (l.place() * l.bounds).get_center().is_equal_approx(Vector2(1000, 500)))


func _ends(l) -> void:
	var sent := [0]
	l.finished.connect(func(): sent[0] += 1)
	l.clock = 0.0
	l.over = false
	l._process(3.0)
	check("a late frame does not skip part of it", l.clock <= Logo.STEP_MOST)
	l.clock = 0.0
	var n := 0
	while not l.over and n < 2000:
		l._process(1.0 / 60.0)
		n += 1
	for i in 5:
		l._process(1.0 / 60.0)
	check("it ends once, after its %d frames (%d)" % [l.frames, n], sent[0] == 1 and absi(n - l.frames) <= 2)


## No table: an error in the log, and the game is not held up.
func _missing() -> void:
	print("(the next error is the test's own)")
	var l = await _logo(Vector2(1080, 1920), "res://assets/no_such_folder/")
	var sent := [0]
	l.over = false
	l.finished.connect(func(): sent[0] += 1)
	l._process(1.0 / 60.0)
	check("without its files it ends at once", sent[0] == 1 and l.pieces.is_empty())
	l.queue_free()


func _export() -> void:
	var c := ConfigFile.new()
	check("export_presets.cfg reads", c.load("res://export_presets.cfg") == OK)
	for s in c.get_sections():
		if c.has_section_key(s, "include_filter"):
			check("%s takes the motion table along" % c.get_value(s, "name"), str(c.get_value(s, "include_filter")).contains("assets/logo/*.json"))

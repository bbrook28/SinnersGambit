## The painted kit (ui/kit.gd, Stage 7b): every piece's picture loads; each kind of control wears its piece on setup,
## the pass page, the turn screen, the Menu, the confirm, How to play and the log; only the one control to press wears
## the gold frame, and it has the shine; the shine and the candlelight are held while still, headless or with Reduce
## Motion on, and move when they may; the candlelight's pool sits on each page's subject; words stay on the wood.
## godot --headless --path . --script res://tests/kit_test.gd
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Kit = preload("res://ui/kit.gd")
const Room = preload("res://ui/room.gd")

var _fails := 0
var h
var frame: Control


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func screen(device := "iphone", wide := 786) -> void:
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
	TableScreen.fake_device = device
	var d: Dictionary = TableScreen.DEVICES[device]
	var tall := int(round(wide * d.h / d.w))
	h = TableScreen.new()
	h.rng = RandomNumberGenerator.new()
	h.rng.seed = 1
	h.sins = []
	h.size = Vector2(wide, tall)
	frame = Control.new()
	frame.size = Vector2(wide, tall)
	root.add_child(frame)
	frame.add_child(h)
	await frames()


func frames(n := 3) -> void:
	for i in n:
		await process_frame


func can_tap(key: String) -> bool:
	return h.btn.has(key) and is_instance_valid(h.btn[key]) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled


func tap(key: String) -> void:
	if not can_tap(key):
		check("tap '%s' (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
		return
	h.btn[key].pressed.emit()
	await frames()


func piece(key: String) -> String:
	return str(h.btn[key].get_meta("piece", "")) if h.btn.has(key) and is_instance_valid(h.btn[key]) else "(no %s)" % key


## The visible buttons under a node that wear the gold frame.
func golds(n: Node) -> Array:
	var out := []
	for b in n.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and str(b.get_meta("piece", "")) == "frame_gold":
			out.append(b)
	return out


## Buttons with words of their own whose words are wider than the wood between the piece's ends.
func off_wood(n: Node) -> Array:
	var out := []
	for b in n.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.text == "" or not b.has_meta("piece"):
			continue
		var sb: StyleBox = b.get_theme_stylebox("normal")
		var room: float = b.size.x - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT)
		var w: float = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
		if w > room + 1.0:
			out.append("%s: %.0f in %.0f" % [b.text, w, room])
	return out


## Is the candlelight of the page filled last held at rest, with its pool's middle on the page's subject?
func light_on_subject(n: Node) -> String:
	var g = h.page_glow
	if g == null or not is_instance_valid(g) or not g.is_visible_in_tree():
		return "no light"
	if not g.held or g.is_processing() or g.flick() != 0.0:
		return "not held at rest"
	var sub: Control = null
	for c in n.find_children("*", "Control", true, false):
		if c.has_meta("subject") and c.is_visible_in_tree():
			sub = c
	if sub == null:
		return "no subject"
	var mid: Vector2 = h.global_position + (g.get_meta("spot") as Rect2).get_center() * h.pt_k
	if not sub.get_global_rect().has_point(mid):
		return "the pool's middle %s is not on the subject %s" % [str(mid), str(sub.get_global_rect())]
	return ""


func _initialize() -> void:
	TableScreen.still = true
	await test_pieces()
	var devices: Array = TableScreen.SUPPORTED.duplicate()
	if not devices.has("se"):
		devices.append("se")   # the smallest screen the shots are made on
	for device in devices:
		await test_pages(device)
	await test_shine()
	TableScreen.fake_device = ""
	print("kit_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func test_pieces() -> void:
	var missing := []
	for name in Kit.NAMES:
		var t: Texture2D = Kit.tex(name)
		if t == null or t.get_width() < 200:
			missing.append(name)
	check("every kit piece has its picture (%s)" % ", ".join(missing), missing.is_empty())
	var sb = Kit.style("pill_pewter")
	var slim = Kit.style("inset_wood", Color.WHITE, Vector2.ZERO, Color.RED, 1.0, 0.3)
	var pan = Kit.style("panel_pewter", Color.WHITE, Vector2.ZERO, null, 3.0)
	check("a piece is a StyleBox: a pill in three slices, a slim piece and the panel in nine", sb is StyleBox and sb.piece == "pill_pewter" and sb.panel_k == 0.0 and slim.slim == 0.3 and slim.rim != null and slim.rim_tone == Color.RED and pan.panel_k > 0.0)


func test_pages(device: String) -> void:
	await screen(device)
	var bad := []
	# setup
	if piece("pick") != "frame_gold" or piece("deal") != "pill_pewter" or piece("seats%d" % h.seats) != "pill_pewter" or not h.btn["seats%d" % h.seats].has_meta("lit") or h.btn["seats2" if h.seats != 2 else "seats3"].has_meta("lit"):
		bad.append("setup: Pick Sins %s, Deal %s, the chosen count %s" % [piece("pick"), piece("deal"), piece("seats%d" % h.seats)])
	if golds(h.howto).size() != 1:
		bad.append("setup: %d gold frames" % golds(h.howto).size())
	bad.append_array(off_wood(h.howto))
	for i in h.name_fields:
		if not (h.name_fields[i].get_theme_stylebox("normal") is Kit.Piece):
			bad.append("setup: a name field is not a kit piece")
	# the pass page
	await tap("deal")
	var why := light_on_subject(h.page)
	if piece("ready") != "frame_gold" or piece("menu") != "pill_pewter" or golds(h.page).size() != 1 or why != "":
		bad.append("pass: I'm Player n %s, Menu %s, %d gold frames, light: %s" % [piece("ready"), piece("menu"), golds(h.page).size(), why])
	bad.append_array(off_wood(h.page))
	# the turn screen
	await tap("ready")
	var sh = h.btn.roll.get_meta("shine", null)
	if piece("roll") != "frame_gold" or piece("menu") != "pill_pewter" or piece("buy") != "pill_pewter" or golds(h.page).size() != 1:
		bad.append("turn: the bottom button %s, Menu %s, Buy a die %s, %d gold frames" % [piece("roll"), piece("menu"), piece("buy"), golds(h.page).size()])
	if sh == null or not sh.held or sh.is_processing() or sh.at != -1.0 or sh.band != Room.SHINE_BAND or sh.every_s != Room.IDLE_S or sh.cross_s != Room.SHINE_S or sh.gain != Room.SHINE_LIGHT:
		bad.append("turn: the bottom button's shine is missing, not held with no band while still, or not at the room's numbers")
	for b in h.page.find_children("*", "Button", true, false):
		if b.has_meta("shine") and str(b.get_meta("piece", "")) != "frame_gold":
			bad.append("turn: a shine on %s" % str(b.get_meta("piece", "")))
	for b in h.token_row.get_children():
		if not (b.get_theme_stylebox("normal") is Kit.Piece):
			bad.append("turn: a token is not a kit piece")
	bad.append_array(off_wood(h.page))
	if h.board_glow == null or h.board_glow.get_meta("spot") != h.lay.table:
		bad.append("turn: the candlelight is not on the table")
	# the Menu, the confirm
	await tap("menu")
	var card: Control = h.btn.menu_log.get_parent().get_parent()
	if not (card.get_theme_stylebox("panel") is Kit.Piece) or card.get_meta("piece", "") != "panel_pewter" or piece("menu_restart") != "pill_pewter" or not golds(h.game_menu).is_empty():
		bad.append("menu: the card %s, Restart match %s, %d gold frames" % [str(card.get_meta("piece", "")), piece("menu_restart"), golds(h.game_menu).size()])
	bad.append_array(off_wood(h.game_menu))
	await tap("menu_restart")
	if piece("confirm_yes") != "pill_danger" or piece("confirm_no") != "pill_pewter" or not golds(h.confirm_card).is_empty():
		bad.append("confirm: the go-on button %s, Keep playing %s" % [piece("confirm_yes"), piece("confirm_no")])
	await tap("confirm_no")
	# How to play and the log: the candlelight on the card and on the list
	if not can_tap("menu_rules"):
		await tap("menu")
	await tap("menu_rules")
	why = light_on_subject(h.rules_page)
	if why != "" or piece("rules_done") != "frame_gold" or piece("rules_next") != "pill_pewter" or golds(h.rules_page).size() != 1:
		bad.append("how to play: light: %s, Done %s, Next %s" % [why, piece("rules_done"), piece("rules_next")])
	await tap("rules_done")
	if not can_tap("menu_log"):
		await tap("menu")
	await tap("menu_log")
	why = light_on_subject(h.log_card)
	if why != "" or piece("close_log") != "frame_gold" or piece("copy_log") != "pill_pewter":
		bad.append("log: light: %s, Close %s, Copy log %s" % [why, piece("close_log"), piece("copy_log")])
	bad.append_array(off_wood(h.log_card))
	await tap("close_log")
	check("kit at %s: setup, pass, turn, Menu, confirm, How to play and the log wear their pieces; one gold frame at most on each, with the shine held; words on the wood; the candlelight on each page's subject (%s)" % [device, " | ".join(bad.slice(0, 5))], bad.is_empty())


func test_shine() -> void:
	await screen("iphone")
	await tap("deal")
	await tap("ready")
	var sh = h.btn.roll.get_meta("shine", null)
	var ok: bool = sh != null
	if ok:
		# it moves on the engine's clock when it may, and has no band again when held
		sh.held = false
		sh._process(0.0)
		var t: float = Time.get_ticks_msec() / 1000.0
		ok = sh.is_processing() and absf(sh.at - sh.pos_at(t)) < 0.2
		ok = ok and sh.pos_at(0.0) == -Room.SHINE_BAND / 2.0 and sh.pos_at(Room.SHINE_S * 0.5) > 0.4 and sh.pos_at(Room.SHINE_S * 0.5) < 0.6 and sh.pos_at(Room.SHINE_S + 0.1) == -1.0 and sh.pos_at(Room.IDLE_S) == sh.pos_at(0.0)
		sh.held = true
		ok = ok and not sh.is_processing() and sh.at == -1.0
	check("the shine crosses the gold frame once every %.1f s in %.1f s on the engine's clock, and is gone while held" % [Room.IDLE_S, Room.SHINE_S], ok)
	# Reduce Motion, still and headless all hold the kit's motion and the candlelight
	var was_a: bool = h.animate
	var was_r: bool = h.reduce_motion
	h.animate = true
	h.reduce_motion = false
	var free: bool = not h.motion_held()
	h.reduce_motion = true
	var reduced: bool = h.motion_held()
	h.reduce_motion = false
	h.animate = false
	var still: bool = h.motion_held()
	h.animate = was_a
	h.reduce_motion = was_r
	check("the shine and the candlelight are held with Reduce Motion on, and while still or headless; else they move", free and reduced and still)
	# the contrast check's switch: the band put at a fixed place while held
	h.shine_still = 0.5
	h._refresh()
	await frames()
	sh = h.btn.roll.get_meta("shine", null)
	check("shine_still puts the band at a fixed place while held (the contrast check's brightest)", sh != null and sh.held and sh.at == 0.5)
	h.shine_still = -1.0

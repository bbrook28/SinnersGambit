## The helpers every table test file shares (Stage 11b split tests/table_test.gd into tests/table_*_test.gd so each file
## stays well under the iOS workflow's 600 s limit for one test file): a screen on scripted dice, taps as a player makes
## them, what the page shows, the game clock stepped by hand, and run(), which each file's _initialize calls with its
## tests in order. Not a test file itself (run_all.sh runs tests/*_test.gd).
## The checks drive the step 1 pass-and-play screen (ui/table_screen.gd) as taps would: every tap presses a button that
## is on screen. 0.28.0: the layout pass (docs/layout-ref): the checks read the new pieces (the Sin window, plates, dice,
## action buttons).
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")
const Kit = preload("res://ui/kit.gd")

var _fails := 0
var h
var frame: Control   # holds the screen when it is tested at a height other than 1920
const TALL := 2341    # the default screen: 1080 wide at the 393 x 852 iPhone's shape (Ben, 2026-11-29: the SE is out of the tests)


class Faces:
	var queue: Array = []
	var fracs: Array = []
	func _init(f: Array, r := []) -> void:
		queue = f.duplicate()
		fracs = r.duplicate()
	## A chance drawn (game/cpu.gd choice): the script's, then 0.99, so a computer player struck on 150 or more gives its points.
	func randf() -> float:
		return 0.99 if fracs.is_empty() else fracs.pop_front()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()   # past the script every die shows 4


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


## A fresh screen on scripted dice (or random ones, seeded).
## tall: a screen of another height, as a taller phone gives (the screen fills a 1080 x tall frame).
func screen(faces = null, seed_value := 1, card := false, sins := ["wrath", "pride", "gluttony", "envy"], tall := TALL, wide := 1080) -> void:
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
		frame = null
	h = TableScreen.new()
	if faces != null:
		h.rng = Faces.new(faces)
	else:
		h.rng = RandomNumberGenerator.new()
		h.rng.seed = seed_value
	h.sins = sins
	if TableScreen.fake_device != "" and TableScreen.DEVICES[TableScreen.fake_device].w >= TableScreen.DEVICES[TableScreen.fake_device].h and tall < 1920:
		# #80: sideways the project's stretch (1080 x 1920, expand) gives a canvas 1920 high, not 1080 wide: at 1080 wide
		# whole-pixel rounding made words taller than they are on the device
		wide = int(round(wide * 1920.0 / tall))
		tall = 1920
	h.size = Vector2(wide, tall)
	if tall == 1920 and not TableScreen.fake_safe and TableScreen.fake_device == "":
		root.add_child(h)
	else:
		frame = Control.new()
		frame.size = Vector2(wide, tall)
		root.add_child(frame)
		frame.add_child(h)
	# Session #39: held (held_frames), so the frame a test's first step or tap comes in began with the game's clock still
	# (session #37: the CPU's first step, made in a frame that began at time scale 1, ran ahead by that frame's real time)
	await held_frames(2)
	if not card:
		tap("deal")   # the How to play card, tested in test_howto: the Sins as dealt (the fixed ones here)


## Is this button on screen and able to be tapped?
func can_tap(key: String) -> bool:
	return h.btn.has(key) and is_instance_valid(h.btn[key]) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled


## Stage 13d2: a table of n seats, every one a person, before the first turn (setup's counts are of people since 13d2,
## always 4 seats; the 2- and 3-seat tables the rules still play are set here, as the tools set them).
func set_seats(n: int) -> void:
	h.seats = n
	h.new_match()


## FREE ATTACKS over the hint: the heads on the page now, shown or not.
func free_heads() -> Array:
	return h.page.find_children("*", "Label", true, false).filter(func(c): return c.has_meta("free_head") and not c.is_queued_for_deletion())


## Taps a button; a tap on one that is missing or switched off fails the test.
## 0.30.0: each ability's result line is kept in results (there is no result card to tap away).
func tap(key: String) -> void:
	lit()
	if not can_tap(key):
		check("tap ‘%s’ (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
		return
	h.btn[key].pressed.emit()
	if h.result_seq != seen_results:
		seen_results = h.result_seq
		results.append(h.last_result)


var seen_results := 0
var results: Array = []


## The buttons that can be tapped now, not counting Menu, Match log, the Sin windows and Spark of Rage on another's turn.
## Stage 10d: after tapping Wrath's Spark out of turn, the pick: none when the button named the die and Sparked it at
## once (seat i, the turn player, its one target), else a tap on seat i's window as before.
func spark_pick(i: int) -> void:
	if not h.act.is_empty():
		tap("target%d" % i)


## Stage 12f: is this button on a card that is up (the cards layer of the turn page)?
func _on_card(b: Control) -> bool:
	return b != null and is_instance_valid(b) and h.card_layer != null and is_instance_valid(h.card_layer) and h.card_layer.is_ancestor_of(b)


## Stage 10d: what the target card's row for seat i says ("" with no card or no row).
func row_words(i: int) -> String:
	for r in h.target_rows:
		if int(r.seat) == i:
			return str(r.words)
	return ""


func acts() -> int:
	var n := 0
	for k in h.btn:
		if k != "menu" and k != "log" and k != "notes" and k != "settings" and k != "ledger_open" and not k.begins_with("sin") and not k.begins_with("spark_out") and can_tap(k):
			n += 1
	return n


## Ready, roll (Lust scores without swapping) and pass, for the player whose turn it is; n times.
func turns(n := 1) -> void:
	for i in n:
		tap("ready")
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")


## Gives a seat points as the rules would and redraws.
## After the turn player's roll, as if they had had them before it: the line under the score stays a true sum.
func give(seat: int, points: int) -> void:
	var had: int = h.s.seats[seat].points
	Rules.add_points(h.s, seat, points)
	if seat == h.s.turn and (h.s.phase == Rules.GAMBIT or h.s.phase == Rules.END):
		h.roll_before += h.s.seats[seat].points - had
		h.roll_after += h.s.seats[seat].points - had
	h._refresh()


## Every word on the page now (cards over it not counted).
func shown() -> String:
	return " ".join(_seen(h.view_root))


## The words of visible labels under a node.
func _seen(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is CanvasItem and not c.visible:
			continue
		if c is Label and c.text != "":
			out.append(c.text)
		elif c is Button and c.text != "":
			out.append(c.text)
		out.append_array(_seen(c))
	return out


## The pass-the-phone page is up, for this player.
func pass_to(n: int) -> bool:
	return can_tap("ready") and shown().contains("Pass the %s to" % h.device_word()) and h.pass_name.text == "Player %d" % n


## A seat's Sin, from its window.
func sin_of(i: int) -> String:
	if h.btn.has("sin%d" % i):
		return str(h.btn["sin%d" % i].get_meta("sin")).capitalize()
	return str(h.s.seats[i].sin).capitalize() if h.view == "handover" and h.pass_name != null and h.pass_name.text == h.seat_name(i) else ""   # the pass page shows that player's art


## The words shown for a seat: its tile, or the active panel.
func seat_text(i: int) -> String:
	return " ".join(_seen(h.panels[i].node)) if h.panels[i].node.is_visible_in_tree() else ""


## What a button says: an action button's name and line.
func words(key: String) -> String:
	return h.words_of(key)


## The turn player's score as their plate shows it (TOTAL left the score bar, 2027-01-02).
func own_points() -> String:
	return h.panels[h.s.turn].points.text


## How far the › beside THIS TURN is from where it belongs for the number shown now, pixels (0 with no ›).
func arrow_off() -> float:
	var a = h.more_arrow
	if a == null or not is_instance_valid(a):
		return 0.0
	return absf(a.get_global_rect().position.x - h.score_bar.get_global_rect().get_center().x - h._number_w(h.score_label.text) / 2.0 - h.BAR_ARROW_AT * h.pt_k)


## The gold line under the active player's score.
func gold() -> String:
	return " ".join(_seen(h.panels[h.s.turn].node))


## The score ledger's words in order ("Roll +90 Buy a die −50 TOTAL 40"); "" when the board shows no total (before the
## roll, in Purgatory). Since Stage 11d2 the rows are in the ledger card only, so this reads the rows the card is filled
## from (h.ledger), the Roll row's note after it. Stage 12g: the board shows a total with a ledger when the score bar's
## number has its › (the 11d2 pill until then).
func ledger_text() -> String:
	if h.more_box == null or not is_instance_valid(h.more_box) or not h.more_box.is_visible_in_tree():
		return ""
	if h.more_box.get_children().filter(func(c): return c.has_meta("more_arrow")).is_empty():
		return ""
	var lg: Dictionary = h.ledger(h.s.turn)
	var out := []
	for r in lg.rows:
		out.append("%s %s" % [r[0], h._signed_line(int(r[1]))])
		if out.size() == 1 and str(lg.note) != "":
			out.append(str(lg.note).replace(" · ", " "))
	out.append("TOTAL %d" % int(lg.total))
	return " ".join(out)


## Every visible piece of the page inside the screen, no label cut off, every button 44 points or more each way.
func layout_problems() -> Array:
	var out := []
	var scr := Rect2(h.global_position, h.size)   # the safe area: the screen less its insets (none but with fake_safe)
	# every page is in layout points (layout v2); 44 of the device's own where the match is drawn larger than they are, for a
	# card over it has its own size (an iPad held sideways, 2026-12-29)
	var min_btn: float = minf(h.pt(44), 44.0 * h.real_k) - 1.0
	_walk(h, scr, min_btn, out)
	return out


func _walk(n: Node, scr: Rect2, min_btn: float, out: Array) -> void:
	for c in n.get_children():
		if c is CanvasLayer:   # fake_safe's red bars
			continue
		if not (c is Control) or not c.is_visible_in_tree():
			continue
		var r: Rect2 = c.get_global_rect()
		if c is ScrollContainer:   # what scrolls is clipped to it: the box itself must be on screen, not its contents
			if not scr.grow(1.0).encloses(r):
				out.append("%s off screen %s" % [_name(c), str(r)])
			continue
		if c.has_meta("bleed"):   # a background or dimmer: it reaches the screen's edges on purpose
			continue
		if c.get_parent() is Control and c.get_parent().clip_contents and r.size.y > 0 and not c.get_parent().get_global_rect().grow(1.0).encloses(r):
			out.append("%s clipped by its fixed box (%s in %s)" % [_name(c), str(r), str(c.get_parent().get_global_rect())])
		# Stage 12i: a sheet that stands on the safe bottom and reaches the screen's foot on purpose (meta to_foot): only its
		# top and sides must be on screen
		var on_screen: bool = scr.grow(1.0).encloses(r) or (c.has_meta("to_foot") and scr.grow(1.0).encloses(Rect2(r.position, Vector2(r.size.x, minf(r.size.y, scr.end.y - r.position.y)))))
		if r.size.x > 0 and r.size.y > 0 and not on_screen:
			out.append("%s off screen %s" % [_name(c), str(r)])
		if c.has_meta("badge_box") and not c.get_parent().get_global_rect().grow(0.5).encloses(r):
			out.append("badge ‘%s’ wider than its window (%s in %s)" % [c.get_meta("badge"), str(r), str(c.get_parent().get_global_rect())])
		if c is Label and c.has_meta("badge_text") and c.get_line_count() > 2:
			out.append("badge ‘%s’ on %d lines" % [c.text, c.get_line_count()])
		if c is Label and c.text != "":
			var need: Vector2 = c.get_minimum_size()
			var font: Font = c.get_theme_font("font")
			var fs: int = c.get_theme_font_size("font_size")
			if c.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var w: float = 0.0
				for line in c.text.split("\n"):
					w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
				if w > r.size.x + 2.0:
					out.append("%s cut off (%d > %d)" % [_name(c), int(w), int(r.size.x)])
			elif need.y > r.size.y + 2.0:
				out.append("%s cut off below (%d > %d)" % [_name(c), int(need.y), int(r.size.y)])
		if c is Button and c.get_parent() is Control and (r.size.y < min_btn or r.size.x < min_btn) and not c.get_parent() is ScrollContainer:
			out.append("%s only %d x %d (%d)" % [_name(c), int(r.size.x), int(r.size.y), int(min_btn)])
		_walk(c, scr, min_btn, out)


func _name(c: Control) -> String:
	if c is Button and c.has_meta("key"):
		return "button %s" % c.get_meta("key")
	if c is Label:
		return "‘%s’" % c.text.left(30)
	return c.get_class()


var probs := {}


## Records what is wrong with the layout now under this name.
func at(name: String) -> void:
	await frames()
	var p := layout_problems()
	if not p.is_empty():
		probs[name] = p
	if shots_dir != "":
		pass



var shots_dir := ""


## The nodes under n carrying this meta.
func _metas(n: Node, key: String) -> Array:
	var out := []
	for c in n.get_children():
		if c.has_meta(key):
			out.append(c)
		out.append_array(_metas(c, key))
	return out


## The test's window as large as the screen it plays: a viewport drops a tap outside itself, and the headless window is
## shorter than a phone's page, whose bottom row (the Menu too, since 2026-12-29) lies under its foot.
func _window_holds(at: Vector2) -> void:
	if not root.get_visible_rect().has_point(at) and h != null and is_instance_valid(h):
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED   # else the window's own scale makes it another size
		root.size = Vector2i(h.get_global_rect().end.ceil())


## A touch going down or coming up, and a finger's move while it is down, at a place on screen: through the viewport,
## so the button under it gets it as on a phone.
func touch(at: Vector2, down: bool) -> void:
	_window_holds(at)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e, true)


func slide(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = at
	e.global_position = at
	root.push_input(e, true)


## The pressed look of one of the main menu's four tappable things, read from what is drawn: [light, scale, dip in
## points]. Its painted piece in the room (the light is its material's, by the headroom rule, never its modulate). Play:
## each die's picture must be as bright and as small (else -1s). A link: its rule and ornament must move with the word
## (they share what is moved) and be as much brighter.
func press_seen(key: String) -> Array:
	var room = h.room
	var lt: Dictionary = room.letters[{"play": "ui_play_label", "main_rules": "ui_how_to_play_label", "last_log": "ui_last_match_label", "settings": "ui_settings_label"}[key]]
	var out := [float(lt.mat.get_shader_parameter("light")), lt.look.scale.x, lt.look.position.y]
	if lt.pic.modulate != Color.WHITE or absf(lt.look.scale.y - out[1]) > 0.0001:
		return [-1.0, -1.0, -1.0]
	if key == "play":
		# Stage 11b (Ben's card "Separate them (Rec.)"): only the word and its gold frame are pressed; the dice stay at rest
		if not dice_at_rest() or lt.look.get_node_or_null("frame") == null:
			return [-1.0, -1.0, -1.0]
		return out
	if lt.rule.get_parent() != lt.look or absf(lt.rule.modulate.r - h.Room.RULE_TINT * out[0]) > 0.0001 or lt.rule.modulate.r > 1.0:
		return [-1.0, -1.0, -1.0]
	return out


## Is every die exactly at rest: its picture at its slot's rect and turn, its own size and light, its shadow under it?
func dice_at_rest() -> bool:
	var room = h.room
	for nm in room.dice_pics:
		var pic: Control = room.dice_pics[nm]
		var shade: Control = room.nodes[nm].get_child(0)
		if pic.position != Vector2.ZERO or pic.rotation != 0.0 or pic.scale != Vector2.ONE or pic.modulate != Color.WHITE or pic.material.get_shader_parameter("light") != 1.0:
			return false
		if shade.position != Vector2(shade.get_meta("rest")) or shade.scale != Vector2.ONE or shade.modulate.a != 1.0:
			return false
	return true


## Every die where it rests (place, turn, size, its shadow's place and size), whatever its light: the dice never move on
## the menu before Play (Stage 11a), only come out of the dark in the entrance.
func dice_placed() -> bool:
	var room = h.room
	for nm in room.dice_pics:
		var pic: Control = room.dice_pics[nm]
		var shade: Control = room.nodes[nm].get_child(0)
		if pic.position != Vector2.ZERO or pic.rotation != 0.0 or pic.scale != Vector2.ONE or pic.modulate != Color.WHITE:
			return false
		if shade.position != Vector2(shade.get_meta("rest")) or shade.scale != Vector2.ONE:
			return false
	return true


## Each die's light and its shadow's strength now (both 1 at rest; the entrance brings them up from 0 with the pool).
func dice_up() -> Array:
	var out := []
	for nm in h.room.dice_pics:
		out.append([float(h.room.dice_pics[nm].material.get_shader_parameter("light")), h.room.nodes[nm].get_child(0).modulate.a])
	return out


## Where a die's picture is now (its center), in the room's points: on the table, so before the camera's push-in.
func die_drawn(nm: String) -> Vector2:
	var pic: Control = h.room.dice_pics[nm]
	return (h.room.rigs[nm].get_global_transform().affine_inverse() * pic.get_global_transform()) * pic.pivot_offset


## A color's relative luminance (WCAG 2).
func _rel_lum(c: Color) -> float:
	var out := 0.0
	var k := [0.2126, 0.7152, 0.0722]
	var v := [c.r, c.g, c.b]
	for i in 3:
		out += k[i] * (v[i] / 12.92 if v[i] <= 0.04045 else pow((v[i] + 0.055) / 1.055, 2.4))
	return out


## Every Label's words under a node.
func _texts(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label:
			out.append(c.text)
		out.append_array(_texts(c))
	return out


## The words on screen without the breaks a narrow column puts in them (pages.gd _wrap_even).
func _said(n: Node) -> Array:
	return _texts(n).map(func(t): return t.replace("\n", " "))


## The log's lines as they are on screen, top first.
func log_shown() -> Array:
	var out := []
	for c in h.log_list.get_children():
		out.append(c.get_meta("line", ""))   # Stage 12j: each move is a framed card; its line as the copy writes it
	return out


## A match with one move logged, then the Menu: returns the logged line.
func _one_move() -> String:
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	return h.log.lines()[0]


## The words of one Sin's rules sheet in the picker (picker v2: the Sin shown, then Rules).
func entry(sin: String) -> String:
	h._on_pick(sin)
	tap("pick_rules")
	var w: String = h.sin_words
	tap("pick_rules_close")
	return w


## The match log. Stage 12h: no longer in the in-match Menu, and no tap reaches it mid-match until 12i, so the tests
## open it as the Menu's Match log did (_on_log); on the win screen, its own Match log button.
func open_log() -> void:
	if can_tap("log_win"):
		tap("log_win")
		return
	h._on_log()


## On the pick screen: show the Sin (the arrows and a swipe are tested in tests/picker_test.gd), then Take.
func pick(sin: String) -> void:
	h._on_pick(sin)
	tap("take")


## layout_problems for a card over the table.
func layout_problems_in(n: Node) -> Array:
	var out := []
	_walk(n, Rect2(h.global_position, h.size), h.pt(44) - 1.0, out)
	return out


## The short reason shown on a die that cannot be tapped ("" if it has none).
func mark(key: String) -> String:
	for c in h.btn[key].get_children():
		if c is Label:
			return c.text
	return ""


## Waits n frames with the game's clock still (held_frames): for layout to settle, never for motion to move.
func frames(n := 3) -> void:
	await held_frames(n)


## Session #39 (the test-clock fix; Ben's card "OK the plan (Recommended)" on scratch/s35/test_clock_plan.md): waits n
## frames with the engine's time scale at 0, so a frame's real time cannot move the game between a test's action and
## its own clock (_game_step). On GitHub's slower runner a frame is about 0.05 s, and three checks read the pops, the
## main menu's fade and the menu's Master that far ahead (fix038e test_reduce_light, table_stage12j
## test_stage12j_menu_back, table_core test_master_pause, all red at Godot's --frame-delay 100).
## The engine scales a frame's delta as the frame starts, so a new time scale reaches the frame after the one it is set
## in: the scale is set to 0 before the first frame is awaited and put back after the last one, so every frame waited
## here begins with the clock still, and the rest of the frame the caller goes on in does too. Put back before it
## returns: a create_timer wait after it follows the time scale and would never end at 0.
## A guard fails the test if the time scale is not 0 after a held frame (game code that sets it itself).
func held_frames(n := 1) -> void:
	var was: float = Engine.time_scale
	Engine.time_scale = 0.0
	for i in n:
		await process_frame
		if Engine.time_scale != 0.0:
			check("the game’s clock: the time scale was set to %s during a held frame (it must stay 0: a frame’s real time moves the game)" % Engine.time_scale, false)
			Engine.time_scale = 0.0
	Engine.time_scale = was


## n frames on real time, for a check that needs the clock to move with them (a Sin window's frames, the performance
## readout): each such use says why. Every other wait holds the clock (held_frames).
func real_frames(n := 3) -> void:
	for i in n:
		await process_frame

## Round 3, layout v2: nothing moves. Where every seat (column and window), its strip, the table, the dice row's middle and die size (the first die until Stage 12g), the
## tokens, the hint and the bottom button (when it is shown) sit, and the dice size.
## Since 2026-12-29 (Ben: "Share the space (Recommended)", "Slide smoothly (Recommended)") the page shares its free height
## between what is on it, so the rows glide when something comes or goes: m.room says what the page makes room for, and two
## pages that make room for the same things stand the same. The bottom button never moves.
func sig() -> Dictionary:
	var m := {"room": [h.page_el.duplicate(true), h.lay.die]}   # smaller dice (five and more) leave the page more to share
	var seats := []
	for i in h.s.seats.size():
		seats.append(h.panels[i].tile.get_global_rect())
		seats.append(h.panels[i].window.get_global_rect())
		seats.append(h.panels[i].strip.get_global_rect())
	m.seats = seats
	m.table = [h.table_node.get_global_rect()]
	# Stage 12g: the dice are centered on the felt (Ben's card after the board mockup), so the place that stays is the
	# row's middle (a die-sized box centered on it) and the die's size; until then it was the first die's place
	var dice: Array = h.tray.get_children().filter(func(c): return c is Control and c.visible and not c.has_meta("row_gap"))
	if dice.is_empty():
		m.die = [Rect2()]
	else:
		var span: Rect2 = dice[0].get_global_rect()
		for c in dice:
			span = span.merge(c.get_global_rect())
		var ds: Vector2 = dice[0].get_global_rect().size
		m.die = [Rect2(span.get_center() - ds / 2.0, ds)]
	m.tokens = h.token_row.get_children().map(func(c): return c.get_global_rect())
	m.hint = [h.title.get_global_rect()]
	for key in ["roll", "pass", "settle"]:
		if h.btn.has(key) and h.btn[key].is_visible_in_tree():
			m.bottom = [h.btn[key].get_global_rect()]
	return m


func _same(a: Dictionary, b: Dictionary) -> String:
	var bad := []
	for key in a:
		if key == "room" or (key != "bottom" and a.get("room") != b.get("room")):
			# other rooms, other places (tests/even_page_test.gd holds the gaps); the big button stays, and a die its size
			if key == "die" and b.has(key) and not (a.die[0].size - b.die[0].size).length() < 1.0:
				bad.append("the die's size %s/%s" % [a.die[0].size, b.die[0].size])
			continue
		if not b.has(key):
			continue   # the bottom button is not shown while an ability waits: its space is kept, nothing else moves
		var x: Array = a[key]
		var y: Array = b[key]
		if x.size() != y.size():
			bad.append("%s count %d/%d" % [key, x.size(), y.size()])
			continue
		# Stage 12g: a centered row (the dice) is laid out in whole pixels, so its middle may sit one pixel either way
		# with the count of dice; everything else holds within a pixel
		var near: float = 1.01 if key == "die" else 1.0
		for j in x.size():
			if not (x[j].position - y[j].position).length() < near or not (x[j].size - y[j].size).length() < 1.0:
				bad.append("%s %d %s/%s" % [key, j, str(x[j]), str(y[j])])
	return "; ".join(bad)


## Round 4, layout v2: what firing does (Bite, Spark, Whisper, Aura, Charm, Strike) is in the strip under the window,
## never on the art: inside its seat's column, under the plate, in one box size, two lines at most, at 393 and 375.
func _badge_boxes(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Control and c.is_visible_in_tree() and c.has_meta("badge_box"):
			out.append(c)
		_badge_boxes(c, out)


func _buttons_of(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button and c.is_visible_in_tree():
			out.append(c)
		out.append_array(_buttons_of(c))
	return out


# ---- layout v2 (docs/layout-v2.md): every size, every turn-screen state

## The height of a 1080-wide frame shaped like this device.
func tall_of(device: String) -> int:
	var d: Dictionary = TableScreen.DEVICES[device]
	return int(round(1080.0 * d.h / d.w))


## The mock's table at a faked device: points 630, 830, 610, 640 and their last rolls, round 4; seat to play next,
## with these dice to come.
var fit_names: Array = []   # names table_at gives the players (test_name_fit); empty: Player n


func table_at(device: String, seat: int, faces: Array, sins := ["gluttony", "lust", "wrath", "pride"], more := Callable()) -> void:
	TableScreen.fake_device = device
	await screen([], 1, false, sins.slice(0, 4), tall_of(device))
	if not fit_names.is_empty():
		h.player_names = fit_names.duplicate()
	var n: int = sins.size()
	if n != 4:
		h.seats = n
		h.sins = sins
		h.new_match(sins.duplicate(), false)
		h.view = "handover"
	var pts := [630, 830, 610, 640]
	var rolls := [[6, 5, 4, 2, 1], [2, 2, 6], [1, 3, 5], [6, 6, 4]]
	var dice := [5, 3, 3, 5]
	for i in n:
		Rules.add_points(h.s, i, pts[i])
		h.s.seats[i].last_roll = rolls[i]
		h.s.seats[i].dice = dice[i]
	h.s.seats[seat].dice = faces.size()
	h.s.round_number = 4
	h.s.turn = seat
	h.s.turn_count = 12 + seat
	if more.is_valid():
		more.call()
	h.s.rng = Faces.new(faces)
	h._refresh()
	tap("ready")


## Font sizes (layout points) of every visible label and button text on the turn screen, and what is wrong with them:
## under 13, Garamond under 16.
func type_problems(root: Node = null) -> Array:
	var sizes := {}
	var bad := []
	if root == null:
		root = h.view_root
	for c in root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		var txt := ""
		if c is Label:
			txt = c.text
		elif c is Button:
			txt = c.text
		if txt.strip_edges() == "":
			continue
		var pt: float = c.get_theme_font_size("font_size") / h.pt_k
		var real: float = pt * float(h.lay.zoom)   # in the device's own points
		if not c.has_meta("drawn"):
			sizes[snappedf(pt, 1.0)] = true
		var f: Font = c.get_theme_font("font")
		var garamond: bool = f is FontVariation and (f.base_font == h.GARAMOND_FILE or (f.base_font is FontVariation and f.base_font.base_font == h.GARAMOND_FILE))
		if real < 13.0 - 0.000001:
			bad.append("‘%s’ %.2f pt" % [txt.left(20), real])
		elif garamond and real < 16.0 - 0.000001 and c != h.menu_version:
			# the main menu's version line is the one sentence under 16 (Ben, 2026-11-30: EB Garamond, 13 pt); it still has the 13 pt floor above
			bad.append("sentence ‘%s’ %.2f pt" % [txt.left(20), real])
	if sizes.size() > 6:   # 5 until the larger words (2027-01-01): 13 is left for the words that have no room for 15
		bad.append("%d font sizes %s" % [sizes.size(), str(sizes.keys())])
	# plates: one form for the whole row
	var forms := {}
	for i in h.s.seats.size():
		if h.panels[i].has("plate"):
			for l in h.panels[i].plate.find_children("*", "Label", true, false):
				if l.text.begins_with("P"):
					forms[l.text.begins_with("PLAYER")] = true
	if forms.size() > 1:
		bad.append("plates mix PLAYER n and Pn")
	return bad


const ArtPieces = preload("res://ui/table/pieces.gd")


## The buttons, words and windows shown in the top right corner of an upright device with a right inset (the folded Duo:
## its camera is there, and iOS reports the strip it is in): that inset wide, the top row (50 points) tall.
func corner_problems(device: String) -> Array:
	var d: Dictionary = TableScreen.DEVICES[device]
	if d.w > d.h or d.r <= 0:
		return []
	var full := Rect2(h.global_position - Vector2(h.safe_l, h.safe_t), h.size + Vector2(h.safe_l + h.safe_r, h.safe_t + h.safe_b))
	var k: float = full.size.x / float(d.w)
	var corner := Rect2(full.end.x - d.r * k, full.position.y, d.r * k, 50.0 * k)
	var page := Rect2(h.global_position, h.size)
	var out := []
	for c in h.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.get_viewport() != h.get_viewport():
			continue
		var r := Rect2()
		if c is Label:   # the words, not the label's box (a centered title's box is the page wide)
			for i in c.get_total_character_count():
				var b: Rect2 = c.get_character_bounds(i)
				if b.has_area():
					r = b if not r.has_area() else r.merge(b)
			r = c.get_global_transform() * r
		elif (c is Button and not c.has_meta("sign")) or c is ArtPieces._Arch or c is ArtPieces._MenuLines:   # the red bar runs on under the camera, its button with it; its lines may not
			r = c.get_global_rect()
		if r.encloses(corner) or r.grow(1.0).encloses(page):
			continue   # a tap area over the whole page (practice: tap to go on), not a thing in the corner; #83: the page starts EDGE_TOP down
		if r.has_area() and r.grow(-0.5).intersects(corner):
			out.append("in the camera's corner: %s ‘%s’ %s in %s" % [c.get_class(), str(c.get("text")).left(20), str(r), str(corner)])
	return out


## The tags under dice (GONE +n, a lender's) that reach the hint's box: [problems]; tags_seen counts the tags looked at.
var tags_seen := 0


func tag_problems() -> Array:
	var out := []
	if not h.v2_on:
		return out
	var hint_top: float = h.global_position.y + h.lay.hint.position.y * h.pt_k
	var hint_x: Vector2 = Vector2(h.lay.hint.position.x, h.lay.hint.end.x) * h.pt_k + Vector2.ONE * h.global_position.x
	for c in h.find_children("*", "PanelContainer", true, false):
		if c.has_meta("die_tag") and c.is_visible_in_tree():
			tags_seen += 1
			var tr: Rect2 = c.get_global_rect()
			if tr.end.y > hint_top and tr.end.x > hint_x.x and tr.position.x < hint_x.y:   # #80: sideways the hint is beside the table
				out.append("a die's tag runs %.1f pt under the hint" % ((c.get_global_rect().end.y - hint_top) / h.pt_k))
	return out


var v2_probs := {}


## Records the layout and type problems of the turn screen now, under this name.
func v2_at(name: String) -> void:
	await frames()
	var p := layout_problems() + type_problems()
	if not h.v2_on:
		p.append("not the v2 turn screen")
	if not p.is_empty():
		v2_probs[name] = p


## Every turn-screen state at this device, 4 players unless named; calls look(name) at each (a coroutine).
func v2_states(device: String, look: Callable, all := true) -> void:
	await table_at(device, 0, [6, 5, 4, 2, 1])
	await look.call("before the roll")
	tap("roll")
	await look.call("after the roll")
	tap("feast")
	await look.call("Feast armed (Confirm, Cancel)")
	tap("back")
	tap("bite")
	await look.call("Bite armed: picking a target")
	tap("target1")
	await look.call("Bite result")
	await table_at(device, 2, [6, 6, 5])
	tap("roll")
	tap("strike")
	tap("target1")
	await look.call("Strike: the target chooses")
	await table_at(device, 3, [1, 3, 2, 2, 1])
	tap("roll")
	await look.call("Purgatory")
	await table_at(device, 0, [6, 6, 4, 2, 1])
	tap("roll")
	await look.call("Spark out of turn")
	tap("spark_out")
	await look.call("Spark out of turn, armed")
	await table_at(device, 2, [6, 6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func():
		h.s.loans.append({"owner": 1, "taker": 2, "left": 2, "fresh": false})
		h.s.seats[2].held = 1
		h.s.seats[1].dice = 2
		h.s.seats[1].last_roll = [2, 6])
	tap("roll")
	await look.call("a borrowed die")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["envy", "gluttony", "wrath", "pride"], func():
		h.s.t1_log.append({"turn": h.s.turn_count - 2, "key": "spark"})
		h.s.t1_log.append({"turn": h.s.turn_count - 1, "key": "feast"}))
	tap("roll")
	tap("grasp")
	await look.call("Grasp: two copies")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[1].points = 1010)
	tap("roll")
	await look.call("final round")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["gluttony", "wrath"])
	tap("roll")
	await look.call("2 players")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["gluttony", "wrath", "pride"])
	tap("roll")
	await look.call("3 players")
	if not all:
		return
	await table_at(device, 0, [6, 6, 5], ["greed", "lust", "wrath", "pride"])
	tap("roll")
	tap("deal")
	tap("target1")
	await look.call("Deal: the target chooses")
	await table_at(device, 3, [6, 5, 4, 2, 1])
	tap("hubris")
	await look.call("Hubris armed")
	await table_at(device, 0, [6, 5, 4, 2, 1], ["envy", "lust", "wrath", "pride"])
	tap("glance")
	await look.call("Glance armed")
	await table_at(device, 1, [4, 4, 4], ["gluttony", "lust", "wrath", "pride"])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("charm")
	await look.call("Charm armed: picking a target")
	tap("target0")
	await look.call("Charm result")
	await table_at(device, 3, [6, 5, 4, 2, 1])
	tap("roll")
	tap("superiority")
	await look.call("Superiority: Confirm")
	await table_at(device, 0, [6, 5, 4, 2, 1])
	tap("roll")
	tap("buy")
	await look.call("a die bought")
	await table_at(device, 0, [6, 5, 4, 3, 2, 1, 6, 5, 4])
	tap("roll")
	await look.call("nine dice")
	await table_at(device, 3, [3, 4, 5], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[3].purgatory = true)
	await look.call("Purgatory: before the escape roll")
	tap("roll")
	await look.call("Purgatory: the roll that frees you")


## Rounded rectangles drawn on the turn screen now: every box with corners and a visible fill or outline (dice, plates,
## strips, tokens, buttons, the table, the card), and every dashed die.
func count_rects() -> int:
	return int(h.shape_counts(h.view_root).rounded_rects)


var box_counts := {}    # a state: the turn page's own shapes (an action card up is not counted here: card_counts)
var card_counts := {}   # a state with a card up: that card's own shapes (Stage 13a, Ben's card "Count the card alone (Rec.)")


## The page under a card is held to BOX_LIMIT as before; a card over the dim is counted by itself (CARD_BOX_LIMIT).
## An action card (Strike's or Deal's choice, the target card, Hubris's) sits on the turn page's cards layer; a reading
## card (seat, Sin, ledger, log) is its own overlay over the page.
func _count_at(name: String) -> void:
	await frames(1)
	var page: Dictionary = h.shape_counts(h.view_root)
	if h.card_up and h.card_layer != null and is_instance_valid(h.card_layer):
		var card: Dictionary = h.shape_counts(h.card_layer)
		for k in page:
			page[k] -= card[k]
		card_counts[name] = card
	for c in [h.seat_card, h.sin_card, h.ledger_card, h.log_card]:
		if c != null and is_instance_valid(c) and c.is_visible_in_tree():
			card_counts[name] = h.shape_counts(c)
	box_counts[name] = page


func _rect_of(cell: String) -> Array:
	var a := cell.replace(" x ", ", ").split(", ")
	return [float(a[0]), float(a[1]), float(a[2]), float(a[3])]


## A press and release, as a finger gives it, on a token; held: seconds between them.
func press(key: String, held := 0.0) -> void:
	var b: Button = h.btn[key]
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	b.gui_input.emit(down)
	if held > 0.0:
		await create_timer(held).timeout
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	b.gui_input.emit(up)
	if not b.disabled and not h.long_done:
		b.pressed.emit()
	elif not b.disabled:
		b.pressed.emit()   # the release a held button still gives: it must do nothing after a long press


## Every word on the cards now (what is drawn over the page).
func shown_cards() -> String:
	var out := []
	for c in [h.howto, h.sin_card, h.log_card, h.pick_card, h.game_menu, h.confirm_card, h.notes_card, h.main_menu]:
		if c.is_visible_in_tree():
			out.append_array(_seen(c))
	return " ".join(out)



# ---- layout v2, Phase B: every other page at every size

var pb_probs := {}
var pb_counts := {}


## The card or page on top now.
func top_root() -> Control:
	for c in [h.notes_card, h.confirm_card, h.log_card, h.game_menu, h.settings_card, h.main_menu, h.pick_card, h.howto, h.sin_card]:
		if c.is_visible_in_tree() and c.get_index() == _top_index():
			return c
	return h.view_root


func _top_index() -> int:
	var best := -1
	for c in [h.notes_card, h.confirm_card, h.log_card, h.game_menu, h.settings_card, h.main_menu, h.pick_card, h.howto, h.sin_card]:
		if c.is_visible_in_tree():
			best = maxi(best, c.get_index())
	return best


## Layout, type, box and gold problems of the page on top, recorded under this name; its shapes counted.
func pb_at(name: String) -> void:
	await frames()
	var root := top_root()
	var p := layout_problems() + type_problems(root)
	var sh: Dictionary = h.shape_counts(root)
	if sh.rounded_rects > 26:
		p.append("%d rounded rectangles" % sh.rounded_rects)
	var gold := 0
	for b in root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and str(b.get_meta("piece", "")) == "frame_gold":   # the kit's gold frame: the one control to press now
			gold += 1
	if gold > 1:
		p.append("%d gold buttons" % gold)
	if not p.is_empty():
		pb_probs[name] = p
	pb_counts[name] = sh


## Every Phase B page and state at this device.
func pb_pages(device: String) -> void:
	TableScreen.fake_device = device
	await screen([4, 5, 1, 6, 6, 6], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(device))
	await pb_at("setup")
	tap("setup_rules")
	for i in h.HOWTO.size():
		await pb_at("How to play, card %d" % (i + 1))
		if i < h.HOWTO.size() - 1:
			tap("rules_next")
	tap("rules_done")
	tap("pick")
	await pb_at("Sin pick")
	tap("pick_next")
	await pb_at("Sin pick, the next Sin")
	tap("pick_rules")
	await pb_at("Sin pick, the rules sheet")
	tap("pick_rules_close")
	tap("take")
	h._on_pick("greed")
	await pb_at("Sin pick, Player 2, one taken")
	tap("pick_back")
	tap("deal")
	await pb_at("pass page")
	h.news[0] = ["Player 4’s Bite: −20.", "Tribute from Player 2’s Voracious Bite: +10.", "Your die came back from Player 3."]
	h._refresh()
	await pb_at("pass page, three lines of news")
	h.s.seats[0].purgatory = true
	h._refresh()
	await pb_at("pass page, in Purgatory")
	h.s.seats[0].purgatory = false
	tap("ready")
	tap("roll")
	tap("sin1")
	tap("seat_sin")   # Stage 10d: a portrait opens the seat card; its Sin card button the Sin's card
	await pb_at("Sin card")
	tap("close")
	tap("menu")
	await pb_at("Menu")
	tap("menu_restart")
	await pb_at("confirm")
	tap("confirm_no")
	h.game_menu.visible = false
	h._on_log()   # Stage 12h: no Match log in the Menu (see open_log)
	await pb_at("match log")
	tap("close_log")
	h.main_menu.visible = true
	h._refresh()
	await pb_at("title")
	tap("settings")   # Stage 12i: Test notes is a row of the Settings sheet
	await pb_at("Settings")
	tap("set_notes")
	await pb_at("Test notes")
	tap("notes_close")
	tap("settings_done")
	tap("main_rules")
	await pb_at("How to play from the title")
	tap("rules_done")
	h.main_menu.visible = false
	h.howto.visible = false   # Sin selection stays up under the title: the win screen is tested on its own
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h.view = "turn"
	h._refresh()
	await pb_at("win screen")
	h.s.seats[1].points = 1040
	h.s.seats[0].points = 1040   # a tie for the win: a draw (Stage 10b)
	h.s.winner = -1
	h.s.draw = [0, 1]
	h._refresh()
	var tied := 0
	for i in h.s.seats.size():
		if h.panels[i].points.text == "1040":
			tied += 1
	if tied != 2:
		pb_probs["win screen, a draw: scores"] = ["%d plates on 1040" % tied]
	check("a draw: the title is Draw, the tied players share their score, the rule line says a tie is a draw, no window (%s)" % h.title.text,
		h.title.text == "Draw" and _said(h.page).has("Player 1 and Player 2 share 1040 points.") and _said(h.page).has("A tie for the highest score is a draw.")
		and _meta_count(h.page, "subject") == 0)
	await pb_at("win screen, a draw")
	h.s.draw = []
	h.s.winner = 1


## Counts the engine's warnings while a test runs.
class WarnCount extends Logger:
	var n := 0
	var seen: Array = []
	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			n += 1
			if seen.size() < 3:
				seen.append(code + " " + rationale)
	func _log_message(_message: String, _error: bool) -> void:
		pass


## Ends the dark between two pages at once (#92, ui/table/page_change.gd): no finger can press anything during it, so a
## test's tap() comes after it, and what the new page opens with is timed from here. How long it lasts and that it takes
## no taps are checked in tests/page_change_test.gd.
func lit() -> void:
	if not h.change_dark:
		return
	# a match's opening or end plays a scene of its own there (#156): to its end
	h.change_tw.custom_step((h.PAGE_DARK_S if h.change_show == null else float(h.MatchShow.LAST[h.change_show.kind])) + 0.001)
	if h.change_dark:
		check("the dark between two pages ends after %.2f s" % h.PAGE_DARK_S, false)


## #101: waits until the bottom button that has just come takes a tap (BIG_HOLD_S, ui/table/turn_board.gd _big_watch).
func big_ready() -> void:
	await _game_wait(h.BIG_HOLD_S + 0.05)


## Everyone has had their turns in Danse Macabre: with someone on 1000 this round is the match's last. on: it has begun
## already (false: the roll or the move that takes a player to 700 or more begins it).
func last_round(on := true) -> void:
	h.s.danse = on
	h.s.danse_turns.fill(int(h.s.cfg.danse_turns))


## Danse Macabre has been on for a while: its moment has played and everyone has seen the room die. As a match has it whenever
## somebody holds 700 or more; without it the next roll starts it, over whatever that roll does.
func in_danse() -> void:
	last_round()
	h.danse_seen = true
	h.room_seen = range(h.s.seats.size())


## A finger's tap at the middle of a button's place on screen (a press and a release through the viewport), wherever
## the button now is: what is under the finger gets it, as on a phone.
func finger(at: Vector2) -> void:
	_window_holds(at)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		root.push_input(e, true)
		await held_frames(1)   # session #39: what the tap starts waits for the test's own clock


func centre(key: String) -> Vector2:
	return h.btn[key].get_global_rect().get_center()


## How to play (Ben, 2026-11-29): its own page, one rule a card, the 9 of HOWTO in order and their words unchanged;
## Next, Back, a tap and a swipe turn the cards; "n / 9"; dice drawn beside the rules about dice; Done goes back where it
## opened (setup, the Menu, the main menu). At the three sizes every card is whole and nothing is off screen.
func rules_swipe(dx: float) -> void:
	var c: Control = h.rules_card
	var at: Vector2 = c.size / 2.0
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at + (Vector2(dx, 0) if not pressed else Vector2.ZERO)
		c.gui_input.emit(e)


## Player names (Ben, 0.30.0 playtest): a field for each seat on setup, empty by default, up to 10 characters. The name
## takes the place of "Player n" everywhere, its first 3 letters in capitals that of "Pn", and it is kept across matches.
## Up to 8 characters (Ben, 2026-11-29; it was 10).
func type_name(i: int, t: String) -> void:
	var e: LineEdit = h.name_fields[i]
	e.grab_focus()
	e.caret_column = e.text.length()
	e.insert_text_at_caret(t)   # max_length holds as when typed
	e.text_changed.emit(e.text)  # what each key typed fires (insert_text_at_caret does not)


## A name never widens the page or moves anything else (Ben, 2026-11-29): wherever it is drawn it has a fixed most width,
## and a wider name steps its size down, never under 13 and never cut. "MMMMMMMM" (the widest 8) in every seat at all
## 11 sizes: every turn-screen state, the choice cards, the pass page, the win screen, the log, setup and the Sin pick,
## each built with no names and then with the names, and compared.
var fit_mode := ""          # "base": record where things are; "names": check against it
var fit_base := {}          # state -> {key: rect}
var fit_probs := {}         # state -> problems


func _fit_rects() -> Dictionary:
	var out := {}
	for k in h.btn:
		if is_instance_valid(h.btn[k]) and h.btn[k].is_visible_in_tree():
			out["button " + str(k)] = h.btn[k].get_global_rect()
	for i in h.panels.size():
		for part in ["window", "plate"]:
			if h.panels[i] is Dictionary and h.panels[i].has(part) and h.panels[i][part] != null and is_instance_valid(h.panels[i][part]) and h.panels[i][part].is_visible_in_tree():
				out["%s %d" % [part, i]] = h.panels[i][part].get_global_rect()
	return out


func _name_probs() -> Array:
	var out := []
	var scr := Rect2(h.global_position, h.size)
	var zoom: float = float(h.lay.get("zoom", 1.0)) if h.lay is Dictionary else 1.0
	for c in h.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or not (c is Label or c is Button):
			continue
		var t: String = c.text
		if not t.to_lower().contains("mm"):
			continue
		var r: Rect2 = c.get_global_rect()
		if not scr.intersects(r):
			continue   # a page not on screen
		var font: Font = c.get_theme_font("font")
		var fs: int = c.get_theme_font_size("font_size")
		if fs / h.pt_k * zoom < 13.0 - 0.01:
			out.append("‘%s’ at %.1f pt" % [t.left(24), fs / h.pt_k * zoom])
		if not scr.grow(1.0).encloses(r):
			out.append("‘%s’ outside the safe area" % t.left(24))
		var room: float = r.size.x
		if c is Button:
			var sb: StyleBox = c.get_theme_stylebox("normal")
			if sb:
				room -= sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
		if c is Label and c.autowrap_mode != TextServer.AUTOWRAP_OFF:
			for wd in t.split(" "):
				if font.get_string_size(wd, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room + 2.0:
					out.append("‘%s’ broken inside a word" % t.left(24))
		else:
			var w := 0.0
			for ln in t.split("\n"):
				w = maxf(w, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			if w > room + 2.0:
				out.append("‘%s’ cut (%d > %d)" % [t.left(24), int(w), int(room)])
	return out


func _fit_look(name: String) -> void:
	await frames()
	if fit_mode == "base":
		fit_base[name] = _fit_rects()
		return
	var p: Array = layout_problems() + _name_probs()
	var now := _fit_rects()
	var was: Dictionary = fit_base.get(name, {})
	for k in was:
		if now.has(k) and (now[k].position.distance_to(was[k].position) > 1.0 or now[k].size.distance_to(was[k].size) > 1.0):
			p.append("%s moved (%s to %s)" % [k, str(was[k]), str(now[k])])
	if not p.is_empty():
		fit_probs[name] = p


func _fit_pages(device: String) -> void:
	await table_at(device, 0, [6, 5, 4])
	tap("roll")
	tap("pass")
	await _fit_look("pass page")
	await table_at(device, 1, [6, 5, 4])
	h.s.winner = 1
	h.s.phase = Rules.OVER
	h._refresh()
	await _fit_look("win screen")
	tap("log_win")
	await _fit_look("log")
	TableScreen.fake_device = device
	await screen([], 1, true, ["gluttony", "lust", "wrath", "pride"], tall_of(device))
	if not fit_names.is_empty():
		h.player_names = fit_names.duplicate()
	h.new_match()
	await _fit_look("setup")
	tap("pick")
	await _fit_look("Sin pick")
	h._on_pick("wrath")
	tap("pick_rules")
	await _fit_look("Sin pick, the rules sheet open")


## The "tap this next" cue (Ben, 2026-11-29): one pulse, on the target windows (c), the usable tokens (a) and the bottom
## button (b: Confirm, or the only thing left). It starts with the moment, stops on any tap, and with nothing tapped
## pulses again at most 3 times. With Reduce Motion nothing pulses: the still form (a thicker edge) shows instead.
func _pulsing(nodes: Array) -> bool:
	for n in nodes:
		if is_instance_valid(n) and float(n.pulse) > 0.0:
			return true
	return false


func _cue_case(name: String, arm: Callable, want: String) -> void:
	h.cue_cycle = 0.12
	h.cue_cycles = 3
	h.cue_idle = 0.15
	await arm.call()
	await _game_wait(0.05)
	var started: bool = h.cue_key.begins_with(want) and h.cue_runs == 1 and _pulsing(h.cue_nodes) and not h.cue_nodes.is_empty()
	check("%s: the cue starts with the moment (%s, %d pulsing, run %d)" % [name, h.cue_key, h.cue_nodes.size(), h.cue_runs], started)
	tap("sin0")   # any tap: a Sin card opened and closed
	if can_tap("seat_sin"):
		tap("seat_sin")   # Stage 10d: nothing armed, the portrait opened the seat card first
	tap("close")
	await _game_wait(0.02)
	check("%s: any tap stops it (pulsing %s, runs %d)" % [name, str(_pulsing(h.cue_nodes)), h.cue_runs], not _pulsing(h.cue_nodes) and h.cue_runs == 1 and h.cue_key.begins_with(want))
	var one: float = h.cue_cycle * h.cue_cycles + h.cue_idle
	await _game_wait(one + 0.05)
	check("%s: nothing tapped: it pulses again (run %d)" % [name, h.cue_runs], h.cue_runs == 2 and _pulsing(h.cue_nodes))
	await _game_wait(one * 4.0)
	check("%s: at most 3 times when idle (runs %d, then still)" % [name, h.cue_runs], h.cue_runs == 4 and not _pulsing(h.cue_nodes))


## The big number on the table now.
func _score_text() -> String:
	for c in h.table_node.find_children("*", "Label", true, false):
		if c.has_meta("score"):
			return c.text
	return ""


## How many dice of a rival row carry the borrowed ring (an orange outline drawn by _ring).
func _ringed_dice(row: Control) -> int:
	var n := 0
	for d in row.get_children():
		if d.has_meta("waiting"):
			continue
		var sb = d.get_theme_stylebox("panel")
		for c in d.get_children():
			if c is Panel and c.get_theme_stylebox("panel") is StyleBoxFlat and c.get_theme_stylebox("panel").border_color.is_equal_approx(h.BORROWED):
				n += 1
				break
		if sb is StyleBoxFlat and sb.border_color.is_equal_approx(h.BORROWED):
			n += 1
	return n


## The leader's silver outlines drawn in this node.
func _outlines(n: Node) -> int:
	return n.find_children("*", "Control", true, false).filter(func(c): return c is TableScreen._LeaderArch and not c.is_queued_for_deletion()).size()


## The empty spacers of a page's column (expanding Controls with nothing in them), top to bottom.
func _spacers(v: Node) -> Array:
	return v.get_children().filter(func(c): return c.get_class() == "Control" and c.get_child_count() == 0 and c.size_flags_vertical == Control.SIZE_EXPAND_FILL)


## The page column (a VBoxContainer holding the page's buttons) under a node, whose spacers share its free height.
func _column_of(n: Node, key: String) -> VBoxContainer:
	var b: Node = h.btn.get(key)
	while b != null and b != n:
		if b is VBoxContainer and _spacers(b).size() > 0:
			return b
		b = b.get_parent()
	return null


## Rings the first die on the table, as Purgatory or a borrowed die does.
func _ring_first(color: Color) -> void:
	h._ring(h.n_dice(0)[0], color, h.px(2))


## Steps the game's own clock by seconds in fixed 1/60 s steps: every tween in the tree (the page's motion, the score's
## count, and since Stage 10a every delayed call the screen makes: TableScreen._after) is paused and moved on by exactly
## that step each frame, whatever time the frame took on the machine. A tween made during a step (a callback's, or a die
## move started on the frame's signal) is taken in and stepped in the same step. _game_release() hands them all back to
## the tree's own processing.
## Session #32: the engine's time scale is 0 while this runs, and put back after. A tween the game makes during a frame
## (the beat's _after, made by a CPU step) gets one update from the engine before the loop below can take it in; at
## time scale 1 that update was the frame's real delta, so on a slow machine (GitHub's runner, about 0.05 s a frame) the
## beat ended early (1.95 s of 2 in the 0.38.0 build). At time scale 0 the engine moves nothing, and custom_step, which
## the time scale does not touch, moves every tween by dt alone. Only here, not for a whole test run: the tests'
## create_timer waits and every frame outside _game_step run on the time scale. tests/cpu_screen_test.gd's
## test_beat_slow_frames fails if a frame's real time reaches the game's clock again.
func _game_step(seconds: float) -> void:
	var was_scale: float = Engine.time_scale
	Engine.time_scale = 0.0
	var dt: float = 1.0 / 60.0
	var n: int = int(ceil(seconds / dt - 0.0001))
	for i in n:
		var done := {}
		for again in 8:
			var fresh := false
			for tw in get_processed_tweens():
				if not tw.is_valid() or done.has(tw):
					continue
				done[tw] = true
				if tw.is_running():
					tw.pause()
					_stepped[tw] = true
				if _stepped.has(tw):
					tw.custom_step(dt)
					fresh = true
			if not fresh:
				break
		if frame_ms > 0:
			OS.delay_msec(frame_ms)   # a slower machine: the next frame's real delta takes this long
		await process_frame
		if Engine.time_scale != 0.0:
			check("the game’s clock: the time scale was set to %s while _game_step ran (it must stay 0: a frame’s real time moves the tweens again)" % Engine.time_scale, false)
			Engine.time_scale = 0.0
		# the match log's clock (TableScreen._tick_clock) runs on the frame's delta, 0 at time scale 0: it moves on the same
		# step as the tweens, as on a phone both move on the same real time (cpu_match_test's log times never go back)
		if h != null and is_instance_valid(h):
			h._tick_clock(dt)
	Engine.time_scale = was_scale


var _stepped := {}
## A test that plays a slower machine (GitHub's runner) sets this: every frame _game_step waits on takes this many real
## milliseconds. The game's clock must not move with it (session #32: the 0.38.0 build's beat check read 1.95 s of 2).
var frame_ms := 0


func _game_release() -> void:
	for tw in _stepped:
		# custom_step says false for a tween that has ended (it says so only once asked again after its last step): an ended
		# one has nothing left to play, and play() on it prints an error
		if tw != null and tw.is_valid() and tw.custom_step(0.0):
			tw.play()
	_stepped.clear()


## Waits seconds on the game's own clock (_game_step), then hands the tweens back (_game_release): a check that samples a
## moment of the screen's motion uses this, never a SceneTree timer, the machine's ticks or a count of frames, which a
## slow frame on a loaded machine moves against the game (Stage 10a: the 8i pot check that failed run 63).
func _game_wait(seconds: float) -> void:
	await _game_step(seconds)
	_game_release()


## Watches the effects layer for seconds: every ember effect (_Ember) that shows, counted by mode, where its die square's
## center is, how far it ever moves from where it started (moved, px), whether all it drew stayed inside its own rect
## (outside: the ones that did not), and which of the rects that must stay clear it covers (over: the score, its line,
## the hint and every button on the page, gathered here, not read from the code; one that touches the
## die's own square counts too). flying: any node still marked as flying (none since 8f).
func _watch_embers(seconds: float) -> Dictionary:
	var seen := {}
	var w := {"burns": 0, "forms": 0, "lit": 0, "moved": 0.0, "outside": [], "over": [], "burn_at": [], "form_at": [], "flying": 0}
	for step in int(ceil(seconds * 60.0 - 0.0001)):
		await _game_step(1.0 / 60.0)   # the game's own clock (Stage 10a)
		if h.fx_layer == null or not is_instance_valid(h.fx_layer):
			continue
		w.flying = maxi(w.flying, h.fx_layer.get_children().filter(func(c): return c.has_meta("flying")).size())
		for e in h.embers_now():
			var id: int = e.get_instance_id()
			var core: Rect2 = Rect2(e.global_position + e.core.position, e.core.size)
			if not seen.has(id):
				seen[id] = e.global_position
				if e.get_meta("ember") == "burn":
					w.burns += 1
					w.burn_at.append(core.get_center())
				else:
					w.forms += 1
					w.form_at.append(core.get_center())
				if e.light != null:
					w.lit += 1
			w.moved = maxf(w.moved, e.global_position.distance_to(seen[id]))
			if e.drawn.size != Vector2.ZERO and not Rect2(Vector2.ZERO, e.size).grow(0.5).encloses(e.drawn):
				if not w.outside.has(id):
					w.outside.append(id)
			var mine: Rect2 = e.get_global_rect()
			for k in _clear_rects():
				if k.size() > 2 and k[2] == e.get_parent():
					continue   # a bought die burns away on Buy a die, under its words (2027-01-01)
				if mine.intersects(k[1]):
					var what: String = "%s over %s" % [e.get_meta("ember"), k[0]]
					if not w.over.has(what):
						w.over.append(what)
	_game_release()
	return w


func _watch_words(w: Dictionary) -> String:
	return "%d burns, %d forms, %d with embers, moved %.1f px, %d outside their rect, over: %s" % [w.burns, w.forms, w.lit, w.moved, w.outside.size(), str(w.over)]


## The rects the embers must stay off, with a name each: the score, its line, the hint, every button (not the pot's
## number: it fills the dish, where a die burns away from or forms in the pot).
func _clear_rects() -> Array:
	var out: Array = []
	var named := {"the score": h.score_label, "the ›": h.more_arrow, "the hint": h.title}
	for nm in named:
		var n = named[nm]
		if n != null and is_instance_valid(n) and h.page != null and h.page.is_ancestor_of(n) and n.is_visible_in_tree():
			out.append([nm, n.get_global_rect()])
	if h.page != null:
		for b in h.page.find_children("*", "BaseButton", true, false):
			if b.is_visible_in_tree():
				out.append(["a button (%s)" % b.name, b.get_global_rect(), b])
	return out


## Stage 8i (Ben's card answers in build/main_screen/MAIN_SCREEN_STAGES.md): a die forming in or leaving the pot's dish is
## about half the dish and dim, with no flare, and "POT n" has no ring; a bought die is blank in the dish and in its slot;
## a lender's burn sits beside its row where that place is on the screen and clear of the other seats' dice, else on its
## last die (the middle seats at 4 players, 14 pt apart: a question for Ben in handoff_stage_8i.md).
func _ember_global(e) -> Rect2:
	return Rect2((e.get_meta("box") as Rect2).position + e.core.position, e.core.size)


## Stage 8b, the Master owns Purgatory (Ben's cards after 6b and during 8b): he comes out of the dark where he stands on
## the fall, laughs once slowly and recedes; the header's words fade while he is up and PURGATORY stays in front; he
## watches the escape roll, laughs on a failed one, starts and lets go on a freeing one; the held window and the carved
## dice; the Menu's Reduce motion switch is saved and holds every move; still and headless he is not on the table.
func _sample_master(m: Control, secs: float) -> Array:
	var out := []
	for step in int(ceil(secs * 60.0)):   # the game's own clock (Stage 10a), one 1/60 s step a sample
		if not is_instance_valid(m):
			break
		out.append({"rise": m.rise, "laugh": m.laugh, "back": m.back, "pos": m.fig.position, "flinch": m.flinch,
			"eye": m.eyes[0].modulate.a if m.eyes[0].visible else 0.0,
			"score": h.score_label.self_modulate.a if is_instance_valid(h.score_label) else -1.0,
			"banner": h.banner.self_modulate.a * h.banner.modulate.a if h.banner != null and is_instance_valid(h.banner) else -1.0})
		await _game_step(1.0 / 60.0)
	_game_release()
	return out


func _peaks(vals: Array) -> int:
	var n := 0
	for k in range(1, vals.size() - 1):
		if vals[k] > 0.05 and vals[k] >= vals[k - 1] and vals[k] > vals[k + 1]:
			n += 1
	return n


## Each seat's window art on the turn screen (the _Arch under its button).
func _seat_arts() -> Array:
	var out := []
	for i in h.s.seats.size():
		var b = h.panels[i].get("window") if i < h.panels.size() else null
		out.append(b.get_child(0) if b != null and is_instance_valid(b) and b.get_child_count() > 0 else null)
	return out


func pride_still(a) -> bool:
	return a != null and a.tex != null and a.tex.resource_path.ends_with("pride_window.png")


## How many nodes under n (n included) carry this meta key.
func _meta_count(n: Node, key: String) -> int:
	var c := 1 if n.has_meta(key) else 0
	for k in n.get_children():
		c += _meta_count(k, key)
	return c


## The first node under n with this meta, or null.
func _meta_node(n: Node, key: String) -> Node:
	if n.has_meta(key):
		return n
	for k in n.get_children():
		var f := _meta_node(k, key)
		if f != null:
			return f
	return null


## The last turn of a round played still, then the motion on for the tap that ends the match (the win page as it comes).
func _last_turn_animated() -> void:
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	h.animate = true
	tap("pass")


## Every Label's text under n, at any depth.
func _texts_deep(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).map(func(l): return l.text)


## Runs one file's tests in order (each a Callable), prints "<name>: N failure(s)" for run_all.sh and quits.
## -- only=test_name runs that one test of the file (a quick run while working).
func run(name: String, tests: Array) -> void:
	# Stage 8b: the Menu's Reduce motion switch is saved; each test file keeps its own file, empty at the start
	TableScreen.settings_path = "user://%s_settings.cfg" % name
	# Stage 11d1: round 1 is roll and buy only as built; the table tests use abilities from the first turn, so they open
	# them in round 1 (the round-1 test plays the rule as built, rules_over {})
	TableScreen.rules_over = {"abilities_round": 1}
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			await call(a.substr(5))
			print("%s: %d failure(s)" % [name, _fails])
			quit(1 if _fails > 0 else 0)
			return
	for t in tests:
		await t.call()
	print("%s: %d failure(s)" % [name, _fails])
	quit(1 if _fails > 0 else 0)

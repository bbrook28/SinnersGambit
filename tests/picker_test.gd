## The Sin pick, picker v2 (ui/table_screen.gd, _fill_pick): a swipe and the arrows move between the seven, a taken Sin
## is shown taken and cannot be taken, the rules sheet opens and closes, the short power lines read their numbers from
## the config, and every Sin's living portrait plays its approved play list (ui/sin_live.gd).
## godot --headless --path . --script res://tests/picker_test.gd
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")
const SinLive = preload("res://ui/sin_live.gd")

var _fails := 0
var h
var frame: Control


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


## The setup card at a faked device (786 x its height: inside the headless window, so a pushed finger reaches it).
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
		check("tap ‘%s’ (on screen: %s)" % [key, ", ".join(h.btn.keys().filter(func(k): return can_tap(k)))], false)
		return
	h.btn[key].pressed.emit()


## The Sin in view and its page's words.
func in_view() -> String:
	return h.pick_sel


func label(name: String) -> String:
	var l = h.pick_texts.get(name)
	return l.text if l != null and is_instance_valid(l) else ""


## A finger dragged across the carousel by dx pixels from its middle, in steps, through the viewport.
func swipe(dx: float) -> void:
	var clip: Control = h.pick_strip.get_parent()
	var at: Vector2 = clip.get_global_rect().get_center()
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = at
	e.global_position = at
	root.push_input(e, true)
	await process_frame
	for i in range(1, 9):
		var m := InputEventMouseMotion.new()
		m.position = at + Vector2(dx * i / 8.0, 0)
		m.global_position = m.position
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m, true)
		await process_frame
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = at + Vector2(dx, 0)
	u.global_position = u.position
	root.push_input(u, true)
	await frames()


## Every visible Control under the picker that lies outside the screen or is cut off (the table test's rules, cut down).
func off_screen() -> Array:
	var out := []
	var scr := Rect2(h.global_position, h.size).grow(1.0)
	for c in h.pick_card.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.has_meta("bleed") or c == h.pick_room or h.pick_room.is_ancestor_of(c):
			continue
		var r: Rect2 = c.get_global_rect()
		if c is NinePatchRect:
			r = Rect2(r.position, c.size * c.scale)
		if r.size.x > 0 and r.size.y > 0 and not scr.encloses(r) and r.size.x < h.size.x * 2.0:
			out.append("%s %s" % [c.get_class() if not c is Label else "‘%s’" % c.text.left(24), str(r)])
		if c is Label and c.text != "" and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var w: float = c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			if w > r.size.x + 2.0:
				out.append("‘%s’ cut off (%d > %d)" % [c.text.left(24), int(w), int(r.size.x)])
	return out


func _initialize() -> void:
	# Stage 8b: the Menu's Reduce motion switch is saved; the tests keep their own file, empty at the start
	TableScreen.settings_path = "user://picker_test_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	await test_swipe()
	await test_taken()
	await test_rules_sheet()
	await test_power_lines()
	await test_live()
	await test_puppet()
	TableScreen.fake_device = ""
	print("picker_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


## A swipe left goes on to the next Sin, a swipe right back, a short drag stays; the arrows step; no page beside the one
## in view is shown once it has settled.
func test_swipe() -> void:
	await screen()
	tap("pick")
	await frames()
	check("the picker opens on the first Sin, Wrath, with Take naming it (%s)" % label("Take label (Cinzel Bold 18)"), in_view() == "wrath" and label("Take label (Cinzel Bold 18)") == "TAKE WRATH" and can_tap("take"))
	check("on the first Sin there is no back arrow, and a next one", not can_tap("pick_prev") and can_tap("pick_next"))
	var w: float = h.pick_page_w
	await swipe(-w * 0.4)
	check("a swipe left goes on to Greed (%s)" % in_view(), in_view() == "greed" and label("Sin name (Cinzel Bold 30)") == "GREED" and label("Take label (Cinzel Bold 18)") == "TAKE GREED")
	await swipe(-w * 0.4)
	check("another goes on to Lust (%s)" % in_view(), in_view() == "lust")
	await swipe(w * 0.4)
	check("a swipe right goes back to Greed (%s)" % in_view(), in_view() == "greed")
	await swipe(-w * 0.08)
	check("a short drag (under %d%% of the page) stays on Greed (%s)" % [int(h.PICK_SWIPE * 100), in_view()], in_view() == "greed" and is_equal_approx(h.pick_x, 1.0))
	await swipe(w * 0.4)
	await swipe(w * 0.4)
	check("a swipe right on the first Sin stays there (%s)" % in_view(), in_view() == "wrath")
	var shown := 0
	for p in h.pick_pages:
		if p.visible:
			shown += 1
	check("settled, one page is shown (%d)" % shown, shown == 1 and h.pick_pages[0].visible)
	for i in 6:
		tap("pick_next")
	check("the next arrow steps to the last Sin, Sloth, where it goes away (%s)" % in_view(), in_view() == "sloth" and not can_tap("pick_next") and can_tap("pick_prev"))
	tap("pick_prev")
	check("the back arrow steps back to Gluttony (%s)" % in_view(), in_view() == "gluttony")
	check("the picker has nothing off screen or cut off at 393 x 852 (%s)" % "; ".join(off_screen().slice(0, 3)), off_screen().is_empty())
	# a tap on the window that does not move opens the rules
	await swipe(0.0)
	check("a tap on the window opens the rules sheet", h.pick_rules and can_tap("pick_rules_close"))
	# 0.38.0c (audit a21): BACK's pewter pill and TAKE's frame (each its own Panel beside its button) are not drawn under
	# the sheet's shade (BACK showed as an empty ghost pill); the sheet's own Close is one too, and stays
	var frames_shown: Array = h._buttons_in(h.pick_card).filter(func(x): return x.has_meta("frame") and x.get_meta("frame").visible and str(x.get_meta("key", x.name)) != "pick_rules_close").map(func(x): return str(x.get_meta("key", x.name)))
	check("0.38.0c a21: no frame button's piece drawn under the rules sheet (%s)" % str(frames_shown), frames_shown.is_empty())
	tap("pick_rules_close")
	h.animate = true   # the slide itself: the strip moves between two Sins, then lands
	tap("pick_next")
	for f in 120:   # until the strip has left Gluttony (the tween starts on the next frame)
		await process_frame
		if h.pick_x > 5.01:
			break
	var mid: float = h.pick_x
	var both := 0
	for p in h.pick_pages:
		if p.visible:
			both += 1
	await create_timer(h.PICK_SLIDE_S + 0.2).timeout
	check("with motion on, an arrow slides (x %.2f mid-way, %d pages shown) and lands on Sloth (%s)" % [mid, both, in_view()], mid > 5.0 and mid < 6.0 and both == 2 and in_view() == "sloth" and is_equal_approx(h.pick_x, 6.0))
	h.animate = false


## A taken Sin stays in the seven: dimmed, TAKEN BY Pn on it, a hollow dot, Take off and saying TAKEN; the next player
## is named; Take on it does nothing.
func test_taken() -> void:
	await screen()
	tap("pick")
	h._on_pick("lust")
	tap("take")
	check("Lust taken: Player 2 picks, shown the first free Sin (%s, %s)" % [label("PLAYER N (Cinzel Bold 16)"), in_view()], label("PLAYER N (Cinzel Bold 16)") == "PLAYER 2" and in_view() == "wrath" and h.picks == ["lust"])
	h._on_pick("lust")
	await frames()
	var page: Control = h.pick_pages[Config.SINS.find("lust")]
	var art: Control = null
	for c in page.get_children():
		if c.get_class() == "Control" and c.get("live") != null:
			art = c
	check("Lust can still be looked at: TAKEN BY P1 on it (%s), its window dimmed" % label("taken plate (Cinzel Bold 18)"),
		label("taken plate (Cinzel Bold 18)") == "TAKEN BY P1" and art != null and art.modulate.r < 0.5)
	check("... Take is off and says TAKEN (%s)" % label("Take label (Cinzel Bold 18)"), not can_tap("take") and label("Take label (Cinzel Bold 18)") == "TAKEN")
	h._on_take_sin()
	check("Take on a taken Sin takes nothing", h.picks == ["lust"])
	var pips = null
	for c in h.pick_card.get_children():
		if c.get("taken") != null and c.get("cur") != null:
			pips = c
	check("the dots: Lust’s marked taken, the one in view is Lust", pips != null and pips.taken[2] == true and pips.taken.count(true) == 1 and pips.cur == 2)
	h._on_pick("wrath")
	tap("take")
	h._on_pick("greed")
	tap("take")
	check("three taken: Player 4 (%s); Wrath, Greed and Lust shown taken, Sloth free" % label("PLAYER N (Cinzel Bold 16)"), label("PLAYER N (Cinzel Bold 16)") == "PLAYER 4"
		and _taken_now("wrath") and _taken_now("greed") and _taken_now("lust") and not _taken_now("sloth"))
	h._on_pick("sloth")
	tap("take")
	check("the fourth pick starts the match with those Sins in seat order", not h.picking and h.s.seats.map(func(q): return q.sin) == ["lust", "wrath", "greed", "sloth"])


func _taken_now(sin: String) -> bool:
	h._on_pick(sin)
	return not can_tap("take") and label("taken plate (Cinzel Bold 18)").begins_with("TAKEN BY")


## The rules sheet: from Rules or a tap on the window; the Sin's full card words (the same as a tapped window in a
## match), on the painted panel, all of it on screen at the three supported sizes; Close, or a tap outside it, closes it;
## while it is up the carousel does not move.
func test_rules_sheet() -> void:
	for device in TableScreen.SUPPORTED:
		await screen(device)
		tap("pick")
		for sin in Config.SINS:
			h._on_pick(sin)
			tap("pick_rules")
			await frames(1)
			var want := [sin.capitalize()]
			var keys: Array = [Sins.INFO[sin].t1.key, Sins.INFO[sin].t2.key]
			var k := 0
			for ab in h.sin_card_words(sin, h.seats):
				want.append(ab[0])
				want.append(h.sin_badge(keys[k]))
				want.append(ab[2])
				k += 1
			# Stage 12j: the Sin sheet (no painted panel): the title, then the portrait and a framed panel an ability in a
			# scroll between the title and Close; all of it shows above Close where it fits, else it scrolls
			var sc: ScrollContainer = h.pick_card.find_children("*", "ScrollContainer", true, false).filter(func(c): return c.has_meta("sin_scroll"))[0]
			var close_r: Rect2 = h.btn.pick_rules_close.get_global_rect()
			var sc_r: Rect2 = sc.get_global_rect()
			var t_r: Rect2 = h.pick_texts["rules: Sin name (Cinzel Bold 20)"].get_global_rect()
			var panels: Array = sc.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("ability_panel"))
			var last_end: float = panels[-1].get_global_rect().end.y
			var fits: bool = t_r.end.y <= sc_r.position.y + 0.5 and sc_r.end.y <= close_r.position.y + 0.5 and panels.size() == 2 and (last_end <= sc_r.end.y + 0.5 or h.sin_sheet_fit.scrolls)
			check("%s %s: the rules sheet has the card’s words (%s), the portrait and two framed panels between the title and Close (the panels end %.0f, Close at %.0f, scrolls %s)" % [device, sin, "same" if h.sin_words == " ".join(want) else h.sin_words.left(50), last_end / h.pt_k, close_r.position.y / h.pt_k, str(h.sin_sheet_fit.scrolls)],
				h.pick_rules and h.sin_words == " ".join(want) and fits and off_screen().is_empty())
			tap("pick_rules_close")
	await screen()
	tap("pick")
	tap("pick_rules")
	var at: float = h.pick_x
	h._on_pick_input(_press(true))
	h._on_pick_input(_press(false))
	check("while the sheet is up the carousel takes no swipe", h.pick_rules and h.pick_x == at)
	tap("pick_rules_close_bg")
	check("a tap outside the sheet closes it", not h.pick_rules and can_tap("take"))
	tap("pick_rules")
	tap("take")
	check("Take closes the sheet for the next player", not h.pick_rules and h.picks == ["wrath"])


func _press(down: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = Vector2(10, 10)
	return e


## The short lines past the 8-word mark, for good (Hubris's since 0.38.0e item 12, below): Ben's card on 2026-12-15, "Full agreed wording (Recommended)"
## (MAIN_SCREEN_STAGES.md, "0.38.0d part 3 open points answered"): the Sin pick shows Aura's and Pride's one agreed
## wording (D3, D9), whole. Each is held to its exact line instead; every other line keeps the 8-word mark.
const WORDY := {
	"aura": "Slow a player: on their next roll, one die rolls twice and keeps the lower.",
	"superiority": "The first player who uses an ability on you loses 20.",
	# 0.38.0e item 12, Ben's card 2026-12-17 "'Miss: your roll scores 0.' (Recommended)": the Hubris pick line as he chose it
	"hubris": "Beat the roll before yours: +80. Miss: your roll scores 0.",
}


## Each short line is pick_short's, reads its numbers from the match's config (a tuning change shows at once), says
## "player" (never "rival") and has at most 8 words (WORDY's two: their agreed lines).
func test_power_lines() -> void:
	await screen()
	tap("pick")
	var bad := []
	for sin in Config.SINS:
		h._on_pick(sin)
		for t in ["t1", "t2"]:
			var key: String = Sins.INFO[sin][t].key
			var shown: String = label("power line %s (Garamond 16)" % t)
			if shown != h.pick_short(key, h.s.cfg) or shown == "":
				bad.append("%s: ‘%s’" % [key, shown])
			if shown.to_lower().contains("rival"):
				bad.append("%s says rival" % key)
			if WORDY.has(key):
				if shown != WORDY[key]:
					bad.append("%s: ‘%s’, not the agreed line" % [key, shown])
				continue
			if shown.split(" ", false).size() > 8:
				bad.append("%s: %d words" % [key, shown.split(" ", false).size()])
	check("every short line is pick_short’s, says player and is at most 8 words (%s)" % "; ".join(bad), bad.is_empty())
	# the numbers: each one as the config has it now, then each changed
	var nums := {"strike": ["strike_loss"], "deal": ["deal_pay"], "hubris": ["hubris_win_add"], "superiority": ["superiority_loss"],
		"feast": ["feast_gain"], "bite": ["bite_steal"], "drip": ["drip_under", "drip_gain"]}
	var miss := []
	for key in nums:
		for ck in nums[key]:
			if not h.pick_short(key, h.s.cfg).contains(str(int(Config.DEFAULTS[ck]))):
				miss.append("%s lacks %s %d" % [key, ck, int(Config.DEFAULTS[ck])])
	if not h.pick_short("spark", h.s.cfg).contains("5\u00a0or\u00a06"):   # the group kept whole (D5)
		miss.append("spark lacks 5 or 6")
	check("the lines have the config’s numbers today (%s)" % "; ".join(miss), miss.is_empty())
	var n := 101
	for key in nums:
		for ck in nums[key]:
			h.s.cfg[ck] = n
			n += 1
	h.s.cfg.spark_min = 4
	h._on_pick("wrath")   # a redraw
	var moved := []
	n = 101
	for key in nums:
		var sin := ""
		var t := ""
		for sn in Config.SINS:
			for tt in ["t1", "t2"]:
				if Sins.INFO[sn][tt].key == key:
					sin = sn
					t = tt
		h._on_pick(sin)
		var shown: String = label("power line %s (Garamond 16)" % t)
		for ck in nums[key]:
			if not shown.contains(str(n)):
				moved.append("%s: ‘%s’ lacks %d" % [key, shown, n])
			n += 1
	h._on_pick("wrath")
	if label("power line t1 (Garamond 16)") != "Force a player’s 4,\u00a05\u00a0or\u00a06 to reroll.":
		moved.append("spark: ‘%s’" % label("power line t1 (Garamond 16)"))
	check("a tuning change shows in the lines at once (%s)" % "; ".join(moved), moved.is_empty())


## The living portraits (ui/sin_live.gd, 0.33.0): the tier by device (stepped frames on A10 and older, the shader blend on
## newer phones and off iOS); for each of the seven, its play list and every frame it names load, the timeline plays the
## idle in its order and the gesture exactly as listed (none for Greed: his idle loops forever), no frame shows twice
## running in the idle or where a gesture starts, ends or the timeline repeats, and held it shows idle frame 0; every page
## of the Sin pick is live for its Sin; focus loads only the Sin in view (on a thread) and lets the others go; a Sin with
## no frames falls back to its still.
func test_live() -> void:
	var want := {"iPhone8,1": false, "iPhone9,3": false, "iPhone9,4": false, "iPhone10,1": true, "iPhone17,3": true,
		"iPad6,11": false, "iPad7,6": false, "iPad8,1": true, "iPod9,1": false, "arm64": true}
	var wrong := []
	for m in want:
		if SinLive.blend_for("iOS", m) != want[m]:
			wrong.append(m)
	if not SinLive.blend_for("Android", "Pixel 3") or not SinLive.blend_for("Windows", ""):
		wrong.append("off iOS")
	check("the portraits’ tier by device: step on A10 and older, blend on newer and off iOS (%s)" % ", ".join(wrong), wrong.is_empty())
	var files := {"pride": 30, "gluttony": 30, "sloth": 48, "envy": 48, "lust": 51, "greed": 24}   # Wrath is a puppet (test_puppet); Lust has her old frames again since Stage 11a (24 idle, 27 gesture)
	for sin in Config.SINS:
		if sin == "wrath":
			continue
		var p = SinLive.of(sin)
		p.load_now()
		var bad := []
		# Stage 11a (Ben, after 0.35.0: "The sin animations are still blurry during movement"): the frame due now alone on
		# every tier, never two frames mixed
		var was_tier: String = SinLive.tier
		for tr in ["blend", "step"]:
			SinLive.tier = tr
			p.t = (p.starts[0] if not p.starts.is_empty() else 0) / p.fps + 0.5 / p.fps   # half way between two frames
			var f: Array = p.now()
			if f[2] != 0.0 or f[0] != p.tex_at(int(floor(p.t * p.fps))):
				bad.append("the %s tier mixes frames (%.2f)" % [tr, f[2]])
		SinLive.tier = was_tier
		p.t = 0.0
		if p.broken or not p.ready() or p.frames.size() != files[sin]:
			bad.append("%d of %d frames loaded" % [p.frames.size(), files[sin]])
		var L: int = p.idle.size()
		var G: int = p.gesture.size()
		for j in L:
			if p.idle[j] == p.idle[(j + 1) % L]:
				bad.append("idle shows %s twice" % p.idle[j])
		var seq := []
		for n in p.period + 1:
			seq.append(p.name_at(n))
		if seq[p.period] != seq[0]:
			bad.append("the repeat jumps")
		var n0 := 0
		var k: int = p.resume
		for st in p.starts + [p.period]:
			for j in range(n0, st):
				if seq[j] != p.idle[(k + j - n0) % L]:
					bad.append("idle out of order at %d" % j)
					break
			if st == p.period:
				break
			if seq.slice(st, st + G) != Array(p.gesture):
				bad.append("gesture at %d is not the play list’s" % st)
			for sm in [st, st + G]:
				if seq[sm - 1] == seq[sm]:
					bad.append("%s twice at the seam at %d" % [seq[sm], sm])
			n0 = st + G
			k = p.resume
		if sin == "greed" and (G != 0 or not p.starts.is_empty() or p.period != L):
			bad.append("Greed has a gesture")
		if sin != "greed" and (G == 0 or p.starts.size() < 2):
			bad.append("no gestures")
		if p.still()[0] != p.rest or not p.rest.resource_path.ends_with(p.idle[0]) or p.still()[2] != 0.0:
			bad.append("held is not idle frame 0")
		check("%s’s portrait: %d frames, the play list’s idle (%d) and gesture (%d) in order, %d gestures in %d frames, no doubled frame at a seam, held on %s (%s)" % [sin, p.frames.size(), L, G, p.starts.size(), p.period, p.idle[0], "; ".join(bad.slice(0, 3))], bad.is_empty())
		p.frames.clear()
	SinLive.focused = ""
	# the Sin pick: every page live for its Sin; only the one in view loads, on a thread, and the others let go
	await screen()
	h.animate = true
	tap("pick")
	h._on_pick("wrath")
	var pages_ok := true
	for i in Config.SINS.size():
		var art = h.pick_pages[i].get_child(0)
		if art.get("live_sin") != Config.SINS[i] or not art.live:
			pages_ok = false
	var w = SinLive.of("wrath")
	for f in 600:
		await process_frame
		if w.ready():
			break
	check("every page of the Sin pick is live for its Sin, and Wrath in view loads his layers (%d)" % w.frames.size(), pages_ok and SinLive.focused == "wrath" and w.ready())
	h._on_pick("greed")
	await frames()
	check("on to Greed: Wrath’s frames let go, Greed’s asked for", SinLive.focused == "greed" and w.frames.is_empty())
	h.animate = false
	h._refresh()
	check("with motion off nothing is loaded", SinLive.focused == "" and SinLive.of("greed").frames.is_empty())
	var q = SinLive.of("nosuch")   # one sin_live error is printed here on purpose
	check("a Sin with no frames is marked broken (its window draws its still)", q.broken)


## Wrath's puppet (ui/sin_puppet.gd, Stage 2): his set loads as a puppet (six layers, his still as the rest); built, it
## poses the still at t = 0; the background never moves over the whole timeline; the gestures come and the timeline
## repeats with no jump; a span that is not a whole number of the idle cycles is refused; the step tier poses in steps;
## on the Sin pick the window shows the puppet only while Wrath is in view and moving, sized to the window, and moving;
## held, or on another Sin, there is no puppet node and the window draws the still.
func test_puppet() -> void:
	var w = SinLive.of("wrath")
	w.load_now()
	check("Wrath is a puppet: %d layers loaded, rest is his still (%s)" % [w.frames.size(), w.rest.resource_path if w.rest else "none"],
		w.puppet and not w.broken and w.ready() and w.frames.size() == 6 and w.rest.resource_path.ends_with("sins/wrath_window.png"))
	var n = w.make_puppet()
	check("his puppet builds", n != null)
	if n == null:
		return
	root.add_child(n)
	n.pose(0.0)
	var arms_ok := true
	for a in n.arms:
		if not a[0].position.is_equal_approx(a[1]):
			arms_ok = false
	check("at t = 0 the stack is the still: body unscaled, head and arms on their pivots, the glow at 1.0",
		n.body.scale == Vector2.ONE and n.head.rotation == 0.0 and n.head.position.is_equal_approx(n.head_pivot) and arms_ok
		and is_equal_approx(float(n.glow_mat.get_shader_parameter("bright")), 1.0))
	var moved := 0
	var peak := 0.0
	var head_moved := false
	var steps := int(n.span * 30.0)
	for i in steps:
		var tt: float = i / 30.0
		n.pose(tt)
		if n.bg.transform != n.bg_rest:
			moved += 1
		peak = maxf(peak, n.gesture_amount(tt))
		if absf(n.head.rotation) > 0.001:
			head_moved = true
	check("the background never moves over the whole %d s timeline (%d of %d poses moved it)" % [int(n.span), moved, steps], moved == 0)
	check("he moves: %d gestures, the first at %.1f s, reaching full strength, and the head tilts" % [n.gestures.size(), n.gestures[0] if n.gestures.size() > 0 else -1.0],
		n.gestures.size() > 50 and peak == 1.0 and head_moved)
	n.pose(n.span - 0.0001)
	var end_rot: float = n.head.rotation
	var end_scale: Vector2 = n.body.scale
	n.pose(0.0)
	check("the timeline repeats with no jump (head %.5f to %.5f rad)" % [end_rot, n.head.rotation], absf(end_rot - n.head.rotation) < 0.0005 and end_scale.is_equal_approx(n.body.scale))
	n.free()
	var bad = load("res://ui/sin_puppet.gd").new()
	var spec2: Dictionary = w.spec.duplicate(true)
	spec2.span_s = 845.0
	var err: String = bad.build(spec2, w.frames)
	check("a span that is not a whole number of the idle cycles is refused (%s)" % err, err.begins_with("span_s"))
	bad.free()
	var was: String = SinLive.tier
	SinLive.tier = "step"
	w.t = 1.23
	var st: float = w.puppet_t()
	SinLive.tier = "blend"
	var bl: float = w.puppet_t()
	SinLive.tier = was
	check("the step tier poses in steps of 1/8 s (%.3f), the blend tier on the clock (%.3f)" % [st, bl], is_equal_approx(st, 1.125) and is_equal_approx(bl, 1.23))
	w.frames.clear()
	SinLive.focused = ""
	# on the Sin pick
	await screen()
	h.animate = true
	tap("pick")
	h._on_pick("wrath")
	var art = h.pick_pages[Config.SINS.find("wrath")].get_child(0)
	for f in 600:
		await process_frame
		if art.puppet != null:
			break
	var p0: float = art.puppet.head.rotation if art.puppet else 0.0
	await frames(20)
	var shown: bool = art.puppet != null and art.puppet.get_parent() == art and art.puppet.show_behind_parent
	check("Wrath in view: his window shows the puppet, behind its edge, sized to the window (%s)" % (str(art.puppet.scale) if art.puppet else "none"),
		shown and art.puppet.scale.is_equal_approx(art.size / Vector2(640, 820)))
	check("... and it moves (head %.5f to %.5f rad)" % [p0, art.puppet.head.rotation if art.puppet else 0.0], art.puppet != null and art.puppet.head.rotation != p0)
	var old_puppet = art.puppet
	h._on_pick("greed")
	await frames()
	var art_g = h.pick_pages[Config.SINS.find("wrath")].get_child(0)   # a pick redraws the pages
	check("on to Greed: Wrath’s puppet is gone and his layers let go", not is_instance_valid(old_puppet) and art_g.puppet == null and w.frames.is_empty())
	h._on_pick("wrath")
	h.animate = false
	h._refresh()
	await frames()
	var art2 = h.pick_pages[Config.SINS.find("wrath")].get_child(0)
	check("held (motion off): no puppet, the window draws the still", art2.puppet == null and art2.live_hold and SinLive.focused == "")

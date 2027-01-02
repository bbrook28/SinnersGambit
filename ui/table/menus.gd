## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the menus (0.27.0).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/cpu_practice.gd extends this file.
extends "res://ui/table/shared.gd"



# ---- menus (0.27.0)

func _on_menu() -> void:
	game_menu.visible = true
	_raise(game_menu)
	_refresh()


## Test notes: the card over whatever is on screen; nothing in the match changes.
func _on_notes() -> void:
	notes_card.visible = true
	_raise(notes_card)
	_refresh()


func _on_notes_close() -> void:
	notes_card.visible = false
	_refresh()


## iPhone Duo plan step 1 (build/main_screen/duo/duo_plan_s25.md; Ben's card "First section (Recommended)", 2026-12-19):
## the screen this build runs on, the first section of the Test notes card, so Ben can read the Duo's real numbers on
## his own phone (Apple publishes no point sizes or safe areas for it). Test builds only. The live values are the ones
## safe_insets() and screen_points() use: the window in pixels, the screen's scale, the display's safe rect in pixels.
func screen_now_rows() -> Array:
	if not test_notes:
		return []
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]   # a test stand-in: the device at 3 px a point, its insets from DEVICES
		return screen_rows(Vector2(d.w, d.h) * 3.0, 3.0, Rect2(d.l * 3.0, d.t * 3.0, (d.w - d.l - d.r) * 3.0, (d.h - d.t - d.b) * 3.0))
	var win := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area()) if OS.has_feature("mobile") else Rect2(Vector2.ZERO, win)
	return screen_rows(win, DisplayServer.screen_get_scale(), safe)


## Settings' Reduce motion switch (the in-match Menu's until Stage 12i): flips the game's own setting, saves it, and holds
## or frees the motion at once.
func _on_menu_motion() -> void:
	set_reduce_setting(not reduce_setting)
	_refresh()   # the sheet is filled again with the switch's new state, and what is under it takes the holds


func set_reduce_setting(on: bool) -> void:
	reduce_setting = on
	var c := ConfigFile.new()
	c.load(settings_path)   # keep anything else in it
	c.set_value("motion", "reduce", on)
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])
	_read_reduce_motion()
	_room_sync()


func _load_settings() -> void:
	var c := ConfigFile.new()
	var ok: bool = c.load(settings_path) == OK
	reduce_setting = ok and bool(c.get_value("motion", "reduce", false))
	perf_setting = ok and bool(c.get_value("debug", "perf_readout", false))
	tips_seen = {}
	for k in TIPS:
		if ok and bool(c.get_value("prompts", k, false)):
			tips_seen[k] = true


## Stage 10a: the Test notes card's switch for the performance readout (PerfReadout): saved, and on or off at once.
func set_perf_setting(on: bool) -> void:
	perf_setting = on
	var c := ConfigFile.new()
	c.load(settings_path)   # keep anything else in it
	c.set_value("debug", "perf_readout", on)
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])
	if perf != null:
		perf.set_on(on)


func _on_notes_perf() -> void:
	set_perf_setting(not perf_setting)
	_refresh()   # the card is filled again with the switch's new state


## The screen the player is on, in a word, for the readout's worst frame.
func perf_where() -> String:
	for pair in [[notes_card, "notes"], [pick_card, "Sin pick"], [settings_card, "Settings"], [main_menu, "main menu"], [game_menu, "Menu"], [log_card, "log"], [rules_page, "rules"], [sin_card, "Sin card"], [seat_card, "seat card"], [ledger_card, "ledger card"]]:
		if pair[0] != null and pair[0].visible:
			return pair[1]
	if howto != null and howto.visible:
		return "setup"
	return {"handover": "pass", "turn": "turn"}.get(view, view)


func _on_menu_close() -> void:
	game_menu.visible = false
	_refresh()


## Stage 12i: SETTINGS on the main menu opens the Settings sheet.
func _on_settings() -> void:
	settings_closing = false
	# a close cut short (the main menu left while the sheet went down) leaves its fades part way: the sheet starts whole
	settings_card.modulate.a = 1.0
	for c in settings_card.get_children():
		if c.has_meta("bleed"):
			c.modulate.a = 1.0
	settings_card.visible = true
	_raise(settings_card)
	_refresh()


## Done: the sheet goes back down (its dim fades out), then it is gone; with Reduce Motion it fades; still or headless it
## is gone at once. Taps on it are ignored while it goes.
func _on_settings_done() -> void:
	if not settings_card.visible or settings_closing:
		return
	if not animate or settings_sheet == null or not is_instance_valid(settings_sheet):
		settings_card.visible = false
		_refresh()
		return
	settings_closing = true
	var t := settings_card.create_tween().set_parallel(true)
	if reduce_motion:
		t.tween_property(settings_card, "modulate:a", 0.0, SHEET_OUT_S)
	else:
		for c in settings_card.get_children():
			if c.has_meta("bleed"):
				t.tween_property(c, "modulate:a", 0.0, SHEET_OUT_S)
		t.tween_property(settings_sheet, "position:y", settings_sheet.position.y + settings_sheet.size.y, SHEET_OUT_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(func():
		if not settings_closing:
			return   # opened again while it went (the card is shown afresh by _on_settings)
		settings_closing = false
		settings_card.visible = false
		settings_card.modulate.a = 1.0
		for c in settings_card.get_children():
			if c.has_meta("bleed"):
				c.modulate.a = 1.0
		_refresh())


## The sheet comes in: its dim fades in and the sheet rises from the screen's foot by its own height; with Reduce Motion
## the whole card fades in place.
func _sheet_in() -> void:
	settings_card.modulate.a = 1.0
	if reduce_motion or settings_sheet == null or not is_instance_valid(settings_sheet):
		settings_card.modulate.a = 0.0
		settings_card.create_tween().tween_property(settings_card, "modulate:a", 1.0, ANIM_CARD)
		return
	var t := settings_card.create_tween().set_parallel(true)
	for c in settings_card.get_children():
		if c.has_meta("bleed"):
			c.modulate.a = 0.0
			t.tween_property(c, "modulate:a", 1.0, SHEET_IN_S)
	var home_y: float = settings_sheet.position.y
	settings_sheet.position.y = home_y + settings_sheet.size.y
	t.tween_property(settings_sheet, "position:y", home_y, SHEET_IN_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## How to play from the Menu: as the How to play button was.
func _on_menu_rules() -> void:
	game_menu.visible = false
	_on_help("menu")


## How to play from the main menu.
func _on_main_rules() -> void:
	_on_help("main")


## The safe area (status bar, Dynamic Island, home bar, a notch in landscape), in this viewport's units: the
## display's safe rect in screen pixels, scaled by the stretch. Only on a phone or tablet: a desktop's "safe area" is
## its work area, so a desktop gets none (or fake_safe's iPhone).
func safe_insets() -> Array:
	if not fake_insets.is_empty():
		return fake_insets.duplicate()
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]
		var kd: float = get_parent_area_size().x / float(d.w)   # viewport units a point of this device
		return [d.l * kd, d.t * kd, d.r * kd, d.b * kd]
	if fake_safe:
		var full: Vector2 = get_parent_area_size()
		if full.y < 2.0 * full.x:
			var k_se: float = full.x / 375.0   # a 375x667 pt iPhone SE: the status bar only
			return [0.0, 20.0 * k_se, 0.0, 0.0]
		var k: float = full.x / 393.0   # points of a 393x852 pt iPhone
		return [0.0, 59.0 * k, 0.0, 34.0 * k]
	if not OS.has_feature("mobile"):
		return [0.0, 0.0, 0.0, 0.0]
	var win := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if win.x <= 0 or win.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return [0.0, 0.0, 0.0, 0.0]
	var vp := get_viewport_rect().size
	var kx: float = vp.x / win.x
	var ky: float = vp.y / win.y
	return [maxf(0.0, safe.position.x * kx), maxf(0.0, safe.position.y * ky),
		maxf(0.0, (win.x - safe.end.x) * kx), maxf(0.0, (win.y - safe.end.y) * ky)]


## The one place the safe area is applied: this screen (every page, card and overlay in it) is inset by it, and the
## fills in bleeds reach back out to the screen's edges. Again at every resize and rotation.
## Upright, the side insets are not kept clear: every page uses the screen's full width, centered (Ben's card "Widen every
## page (Recommended)", 2026-12-22). Of the supported sizes only the folded Duo has one upright (84 pt on the right), and
## taps there reach the game (docs/RECEIPTS.md "#51"). Sideways they stay clear (a notch or an island is at the side).
## The folded Duo's camera is in the top right corner of that strip: what sits in the top row stays left of the inset the
## system reports (corner_r, _top_right_in; Ben, 2026-12-22: "It's only on the top right"). Godot 4.7 gives no camera rect
## on iOS (DisplayServer.get_display_cutouts is Android only).
func _apply_safe() -> void:
	var ins := safe_insets()
	var area := get_parent_area_size()
	var was_corner := corner_r
	corner_r = 0.0
	if area.y >= area.x:
		corner_r = ins[2]
		ins[0] = 0.0
		ins[2] = 0.0
	if fake_device != "" or OS.has_feature("mobile"):
		var pt: float = area.x / screen_points(area).x
		ins[1] = maxf(ins[1], EDGE_TOP * pt)
		ins[3] = maxf(ins[3], EDGE_FOOT * pt)
	if not safe_set and ins == [0.0, 0.0, 0.0, 0.0]:
		return   # nothing to keep clear: the screen stays exactly as it is laid out
	if safe_set and ins == [safe_l, safe_t, safe_r, safe_b]:
		if corner_r != was_corner and s != null:
			_refresh()   # only the camera's corner moved: the top row is placed by it
		return
	safe_set = true
	safe_l = ins[0]
	safe_t = ins[1]
	safe_r = ins[2]
	safe_b = ins[3]
	var was := size
	safe_moving = true
	anchor_left = 0.0
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = safe_l
	offset_top = safe_t
	offset_right = -safe_r
	offset_bottom = -safe_b
	safe_moving = false
	for n in bleeds:
		_set_bleed(n)
	if size != was:
		_on_resized()
	_room_sync()
	_place_bars()


## #80: turned end for end (sideways left to sideways right) the window keeps its size, so no resize says the camera is on
## the other side now, and a phone may report its safe rect after the resize: looked at every frame, applied when it moves.
func _watch_safe() -> void:
	var now := DisplayServer.get_display_safe_area()
	if now != safe_seen:
		safe_seen = now
		_apply_safe()


## #80 (Ben's card ""Pass the iPad to" on iPad (Recommended)"): what this device is called where the game says to pass it.
## On iOS the model name is the hardware's ("iPad14,1", "iPhone18,3": drivers/apple_embedded/apple_embedded.mm, get_model).
func device_word() -> String:
	var ipad: bool = IPADS.has(fake_device) if fake_device != "" else OS.get_name() == "iOS" and OS.get_model_name().begins_with("iPad")
	return "iPad" if ipad else "phone"


## How far in from the right edge the top row ends, in layout points: the pages' margin, or clear of a camera in the corner.
func _top_right_in(margin := 16.0) -> float:
	return maxf(margin, corner_r / pt_k)


## A fill that reaches the screen's edges from inside the safe area.
func _bleed(n: Control) -> Control:
	n.set_anchors_preset(Control.PRESET_FULL_RECT)
	n.set_meta("bleed", true)
	bleeds.append(n)
	_set_bleed(n)
	return n


func _set_bleed(n: Control) -> void:
	n.offset_left = -safe_l
	n.offset_top = -safe_t
	n.offset_right = safe_r
	n.offset_bottom = safe_b


## A card or dimmer over everything: a plain holder inside the safe area, its fill reaching the screen's edges.
func _overlay(fill: Color) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var r := ColorRect.new()
	r.color = fill
	c.add_child(_bleed(r))
	return c


## Stage 12j: a reading card's overlay (the seat card, the Sin card, the ledger card, the log): as _overlay, but its fill
## is drawn and takes taps everywhere except over the turn page's Menu (the round's sign, where the card leaves it in view), which stays lit and live over the card (the
## rule Stage 12f built for the action cards with _CardBlock; here the hole is the Menu's own drawn rect, _menu_hole).
func _reading_overlay(fill: Color) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE   # the dim takes the taps (all but the hole's)
	var r := _HoleDim.new()
	r.fill = fill
	r.hole_of = _menu_hole
	c.add_child(_bleed(r))
	return c


## The Menu a reading card leaves open: the turn page's, mid-match (not on the main menu, the win screen or a page that
## has none); null for none.
func _menu_hole() -> Control:
	return help_btn if _on_match() and not sin_card.visible and not log_card.visible else null


## Is the match's own page under the cards? The match log and a Sin's card have their titles where its sign stands: they cover
## it, and it is the Menu again when they close.
func _on_match() -> bool:
	return view == "turn" and s != null and s.phase != Rules.OVER and main_menu != null and not main_menu.visible \
		and help_btn != null and is_instance_valid(help_btn) and help_btn.is_visible_in_tree()


## Stage 12j: while a reading card is the card on top, the turn page's Menu is drawn over it, lit (z_index: drawing only;
## its taps come through the card's _HoleDim); else in its place on the page.
func _menu_over(top: Control) -> void:
	if help_btn == null or not is_instance_valid(help_btn):
		return
	var z: int = 1 if top in [seat_card, ledger_card] and _menu_hole() != null else 0
	for n in _sign_nodes() if help_btn.has_meta("sign") else [help_btn]:
		n.z_index = z


## Everything the sign is drawn with, from the back.
func _sign_nodes() -> Array:
	return [round_plaque, header, final_box, help_btn].filter(func(n): return n != null and is_instance_valid(n))


func _sign_shade(v: float) -> void:
	for n in _sign_nodes():
		n.self_modulate = Color(v, v, v)


## fake_safe: the unsafe zones as translucent red bars over everything.
func _place_bars() -> void:
	if not (fake_safe or fake_device != "") or not is_inside_tree():
		return
	if safe_bars == null:
		safe_bars = CanvasLayer.new()
		safe_bars.layer = 100
		add_child(safe_bars)
		for i in 4:
			var r := ColorRect.new()
			r.color = Color(1, 0, 0, 0.35)
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			safe_bars.add_child(r)
	var g := global_position
	var w := size.x + safe_l + safe_r
	safe_bars.get_child(0).position = Vector2(g.x - safe_l, g.y - safe_t)
	safe_bars.get_child(0).size = Vector2(w, safe_t)
	safe_bars.get_child(1).position = Vector2(g.x - safe_l, g.y + size.y)
	safe_bars.get_child(1).size = Vector2(w, safe_b)
	safe_bars.get_child(2).position = Vector2(g.x - safe_l, g.y - safe_t)
	safe_bars.get_child(2).size = Vector2(safe_l, size.y + safe_t + safe_b)
	safe_bars.get_child(3).position = Vector2(g.x + size.x, g.y - safe_t)
	safe_bars.get_child(3).size = Vector2(safe_r, size.y + safe_t + safe_b)


## The main menu shown again (from a match or a card): its lettering fades in (the room under it stays as it is; the
## room does it, on its clock: Room.letters_in). With Reduce Motion on it is there at once (requirement 56). Not at
## the app's first showing: there the room's entrance brings the lettering in.
func _menu_in() -> void:
	if not animate or reduce_motion or room == null:
		return
	room.letters_in()


## Stage 12j: the main menu shown again from a match (menu_back: Return to main menu, the Menu's and the win screen's
## ways back, leaving practice). The room shows no entrance (Room.no_entrance, the launch keeps it) and the lettering is
## there at once; with motion on or off the menu comes up out of black over MENU_BACK_S. The black takes no taps, so Play
## takes a tap from the first frame. Still or headless there is no fade.
func _menu_back() -> void:
	if room != null:
		room.no_entrance()
	if menu_cover == null:
		menu_cover = ColorRect.new()
		menu_cover.name = "menu_cover"
		menu_cover.color = Color(0, 0, 0)
		menu_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_bleed(menu_cover))
		move_child(menu_cover, main_menu.get_index() + 1)   # over the main menu, under every card
	menu_cover.visible = animate
	if not animate:
		return
	menu_cover.modulate.a = 1.0
	var t := menu_cover.create_tween()
	t.tween_property(menu_cover, "modulate:a", 0.0, MENU_BACK_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func(): menu_cover.visible = false)


## Press feedback, the one helper for the main menu's four tappable things (Play, the three links). The look is the
## room's (Room.press: the dice and the lettering are drawn there), changed in this call, so
## in the same frame as the touch. touch: this is the touch down itself, which also asks for the press sound and haptic.
## down false: let go, or the finger slid off the tap area (nothing else happens then).
func _press(slot: String, down: bool, touch := false) -> void:
	if touch:
		_feedback("press", PRESS_BUZZ_MS)
	if room != null:
		room.press(slot, down)


## Wires a tap area of the main menu to the press feedback. BaseButton.button_down and button_up are the engine's
## signals for the touch down and the release (checked in the installed 4.7.2); a button that is off emits neither.
## The motion in between says whether the finger is still on it (the button gets it until the release).
func _press_wire(b: Button, slot: String) -> void:
	b.button_down.connect(func():
		press_slot = slot
		_press(slot, true, true))
	b.button_up.connect(func():
		if press_slot == slot:
			press_slot = ""
		_press(slot, false))
	b.gui_input.connect(func(ev: InputEvent):
		if press_slot == slot and ev is InputEventMouseMotion:
			_press(slot, Rect2(Vector2.ZERO, b.size).has_point(ev.position)))


## The one helper for a sound and a haptic (the home screen's and, since Stage 8, the table's): the sound with its
## pitch varied by vary and at db, the haptic for ms on a phone. Counted, so a test can tell a touch asks once.
## dice: one of the dice sounds added in Stage 8 (_dice_fx), played only while SOUND_ON is on (Stage 8f: the home
## screen's and the room's sounds are not switched). Returns the sound's player (null for none), freed when it ends.
func _feedback(sound: String, ms := 0, vary := 0.05, db := 0.0, dice := false) -> AudioStreamPlayer:
	fx_n += 1
	fx_last = [sound, ms]
	fed.emit(sound, ms, db)
	var p: AudioStreamPlayer = null
	if SFX.has(sound) and (SOUND_ON or not dice):
		p = AudioStreamPlayer.new()
		p.stream = SFX[sound]
		p.pitch_scale = 1.0 + randf_range(-vary, vary)
		p.volume_db = db
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()
	if ms > 0 and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
	return p


## A dice sound of the turn screen (Stage 8: the roll, a landing, a tick, Purgatory's hit) and its haptic: silent while
## SOUND_ON is off (Stage 8f, Ben's card "Keep home sounds"), the haptic asked for either way.
func _dice_fx(sound: String, ms := 0, vary := 0.05, db := 0.0) -> AudioStreamPlayer:
	return _feedback(sound, ms, vary, db, true)


## The version line as the room has its lettering now (the room calls this each time it applies its clock): the
## entrance fades the lettering in, the throw fades it out, a menu shown again fades it in.
func _menu_look() -> void:
	if room == null or menu_version == null or not is_instance_valid(menu_version):
		return
	menu_version.modulate.a = room.links_alpha()   # on Play it goes with the links (Ben's card, #64: "With the links (Recommended)")
	# 0.38.0c: the Settings sheet stands SETTINGS_FOOT over the safe bottom (fault 15), so the version line, at the
	# screen's foot, would show half cut under its rim: it is hidden while the sheet is up (requirement 149)
	# ... and there is none on a screen with no strip for it (Room.layout)
	menu_version.visible = (settings_card == null or not settings_card.visible) and bool(room.table.get("version", true))


## A sound the room says is due (the dice thrown on Play: since Stage 11a the menu's dice make no sound before Play):
## played only while the main menu is what is on top (a card over it is read in quiet).
func _on_room_cue(sound: String, db: float) -> void:
	if main_menu.visible and not (notes_card.visible or rules_page.visible or confirm_card.visible or log_card.visible or game_menu.visible or settings_card.visible):
		_feedback(sound, 0, 0.05, db)


## Play: with motion on the Master first conjures the dice and throws them (a haptic at the release of the touch; Room's
## RELEASE_S, then PUSH_S as its camera pushes in; the room ends its entrance first), then the menu goes; else at once. Touches are held off
## for the throw. When nothing may move (Reduce Motion, still, headless) there is no throw to see, but its haptic and
## the roll's sound are asked for all the same, at the release (Ben, 2026-12-01: "Reduce Motion should only remove
## movement, never sound or haptics").
## With a match saved (Stage 10b3; Ben's card, 2026-12-08: "Play opens a choice card (Rec.)"), Play first asks Continue
## match or New match (_ask_saved), and the throw follows the choice.
func _on_play() -> void:
	if saves and play_then == "" and not confirm_card.visible and can_continue():
		_ask_saved()
		return
	if saves and play_then == "" and not confirm_card.visible:
		# Stage 10e: a practice left part way comes back ("Practice match: You stopped at lesson n of 7"); a phone that
		# has never answered "New here?" is asked once (Ben's card "New here? on the first Play, plus a pill on How to
		# play (Rec.)")
		var pg := Practice.saved(self)
		if not pg.is_empty():
			_ask_practice_back(int(pg.lesson))
			return
		if not practice_offered():
			_ask("New here?", "Learn the game in a practice match against three CPU players. It takes about 4 minutes.", "Practice match", _on_new_here.bind(true), "Not now", _on_new_here.bind(false), "main")
			return
	_throw()


## "New here?" answered either way: it is not asked again ([practice] offered in settings_path).
func _on_new_here(yes: bool) -> void:
	_set_setting("practice", "offered", true)
	play_then = "practice" if yes else ""
	if not yes:
		confirm_card.visible = false
	_throw()


func practice_offered() -> bool:
	var c := ConfigFile.new()
	return c.load(settings_path) == OK and bool(c.get_value("practice", "offered", false))


## The practice left part way: Continue practice (gold) or Start a real match (its save goes).
func _ask_practice_back(lesson_n: int) -> void:
	_ask("Practice match", "You stopped at lesson %d of %d: %s." % [lesson_n, Practice.LESSONS, Practice.NAMES[lesson_n]], "Continue practice", _on_practice_back.bind(true), "Start a real match", _on_practice_back.bind(false), "main")


func _on_practice_back(yes: bool) -> void:
	if yes:
		play_then = "practice"
	else:
		Practice.clear()
		confirm_card.visible = false
	_throw()


## One key of settings_path set and saved, keeping the rest of the file.
func _set_setting(section: String, key: String, v) -> void:
	var c := ConfigFile.new()
	c.load(settings_path)
	c.set_value(section, key, v)
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])


## The saved match's choice card: Continue match (gold, the one thing to press) or New match.
func _ask_saved() -> void:
	_ask("Saved match", "A match is under way on this %s." % device_word(), "Continue match", _on_continue_saved, "New match", _ask_new_match, "main")


func _on_continue_saved() -> void:
	play_then = "continue"
	_throw()


## New match (Ben's card, 2026-12-08: "Ask first (Rec.)"): the save goes only once this is confirmed; Back returns to the
## choice card.
func _ask_new_match() -> void:
	_ask("Start a new match?", "This ends your saved match.", "New match", _on_new_match, "Back", _ask_saved)


func _on_new_match() -> void:
	MatchSave.clear()
	play_then = "new"
	_throw()


## Play's throw (with motion on), then _play_now.
func _throw() -> void:
	if room != null and room.running:
		if menu_block == null or not is_instance_valid(menu_block):
			menu_block = Control.new()
			menu_block.set_anchors_preset(Control.PRESET_FULL_RECT)
			menu_block.mouse_filter = Control.MOUSE_FILTER_STOP
			main_menu.add_child(menu_block)
			_feedback("", THROW_BUZZ_MS)
			room.push_in()
		return
	_feedback("", THROW_BUZZ_MS)
	_feedback("dice_roll")
	_play_now()


func _play_now() -> void:
	if menu_block != null and is_instance_valid(menu_block):
		menu_block.queue_free()
	menu_block = null
	var then := play_then
	play_then = ""
	if then == "continue" and continue_match():
		room.end_push()
		return
	if then == "practice":
		start_practice(Practice.saved(self))   # at its saved step (Continue practice), else from the start (New here?)
		room.end_push()
		return
	if fresh and (people != people_default or (people_default < 4 and seats != 4)):
		# Stage 13d2: setup opens at the default count of people (1 in the game: ui/main.gd), on a 4-seat table
		people = people_default
		if people_default < 4:
			seats = 4
		new_match()
	main_menu.visible = false
	_refresh()
	room.end_push()


## The room follows this screen: the safe zones it lays out from, whether anything may move (not while still, headless
## or with Reduce Motion on), and whether it is on screen at all. (Its held sounds, for Reduce Motion, went in Stage 11a
## with the entrance's and the rattle's dice sounds: Play's throw keeps its sound and haptic held, _throw.)
func _room_sync() -> void:
	if room == null:
		_table_live_sync()
		return
	var full := size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var real: float = full.x / screen_points(full).x   # as _fill_main: a unit of the phone's own points
	room.set_safe(safe_t, safe_b, real)
	room.set_hold(not animate or reduce_motion)
	# off while the Sin pick covers it: nothing of it would show, so it is not drawn or moved, and its Master's bow keeps
	# its place for when it is shown again (Room.bow_pos)
	var choosing: bool = picking and pick_card.visible
	room.set_active(main_menu.visible and not choosing)
	if choosing and (not animate or reduce_motion):
		SinLive.focus("")   # the portraits' frames let go when nothing moves
	_table_live_sync()


## Stage 9: the turn screen's moving window (table_live, set by _arch_window). While the Sin pick is not up, the Sin
## whose frames are in memory is the active seat's when it may move (not still, headless, Reduce Motion, or under the
## main menu), else none: only one Sin's frames are ever loaded (SinLive.focus). A flip of Reduce Motion (the Menu's
## switch) holds or frees the window on the page as it is, without a redraw.
func _table_live_sync() -> void:
	if picking and pick_card.visible:
		return   # the Sin pick focuses the Sin in view itself
	var moves: bool = table_live != "" and animate and not reduce_motion and not (main_menu != null and main_menu.visible)
	SinLive.focus(table_live if moves else "")
	var w: Control = table_live_win.get_ref() if table_live_win != null else null
	if w != null:
		w.live_hold = not moves
		w.queue_redraw()


## Ask first; go on with then. title and words say what will happen. no and no_then: the other button's words and what
## it does (by default Keep playing, which closes the card); yes_kind: the go-on button's kit piece.
func _ask(t: String, words: String, yes: String, then: Callable, no := "Keep playing", no_then := Callable(), yes_kind := "danger") -> void:
	confirm_words = [t, words, yes, no, yes_kind]
	confirm_then = then
	confirm_no_then = no_then
	confirm_from_menu = game_menu.visible
	game_menu.visible = false   # the Menu is hidden while the confirm card is up
	confirm_card.visible = true
	_raise(confirm_card)
	_refresh()


func _on_confirm_yes() -> void:
	confirm_card.visible = false
	game_menu.visible = false
	var then := confirm_then
	confirm_then = Callable()
	if then.is_valid():
		then.call()


func _on_confirm_no() -> void:
	confirm_card.visible = false
	if confirm_no_then.is_valid():
		var then := confirm_no_then
		confirm_no_then = Callable()
		then.call()
		return
	if confirm_from_menu:
		game_menu.visible = true
		_raise(game_menu)
	_refresh()

func _ask_restart() -> void:
	_ask("Restart the match?", "The players and Sins stay the same, and everyone starts over. " + LEAVE, "Restart", restart_match)


## The Menu's Return to main menu (Stage 12i; Ben's card after 12h, "Save it, Continue (Rec.)"): no confirm. A match
## under way on a screen that saves is saved (the save a relaunch resumes, ui/match_save.gd) and left as it is: the main
## menu's Play then offers Continue match or New match (_ask_saved), as after a relaunch. Its log is not the last
## match's (the match is not over), so Last match keeps what it had. Anything else (a finished match, the practice's
## own Menu has Leave practice instead, a screen that does not save) ends the match as before (to_main_menu). A save
## that cannot be written is logged by MatchSave.write and the match is ended as before, never left half saved.
func return_to_main() -> void:
	if saves and practice == null and match_under_way() and MatchSave.write(self):
		cpu_seats = []   # Stage 13d: the saved match keeps its seats' kinds (Continue puts them back); the table under the menu has none
		new_match()
		menu_back = true
		main_menu.visible = true
		_refresh()
		return
	to_main_menu()


## Restart: the same seats and Sins, from the start. The log is kept as the last match's.
func restart_match() -> void:
	save_clear()
	_keep_log()
	var sins_now: Array = s.seats.map(func(q): return q.sin)
	new_match(sins_now, false, picked)
	_open_cpu_match()   # Stage 13d2: the same people and CPUs (cpu_seats kept); with one person no pass page


## Back to Sin selection: the How to play card with the players and the Sins to choose.
func to_sin_selection() -> void:
	save_clear()
	_keep_log()
	if s != null:
		people = people_now()   # Stage 13d2: setup shows the match's people again; its CPUs are set at the next start
	cpu_seats = []
	new_match()


## The main menu, over a fresh Sin selection (Play shows it).
func to_main_menu() -> void:
	save_clear()
	_keep_log()
	cpu_seats = []   # Stage 13b: the next match is people only until a CPU match is started again
	new_match()
	menu_back = true
	main_menu.visible = true
	_refresh()


## Sin selection's Main menu: nothing has been played yet, so no confirm unless a match was under way.
func _ask_main_from_sins() -> void:
	to_main_menu()


## Before the first turn: deal the Sins at random, one each (a test's fixed Sins stay as they are), and show the table.
func _on_deal() -> void:
	if fresh:
		_seat_cpus()   # Stage 13d2: CPUs in the seats after the people's
		new_match([], false)
		_open_cpu_match()


## Before the first turn: the players pick their Sins instead, the phone passed in seat order.
func _on_pick_sins() -> void:
	if not fresh:
		return
	picking = true
	picks = []
	_raise(pick_card)   # How to play may sit above it (opened from the main menu or the Menu): the picker goes on top
	_refresh()


## The Sin pick shows this Sin (a taken one too: its window is dimmed and Take is off). At once, with no slide (the
## arrows and a swipe slide there through _pick_go).
func _on_pick(sin: String) -> void:
	if not picking or not Config.SINS.has(sin):
		return
	pick_sel = sin
	_refresh()


## Take the Sin tapped. The last pick starts the match.
func _on_take_sin() -> void:
	if not picking or pick_sel == "" or picks.has(pick_sel):
		return
	picks.append(pick_sel)
	pick_sel = ""
	pick_rules = false
	if picks.size() == setup_people():
		# Stage 13d2: every person has picked; the CPUs' Sins are dealt at random from the ones left
		var left: Array = Config.SINS.filter(func(q): return not picks.has(q))
		var all: Array = picks + Rules.deal_from(rng, left, seats - picks.size())
		_seat_cpus()
		new_match(all, true, true)
		_open_cpu_match()
	else:
		_refresh()


func _on_pick_back() -> void:
	picking = false
	picks = []
	pick_sel = ""
	pick_rules = false
	_refresh()


func _on_sin(i: int) -> void:
	var sn: String = s.seats[i].sin
	if not Sins.INFO.has(sn):
		return
	sin_show = ["%s: %s" % [seat_name(i), sin_name(i)], sn]
	sin_card.visible = true
	_refresh()


func _on_close() -> void:
	sin_card.visible = false
	_refresh()


func _on_roll() -> void:
	# Hubris or Glance armed: they are used as the roll is made
	glance_from = []
	if not act.is_empty() and act.by == s.turn and act.key == "glance":
		var gp := Rules.glance_pick(s, s.turn)
		if not gp.is_empty():
			glance_from = [gp[0], s.seats[gp[0]].last_roll[gp[1]]]   # whose die it copies, and its face (roll_line)
	if not act.is_empty() and act.by == s.turn and ["hubris", "glance"].has(act.key):
		_step()
	_clear_flash()
	roll_before = s.seats[s.turn].points
	big_turn = -1   # a new roll: its own count (_count_score) shows it first
	roll_purg = s.seats[s.turn].purgatory
	var first: bool = log.entries.is_empty()
	var r: Dictionary = Rules.roll(s)
	if r.is_empty():
		return
	if first and practice == null:
		last_log = null   # a new match's first roll: the last match's log goes (not the practice's: Stage 10e)
	event = ""
	shares[s.turn] = ["", 0]
	swap_refused = []
	if r.get("pending", false):
		swap_refused = refused_swaps(s.turn, false)
		note = "You rolled %s." % faces_text(r.faces)
		last_r = {}
	else:
		note = roll_note(r)
		last_r = r
		_log_roll(r)
		flash_line = roll_line(r)
	turn_steps = []
	dice_swapped = false   # these are rolled
	roll_after = s.seats[s.turn].points
	_refresh()


## Lust scores the roll without swapping.
func _on_settle() -> void:
	if s.phase != Rules.SWAP:
		return
	_clear_flash()
	var r: Dictionary = Rules.settle(s)
	last_r = r
	note = roll_note(r) + _log_refused(s.turn, swap_refused, roll_before)
	_log_roll(r)
	flash_line = roll_line(r)
	roll_after = s.seats[s.turn].points
	_refresh()


func _on_buy() -> void:
	_clear_flash()
	var before: int = s.seats[s.turn].points
	var snap := _points()
	if Rules.buy(s, 1):
		note = "You bought a die for %d. You roll it from your next turn." % int(s.cfg.die_cost)
		event = ""
		_log(s.turn, "bought a die for %d" % int(s.cfg.die_cost), before, snap)
		_turn_step("Buy a die", s.seats[s.turn].points - before, "You roll it from your next turn.", false, [["button", "buy", s.seats[s.turn].points - before]])
		flies.append({"from": "pot", "to": "bought", "face": 0})
	_refresh()


## Stage 12b: a card is up over the table (the Menu, its confirm, the log, How to play, a Sin's, a seat's or the ledger
## card, Test notes). The practice's rival waits while one is (practice.gd, _quiet_for_rival), so none outlives a turn.
func cards_up() -> bool:
	for c in [game_menu, confirm_card, rules_page, log_card, sin_card, seat_card, ledger_card, notes_card]:
		if c != null and c.visible:
			return true
	return false


## Stage 12b (Ben after 0.36.0: "Certain cards are persisting between turns and only go away once dismissed"): the cards
## that belong to a turn close when it ends: a seat's card, a Sin's card and the ledger card, and what they would be
## filled from. (The target, Hubris and choice cards are built from act, the awakening's from awaken_state, and go
## with the turn; the Menu and the cards opened from it are not a turn's.)
func _close_turn_cards() -> void:
	for c in [seat_card, sin_card, ledger_card]:
		if c != null:
			c.visible = false
			c.modulate.a = 1.0
	seat_show = -1
	sin_show = []


func _on_pass() -> void:
	if Rules.owes(s):
		push_error("End turn was asked for while seat %d still has a fall to pay for" % s.turn)
		return
	_close_turn_cards()
	_clear_flash()
	act = {}
	arrivals = []
	var loans_before: Array = s.loans.duplicate()
	if Rules.pass_turn(s):
		returned = ""
		for l in loans_before:
			if not s.loans.has(l):
				returned += ("" if returned == "" else " ") + ("Your die came back." if l.owner == lone_human() else "%s’s die went back to them." % seat_name(l.owner))
				_news(l.owner, {"by": l.taker, "you": "Your die came back from %s" % seat_name(l.taker), "they": "Their die came back from %s" % seat_name(l.taker), "tag_you": "Your die came back from %s" % seat_tag(l.taker), "change": ""})
		view = "handover"
		note = ""
		event = ""
		last_r = {}
		if s.phase == Rules.OVER:
			# the round has ended with someone on the goal: the match is over (0.25.0), won or drawn (Stage 10b)
			view = "turn"
			if not s.draw.is_empty():
				var top: int = s.seats[s.draw[0]].points
				log.add(s.round_number, " and ".join(s.draw.map(func(i): return who(i))), "draw at the end of round %d, tied on %d points: no one wins" % [s.round_number, top], 0, top)
			else:
				var w: int = s.winner
				log.add(s.round_number, who(w), "wins at the end of round %d with %d points" % [s.round_number, s.seats[w].points], 0, s.seats[w].points)
			_keep_log()
		elif s.given_to >= 0:
			_tell_last_die(s.given_to)
	if practice != null and view == "handover":
		_on_ready()   # Stage 10e: the practice has no pass page: the next turn opens at once
		return
	if view == "handover" and (s.seats[s.turn].cpu or lone_human() == s.turn):
		# a CPU's turn, or the only person's: the phone stays where it is and the turn opens at once (Stage 13b). A person's
		# turn after a CPU's has the page when two or more play: someone else held the phone last (#98; continue_match too)
		_on_ready()
		save_now()
		return
	_refresh()
	if s.phase == Rules.OVER:
		save_clear()
	else:
		save_now()   # after each turn (Ben's card, 2026-12-08)


## A trip to Purgatory in Danse Macabre is paid for ("die" or "points"): the die burns away on its button and the row comes
## back without it; the points are a row of the score ledger, popping from their button. Then End turn is back.
func _on_toll(how: String) -> void:
	var r: Dictionary = Rules.pay_toll(s, how)
	if r.is_empty():
		return
	_clear_flash()
	var leaving := _toll_take()
	if how == "die":
		log.add(s.round_number, who(s.turn), "gave the Master a die", 0, s.seats[s.turn].points)
		if leaving != null:
			flies.append({"from": "price", "to": "none", "face": r.face})   # it burns on its button
	else:
		log.add(s.round_number, who(s.turn), "gave the Master %d points" % r.lost, -int(r.lost), s.seats[s.turn].points)
		_turn_step(TOLL_ROW, -int(r.lost), "The Master took %d points." % r.lost, false, [["price", 0, -int(r.lost)]])
	if s.seats[s.turn].cpu:
		flash_line = "The Master took %s from %s." % ["a die" if how == "die" else "%d points" % r.lost, seat_name(s.turn)]
	_refresh()
	_toll_leave(leaving, how)


## The last-place die (Rules.last_place_die) as its round begins: "+1 die" on the player's window and the hint line, until
## the next action, a line on their next pass page, and the match log.
func _tell_last_die(i: int) -> void:
	hit_by = -1   # no player's doing, so it shows on their own turn too
	flash[i] = "+1 die"
	if not (s.seats[s.turn].purgatory and not s.seats[s.turn].cpu):   # a person in Purgatory is told how to get out instead
		flash_line = "The Master has gifted you a die." if i == lone_human() else "The Master has gifted %s a die." % seat_name(i)
	_news(i, {"by": -1, "you": "The Master has gifted you", "they": "The Master has gifted them", "tag_you": "The Master has gifted you", "change": "+1 die"})
	log.add(s.round_number, who(i), "the Master has gifted them a die", 0, s.seats[i].points)


func _on_back() -> void:
	view = "turn"
	act = {}
	_refresh()


## Start an ability: by is the seat using it (the turn player, or Wrath out of turn); preset: choices already made.
func _on_ability(key: String, by: int, preset := {}) -> void:
	# a second tap on the armed ability's own button cancels it
	if not act.is_empty() and act.key == key and act.by == by and view == "turn":
		_on_back()
		return
	_clear_flash()
	act = {"key": key, "by": by, "args": preset.duplicate(), "back": "turn"}
	if key == "grasp":
		# one thing to copy: it is armed at once; more: the choices take the bottom button's place
		var can := _grasp_options()
		if can.size() == 1:
			act.args["key"] = can[0]
	view = "turn"
	_refresh()


## What Jealous Grasp can copy now.
func _grasp_options() -> Array:
	var out := []
	for k in Rules.grasp_seen(s):
		if Rules.block(s, "grasp", {"key": k}) == "":
			out.append(k)
	return out


## A window tapped: a target while an ability is armed; with nothing armed on the turn screen, the seat card (Stage 10d,
## Ben's card "Seat card on a portrait (Rec.)"); else the Sin's card.
func _on_window(i: int) -> void:
	if cpu_turn() and not person_acting():
		# Stage 13b: while a CPU plays, a window only opens that seat's card (the CPU waits while it is up); a person's
		# Spark armed out of turn aims by the window as on any turn
		if view == "turn" and s.phase != Rules.OVER and Sins.INFO.has(str(s.seats[i].sin)):
			seat_show = i
			seat_card.visible = true
			_refresh()
		return
	var info := _arm_info(i)
	if info.get("target", false):
		_on_target(i)
	elif act.is_empty() and view == "turn" and s.phase != Rules.OVER and Sins.INFO.has(str(s.seats[i].sin)):
		seat_show = i
		seat_card.visible = true
		_refresh()
	else:
		_on_sin(i)


## Feast and Superiority (and a Grasp copy of Feast or Slow Drip): the second tap, on Confirm.
func _on_confirm() -> void:
	if act.is_empty():
		return
	if act_key() == "feast":
		act.args["index"] = _feast_die(act.by)
	_step()


## The die Feast gives: the lowest scoring one.
func _feast_die(seat: int) -> int:
	var roll: Array = s.seats[seat].last_roll
	var best := -1
	for j in roll.size():
		if Rules.face_score(s.cfg, roll[j]) > 0 and (best < 0 or roll[j] < roll[best]):
			best = j
	return best


## The die Spark of Rage rerolls: the target's 6, else their 5.
func _spark_die(t: int) -> int:
	var roll: Array = s.seats[t].last_roll
	var best := -1
	for j in roll.size():
		if roll[j] >= int(s.cfg.spark_min) and (best < 0 or roll[j] > roll[best]):
			best = j
	return best


## The face Spark of Rage would reroll for the player using it: the highest 5 or 6 among the players it can target.
func _spark_face() -> int:
	var best := int(s.cfg.spark_min)
	for t in s.seats.size():
		if t == s.turn or s.seats[t].last_roll.is_empty():
			continue
		if s.seats[s.turn].sin == "wrath" and Rules.block(s, "spark", {"target": t}) != "":
			continue   # Wrath's own row: only the players Spark can reach now (a Grasp copy reads the dice shown)
		var j := _spark_die(t)
		if j >= 0:
			best = maxi(best, s.seats[t].last_roll[j])
	return best


## A change to the turn player's points after their roll: a row of the score ledger (Stage 7e B1; Stage 8g).
## why (Stage 10d): what it was, in a sentence, for the ledger card ("You roll it from your next turn.").
## used: an ability the turn player used, which keeps its row at 0 (0.38.0c fix round, F3: every ability used this turn
## has its own row, one whose cost nets its gain to 0 included); any other change of 0 leaves no row.
## parts (0.38.0d, the pops): where the change happened, each [source, ref, amount], the amounts adding up to change:
## ["seat", n, a] (to or from Player n+1), ["button", key, a] (the token paid with), ["die", index, a] (Feast's die).
## A row of 0 with no parts was free (the ledger card says "Free").
func _turn_step(label: String, change: int, why := "", used := false, parts: Array = []) -> void:
	if (change != 0 or used) and (s.phase == Rules.GAMBIT or s.phase == Rules.END):
		var sum := 0
		for p in parts:
			sum += int(p[2])
		if sum != change:
			push_error("the pops: %s's parts %s add up to %d, the change is %d" % [label, str(parts), sum, change])
			parts = [["button", "", change]] if change != 0 else []
		turn_steps.append([label, change, why, parts])


## 0.38.0c fix round (F3): what an armed Pride's Superiority took from the turn player, its own row of the ledger
## ("Superiority −20"), never folded into the ability's row. lost: r.superiority_lost when the turn player used it.
func _superiority_step(lost: int, pride: int) -> void:
	if lost > 0:
		_turn_step(SUPERIORITY_ROW, -lost, "Superiority took %d from %s." % [lost, name_to(s.turn)], false, [["seat", pride, -lost]])


## 0.38.0d (the pops): where an ability's change to the turn player's points happened, as _turn_step's parts. by: who
## used it; change: the turn player's change, Superiority's loss left out (its own step); cost: what the token cost them.
## The cost pops on the token paid with; the rest on Feast's die, on the seat it came from (the target, or the one who
## used it out of turn: another player's Spark), else on the token.
func step_parts(r: Dictionary, k: String, by: int, change: int, cost: int) -> Array:
	if change == 0 and cost == 0:
		return []
	if by != s.turn:
		return [["seat", by, change]]
	var out: Array = []
	var key: String = str(act.key) if not act.is_empty() else str(r.get("key", k))   # the token tapped (Grasp for its copies)
	if cost > 0:
		out.append(["button", key, -cost])
	var rest: int = change + cost
	if rest != 0:
		if k == "feast":
			out.append(["die", -1, rest])   # where its die burns away (the tray's open place, _pop_from)
		elif r.has("target") and int(r.target) >= 0 and int(r.target) != s.turn:
			out.append(["seat", int(r.target), rest])
		else:
			out.append(["button", key, rest])
	return out


## The score ledger's rows (Stage 8g; Ben's cards "A: ledger (Rec.)" and "19–20 pt, bone (Rec.)"): the roll first
## ("Roll", +150), then each later change to the turn player's points this turn, in order ("Feast" +90, "Buy a die" −50).
## The roll's own bonus is part of the Roll row (it equals the big number) and is said in a note under it ("incl. Slow
## Drip +40"), as are Slowed and Out of Purgatory, so the rows still add up to the total. Returns {rows: [[label,
## change]], note, from, total}. The sums check: from and the rows must make the player's points; if they do not, it
## says so in the log and the total is the player's real points (the rows then do not add up, and the check says so).
func ledger(i: int) -> Dictionary:
	var p = s.seats[i]
	var rows: Array = [["Roll", roll_after - roll_before]]
	var run: int = roll_after
	for st in turn_steps:
		rows.append([str(st[0]), int(st[1])])
		run += int(st[1])
	if run != p.points:
		push_error("the score ledger: from %d the rows add up to %d, the player has %d (%s)" % [roll_before, run, p.points, str(turn_steps)])
	return {"rows": rows, "note": _roll_note(i), "from": roll_before, "total": p.points}


func _clear_flash() -> void:
	cpu_aim = -1
	flash = {}
	flash_line = ""


func _on_grasp_key(key: String) -> void:
	act.args["key"] = key
	_step()


func _on_target(i: int) -> void:
	var k := act_key()
	act.args["target"] = i
	if k == "whisper":
		# the best swap with this player, taken for you (0.29.0)
		var best := Rules.whisper_best(s, act.by, i, act.key == "grasp")
		if best.is_empty():
			act.args.erase("target")
			_refresh()
			return
		act.args["mine"] = best[0]
		act.args["theirs"] = best[1]
	elif k == "spark":
		act.args["index"] = _spark_die(i)
	_step()   # a CPU hit by a Strike or a Cut a Deal answers on its card (cpu_choosing; ui/cpu_play.gd _answer)


func _on_choice(c: String) -> void:
	act.args["choice"] = c
	_step()


func _on_die(seat: int, index: int) -> void:
	if cpu_turn():
		return   # Stage 13b: a die is not a person's to tap while a CPU plays
	var a: Dictionary = act.args
	match act_key():
		"spark", "glance":
			a["target"] = seat
			a["index"] = index
		"feast":
			a["index"] = index
	_step()


## Are all the choices made?
func act_complete() -> bool:
	var a: Dictionary = act.args
	var needs: Array = Rules.NEEDS[act.key].duplicate()
	if act.key == "grasp" and a.has("key"):
		needs += Rules.NEEDS[a.key]
	for k in needs:
		if not a.has(k):
			return false
	return true


## After each choice: ask the next one, or use the ability.
func _step() -> void:
	if not act_complete():
		_refresh()
		return
	var whisper: bool = act.key == "whisper"
	var by: int = act.by
	var args := act_args()
	var pts := []
	var rolls_before := []
	var dice_before := []
	for q in s.seats:
		pts.append(q.points)
		rolls_before.append(q.last_roll.duplicate())
		dice_before.append(q.dice)
	# a Whisper copied by Jealous Grasp: what it refuses is read before the swap changes the dice
	var copy_refused: Array = refused_swaps(by, true) if act.key == "grasp" and str(args.get("key", "")) == "whisper" else []
	# 0.38.0d (the pops): what the token itself costs the turn player, read before it is paid
	var cost_paid: int = Rules.cost_now(s, by, act.key) if by == s.turn and Sins.tier(act.key) == 2 else 0
	var r: Dictionary = Rules.use(s, act.key, args)
	if r.is_empty():
		var why: String = Rules.block(s, act.key, args)
		event = "Nothing happened: %s" % why
		_log(by, "tried %s: refused. %s" % [Sins.ability_name(act.key), why], pts[by])
	else:
		dice_swapped = ["whisper", "glance"].has(str(r.get("copied", act.key)))   # by the ability used, a Grasp copy's too
		event = event_line(r)
		if r.get("free", false):
			event = event.replace(Sins.ability_name(act.key), Sins.ability_name(act.key) + " (free)")
		var words := event.trim_prefix(who(by) + " ")
		if whisper:
			# Lust's swap, then the roll it settled: what the swap added is the score less the unswapped roll's.
			note = roll_note(r) + _log_refused(by, swap_refused, pts[by])
			last_r = r
			# the 50 a swap on a falling roll costs (Stage 11d1) and what an armed Superiority took are the swap's own line;
			# the roll's line has what the roll scored, which is what BEST on the win page reads
			var lost_w: int = int(r.get("paid", 0)) + int(r.get("superiority_lost", 0))
			log.add(s.round_number, who(by), words, -lost_w, pts[by] - lost_w)
			var plain: Array = r.faces.duplicate()
			plain[args.mine] = r.gave
			var paid_w: int = int(r.get("paid", 0))
			var keep_before: int = roll_before
			roll_before = pts[by] - lost_w   # the roll's own log line counts from after them
			var roll_r: Dictionary = r.duplicate()
			roll_r["tribute"] = r.get("roll_tribute", {})
			_log_roll(roll_r, r.scored - (0 if Rules.falls(s.cfg, plain) else Rules.score(s.cfg, plain)))
			roll_before = keep_before
			_tribute_show(r.get("tribute", {}), by, Sins.ability_name("whisper"))
			# the swap settled the roll: Roll is the roll's own score, and the 50 a swap on a falling roll costs is its own
			# step in the ledger (Stage 11d1)
			var sup_w: int = int(r.get("superiority_lost", 0)) if by == s.turn else 0
			roll_after = s.seats[s.turn].points + paid_w + sup_w
			_turn_step(SHORT.whisper, -paid_w, "On a Purgatory roll.", false, [["button", "whisper", -paid_w]] if paid_w > 0 else [])
			_superiority_step(sup_w, int(r.get("target", -1)))
		else:
			# any later change to the turn player's points, whoever used the ability (Spark out of turn included)
			var kk: String = r.get("copied", act.key) if act.key == "grasp" else act.key
			# 0.38.0c fix round (F3): the turn player's own use keeps its row at 0, and Superiority's loss is a row of its own
			var sup: int = int(r.get("superiority_lost", 0)) if by == s.turn else 0
			var change: int = s.seats[s.turn].points - pts[s.turn] + sup
			_turn_step(SHORT.get(kk, Sins.ability_name(act.key)), change, ("%s: " % name_to(by, true) if by != s.turn else "") + result_line(r, kk) + tribute_words(r), by == s.turn, step_parts(r, kk, by, change, cost_paid))
			_superiority_step(sup, int(r.get("target", -1)))
			event += _log_refused(by, copy_refused, pts[by])
			var tri: Dictionary = r.get("tribute", {})
			var snap: Array = pts.duplicate()
			if not tri.is_empty():
				snap[int(tri.seat)] += int(tri.gain)   # Tribute is its own line, under this one
			_log(by, words, pts[by], snap)
			_tribute_show(tri, by, Sins.ability_name(r.get("copied", act.key)))
			# Spark of Rage rerolled a die of the target's roll: the score shown is no longer the one the share was part of.
			if r.get("copied", act.key) == "spark":
				shares[r.target] = ["", 0]
			# Hubris and Green-Eyed Glance are counted when the roll they change is scored.
			if not ["hubris", "glance"].has(act.key):
				var others := -int(r.get("tribute", {}).get("gain", 0))   # Tribute is Greed's own, counted as such
				for i in s.seats.size():
					if i != by:
						others += s.seats[i].points - pts[i]
				log.count(by, Sins.ability_name(act.key), s.seats[by].points - pts[by], others)
	var used_key: String = act.key
	view = "turn"
	act = {}
	feast_index = int(args.get("index", -1)) if r.get("copied", used_key) == "feast" else -1
	_show_result(used_key, pts, rolls_before, dice_before, r)


## The result card after an ability (0.27.0; drawn as the mock in 0.28.0): the ability, who it hit, the change in
## points huge, from and to, one short line; tap Continue.
func _show_result(key: String, pts: Array, rolls_before: Array, dice_before: Array, r := {}) -> void:
	var by: int = r.get("by", s.turn)
	var k: String = r.get("copied", key) if key == "grasp" else key
	# Tribute (Stage 11d1) has its own flash, set by _tribute_show: kept beside the hit, and kept out of the hit's sums
	var paid := {}
	for t in [r.get("tribute", {}), r.get("roll_tribute", {})]:
		if not t.is_empty():
			paid[int(t.seat)] = int(paid.get(int(t.seat), 0)) + int(t.gain)
	var keep_flash: Dictionary = {}
	for g in paid:
		if flash.has(g):
			keep_flash[g] = flash[g]
	flash = {}
	hit_due = {}
	hit_by = by
	var told := {}   # the pass page's news of each hit: the tag's words, and the die a Spark rerolled (pages.gd _news_hit)
	for i in s.seats.size():
		if i == by and by == s.turn:
			continue
		var bits := []
		var d: int = s.seats[i].points - pts[i] - int(paid.get(i, 0))
		if d != 0:
			bits.append(MatchLog.signed(d))
		if d < 0 and i != by:
			# Stage 11d3: the hit, on a loss; since 11d3c on the turn player's own seat too (Ben's card "Hit own seat
			# too": a Spark of Rage out of turn), never on the one who used the ability
			hit_due[i] = d
			if tip_hit.is_empty() or tip_hit[2] != i or tip_hit[3] != d:
				tip_hit = [by, k, i, d]   # Stage 10e: the hit tip names it
		elif d + int(paid.get(i, 0)) > 0 and i != by and i != s.turn:
			# 0.38.0d (Ben's card "Matching pop (Recommended)"): a gain for another seat (Tribute) pops on its plate in
			# bone as its total counts up, the same moment as a loss's (it was the gold plate flash)
			hit_due[i] = d + int(paid.get(i, 0))
		if s.seats[i].dice < dice_before[i]:
			bits.append(lent_tag(by))   # 0.38.0d: the lender's one tag (Strike, Deal and Charm alike)
		if r.get("target", -1) == i:
			if k == "aura":
				bits.append("slowed")
			elif k == "spark":
				bits.append("%d → %d" % [r.was, r.face])
			elif k == "whisper":
				bits.append("swapped")
		if not bits.is_empty():
			told[i] = " · ".join(bits)
			flash[i] = told[i]
			if k == "spark" and r.get("target", -1) == i:
				# #113 (Ben's cards: "−20 points" only; a gain "+10 points", the same number again "No change"): it was
				# "−20 · 6 → 4"; the hint and the news name the die
				flash[i] = "%s points" % MatchLog.signed(d) if d != 0 else SPARK_SAME
	for i in told:
		_news(i, news_hit(by, k, r, i, str(told[i])))
	for i in keep_flash:
		flash[i] = keep_flash[i] if not flash.has(i) else str(flash[i]) + " · " + str(keep_flash[i])
	var line: String = paid_line(r, k, key) if not r.is_empty() else event
	if by != s.turn and k == "spark" and not r.is_empty():
		# Stage 13d (Ben's card after 13c, "Reword (Recommended)"): a Spark out of turn names who rerolled what, "Player 2
		# rerolled your 6: it came up 4." (between CPUs "... Player 1's 6 ..."); a person's own the same way (chat's call,
		# 13d): "You rerolled Player 1's 6: ..." alone at a CPU table, else "Player 3 rerolled Player 1's 6: ...".
		# 0.38.0e item 4 (Ben's card "Take them all (Recommended)"): and what it cost, "... You lose 20." (result_line)
		line = result_line(r, k, false)
	elif by != s.turn:
		line = "%s: %s" % [name_to(by, true), line]
	flash_line = line
	last_result = line
	result_seq += 1
	# a die that moved flies there (about 0.5 s) and what it lands on bumps
	if r.is_empty():
		pass
	elif k == "feast":
		# Stage 11d1: the fed die leaves the game: it burns away where it was, and forms nowhere
		flies.append({"from": "gone" if feast_index >= 0 else "tray", "to": "none", "face": r.get("face", 6), "index": feast_index})
	elif ((k == "strike" or k == "deal") and r.get("choice", "") == "die") or k == "charm":
		flies.append({"from": "seat%d" % r.target, "to": "arrive%d" % r.target if by == s.turn else "seat%d" % by, "face": 0})
	_refresh()


## The hint's line after an ability: result_line and, for a paid Tier 2 ability, who paid what (paid_cost). key is the
## ability used, k the one whose result it is (a Grasp copy's).
## The two-line rule (Stage 12h, Ben's card after 12g "Drop 'It cost 30.' (Rec.)"; made general in 0.38.0c): the line is
## built from parts, and where the whole would take the hint's strip past two lines the parts give way in this order:
## first every cost clause ("It cost you 30.", a Whisper's 50 on a falling roll included), then Superiority's clause
## (what the one who acted lost for targeting an armed Pride: a cost too). The result itself never goes. The THIS TURN
## ledger card and the log keep what the line leaves out. A part goes only where the line is still too long with the short
## names (hint_holds; Ben's card "Short name first (Recommended)", 2026-12-26, #118).
func paid_line(r: Dictionary, k: String, key: String) -> String:
	var parts: Array = line_parts(r, k, key)
	for drop in [0, 1, 2]:
		var line := ""
		for p in parts:
			if int(p[1]) == 0 or int(p[1]) > drop:
				line += str(p[0])
		if drop == 2 or hint_holds(line):
			return line
	return ""


## The hint line's parts, in reading order, each [words, rank]: rank 0 always stays, 1 a cost clause (goes first), 2
## Superiority's clause (goes next). See paid_line.
func line_parts(r: Dictionary, k: String, key: String) -> Array:
	var by: int = int(r.get("by", s.turn))
	var parts: Array = [[result_line(r, k, false), 0]]
	if key == "grasp" and r.has("copied"):
		# 0.38.0e item 4 (c74): the hint names the copy, "Grasp: you destroyed your 4 and gained 70." (the ledger's step
		# already says Grasp)
		var w: String = str(parts[0][0])
		parts[0][0] = "Grasp: " + ("you" + w.substr(3) if w.begins_with("You ") else w)
	if k == "whisper" and int(r.get("paid", 0)) > 0:
		parts.append([paid_cost(by, int(r.paid)), 1])
	for q in r.get("superiority", []):
		parts.append([sup_clause(by, int(q)), 2])   # 0.38.0c: short, so Aura's line keeps it in two lines (Stage 12h)
	# Stage 12h: Aura on an armed Pride never shows its cost (Ben's card; it was three lines in every case then)
	var aura_hit_pride: bool = k == "aura" and not r.get("superiority", []).is_empty()
	# #113 (Ben's card "Drop the cost (Recommended)"): a computer player's Charm never names its cost; the ledger and log do
	var cpu_charm: bool = k == "charm" and by_rival(by)
	if Sins.tier(key) == 2 and not r.get("free", false) and Sins.cost(s.cfg, key) > 0 and not aura_hit_pride and not cpu_charm:
		parts.append([paid_cost(by, Sins.cost(s.cfg, key)), 1])
	return parts


## Whether the hint's strip holds words in its two lines, with the short names if the full ones need a third (_hint_two_lines
## puts them in), at any of the sizes the strip steps down through (_hint_size): the size the last message left it at says
## nothing about this one. A strip not laid out yet (0 lines) holds anything.
func hint_holds(words: String) -> bool:
	if not is_instance_valid(title):
		return true
	for said in [words, short_names(words)]:
		for fs in title.get_meta("sizes", [title.get_theme_font_size("font_size")]):
			if hint_lines(said, fs) <= 2:
				return true
	return false


## How many lines the hint's strip draws words in, at the letter size fs (0: the one it has); 0 before it is laid out. The words are set as _rebreak sets them
## (wrap_lines, joined: the phone breaks the hint itself) and the lines are counted by the text server's own line breaker
## (TextParagraph, the call Label makes, with the hint label's autowrap flags), not by a second model of it: until
## 0.38.0e part 3 this counted wrap_lines' greedy lines, which leave out the space after a line's last word that the
## text server counts when it breaks, and the CPU Grasp + Superiority line drew 3 lines where 2 were predicted
## (tests/fix038e_test.gd test_hint_predicts).
func hint_lines(words: String, fs := 0) -> int:
	if not is_instance_valid(title) or not title.has_meta("wrap_unit") or title.size.x < 2.0:
		return 0
	if title.autowrap_mode != TextServer.AUTOWRAP_WORD_SMART:
		push_error("hint_lines: the hint's autowrap is %d, not word smart: its flags below no longer match" % title.autowrap_mode)
	var unit: float = title.get_meta("wrap_unit")
	var sb: StyleBox = title.get_theme_stylebox("normal")
	var inner: float = title.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
	if fs <= 0:
		fs = title.get_theme_font_size("font_size")
	var f: Font = title.get_theme_font("font")
	var set_as: String = wrap_lines(words, f, fs / unit, roundf(inner / unit), bool(title.get_meta("wrap_joins", false)), fs, inner)
	var p := TextParagraph.new()
	p.add_string(set_as, f, fs)
	# Label's AUTOWRAP_WORD_SMART: mandatory, word bound and adaptive breaks, with the label's own edge-space trim
	p.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | title.autowrap_trim_flags
	p.width = inner
	return p.get_line_count()


## " It cost you 30." on a person's line, " It cost Player 2 30." on a CPU's (0.38.0c fault 10, Ben's words: "Player 3
## chose to pay 50. It cost 30." left who paid the 30 unsaid). A CPU's line names its seat, as result_line does.
func paid_cost(by: int, n: int) -> String:
	var cpu: bool = by_rival(by)
	return " It cost %s %d." % [seat_name(by) if cpu else "you", n]


## The result card's one short line.
func result_line(r: Dictionary, k: String, whole := true) -> String:
	var t: String = name_to(int(r.target)) if r.has("target") else ""
	# Stage 13b (Ben, 2026-12-13): the one human at a CPU table is "you" here: tc starts a sentence
	var tc: String = name_to(int(r.target), true) if r.has("target") else ""
	var tyou: bool = r.has("target") and int(r.target) == you_seat()
	var out := ""
	# Stage 13b: a CPU's line names its seat where a person's says "you" (the person reading the table is not the CPU)
	var by: int = int(r.get("by", s.turn))
	var cpu: bool = by_rival(by)
	var you: String = seat_name(by) if cpu else "you"
	var your: String = seat_name(by) + "’s" if cpu else "your"
	var mine: String = your if r.get("by", s.turn) == s.turn else "their"
	match k:
		"spark":
			# 0.38.0e item 4 (c43, c42/c44): who rerolled whose die, and what the target lost ("They lose 20.", the one
			# reading "You lose 20."); the loss is the die's change and the low-landing loss on top (r.lost)
			out = "%s rerolled %s %d and it came up %d." % [name_to(by, true), poss_to(int(r.target)), int(r.was), int(r.face)]
			var net: int = int(r.get("change", 0)) - int(r.get("lost", 0))
			if net != 0:
				out += " %s %s %d." % ["You" if tyou else "They", "lose" if net < 0 else "gain", absi(net)]
		"strike", "deal":
			if r.choice == "die":
				out = "%s lent %s a die %s." % [tc, you, loan_words(int(s.cfg[k + "_rounds"]), mine)]   # 0.38.0d (c14): "lent you a die"
			else:
				out = "%s chose to %s %d." % [tc, "lose" if k == "strike" else "pay", r.paid]
		"whisper":
			# 0.38.0c (audit row 16): a verb ("Your 1 for Player 4's 6." had none)
			out = "%s swapped %s %d for %s %d%s." % [you.capitalize(), "their" if cpu else "your", r.gave, poss_to(int(r.target)), r.got, (" and gained %d" % int(r.gross)) if int(r.get("gross", 0)) > 0 else ""]   # 0.38.0e item 4 (c52): the gain
			if whole and int(r.get("paid", 0)) > 0:
				out += paid_cost(by, int(r.paid))
		"charm":
			if cpu:
				# #113 (Ben's cards): who acted comes first, "Player 3 charmed a die from you for their next turn." (from
				# "Player 1" when it is not the one person's); the hint leaves out the cost (line_parts)
				out = "%s charmed a die from %s %s." % [you, "you" if tyou else t, loan_words(int(s.cfg.charm_rounds), "their")]
			else:
				out = "%s lent %s a die %s." % [tc, you, loan_words(int(s.cfg.charm_rounds), mine)]   # 0.38.0d (c61): past tense, as c14
		"glance":
			out = "One die in %s next roll will be a %d, copied from %s." % [your, r.face, t]
		"hubris":
			out = "Beat %d and the roll scores %d more. If not, it scores 0." % [r.beat, int(s.cfg.hubris_win_add)]
		"superiority":
			out = "The first player who uses an ability on %s loses %d." % [you, int(s.cfg.superiority_loss)]
		"feast":
			# 0.38.0c (audit row 16): "Your 4 left the game for 70." read as a sale
			out = "%s destroyed %s %d and gained %d." % [you.capitalize(), "their" if cpu else "your", r.face, r.gain]
		"bite":
			out = "%s stole %d from %s." % [you.capitalize(), r.stolen, t]   # 0.38.0c: who stole ("Stole 20 from ..." had no subject)
		"aura":
			# Stage 11h part 3 (Ben's card "Name it (Rec.)"): its own gain named, as the card says ("You gain 10")
			# 0.38.0d (c82, D3): one wording with the Sin pick's line
			# the one human slowed reads "Next turn, you roll ..." (cpu_screen_test); shorter since #118, for two lines
			var slowed: String = "Next turn, you roll one die twice and keep the lower." if int(r.target) == you_seat() else "Next turn, %s rolls one die twice and keeps the lower." % seat_name(int(r.target))
			out = "%s %s %d." % [slowed, (you + " gained") if cpu else "You gained", int(r.gross)]   # 0.38.0e item 4: past tense
		"drip":
			out = "%d more." % r.gain
	if whole:   # the whole line (the ledger's step); the hint's is put together by paid_line from line_parts
		for q in r.get("superiority", []):
			out += sup_clause(by, int(q))
	return out


## 0.38.0e item 4 (c36, Ben's card "Take them all (Recommended)"): what the one who acted lost to an armed Pride, " You
## lose 20 to Player 4’s Superiority." (a CPU's: " Player 2 loses 20 to ...").
func sup_clause(by: int, pride: int) -> String:
	var cpu: bool = by_rival(by)
	return " %s %d to %s Superiority." % [(seat_name(by) + " loses") if cpu else "You lose", int(s.cfg.superiority_loss), poss_to(pride)]

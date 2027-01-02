## Table screen tests (part of what was tests/table_test.gd until Stage 11b; the helpers are in tests/table_base.gd):
## Stages 9 to 11d1: living portraits, the game clock, the information cards, the turn start, the win and
## Draw screens, the motion pass, the main menu's Play, the live big number, Test notes, In Purgatory tokens, the 70%
## fall and round 1 as built (abilities open in round 2).
## godot --headless --path . --script res://tests/table_stage9_11_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("table_stage9_11_test", [
		test_stage9,
		test_stage10a,
		test_stage10b4,
		test_stage10d1,
		test_stage10d2_cards,
		test_stage10d2_turnstart,
		test_stage10d2_win,
		test_stage10d2_motion,
		test_stage11a_play,
		test_stage11a_count,
		test_stage11a_notes,
		test_stage11a_purgatory_tokens,
		test_stage11d1_fall,
		test_stage11d1_round1,
		test_stage11d2_plates,
		test_stage11d2_setup,
		test_stage11e_whisper_count,
		test_stage11e_short_lines,
		test_stage11e_menu_se,
	])


## Stage 9 (D, living portraits at the table): only the window of the seat whose turn it is moves, from its Sin's frames
## and only that Sin's frames are in memory; the others draw their stills. The holds are the Sin
## pick's: Reduce Motion (the Menu's switch, flipped on the page as it is), motion off (still, headless) and the main menu
## over the table hold it on its still and let its frames go; the pass page has none; the next turn's seat takes over and
## the last one's frames let go; a seat the Master holds (Purgatory) does not move.
func test_stage9() -> void:
	var SL = TableScreen.SinLive
	SL.focus("")
	await screen([4, 5, 1, 4, 5, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.animate = true
	tap("ready")
	await frames(2)
	var arts := _seat_arts()
	var lives: Array = []
	for i in arts.size():
		if arts[i] != null and arts[i].live:
			lives.append(i)
	var a0 = arts[0]
	check("9: only the active seat’s window is live (%s), for its Sin (%s), moving, its frames asked for (%s)" % [str(lives), a0.live_sin if a0 else "-", SL.focused],
		lives == [0] and a0.live_sin == "pride" and not a0.live_hold and a0.hold_tex and h.table_live == "pride" and SL.focused == "pride")
	var others_still := true
	for i in [1, 2, 3]:
		if arts[i] == null or arts[i].live or arts[i].tex == null or not arts[i].tex.resource_path.ends_with("%s_window.png" % h.s.seats[i].sin):
			others_still = false
	check("9: the other seats draw their stills", others_still)
	var lp = SL.of("pride")
	for f in 600:
		await process_frame
		if lp.ready():
			break
	var t0: float = lp.t
	var n0: String = lp.name_at(int(floor(lp.t * lp.fps)))
	await real_frames(30)   # session #39: the window's own clock (ui/sin_live.gd) moves on the frame's delta; a held frame stops it
	check("9: its frames load (%d) and its clock runs (%.2f to %.2f s, frame %s to %s)" % [lp.frames.size(), t0, lp.t, n0, lp.name_at(int(floor(lp.t * lp.fps)))],
		lp.ready() and lp.t > t0 + 0.05)
	# Reduce Motion from the Menu's switch: held on its still at once, frames let go; off again, it moves again
	h.set_reduce_setting(true)
	await frames(2)
	var held_ok: bool = a0.live_hold and SL.focused == "" and lp.frames.is_empty()
	h.set_reduce_setting(false)
	await frames(2)
	check("9: Reduce Motion holds it on its still and lets its frames go (%s); off, it moves again (%s, %s)" % [str(held_ok), SL.focused, str(a0.live_hold)],
		held_ok and SL.focused == "pride" and not a0.live_hold)
	# the main menu over the table
	h.main_menu.visible = true
	h._room_sync()
	var menu_ok: bool = SL.focused == "" and a0.live_hold
	h.main_menu.visible = false
	h._room_sync()
	check("9: under the main menu nothing is loaded or moving; back at the table it moves (%s)" % SL.focused, menu_ok and SL.focused == "pride")
	# the turn passes: the pass page draws no moving window but loads the next seat's (Stage 10a: Wrath's pictures,
	# on a thread, Pride's frames let go), so his window moves from the first frames of his turn screen
	tap("roll")
	await _game_wait(h.reveal_at + h.reveal_after() + 0.4)   # the score and End Turn wait for the last die
	tap("pass")
	await frames(2)
	var w = SL.of("wrath")
	var pass_ok: bool = h.view == "handover" and h.table_live == "wrath" and SL.focused == "wrath" and lp.frames.is_empty() and _seat_arts().all(func(x): return x == null)
	for f in 600:   # the phone being passed: until the thread has his pictures (a wait for the loads, not a sample)
		SL.advance(0.0)
		if w.pending.is_empty():
			break
		await process_frame
	tap("ready")
	await frames(2)
	arts = _seat_arts()
	var a1 = arts[1]
	var up_at_once: bool = w.ready()   # no load left for his turn screen to wait on
	var r0: String = w.name_at(int(floor(w.t * w.fps)))
	var c0: float = w.t
	for f in 600:   # until his next picture is due (1/8 s on his own clock, session #39): a wait, not a sample; a clock that stands still never gets there
		await process_frame
		if w.name_at(int(floor(w.t * w.fps))) != r0:
			break
	var r1: String = w.name_at(int(floor(w.t * w.fps)))
	check("9: the pass page draws no window and loads the next seat’s Sin (%s); on Player 2’s turn Wrath’s window moves at once (%s, %s, %s to %s, clock %.3f to %.3f s) and Pride’s is a still again" % [str(pass_ok), SL.focused, str(up_at_once), r0, r1, c0, w.t],
		pass_ok and up_at_once and SL.focused == "wrath" and w.ready() and a1.live and not a1.live_hold and r1 != r0 and not arts[0].live and pride_still(arts[0]))
	# motion off (still, headless): held on the still, nothing loaded
	h.animate = false
	h._refresh()
	await frames(2)
	arts = _seat_arts()
	check("9: with motion off the window holds its still, nothing loaded (%s)" % SL.focused,
		arts[1].live and arts[1].live_hold and arts[1].hold_tex and arts[1].tex.resource_path.ends_with("wrath_window.png") and SL.focused == "" and w.frames.is_empty())
	# a seat the Master holds
	h.animate = true
	h.s.seats[1].purgatory = true
	h._refresh()
	await frames(2)
	arts = _seat_arts()
	check("9: a seat in Purgatory (his look in its window) does not move (%s)" % SL.focused, not arts[1].live and h.table_live == "" and SL.focused == "")
	# Stage 10a: nor is anything loaded for it on its pass page
	h.view = "handover"
	h._refresh()
	await frames(2)
	check("10a: the pass page of a seat in Purgatory loads nothing (%s, %s)" % [h.table_live, SL.focused], h.view == "handover" and h.table_live == "" and SL.focused == "")
	h.view = "turn"
	h.s.seats[1].purgatory = false
	h.animate = false
	h._refresh()


## Stage 10a (MAIN_SCREEN_STAGES.md, "10a: build fixes and a measuring build"), the guards that fail loudly if a fix stops
## holding: the screen's delayed calls are all on the game's own clock (tweens: _after), so the tests can step them; the
## moving windows' art has mipmaps and is drawn with them (the fuzz); the hidden performance readout is off by default,
## switched on the Test notes card and saved, and says its four lines; a load is noted only when it is a real read.
func test_stage10a() -> void:
	# the whole screen script: ui/table_screen.gd and every file of the chain it extends (ui/table/, since the split in
	# session #46), found through the script's own extends links so a file added to the chain is read too
	var src := ""
	var sc: Script = TableScreen
	while sc != null:
		src += FileAccess.get_file_as_string(sc.resource_path) + "\n"
		sc = sc.get_base_script()
	var timers: int = src.count("create_timer(")
	var ticks: Array = []
	var k := src.find("Time.get_ticks")
	while k >= 0:
		ticks.append(src.substr(src.rfind("\n", k) + 1, 60).strip_edges())
		k = src.find("Time.get_ticks", k + 1)
	# the one use left is the candlelight's slow swell (_BoardLight), a look that no rule or check reads
	check("10a: the screen’s delayed calls are on the game’s clock: no SceneTree timer (%d), the machine’s ticks only for the candlelight’s swell (%s)" % [timers, str(ticks)],
		timers == 0 and ticks.size() == 1 and str(ticks[0]).contains("_flick_at"))
	# mipmaps on every frame, layer and still a moving window draws, the window's filter, the blend shader's sampler
	var no_mips: Array = []
	var dirs := DirAccess.get_directories_at("res://assets/art/runtime/sins/live/")
	var files: Array = []
	for d in dirs:
		for f in DirAccess.get_files_at("res://assets/art/runtime/sins/live/%s/" % d):
			if f.ends_with(".png.import"):
				files.append("res://assets/art/runtime/sins/live/%s/%s" % [d, f])
	for sn in preload("res://game/config.gd").SINS:
		files.append("res://assets/art/runtime/sins/%s_window.png.import" % sn)
	for f in files:
		if not FileAccess.get_file_as_string(f).contains("mipmaps/generate=true"):
			no_mips.append(f.get_file())
	var arch = TableScreen._Arch.new()
	var filt: int = arch.texture_filter
	arch.free()
	check("10a: every moving window’s frame, layer and still has mipmaps (%d files, without: %s), and the window draws with them (%d)" % [files.size(), str(no_mips.slice(0, 4)), filt],
		files.size() > 200 and no_mips.is_empty() and filt == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	# the readout: off by default; on and off on the Test notes card, saved
	var notes_was: bool = TableScreen.test_notes
	TableScreen.test_notes = true
	await screen([4, 5, 6], 1, false)
	var off_first: bool = h.perf != null and not h.perf.visible and not h.perf_setting
	tap("menu")
	tap("menu_main")
	if can_tap("confirm_yes"):
		tap("confirm_yes")
	await frames(2)
	tap("settings")   # Stage 12i: Test notes is a row of the Settings sheet
	tap("set_notes")
	await frames(2)
	var says_off: bool = h.btn.has("notes_perf") and h.btn.notes_perf.text == "Performance readout: Off"
	tap("notes_perf")
	await frames(2)
	var on_now: bool = h.perf.visible and h.perf_setting and h.btn.notes_perf.text == "Performance readout: On"
	var c := ConfigFile.new()
	var saved: bool = c.load(TableScreen.settings_path) == OK and bool(c.get_value("debug", "perf_readout", false))
	await frames(30)
	var words: String = h.perf.words()
	var lines: PackedStringArray = words.split("\n")
	# Duo diagnostics (#49; Ben's card "Change the test (Recommended)"): the first four as before, plus the three screen
	# lines, the edge strip's line and the two iOS settings
	var shape: bool = lines.size() == 9 and lines[0].begins_with("FRAME ") and lines[1].begins_with("WORST ") and lines[2].begins_with("TEX ") and lines[3].begins_with("LOAD ") and lines[4].begins_with("OS SAFE ") and lines[5].begins_with("VIEWPORT ") and lines[6].begins_with("PAD L ") and lines[7].begins_with("EDGE ") and lines[8] == "IOS suppress gesture on  hide home indicator on"
	var in_corner: bool = h.perf.label.position.x < h.size.x * 0.2 and h.perf.label.mouse_filter == Control.MOUSE_FILTER_IGNORE and h.perf.back.mouse_filter == Control.MOUSE_FILTER_IGNORE
	check("10a readout: off by default (%s), the Test notes card’s switch says Off (%s), turns it on and saves it (%s, %s); nine lines (four, then OS SAFE, VIEWPORT, PAD, EDGE, IOS), small in the top-left corner, taking no taps (%s, %s): %s" % [str(off_first), str(says_off), str(on_now), str(saved), str(shape), str(in_corner), words.replace("\n", " | ")],
		off_first and says_off and on_now and saved and shape and in_corner)
	var again = TableScreen.new()
	again.rng = Faces.new([4])
	# Stage 12h: the size the app gives it (ui/main.gd sets full-rect anchors before add_child); with none it was laid out
	# at 0 wide, pt_k 0, which logged "a roomy table of 360.0 leaves dice of -inf" and "no outlines for PURGATORY's glyphs"
	again.size = h.size
	root.add_child(again)
	await frames(2)
	var kept: bool = again.perf.visible
	again.queue_free()
	tap("notes_perf")
	await frames(2)
	check("10a readout: on again at the next launch (%s); off from the card, saved off (%s)" % [str(kept), str(not h.perf.visible)],
		kept and not h.perf.visible and not h.perf_setting and c.load(TableScreen.settings_path) == OK and not bool(c.get_value("debug", "perf_readout", true)))
	TableScreen.test_notes = notes_was
	# a load is noted when it is a real read, not when the cache has it
	var PR = TableScreen.PerfReadout
	PR.clear_loads()
	var held = PR.load_timed("res://assets/art/runtime/sins/live/greed/idle_03.png", "probe")
	var first: int = PR.load_count
	var held2 = PR.load_timed("res://assets/art/runtime/sins/live/greed/idle_03.png", "probe")
	check("10a readout: a real load is noted with its cost, a cached one is not (%d, then %d: %s)" % [first, PR.load_count, str(PR.loads)],
		held != null and held2 == held and first == 1 and PR.load_count == 1 and str(PR.loads[0].what) == "probe" and float(PR.loads[0].ms) >= 0.0)
	PR.clear_loads()
	# Duo diagnostics (#49; Ben's card "Add it (Recommended)"): the PAD line gives the applied right padding in screen
	# pixels and points as the device list has it (84 pt, 3 px a point: "right 252 px = 84.0 pt"). On a sideways screen:
	# upright the pages use the full width (Ben's card "Widen every page (Recommended)", 2026-12-22), checked at the end
	TableScreen.fake_device = "duo_folded"
	var dd: Dictionary = TableScreen.DEVICES["duo_folded"]
	await screen([4, 5, 6], 1, false, ["wrath", "pride", "gluttony", "envy"], int(dd.w * 3.0), int(dd.h * 3.0))
	var pad_line: String = h.perf.words().split("\n")[6]
	var pad_want := "right %d px = %s pt" % [roundi(float(dd.r) * 3.0), String.num(float(dd.r), 1)]
	check("Duo diagnostics: the folded Duo's PAD line ends \"%s\" (%s)" % [pad_want, pad_line],
		pad_line.begins_with("PAD L ") and pad_line.ends_with(pad_want) and float(dd.r) > 0.0)
	# Duo diagnostics step 2 (#49; Ben's cards "With the readout (Recommended)", "Only over dead space (Recommended)"):
	# the edge strip covers the right padding top to bottom while the readout is on, and counts only touch events
	var pr = h.perf
	pr.set_on(true)
	await frames(2)
	var hr: Rect2 = h.get_global_rect()
	var sr: Rect2 = pr.strip_rect()
	var covers: bool = pr.strip.visible and is_equal_approx(sr.position.x, hr.end.x) and is_equal_approx(sr.size.x, h.safe_r) \
		and is_equal_approx(sr.position.y, hr.position.y - h.safe_t) and is_equal_approx(sr.end.y, hr.end.y + h.safe_b) \
		and pr.strip.mouse_filter == Control.MOUSE_FILTER_IGNORE and is_equal_approx(pr.strip.position.x, sr.position.x)
	var mid := sr.get_center()
	var vpt: Viewport = h.get_viewport()
	var send := func(ev: InputEvent) -> void:
		vpt.push_input(ev, true)
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.position = mid
	t.pressed = true
	send.call(t.duplicate())
	t.pressed = false
	send.call(t.duplicate())   # a tap in the strip
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	m.position = mid
	m.pressed = true
	send.call(m.duplicate())
	m.pressed = false
	send.call(m.duplicate())   # the emulated mouse of a touch: not counted
	t.index = 1
	t.pressed = true
	send.call(t.duplicate())
	var dr := InputEventScreenDrag.new()
	dr.index = 1
	dr.position = Vector2(sr.position.x - 50.0, mid.y)
	send.call(dr.duplicate())
	dr.position = Vector2(sr.position.x - 120.0, mid.y)
	send.call(dr.duplicate())   # still the one swipe
	t.position = dr.position
	t.pressed = false
	send.call(t.duplicate())   # lifted outside: not a tap
	t.index = 2
	t.position = hr.get_center()
	t.pressed = true
	send.call(t.duplicate())
	t.pressed = false
	send.call(t.duplicate())   # a touch on the game: not a start in the strip
	var edge_line: String = pr.words().split("\n")[7]
	var want_near: int = roundi((sr.end.x - mid.x) * pr.px_per_unit(pr.os_now()))
	check("Duo diagnostics: the folded Duo's edge strip covers the right padding top to bottom, lets touches through (%s: %s); a tap, a mouse click, a swipe out and a touch on the game give 2 starts, 1 tap, 1 swipe, nearest %d px (%s)" % [str(covers), str(sr), want_near, edge_line],
		covers and pr.edge_starts == 2 and pr.edge_taps == 1 and pr.edge_swipes == 1 and roundi(pr.edge_nearest) == want_near
		and edge_line == "EDGE starts 2  taps 1  swipes out 1  nearest %d px" % want_near)
	pr.set_on(false)
	var off_hidden: bool = not pr.strip.visible
	await screen([4, 5, 6], 1, false, ["wrath", "pride", "gluttony", "envy"], int(dd.h * 3.0), int(dd.w * 3.0))
	h.perf.set_on(true)
	await frames(2)
	var up_line: String = h.perf.words().split("\n")[6]
	check("Duo diagnostics: upright, the folded Duo keeps no right padding and shows no edge strip (%s)" % up_line,
		h.safe_r == 0.0 and up_line.ends_with("right 0 px = 0.0 pt") and not h.perf.strip.visible)
	h.perf.set_on(false)
	var od: Dictionary = TableScreen.DEVICES["duo_open"]
	TableScreen.fake_device = "duo_open"
	await screen([4, 5, 6], 1, false, ["wrath", "pride", "gluttony", "envy"], int(od.h * 3.0), int(od.w * 3.0))
	h.perf.set_on(true)
	await frames(2)
	var open_hidden: bool = not h.perf.strip.visible and h.safe_r == 0.0
	h.perf.set_on(false)
	TableScreen.fake_device = ""
	check("Duo diagnostics: the edge strip is hidden with the readout off (%s) and on the open Duo, no right padding (%s)" % [str(off_hidden), str(open_hidden)],
		off_hidden and open_hidden)

	# the Sin pick opens with its card rising as one piece: its size never changes, and its background (the plum wall)
	# is not made again on the way
	await screen([4, 5, 6], 1, true)
	h.animate = true
	h.reduce_motion = false
	h._refresh()
	await frames(2)
	var walls := {}
	var sizes := {}
	tap("pick")
	var rose := false
	for step in int(ceil((h.ANIM_CARD + 0.1) * 60.0)):
		await _game_step(1.0 / 60.0)
		var wall: Node = h.pick_card.get_node_or_null("background")
		walls[wall.get_instance_id() if wall is ColorRect and wall.material is ShaderMaterial else 0] = true
		sizes[str(h.pick_card.size)] = true
		rose = rose or h.pick_card.position.y > 0.5
	_game_release()
	check("10a: the Sin pick’s card rises (%s) at one size the whole way (%s), over one plum wall from first to last (%s)" % [str(rose), str(sizes.keys()), str(walls.keys())],
		rose and sizes.size() == 1 and walls.size() == 1 and not walls.has(0) and h.pick_card.position.y == 0.0)
	h.animate = false


## Stage 10b4: the quick wins that have no check elsewhere (touch, dimming, the Master sent back, Rematch). (The Master's
## tithe that was tested here went in Stage 11d1.)
func test_stage10b4() -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	# --- quick win 2: every button answers a touch: a shrink, or a fade under Reduce Motion, and a haptic tick
	await screen([4, 5, 6])
	tap("ready")
	var untouched: Array = h.find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree() and not b.has_meta("touch"))
	check("10b4 touch: every button on the turn page answers a touch (%d without: %s)" % [untouched.size(), str(untouched.slice(0, 3).map(func(b): return b.name))], untouched.is_empty() and h.btn.roll.has_meta("touch"))
	h.animate = true
	h.reduce_motion = false
	var n0: int = h.touch_n
	h.btn.roll.button_down.emit()
	await _game_step(h.TOUCH_S + 0.02)
	var down_scale: Vector2 = h.btn.roll.scale
	h.btn.roll.button_up.emit()
	await _game_wait(h.TOUCH_S + 0.02)
	check("10b4 touch: down shrinks the button to the main menu’s press scale (%s), up brings it back (%s), one tick (%d)" % [str(down_scale), str(h.btn.roll.scale), h.touch_n - n0],
		down_scale.is_equal_approx(Vector2.ONE * h.Room.PRESS_SCALE) and h.btn.roll.scale.is_equal_approx(Vector2.ONE) and h.touch_n - n0 == 1)
	h.reduce_motion = true
	var a0: float = h.btn.roll.modulate.a
	h.btn.roll.button_down.emit()
	await _game_step(h.TOUCH_S + 0.02)
	var down_a: float = h.btn.roll.modulate.a
	var still_scale: Vector2 = h.btn.roll.scale
	h.btn.roll.button_up.emit()
	await _game_wait(h.TOUCH_S + 0.02)
	check("10b4 touch under Reduce Motion: a fade (%.2f of %.2f), no shrink (%s), back on release (%.2f)" % [down_a, a0, str(still_scale), h.btn.roll.modulate.a],
		absf(down_a - a0 * h.TOUCH_FADE) < 0.01 and still_scale.is_equal_approx(Vector2.ONE) and absf(h.btn.roll.modulate.a - a0) < 0.01)
	h.reduce_motion = false
	h.animate = false
	h.btn.roll.button_down.emit()
	check("10b4 touch while still: the tick only, nothing moves (%s)" % str(h.btn.roll.scale), h.btn.roll.scale.is_equal_approx(Vector2.ONE) and h.touch_n - n0 == 3)
	h.btn.roll.button_up.emit()

	# --- quick win 9: while an ability with targets is armed, the felt dims and the targets do not
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	check("10b4 dim: nothing is dimmed before an ability is armed", not h.table_node.has_meta("armed_dim") and _meta_count(h, "armed_dim") == 0)
	tap("strike")
	var lit_targets := true
	var targets := 0
	for i in range(1, 4):
		if can_tap("target%d" % i):
			targets += 1
			lit_targets = lit_targets and not h.btn["target%d" % i].has_meta("armed_dim")
	# Stage 10c (Ben's card "Dim targets only (Rec.)"): the felt and the user's own window stay lit
	var own = h.btn.get("sin0", null)
	check("10c dim: Strike armed: the felt stays lit (%s), Wrath’s own window stays lit (%s), the %d target windows do not dim (%s; %d dimmed in all)" % [str(h.table_node.modulate), str(own != null and not own.has_meta("armed_dim")), targets, str(lit_targets), _meta_count(h, "armed_dim")],
		not h.table_node.has_meta("armed_dim") and h.table_node.modulate == Color.WHITE and own != null and not own.has_meta("armed_dim") and targets == 3 and lit_targets and _meta_count(h, "armed_dim") == 0)
	tap("back")   # Stage 12f: Cancel is on the card
	check("10b4 dim: cancelled, nothing is dimmed (%d)" % _meta_count(h, "armed_dim"), _meta_count(h, "armed_dim") == 0)

	# --- quick win 7: the first fall in a match plays in full; after it a tap sends the Master back
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(h.reveal_at + 3 * h.ANIM_PURG_STEP + 0.4 + h.MASTER_RISE_S + 0.4)
	var m: Control = h.master_rise
	var up_first: bool = m != null and m.rise > 0.0
	h._input(press)
	check("10b4 skip: the match’s first fall (%d) is not cut short by a tap (up %s, still there %s)" % [h.master_falls, str(up_first), str(h.master_rise != null)], h.master_falls == 1 and up_first and h.master_rise == m)
	await screen([1, 2, 3], 1, false, ["gluttony", "pride", "wrath", "envy"])
	h.master_falls = 1   # as if one fall has played in this match
	h.animate = true
	h._refresh()
	tap("ready")
	tap("roll")
	await _game_wait(h.reveal_at + 3 * h.ANIM_PURG_STEP + 0.4 + h.MASTER_RISE_S + 0.4)
	m = h.master_rise
	var hides: Array = m.hides.duplicate() if m != null else []
	up_first = m != null and m.rise > 0.0
	h._input(press)
	await frames(2)
	check("10b4 skip: the second fall (%d): a tap sends him back (was up %s, gone %s), the words he hid back at full (%s)" % [h.master_falls, str(up_first), str(h.master_rise == null), str(hides.map(func(n): return n.self_modulate.a))],
		h.master_falls == 2 and up_first and h.master_rise == null and (not is_instance_valid(m) or not m.is_inside_tree()) and not hides.is_empty() and hides.all(func(n): return n.self_modulate.a == 1.0))
	h.animate = false

	# --- quick win 8: Rematch on the win screen, same players and Sins; since 0.38.0e item 14 (Ben's card "'Change Sins' +
	# no Restart there (Recommended)") the Menu opened from the win page has no Restart match (Rematch is on the page)
	await screen([6, 1, 1,  4, 4, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	h.s.seats[0].points = 940
	last_round()
	h._refresh()
	turns(4)
	var sins_was: Array = h.s.seats.map(func(q): return q.sin)
	check("10b4 win: Rematch is the main button, Restart match is not on the page (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), h.s.winner == 0 and can_tap("end_rematch") and not can_tap("end_restart") and h.btn.end_rematch.text.contains("Rematch"))
	tap("end_menu")
	check("0.38.0e win: the Menu has no Restart match (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), not can_tap("menu_restart") and h.game_menu.visible)
	tap("menu_close")
	await frames()
	tap("end_rematch")
	var zeros := true
	for q in h.s.seats:
		zeros = zeros and q.points == 0 and q.dice == 3
	check("10b4 Rematch: a new match, same %d players and Sins (%s), every score 0, the phone to Player 1" % [h.s.seats.size(), str(h.s.seats.map(func(q): return q.sin))],
		h.s.winner == -1 and zeros and h.s.seats.map(func(q): return q.sin) == sins_was and pass_to(1))



## Stage 10d, first half (MAIN_SCREEN_STAGES.md, Ben's cards "After 10c"; designs build/main_screen/stage10c/mockups/):
## layout A's cards. The target card from an ability's button, the seat card on a portrait, the ledger card on TOTAL,
## Spark on another's turn named in Wrath's strip, and Hubris's odds as ten marks and words; each card with the Notice
## motion (0.22 s fade and 24 pt rise; a 0.14 s fade out; Reduce Motion keeps the fades).
func test_stage10d1() -> void:
	# --- 1. the target card: a row per other player with what it would do or why not, and PICK; the windows still tap
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	h.s.seats[1].armed = true   # Pride's Superiority
	h._refresh()
	tap("ready")
	tap("roll")
	check("10d target: no card before an ability is armed", h.felt_card == null)
	tap("strike")
	var fc: Control = h.felt_card
	var rows: Array = h.target_rows
	check("10d target: Strike armed puts the target card on the felt (%s), one row a player (%s)" % [str(fc != null and fc.get_meta("felt_card", "")), str(rows.map(func(r): return r.seat))],
		fc != null and fc.is_visible_in_tree() and fc.get_meta("felt_card") == "target" and rows.map(func(r): return r.seat) == [1, 2, 3])
	check("10d target: its title and sentence (%s / %s)" % [h.felt_words[0] if h.felt_words.size() > 0 else "", h.felt_words[1] if h.felt_words.size() > 1 else ""],
		# Stage 12f: Cancel shares the header (44 tall), so on a short card the sentence goes, as the card's plan says
		h.felt_words.size() >= 2 and h.felt_words[0] == "VENGEFUL STRIKE · 50" and (h.felt_words[1] == "They choose to lose 50 or lend you a die for your next 2 turns." or (h.felt_words[1] == "" and h.target_rows.size() == 3))
		and can_tap("back") and fc.is_ancestor_of(h.btn.back))
	var w1: String = rows[0].words if rows.size() > 0 else ""
	var w2: String = rows[1].words if rows.size() > 1 else ""
	check("10d target: each row says what it would do; Pride’s says what Superiority takes (%s / %s)" % [w1, w2], w1 == "Costs you 20 too (Superiority)" and w2 == "Costs them 50 or lends you a die")
	check("10d target: PICK on each row and the windows still tap (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))),
		can_tap("pick1") and can_tap("pick2") and can_tap("pick3") and can_tap("target1") and can_tap("target2") and can_tap("target3"))
	var boxes := []
	_badge_boxes(h, boxes)
	check("10d target: the strips show each seat’s status, not the badges the card now holds (%d badge strips)" % boxes.size(), boxes.is_empty())
	var tr: Rect2 = h.table_node.get_global_rect()
	var inside := fc.get_global_rect().grow(0.5)
	var rows_in := true
	for r in rows:
		rows_in = rows_in and inside.encloses(r.node.get_global_rect())
	var felt_hint: Rect2 = tr.merge(h.title.get_global_rect())   # the felt and the hint's place under it, which it covers
	check("10d target: the card is on the felt and the hint’s place (%s in %s), every row inside it (%s), the hint hidden under it (%s)" % [str(fc.get_global_rect()), str(felt_hint), str(rows_in), str(h.title.visible)],
		felt_hint.grow(0.5).encloses(fc.get_global_rect()) and fc.get_global_rect().position.y >= tr.position.y and rows_in and not h.title.visible)
	# Stage 13a: the page under the card keeps BOX_LIMIT, the card counted alone keeps CARD_BOX_LIMIT
	var cc: int = h.shape_counts(h.card_layer).rounded_rects
	var page_c: int = h.shape_counts(h.view_root).rounded_rects - cc
	check("10d target: at 4 players the page keeps the %d-box limit (%d) and the card its %d (%d)" % [TableScreen.BOX_LIMIT, page_c, TableScreen.CARD_BOX_LIMIT, cc], page_c <= TableScreen.BOX_LIMIT and cc <= TableScreen.CARD_BOX_LIMIT and cc > 0)
	tap("pick2")
	check("10d target: PICK picks: the card goes and Player 3’s choice is up", h.felt_card == null and can_tap("choose_points") and can_tap("choose_die"))
	tap("choose_points")
	check("10d target: the choice ends it as before (%d)" % h.s.seats[2].points, h.s.seats[2].points == 350)
	# a reason on a row: Whisper with a player who has not rolled
	await screen([1, 4, 2], 1, false, ["lust", "pride", "gluttony", "wrath"])
	for i in 4:
		give(i, 400)
	h.s.seats[1].last_roll = [6, 4, 2]
	h.s.seats[3].last_roll = [6, 6, 5]
	h._refresh()
	tap("ready")
	tap("roll")
	tap("whisper")
	rows = h.target_rows
	var why_row: Dictionary = {}
	for r in rows:
		if r.seat == 2:
			why_row = r
	check("10d target: a player who cannot be picked has a row with the reason and PICK off (%s, %s)" % [str(why_row.get("words", "")), str(can_tap("pick2"))],
		str(why_row.get("words", "")) == "No roll yet" and h.btn.has("pick2") and h.btn.pick2.disabled and can_tap("pick1"))

	# --- 2. the seat card on a portrait, nothing armed: their state now, since their last turn, their Sin card
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "sloth"])
	give(0, 400)   # Wrath can Strike later on
	give(2, 610)
	h.s.seats[2].lethargic = true
	h._news(2, "Player 4’s Aura: slowed.")
	h._refresh()
	tap("ready")
	tap("roll")
	tap("sin2")
	check("10d seat card: a portrait opens the seat card, not the Sin card (%s)" % h.seat_words, h.seat_card.visible and not h.sin_card.visible)
	check("10d seat card: the name, their Sin, points and dice (%s)" % h.seat_words, h.seat_words.contains("PLAYER 3") and h.seat_words.contains("Gluttony 610 POINTS 3 DICE"))   # Stage 12j: the Sin, then the points and dice tiles
	check("10d seat card: now, Slowed with its source (%s)" % h.seat_words, h.seat_words.contains("NOW") and h.seat_words.contains("Slowed by Player 4’s Lethargic Aura. On their next turn, they roll one die twice and keep the lower."))
	check("10d seat card: since their last turn (%s)" % h.seat_words, h.seat_words.contains("SINCE THEIR LAST TURN") and h.seat_words.contains("Player 4’s Aura: slowed."))
	check("10d seat card: Sin card and Close are its only buttons (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), can_tap("seat_sin") and can_tap("seat_close") and acts() == 2)
	tap("seat_sin")
	check("10d seat card: Sin card shows that seat’s Sin card (%s)" % h.sin_words.left(60), h.sin_card.visible and not h.seat_card.visible and h.sin_words.contains("Gluttony"))
	tap("close")
	tap("sin2")
	tap("seat_close")
	check("10d seat card: Close shows the table again", not h.seat_card.visible and can_tap("pass"))
	tap("strike")
	tap("sin2")
	check("10d seat card: while an ability is armed a target’s window targets, no seat card", not h.seat_card.visible and can_tap("choose_points"))

	# --- 3. the ledger card on TOTAL: the turn explained line by line, how each die scored
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("buy")
	check("10d ledger: TOTAL opens a card (%s)" % str(can_tap("ledger_open")), can_tap("ledger_open"))
	tap("ledger_open")
	check("10d ledger: the card is up with Close and (Stage 12i) Match log only (%s)" % ", ".join(h.btn.keys().filter(func(k): return can_tap(k))), h.ledger_card.visible and can_tap("ledger_close") and can_tap("ledger_log") and acts() == 2)
	check("10d ledger: from, the roll and each die, the buy and why, TOTAL (%s)" % h.ledger_words,
		h.ledger_words == "THIS TURN | From 400 | Roll: 4, 5, 1 +90 | The 4 scores 40, the 5 scores 50; the 1 scores nothing. | Buy a die −50 | You roll it from your next turn. | TOTAL 440")
	# Stage 12i: Match log at the card's foot opens the match's log (as the win screen's Match log), over the card;
	# its Close comes back to the card
	await frames(2)
	var lb: Rect2 = h.btn.ledger_log.get_global_rect()
	var cb: Rect2 = h.btn.ledger_close.get_global_rect()
	check("12i ledger: Match log is pewter, 44 tall, over Close (%.1f pt, %s over %s)" % [lb.size.y / h.pt_k, str(lb), str(cb)],
		h.btn.ledger_log.get_meta("kind") == "outline" and absf(lb.size.y / h.pt_k - 44.0) < 0.6 and lb.end.y <= cb.position.y and h.btn.ledger_log.text == "Match log")
	tap("ledger_log")
	await process_frame
	check("12i ledger: Match log opens this match’s log over the card (%s)" % str(log_shown().slice(0, 2)),
		h.log_card.visible and h.shown_log == h.log and h.ledger_card.visible and can_tap("close_log") and not can_tap("ledger_close") and log_shown().size() >= 1)
	tap("close_log")
	await process_frame
	check("12i ledger: the log’s Close comes back to the ledger card", not h.log_card.visible and h.ledger_card.visible and can_tap("ledger_close") and can_tap("ledger_log"))
	tap("ledger_close")
	check("10d ledger: Close shows the table again", not h.ledger_card.visible and can_tap("pass"))
	check("10d dice words: doubles and lows grouped (%s / %s)" % [h.roll_words([5, 5, 2, 2, 6]), h.roll_words([6, 3])],
		h.roll_words([5, 5, 2, 2, 6]) == "The two 5s score 50 each, the 6 scores 60; the two 2s score nothing." and h.roll_words([6, 3]) == "The 6 scores 60; the 3 scores nothing.")

	# --- 4. Spark on another player's turn: named in Wrath's strip, the die ringed, the window's ember glow, the hint
	await screen([6, 4, 2,  3], 1, false, ["lust", "wrath", "gluttony", "pride"])
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	var ringed := _meta_count(h.tray, "spark_ring")
	check("10d spark: Wrath’s strip names the die (%s), it is ringed (%d), his window glows (%d), the hint says it (%s)" % [words("spark_out"), ringed, _meta_count(h.btn.sin1, "spark_glow"), h.title.text],
		words("spark_out") == "Spark the 6" and ringed == 1 and h.tray.get_child(0).has_meta("spark_ring") and _meta_count(h.btn.sin1, "spark_glow") == 1 and h.title.text == "Player 2 may Spark your 6 before you end your turn.")
	var had: int = h.s.seats[0].points
	tap("spark_out")
	check("10d spark: a tap sparks that die at once (%s, %d to %d, Spark used %s)" % [str(h.s.seats[0].last_roll), had, h.s.seats[0].points, str(h.s.seats[1].spark_used)],
		h.s.seats[1].spark_used and h.s.seats[0].last_roll[0] == 3 and h.act.is_empty() and h.s.seats[0].points == had - 60 - int(h.s.cfg.spark_loss))
	check("10d spark: after it no glow, no ring, no button", _meta_count(h, "spark_glow") == 0 and _meta_count(h, "spark_ring") == 0 and not can_tap("spark_out"))

	# --- 5. Hubris: ten marks and words
	await screen([4, 4, 4], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.turn_count = 4
	h.s.seats[3].last_roll = [4, 5, 1]
	h.s.seats[3].last_score = 90
	h._refresh()
	tap("ready")
	tap("hubris")
	var pc: int = h.hubris_odds(3, 90)
	var n: int = int(round(pc / 10.0))
	fc = h.felt_card
	check("10d hubris: armed, its card is on the felt with ten marks, %d filled for %d%% (%s)" % [n, pc, str(h.felt_marks.filled if h.felt_marks != null else -1)],
		fc != null and fc.get_meta("felt_card") == "hubris" and h.felt_marks != null and h.felt_marks.count == 10 and h.felt_marks.filled == n)
	check("10d hubris: the words (%s)" % " | ".join(h.felt_words),
		h.felt_words == ["HUBRIS", "BEAT 90", "Roll your 3 dice to beat Player 4’s last roll.", "About %d in 10: the roll scores 80 more." % n, "About %d in 10: it scores 0." % (10 - n)])   # Stage 12f: BEAT n on its own line
	check("10d hubris words at the ends: under 1 and over 9 in 10 (%s / %s)" % [str(h.odds_words(3)), str(h.odds_words(97))],
		h.odds_words(3) == ["Under 1 in 10", "Over 9 in 10"] and h.odds_words(97) == ["Over 9 in 10", "Under 1 in 10"] and h.odds_words(40) == ["About 4 in 10", "About 6 in 10"])
	tap("back")   # Stage 12f: Cancel is on the card
	check("10d hubris: cancelled, the card goes", h.felt_card == null)

	# --- the Notice motion: open 0.22 s fade and 24 pt rise, close a 0.14 s fade; Reduce Motion keeps the fades
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)   # for the Strike at its end
	tap("ready")
	tap("roll")
	h.animate = true
	h.reduce_motion = false
	tap("sin2")
	var rs: Control = h.seat_card.get_meta("riser")
	var a0: float = h.seat_card.modulate.a
	var y0: float = rs.position.y
	await _game_wait(h.NOTICE_IN + 0.03)
	var home_y: float = rs.position.y
	check("10d notice: the seat card starts clear (%.2f) and 24 pt low (%.1f px of %.1f), ends at full and home at the card’s top inset (%.2f, %.1f)" % [a0, y0 - home_y, 24.0 * h.pt_k, h.seat_card.modulate.a, home_y],
		a0 < 0.05 and absf(y0 - home_y - 24.0 * h.pt_k) < 1.0 and h.seat_card.modulate.a == 1.0 and absf(home_y - h._seat_rect().position.y * h.pt_k) < 1.0)   # Stage 12j: the card's top, 8 under the Menu's foot
	tap("seat_close")
	var still_up: bool = h.seat_card.visible
	await _game_wait(h.NOTICE_OUT + 0.05)
	check("10d notice: Close fades it out (up while fading %s), then it is gone and the table taps (%s)" % [str(still_up), str(can_tap("pass"))], still_up and not h.seat_card.visible and h.seat_card.modulate.a == 1.0 and can_tap("pass"))
	h.reduce_motion = true
	tap("ledger_open")
	var lr: Control = h.ledger_card.get_meta("riser")
	var lr_home: float = h._seat_rect().position.y * h.pt_k   # Stage 12j: the ledger card's reach starts 8 under the Menu's foot (11g: the page's top margin; 10d2 to 11e: the felt's top)
	check("10d notice under Reduce Motion: a fade, no rise (%.2f, %.1f)" % [h.ledger_card.modulate.a, lr.position.y - lr_home], h.ledger_card.modulate.a < 0.05 and absf(lr.position.y - lr_home) < 0.01)
	await _game_wait(h.NOTICE_IN + 0.03)
	tap("ledger_close")
	await _game_wait(h.NOTICE_OUT + 0.05)
	h.reduce_motion = false
	tap("strike")
	var fa: float = h.felt_card.modulate.a if h.felt_card != null else -1.0
	await _game_wait(h.NOTICE_IN + 0.03)
	check("10d notice: the target card fades in (%.2f, then %.2f)" % [fa, h.felt_card.modulate.a if h.felt_card != null else -1.0], fa >= 0.0 and fa < 0.05 and h.felt_card != null and h.felt_card.modulate.a == 1.0)
	tap("back")   # Stage 12f: Cancel is on the card
	var ghosts := _meta_count(h, "felt_ghost")
	await _game_wait(h.NOTICE_OUT + 0.05)
	check("10d notice: cancelled, the target card fades out where it was (%d ghost, then %d)" % [ghosts, _meta_count(h, "felt_ghost")], ghosts == 1 and _meta_count(h, "felt_ghost") == 0 and h.felt_card == null)
	h.animate = false


## Stage 10d2, 1 (Ben's cards after 10d's first half): the target card starts under the score, in the slim edge where the
## heavy frame does not fit; the seat card's lines in the third person; the Hubris odds' emphasis; the ledger card in the
## felt, scrolling when long.
func test_stage10d2_cards() -> void:
	# --- the target card under the score, at 2, 3 and 4 players: the name, the big number and TOTAL above it
	# on the iPhone with its insets (the shortest felt designed for), then the iPhone Max
	for dev_n in [["iphone", 2], ["iphone", 3], ["iphone", 4], ["iphone_max", 4]]:
		var n: int = dev_n[1]
		TableScreen.fake_device = dev_n[0]
		var sins: Array = ["wrath", "pride", "gluttony", "envy"].slice(0, n)
		await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(dev_n[0]))
		if n != 4:
			h.seats = n
			h.sins = sins
			h.new_match(sins.duplicate(), false)
			h.view = "handover"
		for i in n:
			give(i, 400)
		h._refresh()
		tap("ready")
		tap("roll")
		tap("strike")
		var fc: Control = h.felt_card
		var tbl: Rect2 = h.table_node.get_global_rect()
		var score: Control = _meta_node(h.table_node, "score")
		var total: Control = h.total_box
		var top: float = fc.get_global_rect().position.y if fc != null else -1.0
		# Stage 12g: the card starts under the score bar, which stays in view (the number and the total in it): as far under it
		# as the bar is from the felt's edge, 4 at least (Ben's cards "Share the space (Recommended)" and "Even within each box (Recommended)", 2026-12-29)
		var bar_foot: float = h.score_bar.get_global_rect().end.y
		var ok_total: bool = total != null and total.is_visible_in_tree() and h.score_bar.is_visible_in_tree()
		var over: float = h.score_bar.get_global_rect().position.y - tbl.position.y - h.RIM_PT * h.pt_k
		check("10d2 target on %s at %d players: the card starts a gap under the score bar (%.1f; the bar’s foot %.1f), the number and the total in view above it" % [dev_n[0], n, top / h.pt_k, bar_foot / h.pt_k],
			fc != null and absf(top - bar_foot - over) < 1.5 and top - bar_foot >= h.BAND_DICE_GAP * h.pt_k - 1.0 and score != null and score.get_global_rect().end.y <= top + 0.5 and ok_total)
		var rows_in := true
		for r in h.target_rows:
			rows_in = rows_in and fc.get_global_rect().grow(0.5).encloses(r.node.get_global_rect())
		var foot: float = h.title.get_global_rect().end.y
		check("10d2 target on %s at %d players: every row inside the card (%s), the card’s foot at the hint’s (%.1f, %.1f), %s rim" % [dev_n[0], n, str(rows_in), fc.get_global_rect().end.y / h.pt_k, foot / h.pt_k, "slim" if fc.get_meta("slim", false) else "heavy"],
			rows_in and absf(fc.get_global_rect().end.y - foot) < 1.0)
		check("10d2 target on %s at %d players: PICK on each row, 44 tall at least (%s)" % [dev_n[0], n, str(h.target_rows.map(func(r): return h.btn["pick%d" % r.seat].size.y / h.pt_k))],
			h.target_rows.all(func(r): return h.btn["pick%d" % r.seat].size.y >= 44.0 * h.pt_k - 0.5))
	TableScreen.fake_device = ""

	# --- the seat card in the third person, the pass page in the second
	await screen([4, 5, 1,  2, 2, 2], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("pick2")
	tap("choose_points")
	tap("pass")   # Player 2
	tap("ready")
	tap("roll")
	tap("sin2")
	check("10d2 seat card: the news in the third person (%s)" % h.seat_words, h.seat_words.contains("Player 1 struck them: −50."))
	tap("seat_close")
	tap("pass")   # Player 3's pass page
	var lines: Array = []
	for l in h.page.find_children("*", "Control", true, false):
		if l.has_meta("news"):
			lines.append(l.get_meta("news_words", l.text if l is Label else ""))
	check("10d2 pass page: the same news in the second person (%s)" % str(lines), lines.any(func(x): return str(x).contains("Player 1 struck you")))

	# --- Hubris: the number to beat and the 80 in bold, the chance to win bold gold, the 0 red
	await screen([4, 4, 4], 1, false, ["pride", "wrath", "gluttony", "envy"])
	h.s.turn_count = 4
	h.s.seats[3].last_roll = [4, 5, 1]
	h.s.seats[3].last_score = 90
	h._refresh()
	tap("ready")
	tap("hubris")
	var rich: Array = h.felt_rich.map(func(l): return l.text)
	var n10: int = int(round(h.hubris_odds(3, 90) / 10.0))
	# Stage 12f: the number to beat is its own line, BEAT 90 in Cinzel Bold 40 (it was bold inside the sentence); the
	# outcomes keep their emphasis
	var beats: Array = h.felt_card.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("hubris_beat"))
	check("10d2 hubris emphasis (%s; %s)" % [" | ".join(rich), beats.map(func(l): return l.text)], rich.size() == 2 and beats.size() == 1 and beats[0].text == "BEAT 90"
		and rich[0].contains("[b][color=#%s]%d in 10[/color][/b]" % [Kit.GOLD.to_html(false), n10]) and rich[0].contains("[b]80 more[/b]")
		and rich[1].contains("[color=#%s]0[/color]" % Kit.DANGER.to_html(false)))
	check("10d2 hubris: the plain words unchanged (%s)" % str(h.felt_rich.map(func(l): return l.get_parsed_text())),
		h.felt_rich.size() == 2 and h.felt_rich[0].get_parsed_text() == h.felt_words[3] and h.felt_rich[1].get_parsed_text() == h.felt_words[4])
	var card_r: Rect2 = h.felt_card.get_global_rect().grow(0.5)
	check("10d2 hubris: each sentence inside the card", h.felt_rich.all(func(l): return card_r.encloses(l.get_global_rect())))

	# --- the ledger card inside the felt; long, it scrolls and Close stays in view
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("buy")
	tap("ledger_open")
	await process_frame
	var pan: Control = (h.ledger_card.get_meta("riser") as Control).get_child(1)
	var tb: Rect2 = h.table_node.get_global_rect().grow(0.5)
	# Stage 11g (Ben's card after 11e, "Fit to its rows (Rec.)"): the card stands on the table's foot and grows as tall as
	# its rows, up to the page's top margin; until then it stayed inside the felt
	# Stage 12j: over the table from 8 under the Menu's foot; a turn that does not fit there takes the seat card's full
	# height (to 8 above the safe bottom) before its rows scroll
	var top12j: float = h._seat_rect().position.y * h.pt_k
	var reach := Rect2(tb.position.x, top12j, tb.size.x, tb.end.y - top12j).grow(0.5)
	check("10d2 ledger card: on the table’s foot, inside its reach (%s in %s), the felt’s width, not scrolling when short" % [str(pan.get_global_rect()), str(reach)], reach.encloses(pan.get_global_rect()) and absf(pan.get_global_rect().end.y - tb.end.y) < 1.0 and pan.size.x > tb.size.x - 2.0 and not h.ledger_card.get_meta("scrolls", true))
	check("10d2 ledger fade: the short card has no fade and no bar", h.ledger_fade == null and h.ledger_bar == null)
	tap("ledger_close")
	for k in 24:   # 8 until Stage 11g; the card now grows to the page's top first
		Rules.add_points(h.s, 0, -1)
		h._turn_step("Test row %d" % k, -1, "A line to make the card long.", false, [["button", "", -1]])
	h._refresh()
	tap("ledger_open")
	await process_frame
	pan = (h.ledger_card.get_meta("riser") as Control).get_child(1)
	reach = Rect2(tb.position.x, top12j, tb.size.x, h._seat_rect().end.y * h.pt_k - top12j).grow(0.5)
	check("10d2 ledger card: long, it fills the full height (%s in %s) and scrolls (%s), Close in view (%s)" % [str(pan.get_global_rect()), str(reach), str(h.ledger_card.get_meta("scrolls", false)), str(can_tap("ledger_close"))],
		reach.encloses(pan.get_global_rect()) and pan.get_global_rect().position.y < reach.position.y + 2.0 and h.ledger_card.get_meta("scrolls", false) and can_tap("ledger_close") and reach.encloses(h.btn.ledger_close.get_global_rect()))
	# the fade cue (Ben's card "Add a fade cue (Rec.)"): the rows fade at the cut edge with more beyond it, the bar only while dragged
	await process_frame
	var fade: ShaderMaterial = h.ledger_fade
	var alphas := func() -> Array:   # how much each edge fades: [top, foot], 1 for a fade
		return [fade.get_shader_parameter("fade_top"), fade.get_shader_parameter("fade_foot")]
	var rows_r: Rect2 = h.ledger_scroll.get_global_rect()
	check("10d2 ledger fade: at the top, more below: the foot fades, the top does not (%s, edges %s), at the rows’ window (%.0f to %.0f of %s)" % [str(alphas.call()), str(h.ledger_edges()), fade.get_shader_parameter("top_y"), fade.get_shader_parameter("foot_y"), str(rows_r)],
		fade != null and rows_r.size.y > 100.0 and h.ledger_edges() == [false, true] and alphas.call() == [0.0, 1.0] and absf(fade.get_shader_parameter("foot_y") - rows_r.end.y) < 1.0)
	var bar: Panel = h.ledger_bar
	var pr: Rect2 = pan.get_global_rect()
	check("10d2 ledger bar: hidden until dragged, beside the rows inside the panel (%s in %s)" % [str(bar.get_global_rect()), str(pr)],
		bar.modulate.a == 0.0 and bar.size.y > 10.0 and pr.encloses(bar.get_global_rect()) and bar.get_global_rect().position.x >= rows_r.end.x)
	h.ledger_scroll.scroll_vertical = 100000
	await process_frame
	check("10d2 ledger fade: at the foot: the top fades, the foot does not (%s, edges %s)" % [str(alphas.call()), str(h.ledger_edges())], h.ledger_edges() == [true, false] and alphas.call() == [1.0, 0.0])
	h.ledger_scroll.scroll_started.emit()
	var shown: float = bar.modulate.a
	h.ledger_scroll.scroll_ended.emit()
	check("10d2 ledger bar: shown while dragged (%.1f), gone after (%.1f), at the foot of the rows (%s)" % [shown, bar.modulate.a, str(bar.get_global_rect())],
		shown == 1.0 and bar.modulate.a == 0.0 and absf(bar.get_global_rect().end.y - rows_r.end.y) < 1.0)
	tap("ledger_close")


## Stage 10d2, 2 (Ben's card "Both as mocked (Rec.)", after 10c): the turn start after "I'm Player n" (the window lifts and
## lights, the name comes up large and settles into its line, the tokens, then the score, its line and the hint fade in;
## about 0.6 s; nothing waits on it), and the pass page's "since your last turn" rows.
func test_stage10d2_turnstart() -> void:
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.animate = true
	h.reduce_motion = false
	h.page_key = "setup"   # as from the setup page (one person against the computer has no pass page): from a page of the match the turn melts in whole (page_change_test)
	tap("ready")
	lit()   # #92: the turn start plays once the page lights up
	var w: Control = h.own_win
	var lift: float = h.TURN_LIFT_PT * h.pt_k
	var y0: float = w.position.y   # where the turn start put it, TURN_LIFT_PT under its place
	var w0: Color = w.modulate
	check("10d2 turn start: the window starts dim (%.2f)" % w0.r, w0.r < 0.7)
	# Stage 12c: the tokens and the bottom button fade in as two beats of their own (TURN_TOKENS_AT, TURN_BOTTOM_AT, 0.15
	# each), not with their parent row as until 12c, so each is read on its own
	var bottom: Control = h.btn.roll
	while bottom != null and bottom.get_parent() != h.buttons:
		bottom = bottom.get_parent()
	var tok: Control = h.token_row
	check("10d2 turn start: the tokens, the bottom button, the score and the hint start clear (%.2f, %.2f, %.2f, %.2f)" % [tok.modulate.a, bottom.modulate.a if bottom != null else -1.0, h.score_label.modulate.a, h.title.modulate.a],
		bottom != null and tok.modulate.a < 0.05 and bottom.modulate.a < 0.05 and h.score_label.modulate.a < 0.05 and h.title.modulate.a < 0.05)
	check("10d2 turn start: no large name since Stage 11d2 (the felt has no name line)", not ("turn_ghost" in h) and not ("turn_name" in h))
	check("10d2 turn start: taps do not wait for it: Roll is live from its first frame, once the page lights up (#92)", can_tap("roll"))
	# sampled in whole 1/60 s steps of the game's clock, one step either side of each boundary (the tokens' end is the
	# bottom button's start, its end the score's start), so no sample sits on one
	var tok_end: int = roundi((h.TURN_TOKENS_AT + 0.15) * 60.0)
	var bot_end: int = roundi((h.TURN_BOTTOM_AT + 0.15) * 60.0)
	await _game_step((tok_end - 1) / 60.0)
	check("12c turn start: a step before the tokens are up (%.2f s): the bottom button (%.2f) and the score (%.2f) not started" % [(tok_end - 1) / 60.0, bottom.modulate.a, h.score_label.modulate.a],
		bottom.modulate.a < 0.05 and h.score_label.modulate.a < 0.05)
	await _game_step(1.0 / 60.0)
	check("12c turn start: the tokens are up by %.2f s (%.2f)" % [tok_end / 60.0, tok.modulate.a], tok.modulate.a > 0.95)
	await _game_step((bot_end - tok_end - 1) / 60.0)
	check("12c turn start: a step before the bottom button is up (%.2f s): the score not started (%.2f)" % [(bot_end - 1) / 60.0, h.score_label.modulate.a],
		h.score_label.modulate.a < 0.05)
	await _game_step(1.0 / 60.0)
	check("12c turn start: the bottom button is up by %.2f s (%.2f)" % [bot_end / 60.0, bottom.modulate.a], bottom.modulate.a > 0.95)
	await _game_wait((40 - bot_end) / 60.0)   # to 40 steps, 0.67 s, as before 12c (0.16 + 0.5 s)
	check("10d2 turn start: the window rose TURN_LIFT_PT into its place (%.1f px of %.1f)" % [y0 - w.position.y, lift], absf(y0 - w.position.y - lift) < 0.5)
	var home_y: float = w.position.y
	check("10d2 turn start: by 0.66 s all is home: the window lit (%s) and in place (%.1f), score (%.2f), hint (%.2f)" % [str(w.modulate), w.position.y - home_y, h.score_label.modulate.a, h.title.modulate.a],
		w.modulate.is_equal_approx(Color.WHITE) and absf(w.position.y - home_y) < 0.5 and h.score_label.modulate.a == 1.0 and h.title.modulate.a == 1.0)
	h._refresh()
	check("10d2 turn start: a redraw does not play it again (score %.2f)" % h.score_label.modulate.a, h.score_label.modulate.a == 1.0)
	tap("roll")
	check("10d2 turn start: the roll goes on as before", h.s.phase != Rules.FATE)
	# a tap during it: the roll is taken at once
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.animate = true
	h.reduce_motion = false
	tap("ready")
	tap("roll")
	check("10d2 turn start: Roll tapped at once rolls (%s)" % str(h.s.seats[0].last_roll), h.s.seats[0].last_roll == [4, 5, 1])
	await _game_wait(1.5)
	# Reduce Motion: the fades alone (nothing rises, no large name)
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.animate = true
	h.reduce_motion = true
	h.page_key = "setup"
	tap("ready")
	lit()
	w = h.own_win
	await process_frame
	var y_rm: float = w.position.y
	await _game_wait(0.05)
	check("10d2 turn start under Reduce Motion: no rise (%.2f px), the score fades in (%.2f)" % [w.position.y - y_rm, h.score_label.modulate.a],
		absf(w.position.y - y_rm) < 0.01 and h.score_label.modulate.a < 0.05)
	await _game_wait(0.7)
	check("10d2 turn start under Reduce Motion: all at full by 0.75 s", h.buttons.get_children().all(func(c): return c.modulate.a == 1.0) and h.score_label.modulate.a == 1.0)
	h.reduce_motion = false
	h.animate = false
	# still and headless: nothing
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	tap("ready")
	check("10d2 turn start, still: nothing hidden", h.buttons.get_children().all(func(c): return c.modulate.a == 1.0) and h.score_label.modulate.a == 1.0)

	# --- the pass page's rows: SINCE YOUR LAST TURN, the last three, a dot in the acting seat's color, the change at the right
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	h._news(0, h.news_hit(2, "bite", {"target": 0}, 0, "−20"))
	h._news(0, h.news_hit(1, "strike", {"target": 0}, 0, "−50"))
	h._news(0, h.news_hit(3, "aura", {"target": 0}, 0, "slowed"))
	h._news(0, {"by": 2, "you": "Your die came back from Player 3", "they": "Their die came back from Player 3", "tag_you": "Your die came back from P3", "change": ""})
	h._refresh()
	var rows: Array = []
	var head := ""
	for l in h.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.has_meta("news"):
			rows.append(l)
		if l.is_visible_in_tree() and l.text == "SINCE YOUR LAST TURN":
			head = l.text
	var words: Array = rows.map(func(l): return l.text)
	check("10d2 pass page: SINCE YOUR LAST TURN and the last three rows, oldest first (%s)" % str(words), head != "" and words == ["P2 struck you", "P4 slowed you", "Your die came back from P3"])
	var r0: HBoxContainer = rows[0].get_parent() if rows.size() > 0 else null
	var dot: Label = r0.get_child(0) if r0 != null else null
	var change: Label = r0.get_child(2) if r0 != null and r0.get_child_count() > 2 else null
	check("10d2 pass page: a row’s dot in the acting seat’s color, the loss at the right in red (%s, %s)" % [change.text if change != null else "none", str(dot.get_theme_color("font_color") if dot != null else "")],
		dot != null and dot.get_theme_color("font_color").is_equal_approx(h.SEAT_COLORS[1]) and change != null and change.text == "−50" and change.get_theme_color("font_color").is_equal_approx(h.DANGER))
	check("10d2 pass page: Slowed at the right in bone (%s)" % (rows[1].get_parent().get_child(2).text if rows.size() > 1 else ""), rows.size() > 1 and rows[1].get_parent().get_child(2).text == "Slowed")
	var col_r: Rect2 = h.page.get_global_rect()
	var inside := rows.all(func(l): return col_r.encloses(l.get_parent().get_global_rect()) and l.get_parent().get_global_rect().size.y >= 30.0 * h.pt_k - 0.5)
	check("10d2 pass page: each row on the page, 30 pt tall; I’m Player 1 on screen (%s)" % str(can_tap("ready")), inside and can_tap("ready"))
	h.news[0] = []
	h._refresh()
	var any := false
	for l in h.find_children("*", "Label", true, false):
		any = any or (l.is_visible_in_tree() and l.text == "SINCE YOUR LAST TURN")
	check("10d2 pass page: no news, no heading", not any)


## Stage 10d2, step 3 (Ben's card "Both as mocked (Rec.)", after 10c): the win screen's summary from the match log, the
## winner's lit window, and the Draw with the Master between the tied windows.
func test_stage10d2_win() -> void:
	await screen([6, 5, 4,  1, 2, 3,  6, 6, 5,  4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	turns(2)
	check("10d2 win: a roll of 1, 2 and 3 sent Player 2 into Purgatory (the fall the summary counts)", h.s.seats[1].purgatory)
	# a move that takes points from another player, logged as the abilities log theirs (TableScreen._log with the snapshot)
	var snap: Array = h._points()
	var before: int = h.s.seats[2].points
	Rules.add_points(h.s, 0, -30)
	h._log(2, "used a test move on Player 1", before, snap)
	var st: Array = h.win_stats()
	check("10d2 win: stats from the log: best roll per seat, the fall, what was taken and lost (%s)" % str(st),
		st[0].best == 150 and st[1].falls == 1 and st[1].best == 0 and st[2].took == 30 and st[0].lost == 30 and st[0].took == 0 and st[2].lost == 0)
	check("10d2 win: the line under the summary names the most taken and the most falls (%s)" % h.win_foot(st),
		h.win_foot(st) == "Most taken from others: Player 3. Sent to Purgatory most: Player 2.")
	# the win screen itself
	h.s.seats[0].points = 1040
	h.s.winner = 0
	h.s.phase = Rules.OVER
	h.view = "turn"
	h._refresh()
	var rows: Array = h.page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("win_row"))
	var cells: Array = h.page.find_children("*", "Label", true, false).filter(func(n): return n.has_meta("win_cell"))
	check("10d2 win: THE MATCH has a row a player, highest first, each with its four numbers (%d rows, %d cells)" % [rows.size(), cells.size()],
		rows.size() == 4 and rows[0].get_meta("win_row") == 0 and cells.size() == 16 and _texts_deep(h.page).has("THE MATCH") and _texts_deep(h.page).has("TIMES IN\nPURGATORY") and not _texts_deep(h.page).has("LOST"))
	# 0.38.0c (audit row 20): the scores in a column of their own (SCORE, right edges in line with the header's), and the
	# key line under the table
	await process_frame
	var score_ends: Array = cells.filter(func(c): return c.get_meta("win_cell") == "SCORE").map(func(c): return snappedf(c.get_global_rect().end.x, 0.5))
	var score_head: Array = h.page.find_children("*", "Label", true, false).filter(func(l): return l.text == "SCORE")
	var head_end: float = snappedf(score_head[0].get_global_rect().end.x, 0.5) if score_head.size() == 1 else -1.0
	var texts: Array = _texts_deep(h.page)
	check("0.38.0c row 20: SCORE is a column, its four right edges and its header's at one x (%s, head %.1f), no line under the table explaining them" % [str(score_ends), head_end],
		score_ends.size() == 4 and score_ends.all(func(x): return x == head_end) and not texts.any(func(t): return str(t).begins_with("The table shows")))
	# Ben's card "A: only Purgatory centered (Recommended)", 2026-12-29: that column's numbers under the middle of its heading
	var purg_head: Label = h.page.find_children("*", "Label", true, false).filter(func(l): return l.text == "TIMES IN\nPURGATORY")[0]
	var head_w: float = purg_head.get_theme_font("font").get_string_size("PURGATORY", HORIZONTAL_ALIGNMENT_LEFT, -1, purg_head.get_theme_font_size("font_size")).x
	var head_mid: float = purg_head.get_global_rect().end.x - head_w * purg_head.get_global_transform().get_scale().x / 2.0
	var offs: Array = cells.filter(func(c): return c.get_meta("win_cell") == "TIMES IN\nPURGATORY").map(func(c): return snappedf((c.get_global_rect().position.x + c.get_theme_stylebox("normal").content_margin_left * c.get_global_transform().get_scale().x + c.get_global_rect().end.x) / 2.0 - head_mid, 0.1))
	check("win: the four Purgatory numbers are centered under their heading (%s px off)" % str(offs), offs.size() == 4 and offs.all(func(x): return absf(x) <= 1.5) and cells.filter(func(c): return c.get_meta("win_cell") == "TIMES IN\nPURGATORY").all(func(c): return c.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER))
	# Stage 10d3: nothing taken reads 0, not +0
	var took_of := func(seat: int) -> String:
		var row = rows.filter(func(r): return r.get_meta("win_row") == seat)[0]
		return cells.filter(func(c): return c.get_parent().get_parent() == row and c.get_meta("win_cell") == "POINTS\nTAKEN")[0].text
	check("10d3 win: TOOK reads 0 for nothing taken and +30 for 30 (%s, %s)" % [took_of.call(0), took_of.call(2)], took_of.call(0) == "0" and took_of.call(2) == "+30")
	check("10d2 win: the winner’s window is lit: an edge in their seat color with its glow (%s)" % str(h.win_window.edge if h.win_window != null else null),
		h.win_window != null and h.win_window.edge.is_equal_approx(h.SEAT_COLORS[0]) and h.win_window.glow and h.win_window.width > 0.0)
	check("10d2 win: points and the rule in one line (%s)" % str(_texts_deep(h.page).filter(func(t): return t.contains("highest score"))),
		_texts_deep(h.page).has("1040 points, the highest score."))
	# the Draw: the Master up between the tied windows, eyes lit (still: no motion)
	h.s.seats[2].points = 1040
	h.s.winner = -1
	h.s.draw = [0, 2]
	h._refresh()
	var m: Control = h.win_master
	var wins: Array = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("draw_window"))
	check("10d2 draw: the Master is up with his eyes lit, the two tied windows at his sides (rise %.2f, glow %.2f, %d windows)" % [m.rise if m else -1.0, m.glow if m else -1.0, wins.size()],
		m != null and m.rise == 1.0 and m.glow == 1.0 and wins.size() == 2 and wins[0].position.x + wins[0].size.x / 2.0 < m.position.x + m.size.x * 0.25 and wins[1].position.x + wins[1].size.x / 2.0 > m.position.x + m.size.x * 0.75)
	check("10d2 draw: DRAW and the same summary", h.title.text == "Draw" and h.page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("win_row")).size() == 4)
	# 3b (Ben's card "Balance them (Rec.)"): three tied, a row under him; four tied, two on each side
	h.s.seats[1].points = 1040
	h.s.draw = [0, 1, 2]
	h._refresh()
	m = h.win_master
	wins = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("draw_window"))
	var mid: float = m.position.x + m.size.x / 2.0
	var cx: Array = wins.map(func(a): return a.position.x + a.size.x / 2.0)
	check("10d2 3b draw of three: a row under the Master, one under his middle, one each side at the same distance (%s, middle %.1f)" % [str(cx), mid],
		wins.size() == 3 and wins.all(func(a): return is_equal_approx(a.position.y, wins[0].position.y) and a.position.y >= m.position.y + m.size.y - 0.5)
		and absf(cx[1] - mid) < 1.0 and absf((cx[2] - mid) - (mid - cx[0])) < 1.0 and wins[1].position.x > wins[0].position.x + wins[0].size.x and wins[2].position.x > wins[1].position.x + wins[1].size.x)
	h.s.seats[3].points = 1040
	h.s.draw = [0, 1, 2, 3]
	h._refresh()
	m = h.win_master
	wins = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("draw_window"))
	var lefts: Array = wins.filter(func(a): return a.position.x + a.size.x / 2.0 < m.position.x + m.size.x * 0.25)
	var rights: Array = wins.filter(func(a): return a.position.x + a.size.x / 2.0 > m.position.x + m.size.x * 0.75)
	check("10d2 3b draw of four: two on each side of him, at the same heights (%d left, %d right)" % [lefts.size(), rights.size()],
		wins.size() == 4 and lefts.size() == 2 and rights.size() == 2 and lefts.map(func(a): return snappedf(a.position.y, 0.5)) == rights.map(func(a): return snappedf(a.position.y, 0.5)))
	h.s.seats[1].points = 700
	h.s.seats[3].points = 640
	h.s.draw = [0, 2]
	h._refresh()
	m = h.win_master
	# animated: he rises, laughs once and stays up, eyes lit
	# (at the Draw page's own lengths, not Purgatory's: Ben's card "Back to the old speed", 2026-12-23)
	h.animate = true
	h.reduce_motion = false
	h._refresh()
	m = h.win_master
	check("10d2 draw, animated: he starts in the dark (rise %.2f)" % m.rise, m.rise == 0.0)
	await _game_wait(0.1 + h.DRAW_RISE_S + h.DRAW_LAUGH_S * 0.25)
	check("10d2 draw, animated: he is up and laughing (rise %.2f, laugh %.2f)" % [m.rise, m.laugh], m.rise == 1.0 and m.laugh > 0.3)
	await _game_wait(h.DRAW_LAUGH_S)
	check("10d2 draw, animated: the laugh is over and he stays, eyes lit (rise %.2f, laugh %.2f, glow %.2f)" % [m.rise, m.laugh, m.glow], m.rise == 1.0 and m.laugh == 0.0 and m.glow == 1.0)
	h.reduce_motion = true
	h._refresh()
	m = h.win_master
	await _game_wait(0.1 + h.DRAW_RISE_S + h.DRAW_LAUGH_S * 0.25)
	check("10d2 draw under Reduce Motion: no laugh’s movement, the eyes glow (laugh %.2f, glow %.2f)" % [m.laugh, m.glow], m.laugh == 0.0 and m.glow > 0.3)
	await _game_wait(h.DRAW_LAUGH_S)
	h.animate = false
	h.reduce_motion = false


## Stage 10d2, step 5: the motion pass (Ben's Motion card "As proposed (Rec.)", after 10c): Quiet, a QUIET_S crossfade,
## on every change a redraw makes to the same page or card (the old look kept over the new and faded out, taking no taps);
## a new view drops it and fades in on its own; Reduce Motion keeps it (a fade). The choice card takes the Notice motion.
## The winner's window gets its ember burst as it lights, once, and none under Reduce Motion.
func test_stage10d2_motion() -> void:
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	for i in 4:
		give(i, 400)
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(1.0)
	check("10d2 quiet: a new view leaves no old page over it (%d)" % h.ghost_root.get_child_count(), h.ghost_root.get_child_count() == 0)
	tap("roll")
	check("10d2 quiet: the roll (dice cast in their flares) has no old page over it (%d)" % h.ghost_root.get_child_count(), h.ghost_root.get_child_count() == 0 and h.moment_now)
	await _game_wait(2.0)
	var page_was: Control = h.page
	# Stage 12f: Feast armed puts its band card up (its name, the gold confirm, Cancel), which comes in with the Notice
	# motion, so the page as it was is dropped, not faded over it (before 12f Feast had no card and was Quiet's example)
	tap("feast")
	var g: CanvasGroup = h.ghost_root
	var fcards: Array = h.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("band_card"))
	var fa0: float = fcards[0].modulate.a if not fcards.is_empty() else -1.0
	check("10d2 quiet: Feast armed: its band card, no old page over it (%d), the gold confirm and Cancel on the card (%s, %s)" % [g.get_child_count(), str(can_tap("confirm")), words("back")],
		g.get_child_count() == 0 and h.moment_now and not fcards.is_empty() and can_tap("confirm") and fcards[0].is_ancestor_of(h.btn.confirm) and fcards[0].is_ancestor_of(h.btn.back) and words("back") == "Cancel")
	await _game_wait(h.NOTICE_IN + 0.05)
	check("10d2 notice: Feast’s band card fades in (alpha %.2f, then %.2f)" % [fa0, fcards[0].modulate.a if not fcards.is_empty() and is_instance_valid(fcards[0]) else -1.0],
		fa0 == 0.0 and is_instance_valid(fcards[0]) and fcards[0].modulate.a == 1.0)
	tap("back")   # Cancel, on the card
	await _game_wait(0.5)
	# Quiet on the same page: the Menu put up builds the page again under it; the page as it was is over the new one at
	# full alpha, taking no taps, and fades out over QUIET_S
	page_was = h.page
	tap("menu")
	var old_btns: Array = g.find_children("*", "BaseButton", true, false)
	check("10d2 quiet: the Menu put up on the same page: the page as it was is over the new one, at full alpha, taking no taps (%d nodes, %d buttons, all off %s)" % [g.get_child_count(), old_btns.size(), str(old_btns.all(func(b): return b.disabled and b.mouse_filter == Control.MOUSE_FILTER_IGNORE))],
		g.get_child_count() == 1 and g.get_child(0) == page_was and g.self_modulate.a == 1.0 and not old_btns.is_empty() and old_btns.all(func(b): return b.disabled and b.mouse_filter == Control.MOUSE_FILTER_IGNORE)
		and g.get_index() == h.view_root.get_index() + 1)
	await _game_step(h.QUIET_S * 0.5)
	var mid_a: float = g.self_modulate.a
	await _game_step(h.QUIET_S * 0.5 + 0.05)
	_game_release()
	check("10d2 quiet: it fades out over QUIET_S (%.2f half way) and goes (%d left)" % [mid_a, g.get_child_count()], mid_a > 0.2 and mid_a < 0.8 and g.get_child_count() == 0)
	# a second redraw inside the fade: one ghost, the newer, fading from the start
	tap("menu_close")
	await _game_step(h.QUIET_S * 0.5)
	tap("menu")
	var a_again: float = g.self_modulate.a
	await _game_step(h.QUIET_S * 0.75)
	var n_mid: int = g.get_child_count()
	await _game_step(h.QUIET_S * 0.5)
	_game_release()
	check("10d2 quiet: a redraw inside the fade keeps one ghost, the newer, fading from the start (alpha %.2f, %d mid, %d after)" % [a_again, n_mid, g.get_child_count()],
		a_again == 1.0 and n_mid == 1 and g.get_child_count() == 0)
	tap("menu_close")
	await _game_wait(0.5)
	tap("feast")
	await _game_wait(0.5)
	tap("confirm")
	check("10d2 quiet: Feast used (its die burns away and leaves the game, the plate counts) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	await _game_wait(1.0)
	# Strike: its target card and the choice card have their own Notice fades, so no crossfade over them
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	for i in 4:
		give(i, 400)
	h.animate = true
	h._refresh()
	tap("ready")
	await _game_wait(1.0)
	tap("roll")
	await _game_wait(2.0)
	g = h.ghost_root
	tap("strike")
	check("10d2 quiet: Strike armed (its target card fades and rises in) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	await _game_wait(0.5)
	# the choice card (Strike on Player 2: lose 50 or lend a die) comes in with the Notice motion
	tap("pick2")
	check("10d2 quiet: a target picked (the target card fades out) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	var cards: Array = h.page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("table_card"))   # Stage 12f: a VBoxContainer
	var ca: float = cards[0].modulate.a if not cards.is_empty() else -1.0
	await _game_wait(h.NOTICE_IN + 0.05)
	check("10d2 notice: the choice card fades in (alpha %.2f at first, %.2f after NOTICE_IN)" % [ca, cards[0].modulate.a if not cards.is_empty() and is_instance_valid(cards[0]) else -1.0],
		not cards.is_empty() and ca == 0.0 and is_instance_valid(cards[0]) and cards[0].modulate.a == 1.0)
	# a move that changes points (the plates count) has no old page over it
	tap("choose_points")
	check("10d2 quiet: Lose 50 (the plates count) has no old page over it (%d)" % g.get_child_count(), g.get_child_count() == 0 and h.moment_now)
	await _game_wait(1.0)
	# Reduce Motion keeps the crossfade (a fade, not a move): the Menu put up builds the page again under it
	h.reduce_motion = true
	tap("menu")
	check("10d2 quiet under Reduce Motion: the crossfade stays (%d, alpha %.2f)" % [g.get_child_count(), g.self_modulate.a], g.get_child_count() == 1 and g.self_modulate.a == 1.0 and not h.moment_now)
	await _game_wait(h.QUIET_S + 0.05)
	tap("menu_close")
	await _game_wait(0.5)
	h.reduce_motion = false
	# a card's words: Settings' Reduce motion switch fills the sheet again, its old words fading out over the new (Stage
	# 12i: the switch moved from the Menu to the main menu's Settings sheet)
	h.main_menu.visible = true
	h._refresh()
	tap("settings")
	await _game_wait(0.5)
	var rm_key: String = "set_motion" if h.btn.has("set_motion") else ""
	if rm_key != "":
		tap(rm_key)
	var cg: CanvasGroup = h.card_ghost
	check("10d2 quiet: a card filled again crossfades its words (%s: ghost %s, over the new words %s)" % [rm_key, str(cg != null and is_instance_valid(cg)), str(cg != null and is_instance_valid(cg) and cg.get_index() == cg.get_parent().get_child_count() - 1)],
		rm_key != "" and cg != null and is_instance_valid(cg) and cg.get_child_count() > 0 and cg.get_index() == cg.get_parent().get_child_count() - 1)
	await _game_wait(h.QUIET_S + 0.05)
	check("10d2 quiet: and it goes", not is_instance_valid(cg))
	if rm_key != "":
		tap(rm_key)
	await _game_wait(h.QUIET_S + 0.05)
	tap("settings_done")
	await _game_wait(0.5)
	h.main_menu.visible = false
	h._refresh()
	# the winner's ember burst: once, as the window lights; none under Reduce Motion
	await screen([6, 1, 1,  4, 4, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	h.s.seats[0].points = 940
	last_round()
	h._refresh()
	turns(3)
	_last_turn_animated()
	await _game_wait(0.1)
	var burst: Array = h.win_burst.filter(func(e): return is_instance_valid(e))
	var around := true
	var wr: Rect2 = h.win_window.get_global_rect() if h.win_window != null else Rect2()
	for e in burst:
		around = around and wr.grow(wr.size.x * 0.5).has_point(e.get_global_rect().get_center())
	check("10d2 win burst: %d flares round the winner’s window as it lights (%s, winner %d)" % [burst.size(), str(around), h.s.winner], h.s.winner == 0 and burst.size() == h.WIN_BURST_N and around)
	# drawn in front of the page's candlelight, not under it (Stage 10d2 step 6: in the win clip they were hidden under it)
	var over_light := not burst.is_empty()
	for e in burst:
		var par: Node = e.get_parent()
		for c in par.get_children():
			if c is TableScreen._BoardLight and c.get_index() > e.get_index():
				over_light = false
	check("10d2 win burst: drawn over the page’s candlelight (%s)" % str(over_light), over_light)
	await _game_wait(1.0)
	h._refresh()
	await _game_wait(0.1)
	check("10d2 win burst: once (a redraw of the page plays none: %d)" % h.win_burst.filter(func(e): return is_instance_valid(e)).size(), h.win_burst.filter(func(e): return is_instance_valid(e)).is_empty())
	await screen([6, 1, 1,  4, 4, 4], 1, false, ["wrath", "lust", "gluttony", "pride"])
	h.s.seats[0].points = 940
	last_round()
	h._refresh()
	turns(3)
	h.reduce_motion = true
	_last_turn_animated()
	await _game_wait(0.1)
	check("10d2 win burst under Reduce Motion: none (%d), the window still lights" % h.win_burst.size(), h.s.winner == 0 and h.win_burst.filter(func(e): return is_instance_valid(e)).is_empty() and h.win_window != null)
	h.animate = false
	h.reduce_motion = false


## Stage 11b (Ben's card after 0.35.1, "Separate them (Rec.)", replacing 11a's "One button, dice still"; "Keep the throw
## (Rec.)" stands): with motion on, after the entrance, a pushed touch (down and up through the viewport, as on a phone)
## on each die does nothing (no press, no sound or haptic, no throw, the dice at rest, the menu stays); one on the word
## PLAY throws the dice (they move only now) and setup opens when the throw ends. PLAY wears the kit's gold frame. On the
## iPhone and the iPhone Max.
func test_stage11a_play() -> void:
	var Room = preload("res://ui/room.gd")
	var bad := []
	for device in ["iphone", "iphone15_max"]:
		TableScreen.fake_device = device
		var d: Dictionary = TableScreen.DEVICES[device]
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], int(d.h * 2), int(d.w * 2))
		h.animate = true
		h.reduce_motion = false
		h.main_menu.visible = true
		h._refresh()
		await frames(2)
		lit()
		var room = h.room
		room._process(Room.ENTER_S + 0.1)   # past the entrance (or none): a touch now is a press, not a skip
		if room.entering() or not room.running:
			bad.append("%s: the room not running past its entrance" % device)
			continue
		var frame: Control = room.letters.ui_play_label.look.get_node_or_null("frame")
		if frame == null or frame.get_meta("piece", "") != "frame_gold":
			bad.append("%s: PLAY has no gold frame" % device)
		# #59: the dice spots are no longer touched (no dice at rest, PLAY where they were; Ben's card "Drop the die checks (Recommended)")
		for target in ["ui_play_label"]:
			var r: Rect2 = Room.slot_of(room.table, target).rect
			var at: Vector2 = h.global_position - Vector2(h.safe_l, h.safe_t) + r.get_center() * h.pt_k
			var in_play: bool = h.btn.play.get_global_rect().has_point(at)
			var still_before: bool = dice_at_rest()
			var n0: int = h.fx_n
			touch(at, true)
			var pressed: bool = room.press_amount("ui_play") > 0.0
			touch(at, false)
			await frames(1)
			var thrown: bool = room.conjure_at >= 0.0 and h.main_menu.visible and not can_tap("deal")
			room._process(Room.RELEASE_S + 0.05)
			var moving: bool = not dice_at_rest()
			room._process(Room.PUSH_S)
			await frames(2)
			if target.begins_with("dice"):
				if in_play or pressed or thrown or moving or h.fx_n != n0 or not h.main_menu.visible or room.conjure_at >= 0.0:
					bad.append("%s %s: in Play’s area %s, pressed %s, thrown %s, moving %s, feedback %d, menu %s" % [device, target, in_play, pressed, thrown, moving, h.fx_n - n0, h.main_menu.visible])
			elif not (in_play and pressed and still_before and thrown and moving and not h.main_menu.visible and can_tap("deal")):
				bad.append("%s PLAY: in its area %s, pressed %s, still before %s, thrown %s, dice moving %s, setup %s" % [device, in_play, pressed, still_before, thrown, moving, can_tap("deal")])
	TableScreen.fake_device = ""
	h.animate = false
	h._refresh()
	check("11b Play, motion on: on the iPhone and the iPhone Max PLAY wears the gold frame; a pushed touch on the word PLAY throws the dice (still before, moving after) and opens setup when the throw ends (%s)" % "; ".join(bad.slice(0, 4)), bad.is_empty())


## Stage 11a (Ben's card "The turn's total change (Rec.)"): the big number is the turn's total change and counts live
## after every change: +150 after the roll, then counting up to +220 as Feast lands, then down to +200 as Wrath's Spark
## rerolls the 6 to a 4 (Stage 11d1c: no die is bought on a Feast turn; the down step was a buy); the ledger keeps each step. With motion on and with Reduce Motion (a count is not a movement); still, whole at
## once with no tick.
func test_stage11a_count() -> void:
	for mode in ["still", "motion on", "Reduce Motion"]:
		await screen([4, 5, 6], 1, false, ["gluttony", "pride", "wrath", "envy"])
		h.animate = mode != "still"
		h.reduce_motion = mode == "Reduce Motion"
		tap("ready")
		tap("roll")
		await _game_wait(3.0)   # the dice formed and the roll's count over
		var after_roll: String = _score_text()
		var t0: int = h.ticks
		# 0.38.0d: a change pops at its source and flies in first (POP_HOLD_S + POP_FLIGHT_S), then THIS TURN counts over
		# PUNCH_S; with Reduce Motion it takes the change whole as the pop fades at its source (POP_HOLD_S)
		var half: float = h.POP_HOLD_S * 0.5 if mode == "Reduce Motion" else h.POP_HOLD_S + h.POP_FLIGHT_S + h.PUNCH_S * 0.5
		tap("feast")
		tap("confirm")
		await _game_wait(half)
		var mid_up: String = _score_text()
		await _game_wait(h.SCORE_COUNT * 0.5 + 1.5)
		var after_feast: String = _score_text()
		var ledger_feast: String = ledger_text()
		var t1: int = h.ticks
		tap("spark_out")
		spark_pick(0)
		await _game_wait(half)
		var mid_down: String = _score_text()
		await _game_wait(h.SCORE_COUNT * 0.5 + 1.5)
		var after_buy: String = _score_text()
		var n_up: int = int(mid_up.replace("+", "")) if mid_up.begins_with("+") else -1
		var n_down: int = int(mid_down.replace("+", "")) if mid_down.begins_with("+") else -1
		var counted: bool
		if mode == "still":
			counted = mid_up == "+220" and mid_down == "+200" and h.ticks == t0
		elif mode == "Reduce Motion":
			counted = mid_up == "+150" and mid_down == "+220" and t1 > t0 and h.ticks > t1   # whole as the pop fades, no flight
		else:
			counted = n_up > 150 and n_up < 220 and n_down > 200 and n_down < 220 and t1 > t0 and h.ticks > t1
		check("11a big number, %s: +150 after the roll, +220 after Feast, +200 after Wrath’s Spark, %s (%s, %s half way to Feast’s, %s, %s half way to the Spark’s, %s; ledger %s / %s)" % [mode, "whole at once, no tick" if mode == "still" else "counting up then down, with ticks", after_roll, mid_up, after_feast, mid_down, after_buy, ledger_feast, ledger_text()],
			after_roll == "+150" and after_feast == "+220" and after_buy == "+200" and counted and ledger_feast == "Roll +150 Feast +70 TOTAL 220"
			and ledger_text().begins_with("Roll +150 Feast +70 Spark") and ledger_text().ends_with("TOTAL 200"))
	h.animate = false
	h.reduce_motion = false


## Stage 11a (carried from 10d3: "again." alone on the last line of a note): no note on the Test notes card ends on a
## line holding one word, on the iPhone, the iPhone 17 and the iPhone Max, measured with the label's own font, size and
## width (a TextParagraph broken as the label breaks it).
func test_stage11a_notes() -> void:
	var lone := []
	var n := 0
	for device in ["iphone", "iphone17", "iphone_max"]:
		TableScreen.fake_device = device
		var d: Dictionary = TableScreen.DEVICES[device]
		await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], int(d.h * 2), int(d.w * 2))
		h.main_menu.visible = true
		h._refresh()
		tap("settings")   # Stage 12i: Test notes is a row of the Settings sheet
		tap("set_notes")
		await frames(2)
		for c in h.notes_list.find_children("*", "Label", true, false):
			var lb: Label = c
			if lb.autowrap_mode == TextServer.AUTOWRAP_OFF or lb.text.count(" ") + lb.text.count(" ") < 3:
				continue
			var tp := TextParagraph.new()
			tp.width = lb.size.x
			tp.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
			tp.add_string(lb.text, lb.get_theme_font("font"), lb.get_theme_font_size("font_size"))
			n += 1
			if tp.get_line_count() < 2:
				continue
			var r: Vector2i = tp.get_line_range(tp.get_line_count() - 1)
			var last: String = lb.text.substr(r.x, r.y - r.x).strip_edges()
			if not (last.contains(" ") or last.contains(" ")):
				lone.append("%s: ‘%s’" % [device, last])
		tap("notes_close")
	TableScreen.fake_device = ""
	check("11a Test notes: no note ends on a lone word, on the iPhone, iPhone 17 and iPhone Max (%d wrapped notes measured; lone: %s)" % [n, "; ".join(lone.slice(0, 4))], lone.is_empty() and n > 10)


## Stage 11a (carried from 10d3: Feast read "FREE" on its switched-off token in Purgatory): in Purgatory every token that
## cannot be used, and Buy a die, says "Purgatory" under its name (Ben's card after 11h; "In Purgatory" until then),
## before the escape roll and after one that fails;
## Envy's Glance, which works there, keeps its own line. Out of Purgatory no token says it.
func test_stage11a_purgatory_tokens() -> void:
	var subs := func(key: String) -> String:
		if not h.btn.has(key):
			return "(none)"
		var ls: Array = h.btn[key].find_children("*", "Label", true, false)
		return ls[1].text if ls.size() > 1 else ""
	var seen := []
	var ok := true
	for sins in [["gluttony", "pride", "wrath", "envy"], ["envy", "pride", "wrath", "gluttony"]]:
		await screen([4, 6, 5], 1, false, sins)
		h.s.seats[0].purgatory = true
		h.s.seats[0].last_roll = [1, 2, 3]
		h._refresh()
		tap("ready")
		for when in ["before the roll", "after a failed roll"]:
			if when != "before the roll":
				tap("roll")
				await _game_wait(3.0)
			var keys: Array = h.token_row.get_children().map(func(c): return str(c.get_meta("key", "")))
			for k in keys:
				if k == "" or k == "back":
					continue
				var sub: String = subs.call(k)
				seen.append("%s %s: %s" % [sins[0], k, sub])
				# 0.38.0c (audit row 15): every token keeps its price line in Purgatory (Purgatory is not a price)
				ok = ok and sub != h.PURG_SUB and sub == h._cost_words(k)
			ok = ok and keys.has("buy") and (sins[0] != "envy" or keys.has("glance"))
	# out of Purgatory: a cost, never "Purgatory"
	await screen([4, 6, 5], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	await _game_wait(3.0)
	var free_subs: Array = h.token_row.get_children().map(func(c): return subs.call(str(c.get_meta("key", ""))))
	check("0.38.0c Purgatory tokens: every token keeps its price line, none says Purgatory, before and after a failed escape roll; none out of Purgatory (%s; out: %s)" % ["; ".join(seen), str(free_subs)],
		ok and seen.size() >= 8 and not free_subs.has(h.PURG_SUB))


## Stage 11d1 (Ben's card "70%, drop the tithe (Rec.)"): a roll falls into Purgatory when at least 70% of its dice show 1
## to 3 (Rules.falls): 3 of 4 dice falls, 2 of 3 does not; the hint, the roll's words and the log say how many were low.
func test_stage11d1_fall() -> void:
	await screen([1, 2, 3, 6], 1, false, ["wrath", "pride", "gluttony", "envy"])
	h.s.seats[0].dice = 4
	h._refresh()
	tap("ready")
	tap("roll")
	check("11d1 fall: 3 of 4 dice on 1 to 3 is Purgatory: PURGATORY, no score, only End turn (%s / %s)" % [gold(), h.title.text], h.s.seats[0].purgatory and h.banner != null and h.banner.text == "PURGATORY"
		and h.s.seats[0].points == 0 and can_tap("pass") and acts() == 1)
	check("11d1 fall: the hint says the fall (%s)" % h.title.text, h.title.text == "You’re in Purgatory.\nRoll a 1,\u00a02,\u00a0or\u00a03 next turn to get out.")
	check("11d1 fall: the roll’s words say 3 of your 4 dice (%s)" % h.roll_note(h.last_r), h.roll_note(h.last_r) == "You rolled 1, 2, 3, 6. 3 of your 4 dice show 1,\u00a02,\u00a0or\u00a03: Purgatory. You score 0 and your turn ends. No buying or abilities until you are out.")
	check("11d1 fall: the log says 3 of 4 low (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 1 (Wrath): rolled 1, 2, 3, 6, scored 0, 3 of 4 low, into Purgatory [+0, total 0]")
	check("11d1 fall: fall_words for every die and for some (%s / %s)" % [TableScreen.fall_words(3, 3), TableScreen.fall_words(4, 5)], TableScreen.fall_words(3, 3) == "Every die shows 1,\u00a02,\u00a0or\u00a03"
		and TableScreen.fall_words(4, 5) == "4 of your 5 dice show 1,\u00a02,\u00a0or\u00a03")
	await screen([1, 2, 6], 1, false, ["wrath", "pride", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	check("11d1 fall: 2 of 3 dice on 1 to 3 does not fall: the 6 scores 60 (%s)" % h.panels[0].points.text, not h.s.seats[0].purgatory and h.banner == null and h.panels[0].points.text == "60" and can_tap("buy"))
	check("11d1: the HOWTO card counts the 70% rule out, and says both abilities awaken in round 2", h.HOWTO[2].replace("\u00a0", " ").begins_with("Too many low dice (1, 2, or 3) send you to Purgatory: " + _fall_counts())
		and h.HOWTO[1].replace("\u00a0", " ").contains("Both awaken in round 2."))


## "2 of 2, 3 of 3, 3 of 4, 4 of 5, or 5 of 6": the least low dice that fall, for 2 to 6 dice, asked of the rule.
func _fall_counts() -> String:
	var out := []
	for n in range(2, 7):
		for low in range(1, n + 1):
			var faces := []
			for k in n:
				faces.append(1 if k < low else 6)
			if Rules.falls(h.s.cfg, faces):
				out.append("%d of %d" % [low, n])
				break
	out[-1] = "or " + out[-1]
	return ", ".join(out)


## Stage 11d1 (Ben's card "Abilities open from round 2 (Rec.)"): round 1 is roll and buy only, played as built
## (rules_over {}): every ability token is off and says Round 2, Slow Drip's too; buying works; round 2 opens them.
## Tribute counts from round 1 (Ben, 2026-12-11).
func test_stage11d1_round1() -> void:
	var over_was: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {}
	await screen([6, 6, 4,  4, 1, 1], 1, false, ["gluttony", "sloth", "greed", "wrath"])
	tap("ready")
	# Stage 11d2: the two ability slots are one plate, GLUTTONY AWAKENS / IN ROUND 2, with the round-1 hint lines
	var plate_ok := func() -> String:
		var b: Control = h.btn.get("asleep")
		if b == null or not b.is_visible_in_tree():
			return "no plate"
		var buy: Control = h.btn.buy
		var row: Rect2 = h.token_row.get_global_rect()
		var want: float = 2.0 * buy.size.x + h.pt(8)
		var seen: String = " / ".join(b.find_children("*", "Label", true, false).map(func(l): return l.text))
		if h.btn.has("feast") or h.btn.has("bite") or absf(b.size.x - want) > h.pt(1.5) or absf(b.get_global_rect().position.x - row.position.x) > 0.5 or not b.disabled:   # the row rounds each share to whole pixels
			return "plate %.1f wide (want %.1f), feast %s" % [b.size.x, want, str(h.btn.has("feast"))]
		if seen != "GLUTTONY AWAKENS / IN ROUND 2":
			return "words " + seen
		return ""
	await frames()
	var why: String = plate_ok.call()
	check("11d2 round 1: before the roll one plate across both ability slots, Buy a die beside it; the hint (%s / %s)" % [why, h.title.text], why == "" and not can_tap("asleep")
		and h.title.text.replace("\u00a0", " ") == "Round 1: roll your dice. Abilities awaken in round 2." and h.Rules.block(h.s, "feast", {}) == h.Rules.asleep_text(h.s.cfg) and words("asleep") == "Gluttony awakens in round 2")
	tap("roll")
	await frames()
	why = plate_ok.call()
	check("11d2 round 1: after the roll the plate stays, buying works; the hint (%s / %s)" % [why, h.title.text], why == "" and can_tap("buy") and h.title.text.replace("\u00a0", " ") == "Round 1: buy a die for 50, or end your turn.")
	tap("buy")
	check("11d1 round 1: a die bought (%d dice, %d points)" % [h.s.seats[0].dice, h.s.seats[0].points], h.s.seats[0].dice == 4 and h.s.seats[0].points == 160 - 50)
	tap("pass")
	tap("ready")
	check("11d2 round 1: Sloth’s Slow Drip sleeps too: the plate (%s)" % words("asleep"), not h.btn.has("drip") and words("asleep") == "Sloth awakens in round 2")
	tap("roll")
	check("11d1 round 1: Slow Drip pays nothing in round 1: 4, 1, 1 scores 40 (%s)" % h.panels[1].points.text, h.panels[1].points.text == "40")
	tap("pass")
	tap("ready")
	check("11d2 round 1: Greed’s Tribute counts from round 1, so its tokens stay (%s / %s)" % [words("tribute"), str(h.btn.has("asleep"))], not h.btn.has("asleep") and words("tribute").begins_with("Tribute · ") and not can_tap("deal"))
	tap("roll")
	tap("pass")
	turns(1)
	tap("ready")
	check("11d1 round 2: the round line says so", h.s.round_number == 2 and h.header.text.begins_with("ROUND 2"))
	tap("roll")
	check("11d1 round 2: Gluttony’s abilities open (%s / %s)" % [words("feast"), words("bite")], can_tap("feast") and can_tap("bite") and not words("feast").ends_with("Round 2"))
	TableScreen.rules_over = over_was


## Stage 11d2, 4 (Ben's cards in Stage 11, "11c decided"): each plate's name and score centered under its window, 8 pt
## apart. The "i" mark on each window is gone since 0.38.0d part 8 (Ben, 2026-12-15: "i really dont like the i icon at
## all. the player should just tap the sins window"): no mark on any window, armed or not.
func test_stage11d2_plates() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 0, [4, 5, 6], ["wrath", "lust", "gluttony", "pride"].slice(0, n))
			tap("roll")
			await frames()
			var bad: Array = []
			for i in n:
				var win: Control = h.btn["sin%d" % i]
				var plate: Control = h.panels[i].plate
				var row: HBoxContainer = plate.get_child(0)
				var who: Control = row.get_child(0)
				var pts: Control = row.get_child(1)
				var mid_w: float = win.get_global_rect().get_center().x
				var group := who.get_global_rect().merge(pts.get_global_rect())
				var gap: float = (pts.get_global_rect().position.x - who.get_global_rect().end.x) / h.pt_k
				if absf(group.get_center().x - mid_w) > 1.0 or absf(gap - 8.0) > 0.5:
					bad.append("P%d: group middle %.1f, window %.1f, gap %.1f" % [i + 1, group.get_center().x, mid_w, gap])
				var marks: Array = win.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("info_mark") or (c is Label and c.text == "i"))
				if not marks.is_empty():
					bad.append("P%d: %d marks" % [i + 1, marks.size()])
			check("11d2 plates: %s at %d players: name and score centered under each window, 8 apart; no info mark (%s)" % [dev, n, "; ".join(bad)], bad.is_empty())
			# armed: the windows are targets, no marks
			tap("strike")
			await frames()
			var left := 0
			for i in n:
				left += h.btn["sin%d" % i].find_children("*", "Control", true, false).filter(func(c): return c.has_meta("info_mark") or (c is Label and c.text == "i")).size()
			check("11d2 marks: %s at %d players: none while Strike is armed (%d)" % [dev, n, left], left == 0)
	TableScreen.fake_device = ""


## Stage 11d2, setup option B (Ben's card "Setup screen: B"): the counts and the names at the top, one name a row (44
## tall, 12 apart), then at the bottom the sentence, Deal them out and Pick Sins, How to play and Main menu side by side;
## on every supported phone, at 2, 3 and 4 players, with and without Last match; nothing off the screen. Where one name
## a row would not fit (the SE at 4 players with Last match), two a row. Since Stage 13d2 (option A) the counts are of
## people, 1 to 4 (78 wide), on a 4-seat table: the people's name fields first, then a CPU's seat as words a row, each
## row a field's height, 12 apart.
func test_stage11d2_setup() -> void:
	for dev in TableScreen.SUPPORTED:
		for with_log in [false, true]:
			for n in [1, 2, 3, 4]:
				TableScreen.fake_device = dev
				await screen([], 1, true, ["gluttony", "lust", "wrath", "pride"], tall_of(dev))
				if with_log:
					h.last_log = h.log
				tap("people%d" % n)
				await frames()
				var bad: Array = layout_problems()
				var r := func(k: String) -> Rect2: return h.btn[k].get_global_rect()
				var cpu: Array = h.howto.find_children("*", "Button", true, false).filter(func(l): return l.has_meta("cpu_row"))
				cpu.sort_custom(func(a, b): return int(a.get_meta("cpu_row")) < int(b.get_meta("cpu_row")))
				if cpu.map(func(l): return l.text) != range(n, 4).map(func(i): return "Player %d · CPU" % (i + 1)) or h.name_fields.size() != n:
					bad.append("%d name fields and CPU rows %s" % [h.name_fields.size(), cpu.map(func(l): return l.text)])
				var f: Array = range(n).map(func(i): return h.name_fields[i].get_global_rect()) + cpu.map(func(l): return l.get_global_rect())
				var one_row: bool = h.names_cols == 1
				var rows := 4   # every seat's row from here on: the people's fields, then the CPUs'
				for i in rows:
					if absf(f[i].size.y - h.pt(44)) > 1.0:
						bad.append("name %d is %.1f tall" % [i, f[i].size.y / h.pt_k])
					if one_row and i > 0 and absf((f[i].position.y - f[i - 1].end.y) / h.pt_k - 12.0) > 0.6:
						bad.append("names %d and %d not 12 apart (%.2f; heights %.2f, %.2f)" % [i - 1, i, (f[i].position.y - f[i - 1].end.y) / h.pt_k, f[i - 1].size.y / h.pt_k, f[i].size.y / h.pt_k])
				if one_row and absf(f[0].size.x - h.count_row.get_global_rect().size.x) > 1.0:
					bad.append("a name is not the column’s width")
				var col: VBoxContainer = h.btn.deal.get_parent().get_parent()
				var worked: float = h._setup_h(1, col.get_child(0), col.get_child(1), col.get_child(col.get_child_count() - 4))
				if one_row != (worked <= h.lay.h - 14.0):
					bad.append("names %d a row, one a row worked out at %.1f of %.1f" % [h.names_cols, worked, h.lay.h - 14.0])
				if not one_row:
					bad.append("two names a row on a supported phone")
				for k in ["people1", "people2", "people3", "people4"]:
					if absf(r.call(k).size.x - h.pt(78)) > 1.0:
						bad.append("%s is %.1f wide" % [k, r.call(k).size.x / h.pt_k])
				var deal: Rect2 = r.call("deal")
				var pick: Rect2 = r.call("pick")
				var how: Rect2 = r.call("setup_rules")
				var menu: Rect2 = r.call("sins_menu")
				if absf(deal.position.y - pick.position.y) > 0.5 or absf(how.position.y - menu.position.y) > 0.5 or how.position.y <= deal.end.y 						or deal.position.y <= f[rows - 1].end.y or pick.position.x <= deal.end.x or menu.position.x <= how.end.x or h.btn.pick.get_meta("kind", "") != "main":
					bad.append("the bottom rows are not Deal / Pick Sins over How to play / Main menu")
				if with_log != h.btn.has("last_log") or (with_log and not (r.call("last_log").end.y < deal.position.y and r.call("last_log").position.y > f[rows - 1].end.y)):
					bad.append("Last match missing or out of place")
				check("11d2 setup on %s at %d people%s (%s)" % [dev, h.setup_people(), ", with Last match" if with_log else "", "; ".join(bad)], bad.is_empty())
	TableScreen.fake_device = ""


## Stage 11e (POLISH.md, 11d1): a Whisper swap that saves a falling roll pays 50 as it settles the roll, so the big
## number shows the roll's score less 50 and it counts with motion on (before 11e it came in whole). Since Stage 12c
## (Ben's 12b card "Pop, with -50 step", which replaces the 11e "Straight up" count) the dice pop up to the roll's own
## score, then the 50 is its own last step: the number drops to the roll less the 50, then rests there.
func test_stage11e_whisper_count() -> void:
	await screen([6, 5, 1,  1, 1, 1, 6], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 100)
	h.s.seats[1].dice = 4
	h.animate = true
	tap("ready")
	tap("roll")
	await _game_wait(3.0)
	var ticks0: int = h.ticks
	tap("whisper")
	tap("target0")
	var want: int = h.s.seats[1].points - h.roll_before
	var pops: Array = h.rev.get("pops", [])
	var cost: Dictionary = h.rev.get("cost", {})
	if pops.is_empty() or cost.is_empty():
		_game_release()
		check("11e Whisper on a falling roll, motion on: the reveal pops the dice and has the 50 as its own step (%d pops, cost %s)" % [pops.size(), str(cost)], false)
		h.animate = false
		return
	var start: float = float(h.rev.start)
	var last_at: float = float(pops[-1].at)
	await _game_step(start + last_at + h.POINT_FLY_S + 0.03)   # #86: as the last number lands
	var popped: String = _score_text()
	await _game_step(float(cost.at) + h.AFTER_FADE - last_at - h.POINT_FLY_S)
	var stepped: String = _score_text()
	await _game_step(float(h.rev.span) - float(cost.at) + 0.05)
	_game_release()
	check("11e Whisper on a falling roll, motion on: the number pops up to the roll’s own score, then steps down by the 50 (%s after the pops, %s after the step, then %s; want +%d, %d ticks; ledger %s)" % [popped, stepped, _score_text(), want, h.ticks - ticks0, ledger_text()],
		want > 0 and int(cost.n) == 50 and popped == "+%d" % (want + 50) and stepped == "+%d" % want and _score_text() == "+%d" % want
		and h.ticks - ticks0 == pops.size() + 1 and ledger_text().contains("Whisper −50"))
	h.animate = false


## Stage 11e (POLISH.md, 11d1c, measured on the SE at 4 players): the Buy token's "Not on a Feast turn" (after a Feast)
## and Feast's "Not after a buy" (after a die bought) are not drawn on the token: they are its words for the tests and
## the screen reader. The off token draws its name and cost, dimmed, and a tap on it puts its detail in the hint. On every
## supported phone at 4 players: each drawn line is inside the pill's wood (the token less Kit.wood at each end, where the
## kit keeps words), the three tokens are one width, and the detail says why.
func test_stage11e_short_lines() -> void:
	for dev in ["iphone", "iphone17", "iphone_max"]:
		for case in [["feast", "buy", "Not on a Feast turn", "Buy a die: You can’t buy a die on a turn you Feast."], ["buy", "feast", "Not after a buy", "Feast: You can’t Feast on a turn you bought a die."]]:
			await table_at(dev, 0, [4, 5, 6])
			tap("roll")
			tap(case[0])
			if case[0] == "feast":
				tap("confirm")
			await process_frame
			var b: Button = h.btn.get(case[1])
			var lines: Array = b.find_children("*", "Label", true, false) if b != null else []
			var wood: float = b.size.x - 2.0 * Kit.wood("pill_pewter", b.size.y) if b != null else 0.0
			var drawn: Array = []
			var widest := 0.0
			for l in lines:
				var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				widest = maxf(widest, w)
				drawn.append("%s %.0f" % [l.text, w])
			var widths: Array = h.token_row.get_children().filter(func(c): return c is Button and c.visible).map(func(c): return snappedf(c.size.x, 0.5))
			check("11e %s, 4 players: the off %s token draws %s inside its wood (%.1f px), not its words’ “%s”; tokens %s; its tap says why (%s)" % [dev, case[1], str(drawn), wood, case[2], str(widths), str(b.get_meta("detail", "")) if b != null else ""],
				b != null and b.disabled and lines.size() == 2 and widest <= wood and not lines.any(func(l): return l.text == case[2]) and words(case[1]).ends_with(case[2])
				and widths.size() == 3 and widths.max() - widths.min() <= 1.0 and str(b.get_meta("detail", "")) == case[3])
	TableScreen.fake_device = ""


## Stage 11e (POLISH.md, 10e build): the Menu is a line taller since Show tips again; on the smallest supported phone (the
## SE, 375 x 667) and the others, in a match at 4 players, its card is on the screen, inside the safe area, with all
## eight buttons 44 points or more and no label cut (layout_problems on the card).
func test_stage11e_menu_se() -> void:
	for dev in ["iphone", "iphone_max"]:
		await table_at(dev, 0, [4, 5, 6])
		tap("menu")
		await process_frame
		var out: Array = []
		var scr := Rect2(h.global_position, h.size)
		_walk(h.game_menu, scr, h.pt(44) - 1.0, out)
		var keys: Array = ["menu_rules", "menu_restart", "menu_main", "menu_close"]   # Stage 12i: Show tips again and Reduce motion moved to Settings
		var rects: Array = keys.map(func(k): return h.btn[k].get_global_rect() if h.btn.has(k) else Rect2())
		var top: float = rects.map(func(r): return r.position.y).min()
		var bottom: float = rects.map(func(r): return r.end.y).max()
		var smallest: float = rects.map(func(r): return r.size.y).min() / h.pt_k
		check("11e %s: the Menu’s four buttons are on the screen and 44 pt or more (smallest %.1f pt; %.0f to %.0f of %.0f px), nothing cut (%s)" % [dev, smallest, top, bottom, scr.size.y, ", ".join(out)],
			out.is_empty() and keys.all(func(k): return can_tap(k)) and smallest >= 44.0 - 0.5 and top >= scr.position.y and bottom <= scr.end.y)
		tap("menu_close")
	TableScreen.fake_device = ""

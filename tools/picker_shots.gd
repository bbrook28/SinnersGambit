## Picker v2 evidence (the Sin pick, ui/table_screen.gd _fill_pick): stills at the three supported devices' pixels, the
## contrast frames of every text (each text hidden in turn), and a 60 fps clip, drawn in an off-screen viewport.
## godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tools/picker_shots.gd
##   -> build/art_pass/review/picker_v2_built/*.png and contrast/ (then: python tools/picker_contrast.py build/art_pass/review/picker_v2_built/contrast)
## godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tools/picker_shots.gd -- clip=blend   (or clip=step: the A10 tier)
##   -> clip_<tier>/####.jpg and clip_<tier>.txt (each frame: the frame of the Sin in view, the next, the mix), then
##   ffmpeg -y -framerate 60 -i build/art_pass/review/picker_v2_built/clip_blend/%04d.jpg -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" -c:v libx264 -pix_fmt yuv420p -crf 18 build/art_pass/review/picker_v2_built/clip_blend.mp4
## godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tools/picker_shots.gd -- clip=wrath_blend   (or clip=wrath_step)
##   -> clip_wrath_<tier>/####.jpg: 5 s of Wrath's puppet in view (Stage 2), his first gesture from 1.5 s; ffmpeg as above
## The touches in the clip are mouse events pushed into the viewport (what a phone makes from a touch), not calls.
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const SinLive = preload("res://ui/sin_live.gd")
const OUT := "res://build/art_pass/review/picker_v2_built"
const PX := {"iphone": Vector2i(1179, 2556), "iphone17": Vector2i(1206, 2622), "iphone_max": Vector2i(1320, 2868)}

var vp: SubViewport
var h
var failed := false
var finger: Control


class Finger extends Control:
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 44.0, Color(1, 1, 1, 0.16))
		draw_arc(Vector2.ZERO, 46.0, 0.0, TAU, 48, Color(1, 1, 1, 0.9), 5.0, true)


func _initialize() -> void:
	var clip := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("clip="):
			clip = a.substr(5)
	for d in ["", "/contrast"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT + d))
	root.size = Vector2i(393, 852)
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_SCALE
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	if clip.begins_with("wrath_"):
		await _clip_wrath(clip.substr(6))
	elif clip != "":
		await _clip(clip)
	else:
		await _stills()
	quit(1 if failed else 0)


## The Sin pick at a device: picks already taken, sel in view.
func _picker(device: String, still: bool, picks: Array, sel: String, seats := 4) -> void:
	if h != null:
		h.get_parent().queue_free()
		await process_frame
	TableScreen.still = still
	TableScreen.fake_device = device
	vp.size = PX[device]
	var frame := Control.new()
	frame.size = Vector2(PX[device])
	vp.add_child(frame)
	h = TableScreen.new()
	h.menu_first = false
	h.sins = []
	frame.add_child(h)
	for i in 3:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false
	h.seats = seats
	h.new_match()
	h._on_pick_sins()
	h.picks = picks.duplicate()
	h.pick_sel = sel
	h._refresh()
	for i in 30:   # the card's rise and the room settled
		await process_frame
	if not h.picking or not h.pick_card.visible:
		_fail("the picker is not up")


func _stills() -> void:
	await _picker("iphone", true, [], "")
	await _shot("01_iphone_p1_wrath", true)
	await _picker("iphone", true, ["greed"], "lust")
	await _shot("02_iphone_p2_lust_idle", true)
	# Lust in her gesture: the portrait moving, held at g0 + 1.5 s of her timeline (the words are measured on 02)
	var lp = SinLive.of("lust")
	lp.load_now()   # held (still), the picker lets the frames go: loaded here, on this thread
	var art = h.pick_pages[2].get_child(0)
	art.live_hold = false
	lp.t = lp.starts[0] / lp.fps + 1.5   # the first gesture's start, seconds, + 1.5
	await _shot("03_iphone_p2_lust_gesture", false)
	art.live_hold = true
	art.queue_redraw()
	lp.frames.clear()
	h._on_pick("greed")
	await _shot("04_iphone_p2_greed_taken", true)
	h._on_pick("lust")
	h._on_pick_rules()
	await _shot("05_iphone_rules_lust", true)
	h._on_pick_rules_close()
	h._on_pick("envy")
	h._on_pick_rules()
	await _shot("06_iphone_rules_envy", true)
	await _picker("iphone17", true, ["greed", "wrath"], "sloth")
	await _shot("07_iphone17_p3_sloth", true)
	h._on_pick_rules()
	await _shot("08_iphone17_rules_sloth", true)
	await _picker("iphone_max", true, ["greed", "wrath", "pride"], "pride")
	await _shot("09_iphone_max_p4_pride_taken", true)
	h._on_pick("gluttony")
	h._on_pick_rules()
	await _shot("10_iphone_max_rules_gluttony", true)
	await _picker("iphone", true, [], "", 2)
	h._on_pick("lust")
	h._on_pick_rules()
	await _shot("11_iphone_2p_rules_lust", true)
	# Wrath's puppet (Stage 2) in his window: posed at t = 0 (the step tier holds the pose at 0 for the shot's first
	# 1/8 s), to compare with 01 (the still); then 1.0 s into his first gesture
	await _picker("iphone", true, [], "")
	var wp = SinLive.of("wrath")
	wp.load_now()
	var wart = h.pick_pages[0].get_child(0)
	SinLive.tier = "step"
	wart.live_hold = false
	wp.t = 0.0
	await _shot("12_iphone_p1_wrath_puppet_rest", false)
	if wart.puppet == null:
		_fail("Wrath's puppet is not shown")
	SinLive.tier = "blend"
	wp.t = wart.puppet.gestures[0] + 1.0 if wart.puppet else 0.0
	await _shot("13_iphone_p1_wrath_puppet_gesture", false)
	wart.live_hold = true
	wp.frames.clear()
	SinLive.focused = ""


func _shot(name: String, measure: bool) -> void:
	if failed:
		return
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, name]))
	print("shot ", name, " ", img.get_size())
	if not measure:
		return
	# each text hidden in turn: the frame without it, its rect and its ink, for tools/picker_contrast.py
	var info := {}
	var n := 0
	for key in h.pick_texts:
		var c: Control = h.pick_texts[key]
		if not is_instance_valid(c) or not c.is_visible_in_tree():
			continue
		if h.pick_rules and not key.begins_with("rules:"):
			continue   # under the sheet's shade, dimmed on purpose: not read while the sheet is up
		var ink: Color = c.get_theme_color("font_color")
		var r: Rect2 = c.get_global_rect()
		c.self_modulate.a = 0.0
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var file := "%s_bare_%02d.png" % [name, n]
		vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/contrast/%s" % [OUT, file]))
		c.self_modulate.a = 1.0
		info[key] = {"bare": file, "rect": [r.position.x, r.position.y, r.size.x, r.size.y], "ink": [ink.r8, ink.g8, ink.b8], "text": c.text}
		n += 1
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/contrast/%s_with.png" % [OUT, name]))
	var f := FileAccess.open(ProjectSettings.globalize_path("%s/contrast/%s.json" % [OUT, name]), FileAccess.WRITE)
	f.store_string(JSON.stringify({"with": name + "_with.png", "pt_px": h.pt_k, "texts": info}, " "))
	f.close()


## blend: 10.5 s, Lust living (her gesture from about 1.5 s), a swipe left to Envy at 4.5 s, a swipe right back at 6.0 s,
## a tap on her window (the rules) at 7.0 s, Close at 8.5 s, the back arrow to Greed (taken) at 9.3 s.
## step: 4 s of Lust on the A10 tier, her gesture from 0.5 s.
func _clip(tier: String) -> void:
	SinLive.tier = tier   # before the window is made: its material follows the tier
	var lp = SinLive.of("lust")
	var g0: float = lp.starts[0] / lp.fps
	var dir := "%s/clip_%s" % [OUT, tier]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for fl in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + "/" + fl))
	await _picker("iphone", false, ["greed"], "lust")
	var layer := CanvasLayer.new()
	layer.layer = 120
	vp.add_child(layer)
	finger = Finger.new()
	finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	finger.visible = false
	layer.add_child(finger)
	var secs := 10.5 if tier == "blend" else 4.0
	for i in 600:   # Lust in view: her frames in (loaded on a thread), then her clock set
		await process_frame
		if lp.ready():
			break
	lp.t = g0 - (1.5 if tier == "blend" else 0.5)
	var clip_r: Rect2 = h.pick_strip.get_parent().get_global_rect()
	var mid: Vector2 = clip_r.get_center() + Vector2(0, -clip_r.size.y * 0.1)
	var w: float = clip_r.size.x
	var plan := []   # [frame, what, at]
	if tier == "blend":
		for sw in [[4.5, -1], [6.0, 1]]:
			var from: Vector2 = mid + Vector2(-sw[1] * w * 0.28, 0)
			var to: Vector2 = from + Vector2(sw[1] * w * 0.56, 0)
			var f0 := int(sw[0] * 60.0)
			plan.append([f0, "down", from])
			for k in 12:   # 12 frames of drag (0.2 s), eased out
				plan.append([f0 + 1 + k, "move", from.lerp(to, 1.0 - pow(1.0 - (k + 1) / 12.0, 2.0))])
			plan.append([f0 + 13, "up", to])
		plan.append([int(7.0 * 60.0), "down", mid])
		plan.append([int(7.0 * 60.0) + 8, "up", mid])
		plan.append([int(8.5 * 60.0), "down", "pick_rules_close"])
		plan.append([int(8.5 * 60.0) + 8, "up", "pick_rules_close"])
		plan.append([int(9.3 * 60.0), "down", "pick_prev"])
		plan.append([int(9.3 * 60.0) + 8, "up", "pick_prev"])
	var log := PackedStringArray(["frame\tseconds\tin view\tthe frame\tthe next\tmix\ttouch"])
	var frames := int(secs * 60.0)
	for i in frames:
		var did := ""
		while not plan.is_empty() and plan[0][0] <= i:
			var p: Array = plan.pop_front()
			var at: Vector2 = p[2] if p[2] is Vector2 else h.btn[p[2]].get_global_rect().get_center()
			match p[1]:
				"down": _touch(at, true)
				"move": _slide(at)
				"up": _touch(at, false)
			did = "%s %s" % [p[1], p[2] if p[2] is String else "(%d, %d)" % [int(at.x), int(at.y)]]
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%04d.jpg" % [dir, i + 1]), 0.92)
		var fr: Array = SinLive.of(h.pick_sel).now()
		log.append("%d\t%.3f\t%s\t%s\t%s\t%.3f\t%s" % [i + 1, (i + 1) / 60.0, h.pick_sel, fr[0].resource_path.get_file(), fr[1].resource_path.get_file(), fr[2], did])
	var f := FileAccess.open(ProjectSettings.globalize_path("%s/clip_%s.txt" % [OUT, tier]), FileAccess.WRITE)
	f.store_string("tier %s (SinLive.blend() %s), %d frames at 60 fps, Lust's first gesture at %.2f s\n" % [tier, str(SinLive.blend()), frames, g0] + "\n".join(log) + "\n")
	f.close()
	print("clip ", tier, ": ", frames, " frames; ends on ", h.pick_sel, " (blend ", SinLive.blend(), ")")
	if tier == "blend" and h.pick_sel != "greed":
		_fail("the clip did not end on Greed (on %s)" % h.pick_sel)


## Wrath's puppet on the Sin pick (Stage 2): 5 s with him in view, his first gesture from 1.5 s, on the given tier.
func _clip_wrath(tier: String) -> void:
	SinLive.tier = tier
	var lp = SinLive.of("wrath")
	var dir := "%s/clip_wrath_%s" % [OUT, tier]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for fl in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + "/" + fl))
	await _picker("iphone", false, [], "wrath")
	var art = h.pick_pages[0].get_child(0)
	for i in 600:   # his layers in (loaded on a thread) and his puppet made
		await process_frame
		if art.puppet != null:
			break
	if art.puppet == null:
		_fail("Wrath's puppet is not shown")
		return
	lp.t = art.puppet.gestures[0] - 1.5
	var log := PackedStringArray(["frame	seconds	puppet clock	gesture"])
	for i in 300:
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("%s/%04d.jpg" % [dir, i + 1]), 0.92)
		log.append("%d	%.3f	%.4f	%.3f" % [i + 1, (i + 1) / 60.0, lp.puppet_t(), art.puppet.gesture_amount(fposmod(lp.puppet_t(), art.puppet.span)) if art.puppet else -1.0])
	var f := FileAccess.open(ProjectSettings.globalize_path("%s/clip_wrath_%s.txt" % [OUT, tier]), FileAccess.WRITE)
	f.store_string("tier %s, 300 frames at 60 fps
" % tier + "
".join(log) + "
")
	f.close()
	print("clip wrath ", tier, ": 300 frames")


func _touch(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	vp.push_input(e, true)
	finger.position = at
	finger.visible = down


func _slide(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = at
	e.global_position = at
	vp.push_input(e, true)
	finger.position = at


func _fail(why: String) -> void:
	if not failed:
		printerr("FAILED: ", why)
	failed = true

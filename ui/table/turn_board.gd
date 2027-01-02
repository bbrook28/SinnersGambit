## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the layout v2 turn screen up to _notification: the frames, the candlelight, the table, the board.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> even_page -> turn_board; ui/table_screen.gd is the last link. ui/table/page_change.gd extends this file.
extends "res://ui/table/even_page.gd"

# ---- layout v2: the turn screen (docs/layout-v2.md)
# The page is three layers over the whole screen: the board (the seats and the table), the effects layer (flying dice),
# then the controls (the top bar, the hint, the tokens, the bottom button, the cards on the table). Every zone has a
# fixed frame for this screen and player count (_frames), in layout points (pt_k viewport units each).


func _board_bg(root: Control) -> void:
	_candlelight(root, Rect2())


## The candlelight behind a page or a card, its pool on spot (layout points).
func _page_bg(root: Control, spot: Rect2) -> void:
	_candlelight(root, spot)


func _candlelight(root: Control, spot: Rect2) -> void:
	var full: Vector2 = size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var at := 0   # over the card's own fill (an overlay's first child), under everything else
	for c in root.get_children():
		if c is _BoardLight:
			root.remove_child(c)
			c.queue_free()
	while at < root.get_child_count() and root.get_child(at).has_meta("bleed"):
		at += 1
	var g := _BoardLight.new()
	g.name = "background"
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.set_meta("bleed", true)   # it reaches the screen's edges on purpose (placed here at every build, not in bleeds)
	root.add_child(g)
	root.move_child(g, at)
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.offset_left = -safe_l
	g.offset_top = -safe_t
	g.offset_right = safe_r
	g.offset_bottom = safe_b
	var mat := ShaderMaterial.new()
	mat.shader = _board_light_shader()
	var tbl: Rect2 = spot if spot.has_area() else lay.table
	g.set_meta("spot", tbl)
	var c_px: Vector2 = tbl.get_center() * pt_k + Vector2(safe_l, safe_t)
	mat.set_shader_parameter("full_px", full)
	mat.set_shader_parameter("center_px", c_px)
	mat.set_shader_parameter("reach_px", full * BOARD_POOL_REACH)
	mat.set_shader_parameter("swell", BOARD_POOL_SWELL)
	mat.set_shader_parameter("curtain_px", Vector2(CURTAIN_PT.x * pt_k, maxf(CURTAIN_PT.y * pt_k, full.y)))
	_Arch.border_foot = global_position.y - safe_t + (CURTAIN_PT.x + 1.0) * pt_k
	mat.set_shader_parameter("end_px", Vector2(CURTAIN_PT.x * pt_k, maxf(CURTAIN_PT.y * pt_k, full.x)))
	_wall_look(mat)
	g.material = mat
	g.held = motion_held()
	g.still_at = board_flick_still
	if spot.has_area():
		page_glow = g
	else:
		board_glow = g


## The wall and its curtains, everyday or ashen (look_on).
func _wall_look(mat: ShaderMaterial) -> void:
	var pics: Array = ASH_CURTAIN_PICS if look_on else CURTAIN_PICS
	mat.set_shader_parameter("page", ASH_WALL_EDGE if look_on else WALL_EDGE)
	mat.set_shader_parameter("lit", ASH_WALL if look_on else WALL_COL)
	mat.set_shader_parameter("curtain_left", PerfReadout.load_timed(pics[0]))
	mat.set_shader_parameter("curtain_right", PerfReadout.load_timed(pics[1]))


## The board: its fill, its roses and its metal frame, everyday or ashen. Both pairs of roses are one size.
func _felt_look(fill: ColorRect, frame: Panel) -> void:
	var pics: Array = ASH_ROSE_PICS if look_on else ROSE_PICS
	frame.self_modulate = ASH_FRAME if look_on else FRAME_GOLD
	fill.material.set_shader_parameter("felt_col", ASH_FELT if look_on else FELT_COL)
	fill.material.set_shader_parameter("rose_left", PerfReadout.load_timed(pics[0]))
	fill.material.set_shader_parameter("rose_right", PerfReadout.load_timed(pics[1]))


## A seat's window. In Purgatory, in any round: chains on it (they come and go with the Purgatory picture). In the final
## round: gray unless its player leads, a leader who is not playing in a silver edge. Everyday: the window as _arch_window left
## it. The page's build and a change of the look on a page already up both come through here.
func _window_look(i: int, b: Button) -> void:
	var art: _Arch = b.get_meta("art")
	var edge: _Arch = b.get_meta("edge")
	var held: Control = b.get_meta("held") if b.has_meta("held") else null
	var gray := look_gray(i)
	if b.has_meta("gray"):
		var was: Control = b.get_meta("gray")
		b.remove_child(was)
		was.queue_free()
		b.remove_meta("gray")
	if gray:
		var g := _Held.new()
		g.tex = PerfReadout.load_timed(purgatory_path(s.seats[i].sin))
		if g.tex == null:
			push_error("the gray window %s did not load" % purgatory_path(s.seats[i].sin))
		g.set_anchors_preset(Control.PRESET_FULL_RECT)
		g.self_modulate = art.modulate
		g.visible = not b.get_meta("art_under", false)   # the Purgatory window fully up over it is the same picture: never two stacked
		b.add_child(g)
		b.move_child(g, art.get_index() + 1)
		b.set_meta("gray", g)
	art.visible = not gray and not b.get_meta("art_under", false)
	_window_live(i, art, not gray and not b.get_meta("art_under", false))
	if held != null:
		for c in held.get_children():
			held.remove_child(c)
			c.queue_free()
		# in every round: chains are what says Purgatory, gray alone never does (Ben's card "Chains all match (Recommended)", 2027-01-01)
		var ch := _Chains.new()
		ch.set_anchors_preset(Control.PRESET_FULL_RECT)
		ch.self_modulate = held.self_modulate
		held.add_child(ch)
	if str(b.get_meta("state", "")) == "normal":
		var lead: bool = look_on and look_lead.has(i)
		edge.edge = LEADER if lead else Color(0, 0, 0, 0)
		edge.width = px(3) if lead else 0.0
		edge.glow = lead
	edge.queue_redraw()


## The window of the seat whose turn it is moves (Stage 9, D: living portraits at the table), as on the Sin pick
## (ui/sin_live.gd: its frames), with the Sin pick's tiers and holds; held (still, headless, Reduce Motion) it shows its
## still, as every other seat does (hold_tex). Not while the Master holds the seat: a held window is his (opaque once his
## look is in); on the fall itself it keeps moving under his look as it fades in. Not gray either.
func _window_live(i: int, art: _Arch, shown: bool) -> void:
	var sn: String = s.seats[i].sin
	if not real_art or sn == "" or i != s.turn or view != "turn":
		return
	var moves: bool = shown and _held_alpha(i) < 1.0
	art.hold_tex = moves
	art.live_sin = sn if moves else ""
	art.live_hold = not animate or reduce_motion
	art.live = moves
	table_live = sn if moves else ""
	table_live_win = weakref(art) if moves else null


## The light behind each leader's window and the roses on it.
func _look_leaders() -> void:
	for l in [look_lights, look_roses]:
		for c in l.get_children():
			l.remove_child(c)
			c.queue_free()
	if not look_on:
		return
	for i in look_lead:
		var spot := func() -> Rect2:
			var w: Rect2 = lay.cols[i].window
			return Rect2(w.position - w.size * _LeaderLight.SPREAD, w.size * (1.0 + 2.0 * _LeaderLight.SPREAD))
		var g := _LeaderLight.new()
		g.material.set_shader_parameter("light", Vector3(LEADER_LIGHT.r, LEADER_LIGHT.g, LEADER_LIGHT.b))
		_stand(look_lights, "light%d" % i, g, spot)
		_stand(look_roses, "roses%d" % i, _Roses.new(), func(): return lay.cols[i].window)


func _board_light_shader() -> Shader:
	if _light_shader == null:
		_light_shader = Shader.new()
		_light_shader.code = "shader_type canvas_item;
uniform vec2 full_px;              // the layer's size, pixels (the whole screen)
uniform vec2 center_px;            // the table's center, pixels
uniform vec2 reach_px;             // the pool's ellipse, pixels
uniform vec3 page : source_color;  // the wall past the pool
uniform vec3 lit : source_color;   // the wall at the pool's middle, at rest
uniform float swell = 0.08;
uniform float f = 0.0;             // the swell now, -1 to 1
uniform vec2 curtain_px;           // a curtain's strip down a side, pixels: its width, its length
uniform vec2 end_px;               // the same strip along the top and the foot
uniform sampler2D curtain_left : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D curtain_right : source_color, filter_linear_mipmap, repeat_disable;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 p = UV * full_px;
	float pool = 1.0 - smoothstep(0.0, 1.0, length((p - center_px) / reach_px));
	vec3 wall = page + (lit - page) * pool * (1.0 + swell * f);
	wall += (hash(floor(p)) - 0.5) * 1.4 / 255.0;                 // a grain under one step of gray: no bands in the dark
	// the curtain along all four edges, the left one's strip turned to the top and the right one's to the foot; in a corner
	// the strip whose edge is nearer lies over the other, so they meet on the diagonal
	vec2 q = full_px - p;
	float side = min(p.x, q.x);
	float end = min(p.y, q.y);
	vec4 s = vec4(0.0);
	vec4 e = vec4(0.0);
	if (side < curtain_px.x) {
		float v = p.y / curtain_px.y;
		s = p.x < q.x ? textureLod(curtain_left, vec2(side / curtain_px.x, v), 0.0) : textureLod(curtain_right, vec2(1.0 - side / curtain_px.x, v), 0.0);
	}
	if (end < end_px.x) {
		float v = p.x / end_px.y;
		e = p.y < q.y ? textureLod(curtain_left, vec2(end / end_px.x, v), 0.0) : textureLod(curtain_right, vec2(1.0 - end / end_px.x, v), 0.0);
	}
	vec4 under = side < end ? e : s;
	vec4 over = side < end ? s : e;
	wall = mix(wall, under.rgb, under.a);
	wall = mix(wall, over.rgb, over.a);
	COLOR = vec4(wall, 1.0);
}"
	return _light_shader


## The table's fill (A): plain plum with its roses (#125) inside the gold rim, the rim's dark edge, the table's 18 pt corner. Drawn in its
## node's own rect, so no frame moves; the table is still one rounded rectangle (shape_counts counts it).
func _felt(t: Control) -> void:
	t.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	# Stage 12g (Ben's card after 12e, "9 pt (Rec.)"): the felt in the cards' metal frame (the kit's pewter panel), drawn
	# so its metal is as thick as the wood rim it replaces (RIM_PT, 9; RIM_TIGHT_PT on a tight table): the felt's inner
	# edge, and every figure measured from it, stays where it was. The frame is the panel's metal alone
	# (panel_pewter_rim, tools/kit_pieces.py) drawn over the felt: its corner fleurs reach over the wood's corners, and
	# with the felt drawn over a whole panel they were cut off (Ben, 2026-12-12: "the fleur de lis on the edges of the
	# frame appear trimmed or cropped"). The felt reaches under the metal to FELT_UNDER_PX of the picture, 2 pixels
	# outside the panel's wood (PANEL_WOOD_INSET 38, radius 30 in tools/kit_pieces.py), so no gap shows between them.
	var rim: float = RIM_PT if lay.roomy else RIM_TIGHT_PT
	var frame_k: float = rim * pt_k / FRAME_METAL_PX   # viewport units a pixel of the frame's picture
	var under: float = FELT_UNDER_PX * frame_k / pt_k  # the felt's edge from the table's, points
	var frame := Panel.new()
	frame.name = "felt_frame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	Kit.panel(frame, "panel_pewter_rim", Vector2.ZERO, null, pt_k)
	var piece: Kit.Piece = frame.get_theme_stylebox("panel")
	piece.panel_k = frame_k
	frame.set_meta("felt_frame", true)
	var fill := ColorRect.new()
	fill.name = "surface_art"
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.set_anchors_preset(Control.PRESET_TOP_LEFT)
	fill.position = Vector2(under, under) * pt_k
	fill.set_meta("surface_art", true)
	fill.set_meta("under", under)
	var mat := ShaderMaterial.new()
	mat.shader = _felt_shader()
	mat.set_shader_parameter("radius_pt", FELT_RADIUS_PX * frame_k / pt_k)
	fill.material = mat
	_felt_look(fill, frame)
	t.add_child(fill)
	_felt_size(t, lay.table.size.y)
	t.move_child(fill, 0)
	t.add_child(frame)
	t.move_child(frame, 1)   # over the felt, under everything placed on it


func _felt_shader() -> Shader:
	if _felt_sh == null:
		_felt_sh = Shader.new()
		_felt_sh.code = "shader_type canvas_item;
uniform vec2 size_pt;          // the board, points
uniform float radius_pt = 18.0;
uniform vec3 felt_col : source_color;
uniform vec2 rose_pt;          // a pair of roses, points, in each lower corner
uniform float rose_a = 1.0;    // 0 while the price of a trip to Purgatory is asked over them (_table_clear)
uniform sampler2D rose_left : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D rose_right : source_color, filter_linear_mipmap, repeat_disable;
float sd_round(vec2 p, vec2 half_size, float r) {   // signed distance to a rounded rectangle (negative inside), points
	vec2 q = abs(p) - half_size + vec2(r);
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void fragment() {
	vec2 p = UV * size_pt;
	float d = sd_round(p - size_pt * 0.5, size_pt * 0.5, radius_pt);
	float aa = fwidth(d);
	vec2 a = vec2(p.x, p.y - size_pt.y + rose_pt.y) / rose_pt;
	vec2 b = vec2(p.x - size_pt.x + rose_pt.x, p.y - size_pt.y + rose_pt.y) / rose_pt;
	vec4 l = texture(rose_left, a);
	vec4 r = texture(rose_right, b);
	vec3 top = mix(felt_col, l.rgb, rose_a * l.a * step(a.x, 1.0) * step(0.0, a.y));
	top = mix(top, r.rgb, rose_a * r.a * step(0.0, b.x) * step(0.0, b.y));
	COLOR = vec4(top, 1.0 - smoothstep(-aa, aa, d));
}"
	return _felt_sh


## The screen in real points: the faked device, the phone's own (pixels over its scale), else guessed from its shape.
func screen_points(full: Vector2) -> Vector2:
	var a: float = full.y / maxf(full.x, 1.0)
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]
		return Vector2(d.w, d.w * a)
	if OS.has_feature("mobile"):
		var sc: float = DisplayServer.screen_get_scale()
		var win := Vector2(DisplayServer.window_get_size())
		if sc >= 1.5 and win.x > 0.0:
			return Vector2(win.x / sc, win.x / sc * a)
	if a >= 1.95:
		return Vector2(393.0, 393.0 * a)
	if a >= 1.7:
		return Vector2(375.0, 375.0 * a)
	return Vector2(852.0 / a, 852.0)


## The frames of docs/layout-v2.md for this screen and table size, in layout points from the safe area's top-left.
## Sets pt_k and band_gap. The model is the doc's, line for line. match_page: the sizes for the match page, which
## _match_frames (even_page.gd) then spreads evenly; every other page stands by these frames as they are.
func _frames(match_page := false) -> Dictionary:
	var full: Vector2 = size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var pts := screen_points(full)
	real_k = full.x / pts.x   # viewport units a real point
	var T: float = safe_t / real_k
	var B: float = safe_b / real_k
	var zoom: float = maxf(1.0, minf(pts.x / 393.0, pts.y / 852.0))
	if match_page and pts.x > pts.y and device_word() == "iPad":
		# Ben's card "Make it all larger (Recommended)", 2026-12-29: the match on an iPad held sideways is drawn at the size it
		# has upright, as far as the height it has there keeps it off the low sideways layout (SIDE_SHORT)
		zoom = maxf(zoom, minf(minf(pts.y / 393.0, pts.x / 852.0), (pts.y - T - B) / (SIDE_SHORT + 0.5)))
	# sideways: wider than tall, and (#80) wide enough at the size it is drawn for the table and the controls side by side;
	# a small, nearly square iPad window keeps the upright layout
	var need_side: float = 6.0 + 118.0 + SEAT_UNDER_WIN + 8.0 + 162.0 + 8.0
	var land: bool = pts.x > pts.y + 0.5 and pts.x / minf(zoom, (pts.y - T - B) / need_side) >= SIDE_LEAST
	# the larger message bar (2027-01-01) counts on the match's page alone: the folded Duo draws that 1% smaller, which keeps
	# its dice 10 points larger; its other pages have no such bar and stay at 1:1
	var need: float = need_side if land else (6.0 + 44.0 + 8.0 + 100.0 + SEAT_UNDER_WIN + 8.0 + 162.0 + 8.0 + (HINT_H if match_page else HINT_NEED) + 8.0 + 52.0 + 8.0 + 48.0 + 8.0)
	var other: float = minf(zoom, (pts.y - T - B) / (need - (HINT_H - HINT_NEED if match_page and not land else 0.0)))   # without the larger bar
	if (pts.y - T - B) / zoom < need:
		zoom = (pts.y - T - B) / need
	if not land and pts.x < NARROW_W and pts.y >= 800.0:
		zoom = minf(zoom, pts.x / NARROW_W)   # #80: an iPad window narrower than any phone laid out for
		other = minf(other, pts.x / NARROW_W)
	pt_k = real_k * zoom
	var H: float = pts.y / zoom
	var ws: float = size.x / pt_k   # the safe area, in layout points
	var hs: float = size.y / pt_k
	var tight: bool = H < 800.0
	var tok: float = 56.0 if tight else 60.0
	var btn_h: float = 48.0 if tight else 52.0
	var y0 := 6.0
	var y1: float = hs - 8.0
	# bar_shrink: how much smaller the larger message bar makes this page (1 where it does not); the Menu keeps its size (_match_frames)
	var f := {"land": land, "tight": tight, "zoom": zoom, "bar_shrink": other / zoom, "w": ws, "h": hs}
	var bw: float
	var bx := 16.0
	var sy: float
	var win: float
	var seats_h: float
	var around_at: Array = []   # the players' columns' top left corners round the table (f.around)
	f.short_wide = not land and tight and pts.y < 1.7 * pts.x   # the folded Duo
	f.side_even = false   # #81: sideways and wide enough for two equal halves
	f.side_short = land and hs < SIDE_SHORT   # #80: sideways and too low for a page in one column
	# #106 (Ben's cards, 2026-12-24: "Around the table (Recommended)", "Looks right (Recommended)"): the unfolded Duo held
	# sideways: the table and its controls in the middle, the players at its two sides. Any phone's sideways screen with
	# room for that takes it (a plain desktop window too); an iPad never does (base.gd, at NARROW_W, says why).
	var seat_w: float = (ws - 32.0 - AROUND_MID - 2.0 * AROUND_GAP) / 2.0
	f.around = land and not f.side_short and device_word() == "phone" and seat_w >= AROUND_SEAT
	f.side_col = land and not f.around   # sideways, the controls in a column beside the table
	band_gap = BAND_GAP_WIDE if land and not f.side_short else BAND_GAP
	f.tag_lift = 0.0   # how much higher the dice sit in a tight table, for the tags under them
	if not land:
		win = 118.0 if tight else 150.0
		bw = ws - 32.0
		seats_h = win + SEAT_UNDER_WIN
		var rest: float = (y1 - y0) - (44.0 + seats_h + HINT_H + tok + btn_h + 5.0 * 8.0)
		if rest < 162.0:
			win = maxf(100.0, win - (162.0 - rest))   # the table keeps the 162 its tight layout needs
			seats_h = win + SEAT_UNDER_WIN
			rest = (y1 - y0) - (44.0 + seats_h + HINT_H + tok + btn_h + 5.0 * 8.0)
		# The window zone is as tall as this player count's windows (Stage 4, layout B; Ben, 2026-12-05): a window is as
		# wide as its column allows, so at 3 and 4 players it is shorter than the zone, and the table takes what it leaves.
		var n0: int = s.seats.size()
		var colw0: float = (bw - (n0 - 1) * 8.0) / n0
		var fit: float = minf(colw0, win * WINDOW_RATIO) / WINDOW_RATIO
		# A roomy table is as tall as the 4-player board needs (Ben's card after 11d2b, "Shorter windows (Rec.)"): the
		# number at 56 and five full dice inside the 11d2b figures, PURGATORY and a choice card clear (_room_need).
		# Where it is short (the iPhones at 2 and 3 players), the windows give it, so at every count the board is the same.
		var t0: float = minf(rest + (win - fit), TABLE_MAX)
		# #108: the band card's BAND_GAP_MORE is not asked of the windows: the table gets more than that from the row under
		# them below (SEAT_UNDER_WIN - SEAT_UNDER), so the windows stay as tall as they were
		var room_need: float = _room_need(bw) - minf(BAND_GAP_MORE, SEAT_UNDER_WIN - SEAT_UNDER)
		# Whether the table can be roomy is judged on the height it will have: under the windows the row is SEAT_UNDER,
		# not the SEAT_UNDER_WIN that `rest` was counted with (0.38.0c: judged on t0, the iPhone at 2 and 3 players
		# passed by 0.3 pt, and the hint's 8 pt more (HINT_H 52) tipped it to the tight board under 150 pt windows), and with
		# what the windows can give, down to their floor of 100 (2027-01-01: the larger words tipped it again; judged so, two
		# and three players get the table four do, whatever the rows round it cost). Guard: table_core_test test_layout_b.
		var can_give: float = maxf(0.0, fit - 100.0)
		if minf(t0 + can_give + (SEAT_UNDER_WIN - SEAT_UNDER), TABLE_MAX) >= ROOMY_MIN and t0 < room_need:
			fit -= room_need - t0
		win = maxf(100.0, fit)
		if f.short_wide:
			# room for a tag between the dice and the hint (Ben's card "Show tags in full (Recommended)", 2026-12-22): from the
			# windows, as a short table's height is ("Shorter windows (Rec.)"); the table grows by it, the dice keep their size
			f.tag_lift = maxf(0.0, DIE_TAG_UNDER - (RIM_TIGHT_PT + INSET_TIGHT_PT + 8.0))
			win -= f.tag_lift
		# the windows are settled (with the two rows' 129, SEAT_UNDER_WIN); the row under them is SEAT_UNDER, and the
		# height that frees goes to the table
		seats_h = win + SEAT_UNDER
		rest = (y1 - y0) - (44.0 + seats_h + HINT_H + tok + btn_h + 5.0 * 8.0)
		var table: float = minf(rest, TABLE_MAX)
		var spare: float = rest - table
		var cw: float = minf(bw, CONTROLS_MAX)
		var cx: float = 16.0 + (bw - cw) / 2.0
		var y := y0
		f.bar = Rect2(16, y, ws - 16.0 - _top_right_in(), 44)
		y += 52.0
		f.seats = Rect2(16, y, bw, seats_h)
		sy = y
		y += seats_h + 8.0
		f.table = Rect2(16, y, bw, table)
		y += table + 8.0 + spare
		# where the page is drawn under 1:1 its words are held larger than it, so the hint takes the width they need (#118: a
		# small iPad window's longest hint; it was as narrow as the buttons, with the page free beside it)
		var hint_w: float = minf(bw, cw / minf(1.0, zoom))
		f.hint = Rect2(16.0 + (bw - hint_w) / 2.0, y, hint_w, HINT_H)
		y += HINT_H + 8.0
		f.tokens = Rect2(cx, y, cw, tok)
		y += tok + 8.0
		f.bottom = Rect2(cx, y, cw, btn_h)
	elif f.around:
		var mx: float = 16.0 + seat_w + AROUND_GAP
		f.bar = Rect2(16, y0, ws - 32.0, 44)
		sy = y0 + 52.0
		f.bottom = Rect2(mx, y1 - btn_h, AROUND_MID, btn_h)
		f.tokens = Rect2(mx, f.bottom.position.y - 8.0 - tok, AROUND_MID, tok)
		f.hint = Rect2(mx, f.tokens.position.y - 8.0 - HINT_H, AROUND_MID, HINT_H)
		f.table = Rect2(mx, sy, AROUND_MID, minf(f.hint.position.y - 8.0 - sy, TABLE_MAX))
		# a player on each side, or two, one over the other 12 apart; in turn order clockwise round the table
		var tall: float = y1 - sy
		var n1: int = s.seats.size()
		win = minf(((tall - 12.0) / 2.0 if n1 > 2 else tall) - SEAT_UNDER, seat_w / WINDOW_RATIO)
		seats_h = win + SEAT_UNDER
		bw = ws - 32.0
		var rx: float = ws - 16.0 - seat_w
		var half_way: float = sy + (tall - seats_h) / 2.0
		var low: float = y1 - seats_h
		match n1:
			2:
				around_at = [Vector2(bx, half_way), Vector2(rx, half_way)]
			3:
				around_at = [Vector2(bx, half_way), Vector2(rx, sy), Vector2(rx, low)]
			4:
				around_at = [Vector2(bx, sy), Vector2(rx, sy), Vector2(rx, low), Vector2(bx, low)]
			_:
				push_error("layout: no places round the table for %d players" % n1)
		f.seats = Rect2(bx, sy, bw, tall)
	else:
		# two equal halves with room in the center, where four players fit in a half (Ben's cards, 2026-12-23)
		var ctl: float = (ws - 32.0 - SIDE_MID) / 2.0
		var mid := SIDE_MID
		var half: float = SIDE_HALF / minf(1.0, zoom)
		f.side_even = ctl >= half
		if not f.side_even:
			# the table keeps that width; past the center's most, the spare goes to the controls (the SE's tokens need it)
			ctl = maxf(SIDE_CTL, ws - 32.0 - SIDE_MID - half)
			mid = clampf(ws - 32.0 - ctl - half, 8.0, SIDE_MID)
		bw = ws - 32.0 - mid - ctl
		var cx2: float = 16.0 + bw + mid
		var avail: float = y1 - y0
		win = minf(minf(220.0, maxf(118.0, avail - SEAT_UNDER_WIN - 8.0 - 260.0)), (bw - 8.0) / 2.0 / WINDOW_RATIO)
		if f.side_short:
			# #80: room for a die's tag over the home bar, from the windows as on the folded Duo upright (Ben's cards "Show tags
			# in full (Recommended)", "Shorter windows (Rec.)"); a tag's words round up where the board is drawn under 1:1
			f.tag_lift = maxf(0.0, DIE_TAG_UNDER / minf(1.0, zoom) - (RIM_TIGHT_PT + INSET_TIGHT_PT + 8.0))
			win -= f.tag_lift
		seats_h = win + SEAT_UNDER
		var rest2: float = avail - seats_h - 8.0
		sy = y0
		f.bar = Rect2(cx2, y0, ctl, 44)
		f.seats = Rect2(bx, y0, bw, seats_h)
		f.table = Rect2(bx, y0 + seats_h + 8.0, bw, minf(rest2, TABLE_MAX))
		f.bottom = Rect2(cx2, y1 - btn_h, ctl, btn_h)
		f.tokens = Rect2(cx2, y1 - btn_h - 8.0 - tok, ctl, tok)
		var hint_h: float = HINT_H / minf(1.0, zoom)   # words held larger than the page (an iPhone sideways) keep their room above and below (#118)
		f.hint = Rect2(cx2, y1 - btn_h - 8.0 - tok - 8.0 - hint_h, ctl, hint_h)
	# the top bar: Menu at its right end, the round (or FINAL ROUND) in the rest
	f.menu_left = corner_r > 0.0
	f.round_mid = f.menu_left or f.around   # the round centered at the top
	f.menu = Rect2(f.bar.end.x - MENU_W, f.bar.position.y, MENU_W, 44)
	f.round = Rect2(f.bar.position, Vector2(f.bar.size.x - MENU_W - 8.0, 44))
	if f.menu_left:
		# a camera in the top right corner (the folded Duo): Menu at the left margin, the round centered on the page between
		# the Menu and the camera's area (Ben, 2026-12-22: "Can we move it to the left side of the screen?"; his cards
		# "Centered (Recommended)", "Build it (Recommended)")
		var in_x: float = maxf(16.0 + MENU_W + 8.0, _top_right_in())
		f.menu = Rect2(16, f.bar.position.y, MENU_W, 44)
		f.round = Rect2(in_x, f.bar.position.y, ws - 2.0 * in_x, 44)
	elif f.around:
		f.round = Rect2(16.0 + MENU_W + 8.0, f.bar.position.y, ws - 2.0 * (16.0 + MENU_W + 8.0), 44)   # Ben's card "Yes, there (Recommended)", 2026-12-24
	f.win = win
	var n: int = s.seats.size()
	var colw: float = seat_w if f.around else (bw - (n - 1) * 8.0) / n
	var ww: float = minf(colw, win * WINDOW_RATIO)
	var wh: float = ww / WINDOW_RATIO
	var sw: float = minf(colw, maxf(ww + 40.0, AROUND_SEAT if f.around else 0.0))
	if f.short_wide:
		sw = colw   # short and wide (the folded Duo): the height caps the windows, so the panels fill their columns and the outer two meet the table's edges
	f.cols = []
	for i in n:
		var c: float = around_at[i].x if f.around else bx + i * (colw + 8.0)
		var cy: float = around_at[i].y if f.around else sy
		var sx: float = c + (colw - sw) / 2.0
		var py: float = cy + win + SEAT_PANEL_TOP
		f.cols.append({"column": Rect2(c, cy, colw, seats_h), "window": Rect2(c + (colw - ww) / 2.0, cy + win - wh, ww, wh),
			"panel": Rect2(sx, py, sw, SEAT_PANEL),
			"panel_active": Rect2(sx, py, sw, SEAT_PAD + PLATE_H + SEAT_PAD),
			"plate": Rect2(sx + SEAT_PANEL_IN, py + SEAT_PAD, sw - 2.0 * SEAT_PANEL_IN, PLATE_H),
			"dice": Rect2(sx + SEAT_PANEL_IN, py + SEAT_PAD + PLATE_H + PANEL_GAP, sw - 2.0 * SEAT_PANEL_IN, RIVAL_D),
			"strip": Rect2(sx, py + SEAT_PANEL + STRIP_GAP, sw, 44)})
	# the table's parts, from the table's own top-left
	var tw: float = f.table.size.x
	var th: float = f.table.size.y
	# roomy (230 or taller): the number, the total's pill under it, the pot top right, the dice along the foot
	# (_room_frames). Tight: the score with the line beside it, the band, the dice (_tight_frames).
	var roomy: bool = th >= ROOMY_MIN
	f.roomy = roomy
	f.t_name = Rect2()
	if roomy:
		_room_frames(f, tw, th)
	else:
		_tight_frames(f, tw, th)
	f.card = Rect2(f.table.position + f.t_band.position, f.t_band.size)
	return f


## The roomy table. Stage 11d2b's figures (Ben, after 11d2: "do you not feel that this is far too cramped?"; the
## figures in build/main_screen/MAIN_SCREEN_STAGES.md, "After 11d2"), minimums measured on the drawn ink by
## tests/stage11d2b_room_test.gd. The dice were 32 from the felt's inner edge until #116: now they are sized for the turn's
## count (_room_die), as wide as the score bar at most, DICE_FOOT_PT from the felt's foot. Since Stage 12g the number, its total and POT are in the score bar (BAR_*), BAR_PAD in from the
## felt's inner edge at its top; under it the band (a choice card, PURGATORY, FINAL ROUND, the Master) down to the dice.
## What gives way where a table is short: the die (the band's least stays above it). The bar keeps its size.
func _room_frames(f: Dictionary, tw: float, th: float) -> void:
	# antialiasing lights a pixel past an outline (a glyph's, a die face's filtered edge), and where a frame falls between
	# pixels (the Max: 3.36 pixels a point) that pixel is one further out: every figure is kept two pixels clear, so the
	# drawn ink meets the figure on every screen scale (tests/stage11d2b_room_test.gd measures it)
	var aa: float = 2.0 / pt_k
	var e: float = RIM_PT + ROOM_PT + aa   # the figure's 32 from the felt's inner edge, from the table's own edge
	var bar := Rect2(RIM_PT + BAR_PAD, RIM_PT + BAR_PAD, tw - 2.0 * (RIM_PT + BAR_PAD), BAR_H)
	# #116: the dice along the foot, sized for the turn's count, across the score bar's width
	var bottom: float = th - RIM_PT - DICE_FOOT_PT - aa   # the dice's foot
	var most_h: float = bottom - bar.end.y - _room_mid_need()
	var die: float = _room_die(tw, bar.size.x, most_h)
	f.score_pt = SCORE_ROOMY
	f.die = die
	_bar_frames(f, bar, BAR_LABEL_TOP, BAR_VALUE_H)
	f.t_dice = Rect2(bar.position.x, bottom - die, bar.size.x, die)
	_band_frames(f, tw, RIM_PT + CARD_INSET_PT)
	if most_h < 24.0:
		push_error("layout: a roomy table of %.1f leaves dice of %.0f under the score bar" % [th, most_h])


## #116: a roomy table's die (layout points): as many across as the turn is rolled with (_turn_dice) in a row this wide, at
## most DIE_PART of the table's width and what the height leaves under the band. The gaps are the row's own (_table_v2).
func _room_die(tw: float, row_w: float, most_h: float) -> float:
	var n: int = maxi(1, _turn_dice())
	var gap: float = 8.0 if n <= 5 else 6.0
	return floorf(minf(minf(tw * DIE_PART, most_h), (row_w - (n - 1) * gap) / n))


## The dice the turn player's turn is rolled with: before the roll the dice they hold, after it the dice of that roll. A
## die given to Feast (or to a Grasp copy of it) since still counts, so the row keeps its size to the turn's end.
func _turn_dice() -> int:
	if s == null or s.seats.is_empty():
		return 5
	var p = s.seats[s.turn]
	if s.phase == Rules.FATE:
		return p.dice
	var fed: bool = p.used.has("feast") or (p.used.has("grasp") and p.last_grasp == "feast")
	return p.last_roll.size() + (1 if fed else 0)


## The score bar's frames (table points): the bar, its two halves (t_mid_sec: THIS TURN, t_total), and in each the label's
## row and the value's row (t_score is the number's row). t_from is the total's value row (the
## name the 11d2 pill's row had: the reveal and the moments read it).
func _bar_frames(f: Dictionary, bar: Rect2, label_top: float, value_h: float) -> void:
	var half: float = bar.size.x / 2.0
	var vy: float = bar.position.y + label_top + BAR_LABEL_H
	f.t_bar = bar
	f.t_mid_sec = Rect2(bar.position, Vector2(half, bar.size.y))
	f.t_total = Rect2(bar.position.x + half, bar.position.y, half, bar.size.y)
	f.t_score = Rect2(bar.position.x, vy, half, value_h)
	f.t_from = Rect2(f.t_total.position.x, vy, half, value_h)
	f.t_label_y = bar.position.y + label_top


## The band (table points): t_mid, everything between the bar's foot and the dice's top across the felt; t_band, a
## choice card's CARD_H row centered in it, x in from the table's edge.
func _band_frames(f: Dictionary, tw: float, x: float) -> void:
	var top: float = (f.t_bar as Rect2).end.y
	f.t_mid = Rect2(x, top, tw - 2.0 * x, (f.t_dice as Rect2).position.y - top)
	f.t_band = Rect2(x, top + (f.t_mid.size.y - CARD_H) / 2.0, tw - 2.0 * x, CARD_H)


## The table height a roomy table of width tw needs: the bar, the band's least (_room_mid_need) and the die as big as
## five across allow (at most DIE_MAX), 32 (and antialiasing's two pixels) from the felt's bottom. The same sums as
## _room_frames, solved for the table's height, so the two cannot drift apart. _frames gives the windows' height to the
## table where it is shorter than this (Ben's card after 11d2b, "Shorter windows (Rec.)").
func _room_need(tw: float) -> float:
	var aa: float = 2.0 / pt_k
	var e: float = RIM_PT + ROOM_PT + aa
	var across: float = floorf((tw - 2.0 * e - 4.0 * 8.0) / 5.0)
	var die: float = minf(across, DIE_MAX)
	# 0.01 over, so _room_frames' floorf lands on the die and not one under it
	return RIM_PT + BAR_PAD + BAR_H + _room_mid_need() + die + e + 0.01


## The band's least height (from the bar's foot to the dice's top): a band card (Stage 12f: its label line, its gap and
## its row of tiles) BAND_DICE_GAP clear of the bar and of the dice, or PURGATORY's capitals PURG_GAP_PT clear of both,
## whichever needs more.
func _room_mid_need() -> float:
	var aa: float = 2.0 / pt_k
	var by_purg: float = 2.0 * (PURG_GAP_PT + aa) + float(_purg_cap_ink()[1])
	var by_card: float = BAND_LABEL_H + band_gap + CARD_H + 2.0 * BAND_DICE_GAP
	return maxf(by_purg, by_card)


## The big number's ink in its row at this size, [top from the row's top, height] (layout points): the box of every
## digit and sign it can show ("+", "−", 0 to 9) from the glyphs' outlines, so any number's ink is inside it (round
## digits stand taller than flat ones). Worked out from the font, not measured: a new font or size needs nothing.
func _number_ink(size_pt: float) -> Array:
	var ink: Array = _text_ink(cinzel_bold, [0.2, 0.25], size_pt, size_pt + 4.0, "+−0123456789")
	if ink.is_empty():
		push_error("the table: no outlines for the big number’s glyphs; its ink is taken from SCORE_INK")
		return SCORE_INK.get(int(size_pt), [0.0, size_pt])
	return ink


## PURGATORY's capitals (Cinzel Bold 40, centered in the band's CARD_H row) and the Purgatory line (Garamond TOTAL_PT,
## centered in TOTAL_ROW, any points: every digit and the line's words, the comma's tail included), [ink top from the
## row's top, ink height], from the glyphs' outlines as _number_ink (Stage 11d3: the hand-measured PURG_CAP_INK and
## PURG_LINE_INK put PURGATORY 7.3 from the dice where 8 was meant; they stay only as the fallback).
func _purg_cap_ink() -> Array:
	var ink: Array = _text_ink(cinzel_bold, [0.2, 0.25], 40.0, CARD_H, "PURGATORY")
	if ink.is_empty():
		push_error("the table: no outlines for PURGATORY’s glyphs; its ink is taken from PURG_CAP_INK")
		return PURG_CAP_INK
	return ink


func _purg_line_ink() -> Array:
	var ink: Array = _text_ink(garamond, [0.12, 0.08], TOTAL_PT, TOTAL_ROW, "0123456789, no score this turn")
	if ink.is_empty():
		push_error("the table: no outlines for the Purgatory line’s glyphs; its ink is taken from PURG_LINE_INK")
		return PURG_LINE_INK
	return ink


## The ink of any of these characters in a label of this font (trimmed as _tight, at size_pt) centered in a row row_pt
## tall: [the ink's top from the row's top, its height] in layout points; empty if the font gives no outlines.
func _text_ink(base: Font, trims: Array, size_pt: float, row_pt: float, chars: String) -> Array:
	var sz := maxi(int(ceil(size_pt * real_k - 0.001)), int(round(size_pt * pt_k)))   # the label's pixel size on the turn screen (fpx with pt_on; _frames runs before pt_on is set)
	var f: Font = _tight(base, sz, trims[0], trims[1])   # the label's font (_cinzel_label, _garamond_label)
	var ts := TextServerManager.get_primary_interface()
	var tl := TextLine.new()
	tl.add_string(chars, f, sz)
	var y0 := INF
	var y1 := -INF
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		for p in c.get("points", PackedVector3Array()):
			y0 = minf(y0, p.y)
			y1 = maxf(y1, p.y)
	if y0 == INF:
		return []
	# the label centers its line in its row: the baseline is the line's top plus the ascent
	var base_y: float = (row_pt * pt_k - f.get_height(sz)) / 2.0 + f.get_ascent(sz)
	return [(base_y + y0) / pt_k, (y1 - y0) / pt_k]


## The tight table (the SE's short one; the SE is not a supported size): the score bar shorter (its number SCORE_TIGHT),
## the band, the dice at the foot. The die gives way where the table is short.
func _tight_frames(f: Dictionary, tw: float, th: float) -> void:
	var pad: float = RIM_TIGHT_PT + INSET_TIGHT_PT
	var iw: float = tw - 2.0 * pad
	f.score_pt = SCORE_TIGHT
	var bar := Rect2(pad, pad, iw, BAR_LABEL_TOP_TIGHT + BAR_LABEL_H + BAR_VALUE_TIGHT + BAR_FOOT_TIGHT)
	_bar_frames(f, bar, BAR_LABEL_TOP_TIGHT, BAR_VALUE_TIGHT)
	# the dice: the largest that leaves the band its least and keeps five across, at most DIE_MAX
	var across: float = floorf((iw - 4.0 * 8.0) / 5.0)
	var foot: float = th - pad - float(f.tag_lift)   # the dice's foot
	var room: float = foot - bar.end.y - (CARD_H + 2.0 * BAND_DICE_GAP)
	f.die = floorf(minf(minf(across, DIE_MAX), room))
	f.t_dice = Rect2(pad, foot - f.die, iw, f.die)
	_band_frames(f, tw, pad)
	if f.die < 24.0:
		push_error("layout: a tight table of %.1f leaves dice of %.0f under the score bar" % [th, f.die])


## A full-screen layer of the turn screen; it takes no taps itself.
func _layer(parent: Control, name: String) -> Control:
	var c := Control.new()
	c.name = name
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


## Puts a node at a frame given in layout points (its parent's own).
## 0.38.0d part 5: the node gets its frame before it joins its parent. Added first, a Label that wraps
## (AUTOWRAP_WORD_SMART) into a parent already on screen works out its least height at width 0, a word a line, and the
## size set after it is held to that height: the Sin pick's one-line ability lines came out 722 x 1284 px after the
## arrows rebuilt the page (scratch/build038d/s6/autowrap_probe.gd: 2797 px tall for a 137 px line). The same order hit
## every wrapping label put by hand into a parent on screen (the moments' line on moment_layer, the hint, the Test notes
## header). Guard: fix038d_test test_put_wrap.
func _put(parent: Control, n: Control, r: Rect2) -> Control:
	if n.get_parent() != null:
		n.get_parent().remove_child(n)
	n.set_anchors_preset(Control.PRESET_TOP_LEFT)
	n.custom_minimum_size = r.size * pt_k
	n.position = r.position * pt_k
	n.size = r.size * pt_k
	parent.add_child(n)
	return n


## The turn screen (layout v2). The win screen keeps the old one until Phase B.
func _page_turn() -> void:
	if s.phase == Rules.OVER:
		_page_win()
		return
	pt_on = true
	var was := _on_screen()   # where the page before this one is drawn, in the middle of a slide too
	var focus: int = s.turn
	room_for = ""
	card_here = false
	toll_row = null
	felt_target = false
	lay = _frames(true)
	# a new roll: until its last die has landed the roller's plate keeps the total it had, the crown and FINAL ROUND
	# stay as they were, and the score, its line, the tokens and the bottom button are hidden and take no taps
	reveal_at = _reveal_time(focus)
	if reveal_at > 0.0:
		# the game's own clock (a tween, as every delayed call here: _after), not the machine's: the tests step it
		if reveal_clock != null and reveal_clock.is_valid():
			reveal_clock.kill()
		reveal_clock = _after(reveal_at, func(): pass)
		reveal_total = reveal_at
		reveal_turn = s.turn_count
	elif animate and reveal_turn == s.turn_count and reveal_clock != null and reveal_clock.is_valid() and reveal_clock.is_running():
		# built again before the dice have landed (a Sin card opened and closed, a resize): the rest of the wait still holds
		reveal_at = maxf(0.0, reveal_total - reveal_clock.get_total_elapsed_time())
	holding = reveal_at > 0.0
	# Stage 10d: the target card holds what firing does on each player, so the strips show each seat's status meanwhile
	var target_in := _target_seats()
	felt_target = not target_in.is_empty()
	# Strike's or Deal's choice, or Jealous Grasp's copies: a card on the table, in the chooser's seat colour. Built first:
	# the page makes room for it
	lay = _match_frames({"row": false, "low": [], "extra": "card"})   # the card's size, on any page
	var card := _table_card()
	card_here = card != null
	master_here = _master_kind(focus) in ["watch", "free", "fail"]
	# where everything stands: evenly spaced, with room for what is there now (even_page.gd). While the dice are in the air
	# the row under the portraits keeps its place, used or not, so nothing moves before they land
	var el := _page_needs()
	if _toll_at_once(card_here or (not act.is_empty() and act_key() == "hubris"), felt_target):
		el.extra = "toll"
	if holding and str(was.key) == _places_now():
		el.row = page_el.get("row", el.row)
		el.low = page_el.get("low", el.low)
	page_el = el
	lay = _match_frames(el)
	_places_new()
	later = []
	var root := Control.new()
	root.name = "turn"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	look_lights = _layer(root, "leader light")   # the final round: behind every window (final_look.gd)
	var board := _layer(root, "board")
	_board_bg(root)   # the background layer, first: under the board, the effects and the controls
	fx_layer = _layer(root, "effects")
	var ui := _layer(root, "controls")
	look_roses = _layer(root, "leader roses")   # ... over the board and the top bar, under the Master and every card
	purg_layer = _layer(root, "purgatory")   # #119: the Master at full screen, under every card
	_look_leaders()
	purg_lifted = null
	purg_word = null
	# Stage 12f: a card up (the target card, Hubris's, a band card) sits on its own layer over a blocker, so everything
	# under it takes no tap but the Menu (_CardBlock)
	card_layer = _layer(root, "cards")
	card_up = false
	moment_layer = _layer(root, "moments")   # Stage 11d3: the moments, over everything on the page
	escape_end = -1.0
	free_head = false
	page_gen += 1
	_moments_cut()
	_pops_prepare()   # 0.38.0d: before the plates are drawn (a seat's matching pop waits for its own)
	# Stage 13b, fourth session: a reveal from an earlier page that has already let the table go (_reveal_now ran, only
	# _reveal_end was left) died with that page's score label, which owned its tween, if the page was rebuilt within
	# AFTER_FADE (End turn tapped at once). Left set, it made the next roll without pops skip scheduling _reveal_now
	# below (rev.is_empty()), so holding stayed on and a CPU's turn waited for ever. Mid-reveal (holding) it is kept.
	if not rev.is_empty() and int(rev.gen) != page_gen and not holding:
		rev = {}
	plate_long = _plates_fit()
	# the seats: one fixed row in seat order; the player whose turn it is lights up in place
	# Stage 10b4, quick win 9 (Ben's card "Dim (Rec.)"), changed in Stage 10c ("Dim targets only (Rec.)"): while an ability
	# with targets is armed, the windows that cannot be targeted go dim; the felt and the user's own window stay lit
	dim_untargeted = false
	if not act.is_empty():
		for i in s.seats.size():
			var ai := _arm_info(i)
			dim_untargeted = dim_untargeted or ai.get("target", false)
	for i in s.seats.size():
		_stand(board, "seat%d" % i, _seat_v2(i, focus), func(): return lay.cols[i].column)
	# the table: the score, the dice and the pot on one surface
	_stand(board, "table", _table_v2(focus), func(): return lay.table)
	# the top bar: the round (or FINAL ROUND), Menu
	_top_bar(ui)
	if card != null:
		_place_card(card_layer, card)   # Stage 12f: a card up, on the cards layer (Stage 12g: in the band, the bar in view)
	# the one instruction: the hint line
	title = _garamond_label("", _hint_pt(), BONE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.set_meta("hint", true)
	title.set_meta("sizes", [title.get_theme_font_size("font_size"), fpx(HINT_PT_NARROW), fpx(HINT_PT_LEAST)])
	_wrap_even(title, true)   # 0.38.0b fault 6: no lone last line ("Player 4.")
	# Stage 12g (12e option B, "the hint alone"): the line sits in a framed strip, the kit's wood in a muted thin rim,
	# its words 10 in from each side. The strip is the label's own stylebox, so it goes and comes with the line.
	title.add_theme_stylebox_override("normal", Kit.style("inset_wood", Color.WHITE, Vector2(HINT_PAD * pt_k, 0),
		Color(MUTED, 0.6), pt_k, Kit.SLIM_STRIP * pt_k))
	title.set_meta("piece", "inset_wood")
	_stand(ui, "hint", title, func(): return lay.hint)
	# Stage 10d: the target card or the Hubris card on the felt, down over the hint's place (its sentence says it)
	_felt_cards(card_layer, target_in)
	card_up = felt_card != null or card != null
	side_panel = null
	if lay.side_col and felt_card == null:   # a band card (a Confirm, Strike's choice) is on the table: the panel stays
		_side_abilities(ui)
	if card_up:
		_card_block()
	if cpu_turn() and not person_acting() and not cpu_choosing():
		_cpu_dim(card_layer, true)   # Stage 13b: a CPU's Hubris card or Confirm is its own: dimmed, off; its answer to a Strike is read, so bright (#117, Ben's card "Bright too (Recommended)")
	# the tokens and the bottom button
	buttons = Control.new()
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ctl: Rect2 = lay.tokens.merge(lay.bottom)
	_stand(ui, "buttons", buttons, func(): return lay.tokens.merge(lay.bottom))
	token_row = HBoxContainer.new()
	token_row.add_theme_constant_override("separation", px(8))
	token_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(buttons, token_row, Rect2(lay.tokens.position - ctl.position, lay.tokens.size))
	var any := _tokens()
	# Stage 12f: with a card up its own buttons are the ones to press: the bottom button's place stays empty and the
	# tokens are drawn dimmed and switched off
	var bottom: Control = null if card_up else _bottom_v2()
	var cpu_lock: bool = cpu_turn()
	toll_row = null
	if Rules.owes(s) and not card_up and act.is_empty() and not spark_beat:   # a Spark being decided needs the dice in view
		_toll_choice()   # a computer player's too, bright: it is read, as its answer to a Strike is
	if bottom != null and cpu_lock:
		_cpu_dim(bottom)   # Stage 13b: the person's buttons, dimmed and off while a CPU plays
	if cpu_lock and spark_beat and not card_up:
		bottom = _go_on()   # Stage 13c: the Spark beat's Go on, live, in the bottom button's place
	if card_up or cpu_lock:
		for b in token_row.get_children():
			if b is Control:
				if b is BaseButton:
					b.disabled = true
				# 0.38.0c (audit row 11): the armed token keeps full strength (its gold says what is armed; at 0.45 it read
				# as off); it is switched off like the rest while the card is up
				var lit: bool = ["armed", "confirm"].has(str(b.get_meta("token", "")))
				if b.modulate.a > 0.5 and not lit:
					b.modulate.a = CARD_UNDER_DIM
				b.set_meta("under_card", true)
	# a rival's turn in the tutorial is nobody's to press either (Ben's card "No buttons (Recommended)", 2027-01-01)
	var rival_turn: bool = practice != null and s.turn != practice.ME and not person_acting()
	if (cpu_lock or rival_turn) and not card_up and not spark_beat:
		# nothing for a person to press, so nothing shown (Ben's card "Use the cross-fade (Recommended)", 2027-01-01: "during a
		# computer's turn the bottom of the screen is empty"). A card to read and the Spark beat's Go on stay
		token_row.visible = false
		if bottom != null:
			bottom.visible = false
		if cpu_lock:
			did_label = _garamond_label("", CPU_DID_PT, BONE)
			did_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			did_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			did_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			did_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_wrap_even(did_label)   # no lone last word ("die.")
			_put(ui, did_label, lay.tokens.merge(lay.bottom))
			_cpu_did_fill()
	if lay.side_short and felt_card != null:
		token_row.visible = false   # #80: the card covers them; the armed one's gold rim showed beside it
	if bottom != null:
		if purg_full() and not cpu_lock:
			# Ben's card "Full screen, End turn on top (Recommended)": in front of him, "so nobody taps an invisible button"
			_put(purg_layer, bottom, lay.bottom)
			if holding:
				bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE   # until the dice land a tap goes to the reveal's cover under it
				purg_lifted = bottom
		else:
			_stand(buttons, "big", bottom, func(): return Rect2(lay.bottom.position - lay.tokens.merge(lay.bottom).position, lay.bottom.size))
	if purg_full():
		for n in _sign_nodes():   # the sign is the Menu: in front of him too, never an unseen button
			n.reparent(purg_layer, false)
	title.text = _hint_now(any)
	if s.phase == Rules.FATE and not act.is_empty() and act.by == s.turn and ["hubris", "glance"].has(act_key()):
		title.text = _armed_hint()
	if cost_line != "" and act.is_empty():
		title.text = cost_line   # a free attack's cost changed: why (Stage 10b4)
	var free_said: String = cost_line if free_head and act.is_empty() else ""
	title.set_meta("free_key", free_key)
	cost_line = ""
	if card_hint != "":
		title.text = card_hint   # the card is the instruction: the hint says what happened
	if flash_line != "":
		title.text = flash_line   # what the last ability did, in full, until the next tap
	if hint_override != "":
		title.text = hint_override
		hint_override = ""
	if practice != null and practice.rival_playing():
		title.text = flash_line   # #101: only what just happened, as on a CPU's turn below
	if cpu_turn() and flash_line == "" and not person_acting() and not cpu_choosing():
		# Stage 13b (Ben, 2026-12-13: "The hint bar on a CPU's turn shows only what just happened and is empty
		# otherwise"; "<Sin> is playing" stays under the portrait only). The bar keeps its frame, empty, so nothing moves.
		# A person acting on the CPU's turn (their choice card, their Spark armed) keeps their own line.
		# #117: so does a CPU's choice card: the Strike it answers has just happened.
		title.text = ""
	if cpu_turn() and spark_beat and not person_acting():
		title.text = beat_hint()   # Stage 13d: the beat says what it is for, only while it lasts (_end_beat redraws)
	tip_under = title.text
	if tip_bar != "":
		title.text = tip_bar   # a first-match tip, until the next tap
	_hint_two_lines()
	_even_hint()
	pt_on = false
	for f in later:
		f.call()
	later = []
	if reveal_at > 0.0:
		# the big +N counts up from +0 as it comes in (Stage 8), to the number it shows: the roll's own score, or (Stage
		# 11e) the turn's total change when a step came with the roll (a Whisper swap that saved a falling roll pays 50 as
		# it settles it: the number shows the roll less 50, and it did not count; POLISH.md, 11d1)
		var big_n: int = s.seats[focus].points - roll_before
		# a roll into Purgatory scores nothing and does not count
		var counts: bool = score_label != null and is_instance_valid(score_label) and not s.seats[focus].purgatory and big_n > 0 and score_label.text == _sgn(big_n)
		# the line under the score, which already says the total, waits for the count to land (Stage 8e, Ben's card "Line
		# after count"); with Reduce Motion on it comes with the score (the count still runs there, but nothing is held
		# back for it)
		var line_waits: bool = counts and not reduce_motion
		# Stage 12b: the scoring dice pop one by one and the number counts with them (_score_reveal); else as before
		var pops: Array = _pop_plan(focus, big_n) if counts and REVEAL_POPS else []
		rev_after = SCORE_COUNT
		rev_now_at = reveal_at
		rev_count_at = reveal_at + SCORE_COUNT
		var hidden: Array = [score_label, total_box, token_row, bottom] + ([title] if not pops.is_empty() and not cpu_turn() else [])   # a computer's bar is empty: it stays, so nothing blinks
		for n in hidden:
			if n != null and is_instance_valid(n):
				n.modulate.a = 0.0
				if not pops.is_empty() or (n == total_box and line_waits):
					continue   # _count_score or _score_reveal shows them
				var tw: Tween = n.create_tween()
				tw.tween_interval(reveal_at)
				tw.tween_property(n, "modulate:a", _rest_a(n), 0.15)
		if not pops.is_empty():
			_score_reveal(focus, big_n, pops, bottom)
		elif counts:
			_count_score(score_label, big_n, reveal_at, [total_box] if line_waits else [])
		# no taps on what is hidden: the tokens and the bottom button are switched off, and a blocker lies over them and
		# the table, so a second tap on Roll lands on nothing
		locked = []
		for b in _buttons_in(buttons) + ([purg_lifted] if purg_lifted != null else []):
			if not b.disabled:
				b.disabled = true
				locked.append(b)
		reveal_block = Control.new()
		reveal_block.mouse_filter = Control.MOUSE_FILTER_STOP
		reveal_block.set_meta("reveal_lock", true)
		_put(ui, reveal_block, Rect2(lay.table.position, lay.table.size))
		# Stage 12b: a tap on the table or the controls while the roll is revealed ends the reveal at once
		reveal_block.gui_input.connect(_on_reveal_tap)
		for r in [lay.tokens, lay.bottom]:   # not the Menu beside the big button: it opens in the middle of a roll too
			var cover := Control.new()
			cover.mouse_filter = Control.MOUSE_FILTER_STOP
			cover.set_meta("reveal_lock", true)
			reveal_block.add_child(cover)
			cover.position = (r.position - lay.table.position) * pt_k
			cover.size = r.size * pt_k
			cover.gui_input.connect(_on_reveal_tap)
		if rev.is_empty():
			_after(reveal_at, _reveal_now.bind(page_gen))
	if free_said != "" and title.text.replace("\u00A0", " ") == free_said:
		_free_head()   # Stage 11d3: FREE ATTACKS over the hint's why
	if turn_start_due:
		turn_start_due = false
		_turn_start(ui)
	if awaken_closed:
		awaken_closed = false
		_moment()   # Stage 11d3c: the awakening's card has gone and the board is back: no crossfade of the old page
	_slide(was)
	# Stage 11d3: the awakening on a player's first turn of round 2, else FINAL ROUND opening a turn of the final round
	if _awaken_on():
		_awaken_start()
	elif _final_open_on():
		_final_open_start()
	elif _room_lives() and view == "turn" and not cross_run:
		_room_open_start()


var melting := false   # this redraw is the new page of a melt (page_change.gd)


## The turn start (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the storyboard is
## build/main_screen/stage10c/mockups/storyboard_turnstart_iphone.png): after "I'm Player n" the player's window rises into
## place and lights (0 to 0.30 of TURN_START_S's 0.6 s), the tokens and the bottom button fade in (0 to 0.15), then the
## score, its total and the hint (0.45 to 0.60). Until Stage 11d2 their name also came up large in the middle of the felt
## and settled into the name line; the cleaner board has no name line, so that part is gone with it (a question for Ben
## in build/main_screen/handoff_stage_11d2.md). Only the look moves: every button takes its tap from the first
## frame (nothing is locked). Reduce Motion: the fades alone (the window lights where it is). Still and headless:
## nothing (animate is off).
func _turn_start(ui: Control) -> void:
	if not animate:
		return
	var k: float = TURN_START_S / 0.6
	var fade_in := func(n: Control, at: float, dur: float) -> void:
		if n == null or not is_instance_valid(n):
			return
		var rest: float = _rest_a(n)
		n.modulate.a = 0.0
		var tw := n.create_tween()
		tw.tween_interval(at * k)
		tw.tween_property(n, "modulate:a", rest, dur * k)
	if own_win != null and is_instance_valid(own_win):
		var w: Control = own_win
		var lit: Color = w.modulate   # the window's own look (it is lit in place; nothing else is changed)
		w.modulate = Color(lit.r * 0.45, lit.g * 0.45, lit.b * 0.45, lit.a)
		var tw := w.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if melting:
			tw.set_meta("with_melt", true)   # it rises as the last page melts away (page_change.gd, _hold_new)
		tw.tween_property(w, "modulate", lit, 0.3 * k)
		if not reduce_motion:
			var home: float = w.position.y
			w.position.y = home + TURN_LIFT_PT * pt_k
			tw.tween_property(w, "position:y", home, 0.3 * k)
	if melting:
		return   # the rest is there as the last page melts away: a fade of its own would leave it empty for a moment
	# Stage 12c: the tokens, then the bottom button, a beat each after the window (they came with it until 12c)
	if buttons != null and is_instance_valid(buttons):
		for c in buttons.get_children():
			fade_in.call(c, TURN_TOKENS_AT if c == token_row else TURN_BOTTOM_AT, 0.15)
	for n in [score_label, total_box, title]:
		fade_in.call(n, 0.45, 0.15)


## The red bar in the top bar: DANSE MACABRE once it has started, and with · BEAT n once a player has 1000 (Ben's card "On the
## card at 700 (Recommended)", 2026-12-29; where that does not fit, BEAT n goes smaller first, and only then FINAL · BEAT n), or
## the round; while a roll is still landing, what it said before the roll.
func _final_banner() -> void:
	var waits := _bar_waits()   # asked before pt_on changes
	var was_on := pt_on
	pt_on = true   # its sizes are layout points, also when a moment fills it in on a page already drawn
	var words := ""
	if holding or waits:
		words = final_shown
	elif cross_hold or reach_hold:
		words = final_shown   # what it said before the crossing: BEAT n, or the whole bar, comes when the moment ends (dying_room.gd)
	else:
		var fl := Rules.final_leader(s)
		if fl >= 0:
			# 0.38.0d (D18, c11a): on the leader's own turn it says they lead (it asked them to beat their own score)
			var tail: String = "BEAT %d" % s.seats[fl].points
			if fl == s.turn and not Rules.final_tied(s):
				tail = "YOU LEAD" if not by_rival(fl) else "%s LEADS" % seat_tag(fl).to_upper()
			words = FINAL_NAME + " · " + tail
			if _final_w(FINAL_NAME, tail, FINAL_BEAT_LEAST) > px(_final_rect().size.x - 20 - SIGN_LINES):
				words = "FINAL · " + tail
		elif s.danse:
			# nobody has reached it yet: the goal, as in the rounds before (Ben's card "Add GOAL 1000 (Recommended)", 2027-01-01)
			var goal := "GOAL %d" % int(s.cfg.win)
			words = FINAL_NAME + " · " + goal
			if _final_w(FINAL_NAME, "· " + goal, FINAL_BEAT_LEAST) > px(_final_rect().size.x - 20 - SIGN_LINES):
				words = "FINAL · " + goal
		final_shown = words
	final_box.visible = words != ""
	header.visible = words == ""
	if round_plaque != null and is_instance_valid(round_plaque):
		round_plaque.visible = header.visible
	var parts: PackedStringArray = words.split(" · ")
	final_label.text = parts[0]
	final_beat.text = parts[1] if parts.size() > 1 else ""
	if final_beat.text.begins_with("GOAL"):
		final_beat.text = "· " + final_beat.text   # his words have the dot
	final_beat.visible = parts.size() > 1   # the name alone stands in the middle
	# the goal is no larger than the message bar's words, so a narrow column has no size of its own for it
	var pt_size: float = minf(FINAL_BEAT_PT, _hint_pt()) if final_beat.text.begins_with("· GOAL") else FINAL_BEAT_PT
	while pt_size > FINAL_BEAT_LEAST and _final_w(final_label.text, final_beat.text, pt_size) > px(_final_rect().size.x - 20 - SIGN_LINES):
		pt_size -= 1.0
	final_beat.add_theme_font_size_override("font_size", fpx(pt_size))
	final_row.add_theme_constant_override("separation", roundi(_final_gap(final_beat.text, pt_size)))
	# the words in the bar's middle, or, where they would reach the menu's lines, in the middle of what is left of them
	var wide: float = _final_w(final_label.text, final_beat.text, pt_size) if parts.size() > 1 else _cinzel_w(final_label.text, FINAL_PT)
	final_pad.custom_minimum_size.x = px(SIGN_LINES) if wide > px(_final_rect().size.x - 2.0 * SIGN_LINES - 12.0) else 0.0
	final_pad.visible = final_pad.custom_minimum_size.x > 0.0
	final_row.move_child(final_pad, 0 if _lines_left() else -1)
	if help_btn != null and is_instance_valid(help_btn) and help_btn.has_meta("sign") and help_btn.get_parent() == final_box.get_parent():
		_place_sign()
	pt_on = was_on


## The size the message bar's words start at on this screen.
func _hint_pt() -> float:
	return HINT_PT_NARROW if lay.side_col and lay.hint.size.x < HINT_NARROW_W else HINT_PT


## Should the bar keep its last words for now? ui/table/overtake.gd: while a player is taking the lead.
func _bar_waits() -> bool:
	return false


## How wide the final round's bar needs to be for its words (viewport units), the last ones at beat_pt.
func _final_w(first: String, last: String, beat_pt: float) -> float:
	return _cinzel_w(first, FINAL_PT) + _final_gap(last, beat_pt) + _cinzel_w(last, beat_pt)


## The room between the bar's name and its last words (viewport units): before a dot it is the space that follows the dot,
## so the dot stands in the middle of its gap (Ben's card "Build it now (Recommended)", 2027-01-01).
func _final_gap(last: String, beat_pt: float) -> float:
	return _cinzel_w("· G", beat_pt) - _cinzel_w("·G", beat_pt) if last.begins_with("· ") else float(px(FINAL_GAP))


## Seconds until the last die of a new roll of this seat has landed (0 when nothing is landing).
func _reveal_time(i: int) -> float:
	if not animate or s.phase == Rules.FATE or seen_rolls.size() <= i or seen_rolls[i] == null:
		return 0.0
	var faces: Array = s.seats[i].last_roll
	var was_r: Array = seen_rolls[i]
	if was_r == faces or was_r.size() == faces.size() + 1:
		return 0.0   # unchanged, or a die left the row (Feast, a die lent)
	var changed := 0
	for j in faces.size():
		if not (j < was_r.size() and was_r[j] == faces[j] and was_r.size() == faces.size()):
			changed += 1
	return (changed - 1) * _die_step(changed) + ANIM_DIE if changed > 0 else 0.0


## The total a plate shows: the turn player's from before the roll while it is still landing.
func _shown_pts(i: int) -> int:
	if holding and i == s.turn and seen_points.size() > i:
		return seen_points[i]
	return s.seats[i].points


func _shown_purg(i: int) -> bool:
	if holding and i == s.turn:
		return roll_purg
	return s.seats[i].purgatory


## The roll has landed: the plates take the new totals (counted up), the crown and FINAL ROUND follow, and the tokens and
## the bottom button take taps again. Nothing else is rebuilt.
func _reveal_now(gen: int) -> void:
	if gen != page_gen or not holding or page == null or not is_instance_valid(page):
		return
	holding = false
	pt_on = true
	for i in s.seats.size():
		_plate_again(i)
	hit_reveal = {}
	if final_box != null and is_instance_valid(final_box):
		_final_banner()
	_cpu_did_fill()
	pt_on = false
	for b in locked:
		if is_instance_valid(b):
			b.disabled = false
	locked = []
	if purg_lifted != null and is_instance_valid(purg_lifted):
		purg_lifted.mouse_filter = Control.MOUSE_FILTER_STOP
	purg_lifted = null
	if reveal_block != null and is_instance_valid(reveal_block):
		reveal_block.queue_free()
	reveal_block = null
	_settle_page()   # what the dice decided takes its place now, and not before
	revealed.emit()
	_cue_update()   # the roll has landed: what to tap next can be shown


## What the computer has done this turn, in the empty place of the buttons: the words of now, at the largest size that
## fits there. Filled when the page is built and again when its dice have landed (pt_on set by the caller).
func _cpu_did_fill() -> void:
	if did_label == null or not is_instance_valid(did_label):
		return
	did_label.text = cpu_did()
	var place: Rect2 = lay.tokens.merge(lay.bottom)
	var at := CPU_DID_PT
	while at > 16.0 and _para_h(did_label.text, at, place.size.x) > place.size.y:
		at -= 1.0
	var fs := fpx(at)
	did_label.add_theme_font_override("font", _tight(garamond, fs, 0.12, 0.08))
	did_label.add_theme_font_size_override("font_size", fs)
	_rebreak(did_label)   # its lines at this size


## How tall words are in Garamond at pt, wrapped at wpt (layout points).
func _para_h(words: String, pt: float, wpt: float) -> float:
	var fs := fpx(pt)
	return _tight(garamond, fs, 0.12, 0.08).get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, px(wpt), fs, -1,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y / pt_k


## Seat i's plate drawn again where it stands, on a page already up (pt_on set by the caller).
func _plate_again(i: int) -> void:
	var old: Control = panels[i].get("plate")
	if old == null or not is_instance_valid(old):
		return
	var nw := _plate_v2(i)
	var par := old.get_parent()
	par.add_child(nw)
	par.move_child(nw, old.get_index())
	nw.position = old.position
	nw.size = old.size
	par.remove_child(old)
	old.queue_free()
	panels[i].plate = nw
	panels[i].points = nw.get_meta("points")
	_leader_set(i)
	_show_points(i, s.seats[i].points)


## FINAL ROUND's bar: the round's place, as tall as the Menu beside it (#116; 6 in from its top and foot until then); with the table in the middle as wide as the table
## (#108, Ben's card "As wide as table (Recommended)").
func _final_rect() -> Rect2:
	var bar: Rect2 = lay.round
	var across: Rect2 = lay.table if lay.around else bar   # its card again on 2026-12-29: "As wide as table (Recommended)"
	return Rect2(across.position.x, bar.position.y, across.size.x, bar.size.y)


## The top bar: ROUND 4 · GOAL 1000 (Ben's card, 2026-12-29; the first there need not win), or from 700 the red bar in its place (_final_banner); Menu on the right (on the folded Duo on the left, the
## round centered; with the table in the middle, #106, the round centered too: _frames).
func _top_bar(ui: Control) -> void:
	var bar: Rect2 = lay.round
	header = _cinzel_label("ROUND %d · GOAL %d" % [s.round_number, int(s.cfg.win)], TOP_PT, Kit.ink("label"), true)
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Stage 12g (Ben's card after the board mockup, "Adopt, all four": "the round on a plaque"): the round line on the
	# kit's wood in a thin rim, PLAQUE_PAD past its words each side, PLAQUE_H tall, centered in the bar's height
	var pw: float = minf(_cinzel_w(header.text, TOP_PT) / pt_k + 2.0 * PLAQUE_PAD + SIGN_LINES, bar.size.x)
	round_plaque = Panel.new()
	round_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(round_plaque, "inset_wood", Vector2.ZERO, Kit.BONE, pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	round_plaque.set_meta("plaque", true)
	var plr := Rect2(bar.position + Vector2((bar.size.x - pw) / 2.0 if lay.round_mid else 0.0, (bar.size.y - PLAQUE_H) / 2.0), Vector2(pw, PLAQUE_H))
	_put(ui, round_plaque, plr)
	_put(ui, header, Rect2(plr.position, plr.size - Vector2(SIGN_LINES, 0)))
	var fl := Rules.final_leader(s)
	final_box = PanelContainer.new()
	# the kit: red wood in the round plaque's metal rim (#116, Ben's cards "Red (Recommended)": "with a metal rim to match
	# the other signs"; bone-rimmed brown wood until then)
	Kit.panel(final_box, "inset_danger", Vector2(px(8), 0), Kit.BONE, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	final_row = HBoxContainer.new()
	final_row.mouse_filter = Control.MOUSE_FILTER_IGNORE   # the button over the sign takes the taps (_sign_button)
	final_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	final_row.alignment = BoxContainer.ALIGNMENT_CENTER
	final_row.add_theme_constant_override("separation", px(FINAL_GAP))
	final_label = _cinzel_label("", FINAL_PT, Kit.ink("title"), true)
	Kit.gilt(final_label)   # FINAL ROUND: gold leaf
	final_beat = _cinzel_label("", FINAL_BEAT_PT, Kit.ink("score"), true)
	for l in [final_label, final_beat]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		final_row.add_child(l)
	final_pad = Control.new()
	final_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	final_row.add_child(final_pad)
	final_box.add_child(final_row)
	_final_banner()
	_put(ui, final_box, _final_rect())   # always in the tree (hidden when not the final round): nothing built is left over
	_sign_button(ui)


## The sign is the match's Menu (Ben's card "C. Tap the round sign", 2027-01-01): a clear button over the sign as it stands,
## the round's or the red bar, at least 44 tall, with three lines at its right end.
func _sign_button(ui: Control) -> void:
	help_btn = Button.new()
	help_btn.focus_mode = Control.FOCUS_NONE
	_flat(help_btn)
	help_btn.pressed.connect(_on_menu)
	help_btn.set_meta("key", "menu")
	help_btn.set_meta("words", "Menu")
	help_btn.set_meta("sign", true)
	btn["menu"] = help_btn
	var lines := _MenuLines.new()
	lines.k = pt_k
	help_btn.add_child(lines)
	_put(ui, help_btn, _sign_rect())
	_place_sign()
	for ev in [["button_down", Kit.PRESSED], ["button_up", 1.0]]:
		help_btn.connect(ev[0], _sign_shade.bind(ev[1]))


## The button over the sign as it is shown now, and the lines at its right end, or at its left (_lines_left).
func _place_sign() -> void:
	var at := _sign_rect()
	help_btn.custom_minimum_size = at.size * pt_k
	help_btn.position = at.position * pt_k
	help_btn.size = at.size * pt_k
	var lines: _MenuLines = help_btn.get_child(0)
	lines.left = _lines_left()
	lines.size = Vector2(SIGN_LINES, at.size.y) * pt_k
	lines.position = Vector2(0.0 if lines.left else at.size.x - SIGN_LINES, 0.0) * pt_k
	lines.queue_redraw()


## The folded Duo held upright has its camera in the top right corner, and the red bar runs on under it (Ben's card, 2026-12-29):
## the bar's lines are at its left end there, where they can be seen.
func _lines_left() -> bool:
	return final_box.visible and corner_r > 0.0


## Where a tap opens the menu, points: the red bar while it shows, else the round's plaque, 44 tall at least.
func _sign_rect() -> Rect2:
	var r: Rect2 = _final_rect() if final_box.visible else Rect2(round_plaque.position / pt_k, round_plaque.size / pt_k)
	var more: float = maxf(0.0, 44.0 * lay.get("bar_shrink", 1.0) - r.size.y) / 2.0
	return r.grow_individual(0.0, more, 0.0, more)


func _seat_v2(i: int, focus: int) -> Control:
	active_seat = focus if s.winner < 0 else -1
	var p = s.seats[i]
	var c: Dictionary = lay.cols[i]
	var o: Vector2 = c.column.position
	var col := Control.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_meta("seat", i)
	var info := _arm_info(i)
	var state := "normal"
	if i == focus:
		state = "active"
	if p.purgatory:
		state = "purgatory" if i != focus else "active_purgatory"
	if info.has("why"):
		state = "dimmed"
	elif info.get("target", false) and not (cpu_turn() and not person_acting()):
		state = "target"
	elif info.get("choose", false):
		state = "choose"
	elif cpu_aim == i:
		state = "target"   # #117: the one a CPU is about to act on
	elif flash.has(i) and is_loss(str(flash[i])) and i != focus:
		state = "hit"
	var win := _arch_window(i, c.window.size, state)
	win.set_meta("state", state)
	_put(col, win, Rect2(c.window.position - o, c.window.size))
	if spark_named(i) >= 0:
		# Stage 10d: Wrath's window glows while its Spark is named in its strip
		var sg := _SparkGlow.new()
		sg.col = SPARK_EMBER
		sg.k = pt_k
		sg.moving = not motion_held()
		sg.set_anchors_preset(Control.PRESET_FULL_RECT)
		sg.set_meta("spark_glow", true)
		win.add_child(sg)
	if info.get("target", false):
		btn["target%d" % i] = win
		var bw := str(info.get("badge", ""))
		win.set_meta("words", bw.left(1).to_upper() + bw.substr(1))
	# Stage 12g: the seat's framed panel: a rival's holds its plate over its dice tray (rim muted); the active seat's is the
	# plate alone, its rim in the seat's color, lit, with a glow round it, and nothing under it
	var active: bool = i == focus and s.winner < 0
	var pr: Rect2 = c.panel_active if active else c.panel
	if active:
		var g := _SeatGlow.new()
		g.col = SEAT_COLORS[i]
		g.k = pt_k
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.set_meta("seat_glow", true)
		_put(col, g, Rect2(pr.position - o, pr.size))
	var sp := Panel.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(sp, "inset_wood", Vector2.ZERO, SEAT_COLORS[i] if active else Color(Kit.MUTED, 0.75), pt_k,
		Color(Kit.LIT, Kit.LIT, Kit.LIT) if active else Color.WHITE, Kit.SLIM_STRIP * pt_k)
	sp.set_meta("seat_panel", i)
	_put(col, sp, Rect2(pr.position - o, pr.size))
	if not active:
		var rule := _SeatRule.new()
		rule.col = Color(Kit.MUTED, 0.75 * 0.35)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(col, rule, Rect2(Vector2(pr.position.x + 8.0, (c.plate.end.y + c.dice.position.y) / 2.0 - 0.25) - o, Vector2(pr.size.x - 16.0, 0.5)))
	var plate := _plate_v2(i)
	_put(col, plate, Rect2(c.plate.position - o, c.plate.size))
	# the rival dice, in one row (Stage 11g). The active seat's are on the table.
	var hold := Control.new()
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(col, hold, Rect2(c.dice.position - o, c.dice.size))
	# Stage 13c: one row by construction (an HBox, not a flow that wraps), its dice and gaps floored to pixels (rival_px):
	# rival_shown counts the places in points, and dice rounded up one by one made the row wider than its tray on the
	# Max (3.36 px a point: 3 x 81 + 2 x 10 = 263 px in 262.8), so the flow put the third die under the tray
	var roll := HBoxContainer.new()
	roll.alignment = BoxContainer.ALIGNMENT_CENTER
	roll.add_theme_constant_override("separation", rival_px(RIVAL_GAP))
	roll.set_anchors_preset(Control.PRESET_FULL_RECT)
	roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(roll)
	var faces: Array = [] if i == focus else p.last_roll
	# a borrowed die is ringed only on a roll made with it; until then it waits in a dashed slot after the roll (Ben,
	# Stage 7e B2: audit 2.3, Wrath's old roll showed its own last die ringed as borrowed)
	var rolled_in := 0
	var waiting := 0
	if i != focus:
		for l in s.loans:
			if l.taker == i:
				if l.get("rolled", false):
					rolled_in += 1
				else:
					waiting += 1
	# 0.38.0e item 9 (Ben's cards "Last roll + dashed slot (Recommended)" and, at 4 players, "Whole last roll, no slot
	# (Recommended)"): until a lent die is rolled with, the taker's row shows its last roll. At 4 players the row is that
	# roll alone, by the usual rule (no slot; the loan shows on the lender's "Lent to P3"); at 2 and 3 players the dashed
	# slot follows the roll only where the roll and the slot all fit the tray in pixels, else the 4-player form.
	if waiting > 0 and (s.seats.size() >= 4 or not _row_fits_px(faces.size() + waiting, c.dice.size.x)):
		waiting = 0
	# Stage 11g (Ben's cards after 11f, "A (Rec.)" and "2 dice + '+N' (Rec.)"): one row at RIVAL_D; a seat with more dice
	# than fit shows the ones that fit less one, then "+N" for the rest (_more_tag); the seat's card shows them all
	# Stage 11h (Ben's card after 11g, "Show them first (Rec.)"): in a crowded row a borrowed die (ringed, the roll's last
	# rolled_in) and a lent die waiting in its slot always take visible places; the places left go to the plain dice, in
	# the roll's order, and "+N" counts the plain dice not shown. A borrowed or waiting die past every place (more of
	# them than the row's places, which no legal match reaches) is counted in "+N" too, and logged.
	var n_all: int = faces.size() + waiting
	var shown: int = rival_places(n_all, c.dice.size.x)
	var plain: int = faces.size() - rolled_in
	var special: int = rolled_in + waiting
	var special_shown: int = mini(special, shown)
	if special_shown < special:
		push_error("seat %d: %d borrowed or waiting dice and only %d places in its row" % [i, special, shown])
	var plain_shown: int = shown - special_shown
	var borrowed_shown: int = mini(rolled_in, special_shown)
	for j in plain_shown:
		var pd := _rival_die(i, faces, j, rolled_in, RIVAL_D, rival_px(RIVAL_D))
		pd.set_meta("fi", j)
		roll.add_child(pd)
	for b in borrowed_shown:
		var j: int = plain + b
		var bd := _rival_die(i, faces, j, rolled_in, RIVAL_D, rival_px(RIVAL_D))
		bd.set_meta("fi", j)
		roll.add_child(bd)
	for k in special_shown - borrowed_shown:
		var wd := _die(-1, rival_px(RIVAL_D), "")
		wd.set_meta("waiting", true)
		roll.add_child(wd)
	if shown < n_all:
		roll.add_child(_more_tag(n_all))
	var row_px: float = roll.get_combined_minimum_size().x
	if row_px > c.dice.size.x * pt_k + 0.01:
		push_error("seat %d: its row of dice is %.1f px in a %.1f px tray" % [i, row_px, c.dice.size.x * pt_k])
	# the strip: Spark, a preview, a reason, a result or the seat's status; never on the art
	var strip := _strip(i, info, focus)
	_stand(col, "row%d" % i, strip, func(): return _strip_rect(i, strip))
	var pts: Label = plate.get_meta("points")
	var dict := {"tile": col, "node": col, "sin": win, "points": pts, "roll": roll, "tag": strip.get_meta("label") if strip.has_meta("label") else null,
		"spark": btn.get("spark_out") if btn.has("spark_out") and strip.is_ancestor_of(btn.spark_out) else null, "window": win, "plate": plate, "strip": strip,
		"seat_panel": sp}   # 0.38.0d part 7: the plate's drawn pewter rim (the hit's pop stays above it)
	panels[i] = dict
	_leader_set(i)
	if i == focus:
		own_win = win
	# counted and popped once the page is in the tree (a node not yet on screen does not animate)
	later.append(_show_points.bind(i, _shown_pts(i)))
	if i != focus:
		later.append(_pop_dice.bind(i, faces, roll))
	return col


## The leader's silver frame (_LeaderArch) and the soft silver light behind it, children of their window, so they move and
## dim with it. Put there or taken away for seat i as the match stands: with the page, with a plate drawn again, and with a
## change of the look. From that change on, the roses say who leads (dying_room.gd; Ben's card "Roses only (Recommended)").
func _leader_set(i: int) -> void:
	var win: Control = panels[i].window
	for n in win.get_children():
		if n.has_meta("leader_mark"):
			win.remove_child(n)
			n.queue_free()
	if _leader(true) != i or look_on:
		return
	var g := _LeaderLight.new()
	g.material.set_shader_parameter("light", Vector3(LEADER_LIGHT.r, LEADER_LIGHT.g, LEADER_LIGHT.b))
	g.show_behind_parent = true
	var o := _LeaderArch.new()
	o.edge_of = win.get_meta("edge")
	var w: Vector2 = lay.cols[i].window.size
	g.set_meta("leader_mark", "light")
	o.set_meta("leader_mark", "outline")
	_put(win, g, Rect2(-w * _LeaderLight.SPREAD, w * (1.0 + 2.0 * _LeaderLight.SPREAD)))
	_put(win, o, Rect2(Vector2.ZERO, w))


func _chosen_glow(b: Button) -> void:
	var g := _SeatGlow.new()
	g.col = BONE
	g.k = pt_k
	g.alpha = CHOSEN_GLOW_ALPHA
	g.reach = CHOSEN_GLOW_REACH
	g.radius = b.custom_minimum_size.y / pt_k / 2.0
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.show_behind_parent = true
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.set_meta("chosen_glow", true)
	b.add_child(g)


## Die j of seat i's last roll (faces) at dpt points, as its row shows it: the last rolled_in dice ringed as borrowed, a
## held player's low dice carved with the Purgatory edge (Stage 8b). The seat row and the seat's card both use it.
func _rival_die(i: int, faces: Array, j: int, rolled_in: int, dpt: float, dpx := -1) -> Control:
	var dd := _die(_die_look(i, int(faces[j])), dpx if dpx > 0 else px(dpt))
	if j >= faces.size() - rolled_in:
		_ring(dd, BORROWED, maxi(1, px(1.5)))
	elif _shown_purg(i) and int(faces[j]) <= int(s.cfg.low_max) and int(faces[j]) > 0:
		_carve(dd, 1.0)   # Stage 8b: a held player's low dice are his carved dice in their row too
		_ring(dd, PURG_EDGE, maxi(1, px(1.5)))
	return dd


## A length in the seat row's dice (Stage 13c), floored to pixels, so a row rival_shown fits in points fits in pixels.
func rival_px(n: float) -> int:
	return int(floor(n * pt_k + 0.001))


## Do n rival dice fit a seat row of w points as the row lays them out (rival_px dice and gaps, in pixels)? 0.38.0e item 9.
func _row_fits_px(n: int, w: float) -> bool:
	return n * rival_px(RIVAL_D) + maxi(0, n - 1) * rival_px(RIVAL_GAP) <= w * pt_k + 0.01


func _more_words(n: int) -> String:
	return "%d dice" % n


## The more tag's width, points (its words at Garamond 16 and MORE_PAD each side).
func _more_w(n: int) -> float:
	return ceilf(garamond.get_string_size(_more_words(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x) / pt_k + 2.0 * MORE_PAD


## How many of a seat's n dice its row of w points shows: all where they fit at RIVAL_D, else as many as fit beside the
## "N dice" tag (_more_tag), in pixels as the row lays them out.
func rival_places(n: int, w: float) -> int:
	if n <= int(floor((w + RIVAL_GAP) / (RIVAL_D + RIVAL_GAP))):
		return n
	var left: float = w - _more_w(n)
	return maxi(0, int(floor((left) / (RIVAL_D + RIVAL_GAP))))


func _more_tag(n: int) -> Control:
	var place := Control.new()
	place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.custom_minimum_size = Vector2(_more_w(n) * pt_k, rival_px(RIVAL_D))
	place.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(box, "inset_wood", Vector2.ZERO, BONE, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	box.set_meta("tag", true)
	box.set_meta("more", n)
	var l := _garamond_label(_more_words(n), 16, BONE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(l)
	box.set_meta("label", l)
	place.add_child(box)
	var hpx: float = round(MORE_H * pt_k)
	box.position = Vector2(0, (rival_px(RIVAL_D) - hpx) / 2.0)
	box.size = Vector2(_more_w(n) * pt_k, hpx)
	place.set_meta("more", n)   # the row's child the tests and the flights find (its box keeps meta "more" for rule 165)
	place.set_meta("label", l)
	return place


## The Sin window (v2): the art masked to its arch, no square frame; the state is drawn as an arch outline.
## States: normal, active, active_purgatory, purgatory, target, choose, dimmed, hit. The outline is the seat's own color
## (#116, Ben: "Sin portraits should never share outline colors"; until then a target's was TARGETABLE and a Purgatory
## window's DANGER, the same on every seat), except a hit's, which is DANGER.
func _arch_window(i: int, sz: Vector2, state: String) -> Button:
	var sn: String = s.seats[i].sin
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not Sins.INFO.has(sn)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	var held_a := _held_alpha(i)
	if real_art and sn != "":
		art.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sn)
	else:
		art.fill = Color("2b2230")
		var nl := _cinzel_label(sin_name(i).to_upper() if sn != "" else "", 13, MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(nl)
	b.add_child(art)
	var edge := _Arch.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge.outline_only = true
	b.set_meta("edge", edge)   # the "tap this next" cue pulses it (_cue_update)
	match state:
		"active":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
			edge.glow = true
		"active_purgatory":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
			edge.glow = true
		"purgatory":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(1.5)
		"target":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
		"choose":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
		"hit":
			edge.edge = DANGER
			edge.width = px(2)
	var held: _Held = null
	if held_a >= 0.0:
		held = _Held.new()
		if real_art and sn != "":
			held.tex = PerfReadout.load_timed(purgatory_path(sn))
			if held.tex == null:
				push_error("the Purgatory window %s did not load: the seat shows a dark arch" % purgatory_path(sn))
		held.set_anchors_preset(Control.PRESET_FULL_RECT)
		held.mouse_filter = Control.MOUSE_FILTER_IGNORE
		held.modulate.a = held_a
		b.add_child(held)
		b.set_meta("held", held)
	b.add_child(edge)
	if state == "dimmed":
		art.modulate = Color(1, 1, 1, 0.4)
	# 0.38.0c fix round: no 0.55 darkening in Purgatory; the Purgatory window (held) is the look
	# not a target while one is armed (Stage 10b4); since Stage 10c (Ben's card "Dim targets only (Rec.)") the window of the
	# player using the ability stays lit (act.by: the player whose turn it is, or Wrath for a Spark on another's turn)
	if dim_untargeted and pt_on and i != int(act.get("by", s.turn)) and ["normal", "active", "purgatory", "active_purgatory", "hit"].has(state):
		art.modulate *= Color(ARMED_DIM, ARMED_DIM, ARMED_DIM)
		b.set_meta("armed_dim", true)
	if held != null:
		# the Purgatory window takes the window's dims (dimmed, not a target while one is armed); its own opacity is the
		# fade's. Fully up, it is the one picture drawn in the window (the plain one under it is hidden), except on the
		# escape roll, where it fades off the plain window.
		held.self_modulate = art.modulate
		var releasing: bool = i == s.turn and animate and view == "turn" and _master_kind(i) == "free"
		b.set_meta("art_under", not (held_a < 1.0 or releasing))
	b.set_meta("art", art)
	b.set_meta("state", state)
	_window_look(i, b)
	b.pressed.connect(_on_window.bind(i))
	b.set_meta("key", "sin%d" % i)
	b.set_meta("button", b)
	b.set_meta("sin", sn)
	b.set_meta("arch", true)
	btn["sin%d" % i] = b
	return b


func _read_reduce_motion() -> void:
	if fake_reduce:
		reduce_motion = true
		return
	reduce_motion = reduce_setting or reduce_from(DisplayServer.accessibility_should_reduce_animation())


## What to tap next, as [moment, controls]; ["", []] for nothing; ["hold", []] while a card is up or a roll is landing.
func _cue_targets() -> Array:
	if s == null or view != "turn" or not v2_on or s.phase == Rules.OVER:
		return ["", []]
	if holding or sin_card.visible or seat_card.visible or ledger_card.visible or game_menu.visible or log_card.visible or rules_page.visible or confirm_card.visible or notes_card.visible or settings_card.visible or main_menu.visible:
		return ["hold", []]
	if not act.is_empty():
		if act.by != s.turn:
			return ["", []]
		var wins := []
		for i in s.seats.size():
			# Stage 12f: with a card up its PICKs are what to tap (the windows are under the card's blocker)
			var key := ("pick%d" if card_up else "target%d") % i
			if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled and btn[key].is_inside_tree():
				wins.append(btn[key])
		if not wins.is_empty():
			return ["c:%s:%d" % [act.key, s.turn_count], wins]
		for key in ["confirm", "roll"]:
			if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
				return ["b:%s:%s:%d" % [key, act.key, s.turn_count], [btn[key]]]
		return ["", []]
	var tokens := []
	for key in btn:
		var b = btn[key]
		if is_instance_valid(b) and str(b.get_meta("token", "")) == "on" and not b.disabled:
			tokens.append(b)
	if not tokens.is_empty():
		return ["a:%d:%s" % [s.turn_count, s.phase], tokens]
	for key in ["roll", "settle", "pass"]:
		if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
			return ["b:%s:%d" % [key, s.turn_count], [btn[key]]]
	return ["", []]


## The thing that pulses on a control: a target window's arched edge, else a ring around the box (made once).
func _cue_pulser(c: Control) -> Control:
	if c.has_meta("edge"):
		return c.get_meta("edge")
	if c.has_meta("cue_ring") and is_instance_valid(c.get_meta("cue_ring")):
		return c.get_meta("cue_ring")
	var r := _Ring.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.col = GOLD if c.get_meta("key", "") != "" and ["roll", "settle", "pass", "confirm"].has(str(c.get_meta("key", ""))) else BONE
	r.radius = 100000 if c.has_meta("piece") else px(10)   # around a kit piece: its round ends
	r.k = pt_k if pt_on or v2_on else 1.0
	r.set_meta("cue", true)
	c.add_child(r)
	c.set_meta("cue_ring", r)
	return r


func _cue_update() -> void:
	var t: Array = _cue_targets()
	var key: String = t[0]
	if key == "hold":
		_cue_stop()
		return
	cue_nodes = []
	for c in t[1]:
		cue_nodes.append(_cue_pulser(c))
	if key == "":
		cue_key = ""
		return
	if reduce_motion:
		for n in cue_nodes:
			n.rest = 1.0   # the still form, while the moment lasts
	if key != cue_key:
		cue_key = key
		cue_left = CUE_IDLE_MAX
		cue_runs = 0
		_cue_pulse()
	_cue_wait()


func _cue_pulse() -> void:
	if not animate or reduce_motion:
		return
	cue_runs += 1
	for n in cue_nodes:
		if not is_instance_valid(n):
			continue
		var tw: Tween = n.create_tween()
		for i in cue_cycles:
			tw.tween_property(n, "pulse", 1.0, cue_cycle / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "pulse", 0.0, cue_cycle / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		cue_tweens.append(tw)


func _cue_stop() -> void:
	for tw in cue_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	cue_tweens = []
	for n in cue_nodes:
		if is_instance_valid(n):
			n.pulse = 0.0
	cue_wait_gen += 1


## Nothing tapped for cue_idle seconds after the pulse: it pulses again (at most CUE_IDLE_MAX times a moment).
func _cue_wait() -> void:
	cue_wait_gen += 1
	if not animate or reduce_motion or cue_left <= 0:
		return
	var g := cue_wait_gen
	var key := cue_key
	_after(cue_cycle * cue_cycles + cue_idle, func():
		if g != cue_wait_gen or key != cue_key or cue_left <= 0 or cue_nodes.is_empty():
			return
		cue_left -= 1
		_cue_pulse()
		_cue_wait())


## Any touch stops the pulse at once (a tap that rebuilds the page stops it too, and restarts the idle wait). On the main
## menu any touch also ends the room's entrance at once (Room.touched).
## The skip (Ben, 2026-12-01): a touch while the entrance is shown only skips it. It and the rest of that touch, to its
## release, are marked handled here, before the menu's buttons see them (the engine sends a touch to every _input before
## the GUI, and a handled one goes no further), so the skip never also presses PLAY or a link. On a phone one touch comes
## as a screen touch then an emulated mouse press, and its two releases: the presses are counted and the skip holds until
## each is released. Buttons answer from the next touch on. Losing the app's focus ends it (a release may never come).
func _input(ev: InputEvent) -> void:
	var pointer: bool = ev is InputEventMouseButton or ev is InputEventScreenTouch
	if skip_tap and (pointer or ev is InputEventMouseMotion or ev is InputEventScreenDrag):
		get_viewport().set_input_as_handled()
		if pointer:
			skip_downs += 1 if ev.pressed else -1
			if skip_downs <= 0:
				skip_tap = false   # that touch is over
				skip_downs = 0
		return
	if not (pointer and ev.pressed):
		return
	if tip_strip != null:
		_tip_close()   # Stage 10e: the next tap anywhere closes a tip; the tap itself goes on to what it was on
	if not cue_tweens.is_empty():
		_cue_stop()
	var early: bool = _big_early(ev)   # before the tap changes anything
	var landed: bool = pops_land()   # 0.38.0d: a tap lands every pop playing, and still goes on to what it touched
	if master_skip():   # Stage 10b4: after his first fall in a match, a tap sends the Master back early
		if early:
			_take_touch()
		return          # ... and the touch still does what it touched (his own skip, as before Stage 12c)
	# Stage 12c: a tap skips every moment playing on the turn page; that tap does nothing else (as the reveal's skip)
	if view == "turn" and not cards_up() and (main_menu == null or not main_menu.visible) and skip_moments():
		if landed:
			if early:
				_take_touch()
			return   # the pops' own moments (a seat's matching pop) land with them; nothing waits on a pop, so the tap goes on
		skips += 1
		_take_touch()
		return
	if early:
		_take_touch()
		return
	if room != null and main_menu != null and main_menu.visible:
		var skipping: bool = room.entering()
		room.touched()
		if skipping:
			_take_touch()


## This touch goes no further, to its release (skip_tap, above).
func _take_touch() -> void:
	skip_tap = true
	skip_downs = 1
	get_viewport().set_input_as_handled()


## #101: the button live in the bottom button's place (null: none, a computer player's turn, or the dice still landing,
## when a tap skips the landing and does not reach the button).
func _big_live() -> Button:
	if view != "turn" or holding or not rev.is_empty() or awaken_state == "play" or awaken_state == "card":
		return null
	for k in BIG_KEYS:
		var b = btn.get(k)
		if b != null and is_instance_valid(b) and b.is_visible_in_tree() and not b.disabled:
			return b
	return null


## #101: once another button is live in the bottom button's place, it takes no tap for BIG_HOLD_S, so tapping fast at one
## place does not press one button after the other. The same button drawn again (a redraw, a moment over) starts nothing.
func _big_watch() -> void:
	var b := _big_live()
	if b == null:
		return
	var key := "%s:%d" % [str(b.get_meta("key")), s.turn_count]
	if key == big_key:
		return
	big_key = key
	big_held = animate   # still and headless: nothing moves, nobody mashes
	big_id += 1
	if big_held:
		var id := big_id
		_after(BIG_HOLD_S, func():
			if big_id == id:
				big_held = false)


## #101: is this touch on the bottom button too soon after it came?
func _big_early(ev: InputEvent) -> bool:
	_big_watch()   # a button that came since the last frame
	var b := _big_live()
	if cards_up() or (main_menu != null and main_menu.visible):
		return false   # the tap is on what lies over the table
	return big_held and b != null and Rect2(Vector2.ZERO, b.size).has_point(b.make_input_local(ev).position)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		skip_tap = false   # a skip's release may never come: the next touch is a touch
		skip_downs = 0
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()   # the app goes to the background, or is closed (Ben's card, 2026-12-08); iOS may kill it there unasked
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_read_reduce_motion()
		if s != null and is_inside_tree():
			_refresh()

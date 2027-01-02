## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: layout v2 Phase B: the pass page, the win screen, the Sin card, setup and the other pages.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/cards.gd extends this file.
extends "res://ui/table/master.gd"

# ---- layout v2, Phase B: every other page (docs/layout-v2.md): the pass page, the win screen, the Sin card, setup,
# the Sin pick, the log, the confirm, the Menu, Test notes and the title. Each is built again at
# every redraw, in layout points, in one column at most 430 wide; buttons 52 tall (44 for small ones).

const MENU_W := 64.0   # the Menu button in the top row, 44 tall (the turn page and the pass page)


## Stage 12f (Ben's decision for 12f: every card holds its own buttons; while a card is up everything under it dims and
## takes no tap, the Menu stays live, and a tap outside the card does nothing): the blocker, under the card on its layer.
func _card_block() -> void:
	var bl := _CardBlock.new()
	bl.name = "card_block"
	bl.set_meta("card_block", true)
	# Stage 13b: under a CPU's own card the seat windows stay live for the seat card; ui/cpu_play.gd takes every other
	# tap there (and the card's own buttons are off, _cpu_dim)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE if cpu_turn() and not person_acting() else Control.MOUSE_FILTER_STOP
	bl.set_anchors_preset(Control.PRESET_FULL_RECT)
	if help_btn != null and is_instance_valid(help_btn):
		bl.hole = Rect2(help_btn.position, help_btn.size)   # the Menu: on the controls layer, which has the same origin
	card_layer.add_child(bl)
	card_layer.move_child(bl, 0)


## A line for this seat's pass page and seat card: {by (the seat it came from, -1 for none), you (the pass page's words,
## second person), they (the seat card's, third person: Ben's card "Third person on the seat card (Rec.)"), change (the
## points or what it did: "-50", "Slowed"; "" for none)}. A plain String is the same words for both (older callers).
func _news(i: int, entry) -> void:
	if i < 0 or i >= news.size():
		return
	var e: Dictionary = entry if entry is Dictionary else {"by": -1, "you": str(entry), "they": str(entry), "change": ""}
	news[i].append(e)
	if news[i].size() > 6:
		news[i].pop_front()


## What an ability did to seat i, as a news entry: who did it and the verb, in both voices, and the change (the flash's
## words). The verb is the ability's; an ability with no verb here says its name ("Player 3's Feast").
func news_hit(by: int, k: String, r: Dictionary, i: int, change: String) -> Dictionary:
	var e := _news_hit(seat_name(by), k, r, i, change)
	e["by"] = by
	e["tag_you"] = _news_hit(seat_tag(by), k, r, i, change).you   # the pass page's rows: "P1 struck you"
	return e


func _news_hit(b: String, k: String, r: Dictionary, i: int, change: String) -> Dictionary:
	var verbs := {"strike": ["%s struck you", "%s struck them"], "deal": ["%s cut a deal with you", "%s cut a deal with them"],
		"bite": ["%s bit you", "%s bit them"], "aura": ["%s slowed you", "%s slowed them"],
		"whisper": ["%s swapped a die with you", "%s swapped a die with them"]}
	var you := "%s’s %s" % [b, SHORT.get(k, Sins.ability_name(k))]
	var they := you
	if k == "spark" and r.get("target", -1) == i:
		you = "%s sparked your %d" % [b, int(r.get("was", 0))]
		they = "%s sparked their %d" % [b, int(r.get("was", 0))]
	elif verbs.has(k) and r.get("target", -1) == i:
		you = verbs[k][0] % b
		they = verbs[k][1] % b
	# the change, without what the verb already says
	var bits: Array = []
	for part in change.split(" · ", false):
		if (k == "aura" and part == "slowed") or (k == "whisper" and part == "swapped"):
			continue
		if k == "spark" and part.contains("→"):
			bits.append("rerolled a %s" % part.get_slice("→", 1).strip_edges())
			continue
		bits.append(part)
	if k == "aura" and bits.is_empty():
		bits.append("Slowed")
	return {"you": you, "they": they, "change": " · ".join(bits)}


## Frees a card's content (its background and the title's moving parts stay).
func _pb_clear(card: Control) -> void:
	for c in card.get_children():
		if c.has_meta("bleed") or c.has_meta("keep"):
			continue
		card.remove_child(c)
		c.queue_free()


## The page's column: at most 430 wide, centred, from y (points) to 8 above the safe area's bottom.
func _pb_col(parent: Control, y := 6.0, gap := 12.0, most := CONTROLS_MAX) -> VBoxContainer:
	var cw: float = minf(lay.w - 32.0, most)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	_put(parent, v, Rect2((lay.w - cw) / 2.0, y, cw, lay.h - y - 8.0))
	return v


func _pb_width() -> float:
	return minf(lay.w - 32.0, CONTROLS_MAX)


func _pb_spacer(v: Control) -> void:
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)


## On a page set in CENTERED: a second spacer at this place in the column shares the free height with the one above
## the buttons, so what is between them sits centered; the candlelight follows the subject when the column lays it out
## (its rect-changed signal; no timing). A page name missing from CENTERED is an error, not a silent top-align.
func _even_gaps(root: Control, v: VBoxContainer, at: int, subject: Control, page: String) -> void:
	if not CENTERED.has(page):
		push_error("_even_gaps: page %s is not in CENTERED" % page)
		return
	if not CENTERED[page]:
		return
	v.set_meta("centered", true)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	v.move_child(sp, at)
	# only the page's own light moves: it is not rebuilt, so a card already over the page (setup, Test notes) keeps its
	# light as the one in front (page_glow; Stage 7f: a rebuild here took it over)
	var k := pt_k   # this page's size: another page may be the one laid out when this runs (cards.gd, _cards)
	subject.item_rect_changed.connect(func():
		if is_instance_valid(root) and is_instance_valid(subject) and subject.is_inside_tree():
			_move_light(root, Rect2((subject.global_position - root.global_position) / k, subject.size / k), k))


## Moves the pool of the candlelight already behind this page onto spot (layout points), as _candlelight places it.
func _move_light(root: Control, spot: Rect2, k := pt_k) -> void:
	if not spot.has_area():
		return
	for c in root.get_children():
		if c is _BoardLight and c.material is ShaderMaterial:
			c.set_meta("spot", spot)
			c.material.set_shader_parameter("center_px", spot.get_center() * k + Vector2(safe_l, safe_t))
			return
	push_error("_move_light: no candlelight behind the page to move")


## A title (Cinzel Bold) or a sentence (Garamond 16, wrapped).
## At 20 points or more it is a heading (Stage 7c): a page's or a card's title in gold leaf, or, given a color (a
## player's name), engraved in that color. Under 20 it is a label or a name in the color given, flat.
func _pb_title(words: String, col := BONE, pt := 20.0) -> Label:
	var l := _cinzel_label(words, pt, col, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if pt >= 20.0:
		Kit.gilt(l, not col.is_equal_approx(BONE))
	return l


## Stage 12b (Ben after 0.36.0: "Mostly text on cards. Some were left oriented"): a card's title, heading, sentence or
## single line is centered inside the card's inner edge (the label spans the column, so its ink is centered with it).
func _centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _pb_text(words: String, col := BONE) -> Label:
	var l := _garamond_label(words, 16, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return _wrap_even(l)
## joins_only (the hint line, whose words the game and its tests read back): no newlines; its last two words are joined
## with U+00A0, so the phone fills its lines and never leaves the last word alone. (Until 0.38.0e the whole last line
## was joined: a near-full joined line pushed the CPU Grasp hint to three lines when the phone broke its first line one
## word earlier than the reference.)
func _wrap_even(l: Label, joins_only := false) -> Label:
	l.set_meta("wrap_joins", joins_only)
	l.set_meta("wrap_unit", pt_k if pt_on else size.x / float(LEVELS[level].u))   # pixels a point where it is made (as px)
	l.set_meta("wrap_words", l.text)
	l.set_meta("wrap_out", l.text)
	l.resized.connect(_rebreak.bind(l))
	l.minimum_size_changed.connect(_rebreak.bind(l))   # its text set again (the hint line is set after it is placed)
	return l


func _rebreak(l: Label) -> void:
	if not is_instance_valid(l) or l.size.x < 2.0:
		return
	if l.text != str(l.get_meta("wrap_out")):
		l.set_meta("wrap_words", l.text)   # set again by its maker
	var unit: float = l.get_meta("wrap_unit")
	var sb: StyleBox = l.get_theme_stylebox("normal")
	var inner: float = l.size.x - (sb.get_minimum_size().x if sb != null else 0.0)   # inside its own frame (the hint's strip)
	# the width in whole points: a label's pixels round its width by up to half a pixel, a few tenths of a point
	var fs: int = l.get_theme_font_size("font_size")
	var out: String = wrap_lines(str(l.get_meta("wrap_words")), l.get_theme_font("font"), fs / unit, roundf(inner / unit), bool(l.get_meta("wrap_joins", false)), fs, inner)
	l.set_meta("wrap_out", out)
	if out != l.text:
		l.text = out


## A wrapped label given its width (layout points) where it is made (Stage 10d). A card placed on its own (not in a page's
## column) is never fitted again by a parent: a wrapped label with no width first reports one word a line, the panel grows
## to that height and never shrinks back. With its width set, its first height is its real one.
func _wpt(l: Label, wpt: float) -> Label:
	l.custom_minimum_size.x = px(wpt)
	return l


## A button, on a kit piece (ui/kit.gd): main (the gold frame with the shine: the one thing to press), outline (the
## pewter pill), chosen (a picked option: the pewter pill, lit), danger (the red pill). Off: the piece at 45%. Cinzel Bold 16.
func _pb_button(key: String, label: String, then: Callable, kind := "outline", h := 52.0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.custom_minimum_size = Vector2(0, h * pt_k)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(16))
	match kind:
		"main":
			_kit_primary(b, h * pt_k)
		"chosen":
			# lit, and a bone rim over the pewter: chosen by shape and light, not a shade lighter alone (Stage 7e, Ben's
			# card C3: the chosen player count was only a little lighter than the other two)
			Kit.button(b, "pill_pewter", h * pt_k, BONE, true)
			_kit_ink(b, BONE)
			_chosen_glow(b)   # Stage 13e session 2: every chosen control glows as the active seat's plate does
		"danger":
			Kit.button(b, "pill_danger", h * pt_k)
			_kit_ink(b, BONE)
		_:
			Kit.button(b, "pill_pewter", h * pt_k)
			_kit_ink(b, BONE)
	b.set_meta("kind", kind)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


func _pb_row(items: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", px(8))
	for c in items:
		r.add_child(c)
	return r


## A card in the middle of a dimmed screen (the Menu, the confirm, Test notes): returns its column.
func _pb_compact(parent: Control) -> VBoxContainer:
	var holder: Container = CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 0.38.0c (audit row 14: the Menu and the restart card left the tray's dice and NEW cut in half under their foot): on
	# the turn page a compact card stands over the felt's height and is at least as tall as it, so nothing on the felt
	# shows half under it; elsewhere it is centered on the screen. Across, it is always centered on the screen's width
	# (fix round R1: centered on the felt, which is narrower than the card, the CenterContainer grew to the right and the
	# card sat about 17 px right of center on every phone).
	# 0.38.0d part 4 (D28): the win and Draw page has no felt (its lay keeps the turn page's table rect, which put the
	# card across the win title)
	var won: bool = s != null and (s.winner >= 0 or not s.draw.is_empty())
	var on_felt: bool = view == "turn" and s != null and not won and page != null and is_instance_valid(page) and not main_menu.visible and lay.has("table") and not lay.side_col   # #80: beside a controls' column the table is off center, so the card is centered on the page
	var tbl: Rect2 = lay.table if on_felt else Rect2()
	var over_win: bool = not on_felt and s != null and (s.winner >= 0 or not s.draw.is_empty()) and title != null and is_instance_valid(title) \
			and title.is_visible_in_tree() and page != null and is_instance_valid(page) and page.is_ancestor_of(title) and not main_menu.visible
	if over_win:
		# 0.38.0d (D28, e42b): on the win page the card hangs 12 under the win title, never across its letters
		holder.queue_free()   # a column instead: the card at its top, centered across (a CenterContainer centers it down too)
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder = col
		# the title sits in the page's column, which its container lays out later in the frame (on a redraw the title
		# is new and not yet placed): the card's column follows the title's rect whenever it is set, before it is drawn
		var hang := func() -> void:
			if not is_instance_valid(col) or not is_instance_valid(title) or not is_instance_valid(parent):
				return
			# 0.38.0d part 8 (D28, chat: "12 pt from the foot of the title's drawn letters to the card's drawn rim"): from
			# the title's glyph ink (_ink_rect; its line box held the font's descent) to the panel's metal (Kit.panel_metal:
			# the picture's clear rows and dark outline sit above it), not box to box
			if title.get_line_count() != 1:
				push_error("D28: the win title is on %d lines; the card hangs from its box" % title.get_line_count())
			var foot: float = (title.get_global_transform() * _ink_rect(title)).end.y if title.get_line_count() == 1 else title.get_global_rect().end.y
			var below: float = (foot - parent.get_global_rect().position.y) / pt_k + 12.0 - Kit.panel_metal(Vector2(INF, INF), pt_k) / pt_k
			_put(parent, col, Rect2(0, below, lay.w, maxf(0.0, lay.h - below)))
		hang.call()
		title.item_rect_changed.connect(hang)
	else:
		_put(parent, holder, Rect2(0, tbl.position.y, lay.w, tbl.size.y) if on_felt else Rect2(0, 0, lay.w, lay.h))
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	if on_felt:
		pc.custom_minimum_size = Vector2(0, (lay.table as Rect2).size.y * pt_k)
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # in the win page's column (D28): centered across
	holder.add_child(pc)
	var v := VBoxContainer.new()
	var words_w: float = minf(lay.w - 72.0, 360.0)
	if lay.get("short_wide", false):
		words_w = (lay.table as Rect2).size.x - 2.0 * Kit.PANEL_PAD.x   # the folded Duo: the card's frame meets the table's edges, as its other cards' do
	v.custom_minimum_size = Vector2(words_w * pt_k, 0)
	v.add_theme_constant_override("separation", px(10))
	if on_felt:
		v.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(v)
	return v


## The window art of a seat or a Sin, in its arch, not a button.
func _pb_art(sin: String, w: float) -> Control:
	var a := _Arch.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		a.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		a.fill = Color("2b2230")
	a.custom_minimum_size = Vector2(w, w / WINDOW_RATIO) * pt_k
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(a)
	return c


## The pass-the-phone page (Phase B): Menu; "Pass the phone to", the player's window, name and a line about them; what
## happened to them since their last turn (up to 3 lines); the one button, whole at every size.
func _page_pass(seat: int, sub: String, key: String, label: String, then: Callable, lines: Array = []) -> void:
	pt_on = true
	lay = _frames()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	help_btn = _pb_button("menu", "Menu", _on_menu, "outline", 44)
	help_btn.add_theme_font_size_override("font_size", fpx(13))
	_put_menu(root, Rect2(lay.menu.position, lay.menu.size) if lay.menu_left else Rect2(lay.w - 16.0 - MENU_W, 6, MENU_W, 44))   # 0.38.0d (D26): the table's Menu size (it was 72 wide)
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_pass): PASS THE PHONE TO in
	# gold leaf over a short gold rule, the big arched portrait in a gold edge with its glow, PLAYER n engraved in the
	# seat's color, "Sin · n points", then up to three since-your-last-turn lines in a framed panel; centered in the
	# free height (even_gaps), I'm Player n at the foot.
	# #80: on a short sideways screen in two halves: the portrait left, the words, the news and the button right
	var ss: bool = lay.side_short
	var v := _pb_col(root, 58.0) if not ss else _side_col(root, true)
	var pw: float = _pb_width() if not ss else _side_w(true)
	if ss:
		v.alignment = BoxContainer.ALIGNMENT_CENTER
	title = _pb_title("Pass the %s to" % device_word())
	title.uppercase = true
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", px(10))
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(title)
	var rule_c := CenterContainer.new()
	rule_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rule := _ledger_rule(Color(GOLD, 0.6), 1.0)
	rule.custom_minimum_size.x = px(PASS_RULE_W)
	rule_c.add_child(rule)
	head.add_child(rule_c)
	v.add_child(head)
	var news_h: float = _pass_news_h(lines)
	var fixed: float = 28.0 + 10.0 + 1.0 + 48.0 + 26.0 + (news_h + 12.0 if not lines.is_empty() else 0.0) + 52.0 + 12.0 * 5 + 2.0 * PASS_EDGE
	if not ss:
		fixed /= minf(1.0, lay.zoom)   # #80: in a small iPad window, drawn under 1:1, the words take more of the page: the portrait gives it
	var art_h: float = clampf(lay.h - 66.0 - fixed - 20.0, 80.0, PASS_ART_MAX_H) if not ss else lay.h - 14.0 - 2.0 * PASS_EDGE
	var art_w: float = minf(art_h * WINDOW_RATIO, (pw if not ss else _side_w(false)) - 2.0 * PASS_EDGE)
	var art := _pass_portrait(s.seats[seat].sin, art_w, look_gray(seat))
	art.set_meta("subject", true)
	var bg := Rect2((lay.w - art_w) / 2.0, 58.0 + 40.0 + 12.0, art_w, art_w / WINDOW_RATIO)
	if ss:
		_put(root, art, Rect2(_side_x(false), 6.0, _side_w(false), lay.h - 14.0))
		bg.position = Vector2(_side_x(false) + (_side_w(false) - art_w) / 2.0, (lay.h - bg.size.y) / 2.0)
	else:
		v.add_child(art)
	_page_bg(root, bg)   # the candlelight, on the window
	var nm := _cinzel_label(seat_name(seat), 40, SEAT_COLORS[seat], true)
	nm.uppercase = true
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.gilt(nm, true)   # the player's name, engraved in their seat color
	_fit_name(nm, 40, pw * pt_k)
	v.add_child(nm)
	pass_name = nm
	text = _garamond_label(sub, 20, MUTED)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)
	if not lines.is_empty():
		v.add_child(_pass_news(lines))
	if not ss:
		_pb_spacer(v)
		_even_gaps(root, v, 0, art, "pass")
	buttons = _pb_button(key, label, then, "main")
	_fit_name(buttons, 16, frame_words_px(pw * pt_k, 52.0 * pt_k), true)   # "I'm <name>" on the wood, between the fleur ends
	v.add_child(buttons)
	pt_on = false


## The pass page's portrait: the Sin's window in its arch with a gold edge and its glow PASS_EDGE outside it. gray: the
## final round, and this player does not lead.
func _pass_portrait(sin: String, w: float, gray := false) -> Control:
	var h: float = w / WINDOW_RATIO
	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(w + 2.0 * PASS_EDGE, h + 2.0 * PASS_EDGE) * pt_k
	var a := _Arch.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		a.tex = PerfReadout.load_timed(purgatory_path(sin) if gray else "res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		a.fill = Color("2b2230")
	a.position = Vector2(PASS_EDGE, PASS_EDGE) * pt_k
	a.size = Vector2(w, h) * pt_k
	box.add_child(a)
	var edge := _Arch.new()
	edge.outline_only = true
	edge.edge = GOLD.darkened(0.15)
	edge.width = px(3)
	edge.glow = true
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.size = box.custom_minimum_size
	box.add_child(edge)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(box)
	return c


## The pass page's "since your last turn" (Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c; the mockup
## build/main_screen/stage10c/mockups/iphone/pass.png): SINCE YOUR LAST TURN (a 13 label in gold ink), then a row a line,
## up to three: a dot in the color of the seat it came from, what happened in Garamond 20 ("P1 struck you"), and the
## change at the right (danger red for a loss, else bone). The column is as wide as the page's at most 300.
func _pass_news(lines: Array) -> Control:
	# Stage 12j: in a framed panel (the seat card's), each line in Garamond 16 ("you")
	var cw: float = minf(_pb_width() if not lay.side_short else _side_w(true), PASS_NEWS_W)
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "inset_wood", Vector2(12.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	pc.set_meta("pass_news", true)
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = px(cw - 24.0)
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(v)
	var head := _cinzel_label("SINCE YOUR LAST TURN", 13, Kit.ink("label"), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	v.add_child(_pb_gap(PASS_HEAD))
	for e in lines:
		var d: Dictionary = e if e is Dictionary else {"by": -1, "you": str(e), "they": str(e), "change": ""}
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = px(PASS_ROW)
		row.add_theme_constant_override("separation", px(8))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var by: int = int(d.get("by", -1))
		var dot := _garamond_label("\u25CF", 16, SEAT_COLORS[by] if by >= 0 and by < SEAT_COLORS.size() else MUTED)
		dot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dot.modulate.a = 1.0 if by >= 0 else 0.0
		row.add_child(dot)
		var words: String = str(d.get("tag_you", d.get("you", "")))
		var wl := _garamond_label(words, 16, BONE)
		wl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long line (an older entry's full sentence) takes a second line, never cut
		wl.custom_minimum_size.x = 1
		wl.set_meta("news", true)
		wl.set_meta("news_words", news_line(d, "you"))
		row.add_child(wl)
		var ch: String = str(d.get("change", ""))
		if ch != "":
			var cl := _garamond_label(ch.replace("-", "\u2212"), 16, DANGER if is_loss(ch) else BONE)
			cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(cl)
		elif lay.side_short:
			# #84 (Ben's card "Even it out (Recommended)", the folded Duo sideways): the words keep the dot's room on the
			# right too, so a long line ends as far from the box's side as it starts. Upright is as he approved it.
			var even := Control.new()
			even.mouse_filter = Control.MOUSE_FILTER_IGNORE
			even.custom_minimum_size.x = garamond.get_string_size(dot.text, HORIZONTAL_ALIGNMENT_LEFT, -1, dot.get_theme_font_size("font_size")).x   # not its minimum: that is not known before it is on the page
			row.add_child(even)
			_wrap_even(wl, true)   # no lone last word ("+10.")
		v.add_child(row)
	return holder


## The since-your-last-turn panel's height in points (lines short enough for one line each, as PASS_ROW holds them).
func _pass_news_h(lines: Array) -> float:
	if lines.is_empty():
		return 0.0
	return 16.0 + 16.0 + 2.0 + PASS_HEAD + 2.0 + (PASS_ROW + 2.0) * lines.size()


## Puts the Menu in its slot; where its words need more (#80: a small iPad window, drawn under 1:1) it is wider to the
## left, so it still ends at the right margin. On the folded Duo it is at the left margin and grows to the right.
## Measured once it is on the page: before that its minimum is not the drawn one.
func _put_menu(parent: Control, r: Rect2) -> void:
	_put(parent, help_btn, r)
	var more: float = help_btn.get_combined_minimum_size().x - r.size.x * pt_k
	if more > 0.5 and not lay.menu_left:
		help_btn.position.x -= more
		help_btn.size.x = r.size.x * pt_k + more


## The win screen (Phase B, on the pass page's layout; Stage 10d2, Ben's card "Both as mocked (Rec.)", after 10c, the
## designs build/main_screen/stage10c/mockups/<device>/win.png and draw.png): the winner's window large and lit (an edge
## in their seat color with its glow; it lights up from dim as the page comes in), "PLAYER n WINS", their points and the
## rule in one line, then THE MATCH: a row a player, highest first (Pn · SIN and points, then BEST, TOOK and PURGATORY,
## read from the match log: MatchLog.stats), the most taken and the most falls in one line, then the three ways out and
## Rematch. A draw (Stage 10b: shared, no winner) has the Master in place of the window, laughing between the tied
## players' windows (he rises, laughs once and stays, his eyes lit), DRAW, the tied players and the rule, then the same
## summary.
func _page_win() -> void:
	pt_on = true
	lay = _frames()
	var w: int = s.winner
	var drawn: bool = not s.draw.is_empty()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	var v := _pb_col(root, 6.0) if not lay.side_short else _side_col(root, true)
	var vl := v if not lay.side_short else _side_col(root, false)
	var n: int = s.seats.size()
	var pw: float = _pb_width() if not lay.side_short else _side_w(true)
	var lw: float = _pb_width() if not lay.side_short else _side_w(false)
	# the sums of the page's fixed parts, points: title 46, one line of words (two on a draw), THE MATCH's label and a row
	# a player, the line under them (room for two lines), the two rows of buttons, the column's gaps
	var fixed: float = 46.0 + PB_LINE * (2.0 if drawn else 1.0) + WIN_HEAD_PT + WIN_ROW_PT * n + PB_LINE * 2.0 + 52.0 * 2.0 + 12.0 * (8.0 if drawn else 7.0)
	var art_h: float = clampf(lay.h - 14.0 - fixed - 20.0, 80.0, WIN_ART_MOST) if not lay.side_short else lay.h - 14.0 - 46.0 - PB_LINE * 3.0 - 36.0
	var art_w: float = minf(art_h * WINDOW_RATIO, lw)
	var grows: bool = not drawn and not lay.side_short and art_h < WIN_ART_SMALL
	if drawn:
		var top := _draw_master_row(lw, art_h)
		vl.add_child(top)
		_page_bg(root, Rect2((lay.w - pw) / 2.0, 6.0, pw, art_h))   # the candlelight, on the Master
	else:
		var art := _pb_art(s.seats[w].sin, art_w)
		art.set_meta("subject", true)
		var arch: _Arch = art.get_child(0)
		arch.edge = SEAT_COLORS[w]
		arch.width = WIN_EDGE_PT * pt_k
		arch.glow = true   # lit: a thin edge in the seat's color with its glow, not pulsing
		arch.set_meta("win_lit", true)
		win_window = arch
		vl.add_child(art)
		if grows:
			_win_grow(root, art, arch, lw)
		_page_bg(root, Rect2((lay.w - art_w) / 2.0 if not lay.side_short else 16.0 + (lw - art_w) / 2.0, 6.0, art_w, art_w / WINDOW_RATIO))   # the candlelight, on the winner's window
		var wkey := "%d:%d" % [w, s.turn_count]
		if animate and win_seen != wkey:
			# once a match's end: a redraw of the page (the Menu opened and closed) does not light it again
			arch.modulate = Color(0.45, 0.45, 0.45)
			arch.create_tween().tween_property(arch, "modulate", Color.WHITE, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			if not reduce_motion:
				_win_burst(arch, root)
		win_seen = wkey
	# "You win" for the one person at a CPU table (Stage 13b, fourth session); a CPU's win keeps its seat name
	title = _cinzel_label("Draw" if drawn else ("You win" if w == lone_human() else "%s wins" % seat_name(w)), 40, Kit.ink("title"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.gilt(title)   # the win title: gold leaf (Ben, 2026-12-06); the winner's window and the standings carry the seat color
	_fit_name(title, 40, lw * pt_k)
	vl.add_child(title)
	if drawn:
		var tied := _pb_text("%s share %d points." % [_and_list(s.draw.map(func(i): return seat_name(i))), s.seats[s.draw[0]].points])
		tied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vl.add_child(tied)
	var said: String = ("A tie for the highest score is a draw.") if drawn else ("%d points, the highest score." % s.seats[w].points)
	var rule := _pb_text(said, MUTED)
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.set_meta("win_rule", true)
	vl.add_child(rule)
	if lay.side_short:
		vl.alignment = BoxContainer.ALIGNMENT_CENTER
	var order: Array = range(n)
	order.sort_custom(func(a, b): return s.seats[a].points > s.seats[b].points or (s.seats[a].points == s.seats[b].points and a < b))
	var st: Array = win_stats()
	var table := _win_table(order, st, pw)
	v.add_child(table)
	var foot := _pb_text(win_foot(st), MUTED)
	var foot_w := func(words: String) -> float: return foot.get_theme_font("font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, foot.get_theme_font_size("font_size")).x
	var halves := foot.text.split(". ")
	if halves.size() == 2 and foot_w.call(foot.text) > pw * pt_k and Array(halves).all(func(x): return foot_w.call(x + ".") <= pw * pt_k):
		foot.text = ".\n".join(halves)   # two lines either way: a sentence each, not a lone "Player 3." (a page's text keeps a newline: wrap_lines)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.set_meta("win_foot", true)
	if practice != null:
		foot.text = "You’ve finished the practice."   # Stage 10e (s34)
	foot.visible = foot.text != ""
	v.add_child(foot)
	if not grows:
		_pb_spacer(v)
	if practice != null:
		# Stage 10e (s34): Play a real match (the one gold control), Practice again and Main menu
		buttons = _pb_button("practice_real", "Play a real match", end_practice.bind("setup"), "main")
		v.add_child(buttons)
		v.add_child(_pb_row([_pb_button("practice_again", "Practice again", _on_practice_again), _pb_button("practice_main", "Main menu", end_practice)]))
		pt_on = false
		return
	# Stage 10b4, quick win 8 (Ben's card "Rematch gold (Rec.)"): Menu opens the game's Menu, where Restart match now is
	var trio := [_pb_button("log_win", "Match log", _on_log), _pb_button("end_sins", "Change Sins", to_sin_selection), _pb_button("end_menu", "Menu", _on_menu)]
	# the three share the width; where a word is not 6 points clear of the pill's rim at 16, all three go to 13, a size
	# the page already has, so the page keeps its sizes (Stage 7e, audit 3.4: "Match log" ran to its rim)
	var each_px: float = (pw * pt_k - 2.0 * px(8)) / 3.0
	var room: float = each_px - 2.0 * Kit.wood("pill_pewter", 52.0 * pt_k) - 2.0 * px(6)
	var trio_pt := 13.0 if trio.any(func(b): return _cinzel_w(b.text, 16.0) > room) else 16.0
	for b in trio:
		b.add_theme_font_size_override("font_size", fpx(trio_pt))
	v.add_child(_pb_row(trio))
	# Rematch (Stage 10b4, quick win 8): the same players and Sins again, the one gold control on the page (it was the red
	# Restart match, Stage 7e A4; Restart match is in the Menu)
	buttons = _pb_button("end_rematch", "Rematch", restart_match, "main")
	v.add_child(buttons)
	pt_on = false


## #116: the winner's window takes the column's free height in place of the spacer over the buttons (the caller leaves it
## out): its box expands and the window fills it, in its own shape, at most WIN_ART_MOST tall and most_w wide (points).
## The column lays it out, so it follows the lines and names that are there. The candlelight goes with it.
func _win_grow(root: Control, box: Control, arch: Control, most_w: float) -> void:
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.custom_minimum_size = arch.custom_minimum_size
	arch.custom_minimum_size = Vector2.ZERO   # the box holds the least size; the window's own would keep it from shrinking
	arch.set_meta("grows", true)
	var k := pt_k
	var fit := func():
		if not is_instance_valid(arch) or not is_instance_valid(root):
			return
		var hh: float = minf(minf(box.size.y, WIN_ART_MOST * k), most_w * k / WINDOW_RATIO)
		arch.size = Vector2(hh * WINDOW_RATIO, hh)
		arch.position = (box.size - arch.size) / 2.0
		_move_light(root, Rect2((arch.global_position - root.global_position) / k, arch.size / k), k)
	box.sort_children.connect(fit)


## Stage 10d2 (Ben's card "Add it (Rec.)", after step 3; the mock build/main_screen/stage10c/mockups/<device>/win_t0300.png):
## a brief ember burst around the winner's window as it lights, once: Stage 8f's flare with its embers bursting out and no
## die (_Ember "form", face 0), WIN_BURST_N of them around the arch's edge, each WIN_BURST_K of the window's width across,
## on the page over the window. Not under Reduce Motion (the caller skips it), still or headless.
func _win_burst(arch: Control, host: Control) -> void:
	win_burst = []
	var gen := page_gen
	var aw: WeakRef = weakref(arch)
	var hw: WeakRef = weakref(host)
	get_tree().process_frame.connect(func():
		var a = aw.get_ref()
		var h = hw.get_ref()
		if gen != page_gen or a == null or h == null or not a.is_inside_tree():
			return
		var g: Rect2 = a.get_global_rect()
		var side: float = g.size.x * WIN_BURST_K
		var c: Vector2 = g.get_center()
		var rx: float = g.size.x / 2.0
		var ry: float = g.size.y / 2.0
		for k in WIN_BURST_N:
			# round the arch from its left foot over the top to its right foot
			var ang: float = PI + PI * float(k) / float(WIN_BURST_N - 1)
			var at := Vector2(c.x + cos(ang) * rx, c.y + sin(ang) * ry * 0.9 + ry * 0.25)
			var e := _ember(Rect2(at - Vector2(side, side) / 2.0, Vector2(side, side)), "form", 0, false, h)
			e.set_meta("win_burst", true)
			win_burst.append(e), CONNECT_ONE_SHOT)


## Each seat's summary for the win screen, from this match's log (MatchLog.stats): no state of its own, so a saved match
## brings it back with its log and the save file keeps its shape.
func win_stats() -> Array:
	var whos := []
	var plain := []
	for i in s.seats.size():
		whos.append(who(i))
		plain.append(seat_name(i))
	return log.stats(whos, plain)


## The line under the summary: "Most taken from others: Player 2. Sent to Purgatory most: Player 3." Each part only when someone has
## more than 0; a tie names them all.
func win_foot(st: Array) -> String:
	var parts := []
	for pair in [["took", "Most taken from others"], ["falls", "Sent to Purgatory most"]]:
		var most := 0
		for e in st:
			most = maxi(most, int(e[pair[0]]))
		if most <= 0:
			continue
		var who_n := []
		for i in st.size():
			if int(st[i][pair[0]]) == most:
				who_n.append("you" if i == lone_human() else seat_name(i))   # Stage 13c: "you" only for the one person at a CPU table (never the turn player: the summary is the whole match's)
		parts.append("%s: %s." % [pair[1], _and_list(who_n)])
	return " ".join(parts)


## THE MATCH: a label row (THE MATCH and WIN_COLS) and a row a player in order: "Pn · SIN" in the
## seat's color, their points (Cinzel Bold 16, right-aligned in SCORE since 0.38.0c), then the three numbers (Garamond 18;
## a loss in danger red). Each number column is as wide as its widest word, and the name gets what is left, its words
## fitted down (never under 13) to it.
func _win_table(order: Array, st: Array, pw: float) -> VBoxContainer:
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", 0)
	t.set_meta("win_table", true)
	var cells := []   # for each row: [score, best, took, trips to Purgatory] words
	for i in order:
		var e: Dictionary = st[i]
		# nothing taken reads 0, (Stage 10d3: it read +0; the screen never writes +0, _sgn)
		cells.append([str(s.seats[i].points), str(e.best), ("+%d" % int(e.took)) if int(e.took) > 0 else "0", str(e.falls)])
	var col_w := []
	for c in WIN_COLS.size():
		var most := 0.0
		for line in str(WIN_COLS[c]).split("\n"):
			most = maxf(most, cinzel_bold.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x)
		for r in cells:
			most = maxf(most, (cinzel_bold.get_string_size(r[c], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)) if c == 0 else garamond.get_string_size(r[c], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(18))).x)
		# each column is its widest words plus the row's own 6 pt gap (0.38.0c: 10 left the widest name, a three-letter
		# tag with GLUTTONY, 9 pt too wide at the 13 pt floor once SCORE got its column; table_review_test's name fit)
		col_w.append(most + px(6))
	var cols_px: float = 0.0
	for x in col_w:
		cols_px += x
	var name_px: float = pw * pt_k - cols_px
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 0)
	head.custom_minimum_size.y = px(WIN_HEAD_PT)
	var hl := _cinzel_label("THE MATCH", 13, Kit.ink("label"), true)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM   # all of them stand on one line, over the rows ...
	hl.size_flags_vertical = Control.SIZE_FILL   # ... so each is as tall as the row (a label is only as tall as its words, and centered)
	head.add_child(hl)
	for c in WIN_COLS.size():
		var l := _cinzel_label(WIN_COLS[c], 13, Kit.ink("label"), true)
		l.custom_minimum_size.x = col_w[c]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.add_theme_constant_override("line_spacing", 0)
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		l.size_flags_vertical = Control.SIZE_FILL
		head.add_child(l)
	t.add_child(head)
	var most_pt := 16.0
	for i in order:   # every name at the size the longest needs (Ben's card "All the same size (Recommended)", 2027-01-02)
		var nm: String = "%s · %s" % ["YOU" if i == lone_human() else seat_tag(i), sin_name(i).to_upper()]
		while most_pt > 13.0 and _cinzel_w(nm, most_pt) > name_px - px(WIN_NAME_GAP) + 0.5:
			most_pt -= 1.0
	for r in order.size():
		var i: int = order[r]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(WIN_NAME_GAP))
		row.custom_minimum_size.y = px(WIN_ROW_PT)
		row.set_meta("win_row", i)
		var nl := _cinzel_label("%s · %s" % ["YOU" if i == lone_human() else seat_tag(i), sin_name(i).to_upper()], 16, SEAT_COLORS[i], true)   # Stage 13c
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.clip_text = true
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_fit_name(nl, most_pt, name_px - px(WIN_NAME_GAP) + 0.5)   # half a pixel is the columns' rounding, not a name too wide
		# clipped text asks for no width of its own: it is given the width its fitted words take (no more than allowed)
		nl.custom_minimum_size.x = minf(nl.get_meta("name_max_px"), nl.get_theme_font("font").get_string_size(nl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nl.get_theme_font_size("font_size")).x + px(2))
		row.add_child(nl)
		var nums := HBoxContainer.new()
		nums.add_theme_constant_override("separation", 0)
		var pl: Label = null
		for c in WIN_COLS.size():
			var words: String = cells[r][c]
			var l: Label
			if c == 0:
				l = _cinzel_label(words, 16, Kit.ink("plate"), true)
				pl = l
			else:
				l = _garamond_label(words, 18, BONE)
			l.custom_minimum_size.x = col_w[c]
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			if c == WIN_COLS.size() - 1:
				# trips to Purgatory: under the middle of their long heading, whose column has 6 pt of gap on its left (Ben's card
				# "A: only Purgatory centered (Recommended)", 2026-12-29)
				var pad := StyleBoxEmpty.new()
				pad.content_margin_left = px(6)
				l.add_theme_stylebox_override("normal", pad)
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.set_meta("win_cell", WIN_COLS[c])
			nums.add_child(l)
		row.add_child(nums)
		t.add_child(row)
		panels[i] = {"node": row, "points": pl}
		# Notice for list rows (10c's motion language): each row fades and rises in, 0.04 s after the one above
		if animate:
			row.modulate.a = 0.0
			var tw := row.create_tween()
			tw.tween_interval(0.25 + 0.04 * r)
			tw.tween_property(row, "modulate:a", 1.0, NOTICE_IN)
	return t


func _draw_master_row(pw: float, art_h: float) -> Control:
	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(pw, art_h) * pt_k
	box.set_meta("draw_top", true)
	var tied: Array = s.draw
	# Stage 10d2 3b (Ben's card "Balance them (Rec.)", after step 3): the tied windows are placed evenly, never stacked on
	# one side: two tied, one each side of him; three, a row under him; four, two on each side
	var row: bool = tied.size() == 3
	var left_n: int = int(ceil(tied.size() / 2.0))
	var per_side: int = maxi(left_n, tied.size() - left_n)
	var ww: float = minf(62.0, (art_h - 6.0 * (per_side - 1)) / per_side * WINDOW_RATIO)
	if row:
		ww = minf(62.0, art_h * 0.3 * WINDOW_RATIO)
	var wh: float = ww / WINDOW_RATIO
	# both sides' windows in by the same, so the right one (its glow too) is clear of a camera in the corner
	var side: float = (lay.w - pw) / 2.0
	var inward: float = _top_right_in(side) - side
	if inward > 0.0:
		inward += DRAW_GLOW_PT
	var bw: float = _MasterRise.BUST.get_width()
	var bh: float = _MasterRise.BUST.get_height()
	var m_h: float = art_h - (wh + DRAW_ROW_GAP_PT if row else 0.0)   # his height: over the row, or the band's
	var mw: float = minf(pw - (0.0 if row else 2.0 * ww * 0.6), m_h * bw / bh)
	if not row:
		# 0.38.0e item 15 (Ben's card "Keep windows clear of it (Recommended)"): his violin's scroll and pegs show whole.
		# He stays centered (the page's balance) and is only as wide as keeps the scroll's right end DRAW_SCROLL_GAP_PT
		# left of the right-hand windows; with two or four tied it had run under the right window
		var reach: float = _MasterRise.SCROLL.end.x / bw - 0.5   # the scroll's end from his middle, in his widths
		mw = minf(mw, (pw / 2.0 - inward - ww - DRAW_SCROLL_GAP_PT) / reach)
	var mh: float = mw * bh / bw
	var m: Control = _master_node("draw")
	m.position = Vector2((pw - mw) / 2.0, m_h - mh) * pt_k
	m.size = Vector2(mw, mh) * pt_k
	box.add_child(m)
	win_master = m
	for k in tied.size():
		var i: int = tied[k]
		var a := _Arch.new()
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if real_art and s.seats[i].sin != "":
			a.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % s.seats[i].sin)
		else:
			a.fill = Color("2b2230")
		a.edge = SEAT_COLORS[i]
		a.width = 2.0 * pt_k
		a.glow = true
		a.set_meta("draw_window", i)
		var left: bool = k < left_n
		var slot: int = k if left else k - left_n
		var x: float = inward if left else pw - ww - inward
		var y: float = art_h - wh - slot * (wh + 6.0)
		if row:
			x = pw / 2.0 + (k - 1) * (ww + DRAW_ROW_GAP_PT * 2.0) - ww / 2.0
			y = art_h - wh
		a.position = Vector2(x, y) * pt_k
		a.size = Vector2(ww, wh) * pt_k
		box.add_child(a)
	_draw_master_laugh(m)
	return box


## The Draw's Master: up out of the dark (_master_rise: Reduce Motion fades him only), then one laugh with
## Purgatory's movement (Reduce Motion: the eyes glow, nothing moves), and he stays, his eyes lit. Not animated: up, eyes
## lit. Its lengths are its own: DRAW_RISE_S, DRAW_LAUGH_S.
func _draw_master_laugh(m: Control) -> void:
	if not animate:
		m.rise = 1.0
		m.glow = 1.0
		return
	m.rise = 0.0
	# as _master_rise, but his breath of smoke and embers is drawn in the page (the table's effects layer is not there),
	# over him at his foot
	m.back = 0.0 if reduce_motion else 1.0 - MASTER_ENTER_SCALE
	var rt := m.create_tween()
	rt.tween_interval(0.1)
	rt.tween_property(m, "rise", 1.0, DRAW_RISE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not reduce_motion:
		var gen0 := page_gen
		var mw: WeakRef = weakref(m)
		_after(0.1, func():
			var n = mw.get_ref()
			if gen0 != page_gen or n == null or not n.is_inside_tree():
				return
			var g: Rect2 = n.get_global_rect()
			var side: float = g.size.x / 3.0
			for k in 3:
				var e := _ember(Rect2(g.position.x + side * k, g.end.y - side * 1.15, side, side), "burn", 0, false, n.get_parent())
				n.get_parent().move_child(e, -1)   # in front of him
				e.set_meta("master_smoke", true))
	var at: float = 0.1 + DRAW_RISE_S
	var gen := page_gen
	_after(at, func(): if gen == page_gen: _dice_fx("bust", 0, 0.05, LAUGH_DB))
	var tw := m.create_tween()
	tw.tween_interval(at)
	var moves: bool = not reduce_motion
	tw.tween_method(func(v: float):
		var c: float = 0.5 - 0.5 * cos(TAU * v)
		m.glow = c if v < 0.5 else 1.0   # the eyes come up with the laugh and stay lit
		if moves:
			m.laugh = c, 0.0, 1.0, DRAW_LAUGH_S)
	tw.tween_callback(func(): m.laugh = 0.0; m.glow = 1.0)


## The main menu, over the room: each piece at its rect of the room's slot table (Room.layout, the ui_* slots: points of
## a 393-wide screen from the screen's top-left). No piece has a box: the room is the picture, and it draws the
## lettering itself (the title, "PLAY", the links' words with their rule and ornament: painted pieces in its slots).
## - Play: a tap area over the word and its gold frame (a Button under the key play that draws nothing; the room draws
##   the frame). Since Stage 11b the dice are not in it (Ben's card "Separate them (Rec.)"): a touch on them does nothing.
## - The links: each a tap area that draws nothing, over its piece in the room. A link that is off (Last match with no
##   last match) is told to the room, which dims its piece and leaves out its rule and ornament.
## - The version beneath, above the home bar: live text; none on a screen with no home bar's strip (Room.layout's version).
## Nothing moves between states: every tap area has the same rect with or without a last match.
## Test notes is a switch of the build, never changed while the app runs: on, three links across the row; off (the
## released game), HOW TO PLAY and LAST MATCH centered as a pair (Room.layout's notes; Ben, 2026-11-30).
func _fill_main() -> void:
	# what was held is gone with the old tap areas: every press is let go
	press_slot = ""
	room.press_clear()
	var was_k := pt_k
	var was_real := real_k
	var full := size + Vector2(safe_l + safe_r, safe_t + safe_b)
	real_k = full.x / screen_points(full).x
	var tbl: Dictionary = Room.layout_for(full, safe_t, safe_b, real_k)   # the room's own (Room.fit): the same rule
	pt_k = tbl.k   # this fill is in the room's points
	var o: Vector2 = Vector2(safe_l, safe_t) / pt_k + Vector2(tbl.left, 0.0)   # this screen sits inside the safe area
	var at := func(name: String) -> Rect2:
		var r: Rect2 = Room.slot_of(tbl, name).rect
		return Rect2(r.position - o, r.size)
	menu_col = Control.new()
	menu_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(main_menu, menu_col, Rect2(0, 0, size.x / pt_k, size.y / pt_k))
	# Play: the tap area over the word and its gold frame (the room draws both); a Button under the key "play", so a tap is a tap
	var play := _pb_button("play", "", _on_play)
	_flat(play)
	play.set_meta("words", "PLAY")
	_put(menu_col, play, at.call("ui_play"))
	_press_wire(play, "ui_play")
	# the links, in the table's order: the same three in every build (Stage 12i; Test notes is a row of the Settings
	# sheet in a test build)
	var links: Array = [["main_rules", "HOW TO PLAY", _on_main_rules, true], ["last_log", "LAST MATCH", _on_last_log, last_log != null],
		["settings", "SETTINGS", _on_settings, true]]
	for i in links.size():
		var it: Array = links[i]
		var b := _pb_button(it[0], "", it[2])
		_flat(b)
		b.disabled = not it[3]
		b.set_meta("words", it[1])
		_put(menu_col, b, at.call(Room.LINKS[i]))
		_press_wire(b, Room.LINKS[i])
		room.set_link(Room.LABELS[i], it[3])
	menu_version = _garamond_label("Version %s%s" % [Version.VERSION, (" (%s)" % Version.BUILD) if Version.BUILD != "" else ""], VERSION_PT, VERSION_INK)
	menu_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_version.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	menu_version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(menu_col, menu_version, at.call("ui_version"))
	pt_k = was_k
	real_k = was_real
	_menu_look()


## A button with no box in any state (the main menu's: its words, or nothing, over the room).
func _flat(b: Button) -> void:
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	if b.has_meta("piece"):
		b.remove_meta("piece")


## Setup (Sin selection): option B (Stage 11d2; Ben's card "Setup screen: B (players, then names, then Deal / Pick Sins
## and How to play / Main menu at the bottom)"; mock build/main_screen/stage11c/mockups/setup_*.png). At the top the
## players (the three counts across the column) and the names (one field a row); at the bottom, in reach of the thumb,
## the sentence on the two ways to start, Deal them out and Pick Sins, then How to play and Main menu side by side. The
## rules are their own page (_fill_rules), so nothing here scrolls.
func _fill_howto() -> void:
	var ss: bool = lay.side_short
	var v := _pb_col(howto) if not ss else _side_col(howto, false)
	var vr := v if not ss else _side_col(howto, true)
	v.add_child(_pb_title("New match"))
	v.add_child(_pb_text(SETUP_LINE, MUTED))
	var how := _pb_text(START_LINE, MUTED)
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	names_cols = 1 if _setup_h(1, v.get_child(0), v.get_child(1), how) <= lay.h - 6.0 - 8.0 else 2
	# the players and the names are one block, the page's subject: the candlelight sits on it
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 0)
	block.set_meta("subject", true)
	var label := func(words: String) -> Label:
		var l := _cinzel_label(words, 13, Kit.ink("label"), true)
		l.custom_minimum_size.y = px(SETUP_LABEL_ROW)
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		return l
	block.add_child(_pb_gap(SETUP_TOP_GAP))
	block.add_child(label.call("PEOPLE"))
	count_row = HBoxContainer.new()
	count_row.add_theme_constant_override("separation", 0)
	for n in PEOPLE_CHOICES:
		# each count SETUP_COUNT_W wide, the free width shared between them: the first starts at PEOPLE's left edge and
		# the last ends at the column's right edge (#83; until then each was centered in its quarter of the column)
		if count_row.get_child_count() > 0:
			var between := Control.new()
			between.custom_minimum_size.x = px(SETUP_COUNT_GAP)
			between.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			between.mouse_filter = Control.MOUSE_FILTER_IGNORE
			count_row.add_child(between)
		var cb := _pb_button("people%d" % n, str(n), _on_people.bind(n), "chosen" if n == setup_people() else "outline")
		cb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cb.custom_minimum_size.x = px(SETUP_COUNT_W if not ss else minf(SETUP_COUNT_W, (_side_w(false) - 3.0 * SETUP_COUNT_GAP) / 4.0))
		count_row.add_child(cb)
	block.add_child(count_row)
	var names_block := block
	if ss:
		names_cols = 1 if NAME_H * seats + NAME_GAP * (seats - 1) + SETUP_LABEL_ROW + 52.0 * 2.0 + 60.0 + 36.0 <= lay.h - 14.0 else 2
		names_block = VBoxContainer.new()
		names_block.add_theme_constant_override("separation", 0)
	else:
		block.add_child(_pb_gap(SETUP_SECTION_GAP))
	names_block.add_child(label.call("NAMES (OPTIONAL)"))
	names_block.add_child(_name_fields())
	v.add_child(block)
	if ss:
		vr.add_child(names_block)
		_pb_spacer(vr)
		v = vr
	else:
		_pb_spacer(v)
		_even_gaps(howto, v, 2, block, "setup")
	if last_log != null:
		# not in the mock (it had no finished match): Last match on a row of its own above the two ways to start (a
		# question for Ben in build/main_screen/handoff_stage_11d2.md)
		sins_log_btn = _pb_button("last_log", "Last match", _on_last_log)
		v.add_child(sins_log_btn)
	v.add_child(how)
	v.add_child(_pb_gap(SETUP_START_GAP - 2.0 * 12.0))   # the column's own two gaps of 12 make up the rest
	deal_btn = _pb_button("deal", "Deal them out", _on_deal)
	pick_btn = _pb_button("pick", "Pick Sins", _on_pick_sins, "main")
	start_row = _pb_row([deal_btn, pick_btn])
	v.add_child(start_row)
	sins_menu_btn = _pb_button("sins_menu", "Main menu", _ask_main_from_sins)
	side_row = _pb_row([_pb_button("setup_rules", "How to play", _on_help.bind("setup")), sins_menu_btn])
	side_row.add_theme_constant_override("separation", px(SETUP_COUNT_GAP))
	v.add_child(side_row)
	# the candlelight (Ben, 2026-12-06: "Yes, both (Rec.)"), on the block: placed now from its rows' own sums, and moved
	# onto the block where the column lays it out (its rect-changed signal; no timing)
	if ss:
		_page_bg(howto, Rect2(16.0, 60.0, _side_w(false), lay.h - 120.0))
		return
	var head: Label = v.get_child(0)
	var line: Label = v.get_child(1)
	var line_h: float = line.get_theme_font("font").get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, _pb_width() * pt_k, line.get_theme_font_size("font_size")).y
	var top: float = 6.0 + (head.get_theme_font("font").get_height(head.get_theme_font_size("font_size")) + line_h) / pt_k + 2.0 * 12.0
	var block_h: float = SETUP_TOP_GAP + 2.0 * SETUP_LABEL_ROW + 52.0 + SETUP_SECTION_GAP + _names_h()
	_page_bg(howto, Rect2((lay.w - _pb_width()) / 2.0, top, _pb_width(), block_h))
	var k := pt_k
	block.item_rect_changed.connect(func():
		if is_instance_valid(howto) and is_instance_valid(block) and block.is_inside_tree():
			_move_light(howto, Rect2((block.global_position - howto.global_position) / k, block.size / k), k))


## An empty row of the given height (points) in a page's column.
func _pb_gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = px(maxf(0.0, h))
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## How to play (Ben, 2026-11-29): one rule a card, the 8 of HOWTO in order, words unchanged; tapped or swiped through,
## Back and Next under it, "3 / 8", and Done. The rules about dice have the dice drawn (in code) above the words.
## On a low, wide screen (a phone or a folded Duo held sideways, a low window) the title, the dice and Practice match stand
## beside the words and the three buttons share a row: in one column the page ran off the foot (tests/ux12_test.gd).
func _fill_rules() -> void:
	var wide: bool = lay.w > lay.h and lay.h < RULES_LOW
	var page_w: float = minf(lay.w - 32.0, RULES_WIDE if wide else CONTROLS_MAX)
	var v := _pb_col(rules_page, 6.0, 12.0, page_w)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", px(8))
	var t := _pb_title("How to play")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var count := _cinzel_label("%d / %d" % [rules_i + 1, HOWTO.size()], 16, MUTED, true)
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rules_count = count
	head.add_child(count)
	var side: float = (lay.w - page_w) / 2.0
	var clear: float = _top_right_in(side) - side   # the column's right end to the camera's area
	if clear > 0.0:
		var gap := Control.new()
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap.custom_minimum_size.x = maxf(0.0, px(clear) - px(8))   # the row's own separation is the rest
		head.add_child(gap)
	v.add_child(head)
	var card := PanelContainer.new()
	Kit.panel(card, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(_on_rules_card_input)
	card.set_meta("rules_card", rules_i)
	rules_card = card
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", px(20))
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var beside: HBoxContainer = null
	if wide:
		beside = HBoxContainer.new()
		beside.add_theme_constant_override("separation", px(24))
		beside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.custom_minimum_size.x = px(RULES_SIDE)
		beside.add_child(col)
		card.add_child(beside)
	else:
		card.add_child(col)
	if RULES_DICE.has(rules_i):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", px(12))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for f in RULES_DICE[rules_i]:
			var cell := VBoxContainer.new()
			cell.add_theme_constant_override("separation", px(6))
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var d := _die(f, px(48))
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if rules_i == 2:
				_carve(d, 1.0)   # Stage 8b: Purgatory's dice are the Master's, here too
				_ring(d, PURG_EDGE, px(2))
			cell.add_child(d)
			if rules_i == 0:
				var sc := _cinzel_label(str(Rules.face_score(s.cfg, f)), 16, BONE, true)
				sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				cell.add_child(sc)
			row.add_child(cell)
		row.set_meta("rules_dice", RULES_DICE[rules_i])
		col.add_child(row)
	var words := _garamond_label(HOWTO[rules_i].replace("pass the phone", "pass the " + device_word()), 20, BONE)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wrap_even(words)   # 0.38.0b: the same lines on every phone, no lone last word ("roll.")
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rules_words = words
	if wide:
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		beside.add_child(words)
	if RULES_HEAD.has(rules_i):
		var over := _cinzel_label(RULES_HEAD[rules_i], 20, Kit.ink("title"), true)
		Kit.gilt(over)
		over.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if wide:
			over.autowrap_mode = TextServer.AUTOWRAP_WORD
		# the heading stays with its lines, closer than the card's separate parts: 20 apart, the page ran 9 past the foot of
		# an iPhone held sideways (tests/fit_phones_side_test.gd)
		var both := VBoxContainer.new()
		both.add_theme_constant_override("separation", px(8))
		both.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(over)
		col.move_child(over, 0)   # the title first, over the dice
		if not wide:
			both.add_child(words)
			col.add_child(both)
		else:
			both.free()
	elif not wide:
		col.add_child(words)
	if rules_i == 0 and practice == null and not match_under_way():
		# Stage 10e (Ben's card "New here? on the first Play, plus a pill on How to play (Rec.)")
		var pp := _pb_button("rules_practice", "Practice match", _on_rules_practice, "outline", 44.0)
		pp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pp.custom_minimum_size.x = px(200)
		col.add_child(pp)
	v.add_child(card)
	var back := _pb_button("rules_back", "Back", _on_rules_step.bind(-1))
	back.disabled = rules_i == 0
	var last: bool = rules_i == HOWTO.size() - 1   # gold is the way on: Next, and Done on the last card (#113)
	var next := _pb_button("rules_next", "Next", _on_rules_step.bind(1), "outline" if last else "main")
	next.disabled = last
	var done := _pb_button("rules_done", "Done", _on_rules_done, "main" if last else "outline")
	v.add_child(_pb_row([back, next, done] if wide else [back, next]))
	if not wide:
		v.add_child(done)
	# the words at 20, or the first smaller size with which the page holds Done (2027-01-01: on an iPhone held sideways the longer
	# Purgatory and Danse Macabre rules pushed it off the foot). Read from the column once it is laid out and again whenever
	# its height changes, as _sin_sheet's refit: before that a wrapped label has no width to tell its height by.
	# Guard: tests/fit_phones_side_test.gd
	var k := pt_k
	var page_h: float = lay.h - 14.0
	var fonts: Array = [20.0, 18.0, 16.0].map(func(p): return fpx(p))
	var fit := func() -> void:
		if not is_instance_valid(v) or not is_instance_valid(words) or v.size.x < 1.0 or words.size.x < 1.0:
			return
		var held: Control = beside if wide else words
		var least: float = col.get_combined_minimum_size().y if wide else 0.0   # what stands beside the words
		var rest: float = v.get_minimum_size().y - held.get_combined_minimum_size().y   # its rows alone: the column itself is never less than the page (_pb_col)
		for fs in fonts:
			var f: Font = _tight(garamond, fs, 0.12, 0.08)   # _garamond_label's
			var tall: float = f.get_multiline_string_size(words.text, HORIZONTAL_ALIGNMENT_LEFT, words.size.x, fs, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
			if rest + maxf(tall, least) <= page_h * k + 1.0 or fs == fonts[-1]:
				if words.get_theme_font_size("font_size") != fs:
					words.add_theme_font_override("font", f)
					words.add_theme_font_size_override("font_size", fs)
				return
	v.minimum_size_changed.connect(fit)
	v.resized.connect(fit)
	card.set_meta("subject", true)
	var top: float = 6.0 + 26.0 + 12.0   # the candlelight, on the rule's card: under the title, over the two rows of buttons
	_page_bg(rules_page, Rect2((lay.w - page_w) / 2.0, top, page_w, lay.h - 8.0 - (1.0 if wide else 2.0) * (52.0 + 12.0) - top))


func _names_h(cols := -1) -> float:
	if cols < 0:
		cols = names_cols
	var rows: int = int(ceil(seats / float(cols)))
	return rows * NAME_H + (rows - 1) * (NAME_GAP if cols == 1 else 8.0)


## Setup's column height (points) with the names cols a row: the rows' own heights and the column's gaps of 12.
func _setup_h(cols: int, head: Label, line: Label, how: Label) -> float:
	var font_h := func(l: Label) -> float:
		return l.get_theme_font("font").get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, _pb_width() * pt_k, l.get_theme_font_size("font_size")).y / pt_k
	var rows: Array = [font_h.call(head), font_h.call(line),
		SETUP_TOP_GAP + 2.0 * SETUP_LABEL_ROW + 52.0 + SETUP_SECTION_GAP + _names_h(cols),
		0.0,   # the free height
		font_h.call(how), SETUP_START_GAP - 2.0 * 12.0, 52.0, 52.0]
	if last_log != null:
		rows.append(52.0)
	var sum := 0.0
	for r in rows:
		sum += r
	return sum + 12.0 * (rows.size() - 1)


func _name_fields() -> GridContainer:
	name_fields = {}
	var g := GridContainer.new()
	g.columns = names_cols
	g.add_theme_constant_override("h_separation", px(8.0))
	g.add_theme_constant_override("v_separation", px(NAME_GAP if names_cols == 1 else 8.0))
	for i in seats:
		if i >= setup_people():
			g.add_child(_cpu_row(i))   # Stage 13d2: a CPU's seat
			continue
		var e := LineEdit.new()
		e.max_length = NAME_MAX
		e.text = str(player_names[i])
		e.placeholder_text = "Player %d" % (i + 1)
		e.custom_minimum_size = Vector2(0, NAME_H * pt_k)
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.add_theme_font_override("font", cinzel_bold)
		e.add_theme_font_size_override("font_size", fpx(16))
		e.add_theme_color_override("font_color", BONE)
		e.add_theme_color_override("font_placeholder_color", MUTED)
		e.add_theme_color_override("caret_color", GOLD)
		var pad := Vector2(Kit.wood("pill_pewter", NAME_H * pt_k) + px(4), 0)
		for st in ["normal", "read_only"]:
			e.add_theme_stylebox_override(st, Kit.style("pill_pewter", Color.WHITE, pad))
		e.add_theme_stylebox_override("focus", Kit.style("rim_tint", BONE, pad))   # drawn over the pill while it is typed in: its rim in bone
		e.set_meta("piece", "pill_pewter")
		e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
		e.select_all_on_focus = true
		e.text_changed.connect(_on_name.bind(i))
		e.text_submitted.connect(func(_t): e.release_focus())
		e.set_meta("key", "name%d" % i)
		name_fields[i] = e   # not in btn: btn holds buttons only
		g.add_child(e)
	return g


## Stage 13d2 (option A; the 13d mock): a CPU's seat in setup's names list, "Player 2 · CPU" in warm muted, Cinzel Bold
## 16 as a name field's words, no pill (a pill read as a field at 1:1 in the mock), not tapped; a field's height, so the
## list does not move when the count changes.
## Drawn as a button with no box (the mock's way): a Label of the same size sat 2 px high in the names grid (11.3 pt
## under a field, not 12: tests/table_stage9_11_test.gd's test_stage11d2_setup); a box-less button lays out as the
## fields do. Not in btn and ignoring the mouse: nothing to tap.
func _cpu_row(i: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = "Player %d · CPU" % (i + 1)
	b.custom_minimum_size = Vector2(0, NAME_H * pt_k)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(16))
	_flat(b)
	for st in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, MUTED)
	b.disabled = true
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_meta("cpu_row", i)
	return b


func _on_name(t: String, i: int) -> void:
	while player_names.size() <= i:
		player_names.append("")
	player_names[i] = t.left(NAME_MAX)
	_log_header(picked)   # the header names the players as they are now


## A fill that reaches the screen's edges on purpose (under the safe zones too), at r (points), redrawn with the
## picker: in a holder of no size, as the card keeps its own children marked bleed from one redraw to the next.
func _pick_bleed(n: Control, r: Rect2) -> void:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, holder, Rect2())
	n.set_meta("bleed", true)
	_put(holder, n, r)


## The Sin in view: the one chosen, else the first free one.
func _pick_i() -> int:
	if pick_sel == "" or not Config.SINS.has(pick_sel):
		for sn in Config.SINS:
			if not picks.has(sn):
				pick_sel = sn
				break
	return maxi(0, Config.SINS.find(pick_sel))


## A label in the Take frame's lettering (Cinzel Bold 18, gold; muted when off), centered in its rect.
func _frame_label(words: String, on := true) -> Label:
	var l := _cinzel_label(words, 18, GOLD if on else MUTED, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A button on a kit piece at r (points): the piece (the gold frame, or the pewter pill for Back and Close: Ben,
## 2026-12-06, "Pewter (Rec.)"; only Take stays gold), its label and a flat button over both. Off: the piece dimmed, the
## label muted.
func _frame_button(parent: Control, key: String, words: String, then: Callable, r: Rect2, on := true, piece := "frame_gold") -> Button:
	var fr := Panel.new()
	Kit.panel(fr, piece)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not on:
		fr.modulate = Color(0.5, 0.5, 0.5)
	_put(parent, fr, r)
	if on and piece == "frame_gold":
		_kit_shine(fr)   # Take: this page's one control to press
	var l := _frame_label(words, on)
	if on and piece != "frame_gold":
		l.add_theme_color_override("font_color", BONE)   # pewter: bone words (gold is Take's alone)
	_put(parent, l, r)
	var b := _pb_button(key, "", then)
	_flat(b)
	b.disabled = not on
	b.set_meta("label", l)
	b.set_meta("frame", fr)
	if on:
		# held: the piece 15% darker, as every kit button
		b.button_down.connect(func(): fr.modulate = Color(Kit.PRESSED, Kit.PRESSED, Kit.PRESSED))
		b.button_up.connect(func(): fr.modulate = Color.WHITE)
	_put(parent, b, r)
	return b


func _fill_pick() -> void:
	pick_texts = {}
	var W: float = lay.w
	var H: float = lay.h
	var i := _pick_i()
	pick_x = float(i)
	var sin: String = Config.SINS[i]
	var by: int = picks.find(sin)
	var top := 6.0
	var ss: bool = lay.side_short
	var tx: float = _side_x(true) if ss else 16.0   # the words' column
	var tw: float = _side_w(true) if ss else W - 32.0
	var take_h := 64.0
	var take_y: float = H - 8.0 - take_h
	var rules_y: float = take_y - 6.0 - 44.0
	# 0.38.0d part 4 (Ben's card "Full agreed wording (Recommended)"): an ability's line wraps where it is longer than
	# the page (Aura's 15 words on every phone); each line's height is measured, and the block is as tall as the
	# tallest Sin's, so every page of the carousel keeps one layout (the name and arrows at one height)
	var line_h := {}
	var text_h := 0.0
	for sn0 in Config.SINS:
		var bh := 44.0 + 8.0
		for t0 in ["t1", "t2"]:
			var key0: String = str(Sins.INFO[sn0][t0].key)
			var lh: float = maxf(22.0, _text_h(_garamond_label(pick_short(key0, s.cfg), 16, BONE), tw))
			line_h["%s_%s" % [sn0, t0]] = lh
			bh += 24.0 + lh
		text_h = maxf(text_h, bh + 12.0)
	var text_y: float = rules_y - 6.0 - text_h
	if ss:
		text_y = top + 44.0 + 8.0 + 18.0 + maxf(0.0, rules_y - 6.0 - text_h - (top + 44.0 + 26.0)) / 2.0
	var pips_y: float = text_y - 8.0 - 10.0
	var strip_top: float = top + 44.0 + 8.0
	var avail: float = pips_y - 8.0 - strip_top if not ss else H - 8.0 - strip_top
	var pw: float = minf(W - 24.0 if not ss else _side_w(false), avail * WINDOW_RATIO)
	var por_x: float = (W - pw) / 2.0 if not ss else _side_x(false) + (_side_w(false) - pw) / 2.0
	var strip_h: float = text_y + text_h - strip_top if not ss else H - strip_top
	var ph: float = pw / WINDOW_RATIO
	var por_y: float = strip_top + (avail - ph) / 2.0
	_page_bg(pick_card, Rect2(por_x, por_y, pw, ph))   # the plum wall and curtains, its light on the window
	# the carousel: seven pages side by side, a screen wide each, slid by pick_x
	var clip := Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_STOP
	_put(pick_card, clip, Rect2(0, strip_top, W, strip_h))
	clip.gui_input.connect(_on_pick_input)
	pick_strip = Control.new()
	pick_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(pick_strip)
	pick_page_w = W * pt_k
	pick_pages = []
	for k in Config.SINS.size():
		var sn: String = Config.SINS[k]
		var page := Control.new()
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(pick_strip, page, Rect2(W * k, 0, W, strip_h))
		pick_pages.append(page)
		var art := _Arch.new()
		art.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sn)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(page, art, Rect2(por_x, por_y - strip_top, pw, ph))
		art.live_sin = sn
		art.live_hold = not animate or reduce_motion
		art.live = true
		var tk: int = picks.find(sn)
		if tk >= 0:
			art.modulate = Color(0.36, 0.34, 0.34)
			var plate := PanelContainer.new()
			plate.add_theme_stylebox_override("panel", Kit.style("pill_pewter", Color.WHITE, Vector2(px(16), px(8)), null, pt_k))   # 0.38.0d (D29): the kit's pewter pill
			plate.set_meta("piece", "pill_pewter")
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tl := _cinzel_label("TAKEN BY %s" % seat_tag(tk), 18, BONE, true)
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			plate.add_child(tl)
			_put(page, plate, Rect2(por_x + (pw - 220.0) / 2.0, por_y - strip_top + ph * 0.62, 220.0, 48.0))
			if k == i:
				pick_texts["taken plate (Cinzel Bold 18)"] = tl
		var y: float = text_y - strip_top
		var nm := _cinzel_label(sn.to_upper(), 30, Kit.ink("title"), true)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Kit.gilt(nm)   # the Sin's name, the page's heading: gold leaf
		_put(page, nm, Rect2(tx + 44.0, y, tw - 88.0, 44))
		if k == i:
			pick_texts["Sin name (Cinzel Bold 30)"] = nm
		y += 44.0 + 8.0
		for t in ["t1", "t2"]:
			var ab: Dictionary = Sins.INFO[sn][t]
			var an := _cinzel_label(str(ab.name).to_upper(), 16, Kit.ink("ability"), true)   # 0.38.0d (D22): all caps, as on the sheets
			an.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_put(page, an, Rect2(tx, y, tw, 20))
			var al := _garamond_label(pick_short(ab.key, s.cfg), 16, BONE)
			al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			al.set_meta("short", ab.key)
			var lh2: float = float(line_h["%s_%s" % [sn, t]])
			if lh2 > 22.0:
				al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # only a line that needs two (0.38.0d part 4), as the awaken card's
			_put(page, al, Rect2(tx, y + 24, tw, lh2))
			if k == i:
				pick_texts["power name %s (Cinzel Bold 16)" % t] = an
				pick_texts["power line %s (Garamond 16)" % t] = al
			y += 24.0 + lh2 + 12.0
	_pick_set_x(pick_x)
	SinLive.focus(sin if animate and not reduce_motion else "")   # only the Sin in view has its frames in memory
	# the arrows, beside the name
	pick_arrows = []
	for d in [-1, 1]:
		var to: int = i + d
		var ab := _pb_button("pick_prev" if d < 0 else "pick_next", "", _pick_go.bind(to))
		_flat(ab)
		var ch := _Chev.new()
		ch.dir = d
		ch.col = BONE   # bone, not gold: gold is the one control to press now, Take (Ben, Stage 7e A4)
		ch.w = px(2.5)
		ch.set_anchors_preset(Control.PRESET_FULL_RECT)
		ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ab.add_child(ch)
		pick_arrows.append(ab)
		ab.visible = to >= 0 and to < Config.SINS.size()
		_put(pick_card, ab, Rect2(tx - 4.0 if d < 0 else tx + tw + 4.0 - 44.0, text_y, 44, 44))
	# where in the seven: a dot each, a taken one hollow
	var pips := _PickPips.new()
	pips.cur = i
	pips.taken = []
	for sn in Config.SINS:
		pips.taken.append(picks.has(sn))
	pips.k = pt_k
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, pips, Rect2(tx, pips_y, tw, 10))
	# top: whose pick, Back on the frame (its ends kept, so the title has the width left of it)
	var back_w := 124.0
	var back_x: float = W - _top_right_in() - back_w if not ss else tx + tw - back_w
	# clear of the curtain (Ben's card, 2026-12-27: "New look, more room (Recommended)"), which hangs at the screen's own edge
	var ttx: float = maxf(_side_x(false) if ss else 16.0, CURTAIN_PT.x + PICK_TITLE_CLEAR - safe_l / pt_k)
	# Stage 13d2 (chat's call): one person at setup is "YOU" here (the setup table has no CPUs yet, so lone_human
	# does not apply); two or more people keep the seat names
	pick_title = _cinzel_label("YOU" if people == 1 else seat_name(picks.size()).to_upper(), 16, BONE, true)
	pick_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pick_title.clip_text = true
	_fit_name(pick_title, 16, (back_x - 8.0 - ttx) * pt_k)
	_put(pick_card, pick_title, Rect2(ttx, top, back_x - 8.0 - ttx, 44))
	pick_texts["PLAYER N (Cinzel Bold 16)"] = pick_title
	pick_back_btn = _frame_button(pick_card, "pick_back", "BACK", _on_pick_back, Rect2(back_x, top, back_w, 44), true, "pill_pewter")
	pick_texts["Back (Cinzel Bold 18)"] = pick_back_btn.get_meta("label")
	# Rules: the word, and the menu's rule and fleur under it
	var rb := _pb_button("pick_rules", "", _on_pick_rules)
	_flat(rb)
	_put(pick_card, rb, Rect2(tx + (tw - 140.0) / 2.0, rules_y, 140, 44))
	var rl := _cinzel_label("RULES", 15, BONE, true)   # bone (Ben, Stage 7e A4)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, rl, Rect2(tx + (tw - 140.0) / 2.0, rules_y + 6, 140, 20))
	pick_texts["Rules (Cinzel Bold 15)"] = rl
	var fl := TextureRect.new()
	fl.texture = PerfReadout.load_timed("res://assets/art/ui/divider_fleur.png")
	fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fl.stretch_mode = TextureRect.STRETCH_SCALE
	fl.modulate = Color(0.75, 0.75, 0.75)
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, fl, Rect2(tx + (tw - 72.0) / 2.0, rules_y + 28, 72, 72.0 * 109.0 / 464.0))
	# Take, on the painted frame
	# taken: TAKEN on the pewter pill, dimmed, not a dimmed gold frame (Ben, Stage 7e C3: pewter or a plain label)
	take_btn = _frame_button(pick_card, "take", "TAKE %s" % sin.to_upper() if by < 0 else "TAKEN", _on_take_sin, Rect2(tx, take_y, tw, take_h), by < 0, "frame_gold" if by < 0 else "pill_pewter")
	pick_texts["Take label (Cinzel Bold 18)"] = take_btn.get_meta("label")
	sin_words = ""
	if pick_rules:
		_fill_pick_rules(sin)


## The full rules of the Sin in view, over the picker, on the painted panel: its name, each power's name and its cost
## and card words (sin_card_words, the same words as a tapped window in a match); Close on the Take frame.
func _fill_pick_rules(sin: String) -> void:
	var W: float = lay.w
	var H: float = lay.h
	# the Sin pick goes while the sheet is up: only the plum wall is behind it
	for c in pick_card.get_children():
		if c is CanvasItem and not c is BaseButton and not c.has_meta("bleed"):
			c.visible = false
	for b in _buttons_in(pick_card):
		b.self_modulate.a = 0.0   # their words and pieces; still there for the next page, under the close catcher
		for c in b.get_children():
			if c is CanvasItem:
				c.visible = false
	var full := Rect2(-safe_l / pt_k, -safe_t / pt_k, W + (safe_l + safe_r) / pt_k, H + (safe_t + safe_b) / pt_k)
	var dim := _pb_button("pick_rules_close_bg", "", _on_pick_rules_close)   # a tap outside the sheet closes it, as before 12j
	_flat(dim)
	_pick_bleed(dim, full)
	var cw: float = _pb_width()
	var r := Rect2((W - cw) / 2.0, 6.0, cw, H - 6.0 - 8.0)
	var hold := Control.new()   # a tap on the sheet itself (its title, portrait, panels, the gaps between) does not close it
	hold.mouse_filter = Control.MOUSE_FILTER_STOP
	hold.set_meta("rules_sheet", true)
	_put(pick_card, hold, r)
	var got := _sin_sheet(pick_card, r, sin, sin.capitalize(), seats, "pick_rules_close", _on_pick_rules_close)
	# the light on the portrait, as on a match's Sin sheet (_fill_sin_card)
	_page_bg(pick_card, Rect2(_side_x(false), 6.0, _side_w(false), float(sin_sheet_fit.art_h)) if lay.side_short else Rect2(r.position.x, r.position.y + 36.0, cw, float(sin_sheet_fit.art_h)))
	pick_texts["rules: Sin name (Cinzel Bold 20)"] = got.title
	for n in got.names.size():
		pick_texts["rules: power name %d (Cinzel Bold 16)" % (n + 1)] = got.names[n]
		pick_texts["rules: card words %d (Garamond 16)" % (n + 1)] = got.texts[n]
	pick_texts["rules: Close (Cinzel Bold 18)"] = got.close.get_meta("label")


func _on_pick_rules() -> void:
	pick_rules = true
	_refresh()


func _on_pick_rules_close() -> void:
	pick_rules = false
	_refresh()


## The carousel at x (in Sins): the strip slid there, the pages it shows visible and no other, the arrows faded while
## the names slide under them.
func _pick_set_x(x: float) -> void:
	pick_x = x
	if pick_strip == null or not is_instance_valid(pick_strip):
		return
	pick_strip.position.x = -x * pick_page_w
	for k in pick_pages.size():
		if is_instance_valid(pick_pages[k]):
			pick_pages[k].visible = absf(k - x) < 0.999
	var off: float = absf(x - roundf(x))
	for a in pick_arrows:
		if is_instance_valid(a):
			a.modulate.a = clampf(1.0 - off * 6.0, 0.0, 1.0)


## Slide to the Sin at i, then show it (its name on Take, the dots).
func _pick_go(i: int) -> void:
	i = clampi(i, 0, Config.SINS.size() - 1)
	if pick_tween != null and pick_tween.is_valid():
		pick_tween.kill()
	var done := func() -> void:
		pick_sel = Config.SINS[i]
		_refresh()
	if not animate or reduce_motion:   # Reduce Motion: the next Sin in place, no slide (Stage 7e card E1, "drop moves")
		done.call()
		return
	pick_tween = create_tween()
	pick_tween.tween_method(_pick_set_x, pick_x, float(i), PICK_SLIDE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	pick_tween.tween_callback(done)


## The carousel under a finger (the mouse events the phone makes from touches): it follows the drag; let go past
## PICK_SWIPE of a page it goes on to the next Sin, else back. A tap that does not move opens the rules.
func _on_pick_input(e: InputEvent) -> void:
	if pick_rules:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			pick_drag_at = e.position.x
			pick_drag_from = pick_x
			pick_moved = false
			if pick_tween != null and pick_tween.is_valid():
				pick_tween.kill()
		elif pick_drag_at >= 0.0:
			var dx: float = e.position.x - pick_drag_at
			pick_drag_at = -1.0
			if not pick_moved:
				_on_pick_rules()
				return
			var to: int = int(round(pick_drag_from))
			if dx < -pick_page_w * PICK_SWIPE:
				to += 1
			elif dx > pick_page_w * PICK_SWIPE:
				to -= 1
			_pick_go(to)
	elif e is InputEventMouseMotion and pick_drag_at >= 0.0:
		var dx2: float = e.position.x - pick_drag_at
		if absf(dx2) > px(8):
			pick_moved = true
		if pick_moved:
			_pick_set_x(clampf(pick_drag_from - dx2 / pick_page_w, -PICK_SWIPE, Config.SINS.size() - 1.0 + PICK_SWIPE))


## A wrapped label's height in points at this width (points): its lines at its own font and size, as the label sets them.
func _text_h(l: Label, wpt: float) -> float:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var one: float = f.get_height(fs)
	var hh: float = f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, px(wpt), fs, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
	var lines: int = maxi(1, int(round(hh / one)))
	l.free()
	return (lines * one + (lines - 1) * l_spacing()) / pt_k


## A label's line spacing (the theme's), in pixels.
func l_spacing() -> float:
	var l := Label.new()
	var v: float = l.get_theme_constant("line_spacing")
	l.free()
	return v


## The Sin card's words, the same on the Sin pick and a tapped window: [name, what it costs and when, the card's text]
## for each ability, at a table of n players.
func sin_card_words(sin: String, n: int) -> Array:
	var out := []
	if not Sins.INFO.has(sin):
		return out
	var t1: Dictionary = Sins.INFO[sin].t1
	var t2: Dictionary = Sins.INFO[sin].t2
	out.append([t1.name, "" if Sins.PASSIVE.has(t1.key) else "Free.", Sins.text(t1.key, n)])
	var price := "Costs %d." % Sins.cost(s.cfg, t2.key)   # Stage 11d1: both open in round 2; the free line is on the card
	out.append([t2.name, price, Sins.text(t2.key, n)])
	return out


## Stage 12j: an ability's cost badge on a Sin sheet, in the action buttons' cost words: FREE, "50 POINTS", or ALWAYS ON
## for a power that is never used (Tribute, Slow Drip). The base price: a free attack late in the match is the card's
## own words ("Free in the final round, ...").
func sin_badge(key: String) -> String:
	if Sins.PASSIVE.has(key):
		return "ALWAYS ON"
	var c: int = Sins.cost(s.cfg, key) if Sins.tier(key) == 2 else 0
	return "FREE" if c == 0 else "COSTS %d" % c   # 0.38.0c (audit row 16): "50 POINTS" beside "A player loses 50" read as the loss


## Stage 12j (Ben's cards after 12e: set A, "a big portrait on top with each ability in its own framed panel and a cost
## badge"; the mockup is scratch/stage12e/mock.gd _mock_sin_card): the Sin card and the Sin pick's rules sheet, one
## build. In r (points): the title in gold leaf, fixed at the top; the arched portrait with a gold edge; each ability in a
## framed wood panel (its name in Cinzel gold, the cost badge at the right in Cinzel Bold 13 gold, the card's words in
## Garamond 16); Close on the gold frame, fixed at the foot. Where the portrait and the panels do not fit between the two
## they scroll (the portrait and the type are never made smaller); sin_sheet_fit says which. Returns the column (the
## ScrollContainer's content) and the Close button.
## pin: 0 or more puts the sheet that far under r's top instead of centering it in its height (the title on the Menu's
## line, where the Menu is on the left).
func _sin_sheet(parent: Control, r: Rect2, sin: String, head: String, n: int, close_key: String, close_then: Callable, pin := -1.0) -> Dictionary:
	var ss: bool = lay.side_short
	var whole := Rect2(_side_x(false), r.position.y, _side_x(true) + _side_w(true) - _side_x(false), r.size.y)
	# in two halves, the words get half of the width their portrait leaves free in its own (2027-01-01: Gluttony's last words
	# took a line of their own on an iPhone held sideways, and the card scrolled). Guard: cpu_shows_test, danse_words_test
	var art_w: float = _side_w(false)
	if ss:
		var more: float = maxf(0.0, art_w - (whole.size.y - 4.0) * WINDOW_RATIO) / 2.0
		art_w -= more
		r = Rect2(_side_x(true) - more, r.position.y, _side_w(true) + more, r.size.y)
	var cw: float = r.size.x
	var title := _centered(_pb_title(head.to_upper()))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF   # one line: wrapped before it has a width, it took a word a line and its centered words fell behind the portrait
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(parent, title, Rect2(r.position.x, r.position.y, cw, 30.0))
	var close_r := Rect2(r.position.x, r.end.y - SIN_SHEET_CLOSE, cw, SIN_SHEET_CLOSE)
	var top: float = r.position.y + 30.0 + 6.0
	var room: float = close_r.position.y - 12.0 - top
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER   # it scrolls by drag; no bar on a phone
	sc.set_meta("sin_scroll", true)
	_put(parent, sc, Rect2(r.position.x, top, cw, room))
	# #118 (Ben, 2026-12-26: "You don't need my approval for these spacing changes for text. Just do them"): Wrath's and
	# Gluttony's words are a few points too tall for the Duo's sheets. The room comes from the gaps, never from the type,
	# the portrait or the words' room in their panels (SIN_PAD): folded (the picker's sheet too) from all of them,
	# unfolded and sideways from the one under each name. duo_test and cpu_shows_test hold it.
	var folded: bool = lay.get("short_wide", false)
	var gap: float = 6.0 if folded else 8.0
	var art_foot: float = 0.0 if folded else 4.0
	var under_name: float = PAGE_TITLE_SHORT if folded or lay.get("around", false) else PAGE_TITLE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size = Vector2(cw * pt_k, 0)
	sc.add_child(v)
	var aw: float = minf(cw * SIN_ART_K, room * SIN_ART_ROOM * WINDOW_RATIO)
	if ss:
		aw = minf(art_w, (whole.size.y - 4.0) * WINDOW_RATIO)
	var ah: float = aw / WINDOW_RATIO
	room -= maxf(0.0, pin)   # after the portrait's width: a pinned sheet's portrait keeps its size
	var art_row := Control.new()
	art_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ss:
		_put(parent, art_row, Rect2(whole.position.x, whole.position.y + (whole.size.y - ah) / 2.0, art_w, ah))
	else:
		art_row.custom_minimum_size = Vector2(cw, ah + art_foot) * pt_k
		v.add_child(art_row)
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		art.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		art.fill = Color("2b2230")
	art.position = Vector2(((art_w if ss else cw) - aw) / 2.0, 0.0) * pt_k
	art.size = Vector2(aw, ah) * pt_k
	art_row.add_child(art)
	var edge := _Arch.new()
	edge.outline_only = true
	edge.edge = GOLD.darkened(0.2)
	edge.width = px(2)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.position = art.position
	edge.size = art.size
	art_row.add_child(edge)
	var need: float = 0.0 if ss else ah + art_foot
	var all: Array = [head]
	var t1: Dictionary = Sins.INFO[sin].t1 if Sins.INFO.has(sin) else {}
	var t2: Dictionary = Sins.INFO[sin].t2 if Sins.INFO.has(sin) else {}
	var keys: Array = [t1.get("key", ""), t2.get("key", "")]
	var k := 0
	var names: Array = []
	var texts: Array = []
	# the largest size with which the whole card shows without scrolling
	var sin_pt := 20.0
	var words_w: float = cw - 2.0 * SIN_PAD.x
	var abilities: Array = sin_card_words(sin, n)
	var ability_h := func(at: int, pt: float) -> float:
		var hh: float = gap + under_name + 2.0 * SIN_PAD.y
		hh += maxf(18.0, _text_h(_cinzel_label(str(abilities[at][0]).to_upper(), 16.0, GOLD, true), words_w - _cinzel_w(sin_badge(str(keys[at])), 13) / pt_k - 8.0))
		for w in str(abilities[at][2]).split("|", false):
			hh += _sin_words_h(str(w).strip_edges(), str(keys[at]), pt, words_w)
		return hh
	while sin_pt > 16.0 and need + range(abilities.size()).reduce(func(sum, at): return sum + ability_h.call(at, sin_pt), 0.0) > room:
		sin_pt -= 1.0
	for ab in sin_card_words(sin, n):
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Kit.panel(pc, "inset_wood", SIN_PAD * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		pc.set_meta("ability_panel", str(ab[0]))
		v.add_child(pc)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", px(under_name))
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(col)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(8))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(row)
		var nm := _cinzel_label(str(ab[0]).to_upper(), 16.0, Kit.ink("ability"), true)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(nm)
		var badge: String = sin_badge(str(keys[k]))
		var bl := _cinzel_label(badge, 13.0, GOLD, true)
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bl.set_meta("cost_badge", true)
		row.add_child(bl)
		# the main words, then the dimmer line right under them (Sins.INFO's "|"; Ben's card "Close the gap (Recommended)",
		# 2026-12-29): Wrath's page on the folded Duo has no room for a gap (duo_test holds it)
		var both := VBoxContainer.new()
		both.add_theme_constant_override("separation", 0)
		both.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(both)
		var parts: Array = Array(str(ab[2]).split("|", false)).map(func(w): return str(w).strip_edges())
		for n_part in parts.size():
			var tl := _sin_marked(parts[n_part], str(keys[k]), sin_pt, BONE if n_part == 0 else MUTED, words_w)
			tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			both.add_child(tl)
			if n_part == 0:
				texts.append(tl)
			else:
				tl.set_meta("dimmer_line", true)
		names.append(nm)
		need += ability_h.call(k, sin_pt)
		all.append(ab[0])
		all.append(badge)
		all.append_array(parts)
		k += 1
	sin_words = " ".join(all)
	# 0.38.0d (D34): the sheet fits its words: the column takes what it needs (up to the room), Close follows 12 under it,
	# and the whole sheet is centered in its height (it left about 150 pt empty above Close, a21 and b04)
	var used: float = minf(need, room)
	var stands := _sheet_at(r, top, room, used, pin)
	var shift: float = stands[0]
	var title_y: float = title.position.y
	title.position.y = title_y + shift * pt_k
	_put(parent, sc, Rect2(r.position.x, top + shift, cw, used))
	close_r = stands[1]
	var close := _frame_button(parent, close_key, "CLOSE", close_then, close_r)
	sin_sheet_fit = {"need": need, "room": room, "scrolls": need > room + 0.5, "art_w": aw, "art_h": ah, "art_room": art_w, "k": pt_k}
	# 0.38.0d part 8 (D34, chat: "12 pt from the last ability panel's drawn rim to Close's drawn frame"): need above is
	# an estimate from each piece's words (the panels' wood and the wrapped lines at the label's width, not the panel's),
	# and it ran 6 to 7 pt over on every phone, 25 pt on the iPhone Max's Wrath sheet. Once the column is laid out its own
	# least height is the sheet's height: the box, Close and the centering follow it whenever it changes (only the height
	# moves, so the words' widths, and with them the column's height, stay as they are). Guard: fix038d_test
	# test_sheet_gap.
	var close_nodes: Array = [close, close.get_meta("frame"), close.get_meta("label")]
	var pk := pt_k
	var refit := func() -> void:
		if not is_instance_valid(v) or not is_instance_valid(sc) or not is_instance_valid(close) or v.size.x < 1.0:
			return
		var real: float = v.get_combined_minimum_size().y / pk
		var u: float = minf(real, room)
		var at := _sheet_at(r, top, room, u, pin)
		var sh: float = at[0]
		if is_instance_valid(title):
			title.position.y = title_y + sh * pk
		sc.custom_minimum_size.y = u * pk
		sc.position.y = (top + sh) * pk
		sc.size.y = u * pk
		for cn in close_nodes:
			if is_instance_valid(cn):
				cn.custom_minimum_size.x = 0.0
				cn.position = (at[1] as Rect2).position * pk
				cn.size.x = at[1].size.x * pk
		sin_sheet_fit.need = real
		sin_sheet_fit.scrolls = real > room + 0.5
	v.minimum_size_changed.connect(refit)
	v.resized.connect(refit)
	return {"title": title, "col": v, "scroll": sc, "close": close, "names": names, "texts": texts}



const SIN_GAIN := Color("f0c75e")   # what a Sin card's words say you gain; what is lost is Kit.DANGER_ON_WOOD


## A Sin card's sentence cut where its color changes: [words, "gain", "lose" or ""] (Sins.MARKS). Its last words hold
## together, so no short word stands alone on the last line.
func _sin_runs(words: String, key: String) -> Array:
	var marks: Array = []   # [from, to, which]
	for which in Sins.MARKS.get(key, {}):
		for phrase in Sins.MARKS[key][which]:
			var at: int = words.find(phrase)
			if at >= 0:
				marks.append([at, at + str(phrase).length(), which])
	marks.sort_custom(func(x, y): return x[0] < y[0])
	var cut: int = words.length()
	while words.length() - cut < SIN_TAIL:
		var sp: int = words.rfind(" ", cut - 1)
		if sp <= 0:
			break
		words[sp] = "\u00a0"
		cut = sp
	var out: Array = []
	var from := 0
	for m in marks:
		if m[0] > from:
			out.append([words.substr(from, m[0] - from), ""])
		out.append([words.substr(m[0], m[1] - m[0]), m[2]])
		from = m[1]
	if from < words.length():
		out.append([words.substr(from), ""])
	return out


const SIN_TAIL := 11   # the fewest letters (and the space before them) on a card's last line


## The sentence as it stands on the card: gains in gold and losses in red, both bold.
func _sin_marked(words: String, key: String, pt: float, col: Color, wpt: float) -> RichTextLabel:
	var bb := ""
	for r in _sin_runs(words, key):
		bb += r[0] if r[1] == "" else "[b][color=#%s]%s[/color][/b]" % [(SIN_GAIN if r[1] == "gain" else Kit.DANGER_ON_WOOD).to_html(false), r[0]]
	var l := _rich_text(bb, pt, col, wpt)
	l.text = bb               # from the left, as the card's other words (_rich_text centers)
	l.clip_contents = false   # the tight font's tails reach past the box
	l.set_meta("fitted", [words, key, pt, wpt])   # what _sin_words_h measured (tests/ux12_test.gd)
	return l


## How tall that sentence is (layout points), its bold words counted as bold.
func _sin_words_h(words: String, key: String, pt: float, wpt: float) -> float:
	var fs := fpx(maxf(pt, 16.0))
	var para := TextParagraph.new()
	para.width = px(wpt)
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	for r in _sin_runs(words, key):
		para.add_string(r[0], _tight(garamond if r[1] == "" else garamond_bold, fs, 0.12, 0.08), fs)
	return para.get_size().y / pt_k


## Where a Sin sheet stands with its column u tall: how far under r's top, and Close's place. Centered in its height, or
## pinned.
func _sheet_at(r: Rect2, top: float, room: float, u: float, pin: float) -> Array:
	var sh: float = pin if pin >= 0.0 else maxf(0.0, room - u) / 2.0
	return [sh, Rect2(r.position.x, top + sh + u + 12.0, r.size.x, SIN_SHEET_CLOSE)]


## Stage 12j: the Sin sheet (_sin_sheet) over the candlelight, from the column's top to 8 above the safe bottom.
func _fill_sin_card() -> void:
	var cw: float = _pb_width()
	var r := Rect2((lay.w - cw) / 2.0, 6.0, cw, lay.h - 6.0 - 8.0)
	# the Menu on the left (the folded Duo): the title on its line, centered on the page as the match log's is (Ben's card
	# "Yes, same line (Recommended)", 2026-12-22), a long name's letters smaller so they end clear of it
	var beside: bool = lay.menu_left and not over_match
	var pin: float = lay.menu.get_center().y - 15.0 - r.position.y if beside else -1.0
	var got := _sin_sheet(sin_card, r, str(sin_show[1]) if sin_show.size() > 1 else "", str(sin_show[0]) if sin_show.size() > 0 else "", s.seats.size(), "close", _on_close, pin)
	if beside:
		_fit_name(got.title, 20, lay.round.size.x * pt_k)
	close_btn = got.close
	sin_title = got.title
	sin_text = got.texts[-1] if not got.texts.is_empty() else null
	# the candlelight (Ben, 2026-12-06: "Yes, both (Rec.)") on the portrait
	got.scroll.set_meta("subject", true)
	if lay.side_short:
		_page_bg(sin_card, Rect2(_side_x(false), 6.0, float(sin_sheet_fit.art_room), float(sin_sheet_fit.art_h)))
		return
	_page_bg(sin_card, Rect2(r.position.x, r.position.y + 36.0 + maxf(0.0, pin), cw, float(sin_sheet_fit.art_h)))


## #80 (Ben's card "Build this look (Recommended)"): a short sideways page in two halves, centered: their widths and lefts.
func _side_w(right: bool) -> float:
	var all: float = minf(lay.w - 32.0, SIDE_PAGE_W) - _side_gap()
	return all * (1.0 - _side_left() if right else _side_left())


## The room between a two-half page's halves, and the left one's share: equal halves where the match has them.
func _side_gap() -> float:
	return SIDE_MID if lay.side_even else SIDE_GAP


func _side_left() -> float:
	return 0.5 if lay.side_even else SIDE_LEFT


func _side_x(right: bool) -> float:
	var x: float = (lay.w - minf(lay.w - 32.0, SIDE_PAGE_W)) / 2.0
	return x + (_side_w(false) + _side_gap() if right else 0.0)


func _side_col(parent: Control, right: bool) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(12))
	_put(parent, v, Rect2(_side_x(right), 6.0, _side_w(right), lay.h - 14.0))
	return v

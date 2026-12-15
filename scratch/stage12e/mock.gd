## Stage 12e mockups (scratch, never shipped): the board and cards of Ben's picks after 0.37.0, built over the real screen.
## The real table screen builds every state as 0.37.0 does; this then re-lays the board from the real nodes it made
## (windows, plates, rival dice, strips, the felt's shader, the dice row, the hint) and adds the new frames from the kit
## (ui/kit.gd pieces only). Every word shown is the screen's own (its labels, Sins.INFO, the config, the match log).
## Options (static, set by the driver): hint = "B" (today's hint), "A" (what just happened: the log's newest line),
## "C" (both); total = "right" (the score bar's third section) or "under" (under the number, as today's pill).
extends "res://ui/table_screen.gd"

const Sins12 = preload("res://game/sins.gd")

static var hint_opt := "B"
static var total_opt := "right"
static var ribbon_opt := "fit"   # fit: today's "Your turn" in Garamond 16 (fits a 4-player column); caps2: YOUR / TURN on two lines; caps: one line of capitals (wider than the column at 4 players)
static var card_opt := "fit"     # fit: the felt cards in the band between the score bar and the dice (the dice in view); cover: the big cards over the dice and the hint
static var frame_opt := "thin"   # thin: the metal frame at 0.75 of the cards' scale (9 pt, today's rim: the dice keep today's size and their 32); full: at the cards' scale (12 pt), the dice's side margin gives the 3
static var report := {}          # numbers for the handoff, per redraw (the driver writes them out)
static var off := false          # today: no mock, only today's numbers recorded

var band_rect := Rect2()         # the room between the score bar and the dice, page points
var hint_extra := 0.0            # what the line under the felt needs past its 44 (taken from the table's foot)
var hint_past := ""
var hint_now := ""
var mock_hint_lines := [0, 0]         # lines of the past line and of today's hint in the framed strip
var hint_box: Panel = null


static func opt(name: String, v: String) -> void:
	match name:
		"hint_opt": hint_opt = v
		"total_opt": total_opt = v
		"ribbon_opt": ribbon_opt = v
		"card_opt": card_opt = v
		"frame_opt": frame_opt = v

const FRAME_PX := 41.0           # panel_pewter's metal rim, pixels of its picture (measured: wood from about x 40, y 42)
const MK_BAR_PAD := 12.0            # the score bar from the felt's inner edge
const MK_SEAT_PAD := 4.0            # inside a seat panel, above the plate and below the dice
const MK_SEAT_MORE := 6.0           # what a seat panel adds to the seat row (taken from the table)
const MK_RIBBON_H := 22.0


func _page_turn() -> void:
	super()
	if view != "turn" or page == null or s.phase == Rules.OVER:
		return
	pt_on = true
	report = {}
	_record_today()
	if off:
		pt_on = false
		return
	hint_box = null
	_plan_hint()
	_mock_seats()
	_mock_table()
	_mock_plaque()
	_mock_hint()
	_mock_felt_cards()
	pt_on = false


func _record_today() -> void:
	report["today_table_h"] = lay.table.size.y
	report["today_felt_inner_h"] = lay.table.size.y - 2.0 * (RIM_PT if lay.roomy else RIM_TIGHT_PT)
	report["today_felt_inner_w"] = lay.table.size.x - 2.0 * (RIM_PT if lay.roomy else RIM_TIGHT_PT)
	report["today_die"] = lay.die
	report["safe_t"] = safe_t / pt_k
	report["hint_rect"] = [lay.hint.position.y, lay.hint.size.y]
	report["tokens_y"] = lay.tokens.position.y
	report["cols_w"] = lay.cols[0].column.size.x if not lay.cols.is_empty() else 0.0
	report["window"] = lay.cols[0].window.size if not lay.cols.is_empty() else Vector2.ZERO
	report["seats"] = s.seats.size()
	report["today_hint_lines"] = 0
	if title != null and is_instance_valid(title) and title.visible and title.text != "":
		report["today_hint_lines"] = _lines(title.text, title.size.x / pt_k)
		report["today_hint"] = title.text
	var t := _table_node()
	if t != null:
		for ch in t.get_children():
			if ch.has_meta("dice_row"):
				for d in ch.get_children():
					if d is Control and d.has_meta("face"):
						report["today_die_drawn"] = d.size.x / pt_k
						break
				report["today_dice_foot_gap"] = lay.table.size.y - (RIM_PT if lay.roomy else RIM_TIGHT_PT) - (ch.position.y + ch.size.y) / pt_k


# ---------------------------------------------------------------- helpers

func _line_h() -> float:
	return garamond.get_height(fpx(16)) / pt_k


## How many lines of Garamond 16 a text takes in w points.
func _lines(text: String, w: float) -> int:
	if text == "":
		return 0
	return maxi(1, roundi(garamond.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w * pt_k, fpx(16)).y / pt_k / _line_h()))


func _P(r: Rect2) -> Rect2:
	return Rect2(r.position * pt_k, r.size * pt_k)


func _panel_at(parent: Control, r: Rect2, piece: String, rim = null, slim := true, tone := Color.WHITE) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(p, piece, Vector2.ZERO, rim, pt_k, tone, Kit.SLIM_STRIP * pt_k if slim else 0.0)
	p.position = r.position * pt_k
	p.size = r.size * pt_k
	parent.add_child(p)
	return p


func _lbl(parent: Control, text: String, pts: float, col: Color, r: Rect2, cinzel := true, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l: Label = _cinzel_label(text, pts, col, true) if cinzel else _garamond_label(text, pts, col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = r.position * pt_k
	l.size = r.size * pt_k
	l.custom_minimum_size = Vector2.ZERO
	parent.add_child(l)
	return l


func _text_w(text: String, pts: float, cinzel := true) -> float:
	var f: Font = cinzel_bold if cinzel else garamond
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(pts)).x / pt_k


class Glow extends Control:
	var col := Color.WHITE
	var k := 3.0
	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		sb.shadow_color = Color(col, 0.55)
		sb.shadow_size = int(9 * k)
		sb.set_corner_radius_all(int(8 * k))
		draw_style_box(sb, Rect2(Vector2.ZERO, size))


class Rule extends Control:
	var col := Color.WHITE
	func _draw() -> void:
		draw_line(Vector2(0, size.y / 2.0), Vector2(size.x, size.y / 2.0), col, maxf(1.0, size.y))


func _rule(parent: Control, r: Rect2, col: Color) -> void:
	var l := Rule.new()
	l.col = col
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = r.position * pt_k
	l.size = r.size * pt_k
	parent.add_child(l)


func _vrule(parent: Control, x: float, y0: float, y1: float, col: Color) -> void:
	var c := ColorRect.new()
	c.color = col
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = Vector2(x, y0) * pt_k
	c.size = Vector2(maxf(1.0, pt_k * 0.5), (y1 - y0) * pt_k)
	parent.add_child(c)


# ---------------------------------------------------------------- seats: a framed panel (plate over a dice tray)

func _mock_seats() -> void:
	for i in s.seats.size():
		if i >= panels.size() or typeof(panels[i]) != TYPE_DICTIONARY or not panels[i].has("plate"):
			continue
		var d: Dictionary = panels[i]
		var c: Dictionary = lay.cols[i]
		var o: Vector2 = c.column.position
		var col: Control = d.tile
		var wend: float = c.window.end.y - o.y
		var pr := Rect2(c.plate.position.x - o.x, wend + 2.0, c.plate.size.x, MK_SEAT_PAD + 22.0 + 2.0 + 24.0 + MK_SEAT_PAD + 1.0)
		var active: bool = i == s.turn
		var rim: Color = SEAT_COLORS[i] if active else Color(Kit.MUTED, 0.75)
		if active:
			var g := Glow.new()
			g.col = SEAT_COLORS[i]
			g.k = pt_k
			g.mouse_filter = Control.MOUSE_FILTER_IGNORE
			g.position = pr.position * pt_k
			g.size = pr.size * pt_k
			col.add_child(g)
			col.move_child(g, 0)
		var box := _panel_at(col, pr, "inset_wood", rim, true, Color(Kit.LIT, Kit.LIT, Kit.LIT) if active else Color.WHITE)
		col.move_child(box, 1 if active else 0)
		# the plate and the tray inside it
		d.plate.position.y = (pr.position.y + MK_SEAT_PAD) * pt_k
		var hold: Control = d.roll.get_parent()
		hold.position.y = (pr.position.y + MK_SEAT_PAD + 22.0 + 2.0) * pt_k
		_rule(col, Rect2(pr.position.x + 8.0, pr.position.y + MK_SEAT_PAD + 22.0 + 0.5, pr.size.x - 16.0, 0.5), Color(rim, 0.35))
		# the strip moves down by what the panel added; "Your turn" becomes the ribbon
		var strip: Control = d.strip
		strip.position.y += MK_SEAT_MORE * pt_k
		var tag = strip.get_meta("label") if strip.has_meta("label") else null
		if active and tag != null and is_instance_valid(tag) and str(tag.text).strip_edges().to_lower() == "your turn":
			strip.visible = false
			var words := "YOUR TURN"
			var ww: float = _text_w(words, 13) + 16.0
			var rh := MK_RIBBON_H
			var size_pt := 13.0
			var caps := true
			report["ribbon_caps_w"] = ww
			report["ribbon_caps_text_w"] = _text_w(words, 13)
			report["ribbon_caps600_text_w"] = cinzel.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x / pt_k
			if ribbon_opt == "caps2":
				words = "YOUR\nTURN"
				ww = maxf(_text_w("YOUR", 13), _text_w("TURN", 13)) + 16.0
				rh = 36.0
			elif ribbon_opt == "fit":
				words = str(tag.text).strip_edges()   # today's own words in today's own face: a sentence, Garamond 16
				ww = _text_w(words, 16, false) + 16.0
				rh = 26.0
				size_pt = 16.0
				caps = false
			var rr := Rect2(pr.get_center().x - ww / 2.0, pr.end.y - 5.0, ww, rh)
			var rb := _panel_at(col, rr, "inset_wood", SEAT_COLORS[i])
			var rl := _lbl(rb, words, size_pt, SEAT_COLORS[i], Rect2(Vector2.ZERO, rr.size), caps)
			if ribbon_opt == "caps2":
				rl.add_theme_constant_override("line_spacing", 0)
			report["ribbon_opt"] = ribbon_opt
			report["ribbon_w"] = ww
			report["ribbon_h"] = rh
			report["ribbon_pt"] = size_pt
			report["column_w"] = c.column.size.x
			report["ribbon_past_column"] = maxf(0.0, (ww - c.column.size.x) / 2.0)
			report["ribbon_room_each_side"] = (c.column.size.x - ww) / 2.0
			report["ribbon_foot_to_table"] = (lay.table.position.y + MK_SEAT_MORE) - (o.y + rr.end.y)
		report["seat_panel_h"] = pr.size.y
	report["seat_more"] = MK_SEAT_MORE


# ---------------------------------------------------------------- the table: metal frame, score bar, centered dice

func _table_node() -> Control:
	for ch in page.get_node("board").get_children():
		if ch.has_meta("surface"):
			return ch
	return null


func _mock_table() -> void:
	var t := _table_node()
	if t == null:
		return
	# the seat panels took MK_SEAT_MORE from the table's top
	# ... and a line under the felt that needs more than its 44 takes the rest from the table's foot
	t.position = (lay.table.position + Vector2(0, MK_SEAT_MORE)) * pt_k
	t.custom_minimum_size = (lay.table.size - Vector2(0, MK_SEAT_MORE + hint_extra)) * pt_k
	t.size = t.custom_minimum_size
	var tr := Rect2(lay.table.position + Vector2(0, MK_SEAT_MORE), lay.table.size - Vector2(0, MK_SEAT_MORE + hint_extra))
	var sz: Vector2 = tr.size * pt_k
	var fk: float = 0.75 if frame_opt == "thin" else 1.0
	var kk: float = Kit._panel_k(sz, pt_k) * fk
	var rim_pt: float = FRAME_PX * kk / pt_k
	var inner := Rect2(Vector2(rim_pt, rim_pt), tr.size - Vector2(2 * rim_pt, 2 * rim_pt))   # in the table's own points
	# the metal frame (the cards' pewter panel), the felt inside it with no wood rim of its own
	var art: Control = null
	for ch in t.get_children():
		if ch.has_meta("surface_art"):
			art = ch
	var frame := _panel_at(t, Rect2(Vector2.ZERO, tr.size), "panel_pewter", null, false)
	(frame.get_theme_stylebox("panel") as Kit.Piece).panel_k *= fk
	t.move_child(frame, 0)
	if art != null:
		var mat: ShaderMaterial = (art.material as ShaderMaterial).duplicate()
		mat.set_shader_parameter("size_pt", inner.size)
		mat.set_shader_parameter("rim_pt", 0.0)
		mat.set_shader_parameter("radius_pt", 6.0)
		art.material = mat
		art.set_anchors_preset(Control.PRESET_TOP_LEFT)
		art.position = inner.position * pt_k
		art.size = inner.size * pt_k
		t.move_child(art, 1)
	report["table_h"] = tr.size.y
	report["felt_inner"] = inner.size
	report["frame_rim_pt"] = rim_pt
	report["frame_opt"] = frame_opt
	# today's number, pill and pot are folded into the bar
	var p = s.seats[s.turn]
	var big := ""
	var total_txt := ""
	var total_red := false
	var pot_n: int = int(s.supply)
	var dice_row: Control = null
	var band: Array = []
	for ch in t.get_children():
		if ch == frame or ch == art:
			continue
		if ch.has_meta("dice_row"):
			dice_row = ch
			continue
		if ch.has_meta("score"):
			big = ch.text
			ch.visible = false
			continue
		if ch.has_meta("total_pill") or ch.has_meta("from_line"):
			var txt: String = ch.get_meta("from_text", "")
			var l: Label = ch if ch is Label else null
			if l == null:
				for g in ch.get_children():
					if g is Label:
						l = g
			if l != null:
				total_txt = l.text
				total_red = ch is Label
			ch.visible = false
			continue
		if ch.has_meta("key") and str(ch.get_meta("key")) == "pot":
			ch.visible = false
			continue
		if ch.has_meta("key") and str(ch.get_meta("key")) == "ledger_open":
			band.append(["ledger", ch])
			continue
		if ch is Control and ch.visible:
			band.append(["band", ch])
	var rolled: bool = total_txt != ""
	var purg: bool = p.purgatory or total_red
	# the bar: POT | THIS TURN | TOTAL (or the total under the number)
	var under: bool = total_opt == "under"
	var bar_h: float = 8.0 + 16.0 + 60.0 + (30.0 if under else 0.0) + 6.0
	var bar := Rect2(inner.position + Vector2(MK_BAR_PAD, MK_BAR_PAD), Vector2(inner.size.x - 2 * MK_BAR_PAD, bar_h))
	var bp := _panel_at(t, bar, "inset_wood", Color(Kit.MUTED, 0.8))
	var pot_w := 64.0
	var tot_w: float = 0.0 if under else 98.0
	var mid_w: float = bar.size.x - pot_w - tot_w
	var lab := Kit.ink("label")
	_lbl(bp, "POT", 13, lab, Rect2(0, 8, pot_w, 16))
	_lbl(bp, str(pot_n), 20, Kit.ink("plate"), Rect2(0, 24, pot_w, 60))
	_vrule(bp, pot_w, 10, bar_h - 10, Color(Kit.MUTED, 0.45))
	var score_word := "THIS TURN" if rolled else "POINTS"
	_lbl(bp, score_word, 13, lab, Rect2(pot_w, 8, mid_w, 16))
	var num := big if big != "" else str(p.points)
	_lbl(bp, num, float(lay.score_pt), Kit.ink("score"), Rect2(pot_w, 24, mid_w, 60))
	var tot_value := total_txt.replace(" ›", "").replace("›", "").strip_edges()
	if purg and total_txt != "":
		tot_value = str(p.points)
	if not rolled:
		tot_value = ""
	if under:
		if tot_value != "":
			_lbl(bp, ("%s ›" % tot_value) if not purg else total_txt, 20, DANGER if purg else Kit.ink("body"), Rect2(pot_w, 84, mid_w, 30), false)
	else:
		_vrule(bp, pot_w + mid_w, 10, bar_h - 10, Color(Kit.MUTED, 0.45))
		_lbl(bp, "TOTAL", 13, lab, Rect2(pot_w + mid_w, 8, tot_w, 16))
		if tot_value != "":
			_lbl(bp, tot_value, 20, DANGER if purg else Kit.ink("plate"), Rect2(pot_w + mid_w, 24, tot_w - 14, 60))
			if not purg:
				_lbl(bp, "›", 20, Kit.MUTED, Rect2(bar.size.x - 20, 24, 14, 60))
		else:
			_lbl(bp, "–", 20, Kit.MUTED, Rect2(pot_w + mid_w, 24, tot_w, 60))
	report["bar_h"] = bar_h
	report["bar_w"] = bar.size.x
	report["number_w"] = _text_w(num, float(lay.score_pt))
	report["mid_w"] = mid_w
	# the ledger opens from the whole bar
	for b in band:
		if b[0] == "ledger":
			b[1].position = bar.position * pt_k
			b[1].size = bar.size * pt_k
	# the dice: today's size and today's row (five across, 8 apart; six or more 6 apart), centered across the felt.
	# Down the felt: 32 (and antialiasing's two pixels) from the felt's foot, as today; a band of 52 (a 44 card, 4 clear
	# each side) under the bar; what is left over is shared, two thirds to the band and one third under the dice.
	var below_top: float = bar.end.y
	var foot: float = inner.end.y
	var aa: float = 2.0 / pt_k
	var die_now: float = float(lay.die)
	report["die_today"] = die_now
	report["die_new"] = die_now
	report["dice5_side_margin"] = (inner.size.x - (5.0 * die_now + 4.0 * 8.0)) / 2.0
	band_rect = Rect2(tr.position + Vector2(inner.position.x + MK_BAR_PAD, below_top + 4.0), Vector2(bar.size.x, maxf(0.0, foot - below_top - 8.0)))
	if dice_row != null:
		var rh: float = dice_row.size.y / pt_k
		var spare: float = maxf(0.0, foot - below_top - rh - (ROOM_PT + aa) - 52.0)
		var y: float = foot - (ROOM_PT + aa) - spare / 3.0 - rh
		(dice_row as BoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
		for g in dice_row.get_children():
			if g is Control and not g.has_meta("row_gap"):
				g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		dice_row.position = Vector2(inner.position.x, y) * pt_k
		dice_row.size.x = inner.size.x * pt_k
		var faces_n := 0
		for dch in dice_row.get_children():
			if dch is Control and not dch.has_meta("row_gap"):
				faces_n += 1
				report["die_drawn"] = dch.size.x / pt_k
		report["dice_n"] = faces_n
		report["dice_row_h"] = rh
		report["dice_gap_above"] = y - below_top
		report["dice_foot_gap"] = foot - y - rh
		report["band_spare"] = spare
		band_rect.size.y = y - below_top - 8.0
		if y - below_top < 52.0:
			report["band_short_by"] = 52.0 - (y - below_top)
	# PURGATORY or a choice card: between the bar and the dice
	for b in band:
		if b[0] != "band":
			continue
		var n: Control = b[1]
		var nh: float = n.size.y / pt_k
		var dy: float = dice_row.position.y / pt_k if dice_row != null else foot
		n.position.y = (below_top + (dy - below_top - nh) / 2.0) * pt_k
		n.position.x = (inner.get_center().x) * pt_k - n.size.x / 2.0


# ---------------------------------------------------------------- the round on a plaque

func _mock_plaque() -> void:
	if header == null or not is_instance_valid(header) or not header.visible:
		return
	if final_box != null and is_instance_valid(final_box) and final_box.visible:
		return
	var w: float = _text_w(header.text, 13) + 24.0
	var r := Rect2(header.position / pt_k + Vector2(0, (header.size.y / pt_k - 30.0) / 2.0), Vector2(w, 30))
	var pl := Panel.new()
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pl, "inset_wood", Vector2.ZERO, Kit.BONE.darkened(0.25), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	pl.position = r.position * pt_k
	pl.size = r.size * pt_k
	header.get_parent().add_child(pl)
	header.get_parent().move_child(pl, header.get_index())
	header.position.x += 12.0 * pt_k
	report["plaque_w"] = w


# ---------------------------------------------------------------- the line under the felt, in a framed strip

func _newest_log() -> String:
	if log == null or log.entries.is_empty():
		return ""
	var e: Dictionary = log.entries[log.entries.size() - 1]
	return "%s: %s" % [e.who, e.text]


## What the line under the felt will say and how tall it must be: two lines of 16 fit its 44 as today; each line past
## two costs one line's height, taken from the table's foot (hint_extra).
func _plan_hint() -> void:
	hint_extra = 0.0
	hint_past = ""
	hint_now = ""
	mock_hint_lines = [0, 0]
	if title == null or not is_instance_valid(title) or not title.visible or title.text == "":
		return
	hint_now = title.text
	if hint_opt != "B":
		hint_past = _newest_log()
	var w: float = title.size.x / pt_k - 20.0
	var lp: int = _lines(hint_past, w) if hint_past != "" else 0
	var ln: int = _lines(hint_now, w)
	if hint_opt == "A" and hint_past != "":
		ln = 0
	mock_hint_lines = [lp, ln]
	hint_extra = maxf(0.0, float(lp + ln - 2)) * _line_h()
	report["hint_opt"] = hint_opt
	report["hint_lines_past"] = lp
	report["hint_lines_now"] = ln
	report["hint_line_h"] = _line_h()
	report["hint_extra"] = hint_extra
	report["hint_h"] = title.size.y / pt_k + hint_extra


func _mock_hint() -> void:
	if hint_now == "":
		return
	var r := Rect2(title.position / pt_k - Vector2(0, hint_extra), title.size / pt_k + Vector2(0, hint_extra))
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(p, "inset_wood", Vector2.ZERO, Color(Kit.MUTED, 0.6), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	p.position = r.position * pt_k
	p.size = r.size * pt_k
	title.get_parent().add_child(p)
	title.get_parent().move_child(p, title.get_index())
	hint_box = p
	title.position = Vector2(title.position.x + 10.0 * pt_k, r.position.y * pt_k)
	title.size = Vector2(title.size.x - 20.0 * pt_k, r.size.y * pt_k)
	if hint_opt == "A" and hint_past != "":
		title.text = hint_past
	elif hint_opt == "C" and hint_past != "":
		title.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		var lh := _line_h()
		var all: float = float(mock_hint_lines[0] + mock_hint_lines[1]) * lh
		var y0: float = (r.size.y - all) / 2.0
		_para(p, hint_past, 16, Kit.MUTED, Rect2(10, y0, r.size.x - 20.0, mock_hint_lines[0] * lh), false, HORIZONTAL_ALIGNMENT_CENTER)
		_para(p, hint_now, 16, Kit.ink("body"), Rect2(10, y0 + mock_hint_lines[0] * lh, r.size.x - 20.0, mock_hint_lines[1] * lh), false, HORIZONTAL_ALIGNMENT_CENTER)


# ---------------------------------------------------------------- the cards on the felt (Hubris, the target card)



# ================================================================ the cards (Set A: dark wood and gold)

## Every visible Label or RichTextLabel under n, in tree order: [text, node].
func _texts(n: Node) -> Array:
	var out := []
	for c in n.find_children("*", "", true, false):
		if not (c is Control) or not c.is_visible_in_tree() or c.has_meta("gilt_shadow"):
			continue
		if c is Label and str(c.text).strip_edges() != "":
			out.append([str(c.text).strip_edges(), c])
		elif c is RichTextLabel and c.get_parsed_text().strip_edges() != "":
			out.append([c.get_parsed_text().strip_edges(), c])
	return out


func _find_text(list: Array, prefix: String) -> String:
	for t in list:
		if str(t[0]).to_lower().begins_with(prefix.to_lower()):
			return t[0]
	return ""


## A text block at pts that wraps in w points: its height in points.
func _wrap_h(text: String, pts: float, w: float, cinzel := false) -> float:
	var f: Font = cinzel_bold if cinzel else garamond
	return f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w * pt_k, fpx(pts)).y / pt_k


func _para(parent: Control, text: String, pts: float, col: Color, r: Rect2, cinzel := false, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := _lbl(parent, text, pts, col, r, cinzel, align)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.custom_minimum_size = Vector2(r.size.x * pt_k, 0)
	l.size = r.size * pt_k
	return l


func _title_leaf(parent: Control, text: String, pts: float, r: Rect2, own = null) -> Label:
	var l := _lbl(parent, text, pts, own if own != null else Kit.ink("title"), r)
	Kit.gilt(l, own != null)
	return l


## A full page of its own over everything (the card's own layer), the candlelight behind, cleared of the real card.
func _cover(host: Control, keep_from := -1) -> Control:
	var i := 0
	for c in host.get_children():
		if keep_from >= 0 and i < keep_from:
			i += 1
			continue
		if c is ColorRect and keep_from < 0:
			i += 1
			continue
		if c is CanvasItem:
			c.visible = false
		i += 1
	var layer := Control.new()
	layer.name = "mock_card"
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.position = Vector2.ZERO
	layer.size = size
	host.add_child(layer)
	return layer


func _badge(parent: Control, text: String, r_right: Vector2, h := 24.0) -> Rect2:
	var w: float = _text_w(text, 13) + 18.0
	var r := Rect2(r_right - Vector2(w, 0), Vector2(w, h))
	var b := _panel_at(parent, r, "inset_wood", Kit.GOLD.darkened(0.15))
	_lbl(b, text, 13, Kit.ink("button"), Rect2(Vector2.ZERO, r.size))
	return r


func _btn(parent: Control, key: String, words: String, r: Rect2, gold := true) -> void:
	_frame_button(parent, "mock_" + key, words, func(): pass, r, true, "frame_gold" if gold else "pill_pewter")


func _note_size(name: String, v) -> void:
	report[name] = v


func _refresh() -> void:
	super()
	if off:
		return
	pt_on = true
	var W: float = size.x / pt_k
	var H: float = size.y / pt_k
	if sin_card != null and is_instance_valid(sin_card) and sin_card.visible and sin_show.size() > 1:
		_mock_sin_card(_cover(sin_card), str(sin_show[1]), str(sin_show[0]).to_upper(), W, H)
	if pick_card != null and is_instance_valid(pick_card) and pick_card.visible and pick_rules and mock_rules_from >= 0:
		var kids := pick_card.get_children()
		for j in range(mock_rules_from, kids.size()):
			if kids[j] is CanvasItem:
				kids[j].visible = false
		var layer := Control.new()
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.size = size
		pick_card.add_child(layer)
		var shade := ColorRect.new()
		shade.color = Color(0, 0, 0, 0.8)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.position = Vector2(0, -safe_t)
		shade.size = Vector2(size.x, size.y + safe_t + safe_b)
		layer.add_child(shade)
		var sh := ColorRect.new()
		sh.color = Color(0, 0, 0, 0.6)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.position = Vector2(0, -safe_t)
		sh.size = Vector2(size.x, size.y + safe_t + safe_b)
		layer.add_child(sh)
		var sn: String = Config.SINS[_pick_i()]
		_mock_sin_card(layer, sn, sn.to_upper(), W, H)
	if ledger_card != null and is_instance_valid(ledger_card) and ledger_card.visible:
		_mock_ledger(ledger_card, W, H)
	if log_card != null and is_instance_valid(log_card) and log_card.visible:
		_mock_log(log_card, W, H)
	if seat_card != null and is_instance_valid(seat_card) and seat_card.visible:
		_mock_seat(seat_card, W, H)
	if notes_card != null and is_instance_valid(notes_card) and notes_card.visible:
		_mock_notes(notes_card, W, H)
	if view == "handover" and page != null and is_instance_valid(page) and (sin_card == null or not sin_card.visible):
		_mock_pass(W, H)
	pt_on = false


var mock_rules_from := -1
func _fill_pick_rules(sin: String) -> void:
	mock_rules_from = pick_card.get_child_count()
	super(sin)


# ---- the Sin card and the Sin pick's rules sheet: a big portrait on top, each ability in its own framed panel

func _mock_sin_card(layer: Control, sin: String, head: String, W: float, H: float) -> void:
	var words: Array = sin_card_words(sin, s.seats.size() if s != null else seats)
	var cw: float = W - 32.0
	var inner: float = cw - 2.0 * 26.0
	var body_w: float = cw - 24.0
	# the panels' heights first: name row 28, the words, 10 above and below
	var ph := []
	var total := 0.0
	for ab in words:
		var hh: float = 10.0 + 24.0 + 6.0 + _wrap_h(str(ab[2]), 16, body_w - 24.0) + 12.0
		ph.append(hh)
		total += hh + 8.0
	var close_h := 52.0
	var title_h := 30.0
	var room: float = H - 8.0 - close_h - 12.0 - total - title_h - 12.0 - 8.0
	var aw: float = minf(cw * 0.62, room * WINDOW_RATIO)
	var ah: float = aw / WINDOW_RATIO
	var y := 8.0
	_title_leaf(layer, head, 20, Rect2(16, y, cw, title_h))
	y += title_h + 6.0
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.tex = load("res://assets/art/runtime/sins/%s_window.png" % sin)
	art.position = Vector2((W - aw) / 2.0, y) * pt_k
	art.size = Vector2(aw, ah) * pt_k
	layer.add_child(art)
	var edge := _Arch.new()
	edge.outline_only = true
	edge.edge = Kit.GOLD.darkened(0.2)
	edge.width = px(2)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.position = art.position
	edge.size = art.size
	layer.add_child(edge)
	y += ah + 12.0
	for k in words.size():
		var ab: Array = words[k]
		var r := Rect2(28, y, body_w, ph[k])
		var pn := _panel_at(layer, r, "inset_wood", Color(Kit.MUTED, 0.7))
		var cost: String = str(ab[1]).trim_suffix(".").to_upper()
		if cost == "":
			cost = "ALWAYS ON"
		var br := _badge(pn, cost, Vector2(r.size.x - 10.0, 10.0))
		_lbl(pn, str(ab[0]).to_upper(), 16, Kit.ink("ability"), Rect2(12, 10, br.position.x - 18.0, 24), true, HORIZONTAL_ALIGNMENT_LEFT)
		_para(pn, str(ab[2]), 16, Kit.ink("body"), Rect2(12, 40, r.size.x - 24.0, ph[k] - 46.0))
		y += ph[k] + 8.0
	_btn(layer, "close", "CLOSE", Rect2(16, H - 8.0 - close_h, cw, close_h))
	_note_size("sin_portrait_w", aw)
	_note_size("sin_portrait_h", ah)
	_note_size("sin_panels_h", total)
	_note_size("sin_fits", y <= H - 8.0 - close_h - 4.0)


# ---- the ledger: labeled rows, the roll's dice as icons, a big total

func _mock_ledger(host: Control, W: float, H: float) -> void:
	var said := _texts(host)
	var layer := _cover(host)
	var i: int = s.turn
	var lg := ledger(i)
	var cw: float = lay.table.size.x
	var x0: float = lay.table.position.x
	var rows := []   # [label, amount, note, dice?]
	rows.append(["Starting score" if _find_text(said, "From") == "" else "From", str(lg.from), "", false])
	for k in lg.rows.size():
		var nm: String = str(lg.rows[k][0])
		var amt: int = int(lg.rows[k][1])
		var note := ""
		var shown := _find_text(said, nm)
		# the note is the Garamond line after the row's own words in the real card
		var seen := false
		for t in said:
			if seen and not str(t[0]).begins_with("+") and not str(t[0]).begins_with("−") and not str(t[0]).is_valid_int():
				note = t[0]
				break
			if t[0] == shown or str(t[0]).begins_with(nm):
				seen = true
		if k == 0 and lg.note != "":
			note = lg.note if note == "" else note
		rows.append([nm, _sgn(amt), note, k == 0])
	var pad := 22.0
	var rw: float = cw - 2.0 * pad
	var hs := []
	var tot := 0.0
	for r in rows:
		var hh: float = 28.0 + (4.0 + _wrap_h(r[2], 16, rw - 8.0) if r[2] != "" else 0.0) + 10.0
		hs.append(hh)
		tot += hh
	var card_h: float = 30.0 + 40.0 + tot + 12.0 + 56.0 + 12.0 + 52.0 + 28.0
	var top: float = lay.table.end.y - card_h
	var pc := _panel_at(layer, Rect2(x0, top, cw, card_h), "panel_pewter", null, false)
	var y := 30.0
	_title_leaf(pc, "THIS TURN", 20, Rect2(0, y, cw, 30))
	y += 40.0
	for k in rows.size():
		var r: Array = rows[k]
		var lab_w: float = _text_w(r[0], 20, false)
		_lbl(pc, r[0], 20, Kit.ink("body"), Rect2(pad, y, rw, 28), false, HORIZONTAL_ALIGNMENT_LEFT)
		var amt_col: Color = DANGER if str(r[1]).begins_with("−") else Kit.ink("plate")
		_lbl(pc, r[1], 20, amt_col, Rect2(pad, y, rw, 28), true, HORIZONTAL_ALIGNMENT_RIGHT)
		if r[3]:
			var faces: Array = s.seats[i].last_roll
			var dx: float = pad + lab_w + 10.0
			for f in faces:
				var dd := _die(int(f), px(22))
				dd.position = Vector2(dx, y + 3.0) * pt_k
				dd.size = Vector2(22, 22) * pt_k
				pc.add_child(dd)
				dx += 25.0
			_note_size("ledger_dice_end", dx)
		y += 28.0
		if r[2] != "":
			_para(pc, r[2], 16, Kit.MUTED, Rect2(pad + 4.0, y + 4.0, rw - 8.0, hs[k]))
			y += 4.0 + _wrap_h(r[2], 16, rw - 8.0)
		y += 10.0
		if k < rows.size() - 1:
			_rule(pc, Rect2(pad, y - 5.0, rw, 0.5), Color(Kit.MUTED, 0.3))
	y += 6.0
	_rule(pc, Rect2(pad, y, rw, 1.0), Color(Kit.GOLD, 0.5))
	y += 6.0
	_lbl(pc, "NEW TOTAL" if false else "TOTAL", 20, Kit.ink("label"), Rect2(pad, y, rw, 56), true, HORIZONTAL_ALIGNMENT_LEFT)
	_lbl(pc, str(lg.total), 40, Kit.ink("score"), Rect2(pad, y, rw, 56), true, HORIZONTAL_ALIGNMENT_RIGHT)
	y += 56.0 + 12.0
	_btn(pc, "ledger_close", "CLOSE", Rect2(pad, y, rw, 52))
	_note_size("ledger_card_h", card_h)
	_note_size("ledger_top", top)


# ---- the match log: one small card per move, a bold who-and-what line

func _mock_log(host: Control, W: float, H: float) -> void:
	var said := _texts(host)
	var layer := _cover(host)
	var cw: float = W - 32.0
	_title_leaf(layer, "MATCH LOG", 20, Rect2(16, 8, cw, 30))
	var sub := _find_text(said, "Every move")
	var y := 44.0
	if sub != "":
		var sh: float = _wrap_h(sub, 16, cw)
		_para(layer, sub, 16, Kit.MUTED, Rect2(16, y, cw, sh), false, HORIZONTAL_ALIGNMENT_CENTER)
		y += sh + 10.0
	var bottom: float = H - 8.0 - 52.0 - 12.0
	var frame := _panel_at(layer, Rect2(16, y, cw, bottom - y), "panel_pewter", null, false)
	var iy := 28.0
	var iw: float = cw - 2.0 * 24.0
	var head := _find_text(said, "Sinners' Gambit")
	var cards := []
	if head != "":
		cards.append(["MATCH", head, ""])
	var es: Array = log.entries.duplicate()
	es.reverse()
	for e in es:
		var parts := ["%s, total %d" % [MatchLog.signed(int(e.delta)), int(e.total)]]
		for o in e.get("others", []):
			parts.append("%s %s, total %d" % [o[0], MatchLog.signed(int(o[1])), int(o[2])])
		cards.append(["R%d · %s" % [int(e.round), str(e.who).to_upper()], str(e.text).left(1).to_upper() + str(e.text).substr(1), "; ".join(parts)])
	var shown := 0
	for c in cards:
		var bh: float = _wrap_h(c[1], 16, iw - 20.0)
		var ch: float = 8.0 + 18.0 + 2.0 + bh + (2.0 + _wrap_h(c[2], 16, iw - 20.0) if c[2] != "" else 0.0) + 8.0
		if iy + ch > frame.size.y / pt_k - 28.0:
			break
		var cr := Rect2(24, iy, iw, ch)
		var cp := _panel_at(frame, cr, "inset_wood", Color(Kit.MUTED, 0.6))
		_lbl(cp, c[0], 13, Kit.ink("label"), Rect2(10, 8, iw - 20.0, 18), true, HORIZONTAL_ALIGNMENT_LEFT)
		_para(cp, c[1], 16, Kit.ink("body"), Rect2(10, 28, iw - 20.0, bh))
		if c[2] != "":
			_para(cp, c[2], 16, Kit.MUTED, Rect2(10, 30 + bh, iw - 20.0, ch - 30 - bh))
		iy += ch + 6.0
		shown += 1
	var half: float = (cw - 8.0) / 2.0
	_btn(layer, "copy", "COPY LOG", Rect2(16, H - 8.0 - 52.0, half, 52), false)
	_btn(layer, "close_log", "CLOSE", Rect2(16 + half + 8.0, H - 8.0 - 52.0, half, 52))
	_note_size("log_cards", shown)


# ---- the seat card: the portrait, the player's numbers as labeled tiles, the last roll in a tray

func _mock_seat(host: Control, W: float, H: float) -> void:
	var said := _texts(host)
	var layer := _cover(host)
	var name := ""
	var line := ""
	for t in said:
		if name == "" and str(t[0]).to_upper().begins_with("PLAYER") or (name == "" and t[1] is Label and t[1].get_theme_font_size("font_size") >= fpx(20)):
			name = t[0]
		elif line == "" and str(t[0]).contains(" · "):
			line = t[0]
	var i := 1
	for k in s.seats.size():
		if name.to_lower() == ("Player %d" % (k + 1)).to_lower() or name.to_lower() == str(seat_name(k)).to_lower():
			i = k
	var bits: PackedStringArray = line.split(" · ")
	var cw: float = lay.table.size.x
	var x0: float = lay.table.position.x
	var aw := 104.0
	var ah: float = aw / WINDOW_RATIO
	var ch: float = 26.0 + ah + 10.0 + 30.0 + 6.0 + 24.0 + 12.0 + 56.0 + 12.0 + 18.0 + 6.0 + 40.0 + 14.0 + 52.0 + 26.0
	var top: float = lay.table.position.y + (lay.table.size.y - ch) / 2.0
	var pc := _panel_at(layer, Rect2(x0, top, cw, ch), "panel_pewter", null, false)
	var y := 26.0
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.tex = load("res://assets/art/runtime/sins/%s_window.png" % s.seats[i].sin)
	art.position = Vector2((cw - aw) / 2.0, y) * pt_k
	art.size = Vector2(aw, ah) * pt_k
	pc.add_child(art)
	y += ah + 10.0
	_title_leaf(pc, name.to_upper(), 20, Rect2(0, y, cw, 30), SEAT_COLORS[i])
	y += 30.0 + 6.0
	_lbl(pc, bits[0] if bits.size() > 0 else "", 16, Kit.MUTED, Rect2(0, y, cw, 24), false)
	y += 24.0 + 12.0
	# the numbers as two tiles
	var tw: float = (cw - 2.0 * 26.0 - 8.0) / 2.0
	for k in 2:
		var src: String = bits[k + 1] if bits.size() > k + 1 else ""
		var num: String = src.split(" ")[0]
		var word: String = src.substr(num.length()).strip_edges().to_upper()
		var r := Rect2(26.0 + k * (tw + 8.0), y, tw, 56)
		var tp := _panel_at(pc, r, "inset_wood", Color(Kit.MUTED, 0.6))
		_lbl(tp, num, 20, Kit.ink("plate"), Rect2(0, 6, tw, 26))
		_lbl(tp, word, 13, Kit.ink("label"), Rect2(0, 32, tw, 18))
	y += 56.0 + 12.0
	_lbl(pc, _find_text(said, "LAST ROLL") if _find_text(said, "LAST ROLL") != "" else "LAST ROLL", 13, Kit.ink("label"), Rect2(0, y, cw, 18))
	y += 18.0 + 6.0
	var faces: Array = s.seats[i].last_roll
	var trw: float = maxf(120.0, faces.size() * 27.0 + 24.0)
	var tr := Rect2((cw - trw) / 2.0, y, trw, 40)
	var tp2 := _panel_at(pc, tr, "inset_wood", Color(Kit.MUTED, 0.6))
	var dx: float = (trw - (faces.size() * 27.0 - 3.0)) / 2.0
	for f in faces:
		var dd := _die(int(f), px(24))
		dd.position = Vector2(dx, 8) * pt_k
		dd.size = Vector2(24, 24) * pt_k
		tp2.add_child(dd)
		dx += 27.0
	y += 40.0 + 14.0
	var half: float = (cw - 2.0 * 26.0 - 8.0) / 2.0
	_btn(pc, "seat_sin", "SIN CARD", Rect2(26, y, half, 52), false)
	_btn(pc, "seat_close", "CLOSE", Rect2(26 + half + 8.0, y, half, 52))
	_note_size("seat_card_h", ch)


# ---- pass the phone: the title on a rule, the portrait in an arch frame

func _mock_pass(W: float, H: float) -> void:
	var said := _texts(page)
	var name := ""
	var line := ""
	var lead := _find_text(said, "Pass the phone")
	for t in said:
		var tx: String = t[0]
		if tx.to_upper().begins_with("PLAYER") and name == "":
			name = tx
		elif tx.contains(" points") and line == "":
			line = tx
	if lead == "" or name == "":
		return
	var i: int = s.turn
	# hide the page's own title, window, name and line; keep Menu, Test notes and the button
	for t in said:
		var tx: String = t[0]
		if tx == lead or tx == name or tx == line:
			t[1].visible = false
	for c in page.find_children("*", "", true, false):
		if c is _Arch or (c is CenterContainer and c.get_child_count() > 0 and c.get_child(0) is _Arch):
			c.visible = false
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.size = size
	page.add_child(layer)
	var y: float = 96.0
	_title_leaf(layer, lead.to_upper(), 20, Rect2(16, y, W - 32.0, 30))
	y += 34.0
	_rule(layer, Rect2(W / 2.0 - 60.0, y, 120.0, 1.0), Color(Kit.GOLD, 0.6))
	y += 18.0
	var aw: float = minf(W * 0.62, 240.0)
	var ah: float = aw / WINDOW_RATIO
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.tex = load("res://assets/art/runtime/sins/%s_window.png" % s.seats[i].sin)
	art.position = Vector2((W - aw) / 2.0, y) * pt_k
	art.size = Vector2(aw, ah) * pt_k
	layer.add_child(art)
	var edge := _Arch.new()
	edge.outline_only = true
	edge.edge = Kit.GOLD.darkened(0.15)
	edge.width = px(3)
	edge.glow = true
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.position = art.position - Vector2(4, 4) * pt_k
	edge.size = art.size + Vector2(8, 8) * pt_k
	layer.add_child(edge)
	y += ah + 18.0
	_title_leaf(layer, name.to_upper(), 40, Rect2(16, y, W - 32.0, 48), SEAT_COLORS[i])
	y += 52.0
	_lbl(layer, line, 20, Kit.MUTED, Rect2(16, y, W - 32.0, 28), false)
	_note_size("pass_portrait_w", aw)


# ---- Test notes: each section in its own framed panel, the lead phrase bold over its sentence

func _mock_notes(host: Control, W: float, H: float) -> void:
	var said := _texts(host)
	var layer := _cover(host)
	var f := FileAccess.open(NOTES_FILE, FileAccess.READ)
	var items: Array = notes_items(f.get_as_text()) if f != null else []
	var cw: float = W - 32.0
	_title_leaf(layer, "TEST NOTES", 20, Rect2(16, 8, cw, 30))
	var y := 42.0
	if not items.is_empty() and items[0].kind == "head":
		_lbl(layer, str(items[0].words).to_upper(), 13, Kit.ink("label"), Rect2(16, y, cw, 18))
		y += 26.0
	var limit: float = H - 8.0 - 52.0 - 8.0 - 44.0 - 12.0
	var pw: float = cw
	var iw: float = pw - 24.0
	var sec_y := -1.0
	var sec_panel: Control = null
	var k := 1
	var shown := 0
	while k < items.size():
		var it: Dictionary = items[k]
		if it.kind == "label":
			# measure the section
			var hh := 10.0 + 22.0
			var j := k + 1
			while j < items.size() and items[j].kind != "label":
				var t: Dictionary = items[j]
				hh += (20.0 if str(t.lead) != "" else 0.0) + _wrap_h(str(t.words), 16, iw - 14.0) + 8.0
				j += 1
			hh += 4.0
			if y + hh > limit:
				break
			var pn := _panel_at(layer, Rect2(16, y, pw, hh), "inset_wood", Color(Kit.MUTED, 0.6))
			_lbl(pn, str(it.words).to_upper(), 16, Kit.ink("label"), Rect2(12, 10, iw, 22), true, HORIZONTAL_ALIGNMENT_LEFT)
			var iy := 10.0 + 22.0 + 2.0
			for m in range(k + 1, j):
				var t: Dictionary = items[m]
				if str(t.lead) != "":
					_lbl(pn, str(t.lead).to_upper(), 13, Kit.ink("label").lightened(0.15), Rect2(14, iy, iw - 14.0, 20), true, HORIZONTAL_ALIGNMENT_LEFT)
					iy += 20.0
				var bh: float = _wrap_h(str(t.words), 16, iw - 14.0)
				_para(pn, str(t.words), 16, Kit.ink("body"), Rect2(14, iy, iw - 14.0, bh))
				iy += bh + 8.0
				shown += 1
			y += hh + 8.0
			k = j
		else:
			k += 1
	_btn(layer, "perf", "PERFORMANCE READOUT: OFF", Rect2(16, H - 8.0 - 52.0 - 8.0 - 44.0, cw, 44), false)
	_btn(layer, "notes_close", "CLOSE", Rect2(16, H - 8.0 - 52.0, cw, 52))
	_note_size("notes_items_shown", shown)
	_note_size("notes_items_all", items.size())


# ---- on the felt: Hubris's meter, Bite's framed rows, Strike's two tiles

func _mock_felt_cards() -> void:
	var ui: Control = page.get_node("controls")
	var t := _table_node()
	var bar_end: float = lay.table.position.y + MK_SEAT_MORE + report.get("frame_rim_pt", 12.0) + MK_BAR_PAD + report.get("bar_h", 90.0)
	var area := Rect2(lay.table.position.x, bar_end + 6.0, lay.table.size.x, lay.hint.end.y - bar_end - 6.0)
	for c in ui.get_children():
		if not (c is Control) or not c.visible:
			continue
		var pewter: bool = c.has_meta("piece") and str(c.get_meta("piece")) == "panel_pewter"
		for g in c.find_children("*", "", true, false):
			if g.has_meta("piece") and str(g.get_meta("piece")) == "panel_pewter":
				pewter = true
		var said := _texts(c)
		if said.is_empty():
			continue
		var first: String = said[0][0]
		if not pewter and not (_find_text(said, "Lose") != "" or _find_text(said, "Pay") != ""):
			continue
		var cover: bool = card_opt == "cover"
		report["card_opt"] = card_opt
		report["band_room"] = band_rect.size.y + 8.0
		if first.to_upper() == "HUBRIS":
			c.visible = false
			if cover:
				_mock_hubris(ui, area, said)
			else:
				_fit_hubris(ui, said)
		elif first.contains("·"):
			c.visible = false
			if cover:
				_mock_targets(ui, area, said)
			else:
				_fit_targets(ui, said)
		elif _find_text(said, "Lose") != "" or _find_text(said, "Pay") != "":
			c.visible = false
			if cover:
				_mock_choice(ui, area, said)
			else:
				_fit_choice(ui, said)


## The framed strip under the felt saying these lines (Garamond 16, at most two in its 44), each [words, color]:
## the hint's own strip if it is up, else one at the hint's place.
func _strip_say(ui: Control, lines: Array) -> void:
	var r: Rect2 = lay.hint
	if hint_box == null or not is_instance_valid(hint_box):
		hint_box = _panel_at(ui, r, "inset_wood", Color(Kit.MUTED, 0.6))
	else:
		r = Rect2(hint_box.position / pt_k, hint_box.size / pt_k)
	if title != null and is_instance_valid(title):
		title.add_theme_color_override("font_color", Color(0, 0, 0, 0))
	var lh := _line_h()
	var y0: float = (r.size.y - lines.size() * lh) / 2.0
	if lines.size() == 1 and _lines(str(lines[0][0]), r.size.x - 20.0) > 1:
		# one sentence that wraps: its lines centered in the strip (two fit its 44)
		var n: int = _lines(str(lines[0][0]), r.size.x - 20.0)
		_para(hint_box, str(lines[0][0]), 16, lines[0][1], Rect2(10, (r.size.y - n * lh) / 2.0, r.size.x - 20.0, n * lh), false, HORIZONTAL_ALIGNMENT_CENTER)
		report["strip_wrapped_lines"] = n
		report["strip_w"] = r.size.x - 20.0
		return
	for k in lines.size():
		_lbl(hint_box, str(lines[k][0]), 16, lines[k][1], Rect2(10, y0 + k * lh, r.size.x - 20.0, lh), false)
		report["strip_line_%d_w" % k] = _text_w(str(lines[k][0]), 16, false)
	report["strip_w"] = r.size.x - 20.0


func _hubris_words(said: Array) -> Dictionary:
	var beat: String = said[1][0] if said.size() > 1 else ""
	var win: String = _find_text(said, "About") if said.size() > 2 else ""
	var lose := ""
	for t in said:
		if str(t[0]).begins_with("About") and t[0] != win:
			lose = t[0]
	for t in said:
		if str(t[0]).begins_with("Under") or str(t[0]).begins_with("Over"):
			if win == "":
				win = t[0]
			elif lose == "":
				lose = t[0]
	var n := 0
	var m := RegEx.new()
	m.compile("(\\d+) in 10")
	var mm := m.search(win)
	if mm != null:
		n = int(mm.get_string(1))
	var cut: int = beat.find(" (")
	return {"big": beat.substr(0, cut).to_upper() if cut > 0 else beat, "rest": beat.substr(cut + 1) if cut > 0 else "", "win": win, "lose": lose, "n": n}


## Hubris with the dice in view: BEAT n, the rest of its sentence and the ten-step meter in the band between the score
## bar and the dice; the two odds lines in the strip under the felt.
func _fit_hubris(ui: Control, said: Array) -> void:
	var hw := _hubris_words(said)
	var w: float = band_rect.size.x
	var need := 60.0
	var hh: float = minf(need, band_rect.size.y)
	var r := Rect2(band_rect.position.x, band_rect.position.y + (band_rect.size.y - hh) / 2.0, w, hh)
	var pc := _panel_at(ui, r, "inset_wood", Color(Kit.MUTED, 0.7))
	_lbl(pc, hw.big, 20, Kit.ink("score"), Rect2(0, 3, w, 24))
	_lbl(pc, hw.rest, 16, Kit.ink("body"), Rect2(8, 26, w - 16.0, 20), false)
	var mx := 24.0
	var mw: float = w - 2.0 * mx
	var track := ColorRect.new()
	track.color = Color(0, 0, 0, 0.5)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.position = Vector2(mx, 47) * pt_k
	track.size = Vector2(mw, 9) * pt_k
	pc.add_child(track)
	var fill := ColorRect.new()
	fill.color = Kit.GOLD
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.size = Vector2(mw * hw.n / 10.0, 9) * pt_k
	track.add_child(fill)
	for k in range(1, 10):
		_vrule(track, mw * k / 10.0, 0, 9, Color(0, 0, 0, 0.6))
	_strip_say(ui, [[hw.win, Kit.GOLD], [hw.lose, Kit.ink("body")]])
	_note_size("hubris_fit_need", need)
	_note_size("hubris_fit_h", hh)
	_note_size("hubris_rest_w", _text_w(hw.rest, 16, false))
	_note_size("hubris_fit_w", w - 16.0)


func _target_rows(said: Array) -> Dictionary:
	var sentence := ""
	var rows := []
	var rx := RegEx.new()
	rx.compile("^(P\\d|[^·]+) · (\\d+)$")
	var k := 1
	while k < said.size():
		var tx: String = said[k][0]
		if rx.search(tx) != null:
			var words: String = said[k + 1][0] if k + 1 < said.size() and rx.search(str(said[k + 1][0])) == null else ""
			rows.append([tx, words])
			k += 2 if words != "" else 1
			continue
		if sentence == "" and rows.is_empty():
			sentence = tx
		k += 1
	return {"head": said[0][0], "sentence": sentence, "rows": rows}


## The target card with the dice in view: the card's title as a label and one tile a target side by side in the band
## (name and points over what picking does; the whole tile is the button, so the word PICK goes).
func _fit_targets(ui: Control, said: Array) -> void:
	var tw0 := _target_rows(said)
	var rows: Array = tw0.rows
	var w: float = band_rect.size.x
	var head_h: float = 20.0 if band_rect.size.y >= 64.0 else 0.0
	var th := 44.0
	var all: float = head_h + th
	var y: float = band_rect.position.y + maxf(0.0, (band_rect.size.y - all) / 2.0)
	if head_h > 0.0:
		_lbl(ui, str(tw0.head).to_upper(), 13, Kit.ink("label"), Rect2(band_rect.position.x, y, w, 16))
	y += head_h
	var n: int = maxi(1, rows.size())
	var gap := 6.0
	var tw: float = minf(150.0, (w - (n - 1) * gap) / n)
	var x: float = band_rect.position.x + (w - (n * tw + (n - 1) * gap)) / 2.0
	var widest := 0.0
	for r in rows:
		var m := RegEx.new()
		m.compile("^P(\\d)")
		var mm := m.search(r[0])
		var si: int = int(mm.get_string(1)) - 1 if mm != null else 0
		var tp := _panel_at(ui, Rect2(x, y, tw, th), "inset_wood", SEAT_COLORS[si])
		_lbl(tp, r[0], 16, SEAT_COLORS[si], Rect2(4, 3, tw - 8.0, 20))
		_lbl(tp, r[1], 16, Kit.ink("body"), Rect2(4, 22, tw - 8.0, 20), false)
		widest = maxf(widest, maxf(_text_w(r[0], 16), _text_w(r[1], 16, false)))
		x += tw + gap
	if str(tw0.sentence) != "":
		_strip_say(ui, [[tw0.sentence, Kit.ink("body")]])
	_note_size("target_rows", rows.size())
	_note_size("target_tile", Vector2(tw, th))
	_note_size("target_tile_widest_text", widest)
	_note_size("target_head_shown", head_h > 0.0)
	_note_size("target_fit_need", all)


## Strike's and Cut a Deal's choice with the dice in view: the chooser and the two choices as 44 pt tiles in the band,
## the sentence staying in the strip under the felt (today's placement, in the kit's frames).
func _fit_choice(ui: Control, said: Array) -> void:
	var who: String = said[0][0]
	var opts := []
	for k in range(1, said.size()):
		var tx: String = said[k][0]
		if tx.to_lower().begins_with("for ") and not opts.is_empty():
			opts[opts.size() - 1][1] = tx
		else:
			opts.append([tx, ""])
	var si := 0
	for k in s.seats.size():
		if who.to_upper() == ("P%d" % (k + 1)) or who.to_lower() == str(seat_name(k)).to_lower():
			si = k
	var th := 44.0
	var y: float = band_rect.position.y + maxf(0.0, (band_rect.size.y - th) / 2.0)
	var who_w: float = _text_w(who, 16) + 12.0
	var ws := []
	var sum := who_w
	for k in mini(2, opts.size()):
		var ww: float = maxf(80.0, maxf(_text_w(str(opts[k][0]).to_upper(), 16), _text_w(opts[k][1], 16, false)) + 24.0)
		ws.append(ww)
		sum += ww + 8.0
	var x: float = band_rect.position.x + (band_rect.size.x - sum) / 2.0
	_lbl(ui, who, 16, SEAT_COLORS[si], Rect2(x, y, who_w, th))
	x += who_w + 8.0
	for k in ws.size():
		var tp := _panel_at(ui, Rect2(x, y, ws[k], th), "inset_wood", SEAT_COLORS[si])
		var main: String = str(opts[k][0]).to_upper()
		if opts[k][1] == "":
			_lbl(tp, main, 16, Kit.ink("ability"), Rect2(4, 0, ws[k] - 8.0, th))
		else:
			_lbl(tp, main, 16, Kit.ink("ability"), Rect2(4, 3, ws[k] - 8.0, 20))
			_lbl(tp, opts[k][1], 16, Kit.ink("body"), Rect2(4, 22, ws[k] - 8.0, 20), false)
		x += ws[k] + 8.0
	_note_size("choice_tiles", ws)
	_note_size("choice_tile_h", th)
	_note_size("choice_row_w", sum)
	_note_size("choice_room_w", band_rect.size.x)


func _mock_hubris(ui: Control, area: Rect2, said: Array) -> void:
	var beat: String = said[1][0] if said.size() > 1 else ""
	var win: String = _find_text(said, "About") if said.size() > 2 else ""
	var lose := ""
	for t in said:
		if str(t[0]).begins_with("About") and t[0] != win:
			lose = t[0]
	for t in said:
		if str(t[0]).begins_with("Under") or str(t[0]).begins_with("Over"):
			if win == "":
				win = t[0]
			elif lose == "":
				lose = t[0]
	var n := 0
	var m := RegEx.new()
	m.compile("(\\d+) in 10")
	var mm := m.search(win)
	if mm != null:
		n = int(mm.get_string(1))
	var cut: int = beat.find(" (")
	var big: String = beat.substr(0, cut).to_upper() if cut > 0 else beat
	var rest: String = beat.substr(cut + 1) if cut > 0 else ""
	var pc := _panel_at(ui, area, "panel_pewter", null, false)
	var w: float = area.size.x
	var y := 26.0
	_title_leaf(pc, "HUBRIS", 20, Rect2(0, y, w, 26))
	y += 30.0
	_lbl(pc, big, 40, Kit.ink("score"), Rect2(0, y, w, 46))
	y += 46.0
	_lbl(pc, rest, 16, Kit.ink("body"), Rect2(28, y, w - 56.0, 22), false)
	y += 30.0
	# the meter: ten steps, the chance to win filled gold from the left
	var mx := 36.0
	var mw: float = w - 2.0 * mx
	var track := _panel_at(pc, Rect2(mx, y, mw, 22), "inset_wood", Color(Kit.MUTED, 0.7))
	var fill := ColorRect.new()
	fill.color = Kit.GOLD
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.position = Vector2(4, 4) * pt_k
	fill.size = Vector2((mw - 8.0) * n / 10.0, 14) * pt_k
	track.add_child(fill)
	for k in range(1, 10):
		_vrule(track, 4.0 + (mw - 8.0) * k / 10.0, 4, 18, Color(0, 0, 0, 0.55))
	y += 30.0
	var hw: float = (mw - 8.0) / 2.0
	var wl := _para(pc, win, 16, Kit.GOLD, Rect2(mx, y, hw, 60))
	var ll := _para(pc, lose, 16, Kit.ink("body"), Rect2(mx + hw + 8.0, y, hw, 60), false, HORIZONTAL_ALIGNMENT_RIGHT)
	_note_size("hubris_lines_h", maxf(_wrap_h(win, 16, hw), _wrap_h(lose, 16, hw)))
	_note_size("hubris_card_h", area.size.y)
	_note_size("hubris_need", y + maxf(_wrap_h(win, 16, hw), _wrap_h(lose, 16, hw)) + 26.0)


func _mock_targets(ui: Control, area: Rect2, said: Array) -> void:
	var head: String = said[0][0]
	var sentence := ""
	var rows := []
	var rx := RegEx.new()
	rx.compile("^(P\\d|[^·]+) · (\\d+)$")
	var k := 1
	while k < said.size():
		var tx: String = said[k][0]
		if rx.search(tx) != null:
			var words: String = said[k + 1][0] if k + 1 < said.size() and rx.search(str(said[k + 1][0])) == null else ""
			rows.append([tx, words, "PICK"])
			k += 2 if words != "" else 1
			continue
		if sentence == "" and rows.is_empty():
			sentence = tx
		k += 1
	var pc := _panel_at(ui, area, "panel_pewter", null, false)
	var w: float = area.size.x
	var y := 26.0
	_title_leaf(pc, head.to_upper(), 20, Rect2(0, y, w, 26))
	y += 30.0
	if sentence != "":
		var sh: float = _wrap_h(sentence, 16, w - 56.0)
		_para(pc, sentence, 16, Kit.ink("body"), Rect2(28, y, w - 56.0, sh), false, HORIZONTAL_ALIGNMENT_CENTER)
		y += sh + 6.0
	var rh := 52.0
	var room: float = area.size.y - y - 24.0
	if rows.size() * (rh + 6.0) > room:
		rh = maxf(44.0, room / maxf(1, rows.size()) - 6.0)
	for r in rows:
		var m := RegEx.new()
		m.compile("^P(\\d)")
		var mm := m.search(r[0])
		var si: int = int(mm.get_string(1)) - 1 if mm != null else 0
		var rr := Rect2(22, y, w - 44.0, rh)
		var rp := _panel_at(pc, rr, "inset_wood", Color(Kit.MUTED, 0.6))
		var art := _Arch.new()
		art.tex = load("res://assets/art/runtime/sins/%s_window.png" % s.seats[si].sin)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var aw: float = (rh - 10.0) * WINDOW_RATIO
		art.position = Vector2(8, 5) * pt_k
		art.size = Vector2(aw, rh - 10.0) * pt_k
		rp.add_child(art)
		_lbl(rp, r[0], 16, SEAT_COLORS[si], Rect2(16 + aw, 4, rr.size.x - aw - 110.0, 22), true, HORIZONTAL_ALIGNMENT_LEFT)
		_lbl(rp, r[1], 16, Kit.ink("body"), Rect2(16 + aw, 24, rr.size.x - aw - 110.0, 22), false, HORIZONTAL_ALIGNMENT_LEFT)
		_frame_button(rp, "mock_pick%d" % si, r[2], func(): pass, Rect2(rr.size.x - 92.0, (rh - 44.0) / 2.0, 84, 44), true, "pill_pewter")
		y += rh + 6.0
	_note_size("target_rows", rows.size())
	_note_size("target_row_h", rh)
	_note_size("target_need", y + 20.0)
	_note_size("target_card_h", area.size.y)


func _mock_choice(ui: Control, area: Rect2, said: Array) -> void:
	var who: String = said[0][0]
	var opts := []
	for k in range(1, said.size()):
		var tx: String = said[k][0]
		if tx.to_lower().begins_with("for ") and not opts.is_empty():
			opts[opts.size() - 1][1] = tx
		else:
			opts.append([tx, ""])
	var head: String = title.text if title != null else ""
	var pc := _panel_at(ui, area, "panel_pewter", null, false)
	var w: float = area.size.x
	var y := 24.0
	var hh: float = _wrap_h(head.to_upper(), 16, w - 56.0, true)
	_para(pc, head.to_upper(), 16, Kit.ink("label"), Rect2(28, y, w - 56.0, hh), true, HORIZONTAL_ALIGNMENT_CENTER)
	y += hh + 8.0
	var si := 0
	for k in s.seats.size():
		if who.to_upper() == ("P%d" % (k + 1)) or who.to_lower() == str(seat_name(k)).to_lower():
			si = k
	_lbl(pc, who, 16, SEAT_COLORS[si], Rect2(0, y, w, 22))
	y += 28.0
	var gap := 10.0
	var tw: float = (w - 56.0 - gap) / 2.0
	var th: float = minf(96.0, area.size.y - y - 24.0)
	for k in mini(2, opts.size()):
		var r := Rect2(28 + k * (tw + gap), y, tw, th)
		var tp := _panel_at(pc, r, "inset_wood", SEAT_COLORS[si])
		var main: String = str(opts[k][0]).to_upper()
		var sub: String = opts[k][1]
		if sub == "":
			_lbl(tp, main, 20, Kit.ink("ability"), Rect2(6, 0, tw - 12.0, th))
		else:
			_lbl(tp, main, 20, Kit.ink("ability"), Rect2(6, th / 2.0 - 30.0, tw - 12.0, 28))
			_para(tp, sub, 16, Kit.ink("body"), Rect2(10, th / 2.0, tw - 20.0, th / 2.0 - 4.0), false, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_color", Color(0, 0, 0, 0))
	_note_size("choice_tile", Vector2(tw, th))
	_note_size("choice_card_h", area.size.y)

## Part of the table screen. This file: where everything on the match page stands (Ben, 2026-12-29: "Every single image,
## row, piece of text, button, and VFX particle must be evenly spaced"; his cards "Share the space (Recommended)", "Even
## within each box (Recommended)", "Yes, that look (Recommended)", "Makes room (Recommended)", "Slide smoothly
## (Recommended)", "Beside Roll (Recommended)"), and how it slides there.
## - _frames(true) (turn_board.gd) gives the sizes; _match_frames spreads them: in a column all gaps are equal and fill its
##   height, the board's inside included. Upright: the round's sign, the players, [the row under them], [the board: its rim,
##   the score bar, [what stands over the dice], the dice, its rim], the message, the abilities, the big button. Sideways: a
##   column each side. What is in brackets counts only while it is there (_page_needs).
## - the pass, win and other pages, and the full cards, keep _frames().
## - every piece is put down by _place, so _settle_page can put it down again when what is on the page changes with no
##   redraw, and _slide can move it there: its real place is the new one at once (taps and flying dice go to it), only its
##   picture glides (Control.offset_transform_*, visual only).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> even_page -> turn_board; ui/table_screen.gd is the last link. ui/table/turn_board.gd extends this file.
extends "res://ui/table/turn_seats.gd"

const WIN_GAP := 12.0             # a portrait to the panel under it (Ben's card "12 points, End turn lower (Recommended)", 2027-01-02)
const WIN_GAP_AROUND := 8.0       # ... with the table in the middle, the unfolded Duo on its side (his card "8 points (Recommended)", 2027-01-02): a label stands between two players there
const FOOT_GAP := 8.0             # the big button to the foot of the safe area, where the strip under that is thin (_foot_gap)
const FRAME_ROOM := 5.0           # the least between the big button and the painted frame
const UNIT_GAP := 14.0 / 3.0     # inside a player's panel, UNIT_PANEL tall (its foot meets the line's under the active plate)
const UNIT_PANEL := SEAT_PAD + PLATE_H + SEAT_PAD + RIBBON_GAP + RIBBON_H   # 60
const LINE_GAP := 12.0           # between the drawn lines of the longest Sin's ability box
const SAME_GAP := 0.5             # two lines of one sentence in the ability box: this part of a gap (Ben's card "A little closer (Recommended)", 2027-01-02)
const LINE_GAP_SHORT := 5.0      # ... on a low sideways screen, so the gaps outside the box keep their room
const PICK_LEAST := 226.0        # the player card: three rows, 18 clear at its top and foot
const UNDER_LEAST := 2.0
@export var SLIDE_S := 0.25      # the glide to new places (Ben's card "Slide smoothly (Recommended)": "in a fraction of a second")

var places := {}                 # what stands on the page: name -> [node, where: Callable() -> Rect2 (its parent's points)]
var places_key := ""             # ... and the page they are of
var room_for := ""               # what a moment has the page make room for: "laugh" (the Master at 1000), "free" (FREE)
var card_here := false           # a choice card is on the board
var master_here := false         # the Master stands on the board, watching an escape roll
var page_el := {}                # what the page made room for last (_page_needs)
var slide_tw: Tween
var out_gaps := {}               # the gaps of the last layout, by column (the tests read them)
var box_memo := {}


# ---- what is on the page

## What the page has to make room for now: row (a tag, a result or a Spark button under the portraits), low (the table in the
## middle: the sides, by x, whose lower player has one) and extra, what stands on the board over or in place of the dice:
## "card", "pick" (a player to pick, upright), "toll" (the price of a trip to Purgatory), "purg" (PURGATORY), "watch" (the
## Master watching an escape roll), "cover" (a card over the whole board: a Sin's awakening, Danse Macabre's or Hubris's), "laugh" (he laughs at 1000, and DANSE MACABRE or TAKES THE LEAD after him) or "free".
## under: how far a tag hangs under the dice (_under_dice), points. tall: how tall Danse Macabre's card is (_awaken_tall), points.
## While dice are in the air nothing they decide shows here (Ben's card: the screen moves "only after the dice land").
func _page_needs() -> Dictionary:
	var el := {"row": false, "low": [], "extra": "", "under": _under_dice()}
	for i in s.seats.size():
		if _row_shows(_strip_says(i, _arm_info(i), s.turn)):
			el.row = true
			if lay.around and i >= 2 and not el.low.has(lay.cols[i].column.position.x):
				el.low.append(lay.cols[i].column.position.x)
	var p = s.seats[s.turn]
	if room_for != "":
		el.extra = room_for
	elif card_here:
		el.extra = "card"
	elif not lay.side_col and (_awaken_on() or (s.phase == Rules.FATE and not act.is_empty() and act.by == s.turn and act_key() == "hubris")):
		el.extra = "cover"
		if _awaken_on() and _awaken_kind() == "danse":
			el["tall"] = _awaken_tall()
	elif felt_target and not lay.side_col:
		el.extra = "pick"
	elif not holding and _toll_shows():
		el.extra = "toll"
	elif not holding and p.purgatory and s.phase == Rules.END:
		el.extra = "purg"
	elif master_here:
		el.extra = "watch"
	return el


## Is there room for a tag's row with the player card on the board? Not on a low upright screen (the folded Duo, small iPad
## windows): the card would be under PICK_LEAST, or the page's gaps under UNDER_LEAST.
func _tag_beside_pick() -> bool:
	var f := _frames(true)
	return f.side_col or f.around or _pick_room(f, 1) >= PICK_LEAST


## The most the player card can take on an upright page (f: _frames), points, with this many rows under the portraits and
## the page's gaps at UNDER_LEAST.
func _pick_room(f: Dictionary, rows: int) -> float:
	var above: float = 0.0 if f.around else f.cols[0].window.size.y + WIN_GAP + UNIT_PANEL + f.cols[0].strip.size.y * rows
	var above_n: int = 0 if f.around else 1 + rows
	return f.h - _foot_gap(f) - f.bar.end.y - above - (RIM_PT if f.roomy else RIM_TIGHT_PT) - f.t_bar.size.y - f.tokens.size.y - f.bottom.size.y - UNDER_LEAST * float(5 + above_n)


## How far under the dice the lowest tag on them reaches, points: a borrowed die's (there before its roll too, so nothing moves
## at the throw) or the die Feast is about to take; 0 for none.
func _under_dice() -> float:
	var was := pt_on
	pt_on = true
	var low := 0.0
	if s.loans.any(func(l): return l.taker == s.turn and not l.get("fresh", false)):
		low = 2.0 + LOAN_TAG_GAP + _loan_tag_h("P1") / pt_k
	if not act.is_empty() and act.by == s.turn and act_key() == "feast" and s.phase != Rules.FATE:
		low = maxf(low, FEAST_TAG_GAP + _feast_tag_h() / pt_k)
	pt_on = was
	return low


## Is the price of a trip to Purgatory asked on the board now (its buttons in, not waiting for the Master to go)?
func _toll_shows() -> bool:
	return toll_row != null and is_instance_valid(toll_row) and not toll_row.is_queued_for_deletion() and not toll_row.has_meta("waits")


## Will this page ask it from the start (_toll_choice, with nothing it waits for)?
func _toll_at_once(up: bool, target: bool) -> bool:
	return Rules.owes(s) and not up and not target and act.is_empty() and not spark_beat and not holding \
		and not _master_kind(s.turn) in ["fall", "fail"]


## The match page's frames as they will be with what ("purg", "laugh", "free") on the board, the dice down: a moment places
## what it shows by them before the page has made room.
func _page_with(what: String) -> Dictionary:
	var now := [holding, room_for]
	var gaps := out_gaps
	holding = false
	room_for = what
	var f := _match_frames(_page_needs())
	holding = now[0]
	room_for = now[1]
	out_gaps = gaps
	return f


# ---- where it stands

## The big button ends where the safe area does on a phone: the strip kept for the home bar holds it clear of the painted
## frame by itself. An iPad's strip is thinner than that, and with the table in the middle (the unfolded Duo on its side)
## a lower player's tag needs the room under them: there the page keeps FOOT_GAP.
func _foot_gap(f: Dictionary) -> float:
	return 0.0 if not f.around and safe_b / pt_k >= CURTAIN_PT.x + FRAME_ROOM else FOOT_GAP


## A portrait to the panel under it.
func _win_gap(f: Dictionary) -> float:
	return WIN_GAP_AROUND if f.around else WIN_GAP


## The match page's frames for what is on it (el: _page_needs).
func _match_frames(el: Dictionary) -> Dictionary:
	var f: Dictionary = _frames(true)
	out_gaps = {}
	var top: float = f.bar.position.y
	var foot: float = f.h - _foot_gap(f)
	var wh: float = f.cols[0].window.size.y
	var unit: float = wh + _win_gap(f) + UNIT_PANEL
	var rows: int = 1 if el.row else 0
	var row: float = f.cols[0].strip.size.y * rows
	var rim: float = RIM_PT if f.roomy else RIM_TIGHT_PT
	var bar_h: float = f.t_bar.size.y
	if f.land and not f.around and f.roomy:
		f.die = _room_die(f.table.size.x, f.t_bar.size.x, INF)
	var die_h: float = f.die
	# what stands on the board keeps the size _frames gives it room for: the Master, the price's buttons, the player card
	var band: float = f.t_mid.size.y
	f.master_h = [bar_h + band - MASTER_GAP_PT, band - 2.0 * MASTER_GAP_PT]   # from the score bar's top, and under the bar
	var toll_h: float = f.t_dice.end.y - f.t_mid.position.y - (TOLL_CLEAR / 2.0 if f.t_mid.size.y < TOLL_LOW else TOLL_CLEAR)
	var pick_h: float = maxf(PICK_LEAST, f.hint.end.y - (f.table.position.y + f.t_bar.end.y + BAND_DICE_GAP))
	var need := 0.0
	match el.extra:
		"card":
			need = _band_h()
		"purg", "free":
			need = float(_purg_cap_ink()[1])
		"laugh", "watch":
			need = maxf(0.0, f.master_h[1])
		"toll":
			die_h = toll_h
	var more: int = 1 if need > 0.0 else 0
	var pick: bool = el.extra == "pick"
	var inside: float = 2.0 * rim + bar_h + die_h + need
	var g: float
	# a tag under the dice is part of their row; where that would leave the page's gaps under UNDER_LEAST (a low screen with
	# a card on the board too) the tag has what is left, and its foot hangs over the board's rim
	if el.extra == "cover":
		# the card lies over the board, which stays as tall as _frames makes it for that, or as the card is where that is more
		# (Ben's card "Make it even (Recommended)", 2026-12-30); the rest shares what is left, UNDER_LEAST each at least
		var out: float = foot - f.bar.end.y - (0.0 if f.around else unit + row) - f.hint.size.y - f.tokens.size.y - f.bottom.size.y
		var n_out: int = 4 + (0 if f.around else 1 + rows)
		var board: float = maxf(f.table.size.y, minf(float(el.get("tall", 0.0)), out - UNDER_LEAST * n_out))
		var g_out: float = (out - board) / float(n_out)
		need = maxf(0.0, board - 2.0 * rim - bar_h - die_h - 4.0 * g_out)
		more = 1 if need > 0.0 else 0
		inside += need
	var under: float = 0.0 if pick or el.extra == "toll" else float(el.get("under", 0.0))
	if f.side_col:
		var box_h: float = _box_h(f)
		var gr: float = (foot - f.bar.end.y - box_h - f.hint.size.y - f.tokens.size.y - f.bottom.size.y) / 4.0
		f.side_box = Rect2(f.bar.position.x, f.bar.end.y + gr, f.bar.size.x, box_h)
		f.hint.position.y = f.side_box.end.y + gr
		f.tokens.position.y = f.hint.end.y + gr
		f.bottom.position.y = f.tokens.end.y + gr
		f.side_gap = gr
		out_gaps["right column"] = gr
		under = minf(under, maxf(0.0, foot - top - unit - row - inside - UNDER_LEAST * float(4 + rows + more)))
		inside += under
		g = (foot - top - unit - row - inside) / float(4 + rows + more)
		f.seats = Rect2(f.seats.position.x, top, f.seats.size.x, unit + row + rows * g)
		f.table.position.y = f.seats.end.y + g
	else:
		var above: float = 0.0 if f.around else unit + row
		var above_n: int = 0 if f.around else 1 + rows
		var ctl: float = f.tokens.size.y + f.bottom.size.y
		if pick:
			pick_h = clampf(_pick_room(f, rows), PICK_LEAST, pick_h)
			g = (foot - f.bar.end.y - above - rim - bar_h - pick_h - ctl) / float(5 + above_n)
		else:
			under = minf(under, maxf(0.0, foot - f.bar.end.y - above - inside - f.hint.size.y - ctl - UNDER_LEAST * float(7 + above_n + more)))
			inside += under
			g = (foot - f.bar.end.y - above - inside - f.hint.size.y - ctl) / float(7 + above_n + more)
		if f.around:
			f.table.position.y = f.bar.end.y + g
		else:
			f.seats = Rect2(f.seats.position.x, f.bar.end.y + g, f.seats.size.x, unit + row + rows * g)
			f.table.position.y = f.seats.end.y + g
	out_gaps["left column" if f.side_col else "column"] = g
	f.gap = g
	f.under = under
	if g < 0.0 or float(f.get("side_gap", 0.0)) < 0.0:
		push_error("the match page: no room for %s (gaps of %.1f pt)" % [el, minf(g, float(f.get("side_gap", g)))])
	f.table.size.y = inside + (3 + more) * g
	if pick:
		# the player card stands from here to the foot of the message box it covers; the board ends behind it, where that
		# box starts (_felt_cards ends the card at the box's foot)
		f.pick_top = rim + g + bar_h + g
		f.table.size.y = f.pick_top + pick_h - f.hint.size.y
		f.hint.position.y = f.table.end.y
	elif not f.side_col:
		f.hint.position.y = f.table.end.y + g
	if not f.side_col:
		f.tokens.position.y = f.hint.end.y + g
		f.bottom.position.y = f.tokens.end.y + g
	if f.around:
		_around_even(f, unit, foot, el.low)
	else:
		for c in f.cols:
			_even_col(c, f.seats.position.y, wh, f.seats.size.y, rows * g, _win_gap(f))
	# the board's inside
	var up: float = rim + g - f.t_bar.position.y
	for k in ["t_bar", "t_score"]:
		f[k].position.y += up
	f.t_dice.position.y = f.t_bar.end.y + g + (need + g) * more
	f.t_dice.size.y = f.die
	if pick:
		f.t_dice.position.y = f.pick_top + (pick_h - f.hint.size.y - f.die) / 2.0   # behind the card
	_band_frames(f, f.table.size.x, f.t_band.position.x)
	# what stands between the score bar and the dice, a gap from each; with nothing there, the gap itself
	f.t_item = Rect2(f.t_mid.position.x, f.t_bar.end.y + g, f.t_mid.size.x, need) if more == 1 else f.t_mid
	if el.extra == "toll":
		# the dice, the roses and PURGATORY go out under the price's buttons where they stood
		var cap: float = float(_purg_cap_ink()[1])
		f.t_item = Rect2(f.t_mid.position.x, f.t_bar.end.y + g, f.t_mid.size.x, cap)
		f.t_dice = Rect2(f.t_dice.position.x, f.t_bar.end.y + g + maxf(0.0, minf(cap + g, toll_h - f.die)), f.t_dice.size.x, f.die)
	f.t_toll = Rect2(f.t_mid.position.x, f.t_bar.end.y + g, f.t_mid.size.x, toll_h)
	f.card = Rect2(f.table.position + f.t_band.position, f.t_band.size)
	_even_bar(f)
	# the round's sign and the red bar have the whole top row, also under the folded Duo's camera; the sign opens the menu
	# (_sign_button), so the big button has its row to itself (Ben, 2027-01-01: "The gold bar next to it looks much better at
	# full width")
	f.menu_left = false
	f.round = Rect2(f.bar.position.x, top, f.bar.size.x, 44.0) if f.side_col else Rect2(16.0, top, f.w - 32.0, 44.0)
	f.menu = f.round
	f.round_mid = true
	f.even = true
	return f


## A player's column from y0: the portrait, gap under it its panel (the plate and the dice row, UNIT_GAP apart); the row under it
## row_gap further down.
func _even_col(c: Dictionary, y0: float, wh: float, tall: float, row_gap: float, gap: float) -> void:
	c.column = Rect2(c.column.position.x, y0, c.column.size.x, tall)
	c.window.position.y = y0
	var y: float = y0 + wh + gap
	c.panel = Rect2(c.panel.position.x, y, c.panel.size.x, UNIT_PANEL)
	c.panel_active.position.y = y + UNIT_GAP - SEAT_PAD   # its plate in its middle
	c.plate.position.y = y + UNIT_GAP
	c.dice.position.y = c.plate.end.y + UNIT_GAP
	c.strip.position.y = c.panel.end.y + row_gap


## The table in the middle: the players of each side share their side's height, down to the page's foot; one alone stands in
## the middle of it. A label fits in the gap under an upper player, so nobody moves for that one; for a lower player the
## side slides up, its two still as far apart.
func _around_even(f: Dictionary, unit: float, foot: float, low: Array) -> void:
	var free: float = foot - f.bar.end.y
	var at := {}
	for c in f.cols:
		at[c.column.position.x] = int(at.get(c.column.position.x, 0)) + 1
	for i in f.cols.size():
		var c: Dictionary = f.cols[i]
		var x: float = c.column.position.x
		var two: bool = at[x] > 1
		var gs: float = (free - (2.0 if two else 1.0) * unit) / 2.0
		out_gaps["side columns" if two else "side column of one"] = gs
		var row: float = c.strip.size.y
		var y0: float = f.bar.end.y + gs + (unit + gs if two and i >= 2 else 0.0)
		if two and low.has(x):
			y0 -= row + (gs - row) / 2.0
		_even_col(c, y0, c.window.size.y, unit, (gs - row) / 2.0, _win_gap(f))


## The score bar's words: its label and its number, three equal gaps by their drawn letters.
func _even_bar(f: Dictionary) -> void:
	var li: Array = _text_ink(cinzel_bold, [0.2, 0.25], BAR_LABEL_PT, BAR_LABEL_H, "THISURNOAL")
	var ni: Array = _text_ink(cinzel_bold, [0.2, 0.25], f.score_pt, f.t_score.size.y, "0123456789")
	if li.is_empty() or ni.is_empty():
		push_error("the score bar: no outlines for its letters; its words keep their old rows")
		return
	var g: float = (f.t_bar.size.y - 2.0 * TAG_RIM_PT - float(li[1]) - float(ni[1])) / 3.0
	out_gaps["score bar"] = g
	f.t_label_y = f.t_bar.position.y + TAG_RIM_PT + g - float(li[0])
	f.t_score.position.y = f.t_bar.position.y + TAG_RIM_PT + 2.0 * g + float(li[1]) - float(ni[0])


## Where seat i's row stands in its column, points: under its panel, a tag widened by grow each side to keep its words on one
## line; or, for who plays and nothing else (a computer player's or a rival's Sin), right under its plate
## (Ben's card "Every device (Recommended)", 2026-12-29).
func _strip_rect(i: int, strip: Control) -> Rect2:
	var c: Dictionary = lay.cols[i]
	var grow: float = float(strip.get_meta("grow_pt", 0.0))
	var r: Rect2 = c.strip
	if strip.has_meta("turn_words"):
		r = Rect2(r.position.x, c.panel_active.end.y + RIBBON_GAP, r.size.x, RIBBON_H)
	elif strip.get_child_count() == 0:   # nothing to say: no room was made for it, so it waits inside its column
		r.position.y = minf(r.position.y, c.column.end.y - r.size.y)
	return Rect2(r.position - c.column.position - Vector2(grow, 0), r.size + Vector2(2.0 * grow, 0))


## Seat i's row written again on a page already up (pt_on set by the caller): what the dice decided shows once they are down.
func _strip_again(i: int) -> void:
	var old: Control = panels[i].get("strip")
	if old == null or not is_instance_valid(old):
		return
	var nw := _strip(i, _arm_info(i), s.turn)
	var par := old.get_parent()
	par.add_child(nw)
	par.move_child(nw, old.get_index())
	par.remove_child(old)
	old.queue_free()
	panels[i].strip = nw
	panels[i].tag = nw.get_meta("label") if nw.has_meta("label") else null
	panels[i].spark = btn.get("spark_out") if btn.has("spark_out") and is_instance_valid(btn.spark_out) and nw.is_ancestor_of(btn.spark_out) else null
	places["row%d" % i] = [nw, func(): return _strip_rect(i, nw)]


# ---- the ability box beside the table (sideways)

## A Sin's ability box, line by line: [words, base font, size, kind]; a sentence too wide is broken evenly. price: key ->
## the words after its name.
func _box_lines(sin: String, w: float, price: Callable) -> Array:
	var out: Array = [[sin.to_upper(), cinzel_bold, 16.0, "seat"]]
	for t in ["t1", "t2"]:
		var key: String = str(Sins.INFO[sin][t].key)
		out.append(["%s · %s" % [Sins.ability_name(key).to_upper(), price.call(key)], cinzel_bold, 13.0, "ability"])
		var words: String = pick_short(key, s.cfg)
		var best := [words]
		if _garamond_w(words) > w * pt_k:
			var parts: PackedStringArray = words.split(" ")
			var least := INF
			for i in range(1, parts.size()):
				var a := " ".join(parts.slice(0, i))
				var b := " ".join(parts.slice(i))
				var wide: float = maxf(_garamond_w(a), _garamond_w(b))
				if wide < least:
					least = wide
					best = [a, b]
		for x in best.size():
			out.append([best[x], garamond, 16.0, "bone" if x == 0 else "same"])   # same: the sentence goes on (SAME_GAP)
	return out


func _garamond_w(words: String) -> float:
	return garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16.0)).x


func _price_words(key: String) -> String:
	if Sins.PASSIVE.has(key):
		return "ALWAYS ON"
	var c: int = Rules.price_now(s, s.turn, key)
	return "FREE" if c == 0 else "%d POINTS" % c


func _lines_ink(lines: Array) -> float:
	var h := 0.0
	for l in lines:
		var v: Vector2 = _ink_v(l[0], l[1], fpx(l[2]))
		h += (v.x + v.y) / pt_k
	return h


## The box's height: the Sin that needs the most, so it is the same on every turn, whatever its prices are now.
func _box_h(f: Dictionary) -> float:
	var key := "%s %s" % [pt_k, f.bar.size.x]
	if not box_memo.has(key):
		var h := 0.0
		for k in Sins.INFO:
			var ls: Array = _box_lines(str(k), f.bar.size.x - 24.0, func(a): return "ALWAYS ON" if Sins.PASSIVE.has(a) else "%d POINTS" % Sins.cost(s.cfg, a))
			h = maxf(h, _lines_ink(ls) + (ls.size() + 1) * (LINE_GAP_SHORT if f.side_short else LINE_GAP) + 2.0 * TAG_RIM_PT)
		box_memo[key] = h
	return box_memo[key]


## #80, sideways (Ben's cards "Current player's abilities (Recommended)", "Build it (Recommended)"): the turn player's two
## abilities, each with its cost and its short line, between the round's sign and the message, while no card is there. Its
## lines stand in equal gaps by their drawn letters ("Even within each box (Recommended)").
func _side_abilities(ui: Control) -> void:
	var r: Rect2 = lay.side_box
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stand(ui, "side", holder, func(): return lay.side_box)
	var pc := Panel.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.set_meta("side_abilities", true)
	Kit.panel(pc, "inset_wood", Vector2.ZERO, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	_put(holder, pc, Rect2(Vector2.ZERO, r.size))
	var lines: Array = _box_lines(str(s.seats[s.turn].sin), r.size.x - 24.0, _price_words)
	lines[0][0] = sin_name(s.turn).to_upper()
	var goes_on: int = lines.filter(func(l): return l[3] == "same").size()
	var g: float = (r.size.y - 2.0 * TAG_RIM_PT - _lines_ink(lines)) / (lines.size() + 1 - goes_on * (1.0 - SAME_GAP))
	out_gaps["ability box"] = g
	var y: float = (TAG_RIM_PT + g) * pt_k
	for l in lines:
		var n: Label = _garamond_label(l[0], l[2], BONE) if l[1] == garamond else _cinzel_label(l[0], l[2], SEAT_COLORS[s.turn] if l[3] == "seat" else Kit.ink("ability"), true)
		var fs: int = n.get_theme_font_size("font_size")
		var ink: Vector2 = _ink_v(l[0], l[1], fs)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(n)
		n.size.x = r.size.x * pt_k
		n.position = Vector2(0, roundf(y + ink.x - n.get_theme_font("font").get_ascent(fs)))
		var after: int = lines.find(l) + 1
		y += ink.x + ink.y + g * pt_k * (SAME_GAP if after < lines.size() and lines[after][3] == "same" else 1.0)
	side_panel = holder


# ---- the message box

## The message's lines in equal gaps over, between and under them, by their drawn letters. Called whenever its words change.
func _even_hint() -> void:
	if title == null or not is_instance_valid(title) or title.text == "" or title.has_meta("free_margins"):
		return   # FREE ATTACKS is up: _free_head spaces its head and its line in three even gaps itself
	_hint_plain()
	var fs: int = title.get_theme_font_size("font_size")
	var n: int = title.get_line_count()
	var fo: Font = title.get_theme_font("font")
	var ink: Vector2 = _ink_v(title.text.replace("\n", " "), garamond, fs)
	var h: float = title.size.y
	var rim: float = TAG_RIM_PT * pt_k
	var g: float = (h - 2.0 * rim - n * (ink.x + ink.y)) / (n + 1)
	var line_h: float = fo.get_height(fs)
	var ls: int = roundi(ink.x + ink.y + g - line_h)
	if n > 1:
		title.add_theme_constant_override("line_spacing", ls)
	var base1: float = (h - (n * line_h + (n - 1) * ls)) / 2.0 + fo.get_ascent(fs)
	var d: float = rim + g + ink.x - base1
	# moved by the font's trims (as _center_tag_ink), so the box keeps its own drawn frame
	title.add_theme_font_override("font", _tight(garamond, fs, 0.12 - d / fs, 0.08 + d / fs))
	out_gaps["message box"] = g / pt_k


# ---- putting it down, and the slide

## Puts a piece of the page down where at() says (its parent's points), and keeps it, so it can be put down again.
func _stand(parent: Control, name: String, n: Control, at: Callable) -> Control:
	places[name] = [n, at]
	return _put(parent, n, at.call())


## The page's places start over (_page_turn), under this page's key.
func _places_new() -> void:
	places = {}
	places_key = _places_now()


func _places_now() -> String:
	return "%s %d %s %s %d" % [view, s.turn_count, size, pt_k, s.seats.size()]


## Where every piece is drawn now, the middle of a slide included: name -> its top left (points); the board's height too.
func _on_screen() -> Dictionary:
	var out := {"key": places_key, "at": {}}
	for name in places:
		var n = places[name][0]
		if is_instance_valid(n):
			out.at[name] = (n.position + (n.offset_transform_position if n.offset_transform_enabled else Vector2.ZERO)) / pt_k
	if places.has("table") and is_instance_valid(places.table[0]):
		out["board"] = places.table[0].size.y / pt_k
	return out


## What is on the page has changed with no redraw (the dice have landed, the Master has gone): the rows under the portraits
## are written again and everything goes to its new place.
func _settle_page() -> void:
	if view != "turn" or page == null or not is_instance_valid(page) or not lay.get("even", false) or places_key != _places_now():
		return
	var el := _page_needs()
	var was := _on_screen()
	page_el = el
	var on := pt_on
	pt_on = true   # its words' sizes are layout points
	lay = _match_frames(el)
	for i in s.seats.size():
		_strip_again(i)
	for name in places:
		var n = places[name][0]
		if not is_instance_valid(n):
			continue
		var r: Rect2 = places[name][1].call()
		n.custom_minimum_size = r.size * pt_k
		n.position = r.position * pt_k
		n.size = r.size * pt_k
		if n.has_meta("shake_home"):
			n.set_meta("shake_home", n.position)   # a shake goes on round the new place
	_felt_size(table_node, lay.table.size.y)
	pt_on = on
	_slide(was)


## Everything glides from where it was drawn (was: _on_screen) to its place. Reduce Motion, still, or another page: it is
## there at once. The round's sign, the Menu and the big button never move (Ben's card: "The big button at the bottom never
## moves").
func _slide(was: Dictionary) -> void:
	if slide_tw != null and slide_tw.is_valid():
		slide_tw.kill()
	slide_tw = null
	slid = false
	var moves: Array = []   # [node, how far back it starts, pixels]
	if animate and not reduce_motion and not skipping and str(was.get("key", "")) == places_key:
		# the big button stands in the abilities' group: one that is new on the page (End turn, after a card) starts with the
		# group's way back taken off, so it stays where it is while they glide
		if places.has("big") and is_instance_valid(places.big[0]) and not was.at.has("big") and was.at.has("buttons"):
			was.at["big"] = places.big[0].position / pt_k - (was.at.buttons - places.buttons[0].position / pt_k)
		for name in places:
			var n = places[name][0]
			if is_instance_valid(n) and was.at.has(name):
				var d: Vector2 = (was.at[name] - n.position / pt_k) * pt_k
				if name == "table" and n.has_meta("shake_home"):
					d = was.at[name] * pt_k - n.get_meta("shake_home")
				if d.length() > 0.5:
					moves.append([n, d])
	var board: float = lay.table.size.y
	var from_h: float = float(was.get("board", board)) if not moves.is_empty() else board
	for name in places:
		if is_instance_valid(places[name][0]):
			places[name][0].offset_transform_enabled = false
	if moves.is_empty():
		_slide_light(0.0, 0.0)
		return
	slid = true
	for m in moves:
		m[0].offset_transform_visual_only = true
		m[0].offset_transform_enabled = true
	var gone: Vector2 = was.at.get("table", lay.table.position)
	var dy: float = gone.y + from_h / 2.0 - lay.table.get_center().y   # the wall's light goes with the board's middle
	var pose := func(u: float) -> void:
		for m in moves:
			if is_instance_valid(m[0]):
				m[0].offset_transform_position = m[1] * (1.0 - u)
		if table_node != null and is_instance_valid(table_node):
			_felt_size(table_node, lerpf(from_h, board, u))
		_slide_light(dy, u)
	pose.call(0.0)
	slide_tw = page.create_tween()
	slide_tw.tween_method(pose, 0.0, 1.0, SLIDE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide_tw.tween_callback(func():
		for m in moves:
			if is_instance_valid(m[0]):
				m[0].offset_transform_enabled = false)


func _slide_light(dy: float, u: float) -> void:
	if board_glow != null and is_instance_valid(board_glow) and board_glow.material != null and not lay.is_empty():
		board_glow.set_meta("spot", lay.table)
		board_glow.material.set_shader_parameter("center_px", (lay.table.get_center() + Vector2(0.0, dy * (1.0 - u))) * pt_k + Vector2(safe_l, safe_t))


## A moment has the page make room for what it shows (room_for), or lets it go ("").
func _make_room(what: String) -> void:
	if room_for == what and not master_here:
		return
	room_for = what
	master_here = false   # he has gone: each of these comes after him
	_settle_page()


## The board tall points high: its node, its felt and the roses on it (its frame follows the node). _slide grows it.
func _felt_size(t: Control, tall: float) -> void:
	var fill: ColorRect = t.get_node("surface_art")
	var under: float = fill.get_meta("under")
	var board: Vector2 = Vector2(lay.table.size.x, tall) - Vector2(2.0 * under, 2.0 * under)
	var left: Texture2D = PerfReadout.load_timed(ROSE_PICS[0])
	var share: float = remap(clampf(board.x / board.y, ROSE_SHARE[0][0], ROSE_SHARE[1][0]), ROSE_SHARE[0][0], ROSE_SHARE[1][0], ROSE_SHARE[0][1], ROSE_SHARE[1][1])
	var rose_w: float = minf(board.x * share, board.y * ROSE_TALL * left.get_width() / left.get_height())
	t.custom_minimum_size.y = tall * pt_k
	t.size.y = tall * pt_k
	fill.size = board * pt_k
	fill.material.set_shader_parameter("size_pt", board)
	fill.material.set_shader_parameter("rose_pt", Vector2(rose_w, rose_w * left.get_height() / left.get_width()))

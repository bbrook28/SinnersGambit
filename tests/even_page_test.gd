## The match page stands evenly spaced on every screen, and glides when what is on it changes (ui/table/even_page.gd).
## Ben, 2026-12-29: "Every single image, row, piece of text, button, and VFX particle must be evenly spaced"; his cards
## "Share the space (Recommended)", "Slide smoothly (Recommended)", "Beside Roll (Recommended)", "Center it (Recommended)",
## "Every device (Recommended)", "Makes room (Recommended)".
## godot --headless --path . --script res://tests/even_page_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const SINS4 := ["gluttony", "lust", "wrath", "pride"]
var far := ""   # the piece _far found the farthest
const MOTION := ["iphone", "duo_folded", "duo_folded_side", "duo_open_side", "ipad_side"]


func _initialize() -> void:
	preload("res://ui/match_save.gd").path = "user://even_page_test_match.json"
	await run("even_page_test", [test_even, test_room, test_pick_tag, test_danse_card, test_big_stays, test_menu, test_reading_cards, test_landing, test_interrupted, test_reduce_motion])


## A node's place on the page as it is drawn, layout points, whatever holds it (a slide's offset is not in it).
func _r(n: Control) -> Rect2:
	var o: Vector2 = h.page.global_position
	return Rect2((n.global_position - o) / h.pt_k, n.size / h.pt_k)


## The page's pieces from top to foot, by the nodes: [[column, [rects]], ...]. more: what stands between the score bar and
## the dice (null for nothing); dice: false where it stands in their place.
func _columns(more = null, dice := true) -> Array:
	var f: Dictionary = h.lay
	var t := _r(h.table_node)
	var rim: float = h.RIM_PT if f.roomy else h.RIM_TIGHT_PT
	var top := Rect2(t.position, Vector2(t.size.x, rim))
	var foot := Rect2(t.position.x, t.end.y - rim, t.size.x, rim)
	var board := [top, _r(h.score_bar)]
	if more != null:
		board.append(more)
	if dice:
		board.append(Rect2(t.position + f.t_dice.position, f.t_dice.size + Vector2(0, f.under)))   # with the tag under them
	board.append(foot)
	var seats := []
	if not f.around:
		var c: Rect2 = _r(h.panels[0].window)
		seats.append(Rect2(c.position, Vector2(c.size.x, f.cols[0].panel.end.y - c.position.y)))
		if h.page_el.row:
			seats.append(_r(h.panels[0].strip) if not h.panels[0].strip.has_meta("turn_words") else f.cols[0].strip)
	var controls := [_r(h.title), _r(h.token_row), f.bottom]
	if f.side_col:
		return [["left", seats + board], ["right", [f.bar, _r(h.side_panel), _r(h.title), _r(h.token_row), f.bottom]]]
	return [["page", [f.bar] + seats + board + controls]]


## Where the big button is drawn now, a slide's offsets (its group's and its own) included: points.
func _big_drawn() -> Vector2:
	var out := Vector2.ZERO
	for name in ["buttons", "big"]:
		var n: Control = h.places[name][0]
		out += n.position + (n.offset_transform_position if n.offset_transform_enabled else Vector2.ZERO)
	return out / h.pt_k


func _uneven(cols: Array) -> Array:
	var bad := []
	for c in cols:
		var gaps := []
		for i in range(1, c[1].size()):
			gaps.append(snappedf(c[1][i].position.y - c[1][i - 1].end.y, 0.01))
		if gaps.max() - gaps.min() > 1.0 or gaps.min() < 0.0:
			bad.append("%s %s" % [c[0], gaps])
	return bad


## Every screen, 2 to 4 players: a turn's start, a computer's turn, a tag under a portrait, PURGATORY, the price of it, and
## the room a moment asks for.
func test_even() -> void:
	for dev in TableScreen.DEVICES:
		var bad := []
		for n in [2, 3, 4]:
			await table_at(dev, 0, [6, 5, 4], SINS4.slice(0, n))
			await frames(2)
			var look := func(what: String, more = null, dice := true) -> void:
				for b in _uneven(_columns(more, dice)):
					bad.append("%d players, %s: %s" % [n, what, b])
				if absf(h.lay.bottom.end.y - (h.lay.h - h._foot_gap(h.lay))) > 0.1:
					bad.append("%d players, %s: the big button's foot at %.1f of %.1f" % [n, what, h.lay.bottom.end.y, h.lay.h])
			look.call("start")
			var spark: bool = h.btn.has("spark_out") and is_instance_valid(h.btn.spark_out)   # Wrath may Spark the roll before
			if h.page_el.row != spark or h.page_el.extra != "":
				bad.append("%d players: room for %s at a turn's start" % [n, h.page_el])
			h.s.seats[0].cpu = true
			h._refresh()
			await frames(2)
			var c: Dictionary = h.lay.cols[0]
			if not h.panels[0].strip.has_meta("turn_words") or absf(_r(h.panels[0].strip).position.y - c.panel_active.end.y - h.RIBBON_GAP) > 0.5:
				bad.append("%d players: the computer's Sin is not right under its plate" % n)
			look.call("a computer's turn")
			h.s.seats[0].cpu = false
			h.s.seats[1].purgatory = true
			h._refresh()
			await frames(2)
			look.call("a tag")
			if not h.page_el.row:
				bad.append("%d players: no room for In Purgatory" % n)
			h.s.seats[1].purgatory = false
			h.s.seats[0].purgatory = true
			h.s.seats[0].last_roll = [1, 2, 3]
			h.s.phase = Rules.END
			h._refresh()
			await frames(2)
			look.call("PURGATORY", Rect2(h.lay.t_item.position + h.lay.table.position, h.lay.t_item.size))
			h.s.seats[0].purgatory = false
			h.s.phase = Rules.FATE
			h._refresh()
			for what in ["laugh", "free"]:
				h._make_room(what)
				look.call(what, Rect2(h.lay.t_item.position + h.lay.table.position, h.lay.t_item.size))
			h._make_room("")
			look.call("the room let go")
			await frames(3)
			h.s.loans.append({"owner": 1, "taker": 0, "left": 2, "fresh": false, "rolled": true})
			h.s.phase = Rules.SWAP
			h.s.seats[0].last_roll = [6, 5, 4]
			h._refresh()
			await frames(2)
			look.call("a borrowed die")
			var tags: Array = h.tray.find_children("*", "", true, false).filter(func(x): return x.has_meta("loan_tag"))
			var foot: float = h.lay.table.position.y + h.lay.t_dice.end.y + h.lay.under
			if tags.size() != 1 or absf(_r(tags[0]).end.y - foot) > 1.0:
				bad.append("%d players: the borrowed die's tag (%d) is not in the room made for it: %.1f of %.1f" % [n, tags.size(), _r(tags[0]).end.y if tags.size() == 1 else 0.0, foot])
			h.s.loans.clear()
			var p: Array = layout_problems()
			if not p.is_empty():
				bad.append(str(p).left(200))
		check("%s: equal gaps at every moment, 2 to 4 players %s" % [dev, str(bad).left(900)], bad.is_empty())
	TableScreen.fake_device = ""


## The big button: its row's full width, every word of it whole; and the sign that is the Menu opens while a roll is in the air
## (tests/larger_match_test.gd has the sign itself).
func test_menu() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		await frames(2)
		var bad := []
		var m := _r(h.help_btn)
		var f: Dictionary = h.lay
		if absf(f.bottom.position.x - f.tokens.position.x) > 0.1 or absf(f.bottom.size.x - f.tokens.size.x) > 0.1:
			bad.append("the big button %s, its row %s" % [f.bottom, f.tokens])
		for k in ["table", "hint", "tokens", "bottom"]:
			if m.intersects(f[k]):
				bad.append("over " + k)
		if absf(_r(h.round_plaque).get_center().x - f.round.get_center().x) > 1.0:
			bad.append("the round's sign is off the middle")
		h.pt_on = true
		for w in ["Roll with Hubris", "Roll with Glance", "Roll to escape", "Roll 6 dice + copied 6", "Score the roll", "End turn"]:
			var b: Button = h._primary_v2("probe", w, func(): pass)
			var fs: int = b.get_theme_font_size("font_size")
			var wide: float = h.cinzel_bold.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if fs < 13.0 * h.pt_k - 1.0 or wide > h.frame_words_px(f.bottom.size.x * h.pt_k, f.bottom.size.y * h.pt_k) + 1.0:
				bad.append("%s: %.1f pt, %.1f of the button's %.1f wide" % [w, fs / h.pt_k, wide / h.pt_k, f.bottom.size.x])
			b.free()
		h.btn.erase("probe")
		h.pt_on = false
		h.animate = true
		tap("roll")
		await frames(2)
		var at: Vector2 = h.help_btn.get_global_rect().get_center()
		for c in h.find_children("*", "Control", true, false):
			if c.has_meta("reveal_lock") and c.get_global_rect().has_point(at):
				bad.append("a cover lies over it during a roll")
		if not h.holding or h.help_btn.disabled:
			bad.append("holding %s, disabled %s" % [h.holding, h.help_btn.disabled])
		check("%s: the big button's words fit, and the Menu is open during a roll %s" % [dev, bad], bad.is_empty())
	TableScreen.fake_device = ""


## The cards over the match: a player's card leaves the sign that is the Menu in view; a Sin's card covers it, and Close stands
## whole on the page.
func test_reading_cards() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4])
		tap("roll")
		await frames(2)
		var before: Dictionary = h.lay
		var bad := []
		for r in [h._seat_rect()]:
			if r.intersects(h.lay.menu) or r.size.y < 200.0:
				bad.append("%s and the Menu %s" % [r, h.lay.menu])
		for i in 4:
			h._on_sin(i)
			await frames(3)
			var shown: Array = [h.close_btn, h.sin_title] + h.sin_card.find_children("*", "PanelContainer", true, false).filter(func(c): return c.has_meta("ability_panel"))
			for c in shown:
				if h.sin_sheet_fit.scrolls and c.has_meta("ability_panel"):
					continue   # a small iPad window: cut by its scroll, which ends over Close
				if not h.get_global_rect().grow(1.0).encloses(c.get_global_rect()):
					bad.append("%s's card: %s is off the page" % [h.s.seats[i].sin, c.name])
			if h._menu_hole() != null or h.help_btn.z_index != 0:
				bad.append("%s's card: the sign under it shows through" % h.s.seats[i].sin)
			var cl: Rect2 = h.close_btn.get_global_rect()
			var k: float = h.sin_sheet_fit.k
			if cl.size.x < 120.0 * k or cl.end.y > h.get_global_rect().end.y - 7.0 * k or not (h.close_btn.get_meta("frame") as Control).get_global_rect().is_equal_approx(cl):
				bad.append("%s's card: Close at %s" % [h.s.seats[i].sin, cl])
			h._on_close()
		if h.lay.get("even", false) != true or h.lay.hash() != before.hash():
			bad.append("the page's frames did not come back")
		check("%s: the reading cards and the sign %s" % [dev, bad], bad.is_empty())
	TableScreen.fake_device = ""



## Where each piece is drawn, a slide's offset in it.
func _drawn() -> Dictionary:
	return h._on_screen().at.duplicate()


func _far(a: Dictionary, b: Dictionary) -> float:
	var d := 0.0
	far = ""
	for k in a:
		if b.has(k) and (a[k] as Vector2).distance_to(b[k]) > d:
			d = (a[k] as Vector2).distance_to(b[k])
			far = "%s %s to %s" % [k, a[k], b[k]]
	return d


## A roll that sends its player to Purgatory: nothing moves or tells before the last die lands; then the page glides, the
## big button and the Menu staying, and ends where a page built new stands.
func test_landing() -> void:
	for dev in MOTION:
		await table_at(dev, 0, [1, 2, 3], ["gluttony", "lust", "envy", "pride"])   # no Wrath: no Spark button at the start
		in_danse()
		h._refresh()
		await frames(2)
		var start := _drawn()
		h.animate = true
		h.seen_rolls = h.seen_rolls.duplicate()
		tap("roll")
		await frames(2)
		var bad := []
		var early := 0.0
		var told := false
		for i in 600:
			if not h.holding:
				break
			early = maxf(early, _far(start, _drawn()))
			told = told or h.page_el.row
			await process_frame
		if h.holding:
			bad.append("never landed")
		if early > 0.5 or told:
			bad.append("moved %.1f pt, told %s before the dice landed" % [early, told])
		if h.slide_tw == null or not h.slide_tw.is_valid():
			bad.append("no slide")
		var first := _far(start, _drawn())
		if first > 6.0:
			bad.append("jumped %.1f pt at the landing" % first)
		# PURGATORY gives way to the price of it, and the page glides once more
		for i in 1200:
			if h.page_el.extra == "toll" and (h.slide_tw == null or not h.slide_tw.is_valid()):
				break
			await process_frame
		var there := _drawn()
		var el0: String = str(h.page_el)
		var board: float = h.table_node.size.y
		h.animate = false
		h._refresh()
		await frames(2)
		var off := _far(there, _drawn())
		if off > 0.6 or absf(board - h.table_node.size.y) > 1.0:
			bad.append("%.1f pt from a new page's places (%s), %s then %s" % [off, far, el0, h.page_el])
		check("%s: the page moves only after the dice land, and ends where it belongs %s" % [dev, bad], bad.is_empty())
	TableScreen.fake_device = ""


## Every screen, 2 to 4 players, whatever stands on the board: the page has room for it (even_page.gd logs "no room for", which
## the test run does not count).
func test_room() -> void:
	for dev in TableScreen.DEVICES:
		var bad := []
		for n in [2, 3, 4]:
			await table_at(dev, 0, [6, 5, 4], SINS4.slice(0, n))
			var on: bool = h.pt_on
			h.pt_on = true
			var low := []
			for c in h.lay.cols:
				if h.lay.around and not low.has(c.column.position.x):
					low.append(c.column.position.x)
			for what in ["", "card", "toll", "purg", "watch", "laugh", "free"] + ([] if h.lay.side_col else ["pick", "cover"]):
				for row in [false, true]:
					if what == "pick" and row and not h._tag_beside_pick():
						continue   # no tag there while a player is picked (test_pick_tag)
					var f: Dictionary = h._match_frames({"row": row, "low": low if row else [], "extra": what, "under": 0.0})
					var least: float = minf(f.gap, float(f.get("side_gap", f.gap)))
					if least < (h.UNDER_LEAST - 0.01 if what == "pick" else 0.0):
						bad.append("%d players, %s, a row %s: gaps of %.1f" % [n, what, row, least])
			h.pt_on = on
		check("%s: the page has room for all that can stand on the board %s" % [dev, str(bad).left(700)], bad.is_empty())
	TableScreen.fake_device = ""


## Ben's card "Hide the tag (Recommended)", 2026-12-30: "The tag goes away while you pick, and comes back after ... Only on
## screens too low for both." The player card keeps its full height and the gaps are even, a tag or none.
func test_pick_tag() -> void:
	for dev in TableScreen.DEVICES:
		for n in [2, 3, 4]:
			for tag in ["purgatory", "lethargic"]:
				if n == 2 and tag == "purgatory":
					continue   # the only other player is out of reach there: no one to pick, so no card
				await table_at(dev, 1, [6, 5, 4], SINS4.slice(0, n), func(): h.s.seats[0].set(tag, true))
				tap("roll")
				if can_tap("settle"):
					tap("settle")
				await frames(2)
				var words: String = h.panels[0].strip.get_meta("badge", "")
				tap("charm")
				await frames(3)
				var low: bool = dev in ["duo_folded", "win_square", "win_small"]
				var now: String = h.panels[0].strip.get_meta("badge", "")
				var bad := []
				if words == "" or now != ("" if low else words):
					bad.append("the tag is ‘%s’, then ‘%s’" % [words, now])
				if h.page_el.row == low:
					bad.append("a row for it: %s" % h.page_el.row)
				if h.felt_card == null:
					bad.append("no player card")
				elif not h.lay.side_col:
					var card := _r(h.felt_card)
					var gap: float = _r(h.token_row).position.y - card.end.y
					if card.size.y < h.PICK_LEAST - 0.1 or h.felt_card.get_combined_minimum_size().y > h.felt_card.size.y + 1.0:
						bad.append("the card is %.1f tall" % card.size.y)
					if absf(gap - h.lay.gap) > 1.0 or gap < (5.0 if low else h.UNDER_LEAST):
						bad.append("%.1f under the card, %.1f on the page" % [gap, h.lay.gap])
				tap("back")
				await frames(2)
				if h.panels[0].strip.get_meta("badge", "") != words or not h.page_el.row:
					bad.append("after it the tag is ‘%s’" % h.panels[0].strip.get_meta("badge", ""))
				check("%s, %d players: ‘%s’ %s while a player is picked, and is there after %s" % [dev, n, words, "goes" if low else "stays", bad], bad.is_empty())
	TableScreen.fake_device = ""


## Ben's card "Make it even (Recommended)", 2026-12-30: "The page makes room for the card's real height, so the gap under it
## matches the rest" (the folded Duo upright). With Wrath's Spark button under a portrait, and without.
func test_danse_card() -> void:
	for dev in ["duo_folded", "win_square"]:
		for sins in [["pride", "gluttony", "sloth", "lust"], ["pride", "gluttony", "wrath", "lust"], ["greed", "gluttony", "envy", "lust"]]:
			await table_at(dev, 0, [6, 5, 4], sins, func():
				h.s.danse = true
				h.s.danse_turns = [0, 1, 1, 1])
			await frames(3)
			var card := _r(h.awaken_card)
			var board := _r(h.table_node)
			var gaps := [_r(h.panels[0].window).position.y - h.lay.bar.end.y, card.position.y - h.lay.seats.end.y, _r(h.title).position.y - card.end.y, _r(h.token_row).position.y - _r(h.title).end.y, h.lay.bottom.position.y - _r(h.token_row).end.y]
			var row: bool = h.page_el.row
			check("%s, %s: DANSE MACABRE's card (%.1f tall) is exactly over the board (%.1f), the page's gaps even: %s" % [dev, "a Spark button" if row else "no row", card.size.y, board.size.y, gaps.map(func(g): return snappedf(g, 0.1))],
				row == sins.has("wrath") and absf(card.position.y - board.position.y) < 0.5 and absf(card.end.y - board.end.y) < 0.5 and gaps.max() - gaps.min() < 1.0 and gaps.min() > (h.UNDER_LEAST - 0.5 if row else 10.0))
			tap("awaken_ok")
			await frames(3)
			check("%s: after it the board is no taller than what stands on it (%.1f)" % [dev, h.lay.table.size.y], h.page_el.extra == "" and absf(h.lay.table.size.y - h._match_frames(h._page_needs()).table.size.y) < 0.1)
	TableScreen.fake_device = ""


## Ben's card: "The big button at the bottom never moves", as drawn, all through a slide: one already there, and one that is new
## on the page as it glides (End turn, after Feast's card has gone).
func test_big_stays() -> void:
	for dev in MOTION:
		for new in [false, true]:
			await table_at(dev, 0, [6, 5, 4])
			await frames(2)
			var home: Vector2 = h.lay.bottom.position
			h._make_room("laugh")
			var was: Dictionary = h._on_screen()
			if new:
				was.at.erase("big")
			h._make_room("")
			h.animate = true
			h._slide(was)
			var group: float = absf(h.places.buttons[0].offset_transform_position.y) / h.pt_k
			var most := 0.0
			for i in 600:
				most = maxf(most, _big_drawn().distance_to(home))
				if h.slide_tw == null or not h.slide_tw.is_valid():
					break
				await process_frame
			h.animate = false
			check("%s: the big button, %s, stays as the abilities glide %.1f pt (%.2f pt off at most)" % [dev, "new on the page" if new else "there before", group, most],
				h.slid and most < 0.6 and (group > 0.6 or h.lay.side_col))
	TableScreen.fake_device = ""


## A slide cut short by another goes on from where things are drawn; the big button and the sign never move.
func test_interrupted() -> void:
	for dev in MOTION:
		await table_at(dev, 0, [6, 5, 4])
		await frames(2)
		h.animate = true
		var home := [h.lay.bottom, _r(h.help_btn)]
		var bad := []
		h._make_room("laugh")
		await real_frames(4)
		var mid := _drawn()
		h._make_room("")
		var jump := _far(mid, _drawn())
		if jump > 1.0:
			bad.append("jumped %.1f pt" % jump)
		if home[0] != h.lay.bottom or home[1] != _r(h.help_btn):
			bad.append("the bottom row moved")
		h._make_room("free")
		await real_frames(2)
		mid = _drawn()
		h._refresh()
		jump = _far(mid, _drawn())
		if jump > 1.0:
			bad.append("a redraw jumped %.1f pt" % jump)
		check("%s: a slide cut short goes on from where it is %s" % [dev, bad], bad.is_empty())
	TableScreen.fake_device = ""


func test_reduce_motion() -> void:
	await table_at("iphone", 0, [6, 5, 4])
	h.animate = true
	h.reduce_motion = true
	h._make_room("laugh")
	var there: Rect2 = h.lay.table
	check("Reduce motion: the page is in its new places at once", not h.slid and not h.table_node.offset_transform_enabled and absf(_r(h.table_node).size.y - there.size.y) < 0.6)
	h.reduce_motion = false
	TableScreen.fake_device = ""

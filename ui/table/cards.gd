## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the cards over the table, and layout A's cards (Stage 10d).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/moment_play.gd extends this file.
extends "res://ui/table/pages.gd"



# ---- the cards over the table (built once)

## A card covers the table: while it is up, its buttons are the only ones. Layout v2 Phase B: the card on top is filled
## again at each redraw, in layout points (_fill_*), and only its buttons are in btn.
func _cards() -> void:
	pick_card.visible = picking
	if not main_menu.visible:
		settings_card.visible = false   # the Settings sheet belongs to the main menu: it goes with it
		settings_closing = false
	_menu_look()   # the version line is hidden while the Settings sheet is up
	# the hint line goes while the Menu or a confirm card is over the turn screen: the card's edge cut it in half
	# (Stage 7e, audit 3.9); it is back when the card closes
	if title != null and is_instance_valid(title) and title.has_meta("hint"):
		title.visible = not (game_menu.visible or confirm_card.visible or (felt_card != null and is_instance_valid(felt_card)))
	var top: Control = null
	if notes_card.visible:
		top = notes_card
	elif rules_page.visible:
		top = rules_page
	elif confirm_card.visible:
		top = confirm_card
	elif game_menu.visible and (not log_card.visible or game_menu.get_index() > log_card.get_index()):
		top = game_menu   # Stage 12j: the Menu opened over the log mid-match is the card on top
	elif log_card.visible:
		top = log_card
	elif game_menu.visible:
		top = game_menu
	elif settings_card.visible:
		top = settings_card
	elif main_menu.visible:
		top = main_menu
	elif picking:
		top = pick_card
	elif howto.visible:
		top = howto
	elif sin_card.visible:
		top = sin_card
	elif seat_card.visible:
		top = seat_card
	elif ledger_card.visible:
		top = ledger_card
	_menu_over(top)
	if top == null:
		seen_top = null
		return
	btn = {}
	pt_on = true
	# the page under it keeps its own frames: they are back once the card is filled (the match page's are spread evenly,
	# and on an iPad held sideways it is drawn at a size of its own). A reading card over the match is laid on them
	var under := [lay, pt_k, real_k, band_gap]
	var on_match: bool = _menu_hole() != null and lay.get("even", false)
	menu_free = Rect2()
	if not (top in [seat_card, ledger_card, log_card] and on_match):
		var m: Rect2 = lay.get("menu", Rect2())
		var tbl: Rect2 = lay.get("table", Rect2())
		lay = _frames()
		if on_match:
			# a card centered on the board (the Menu, a confirm: _pb_compact) finds it where it stands
			lay.table = Rect2(tbl.position * under[1] / pt_k, tbl.size * under[1] / pt_k)
		# a Sin's card keeps its own size: the match's Menu, in this page's points
		if on_match and top == sin_card:
			menu_free = Rect2(m.position * under[1] / pt_k, m.size * under[1] / pt_k)
	if card_ghost != null and is_instance_valid(card_ghost):
		card_ghost.queue_free()
	card_ghost = null
	if animate and top == seen_top and top.visible:
		# Stage 10d2, Quiet: the same card filled again (a How to play page, the Menu's switch, the log, the Sin pick
		# without its slide): its last words fade out over the new ones (QUIET_S); the kept and bleeding parts stay
		# Built off the tree and put on the card after the fill: _pb_clear frees every child that is not kept.
		card_ghost = CanvasGroup.new()
		card_ghost.name = "CardGhost"
		for c in top.get_children():
			if not (c.has_meta("bleed") or c.has_meta("keep")):
				_ghost_take(c, card_ghost)
	seen_top = top
	_pb_clear(top)
	match top:
		notes_card: _fill_notes()
		confirm_card: _fill_confirm()
		log_card: _fill_log_card()
		game_menu: _fill_game_menu()
		settings_card: _fill_settings()
		main_menu: _fill_main()
		pick_card: _fill_pick()
		howto: _fill_howto()
		rules_page: _fill_rules()
		sin_card: _fill_sin_card()
		seat_card: _fill_seat_card()
		ledger_card: _fill_ledger_card()
	pt_on = false
	if _menu_hole() != null:   # the match is under it
		lay = under[0]
		pt_k = under[1]
		real_k = under[2]
		band_gap = under[3]
	if card_ghost != null:
		top.add_child(card_ghost)
		_quiet_out(card_ghost)


## What changed since the last redraw is shown moving: a new view fades in, a card put up rises.
func _transitions() -> void:
	var cards := [rules_page.visible, sin_card.visible, log_card.visible, pick_card.visible, false, game_menu.visible, confirm_card.visible, notes_card.visible, seat_card.visible, ledger_card.visible, settings_card.visible]
	if main_menu.visible and not seen_menu:
		if menu_back:
			_menu_back()
		elif animate:
			_menu_in()
	menu_back = false
	seen_menu = main_menu.visible
	var vkey := "%s:%s:%d" % [view, s.phase, s.turn]
	if v2_on:
		vkey = "%s:%d" % [view, s.turn]   # layout v2: the turn screen stays put through a turn; only its dice and numbers move
	if animate and page != null:
		# Stage 10d2: the choice card (Strike's and Cut a Deal's, in the band) comes in with the Notice motion
		var tc: Array = page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("table_card"))   # Stage 12f: the band card is a VBoxContainer
		if not tc.is_empty() and not seen_table_card and vkey == seen_view:
			_notice_in(tc[0])
		seen_table_card = not tc.is_empty()
	else:
		seen_table_card = false
	if view_as_was:
		view_as_was = false
		seen_view = vkey   # Stage 12j: the resumed rolled turn is there at once (_on_ready)
	if animate and vkey != seen_view and page != null:
		page.modulate.a = 0.0
		var t := page.create_tween()
		t.tween_property(page, "modulate:a", 1.0, ANIM_VIEW).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	seen_view = vkey
	if animate:
		# the same order as cards (the first was howto, the setup page, while cards[0] is the rules page: Stage 7e)
		var nodes := [rules_page, sin_card, log_card, pick_card, main_menu, game_menu, confirm_card, notes_card, seat_card, ledger_card, settings_card]
		for i in nodes.size():
			if cards[i] and not (seen_cards.size() > i and seen_cards[i]):
				if nodes[i] == settings_card:
					_sheet_in()   # Stage 12i: the sheet rises from the screen's foot
				elif nodes[i] == seat_card or nodes[i] == ledger_card:
					_notice_in(nodes[i])   # Stage 10d: layout A's cards take the Notice motion
				else:
					_card_in(nodes[i])
	seen_cards = cards
	_effects()
	if ghost_root.get_child_count() > 0:
		# decided after _effects, which starts the moves and the Master (_moment)
		if animate and vkey == ghost_view and page != null and not moment_now and not slid:
			_quiet_out(ghost_root)   # the same view built again: Quiet, its old look fades out over the new
		else:
			_ghost_drop(ghost_root)   # a new view fades in on its own (above); a moment plays with nothing over it


## Stage 10d2, Quiet (Ben's Motion card "As proposed (Rec.)", after 10c; handoff_stage_10c.md section 6): what a redraw
## changes on the same page (the hint, the strips' words, a plate's color and crown, a window's state and its badge, the
## tokens arming and Cancel, the bottom button, die tags and rings, the POT number, the ledger's rows, the round line and
## FINAL ROUND, a card's words) crossfades over QUIET_S with no movement: the page as it was is kept over the new one and
## fades out, so what did not change reads the same throughout and what changed goes from the old look to the new. One
## place for every such change: the page and each card are built whole at every redraw. A fade, so Reduce Motion keeps
## it; still and headless there is none. The old page takes no taps (a tap always lands on the new page at once).
## The ghost is a CanvasGroup faded by its self_modulate, Godot's way to fade a group as one picture: the felt and the
## candlelight are shaders that write their own alpha (they drop a node's modulate), so faded part by part the old page's
## backdrop stayed opaque and hid the new page under it (seen in the step-5 clip). The group draws the old page whole into
## a buffer and lays that over the new page at one alpha. Its parts keep their own modulate.
func _ghost_take(n: Node, into: CanvasGroup) -> void:
	if n is Control:
		# under the group (a Node2D) a Control's anchors would be taken against the viewport: pin it to its rect first
		var r := Rect2(n.position, n.size)
		n.set_anchors_preset(Control.PRESET_TOP_LEFT)
		n.position = r.position
		n.size = r.size
	n.reparent(into, false)
	for c in [n] + n.find_children("*", "Control", true, false):
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if c is BaseButton:
				c.disabled = true
				c.focus_mode = Control.FOCUS_NONE


## Stage 10d2, step 5: this redraw starts a motion that is already there (dice cast in flares, a plate's count, a die
## burning away and forming, the pot's bump, Purgatory, the Master watching or starting, a card's Notice fade
## in or out): the page as it was is dropped, not faded over it. Faded over those, the old dice, slots, totals and cards
## showed doubled over the new ones in the step-5 clip (build/main_screen/stage10d2/s5/). Called where each one starts.
func _moment() -> void:
	moment_now = true


func _ghost_drop(g: CanvasGroup) -> void:
	if g == null or not is_instance_valid(g):
		return
	if g.has_meta("quiet_tw"):
		var old = g.get_meta("quiet_tw")
		if old is Tween and old.is_valid():
			old.kill()   # a redraw inside the fade: the old fade must not drop the newer ghost
		g.remove_meta("quiet_tw")
	g.self_modulate.a = 1.0
	for c in g.get_children():
		g.remove_child(c)
		c.queue_free()


func _quiet_out(g: CanvasGroup) -> void:
	g.self_modulate.a = 1.0
	var t := g.create_tween()
	g.set_meta("quiet_tw", t)
	t.tween_property(g, "self_modulate:a", 0.0, QUIET_S)
	var gw: WeakRef = weakref(g)
	t.tween_callback(func():
		var n = gw.get_ref()
		if n == null:
			return
		if n == ghost_root:
			_ghost_drop(n)
		else:
			n.queue_free())


## A card over the table fades in and rises; with Reduce Motion it fades in place (Ben, Stage 7e card E1: "Keep fades,
## drop moves").
func _card_in(card: Control) -> void:
	card.modulate.a = 0.0
	var t := card.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(card, "modulate:a", 1.0, ANIM_CARD)
	if reduce_motion:
		return
	# Stage 10a: the card rises as one piece (its position, so both edges move together and its size never changes).
	# Tweening its top and bottom edges apart changed its height between the two steps of every frame, and the Sin
	# pick's room inside it rebuilt itself on each new height (Room.fit): about 2 s of frames on opening the Sin pick.
	var home_y: float = card.position.y
	card.position.y = home_y + ANIM_RISE * 1.5
	t.tween_property(card, "position:y", home_y, ANIM_CARD)


## Every Button under a card, in order.
func _buttons_in(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button:
			out.append(c)
		out.append_array(_buttons_in(c))
	return out
# ---- Stage 10d, first half: layout A's cards (MAIN_SCREEN_STAGES.md, Ben's cards "After 10c"; the designs are
# build/main_screen/stage10c/mockups/: target, seatcard, ledgercard, spark, hubris)


## A card put up takes the Notice motion (Ben's card "As proposed (Rec.)", after 10c): it fades in over NOTICE_IN, and the
## part that holds its words (meta "riser", else the card) rises NOTICE_RISE_PT into place, easing out. Reduce Motion: the
## fade only. Still or headless: nothing.
func _notice_in(card: Control) -> void:
	if not animate or card == null:
		return
	_moment()   # Stage 10d2: the card's own fade: no Quiet crossfade over it
	card.modulate.a = 0.0
	var t := card.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(card, "modulate:a", 1.0, NOTICE_IN)
	if reduce_motion:
		return
	var r: Control = card
	if card.has_meta("riser") and is_instance_valid(card.get_meta("riser")):
		r = card.get_meta("riser")
	var home: float = r.position.y
	r.position.y = home + NOTICE_RISE_PT * pt_k
	t.tween_property(r, "position:y", home, NOTICE_IN)


## A card over the table closes with a NOTICE_OUT fade (its buttons off while it fades), then the table is drawn again.
## Still or headless it goes at once.
func _notice_close(card: Control) -> void:
	if not animate or not card.visible:
		card.visible = false
		_refresh()
		return
	for b in _buttons_in(card):
		b.disabled = true
	var t := card.create_tween()
	t.tween_property(card, "modulate:a", 0.0, NOTICE_OUT)
	t.tween_callback(func():
		card.visible = false
		card.modulate.a = 1.0
		_refresh())


## A card's column over the turn screen's table (the seat card, the ledger card): the kit's pewter panel, as wide as the
## table, its foot on the table's foot, growing up as its words need. Returns its column; the card's riser is the holder.
func _pb_low(card: Control) -> VBoxContainer:
	var holder := VBoxContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_constant_override("separation", 0)
	var top := 6.0
	_put(card, holder, Rect2(lay.table.position.x, top, lay.table.size.x, lay.table.end.y - top))
	_pb_spacer(holder)
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(10))
	pc.add_child(v)
	card.set_meta("riser", holder)
	return v


func _on_seat_sin() -> void:
	seat_card.visible = false
	_on_sin(seat_show)


func _on_seat_close() -> void:
	_notice_close(seat_card)


func _on_ledger_open() -> void:
	ledger_card.visible = true
	_refresh()


func _on_ledger_close() -> void:
	_notice_close(ledger_card)


## The seat card's NOW lines: what holds for this player now, in full sentences.
func _seat_now(i: int) -> Array:
	var p = s.seats[i]
	var out := []
	if p.purgatory:
		out.append("In Purgatory. They need at least one 1,\u00a02,\u00a0or\u00a03 on their next roll to get out.")
	if p.lethargic:
		var by := ""
		for j in s.seats.size():
			if j != i and s.seats[j].sin == "sloth":
				by = " by %s Lethargic Aura" % poss_to(j)
		out.append("Slowed%s. On their next turn, they roll one die twice and keep the lower." % by)
	if p.sin == "pride" and p.armed and not p.purgatory:
		out.append("Superiority is armed. The first player to use an ability on them loses %d." % int(s.cfg.superiority_loss))
	for l in s.loans:
		if l.owner == i:
			out.append("Lent a die to %s." % name_to(l.taker))
		elif l.taker == i:
			# 0.38.0e item 3 ("The turns left go to the hint and the seat card"): the turns it still rolls with it, as the
			# lending lines count them (loan_words); on its own turn, the turn under way counts (pass_turn uses one up).
			# Session 5 (design-skills:ux-writing, design:ux-copy): the NOW lines' "label: sentence" form, in the turn hint's
			# own words ("It goes back after ..."), and Charm's verb, borrow
			var when := "after their next turn" if int(l.left) == 1 else "after their next %d turns" % int(l.left)
			if i == s.turn and not l.fresh:
				var more: int = int(l.left) - 1
				when = "after this turn" if more <= 0 else ("after their next turn" if more == 1 else "after %d more turns" % more)
			out.append("Borrowing %s die. It goes back %s." % [poss_to(l.owner), when])
	if p.sin == "wrath" and p.spark_used:
		out.append("Spark of Rage has been used this round.")
	return out


## The seat card (Ben's card "Seat card on a portrait (Rec.)"): the player's window, name and standing, what holds for them
## now, what happened to them since their last turn (the pass page's lines), then Sin card and Close.
func _fill_seat_card() -> void:
	var i := seat_show
	if i < 0 or i >= s.seats.size():
		return
	var p = s.seats[i]
	# Stage 12j (Ben's card after 12j step 2, "Full height, no scroll (Rec.)"): the card takes the Sin card's full height,
	# from 8 under the Menu's foot to the Sin card's foot (8 above the safe bottom), over the dimmed hint and buttons:
	# the same place every time, never under the windows. Its words sit at the top, Sin card and Close at its foot.
	# Stage 12j (Ben's card after 12j steps 2b-4, "Fit its words (Rec.)"): its top stays 8 under the Menu's foot, and it is
	# only as tall as its words need, up to that full height (set at the end, once the words are measured).
	var full := _seat_rect()
	# #80: on a short sideways screen the card is as wide as the page, the player left, the numbers and the news right
	var ss: bool = lay.side_short
	if ss:
		full.size.x = lay.bar.end.x - full.position.x
	var pcard := PanelContainer.new()
	Kit.panel(pcard, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	_put(seat_card, pcard, full)
	seat_card.set_meta("riser", pcard)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	pcard.add_child(col)
	var inner: float = lay.table.size.x - 2.0 * Kit.PANEL_PAD.x
	var left_w: float = 0.0
	if ss:
		var both: float = full.size.x - 2.0 * Kit.PANEL_PAD.x - _side_gap()
		left_w = both * _side_left()
		inner = both - left_w
	var all: Array = []
	# everything but the buttons scrolls where it is taller than the room under the Menu (the SE with NOW and news lines);
	# its type and portrait keep their size
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.set_meta("seat_scroll", true)
	col.add_child(sc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(10))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size.x = px(inner)
	var who := v   # the portrait, the name and the Sin
	var held: Control = v   # what the scroll holds
	if ss:
		who = VBoxContainer.new()
		who.add_theme_constant_override("separation", px(10))
		who.alignment = BoxContainer.ALIGNMENT_CENTER
		who.mouse_filter = Control.MOUSE_FILTER_IGNORE
		who.custom_minimum_size.x = px(left_w)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		held = HBoxContainer.new()
		held.add_theme_constant_override("separation", px(_side_gap()))
		held.mouse_filter = Control.MOUSE_FILTER_IGNORE
		held.add_child(who)
		held.add_child(v)
	sc.add_child(held)
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_seat): the small arched
	# portrait, the name engraved in the seat's color, the Sin, two framed tiles (points, dice), LAST ROLL in a framed
	# tray, then what holds now and what happened since their last turn in framed rows, Sin card and Close
	who.add_child(_pb_art(str(p.sin), SEAT_CARD_ART))
	var nm := _centered(_pb_title(seat_name(i).to_upper(), SEAT_COLORS[i], 24.0))   # engraved in the seat's color, as on the pass page
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	who.add_child(nm)
	var sl := _centered(_wpt(_pb_text(sin_name(i), MUTED), left_w if ss else inner))
	who.add_child(sl)
	all.append_array([nm.text, sl.text])
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", px(10))
	tiles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for t in [[str(p.points), "POINTS"], [str(p.dice), "DIE" if p.dice == 1 else "DICE"]]:
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Kit.panel(pc, "inset_wood", Vector2(8.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		pc.set_meta("seat_tile", t[1])
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", px(4))
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(_centered(_cinzel_label(t[0], 24.0, Kit.ink("plate"), true)))
		tv.add_child(_centered(_cinzel_label(t[1], 13.0, Kit.ink("label"), true)))
		pc.add_child(tv)
		tiles.add_child(pc)
		all.append_array(t)
	v.add_child(tiles)
	# Stage 11g: every die of their last roll (and a lent die waiting for them), as their row shows it, wrapping; the row
	# itself shows at most what fits, then "+N" (Ben's card after 11f, "2 dice + '+N' (Rec.)": "the full set is on the
	# seat's card"). LAST ROLL centered (Ben's card after 0.37.0, "Keep for now (Rec.)", kept in this redesign).
	var faces: Array = p.last_roll
	var rolled_in := 0
	var waiting := 0
	for l in s.loans:
		if l.taker == i:
			if l.get("rolled", false):
				rolled_in += 1
			else:
				waiting += 1
	if faces.size() + waiting > 0:
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(6))
		blk.add_child(_centered(_wpt(_pb_title("LAST ROLL", Kit.ink("label"), 13.0), inner)))
		var tray := PanelContainer.new()
		tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		Kit.panel(tray, "inset_wood", Vector2(12.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		tray.set_meta("seat_tray", true)
		var flow := HFlowContainer.new()
		flow.alignment = FlowContainer.ALIGNMENT_CENTER   # Stage 12b: each row of dice centered under its heading
		flow.add_theme_constant_override("h_separation", px(RIVAL_GAP))
		flow.add_theme_constant_override("v_separation", px(RIVAL_GAP))
		flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flow.set_meta("seat_card_dice", true)
		var n_dice: int = faces.size() + waiting
		# 0.38.0b: counted in the pixels the dice are drawn at (each die and gap rounded on its own, as the flow lays
		# them out), not in points rounded once: 3 x 24 + 2 x 3 points rounded as a whole came out a pixel or two under
		# three rounded dice and gaps on the Max, the iPhone 17 and the 15 Pro Max, so the flow put the third die on a
		# second row (the same class as 13c's seat rows, rival_px)
		var dpx: int = px(RIVAL_D)
		var gpx: int = px(RIVAL_GAP)
		var room_px: int = px(inner) - 2 * px(12.0)
		var per_row: int = maxi(1, int(float(room_px + gpx) / float(dpx + gpx)))
		var in_row: int = mini(n_dice, per_row)
		flow.custom_minimum_size.x = in_row * dpx + (in_row - 1) * gpx
		# its rows' height set here: an HFlow reports none until it is first laid out, so the card's need came out a row short
		var n_rows: int = int(ceil(float(n_dice) / per_row))
		flow.custom_minimum_size.y = n_rows * dpx + (n_rows - 1) * gpx
		flow.set_meta("per_row", per_row)
		for j in faces.size():
			flow.add_child(_rival_die(i, faces, j, rolled_in, RIVAL_D, dpx))
		for k in waiting:
			var wd := _die(-1, dpx, "")
			wd.set_meta("waiting", true)
			flow.add_child(wd)
		tray.add_child(flow)
		blk.add_child(tray)
		v.add_child(blk)
		all.append("LAST ROLL " + " ".join(faces.map(func(f): return str(f))))
	for sec in [["NOW", _seat_now(i)], ["SINCE THEIR LAST TURN", news[i] if i < news.size() else []]]:
		if sec[1].is_empty():
			continue
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Kit.panel(pc, "inset_wood", Vector2(12.0, 8.0) * pt_k, Color(Kit.MUTED, 0.7), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		pc.set_meta("seat_lines", sec[0])
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(2))
		blk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		blk.add_child(_centered(_wpt(_pb_title(sec[0], Kit.ink("label"), 13.0), inner - 24.0)))
		all.append(sec[0])
		for line in sec[1]:
			var said: String = news_line(line, "they") if sec[0] != "NOW" else str(line)
			blk.add_child(_centered(_wpt(_pb_text(said), inner - 24.0)))
			all.append(said)
		pc.add_child(blk)
		v.add_child(pc)
	_pb_spacer(col)
	col.get_child(-1).custom_minimum_size.y = px(SEAT_BTN_GAP)
	var sb := _pb_button("seat_sin", "Sin card", _on_seat_sin, "outline")
	var cb := _pb_button("seat_close", "Close", _on_seat_close, "main")
	col.add_child(_pb_row([sb, cb]))
	seat_words = " ".join(all)
	# the room: the full height less what the card holds besides its words (the panel's margins, SEAT_BTN_GAP and the
	# buttons, measured with the scroll at no height; the last panel stays at least SEAT_BTN_GAP from Sin card and Close).
	# It scrolls only where its words are taller (the SE-shaped screen).
	pcard.custom_minimum_size = Vector2.ZERO   # _put gave it the full height; measured without it
	var rest: float = pcard.get_combined_minimum_size().y / pt_k
	var room: float = full.size.y - rest
	var need: float = held.get_combined_minimum_size().y / pt_k
	sc.custom_minimum_size.y = px(minf(need, room))
	if need <= room + 0.5:
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# no height of its own: the panel is as tall as what it holds (a Control never stays under its minimum size), so it
	# follows its words when they settle after the first layout (an HFlow of dice measures its rows only once laid out)
	pcard.custom_minimum_size = Vector2(full.size.x * pt_k, 0.0)
	pcard.size = Vector2(full.size.x * pt_k, 0.0)
	seat_fit = {"need": need, "room": room, "scrolls": need > room + 0.5, "full": full}


## The seat card's place (layout points): the table's width, from 8 under the Menu's foot to the Sin card's foot.
func _seat_rect() -> Rect2:
	var top: float = lay.bar.position.y + 44.0 + 8.0
	return Rect2(lay.table.position.x, top, lay.table.size.x, _read_foot(lay.table.position.x, lay.table.size.x) - top)


## How low a reading card from x0, w wide, may reach (layout points): 8 over the safe bottom; over the match 8 over the
## Menu where it would cover it, for the Menu stays lit and live there (_menu_over).
func _read_foot(x0: float, w: float) -> float:
	var foot: float = lay.h - 8.0
	if _menu_hole() == null or not lay.get("even", false):
		return foot
	var m: Rect2 = (lay.menu as Rect2).merge(Rect2(lay.menu.position.x, lay.bottom.position.y, lay.menu.size.x, 0.0))
	return m.position.y - 8.0 if m.position.x < x0 + w and m.end.x > x0 else foot


## How each die of a roll scored, in a sentence: "The 4 scores 40, the 5 scores 50; the 1 scores nothing.", the same faces
## together ("the two 5s score 50 each").
func roll_words(faces: Array) -> String:
	var order := []
	var cnt := {}
	for f in faces:
		if not cnt.has(f):
			order.append(f)
			cnt[f] = 0
		cnt[f] += 1
	var nums := ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
	var hi := []
	var lo := []
	for f in order:
		var c: int = cnt[f]
		var name: String = "the %d" % f if c == 1 else "the %s %ds" % [nums[mini(c, 9)], f]
		var sc := Rules.face_score(s.cfg, f)
		if sc > 0:
			hi.append(name + (" scores %d" % sc if c == 1 else " score %d each" % sc))
		else:
			lo.append([name, c])
	var lo_s := ""
	if not lo.is_empty():
		var names: Array = lo.map(func(x): return x[0])
		lo_s = _and_list(names)
		lo_s += " scores nothing" if lo.size() == 1 and lo[0][1] == 1 else " score nothing"
	var out: String = ", ".join(hi)
	if lo_s != "":
		out = lo_s if out == "" else out + "; " + lo_s
	return (out.left(1).to_upper() + out.substr(1) + ".") if out != "" else ""


## The ledger card (Ben's card "Ledger card on TOTAL (Rec.)"): the turn explained line by line: From, the roll with each
## die's score, each later change with what it was, the rule and TOTAL; Match log and Close.
## Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_ledger): THIS TURN in gold leaf,
## each row a label in Garamond 20 (Roll with its dice) and its amount in Cinzel Bold 20 (a gain gold, a loss danger red),
## its explaining line in Garamond 16 muted, a faint rule between rows, a gold rule, TOTAL with the big number. The panel
## stands on the table's foot, as tall as its rows, up to 8 under the Menu's foot; a turn that does not fit there takes
## the seat card's full height (_seat_rect) over the hint and buttons, and only then do its rows scroll.
func _fill_ledger_card() -> void:
	var i: int = s.turn
	var lg := ledger(i)
	var inner: float = lay.table.size.x - 2.0 * Kit.PANEL_PAD.x
	var parts: Array = []
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", px(8))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := _wpt(_centered(_pb_title("THIS TURN")), inner)
	v.add_child(t)
	parts.append(t.text)
	var rows: Array = []   # each row's [label, amount (signed, or the From total), why lines, dice faces]
	rows.append(["From", str(lg.from), [], []])
	var faces: Array = last_r.get("faces", s.seats[i].last_roll)
	var note := _roll_note(i)
	# #115 (Ben's card "Gray dice, drop that line (Recommended)"): a failed Hubris scores 0, so nothing says its dice score
	var notes := [] if last_r.get("hubris", "") == "lost" else [roll_words(faces)]
	if note != "":
		notes.append_array(note.split(" · ", false))   # 0.38.0d: each a whole sentence (_roll_note)
	rows.append(["Roll", _signed_line(int(lg.rows[0][1])), notes, faces])
	for st in turn_steps:
		rows.append([str(st[0]), ledger_amount(st), [str(st[2]) if st.size() > 2 else ""], []])
	for k in rows.size():
		var row: Array = rows[k]
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(2))
		blk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", px(8))
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var a := _garamond_label(str(row[0]), 20, BONE)
		a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.add_child(a)
		# the roll's dice beside its label, wrapping where a long roll is wider than the row (they take the free width)
		var gap := HFlowContainer.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gap.add_theme_constant_override("h_separation", px(3))
		gap.add_theme_constant_override("v_separation", px(3))
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for f in row[3]:
			var dd := _die(_die_look(i, int(f)), px(LEDGER_DIE_PT), "")
			dd.custom_minimum_size = Vector2.ONE * px(LEDGER_DIE_PT)
			dd.set_meta("ledger_die", true)
			gap.add_child(dd)
		gap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		# one row of dice counted before the first layout (an HFlow reports no height until then); a roll long enough to
		# wrap is measured a row short and its rows scroll
		if not row[3].is_empty():
			gap.custom_minimum_size.y = px(LEDGER_DIE_PT)
		r.add_child(gap)
		var amt: String = str(row[1])
		var col: Color = BONE if k == 0 or amt == "Free" else (DANGER if amt.begins_with("−") else GOLD)
		var b := _cinzel_label(amt, 20.0, col, true)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.set_meta("ledger_amount", amt)
		r.add_child(b)
		blk.add_child(r)
		var shown_label: String = str(row[0])
		if k == 1:
			shown_label = "Roll: " + ", ".join(faces.map(func(f): return str(f)))   # the words the tests and the audit read
		parts.append(shown_label + " " + amt)
		for w in row[2]:
			if str(w) != "":
				blk.add_child(_wpt(_pb_text(str(w), MUTED), inner))
				parts.append(str(w))
		v.add_child(blk)
		if k < rows.size() - 1:
			v.add_child(_ledger_rule(Color(MUTED, 0.3), 0.5))
	v.add_child(_ledger_rule(Color(GOLD, 0.5), 1.0))
	var tr := HBoxContainer.new()
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := _cinzel_label("TOTAL", LEDGER_TOTAL_WORD_PT, Kit.ink("label"), true)
	tw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tw.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tr.add_child(tw)
	var tv := _cinzel_label(str(lg.total), LEDGER_TOTAL_PT, Kit.ink("score"), true)
	tv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(tv)
	tr.set_meta("ledger_total", true)
	v.add_child(tr)
	parts.append("TOTAL %d" % int(lg.total))
	ledger_words = " | ".join(parts)
	# the place: on the table's foot up to 8 under the Menu's foot, else the full height (the seat card's place)
	var full := _seat_rect()
	var fixed: float = 2.0 * Kit.PANEL_PAD.y + 10.0 + LEDGER_LOG_H + 10.0 + 52.0
	# measured in the tree (a wrapped label off it reports no height), then moved into its scroll below
	ledger_card.add_child(v)
	var rows_h: float = v.get_combined_minimum_size().y / pt_k
	ledger_card.remove_child(v)
	var over_table: bool = rows_h + fixed <= lay.table.end.y - full.position.y
	var reach := Rect2(lay.table.position.x, full.position.y, lay.table.size.x, (lay.table.end.y if over_table else full.end.y) - full.position.y)
	var holder := VBoxContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_constant_override("separation", 0)
	_put(ledger_card, holder, reach)
	# a BoxContainer lays its children out in whole pixels: with a whole-pixel height its last child (the card) ends on
	# the holder's foot, and not up to two pixels short of it (seen after Stage 12g's 6 pt shorter table)
	holder.size.y = roundf(holder.size.y)
	holder.custom_minimum_size.y = holder.size.y
	_pb_spacer(holder)
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	holder.add_child(pc)
	ledger_card.set_meta("riser", holder)
	ledger_card.set_meta("full", not over_table)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", px(10))
	pc.add_child(outer)
	var room: float = reach.size.y - fixed
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.custom_minimum_size.y = px(minf(rows_h, room))
	if not over_table:
		wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL   # full height: the rows at the top, the buttons at the foot
	outer.add_child(wrap)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(sc)
	sc.add_child(v)
	ledger_scroll = sc
	ledger_fade = null
	ledger_bar = null
	# Stage 12i: the match log mid-match (it left the Menu in 12h): the same log card the win screen's Match log opens,
	# over this card; its Close comes back here. Pewter, 44 tall, over Close (the gold one, the thing to press).
	outer.add_child(_pb_button("ledger_log", "Match log", _on_log, "outline", LEDGER_LOG_H))
	outer.add_child(_pb_button("ledger_close", "Close", _on_ledger_close, "main"))
	ledger_card.set_meta("scrolls", rows_h > room + 0.5)
	ledger_card.set_meta("rows_room", [rows_h, room])   # points: the rows' height and the room they have (tests, the handoff)
	if rows_h <= room + 0.5:
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		return
	# dragged, as a phone scrolls, with the engine's bar hidden; the cue (Ben's card "Add a fade cue (Rec.)", 10d2)
	var cue := _scroll_cue(sc, v, wrap)
	ledger_fade = cue.fade
	ledger_bar = cue.bar


## A rule across the ledger's rows (a hairline of this color and height in points).
func _ledger_rule(col: Color, hpt: float) -> ColorRect:
	var rule := ColorRect.new()
	rule.color = col
	rule.custom_minimum_size = Vector2(0, maxf(1.0, px(hpt)))
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


## Stage 12j: the scroll cue the ledger card has had since 10d2, for every list that scrolls (the ledger's rows, the log's
## moves, Test notes' sections): the list fades out over LEDGER_FADE_PT at each edge with more beyond it (a shader on
## the list, which every piece of it shares: use_parent_material), and a thin bar in the kit's warm muted shows beside
## it while it is dragged. sc fills wrap, a plain Control as tall as the list's window. Returns {fade, bar}.
func _scroll_cue(sc: ScrollContainer, content: Control, wrap: Control) -> Dictionary:
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var mat := ShaderMaterial.new()
	mat.shader = _ledger_fade_shader()
	content.material = mat
	for n in content.find_children("*", "CanvasItem", true, false):
		(n as CanvasItem).use_parent_material = true
	var bar := Panel.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(MUTED, 0.8)
	bs.set_corner_radius_all(int(ceil(LEDGER_BAR_PT * pt_k / 2.0)))
	bar.add_theme_stylebox_override("panel", bs)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.modulate.a = 0.0
	wrap.add_child(bar)
	var sync := _EveryFrame.new()
	sync.each = _cue_edges.bind(sc, mat, bar)
	wrap.add_child(sync)
	sc.scroll_started.connect(_cue_drag.bind(sc, mat, bar, true))
	sc.scroll_ended.connect(_cue_drag.bind(sc, mat, bar, false))
	_cue_edges(sc, mat, bar)
	return {"fade": mat, "bar": bar}


## The rows fade out toward an edge of their window (canvas y, the same space as get_global_rect) where more lie beyond.
func _ledger_fade_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform float top_y = 0.0;
uniform float foot_y = 100000.0;
uniform float fade_px = 1.0;
uniform float fade_top = 0.0;
uniform float fade_foot = 0.0;
varying float wy;
void vertex() {
	wy = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}
void fragment() {
	float a = 1.0;
	a *= mix(1.0, smoothstep(top_y, top_y + fade_px, wy), fade_top);
	a *= mix(1.0, 1.0 - smoothstep(foot_y - fade_px, foot_y, wy), fade_foot);
	COLOR.a *= a;
}
"""
	return sh


## Which edges of the ledger card's rows have more beyond them: [above, below].
func ledger_edges() -> Array:
	return scroll_edges(ledger_scroll)


## The cue for where a list is: each edge with more beyond it fades out over LEDGER_FADE_PT, and the bar beside it is as
## long as the part in view is of the whole, at its place. Every frame while the list is up (_EveryFrame).
func _cue_edges(sc: ScrollContainer, mat: ShaderMaterial, bar: Panel) -> void:
	if mat == null or sc == null or not is_instance_valid(sc):
		return
	var e := scroll_edges(sc)
	var r: Rect2 = sc.get_global_rect()
	mat.set_shader_parameter("top_y", r.position.y)
	mat.set_shader_parameter("foot_y", r.end.y)
	mat.set_shader_parameter("fade_px", minf(LEDGER_FADE_PT * pt_k, r.size.y * 0.45))
	mat.set_shader_parameter("fade_top", 1.0 if e[0] else 0.0)
	mat.set_shader_parameter("fade_foot", 1.0 if e[1] else 0.0)
	if bar == null or not is_instance_valid(bar):
		return
	var sb := sc.get_v_scroll_bar()
	var h: float = sc.size.y
	var whole: float = maxf(1.0, sb.max_value - sb.min_value)
	var bh: float = h * clampf(sb.page / whole, 0.1, 1.0)
	var by: float = (h - bh) * clampf(sb.value / maxf(1.0, whole - sb.page), 0.0, 1.0)
	var w: float = LEDGER_BAR_PT * pt_k
	# in the panel's right margin: a third of the way from the list's edge to the panel's rim
	bar.position = Vector2(sc.size.x + Kit.PANEL_PAD.x * pt_k * 0.35 - w / 2.0, by)
	bar.size = Vector2(w, bh)


## The bar shows while the list is dragged and goes when the drag ends: a Quiet fade either way (Reduce Motion keeps it);
## still or headless it shows and goes at once.
func _cue_drag(sc: ScrollContainer, mat: ShaderMaterial, bar: Panel, on: bool) -> void:
	if bar == null or not is_instance_valid(bar):
		return
	_cue_edges(sc, mat, bar)
	if not animate:
		bar.modulate.a = 1.0 if on else 0.0
		return
	var t := bar.create_tween()
	if not on:
		t.tween_interval(0.3)
	t.tween_property(bar, "modulate:a", 1.0 if on else 0.0, QUIET_S)


## The seats the target card has a row for, when an ability that picks a player is armed on the turn screen: every seat
## whose window takes part (a target, or refused with a reason), when at least one can be picked. [] otherwise.
func _target_seats() -> Array:
	if act.is_empty() or view != "turn" or s.phase == Rules.OVER:
		return []
	if act_key() == "bite" and act.by == s.turn:
		return []   # Stage 12f: Bite's targets are tiles on its band card (_table_card)
	var out := []
	var any := false
	for i in s.seats.size():
		var ai := _arm_info(i)
		if ai.get("target", false):
			any = true
			out.append(i)
		elif ai.has("why"):
			out.append(i)
	return out if any else []


## The target card's sentence: what the ability does, in full. "" for Spark: its rows say it, each with that player's own
## loss (#116, Ben's card "Same lines as iPhone (Recommended)"; the sentence said only the penalty), and out of turn its
## title says whose Spark it is.
func _target_sentence(k: String) -> String:
	var cfg: Dictionary = s.cfg
	match k:
		"strike":
			return "They choose to lose %d or lend you a die %s." % [int(cfg.strike_loss), loan_words(int(cfg.strike_rounds))]
		"deal":
			return "They choose to pay you %d or lend you a die %s." % [int(cfg.deal_pay), loan_words(int(cfg.deal_rounds))]
		"bite":
			return "Steal %d of their points, plus a fifth of their lead over you, %d\u00a0at\u00a0most." % [int(cfg.bite_steal), int(cfg.bite_max)]
		"aura":
			return "On their next turn, they roll one die twice and keep the lower. You gain %d." % int(cfg.aura_gain)
		"whisper":
			if Rules.whisper_costs(s, act.by, act.key == "grasp"):
				return "Swap your lowest die for their highest before your roll scores. It costs %d because your roll would send you to Purgatory." % int(cfg.whisper_save_cost)
			return "Swap your lowest die for their highest before your roll scores."
		"charm":
			return "They lend you one of their dice %s." % loan_words(int(cfg.charm_rounds))
	return ""


## A target card row's words: what picking this player does, or why they cannot be picked.
## full: the card has no room for its sentence, so Aura's and Spark's rows say what the ability does (#113).
func _target_row_words(k: String, i: int, info: Dictionary, full := false) -> String:
	if info.has("why"):
		return str(info.why)
	var q = s.seats[i]
	var sup: int = int(s.cfg.superiority_loss) if q.sin == "pride" and q.armed and not q.purgatory else 0
	# 0.38.0d (D10): every row says what picking this player does, verb first ("Costs them 50 or lends a die")
	if sup > 0:
		return "Costs %s %d too (Superiority)" % (["you", sup] if act.by == s.turn else [sin_name(act.by), sup])
	match k:
		"strike":
			return "Costs them %d or lends you a die" % int(s.cfg.strike_loss)
		"deal":
			return "Pays you %d or lends you a die" % int(s.cfg.deal_pay)
		"bite":
			return "Steals %d" % Rules.bite_steal_for(s, act.by, i)
		"aura":
			return "One die rolls twice, keeps the lower" if full else "Slows their next roll"
		"charm":
			return "Lends you a die"
		"spark":
			var sd: int = _spark_die(i)
			if sd < 0:
				return ""
			var cost: int = _spark_cost(i, sd)
			return "Rerolls their %d%s" % [s.seats[i].last_roll[sd], "; 1 to 3 costs %d" % cost if full and cost > 0 else ""]
		"whisper":
			var best := Rules.whisper_best(s, act.by, i, act.key == "grasp")
			if not best.is_empty():
				var gave: int = s.seats[act.by].last_roll[best[0]]
				var got: int = s.seats[i].last_roll[best[1]]
				if Rules.whisper_costs(s, act.by, act.key == "grasp"):
					if not Rules.whisper_saves(s, act.by, gave, got, act.key == "grasp"):
						return "Costs %d, still Purgatory" % int(s.cfg.whisper_save_cost)
					return "Swaps your %d for their %d: −%d" % [gave, got, int(s.cfg.whisper_save_cost)]
				var gain: int = Rules.face_score(s.cfg, got) - Rules.face_score(s.cfg, gave)
				return "Swaps your %d for their %d%s" % [gave, got, (": +%d" % gain) if gain > 0 else ""]
	# Spark, Whisper and the rest: the words the windows' badges have said since Stage 7e (Reroll 6, +60: your 1 for 6),
	# capitalized
	var bw := str(info.get("badge", ""))
	return bw.left(1).to_upper() + bw.substr(1)


## What Spark of Rage takes from seat i if their die j lands 1, 2 or 3: what the die scored and the penalty, at most the
## points they have (#115, Ben's card "Show the full loss (Recommended)"). As Rules.use does it, step by step.
func _spark_cost(i: int, j: int) -> int:
	var q = s.seats[i]
	return mini(q.points, Rules.face_score(s.cfg, q.last_roll[j]) * q.last_mult + Rules.spark_loss(s.cfg))


## The target card (Ben's card "Target card from the button (Rec.)"): on the felt, under the name line, while an ability that
## picks a player is armed: the ability and its cost, what it does, then a row for each player: their window, tag and
## points in their seat color, what picking them does or why not, and PICK (pewter; off with a reason, lit once picked).
## The windows still take the tap. Its rows are the ones the windows show; nothing is decided here.
func _target_card(seats_in: Array, r: Rect2) -> Control:
	var k := act_key()
	var cost: int = 0 if act.key == "grasp" else Rules.price_now(s, act.by, act.key)
	# Stage 12h (chat's call after 12f-1): the ability's name on one line, its cost or FREE a badge beside it in the
	# tokens' cost line (Cinzel Bold 13, gold as on the armed token); title_w keeps the old words for the tests and the log
	var name_w: String = Sins.ability_name(k).to_upper()
	if k == "spark" and act.by != s.turn:
		# 0.38.0e item 5 (Ben's card "Title it 'Player 3’s Spark' (Recommended)"): out of turn the title names the chooser
		name_w = (seat_name(act.by) + "’s Spark").to_upper()
	var badge_w := ""
	if cost > 0:
		badge_w = "%d POINTS" % cost
	elif act.key != "grasp":
		badge_w = "FREE"   # 0.38.0d (D11): one header pattern, FREE included (Whisper and Spark had no badge)
	var title_w: String = name_w + (" · %d" % cost if cost > 0 else (" · FREE" if badge_w != "" else ""))
	var sentence := _target_sentence(k)
	var n: int = seats_in.size()
	# its height: the header (the title and Cancel, 44), the sentence, the rows; where the card is short the rows are 44
	# (a PICK's height), then the sentence goes, then the gaps close to 4. Stage 12h: always the kit's pewter panel, as
	# every other card (the slim strip edge of 10d2 lost its corner frame); where the kit's 30 top and bottom do not fit,
	# Hubris's 18 (HUBRIS_PAD_Y).
	var head_w := func(iw: float) -> float:   # the room left of Cancel
		return iw - _cancel_w() - 10.0
	# a short row: a PICK's 44, or its two lines where whole-pixel type makes them taller (46.5 on a 500 x 500 window)
	var low_row: float = maxf(44.0, _text_h(_cinzel_label("0", 16, BONE, true), 100.0) + _text_h(_garamond_label("0", 16, BONE), 100.0))
	var plan := func(pad: Vector2) -> Dictionary:
		var iw: float = r.size.x - 2.0 * pad.x
		var ih: float = r.size.y - 2.0 * pad.y
		var th: float = 44.0 if _cinzel_w(name_w, 20) <= px(head_w.call(iw)) else maxf(_text_h(_pb_title(name_w), head_w.call(iw)) + (18.0 if badge_w != "" else 0.0) if lay.land else _text_h(_pb_title(title_w), head_w.call(iw)), 44.0)
		var sh: float = _text_h(_pb_text(sentence), iw) if sentence != "" else 0.0
		var need := func(with_s: bool, rh: float, g: float) -> float:
			return th + (g + sh if with_s else 0.0) + n * (g + rh)
		var rh := 52.0
		var g := 8.0
		var ws: bool = sentence != ""
		if need.call(ws, rh, g) > ih:
			rh = low_row
		if ws and need.call(true, rh, g) > ih:
			ws = false
			if need.call(false, 52.0, g) <= ih:
				rh = 52.0
		if need.call(ws, rh, g) > ih:
			g = 4.0
		return {"pad": pad, "iw": iw, "ih": ih, "row_h": rh, "gap": g, "with_s": ws, "need": need.call(ws, rh, g)}
	var pl: Dictionary = plan.call(Kit.PANEL_PAD)
	var short: bool = pl.need > pl.ih
	if short:
		pl = plan.call(Vector2(Kit.PANEL_PAD.x, HUBRIS_PAD_Y))
		if pl.need > pl.ih:   # the smallest window (500 x 500), its rows taller than 44: the top and foot take what is left
			pl = plan.call(Vector2(Kit.PANEL_PAD.x, clampf((r.size.y - pl.need) / 2.0, PICK_PAD_LOW, HUBRIS_PAD_Y)))
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", (pl.pad as Vector2) * pt_k, null, pt_k)
	pc.set_meta("felt_card", "target")
	pc.set_meta("short_pad", short)
	var inner_w: float = pl.iw
	var row_h: float = pl.row_h
	var gap: float = pl.gap
	var with_sentence: bool = pl.with_s
	if k == "aura" and not with_sentence:
		badge_w += " · YOU GAIN %d" % int(s.cfg.aura_gain)   # #115 (Ben's card "Add it under the title (Recommended)"): the sentence says it where it fits
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	v.alignment = BoxContainer.ALIGNMENT_CENTER   # as much room over its lines as under them
	pc.add_child(v)
	# Stage 12f: Cancel in the header, beside the title (a Cancel row at the foot did not fit the iPhone at 4 players)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", px(10))
	head.custom_minimum_size = Vector2(0, 44.0 * pt_k)
	head.set_meta("target_head", true)
	# the name and its badge side by side where both fit beside Cancel (Charm); else the badge under the name, both in the
	# header's 44 (Strike, Aura: 273 and 267 of 215 pt on the iPhone; the type is not shrunk: the brief's rule)
	var name_one: bool = _cinzel_w(name_w, 20) <= px(head_w.call(inner_w))
	if name_one:
		# measured here, with the badge as it is drawn: Aura's is longer where its sentence goes
		var beside: bool = _cinzel_w(name_w, 20) + (px(TARGET_BADGE_GAP) + _cinzel_w(badge_w, 13) if badge_w != "" else 0.0) <= px(head_w.call(inner_w))
		var tb: BoxContainer = HBoxContainer.new() if beside else VBoxContainer.new()
		tb.alignment = BoxContainer.ALIGNMENT_CENTER
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.add_theme_constant_override("separation", px(TARGET_BADGE_GAP) if beside else 0)
		tb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tb.set_meta("badge_beside", beside)
		var t := _pb_title(name_w)
		t.autowrap_mode = TextServer.AUTOWRAP_OFF
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t.set_meta("target_title", true)
		tb.add_child(t)
		if badge_w != "":
			var bl := _cinzel_label(badge_w, 13, GOLD, true)
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bl.set_meta("target_badge", true)
			tb.add_child(bl)
			if not beside:
				tb.add_theme_constant_override("separation", _under_gap(t, bl))
		head.add_child(tb)
	else:
		# a name wider than the room on its own (none today)
		if not lay.land:
			push_error("the target card: ‘%s’ does not fit one line beside Cancel (%.0f of %.0f pt)" % [name_w, _cinzel_w(name_w, 20) / pt_k, head_w.call(inner_w)])
		else:
			# #80, sideways (Ben's card "Title on two lines (Recommended)"): two lines, never more
			var room_h: float = _text_h(_pb_title("A\nA"), head_w.call(inner_w))
			if _text_h(_pb_title(name_w), head_w.call(inner_w)) > room_h + 0.5:
				push_error("the target card: ‘%s’ needs more than two lines beside Cancel (%.0f pt)" % [name_w, head_w.call(inner_w)])
		var t2 := _wpt(_pb_title(name_w if lay.land else title_w), head_w.call(inner_w))
		t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tv := VBoxContainer.new()
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 0)
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(t2)
		if badge_w != "" and lay.land:   # upright the badge's words are in the title
			var bl2 := _cinzel_label(badge_w, 13, GOLD, true)
			bl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tv.add_child(bl2)
		head.add_child(tv)
	var cancel := _pb_button("back", "Cancel", _on_back, "outline", 44.0)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_END
	cancel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cancel.custom_minimum_size.x = _cancel_w() * pt_k
	cancel.set_meta("words", "Cancel")
	head.add_child(cancel)
	v.add_child(head)
	if pl.need > pl.ih + 0.01:
		push_error("the target card: %d rows do not fit the felt even with 12 pt top and bottom (%.0f of %.0f pt)" % [n, pl.need, pl.ih])
	felt_words = [title_w, sentence if with_sentence else ""]
	if with_sentence:
		var sl := _wpt(_pb_text(sentence, MUTED), inner_w)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(sl)
	target_rows = []
	var pick_w := 84.0
	for i in seats_in:
		var info := _arm_info(i)
		var words := _target_row_words(k, i, info, not with_sentence)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(10))
		row.custom_minimum_size = Vector2(0, row_h * pt_k)
		row.set_meta("target_row", i)
		var art_w: float = 34.0 * row_h / 52.0
		# the window beside the words where both fit on one line; else the words have the row
		var room: float = inner_w - pick_w - 10.0
		var words_w: float = room
		if garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x <= px(room - art_w - 10.0):
			words_w = room - art_w - 10.0
			var art := _pb_art(str(s.seats[i].sin), art_w)
			if info.has("why"):
				art.modulate = Color(1, 1, 1, 0.4)
			row.add_child(art)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 0)
		var nm := _cinzel_label("%s · %d" % [seat_tag(i), s.seats[i].points], 16, SEAT_COLORS[i], true)
		col.add_child(nm)
		# Spark's words where they do not fit one line (the folded Duo held sideways): "1 to 3 costs 70" stays whole
		var one: bool = garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x <= px(words_w)
		var wl := _wpt(_garamond_label(words if one else words.replace("; ", ";\n"), 16, MUTED if info.has("why") else BONE), words_w)
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(wl)
		row.add_child(col)
		var b := _pb_button("pick%d" % i, "Pick", _on_target.bind(i), "outline", 44.0)
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.custom_minimum_size.x = pick_w * pt_k
		if info.has("why"):
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.45)
		b.set_meta("words", "%s · %s" % [seat_tag(i), words])
		row.add_child(b)
		v.add_child(row)
		target_rows.append({"seat": i, "words": words, "node": row})
	return pc


## 0.38.0e step 8 (Ben's cards "4 pt between ink (Rec.)", session #15, and "Build 4 pt (Recommended)", session #20): the
## separation (pixels) that puts the cost's ink TARGET_UNDER_INK under the name's, the two stacked one line each at their
## own height (a VBox at its children's minimum, no stylebox): the name's line foot below its ink, plus the cost's line top
## above its ink, taken from the glyphs' outlines (_line_ink), so a new font, size or text needs nothing. Logs an error if
## the two lines no longer fit the header's 44 pt.
func _under_gap(name_l: Label, cost_l: Label) -> int:
	var nf: Font = name_l.get_theme_font("font")
	var cf: Font = cost_l.get_theme_font("font")
	var nh: float = nf.get_height(name_l.get_theme_font_size("font_size"))
	var ch: float = cf.get_height(cost_l.get_theme_font_size("font_size"))
	var now: float = (nh - _line_ink(name_l).end.y) + _line_ink(cost_l).position.y
	var sep := int(round(TARGET_UNDER_INK * pt_k - now))
	if nh + sep + ch > 44.0 * pt_k + 0.5:
		push_error("the target card: ‘%s’ over ‘%s’ with %.0f pt between their ink is %.1f pt, over the header’s 44" % [name_l.text, cost_l.text, TARGET_UNDER_INK, (nh + sep + ch) / pt_k])
	return sep


## Hubris's odds as words for the ten marks: n in 10 to win and the rest to lose, "Under 1 in 10" and "Over 9 in 10" at
## the ends, so the two lines always add up to the marks.
func odds_words(pct: int) -> Array:
	var n: int = int(round(pct / 10.0))
	if n == 0 and pct > 0:
		return ["Under 1 in 10", "Over 9 in 10"]
	if n == 10 and pct < 100:
		return ["Over 9 in 10", "Under 1 in 10"]
	return ["About %d in 10" % n, "About %d in 10" % (10 - n)]


## The Hubris card (Ben's card "Marks + words (Rec.)"): on the felt from the line under the score while Hubris is armed before the
## roll: HUBRIS, what the roll must beat and with how many dice, ten marks with the chance to win filled, and the two
## outcomes in words.
func _hubris_card(r: Rect2) -> Control:
	var p = s.seats[s.turn]
	var bar := Rules.hubris_target(s)
	var n_seats: int = s.seats.size()
	var prev: int = (s.turn + n_seats - 1) % n_seats
	var pct := hubris_odds(p.dice, bar, p.lethargic)
	var ow := odds_words(pct)
	# Stage 12f: the big card holds its own buttons, with HUBRIS_PAD_Y top and bottom (the kit's 30 left no gaps)
	var pad := Vector2(Kit.PANEL_PAD.x, HUBRIS_PAD_Y)
	var inner_w: float = r.size.x - 2.0 * pad.x
	var sentence := "With your %s." % dice_text(p.dice)
	if not s.seats[prev].last_roll.is_empty() and bar == int(s.seats[prev].last_score):
		# 0.38.0d (D15): a sentence (it opened with a parenthetical)
		sentence = "Roll your %s to beat %s’s last roll." % [dice_text(p.dice), seat_name(prev)]
		if _text_h(_pb_text(sentence), inner_w) > PB_LINE:
			sentence = "Roll your %s to beat %s’s last roll." % [dice_text(p.dice), seat_tag(prev)]   # a long name: its tag, on one line
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", pad * pt_k, null, pt_k)
	pc.set_meta("felt_card", "hubris")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)   # the room between its lines: _hubris_gap
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(v)
	var t := _wpt(_pb_title("HUBRIS"), inner_w)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var beat := _cinzel_label("BEAT %d" % bar, 40, Kit.ink("score"), true)
	beat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	beat.set_meta("hubris_beat", true)
	v.add_child(beat)
	var sl := _wpt(_pb_text(sentence), inner_w)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sl)
	var marks := _Marks.new()
	marks.count = 10
	marks.filled = int(round(pct / 10.0))
	marks.on = GOLD
	marks.off = MUTED
	marks.k = pt_k
	marks.custom_minimum_size = Vector2(0, HUBRIS_METER * pt_k)
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(marks)
	felt_marks = marks
	var win := "%s: the roll scores %d more." % [ow[0], int(s.cfg.hubris_win_add)]
	var lose := "%s: it scores 0." % ow[1]
	var chance: String = ow[0].trim_prefix("About ")
	# the emphasis as mocked (Stage 10d2): the chance to win in bold gold, the 80 in bold, the 0 red
	var win_bb := "%s[b][color=#%s]%s[/color][/b]: the roll scores [b]%d more[/b]." % [ow[0].trim_suffix(chance), GOLD.to_html(false), chance, int(s.cfg.hubris_win_add)]
	var lose_bb := "%s: it scores [color=#%s]0[/color]." % [ow[1], DANGER.to_html(false)]
	# #109 (Ben's card "Break after the colon (Recommended)"): where it is too long for one line; no word is left alone
	var win_drawn := win
	var tail: Array = [[": the roll scores ", false], ["%d more" % int(s.cfg.hubris_win_add), true], [".", false]]
	if _parts_w([[ow[0].trim_suffix(chance), false], [chance, true]] + tail) > px(inner_w):
		win_drawn = win.replace(": ", ":\n")
		win_bb = win_bb.replace(": the", ":\nthe")
	felt_rich = []
	for bb in [win_bb, lose_bb]:
		var l := _rich_text(bb, 16, BONE, inner_w)
		l.set_meta("rich", true)
		v.add_child(l)
		felt_rich.append(l)
	felt_words = ["HUBRIS", "BEAT %d" % bar, sentence, win, lose]
	# Cancel (pewter) and Roll with Hubris (the gold frame: the one thing to press), 44 tall, clear of the panel's corners
	# #80 (Ben's card "Build both (Recommended)"): sideways, where Roll with Hubris does not fit beside Cancel, it is above it
	var beside_w: float = inner_w - (HUBRIS_BTN_IN - pad.x) - (maxf(HUBRIS_BTN_IN, Kit.panel_reach(r.size * pt_k, pt_k) / pt_k + HUBRIS_FLEUR_CLEAR) - pad.x) - _cancel_w() - 8.0
	var stack: bool = lay.land and _cinzel_w("Roll with Hubris", 13) > frame_words_px(px(beside_w), 44.0 * pt_k)
	var row: BoxContainer = HBoxContainer.new() if not stack else VBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	var edge := MarginContainer.new()
	# Stage 12h (chat's call after 12f-1): Roll with Hubris's right fleur ends HUBRIS_FLEUR_CLEAR clear of the corner
	# ornament's metal (Kit.panel_reach: how far in it reaches at its widest); at HUBRIS_BTN_IN it was about 2 pt clear
	var right_in: float = pad.x if stack else maxf(HUBRIS_BTN_IN, Kit.panel_reach(r.size * pt_k, pt_k) / pt_k + HUBRIS_FLEUR_CLEAR)
	edge.add_theme_constant_override("margin_left", px(0.0 if stack else HUBRIS_BTN_IN - pad.x))
	edge.add_theme_constant_override("margin_right", px(right_in - pad.x))
	edge.set_meta("hubris_right_in", right_in)
	edge.add_child(row)
	var cancel := _pb_button("back", "Cancel", _on_back, "outline", 44.0)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if not stack else Control.SIZE_SHRINK_CENTER
	cancel.custom_minimum_size.x = _cancel_w() * pt_k
	cancel.set_meta("words", "Cancel")
	row.add_child(cancel)
	var roll := Button.new()
	roll.focus_mode = Control.FOCUS_NONE
	roll.text = "Roll with Hubris"
	roll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll.custom_minimum_size.y = 44.0 * pt_k
	_kit_primary(roll, 44.0 * pt_k)
	var roll_w: float = inner_w if stack else inner_w - (HUBRIS_BTN_IN - pad.x) - (right_in - pad.x) - _cancel_w() - 8.0
	_fit_name(roll, 16, frame_words_px(px(roll_w), 44.0 * pt_k), true)
	roll.pressed.connect(_on_roll)
	roll.set_meta("key", "roll")
	roll.set_meta("words", "Roll with Hubris · Beat %d: about %d%%. Win: +%d. Lose: 0." % [bar, pct, int(s.cfg.hubris_win_add)])
	btn["roll"] = roll
	row.add_child(roll)
	if stack:
		row.move_child(roll, 0)
	v.add_child(edge)
	# its real line, not a set height: the text is larger on a small window
	var beat_h: float = beat.get_theme_font("font").get_height(beat.get_theme_font_size("font_size")) / pt_k
	var need: float = _text_h(_pb_title("HUBRIS"), inner_w) + beat_h + _text_h(_pb_text(sentence), inner_w) + HUBRIS_METER + _text_h(_pb_text(win_drawn), inner_w) + _text_h(_pb_text(lose), inner_w) + 44.0
	if stack:
		need += 44.0 + 8.0
	var rows: Array = v.get_children()
	var air: Array = range(rows.size() - 1).map(func(i): return _line_air(rows[i]).y + _line_air(rows[i + 1]).x)
	# the room is the same at every chance to win: where the longest outcome takes two lines, a shorter one leaves its second
	var line: float = _text_h(_pb_text("A\nA"), inner_w) - _text_h(_pb_text("A"), inner_w)
	var kept: float = line if win_drawn == win and _parts_w([["Under 1 in 10", true]] + tail) > px(inner_w) else 0.0
	var free: float = r.size.y - 2.0 * pad.y - need - kept
	var rooms: Array = _hubris_rooms(air, _hubris_gap(air, free))
	for i in range(rooms.size() - 1, -1, -1):
		var room := Control.new()
		room.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.custom_minimum_size.y = rooms[i] * pt_k
		room.set_meta("room", true)
		v.add_child(room)
		v.move_child(room, i + 1)
		need += rooms[i]
	pc.set_meta("need_pt", need)
	pc.set_meta("tall_pt", need + kept + 2.0 * pad.y)   # as tall as its lines ask (_hubris_place)
	if need > r.size.y - 2.0 * pad.y + 0.01:   # the rooms share out all that is free: their sum can land a rounding over it
		push_error("the Hubris card does not fit the felt (%.2f of %.2f pt)" % [need, r.size.y - 2.0 * pad.y])
	return pc


## The Hubris card's place, points: beside the table sideways, under the score bar where the players sit round the table;
## (from 8 under what stands over it to 8 over what stands under it: its lines ask for 24 points between them, Ben: "24 looks
## the best in terms of text spacing"; the card is then only as tall as they need, _hubris_fit); on a low screen held
## sideways it may go down over the Menu to the column's foot (Ben's card "Cover Menu (Recommended)", 2026-12-30);
## upright from the table's top to the hint's foot, or 8 over the abilities where its lines ask for it, over the score bar (#109, Ben's cards "Cover it (Recommended)", "Cover it
## here too (Recommended)"), and never higher: the tags under the players stay whole (#111, his card "Tighter card").
func _hubris_place(foot: float) -> Rect2:
	if lay.side_col:
		var side := _side_card_rect()
		var more: float = maxf(0.0, lay.side_gap - 8.0)
		var at := Rect2(side.position.x, side.position.y - more, side.size.x, side.size.y + 2.0 * more)
		if lay.side_short:
			at.end.y = lay.bottom.end.y
		return at
	var tbl: Rect2 = lay.table
	var top: float = tbl.position.y
	foot = maxf(foot, lay.tokens.position.y - 8.0)
	if lay.around:
		top = _under_bar()
	return Rect2(tbl.position.x, top, tbl.size.x, foot - top)


## Its place once it is made (r: the most it may take): as tall as its lines ask. Beside the table, in the middle of what is
## over the Menu, or standing on the column's foot where that is too low for it; elsewhere from the top to the hint's foot at least.
func _hubris_fit(r: Rect2, foot: float, tall: float) -> Rect2:
	if lay.side_col:
		var hh: float = minf(r.size.y, tall)
		var free: float = minf(r.end.y, lay.menu.position.y - 8.0) - r.position.y
		return Rect2(r.position.x, r.position.y + (free - hh) / 2.0 if hh <= free else r.end.y - hh, r.size.x, hh)
	return Rect2(r.position, Vector2(r.size.x, clampf(tall, minf(foot - r.position.y, r.size.y), r.size.y)))


## The room between the Hubris card's lines on this screen, from letters to letters (points): what Ben picked for it, or
## the most whole points that fit. air: each gap's empty height inside the lines themselves; free: the height the lines leave.
## Lines whose type rounds up may miss by up to HUBRIS_OVER in all: each gap then gives its share, not a whole point.
func _hubris_gap(air: Array, free: float) -> float:
	var over := func(g: float) -> float: return _hubris_rooms(air, g).reduce(func(a, b): return a + b, 0.0) - free
	var gap: float = HUBRIS_ROOM_AROUND if lay.around else HUBRIS_ROOM
	while gap > 0.0 and over.call(gap) > HUBRIS_OVER:
		gap -= 1.0
	var open: int = air.filter(func(a): return a < gap).size()
	return gap - maxf(0.0, over.call(gap)) / maxi(1, open)


## The height to put between each two lines so their letters are gap apart.
func _hubris_rooms(air: Array, gap: float) -> Array:
	return air.map(func(a): return maxf(0.0, gap - a))


## The width of a sentence of [words, bold] parts in Garamond 16, pixels, as _rich_text sets them.
func _parts_w(parts: Array) -> float:
	var w := 0.0
	for p in parts:
		w += (garamond_bold if p[1] else garamond).get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
	return w


## The empty height inside a line of text over its letters (x) and under them (y), points; none on anything else.
func _line_air(c: Control) -> Vector2:
	if not (c is Label or c is RichTextLabel):
		return Vector2.ZERO
	var rich: bool = c is RichTextLabel
	var f: Font = c.get_theme_font("normal_font" if rich else "font")
	var fs: int = c.get_theme_font_size("normal_font_size" if rich else "font_size")
	var ink: Vector2 = _ink_rows(f, fs, c.get_parsed_text() if rich else c.text)
	return Vector2(ink.x, f.get_height(fs) - ink.x - ink.y) / pt_k


## The felt's card for this build of the turn screen, placed on the controls layer, and its Notice motion: it rises in
## when it is new; the one it replaces fades out where it was (a ghost of the last page's card, its buttons off).
func _felt_cards(ui: Control, seats_in: Array) -> void:
	var old: Control = felt_card if felt_card != null and is_instance_valid(felt_card) else null
	felt_card = null
	felt_words = []
	felt_marks = null
	felt_rich = []
	target_rows = []
	var key := ""
	var tbl: Rect2 = lay.table
	# the foot: the hint's foot where the hint is under the table (every layout today), else the table's
	var foot: float = lay.hint.end.y if lay.hint.position.y >= tbl.end.y - 0.5 else tbl.end.y
	if not seats_in.is_empty() and not (cpu_turn() and not person_acting()):   # a CPU aims with no card, its target alone lit (#117)
		# under the score (Ben's card "Start under the score (Rec.)", after 10d's first half): Stage 12g, under the score
		# bar (_under_bar), so the bar stays in view
		var top: float = _under_bar()
		var r := _side_card_rect() if lay.side_col else Rect2(tbl.position.x, top, tbl.size.x, foot - top)
		felt_card = _target_card(seats_in, r)
		_put(ui, felt_card, r)
		key = "target:%s:%d:%d" % [act.key, int(act.by), s.turn_count]
	elif s.phase == Rules.FATE and not act.is_empty() and act.by == s.turn and act_key() == "hubris":
		var r2 := _hubris_place(foot)
		felt_card = _hubris_card(r2)
		r2 = _hubris_fit(r2, foot, felt_card.get_meta("tall_pt"))
		_put(ui, felt_card, r2)
		if r2.intersects(lay.menu):
			help_btn.visible = false   # under the card it takes no tap, so it is not drawn; the page after the card has it again
		key = "hubris:%d" % s.turn_count
	if felt_card != null and title != null and is_instance_valid(title) and title.has_meta("hint"):
		title.visible = false   # the card is over the hint's place and says what it would
	if key != felt_seen and animate:
		if felt_card != null:
			_notice_in(felt_card)
		if old != null and felt_seen != "":
			var par := old.get_parent()
			if par != null:
				par.remove_child(old)
			ui.add_child(old)
			old.set_meta("felt_ghost", true)
			_moment()   # its own NOTICE_OUT fade, below
			old.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for b in _buttons_in(old):
				b.disabled = true
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tw := old.create_tween()
			tw.tween_property(old, "modulate:a", 0.0, NOTICE_OUT)
			tw.tween_callback(old.queue_free)
	felt_seen = key


## Spark of Rage on another player's turn, named (Ben's card "All of it (Rec.)"): the seat Wrath's strip names, the turn
## player, when Wrath (seat i, not the turn player) may Spark their roll of this turn now and it shows a 5 or 6; -1 if
## not. Other targets (a rival's older roll) keep the old way: Spark arms and a window is tapped.
func spark_named(i: int) -> int:
	if s == null or i < 0 or i >= s.seats.size() or i == s.turn or view != "turn" or not act.is_empty():
		return -1
	if s.seats[i].sin != "wrath" or (s.phase != Rules.GAMBIT and s.phase != Rules.END):
		return -1
	var t: int = s.turn
	var j := _spark_die(t)
	if j < 0 or Rules.block(s, "spark", {"by": i, "target": t, "index": j}) != "":
		return -1
	# named only when the turn player is its one target: with another player's roll open to it too, naming one would
	# hide the other, so it arms and a player is picked as before
	for o in s.seats.size():
		if o != i and o != t:
			var jo := _spark_die(o)
			if jo >= 0 and Rules.block(s, "spark", {"by": i, "target": o, "index": jo}) == "":
				return -1
	return t


## SPARK P1's 6 tapped: Spark of Rage on that die, at once.
func _on_spark_named(by: int, t: int) -> void:
	if spark_named(by) != t:
		_refresh()
		return
	_on_ability("spark", by, {"target": t, "index": _spark_die(t)})
	_step()


## The match log card: every move, newest first, scrolling; Copy log and Close.
func _fill_log_card() -> void:
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_log): MATCH LOG in gold leaf on
	# the Menu's line, its explaining line, the moves as small framed cards on the kit's panel, scrolling inside it with
	# the scroll cue (_scroll_cue), and Copy log and Close fixed under it. The same from the win screen, Last match and
	# the ledger card's Match log (mid-match the Menu stays live at the title's right: nothing here takes its taps).
	var cw: float = _pb_width()
	var x0: float = (lay.w - cw) / 2.0
	var title := _centered(_pb_title("MATCH LOG"))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(log_card, title, Rect2(x0, 6.0, cw, 44.0))
	var sub_words := "Every move, newest first. R1 means round 1."   # Stage 12j (Ben's card after 12j steps 2b-4, "Drop 'in brackets' (Rec.)")
	var sub := _wpt(_centered(_pb_text(sub_words, MUTED)), cw)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: float = _text_h(_pb_text(sub_words, MUTED), cw)
	_put(log_card, sub, Rect2(x0, 6.0 + 44.0 + 6.0, cw, sh))
	var foot: float = _read_foot(x0, cw) - 52.0
	var ftop: float = 6.0 + 44.0 + 6.0 + sh + 10.0
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(frame, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	_put(log_card, frame, Rect2(x0, ftop, cw, foot - 12.0 - ftop))
	frame.set_meta("subject", true)
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(wrap)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.set_meta("log_scroll", true)
	wrap.add_child(sc)
	log_scroll = sc
	log_list = VBoxContainer.new()
	log_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_list.add_theme_constant_override("separation", px(LOG_CARD_GAP))
	log_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.add_child(log_list)
	_fill_log(cw - 2.0 * Kit.PANEL_PAD.x)
	log_cue = _scroll_cue(sc, log_list, wrap)
	copy_btn = _pb_button("copy_log", copy_words, _on_copy_log)
	log_close_btn = _pb_button("close_log", "Close", _on_close_log, "main")
	_put(log_card, _pb_row([copy_btn, log_close_btn]), Rect2(x0, foot, cw, 52.0))
	_page_bg(log_card, Rect2(x0, ftop, cw, foot - 12.0 - ftop))


## The log card's list: the shown log's header, then its moves newest first, each a small framed card (Stage 12j): a head
## in Cinzel Bold 13 gold ("R4 · PLAYER 1 (WRATH)", MATCH for the header), the move in Garamond 16, then its change and
## total (and any other player's) in muted Garamond 16. Each card keeps its line as the copy writes it (meta "line").
func _fill_log(iw: float) -> void:
	var lg = shown_log if shown_log != null else log
	if lg.header != "":
		log_list.add_child(_log_entry("MATCH", lg.header, "", lg.header, iw))
	for i in range(lg.entries.size() - 1, -1, -1):
		var e: Dictionary = lg.entries[i]
		var parts := ["%s, total %d" % [MatchLog.signed(int(e.delta)), int(e.total)]]
		for o in e.get("others", []):
			parts.append("%s %s, total %d" % [o[0], MatchLog.signed(int(o[1])), int(o[2])])
		var text: String = str(e.text)
		var at: String = MatchLog.clock_text(float(e.at)) if e.has("at") else ""   # Stage 13e: its time into the match
		log_list.add_child(_log_entry("R%d · %s" % [int(e.round), str(e.who).to_upper()], text.left(1).to_upper() + text.substr(1), "; ".join(parts), MatchLog.line(e, true), iw, at))
	if lg.entries.is_empty():
		var none := _wpt(_pb_text("Nothing has happened yet.", MUTED), iw)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12c: a single line, centered (lists stay left)
		none.set_meta("line", none.text)
		log_list.add_child(none)


## at (Stage 13e): the move's time into the match ("1:05"), in muted Cinzel Bold 13 at the head row's right, beside the
## round and the player (the head wraps in what is left); "" for the header and for an entry saved before the times.
func _log_entry(head: String, move: String, change: String, line: String, iw: float, at := "") -> PanelContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "inset_wood", Vector2(10.0, 8.0) * pt_k, Color(Kit.MUTED, 0.6), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	pc.set_meta("line", line)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(PAGE_LINES))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(v)
	var h := _cinzel_label(head, 13.0, Kit.ink("label"), true)
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.set_meta("log_head", true)
	if at == "":
		_wpt(h, iw - 20.0)
		v.add_child(h)
	else:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(8))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tl := _cinzel_label(at, 13.0, MUTED, true)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tl.set_meta("log_time", true)
		var tw: float = ceilf(_cinzel_w(at, 13.0) / pt_k) + 1.0   # points (_cinzel_w measures pixels)
		tl.custom_minimum_size.x = px(tw)
		_wpt(h, iw - 20.0 - 8.0 - tw)
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(h)
		row.add_child(tl)
		v.add_child(row)
	v.add_child(_wpt(_pb_text(move), iw - 20.0))
	if change != "":
		v.add_child(_wpt(_pb_text(change, MUTED), iw - 20.0))
	return pc


func _fill_confirm() -> void:
	var v := _pb_compact(confirm_card)
	confirm_title = _pb_title(str(confirm_words[0]))
	confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12b: a card's title and sentences centered
	v.add_child(confirm_title)
	confirm_text = _pb_text(str(confirm_words[1]))
	confirm_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(confirm_text)
	confirm_yes_btn = _pb_button("confirm_yes", str(confirm_words[2]), _on_confirm_yes, str(confirm_words[4]))
	v.add_child(confirm_yes_btn)
	confirm_no_btn = _pb_button("confirm_no", str(confirm_words[3]), _on_confirm_no)
	v.add_child(confirm_no_btn)


func _fill_game_menu() -> void:
	var v := _pb_compact(game_menu)
	var t := _pb_title("Menu")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	# Stage 12h (the brief for 12h): How to play, Restart match, Return to main menu, Close, each 44 tall; Close is last
	# (Stage 12i: what was under it moved to Settings). Match log and
	# Back to Sin selection are gone from here (the log: the win screen's Match log and the main menu's Last match).
	# Return to main menu saves the match and goes at once (Stage 12i, return_to_main); Restart still asks first.
	var items: Array = [["menu_rules", "How to play", _on_menu_rules], ["menu_restart", "Restart match", _ask_restart],
			["menu_main", "Return to main menu", return_to_main], ["menu_close", "Close", _on_menu_close]]
	if s != null and s.phase == Rules.OVER:
		# 0.38.0e item 14 (Ben's card "'Change Sins' + no Restart there (Recommended)"): from the win page Rematch is on
		# the page, so the Menu leaves Restart match out; mid-match it keeps it
		items.remove_at(1)
	if practice != null:
		# Stage 10e: in the practice, Leave practice ("Leave the practice?", as Skip) stands for the ways out
		items = [["menu_rules", "How to play", _on_menu_rules], ["menu_leave", "Leave practice", practice.ask_leave], ["menu_close", "Close", _on_menu_close]]
	for it in items:
		v.add_child(_pb_button(it[0], it[1], it[2], "outline", MENU_BTN_H))


func _fill_settings() -> void:
	var hh: float = settings_height(test_notes)
	var w: float = lay.w - 16.0
	var x := 8.0
	var y: float = lay.h - SETTINGS_FOOT - hh
	var sheet := Control.new()
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.name = "SettingsSheet"
	_put(settings_card, sheet, Rect2(0, y, lay.w, hh))
	settings_sheet = sheet
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", Kit.style("panel_pewter", Color.WHITE, Vector2.ZERO, null, pt_k))
	_put(sheet, panel, Rect2(x, 0, w, hh))
	var px0: float = x + Kit.PANEL_PAD.x
	var inner: float = w - 2.0 * Kit.PANEL_PAD.x
	var cy: float = SETTINGS_PAD_Y
	var title := _pb_title("Settings", BONE, 22.0)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(sheet, title, Rect2(px0, cy, inner, SETTINGS_TITLE_H))
	cy += SETTINGS_TITLE_H + SETTINGS_TITLE_GAP
	# Reduce motion: the game's own switch (Stage 8b), saved between launches. While the phone itself says on, it shows
	# on and cannot be turned off here.
	var sys: bool = reduce_from(DisplayServer.accessibility_should_reduce_animation())
	var on: bool = reduce_setting or sys
	var rows: Array = [["set_motion", "Reduce motion", "Shows less movement but keeps the fades.", "On" if on else "Off", _on_menu_motion, SETTINGS_SWITCH_W, "chosen" if on else "outline", sys],
		["set_tips", "Show tips again", "Shows every tip one more time.", "Show", _on_tips_again, SETTINGS_ACTION_W, "outline", false]]
	if test_notes:
		rows.append(["set_notes", "Test notes", "What to check in this build.", "Open", _on_notes, SETTINGS_ACTION_W, "outline", false])
	for i in rows.size():
		var r: Array = rows[i]
		if i > 0:
			_settings_hair(sheet, px0, cy, inner)
		var name := _garamond_label(r[1], 17, BONE)
		name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, name, Rect2(px0, cy + 4.0, inner - 100.0, 26.0))
		var sub := _garamond_label(r[2], 16, MUTED)
		sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, sub, Rect2(px0, cy + 37.0, inner - 100.0, 24.0))
		var b := _pb_button(r[0], r[3], r[4], r[6], SETTINGS_CTRL_H)
		b.disabled = r[7]
		b.set_meta("row", r[1])
		_put(sheet, b, Rect2(px0 + inner - r[5], cy + (SETTINGS_ROW_SUB - SETTINGS_CTRL_H) / 2.0, r[5], SETTINGS_CTRL_H))
		cy += SETTINGS_ROW_SUB
	if not SETTINGS_LATER.is_empty():
		cy += SETTINGS_LATER_GAP
		var later := _cinzel_label("LATER", 13, GOLD, true)
		later.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, later, Rect2(px0, cy, inner, SETTINGS_LATER_LABEL))
		cy += SETTINGS_LATER_LABEL
	for i in SETTINGS_LATER.size():
		if i > 0:
			_settings_hair(sheet, px0, cy, inner)
		var l := _garamond_label(SETTINGS_LATER[i], 17, MUTED)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_meta("later", true)
		_put(sheet, l, Rect2(px0, cy, inner - 100.0, SETTINGS_ROW_LATER))
		var soon := _cinzel_label("Later", 13, MUTED, true)
		soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		soon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(sheet, soon, Rect2(px0 + inner - SETTINGS_ACTION_W, cy, SETTINGS_ACTION_W, SETTINGS_ROW_LATER))
		cy += SETTINGS_ROW_LATER
	cy += SETTINGS_DONE_GAP
	var done := _pb_button("settings_done", "Done", _on_settings_done, "main", SETTINGS_CTRL_H)
	_put(sheet, done, Rect2(px0 + 30.0, cy, inner - 60.0, SETTINGS_CTRL_H))
	if absf(cy + SETTINGS_CTRL_H + SETTINGS_PAD_Y - hh) > 0.01:
		push_error("_fill_settings: the rows add up to %.2f, settings_height says %.2f" % [cy + SETTINGS_CTRL_H + SETTINGS_PAD_Y, hh])


## A hairline between two of the sheet's rows (the mock's: muted at 0.35, half a point, at least a pixel).
func _settings_hair(parent: Control, x: float, y: float, w: float) -> void:
	var c := ColorRect.new()
	c.color = Color(MUTED, 0.35)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(parent, c, Rect2(x, y, w, maxf(0.5, 1.0 / pt_k)))


func _fill_notes() -> void:
	# Stage 12j (Ben's cards after 12e, set A; the mockup is scratch/stage12e/mock.gd _mock_notes): TEST NOTES in gold leaf,
	# the version line in Cinzel Bold 13 gold, then each section in its own framed panel (its label in Cinzel Bold 16 gold,
	# each note's lead phrase in Cinzel Bold 13 gold over its sentence in Garamond 16), scrolling between the fixed title
	# and the foot with the scroll cue (_scroll_cue); Performance readout (pewter) and Close (gold) fixed at the foot.
	var cw: float = _pb_width()
	var x0: float = (lay.w - cw) / 2.0
	var t := _centered(_pb_title("Test notes"))
	t.uppercase = true
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(notes_card, t, Rect2(x0, 6.0, cw, 44.0))
	notes_shown = notes_items(notes_words())
	var y: float = 6.0 + 44.0 + 4.0
	var k := 0
	if not notes_shown.is_empty() and str(notes_shown[0].kind) == "head":
		var hd := _wpt(_centered(_cinzel_label(str(notes_shown[0].words), 13.0, Kit.ink("label"), true)), cw)
		hd.uppercase = true
		hd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hd.set_meta("note", "head")
		var hh: float = _text_h(_cinzel_label(str(notes_shown[0].words).to_upper(), 13.0, GOLD, true), cw)
		_put(notes_card, hd, Rect2(x0, y, cw, hh))
		y += hh + 12.0
		k = 1
	var foot: float = lay.h - 8.0 - 52.0 - 8.0 - NOTES_PERF_H
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(notes_card, wrap, Rect2(x0, y, cw, foot - 12.0 - y))
	notes_scroll = ScrollContainer.new()
	notes_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	notes_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(notes_scroll)
	notes_list = VBoxContainer.new()
	notes_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes_list.add_theme_constant_override("separation", px(8))
	notes_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notes_scroll.add_child(notes_list)
	var iw: float = cw - 2.0 * NOTES_PAD
	var sec: VBoxContainer = null
	var rows: Array = screen_now_rows() + notes_shown.slice(k)   # the screen readout's own panel first (Duo plan step 1)
	k = 0
	while k < rows.size():
		var it: Dictionary = rows[k]
		var ends_screen: bool = k > 0 and rows[k - 1].get("screen", false) and not it.get("screen", false)   # the readout's panel holds only the readout
		if str(it.kind) == "label" or sec == null or ends_screen:
			var pc := PanelContainer.new()
			pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			Kit.panel(pc, "inset_wood", Vector2(NOTES_PAD, 10.0) * pt_k, Color(Kit.MUTED, 0.6), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
			pc.set_meta("notes_section", true)
			notes_list.add_child(pc)
			sec = VBoxContainer.new()
			sec.add_theme_constant_override("separation", px(8))
			sec.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pc.add_child(sec)
		var node: Control
		match str(it.kind):
			"label":
				node = _wpt(_cinzel_label(str(it.words), 16.0, Kit.ink("label"), true), iw)
				(node as Label).uppercase = true
				(node as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			"item":
				var col := VBoxContainer.new()
				col.add_theme_constant_override("separation", px(2))
				col.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if str(it.lead) != "":
					var ld := _wpt(_cinzel_label(str(it.lead), 13.0, Kit.ink("label"), true), iw)
					ld.uppercase = true
					ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					col.add_child(ld)
				col.add_child(_wpt(_pb_text(no_widow(str(it.words))), iw))
				node = col
			_:
				node = _wpt(_pb_text(no_widow(str(it.words))), iw)
		node.set_meta("screen_note" if it.get("screen", false) else "note", str(it.kind))   # "note" stays one node a line of the file
		sec.add_child(node)
		k += 1
	notes_cue = _scroll_cue(notes_scroll, notes_list, wrap)
	wrap.set_meta("full_h", (foot - 12.0 - y) * pt_k)
	notes_list.sort_children.connect(_notes_trim.bind(wrap))   # after the list places its sections
	# Stage 10a: the performance readout's switch, pewter, lit with a bone rim while on (as the Menu's Reduce motion)
	var perf_b := _pb_button("notes_perf", "Performance readout: %s" % ("On" if perf_setting else "Off"), _on_notes_perf, "chosen" if perf_setting else "outline", NOTES_PERF_H)
	_put(notes_card, perf_b, Rect2(x0, foot, cw, NOTES_PERF_H))
	notes_close_btn = _pb_button("notes_close", "Close", _on_notes_close, "main")
	_put(notes_card, notes_close_btn, Rect2(x0, lay.h - 8.0 - 52.0, cw, 52.0))
	wrap.set_meta("subject", true)
	_page_bg(notes_card, Rect2(x0, y, cw, foot - 12.0 - y))   # the candlelight, on the notes


## 0.38.0c fault 16: the notes' window as laid out (full_h, pixels) ends where it is, unless its foot falls on a section
## above that section's first line (its top rim, an empty frame under the scroll cue's fade, on the 15 Pro Max): then
## it ends at the section before (the gap left over sits above the Performance readout). Run when the list is laid out.
func _notes_trim(wrap: Control) -> void:
	if not is_instance_valid(wrap) or not is_instance_valid(notes_list):
		return
	var full: float = wrap.get_meta("full_h")
	var cut: float = full
	var sep: float = notes_list.get_theme_constant("separation")
	for pc in notes_list.get_children():
		var c := pc as Control
		if c == null or c.position.y >= full or c.position.y + c.size.y <= full:
			continue
		var first: Array = c.find_children("*", "Label", true, false)
		if first.is_empty():
			break
		var l: Label = first[0]
		var line_foot: float = c.position.y + (l.get_global_rect().position.y - c.get_global_rect().position.y) + l.get_line_height()
		if full < line_foot and c.position.y - sep > 0.0:
			cut = c.position.y - sep
		break
	wrap.set_meta("cut_h", cut)
	if absf(wrap.size.y - cut) > 0.5:
		wrap.custom_minimum_size.y = cut   # _put set its minimum to the full height
		wrap.size = Vector2(wrap.size.x, cut)


## How many of Test notes' notes (a note, or a sentence) are whole in the list's window as it is scrolled now.
func notes_in_view() -> int:
	if notes_scroll == null or not is_instance_valid(notes_scroll):
		return 0
	var win: Rect2 = notes_scroll.get_global_rect().grow(0.5)
	var n := 0
	for c in notes_list.find_children("*", "Control", true, false):
		if c.has_meta("note") and ["item", "line"].has(str(c.get_meta("note"))) and win.encloses(c.get_global_rect()):
			n += 1
	return n


## #80, sideways: a card's place in the right column: a gap under the round's sign, a gap over the abilities, or over the
## Menu and the big button on a low screen (the card covers the abilities there).
func _side_card_rect() -> Rect2:
	var top: float = lay.bar.end.y + lay.side_gap
	var end: float = (lay.bottom.position.y if lay.side_short else lay.tokens.position.y) - lay.side_gap
	return Rect2(lay.bar.position.x, top, lay.bar.size.x, end - top)


## Cancel's width on a card, points: CARD_CANCEL_W, or what its word needs clear of the rim (#80: the iPhone sideways is
## drawn under 1:1 with its words held readable, so the word outgrew the button).
func _cancel_w() -> float:
	return maxf(CARD_CANCEL_W, _cinzel_w("Cancel", 16) / pt_k + 2.0 * (Kit.wood("pill_pewter", 44.0) + 2.0))



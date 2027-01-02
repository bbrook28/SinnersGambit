## Effects round 3 (docs/RECEIPTS.md "#86: effects and transitions plan", steps 11, 13, 13b and 14): how one page gives way
## to the next, and the win page's celebration.
## - A big page change (main menu, setup, pass page, turn, win page) dims like candlelight: the page that was on the screen
##   goes to near black over PAGE_DARK_S, the new one lights up over PAGE_LIGHT_S (Ben's card "Candlelight dims
##   (Recommended)").
## - Inside one match (the next turn, the pass page) the old page melts into the new one over PAGE_MELT_S and the screen is
##   never dark (Ben's card "Use the cross-fade (Recommended)", 2027-01-01: "One turn melts into the next in about a quarter
##   second and never goes black."), Reduce Motion or not. For a computer's turns too (until then "Keep today's fade
##   (Recommended)"). What the dark does, the melt does: no press lands, the new page's opening waits, it counts as a moment.
## - From the Sin selection into a new match, and from a won match to the win page, a scene of its own plays in place of the
##   dimming (#156, ui/table/match_show.gd). A tap skips it. Reduce Motion, Rematch, Restart, Continue and a draw dim.
## - A card that closes fades out over the page under it, as long as it takes to fade in; one that gives way to another card
##   goes at once.
## The match, the view and the save change at the tap, as they always did: only the picture of the last frame that was on the
## screen stays over the new page. So every page, card and the main menu's room leave the same way, and nothing of an old
## page is kept alive.
## Chain: ... turn_seats -> turn_board -> page_change -> final_look -> dying_room -> overtake; ui/table_screen.gd is the last link.
extends "res://ui/table/turn_board.gd"

@export var PAGE_DARK_S := 0.2
@export var PAGE_LIGHT_S := 0.2
@export var PAGE_MELT_S := 0.25
@export var WIN_LIT_S := 2.0       # the winner's window is lit up this long; then the scores come in
@export var WIN_ROWS_IN := 0.3
const MatchShow = preload("res://ui/table/match_show.gd")
const NEAR_BLACK := Color(0.014, 0.010, 0.012)

var change_layer: CanvasLayer      # over every card (a raised card is still under it), under the test readouts
var change_pic: TextureRect        # the last frame of the page or card that goes
var change_cover: ColorRect        # the dark
var change_tw: Tween
var change_dark := false           # the old page is going dark, or melting away: no tap lands, and the new page's opening waits
var change_held: Array = []        # the new page's tweens, waiting
var change_known: Array = []       # the tweens that ran before the change
var change_show: MatchShow         # the scene playing over the change (null: none)
var from_setup := false            # the Sin selection is starting a match now (_on_deal, _on_take_sin)
var frame_from := Callable()       # the tests' stand-in for the last frame (headless draws none)
var cards_seen := {}                 # the cards that were up at the last redraw
var page_key := ""                 # the page on the screen now
var page_none := false             # the screen is being built: no page has been shown yet, so none gives way to another


## The app opening on the main menu builds a match, then the menu over it: that is no page change. (It was taken for one
## until #138: its dark lay over the menu's first 0.4 s, and over the whole studio logo, under which the menu stands still.)
func _ready() -> void:
	page_none = true
	super._ready()
	page_none = false


## Which page is up. The match's own pages carry the match (Restart on the same player's turn is a new page); the practice
## sets up a new table for each lesson and stays one match.
func _page_key() -> String:
	if main_menu.visible:
		return "menu"
	if howto.visible:
		return "setup"
	var of: String = "practice" if practice != null else str(s.get_instance_id())
	if s.phase == Rules.OVER:
		return "win:" + of
	return "match:%s:%s:%d" % [of, view, s.turn]


## From one page of a match to another of the same match (a new turn, the pass page).
func _same_match(key: String) -> bool:
	return key.begins_with("match:") and page_key.begins_with("match:") and key.get_slice(":", 1) == page_key.get_slice(":", 1)


## Every card, and does closing it need the fade here? The seat card and the ledger card fade out on their own
## (_notice_close); the Settings sheet slides down. tests/page_change_test.gd fails if a card is missing from this list.
func _all_cards() -> Dictionary:
	return {rules_page: true, sin_card: true, log_card: true, pick_card: true, game_menu: true, confirm_card: true, notes_card: true,
		seat_card: false, ledger_card: false, settings_card: false}


## A card that was up at the last redraw is gone and no other came in its place. When one card replaces another the old one
## goes at once, so their words never lie over each other (Ben's card "Fade, no overlap (Recommended)").
func _card_gone() -> bool:
	if _card_came():
		return false
	var gone := false
	var all := _all_cards()
	for c in all:
		gone = gone or (all[c] and cards_seen.has(c) and not c.visible)
	return gone


func _card_came() -> bool:
	return _all_cards().keys().any(func(c): return c.visible and not cards_seen.has(c))


func _note_cards() -> void:
	cards_seen = {}
	for c in _all_cards():
		if c.visible:
			cards_seen[c] = true


func _refresh() -> void:
	_change_and_redraw()
	_note_cards()


func _change_and_redraw() -> void:
	var key := _page_key() if s != null else ""
	var was := page_key
	var kind := ""
	if animate and was != "" and is_inside_tree() and not page_none:
		if key != was:
			kind = "melt" if _same_match(key) else "dim"
		elif _card_gone():
			kind = "fade"
	page_key = key
	if kind == "" and change_pic != null and change_pic.visible and not change_dark and _card_came():
		_change_end()   # a card opens while the last one is still fading out: that one goes now
	if kind == "" or change_dark:
		super._refresh()   # (going dark already: a page change that redraws twice keeps the first picture)
		_hold_new()
		if change_dark or (change_cover != null and change_cover.visible):
			_ghost_drop(ghost_root)   # a redraw during the change: the dark (or the picture) hides it, no old look over the new
		return
	var tossed: bool = kind == "dim" and was == "menu" and room != null and room.push_at >= 0.0   # the toss went dark itself
	_change_end()
	var pic: bool = not tossed and _take_picture()
	if kind == "fade":
		super._refresh()
		if pic:
			_fade_picture()
		return
	if kind == "melt":
		view_as_was = true   # the melt stands in for the new page's own fade in
		melting = true
		change_dark = pic
		change_known = get_tree().get_processed_tweens()
		super._refresh()
		melting = false
		_ghost_drop(ghost_root)
		if pic:
			_fade_picture(PAGE_MELT_S, _lights_up)
			moment_tweens.append(change_tw)   # as in _dim
			_hold_new()
		return
	var show := _show_kind(was, key) if pic else ""
	var seats_at: Array = panels.map(func(q): return q.window.get_global_rect()) if show == "win" else []   # before they go
	view_as_was = true   # the dark stands in for the new page's own fade in
	change_dark = not tossed
	change_known = get_tree().get_processed_tweens()
	super._refresh()
	_ghost_drop(ghost_root)   # a change drawn twice (Continue: a new table, then the saved one): the dark hides the first
	if menu_cover != null:
		menu_cover.visible = false
	if show == "":
		_dim(tossed)
	else:
		_show_play(show, seats_at if show == "win" else _seat_windows())
	_hold_new()


## Which scene stands in for the dimming ("": none). Only the Sin selection's own two ways into a match count, not every
## change from setup to a match: a saved match continued from the card over setup is not a new one.
func _show_kind(was: String, key: String) -> String:
	if reduce_motion:
		return ""
	if from_setup and was == "setup" and key.begins_with("match:"):
		return "windows" if people_now() < 2 else "pass"   # with one person the turn opens at once (_open_cpu_match)
	if key.begins_with("win:") and s.draw.is_empty() and was.begins_with("match:") and was.get_slice(":", 2) == "turn" \
			and panels.size() == s.seats.size() and panels.all(func(q): return is_instance_valid(q.get("window"))):
		return "win"
	return ""


## Where the table's windows stand as a match opens, on the screen. Worked out, not read from the page: on a shared phone
## the pass page is up, and it has frames of its own.
func _seat_windows() -> Array:
	var keep := [lay, pt_k, real_k, band_gap, out_gaps, pt_on]
	pt_on = true   # the words it measures are the match page's, and it keeps their sizes for that page (box_memo)
	var f := _match_frames({"row": false, "low": [], "extra": ""})
	var k: float = pt_k
	lay = keep[0]
	pt_k = keep[1]
	real_k = keep[2]
	band_gap = keep[3]
	out_gaps = keep[4]
	pt_on = keep[5]
	return f.cols.map(func(c): return Rect2(page.global_position + c.window.position * k, c.window.size * k))


func _show_play(kind: String, seats_at: Array) -> void:
	change_cover.visible = true
	change_cover.modulate.a = 0.0
	var sh := MatchShow.new()
	sh.kind = kind
	sh.pt = pt_k
	sh.ratio = WINDOW_RATIO
	sh.sins = s.seats.map(func(q): return q.sin)
	sh.colors = SEAT_COLORS.slice(0, s.seats.size())
	sh.seats = seats_at
	sh.winner = s.winner
	sh.home = func(): return win_window.get_global_rect()
	sh.cover = change_cover
	sh.old_gone.connect(_drop_picture)
	sh.lights_up.connect(func():
		if kind == "win":
			win_window.self_modulate = Color.WHITE   # it has come lit: its glow goes on from there
		_lights_up())
	change_show = sh
	change_layer.add_child(sh)
	sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	change_tw = change_layer.create_tween()
	change_tw.set_meta("page_change", true)
	change_tw.tween_method(sh.at, 0.0, MatchShow.LAST[kind], MatchShow.LAST[kind])
	change_tw.tween_callback(_show_end)
	moment_tweens.append(change_tw)   # as in _dim


func _show_end() -> void:
	change_cover.visible = false
	change_show.queue_free()
	change_show = null


## A tap: the scene is over, and the new page starts its opening (the win page's glow) now.
func _show_skip() -> void:
	change_tw.kill()
	change_show.at(MatchShow.LAST[change_show.kind])
	_show_end()


func _on_deal() -> void:
	from_setup = true
	super._on_deal()
	from_setup = false


func _on_take_sin() -> void:
	from_setup = true
	super._on_take_sin()
	from_setup = false


func _dim(tossed: bool) -> void:
	change_cover.visible = true
	change_cover.modulate.a = 1.0 if tossed else 0.0
	change_tw = change_layer.create_tween()
	change_tw.set_meta("page_change", true)
	if not tossed:
		change_tw.tween_property(change_cover, "modulate:a", 1.0, PAGE_DARK_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	change_tw.tween_callback(_lights_up)
	change_tw.tween_property(change_cover, "modulate:a", 0.0, PAGE_LIGHT_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	change_tw.tween_callback(func(): change_cover.visible = false)
	moment_tweens.append(change_tw)   # the practice's cards and a computer player wait for it (moment_busy)


func _fade_picture(secs := ANIM_CARD, then := _drop_picture) -> void:
	change_tw = change_layer.create_tween()
	change_tw.set_meta("page_change", true)
	change_tw.tween_property(change_pic, "modulate:a", 0.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	change_tw.tween_callback(then)


func _lights_up() -> void:
	change_dark = false
	_drop_picture()
	for tw in change_held:
		if tw != null and tw.is_valid():
			tw.play()
	change_held = []
	change_known = []


## Whatever the new page started waits until the dark lifts, or the old page has melted away. Only the lit window's rise
## goes with the melt (_turn_start, turn_board.gd).
func _hold_new() -> void:
	if not change_dark:
		return
	for tw in get_tree().get_processed_tweens():
		if tw.is_valid() and not tw.has_meta("page_change") and not tw.has_meta("with_melt") and not change_known.has(tw) and not change_held.has(tw):
			tw.pause()
			change_held.append(tw)


func _process(d: float) -> void:
	super._process(d)
	if change_dark:
		_hold_new()   # what starts a frame after the redraw, once the page is laid out
	else:
		_big_watch()   # #101: a big button in the dark has not come yet


## At its end at once: a turned screen, or another change on top of this one.
func _change_end() -> void:
	if change_layer == null:
		change_layer = CanvasLayer.new()
		change_layer.name = "page_change"
		change_layer.layer = 50
		add_child(change_layer)
		change_pic = TextureRect.new()
		change_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		change_pic.stretch_mode = TextureRect.STRETCH_SCALE
		change_cover = ColorRect.new()
		change_cover.color = NEAR_BLACK
		for n in [change_pic, change_cover]:
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			n.visible = false
			change_layer.add_child(n)
			n.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if change_tw != null and change_tw.is_valid():
		change_tw.kill()
	if change_show != null:
		_show_end()
	_lights_up()
	change_cover.visible = false


func _drop_picture() -> void:
	change_pic.visible = false
	change_pic.texture = null


## The last frame drawn, which is what the player sees at the tap. False where nothing is drawn (headless).
func _take_picture() -> bool:
	var img: Image = null
	if frame_from.is_valid():
		img = frame_from.call()
	elif DisplayServer.get_name() != "headless":   # nothing is drawn there
		img = get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		if frame_from.is_valid() or DisplayServer.get_name() != "headless":
			push_error("page change: no picture of the last frame; the old page or card goes at once")
		return false
	change_pic.texture = ImageTexture.create_from_image(img)
	change_pic.modulate.a = 1.0
	change_pic.visible = true
	return true


func _on_resized() -> void:
	if change_layer != null:
		_change_end()   # the picture is of the old shape
	super._on_resized()


## No tap lands on a page nobody has seen yet: a press or a move in the dark goes no further. A release does: it ends a press
## that began on the page before (a button held, or a skip, which waits for its finger to lift: skip_tap, turn_board.gd).
## While a skip holds, turn_board.gd takes the whole touch itself.
func _input(ev: InputEvent) -> void:
	var release: bool = (ev is InputEventMouseButton or ev is InputEventScreenTouch) and not ev.pressed
	if change_show != null and change_show.since >= MatchShow.EARLY_S and not skip_tap and not release and (ev is InputEventMouseButton or ev is InputEventScreenTouch):
		_show_skip()
		_take_touch()   # that touch does nothing else
		return
	if change_dark and not skip_tap and not release and (ev is InputEventMouse or ev is InputEventScreenTouch or ev is InputEventScreenDrag):
		get_viewport().set_input_as_handled()
		return
	super._input(ev)


## The confirm card on the main menu: its yes and no start the Master's throw with no redraw, so its fade starts here.
func _on_confirm_yes() -> void:
	var up := _menu_confirm_up()
	super._on_confirm_yes()
	_menu_confirm_out(up)


func _on_confirm_no() -> void:
	var up := _menu_confirm_up()
	super._on_confirm_no()
	_menu_confirm_out(up)


func _menu_confirm_up() -> bool:
	return animate and main_menu.visible and confirm_card.visible


func _menu_confirm_out(up: bool) -> void:
	if not up or confirm_card.visible or not main_menu.visible or change_dark or not cards_seen.has(confirm_card):
		return   # still up, or a redraw saw it go
	cards_seen.erase(confirm_card)
	_change_end()
	if _take_picture():
		_fade_picture()


## The main menu from a match: the dark stands in for its own black (MENU_BACK_S).
func _menu_back() -> void:
	if not change_dark:
		super._menu_back()
		return
	if room != null:
		room.no_entrance()


# ---- the win page

## Ben's card "Longer celebration (Recommended)": the winner's window lights up and glows for WIN_LIT_S with embers rising,
## the scores come in after it, a faint glow stays. The buttons are there from the start. Once a match's end; a redraw of
## the page shows it finished, unless the page is still in the dark (the app coming back): nobody has seen the glow then. Reduce Motion: the light and the fades, no embers.
func _page_win() -> void:
	var seen := win_seen
	var known: Array = get_tree().get_processed_tweens()
	super._page_win()
	if not s.draw.is_empty() or win_window == null:
		return
	var parts: Array = page.find_children("*", "Control", true, false).filter(func(n): return n.has_meta("win_table") or n.has_meta("win_foot"))
	var rows: Array = page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n.has_meta("win_row"))
	for tw in get_tree().get_processed_tweens():
		if not known.has(tw):
			tw.kill()   # the short lighting and the rows' own fades: timed here instead
	for r in rows:
		r.modulate.a = 1.0
	var arch: Control = win_window
	arch.modulate = Color.WHITE
	var halo := WinHalo.new()
	halo.col = SEAT_COLORS[s.winner]
	halo.set_meta("win_halo", true)
	halo.show_behind_parent = true
	arch.add_child(halo)
	halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not animate or (win_seen == seen and not change_dark):
		halo.a = WinHalo.REST
		return
	arch.self_modulate = Color(0.35, 0.35, 0.35)
	var tl := arch.create_tween()
	tl.tween_property(arch, "self_modulate", Color(1.22, 1.18, 1.10), 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tl.tween_interval(WIN_LIT_S - 1.05)
	tl.tween_property(arch, "self_modulate", Color.WHITE, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var th := halo.create_tween()
	th.tween_property(halo, "a", 1.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	th.tween_interval(WIN_LIT_S - 1.15)
	th.tween_property(halo, "a", WinHalo.REST, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not reduce_motion:
		var em := WinEmbers.new()
		em.set_meta("win_embers", true)
		arch.add_child(em)
		em.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		em.k = pt_k
		var te := em.create_tween()
		te.tween_property(em, "t", WinEmbers.LAST, WinEmbers.LAST)
		te.tween_callback(em.queue_free)
	for n in parts:
		n.modulate.a = 0.0
		var tp: Tween = n.create_tween()
		tp.tween_interval(WIN_LIT_S)
		tp.tween_property(n, "modulate:a", 1.0, WIN_ROWS_IN)
	for r in rows.size():
		rows[r].modulate.a = 0.0
		var tr: Tween = rows[r].create_tween()
		tr.tween_interval(WIN_LIT_S + 0.08 * (r + 1))
		tr.tween_property(rows[r], "modulate:a", 1.0, WIN_ROWS_IN)


## The light behind the winner's window: warm near it, the player's color further out.
class WinHalo extends Control:
	const REST := 0.32
	var col := Color.WHITE
	var a := 0.0:
		set(v):
			a = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		material = CanvasItemMaterial.new()
		material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	func _draw() -> void:
		var c := size * Vector2(0.5, 0.52)
		for q in [[1.15, col, 0.34], [0.86, Color(1.0, 0.70, 0.34), 0.50]]:
			var r: float = size.y * q[0] * (0.9 + 0.1 * a)
			SoftLight.glow(self, c, r, Color(q[1], q[2] * a))


## Embers rising round the winner's window. t: seconds.
class WinEmbers extends Control:
	const LAST := 3.0
	const N := 34
	var k := 1.0
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		material = CanvasItemMaterial.new()
		material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	func _draw() -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 11
		for i in N:
			var from: float = r.randf() * 1.7
			var life: float = 0.9 + r.randf() * 0.4
			var side: float = -1.0 if i % 2 == 0 else 1.0
			var out: float = size.x * (0.30 + 0.34 * r.randf())
			var y0: float = size.y * (0.62 + 0.42 * r.randf())
			var up: float = size.y * (0.45 + 0.4 * r.randf())
			var ap: Vector3 = SoftLight.apart(i / 2, N / 2, 0.5 if i % 2 == 0 else 0.23, Vector3(out / size.x * 3.0, y0 / size.y * 2.4, from / 1.7).posmod(1.0))
			from = ap.z * 1.7
			out = size.x * (0.30 + 0.34 * ap.x)
			y0 = size.y * (0.62 + 0.42 * ap.y)
			var ph: float = r.randf() * TAU
			var big: float = k * (1.3 + 1.5 * r.randf())
			var u: float = (t - from) / life
			if u <= 0.0 or u >= 1.0:
				continue
			var rise: float = 1.0 - pow(1.0 - u, 1.6)
			var p := Vector2(size.x / 2.0 + side * out + sin(ph + u * 5.0) * 7.0 * k, y0 - up * rise)
			SoftLight.ember(self, p, big * (1.0 - 0.4 * u), Color(1.0, 0.66, 0.30, sin(PI * pow(u, 0.6)) * 0.95), Vector2(0.0, 9.0 * k * (1.0 - u)))

## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the moments (Stage 11d3) and the six moments.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/turn_seats.gd extends this file.
extends "res://ui/table/cards.gd"



# ---- Stage 11d3: the moments (build/main_screen/stage11c/mockups/src/mock.html, SC.awaken, SC.hit, SC.cross,
# SC.final_open, SC.free, SC.escape; Ben's cards in MAIN_SCREEN_STAGES.md, "11c decided" and "After 11d3 step 1").
# Overlays only: every piece is on the page's moments layer (over the board and the controls) or is a fade of a piece
# that is already there; no board piece is moved. The times inside each moment's update are the mock's (T seconds from
# the moment's start). Each moment is driven by one tween on the game's own clock (_drive), so the tests step it.
# Reduce Motion: fades only (no rise, scale, flare or embers). Still and headless: none (animate off).

## A moment's driver: f(T) for T from 0 to secs, after delay, on host's own tween (freed with the page).
func _drive(host: Node, secs: float, f: Callable, delay := 0.0) -> Tween:
	var tw := host.create_tween()
	moment_tweens.append(tw)   # Stage 10e: moment_busy
	_skippable(tw, moment_full)   # Stage 12c: a tap skips it (Stage 13b: and a CPU's runs at CPU_MOMENT_SPEED)
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_method(f, 0.0, secs, secs)
	return tw


## Stage 13c: the Spark beat's Go on: the kit's pewter pill at the bottom slot's size, live on the CPU's turn (gold stays
## off it: the other choice, the person's Spark, is pewter too, and gold marks only the one thing to press now). A tap
## ends the beat (ui/cpu_play.gd's go_on).
func _go_on() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = "Go on"
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(20))
	Kit.button(b, "pill_pewter", lay.bottom.size.y * pt_k)
	_kit_ink(b, BONE)
	b.pressed.connect(func():
		if cpu_play != null:
			cpu_play.go_on())
	b.set_meta("key", "go_on")
	b.set_meta("words", "Go on")
	btn["go_on"] = b
	return b


## Stage 13d (Ben's card after 13c, "Add a hint (Recommended)"): the hint bar during the Spark beat, "Spark Pride's 6,
## or Go on.", naming the CPU by its Sin (its label under the portrait) and the face Spark would take. Spark takes one
## die, the turn player's highest 5 or 6 (_spark_die), so with a 5 and a 6 showing the line names the 6, the die the
## tap would reroll, not both. Empty once the person's named Spark has rerolled it: the screen redraws before
## ui/cpu_play.gd ends the beat (its next frame), and the line would name a die that is gone.
func beat_hint() -> String:
	var j := _spark_die(s.turn)
	var w: int = Cpu.spark_spot(s)[0]
	if j < 0 or w < 0 or Rules.block(s, "spark", {"by": w}) != "":
		return ""
	return "Spark %s’s %d, or Go on." % [sin_name(s.turn), int(s.seats[s.turn].last_roll[j])]


## Stage 12c: a tween a tap skips (skip_moments). Returns it.
func _skippable(tw: Tween, full := false) -> Tween:
	skip_tweens.append(tw)
	# Stage 13b (decided before 13a: a CPU's moments at about half length, the person's own and any CPU hit on a person
	# at full length): every moment's tween comes through here (_drive and the Master's, Purgatory's and the hit's own),
	# so its speed is set once, here. Tween.speed_scale is honored by the tests' custom_step too.
	var k: float = CPU_MOMENT_SPEED if cpu_turn() and not full else 1.0
	tw.set_speed_scale(k)
	tw.set_meta("speed", k)   # Tween has no getter for it: the tests read this
	return tw


## Stage 12c: is a moment playing on the turn page that a tap skips: the roll's reveal, the awakening's sequence, or any
## skippable tween (Purgatory, the hit, crossing 1000, the final-round opener, a token going free, the escape, the Master)?
func moment_playing() -> bool:
	if view != "turn":
		return false
	if holding or not rev.is_empty() or awaken_state == "play":
		return true
	var live: Array = []
	for tw in skip_tweens:
		if tw != null and tw.is_valid():
			live.append(tw)
	skip_tweens = live
	return not live.is_empty()
func skip_moments() -> bool:
	if not moment_playing():
		return false
	skipping = true
	if holding or not rev.is_empty():
		skip_reveal()
	for _r in SKIP_ROUNDS:
		var live: Array = []
		for tw in skip_tweens:
			if tw != null and tw.is_valid():
				live.append(tw)
		skip_tweens = []
		if live.is_empty():
			break
		for tw in live:
			if tw.is_valid():
				tw.custom_step(100.0)
	for tw in skip_tweens:
		if tw != null and tw.is_valid():
			push_error("Stage 12c: a moment’s tween still runs after a skip")
	if awaken_state == "play":
		_on_awaken_tap()   # its sequence ended before its own callback could bring the card (a redraw): the card now
	skipping = false
	return true


## Stage 10e: is a moment still playing on the turn page: a roll still landing, the awakening's sequence or its card
## leaving, the Master up or on his way (Purgatory, the escape, crossing 1000), or a moment's own tween (_drive)? The
## practice (ui/practice.gd) shows its next card only once this is false, so no card sits over a moment. A tween that has
## finished, or whose node has gone, is no longer valid (Tween.is_valid), so nothing here depends on a moment's length.
func moment_busy() -> bool:
	return _moment_runs() or _look_due()


func _moment_runs() -> bool:
	if holding or awaken_state == "play" or awaken_state == "leaving":
		return true
	var live: Array = []
	for tw in moment_tweens:
		if tw != null and tw.is_valid():
			live.append(tw)
	moment_tweens = live
	return not live.is_empty()


# ---- 1. The awakening (card A): each player's own first turn of round 2 (cfg.abilities_round)

## Is the awakening to play, or still up (its sequence or its card), on this turn page? Before the roll of the turn
## player's one turn in the round abilities open (every player has exactly one turn a round), with motion on.
## Stage 11d3c (Ben's card "Show the card (Rec.)"): with motion off (still, headless) the card alone shows, at once.
func _awaken_on() -> bool:
	if view != "turn" or s == null or s.phase != Rules.FATE:
		return false
	if _awaken_kind() == "" or cross_run:   # Danse Macabre started before this roll: its moment first, then the card (_cross_over)
		return false
	return awaken_seen != s.turn_count or (awaken_state != "done" and awaken_state != "leaving")


## Which card opens this turn: "sin", the Sin's awakening in round 2; "danse", what Danse Macabre changes, on a person's
## first turn in it (Ben's cards "A card for everyone (Recommended)" and "On the card at 700 (Recommended)", 2026-12-29; the
## match counts those turns, so a saved match shows it no second time, and the practice, which tells it in a lesson, starts
## with them counted); "" for none.
func _awaken_kind() -> String:
	var r := int(s.cfg.abilities_round)
	if r > 1 and s.round_number == r and Sins.INFO.has(s.seats[s.turn].sin):
		return "sin"
	return "danse" if s.danse and int(s.danse_turns[s.turn]) == 0 and not s.seats[s.turn].cpu else ""


## The board under the awakening (Stage 11d3c, Ben's card "Fix all three (Rec.)"): the big number, the line under it,
## the dice slots, and the score bar (Ben's card, 2026-12-22: "iPhone proportions (Recommended)": the card
## no longer covers it on the iPad and the open Duo). num: how far the number and its line are out; rest: how far the
## others are out. All of it is out before the card comes in and comes back only once the card has gone, so no frame
## shows the board under it.
func _awaken_board(num: float, rest: float) -> void:
	for n in [score_label, total_box]:
		if n != null and is_instance_valid(n):
			n.modulate.a = 1.0 - num
	for n in [score_bar, tray]:
		if n != null and is_instance_valid(n):
			n.modulate.a = 1.0 - rest


## The two ability keys of the turn player's Sin, and those of them that forge in (the ones that slept in round 1:
## Greed's Tribute counts from round 1, so only Cut a Deal forges; Ben's card "Deal forges, card both (Rec.)").
func _awaken_keys() -> Array:
	var sin: String = s.seats[s.turn].sin
	return [str(Sins.INFO[sin].t1.key), str(Sins.INFO[sin].t2.key)]


const AWAKEN_RIM_PT := 3.0   # the large window's lit edge


## The room from the large window's lit rim to the name's letters, points: on a short table (the folded Duo either way, an
## iPhone sideways) the window cannot shrink for more, it would rise over the players' plates and the Spark button.
func _awaken_room() -> float:
	return TEXT_ROOM if lay.short_wide or lay.side_short else TEXT_ROOM_WIDE


## Starts the awakening on the page just built, or shows its card at once when the page was built again while it played.
## A catcher over the whole page takes every tap while it is up: during the sequence a tap brings the card at once; on
## the card its Continue ends it (Stage 12f; a tap there did before), and a player the Master holds sees him rise after it (Ben's card "Awakening
## first (Rec.)": _master_kind holds the watch back until then).
func _awaken_start() -> void:
	var again: bool = awaken_seen == s.turn_count and awaken_state != ""
	awaken_seen = s.turn_count
	if _awaken_kind() == "danse":
		final_open_seen = s.turn_count   # with somebody on 1000 too, the card alone opens the turn
	_moment()
	# Stage 12f: the catcher skips the sequence to the card; on the card only its Continue ends it (a tap elsewhere does
	# nothing), and the Menu stays live through it (_AwakenCatch's hole)
	var catcher := _AwakenCatch.new()
	catcher.focus_mode = Control.FOCUS_NONE
	_flat(catcher)
	catcher.set_meta("key", "awaken_ok")
	catcher.set_meta("words", "Tap to play")
	catcher.set_meta("awaken_catch", true)
	catcher.pressed.connect(_on_awaken_catch)
	if help_btn != null and is_instance_valid(help_btn):
		catcher.hole = Rect2(help_btn.position, help_btn.size)
	btn["awaken_ok"] = catcher
	_put(moment_layer, catcher, Rect2(0, 0, lay.w, lay.h))
	if again or not animate:
		awaken_state = "card"
		_awaken_board(1.0, 1.0)
		_awaken_card(false)
		return
	awaken_state = "play"
	if _awaken_kind() == "danse":
		# no sequence: the board stays away while the page comes in (_turn_start), then the card
		var here := page_gen
		var clear := func(_t: float) -> void:
			if here == page_gen:
				_awaken_board(1.0, 1.0)
		clear.call(0.0)
		_drive(moment_layer, TURN_START_S + DANSE_CARD_GAP, clear).tween_callback(func():
			if here == page_gen and awaken_state == "play":
				awaken_state = "card"
				_awaken_card(true))
		return
	var moves: bool = not reduce_motion
	var home: Rect2 = lay.cols[s.turn].window
	var tb: Rect2 = lay.table
	var wash: Control = _moment_piece(Moments.Wash.new(), tb.grow(-8.0))
	wash.most = 0.8
	wash.radius = 12.0 * pt_k
	# the name and its line at the table's foot, the Sin's window over them, as tall as the table leaves
	var top: float = tb.end.y - 14.0 - (40.0 * 1.2 + 6.0 + 24.0)
	# #108: its foot is _awaken_room over the name's letters, from the lit rim it draws outside itself (it was 6 into the
	# name's line, and the rim touched the letters)
	var sin_words: String = sin_name(s.turn).to_upper()
	var ink: Array = _text_ink(cinzel_bold, [0.2, 0.25], 40.0, 40.0 * 1.2, sin_words)
	if ink.is_empty():
		push_error("the awakening: no outlines for ‘%s’; its letters are taken as its line" % sin_words)
		ink = [0.0, 40.0 * 1.2]
	var foot: float = top + float(ink[0]) - _awaken_room() - AWAKEN_RIM_PT * _Arch.GLOW_OUT
	var big_h: float = minf(foot - (tb.position.y + 14.0), (tb.size.x * 0.7) * home.size.y / home.size.x)
	# always inside the board's gold frame, the name under it: on a short board about the window's own size (Ben's card "Name
	# under it", 2026-12-31; at least 1.5 times until then, which rose past the board's top)
	var big_w: float = big_h * home.size.x / home.size.y
	var big := Rect2(tb.get_center().x - big_w / 2.0, foot - big_h, big_w, big_h)
	var flare: Control = null
	if moves:
		flare = _moment_piece(Moments.Flare.new(), Rect2(big.get_center() - Vector2(big_h, big_h) * 0.85, Vector2(big_h, big_h) * 1.7))
	var was_on := pt_on
	pt_on = true   # the window's edge in layout points: the page is drawn by now (pt_on is off)
	var big_win := _awaken_window()
	pt_on = was_on
	_put(moment_layer, big_win, big)
	big_win.custom_minimum_size = Vector2.ZERO   # it shrinks back to its own place (_put holds a node at its rect's size)
	var own: Control = panels[s.turn].get("window") if s.turn < panels.size() else null
	if moves and own != null:
		own.visible = false   # the window itself comes out to the middle; its place is empty meanwhile
	var wsp: Control = null
	if moves:
		wsp = _moment_piece(Moments.Sparks.new(), Rect2(big.position.x - big_w * 0.2, big.get_center().y, big_w * 1.4, big_h * 0.5))
		wsp.count = 22
		wsp.dot = 1.8 * pt_k
		wsp.rise = 60.0 * pt_k
		wsp.seed = 4
	var name := _moment_title(sin_words, 40.0, top)
	var under := _moment_line("awakens", 20.0, MUTED, top + 40.0 * 1.2 + 6.0, 28.0)
	var nsp: Control = null
	if moves:
		nsp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 110.0, top - 20.0, 220.0, 90.0))
		nsp.count = 22
		nsp.dot = 1.8 * pt_k
		nsp.rise = 40.0 * pt_k
		nsp.seed = 13
	# the tokens that forge in: hidden until their time (AWAKEN_FORGE_AT, then AWAKEN_FORGE_GAP later)
	var forging: Array = []
	var base: Array = []   # each token's own alpha (an off token is dimmed): the forge brings it to that
	for key in _awaken_keys():
		if _sleeps(key) and btn.has(key) and is_instance_valid(btn[key]):
			forging.append(btn[key])
			base.append(btn[key].modulate.a)
			btn[key].modulate.a = 0.0
	var lifts := {}
	var gen := page_gen
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		# out to the middle easing out, back to its place easing in and out; its light comes and goes with it
		var up: float = ease(clampf(T / AWAKEN_BIG_IN, 0.0, 1.0), 0.35)
		var back: float = smoothstep(0.0, 1.0, clampf((T - AWAKEN_BIG_OUT_AT) / AWAKEN_BIG_OUT, 0.0, 1.0))
		var out: float = up * (1.0 - back)
		var at_home: bool = T >= AWAKEN_BIG_OUT_AT + AWAKEN_BIG_OUT
		big_win.modulate = Color(1.0 + 0.18 * out, 1.0 + 0.15 * out, 1.0 + 0.1 * out, 1.0 if moves else out)
		if moves:
			flare.a = out
			var pose := Rect2(home.position.lerp(big.position, out), home.size.lerp(big.size, out))
			big_win.position = pose.position * pt_k
			big_win.size = pose.size * pt_k
			big_win.visible = not at_home
			if own != null and is_instance_valid(own):
				own.visible = at_home
			wsp.a = out
			wsp.t = T / (AWAKEN_BIG_OUT_AT + AWAKEN_BIG_OUT)
		# the name rises AWAKEN_RISE_PT from AWAKEN_NAME_AT over AWAKEN_NAME_IN, lands with the punch, and goes from
		# AWAKEN_NAME_OUT_AT over AWAKEN_NAME_OUT (the mock: by = top + 14 - 14 k)
		var k: float = clampf((T - AWAKEN_NAME_AT) / AWAKEN_NAME_IN, 0.0, 1.0)
		var o: float = _inout(T, AWAKEN_NAME_AT, AWAKEN_NAME_IN, AWAKEN_NAME_OUT_AT, AWAKEN_NAME_OUT)
		wash.a = o
		name.modulate.a = o
		under.modulate.a = o
		# the number and its line go as the name comes; POT and the slots last: all out before the card
		_awaken_board(k, clampf((T - AWAKEN_BOARD_AT) / AWAKEN_BOARD_OUT, 0.0, 1.0))
		if tray != null and is_instance_valid(tray):
			tray.modulate.a = 1.0 - k   # the empty dice slots lie under the name: out as it comes, and they stay out
		if moves:
			var dy: float = (AWAKEN_RISE_PT * (1.0 - k)) * pt_k
			name.position.y = top * pt_k + dy
			under.position.y = (top + 40.0 * 1.2 + 6.0) * pt_k + dy
			var pk: float = _punch_at(T, AWAKEN_NAME_AT + AWAKEN_NAME_IN)
			for n in [name, under]:
				n.pivot_offset = n.size / 2.0
				n.scale = Vector2(pk, pk)
			nsp.a = o
			nsp.t = T / (AWAKEN_NAME_OUT_AT + AWAKEN_NAME_OUT)
		for n in forging.size():
			var b: Control = forging[n]
			if not is_instance_valid(b):
				continue
			var t0: float = AWAKEN_FORGE_AT + AWAKEN_FORGE_GAP * n
			var f: float = clampf((T - t0) / AWAKEN_FORGE_S, 0.0, 1.0)
			b.modulate.a = f * float(base[n])
			if moves:
				b.pivot_offset = b.size / 2.0
				b.scale = Vector2.ONE * (1.08 - 0.08 * f)
				if T >= t0 and not lifts.has(n):
					lifts[n] = true
					# Stage 11e: a flare in the token's own pill shape, round its whole rect (it was the dice's round flare at the
					# token's middle, a pale disc; POLISH.md, 11d3 part 2), at its resting size: it is scaled up as it forges
					var rest: Vector2 = b.size * b.get_global_transform().get_scale() / b.scale
					_ember(Rect2(b.get_global_rect().get_center() - rest / 2.0, rest), "form", 0, false, null, true)
	update.call(0.0)
	var tw := _drive(moment_layer, AWAKEN_CARD_AT, update)
	tw.tween_callback(func():
		if gen == page_gen and awaken_state == "play":
			awaken_state = "card"
			_awaken_card(true))


## The turn player's window for the awakening's large picture: what its own window shows (the Sin moving as it does there,
## or its Purgatory window while the Master holds the seat), with the seat's lit edge.
func _awaken_window() -> Control:
	var sin: String = s.seats[s.turn].sin
	var a := _Arch.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.set_meta("awaken_window", true)
	if s.seats[s.turn].purgatory:
		a.tex = PerfReadout.load_timed(purgatory_path(sin))
	elif real_art:
		a.tex = PerfReadout.load_timed("res://assets/art/runtime/sins/%s_window.png" % sin)
		a.hold_tex = true
		a.live_sin = sin
		a.live_hold = reduce_motion
		a.live = true
	else:
		a.fill = Color("2b2230")
	a.edge = SEAT_COLORS[s.turn]   # in Purgatory too (#116), as its window's own outline
	a.width = px(AWAKEN_RIM_PT)
	a.glow = true
	return a


## A tap while the awakening is up: during its sequence the card comes at once; on the card, the turn goes on: the card
## fades out (NOTICE_OUT), then the board fades back in (NOTICE_IN), then the page is drawn without it (dropping the page as
## it was, so nothing crossfades over the board). Taps in between do nothing. Motion off: at once.
## Stage 12f: a tap anywhere while the awakening plays brings its card at once; once the card is up only its Continue
## ends it.
func _on_awaken_catch() -> void:
	if awaken_state == "play":
		_on_awaken_tap()


## The turn page is about to be built again (a card opened or closed, the phone turned). The awakening card leaving and
## the crossing of 1000 play on the page that goes, and their tweens, which end them, go with it; neither plays twice. So
## they end here: else the computer waits for ever for the card to leave, and FINAL ROUND never comes into the top bar.
## A crossing still due (cross_due) has not started: it plays on the page being built (_effects).
func _moments_cut() -> void:
	if awaken_state == "leaving":
		awaken_state = "done"
	if cross_due.is_empty():
		cross_hold = false
		cross_run = false
	if reach_due.is_empty():
		reach_hold = false


func _on_awaken_tap() -> void:
	if awaken_state == "play":
		awaken_state = "card"
		_refresh()
	elif awaken_state == "card":
		if not animate or awaken_card == null or not is_instance_valid(awaken_card):
			awaken_state = "done"
			_refresh()
			return
		awaken_state = "leaving"
		var gen := page_gen
		var card := awaken_card
		var tw := card.create_tween()
		tw.tween_property(card, "modulate:a", 0.0, NOTICE_OUT)
		tw.tween_callback(func(): if gen == page_gen: _settle_page())   # its room goes back to the page as the board comes in
		tw.tween_method(func(v: float): if gen == page_gen: _awaken_board(1.0 - v, 1.0 - v), 0.0, 1.0, NOTICE_IN)
		tw.tween_callback(func():
			if gen != page_gen or awaken_state != "leaving":
				return
			awaken_state = "done"
			awaken_closed = true
			_refresh())


## The awakening card's widest, in layout points: what the iPhone's 393 pt page gives it (its table less 6 each side), so a
## wide table (the iPad, the open Duo) shows the iPhone's card, not one stretched across the felt (Ben's cards, 2026-12-22:
## "iPhone proportions (Recommended)", "Right size (Recommended)").
const AWAKEN_MOST_W := 349.0


## Card A (the 11c mock): "WRATH AWAKENS" in gold leaf 20, each ability's name and price (Cinzel Bold 13, the ability
## ink) over its short line (pick_short), then "One ability a turn." (warm muted) and Continue (Stage 12f), on the pewter panel,
## over the felt. A key that worked in round 1 (Tribute) says ALREADY WORKING in place of its price.
func _awaken_card(fade: bool) -> void:
	var was_on := pt_on
	pt_on = true   # sizes in layout points, as the page it lies on: this runs after the page is drawn, or from a tween
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var at := Rect2(lay.bar.position.x, lay.bar.end.y + 8.0, lay.bar.size.x, (lay.bottom.position.y if lay.side_short else lay.hint.position.y) - 8.0 - lay.bar.end.y - 8.0) if lay.side_col else (lay.table as Rect2)
	_put(moment_layer, holder, at)
	if side_panel != null and is_instance_valid(side_panel):
		side_panel.visible = false   # #80: the card says the same words, in its place
	var pc := _awaken_make(at)
	holder.add_child(pc)
	if _awaken_kind() == "danse" and lay.get("short_wide", false) and not lay.side_col:
		pc.custom_minimum_size.y = roundf(at.size.y * pt_k)   # the folded Duo upright: exactly over the table, so the hint under it stays whole
	pt_on = was_on
	awaken_card = pc
	if fade:
		pc.modulate.a = 0.0
		pc.create_tween().tween_property(pc, "modulate:a", 1.0, NOTICE_IN)


## How tall the awakening's card is on an upright page, points: the page makes room for Danse Macabre's (even_page.gd). Its
## width is the table's, the same whatever else is on the page.
func _awaken_tall() -> float:
	var was_on := pt_on
	pt_on = true
	var was: Dictionary = btn.duplicate()
	var pc := _awaken_make(lay.table)
	btn = was   # its Continue is not on the page
	var v: Control = pc.get_child(0)
	var wide: float = v.custom_minimum_size.x / pt_k
	var tall: float = 2.0 * Kit.PANEL_PAD.y * pt_k + v.get_theme_constant("separation") * (v.get_child_count() - 1)
	for n in v.get_children():
		tall += _text_h(n.duplicate(), wide) * pt_k if n is Label else n.get_combined_minimum_size().y
	pc.free()
	pt_on = was_on
	return tall / pt_k


## The card itself, for this place (at: points); pt_on set by the caller.
func _awaken_make(at: Rect2) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	pc.set_meta("awaken_card", true)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# the folded Duo's cards meet the table's edges
	var wide: float = lay.table.size.x if lay.get("short_wide", false) else minf(AWAKEN_MOST_W, at.size.x if lay.side_col else at.size.x - 12.0)
	v.custom_minimum_size = Vector2((wide - 2.0 * Kit.PANEL_PAD.x) * pt_k, 0)
	v.add_theme_constant_override("separation", px(4))
	pc.add_child(v)
	var danse: bool = _awaken_kind() == "danse"
	if danse and lay.get("short_wide", false) and not lay.side_col:
		v.add_theme_constant_override("separation", px(2))
		v.alignment = BoxContainer.ALIGNMENT_CENTER
	var head := _cinzel_label(FINAL_NAME if danse else "%s AWAKENS" % sin_name(s.turn).to_upper(), 20, Kit.ink("title"), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.gilt(head)
	v.add_child(head)
	var words: Array = [head.text]
	if danse:
		_card_gap(v, 2.0)
		for one in _danse_lines():
			var dl := _garamond_label(one, 18, BONE)
			dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(dl)
			words.append(one)
	for key in ([] if danse else _awaken_keys()):
		var price := ""
		if not _sleeps(key):
			price = "ALREADY WORKING"
		elif Sins.PASSIVE.has(key):
			price = "ALWAYS ON"
		else:
			# today's price, as its token reads it (Stage 11d3c, Ben's card "Today's price (Rec.)")
			var c: int = Rules.cost_now(s, s.turn, key) if Sins.tier(key) == 2 else Sins.cost(s.cfg, key)
			price = "FREE" if c == 0 else str(c)
		_card_gap(v, 4.0)
		var nl := _cinzel_label("%s · %s" % [Sins.ability_name(key).to_upper(), price], 13, Kit.ink("ability"), true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12b: as the card's head and tail
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(nl)
		var sl := _garamond_label(pick_short(key, s.cfg), 16, BONE)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(sl)
		words.append(nl.text)
		words.append(sl.text)
	if not danse:
		_card_gap(v, 6.0)
		var tail := _garamond_label("One ability a turn.", 16, MUTED)
		tail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tail)
		words.append(tail.text)
	# Stage 12f (Ben's card "18 pt, band cards, 'Continue' (Rec.)"): the card's own button ends it
	_card_gap(v, 8.0)
	var go := _pb_button("awaken_ok", "Continue", _on_awaken_tap, "main", 44.0)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.custom_minimum_size.x = AWAKEN_GO_W * pt_k
	go.set_meta("words", "Continue")
	v.add_child(go)
	words.append(go.text)
	pc.set_meta("words", "\n".join(words))
	return pc


## What Danse Macabre changes, for the turn player. A Sin with no attack is not told that attacks are free (Ben's card "Only
## the Purgatory line (Recommended)", 2026-12-29): nobody taps Cut a Deal expecting it to cost nothing.
func _danse_lines() -> Array:
	var out := ["Getting sent to Purgatory costs\u00a0a\u00a0die\u00a0or\u00a0%d\u00a0points." % int(s.cfg.fall_loss),
		"The highest score of\u00a0%d\u00a0or\u00a0more\u00a0wins." % int(s.cfg.win)]
	var sin: String = s.seats[s.turn].sin
	if Sins.INFO.has(sin) and Rules.FREE_KEYS.has(str(Sins.INFO[sin].t2.key)):
		out.push_front("Your %s is free." % Sins.ability_name(str(Sins.INFO[sin].t2.key)))
	return out


func _card_gap(v: Control, pt: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, px(pt))
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap)


# ---- 2. The hit (a loss to another player's ability, the turn player's own seat included since 11d3c; a gain keeps the gold plate
# flash: Ben's card "Keep gold flash (Rec.)")

## The hit on seat i for change (below 0): the window's rim and the plate glow red, fading over HIT_GLOW_S; the plate
## counts down over HIT_COUNT_S in red (_show_points); the change floats up HIT_RISE_PT from just above the plate (its
## drawing's whole reach, the shadow included, ending at the plate's top edge: 0.38.0d parts 3 and 5) over
## HIT_FLOAT_S, fading from 0.55 of it; the strip's words come in at HIT_STRIP_AT. Reduce Motion: no float rise.
## delay: seconds until it starts (a roll still landing, Stage 11d3c). The plate's label and the strip are held weakly:
## the plates are drawn again when a roll lands (_reveal_now), freeing the label this hit first measured.
func _hit_start(i: int, change: int, delay := 0.0) -> void:
	if i >= panels.size() or not panels[i].has("window"):
		return
	_moment()
	var c: Dictionary = lay.cols[i]
	var gain: bool = change > 0   # 0.38.0d: a gain for this seat (Tribute) pops in bone with a gold glow
	var rim: Control = _moment_piece(Moments.RimGlow.new(), c.window)
	rim.col = GOLD if gain else DANGER
	var pr: Rect2 = Rect2(c.plate.position, c.plate.size).grow(10.0)
	var glow: Control = _moment_piece(Moments.PillGlow.new(), pr)
	glow.col = GOLD if gain else DANGER
	glow.inner = 0.6
	var amount := _pop_label(MatchLog.signed(change), BONE if gain else DANGER)   # 0.38.0d part 5: the pops' one look
	amount.set_meta("hit_amount", i)
	amount.modulate.a = 0.0
	# 0.38.0d part 2 (chat's review of the pop strips): the matching pop sits at the seat's plate, as Ben's card "Matching
	# pop (Recommended)" says, and rises from there; until then it sat over the window's "i" mark (Stage 11e), on the
	# glass. Its dark puff went in part 5 (Ben's card "A: outlined, no backing (Recommended)")
	moment_layer.add_child(amount)
	var strip: Control = panels[i].get("strip")
	if strip != null and is_instance_valid(strip):
		strip.modulate.a = 0.0
	var strip_ref: WeakRef = weakref(strip)
	var gen := page_gen
	var home := {}
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		var a: float = maxf(0.0, 1.0 - T / HIT_GLOW_S)
		rim.a = a
		glow.a = a
		var plate_n: Control = panels[i].get("plate") if i < panels.size() else null   # the plate as drawn now
		# 0.38.0d part 7 (chat's measure of e6604d9: the reach ended 2 px over the pewter rim on the iPhone): the plate's top
		# edge is its seat panel's drawn rim, SEAT_PAD above the name-and-score line (the "plate" node), not that line's top
		var rim_n: Control = panels[i].get("seat_panel") if i < panels.size() else null
		if home.is_empty() and (rim_n == null or not is_instance_valid(rim_n)):
			push_error("hit on seat %d: no seat panel to place its pop above" % i)
		if plate_n != null and is_instance_valid(plate_n) and plate_n.is_inside_tree() and plate_n.size.x > 0.0 \
				and rim_n != null and is_instance_valid(rim_n) and rim_n.is_inside_tree():
			# 0.38.0d part 3 (Ben's card "Above plate, one at a time (Recommended)"): over the plate's middle, its drawing's
			# whole reach (its ink, outline and shadow, at the punch's largest) ending at the plate's top edge, so the plate's name
			# and its counting score are never under it; it rises from there over the window. Measured every frame once
			# laid out: a plate drawn again when a roll lands (_reveal_now) has no size on its first frame (Stage 11d3c)
			var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
			var g: Rect2 = inv * plate_n.get_global_rect()
			# 0.38.0d part 6: centered across the plate by its ink, sign included (_pop_place)
			amount.size = amount.get_minimum_size()
			var reach: float = _pop_reach(amount).y * MOMENT_PUNCH_SCALE   # its drawing's reach down, at the punch's largest
			home["x"] = g.get_center().x
			home["y"] = (inv * rim_n.get_global_rect()).position.y - reach
		if not home.is_empty():
			# Stage 12c: the change pops in at HIT_FLOAT_AT (the moment's punch), a beat after the glow, then floats up
			var tf: float = T - HIT_FLOAT_AT
			var rise: float = 0.0 if reduce_motion or tf < 0.0 else minf(1.0, tf / HIT_FLOAT_S) * HIT_RISE_PT * pt_k
			amount.modulate.a = 0.0 if tf < 0.0 else (1.0 if tf < 0.55 * HIT_FLOAT_S / 0.9 else maxf(0.0, 1.0 - (tf - 0.55 * HIT_FLOAT_S / 0.9) / (0.4 * HIT_FLOAT_S / 0.9)))
			if reduce_motion and tf >= 0.0 and tf < POP_S:
				amount.modulate.a = minf(amount.modulate.a, tf / POP_S)   # session 11: fades in, as every pop does under Reduce Motion
			_pop_place(amount, Vector2(home.x, home.y - rise), _punch_at(T, HIT_FLOAT_AT))
		var st: Control = strip_ref.get_ref()
		if st != null:
			st.modulate.a = clampf((T - HIT_STRIP_AT) / 0.15, 0.0, 1.0)
	if delay > 0.0:
		rim.a = 0.0
		glow.a = 0.0
	else:
		update.call(0.0)
	# Stage 13b: a hit on a person runs at full length, a CPU's turn or not; Stage 13c: so does a person's own hit on a CPU
	# (their Spark of Rage on a CPU's roll ran at the CPU's half length: "a person's moments at full length")
	moment_full = hit_full(i)
	var hit_tw := _drive(moment_layer, hit_length(), update, delay)
	moment_full = false
	hit_tw.tween_callback(func():
		if is_instance_valid(amount):
			amount.modulate.a = 0.0)   # its end state exactly (the fade's last step can leave a trace of it)


## Stage 12c: the hit's length, from its start to its last change (the strip's words in, or the float gone).
func hit_length() -> float:
	return maxf(HIT_STRIP_AT + 0.15, HIT_FLOAT_AT + HIT_FLOAT_S * 0.95 / 0.9)


# ---- 3. Danse Macabre starts (700); its name in the code is still "cross", from when it played at 1000

## The players who still get a turn in this round after the turn player's (the round ends with the last seat's turn).
func _turns_left() -> Array:
	var out: Array = []
	for i in range(s.turn + 1, s.seats.size()):
		out.append(i)
	return out


## Names joined as the cards join them: "Player 2", "Player 2 and Player 3", "Player 2, Player 3, and Player 4".
func _names_said(seats_in: Array) -> String:
	var n: Array = seats_in.map(func(i): return seat_name(i))
	if n.size() <= 1:
		return "" if n.is_empty() else str(n[0])
	return _and_list(n)


## Who still plays, for the hint: "Players 2, 3, and 4" when every one of them has the default name, else the names as
## the cards join them ("Ann, Player 3, and Bo").
func _players_said(seats_in: Array) -> String:
	var plain := seats_in.all(func(i): return str(player_names[i] if i < player_names.size() else "").strip_edges() == "")
	if not plain or seats_in.size() <= 1:
		return _names_said(seats_in)
	var n: Array = seats_in.map(func(i): return str(i + 1))
	return "Players " + ",\u00a0".join(n.slice(0, -1)) + (",\u00a0and\u00a0" if n.size() > 2 else "\u00a0and\u00a0") + str(n[-1])   # the group kept whole (D5)


const MORE_TURNS := "Everyone gets another turn. Beat %d to win."   # Ben's card "Yes, add it (Recommended)", 2026-12-29
const ROUND_ENDS := "The round ends with this turn."   # the hint when the last player crosses (Ben's card "Message bar (Recommended)", 2026-12-28)


## The hint after it, one line (Ben's card "Fix all three (Rec.)"): the mock's "Players 2, 3 and 4 each get one last turn
## to beat 1040." ("" when no one is left). The longer forms first; fits(text) says whether a form fits the hint's one
## line, and the first that fits is used (the last, the shortest, if none does).
func cross_hint(pts: int, fits := Callable()) -> String:
	var left := _turns_left()
	if left.is_empty():
		return ""
	var who := _players_said(left)
	var forms: Array = ["%s %s one last turn to beat %d." % [who, "gets" if left.size() == 1 else "each get", pts],
		"%s: one last turn to beat %d." % [who, pts],
		("One last turn to beat %d." if left.size() == 1 else "One last turn each to beat %d.") % pts]
	if fits.is_valid():
		for f in forms:
			if fits.call(f):
				return f
	return forms[0] if not fits.is_valid() else forms[-1]


## Stage 12g: the hint's strip holds two lines of its words (HINT_H tall, 52 since 0.38.0c); a third would cross its
## rim. Loud, not hidden.
## #106, the table in the middle (Ben's card "Break after sentence (Recommended)", 2026-12-24): the Purgatory line breaks
## after its first sentence, where that is still two lines at most (Glance's or Hubris's sentence may come before it); on
## every screen since his card "Sentence per line (Recommended)", 2027-01-01.
## #118: two lines at most, 16 from the sides (Ben, 2026-12-26: "Capping the smaller bases to 2 lines may be best", his card
## "Message bar only (Recommended)"): tests/cpu_shows_test.gd (_hint_off) holds the hints to it on every screen.
func _hint_two_lines() -> void:
	_hint_size()
	if title != null and is_instance_valid(title) and hint_lines(title.text) > 2:
		title.text = short_names(title.text)
		_hint_size()   # the short names may fit at a larger size than the full ones were tried at last
	# (a narrow bar's words have plain spaces where the message has ones that hold words together)
	var said: String = title.text.replace("\u00a0", " ") if title != null and is_instance_valid(title) else ""
	for end in [PURG_NEXT, PURG_FELL.trim_prefix("You’re in Purgatory.")]:
		if said != PURG_NEXT.strip_edges() and said.ends_with(end.replace("\u00a0", " ")):
			var cut: int = title.text.length() - end.length()
			var two: String = title.text.left(cut) + "\n" + title.text.substr(cut).strip_edges()
			if hint_lines(two) in [1, 2]:
				title.text = two
			break
	if title != null and is_instance_valid(title) and title.text != "" and title.get_line_count() > 2:
		push_error("the hint: ‘%s’ takes %d lines in its strip" % [title.text, title.get_line_count()])


## The message at the bar's size, or at the first smaller one that holds it in two lines (2027-01-01: at 20 the longest took
## three on an iPhone held sideways). The names are shortened only where none does. Guard: tests/cpu_shows_test.gd.
func _hint_size() -> void:
	if title == null or not is_instance_valid(title) or title.has_meta("free_margins"):
		return
	for fs in title.get_meta("sizes", []):
		title.add_theme_font_size_override("font_size", fs)
		_hint_plain()
		if hint_lines(title.text) <= 2:
			return


## The hint's own font and line height, before _even_hint moved its lines.
func _hint_plain() -> void:
	var fs: int = title.get_theme_font_size("font_size")
	title.add_theme_font_override("font", _tight(garamond, fs, 0.12, 0.08))   # _garamond_label's
	title.remove_theme_constant_override("line_spacing")


## Whether words fit the hint's one line (its own font, size and width).
func hint_fits(words: String) -> bool:
	if title == null or not is_instance_valid(title):
		return true
	var f: Font = title.get_theme_font("font")
	var fs: int = title.get_theme_font_size("font_size")
	# the room inside its strip (Stage 12g: the words sit HINT_PAD in from each side)
	var sb := title.get_theme_stylebox("normal")
	var room: float = title.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
	return f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room


## When the count has landed (or, on an escape roll, when the escape has played: Ben's card "FREE, then FINAL (Rec.)"):
## the Master rises on the felt with gold eyes, laughs in full view and leaves; then DANSE MACABRE comes and the room dies (_cross_dies,
## ui/table/dying_room.gd; Ben's card "Laugh, then decay (Recommended)", 2026-12-26). cross_hold keeps the red bar
## and look back until he has gone. Each time starts from the end of the one before, so a change to his rise or fade keeps
## the order. Reduce Motion: no laugh, so no wait for it.
func _cross_start(w: int, pts: int, at: float) -> void:
	if not room_seen.has(s.turn):
		room_seen.append(s.turn)
	_moment()
	var moves: bool = not reduce_motion
	var gen := page_gen
	var laugh_at: float = CROSS_MASTER_AT + MASTER_RISE_S
	var out_at: float = laugh_at + (CROSS_LAUGH_S if moves else 0.0)
	var m: Control = _master_node("cross")
	m.eye_col = CROSS_EYE_COL
	m.rise = 0.0
	# the page makes room for him as he comes; he, the name after him and the rot keep it (dying_room.gd lets it go)
	_skippable(_after(at, func():
		if gen == page_gen:
			_make_room("laugh")))
	_put(table_node, m, _master_rect(false, _page_with("laugh")))
	# first on the felt, over its fill (Stage 11d3c: 11d3 put him under the fill, unseen)
	table_node.move_child(m, _felt_fill_index() + 1)
	m.hides = [score_label] + _total_words()
	m.pose()
	cross_node = m
	_master_rise(m, at + CROSS_MASTER_AT, false)
	var tws := m.create_tween()
	moment_tweens.append(tws)   # Stage 10e: the practice waits for the Master (moment_busy)
	_skippable(tws)
	tws.tween_interval(at + out_at)
	_master_sink_on(tws, m, false)
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		var up: float = clampf((T - CROSS_MASTER_AT) / MASTER_RISE_S, 0.0, 1.0)
		var down: float = 1.0 - pow(clampf((T - out_at) / MASTER_SINK_S, 0.0, 1.0), 3.0)   # his own fade's curve (_master_sink_on: cubic, easing in)
		m.glow = up * down
		if moves:
			m.laugh = 0.5 - 0.5 * cos(TAU * clampf((T - laugh_at) / CROSS_LAUGH_S, 0.0, 1.0))   # the laugh's curve (_master_laugh)
	update.call(0.0)
	var tw := _drive(moment_layer, out_at + MASTER_SINK_S + CROSS_GONE_S, update, at)
	tw.tween_callback(func():
		if gen == page_gen:
			_cross_dies(w, pts))


## The message bar after a crossing. At 700: what Danse Macabre changes, as its card says it. From 1000: that everyone plays
## on, who still plays, or that the round ends.
func _cross_words(pts: int) -> void:
	if title == null or not is_instance_valid(title) or not act.is_empty():
		return
	# a FREE ATTACKS head from this draw goes (its why is replaced), and the bar's own size is back before the words are fitted
	_free_head_off()
	title.add_theme_font_size_override("font_size", title.get_meta("sizes")[0])
	_hint_plain()
	var h := MORE_TURNS % pts   # whole rounds are still to come (Rules.danse_rounds_left): nobody's last turn yet
	if Rules.final_leader(s) < 0:
		h = " ".join(_danse_lines().slice(0, -1))   # all but how the match is won
	elif Rules.final_round(s):
		h = cross_hint(pts, hint_fits) if not _turns_left().is_empty() else ROUND_ENDS
	if Rules.final_leader(s) < 0:
		var two := h.replace(". ", ".\n")
		h = two if hint_lines(two) <= 2 else h.replace("\u00a0", " ")   # a narrow bar: wherever the words fill its two lines
		if hint_lines(h) > 2:   # the folded Duo sideways: the ability's short name, "Your Bite is free."
			for key in SHORT:
				h = h.replace("Your %s is free" % Sins.ability_name(key), "Your %s is free" % SHORT[key])
	elif not Rules.final_round(s) and not hint_fits(h):
		h = h.replace(". ", ".\n")   # the folded Duo sideways: two lines, broken after the first sentence, as the Purgatory line (_hint_two_lines)
	title.text = h
	if title.get_line_count() > maxi(h.count("\n") + 1, 2 if Rules.final_leader(s) < 0 else 1):
		push_error("the hint: ‘%s’ takes %d lines after a crossing" % [h, title.get_line_count()])
	_even_hint()


# ---- 4. FINAL ROUND opening each remaining turn

## The line under FINAL ROUND as a turn opens in the final round: the turn player holding the top score alone, level
## with another, or behind (Ben's card "Lead / tie lines (Rec.)"; the mock's "Your last turn. Beat 1040 (Player 2) to win.").
## "Your last turn" only when it is (Ben's card "Drop “Your last turn” (Recommended)", 2026-12-29).
func final_open_line() -> String:
	var last: String = "Your last turn. " if Rules.final_round(s) else ""
	var me = s.seats[s.turn]
	var w := Rules.final_leader(s)
	var top: int = s.seats[w].points
	if not me.purgatory and me.points == top:
		for j in s.seats.size():
			var q = s.seats[j]
			if j != s.turn and not q.purgatory and q.points == top:
				return last + "You’re level with %s at %d. Beat that to win." % [seat_name(j), top]
		return last + "You lead with %d. Hold on." % top
	return last + "Beat %d (%s) to win." % [top, seat_name(w)]


func _final_open_on() -> bool:
	return animate and view == "turn" and s.phase == Rules.FATE and Rules.final_leader(s) >= 0 and final_open_seen != s.turn_count and not _awaken_on()


## The felt darkened (0.9), DANSE MACABRE in gold leaf 40 and its line (Garamond 20) in over 0.2 s, held to FINAL_OUT_AT,
## then out by FINAL_GONE_AT shrinking to 0.6 (Reduce Motion: no shrink); embers. The words are in the middle of the dark
## card, over the score bar's place, so the whole bar is out from the page's first frame until they have gone, and back by
## FINAL_OPEN_S (Ben's card "Move the words up (Recommended)", 2026-12-29). For a player who was handed the phone the room
## dies after it (_open_dies, ui/table/dying_room.gd).
func _final_open_start() -> void:
	final_open_seen = s.turn_count
	if not room_seen.has(s.turn):
		room_seen.append(s.turn)
	_moment()
	var moves: bool = not reduce_motion
	var gen := page_gen
	var dark: Rect2 = _wash_rect()
	var wash: Control = _moment_piece(Moments.Wash.new(), dark)
	wash.most = 0.9
	wash.radius = 12.0 * pt_k
	var top: float = dark.position.y   # _center_words moves them to their place
	var title_l := _moment_title(FINAL_NAME, 40.0, top)
	var line_l := _moment_line(final_open_line(), 20.0, BONE, top + 40.0 * 1.2 + 8.0, 56.0)
	var sp: Control = null
	if moves:
		sp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 140.0, top - 10.0, 280.0, 70.0))
		sp.count = 16
		sp.dot = 1.8 * pt_k
		sp.rise = 26.0 * pt_k
		sp.seed = 5
	var with: Array = [sp] if sp != null else []
	var room: float = _center_words(dark, title_l, line_l, with)
	if line_l.get_line_count() > 2 or room < WORDS_OVER_DICE:
		# a tie's line, with a wide typed name sideways or in a small window: at the crossing's size it takes two rows and fits
		var y: float = line_l.position.y / pt_k
		line_l.free()
		line_l = _moment_line(final_open_line(), 16.0, BONE, y, 56.0)
		_center_words(dark, title_l, line_l, with)
	line_l.set_meta("final_open_line", true)
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		# Stage 12c: the title in with its punch, its line a beat later (FINAL_LINE_AT), held to FINAL_OUT_AT, out by FINAL_GONE_AT
		var out_s: float = maxf(0.01, FINAL_GONE_AT - FINAL_OUT_AT)
		var a: float = _inout(T, 0.0, 0.2, FINAL_OUT_AT, out_s)
		wash.a = a
		title_l.modulate.a = a
		line_l.modulate.a = _inout(T, FINAL_LINE_AT, 0.2, FINAL_OUT_AT, out_s)
		if score_bar != null and is_instance_valid(score_bar):
			score_bar.modulate.a = clampf((T - FINAL_GONE_AT) / maxf(0.01, FINAL_OPEN_S - FINAL_GONE_AT), 0.0, 1.0)
		if moves:
			var sc: float = 1.0 - 0.4 * clampf((T - FINAL_OUT_AT) / out_s, 0.0, 1.0)
			for n in [title_l, line_l]:
				n.pivot_offset = n.size / 2.0
				n.scale = Vector2.ONE * sc * (_punch_at(T, 0.05) if n == title_l else 1.0)
			sp.a = a
			sp.t = T / FINAL_GONE_AT
	update.call(0.0)
	# CROSS_GONE_S more: the score bar stands whole for a frame or more, so the picture that rots has it
	_drive(moment_layer, FINAL_OPEN_S + CROSS_GONE_S, update).tween_callback(func():
		if gen == page_gen:
			_open_dies())


## A person's first turn in Danse Macabre, its card gone: the room dies in front of them (Ben's cards "Their card, then decay
## (Recommended)" and "Build and commit (Recommended)"), once the page has stood for a frame or more, so the picture that
## rots has the board on it.
func _room_open_start() -> void:
	room_seen.append(s.turn)
	var gen := page_gen
	_drive(moment_layer, CROSS_GONE_S, func(_t): pass).tween_callback(func():
		if gen == page_gen:
			_open_dies())


# ---- 5. Free attacks (Ben's card "Only on a change (Rec.)": when a token goes from paid to free, never at the awakening)

## The hint's second line when an attack has just gone free (the mock's "Final round: Strike costs nothing this turn.").
## "Within 150 points of the leader: Bite is free." (Ben's card 'Add "points" (Recommended)', 2026-12-26, #119); short:
## without "points", where that does not fit the hint's one line.
func free_line(key: String, short := false) -> String:
	var name: String = SHORT.get(key, Sins.ability_name(key))
	if s.danse:
		return "%s is free in Danse Macabre." % name   # Ben's card "Approve the list (Recommended)", 2027-01-01: the whole bar, no FREE ATTACKS over it
	var why: String = ("Within %d of the leader" if short else "Within %d points of the leader") % int(s.cfg.get("free_gap", 150))
	return "%s: %s is free." % [why, name]   # 0.38.0d (D1): one wording everywhere ("costs nothing this turn" is gone)


## The token glows gold once (a sine pulse over FREE_GLOW_S) with embers over 0.6 s, once the roll has landed. Reduce
## Motion: the glow alone.
func _free_glow(tok: Button) -> void:
	var gen := page_gen
	var go := func():
		if gen != page_gen or not is_instance_valid(tok) or not tok.is_inside_tree():
			return
		_moment()
		var inv: Transform2D = moment_layer.get_global_transform().affine_inverse()
		var g: Rect2 = tok.get_global_rect()
		var r := Rect2(inv * g.position, g.size)
		var reach: float = 12.0 * pt_k
		var glow := Moments.PillGlow.new()
		glow.col = Color(1.0, 214.0 / 255.0, 120.0 / 255.0)
		glow.k = pt_k
		glow.inner = 0.4
		glow.set_meta("free_glow", true)
		moment_layer.add_child(glow)
		glow.position = r.position - Vector2(reach, reach)
		glow.size = r.size + Vector2(reach, reach) * 2.0
		var sp: Control = null
		if not reduce_motion:
			sp = Moments.Sparks.new()
			sp.count = 10
			sp.dot = 1.8 * pt_k
			sp.rise = 18.0 * pt_k
			sp.seed = 21
			moment_layer.add_child(sp)
			sp.position = Vector2(r.get_center().x - r.size.x * 0.45, r.position.y - 20.0 * pt_k)
			sp.size = Vector2(r.size.x * 0.9, 30.0 * pt_k)
		var update := func(T: float) -> void:
			glow.a = 0.0 if T >= FREE_GLOW_S else sin(T / FREE_GLOW_S * PI)
			if sp != null:
				sp.a = maxf(0.0, 1.0 - T / 0.6)
				sp.t = T / 0.6
		update.call(0.0)
		_drive(moment_layer, maxf(FREE_GLOW_S, 0.6), update)
	if holding:
		revealed.connect(go, CONNECT_ONE_SHOT)   # Stage 12b: when the tokens light (_reveal_now), whichever reveal plays
	else:
		get_tree().process_frame.connect(go, CONNECT_ONE_SHOT)   # the row is laid out by then


## Puts "FREE ATTACKS" (Cinzel Bold 13, gold) over the hint's line, which says why (the mock's two lines). It is the hint's
## own child, so whatever fades, hides or moves the strip takes it along (#163; beside it, it stood alone while a roll landed).
func _free_head() -> void:
	var r: Rect2 = lay.hint
	var was_on := pt_on
	pt_on = true   # its size in layout points, as the line's under it: the page is drawn by now (pt_on is off)
	var hd := _cinzel_label("FREE ATTACKS", 13, GOLD, true)
	pt_on = was_on
	hd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hd.set_meta("free_head", true)
	# 0.38.0c fault 14 (the long line ran to about 3.6 pt from the wood's sides on the iPhone): the long words only where
	# their ink keeps FREE_LINE_CLEAR from the wood each side, else the short ones (free_fits)
	_hint_plain()
	var key := str(title.get_meta("free_key", ""))
	if key != "":
		# the whole words at the bar's size or a smaller one, then the short ones the same way (2027-01-01)
		var sizes: Array = title.get_meta("sizes")
		for i in 2 * sizes.size():
			title.add_theme_font_size_override("font_size", sizes[i % sizes.size()])
			_hint_plain()
			title.text = free_line(key, i >= sizes.size())
			if free_fits(title.text, r.size.x):
				break
	var sb := title.get_theme_stylebox("normal")
	var sides := [sb.content_margin_left, sb.content_margin_right] if sb != null else []
	if sb != null and not hint_fits(title.text):
		# the short words a little too wide ("Superiority" on the folded Duo held sideways): the room at their sides gives
		# way by what is missing, the same on both (Ben: "You don't need my approval for these spacing changes for text")
		var w: float = title.get_theme_font("font").get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, title.get_theme_font_size("font_size")).x
		var side: float = maxf(0.0, floorf((title.size.x - w) / 2.0) - 1.0)
		sb.content_margin_left = side
		sb.content_margin_right = side
	# the hint keeps its rect (no board piece moves); the head's ink and the line's share the wood's height in three even
	# gaps (above the head, between, under the line), placed by their ink from the glyphs' outlines (_ink_rows)
	var hi: Vector2 = _ink_rows(hd.get_theme_font("font"), hd.get_theme_font_size("font_size"), hd.text.to_upper())
	var li: Vector2 = _ink_rows(title.get_theme_font("font"), title.get_theme_font_size("font_size"), title.text)
	var wood_in: float = Kit.SLIM_WOOD * Kit.SLIM_STRIP   # the strip's rim, points (_free_head's strip is the slim inset_wood)
	var gap: float = (r.size.y - 2.0 * wood_in - (hi.y + li.y) / pt_k) / 3.0
	var head_ink: float = wood_in + gap   # from the strip's top
	hd.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_put(title, hd, Rect2(0.0, head_ink - hi.x / pt_k, r.size.x, 18.0))
	hd.set_meta("free_gap", gap)
	title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	if sb != null:
		title.set_meta("free_margins", [sb.get_content_margin(SIDE_TOP), sb.get_content_margin(SIDE_BOTTOM)] + sides)   # for _free_head_off
		sb.set_content_margin(SIDE_TOP, (head_ink + hi.y / pt_k + gap) * pt_k - li.x)
		sb.set_content_margin(SIDE_BOTTOM, 0.0)
	if gap < 2.0 or title.get_line_count() > 1:
		push_error("the hint: ‘%s’ under FREE ATTACKS: %d line(s), gaps of %.1f pt" % [title.text, title.get_line_count(), gap])


## Takes FREE ATTACKS off the hint and gives its box back what _free_head changed: the line in the middle, the box's own
## margins (Ben's card "Center it (Recommended)": the margins stayed, so the line after FINAL ROUND sat low).
func _free_head_off() -> void:
	for c in title.get_children():
		if c.has_meta("free_head"):
			c.queue_free()
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if title.has_meta("free_margins"):
		var was: Array = title.get_meta("free_margins")
		title.remove_meta("free_margins")
		var sb := title.get_theme_stylebox("normal")
		sb.set_content_margin(SIDE_TOP, was[0])
		sb.set_content_margin(SIDE_BOTTOM, was[1])
		sb.content_margin_left = was[2]
		sb.content_margin_right = was[3]


func free_fits(words: String, w_pt: float) -> bool:
	var said_pt: float = title.get_theme_font_size("font_size") / pt_k if is_instance_valid(title) else float(HINT_PT)   # the bar's own size
	var fs: int = int(round(said_pt * WRAP_REF_K))
	var sp: Vector3 = _ink_span(title.get_theme_font("font") if is_instance_valid(title) else garamond, words, fs)
	var wood_in: float = Kit.SLIM_WOOD * Kit.SLIM_STRIP
	return (sp.y - sp.x) / WRAP_REF_K <= w_pt - 2.0 * (wood_in + FREE_LINE_CLEAR) and hint_fits(words)


# ---- 6. The escape

## From the release (_master_free): a pale flare on the window (0.1 to 1.2 s) with embers, FREE in gold leaf over a dark
## band on the felt where PURGATORY stood, rising 10 pt, in 0.3 to 0.6 s, out 1.3 to 1.8 s. The window's held look
## fades as _master_free has it.
## #86: wait: FREE, its band and its embers come this much later, once the roll's points have landed; the window's flare
## stays with the release.
func _escape_start(at: float, wait: float) -> void:
	var moves: bool = not reduce_motion
	var gen := page_gen
	var win: Rect2 = lay.cols[s.turn].window
	var flare: Control = null
	var wsp: Control = null
	if moves:
		var fr: float = win.size.x
		var wc := Vector2(win.get_center().x, win.position.y + win.size.y * 0.5)
		flare = _moment_piece(Moments.Flare.new(), Rect2(wc - Vector2(fr, fr), Vector2(fr, fr) * 2.0))
		flare.col = Color(1.0, 0.97, 0.88)
		wsp = _moment_piece(Moments.Sparks.new(), Rect2(wc - Vector2(win.size.x * 0.75, win.size.x * 0.6), Vector2(win.size.x * 1.5, win.size.x)))
		wsp.count = 18
		wsp.dot = 1.8 * pt_k
		wsp.rise = 20.0 * pt_k
		wsp.seed = 17
	# FREE where PURGATORY stood: between the score bar and the dice, a gap from each. The page makes room for it once the
	# Master has gone, and closes up after it
	var then: Dictionary = _page_with("free")
	var mid: float = then.table.position.y + (then.t_item as Rect2).get_center().y
	var top: float = mid - 40.0 * 1.2 / 2.0
	_skippable(_after(at + MASTER_SINK_S, func():
		if gen == page_gen:
			_make_room("free")))
	var band: Control = _moment_piece(Moments.Band.new(), Rect2(lay.table.position.x, top - 8.0, lay.table.size.x, 58.0))
	var word := _moment_title("FREE", 40.0, top)
	word.set_meta("escape_word", true)
	var sp: Control = null
	if moves:
		sp = _moment_piece(Moments.Sparks.new(), Rect2(lay.table.get_center().x - 90.0, top - 14.0, 180.0, 64.0))
		sp.count = 14
		sp.dot = 1.8 * pt_k
		sp.rise = 30.0 * pt_k
		sp.seed = 23
	var update := func(T: float) -> void:
		if gen != page_gen:
			return
		if flare != null:
			var fs: float = maxf(0.4, ESCAPE_FLARE_S)
			var a: float = 0.0 if T < 0.1 or T >= fs else ((T - 0.1) / 0.25 if T < 0.35 else maxf(0.0, 1.0 - (T - 0.35) / (fs - 0.35)))
			flare.a = a
			wsp.a = a
			wsp.t = T / fs
		# Stage 12c: FREE in from ESCAPE_WORD_AT over ESCAPE_WORD_IN, its punch as it lands, out from ESCAPE_OUT_AT
		var W: float = T - wait if T < wait + ESCAPE_S else ESCAPE_S   # exactly gone at the end
		var k: float = clampf((W - ESCAPE_WORD_AT) / ESCAPE_WORD_IN, 0.0, 1.0)
		var o: float = _inout(W, ESCAPE_WORD_AT, ESCAPE_WORD_IN, ESCAPE_OUT_AT, maxf(0.01, ESCAPE_S - ESCAPE_OUT_AT))
		band.a = o
		word.modulate.a = o
		if moves:
			word.position.y = (top + ESCAPE_RISE_PT * (1.0 - k)) * pt_k
			word.pivot_offset = word.size / 2.0
			var pk: float = _punch_at(W, ESCAPE_WORD_AT + ESCAPE_WORD_IN)
			word.scale = Vector2(pk, pk)
			sp.a = o
			sp.t = maxf(0.0, W) / ESCAPE_S
	update.call(0.0)
	_moment()
	_drive(moment_layer, wait + ESCAPE_S, update, at).tween_callback(func():
		if gen == page_gen:
			_make_room(""))

## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the CPU seats (Stage 13b) and the practice match and its tips (Stage 10e).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/turn_dice.gd extends this file.
extends "res://ui/table/menus.gd"



# ---- Stage 13b: CPU seats (ui/cpu_play.gd plays their turns; game/cpu.gd decides)

## A CPU's turn is on the table (the match not over).
func cpu_turn() -> bool:
	return s != null and s.phase != Rules.OVER and s.turn < s.seats.size() and s.seats[s.turn].cpu


## Who is playing a CPU's turn, under its portrait: the Sin's name, "Gluttony" (Stage 13c). Until 13c it was "Wrath is
## playing", which took two lines: the strip is 84.25 pt and "<Sin> is playing" in Garamond 16 is 88.6 (Lust) to 118.2
## (Gluttony); the Sin's name alone is at most 57.7 (Gluttony). Ben's card after 13b asked for one line.
func cpu_words(i: int) -> String:
	return sin_name(i)


## A person is choosing their answer to a Strike or a Cut a Deal (the choice card is theirs to tap, a CPU's turn or not).
func person_choosing() -> bool:
	if act.is_empty() or not (act.key == "strike" or act.key == "deal") or not act.args.has("target"):
		return false
	return not s.seats[int(act.args.target)].cpu and not act.args.has("choice")


## A CPU is choosing its answer to a Strike or a Cut a Deal: its card is up, bright and not to be tapped, and
## ui/cpu_play.gd answers (_answer; Ben's cards "Put it in (Recommended)" and "Show it for both (Recommended)", #110, #117).
func cpu_choosing() -> bool:
	if s == null or act.is_empty() or not (act.key == "strike" or act.key == "deal") or not act.args.has("target"):
		return false
	return s.seats[int(act.args.target)].cpu and not act.args.has("choice")


## A person acts on a CPU's turn: they choose their answer to its Strike or Cut a Deal, or their Wrath's Spark of Rage
## is armed out of turn (the only move armed by a seat not the turn's). Their card and taps are theirs, not the CPU's.
func person_acting() -> bool:
	return person_choosing() or (not act.is_empty() and s != null and int(act.by) != s.turn)


## Stage 13b: while a CPU plays, the person's buttons under n are drawn dimmed (as under a card, CARD_UNDER_DIM) and
## switched off; ui/cpu_play.gd also takes the taps there (to skip the moment playing (#101)). opaque (a CPU's own card): darkened
## by the same amount and kept opaque, as a card faded by its opacity let the felt's dice show through its rows.
func _cpu_dim(n: Node, opaque := false) -> void:
	var all: Array = n.find_children("*", "BaseButton", true, false)
	if n is BaseButton:
		all.append(n)
	for b in all:
		b.disabled = true
		b.set_meta("cpu_lock", true)
	# no shine on a CPU-locked gold frame: the shine marks the one control to press now (ui/kit.gd), and its band, an
	# add of pale gold's difference from the frame, showed blue over the dimmed End turn (Stage 13b). The frame stays.
	for sh in n.find_children("*", "Control", true, false) + [n]:
		if sh.has_meta("kit_shine"):
			sh.visible = false
	if n is Control and opaque:
		n.modulate = Color(CARD_UNDER_DIM, CARD_UNDER_DIM, CARD_UNDER_DIM, 1.0)
	elif n is Control and n.modulate.a > 0.5:
		n.modulate.a = CARD_UNDER_DIM
		n.set_meta("rest_a", CARD_UNDER_DIM)   # the roll's reveal and the turn's start fade it back to this, not to 1


## The opacity a node rests at once a fade-in ends: 1, or what _cpu_dim set (a fade to 1 undid the CPU's dimming of the
## person's bottom button when the roll's reveal brought it back: seen in Stage 13b's still 1, End turn at full light).
func _rest_a(n: Node) -> float:
	return float(n.get_meta("rest_a", 1.0))


## Stage 13b: a 4-seat match where CPUs play every seat but humans (seat numbers from 0), the Sins dealt at random (a
## test's fixed Sins, sins, seat by seat), on its first turn with no pass page. Until setup (Stage 13d) only the tests
## and the evidence tools start one (tools: cpu=1).
func start_cpu_match(humans: Array = [0]) -> void:
	if practice != null:
		return
	seats = 4
	cpu_seats = []
	for i in seats:
		if not humans.has(i):
			cpu_seats.append(i)
	people = seats - cpu_seats.size()
	new_match([], false)
	for c in [main_menu, rules_page, howto, game_menu, confirm_card, log_card]:
		c.visible = false
	_open_cpu_match(true)   # Stage 13d2: the same start as setup's (dealt, so it saves); the first turn at once, as before


## The node that plays the CPUs' turns, made once (start_cpu_match, continue_match).
func _ensure_cpu_play() -> void:
	if cpu_play == null:
		cpu_play = CpuPlay.new(self)
		add_child(cpu_play)
		_bleed(cpu_play)
		move_child(cpu_play, view_root.get_index() + 1)   # over the table, under every card (as the practice)


# ---- Stage 10e: the practice match (ui/practice.gd) and the tips

## The practice's table: a 4-player match on st (the practice built it), dealt, on the turn player's page next.
func practice_table(st) -> void:
	seats = st.seats.size()
	player_names = ["", "", "", ""]
	new_match([], false)   # the screen's own state for a new match
	s = st
	s.cfg["last_die_every"] = 0   # its dice are scripted: no last-place die, in a new practice, one come back and after the jump
	if s.rng == null:
		s.rng = rng
	log = MatchLog.new()
	_log_header(false)
	picked = false
	dealt = true
	fresh = false
	howto.visible = false
	view = "handover"


## The practice starts (or comes back at a saved step, got from Practice.saved) over this screen. The table's player
## names and size are kept and put back when it ends; a saved real match is not touched.
func start_practice(got := {}) -> void:
	if practice != null:
		return
	var pr = Practice.new(self)
	pr.kept_names = player_names.duplicate()
	pr.kept_seats = seats
	practice = pr
	add_child(pr)
	_bleed(pr)
	move_child(pr, view_root.get_index() + 1)   # over the table, under every card (the Menu, the confirm card)
	_tip_close()
	for c in [main_menu, rules_page, howto, game_menu, confirm_card, log_card]:
		c.visible = false
	if got.is_empty():
		Practice.clear()
		pr.begin()
	else:
		pr.resume(got)


## The practice ends: to the main menu (Leave, Main menu), the setup page (Play a real match) or nowhere (Practice
## again starts it once more). Its save stays when it was left part way (Practice.finished deletes it at the end).
## Play a real match with a match saved asks first, as Play does (Ben's card, 2026-12-27: "Ask, as Play does
## (Recommended)"): dealt from the setup page, the new match would replace the saved one without a word.
func end_practice(to := "main") -> void:
	var pr = practice
	if pr == null:
		return
	practice = null
	player_names = pr.kept_names
	seats = pr.kept_seats
	bleeds.erase(pr)
	remove_child(pr)
	pr.queue_free()
	new_match()
	if to == "main":
		menu_back = true
		main_menu.visible = true
	elif to == "setup":
		main_menu.visible = false
	_refresh()
	if to == "setup" and saves and can_continue():
		_ask_saved()


func _on_practice_again() -> void:
	end_practice("none")
	start_practice()


## How to play's Practice match pill: the practice, at its saved step if it was left part way.
func _on_rules_practice() -> void:
	_set_setting("practice", "offered", true)
	rules_page.visible = false
	start_practice(Practice.saved(self))
	_refresh()


## The practice played to its end: every tip counts as seen (Ben's card "No, the practice counts as seen (Rec.)").
func tips_all_seen() -> void:
	var c := ConfigFile.new()
	c.load(settings_path)
	for k in TIPS:
		c.set_value("prompts", k, true)
		tips_seen[k] = true
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])


## Settings' Show tips again (the in-match Menu's until Stage 12i): [prompts] is cleared, so each tip shows once more;
## the sheet closes, as Done closes it.
func _on_tips_again() -> void:
	var c := ConfigFile.new()
	c.load(settings_path)
	if c.has_section("prompts"):
		c.erase_section("prompts")
	var err := c.save(settings_path)
	if err != OK:
		push_error("settings: could not save %s (%d)" % [settings_path, err])
	tips_seen = {}
	_on_settings_done()


func _process(delta: float) -> void:
	if OS.has_feature("mobile"):
		_watch_safe()
	_tick_clock(delta)
	if tips and s != null and practice == null and tips_seen.size() < TIPS.size():
		_tip_check()


## Stage 13e: the match log's clock (MatchLog.clock, the times in the log) runs while a match is under way and on
## screen: not once it is over, not under the main menu (Return to main menu leaves it saved), not in the practice (its
## log is not kept). The frames stop while the app is in the background, so that time is not counted. Real time, not the
## game's clock (_after): the playtest measures how long a turn takes a person.
func _tick_clock(delta: float) -> void:
	if s == null or log == null or practice != null or s.phase == Rules.OVER or (main_menu != null and main_menu.visible):
		return
	log.clock += delta


## The tip whose moment is now, if it has not been seen on this phone: shown, and saved as seen. Not in the practice,
## not over a card or the main menu, not while a moment plays.
func _tip_check() -> void:
	if not tips or practice != null or s == null or tip_strip != null:
		return
	if view != "turn" or s.phase == Rules.OVER or main_menu == null or main_menu.visible:
		return
	for c in [game_menu, confirm_card, rules_page, log_card, howto, sin_card, seat_card, ledger_card, notes_card, settings_card]:
		if c != null and c.visible:
			return
	if moment_busy() or (_awaken_on() and awaken_state != "done"):
		return
	var shown := func(k): return btn.has(k) and is_instance_valid(btn[k]) and btn[k].is_visible_in_tree()
	var me = s.seats[s.turn]
	for k in TIPS:
		if tips_seen.has(k):
			continue
		var words := ""
		match k:
			"roll":
				if s.phase == Rules.FATE and shown.call("roll") and not me.purgatory:
					words = "Roll your dice. 4,\u00a05,\u00a0and\u00a06 score %d,\u00a0%d,\u00a0and\u00a0%d; 1,\u00a02,\u00a0and\u00a03 score nothing." % [Rules.face_score(s.cfg, 4), Rules.face_score(s.cfg, 5), Rules.face_score(s.cfg, 6)]
			"window":
				# 0.38.0d part 8: a person's first turn after the roll tip was seen (any turn, if it was seen before this
				# screen), nothing armed (no card is open: checked above)
				if tips_seen.has("roll") and s.turn_count > int(tip_turns.get("roll", -1)) and act.is_empty() and not me.cpu:
					words = "Tap a Sin’s window to see their card."
			"buy":
				if shown.call("buy") and not btn.buy.disabled:
					words = "A die costs %d points. It rolls from your next turn on. One a turn." % int(s.cfg.die_cost)
			"awaken":
				# Ben's cards "Show it after the roll (Rec.)" and "When buttons light (Rec.)" (session #15): the first time
				# one of the turn player's own ability buttons is lit (shown and not disabled), not on the round alone; so
				# Pride's Hubris and Envy's Glance show it before the roll, the other Sins after it. Not while the awakening
				# plays (checked above).
				var lit := false
				if s.round_number >= int(s.cfg.get("abilities_round", 2)) and Sins.INFO.has(me.sin):
					for tk in ["t1", "t2"]:
						var ak: String = Sins.INFO[me.sin][tk].key
						lit = lit or (shown.call(ak) and not btn[ak].disabled)
				if lit:
					words = "Abilities are open: one a turn. Tap one to arm it. Tap a Sin’s window to read its card."
			"ability":
				if not act.is_empty() and range(s.seats.size()).any(func(i): return shown.call("pick%d" % i) or shown.call("target%d" % i)):
					# Ben's card "Shorter, one line (Recommended)" (session #17): one line, so the strip fits the main
					# button's frame (_tip_show); "Nothing is spent until you pick." made it two lines, too tall there
					words = "Pick a player, or tap Cancel."
			"fall":
				if me.purgatory and s.phase != Rules.FATE:
					words = "Purgatory: %d%% or more of the dice showed 1,\u00a02,\u00a0or\u00a03." % int(s.cfg.fall_pct)
					# #111 (Ben's card "Short on Duo sideways (Recommended)"): with the table in the middle the tip is clear of
					# the message bar, which says how to get out; elsewhere it covers the bar, so it says it too
					if not lay.around:
						words += PURG_NEXT
			"hit":
				if not tip_hit.is_empty():
					# seats named as the result lines name them, never by Sin (Ben's card "Your Strike took 50 (Rec.)",
					# session #15; docs/screen-checklist.md: short names for seats): "Your Strike took 50 from Player 2."
					words = "%s %s took %d from %s. A hit flashes the window and the score." % [poss_to(tip_hit[0], true), SHORT.get(tip_hit[1], Sins.ability_name(tip_hit[1])), -int(tip_hit[3]), name_to(tip_hit[2])]
			"final":
				var fl: int = Rules.final_leader(s)
				if Rules.final_round(s) and s.turn >= fl:   # everyone before the leader has had theirs
					words = "Last round. Everyone after %s gets one more turn. Score to beat: %d." % [name_to(fl), s.seats[fl].points]
		# the window tip never shares a turn with another tip, either way round
		if words != "" and tip_last_turn == s.turn_count and (k == "window" or tip_turns.get("window", -2) == s.turn_count):
			continue
		if words != "":
			_tip_show(k, words)
			return
	tip_hit = []


const TIP_OFF_DICE := 6.0   # a tip this far from the rolled dice, as a lesson card from what it lights (practice.gd)


## The tip strip (the storyboard's p1 to p7, and the window tip): the tip's words on the kit's pewter panel (0.38.0d part
## 8: no "i" coin; the words take its room, TIP_GAP from the ornaments on both sides), over the hint line (the ability tip in the main button's frame under the ability buttons, empty while a player is picked and clear of the target card: Ben's cards "In the empty space (Rec.)", session #15, and "Shorter, one line (Recommended)", session #17). It takes no taps; the next tap anywhere closes it.
func _tip_show(k: String, words: String) -> void:
	tips_seen[k] = true
	if s != null:
		tip_turns[k] = s.turn_count
		tip_last_turn = s.turn_count
	_set_setting("prompts", k, true)
	tip_key = k
	if k == "hit":
		tip_hit = []
	var was_on := pt_on
	pt_on = true
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w_pt: float = lay.table.size.x if lay.around else lay.w - 2.0 * 16.0
	if k == "ability":
		w_pt = lay.bottom.size.x
	var l := _garamond_label(words, 16, BONE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(l)
	pt_on = was_on
	pc.set_meta("tip", k)
	pc.set_meta("words", words)
	add_child(pc)
	move_child(pc, view_root.get_index() + 1)
	# Stage 11e: the coin and the words sit inside the frame's inner edge, TIP_GAP clear of the corner ornaments on both
	# sides (they ran under the right one) and TIP_GAP_Y clear of the rim above and below (a third line sat on it). The ornaments shrink with a short strip (Kit.panel_reach), and the strip's
	# height comes from the words' wrap, so the first pass takes the ornaments at the strip's tallest (full size) and the
	# second at the height that gave: the words can only get wider, so the strip only gets shorter and its ornaments
	# smaller, and the words stay inside.
	var h := 0.0
	for pass_n in 2:
		var sz := Vector2(w_pt * pt_k, h if pass_n > 0 else INF)
		var side: float = Kit.panel_reach(sz, pt_k) + TIP_GAP * pt_k
		Kit.panel(pc, "panel_pewter", Vector2(side, Kit.panel_rim(sz, pt_k) + TIP_GAP_Y * pt_k), null, pt_k)
		l.custom_minimum_size.x = w_pt * pt_k - 2.0 * side   # 0.38.0d part 8: the words take the coin's room
		for c in [l, pc]:
			c.update_minimum_size()   # the row's and the panel's cached minimum sizes would keep the words' last wrap
		h = pc.get_combined_minimum_size().y
	var y: float = (lay.hint.end.y * pt_k - h) if k != "ability" else lay.bottom.position.y * pt_k
	pc.position = Vector2(16.0 * pt_k, maxf(0.0, y))
	if lay.around:
		# #106, the table in the middle (Ben's cards "Middle of screen (Recommended)", "As wide as table (Recommended)",
		# "Keep it low (Recommended)", 2026-12-24): in the middle of the whole screen, safe areas included; the pick tip
		# stays in the bottom button's place, clear of the target card it opens with
		pc.position = Vector2(size.x + safe_r - safe_l, size.y + safe_b - safe_t) / 2.0 - Vector2(w_pt * pt_k, h) / 2.0
		pc.position.y = _off_dice(pc.position.y, h)
		if k == "ability":
			pc.position = lay.bottom.position * pt_k
	elif k == "ability":
		pc.position.x = lay.bottom.position.x * pt_k   # in the big button's place, the Menu beside it
	pc.size = Vector2(w_pt * pt_k, h)
	tip_strip = pc
	if k == "ability" and not act.is_empty():
		# the frame must stay empty and tall enough while a player is picked: say so loudly if a new state or longer
		# words break that (fix038f_test test_pick_tip_place measures it on four phones)
		if (y + h) / pt_k > lay.h + 0.5:
			push_error("the pick tip: its foot %.1f pt is below the safe area's %.1f pt" % [(y + h) / pt_k, lay.h])
		var tip_r := Rect2(pc.position, pc.size).grow(-0.5 * pt_k)
		for bk in btn:
			var b = btn[bk]
			if b is Control and is_instance_valid(b) and b.is_visible_in_tree() and b.size.y < size.y * 0.9 and Rect2(b.global_position - global_position, b.size).intersects(tip_r):
				push_error("the pick tip lies over the visible button %s" % bk)
	if animate:
		pc.modulate.a = 0.0
		pc.create_tween().tween_property(pc, "modulate:a", 1.0, NOTICE_IN)


## #108 (Ben's card "Move it off dice (Recommended)"): where a tip h tall (pixels) goes instead of y: up or down only as far as
## it takes to be TIP_OFF_DICE clear of the rolled dice, on the screen; y itself with none on the table. Where the message
## bar under them leaves less than that on both sides, in the middle between the two (#165): the bar stays in view.
func _off_dice(y: float, h: float) -> float:
	if tray == null or not is_instance_valid(tray) or not tray.is_visible_in_tree():
		return y
	var dice := Rect2()
	for d in tray.get_children():
		if d is Control and d.has_meta("face") and int(d.get_meta("face")) > 0:
			var r := Rect2(d.global_position - global_position, d.size)
			dice = r if dice.size == Vector2.ZERO else dice.merge(r)
	var gap: float = TIP_OFF_DICE * pt_k
	if dice.size == Vector2.ZERO or y + h + gap <= dice.position.y or y >= dice.end.y + gap:
		return y
	var up: float = dice.position.y - gap - h
	var down: float = dice.end.y + gap
	var bar: float = lay.hint.position.y * pt_k
	if dice.end.y + h <= bar:
		down = minf(down, (dice.end.y + bar - h) / 2.0)
	if up < 0.0 and down + h > size.y:
		push_error("the tip: no place clear of the rolled dice")
		return y
	if up < 0.0 or (down + h <= size.y and down - y < y - up):
		return down
	return up


func _tip_close() -> void:
	if tip_strip != null and is_instance_valid(tip_strip):
		tip_strip.queue_free()
	tip_strip = null
	tip_key = ""


## The felt's fill on the table (_felt: the table's first child), whose index a piece drawn on the felt goes after.
func _felt_fill_index() -> int:
	for c in table_node.get_children():
		if c.has_meta("surface_art"):
			return c.get_index()
	push_error("the table has no felt fill")
	return -1


## The table's rect on the page (points) and a rect given in the table's own points, on the page.
func _on_table(r: Rect2) -> Rect2:
	return Rect2(lay.table.position + r.position, r.size)


## The felt's wash (the mock: the table's inside from 8 pt in, down to 12 pt above the dice), on the page.
func _wash_rect() -> Rect2:
	return _on_table(Rect2(8.0, 8.0, lay.table.size.x - 16.0, lay.t_dice.position.y - 12.0))


## A gold-leaf title (Cinzel Bold, gilt) across the table, centered, at page points y. Its size is in layout points (pt_on):
## a moment starts once the page is drawn and pt_on is off, and px() then sizes by the screen's width, which sideways and
## on an iPad drew the words far over their size (Ben's cards "Correct them (Recommended)", "Layout size (Recommended)").
func _moment_title(words: String, size_pt: float, y: float) -> Label:
	var was_on := pt_on
	pt_on = true
	var l := _cinzel_label(words, size_pt, Kit.ink("title"), true)
	pt_on = was_on
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.gilt(l)
	# a long title (DANSE MACABRE) steps down until it is clear of the table's metal frame
	var fs: int = l.get_theme_font_size("font_size")
	while fs > 1 and l.get_theme_font("font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > (lay.table.size.x - 2.0 * TITLE_CLEAR) * pt_k:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)
	_put(moment_layer, l, Rect2(lay.table.position.x, y, lay.table.size.x, size_pt * 1.2))
	return l


## A Garamond line across the table (16 pt in from its sides), centered, wrapping, at page points y, h tall;
## its size in layout points, as the title's.
func _moment_line(words: String, size_pt: float, col: Color, y: float, h: float) -> Label:
	var was_on := pt_on
	pt_on = true
	var l := _garamond_label(words, size_pt, col)
	pt_on = was_on
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(moment_layer, l, Rect2(lay.table.position.x + 16.0, y, lay.table.size.x - 32.0, h))
	return l


const TITLE_CLEAR := 12.0       # a moment's title keeps this far from the table's sides, in layout points (its frame takes 9)
const WORDS_OVER_DICE := 6.0   # a moment's last row ends this far over the dice or more, in layout points


## Two sentences that do not fit one row get a row each, where that takes no more rows than the wrap does ("Player 1 has
## 1040." over "Everyone else gets one last turn."; Ben's card, 2026-12-23: "Same words, higher (Recommended)").
func _row_a_sentence(l: Label) -> void:
	var rows: int = l.get_line_count()
	var cut: int = l.text.find(". ")
	if rows < 2 or cut < 0:
		return
	var own: String = l.text
	l.text = own.substr(0, cut + 1) + "\n" + own.substr(cut + 2)
	if l.get_line_count() > rows:
		l.text = own


## A moment's title and the line under it moved up or down together (more: what goes with them) to the middle of r (page
## points), by their drawn letters: the title's top and the foot of the line's last row, as it wraps on this screen (Ben,
## 2026-12-29: "Text here is not centered in the card"; his card "Move the words up (Recommended)").
## Returns the room left over them, as much as under them (points). tests/table_moment_sizes_test.gd holds it, and the
## words clear of the dice, on every test device.
func _center_words(r: Rect2, title_l: Label, line_l: Label, more: Array) -> float:
	var tf: Font = title_l.get_theme_font("font")
	var tfs: int = title_l.get_theme_font_size("font_size")
	var head: float = title_l.position.y + (title_l.size.y - tf.get_height(tfs)) / 2.0 + _ink_rows(tf, tfs, title_l.text).x
	var last: float = line_l.get_character_bounds(line_l.text.length() - 1).position.y
	var row := ""   # the last row's own letters
	for i in line_l.text.length():
		if absf(line_l.get_character_bounds(i).position.y - last) < 1.0:
			row += line_l.text[i]
	var ink: Vector2 = _ink_rows(line_l.get_theme_font("font"), line_l.get_theme_font_size("font_size"), row)
	var foot: float = line_l.position.y + last + ink.x + ink.y
	var by: float = r.get_center().y * pt_k - (head + foot) / 2.0
	for n in [title_l, line_l] + more:
		n.position.y += by
	return (r.size.y - (foot - head) / pt_k) / 2.0


func _moment_piece(n: Control, r: Rect2) -> Control:
	_put(moment_layer, n, r)
	if "k" in n:
		n.k = pt_k
	return n


## Stage 12c: a moment's one punch at T, starting at t0 (seconds from the moment's start): 1 before and after, up to
## MOMENT_PUNCH_SCALE and back over MOMENT_PUNCH_S, the reveal's curve (_reveal_pose). 1 with Reduce Motion on.
func _punch_at(T: float, t0: float) -> float:
	var u: float = (T - t0) / maxf(0.001, MOMENT_PUNCH_S)
	if reduce_motion or u <= 0.0 or u >= 1.0:
		return 1.0
	return 1.0 + (MOMENT_PUNCH_SCALE - 1.0) * sin(PI * u)

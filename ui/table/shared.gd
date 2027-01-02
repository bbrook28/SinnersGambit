## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: _init, _ready, the match, save and resume, the match log, names and sentences, taps, drawing, the seats' words, pass the phone, the shared pieces, building.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/menus.gd extends this file.
extends "res://ui/table/hooks.gd"



func _init() -> void:
	animate = not still and DisplayServer.get_name() != "headless"
	SoftLight.warm_up()   # #86
	cinzel = FontVariation.new()
	cinzel.base_font = CINZEL_FILE
	# the weight axis by its tag number: Godot ignores the "wght" name as a key, and the font then draws at 400
	var wght := TextServerManager.get_primary_interface().name_to_tag("wght")
	cinzel.variation_opentype = {wght: 600}
	cinzel_bold = FontVariation.new()
	cinzel_bold.base_font = CINZEL_FILE
	cinzel_bold.variation_opentype = {wght: 700}
	garamond = FontVariation.new()
	garamond.base_font = GARAMOND_FILE
	garamond_bold = FontVariation.new()   # Stage 10d2: the Hubris odds' emphasis only (docs/layout-v2.md, type rules)
	garamond_bold.base_font = GARAMOND_FILE
	garamond_bold.variation_opentype = {wght: 700}
	pop_font = cinzel_bold   # THIS TURN's face (above)


func _ready() -> void:
	_load_settings()
	_read_reduce_motion()
	if DisplayServer.get_name() != "headless":
		SinLive.warm()   # Stage 10a: the Sins' stills and rest frames read on a thread from launch, not when first shown
	_build()
	perf = PerfReadout.new()
	perf.host = self
	add_child(perf)
	perf.set_on(perf_setting)
	resized.connect(_on_resized)
	resized.connect(_place_bars)
	get_viewport().size_changed.connect(_apply_safe)
	if get_parent() is Control:
		get_parent().resized.connect(_apply_safe)   # a holder that changes shape (a split window, the tests) is a resize too
	_apply_safe()
	_apply_safe.call_deferred()   # a phone may report its safe area only once the window is up
	new_match()
	if menu_first:
		main_menu.visible = true
		_refresh()


## The page is built again at the new size. A name being typed keeps its field, its caret and the keyboard (#80: a rotation
## builds setup's fields anew).
func _on_resized() -> void:
	if s == null or safe_moving:
		return
	# #80: the new shape's insets first, so the page is never built on the old ones (a rotation: 118 points of side insets
	# on an upright phone); if they moved, _apply_safe has built it
	var was := size
	_apply_safe()
	if size != was:
		return
	var typing := -1
	var caret := 0
	for i in name_fields:
		if is_instance_valid(name_fields[i]) and name_fields[i].has_focus():
			typing = i
			caret = name_fields[i].caret_column
	_refresh()
	if typing >= 0 and name_fields.has(typing) and is_instance_valid(name_fields[typing]) and name_fields[typing].is_visible_in_tree():
		name_fields[typing].grab_focus()
		name_fields[typing].deselect()
		name_fields[typing].caret_column = caret


func new_match(chosen: Array = [], card := true, was_picked := false) -> void:
	tip_turns = {}   # 0.38.0d part 8: the turns tips showed in belong to the match they showed in
	tip_last_turn = -1
	for k in tips_seen.keys():
		if str(k).contains("_"):   # one person's, in the match before: from now on everyone's
			tips_seen.erase(k)
			tips_seen[str(k).get_slice("_", 0)] = true
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	# Fixed Sins (tests, screenshots) are used seat by seat; with too few for the table they are dealt at random.
	var fixed: Array = sins.slice(0, seats) if sins.size() >= seats else []
	if chosen.size() == seats:
		fixed = chosen
	var over: Dictionary = rules_over.duplicate()
	over["seats"] = seats
	s = Rules.new_match(Config.merged(over), rng, fixed)
	for i in cpu_seats:
		if i < s.seats.size():
			s.seats[i].cpu = true   # Stage 13b: the CPUs keep their seats (Restart)
	fresh = true
	panels = []
	last_r = {}
	master_falls = 0
	cost_seen = {}
	awaken_seen = -1
	awaken_state = ""
	# what the last match showed or was about to show: none of it may reach this one (tests/sweep_bugs_test.gd
	# test_restart_like_fresh compares the screen with a fresh match's)
	if cpu_play != null:
		cpu_play.reset()
	cpu_pick = ""
	spark_beat = false
	_clear_flash()
	hint_override = ""
	returned = ""
	arrivals = []
	flies = []
	feast_index = -1
	seen_supply = -1
	seen_purg = -1
	seen_watch = -1
	seen_escape = -1
	hit_by = -1
	tip_hit = []
	last_result = ""
	roll_before = 0
	roll_after = 0
	roll_purg = false
	turn_steps = []
	pop_seen = 0
	big_turn = -1
	big_seen = 0
	big_key = ""
	dice_swapped = false
	glance_from = []
	rev = {}
	holding = false
	reveal_turn = -1
	turn_start_due = false
	resume_as_was = -1
	final_shown = ""
	look_page = []
	felt_seen = ""
	cue_key = ""
	win_seen = ""
	hit_due = {}
	hit_reveal = {}
	cross_due = {}
	cross_hold = false
	cross_run = false
	danse_seen = false
	reach_due = {}
	reach_hold = false
	final_open_seen = -1
	room_seen = []
	look_pts = []
	look_hits = {}
	log = MatchLog.new()
	picked = was_picked or (chosen.size() == seats and card)
	_log_header(picked)
	shares = []
	copied = ""
	final_seen = ""
	seen_points = []
	seen_rolls = []
	for t in counting.values():
		if t.is_valid():
			t.kill()
	counting = {}
	news = []
	for i in seats:
		shares.append(["", 0])
		news.append([])
	view = "handover"
	note = ""
	event = ""
	act = {}
	picking = false
	picks = []
	swap_refused = []
	howto.visible = card and chosen.size() != seats
	dealt = not howto.visible
	sin_card.visible = false
	seat_card.visible = false
	ledger_card.visible = false
	log_card.visible = false
	game_menu.visible = false
	confirm_card.visible = false
	rules_page.visible = false
	_refresh()


# ---- save and resume (Stage 10b part 2; Ben's card, 2026-12-08: "Save and resume (Rec.)"; ui/match_save.gd)

## A match is under way here: the Sins are dealt or picked and it has not ended.
func match_under_way() -> bool:
	return s != null and dealt and not picking and s.phase != Rules.OVER


## Saves the match under way (after each turn, and when the app goes to the background). Nothing on a screen that does
## not save (tests, tools) or with no match under way, so an unplayed fresh table never replaces a saved match.
func save_now() -> void:
	if practice != null:
		return   # Stage 10e: the practice keeps its own save (ui/practice.gd); a saved real match is never touched by it
	if saves and match_under_way():
		MatchSave.write(self)


## The match here has ended or been left: its save goes. Not for a table that was never dealt (Sin selection after a
## launch), so a saved match stays until a match is played over it or left.
func save_clear() -> void:
	if practice != null:
		return   # Stage 10e: as save_now
	if saves and dealt:
		MatchSave.clear()


## A saved match that can be continued (the file is there and passes MatchSave.read's checks).
func can_continue() -> bool:
	return not MatchSave.read(self).is_empty()


## Continue: the saved match, at the turn it was saved on, on the turn player's pass page. Returns false,
## changing nothing, if there is no saved match or it is old or broken (MatchSave.read logs which).
## Stage 13d: a match with CPU seats gets them back (cpu_seats from each seat's saved kind) and has no pass page when the
## turn is a CPU's or only one person plays (the pass page is only between two people); on a CPU's turn
## ui/cpu_play.gd picks the turn up where its state stands (CpuPlay.resume).
func continue_match() -> bool:
	var got := MatchSave.read(self)
	if got.is_empty():
		return false
	var sc: Dictionary = got.screen
	seats = sc.seats
	var st = got.state
	cpu_seats = []
	for i in st.seats.size():
		if st.seats[i].cpu:
			cpu_seats.append(i)
	_keep_log()
	new_match(st.seats.map(func(q): return q.sin), false)   # every passing piece of the screen back to a new match's
	st.cfg = s.cfg
	st.rng = rng
	if rng is RandomNumberGenerator and got.rng.size() == 2:
		rng.seed = got.rng[0]
		rng.state = got.rng[1]   # after the seed: setting the seed resets the state
	s = st
	log = got.log
	for k in MatchSave.SCREEN:
		set(k, sc[k])
	dealt = true
	# what was already shown on that turn is not played again: the fall, the Master's watch and the escape
	seen_purg = s.turn_count
	seen_watch = s.turn_count
	seen_escape = s.turn_count
	# Stage 12j (Ben's card after 12i, "Show it as it was (Rec.)"): a turn already rolled is shown as it was after the pass
	# page, with no turn start and no fade in (_on_ready, _turn_start); a turn not yet rolled starts as any turn does
	resume_as_was = s.turn_count if s.phase != Rules.FATE else -1
	flies = []
	view = "handover"
	main_menu.visible = false
	if not cpu_seats.is_empty():
		_ensure_cpu_play()
		var people: int = s.seats.filter(func(q): return not q.cpu).size()
		if s.seats[s.turn].cpu or people < 2:
			_on_ready()
			if cpu_turn():
				cpu_play.resume()
			return true
	_refresh()
	return true


# ---- the match log

## A move by a seat, with what it did to that seat's points since before. snap: every seat's points before the move;
## any other player whose points changed goes in the same bracket.
func _log(seat: int, words: String, before: int, snap := []) -> void:
	log.add(s.round_number, who(seat), words, s.seats[seat].points - before, s.seats[seat].points, _others_changed(seat, snap))


## [[name, change, total, seat], ...] for each seat but this one whose points differ from snap.
func _others_changed(seat: int, snap: Array) -> Array:
	var out := []
	for i in snap.size():
		if i != seat and s.seats[i].points != snap[i]:
			out.append([seat_name(i), s.seats[i].points - snap[i], s.seats[i].points, i])
	return out


## Every seat's points now.
func _points() -> Array:
	return s.seats.map(func(q): return q.points)


## The log's first line: "Sinners' Gambit 0.25.0, 4 players, Sins picked: P1 Wrath, P2 Lust, P3 Gluttony, P4 Pride".
func _log_header(picked: bool) -> void:
	var names := []
	for i in s.seats.size():
		names.append("%s %s" % [seat_tag(i), sin_name(i) if s.seats[i].sin != "" else "no Sin"])
	log.header = "Sinners’ Gambit %s, %d players, Sins %s: %s" % [Version.VERSION, s.seats.size(), "picked" if picked else "dealt", ", ".join(names)]


## An ability changed what this roll scored: count it, show it beside the score, and return the words for the log.
func _share(seat: int, key: String, points: int, unscored := 0) -> String:
	var words := "%s %s" % [SHARE_NAMES[key], MatchLog.signed(points)]
	shares[seat] = [words, unscored]
	log.count(seat, Sins.ability_name(key), points)
	return ", " + words


## The settled roll of the player whose turn it is. whisper: what Lust's swap added to it (null: no swap).
func _log_roll(r: Dictionary, whisper = null) -> void:
	var seat: int = s.turn
	var cfg: Dictionary = s.cfg
	var words := MatchLog.ROLLED + "%s, scored %d" % [faces_text(r.faces), r.scored]
	var low := Rules.lows(cfg, r.faces)
	if whisper != null:
		words += _share(seat, "whisper", whisper)
	if r.get("glance", 0) > 0:
		words += _share(seat, "glance", 0 if r.purgatory else Rules.face_score(cfg, r.glance))
	# 0.38.0c (audit row 1): the Hubris words say what happened, with the number to beat; the totals keep counting what
	# Hubris added (+80) or took (the dice's worth), as before
	if r.get("hubris", "") == "won":
		_share(seat, "hubris", r.scored - Rules.score(cfg, r.faces))
		words += ", Hubris %s: beat %d" % [MatchLog.signed(r.scored - Rules.score(cfg, r.faces)), int(r.beat)]
	elif r.get("hubris", "") == "lost":
		_share(seat, "hubris", -Rules.score(cfg, r.faces))
		words += ", Hubris failed: %d to beat" % int(r.beat)
	elif r.get("hubris", "") == "fell":
		# #99: a call whose roll fell into Purgatory is a use too. The fall took the points, not Hubris: +0. Not _share, whose
		# words the ledger would show as "Hubris added 0."
		log.count(seat, Sins.ability_name("hubris"), 0)
		words += ", Hubris failed: %d to beat" % int(r.beat)
	if r.get("drip", false):
		words += _share(seat, "drip", int(cfg.drip_gain), int(cfg.drip_gain))
	# Stage 12j (POLISH.md, 0.36.0 play): a die Charm took scores for Charm in the totals, as Glance's and Whisper's
	# gains do; Stage 13a (Ben's card "Credit them too (Rec.)"): so does a die Vengeful Strike or Cut a Deal took. Each
	# use (and cost) was counted when the ability was used, so this adds no use. Only Charm's roll entry names its die.
	var taken := _taken_scored(r, seat)
	for via in taken:
		log.credit(seat, Sins.ability_name(via), int(taken[via]))
	if taken.has("charm"):
		words += ", Charm’s die %s" % MatchLog.signed(int(taken.charm))
	if r.get("aura", false):
		words += ", Lethargic Aura (one die rolled twice, the lower kept)"
	if r.escaped:
		words += ", out of Purgatory"
	elif r.purgatory and not Rules.falls(cfg, r.faces):
		words += ", stays in Purgatory"
	elif r.purgatory:
		words += ", %d of %d low, " % [low, r.faces.size()] + MatchLog.FELL
	_log(seat, words, roll_before - _tribute_on(r, seat))
	_tribute_show(r.get("tribute", {}), seat, _roll_gain_name(r))


## What the dice taken from other players scored in this roll, by the ability that took them ({"charm": 60}; {} for
## none rolled): they are the last of the roll's own dice (before a Glance's copied die), in the order of s.loans, as the
## seat's row rings them (_rival_die); 0 in Purgatory. A loan with no ability named (an old save) is not counted.
func _taken_scored(r: Dictionary, seat: int) -> Dictionary:
	var rolled := []
	for l in s.loans:
		if int(l.taker) == seat and l.get("rolled", false):
			rolled.append(str(l.get("via", "")))
	var out := {}
	var faces: Array = r.faces
	var end: int = faces.size() - (1 if int(r.get("glance", 0)) > 0 else 0)
	for k in rolled.size():
		var via: String = rolled[k]
		if via == "":
			continue
		var j: int = end - rolled.size() + k
		var got := 0
		if not r.purgatory and j >= 0 and j < faces.size():
			got = Rules.face_score(s.cfg, int(faces[j]))
		out[via] = int(out.get(via, 0)) + got
	return out


## What Tribute paid this seat out of a result ({seat, gain}), or 0: so a log line's change is the seat's own.
func _tribute_on(r: Dictionary, seat: int) -> int:
	var t: Dictionary = r.get("tribute", {})
	return int(t.gain) if not t.is_empty() and int(t.seat) == seat else 0


## The roll's ability gains Tribute was paid on, in words: "Slow Drip", "Hubris and Green-Eyed Glance".
func _roll_gain_name(r: Dictionary) -> String:
	var parts := []
	if r.get("hubris", "") == "won":
		parts.append(Sins.ability_name("hubris"))
	if r.get("drip", false):
		parts.append(Sins.ability_name("drip"))
	if r.get("glance", 0) > 0:
		parts.append(Sins.ability_name("glance"))
	return " and ".join(parts)


## Tribute paid Greed (Stage 11d1): t is {seat, gain} from the rules ({} for none); from: the seat whose ability gained;
## what: that ability's name. Greed's plate flashes, Greed hears of it, and it goes in the log and Greed's totals.
func _tribute_show(t: Dictionary, from: int, what: String) -> void:
	if t.is_empty():
		return
	var g: int = int(t.seat)
	var gain: int = int(t.gain)
	var bit := "Tribute +%d" % gain
	flash[g] = bit if not flash.has(g) else str(flash[g]) + " · " + bit
	_news(g, {"by": from, "you": "Tribute from %s’s %s" % [seat_name(from), what], "they": "Tribute from %s’s %s" % [seat_name(from), what],
		"tag_you": "Tribute from %s’s %s" % [seat_tag(from), what], "change": "+%d" % gain})
	log.add(s.round_number, who(g), "Tribute: gained %d from %s’s %s" % [gain, seat_name(from), what], gain, s.seats[g].points)
	log.count(g, Sins.ability_name("tribute"), gain)


func _on_log() -> void:
	shown_log = log
	log_card.visible = true
	_raise(log_card)
	copy_words = "Copy log"
	_refresh()


## The last finished or abandoned match's log, from the main menu or Sin selection.
func _on_last_log() -> void:
	if last_log == null:
		return
	shown_log = last_log
	log_card.visible = true
	_raise(log_card)
	copy_words = "Copy log"
	_refresh()


## Keep this match's log as the last match's, if anything happened: at the end of a match, and on leaving one.
func _keep_log() -> void:
	if log.entries.is_empty() or practice != null:
		return   # Stage 10e: the practice's log is not a match's: Last match keeps the real one
	last_log = log
	last_names = []
	last_points = []
	for i in s.seats.size():
		last_names.append(who(i))
		last_points.append(s.seats[i].points)


## A card drawn above the others (the log over the main menu, How to play over the Menu).
func _raise(card: Control) -> void:
	move_child(card, get_child_count() - 1)


func _on_close_log() -> void:
	log_card.visible = false
	_refresh()


## The whole match as plain text, to the clipboard.
func _on_copy_log() -> void:
	var names := []
	var points := []
	for i in s.seats.size():
		names.append(who(i))
		points.append(s.seats[i].points)
	var lg = log
	if shown_log != null and shown_log != log:
		lg = shown_log
		names = last_names
		points = last_points
	copied = lg.copy_text(names, points)
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(copied)
		copy_words = "Copied"
	else:
		copy_words = "No clipboard here"
	if copy_btn != null and is_instance_valid(copy_btn):
		copy_btn.text = copy_words


## Has the player used this ability for this turn? (Spark of Rage: for this round.)
func spent(p, key: String) -> bool:
	return p.used.has(key) or (key == "spark" and p.spark_used)


# ---- names and sentences

func seat_name(i: int) -> String:
	var n: String = str(player_names[i]).strip_edges() if i >= 0 and i < player_names.size() else ""
	return n if n != "" else "Player %d" % (i + 1)


## The short tag where "P1" is used: a typed name's first 3 letters in capitals, else Pn. When two players' tags would
## match, both become 2 letters and the seat number (BE1, BE2; Ben, 2026-11-29).
func seat_tag(i: int) -> String:
	var mine := _tag3(i)
	if mine == "":
		return "P%d" % (i + 1)
	var seats_n: int = s.seats.size() if s != null else player_names.size()
	for j in seats_n:
		if j != i and _tag3(j) == mine:
			return mine.left(2) + str(i + 1)
	return mine


func _tag3(i: int) -> String:
	var n: String = str(player_names[i]).strip_edges().replace(" ", "") if i >= 0 and i < player_names.size() else ""
	return n.left(3).to_upper()


## A sentence with the typed names in it as the plates' short names (seat_tag: "Benjamin" is "BEN"), for the hint alone and
## only where the full names need a third line (Ben's card "Only when needed (Recommended)", 2026-12-26). The sentences come
## here finished, so the names are found in them: whole words only, and never inside an ability's name (a player may be
## called Strike). Players with the same typed name cannot be told apart in the sentence, so they share its first letters.
func short_names(words: String) -> String:
	var short := {}
	for i in player_names.size():
		var n: String = str(player_names[i]).strip_edges()
		if n != "":
			short[n] = _tag3(i) if short.has(n) else seat_tag(i)
	if short.is_empty():
		return words
	var kept: Array = []
	for sin in Sins.INFO:
		kept.append_array([Sins.INFO[sin].t1.name, Sins.INFO[sin].t2.name])
	var any: Array = kept + short.keys()
	any.sort_custom(func(a, b): return a.length() > b.length())
	var quoted: Array = any.map(func(n): return "\\Q" + n.replace("\\E", "\\E\\\\E\\Q") + "\\E")
	var re := RegEx.create_from_string("(?<![\\p{L}\\p{N}])(?:" + "|".join(quoted) + ")(?![\\p{L}\\p{N}])")
	var out := ""
	var at := 0
	for m in re.search_all(words):
		out += words.substr(at, m.get_start() - at) + str(short.get(m.get_string(), m.get_string()))
		at = m.get_end()
	return out + words.substr(at)


func _fit_name(c: Control, pts: float, max_px: float, on_scale := false) -> bool:
	var words: String = c.text.to_upper() if c is Label and (c as Label).uppercase else c.text
	var p := pts
	while p > 13.0 and _cinzel_w(words, p) > max_px:
		if on_scale:
			var below: Array = TYPE_SCALE.filter(func(z): return z < p)
			p = below[0] if not below.is_empty() else 13.0
		else:
			p -= 1.0
	var fs := fpx(p)
	if c is Label:
		c.add_theme_font_override("font", _tight(cinzel_bold, fs, 0.2, 0.25))
	else:
		c.add_theme_font_override("font", cinzel_bold)
	c.add_theme_font_size_override("font_size", fs)
	c.set_meta("name_max_px", max_px)
	return _cinzel_w(words, p) <= max_px


func _cinzel_w(words: String, p: float) -> float:
	var w := 0.0
	for ln in words.split("\n"):
		w = maxf(w, cinzel_bold.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(p)).x)
	return w


func sin_name(i: int) -> String:
	return str(s.seats[i].sin).capitalize()


## Stage 13b (Ben, 2026-12-13: "With exactly one human at the table, the screen says 'you' for them"): the one seat not
## played by a CPU, or -1 (no CPU, or two or more people: then the screen keeps seat names). The log keeps them always.
func lone_human() -> int:
	if s == null:
		return -1
	var h := -1
	for i in s.seats.size():
		if not s.seats[i].cpu:
			if h >= 0:
				return -1
			h = i
	return h


## 0.38.0c (audit row 6, requirement 142: "you" means the player whose turn it is): the seat a sentence calls "you": the
## turn player when a person plays it; on a CPU's turn the one person at a CPU table (Stage 13b); else -1 (a CPU's turn
## with two or more people: every seat is named). Tags keep PN (tag_to: the lone human only, Stage 13b).
## In the practice it is always the learner: it plays the rivals itself, so their seats are not marked as a CPU's.
func you_seat() -> int:
	if s == null:
		return -1
	if practice != null and s.phase != Rules.OVER:
		return practice.ME
	# the match over: no one's turn (the win page names every seat, as before; the lone human stays "you")
	if s.phase != Rules.OVER and s.turn >= 0 and s.turn < s.seats.size() and not s.seats[s.turn].cpu:
		return s.turn
	return lone_human()


## Does a line about what this seat did name the seat? A CPU's and, in the practice, a rival's (the practice plays them, so
## they are not marked as a CPU's); a person's says "you".
func by_rival(i: int) -> bool:
	if practice != null and i >= 0:
		return i != practice.ME
	return i >= 0 and i < s.seats.size() and s.seats[i].cpu


## A seat named on screen: "you" (cap: "You") for you_seat, else its name.
func name_to(i: int, cap := false) -> String:
	if i >= 0 and i == you_seat():
		return "You" if cap else "you"
	return seat_name(i)


## A seat's possessive on screen: "your" (cap: "Your") for you_seat, else "Player 4's".
func poss_to(i: int, cap := false) -> String:
	if i >= 0 and i == you_seat():
		return "Your" if cap else "your"
	return seat_name(i) + "’s"


## A seat's short tag on screen: "you" for the one human at a CPU table, else seat_tag ("P4").
func tag_to(i: int) -> String:
	return "you" if i >= 0 and i == lone_human() else seat_tag(i)


## "Player 1 (Wrath)".
func who(i: int) -> String:
	if s.seats[i].sin == "":
		return seat_name(i)
	return "%s (%s)" % [seat_name(i), sin_name(i)]


## The dice a seat will have on its next turn, as far as is already decided: a die it holds on loan that is not fresh
## with 1 turn left goes back at the end of this turn, and a die it lent that is not fresh with 1 turn left comes home
## at the end of the taker's turn, which comes first (game/rules.gd, pass_turn). Dice taken from it before then
## (Strike, Deal or Charm on another's turn) cannot be known yet.
func next_dice(i: int) -> int:
	var n: int = s.seats[i].dice
	for l in s.loans:
		if l.fresh or int(l.left) > 1:
			continue
		if l.taker == i:
			n -= 1
		elif l.owner == i:
			n += 1
	return n


func dice_text(n: int) -> String:
	return "1 die" if n == 1 else "%d dice" % n


## The swaps Whisper of Desire refuses this seat now because they would be what takes them to the goal, as [gave, got]
## faces, each pair once. copy: through Jealous Grasp, after scoring. A pair one player's die still allows (an armed Pride's
## Superiority takes 20 off) is not listed: the log would call a swap refused and then show it.
func refused_swaps(seat: int, copy: bool) -> Array:
	var out := []
	var allowed := []
	for pr in Rules.whisper_pairs(s, seat):
		var pair := [s.seats[seat].last_roll[pr[0]], s.seats[pr[1]].last_roll[pr[2]]]
		if not Rules.whisper_crosses(s, seat, pr[1], pair[0], pair[1], copy):
			allowed.append(pair)
		elif not out.has(pair):
			out.append(pair)
	return out.filter(func(q): return not allowed.has(q))


## Refused swaps go in the match log, and come back as a sentence for the screen ("" if there were none).
## total: the seat's points before the roll or the copy.
func _log_refused(seat: int, pairs: Array, total: int) -> String:
	if pairs.is_empty():
		return ""
	# one part a die given, with every die it was refused for: "a 2 for a 6 or 5"
	var by_gave := {}
	for p in pairs:
		if not by_gave.has(p[0]):
			by_gave[p[0]] = []
		by_gave[p[0]].append(str(p[1]))
	var parts := []
	for gave in by_gave:
		parts.append("a %d for a %s" % [gave, " or ".join(by_gave[gave])])
	log.add(s.round_number, who(seat), "Whisper of Desire refused: %s. %s" % ["; ".join(parts), Rules.whisper_cross_text(s.cfg)], 0, total)
	return " Whisper of Desire refused some swaps. %s" % Rules.whisper_cross_text(s.cfg)


func faces_text(faces: Array) -> String:
	return ", ".join(faces.map(func(f): return str(f)))


## What the roll did, in words.
func roll_note(r: Dictionary) -> String:
	var faces := faces_text(r.faces)
	var low := Rules.lows(s.cfg, r.faces)
	var out := ""
	if r.escaped:
		out = "You rolled %s. %s showing 1,\u00a02,\u00a0or\u00a03: you are out of Purgatory, and the roll scores %d." % [faces, dice_text(low).capitalize(), r.scored]
	elif r.purgatory and not Rules.falls(s.cfg, r.faces):
		out = "You rolled %s. No die showing 1,\u00a02,\u00a0or\u00a03: you need one. You stay in Purgatory and score nothing." % faces
	elif r.purgatory and s.seats[s.turn].points >= int(s.cfg.win):
		out = "You rolled %s. %s: Purgatory. You score 0 and your turn ends. You cannot win while in Purgatory." % [faces, fall_words(low, r.faces.size())]
	elif r.purgatory:
		out = "You rolled %s. %s: Purgatory. You score 0 and your turn ends. No buying or abilities until you are out." % [faces, fall_words(low, r.faces.size())]
	else:
		out = "You rolled %s and scored %d." % [faces, r.scored]
	if r.get("glance", 0) > 0:
		out += " Green-Eyed Glance: the last die is the copied %d, not rolled." % r.glance
	if r.get("aura", false):
		out += " Lethargic Aura: your first die was rolled twice and the lower kept."
	if r.get("hubris", "") == "won":
		out += " Hubris: it beat %d, so the score includes %d more." % [r.beat, int(s.cfg.hubris_win_add)]
	elif r.get("hubris", "") == "lost":
		out += " Hubris: it did not beat %d, so the roll scores 0." % r.beat
	if r.get("drip", false):
		out += " Slow Drip: under %d, so %d more." % [int(s.cfg.drip_under), int(s.cfg.drip_gain)]
	return out


## 0.38.0c (audit rows 1 and 15): the hint's line after a roll that did more than score: a Hubris won or failed, a fall
## into Purgatory, a roll that stays there, an escape; "" for a plain roll (the hint then says the next step). The turn
## player is "you" where name_to says so, else named.
func roll_line(r: Dictionary) -> String:
	var t: int = s.turn
	var bits: Array = []
	var stuck: bool = r.get("purgatory", false) and name_to(t, true) == "You"
	if int(r.get("glance", 0)) > 0 and not glance_from.is_empty():
		# Glance's result line went with the roll's tap (_on_roll clears the flash): the roll's line says it, past tense
		var seen: int = int(glance_from[1])
		if int(r.glance) < seen:
			bits.append("%s die copied %s %d as a %d." % [poss_to(t, true), poss_to(int(glance_from[0])), seen, int(r.glance)])
		else:
			bits.append("%s die copied %s %d." % [poss_to(t, true), poss_to(int(glance_from[0])), seen])
	if r.get("hubris", "") == "won":
		bits.append("%s Hubris beat %d: %s." % [poss_to(t, true), int(r.beat), _signed_line(int(s.cfg.hubris_win_add))])
	elif r.get("hubris", "") == "lost":
		bits.append(("%s roll didn’t beat %d." if stuck else "%s roll didn’t beat %d, so with Hubris it scores 0.") % [poss_to(t, true), int(r.beat)])
	if r.get("escaped", false):
		bits.append("%s out of Purgatory." % _is_to(t))
	elif stuck and Rules.owes(s):
		return toll_line()   # the price is what to act on now
	elif r.get("purgatory", false):
		bits.append(PURG_SHORT if stuck and not bits.is_empty() else purg_line(t, not Rules.falls(s.cfg, r.faces)))
	return " ".join(bits)


## "You’re" for the seat name_to calls you, else "Player 3 is".
func _is_to(i: int) -> String:
	return "You’re" if name_to(i, true) == "You" else "%s is" % name_to(i, true)


## The Purgatory line (0.38.0c, audit row 15; it was "All low. Next turn, one 1, 2 or 3 gets you out."): a fall says so,
## a roll that stays in says so, and what gets the player out. A CPU's is the first sentence only.
func purg_line(i: int, still: bool) -> String:
	var head: String = ("%s still in Purgatory." % _is_to(i)) if still else ("%s sent to Purgatory." % (name_to(i, true) + (" were" if name_to(i, true) == "You" else " was")))
	if name_to(i, true) != "You":
		return head
	return head + PURG_NEXT if still else PURG_FELL


## The message bar while the turn player has a fall to pay for (Ben's card "Right as drafted (Recommended)", 2026-12-29, #147).
func toll_line() -> String:
	return "You were sent to Purgatory.\nThe Master takes a die or %d points." % int(s.cfg.fall_loss)


## Who did what to whom, from what Rules.use returned. key: the ability (a copy passes the copied one).
func event_line(r: Dictionary, key := "") -> String:
	if key == "":
		key = r.key
	var me := who(r.by)
	var ab := Sins.ability_name(key)
	var t: String = seat_name(r.target) if r.has("target") else ""
	var out := ""
	match key:
		"spark":
			out = "%s used %s on %s: a %d was rerolled and came up %d." % [me, ab, t, r.was, r.face]
			var change: int = r.change - r.lost
			if change < 0:
				out += " %s lost %d." % [t, -change]
			elif change > 0:
				out += " %s gained %d." % [t, change]
		"strike":
			if r.choice == "die":
				out = "%s used %s on %s, who chose to lend a die %s." % [me, ab, t, loan_words(int(s.cfg.strike_rounds), "their")]
			else:
				out = "%s used %s on %s, who chose to lose points and lost %d." % [me, ab, t, r.paid]
		"deal":
			if r.choice == "die":
				out = "%s used %s on %s, who chose to lend a die %s." % [me, ab, t, loan_words(int(s.cfg.deal_rounds), "their")]
			else:
				out = "%s used %s on %s, who chose to pay %d." % [me, ab, t, r.paid]
		"whisper":
			out = "%s used %s on %s: swapped a %d for their %d." % [me, ab, t, r.gave, r.got]
			if int(r.get("paid", 0)) > 0:
				out += " It cost %d on a Purgatory roll%s." % [int(r.paid), "" if r.get("saved", false) else " and did not save it"]
		"charm":
			out = "%s used %s on %s, who lends a die %s." % [me, ab, t, loan_words(int(s.cfg.charm_rounds), "their")]
		"glance":
			out = "%s used %s. One die in the next roll will be a %d, copied from %s." % [me, ab, r.face, t]
		"grasp":
			out = "%s paid for %s. %s" % [me, ab, event_line(r, r.copied)]
		"hubris":
			out = "%s called %s. If the roll beats %d, it scores %d more. If not, it scores 0." % [me, ab, r.beat, int(s.cfg.hubris_win_add)]
		"superiority":
			out = "%s armed %s: the first player to target them before their next turn loses %d." % [me, ab, int(s.cfg.superiority_loss)]
		"feast":
			out = "%s used %s: a %d left the game for %d points." % [me, ab, r.face, r.gain]
		"bite":
			out = "%s used %s on %s: stole %d." % [me, ab, t, r.stolen]
		"aura":
			out = "%s used %s on %s. On their next turn, they roll one die twice and keep the lower." % [me, ab, t]
		"drip":
			out = "%s copied %s: %d more." % [me, ab, r.gain]
	for p in r.get("superiority", []):
		out += " Superiority: %s lost %d for targeting %s." % [seat_name(r.by), int(s.cfg.superiority_loss), seat_name(p)]
	return out


## The ability whose choices are being asked for: the copied one under Jealous Grasp.
func act_key() -> String:
	return str(act.args.get("key", "grasp")) if act.key == "grasp" else str(act.key)


## The choices so far, as Rules.block and Rules.use take them.
func act_args(more := {}) -> Dictionary:
	var a: Dictionary = act.args.duplicate()
	a.merge(more, true)
	if act.by != s.turn:
		a["by"] = act.by
	return a


# ---- taps

func _on_ready() -> void:
	returned = ""
	turn_start_due = true   # the turn start plays on the page this builds (_turn_start)
	if resume_as_was == s.turn_count:
		# Stage 12j: Continue on a turn already rolled: the page comes up as it was, in its first frame (no turn start,
		# no fade in; the roll is not cast or revealed again, as seen_rolls has no earlier roll to land from: _pop_dice)
		turn_start_due = false
		view_as_was = true
	resume_as_was = -1
	if news.size() > s.turn:
		news[s.turn] = []   # seen: the list starts again from this turn
	view = "turn"
	fresh = false
	_refresh()


## Stage 13d2: how many people play, chosen on setup before the first turn: a new 4-seat table, the people in the first
## seats (their name fields), CPUs in the rest ("Player N · CPU").
func _on_people(n: int) -> void:
	if not fresh or not PEOPLE_CHOICES.has(n):
		return
	seats = 4
	people = n
	new_match()


## The people on setup: the first this many seats (people, at most the table's seats; at least 1).
func setup_people() -> int:
	return clampi(people, 1, seats)


## Stage 13d2: the seats setup gives the CPUs (every seat after the people's), set as the match starts (Deal them out,
## the last person's pick). A CPU's seat takes no typed name (a name left there from a bigger count of people goes).
func _seat_cpus() -> void:
	cpu_seats = []
	for i in range(setup_people(), seats):
		cpu_seats.append(i)
		if i < player_names.size():
			player_names[i] = ""


## The people at the table now (its seats not played by a CPU).
func people_now() -> int:
	return s.seats.filter(func(q): return not q.cpu).size() if s != null else 0


## Stage 13d2: a match with CPU seats, just dealt (setup, Restart, start_cpu_match): it counts as dealt (it saves), the
## CPU player is made, and with one person (or open_now) the first turn opens at once: the pass page is only between
## two people (as _on_pass_turn and continue_match).
func _open_cpu_match(open_now := false) -> void:
	if cpu_seats.is_empty():
		return
	dealt = true
	picking = false
	_ensure_cpu_play()
	if open_now or people_now() < 2:
		_on_ready()


func _on_help(from := "setup") -> void:
	rules_from = from
	rules_i = 0
	rules_page.visible = true
	_raise(rules_page)
	_refresh()


## How to play's Done: back where it was opened (the Menu opens again if it came from there).
func _on_rules_done() -> void:
	rules_page.visible = false
	if rules_from == "menu":
		game_menu.visible = true
		_raise(game_menu)
	_refresh()


## The next or the last card (a tap, a swipe, Next or Back).
func _on_rules_step(d: int) -> void:
	rules_i = clampi(rules_i + d, 0, HOWTO.size() - 1)
	_refresh()


func _on_rules_card_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		rules_press = ev.position
		return
	if rules_press == Vector2.INF:
		return
	var dx: float = ev.position.x - rules_press.x
	rules_press = Vector2.INF
	if dx < -px(40):
		_on_rules_step(1)
	elif dx > px(40):
		_on_rules_step(-1)
	elif rules_i < HOWTO.size() - 1:
		_on_rules_step(1)


# ---- drawing (0.28.0)

## Points to pixels: points of a 390-wide screen (375 at the small level), scaled by this screen's width.
## Layout v2: while the turn screen is drawn (pt_on), points are layout points of this screen (pt_k, _frames).
func px(n: float) -> int:
	if pt_on:
		return int(round(n * pt_k))
	return int(round(n * size.x / float(LEVELS[level].u)))


## A font's pixel size on the turn screen: the nearest pixel to its share of the layout (n x pt_k), so a line wraps
## where it does on every phone, and never under its size in the phone's real points (13, 16; real_k).
## 0.38.0b fault 5: it was n x pt_k rounded up, 1.8% over the layout's share at 16 on the iPhone 17 (3.069 a point),
## so near-full lines wrapped or took the short form there alone. pt_k is real_k or more on every supported phone.
func fpx(n: float) -> int:
	if pt_on:
		return maxi(int(ceil(n * real_k - 0.001)), int(round(n * pt_k)))
	return px(n)


func L() -> Dictionary:
	return LEVELS[level]


func _refresh() -> void:
	_redraw()
	_room_sync()
	_transitions()
	if practice != null and is_instance_valid(practice):
		practice.redrawn()   # Stage 10e: the practice's holes, ring and card follow the page just built
	_tip_check()   # Stage 10e: a tip the first time a thing happens in a real match


## The page on screen is built again at every redraw, at the largest level whose turn screen fits.
func _redraw() -> void:
	btn = {}
	_final_round()
	level = _screen_level()   # the size px() uses where no layout points are on (pt_on off)
	_build_view()   # layout v2: every page has fixed frames in layout points; nothing is fitted after the build
	_seat_card_felt()
	_cards()
	_touch_all()
	_cue_update()


## 0.38.0c, audit row 14 (Ben's card "B: hide dice below (Rec.)", 2026-12-14; 12j's "Fit its words" kept): the seat card
## is only as tall as its words, so its foot can end part way down the felt, and the felt's dice and the rest on it
## showed cut in half under that foot (through the card's dim). While the seat card is up, everything placed on the felt
## is hidden, its felt and metal frame kept, so the felt shows plain below the card; the page is built again when the
## card closes (_notice_close), with them back (Quiet fades them in). The felt is built new at every redraw (_table_v2),
## so nothing here has to be undone.
func _seat_card_felt() -> void:
	if seat_card == null or not seat_card.visible or view != "turn":
		return
	if table_node == null or not is_instance_valid(table_node) or not table_node.is_inside_tree():
		push_error("seat card up with no felt on the turn page")
		return
	for c in table_node.get_children():
		if c is CanvasItem and not (c.has_meta("surface_art") or c.has_meta("felt_frame")):
			c.visible = false


## Stage 10b4, quick win 2 (Ben's card "Shrink and buzz (Rec.)"): every button of the table screen and its cards answers a
## touch as the main menu's tap areas do (_press_wire): a haptic tick on the touch down, and a small shrink to
## Room.PRESS_SCALE until it is let go; under Reduce Motion a fade instead of the shrink; still or headless, the haptic only.
## The main menu's own tap areas keep theirs. Wired once a button (meta "touch"), at every redraw.
func _touch_all() -> void:
	var stack: Array = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == main_menu:
			continue
		if n is BaseButton and not n.has_meta("touch"):
			n.set_meta("touch", true)
			n.button_down.connect(_touch.bind(n, true))
			n.button_up.connect(_touch.bind(n, false))
		for c in n.get_children():
			stack.append(c)


func _touch(b: BaseButton, down: bool) -> void:
	if not is_instance_valid(b):
		return
	if down:
		touch_n += 1
		_feedback("", PRESS_BUZZ_MS)
	if not animate:
		return
	if not b.has_meta("touch_a"):
		b.set_meta("touch_a", b.modulate.a)
	var tw := b.create_tween()
	if reduce_motion:
		var a: float = b.get_meta("touch_a")
		tw.tween_property(b, "modulate:a", a * TOUCH_FADE if down else a, TOUCH_S)
	else:
		b.pivot_offset = b.size / 2.0
		tw.tween_property(b, "scale", Vector2.ONE * (Room.PRESS_SCALE if down else 1.0), TOUCH_S)


## The final round's look: is this seat's portrait gray (every player's but the leader's; two tied leaders both keep color)?
func look_gray(i: int) -> bool:
	return look_on and real_art and str(s.seats[i].sin) != "" and not look_lead.has(i)


func _build_view() -> void:
	moment_now = false
	_ghost_drop(ghost_root)
	var keep: bool = animate and view_root.get_child_count() > 0
	for c in view_root.get_children():
		if keep:
			_ghost_take(c, ghost_root)   # Stage 10d2, Quiet: _transitions fades it out, or drops it on a new view
		else:
			view_root.remove_child(c)
			c.queue_free()
	ghost_view = seen_view
	for o in orphans:
		if is_instance_valid(o) and o.get_parent() == null:
			o.queue_free()
	orphans = []
	btn = {}
	panels = []
	dim_untargeted = false   # set by the turn screen only (_page_turn)
	table_live = ""   # set again by the turn screen's active window (_arch_window), if it moves
	table_live_win = null
	for i in s.seats.size():
		panels.append({})
	v2_on = view == "turn" and s.phase != Rules.OVER   # the turn screen (layout v2, Phase A); every other page is Phase B
	if view == "handover":
		_view_handover()
		# Stage 10a: the pass page is the moment to load the next player's moving window (their Sin's frames, on a
		# thread: SinLive.focus through _table_live_sync), so it moves as their turn screen shows, with no load then. Not
		# for a seat the Master holds (its window does not move: _arch_window). Nothing on this page draws the frames.
		if real_art and s.phase != Rules.OVER and str(s.seats[s.turn].sin) != "" and _held_alpha(s.turn) < 1.0 and not look_gray(s.turn):
			table_live = str(s.seats[s.turn].sin)
	else:
		_page_turn()


# ---- the seats' words

## 0.38.0d (c24): what Tribute paid on this use, for the ledger card's line under its row: " Player 2 gained 10 from
## Tribute. It cost you nothing." ("" for none). Tribute is not taken from the player, so it has no row of its own.
func tribute_words(r: Dictionary) -> String:
	var t: Dictionary = r.get("tribute", {})
	if t.is_empty() or int(t.get("gain", 0)) <= 0:
		return ""
	return " %s gained %d from Tribute. It cost you nothing." % [name_to(int(t.seat), true), int(t.gain)]


## A seat's standing words beside its dice: Armed, Slowed (Lethargic Aura), a die taken, the winner.
func _status(i: int) -> String:
	var p = s.seats[i]
	var bits := []
	if s.winner == i:
		bits.append("Winner")
	if p.armed:
		# Pride's Superiority says its name in full (Stage 10b4, quick win 4: it was cut to "Armed" where it did not fit on
		# one line; the strip's label steps down a size where room is short, _fit_label). 0.38.0d: "Superiority armed"
		# wherever it shows (a Grasp copy of it said "Armed")
		bits.append("Superiority armed")
	if p.lethargic:
		bits.append("Slowed")   # Aura's one word, as on its badge and its result (Ben, Stage 7e B3; it was "Lethargic")
	# 0.38.0d (Ben's card, fix round B): a lender's one tag names where the die went, "Lent to P3" (it was "1 die out",
	# "Lent a die to P3" and "Die taken" on three screens); the taker's row has the die, ringed or in its dashed slot
	var to: Array = []
	for l in s.loans:
		if l.owner == i and not to.has(int(l.taker)):
			to.append(int(l.taker))
	for t in to:
		bits.append(lent_tag(t))
	return " · ".join(bits)


## The lender's tag (0.38.0d): "Lent to P3" ("Lent to you" for the one person at a CPU table).
func lent_tag(taker: int) -> String:
	return "Lent to %s" % tag_to(taker)


## Dice this seat has lent and not had back.
func _lent(i: int) -> int:
	var n := 0
	for l in s.loans:
		if l.owner == i:
			n += 1
	return n


## The seat with the most points; -1 on a tie for the most (no crown on a tie: a tie for the win is a draw, Stage 10b)
## and before anyone scores.
func _leader(shown := false) -> int:
	var best := -1
	var pts: Array = []
	for i in s.seats.size():
		pts.append(_shown_pts(i) if shown else s.seats[i].points)
	# a tie for the lead: no one leads (Ben, 2026-12-07: a tie for the win is a shared draw, and the 7e tie crown, which
	# went to the later seat, goes)
	for i in s.seats.size():
		if best < 0 or pts[i] > pts[best]:
			best = i
	if best < 0 or pts[best] == 0:
		return -1
	for i in s.seats.size():
		if i != best and pts[i] == pts[best]:
			return -1
	return best


## The note under the ledger's Roll row (Stage 8g): what the roll's own number includes, and the roll's notes that are not
## points; "" for none. "incl. Slow Drip +40", "incl. Hubris +80", "Hubris lost", "incl. copied 6", "incl. Whisper +20",
## "Slowed", "Out of Purgatory", joined by " · " where a roll has two (Slowed with Hubris). One ability a turn, so a roll
## has at most one bonus. The match log keeps the full sentences.
func _roll_note(i: int) -> String:
	if i != s.turn or last_r.is_empty() or s.phase == Rules.FATE or s.phase == Rules.SWAP:
		return ""
	var r := last_r
	var bits := []
	# 0.38.0d: whole sentences, for the ledger card under its Roll row (the breakdown line's "(incl. Hubris +80)" is gone)
	if r.get("hubris", "") == "won":
		bits.append("Hubris won, so the roll scores %d more." % int(s.cfg.hubris_win_add))
	elif r.get("hubris", "") == "lost":
		# Stage 10b4, quick win 5: by how much; the words since Stage 10c (Ben, 2026-12-08, card "\"needed to beat 100\" (Rec.)"):
		# the number to beat itself, not the lowest score that beats it
		bits.append("Hubris lost: you needed to beat %d and rolled %d." % [int(r.beat), Rules.score(s.cfg, r.faces)])
	if r.get("glance", 0) > 0:
		bits.append("Glance copied the %d in this roll." % r.glance)
	if r.get("drip", false):
		bits.append("Slow Drip added %d." % int(s.cfg.drip_gain))
	if bits.is_empty() and not shares[i][0].is_empty():
		# Lust's Whisper: "Whisper +20" -> "Whisper added 20."
		var w: String = str(shares[i][0])
		var cut: int = w.rfind(" ")
		var amt: String = w.substr(cut + 1)
		bits.append("%s %s %s." % [w.left(cut), "took" if amt.begins_with("-") or amt.begins_with("−") else "added", amt.trim_prefix("+").trim_prefix("-").trim_prefix("−")])
	if r.get("aura", false):
		bits.append("You were slowed: one die rolled twice and kept the lower.")
	if r.get("escaped", false):
		bits.append("You rolled out of Purgatory.")
	return " · ".join(bits)


## Points this seat still needs to win the final round: the leader's score less theirs, plus 1 (a tie for it is a draw,
## Stage 10b). 0 for the one seat that holds the highest score alone.
func need_to_win(seat: int) -> int:
	var fl := Rules.final_leader(s)
	if fl < 0 or (fl == seat and not Rules.final_tied(s)):
		return 0
	return maxi(0, s.seats[fl].points - s.seats[seat].points + 1)


## A button's one short line from what the rules say: its cost, Free, Used, or when it works.
func _short(key: String, why: String) -> String:
	if why == "":
		if key == "spark":
			return "Free"
		if Sins.tier(key) == 2:
			return "Free" if Rules.free_attack(s, s.turn, key) else "%d points" % Sins.cost(s.cfg, key)
		if key == "hubris":
			return "Beat %d" % Rules.hubris_target(s)
		if key == "glance":
			var gp := Rules.glance_pick(s, s.turn)
			return "Copy a %d" % Rules.glance_face(s, s.turn, s.seats[gp[0]].last_roll[gp[1]]) if not gp.is_empty() else "Free"
		return "Free"
	if why == "Before you roll.":
		return "Before your roll"
	if why == "After your roll.":
		return "After your roll"
	if why == "Before scoring.":
		return "Before scoring"
	if why == "No abilities in Purgatory.":
		return "No abilities in Purgatory"
	if why == "Already used this turn.":
		return "used this turn"
	if why == Rules.ONE_A_TURN:
		return "one ability a turn"
	if why == Rules.NO_SPARK:
		return "No 5 or 6"
	if why == Rules.TWO_RUNNING:
		return "Next turn"
	if why == Rules.asleep_text(s.cfg):
		return "Round %d" % int(s.cfg.abilities_round)
	if why == Rules.whisper_save_text(s.cfg):
		return "Need %d" % int(s.cfg.whisper_save_cost)
	if why == Rules.NO_CHARM_PURGATORY:
		return "In Purgatory"
	if why == Rules.BOUGHT_NO_FEAST:
		return "Not after a buy"   # Stage 11d1c: no die bought on a turn you Feast
	if why == Rules.OWN_TURN_TWO:
		return "Your turn only"
	if why == Rules.cost_text(s.cfg, key):
		return "Need %d" % Sins.cost(s.cfg, key)
	if why == Rules.whisper_cross_text(s.cfg):
		return "To %d" % int(s.cfg.win)
	if why == Rules.NO_HIGHER_DIE or why.begins_with("No die higher than"):
		return "No higher die"
	if why == Rules.NO_COPY:
		return "Nothing to copy"
	if why.begins_with("No die showing 1,\u00a02,\u00a0or\u00a03"):
		return "No low die"
	if why.begins_with("No die showing 4,\u00a05,\u00a0or\u00a06"):
		return "No 4,\u00a05,\u00a0or\u00a06"
	if why == Rules.min_dice_text(s.cfg):
		return "2 dice left"
	if why == Rules.SAME_PLAYER or why == Rules.SAME_COPY:
		return "Not twice in a row"   # 0.38.0c (audit row 16: "the last target twice" misread)
	if why == "Wait for the roll to be scored.":
		return "After scoring"
	if why == "One Tier 1 a turn." or why == "One Tier 2 a turn.":
		return "one ability a turn"
	if why == Rules.cannot_pay_text(s.cfg) or why == Rules.no_deal_text(s.cfg):
		return "Can’t pay"
	if why == "They have not rolled yet.":
		return "No roll yet"
	if why.begins_with("You scored"):
		return "Scored %d+" % int(s.cfg.drip_under)
	if why == "Not used this round.":
		return "Not used"
	if why == "Not your turn.":
		return "Not your turn"
	if why == "Already armed.":
		return "Superiority armed"
	if why == "No one has rolled yet.":
		return "No roll yet"
	if why == "Once a round.":
		return "Once a round"
	return why.trim_suffix(".")   # never a vague "Not now": the rules' own reason


## Buy a die's second line: its price, and the spare dice there are to buy ("50 · 5 left").
func buy_words(left: int) -> String:
	return "%d · %d left" % [int(s.cfg.die_cost), left]


func _view_handover() -> void:
	var p = s.seats[s.turn]
	var lines: Array = news[s.turn].slice(maxi(0, news[s.turn].size() - 3)) if news.size() > s.turn else []
	_page_pass(s.turn, "%s · %d points%s" % [sin_name(s.turn), p.points, " · in Purgatory" if p.purgatory else ""], "ready", "I’m %s" % seat_name(s.turn), _on_ready, lines)
# ---- pass the phone
# ---- the shared pieces (each built once, used everywhere)


## The face _die draws for a rolled die of seat i. #113 (Ben's cards, after the audit): a failed Hubris scores 0, so its
## 4s, 5s and 6s are gray like dice that score nothing (_die's face below -1). In Purgatory the dice have their own look.
func _die_look(i: int, face: int) -> int:
	var p = s.seats[i]
	var failed: bool = p.last_mult == 0 and not p.purgatory and not p.last_roll.is_empty()
	return -2 - face if failed and face > 0 else face


## Die: scoring (bone fill, dark number), non-scoring (outline, muted number), unrolled (face 0: an empty outline),
## bought (face -1: dashed outline, "New next turn", or "New" when small). A face below -1 is a non-scoring look for the
## face -2 - face (a die that cannot make a pair).
func _die(face: int, d: int, label := "NEW") -> Control:
	if pt_on:
		return _die_v2(face, d, label)
	var pc := Panel.new()
	pc.custom_minimum_size = Vector2(d, d)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shown: int = face if face > -2 else -2 - face
	var dulled: bool = face < -1
	var high: bool = shown > int(s.cfg.low_max) and not dulled
	var radius: int = maxi(2, int(d * 0.12))
	if face == -1:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var dash := _Dashed.new()
		dash.color = MUTED
		dash.radius = radius
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(dash)
		var nl := _cinzel_label(label, maxf(9.0, d / float(maxi(px(1), 1)) * 0.22), MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(nl)
		pc.set_meta("face", -1)
		pc.set_meta("ghost", true)
		return pc
	pc.add_theme_stylebox_override("panel", _box(BONE if high else Color(0, 0, 0, 0), Color(0, 0, 0, 0) if high else (LINE if face == 0 else MUTED), 0 if high else maxi(1, px(1.2)), radius, Vector2(0, 0)))
	if face != 0:
		var l := Label.new()
		l.text = str(shown)
		l.add_theme_font_override("font", cinzel_bold)
		l.add_theme_font_size_override("font_size", int(d * 0.55))
		l.add_theme_color_override("font_color", DARK if high else MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(l)
	pc.set_meta("face", shown if not dulled else shown)
	return pc


## What a button says, for the tests and the screen reader: an action button's name and line; else its text.
func words_of(key: String) -> String:
	if not btn.has(key):
		return ""
	var b: Button = btn[key]
	return str(b.get_meta("words", b.text))


## An outlined button: Cancel, Keep playing, Log, Menu.
func _outline_button(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, px(L().btn))
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", px(15))
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _box(Color(0, 0, 0, 0) if st != "pressed" else PANEL, LINE.lightened(0.3), px(1), 8, Vector2(px(10), px(4))))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, BONE)
	b.add_theme_color_override("font_disabled_color", OFF)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## A flat box style: fill, border colour and width, corner radius, content margins (x, y).
func _box(fill: Color, border: Color, width: int, radius: int, margin: Vector2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(px(radius) if radius > 0 else 0)
	sb.content_margin_left = margin.x
	sb.content_margin_right = margin.x
	sb.content_margin_top = margin.y
	sb.content_margin_bottom = margin.y
	sb.anti_aliasing = true
	return sb


func _kit_primary(b: Button, h: float) -> void:
	Kit.button(b, "frame_gold", h)
	_kit_ink(b, GOLD)
	_kit_shine(b)


## The shine on a control wearing the gold frame: the room's own band and timing (ui/room.gd, the band crossing PLAY)
## at the kit's strength (Kit.FRAME_SHINE), held while still, headless or with Reduce Motion on.
func _kit_shine(c: Control) -> void:
	var sh = Kit.shine(c, motion_held(), shine_still)
	sh.band = Room.SHINE_BAND
	sh.cross_s = Room.SHINE_S
	sh.every_s = Room.IDLE_S
	sh.gain = Kit.FRAME_SHINE   # stronger than the main menu's own (Room.SHINE_LIGHT), which stays as it is (0.8: chat's recommendation, approved by Ben on 2026-12-06)


## Is every motion of the kit and the candlelight held: still or headless (animate off), or Reduce Motion on?
func motion_held() -> bool:
	return not animate or reduce_motion


## A button's words in one color in every state but off (muted).
func _kit_ink(b: Button, col: Color) -> void:
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, col)
	b.add_theme_color_override("font_disabled_color", MUTED)


func _cinzel_label(t: String, pts: float, color: Color, bold := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", _tight(cinzel_bold if bold else cinzel, fpx(pts), 0.2, 0.25))
	l.add_theme_font_size_override("font_size", fpx(pts))
	l.add_theme_color_override("font_color", color)
	return l


## The font at this pixel size with part of its line box trimmed (top and bottom, in ems): Cinzel's line is 1.35 em for
## 0.7 em capitals, so a label of it is about twice as tall as its words.
func _tight(base: Font, size_px: int, top: float, bottom: float) -> Font:
	var k := "%d:%d:%s:%s" % [base.get_instance_id(), size_px, top, bottom]   # the trims too: one font at one size may be trimmed two ways (the ledger's rows)
	if not tight_fonts.has(k):
		var f := FontVariation.new()
		f.base_font = base
		if base is FontVariation:
			# a variation of a variation drops the inner one's weight: carry the font file and the weight over
			f.base_font = base.base_font
			f.variation_opentype = base.variation_opentype
		f.spacing_top = -int(round(size_px * top))
		f.spacing_bottom = -int(round(size_px * bottom))
		tight_fonts[k] = f
	return tight_fonts[k]


## A Garamond sentence with emphasis, in BBCode: [b] Garamond bold, [color] a color (the Hubris odds only: Ben's card "Add
## emphasis to Hubris (Rec.)", after 10d's first half; the exception is in docs/layout-v2.md's type rules). Its width,
## layout points, is set where it is made (as _wpt), so its first height is its real one. Its plain words:
## get_parsed_text().
func _rich_text(bb: String, pts: float, color: Color, wpt: float) -> RichTextLabel:
	var l := RichTextLabel.new()
	var fs := fpx(maxf(pts, 16.0))
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("normal_font", _tight(garamond, fs, 0.12, 0.08))
	l.add_theme_font_override("bold_font", _tight(garamond_bold, fs, 0.12, 0.08))
	l.add_theme_font_size_override("normal_font_size", fs)
	l.add_theme_font_size_override("bold_font_size", fs)
	l.add_theme_color_override("default_color", color)
	l.custom_minimum_size.x = px(wpt)
	l.text = "[center]%s[/center]" % bb
	return l


## A Garamond sentence: never under 16 points.
func _garamond_label(t: String, pts: float, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	var fs := fpx(maxf(pts, 16.0) if pts >= 14.0 else pts)
	l.add_theme_font_override("font", _tight(garamond, fs, 0.12, 0.08))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	return l


# ---- building

## An ember effect takes this screen's tuning (Stage 8f's): the match's dice (_ember) and the main menu's (_room_flare).
func _ember_look(e: _Ember) -> void:
	e.embers = EMBER_COUNT
	e.puffs = SMOKE_PUFFS
	e.rise = SMOKE_RISE
	e.flare = FLARE_SIZE
	e.spread = EMBER_SPREAD
	e.ember_r = EMBER_SIZE
	e.glow = FLARE_GLOW
	e.form_part = DIE_FORM_PART
	e.cast_scale = DIE_CAST_SCALE
	e.squash = DIE_SQUASH
	e.rebound = DIE_REBOUND
	e.candle = BOARD_POOL_COL


## The flare a die forms in, in the Master's palm on Play (Ben's card "Match the match's flare (Recommended)"): the match's
## own, for a die side points across. The room places it and sets its t from its clock (ui/room.gd, flares).
func _room_flare(side: float) -> Control:
	var e := _Ember.new()
	_ember_look(e)
	e.seed = 1 + room.flares.size()   # each die's embers its own
	var r: Array = e.reach(side)
	e.core = Rect2(r[0], r[1], side, side)
	e.size = Vector2(side + r[0] + r[2], side + r[1] + r[3])
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return e


## The room stopped the conjure or the throw before its end (Reduce Motion switched on, or the menu left another way):
## touches are let through again, and Play, if the menu is still there, starts over.
func _on_throw_cut() -> void:
	if menu_block != null and is_instance_valid(menu_block):
		menu_block.queue_free()
		menu_block = null
		play_then = ""


func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var th := Theme.new()
	th.default_font = garamond
	th.default_font_size = SIZE_TEXT
	th.set_color("font_color", "Label", TEXT)
	theme = th
	var bg := ColorRect.new()
	bg.color = BG
	add_child(_bleed(bg))
	var top := MARGIN_TOP   # inside the safe area: _apply_safe insets the whole screen
	var bottom := MARGIN_BOTTOM
	page_top = top
	page_bottom = bottom
	view_root = Control.new()
	view_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view_root)
	ghost_root = CanvasGroup.new()   # Stage 10d2, Quiet: see _ghost_take
	ghost_root.name = "Ghost"
	add_child(ghost_root)

	# the cards: empty overlays, filled at each redraw in layout points (layout v2 Phase B, _cards)
	howto = _overlay(BG)
	add_child(howto)
	sin_card = _reading_overlay(BG)
	add_child(sin_card)
	log_card = _reading_overlay(BG)
	add_child(log_card)
	pick_card = _overlay(BG)
	add_child(pick_card)
	# the main menu: the room (ui/room.gd) reaching the screen's edges, and over it the title and buttons, in the safe area
	main_menu = Control.new()
	main_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(main_menu)
	room = Room.new()
	room.name = "room"
	room.active = false
	room.flare_maker = _room_flare   # before it is in the tree: it is built there
	main_menu.add_child(_bleed(room))
	room.pushed.connect(_play_now)
	room.cut.connect(_on_throw_cut)
	room.applied.connect(_menu_look)
	room.cue.connect(_on_room_cue)
	main_menu.visible = false
	game_menu = _overlay(Color(0, 0, 0, 0.62))
	add_child(game_menu)
	game_menu.visible = false
	# Stage 12i: the Settings sheet, over the main menu dimmed at SETTINGS_DIM (its dim takes every tap outside the sheet)
	settings_card = _overlay(Color(0, 0, 0, SETTINGS_DIM))
	add_child(settings_card)
	settings_card.visible = false
	confirm_card = _overlay(Color(0.03, 0.02, 0.04, 0.9))
	add_child(confirm_card)
	confirm_card.visible = false
	notes_card = _overlay(Color(0.03, 0.02, 0.04, 0.9))
	add_child(notes_card)
	notes_card.visible = false
	rules_page = _overlay(BG)
	add_child(rules_page)
	rules_page.visible = false
	# Stage 10d: the seat card and the ledger card, over the dimmed turn screen (as the Menu), their panel on the felt
	seat_card = _reading_overlay(Color(0, 0, 0, 0.62))
	add_child(seat_card)
	seat_card.visible = false
	ledger_card = _reading_overlay(Color(0, 0, 0, 0.62))
	add_child(ledger_card)
	ledger_card.visible = false

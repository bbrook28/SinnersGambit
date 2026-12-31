## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the layout v2 turn screen from _plates_fit on: the plates, the strips and the seat words.
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> even_page -> turn_board; ui/table_screen.gd is the last link. ui/table/even_page.gd extends this file.
extends "res://ui/table/moment_play.gd"



## Do all the plates have room for PLAYER n beside the score (and the leader's crown)?
func _plates_fit() -> bool:
	var fs13 := fpx(13)
	for i in s.seats.size():
		var need: float = cinzel_bold.get_string_size(seat_name(i).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs13).x + cinzel_bold.get_string_size(str(s.seats[i].points), HORIZONTAL_ALIGNMENT_LEFT, -1, fs13).x + px(3) + 2.0 * px(PLATE_RIM) + px(4) + px(14)
		if need > lay.cols[i].plate.size.x * pt_k:
			return false
	return true
func _plate_v2(i: int) -> Control:
	var p = s.seats[i]
	var leader := _leader(true) == i
	var purg: bool = _shown_purg(i)
	# 0.38.0d (D27): the leader's silver rim sat inside the active seat's turn rim (two frames) and took its seat color
	# from the name; on the active seat the leader keeps the crown alone, in the seat's one rim
	var rimmed: bool = leader and i != active_seat
	var pc := PanelContainer.new()
	# 0.38.0b: the seat's tag always shows whole. Where the plate is short (the leader's crown beside a four-digit score:
	# 3 to 4 pt on the four phones, 7.6 on the SE), its spacing closes first, never its letters: the name's gap to the
	# score, the crown's gap to the name, then the words' inset from the rim, each only as far as needed (_plate_spacing)
	var wide: bool = plate_long
	var tag_words: String = seat_name(i).to_upper() if wide else seat_tag(i)
	var sp: Array = _plate_spacing(i, leader, tag_words)   # [name to score, crown to name, inset], pixels
	var side: float = sp[2]
	pc.set_meta("plate_step", 0 if sp[0] == px(PLATE_WIDE[0]) else (2 if sp[2] <= px(PLATE_TIGHT[2]) else 1))   # 0 widest, 1 between, 2 tightest or past it (tests' messages)
	if rimmed:
		Kit.panel(pc, "inset_wood", Vector2(side, 0), LEADER, 1.0, Color.WHITE, Kit.SLIM_PLATE * pt_k)   # the kit: wood in a thin rim of the leader's silver
	elif purg:
		pc.add_theme_stylebox_override("panel", Kit.fill("inset_danger", Color.WHITE, Vector2(side, 0)))   # the kit: red wood
		pc.set_meta("piece", "inset_danger")
	else:
		# a plain plate is words only: no box. Stage 7e A4 tried the quietest piece (inset_wood, no rim) here and stopped:
		# it takes the 4-player table over the 26-box limit (Purgatory 27, Spark armed out of turn 27, nine dice 29)
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, Vector2(side, 0)))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Stage 11d2 (Ben's card "Plates: each name and score centered under its window, 8 pt apart"): the name (with the
	# leader's crown 3 before it) and the score are one group, centered under the window, PLATE_GAP apart
	var nr := HBoxContainer.new()
	nr.add_theme_constant_override("separation", sp[0])
	nr.alignment = BoxContainer.ALIGNMENT_CENTER
	nr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(nr)
	var who := HBoxContainer.new()
	who.add_theme_constant_override("separation", sp[1])
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nr.add_child(who)
	if leader:
		var cr := _Crown.new()
		cr.color = LEADER
		cr.custom_minimum_size = Vector2(px(11), px(8))
		cr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		who.add_child(cr)
	var nm := _cinzel_label(tag_words, 13, Kit.SEATS_ON_RED[i] if purg and not rimmed else SEAT_COLORS[i], true)   # the leader's too (#112, Ben's card "Player's color (Recommended)"); 0.38.0e item 11: lighter on the red plate, which a rimmed one is not
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.clip_text = true
	# what the plate leaves the name: its width less the margins, the gap, the score and the crown. A tag that does not
	# fit there even at 13 and the closest step shows as many of its letters as fit (2, then 1), so it is never cut
	# (Ben, 2026-11-29); since 0.38.0b no phone reaches that with a seat number (P2), and it logs an error if one does
	var room_px: float = _plate_room(i, leader, sp)
	if not _fit_name(nm, 13, room_px) and not wide:
		var tg := seat_tag(i)
		for n in [2, 1]:
			nm.text = tg.left(n)
			if _fit_name(nm, 13, room_px):
				break
		if tg == "P%d" % (i + 1):   # the seat number: whole on every phone since 0.38.0b (a three-letter name may still shorten on the SE)
			push_error("the plate of seat %d: ‘%s’ does not fit beside %s (%.0f of %.0f px); shown as ‘%s’" % [i + 1, tg, str(_shown_pts(i)), _cinzel_w(tg, 13), room_px, nm.text])
	nm.custom_minimum_size.x = minf(ceilf(_cinzel_w(nm.text, 13)) + 1.0, room_px)   # its own width (centered with the score), at most the room
	who.add_child(nm)
	var pts := _cinzel_label(str(_shown_pts(i)), 13, LEADER if rimmed else BONE, true)
	pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nr.add_child(pts)
	pc.set_meta("points", pts)
	pc.set_meta("leader", leader)
	return pc


## 0.38.0e fix round step 7 (Ben's cards "Gaps use all room (Rec.)" and "Build it, rewrite rule (Recommended)"; until
## then a plate jumped whole steps, 8 then 5 then 4 pt, and a leader's "P2 1040" kept about 8 px unused): a plate's
## spacing in pixels, [name to score, crown to name, inset]. The widest where its tag fits whole; else each closes only by
## the pixels still short, name to score first, then the crown's gap (the leader's), then the inset (2 px a pixel of
## inset), never under PLATE_TIGHT. Only a tag still short there closes on, in the same order, to PLATE_LAST (#117).
## Guards: fix038f_test test_crown_plate_gaps, plate_name_test; a tag still short at the last is shortened and logged by
## _plate_v2.
func _plate_spacing(i: int, leader: bool, words: String) -> Array:
	var sp: Array = [px(PLATE_WIDE[0]), px(PLATE_WIDE[1]), px(float(PLATE_WIDE[2]) if leader else minf(5.0, PLATE_WIDE[2]))]
	var short: int = int(ceil(_cinzel_w(words, 13) - _plate_room(i, leader, sp)))
	for step in [PLATE_TIGHT, PLATE_LAST]:
		for k in [0, 1, 2]:
			if short <= 0:
				return sp
			if k == 1 and not leader:
				continue   # a plain plate has no crown
			var per: int = 2 if k == 2 else 1   # an inset pixel is taken on both sides
			var take: int = mini(int(ceil(float(short) / per)), sp[k] - px(step[k]))
			if take > 0:
				sp[k] -= take
				short -= take * per
	return sp


## The pixels a plate's name has at spacing sp (pixels, as _plate_spacing gives): the plate less its insets, the gap, the
## score and the crown.
func _plate_room(i: int, leader: bool, sp: Array) -> float:
	return lay.cols[i].plate.size.x * pt_k - 2.0 * sp[2] - sp[0] - _cinzel_w(str(_shown_pts(i)), 13) - (px(11) + sp[1] if leader else 0) - 2.0


## How far a seat's strip may widen on each side, points: its column's spare width, then half the gap to the next
## column less half of TAG_APART_PT (every seat's tag may grow, so each takes half the gap). With the table between the
## players (#106) the next column is across it: the column's own width alone. lone: a tag only one seat can wear at a
## time (a Spark's result, #113) takes the gap up to TAG_APART_PT from the next column's own width. A neighbor's tag that has grown too
## ("Lent to P4" on the folded Duo held sideways) leaves a little less: 3.6 pt measured, no overlap.
func _strip_grow_room(i: int, lone := false) -> float:
	var c: Dictionary = lay.cols[i]
	var spare: float = (c.column.size.x - c.strip.size.x) / 2.0
	if lay.cols.size() < 2 or lay.around:
		return spare
	var gap: float = lay.cols[1].column.position.x - lay.cols[0].column.end.x
	return spare + maxf(0.0, (gap - TAG_APART_PT) / (1.0 if lone else 2.0))


## The ink of one line of text above and below its baseline, pixels (x up, y down), from its glyphs' own drawn boxes
## (the text server's glyph size and offset at this size; not the font's ascent, which is the same for "In" and "Pg").
func _ink_v(t: String, f: Font, fs: int) -> Vector2:
	var ts := TextServerManager.get_primary_interface()
	var tl := TextLine.new()
	tl.add_string(t, f, fs)
	var ink := Vector2.ZERO
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var gs: Vector2 = ts.font_get_glyph_size(g.font_rid, Vector2i(fs, 0), g.index)
		var go: Vector2 = ts.font_get_glyph_offset(g.font_rid, Vector2i(fs, 0), g.index)
		if gs.y > 0.0:
			ink.x = maxf(ink.x, -go.y)
			ink.y = maxf(ink.y, go.y + gs.y)
	return ink


## 0.38.0e items 2, 3 and 7: a tag's words (one line, or two hand-broken lines) set in a tag hpt points tall, its ink
## centered in it; two lines are pulled together only as far as their ink needs to keep TAG_ROOM_PT inside rim_pt
## (never spread). A label centers its line boxes, so a descender on the last line sat the ink low ('In / Purgatory'
## ran 0.6 pt past its rim): the shift is made by moving the font's trims (_tight, base font and its trims in ems) from
## top to bottom, so each line keeps its height. The ink is the glyphs' own (_ink_v).
func _center_tag_ink(l: Label, hpt: float, base: Font, top_em: float, bot_em: float, rim_pt: float) -> void:
	var parts: PackedStringArray = l.text.split("\n")
	if parts.size() > 2:
		return
	var fs: int = l.get_theme_font_size("font_size")
	var trim_t: int = int(round(fs * top_em))
	var trim_b: int = int(round(fs * bot_em))
	var a: Vector2 = _ink_v(parts[0], base, fs)
	var b: Vector2 = _ink_v(parts[-1], base, fs)
	var line_h: float = base.get_ascent(fs) + base.get_descent(fs) - trim_t - trim_b
	var hpx: float = hpt * pt_k
	var avail: float = hpx - 2.0 * (rim_pt + TAG_ROOM_PT) * pt_k
	var two: bool = parts.size() == 2
	var ls: int = mini(0, int(floor(avail - (a.x + line_h + b.y)))) if two else 0
	var ink_h: float = (a.x + line_h + ls + b.y) if two else (a.x + a.y)
	if ink_h > avail + 0.5:
		push_error("the tag ‘%s’: its ink needs %.1f px, %.1f px inside the rim and its room" % [l.text.replace("\n", " / "), ink_h, avail])
	var block: float = (2.0 * line_h + ls) if two else line_h
	var base1: float = (hpx - block) / 2.0 + base.get_ascent(fs) - trim_t   # the first line's baseline from the label's top
	var d: int = int(round((base1 - a.x) - (hpx - ink_h) / 2.0))   # pixels the ink moves up
	if ls != 0:
		l.add_theme_constant_override("line_spacing", ls)
	if d != 0:
		l.add_theme_font_override("font", _tight(base, fs, float(trim_t + d) / fs, float(trim_b - d) / fs))


## What seat i's row shows now: {spark: its Spark of Rage button, armed: that button is Cancel, words, col, frame (none: a = 0),
## status (a framed tag), ribbon ("Your turn", under the plate), turn (who plays and nothing else: under the plate too)}. In
## one place: the page makes room for the row by it (_row_shows), and _strip draws it. While the dice are in the air
## (holding) it shows nothing they decide: no Spark button yet, and the Purgatory of before the roll (_shown_purg).
## While a player is picked it says nothing on a screen too low for the player card and a tag's row (Ben's card "Hide the tag
## (Recommended)", 2026-12-30); the words are back after.
func _strip_says(i: int, info: Dictionary, focus: int) -> Dictionary:
	var p = s.seats[i]
	if felt_target:
		info = {}   # Stage 10d: what firing does is on the target card; the strip keeps the seat's status
	var purg: bool = _shown_purg(i)
	var says := {"spark": false, "armed": false, "words": "", "col": BONE, "frame": Color(0, 0, 0, 0), "status": false, "ribbon": "", "turn": false}
	var other_armed: bool = not act.is_empty() and not (act.key == "spark" and act.by == i)
	if p.sin == "wrath" and not p.cpu and i != s.turn and not info.get("choose", false) and not other_armed and not holding:   # Stage 13b: a CPU Wrath does not Spark out of turn (Stage 13c)
		says.armed = not act.is_empty() and act.key == "spark" and act.by == i
		if says.armed or Rules.block(s, "spark", {"by": i}) == "":
			says.spark = true
			return says
	if info.has("badge") and str(info.badge) != "" and not (cpu_turn() and not person_acting()):   # what a pick brings is for the person choosing (#117, Ben's card "Hide them (Recommended)")
		says.words = str(info.badge)
		says.frame = TARGETABLE
	elif info.has("why"):
		says.words = str(info.why)
		says.col = MUTED
	elif info.get("choose", false):
		# Stage 13b: the one human is "you". 0.38.0b fault 12: "P2 is choosing" (87 to 88 pt in Garamond 16) broke into
		# two lines in the 84 pt strip on every phone; "P2 chooses" (67) and "You choose" (69) take one. The choice card's
		# label keeps "Player 2 is choosing" / "You are choosing" (the test notes quote it)
		says.words = "You choose" if i == lone_human() else ("%s chooses" if cpu_pick == "" else "%s chose") % seat_tag(i)
		says.col = SEAT_COLORS[i]
		says.status = true   # 0.38.0e item 13 (Ben's card "Framed tag like 'Your turn' (Recommended)"): the framed status tag
	elif flash.has(i) and (i != focus or hit_by != focus):
		# 0.38.0c (audit row 6): the turn player's own strip shows what another player did to them (a Spark out of turn:
		# "−20 points"), as any other seat's does
		says.words = str(flash[i])
		says.col = DANGER if is_loss(says.words) else BONE
		says.status = true   # 0.38.0c (audit row 13): a result on a seat ("−50", "Swapped", "Lent to P3") wears the one seat tag
		if i == focus and practice == null and not p.cpu:
			says.ribbon = "Your turn"   # 0.38.0d (c42, c44): another's Spark on your turn leaves your ribbon
	else:
		says.words = _status(i)
		says.status = says.words != "" and s.winner != i and not purg
		if s.winner == i:
			says.col = GOLD
		elif i == focus:
			var turn_words := "Your turn"
			if practice != null:
				turn_words = practice.turn_words(i)   # Stage 10e: a rival's turn says "Sloth" (Stage 13c: the Sin's name alone)
			elif p.cpu:
				turn_words = cpu_words(i)   # Stage 13b: a CPU's turn has no "Your turn" ribbon; its strip says who plays
			says.col = SEAT_COLORS[i]
			if turn_words == "Your turn":
				# Stage 12g (Ben's card after 12e, "'Your turn', Garamond 16 (Rec.)"): the words are the ribbon under the
				# seat's panel (_ribbon). 0.38.0c (audit row 19): the ribbon stays when the seat has a status ("Superiority
				# armed" took its place, and the ribbon went); the status keeps its tag in the strip under it
				says.ribbon = turn_words
				if purg and says.words == "":
					says.words = "In Purgatory"   # 0.38.0d (D32, b22, b23): the ribbon says whose turn, the strip why
					says.col = Kit.DANGER_ON_WOOD
					says.status = true   # 0.38.0e item 2 (Ben's card "Framed tag in red (Recommended)"): a second tag under the ribbon
			elif says.words == "":
				says.words = turn_words
				says.turn = true   # who plays, and nothing else: _strip_rect places it
		elif purg:
			says.words = "In Purgatory" if says.words == "" else "In Purgatory · " + says.words
			says.col = Kit.DANGER_ON_WOOD
			says.status = true   # 0.38.0e item 2: red words in a red rim, as the Purgatory plate
	if felt_target and says.words != "" and not says.turn and not _tag_beside_pick():
		says.words = ""
		says.status = false
	return says


## Does what a row says (_strip_says) take a place of its own under the portraits? Not who plays (it is under the plate), and
## not the Cancel hidden while the target card has its own.
func _row_shows(says: Dictionary) -> bool:
	return (says.spark and not (says.armed and felt_target)) or (says.words != "" and not says.turn)


func _strip(i: int, info: Dictionary, focus: int) -> Control:
	var says := _strip_says(i, info, focus)
	var sz: Vector2 = lay.cols[i].strip.size
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if says.spark:
		var armed_here: bool = says.armed
		box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		Kit.button(b, "pill_pewter", sz.y * pt_k)   # pewter when idle as when armed: gold is only for the one thing to press now
		# Stage 10d (Ben's card "All of it (Rec.)"): the die it would Spark named on the button ("Spark P1's 6"), on two
		# lines where one does not fit; a tap Sparks it at once, with a warm glow round the button
		var named: int = -1 if armed_here else spark_named(i)
		# 0.38.0c (audit row 13): the idle button says whose Spark it is ("P3 Spark"; "Your Spark" for the one person at
		# a CPU table, as tag_to says "you"); it sits under that seat's plate, on another player's turn
		var said := "Cancel" if armed_here else ("Your Spark" if tag_to(i) == "you" else "%s Spark" % seat_tag(i))
		var shown := said if _cinzel_w(said, 13) <= px(sz.x - 16.0) else said.replace(" Spark", "\nSpark")
		if named >= 0:
			# Stage 13d2 (Ben's card after 13d, "Spark the 6 (Recommended)"): "Spark the 6" (or the 5); the Sin's name did
			# not fit at the 13 pt floor ("Gluttony's 6" ran past the pill's rim on both phones). On a CPU's turn the
			# beat's hint names the Sin (beat_hint); the die is the one ringed on the table (spark_ring)
			said = "Spark the %d" % s.seats[named].last_roll[_spark_die(named)]
			shown = said if _cinzel_w(said, 13) <= px(sz.x - 16.0) else said.replace("Spark ", "Spark\n")
		var bl := _cinzel_label(shown, 13, BONE, true)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bl.set_anchors_preset(Control.PRESET_FULL_RECT)
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bl)
		if named >= 0:
			var glow := _Ring.new()
			glow.col = SPARK_EMBER
			glow.radius = 100000
			glow.k = pt_k
			glow.pulse = 0.6
			glow.set_anchors_preset(Control.PRESET_FULL_RECT)
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glow.set_meta("spark_button_glow", true)
			b.add_child(glow)
			b.pressed.connect(_on_spark_named.bind(i, named))
		else:
			b.pressed.connect(_on_ability.bind("spark", i))
		b.set_meta("key", "spark_out")
		b.set_meta("words", said)
		btn["spark_out"] = b
		if armed_here and felt_target:
			# Stage 12f: Cancel is on the target card. Stage 12h (chat's call after 12f-1): the strip's Cancel is hidden
			# while that card is up (12f drew it dimmed under the card: two Cancels); the strip is built again when the
			# card closes, and the button is back
			b.disabled = true
			b.visible = false
			box.visible = false   # nothing in it: the page keeps no room for it (_row_shows)
		elif armed_here:
			btn["back"] = b
		box.add_child(b)
		return box
	var frame: Color = says.frame
	var words: String = says.words
	var col: Color = says.col
	var status: bool = says.status   # 0.38.0b fault 8: the seat's status (Superiority armed, Slowed, 1 die out), framed
	if says.ribbon != "":
		box.set_meta("ribbon", says.ribbon)
	if says.turn:
		box.set_meta("turn_words", true)   # _strip_rect places it
	# the kit: what firing would do on wood in a rim of the targetable color; a seat's status (0.38.0b fault 8: "Slowed"
	# and "Superiority armed" floated as plain words under the plate) on the same wood in a rim of its words' color, as
	# the "Your turn" ribbon (since 0.38.0e "In Purgatory" in red and "P2 chooses" in the seat's color too); every other
	# strip is words only
	var room_pt: float = sz.x - 8.0
	if status and words != "" and frame.a == 0:
		frame = DANGER if col == Kit.DANGER_ON_WOOD else col   # 0.38.0e item 2: a red rim, as the Purgatory plate
	if frame.a > 0:
		Kit.panel(box, "inset_wood", Vector2(px(STRIP_RIM), 0), frame, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)
		room_pt = sz.x - 2.0 * (TAG_RIM_PT + TAG_ROOM_PT)   # 0.38.0e item 7: the words' room inside the rim, 4 pt clear
		# 0.38.0e item 7 ("tags grow wider where needed"): words that miss one line of Garamond 16 by no more than the
		# column's spare width allow take one line, the tag widened evenly into it (the caller places it by meta
		# grow_pt); else they wrap inside the tag as before (item 2: "it wraps to two inside the tag")
		var need: float = garamond.get_string_size(words.left(1).to_upper() + words.substr(1), HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x / pt_k
		var grow: float = (need - room_pt) / 2.0 + 0.1
		if words != "" and not words.contains("\n") and need > room_pt and grow <= _strip_grow_room(i, words.ends_with(" points") or words == SPARK_SAME):
			box.set_meta("grow_pt", grow)
			room_pt += 2.0 * grow
		if status:
			box.set_meta("status_box", true)
	else:
		# words only: the whole strip's width, no margin (Stage 7e, audit 3.5: "In Purgatory" broke into two lines)
		box.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 10, Vector2.ZERO))
		room_pt = sz.x
	if words != "":
		words = words.left(1).to_upper() + words.substr(1)
		var plain: bool = (frame == TARGETABLE and act_key() == "bite") or words.begins_with("Lent to ")   # 0.38.0d (B2)
		var l := _fit_label(words, room_pt, col, frame.a > 0, plain, sz.y)
		l.set_meta("badge_text", true)
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
			# words that wrap need a width of their own inside a container (Godot's Label): with none they are measured one
			# letter a line, and the tag built again after a roll stayed that tall, 232 pt, down onto the board (Ben,
			# 2026-12-31: "The circled box shouldn't touch the frame below it"). Guard: spacing_lock_test
			l.custom_minimum_size.x = floorf(room_pt * pt_k)
		box.add_child(l)
		box.set_meta("label", l)
		box.set_meta("badge", words)
		if frame == TARGETABLE:
			box.set_meta("badge_box", true)
	box.set_meta("strip", true)
	return box


## Short words in a strip: Garamond 16 on one line. In a framed strip, words that take two lines are Cinzel Bold 13,
## broken where the two lines come out most even (Stage 7e, audit 3.6: two lines of 16 sat 4 to 5 px from the rim, and
## "Pay 50 or a die" left "die" alone); if no break fits, Garamond 16 on two lines as before. Words that would take three
## lines of 16: Cinzel Bold 13. An unframed strip's short words within a point of its width stay on one line.
func _fit_label(words: String, wpt: float, col: Color, framed := false, plain := false, hpt := 0.0) -> Label:
	var l: Label
	if plain and framed and not words.contains("\n") and _lines_of(words, wpt, 16.0) > 1 and _balanced_g(words, wpt) != words:
		# 0.38.0d (Ben's card, fix round B, "Plain style everywhere"): Bite's preview and the lender's tag keep the plain
		# seat-tag style on two lines, Garamond 16 broken where the lines come out most even ("You +30, / P2 −30" at
		# 4 players, as one line of it reads at 3)
		l = _garamond_label(_balanced_g(words, wpt), 16, col)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # broken by hand, each line measured to fit
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return l
	var one: float = garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
	if _lines_of(words, wpt, 16.0) == 1:
		l = _garamond_label(words, 16, col)
	elif not framed and not words.contains(" · ") and one <= px(wpt + 1.0):
		l = _garamond_label(words, 16, col)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # a few tenths over at most: kept whole, in the gap beside the strip
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return l
	elif framed and not words.contains("\n") and _balanced(words, 13.0, wpt) != words:   # words broken by their maker stay so
		l = _cinzel_label(_balanced(words, 13.0, wpt), 13, col, true)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # broken by hand, each line measured to fit
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return l
	elif _lines_of(words, wpt, 16.0) > 2:
		l = _cinzel_label(words, 13, col, true)
	elif not words.contains("\n") and _balanced_g(words, wpt) != words:
		# two lines of 16 broken where they come out most even, so no word is left alone ("Lent a die / to P3", Stage
		# 10b4: it wrapped as "Lent a die to / P3")
		l = _garamond_label(_balanced_g(words, wpt), 16, col)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # broken by hand, each line measured to fit
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if framed and hpt > 0.0:
			# 0.38.0e items 2 and 7: two lines of 16 inside a 44 pt tag ran into the 4 pt room ('Superiority / armed',
			# c35; 'In / Purgatory', b20 to b23, its descender 0.6 pt past the rim): the lines are pulled together and
			# their ink centered, from the glyphs' own ink (_ink_v)
			_center_tag_ink(l, hpt, garamond, 0.12, 0.08, TAG_RIM_PT)   # _garamond_label's trims
		return l
	else:
		l = _garamond_label(words, 16, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return l


## The words broken into two lines of Cinzel Bold at this size where the longer line is shortest, when both lines fit
## the width (points); else as they are (the label wraps them).
func _balanced(words: String, pts: float, wpt: float) -> String:
	var parts := words.split(" ")
	var best := words
	var best_w := INF
	for k in range(1, parts.size()):
		var a := " ".join(parts.slice(0, k))
		var b := " ".join(parts.slice(k))
		var w: float = maxf(_cinzel_w(a, pts), _cinzel_w(b, pts))
		if w <= px(wpt) and w < best_w:
			best_w = w
			best = a + "\n" + b
	return best


## As _balanced, in EB Garamond 16: the two-line break where the longer line is shortest, when both lines fit the width
## (points), the first line the longer where such a break fits ("Lent a die / to P3", not "Lent a / die to P3"); else
## the words as they are.
func _balanced_g(words: String, wpt: float) -> String:
	var parts := words.split(" ")
	var best := words
	var best_w := INF
	var best_top := false
	for k in range(1, parts.size()):
		var a := " ".join(parts.slice(0, k))
		var b := " ".join(parts.slice(k))
		var wa: float = garamond.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
		var wb: float = garamond.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x
		var w: float = maxf(wa, wb)
		var top: bool = wa >= wb
		if w <= px(wpt) and ((top and not best_top) or (top == best_top and w < best_w)):
			best_top = top
			best_w = w
			best = a + "\n" + b
	return best


## Lines these words take at this width (points) in Garamond at this size, wrapped word by word (explicit breaks kept).
func _lines_of(words: String, wpt: float, size_pt: float) -> int:
	var fs := fpx(size_pt)
	var n := 0
	for para in words.split("\n"):
		var line := ""
		n += 1
		for wd in para.split(" "):
			var t: String = wd if line == "" else line + " " + wd
			if garamond.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > px(wpt) and line != "":
				n += 1
				line = wd
			else:
				line = t
	return n


## The table (v2): one surface (TableSurface) with the active player's name and Sin, the score, the line under it, the
## pot, and their dice along the bottom.
func _table_v2(i: int) -> Control:
	var p = s.seats[i]
	var t := Panel.new()
	t.name = "TableSurface"
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_stylebox_override("panel", _box(TABLE_FILL, TABLE_RIM, px(2), 18, Vector2.ZERO))
	t.set_meta("surface", true)
	_felt(t)   # the felt and its wood rim replace the placeholder fill (Stage 6)
	# Stage 10b4 dimmed the felt (and with it the score and the ledger) while an ability with targets was armed; since
	# Stage 10c (Ben's card "Dim targets only (Rec.)") it stays lit
	table_node = t
	master_rise = null
	var mk := _master_kind(i)
	if mk != "":
		master_rise = _master_node(mk)   # put on the table right after the score bar (_put_master, below)
	# no name line since Stage 11d2 (the lit window and the strip's "Your turn" say whose turn it is)
	# Stage 12g: the score bar (_score_bar): DICE LEFT, THIS TURN (the turn's total change after the roll, Stage 11a's "The
	# turn's total change (Rec.)"; before it, POINTS and the player's points) and TOTAL with its › (it opens the ledger
	# card). In Purgatory THIS TURN is 0 and the total is red, with no › (nothing changes a player's points after a roll in
	# Purgatory, so there is no ledger); before the roll TOTAL shows a dash.
	# 0.38.0c (audit row 4): one meaning per column. THIS TURN is the turn's change (0 before the roll), TOTAL is the
	# player's banked score at every phase (before the roll too: it was POINTS in the middle and a dash under TOTAL)
	var big := "0"
	var line := str(p.points)
	var rolled := false
	if s.phase == Rules.FATE or s.phase == Rules.SWAP:
		pass
	elif p.purgatory:
		big = _sgn(_toll_paid()) if i == s.turn else "0"   # 0 but for the points the Master took in Danse Macabre
		line = str(p.points)
		rolled = true
	else:
		big = _sgn(p.points - roll_before)
		line = str(p.points)
		rolled = true
	var with_total: bool = rolled and not p.purgatory
	var tappable: bool = with_total and i == s.turn and act.is_empty() and not felt_target
	var score: Label = _score_bar(t, big, line, rolled, p.purgatory, tappable)
	# Stage 8b (Ben's card "Fade the header while he's up (Rec.)"): the big number and the total fade as he rises and come
	# back as he sinks (_MasterRise.hides follows his rise), and since #77 (Ben's card "Fade it out (Recommended)") so does
	# the number's label THIS TURN, which his crown half covers. Under Reduce Motion too (Ben's card "Fade header, keep glow
	# (Rec.)": it is a fade, not a move); still and headless he is not on the table at all. POT, TOTAL and PURGATORY do not
	# fade. Right after the bar and before PURGATORY: he is over the bar's words and PURGATORY is over him.
	if master_rise != null:
		_put_master(master_rise)
		master_rise.hides = [score, score_bar.get_meta("turn_label")] + _total_words()
		master_rise.pose()
	if with_total and i == s.turn:
		# a change after the roll (Feast, a die bought, an ability's cost or gain) counts from what was shown to the new
		# total change, as it happens (Stage 11a); the roll's own count is _count_score's (the turn's first showing here)
		var now_big: int = p.points - roll_before
		if not pops_now.is_empty():
			# 0.38.0d: the changes pop where they happened and fly in, one after another (_pops_play)
			score.text = _sgn(big_seen)
			_pops_play(score, big_seen)
		elif big_turn == s.turn_count and big_seen != now_big and animate:
			_count_change(score, big_seen, now_big)
		big_turn = s.turn_count
		big_seen = now_big
	if tappable:
		# the tap area: TOTAL's whole section, 44 or more each way (Ben's card in 11d2: "opened by a tap on the number or
		# total (it must look tappable)"; Stage 12g: the total's section with its ›)
		var tb := Button.new()
		tb.focus_mode = Control.FOCUS_NONE
		_flat(tb)
		tb.pressed.connect(_on_ledger_open)
		tb.set_meta("key", "ledger_open")
		tb.set_meta("words", "This turn, line by line")
		btn["ledger_open"] = tb
		_stand(t, "ledger", tb, func(): return Rect2(lay.t_total.position, lay.t_total.size.max(Vector2(44.0, 44.0))))
	banner = null
	if p.purgatory and s.phase == Rules.END:
		banner = _cinzel_label("PURGATORY", 40, DANGER, true)
		banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Kit.gilt(banner, true)   # engraved in red
		if purg_full():
			# #119: he, his veil and PURGATORY over the whole screen. The word goes back to where it stands once the dice are
			# down and the page has made room for it
			var then: Dictionary = _page_with("purg")
			var home := _purg_word_rect(then)
			home.position += (then.table as Rect2).position
			_purg_stage(home)
		else:
			_stand(t, "word", banner, func(): return _purg_word_rect(lay))
	# the dice: 1 to 5 at the table's size, left to right from the same place; 6 or more in the same row, smaller
	var faces: Array = []
	var empty := 0
	# dice that arrive next turn (lent by a Strike, a Deal or Charm this turn): dashed slots, labelled;
	# before the roll, a die held from another player and not yet rolled waits in one too (Ben, Stage 7e B2)
	var incoming: Array = []
	if s.phase == Rules.FATE:
		empty = p.dice - (1 if p.glance > 0 else 0)
		if p.glance > 0:
			faces = [p.glance]
		elif i == s.turn and not act.is_empty() and act.by == s.turn and act_key() == "glance":
			# 0.38.0c (audit row 5): Glance armed: the die it will copy is in the tray already (the line says from whom)
			var gp := Rules.glance_pick(s, s.turn)
			if not gp.is_empty() and empty > 0:
				faces = [Rules.glance_face(s, s.turn, s.seats[gp[0]].last_roll[gp[1]])]
				empty -= 1
		for l in s.loans:
			if l.taker == i and not l.get("rolled", false) and empty > 0:
				incoming.append(l.owner)
				empty -= 1
	else:
		faces = p.last_roll
	if s.phase != Rules.FATE:
		var n_in: int = maxi(0, p.dice - faces.size() - p.bought)
		var fresh_loans: Array = s.loans.filter(func(l): return l.taker == i and l.fresh)
		for l in fresh_loans.slice(maxi(0, fresh_loans.size() - n_in)):
			incoming.append(l.owner)
		for ar in arrivals:
			if ar.seat == i and incoming.size() < n_in:
				incoming.append(ar.from)
		if incoming.size() < n_in:
			# every die added after the roll is bought, lent (FROM Pn) or taken (FROM Pn); the old unlabeled NEXT TURN slot
			# was reached by no legal move and is gone (Ben, after Stage 8b: "Delete as dead"), so this is a bug if it shows
			push_error("the table: seat %d holds %d dice after its roll with no label (%d rolled, %d bought, %d arriving)" % [i, n_in - incoming.size(), faces.size(), p.bought, incoming.size()])
	var count: int = faces.size() + empty + p.bought + incoming.size()
	var room: float = lay.t_dice.size.x
	var gpt := 8.0
	var dpt: float = lay.die
	# 0.38.0b: a labeled slot (NEW, FROM Pn) is as wide as its words need with SLOT_PAD each side (_slot_form), so the
	# row is sized with those widths, not count dice
	if count > 5:
		gpt = 6.0
		dpt = minf(dpt, floorf((room - (count - 1) * gpt) / float(count)))
	# 0.38.0b (Ben's card after fault 4): the dice keep the row's size and the words give way. FROM over Pn only where
	# it fits at the die's height or less and the row still fits; else the slot says just Pn (or YOU). The gaps give
	# way first (to SLOT_GAP_MIN); the dice only where a word is wider than a die (YOU or NEW at nine places)
	var long_words: Array = incoming.map(func(o): return "FROM\n%s" % tag_to(o).to_upper())
	var news: Array = []
	for k in p.bought:
		news.append("NEW")
	var long_ok: bool = true
	for w in long_words:
		long_ok = long_ok and _slot_form(w, dpt).y <= dpt
	long_ok = long_ok and _row_pt(count, dpt, SLOT_GAP_MIN, news + long_words) <= room + 0.01
	var from_words: Array = long_words if long_ok else incoming.map(func(o): return tag_to(o).to_upper())
	var slot_words: Array = news + from_words
	while not slot_words.is_empty() and gpt > SLOT_GAP_MIN and _row_pt(count, dpt, gpt, slot_words) > room + 0.01:
		gpt -= 1.0
	while dpt > 12.0 and _row_pt(count, dpt, gpt, slot_words) > room + 0.01:
		dpt -= 1.0
	if _row_pt(count, dpt, gpt, slot_words) > room + 0.01:
		push_error("the table: %d dice of %.0f pt do not fit the felt’s %.1f (_frames sizes the die so five fit)" % [count, dpt, room])
	var d: int = px(dpt)
	var flow := HBoxContainer.new()
	flow.add_theme_constant_override("separation", px(gpt))
	flow.alignment = BoxContainer.ALIGNMENT_CENTER   # Stage 12g: centered across the felt (Ben's card after the board mockup)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.set_meta("dice_row", true)
	# a row of smaller dice (six or more) keeps the row's foot, so its dice stay on the figure from the felt's bottom
	# 0.38.0b: a labeled slot taller than the dice (FROM over Pn in a row of eight or more places) raises the row's top;
	# its foot stays, and every place stands on it (SHRINK_END below)
	var row_h: float = dpt
	for sw in slot_words:
		row_h = maxf(row_h, _slot_form(sw, dpt).y)
	_stand(t, "dice", flow, func() -> Rect2:
		var r: Rect2 = lay.t_dice
		if lay.roomy:
			return Rect2(r.position + Vector2(0, r.size.y - row_h), Vector2(r.size.x, row_h))
		if row_h > dpt:
			return Rect2(r.position + Vector2(0, r.size.y / 2.0 + dpt / 2.0 - row_h), Vector2(r.size.x, row_h))
		return r)
	var mine: Array = []
	for l in s.loans:
		if l.taker == i and l.get("rolled", false):
			mine.append(l)   # ringed and tagged: only a die that is in a roll made with it
	for k in incoming.size():
		for l in mine:
			if l.fresh and l.owner == incoming[k]:
				mine.erase(l)   # taken this turn: it waits in a dashed slot, not on a rolled die
				break
	var shown_dice := []
	var gone_at := -1
	var gone_face := 0
	for fl in flies:
		if fl.get("from", "") == "gone" and animate:   # the place it leaves stays open while it burns (fades, with Reduce Motion on), then closes (_move)
			gone_at = int(fl.index)
			gone_face = int(fl.get("face", 0))
	# Feast armed (or a Grasp copy of it): the die it will give up is marked before Confirm, with the points it gains
	var feast_j: int = _feast_die(i) if not act.is_empty() and act.by == i and act_key() == "feast" and s.phase != Rules.FATE else -1
	# Stage 10d: the die Wrath's Spark names on another's turn is ringed in the ember color
	var spark_j := -1
	for w in s.seats.size():
		if spark_named(w) == i:
			spark_j = _spark_die(i)
	var fi := 0
	for f in faces:
		if fi == gone_at:
			# Feast: the place of the die given up stays open while it burns away, then closes (the others do not jump).
			# Until its burn starts (_move, on the next frame, once the row is laid out) the place still shows the die's
			# face, so it does not blink out for a frame (Stage 8f)
			var hole := Control.new()
			hole.custom_minimum_size = Vector2(d, d)
			hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hole.set_meta("gone", true)
			if gone_face >= 1 and gone_face <= 6:
				var ghost := _Face.new()
				ghost.face = gone_face
				ghost.dim = gone_face <= int(s.cfg.low_max)
				ghost.set_anchors_preset(Control.PRESET_FULL_RECT)
				ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
				hole.add_child(ghost)
			flow.add_child(hole)
		fi += 1
		var dd := _die(_die_look(i, f), d)
		if dd.has_meta("pips") and dd.get_meta("pips") is _Face:
			var art: _Face = dd.get_meta("pips")   # the die's shadow on the felt (Stage 8; the table's dice only)
			art.shadow = SHADOW_ALPHA
			art.shadow_drop = SHADOW_DROP
			art.shadow_soft = SHADOW_SOFT
		if p.purgatory and s.phase != Rules.FATE and f <= int(s.cfg.low_max):
			_carve(dd, 1.0)   # his carved die (Stage 8b); the fall's sequence turns it from the player's (_purgatory_sequence)
			_ring(dd, PURG_EDGE, px(2))
		elif last_r.get("escaped", false) and f <= int(s.cfg.low_max):
			_ring(dd, BONE, px(2), true)
			if master_rise != null and master_rise.get_meta("kind", "") == "free":
				_carve(dd, 1.0)   # it lands as his, and turns back with the release (_master_free)
		if fi - 1 == feast_j:
			_feast_tag(dd)
		if fi - 1 == spark_j:
			_ring(dd, SPARK_EMBER, px(2), true)
			dd.set_meta("spark_ring", true)
		shown_dice.append(dd)
		flow.add_child(dd)
	for k in empty:
		var dd := _die(0, d)
		shown_dice.append(dd)
		flow.add_child(dd)
	# the borrowed dice are the last ones rolled (or waiting)
	for k in mine.size():
		var idx: int = shown_dice.size() - mine.size() + k
		if idx >= 0 and idx < shown_dice.size():
			_loan_tag(shown_dice[idx], mine[k])
	for k in p.bought:
		var bd := _die(-1, d)
		bd.set_meta("bought", true)   # a bought die's slot: the first open one after the dice (where the buy flies to)
		flow.add_child(bd)
	for k in incoming.size():
		var o: int = incoming[k]
		var dd := _die(-1, d, from_words[k])   # FROM YOU: the person's die on a CPU's row (Stage 13b); just YOU when crowded
		dd.set_meta("arriving", o)
		flow.add_child(dd)
	for dd in flow.get_children():
		dd.size_flags_vertical = Control.SIZE_SHRINK_CENTER if row_h <= dpt else Control.SIZE_SHRINK_END
	if gone_at >= faces.size() and gone_at >= 0:
		var gap2 := Control.new()
		gap2.custom_minimum_size = Vector2(d, d)
		gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap2.set_meta("gone", true)
		if gone_face >= 1 and gone_face <= 6:
			var ghost2 := _Face.new()   # its face until the burn starts, as above
			ghost2.face = gone_face
			ghost2.dim = gone_face <= int(s.cfg.low_max)
			ghost2.set_anchors_preset(Control.PRESET_FULL_RECT)
			ghost2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gap2.add_child(ghost2)
		flow.add_child(gap2)
		flow.move_child(gap2, faces.size())
	if gone_at >= 0:
		# Stage 8e: while Feast's die flies, the row's spacing is its own children (a gap between each two), so the open
		# place and one gap beside it can shrink to nothing together (_fly) and the row closes with no step at the end.
		# A BoxContainer puts its separation between every two shown children, even one of no width, which left a step.
		flow.add_theme_constant_override("separation", 0)
		var kids: Array = flow.get_children()
		var hole_k: int = kids.find(kids.filter(func(c): return c.has_meta("gone"))[0])
		for k in range(kids.size() - 1, 0, -1):
			var gp := Control.new()
			gp.custom_minimum_size = Vector2(px(gpt), 0)
			gp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gp.set_meta("row_gap", true)
			if k == hole_k + 1 or (hole_k == kids.size() - 1 and k == hole_k):
				gp.set_meta("gone_gap", true)   # the gap after the open place (before it, when it is last) closes with it
			flow.add_child(gp)
			flow.move_child(gp, k)
	score_label = score
	tray = flow
	panels[i].roll = flow
	panels[i].node = t
	panels[i].active = true
	panels[i].table = t
	later.append(_pop_dice.bind(i, faces if s.phase != Rules.FATE else [], flow))
	return t


## PURGATORY's row on the board (its points): its capitals, by their ink from the outlines (Stage 11d3: _purg_cap_ink), in the
## middle of the place between the score bar and the dice.
func _purg_word_rect(f: Dictionary) -> Rect2:
	var r: Rect2 = f.t_band
	var cap_ink: Array = _purg_cap_ink()
	return Rect2(Vector2(r.position.x, (f.t_item as Rect2).get_center().y - float(cap_ink[1]) / 2.0 - float(cap_ink[0])), r.size)


## Stage 12g: the score bar on the felt (lay.t_bar, _bar_frames), built as the 12e mockup drew it: inset_wood in a muted
## rim, three sections with a hairline between them, in each its label (Cinzel Bold BAR_LABEL_PT, label ink) and its
## value centered across the section by their ink (_center_ink). Sets score_label (THIS TURN's number), text and
## total_box (the total and its ›, which the reveal fades in at its punch), pot_chip (POT's section: a die forms in or
## burns away from the pot there, under its words) and pot_label (POT's number). Returns the number.
func _score_bar(t: Control, big: String, line: String, rolled: bool, purg: bool, tappable: bool) -> Label:
	var b0: Vector2 = (lay.t_bar as Rect2).position
	var bar := Panel.new()
	bar.name = "ScoreBar"
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(bar, "inset_wood", Vector2.ZERO, Color(Kit.MUTED, 0.8), pt_k, Color.WHITE, Kit.SLIM_STRIP * pt_k)
	bar.set_meta("score_bar", true)
	_stand(t, "bar", bar, func(): return lay.t_bar)
	score_bar = bar
	var bh: float = (lay.t_bar as Rect2).size.y
	for x in [(lay.t_mid_sec as Rect2).position.x, (lay.t_total as Rect2).position.x]:
		var rule := ColorRect.new()   # the hairline between two sections
		rule.color = Color(Kit.MUTED, 0.45)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule.set_meta("bar_rule", true)
		_put(bar, rule, Rect2(Vector2(x - b0.x, 10.0), Vector2(maxf(1.0, pt_k * 0.5) / pt_k, bh - 20.0)))
	var label_y: float = float(lay.t_label_y) - b0.y
	var sections := [[lay.t_pot, DICE_LEFT], [lay.t_mid_sec, "THIS TURN"], [lay.t_total, "TOTAL"]]
	var hosts: Array = []
	for sec in sections:
		var r: Rect2 = sec[0]
		var host := Control.new()   # the section: its words are its children
		host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(bar, host, Rect2(r.position - b0, r.size))
		var lab := _cinzel_label(sec[1], BAR_LABEL_PT, Kit.ink("label"), true)
		lab.set_meta("bar_label", sec[1])
		_bar_text(host, lab, Rect2(0.0, label_y, r.size.x, BAR_LABEL_H))
		if sec[1] == "THIS TURN":
			bar.set_meta("turn_label", lab)   # it fades with its number while the Master is up (_table_v2)
		hosts.append(host)
	var vy: float = (lay.t_score as Rect2).position.y - b0.y
	var vh: float = (lay.t_score as Rect2).size.y
	# POT
	var pot: Control = hosts[0]
	pot.name = "pot"
	pot.set_meta("key", "pot")
	pot_label = _cinzel_label(str(s.supply), BAR_SIDE_PT, Kit.ink("plate"), true)
	pot_label.set_meta("pot_value", true)
	_bar_text(pot, pot_label, Rect2(0.0, vy, lay.t_pot.size.x, vh))
	pot_chip = pot
	# THIS TURN: the number
	var mid: Control = hosts[1]
	var mw: float = (lay.t_mid_sec as Rect2).size.x
	var score := _cinzel_label(big, float(lay.score_pt), Kit.ink("score"), true)   # warm bone at every phase (docs/layout-v2.md "Type rules"; 0 before the roll)
	score.set_meta("score", true)
	_bar_text(mid, score, Rect2(0.0, vy, mw, vh))
	if cinzel_bold.get_string_size(big, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(lay.score_pt)).x > px(mw) + 0.5:
		push_error("the table: the score ‘%s’ is wider than its %.0f pt section" % [big, mw])
	# TOTAL: the total centered, its › to its right in the room left over (after the roll)
	var tot: Control = hosts[2]
	var tv := Control.new()   # the total's value row: the total and its ›
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.set_meta("total_value", true)
	_put(tot, tv, Rect2(0.0, vy, lay.t_total.size.x, vh))
	# 0.38.0c (audit rows 4 and 15): the banked score at every phase, never red (red is for a loss; Purgatory loses nothing)
	text = _cinzel_label(line, BAR_SIDE_PT, Kit.ink("plate"), true)
	text.set_meta("from_line", true)
	_bar_text(tv, text, Rect2(0.0, 0.0, lay.t_total.size.x, vh))
	total_box = tv
	total_arrow = null
	if rolled and not purg:
		var arrow := _cinzel_label(TOTAL_TAP.strip_edges(), BAR_SIDE_PT, MUTED, true)
		arrow.set_meta("total_arrow", true)
		total_arrow = arrow
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var span: Vector3 = _ink_span(text.get_theme_font("font"), text.text, fpx(BAR_SIDE_PT))
		var aspan: Vector3 = _ink_span(arrow.get_theme_font("font"), arrow.text, fpx(BAR_SIDE_PT))
		var ink_right: float = (px(lay.t_total.size.x) + (span.y - span.x)) / 2.0   # the total's ink is centered: its right edge
		# the › centered in the room from the total's ink to BAR_ARROW_GAP short of the section's right edge
		var room_mid: float = (ink_right + px(lay.t_total.size.x - BAR_ARROW_GAP)) / 2.0
		var ax: float = room_mid - (aspan.x + aspan.y) / 2.0   # the label's left, so its ink's middle is there
		_put(tv, arrow, Rect2(Vector2(ax / pt_k, 0.0), Vector2(aspan.z / pt_k + 1.0, vh)))
		arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if ax + aspan.x < ink_right + px(BAR_ARROW_GAP) - 0.5:
			push_error("the table: the total ‘%s’ and its › are wider than TOTAL’s %.0f pt section" % [text.text, lay.t_total.size.x])
		if not tappable:
			arrow.modulate.a = Kit.OFF   # an ability armed or a card up: the › is off (the ledger takes no tap meanwhile)
	return score


## The total's own words in the score bar (the total and its ›): what fades with the big number while the Master or a
## moment's words are up (their self_modulate: a container's would not reach them).
func _total_words() -> Array:
	return [text, total_arrow].filter(func(n): return n != null and is_instance_valid(n))


## A label in a bar section's row: centered across it by its ink (_center_ink), and in its row's height.
func _bar_text(host: Control, l: Label, r: Rect2) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(host, l, r)
	_center_ink(l)


## A centered label's ink centered in its box: Godot centers the line's advance, so a glyph's side bearings put the ink
## off center by half their difference; the label is moved by that much (from its text now; a number that counts keeps
## its final text's offset, the digits' bearings being alike). Stage 12g (Ben: "just needed centered text").
func _center_ink(l: Label) -> void:
	var sp: Vector3 = _ink_span(l.get_theme_font("font"), l.text, l.get_theme_font_size("font_size"))
	if sp.z <= 0.0:
		return
	var off: float = sp.z / 2.0 - _drawn_mid(l.get_theme_font("font"), l.text, l.get_theme_font_size("font_size"))   # the advance's middle less the ink's middle
	# #125: Godot draws a centered line whole pixels in, rounded down (label.cpp), and each control at a whole pixel of its
	# parent (control.cpp, snap_controls_to_pixels, the default): nested as deep as the total is, up to 2 pixels off
	off += (l.size.x - sp.z) / 2.0 - float(int(l.size.x - sp.z) / 2)
	var over: Node = l.get_parent()
	while over is Control:
		off += over.position.x - roundf(over.position.x)
		over = over.get_parent()
	l.position.x += off
	l.set_meta("ink_off", off)


## The middle of a text as it is drawn, pixels from the pen's start: each glyph is drawn as whole pixels, up to a pixel
## wider than its outline (#125). From the glyphs' own pictures, which have the same clear edge on every side.
func _drawn_mid(font: Font, txt: String, size_px: int) -> float:
	var tl := TextLine.new()
	tl.add_string(txt, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var x0 := INF
	var x1 := -INF
	var pen := 0.0
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var at := Vector2i(g.font_size, 0)
		var wide: float = ts.font_get_glyph_size(g.font_rid, at, g.index).x
		if wide > 0.0:   # not a space
			var left: float = pen + float(g.offset.x) + ts.font_get_glyph_offset(g.font_rid, at, g.index).x
			x0 = minf(x0, left)
			x1 = maxf(x1, left + wide)
		pen += float(g.advance) * int(g.repeat)
	return (x0 + x1) / 2.0 if x0 < x1 else pen / 2.0


## A one-line text's ink down its line, pixels: x the ink's top from the line's top (the label draws its baseline the
## font's ascent below the line's top), y its height. Vector2.ZERO if the font gives no outlines. As _text_ink.
func _ink_rows(font: Font, size_px: int, txt: String) -> Vector2:
	if txt == "" or font == null:
		return Vector2.ZERO
	var tl := TextLine.new()
	tl.add_string(txt, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var y0 := INF
	var y1 := -INF
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		for q in c.get("points", PackedVector3Array()):
			y0 = minf(y0, q.y)
			y1 = maxf(y1, q.y)
	if y0 == INF:
		push_error("the table: no outlines for ‘%s’; its ink is taken as its line" % txt)
		return Vector2(0.0, font.get_height(size_px))
	return Vector2(font.get_ascent(size_px) + y0, y1 - y0)


## A text's ink across its line, pixels from the pen's start: x its left, y its right, z the line's advance (Vector3.ZERO
## if the font gives no outlines). From the glyphs' outlines, as _ink_left.
func _ink_span(font: Font, txt: String, size_px: int) -> Vector3:
	if txt == "" or font == null:
		return Vector3.ZERO
	var tl := TextLine.new()
	tl.add_string(txt, font, size_px)
	var ts := TextServerManager.get_primary_interface()
	var x0 := INF
	var x1 := -INF
	var pen := 0.0
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		var ox: float = pen + float(g.get("offset", Vector2.ZERO).x)
		for q in c.get("points", PackedVector3Array()):
			x0 = minf(x0, ox + q.x)
			x1 = maxf(x1, ox + q.x)
		pen += float(g.get("advance", 0.0)) * int(g.get("repeat", 1))
	if x0 == INF:
		push_error("the table: no outlines for ‘%s’; it is centered by its box" % txt)
		return Vector3.ZERO
	return Vector3(x0, x1, pen)
func _slot_form(label: String, dpt: float) -> Vector2:
	var w := 0.0
	for ln in label.split("\n"):
		w = maxf(w, _cinzel_w(ln, 13) / pt_k)
	var pad: float = SLOT_PAD if "\n" in label else SLOT_PAD_ONE
	return Vector2(maxf(dpt, ceilf(w + 2.0 * pad)), maxf(dpt, ceilf(_slot_lines_h(label) + 2.0 * SLOT_PAD_Y)))


## The height in points of a slot's words at 13 (as _cinzel_label draws them, line height trimmed).
func _slot_lines_h(words: String) -> float:
	var l := _cinzel_label(words, 13, MUTED, true)
	add_child(l)   # measured in the tree, as it is drawn (out of it the trimmed font's line height is not applied)
	var hgt: float = l.get_minimum_size().y / pt_k
	remove_child(l)
	l.free()
	return hgt


## A felt row's width in points: count places of dpt, gpt apart, the labeled slots (slot_words) as wide as _slot_form.
func _row_pt(count: int, dpt: float, gpt: float, slot_words: Array) -> float:
	var w: float = count * dpt + maxi(0, count - 1) * gpt
	for sw in slot_words:
		w += _slot_form(sw, dpt).x - dpt
	return w


func _die_v2(face: int, d: int, label: String) -> Control:
	var pc := Panel.new()
	pc.custom_minimum_size = Vector2(d, d)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var radius: float = 4.0 if d < px(30) else 10.0
	if face == -1 and label != "":
		# 0.38.0b: the words fit inside the dashed box with SLOT_PAD clear each side: the box widens where they need it
		# (the 0.38.0 recheck: FROM P2 and FROM YOU at 13, the type's floor, ran into the box's sides)
		# counted in pixels (a seat's tag at nine places is 24.8 points of a 25-point die: no pixel to spare)
		var ink := 0.0
		for ln in label.split("\n"):
			ink = maxf(ink, _cinzel_w(ln, 13))
		var pad: float = SLOT_PAD if "\n" in label else SLOT_PAD_ONE
		pc.custom_minimum_size = Vector2(maxf(d, ceilf(ink + 2.0 * pad * pt_k)), maxf(d, ceilf((_slot_lines_h(label) + 2.0 * SLOT_PAD_Y) * pt_k)))
	pc.size = pc.custom_minimum_size
	if face == -1:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var arriving: bool = label != "NEW"   # FROM Pn, or just Pn / YOU in a crowded row
		var dash := _Dashed.new()
		dash.color = MUTED   # FROM Pn is orange only until its die forms (_move; Ben, Stage 7e A4)
		dash.radius = px(radius)
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(dash)
		var nl := _cinzel_label(label, 13, MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(nl)
		pc.set_meta("face", -1)
		pc.set_meta("ghost", true)
		if arriving:
			pc.set_meta("arrive_marks", [dash, nl])
		return pc
	var shown: int = face if face > -2 else -2 - face
	var high: bool = shown > int(s.cfg.low_max) and face > 0
	if face == 0:
		# unrolled: an empty outline (the hollow look)
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), LINE2, maxi(1, px(1.5)), radius, Vector2.ZERO))
	else:
		# the painted face (Stage 8): its own ivory, silver edge and rim. The panel stays a see-through box with no
		# outline, so a ring (Purgatory, a borrowed die, the escape) is the die's own outline, drawn over the face
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, radius, Vector2.ZERO))
		var art := _Face.new()
		art.face = shown
		art.dim = not high   # a 1, 2 or 3 scores nothing: the face darkened and grayed (_Face.DIM_LIGHT, DIM_GRAY)
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.show_behind_parent = true
		pc.add_child(art)
		pc.set_meta("pips", art)
	pc.set_meta("face", shown)
	return pc


## The tokens (v2): the Sin's two abilities and Buy a die, in one row, name and cost only. Armed: a gold outline
## (Armed), or the gold Confirm; Cancel takes Buy a die's place. Off: dimmed. Returns whether any ability can be used.
func _tokens() -> bool:
	var p = s.seats[s.turn]
	var any := false
	var mine: bool = not act.is_empty() and act.by == s.turn
	var slots: Array = []
	if Sins.INFO.has(p.sin) and _asleep_plate(s.turn):
		slots.append(_awake_plate(s.turn))
	elif Sins.INFO.has(p.sin):
		for tk in ["t1", "t2"]:
			var key: String = Sins.INFO[p.sin][tk].key
			var name: String = Sins.ability_name(key)
			var short: String = SHORT.get(key, name)
			if Sins.PASSIVE.has(key):
				if p.purgatory:
					# neither pays in Purgatory (game/rules.gd: tribute_seat, settle): the token says so in place of "Always on"
					slots.append(_token(key, short, PASSIVE_OFF.replace(" in ", " in\n"), "passive", Callable(), name + " · " + PASSIVE_OFF, "%s pays nothing while you’re in Purgatory." % name))
					continue
				if _sleeps(key) and not Rules.awake(s):
					# Stage 11d1: round 1 is roll and buy only; Slow Drip sleeps with the rest (Tribute counts from round 1)
					var asleep := _short(key, Rules.asleep_text(s.cfg))
					slots.append(_token(key, short, asleep, "passive", Callable(), name + " · " + asleep, "%s: %s" % [name, Rules.asleep_text(s.cfg)]))
					continue
				var out := _row_out(key)
				slots.append(_token(key, short, "Always on", "passive", Callable(), name + " · " + out.left(1).to_upper() + out.substr(1), "%s: %s." % [name, out.trim_prefix("Always on: ")]))
				continue
			if mine and act.key == key:
				# one cancel rule (Ben, 2026-11-29): a second tap on any armed token backs out, as Cancel does; Feast,
				# Superiority and a Grasp copy of Feast or Slow Drip confirm on the bottom button (_confirm_primary)
				slots.append(_token(key, short, "Armed", "armed", _on_ability.bind(key, s.turn), name + " · Armed", _armed_hint()))
				any = true
				continue
			var why := Rules.block(s, key)
			var reason := ""
			var detail := ""
			if not act.is_empty():
				why = "armed"
				reason = _armed_reason()
				detail = reason + "."
			elif why != "":
				reason = _short(key, why)
				detail = why
			else:
				var o2 := _row_out(key)
				detail = o2.left(1).to_upper() + o2.substr(1) + "."
			var words := name + " · " + (reason.left(1).to_upper() + reason.substr(1) if why != "" else _row_out(key).left(1).to_upper() + _row_out(key).substr(1))
			# in Purgatory a token that cannot be used says so, not its cost (Stage 11a, carried from 10d3: it read "Feast
			# FREE", switched off; "Purgatory" since 11h, PURG_SUB); Glance, which works there (Rules.PURGATORY_OK), keeps its line, also when another
			# reason blocks it (no one has rolled, used this turn): Purgatory is not why
			# 0.38.0d (d24): a used ability's token says Used (a free Bite went back to "20 points" once used)
			var sub: String = "Used" if p.used.has(key) else _cost_words(key)
			var tok := _token(key, short, sub, "off" if why != "" else "on", _on_ability.bind(key, s.turn), words, "%s: %s" % [name, detail])
			slots.append(tok)
			_cost_change(key, tok)
			any = any or why == ""
	if mine and not card_up:
		slots.append(_token("back", "Cancel", "", "cancel", _on_back, "Cancel", "Cancel: nothing is used."))
	else:
		var off := Rules.max_buy(s) == 0 or not act.is_empty()
		var line := "−%d, %s next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)]
		var detail := ""
		if not act.is_empty():
			line = _armed_reason()
		elif p.purgatory:
			line = "No buying in Purgatory"
		elif s.phase == Rules.FATE or s.phase == Rules.SWAP:
			line = "After your roll"
		elif Rules.fed_this_turn(s, s.turn):
			line = "Not on a Feast turn"   # Stage 11d1c (Ben's card "Both (Rec.)"): no die bought on a turn you Feast
		elif p.bought >= int(s.cfg.buys_a_turn):
			line = "Bought this turn"
		elif s.supply < 1:
			line = "No dice left"
		elif p.points < int(s.cfg.die_cost):
			line = "Need %d" % int(s.cfg.die_cost)
		detail = "Buy a die: %s." % (line if off else "%d points, and you roll %s from your next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)])
		if act.is_empty() and Rules.fed_this_turn(s, s.turn):
			detail = "Buy a die: " + Rules.FED_NO_BUY
		slots.append(_token("buy", "Buy a die", _cost_words("buy"), "off" if off else "on", _on_buy, "Buy a die · " + line, detail))
		any = any or not off
	for b in slots:
		token_row.add_child(b)
		if (lay.land or lay.zoom < 1.0) and b.has_meta("lettering"):
			# #80: sideways, and in a narrow iPad window, the row is narrower than the widest word needs ("Superiority"): a token is never narrower than
			# its words on the wood, and its neighbors give the room (measured on the page: before that a label's width is not
			# the drawn one)
			b.custom_minimum_size.x = ceilf(b.get_meta("lettering").get_combined_minimum_size().x + 2.0 * token_wood(b))
	return any


## A token's rim at each end, viewport units: its words stay between (tests/fit_check.gd reads it too). A pill's ends are
## half circles, so its rim comes in further at the name's capitals, above the middle, than at the middle.
const TOKEN_CAPS_UP := 12.0   # the name's capitals' top over the token's middle, points (two lines of 13)
func token_wood(b: Control) -> float:
	var piece := str(b.get_meta("piece", "pill_pewter"))
	var tall: float = lay.tokens.size.y * pt_k
	var rim: float = Kit.wood(piece, tall)
	if piece == "inset_wood":
		return rim
	var r: float = tall / 2.0 - rim   # the wood's own half circle
	var up: float = minf(TOKEN_CAPS_UP * pt_k, r)
	return rim + r - sqrt(r * r - up * up)


## Round 1 (Stage 11d2; Ben's card "Round 1: B, one plate across both ability slots ("Wrath awakens in round 2"), with
## the two hint lines as mocked", build/main_screen/stage11c/mockups/lock_*.png): while abilities sleep, the Sin's two
## ability slots are one plate, unless one of its two is live (Greed's Tribute counts from round 1: its tokens stay as
## they are; a question for Ben in build/main_screen/handoff_stage_11d2.md).
func _asleep_plate(i: int) -> bool:
	if Rules.awake(s) or not Sins.INFO.has(s.seats[i].sin):
		return false
	for tk in ["t1", "t2"]:
		if not _sleeps(str(Sins.INFO[s.seats[i].sin][tk].key)):
			return false
	return true


## The round-1 plate: the kit's rimless wood (not a button, as an "Always on" token), "WRATH AWAKENS" in gold label ink
## over "IN ROUND 2" warm muted, Cinzel Bold 13, as wide as the two slots it takes and the gap between them.
func _awake_plate(i: int) -> Button:
	var round_n := int(s.cfg.abilities_round)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# two slots and their gap against one slot (Buy a die): the row is three slots px(8) apart, in the row's own pixels
	var gap: float = px(8)
	var one: float = (lay.tokens.size.x * pt_k - 2.0 * gap) / 3.0
	b.size_flags_stretch_ratio = (2.0 * one + gap) / one
	b.custom_minimum_size = Vector2(0, lay.tokens.size.y * pt_k)
	Kit.button(b, "inset_wood", lay.tokens.size.y * pt_k, null, false, true)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var name := sin_name(i)
	for pair in [["%s AWAKENS" % name.to_upper(), Kit.ink("label")], ["IN ROUND %d" % round_n, MUTED]]:
		var l := _cinzel_label(pair[0], 13, pair[1], true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	b.gui_input.connect(_on_token_input.bind("asleep"))
	b.set_meta("key", "asleep")
	b.set_meta("words", "%s awakens in round %d" % [name, round_n])
	b.set_meta("detail", Rules.asleep_text(s.cfg))
	b.set_meta("token", "passive")
	btn["asleep"] = b
	return b


## Stage 10b4, quick win 3 (Ben's card "Flash and say why (Rec.)"): when one of the turn player's Vengeful Strike, Lethargic
## Aura, Superiority or Voracious Bite goes Free or back to its cost within their turn, its token pulses (once the roll
## has landed; not while motion is held) and the hint says why (cost_line).
func _cost_change(key: String, tok: Button) -> void:
	if not Rules.FREE_KEYS.has(key) or s.seats[s.turn].purgatory:
		return   # in Purgatory no ability can be used: its cost says nothing (the hint is Purgatory's)
	var free := Rules.free_attack(s, s.turn, key)
	if cost_seen.get("turn", -1) != s.turn_count:
		cost_seen = {"turn": s.turn_count}
	var was = cost_seen.get(key)
	cost_seen[key] = free
	if was == null or was == free:
		return
	cost_line = free_why(key)
	tok.set_meta("cost_flash", true)
	if free and not was:
		# Stage 11d3 (Ben's card "Only on a change (Rec.)"): paid to free: the gold glow with embers, FREE ATTACKS over why
		cost_line = free_line(key)
		free_head = true
		free_key = key
		if animate:
			_free_glow(tok)
		return
	if motion_held():
		return
	var tw := tok.create_tween()
	tw.tween_interval(maxf(0.0, reveal_at))
	for k in 2:
		tw.tween_property(tok, "self_modulate", Color(1.6, 1.4, 1.0), COST_FLASH_S / 2.0)
		tw.tween_property(tok, "self_modulate", Color.WHITE, COST_FLASH_S / 2.0)


## Why a free attack costs what it does now, for the turn player: "Free: a player reached 700.", "Free: within 150 of the
## leader.", or its cost and why it is not free.
func free_why(key: String) -> String:
	# session 11 (review_s10, b02): the short name, as the hint's free line says it (free_line), and a tie for the most
	# points said as a tie: a tied player is a leader in the rules, but no plate wears the crown on a tie
	var name: String = SHORT.get(key, Sins.ability_name(key))
	if Rules.free_attack(s, s.turn, key):
		if s.danse:
			return "%s is free because a player reached %d." % [name, int(s.cfg.danse_at)]
		return "%s is free because you’re within %d points of the leader." % [name, int(s.cfg.get("free_gap", 150))]
	var top := 0
	var at_top := 0
	for q in s.seats:
		top = maxi(top, q.points)
	for q in s.seats:
		at_top += 1 if q.points == top else 0
	var why := "you are more than %d behind the leader" % int(s.cfg.get("free_gap", 150))
	if s.seats[s.turn].points >= top:
		why = "you are tied for the lead" if at_top > 1 else "you lead"
	return "%s costs %d again because %s." % [name, Sins.cost(s.cfg, key), why]


## 0.38.0c (audit row 19): why an attack is free now, for the turn player ("" when it is not): the armed hint's tail.
func free_reason(key: String) -> String:
	if not Rules.FREE_KEYS.has(key) or not Rules.free_attack(s, s.turn, key):
		return ""
	if s.danse:
		return "Free: a player reached %d." % int(s.cfg.danse_at)
	return "Free: you’re within %d points of the leader." % int(s.cfg.get("free_gap", 150))


## A token's cost: Free, or its points now.
func _cost_words(key: String) -> String:
	if key == "buy":
		return "%d points" % int(s.cfg.die_cost)
	var c: int = Rules.price_now(s, s.turn, key)
	return "Free" if c == 0 else "%d points" % c


## A token: the name over the cost (Cinzel Bold 13), on a kit piece. States: on, off (dimmed, a tap says why), armed
## (the gold pill, gold words), cancel, passive (always on: a rimless inset). A long press puts its detail in the hint.
func _token(key: String, name: String, sub: String, state: String, then: Callable, words: String, detail: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, lay.tokens.size.y * pt_k)
	b.disabled = ["off", "passive"].has(state)   # an armed token can be tapped: it backs out
	var name_col := BONE
	var sub_col := MUTED
	# the kit (ui/kit.gd): pewter for every token, the gold pill for the armed one, a rimless inset for "Always on"
	var piece := "pill_pewter"
	match state:
		"armed", "confirm":
			piece = "pill_gold"
			name_col = GOLD
			sub_col = GOLD
		"passive":
			piece = "inset_wood"
			name_col = MUTED
	if state == "passive":
		# 0.38.0c (audit row 13): "Always on" is a seat tag's slim wood in a thin muted rim, filling its slot as the pewter
		# tokens beside it do (it sat smaller and rimless inside its slot, out of line with the row)
		Kit.button(b, piece, lay.tokens.size.y * pt_k, Color(Kit.MUTED, 0.8), false, true, Kit.SLIM_STRIP * pt_k)
	else:
		Kit.button(b, piece, lay.tokens.size.y * pt_k, null, false, true)   # an off token dims whole (below)
	if state == "off":
		b.modulate = Color(1, 1, 1, 0.45)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	b.set_meta("lettering", v)   # 0.38.0d part 6: the words a pop paid with this token dims (_token_dim_at)
	var n := _cinzel_label(name, 13, name_col, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(n)
	if sub != "":
		var l := _cinzel_label(sub, 13, sub_col, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	if then.is_valid():
		b.pressed.connect(_on_token_pressed.bind(then))
	b.gui_input.connect(_on_token_input.bind(key))
	b.set_meta("key", key)
	b.set_meta("words", words)
	b.set_meta("detail", detail)
	b.set_meta("token", state)
	btn[key] = b
	return b


## A tap on a token: its action, unless the press was a long one (that showed the detail).
func _on_token_pressed(then: Callable) -> void:
	if long_done:
		long_done = false
		return
	then.call()


## Long press on any token, and a tap on a dimmed one: the detail or the reason in the hint.
func _on_token_input(ev: InputEvent, key: String) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		press_key = key
		long_done = false
		_after(0.45, _token_long.bind(key))
	else:
		if press_key == key and not long_done and btn.has(key) and is_instance_valid(btn[key]) and btn[key].disabled:
			token_tell(key)
		press_key = ""


func _token_long(key: String) -> void:
	if press_key == key and not long_done:
		long_done = true
		token_tell(key)


## Puts a token's detail (what it does, or why it is off) in the hint line, until the next redraw.
func token_tell(key: String) -> void:
	if not btn.has(key) or title == null or not is_instance_valid(title):
		return
	title.text = str(btn[key].get_meta("detail", ""))
	title.add_theme_color_override("font_color", BONE)
	_hint_two_lines()
	_even_hint()


## The bottom button (v2): the turn's action; none while an armed ability waits for a window, a choice or a confirm.
func _bottom_v2() -> Control:
	var p = s.seats[s.turn]
	var k := act_key() if not act.is_empty() and act.by == s.turn else ""
	if s.phase == Rules.FATE:
		if k == "hubris":
			var bar := Rules.hubris_target(s)
			var b := _primary_v2("roll", "Roll with Hubris", _on_roll)
			b.set_meta("words", "Roll with Hubris · Beat %d: about %d%%. Win: +%d. Lose: 0." % [bar, hubris_odds(p.dice, bar, p.lethargic), int(s.cfg.hubris_win_add)])
			return b
		if k == "glance":
			var gp := Rules.glance_pick(s, s.turn)
			var g: String = "One die shows %d, from %s %d." % [Rules.glance_face(s, s.turn, s.seats[gp[0]].last_roll[gp[1]]), poss_to(gp[0]), s.seats[gp[0]].last_roll[gp[1]]] if not gp.is_empty() else ""
			var b2 := _primary_v2("roll", "Roll with Glance", _on_roll)
			b2.set_meta("words", "Roll with Glance · " + g)
			return b2
		if not act.is_empty():
			return _confirm_primary()
		var n: int = p.dice - (1 if p.glance > 0 else 0)
		return _primary_v2("roll", ("Roll to escape" if p.purgatory else "Roll %s" % dice_text(n)) + (" + copied %d" % p.glance if p.glance > 0 else ""), _on_roll)
	if not act.is_empty():
		return _confirm_primary()
	if s.phase == Rules.SWAP:
		return _primary_v2("settle", "Score the roll", _on_settle)
	if Rules.owes(s):
		return null   # the price is paid first, on the table (_toll_choice)
	return _primary_v2("pass", "End turn", _on_pass)


## What the turn player's trip to Purgatory cost them in points this turn: 0 or less.
func _toll_paid() -> int:
	var n := 0
	for st in turn_steps:
		if str(st[0]) == TOLL_ROW:
			n += int(st[1])
	return n


## The price of a trip to Purgatory in Danse Macabre, large on the table over PURGATORY, the dice and the roses, which are
## out of view until it is paid (Ben, 2026-12-29: "I like the bigger buttons better"; the look on the right of the pictures
## he was sent): a die, the one they would lose drawn on it, or points. Drawn from the match (Rules.owes), so a match
## continued shows it again. A way they cannot pay is off and says why. While the Master is up they are unseen and take no
## tap: _toll_in brings them in as he goes. A Spark of Rage on the roll shows the row again, and they come back once it has
## been seen. A computer player's (ui/cpu_play.gd) are only to be read, its pick lit as on Strike's card.
func _toll_choice() -> void:
	var r: Rect2 = lay.t_toll
	var h: float = r.size.y
	var tight: bool = h < TOLL_TIGHT
	var gap := 8.0
	var w: float = (r.size.x - gap) / 2.0
	var art_h: float = minf(TOLL_ART_MAX, h * TOLL_ART)
	var row := HBoxContainer.new()
	row.name = "TollChoice"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", px(gap))
	for how in ["die", "points"]:
		var why := Rules.toll_block(s, how)
		var name: String = "Lose a die" if how == "die" else "Lose %d points" % int(s.cfg.fall_loss)
		var sub: String = "for good" if how == "die" else ""
		if why != "":
			sub = "%d dice left" % int(s.cfg.min_dice) if how == "die" else "Need %d" % int(s.cfg.fall_loss)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = why != ""
		var lit: bool = cpu_turn() and cpu_pick == how
		Kit.button(b, "inset_wood", h * pt_k, Kit.ink("score") if lit else (LINE2 if why != "" else SEAT_COLORS[s.turn]), false, true, Kit.SLIM_STRIP * pt_k)
		# the die beside its words on a tight table, else over them; the −50 always over its own
		var beside: bool = tight and how == "die"
		var v: BoxContainer = HBoxContainer.new() if beside else VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", px(12) if beside else (0 if tight else px(6)))
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		var art: Control
		if how == "die":
			var j := Rules.toll_index(s)
			art = _die_v2(int(s.seats[s.turn].last_roll[j]) if j >= 0 else 6, px(art_h), "")
			art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		else:
			art = _cinzel_label(_sgn(-int(s.cfg.fall_loss)), 44 if h > 130.0 else 32, Kit.ink("score"), true)
			art.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			art.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			art.custom_minimum_size.y = px(art_h)
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_meta(how + "_art", art)
		v.add_child(art)
		var words := VBoxContainer.new()
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", 0)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(words)
		var lines: Array = [_cinzel_label(name, 16, Kit.ink("ability"), true)]
		var room: float = px(w - 2.0 * TOLL_CLEAR) - (px(art_h) + px(12) if beside else 0)
		if not _fit_name(lines[0], 16, room):
			push_error("the price ‘%s’ does not fit its button (%.0f of %.0f pt)" % [name, _cinzel_w(name, 13) / pt_k, room / pt_k])
		if sub != "" or not tight:
			lines.append(_garamond_label(sub if sub != "" else " ", 16, MUTED))   # an empty line keeps the two names level
		for l in lines:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			words.add_child(l)
		if why != "":
			b.modulate.a = 0.45
		elif cpu_turn() and not lit:
			var k: float = CPU_ASKED if cpu_pick == "" else CPU_NOT
			b.modulate = Color(k, k, k, 1.0)
		if cpu_turn():
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			b.pressed.connect(_on_toll.bind(how))
			b.set_meta("live", true)
		b.set_meta("key", "toll_" + how)
		b.set_meta("words", name + (" · " + sub if sub != "" else ""))
		btn["toll_" + how] = b
		row.add_child(b)
		var tall: float = v.get_combined_minimum_size().y
		if tall > h * pt_k:
			push_error("the price ‘%s’ is taller than its button (%.0f of %.0f pt)" % [name, tall / pt_k, h])
	toll_row = row
	_stand(table_node, "toll", row, func(): return lay.t_toll)
	var rerolled: bool = reveal_at > 0.0 and not purg_full()
	if purg_full() or rerolled:
		row.set_meta("waits", true)
		row.modulate.a = 0.0
		for b in row.get_children():
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if rerolled:
			var gen := page_gen
			_after(reveal_at + TOLL_LOOK_S, func(): if gen == page_gen: _toll_in())
	else:
		_table_clear(1.0)   # he is not up (a match continued, the page built again): the buttons are there


## How far the table is cleared for the price's buttons: 0 as ever, 1 with no dice, no roses and no PURGATORY.
func _table_clear(u: float) -> void:
	if tray != null and is_instance_valid(tray):
		tray.modulate.a = 1.0 - u
	table_node.get_node("surface_art").material.set_shader_parameter("rose_a", 1.0 - u)
	if banner != null and is_instance_valid(banner):
		banner.self_modulate.a = 1.0 - u
		banner.visible = u < 1.0


## The price's buttons, taken off the page as one is paid, so they are still there while the die burns on its own; null
## with no motion on.
func _toll_take() -> Control:
	if not animate or toll_row == null or not is_instance_valid(toll_row):
		return null
	var row := toll_row
	toll_row = null
	row.get_parent().remove_child(row)
	return row


## Paid: the buttons stay on the new page while the die burns on its own (BURN_S), then they fade out as the dice, the
## roses and PURGATORY come back. They take no tap: End turn is there already.
func _toll_leave(row: Control, how: String) -> void:
	if row == null:
		return
	toll_out = row
	row.modulate.a = 1.0
	for b in row.get_children():
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table_node.add_child(row)
	_table_clear(1.0)
	var gen := page_gen
	var tw := row.create_tween()
	if how == "die":
		tw.tween_interval(BURN_S)
	tw.tween_method(func(u: float):
		row.modulate.a = u
		if gen == page_gen:
			_table_clear(u), 1.0, 0.0, TOLL_IN_S)
	tw.tween_callback(row.queue_free)


## Feast, Superiority and a Grasp copy of Feast or Slow Drip, armed: the bottom button confirms, as Roll with Hubris does
## ("Feast: lose the 4, +90"). null for any other armed ability (it waits for a window or a choice).
func _confirm_primary() -> Button:
	if act.is_empty() or act.by != s.turn:
		return null
	var k := act_key()
	var words := ""
	# 0.38.0c (audit row 7): a Grasp copy says its net gain, Grasp's cost taken off ("Feast: lose the 4, +50 after Grasp")
	var grasp: int = Rules.cost_now(s, s.turn, "grasp") if act.key == "grasp" else 0
	var after: String = " after Grasp" if grasp > 0 else ""
	match k:
		"feast":
			var j := _feast_die(s.turn)
			if j < 0:
				return null
			# fix round R2 (Ben's card, 2026-12-14): a Grasp copy drops "Feast:" (the FEAST label line above says it), so the
			# label and Cancel stay inside the board's frame: "Lose the 4, +50 after Grasp"
			if grasp > 0:
				words = "Lose the %d, %s%s" % [s.seats[s.turn].last_roll[j], _signed_line(int(s.cfg.feast_gain) - grasp), after]
			else:
				words = "Lose the %d, %s" % [s.seats[s.turn].last_roll[j], _signed_line(int(s.cfg.feast_gain))]   # 0.38.0d (D24): FEAST is the label above
		"superiority":
			var c: int = Rules.cost_now(s, s.turn, "superiority")
			words = "Superiority: free" if c == 0 else "Superiority: −%d" % c
		"drip":
			words = "Slow Drip: %s%s" % [_signed_line(int(s.cfg.drip_gain) - grasp), after]
		_:
			return null
	var b := _primary_v2("confirm", words, _on_confirm)
	b.set_meta("words", words)
	_fit_words(b, 20)
	return b


## Words on the bottom button that may be long: their size steps down to fit the button (never under 13).
func _fit_words(b: Button, pts: float) -> void:
	if lay.has("bottom"):
		_fit_name(b, pts, frame_words_px(lay.bottom.size.x * pt_k, lay.bottom.size.y * pt_k), true)


func frame_words_px(w_px: float, h_px: float) -> float:
	return w_px - 2.0 * Kit.wood("frame_gold", h_px) - 2.0 * px(FRAME_CLEAR)


## The bottom button's look: the kit's gold frame with the shine, gold words in Cinzel Bold 20 (stepped down to fit).
func _primary_v2(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(20))
	_kit_primary(b, lay.bottom.size.y * pt_k)
	_fit_words(b, 20)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


func _table_card() -> Control:
	card_hint = ""
	if act.is_empty() or view != "turn":
		return null
	var a: Dictionary = act.args
	var k := act_key()
	var who_i := -1
	var head := ""
	var items: Array = []   # [key, name, sub, off, then, words, (the widest sub a name could make)]
	var head_px: float = _cinzel_w("MMMMMMMM", 13) + 2.0   # the head's one fixed width: the widest 8-letter name's at 13
	if act.key == "grasp" and not a.has("key") and act.by == s.turn:
		var opts := _grasp_options()
		if opts.size() < 2:
			return null
		who_i = -2
		head = _armed_title("grasp") + " · COPY"
		for x in opts:
			items.append(["copy_" + x, SHORT.get(x, x), "", false, _on_grasp_key.bind(x), "Copy %s · %s" % [SHORT.get(x, x), _row_out(x)]])
		var c: int = Rules.cost_now(s, s.turn, "grasp")
		# 0.38.0c (audit row 16): what to do first
		card_hint = "Tap an ability to copy.%s It works as it does for its owner." % ((" It costs %d." % c) if c > 0 else "")
	elif ["strike", "deal"].has(k) and a.has("target") and not a.has("choice"):
		who_i = a.target
		head = seat_name(who_i)
		var no_points := Rules.block(s, act.key, act_args({"choice": "points"}))
		var no_die := Rules.block(s, act.key, act_args({"choice": "die"}))
		var loss: int = int(s.cfg.strike_loss) if k == "strike" else int(s.cfg.deal_pay)
		var pn: String = ("Lose %d" if k == "strike" else "Pay %d") % loss
		# Stage 7f (Ben's card 3, "Clearer second lines"): the words are the card's, exactly. Strike: "Lose 50" with no
		# second line, and "Lend a die" over "for P3's next 2 turns"; Cut a Deal: "Pay 50" with no second line, and
		# "Lend a die" over "for P1's next turn". The seat named is the one whose turns the die is lent for, the player
		# using the ability (the rules: "lend you a die for your next 2 turns"), by its tag (seat_tag: Pn, or a typed
		# name's 3 letters). Kept from Stage 7e (Ben's cards C1 and C3): the card is in the band on every table, the
		# score and its line in view; the chooser's name over their tag when the name does not fit.
		var n: int = int(s.cfg[k + "_rounds"])
		var ps: String = "" if no_points == "" else _short(k, no_points)
		# the die line, and the widest one a tag could make (3 letters): the buttons are as wide as that, so a name
		# never moves a button (Ben, 2026-11-29)
		var ds: Array = [loan_words(n, seat_tag(act.by) + "’s"), loan_words(n, "MMM’s")] if no_die == "" else ["2 dice left", "2 dice left"]
		var band_px: float = px(lay.card.size.x)
		var tag_px: float = _cinzel_w("MMM", 13) + 2.0
		var pick := [seat_tag(who_i), tag_px]
		var found := false
		for hd in [[seat_name(who_i), head_px], [seat_tag(who_i), tag_px]]:
			if not found and _card_w(hd[1], [[pn, ps], ["Lend a die", ds[1]]]) <= band_px:
				pick = hd
				found = true
		head = seat_name(who_i)   # Stage 12f: the label line has the band's width: the name, never the tag
		head_px = pick[1]
		items.append(["choose_points", pn, ps, no_points != "", _on_choice.bind("points"), pn + (" · " + ps if ps != "" else "")])
		items.append(["choose_die", "Lend a die", ds[0], no_die != "", _on_choice.bind("die"), "Lend a die · " + ds[0], ds[1]])
		card_hint = "%s used %s on %s." % [name_to(act.by, true), Sins.ability_name(act.key), name_to(who_i)]
		if cpu_choosing():
			card_hint += " They choose." if cpu_pick == "" else (" They %s %d." % ["lose" if k == "strike" else "pay", loss] if cpu_pick == "points" else " They lend a die.")
	elif k == "bite" and cpu_turn() and not person_acting():
		return null   # a CPU aims with no card, its target alone lit (#117)
	elif k == "bite" and act.by == s.turn and not a.has("target"):
		# Stage 12f (Ben's card "Big card for these (Rec.)": only Bite uses band tiles): one tile a player it can take
		# from, the whole tile the Pick (tag and points over "Take n"); a player it cannot reach has no tile
		who_i = -2
		head = _armed_title(k)
		for i in _bite_seats():
			var tw := Rules.bite_steal_for(s, act.by, i)
			items.append(["pick%d" % i, "%s · %d" % [seat_tag(i), s.seats[i].points], "Steal %d" % tw, false, _on_target.bind(i), "%s · Steal %d" % [seat_tag(i), tw], "", i])
	elif act.by == s.turn and (["feast", "superiority", "drip"].has(k) or (k == "glance" and s.phase == Rules.FATE)):
		# Stage 12f (Ben's card "18 pt, band cards, 'Continue' (Rec.)"): the confirm on a small band card, with Cancel
		who_i = -2
		head = _armed_title(k)
		var gold: Button = _bottom_v2() if k == "glance" else _confirm_primary()
		if gold == null:
			return null
		items.append(["gold", gold])
	else:
		return null
	var col: Color = SEAT_COLORS[who_i] if who_i >= 0 else Kit.ink("label")
	var band: Rect2 = _band_rect()
	var card := VBoxContainer.new()
	card.set_meta("table_card", true)
	card.set_meta("band_card", k)
	card.add_theme_constant_override("separation", px(band_gap))
	card.alignment = BoxContainer.ALIGNMENT_BEGIN
	# the label line: who chooses, in their seat color, or the ability's name in gold label ink (Cinzel Bold 13)
	var label: String = ("You are choosing" if who_i == lone_human() else ("%s is choosing" if cpu_pick == "" else "%s chose") % head) if who_i >= 0 else head   # Stage 13b: the one human is "you"
	var hl := _cinzel_label(label, 13, col, true)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hl.custom_minimum_size = Vector2(0, BAND_LABEL_H * pt_k)
	hl.clip_text = true
	hl.set_meta("band_label", true)
	_fit_name(hl, 13, px(band.size.x))
	if band.size.y >= BAND_LABEL_H + band_gap + CARD_H:
		card.add_child(hl)
	else:
		hl.free()   # a tight table drops it: its band is the tiles' row (_tight_frames)
		if lay.roomy:
			push_error("the band card’s label line does not fit above its tiles (%.1f pt of %.1f)" % [band.size.y, BAND_LABEL_H + band_gap + CARD_H])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(row)
	var tiles: Array = items.filter(func(it): return str(it[0]) != "gold")
	var choosing: bool = ["strike", "deal"].has(k) and who_i >= 0   # the player hit picks: their two choices, no Cancel
	var cancel_w: float = _band_cancel_w() if not choosing else 0.0
	var tile_give: float = 0.0
	# a choice's and a copy's tiles are as wide as their words: where they, Cancel and the 8 pt gaps are wider than the
	# band (Strike's choice on the SE: 333 of 323), the gaps close to 4 and Cancel keeps 12 pt around its word
	if k != "bite" and not tiles.is_empty():
		var tw_px: float = 0.0
		for it in tiles:
			tw_px += _card_button_w(it[1], it[6] if it.size() > 6 and str(it[6]) != "" else it[2])
		if not choosing and tw_px + cancel_w + px(8.0 * tiles.size()) > px(band.size.x):
			row.add_theme_constant_override("separation", px(4))
			cancel_w = ceilf(_cinzel_w("Cancel", 13) + px(12))
			if lay.land or lay.zoom < 1.0:
				# #80: Cancel's word keeps clear wood beside it; the tiles give what is missing from their 10 pt each side,
				# never more than 3 of it
				var clear_w: float = ceilf(_cinzel_w("Cancel", 13) + 2.0 * (Kit.wood("pill_pewter", CARD_H * pt_k) + px(2)))
				tile_give = maxf(0.0, tw_px + clear_w + px(4.0 * tiles.size()) - px(band.size.x)) / tiles.size()
				if tile_give <= px(6):
					cancel_w = clear_w
					tw_px -= tile_give * tiles.size()
				else:
					tile_give = 0.0
			if tw_px + cancel_w + px(4.0 * tiles.size()) > px(band.size.x) + 0.5:
				push_error("the band card’s tiles and Cancel are wider than the band (%.1f pt of %.1f)" % [(tw_px + cancel_w) / pt_k + 4.0 * tiles.size(), band.size.x])
	# 0.38.0d (D25): one size for the tiles and Cancel where the band holds them all at the widest one's width
	var same_w: float = 0.0
	if k != "bite" and not tiles.is_empty():
		var widest: float = cancel_w
		for it in tiles:
			widest = maxf(widest, _card_button_w(it[1], it[6] if it.size() > 6 and str(it[6]) != "" else it[2]))
		var places: int = tiles.size() + (0 if choosing else 1)
		if widest * places + float(row.get_theme_constant("separation")) * (places - 1) <= px(band.size.x):
			same_w = widest
			cancel_w = widest
	card.set_meta("same_w", same_w)
	# Bite's tiles share the width left by Cancel
	var even_w: float = 0.0
	if k == "bite" and not tiles.is_empty():
		even_w = (band.size.x - cancel_w / pt_k - 8.0 * tiles.size()) / tiles.size()
	for it in items:
		if str(it[0]) == "gold":
			var g: Button = it[1]
			g.custom_minimum_size = Vector2(0, CARD_H * pt_k)
			g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			Kit.button(g, "frame_gold", CARD_H * pt_k)
			# fix round R2 (Ben's card, 2026-12-14: the label at least 5 pt clear of its fleurs): stepped down for FRAME_CLEAR,
			# and at the least size it must keep CARD_CLEAR_MIN, else it widens the button past the band and pushes Cancel out
			# of the board's frame (c73): said loudly, never silently
			var room_px: float = frame_words_px(px(band.size.x - 8.0) - cancel_w, CARD_H * pt_k)
			if not _fit_name(g, 16, room_px, true) and _cinzel_w(g.text, 13) > room_px + 2.0 * px(FRAME_CLEAR - CARD_CLEAR_MIN):
				push_error("the band card’s gold label ‘%s’ is under %.0f pt from its fleurs beside Cancel at 13 pt" % [g.text, CARD_CLEAR_MIN])
			row.add_child(g)
			continue
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = it[3]
		var tcol: Color = SEAT_COLORS[int(it[7])] if it.size() > 7 else col
		var w: float = px(even_w) if even_w > 0.0 else (same_w if same_w > 0.0 else _card_button_w(it[1], it[6] if it.size() > 6 and str(it[6]) != "" else it[2]))
		b.custom_minimum_size = Vector2(w - tile_give, CARD_H * pt_k)
		Kit.button(b, "inset_wood", CARD_H * pt_k, LINE2 if it[3] else tcol, false, true, Kit.SLIM_STRIP * pt_k)   # a thin rim in the seat's color
		if it[3]:
			b.modulate = Color(1, 1, 1, 0.45)
		var bv := VBoxContainer.new()
		bv.set_anchors_preset(Control.PRESET_FULL_RECT)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", 0)
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bv)
		var top_words: String = it[1]
		if even_w > 0.0 and _cinzel_w(top_words, 13) > w - px(12):
			top_words = seat_tag(int(it[7]))   # a long tag and points: the tag alone
		var nl := _cinzel_label(top_words, 13, tcol if it.size() > 7 else Kit.ink("ability"), true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(nl)
		if str(it[2]) != "":
			var l := _garamond_label(it[2], 16, BONE if it.size() > 7 else MUTED)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(l)
		if choosing and cpu_choosing():
			# #117: a CPU's own choice, only to be read: no tap; once it has chosen, that answer's rim is lit and the other dims
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if cpu_pick == "":
				b.modulate = Color(CPU_ASKED, CPU_ASKED, CPU_ASKED, b.modulate.a)
			elif str(it[0]) == "choose_" + cpu_pick:
				Kit.button(b, "inset_wood", CARD_H * pt_k, Kit.ink("score"), false, true, Kit.SLIM_STRIP * pt_k)
			else:
				b.modulate = Color(CPU_NOT, CPU_NOT, CPU_NOT, b.modulate.a)
		else:
			b.pressed.connect(it[4])
		b.set_meta("key", it[0])
		b.set_meta("words", it[5])
		btn[it[0]] = b
		row.add_child(b)
	if choosing:
		return card   # the player hit answers; Cancel would be the attacker's (a CPU's since Stage 13b, a person's since #113, Ben's card "Remove it (Recommended)")
	var cancel := _pb_button("back", "Cancel", _on_back, "outline", CARD_H)
	cancel.add_theme_font_size_override("font_size", fpx(13))
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cancel.custom_minimum_size.x = cancel_w
	cancel.set_meta("words", "Cancel")
	row.add_child(cancel)
	return card


## Stage 12f: the band card's frame, layout points on the page: across the felt BAND_CARD_IN in from its inner edge, a
## label line, its gap and a row of tiles tall (_band_h), between the score bar and the dice: the page makes room for it, a gap from
## each (even_page.gd; Ben's card "Makes room (Recommended)").
func _band_rect() -> Rect2:
	var tbl: Rect2 = lay.table
	var x0: float = RIM_PT + BAND_CARD_IN if lay.roomy else lay.t_band.position.x   # a tight table: its band as it is
	var h: float = _band_h()
	return Rect2(tbl.position + Vector2(x0, (lay.t_item as Rect2).get_center().y - h / 2.0), Vector2(tbl.size.x - 2.0 * x0, h))


func _band_h() -> float:
	return BAND_LABEL_H + band_gap + CARD_H


## Where a card that covers the dice and the message starts (page points): a gap under the score bar, so the bar stays in view
## over it. The player card's own place where the page has made room for it.
func _under_bar() -> float:
	return lay.table.position.y + float(lay.get("pick_top", (lay.t_bar as Rect2).end.y + lay.gap))


## Cancel's width on a band card (pixels): its word at 13 with room for the pill's ends, never under 64 points.
func _band_cancel_w() -> float:
	return ceilf(maxf(_cinzel_w("Cancel", 13) + px(20), px(64)))


## An armed ability's name on a card, with its cost now or FREE ("VORACIOUS BITE · FREE").
func _armed_title(k: String) -> String:
	var cost: int = 0 if act.key == "grasp" else Rules.cost_now(s, act.by, act.key)
	var t: String = Sins.ability_name(k).to_upper()
	# the confirm cards (Feast, Superiority, Slow Drip) say the price on their gold button ("Superiority: free"), so
	# their label is the name alone (0.38.0b fault 9: "SUPERIORITY · FREE" sat over "Superiority: free")
	if ["feast", "superiority", "drip"].has(k):
		return t
	if cost > 0:
		t += " · %d" % cost
	elif Rules.free_attack(s, act.by, act.key):
		t += " · FREE"
	return t


## The players Bite can take from now (its tiles).
func _bite_seats() -> Array:
	var out := []
	for i in s.seats.size():
		if _arm_info(i).get("target", false):
			out.append(i)
	return out


## A choice button's width on the band card (pixels): its name or its second line, whichever is wider, with room for its
## rim, and never under 64 points.
func _card_button_w(name_w: String, sub: String) -> float:
	var w: float = maxf(cinzel_bold.get_string_size(name_w, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x, garamond.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x if sub != "" else 0.0)
	return ceilf(maxf(w + px(20), px(64)))


## The band card's width (pixels) with this head width and these buttons ([name, second line] each).
func _card_w(head_w: float, buttons: Array) -> float:
	var w: float = head_w
	for b in buttons:
		w += px(8) + _card_button_w(b[0], b[1])
	return w


## Puts the card in the table's band, as wide as what is on it (at most the band), centred.
func _place_card(ui: Control, card: Control) -> void:
	_stand(ui, "card", card, _band_rect)   # Stage 12f: across the band, its label over its tiles


## The one phrase for how long a lent die stays: "for your next 2 turns", "for their next turn" (the cards' words).
func loan_words(n: int, whose := "your") -> String:
	return "for %s next turn" % whose if n == 1 else "for %s next %d turns" % [whose, n]


## Layout points to viewport units on the turn screen (the tests measure with it).
func pt(n: float) -> float:
	return n * pt_k


## Outlined or filled shapes drawn under a node, by kind (the tests and the captures count them): die, plate, box (every
## other rounded rectangle or painted kit piece: tokens, buttons, strips, the table, cards), dashed (a die waiting), arch (a
## window's drawn outline). rounded_rects: die + plate + box + dashed.
func shape_counts(root: Node) -> Dictionary:
	var out := {"die": 0, "plate": 0, "box": 0, "dashed": 0, "arch": 0}   # 0.38.0d part 8: no circles (the info mark, the last, is gone)
	for c in root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		if c is _Dashed:
			out.dashed += 1
			continue
		if c is _Arch:
			if c.outline_only and c.width > 0.0 and c.edge.a > 0.0:
				out.arch += 1
			continue
		if c.has_meta("surface_art"):
			out.box += 1   # the table's drawn felt and rim: still the one rounded rectangle the table is (docs/layout-v2.md)
			continue
		if c is Panel and c.has_meta("face") and c.has_meta("pips") and c.get_meta("pips") is _Face:
			out.die += 1   # a painted die is one die, ringed or not (its ring is its own outline: docs/layout-v2.md)
			continue
		var sb = null
		if c is Button:
			sb = c.get_theme_stylebox("disabled" if c.disabled else "normal")
		elif c is Panel or c is PanelContainer:
			sb = c.get_theme_stylebox("panel")
		elif c is Label:
			sb = c.get_theme_stylebox("normal")   # Stage 12g: the hint's strip is its label's own stylebox
		if sb is Kit.Piece:
			# a painted piece is the one box it takes the place of (docs/layout-v2.md)
			if c.has_meta("leader"):
				out.plate += 1
			else:
				out.box += 1
		elif sb is StyleBoxFlat and sb.corner_radius_top_left > 0 and (sb.bg_color.a > 0.01 or (sb.border_width_left > 0 and sb.border_color.a > 0.01)):
			if c.has_meta("face"):
				out.die += 1
			elif c.has_meta("leader"):
				out.plate += 1
			else:
				out.box += 1
	out.rounded_rects = out.die + out.plate + out.box + out.dashed
	return out

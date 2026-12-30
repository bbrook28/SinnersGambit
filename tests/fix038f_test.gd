## 0.38.0e fix round (session #15's plan, build/main_screen/build038e/fix_round_plan_s15.md; Ben's cards of 2026-12-18).
## Each on the four supported phones at the phone's own pixels (3 a point), as fix038e_test does.
## godot --headless --path . --script res://tests/fix038f_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]


func _initialize() -> void:
	await run("fix038f_test", [
		test_nbsp_last_line,
		test_hit_tip_names,
		test_awaken_tip_lit,
		test_pick_tip_place,
		test_crown_plate_gaps,
		test_header_ink_gap,
	])


## A screen at the phone's own pixels; menu: opened on the main menu (as build038b_test's _at).
func _at(dev: String, sins: Array, menu := false) -> void:
	TableScreen.fake_device = dev
	var d: Dictionary = TableScreen.DEVICES[dev]
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
	h = TableScreen.new()
	h.rng = Faces.new([])
	h.sins = sins
	if sins.size() >= 2:
		h.seats = sins.size()
	h.menu_first = menu
	h.size = Vector2(int(d.w * 3.0), int(d.h * 3.0))
	frame = Control.new()
	frame.size = h.size
	root.add_child(frame)
	frame.add_child(h)
	await process_frame
	await process_frame


## The lines a _wrap_even label's paragraph takes by plain fill (_greedy, as _rebreak sizes it), joined by newlines.
func _plain_fill(l: Label, para: String) -> String:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var sb: StyleBox = l.get_theme_stylebox("normal")
	var inner: float = l.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
	var unit: float = l.get_meta("wrap_unit")
	var rfs: int = maxi(1, int(round(fs / unit * h.WRAP_REF_K)))
	var rroom: float = roundf(inner / unit) * h.WRAP_REF_K
	return "\n".join(h._greedy(para, f, rfs, rroom, fs, inner))


## Every _wrap_even label under n whose words hold one of the texts: each of its paragraphs that holds one is set as
## plain fill. Returns the labels found.
func _check_plain(where: String, n: Node, dev: String, texts: Array) -> int:
	var found := 0
	for l in n.find_children("*", "Label", true, false):
		if not l.has_meta("wrap_words") or bool(l.get_meta("wrap_joins", false)) or l.size.x < 2.0:
			continue
		var words: String = str(l.get_meta("wrap_words"))
		var paras: PackedStringArray = words.split("\n")
		var shown: PackedStringArray = l.text.split("\n")
		# the shown text's lines, regrouped by paragraph: plain fill per paragraph, in order
		var want: Array = []
		var hit := false
		for para in paras:
			want.append(_plain_fill(l, para))
			for t in texts:
				hit = hit or para.replace("\u00A0", " ").contains(t)
		if not hit:
			continue
		found += 1
		var exp: String = "\n".join(want)
		check("plain fill %s %s: ‘%s’ (plain fill ‘%s’)" % [where, dev, l.text.c_escape(), exp.c_escape()], l.text == exp)
	return found


## Ben's card "Fix now (Recommended)" (session #14): a last line held together by U+00A0 (no_widow's join, a joined
## phrase) is not a lone word, so no word of the line above comes down to it. (a) TableScreen.wrap_lines at the
## reference scale: a first line exactly as wide as the room, then "choice card." joined: the lines stay as filled.
## (b) the text that broke early on every phone ("left in / it." on How to play 4; since #122 that card ends "every
## other round.", joined the same way) is set as plain fill on the four phones. Two more were on Test notes ("your choice card.", "let it pass."); 0.42.0's text no longer has them (#94), and
## that text is rewritten for each build, so nothing here depends on its words: (a) holds the rule itself.
func test_nbsp_last_line() -> void:
	await _at("iphone", ["wrath", "lust"])
	var f: Font = h.garamond
	var first := "The first player who uses an ability on you this round"
	var wpt: float = (f.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x + 1.0) / 3.0
	var a: String = TableScreen.wrap_lines(first + " choice\u00A0card.", f, 16.0, wpt)
	check("nbsp (a) a joined last line keeps the line above whole: ‘%s’" % a.c_escape(), a == first + "\nchoice\u00A0card.")
	var texts := ["every other round."]
	for dev in PHONES:
		var found := 0
		await _at(dev, ["gluttony", "lust", "wrath", "pride"])
		tap("setup_rules")
		await frames()
		for page in 12:
			found += _check_plain("How to play %d" % (page + 1), h.rules_page, dev, texts)
			if not can_tap("rules_next"):
				break
			tap("rules_next")
			await frames()
		check("nbsp (b) %s: the text found (%d labels)" % [dev, found], found >= 1)
	TableScreen.fake_device = ""


## The hit tip's words for a hit, as _tip_check sets them: a table on the iPhone, seat 1 a person on its turn (so "you"),
## seat 3 a CPU; every other tip seen, the hit record set, the check run.
func _hit_tip(hit: Array) -> String:
	await table_at("iphone", 0, [4, 5, 1])
	h.s.seats[2].cpu = true
	if can_tap("ready"):   # the table may open on the turn already
		tap("ready")
	await frames()
	h.tips = true
	h.tips_seen = {}
	for k in TableScreen.TIPS:
		if k != "hit":
			h.tips_seen[k] = true
	h.tip_hit = hit
	h._tip_check()
	var words := ""
	if h.tip_strip != null and is_instance_valid(h.tip_strip):
		for l in h.tip_strip.find_children("*", "Label", true, false):
			words += l.text
	return words.replace("\n", " ")


## Ben's card "Your Strike took 50 (Rec.)" (session #15): the hit tip names seats the way the result lines do, never a
## Sin: your own Strike on Player 2, "Your Strike took 50 from Player 2."; a CPU's (seat 3) on you, "Player 3’s Strike
## took 50 from you."; the second sentence stays.
func test_hit_tip_names() -> void:
	var own: String = await _hit_tip([0, "strike", 1, -50])
	check("hit tip, your own Strike: ‘%s’" % own, own == "Your Strike took 50 from Player 2. A hit flashes the window and the score.")
	var cpu: String = await _hit_tip([2, "strike", 0, -50])
	check("hit tip, a CPU’s Strike on you: ‘%s’" % cpu, cpu == "Player 3’s Strike took 50 from you. A hit flashes the window and the score.")
	for sn in ["Wrath", "Greed", "Lust", "Envy", "Pride", "Gluttony", "Sloth"]:
		check("hit tip names no Sin (%s)" % sn, not own.contains(sn) and not cpu.contains(sn))
	TableScreen.fake_device = ""


## A table on the iPhone, seat 1 (sins[0]) on its turn in round 2, the round abilities open (so the awakening plays),
## tips on with every tip but the abilities tip seen; the awakening run to its end. Returns the tip up then.
func _awaken_table(sins: Array) -> String:
	DirAccess.remove_absolute(TableScreen.settings_path)
	TableScreen.rules_over = {"abilities_round": 2}
	await table_at("iphone", 0, [4, 5, 1], sins, func(): h.s.round_number = 2)
	h.tips = true
	h.tips_seen = {}
	for k in TableScreen.TIPS:
		if k != "awaken":
			h.tips_seen[k] = true
	for i in 120:
		if h.btn.has("awaken_ok") and is_instance_valid(h.btn.awaken_ok) and h.btn.awaken_ok.is_visible_in_tree():
			h.btn.awaken_ok.pressed.emit()
		if h.awaken_state == "done" or h.tip_key != "":
			break
		await process_frame
	await frames()
	return h.tip_key


## Ben's cards "Show it after the roll (Rec.)" and "When buttons light (Rec.)" (session #15): the abilities tip ("Abilities
## are open ...") shows the first time one of the turn player's own ability buttons is lit, not on the round alone.
## Wrath (Spark and Strike need a roll): none before the roll, the tip after it. Pride (Hubris is used before the roll):
## the tip before the roll.
func test_awaken_tip_lit() -> void:
	var was_over: Dictionary = TableScreen.rules_over
	var before: String = await _awaken_table(["wrath", "lust", "gluttony", "pride"])
	check("awaken tip, Wrath before the roll: none (%s; awaken %s, phase %s)" % [before, h.awaken_state, h.s.phase], before == "" and h.awaken_state == "done" and h.s.phase == Rules.FATE)
	tap("roll")
	for i in 240:
		if h.tip_key != "":
			break
		await process_frame
	var lit: bool = ["spark", "strike"].any(func(k): return h.btn.has(k) and is_instance_valid(h.btn[k]) and h.btn[k].is_visible_in_tree() and not h.btn[k].disabled)
	check("awaken tip, Wrath after the roll: the tip (%s; a button lit %s, phase %s)" % [h.tip_key, lit, h.s.phase], h.tip_key == "awaken" and lit)
	check("... in its words (%s)" % (str(h.tip_strip.get_meta("words")) if h.tip_strip != null else ""), h.tip_strip != null and str(h.tip_strip.get_meta("words")) == "You can now use one ability a turn. Tap an ability to arm it, or tap a Sin’s window to read about that Sin.")
	h._tip_close()
	var pride: String = await _awaken_table(["pride", "lust", "gluttony", "wrath"])
	var hub: bool = h.btn.has("hubris") and is_instance_valid(h.btn.hubris) and h.btn.hubris.is_visible_in_tree() and not h.btn.hubris.disabled
	check("awaken tip, Pride before the roll with Hubris lit: the tip (%s; Hubris lit %s, phase %s)" % [pride, hub, h.s.phase], pride == "awaken" and hub and h.s.phase == Rules.FATE)
	h._tip_close()
	h.tips = false
	TableScreen.rules_over = was_over
	TableScreen.fake_device = ""


## Ben's cards "In the empty space (Rec.)" (session #15) and "Shorter, one line (Recommended)" (session #17): the pick
## tip says "Pick a player, or tap Cancel." on one line, in the main button's frame under the ability buttons (empty
## while a player is picked), inside the safe area, over no visible button; on the four phones at 2, 3 and 4 players,
## Wrath's Strike armed after the roll, at the phone's 1080 units (table_at).
func test_pick_tip_place() -> void:
	var was_over: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {"abilities_round": 1}
	for dev in PHONES:
		for n in [2, 3, 4]:
			DirAccess.remove_absolute(TableScreen.settings_path)
			await table_at(dev, 0, [4, 5, 1], ["wrath", "lust", "gluttony", "pride"].slice(0, n))
			tap("roll")
			for i in 200:
				if can_tap("strike"):
					break
				await process_frame
			h.tips = true
			h.tips_seen = {}
			for k in TableScreen.TIPS:
				if k != "ability":
					h.tips_seen[k] = true
			tap("strike")
			await frames()
			var tag := "%s %dp" % [dev, n]
			if h.tip_key != "ability" or h.tip_strip == null:
				check("pick tip %s: shown (%s)" % [tag, h.tip_key], false)
				continue
			var k: float = h.pt_k
			var l: Label = h.tip_strip.get_child(0)
			var r: Rect2 = h.tip_strip.get_global_rect()
			var r_pt := Rect2((r.position - h.global_position) / k, r.size / k)
			var row_foot := 0.0
			var over := []
			for key in h.btn:
				var b = h.btn[key]
				if b == null or not is_instance_valid(b) or not (b is Control) or not b.is_visible_in_tree() or b.size.y > h.size.y * 0.9:
					continue
				var br: Rect2 = b.get_global_rect()
				var b_pt := Rect2((br.position - h.global_position) / k, br.size / k)
				if b_pt.end.y <= h.lay.bottom.position.y + 0.5:
					row_foot = maxf(row_foot, b_pt.end.y)
				if b_pt.intersects(r_pt.grow(-0.5)):
					over.append(key)
			check("pick tip %s: the words ‘%s’ on %d line(s)" % [tag, l.text.c_escape(), l.get_line_count()], l.text == "Pick a player, or tap Cancel." and l.get_line_count() == 1)
			check("pick tip %s: top %.1f at the main button frame’s top %.1f, under the ability row’s foot %.1f" % [tag, r_pt.position.y, h.lay.bottom.position.y, row_foot], absf(r_pt.position.y - h.lay.bottom.position.y) <= 0.5 and r_pt.position.y >= row_foot)
			check("pick tip %s: inside the safe area (foot %.1f of %.1f, sides %.1f to %.1f of %.1f)" % [tag, r_pt.end.y, h.lay.h, r_pt.position.x, r_pt.end.x, h.lay.w], r_pt.end.y <= h.lay.h + 0.5 and r_pt.position.x >= -0.5 and r_pt.end.x <= h.lay.w + 0.5)
			check("pick tip %s: over no visible button (%s)" % [tag, str(over)], over.is_empty())
			h._tip_close()
			h.tips = false
	TableScreen.rules_over = was_over
	TableScreen.fake_device = ""


## Ben's cards "Gaps use all room (Rec.)" (session #15) and "Build it, rewrite rule (Recommended)" (session #19): a plate
## too narrow for its words at the widest spacing closes its gaps only by the pixels it is short (name to score first,
## then crown to name, then the inset), never under the last step's 4, 2 and 4 pt; so the leader's name and score fill
## the plate's inside to within the 3 px the code keeps in hand (_plate_room's 2 px and the name's own 1 px), unless every
## gap is at its widest. On the four phones at the phone's 1080 units (table_at), P2 the leader (not on its turn) at
## 1040 and at 9990.
func test_crown_plate_gaps() -> void:
	var mx: Array = TableScreen.PLATE_WIDE
	var mn: Array = TableScreen.PLATE_TIGHT
	for dev in PHONES:
		for score in [1040, 9990]:
			await table_at(dev, 0, [4, 5, 1], ["wrath", "lust", "gluttony", "pride"], func(): Rules.add_points(h.s, 1, score - 830))
			await frames()
			var tag := "%s P2 at %d" % [dev, score]
			var plate: PanelContainer = null
			for n in h.find_children("*", "PanelContainer", true, false):
				if n.is_visible_in_tree() and n.has_meta("plate_step") and bool(n.get_meta("leader", false)):
					plate = n
			if plate == null:
				check("crown plate %s: the leader's plate found" % tag, false)
				continue
			var nr: HBoxContainer = plate.get_child(0)
			var who: HBoxContainer = nr.get_child(0)
			var sb: StyleBox = plate.get_theme_stylebox("panel")
			var side: float = sb.get_margin(SIDE_LEFT)
			var gap: int = nr.get_theme_constant("separation")
			var crown_gap: int = who.get_theme_constant("separation")
			var left: float = plate.size.x - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT) - nr.get_combined_minimum_size().x
			# the turn screen's own rounding (px while pt_on): px called here, after the draw, uses the other scale
			var P := func(v): return int(round(float(v) * h.pt_k))
			var at_max: bool = gap == P.call(mx[0]) and crown_gap == P.call(mx[1]) and side == P.call(mx[2])
			var what := "gap %d px, crown gap %d, inset %.0f, %.1f px left over (pt_k %.3f)" % [gap, crown_gap, side, left, h.pt_k]
			check("crown plate %s: the words fit (%s)" % [tag, what], left >= -0.5)
			check("crown plate %s: never under 4, 2 and 4 pt (%s)" % [tag, what], gap >= P.call(mn[0]) and crown_gap >= P.call(mn[1]) and side >= P.call(mn[2]))
			check("crown plate %s: the gaps use the room (%s)" % [tag, what], at_max or left <= 3.0)
	TableScreen.fake_device = ""


## Ben's cards "4 pt between ink (Rec.)" (session #15) and "Build 4 pt (Recommended)" (session #20): on the ability card,
## where the cost goes under the ability's name, the name's ink and the cost's ink are 4 pt apart (within half a pixel),
## both inside the 44 pt header. Wrath's Strike and Sloth's Aura, the player in the lead so the cost shows (not FREE):
## P2 and P4 are lowered, because raising the player past the win or to 700 would make them free.
## On the four phones at the phone's 1080 units (table_at). The ink is the glyphs' outlines (TableScreen._ink_rect).
func test_header_ink_gap() -> void:
	var was_over: Dictionary = TableScreen.rules_over
	TableScreen.rules_over = {"abilities_round": 1}
	for dev in PHONES:
		for pair in [["wrath", "strike"], ["sloth", "aura"]]:
			await table_at(dev, 0, [4, 5, 1], [pair[0], "lust", "gluttony", "pride"], func(): Rules.add_points(h.s, 0, -100); Rules.add_points(h.s, 1, -300); Rules.add_points(h.s, 3, -100))
			tap("roll")
			for i in 200:
				if can_tap(pair[1]):
					break
				await process_frame
			tap(pair[1])
			await frames()
			var tag := "%s %s" % [dev, pair[1]]
			var title: Label = null
			var badge: Label = null
			var head: Control = null
			for n in h.find_children("*", "Control", true, false):
				if not n.is_visible_in_tree():
					continue
				if n.has_meta("target_title"):
					title = n
				elif n.has_meta("target_badge"):
					badge = n
				elif n.has_meta("target_head"):
					head = n
			if title == null or badge == null or head == null:
				check("header %s: the title, the cost and the header found" % tag, false)
				continue
			check("header %s: the cost ‘%s’ under the name ‘%s’" % [tag, badge.text, title.text], badge.text == {"strike": "50 POINTS", "aura": "30 POINTS · YOU GAIN 10"}[pair[1]] and not bool(title.get_parent().get_meta("badge_beside", true)))
			var k: float = h.pt_k
			var ti: Rect2 = h._ink_rect(title)
			var bi: Rect2 = h._ink_rect(badge)
			var t_top: float = title.global_position.y + ti.position.y
			var t_foot: float = title.global_position.y + ti.end.y
			var b_top: float = badge.global_position.y + bi.position.y
			var b_foot: float = badge.global_position.y + bi.end.y
			var hr: Rect2 = head.get_global_rect()
			var gap: float = (b_top - t_foot) / k
			# the gap moves in whole pixels, so it lands within half a pixel of 4 pt (the plan's ±0.5 pt let 3.53 pass)
			check("header %s: 4 pt between the name's ink and the cost's, within half a pixel (%.2f pt, %.2f px from 4 pt; pt_k %.3f)" % [tag, gap, (gap - 4.0) * k, k], absf(gap - 4.0) * k <= 0.5 + 0.01)
			check("header %s: both inside the 44 pt header (ink %.1f to %.1f pt from its top, header %.1f pt)" % [tag, (t_top - hr.position.y) / k, (b_foot - hr.position.y) / k, hr.size.y / k], t_top >= hr.position.y and b_foot <= hr.end.y and absf(hr.size.y / k - 44.0) <= 0.5)
			tap("back")
			await frames()
	TableScreen.rules_over = was_over
	TableScreen.fake_device = ""

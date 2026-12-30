## Fit-every-size layout plan, phase 1, step 2 (docs/RECEIPTS.md "#52"): the fit check. One meaning of "fits" for the
## whole game, at every test size in TableScreen.DEVICES (Duo folded and open and the iPads included), on every page and
## card the test walks reach:
##   - the rules the turn screen's size walk already holds (test_all_sizes, tests/table_core_test.gd): every piece inside
##     the safe area (layout_problems says "off screen" for outside the safe area), no words cut off, nothing clipped by
##     its box, buttons 44 pt or more each way, text 13 pt or more, sentences 16 pt or more, at most 5 sizes, one plate form
##     (type_problems);
##   - one new rule: no picture drawn with unequal width and height scale (stretch_problems below);
##   - #66: nothing in the folded Duo's camera corner, no die's tag under the hint (table_base.gd corner_problems, tag_problems).
##   - a list, never a failure: every picture drawn over SOFT_AT times its own pixels at a size (soft_look below; plan
##     "#56" step 2b, Ben's card, 2026-12-21, "Add it (Recommended)"), in build/fit/soft_report.txt; what to do about each
##     is Ben's (step 3b).
## In the normal run since #80 (Ben's card, 2026-12-23, "Add it (Recommended)"): tests/fit_*_test.gd walk the supported
## sizes, a few each so no file runs long. Left out: the 500 x 500 iPad
## window. The SE is no longer a test size (Ben, 2026-12-23: "Drop it (Recommended)"). This file by itself walks every size and stays a report.
## Exit 1 when anything is listed. The list: build/fit/fit_report.txt (build/ is git-ignored).
## godot --headless --path . --script res://tests/fit_check.gd [-- size=<device>] [plant=1]
##   size=: one size only. plant=1: puts a 30 pt button in the safe area's right edge strip, a stretched picture and a
##   screen-edge fill over the page holding 10 pt words (as the practice coach card sits) on the first page, at one size,
##   and fails unless the check lists each one under its rule (4 lines: the button twice; proof that the check can fail).
##   For the soft list: a 20 px picture drawn 80 pt wide must be listed at 12 times its pixels, one drawn at its own must not.
extends "res://tests/table_base.gd"

const Pieces = preload("res://ui/table/pieces.gd")
const SinLive = preload("res://ui/sin_live.gd")
const Practice = preload("res://ui/practice.gd")
const SoftLight = preload("res://ui/soft_light.gd")
const Room = preload("res://ui/room.gd")
const MatchSave = preload("res://ui/match_save.gd")

## Width scale over height scale may differ from 1 by this much before a picture counts as stretched: 1%, about 3 px
## across a full-width picture on a 1080 px wide screen.
const STRETCH_TOL := 0.01
## The places in ui/ (the unused dice screen apart) that paint a picture from code, by count: the stretch rule measures
## each one by its class (_Arch, _Held, the dice, Kit.Shine, Kit.Piece). A new one is not measured until it is added
## below, so the check fails until this count is brought up to date.
## #87: 13 became 22. Six are ui/soft_light.gd's: lights made in code, not pictures (as gradients are not), and its wisp,
## tail and pill middle are drawn long on purpose; _static_problems holds that they are made in code and square. Three
## are painted polygons, not counted before: the kit's tiled wood, a moment's gradient band (no picture) and the thrown
## die (_Throw), whose pictures turn in space on its faces and are square to the table when it lands. Not measured: the
## Master's carved dice (art/runtime/dice/1-6.png), 2 to 3% wider than tall and painted into a square since Stage 8b
## (HANDOFF.md, Open work, #87).
## #138: 23. The studio logo (ui/studio_logo.gd): tests/studio_logo_test.gd holds that none of its pictures is stretched.
## #140: 25. The final round's roses and chains (pieces.gd _Roses, _Chains), measured in stretch_problems.
## #144: 26. The old leader's falling roses (ui/table/overtake.gd _Falling): tests/overtake_test.gd test_words holds that they
## start in their picture's own shape; as they wilt they flatten by 5% on purpose, as in the approved clip.
const PAINTERS := 26
## A picture drawn over this many times its own pixels goes on the soft list (plan "#56" step 2b).
const SOFT_AT := 1.25
## The device's own pixels a point: 3 on the iPhones and the Duo (Ben's reading, docs/RECEIPTS.md "#51"), these at 2.
const PX_PT := {"mini_p": 2.0, "mini_half": 2.0, "pro_p": 2.0, "pro_half": 2.0, "pro_third": 2.0, "ipad": 2.0}

var only_size := ""
var file_as := ""       # a tests/fit_*_test.gd: its own name, for its settings, saves and report
var plant := false
var report := {}        # device -> {screen name: [problems]}
var screens := {}       # device -> screens looked at
var looked := {}        # device -> the names of the screens looked at, in order
var soft := {}          # picture -> device -> its softest drawing: {x: times its own pixels, px: drawn size, own: its size, who, at: screen}
var dev := ""
var turn_look := false  # the screen looked at is a turn-screen state (v2_states): it must be the v2 turn screen


func _initialize() -> void:
	TableScreen.still = true
	file_as = own_name()
	TableScreen.settings_path = "user://fit_check%s_settings.cfg" % file_as
	MatchSave.path = "user://fit_check%s_match.json" % file_as
	Practice.practice_path = "user://fit_check%s_practice.json" % file_as
	TableScreen.rules_over = {"abilities_round": 1}   # as run() sets it for the table tests
	for a in OS.get_cmdline_user_args():
		if a.begins_with("size="):
			only_size = a.substr(5)
		if a == "plant=1":
			plant = true
	_wipe()
	var t0 := Time.get_ticks_msec()
	if plant:
		await _plant_proof()
	else:
		var static_probs := _static_problems()
		var sizes: Array = own_sizes() if only_size == "" else [only_size]
		for d in sizes:
			var t1 := Time.get_ticks_msec()
			await walk(d)
			print("fit_check: %s: the Sin pick's portrait is at least %.0f points wide" % [d, pick_w.get(d, 0.0)])
			print("fit_check: %s: %d plates, %d ribbons, %d band cards measured" % [d, parts_seen.plates, parts_seen.ribbons, parts_seen.bands])
			if parts_seen.values().has(0):
				check("fit check: %s shows plates, ribbons and band cards to measure %s" % [d, str(parts_seen)], false)
			parts_seen = {"plates": 0, "ribbons": 0, "bands": 0}
			print("fit_check: %s done, %d screens, %d with problems, %.0f s" % [d, screens[d], report[d].size(), (Time.get_ticks_msec() - t1) / 1000.0])
		_write(static_probs, (Time.get_ticks_msec() - t0) / 1000.0)
		_write_soft()
		var listed := static_probs.size()
		for d in report:
			listed += report[d].size()
		check("fit check: nothing listed at %d size(s) (%d screen(s) or static item(s) with problems; build/fit/fit_report.txt)" % [report.size(), listed], listed == 0)
	TableScreen.fake_device = ""
	_wipe()
	print("fit_check: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


var pick_w := {}   # size -> the narrowest Sin pick portrait seen, points


## What a tests/fit_*_test.gd sets for itself: the sizes it walks and its files' name (the whole list and none here).
func own_sizes() -> Array:
	return TableScreen.DEVICES.keys()


func own_name() -> String:
	return ""


func _wipe() -> void:
	for f in [TableScreen.settings_path, MatchSave.path, Practice.practice_path]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


# ---- the walk: every screen at one size

func walk(d: String) -> void:
	dev = d
	report[d] = {}
	screens[d] = 0
	looked[d] = []
	# the turn screen's states (the size walk's own list)
	turn_look = true
	await v2_states(d, look, true)
	turn_look = false
	# every page and state of the pages walk (pb_at below records them here)
	await pb_pages(d)
	await _extra(d)
	await _practice(d)
	TableScreen.fake_device = ""


## pb_pages calls pb_at at each page: here it is this check's look.
func pb_at(name: String) -> void:
	await look(name)


## The screens neither walk reaches: setup at 1 to 3 people, the ledger and seat cards, a CPU match.
func _extra(d: String) -> void:
	TableScreen.fake_device = d
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(d))
	for n in [2, 3, 1]:
		tap("people%d" % n)
		await look("setup, %d %s" % [n, "person" if n == 1 else "people"])
	await table_at(d, 0, [6, 5, 4, 2, 1])
	tap("roll")
	tap("buy")
	tap("ledger_open")
	await look("ledger card")
	tap("ledger_close")
	tap("sin1")
	await look("seat card")
	TableScreen.fake_device = d
	await screen([4, 4, 1], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(d))
	h.start_cpu_match([0])
	h._refresh()
	await look("CPU match, first screen")
	if can_tap("ready"):
		tap("ready")
		await look("CPU match, your turn")


## The practice match from its start, played by taps as a learner would (tests/practice_test.gd's play()), looked at on
## every step it shows.
func _practice(d: String) -> void:
	TableScreen.fake_device = d
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(d))
	h.start_practice()
	await frames()
	var pr = h.practice
	var seen := {}
	for n in 4000:
		if h.practice == null or not is_instance_valid(pr):
			break
		var id: String = pr.step_id()
		if id == "" or id == "end" and h.s.phase == Rules.OVER:
			break
		var st: Dictionary = pr.steps[pr.at]
		if str(st.kind) != "card" or pr.card == null:
			if can_tap("awaken_ok"):
				if not seen.has(id + " awaken"):
					seen[id + " awaken"] = true
					await look("practice, %s (the awakening card)" % id)
				# #94: the practice taps a rival's card away itself (ui/practice.gd), on a slow machine while it is looked at;
				# the learner's stays up until Continue, so one that has gone still fails here
				if can_tap("awaken_ok") or h.s.turn == Practice.ME:
					tap("awaken_ok")
			await _game_wait(0.1)   # a rival's turn plays on the game's clock
			continue
		if not seen.has(id):
			seen[id] = true
			await look("practice, %s" % id)
			_card_clear(d, id)
		if st.get("read", false):
			pr.tapped()
		else:
			match id:
				"s02", "s12", "s16", "s20", "s26a", "s32":
					tap("roll")
				"s05":
					tap("buy")
				"s08", "s15", "s19", "s22b", "s28", "s33c":
					tap("pass")
				"s13":
					tap("feast")
				"s14":
					tap("confirm")
				"s24":
					tap("choose_points")
				"s26":
					tap("bite")
				"s27", "s33b":
					tap("pick0")
				"s33":
					tap("pass")
				_:
					check("fit check %s, practice: a step the driver knows (%s)" % [d, id], false)
					break
		await process_frame
		await process_frame
	if h.s != null and h.s.phase == Rules.OVER:
		await look("practice, the win page")


## #117: the coach card covers nothing it lights. win_small (a 500 x 500 iPad window) has no room for two of them.
func _card_clear(d: String, id: String) -> void:
	var pr = h.practice
	if pr == null or pr.card == null or d == "win_small" and id in ["s03", "s22"]:
		return
	for r in pr.lit_rects:
		var over: Rect2 = pr.card.get_rect().intersection(r)
		if over.size.x > 1.0 and over.size.y > 1.0:
			check("fit check %s, practice %s: the card covers %.0f points of what it lights" % [d, id, over.size.y / h.pt_k], false)


## layout_problems skips a screen-edge fill (meta "bleed", menus.gd _bleed) and everything in it, since the fill reaches
## past the safe area on purpose. Some hold pages: the practice layer (cpu_practice.gd start_practice) holds the coach
## card, which no size test had reached. Here what is inside every shown fill is held to the same rules (a fill inside
## it is skipped again, as layout_problems does). Kept in this file, not in tests/table_base.gd, so the suite's checks
## do not change in a report-only step.
## A piece in a fill that covers exactly the whole screen (the practice's dimmer and backdrops) is a fill as well: not
## listed, its contents still walked.
func _inside_bleeds() -> Array:
	var out := []
	var whole: Rect2 = (h.get_parent() as Control).get_global_rect() if h.get_parent() is Control else Rect2(Vector2.ZERO, h.get_viewport_rect().size)
	for c in h.find_children("*", "Control", true, false):
		if c.has_meta("bleed") and c.is_visible_in_tree() and c.get_child_count() > 0:
			var got := []
			# 44 of the device's own points: a card over the match has its own size, and on an iPad held sideways the match is
			# drawn larger than that (2026-12-29)
			_walk(c, Rect2(h.global_position, h.size), minf(h.pt(44), 44.0 * h.real_k) - 1.0, got)
			# the lines of the pieces that cover the whole screen, to the hundredth (#80: 751.0001 for 751 on the sideways iPad)
			var fill_lines := []
			for f in c.find_children("*", "Control", true, false):
				var fr: Rect2 = f.get_global_rect()
				if (fr.position - whole.position).abs() <= Vector2.ONE * 0.01 and (fr.end - whole.end).abs() <= Vector2.ONE * 0.01:
					fill_lines.append(" off screen %s" % str(fr))
			for p in got:
				if not fill_lines.any(func(l): return p.ends_with(l)):
					out.append(p)
	return out


## type_problems reads only the card or page on top (top_root). The practice layer and the CPU-turn player are
## screen-edge fills placed over the turn screen, under every card (cpu_practice.gd start_practice, _ensure_cpu_play):
## the coach card's words sit in one, beside the page, not in it. Here every shown fill drawn over the root (its
## ancestor under the table screen comes later in the draw order) is read by the same rules, and the font sizes are
## counted over the root and those fills together, as one screen.
func _type_problems_shown() -> Array:
	var root: Control = top_root()
	var out: Array = []
	var fills: Array = _fills_over(root)
	for p in type_problems(root):
		if not (p as String).contains(" font sizes "):
			out.append(p)
	for fl in fills:
		for p in type_problems(fl):
			var s: String = p
			if not s.contains(" font sizes ") and not s.begins_with("plates mix"):
				out.append(s)
	# guard: the practice layer, when shown under no card, must be read by one of the two paths; if it is ever moved
	# somewhere neither reaches, its words would go unchecked without a sound
	var pr = h.practice
	if pr != null and is_instance_valid(pr) and pr.is_visible_in_tree() and root == h.view_root and not (root.is_ancestor_of(pr) or fills.has(pr)):
		out.append("the practice layer is shown but its words are not read (fit_check.gd _fills_over)")
	var sizes := {}
	for n in [root] + fills:
		for c in (n as Node).find_children("*", "Control", true, false):
			if not c.is_visible_in_tree():
				continue
			var txt := ""
			if c is Label or c is Button:
				txt = c.text
			if txt.strip_edges() == "":
				continue
			sizes[snappedf(c.get_theme_font_size("font_size") / h.pt_k, 1.0)] = true   # as type_problems counts them
	if sizes.size() > 5:
		out.append("%d font sizes %s%s" % [sizes.size(), str(sizes.keys()), "" if fills.is_empty() else " (the page and the layer over it together)"])
	return out


## The shown screen-edge fills drawn over root and not inside it, a fill inside another left to its outer one.
func _fills_over(root: Control) -> Array:
	var out := []
	var root_i: int = _under_h(root).get_index()
	for c in h.find_children("*", "Control", true, false):
		if not c.has_meta("bleed") or not c.is_visible_in_tree() or c.get_child_count() == 0:
			continue
		if root.is_ancestor_of(c) or c == root or _under_h(c).get_index() <= root_i:
			continue
		var inner := false
		for o in out:
			if (o as Node).is_ancestor_of(c):
				inner = true
		if not inner:
			out.append(c)
	return out


func _under_h(n: Node) -> Node:
	while n.get_parent() != h:
		n = n.get_parent()
	return n


## Left as it is by Ben's card (#55, on the hit badges: "Leave it, exempt (Recommended)"): the words on a window a hit can
## land on ("You +50, P1 −50") reach a little past the window's sides. Every other line about a badge still counts.
func _exempt(p: String) -> bool:
	return p.begins_with("badge ") and p.contains(" wider than its window ")


## Records every problem of the screen now under this name.
func look(name: String) -> void:
	await frames()
	screens[dev] += 1
	looked[dev].append(name)
	soft_look(name)
	var p: Array = (layout_problems() + _inside_bleeds()).filter(func(q): return not _exempt(q)) + _type_problems_shown() + stretch_problems() + corner_problems(dev)
	if turn_look:   # the hint is on show there
		p += tag_problems()
	if turn_look and not h.v2_on:
		p.append("not the v2 turn screen")
	# #80: a card that must show whole does not scroll (its last lines would be cut with nothing said)
	if h.seat_card.visible and h.seat_fit.get("scrolls", false):
		p.append("the seat card scrolls: %.0f of %.0f pt" % [h.seat_fit.need, h.seat_fit.room])
	if h.sin_card.visible and h.sin_sheet_fit.get("scrolls", false):
		p.append("the Sin card scrolls: %.0f of %.0f pt" % [h.sin_sheet_fit.need, h.sin_sheet_fit.room])
	p += _menu_and_pick() + _seats_and_band()
	if not p.is_empty():
		report[dev][name] = p


## #80: the main menu's links are three taps side by side, none over another; the Sin pick's portrait is the page's
## subject and keeps a least width (the words' column must not squeeze it).
const PICK_LEAST := 120.0
const LINK_KEYS := ["main_rules", "last_log", "settings"]


func _menu_and_pick() -> Array:
	var out := _token_words()
	if h.main_menu.visible and LINK_KEYS.all(func(k): return h.btn.has(k)):   # an over-card on the menu may take its buttons out
		for i in LINK_KEYS.size():
			for j in range(i + 1, LINK_KEYS.size()):
				var both: Rect2 = h.btn[LINK_KEYS[i]].get_global_rect().intersection(h.btn[LINK_KEYS[j]].get_global_rect())
				if both.size.x > 0.5 and both.size.y > 0.5:
					out.append("the menu's links %s and %s lie over each other by %.0f px" % [LINK_KEYS[i], LINK_KEYS[j], both.size.x])
	if h.pick_card.visible:
		var w := pick_width()
		pick_w[dev] = minf(w, pick_w.get(dev, w))
		if w < PICK_LEAST:
			out.append("the Sin pick's portrait is %.0f points wide, under %.0f" % [w, PICK_LEAST])
	return out


## #83: three faults the folded Duo sideways showed and nothing listed (docs/RECEIPTS.md "#81"): a seat's plate that shows
## less than its whole tag, a ribbon wider than its seat's column, and a band card's tiles wider than the band.
var parts_seen := {"plates": 0, "ribbons": 0, "bands": 0}


func _seats_and_band() -> Array:
	var out := []
	if not h.v2_on or h.view_root == null or not h.view_root.is_visible_in_tree():
		return out
	for i in mini(h.panels.size(), h.s.seats.size()):
		var plate = h.panels[i].get("plate")
		if is_instance_valid(plate) and plate.is_visible_in_tree():
			for l in plate.find_children("*", "Label", true, false):
				if l == plate.get_meta("points"):
					continue
				parts_seen.plates += 1
				var words: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				if not [h.seat_tag(i), h.seat_name(i).to_upper()].has(l.text) or words > l.size.x + 1.0:
					out.append("seat %d's plate cuts its name: ‘%s’ for ‘%s’, %.1f px of words in %.1f" % [i + 1, l.text, h.seat_tag(i), words, l.size.x])
	for rb in h.view_root.find_children("*", "PanelContainer", true, false):
		if rb.has_meta("ribbon") and rb.has_meta("label") and not rb.has_meta("strip") and rb.is_visible_in_tree():   # the ribbon itself (its strip carries the words too)
			parts_seen.ribbons += 1
			var col_w: float = h.lay.cols[0].column.size.x   # one width for every seat
			if rb.size.x > col_w * h.pt_k + 1.0:
				out.append("the ribbon ‘%s’ is %.1f points wide in a %.1f column" % [rb.get_meta("ribbon"), rb.size.x / h.pt_k, col_w])
	for card in h.view_root.find_children("*", "VBoxContainer", true, false):
		if not card.has_meta("band_card") or not card.is_visible_in_tree():
			continue
		parts_seen.bands += 1
		var tiles: Control = card.get_child(card.get_child_count() - 1)
		var need: float = tiles.get_combined_minimum_size().x
		var room: float = h._band_rect().size.x * h.pt_k
		if need > room + 2.0 * tiles.get_child_count():   # each tile and each gap is rounded up to a whole pixel
			out.append("the band card's tiles are %.1f points wide in a %.1f band" % [need / h.pt_k, room / h.pt_k])
	return out


## #80: a token's words stay on its wood, clear of the rim at each end ("Superiority" ran over it sideways).
const WOOD_CLEAR := 1.5


func _token_words() -> Array:
	var out := []
	for b in h.find_children("*", "Button", true, false):   # a button with its own words on a pill (Cancel, Menu, Pick)
		if b.is_visible_in_tree() and b.text != "" and str(b.get_meta("piece", "")).begins_with("pill_"):
			var ww: float = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
			# (a button is never narrower than its words and its rims, so the words need clear wood too: they touched the rim)
			var past: float = ww + 2.0 * (TableScreen.Kit.wood(b.get_meta("piece"), b.size.y) + WOOD_CLEAR * h.pt_k) - b.size.x
			if past > 1.0:
				out.append("the button ‘%s’ is %.1f points too narrow for clear wood beside its words" % [b.text, past / h.pt_k])
	if h.token_row == null or not is_instance_valid(h.token_row) or not h.token_row.is_visible_in_tree():
		return out
	for b in h.token_row.get_children():
		if b.has_meta("lettering"):
			var over: float = b.get_meta("lettering").get_combined_minimum_size().x + 2.0 * h.token_wood(b) - b.size.x
			if over > 1.0:
				out.append("the token %s's words run %.1f points over its rim" % [b.get_meta("key", "?"), over / h.pt_k])
	return out


## The width in points of the portrait on the Sin pick's page now (0: none found, which the rule lists).
func pick_width() -> float:
	var a := _pick_art()
	return a.size.x / h.pt_k if a != null else 0.0


func _pick_art() -> Control:
	for c in h.pick_pages[h._pick_i()].get_children():
		if "live_sin" in c and c.live_sin != "":
			return c
	return null


# ---- the new rule: no picture drawn with unequal width and height scale

## Every picture drawn on the screen now whose width and height are scaled by different amounts. Measured: picture
## nodes (TextureRect, TextureButton) by their stretch mode, size and global scale (a room view is measured against its
## viewport's size); a Sprite2D by its global scale; the code that paints a picture into a box (the Sin
## window, the held Master, the dice) by the box against the picture. Sliced art (the kit's frames and pills, the
## shine) is stretched along its middle by design: only its ends are measured, which keep their shape unless the box is
## narrower than both ends. Gradients are not pictures.
func stretch_problems() -> Array:
	var out := []
	for c in h.find_children("*", "", true, false):
		if not _shown(c):
			continue
		if c is TextureRect:
			_measure(out, c, c.texture, c.size, c.get_global_transform().get_scale(), c.stretch_mode == TextureRect.STRETCH_SCALE)
		elif c is TextureButton:
			var tb_tex: Texture2D = c.texture_normal
			_measure(out, c, tb_tex, c.size, c.get_global_transform().get_scale(), c.ignore_texture_size and c.stretch_mode == TextureButton.STRETCH_SCALE)
		elif c is Sprite2D:
			_measure(out, c, c.texture, Vector2.ONE, c.get_global_transform().get_scale(), false)
		elif c is Pieces._Arch:
			if not c.outline_only:
				_measure(out, c, _arch_tex(c), c.size, c.get_global_transform().get_scale(), true)
		elif c is Pieces._Held:
			_measure(out, c, c.tex, c.size, c.get_global_transform().get_scale(), true)
		elif c is Pieces._Roses:
			_measure(out, c, c.PIC, c.drawn().size, c.get_global_transform().get_scale(), true)
		elif c is Pieces._Chains:
			_measure(out, c, c.PIC, c.size, c.get_global_transform().get_scale(), true)
		elif c is Pieces._Face:
			_measure(out, c, h.PLAYER_DICE[0], Vector2.ONE, c.get_global_transform().get_scale(), false)
		if c is Kit.Shine and c.tex != null:
			_ends(out, c, c.tex, c.size, c.cap_px, 0.0)
		if c is Control and (c is Button or c is Panel or c is PanelContainer):
			for sb_name in (["normal"] if c is Button else ["panel"]):
				var sb: StyleBox = c.get_theme_stylebox(sb_name)
				if sb is Kit.Piece and sb.tex != null and sb.panel_k <= 0.0 and sb.slim <= 0.0:
					_ends(out, c, sb.tex, c.size, minf(sb.cap_px, sb.tex.get_size().x * 0.5), sb.inner)
	return out


# ---- the soft list: pictures drawn larger than their own pixels

## Every picture drawn on the screen now, in the device's own pixels against the picture's. The screen under test is 1080
## units wide whatever the device, so a unit is w * PX_PT / 1080 of its pixels; inside the room's viewport a unit is one
## of the viewport's pixels, brought to the screen by the room's own width over the viewport's. Where a picture's two
## ways are scaled differently the larger counts. Sliced art counts by its corners or ends and its wood (what stretches
## along its length by design does not). Gradients, and a viewport's picture (drawn at the screen's pixels, Room.fit),
## are left out.
func soft_look(at: String) -> void:
	for c in h.find_children("*", "", true, false):
		if not _shown(c):
			continue
		var u: float = _device_px(c)
		if u <= 0.0:
			continue
		if c is Room:
			_soft_room(c, at)
		if c is TextureRect:
			_soft(c, c.texture, _drawn(c), u, at)
		elif c is TextureButton:
			_soft(c, c.texture_normal, c.size, u, at)
		elif c is Sprite2D:
			_soft(c, c.texture, c.get_rect().size, u, at)
		elif c is Pieces._Arch:
			if not c.outline_only:
				_soft(c, _arch_tex(c), c.size, u, at)
		elif c is Pieces._Held:
			_soft(c, c.tex, c.size, u, at)
		elif c is Pieces._Roses:
			_soft(c, c.PIC, c.drawn().size, u, at)
		elif c is Pieces._Chains:
			_soft(c, c.PIC, c.size, u, at)
		elif c is Pieces._Face:
			_soft(c, h.PLAYER_DICE[c.face - 1], c.face_rect().size, u, at)
		elif c is Pieces._Carved:
			var f = c.get_parent()
			if f is Pieces._Face:
				_soft(c, c.tex(f.face), f.face_rect().size, u, at, "dice/%d.png (the Master's)" % f.face)
		elif c is Pieces._Ember:
			if c.core.size.x > 0.0:
				_soft(c, h.PLAYER_DICE[0], c.core.size, u, at)
		if c is Kit.Shine and c.tex != null:
			_soft_k(c, c.tex, c.size.y / c.tex.get_size().y * u, at)
		if c is Control and (c is Button or c is Panel or c is PanelContainer):
			var sb: StyleBox = c.get_theme_stylebox("normal" if c is Button else "panel")
			if sb is Kit.Piece and sb.tex != null:
				_soft_piece(c, sb, c.size, u, at)


## The device's pixels in one of this node's own units.
func _device_px(c: Node) -> float:
	var sc: Vector2 = c.get_global_transform().get_scale() if c is CanvasItem else Vector2.ZERO
	var u: float = maxf(absf(sc.x), absf(sc.y))
	var p: Node = c.get_parent()
	while p != null and p != h:
		if p is SubViewport:
			var holder: Control = p.get_parent()
			return u * holder.size.x / float(p.size.x) * _device_px(holder)
		p = p.get_parent()
	var d: Dictionary = TableScreen.DEVICES[dev]
	return u * float(d.w) * float(PX_PT.get(dev, 3.0)) / 1080.0


## The box a TextureRect's picture fills, by its stretch mode (over the node's own size when it covers it).
func _drawn(c: TextureRect) -> Vector2:
	if c.texture == null:
		return Vector2.ZERO
	var ts: Vector2 = c.texture.get_size()
	match c.stretch_mode:
		TextureRect.STRETCH_SCALE:
			return c.size
		TextureRect.STRETCH_KEEP_ASPECT, TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
			return ts * minf(c.size.x / ts.x, c.size.y / ts.y)
		TextureRect.STRETCH_KEEP_ASPECT_COVERED:
			return ts * maxf(c.size.x / ts.x, c.size.y / ts.y)
	return ts   # tiled or kept: drawn at its own pixels


## The room's pictures that reach the screen through a shader, not as a node's texture: the wall and the light its windows
## throw on it (WALL_SHADER), and the throw's frames, drawn in the bowing frame's place (MASTER_SHADER). A frame of the
## throw is measured whether or not it is on show.
func _soft_room(r: Room, at: String) -> void:
	if r.wall_mat != null and r.nodes.has("back"):
		var u: float = _device_px(r.nodes.back)
		var box: Vector2 = r.wall_mat.get_shader_parameter("pic_size")
		for k in ["wall", "spill"]:
			_soft(r, r.wall_mat.get_shader_parameter(k), box, u, at)
	if r.throw_tex != null and r.nodes.has("master"):
		var cell: Vector2 = r.throw_tex.get_size() / Vector2(Room.MasterThrow.THROW_GRID)
		var m: Control = r.nodes.master
		_soft_k(m, r.throw_tex, m.size.x / cell.x * _device_px(m), at)


## Sliced art, at the scales Kit.Piece draws it: its corners (or ends), and its wood where that repeats at its own scale.
func _soft_piece(c: Control, sb, box: Vector2, u: float, at: String) -> void:
	var k: float
	if sb.panel_k > 0.0 or sb.slim > 0.0:
		var corner: float = sb.panel_k if sb.panel_k > 0.0 else sb.slim
		var rows: float = sb.cap_px if sb.panel_k > 0.0 else sb.row_px
		var wood: float = sb.panel_k if sb.panel_k > 0.0 else sb.slim * Kit.SLIM_GRAIN
		k = maxf(corner * minf(1.0, minf(box.x * 0.5 / (sb.cap_px * corner), box.y * 0.5 / (rows * corner))), wood)
	else:
		k = box.y / (sb.tex.get_size().y - 2.0 * sb.inner)
	_soft_k(c, sb.tex, k * u, at)
	if sb.rim != null:
		_soft_k(c, sb.rim, k * u, at)


func _soft(c: Node, tex: Texture2D, box: Vector2, u: float, at: String, called := "") -> void:
	if tex == null or tex is GradientTexture1D or tex is GradientTexture2D or tex is ViewportTexture:
		return
	var ts: Vector2 = tex.get_size()
	if ts.x > 0.0 and ts.y > 0.0:
		_soft_k(c, tex, maxf(box.x / ts.x, box.y / ts.y) * u, at, called)


## x: the device's pixels one of the picture's pixels is drawn across. The softest drawing of each picture at each size
## is kept, sharp ones too (the list is cut at SOFT_AT when it is written).
func _soft_k(c: Node, tex: Texture2D, x: float, at: String, called := "") -> void:
	var nm := called if called != "" else _soft_name(tex)
	if not soft.has(nm):
		soft[nm] = {}
	if not soft[nm].has(dev) or x > float(soft[nm][dev].x):
		soft[nm][dev] = {"x": x, "px": tex.get_size() * x, "own": tex.get_size(), "who": _who(c), "at": at}


func _soft_name(tex: Texture2D) -> String:
	if tex is AtlasTexture and tex.atlas != null:
		return _soft_name(tex.atlas)
	return tex.resource_path.trim_prefix("res://assets/art/") if tex.resource_path != "" else "%s %s" % [tex.get_class(), str(tex.get_size())]


func _write_soft() -> void:
	var lines := ["Pictures drawn over %.2f times their own pixels, softest first (tests/fit_check.gd soft_look), %s, sizes: %s" % [SOFT_AT, Time.get_datetime_string_from_system(), ", ".join(report.keys())],
		"Of %d pictures measured. Per size: times its own pixels, the size drawn in the device's pixels (whole picture), where." % soft.size(), ""]
	var worst := {}
	for nm in soft:
		for d in soft[nm]:
			worst[nm] = maxf(float(worst.get(nm, 0.0)), float(soft[nm][d].x))
	var names: Array = worst.keys()
	names.sort_custom(func(a, b): return worst[a] > worst[b])
	var n := 0
	for nm in names:
		if worst[nm] <= SOFT_AT:
			continue
		n += 1
		var own: Vector2 = soft[nm].values()[0].own
		lines.append("%s (%d x %d)" % [nm, int(own.x), int(own.y)])
		for d in soft[nm]:
			var e: Dictionary = soft[nm][d]
			lines.append("  %s %-12s %.2f  %d x %d  %s; %s" % ["*" if e.x > SOFT_AT else " ", d, e.x, int(e.px.x), int(e.px.y), e.at, e.who])
	lines.append("")
	lines.append("Not over it, the softest drawing of each: " + "; ".join(names.filter(func(q): return worst[q] <= SOFT_AT).map(func(q): return "%s %.2f" % [q, worst[q]])))
	var fname := "soft_report%s.txt" % file_as if only_size == "" else "soft_report_%s.txt" % only_size
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/fit/" + fname), FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	print("fit_check: %d of %d pictures drawn over %.2f times their own pixels (a list, not a failure): build/fit/%s" % [n, soft.size(), SOFT_AT, fname])


## Is this node drawn on screen now? is_visible_in_tree stops at a SubViewport (the room draws its stage into one, shown
## by its view, ui/room.gd): inside one, the node shown counts only if the viewport's own holder is shown too.
func _shown(c: Node) -> bool:
	if c is CanvasItem and not c.is_visible_in_tree():
		return false
	var p: Node = c.get_parent()
	while p != null and p != h:
		if p is SubViewport:
			return _shown(p.get_parent())
		p = p.get_parent()
	return true


## The picture a Sin window draws now (pieces.gd _Arch._draw): its live frame on the Sin pick, else its still.
func _arch_tex(c) -> Texture2D:
	var lp = SinLive.of(c.live_sin) if c.live and c.live_sin != "" else null
	if lp != null and not lp.broken and not (c.hold_tex and c.live_hold and c.tex != null):
		var f: Array = lp.still()
		if not f.is_empty() and f[0] is Texture2D:
			return f[0]
	return c.tex


## One picture: scale: the global scale of its node; fills: it is drawn into the whole box (width and height scaled
## separately to the box), else drawn at its own shape times the node's scale.
func _measure(out: Array, c: Node, tex: Texture2D, box: Vector2, scale: Vector2, fills: bool) -> void:
	if tex == null or tex is GradientTexture1D or tex is GradientTexture2D:
		return
	var ts: Vector2 = tex.get_size()
	if ts.x <= 0.0 or ts.y <= 0.0 or box.x <= 0.0 or box.y <= 0.0:
		return
	var sx: float = absf(scale.x)
	var sy: float = absf(scale.y)
	if fills:
		sx *= box.x / ts.x
		sy *= box.y / ts.y
	if sy <= 0.0:
		return
	var r: float = sx / sy
	var tol: float = STRETCH_TOL
	if tex is ViewportTexture:
		tol += 1.0 / minf(ts.x, ts.y)   # #80: its size is whole pixels (36 x 17 under the tests): half a pixel each way is not a stretch
	if absf(r - 1.0) > tol:
		# no drawn size in points: inside the room's sub-viewport the global scale leaves out the view's own scale, so it
		# would not be a screen size (review #54); the ratio holds either way
		out.append("%s stretched: %s %.1f%% as wide for its height (%s, %d x %d)" % [_who(c), "drawn" if r > 1.0 else "drawn only", r * 100.0, _tex_name(tex), int(ts.x), int(ts.y)])


## Sliced art: each end is drawn at the box's height over the picture's rows; a box narrower than two ends squeezes them.
func _ends(out: Array, c: Control, tex: Texture2D, box: Vector2, cap: float, inner: float) -> void:
	var ts: Vector2 = tex.get_size()
	var rows: float = ts.y - 2.0 * inner
	if rows <= 0.0 or box.y <= 0.0:
		return
	var end_w: float = (cap - inner) * box.y / rows
	if end_w > 0.0 and box.x < 2.0 * end_w * (1.0 - STRETCH_TOL):
		out.append("%s ends squeezed: box %d px wide, its two ends need %d (%s)" % [_who(c), int(box.x), int(2.0 * end_w), _tex_name(tex)])


func _who(c: Node) -> String:
	var p: Node = c.get_parent()
	var s := "%s %s" % [c.get_class(), c.name]
	if c is Button and c.has_meta("key"):
		s = "button %s" % c.get_meta("key")
	elif p != null:
		s += " in %s" % p.name
	return s


func _tex_name(tex: Texture2D) -> String:
	if tex is ViewportTexture:
		return "a viewport's picture"
	return tex.resource_path.get_file() if tex.resource_path != "" else tex.get_class()


## Once, not per screen: the dice pictures are square (they are painted into squares), and no new code painter has
## come in unmeasured.
func _static_problems() -> Array:
	var out := []
	for t in h_dice():
		var ts: Vector2 = t.get_size()
		if absf(ts.x - ts.y) > 0.5:
			out.append("die picture %s is %d x %d, painted into a square" % [_tex_name(t), int(ts.x), int(ts.y)])
	# #87: the soft lights stay lights: made in code (no picture file) and square
	for t in [SoftLight.soft_tex(), SoftLight.wisp_tex(), SoftLight.rim_tex(0.5)]:
		if t.resource_path != "" or t.get_size() != Vector2.ONE * SoftLight.SOFT_PX:
			out.append("a soft light (ui/soft_light.gd) is %s, %s: a picture or not square, so measure it in stretch_problems" % [_tex_name(t), str(t.get_size())])
	var n := 0
	for f in _gd_files("res://ui"):
		if f.get_file() == "dice_screen.gd":   # the unused dice screen (out of scope, plan "#52")
			continue
		var src := FileAccess.get_file_as_string(f)
		for line in src.split("\n"):
			if line.contains("draw_texture") or line.contains("canvas_item_add_texture") or line.contains("canvas_item_add_nine_patch") \
					or line.contains("draw_polygon(") or line.contains("canvas_item_add_polygon("):
				n += 1
	if n != PAINTERS:
		out.append("ui/ paints a picture from code in %d places, the stretch rule knows %d: measure the new one in stretch_problems, then set PAINTERS" % [n, PAINTERS])
	return out


func h_dice() -> Array:
	var TS = load("res://ui/table/base.gd")
	return TS.PLAYER_DICE + [TS.BLANK_DIE]


func _gd_files(dir: String) -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_gd_files(dir + "/" + sub))
	return out


# ---- the report

## Which rule a problem line comes from (the wording of layout_problems, type_problems and the stretch rule).
func _kind(p: String) -> String:
	if p.contains(" stretched: ") or p.contains(" ends squeezed: "):
		return "picture stretched"
	if p.contains(" off screen "):
		return "outside the safe area"
	if p.contains(" clipped by its fixed box"):
		return "clipped by its box"
	if p.contains(" cut off") or p.contains("wider than its window") or p.contains(" on 2 lines") or p.contains(" lines"):
		return "words cut off"
	if p.begins_with("button ") and p.contains(" only "):
		return "button under 44 pt"
	if p.begins_with("sentence "):
		return "sentence under 16 pt"
	if p.contains(" font sizes "):
		return "more than 5 sizes"
	if p.ends_with(" pt"):
		return "text under 13 pt"
	if p.contains(" only "):
		return "button under 44 pt"
	return "other"


func _write(static_probs: Array, secs: float) -> void:
	var lines := []
	lines.append("Fit check report (tests/fit_check.gd), %s, %d size(s), %.0f s" % [Time.get_datetime_string_from_system(), report.size(), secs])
	lines.append("Rules: outside the safe area (the existing rule says 'off screen'), words cut off, clipped by its box, buttons 44 pt, text 13 pt, sentences 16 pt, at most 5 sizes, one plate form, the v2 turn screen, picture stretched (new).")
	lines.append("")
	lines.append("Static: %s" % ("none" if static_probs.is_empty() else ""))
	for p in static_probs:
		lines.append("  " + p)
	lines.append("")
	if not looked.is_empty():
		var first: String = looked.keys()[0]
		lines.append("Screens looked at at each size (the same walk; names at %s): %s" % [first, "; ".join(looked[first])])
		lines.append("")
	lines.append("Size (points, insets t b l r): screens looked at, screens with a problem; problem lines by rule")
	for d in report:
		var dd: Dictionary = TableScreen.DEVICES[d]
		var kinds := {}
		for nm in report[d]:
			for p in report[d][nm]:
				var k := _kind(p)
				kinds[k] = int(kinds.get(k, 0)) + 1
		var ks := []
		for k in kinds:
			ks.append("%s %d" % [k, kinds[k]])
		lines.append("  %s (%d x %d, %d %d %d %d): %d screens, %d with a problem; %s" % [d, int(dd.w), int(dd.h), int(dd.t), int(dd.b), int(dd.l), int(dd.r), screens[d], report[d].size(), ", ".join(ks) if not ks.is_empty() else "clean"])
	for d in report:
		lines.append("")
		lines.append("== %s" % d)
		if report[d].is_empty():
			lines.append("  clean")
		for nm in report[d]:
			lines.append("  %s:" % nm)
			for p in report[d][nm]:
				lines.append("    [%s] %s" % [_kind(p), p])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/fit"))
	var fname := "fit_report%s.txt" % file_as if only_size == "" else "fit_report_%s.txt" % only_size
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/fit/" + fname), FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	print("fit_check: report build/fit/%s" % fname)


# ---- proof that the check can fail

## plant=1: at the folded Duo, on the setup page, a 30 pt button placed half in the right safe strip and a picture drawn
## at twice its width for its height, and a screen-edge fill over the page holding 10 pt words: the check must list each
## under its rule (the button outside the safe area and under 44 pt, the picture stretched, the words under 13 pt).
func _plant_proof() -> void:
	dev = "duo_folded"
	report[dev] = {}
	screens[dev] = 0
	looked[dev] = []
	TableScreen.fake_device = dev
	await screen([], 1, true, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
	var b := Button.new()
	b.size = Vector2(h.pt(30), h.pt(30))
	b.position = Vector2(h.size.x - h.pt(15), h.pt(200))
	b.set_meta("key", "planted")
	h.add_child(b)
	var tr := TextureRect.new()
	tr.texture = h.PLAYER_DICE[0]
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.size = Vector2(h.pt(80), h.pt(40))
	tr.position = Vector2(h.pt(20), h.pt(300))
	tr.name = "planted_picture"
	h.add_child(tr)
	# a screen-edge fill over the page, as the practice layer is, holding 10 pt words: read only through _fills_over
	var fl := Control.new()
	fl.set_meta("bleed", true)
	fl.set_anchors_preset(Control.PRESET_FULL_RECT)
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(fl)
	var lb := Label.new()
	lb.text = "planted small words"
	lb.add_theme_font_size_override("font_size", int(round(h.pt(10) / float(h.lay.zoom))))
	lb.position = Vector2(h.pt(20), h.pt(400))
	fl.add_child(lb)
	# a 20 px picture 80 pt wide (240 of the folded Duo's pixels: 12 times its own), and a 300 px one at the same width
	for px in [20, 300]:
		var pl := TextureRect.new()
		pl.texture = ImageTexture.create_from_image(Image.create_empty(px, px, false, Image.FORMAT_RGBA8))
		pl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pl.size = Vector2.ONE * 80.0 * h.real_k   # the device's own points, whatever size the page is drawn at
		pl.position = Vector2(h.pt(20), h.pt(450))
		fl.add_child(pl)
	await look("setup with planted faults")
	var small: Dictionary = soft.get("ImageTexture (20.0, 20.0)", {}).get(dev, {})
	var large: Dictionary = soft.get("ImageTexture (300.0, 300.0)", {}).get(dev, {})
	print("planted soft pictures: ", small.get("x"), " ", large.get("x"))
	check("plant: the 20 px picture drawn 240 pixels wide is measured at 12 times its own", absf(float(small.get("x", 0.0)) - 12.0) < 0.05)
	check("plant: the 300 px picture in the same box is measured, and under the soft mark", float(large.get("x", 99.0)) < SOFT_AT)
	var got: Array = report[dev].get("setup with planted faults", [])
	var kinds := {}
	for p in got:
		if p.contains("planted"):
			kinds[_kind(p)] = p
	print("planted lines: ", kinds.values())
	check("plant: the button in the right strip is listed outside the safe area", kinds.has("outside the safe area"))
	check("plant: the 30 pt button is listed under 44 pt", kinds.has("button under 44 pt"))
	check("plant: the picture drawn twice as wide is listed stretched", kinds.has("picture stretched"))
	check("plant: the 10 pt words in a fill over the page are listed under 13 pt", kinds.has("text under 13 pt"))
	b.queue_free()
	tr.queue_free()
	fl.queue_free()
	# #80's rules, each with its fault: a small portrait, a link pushed over its neighbor, a card that scrolls
	tap("pick")
	await look("pick before")
	check("plant: the Sin pick's portrait as it is is not listed (%.0f points)" % pick_width(), pick_width() > PICK_LEAST and not str(report[dev].get("pick before", [])).contains("portrait is"))
	_pick_art().custom_minimum_size.x = 0.0
	_pick_art().size.x = h.pt(60)
	await look("pick planted")
	check("plant: a 60 point portrait is listed", str(report[dev].get("pick planted", [])).contains("portrait is"))
	tap("pick_back")
	h.main_menu.visible = true
	h._refresh()
	await look("menu before")
	check("plant: the menu's links as they are are not listed", not str(report[dev].get("menu before", [])).contains("lie over each other"))
	h.btn["last_log"].position.x = h.btn["main_rules"].position.x + 10.0
	await look("menu planted")
	check("plant: a link pushed over its neighbor is listed", str(report[dev].get("menu planted", [])).contains("lie over each other"))
	await table_at(dev, 0, [6, 5, 4, 2, 1])
	tap("sin1")
	await look("seat card before")
	check("plant: the seat card as it is is not listed", h.seat_card.visible and not str(report[dev].get("seat card before", [])).contains("the seat card scrolls"))
	h.seat_fit.scrolls = true
	await look("seat card planted")
	check("plant: a seat card that scrolls is listed", str(report[dev].get("seat card planted", [])).contains("the seat card scrolls"))
	tap("seat_close")
	await look("tokens before")
	check("plant: the tokens' words as they are are not listed", h.token_row.is_visible_in_tree() and not str(report[dev].get("tokens before", [])).contains("over its rim"))
	h.token_row.get_child(0).get_meta("lettering").custom_minimum_size.x = h.token_row.get_child(0).size.x
	await look("tokens planted")
	check("plant: a token whose words reach its edges is listed", str(report[dev].get("tokens planted", [])).contains("over its rim"))
	check("plant: the buttons' words as they are are not listed", not str(report[dev].get("tokens before", [])).contains("clear wood"))
	h.help_btn.text = "Menu Menu Menu"
	await look("button planted")
	check("plant: a button filled by its words, rim to rim, is listed", str(report[dev].get("button planted", [])).contains("clear wood"))
	# #83: a cut name, a wide ribbon, wide tiles: each clean as it is, then listed
	await table_at(dev, 2, [6, 6, 5])
	tap("roll")
	tap("strike")
	tap("target1")
	await look("seats before")
	var was := str(report[dev].get("seats before", []))
	check("plant: the plates, the ribbon and the band card as they are are measured and not listed %s" % str(parts_seen),
		not parts_seen.values().has(0) and not was.contains("cuts its name") and not was.contains("ribbon ‘") and not was.contains("tiles are"))
	for l in h.panels[0].plate.find_children("*", "Label", true, false):
		if l != h.panels[0].plate.get_meta("points"):
			l.text = "P"
	for rb in h.view_root.find_children("*", "PanelContainer", true, false):
		if rb.has_meta("ribbon") and rb.has_meta("label"):
			rb.custom_minimum_size.x = h.pt(h.lay.cols[2].column.size.x + 3.0)
	for card in h.view_root.find_children("*", "VBoxContainer", true, false):
		if card.has_meta("band_card"):
			card.get_child(card.get_child_count() - 1).get_child(0).custom_minimum_size.x = h.pt(h._band_rect().size.x)
	await look("seats planted")
	var now := str(report[dev].get("seats planted", []))
	check("plant: a plate that shows P for P1 is listed", now.contains("cuts its name"))
	check("plant: a ribbon 3 points wider than its column is listed", now.contains("ribbon ‘"))
	check("plant: tiles wider than their band are listed", now.contains("tiles are"))

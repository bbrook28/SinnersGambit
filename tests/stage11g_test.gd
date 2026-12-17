## Stage 11g: the seat row (option A) and even spacing on the felt (Ben's cards after 11f, in
## build/main_screen/MAIN_SCREEN_STAGES.md, "After 11f"). The felt's thirds are measured on the drawn pixels by
## tests/stage11d2b_room_test.gd; this file checks the frames and the seat row.
## godot --headless --path . --script res://tests/stage11g_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("stage11g_test", [
		test_seat_row,
		test_crowded,
		test_crowded_loans,
		test_ledger_fits,
	])


## The table's height before Stage 11g (docs/layout-v2.md at 888c1ef to caf161b): the seat row held two rows of rival
## dice, 129 under the windows. [2, 3, 4 players].
const TABLE_BEFORE := {"iphone": [271.2, 271.2, 271.9], "iphone17": [271.2, 271.2, 273.5], "iphone_max": [271.2, 271.2, 281.3]}
const WIN_BEFORE := {"iphone": [108.7, 108.7, 108.0], "iphone17": [110.4, 110.4, 108.0], "iphone_max": [118.1, 118.1, 108.0]}
## ... and since Stage 12g's score bar (the board needs 273.7, 270.7 before; handoff_stage_12g.md)
## ... and since 0.38.0c row 18 (the hint 52 tall, was 44): the windows give its 8, down to their 100 floor on the iPhone
## (the table 1.8 short of 294.7 there, dice still 49), so the board is the same at every count on each phone
const TABLE_NOW := {"iphone": [292.9, 292.9, 292.9], "iphone17": [294.6, 294.6, 294.6], "iphone_max": [294.7, 294.7, 294.7]}
const WIN_NOW := {"iphone": [100.0, 100.0, 100.0], "iphone17": [100.0, 100.0, 100.0], "iphone_max": [107.6, 107.6, 107.6]}


## Step 1 (Ben's card "A (Rec.)"): "rival dice in one row, no reserved second row; the table takes the 27 pt. The strip,
## the art and Spark's 44 pt tap stay". On the supported phones at 2, 3 and 4 players: under each window the plate (22),
## one row of rival dice (24) and the strip (44); the windows as before; the table 27 taller than before.
## Since Stage 12g (Ben's card after 12e, "Rival trays, raise limit (Rec.)") the plate and the dice sit in a framed panel
## (TableScreen.SEAT_PANEL, 57 tall, 2 under the window; the plate 4 in from its top, the dice 2 under the plate, the
## strip 5 under the panel), which takes 6 of the 27 back from the table: 21 taller than before 11g.
func test_seat_row() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			await table_at(dev, 1, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"].slice(0, n))
			var f: Dictionary = h.lay
			var rows_ok := true
			for c in f.cols:
				var w: Rect2 = c.window
				var pn: Rect2 = c.panel
				var pl: Rect2 = c.plate
				var di: Rect2 = c.dice
				var st: Rect2 = c.strip
				if not (is_equal_approx(pl.size.y, 22.0) and is_equal_approx(di.size.y, 24.0) and is_equal_approx(st.size.y, 44.0)
						and is_equal_approx(pn.size.y, 57.0) and is_equal_approx(pn.position.y, w.end.y + 2.0)
						and is_equal_approx(pl.position.y, pn.position.y + 4.0) and is_equal_approx(di.position.y, pl.end.y + 2.0)
						and pn.encloses(pl) and pn.encloses(di)
						and is_equal_approx(st.position.y, pn.end.y + 5.0) and is_equal_approx(st.end.y, c.column.end.y)):
					rows_ok = false
			check("11g %s %dp: the panel 57 (plate 22, one dice row 24) 2 under every window, strip 44 5 under it" % [dev, n], rows_ok)
			var tb: float = TABLE_BEFORE[dev][n - 2]
			var wb: float = WIN_BEFORE[dev][n - 2]
			# Stage 12g: the score bar and the band card's room make the roomy board 3 taller (_room_need 273.7, 270.7
			# before), so where the windows give the table its height they are about 2.5 shorter and the table 294.7 (21
			# taller than before 11g until then); the iPhone 4p and the iPhone 17 4p join them (their table was taller than
			# it needed); the Max at 4 players keeps its 108 (handoff_stage_12g.md)
			var wb2: float = WIN_NOW[dev][n - 2]
			var tb2: float = TABLE_NOW[dev][n - 2]
			check("11g %s %dp: the windows %.1f (%.1f before 11g, %.1f since 12g) and the table %.1f (%.1f before 11g, %.1f since 12g)" % [dev, n, f.win, wb, wb2, f.table.size.y, tb, tb2],
				absf(f.win - wb2) < 0.06 and absf(f.table.size.y - tb2) < 0.06)
			# Spark's button keeps its 44 pt (Wrath out of turn: P3 is Wrath at 3 and 4 players; at 2 there is none)
			if n >= 3:
				await process_frame
				var sb: Rect2 = h.btn["spark_out"].get_global_rect() if can_tap("spark_out") else Rect2()
				var wr: Rect2 = Rect2(f.cols[2].strip.position * h.pt_k, f.cols[2].strip.size * h.pt_k)
				check("11g %s %dp: Spark’s button is up, 44 pt tall (%.1f) in Wrath’s strip" % [dev, n, sb.size.y / h.pt_k],
					sb.has_area() and sb.size.y / h.pt_k >= 44.0 - 0.05 and absf(sb.size.y - wr.size.y) < 1.0)
	TableScreen.fake_device = ""


## Step 2 (Ben's card "2 dice + '+N' (Rec.)"): "a seat with more rival dice than fit a row at today's size shows the ones
## that fit less one, then a '+N' tag (Garamond, bone, on the dice's line); the full set is on the seat's card." Seat 1 (P1,
## Gluttony) is a rival on P2's turn, with 3, 4, 6 and 9 dice, at 2, 3 and 4 players, on the supported phones.
func test_crowded() -> void:
	for dev in TableScreen.SUPPORTED:
		for n in [2, 3, 4]:
			for k in [3, 4, 6, 9]:
				var faces: Array = [6, 5, 4, 3, 2, 1, 6, 5, 4].slice(0, k)
				await table_at(dev, 1, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"].slice(0, n), func(): h.s.seats[0].last_roll = faces.duplicate())
				await process_frame
				var row: Control = h.panels[0].roll
				var fit: int = int(floor((h.lay.cols[0].dice.size.x + 3.0) / 27.0))
				var want_dice: int = k if k <= fit else h.rival_places(k, h.lay.cols[0].dice.size.x)   # 0.38.0c: beside the "N dice" tag
				var dice: Array = row.get_children().filter(func(c): return c.has_meta("face"))
				var tags: Array = row.get_children().filter(func(c): return c.has_meta("more"))
				var rr: Rect2 = row.get_global_rect().grow(0.5)
				var inside := true
				var line_ok := true
				var size_ok := true
				for d in dice:
					inside = inside and rr.encloses(d.get_global_rect())
					size_ok = size_ok and absf(d.size.x / h.pt_k - 24.0) < 0.6
				var tag_ok: bool = k <= fit and tags.is_empty()
				if k > fit:
					tag_ok = false
					if tags.size() == 1 and not dice.is_empty():
						var t: Label = tags[0].get_meta("label")
						var tr: Rect2 = tags[0].get_global_rect()
						inside = inside and rr.encloses(tr)
						line_ok = absf(tr.get_center().y - dice[0].get_global_rect().get_center().y) < 1.0
						var fs: int = t.get_theme_font_size("font_size")
						var fnt: Font = t.get_theme_font("font")
						# 0.38.0e item 7: the row holds a die-tall place; the tag (meta "tag") is its child, the plain status tag
						tag_ok = t.text == "%d dice" % k and tags[0].get_child_count() == 1 and tags[0].get_child(0).has_meta("tag") and absf(fs / h.pt_k - 16.0) < 0.6 \
							and fnt != null and str(fnt.get_font_name()).contains("Garamond") \
							and t.get_theme_color("font_color").is_equal_approx(h.BONE)
				check("11g crowded %s %dp, %d dice (%d fit): %d dice of 24 shown%s, in the row, on its line" % [dev, n, k, fit, dice.size(), (" and " + tags[0].get_meta("label").text) if not tags.is_empty() else ""],
					dice.size() == want_dice and tag_ok and inside and line_ok and size_ok)
				# the seat's card: every die, at the row's size
				tap("sin0")
				await process_frame
				var cd: Array = h.seat_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("seat_card_dice"))
				var all_in := 0
				var card_ok := false
				if cd.size() == 1:
					var fl: Control = cd[0]
					var ds: Array = fl.get_children().filter(func(c): return c.has_meta("face"))
					all_in = ds.size()
					var faces_seen: Array = ds.map(func(c): return int(c.get_meta("face")))
					var on_screen := true
					var scr: Rect2 = h.get_global_rect().grow(0.5)
					for d in ds:
						on_screen = on_screen and scr.encloses(d.get_global_rect()) and d.is_visible_in_tree()
					card_ok = faces_seen == faces and on_screen
				check("11g crowded %s %dp, %d dice: the seat’s card shows all %d (%d), on the screen (%s)" % [dev, n, k, k, all_in, h.seat_words.substr(0, 80)],
					card_ok and h.seat_words.contains("LAST ROLL " + " ".join(faces.map(func(f): return str(f)))))
	TableScreen.fake_device = ""


## Stage 11h (Ben's card after 11g, "Show them first (Rec.)"; since 0.38.0e item 9 a die waiting at 4 players shows no slot): "in a crowded rival row a lent or borrowed die always takes
## a visible place; '+N' counts the plain dice." Seat 0 (P1, Gluttony) is a rival on P2's turn at 4 players, on the
## supported phones: 3 to 6 plain dice with a lent die waiting in its slot, and 3 to 6 dice whose last was rolled with a
## borrowed die (ringed). The row shows the waiting slot or the ringed die, last; the plain dice before it in the roll's
## order; "+N" is the plain dice not shown; the seat's card still shows every die.
func test_crowded_loans() -> void:
	for dev in TableScreen.SUPPORTED:
		for kind in ["waiting", "rolled"]:
			for k in [3, 4, 5, 6]:
				var faces: Array = [6, 5, 4, 3, 2, 1].slice(0, k)
				var setup := func():
					h.s.seats[0].last_roll = faces.duplicate()
					h.s.loans.append({"owner": 2, "taker": 0, "left": 1, "fresh": false, "rolled": kind == "rolled"})
				await table_at(dev, 1, [4, 5, 6], ["gluttony", "lust", "wrath", "pride"], setup)
				await process_frame
				var row: Control = h.panels[0].roll
				var kids: Array = row.get_children()
				var fit: int = int(floor((h.lay.cols[0].dice.size.x + 3.0) / 27.0))
				# 0.38.0e item 9 (Ben's card "Whole last roll, no slot (Recommended)" at 4 players): a lent die not yet rolled
				# with adds nothing to the row; the last roll shows alone by the usual rule (no slot), the card still shows it
				var n_all: int = k
				var plain: int = k - (1 if kind == "rolled" else 0)
				var shown: int = n_all if n_all <= fit else h.rival_places(n_all, h.lay.cols[0].dice.size.x)
				var dice: Array = kids.filter(func(c): return c.has_meta("face"))
				var tags: Array = kids.filter(func(c): return c.has_meta("more"))
				var waits: Array = kids.filter(func(c): return c.has_meta("waiting"))
				var ringed: int = _ringed_dice(row)
				# the special die is the last die in the row, before the tag
				var last_die: Control = dice[-1] if not dice.is_empty() else null
				var special_ok: bool = waits.is_empty() and ringed == 0 if kind == "waiting" \
					else waits.is_empty() and ringed == 1 and last_die != null and int(last_die.get_meta("face")) == int(faces[-1])
				var plain_seen: Array = dice.filter(func(c): return int(c.get_meta("face")) > 0 and c != last_die).map(func(c): return int(c.get_meta("face")))
				var all_seen: Array = dice.filter(func(c): return int(c.get_meta("face")) > 0).map(func(c): return int(c.get_meta("face")))
				var plain_ok: bool = all_seen == faces.slice(0, shown) if kind == "waiting" else plain_seen == faces.slice(0, shown - 1)
				var want_tag: String = "%d dice" % n_all if shown < n_all else ""   # 0.38.0c: the seat's whole count
				var tag_ok: bool = (tags.is_empty() and want_tag == "") or (tags.size() == 1 and tags[0].get_meta("label").text == want_tag and kids[-1] == tags[0])
				check("11h crowded %s 4p, %d dice, %s die (%d fit): %d shown, the %s die last%s (plain %s)" % [dev, k, kind, fit, dice.size(), kind, (", then " + tags[0].get_meta("label").text) if not tags.is_empty() else "", str(plain_seen)],
					dice.size() == shown and special_ok and plain_ok and tag_ok)
				var on_card: Array = await _card_dice_marks(0)
				check("11h crowded %s 4p, %d dice, %s die: the seat’s card shows every die (waiting, ringed: %s)" % [dev, k, kind, str(on_card)],
					on_card == ([1, 0, k] if kind == "waiting" else [0, 1, k]))
	TableScreen.fake_device = ""


## [waiting slots, ringed dice, dice with a face] on seat i's card.
func _card_dice_marks(i: int) -> Array:
	tap("sin%d" % i)
	await process_frame
	var cd: Array = h.seat_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("seat_card_dice"))
	var out := [-1, -1, -1]
	if cd.size() == 1:
		out = [cd[0].get_children().filter(func(c): return c.has_meta("waiting")).size(), _ringed_dice(cd[0]),
			cd[0].get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0).size()]
	tap("seat_close")
	await frames()
	return out


## Step 5 (Ben's card after 11e, "Fit to its rows (Rec.)"): the "This turn" ledger card (a tap on the total's pill) grows
## to show every row and TOTAL, and scrolls only past the screen's safe area. After a roll, after a roll and a die bought,
## and after a roll and a Feast, on the SE, the iPhone, the iPhone 17 and the iPhone Max at 4 players: no scroll, TOTAL
## and Close wholly inside the safe area, the panel on the table's foot, every row in the panel.
func test_ledger_fits() -> void:
	for dev in ["se", "iphone", "iphone17", "iphone_max"]:
		for what in ["roll", "buy", "feast"]:
			await table_at(dev, 0, [4, 5, 6])
			tap("roll")
			if what == "buy":
				tap("buy")
			elif what == "feast":
				tap("feast")
				tap("confirm")
			tap("ledger_open")
			await process_frame
			await process_frame
			var safe: Rect2 = h.get_global_rect().grow(0.5)
			var pan: Control = (h.ledger_card.get_meta("riser") as Control).get_child(1)
			var pr: Rect2 = pan.get_global_rect()
			var tot: Array = h.ledger_card.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("ledger_total"))
			var tr: Rect2 = tot[0].get_global_rect() if tot.size() == 1 else Rect2()
			var tb: Rect2 = h.table_node.get_global_rect()
			var rows_in := true
			for c in h.ledger_scroll.get_child(0).get_children():
				rows_in = rows_in and pr.grow(0.5).encloses(c.get_global_rect()) and safe.encloses(c.get_global_rect())
			var words: String = h.ledger_words
			var step_ok: bool = (what == "roll") or (what == "buy" and words.contains("Buy a die")) or (what == "feast" and words.contains("Feast"))
			check("11g ledger %s %s: no scroll (rows %s pt of room), TOTAL (%s), Match log and Close inside the safe area (%s), the panel on the table’s foot, every row in it (%s)" % [dev, what, str(h.ledger_card.get_meta("rows_room", [])), str(tr), str(safe), words],
				tr.has_area() and not h.ledger_card.get_meta("scrolls", true) and safe.encloses(tr) and safe.encloses(h.btn.ledger_close.get_global_rect()) and safe.encloses(h.btn.ledger_log.get_global_rect())
				and (absf(pr.end.y - tb.end.y) < 1.0 or (h.ledger_card.get_meta("full", false) and dev == "se")) and rows_in and step_ok and can_tap("ledger_close"))   # Stage 12j: on the SE a turn that does not fit over the table takes the full height
			tap("ledger_close")
	TableScreen.fake_device = ""

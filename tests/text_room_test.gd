## #108: room round the match's text, at every test device (Ben's cards, 2026-12-24: "Ability title (Recommended)", "Hubris
## card (Recommended)", "Every screen (Recommended)", "About 12 points (Recommended)"). Measured from the drawn letters,
## not the lines they stand in. The awakening's name: tests/table_moment_sizes_test.gd.
## #109 (Ben: "24 looks the best in terms of text spacing", and his cards for each screen): HUBRIS and TITLE below.
## godot --headless --path . --script res://tests/text_room_test.gd [-- devs=iphone,ipad]
extends "res://tests/table_base.gd"

const LESS := 0.7   # what whole pixels take
## The Hubris card's room between its lines, points: 24, and less on Ben's cards "12 points (Recommended)" (#111: the folded
## Duo upright, so the tags under the players show whole; 17 before), "21 points here" and the 18 he saw on the folded Duo
## sideways.
## On low screens held sideways it reaches down over the Menu for them (Ben's card "Cover Menu (Recommended)", 2026-12-30).
const HUBRIS := {"duo_folded": 12.0, "duo_open_side": 21.0, "duo_folded_side": 18.0}
const HUBRIS_LESS := 1.0   # the lines share what is missing to a whole gap
## The ability title's room over its buttons: 12, and 24 on these (Ben's card "24 sideways only (Recommended)").
const TITLE_WIDE := ["duo_open_side", "ipad_side", "pro_side", "mini_side"]
## Windows on an iPad or a desktop, not screens he was asked about: the card fits its place, its room is what is left.
const WINDOWS := ["win_square", "win_small", "win_strip", "mini_half", "pro_third", "pro_half"]
var devs: Array = TableScreen.DEVICES.keys()


func _initialize() -> void:
	var name := "text_room_test"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("devs="):
			devs = Array(a.substr(5).split(","))
			name += "_" + devs[0]
	await run(name, [test_title, test_hubris, test_hubris_break])


## The top and the foot of what a control draws (page points): a text's letters, or the control itself.
func _ink(c: Control) -> Array:
	var top: float = c.global_position.y
	var foot: float = top + c.size.y
	if c is Label or c is RichTextLabel:
		var rich: bool = c is RichTextLabel
		var f: Font = c.get_theme_font("normal_font" if rich else "font")
		var fs: int = c.get_theme_font_size("normal_font_size" if rich else "font_size")
		var ink: Vector2 = h._ink_rows(f, fs, c.get_parsed_text() if rich else c.text)
		var air: float = 0.0
		if not rich and c.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
			air = (c.size.y - f.get_height(fs) * c.get_line_count()) / 2.0
		foot += -air - f.get_height(fs) + ink.x + ink.y
		top += air + ink.x
	return [top / h.pt_k, foot / h.pt_k]


func test_title() -> void:
	var none := []
	for dev in devs:
		await table_at(dev, 0, [6, 5, 4])
		# its room is the table's own, never the dice's: they keep their full size (the board's height since 2026-12-29 is
		# what stands on it and the page's even gaps: tests/even_page_test.gd)
		if h.lay.roomy:
			check("%s: the dice keep their size (%.1f of %.1f)" % [dev, h.lay.die, h._frames(true).die], h.lay.die >= h._frames(true).die - 0.02)
		tap("roll")
		await frames(2)
		tap("bite")
		await frames(3)
		var lab: Array = h.card_layer.find_children("*", "Label", true, false).filter(func(l): return l.has_meta("band_label"))
		if lab.is_empty():
			none.append(dev)
			check("%s: no title only where the table is a short one" % dev, not h.lay.roomy)
			# the title made and not shown is freed, not left in memory (Ben's card "Fix it (Recommended)", #110)
			var left: Array = Node.get_orphan_node_ids().map(func(id): return instance_from_id(id)).filter(func(n): return n != null and n.has_meta("band_label"))
			check("%s: the title it has no room for is not left in memory (%d)" % [dev, left.size()], left.is_empty())
			continue
		var card: Rect2 = lab[0].get_parent().get_global_rect()
		var row: Rect2 = lab[0].get_parent().get_child(1).get_global_rect()
		var gap: float = row.position.y / h.pt_k - _ink(lab[0])[1]
		var want: float = 24.0 if dev in TITLE_WIDE else 12.0
		check("%s: ‘%s’ is about %.0f points over the buttons (%.1f), clear of the score bar and the dice" % [dev, lab[0].text, want, gap],
			gap >= want - LESS and gap < want + 2.0 and not card.intersects(h.score_bar.get_global_rect()) and card.end.y <= h.tray.global_position.y)
	print("    no title: %s" % str(none))
	TableScreen.fake_device = ""


func test_hubris() -> void:
	for dev in devs:
		# player 2 is Slowed: a tag under a player while the card is up
		await table_at(dev, 0, [6, 5, 4], ["pride", "gluttony", "wrath", "lust"], func(): h.s.seats[1].lethargic = true)
		tap("hubris")
		await frames(3)
		var rows: Array = h.felt_card.get_child(0).get_children().filter(func(c): return not c.has_meta("room"))
		var gaps := []
		for i in rows.size() - 1:
			gaps.append(snappedf(_ink(rows[i + 1])[0] - _ink(rows[i])[1], 0.1))
		var card: Rect2 = h.felt_card.get_global_rect()
		var lines: Rect2 = rows[0].get_global_rect().merge(rows[-1].get_global_rect())
		var pad: float = h.HUBRIS_PAD_Y * h.pt_k
		check("%s: the Hubris card is on the screen, its lines inside its padding (card %.1f to %.1f, lines %.1f to %.1f, screen %.1f)" % [dev, card.position.y / h.pt_k, card.end.y / h.pt_k, lines.position.y / h.pt_k, lines.end.y / h.pt_k, h.get_global_rect().end.y / h.pt_k],
			card.end.y <= h.get_global_rect().end.y + 1.0 and lines.position.y >= card.position.y + pad - 1.5 and lines.end.y <= card.end.y - pad + 1.5)
		# #111 (Ben's card "Tighter card": "The tags stay visible"): whatever stands under a player shows whole
		var tag: Control = h.panels[1].strip
		var cut: Array = range(4).filter(func(i): return h.panels[i].strip.is_visible_in_tree() and h.panels[i].strip.get_global_rect().intersects(card))
		check("%s: the Hubris card is clear of the tags under the players (‘%s’ ends at %.1f, the card starts at %.1f; cut: %s)" % [dev, tag.get_meta("badge", ""), tag.get_global_rect().end.y / h.pt_k, card.position.y / h.pt_k, str(cut)],
			tag.get_meta("badge", "") == "Slowed" and tag.is_visible_in_tree() and cut.is_empty())
		# "While this card is open, it reaches down over the Menu button ... you can't open Menu until you roll or cancel": the
		# whole of it and out of sight, or none of it
		var menu: Rect2 = h.help_btn.get_global_rect()
		if h.lay.side_short:
			check("%s: the Hubris card covers the Menu, which is not drawn or tapped (card %s, Menu %s)" % [dev, card, menu], card.grow(1.0).encloses(menu) and not h.help_btn.is_visible_in_tree())
			# the card's own Cancel may stand at that spot: then the tap is a Cancel, and nothing else closes the card
			var on_cancel: bool = h.btn.back.get_global_rect().has_point(menu.get_center())
			tap_at_menu(menu.get_center())
			await frames(2)
			check("%s: a tap there does not open the Menu (%s)" % [dev, "it is on Cancel" if on_cancel else "it is on the card"], not h.game_menu.visible and (h.felt_card == null) == on_cancel)
			if on_cancel:
				tap("hubris")
				await frames(3)
		else:
			check("%s: the Hubris card leaves the Menu free (card %s, Menu %s)" % [dev, card, menu], not card.intersects(menu) and h.help_btn.is_visible_in_tree())
		if not h.lay.land:
			# it covers the score bar (Ben's cards "Cover it (Recommended)", "Cover it here too (Recommended)"), never the ability buttons under it or a player's plate over it
			var plates: float = h.panels.map(func(p): return p.plate.get_global_rect().end.y).max()
			check("%s: upright it covers the whole score bar, clear of the ability buttons and the plates" % dev,
				card.grow(1.0).encloses(h.score_bar.get_global_rect()) and card.end.y <= h.token_row.get_global_rect().position.y + 0.5 and card.position.y >= plates - 0.5)
		if dev in WINDOWS:
			print("    %s: %s" % [dev, gaps])
			continue
		var want: float = HUBRIS.get(dev, 24.0)
		check("%s: every line of the Hubris card has about %.0f points to the next (%s)" % [dev, want, str(gaps)],
			gaps.all(func(g): return g >= want - HUBRIS_LESS and g <= want + 1.0))
		tap("back")
		await frames(2)
		check("%s: Cancel, and the Menu is there again" % dev, h.felt_card == null and h.help_btn.is_visible_in_tree() and can_tap("menu"))
	TableScreen.fake_device = ""


## A press and a release on the screen, as a finger's: whatever is on top there gets it.
func tap_at_menu(at: Vector2) -> void:
	touch(at, true)
	touch(at, false)


## Ben's card "Break after the colon (Recommended)": an outcome too long for one line breaks after its colon, so no word is
## left alone; one that fits stays whole.
func test_hubris_break() -> void:
	for dev in devs:
		await table_at(dev, 0, [6, 5, 4], ["pride", "gluttony", "wrath", "lust"], func(): h.s.seats[3].last_score = 160)
		tap("hubris")
		await frames(3)
		for l in h.felt_rich:
			var said: String = l.get_parsed_text()
			var n: int = l.get_line_count()
			check("%s: ‘%s’ is whole on one line, or breaks after its colon (%d)" % [dev, said.replace("\n", " / "), n],
				(n == 1 and not said.contains("\n")) or (n == 2 and said.contains(":\n")))
		if dev == "duo_folded_side":
			check("duo_folded_side: the long outcome is the one that breaks", h.felt_rich[0].get_line_count() == 2 and h.felt_rich[1].get_line_count() == 1)
	TableScreen.fake_device = ""

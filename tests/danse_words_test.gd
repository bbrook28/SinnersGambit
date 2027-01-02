## Danse Macabre from 700, told in words (Ben's cards, 2026-12-29): the card on a person's first turn in it, the red bar from
## 700 and through the moment at 1000, the message bar when the match goes on after 1000, How to play's card, and the
## dimmer line on the Sins' pages right under the main words. The rules themselves: tests/danse_rules_test.gd.
## godot --headless --path . --script res://tests/danse_words_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"
const Config = preload("res://game/config.gd")

const DT := 1.0 / 60.0
const Sins = preload("res://game/sins.gd")
const ATTACK := "Your Voracious Bite is free."


## The card's line on what the Sin of this turn gets free.
func _free_line(sin: String) -> String:
	for tier in ["t1", "t2"]:
		if Rules.FREE_KEYS.has(Sins.INFO[sin][tier].key):
			return "Your %s is free." % Sins.INFO[sin][tier].name
	return ""
const PURG := "Getting sent to Purgatory costs a die or 50 points."
const WIN := "The highest score of 1000 or more wins."


func _initialize() -> void:
	await run("danse_words_test", [test_card, test_who, test_once, test_card_fits, test_card_motion, test_bar, test_cross_bar, test_more_turns, test_how_to_play, test_sin_pages])


func _plain(t: String) -> String:
	return t.replace("\u00a0", " ").replace("\n", " ")


## Seat's turn opens with Danse Macabre begun: nobody has had a turn in it.
func _opens(dev: String, seat: int, sins: Array, more := Callable(), faces := [6, 5, 4]) -> void:
	await table_at(dev, seat, faces, sins, func():
		h.s.seats[(seat + 1) % 4].points = 720
		h.s.danse = true
		if more.is_valid():
			more.call())
	await frames(2)


func _card() -> Control:
	var c: Array = h.moment_layer.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("awaken_card") and n.is_visible_in_tree())
	return c[0] if c.size() == 1 else null


func _lines() -> Array:
	return Array(str(_card().get_meta("words")).split("\n")).map(_plain) if _card() != null else []


func test_card() -> void:
	await _opens("iphone", 0, ["gluttony", "lust", "wrath", "pride"])
	check("a person's first turn in it opens with the card (%s)" % str(_lines()), _lines() == ["DANSE MACABRE", ATTACK, PURG, WIN, "Continue"])
	check("the board is away under it", h.score_bar.modulate.a == 0.0 and h.tray.modulate.a == 0.0)
	h._on_awaken_tap()
	await frames(2)
	check("Continue takes it away, the board is back, and Roll can be tapped", _card() == null and h.score_bar.modulate.a == 1.0 and can_tap("roll"))
	h._refresh()
	await frames(2)
	check("drawn again, it stays away", _card() == null)
	for dev in ["iphone", "duo_folded", "duo_folded_side", "ipad"]:
		await _opens(dev, 0, ["gluttony", "lust", "wrath", "pride"])
		root.size = Vector2i(h.size)
		await finger(centre("roll"))
		await frames(2)
		check("%s: a finger on Roll while the card is up does not roll (card up: %s)" % [dev, _card() != null], int(h.s.danse_turns[0]) == 0 and can_tap("roll"))


## Only a Sin with an attack is told that attacks are free; a computer player gets no card.
func test_who() -> void:
	for sin in Config.SINS:
		var others: Array = Config.SINS.filter(func(x): return x != sin).slice(0, 3)
		await _opens("iphone", 0, [sin] + others)
		var has: bool = not sin in ["greed", "lust", "envy"]
		check("%s: %s" % [sin, str(_lines())], _lines() == (["DANSE MACABRE", _free_line(sin), PURG, WIN, "Continue"] if has else ["DANSE MACABRE", PURG, WIN, "Continue"]))
	await _opens("iphone", 0, ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[0].cpu = true)
	check("a computer player's turn has none", _card() == null)
	await table_at("iphone", 0, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[1].points = 690)
	check("before 700 there is none", _card() == null and not h.s.danse)


## Once each: not on their next turn, and not after Continue on a saved match's later turn (the match counts the turns).
func test_once() -> void:
	await _opens("iphone", 0, ["gluttony", "lust", "wrath", "pride"], Callable(), [6, 5, 4, 6, 5, 4])
	h._on_awaken_tap()
	tap("roll")
	check("the roll is their first turn in it (%s)" % str(h.s.danse_turns), int(h.s.danse_turns[0]) == 1 and int(h.s.danse_turns[1]) == 0)
	tap("pass")
	if can_tap("ready"):
		tap("ready")
	await frames(2)
	check("the next player gets theirs (Lust: %s)" % str(_lines()), h.s.turn == 1 and _lines() == ["DANSE MACABRE", PURG, WIN, "Continue"])
	h.s.danse_turns[1] = 1
	h.awaken_seen = -1
	h.awaken_state = ""
	h._refresh()
	await frames(2)
	check("a player who has had a turn in it gets none, on a screen that never showed it", _card() == null)


## Whole, on the screen, clear of the red bar and of the hint's words, on every test screen (win_small, the least iPad window, has no
## room for the hint: the card lies over it).
func test_card_fits() -> void:
	for dev in TableScreen.DEVICES:
		for sins in [["gluttony", "lust", "wrath", "pride"], ["greed", "lust", "wrath", "pride"]]:
			await _opens(dev, 0, sins)
			var c := _card()
			if c == null:
				check("%s: the card is up" % dev, false)
				continue
			var box: Rect2 = c.get_global_rect()
			var out := []
			for l in c.find_children("*", "Label", true, false):
				if l.is_visible_in_tree() and (not box.grow(0.5).encloses(l.get_global_rect()) or l.get_line_count() > 3):
					out.append("%s (%d lines)" % [l.text, l.get_line_count()])
			var page: Rect2 = h.get_global_rect()
			check("%s, %s: the card is whole on the screen (%.0f of %.0f pt), clear of the red bar (%s)" % [dev, sins[0], box.size.y / h.pt_k, page.size.y / h.pt_k, str(out)],
				(h.lay.side_col or dev == "win_small" or box.end.y < h.title.get_global_rect().get_center().y - 10.0 * h.pt_k) and out.is_empty() and page.grow(0.5).encloses(box) and not box.intersects(h.final_box.get_global_rect()) and off_screen_labels(c).is_empty())


func off_screen_labels(c: Control) -> Array:
	return c.find_children("*", "Label", true, false).filter(func(l): return not h.get_global_rect().grow(0.5).encloses(l.get_global_rect()))


## In motion the board never shows under or before the card, and a tap on Continue brings it back.
func test_card_motion() -> void:
	for still in [false, true]:
		await _opens("iphone", 0, ["gluttony", "lust", "wrath", "pride"])
		h.reduce_motion = still
		h.awaken_seen = -1
		h.awaken_state = ""
		h.animate = true
		h.turn_start_due = true
		h._refresh()
		var seen := []
		var t := 0.0
		while t < 3.0 and h.awaken_state != "card":
			await _game_step(DT)
			t += DT
			if h.score_label.modulate.a > 0.01 or h.score_bar.modulate.a > 0.01:
				seen.append("%.2f" % t)
		check("motion%s: the card comes %.2f s after the page, the board away all the while (%s)" % [", reduced" if still else "", t, str(seen.slice(0, 5))],
			h.awaken_state == "card" and seen.is_empty() and absf(t - h.TURN_START_S - h.DANSE_CARD_GAP) < 0.1)
		await _game_step(1.0)
		check("... it stands, whole", _card() != null and _card().modulate.a == 1.0 and h.score_label.modulate.a == 0.0)
		h._on_awaken_tap()
		await _game_step(1.5)
		check("... and goes", _card() == null and h.awaken_state == "done" and h.score_bar.modulate.a == 1.0 and can_tap("roll"))
		_game_release()


func test_bar() -> void:
	await table_at("iphone", 0, [6, 5, 4], ["gluttony", "lust", "wrath", "pride"], func(): h.s.seats[1].points = 690)
	check("before 700: %s" % h.header.text, h.header.visible and not h.final_box.visible and h.header.text.ends_with(" · GOAL 1000"))
	for dev in TableScreen.DEVICES:
		await _opens(dev, 0, ["gluttony", "lust", "wrath", "pride"], func(): last_round())
		var off: float = (h.final_label.get_global_rect().merge(h.final_beat.get_global_rect()).get_center().x - h.final_box.get_global_rect().get_center().x) / h.pt_k
		check("%s: from 700 the bar says ‘%s’, in its middle (%.1f pt off)" % [dev, h.final_shown, off],
			h.final_box.visible and not h.header.visible and h.final_shown == "DANSE MACABRE · GOAL 1000" and h.final_beat.visible and absf(off) < (1.0 if not h.final_pad.visible else h.SIGN_LINES))
		var before: float = h.final_beat.get_global_rect().position.x - h.final_label.get_global_rect().end.x
		var font: Font = h.final_beat.get_theme_font("font")
		var fs: int = h.final_beat.get_theme_font_size("font_size")
		var after: float = font.get_string_size("· G", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x - font.get_string_size("·G", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		check("%s: the dot has the same room on both sides (%.1f and %.1f pt)" % [dev, before / h.pt_k, after / h.pt_k], h.final_beat.text.begins_with("· ") and after > 0.0 and absf(before - after) < 1.5 * h.pt_k)
	await _opens("iphone", 0, ["gluttony", "lust", "wrath", "pride"], func():
		last_round()
		h.s.seats[1].points = 1040)
	check("with someone on 1000: ‘%s’" % h.final_shown, h.final_shown == "DANSE MACABRE · BEAT 1040" and h.final_beat.visible)


## Player 1 rolls past 1000. left: whole rounds are still to come.
func _crosses(dev: String, points: int, danse: bool, left := false) -> void:
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
	TableScreen.fake_device = dev
	await screen([6, 6, 5], 1, false, ["wrath", "pride", "gluttony", "envy"], tall_of(dev))
	h.s.seats[0].points = points
	last_round(danse)
	if left:
		h.s.danse_turns = [0, 1, 1, 1]
	h.awaken_seen = h.s.turn_count
	h.awaken_state = "done"
	h.animate = true
	h._refresh()
	if can_tap("ready"):
		tap("ready")
	h.awaken_seen = h.s.turn_count
	h.awaken_state = "done"
	tap("roll")


## The red bar is up before the moment at 1000: it stays, the round's sign never comes back, and it ends with its name and BEAT n
## or YOU LEAD whole.
func test_cross_bar() -> void:
	for still in [false, true]:
		await _crosses("iphone", 860, true)
		h.reduce_motion = still
		var bad := []
		var saw := false
		var t := 0.0
		while t < 14.0:
			await _game_step(DT)
			t += DT
			saw = saw or h.dying != null
			if not h.final_box.visible or h.final_box.modulate.a < 0.999 or h.header.visible or h.round_plaque.visible:
				bad.append("%.2f" % t)
			if saw and h.dying == null and not h.moment_busy():
				break
		check("the red bar stays through the moment%s (%s)" % [", reduced" if still else "", str(bad.slice(0, 5))], saw and bad.is_empty())
		check("... the short one: no Master, the room dead already", h.cross_node == null or not is_instance_valid(h.cross_node))
		check("... and ends whole: ‘%s’" % h.final_shown, h.final_shown == "DANSE MACABRE · YOU LEAD" and h.final_label.modulate.a == 1.0 and h.final_beat.modulate.a == 1.0 and h.final_beat.visible)
		_game_release()
	TableScreen.fake_device = ""


## The message bar at 1000 when the match goes on: one line, or two broken after the first sentence.
func test_more_turns() -> void:
	for dev in TableScreen.DEVICES:
		await _opens(dev, 0, ["wrath", "pride", "gluttony", "envy"], func():
			h.s.seats[0].points = 1040
			h.s.danse_turns = [1, 1, 0, 0])
		h._cross_words(1040)
		var said: String = h.title.text
		var one: bool = h.hint_fits("Everyone gets another turn. Beat 1040 to win.")
		check("%s: ‘%s’, %d line(s)" % [dev, said.replace("\n", " / "), h.title.get_line_count()], said == ("Everyone gets another turn. Beat 1040 to win." if one else "Everyone gets another turn.\nBeat 1040 to win.") and h.title.get_line_count() == (1 if one else 2))
	last_round()
	h._cross_words(1040)
	check("in the last round it says who still plays (%s)" % h.title.text, h.title.text.contains("last turn"))


func test_how_to_play() -> void:
	var at := -1
	for i in h.HOWTO.size() if h != null else 0:
		if h.HOWTO[i].begins_with("Starts when a player reaches 700."):
			at = i
	await screen()
	for i in h.HOWTO.size():
		if h.HOWTO[i].begins_with("Starts when a player reaches %d." % int(Config.DEFAULTS.danse_at)):
			at = i
	check("the title stands over the card on Danse Macabre (card %d)" % (at + 1), h.RULES_HEAD.size() == h.HOWTO.size() and h.RULES_HEAD[at] == h.FINAL_NAME)
	check("it names the rules' numbers", _plain(h.HOWTO[at]).contains("costs a die or %d points." % int(Config.DEFAULTS.fall_loss)) and h.HOWTO[at].contains("at least %d turns" % int(Config.DEFAULTS.danse_turns)))
	tap("menu") if can_tap("menu") else h._on_help("setup")
	if can_tap("menu_rules"):
		tap("menu_rules")
	for i in h.HOWTO.size():
		var heads: Array = h.rules_page.find_children("*", "Label", true, false).filter(func(l): return l.text == h.FINAL_NAME)
		if heads.is_empty() == (i == at):
			check("card %d has the title: %d" % [i + 1, heads.size()], false)
		if i < h.HOWTO.size() - 1:
			tap("rules_next")


## "Close the gap (Recommended)", 2026-12-29: the dimmer line starts where the main words end, and on every test screen each Sin's
## page is whole without scrolling (Wrath's on the folded Duo has under 2 points to spare).
func test_sin_pages() -> void:
	var spare := {}
	var dim := 0
	var sizes: Array = TableScreen.DEVICES.keys().filter(func(d): return d != "win_small")   # there every Sin's page scrolls, before 2026-12-29 too
	for dev in sizes:
		for sin in Config.SINS:
			var others: Array = Config.SINS.filter(func(x): return x != sin).slice(0, 3)
			await table_at(dev, 0, [6, 5, 4], [sin] + others)
			h._on_sin(0)
			await frames(3)
			var f: Dictionary = h.sin_sheet_fit
			if not spare.has(dev) or f.room - f.need < spare[dev][0]:
				spare[dev] = [snappedf(f.room - f.need, 0.1), sin]
			var gaps := []
			for p in h.find_children("*", "PanelContainer", true, false).filter(func(n): return n.has_meta("ability_panel")):
				var ls: Array = p.find_children("*", "RichTextLabel", true, false).filter(func(l): return l.has_meta("fitted"))
				if ls.size() == 2:
					gaps.append(absf(ls[1].get_global_rect().position.y - ls[0].get_global_rect().end.y) / h.pt_k)
					if ls[0].get_theme_color("default_color") == ls[1].get_theme_color("default_color"):
						gaps.append(99.0)
			dim += gaps.size()
			if f.scrolls or gaps.any(func(g): return g > 0.6) or h.sin_words.contains("|"):
				check("%s, %s: scrolls %s, gaps %s" % [dev, sin, f.scrolls, str(gaps)], false)
	check("no Sin's page scrolls on %d screens; the least room: %s" % [spare.size(), str(spare)], spare.size() == sizes.size())
	check("dimmer lines measured: %d" % dim, dim >= sizes.size() * Config.SINS.size())

## The 12 fixes of the UX review (Ben, 2027-01-01: "we should fix all 12"), on every screen size.
## godot --headless --path . --script res://tests/ux12_test.gd
extends "res://tests/table_base.gd"

const Sins = preload("res://game/sins.gd")
const FOUR := ["gluttony", "lust", "wrath", "pride"]

var devs: Array = TableScreen.DEVICES.keys()   # -- devs=iphone,ipad: these screens only, so parts can run side by side


func _initialize() -> void:
	var named := "ux12_test"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("devs="):
			devs = Array(a.substr(5).split(","))
			named += "_" + devs[0]
	await run(named, [test_marks, test_sin_cards, test_goal, test_tips_fit, test_tips_each, test_tips_computer, test_computer, test_computer_purgatory, test_purgatory, test_howto, test_words])
	TableScreen.fake_device = ""


## Every gain and loss marked for a Sin card is in that card's words, once.
func test_marks() -> void:
	for key in Sins.MARKS:
		for which in Sins.MARKS[key]:
			check("%s: “%s” is for a known color" % [key, which], ["gain", "lose"].has(which))
			for phrase in Sins.MARKS[key][which]:
				check("%s’s card says “%s” once" % [key, phrase], Sins.text(key, 4).count(phrase) == 1)


## The card's words at the size they were fitted for: nothing scrolls, and the measured height is the real one.
func test_sin_cards() -> void:
	for dev in devs:
		var least := 99.0
		var bad: Array = []
		await table_at(dev, 0, [6, 5, 4], FOUR)
		for sin in Sins.INFO:
			h.s.seats[0].sin = sin
			h._on_sin(0)
			await frames(4)
			h.pt_on = true   # measured in the layout's points, as the card is built
			var page_k: float = h.pt_k
			h.pt_k = h.sin_sheet_fit.k   # a sideways iPad draws the card at a scale of its own
			if h.sin_sheet_fit.scrolls and dev != "win_small":
				bad.append("%s scrolls" % sin)
			for l in h.sin_card.find_children("*", "RichTextLabel", true, false):
				least = minf(least, l.get_meta("fitted")[2])
				var tall: float = h._sin_words_h.callv(l.get_meta("fitted")) * h.pt_k
				if absf(tall - l.get_content_height()) > 2.0:
					bad.append("%s: measured %.0f, drawn %.0f: %s" % [sin, tall, l.get_content_height(), l.get_meta("fitted")])
			h.pt_k = page_k
			h.pt_on = false
			h._on_close()
		print("  %s: the smallest Sin card words are %.1f pt" % [dev, least])
		check("%s: every Sin card fits, at 16 pt or more (%.1f): %s" % [dev, least, str(bad)], bad.is_empty() and least >= 15.9)


func test_goal() -> void:
	for dev in devs:
		await table_at(dev, 0, [6, 5, 4], FOUR, func():
			h.s.danse = true
			h.s.seats[1].points = 720)
		await frames(2)
		var box: Rect2 = h.final_box.get_global_rect()
		var said: Rect2 = h.final_label.get_global_rect().merge(h.final_beat.get_global_rect())
		check("%s: the red bar says DANSE MACABRE · GOAL 1000 (%s %s), inside it and clear of the menu’s lines" % [dev, h.final_label.text, h.final_beat.text],
			h.final_box.visible and h.final_label.text == "DANSE MACABRE" and h.final_beat.text == "· GOAL 1000"
			and said.position.x >= box.position.x + 7.5 * h.pt_k and said.end.x <= h.help_btn.get_global_rect().end.x - h.SIGN_LINES * h.pt_k + 0.5)


func _every_tip() -> Dictionary:
	return {
		"roll": "Roll your dice. A 4,\u00a05,\u00a0or\u00a06 scores ten times its number. Lower dice score nothing.",
		"window": "Tap a Sin’s window to see their card.",
		"buy": "A new die costs %d points. You roll it from your next turn on. You can buy one each turn." % int(h.s.cfg.die_cost),
		"awaken": "Your abilities are awake. You can use one each turn.",
		"fall": ("Purgatory: %d%% or more of the dice showed 1,\u00a02,\u00a0or\u00a03." % int(h.s.cfg.fall_pct)) + h.PURG_NEXT,
		"hit": "Player 4’s Superiority took 20 from Player 2. A hit flashes the window and the score.",
		"final": "Last round. Everyone after Player 2 gets one more turn. Score to beat: 1040."}


func test_tips_fit() -> void:
	for dev in devs:
		await table_at(dev, 0, [6, 5, 4], FOUR)
		var bad: Array = []
		var least := 99.0
		var tips_now := _every_tip()
		for k in tips_now:
			var before: String = h.title.text
			h._tip_show(k, tips_now[k])
			await frames(2)
			least = minf(least, h.title.get_theme_font_size("font_size") / h.pt_k)
			if str(h.tip_strip.get_meta("words")) != tips_now[k]:
				print("  %s: the %s tip is cut to “%s”" % [dev, k, h.tip_strip.get_meta("words")])
			if h.title.get_line_count() > 2:
				bad.append("%s takes %d lines" % [k, h.title.get_line_count()])
			h._tip_close()
			await frames(1)
			if h.title.text != before:
				bad.append("%s: after it the bar says “%s”" % [k, h.title.text])
		check("%s: every tip is two lines at most in the message bar (least %.1f pt), and goes: %s" % [dev, least, str(bad)], bad.is_empty())


## Each person sees a tip in the first match; a redraw keeps it; the next match shows none of those again.
func test_tips_each() -> void:
	DirAccess.remove_absolute(TableScreen.settings_path)
	await table_at("iphone", 0, [], FOUR)
	h.tips_seen = {}
	h.tip_turns = {}
	h.tip_last_turn = -1
	for turn in [0, 1]:
		h.s.turn = turn
		h.s.turn_count = 30 + turn
		h.s.phase = Rules.FATE
		h.view = "turn"
		h.tips = true
		h._refresh()
		await frames(3)
		check("player %d is told how to roll (%s)" % [turn + 1, h.tip_key], h.tip_key == "roll" and h.title.text.contains("ten times"))
		h._refresh()
		await frames(1)
		check("... and still after the page is drawn again", h.title.text.contains("ten times"))
		h.tips = false
		h._tip_close()
		check("... and no longer after a tap", not h.title.text.contains("ten times"))
	h.s.turn = 0
	h.tips = true
	check("player 1 is not told twice", h._tip_seen("roll"))
	h.s.turn = 2
	check("player 3 has not seen it", not h._tip_seen("roll"))
	h.new_match()
	check("the next match: nobody is told again", range(4).all(func(i):
		h.s.turn = i
		return h._tip_seen("roll")))
	h.tips = false


## On a computer's own turn: its hit on a person is that person's tip, a hit between computers is nobody's, and the
## last-round tip is the table's.
func test_tips_computer() -> void:
	await table_at("iphone", 2, [6, 5, 4], FOUR, func():
		h.s.seats[2].cpu = true
		h.s.seats[3].cpu = true)
	h.s.phase = Rules.GAMBIT
	h._refresh()
	await frames(3)
	var only := func(key: String) -> void:
		h._tip_close()
		h.tips_seen = {}
		h.tip_turns = {}
		for k in TableScreen.TIPS:
			if k != key:
				h.tips_seen[k] = true
		h.tips = true
	only.call("hit")
	h.tip_hit = [2, "strike", 1, -50]
	h._tip_check()
	check("a computer's Strike on player 2, on its own turn, gets its tip (%s)" % h.title.text.replace("\n", " "), h.tip_key == "hit" and h.title.text.contains("took 50"))
	check("... which is player 2's, not player 1's (%s)" % str(h.tips_seen.keys().filter(func(k): return str(k).begins_with("hit"))), h.tips_seen.has("hit_1") and not h.tips_seen.has("hit") and not h.tips_seen.has("hit_0"))
	only.call("hit")
	h.tip_hit = [2, "strike", 3, -50]
	h._tip_check()
	check("a hit between two computers is nobody's tip (%s)" % h.tip_key, h.tip_key == "" and h.tip_hit.is_empty())
	only.call("final")
	h.s.danse = true
	h.s.danse_turns = [9, 9, 9, 9]
	h.s.seats[1].points = 1000
	h._tip_check()
	check("the last-round tip comes on a computer's turn too (%s; last round %s)" % [h.tip_key, Rules.final_round(h.s)], Rules.final_round(h.s) and h.tip_key == "final")
	h.tips = false
	h._tip_close()


## The computer's line tells a fall into Purgatory from a turn that stays there.
func test_computer_purgatory() -> void:
	for c in [[[1, 2, 3], "Sloth went to Purgatory."], [[6, 5, 4], "Sloth stayed in Purgatory."]]:
		await table_at("iphone", 1, c[0], ["wrath", "sloth", "lust", "pride"], func():
			h.s.seats[1].cpu = true
			h.s.seats[1].purgatory = true)
		h.s.seats[1].last_roll = c[0]
		h.s.phase = Rules.END
		check("a computer in Purgatory that rolled %s: %s" % [str(c[0]), h.cpu_did()], h.cpu_did() == c[1])


func test_computer() -> void:
	for dev in devs:
		await table_at(dev, 1, [6, 5, 4], ["wrath", "gluttony", "lust", "pride"], func():
			h.s.seats[1].cpu = true
			h.s.seats[1].bought = 1
			h.s.seats[1].last_score = 150
			h.s.seats[1].used = {"bite": true})
		h.s.phase = Rules.GAMBIT
		h._refresh()
		await frames(3)
		var l: Label = h.did_label
		var place: Rect2 = h.lay.tokens.merge(h.lay.bottom)
		check("%s: a computer’s turn says what it did (%s), inside the empty place (%.0f of %.0f pt)" % [dev, l.text if l != null else "-", (l.get_line_count() * l.get_line_height() / h.pt_k) if l != null else 0.0, place.size.y],
			l != null and l.is_visible_in_tree() and l.text.replace("\n", " ").replace("\u00a0", " ") == "Gluttony rolled 150, bought a die, and used Voracious Bite." and l.get_line_count() * l.get_line_height() <= place.size.y * h.pt_k + 2.0)
	for dev in devs:
		await table_at(dev, 1, [5, 4, 3, 1], ["wrath", "sloth", "lust", "pride"], func():
			h.s.seats[1].cpu = true
			h.s.seats[1].bought = 1
			h.s.seats[1].last_score = 90)
		h.s.phase = Rules.GAMBIT
		h._refresh()
		await frames(3)
		var lines: PackedStringArray = h.did_label.text.split("\n")
		check("%s: no word stands alone on its last line (%s)" % [dev, " / ".join(lines)], h.did_label.get_line_count() == lines.size() and (lines.size() == 1 or lines[-1].replace("\u00a0", " ").contains(" ")))
	await table_at("iphone", 0, [6, 5, 4], FOUR)
	check("a person’s turn has no such line", h.cpu_did() == "")


func test_purgatory() -> void:
	for danse in [false, true]:
		await table_at("iphone", 0, [6, 5, 4], FOUR, func():
			h.s.danse = danse
			h.s.seats[3].purgatory = true
			h.s.seats[3].last_roll = [1, 2, 3])
		await frames(2)
		for i in 4:
			var held = h.panels[i].get("window").get_meta("held") if h.panels[i].has("window") and h.panels[i].window.has_meta("held") else (h.btn["sin%d" % i].get_meta("held") if h.btn["sin%d" % i].has_meta("held") else null)
			var chained: bool = held != null and held.get_children().any(func(c): return c is TableScreen._Chains)
			check("%s: player %d %s chains" % ["Danse Macabre" if danse else "an earlier round", i + 1, "has" if i == 3 else "has no"], chained == (i == 3))
		check("... and the score keeps its dark box (%s)" % h.panels[3].plate.get_meta("piece", ""), h.panels[3].plate.get_meta("piece", "") != "inset_danger")


func test_howto() -> void:
	check("How to play is four pages", TableScreen.HOWTO.size() == 4)
	check("... each with a title", range(4).all(func(i): return TableScreen.RULES_HEAD.has(i)))
	var page: String = TableScreen.HOWTO[3]
	for key in Rules.FREE_KEYS:
		check("the Danse Macabre page names %s, which goes free" % Sins.ability_name(key), page.contains(Sins.ability_name(key)))
	for dev in devs:
		await table_at(dev, 0, [6, 5, 4], FOUR)
		h._on_help("menu")
		var bad: Array = []
		for at in 2 * TableScreen.HOWTO.size():
			var i: int = at % 4
			if at == 4:   # again from setup, where the first page has Practice match too
				await screen([], 0, true, [], tall_of(dev))
				tap("setup_rules")
			h.rules_i = i
			h._refresh()
			await frames(4)
			for sc in h.rules_page.find_children("*", "ScrollContainer", true, false):
				if sc.is_visible_in_tree() and sc.get_child_count() > 0 and sc.get_child(0).size.y > sc.size.y + 1.0:
					bad.append("page %d scrolls (%.0f of %.0f)" % [i + 1, sc.get_child(0).size.y / h.pt_k, sc.size.y / h.pt_k])
			var screen_r: Rect2 = h.get_global_rect()
			for b in h.rules_page.find_children("*", "BaseButton", true, false):
				if b.is_visible_in_tree() and b.get_global_rect().end.y > screen_r.end.y - 5.0 * h.pt_k:
					bad.append("page %d: %s is off the foot by %.0f pt" % [i + 1, b.text, (b.get_global_rect().end.y - screen_r.end.y) / h.pt_k])
			for l in h.rules_page.find_children("*", "Label", true, false):
				if l.is_visible_in_tree() and l.text.length() > 20:
					var r: Rect2 = l.get_global_rect()
					var panel: Control = l.get_parent()
					while panel != null and not (panel is PanelContainer):
						panel = panel.get_parent() as Control
					if not screen_r.encloses(r) or (panel != null and not panel.get_global_rect().grow(1.0).encloses(r)):
						bad.append("page %d’s words leave their panel" % (i + 1))
		check("%s: the four pages fit: %s" % [dev, str(bad)], bad.is_empty())


func test_words() -> void:
	await table_at("iphone", 0, [6, 5, 4], FOUR)
	for i in 4:
		h.s.turn = i
		var lines: Array = h._danse_lines()
		var key: String = Sins.INFO[h.s.seats[i].sin].t2.key
		check("when Danse Macabre starts, %s’s card names what goes free: %s" % [FOUR[i], lines[0]], str(lines[0]).contains(Sins.ability_name(key)) == Rules.FREE_KEYS.has(key))

## Drives the step 1 pass-and-play screen (ui/table_screen.gd) as taps would: every tap presses a button that is on screen.
## godot --headless --path . --script res://tests/table_test.gd
extends SceneTree

const TableScreen = preload("res://ui/table_screen.gd")
const Rules = preload("res://game/rules.gd")

var _fails := 0
var h
var frame: Control   # holds the screen when it is tested at a height other than 1920


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()   # past the script every die shows 4


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


## A fresh screen on scripted dice (or random ones, seeded).
## tall: a screen of another height, as a taller phone gives (the screen fills a 1080 x tall frame).
func screen(faces = null, seed_value := 1, card := false, sins := ["wrath", "pride", "gluttony", "envy"], tall := 1920) -> void:
	if h != null:
		h.queue_free()
	if frame != null:
		frame.queue_free()
		frame = null
	h = TableScreen.new()
	if faces != null:
		h.rng = Faces.new(faces)
	else:
		h.rng = RandomNumberGenerator.new()
		h.rng.seed = seed_value
	h.sins = sins
	h.size = Vector2(1080, tall)
	if tall == 1920:
		root.add_child(h)
	else:
		frame = Control.new()
		frame.size = Vector2(1080, tall)
		root.add_child(frame)
		frame.add_child(h)
	await process_frame
	await process_frame
	if not card:
		tap("deal")   # the How to play card, tested in test_howto: the Sins as dealt (the fixed ones here)


## Is this button on screen and able to be tapped?
func can_tap(key: String) -> bool:
	return h.btn.has(key) and h.btn[key].is_visible_in_tree() and not h.btn[key].disabled


## Taps a button; a tap on one that is missing or switched off fails the test.
## 0.27.0: a result card that comes up after an ability is tapped away at once (auto_result), its words kept in results.
func tap(key: String) -> void:
	if not can_tap(key):
		check("tap '%s' (on screen: %s)" % [key, ", ".join(h.btn.keys())], false)
		return
	h.btn[key].pressed.emit()
	if auto_result and key != "result_ok" and h.result_card.visible:
		results.append(h.result_text.text + " | " + h.result_changes.text)
		h.btn["result_ok"].pressed.emit()


var auto_result := true
var results: Array = []


## The buttons on screen, not counting How to play, Match log, the Sins' names and Spark of Rage on a roll.
func acts() -> int:
	var n := 0
	for k in h.btn:
		if k != "menu" and k != "log" and not k.begins_with("sin") and not k.begins_with("spark"):
			n += 1
	return n


## Ready, roll (Lust scores without swapping) and pass, for the player whose turn it is; n times.
func turns(n := 1) -> void:
	for i in n:
		tap("ready")
		tap("roll")
		if can_tap("settle"):
			tap("settle")
		tap("pass")


## Gives a seat points as the rules would (so 350 opens Tier 2) and redraws.
func give(seat: int, points: int) -> void:
	Rules.add_points(h.s, seat, points)
	h._refresh()


func shown() -> String:
	return h.title.text + " " + h.text.text


func _initialize() -> void:
	await test_howto()
	await test_picker()
	await test_first_turn()
	await test_purgatory()
	await test_buy()
	await test_win()
	await test_sin_card()
	await test_abilities()
	await test_two_players()
	await test_log()
	await test_display()
	await test_fits()
	await test_fits(2000)
	await test_fits(2124)
	await test_roomy()
	await test_fill()
	await test_transitions()
	await test_free()
	await test_menus()
	await test_result_card()
	await test_bought_die()
	await test_allure_pairs()
	await test_whole_match()
	print("table_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func test_howto() -> void:
	await screen([4, 5, 1], 1, true)
	check("a match opens on the How to play card: 2, 3 or 4 players with 4 chosen, Deal them out and Pick Sins, and no Got it yet", h.howto.is_visible_in_tree() and can_tap("deal") and can_tap("pick")
		and can_tap("seats2") and can_tap("seats3") and can_tap("seats4") and acts() == 5 and h.seats == 4 and not h.got_btn.is_visible_in_tree())
	var all := " ".join(h.HOWTO)
	check("the card is at most eight lines", h.HOWTO.size() <= 8)
	var facts := ["1000", "40, 50 or 60", "Purgatory", "one die showing 1, 2 or 3", "20", "one die a turn", "not binding", "pass the phone", "Tap a Sin", "One ability a turn"]
	var missing := []
	for f in facts:
		if not all.contains(f):
			missing.append(f)
	check("the card covers the goal, the roll, Purgatory, buying, the Sins, promises and passing (missing: %s)" % ", ".join(missing), missing.is_empty())
	check("the card no longer speaks of the gifts that were cut", not all.contains("give points") and not all.contains("lend") and not all.contains("for someone"))
	await process_frame
	check("the card fits the screen (buttons end at %d of 1920)" % int(h.start_row.get_global_rect().end.y), h.start_row.get_global_rect().end.y <= 1920.0)
	tap("deal")
	check("Deal them out shows the table: pass the phone to Player 1", not h.howto.visible and can_tap("ready") and can_tap("menu") and h.panels[0].sin.text == "Wrath")
	tap("menu")
	tap("menu_rules")
	check("How to play brings the card back; before the first turn the players and the Sins can still be changed, and Got it closes it", h.howto.visible and can_tap("got_it") and can_tap("seats2")
		and can_tap("deal") and can_tap("pick") and acts() == 6)
	await frames()
	check("with Got it too the card still fits the screen (it ends at %d of 1920)" % int(h.got_btn.get_global_rect().end.y), h.got_btn.get_global_rect().end.y <= 1920.0)
	tap("got_it")
	tap("ready")
	tap("roll")
	tap("menu")
	tap("menu_rules")
	check("once a turn has begun the card has one button: the players and the Sins are fixed", can_tap("got_it") and acts() == 1 and not h.count_row.is_visible_in_tree() and not h.start_row.is_visible_in_tree())
	tap("got_it")
	check("the card can be read mid-turn and nothing changes", can_tap("pass") and can_tap("buy") and h.panels[0].points.text == "90")


## The words of one Sin's entry in the picker.
func entry(sin: String) -> String:
	var out := []
	for l in h.btn["pick_" + sin].get_parent().get_child(0).get_children():
		out.append(l.text)
	return " | ".join(out)


## Sin picking (Ben, 2026-11-26): the phone goes round in seat order and each player taps a free Sin.
func test_picker() -> void:
	await screen([], 1, true, [])
	tap("pick")
	var free := true
	for sin in h.Config.SINS:
		free = free and can_tap("pick_" + sin)
	check("Pick Sins opens the picker for Player 1: seven Sins, all free, and Back", h.pick_card.is_visible_in_tree() and h.pick_title.text == "Player 1: pick your Sin" and free and can_tap("pick_back") and acts() == 8)
	check("each Sin shows its name and a line for each ability, in the cards' words (%s)" % entry("wrath"), entry("wrath") ==
		"Wrath | Spark of Rage: %s | Vengeful Strike (50): %s" % [h.Sins.card("spark").text, h.Sins.card("strike").text])
	await frames()
	var wide := 0.0
	for sin in h.Config.SINS:
		wide = maxf(wide, h.btn["pick_" + sin].get_parent().get_global_rect().end.x)
	check("the picker fits the screen (Back ends at %d of 1920, the entries at %d of 1080)" % [int(h.pick_back_btn.get_global_rect().end.y), int(wide)],
		h.pick_back_btn.get_global_rect().end.y <= 1920.0 and wide <= 1080.0 and h.btn.pick_wrath.get_global_rect().position.y >= h.pick_title.get_global_rect().end.y)
	tap("pick_lust")
	check("then Player 2 picks; Lust is taken: switched off, and says by whom", h.pick_title.text == "Player 2: pick your Sin" and not can_tap("pick_lust") and entry("lust").begins_with("Lust  ·  taken by Player 1")
		and can_tap("pick_wrath") and h.picks == ["lust"])
	h._on_pick("lust")
	check("a taken Sin cannot be picked again", h.picks == ["lust"] and h.pick_title.text == "Player 2: pick your Sin")
	tap("pick_back")
	check("Back returns to the How to play card and drops the picks", not h.pick_card.visible and h.howto.is_visible_in_tree() and can_tap("pick") and can_tap("deal") and h.picks.is_empty())
	tap("pick")
	check("picking starts again with every Sin free", can_tap("pick_lust") and h.pick_title.text == "Player 1: pick your Sin")
	for sin in ["gluttony", "envy", "wrath"]:
		tap("pick_" + sin)
	check("three picked: Player 4 chooses among the four left", h.pick_title.text == "Player 4: pick your Sin" and not can_tap("pick_wrath") and can_tap("pick_sloth") and h.howto.visible)
	tap("pick_sloth")
	var got := []
	for i in 4:
		got.append(h.panels[i].sin.text)
	check("after the last pick the table opens with those Sins in seat order (%s)" % ", ".join(got), not h.pick_card.visible and not h.howto.visible and h.title.text == "Pass the phone to Player 1"
		and got == ["Gluttony", "Envy", "Wrath", "Sloth"] and h.s.seats[3].sin == "sloth" and h.s.seats[0].points == 0)
	tap("menu")
	tap("menu_rules")
	check("before the first turn the card still offers Deal them out and Pick Sins, and Got it keeps the picks", can_tap("got_it") and can_tap("deal") and can_tap("pick"))
	tap("got_it")
	tap("ready")
	check("and the match plays on with the picked Sins", can_tap("roll") and h.panels[0].sin.text == "Gluttony")
	# two players: two picks, and the cards in their two-player words
	await screen([], 1, true, [])
	tap("seats2")
	tap("pick")
	check("2 players: the picker shows the two-player cards", entry("lust").contains("you each secretly pick 1 of your own dice") and entry("gluttony").contains("Steal 20 from the other player"))
	tap("pick_pride")
	tap("pick_lust")
	check("2 players: two picks start the match", not h.pick_card.visible and h.s.seats.size() == 2 and h.s.seats[0].sin == "pride" and h.s.seats[1].sin == "lust" and can_tap("ready"))
	# Deal them out is still the random deal
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for seed_value in 12:
		await screen(null, seed_value, false, [])
		var mine := {}
		for p in h.s.seats:
			mine[p.sin] = true
			seen[p.sin] = true
		if mine.size() != 4:
			seen["bad"] = true
	check("Deal them out deals four different Sins at random (%d of 7 seen in 12 deals)" % seen.size(), not seen.has("bad") and seen.size() >= 6)


## The short reason shown on a die that cannot be tapped ("" if it has none).
func mark(key: String) -> String:
	for c in h.btn[key].get_children():
		if c is Label:
			return c.text
	return ""


func test_first_turn() -> void:
	await screen([4, 5, 1,  6, 6, 6])
	check("it opens on: pass the phone to Player 1", h.title.text == "Pass the phone to Player 1" and can_tap("ready") and acts() == 1)
	var ok := true
	for i in 4:
		var n: Dictionary = h.panels[i]
		ok = ok and n.points.text == "0" and n.dice.text == "3 dice" and n.points.is_visible_in_tree() and n.dice.is_visible_in_tree()
	check("all four players show 0 points and 3 dice", ok)
	check("each player's Sin is shown", h.panels[0].sin.text == "Wrath" and h.panels[3].sin.text == "Envy")
	check("the header shows the goal and the supply", h.header.text.contains("1000") and h.header.text.contains("6 dice"))
	check("Player 1 is marked as the turn", h.panels[0].tag.text == "TURN" and h.panels[1].tag.text == "")
	tap("ready")
	check("then one Roll button, and the rules of the roll", can_tap("roll") and acts() == 1 and h.btn.roll.text == "Roll 3 dice" and shown().contains("Purgatory") and shown().contains("40, 50 or 60"))
	tap("roll")
	check("the result and what it scored", shown().contains("You rolled 4, 5, 1 and scored 90."))
	check("the panel shows 90 points, the roll and its score", h.panels[0].points.text == "90" and h.panels[0].roll.get_child_count() == 3 and h.panels[0].scored.text == "scored 90")
	check("the Gambit Phase offers Buy, the Sin's abilities and Pass, and no gifts", can_tap("buy") and can_tap("pass") and h.btn.has("strike") and not h.btn.has("points") and not h.btn.has("lend") and not h.btn.has("die")
		and acts() == 3 and h.title.text == "Player 1: buy, use abilities, then pass")
	tap("pass")
	check("passing asks for the phone to go to Player 2", h.title.text == "Pass the phone to Player 2" and h.panels[1].tag.text == "TURN" and h.panels[0].tag.text == "LEADING")
	tap("ready")
	tap("roll")
	check("Player 1's last roll stays on screen after Player 2 rolls", h.panels[0].roll.get_child_count() == 3 and h.panels[0].scored.text == "scored 90" and h.panels[1].points.text == "180")


func test_purgatory() -> void:
	# P1 into Purgatory; P2-P4 score; P1 no low die: stays; P2-P4; P1 one low: out (0.26.0: one low die frees you)
	await screen([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 4, 5])
	tap("ready")
	tap("roll")
	check("all dice 1-3: the screen says Purgatory, 0 scored, turn over", shown().contains("Purgatory") and shown().contains("score 0") and h.panels[0].tag.text.contains("IN PURGATORY"))
	check("in Purgatory the only button is Pass", can_tap("pass") and acts() == 1)
	tap("pass")
	for i in 3:
		tap("ready")
		tap("roll")
		tap("pass")
	check("Purgatory status stays visible on other players' turns", h.panels[0].tag.text.contains("IN PURGATORY"))
	check("the handover says they are in Purgatory", shown().contains("in Purgatory"))
	tap("ready")
	check("the roll screen explains how to get out", shown().contains("one showing 1, 2 or 3 frees you"))
	tap("roll")
	check("no low die: stays in, scores nothing, and says why", shown().contains("No die showing 1, 2 or 3: you need one") and h.panels[0].points.text == "0" and acts() == 1 and can_tap("pass"))
	tap("pass")
	for i in 3:
		tap("ready")
		tap("roll")
		tap("pass")
	tap("ready")
	tap("roll")
	check("one low die: out of Purgatory, the roll scores, the Gambit Phase opens", shown().contains("out of Purgatory") and h.panels[0].points.text == "90" and not h.panels[0].tag.text.contains("PURGATORY") and can_tap("buy"))


func test_buy() -> void:
	await screen([4, 1, 1,  1, 1, 5])
	tap("ready")
	tap("roll")
	tap("buy")
	check("Buy takes 20 points and adds a die", h.panels[0].points.text == "20" and h.panels[0].dice.text == "4 dice" and h.header.text.contains("5 dice"))
	check("the screen says the die rolls from your next turn", shown().contains("next turn"))
	check("after one die the Buy button is off and says why", h.panels[0].points.text == "20" and not can_tap("buy") and h.btn.buy.text.contains("only one die a turn"))
	h.s.seats[0].bought = 0
	h.s.seats[0].points = 0
	h._refresh()
	check("with 0 points the Buy button is off and says why", h.panels[0].points.text == "0" and not can_tap("buy") and h.btn.buy.text.contains("need 20"))
	h.s.supply = 0
	h.s.seats[0].points = 100
	h._refresh()
	check("with an empty supply the Buy button is off and says why", not can_tap("buy") and h.btn.buy.text.contains("supply is empty"))


func test_win() -> void:
	await screen([6, 1, 1,  4, 4, 4])
	h.s.seats[0].points = 940
	h._refresh()
	tap("ready")
	tap("roll")
	check("1000 is no win on the spot (0.25.0): FINAL ROUND and the score to beat are shown, and the turn goes on (%s)" % h.final_label.text,
		h.s.winner == -1 and h.final_box.is_visible_in_tree() and h.final_title.text == "FINAL ROUND" and h.final_label.text.contains("Score to beat: 1000, Player 1")
		and h.panels[0].tag.text.begins_with("SCORE TO BEAT")
		and h.final_label.text.contains("after Player 4's turn") and h.final_label.text.contains("a tie goes to the later player") and can_tap("pass"))
	tap("pass")
	turns(2)
	check("FINAL ROUND stays up until the round ends", h.s.winner == -1 and h.final_box.is_visible_in_tree() and h.title.text == "Pass the phone to Player 4")
	turns(1)
	check("the winner screen names the winner at the end of the round, and FINAL ROUND is gone", h.title.text == "Player 1 wins!" and h.panels[0].tag.text.contains("WINNER") and shown().contains("1000")
		and not h.final_box.visible)
	check("the winner screen offers Match log, Restart match, Sin selection and Main menu", can_tap("log_win") and can_tap("end_restart") and can_tap("end_sins") and can_tap("end_menu") and acts() == 4)
	tap("end_sins")
	check("a new match opens on the How to play card again, with the number of players, the Sins to choose, Main menu and the finished match's log (%s)" % ", ".join(h.btn.keys()), can_tap("deal") and can_tap("pick") and can_tap("seats2") and can_tap("sins_menu") and can_tap("last_log") and acts() == 6)   # acts() leaves out keys starting "sin"
	tap("deal")
	var fresh := true
	for i in 4:
		fresh = fresh and h.panels[i].points.text == "0" and h.panels[i].dice.text == "3 dice" and h.panels[i].roll.get_child_count() == 1
	check("a new match: everyone at 0 with 3 dice and no roll, Player 1 to start", fresh and h.title.text == "Pass the phone to Player 1")
	# no win while in Purgatory
	await screen([1, 1, 1])
	h.s.seats[0].points = 1000
	h._refresh()
	tap("ready")
	tap("roll")
	check("1000 points and a roll into Purgatory: no winner, and the screen says why", h.s.winner == -1 and shown().contains("cannot win while in Purgatory") and can_tap("pass"))


## The size the seats' boxes are at now: [name line to dice line, padding top, padding bottom, between boxes, above the heading, a die].
func gaps() -> Array:
	return [h.panels[0].col.get_theme_constant("separation"), int(h.panels[0].box.get_content_margin(SIDE_TOP)), int(h.panels[-1].box.get_content_margin(SIDE_BOTTOM)),
		h.panel_box.get_theme_constant("separation"), h.title_gap.get_theme_constant("margin_top"), int(h.panels[0].dice.custom_minimum_size.y)]


const COMPACT := [4, 12, 12, 10, 0, 64]


func frames(n := 3) -> void:
	for i in n:
		await process_frame


## Every view at its fullest stays inside a 1080 x 1920 screen, and inside a taller one. The boxes are roomy in the turn's
## own views and compact, as they have always been at 1920, in a form that would not fit with roomy ones.
func test_fits(height := 1920) -> void:
	await screen([1, 6, 6, 6, 6, 6, 6], 1, false, ["wrath", "pride", "gluttony", "envy"], height)
	await frames()
	var roomy: Array = gaps()
	check("at %d tall with 4 players the boxes open roomy (%s), and before the fill no bigger than half as tall again (%d, fill %d)" % [height, str(roomy), int(h.panels[1].panel.size.y), h.fill],
		not h.tight and roomy != COMPACT and h.panels[1].panel.size.y - h.fill <= 1.5 * h.CARD_COMPACT)
	var worst := 0.0
	var where := ""
	var was := {}
	var seen := {}
	tap("ready")
	# the fullest table: everyone with many dice rolled, and 4-digit scores
	for p in h.s.seats:
		p.points = 600
		p.dice = 4
		p.last_roll = [6, 6, 6, 6]
		p.last_score = 240
		p.purgatory = true
	h.s.seats[0].purgatory = false
	h.s.seats[0].last_roll = []
	h.s.seats[1].dice = 6
	h.s.seats[1].last_roll = [6, 6, 6, 6, 6, 6]
	h.s.supply = 0
	# the longest rows: an ability's share under every score, and every tag the turn player can show
	for i in 4:
		h.shares[i] = ["Slow Drip +40", 40]
	h.s.seats[0].used = {"spark": true, "strike": true}
	h.s.seats[0].armed = true
	h.s.seats[0].lethargic = true
	h._refresh()
	# the forms: Vengeful Strike's two steps, and Spark of Rage picking a die on the fullest roll
	h.s.seats[0].tier2 = true
	var steps := [["", "roll"], ["roll", "gambit"], ["strike", "strike: pick a player"], ["target1", "strike: the target chooses"], ["choose_points", ""], ["spark1", "spark: pick a die"]]
	for st in steps:
		if st[0] == "strike" or st[0] == "spark1":
			# the forms open from a turn with its abilities unused (0.27.0: one ability a turn, so again before Spark of Rage)
			h.s.seats[0].used = {}
			h._refresh()
		if st[0] != "":
			tap(st[0])
		if st[1] == "":
			continue
		if st[1] == "gambit":
			for p in h.s.seats:
				p.purgatory = false
			h._refresh()
		h.event = "Player 1 (Wrath) used Entangling Allure on Player 2 and Player 3: they picked a 5 and a 5. A match: Player 1 took that die from Player 3, to keep. Superiority: Player 1 lost 20 for targeting Player 2."
		h._refresh()
		await process_frame
		await process_frame
		await process_frame
		var bottom: float = h.buttons.get_global_rect().end.y
		if bottom > worst:
			worst = bottom
			where = st[1]
		was[st[1]] = gaps()
		seen[st[1]] = int(bottom)
	check("the buttons end inside the screen in every view (lowest: %d of %d, in %s; all: %s)" % [int(worst), height, where, str(seen)], worst > 0 and worst <= float(height))
	check("at %d the turn's own views at their fullest keep the roomy boxes (roll %s, Gambit %s)" % [height, str(was.roll), str(was.gambit)], was.roll == roomy and was.gambit == roomy)
	tap("back")
	await frames()
	check("and when a form closes the boxes are roomy again (%s)" % str(gaps()), not h.tight and gaps() == roomy and h.buttons.get_global_rect().end.y <= float(height))
	# a view too tall for roomy boxes is shown with compact ones: a long notice stands in for it, now the gift forms are gone
	var long_event: String = h.event
	h.s.seats[0].spark_used = true   # no Spark of Rage button on the rows, as when the two numbers below were taken
	h.event = " ".join([long_event, long_event, long_event, long_event])
	h._refresh()
	await frames()
	var compact_rows: float = h.panel_box.size.y
	var compact_box: float = h.panels[0].panel.size.y
	if height == 1920:
		# 826 and 199: the four boxes, and one of them, as they were with this table before there were two sizes
		check("at %d a view that does not fit with roomy boxes is shown with compact ones (%s; the four are %d high, one %d)" % [height, str(gaps()), int(compact_rows), int(compact_box)],
			h.tight and gaps() == COMPACT and int(compact_rows) == 826 and int(compact_box) == 199)
	h.event = long_event
	h._refresh()
	await frames()
	check("and with the view back to its size the boxes are roomy again (%s)" % str(gaps()), not h.tight and gaps() == roomy)
	var wide := 0.0
	for n in h.panels:
		wide = maxf(wide, n.points.get_global_rect().end.x)
	check("the panels stay inside the 1080 width (%d)" % int(wide), wide <= 1080.0)
	var clear := 1000.0
	var gap := 1000.0
	for n in h.panels:
		clear = minf(clear, n.box.get_content_margin(SIDE_LEFT) - n.box.get_border_width(SIDE_LEFT))
		clear = minf(clear, n.box.get_content_margin(SIDE_RIGHT) - n.box.get_border_width(SIDE_RIGHT))
		gap = minf(gap, n.sin.get_global_rect().position.x - n.sin.get_parent().get_child(0).get_global_rect().end.x)
	check("every row, the turn row with its thick border too, keeps 20 or more clear between border and content (%d), and 28 between name and Sin (%d)" % [int(clear), int(gap)],
		h.panels[0].box.get_border_width(SIDE_LEFT) == h.BORDER_TURN and clear >= 20.0 and gap >= 28.0)
	# the widest row: six dice, a share under the score, and Spark of Rage on it
	h.s.seats[0].used = {}
	h.s.seats[0].spark_used = false
	h._refresh()
	await process_frame
	await process_frame
	await process_frame
	check("six dice beside a share and the Spark of Rage button stay on one line (dice %d high, their line %d wide of the %d counted on, button ends at %d of 1080)" % [
		int(h.panels[1].roll.size.y), int(h.panels[1].roll.size.x), h.DICE_ROOM, int(h.panels[1].spark.get_global_rect().end.x)],
		h.panels[1].spark.is_visible_in_tree() and h.panels[1].roll.get_child_count() == 6 and h.panels[1].roll.size.y < 2.0 * h.DIE and h.panels[1].roll.size.x >= h.DICE_ROOM
		and h.panels[1].spark.get_global_rect().end.x <= 1080.0)
	check("the top row with Match log and How to play stays inside the 1080 width (%d)" % int(h.help_btn.get_global_rect().end.x), h.help_btn.get_global_rect().end.x <= 1080.0 and h.log_btn.is_visible_in_tree())


## At phone height (2340) the boxes take the height a view leaves unused, up to FILL_MAX each: no empty band above the
## buttons in the Gambit view, the same fill however often the page is laid out again, and none while compact.
func test_fill() -> void:
	await screen([4, 5, 1], 1, false, ["wrath", "pride", "gluttony", "envy"], 2340)
	tap("ready")
	tap("roll")
	await frames()
	var band: float = (2340.0 - h.page_bottom) - h.buttons.get_global_rect().end.y
	var under: float = h.buttons.get_global_rect().position.y - h.text.get_global_rect().end.y
	check("at 2340, 4 players, Gambit: the boxes take the unused height (fill %d of %d), buttons end %d above the margin, %d between the text and the buttons" % [h.fill, h.FILL_MAX, int(band), int(under)],
		not h.tight and h.fill > 0 and h.fill <= h.FILL_MAX and absf(band) <= 1.0 and (h.fill == h.FILL_MAX or under <= 4.0 * 10 + 4))
	var was: int = h.fill
	var tall: float = h.panels[0].panel.size.y
	h._refresh()
	await frames()
	h._fit()
	await frames()
	check("laid out again, the fill stays %d (now %d) and the boxes %d high (now %d)" % [was, h.fill, int(tall), int(h.panels[0].panel.size.y)], h.fill == was and int(h.panels[0].panel.size.y) == int(tall))
	h.event = " ".join(["Player 1 (Wrath) used Entangling Allure on Player 2 and Player 3: they picked a 5 and a 5. A match: Player 1 took that die from Player 3, to keep."].map(func(x): return x + " " + x + " " + x))
	h._refresh()
	await frames()
	check("a long last move takes height from the fill (now %d, was %d), and the buttons still end inside the screen (%d)" % [h.fill, was, int(h.buttons.get_global_rect().end.y)],
		h.fill < was and h.buttons.get_global_rect().end.y <= 2340.0 - h.page_bottom + 1.0)


## 0.27.0: after every ability a full-screen result card says who used what on whom and what changed; a tap closes it.
func test_result_card() -> void:
	auto_result = false
	await screen([4, 1, 1,  6, 5, 1,  2])
	give(0, 360)
	give(1, 500)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target1")
	tap("choose_points")
	check("a result card covers the table, and the only button is the card (%s)" % ", ".join(h.btn.keys()), h.result_card.is_visible_in_tree() and can_tap("result_ok") and h.btn.size() == 1)
	check("it names the ability, who used it on whom, and the points (%s / %s)" % [h.result_text.text, h.result_changes.text], h.result_title.text == "Vengeful Strike"
		and h.result_text.text.contains("Player 1 (Wrath) used Vengeful Strike (free) on Player 2") and h.result_changes.text.contains("Player 2: 500 to 450 points (-50)"))
	tap("result_ok")
	check("a tap goes back to the turn", not h.result_card.visible and can_tap("pass"))
	tap("pass")
	tap("ready")
	tap("roll")
	tap("spark1")
	tap("d1_0")
	check("Spark of Rage: the dice that changed are on it (%s)" % h.result_changes.text, h.result_card.visible and h.result_changes.text.contains("Player 2's roll: 6, 5, 1, now 2, 5, 1"))
	tap("result_ok")
	auto_result = true


## 0.27.0: a die bought shows on the card at once, greyed and marked for the next turn, until that turn.
func test_bought_die() -> void:
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	tap("buy")
	var ghosts: Array = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("ghost"))
	check("after buying, a fourth die shows greyed with 'next turn' on it", ghosts.size() == 1 and _texts(ghosts[0]).has("next\nturn") and h.n_dice(0).size() == 3)
	tap("pass")
	ghosts = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("ghost") and not c.is_queued_for_deletion())
	check("it stays on the card through the others' turns", ghosts.size() == 1)
	turns(3)
	tap("ready")
	ghosts = h.panels[0].roll.get_children().filter(func(c): return c.has_meta("ghost") and not c.is_queued_for_deletion())
	check("on the buyer's next turn it is a die like the others: no mark, and 4 dice to roll", ghosts.is_empty() and h.btn.roll.text == "Roll 4 dice")


## 0.27.0: Entangling Allure only on two players who share a die value; the others are greyed with the reason.
func test_allure_pairs() -> void:
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	h.s.seats[1].last_roll = [6, 5, 4]
	h.s.seats[2].last_roll = [3, 2, 1]
	h.s.seats[3].last_roll = [1, 1, 2]
	tap("ready")
	h.s.rng = Faces.new([4, 4, 4])
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	check("Player 2 shares no value with anyone: greyed with the reason; Players 3 and 4 can be chosen", not can_tap("target1") and h.btn.target1.text.contains("Shares no value") and can_tap("target2") and can_tap("target3"))
	tap("target2")
	check("with Player 3 chosen, only players who share a value with them stay open", can_tap("target3") and not can_tap("target1") and not can_tap("use"))
	tap("target3")
	check("the pair that shares a 1 and a 2 can be used", can_tap("use"))
	tap("back")
	h.s.seats[3].last_roll = [6, 6, 6]
	h.s.seats[2].last_roll = [3, 3, 3]
	h.s.seats[1].last_roll = [5, 5, 4]
	h._refresh()
	check("when no two players share a value the button is off and says why (%s)" % h.btn.allure.text, not can_tap("allure") and h.btn.allure.text.contains("No two players share a die value"))


## A match with one move logged, then the Menu: returns the logged line.
func _one_move() -> String:
	await screen([4, 5, 1])
	tap("ready")
	tap("roll")
	return h.log.lines()[0]


## 0.27.0: the main menu, the Menu in a match with a confirm before each way out, and the last match's log kept across
## all three until the next match's first roll.
func test_menus() -> void:
	# the main menu, as the app opens
	await screen([], 1, true)
	h.main_menu.visible = true
	h._refresh()
	check("the main menu: the splash (the Master and the title), Play, How to play and the version; no Last match log before any match", can_tap("play") and can_tap("main_rules") and not can_tap("last_log") and acts() == 2
		and _texts(h.main_menu).has("Version %s" % h.Version.VERSION) and h.main_menu.get_child(0).texture == h.SPLASH_BG and h.menu_title.text == "Sinners' Gambit")
	tap("main_rules")
	check("How to play from the main menu: the rules and Close only", h.howto.is_visible_in_tree() and can_tap("got_it") and h.got_btn.text == "Close" and acts() == 1)
	tap("got_it")
	check("Close goes back to the main menu", can_tap("play") and h.main_menu.visible)
	tap("play")
	check("Play opens Sin selection: the players, Deal them out, Pick Sins and Main menu", can_tap("deal") and can_tap("pick") and can_tap("seats3") and can_tap("sins_menu") and not h.main_menu.visible)

	# Restart match
	var line: String = await _one_move()
	tap("menu")
	check("Menu in a match: Restart match, Back to Sin selection, Main menu, How to play and Close", can_tap("menu_restart") and can_tap("menu_sins") and can_tap("menu_main") and can_tap("menu_rules") and can_tap("menu_close") and acts() == 5)
	tap("menu_restart")
	check("Restart asks first", h.confirm_card.is_visible_in_tree() and can_tap("confirm_yes") and can_tap("confirm_no") and h.confirm_title.text == "Restart the match?")
	tap("confirm_no")
	check("Cancel keeps the match as it was", h.log.lines() == [line] and h.game_menu.visible and h.s.seats[0].points == 90)
	tap("menu_restart")
	tap("confirm_yes")
	check("Restart: the same Sins and seats from the start, and the last match's log kept", h.s.seats[0].points == 0 and h.s.seats[0].sin == "wrath" and h.s.seats.size() == 4 and h.log.entries.is_empty()
		and h.last_log != null and h.last_log.lines() == [line] and h.title.text == "Pass the phone to Player 1")
	tap("ready")
	tap("roll")
	check("the new match's first roll lets the last match's log go", h.last_log == null and h.log.lines().size() == 1)

	# Back to Sin selection
	line = await _one_move()
	tap("menu")
	tap("menu_sins")
	tap("confirm_yes")
	check("Back to Sin selection keeps the log, and Sin selection shows Last match log", h.howto.visible and can_tap("deal") and can_tap("last_log") and h.last_log.lines() == [line])
	tap("last_log")
	check("Last match log shows that match", h.log_card.is_visible_in_tree() and log_shown().has(line))
	tap("close_log")
	tap("deal")
	tap("ready")
	tap("roll")
	check("and the first roll of the next match lets it go", h.last_log == null)

	# Main menu
	line = await _one_move()
	tap("menu")
	tap("menu_main")
	tap("confirm_yes")
	check("Main menu keeps the log, and the main menu shows Last match log", h.main_menu.visible and can_tap("last_log") and can_tap("play") and h.last_log.lines() == [line])
	tap("last_log")
	tap("copy_log")
	check("Copy log there copies the last match", h.copied.contains(line) and h.copied.begins_with("Sinners' Gambit"))
	tap("close_log")
	tap("play")
	check("Play: Sin selection still offers the last match's log", can_tap("last_log") and can_tap("deal"))
	tap("deal")
	tap("ready")
	tap("roll")
	check("until the next match's first roll", h.last_log == null)


## Every Label's words under a node.
func _texts(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label:
			out.append(c.text)
		out.append_array(_texts(c))
	return out


## 0.26.0: a free attack says FREE on its button and "(free)" in the log; FINAL ROUND still fits a 1920 screen.
func test_free() -> void:
	await screen([4, 1, 1])
	give(0, 360)
	give(1, 500)
	tap("ready")
	tap("roll")
	check("within 150 of the leader and not the leader: Vengeful Strike says FREE (%s)" % h.btn.strike.text, h.btn.strike.text.begins_with("Vengeful Strike (FREE)") and can_tap("strike"))
	tap("strike")
	tap("target1")
	tap("choose_points")
	check("a free Strike: Wrath pays nothing and the log says free (%s)" % h.log.lines()[-1], h.panels[0].points.text == "400" and h.log.lines()[-1].contains("Vengeful Strike (free)")
		and h.log.lines()[-1].contains("[+0, total 400; Player 2 -50, total 450]"))
	await screen([4, 1, 1])
	give(0, 360)
	give(1, 700)
	tap("ready")
	tap("roll")
	check("more than 150 behind: the cost is shown (%s)" % h.btn.strike.text, h.btn.strike.text.begins_with("Vengeful Strike (50)"))
	# the final round at 1920, with a long last move: the page still ends inside the screen
	h.s.seats[1].points = 1010
	h.event = "Player 1 (Wrath) used Entangling Allure on Player 2 and Player 3: they picked a 5 and a 5. A match: Player 1 took that die from Player 3, to keep."
	h._refresh()
	await frames()
	check("FINAL ROUND at 1920: the banner is up and the buttons end inside the screen (%d)" % int(h.buttons.get_global_rect().end.y),
		h.final_box.is_visible_in_tree() and h.buttons.get_global_rect().end.y <= 1920.0 and h.panels[1].tag.text.begins_with("SCORE TO BEAT"))


## With the transitions on: every tap still changes the match at once, and once they end the screen is as it is without.
func test_transitions() -> void:
	await screen([4, 5, 6, 1, 2, 3], 1, true)
	h.animate = true
	tap("deal")
	check("with transitions on, Deal them out still shows the table at once", can_tap("ready") and not h.howto.visible)
	tap("ready")
	tap("roll")
	check("the roll is scored at the tap: 150 in the match, and Pass can be tapped (points shown %s)" % h.panels[0].points.text, h.s.seats[0].points == 150 and can_tap("pass") and can_tap("buy"))
	await frames(2)
	var moving: bool = h.lower_col.modulate.a < 1.0 or h.panels[0].points.text != "150" or h.n_dice(0)[0].scale != Vector2.ONE
	check("and the screen is moving: the view fades in, the points count, the dice pop (alpha %.2f, points %s)" % [h.lower_col.modulate.a, h.panels[0].points.text], moving)
	tap("buy")
	await create_timer(1.0).timeout
	var dice_still := true
	for d in h.n_dice(0):
		dice_still = dice_still and d.scale == Vector2.ONE and d.modulate.a == 1.0
	check("a second later all is at rest: points %s, the column at %d / %d alpha %.2f, the dice still, the cards in place" % [h.panels[0].points.text, int(h.lower_col.offset_top), int(h.lower_col.offset_bottom), h.lower_col.modulate.a],
		h.panels[0].points.text == "130" and h.lower_col.offset_top == 0.0 and h.lower_col.offset_bottom == 0.0 and h.lower_col.modulate.a == 1.0 and dice_still
		and h.panels[0].points.modulate == Color.WHITE and h.panels[0].points.scale == Vector2.ONE and h.howto.offset_top == 0.0)
	tap("menu")
	tap("menu_rules")
	tap("got_it")
	tap("sin1")
	await create_timer(0.5).timeout
	check("a Sin card opened with transitions on ends where it would be without (offset %d, alpha %.2f)" % [int(h.sin_card.offset_top), h.sin_card.modulate.a], h.sin_card.offset_top == 0.0 and h.sin_card.modulate.a == 1.0 and can_tap("close"))
	tap("close")


## Two and three players on a taller screen: the boxes are at the full roomy size, and the turn's own views still fit.
func test_roomy() -> void:
	var notice := "Player 1 (Wrath) used Entangling Allure on Player 2 and Player 3: they picked a 5 and a 5. A match: Player 1 took that die from Player 3, to keep. Superiority: Player 1 lost 20 for targeting Player 2."
	var full := [16, 34, 34, 20, 16, 104]
	for n in [2, 3]:
		await screen([], 1, true, ["wrath", "pride", "gluttony"].slice(0, n), 2124)
		tap("seats%d" % n)
		tap("deal")
		await frames()
		check("%d players at 2124 tall: the boxes are at the full roomy size (%s), half as tall again as compact before the fill (%d, fill %d)" % [n, str(gaps()), int(h.panels[0].panel.size.y), h.fill],
			not h.tight and gaps() == full and int(h.panels[0].panel.size.y) - h.fill == int(1.5 * h.CARD_COMPACT))
		var ok := true
		var seen := []
		for key in ["ready", "roll"]:
			tap(key)
			for i in n:
				h.s.seats[i].last_roll = [6, 6, 6, 6]
				h.shares[i] = ["Slow Drip +40", 40]
			h.event = notice
			h._refresh()
			await frames()
			seen.append(int(h.buttons.get_global_rect().end.y))
			ok = ok and gaps() == full and h.buttons.get_global_rect().end.y <= 2124.0
		check("%d players: the roll and Gambit views at their fullest fit with them (buttons end at %s of 2124)" % [n, str(seen)], ok)
		give(0, 400)
		tap("strike")
		h.event = notice
		h._refresh()
		await frames()
		check("%d players: the Vengeful Strike form fits (boxes %s, buttons end at %d of 2124)" % [n, str(gaps()), int(h.buttons.get_global_rect().end.y)], h.buttons.get_global_rect().end.y <= 2124.0)
		tap("back")
		await frames()
		check("%d players: and after it the boxes are roomy" % n, gaps() == full)


func test_sin_card() -> void:
	await screen([4, 4, 4])
	check("each player's Sin is a button", can_tap("sin0") and can_tap("sin1") and can_tap("sin2") and can_tap("sin3"))
	tap("sin0")
	var card: String = h.sin_title.text + " " + h.sin_text.text
	check("tapping it shows the Sin's two abilities and the cost", h.sin_card.is_visible_in_tree() and card.contains("Wrath") and card.contains("Spark of Rage") and card.contains("reroll one die showing 5 or 6")
		and card.contains("Vengeful Strike") and card.contains("costs 50") and card.contains("350") and card.contains("One ability on your turn"))
	check("with one button, Close", can_tap("close") and acts() == 1)
	tap("close")
	tap("sin3")
	check("another player's Sin can be read too", (h.sin_title.text + h.sin_text.text).contains("Envy") and h.sin_text.text.contains("Jealous Grasp") and h.sin_text.text.contains("costs 20"))
	tap("close")
	check("Close shows the table again", not h.sin_card.visible and can_tap("ready"))
	var texts_ok := true
	for sin in h.Sins.INFO:
		for tier in ["t1", "t2"]:
			texts_ok = texts_ok and h.Sins.INFO[sin][tier].text.length() > 20
	check("all seven Sins have both cards", h.Sins.INFO.size() == 7 and texts_ok)


func test_abilities() -> void:
	# Spark of Rage, out of turn, from the button on a roll
	await screen([4, 4, 4,  6, 5, 1,  2])
	tap("ready")
	tap("roll")
	check("Wrath's own turn with no 5 or 6 on the table: Spark of Rage is not shown, Vengeful Strike is", not h.btn.has("spark") and h.btn.has("strike") and not h.panels[1].spark.is_visible_in_tree())
	tap("pass")
	tap("ready")
	tap("roll")
	check("a roll with a 5 or 6 shows Wrath's Spark of Rage button; Wrath's own roll does not", can_tap("spark1") and not h.btn.has("spark0"))
	tap("spark1")
	check("Wrath picks the die: only the 6 and the 5 can be tapped", can_tap("d1_0") and can_tap("d1_1") and not can_tap("d1_2") and can_tap("back"))
	tap("d1_0")
	check("one line says who did what to whom", h.event_box.is_visible_in_tree() and h.event.contains("Player 1 (Wrath) used Spark of Rage on Player 2") and h.event.contains("came up 2") and h.event.contains("Player 2 lost 70"))
	check("the points and the roll changed, and Player 2 plays on", h.panels[1].points.text == "40" and can_tap("pass") and h.title.text.contains("Player 2"))
	check("once a round: the button is gone", not h.btn.has("spark1"))
	tap("menu")
	tap("menu_rules")
	tap("got_it")
	check("the line stays while nothing is done", h.event.contains("Spark of Rage"))
	tap("buy")
	check("and goes at the next action", h.event == "" and not h.event_box.visible)
	# a roll with no 5 or 6 has no Spark of Rage button; on Wrath's own turn the button is there while a 5 or 6 shows
	await screen([4, 4, 4,  4, 3, 1,  6, 5, 1])
	turns(1)
	tap("ready")
	tap("roll")
	check("a roll of 4, 3, 1 shows no Spark of Rage button", not h.btn.has("spark1") and not h.panels[1].spark.is_visible_in_tree())
	tap("pass")
	turns(2)
	tap("ready")
	tap("roll")
	check("on Wrath's own turn, with Player 3 showing 6, 5, 1, Spark of Rage is a button again", can_tap("spark") and can_tap("spark2") and not h.btn.has("spark1"))

	# Hubris, before the roll
	await screen([6, 1, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	tap("ready")
	check("Pride can declare Hubris before the roll, and the button says what to beat and what it pays", can_tap("hubris") and h.btn.hubris.text.contains("beat 50 to score 80 more"))
	tap("hubris")
	check("declared: the line says so, and it cannot be declared twice", h.event.contains("declared Hubris") and h.event.contains("scores 80 more") and not can_tap("hubris") and h.btn.hubris.text.contains("Already used this turn") and can_tap("roll"))
	tap("roll")
	check("60 beats 50: the screen says the score includes 80 more", shown().contains("scored 140") and shown().contains("includes 80 more") and h.panels[0].points.text == "140")
	check("no Hubris words still say the score doubles", not (h.event + shown() + h.Sins.card("hubris").text).contains("doubl"))

	# Green-Eyed Glance, before the roll
	await screen([6, 1, 1,  1, 2, 3], 1, false, ["wrath", "envy", "gluttony", "pride"])
	turns(1)
	tap("ready")
	check("the Glance button says which die it takes: the highest shown (%s)" % h.btn.glance.text, h.btn.glance.text.begins_with("Green-Eyed Glance: copy Player 1's 6"))
	tap("glance")
	check("one die will not be rolled: two dice and the copied 6", h.btn.roll.text == "Roll 2 dice, plus the copied 6" and h.event.contains("is not rolled and shows 6, copied from Player 1"))
	await process_frame
	await process_frame
	check("while the copy waits the roll text says the same as the button, and fits (text ends at %d of 1080, buttons at %d of 1920)" % [int(h.text.get_global_rect().end.x), int(h.buttons.get_global_rect().end.y)],
		shown().contains("Roll 2 dice once. The last die is not rolled: it shows the copied 6.") and not shown().contains("Roll all your dice")
		and h.text.get_global_rect().end.x <= 1080.0 and h.text.get_global_rect().position.x >= 0.0 and h.buttons.get_global_rect().end.y <= 1920.0)
	tap("roll")
	check("1, 2 and the copied 6: 60, not Purgatory, and still three dice", h.panels[1].points.text == "60" and h.panels[1].roll.get_child_count() == 3 and can_tap("pass")
		and shown().contains("You rolled 1, 2, 6 and scored 60. Green-Eyed Glance: the last die is the copied 6, not rolled."))
	check("the match log has the use: who was copied and which face", h.log.lines().slice(-2) == [
		"R1 Player 2 (Envy): used Green-Eyed Glance: one die of the next roll is not rolled and shows 6, copied from Player 1. [+0, total 0]",
		"R1 Player 2 (Envy): rolled 1, 2, 6, scored 60, Glance +60 [+60, total 60]"])
	tap("pass")
	turns(3)
	tap("ready")
	check("on Envy's next turn Glance is switched off and the button says why", not can_tap("glance") and h.btn.glance.text.contains("Not on two turns running: open again next turn.") and h.btn.roll.text == "Roll 3 dice")
	await process_frame
	await process_frame
	check("the switched-off button fits the screen (%d of 1080 wide, ends at %d of 1920)" % [int(h.btn.glance.get_global_rect().end.x), int(h.buttons.get_global_rect().end.y)],
		h.btn.glance.get_global_rect().end.x <= 1080.0 and h.btn.glance.get_global_rect().position.x >= 0.0 and h.buttons.get_global_rect().end.y <= 1920.0)
	tap("roll")
	tap("pass")
	turns(3)
	tap("ready")
	check("and on the turn after that it can be used again", can_tap("glance"))
	tap("sin1")
	check("Envy's card has the new words", h.sin_text.text.contains("one of your dice is not rolled") and h.sin_text.text.contains("Not on two turns running") and not h.sin_text.text.contains("temporary"))
	tap("close")

	# Whisper of Desire, before scoring
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	check("Lust's roll stops before scoring: swap, or score it as it is", h.title.text.contains("swap before scoring") and can_tap("whisper") and can_tap("settle") and h.panels[1].points.text == "0")
	tap("whisper")
	tap("d1_0")
	check("then a higher die of another player's", can_tap("d0_0") and can_tap("d0_1") and not can_tap("d0_2"))
	tap("d0_0")
	check("swapped, then scored: 60 and no Purgatory", h.panels[1].points.text == "60" and h.event.contains("swapped a 1 for their 6") and can_tap("pass") and shown().contains("scored 60"))

	# Whisper of Desire cannot be what takes Lust to 1000: Player 1 shows 6, 5, 1; Lust on 900 rolls 4, 1, 1
	await screen([6, 5, 1,  4, 1, 1], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 900)
	tap("ready")
	tap("roll")
	check("the swap view states the limit", shown().contains("Not if the swap is what takes you to 1000"))
	tap("whisper")
	tap("d1_1")
	check("the 6 would make 1000: it is switched off and marked with the reason, and the screen says why; the 5 can be taken; the 1 is off with no mark", not can_tap("d0_0") and mark("d0_0") == "to 1000" and can_tap("d0_1") and mark("d0_1") == ""
		and not can_tap("d0_2") and mark("d0_2") == "" and shown().contains("A swap cannot be what takes you to 1000") and shown().contains("marked \"to 1000\""))
	await frames()
	var die: Rect2 = h.btn.d0_0.get_global_rect()
	var tag: Rect2 = h.btn.d0_0.get_child(0).get_global_rect()
	check("the reason sits inside its die (die %s, mark %s)" % [str(die), str(tag)], die.encloses(tag) and h.buttons.get_global_rect().end.y <= 1920.0)
	tap("d0_1")
	check("swapped for the 5: 990 and no winner, and the screen says a swap was refused", h.panels[1].points.text == "990" and h.s.winner == -1 and can_tap("pass") and shown().contains("Whisper of Desire refused some swaps"))
	check("the match log says which swap was refused, before the swap and the roll (%s)" % " | ".join(h.log.lines().slice(-3)), h.log.lines().slice(-3) == [
		"R1 Player 2 (Lust): Whisper of Desire refused: a 1 for a 6. A swap cannot be what takes you to 1000. [+0, total 900]",
		"R1 Player 2 (Lust): used Whisper of Desire on Player 1: swapped a 1 for their 5. [+0, total 900]",
		"R1 Player 2 (Lust): rolled 4, 5, 1, scored 90, Whisper +50 [+90, total 990]"])
	# a die of Lust's own with every swap refused is marked too: Lust on 940 rolls 4, 2, 1
	await screen([6, 5, 1,  4, 2, 1], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 940)
	tap("ready")
	tap("roll")
	tap("whisper")
	check("the 2 and the 1 would reach 1000 with any higher die: off and marked; the 4 can go", can_tap("d1_0") and not can_tap("d1_1") and mark("d1_1") == "to 1000" and not can_tap("d1_2") and mark("d1_2") == "to 1000"
		and shown().contains("A swap cannot be what takes you to 1000"))
	tap("back")
	tap("settle")
	check("scored as it is, the log still says what was refused (%s)" % h.log.lines()[-2], h.log.lines()[-2] ==
		"R1 Player 2 (Lust): Whisper of Desire refused: a 4 for a 6; a 2 for a 6 or 5; a 1 for a 6 or 5. A swap cannot be what takes you to 1000. [+0, total 940]")
	# every swap would reach 1000: Lust on 990 rolls 1, 2, 3
	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	give(1, 990)
	tap("ready")
	tap("roll")
	check("when every swap would reach 1000 the Whisper button is off with the same reason, and the roll can be scored", not can_tap("whisper") and h.btn.whisper.text.contains("A swap cannot be what takes you to 1000.") and can_tap("settle"))
	tap("settle")
	check("scored as it is: Purgatory, and the log says the swaps were refused", h.panels[1].tag.text.contains("IN PURGATORY") and h.log.lines()[-2] ==
		"R1 Player 2 (Lust): Whisper of Desire refused: a 1 for a 6 or 5; a 2 for a 6 or 5; a 3 for a 6 or 5. A swap cannot be what takes you to 1000. [+0, total 990]")

	# Feast, then Jealous Grasp copying it
	await screen([6, 4, 1,  5, 4, 1], 1, false, ["gluttony", "envy", "wrath", "pride"])
	tap("ready")
	tap("roll")
	check("Tier 2 is switched off below 350, and the button says why", not can_tap("bite") and h.btn.bite.text.contains("350"))
	tap("feast")
	check("Feast: only a 4, 5 or 6 can be given", can_tap("d0_0") and can_tap("d0_1") and not can_tap("d0_2"))
	tap("d0_0")
	check("Feast is used for this turn: its button is off and says so", not can_tap("feast") and h.btn.feast.text.contains("Already used this turn"))
	check("the 6 went to the supply for 90", h.panels[0].points.text == "190" and h.panels[0].dice.text == "2 dice" and h.event.contains("for 90 points") and h.header.text.contains("7 dice"))
	tap("pass")
	give(1, 400)
	check("reaching 350 shows TIER 2 on the player", h.panels[1].tag.text.contains("TIER 2"))
	tap("ready")
	tap("roll")
	tap("grasp")
	check("Jealous Grasp lists what was used this round", can_tap("copy_feast") and shown().contains("Feast"))
	tap("copy_feast")
	tap("d1_0")
	check("Envy paid 20, gave a 5 to the supply and gained 90", h.panels[1].points.text == str(400 + 90 + 90 - 20) and h.event.contains("Jealous Grasp") and h.event.contains("Feast"))
	# Feast rests on the turn after a use: the button is dimmed and says why
	await screen([6, 4, 1], 1, false, ["gluttony", "pride", "wrath", "envy"])
	tap("ready")
	tap("roll")
	tap("feast")
	tap("d0_0")
	tap("buy")
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	check("on Gluttony's next turn Feast is switched off and the button says why", h.panels[0].dice.text == "3 dice" and not can_tap("feast") and h.btn.feast.text.contains("Not on two turns running"))
	await frames()
	check("the switched-off Feast button fits the screen (%d of 1080 wide, ends at %d of 1920)" % [int(h.btn.feast.get_global_rect().end.x), int(h.buttons.get_global_rect().end.y)],
		h.btn.feast.get_global_rect().end.x <= 1080.0 and h.buttons.get_global_rect().end.y <= 1920.0)
	tap("pass")
	turns(3)
	tap("ready")
	tap("roll")
	check("and on the turn after that it can be used again", can_tap("feast"))
	tap("sin0")
	check("Gluttony's card has the new words", h.sin_text.text.contains("gain 90") and h.sin_text.text.contains("Not on two turns running") and not h.sin_text.text.contains("gain 150") and h.sin_text.text.contains("Voracious Bite is free in the final round"))
	tap("close")

	# Voracious Bite: pick the target
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	give(1, 100)
	tap("ready")
	tap("roll")
	tap("bite")
	check("the player picks the target", can_tap("target1") and can_tap("target2") and can_tap("target3") and not h.btn.has("target0") and can_tap("back"))
	tap("target1")
	check("Voracious Bite: 20 paid, 20 stolen", h.panels[0].points.text == "520" and h.panels[1].points.text == "80" and h.event.contains("used Voracious Bite on Player 2: stole 20"))
	check("once a turn: the button is off and says so", not can_tap("bite") and h.btn.bite.text.contains("Already used this turn"))

	# Superiority, then Lethargic Aura into it
	await screen([4, 4, 4], 1, false, ["pride", "sloth", "wrath", "envy"])
	give(0, 400)
	give(1, 400)
	tap("ready")
	tap("roll")
	tap("superiority")
	check("Superiority: 40 paid, and the player shows ARMED", h.panels[0].points.text == "480" and h.panels[0].tag.text.contains("ARMED"))
	tap("pass")
	tap("ready")
	tap("roll")
	tap("aura")
	tap("target0")
	check("the attacker loses 20, and the line says so", h.event.contains("Lethargic Aura on Player 1") and h.event.contains("Superiority: Player 2 lost 20") and h.panels[1].points.text == str(520 - 30 + 10 - 20))
	check("the target shows LETHARGIC, and is no longer ARMED", h.panels[0].tag.text.contains("LETHARGIC") and not h.panels[0].tag.text.contains("ARMED"))

	# Vengeful Strike: the target chooses, with the phone
	await screen([4, 4, 4], 1, false, ["wrath", "pride", "gluttony", "envy"])
	give(0, 400)
	tap("ready")
	tap("roll")
	tap("strike")
	tap("target2")
	check("the phone goes to the target to choose", h.title.text == "Pass the phone to Player 3" and can_tap("choose_points") and can_tap("choose_die") and acts() == 2)
	tap("choose_die")
	check("they gave a die: Wrath shows 4 dice (1 taken), and the phone goes back", h.panels[0].dice.text == "4 dice (1 taken)" and h.panels[2].dice.text == "2 dice"
		and h.event.contains("chose to give a die for 2 full rounds") and h.event.contains("Pass the phone back to Player 1") and can_tap("pass"))

	# Cut a Deal and The Vig
	await screen([6, 6, 6], 1, false, ["wrath", "greed", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	tap("buy")
	check("The Vig: the line says Greed gained 20", h.event.contains("The Vig: Player 2 (Greed) gained 20") and h.panels[1].points.text == "20")
	tap("pass")
	give(1, 400)
	turns(0)
	tap("ready")
	tap("roll")
	check("The Vig is always on: its button is off and says so", not can_tap("vig") and h.btn.vig.text.contains("Always on"))
	tap("deal")
	check("a player with neither 50 points nor a spare die cannot be chosen... others can", can_tap("target0") and can_tap("target2"))
	tap("target2")
	check("a target without 50 points can only give a die", not can_tap("choose_points") and can_tap("choose_die"))
	tap("choose_die")
	check("Cut a Deal: Greed holds the die for 1 full round", h.panels[1].dice.text == "4 dice (1 taken)" and h.event.contains("1 full round"))

	# Entangling Allure: two secret picks, a match, Lust takes one
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	check("no use until 2 players are chosen", not can_tap("use"))
	tap("target1")
	tap("target2")
	tap("use")
	check("the phone goes to the first, who is told to keep it hidden", h.title.text == "Pass the phone to Player 2" and can_tap("ready") and acts() == 1 and shown().contains("secret"))
	tap("ready")
	check("they tap one of their own dice", can_tap("d1_0") and can_tap("d1_2") and not h.btn.has("d2_0"))
	tap("d1_0")
	check("then the phone goes to the second, and the first pick is not shown", h.title.text == "Pass the phone to Player 3" and h.event == "" and not h.btn.has("d1_0"))
	tap("ready")
	tap("d2_0")
	check("a match: the phone goes back to Lust to take one of the two", h.title.text == "Pass the phone back to Player 1" and can_tap("take1") and can_tap("take2") and shown().contains("a match"))
	tap("take2")
	check("Lust took Player 3's die", h.panels[0].dice.text == "4 dice" and h.panels[2].dice.text == "2 dice" and h.event.contains("A match: Player 1 took that die from Player 3"))


## Two players (Ben, 2026-11-26): chosen on the How to play card. Every die shows 4, so no roll offers Lust a swap.
func test_two_players() -> void:
	await screen([], 1, true, ["lust", "gluttony"])
	tap("seats3")
	check("3 players: three players on the table", h.s.seats.size() == 3 and h.panels.size() == 3 and h.panel_box.get_child_count() == 3 and h.howto.visible)
	tap("seats2")
	check("2 players: choosing 2 starts a two-player match, still on the card, with 2 shown as chosen", h.s.seats.size() == 2 and h.panels.size() == 2 and h.panel_box.get_child_count() == 2
		and h.howto.visible and h.seats == 2 and Rules.total_dice(h.s) == 12)
	tap("deal")
	check("2 players: pass the phone to Player 1; both players shown with their Sins", h.title.text == "Pass the phone to Player 1" and h.panels[0].sin.text == "Lust" and h.panels[1].sin.text == "Gluttony"
		and h.panels[1].points.is_visible_in_tree() and h.header.text.contains("6 dice"))
	tap("sin0")
	check("2 players: Lust's card says Entangling Allure is between the two of you", h.sin_text.text.contains("you each secretly pick 1 of your own dice") and not h.sin_text.text.contains("Choose 2 players"))
	tap("close")
	tap("sin1")
	check("2 players: Gluttony's card says not on two turns running", h.sin_text.text.contains("Not on two turns running") and not h.sin_text.text.contains("same target"))
	tap("close")
	give(0, 400)
	give(1, 400)
	tap("ready")
	tap("roll")
	tap("pass")
	# Gluttony bites
	tap("ready")
	tap("roll")
	tap("bite")
	check("2 players: the one other player is the target", can_tap("target0") and not h.btn.has("target1") and shown().contains("Steal 20 from the other player"))
	tap("target0")
	check("2 players: Voracious Bite stole 20", h.event.contains("used Voracious Bite on Player 1: stole 20"))
	tap("pass")
	# Lust: Entangling Allure with the one other player
	tap("ready")
	tap("roll")
	tap("allure")
	check("2 players: Lust picks first, in secret, with no players to choose", h.title.text == "Player 1: pick one die in secret" and can_tap("d0_0") and can_tap("d0_2") and not h.btn.has("d1_0")
		and can_tap("back") and not h.btn.has("use") and shown().contains("you take theirs"))
	tap("back")
	check("2 players: Back before the pick costs nothing", can_tap("allure") and h.panels[0].points.text == str(400 + 120 - 20 + 120))
	tap("allure")
	tap("d0_0")
	check("2 players: then the phone goes to the other player, and Lust's pick is not shown", h.title.text == "Pass the phone to Player 2" and can_tap("ready") and acts() == 1 and h.event == "" and not h.btn.has("d0_0") and shown().contains("secret"))
	tap("ready")
	check("2 players: they tap one of their own dice", can_tap("d1_0") and not h.btn.has("d0_0") and shown().contains("takes yours"))
	tap("d1_0")
	check("2 players: a 4 and a 4 match: Lust takes the other player's die, and the phone goes back", h.panels[0].dice.text == "4 dice" and h.panels[1].dice.text == "2 dice"
		and h.event.contains("Player 1 picked a 4 and Player 2 a 4") and h.event.contains("A match: Player 1 took that die from Player 2") and h.event.contains("Pass the phone back to Player 1") and can_tap("pass"))
	check("2 players: Lust paid 40", h.panels[0].points.text == str(400 + 120 - 20 + 120 - 40))
	tap("pass")
	# Gluttony's next turn: not on two turns running
	tap("ready")
	tap("roll")
	tap("bite")
	check("2 players: the turn after a Bite it is refused, and the button says when it opens again", not can_tap("target0") and h.btn.target0.text.contains("two turns running") and h.btn.target0.text.contains("next turn"))
	tap("back")
	tap("pass")
	turns(1)
	tap("ready")
	tap("roll")
	tap("bite")
	check("2 players: on the turn after that it is open again", can_tap("target0"))
	tap("target0")
	await process_frame
	await process_frame
	check("2 players: the buttons end inside the screen (%d of 1920)" % int(h.buttons.get_global_rect().end.y), h.buttons.get_global_rect().end.y <= 1920.0)


## The log's lines as they are on screen, top first.
func log_shown() -> Array:
	var out := []
	for c in h.log_list.get_children():
		out.append(c.text)
	return out


## The match log: every move, newest first on screen, and the same lines oldest first in the copy.
func test_log() -> void:
	# a scripted match: Wrath rolls 4, 5, 1 and buys a die; Pride declares Hubris and rolls 6, 6, 6
	await screen([4, 5, 1,  6, 6, 6])
	check("Match log is a button on the table", can_tap("log"))
	tap("log")
	check("it opens the log: empty before the first move, with Copy log and Close", h.log_card.is_visible_in_tree() and can_tap("copy_log") and can_tap("close_log") and acts() == 2
		and h.log.entries.is_empty() and log_shown() == [h.log.header, "Nothing has happened yet."])
	check("the log's first line names the version, the players and how the Sins were given out (%s)" % h.log.header,
		h.log.header == "Sinners' Gambit %s, 4 players, Sins dealt: P1 Wrath, P2 Pride, P3 Gluttony, P4 Envy" % h.Version.VERSION)
	tap("close_log")
	check("Close shows the table again", not h.log_card.visible and can_tap("ready"))
	tap("ready")
	tap("roll")
	tap("buy")
	tap("pass")
	tap("ready")
	tap("hubris")
	tap("roll")
	var want := [
		"R1 Player 1 (Wrath): rolled 4, 5, 1, scored 90 [+90, total 90]",
		"R1 Player 1 (Wrath): bought a die for 20 [-20, total 70]",
		"R1 Player 2 (Pride): declared Hubris: beat 90 and the roll scores 80 more; fail and it is 0. [+0, total 0]",
		"R1 Player 2 (Pride): rolled 6, 6, 6, scored 260, Hubris +80 [+260, total 260]",
	]
	check("the scripted match gives the expected log: round, player, Sin, roll, ability, points and total (got: %s)" % " | ".join(h.log.lines()), h.log.lines() == want)
	tap("log")
	var newest_first := want.duplicate()
	newest_first.reverse()
	check("on screen the header, then the same lines, newest first", log_shown() == [h.log.header] + newest_first)
	tap("copy_log")
	var copy: Array = Array(h.copied.split("\n"))
	var at: int = copy.find("Totals")
	var moves: Array = copy.slice(1, maxi(at, 1))
	moves.reverse()
	check("Copy log: the header first, then one line a move, oldest first, matching the lines on screen", copy[0] == h.log.header and at == want.size() + 1 and [copy[0]] + moves == log_shown())
	check("then each player's totals: uses and points for each ability (got: %s)" % " | ".join(copy.slice(at + 1)), copy.slice(at + 1) == [
		"Player 1 (Wrath), 70 points: no abilities used", "Player 2 (Pride), 260 points: Hubris x1 +80",
		"Player 3 (Gluttony), 0 points: no abilities used", "Player 4 (Envy), 0 points: no abilities used"])
	check("the Copy log button says what happened", h.copy_btn.text != "Copy log")
	tap("close_log")
	# a refused attempt: buttons that cannot be used are switched off, so the refusal is forced here
	h._on_ability("feast", h.s.turn)
	h._on_die(h.s.turn, 0)
	check("a refused attempt is logged with the reason (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 2 (Pride): tried Feast: refused. Not this Sin's ability. [+0, total 260]")

	# into Purgatory, and the win
	await screen([1, 2, 3,  6, 1, 1])
	h.s.seats[1].points = 940
	h._refresh()
	tap("ready")
	tap("roll")
	check("a roll into Purgatory is logged", h.log.lines()[-1] == "R1 Player 1 (Wrath): rolled 1, 2, 3, scored 0, into Purgatory [+0, total 0]")
	tap("pass")
	tap("ready")
	tap("roll")
	check("reaching 1000 logs the final round after the roll (%s)" % " | ".join(h.log.lines().slice(-2)), h.log.lines().slice(-2) == [
		"R1 Player 2 (Pride): rolled 6, 1, 1, scored 60 [+60, total 1000]", "R1 Player 2 (Pride): FINAL ROUND: on 1000, the score to beat [+0, total 1000]"])
	tap("pass")
	turns(2)
	check("the win is logged at the end of the round (%s)" % h.log.lines()[-1], h.log.lines()[-1] == "R1 Player 2 (Pride): wins at the end of round 1 with 1000 points [+0, total 1000]")
	tap("log_win")
	check("Match log on the winner screen opens the log, the header then the win on top", h.log_card.is_visible_in_tree() and log_shown()[0] == h.log.header and log_shown()[1].contains("wins at the end of round 1"))
	tap("close_log")
	check("and Close goes back to the winner screen", h.title.text == "Player 2 wins!" and can_tap("end_sins"))
	tap("end_sins")
	check("a new match starts with an empty log", h.log.entries.is_empty())

	# staying in Purgatory, and out of it
	await screen([1, 2, 3,  4, 4, 4,  4, 4, 4,  4, 4, 4,  4, 6, 6,  4, 4, 4,  4, 4, 4,  4, 4, 4,  3, 3, 5])
	turns(5)
	check("a roll that stays in Purgatory is logged", h.log.lines()[-1] == "R2 Player 1 (Wrath): rolled 4, 6, 6, scored 0, stays in Purgatory [+0, total 0]")
	turns(3)
	tap("ready")
	tap("roll")
	check("a roll out of Purgatory is logged, in round 3", h.log.lines()[-1] == "R3 Player 1 (Wrath): rolled 3, 3, 5, scored 50, out of Purgatory [+50, total 50]")

	# The Vig
	await screen([6, 6, 6], 1, false, ["wrath", "greed", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	tap("buy")
	check("The Vig is logged for Greed", h.log.lines()[-1] == "R1 Player 2 (Greed): The Vig: gained 20 from the die Player 1 bought [+20, total 20]")
	check("and the buy shows Greed's gain in the same bracket (%s)" % h.log.lines()[-2], h.log.lines()[-2] == "R1 Player 1 (Wrath): bought a die for 20 [-20, total 160; Player 2 +20, total 20]")
	tap("log")
	tap("copy_log")
	check("the totals count The Vig for Greed", h.copied.contains("Player 2 (Greed), 20 points: The Vig x1 +20"))

	# Entangling Allure: the secret picks are not in the log until both are made
	await screen([], 1, false, ["lust", "pride", "gluttony", "envy"])
	give(0, 400)
	turns(4)
	tap("ready")
	tap("roll")
	if can_tap("settle"):
		tap("settle")
	tap("allure")
	tap("target1")
	tap("target2")
	tap("use")
	tap("ready")
	tap("d1_0")
	tap("log")
	check("after the first secret pick the log shows nothing of Entangling Allure", not " ".join(log_shown()).contains("Allure") and not " ".join(log_shown()).contains("picked"))
	tap("close_log")
	check("closing the log goes back to the pass for the second pick", h.title.text == "Pass the phone to Player 3" and can_tap("ready"))
	tap("ready")
	tap("d2_0")
	tap("take2")
	check("once both are picked it is logged, with the picks (%s)" % h.log.lines()[-1], h.log.lines()[-1] ==
		"R2 Player 1 (Lust): used Entangling Allure on Player 2 and Player 3: they picked a 4 and a 4. A match: Player 1 took that die from Player 3, to keep. [-40, total 600]")
	tap("log")
	tap("copy_log")
	check("the totals count its cost", h.copied.contains("Player 1 (Lust), 600 points: Entangling Allure x1 -40"))

	# Spark of Rage: counted for Wrath with what it did to the other player
	await screen([4, 4, 4,  6, 5, 1,  2])
	turns(1)
	tap("ready")
	tap("roll")
	tap("spark1")
	tap("d1_0")
	check("Spark of Rage out of turn is logged for Wrath (%s)" % h.log.lines()[-1], h.log.lines()[-1] ==
		"R1 Player 1 (Wrath): used Spark of Rage on Player 2: a 6 was rerolled and came up 2. Player 2 lost 70. [+0, total 120; Player 2 -70, total 40]")
	tap("log")
	tap("copy_log")
	check("the totals show what it cost the others", h.copied.contains("Player 1 (Wrath), 120 points: Spark of Rage x1 +0 (others -70)"))


## The table's own words and colors: who leads, who is close, what an ability added to a score, what is used up.
func test_display() -> void:
	await screen([4, 5, 1,  6, 6, 6])
	check("before anyone scores no one is LEADING", not h.panels[0].tag.text.contains("LEADING"))
	tap("ready")
	tap("roll")
	check("the player in first place is tagged LEADING", h.panels[0].tag.text == "TURN  ·  LEADING" and h.panels[1].tag.text == "")
	tap("pass")
	tap("ready")
	tap("roll")
	check("the tag moves when the lead changes", h.panels[1].tag.text.contains("LEADING") and not h.panels[0].tag.text.contains("LEADING"))
	h.s.seats[0].points = 180
	h._refresh()
	check("players tied for first are both LEADING", h.panels[0].tag.text.contains("LEADING") and h.panels[1].tag.text.contains("LEADING"))
	give(2, 840)
	check("at 840 a player is shown as any other", h.panels[2].box.bg_color == h.PANEL and h.panels[2].points.get_theme_color("font_color") == h.TEXT)
	give(2, 10)
	check("at 850 the player's box and points are brighter", h.panels[2].box.bg_color == h.PANEL_NEAR and h.panels[2].points.get_theme_color("font_color") == h.GOLD
		and h.panels[2].box.get_border_width(SIDE_LEFT) == 6 and h.panels[0].box.bg_color != h.PANEL_NEAR)
	give(1, 700)
	check("and so is the turn player's at 850 or more, with the turn border", h.panels[1].box.bg_color == h.PANEL_NEAR and h.panels[1].box.get_border_width(SIDE_LEFT) == 10)

	# what an ability added to a score
	await screen([6, 1, 1,  1, 2, 3], 1, false, ["wrath", "envy", "gluttony", "pride"])
	turns(1)
	tap("ready")
	check("before any ability is used the row is not marked", not h.panels[1].tag.text.contains("USED"))
	tap("glance")
	check("Green-Eyed Glance used: the turn player's row says TIER 1 USED", h.panels[1].tag.text.contains("TIER 1 USED") and not h.panels[0].tag.text.contains("USED"))
	tap("roll")
	check("the score shows the ability's share: scored 60 (Glance +60)", h.panels[1].scored.text == "scored 60\n(Glance +60)" and h.panels[0].scored.text == "scored 60")
	await process_frame
	await process_frame
	check("the row with the share stays inside the 1080 width (%d)" % int(h.panels[1].scored.get_global_rect().end.x), h.panels[1].scored.get_global_rect().end.x <= 1080.0)
	tap("pass")
	check("after passing the mark is gone and the share stays with the roll", not h.panels[1].tag.text.contains("USED") and h.panels[1].scored.text.contains("(Glance +60)"))

	await screen([6, 1, 1], 1, false, ["pride", "wrath", "gluttony", "envy"])
	tap("ready")
	tap("hubris")
	tap("roll")
	check("a won Hubris: scored 140 (Hubris +80)", h.panels[0].scored.text == "scored 140\n(Hubris +80)")

	await screen([4, 1, 1], 1, false, ["sloth", "wrath", "gluttony", "envy"])
	tap("ready")
	tap("roll")
	check("Slow Drip: the 40 is in the score shown: scored 80 (Slow Drip +40)", h.panels[0].scored.text == "scored 80\n(Slow Drip +40)" and h.panels[0].points.text == "80"
		and not h.panels[0].tag.text.contains("USED"))

	await screen([6, 5, 1,  1, 2, 3], 1, false, ["wrath", "lust", "gluttony", "pride"])
	turns(1)
	tap("ready")
	tap("roll")
	tap("whisper")
	tap("d1_0")
	tap("d0_0")
	check("Whisper of Desire: scored 60 (Whisper +60), and the log has the swap then the roll", h.panels[1].scored.text == "scored 60\n(Whisper +60)"
		and h.log.lines().slice(-2) == ["R1 Player 2 (Lust): used Whisper of Desire on Player 1: swapped a 1 for their 6. [+0, total 0]", "R1 Player 2 (Lust): rolled 6, 2, 3, scored 60, Whisper +60 [+60, total 60]"])
	tap("spark1")
	tap("d1_0")
	check("Spark of Rage rerolls a die of that roll: the share is no longer shown beside the changed score", h.panels[1].scored.text == "scored 40")

	# Tier 2 used up
	await screen([4, 4, 4], 1, false, ["gluttony", "pride", "wrath", "envy"])
	give(0, 400)
	give(1, 100)
	tap("ready")
	tap("roll")
	check("Tier 2 open and unused reads TIER 2", h.panels[0].tag.text.contains("TIER 2") and not h.panels[0].tag.text.contains("USED"))
	tap("bite")
	tap("target1")
	check("after Voracious Bite the row says TIER 2 USED", h.panels[0].tag.text.contains("TIER 2 USED") and not h.panels[0].tag.text.contains("TIER 1 USED"))
	check("one ability a turn (0.27.0): after Voracious Bite, Feast is off and says why", not can_tap("feast") and h.btn.feast.text.contains("One ability a turn"))


## Whole matches by taps alone on seeded dice with the Sins dealt: any button on screen, at random, to a winner.
func test_whole_match() -> void:
	for c in [[7, 4], [8, 4], [9, 4], [10, 4], [11, 2], [12, 2], [13, 2], [14, 3]]:
		var seed_value: int = c[0]
		await screen(null, seed_value, true, [])
		if c[1] != 4:
			tap("seats%d" % c[1])
		tap("deal")
		var pick := RandomNumberGenerator.new()
		pick.seed = seed_value
		var taps := 0
		var events := {}
		var stuck := ""
		while h.s.winner == -1 and taps < 60000:
			taps += 1
			var keys := []
			for k in h.btn:
				if can_tap(k) and k != "menu" and not k.begins_with("sin"):
					keys.append(k)
			if keys.is_empty():
				stuck = "no button to tap: %s" % shown()
				break
			# pass less often than the rest, so turns have things happen in them
			var key: String = keys[pick.randi_range(0, keys.size() - 1)]
			if key == "pass" and keys.size() > 1 and pick.randi_range(0, 2) > 0:
				continue
			tap(key)
			if h.event != "":
				events[h.event.split(" used ")[-1].split(":")[0].split(" on ")[0]] = true
			if Rules.total_dice(h.s) != c[1] * 3 + 6:
				stuck = "%d dice" % Rules.total_dice(h.s)
				break
			if taps % 500 == 0:
				await process_frame
		check("seed %d, %d players: a whole match by random taps ends in a winner (%d taps, round %d, %s; %s)" % [seed_value, c[1], taps, h.s.round_number,
			", ".join(h.s.seats.map(func(p): return p.sin)), stuck], stuck == "" and h.s.winner >= 0)
		check("seed %d: the winner screen is up" % seed_value, h.title.text.contains("wins!") and can_tap("end_sins"))

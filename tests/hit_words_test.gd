## #113 (Ben's cards, 2026-12-25): the red tag on a player Spark of Rage hit says "−20 points" and nothing more (it was
## "−20 · 6 → 4"; Ben: "what is this? the way its written means absolutely nothing."), and a computer player's Charm on
## the one person reads "Player 3 charmed a die from you for their next turn." (it was "You lent Player 3 a die ...").
## His cards after those pictures: one line on the folded Duo held sideways too; a gain says "+10 points" and the same
## number again "No change"; a computer player's Charm on anyone reads the same way, and neither names the cost.
## godot --headless --path . --script res://tests/hit_words_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"


func _initialize() -> void:
	await run("hit_words_test", [
		test_spark_tag,
		test_spark_gain_and_same,
		test_spark_tag_fits,
		test_charm_on_you,
		test_charm_on_another,
	])


## Wrath (Player 1) Sparks Player 2's best die (was) out of turn and it lands on face.
func _spark(face: int, was := 6) -> void:
	TableScreen.fake_device = ""
	await screen([4, 1, 1, was, 5, 1, face])
	give(0, 360)
	give(1, 500)
	turns(1)
	tap("ready")
	tap("roll")
	tap("spark_out")
	spark_pick(1)


func test_spark_tag() -> void:
	await _spark(4)
	check("Spark, 6 to 4: the tag under the player says −20 points alone (%s / %s)" % [str(h.flash), str(h.panels[1].strip.get_meta("badge", ""))],
		h.flash.get(1, "") == "−20 points" and h.panels[1].strip.get_meta("badge", "") == "−20 points")
	check("Spark: the tag is still a loss, in the danger red", h.is_loss(str(h.flash.get(1, "")))
		and h.panels[1].strip.get_meta("label").get_theme_color("font_color") == h.DANGER)
	check("Spark: the hint still says which die and what it became (%s)" % h.flash_line, h.flash_line == "Player 1 rerolled your 6 and it came up 4. You lose 20.")
	var e: Dictionary = h.news[1][-1]
	check("Spark: the pass page’s news keeps its words (%s)" % str(e), e.you == "Player 1 sparked your 6" and e.change == "−20 · rerolled a 4")


func test_spark_gain_and_same() -> void:
	await _spark(6, 5)
	check("Spark, 5 to 6: the tag says +10 points (%s)" % str(h.flash), h.flash.get(1, "") == "+10 points")
	check("Spark, a gain: the tag is not in the danger red", h.panels[1].strip.get_meta("label").get_theme_color("font_color") != h.DANGER)
	check("Spark, a gain: the news keeps its words (%s)" % str(h.news[1][-1]), h.news[1][-1].change == "+10 · rerolled a 6")
	await _spark(6)
	check("Spark, 6 to 6: the tag says No change (%s)" % str(h.flash), h.flash.get(1, "") == "No change")
	check("Spark, the same number: the news keeps its words (%s)" % str(h.news[1][-1]), h.news[1][-1].change == "rerolled a 6")


## The tag's words (the longest loss a Spark can cause is 70, a 6 that lands 1 to 3) on every test screen and seat: one
## line, inside the tag, the folded Duo held sideways included (Ben's card: "One line there too").
func test_spark_tag_fits() -> void:
	for dev in TableScreen.DEVICES:
		await table_at(dev, 0, [6, 5, 4], ["gluttony", "lust", "envy", "pride"])   # no Wrath: his strip is the Spark button
		tap("roll")
		for want in ["−70 points", "+50 points", "No change"]:
			var bad := []
			for i in 4:   # one player at a time: a Spark hits one
				h.flash = {i: want}
				h.hit_by = -1
				h._refresh()
				await frames(2)
				var st: Control = h.panels[i].strip
				for j in [i - 1, i + 1]:
					if j < 0 or j > 3 or h.lay.around:
						continue
					var o: Rect2 = h.panels[j].strip.get_global_rect()
					var me: Rect2 = st.get_global_rect()
					var apart: float = maxf(o.position.x - me.end.x, me.position.x - o.end.x)
					if apart < h.TAG_APART_PT * h.pt_k - 1.0:
						bad.append("seat %d: %.1f px from seat %d’s" % [i + 1, apart, j + 1])
				if not st.has_meta("label"):
					bad.append("seat %d: no tag" % (i + 1))
					continue
				var l: Label = st.get_meta("label")
				var fs: int = l.get_theme_font_size("font_size")
				var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var room: float = st.size.x - 2.0 * (h.TAG_RIM_PT + h.TAG_ROOM_PT) * h.pt_k
				if l.text != want or l.get_line_count() != 1 or w > room + 1.0 or fs < 15.0 * h.pt_k - 1.0:
					bad.append("seat %d: %s, %d lines, %.1f px in %.1f, font %.2f pt" % [i + 1, l.text.c_escape(), l.get_line_count(), w, room, fs / h.pt_k])
			check("%s: ‘%s’ is one line in the tag under every player %s" % [dev, want, str(bad)], bad.is_empty())
	TableScreen.fake_device = ""


## Lust (Player 1, a CPU) Charms the leader: the hint's line. Player 4 is the one person.
func _cpu_charm(pts: Array) -> String:
	TableScreen.fake_device = ""
	await screen([5, 4, 1], 1, false, ["lust", "pride", "gluttony", "envy"])
	h.start_cpu_match([3])
	for i in 4:
		h.s.seats[i].points = pts[i]
	h.s.round_number = 3
	h.s.turn_count = 8
	h._refresh()
	for i in 1200:
		await _game_step(0.05)
		if h.flash_line != "" and h.flash_line != h.cpu_play.said:   # the result, not the reason said before it (#117)
			return h.flash_line
	return ""


func test_charm_on_you() -> void:
	var line: String = await _cpu_charm([200, 250, 250, 400])
	check("a computer player’s Charm on you names who acted, and no cost (%s)" % line, line == "Player 1 charmed a die from you for their next turn.")
	check("Charm on you: Player 1 holds your die (%d held)" % h.s.seats[0].held, h.s.seats[0].held == 1 and h.s.seats[3].dice == 2)


func test_charm_on_another() -> void:
	var line: String = await _cpu_charm([200, 400, 250, 250])
	check("a computer player’s Charm on another reads the same way (%s)" % line, line == "Player 1 charmed a die from Player 2 for their next turn.")
	check("Charm on another: Player 1 holds Player 2’s die", h.s.seats[0].held == 1 and h.s.seats[1].dice == 2)

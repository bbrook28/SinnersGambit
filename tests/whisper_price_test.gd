## Whisper of Desire's price as the screen says it (Ben's card "Show 50 points (Recommended)", 2026-12-29): 50 points while
## Lust's roll would send her to Purgatory, else free, on its button, in her box sideways and on the card that picks a player.
## godot --headless --path . --script res://tests/whisper_price_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

const SINS := ["gluttony", "lust", "wrath", "pride"]
const LOW := [1, 2, 3]    # would send her to Purgatory
const FINE := [1, 2, 4]   # would not


func _initialize() -> void:
	await run("whisper_price_test", [test_rule, test_on_screen])


## Lust (seat 1) has rolled and may swap before the roll scores.
func _swap_table(device: String, faces: Array, points: int) -> void:
	await table_at(device, 1, faces, SINS)
	h.s.seats[1].points = points
	h.s.seats[1].last_roll = faces.duplicate()   # the roll she holds (table_at queues faces for the next one)
	h.s.seats[1].used = {}
	h.s.seats[1].used_t1 = false
	h.s.seats[0].last_roll = [6, 5, 1]
	h.act = {}
	h.s.phase = Rules.SWAP
	h._refresh()
	await process_frame
	await process_frame


func test_rule() -> void:
	await _swap_table("iphone", LOW, 100)
	check("a roll bound for Purgatory: Whisper costs 50", Rules.price_now(h.s, 1, "whisper") == 50)
	for ph in [Rules.FATE, Rules.GAMBIT, Rules.END]:
		h.s.phase = ph
		check("not while a roll waits to be scored (%s): no price from an old roll" % ph, Rules.price_now(h.s, 1, "whisper") == 0)
	h.s.phase = Rules.SWAP
	check("only the player who rolled", Rules.price_now(h.s, 0, "whisper") == 0)
	h.s.seats[1].last_roll = FINE
	check("any other roll: free", Rules.price_now(h.s, 1, "whisper") == 0)
	h.s.seats[1].last_roll = LOW.duplicate()
	var r: Dictionary = Rules.use(h.s, "whisper", {"mine": 0, "target": 0, "theirs": 0})
	check("the swap takes the 50 once (%s, paid %s)" % [h.s.seats[1].points, r.get("paid")], r.get("paid") == 50 and h.s.seats[1].points == 100 - 50 + 60)
	TableScreen.fake_device = ""


func test_on_screen() -> void:
	for dev in TableScreen.DEVICES:
		for row in [[LOW, 100, "50 points"], [LOW, 20, "50 points"], [FINE, 100, "Free"]]:
			await _swap_table(dev, row[0], row[1])
			var want: String = row[2]
			var said: Array = _texts(h.btn.whisper)
			check("%s, %s, %d points: the button says %s %s" % [dev, row[0], row[1], want, said], said.has(want))
			var box: Control = _meta_node(h, "side_abilities")
			if box != null:
				var line := "WHISPER OF DESIRE · " + want.to_upper()
				var room: float = box.size.x
				var off := ""
				var found := false
				for l in box.find_children("*", "Label", true, false):
					found = found or l.text == line
					if not box.get_global_rect().grow(0.5).encloses(l.get_global_rect()):
						off += " ‘%s’ leaves the box" % l.text
				check("%s: her box says ‘%s’, inside its %.0f px%s" % [dev, line, room, off], found and off == "" and box.size.x <= h.lay.bar.size.x * h.pt_k + 1.0)
			if row[1] < 50:
				continue
			h._on_ability("whisper", 1)
			await process_frame
			var card: Control = h.felt_card
			var badge: Node = _meta_node(card, "target_badge") if card != null else null
			var title: String = str(h.felt_words[0]) if not h.felt_words.is_empty() else ""
			check("%s: the card that picks a player says %s (%s)" % [dev, want, title], title == "WHISPER OF DESIRE · " + ("50" if want != "Free" else "FREE") and (badge == null or badge.text == want.to_upper()))
	TableScreen.fake_device = ""

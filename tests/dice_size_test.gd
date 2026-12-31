## Bigger dice (Ben, 2026-12-25, card "Build it (Recommended)": "The dice fill more of the empty table early in a match.
## I'd also work out sizes for the Duo and iPad ... Dice would visibly shrink as a player goes from 4 to 6."). On a roomy
## table the die's size comes from how many dice the turn is rolled with; a tight table (the folded Duo, phones held
## sideways) has no height to give and keeps its size.
## godot --headless --path . --script res://tests/dice_size_test.gd [-- only=test_name]
extends "res://tests/table_base.gd"

## The die's size for five or fewer before this change, on the tight tables: unchanged. In points of the screen itself since
## #165: the page under the top border is drawn 1 to 2% smaller there, and the dice keep their size on the glass.
const TIGHT := {"duo_folded": 44.4, "duo_folded_side": 42.9, "iphone_side": 37.0, "iphone_max_side": 41.7}
const SINS := ["gluttony", "lust", "wrath", "pride"]


func _initialize() -> void:
	await run("dice_size_test", [
		test_iphone_sizes,
		test_every_screen,
		test_same_size_all_turn,
		test_tags_inside,
	])
	TableScreen.fake_device = ""


func _with(n: int) -> Callable:
	return func(): h.s.seats[0].dice = n


func _dice() -> Array:
	return h.tray.get_children().filter(func(c): return c is Control and c.visible and not c.has_meta("row_gap"))


func _faces(n: int) -> Array:
	var out := []
	for i in n:
		out.append([6, 5, 4][i % 3])
	return out


## The sizes of the trial he saw; three and four were 72 there, with a borrowed die's tag cut by the rim (test_tags_inside).
func test_iphone_sizes() -> void:
	for pair in [[3, 65], [4, 65], [5, 57], [6, 48], [9, 30]]:
		await table_at("iphone", 0, _faces(pair[0]), SINS, _with(pair[0]))
		tap("roll")
		await frames(2)
		var got: float = _dice()[0].size.x / h.pt_k
		check("iphone: %d dice are %.1f points (%d)" % [pair[0], got, pair[1]], absf(got - pair[1]) < 0.5)


func test_every_screen() -> void:
	for dev in TableScreen.DEVICES:
		var last := 999.0
		for n in [1, 3, 4, 5, 6, 8, 12]:
			await table_at(dev, 0, _faces(n), SINS, _with(n))
			tap("roll")
			await frames(2)
			var d: Array = _dice()
			var k: float = h.pt_k
			var felt: Rect2 = h.table_node.get_global_rect().grow(-(h.RIM_PT if h.lay.roomy else h.RIM_TIGHT_PT) * k)
			var bar_foot: float = h.table_node.global_position.y + (h.lay.t_bar as Rect2).end.y * k
			var size: float = d[0].size.x / k
			var span: Rect2 = d[0].get_global_rect().merge(d[-1].get_global_rect())
			var over: float = (span.position.y - bar_foot) / k
			var need: float = h.lay.gap   # the page's own gap: it makes room for a card when one comes (even_page.gd, 2026-12-29)
			var ok: bool = d.size() == n and felt.encloses(span) and size <= last + 0.5 and over >= need - 0.5
			if not h.lay.roomy and n <= 5 and TIGHT.has(dev):
				ok = ok and absf(d[0].size.x / h.real_k - TIGHT[dev]) < 0.5
			check("%s: %d dice of %.1f points, never bigger than fewer dice, inside the felt, %.1f under the score bar (the page's gap, %.1f)" % [dev, n, size, over, need], ok)
			last = size


## Before the roll, after it and after Feast takes one away the dice keep their size. (A die bought or lent after the roll
## can shrink a full row: docs/layout-v2.md, Dice.)
func test_same_size_all_turn() -> void:
	for dev in ["iphone", "duo_open_side", "ipad", "duo_folded"]:
		for n in [3, 4, 5, 6]:
			await table_at(dev, 0, _faces(n), SINS, _with(n))
			var before: float = _dice()[0].size.x
			tap("roll")
			await frames(2)
			var rolled: float = _dice()[0].size.x
			tap("feast")
			tap("confirm")
			await frames(2)
			var left: Array = _dice()
			check("%s, %d dice: the same size before the roll, after it and after Feast (%.0f, %.0f, %.0f; %d left)" % [dev, n, before, rolled, left[0].size.x, left.size()],
				absf(before - rolled) < 1.0 and absf(rolled - left[0].size.x) < 1.0 and h.s.seats[0].last_roll.size() == n - 1)


## A borrowed die's tag hangs under it: whole on the felt of a roomy table. (On a tight table it hangs over the free
## height above the hint: tests/duo_test.gd.)
func test_tags_inside() -> void:
	for dev in TableScreen.DEVICES:
		for n in [3, 5, 8]:
			await table_at(dev, 0, _faces(n), SINS, func():
				h.s.seats[0].dice = n
				h.s.loans.append({"owner": 1, "taker": 0, "left": 2, "fresh": false, "rolled": false}))
			if not h.lay.roomy:
				break
			tap("roll")
			await frames(3)
			var tags: Array = h.tray.find_children("*", "", true, false).filter(func(c): return c is Control and c.has_meta("loan_tag"))
			var felt: Rect2 = h.table_node.get_global_rect()
			var foot: float = (felt.end.y - tags[0].get_global_rect().end.y) / h.pt_k if tags.size() == 1 else -1.0
			check("%s, %d dice: the borrowed die’s tag is there and clear of the rim (%.1f over the table’s foot)" % [dev, n, foot],
				tags.size() == 1 and foot >= h.RIM_PT + 2.0)

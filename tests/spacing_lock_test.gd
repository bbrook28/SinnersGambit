## The match page's spacing is locked to the larger-text look (Ben's card "Yes, fix the crown (Recommended)", 2027-01-01). It
## replaces the lock on build 0.44.0 and keeps its rule (Ben, 2026-12-31: "The spacing from the last TestFlight build
## should've been locked..."; his card "0.44.0, locked (Recommended)": "Nothing on the match page moves from where it is in
## 0.44.0, on any screen. A test fails if anything shifts."). Where every piece stands on every screen is in
## tests/spacing_larger_text.json, the leader's silver outline with it and the sign that opens the
## menu (his card "Build and commit (Recommended)", the same day: the lock was written again for both). Written again on
## 2027-01-02 for the wider space under the portraits, the lower End turn, and the score details' tap area, now the whole
## THIS TURN panel (his card "Lock the new ones (Recommended)"), and once more that day for the unfolded Duo sideways (his card "8 points (Recommended)"). A piece that moves by more than SLACK points fails.
## Only Ben unlocks it. After his yes: godot --headless --path . --script res://tests/spacing_lock_test.gd -- write=<file>
extends "res://tests/table_base.gd"

const LOCK := "res://tests/spacing_larger_text.json"
const SLACK := 0.15
var now := {}


func _initialize() -> void:
	await run("spacing_lock_test", [test_locked, test_label_after_roll])
	TableScreen.fake_device = ""


func test_locked() -> void:
	for dev in TableScreen.DEVICES:
		TableScreen.fake_device = dev
		var d: Dictionary = TableScreen.DEVICES[dev]
		var tall: int = int(round(1080.0 * d.h / d.w))
		await screen([4, 5, 6], 1, false, ["wrath", "pride", "gluttony", "envy"], tall)
		tap("ready")
		await _note(dev, "before the roll")
		tap("roll")
		await _note(dev, "a scoring roll")
		await screen([1, 2, 3, 3], 1, false, ["lust", "wrath", "gluttony", "pride"], tall)
		tap("ready")
		tap("roll")
		await _note(dev, "Purgatory")
		for k in TableScreen.TIPS:
			h.tips_seen[k] = true
		h.tips_seen.erase("fall")
		h.tips = true
		h._tip_check()
		h.tips = false
		check("%s: the Purgatory tip is up to measure" % dev, h.tip_strip != null)
		await _note(dev, "the Purgatory tip")
		# Ben, 2026-12-31: "The in purgatory tip is NOT centered."; in the message bar since 2027-01-01
		check("%s: the Purgatory tip is in the message bar, centered" % dev, h.title.text.begins_with("Purgatory:") and h.title.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER)
		await screen([4, 5, 6], 1, false, ["wrath", "pride", "gluttony", "envy"], tall)
		h.s.seats[1].points = 1040
		h.s.danse = true
		h.s.danse_turns = [1, 1, 1, 1]
		tap("ready")
		h._refresh()
		await _note(dev, "Danse Macabre")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("write="):
			var f := FileAccess.open(a.substr(6), FileAccess.WRITE)
			f.store_string(JSON.stringify(now, "", true))
			f.close()
			return
	var was = JSON.parse_string(FileAccess.get_file_as_string(LOCK))
	check("the locked places are read: %d looks" % (was.size() if was is Dictionary else 0), was is Dictionary and was.size() == now.size())
	if not was is Dictionary:
		return
	for look in now:
		var off := []
		var a: Dictionary = was.get(look, {})
		for k in a:
			if not now[look].has(k):
				off.append(k + " is gone")
				continue
			var most := 0.0
			for n in 4:
				most = maxf(most, absf(float(a[k][n]) - float(now[look][k][n])))
			if most > SLACK:
				off.append("%s %s, was %s" % [k, str(now[look][k]), str(a[k])])
		for k in now[look]:
			if not a.has(k):
				off.append(k + " is new")
		check("%s: all %d pieces in their locked places (%s)" % [look, a.size(), "; ".join(off.slice(0, 6))], a.size() >= 15 and off.is_empty())


## The roll as it is played, animated, into Purgatory: the "In Purgatory" label is built again as the dice land. It keeps its
## place's size and stays clear of what is under it (Ben, 2026-12-31: "The circled box shouldn't touch the frame below it").
func test_label_after_roll() -> void:
	for dev in TableScreen.DEVICES:
		TableScreen.fake_device = dev
		var d: Dictionary = TableScreen.DEVICES[dev]
		await screen([1, 2, 3, 3], 1, false, ["lust", "wrath", "gluttony", "pride"], int(round(1080.0 * d.h / d.w)))
		h.animate = true
		tap("ready")
		tap("roll")
		for f in 200:
			await _game_step(1.0 / 30.0)
		await frames(4)
		var tag: Control = h.panels[0].strip
		var r := Rect2((tag.global_position - h.global_position) / h.pt_k, tag.size / h.pt_k)
		var under: float = h.lay.table.position.y - r.end.y
		if h.lay.around:   # the player under this one, not the board
			under = INF
			for i in range(1, 4):
				var w: Rect2 = h.lay.cols[i].window
				if w.position.x < r.end.x and w.end.x > r.position.x and w.position.y > r.position.y:
					under = minf(under, w.position.y - r.end.y)
		check("%s: after an animated roll the In Purgatory label is %.1f points tall (its place %.1f), %.1f clear of what is under it" % [dev, r.size.y, h.lay.cols[0].strip.size.y, under],
			h.s.seats[0].purgatory and tag.is_visible_in_tree() and absf(r.size.y - h.lay.cols[0].strip.size.y) < 0.6 and under > 2.0)
		_game_release()


## Where each piece stands now, points from the screen's top left: [left, top, width, height].
func _note(dev: String, look: String) -> void:
	await frames(3)
	var at := {}
	var pieces := {"goal": h.round_plaque, "danse bar": h.final_box, "menu": h.help_btn, "board": h.table_node, "message": h.title}
	for i in h.panels.size():
		for k in ["window", "strip"]:
			pieces["%s %d" % [k, i]] = h.panels[i].get(k)
		for c in h.panels[i].window.get_children():
			if c.get_meta("leader_mark", "") == "outline" and not c.is_queued_for_deletion():
				pieces["leader outline"] = c
	var tray_n := 0
	if h.tray != null and is_instance_valid(h.tray):
		for c in h.tray.get_children():
			if c is Control and c.has_meta("face"):
				pieces["die %d" % tray_n] = c
				tray_n += 1
	for k in h.btn:
		if h.page.is_ancestor_of(h.btn[k]) if h.btn[k] is Node and is_instance_valid(h.btn[k]) else false:
			pieces["button " + str(k)] = h.btn[k]
	for k in pieces:
		var n = pieces[k]
		if n is Control and is_instance_valid(n) and n.is_visible_in_tree():
			at[k] = _pt(Rect2(n.global_position - h.global_position, n.size))
	for i in h.lay.cols.size():
		for k in ["window", "plate", "strip"]:
			var r: Rect2 = h.lay.cols[i][k]
			at["place of %s %d" % [k, i]] = _r(r)
	for k in ["table", "hint", "bottom", "tokens"]:
		at["place of " + k] = _r(h.lay[k])
	at["scale and safe area"] = [snappedf(h.real_k / h.pt_k, 0.001), snappedf(h.safe_t / h.pt_k, 0.1), snappedf(h.safe_l / h.pt_k, 0.1), snappedf(h.safe_b / h.pt_k, 0.1)]
	now["%s, %s" % [dev, look]] = at


func _pt(r: Rect2) -> Array:
	return _r(Rect2(r.position / h.pt_k, r.size / h.pt_k))


func _r(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y].map(func(v): return snappedf(v, 0.01))

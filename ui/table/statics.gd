## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: the static functions (they use only constants, each other and the nested classes).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/hooks.gd extends this file.
extends "res://ui/table/pieces.gd"



## The 70% fall in words (Stage 11d1): "Every die shows 1, 2 or 3" when all of them do, else "3 of your 4 dice show 1, 2
## or 3".
static func fall_words(low: int, n: int) -> String:
	if low >= n:
		return "Every die shows 1,\u00a02,\u00a0or\u00a03"
	return "%d of your %d dice show 1,\u00a02,\u00a0or\u00a03" % [low, n]


## The notes as the build carries them.
static func notes_words() -> String:
	var t := FileAccess.get_file_as_string(NOTES_FILE).strip_edges()
	return t if t != "" else "No test notes in this build."


## The notes file's shape (Ben, 2026-12-06: "better formatting for the test notes. It's a big wall of text right now").
## The file stays plain text, because it is also TestFlight's What to Test; the card draws its structure:
## - the first line: the heading (the version and the devices);
## - a line ending in ":" : a section label ("Sin pick:");
## - a line starting "- " : an item; a short phrase before its first ": " is its lead ("Greed: check ...");
## - any other line: a sentence. Empty lines are only spacing.
## Returns one {kind: head | label | item | line, lead, words} a line.
static func notes_items(text: String) -> Array:
	var out := []
	for raw in text.split("\n"):
		var ln: String = raw.strip_edges()
		if ln == "":
			continue
		if out.is_empty():
			out.append({"kind": "head", "lead": "", "words": ln})
		elif ln.begins_with("- "):
			var body: String = ln.substr(2).strip_edges()
			var at: int = body.find(": ")
			if at > 0 and at <= NOTES_LEAD_MAX:
				out.append({"kind": "item", "lead": body.substr(0, at), "words": body.substr(at + 2).strip_edges()})
			else:
				out.append({"kind": "item", "lead": "", "words": body})
		elif ln.ends_with(":"):
			out.append({"kind": "label", "lead": "", "words": ln.substr(0, ln.length() - 1)})
		else:
			out.append({"kind": "line", "lead": "", "words": ln})
	return out


## The readout's rows (notes_items' shape, marked "screen"): the size in points (pixels over the scale) with the pixels
## and the scale beside it, and the safe area's insets in points. Points to one decimal where they are not whole.
static func screen_rows(px_size: Vector2, scale: float, safe_px: Rect2) -> Array:
	var sc: float = scale if scale > 0.0 else 1.0
	var k: String = String.num(sc, 2)
	if not k.contains("."):
		k += ".0"
	var pt := func(v: float) -> String:
		var r: float = snappedf(v / sc, 0.1)
		return str(int(round(r))) if is_equal_approx(r, round(r)) else String.num(r, 1)
	var size_w := "%s × %s points (%d × %d pixels, %s per point)" % [pt.call(px_size.x), pt.call(px_size.y), int(round(px_size.x)), int(round(px_size.y)), k]
	var safe_w := "Top %s, bottom %s, left %s, right %s points." % [pt.call(maxf(0.0, safe_px.position.y)), pt.call(maxf(0.0, px_size.y - safe_px.end.y)),
		pt.call(maxf(0.0, safe_px.position.x)), pt.call(maxf(0.0, px_size.x - safe_px.end.x))]
	return [
		{"kind": "label", "lead": "", "words": "This screen", "screen": true},
		{"kind": "item", "lead": "Size", "words": size_w, "screen": true},
		{"kind": "item", "lead": "Safe area", "words": safe_w, "screen": true},
	]


## 0.38.0d: a later step's amount on the ledger card: signed, or "Free" for an ability used at no cost (a row of 0 with
## nothing to pop: Strike, Spark, Superiority armed while free). A cost and a gain that net to 0 say "0".
static func ledger_amount(st: Array) -> String:
	if int(st[1]) == 0 and (st.size() < 4 or (st[3] as Array).is_empty()):
		return "Free"
	return _signed_line(int(st[1]))


## A signed amount in the score ledger: + or the minus sign ("+150", "−50").
static func _signed_line(n: int) -> String:
	if n == 0:
		return "0"   # as the big number writes it (_sgn): a roll that scored nothing is Roll 0, not +0
	return "+%d" % n if n > 0 else "−%d" % -n


## The settle's shape over w (0 to 1): _Ember.settle_curve.
static func settle_curve(w: float, rebound: float) -> float:
	return _Ember.settle_curve(w, rebound)


## A shown change that is a loss: it starts with the minus sign (U+2212 since Stage 11d2b, Ben's card "Minus sign
## (Rec.)"), or a hyphen in older words.
static func is_loss(w: String) -> bool:
	return w.begins_with("−") or w.begins_with("-")


## How many of a seat's n rival dice its one row of w points shows (Stage 11g; Ben's card after 11f, "2 dice + '+N'
## (Rec.)"): all n where they fit at RIVAL_D, else the number that fit less one, the last place going to the "+N" tag.
## 3 fit at 4 players on the iPhones and the Max (84.3 wide), 4 at 2 and 3 players.
static func rival_shown(n: int, w: float) -> int:
	var fit: int = int(floor((w + RIVAL_GAP) / (RIVAL_D + RIVAL_GAP)))
	return n if n <= fit else maxi(0, fit - 1)


## The engine's answer about Reduce Motion as on or off. It is an int, not a bool: 1 on, 0 off, -1 unknown (the
## platform does not report it: in Godot 4.7 only macOS, Windows and Android do, so an iPhone always says -1). Only 1 is
## on. Assigned straight to a bool, -1 reads as true, and build 157 (0.32.0) held the whole menu still on an iPhone
## with Reduce Motion off. A setting the platform cannot report is not taken as on.
static func reduce_from(answer: int) -> bool:
	return answer == 1


## Whether an ability sleeps until abilities open (Stage 11d1: round 1 is roll and buy only): every ability but an
## always-on one, and Slow Drip of those (Tribute counts from round 1).
static func _sleeps(key: String) -> bool:
	return not Sins.PASSIVE.has(key) or key == "drip"


## A news entry's words in one sentence, for the pass page (you) or the seat card (they): "Player 1 struck you: -50."
static func news_line(e, voice := "you") -> String:
	if not (e is Dictionary):
		return str(e)
	var w: String = str(e.get(voice, e.get("you", "")))
	var c: String = str(e.get("change", ""))
	if c != "":
		w += ": " + c
	return w if w.ends_with(".") else w + "."


## The words broken into lines for a width of wpt points at size_pt, as _wrap_even decides them (see there); with
## own_fs, each line also fits own_px pixels at the phone's own pixel size own_fs.
static func wrap_lines(words: String, f: Font, size_pt: float, wpt: float, joins := false, own_fs := 0, own_px := 0.0) -> String:
	if f == null or wpt <= 0.0:
		return words
	var fs: int = maxi(1, int(round(size_pt * WRAP_REF_K)))
	var room: float = wpt * WRAP_REF_K
	var paras: Array = []
	for para in words.split("\n"):
		var lines: Array = _greedy(para, f, fs, room, own_fs, own_px)
		if lines.size() >= 2:
			if joins:
				# the phone breaks a joined text itself: only its last two words are kept together, so the last is
				# never alone and every line before can still fill
				var at: int = para.rfind(" ")
				paras.append(para.substr(0, at) + "\u00A0" + para.substr(at + 1) if at > 0 else para)
				continue
			# a last line held together by U+00A0 (no_widow's join, a joined phrase) is two words or more, not a lone
			# word: _greedy splits on plain spaces only, so it must be looked for here too (session #14's flags: "brings
			# up / your choice card.", "left in / it.": Ben's card "Fix now (Recommended)")
			var last_line: String = str(lines[-1])
			if not last_line.contains(" ") and not last_line.contains("\u00A0"):
				lines = _one_down(lines, f, fs, room, own_fs, own_px)
		paras.append("\n".join(lines))
	return "\n".join(paras)


## The lone-word fix (0.38.0e item 16): the last word of the line before comes down to a last line of one word, if the
## two fit (room at fs, and own_room at own_fs); else the lines as they were. One word only, never a phrase.
static func _one_down(lines: Array, f: Font, fs: int, room: float, own_fs := 0, own_room := 0.0) -> Array:
	var above: PackedStringArray = str(lines[-2]).split(" ", false)
	if above.size() < 2:
		return lines
	var last: String = above[-1] + " " + str(lines[-1])
	if f.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		return lines
	if own_fs > 0 and f.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, own_fs).x > own_room:
		return lines
	var out: Array = lines.slice(0, lines.size() - 2)
	out.append(" ".join(above.slice(0, above.size() - 1)))
	out.append(last)
	return out


## Greedy lines: a word goes on the line while the line fits room at fs and, with own_fs, own_room at own_fs.
static func _greedy(para: String, f: Font, fs: int, room: float, own_fs := 0, own_room := 0.0) -> Array:
	var lines: Array = []
	var cur := ""
	for w in para.split(" ", false):
		var t: String = w if cur == "" else cur + " " + w
		var over: bool = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room
		if own_fs > 0:
			over = over or f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, own_fs).x > own_room
		if cur != "" and over:
			lines.append(cur)
			cur = w
		else:
			cur = t
	lines.append(cur)
	return lines


## "Player 1 and Player 2", "Player 1, Player 2, and Player 3".
static func _and_list(names: Array) -> String:
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + ("," if names.size() > 2 else "") + " and " + str(names[-1])


## A power's short line on the Sin pick, its numbers read from cfg (so a tuning change is shown), in the cards' word
## "player". At most 8 words each, as approved (build/art_pass/review/picker_v2/power_lines.md); the full words are on
## the rules sheet.
static func pick_short(key: String, cfg: Dictionary) -> String:
	match key:
		"spark":
			var faces: Array = []
			for f in range(int(cfg.spark_min), 7):
				faces.append(str(f))
			var said: String = faces[0] if faces.size() == 1 else ",\u00a0".join(faces.slice(0, -1)) + (",\u00a0or\u00a0" if faces.size() > 2 else "\u00a0or\u00a0") + faces[-1]   # the group kept whole (D5)
			return "Make a player reroll a %s." % said
		"strike":
			return "Player chooses: lose %d or lend a die." % int(cfg.strike_loss)
		"tribute":
			return "Gain %s of others’ gains from abilities." % Rules.part_word(int(cfg.tribute_part))   # 8 words at most (picker_test)
		"deal":
			return "Player chooses: pay %d or lend a die." % int(cfg.deal_pay)
		"whisper":
			return "Swap your lowest die for a player’s highest."
		"charm":
			return "Borrow a player’s die for your next turn."
		"glance":
			return "Copy the highest die shown, one pip lower."
		"grasp":
			return "Copy a player’s Spark, Whisper, Feast, or Drip."
		"hubris":
			return "Beat the roll before yours for %d more points, or score 0." % int(cfg.hubris_win_add)   # 0.38.0e item 12
		"superiority":
			return "The first player who uses an ability on you loses %d." % int(cfg.superiority_loss)
		"feast":
			return "Destroy your lowest 4,\u00a05,\u00a0or\u00a06. Gain %d." % int(cfg.feast_gain)
		"bite":
			return "Steal %d plus a fifth of their lead." % int(cfg.bite_steal)
		"drip":
			return "Gain %d when your roll scores under %d." % [int(cfg.drip_gain), int(cfg.drip_under)]
		"aura":
			return "Next turn, a player rolls one die twice and keeps the lower."
	push_error("pick_short: no short line for %s" % key)   # loud: a new ability needs its line
	return ""


## Which edges of a scrolling list have more beyond them: [above, below].
static func scroll_edges(sc: ScrollContainer) -> Array:
	if sc == null or not is_instance_valid(sc):
		return [false, false]
	var sb := sc.get_v_scroll_bar()
	return [sb.value > 0.5, sb.value < sb.max_value - sb.page - 0.5]


## The sheet's height, layout points: 268 without the Test notes row, 334 with it (0.38.0c: no Later rows) (it stands SETTINGS_FOOT over the safe bottom).
static func settings_height(notes_row: bool) -> float:
	var live: int = 3 if notes_row else 2
	var later: float = 0.0 if SETTINGS_LATER.is_empty() else SETTINGS_LATER_GAP + SETTINGS_LATER_LABEL + SETTINGS_LATER.size() * SETTINGS_ROW_LATER
	return SETTINGS_PAD_Y + SETTINGS_TITLE_H + SETTINGS_TITLE_GAP + live * SETTINGS_ROW_SUB + later + SETTINGS_DONE_GAP + SETTINGS_CTRL_H + SETTINGS_PAD_Y


## Test notes: the file on a card, in its shape (notes_items): the heading in gold Cinzel, a section's label in bone
## Cinzel, each item a bullet with its words hung clear of the dot, an item's lead phrase in gold Cinzel 13 over its
## sentence in bone Garamond 16. The list scrolls when it is longer than the card. Gold here is small and not a
## button: the one gold frame is still Close.
## A sentence whose last two words are joined by a no-break space, so a wrap never leaves its last word alone on a line
## (Stage 11a, carried from 10d3: "again." alone on the Test notes card). The text server keeps U+00A0 unbroken
## (tests/table_stage9_11_test.gd's test_stage11a_notes measures every note's last line).
static func no_widow(text: String) -> String:
	var at: int = text.rfind(" ")
	if at <= 0 or text.count(" ") < 3:
		return text
	# Stage 12j: a hyphen in the last word is a break too ("left-aligned." ended a line alone as "aligned."): there it is
	# the non-breaking hyphen (U+2011, in EB Garamond)
	return text.substr(0, at) + "\u00A0" + text.substr(at + 1).replace("-", "\u2011")


## How far a fade is in at T: 0 before t0, up over d, held, then down over d2 from t1 (the mocks' in-and-out curves).
static func _inout(T: float, t0: float, d: float, t1: float, d2: float) -> float:
	if T < t0:
		return 0.0
	var a: float = minf(1.0, (T - t0) / d) if d > 0.0 else 1.0
	if T > t1:
		a = minf(a, maxf(0.0, 1.0 - (T - t1) / d2))
	return a


## The seat's Purgatory window: the path its layer loads (the tests read it).
static func purgatory_path(sin: String) -> String:
	return "res://assets/art/runtime/sins/%s_purgatory.png" % sin

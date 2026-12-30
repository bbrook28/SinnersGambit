## 0.38.0c: the screen standards' guard tests (standing requirements 159 to 164, docs/screen-checklist.md section 5),
## run at every state the audit tool reaches (tools/audit_shots.gd's own flows: no picture is taken, the checks read the
## live screen), on the four phones, plus a lint of game/sins.gd's words.
## godot --headless --path . --audio-driver Dummy --script res://tests/screen_standards_test.gd [-- device=iphone] [only=strings]
## A failure names its rule, the phone, the state and what broke; the summary counts each rule's failures.
##   159 strings: no straight apostrophe or quote, no "Lend you", no placeholder word ("Later", "TODO", a lone "–", a
##       test's 0:00), no Sin's name standing for a seat in a hint, every result line a sentence with a verb.
##   160 lines: a state change (an ability used, a Hubris roll, a Purgatory fall or escape) leaves a line in the hint;
##       THIS TURN equals the sum of the ledger's rows (0.38.0d: the breakdown line is gone, the pops say each part); every
##       ability the turn player used after the roll, and every Superiority loss, has its own row (0.38.0c fix round).
##   161 tags: no Label on the table outside the tag, plate, bar, button or card components.
##   162 states: an armed token drawn at full strength; every disabled token with its reason.
##   163 overlays: nothing of the table drawn above an open sheet or card; a sheet with no dim leaves nothing half cut
##       under its edge.
##   165 tag room (0.38.0e item 7, Ben's card "4 pt room + plain tag (Recommended)"): every status tag (a seat's framed
##       status, the "Your turn" ribbon, the "N dice" tag, a borrowed die's tag) keeps at least TAG_ROOM_PT between its
##       words' ink (the glyphs' outlines, line by line) and its drawn rim's inner edge, on every side.
##   164 textures: every TextureRect, and every Sin window's picture, drawn at or under its texture's pixels (on the
##       largest phone); a Sin window shows one picture at full strength (0.38.0c fix round).
extends "res://tools/audit_shots.gd"

const Sins = preload("res://game/sins.gd")
const PHONES := ["iphone", "iphone_max", "iphone17", "iphone15_max"]
const LARGEST := "iphone_max"   # 440 x 956 pt, the largest supported phone
const SIN_NAMES := ["Wrath", "Pride", "Greed", "Lust", "Envy", "Gluttony", "Sloth"]
## A word a sentence in a result line may carry as its verb (the lint's heuristic: a sentence with none is flagged).
const VERBS := ["is", "are", "was", "were", "be", "has", "have", "had", "rolled", "rerolled", "came", "lent", "lends",
	"lend", "chose", "lose", "loses", "lost", "pay", "pays", "paid", "gain", "gains", "gained", "stole", "steals",
	"take", "takes", "took", "taken", "score", "scores", "scored", "left", "leaves", "cost", "costs", "sent", "shows", "show",
	"copies", "copied", "kept", "keep", "fell", "fall", "falls", "beat", "beats", "failed", "fails", "swapped", "swaps",
	"gets", "get", "got", "wins", "won", "win", "loses", "sits", "goes", "went", "moves", "moved", "rolls", "roll",
	"buy", "bought", "buys", "ends", "end", "plays", "playing", "chooses", "choosing", "out"]

var fails := {}       # rule -> count
var total := 0
var only := ""
var prev := {}        # the last state's numbers, for the change checks (160)
var sins_done := false
var sins_read := 0    # game/sins.gd strings the lint read (the guard below needs at least one)
var visited := {}     # phone -> states checked (the guard below needs at least one per phone)


func _initialize() -> void:
	TableScreen.still = true
	TableScreen.real_art = true
	TableScreen.rules_over = {}
	TableScreen.settings_path = "user://screen_standards_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TableScreen.settings_path))
	var devs: Array = PHONES
	for a in OS.get_cmdline_user_args():
		if a.begins_with("device="):
			devs = [a.substr(7)]
		if a.begins_with("only="):
			only = a.substr(5)
	_lint_sins()
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	for d in devs:
		dev = d
		prev = {}
		await _all()
	for m in missing:
		_flag("flow", "%s: the button %s was not there" % [m[0], m[1]])
	# #43 (rules as tests, step 1): the rules above only count problems, so a run that reached no screen or read no Sin
	# card would pass. This guard needs states on every phone and Sin-card strings, and it counts whatever only= says.
	var empty: Array = devs.filter(func(d): return int(visited.get(d, 0)) == 0)
	if empty.is_empty() and sins_read > 0:
		print("PASS screen_standards ran: states checked per phone %s, %d sins.gd strings read" % [str(visited), sins_read])
	else:
		total += 1
		print("FAIL screen_standards ran nothing: no state on %s; %d sins.gd strings read" % [str(empty), sins_read])
	print("screen_standards: %d check(s) failed; by rule %s" % [total, str(fails)])
	print("screen_standards_test: %d failure(s)" % total)
	quit(1 if total > 0 else 0)


func _flag(rule: String, what: String) -> void:
	if only != "" and not rule.begins_with(only):
		return
	fails[rule] = int(fails.get(rule, 0)) + 1
	total += 1
	print("FAIL %s %s" % [rule, what])


## The audit tool's _shot, with no picture: the checks of this state.
func _shot(name: String) -> void:
	_clear_awaken()
	for i in 4:
		await process_frame
	var at := "%s %s" % [dev, name]
	visited[dev] = int(visited.get(dev, 0)) + 1
	var cover := -1
	for ov in [h.howto, h.sin_card, h.seat_card, h.ledger_card, h.log_card, h.pick_card, h.main_menu, h.game_menu, h.settings_card, h.confirm_card, h.notes_card, h.rules_page]:
		if ov != null and ov.visible and ov.get_parent() == h:
			cover = maxi(cover, ov.get_index())
	var shown: Array = []   # [node, alpha, layer index]
	_seen(h, 1.0, -1, shown)
	_strings(at, shown)
	_lines(at, name)
	if cover < 0:
		_tags(at, shown)
		_states(at, shown)
		_tag_room(at, shown)
	_overlays(at, shown, cover)
	if dev == LARGEST:
		_textures(at, shown)
	print("state ", at)


## Every visible CanvasItem under n with its drawn alpha and the screen layer it is in.
func _seen(n: Node, alpha: float, layer: int, out: Array) -> void:
	for c in n.get_children():
		if not (c is CanvasItem) or not c.visible:
			continue
		var a: float = alpha * c.modulate.a * c.self_modulate.a
		var ly: int = c.get_index() if n == h else layer
		if a > 0.02:
			out.append([c, a, ly])
			_seen(c, a, ly, out)


# ---- 159: the words

func _text_of(c) -> String:
	if c is Label or c is Button or c is RichTextLabel:
		return str(c.text) if not (c is RichTextLabel) else c.get_parsed_text()
	return ""


func _strings(at: String, shown: Array) -> void:
	var said := {}
	for it in shown:
		var t: String = _text_of(it[0]).replace(" ", " ")
		if t.strip_edges() == "" or said.has(t):
			continue
		said[t] = true
		var why := _banned(t)
		if why != "":
			_flag("159 strings", "%s: %s in '%s'" % [at, why, t.left(90)])
	# the hint and the result line: a Sin's name never stands for a seat; each sentence has a verb
	if h.title != null and is_instance_valid(h.title) and h.title.is_visible_in_tree():
		var hint: String = h.title.text.replace(" ", " ")
		for sn in SIN_NAMES:
			var rx := RegEx.create_from_string("\\b%s('s| (rolled|rerolled|lends|lent|stole|gains|loses|lost|chose|takes|took|pays|paid|is|was|has|copies))\\b" % sn)
			if rx.search(hint) != null:
				_flag("159 strings", "%s: the Sin's name %s stands for a seat in the hint '%s'" % [at, sn, hint.left(90)])
		if h.flash_line != "" and hint.begins_with(h.flash_line.replace(" ", " ").left(12)):
			for sentence in _sentences(hint):
				if not _has_verb(sentence):
					_flag("159 strings", "%s: a result sentence with no verb '%s'" % [at, sentence])


func _banned(t: String) -> String:
	if t.contains("'"):
		return "a straight apostrophe"
	if t.contains("\""):
		return "a straight quote"
	if t.contains("Lend you"):
		return "'Lend you'"
	for w in ["Later", "TODO"]:
		if RegEx.create_from_string("\\b%s\\b" % w).search(t) != null:
			return "the placeholder word %s" % w
	if t.strip_edges() == "–" or t.strip_edges() == "-":
		return "a dash for a missing value"
	if t.contains("0:00") and not TableScreen.test_notes:
		return "a test time 0:00 in a release build"
	return ""


func _sentences(t: String) -> Array:
	var out: Array = []
	for part in RegEx.create_from_string("[^.!?]+[.!?]").search_all(t):
		var p: String = part.get_string().strip_edges()
		if p.length() > 1:
			out.append(p)
	return out


func _has_verb(sentence: String) -> bool:
	var words := sentence.to_lower().replace(",", " ").replace(":", " ").replace(".", " ").split(" ", false)
	for w in words:
		# 0.38.0c: a contraction holds its verb ("You’re still in Purgatory.")
		if VERBS.has(w) or w.ends_with("ed") or w.ends_with("’re") or w.ends_with("’m") or w.ends_with("'re") or w.ends_with("'m"):
			return true
	return false


## game/sins.gd's words: the same banned forms in every string it holds.
func _lint_sins() -> void:
	if sins_done:
		return
	sins_done = true
	var src := ""
	for ln in FileAccess.get_file_as_string("res://game/sins.gd").split("\n"):
		if ln.strip_edges().begins_with("#"):
			continue
		var cut: int = ln.rfind("#")
		src += (ln.substr(0, cut) if cut > ln.rfind("\"") else ln) + "\n"
	var n := 0
	for m in RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"").search_all(src):
		var t: String = m.get_string(1)
		if t.length() < 4 or not t.contains(" "):
			continue   # a key or a single word
		n += 1
		var why := _banned(t.replace("\\\"", "“"))
		if why != "":
			_flag("159 strings", "game/sins.gd: %s in '%s'" % [why, t.left(90)])
	sins_read = n
	print("sins.gd: %d strings read" % n)


# ---- 160: a line for every change, and THIS TURN adds up

func _lines(at: String, name: String) -> void:
	if h.s == null or h.main_menu.visible:
		prev = {}
		return
	# 0.38.0c: a state is compared only with the one before it in the same flow (each flow is its own mock match: the
	# first state of a flow after a result in the last flow is not a result left unsaid; c04, c34, c43, c70, c72, d26, d30)
	var now := {"flow": flow, "seq": h.result_seq, "purg": h.s.seats.map(func(p): return p.purgatory), "turn": h.s.turn,
		"hubris": h.s.seats.map(func(p): return p.hubris), "phase": h.s.phase, "round": h.s.round_number}
	var hint: String = h.title.text if h.title != null and is_instance_valid(h.title) else ""
	if not prev.is_empty() and prev.flow == now.flow and prev.turn == now.turn and prev.round == now.round:
		if now.seq != prev.seq and str(h.flash_line).strip_edges() == "":
			_flag("160 lines", "%s: an ability was used and the result line is empty" % at)
		for i in now.purg.size():
			if i < prev.purg.size() and now.purg[i] != prev.purg[i] and i == h.s.turn and not hint.to_lower().contains("purgatory"):
				_flag("160 lines", "%s: %s Purgatory and the hint does not say so ('%s')" % [at, "fell into" if now.purg[i] else "got out of", hint.left(80)])
		var t: int = h.s.turn
		if t < prev.hubris.size() and prev.hubris[t] and not now.hubris[t] and not hint.contains("Hubris"):
			_flag("160 lines", "%s: a Hubris roll ended and the hint does not say how ('%s')" % [at, hint.left(80)])
	prev = now
	# THIS TURN: when an ability changed the turn player's points, the panel shows the parts, and they add up
	if h.view != "turn" or h.s.phase == Rules.FATE:
		return
	var led: Dictionary = h.ledger(h.s.turn)
	_rows_for_uses(at, led)
	var parts: Array = led.rows.slice(1).filter(func(r): return str(r[0]) != "Buy a die")
	if parts.is_empty() and str(led.get("note", "")) == "":
		return
	# 0.38.0d: the breakdown line is gone (each part pops where it happened, and the ledger card lists them): the ledger's
	# rows must add up from its start to its TOTAL, and THIS TURN (the big number) must show that change, so no part goes
	# unsaid
	var run := 0
	for r in led.rows:
		run += int(r[1])
	if int(led.from) + run != int(led.total):
		_flag("160 lines", "%s: from %d the ledger's rows %s do not add up to its TOTAL %d" % [at, int(led.from), str(led.rows), int(led.total)])
	if h.score_label != null and is_instance_valid(h.score_label) and h.score_label.is_visible_in_tree() and not h.score_label.has_meta("counting_to"):
		if h.score_label.text != h._sgn(run):
			_flag("160 lines", "%s: THIS TURN shows %s and the ledger's rows add up to %s" % [at, h.score_label.text, h._sgn(run)])


## 0.38.0c fix round (F3): every ability the turn player used after the roll has its own ledger row (one at 0 included),
## and every Superiority loss this turn is a row of its own. Read from outside the ledger: the rules' record of the turn's
## uses (p.used, with p.last_grasp for what Grasp copied) and the match log's lines of this turn (the trailing lines by
## the turn player, with Tribute's and a Spark's lines among them). Hubris and Glance are said in the Roll row's note,
## Lust's own Whisper in the roll, so they have none.
func _rows_for_uses(at: String, led: Dictionary) -> void:
	var t: int = h.s.turn
	var p = h.s.seats[t]
	var labels: Array = led.rows.slice(1).map(func(r): return str(r[0]))
	for k in p.used:
		var kk: String = str(p.last_grasp) if k == "grasp" else str(k)
		if ["hubris", "glance", "tribute"].has(kk) or k == "whisper":
			continue
		var want: String = h.SHORT.get(kk, Sins.ability_name(k))
		if not labels.has(want):
			_flag("160 lines", "%s: %s was used this turn and has no row of THIS TURN (%s)" % [at, want, str(led.rows)])
	var lost := 0
	var me: String = " %s: " % h.who(t)
	var lines: Array = h.log.lines()
	for n in range(lines.size() - 1, -1, -1):
		var ln: String = lines[n]
		if not (ln.contains(me) or ln.contains("Tribute:") or ln.contains("used Spark of Rage")):
			break
		if ln.contains(me) and ln.contains("Superiority: %s lost" % h.seat_name(t)):
			lost += 1
	var rows: int = labels.count(h.SUPERIORITY_ROW) - (1 if p.used.has("superiority") else 0)
	if rows != lost:
		_flag("160 lines", "%s: Superiority took points %d time(s) this turn and THIS TURN has %d row(s) for it (%s)" % [at, lost, rows, str(led.rows)])


# ---- 161: no bare label on the table

func _component(c: Node) -> bool:
	var n: Node = c
	while n != null and n != h:
		if n is BaseButton or n is PanelContainer or n is Panel:
			return true
		for m in ["piece", "status_box", "tag", "plate", "bar", "card", "breakdown", "component", "table_card", "band_card", "win_table", "plaque", "free_head"]:
			if n.has_meta(m):
				return true
		n = n.get_parent()
	# a label laid on a component that is its sibling (the round line on its plaque, the hint's head on its strip)
	var r: Rect2 = c.get_global_rect().grow(-1.0)
	for sib in c.get_parent().get_children():
		if sib != c and sib is Control and sib.is_visible_in_tree() and (sib is Panel or sib is PanelContainer or sib is Label and sib.get_theme_stylebox("normal") is StyleBoxTexture) and sib.get_global_rect().encloses(r):
			return true
	return false


func _tags(at: String, shown: Array) -> void:
	if h.s == null or h.view != "turn" or h.s.winner >= 0 or not str(h.s.draw) in ["false", "[]", ""]:
		return   # the win page is a page of its own: its title and sentence are not on the table
	for it in shown:
		var c = it[0]
		if c is Label and c.text.strip_edges() != "" and not _component(c):
			_flag("161 tags", "%s: a bare label '%s' at %s (%s)" % [at, c.text.left(40).replace("\n", " "), str(c.get_global_rect().position.round()), _chain(c)])


func _chain(c: Node) -> String:
	var out: Array = []
	var n: Node = c.get_parent()
	while n != null and n != h and out.size() < 6:
		out.append("%s%s" % [n.get_class(), ("[" + ",".join(n.get_meta_list()) + "]") if not n.get_meta_list().is_empty() else ""])
		n = n.get_parent()
	return " < ".join(out)


# ---- 162: armed at full strength, disabled with a reason

func _states(at: String, shown: Array) -> void:
	for it in shown:
		var c = it[0]
		if not (c is Button) or not c.has_meta("token"):
			continue
		var st := str(c.get_meta("token"))
		if (st == "armed" or st == "confirm") and it[1] < 0.99:
			_flag("162 states", "%s: the armed token %s is drawn at %.2f" % [at, str(c.get_meta("key", "")), it[1]])
		if st == "off" and not c.has_meta("under_card") and str(c.get_meta("detail", "")).strip_edges() == "":
			_flag("162 states", "%s: the off token %s has no reason" % [at, str(c.get_meta("key", ""))])


# ---- 163: an open sheet or card covers what is under it

func _overlays(at: String, shown: Array, cover: int) -> void:
	if cover >= 0:
		var card: Control = h.get_child(cover)
		# 0.38.0c: an overlay is a Control whose dim is its first child (a ColorRect, or the reading cards' _HoleDim with
		# its fill); the first run read the overlay's own color, so every overlay counted as undimmed
		var dim: float = card.color.a if card is ColorRect else 0.0
		for ch in card.get_children():
			if ch is ColorRect:
				dim = maxf(dim, ch.color.a)
			elif ch is Control and "fill" in ch and ch.fill is Color:
				dim = maxf(dim, ch.fill.a)
		for it in shown:
			var c = it[0]
			if it[2] > cover and c is Control and _draws(c) and not _part_of_overlay(c):
				_flag("163 overlays", "%s: %s drawn over the open %s" % [at, _say(c), str(card.name)])
		if dim < 0.3:
			_half_cut(at, shown, card, cover)
	# the felt's cards (the target, Hubris, seat and ledger cards on the turn page) cut nothing in half under them
	if h.felt_card != null and is_instance_valid(h.felt_card) and h.felt_card.is_visible_in_tree():
		var fr: Rect2 = h.felt_card.get_global_rect()
		for it in shown:
			var c = it[0]
			if c is Control and c.has_meta("pips") and c.is_visible_in_tree() and not h.felt_card.is_ancestor_of(c):
				var r: Rect2 = c.get_global_rect()
				if r.intersects(fr) and not fr.encloses(r) and r.intersection(fr).get_area() > 4.0:
					_flag("163 overlays", "%s: a die half under the felt's card at %s" % [at, str(r.position.round())])


func _draws(c: Control) -> bool:
	return (c is Label and c.text.strip_edges() != "") or c is TextureRect or (c is Button and c.text != "") or c.has_meta("pips")


func _part_of_overlay(c: Node) -> bool:
	for ov in [h.howto, h.sin_card, h.seat_card, h.ledger_card, h.log_card, h.pick_card, h.main_menu, h.game_menu, h.settings_card, h.confirm_card, h.notes_card, h.rules_page]:
		if ov != null and (ov == c or ov.is_ancestor_of(c)):
			return true
	return false


func _half_cut(at: String, shown: Array, card: Control, cover: int) -> void:
	var panels: Array = card.find_children("*", "Control", true, false).filter(func(p): return p.is_visible_in_tree() and (p is Panel or p is PanelContainer) and p.get_global_rect().size.x > card.get_global_rect().size.x * 0.6)
	if panels.is_empty():
		return
	var pr: Rect2 = panels[0].get_global_rect()
	for it in shown:
		var c = it[0]
		if it[2] < cover and c is Control and _draws(c):
			var r: Rect2 = c.get_global_rect()
			if r.intersects(pr) and not pr.encloses(r) and r.intersection(pr).get_area() > 4.0 and r.get_area() < pr.get_area():
				_flag("163 overlays", "%s: %s half cut by %s's edge" % [at, _say(c), str(card.name)])


func _say(c: Control) -> String:
	var t := _text_of(c).replace("\n", " ").left(30)
	return "%s%s at %s" % [c.get_class(), (" '%s'" % t) if t != "" else "", str(c.get_global_rect().position.round())]


# ---- 164: no picture drawn larger than its own pixels

func _textures(at: String, shown: Array) -> void:
	for it in shown:
		var c = it[0]
		if not (c is TextureRect) or c.texture == null:
			continue
		var ts: Vector2 = c.texture.get_size()
		if c.texture is GradientTexture1D or c.texture is GradientTexture2D or minf(ts.x, ts.y) <= 8.0:
			continue   # a ramp (a gradient a few pixels across): made to be stretched, it has no pixels to lose
		var r: Vector2 = c.get_global_rect().size * c.get_global_transform().get_scale().abs()
		var drawn := r
		match c.stretch_mode:
			TextureRect.STRETCH_KEEP, TextureRect.STRETCH_KEEP_CENTERED, TextureRect.STRETCH_TILE:
				drawn = ts
			TextureRect.STRETCH_KEEP_ASPECT, TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
				var k: float = minf(r.x / ts.x, r.y / ts.y)
				drawn = ts * k
			TextureRect.STRETCH_KEEP_ASPECT_COVERED:
				var k2: float = maxf(r.x / ts.x, r.y / ts.y)
				drawn = ts * k2
		if drawn.x > ts.x + 1.0 or drawn.y > ts.y + 1.0:
			_flag("164 textures", "%s: %s drawn %s from %s px (%.2fx)" % [at, c.texture.resource_path.get_file(), str(drawn.round()), str(ts), drawn.x / ts.x])
	# 0.38.0c fix round: the Sin windows draw their pictures in code (_Arch's still, the Purgatory window _Held), each
	# across its whole rect; and a window shows one picture at full strength, never two stacked
	for it in shown:
		var w = it[0]
		if w is Button and w.has_meta("arch"):
			var full := 0
			for layer in w.get_children():
				if not (layer is Control) or not layer.visible or not ("tex" in layer) or not (layer.tex is Texture2D):
					continue
				var ts2: Vector2 = layer.tex.get_size()
				var r2: Vector2 = layer.get_global_rect().size * layer.get_global_transform().get_scale().abs()
				if r2.x > ts2.x + 1.0 or r2.y > ts2.y + 1.0:
					_flag("164 textures", "%s: %s drawn %s from %s px (%.2fx)" % [at, layer.tex.resource_path.get_file(), str(r2.round()), str(ts2), r2.x / ts2.x])
				if layer.modulate.a * layer.self_modulate.a >= 0.99:
					full += 1
			if full > 1:
				_flag("164 textures", "%s: the window %s draws %d pictures at full strength" % [at, str(w.get_meta("key", "")), full])


# ---- 165: room inside a tag

const TAG_ROOM_PT := 4.0
## A slim piece's rim, in its texture's pixels: rim_tint.png's opaque band (alpha over half from pixel 1 to 36: the lit
## metal and its dark lip). Measured on the drawn pixels in 0.38.0e (the '5 dice' tag of c10 on the iPhone and the
## iPhone 17, build038d/sweep11b: lit to 3.0 pt, the lip's last pixel at 3.3 pt), not the 2.5 pt of kit.gd's comment.
## A piece's slim (viewport units a texture pixel) scales it. A new rim picture means measuring again.
const RIM_TEX_PX := 36.0


## The ink of label l in the global pixels, every line (a multi-line label measured line by line: _ink_rect takes one).
func _label_ink(l: Label) -> Rect2:
	var u := Rect2()
	var idx := 0
	for line in l.text.split("\n"):
		if line.strip_edges() != "":
			var t := Label.new()
			t.text = line
			t.add_theme_font_override("font", l.get_theme_font("font"))
			t.add_theme_font_size_override("font_size", l.get_theme_font_size("font_size"))
			h.add_child(t)
			var r: Rect2 = h._ink_rect(t)
			var first: Rect2 = t.get_character_bounds(0)
			t.free()
			var at: Rect2 = l.get_character_bounds(idx)
			var g := Rect2(l.get_global_transform() * (at.position + r.position - first.position), r.size * l.get_global_transform().get_scale())
			u = g if u.size == Vector2.ZERO else u.merge(g)
		idx += line.length() + 1
	return u


func _tag_room(at: String, shown: Array) -> void:
	if h.s == null or h.view != "turn":
		return
	for it in shown:
		var c = it[0]
		if not (c is PanelContainer) or not (c.has_meta("status_box") or c.has_meta("ribbon") or c.has_meta("more") or c.has_meta("loan_tag")):
			continue
		var sb = c.get_theme_stylebox("panel")
		var slim: float = float(sb.get("slim")) if sb != null and sb.get("slim") != null else 0.0
		var l = c.get_meta("label") if c.has_meta("label") else null
		if l == null:
			for k in c.get_children():
				if k is Label:
					l = k
		if l == null or not is_instance_valid(l) or l.text.strip_edges() == "" or slim <= 0.0:
			continue
		var rim: float = RIM_TEX_PX * slim   # viewport pixels
		var inner: Rect2 = c.get_global_rect().grow(-rim)
		var ink: Rect2 = _label_ink(l)
		var gaps := [ink.position.x - inner.position.x, inner.end.x - ink.end.x, ink.position.y - inner.position.y, inner.end.y - ink.end.y]
		var least: float = gaps.min() / h.pt_k
		if least < TAG_ROOM_PT - 0.05:
			_flag("165 tag room", "%s: '%s' %.1f pt from its rim (left, right, top, bottom: %s pt)" % [at, l.text.replace("\n", " / "), least, str(gaps.map(func(g): return snappedf(g / h.pt_k, 0.1)))])

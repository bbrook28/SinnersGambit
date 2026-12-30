## Stage 10e: the practice match (the tutorial), over the table screen (ui/table_screen.gd). Approved storyboard:
## build/main_screen/handoff_stage_10e.md (section 4 has the cards' words), with Ben's fixes in MAIN_SCREEN_STAGES.md,
## "10e storyboard decided": card 15 reads "One ability a turn, and no buying on a Feast turn. Tap End turn." and every
## Feast amount is the rules' own (70). The cards were reworded in #118 (Ben, 2026-12-26: "Read and approved").
##
## The learner plays Gluttony (Player 2) against Wrath (Player 1), Sloth (Player 3) and Pride (Player 4), which the practice plays itself:
## every die of the match is scripted (Faces), so no bots are needed. The match is a real one on the rules as built
## (Config, never the tests' rules_over), so every number on a card is read from it, never written in.
## Seven lessons: rolling, buying, round 1 and the awakening, an ability (Feast), Purgatory and the escape, another
## player's ability (Wrath's Strike, then Bite back), and the final round after a jump to round 8.
##
## This node lies over the table screen, reaching the screen's edges (a bleed). On a step that waits for a tap on one
## control the screen dims except that control, which a gold ring circles, and every other tap does nothing but pulse
## the ring once (Ben's card "Nothing; the gold ring pulses once (Rec.)"): this node takes every tap but the lit
## controls' and the Menu's (_has_point). A read step goes on with a tap anywhere. A rival's turn plays on its own
## (about 1.5 s; taps do not rush it: #101). A card waits until the table is quiet (TableScreen.moment_busy), so it never sits
## over a moment.
##
## Saved at each lesson's first turn (practice_path: the lesson's step and the match, in ui/match_save.gd's format, with
## its own version), so a practice left or killed comes back at the start of the turn where its lesson began.
extends Control

const Rules = preload("res://game/rules.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")
const Kit = preload("res://ui/kit.gd")
const MatchSave = preload("res://ui/match_save.gd")
const Version = preload("res://ui/version.gd")

const SINS := ["wrath", "gluttony", "sloth", "pride"]   # Pride: Ben's card "Pride, build it (Recommended)", #117; they roll and pass, always behind Wrath and you
const ME := 1                  # the learner's seat (Player 2, Gluttony)
const LESSONS := 7
const SHORT := ["", "ROLLING", "BUYING", "ROUND 1", "ABILITIES", "PURGATORY", "HITS", "DANSE MACABRE"]   # the storyboard's (mock.html); the last is base.gd's FINAL_NAME (Ben's card, 2026-12-29)
const NAMES := ["", "Rolling and scoring", "Buying a die", "Round 1 and the awakening", "Using an ability",
	"Purgatory and the escape", "Another player’s ability", "The final round"]
const SAVE_VERSION := 2   # 2: four players (#117)
static var practice_path := "user://practice_save.json"   # the tests point it elsewhere

## The look (the storyboard's mock.html): the dim and the gold ring.
const DIM := 0.6               # a step with a lit control
const DIM_READ := 0.55         # a card with nothing lit (the first card)
const DIM_BUTTONS := 0.45      # #106's screen, a rival's turn: the buttons' own light (_dim_buttons)
const DIM_JUMP := 0.85         # "Some rounds later"
const RING := Color(1.0, 214.0 / 255.0, 120.0 / 255.0, 0.95)
const GLOW := Color(1.0, 190.0 / 255.0, 90.0 / 255.0, 0.55)
const LIT_PAD_PT := 5.0        # a lit control's ring stands this far out from it
const LIT_RADIUS_PT := 14.0    # at most (a pill's ends: half its height)
const PULSE_S := 0.5           # the ring's one pulse on a tap off target
const CARD_SIDE_PT := 16.0
const SKIP_H := 44.0           # the Skip pill (Ben's card, #55: "Make it 44 pt (Recommended)"; 36 before)
const SKIP_W := 76.0
const SKIP_CLEAR := 8.0        # the lesson's line ends at least this far from it
const SKIP_LINES := 5.0        # ... and between its two lines, where it needs two
## A rival's turn (Ben's card "On their own, about 1.5 s each, a tap to speed up (Rec.)", the speed-up replaced in #101 by
## his "Same as the match": a tap skips the animation playing and nothing else; the length again after the 10e build:
## "1.5 s as approved (Rec.)"): this long after the turn opens it rolls, and this long after the roll has landed (about
## 0.7 s of the table's own landing) it ends (or it arms an ability, and picks): about 1.5 s for a plain turn, measured
## with scratch/stage11e/rival_time.gd. A moment on the turn (the awakening, a hit) plays out on top.
const RIVAL_BEFORE_S := 0.35
const RIVAL_AFTER_S := 0.45


class Faces:
	var queue: Array = []
	func _init(f: Array) -> void:
		queue = f.duplicate()
	func randi_range(_a: int, _b: int) -> int:
		return 4 if queue.is_empty() else queue.pop_front()   # past the script every die shows 4 (never reached)


var t                          # the table screen
var steps: Array = []          # the script (_script)
var at := -1                   # the step now
var card: Control              # the coach card up now, or null
var panel_off := false         # the abilities beside the table are hidden under it (_side_panel)
var panel_seen := [0, 0]       # that panel (its id) and the frame it was first seen on
var dimmer: ColorRect
var dimmed                     # the controls drawn dimmed now, or null (_dim_buttons); untyped: a redraw frees them
var rings: Control
var pulse := 0.0               # the ring's pulse (0 to 1)
var pulses := 0                # taps off target answered with a pulse (the tests count them)
var reads := 0                 # read steps gone on from
var lit_rects: Array = []      # the lit controls now, in this node's pixels
var hole_rects: Array = []     # where a tap reaches the table: the controls a step waits for, and the Menu
var rival := {}                # a rival's turn under way: {seat, faces, phase, ready}
var done := false              # the match is over: the win page's own buttons (TableScreen._page_win)
var kept_names: Array = []     # the table's player names and size, put back when the practice ends
var kept_seats := 4


func _init(table) -> void:
	t = table
	name = "Practice"
	mouse_filter = Control.MOUSE_FILTER_STOP
	steps = _script()
	dimmer = ColorRect.new()
	dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = _dim_shader()
	dimmer.material = m
	add_child(dimmer)
	rings = _Rings.new()
	rings.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rings.set_anchors_preset(Control.PRESET_FULL_RECT)
	rings.host = self
	add_child(rings)


# ---- the script

## Every step in order. kind: card (a coach card: read, or do with done), rival (a turn the practice plays), wait (until
## cond; pass: taps reach the table meanwhile, as the awakening's card needs), fn (run, then on). save: the lesson's
## first turn starts here (the save point). faces: the dice of the learner's next roll, set as the step starts.
## lit: what is lit and ringed; tap: what a tap may reach (by default the lit controls of a do step).
func _script() -> Array:
	var me = func(): return t.s.seats[ME]
	return [
		# ---- start (the card after "New here?"): Wrath has rolled already
		{"id": "s01", "lesson": 0, "kind": "card", "save": 1, "place": "felt", "title": "PRACTICE MATCH", "read": true, "scrim": DIM_READ,
			"body": func(): return "You’re %s, %s. The CPU plays the rest. The highest score of %d or more wins." % [t.sin_name(ME), t.seat_name(ME), int(t.s.cfg.win)]},
		# ---- 1. rolling and scoring
		{"id": "s02", "lesson": 1, "kind": "card", "place": "felt", "title": "ROLL", "faces": [5, 4, 2], "lit": ["primary"],
			"body": func(): return "Tap Roll to throw your %d dice." % me.call().dice,
			"done": func(): return t.s.phase != Rules.FATE},
		{"id": "s03", "lesson": 1, "kind": "card", "place": "low", "title": "SCORING", "read": true, "lit": ["big", "dice"],
			"body": func(): return "4,\u00a05,\u00a0and\u00a06 score 40,\u00a050,\u00a0and\u00a060. 1,\u00a02,\u00a0and\u00a03 score nothing. %s" % _made(me.call().last_roll)},
		{"id": "s04", "lesson": 1, "kind": "card", "place": "low", "title": "YOUR POINTS", "read": true, "lit": ["total"],
			"body": func(): return "TOTAL is your score. Tap it to see how the turn added up."},
		# ---- 2. buying a die
		{"id": "s05", "lesson": 2, "kind": "card", "place": "felt", "title": "BUY A DIE", "lit": ["buy"],
			"body": func(): return "Costs %d points. Rolls from your next turn on. One a turn. Tap Buy a die." % int(t.s.cfg.die_cost),
			"done": func(): return me.call().bought > 0},
		{"id": "s06", "lesson": 2, "kind": "card", "place": "low", "read": true, "lit": ["newdie"],
			"title": func(): return "%d DICE NEXT TURN" % t.next_dice(ME),
			"body": func(): return "More dice can score more points. %s: %d to buy." % [t.DICE_LEFT, t.s.supply]},
		# ---- 3. round 1 and the awakening
		{"id": "s07", "lesson": 3, "kind": "card", "place": "felt", "title": "ROUND 1", "read": true, "lit": ["plate"],
			"body": func(): return "Only roll and buy in round 1. Your two abilities open in round %d." % int(t.s.cfg.abilities_round)},
		{"id": "s08", "lesson": 3, "kind": "card", "place": "felt", "title": "END YOUR TURN", "lit": ["primary"],
			"body": func(): return "Tap End turn. %s plays next." % t.sin_name(2),
			"done": func(): return t.s.turn != ME},
		{"id": "r1s", "lesson": 3, "kind": "rival", "seat": 2, "faces": [4, 4, 1]},
		{"id": "r1p", "lesson": 3, "kind": "rival", "seat": 3, "faces": [5, 4, 1]},
		{"id": "r2w", "lesson": 3, "kind": "rival", "seat": 0, "faces": [6, 5, 2]},
		# the awakening's own card is the lesson (s10, s11): no coach card on top; a tap on it goes on
		{"id": "s10", "lesson": 3, "kind": "wait", "save": 1, "pass": true,
			"cond": func(): return t.view == "turn" and t.s.turn == ME and not t._awaken_on() and not t.moment_busy()},
		# ---- 4. using an ability
		{"id": "s12", "lesson": 4, "kind": "card", "place": "felt", "title": "ROLL", "faces": [6, 5, 4, 1], "lit": ["primary"],
			"body": func(): return "You have %s dice now. Roll, then use an ability. Tap Roll." % _count_word(me.call().dice).to_lower(),
			"done": func(): return t.s.phase != Rules.FATE},
		{"id": "s13", "lesson": 4, "kind": "card", "place": "low", "title": "FEAST", "lit": ["feast"],
			"body": func(): return "Destroy your lowest 4,\u00a05,\u00a0or\u00a06. Gain %d points. Tap Feast." % int(t.s.cfg.feast_gain),
			"done": func(): return not t.act.is_empty() and t.act.key == "feast"},
		{"id": "s14", "lesson": 4, "kind": "card", "place": "top",   # the approved frame's place (the mock's felt0 fell back to it)
			 "title": "CHECK, THEN CONFIRM", "lit": ["primary", "gone"], "tap": ["primary"],
			"body": func(): return "This destroys the marked die. Tap the gold button to Feast.",
			"done": func(): return me.call().used.has("feast")},
		{"id": "s15", "lesson": 4, "kind": "card", "place": "felt0", "title": "ONE A TURN", "lit": ["primary"],
			"body": func(): return "One ability a turn. No buying a die when you Feast. Tap End turn.",
			"done": func(): return t.s.turn != ME},
		{"id": "r2s", "lesson": 4, "kind": "rival", "seat": 2, "faces": [5, 2, 1]},
		{"id": "r2p", "lesson": 4, "kind": "rival", "seat": 3, "faces": [4, 4, 2]},
		{"id": "r3w", "lesson": 4, "kind": "rival", "seat": 0, "faces": [6, 6, 4]},
		# ---- 5. Purgatory and the escape
		{"id": "s16", "lesson": 5, "kind": "card", "save": 1, "place": "felt", "faces": [2, 1, 3], "lit": ["primary"],
			"title": func(): return "ROUND %d" % t.s.round_number,
			"body": func(): return "Tap Roll.",
			"done": func(): return t.s.phase != Rules.FATE},
		{"id": "s18", "lesson": 5, "kind": "card", "place": "top", "title": "PURGATORY", "read": true, "lit": ["dice"],
			"body": func(): return "You’re sent to Purgatory when %d%% or more of your dice show 1,\u00a02,\u00a0or\u00a03. With 3 dice, that’s all 3. You score nothing and your turn ends." % int(t.s.cfg.fall_pct)},
		{"id": "s19", "lesson": 5, "kind": "card", "place": "top", "title": "GETTING OUT", "lit": ["primary"],
			"body": func(): return "Roll a 1,\u00a02,\u00a0or\u00a03 next turn to get out. Until then, no buying and no abilities. Tap End turn.",
			"done": func(): return t.s.turn != ME},
		{"id": "r3s", "lesson": 5, "kind": "rival", "seat": 2, "faces": [5, 4, 1]},
		{"id": "r3p", "lesson": 5, "kind": "rival", "seat": 3, "faces": [5, 4, 3]},
		{"id": "r4w", "lesson": 5, "kind": "rival", "seat": 0, "faces": [5, 5, 1]},
		{"id": "s20", "lesson": 5, "kind": "card", "place": "felt", "title": "ROLL TO ESCAPE", "faces": [2, 6, 6], "lit": ["primary"],
			"body": func(): return "Roll a 1,\u00a02,\u00a0or\u00a03 to get out. Tap Roll to escape.",
			"done": func(): return t.s.phase != Rules.FATE},
		{"id": "s22", "lesson": 5, "kind": "card", "place": "low", "title": "FREE", "read": true, "lit": ["big", "dice"],
			"body": func(): return _freed(me.call().last_roll)},
		# the End turn after it (the storyboard's "not drawn" tap)
		{"id": "s22b", "lesson": 5, "kind": "card", "place": "felt", "title": "END YOUR TURN", "lit": ["primary"],
			"body": func(): return "Tap End turn.",
			"done": func(): return t.s.turn != ME},
		{"id": "r4s", "lesson": 5, "kind": "rival", "seat": 2, "faces": [6, 4, 1]},
		{"id": "r4p", "lesson": 5, "kind": "rival", "seat": 3, "faces": [6, 4, 2]},
		# ---- 6. another player's ability: Wrath's turn plays up to Strike on you, then you choose
		{"id": "s23", "lesson": 6, "kind": "rival", "save": 1, "seat": 0, "faces": [6, 6, 4], "strike": ME},
		{"id": "s24", "lesson": 6, "kind": "card", "place": "top", "title": func(): return "%s STRIKES YOU" % t.sin_name(0).to_upper(), "lit": ["choice"], "tap": ["choose_points", "choose_die"],
			"body": func(): return "Choose: lose %d points, or lend %s a die for %s’s next %d turns." % [int(t.s.cfg.strike_loss), t.sin_name(0), t.sin_name(0), int(t.s.cfg.strike_rounds)],
			"done": func(): return t.act.is_empty() and t.s.seats[0].used.has("strike")},
		{"id": "s25", "lesson": 6, "kind": "card", "place": "low", "title": "HITS SHOW HERE", "read": true, "lit": ["mywin"],
			"body": func(): return "Your window and score flash red when an ability hits you."},
		{"id": "r5w", "lesson": 6, "kind": "rival", "seat": 0, "finish": true},
		{"id": "s26a", "lesson": 6, "kind": "card", "place": "felt", "title": "ROLL", "faces": [6, 5, 1], "lit": ["primary"],
			"body": func(): return "Tap Roll.",
			"done": func(): return t.s.phase != Rules.FATE},
		{"id": "s26", "lesson": 6, "kind": "card", "place": "low", "title": "BITE BACK", "lit": ["bite"],
			"body": func(): return "Steal %d points from a player, plus a fifth of their lead over you.%s Tap Bite." % [int(t.s.cfg.bite_steal), _free_now("bite")],
			"done": func(): return not t.act.is_empty() and t.act.key == "bite"},
		{"id": "s27", "lesson": 6, "kind": "card", "place": "top", "title": "PICK A PLAYER", "lit": ["pick0"],
			"body": func(): return "The leader loses the most: %s gives up %d. Tap %s’s tile." % [t.sin_name(0), Rules.bite_steal_for(t.s, ME, 0), t.seat_tag(0)],
			"done": func(): return me.call().used.has("bite")},
		{"id": "s28", "lesson": 6, "kind": "card", "place": "felt", "lit": ["primary"],
			"title": func(): return "STOLE %d" % _stolen(),
			"body": func(): return "%s has %d and you have %d. Tap End turn." % [t.sin_name(0), t.s.seats[0].points, me.call().points],
			"done": func(): return t.s.turn != ME},
		# ---- 7. the final round: some rounds later (Ben's card "Jump to round 8 (Rec.)")
		{"id": "jump", "lesson": 7, "kind": "fn", "save": 1, "run": _jump},
		{"id": "s29", "lesson": 7, "kind": "card", "place": "mid", "title": "SOME ROUNDS LATER", "read": true, "scrim": DIM_JUMP,
			"body": func(): return "The practice skips ahead to round %d. %s." % [t.s.round_number, ", ".join(range(SINS.size()).map(func(i): return "%s %d" % ["you" if i == ME else t.sin_name(i), t.s.seats[i].points]))]},
		{"id": "s29b", "lesson": 7, "kind": "card", "place": "mid", "title": t.FINAL_NAME, "read": true, "scrim": DIM_JUMP,
			"body": func(): return "Starts when a player reaches %d.\nAttacks are free.\nGetting sent to Purgatory costs\u00a0a\u00a0die\u00a0or\u00a0%d\u00a0points." % [int(t.s.cfg.danse_at), int(t.s.cfg.fall_loss)]},
		{"id": "r8w", "lesson": 7, "kind": "rival", "seat": 0, "faces": [6, 5, 2]},
		{"id": "s32", "lesson": 7, "kind": "card", "place": "felt", "title": "YOUR LAST TURN", "faces": [6, 6, 5, 4, 2], "lit": ["topbar", "primary"], "tap": ["primary"],
			"body": func(): return "%s reached %d. Beat %d to win. Tap Roll." % [t.sin_name(0), int(t.s.cfg.win), _to_beat()],
			"done": func(): return t.s.phase != Rules.FATE},
		# Bite stays open here (the storyboard: "both taps go on"): it is lit beside End turn
		{"id": "s33", "lesson": 7, "kind": "card", "place": "low", "lit": ["total", "bite", "primary"], "tap": ["bite", "primary"],
			"title": func(): return "%d BEATS %d" % [me.call().points, _to_beat()],
			"body": func(): return "Attacks are free. Bite to widen your lead, or tap End turn.",
			"done": func(): return t.s.turn != ME or t.s.phase == Rules.OVER or (not t.act.is_empty() and t.act.key == "bite")},
		{"id": "s33b", "lesson": 7, "kind": "card", "place": "top", "title": "PICK A PLAYER", "lit": ["picks"], "skip_if": func(): return t.act.is_empty(),
			"body": func(): return "Tap a player’s tile.",
			"done": func(): return me.call().used.has("bite")},
		{"id": "s33c", "lesson": 7, "kind": "card", "place": "felt", "title": "END YOUR TURN", "lit": ["primary"], "skip_if": func(): return t.s.turn != ME,
			"body": func(): return "Tap End turn.",
			"done": func(): return t.s.turn != ME or t.s.phase == Rules.OVER},
		{"id": "r8s", "lesson": 7, "kind": "rival", "seat": 2, "faces": [5, 4, 1]},
		{"id": "r8p", "lesson": 7, "kind": "rival", "seat": 3, "faces": [5, 4, 2]},
		{"id": "end", "lesson": 7, "kind": "wait", "pass": true, "cond": func(): return t.s.phase == Rules.OVER},
	]


## "Your 5 and 4 make 90." from the roll: the scoring faces, largest first, and their score.
func _made(roll: Array) -> String:
	var sc: Array = roll.filter(func(f): return Rules.face_score(t.s.cfg, f) > 0)
	sc.sort()
	sc.reverse()
	if sc.is_empty():
		return "This roll scores nothing."
	return "Your %s make%s %d." % [_and(sc.map(func(f): return str(f))), "s" if sc.size() == 1 else "", Rules.score(t.s.cfg, roll)]


## "Your 2 got you out. Your two 6s score 120."
func _freed(roll: Array) -> String:
	var low: int = 0
	for f in roll:
		if f <= int(t.s.cfg.low_max):
			low = f
			break
	var sc: Array = roll.filter(func(f): return Rules.face_score(t.s.cfg, f) > 0)
	sc.sort()
	sc.reverse()
	var what := ""
	if sc.size() >= 2 and sc.all(func(f): return f == sc[0]):
		what = "%s %ds" % [_count_word(sc.size()).to_lower(), sc[0]]
	else:
		what = _and(sc.map(func(f): return str(f)))
	var gain: int = t.s.seats[ME].last_score
	if sc.is_empty():
		return "Your %d got you out. Play on as usual." % low
	return "Your %d got you out. Your %s score %d." % [low, what, gain]


static func _and(words: Array) -> String:
	if words.size() <= 1:
		return "".join(words)
	return ", ".join(words.slice(0, words.size() - 1)) + ("," if words.size() > 2 else "") + " and " + str(words[-1])


static func _count_word(n: int) -> String:
	return ["No", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine"][clampi(n, 0, 9)]


## " Free now: you’re within 150 points of the leader." while the attack is free, else "" (and an error: the script expects it
## free there).
func _free_now(key: String) -> String:
	if Rules.free_attack(t.s, ME, key):
		return " Free now: you’re within %d of the leader." % int(t.s.cfg.get("free_gap", 150))
	push_error("practice: %s is not free at step %s (the script expects it free)" % [key, steps[at].id])
	return ""


func _to_beat() -> int:
	var fl: int = Rules.final_leader(t.s)
	var best := 0
	for i in t.s.seats.size():
		if i != ME:
			best = maxi(best, t.s.seats[i].points)
	return best if fl >= 0 else int(t.s.cfg.win)


var bite_before := 0   # Wrath's points as the Bite lesson's pick was offered (s28's "STOLE n")


func _stolen() -> int:
	return maxi(0, bite_before - t.s.seats[0].points)


# ---- starting, saving, leaving

## A new practice on the table screen, from its first step.
func begin() -> void:
	var st = Rules.new_match(Config.merged({"seats": SINS.size()}), Faces.new([5, 5, 3]), SINS)
	t.practice_table(st)
	# Wrath (Player 1) has rolled already (the storyboard's s01): his first turn, played at once
	t._on_ready()
	t._on_roll()
	t.s.seats[0].spark_used = true   # the practice's Wrath holds Spark of Rage on your turns (the rivals are scripted)
	t._on_pass()
	_go(0)


## The practice saved, if there is one that passes every check: {step, lesson, match} (match as MatchSave.from_dict
## gives it), else {}. An old or broken file is ignored with an error logged.
static func saved(table) -> Dictionary:
	if not FileAccess.file_exists(practice_path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(practice_path))
	if not parsed is Dictionary or not parsed.get("match") is Dictionary:
		push_error("practice save: %s is not a saved practice; ignored" % practice_path)
		return {}
	if int(parsed.get("practice_version", -1)) != SAVE_VERSION:
		push_error("practice save: %s is version %s (this is %d); ignored" % [practice_path, str(parsed.get("practice_version")), SAVE_VERSION])
		return {}
	var step := str(parsed.get("step", ""))
	var lesson := int(parsed.get("lesson", -1))
	var ids := []
	var probe = new(table)
	for d in probe.steps:
		ids.append(d.id)
	probe.free()
	if not ids.has(step) or lesson < 1 or lesson > LESSONS:
		push_error("practice save: %s names step %s, lesson %d; ignored" % [practice_path, step, lesson])
		return {}
	var m := MatchSave.from_dict(parsed.match, table, practice_path)
	if m.is_empty():
		return {}
	return {"step": step, "lesson": lesson, "match": m}


static func clear() -> void:
	if FileAccess.file_exists(practice_path):
		var err := DirAccess.remove_absolute(practice_path)
		if err != OK:
			push_error("practice save: could not delete %s (%d)" % [practice_path, err])


## Comes back at a saved step (saved()), on that turn's page.
func resume(got: Dictionary) -> void:
	var st = got.match.state
	t.practice_table(st)
	t.log = got.match.log
	var i := _index(str(got.step))
	t._on_ready()
	_go(i)


func _save() -> void:
	if not t.saves:
		return   # a test's or a tool's screen writes no file, as for a real match
	var lesson := maxi(1, int(steps[at].lesson))
	MatchSave.write_at(practice_path, {"practice_version": SAVE_VERSION, "step": steps[at].id, "lesson": lesson, "match": MatchSave.to_dict(t)})


func _index(id: String) -> int:
	for i in steps.size():
		if steps[i].id == id:
			return i
	push_error("practice: no step %s" % id)
	return 0


## Some rounds later (Ben's card "Jump to round 8 (Rec.)"): round 8, Wrath to play, Wrath 930, you 860, Sloth 700 (the
## storyboard's numbers), Pride 620 (#117), every seat out of Purgatory with no loans, the dice the storyboard drew (Wrath
## 3, you 5, Sloth 3, and Pride 3) and the supply what is left of the 18 dice of a 4-player table after the Feast's die left the game.
func _jump() -> void:
	var st = Rules.new_match(Config.merged({"seats": SINS.size()}), Faces.new([]), SINS)
	var pts := [930, 860, 700, 620]
	var dice := [3, 5, 3, 3]
	var rolls := [[5, 4, 4], [6, 5, 4, 4, 2], [5, 4, 1], [6, 4, 2]]
	var held := 0
	for i in SINS.size():
		var p = st.seats[i]
		p.points = pts[i]
		p.dice = dice[i]
		p.last_roll = rolls[i]
		p.last_score = Rules.score(st.cfg, rolls[i])
		held += dice[i]
	st.gone = 1
	st.supply = maxi(0, SINS.size() * 3 + int(st.cfg.spare_dice) - held - st.gone)
	st.round_number = 8
	st.turn = 0
	st.turn_count = 7 * SINS.size()
	# the lesson opens with the Master's laugh, DANSE MACABRE, and the dying room (Ben's card "Keep the big moment", 2026-12-30):
	# the table has not shown its start yet (practice_table), and the first card waits for a quiet table
	st.danse = true   # Wrath and you are past 700; every seat has had its two turns in it, so the round ends the match
	st.danse_turns.fill(int(st.cfg.danse_turns))
	st.seats[0].spark_used = false
	# the match's log goes on through the jump (Stage 11e, Ben's card "Fix it (Rec.)"): the win page's TOOK, LOST and
	# FALLS are read from it (TableScreen.win_stats), so the lessons' Strike, Bite and fall count as in a real match
	var kept = t.log
	t.practice_table(st)
	t.log = kept
	t._on_ready()


## Leaves the practice for the main menu; its save stays ("Your place is kept").
func leave() -> void:
	t.end_practice()


## The practice has been played to its end: the save goes and every tip counts as seen (Ben's card "No, the practice
## counts as seen (Rec.)").
func finished() -> void:
	clear()
	t.tips_all_seen()


# ---- stepping

## draw: not after a step that has just drawn the page itself (_jump): a second redraw would cut off the moment it started.
func _go(i: int, draw := true) -> void:
	at = i
	_card_off()
	rival = {}
	if at >= steps.size():
		return
	var st: Dictionary = steps[at]
	if st.has("skip_if") and st.skip_if.call():
		_go(at + 1)
		return
	if st.get("save", 0) == 1:
		_save()
	if st.has("faces"):
		t.s.rng = Faces.new(st.faces)
	match str(st.kind):
		"fn":
			st.run.call()
			_go(at + 1, false)
			return
		"rival":
			rival = {"seat": int(st.seat), "phase": "open", "ready": true}
	if str(st.kind) == "card" and st.id == "s27":
		bite_before = t.s.seats[0].points
	if draw:
		t._refresh()


## Goes on from step i, if the practice is still on it (several redraws in one frame ask once each).
func _advance_from(i: int) -> void:
	if at == i:
		_go(i + 1)


func step_id() -> String:
	return str(steps[at].id) if at >= 0 and at < steps.size() else ""


func lesson() -> int:
	return int(steps[at].lesson) if at >= 0 and at < steps.size() else LESSONS


## Called by the table screen after each redraw: a do step whose tap has happened goes on.
func redrawn() -> void:
	if at < 0 or at >= steps.size():
		return
	if t.s.phase == Rules.OVER and not done:
		done = true
		finished()
	var st: Dictionary = steps[at]
	if str(st.kind) == "card" and st.has("done") and st.done.call():
		_advance_from.call_deferred(at)
	if card != null and is_instance_valid(card):
		var sk: Button = card.get_meta("skip")
		t.btn["practice_skip"] = sk
	_place()


## A wait's condition, a card's time to show, and a rival's next move are checked every frame.
func _process(_delta: float) -> void:
	if at < 0 or at >= steps.size() or t.s == null:
		return
	var st: Dictionary = steps[at]
	match str(st.kind):
		"wait":
			if st.cond.call():
				_go(at + 1)
				return
		"card":
			if card == null and _quiet():
				_card_on()
			elif st.has("done") and st.done.call():
				_go(at + 1)
				return
		"rival":
			_rival_tick()
	_place()


## The table is quiet: its turn page is up and no moment is playing (the awakening's card waits for a tap: a learner's
## is the lesson's, so a card never comes over it).
func _quiet() -> bool:
	return t.view == "turn" and not t.moment_busy() and not t._awaken_on() and not (t.main_menu != null and t.main_menu.visible)


# ---- a rival's turn (the practice plays it)

func _rival_tick() -> void:
	if not rival.get("ready", false) or not _quiet_for_rival():
		return
	var st: Dictionary = steps[at]
	var seat: int = rival.seat
	match str(rival.phase):
		"open":
			if t.s.turn != seat or t.view != "turn":
				return
			if st.get("finish", false):
				_rival_next("pass", RIVAL_AFTER_S)
			else:
				_rival_next("roll", RIVAL_BEFORE_S)
		"roll":
			t.s.rng = Faces.new(st.faces)
			t._on_roll()
			# the wait after the roll starts once it has landed (this tick runs only on a quiet table: TableScreen.holding
			# is on while the dice land), so the pause reads the same however long the landing takes
			rival.next = "strike" if st.has("strike") else "pass"
			rival.phase = "landed"
		"landed":
			_rival_next(str(rival.next), RIVAL_AFTER_S)
		"strike":
			t._on_ability("strike", seat)
			_rival_next("target", RIVAL_BEFORE_S)
		"target":
			t._on_target(int(st.strike))
			_go(at + 1)   # the choice is the learner's (s24)
		"pass":
			var nxt: int = (seat + 1) % t.s.seats.size()
			if nxt == ME:
				t.s.seats[0].spark_used = true   # the practice's Wrath holds Spark of Rage on your turns
			t._on_pass()
			_go(at + 1)


## A rival's next move after sec (on the game's own clock, TableScreen._after).
func _rival_next(phase: String, sec: float) -> void:
	rival.phase = phase
	rival.ready = false
	var r := rival
	t._after(sec, func(): r.ready = true)


## On a rival's turn the awakening's card is tapped away for them (theirs is not a lesson), and a moment plays out first.
## Stage 12b: while a card is up (the Menu, or a card opened from it) the rival waits, so it does not play on under the
## card and the card is not still up on the learner's next turn.
func _quiet_for_rival() -> bool:
	if t.view != "turn" or t.cards_up():
		return false
	if t._awaken_on():
		if t.awaken_state == "card" or t.awaken_state == "play":
			t._on_awaken_tap()
		return false
	return not t.moment_busy()


## The strip under the turn player's portrait: "Your turn", or a rival's Sin's name alone ("Sloth"), as a CPU's (Stage
## 13c, Ben's card "Sin name alone (Recommended)": "<Sin> is playing" took two lines in the 84.25 pt strip).
func turn_words(i: int) -> String:
	return "Your turn" if i == ME else t.cpu_words(i)


## Is a rival playing its turn now? The hint bar then says only what just happened, as on a CPU's turn (turn_board.gd).
func rival_playing() -> bool:
	return at >= 0 and at < steps.size() and str(steps[at].kind) == "rival" and t.s.turn != ME


# ---- taps

## Where this node takes taps: everywhere but the holes (the controls the step lets through, and the Menu). On a wait
## that lets taps through (the awakening's card) and on the win page, nowhere.
func _has_point(p: Vector2) -> bool:
	if at < 0 or at >= steps.size() or done:
		return false
	var st: Dictionary = steps[at]
	if str(st.kind) == "wait" and st.get("pass", false):
		return false
	for r in hole_rects:
		if r.has_point(p):
			return false
	return true


func _gui_input(ev: InputEvent) -> void:
	var press: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed)
	if not press:
		return
	accept_event()
	tapped()


## A tap this node took: a read card goes on; a do card's ring pulses once (the tap does nothing to the match). On a
## rival's turn it does nothing: a tap while an animation plays skips that one before it gets here (turn_board.gd _input),
## and the pauses always run (#101, Ben's card "Same as the match").
func tapped() -> void:
	if at < 0 or at >= steps.size():
		return
	var st: Dictionary = steps[at]
	match str(st.kind):
		"card":
			if card == null:
				return
			if st.get("read", false):
				reads += 1
				_go(at + 1)
			else:
				_pulse()


func _pulse() -> void:
	pulses += 1
	if not t.animate or t.reduce_motion:
		return
	var tw := create_tween()
	tw.tween_property(self, "pulse", 1.0, PULSE_S / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "pulse", 0.0, PULSE_S / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_method(func(_v): rings.queue_redraw(), 0.0, 1.0, 0.0)


## Skip (on every card) and the Menu's Leave practice: "Leave the practice?" (Ben's card: Leave or Stay).
func ask_leave() -> void:
	t._ask("Leave the practice?", "Your place is saved. You can continue from How to play.", "Leave", leave, "Stay")


# ---- the card, the lit controls, the dim

## The controls a lit name stands for, on the page now.
func _nodes(n: String) -> Array:
	var b: Dictionary = t.btn
	var ok := func(k): return b.has(k) and is_instance_valid(b[k]) and b[k].is_visible_in_tree()
	match n:
		"primary":
			for k in ["confirm", "roll", "settle", "pass"]:
				if ok.call(k):
					return [b[k]]
			return []
		"big":
			# THIS TURN's and TOTAL's whole sections, their labels included (#113: the ring cut through the labels)
			return [t.score_label, t.total_box].filter(func(c): return c != null and is_instance_valid(c) and c.is_visible_in_tree()).map(func(c): return c.get_parent())
		"dice":
			return [t.tray] if t.tray != null and is_instance_valid(t.tray) else []
		"total":
			return [b.ledger_open] if ok.call("ledger_open") else []
		"plate":
			return [b.asleep] if ok.call("asleep") else []
		"newdie", "gone":
			var key := "bought" if n == "newdie" else "feast_pick"
			if t.tray == null or not is_instance_valid(t.tray):
				return []
			return t.tray.find_children("*", "Control", true, false).filter(func(c): return c.has_meta(key))
		"choice":
			return ["choose_points", "choose_die"].filter(func(k): return ok.call(k)).map(func(k): return b[k])
		"mywin":
			return [b["sin%d" % ME]] if ok.call("sin%d" % ME) else []
		"topbar":
			for c in [t.final_box, t.header]:
				if c != null and is_instance_valid(c) and c.is_visible_in_tree():
					return [c]
			return []
		"picks":
			var out := []
			for i in t.s.seats.size():
				if ok.call("pick%d" % i):
					out.append(b["pick%d" % i])
			return out
		_:
			return [b[n]] if ok.call(n) else []


## A rect around controls, in this node's pixels.
func _rect_of(nodes: Array, union := true) -> Array:
	var me := get_global_rect().position
	var out := []
	for c in nodes:
		var r: Rect2 = c.get_global_rect()
		r.position -= me
		if union and not out.is_empty():
			out[0] = out[0].merge(r)
		else:
			out.append(r)
	return out


func _place() -> void:
	_place_now()
	_side_panel()


## Sideways, the turn player's abilities beside the table are not drawn while the coach card lies over any of them (Ben's
## card, #84: "Hide the panel (Recommended)"). Its opacity, not visible: that is the awakening card's (moment_play.gd), and
## a hidden panel would not be laid out, so there would be no rect to look at.
func _side_panel() -> void:
	if t.side_panel == null or not is_instance_valid(t.side_panel) or t.side_panel.is_queued_for_deletion():
		return
	var panel: Control = t.side_panel.get_child(0)
	if panel_seen[0] != panel.get_instance_id():
		panel_seen = [panel.get_instance_id(), Engine.get_process_frames()]
	if card == null or not is_instance_valid(card):
		panel_off = false
	elif Engine.get_process_frames() > panel_seen[1]:   # built by a redraw this frame it is not laid out yet: as it was, until the next
		panel_off = card.get_global_rect().intersects(panel.get_global_rect())
	panel.modulate.a = 0.0 if panel_off else 1.0


func _place_now() -> void:
	lit_rects = []
	hole_rects = []
	var k: float = t.pt_k
	var st: Dictionary = steps[at] if at >= 0 and at < steps.size() else {}
	var dim := 0.0
	_dim_buttons(null)
	if t.view == "turn" and not done and not st.is_empty():
		match str(st.kind):
			"card":
				if card != null:
					for n in st.get("lit", []):
						for r in _rect_of(_nodes(n), n != "picks"):
							r = r.grow(LIT_PAD_PT * k)
							if n == "big":
								r = r.grow_side(SIDE_LEFT, -2.0 * LIT_PAD_PT * k)   # inside its section: clear of DICE LEFT's label
							lit_rects.append(r)
					dim = DIM if not lit_rects.is_empty() else float(st.get("scrim", DIM_READ))
					if not st.get("read", false):
						for n in st.get("tap", st.get("lit", [])):
							for r in _rect_of(_nodes(n), false):
								hole_rects.append(r)
			"rival":
				# the board shows the rival's turn; the controls under it are dimmed and take no taps
				var tok: Array = _rect_of([t.buttons]) if t.buttons != null and is_instance_valid(t.buttons) else []
				if not tok.is_empty():
					lit_rects = []
					if t.lay.around:
						# #106: the players stand beside the controls. #108 (Ben's card "Remove the box (Recommended)"): the
						# buttons themselves are dimmed, with no dark rectangle round them
						_dim_buttons(t.buttons)
						_set_dim([], [], 0.0)
					else:
						dim = DIM
						var top: float = tok[0].position.y - 8.0 * k
						_set_dim([Rect2(Vector2(-10, -10), Vector2(size.x + 20, top + 10))], [0.0], dim)
					_menu_hole()
					rings.queue_redraw()
					return
	_menu_hole()
	var radii := []
	for r in lit_rects:
		radii.append(minf(r.size.y / 2.0, LIT_RADIUS_PT * k))
	_set_dim(lit_rects, radii, dim)
	rings.queue_redraw()
	_place_card()


## Draws these controls dimmed (opaque: at a lower opacity the page would show through), and the ones before at full light
## again; null: none.
func _dim_buttons(n: Control) -> void:
	if dimmed != null and is_instance_valid(dimmed) and dimmed != n:
		dimmed.modulate = Color.WHITE
	dimmed = n
	if n != null:
		n.modulate = Color(DIM_BUTTONS, DIM_BUTTONS, DIM_BUTTONS)


func _menu_hole() -> void:
	var b: Dictionary = t.btn
	if b.has("menu") and is_instance_valid(b.menu) and b.menu.is_visible_in_tree() \
			and not (card != null and is_instance_valid(card) and card.get_global_rect().intersects(b.menu.get_global_rect())):   # under the card no tap is the Menu's
		hole_rects.append_array(_rect_of([b.menu]))


func _set_dim(holes: Array, radii: Array, a: float) -> void:
	var m: ShaderMaterial = dimmer.material
	var hv := []
	var rv := []
	for i in 8:
		if i < holes.size():
			hv.append(Vector4(holes[i].position.x, holes[i].position.y, holes[i].size.x, holes[i].size.y))
			rv.append(float(radii[i]))
		else:
			hv.append(Vector4(0, 0, 0, 0))
			rv.append(0.0)
	m.set_shader_parameter("holes", hv)
	m.set_shader_parameter("radii", rv)
	m.set_shader_parameter("n", mini(holes.size(), 8))
	m.set_shader_parameter("dim", a)
	m.set_shader_parameter("size_px", size)
	dimmer.visible = a > 0.0


static var _dim_sh: Shader


static func _dim_shader() -> Shader:
	if _dim_sh == null:
		_dim_sh = Shader.new()
		_dim_sh.code = """shader_type canvas_item;
uniform vec4 holes[8];
uniform float radii[8];
uniform int n = 0;
uniform float dim = 0.6;
uniform vec4 col : source_color = vec4(0.031, 0.016, 0.024, 1.0);
uniform vec2 size_px = vec2(1.0);
float box(vec2 p, vec4 h, float r) {
	vec2 c = h.xy + h.zw * 0.5;
	vec2 q = abs(p - c) - h.zw * 0.5 + vec2(r);
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void fragment() {
	vec2 p = UV * size_px;
	float a = dim;
	for (int i = 0; i < n; i++) {
		a *= smoothstep(-0.75, 0.75, box(p, holes[i], radii[i]));
	}
	COLOR = vec4(col.rgb, a);
}
"""
	return _dim_sh


## The gold ring round each lit control: a 2 pt rim and a soft glow outside it, stronger while it pulses.
class _Rings extends Control:
	var host
	func _draw() -> void:
		var k: float = host.t.pt_k
		for r in host.lit_rects:
			var rad: float = minf(r.size.y / 2.0, LIT_RADIUS_PT * k)
			var g: float = 1.0 + host.pulse
			var steps_n := 7
			for j in range(steps_n, 0, -1):
				var grow: float = j * 2.0 * k * g
				var sb := StyleBoxFlat.new()
				sb.draw_center = false
				sb.border_color = Color(GLOW, GLOW.a * (1.0 - float(j) / (steps_n + 1)) * 0.35 * g)
				sb.set_border_width_all(maxi(1, int(round(2.0 * k))))
				sb.set_corner_radius_all(int(rad + grow))
				draw_style_box(sb, r.grow(grow))
			var rim := StyleBoxFlat.new()
			rim.draw_center = false
			rim.border_color = RING
			rim.set_border_width_all(maxi(1, int(round(2.0 * k * (1.0 + 0.5 * host.pulse)))))
			rim.set_corner_radius_all(int(rad))
			draw_style_box(rim, r)


func _card_off() -> void:
	if card != null and is_instance_valid(card):
		card.queue_free()
	card = null
	t.btn.erase("practice_skip")


## The coach card (the storyboard's card(): the kit's pewter panel, a gold-leaf title, one or two sentences, "Tap to go
## on." on a read, LESSON n OF 7 · NAME and the Skip pill), placed by _place_card.
func _card_on() -> void:
	var st: Dictionary = steps[at]
	var k: float = t.pt_k
	var was_on: bool = t.pt_on
	t.pt_on = true   # the table's font sizes in layout points
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * k, null, k)
	var w_pt: float = t.size.x / k - 2.0 * CARD_SIDE_PT   # the table screen's width (inside the safe area), as _place_card's left edge
	if t.lay.get("around", false):
		w_pt = t.lay.table.size.x   # Ben's card "As wide as table (Recommended)", 2026-12-24
	pc.custom_minimum_size.x = w_pt * k
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", int(round(6.0 * k)))
	pc.add_child(v)
	var inner: float = (w_pt - 2.0 * Kit.PANEL_PAD.x) * k
	var title_w: String = str(st.title.call() if st.title is Callable else st.title)
	var head: Label = t._cinzel_label(title_w, 16, Kit.ink("title"), true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Stage 12b: a card's title and sentences centered
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.gilt(head)
	v.add_child(head)
	var body_w: String = str(st.body.call())
	var body: Label = t._garamond_label(body_w, 16, Kit.BONE)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = inner
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(body)
	var words := [title_w, body_w]
	if st.get("read", false):
		var go: Label = t._garamond_label("Tap to go on.", 16, Kit.MUTED)
		go.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		go.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(go)
		words.append(go.text)
	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ln: int = int(st.lesson)
	var row: String = "LESSON %d OF %d · %s" % [ln, LESSONS, SHORT[ln]] if ln > 0 else "PRACTICE"
	if t._cinzel_w(row, 13) > inner - (SKIP_W + SKIP_CLEAR) * k:
		row = row.replace(" · ", "\n")   # too long beside Skip (half of an iPad mini): the name under the number; 13 pt is the least size
	var ll: Label = t._cinzel_label(row, 13, Kit.MUTED, true)
	ll.add_theme_constant_override("line_spacing", int(round(SKIP_LINES * k)))
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ll.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(ll)
	words.append(ll.text)
	var sk := Button.new()
	sk.focus_mode = Control.FOCUS_NONE
	sk.text = "Skip"
	sk.add_theme_font_override("font", t.cinzel_bold)
	sk.add_theme_font_size_override("font_size", t.fpx(16))
	var sk_h: float = SKIP_H * maxf(k, t.real_k)   # never under it in the phone's own points, on a short screen too
	Kit.button(sk, "pill_pewter", sk_h)
	t._kit_ink(sk, Kit.BONE)
	sk.custom_minimum_size = Vector2(SKIP_W * k, sk_h)
	sk.set_meta("key", "practice_skip")
	sk.pressed.connect(ask_leave)
	foot.add_child(sk)
	v.add_child(foot)
	t.pt_on = was_on
	pc.set_meta("skip", sk)
	pc.set_meta("words", "\n".join(words))
	pc.set_meta("coach", st.id)
	add_child(pc)
	card = pc
	t.btn["practice_skip"] = sk
	_place_card()
	if t.animate:
		pc.modulate.a = 0.0
		pc.create_tween().tween_property(pc, "modulate:a", 1.0, t.NOTICE_IN)


## #106, the table in the middle: the card in the middle of the screen both ways (Ben's card "Middle of screen
## (Recommended)", 2026-12-24); where it would cover a control it lights, up or down only as far as clears it ("Move it
## aside (Recommended)").
func _place_card_mid(h: float) -> void:
	var k: float = t.pt_k
	var gap: float = 6.0 * k
	var w: float = card.custom_minimum_size.x
	var x: float = (size.x - w) / 2.0
	var mid: float = (size.y - h) / 2.0
	var near: Array = lit_rects.filter(func(r): return r.position.x < x + w and r.end.x > x)   # what is over or under it
	var ys: Array = [mid]
	for r in near:
		ys.append(r.position.y - gap - h)
		ys.append(r.end.y + gap)
	var top: float = t.safe_t
	var low: float = _low_foot() - h
	var best := INF
	for y in ys:
		var fits: bool = y >= top and y <= low and not near.any(func(r): return r.position.y < y + h + gap - 0.5 and r.end.y > y - gap + 0.5)
		if fits and absf(y - mid) < absf(best - mid):
			best = y
	if best == INF:
		push_error("the lesson card %s: no place clear of what it lights" % str(steps[at].id))
		best = mid
	card.position = Vector2(x, best)
	card.size = Vector2(w, h)
	card.set_meta("place", "mid" if best == mid else "aside")


## How low a card may reach on this node: the safe bottom, or over the Menu beside the big button, which stays in use.
func _low_foot() -> float:
	var k: float = t.pt_k
	var y: float = t.lay.menu.position.y if t.lay.get("even", false) else t.size.y / k
	return t.safe_t + (y - 8.0) * k


## The card's place (the storyboard's): its own (felt, felt0, top, low or mid), else the first of felt, top, low, mid and foot
## where it is clear of every lit control.
func _place_card() -> void:
	if card == null or not is_instance_valid(card) or t.lay.is_empty() or not t.lay.has("table"):
		return
	var k: float = t.pt_k
	var off := Vector2(t.safe_l, t.safe_t)   # this node reaches the screen's edges; the table's points start inside the safe area
	var h: float = card.get_combined_minimum_size().y
	if t.lay.around:
		_place_card_mid(h)
		return
	var tbl: Rect2 = t.lay.table
	var win_top: float = t.lay.cols[0].window.position.y if t.lay.has("cols") else tbl.position.y
	var ys := {"felt": off.y + (tbl.position.y + 4.0) * k, "felt0": off.y + (tbl.position.y - 2.0) * k,
		"top": off.y + (win_top - 4.0) * k, "low": _low_foot() - h, "mid": (size.y - h) / 2.0,
		"foot": off.y + t.size.y - 8.0 * k - h}   # the last way out, on a low screen: over the bottom row, the Menu too
	var want: String = str(steps[at].get("place", "felt"))
	var pick := ""
	for p in [want, "felt", "top", "low", "mid", "foot"]:
		var y: float = ys[p]
		var clear := true
		for r in lit_rects:
			if r.position.y < y + h + 6.0 * k and r.end.y > y - 6.0 * k:
				clear = false
		if clear:
			pick = p
			break
	if pick == "":
		push_error("the lesson card %s: no place clear of what it lights" % str(steps[at].id))
		pick = want
	var y_at: float = ys[pick]
	if t.lay.land:
		y_at = minf(y_at, ys.low)   # #80: sideways the table is low on the screen: never under the safe bottom
	card.position = Vector2(off.x + CARD_SIDE_PT * k, y_at)
	card.size = Vector2(card.custom_minimum_size.x, h)
	card.set_meta("place", pick)

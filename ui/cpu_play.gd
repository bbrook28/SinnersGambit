## Stage 13b: a CPU seat's turn on screen (CPU part 2; build/main_screen/handoff_stage_12a.md section 8). It plays
## through the table screen's own handlers, the way the practice's rivals do (ui/practice.gd, _rival_tick): before the
## roll (Hubris, Glance: armed, then used by the roll), the roll, Lust's swap (armed, then its target) or settle, the
## turn's ability (armed, then its target or Confirm, so the badge, the moment, the log line and the hint all show), the
## buy, End turn. Every decision is game/cpu.gd's: each Cpu call runs with a bot whose use only notes the first move the
## rules allow (_plan), and this node turns that move into the taps the screen already has. The screen decides nothing.
##
## Pacing, on the game's own clock (TableScreen._after): BEFORE_S after the turn opens and between arming and its target
## or Confirm, AFTER_S after the roll has landed and after an ability's moment (session #36: slower than the practice's
## rivals now, and a line in the hint bar held LINE_MIN_S, _line_hold). A step waits while the table is not quiet: a moment playing (moment_busy), a card up (cards_up: the
## Menu, a seat's card ...), a person's Spark armed, a person choosing their answer to the CPU's Strike or Cut a Deal,
## or a CPU choosing its own (_answer).
## A tap skips the moment playing and nothing else (#101, Ben's card "Skip one at a time (Recommended)"): the pauses and
## the line's LINE_MIN_S always run, so mashing cannot rush a turn past the person. This node takes every tap but those on
## the holes (the Menu, the seat windows, a person's Spark button), so also the ones meant for the dimmed buttons
## (TableScreen.cpu_turn locks them too).
## Stage 13c, Spark of Rage out of turn after the roll (Cpu.play_turn's order: the roll, Lust's swap or settle, the Spark,
## the ability): a CPU Wrath Sparks another CPU's roll in this turn's "spark" step (its moment at a CPU's half length), and
## the person's roll once a turn, once it has landed and Lust's swap or settle is done (_person_turn; full length, the
## person's own turn). A person's Wrath gets the beat instead (Ben's decision before 13a, "the fixed 2 s Spark beat"):
## on a CPU's turn whose roll shows a 5 or 6 the person's Spark could take, and the person can spend Spark, the CPU holds
## BEAT_S with Go on in the bottom button's place (TableScreen.spark_beat); Go on ends it early, arming Spark ends it and
## the CPU waits (_quiet) until it is aimed or dropped. A tap elsewhere is taken and does not end it: the choice is the
## person's.
extends Control

const Rules = preload("res://game/rules.gd")
const Cpu = preload("res://game/cpu.gd")

## Session #36 (Ben's cards after 0.38.0, "The turn speed is WAY too fast ... impossible to read now"): BEFORE_S "0.6 s
## (Recommended)" (was 0.35, the practice's RIVAL_BEFORE_S, which keeps 0.35), AFTER_S "1.0 s (Recommended)" (was 0.45),
## and LINE_MIN_S "At least 2.0 s (Recommended)": "The CPU's next move waits until the line has shown 2.0 s, counted once
## the animation is over" (_line_hold). Starting values (posture B): Ben judges them on the phone; if he still cannot
## follow a turn or finish a line, they go up.
const BEFORE_S := 0.6
const AFTER_S := 1.0
const LINE_MIN_S := 2.0
## #117 (Ben's cards "Reason, but quicker (Recommended)" and "Build all four (Recommended)", after the clip): before a move
## a CPU says what it does and why (_say) for REASON_S; answering a Strike or a Cut a Deal, its card says it is choosing
## for CHOICE_S, then what it chose for CHOICE_S more (_answer). Results keep LINE_MIN_S. Its Spark says no reason (Ben's
## card "Leave it out (Recommended)").
const REASON_S := 1.0
const CHOICE_S := 0.9
const BEAT_S := 2.0      # the Spark beat (decided before 13a: "the fixed 2 s Spark beat")
## Stage 13e: a CPU's awakening card stays up this long once fully in (faded in), before the CPU taps its Continue. Above
## the brief's floor, the person's sequence over the CPU's moment speed (1.47 / 2 = 0.735 s, stage13b/frames/awaken*),
## and long enough to read "<SIN> AWAKENS" and the two ability names. A tap still takes it away at once (tapped).
const AWAKEN_HOLD_S := 1.2

var t                    # the table screen
var bot: Dictionary      # the CPU, game/cpu.gd's defaults
var turn_id := -1        # s.turn_count of the turn being played
var phase := ""          # the next step: open, roll, landed, swap, swap_target, spark, beat, ability, grasp_key, aim, wait_choice, buy, pass, pay, paid
var due := false       # the step's beat has passed
var wait := 0.0          # the step's beat, not started yet: it starts once the table is still (_next, _still)
var step_sec := 0.0      # the beat of the step waited for (0: none, or the step was reached at once)
var wait_id := 0         # the beat now running (an interrupted one is dropped)
var plan := []           # the move about to be made: [key, args]
var steps := 0           # moves made (the tests read it)
var turns := 0           # CPU turns played to their end
var taps := 0            # taps this node took
var beat_id := 0         # the beat now (its timer ends only its own beat)
var beat_done := false   # the beat's BEAT_S has passed, or Go on was tapped
var beats := 0           # beats held (the tests read it)
var sparked_turn := -1   # s.turn_count of the person's turn a CPU Wrath has decided its Spark on (_person_turn)
var cpu_sparks := 0      # Sparks of Rage fired by a CPU Wrath out of turn (the tests read it)
var awaken_turn := -1    # s.turn_count of the CPU turn whose awakening card's hold has started (_awaken_hold)
var awaken_held := false # that hold has run: the CPU may tap the card's Continue (_quiet)
var line_seen := ""      # the hint line (TableScreen.flash_line) whose LINE_MIN_S has started (_line_hold)
var line_id := 0         # the line hold now running (a replaced line's timer ends nothing)
var said := ""           # the reason line last said (_say): held REASON_S, not LINE_MIN_S
var said_buy := -1       # s.turn_count of the turn whose buy was announced
var answer_step := 0     # a CPU's answer to a Strike or a Cut a Deal: 0 none, 1 choosing, 2 chosen (_answer)
var answer_id := 0       # the answer's timer now running (a dropped one ends nothing)
var answer_due := false  # its CHOICE_S has passed
var line_ok := true      # no line, or the line has shown LINE_MIN_S: the CPU may take its next step (_quiet)


func _init(table) -> void:
	t = table
	name = "CpuPlay"
	mouse_filter = Control.MOUSE_FILTER_STOP
	bot = Cpu.bot()


## A new match on the table (TableScreen.new_match): nothing noted on the last one's turns may stand, since turn numbers
## start again from 0 and this node outlives a match. The ids go up, so a timer still running ends nothing. (steps, turns,
## taps, beats and cpu_sparks only count, for the tests.)
func reset() -> void:
	turn_id = -1
	phase = ""
	due = false
	wait = 0.0
	step_sec = 0.0
	wait_id += 1
	plan = []
	beat_id += 1
	beat_done = false
	sparked_turn = -1
	awaken_turn = -1
	awaken_held = false
	line_seen = ""
	line_id += 1
	line_ok = true
	said = ""
	said_buy = -1
	answer_step = 0
	answer_id += 1
	answer_due = false


## A CPU's turn is on the table and this node plays it.
func active() -> bool:
	return t.s != null and t.cpu_turn() and t.practice == null and not (t.main_menu != null and t.main_menu.visible)


func _process(_delta: float) -> void:
	_answer()
	if not active():
		if t.spark_beat:
			_end_beat()   # the turn left the CPU (the match ended, the menu came up)
		_person_turn()
		return
	if t.s.turn_count != turn_id:
		turn_id = t.s.turn_count
		plan = []
		if t.spark_beat:
			_end_beat()
		_next("open", BEFORE_S)
	if t.spark_beat and (t.person_acting() or Rules.block(t.s, "spark", {"by": Cpu.spark_spot(t.s)[0]}) != ""):
		_end_beat()   # the person armed their Spark (the CPU waits for it: _quiet) or fired it named: the beat ends now
		_next("ability", AFTER_S)   # counted once the Spark is aimed or dropped and its moment is over (_next)
	_awaken_hold()
	_line_hold()
	_tick()


## Session #36: the line saying what just happened (flash_line, the only words in the hint bar on a CPU's turn) is held
## LINE_MIN_S on the game's own clock from the first frame it shows with no moment playing (a moment hides the strip);
## _quiet lets no step be taken before. It runs alongside the step's own beat (AFTER_S), so the next step comes at the
## later of the two. A new line starts its own hold; no line, nothing to hold. No tap skips it (#101).
func _line_hold() -> void:
	var words: String = t.flash_line
	if words == "":
		line_seen = ""
		line_ok = true
		line_id += 1
		return
	if words == line_seen:
		return
	line_ok = false   # held from the moment it is set, so a step cannot slip in before the moment ends
	if t.moment_busy():
		return
	line_seen = words
	line_id += 1
	var me := self
	var id := line_id
	t._after(REASON_S if words == said else LINE_MIN_S, func():
		if is_instance_valid(me) and me.line_id == id:
			me.line_ok = true)


## #117: a CPU hit by a Strike or a Cut a Deal, by a person or by a CPU, answers on its card: CHOICE_S choosing, CHOICE_S
## with its choice shown, then the choice counts. Its answer to a CPU was decided with the move (plan), else Cpu.choice.
## Runs on any turn, so a match continued while the card was up answers too; it waits while a card is over the table.
func _answer() -> void:
	if not t.cpu_choosing():
		if answer_step > 0:
			answer_step = 0
			answer_id += 1
			t.cpu_pick = ""
		return
	if t.view != "turn" or t.cards_up() or t.moment_busy() or (t.main_menu != null and t.main_menu.visible):
		return
	if answer_step == 0:
		t.cpu_pick = ""
		_answer_next(1)
	elif not answer_due:
		return
	elif answer_step == 1:
		var i: int = int(t.act.args.target)
		var planned: bool = t.cpu_turn() and plan.size() == 2 and plan[0] == t.act.key and plan[1].has("choice")
		t.cpu_pick = str(plan[1].choice) if planned else Cpu.choice(t.s, i, t.act.key, bot)
		_answer_next(2)
		t._refresh()
	else:
		var c: String = t.cpu_pick
		t.cpu_pick = ""
		answer_step = 0
		t._on_choice(c)


func _answer_next(step: int) -> void:
	answer_step = step
	answer_due = false
	answer_id += 1
	var me := self
	var id := answer_id
	t._after(CHOICE_S, func():
		if is_instance_valid(me) and me.answer_id == id:
			me.answer_due = true)


## #117: what the CPU is about to do, to whom and why, in the hint bar, its target's window lit. The reasons are read from
## the numbers game/cpu.gd weighs: the leader first, the best die for a Spark, else the most gained.
func _say(key: String, a: Dictionary) -> void:
	said = _why(key, a) if key != "spark" else ""   # Ben's card "Leave it out (Recommended)": its target is lit, no words
	t.flash_line = said
	t.cpu_aim = int(a.get("target", -1))
	t._refresh()


func _why(key: String, a: Dictionary) -> String:
	var s = t.s
	var me: int = s.turn
	if key == "buy":
		return "%s buys a die, which should earn back the %d points it costs." % [t.seat_name(me), int(s.cfg.die_cost)]
	var head: String = "%s %s %s" % [t.seat_name(me), "calls" if key == "hubris" else "uses", t.Sins.ability_name(key)]
	if a.has("target"):
		var o: int = int(a.target)
		var you: bool = o == t.lone_human()
		head += " on %s" % ("you" if you else t.seat_name(o))
		var top: int = Cpu.leader(s, me)   # the strongest other player
		var ahead: bool = s.seats[me].points > s.seats[top].points   # the CPU itself leads: that player is second
		if key == "whisper":
			return head + " for the swap that gains the most."
		if o == top:
			if ahead:
				return head + (" because you’re in second place." if you else ", who is in second place.")
			return head + (" because you have the most points." if you else ", who has the most points.")
		if Rules.block(s, key, {"target": top}) != "":
			return head + " because %s can’t be picked." % ("second place" if ahead else "the leader")
		return head + (" because you’re the best target this turn." if you else ", the best target this turn.")
	match key:
		"feast": return head + " because %d points now are worth more than the die." % int(s.cfg.feast_gain)
		"superiority": return head + (" because they’re in the lead and likely to be attacked." if Cpu.leader(s, -1) == me else " in case someone attacks.")
		"hubris": return head + " because the odds of beating %d are good." % Rules.hubris_target(s)
		"glance":
			var pick: Array = Rules.glance_pick(s, me)   # the die the rules will copy, so the line and the roll agree
			if pick.is_empty():
				return head + "."
			if s.seats[me].purgatory:
				return head + " to copy a low die and get out of Purgatory."
			var shown: int = s.seats[pick[0]].last_roll[pick[1]]
			var face: int = Rules.glance_face(s, me, shown)
			return head + " to\u00A0copy\u00A0a\u00A0%d%s." % [shown, "\u00A0as\u00A0a\u00A0%d" % face if face != shown else ""]
		"grasp": return head + " to copy %s, which is worth the most right now." % t.Sins.ability_name(str(a.key))   # Feast or Slow Drip: no target
	return head + "."


## Stage 13e: the CPU's awakening card is held AWAKEN_HOLD_S from the first frame it is fully in (its fade-in done), once
## a turn, on the game's own clock; _quiet taps it only after. Watched every frame here (not in _quiet, which runs only
## once a step is due), so the hold starts when the card comes up.
func _awaken_hold() -> void:
	if t.awaken_state != "card" or awaken_turn == t.s.turn_count:
		return
	var c = t.awaken_card
	if c == null or not is_instance_valid(c) or c.modulate.a < 0.999:
		return
	awaken_turn = t.s.turn_count
	awaken_held = false
	var me := self
	var id: int = awaken_turn
	t._after(AWAKEN_HOLD_S, func():
		if is_instance_valid(me) and me.awaken_turn == id:
			me.awaken_held = true)


## The table is quiet enough for the CPU's next step. On a CPU's turn the awakening's card is tapped away for it (as
## the practice does for its rivals).
func _quiet() -> bool:
	if t.view != "turn" or t.cards_up():
		return false
	if t._awaken_on():
		# Stage 13e: the sequence plays out (a step is never due while it plays: moment_busy); the card is tapped away once
		# held AWAKEN_HOLD_S (_awaken_hold; a person's tap takes it away sooner: tapped), at once with the motion off
		# (still, headless: the card shows at once and nobody watches)
		if t.awaken_state == "play" or (t.awaken_state == "card" and (not t.animate or (awaken_turn == t.s.turn_count and awaken_held))):
			# Stage 13e trim 1: the step is due, so its beat (the open step's BEFORE_S) has run, under the card. The card
			# leaving is a moment (moment_busy), which would make _tick start that beat again once it has gone: 0.35 s more
			# of nothing before the roll. The beat is spent, so the step is taken as soon as the table is quiet.
			step_sec = 0.0
			t._on_awaken_tap()
		return false
	if not t.act.is_empty() and int(t.act.by) != t.s.turn:
		return false   # a person's Spark of Rage armed out of turn: the CPU waits for it
	if not line_ok:
		return false   # session #36: the last line has not shown LINE_MIN_S yet (_line_hold)
	return not t.moment_busy()


func _tick() -> void:
	if step_sec > 0.0 and not _still():
		if wait <= 0.0:
			wait = step_sec   # interrupted (a moment, a card, a person's Spark armed): the beat starts again once still
			due = false
			wait_id += 1
		return
	if wait > 0.0:
		var me := self
		var id := wait_id
		t._after(wait, func():
			if is_instance_valid(me) and me.wait_id == id:
				me.due = true)
		wait = 0.0
		return
	if not due or not _quiet():
		return
	step_sec = 0.0   # the step is taken now: a step it reaches at once has no beat to wait again
	var s = t.s
	var seat: int = s.turn
	match phase:
		"open":
			plan = _plan(func(b): Cpu.before_roll(s, b))
			if not plan.is_empty():
				steps += 1
				t._on_ability(plan[0], seat)   # Hubris or Glance armed; the roll uses it
				_say(plan[0], plan[1])
			_next("roll", BEFORE_S if not plan.is_empty() else 0.0)
		"roll":
			steps += 1
			t._on_roll()
			phase = "landed"   # runs once the dice have landed (TableScreen.holding: moment_busy)
		"landed":
			_next("swap", AFTER_S)
		"swap":
			if s.phase == Rules.SWAP:
				plan = _plan(func(b): Cpu.whisper(s, b))
				steps += 1
				if plan.is_empty():
					t._on_settle()
					_next("spark", AFTER_S)
				else:
					t._on_ability("whisper", seat)
					_say("whisper", plan[1])
					_next("swap_target", BEFORE_S)
			else:
				phase = "spark"
				_tick()
		"swap_target":
			steps += 1
			t._clear_flash()   # the reason and its light end with the move, as in "aim"
			t._on_target(int(plan[1].target))
			_next("spark", AFTER_S)
		"spark":
			if s.phase == Rules.OVER:
				return
			var w: int = Cpu.spark_spot(s)[0]
			if w >= 0 and s.seats[w].cpu:
				if _cpu_spark():
					_next("ability", AFTER_S)
					return
			elif w >= 0 and _beat_due(w):
				beats += 1
				beat_id += 1
				beat_done = false
				t.spark_beat = true
				t._refresh()
				phase = "beat"
				due = true
				var me := self
				var id := beat_id
				t._after(BEAT_S, func():
					if is_instance_valid(me) and me.beat_id == id:
						me.beat_done = true)
				return
			phase = "ability"
			_tick()
		"beat":
			# ends on its timer or Go on; a Spark the person fired at once (named) has used it, so there is nothing to wait for
			if beat_done or Rules.block(s, "spark", {"by": Cpu.spark_spot(s)[0]}) != "":
				_end_beat()
				_next("ability", AFTER_S)
		"ability":
			if s.phase == Rules.OVER:
				return
			plan = _plan(func(b): Cpu.gambit(s, b))
			if plan.is_empty():
				phase = "buy"
				_tick()
				return
			var key: String = plan[0]
			var a: Dictionary = plan[1]
			steps += 1
			t._on_ability(key, seat)
			_say(key, a)
			if key == "grasp" and not t.act.get("args", {}).has("key"):
				_next("grasp_key", BEFORE_S)
			else:
				_next("aim", BEFORE_S)
		"grasp_key":
			steps += 1
			t._on_grasp_key(str(plan[1].key))
			_next("aim", BEFORE_S)
		"aim":
			steps += 1
			t._clear_flash()   # the reason has been read: a person asked to answer sees what was done (the card's hint)
			var a: Dictionary = plan[1]
			if t.act.is_empty():
				pass   # used already (a Grasp copy taken with its key)
			elif a.has("target"):
				t._on_target(int(a.target))
			else:
				t._on_confirm()
			if not t.act.is_empty():
				phase = "wait_choice"   # a person or a CPU (_answer) is choosing the answer to the CPU's Strike or Cut a Deal
				due = true
			else:
				_next("buy", AFTER_S)
		"wait_choice":
			if t.act.is_empty():
				_next("buy", AFTER_S)
		"buy":
			if Cpu.wants_buy(s, bot):
				if said_buy != s.turn_count:
					said_buy = s.turn_count
					_say("buy", {})
					_next("buy", BEFORE_S)
					return
				steps += 1
				t._on_buy()
				_next("pass", AFTER_S)
			else:
				phase = "pass"
				_tick()
		"pass":
			if Rules.owes(s):
				_next("pay", CHOICE_S)   # a fall in Danse Macabre: asked, then its pick lit, then paid, then the turn ends
				return
			steps += 1
			turns += 1
			phase = ""
			t._on_pass()
		"pay":
			t.cpu_pick = Cpu.toll(s)
			t._refresh()
			_next("paid", CHOICE_S)
		"paid":
			steps += 1
			var how: String = t.cpu_pick
			t.cpu_pick = ""
			t._on_toll(how)
			_next("pass", AFTER_S)


## A CPU Wrath's Spark of Rage out of turn on the turn player's roll, if game/cpu.gd would fire it now: fired through
## the screen as the person's named Spark is (_on_spark_named), so its badge, moment, log line and hint all show.
func _cpu_spark() -> bool:
	var sp: Array = _plan(func(b): Cpu.spark_out_of_turn(t.s, b))
	if sp.is_empty():
		return false
	steps += 1
	cpu_sparks += 1
	t._on_ability("spark", int(sp[1].by), {"target": int(sp[1].target), "index": int(sp[1].index)})
	t._step()
	return true


## The beat is due: the person's Wrath (w) can spend Spark now and the turn player's roll has the die it would take.
func _beat_due(w: int) -> bool:
	var s = t.s
	if s.seats[w].cpu or Rules.block(s, "spark", {"by": w}) != "":
		return false
	var j: int = t._spark_die(s.turn)
	return j >= 0 and Rules.block(s, "spark", {"by": w, "target": s.turn, "index": j}) == ""


func _end_beat() -> void:
	beat_done = true
	beat_id += 1
	if t.spark_beat:
		t.spark_beat = false
		t._refresh()


## Stage 13d: a match continued on a CPU's turn (TableScreen.continue_match): the turn goes on from the step its state
## shows, with no step made twice. Not rolled: from the start. Lust's swap open: the swap. Rolled: the Spark step (so the
## Spark beat comes again if the person can still Spark: a beat or an armed Spark is the person's open choice, and a 2 s
## beat gives it back without making it for them; the armed Spark is a half-made tap and is not kept), then the ability,
## the buy and End turn; once the CPU has used its ability after the roll (Hubris, Glance and Whisper come before the
## Spark step) from the buy, once it has bought from End turn. A person's answer to the CPU's Strike or Cut a Deal still
## owed: its choice card is up again (from the saved act) and the CPU waits for it, as before the save. Anything else
## armed (the CPU's own move half made) is dropped and its step makes it again.
const BEFORE_SPARK := ["hubris", "glance", "whisper"]
func resume() -> void:
	var s = t.s
	turn_id = s.turn_count
	plan = []
	_end_beat()
	if t.person_choosing():
		phase = "wait_choice"
		due = true
		step_sec = 0.0
		wait = 0.0
		return
	if not t.act.is_empty():
		t.act = {}
		t._refresh()
	var p = s.seats[s.turn]
	if s.phase == Rules.FATE:
		_next("open", BEFORE_S)
	elif s.phase == Rules.SWAP:
		_next("swap", BEFORE_S)
	elif p.bought > 0:
		_next("pass", BEFORE_S)
	elif p.used.keys().any(func(k): return not BEFORE_SPARK.has(k)):
		_next("buy", BEFORE_S)
	else:
		_next("spark", BEFORE_S)


## Go on, tapped in the beat: the CPU goes on now.
func go_on() -> void:
	if phase == "beat" and t.spark_beat:
		beat_done = true


## On a person's turn, a CPU Wrath decides its Spark of Rage once (Cpu.play_turn's order): after the person's roll has
## landed (no moment playing) and Lust's swap or settle is done (the GAMBIT phase), with the table quiet (no card up,
## nothing armed). Fired at once when quiet, so a quick End turn cannot dodge it; its moment is a hit on a person (full
## length). The rules' cap holds it (Cpu.capped in spark_out_of_turn).
func _person_turn() -> void:
	var s = t.s
	if s == null or t.practice != null or (t.main_menu != null and t.main_menu.visible) or t.cpu_turn():
		return
	if s.turn_count == sparked_turn or s.phase != Rules.GAMBIT or t.view != "turn" or t.cards_up():
		return
	if not t.act.is_empty() or t.moment_busy() or t.moment_playing():
		return
	var w: int = Cpu.spark_spot(s)[0]
	if w < 0 or not s.seats[w].cpu:
		return
	sparked_turn = s.turn_count
	_cpu_spark()


## The next step after sec on the game's clock. Stage 13d: the sec starts once the
## table is still (_still: no moment playing, no card up, no person's Spark armed), so AFTER_S is "after an ability's
## moment" as the header says, and a moment, a card or a person's armed Spark that comes up while it runs starts it
## again once the table is still (_tick). Started at once and never restarted, it ran out inside a full-length moment
## (which hides the hint strip), and the next step cleared the move's line on the first frame the strip was back: a
## person's Spark out of turn, "You rerolled Player 1's 6: ...", was never on screen (build/main_screen/stage13d/
## bs_frames, hints.txt).
func _next(p: String, sec: float) -> void:
	phase = p
	wait_id += 1
	step_sec = maxf(sec, 0.0)
	wait = step_sec
	due = step_sec <= 0.0


## The table is still: what _quiet waits for, without its side effect (the awakening's card is not waited on here: the
## step's beat runs under it, as before, and _quiet taps it away when the step is due).
func _still() -> bool:
	if t.view != "turn" or t.cards_up() or t.moment_busy():
		return false
	return t.act.is_empty() or int(t.act.by) == t.s.turn


## What game/cpu.gd would do now, without doing it: f runs a Cpu decision with a bot whose use notes the first move the
## rules allow ([key, args]) and makes none, so the screen makes it. A move the rules refuse is refused to the bot too
## (it then weighs its next option, as with the real rules); the moves after the first are ones the rules would refuse
## once the first was made (one ability a turn), so they are not noted.
func _plan(f: Callable) -> Array:
	var got := []
	var b := Cpu.bot({"use": func(s, key: String, a: Dictionary) -> Dictionary:
		if not got.is_empty() or Rules.block(s, key, a) != "":
			return {}
		for k in Rules.NEEDS[key]:
			if not a.has(k):
				return {}
		got.append(key)
		got.append(a.duplicate())
		return {"ok": true, "key": key}})
	f.call(b)
	return got


# ---- taps

## Where this node takes taps while a CPU plays: everywhere but the Menu, the seat windows and a person's Spark
## button; nowhere while a person must answer the CPU's Strike or Cut a Deal or has their Spark armed, or when no CPU
## is playing.
func _has_point(p: Vector2) -> bool:
	if not active() or (phase == "wait_choice" and not t.cpu_choosing()) or t.person_acting():
		return false   # a person answering the CPU or aiming their Spark: their taps go to the table
	var b: Dictionary = t.btn
	var keys := ["menu", "spark_out", "go_on"]
	for i in t.s.seats.size():
		keys.append("sin%d" % i)
	for k in keys:
		if b.has(k) and is_instance_valid(b[k]) and b[k].is_visible_in_tree():
			var r: Rect2 = b[k].get_global_rect()
			r.position -= get_global_rect().position
			if r.has_point(p):
				return false
	return true


func _gui_input(ev: InputEvent) -> void:
	var press: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed)
	if not press:
		return
	accept_event()
	tapped()


## A tap while a CPU plays: the moment playing is skipped, or the CPU's awakening card is taken away. In a pause it does
## nothing (#101: one tap used to drop every pause of the rest of the turn). The Spark beat ends only on its timer, Go on
## or the person's Spark (the choice is the person's).
func tapped() -> void:
	taps += 1
	if t.awaken_state == "card":
		t._on_awaken_tap()
	elif t.moment_busy():
		t.skip_moments()

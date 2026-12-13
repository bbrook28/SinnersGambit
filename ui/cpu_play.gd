## Stage 13b: a CPU seat's turn on screen (CPU part 2; build/main_screen/handoff_stage_12a.md section 8). It plays
## through the table screen's own handlers, the way the practice's rivals do (ui/practice.gd, _rival_tick): before the
## roll (Hubris, Glance: armed, then used by the roll), the roll, Lust's swap (armed, then its target) or settle, the
## turn's ability (armed, then its target or Confirm, so the badge, the moment, the log line and the hint all show), the
## buy, End turn. Every decision is game/cpu.gd's: each Cpu call runs with a bot whose use only notes the first move the
## rules allow (_plan), and this node turns that move into the taps the screen already has. The screen decides nothing.
##
## Pacing, on the game's own clock (TableScreen._after): BEFORE_S after the turn opens and between arming and its target
## or Confirm, AFTER_S after the roll has landed and after an ability's moment, as the practice's rivals (about 1.5 s
## for a plain turn). A step waits while the table is not quiet: a moment playing (moment_busy), a card up (cards_up: the
## Menu, a seat's card ...), a person's Spark armed, a person choosing their answer to the CPU's Strike or Cut a Deal.
## A tap anywhere but the holes (the Menu, the seat windows, a person's Spark button) speeds the turn up and skips a
## moment playing; this node also takes the taps meant for the dimmed buttons (TableScreen.cpu_turn locks them too).
## No CPU Wrath Sparks out of turn here (Stage 13c).
extends Control

const Rules = preload("res://game/rules.gd")
const Cpu = preload("res://game/cpu.gd")

const BEFORE_S := 0.35   # as the practice's RIVAL_BEFORE_S
const AFTER_S := 0.45    # as the practice's RIVAL_AFTER_S

var t                    # the table screen
var bot: Dictionary      # the CPU, game/cpu.gd's defaults
var turn_id := -1        # s.turn_count of the turn being played
var phase := ""          # the next step: open, roll, landed, swap, swap_target, ability, grasp_key, aim, wait_choice, buy, pass
var due := false       # the step's beat has passed
var fast := false        # tapped: no beats for the rest of the turn
var plan := []           # the move about to be made: [key, args]
var steps := 0           # moves made (the tests read it)
var turns := 0           # CPU turns played to their end
var taps := 0            # taps taken to speed up


func _init(table) -> void:
	t = table
	name = "CpuPlay"
	mouse_filter = Control.MOUSE_FILTER_STOP
	bot = Cpu.bot()


## A CPU's turn is on the table and this node plays it.
func active() -> bool:
	return t.s != null and t.cpu_turn() and t.practice == null and not (t.main_menu != null and t.main_menu.visible)


func _process(_delta: float) -> void:
	if not active():
		return
	if t.s.turn_count != turn_id:
		turn_id = t.s.turn_count
		fast = false
		plan = []
		_next("open", BEFORE_S)
	_tick()


## The table is quiet enough for the CPU's next step. On a CPU's turn the awakening's card is tapped away for it (as
## the practice does for its rivals).
func _quiet() -> bool:
	if t.view != "turn" or t.cards_up():
		return false
	if t._awaken_on():
		if t.awaken_state == "card" or t.awaken_state == "play":
			t._on_awaken_tap()
		return false
	if not t.act.is_empty() and int(t.act.by) != t.s.turn:
		return false   # a person's Spark of Rage armed out of turn: the CPU waits for it
	return not t.moment_busy()


func _tick() -> void:
	if not due or not _quiet():
		return
	var s = t.s
	var seat: int = s.turn
	match phase:
		"open":
			plan = _plan(func(b): Cpu.before_roll(s, b))
			if not plan.is_empty():
				steps += 1
				t._on_ability(plan[0], seat)   # Hubris or Glance armed; the roll uses it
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
					_next("ability", AFTER_S)
				else:
					t._on_ability("whisper", seat)
					_next("swap_target", BEFORE_S)
			else:
				phase = "ability"
				_tick()
		"swap_target":
			steps += 1
			t._on_target(int(plan[1].target))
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
			var preset := {}
			if (key == "strike" or key == "deal") and s.seats[int(a.target)].cpu:
				preset["choice"] = a.choice   # a CPU target's answer, decided with the move (Cpu.choice)
			steps += 1
			t._on_ability(key, seat, preset)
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
			var a: Dictionary = plan[1]
			if t.act.is_empty():
				pass   # used already (a Grasp copy taken with its key)
			elif a.has("target"):
				t._on_target(int(a.target))
			else:
				t._on_confirm()
			if not t.act.is_empty():
				phase = "wait_choice"   # a person is choosing their answer to the CPU's Strike or Cut a Deal
				due = true
			else:
				_next("buy", AFTER_S)
		"wait_choice":
			if t.act.is_empty():
				_next("buy", AFTER_S if not fast else 0.0)
		"buy":
			if Cpu.wants_buy(s, bot):
				steps += 1
				t._on_buy()
				_next("pass", AFTER_S)
			else:
				phase = "pass"
				_tick()
		"pass":
			steps += 1
			turns += 1
			phase = ""
			t._on_pass()


## The next step after sec on the game's clock; at once when tapped to speed up.
func _next(p: String, sec: float) -> void:
	phase = p
	if fast or sec <= 0.0:
		due = true
		return
	due = false
	var me := self
	var id := turn_id
	t._after(sec, func():
		if is_instance_valid(me) and me.turn_id == id and me.phase == p:
			me.due = true)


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
	if not active() or phase == "wait_choice" or t.person_acting():
		return false   # a person answering the CPU or aiming their Spark: their taps go to the table
	var b: Dictionary = t.btn
	var keys := ["menu", "spark_out"]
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


## A tap while a CPU plays: the moment playing is skipped and the rest of the turn has no beats.
func tapped() -> void:
	taps += 1
	if t.moment_busy():
		t.skip_moments()
	fast = true
	due = true

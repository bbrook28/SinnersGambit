## A player passes the leader in Danse Macabre, from 700 on: the old leader's portrait dies and their roses fall, the new
## leader's portrait comes back to color and gets the roses and the crown, a title names them, then the red bar changes.
## Ben's cards: "A player passes the leader: the old leader's portrait dies, the new leader's comes back to color and gets
## the rose, with a title naming them." (2026-12-26); the trial clip "Right as it is (Recommended)" (2026-12-27); "Build
## overtaking (Recommended)" (2026-12-29).
## It plays where the look would change with a plain fade (_look_change), once the count or the hit has ended, when one
## player leads alone who was not shown leading and has passed the old leader on points (_over_passed). A tie made or broken
## by one of its two keeps the plain fade; so do a leader sent to Purgatory, one who is out again and leads again, and one
## who drops behind by paying for something (Ben's card "Plain fade (Recommended)", 2026-12-30).
## Until it plays, the crown and the red bar go on showing the old leader (final_look.gd _leader, _bar_waits).
## Reaching 1000 with nobody else on it has a short moment here too (_reach_start): the name over REACHES 1000, about 2
## seconds, no Master and no decay; then the red bar and the message bar change. A player who takes the lead with it gets one
## moment, the passing, with REACHES 1000 for its second line (Ben's cards, 2026-12-29).
## The page takes the new look at once, under the last frame's picture of the two portraits, which burns away by this clock.
## The numbers are the trial's own (scratch/s125/over.py; its picture was the iPhone's, 3 pixels a point; here points).
## Reduce Motion: portraits, roses, crown and words fade where they stand. A tap or a redraw ends it (_dying_end).
## Chain: ... final_look -> dying_room -> overtake; ui/table_screen.gd is the last link.
extends "res://ui/table/dying_room.gd"

# Its clock, seconds, the trial's own (there the count ran from 0.5 to 1.0, and the old leader began to die after it)
@export var OVER_FROM := 0.75      # it starts here: a plate that has just begun to count (ANIM_POINTS) is done by then
@export var OVER_LOST_AT := 1.75   # the old leader's plate loses the crown
@export var OVER_ROSES_AT := 2.4   # the new leader's roses
@export var OVER_CROWN_AT := 2.45  # their plate, with the crown
@export var OVER_WORDS_AT := 2.95  # the title comes ...
@export var OVER_BAR_AT := 4.45    # ... and goes, and the red bar's words change
@export var OVER_END := 5.0
const OVER_SWAP := 0.5             # words giving way to others: out, then in
const OVER_STILL := Vector2(1.3, 1.8)   # Reduce Motion: the portraits fade from, to
const OVER_WORDS := "TAKES THE LEAD"
const REACH_WORDS := "REACHES %d"
# Reaching 1000: its own clock, the trial clip's
@export var REACH_IN := 0.35
@export var REACH_OUT_AT := 1.5
@export var REACH_BAR_AT := 1.75   # the bars change
@export var REACH_END := 2.1
const OVER_PT := [56.67, 37.33]    # the two lines on the trial's board (361 wide), points
const OVER_ROWS := [28.67, 85.33]  # ... their middles under the board's top
const OVER_MID := 62.0             # ... and the middle of the dark behind them
const OVER_BLOCK := 102.0          # ... and the foot of it all
const OVER_NAME_W := 331.0         # ... the most a typed name takes: as wide as the second line
const OVER_WIN := 78.0             # the trial's window, points wide: petals and falling roses grow with it

var over_lead := -1                # who is taking the lead; -1 while nobody is
var over_old: Array = []           # the old leader's falling roses (two tied leaders passed: both)
var over_new: Control              # the new leader's roses
var over_step := 0                 # what has changed on the page: 1 the old leader's plate, 2 the new one's, 3 the red bar
var over_was: Array = []           # the seats passed
var over_reach := false            # taking the lead with 1000 reached
var over_bar := false              # the red bar's words change with it
var reach_seat := -1               # who is reaching 1000 in the short moment; -1 while nobody is


## Who takes the lead once the page is still; -1 for nobody.
func _over_next() -> int:
	if not animate or view != "turn" or not look_on or purg_full():
		return -1
	var want := look_wanted()
	if not want[0] or want[1].size() != 1 or look_lead.has(want[1][0]):
		return -1
	return want[1][0] if _over_passed(want[1][0]) else -1


## Has w passed an old leader on points? One who is out of Purgatory, whom w was not ahead of already, and whom w would be
## ahead of without what that player has paid themselves since (look_hits: what others took or gave).
func _over_passed(w: int) -> bool:
	for l in look_lead:
		if l >= look_pts.size() or s.seats[l].purgatory or look_pts[w] > look_pts[l]:
			continue
		if s.seats[w].points > maxi(s.seats[l].points, look_pts[l] + int(look_hits.get(l, 0))):
			return true
	return false


## The red bar's words wait: it keeps its last ones, as under a roll that is still landing.
func _bar_waits() -> bool:
	return final_shown != "" and _over_next() >= 0


func _look_change() -> void:
	var w := _over_next()
	if w < 0:
		super._look_change()
		return
	# the page makes room for the title first, so the picture of its last frame is of the page it lies on
	var gen := page_gen
	_make_room("laugh")
	if not slid:
		_over_start(w)
		return
	_drive(page, SLIDE_S, func(_t): pass).tween_callback(func():
		if gen == page_gen and _over_next() == w:
			_over_start(w))


func _over_start(w: int) -> void:
	_change_end()
	over_reach = not reach_due.is_empty() and int(reach_due.w) == w
	reach_due = {}
	var was: Array = look_lead.duplicate()
	var frames: Array = was.map(func(i): return [panels[i].window.get_meta("edge").edge, panels[i].window.get_meta("edge").width])
	var pic: bool = _take_picture()
	_look_set(look_wanted())
	_look_paint(false)   # the crowns go and come by its clock
	var last: Texture2D = change_pic.texture if pic else null
	_drop_picture()
	var moves: bool = not reduce_motion
	over_lead = w
	over_step = 0
	over_bar = Rules.final_leader(s) >= 0 or final_shown != FINAL_NAME   # under 1000 its words stay: DANSE MACABRE alone
	over_was = was
	_dying_root()
	var burn := _Passing.new()
	burn.setup(last, get_viewport_rect().size / pt_k, moves)
	var others: Array = range(s.seats.size()).filter(func(i): return i != w and not was.has(i))
	burn.places(was.map(_over_window), was.map(_over_roses), _over_window(w), (was + [w]).map(_over_plate), others.map(_over_window), pt_k)
	burn.frames(frames, pt_k)
	dying.add_child(burn)
	burn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# the old leader's roses, over the picture's own; the new one's, over the picture: the page's come at the end
	over_old = []
	for i in was:
		var r := _Falling.new()
		r.setup(_over_roses(i), _over_window(i).size.x / OVER_WIN, pt_k)
		dying.add_child(r)
		over_old.append(r)
	var home: Rect2 = _over_window(w)
	over_new = _Roses.new()
	dying.add_child(over_new)
	over_new.position = home.position * pt_k
	over_new.size = home.size * pt_k
	over_new.pivot_offset = Vector2(over_new.size.x, over_new.size.x) / 2.0   # the arch's own center
	look_roses.modulate.a = 0.0
	var petals: _Petals = null
	if moves:
		petals = _Petals.new()
		petals.scale = Vector2(pt_k, pt_k)
		petals.shed(was.map(_over_window))
		dying.add_child(petals)
	_over_title(w, burn)
	var gen := page_gen
	var update := func(T: float) -> void:
		if gen == page_gen and over_lead >= 0:
			_over_pose(OVER_FROM + T, moves, burn, petals)
	update.call(0.0)
	_drive(dying, OVER_END - OVER_FROM, update).tween_callback(func():
		if gen == page_gen:
			_dying_end()
			_make_room(""))


## The moment as it stands at t on its clock.
func _over_pose(t: float, moves: bool, burn: _Passing, petals: _Petals) -> void:
	var still: float = smoothstep(OVER_STILL.x, OVER_STILL.y, t)
	burn.pose(t, still)
	for r in over_old:
		if moves:
			r.pose(smoothstep(0.0, 1.0, (t - 1.15) / 0.7), smoothstep(0.0, 1.0, (t - 1.15) / 0.6), maxf(0.0, (t - 1.6) / 0.75))
			r.visible = t < 2.35
		else:
			r.modulate.a = 1.0 - still
	if moves:
		petals.t = t
		var q: float = clampf((t - OVER_ROSES_AT) / 0.45, 0.0, 1.0)
		over_new.scale = Vector2.ONE * (0.55 + 0.45 * (1.0 + 2.2 * pow(q - 1.0, 3.0) + 1.2 * pow(q - 1.0, 2.0)))
		over_new.modulate.a = smoothstep(0.0, 1.0, q * 2.2)
	else:
		over_new.modulate.a = still
	# words that give way: out, changed while unseen, in
	var due := [OVER_LOST_AT, OVER_CROWN_AT, OVER_BAR_AT].filter(func(at): return t >= at + OVER_SWAP / 2.0).size()
	while over_step < due:
		over_step += 1
		_over_change(over_step)
	for i in over_was:
		panels[i].plate.modulate.a = _over_swap(t, OVER_LOST_AT)
	panels[over_lead].plate.modulate.a = _over_swap(t, OVER_CROWN_AT)
	if over_bar:
		for l in [final_label, final_beat]:
			l.modulate.a = _over_swap(t, OVER_BAR_AT)
	var up: float = smoothstep(0.0, 1.0, (t - OVER_WORDS_AT) / 0.35)
	var a: float = up * (1.0 - smoothstep(0.0, 1.0, (t - OVER_BAR_AT) / 0.35))
	burn.dim(a)
	if over_reach:
		score_bar.modulate.a = 1.0 - a
	for l in dying_words:
		l.at(l.big(1.07 - 0.07 * up if moves else 1.0), a)


## The page's own words change: 1 the plates of those passed, 2 the new leader's, 3 the red bar.
func _over_change(step: int) -> void:
	if step == 3:
		reach_hold = false
		_final_banner()
		if over_reach:
			_cross_words(s.seats[over_lead].points)
		return
	pt_on = true
	for i in over_was if step == 1 else [over_lead]:
		_plate_again(i)
	pt_on = false


func _over_swap(t: float, from: float) -> float:
	return smoothstep(0.0, 1.0, absf(clampf((t - from) / OVER_SWAP, 0.0, 1.0) - 0.5) * 2.0)


## The two lines and the dark behind them, which spares the seats and the red bar.
func _over_title(w: int, burn: _Passing) -> void:
	var off: Vector2 = moment_layer.global_position / pt_k
	var table: Rect2 = lay.table
	var at: Vector2 = _over_words(w, REACH_WORDS % int(s.cfg.win) if over_reach else OVER_WORDS)
	var sides := {}   # each seat's place to its plate's foot; two seats one over the other (the table in the middle) are one
	for c in lay.cols:
		var side := Rect2(c.column.position + off, Vector2(c.column.size.x, c.strip.position.y - c.column.position.y))
		sides[side.position.x] = side.merge(sides.get(side.position.x, side))
	var boxes: Array = sides.values()
	burn.shade(Rect2(table.position + off, table.size), boxes, (lay.round as Rect2).end.y + off.y, at.x, at.y)


## "PLAYER 2" in their own color over the second line in gold, in the board's room over the dice. A long typed name is set
## smaller until it is as wide as TAKES THE LEAD. Returns the middle of the dark behind them, points down the screen, and
## their size against the trial's.
func _over_words(w: int, second: String) -> Vector2:
	var off: Vector2 = moment_layer.global_position / pt_k
	var table: Rect2 = lay.table
	var room: float = (lay.t_dice as Rect2).position.y - WORDS_OVER_DICE
	var k: float = minf(table.size.x / 361.0, room / OVER_BLOCK)
	var top: float = table.position.y + off.y + maxf(0.0, (room - NAME_ROOM * k) / 2.0)
	dying_words = []
	var lines := [seat_name(w).to_upper(), second]
	for i in 2:
		var word := _Word.new()
		word.setup(lines[i], cinzel_bold, int(round(OVER_PT[i] * k * pt_k)))
		var wide: float = word.big(1.0).size.x / (OVER_NAME_W * k * pt_k)
		if wide > 1.0:
			word.free()
			word = _Word.new()
			word.setup(lines[i], cinzel_bold, int(OVER_PT[i] * k * pt_k / wide))
		if i == 0:
			word.color(SEAT_COLORS[w])
		word.mid = Vector2(table.get_center().x + off.x, top + float(OVER_ROWS[i]) * k) * pt_k
		dying.add_child(word)
		dying_words.append(word)
	return Vector2(top + OVER_MID * k, k)


## A player has reached 1000 with nobody else on it, and leads already or takes the lead without a title: at seconds from now,
## once the count or the escape has ended.
func _reach_start(w: int, pts: int, at: float) -> void:
	var gen := page_gen
	_drive(page, at, func(_t): pass).tween_callback(func():
		if gen != page_gen:
			return
		_make_room("laugh")
		if not slid:
			_reach_play(w, pts)
			return
		_drive(page, SLIDE_S, func(_t): pass).tween_callback(func():
			if gen == page_gen:
				_reach_play(w, pts)))


func _reach_play(w: int, pts: int) -> void:
	_change_end()
	var moves: bool = not reduce_motion
	_dying_root()
	reach_seat = w
	var shade := _Rot.new()   # with no living picture it only darkens the page under it
	shade.setup(null, get_viewport_rect().size / pt_k, _rose_hearts(), ROT_FAR, false)
	dying.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var at: Vector2 = _over_words(w, REACH_WORDS % int(s.cfg.win))
	shade.band(at.x, at.y)
	var gen := page_gen
	var update := func(t: float) -> void:
		if gen != page_gen or dying == null:
			return
		var up: float = smoothstep(0.0, 1.0, t / REACH_IN)
		var a: float = up * (1.0 - smoothstep(0.0, 1.0, (t - REACH_OUT_AT) / REACH_IN))
		shade.dim(a)
		score_bar.modulate.a = 1.0 - a
		for l in dying_words:
			l.at(l.big(1.07 - 0.07 * up if moves else 1.0), a)
		if t >= REACH_BAR_AT and reach_hold:
			reach_hold = false
			_final_banner()
			_cross_words(pts)
		for l in [final_label, final_beat]:
			l.modulate.a = _over_swap(t, REACH_OUT_AT)
	update.call(0.0)
	_drive(dying, REACH_END, update).tween_callback(func():
		if gen == page_gen:
			_dying_end()
			_make_room(""))


## It has played, was skipped, or the page is drawn again: what it had not come to yet is there at once.
func _dying_end() -> void:
	if reach_seat >= 0 or over_reach:
		reach_hold = false
		if score_bar != null and is_instance_valid(score_bar):
			score_bar.modulate.a = 1.0
	reach_seat = -1
	over_reach = false
	if over_lead < 0:
		super._dying_end()
		return
	var up: bool = page != null and is_instance_valid(page)
	for step in [1, 2]:
		if up and over_step < step:
			_over_change(step)
	for i in over_was + [over_lead]:
		if up:
			panels[i].plate.modulate.a = 1.0
	over_lead = -1
	over_was = []
	over_old = []
	over_new = null
	if final_beat != null and is_instance_valid(final_beat):
		final_beat.modulate.a = 1.0
	super._dying_end()   # the red bar, the roses, and the rest


# ---- where things are on the screen, points

func _over_window(i: int) -> Rect2:
	return _over_rect(panels[i].window)


func _over_plate(i: int) -> Rect2:
	return _over_rect(panels[i].plate)


func _over_rect(n: Control) -> Rect2:
	return Rect2(n.global_position / pt_k, n.size / pt_k)


## The picture of the roses on this seat's window.
func _over_roses(i: int) -> Rect2:
	var at := _over_window(i)
	var r := _Roses.new()
	r.size = at.size
	var d: Rect2 = r.drawn()
	r.free()
	return Rect2(at.position + d.position, d.size)


## The last frame's two portraits, with their light, burning off the page under it, and the dark behind
## the title. p: points on the screen. The rest of the page shows through from the first frame, so it goes on living.
class _Passing extends ColorRect:
	const MOST := 3    # old leaders, or seats that are neither, at a table of four
	const CODE := "shader_type canvas_item;
render_mode unshaded;
uniform sampler2D last : filter_linear, repeat_disable;         // the last frame
uniform sampler2D page : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D noise : filter_linear, repeat_disable;        // the rot's map: its red
uniform sampler2D rose : filter_linear_mipmap, repeat_disable;
uniform bool has_last = false;
uniform bool moves = true;
uniform vec2 room;                  // the screen, points
uniform vec2 map_pt;
uniform int olds = 1;
uniform vec4 was[3];                // the old leaders' windows ...
uniform vec4 was_rose[3];           // ... and roses: position, size
uniform vec4 was_edge[3];           // ... and frames' color
uniform float edge_w = 3.0;
uniform vec4 now;                   // the new leader's window ...
uniform int plate_n = 0;
uniform vec4 plates[4];             // these change on the page itself
uniform int rest = 0;
uniform vec4 others[3];             // windows that stay as they are
uniform float rose_lod = 0.0;
uniform float spread = 0.45;        // how far a leader's light reaches past the window, of its size
uniform vec3 light;
uniform float t = 0.0;
uniform float still = 0.0;
uniform float dark = 0.0;
uniform float dark_y = 0.0;
uniform float dark_h = 83.3;
uniform vec4 board;
uniform vec4 seats[4];              // ... whose places stay lit
uniform int seat_n = 0;
uniform float bar_y = 0.0;          // ... as does the top bar

float box(vec2 p, vec4 r, float round_top, float round_foot) {   // under 0 inside, points
	vec2 q = p - r.xy - r.zw * 0.5;
	float rad = q.y < 0.0 ? round_top : round_foot;
	vec2 e = abs(q) - r.zw * 0.5 + vec2(rad);
	return length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - rad;
}
float arch(vec2 p, vec4 r) { return box(p, r, r.z * 0.5, 0.0); }
float inside(float d) { return 1.0 - smoothstep(-0.5, 0.5, d); }
bool lit(vec2 p, vec4 r) { return all(lessThan(abs(p - r.xy - r.zw * 0.5), r.zw * (0.5 + spread))); }
void fragment() {
	vec2 p = UV * room;
	vec3 c = texture(page, SCREEN_UV).rgb;
	float d_old = 1e6;
	bool near = lit(p, now);
	for (int i = 0; i < olds; i++) {
		d_old = min(d_old, box(p, was[i], 0.0, 0.0));
		near = near || lit(p, was[i]);
	}
	if (has_last && near) {
		vec3 old = texture(last, UV).rgb;
		float n = (texture(noise, 1.0 - abs(mod(p / map_pt, 2.0) - 1.0)).r - 0.5) * 1.32;   // as wide a spread as the trial's
		vec3 off = abs(old - c);
		float changes = clamp(max(off.r, max(off.g, off.b)) / 0.118, 0.0, 1.0);
		for (int i = 0; i < olds; i++) {       // the picture's own roses go as the falling ones leave them: what was behind them
			vec2 q = (p - was_rose[i].xy) / was_rose[i].zw;
			if (moves && q == clamp(q, 0.0, 1.0)) {
				float far = length((p - was[i].xy - was[i].zw * 0.5) / (was[i].zw * (0.5 + spread)));
				float d = arch(p, was[i]);
				vec3 behind = c + light * pow(max(0.0, 1.0 - far), 1.6) * 0.85 * (1.0 - inside(d));   // _LeaderLight's sum
				behind = mix(behind, was_edge[i].rgb, 0.3 * inside(d - edge_w * _GLOW_OUT_) * (1.0 - inside(d)));   // _Arch's lit edge ...
				behind = mix(behind, was_edge[i].rgb, was_edge[i].a * inside(d) * (1.0 - inside(d + edge_w)));      // ... and its line
				old = mix(old, behind, smoothstep(0.0, 0.3, textureLod(rose, q, rose_lod).a) * smoothstep(1.15, 1.35, t));
			}
		}
		// the light on the wall goes with the window it is nearest to
		float m = smoothstep(0.0, 1.0, (t - mix(1.75, 2.3, smoothstep(-6.0, 6.0, d_old - box(p, now, 0.0, 0.0)))) / 0.5);
		float dead = 0.0;
		float alive = 0.0;
		for (int i = 0; i < olds; i++) {   // dying from the top down
			float a = inside(arch(p, was[i]));
			float s = (t - (1.343 + 0.587 * (p.y - was[i].y) / was[i].w + n * 0.55)) / 0.38;
			m = mix(m, smoothstep(0.0, 1.0, s), a);
			dead = max(dead, a * exp(-pow(s - 0.4, 2.0) / 0.10));
		}
		float a = inside(arch(p, now));        // coming to life from the foot up
		float s = (t - (2.008 + 0.497 * (1.0 - (p.y - now.y) / now.w) + n * 0.18)) / 0.22;
		m = mix(m, smoothstep(0.0, 1.0, s), a);
		alive = a * exp(-pow(s - 0.4, 2.0) / 0.10);
		if (!moves) { m = still; dead = 0.0; alive = 0.0; }
		for (int i = 0; i < rest; i++) { m = max(m, inside(arch(p, others[i]))); }
		for (int i = 0; i < plate_n; i++) { m = max(m, inside(box(p, plates[i], 0.0, 0.0))); }
		c = mix(old, c, m);
		c *= 1.0 - 0.6 * dead * changes;                                        // the dead edge
		c += alive * changes * vec3(120.0, 84.0, 40.0) / 255.0;                 // the living edge
	}
	if (dark > 0.0) {
		float d = max(p.y - bar_y, 0.0);
		for (int i = 0; i < seat_n; i++) { d = min(d, max(box(p, seats[i], 0.0, 0.0), 0.0)); }
		float k = max(smoothstep(0.0, 40.0, d), inside(box(p, board, 12.0, 12.0)));
		c *= 1.0 - dark * k * (0.38 + 0.54 * exp(-pow((p.y - dark_y) / dark_h, 4.0)));
	}
	COLOR = vec4(c, 1.0);
}"
	static var _sh: Shader

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _sh == null:
			_sh = Shader.new()
			_sh.code = CODE.replace("_GLOW_OUT_", str(_Arch.GLOW_OUT))
		material = ShaderMaterial.new()
		material.shader = _sh

	func setup(last: Texture2D, room_pt: Vector2, moves: bool) -> void:
		material.set_shader_parameter("has_last", last != null)
		material.set_shader_parameter("last", last)
		material.set_shader_parameter("noise", ROT_MAP)
		material.set_shader_parameter("map_pt", ROT_MAP.get_size())
		material.set_shader_parameter("rose", _Roses.PIC)
		material.set_shader_parameter("room", room_pt)
		material.set_shader_parameter("moves", moves)
		material.set_shader_parameter("spread", _LeaderLight.SPREAD)
		material.set_shader_parameter("light", Vector3(LEADER_LIGHT.r, LEADER_LIGHT.g, LEADER_LIGHT.b))

	func places(was: Array, was_rose: Array, now: Rect2, plates: Array, others: Array, k: float) -> void:
		material.set_shader_parameter("olds", was.size())
		material.set_shader_parameter("was", _fours(was, MOST))
		material.set_shader_parameter("was_rose", _fours(was_rose, MOST))
		material.set_shader_parameter("rose_lod", maxf(0.0, log(_Roses.PIC.get_width() / (was_rose[0].size.x * k)) / log(2.0)))
		material.set_shader_parameter("now", _Rot._four(now))
		material.set_shader_parameter("plate_n", plates.size())
		material.set_shader_parameter("plates", _fours(plates, MOST + 1))
		material.set_shader_parameter("rest", others.size())
		material.set_shader_parameter("others", _fours(others, MOST))

	## The old leaders' frames as they were drawn (_Arch: color, width in pixels).
	func frames(edges: Array, k: float) -> void:
		var out := PackedVector4Array()
		for e in edges:
			out.append(Vector4(e[0].r, e[0].g, e[0].b, e[0].a))
		out.resize(MOST)
		material.set_shader_parameter("was_edge", out)
		material.set_shader_parameter("edge_w", edges[0][1] / k)

	func shade(board: Rect2, seats: Array, bar_y: float, y: float, k: float) -> void:
		material.set_shader_parameter("board", _Rot._four(board))
		material.set_shader_parameter("seat_n", seats.size())
		material.set_shader_parameter("seats", _fours(seats, MOST + 1))
		material.set_shader_parameter("bar_y", bar_y)
		material.set_shader_parameter("dark_y", y)
		material.set_shader_parameter("dark_h", 83.3 * k)

	static func _fours(rects: Array, most: int) -> PackedVector4Array:
		var out := PackedVector4Array()
		for r in rects:
			out.append(_Rot._four(r))
		if out.size() > most:
			push_error("overtaking: %d places, the shader holds %d" % [out.size(), most])
		out.resize(most)
		return out

	func pose(t: float, still: float) -> void:
		material.set_shader_parameter("t", t)
		material.set_shader_parameter("still", still)

	func dim(a: float) -> void:
		material.set_shader_parameter("dark", a)


## The old leader's roses: they sink, go gray, and break up. at: their picture's place on the screen, points.
class _Falling extends Control:
	const CODE := "shader_type canvas_item;
render_mode unshaded;
uniform sampler2D noise : filter_linear, repeat_disable;
uniform vec2 map_pt;
uniform vec4 at;
uniform float dead = 0.0;
uniform float cut = 0.0;
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, dot(COLOR.rgb, vec3(0.35, 0.5, 0.15)) * vec3(0.62, 0.52, 0.50), dead);
	vec2 p = at.xy + UV * at.zw;
	float n = (texture(noise, 1.0 - abs(mod(p / map_pt, 2.0) - 1.0)).r - 0.5) * 1.32;
	if (cut > 0.0) { COLOR.a *= smoothstep(0.0, 1.0, (n + 0.55 - cut * 1.15) / 0.12); }
}"
	static var _sh: Shader
	var _home := Vector2.ZERO
	var _drop := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if _sh == null:
			_sh = Shader.new()
			_sh.code = CODE
		material = ShaderMaterial.new()
		material.shader = _sh
		material.set_shader_parameter("noise", ROT_MAP)
		material.set_shader_parameter("map_pt", ROT_MAP.get_size())

	func setup(at: Rect2, k: float, pt: float) -> void:
		material.set_shader_parameter("at", _Rot._four(at))
		_home = at.position * pt
		_drop = 16.0 / 3.0 * k * pt
		position = _home
		size = at.size * pt

	func pose(droop: float, dead: float, cut: float) -> void:
		position = _home + Vector2(0.0, _drop * droop)
		scale = Vector2(1.0, 1.0 - 0.05 * droop)
		material.set_shader_parameter("dead", dead)
		material.set_shader_parameter("cut", cut)

	func _draw() -> void:
		draw_texture_rect(_Roses.PIC, Rect2(Vector2.ZERO, size), false)


## Petals off the old leader's roses.
class _Petals extends _Motes:
	const EACH := 24

	func shed(windows: Array) -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 5
		for w: Rect2 in windows:
			var k: float = w.size.x / OVER_WIN
			for i in EACH:
				var ap: Vector3 = SoftLight.apart(i, EACH, 0.5, Vector3(r.randf(), r.randf(), r.randf()))
				_petals.append({"p": Vector2(w.get_center().x, w.position.y) + Vector2(lerpf(-28.33, 28.33, ap.x), lerpf(-4.67, 22.67, ap.y)) * k, "from": 1.25 + 0.95 * ap.z,
					"r": r.randf_range(2.33, 4.0) * k, "ph": r.randf_range(0.0, 6.3), "spin": r.randf_range(-2.6, 2.6), "sway": r.randf_range(4.67, 13.33) * k,
					"fall": r.randf_range(46.67, 100.0) * k, "life": r.randf_range(1.0, 1.6)})

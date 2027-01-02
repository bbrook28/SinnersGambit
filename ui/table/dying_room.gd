## Danse Macabre starts, at 700: once the Master has laughed and left: DANSE MACABRE stands large over the living room and flies into the
## top bar, then the room dies. Ben, 2026-12-29: "It should animate exactly like the trial clip, just with the player name
## and score showing when it says Danse macabre" (the clip: 2026-12-26, "Laugh, then decay (Recommended)"), then: "I think
## the Danse macabre title should come first and then the decay", the decay "After it lands (Recommended)".
## The numbers here are the trial's own (its picture was the iPhone's, 3 pixels a point; here they are points):
## - the name (_name_start), over the page as it is: the screen darkens under the two large words and the leader's name and
##   score (Ben's card "Line under title (Recommended)", 2026-12-29), then lights up as the red bar comes in over the
##   round's sign and the two words fly to their place in it;
## - the rot (_rot_start): the page takes the final round's look at once, under a picture of its last living frame; the
##   picture rots away from the board's roses outward, in the trial's own pattern (assets/art/look/rot_map.png,
##   tools/rot_map.py), with a dark edge, falling petals and rising dust. The leader's window does not rot, and goes on
##   moving; its roses come in as the rot passes it. The message bar's old words go out and its new ones come in.
## The rot alone plays for each other player who is handed the phone, on their first turn in it, once its card has gone
## (_open_dies; Ben's card "Their card, then decay (Recommended)", 2026-12-29).
## Reduce Motion: the words fade in and out where they stand, then the living picture fades; no rot, petals, dust or flight.
## A tap ends it, as every moment. A redraw of the page ends it too (_dying_end): the finished look, never half of it.
## Chain: ... page_change -> final_look -> dying_room -> overtake; ui/table_screen.gd is the last link.
extends "res://ui/table/final_look.gd"

const ROT_MAP := preload("res://assets/art/look/rot_map.png")
const ROT_SPAN := 0.8              # the map's red, black to white, in seconds (tools/rot_map.py RED_SPAN)
const ROSE_HEART := Vector2(0.5165, 0.54)   # where the rot starts in the left pair of roses' picture; the right one mirrors it
const ROSE_WIDE := 66.66         # how wide a pair was on the trial's board, points: petals and withering grow with the roses
const ROT_FAR := 609.8             # the farthest spot from a rose on the trial's screen, points: the last to turn on any screen
# The name's clock, seconds, from the moment the Master has gone (CROSS_GONE_S after his fade); its lengths are the trial's
@export var NAME_AT := 0.1         # the two words come in ...
@export var NAME_FLY_AT := 1.6     # ... stand, and fly to the bar from here
@export var NAME_LAND_AT := 2.3
@export var NAME_STILL_END := 2.2  # Reduce Motion: they have faded where they stood
# The rot's clock, the trial's own: the first spot turns at 0.62, the last by about 4.05
@export var ROT_FROM := 0.45       # the roses start to wither here, from nothing
@export var ROT_END := 4.5         # the last petals and specks fade out from ROT_THIN on
@export var ROT_THIN := 3.9
@export var STILL_FADE_S := 0.5    # Reduce Motion's
const NAME_PT := 65.33             # the large words, points, on the trial's board (361 wide); each board has its own share
const NAME_ROWS := [29.0, 100.67]  # the middles of DANSE and MACABRE, points under the board's top there
const NAME_LINE := 131.0           # ... and the top of the leader's name and score
const NAME_BLOCK := 158.0          # ... and the foot of it all
const NAME_ROOM := 181.0           # the room over the dice there

var dying: Control                 # all of it, over the page (its CanvasLayer: page_change.gd's); null while none plays
var dying_words: Array = []        # the two large words
var dying_bar := false             # the red bar stood before the name came: the name leaves it, and comes back to it
var dying_line: Label              # the leader's name and score


## The Master has gone (_cross_start): the name, then the rot.
func _cross_dies(w: int, pts: int) -> void:
	cross_hold = false   # the red bar may come; the look waits for the moment's end or the rot (_look_can)
	_change_end()
	if animate and not skipping and final_box != null and is_instance_valid(final_box):
		_name_start(w, pts)
	else:
		_rot_start(w, pts)


## A person's first turn in it has opened: the room dies if this page still shows it alive (final_look.gd, _room_lives).
func _open_dies() -> void:
	if dying == null and look_wanted()[0] and not look_on:
		_change_end()
		var lead: Array = Rules.danse_leaders(s)
		_rot_start(lead[-1] if not lead.is_empty() else -1, -1)


## The start of Danse Macabre has played to its end. If it came before the roll, this turn's card follows (_awaken_on).
func _cross_over() -> void:
	cross_run = false
	if _awaken_on():
		_refresh()


func _dying_root() -> void:
	dying = Control.new()
	dying.name = "dying_room"
	dying.mouse_filter = Control.MOUSE_FILTER_IGNORE
	change_layer.add_child(dying)
	dying.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _name_start(w: int, pts: int) -> void:
	var moves: bool = not reduce_motion
	_dying_root()
	var off: Vector2 = moment_layer.global_position / pt_k   # the layout's zero on the screen, points
	var shade := _Rot.new()   # with no living picture it only darkens the page under it
	shade.setup(null, get_viewport_rect().size / pt_k, _rose_hearts(), ROT_FAR, false)
	dying.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# the words: as large on this board as on the trial's, in the room between its top and the dice
	var table: Rect2 = lay.table
	var room: float = (lay.t_dice as Rect2).position.y - WORDS_OVER_DICE
	var k: float = minf(table.size.x / 361.0, room / NAME_BLOCK)
	var top: float = table.position.y + off.y + maxf(0.0, (room - NAME_ROOM * k) / 2.0)
	var mid: float = table.position.x + off.x + table.size.x / 2.0
	shade.band((top + (NAME_ROWS[0] + NAME_ROWS[1]) / 2.0 * k), k)
	dying_words = []
	var names: PackedStringArray = FINAL_NAME.split(" ")
	for i in names.size():
		var word := _Word.new()
		word.setup(names[i], cinzel_bold, int(round(NAME_PT * k * pt_k)))
		word.mid = Vector2(mid, top + float(NAME_ROWS[i]) * k) * pt_k
		dying.add_child(word)
		dying_words.append(word)
	dying_line = _cross_line(cross_words(w, pts), 20.0 * clampf(k, 0.8, 1.3), Rect2(table.position.x + off.x + 16.0, top + NAME_LINE * k, table.size.x - 32.0, 27.0 * k), table.position.y + off.y + room)
	dying_bar = final_box.visible
	if not dying_bar:
		_final_banner()
	_name_pose(0.0, moves, shade)
	var gen := page_gen
	var update := func(t: float) -> void:
		if gen == page_gen and dying != null:
			_name_pose(t, moves, shade)
	# CROSS_GONE_S more: the bar stands with its own words for a frame or more, so the picture that rots has them
	_drive(dying, (NAME_LAND_AT if moves else NAME_STILL_END) + CROSS_GONE_S, update).tween_callback(func():
		if gen == page_gen:
			_dying_end()
			_rot_start(w, pts))


## The name as it stands at t on its clock.
func _name_pose(t: float, moves: bool, shade: _Rot) -> void:
	var bar: float = smoothstep(0.0, 1.0, (t - NAME_FLY_AT) / 0.55)
	var up: float = smoothstep(0.0, 1.0, (t - NAME_AT) / 0.45)
	var landed: bool = t >= NAME_LAND_AT or not moves
	shade.dim(smoothstep(0.0, 1.0, (t - NAME_AT) / 0.4) * (1.0 - smoothstep(0.0, 1.0, (t - NAME_FLY_AT) / 0.6)) * (1.0 - bar))
	if dying_bar:
		# its name goes out as the large one comes in; with it out of sight the bar takes its new words, BEAT n with them
		if up >= 1.0 and not final_beat.visible:
			_final_banner()
		final_beat.modulate.a = bar
		final_label.modulate.a = (1.0 if t >= NAME_LAND_AT else 1.0 - up) if moves else maxf(1.0 - up, bar)
	else:
		final_box.visible = t >= NAME_FLY_AT
		final_box.modulate.a = bar
		final_label.modulate.a = 1.0 if landed else 0.0
	var plaque: float = 1.0 - smoothstep(0.0, 1.0, (t - NAME_FLY_AT) / 0.25)   # the round's sign, where the bar comes: out first, so their words do not mix
	for n in [header, round_plaque]:
		if n != null and is_instance_valid(n) and not dying_bar:
			n.visible = plaque > 0.0
			n.modulate.a = plaque
	var away: float = 1.0 - smoothstep(0.0, 1.0, (t - NAME_FLY_AT) / 0.3)
	dying_line.modulate.a = up * away
	# side by side first, then up: the two words never cross
	var aside: float = smoothstep(0.0, 1.0, (t - NAME_FLY_AT) / ((NAME_LAND_AT - NAME_FLY_AT) * 0.62)) if moves else 0.0
	var rise: float = smoothstep(0.0, 1.0, (t - NAME_FLY_AT) / (NAME_LAND_AT - NAME_FLY_AT)) if moves else 0.0
	var homes: Array = _bar_words() if t >= NAME_FLY_AT and moves else []
	for i in dying_words.size():
		var word: _Word = dying_words[i]
		var big: Rect2 = word.big(1.07 - 0.07 * up if moves else 1.0)
		if homes.is_empty():
			word.at(big, up * away)
			continue
		var home: Rect2 = homes[i]
		var x0: float = lerpf(big.position.x, home.position.x, aside)
		var x1: float = lerpf(big.end.x, home.end.x, aside)
		var h: float = lerpf(big.size.y, home.size.y, aside)
		word.at(Rect2(x0, lerpf(big.get_center().y, home.get_center().y, rise) - h / 2.0, x1 - x0, h), 0.0 if landed else up)


## The name is in the bar: the look and the message bar's words change now, and the room dies over them. pts: the crossing's
## points; -1 where a turn opens, whose message bar keeps its words. w: the leader, -1 with everyone in Purgatory.
func _rot_start(w: int, pts: int) -> void:
	var plays: bool = animate and not skipping
	var pic: bool = plays and _take_picture()
	_look_set(look_wanted())
	_look_paint()
	if pts >= 0:
		_cross_words(pts)
	if final_box == null or not is_instance_valid(final_box):
		_drop_picture()
		_make_room("")
		_cross_over()
		return
	_final_banner()
	var living: Texture2D = change_pic.texture if pic else null
	_drop_picture()
	if not plays:
		_make_room("")
		_cross_over()
		return
	var moves: bool = not reduce_motion
	_dying_root()
	var room_pt: Vector2 = get_viewport_rect().size / pt_k
	var off: Vector2 = moment_layer.global_position / pt_k
	var hearts := _rose_hearts()
	var rot := _Rot.new()
	rot.setup(living, room_pt, hearts, _far(room_pt, hearts), moves)
	var win := Rect2(-1000.0, -1000.0, 1.0, 1.0)   # nobody leads: no window is kept, off the screen
	var plate_at := win
	if w >= 0:
		var plate: Control = panels[w].plate
		win = Rect2(lay.cols[w].window.position + off, lay.cols[w].window.size)
		plate_at = Rect2(plate.global_position / pt_k, plate.size / pt_k)
	rot.leader(win, plate_at, w == s.turn)
	if pts >= 0:   # words that stay need no fade
		rot.words(Rect2(title.global_position / pt_k, title.size / pt_k).grow_individual(-12.0, -6.0, -12.0, -6.0))
	var fill: Control = table_node.get_node("surface_art")
	rot.roses(fill.material, Rect2(fill.global_position / pt_k, fill.size / pt_k))
	dying.add_child(rot)
	rot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var motes: _Motes = null
	var roses_at := 0.0
	if moves:
		motes = _Motes.new()
		motes.scale = Vector2(pt_k, pt_k)
		motes.setup(room_pt, hearts, fill.material.get_shader_parameter("rose_pt").x / ROSE_WIDE, rot, win)
		dying.add_child(motes)
		roses_at = minf(rot.turns(Vector2(win.get_center().x, win.position.y), ROT_MAP.get_image()) + 0.2, ROT_END - 0.6)
	var gen := page_gen
	var from: float = ROT_FROM if moves else 0.0
	var update := func(T: float) -> void:
		if gen != page_gen or dying == null:
			return
		var t: float = from + T
		rot.pose(t, STILL_FADE_S)
		if motes != null:
			motes.t = t
			motes.modulate.a = 1.0 - smoothstep(ROT_THIN, ROT_END, t)
			look_roses.modulate.a = smoothstep(0.0, 1.0, (t - roses_at) / 0.55)
	update.call(0.0)
	_drive(dying, (ROT_END if moves else STILL_FADE_S) - from, update).tween_callback(func():
		if gen == page_gen:
			_dying_end()
			_make_room("")
			_cross_over())   # the Master's and the name's room (_cross_start): not under the rot, whose picture must match


## It has played, was skipped, or the page is drawn again: the finished look, and nothing left over it.
func _dying_end() -> void:
	if dying == null:
		return
	if is_instance_valid(dying):
		dying.queue_free()
		dying.visible = false
	dying = null
	dying_words = []
	dying_line = null
	if final_box != null and is_instance_valid(final_box):
		_final_banner()
		final_box.modulate.a = 1.0
		final_label.modulate.a = 1.0
		final_beat.modulate.a = 1.0
	for n in [look_roses, header, round_plaque]:
		if n != null and is_instance_valid(n):
			n.modulate.a = 1.0


func _build_view() -> void:
	if dying != null:
		_dying_end()
		_look_set(look_wanted())   # cut before the rot: the new page has the look at once
	super._build_view()


## The line under the large words: "Player 1 has 1040", on one row (a long typed name goes smaller).
func cross_words(w: int, pts: int) -> String:
	return "%s has %d" % [seat_name(w), pts]


## Its letters end at foot (points) or higher: a small window's words are larger for its board, and would reach the dice.
func _cross_line(words: String, size_pt: float, at: Rect2, foot: float) -> Label:
	var was_on := pt_on
	pt_on = true
	var l := _garamond_label(words, size_pt, BONE)
	pt_on = was_on
	l.set_meta("cross_line", true)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var fs: int = l.get_theme_font_size("font_size")
	while fs > 1 and garamond.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > at.size.x * pt_k:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)
	var tall: float = maxf(at.size.y, garamond.get_height(fs) / pt_k)   # a label is never lower than its row
	at = Rect2(at.position.x, at.get_center().y - tall / 2.0, at.size.x, tall)
	var ink := _Word.ink_of(garamond, fs, words)
	var low: float = at.get_center().y + (garamond.get_ascent(fs) - garamond.get_height(fs) / 2.0 + ink.end.y) / pt_k
	at.position.y -= maxf(0.0, low - foot)
	return _put(dying, l, at)


## The hearts of the board's two pairs of roses, on the screen, points.
func _rose_hearts() -> Array:
	var fill: Control = table_node.get_node("surface_art")
	var r: Vector2 = fill.material.get_shader_parameter("rose_pt")
	var foot: Rect2 = Rect2(fill.global_position / pt_k, fill.size / pt_k)
	var y: float = foot.end.y - r.y * (1.0 - ROSE_HEART.y)
	return [Vector2(foot.position.x + r.x * ROSE_HEART.x, y), Vector2(foot.end.x - r.x * ROSE_HEART.x, y)]


## How far the farthest spot of the screen is from a rose.
func _far(room_pt: Vector2, hearts: Array) -> float:
	var far := 0.0
	for i in 33:
		for p in [Vector2(room_pt.x * i / 32.0, 0.0), Vector2(room_pt.x * i / 32.0, room_pt.y), Vector2(0.0, room_pt.y * i / 32.0), Vector2(room_pt.x, room_pt.y * i / 32.0)]:
			far = maxf(far, minf(p.distance_to(hearts[0]), p.distance_to(hearts[1])))
	return far


## The letters of the two words in the red bar, on the screen, where the large ones land. Empty where the bar has the
## short name (it does not on any test screen): the large words then fade where they stand.
func _bar_words() -> Array:
	if final_label.text != FINAL_NAME:
		return []
	var out := []
	var at := 0
	var fs: int = final_label.get_theme_font_size("font_size")
	var f: Font = final_label.get_theme_font("font")
	for n in FINAL_NAME.split(" "):
		var c: Rect2 = final_label.get_character_bounds(at)
		var ink := _Word.ink_of(f, fs, n)
		out.append(Rect2(final_label.global_position + c.position + Vector2(0.0, f.get_ascent(fs)) + ink.position, ink.size))
		at += n.length() + 1
	return out


## The living picture rotting off the page under it, and the dark behind the large words. p: points on the screen.
class _Rot extends ColorRect:
	const CODE := "shader_type canvas_item;
render_mode unshaded;
uniform sampler2D living : filter_linear, repeat_disable;       // the last living frame
uniform sampler2D page : hint_screen_texture, filter_linear, repeat_disable;   // the page under this: the dead room
uniform sampler2D rot_map : filter_linear, repeat_disable;
uniform sampler2D rose_left : filter_linear, repeat_disable;
uniform sampler2D rose_right : filter_linear, repeat_disable;
uniform vec2 room;                  // the screen, points
uniform vec2 map_pt;
uniform float span;
uniform vec2 heart_a;
uniform vec2 heart_b;
uniform float far = 1.0;            // the farthest spot, against the trial's
uniform vec4 window;                // the leader's window ...
uniform bool spared = true;         // ... goes on living under the rot
uniform vec4 plate;                 // ... and plate: position, size
uniform vec4 words;                 // the message bar's words
uniform vec4 box_a;                 // the pictures of the roses
uniform vec4 box_b;
uniform float rose_k = 1.0;         // the roses against the trial's
uniform float t = 0.0;
uniform float still = -1.0;         // Reduce Motion: how far the living picture has faded
uniform float dark = 0.0;
uniform float dark_y = 0.0;
uniform float dark_h = 83.3;
uniform bool has_living = false;

float box(vec2 p, vec4 r, float round_top, float round_foot) {   // under 0 inside, points
	vec2 q = p - r.xy - r.zw * 0.5;
	float rad = q.y < 0.0 ? round_top : round_foot;
	vec2 e = abs(q) - r.zw * 0.5 + vec2(rad);
	return length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - rad;
}
vec2 shrivel(vec2 p, vec2 heart, float turn, float rot) {        // where a withering rose's spot is taken from
	vec2 q = (p - heart) / rose_k;
	if (abs(q.x) > 36.67 || q.y < -40.0 || q.y > 30.67) { return p; }
	float w = smoothstep(0.0, 1.0, 1.0 - length(q) / 36.0) * rot;
	float a = 0.20 * w * turn;
	return heart + mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q * (1.0 + 0.17 * w) * rose_k - vec2(0.0, 3.0 * w * rose_k);
}
void fragment() {
	vec2 p = UV * room;
	vec3 dead = texture(page, SCREEN_UV).rgb;
	vec3 c = dead;
	if (has_living && still >= 0.0) {
		c = mix(texture(living, UV).rgb, dead, still);
	} else if (has_living) {
		vec3 live = texture(living, UV).rgb;
		float d = min(distance(p, heart_a), distance(p, heart_b)) * 3.0;
		vec2 m2 = texture(rot_map, 1.0 - abs(mod(p / map_pt, 2.0) - 1.0)).rg;   // past its edge, mirrored
		float turns = max(0.75 + 2.35 * pow(max(d - 70.0, 0.0) / (1800.0 * far), 0.8) + (m2.r - 0.5) * span - m2.g * 0.10, 0.62);
		float s = (t - turns) / (0.62 + 0.75 * clamp(1.0 - d / 170.0, 0.0, 1.0));
		float m = smoothstep(0.0, 1.0, s);
		float lead = 1.0 - smoothstep(-1.0, 1.0, min(box(p, window, window.z * 0.5, 0.0), box(p, plate, 10.0, 10.0)));
		float own = spared ? 1.0 - smoothstep(-0.5, 0.0, box(p, window, window.z * 0.5, 0.0)) : 0.0;
		vec3 off = abs(live - dead);
		float changes = clamp(max(off.r, max(off.g, off.b)) / 0.102, 0.0, 1.0) * (1.0 - lead);
		// the roses shrivel, then settle dead
		float rot = sin(PI * clamp((t - 0.45) / 1.9, 0.0, 1.0));
		vec2 a = (p - box_a.xy) / box_a.zw;
		vec2 b = (p - box_b.xy) / box_b.zw;
		float rose = 0.0;
		if (a == clamp(a, 0.0, 1.0)) { rose = textureLod(rose_left, a, 0.0).a; }
		if (b == clamp(b, 0.0, 1.0)) { rose = max(rose, textureLod(rose_right, b, 0.0).a); }
		vec2 from = distance(p, heart_a) < distance(p, heart_b) ? shrivel(p, heart_a, 1.0, rot) : shrivel(p, heart_b, -1.0, rot);
		vec2 step_uv = (from - p) / room;
		vec3 live_now = mix(live, textureLod(living, UV + step_uv, 0.0).rgb, rose);
		vec3 dead_now = mix(dead, textureLod(page, SCREEN_UV + step_uv, 0.0).rgb, rose);
		c = mix(live_now, dead_now, max(m, own));
		// the message bar: its panel rots with the rest, the old words go out, then the new come in
		if (box(p, words, 0.0, 0.0) < 0.0) {
			vec2 side = vec2((words.x - 1.33 - p.x) / room.x, 0.0);
			vec3 live_side = textureLod(living, UV + side, 0.0).rgb;
			vec3 dead_side = textureLod(page, SCREEN_UV + side, 0.0).rgb;
			float q = (t - 1.35) / 0.7;
			vec3 ink = q < 0.5 ? live - live_side : dead - dead_side;
			c = mix(live_side, dead_side, m) + ink * smoothstep(0.0, 1.0, abs(q - 0.5) * 2.0);
			off = abs(live_side - dead_side);
			changes = clamp(max(off.r, max(off.g, off.b)) / 0.102, 0.0, 1.0);
		}
		c *= 1.0 - 0.62 * exp(-pow((s - 0.18) / 0.30, 2.0)) * changes;   // the dark edge of the rot
	}
	c *= 1.0 - dark * (0.62 + 0.33 * exp(-pow((p.y - dark_y) / dark_h, 4.0)));
	COLOR = vec4(c, 1.0);
}"
	static var _sh: Shader
	var _room := Vector2.ONE
	var _hearts: Array = []
	var _far := 1.0
	var _moves := true

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _sh == null:
			_sh = Shader.new()
			_sh.code = CODE
		material = ShaderMaterial.new()
		material.shader = _sh

	func setup(living: Texture2D, room_pt: Vector2, hearts: Array, far_pt: float, moves: bool) -> void:
		_room = room_pt
		_hearts = hearts
		_far = far_pt / ROT_FAR
		_moves = moves
		material.set_shader_parameter("has_living", living != null)
		material.set_shader_parameter("living", living)
		material.set_shader_parameter("rot_map", ROT_MAP)
		material.set_shader_parameter("map_pt", ROT_MAP.get_size())
		material.set_shader_parameter("span", ROT_SPAN)
		material.set_shader_parameter("room", room_pt)
		material.set_shader_parameter("heart_a", hearts[0])
		material.set_shader_parameter("heart_b", hearts[1])
		material.set_shader_parameter("far", _far)

	static func _four(r: Rect2) -> Vector4:
		return Vector4(r.position.x, r.position.y, r.size.x, r.size.y)

	## spared: the leader's own turn. Their window moves and looks the same in both rooms, so it shows through the picture;
	## on another player's turn it gets the leader's silver edge in the dead room, which comes as the rot passes.
	func leader(window: Rect2, plate: Rect2, spared: bool) -> void:
		material.set_shader_parameter("spared", spared)
		material.set_shader_parameter("window", _four(window))
		material.set_shader_parameter("plate", _four(plate))

	func words(r: Rect2) -> void:
		material.set_shader_parameter("words", _four(r))

	func roses(felt: ShaderMaterial, board: Rect2) -> void:
		var r: Vector2 = felt.get_shader_parameter("rose_pt")
		material.set_shader_parameter("rose_k", r.x / ROSE_WIDE)
		material.set_shader_parameter("rose_left", felt.get_shader_parameter("rose_left"))
		material.set_shader_parameter("rose_right", felt.get_shader_parameter("rose_right"))
		material.set_shader_parameter("box_a", Vector4(board.position.x, board.end.y - r.y, r.x, r.y))
		material.set_shader_parameter("box_b", Vector4(board.end.x - r.x, board.end.y - r.y, r.x, r.y))

	func band(y: float, k: float) -> void:
		material.set_shader_parameter("dark_y", y)
		material.set_shader_parameter("dark_h", 83.3 * k)

	func dim(dark: float) -> void:
		material.set_shader_parameter("dark", dark)

	func pose(t: float, still_s: float) -> void:
		material.set_shader_parameter("t", t)
		if not _moves:
			material.set_shader_parameter("still", smoothstep(0.0, 1.0, t / still_s))

	## When this spot turns (the shader's own sum): the dust comes off it then.
	func turns(p: Vector2, map: Image) -> float:
		var d: float = minf(p.distance_to(_hearts[0]), p.distance_to(_hearts[1])) * 3.0
		var at := Vector2i(int(pingpong(p.x, map.get_width() - 1.0)), int(pingpong(p.y, map.get_height() - 1.0)))
		var c: Color = map.get_pixelv(at)
		return maxf(0.75 + 2.35 * pow(maxf(d - 70.0, 0.0) / (1800.0 * _far), 0.8) + (c.r - 0.5) * ROT_SPAN - c.g * 0.10, 0.62)


## Petals off the two pairs of roses, and dust off the rot's edge. Drawn in points; each one's path is fixed at the start.
class _Motes extends Control:
	const PETALS := 13        # a pair of roses
	const DUST := 420         # on the trial's screen; a larger one has more
	const LIVING := Color8(168, 44, 56)
	const DEAD := Color8(112, 96, 102)
	var _petals: Array = []
	var _dust: Array = []
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func setup(room: Vector2, hearts: Array, rose_k: float, rot: _Rot, window: Rect2) -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 11
		for h: Vector2 in hearts:
			for i in PETALS:
				var ap: Vector3 = SoftLight.apart(i, PETALS, 0.5, Vector3(r.randf(), r.randf(), r.randf()))
				_petals.append({"p": h + Vector2(lerpf(-16.0, 16.0, ap.x), lerpf(-12.67, 8.33, ap.y)) * rose_k, "from": 0.8 + 1.7 * ap.z, "r": r.randf_range(3.0, 5.33) * rose_k,
					"ph": r.randf_range(0.0, 6.3), "spin": r.randf_range(-2.6, 2.6), "sway": r.randf_range(6.0, 15.33) * rose_k, "fall": r.randf_range(23.33, 50.0) * rose_k, "life": r.randf_range(1.3, 2.0)})
		var map: Image = ROT_MAP.get_image()
		for i in int(DUST * clampf(room.x * room.y / (393.0 * 852.0), 1.0, 2.0)):
			var ap: Vector3 = SoftLight.apart(i, DUST, 0.5, Vector3(r.randf(), r.randf(), 0.5))
			var p := Vector2(ap.x * room.x, ap.y * room.y * 0.97)
			if window.has_point(p):
				continue
			_dust.append({"p": p, "from": rot.turns(p, map) + r.randf_range(0.05, 0.45), "r": r.randf_range(0.53, 1.53), "to": Vector2(r.randf_range(-15.0, 15.0), -r.randf_range(16.67, 50.0)),
				"life": r.randf_range(0.7, 1.5), "a": r.randf_range(0.5, 1.0)})

	func _draw() -> void:
		for m in _dust:
			var q: float = (t - m.from) / m.life
			if q <= 0.0 or q >= 1.0:
				continue
			var g: float = (78.0 + 62.0 * m.a) / 255.0
			draw_set_transform(m.p + m.to * q + Vector2(3.0 * sin(q * 7.0 + m.p.x * 3.0), 0.0), 0.0, Vector2(1.0, 0.7))
			draw_circle(Vector2.ZERO, m.r * (1.0 - 0.6 * q), Color(g, g - 0.024, g - 0.016, 0.82 * m.a * pow(sin(PI * q), 0.7)))
		for m in _petals:
			var q: float = (t - m.from) / m.life
			if q <= 0.0 or q >= 1.0:
				continue
			var tall: float = 0.62 + 0.28 * sin(m.ph + q * 6.0)
			var shape := PackedVector2Array()
			for i in 14:
				var z: float = TAU * i / 14.0
				shape.append(Vector2(m.r * cos(z) * (1.0 - 0.28 * sin(z)), m.r * tall * sin(z)))
			var c: Color = LIVING.lerp(DEAD, minf(1.0, q * 1.5))
			var a: float = minf(1.0, q * 8.0) * minf(1.0, (1.0 - q) * 4.0)
			var at: Vector2 = m.p + Vector2(m.sway * sin(m.ph + q * 4.0) * q, m.fall * pow(q, 1.35))
			draw_set_transform(at, m.ph + m.spin * q * 2.0)
			draw_colored_polygon(shape, Color(c.r * 0.72, c.g * 0.72, c.b * 0.72, a))
			draw_set_transform(at - Vector2(0.12, 0.14) * m.r, m.ph + m.spin * q * 2.0, Vector2(0.74, 0.74))
			draw_colored_polygon(shape, Color(minf(1.0, c.r * 1.08), minf(1.0, c.g * 1.08), minf(1.0, c.b * 1.08), a))


## One large word in gold, laid by the box its letters fill, so it can fly onto the same letters in the bar.
class _Word extends Control:
	const GOLD := "shader_type canvas_item;
render_mode unshaded;
uniform float top;
uniform float foot;
uniform vec3 high = vec3(1.0, 0.9137, 0.6588);    // 255, 233, 168
uniform vec3 mid = vec3(0.8863, 0.7216, 0.3608);  // 226, 184, 92
uniform vec3 low = vec3(0.6588, 0.4549, 0.1725);  // 168, 116, 44
varying float v;
void vertex() { v = clamp((VERTEX.y - top) / (foot - top), 0.0, 1.0); }
void fragment() {
	COLOR.rgb = v < 0.5 ? mix(high, mid, v * 2.0) : mix(mid, low, v * 2.0 - 1.0);
}"
	const STEPS := [0.2, 0.28, 0.4, 0.56, 0.78, 1.0]   # the letters are set again at the next size up as they shrink, so they stay clean
	static var _sh: Shader
	var text := ""
	var mid := Vector2.ZERO      # where it stands while large
	var _font: Font
	var _full := 1
	var _size := 0
	var _ink := Rect2()          # the letters' box from the start of the baseline, at _full
	var _face := Control.new()

	func setup(words: String, font: Font, size_px: int) -> void:
		text = words
		_font = font
		_full = size_px
		_ink = ink_of(font, size_px, words)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _sh == null:
			_sh = Shader.new()
			_sh.code = GOLD
		_face.material = ShaderMaterial.new()
		_face.material.shader = _sh
		_face.draw.connect(func(): _face.draw_string(_font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size))
		add_child(_face)

	## In this color, not gold: light at the letters' top, dark at their foot (the overtaking trial's own steps).
	func color(c: Color) -> void:
		for q in [["high", c.lerp(Color.WHITE, 0.63)], ["mid", c], ["low", Color(c.r * 0.55, c.g * 0.64, c.b * 0.735)]]:
			_face.material.set_shader_parameter(q[0], Vector3(q[1].r, q[1].g, q[1].b))

	func big(k: float) -> Rect2:
		return Rect2(mid - _ink.size * k / 2.0, _ink.size * k)

	func at(box: Rect2, a: float) -> void:
		modulate.a = a
		visible = a > 0.0
		var want: float = maxf(box.size.x / _ink.size.x, box.size.y / _ink.size.y)
		var fs := _full
		for k in STEPS:
			if want <= k:
				fs = maxi(1, int(ceil(_full * k)))
				break
		if fs != _size:
			_size = fs
			_face.material.set_shader_parameter("top", _ink.position.y * fs / _full)
			_face.material.set_shader_parameter("foot", _ink.end.y * fs / _full)
			queue_redraw()
			_face.queue_redraw()
		var ink := Rect2(_ink.position * fs / _full, _ink.size * fs / _full)
		scale = box.size / ink.size
		position = box.position - ink.position * scale

	func _draw() -> void:   # its soft shadow; the gold letters are over it
		var k: float = _size / 196.0
		for d in [Vector2.ZERO, Vector2(-2.0, 0.0), Vector2(2.0, 0.0), Vector2(0.0, -2.0), Vector2(0.0, 2.0)]:
			draw_string(_font, (Vector2(4.0, 6.0) + d) * k, text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size, Color(0.04, 0.02, 0.012, 0.316))

	## The box a word's letters fill, from the start of its baseline.
	static func ink_of(font: Font, size_px: int, words: String) -> Rect2:
		var ts := TextServerManager.get_primary_interface()
		var line := TextLine.new()
		line.add_string(words, font, size_px)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		var x := 0.0
		for g in ts.shaped_text_get_glyphs(line.get_rid()):
			for q: Vector3 in ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index).get("points", PackedVector3Array()):
				var p := Vector2(x + g.offset.x + q.x, g.offset.y + q.y)
				lo = lo.min(p)
				hi = hi.max(p)
			x += g.advance
		if lo.x == INF:
			push_error("the dying room: no outlines for ‘%s’" % words)
			return Rect2(0.0, -0.7 * size_px, maxf(1.0, x), 0.7 * size_px)
		return Rect2(lo, hi - lo)

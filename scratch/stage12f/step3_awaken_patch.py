p='ui/table_screen.gd'
s=open(p,encoding='utf-8').read()
def rep(a,b):
    global s
    assert s.count(a)==1,a[:60]; s=s.replace(a,b)
rep('''	var catcher := Button.new()
	catcher.focus_mode = Control.FOCUS_NONE
	_flat(catcher)
	catcher.set_meta("key", "awaken_ok")
	catcher.set_meta("words", "Tap to play")
	catcher.pressed.connect(_on_awaken_tap)
	btn["awaken_ok"] = catcher
	_put(moment_layer, catcher, Rect2(0, 0, lay.w, lay.h))''','''	# Stage 12f: the catcher skips the sequence to the card; on the card only its Continue ends it (a tap elsewhere does
	# nothing), and the Menu stays live through it (_AwakenCatch's hole)
	var catcher := _AwakenCatch.new()
	catcher.focus_mode = Control.FOCUS_NONE
	_flat(catcher)
	catcher.set_meta("key", "awaken_ok")
	catcher.set_meta("words", "Tap to play")
	catcher.set_meta("awaken_catch", true)
	catcher.pressed.connect(_on_awaken_catch)
	if help_btn != null and is_instance_valid(help_btn):
		catcher.hole = Rect2(help_btn.position, help_btn.size)
	btn["awaken_ok"] = catcher
	_put(moment_layer, catcher, Rect2(0, 0, lay.w, lay.h))''')
rep('''func _on_awaken_tap() -> void:''','''## Stage 12f: a tap anywhere while the awakening plays brings its card at once; once the card is up only its Continue
## ends it.
func _on_awaken_catch() -> void:
	if awaken_state == "play":
		_on_awaken_tap()


## A Button that takes no tap over its hole (the Menu): the engine asks _has_point before it gives a Control a tap.
class _AwakenCatch extends Button:
	var hole := Rect2()
	func _has_point(p: Vector2) -> bool:
		return not hole.has_point(p) and Rect2(Vector2.ZERO, size).has_point(p)


func _on_awaken_tap() -> void:''')
rep('''	var tail := _garamond_label("One ability a turn. Tap to play.", 16, MUTED)
	tail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(tail)
	words.append(tail.text)''','''	var tail := _garamond_label("One ability a turn.", 16, MUTED)
	tail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(tail)
	words.append(tail.text)
	# Stage 12f (Ben's card "18 pt, band cards, 'Continue' (Rec.)"): the card's own button ends it
	var gap3 := Control.new()
	gap3.custom_minimum_size = Vector2(0, px(8))
	gap3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap3)
	var go := _pb_button("awaken_ok", "Continue", _on_awaken_tap, "main", 44.0)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.custom_minimum_size.x = AWAKEN_GO_W * pt_k
	go.set_meta("words", "Continue")
	v.add_child(go)
	words.append(go.text)''')
rep('''# ---- 2. The hit (a loss''','''const AWAKEN_GO_W := 160.0   # Stage 12f: the awakening card's Continue (the gold frame), points


# ---- 2. The hit (a loss''')
open(p,'w',encoding='utf-8').write(s)

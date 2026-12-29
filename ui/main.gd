## The game's first screen: the Polite Giant logo (ui/studio_logo.gd), then the main menu of step 1 (ui/table_screen.gd):
## 1 to 4 people, CPUs in the other seats (Ben's card, 2026-12-27, "Plain, logo, menu (Recommended)").
## Dice poker (ui/dice_screen.gd) stays in the repo, unused.
extends Control

const TableScreen = preload("res://ui/table_screen.gd")
const StudioLogo = preload("res://ui/studio_logo.gd")

const UNCOVER_S := 0.3   # Reduce Motion: the menu, still and fully lit, comes up out of the black this fast

var table: Control
var logo: Control        # null once the menu is on its own


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var t := TableScreen.new()
	t.menu_first = true   # 0.27.0: the app opens on the main menu
	t.saves = true        # Stage 10b part 2: the match under way is saved (ui/match_save.gd)
	t.tips = true         # Stage 10e: the tips show, once a phone each
	t.people = 1          # Stage 13d2: setup opens at 1 person, CPUs in the other seats (solo is the main mode)
	t.people_default = 1
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	# The menu is built now, under the logo, and stands still: its own opening (the candles lit one by one) starts with the
	# clock of its room, which runs only once the logo is over.
	t.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(t)
	table = t
	logo = StudioLogo.new()
	logo.still = t.reduce_motion   # read by the table as it was added
	logo.may_skip = _logo_seen()
	logo.set_anchors_preset(Control.PRESET_FULL_RECT)
	logo.finished.connect(_on_logo_over)
	add_child(logo)


## Has the logo been shown to its end on this phone? From then on a tap skips it.
func _logo_seen() -> bool:
	var c := ConfigFile.new()
	return c.load(TableScreen.settings_path) == OK and bool(c.get_value("logo", "seen", false))


func _on_logo_over() -> void:
	if logo.shown() and not logo.may_skip:
		table._set_setting("logo", "seen", true)
	table.process_mode = Node.PROCESS_MODE_INHERIT
	var l := logo
	logo = null
	if not l.still:
		l.queue_free()   # black to the menu's own dark first moment
		return
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 0.0, UNCOVER_S)
	tw.tween_callback(l.queue_free)

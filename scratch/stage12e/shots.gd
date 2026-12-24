## Stage 12e: the mockups through the audit tool's own states (tools/audit_shots.gd), the screen swapped for mock.gd.
## godot --path . --audio-driver Dummy --script res://scratch/stage12e/shots.gd -- device=iphone out=main_screen/stage12e/mock
## Only the states below are saved, each with <state>.report.json (mock.gd's numbers). b02 is also saved with the
## other line and total options (b02_after_roll__hintA, __hintC, __under).
extends "res://tools/audit_shots.gd"

const KEEP := ["a02_test_notes_top", "a21_pick_rules_sheet", "b01_before_roll", "b02_after_roll", "b03b_ledger_card", "b04a_seat_card",
	"b04_sin_card", "b06_log", "b09_pass_next", "b11_final_after_roll", "b20_fall_into_purgatory", "b30_nine_dice",
	"c01_gluttony_turn", "c02_bite_armed", "c12_strike_choice", "c22_deal_choice", "c31_hubris_armed",
	"d22_after_roll", "d23_bite_armed", "d32_after_roll", "d33_bite_armed"]
## The options drawn beside a state's mockup: [mock.gd's option, its value, the file's suffix].
const OPTS := {
	"b02_after_roll": [["hint_opt", "A", "__hintA"], ["hint_opt", "C", "__hintC"], ["total_opt", "under", "__under"],
		["ribbon_opt", "caps2", "__ribbon2"], ["ribbon_opt", "caps", "__ribboncaps"], ["frame_opt", "full", "__frame12"]],
	"c01_gluttony_turn": [["frame_opt", "full", "__frame12"]],
	"b30_nine_dice": [["frame_opt", "full", "__frame12"]],
	"c02_bite_armed": [["card_opt", "cover", "__cover"]],
	"c12_strike_choice": [["card_opt", "cover", "__cover"]],
	"c31_hubris_armed": [["card_opt", "cover", "__cover"]],
}
const DEFAULTS := {"hint_opt": "B", "total_opt": "right", "ribbon_opt": "fit", "card_opt": "fit", "frame_opt": "thin"}
const Mock = preload("res://scratch/stage12e/mock.gd")

var two_line := ""   # the first turn state whose hint takes two lines today: saved as x_two_line_hint (and with option C)


func _initialize() -> void:
	screen_script = Mock
	Mock.off = OS.get_cmdline_user_args().has("today=1")
	super()


func _all() -> void:
	screen_script = Mock
	await super()


func _shot(name: String) -> void:
	if two_line == "" and h.view == "turn" and h.title != null and is_instance_valid(h.title) and h.title.is_visible_in_tree() and int(Mock.report.get("today_hint_lines", 0)) >= 2:
		two_line = name
		await _one("x_two_line_hint")
		if not Mock.off:
			Mock.opt("hint_opt", "C")
			h._refresh()
			await _one("x_two_line_hint__hintC")
			Mock.opt("hint_opt", "B")
			h._refresh()
	if not KEEP.has(name):
		return
	await _one(name)
	if OPTS.has(name) and not Mock.off:
		for o in OPTS[name]:
			Mock.opt(o[0], o[1])
			h._refresh()
			await _one(name + o[2])
			Mock.opt(o[0], DEFAULTS[o[0]])
		h._refresh()


func _one(name: String) -> void:
	_clear_awaken()
	for i in 8:
		await process_frame
	if h.safe_bars != null:
		h.safe_bars.visible = false
		await process_frame
	var img := vp.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://build/%s/%s.png" % [dir, name]))
	_measure(name)
	var f := FileAccess.open(ProjectSettings.globalize_path("res://build/%s/%s.report.json" % [dir, name]), FileAccess.WRITE)
	f.store_string(JSON.stringify(Mock.report, " "))
	f.close()
	index.append(name)


## Every visible text's size in points (the smallest Garamond and the smallest of any font, and every size on screen),
## every visible button smaller than 44 pt either way, and the screen's own box count (shape_counts).
func _measure(name := "") -> void:
	var k: float = h.pt_k
	var sizes := {}
	var min_any := 999.0
	var min_gar := 999.0
	var small_btn := []
	for c in h.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.has_meta("gilt_shadow"):
			continue
		if c is Label and str(c.text).strip_edges() != "" and c.modulate.a > 0.05 and c.get_theme_color("font_color").a > 0.05:
			var pt: float = c.get_theme_font_size("font_size") / k
			var fnt: Font = c.get_theme_font("font")
			var path: String = fnt.resource_path if fnt is FontFile else (fnt.base_font.resource_path if fnt is FontVariation and fnt.base_font != null else "")
			var gar: bool = path.to_lower().contains("garamond")
			sizes["%s %.1f" % ["Garamond" if gar else "Cinzel", pt]] = true
			min_any = minf(min_any, pt)
			if gar:
				min_gar = minf(min_gar, pt)
		if c is Button and not c.disabled and c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			var sz: Vector2 = c.size * c.get_global_transform().get_scale() / k
			if (sz.x < 43.5 or sz.y < 43.5) and sz.x > 1 and sz.y > 1:
				small_btn.append([str(c.get_meta("key", c.name)), sz])
	var keys := sizes.keys()
	keys.sort()
	Mock.report["text_sizes"] = keys
	Mock.report["min_text"] = min_any
	Mock.report["min_garamond"] = min_gar
	Mock.report["small_buttons"] = small_btn
	Mock.report["state"] = name
	Mock.report["two_line_source"] = two_line
	if h.view_root != null:
		Mock.report["boxes"] = h.shape_counts(h.view_root)

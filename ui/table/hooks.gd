## Part of the table screen, split out of ui/table_screen.gd by file (#46; plan in docs/RECEIPTS.md, #41).
## This file: placeholders: one per function a lower file calls that lives in a higher file; each must be overridden there (tests/load_check.gd checks it after plan step 4).
## Chain: base -> pieces -> statics -> hooks -> shared -> menus -> cpu_practice -> turn_dice -> master -> pages -> cards -> moment_play -> turn_seats -> turn_board; ui/table_screen.gd is the last link. ui/table/shared.gd extends this file.
extends "res://ui/table/statics.gd"

func _load_settings() -> void:
	push_error("ui/table/hooks.gd: _load_settings() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _load_settings() is a placeholder; ui/table/menus.gd must override it (called from shared)")


func _clear_flash() -> void:
	push_error("ui/table/hooks.gd: _clear_flash() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _clear_flash() is a placeholder; ui/table/menus.gd must override it (called from shared)")


func _apply_safe() -> void:
	push_error("ui/table/hooks.gd: _apply_safe() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _apply_safe() is a placeholder; ui/table/menus.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _bleed(n: Control) -> Control:
	push_error("ui/table/hooks.gd: _bleed() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _bleed() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	return null


@warning_ignore("unused_parameter")
func _overlay(fill: Color) -> Control:
	push_error("ui/table/hooks.gd: _overlay() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _overlay() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	return null


@warning_ignore("unused_parameter")
func _reading_overlay(fill: Color) -> Control:
	push_error("ui/table/hooks.gd: _reading_overlay() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _reading_overlay() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	return null


func _place_bars() -> void:
	push_error("ui/table/hooks.gd: _place_bars() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _place_bars() is a placeholder; ui/table/menus.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _feedback(sound: String, ms := 0, vary := 0.05, db := 0.0, dice := false) -> AudioStreamPlayer:
	push_error("ui/table/hooks.gd: _feedback() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _feedback() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	return null


func _menu_look() -> void:
	push_error("ui/table/hooks.gd: _menu_look() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _menu_look() is a placeholder; ui/table/menus.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _on_room_cue(sound: String, db: float) -> void:
	push_error("ui/table/hooks.gd: _on_room_cue() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _on_room_cue() is a placeholder; ui/table/menus.gd must override it (called from shared)")


func _play_now() -> void:
	push_error("ui/table/hooks.gd: _play_now() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _play_now() is a placeholder; ui/table/menus.gd must override it (called from shared)")


func _room_sync() -> void:
	push_error("ui/table/hooks.gd: _room_sync() is a placeholder; ui/table/menus.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _room_sync() is a placeholder; ui/table/menus.gd must override it (called from shared)")


func _final_round() -> void:
	push_error("ui/table/hooks.gd: _final_round() is a placeholder; ui/table/turn_dice.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _final_round() is a placeholder; ui/table/turn_dice.gd must override it (called from shared)")


func _cards() -> void:
	push_error("ui/table/hooks.gd: _cards() is a placeholder; ui/table/cards.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _cards() is a placeholder; ui/table/cards.gd must override it (called from shared)")


func _transitions() -> void:
	push_error("ui/table/hooks.gd: _transitions() is a placeholder; ui/table/cards.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _transitions() is a placeholder; ui/table/cards.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _ghost_take(n: Node, into: CanvasGroup) -> void:
	push_error("ui/table/hooks.gd: _ghost_take() is a placeholder; ui/table/cards.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _ghost_take() is a placeholder; ui/table/cards.gd must override it (called from shared)")


func _moment() -> void:
	push_error("ui/table/hooks.gd: _moment() is a placeholder; ui/table/cards.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _moment() is a placeholder; ui/table/cards.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _ghost_drop(g: CanvasGroup) -> void:
	push_error("ui/table/hooks.gd: _ghost_drop() is a placeholder; ui/table/cards.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _ghost_drop() is a placeholder; ui/table/cards.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _buttons_in(n: Node) -> Array:
	push_error("ui/table/hooks.gd: _buttons_in() is a placeholder; ui/table/cards.gd must override it (called from pages)")
	assert(false, "ui/table/hooks.gd: _buttons_in() is a placeholder; ui/table/cards.gd must override it (called from pages)")
	return []


@warning_ignore("unused_parameter")
func _arm_info(i: int) -> Dictionary:
	push_error("ui/table/hooks.gd: _arm_info() is a placeholder; ui/table/turn_dice.gd must override it (called from menus)")
	assert(false, "ui/table/hooks.gd: _arm_info() is a placeholder; ui/table/turn_dice.gd must override it (called from menus)")
	return {}


func _screen_level() -> String:
	push_error("ui/table/hooks.gd: _screen_level() is a placeholder; ui/table/turn_dice.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _screen_level() is a placeholder; ui/table/turn_dice.gd must override it (called from shared)")
	return ""


@warning_ignore("unused_parameter")
func _page_bg(root: Control, spot: Rect2) -> void:
	push_error("ui/table/hooks.gd: _page_bg() is a placeholder; ui/table/turn_board.gd must override it (called from cards, pages)")
	assert(false, "ui/table/hooks.gd: _page_bg() is a placeholder; ui/table/turn_board.gd must override it (called from cards, pages)")


@warning_ignore("unused_parameter")
func _felt(t: Control) -> void:
	push_error("ui/table/hooks.gd: _felt() is a placeholder; ui/table/turn_board.gd must override it (called from turn_seats)")
	assert(false, "ui/table/hooks.gd: _felt() is a placeholder; ui/table/turn_board.gd must override it (called from turn_seats)")


@warning_ignore("unused_parameter")
func screen_points(full: Vector2) -> Vector2:
	push_error("ui/table/hooks.gd: screen_points() is a placeholder; ui/table/turn_board.gd must override it (called from pages)")
	assert(false, "ui/table/hooks.gd: screen_points() is a placeholder; ui/table/turn_board.gd must override it (called from pages)")
	return Vector2.ZERO


@warning_ignore("unused_parameter")
func _frames(match_page := false) -> Dictionary:
	push_error("ui/table/hooks.gd: _frames() is a placeholder; ui/table/turn_board.gd must override it (called from cards, pages)")
	assert(false, "ui/table/hooks.gd: _frames() is a placeholder; ui/table/turn_board.gd must override it (called from cards, pages)")
	return {}


func _purg_cap_ink() -> Array:
	push_error("ui/table/hooks.gd: _purg_cap_ink() is a placeholder; ui/table/turn_board.gd must override it (called from turn_seats)")
	assert(false, "ui/table/hooks.gd: _purg_cap_ink() is a placeholder; ui/table/turn_board.gd must override it (called from turn_seats)")
	return []


@warning_ignore("unused_parameter")
func _stand(parent: Control, name: String, n: Control, at: Callable) -> Control:
	push_error("ui/table/hooks.gd: _stand() is a placeholder; ui/table/even_page.gd must override it (called from turn_seats)")
	assert(false, "ui/table/hooks.gd: _stand() is a placeholder; ui/table/even_page.gd must override it (called from turn_seats)")
	return null


@warning_ignore("unused_parameter")
func _page_with(what: String) -> Dictionary:
	push_error("ui/table/hooks.gd: _page_with() is a placeholder; ui/table/even_page.gd must override it (called from moment_play, turn_seats)")
	assert(false, "ui/table/hooks.gd: _page_with() is a placeholder; ui/table/even_page.gd must override it (called from moment_play, turn_seats)")
	return {}


func _settle_page() -> void:
	push_error("ui/table/hooks.gd: _settle_page() is a placeholder; ui/table/even_page.gd must override it (called from master)")
	assert(false, "ui/table/hooks.gd: _settle_page() is a placeholder; ui/table/even_page.gd must override it (called from master)")


@warning_ignore("unused_parameter")
func _make_room(what: String) -> void:
	push_error("ui/table/hooks.gd: _make_room() is a placeholder; ui/table/even_page.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _make_room() is a placeholder; ui/table/even_page.gd must override it (called from moment_play)")


func _tag_beside_pick() -> bool:
	push_error("ui/table/hooks.gd: _tag_beside_pick() is a placeholder; ui/table/even_page.gd must override it (called from turn_seats)")
	assert(false, "ui/table/hooks.gd: _tag_beside_pick() is a placeholder; ui/table/even_page.gd must override it (called from turn_seats)")
	return false


func _hint_two_lines() -> void:
	push_error("ui/table/hooks.gd: _hint_two_lines() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice)")
	assert(false, "ui/table/hooks.gd: _hint_two_lines() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice)")


func _hint_size() -> void:
	push_error("ui/table/hooks.gd: _hint_size() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice)")
	assert(false, "ui/table/hooks.gd: _hint_size() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice)")


func _even_hint() -> void:
	push_error("ui/table/hooks.gd: _even_hint() is a placeholder; ui/table/even_page.gd must override it (called from moment_play, turn_seats)")
	assert(false, "ui/table/hooks.gd: _even_hint() is a placeholder; ui/table/even_page.gd must override it (called from moment_play, turn_seats)")


@warning_ignore("unused_parameter")
func _room_die(tw: float, row_w: float, most_h: float) -> float:
	push_error("ui/table/hooks.gd: _room_die() is a placeholder; ui/table/turn_board.gd must override it (called from even_page)")
	assert(false, "ui/table/hooks.gd: _room_die() is a placeholder; ui/table/turn_board.gd must override it (called from even_page)")
	return 0.0


@warning_ignore("unused_parameter")
func _band_frames(f: Dictionary, tw: float, x: float) -> void:
	push_error("ui/table/hooks.gd: _band_frames() is a placeholder; ui/table/turn_board.gd must override it (called from even_page)")
	assert(false, "ui/table/hooks.gd: _band_frames() is a placeholder; ui/table/turn_board.gd must override it (called from even_page)")


@warning_ignore("unused_parameter")
func _put(parent: Control, n: Control, r: Rect2) -> Control:
	push_error("ui/table/hooks.gd: _put() is a placeholder; ui/table/turn_board.gd must override it (called from cards, cpu_practice, master, moment_play, pages, turn_seats)")
	assert(false, "ui/table/hooks.gd: _put() is a placeholder; ui/table/turn_board.gd must override it (called from cards, cpu_practice, master, moment_play, pages, turn_seats)")
	return null


func _page_turn() -> void:
	push_error("ui/table/hooks.gd: _page_turn() is a placeholder; ui/table/turn_board.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _page_turn() is a placeholder; ui/table/turn_board.gd must override it (called from shared)")


func _final_banner() -> void:
	push_error("ui/table/hooks.gd: _final_banner() is a placeholder; ui/table/turn_board.gd must override it (called from moment_play, turn_dice)")
	assert(false, "ui/table/hooks.gd: _final_banner() is a placeholder; ui/table/turn_board.gd must override it (called from moment_play, turn_dice)")


@warning_ignore("unused_parameter")
func _shown_pts(i: int) -> int:
	push_error("ui/table/hooks.gd: _shown_pts() is a placeholder; ui/table/turn_board.gd must override it (called from shared, turn_seats)")
	assert(false, "ui/table/hooks.gd: _shown_pts() is a placeholder; ui/table/turn_board.gd must override it (called from shared, turn_seats)")
	return 0


@warning_ignore("unused_parameter")
func _shown_purg(i: int) -> bool:
	push_error("ui/table/hooks.gd: _shown_purg() is a placeholder; ui/table/turn_board.gd must override it (called from turn_seats)")
	assert(false, "ui/table/hooks.gd: _shown_purg() is a placeholder; ui/table/turn_board.gd must override it (called from turn_seats)")
	return false


@warning_ignore("unused_parameter")
func _reveal_now(gen: int) -> void:
	push_error("ui/table/hooks.gd: _reveal_now() is a placeholder; ui/table/turn_board.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _reveal_now() is a placeholder; ui/table/turn_board.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _chosen_glow(b: Button) -> void:
	push_error("ui/table/hooks.gd: _chosen_glow() is a placeholder; ui/table/turn_board.gd must override it (called from pages)")
	assert(false, "ui/table/hooks.gd: _chosen_glow() is a placeholder; ui/table/turn_board.gd must override it (called from pages)")


@warning_ignore("unused_parameter")
func _rival_die(i: int, faces: Array, j: int, rolled_in: int, dpt: float, dpx := -1) -> Control:
	push_error("ui/table/hooks.gd: _rival_die() is a placeholder; ui/table/turn_board.gd must override it (called from cards)")
	assert(false, "ui/table/hooks.gd: _rival_die() is a placeholder; ui/table/turn_board.gd must override it (called from cards)")
	return null


func _read_reduce_motion() -> void:
	push_error("ui/table/hooks.gd: _read_reduce_motion() is a placeholder; ui/table/turn_board.gd must override it (called from menus, shared)")
	assert(false, "ui/table/hooks.gd: _read_reduce_motion() is a placeholder; ui/table/turn_board.gd must override it (called from menus, shared)")


func _cue_update() -> void:
	push_error("ui/table/hooks.gd: _cue_update() is a placeholder; ui/table/turn_board.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _cue_update() is a placeholder; ui/table/turn_board.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _ink_v(t: String, f: Font, fs: int) -> Vector2:
	push_error("ui/table/hooks.gd: _ink_v() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _ink_v() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")
	return Vector2.ZERO


@warning_ignore("unused_parameter")
func _center_tag_ink(l: Label, hpt: float, base: Font, top_em: float, bot_em: float, rim_pt: float) -> void:
	push_error("ui/table/hooks.gd: _center_tag_ink() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _center_tag_ink() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")


func _place_arrow() -> void:
	push_error("ui/table/hooks.gd: _place_arrow() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _place_arrow() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")


func _arrow_words() -> Array:
	push_error("ui/table/hooks.gd: _arrow_words() is a placeholder; ui/table/turn_seats.gd must override it (called from cpu_practice, moment_play)")
	assert(false, "ui/table/hooks.gd: _arrow_words() is a placeholder; ui/table/turn_seats.gd must override it (called from cpu_practice, moment_play)")
	return []


@warning_ignore("unused_parameter")
func _text_ink(base: Font, trims: Array, size_pt: float, row_pt: float, chars: String) -> Array:
	push_error("ui/table/hooks.gd: _text_ink() is a placeholder; ui/table/turn_board.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _text_ink() is a placeholder; ui/table/turn_board.gd must override it (called from moment_play)")
	return []


@warning_ignore("unused_parameter")
func _ink_rows(font: Font, size_px: int, txt: String) -> Vector2:
	push_error("ui/table/hooks.gd: _ink_rows() is a placeholder; ui/table/turn_seats.gd must override it (called from cards, moment_play)")
	assert(false, "ui/table/hooks.gd: _ink_rows() is a placeholder; ui/table/turn_seats.gd must override it (called from cards, moment_play)")
	return Vector2.ZERO


@warning_ignore("unused_parameter")
func _ink_span(font: Font, txt: String, size_px: int) -> Vector3:
	push_error("ui/table/hooks.gd: _ink_span() is a placeholder; ui/table/turn_seats.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _ink_span() is a placeholder; ui/table/turn_seats.gd must override it (called from moment_play)")
	return Vector3.ZERO


@warning_ignore("unused_parameter")
func _toll_take() -> Control:
	push_error("ui/table/hooks.gd: _toll_take() is a placeholder; ui/table/turn_seats.gd must override it (called from menus)")
	assert(false, "ui/table/hooks.gd: _toll_take() is a placeholder; ui/table/turn_seats.gd must override it (called from menus)")
	return null


@warning_ignore("unused_parameter")
func _toll_leave(row: Control, how: String) -> void:
	push_error("ui/table/hooks.gd: _toll_leave() is a placeholder; ui/table/turn_seats.gd must override it (called from menus)")
	assert(false, "ui/table/hooks.gd: _toll_leave() is a placeholder; ui/table/turn_seats.gd must override it (called from menus)")


@warning_ignore("unused_parameter")
func _table_clear(u: float) -> void:
	push_error("ui/table/hooks.gd: _table_clear() is a placeholder; ui/table/turn_seats.gd must override it (called from master)")
	assert(false, "ui/table/hooks.gd: _table_clear() is a placeholder; ui/table/turn_seats.gd must override it (called from master)")


@warning_ignore("unused_parameter")
func _die_v2(face: int, d: int, label: String) -> Control:
	push_error("ui/table/hooks.gd: _die_v2() is a placeholder; ui/table/turn_seats.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _die_v2() is a placeholder; ui/table/turn_seats.gd must override it (called from shared)")
	return null


@warning_ignore("unused_parameter")
func free_reason(key: String) -> String:
	push_error("ui/table/hooks.gd: free_reason() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: free_reason() is a placeholder; ui/table/turn_seats.gd must override it (called from turn_dice)")
	return ""


@warning_ignore("unused_parameter")
func frame_words_px(w_px: float, h_px: float) -> float:
	push_error("ui/table/hooks.gd: frame_words_px() is a placeholder; ui/table/turn_seats.gd must override it (called from cards, pages)")
	assert(false, "ui/table/hooks.gd: frame_words_px() is a placeholder; ui/table/turn_seats.gd must override it (called from cards, pages)")
	return 0.0


func _under_bar() -> float:
	push_error("ui/table/hooks.gd: _under_bar() is a placeholder; ui/table/turn_seats.gd must override it (called from cards)")
	assert(false, "ui/table/hooks.gd: _under_bar() is a placeholder; ui/table/turn_seats.gd must override it (called from cards)")
	return 0.0


@warning_ignore("unused_parameter")
func loan_words(n: int, whose := "your") -> String:
	push_error("ui/table/hooks.gd: loan_words() is a placeholder; ui/table/turn_seats.gd must override it (called from cards, menus, shared, turn_dice)")
	assert(false, "ui/table/hooks.gd: loan_words() is a placeholder; ui/table/turn_seats.gd must override it (called from cards, menus, shared, turn_dice)")
	return ""


@warning_ignore("unused_parameter")
func _news(i: int, entry) -> void:
	push_error("ui/table/hooks.gd: _news() is a placeholder; ui/table/pages.gd must override it (called from menus, shared)")
	assert(false, "ui/table/hooks.gd: _news() is a placeholder; ui/table/pages.gd must override it (called from menus, shared)")


@warning_ignore("unused_parameter")
func news_hit(by: int, k: String, r: Dictionary, i: int, change: String) -> Dictionary:
	push_error("ui/table/hooks.gd: news_hit() is a placeholder; ui/table/pages.gd must override it (called from menus)")
	assert(false, "ui/table/hooks.gd: news_hit() is a placeholder; ui/table/pages.gd must override it (called from menus)")
	return {}


@warning_ignore("unused_parameter")
func _page_pass(seat: int, sub: String, key: String, label: String, then: Callable, lines: Array = []) -> void:
	push_error("ui/table/hooks.gd: _page_pass() is a placeholder; ui/table/pages.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _page_pass() is a placeholder; ui/table/pages.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func _ledger_rule(col: Color, hpt: float) -> ColorRect:
	push_error("ui/table/hooks.gd: _ledger_rule() is a placeholder; ui/table/cards.gd must override it (called from pages)")
	assert(false, "ui/table/hooks.gd: _ledger_rule() is a placeholder; ui/table/cards.gd must override it (called from pages)")
	return null


@warning_ignore("unused_parameter")
func spark_named(i: int) -> int:
	push_error("ui/table/hooks.gd: spark_named() is a placeholder; ui/table/cards.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: spark_named() is a placeholder; ui/table/cards.gd must override it (called from turn_dice)")
	return 0


@warning_ignore("unused_parameter")
func _skippable(tw: Tween, full := false) -> Tween:
	push_error("ui/table/hooks.gd: _skippable() is a placeholder; ui/table/moment_play.gd must override it (called from master, turn_dice)")
	assert(false, "ui/table/hooks.gd: _skippable() is a placeholder; ui/table/moment_play.gd must override it (called from master, turn_dice)")
	return null


func _look_due() -> bool:
	push_error("ui/table/hooks.gd: _look_due() is a placeholder; ui/table/final_look.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _look_due() is a placeholder; ui/table/final_look.gd must override it (called from moment_play)")
	return false


func moment_busy() -> bool:
	push_error("ui/table/hooks.gd: moment_busy() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice)")
	assert(false, "ui/table/hooks.gd: moment_busy() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice)")
	return false


func cpu_turn() -> bool:
	push_error("ui/table/hooks.gd: cpu_turn() is a placeholder; ui/table/cpu_practice.gd must override it (called from menus, shared)")
	assert(false, "ui/table/hooks.gd: cpu_turn() is a placeholder; ui/table/cpu_practice.gd must override it (called from menus, shared)")
	return false


func person_acting() -> bool:
	push_error("ui/table/hooks.gd: person_acting() is a placeholder; ui/table/cpu_practice.gd must override it (called from menus)")
	assert(false, "ui/table/hooks.gd: person_acting() is a placeholder; ui/table/cpu_practice.gd must override it (called from menus)")
	return false


func _ensure_cpu_play() -> void:
	push_error("ui/table/hooks.gd: _ensure_cpu_play() is a placeholder; ui/table/cpu_practice.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _ensure_cpu_play() is a placeholder; ui/table/cpu_practice.gd must override it (called from shared)")


@warning_ignore("unused_parameter")
func start_practice(got := {}) -> void:
	push_error("ui/table/hooks.gd: start_practice() is a placeholder; ui/table/cpu_practice.gd must override it (called from menus)")
	assert(false, "ui/table/hooks.gd: start_practice() is a placeholder; ui/table/cpu_practice.gd must override it (called from menus)")


func _tip_check() -> void:
	push_error("ui/table/hooks.gd: _tip_check() is a placeholder; ui/table/cpu_practice.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _tip_check() is a placeholder; ui/table/cpu_practice.gd must override it (called from shared)")


func _awaken_on() -> bool:
	push_error("ui/table/hooks.gd: _awaken_on() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice, master)")
	assert(false, "ui/table/hooks.gd: _awaken_on() is a placeholder; ui/table/moment_play.gd must override it (called from cpu_practice, master)")
	return false


@warning_ignore("unused_parameter")
func _hit_start(i: int, change: int, delay := 0.0) -> void:
	push_error("ui/table/hooks.gd: _hit_start() is a placeholder; ui/table/moment_play.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _hit_start() is a placeholder; ui/table/moment_play.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _cross_start(w: int, pts: int, at: float) -> void:
	push_error("ui/table/hooks.gd: _cross_start() is a placeholder; ui/table/moment_play.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _cross_start() is a placeholder; ui/table/moment_play.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _cross_dies(w: int, pts: int) -> void:
	push_error("ui/table/hooks.gd: _cross_dies() is a placeholder; ui/table/dying_room.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _cross_dies() is a placeholder; ui/table/dying_room.gd must override it (called from moment_play)")


func _room_lives() -> bool:
	push_error("ui/table/hooks.gd: _room_lives() is a placeholder; ui/table/final_look.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _room_lives() is a placeholder; ui/table/final_look.gd must override it (called from moment_play)")
	return false


func _over_next() -> int:
	push_error("ui/table/hooks.gd: _over_next() is a placeholder; ui/table/overtake.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _over_next() is a placeholder; ui/table/overtake.gd must override it (called from turn_dice)")
	return -1


@warning_ignore("unused_parameter")
func _reach_start(w: int, pts: int, at: float) -> void:
	push_error("ui/table/hooks.gd: _reach_start() is a placeholder; ui/table/overtake.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _reach_start() is a placeholder; ui/table/overtake.gd must override it (called from turn_dice)")


func _open_dies() -> void:
	push_error("ui/table/hooks.gd: _open_dies() is a placeholder; ui/table/dying_room.gd must override it (called from moment_play)")
	assert(false, "ui/table/hooks.gd: _open_dies() is a placeholder; ui/table/dying_room.gd must override it (called from moment_play)")


@warning_ignore("unused_parameter")
func _escape_start(at: float, wait: float) -> void:
	push_error("ui/table/hooks.gd: _escape_start() is a placeholder; ui/table/moment_play.gd must override it (called from master)")
	assert(false, "ui/table/hooks.gd: _escape_start() is a placeholder; ui/table/moment_play.gd must override it (called from master)")


@warning_ignore("unused_parameter")
func _master_rise(m: Control, at: float, smoke := true) -> void:
	push_error("ui/table/hooks.gd: _master_rise() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _master_rise() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _master_laugh(m: Control, at: float) -> void:
	push_error("ui/table/hooks.gd: _master_laugh() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _master_laugh() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _master_free(m: Control) -> void:
	push_error("ui/table/hooks.gd: _master_free() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _master_free() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")


@warning_ignore("unused_parameter")
func _held_alpha(i: int) -> float:
	push_error("ui/table/hooks.gd: _held_alpha() is a placeholder; ui/table/master.gd must override it (called from shared)")
	assert(false, "ui/table/hooks.gd: _held_alpha() is a placeholder; ui/table/master.gd must override it (called from shared)")
	return 0.0


func purg_full() -> bool:
	push_error("ui/table/hooks.gd: purg_full() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: purg_full() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")
	return false


@warning_ignore("unused_parameter")
func _master_grow(m: Control, at: float) -> void:
	push_error("ui/table/hooks.gd: _master_grow() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")
	assert(false, "ui/table/hooks.gd: _master_grow() is a placeholder; ui/table/master.gd must override it (called from turn_dice)")

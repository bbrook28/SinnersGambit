## The final round's look, Danse Macabre: the room dead while somebody holds 1000 or more (Ben, 2026-12-26: "an ashen version
## that's more "dead" for the final round"). The leader keeps their color, with roses on their window and a light behind it;
## every other portrait is gray, and chained while its player is in Purgatory.
## This file says when the look shows. The look on the screen is a stored value (look_on, look_lead) that every page build
## reads; it is never saved, since it follows from the match. It is chosen:
## - for a new page as it is built (a turn, a pass, a resumed or a new match), and at once when nothing may move;
## - on a page already up, once nothing is playing on it: the roll and its count have landed, a hit has counted down, the
##   Master has gone. (The crossing of 1000 has its own way in: ui/table/dying_room.gd; so has the last turn of a player
##   who is handed the phone: _room_lives.) Then the page is repainted where it stands, with nothing rebuilt or
##   played again, under the last frame fading out (Ben's card "Plain fade (Recommended)", 2026-12-28).
## Drawing it: _wall_look, _felt_look and _window_look (turn_board.gd), Kit.Piece.worn (the painted pieces), and the layers below.
## A new leader has a moment of their own: ui/table/overtake.gd.
## Chain: ... turn_board -> page_change -> final_look -> dying_room -> overtake; ui/table_screen.gd is the last link.
extends "res://ui/table/page_change.gd"


## The look the match asks for now: [is it the final round's, who leads]. Not on the win page (still Ben's to decide), under
## the main menu or on setup, nor while the crossing of 1000 plays.
func look_wanted() -> Array:
	if s == null or s.phase == Rules.OVER or cross_hold or not view in ["turn", "handover"]:
		return [false, []]
	if (main_menu != null and main_menu.visible) or (howto != null and howto.visible):
		return [false, []]
	var w := Rules.final_leader(s)
	if w < 0 or _room_lives():
		return [false, []]
	var tied := Rules.final_draw(s)
	return [true, tied if not tied.is_empty() else [w]]


## The last turn of a player who is handed the phone opens in the everyday room, and so does the pass page before it; the
## room dies in front of them once DANSE MACABRE has opened the turn (_open_dies). Ben, 2026-12-29: "Other players should see
## the decay too"; his cards "Their card, then decay (Recommended)" and "Each person handed the phone (Recommended)": not a
## computer player's turn, nor the only person's at the table, who saw the crossing. The practice hands no phone over.
func _room_lives() -> bool:
	return animate and practice == null and s.phase == Rules.FATE and room_dead_turn != s.turn_count \
		and not s.seats[s.turn].cpu and lone_human() != s.turn


func _look_waits() -> bool:
	return look_wanted() != [look_on, look_lead]


## Nothing plays on the page, so a change of the look covers nothing up. The Master who has taken a player stays until the
## turn ends: the next page then has the new look.
func _look_can() -> bool:
	return is_inside_tree() and page != null and is_instance_valid(page) and not change_dark and not (change_pic != null and change_pic.visible) \
		and not _moment_runs() and not moment_playing() and not purg_full()


## The look changes at the next frame: a computer player and the practice's next card wait for it (moment_busy).
func _look_due() -> bool:
	return animate and _look_waits() and _look_can()


func _look_set(want: Array) -> void:
	look_on = want[0]
	look_lead = want[1]
	Kit.Piece.ashen = look_on


func _build_view() -> void:
	var now := [s, view, s.turn_count, s.phase == Rules.OVER, main_menu != null and main_menu.visible, howto != null and howto.visible]
	if not animate or now != look_page:
		_look_set(look_wanted())
	look_page = now
	Kit.Piece.ashen = look_on
	super._build_view()


func _process(d: float) -> void:
	super._process(d)
	if _look_due():
		_look_change()


## The page that is up takes the look the match asks for.
func _look_change() -> void:
	_change_end()
	var pic := _take_picture()
	_look_set(look_wanted())
	_look_paint()
	if pic:
		_fade_picture(LOOK_FADE_S)
		moment_tweens.append(change_tw)


## Repaints what is on the screen, the cards over the page too.
func _look_paint() -> void:
	pt_on = true
	for n in find_children("*", "Control", true, false):
		if n is _BoardLight:
			_wall_look(n.material)
		n.queue_redraw()   # the painted pieces ask Kit.Piece.worn as they are drawn
	if v2_on:
		var fill: ColorRect = table_node.get_children().filter(func(c): return c.has_meta("surface_art"))[0]
		_felt_look(fill, table_node.get_children().filter(func(c): return c.has_meta("felt_frame"))[0])
		for i in s.seats.size():
			_window_look(i, panels[i].window)
		_look_leaders()
	pt_on = false
	_table_live_sync()

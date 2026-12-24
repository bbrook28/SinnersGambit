## Step 1: 2, 3 or 4 players pass one phone (rules: docs/step1-rules.md, in game/).
## The screen as built is layout v2 (docs/layout-v2.md): sizes are layout points (pt_k, px with pt_on, fpx) from the
## frames of _frames(); the turn screen (_page_turn: the seats, _seat_v2; the table, _table_v2; the hint; the tokens; the
## bottom button), the pass page (_page_pass), setup (_fill_howto), the Sin pick
## (_fill_pick), the win screen (_page_win) and the cards over them (the confirm, the Menu, the log, Test notes, a Sin's
## card, How to play). Every control is a piece of the painted kit (ui/kit.gd). The 0.28.0 pieces (_sin_window, _plate,
## _action_button, _primary, the result card) were deleted in Stage 7e; the levels (LEVELS) still size the pages drawn
## outside layout points. The match log (ui/match_log.gd) lists every move, newest first.
extends "res://ui/table/page_change.gd"

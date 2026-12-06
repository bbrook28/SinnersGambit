## Step 1: 2, 3 or 4 players pass one phone (rules: docs/step1-rules.md, in game/).
## 0.28.0 layout pass (Ben, 2026-11-29; the target is docs/layout-ref/*.png): the dice first, little to read, Sin windows in
## fixed slots. Sizes are points of a 390-wide screen scaled by width (px); three levels (LEVELS): normal, crowded (the
## windows shrink first) and small (a 375x667-shaped screen). Shared pieces, each built once: the Sin window (_sin_window),
## the die (_die), the plate (_plate), the action button (_action_button) and the primary button (_primary).
## Pages: the turn screen (_page_turn), the ability page (_view_ability: picking players, dice, the target's choice, the
## secret pick), pass the phone (_page_pass), and over them the result card, the confirm card, the Menu and the other cards.
## The Match log button (top, and on the winner screen) lists every move of the match, newest first (ui/match_log.gd).
extends Control

signal fed(sound: String, ms: int, db: float)   # a sound or a haptic was asked for (_feedback): the evidence tool writes a clip's sound track from it

const Rules = preload("res://game/rules.gd")
const Config = preload("res://game/config.gd")
const Sins = preload("res://game/sins.gd")
const MatchLog = preload("res://ui/match_log.gd")
const Version = preload("res://ui/version.gd")

const CINZEL_FILE := preload("res://assets/fonts/Cinzel.ttf")          # titles, names, scores, dice, short button labels
const GARAMOND_FILE := preload("res://assets/fonts/EBGaramond.ttf")    # every sentence and hint (OFL, added in 0.28.0)
const Room = preload("res://ui/room.gd")   # the main menu's picture: the room, drawn in its own viewport
const Kit = preload("res://ui/kit.gd")     # the painted kit: the one set of pieces every control, strip, plate and card is drawn from
const SinLive = preload("res://ui/sin_live.gd")   # the Sins' windows as living portraits (the Sin pick)
## The home screen's sounds. Dice poker's files, used as placeholders: listed for replacement before 1.0 in
## docs/standing-requirements.md (Ben, 2026-11-30).
const SFX := {"press": preload("res://assets/audio/press.wav"), "dice_roll": preload("res://assets/audio/dice_roll.wav"), "die_land": preload("res://assets/audio/die_land.wav")}
const PRESS_BUZZ_MS := 10   # the haptic on a touch down
const THROW_BUZZ_MS := 25   # ... and as the dice lift, on Play's release

# Colours (Ben, 2026-11-29). Every text colour passes 4.5:1 on BG and PANEL; oxblood is for frames and fills only (2.9:1
# as text), so red words use RED_TEXT (5.7:1).
const BG := Color("15121a")
const PANEL := Color("231c24")
# The text inks are the kit's (ui/kit.gd, "The text styles"; Stage 7c): these names are kept for the code that uses them.
const BONE := Kit.BONE
const GOLD := Kit.GOLD
const OXBLOOD := Color("a8383c")
const MUTED := Kit.MUTED              # warm muted (it was the gray b9b0a6 until Stage 7c)
const OFF := Color("958d8a")          # disabled text
const RED_TEXT := Color("e06a62")
const PURG := Color("6a2226")         # the dark red of a plate or frame in Purgatory
const LINE := Color("4a3f48")         # the outline of an off button or an unrolled die
const DARK := BG                      # words on gold
const TEXT := BONE                    # older names, kept for the cards
const DIM := MUTED
const BAD := RED_TEXT
const SEAT_COLORS := Kit.SEATS        # rose, sapphire, emerald, amethyst (Stage 7c; no seat is gold)
## Layout v2 colours (docs/layout-v2.md): one job each.
const TABLE_FILL := Color("241b22")   # the table surface placeholder
const TABLE_RIM := Color("3b2c35")    # the table's edge
const LINE2 := Color("6b5e68")        # outlines of tokens, Menu, Cancel; a non-scoring die's edge
const LEADER := Color("c9cfdb")       # the leader's crown and plate, nothing else
const TARGETABLE := Color("3fd6c1")   # a seat you can fire on
const BORROWED := Kit.BORROWED        # a borrowed or arriving die
const DANGER := Kit.DANGER            # Purgatory, a loss, an off-limits reason
## The main menu's lettering is painted pieces in the room (ui/room.gd, the ui_title, ui_play_label and link label
## slots; Ben, 2026-11-30). Only the version line is live text (Ben, 2026-11-30): EB Garamond at VERSION_PT, its color
## the kit's muted ink (Stage 7c; it was 9d8b70), which must be 4.5 : 1 or more against both the mean and the brightest
## of the painted table under it, at the three supported sizes and 430 x 932 (measured by tools/room_shots.gd:
## contrast.txt). A new table picture needs it measured again.
const VERSION_INK := Kit.MUTED
const VERSION_PT := 13.0

const W := 992           # the cards' content width (How to play, a Sin, the log, the picker, the menus): 16 points each side, as the turn screen
const SIZE_SMALL := 34   # the cards' text sizes, in pixels of the 1080-wide screen
const SIZE_NOTE := 34
const SIZE_TEXT := 40
const SIZE_NAME := 48
const SIZE_TITLE := 54
const SIZE_POINTS := 72
const BUTTON_H := 128
const TAG_SEP := "  ·  "
const MARGIN_TOP := 30   # the page's margins where the display has no safe-area inset
const MARGIN_BOTTOM := 24
## The three sizes of the turn screen, in points (u: the screen width the points are of). The largest that fits is used;
## a screen shaped like 375x667 starts at small.
const LEVELS := {
	"normal": {"zone": 48, "act": 52, "u": 390.0, "rival": Vector2(114, 146), "own": Vector2(112, 144), "die": 72, "die5": 56, "small_die": 22, "btn": 56,
		"score": 56, "plate": 28, "gap": 10, "pad": 14, "row": 132, "row_win": 76},
	"crowded": {"zone": 42, "act": 46, "u": 390.0, "rival": Vector2(88, 113), "own": Vector2(90, 115), "die": 72, "die5": 56, "small_die": 20, "btn": 52,
		"score": 42, "plate": 24, "gap": 8, "pad": 12, "row": 120, "row_win": 70},
	"small": {"zone": 42, "act": 44, "u": 375.0, "rival": Vector2(88, 113), "own": Vector2(72, 92), "die": 60, "die5": 52, "small_die": 18, "btn": 50,
		"score": 32, "plate": 22, "gap": 4, "pad": 6, "row": 108, "row_win": 62},
}
const OWN_MAX := 140.0       # the own window grows up to this wide where there is room (Ben, 2026-11-29)
const OWN_TEXT_MIN := 170.0  # ... keeping at least this for the text beside it
const GAP_MAX := 40.0        # no empty gap on the turn screen taller than this
const WINDOW_RATIO := 0.78   # width / height of the Sin window art (assets/art/runtime/sins/<sin>_window.png, 640x820)
## The How to play card: shown before the first turn of each match, and from the How to play button at any time.
const HOWTO := [
	"Reach 1000 and that round is the last: then the highest score of 1000 or more wins.",
	"On your turn, roll all your dice once. A 4, 5 or 6 scores 40, 50 or 60.",
	"If every die shows 1, 2 or 3 you are in Purgatory: no score, and your turn ends. On your next turn, one die showing 1, 2 or 3 gets you out.",
	"After rolling you can buy one die a turn for 50.",
	"Each Sin has two abilities. Tap a Sin's window to read them. The second opens at 350 points.",
	"One ability a turn, before or after you roll.",
	"Talk and make deals. Promises are not binding.",
	"Then pass the phone.",
]

## Transitions (Ben, 2026-11-28): only the look moves; every tap changes the match at once, as before. Off while still.
const ANIM_VIEW := 0.22    # a new view fades in
const ANIM_RISE := 24      # cards rise from this far below
const ANIM_DIE := 0.22     # a new die pops in
const ANIM_DIE_STEP := 0.06  # one die after another
const ANIM_POINTS := 0.35  # points count to the new total
const ANIM_FLASH := 0.5    # and flash gold (gained) or red (lost) back to plain
const ANIM_FLY := 0.5      # 0.30.0: a die flies to where it went (the pot, a tray, a window)
const ANIM_PURG_STEP := 0.15  # Purgatory: each low die lit red, one after another
const ANIM_CARD := 0.18    # a card (How to play, a Sin, the match log, the picker) fades in and rises

const SEAT_CHOICES := [2, 3, 4]   # the table sizes the How to play card offers
## The abilities that change what a roll scores, as the short name shown beside the score: "Glance +60".
const SHARE_NAMES := {"glance": "Glance", "hubris": "Hubris", "whisper": "Whisper", "drip": "Slow Drip"}
## Short names on buttons; full names on cards (Ben, 2026-11-29).
const SHORT := {"spark": "Spark", "strike": "Strike", "vig": "The Vig", "deal": "Cut a Deal", "whisper": "Whisper",
	"allure": "Allure", "glance": "Glance", "grasp": "Grasp", "hubris": "Hubris", "superiority": "Superiority",
	"feast": "Feast", "bite": "Bite", "drip": "Slow Drip", "aura": "Aura"}

static var still := false    # no transitions at all: set by the tests and the screenshot tool
static var test_notes := true   # ONE switch (on for now, Ben 2026-11-29): the Test notes button on the main menu and the pass-the-phone page; off for a release build
const NOTES_FILE := "res://docs/what-to-test.md"   # the testers' notes, bundled by the export's include_filter; also the TestFlight What to Test text (ios.yml)
static var fake_safe := false   # DEBUG switch (off): an iPhone's safe area on desktop (59 pt top, 34 pt bottom of a 393x852 pt screen), the unsafe zones drawn as red bars
static var fake_reduce := false   # DEBUG switch (off): the phone's Reduce Motion is on, from the first frame (the evidence tool's Reduce Motion clip)
## DEBUG (off): a named device's point size and safe area (DEVICES), for the tests and screenshots; the unsafe zones drawn red.
static var fake_device := ""
## Points and insets (top, bottom, left, right) of the devices the turn screen is laid out for (docs/layout-v2.md).
## Portrait only (Ben, 2026-11-29): no landscape sizes; an iPad window is tested in its portrait shapes.
const DEVICES := {
	"iphone": {"w": 393.0, "h": 852.0, "t": 59.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"se": {"w": 375.0, "h": 667.0, "t": 20.0, "b": 0.0, "l": 0.0, "r": 0.0},
	"iphone_max": {"w": 440.0, "h": 956.0, "t": 62.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone17": {"w": 402.0, "h": 874.0, "t": 62.0, "b": 34.0, "l": 0.0, "r": 0.0},
	"iphone15_max": {"w": 430.0, "h": 932.0, "t": 59.0, "b": 34.0, "l": 0.0, "r": 0.0},   # Ben's own phone: not a supported size, for the home screen's stills only (tools/room_shots.gd)
	"mini_p": {"w": 756.0, "h": 1158.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_p": {"w": 1032.0, "h": 1376.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_half": {"w": 688.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"pro_third": {"w": 459.0, "h": 1032.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"mini_half": {"w": 378.0, "h": 1158.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},
	"duo_folded": {"w": 466.0, "h": 678.0, "t": 0.0, "b": 0.0, "l": 0.0, "r": 84.0},   # insets not published: the 84 pt side rail of one third-party source
	"duo_open": {"w": 669.0, "h": 951.0, "t": 24.0, "b": 20.0, "l": 0.0, "r": 0.0},   # insets not published: an iPad's
}
## The supported sizes (Ben, 2026-11-29): everything must be right at these three; the others in DEVICES stay for the
## layout code but are out of the tests and captures.
const SUPPORTED := ["iphone", "iphone17", "iphone_max"]
static var real_art := true  # ONE switch (on by default, Ben 2026-11-29): the real window art (<sin>_window.png) in every Sin window slot; else a flat fill and the Sin's name
var animate := true          # transitions on; off while still or headless (_init)
var seen_view := ""          # the view at the last redraw: a new one fades in
var seen_cards := []         # which cards were up at the last redraw
var seen_menu := false       # the main menu was up at the last redraw
var seen_points := []        # a seat: the points shown at the last redraw
var seen_rolls := []         # a seat: the last roll shown at the last redraw
var counting := {}           # a seat: its points still counting to the new total (a Tween)
var seats := 4               # players in the next match: chosen on the How to play card before the first turn
var player_names: Array = ["", "", "", ""]   # typed on setup, up to NAME_MAX; "" is "Player n". Kept across matches
const NAME_MAX := 8   # Ben, 2026-11-29 (it was 10)
var fresh := true            # no turn has begun: the number of players can still be changed
var s                        # the match (game/state.gd)
var rng = null               # set before the screen enters the tree to script the dice; else random
var sins: Array = []         # set to fix the Sins; else dealt at random
var view := "handover"       # handover (pass the phone), turn (roll, swap, Gambit, turn over, winner), ability
var note := ""               # what the roll did, in a sentence (the log has it; the screen shows the short form, _roll_short)
var last_r := {}             # the turn player's last settled roll, as Rules returned it
var event := ""              # who did what to whom, in one line; the result card and the log show it
var act := {}                # the ability being set up: key, by (seat), args (the choices so far), back (the view to return to)
var btn := {}                # the buttons on screen now, by key (the test taps these)
var log = MatchLog.new()     # every move of this match
var shares: Array = []       # a seat: [what an ability added to their last roll ("Glance +60", or ""), points of it that last_score leaves out (Slow Drip)]
var roll_before := 0         # the turn player's points before their roll
var copied := ""             # the text Copy log last put on the clipboard
var dealt := false           # the table has been shown this match: the Sins are dealt or picked
var picking := false         # the players are picking their Sins, in seat order
var picks: Array = []        # the Sins picked so far: picks[i] is seat i's
var swap_refused: Array = [] # Lust's roll waiting to be scored: the swaps Whisper of Desire refuses, as [gave, got] faces
var result := {}             # what the result card shows: key, by, target, free, change, from, to, line, away

var cinzel: FontVariation     # Cinzel (600): titles, the top bar, the banner, short labels
var cinzel_bold: FontVariation   # Cinzel Bold (700): scores, plate scores, dice numbers, the big result number, player names, button labels
var garamond: FontVariation   # EB Garamond
var squeeze := false            # this turn's dice do not fit at the screen's level: one row, as large as the panel allows
## The tallest turn screen each level draws (5 dice each, the final round, Hubris armed, Purgatory's three lines), in
## points of that level's width; measured, 0.30.0 fix. A screen gets the largest level whose height holds it.
const LEVEL_NEED := {"normal": 825.0, "crowded": 717.0, "small": 620.0}
var level := "normal"        # the size of the turn screen now (LEVELS)
var own_w := 0.0             # the own window's width in points this redraw (0: the level's); grows to OWN_MAX where there is room
var extra_gap := 0.0         # pixels added to each gap of the turn screen: the spare height spread evenly
var own_win: Control         # the active panel's window and the text beside it (measured by _redraw)
var own_info: Control
var header: Label            # the top bar: ROUND 4 · GOAL 1000
var panels: Array = []       # one Dictionary of nodes a seat: window (sin), points, roll, tag (status), spark
var view_root: Control       # holds the page on screen now: rebuilt at every redraw
var page: Control            # the page on screen now (its minimum height is what it needs)
var orphans: Array = []      # seat tiles built but not on screen this redraw: freed at the next
var count_row: HBoxContainer # on the How to play card: how many players
var start_row: HBoxContainer # on the How to play card before the first turn: Deal them out, Pick Sins
var deal_btn: Button
var pick_btn: Button
var pick_card: Control       # the Sin picker, over everything
var pick_title: Label
var pick_list: VBoxContainer
var pick_back_btn: Button
var final_box: Control       # FINAL ROUND · BEAT 1040, under the top bar
var final_label: Label
# Menus (0.27.0): the main menu the app opens on, the Menu in a match, and a confirm before leaving a match.
var menu_first := false         # open on the main menu (ui/main.gd sets it; the tests start on the table)
var main_menu: Control          # the room (which draws the lettering), and over it Play's tap area, How to play, Last match, Test notes, the version
var room: Control               # the room (ui/room.gd): the main menu's first child, reaching the screen's edges
var menu_col: Control           # the main menu's tap areas and version, over the room
var press_slot := ""            # the tappable thing of the main menu under the finger now (its room slot); "" for none
var fx_n := 0                   # sounds and haptics asked for so far (the tests count them)
var fx_last: Array = []         # ... and the last: [sound, haptic ms]
var menu_version: Label         # the version, beneath the links
var menu_block: Control         # lies over the menu while the camera pushes in on Play: no second tap
var skip_tap := false           # a touch skipped the room's entrance: the rest of that touch, to its release, reaches nothing
var skip_downs := 0             # ... the pointer presses of that touch not yet released (a phone's touch and its emulated mouse press)
var intro_players: Array = []   # the entrance's sounds playing now (stopped when a touch skips it)
var game_menu: Control          # Restart match, Back to Sin selection, Main menu, How to play, Close
var confirm_card: Control       # "Restart match?" and the like: the destructive button, or Keep playing
var confirm_title: Label
var confirm_text: Label
var confirm_then: Callable      # what the confirm card's go-on button does
var confirm_yes_btn: Button
var confirm_no_btn: Button
var menu_btn: Button            # on the table: Menu
var menu_log_btn: Button        # "LAST MATCH" on the main menu
var sins_menu_btn: Button       # "Main menu" on Sin selection
var sins_log_btn: Button        # "Last match" on Sin selection
var side_row: HBoxContainer     # Sin selection: Main menu and Last match
var rules_page: Control         # How to play (Ben, 2026-11-29): its own page, one rule a card, over wherever it opened
var rules_i := 0                # the card shown
var rules_from := ""            # where it opened: setup, menu (the Menu, which comes back on Done) or main
var picked := false             # this match's Sins were picked (for the log's header and a restart)
var last_log = null             # the last finished or abandoned match's log, kept until a new match's first roll
var last_names: Array = []      # ... with its players' names
var last_points: Array = []     # ... and points at its end
var shown_log = null            # the log on the log card now: this match's, or the last match's
var confirm_from_menu := false  # the confirm card was asked from the Menu (Cancel goes back to it)
var notes_card: Control         # Test notes: docs/what-to-test.md on a centred card, scrollable, Close
var notes_scroll: ScrollContainer
var notes_list: VBoxContainer   # the notes as drawn: one child a heading, a label, a line or an item (meta "note")
var notes_shown: Array = []     # the items drawn, as notes_items gives them (the tests join them back into the file)
var notes_close_btn: Button
var flash := {}                 # 0.30.0: seat -> what the last ability did to them, shown on their window until the next tap
var flash_line := ""            # ... and its sentence, in the hint space over the rows
var result_seq := 0             # results shown so far (the tests read last_result)
var last_result := ""
var flies: Array = []           # dice to fly once the page is drawn: {from, to, face} ("pot", "tray", "seat<i>")
var seen_supply := -1           # the pot's count at the last redraw (it bumps when it changes)
var seen_purg := -1             # the turn whose Purgatory sequence has played
var pot_chip: Control           # the top bar's pot
var pot_label: Label
var tray: Control               # the active player's dice
var banner: Label               # PURGATORY in the active panel
var pick_sel := ""              # the Sin tapped on the pick screen, not yet taken
var arrivals: Array = []        # round 4: dice taken this turn that the taker rolls from next turn: {seat, from}
var returned := ""              # the pass page's line when a lent die went back at the end of the turn
var pick_sheet_title: Label
var pick_sheet: VBoxContainer
var take_btn: Button
var result_card: Control        # after every ability: who used what on whom and what changed; tap to continue
var result_title: Label
var result_text: Label          # the one line of what happened
var result_changes: Label       # "880 → 830"
var result_btn: Button
var final_seen := ""            # the final round's leader and score last written in the match log
var title: Label             # the page's heading: the hint line on the turn screen, the title of a page
var text: Label              # the line under it: the roll's short note on the turn screen, the instruction on a page
var buttons: Control         # the page's buttons at the bottom
var safe_l := 0.0              # the safe area's insets, in viewport units (_apply_safe): this whole screen sits inside them,
var safe_t := 0.0              # ... and only the backgrounds and dimmers (bleeds) reach out under the status bar and home bar
var safe_r := 0.0
var safe_b := 0.0
var safe_set := false          # the insets have been applied once (a screen with none is never moved)
var bleeds: Array = []         # the fills that reach the screen's edges
var safe_bars: CanvasLayer     # fake_safe: the unsafe zones in translucent red
var page_top := MARGIN_TOP   # the page's margins inside the safe area
var page_bottom := MARGIN_BOTTOM
var howto: Control           # the How to play card, over everything
var help_btn: Button
var sin_card: Control        # a Sin's two abilities, over everything
var sin_title: Label
var sin_text: Label
var close_btn: Button
var log_btn: Button
var log_card: Control        # the match log, over everything
var log_list: VBoxContainer
var copy_btn: Button
var log_close_btn: Button


func _init() -> void:
	animate = not still and DisplayServer.get_name() != "headless"
	cinzel = FontVariation.new()
	cinzel.base_font = CINZEL_FILE
	# the weight axis by its tag number: Godot ignores the "wght" name as a key, and the font then draws at 400
	var wght := TextServerManager.get_primary_interface().name_to_tag("wght")
	cinzel.variation_opentype = {wght: 600}
	cinzel_bold = FontVariation.new()
	cinzel_bold.base_font = CINZEL_FILE
	cinzel_bold.variation_opentype = {wght: 700}
	garamond = FontVariation.new()
	garamond.base_font = GARAMOND_FILE


func _ready() -> void:
	_read_reduce_motion()
	_build()
	resized.connect(func(): if s != null: _refresh())
	resized.connect(_place_bars)
	get_viewport().size_changed.connect(_apply_safe)
	if get_parent() is Control:
		get_parent().resized.connect(_apply_safe)   # a holder that changes shape (a split window, the tests) is a resize too
	_apply_safe()
	_apply_safe.call_deferred()   # a phone may report its safe area only once the window is up
	new_match()
	if menu_first:
		main_menu.visible = true
		_refresh()


func new_match(chosen: Array = [], card := true, was_picked := false) -> void:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	# Fixed Sins (tests, screenshots) are used seat by seat; with too few for the table they are dealt at random.
	var fixed: Array = sins.slice(0, seats) if sins.size() >= seats else []
	if chosen.size() == seats:
		fixed = chosen
	s = Rules.new_match(Config.merged({"seats": seats}), rng, fixed)
	fresh = true
	panels = []
	last_r = {}
	result = {}
	log = MatchLog.new()
	picked = was_picked or (chosen.size() == seats and card)
	_log_header(picked)
	shares = []
	copied = ""
	final_seen = ""
	seen_points = []
	seen_rolls = []
	for t in counting.values():
		if t.is_valid():
			t.kill()
	counting = {}
	news = []
	for i in seats:
		shares.append(["", 0])
		news.append([])
	view = "handover"
	note = ""
	event = ""
	act = {}
	picking = false
	picks = []
	swap_refused = []
	howto.visible = card and chosen.size() != seats
	dealt = not howto.visible
	sin_card.visible = false
	log_card.visible = false
	game_menu.visible = false
	confirm_card.visible = false
	result_card.visible = false
	rules_page.visible = false
	_refresh()


# ---- the match log

## A move by a seat, with what it did to that seat's points since before. snap: every seat's points before the move;
## any other player whose points changed goes in the same bracket.
func _log(seat: int, words: String, before: int, snap := []) -> void:
	log.add(s.round_number, who(seat), words, s.seats[seat].points - before, s.seats[seat].points, _others_changed(seat, snap))


## [[name, change, total], ...] for each seat but this one whose points differ from snap.
func _others_changed(seat: int, snap: Array) -> Array:
	var out := []
	for i in snap.size():
		if i != seat and s.seats[i].points != snap[i]:
			out.append([seat_name(i), s.seats[i].points - snap[i], s.seats[i].points])
	return out


## Every seat's points now.
func _points() -> Array:
	return s.seats.map(func(q): return q.points)


## The log's first line: "Sinners' Gambit 0.25.0, 4 players, Sins picked: P1 Wrath, P2 Lust, P3 Gluttony, P4 Pride".
func _log_header(picked: bool) -> void:
	var names := []
	for i in s.seats.size():
		names.append("%s %s" % [seat_tag(i), sin_name(i) if s.seats[i].sin != "" else "no Sin"])
	log.header = "Sinners' Gambit %s, %d players, Sins %s: %s" % [Version.VERSION, s.seats.size(), "picked" if picked else "dealt", ", ".join(names)]


## An ability changed what this roll scored: count it, show it beside the score, and return the words for the log.
func _share(seat: int, key: String, points: int, unscored := 0) -> String:
	var words := "%s %s" % [SHARE_NAMES[key], MatchLog.signed(points)]
	shares[seat] = [words, unscored]
	log.count(seat, Sins.ability_name(key), points)
	return ", " + words


## The settled roll of the player whose turn it is. whisper: what Lust's swap added to it (null: no swap).
func _log_roll(r: Dictionary, whisper = null) -> void:
	var seat: int = s.turn
	var cfg: Dictionary = s.cfg
	var words := "rolled %s, scored %d" % [faces_text(r.faces), r.scored]
	var low := Rules.lows(cfg, r.faces)
	if whisper != null:
		words += _share(seat, "whisper", whisper)
	if r.get("glance", 0) > 0:
		words += _share(seat, "glance", 0 if r.purgatory else Rules.face_score(cfg, r.glance))
	if r.get("hubris", "") == "won":
		words += _share(seat, "hubris", r.scored - Rules.score(cfg, r.faces))
	elif r.get("hubris", "") == "lost":
		words += _share(seat, "hubris", -Rules.score(cfg, r.faces))
	if r.get("drip", false):
		words += _share(seat, "drip", int(cfg.drip_gain), int(cfg.drip_gain))
	if r.get("aura", false):
		words += ", Lethargic Aura (one die rolled twice, the lower kept)"
	if r.escaped:
		words += ", out of Purgatory"
	elif r.purgatory and low < r.faces.size():
		words += ", stays in Purgatory"
	elif r.purgatory:
		words += ", into Purgatory"
	_log(seat, words, roll_before)


func _on_log() -> void:
	shown_log = log
	log_card.visible = true
	_raise(log_card)
	copy_words = "Copy log"
	_refresh()


## The last finished or abandoned match's log, from the main menu or Sin selection.
func _on_last_log() -> void:
	if last_log == null:
		return
	shown_log = last_log
	log_card.visible = true
	_raise(log_card)
	copy_words = "Copy log"
	_refresh()


## Keep this match's log as the last match's, if anything happened: at the end of a match, and on leaving one.
func _keep_log() -> void:
	if log.entries.is_empty():
		return
	last_log = log
	last_names = []
	last_points = []
	for i in s.seats.size():
		last_names.append(who(i))
		last_points.append(s.seats[i].points)


## A card drawn above the others (the log over the main menu, How to play over the Menu).
func _raise(card: Control) -> void:
	move_child(card, get_child_count() - 1)


func _on_close_log() -> void:
	log_card.visible = false
	_refresh()


## The whole match as plain text, to the clipboard.
func _on_copy_log() -> void:
	var names := []
	var points := []
	for i in s.seats.size():
		names.append(who(i))
		points.append(s.seats[i].points)
	var lg = log
	if shown_log != null and shown_log != log:
		lg = shown_log
		names = last_names
		points = last_points
	copied = lg.copy_text(names, points)
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(copied)
		copy_words = "Copied"
	else:
		copy_words = "No clipboard here"
	if copy_btn != null and is_instance_valid(copy_btn):
		copy_btn.text = copy_words


## Has the player used this ability for this turn? (Spark of Rage: for this round.)
func spent(p, key: String) -> bool:
	return p.used.has(key) or (key == "spark" and p.spark_used)


# ---- names and sentences

func seat_name(i: int) -> String:
	var n: String = str(player_names[i]).strip_edges() if i >= 0 and i < player_names.size() else ""
	return n if n != "" else "Player %d" % (i + 1)


## The short tag where "P1" is used: a typed name's first 3 letters in capitals, else Pn. When two players' tags would
## match, both become 2 letters and the seat number (BE1, BE2; Ben, 2026-11-29).
func seat_tag(i: int) -> String:
	var mine := _tag3(i)
	if mine == "":
		return "P%d" % (i + 1)
	var seats_n: int = s.seats.size() if s != null else player_names.size()
	for j in seats_n:
		if j != i and _tag3(j) == mine:
			return mine.left(2) + str(i + 1)
	return mine


func _tag3(i: int) -> String:
	var n: String = str(player_names[i]).strip_edges().replace(" ", "") if i >= 0 and i < player_names.size() else ""
	return n.left(3).to_upper()


## A name, or words holding one, drawn in Cinzel Bold no wider than max_px (Ben, 2026-11-29): from pts its size steps
## down 1 point at a time until it fits, never under 13, so a name never widens the page or moves anything else.
## c is a Label (its font and size are set) or a Button. Returns true if it fits.
func _fit_name(c: Control, pts: float, max_px: float) -> bool:
	var words: String = c.text
	var p := pts
	while p > 13.0 and _cinzel_w(words, p) > max_px:
		p -= 1.0
	var fs := fpx(p)
	if c is Label:
		c.add_theme_font_override("font", _tight(cinzel_bold, fs, 0.2, 0.25))
	else:
		c.add_theme_font_override("font", cinzel_bold)
	c.add_theme_font_size_override("font_size", fs)
	c.set_meta("name_max_px", max_px)
	return _cinzel_w(words, p) <= max_px


func _cinzel_w(words: String, p: float) -> float:
	var w := 0.0
	for ln in words.split("\n"):
		w = maxf(w, cinzel_bold.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(p)).x)
	return w


func sin_name(i: int) -> String:
	return str(s.seats[i].sin).capitalize()


## "Player 1 (Wrath)".
func who(i: int) -> String:
	if s.seats[i].sin == "":
		return seat_name(i)
	return "%s (%s)" % [seat_name(i), sin_name(i)]


## The dice a seat will have on its next turn, as far as is already decided: a die it holds on loan that is not fresh
## with 1 turn left goes back at the end of this turn, and a die it lent that is not fresh with 1 turn left comes home
## at the end of the taker's turn, which comes first (game/rules.gd, pass_turn). Dice taken from it before then
## (Strike, Deal, Allure on another's turn) cannot be known yet.
func next_dice(i: int) -> int:
	var n: int = s.seats[i].dice
	for l in s.loans:
		if l.fresh or int(l.left) > 1:
			continue
		if l.taker == i:
			n -= 1
		elif l.owner == i:
			n += 1
	return n


func dice_text(n: int) -> String:
	return "1 die" if n == 1 else "%d dice" % n


func rounds_text(n: int) -> String:
	return "1 full round" if n == 1 else "%d full rounds" % n


## The short reason on a die Whisper of Desire will not swap: "to 1000".
func cross_mark() -> String:
	return "to %d" % int(s.cfg.win)


## The swaps Whisper of Desire refuses this seat now because they would be what takes them to the goal, as [gave, got]
## faces, each pair once. copy: through Jealous Grasp, after scoring.
func refused_swaps(seat: int, copy: bool) -> Array:
	var out := []
	for pr in Rules.whisper_pairs(s, seat):
		var pair := [s.seats[seat].last_roll[pr[0]], s.seats[pr[1]].last_roll[pr[2]]]
		if not out.has(pair) and Rules.whisper_crosses(s, seat, pair[0], pair[1], copy):
			out.append(pair)
	return out


## Refused swaps go in the match log, and come back as a sentence for the screen ("" if there were none).
## total: the seat's points before the roll or the copy.
func _log_refused(seat: int, pairs: Array, total: int) -> String:
	if pairs.is_empty():
		return ""
	# one part a die given, with every die it was refused for: "a 2 for a 6 or 5"
	var by_gave := {}
	for p in pairs:
		if not by_gave.has(p[0]):
			by_gave[p[0]] = []
		by_gave[p[0]].append(str(p[1]))
	var parts := []
	for gave in by_gave:
		parts.append("a %d for a %s" % [gave, " or ".join(by_gave[gave])])
	log.add(s.round_number, who(seat), "Whisper of Desire refused: %s. %s" % ["; ".join(parts), Rules.whisper_cross_text(s.cfg)], 0, total)
	return " Whisper of Desire refused some swaps. %s" % Rules.whisper_cross_text(s.cfg)


func faces_text(faces: Array) -> String:
	return ", ".join(faces.map(func(f): return str(f)))


## What the roll did, in words.
func roll_note(r: Dictionary) -> String:
	var faces := faces_text(r.faces)
	var low := Rules.lows(s.cfg, r.faces)
	var out := ""
	if r.escaped:
		out = "You rolled %s. %s showing 1, 2 or 3: you are out of Purgatory, and the roll scores %d." % [faces, dice_text(low).capitalize(), r.scored]
	elif r.purgatory and low < r.faces.size():
		out = "You rolled %s. No die showing 1, 2 or 3: you need one. You stay in Purgatory and score nothing." % faces
	elif r.purgatory and s.seats[s.turn].points >= int(s.cfg.win):
		out = "You rolled %s. Every die shows 1, 2 or 3: Purgatory. You score 0 and your turn ends. You cannot win while in Purgatory." % faces
	elif r.purgatory:
		out = "You rolled %s. Every die shows 1, 2 or 3: Purgatory. You score 0 and your turn ends. No buying or abilities until you are out." % faces
	else:
		out = "You rolled %s and scored %d." % [faces, r.scored]
	if r.get("glance", 0) > 0:
		out += " Green-Eyed Glance: the last die is the copied %d, not rolled." % r.glance
	if r.get("aura", false):
		out += " Lethargic Aura: your first die was rolled twice and the lower kept."
	if r.get("hubris", "") == "won":
		out += " Hubris: it beat %d, so the score includes %d more." % [r.beat, int(s.cfg.hubris_win_add)]
	elif r.get("hubris", "") == "lost":
		out += " Hubris: it did not beat %d, so the roll scores 0." % r.beat
	if r.get("drip", false):
		out += " Slow Drip: under %d, so %d more." % [int(s.cfg.drip_under), int(s.cfg.drip_gain)]
	return out


## Who did what to whom, from what Rules.use returned. key: the ability (a copy passes the copied one).
func event_line(r: Dictionary, key := "") -> String:
	if key == "":
		key = r.key
	var me := who(r.by)
	var ab := Sins.ability_name(key)
	var t: String = seat_name(r.target) if r.has("target") else ""
	var out := ""
	match key:
		"spark":
			out = "%s used %s on %s: a %d was rerolled and came up %d." % [me, ab, t, r.was, r.face]
			var change: int = r.change - r.lost
			if change < 0:
				out += " %s lost %d." % [t, -change]
			elif change > 0:
				out += " %s gained %d." % [t, change]
		"strike":
			if r.choice == "die":
				out = "%s used %s on %s, who chose to lend a die %s." % [me, ab, t, loan_words(int(s.cfg.strike_rounds), "their")]
			else:
				out = "%s used %s on %s, who chose to lose points: %d lost." % [me, ab, t, r.paid]
		"deal":
			if r.choice == "die":
				out = "%s used %s on %s, who chose to lend a die %s." % [me, ab, t, loan_words(int(s.cfg.deal_rounds), "their")]
			else:
				out = "%s used %s on %s, who chose to pay %d." % [me, ab, t, r.paid]
		"whisper":
			out = "%s used %s on %s: swapped a %d for their %d." % [me, ab, t, r.gave, r.got]
		"allure":
			var two: bool = r.a == r.by or r.b == r.by   # two players: Lust is one of the two
			if two:
				var them: int = r.b if r.a == r.by else r.a
				out = "%s used %s on %s: %s picked a %d and %s a %d." % [me, ab, seat_name(them), seat_name(r.a), r.face_a, seat_name(r.b), r.face_b]
			else:
				out = "%s used %s on %s and %s: they picked a %d and a %d." % [me, ab, seat_name(r.a), seat_name(r.b), r.face_a, r.face_b]
			if not r.match:
				out += " No match: the two dice swapped."
			elif r.take >= 0:
				out += " A match: %s took that die from %s, to keep." % [seat_name(r.by), seat_name(r.take)]
			elif two:
				out += " A match, but no one can go below %d dice: no die taken." % int(s.cfg.min_dice)
			else:
				out += " A match, but neither can go below %d dice: no die taken." % int(s.cfg.min_dice)
		"glance":
			out = "%s used %s: one die of the next roll is not rolled and shows %d, copied from %s." % [me, ab, r.face, t]
		"grasp":
			out = "%s paid for %s. %s" % [me, ab, event_line(r, r.copied)]
		"hubris":
			out = "%s declared %s: beat %d and the roll scores %d more; fail and it is 0." % [me, ab, r.beat, int(s.cfg.hubris_win_add)]
		"superiority":
			out = "%s armed %s: the first player to target them before their next turn loses %d." % [me, ab, int(s.cfg.superiority_loss)]
		"feast":
			out = "%s used %s: a %d went to the supply for %d points." % [me, ab, r.face, r.gain]
		"bite":
			out = "%s used %s on %s: stole %d." % [me, ab, t, r.stolen]
		"aura":
			out = "%s used %s on %s: on their next roll one die is rolled twice and the lower kept." % [me, ab, t]
		"drip":
			out = "%s copied %s: %d more." % [me, ab, r.gain]
	for p in r.get("superiority", []):
		out += " Superiority: %s lost %d for targeting %s." % [seat_name(r.by), int(s.cfg.superiority_loss), seat_name(p)]
	return out


## The seat that is Wrath, or -1.
func wrath_seat() -> int:
	for i in s.seats.size():
		if s.seats[i].sin == "wrath":
			return i
	return -1


## The ability whose choices are being asked for: the copied one under Jealous Grasp.
func act_key() -> String:
	return str(act.args.get("key", "grasp")) if act.key == "grasp" else str(act.key)


## The choices so far, as Rules.block and Rules.use take them.
func act_args(more := {}) -> Dictionary:
	var a: Dictionary = act.args.duplicate()
	a.merge(more, true)
	if act.by != s.turn:
		a["by"] = act.by
	return a


# ---- taps

func _on_ready() -> void:
	returned = ""
	if news.size() > s.turn:
		news[s.turn] = []   # seen: the list starts again from this turn
	view = "turn"
	fresh = false
	_refresh()


## The number of players, chosen on the How to play card before the first turn: a new match at that table size.
func _on_seats(n: int) -> void:
	if not fresh or not SEAT_CHOICES.has(n):
		return
	seats = n
	new_match()


## The one other player at a two-player table; -1 at a bigger one.
func only_other(seat: int) -> int:
	return 1 - seat if s.seats.size() == 2 else -1


func _on_help(from := "setup") -> void:
	rules_from = from
	rules_i = 0
	rules_page.visible = true
	_raise(rules_page)
	_refresh()


## How to play's Done: back where it was opened (the Menu opens again if it came from there).
func _on_rules_done() -> void:
	rules_page.visible = false
	if rules_from == "menu":
		game_menu.visible = true
		_raise(game_menu)
	_refresh()


## The next or the last card (a tap, a swipe, Next or Back).
func _on_rules_step(d: int) -> void:
	rules_i = clampi(rules_i + d, 0, HOWTO.size() - 1)
	_refresh()


## A tap on the card turns to the next one; a swipe left or right turns to the next or the last.
var rules_press := Vector2.INF


func _on_rules_card_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		rules_press = ev.position
		return
	if rules_press == Vector2.INF:
		return
	var dx: float = ev.position.x - rules_press.x
	rules_press = Vector2.INF
	if dx < -px(40):
		_on_rules_step(1)
	elif dx > px(40):
		_on_rules_step(-1)
	elif rules_i < HOWTO.size() - 1:
		_on_rules_step(1)


# ---- menus (0.27.0)

func _on_menu() -> void:
	game_menu.visible = true
	_raise(game_menu)
	_refresh()


## Test notes: the card over whatever is on screen; nothing in the match changes.
func _on_notes() -> void:
	notes_card.visible = true
	_raise(notes_card)
	_refresh()


func _on_notes_close() -> void:
	notes_card.visible = false
	_refresh()


## The notes as the build carries them.
static func notes_words() -> String:
	var t := FileAccess.get_file_as_string(NOTES_FILE).strip_edges()
	return t if t != "" else "No test notes in this build."


const NOTES_LEAD_MAX := 28   # an item's lead phrase (the words before its first ": ") is at most this long, else it has none


## The notes file's shape (Ben, 2026-12-06: "better formatting for the test notes. It's a big wall of text right now").
## The file stays plain text, because it is also TestFlight's What to Test; the card draws its structure:
## - the first line: the heading (the version and the devices);
## - a line ending in ":" : a section label ("Sin pick:");
## - a line starting "- " : an item; a short phrase before its first ": " is its lead ("Greed: check ...");
## - any other line: a sentence. Empty lines are only spacing.
## Returns one {kind: head | label | item | line, lead, words} a line.
static func notes_items(text: String) -> Array:
	var out := []
	for raw in text.split("\n"):
		var ln: String = raw.strip_edges()
		if ln == "":
			continue
		if out.is_empty():
			out.append({"kind": "head", "lead": "", "words": ln})
		elif ln.begins_with("- "):
			var body: String = ln.substr(2).strip_edges()
			var at: int = body.find(": ")
			if at > 0 and at <= NOTES_LEAD_MAX:
				out.append({"kind": "item", "lead": body.substr(0, at), "words": body.substr(at + 2).strip_edges()})
			else:
				out.append({"kind": "item", "lead": "", "words": body})
		elif ln.ends_with(":"):
			out.append({"kind": "label", "lead": "", "words": ln.substr(0, ln.length() - 1)})
		else:
			out.append({"kind": "line", "lead": "", "words": ln})
	return out


## The items as the file's lines again (the file with its empty lines taken out): what the card shows, as text.
static func notes_join(items: Array) -> String:
	var out := PackedStringArray()
	for it in items:
		match str(it.kind):
			"item":
				out.append("- " + (str(it.lead) + ": " if str(it.lead) != "" else "") + str(it.words))
			"label":
				out.append(str(it.words) + ":")
			_:
				out.append(str(it.words))
	return "\n".join(out)


func _on_menu_log() -> void:
	game_menu.visible = false
	_on_log()


func _on_menu_close() -> void:
	game_menu.visible = false
	_refresh()


## How to play from the Menu: as the How to play button was.
func _on_menu_rules() -> void:
	game_menu.visible = false
	_on_help("menu")


## How to play from the main menu.
func _on_main_rules() -> void:
	_on_help("main")


## The safe area (status bar, Dynamic Island, home bar, a notch in landscape), in this viewport's units: the
## display's safe rect in screen pixels, scaled by the stretch. Only on a phone or tablet: a desktop's "safe area" is
## its work area, so a desktop gets none (or fake_safe's iPhone).
func safe_insets() -> Array:
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]
		var kd: float = get_parent_area_size().x / float(d.w)   # viewport units a point of this device
		return [d.l * kd, d.t * kd, d.r * kd, d.b * kd]
	if fake_safe:
		var full: Vector2 = get_parent_area_size()
		if full.y < 2.0 * full.x:
			var k_se: float = full.x / 375.0   # a 375x667 pt iPhone SE: the status bar only
			return [0.0, 20.0 * k_se, 0.0, 0.0]
		var k: float = full.x / 393.0   # points of a 393x852 pt iPhone
		return [0.0, 59.0 * k, 0.0, 34.0 * k]
	if not OS.has_feature("mobile"):
		return [0.0, 0.0, 0.0, 0.0]
	var win := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if win.x <= 0 or win.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return [0.0, 0.0, 0.0, 0.0]
	var vp := get_viewport_rect().size
	var kx: float = vp.x / win.x
	var ky: float = vp.y / win.y
	return [maxf(0.0, safe.position.x * kx), maxf(0.0, safe.position.y * ky),
		maxf(0.0, (win.x - safe.end.x) * kx), maxf(0.0, (win.y - safe.end.y) * ky)]


## The one place the safe area is applied: this screen (every page, card and overlay in it) is inset by it, and the
## fills in bleeds reach back out to the screen's edges. Again at every resize and rotation.
func _apply_safe() -> void:
	var ins := safe_insets()
	if not safe_set and ins == [0.0, 0.0, 0.0, 0.0]:
		return   # nothing to keep clear: the screen stays exactly as it is laid out
	if safe_set and ins == [safe_l, safe_t, safe_r, safe_b]:
		return
	safe_set = true
	safe_l = ins[0]
	safe_t = ins[1]
	safe_r = ins[2]
	safe_b = ins[3]
	anchor_left = 0.0
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = safe_l
	offset_top = safe_t
	offset_right = -safe_r
	offset_bottom = -safe_b
	for n in bleeds:
		_set_bleed(n)
	_room_sync()
	_place_bars()


## A fill that reaches the screen's edges from inside the safe area.
func _bleed(n: Control) -> Control:
	n.set_anchors_preset(Control.PRESET_FULL_RECT)
	n.set_meta("bleed", true)
	bleeds.append(n)
	_set_bleed(n)
	return n


func _set_bleed(n: Control) -> void:
	n.offset_left = -safe_l
	n.offset_top = -safe_t
	n.offset_right = safe_r
	n.offset_bottom = safe_b


## A card or dimmer over everything: a plain holder inside the safe area, its fill reaching the screen's edges.
func _overlay(fill: Color) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var r := ColorRect.new()
	r.color = fill
	c.add_child(_bleed(r))
	return c


## fake_safe: the unsafe zones as translucent red bars over everything.
func _place_bars() -> void:
	if not (fake_safe or fake_device != "") or not is_inside_tree():
		return
	if safe_bars == null:
		safe_bars = CanvasLayer.new()
		safe_bars.layer = 100
		add_child(safe_bars)
		for i in 4:
			var r := ColorRect.new()
			r.color = Color(1, 0, 0, 0.35)
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			safe_bars.add_child(r)
	var g := global_position
	var w := size.x + safe_l + safe_r
	safe_bars.get_child(0).position = Vector2(g.x - safe_l, g.y - safe_t)
	safe_bars.get_child(0).size = Vector2(w, safe_t)
	safe_bars.get_child(1).position = Vector2(g.x - safe_l, g.y + size.y)
	safe_bars.get_child(1).size = Vector2(w, safe_b)
	safe_bars.get_child(2).position = Vector2(g.x - safe_l, g.y - safe_t)
	safe_bars.get_child(2).size = Vector2(safe_l, size.y + safe_t + safe_b)
	safe_bars.get_child(3).position = Vector2(g.x + size.x, g.y - safe_t)
	safe_bars.get_child(3).size = Vector2(safe_r, size.y + safe_t + safe_b)


## The result card is drawn over the table (_fill_result); built empty here.
func _build_result() -> void:
	result_card = _overlay(BG)
	add_child(result_card)
	result_card.visible = false


## The main menu shown again (from a match or a card): its lettering fades in (the room under it stays as it is; the
## room does it, on its clock: Room.letters_in). With Reduce Motion on it is there at once (requirement 56). Not at
## the app's first showing: there the room's entrance brings the lettering in.
func _menu_in() -> void:
	if not animate or reduce_motion or room == null:
		return
	room.letters_in()


## Press feedback, the one helper for the main menu's four tappable things (Play, the three links). The look is the
## room's (Room.press: the dice and the lettering are drawn there), changed in this call, so
## in the same frame as the touch. touch: this is the touch down itself, which also asks for the press sound and haptic.
## down false: let go, or the finger slid off the tap area (nothing else happens then).
func _press(slot: String, down: bool, touch := false) -> void:
	if touch:
		_feedback("press", PRESS_BUZZ_MS)
	if room != null:
		room.press(slot, down)


## Wires a tap area of the main menu to the press feedback. BaseButton.button_down and button_up are the engine's
## signals for the touch down and the release (checked in the installed 4.7.2); a button that is off emits neither.
## The motion in between says whether the finger is still on it (the button gets it until the release).
func _press_wire(b: Button, slot: String) -> void:
	b.button_down.connect(func():
		press_slot = slot
		_press(slot, true, true))
	b.button_up.connect(func():
		if press_slot == slot:
			press_slot = ""
		_press(slot, false))
	b.gui_input.connect(func(ev: InputEvent):
		if press_slot == slot and ev is InputEventMouseMotion:
			_press(slot, Rect2(Vector2.ZERO, b.size).has_point(ev.position)))


## The one helper for a sound and a haptic (the home screen's; the rest of the game has none yet): the sound with its
## pitch varied by vary and at db, the haptic for ms on a phone. Counted, so a test can tell a touch asks once.
## Returns the sound's player (null for none), freed when the sound ends.
func _feedback(sound: String, ms := 0, vary := 0.05, db := 0.0) -> AudioStreamPlayer:
	fx_n += 1
	fx_last = [sound, ms]
	fed.emit(sound, ms, db)
	var p: AudioStreamPlayer = null
	if SFX.has(sound):
		p = AudioStreamPlayer.new()
		p.stream = SFX[sound]
		p.pitch_scale = 1.0 + randf_range(-vary, vary)
		p.volume_db = db
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()
	if ms > 0 and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
	return p


## The version line as the room has its lettering now (the room calls this each time it applies its clock): the
## entrance fades the lettering in, the throw fades it out, a menu shown again fades it in.
func _menu_look() -> void:
	if room == null or menu_version == null or not is_instance_valid(menu_version):
		return
	menu_version.modulate.a = room.text_alpha()


## A sound the room says is due (the dice rolling in, landing, rattling, thrown): played only while the main menu is
## what is on top (a card over it is read in quiet).
func _on_room_cue(sound: String, db: float) -> void:
	if main_menu.visible and not (notes_card.visible or rules_page.visible or confirm_card.visible or log_card.visible or game_menu.visible):
		var p := _feedback(sound, 0, 0.05, db)
		if p != null and room.intro_sounding():
			intro_players = intro_players.filter(func(q): return is_instance_valid(q))
			intro_players.append(p)   # an entrance sound: a skip stops it (_on_intro_skipped)


## A touch skipped the room's entrance: its sounds still playing stop now (none still due: the room has dropped them).
func _on_intro_skipped() -> void:
	for p in intro_players:
		if is_instance_valid(p):
			p.stop()
			p.queue_free()
	intro_players = []


## Play: with motion on the dice are thrown first (they lift, with a haptic, and fly up the screen as the room's camera
## pushes in, Room.PUSH_S; the room ends its entrance first), then the menu goes; else at once. Touches are held off
## for the throw. When nothing may move (Reduce Motion, still, headless) there is no throw to see, but its haptic and
## the roll's sound are asked for all the same, at the release (Ben, 2026-12-01: "Reduce Motion should only remove
## movement, never sound or haptics").
func _on_play() -> void:
	if room != null and room.running:
		if menu_block == null or not is_instance_valid(menu_block):
			menu_block = Control.new()
			menu_block.set_anchors_preset(Control.PRESET_FULL_RECT)
			menu_block.mouse_filter = Control.MOUSE_FILTER_STOP
			main_menu.add_child(menu_block)
			_feedback("", THROW_BUZZ_MS)
			room.push_in()
		return
	_feedback("", THROW_BUZZ_MS)
	_feedback("dice_roll")
	_play_now()


func _play_now() -> void:
	if menu_block != null and is_instance_valid(menu_block):
		menu_block.queue_free()
	menu_block = null
	main_menu.visible = false
	_refresh()
	room.end_push()


## The room follows this screen: the safe zones it lays out from, whether anything may move (not while still, headless
## or with Reduce Motion on), whether its sounds still come while it is held (with Reduce Motion on only: Ben,
## 2026-12-01, "Reduce Motion should only remove movement, never sound or haptics"), and whether it is on screen at all.
func _room_sync() -> void:
	if room == null:
		return
	room.set_safe(safe_t, safe_b)
	room.set_notes(test_notes)
	room.set_sounds(animate and reduce_motion)
	room.set_hold(not animate or reduce_motion)
	# off while the Sin pick covers it (its own room fills the screen): nothing of it would show, so it is not drawn or
	# moved, and its bow keeps its place for when it is shown again (Room.bow_pos)
	room.set_active(main_menu.visible and not (picking and pick_card.visible))
	# the Sin pick's room (picker v2): the same room behind the picker, with no sounds of its own and no entrance (the
	# candles are already lit: a touch skips it the moment it shows). Its Master does not bow (Ben, 2026-12-05: "the
	# master's animation should be paused when the sin selection screen is open"): he holds the home room's frame, where
	# he was when the menu was left; the candles, glass and haze go on.
	if pick_room != null:
		pick_room.set_safe(safe_t, safe_b)
		pick_room.set_notes(test_notes)
		pick_room.set_hold(not animate or reduce_motion)
		var was: bool = pick_room.active
		pick_room.set_active(picking and pick_card.visible)
		if not pick_room.active or not animate or reduce_motion:
			SinLive.focus("")   # the portraits' frames let go when the Sin pick is not up or nothing moves
		if pick_room.active and not was:
			pick_room.touched()
			pick_room.hold_bow_at(room.bow_pos())
		_pick_room_bare()


## Ask first; go on with then. title and words say what will happen.
func _ask(t: String, words: String, yes: String, then: Callable) -> void:
	confirm_words = [t, words, yes]
	confirm_then = then
	confirm_from_menu = game_menu.visible
	game_menu.visible = false   # the Menu is hidden while the confirm card is up
	confirm_card.visible = true
	_raise(confirm_card)
	_refresh()


func _on_confirm_yes() -> void:
	confirm_card.visible = false
	game_menu.visible = false
	var then := confirm_then
	confirm_then = Callable()
	if then.is_valid():
		then.call()


func _on_confirm_no() -> void:
	confirm_card.visible = false
	if confirm_from_menu:
		game_menu.visible = true
		_raise(game_menu)
	_refresh()


const LEAVE := "The match so far ends here. Its log stays under Last match until the next match's first roll."

func _ask_restart() -> void:
	_ask("Restart the match?", "Same players, same Sins, everyone back to the start. " + LEAVE, "Restart", restart_match)


func _ask_sins() -> void:
	_ask("Back to Sin selection?", "Choose the players and the Sins again. " + LEAVE, "Sin selection", to_sin_selection)


func _ask_main() -> void:
	_ask("Back to the main menu?", LEAVE, "Main menu", to_main_menu)


## Restart: the same seats and Sins, from the start. The log is kept as the last match's.
func restart_match() -> void:
	_keep_log()
	var sins_now: Array = s.seats.map(func(q): return q.sin)
	new_match(sins_now, false, picked)


## Back to Sin selection: the How to play card with the players and the Sins to choose.
func to_sin_selection() -> void:
	_keep_log()
	new_match()


## The main menu, over a fresh Sin selection (Play shows it).
func to_main_menu() -> void:
	_keep_log()
	new_match()
	main_menu.visible = true
	_refresh()


## Sin selection's Main menu: nothing has been played yet, so no confirm unless a match was under way.
func _ask_main_from_sins() -> void:
	to_main_menu()


## Before the first turn: deal the Sins at random, one each (a test's fixed Sins stay as they are), and show the table.
func _on_deal() -> void:
	if fresh:
		new_match([], false)


## Before the first turn: the players pick their Sins instead, the phone passed in seat order.
func _on_pick_sins() -> void:
	if not fresh:
		return
	picking = true
	picks = []
	_raise(pick_card)   # How to play may sit above it (opened from the main menu or the Menu): the picker goes on top
	_refresh()


## The Sin pick shows this Sin (a taken one too: its window is dimmed and Take is off). At once, with no slide (the
## arrows and a swipe slide there through _pick_go).
func _on_pick(sin: String) -> void:
	if not picking or not Config.SINS.has(sin):
		return
	pick_sel = sin
	_refresh()


## Take the Sin tapped. The last pick starts the match.
func _on_take_sin() -> void:
	if not picking or pick_sel == "" or picks.has(pick_sel):
		return
	picks.append(pick_sel)
	pick_sel = ""
	pick_rules = false
	if picks.size() == seats:
		new_match(picks.duplicate())
	else:
		_refresh()


func _on_pick_back() -> void:
	picking = false
	picks = []
	pick_sel = ""
	pick_rules = false
	_refresh()


func _on_sin(i: int) -> void:
	var sn: String = s.seats[i].sin
	if not Sins.INFO.has(sn):
		return
	sin_show = ["%s: %s" % [seat_name(i), sin_name(i)], sn]
	sin_card.visible = true
	_refresh()


func _on_close() -> void:
	sin_card.visible = false
	_refresh()


func _on_roll() -> void:
	# Hubris or Glance armed: they are used as the roll is made
	if not act.is_empty() and act.by == s.turn and ["hubris", "glance"].has(act.key):
		_step()
	_clear_flash()
	roll_before = s.seats[s.turn].points
	roll_purg = s.seats[s.turn].purgatory
	var first: bool = log.entries.is_empty()
	var r: Dictionary = Rules.roll(s)
	if r.is_empty():
		return
	if first:
		last_log = null   # a new match's first roll: the last match's log goes
	event = ""
	shares[s.turn] = ["", 0]
	swap_refused = []
	if r.get("pending", false):
		swap_refused = refused_swaps(s.turn, false)
		note = "You rolled %s." % faces_text(r.faces)
		last_r = {}
	else:
		note = roll_note(r)
		last_r = r
		_log_roll(r)
	_refresh()


## Lust scores the roll without swapping.
func _on_settle() -> void:
	if s.phase != Rules.SWAP:
		return
	_clear_flash()
	var r: Dictionary = Rules.settle(s)
	last_r = r
	note = roll_note(r) + _log_refused(s.turn, swap_refused, roll_before)
	_log_roll(r)
	_refresh()


func _on_buy() -> void:
	_clear_flash()
	var before: int = s.seats[s.turn].points
	var snap := _points()
	if Rules.buy(s, 1):
		note = "You bought a die for %d. You roll it from your next turn." % int(s.cfg.die_cost)
		event = ""
		_log(s.turn, "bought a die for %d" % int(s.cfg.die_cost), before, snap)
		flies.append({"from": "pot", "to": "bought", "face": 0})
		var g := Rules.vig_seat(s, s.turn)
		if g >= 0:
			flash[g] = "+%d" % int(s.cfg.vig)
			_news(g, "The Vig: +%d when %s bought a die." % [int(s.cfg.vig), seat_name(s.turn)])
			event = "The Vig: %s gained %d from the die %s bought." % [who(g), int(s.cfg.vig), seat_name(s.turn)]
			_log_vig(g, s.turn)
	_refresh()


## The Vig paid Greed for a die this seat bought.
func _log_vig(greed: int, buyer: int) -> void:
	var gain := int(s.cfg.vig)
	_log(greed, "The Vig: gained %d from the die %s bought" % [gain, seat_name(buyer)], s.seats[greed].points - gain)
	log.count(greed, Sins.ability_name("vig"), gain)


func _on_handback_done() -> void:
	view = "turn"
	_refresh()


func _on_pass() -> void:
	_clear_flash()
	act = {}
	arrivals = []
	var loans_before: Array = s.loans.duplicate()
	if Rules.pass_turn(s):
		returned = ""
		for l in loans_before:
			if not s.loans.has(l):
				returned += ("" if returned == "" else " ") + "%s's die went back to them." % seat_name(l.owner)
				_news(l.owner, "Your die came back from %s." % seat_name(l.taker))
		view = "handover"
		note = ""
		event = ""
		last_r = {}
		if s.phase == Rules.OVER:
			# the round has ended with someone on the goal: the match is over (0.25.0)
			view = "turn"
			var w: int = s.winner
			log.add(s.round_number, who(w), "wins at the end of round %d with %d points" % [s.round_number, s.seats[w].points], 0, s.seats[w].points)
			if s.tie:
				log.add(s.round_number, who(w), "tie at %d: the later player wins" % s.seats[w].points, 0, s.seats[w].points)
			_keep_log()
	_refresh()


func _on_back() -> void:
	view = "turn"
	act = {}
	_refresh()


## Start an ability: by is the seat using it (the turn player, or Wrath out of turn); preset: choices already made.
func _on_ability(key: String, by: int, preset := {}) -> void:
	# a second tap on the armed ability's own button cancels it
	if not act.is_empty() and act.key == key and act.by == by and view == "turn":
		_on_back()
		return
	_clear_flash()
	act = {"key": key, "by": by, "args": preset.duplicate(), "back": "turn", "pair": [], "ready": false, "away": false}
	if key == "allure" and only_other(by) >= 0:
		# Two players: Lust is one of the two, and picks first with the phone already in hand.
		act.args["a"] = by
		act.args["b"] = only_other(by)
		act.ready = true
		act.away = true
		view = "ability"
		_step()
		return
	if key == "grasp":
		# one thing to copy: it is armed at once; more: the choices take the bottom button's place
		var can := _grasp_options()
		if can.size() == 1:
			act.args["key"] = can[0]
	view = "turn"
	_refresh()


## What Jealous Grasp can copy now.
func _grasp_options() -> Array:
	var out := []
	for k in Rules.grasp_seen(s):
		if Rules.block(s, "grasp", {"key": k}) == "":
			out.append(k)
	return out


## A window tapped: a target while an ability is armed, else the Sin's card.
func _on_window(i: int) -> void:
	var info := _arm_info(i)
	if info.get("target", false) or info.get("picked", false):
		_on_target(i)
	else:
		_on_sin(i)


## Feast and Superiority (and a Grasp copy of Feast or Slow Drip): the second tap, on Confirm.
func _on_confirm() -> void:
	if act.is_empty():
		return
	if act_key() == "feast":
		act.args["index"] = _feast_die(act.by)
	_step()


## The die Feast gives: the lowest scoring one.
func _feast_die(seat: int) -> int:
	var roll: Array = s.seats[seat].last_roll
	var best := -1
	for j in roll.size():
		if Rules.face_score(s.cfg, roll[j]) > 0 and (best < 0 or roll[j] < roll[best]):
			best = j
	return best


## The die Spark of Rage rerolls: the target's 6, else their 5.
func _spark_die(t: int) -> int:
	var roll: Array = s.seats[t].last_roll
	var best := -1
	for j in roll.size():
		if roll[j] >= int(s.cfg.spark_min) and (best < 0 or roll[j] > roll[best]):
			best = j
	return best


## The face Spark of Rage would reroll for the player using it: the highest 5 or 6 among the players it can target.
func _spark_face() -> int:
	var best := int(s.cfg.spark_min)
	for t in s.seats.size():
		if t == s.turn or s.seats[t].last_roll.is_empty():
			continue
		if s.seats[s.turn].sin == "wrath" and Rules.block(s, "spark", {"target": t}) != "":
			continue   # Wrath's own row: only the players Spark can reach now (a Grasp copy reads the dice shown)
		var j := _spark_die(t)
		if j >= 0:
			best = maxi(best, s.seats[t].last_roll[j])
	return best


func _clear_flash() -> void:
	flash = {}
	flash_line = ""


func _on_grasp_key(key: String) -> void:
	act.args["key"] = key
	_step()


func _on_target(i: int) -> void:
	var k := act_key()
	if k == "allure":
		var a: Dictionary = act.args
		if a.has("pick_a") and a.has("pick_b"):
			a["take"] = i
			_step()
			return
		if act.pair.has(i):
			act.pair.erase(i)
		elif act.pair.size() < 2:
			act.pair.append(i)
		if act.pair.size() == 2:
			_on_pair()
			return
		_refresh()
		return
	act.args["target"] = i
	if k == "whisper":
		# the best swap with this player, taken for you (0.29.0)
		var best := Rules.whisper_best(s, act.by, i, act.key == "grasp")
		if best.is_empty():
			act.args.erase("target")
			_refresh()
			return
		act.args["mine"] = best[0]
		act.args["theirs"] = best[1]
	elif k == "spark":
		act.args["index"] = _spark_die(i)
	_step()


func _on_pair() -> void:
	if act.pair.size() == 2:
		act.args["a"] = act.pair[0]
		act.args["b"] = act.pair[1]
		act.away = true
		view = "ability"   # the secret picks: the phone goes to each in turn
	_step()


func _on_choice(c: String) -> void:
	act.args["choice"] = c
	_step()


func _on_secret_ready() -> void:
	act.ready = true
	_refresh()


func _on_take(i: int) -> void:
	act.args["take"] = i
	_step()


func _on_die(seat: int, index: int) -> void:
	var a: Dictionary = act.args
	match act_key():
		"spark", "glance":
			a["target"] = seat
			a["index"] = index
		"feast":
			a["index"] = index
		"allure":
			a["pick_b" if a.has("pick_a") else "pick_a"] = index
			act.ready = false
	_step()


## The secret pick: tapping a die selects it (gold frame); Lock in the N makes it the pick.
func _on_select(index: int) -> void:
	act["sel"] = index
	_refresh()


func _on_lock() -> void:
	var sel: int = act.get("sel", -1)
	if sel < 0:
		return
	act.erase("sel")
	var a: Dictionary = act.args
	var t: int = a.b if a.has("pick_a") else a.a
	if a.has("pick_a"):
		act["handback"] = true   # both picks in: hand the phone back before anything is shown
	_on_die(t, sel)


## Back in the player's hands after the secret picks.
func _on_handback() -> void:
	act.erase("handback")
	act.away = false
	if act.is_empty() or not act_complete():
		view = "turn"   # a match both can spare: the player taps whose die to take, on the windows
		_refresh()
		return
	_step()


## Entangling Allure, both dice picked and matching: the seats Lust may take from.
func allure_takes() -> Array:
	var a: Dictionary = act.args
	var out := []
	if s.seats[a.a].last_roll[a.pick_a] == s.seats[a.b].last_roll[a.pick_b]:
		for i in [a.a, a.b]:
			if i != act.by and Rules.spare(s, i):
				out.append(i)
	return out


## Are all the choices made?
func act_complete() -> bool:
	var a: Dictionary = act.args
	var needs: Array = Rules.NEEDS[act.key].duplicate()
	if act.key == "grasp" and a.has("key"):
		needs += Rules.NEEDS[a.key]
	for k in needs:
		if not a.has(k):
			return false
	if act_key() == "allure" and not a.has("take"):
		var takes := allure_takes()
		if takes.size() == 2:
			return false
		if takes.size() == 1:
			a["take"] = takes[0]
	return true


## After each choice: ask the next one, or use the ability.
func _step() -> void:
	if act.get("handback", false):
		_refresh()
		return
	if not act_complete():
		_refresh()
		return
	var away: bool = act.away
	var whisper: bool = act.key == "whisper"
	var by: int = act.by
	var args := act_args()
	var pts := []
	var rolls_before := []
	var dice_before := []
	for q in s.seats:
		pts.append(q.points)
		rolls_before.append(q.last_roll.duplicate())
		dice_before.append(q.dice)
	# a Whisper copied by Jealous Grasp: what it refuses is read before the swap changes the dice
	var copy_refused: Array = refused_swaps(by, true) if act.key == "grasp" and str(args.get("key", "")) == "whisper" else []
	var r: Dictionary = Rules.use(s, act.key, args)
	if r.is_empty():
		var why: String = Rules.block(s, act.key, args)
		event = "Nothing happened: %s" % why
		_log(by, "tried %s: refused. %s" % [Sins.ability_name(act.key), why], pts[by])
	else:
		event = event_line(r)
		if r.get("free", false):
			event = event.replace(Sins.ability_name(act.key), Sins.ability_name(act.key) + " (free)")
		var words := event.trim_prefix(who(by) + " ")
		if whisper:
			# Lust's swap, then the roll it settled: what the swap added is the score less the unswapped roll's.
			note = roll_note(r) + _log_refused(by, swap_refused, pts[by])
			last_r = r
			log.add(s.round_number, who(by), words, 0, pts[by])
			var plain: Array = r.faces.duplicate()
			plain[args.mine] = r.gave
			_log_roll(r, r.scored - (0 if Rules.lows(s.cfg, plain) == plain.size() else Rules.score(s.cfg, plain)))
		else:
			event += _log_refused(by, copy_refused, pts[by])
			_log(by, words, pts[by], pts)
			# Spark of Rage rerolled a die of the target's roll: the score shown is no longer the one the share was part of.
			if r.get("copied", act.key) == "spark":
				shares[r.target] = ["", 0]
			# Hubris and Green-Eyed Glance are counted when the roll they change is scored.
			if not ["hubris", "glance"].has(act.key):
				var others := 0
				for i in s.seats.size():
					if i != by:
						others += s.seats[i].points - pts[i]
				log.count(by, Sins.ability_name(act.key), s.seats[by].points - pts[by], others)
	var used_key: String = act.key
	view = "turn"
	act = {}
	feast_index = int(args.get("index", -1)) if r.get("copied", used_key) == "feast" else -1
	_show_result(used_key, pts, rolls_before, dice_before, r, away)


## The result card after an ability (0.27.0; drawn as the mock in 0.28.0): the ability, who it hit, the change in
## points huge, from and to, one short line; tap Continue.
func _show_result(key: String, pts: Array, rolls_before: Array, dice_before: Array, r := {}, away := false) -> void:
	var by: int = r.get("by", s.turn)
	var k: String = r.get("copied", key) if key == "grasp" else key
	flash = {}
	for i in s.seats.size():
		if i == by and by == s.turn:
			continue
		var bits := []
		var d: int = s.seats[i].points - pts[i]
		if d != 0:
			bits.append(MatchLog.signed(d).replace("−", "-"))
		if s.seats[i].dice < dice_before[i]:
			bits.append("Die lent" if k == "strike" or k == "deal" else "Die taken")
		if r.get("target", -1) == i:
			if k == "aura":
				bits.append("slowed")
			elif k == "spark":
				bits.append("%d → %d" % [r.was, r.face])
			elif k == "whisper":
				bits.append("swapped")
		if not bits.is_empty():
			flash[i] = " · ".join(bits)
	for i in flash:
		_news(i, "%s's %s: %s." % [seat_name(by), SHORT.get(k, Sins.ability_name(k)), str(flash[i])])
	var line: String = result_line(r, k) if not r.is_empty() else event
	if not r.is_empty() and Sins.tier(key) == 2 and not r.get("free", false) and Sins.cost(s.cfg, key) > 0:
		line += " It cost %d." % Sins.cost(s.cfg, key)
	if by != s.turn:
		line = "%s: %s" % [seat_name(by), line]
	flash_line = line
	last_result = line
	result_seq += 1
	# a die that moved flies there (about 0.5 s) and what it lands on bumps
	if r.is_empty():
		pass
	elif k == "feast":
		flies.append({"from": "gone" if feast_index >= 0 else "tray", "to": "pot", "face": r.get("face", 6), "index": feast_index})
	elif (k == "strike" or k == "deal") and r.get("choice", "") == "die":
		flies.append({"from": "seat%d" % r.target, "to": "arrive%d" % r.target if by == s.turn else "seat%d" % by, "face": 0})
	elif k == "allure" and r.get("take", -1) >= 0:
		flies.append({"from": "seat%d" % r.take, "to": "arrive%d" % r.take if by == s.turn else "seat%d" % by, "face": r.face_a})
		arrivals.append({"seat": by, "from": r.take})
	if away and k == "allure" and view == "turn":
		view = "handback"
	_refresh()


## The result card's one short line.
func result_line(r: Dictionary, k: String) -> String:
	var t: String = seat_name(r.target) if r.has("target") else ""
	var out := ""
	match k:
		"spark":
			out = "%s's %d was rerolled: it came up %d." % [t, r.was, r.face]
		"strike", "deal":
			if r.choice == "die":
				out = "%s lent a die %s." % [t, loan_words(int(s.cfg[k + "_rounds"]), "your" if r.by == s.turn else "their")]
			else:
				out = "%s chose to %s %d." % [t, "lose" if k == "strike" else "pay", r.paid]
		"whisper":
			out = "Your %d for %s's %d." % [r.gave, t, r.got]
		"allure":
			out = "They picked a %d and a %d. " % [r.face_a, r.face_b]
			if not r.match:
				out += "No match: the two dice swapped."
			elif r.take >= 0:
				out += "A match: you took the die from %s." % seat_name(r.take)
			else:
				out += "A match, but no die could be taken."
		"glance":
			out = "Your next roll: one die shows %d, copied from %s." % [r.face, t]
		"hubris":
			out = "Beat %d and the roll scores %d more. Fail and it is 0." % [r.beat, int(s.cfg.hubris_win_add)]
		"superiority":
			out = "The first player to target you loses %d." % int(s.cfg.superiority_loss)
		"feast":
			out = "Your %d went to the pot for %d." % [r.face, r.gain]
		"bite":
			out = "Stole %d from %s." % [r.stolen, t]
		"aura":
			out = "%s's next roll: one die rolled twice, the lower kept." % t
		"drip":
			out = "%d more." % r.gain
	for q in r.get("superiority", []):
		out += " Superiority: %d lost for targeting %s." % [int(s.cfg.superiority_loss), seat_name(q)]
	return out


func _on_result_ok() -> void:
	_refresh()


# ---- drawing (0.28.0)

## Points to pixels: points of a 390-wide screen (375 at the small level), scaled by this screen's width.
## Layout v2: while the turn screen is drawn (pt_on), points are layout points of this screen (pt_k, _frames).
func px(n: float) -> int:
	if pt_on:
		return int(round(n * pt_k))
	return int(round(n * size.x / float(LEVELS[level].u)))


## A font's pixel size: on the turn screen rounded up, so no text is ever under its size in points (13, 16) at any scale.
func fpx(n: float) -> int:
	if pt_on:
		return int(ceil(n * pt_k - 0.001))
	return px(n)


func L() -> Dictionary:
	return LEVELS[level]


func _refresh() -> void:
	_redraw()
	_room_sync()
	_transitions()


## The page on screen is built again at every redraw, at the largest level whose turn screen fits.
func _redraw() -> void:
	btn = {}
	_final_round()
	# 0.30.0 fix: the level comes from the screen alone, so windows and art are the same size on every turn. A turn that
	# still does not fit (a big hand) squeezes only its dice into one row.
	level = _screen_level()
	own_w = 0.0
	extra_gap = 0.0
	squeeze = false
	_build_view()
	if true:   # layout v2: every page has fixed frames in layout points; nothing is fitted after the build
		_cards()
		_cue_update()
		return
	if not _fits():
		squeeze = true
		_build_view()
		_fits()
	if view == "turn" and own_win != null and is_instance_valid(own_win) and own_win.is_inside_tree():
		_spread()
	_cards()


## The turn screen fits with room to spare: the own window grows up to OWN_MAX wide (keeping OWN_TEXT_MIN for the text
## beside it), then what is left is spread evenly over the gaps, none taller than GAP_MAX.
func _spread() -> void:
	var lv := L()
	var spare: float = size.y - page_top - page_bottom - page.get_combined_minimum_size().y
	if spare <= 1.0:
		return
	var k: float = size.x / float(lv.u)   # pixels a point
	var inner: float = float(lv.u) - 32.0 - 2.0 * float(lv.pad) - 4.0   # the panel's inside width, in points
	var max_w: float = minf(OWN_MAX, inner - 14.0 - OWN_TEXT_MIN)
	var base_w: float = float(lv.own.x)
	var row_h: float = maxf(own_win.get_combined_minimum_size().y, own_info.get_combined_minimum_size().y)
	var w: float = base_w   # 0.30.0 fix: the window keeps its size on every turn; the spare height goes to the gaps
	var grow: float = maxf(0.0, w / WINDOW_RATIO * k - row_h)
	var left: float = spare - grow
	var gaps: int = page.get_child(0).get_children().filter(func(c): return c.visible).size() - 1 + 1   # the page's gaps, and the one above the gold line
	var e: float = minf(px(GAP_MAX) - px(lv.gap), maxf(0.0, left) / float(maxi(gaps, 1)))
	own_w = w
	extra_gap = floorf(maxf(0.0, e))
	_build_view()
	if not _fits():
		own_w = 0.0
		extra_gap = 0.0
		_build_view()


## Does the page fit between the margins?
func _fits() -> bool:
	# lay the page out now: a wrapping label measured before it has a width is as tall as one word a line
	page.size = size
	for k in 3:
		_sort_now(page)
	var ok: bool = page.get_combined_minimum_size().y <= size.y - page_top - page_bottom + 1.0
	page.set_offsets_preset(Control.PRESET_FULL_RECT)   # setting the size moved the anchored page's offsets: back to the screen
	return ok


## Sorts a container and every container under it now, top down, as the next frame would.
func _sort_now(n: Node) -> void:
	if n is Label and n.autowrap_mode != TextServer.AUTOWRAP_OFF:
		n.update_minimum_size()   # a wrapping label keeps the height it had at its last width until told
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort_now(c)


func _build_view() -> void:
	for c in view_root.get_children():
		view_root.remove_child(c)
		c.queue_free()
	for o in orphans:
		if is_instance_valid(o) and o.get_parent() == null:
			o.queue_free()
	orphans = []
	btn = {}
	panels = []
	for i in s.seats.size():
		panels.append({})
	v2_on = view == "turn" and s.phase != Rules.OVER   # the turn screen (layout v2, Phase A); every other page is Phase B
	if view == "handover":
		_view_handover()
	elif view == "handback":
		_page_pass(s.turn, "Both picks are in. Hand the phone back.", "ready", "I'm %s" % seat_name(s.turn), _on_handback_done)
	elif view == "ability" and act.get("handback", false):
		_page_pass(act.by, "Both picks are in. Hand the phone back.", "ready", "I'm %s" % seat_name(act.by), _on_handback)
	elif view == "ability":
		_view_ability()
	else:
		_page_turn()


## A page: a column between the safe margins and 16 points from each side.
func _page_col(gap: float) -> VBoxContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_top", page_top)
	m.add_theme_constant_override("margin_bottom", page_bottom)
	m.add_theme_constant_override("margin_left", px(16))
	m.add_theme_constant_override("margin_right", px(16))
	view_root.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	m.add_child(v)
	page = m
	return v


# ---- the turn screen before layout v2 (the win screen still uses it: Phase B)

func _page_turn_old() -> void:
	var v := _page_col(L().gap)
	v.add_theme_constant_override("separation", px(L().gap) + int(extra_gap))
	# the top bar: the round, the pot (always on), Menu (the match log is in it)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", px(8))
	header = _cinzel_label("ROUND %d · TO %d" % [s.round_number, int(s.cfg.win)], 13, MUTED)
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# FINAL ROUND · BEAT 1040 takes the round's place in the top bar (no row of its own: every turn keeps its size)
	var fl := Rules.final_leader(s)
	final_box = PanelContainer.new()
	final_box.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), GOLD, px(1.5), 8, Vector2(px(8), px(4))))   # outlined: not a button
	final_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	final_label = _cinzel_label("", 13, GOLD, true)
	final_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	final_box.add_child(final_label)
	final_box.visible = fl >= 0 and s.phase != Rules.OVER
	if final_box.visible:
		final_label.text = ("FINAL · BEAT %d" if level == "small" else "FINAL ROUND · BEAT %d") % s.seats[fl].points   # the smallest screen: the bar has no room for ROUND
		top.add_child(final_box)
	else:
		top.add_child(header)
	top.add_child(_pot())
	help_btn = _small_button("menu", "Menu", _on_menu)
	menu_btn = help_btn
	top.add_child(help_btn)
	v.add_child(top)
	# the rivals: windows, plates, and the fixed space under each for the last roll or a reason
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", px(8))
	var focus: int = s.winner if s.phase == Rules.OVER else s.turn
	for i in s.seats.size():
		if i != focus:
			row.add_child(panels[i].tile)
	v.add_child(row)
	# the active player: dice, the roll and the choices, front and centre
	v.add_child(_active_panel(focus))
	# one line, only when it says something new (first turns, Purgatory, a borrowed die, the final round)
	# its space is always two lines tall, written or not: a hint never moves the rows
	title = _garamond_label("", 17, BONE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_hold(title, _lines_h(2, 17)))
	var bottom := VBoxContainer.new()
	bottom.add_theme_constant_override("separation", px(L().gap))
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	buttons = bottom
	v.add_child(bottom)
	if s.phase == Rules.FATE:
		_view_fate()
	elif s.phase == Rules.SWAP:
		_view_swap()
	elif s.phase == Rules.GAMBIT:
		_view_gambit()
	elif s.phase == Rules.END:
		_view_end()
	else:
		_view_over()
	if flash_line != "" and s.phase != Rules.OVER:
		title.text = flash_line   # what the last ability did, in full, until the next tap
		title.add_theme_color_override("font_color", GOLD)
	if bottom.get_child_count() > 1:
		var spb := Control.new()
		spb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bottom.add_child(spb)
		bottom.move_child(spb, bottom.get_child_count() - 2)


## One rival: the window, the plate under it, then their last roll as small dice (or "In Purgatory").
func _seat_tile(i: int) -> Control:
	var p = s.seats[i]
	var lv := L()
	var wsize: Vector2 = lv.rival
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.custom_minimum_size = Vector2(px(wsize.x), 0)
	var info := _arm_info(i)
	var state := "purgatory" if p.purgatory else ("leader" if _leader() == i else "normal")
	if info.has("why"):
		state = "dimmed"
	elif info.get("picked", false):
		state = "picked"
	elif info.get("target", false):
		state = "target"
	elif info.get("choose", false):
		state = "choose"
	elif flash.has(i) and str(flash[i]).begins_with("-"):
		state = "hit"
	var win := _sin_window(i, Vector2(px(wsize.x), px(wsize.x / WINDOW_RATIO)), state)
	_window_marks(win, i, info)
	col.add_child(win)
	var plate := _plate(i, px(wsize.x), 11, L().plate)
	var lift := MarginContainer.new()   # the plate overlaps the window's foot by 10 points, as the mock draws it
	lift.add_theme_constant_override("margin_top", -px(10))
	lift.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lift.add_child(plate)
	col.add_child(lift)
	# the fixed space: the last roll and one short line; never taller, so arming moves nothing
	var zone := VBoxContainer.new()
	zone.add_theme_constant_override("separation", px(2))
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, px(2))
	zone.add_child(gap)
	var roll := HFlowContainer.new()
	roll.alignment = FlowContainer.ALIGNMENT_CENTER
	roll.add_theme_constant_override("h_separation", px(3))
	roll.add_theme_constant_override("v_separation", px(3))
	# up to 5 in one row; more in two even rows, smaller, so they always sit inside the fixed space
	var nroll: int = s.seats[i].last_roll.size()
	var per_row: int = nroll if nroll <= 5 else int(ceil(nroll / 2.0))
	var sd: int = mini(px(lv.small_die), int((px(wsize.x) - (maxi(per_row, 5) - 1) * px(3)) / float(maxi(per_row, 5))))
	if nroll > 5:
		var tag_h: float = _lines_h(1, 16) if (p.armed or p.lethargic or _lent(i) > 0 or s.winner == i or info.has("why") or info.get("choose", false)) else 0.0
		sd = mini(sd, int((px(lv.zone) - px(2) - px(2) - tag_h - px(3)) / 2.0))
	roll.custom_minimum_size = Vector2(px(wsize.x), 0)
	var tag := _garamond_label("", 16, MUTED)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.clip_text = true
	if p.purgatory and not info.has("why"):
		tag.text = "In Purgatory"
		tag.add_theme_color_override("font_color", RED_TEXT)
	else:
		var borrowed: int = p.held
		var n: int = p.last_roll.size()
		for j in n:
			var dd := _die(p.last_roll[j], sd)
			if j >= n - borrowed:
				_ring(dd, BORROWED, px(1.5))
			roll.add_child(dd)
		zone.add_child(roll)
		if info.has("why"):
			tag.text = info.why
			tag.add_theme_color_override("font_color", OFF)
		elif info.get("target", false) and p.sin == "pride" and p.armed and not p.purgatory:
			tag.text = "Armed: -%d" % int(s.cfg.superiority_loss)
			tag.add_theme_color_override("font_color", GOLD)
		elif info.get("choose", false):
			tag.text = "Choosing"
			tag.add_theme_color_override("font_color", SEAT_COLORS[1])
		else:
			tag.text = _status(i)
			if p.armed:
				tag.add_theme_color_override("font_color", GOLD)
			elif _lent(i) > 0:
				tag.add_theme_color_override("font_color", BORROWED)
	if tag.text != "":
		zone.add_child(tag)
	col.add_child(_hold(zone, px(lv.zone), px(wsize.x)))
	# Wrath's Spark of Rage on another player's turn: on Wrath's window, arm then fire as any ability
	var spark: Button = null
	var other_armed: bool = not act.is_empty() and not (act.key == "spark" and act.by == i)
	if p.sin == "wrath" and i != s.turn and s.phase != Rules.OVER and view == "turn" and not info.get("choose", false) and not other_armed:
		var why := Rules.block(s, "spark", {"by": i})
		var armed_here: bool = not act.is_empty() and act.key == "spark" and act.by == i
		if why == "" or armed_here:
			spark = _choice_button("spark_out", "Cancel" if armed_here else "Spark", "", false, func(): _on_ability("spark", i))
			if armed_here:
				btn["back"] = spark
				for st in ["normal", "hover", "pressed"]:
					spark.add_theme_stylebox_override(st, _box(Color(BG, 0.94), GOLD, px(2), 8, Vector2(px(4), px(2))))
			win.add_child(spark)
			_pin_bottom(spark, px(44), px(14))   # 4 points above the plate, which covers the window's foot
	var pts: Label = plate.get_meta("points")
	panels[i] = {"tile": col, "node": col, "sin": win.get_meta("button"), "points": pts, "roll": roll, "tag": tag, "spark": spark, "window": win, "plate": plate}
	_show_points(i, p.points)
	_pop_dice(i, p.last_roll, roll)
	return col


## A seat's standing words beside its dice: Armed, Lethargic, a die taken, the winner.
func _status(i: int) -> String:
	var p = s.seats[i]
	var bits := []
	if s.winner == i:
		bits.append("Winner")
	if p.armed:
		# Pride's Superiority says its name where the space under the window has room for it on one line
		var long := "Superiority armed" if p.sin == "pride" else "Armed"
		var w: float = garamond.get_string_size(long, HORIZONTAL_ALIGNMENT_LEFT, -1, px(16)).x
		bits.append(long if w <= px(L().rival.x) - 2 and not p.lethargic and _lent(i) == 0 and s.winner != i else "Armed")
	if p.lethargic:
		bits.append("Lethargic")
	if _lent(i) > 0:
		bits.append("%d die out" % _lent(i) if _lent(i) == 1 else "%d dice out" % _lent(i))
	return " · ".join(bits)


## Dice this seat has lent and not had back.
func _lent(i: int) -> int:
	var n := 0
	for l in s.loans:
		if l.owner == i:
			n += 1
	return n


## The seat with the most points, alone; -1 if none or tied at the top.
func _leader(shown := false) -> int:
	var best := -1
	var tied := false
	var pts: Array = []
	for i in s.seats.size():
		pts.append(_shown_pts(i) if shown else s.seats[i].points)
	for i in s.seats.size():
		if best < 0 or pts[i] > pts[best]:
			best = i
			tied = false
		elif pts[i] == pts[best]:
			tied = true
	return -1 if tied or best < 0 or pts[best] == 0 else best


## The active player: their window on the left, name, "Wrath · your turn", the score and the gold line; the dice below.
func _active_panel(i: int) -> Control:
	var p = s.seats[i]
	var lv := L()
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color("1d1418") if p.purgatory else PANEL, PURG if p.purgatory else OXBLOOD, px(2), 10, Vector2(px(lv.pad), px(lv.pad))))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(lv.gap))
	pc.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", px(14))
	v.add_child(top)
	var ow: float = own_w if own_w > 0.0 else float(lv.own.x)
	var info := _arm_info(i)
	var state := "purgatory" if p.purgatory else ("leader" if _leader() == i else "normal")
	if info.get("target", false):
		state = "target"
	elif info.has("why"):
		state = "dimmed"
	elif flash.has(i) and str(flash[i]).begins_with("-"):
		state = "hit"
	own_win = _sin_window(i, Vector2(px(ow), px(ow / WINDOW_RATIO)), state)
	_window_marks(own_win, i, info)
	top.add_child(own_win)
	var info_col := VBoxContainer.new()
	info_col.add_theme_constant_override("separation", 0)
	var info_hold := _hold(info_col, px(ow / WINDOW_RATIO))   # as tall as the window, whatever is written in it
	info_hold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	own_info = info_hold
	top.add_child(info_hold)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", px(8))
	info_col.add_child(name_row)
	var nl := _cinzel_label(seat_name(i), 20, SEAT_COLORS[i], true)
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_row.add_child(nl)
	var sub := "%s · your turn" % sin_name(i)
	if s.phase == Rules.OVER:
		sub = "%s · the winner" % sin_name(i)
	elif s.phase == Rules.FATE:
		sub = "%s · before your roll" % sin_name(i)
	elif Rules.final_leader(s) >= 0:
		sub = "%s · your last turn" % sin_name(i)
	var subl := _garamond_label(sub, 17, MUTED)
	if level == "small":
		# the smallest screen: one word beside the name, one line saved; in the final round it says so (the art shows the Sin)
		subl.text = "your last turn" if Rules.final_leader(s) >= 0 and s.phase != Rules.OVER else sin_name(i)
		subl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_row.add_child(subl)
	else:
		info_col.add_child(subl)
	var g4 := Control.new()
	g4.custom_minimum_size = Vector2(0, px(4))
	info_col.add_child(g4)
	# the big number: the roll's value after it, else the points; the line under it says what changed
	var big := str(p.points)
	var big_col := BONE
	var line := ""
	var line_col := MUTED
	if s.phase == Rules.OVER:
		line = "Wins with %d" % p.points
	elif s.phase == Rules.FATE:
		var n: int = p.dice - (1 if p.glance > 0 else 0)
		line = "In Purgatory" if p.purgatory else "%s ready" % dice_text(n) + (", plus a copied %d" % p.glance if p.glance > 0 else "")
		line_col = RED_TEXT if p.purgatory else MUTED
	elif s.phase == Rules.SWAP:
		line = "Swap before scoring"
	elif flash_line != "":
		line = ""   # the result's sentence is the hint over the rows (two lines of room); the score stays here
	elif p.purgatory:
		# the score stays in sight; why, and how to get out, is the hint over the rows (_hint_now)
		big = "PURGATORY"
		big_col = RED_TEXT
		line = "%d, no score this turn" % p.points
		line_col = RED_TEXT
	else:
		big = _sgn(p.last_score + int(shares[i][1]))
		big_col = GOLD
		line = "%d → %d" % [roll_before, p.points]
		var rs := _roll_short(i)
		if rs != "":
			line += " · " + rs
	banner = null
	var score := _cinzel_label(big, lv.score, big_col, true)
	info_col.add_child(score)
	if p.purgatory and s.phase == Rules.END:
		# PURGATORY is the big word, where the roll's value would be: no row of its own
		score.text = "PURGATORY"
		score.add_theme_font_size_override("font_size", px(26))
		banner = score
		var g6 := Control.new()   # at least 6 points between PURGATORY and the line under it
		g6.custom_minimum_size = Vector2(0, px(6))
		info_col.add_child(g6)
	text = _garamond_label(line, 17, line_col)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL   # what is left of the window's height (the box is fixed: nothing moves)
	info_col.add_child(text)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, extra_gap)
	v.add_child(sp)
	# the dice (round 3): 1 to 5 always at the level's size, left to right from the same place; 6 or more in the same
	# one row, smaller, as wide as the panel allows; never closer than 8 points to the panel's edge
	var faces: Array = []
	var empty := 0
	if s.phase == Rules.FATE:
		empty = p.dice - (1 if p.glance > 0 else 0)
		if p.glance > 0:
			faces = [p.glance]
	else:
		faces = p.last_roll
	# dice that arrive next turn (taken with Allure, or lent by a Strike or a Deal this turn): dashed slots, labelled
	var incoming: Array = []
	if s.phase != Rules.FATE:
		var n_in: int = maxi(0, p.dice - faces.size() - p.bought)
		var fresh_loans: Array = s.loans.filter(func(l): return l.taker == i and l.fresh)
		for l in fresh_loans.slice(maxi(0, fresh_loans.size() - n_in)):
			incoming.append(l.owner)
		for ar in arrivals:
			if ar.seat == i and incoming.size() < n_in:
				incoming.append(ar.from)
		while incoming.size() < n_in:
			incoming.append(-1)
	var count: int = faces.size() + empty + p.bought + incoming.size()
	var edge: float = maxf(0.0, 8.0 - float(lv.pad))
	var room: float = float(lv.u) - 32.0 - 2.0 * float(lv.pad) - 2.0 * edge
	var gpt: float = maxf(6.0, float(lv.gap))
	var dpt: float = float(lv.die5)
	if count > 5:
		gpt = 6.0
		dpt = minf(dpt, floorf((room - (count - 1) * gpt) / float(count)))
	var d: int = px(dpt)
	var gap: int = px(gpt)
	var flow := HBoxContainer.new()
	flow.add_theme_constant_override("separation", gap)
	flow.alignment = BoxContainer.ALIGNMENT_BEGIN
	var mine: Array = []
	for l in s.loans:
		if l.taker == i:
			mine.append(l)
	for k in incoming.size():
		for l in mine:
			if l.fresh and l.owner == incoming[k]:
				mine.erase(l)   # taken this turn: it waits in a dashed slot, not on a rolled die
				break
	var shown_dice := []
	var gone_at := -1
	for fl in flies:
		if fl.get("from", "") == "gone" and animate:
			gone_at = int(fl.index)
	var fi := 0
	for f in faces:
		if fi == gone_at:
			# Feast: the place of the die given up stays open while it flies, then closes (the others do not jump)
			var hole := Control.new()
			hole.custom_minimum_size = Vector2(d, d)
			hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hole.set_meta("gone", true)
			flow.add_child(hole)
		fi += 1
		var dd := _die(f, d)
		if p.purgatory and s.phase != Rules.FATE and f <= int(s.cfg.low_max):
			_ring(dd, RED_TEXT, px(2), true)
		elif last_r.get("escaped", false) and f <= int(s.cfg.low_max):
			_ring(dd, GOLD, px(2), true)
		shown_dice.append(dd)
		flow.add_child(dd)
	for k in empty:
		var dd := _die(0, d)
		shown_dice.append(dd)
		flow.add_child(dd)
	# the borrowed dice are the last ones rolled (or waiting)
	for k in mine.size():
		var idx: int = shown_dice.size() - mine.size() + k
		if idx >= 0 and idx < shown_dice.size():
			_loan_tag(shown_dice[idx], mine[k])
	for k in p.bought:
		var bd := _die(-1, d)
		bd.set_meta("bought", true)   # a bought die's slot: the first open one after the dice (where the buy flies to)
		flow.add_child(bd)
	for o in incoming:
		var dd := _die(-1, d, -1, ("FROM\n%s" % seat_tag(o)) if o >= 0 else "NEXT\nTURN")
		dd.set_meta("arriving", o)
		flow.add_child(dd)
	for dd in flow.get_children():
		dd.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var dice_box := MarginContainer.new()
	dice_box.add_theme_constant_override("margin_left", px(edge))
	dice_box.add_theme_constant_override("margin_right", px(edge))
	dice_box.add_child(flow)
	v.add_child(_hold(dice_box, px(lv.die5), 0.0, false))   # the same height for 1 to 9 dice
	tray = flow
	if big == str(p.points):
		panels[i].points = score
	else:
		var off_page := Label.new()   # the count animation writes the points here, not over the roll's value
		orphans.append(off_page)
		panels[i].points = off_page
	panels[i].roll = flow
	panels[i].active = true
	panels[i].node = pc
	panels[i].window = own_win
	_show_points(i, p.points)
	_pop_dice(i, faces if s.phase != Rules.FATE else [], flow)
	return pc


## The gold line under the score: +90 THIS ROLL, 3 DICE READY, IN PURGATORY.
func _gold_line(i: int) -> String:
	var p = s.seats[i]
	if s.phase == Rules.OVER:
		return "WINS WITH %d" % p.points
	if p.purgatory:
		return "IN PURGATORY"
	if s.phase == Rules.FATE:
		var n: int = p.dice - (1 if p.glance > 0 else 0)
		return "%d DICE READY" % n + (" + COPIED %d" % p.glance if p.glance > 0 else "")
	if s.phase == Rules.SWAP:
		return "SWAP BEFORE SCORING"
	return "%s THIS ROLL" % MatchLog.signed(p.last_score + int(shares[i][1]))


## The roll's effects in one short line, under the gold line (the match log has the full sentences).
func _roll_short(i: int) -> String:
	if i != s.turn or last_r.is_empty() or s.phase == Rules.FATE or s.phase == Rules.SWAP:
		return ""
	var r := last_r
	var bits := []
	if r.get("hubris", "") == "won":
		bits.append("Hubris won: %d more." % int(s.cfg.hubris_win_add))
	elif r.get("hubris", "") == "lost":
		bits.append("Hubris lost: the roll scores 0.")
	if r.get("glance", 0) > 0:
		bits.append("The copied %d counted." % r.glance)
	if r.get("drip", false):
		bits.append("Slow Drip: %d more." % int(s.cfg.drip_gain))
	if r.get("aura", false):
		bits.append("Lethargic: one die rolled twice.")
	if r.get("escaped", false):
		bits.append("Out of Purgatory.")
	elif r.get("purgatory", false) and Rules.lows(s.cfg, r.faces) < r.faces.size():
		bits.append("No 1, 2 or 3: still in Purgatory.")
	elif r.get("purgatory", false):
		bits.append("Every die 1 to 3: Purgatory.")
	if not shares[i][0].is_empty() and r.get("hubris", "") == "" and r.get("glance", 0) == 0 and not r.get("drip", false):
		bits.append(shares[i][0] + ".")
	return " ".join(bits)


## The hint line: what the player holding the phone does now, in one sentence.
func _hint(any_ability: bool) -> String:
	return _hint_now(any_ability)


## Points this seat still needs to win the final round: the leader's score less theirs, plus 1 if they sit before the
## leader (a tie goes to the later seat, so a seat after the leader only has to tie).
func need_to_win(seat: int) -> int:
	var fl := Rules.final_leader(s)
	if fl < 0:
		return 0
	var need: int = s.seats[fl].points - s.seats[seat].points + (1 if seat < fl else 0)
	return maxi(0, need)


## The three action buttons: Buy die, then the Sin's two abilities (an always-on one as a plain label).
func _actions() -> bool:
	return _ability_rows()


## An always-on ability: a plain label in the button row, not a button.
func _passive_label(key: String) -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 8, Vector2(px(4), px(4))))
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.custom_minimum_size = Vector2(0, px(L().btn))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	pc.add_child(v)
	var n := _cinzel_label(SHORT[key], 14, MUTED, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var l := _garamond_label("Always on", 16, MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	pc.set_meta("passive", key)
	return pc


## A button's one short line from what the rules say: its cost, Free, Used, or when it works.
func _short(key: String, why: String) -> String:
	if why == "":
		if key == "spark":
			return "Free"
		if Sins.tier(key) == 2:
			return "Free" if Rules.free_attack(s, s.turn, key) else "%d points" % Sins.cost(s.cfg, key)
		if key == "hubris":
			return "Beat %d" % Rules.hubris_target(s)
		if key == "glance":
			var gp := Rules.glance_pick(s, s.turn)
			return "Copy a %d" % s.seats[gp[0]].last_roll[gp[1]] if not gp.is_empty() else "Free"
		return "Free"
	if why == "Before you roll.":
		return "Before your roll"
	if why == "After your roll.":
		return "After your roll"
	if why == "Before scoring.":
		return "Before scoring"
	if why == "No abilities in Purgatory.":
		return "No abilities in Purgatory"
	if why == "Already used this turn.":
		return "used this turn"
	if why == Rules.ONE_A_TURN:
		return "one ability a turn"
	if why == Rules.NO_SPARK:
		return "No 5 or 6"
	if why == Rules.NO_SHARED:
		return "No pair"
	if why == Rules.TWO_RUNNING:
		return "Next turn"
	if why.begins_with("Tier 2 opens"):
		return "At %d" % int(s.cfg.tier2_at)
	if why.begins_with("Costs "):
		return "Need %d" % Sins.cost(s.cfg, key)
	if why == Rules.whisper_cross_text(s.cfg):
		return "To %d" % int(s.cfg.win)
	if why.begins_with("No other player shows") or why.begins_with("No die higher than"):
		return "No higher die"
	if why.begins_with("No Tier 1"):
		return "Nothing to copy"
	if why.begins_with("No die showing 1, 2 or 3"):
		return "No low die"
	if why.begins_with("No die showing 4, 5 or 6"):
		return "No 4, 5 or 6"
	if why.begins_with("No one can go below"):
		return "2 dice left"
	if why == "Not the same target twice running.":
		return "Last target"
	if why == "Wait for the roll to be scored.":
		return "After scoring"
	if why == "One Tier 1 a turn." or why == "One Tier 2 a turn.":
		return "one ability a turn"
	if why.begins_with("They do not have") or why.begins_with("They have neither"):
		return "Can't pay"
	if why == "They have not rolled yet.":
		return "No roll yet"
	if why == "They share no die value.":
		return "No match"
	if why.begins_with("You scored"):
		return "Scored %d+" % int(s.cfg.drip_under)
	if why == "Not used this round.":
		return "Not used"
	if why == "Not your turn.":
		return "Not your turn"
	if why == "Already armed.":
		return "Armed"
	if why == "No one has rolled yet.":
		return "No roll yet"
	if why == "Once a round.":
		return "Once a round"
	return why.trim_suffix(".")   # never a vague "Not now": the rules' own reason


func _view_handover() -> void:
	var p = s.seats[s.turn]
	var lines: Array = news[s.turn].slice(maxi(0, news[s.turn].size() - 3)) if news.size() > s.turn else []
	_page_pass(s.turn, "%s · %d points%s" % [sin_name(s.turn), p.points, " · in Purgatory" if p.purgatory else ""], "ready", "I'm %s" % seat_name(s.turn), _on_ready, lines)


func _view_fate() -> void:
	var any := _ability_rows()
	title.text = _hint_now(any)
	var p = s.seats[s.turn]
	var k := act_key() if not act.is_empty() and act.by == s.turn else ""
	if k == "hubris":
		var bar := Rules.hubris_target(s)
		buttons.add_child(_primary2("roll", "Roll with Hubris", "Beat %d: about %d%%. Win: +%d. Lose: 0." % [bar, hubris_odds(p.dice, bar, p.lethargic), int(s.cfg.hubris_win_add)], _on_roll))
		return
	if k == "glance":
		var gp := Rules.glance_pick(s, s.turn)
		var g: String = "One die shows %s's %d." % [seat_name(gp[0]), s.seats[gp[0]].last_roll[gp[1]]] if not gp.is_empty() else ""
		buttons.add_child(_primary2("roll", "Roll with Glance", g, _on_roll))
		return
	var n: int = p.dice - (1 if p.glance > 0 else 0)
	var words := ("Roll to escape" if p.purgatory else "Roll %s" % dice_text(n)) + (" + copied %d" % p.glance if p.glance > 0 else "")
	var b := _primary("roll", words, _on_roll)
	b.disabled = not act.is_empty()
	buttons.add_child(b)


## Lust has rolled: swap a die before scoring, or score it as it is (Whisper keeps its own moment).
func _view_swap() -> void:
	_ability_rows()
	title.text = _hint_now(true)
	buttons.add_child(_armed_primary("settle", "Score the roll", _on_settle))


func _view_gambit() -> void:
	var any := _ability_rows()
	title.text = _hint_now(any)
	buttons.add_child(_armed_primary("pass", "End turn", _on_pass))


func _view_end() -> void:
	_ability_rows()
	title.text = _hint_now(false)
	buttons.add_child(_armed_primary("pass", "End turn", _on_pass))


func _view_over() -> void:
	title.text = "%s wins with %d, the highest score of %d or more." % [seat_name(s.winner), s.seats[s.winner].points, int(s.cfg.win)]
	if s.tie:
		title.text += " A tie goes to the later player."
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	row.add_child(_action_button("log_win", "Match log", "Every move", false, _on_log))
	row.add_child(_action_button("end_sins", "Sins", "Pick again", false, to_sin_selection))
	row.add_child(_action_button("end_menu", "Menu", "Main menu", false, to_main_menu))
	buttons.add_child(row)
	buttons.add_child(_primary("end_restart", "Restart match", restart_match))


# ---- pass the phone

var pass_name: Label   # the pass-the-phone page's name


# ---- the ability page

## The title block: "PLAYER 1 · LUST", the ability's name in gold, one line of instruction.
func _ability_head(v: VBoxContainer, small: String, heading: String, line: String, small_color := MUTED) -> void:
	v.add_child(_cinzel_label(small, 12, small_color))
	title = _cinzel_label(heading, 24, GOLD)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title)
	text = _garamond_label(line, 17, BONE)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(text)


## A rule box of up to three short lines.
func _rule_box(v: VBoxContainer, lines: Array) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(PANEL, Color(0, 0, 0, 0), 0, 8, Vector2(px(14), px(12))))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", px(2))
	pc.add_child(col)
	for l in lines.slice(0, 3):
		var lab := _garamond_label(l, 16, BONE)
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(lab)
	v.add_child(pc)


## One big row a player (132 tall): their small window, name, dice at 36; the row is the button (key target<seat>).
## why: the reason they cannot be picked ("" when they can). chosen: picked. bright(face): a die drawn bone.
func _target_row(i: int, why: String, chosen: bool, bright: Callable, then: Callable, key := "") -> Control:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = why != ""
	b.custom_minimum_size = Vector2(0, px(L().row))
	var frame := GOLD if chosen else LINE
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _box(PANEL, frame, px(2) if chosen else px(1), 10, Vector2(0, 0)))
	b.pressed.connect(then)
	if key == "":
		key = "target%d" % i
	b.set_meta("key", key)
	b.set_meta("words", seat_name(i) + (" · " + why if why != "" else ""))
	btn[key] = b
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = px(12)
	h.offset_right = 0
	h.add_theme_constant_override("separation", px(12))
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var win := _sin_window(i, Vector2(px(L().row_win), px(L().row_win / WINDOW_RATIO)), "dimmed" if why != "" else "normal")
	win.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(win)
	var mid := VBoxContainer.new()
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_theme_constant_override("separation", px(6))
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(mid)
	# the name and the score on one line (0.29.0): the row itself is the button, so no "Tap to pick"
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", px(8))
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_cinzel_label(seat_name(i), 16, SEAT_COLORS[i] if why == "" else OFF, true))
	var sc := _cinzel_label(str(s.seats[i].points), 16, BONE if why == "" else OFF, true)
	sc.set_meta("score", true)
	top.add_child(sc)
	mid.add_child(top)
	if why != "":
		var rl := _garamond_label(why, 16, OFF)   # why it cannot be picked, on its own line under the name
		rl.set_meta("why", true)
		mid.add_child(rl)
	# the dice in rows of up to 5 (two even rows past 5), as large as 36 where the row's width allows
	var roll: Array = s.seats[i].last_roll
	var per_row: int = roll.size() if roll.size() <= 5 else int(ceil(roll.size() / 2.0))
	var room: float = float(L().u) - 32.0 - float(L().row_win) - 12.0 - 12.0 - 24.0 - 12.0 - 8.0
	var dpt: float = minf(36.0, (room - 5.0 * (per_row - 1)) / float(maxi(per_row, 1)))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", px(5))
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dice: HBoxContainer = null
	for j in roll.size():
		if j % maxi(per_row, 1) == 0:
			dice = HBoxContainer.new()
			dice.add_theme_constant_override("separation", px(5))
			dice.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rows.add_child(dice)
		dice.add_child(_die(roll[j], px(dpt), 1 if bright.call(roll[j]) else 0))
	mid.add_child(rows)
	if why == "":
		var mark := _Mark.new()   # a tick in a gold disc once picked, an empty ring before
		mark.on = chosen
		mark.color = GOLD if chosen else MUTED
		mark.custom_minimum_size = Vector2(px(24), px(24))
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mark.set_meta("mark", true)
		h.add_child(mark)
	# the row is as tall as what is in it, at least the level's row
	b.custom_minimum_size.y = maxf(px(L().row), h.get_combined_minimum_size().y + px(16))
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(px(12), 0)   # 12 to the right of the tick and the ring
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pad)
	return b


## A tick in a gold disc (picked) or an empty ring (open), drawn: the fonts have no tick.
class _Mark extends Control:
	var on := false
	var color := Color.WHITE
	func _draw() -> void:
		var r: float = minf(size.x, size.y) / 2.0
		var c := size / 2.0
		if on:
			draw_circle(c, r, color)
			var pts := PackedVector2Array([c + Vector2(-r * 0.45, 0), c + Vector2(-r * 0.1, r * 0.35), c + Vector2(r * 0.5, -r * 0.35)])
			draw_polyline(pts, BG, maxf(2.0, r * 0.22), true)
		else:
			draw_arc(c, r - 1.5, 0, TAU, 32, color, maxf(1.5, r * 0.12), true)


## A row of a player's dice to tap (keys d<seat>_<index>), for Spark of Rage, Whisper of Desire and Feast.
## allowed(face): can be tapped. why(face): the short mark on a die that cannot ("" for none).
func _dice_row(seat: int, allowed: Callable, why := Callable()) -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(PANEL, LINE, px(1), 10, Vector2(px(12), px(10))))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", px(12))
	pc.add_child(h)
	var win := _sin_window(seat, Vector2(px(56), px(56 / WINDOW_RATIO)), "normal")
	win.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(win)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", px(6))
	h.add_child(col)
	col.add_child(_cinzel_label(seat_name(seat), 16, SEAT_COLORS[seat], true))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", px(8))
	flow.add_theme_constant_override("v_separation", px(8))
	col.add_child(flow)
	var roll: Array = s.seats[seat].last_roll
	for j in roll.size():
		var ok: bool = allowed.call(roll[j])
		var mark: String = str(why.call(roll[j])) if (not ok and why.is_valid()) else ""
		flow.add_child(_die_button("d%d_%d" % [seat, j], roll[j], not ok, px(52), _on_die.bind(seat, j), mark))
	return pc


## A die you tap: a die drawn as a button. mark: a short reason under the number on a die that cannot be tapped.
func _die_button(key: String, face: int, off: bool, d: int, then: Callable, mark := "", picked := false, secret := false) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = off
	b.custom_minimum_size = Vector2(d, d)
	var high: bool = picked if secret else face > int(s.cfg.low_max)   # the secret pick: only the picked die is bright
	var fill := BONE if (high and not off) else Color(0, 0, 0, 0)
	var border := GOLD if picked else (LINE if off else MUTED)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _box(fill if st != "disabled" else Color(0, 0, 0, 0), border, px(3) if picked else px(1.5), 8, Vector2(0, 0)))
	b.text = str(face)
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", int(d * 0.5))
	var ink := DARK if (high and not off) else BONE
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, ink)
	b.add_theme_color_override("font_disabled_color", OFF)
	if mark != "":
		var ml := _garamond_label(mark, 12, RED_TEXT)
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ml.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		ml.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ml.set_anchors_preset(Control.PRESET_FULL_RECT)
		ml.offset_bottom = -px(2)
		b.add_child(ml)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## The bottom of the ability page: Cancel (Back) and, when the ability needs it, the confirm button.
func _ability_bottom(v: VBoxContainer, cancel := true, confirm: Button = null) -> void:
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	buttons = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", px(8))
	v.add_child(buttons)
	if cancel:
		var c := _outline_button("back", "Cancel", _on_back)
		if confirm != null:
			c.size_flags_horizontal = Control.SIZE_FILL
			c.custom_minimum_size.x = px(120)
		buttons.add_child(c)
	if confirm != null:
		buttons.add_child(confirm)


## The next choice an ability needs: what to copy, a player, the target's own choice, a die, or a secret die.
func _view_ability() -> void:
	var a: Dictionary = act.args
	var k := act_key()
	var by: int = act.by
	var card: Dictionary = Sins.card(k)
	var name: String = Sins.ability_name(act.key) + (", copying %s" % card.name if act.key == "grasp" and a.has("key") else "")
	var small := "%s · %s" % [seat_name(by).to_upper(), sin_name(by).to_upper()]
	var two: bool = only_other(by) >= 0
	var others := []
	for i in s.seats.size():
		if i != by:
			others.append(i)
	if k == "allure" and a.has("a") and not (a.has("pick_a") and a.has("pick_b")) and not act.ready:
		# before each secret pick: pass the phone
		var t: int = a.b if a.has("pick_a") else a.a
		_page_pass(t, "%s used Entangling Allure. Your pick is secret: keep the screen to yourself." % seat_name(by), "ready", "I'm %s" % seat_name(t), _on_secret_ready)
		return
	if ["strike", "deal"].has(k) and a.has("target") and not a.has("choice"):
		# the target chooses: the phone is with them
		var t: int = a.target
		var v := _page_col(14)
		var cost: int = int(s.cfg.strike_loss) if k == "strike" else int(s.cfg.deal_pay)
		var rounds := loan_words(int(s.cfg[k + "_rounds"]), "their")
		_ability_head(v, "PASS THE PHONE TO", seat_name(t), "%s used %s on you. Choose one." % [who(by), card.name], SEAT_COLORS[t])
		title.add_theme_color_override("font_color", SEAT_COLORS[t])
		var no_points := Rules.block(s, act.key, act_args({"choice": "points"}))
		var no_die := Rules.block(s, act.key, act_args({"choice": "die"}))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(8))
		row.add_child(_action_button("choose_points", "Lose %d" % cost if k == "strike" else "Pay %d" % cost, "points" if no_points == "" else _short(k, no_points), no_points != "", _on_choice.bind("points")))
		row.add_child(_action_button("choose_die", "Lend a die", rounds if no_die == "" else "2 dice left", no_die != "", _on_choice.bind("die")))
		v.add_child(row)
		_ability_bottom(v, false)
		return
	if k == "allure" and a.has("a") and not (a.has("pick_a") and a.has("pick_b")):
		# the secret pick (layout v2 Phase B): select a die, then lock it in
		_page_secret(a.b if a.has("pick_a") else a.a, a, by, two)
		return
	var v := _page_col(12)
	if act.key == "grasp" and not a.has("key"):
		_ability_head(v, small, name, "Copy a Tier 1 ability used this round.", SEAT_COLORS[by])
		var seen: Array = Rules.grasp_seen(s)
		if seen.is_empty():
			v.add_child(_garamond_label("Nothing was used this round.", 17, MUTED))
		for x in seen:
			var why := Rules.block(s, "grasp", {"key": x})
			v.add_child(_action_button("copy_" + x, Sins.ability_name(x), "Copy it" if why == "" else _short(x, why), why != "", _on_grasp_key.bind(x)))
		_ability_bottom(v)
	elif ["strike", "deal", "bite", "aura"].has(k) and not a.has("target"):
		_ability_head(v, small, name, "Pick 1 player.", SEAT_COLORS[by])
		for i in others:
			var why := Rules.block(s, act.key, act_args({"target": i}))
			v.add_child(_target_row(i, _short(k, why) if why != "" else "", false, func(f): return f > int(s.cfg.low_max), _on_target.bind(i)))
		_rule_box(v, [card.text if not two else Sins.text(k, 2)])
		_ability_bottom(v)
	elif k == "allure" and not a.has("a"):
		_ability_head(v, small, name, "Pick 2 players who share a die value.", SEAT_COLORS[by])
		var allure_why := func(i: int) -> String:
			if act.pair.has(i):
				return ""
			var w := Rules.block(s, "allure", {"a": i})
			if w != "":
				return _short("allure", w)
			if act.pair.size() == 1 and not Rules.shares_value(s, act.pair[0], i):
				return "No match with %s" % seat_name(act.pair[0])
			var any := false
			for pr in Rules.allure_pairs(s, by):
				any = any or pr.has(i)
			return "" if any else "No match"
		for i in others:
			# bright: the values this player shares with another who can still be picked
			var bright := func(f: int) -> bool:
				for j in others:
					if j != i and s.seats[j].last_roll.has(f) and (act.pair.is_empty() or act.pair.has(j) or act.pair.has(i)):
						return true
				return false
			v.add_child(_target_row(i, allure_why.call(i), act.pair.has(i), bright, _on_target.bind(i)))
		var hl := _garamond_label("Bright dice are the values they share.", 16, MUTED)
		v.add_child(hl)
		_rule_box(v, ["Each picks 1 die in secret.", "Match: you take one of them.", "No match: they swap dice."])
		var need: int = 2 - act.pair.size()
		var why := "" if need > 0 else Rules.block(s, "allure", {"a": act.pair[0], "b": act.pair[1]})
		var go := _primary("use", "Pick %d more player%s" % [need, "" if need == 1 else "s"] if need > 0 else "Entangle these two", _on_pair)
		go.disabled = need > 0 or why != ""
		go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_ability_bottom(v, true, go)
	elif k == "allure":
		# a match, and both can spare the die: Lust chooses
		# 0.29.0: both players stay on screen, their scores and dice with the matched value lit; the row is the Take button
		var face: int = s.seats[a.a].last_roll[a.pick_a]
		_ability_head(v, "PASS THE PHONE BACK TO %s" % seat_name(by).to_upper(), name, "Both picked a %d: a match. Tap the player whose die you take, to keep." % face, SEAT_COLORS[by])
		for i in [a.a, a.b]:
			v.add_child(_target_row(i, "", false, func(f): return f == face, _on_take.bind(i), "take%d" % i))
		_ability_bottom(v, false)
	elif k == "feast":
		_ability_head(v, small, name, "Tap one of your dice showing 4, 5 or 6.", SEAT_COLORS[by])
		v.add_child(_dice_row(by, func(f): return Rules.face_score(s.cfg, f) > 0))
		_rule_box(v, [Sins.text("feast", s.seats.size())])
		_ability_bottom(v)
	elif k == "whisper":
		# 0.29.0: the swap is taken for you (Rules.whisper_best: your lowest die for their highest it may take); you
		# choose only whose die. Each row lights the die you would get; a row with no swap says why.
		var copy: bool = act.key == "grasp"
		_ability_head(v, small, name, "Pick a player: your lowest die swaps for their highest.", SEAT_COLORS[by])
		for i in others:
			if s.seats[i].last_roll.is_empty():
				continue
			var why := Rules.block(s, act.key, act_args({"target": i}))
			var best := Rules.whisper_best(s, by, i, copy)
			var got: int = s.seats[i].last_roll[best[1]] if not best.is_empty() else -1
			var lit := [false]
			var bright := func(f: int) -> bool:
				# light one die only: the first showing the face you would get
				if f == got and not lit[0]:
					lit[0] = true
					return true
				return false
			v.add_child(_target_row(i, _short(k, why) if why != "" else "", false, bright, _on_target.bind(i)))
		_rule_box(v, ["Swap one of your dice for a higher die of another player's.", "Not if the swap is what takes you to %d." % int(s.cfg.win)])
		_ability_bottom(v)
	else:
		# spark: a die showing 5 or 6 of another player's last roll
		_ability_head(v, small, name, "Tap a die showing 5 or 6.", SEAT_COLORS[by])
		var low: int = int(s.cfg.spark_min)
		for i in others:
			if a.has("target") and a.target != i:
				continue
			if s.seats[i].last_roll.is_empty() or Rules.block(s, act.key, act_args({"target": i})) != "":
				continue
			v.add_child(_dice_row(i, func(f): return f >= low))
		_rule_box(v, [Sins.text("spark", s.seats.size())])
		_ability_bottom(v)


# ---- the final round, points and dice

## FINAL ROUND: the match log gets a line when it starts and each time the score to beat changes (the banner is drawn
## with the turn screen).
func _final_round() -> void:
	var w := Rules.final_leader(s)
	if w < 0 or s.phase == Rules.OVER:
		if w < 0:
			final_seen = ""
		return
	var pts: int = s.seats[w].points
	var key := "%d:%d:%d" % [s.round_number, w, pts]
	if key != final_seen:
		log.add(s.round_number, who(w), ("FINAL ROUND: on %d, the score to beat" if final_seen == "" else "the score to beat is now %d") % pts, 0, pts)
		final_seen = key


## A seat's points: counted from the last total shown to the new one, with a gold (gained) or red (lost) flash.
func _show_points(i: int, to: int) -> void:
	var lbl: Label = panels[i].points
	var was: int = seen_points[i] if seen_points.size() > i else to
	while seen_points.size() <= i:
		seen_points.append(to)
	lbl.text = str(to)
	if was == to or not animate or not lbl.is_inside_tree():
		if panels[i].get("active", false) or not panels[i].has("active"):
			seen_points[i] = to
		return
	seen_points[i] = to
	var from := was
	lbl.modulate = Color(1.0, 0.85, 0.45) if to > was else Color(1.0, 0.5, 0.45)
	var t := lbl.create_tween().set_parallel(true)
	t.tween_method(func(v: float): lbl.text = str(int(round(v))), float(from), float(to), ANIM_POINTS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(lbl, "modulate", Color.WHITE, ANIM_FLASH)


## The dice of a seat's last roll that are new since the last redraw pop in, one after another.
func _pop_dice(i: int, roll: Array, holder: Control) -> void:
	var was: Array = seen_rolls[i] if seen_rolls.size() > i else roll
	while seen_rolls.size() <= i:
		seen_rolls.append(roll.duplicate())
	if not animate or was == roll or not holder.is_inside_tree():
		return
	seen_rolls[i] = roll.duplicate()
	if was.size() == roll.size() + 1:
		var left: Array = was.duplicate()
		var gone_only := true
		for f in roll:
			if left.has(f):
				left.erase(f)
			else:
				gone_only = false
		if gone_only:
			return   # a die left the row (Feast, a die lent): the others stay as they are
	var k := 0
	var dice: Array = holder.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0)
	for j in dice.size():
		if j < was.size() and j < roll.size() and was[j] == roll[j] and was.size() == roll.size():
			continue
		var d: Control = dice[j]
		d.pivot_offset = d.custom_minimum_size / 2.0
		d.scale = Vector2(0.2, 0.2)
		d.modulate.a = 0.0
		var t := d.create_tween().set_parallel(true)
		t.tween_property(d, "scale", Vector2.ONE, ANIM_DIE).set_delay(k * ANIM_DIE_STEP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(d, "modulate:a", 1.0, ANIM_DIE * 0.5).set_delay(k * ANIM_DIE_STEP)
		k += 1


## The dice on a seat's row: rolled dice only (not unrolled outlines, not a bought die waiting for next turn).
func n_dice(i: int) -> Array:
	return panels[i].roll.get_children().filter(func(c): return c.has_meta("face") and int(c.get_meta("face")) > 0 and not c.is_queued_for_deletion())


# ---- the shared pieces (each built once, used everywhere)

## SinWindow: the slot a Sin's window art goes in, at the art's own shape (WINDOW_RATIO), shown whole, never cropped, no
## mask or arch of its own. A flat fill with the Sin's name until real_art is on. States: normal, leader (gold frame),
## purgatory (dim, dark red frame), dimmed. The window is the button that opens the Sin's card (key sin<seat>).
func _sin_window(i: int, sz: Vector2, state: String) -> Control:
	var sn: String = s.seats[i].sin
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = sz
	b.disabled = not Sins.INFO.has(sn)
	var frame := LINE
	var width := px(1)
	if state == "leader":
		frame = GOLD
		width = px(2)
	elif state == "purgatory":
		frame = PURG
		width = px(2)
	elif state == "hit":
		frame = OXBLOOD
		width = px(3)
	elif state == "target" or state == "picked":
		frame = GOLD
		width = px(3)
	elif state == "choose":
		frame = SEAT_COLORS[1]
		width = px(3)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art: Control
	if real_art and sn != "":
		var tr := TextureRect.new()
		tr.texture = load("res://assets/art/runtime/sins/%s_window.png" % sn)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art = tr
	else:
		var fillr := ColorRect.new()
		fillr.color = Color("2b2230")
		art = fillr
		var nl := _cinzel_label(sin_name(i).to_upper() if sn != "" else "", maxf(9.0, 11.0 * sz.x / px(114)) , MUTED)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.offset_bottom = -sz.y * 0.08
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fillr.add_child(nl)
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(art)
	var fr := Panel.new()
	fr.set_anchors_preset(Control.PRESET_FULL_RECT)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fr.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), frame, width, 0, Vector2(0, 0)))
	b.add_child(fr)
	if state == "purgatory" or state == "dimmed" or state == "hit":
		art.modulate = Color(0.55, 0.5, 0.52)   # only the art: a result or badge on the window stays bright
	b.pressed.connect(_on_window.bind(i))
	b.set_meta("key", "sin%d" % i)
	b.set_meta("button", b)
	b.set_meta("sin", sn)
	b.set_meta("state", state)
	btn["sin%d" % i] = b
	return b


## Plate: the name over the score, joined to the foot of a window. The leader's is gold with a small crown and dark
## words; in Purgatory, dark red.
func _plate(i: int, w: int, name_size: float, score_size: float) -> Control:
	var p = s.seats[i]
	var leader := _leader() == i
	var bg := GOLD if leader else (PURG if p.purgatory else PANEL)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(bg, Color(0, 0, 0, 0), 0, px(5), Vector2(px(5), px(3))))
	pc.custom_minimum_size = Vector2(w, 0)
	var nr := HBoxContainer.new()
	nr.add_theme_constant_override("separation", px(3))
	pc.add_child(nr)
	if leader:
		var cr := _Crown.new()
		cr.color = DARK
		cr.custom_minimum_size = Vector2(px(11), px(8))
		cr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nr.add_child(cr)
	var nm := _cinzel_label(seat_name(i).to_upper() if w >= px(100) else seat_tag(i), name_size, DARK if leader else (BONE if p.purgatory else SEAT_COLORS[i]), true)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.clip_text = true
	nr.add_child(nm)
	var pts := _cinzel_label(str(p.points), score_size * 0.62, DARK if leader else BONE, true)
	pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nr.add_child(pts)
	pc.set_meta("points", pts)
	return pc


## A small crown, drawn: the fonts have none.
class _Crown extends Control:
	var color := Color.BLACK
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(0, h * 0.25), Vector2(w * 0.28, h * 0.6), Vector2(w * 0.5, 0),
			Vector2(w * 0.72, h * 0.6), Vector2(w, h * 0.25), Vector2(w, h)]), color)


## Die: scoring (bone fill, dark number), non-scoring (outline, muted number), unrolled (face 0: an empty outline),
## bought (face -1: dashed outline, "New next turn", or "New" when small). A face below -1 is a non-scoring look for the
## face -2 - face (a die that cannot make a pair).
func _die(face: int, d: int, lit := -1, label := "NEW") -> Control:
	if pt_on:
		return _die_v2(face, d, label)
	var pc := Panel.new()
	pc.custom_minimum_size = Vector2(d, d)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shown: int = face if face > -2 else -2 - face
	var dulled: bool = face < -1
	var high: bool = shown > int(s.cfg.low_max) and not dulled
	if lit >= 0 and face > 0:
		high = lit == 1   # drawn bright or not by the caller (Allure: the values players share), not by its score
	var radius: int = maxi(2, int(d * 0.12))
	if face == -1:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var dash := _Dashed.new()
		dash.color = MUTED
		dash.radius = radius
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(dash)
		var nl := _cinzel_label(label, maxf(9.0, d / float(maxi(px(1), 1)) * 0.22), MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(nl)
		pc.set_meta("face", -1)
		pc.set_meta("ghost", true)
		return pc
	pc.add_theme_stylebox_override("panel", _box(BONE if high else Color(0, 0, 0, 0), Color(0, 0, 0, 0) if high else (LINE if face == 0 else MUTED), 0 if high else maxi(1, px(1.2)), radius, Vector2(0, 0)))
	if face != 0:
		var l := Label.new()
		l.text = str(shown)
		l.add_theme_font_override("font", cinzel_bold)
		l.add_theme_font_size_override("font_size", int(d * 0.55))
		l.add_theme_color_override("font_color", DARK if high else MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(l)
	pc.set_meta("face", shown if not dulled else shown)
	return pc


## A dashed outline, drawn (a bought die waiting for next turn).
class _Dashed extends Control:
	var color := Color.WHITE
	var radius := 4
	func _draw() -> void:
		var r := Rect2(Vector2(1, 1), size - Vector2(2, 2))
		var seg := maxf(4.0, size.x / 9.0)
		var w := maxf(1.5, size.x / 50.0)
		for side in 4:
			var a: Vector2
			var b: Vector2
			match side:
				0: a = r.position; b = Vector2(r.end.x, r.position.y)
				1: a = Vector2(r.end.x, r.position.y); b = r.end
				2: a = r.end; b = Vector2(r.position.x, r.end.y)
				3: a = Vector2(r.position.x, r.end.y); b = r.position
			var length := a.distance_to(b)
			var t := 0.0
			while t < length:
				draw_line(a.lerp(b, t / length), a.lerp(b, minf(t + seg * 0.6, length) / length), color, w)
				t += seg


## Action button: the name in Cinzel on top, ONE short line in Garamond under it (cost, Free, Bought, Used, Others' turns,
## None left; when it works, when off). No sentences inside. Off buttons are outlined and muted.
func _action_button(key: String, name: String, line: String, off: bool, then: Callable, h := 0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = off
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h if h > 0 else px(L().btn))
	b.add_theme_stylebox_override("normal", _box(PANEL, GOLD, px(1.5), 8, Vector2(0, 0)))
	b.add_theme_stylebox_override("hover", _box(PANEL, GOLD, px(1.5), 8, Vector2(0, 0)))
	b.add_theme_stylebox_override("pressed", _box(PANEL.lightened(0.08), GOLD, px(1.5), 8, Vector2(0, 0)))
	b.add_theme_stylebox_override("disabled", _box(Color(0, 0, 0, 0), LINE, px(1), 8, Vector2(0, 0)))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var n := _cinzel_label(name, 14, OFF if off else BONE, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(n)
	var l := _garamond_label(line, 16, OFF if off else MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	b.pressed.connect(then)
	b.set_meta("key", key)
	b.set_meta("words", name + " · " + line)
	btn[key] = b
	return b


## What a button says, for the tests and the screen reader: an action button's name and line; else its text.
func words_of(key: String) -> String:
	if not btn.has(key):
		return ""
	var b: Button = btn[key]
	return str(b.get_meta("words", b.text))


## Primary button: full width, gold, one a screen, at the bottom.
func _primary(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.custom_minimum_size = Vector2(0, px(L().btn))
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", px(17))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, _box(GOLD if st != "pressed" else GOLD.darkened(0.15), Color(0, 0, 0, 0), 0, 8, Vector2(px(8), px(4))))
	b.add_theme_stylebox_override("disabled", _box(Color(0, 0, 0, 0), LINE, px(1), 8, Vector2(px(8), px(4))))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, DARK)
	b.add_theme_color_override("font_disabled_color", OFF)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## An outlined button: Cancel, Keep playing, Log, Menu.
func _outline_button(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, px(L().btn))
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", px(15))
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _box(Color(0, 0, 0, 0) if st != "pressed" else PANEL, LINE.lightened(0.3), px(1), 8, Vector2(px(10), px(4))))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, BONE)
	b.add_theme_color_override("font_disabled_color", OFF)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## The top bar's small buttons (Log, Menu): outlined, 44 tall.
func _small_button(key: String, label: String, then: Callable) -> Button:
	var b := _outline_button(key, label, then)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.custom_minimum_size = Vector2(px(58), px(44))
	b.add_theme_font_size_override("font_size", px(14))
	return b


## A flat box style: fill, border colour and width, corner radius, content margins (x, y).
func _box(fill: Color, border: Color, width: int, radius: int, margin: Vector2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(px(radius) if radius > 0 else 0)
	sb.content_margin_left = margin.x
	sb.content_margin_right = margin.x
	sb.content_margin_top = margin.y
	sb.content_margin_bottom = margin.y
	sb.anti_aliasing = true
	return sb


## The kit (ui/kit.gd): the gold frame with fleur ends, gold words and the shine. The one control to press now, on
## every page (Ben, 2026-12-06: every primary button gets its fleur ends). h: the button's height, viewport units.
var shine_still := -1.0   # where the shine's band stands while held: -1 for none; the contrast check sets 0.5, its brightest over the words


func _kit_primary(b: Button, h: float) -> void:
	Kit.button(b, "frame_gold", h)
	_kit_ink(b, GOLD)
	_kit_shine(b)


## The shine on a control wearing the gold frame: the room's own band and timing (ui/room.gd, the band crossing PLAY)
## at the kit's strength (Kit.FRAME_SHINE), held while still, headless or with Reduce Motion on.
func _kit_shine(c: Control) -> void:
	var sh = Kit.shine(c, motion_held(), shine_still)
	sh.band = Room.SHINE_BAND
	sh.cross_s = Room.SHINE_S
	sh.every_s = Room.IDLE_S
	sh.gain = Kit.FRAME_SHINE   # stronger than the main menu's own (Room.SHINE_LIGHT), which stays as it is (Ben, 2026-12-06)


## Is every motion of the kit and the candlelight held: still or headless (animate off), or Reduce Motion on?
func motion_held() -> bool:
	return not animate or reduce_motion


## A button's words in one color in every state but off (muted).
func _kit_ink(b: Button, col: Color) -> void:
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, col)
	b.add_theme_color_override("font_disabled_color", MUTED)


func _cinzel_label(t: String, pts: float, color: Color, bold := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", _tight(cinzel_bold if bold else cinzel, fpx(pts), 0.2, 0.25))
	l.add_theme_font_size_override("font_size", fpx(pts))
	l.add_theme_color_override("font_color", color)
	return l


var tight_fonts := {}   # [font, size] -> the font with the empty line height above and below trimmed


## The font at this pixel size with part of its line box trimmed (top and bottom, in ems): Cinzel's line is 1.35 em for
## 0.7 em capitals, so a label of it is about twice as tall as its words.
func _tight(base: Font, size_px: int, top: float, bottom: float) -> Font:
	var k := "%d:%d" % [base.get_instance_id(), size_px]
	if not tight_fonts.has(k):
		var f := FontVariation.new()
		f.base_font = base
		if base is FontVariation:
			# a variation of a variation drops the inner one's weight: carry the font file and the weight over
			f.base_font = base.base_font
			f.variation_opentype = base.variation_opentype
		f.spacing_top = -int(round(size_px * top))
		f.spacing_bottom = -int(round(size_px * bottom))
		tight_fonts[k] = f
	return tight_fonts[k]


## A Garamond sentence: never under 16 points.
func _garamond_label(t: String, pts: float, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	var fs := fpx(maxf(pts, 16.0) if pts >= 14.0 else pts)
	l.add_theme_font_override("font", _tight(garamond, fs, 0.12, 0.08))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	return l


# ---- the result card

## Drawn from result at each redraw: the ability's name in gold (FREE when free), the user's window, an arrow and the
## target's (dimmed, red frame), the change huge, from and to, one short line, and Continue.
func _fill_result() -> void:
	for c in result_card.get_children():
		if c.has_meta("bleed"):
			continue
		result_card.remove_child(c)
		c.queue_free()
	if result.is_empty():
		return
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_top", page_top)
	m.add_theme_constant_override("margin_bottom", page_bottom)
	m.add_theme_constant_override("margin_left", px(16))
	m.add_theme_constant_override("margin_right", px(16))
	result_card.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(12))
	m.add_child(v)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	result_title = _cinzel_label(Sins.ability_name(result.key), 26, GOLD)
	result_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(result_title)
	if result.free:
		var pill := PanelContainer.new()
		pill.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), GOLD, px(1), 10, Vector2(px(10), px(1))))
		pill.add_child(_cinzel_label("FREE", 11, GOLD))
		var pc := CenterContainer.new()
		pc.add_child(pill)
		v.add_child(pc)
	var targets: Array = result.targets
	var w: float = 140.0 if targets.size() < 2 else 96.0
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", px(10))
	row.add_child(_result_seat(result.by, w, "leader"))
	if not targets.is_empty():
		var ar := _garamond_label("→", 40, MUTED)
		ar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ar.size_flags_vertical = Control.SIZE_FILL
		row.add_child(ar)
	for x in targets:
		row.add_child(_result_seat(x, w, "hit" if x == result.shown and result.change < 0 else "normal"))
	v.add_child(row)
	if result.change != 0:
		var big := _cinzel_label(MatchLog.signed(result.change).replace("-", "−"), 96, BONE, true)
		big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(big)
		result_changes = _garamond_label("%d → %d" % [result.from, result.to], 20, MUTED)
	else:
		result_changes = _garamond_label("No points changed.", 20, MUTED)
	result_changes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(result_changes)
	result_text = _garamond_label(result.line, 17, MUTED)
	result_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(result_text)
	for l in result.dice:
		var dl := _garamond_label(l, 17, MUTED)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(dl)
	var sp2 := Control.new()
	sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp2)
	if result.away or result.by != s.turn:
		var hb := _garamond_label("Hand the phone back", 17, MUTED)
		hb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(hb)
	result_btn = _primary("result_ok", "Continue as %s" % seat_name(s.turn), _on_result_ok)
	v.add_child(result_btn)


## A seat on the result card: the window (not a button here), the name under it.
func _result_seat(i: int, w: float, state: String) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", px(6))
	var win := _sin_window(i, Vector2(px(w), px(w / WINDOW_RATIO)), state)
	win.disabled = true
	win.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(win)
	var n := _cinzel_label(seat_name(i), 15, SEAT_COLORS[i], true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(n)
	return col


# ---- the cards over the table (built once)

## A card covers the table: while it is up, its buttons are the only ones. Layout v2 Phase B: the card on top is filled
## again at each redraw, in layout points (_fill_*), and only its buttons are in btn.
func _cards() -> void:
	pick_card.visible = picking
	var top: Control = null
	if notes_card.visible:
		top = notes_card
	elif rules_page.visible:
		top = rules_page
	elif confirm_card.visible:
		top = confirm_card
	elif log_card.visible:
		top = log_card
	elif game_menu.visible:
		top = game_menu
	elif main_menu.visible:
		top = main_menu
	elif picking:
		top = pick_card
	elif howto.visible:
		top = howto
	elif sin_card.visible:
		top = sin_card
	if top == null:
		return
	btn = {}
	pt_on = true
	lay = _frames()
	_pb_clear(top)
	match top:
		notes_card: _fill_notes()
		confirm_card: _fill_confirm()
		log_card: _fill_log_card()
		game_menu: _fill_game_menu()
		main_menu: _fill_main()
		pick_card: _fill_pick()
		howto: _fill_howto()
		rules_page: _fill_rules()
		sin_card: _fill_sin_card()
	pt_on = false


## What changed since the last redraw is shown moving: a new view fades in, a card put up rises.
func _transitions() -> void:
	var cards := [rules_page.visible, sin_card.visible, log_card.visible, pick_card.visible, false, game_menu.visible, confirm_card.visible, false, notes_card.visible]   # the result card: no animation yet
	if animate and main_menu.visible and not seen_menu:
		_menu_in()
	seen_menu = main_menu.visible
	var vkey := "%s:%s:%d" % [view, s.phase, s.turn]
	if v2_on:
		vkey = "%s:%d" % [view, s.turn]   # layout v2: the turn screen stays put through a turn; only its dice and numbers move
	if animate and vkey != seen_view and page != null:
		page.modulate.a = 0.0
		var t := page.create_tween()
		t.tween_property(page, "modulate:a", 1.0, ANIM_VIEW).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	seen_view = vkey
	if animate:
		var nodes := [howto, sin_card, log_card, pick_card, main_menu, game_menu, confirm_card, result_card, notes_card]
		for i in nodes.size():
			if cards[i] and not (seen_cards.size() > i and seen_cards[i]):
				_card_in(nodes[i])
	seen_cards = cards
	_effects()


## A card over the table fades in and rises.
func _card_in(card: Control) -> void:
	card.modulate.a = 0.0
	card.offset_top = ANIM_RISE * 1.5
	card.offset_bottom = ANIM_RISE * 1.5
	var t := card.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(card, "modulate:a", 1.0, ANIM_CARD)
	t.tween_property(card, "offset_top", 0.0, ANIM_CARD)
	t.tween_property(card, "offset_bottom", 0.0, ANIM_CARD)


## Every Button under a card, in order.
func _buttons_in(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button:
			out.append(c)
		out.append_array(_buttons_in(c))
	return out


## The key a button was made with (btn keeps the last one made under each key; the cards' buttons are made once).
func _key_of(b: Button) -> String:
	return str(b.get_meta("key", ""))


# ---- building

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var th := Theme.new()
	th.default_font = garamond
	th.default_font_size = SIZE_TEXT
	th.set_color("font_color", "Label", TEXT)
	theme = th
	var bg := ColorRect.new()
	bg.color = BG
	add_child(_bleed(bg))
	var top := MARGIN_TOP   # inside the safe area: _apply_safe insets the whole screen
	var bottom := MARGIN_BOTTOM
	page_top = top
	page_bottom = bottom
	view_root = Control.new()
	view_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view_root)

	# the cards: empty overlays, filled at each redraw in layout points (layout v2 Phase B, _cards)
	howto = _overlay(BG)
	add_child(howto)
	sin_card = _overlay(BG)
	add_child(sin_card)
	log_card = _overlay(BG)
	add_child(log_card)
	pick_card = _overlay(BG)
	add_child(pick_card)
	pick_room = Room.new()   # picker v2: the candlelit room behind the Sin pick, its lettering and dice hidden
	pick_room.name = "pick_room"
	pick_room.active = false
	pick_card.add_child(_bleed(pick_room))
	pick_room.applied.connect(_pick_room_bare)
	# the main menu: the room (ui/room.gd) reaching the screen's edges, and over it the title and buttons, in the safe area
	main_menu = Control.new()
	main_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(main_menu)
	room = Room.new()
	room.name = "room"
	room.active = false
	main_menu.add_child(_bleed(room))
	room.pushed.connect(_play_now)
	room.applied.connect(_menu_look)
	room.cue.connect(_on_room_cue)
	room.skipped.connect(_on_intro_skipped)
	main_menu.visible = false
	game_menu = _overlay(Color(0, 0, 0, 0.62))
	add_child(game_menu)
	game_menu.visible = false
	confirm_card = _overlay(Color(0.03, 0.02, 0.04, 0.9))
	add_child(confirm_card)
	confirm_card.visible = false
	notes_card = _overlay(Color(0.03, 0.02, 0.04, 0.9))
	add_child(notes_card)
	notes_card.visible = false
	rules_page = _overlay(BG)
	add_child(rules_page)
	rules_page.visible = false
	_build_result()


## A compact card in the middle of a dimmed screen (the Menu, the confirm): returns its column.
func _compact_card(parent: Control) -> VBoxContainer:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(c)
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.border_color = LINE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(24)
	sb.set_content_margin_all(48)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", sb)
	c.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(840, 0)
	v.add_theme_constant_override("separation", 24)
	pc.add_child(v)
	return v


## A centred column of the content width inside parent, between the safe margins.
func _page(parent: Control, top: int, bottom: int, gap: int) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_bottom", bottom)
	parent.add_child(margin)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(h)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(W, 0)
	v.add_theme_constant_override("separation", gap)
	h.add_child(v)
	return v


## One Sin in the picker (key pick_<sin>): its name and a line for each ability; a Sin already taken is dimmed and off.
func _pick_entry(sin: String) -> Control:
	var by: int = picks.find(sin)
	var taken := by >= 0
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.alignment = BoxContainer.ALIGNMENT_BEGIN
	var w := 226
	var b := Button.new()
	b.disabled = taken
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, w / WINDOW_RATIO)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var tr := TextureRect.new()
	tr.texture = load("res://assets/art/runtime/sins/%s_window.png" % sin)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tr)
	var fr := Panel.new()
	fr.set_anchors_preset(Control.PRESET_FULL_RECT)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sel := sin == pick_sel
	fr.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), GOLD if sel else LINE, 8 if sel else 3, 0, Vector2(0, 0)))
	b.add_child(fr)
	if taken:
		b.modulate = Color(0.45, 0.42, 0.45)
	b.pressed.connect(_on_pick.bind(sin))
	b.set_meta("key", "pick_" + sin)
	btn["pick_" + sin] = b
	col.add_child(b)
	var nm := _cinzel_label(sin.to_upper(), 13, GOLD if sel else (OFF if taken else BONE), true)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(nm)
	if taken:
		var tk := _garamond_label(seat_name(by), 16, OFF)
		tk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(tk)
	return col


## A card's label, in pixels of the 1080-wide screen: Garamond, or Cinzel for a heading.
func _card_label(t: String, size_px: int, color: Color, heading := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", cinzel if heading else garamond)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	return l


## A card's label (kept name).
func _label(t: String, size_px: int, color: Color) -> Label:
	return _card_label(t, size_px, color)


func _row(items: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	for c in items:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
	return h


## A card's button, kept in btn under its key. main: the one to tap next (gold). chosen: a picked option (bone).
func _button(key: String, label: String, then: Callable, main := false, off := false, chosen := false) -> Button:
	var b := Button.new()
	b.text = label
	b.disabled = off
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, BUTTON_H)
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", SIZE_TEXT)
	var fill := GOLD if main else (BONE if chosen else PANEL)
	var ink := DARK if (main or chosen) else TEXT
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = BG if st == "disabled" else (fill.darkened(0.2) if st == "pressed" else fill)
		sb.border_color = LINE
		sb.set_border_width_all(0 if (main or chosen) else 3)
		sb.set_corner_radius_all(16)
		sb.set_content_margin_all(8)
		b.add_theme_stylebox_override(st, sb)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, ink)
	b.add_theme_color_override("font_disabled_color", OFF)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


# ---- 0.30.0: everything happens on the turn screen (docs/layout-mock, docs/layout-audit.md)

## What a window shows while an ability is armed: {target} (tap it to fire, with a badge saying what it does), {picked}
## (Allure's first pick), {choose} (Strike or Deal: its two choices on it), or {why} (greyed, the reason). {} if nothing.
func _arm_info(i: int) -> Dictionary:
	if act.is_empty() or view != "turn":
		return {}
	var k := act_key()
	var by: int = act.by
	var a: Dictionary = act.args
	if i == by:
		return {}
	if act.key == "grasp" and not a.has("key"):
		return {}
	match k:
		"allure":
			if a.has("pick_a") and a.has("pick_b"):
				if not [a.a, a.b].has(i):
					return {}
				var ok: bool = allure_takes().has(i)
				return {"target": true, "badge": "take the %d" % s.seats[a.a].last_roll[a.pick_a]} if ok else {"why": "2 dice left"}
			if act.pair.has(i):
				return {"picked": true, "badge": "picked"}
			var w := Rules.block(s, "allure", {"a": i})
			if w != "":
				return {"why": _short("allure", w)}
			if act.pair.size() == 1:
				if not Rules.shares_value(s, act.pair[0], i):
					return {"why": "No match"}
				return {"target": true, "badge": "shares a %d" % _shared(act.pair[0], i)}
			for pr in Rules.allure_pairs(s, by):
				if pr.has(i):
					return {"target": true}
			return {"why": "No match"}
		"strike", "deal", "bite", "aura", "spark", "whisper":
			if a.has("target"):
				return {"choose": true} if a.target == i and ["strike", "deal"].has(k) else {}
			if ["spark", "whisper"].has(k) and s.seats[i].last_roll.is_empty():
				return {"why": "No roll yet"}
			var why := Rules.block(s, act.key, act_args({"target": i}))
			if why != "":
				return {"why": _short(k, why)}
			return {"target": true, "badge": _badge_words(k, i)}
	return {}


## The value two players' last rolls share (the highest).
func _shared(x: int, y: int) -> int:
	var best := 0
	for f in s.seats[x].last_roll:
		if s.seats[y].last_roll.has(f):
			best = maxi(best, f)
	return best


## A target's badge: what firing on this window does, in a few words.
func _badge_words(k: String, i: int) -> String:
	var by: int = act.by
	var q = s.seats[i]
	var sup: int = int(s.cfg.superiority_loss) if q.sin == "pride" and q.armed and not q.purgatory else 0
	var cost: int = 0 if act.key == "grasp" else Rules.cost_now(s, by, act.key)
	match k:
		"bite":
			var stolen: int = mini(int(s.cfg.bite_steal), q.points)
			return "you %s, %s\u00a0-%d" % [_sgn(stolen - cost - sup), seat_tag(i), stolen]   # the player and their loss on one line
		"aura":
			return "you %s, %s\u00a0slowed" % [_sgn(int(s.cfg.aura_gain) - cost - sup), seat_tag(i)]
		"strike":
			return "-%d or a die" % int(s.cfg.strike_loss)
		"deal":
			return "pay %d or a die" % int(s.cfg.deal_pay)
		"spark":
			# read by whoever holds the phone (on another's turn, not Wrath): names, never "you" or "their"; what an armed
			# Pride's Superiority costs on a line of its own, and nothing when it costs nothing
			var words := "reroll %d" % q.last_roll[_spark_die(i)]   # under the seat's own window: the seat is where it is shown
			if sup > 0:
				words += "\n%s -%d" % ([sin_name(by), sup] if by != s.turn else ["you", sup])
			return words
		"whisper":
			var best := Rules.whisper_best(s, by, i, act.key == "grasp")
			if best.is_empty():
				return ""
			var gave: int = s.seats[by].last_roll[best[0]]
			var got: int = q.last_roll[best[1]]
			var gain: int = Rules.face_score(s.cfg, got) - Rules.face_score(s.cfg, gave)
			return ("+%d: " % gain if gain > 0 else "") + "your %d for %d" % [gave, got]
	return ""


## The marks on a window: the target badge, the result of the last ability, Strike's or Deal's two choices.
func _window_marks(win: Control, i: int, info: Dictionary) -> void:
	var words := str(info.get("badge", ""))
	if words != "":
		words = words.left(1).to_upper() + words.substr(1)   # a capital first letter, as on the rows
	var red := false
	if words == "" and flash.has(i):
		words = str(flash[i])
		red = words.begins_with("-")
	if words != "":
		var pc := PanelContainer.new()
		var is_result: bool = info.get("badge", "") == "" and flash.has(i)
		var head: String = words.split(" ")[0]
		var number: bool = (head.begins_with("-") or head.begins_with("+")) and head.substr(1).is_valid_int()
		var col: Color = RED_TEXT if red else GOLD
		pc.add_theme_stylebox_override("panel", _box(Color(BG, 0.95 if is_result else 0.9), col, px(2) if is_result else px(1), px(10), Vector2(px(3), px(3))))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var col_v := VBoxContainer.new()
		col_v.add_theme_constant_override("separation", 0)
		col_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(col_v)
		if number and is_result:
			# the change itself, large and bright, as the mock draws it; anything else it did in a small line under
			var big := _cinzel_label(head, 30, RED_TEXT if head.begins_with("-") else GOLD, true)
			big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col_v.add_child(big)
			var rest := words.substr(head.length()).strip_edges()
			if rest != "":
				var rl := _garamond_label(rest, 16, BONE)
				rl.set_meta("badge_text", true)
				rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				col_v.add_child(rl)
		else:
			# round 4: one fixed box, two lines tall whether the words take one line or two, never wider than the window
			var l: Label = _garamond_label(words, 16, col)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(0, _lines_h(2, 16))
			l.size_flags_vertical = Control.SIZE_EXPAND_FILL
			l.set_meta("badge_text", true)   # two lines at most (the layout test counts them)
			col_v.add_child(l)
		win.add_child(pc)
		# inside the window, 2 points from each side; a target's box the same size for every badge
		pc.anchor_left = 0.0
		pc.anchor_right = 1.0
		pc.anchor_top = 0.0
		pc.anchor_bottom = 0.0
		pc.offset_left = px(2)
		pc.offset_right = -px(2)
		pc.offset_top = win.custom_minimum_size.y * 0.28
		pc.offset_bottom = win.custom_minimum_size.y * 0.28
		pc.clip_contents = false
		pc.set_meta("badge", words)
		pc.set_meta("badge_box", true)
	if info.get("target", false) or info.get("picked", false):
		btn["target%d" % i] = win.get_meta("button")
		win.set_meta("words", words)
	if info.get("choose", false):
		var k := act_key()
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", px(8))
		win.add_child(box)
		var no_points := Rules.block(s, act.key, act_args({"choice": "points"}))
		var no_die := Rules.block(s, act.key, act_args({"choice": "die"}))
		var loss: int = int(s.cfg.strike_loss) if k == "strike" else int(s.cfg.deal_pay)
		box.add_child(_choice_button("choose_points", ("Lose %d" if k == "strike" else "Pay %d") % loss, "", no_points != "", _on_choice.bind("points")))
		var turns: int = int(s.cfg[k + "_rounds"])
		box.add_child(_choice_button("choose_die", "Lend a die", ("%d turns" % turns if turns != 1 else "1 turn") if no_die == "" else "2 dice left", no_die != "", _on_choice.bind("die")))
		_pin_bottom(box, px(44) * 2 + px(8), px(13))


## One of Strike's or Deal's choices, on the target's window: at least 44 points tall.
func _choice_button(key: String, name: String, small: String, off: bool, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = off
	b.custom_minimum_size = Vector2(0, px(44))
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _box(BG if st != "pressed" else PANEL, SEAT_COLORS[1] if st != "disabled" else LINE, px(2), 8, Vector2(px(3), px(2))))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var n := _cinzel_label(name, 12, OFF if off else BONE, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	if small != "":
		var l := _garamond_label(small, 16, OFF if off else MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	b.pressed.connect(then)
	b.set_meta("key", key)
	b.set_meta("words", name + (" · " + small if small != "" else ""))
	btn[key] = b
	return b


## The top bar's pot: the spare dice, always on screen.
func _pot() -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), LINE, px(1), px(16), Vector2(px(10), px(4))))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", px(6))
	pc.add_child(h)
	var d := Panel.new()
	d.custom_minimum_size = Vector2(px(14), px(14))
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d.add_theme_stylebox_override("panel", _box(BONE, Color(0, 0, 0, 0), 0, px(3), Vector2(0, 0)))
	h.add_child(d)
	pot_label = _cinzel_label("POT %d" % s.supply, 14, BONE, true)
	pot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(pot_label)
	pc.set_meta("key", "pot")
	pot_chip = pc
	return pc


## The ability rows: the Sin's two abilities, then Buy a die, always in this order and always there; greyed with the
## reason when they cannot be used. The row shows what using it would do. Armed, it says what a second tap does.
func _ability_rows() -> bool:
	var p = s.seats[s.turn]
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", px(4 if level == "small" else 8))
	var any := false
	var armed_key := act_key() if not act.is_empty() and act.by == s.turn else ""
	if Sins.INFO.has(p.sin):
		for tk in ["t1", "t2"]:
			var key: String = Sins.INFO[p.sin][tk].key
			var name: String = Sins.ability_name(key)
			if Sins.PASSIVE.has(key):
				col.add_child(_row_button(key, name, _row_out(key), true, func(): pass, false, 0, false, true))
				continue
			var mine: bool = armed_key != "" and act.key == key
			if mine:
				# round 4, one pattern for every armed ability: the ability on the left (gold: Confirm where a tap
				# confirms it, else a gold outline saying what to tap), and its own Cancel button on the right
				var k := act_key()
				if ["feast", "superiority", "drip"].has(k):
					col.add_child(_confirm_row(key, "Confirm " + Sins.ability_name(k), _confirm_out(k)))
				else:
					col.add_child(_armed_row(key, name, _armed_note()))
				any = true
				continue
			var why := Rules.block(s, key)
			var out := ""
			if not act.is_empty():
				why = "armed"   # round 4: while anything is armed, the other rows say so (not "After your roll")
				out = _armed_reason()
			else:
				out = _row_out(key) if why == "" else _short(key, why)
			col.add_child(_row_button(key, name, out, why != "", _on_ability.bind(key, s.turn)))
			any = any or why == ""
	# Buy a die
	var off := Rules.max_buy(s) == 0 or not act.is_empty()
	var line := "-%d, %s next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)]
	if not act.is_empty():
		line = _armed_reason()
	elif p.purgatory:
		line = "No buying in Purgatory"
	elif s.phase == Rules.FATE or s.phase == Rules.SWAP:
		line = "After your roll"
	elif p.bought >= int(s.cfg.buys_a_turn):
		line = "Bought this turn"
	elif s.supply < 1:
		line = "The pot is empty"
	elif p.points < int(s.cfg.die_cost):
		line = "Need %d" % int(s.cfg.die_cost)
	col.add_child(_row_button("buy", "Buy a die", line, off, _on_buy))
	any = any or not off
	buttons.add_child(col)
	# Jealous Grasp with more than one ability to copy: the Copy buttons take the places of the greyed rows (no row is
	# added: nothing under them moves)
	if armed_key != "" and act.key == "grasp" and not act.args.has("key"):
		var opts: Array = _grasp_options()
		var slots: Array = []
		for r in col.get_children():
			if r != btn.get("grasp") and not r.is_ancestor_of(btn.get("grasp")):
				slots.append(r)
		var per: int = int(ceil(opts.size() / float(maxi(slots.size(), 1))))
		var n := 0
		for r in slots:
			if n >= opts.size():
				break
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", px(8))
			row.custom_minimum_size = Vector2(0, px(L().act))
			for x in opts.slice(n, n + per):
				var b := _row_button("copy_" + x, "Copy " + SHORT.get(x, x), _row_out(x) if per == 1 else "", false, _on_grasp_key.bind(x), false, 0, per > 1)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(b)
			n += per
			var at: int = r.get_index()
			col.remove_child(r)
			r.queue_free()
			col.add_child(row)
			col.move_child(row, at)
		for tk in btn.keys():
			if btn[tk] is Node and btn[tk].is_queued_for_deletion():
				btn.erase(tk)
	return any


## What using an ability would do, for its row.
func _row_out(key: String) -> String:
	var by: int = s.turn
	var p = s.seats[by]
	var cfg: Dictionary = s.cfg
	var c: int = Rules.cost_now(s, by, key)
	var pay := "Free: " if Rules.free_attack(s, by, key) else ("-%d: " % c if c > 0 else "")
	match key:
		"spark":
			return "They reroll their %d" % _spark_face()
		"strike":
			return pay + "they lose %d or lend a die" % int(cfg.strike_loss)
		"deal":
			return pay + "pay %d or lend a die" % int(cfg.deal_pay)
		"whisper":
			return "your lowest for a higher die"
		"allure":
			return pay + "2 who share a number"
		"glance":
			var gp := Rules.glance_pick(s, by)
			return "copy %s's %d" % [seat_name(gp[0]), s.seats[gp[0]].last_roll[gp[1]]] if not gp.is_empty() else "copy the highest die"
		"grasp":
			var names := []
			for k in _grasp_options():
				names.append(SHORT.get(k, k))
			return pay + "copy " + (", ".join(names) if not names.is_empty() else "a free ability")
		"hubris":
			var bar := Rules.hubris_target(s)
			return "Beat %d: about %d%%, +%d or 0" % [bar, hubris_odds(p.dice, bar, p.lethargic), int(cfg.hubris_win_add)]
		"superiority":
			return pay + "first attacker loses %d" % int(cfg.superiority_loss)
		"feast":
			var j := _feast_die(by)
			return "+%d, your %d goes to the pot" % [int(cfg.feast_gain), p.last_roll[j]] if j >= 0 else "+%d for a 4, 5 or 6" % int(cfg.feast_gain)
		"bite":
			if Rules.free_attack(s, by, key):
				return "Free: take %d from a player" % int(cfg.bite_steal)
			return "pay %d, take %d from a player" % [c, int(cfg.bite_steal)]
		"aura":
			return pay + "they roll worse, you +%d" % int(cfg.aura_gain)
		"vig":
			return "Always on: +%d a buy" % int(cfg.vig)
		"drip":
			return "Always on: +%d under %d" % [int(cfg.drip_gain), int(cfg.drip_under)]
	return ""


## The chance that n dice score more than bar (a roll of only 1-3 scores nothing and is not a win).
## lethargic: under Lethargic Aura the first die is rolled twice and the lower kept (game/rules.gd, roll), so face f
## comes up with chance (13 - 2f)/36 on that die.
func hubris_odds(n: int, bar: int, lethargic := false) -> int:
	var dist := {0: 1.0}
	for k in n:
		var next := {}
		for sc in dist:
			for f in range(1, 7):
				var v: int = sc + Rules.face_score(s.cfg, f)
				var w: float = (13.0 - 2.0 * f) / 36.0 if k == 0 and lethargic else 1.0 / 6.0
				next[v] = next.get(v, 0.0) + dist[sc] * w
		dist = next
	var p := 0.0
	for sc in dist:
		if sc > bar and sc > 0:
			p += dist[sc]
	return int(round(p * 100.0))


## A row: the name on the left in Cinzel Bold, what it does (or the reason it is off, or Cancel) on the right.
func _row_button(key: String, name: String, right: String, off: bool, then: Callable, armed := false, h := 0, narrow := false, passive := false) -> Button:
	if right != "":
		right = right.left(1).to_upper() + right.substr(1)   # one rule for every row: a capital first letter
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = off
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h if h > 0 else px(L().act))
	var edge := Color("6b5e68")
	if armed:
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, _box(Color(GOLD, 0.12), GOLD, px(2), 10, Vector2(0, 0)))
	else:
		b.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0), edge, px(1), 10, Vector2(0, 0)))
		b.add_theme_stylebox_override("hover", _box(Color(0, 0, 0, 0), edge, px(1), 10, Vector2(0, 0)))
		b.add_theme_stylebox_override("pressed", _box(PANEL, edge, px(1), 10, Vector2(0, 0)))
	b.add_theme_stylebox_override("disabled", _box(Color(0, 0, 0, 0), LINE, px(1), 10, Vector2(0, 0)))
	if passive:
		# always on (the Vig, Slow Drip): a calm filled strip, no outline, not the look of a button that is off
		b.add_theme_stylebox_override("disabled", _box(Color("1c171e"), Color(0, 0, 0, 0), 0, 10, Vector2(0, 0)))
		b.set_meta("passive", key)
	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = px(10 if narrow or level == "small" else 14)
	hb.offset_right = -px(10 if narrow or level == "small" else 14)
	hb.add_theme_constant_override("separation", px(8))
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(hb)
	var n := _cinzel_label(name, 14 if narrow else 15, MUTED if passive else (OFF if off else (GOLD if armed else BONE)), true)
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL if right == "" or narrow else Control.SIZE_FILL
	hb.add_child(n)
	if right != "":
		var r: Label
		if right == "Cancel":
			r = _cinzel_label(right, 15, GOLD, true)
		else:
			r = _garamond_label(right, 16, GOLD.darkened(0.1) if passive else (OFF if off else MUTED))
		r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.clip_text = true
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(r)
	b.pressed.connect(then)
	b.set_meta("key", key)
	b.set_meta("words", name + (" · " + right if right != "" else ""))
	btn[key] = b
	return b


## An armed ability that waits for a tap elsewhere (a window, the bottom button, a Copy row): its name and what to tap,
## in a gold outline that is not a button, and Cancel beside it (the same split as Confirm and Cancel).
func _armed_row(key: String, name: String, note: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	row.custom_minimum_size = Vector2(0, px(L().act))
	# the note only where it fits beside the name (the hint over the rows always says it in full)
	var room: float = size.x - 2 * px(16) - px(96) - px(8) - 2 * px(10) - px(8)
	var need: float = cinzel_bold.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, px(14)).x + garamond.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, px(16)).x
	if need > room - px(4):
		note = ""
	var a := _row_button(key, name, note, false, func(): pass, true, 0, true)
	a.disabled = true
	a.add_theme_stylebox_override("disabled", _box(Color(0, 0, 0, 0), GOLD, px(2), 10, Vector2(0, 0)))
	a.set_meta("armed", true)
	row.add_child(a)
	var x := _row_button("back", "Cancel", "", false, _on_back)
	x.size_flags_horizontal = Control.SIZE_FILL
	x.custom_minimum_size = Vector2(px(96), px(L().act))
	row.add_child(x)
	return row


## What an armed row says to do next.
func _armed_note() -> String:
	var k := act_key()
	var a: Dictionary = act.args
	if act.key == "grasp" and not a.has("key"):
		return "Pick a copy"
	if k == "hubris" or k == "glance":
		return "Roll below"
	if k == "allure":
		if a.has("pick_a") and a.has("pick_b"):
			return "Tap a window"
		return "Tap 2 windows"
	if ["strike", "deal"].has(k) and a.has("target"):
		return "They choose"
	return "Tap a window"


## Feast and Superiority armed: Confirm, with what it does, and a Cancel beside it.
func _confirm_row(key: String, label: String, out: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	row.custom_minimum_size = Vector2(0, px(L().act))
	var c := _row_button("confirm", label, out, false, _on_confirm, true)
	row.add_child(c)
	var x := _row_button("back", "Cancel", "", false, _on_back)
	x.size_flags_horizontal = Control.SIZE_FILL
	x.custom_minimum_size = Vector2(px(96), px(L().act))
	row.add_child(x)
	btn[key] = c
	return row


## The bottom button while an ability is armed: what to tap instead, and off; else the phase's own button.
func _armed_primary(key: String, label: String, then: Callable) -> Button:
	if act.is_empty():
		return _primary(key, label, then)
	var k := act_key()
	var words := "Pick a copy"
	var a: Dictionary = act.args
	if act.key == "grasp" and not a.has("key"):
		words = "Pick a copy"
	elif ["strike", "deal"].has(k) and a.has("target"):
		words = "%s chooses on the table" % seat_name(a.target)
	elif k == "allure":
		if a.has("pick_a") and a.has("pick_b"):
			words = "Tap whose die you take"
		else:
			words = "Tap %d more window%s" % [2 - act.pair.size(), "" if act.pair.size() == 1 else "s"]
	elif ["feast", "superiority", "drip"].has(k):
		words = "Confirm or cancel above"
	else:
		words = "Tap a window for %s" % SHORT.get(k, Sins.ability_name(k))
	var b := _primary(key, words, then)
	b.disabled = true
	return b


## The bottom button with a second line under it (Roll with Hubris and its odds).
func _primary2(key: String, label: String, small: String, then: Callable) -> Button:
	var b := _primary(key, "", then)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var n := _cinzel_label(label, 17, DARK, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	if small != "":
		var l := _garamond_label(small, 16, DARK)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		b.custom_minimum_size.y = px(L().btn)   # two lines inside the button's own height (fix 6: no taller button)
	b.set_meta("words", label + (" · " + small if small != "" else ""))
	b.set_meta("label", label)
	return b


## The confirm row's few words (the hint over the rows says the rest).
func _confirm_out(k: String) -> String:
	match k:
		"feast":
			return "+%d" % int(s.cfg.feast_gain)
		"drip":
			return "+%d" % int(s.cfg.drip_gain)
		"superiority":
			var c: int = Rules.cost_now(s, s.turn, "superiority")
			return "Free" if c == 0 else "-%d" % c
	return ""


## Round 4: while an ability is armed, the hint says in one sentence what it does.
func _armed_hint() -> String:
	var p = s.seats[s.turn]
	var k := act_key()
	var a: Dictionary = act.args
	var turns := func(n: int) -> String: return loan_words(n, "your")
	if act.key == "grasp" and not a.has("key"):
		var c: int = Rules.cost_now(s, s.turn, "grasp")
		return "Pick a copy%s: it works as it does for its owner." % ((", for %d" % c) if c > 0 else "")
	match k:
		"feast":
			var j := _feast_die(s.turn)
			return "Your %d goes to the pot for %d." % [p.last_roll[j], int(s.cfg.feast_gain)] if j >= 0 else ""
		"superiority":
			return "The first player to target you loses %d." % int(s.cfg.superiority_loss)
		"bite":
			return "Tap a player to take %d of their points." % int(s.cfg.bite_steal)
		"aura":
			return "Tap a player: next turn they roll one die twice and keep the lower, and you gain %d." % int(s.cfg.aura_gain)
		"whisper":
			return "Tap a player: your lowest die swaps for their highest one before your roll is scored."
		"spark":
			return "Tap a player with a 5 or 6: they reroll it."
		"strike", "deal":
			var lose := ("lose %d" if k == "strike" else "pay you %d") % int(s.cfg.strike_loss if k == "strike" else s.cfg.deal_pay)
			if a.has("target"):
				return "%s chooses on the table: %s, or lend you a die %s." % [seat_name(a.target), lose, turns.call(int(s.cfg[k + "_rounds"]))]
			return "Tap a player: they %s or lend you a die %s." % [lose, turns.call(int(s.cfg[k + "_rounds"]))]
		"allure":
			if a.has("pick_a") and a.has("pick_b"):
				return "Both picked a %d: tap whose die you keep." % s.seats[a.a].last_roll[a.pick_a]
			return "Tap two players who share a number: on a secret match you keep one die, else they swap."
		"hubris":
			return "Beat %d and the roll scores %d more; fail and it scores 0." % [Rules.hubris_target(s), int(s.cfg.hubris_win_add)]
		"glance":
			var gp := Rules.glance_pick(s, s.turn)
			return "One of your dice shows %s's %d and is not rolled." % [seat_name(gp[0]), s.seats[gp[0]].last_roll[gp[1]]] if not gp.is_empty() else ""
	return ""


## A change of points as the screen writes it: +20, -20, and 0 (never +0).
func _sgn(n: int) -> String:
	return "0" if n == 0 else MatchLog.signed(n).replace("−", "-")


## The one line over the rows, only when it says something new.
func _hint_now(any_ability: bool) -> String:
	var p = s.seats[s.turn]
	var fl := Rules.final_leader(s)
	if not act.is_empty() and act.by != s.turn:
		return "%s: tap a window with a 5 or 6." % seat_name(act.by)
	if p.purgatory and s.phase != Rules.FATE and s.phase != Rules.OVER and not p.last_roll.is_empty():
		var went_in: bool = Rules.lows(s.cfg, p.last_roll) == p.last_roll.size()
		return ("Every die shows 1, 2 or 3." if went_in else "No 1, 2 or 3: still in.") + " Next turn, roll at least one 1, 2 or 3 to get out."
	if not act.is_empty() and act.by == s.turn:
		var ah := _armed_hint()
		if ah != "":
			return ah
	if s.phase == Rules.FATE and p.purgatory:
		return "Roll at least one 1, 2 or 3 to get out."
	if s.phase == Rules.SWAP and act.is_empty():
		return "Swap a die before scoring, or score the roll."
	for l in s.loans:
		if l.taker == s.turn:
			var after: int = l.left - (0 if l.fresh else 1)
			var when := "after this turn" if after <= 0 else ("after your next turn" if after == 1 else "after %d more turns" % after)
			return "The ringed die is %s's. It goes back %s." % [seat_name(l.owner), when]
	if fl >= 0 and (s.phase == Rules.FATE or s.phase == Rules.GAMBIT):
		return "You hold the score to beat." if fl == s.turn else "You need %d more to win." % need_to_win(s.turn)
	if s.round_number == 1 and act.is_empty():
		if s.phase == Rules.FATE:
			return "Roll your dice."
		if s.phase == Rules.GAMBIT:
			return "One ability, then end your turn." if any_ability else "End your turn."
	return ""


## A ring on a die: Purgatory's red on the low dice, a borrowed die's blue, the gold of the die that frees you.
func _ring(d: Control, color: Color, width: int, glow := false) -> void:
	if pt_on and d is Panel and d.get_theme_stylebox("panel") is StyleBoxFlat:
		# layout v2: the die's own outline takes the colour (no second box); Purgatory's sequence tweens it in
		var own: StyleBoxFlat = d.get_theme_stylebox("panel").duplicate()
		d.set_meta("ring_from", own.border_color if own.border_width_left > 0 else Color(color, 0.0))
		own.border_color = color
		own.set_border_width_all(width)
		if glow:
			own.shadow_color = Color(color, 0.45)
			own.shadow_size = px(4)
		d.add_theme_stylebox_override("panel", own)
		d.set_meta("ringed", own)
		return
	var r := Panel.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rad: int = maxi(2, int(d.custom_minimum_size.x * 0.12))
	if pt_on:
		rad = 4 if d.custom_minimum_size.x < px(30) else 10   # layout v2: the dice's own corner (points)
	var sb := _box(Color(0, 0, 0, 0), color, width, rad, Vector2(0, 0))
	if glow:
		sb.shadow_color = Color(color, 0.55)
		sb.shadow_size = maxi(2, int(d.custom_minimum_size.x * 0.18))
	r.add_theme_stylebox_override("panel", sb)
	r.set_meta("ring", true)
	d.add_child(r)
	d.set_meta("ringed", r)


## A borrowed die in the tray: ringed blue, tagged with its lender and the turns left.
## The die Feast will give up, while Feast is armed: a bone frame 4 points outside it and a bone tag across its top
## saying where it goes and what it gains ("TO POT +90", or "POT" over "+90" on a smaller die).
func _feast_tag(d: Control) -> void:
	d.set_meta("feast_pick", true)
	var frame := Panel.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), BONE, px(3), 12, Vector2.ZERO))
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -px(4)
	frame.offset_top = -px(4)
	frame.offset_right = px(4)
	frame.offset_bottom = px(4)
	frame.set_meta("feast_frame", true)
	d.add_child(frame)
	var tag_pt := 13.0 if pt_on else 11.0
	var fs: int = px(tag_pt)
	var room: float = d.custom_minimum_size.x - px(4) - 2 * px(3)
	var gain := int(s.cfg.feast_gain)
	var words := "POT\n+%d" % gain   # two lines when one does not fit across the die
	for w in ["TO POT +%d" % gain, "POT +%d" % gain]:
		if cinzel_bold.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room:
			words = w
			break
	var pc := _die_tag(BONE)
	var lab := _cinzel_label(words, tag_pt, Kit.ink("button"), true)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(lab)
	pc.set_meta("feast_words", words)
	d.add_child(pc)
	# across the die's top: a borrowed die's own tag is across its foot
	pc.anchor_left = 0.0
	pc.anchor_right = 1.0
	pc.anchor_top = 0.0
	pc.anchor_bottom = 0.0
	pc.offset_left = px(2)
	pc.offset_right = -px(2)
	pc.offset_top = px(2)
	pc.offset_bottom = px(2) + lab.get_minimum_size().y


## A die's tag (Stage 7c; Ben, 2026-12-06): the kit's wood in a thin rim of the tag's color (bone for Feast's, orange
## for a borrowed die's), its words in bone. Not a button.
func _die_tag(rim: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	if pt_on:
		Kit.panel(pc, "inset_wood", Vector2(px(3), 0), rim, 1.0, Color.WHITE, Kit.SLIM_TAG * pt_k)
	else:
		pc.add_theme_stylebox_override("panel", _box(PANEL, rim, px(1), px(4), Vector2(px(3), 0)))   # the old pages (no device reaches them)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.clip_contents = true
	pc.set_meta("die_tag", true)
	return pc


func _loan_tag(d: Control, l: Dictionary) -> void:
	_ring(d, BORROWED, px(3))
	var after: int = l.left - (0 if l.fresh else 1)
	# 11 points at least: the longest words that fit across the die (the hint over the rows says when it goes back)
	var tag_pt := 13.0 if pt_on else 11.0
	var fs: int = px(tag_pt)
	var room: float = d.custom_minimum_size.x - px(4) - 2 * px(3)
	var tg := seat_tag(l.owner)
	var words: String = tg
	for w in ["%s · %s" % [tg, "LAST" if after <= 0 else "%d MORE" % after], "%s · %s" % [tg, "LAST" if after <= 0 else str(after)]]:
		if cinzel_bold.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room:
			words = w
			break
	var pc := _die_tag(BORROWED)
	var lab := _cinzel_label(words, tag_pt, Kit.ink("button"), true)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(lab)
	d.add_child(pc)
	# inside the die, across its foot: it never leaves the panel
	pc.anchor_left = 0.0
	pc.anchor_right = 1.0
	pc.anchor_top = 1.0
	pc.anchor_bottom = 1.0
	pc.offset_left = px(2)
	pc.offset_right = -px(2)
	pc.offset_top = -px(2) - lab.get_minimum_size().y
	pc.offset_bottom = -px(2)
	pc.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pc.set_meta("loan_tag", words)
	d.set_meta("loan", seat_tag(l.owner))
	if d.has_meta("pips"):
		d.get_meta("pips").cut = px(2) + lab.get_minimum_size().y   # the pips stay above the tag


## The picked Sin's two abilities on the pick screen, at reading size.
func _fill_pick_sheet() -> void:
	for c in pick_sheet.get_children():
		pick_sheet.remove_child(c)
		c.queue_free()
	take_btn.disabled = pick_sel == ""
	take_btn.text = "Take %s" % pick_sel.capitalize() if pick_sel != "" else "Tap a window"
	if pick_sel == "":
		var l := _card_label("Tap a Sin's window to read its two abilities.", 47, MUTED)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pick_sheet.add_child(l)
		return
	var sh := _card_label(pick_sel.to_upper(), 60, GOLD, true)
	sh.add_theme_font_override("font", cinzel_bold)
	pick_sheet.add_child(sh)
	for tk in ["t1", "t2"]:
		var key: String = Sins.INFO[pick_sel][tk].key
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 14)
		var an := _card_label(Sins.ability_name(key), 41, BONE, true)
		an.add_theme_font_override("font", cinzel_bold)
		head.add_child(an)
		var tier := "free" if tk == "t1" else "%d, from %d points" % [Sins.cost(s.cfg, key), int(s.cfg.tier2_at)]
		var tl := _card_label(tier, 44, MUTED)
		head.add_child(tl)
		pick_sheet.add_child(head)
		var body := _card_label(Sins.text(key, seats), 47, TEXT)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pick_sheet.add_child(body)


## After a redraw: dice fly where they moved, the pot bumps when its count changes, and Purgatory's sequence plays.
func _effects() -> void:
	var pending := flies
	flies = []
	var supply_changed: bool = seen_supply >= 0 and s.supply != seen_supply
	var supply_was := seen_supply
	seen_supply = s.supply
	if not animate or view != "turn" or page == null:
		return
	for f in pending:
		if v2_on:
			get_tree().process_frame.connect(_fly.bind(f), CONNECT_ONE_SHOT)   # once the row is laid out: the slot's real place
		else:
			_fly(f)
		if v2_on and f.to == "pot" and supply_changed and pot_label != null:
			# the pot's number changes when the die lands in it
			pot_label.text = "POT %d" % supply_was
			var lbl := pot_label
			var now: int = s.supply
			get_tree().create_timer(ANIM_FLY).timeout.connect(func(): if is_instance_valid(lbl): lbl.text = "POT %d" % now)
	if supply_changed and pending.is_empty() and pot_chip != null:
		_bump(pot_chip)
	var p = s.seats[s.turn]
	if p.purgatory and s.phase == Rules.END and seen_purg != s.turn_count:
		seen_purg = s.turn_count
		_purgatory_sequence()


## The rect of a place a die flies from or to.
func _place(where: String) -> Rect2:
	if where == "pot" and pot_chip != null:
		return pot_chip.get_global_rect()
	if tray != null and is_instance_valid(tray) and tray is Container:
		# lay the row out now: on a phone the tap is handled at the start of a frame and the fly can start before the
		# row's deferred sort has run, when every slot still sits at the row's left end (Ben, 0.30.0: the bought die
		# landed in the first slot)
		tray.notification(Container.NOTIFICATION_SORT_CHILDREN)
	if where == "bought" and tray != null:
		var slots: Array = tray.get_children().filter(func(c): return c.has_meta("bought") and not c.is_queued_for_deletion())
		if not slots.is_empty():
			return slots[-1].get_global_rect()
		where = "tray"
	if where == "gone" and tray != null:
		for c in tray.get_children():
			if c.has_meta("gone"):
				return c.get_global_rect()
		where = "tray"
	if where.begins_with("arrive") and tray != null:
		# the dashed slot the die waits in (its lender's), else the last place in the row
		for c in tray.get_children():
			if c.has_meta("arriving") and str(c.get_meta("arriving")) == where.substr(6) and not c.is_queued_for_deletion():
				return c.get_global_rect()
		where = "tray"
	if where == "tray" and tray != null and v2_on:
		var kids: Array = tray.get_children().filter(func(c): return not c.is_queued_for_deletion())
		if not kids.is_empty():
			return kids[-1].get_global_rect()
		return Rect2(tray.get_global_rect().position, Vector2(tray.size.y, tray.size.y))
	if where == "tray" and tray != null:
		var r := tray.get_global_rect()
		return Rect2(r.end - Vector2(r.size.y, r.size.y), Vector2(r.size.y, r.size.y))
	if where.begins_with("seat"):
		var i := int(where.substr(4))
		if i < panels.size() and panels[i].has("window"):
			return panels[i].window.get_global_rect()
	return Rect2()


## A die flies from one place to another (about 0.5 s); what it lands on bumps. Only the look moves.
func _fly(f: Dictionary) -> void:
	var from := _place(str(f.from))
	var to := _place(str(f.to))
	if from.size == Vector2.ZERO or to.size == Vector2.ZERO:
		return
	var d: Control
	if v2_on and fx_layer != null and is_instance_valid(fx_layer):
		# layout v2: the die flies on the effects layer, over the board and under the controls
		pt_on = true
		d = _die(int(f.face) if int(f.face) > 0 else 6, int(lay.die * pt_k * 0.8))
		pt_on = false
		fx_layer.add_child(d)
	else:
		d = _die(int(f.face) if int(f.face) > 0 else 6, px(40))
		d.top_level = true
		d.z_index = 50
		add_child(d)
	d.set_meta("flying", true)
	d.global_position = from.get_center() - d.custom_minimum_size / 2.0
	var tw := d.create_tween()
	tw.tween_property(d, "global_position", to.get_center() - d.custom_minimum_size / 2.0, ANIM_FLY).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(d.queue_free)
	last_fly_to = to
	var target_node: Control = pot_chip if f.to == "pot" else (tray if f.to == "tray" else null)
	if str(f.to).begins_with("arrive") and tray != null:
		target_node = tray
		for c in tray.get_children():
			if c.has_meta("arriving") and str(c.get_meta("arriving")) == str(f.to).substr(6):
				target_node = c   # only the slot it lands in bumps: the row never moves or grows past the table
	elif str(f.to).begins_with("seat"):
		target_node = panels[int(str(f.to).substr(4))].window
	if f.to == "tray" and v2_on and tray != null and tray.get_child_count() > 0:
		target_node = tray.get_child(tray.get_child_count() - 1)
	if f.to == "bought" and tray != null:
		for c in tray.get_children():
			if c.has_meta("bought"):
				target_node = c
	if target_node != null:
		get_tree().create_timer(ANIM_FLY).timeout.connect(_bump_if.bind(target_node))
	if str(f.from) == "gone" and tray != null:
		for c in tray.get_children():
			if c.has_meta("gone"):
				var shut := c.create_tween()
				shut.tween_interval(ANIM_FLY)
				shut.tween_property(c, "custom_minimum_size:x", 0.0, 0.2)


func _bump_if(n: Control) -> void:
	if is_instance_valid(n) and n.is_inside_tree():
		_bump(n)


## A short bump: what a die landed on, or the pot when its count changes.
func _bump(n: Control) -> void:
	n.pivot_offset = n.size / 2.0
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(1.15, 1.15), 0.09)
	tw.tween_property(n, "scale", Vector2.ONE, 0.16)


## Purgatory (about 1.3 s): the low dice are lit red one by one, the window darkens, PURGATORY drops in.
func _purgatory_sequence() -> void:
	var lows := []
	if tray != null:
		for d in tray.get_children():
			if d.has_meta("ringed"):
				lows.append(d.get_meta("ringed"))
	var t := 0.3
	for r in lows:
		if r is StyleBoxFlat:
			# layout v2: the die's own outline turns red
			var to: Color = r.border_color
			var d: Control = null
			for c in tray.get_children():
				if c.has_meta("ringed") and c.get_meta("ringed") == r:
					d = c
			r.border_color = d.get_meta("ring_from") if d != null else to
			var shade: Color = r.shadow_color
			r.shadow_color = Color(shade, 0.0)
			var tw0: Tween = tray.create_tween()
			tw0.tween_interval(t)
			tw0.tween_property(r, "border_color", to, 0.12)
			tw0.parallel().tween_property(r, "shadow_color", shade, 0.12)
		else:
			r.modulate.a = 0.0
			var tw: Tween = r.create_tween()
			tw.tween_interval(t)
			tw.tween_property(r, "modulate:a", 1.0, 0.12)
		t += ANIM_PURG_STEP
	if own_win != null and own_win.get_child_count() > 0:
		var art: Control = own_win.get_child(0)   # the window's art darkens; what is drawn on it does not
		var end: Color = art.modulate
		art.modulate = Color.WHITE
		var tw2 := art.create_tween()
		tw2.tween_interval(t)
		tw2.tween_property(art, "modulate", end, 0.4)
	t += 0.4
	if banner != null:
		banner.modulate.a = 0.0
		var tw3 := banner.create_tween()
		tw3.tween_interval(t)
		tw3.tween_property(banner, "modulate:a", 1.0, 0.3)


## Pins a control across the bottom of its parent (a window), this tall, this far up from the bottom edge.
func _pin_bottom(c: Control, tall: float, up: float) -> void:
	c.anchor_left = 0.0
	c.anchor_right = 1.0
	c.anchor_top = 1.0
	c.anchor_bottom = 1.0
	c.offset_left = px(4)
	c.offset_right = -px(4)
	c.offset_top = -up - tall
	c.offset_bottom = -up
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN


## A box of a fixed size (0.30.0 round 3): what is in it never makes the page taller or shorter; text that would not
## fit is clipped, and the layout test catches it.
func _hold(child: Control, h: float, w := 0.0, clip := true) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.clip_contents = clip
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	child.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(child)
	return c


## The height of n lines of Garamond at this size, as a label draws them.
func _lines_h(n: int, pts: float) -> float:
	var fs := px(maxf(pts, 16.0) if pts >= 14.0 else pts)
	var f := _tight(garamond, fs, 0.12, 0.08)
	return ceilf(n * f.get_height(fs) + (n - 1) * 3.0)   # a label's line spacing is 3 (the default theme's)


## Why the other rows are off while an ability is armed, in plain words.
func _armed_reason() -> String:
	if act.is_empty():
		return ""
	if act.by != s.turn:
		return "%s is using %s" % [seat_name(act.by), SHORT.get(act.key, Sins.ability_name(act.key))]
	return "%s is armed" % SHORT.get(act_key(), Sins.ability_name(act_key()))


## The largest level whose tallest turn screen fits this screen's height (LEVEL_NEED).
func _screen_level() -> String:
	var avail: float = size.y - page_top - page_bottom
	for lv in ["normal", "crowded", "small"]:
		if avail / (size.x / float(LEVELS[lv].u)) >= LEVEL_NEED[lv] - 0.5:
			return lv
	return "small"


# ---- layout v2: the turn screen (docs/layout-v2.md)
# The page is three layers over the whole screen: the board (the seats and the table), the effects layer (flying dice),
# then the controls (the top bar, the hint, the tokens, the bottom button, the cards on the table). Every zone has a
# fixed frame for this screen and player count (_frames), in layout points (pt_k viewport units each).

const TABLE_MAX := 360.0     # the table is at most this tall; spare height sits between it and the controls
const CONTROLS_MAX := 430.0  # the controls column is at most this wide (portrait), centred
const ROOMY_MIN := 229.5     # a table this tall or taller uses the roomy layout (name line, score row, line, band, dice)
const SCORE_ROOMY := 56.0    # the score on a roomy table (Stage 4, layout B; Ben, 2026-12-05); the turn screen's fifth size
const SCORE_TIGHT := 40.0    # the score on a tight table (beside its line in a 120-wide box)
const ROOMY_NEED := ROOMY_MIN + SCORE_ROOMY - SCORE_TIGHT   # what the roomy rows need with the bigger score
const DIE_MAX := 72.0        # the table's dice are never bigger than this (layout B's cap; on an iPad they would reach 109)
var pt_on := false           # px() is in layout points: the turn screen is being drawn
var v2_on := false           # this redraw's page is the layout v2 turn screen
var pt_k := 1.0              # viewport units a layout point (the turn screen)
var lay := {}                # this redraw's frames (_frames)
var fx_layer: Control        # the effects layer: flying dice
var token_row: HBoxContainer # the tokens
var table_node: Control      # the table surface (one node: TableSurface)
var hint_override := ""      # shown once in the hint, at the next redraw

## Stage 6b (Ben, 2026-12-05, after Stage 6: the baked room was "too busy"; "Candlelight only"). Behind the board:
## candlelight drawn in code, no pictures. The plain page's dark, a warm pool of light centered on the felt table and
## spilling a little past its rim, and darker corners. The only motion is a very slow, small swell in the pool's
## strength (_BoardLight), held while still, headless or with Reduce Motion on.
const BOARD_POOL_COL := Color(1.0, 0.62, 0.30)   # the candlelight's color
const BOARD_POOL_PEAK := 0.13      # the pool's light at its middle, added over the page (its brightest swell; 0.13 / 1.08 at rest)
const BOARD_POOL_REACH := Vector2(1.08, 1.30)   # the pool's ellipse: the table's half size times this
const BOARD_POOL_SWELL := 0.08     # the swell: the pool's strength goes 8% up and down at most
const BOARD_CORNER_DARK := 0.45    # the corners are this much darker than the page
## The table (A): a dark oxblood baize, drawn, inside a code-drawn wood rim from the room's table top (mockup 2).
const FELT_COL := Color(0.17, 0.055, 0.07)
const WOOD_PIC := "res://assets/art/room/table_top.png"   # the home room's table: the rim's wood (shared with the room, loaded once)
const WOOD_LIP := 60.0            # the picture's first rows are its far edge's lip: the wood starts under them
const WOOD_PX_PT := 1152.0 / 393.0   # the room draws the picture across a 393 pt screen: its pixels a point
const RIM_PT := 9.0               # the rim's width on a roomy table (6 on a tight one)
const RIM_TIGHT_PT := 6.0
## The felt's inset (Stage 7c; Ben, 2026-12-06, on the header block: "this area is also oddly spaced"; his cards during
## the build: "one inset for everything on the felt", "4 pt inset on the SE's short table, 8 pt on the roomy table"):
## everything on the felt (the name, the score, its line, the dice, the pot) starts this far from the rim's inner edge.
## On a tight table 8 would leave the dice at their smallest (48).
const INSET_PT := 8.0
const INSET_TIGHT_PT := 4.0
## Where a text's ink sits in its row, layout points, so the header's gaps are set between the letters and not between
## their line boxes. Measured on screen (scratch/stage7c/header_shots.gd, header_boxes.py): Cinzel Bold's and EB
## Garamond's own shapes at these sizes. A new font, or a new size for one of these rows, means measuring them again.
const NAME_INK_TOP := 3.3         # the name line (Cinzel Bold 16, centered in its 20 row): its capitals' top, from the row's top
const NAME_INK_H := 12.0          # ... and their height
const SCORE_INK := {56: [8.0, 42.7], 40: [6.4, 30.4]}   # the score (centered in its row, 4 taller than its size): [its digits' top from the row's top, their height]
const LINE_INK_TOP := 4.0         # the line under the score (Garamond 16, at its 22 row's top): its digits' top
const HEAD_NAME_GAP := 8.0        # the name's foot to the score's top, ink to ink: the same as the inset
const HEAD_LINE_GAP := 4.0        # the score's foot to its line's top: the line belongs to the score
var board_flick_still := 0.0      # the swell while held: 0 its rest; the contrast check sets 1, its brightest
var board_glow: Control           # the light node on screen now (the tests read it)


## The board's background layer: the candlelight, covering the whole screen (the safe areas too). Under the board, so
## under the effects layer and the controls. The pool is placed on the table's frame, so it follows every layout.
## Stage 7b (Ben, 2026-12-06: "Yes (Rec.)"): the same light behind pass the phone, the secret pick, the win screen, How
## to play, the log and Test notes. There spot is the page's subject (the window, the dice to pick from, the card), in
## layout points: the pool sits on it. A page or card filled again gets a new light in place of its old one.
var page_glow: Control            # the light behind the page or card filled last with a spot (the tests read it)


func _board_bg(root: Control) -> void:
	_candlelight(root, Rect2())


## The candlelight behind a page or a card, its pool on spot (layout points).
func _page_bg(root: Control, spot: Rect2) -> void:
	_candlelight(root, spot)


func _candlelight(root: Control, spot: Rect2) -> void:
	var full: Vector2 = size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var at := 0   # over the card's own fill (an overlay's first child), under everything else
	for c in root.get_children():
		if c is _BoardLight:
			root.remove_child(c)
			c.queue_free()
	while at < root.get_child_count() and root.get_child(at).has_meta("bleed"):
		at += 1
	var g := _BoardLight.new()
	g.name = "background"
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.set_meta("bleed", true)   # it reaches the screen's edges on purpose (placed here at every build, not in bleeds)
	root.add_child(g)
	root.move_child(g, at)
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.offset_left = -safe_l
	g.offset_top = -safe_t
	g.offset_right = safe_r
	g.offset_bottom = safe_b
	var mat := ShaderMaterial.new()
	mat.shader = _board_light_shader()
	var tbl: Rect2 = spot if spot.has_area() else lay.table
	g.set_meta("spot", tbl)
	var c_px: Vector2 = tbl.get_center() * pt_k + Vector2(safe_l, safe_t)
	mat.set_shader_parameter("full_px", full)
	mat.set_shader_parameter("center_px", c_px)
	mat.set_shader_parameter("reach_px", tbl.size * 0.5 * pt_k * BOARD_POOL_REACH)
	mat.set_shader_parameter("page", BG)
	mat.set_shader_parameter("col", BOARD_POOL_COL)
	mat.set_shader_parameter("peak", BOARD_POOL_PEAK / (1.0 + BOARD_POOL_SWELL))
	mat.set_shader_parameter("swell", BOARD_POOL_SWELL)
	mat.set_shader_parameter("corner", BOARD_CORNER_DARK)
	g.material = mat
	g.held = motion_held()
	g.still_at = board_flick_still
	if spot.has_area():
		page_glow = g
	else:
		board_glow = g


var _light_shader: Shader
func _board_light_shader() -> Shader:
	if _light_shader == null:
		_light_shader = Shader.new()
		_light_shader.code = "shader_type canvas_item;
uniform vec2 full_px;              // the layer's size, pixels (the whole screen)
uniform vec2 center_px;            // the table's center, pixels
uniform vec2 reach_px;             // the pool's ellipse, pixels
uniform vec3 page : source_color;  // the plain page's dark
uniform vec3 col : source_color;   // the candlelight
uniform float peak = 0.12;         // the pool's light at its middle, at rest
uniform float swell = 0.08;
uniform float f = 0.0;             // the swell now, -1 to 1
uniform float corner = 0.45;
void fragment() {
	vec2 p = UV * full_px;
	vec2 q = (p - center_px) / reach_px;
	float pool = exp(-dot(q, q) * 1.05);                      // about a third of the middle at the ellipse's edge
	vec2 v = (UV - 0.5) * 2.0;
	float edge = clamp(dot(v * vec2(0.85, 0.7), v * vec2(0.85, 0.7)) - 0.25, 0.0, 1.0);
	vec3 base = page * (1.0 - corner * smoothstep(0.0, 1.0, edge));   // the corners darker
	COLOR = vec4(base + col * peak * (1.0 + swell * f) * pool, 1.0);
}"
	return _light_shader


## The candlelight behind the board: its pool swells very slowly on its own clock while it may move; held, at still_at.
class _BoardLight extends ColorRect:
	var held := true:
		set(v):
			held = v
			set_process(not v)
			_flick_at(0.0)
	var still_at := 0.0
	func _ready() -> void:
		color = Color(1, 1, 1, 1)
		set_process(not held)
		_flick_at(0.0)
	func _process(_d: float) -> void:
		_flick_at(Time.get_ticks_msec() / 1000.0)
	func _flick_at(t: float) -> void:
		if material != null:
			material.set_shader_parameter("f", still_at if held else swell_at(t))
	## The swell at time t, -1 to 1 (0 at clock zero): three slow waves (6.1, 9.7, 15.3 s) that share no multiple.
	static func swell_at(t: float) -> float:
		return 0.5 * sin(TAU * t / 6.1) + 0.3 * sin(TAU * t / 9.7) + 0.2 * sin(TAU * t / 15.3)
	func flick() -> float:
		return float(material.get_shader_parameter("f")) if material != null else 0.0


## The table's fill (A): the baize inside the wood rim, the rim's dark edge, the table's 18 pt corner. Drawn in its
## node's own rect, so no frame moves; the table is still one rounded rectangle (shape_counts counts it).
func _felt(t: Control) -> void:
	t.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var fill := ColorRect.new()
	fill.name = "surface_art"
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.set_meta("surface_art", true)
	var mat := ShaderMaterial.new()
	mat.shader = _felt_shader()
	var wood: Texture2D = load(WOOD_PIC)
	mat.set_shader_parameter("wood", wood)
	mat.set_shader_parameter("size_pt", lay.table.size)
	mat.set_shader_parameter("radius_pt", 18.0)
	mat.set_shader_parameter("rim_pt", RIM_PT if lay.roomy else RIM_TIGHT_PT)
	mat.set_shader_parameter("px_pt", WOOD_PX_PT)
	mat.set_shader_parameter("wood_px", Vector2(wood.get_width(), wood.get_height()))
	mat.set_shader_parameter("lip_px", WOOD_LIP)
	mat.set_shader_parameter("felt_col", FELT_COL)
	fill.material = mat
	t.add_child(fill)
	t.move_child(fill, 0)


var _felt_sh: Shader
func _felt_shader() -> Shader:
	if _felt_sh == null:
		_felt_sh = Shader.new()
		_felt_sh.code = "shader_type canvas_item;
uniform sampler2D wood : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 size_pt;          // the table, points
uniform float radius_pt = 18.0;
uniform float rim_pt = 9.0;
uniform float px_pt = 2.93;    // the wood picture's pixels a point
uniform vec2 wood_px = vec2(1152.0, 2015.0);
uniform float lip_px = 60.0;
uniform vec3 felt_col : source_color = vec3(0.17, 0.055, 0.07);
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float sd_round(vec2 p, vec2 half_size, float r) {   // signed distance to a rounded rectangle (negative inside), points
	vec2 q = abs(p) - half_size + vec2(r);
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
vec3 wood_at(vec2 p_pt, vec2 shift) {
	vec2 px = p_pt * px_pt + shift;
	vec2 uv = vec2(px.x / wood_px.x, (lip_px + mod(px.y, wood_px.y - lip_px)) / wood_px.y);
	return texture(wood, uv).rgb;
}
void fragment() {
	vec2 p = UV * size_pt;
	vec2 c = p - size_pt * 0.5;
	float d = sd_round(c, size_pt * 0.5, radius_pt);            // the table's edge
	float aa = fwidth(d);
	float inside = 1.0 - smoothstep(-aa, aa, d);
	float d_in = sd_round(c, size_pt * 0.5 - vec2(rim_pt), max(radius_pt - rim_pt, 2.0));   // the rim's inner edge
	float in_top = 1.0 - smoothstep(-aa, aa, d_in);
	vec2 q = c / (size_pt * vec2(0.62, 0.70));
	float pool = exp(-dot(q, q) * 1.1);                         // a soft pool of light over the middle
	float n = vnoise(p * 3.1) * 0.6 + vnoise(p * 0.9) * 0.4;   // the baize's nap
	vec3 top = felt_col * (0.82 + 0.36 * n);
	top *= mix(0.45, 1.0, smoothstep(0.0, 7.0, -d_in));         // the rim's shadow along its inner edge
	top *= mix(0.70, 1.25, pool);
	vec3 rim = wood_at(p.yx, vec2(311.0, 97.0)) * 1.55;         // the same wood across the grain, beveled
	float t = clamp((-d) / rim_pt, 0.0, 1.0);
	rim *= mix(1.35, 0.75, t) * (c.y < 0.0 ? 1.12 : 0.88);
	rim = mix(rim * 0.35, rim, smoothstep(0.0, 1.2, -d));        // a dark line at the very edge
	COLOR = vec4(mix(rim, top, in_top), inside);
}"
	return _felt_sh
var press_key := ""          # a token held down (long press)
var long_done := false       # ... and its long press has shown the detail: the release does nothing


## The screen in real points: the faked device, the phone's own (pixels over its scale), else guessed from its shape.
func screen_points(full: Vector2) -> Vector2:
	var a: float = full.y / maxf(full.x, 1.0)
	if fake_device != "" and DEVICES.has(fake_device):
		var d: Dictionary = DEVICES[fake_device]
		return Vector2(d.w, d.w * a)
	if OS.has_feature("mobile"):
		var sc: float = DisplayServer.screen_get_scale()
		var win := Vector2(DisplayServer.window_get_size())
		if sc >= 1.5 and win.x > 0.0:
			return Vector2(win.x / sc, win.x / sc * a)
	if a >= 1.95:
		return Vector2(393.0, 393.0 * a)
	if a >= 1.7:
		return Vector2(375.0, 375.0 * a)
	return Vector2(852.0 / a, 852.0)


## The frames of docs/layout-v2.md for this screen and table size, in layout points from the safe area's top-left.
## Sets pt_k. The model is the doc's, line for line.
func _frames() -> Dictionary:
	var full: Vector2 = size + Vector2(safe_l + safe_r, safe_t + safe_b)
	var pts := screen_points(full)
	var real_k: float = full.x / pts.x   # viewport units a real point
	var T: float = safe_t / real_k
	var B: float = safe_b / real_k
	var zoom: float = maxf(1.0, minf(pts.x / 393.0, pts.y / 852.0))
	var land: bool = pts.x > pts.y
	var need: float = (6.0 + 118.0 + 129.0 + 8.0 + 162.0 + 8.0) if land else (6.0 + 44.0 + 8.0 + 100.0 + 129.0 + 8.0 + 162.0 + 8.0 + 44.0 + 8.0 + 52.0 + 8.0 + 48.0 + 8.0)
	if (pts.y - T - B) / zoom < need:
		zoom = (pts.y - T - B) / need
	pt_k = real_k * zoom
	var H: float = pts.y / zoom
	var ws: float = size.x / pt_k   # the safe area, in layout points
	var hs: float = size.y / pt_k
	var tight: bool = H < 800.0
	var tok: float = 52.0 if tight else 56.0
	var btn_h: float = 48.0 if tight else 52.0
	var y0 := 6.0
	var y1: float = hs - 8.0
	var f := {"land": land, "tight": tight, "zoom": zoom, "w": ws, "h": hs}
	var bw: float
	var bx := 16.0
	var sy: float
	var win: float
	var seats_h: float
	if not land:
		win = 118.0 if tight else 150.0
		bw = ws - 32.0
		seats_h = win + 129.0
		var rest: float = (y1 - y0) - (44.0 + seats_h + 44.0 + tok + btn_h + 5.0 * 8.0)
		if rest < 162.0:
			win = maxf(100.0, win - (162.0 - rest))   # the table keeps the 162 its tight layout needs
			seats_h = win + 129.0
			rest = (y1 - y0) - (44.0 + seats_h + 44.0 + tok + btn_h + 5.0 * 8.0)
		# The window zone is as tall as this player count's windows (Stage 4, layout B; Ben, 2026-12-05): a window is as
		# wide as its column allows, so at 3 and 4 players it is shorter than the zone, and the table takes what it leaves.
		var n0: int = s.seats.size()
		var colw0: float = (bw - (n0 - 1) * 8.0) / n0
		var fit: float = minf(colw0, win * WINDOW_RATIO) / WINDOW_RATIO
		# a roomy table needs SCORE_ROOMY - SCORE_TIGHT more for its bigger score: where it is short, the windows give it
		var t0: float = minf(rest + (win - fit), TABLE_MAX)
		if t0 >= ROOMY_MIN and t0 < ROOMY_NEED:
			fit -= ROOMY_NEED - t0
		win = maxf(100.0, fit)
		seats_h = win + 129.0
		rest = (y1 - y0) - (44.0 + seats_h + 44.0 + tok + btn_h + 5.0 * 8.0)
		var table: float = minf(rest, TABLE_MAX)
		var spare: float = rest - table
		var cw: float = minf(bw, CONTROLS_MAX)
		var cx: float = 16.0 + (bw - cw) / 2.0
		var y := y0
		f.bar = Rect2(16, y, bw, 44)
		y += 52.0
		f.seats = Rect2(16, y, bw, seats_h)
		sy = y
		y += seats_h + 8.0
		f.table = Rect2(16, y, bw, table)
		y += table + 8.0 + spare
		f.hint = Rect2(cx, y, cw, 44)
		y += 52.0
		f.tokens = Rect2(cx, y, cw, tok)
		y += tok + 8.0
		f.bottom = Rect2(cx, y, cw, btn_h)
	else:
		var ctl: float = clampf(ws * 0.3, 320.0, 400.0)
		bw = ws - 32.0 - 8.0 - ctl
		var cx2: float = 16.0 + bw + 8.0
		var avail: float = y1 - y0
		win = minf(minf(220.0, maxf(118.0, avail - 129.0 - 8.0 - 260.0)), (bw - 8.0) / 2.0 / WINDOW_RATIO)
		seats_h = win + 129.0
		var rest2: float = avail - seats_h - 8.0
		sy = y0
		f.bar = Rect2(cx2, y0, ctl, 44)
		f.seats = Rect2(bx, y0, bw, seats_h)
		f.table = Rect2(bx, y0 + seats_h + 8.0, bw, minf(rest2, TABLE_MAX))
		f.bottom = Rect2(cx2, y1 - btn_h, ctl, btn_h)
		f.tokens = Rect2(cx2, y1 - btn_h - 8.0 - tok, ctl, tok)
		f.hint = Rect2(cx2, y1 - btn_h - 8.0 - tok - 8.0 - 44.0, ctl, 44)
	f.win = win
	var n: int = s.seats.size()
	var colw: float = (bw - (n - 1) * 8.0) / n
	var ww: float = minf(colw, win * WINDOW_RATIO)
	var wh: float = ww / WINDOW_RATIO
	var sw: float = minf(colw, ww + 40.0)
	f.cols = []
	for i in n:
		var c: float = bx + i * (colw + 8.0)
		var sx: float = c + (colw - sw) / 2.0
		f.cols.append({"column": Rect2(c, sy, colw, seats_h), "window": Rect2(c + (colw - ww) / 2.0, sy + win - wh, ww, wh),
			"plate": Rect2(sx, sy + win + 4.0, sw, 22), "dice": Rect2(sx, sy + win + 30.0, sw, 51), "strip": Rect2(sx, sy + win + 85.0, sw, 44)})
	# the table's parts, from the table's own top-left
	var tw: float = f.table.size.x
	var th: float = f.table.size.y
	# roomy (230 or taller): name, score, line, the band, the dice, the pot top right. Tight: the score with the line
	# beside it (no name: the lit seat names the player), the band, the dice. The band holds a choice card or PURGATORY,
	# so neither ever covers the pot, the score, the line or the dice.
	var roomy: bool = th >= ROOMY_MIN
	# one inset from the rim's inner edge for everything on the felt (Stage 7c): 17 from the table's edge roomy, 10 tight
	var pad: float = (RIM_PT + INSET_PT) if roomy else (RIM_TIGHT_PT + INSET_TIGHT_PT)
	var pot: float = 56.0 if roomy else 48.0
	var base_die: float = 56.0 if roomy else 48.0
	var iw: float = tw - 2.0 * pad
	f.roomy = roomy
	# the landscape arrangement (no device reaches it) gives the windows nothing back, so a short roomy table there keeps 40
	f.score_pt = SCORE_ROOMY if roomy and (not land or th >= ROOMY_NEED - 0.5) else SCORE_TIGHT
	if not SCORE_INK.has(int(f.score_pt)):
		push_error("layout: no measured ink for a score of %d (SCORE_INK): the header's gaps cannot be set" % int(f.score_pt))
	var s_ink: Array = SCORE_INK.get(int(f.score_pt), [0.0, f.score_pt])
	var sc_h: float = f.score_pt + 4.0   # the score's row: 60 for the 56 score, 44 for 40
	if roomy:
		# the header's rows are placed by their ink (Stage 7c): the name's capitals start at the inset, as the pot does;
		# HEAD_NAME_GAP to the score's digits; HEAD_LINE_GAP from their foot to the line's
		var name_foot: float = pad + NAME_INK_H
		var score_y: float = name_foot + HEAD_NAME_GAP - float(s_ink[0])
		f.t_name = Rect2(pad, pad - NAME_INK_TOP, iw - pot - 8.0, 20)
		f.t_score = Rect2(pad, score_y, iw - pot - 8.0, sc_h)
		f.t_line = Rect2(pad, score_y + float(s_ink[0]) + float(s_ink[1]) + HEAD_LINE_GAP - LINE_INK_TOP, iw, 22)
		f.t_band = Rect2(pad, 65.0 + sc_h, iw, 44)   # where it was (3 higher: the dice's foot is 3 higher, and the dice keep their place under it)
		if not land and th < ROOMY_NEED - 0.5:
			push_error("layout: a roomy table of %.1f is under the %.1f its rows need; the dice would cover the band" % [th, ROOMY_NEED])
	else:
		# tight: the score's digits start at the inset, as the pot does; the band is 2 under the pot
		f.t_name = Rect2()
		f.t_score = Rect2(pad, pad - float(s_ink[0]), 120, sc_h)
		f.t_line = Rect2(pad + 128.0, pad - float(s_ink[0]), iw - 128.0 - pot - 8.0, sc_h)
		f.t_band = Rect2(pad, pad + pot + 2.0, iw, 44)
	# the dice grow into the table's free height (4 of it kept under the band), never past five across, at most DIE_MAX,
	# never smaller than the table's base size
	var free: float = th - pad - f.t_band.end.y - base_die
	var across: float = floorf((iw - 4.0 * 8.0) / 5.0)
	f.die = floorf(maxf(base_die, minf(minf(DIE_MAX, across), base_die + maxf(0.0, free - 4.0))))
	f.t_pot = Rect2(tw - pad - pot, pad, pot, pot)
	f.t_dice = Rect2(pad, th - pad - f.die, iw, f.die)
	f.card = Rect2(f.table.position + f.t_band.position, f.t_band.size)
	return f


## A full-screen layer of the turn screen; it takes no taps itself.
func _layer(parent: Control, name: String) -> Control:
	var c := Control.new()
	c.name = name
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


## Puts a node at a frame given in layout points (its parent's own).
func _put(parent: Control, n: Control, r: Rect2) -> Control:
	if n.get_parent() != null:
		n.get_parent().remove_child(n)
	parent.add_child(n)
	n.set_anchors_preset(Control.PRESET_TOP_LEFT)
	n.custom_minimum_size = r.size * pt_k
	n.position = r.position * pt_k
	n.size = r.size * pt_k
	return n


## The turn screen (layout v2). The win screen keeps the old one until Phase B.
func _page_turn() -> void:
	if s.phase == Rules.OVER:
		_page_win()
		return
	pt_on = true
	lay = _frames()
	later = []
	var root := Control.new()
	root.name = "turn"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	var board := _layer(root, "board")
	_board_bg(root)   # the background layer, first: under the board, the effects and the controls
	fx_layer = _layer(root, "effects")
	var ui := _layer(root, "controls")
	var focus: int = s.turn
	page_gen += 1
	# a new roll: until its last die has landed the roller's plate keeps the total it had, the crown and FINAL ROUND
	# stay as they were, and the score, its line, the tokens and the bottom button are hidden and take no taps
	reveal_at = _reveal_time(focus)
	var now_ms := Time.get_ticks_msec()
	if reveal_at > 0.0:
		reveal_until_ms = now_ms + int(reveal_at * 1000.0)
		reveal_turn = s.turn_count
	elif animate and reveal_turn == s.turn_count and now_ms < reveal_until_ms:
		# built again before the dice have landed (a Sin card opened and closed, a resize): the rest of the wait still holds
		reveal_at = (reveal_until_ms - now_ms) / 1000.0
	holding = reveal_at > 0.0
	plate_long = _plates_fit()
	# the seats: one fixed row in seat order; the player whose turn it is lights up in place
	for i in s.seats.size():
		_put(board, _seat_v2(i, focus), lay.cols[i].column)
	# the table: the score, the dice and the pot on one surface
	_put(board, _table_v2(focus), lay.table)
	# the top bar: the round (or FINAL ROUND), Menu
	_top_bar(ui)
	# Strike's or Deal's choice, or Jealous Grasp's copies: a card on the table, in the chooser's seat colour
	var card := _table_card()
	if card != null and card.has_meta("choice_rect"):
		_put(ui, card, card.get_meta("choice_rect"))
	elif card != null:
		_place_card(ui, card)
	# the one instruction: the hint line
	title = _garamond_label("", 16, BONE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.set_meta("hint", true)
	_put(ui, title, lay.hint)
	# the tokens and the bottom button
	buttons = Control.new()
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ctl: Rect2 = lay.tokens.merge(lay.bottom)
	_put(ui, buttons, ctl)
	token_row = HBoxContainer.new()
	token_row.add_theme_constant_override("separation", px(8))
	token_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(buttons, token_row, Rect2(lay.tokens.position - ctl.position, lay.tokens.size))
	var any := _tokens()
	var bottom := _bottom_v2()
	if bottom != null:
		_put(buttons, bottom, Rect2(lay.bottom.position - ctl.position, lay.bottom.size))
	title.text = _hint_now(any)
	if s.phase == Rules.FATE and not act.is_empty() and act.by == s.turn and ["hubris", "glance"].has(act_key()):
		title.text = _armed_hint()
	if card_hint != "":
		title.text = card_hint   # the card is the instruction: the hint says what happened
	if flash_line != "":
		title.text = flash_line   # what the last ability did, in full, until the next tap
	if hint_override != "":
		title.text = hint_override
		hint_override = ""
	pt_on = false
	for f in later:
		f.call()
	later = []
	if reveal_at > 0.0:
		for n in [score_label, text, token_row, bottom]:
			if n != null and is_instance_valid(n):
				n.modulate.a = 0.0
				var tw: Tween = n.create_tween()
				tw.tween_interval(reveal_at)
				tw.tween_property(n, "modulate:a", 1.0, 0.15)
		# no taps on what is hidden: the tokens and the bottom button are switched off, and a blocker lies over them and
		# the table, so a second tap on Roll lands on nothing
		locked = []
		for b in _buttons_in(buttons):
			if not b.disabled:
				b.disabled = true
				locked.append(b)
		reveal_block = Control.new()
		reveal_block.mouse_filter = Control.MOUSE_FILTER_STOP
		reveal_block.set_meta("reveal_lock", true)
		_put(ui, reveal_block, Rect2(lay.table.position, lay.table.size))
		var cover := Control.new()
		cover.mouse_filter = Control.MOUSE_FILTER_STOP
		cover.set_meta("reveal_lock", true)
		reveal_block.add_child(cover)
		cover.position = (ctl.position - lay.table.position) * pt_k
		cover.size = ctl.size * pt_k
		get_tree().create_timer(reveal_at).timeout.connect(_reveal_now.bind(page_gen))


## FINAL ROUND · BEAT n in the top bar (FINAL · BEAT n where that does not fit), or the round; while a roll is still
## landing, what it said before the roll.
func _final_banner() -> void:
	var words := ""
	if holding:
		words = final_shown
	else:
		var fl := Rules.final_leader(s)
		if fl >= 0:
			words = "FINAL ROUND · BEAT %d" % s.seats[fl].points
			if cinzel_bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x > px(lay.bar.size.x - 72 - 20):
				words = "FINAL · BEAT %d" % s.seats[fl].points
		final_shown = words
	final_box.visible = words != ""
	header.visible = words == ""
	final_label.text = words


## Seconds until the last die of a new roll of this seat has landed (0 when nothing is landing).
func _reveal_time(i: int) -> float:
	if not animate or s.phase == Rules.FATE or seen_rolls.size() <= i:
		return 0.0
	var faces: Array = s.seats[i].last_roll
	var was_r: Array = seen_rolls[i]
	if was_r == faces or was_r.size() == faces.size() + 1:
		return 0.0   # unchanged, or a die left the row (Feast, a die lent)
	var changed := 0
	for j in faces.size():
		if not (j < was_r.size() and was_r[j] == faces[j] and was_r.size() == faces.size()):
			changed += 1
	return (changed - 1) * ANIM_DIE_STEP + ANIM_DIE if changed > 0 else 0.0


## The total a plate shows: the turn player's from before the roll while it is still landing.
func _shown_pts(i: int) -> int:
	if holding and i == s.turn and seen_points.size() > i:
		return seen_points[i]
	return s.seats[i].points


func _shown_purg(i: int) -> bool:
	if holding and i == s.turn:
		return roll_purg
	return s.seats[i].purgatory


## The roll has landed: the plates take the new totals (counted up), the crown and FINAL ROUND follow, and the tokens and
## the bottom button take taps again. Nothing else is rebuilt.
func _reveal_now(gen: int) -> void:
	if gen != page_gen or not holding or page == null or not is_instance_valid(page):
		return
	holding = false
	pt_on = true
	for i in s.seats.size():
		var old: Control = panels[i].get("plate")
		if old == null or not is_instance_valid(old):
			continue
		var nw := _plate_v2(i)
		var par := old.get_parent()
		par.add_child(nw)
		par.move_child(nw, old.get_index())
		nw.position = old.position
		nw.size = old.size
		par.remove_child(old)
		old.queue_free()
		panels[i].plate = nw
		panels[i].points = nw.get_meta("points")
		_show_points(i, s.seats[i].points)
	if final_box != null and is_instance_valid(final_box):
		_final_banner()
	pt_on = false
	for b in locked:
		if is_instance_valid(b):
			b.disabled = false
	locked = []
	if reveal_block != null and is_instance_valid(reveal_block):
		reveal_block.queue_free()
	reveal_block = null
	_cue_update()   # the roll has landed: what to tap next can be shown


## The top bar: ROUND 4 · TO 1000, or FINAL ROUND · BEAT 1040 in its place; Menu on the right.
func _top_bar(ui: Control) -> void:
	var bar: Rect2 = lay.bar
	header = _cinzel_label("ROUND %d · TO %d" % [s.round_number, int(s.cfg.win)], 13, Kit.ink("label"), true)
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(ui, header, Rect2(bar.position, Vector2(bar.size.x - 72, bar.size.y)))
	var fl := Rules.final_leader(s)
	final_box = PanelContainer.new()
	Kit.panel(final_box, "inset_wood", Vector2(px(8), 0), BONE, 1.0, Color.WHITE, Kit.SLIM_STRIP * pt_k)   # the kit: wood in a thin bone rim
	final_label = _cinzel_label("", 13, Kit.ink("title"), true)
	final_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Kit.gilt(final_label)   # FINAL ROUND · BEAT n: gold leaf
	final_box.add_child(final_label)
	_final_banner()
	_put(ui, final_box, Rect2(bar.position + Vector2(0, 6), Vector2(bar.size.x - 72, bar.size.y - 12)))   # always in the tree (hidden when not the final round): nothing built is left over
	help_btn = _outline_button("menu", "Menu", _on_menu)
	help_btn.add_theme_font_size_override("font_size", fpx(13))
	help_btn.add_theme_font_override("font", cinzel_bold)
	Kit.button(help_btn, "pill_pewter", 44.0 * pt_k)
	menu_btn = help_btn
	_put(ui, help_btn, Rect2(Vector2(bar.end.x - 64, bar.position.y), Vector2(64, 44)))


## A seat (v2): a column of fixed frames, the arched window, the plate, the rival dice, the strip. Nothing on the art.
func _seat_v2(i: int, focus: int) -> Control:
	var p = s.seats[i]
	var c: Dictionary = lay.cols[i]
	var o: Vector2 = c.column.position
	var col := Control.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_meta("seat", i)
	var info := _arm_info(i)
	var state := "normal"
	if i == focus:
		state = "active"
	if p.purgatory:
		state = "purgatory" if i != focus else "active_purgatory"
	if info.has("why"):
		state = "dimmed"
	elif info.get("picked", false):
		state = "picked"
	elif info.get("target", false):
		state = "target"
	elif info.get("choose", false):
		state = "choose"
	elif flash.has(i) and str(flash[i]).begins_with("-") and i != focus:
		state = "hit"
	var win := _arch_window(i, c.window.size, state)
	_put(col, win, Rect2(c.window.position - o, c.window.size))
	if info.get("target", false) or info.get("picked", false):
		btn["target%d" % i] = win
		var bw := str(info.get("badge", ""))
		win.set_meta("words", bw.left(1).to_upper() + bw.substr(1))
	var plate := _plate_v2(i)
	_put(col, plate, Rect2(c.plate.position - o, c.plate.size))
	# the rival dice: 24 pt with pips, up to what two rows hold; smaller only past that. The active seat's are on the table.
	var hold := Control.new()
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(col, hold, Rect2(c.dice.position - o, c.dice.size))
	var roll := HFlowContainer.new()
	roll.alignment = FlowContainer.ALIGNMENT_CENTER
	roll.add_theme_constant_override("h_separation", px(3))
	roll.add_theme_constant_override("v_separation", px(3))
	roll.set_anchors_preset(Control.PRESET_FULL_RECT)
	roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(roll)
	var faces: Array = [] if i == focus else p.last_roll
	var per: int = int(floor((c.dice.size.x + 3.0) / 27.0))
	var dpt := 24.0
	if faces.size() > per * 2:
		var need: int = int(ceil(faces.size() / 2.0))
		dpt = floorf((c.dice.size.x - (need - 1) * 3.0) / need)
	for j in faces.size():
		var dd := _die(faces[j], px(dpt))
		if j >= faces.size() - p.held:
			_ring(dd, BORROWED, maxi(1, px(1.5)))
		roll.add_child(dd)
	# the strip: Spark, a preview, a reason, a result or the seat's status; never on the art
	var strip := _strip(i, info, focus)
	_put(col, strip, Rect2(c.strip.position - o, c.strip.size))
	var pts: Label = plate.get_meta("points")
	var dict := {"tile": col, "node": col, "sin": win, "points": pts, "roll": roll, "tag": strip.get_meta("label") if strip.has_meta("label") else null,
		"spark": btn.get("spark_out") if btn.has("spark_out") and strip.is_ancestor_of(btn.spark_out) else null, "window": win, "plate": plate, "strip": strip}
	panels[i] = dict
	if i == focus:
		own_win = win
	# counted and popped once the page is in the tree (a node not yet on screen does not animate)
	later.append(_show_points.bind(i, _shown_pts(i)))
	if i != focus:
		later.append(_pop_dice.bind(i, faces, roll))
	return col


## The Sin window (v2): the art masked to its arch, no square frame; the state is drawn as an arch outline.
## States: normal, active (its seat colour), active_purgatory, purgatory, target, picked, choose, dimmed, hit.
func _arch_window(i: int, sz: Vector2, state: String) -> Button:
	var sn: String = s.seats[i].sin
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not Sins.INFO.has(sn)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art := _Arch.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	if real_art and sn != "":
		art.tex = load("res://assets/art/runtime/sins/%s_window.png" % sn)
	else:
		art.fill = Color("2b2230")
		var nl := _cinzel_label(sin_name(i).to_upper() if sn != "" else "", 13, MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(nl)
	b.add_child(art)
	var edge := _Arch.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge.outline_only = true
	b.set_meta("edge", edge)   # the "tap this next" cue pulses it (_cue_update)
	match state:
		"active":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
			edge.glow = true
		"active_purgatory":
			edge.edge = DANGER
			edge.width = px(3)
			edge.glow = true
		"purgatory":
			edge.edge = DANGER
			edge.width = px(1.5)
		"target", "picked":
			edge.edge = TARGETABLE
			edge.width = px(3)
			edge.glow = state == "picked"
		"choose":
			edge.edge = SEAT_COLORS[i]
			edge.width = px(3)
		"hit":
			edge.edge = DANGER
			edge.width = px(2)
	b.add_child(edge)
	if state == "dimmed":
		art.modulate = Color(1, 1, 1, 0.4)
	elif state == "purgatory" or state == "active_purgatory":
		art.modulate = Color(0.55, 0.5, 0.52)
	b.pressed.connect(_on_window.bind(i))
	b.set_meta("key", "sin%d" % i)
	b.set_meta("button", b)
	b.set_meta("sin", sn)
	b.set_meta("state", state)
	b.set_meta("arch", true)
	btn["sin%d" % i] = b
	return b


## The window art in its arch (the art's corners are already clear), or a flat arch; or only the arch's outline.
## The "tap this next" cue on a rounded box (a token, the bottom button): an outline whose glow grows and shrinks.
class _Ring extends Control:
	var col := Color.WHITE
	var radius := 10
	var k := 1.0
	var pulse := 0.0:
		set(v):
			pulse = v
			queue_redraw()
	var rest := 0.0:    # the still form (Reduce Motion): a fixed 2 pt outline
		set(v):
			rest = v
			queue_redraw()
	func _draw() -> void:
		var a: float = maxf(pulse, rest)
		if a <= 0.0:
			return
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.border_color = Color(col, maxf(0.9 * pulse, rest))
		sb.set_border_width_all(maxi(1, int(round(2.0 * k))))
		sb.set_corner_radius_all(mini(radius, int(size.y / 2.0)))   # a kit piece asks for more than it has: a pill's round ends
		sb.shadow_color = Color(col, 0.5 * pulse)
		sb.shadow_size = int(round(10.0 * k * pulse))
		draw_style_box(sb, Rect2(Vector2.ZERO, size))


class _Arch extends Control:
	var tex: Texture2D
	var fill := Color(0, 0, 0, 0)
	var edge := Color(0, 0, 0, 0)
	var width := 0.0
	var glow := false
	var outline_only := false
	var pulse := 0.0:   # the "tap this next" cue: 0 to 1, a glow that grows out of the edge
		set(v):
			pulse = v
			queue_redraw()
	var rest := 0.0:    # its still form (Reduce Motion): a thicker edge with a fixed glow
		set(v):
			rest = v
			queue_redraw()
	func arch(inset: float) -> PackedVector2Array:
		var r: float = size.x / 2.0 - inset
		var c := Vector2(size.x / 2.0, size.x / 2.0)
		var pts := PackedVector2Array()
		pts.append(Vector2(inset, size.y - inset))
		for k in 33:
			var a: float = PI + PI * k / 32.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		pts.append(Vector2(size.x - inset, size.y - inset))
		return pts
	## A Sin's living portrait (ui/sin_live.gd), on the Sin pick only: live_sin's frames drawn in place of tex, moving
	## while it is the Sin in view (SinLive.focused) unless live_hold (still, headless, Reduce Motion), else its idle
	## frame 0. Its still (tex) if the Sin's frames are missing. On the blend tier the shader mixes the frame due now with
	## the next one. A puppet Sin (Wrath, Stage 2) draws its puppet node (ui/sin_puppet.gd) while it moves, behind this
	## window's own drawing (the edge); else its still. The node is made when its layers are in and freed when it stops.
	var live_sin := ""
	var live := false:
		set(v):
			live = v
			set_process(v)
			if v and SinLive.blend():
				material = ShaderMaterial.new()
				material.shader = SinLive.blend_shader()
	var live_hold := true
	var puppet: Node2D
	func _process(d: float) -> void:
		var moving: bool = live and not live_hold and SinLive.focused == live_sin and is_visible_in_tree()
		if moving:
			SinLive.advance(d)
			queue_redraw()
		_sync_puppet(moving)
	func _sync_puppet(moving: bool) -> void:
		var lp = SinLive.of(live_sin) if live and live_sin != "" else null
		var show: bool = moving and lp != null and lp.puppet and not lp.broken and lp.ready()
		if show and puppet == null:
			puppet = lp.make_puppet()
			if puppet != null:
				puppet.show_behind_parent = true
				add_child(puppet)
			queue_redraw()
		elif not show and puppet != null:
			puppet.queue_free()
			puppet = null
			queue_redraw()
		if puppet != null:
			puppet.scale = size / Vector2(lp.spec.size[0], lp.spec.size[1])
			puppet.pose(lp.puppet_t())
	func _draw() -> void:
		if not outline_only:
			var lp = SinLive.of(live_sin) if live and live_sin != "" else null
			if lp != null and not lp.broken and lp.puppet and puppet != null:
				pass   # the puppet node draws the picture
			elif lp != null and not lp.broken:
				var f: Array = lp.now() if not live_hold and SinLive.focused == live_sin else lp.still()
				if material is ShaderMaterial:
					material.set_shader_parameter("next_frame", f[1])
					material.set_shader_parameter("mix_t", f[2])
				draw_texture_rect(f[0], Rect2(Vector2.ZERO, size), false)
			elif tex != null:
				draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			elif fill.a > 0.0:
				draw_colored_polygon(arch(0.0), fill)
		if width > 0.0 and edge.a > 0.0:
			var p := arch(width / 2.0)
			p.append(p[0])
			if glow:
				var g := arch(-width * 0.5)
				g.append(g[0])
				draw_polyline(g, Color(edge, 0.3), width * 1.6, true)
			draw_polyline(p, edge, width, true)
			if pulse > 0.0:
				var q := arch(-width * (0.5 + 2.0 * pulse))
				q.append(q[0])
				draw_polyline(q, Color(edge, 0.55 * pulse), width * (1.0 + 3.0 * pulse), true)
			if rest > 0.0:
				var q2 := arch(-width * 0.5)
				q2.append(q2[0])
				draw_polyline(q2, Color(edge, 0.45), width * 2.4, true)
				draw_polyline(p, edge, width * 1.4, true)


## The "tap this next" cue (Ben, 2026-11-29): one cue everywhere, the edge pulse. On the turn screen, after every redraw,
## _cue_targets names what to tap next: the target windows of an armed ability (c), the usable tokens (a), or the bottom
## button when it confirms (Feast, Superiority, a Grasp copy; Roll with Hubris or Glance) or is the only thing left (b).
## A new moment pulses them (CUE cycles of cue_cycle s); any tap stops it (the page is rebuilt and the moment, unchanged,
## does not pulse again); with nothing tapped for cue_idle s it pulses again, at most CUE_IDLE_MAX times a moment. With
## Reduce Motion on, nothing moves: the targets keep their still form (a thicker edge) while the moment lasts.
var cue_cycle := 0.9
var cue_cycles := 3
var cue_idle := 4.0
const CUE_IDLE_MAX := 3
var cue_key := ""          # the moment the cue is for ("" for none)
var cue_left := 0          # idle repeats left in this moment
var cue_runs := 0          # pulses run in this moment (the tests read it)
var cue_nodes: Array = []  # what pulses now (a _Ring or a window's _Arch)
var cue_tweens: Array = []
var cue_wait_gen := 0
var reduce_motion := false # the phone's Reduce Motion (read at start and on every resume)


func _read_reduce_motion() -> void:
	if fake_reduce:
		reduce_motion = true
		return
	reduce_motion = reduce_from(DisplayServer.accessibility_should_reduce_animation())


## The engine's answer about Reduce Motion as on or off. It is an int, not a bool: 1 on, 0 off, -1 unknown (the
## platform does not report it: in Godot 4.7 only macOS, Windows and Android do, so an iPhone always says -1). Only 1 is
## on. Assigned straight to a bool, -1 reads as true, and build 157 (0.32.0) held the whole menu still on an iPhone
## with Reduce Motion off. A setting the platform cannot report is not taken as on.
static func reduce_from(answer: int) -> bool:
	return answer == 1


## What to tap next, as [moment, controls]; ["", []] for nothing; ["hold", []] while a card is up or a roll is landing.
func _cue_targets() -> Array:
	if s == null or view != "turn" or not v2_on or s.phase == Rules.OVER:
		return ["", []]
	if holding or sin_card.visible or game_menu.visible or log_card.visible or rules_page.visible or confirm_card.visible or notes_card.visible or main_menu.visible:
		return ["hold", []]
	if not act.is_empty():
		if act.by != s.turn:
			return ["", []]
		var wins := []
		for i in s.seats.size():
			var key := "target%d" % i
			if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
				wins.append(btn[key])
		if not wins.is_empty():
			return ["c:%s:%d" % [act.key, s.turn_count], wins]
		for key in ["confirm", "roll"]:
			if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
				return ["b:%s:%s:%d" % [key, act.key, s.turn_count], [btn[key]]]
		return ["", []]
	var tokens := []
	for key in btn:
		var b = btn[key]
		if is_instance_valid(b) and str(b.get_meta("token", "")) == "on" and not b.disabled:
			tokens.append(b)
	if not tokens.is_empty():
		return ["a:%d:%s" % [s.turn_count, s.phase], tokens]
	for key in ["roll", "settle", "pass"]:
		if btn.has(key) and is_instance_valid(btn[key]) and not btn[key].disabled:
			return ["b:%s:%d" % [key, s.turn_count], [btn[key]]]
	return ["", []]


## The thing that pulses on a control: a target window's arched edge, else a ring around the box (made once).
func _cue_pulser(c: Control) -> Control:
	if c.has_meta("edge"):
		return c.get_meta("edge")
	if c.has_meta("cue_ring") and is_instance_valid(c.get_meta("cue_ring")):
		return c.get_meta("cue_ring")
	var r := _Ring.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.col = GOLD if c.get_meta("key", "") != "" and ["roll", "settle", "pass", "confirm"].has(str(c.get_meta("key", ""))) else BONE
	r.radius = 100000 if c.has_meta("piece") else px(10)   # around a kit piece: its round ends
	r.k = pt_k if pt_on or v2_on else 1.0
	r.set_meta("cue", true)
	c.add_child(r)
	c.set_meta("cue_ring", r)
	return r


func _cue_update() -> void:
	var t: Array = _cue_targets()
	var key: String = t[0]
	if key == "hold":
		_cue_stop()
		return
	cue_nodes = []
	for c in t[1]:
		cue_nodes.append(_cue_pulser(c))
	if key == "":
		cue_key = ""
		return
	if reduce_motion:
		for n in cue_nodes:
			n.rest = 1.0   # the still form, while the moment lasts
	if key != cue_key:
		cue_key = key
		cue_left = CUE_IDLE_MAX
		cue_runs = 0
		_cue_pulse()
	_cue_wait()


func _cue_pulse() -> void:
	if not animate or reduce_motion:
		return
	cue_runs += 1
	for n in cue_nodes:
		if not is_instance_valid(n):
			continue
		var tw: Tween = n.create_tween()
		for i in cue_cycles:
			tw.tween_property(n, "pulse", 1.0, cue_cycle / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "pulse", 0.0, cue_cycle / 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		cue_tweens.append(tw)


func _cue_stop() -> void:
	for tw in cue_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	cue_tweens = []
	for n in cue_nodes:
		if is_instance_valid(n):
			n.pulse = 0.0
	cue_wait_gen += 1


## Nothing tapped for cue_idle seconds after the pulse: it pulses again (at most CUE_IDLE_MAX times a moment).
func _cue_wait() -> void:
	cue_wait_gen += 1
	if not animate or reduce_motion or cue_left <= 0:
		return
	var g := cue_wait_gen
	var key := cue_key
	get_tree().create_timer(cue_cycle * cue_cycles + cue_idle).timeout.connect(func():
		if g != cue_wait_gen or key != cue_key or cue_left <= 0 or cue_nodes.is_empty():
			return
		cue_left -= 1
		_cue_pulse()
		_cue_wait())


## Any touch stops the pulse at once (a tap that rebuilds the page stops it too, and restarts the idle wait). On the main
## menu any touch also ends the room's entrance at once and makes its idle rattle wait again (Room.touched).
## The skip (Ben, 2026-12-01): a touch while the entrance is shown only skips it. It and the rest of that touch, to its
## release, are marked handled here, before the menu's buttons see them (the engine sends a touch to every _input before
## the GUI, and a handled one goes no further), so the skip never also presses PLAY or a link. On a phone one touch comes
## as a screen touch then an emulated mouse press, and its two releases: the presses are counted and the skip holds until
## each is released. Buttons answer from the next touch on. Losing the app's focus ends it (a release may never come).
func _input(ev: InputEvent) -> void:
	var pointer: bool = ev is InputEventMouseButton or ev is InputEventScreenTouch
	if skip_tap and (pointer or ev is InputEventMouseMotion or ev is InputEventScreenDrag):
		get_viewport().set_input_as_handled()
		if pointer:
			skip_downs += 1 if ev.pressed else -1
			if skip_downs <= 0:
				skip_tap = false   # that touch is over
				skip_downs = 0
		return
	if not (pointer and ev.pressed):
		return
	if not cue_tweens.is_empty():
		_cue_stop()
	if room != null and main_menu != null and main_menu.visible:
		var skipping: bool = room.entering()
		room.touched()
		if skipping:
			skip_tap = true
			skip_downs = 1
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		skip_tap = false   # a skip's release may never come: the next touch is a touch
		skip_downs = 0
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_read_reduce_motion()
		if s != null and is_inside_tree():
			_refresh()


var page_gen := 0         # counts turn-screen builds: a reveal timer from an older build does nothing
var reveal_until_ms := 0  # when the last die of the latest roll lands (Time.get_ticks_msec)
var reveal_turn := -1     # the turn (s.turn_count) that roll belongs to
var holding := false      # a new roll is still landing: plates, crown and FINAL ROUND show what they did before it
var roll_purg := false    # the turn player was in Purgatory before their roll
var locked: Array = []    # the buttons switched off until the roll has landed
var reveal_block: Control # lies over the table and the controls until then
var final_shown := ""     # the FINAL ROUND banner's words as last shown ("" for none)
var feast_index := -1    # the die Feast gave up (its place in the row), for its flight
var reveal_at := 0.0      # seconds until the last die of a new roll has landed
var score_label: Label    # the table's big number
var last_fly_to := Rect2()   # where the last die to fly was sent (the tests read it)
var later: Array = []     # the counts and pops to start once the turn screen is in the tree
var plate_long := false   # this row's plates say PLAYER n (every one fits), else Pn: one form for the whole row


## Do all the plates have room for PLAYER n beside the score (and the leader's crown)?
func _plates_fit() -> bool:
	var fs13 := fpx(13)
	for i in s.seats.size():
		var need: float = cinzel_bold.get_string_size(seat_name(i).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs13).x + cinzel_bold.get_string_size(str(s.seats[i].points), HORIZONTAL_ALIGNMENT_LEFT, -1, fs13).x + px(3) + 2.0 * px(PLATE_RIM) + px(4) + px(14)
		if need > lay.cols[i].plate.size.x * pt_k:
			return false
	return true


## Plate (v2): the name and the score, 13. The leader's: the kit's wood in a rim of the leader's silver, a small crown and
## silver words; in Purgatory, the kit's red wood.
const PLATE_RIM := 6.0   # the leader's plate: its words start this far in, points (on the wood, inside the rim)
func _plate_v2(i: int) -> Control:
	var p = s.seats[i]
	var leader := _leader(true) == i
	var purg: bool = _shown_purg(i)
	var pc := PanelContainer.new()
	var side: float = px(PLATE_RIM if leader else 5.0)
	if leader:
		Kit.panel(pc, "inset_wood", Vector2(side, 0), LEADER, 1.0, Color.WHITE, Kit.SLIM_PLATE * pt_k)   # the kit: wood in a thin rim of the leader's silver
	elif purg:
		pc.add_theme_stylebox_override("panel", Kit.fill("inset_danger", Color.WHITE, Vector2(side, 0)))   # the kit: red wood
		pc.set_meta("piece", "inset_danger")
	else:
		pc.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, Vector2(side, 0)))   # a plain plate is words only: no box
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nr := HBoxContainer.new()
	nr.add_theme_constant_override("separation", px(3))
	nr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(nr)
	if leader:
		var cr := _Crown.new()
		cr.color = LEADER
		cr.custom_minimum_size = Vector2(px(11), px(8))
		cr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nr.add_child(cr)
	var wide: bool = plate_long
	var nm := _cinzel_label(seat_name(i).to_upper() if wide else seat_tag(i), 13, LEADER if leader else (BONE if purg else SEAT_COLORS[i]), true)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.clip_text = true
	# what the plate leaves the name: its width less the margins, the gap, the score and the crown. A tag that does not
	# fit there even at 13 shows as many of its letters as fit (2, then 1), so it is never cut (Ben, 2026-11-29)
	var room_px: float = lay.cols[i].plate.size.x * pt_k - 2.0 * side - px(3) - _cinzel_w(str(_shown_pts(i)), 13) - (px(11) + px(3) if leader else 0) - 2.0
	if not _fit_name(nm, 13, room_px) and not wide:
		var tg := seat_tag(i)
		for n in [2, 1]:
			nm.text = tg.left(n)
			if _fit_name(nm, 13, room_px):
				break
	nr.add_child(nm)
	var pts := _cinzel_label(str(_shown_pts(i)), 13, LEADER if leader else BONE, true)
	pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nr.add_child(pts)
	pc.set_meta("points", pts)
	pc.set_meta("leader", leader)
	return pc


## The strip under a window (v2): one thing at a time, in this order. Spark of Rage on another's turn (a button);
## what firing would do, framed in the targetable colour; Picked; why it cannot be picked; Choosing; what the last
## ability did to this seat; else the seat's status.
const STRIP_RIM := 4.0   # a framed strip: its words start this far in, points (on the wood, inside the thin rim)


func _strip(i: int, info: Dictionary, focus: int) -> Control:
	var p = s.seats[i]
	var sz: Vector2 = lay.cols[i].strip.size
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := Color(0, 0, 0, 0)
	var fill := Color(0, 0, 0, 0)
	var words := ""
	var col := BONE
	var other_armed: bool = not act.is_empty() and not (act.key == "spark" and act.by == i)
	if p.sin == "wrath" and i != s.turn and not info.get("choose", false) and not other_armed:
		var why := Rules.block(s, "spark", {"by": i})
		var armed_here: bool = not act.is_empty() and act.key == "spark" and act.by == i
		if why == "" or armed_here:
			box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			Kit.button(b, "pill_pewter", sz.y * pt_k)   # pewter when idle as when armed: gold is only for the one thing to press now
			var bl := _cinzel_label("Cancel" if armed_here else "Spark", 13, BONE, true)
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			bl.set_anchors_preset(Control.PRESET_FULL_RECT)
			bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(bl)
			b.pressed.connect(_on_ability.bind("spark", i))
			b.set_meta("key", "spark_out")
			b.set_meta("words", bl.text)
			btn["spark_out"] = b
			if armed_here:
				btn["back"] = b
			box.add_child(b)
			return box
	if info.has("badge") and str(info.badge) != "":
		words = str(info.badge)
		frame = TARGETABLE
	elif info.get("picked", false):
		words = "Picked"
		frame = TARGETABLE
		fill = Color(TARGETABLE, 0.16)
	elif info.has("why"):
		words = str(info.why)
		col = MUTED
	elif info.get("choose", false):
		words = "Choosing"
		col = SEAT_COLORS[i]
	elif flash.has(i) and i != focus:
		words = str(flash[i])
		col = DANGER if words.begins_with("-") else BONE
	else:
		words = _status(i)
		if s.winner == i:
			col = GOLD
		elif i == focus:
			words = "Your turn" if words == "" else words
			col = SEAT_COLORS[i]
		elif p.purgatory:
			words = "In Purgatory" if words == "" else "In Purgatory · " + words
			col = DANGER
		elif _lent(i) > 0 and not p.armed:
			col = BORROWED
	# the kit: what firing would do and Picked on wood in a rim of the targetable color (Picked lit); Choosing on plain
	# wood; every other strip is words only
	var room_pt: float = sz.x - 8.0
	if frame.a > 0:
		Kit.panel(box, "inset_wood", Vector2(px(STRIP_RIM), 0), frame, 1.0, Color(Kit.LIT, Kit.LIT, Kit.LIT) if fill.a > 0 else Color.WHITE, Kit.SLIM_STRIP * pt_k)
		room_pt = sz.x - 2.0 * STRIP_RIM
	elif info.get("choose", false) and words == "Choosing":
		box.add_theme_stylebox_override("panel", Kit.fill("inset_wood", Color.WHITE, Vector2(px(3), 0)))
		box.set_meta("piece", "inset_wood")
	else:
		box.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 10, Vector2(px(3), 0)))
	if words != "":
		words = words.left(1).to_upper() + words.substr(1)
		var l := _fit_label(words, room_pt, col)
		l.set_meta("badge_text", true)
		box.add_child(l)
		box.set_meta("label", l)
		box.set_meta("badge", words)
		if frame == TARGETABLE:
			box.set_meta("badge_box", true)
	box.set_meta("strip", true)
	return box


## Short words in a strip: Garamond 16 on up to two lines; words that would take three, Cinzel Bold 13.
func _fit_label(words: String, wpt: float, col: Color) -> Label:
	var l: Label
	if _lines_of(words, wpt, 16.0) > 2:
		l = _cinzel_label(words, 13, col, true)
	else:
		l = _garamond_label(words, 16, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return l


## Lines these words take at this width (points) in Garamond at this size, wrapped word by word (explicit breaks kept).
func _lines_of(words: String, wpt: float, size_pt: float) -> int:
	var fs := fpx(size_pt)
	var n := 0
	for para in words.split("\n"):
		var line := ""
		n += 1
		for wd in para.split(" "):
			var t: String = wd if line == "" else line + " " + wd
			if garamond.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > px(wpt) and line != "":
				n += 1
				line = wd
			else:
				line = t
	return n


## The table (v2): one surface (TableSurface) with the active player's name and Sin, the score, the line under it, the
## pot, and their dice along the bottom.
func _table_v2(i: int) -> Control:
	var p = s.seats[i]
	var t := Panel.new()
	t.name = "TableSurface"
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_stylebox_override("panel", _box(TABLE_FILL, TABLE_RIM, px(2), 18, Vector2.ZERO))
	t.set_meta("surface", true)
	_felt(t)   # the felt and its wood rim replace the placeholder fill (Stage 6)
	table_node = t
	if lay.roomy:
		var nm := _cinzel_label("%s · %s" % [seat_name(i), sin_name(i)], 16, SEAT_COLORS[i], true)
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.clip_text = true
		_put(t, nm, lay.t_name)
	# the big number (warm bone, flat: leaf is for headings): the roll's value after it, else your points; the line;
	# PURGATORY in the band
	var big := str(p.points)
	var big_col := Kit.ink("score")
	var line := ""
	var line_col := MUTED
	if s.phase == Rules.FATE:
		var n: int = p.dice - (1 if p.glance > 0 else 0)
		line = "In Purgatory" if p.purgatory else "%s ready" % dice_text(n) + (", plus a copied %d" % p.glance if p.glance > 0 else "")
		line_col = DANGER if p.purgatory else MUTED
	elif s.phase == Rules.SWAP:
		line = "Swap before scoring"
	elif flash_line != "":
		line = ""   # the result's sentence is the hint; the score stays here
	elif p.purgatory:
		big = "0"
		line = "%d, no score this turn" % p.points
		line_col = DANGER
	else:
		big = _sgn(p.last_score + int(shares[i][1]))
		line = "%d → %d" % [roll_before, p.points]
		var rs := _roll_short(i)
		if rs != "":
			line += " · " + rs
	var score := _cinzel_label(big, float(lay.score_pt), big_col, true)
	score.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score.set_meta("score", true)
	_put(t, score, lay.t_score)
	banner = null
	if p.purgatory and s.phase == Rules.END:
		banner = _cinzel_label("PURGATORY", 40, DANGER, true)
		banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Kit.gilt(banner, true)   # engraved in red
		_put(t, banner, lay.t_band)
	text = _garamond_label(line, 16, line_col)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.vertical_alignment = VERTICAL_ALIGNMENT_TOP if lay.roomy else VERTICAL_ALIGNMENT_CENTER
	_put(t, text, lay.t_line)
	if _choice_up():
		score.visible = false   # the choice card is where the score and the line were
		text.visible = false
	# the pot: the spare dice, an object dice fly to and from
	var pot := _Bowl.new()   # a round dish, drawn: not one more box on the table
	pot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pot.fill = Color(BG, 0.55)
	pot.rim = TABLE_RIM.lightened(0.25)
	pot.width = px(1.5)
	pot.set_meta("key", "pot")
	_put(t, pot, lay.t_pot)
	pot_label = _cinzel_label("POT %d" % s.supply, 13, Kit.ink("plate"), true)
	pot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(pot, pot_label, Rect2(Vector2.ZERO, lay.t_pot.size))
	pot_chip = pot
	# the dice: 1 to 5 at the table's size, left to right from the same place; 6 or more in the same row, smaller
	var faces: Array = []
	var empty := 0
	if s.phase == Rules.FATE:
		empty = p.dice - (1 if p.glance > 0 else 0)
		if p.glance > 0:
			faces = [p.glance]
	else:
		faces = p.last_roll
	# dice that arrive next turn (taken with Allure, or lent by a Strike or a Deal this turn): dashed slots, labelled
	var incoming: Array = []
	if s.phase != Rules.FATE:
		var n_in: int = maxi(0, p.dice - faces.size() - p.bought)
		var fresh_loans: Array = s.loans.filter(func(l): return l.taker == i and l.fresh)
		for l in fresh_loans.slice(maxi(0, fresh_loans.size() - n_in)):
			incoming.append(l.owner)
		for ar in arrivals:
			if ar.seat == i and incoming.size() < n_in:
				incoming.append(ar.from)
		while incoming.size() < n_in:
			incoming.append(-1)
	var count: int = faces.size() + empty + p.bought + incoming.size()
	var room: float = lay.t_dice.size.x
	var gpt := 8.0
	var dpt: float = lay.die
	if count > 5:
		gpt = 6.0
		dpt = minf(dpt, floorf((room - (count - 1) * gpt) / float(count)))
	var d: int = px(dpt)
	var flow := HBoxContainer.new()
	flow.add_theme_constant_override("separation", px(gpt))
	flow.alignment = BoxContainer.ALIGNMENT_BEGIN
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(t, flow, lay.t_dice)
	var mine: Array = []
	for l in s.loans:
		if l.taker == i:
			mine.append(l)
	for k in incoming.size():
		for l in mine:
			if l.fresh and l.owner == incoming[k]:
				mine.erase(l)   # taken this turn: it waits in a dashed slot, not on a rolled die
				break
	var shown_dice := []
	var gone_at := -1
	for fl in flies:
		if fl.get("from", "") == "gone" and animate:
			gone_at = int(fl.index)
	# Feast armed (or a Grasp copy of it): the die it will give up is marked before Confirm, with the points it gains
	var feast_j: int = _feast_die(i) if not act.is_empty() and act.by == i and act_key() == "feast" and s.phase != Rules.FATE else -1
	var fi := 0
	for f in faces:
		if fi == gone_at:
			# Feast: the place of the die given up stays open while it flies, then closes (the others do not jump)
			var hole := Control.new()
			hole.custom_minimum_size = Vector2(d, d)
			hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hole.set_meta("gone", true)
			flow.add_child(hole)
		fi += 1
		var dd := _die(f, d)
		if p.purgatory and s.phase != Rules.FATE and f <= int(s.cfg.low_max):
			_ring(dd, DANGER, px(2), true)
		elif last_r.get("escaped", false) and f <= int(s.cfg.low_max):
			_ring(dd, BONE, px(2), true)
		if fi - 1 == feast_j:
			_feast_tag(dd)
		shown_dice.append(dd)
		flow.add_child(dd)
	for k in empty:
		var dd := _die(0, d)
		shown_dice.append(dd)
		flow.add_child(dd)
	# the borrowed dice are the last ones rolled (or waiting)
	for k in mine.size():
		var idx: int = shown_dice.size() - mine.size() + k
		if idx >= 0 and idx < shown_dice.size():
			_loan_tag(shown_dice[idx], mine[k])
	for k in p.bought:
		var bd := _die(-1, d)
		bd.set_meta("bought", true)   # a bought die's slot: the first open one after the dice (where the buy flies to)
		flow.add_child(bd)
	for o in incoming:
		var dd := _die(-1, d, -1, ("FROM\n%s" % seat_tag(o)) if o >= 0 else "NEXT\nTURN")
		dd.set_meta("arriving", o)
		flow.add_child(dd)
	for dd in flow.get_children():
		dd.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if gone_at >= faces.size() and gone_at >= 0:
		var gap2 := Control.new()
		gap2.custom_minimum_size = Vector2(d, d)
		gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap2.set_meta("gone", true)
		flow.add_child(gap2)
		flow.move_child(gap2, faces.size())
	score_label = score
	tray = flow
	panels[i].roll = flow
	panels[i].node = t
	panels[i].active = true
	panels[i].table = t
	later.append(_pop_dice.bind(i, faces if s.phase != Rules.FATE else [], flow))
	return t


## Dice with pips (v2): a scoring die (4 to 6) bone with dark pips; 1 to 3 outlined with muted pips; an unrolled die an
## empty outline; a die bought or arriving (face -1) a dashed outline with its label.
func _die_v2(face: int, d: int, label: String) -> Control:
	var pc := Panel.new()
	pc.custom_minimum_size = Vector2(d, d)
	pc.size = pc.custom_minimum_size
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var radius: float = 4.0 if d < px(30) else 10.0
	if face == -1:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var arriving: bool = label.begins_with("FROM") or label.begins_with("NEXT")
		var dash := _Dashed.new()
		dash.color = BORROWED if arriving else MUTED
		dash.radius = px(radius)
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(dash)
		var nl := _cinzel_label(label, 13, BORROWED if arriving else MUTED, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.set_anchors_preset(Control.PRESET_FULL_RECT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(nl)
		pc.set_meta("face", -1)
		pc.set_meta("ghost", true)
		return pc
	var shown: int = face if face > -2 else -2 - face
	var high: bool = shown > int(s.cfg.low_max) and face > 0
	pc.add_theme_stylebox_override("panel", _box(BONE if high else Color(0, 0, 0, 0), Color(0, 0, 0, 0) if high else (LINE2 if face == 0 else MUTED), 0 if high else maxi(1, px(1.5)), radius, Vector2.ZERO))
	if face != 0:
		var pips := _Pips.new()
		pips.face = shown
		pips.color = DARK if high else MUTED
		pips.set_anchors_preset(Control.PRESET_FULL_RECT)
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(pips)
		pc.set_meta("pips", pips)
	pc.set_meta("face", shown)
	return pc


## A die's pips, drawn (cut: the height kept clear at its foot, for a loan tag).
class _Pips extends Control:
	var face := 1
	var color := Color.BLACK
	var cut := 0.0
	const AT := {1: [Vector2(0.5, 0.5)], 2: [Vector2(0.27, 0.27), Vector2(0.73, 0.73)],
		3: [Vector2(0.27, 0.27), Vector2(0.5, 0.5), Vector2(0.73, 0.73)],
		4: [Vector2(0.27, 0.27), Vector2(0.73, 0.27), Vector2(0.27, 0.73), Vector2(0.73, 0.73)],
		5: [Vector2(0.27, 0.27), Vector2(0.73, 0.27), Vector2(0.5, 0.5), Vector2(0.27, 0.73), Vector2(0.73, 0.73)],
		6: [Vector2(0.27, 0.25), Vector2(0.73, 0.25), Vector2(0.27, 0.5), Vector2(0.73, 0.5), Vector2(0.27, 0.75), Vector2(0.73, 0.75)]}
	func _draw() -> void:
		var h: float = size.y - cut
		var side: float = minf(size.x, h)
		var o := Vector2((size.x - side) / 2.0, (h - side) / 2.0)
		var r: float = side * 0.095
		for at in AT.get(face, []):
			draw_circle(o + at * side, r, color, true, -1.0, true)


const PASSIVE_OFF := "Off in Purgatory"   # an always-on token's words while its player is in Purgatory (on two lines: one is wider than a token)


## The tokens (v2): the Sin's two abilities and Buy a die, in one row, name and cost only. Armed: a gold outline
## (Armed), or the gold Confirm; Cancel takes Buy a die's place. Off: dimmed. Returns whether any ability can be used.
func _tokens() -> bool:
	var p = s.seats[s.turn]
	var any := false
	var mine: bool = not act.is_empty() and act.by == s.turn
	var slots: Array = []
	if Sins.INFO.has(p.sin):
		for tk in ["t1", "t2"]:
			var key: String = Sins.INFO[p.sin][tk].key
			var name: String = Sins.ability_name(key)
			var short: String = SHORT.get(key, name)
			if Sins.PASSIVE.has(key):
				if p.purgatory:
					# neither pays in Purgatory (game/rules.gd: vig_seat, settle): the token says so in place of "Always on"
					slots.append(_token(key, short, PASSIVE_OFF.replace(" in ", " in\n"), "passive", Callable(), name + " · " + PASSIVE_OFF, "%s: pays nothing while you are in Purgatory." % name))
					continue
				var out := _row_out(key)
				slots.append(_token(key, short, "Always on", "passive", Callable(), name + " · " + out.left(1).to_upper() + out.substr(1), "%s: %s." % [name, out.trim_prefix("Always on: ")]))
				continue
			if mine and act.key == key:
				# one cancel rule (Ben, 2026-11-29): a second tap on any armed token backs out, as Cancel does; Feast,
				# Superiority and a Grasp copy of Feast or Slow Drip confirm on the bottom button (_confirm_primary)
				slots.append(_token(key, short, "Armed", "armed", _on_ability.bind(key, s.turn), name + " · Armed", _armed_hint()))
				any = true
				continue
			var why := Rules.block(s, key)
			var reason := ""
			var detail := ""
			if not act.is_empty():
				why = "armed"
				reason = _armed_reason()
				detail = reason + "."
			elif why != "":
				reason = _short(key, why)
				detail = why
			else:
				var o2 := _row_out(key)
				detail = o2.left(1).to_upper() + o2.substr(1) + "."
			var words := name + " · " + (reason.left(1).to_upper() + reason.substr(1) if why != "" else _row_out(key).left(1).to_upper() + _row_out(key).substr(1))
			slots.append(_token(key, short, _cost_words(key), "off" if why != "" else "on", _on_ability.bind(key, s.turn), words, "%s: %s" % [name, detail]))
			any = any or why == ""
	if mine:
		slots.append(_token("back", "Cancel", "", "cancel", _on_back, "Cancel", "Cancel: nothing is used."))
	else:
		var off := Rules.max_buy(s) == 0 or not act.is_empty()
		var line := "-%d, %s next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)]
		var detail := ""
		if not act.is_empty():
			line = _armed_reason()
		elif p.purgatory:
			line = "No buying in Purgatory"
		elif s.phase == Rules.FATE or s.phase == Rules.SWAP:
			line = "After your roll"
		elif p.bought >= int(s.cfg.buys_a_turn):
			line = "Bought this turn"
		elif s.supply < 1:
			line = "The pot is empty"
		elif p.points < int(s.cfg.die_cost):
			line = "Need %d" % int(s.cfg.die_cost)
		detail = "Buy a die: %s." % (line if off else "%d points, and you roll %s from your next turn" % [int(s.cfg.die_cost), dice_text(next_dice(s.turn) + 1)])
		slots.append(_token("buy", "Buy a die", _cost_words("buy"), "off" if off else "on", _on_buy, "Buy a die · " + line, detail))
		any = any or not off
	for b in slots:
		token_row.add_child(b)
	return any


## A token's cost: Free, or its points now.
func _cost_words(key: String) -> String:
	if key == "buy":
		return "%d points" % int(s.cfg.die_cost)
	if Sins.tier(key) == 2:
		var c: int = Rules.cost_now(s, s.turn, key)
		return "Free" if c == 0 else "%d points" % c
	return "Free"


## A token: the name over the cost (Cinzel Bold 13), on a kit piece. States: on, off (dimmed, a tap says why), armed
## (the gold pill, gold words), cancel, passive (always on: a rimless inset). A long press puts its detail in the hint.
func _token(key: String, name: String, sub: String, state: String, then: Callable, words: String, detail: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, lay.tokens.size.y * pt_k)
	b.disabled = ["off", "passive"].has(state)   # an armed token can be tapped: it backs out
	var name_col := BONE
	var sub_col := MUTED
	# the kit (ui/kit.gd): pewter for every token, the gold pill for the armed one, a rimless inset for "Always on"
	var piece := "pill_pewter"
	match state:
		"armed", "confirm":
			piece = "pill_gold"
			name_col = GOLD
			sub_col = GOLD
		"passive":
			piece = "inset_wood"
			name_col = MUTED
	Kit.button(b, piece, lay.tokens.size.y * pt_k, null, false, true)   # an off token dims whole (below)
	if state == "off":
		b.modulate = Color(1, 1, 1, 0.45)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", px(2))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var n := _cinzel_label(name, 13, name_col, true)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(n)
	if sub != "":
		var l := _cinzel_label(sub, 13, sub_col, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	if then.is_valid():
		b.pressed.connect(_on_token_pressed.bind(then))
	b.gui_input.connect(_on_token_input.bind(key))
	b.set_meta("key", key)
	b.set_meta("words", words)
	b.set_meta("detail", detail)
	b.set_meta("token", state)
	btn[key] = b
	return b


## A tap on a token: its action, unless the press was a long one (that showed the detail).
func _on_token_pressed(then: Callable) -> void:
	if long_done:
		long_done = false
		return
	then.call()


## Long press on any token, and a tap on a dimmed one: the detail or the reason in the hint.
func _on_token_input(ev: InputEvent, key: String) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		press_key = key
		long_done = false
		get_tree().create_timer(0.45).timeout.connect(_token_long.bind(key))
	else:
		if press_key == key and not long_done and btn.has(key) and is_instance_valid(btn[key]) and btn[key].disabled:
			token_tell(key)
		press_key = ""


func _token_long(key: String) -> void:
	if press_key == key and not long_done:
		long_done = true
		token_tell(key)


## Puts a token's detail (what it does, or why it is off) in the hint line, until the next redraw.
func token_tell(key: String) -> void:
	if not btn.has(key) or title == null or not is_instance_valid(title):
		return
	title.text = str(btn[key].get_meta("detail", ""))
	title.add_theme_color_override("font_color", BONE)


## The bottom button (v2): the turn's action; none while an armed ability waits for a window, a choice or a confirm.
func _bottom_v2() -> Control:
	var p = s.seats[s.turn]
	var k := act_key() if not act.is_empty() and act.by == s.turn else ""
	if s.phase == Rules.FATE:
		if k == "hubris":
			var bar := Rules.hubris_target(s)
			var b := _primary_v2("roll", "Roll with Hubris", _on_roll)
			b.set_meta("words", "Roll with Hubris · Beat %d: about %d%%. Win: +%d. Lose: 0." % [bar, hubris_odds(p.dice, bar, p.lethargic), int(s.cfg.hubris_win_add)])
			return b
		if k == "glance":
			var gp := Rules.glance_pick(s, s.turn)
			var g: String = "One die shows %s's %d." % [seat_name(gp[0]), s.seats[gp[0]].last_roll[gp[1]]] if not gp.is_empty() else ""
			var b2 := _primary_v2("roll", "Roll with Glance", _on_roll)
			b2.set_meta("words", "Roll with Glance · " + g)
			return b2
		if not act.is_empty():
			return _confirm_primary()
		var n: int = p.dice - (1 if p.glance > 0 else 0)
		return _primary_v2("roll", ("Roll to escape" if p.purgatory else "Roll %s" % dice_text(n)) + (" + copied %d" % p.glance if p.glance > 0 else ""), _on_roll)
	if not act.is_empty():
		return _confirm_primary()
	if s.phase == Rules.SWAP:
		return _primary_v2("settle", "Score the roll", _on_settle)
	return _primary_v2("pass", "End turn", _on_pass)


## Feast, Superiority and a Grasp copy of Feast or Slow Drip, armed: the bottom button confirms, as Roll with Hubris does
## ("Feast: 4 to the pot, +90"). null for any other armed ability (it waits for a window or a choice).
func _confirm_primary() -> Button:
	if act.is_empty() or act.by != s.turn:
		return null
	var k := act_key()
	var words := ""
	match k:
		"feast":
			var j := _feast_die(s.turn)
			if j < 0:
				return null
			words = "Feast: %d to the pot, +%d" % [s.seats[s.turn].last_roll[j], int(s.cfg.feast_gain)]
		"superiority":
			var c: int = Rules.cost_now(s, s.turn, "superiority")
			words = "Superiority: free" if c == 0 else "Superiority: -%d" % c
		"drip":
			words = "Slow Drip: +%d" % int(s.cfg.drip_gain)
		_:
			return null
	var b := _primary_v2("confirm", words, _on_confirm)
	b.set_meta("words", words)
	_fit_words(b, 20)
	return b


## Words on the bottom button that may be long: their size steps down to fit the button (never under 13).
func _fit_words(b: Button, pts: float) -> void:
	if lay.has("bottom"):
		_fit_name(b, pts, lay.bottom.size.x * pt_k - 2.0 * Kit.wood("frame_gold", lay.bottom.size.y * pt_k))   # on the wood, between the fleur ends


## The bottom button's look: the kit's gold frame with the shine, gold words in Cinzel Bold 20 (stepped down to fit).
func _primary_v2(key: String, label: String, then: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(20))
	_kit_primary(b, lay.bottom.size.y * pt_k)
	_fit_words(b, 20)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


## The card on the table, in its band (never over the pot, the score, the line or the dice): Strike's or Deal's two
## choices, written for the player who chooses, or Jealous Grasp's copies; in the chooser's seat colour, as wide as
## what is on it. card_hint: the hint while it is up (what happened, not the choice again). null when neither is up.
var card_hint := ""


func _table_card() -> Control:
	card_hint = ""
	if act.is_empty() or view != "turn":
		return null
	var a: Dictionary = act.args
	var k := act_key()
	var who_i := -1
	var head := ""
	var items: Array = []   # [key, name, sub, off, then, words]
	if act.key == "grasp" and not a.has("key") and act.by == s.turn:
		var opts := _grasp_options()
		if opts.size() < 2:
			return null
		who_i = act.by
		head = "Copy"
		for x in opts:
			items.append(["copy_" + x, SHORT.get(x, x), "", false, _on_grasp_key.bind(x), "Copy %s · %s" % [SHORT.get(x, x), _row_out(x)]])
		var c: int = Rules.cost_now(s, s.turn, "grasp")
		card_hint = "Jealous Grasp%s: a copy works as it does for its owner." % ((" costs %d" % c) if c > 0 else "")
	elif ["strike", "deal"].has(k) and a.has("target") and not a.has("choice"):
		who_i = a.target
		head = seat_name(who_i)
		var no_points := Rules.block(s, act.key, act_args({"choice": "points"}))
		var no_die := Rules.block(s, act.key, act_args({"choice": "die"}))
		var loss: int = int(s.cfg.strike_loss) if k == "strike" else int(s.cfg.deal_pay)
		var pn: String = ("Lose %d" if k == "strike" else "Pay %d") % loss
		# each button's second line says what it costs (Ben, 2026-11-29): "You lose 50 points", "Back after Ana's next turn"
		var ps: String = "You lose %d points" % loss if no_points == "" else _short(k, no_points)
		items.append(["choose_points", pn, ps, no_points != "", _on_choice.bind("points"), pn + " · " + ps])
		var n: int = int(s.cfg[k + "_rounds"])
		var ds: String = ("Back after %s's\n%s" % [seat_name(act.by), "next turn" if n == 1 else "next %d turns" % n]) if no_die == "" else "2 dice left"
		items.append(["choose_die", "Lend a die", ds, no_die != "", _on_choice.bind("die"), "Lend a die · " + ds.replace("\n", " ")])
		card_hint = "%s used %s on %s." % [seat_name(act.by), Sins.ability_name(act.key), seat_name(who_i)]
		if lay.get("roomy", false):
			return _choice_card(who_i, head, items)
	else:
		return null
	var col: Color = SEAT_COLORS[who_i]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Kit.fill("inset_wood", Color.WHITE, Vector2(px(10), 0)))
	card.set_meta("piece", "inset_wood")
	card.set_meta("table_card", true)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	card.add_child(row)
	var hl := _cinzel_label(head, 13, col, true)
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hl.clip_text = true
	row.add_child(hl)
	# the head has one fixed width, the widest 8-letter name's at 13 ("MMMMMMMM"), so a name never changes the card
	var head_px: float = _cinzel_w("MMMMMMMM", 13) + 2.0
	_fit_name(hl, 13, head_px)
	hl.custom_minimum_size.x = head_px
	var w_px: float = 2.0 * px(10) + head_px   # the card's width: what is on it
	for it in items:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = it[3]
		var w: float = maxf(cinzel_bold.get_string_size(it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x, garamond.get_string_size(it[2], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x if it[2] != "" else 0.0)
		b.custom_minimum_size = Vector2(ceilf(maxf(w + px(20), px(64))), lay.card.size.y * pt_k)
		w_px += px(8) + b.custom_minimum_size.x
		Kit.button(b, "inset_wood", lay.card.size.y * pt_k, LINE2 if it[3] else col, false, true, Kit.SLIM_STRIP * pt_k)   # a thin rim in the chooser's seat color
		if it[3]:
			b.modulate = Color(1, 1, 1, 0.45)
		var bv := VBoxContainer.new()
		bv.set_anchors_preset(Control.PRESET_FULL_RECT)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", 0)
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bv)
		var nl := _cinzel_label(it[1], 13, Kit.ink("ability"), true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(nl)
		if str(it[2]) != "":
			var l := _garamond_label(it[2], 16, MUTED)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(l)
		b.pressed.connect(it[4])
		b.set_meta("key", it[0])
		b.set_meta("words", it[5])
		btn[it[0]] = b
		row.add_child(b)
	card.set_meta("w_pt", w_px / pt_k)
	return card


## Strike's or Deal's choice on a roomy table (all three supported sizes): the chooser's name where the score was (left of
## the pot), and the two buttons the table's whole width from under the pot to the foot of the band, each with its second
## line (the lend line on two). The score and the line under it are hidden while it is up (_table_v2); the name row, the
## pot and the dice stay. Fixed frames: a name never moves a button (Ben, 2026-11-29).
func _choice_card(who_i: int, head: String, items: Array) -> Control:
	var col: Color = SEAT_COLORS[who_i]
	var tp: Vector2 = lay.table.position
	var top: float = lay.t_score.position.y
	var btn_y: float = lay.t_pot.end.y + 8.0
	var rect := Rect2(tp + Vector2(lay.t_band.position.x, top), Vector2(lay.t_band.size.x, lay.t_band.end.y - top))
	var card := Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.set_meta("table_card", true)
	card.set_meta("choice_rect", rect)
	var hl := _cinzel_label(head, 16, col, true)
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hl.clip_text = true
	_fit_name(hl, 16, lay.t_score.size.x * pt_k)
	_put(card, hl, Rect2(0, 0, lay.t_score.size.x, btn_y - top - 8.0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", px(8))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(card, row, Rect2(0, btn_y - top, rect.size.x, rect.end.y - tp.y - btn_y))
	for idx in items.size():
		var it: Array = items[idx]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = it[3]
		if idx == 0:
			# Pay or Lose: as wide as its words; Lend a die takes the rest (its line names a player)
			var w: float = maxf(cinzel_bold.get_string_size(it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(13)).x, garamond.get_string_size(it[2], HORIZONTAL_ALIGNMENT_LEFT, -1, fpx(16)).x)
			b.custom_minimum_size = Vector2(ceilf(maxf(w + px(12), px(64))), 0)
		else:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		Kit.button(b, "inset_wood", (rect.end.y - tp.y - btn_y) * pt_k, LINE2 if it[3] else col, false, true, Kit.SLIM_STRIP * pt_k)   # a thin rim in the chooser's seat color
		if it[3]:
			b.modulate = Color(1, 1, 1, 0.45)
		var bv := VBoxContainer.new()
		bv.set_anchors_preset(Control.PRESET_FULL_RECT)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", px(2))
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bv)
		var nl := _cinzel_label(it[1], 13, Kit.ink("ability"), true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(nl)
		for ln in str(it[2]).split("\n"):
			var l := _garamond_label(ln, 16, MUTED)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(l)
		b.pressed.connect(it[4])
		b.set_meta("key", it[0])
		b.set_meta("words", it[5])
		btn[it[0]] = b
		row.add_child(b)
	return card


## Is Strike's or Deal's choice card up (it takes the score's and the line's place on a roomy table)?
func _choice_up() -> bool:
	return lay.get("roomy", false) and not act.is_empty() and view == "turn" and ["strike", "deal"].has(act_key()) and act.args.has("target") and not act.args.has("choice")


## Puts the card in the table's band, as wide as what is on it (at most the band), centred.
func _place_card(ui: Control, card: Control) -> void:
	var band: Rect2 = lay.card
	var w: float = minf(float(card.get_meta("w_pt")), band.size.x)
	_put(ui, card, Rect2(band.position + Vector2((band.size.x - w) / 2.0, 0), Vector2(w, band.size.y)))


## The one phrase for how long a lent die stays: "for your next 2 turns", "for their next turn" (the cards' words).
func loan_words(n: int, whose := "your") -> String:
	return "for %s next turn" % whose if n == 1 else "for %s next %d turns" % [whose, n]


## Layout points to viewport units on the turn screen (the tests measure with it).
func pt(n: float) -> float:
	return n * pt_k



## The pot: a round dish (fill and rim), drawn.
class _Bowl extends Control:
	var fill := Color.BLACK
	var rim := Color.WHITE
	var width := 1.0
	func _draw() -> void:
		var r: float = minf(size.x, size.y) / 2.0
		draw_circle(size / 2.0, r, fill, true, -1.0, true)
		draw_arc(size / 2.0, r - width / 2.0, 0.0, TAU, 48, rim, width, true)


## Outlined or filled shapes drawn under a node, by kind (the tests and the captures count them): die, plate, box (every
## other rounded rectangle or painted kit piece: tokens, buttons, strips, the table, cards), dashed (a die waiting), circle (the pot), arch (a
## window's drawn outline). rounded_rects: die + plate + box + dashed.
func shape_counts(root: Node) -> Dictionary:
	var out := {"die": 0, "plate": 0, "box": 0, "dashed": 0, "circle": 0, "arch": 0}
	for c in root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree():
			continue
		if c is _Dashed:
			out.dashed += 1
			continue
		if c is _Bowl or c is _Mark:
			out.circle += 1
			continue
		if c is _Arch:
			if c.outline_only and c.width > 0.0 and c.edge.a > 0.0:
				out.arch += 1
			continue
		if c.has_meta("surface_art"):
			out.box += 1   # the table's drawn felt and rim: still the one rounded rectangle the table is (docs/layout-v2.md)
			continue
		var sb = null
		if c is Button:
			sb = c.get_theme_stylebox("disabled" if c.disabled else "normal")
		elif c is Panel or c is PanelContainer:
			sb = c.get_theme_stylebox("panel")
		if sb is Kit.Piece:
			# a painted piece is the one box it takes the place of (docs/layout-v2.md)
			if c.has_meta("leader"):
				out.plate += 1
			else:
				out.box += 1
		elif sb is StyleBoxFlat and sb.corner_radius_top_left > 0 and (sb.bg_color.a > 0.01 or (sb.border_width_left > 0 and sb.border_color.a > 0.01)):
			if c.has_meta("face"):
				out.die += 1
			elif c.has_meta("leader"):
				out.plate += 1
			else:
				out.box += 1
	out.rounded_rects = out.die + out.plate + out.box + out.dashed
	return out


# ---- layout v2, Phase B: every other page (docs/layout-v2.md): the pass page, the win screen, the Sin card, setup,
# the Sin pick, the log, the confirm, the Menu, Test notes, the title and the secret pick. Each is built again at
# every redraw, in layout points, in one column at most 430 wide; buttons 52 tall (44 for small ones).

var news: Array = []            # a seat: what happened to them since their last turn (the pass page shows the last 3)
var copy_words := "Copy log"    # the log card's copy button
var confirm_words := ["", "", ""]   # the confirm card: title, words, the go-on button
var sin_show: Array = []        # the Sin card: title, sin, words


## A line for this seat's pass page.
func _news(i: int, line: String) -> void:
	if i >= 0 and i < news.size():
		news[i].append(line)
		if news[i].size() > 6:
			news[i].pop_front()


## Frees a card's content (its background and the title's moving parts stay).
func _pb_clear(card: Control) -> void:
	for c in card.get_children():
		if c.has_meta("bleed") or c.has_meta("keep"):
			continue
		card.remove_child(c)
		c.queue_free()


## The page's column: at most 430 wide, centred, from y (points) to 8 above the safe area's bottom.
func _pb_col(parent: Control, y := 6.0, gap := 12.0) -> VBoxContainer:
	var cw: float = minf(lay.w - 32.0, CONTROLS_MAX)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(gap))
	_put(parent, v, Rect2((lay.w - cw) / 2.0, y, cw, lay.h - y - 8.0))
	return v


func _pb_width() -> float:
	return minf(lay.w - 32.0, CONTROLS_MAX)


func _pb_spacer(v: Control) -> void:
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)


const PB_LINE := 22.0   # a sentence's line on a page, points (Garamond 16), as the pages' own sums take it


## A title (Cinzel Bold) or a sentence (Garamond 16, wrapped).
## At 20 points or more it is a heading (Stage 7c): a page's or a card's title in gold leaf, or, given a color (a
## player's name), engraved in that color. Under 20 it is a label or a name in the color given, flat.
func _pb_title(words: String, col := BONE, pt := 20.0) -> Label:
	var l := _cinzel_label(words, pt, col, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if pt >= 20.0:
		Kit.gilt(l, not col.is_equal_approx(BONE))
	return l


func _pb_text(words: String, col := BONE) -> Label:
	var l := _garamond_label(words, 16, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## A button, on a kit piece (ui/kit.gd): main (the gold frame with the shine: the one thing to press), outline (the
## pewter pill), chosen (a picked option: the pewter pill, lit), danger (the red pill). Off: the piece at 45%. Cinzel Bold 16.
func _pb_button(key: String, label: String, then: Callable, kind := "outline", h := 52.0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label
	b.custom_minimum_size = Vector2(0, h * pt_k)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", cinzel_bold)
	b.add_theme_font_size_override("font_size", fpx(16))
	match kind:
		"main":
			_kit_primary(b, h * pt_k)
		"chosen":
			Kit.button(b, "pill_pewter", h * pt_k, null, true)
			_kit_ink(b, BONE)
		"danger":
			Kit.button(b, "pill_danger", h * pt_k)
			_kit_ink(b, BONE)
		_:
			Kit.button(b, "pill_pewter", h * pt_k)
			_kit_ink(b, BONE)
	b.set_meta("kind", kind)
	b.pressed.connect(then)
	b.set_meta("key", key)
	btn[key] = b
	return b


func _pb_row(items: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", px(8))
	for c in items:
		r.add_child(c)
	return r


## A card in the middle of a dimmed screen (the Menu, the confirm, Test notes): returns its column.
func _pb_compact(parent: Control) -> VBoxContainer:
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(parent, holder, Rect2(0, 0, lay.w, lay.h))
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(lay.w - 72.0, 360.0) * pt_k, 0)
	v.add_theme_constant_override("separation", px(10))
	pc.add_child(v)
	return v


## The window art of a seat or a Sin, in its arch, not a button.
func _pb_art(sin: String, w: float) -> Control:
	var a := _Arch.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if real_art and sin != "":
		a.tex = load("res://assets/art/runtime/sins/%s_window.png" % sin)
	else:
		a.fill = Color("2b2230")
	a.custom_minimum_size = Vector2(w, w / WINDOW_RATIO) * pt_k
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(a)
	return c


## The pass-the-phone page (Phase B): Menu; "Pass the phone to", the player's window, name and a line about them; what
## happened to them since their last turn (up to 3 lines); the one button, whole at every size.
func _page_pass(seat: int, sub: String, key: String, label: String, then: Callable, lines: Array = []) -> void:
	pt_on = true
	lay = _frames()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	help_btn = _pb_button("menu", "Menu", _on_menu, "outline", 44)
	help_btn.add_theme_font_size_override("font_size", fpx(13))
	menu_btn = help_btn
	_put(root, help_btn, Rect2(lay.w - 16.0 - 72.0, 6, 72, 44))
	var v := _pb_col(root, 58.0)
	title = _pb_text("Pass the phone to", MUTED)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var fixed: float = 22.0 + 46.0 + 22.0 * 2.0 + 22.0 * lines.size() + 52.0 + 12.0 * (5 + lines.size())
	var art_h: float = clampf(lay.h - 66.0 - fixed - 20.0, 80.0, 300.0)
	var art_w: float = minf(art_h * WINDOW_RATIO, _pb_width())
	var art := _pb_art(s.seats[seat].sin, art_w)
	art.set_meta("subject", true)
	v.add_child(art)
	_page_bg(root, Rect2((lay.w - art_w) / 2.0, 58.0 + PB_LINE + 12.0, art_w, art_w / WINDOW_RATIO))   # the candlelight, on the window
	var nm := _cinzel_label(seat_name(seat), 40, SEAT_COLORS[seat], true)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.gilt(nm, true)   # the player's name, engraved in their seat color
	_fit_name(nm, 40, _pb_width() * pt_k)
	v.add_child(nm)
	pass_name = nm
	text = _pb_text(sub, MUTED)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)
	for ln in lines:
		var l := _pb_text(ln)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.set_meta("news", true)
		v.add_child(l)
	_pb_spacer(v)
	buttons = _pb_button(key, label, then, "main")
	_fit_name(buttons, 16, _pb_width() * pt_k - 2.0 * Kit.wood("frame_gold", 52.0 * pt_k))   # "I'm <name>" on the wood, between the fleur ends
	v.add_child(buttons)
	pt_on = false


## The win screen (Phase B, on the pass page's layout): the winner's window large, who won, the rule in one line, the
## standings (each score once), then Restart match and the three ways out.
func _page_win() -> void:
	pt_on = true
	lay = _frames()
	var w: int = s.winner
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	var v := _pb_col(root, 6.0)
	var n: int = s.seats.size()
	var fixed: float = 46.0 + 44.0 + 22.0 * n + 52.0 * 2.0 + 12.0 * (6 + n)
	var art_h: float = clampf(lay.h - 14.0 - fixed - 20.0, 80.0, 300.0)
	var art_w: float = minf(art_h * WINDOW_RATIO, _pb_width())
	var art := _pb_art(s.seats[w].sin, art_w)
	art.set_meta("subject", true)
	v.add_child(art)
	_page_bg(root, Rect2((lay.w - art_w) / 2.0, 6.0, art_w, art_w / WINDOW_RATIO))   # the candlelight, on the winner's window
	title = _cinzel_label("%s wins" % seat_name(w), 40, Kit.ink("title"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.gilt(title)   # the win title: gold leaf (Ben, 2026-12-06); the winner's window and the standings carry the seat color
	_fit_name(title, 40, _pb_width() * pt_k)
	v.add_child(title)
	var rule := _pb_text("The highest score of %d or more wins.%s" % [int(s.cfg.win), " A tie goes to the later player." if s.tie else ""], MUTED)
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(rule)
	var order: Array = range(n)
	order.sort_custom(func(a, b): return s.seats[a].points > s.seats[b].points or (s.seats[a].points == s.seats[b].points and a == w))
	for i in order:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", px(8))
		var nl := _cinzel_label("%s · %s" % [seat_name(i).to_upper(), sin_name(i).to_upper()], 16, SEAT_COLORS[i], true)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		var pl := _cinzel_label(str(s.seats[i].points), 16, Kit.ink("plate"), true)
		_fit_name(nl, 16, _pb_width() * pt_k - px(8) - _cinzel_w(pl.text, 16))
		row.add_child(nl)
		row.add_child(pl)
		v.add_child(row)
		panels[i] = {"node": row, "points": pl}
	_pb_spacer(v)
	v.add_child(_pb_row([_pb_button("log_win", "Match log", _on_log), _pb_button("end_sins", "Sins", to_sin_selection), _pb_button("end_menu", "Menu", to_main_menu)]))
	buttons = _pb_button("end_restart", "Restart match", restart_match, "main")
	v.add_child(buttons)
	pt_on = false


## Entangling Allure's secret pick (Phase B): who picks, the one instruction, their dice to tap, the other's dice, what is
## at stake, Lock in.
func _page_secret(t: int, a: Dictionary, by: int, two: bool) -> void:
	pt_on = true
	lay = _frames()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_root.add_child(root)
	page = root
	var v := _pb_col(root, 6.0)
	v.add_child(_cinzel_label("ENTANGLING ALLURE", 13, Kit.ink("label"), true))
	title = _pb_title(seat_name(t), SEAT_COLORS[t])
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_fit_name(title, 20, _pb_width() * pt_k)
	v.add_child(title)
	text = _pb_text("Pick 1 of your dice in secret.")
	v.add_child(text)
	var roll: Array = s.seats[t].last_roll
	var sel: int = act.get("sel", -1)
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", px(4))
	row.add_theme_constant_override("v_separation", px(6))
	for j in roll.size():
		# each die sits in a 64 x 82 slot: the die, room for a frame 4 points outside it, and a tag line under it, so a
		# choice moves nothing. The chosen die gets the frame (clear of the die by a dark gap, so it shows on a bone die
		# and an outlined one alike) and PICKED under it; the others dim. Shape, words and brightness: not colour alone.
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(64, 82) * pt_k
		for st in ["normal", "hover", "pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var d := _die(roll[j], int(56 * pt_k))
		d.position = Vector2(4, 4) * pt_k
		b.add_child(d)
		var tag := _cinzel_label("PICKED" if j == sel else "", 13, BONE, true)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.position = Vector2(-8, 66) * pt_k
		tag.size = Vector2(80, 16) * pt_k
		b.add_child(tag)
		if j == sel:
			var frame := Panel.new()
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# the kit's rim alone, in bone (Ben, 2026-12-06: "Keep, fix PICKED (Rec.)"): a point outside the slot's 64, so
			# its 3 points of metal end 2 points clear of the die
			Kit.panel(frame, "rim_tint", Vector2.ZERO, null, 1.0, BONE, Kit.SLIM_STRIP * pt_k)
			frame.position = Vector2(-1, -1) * pt_k
			frame.size = Vector2(66, 66) * pt_k
			frame.set_meta("picked_frame", true)
			b.add_child(frame)
			b.set_meta("picked", true)
		elif sel >= 0:
			d.modulate.a = 0.45
		b.pressed.connect(_on_select.bind(j))
		b.set_meta("key", "d%d_%d" % [t, j])
		btn["d%d_%d" % [t, j]] = b
		row.add_child(b)
	row.set_meta("subject", true)
	v.add_child(row)
	# the candlelight, on the dice to pick from: under the page's three lines of words (13, 20 and a sentence)
	var rows: int = int(ceil(roll.size() / floor((_pb_width() + 4.0) / 68.0)))
	_page_bg(root, Rect2((lay.w - _pb_width()) / 2.0, 6.0 + 16.0 + 26.0 + PB_LINE + 3.0 * 12.0, _pb_width(), 82.0 * rows + 6.0 * (rows - 1)))
	var o: int = a.a if t == a.b else a.b
	var ol := _cinzel_label("%s's dice" % seat_name(o), 13, SEAT_COLORS[o], true)
	ol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ol)
	var orow := HBoxContainer.new()
	orow.alignment = BoxContainer.ALIGNMENT_CENTER
	orow.add_theme_constant_override("separation", px(4))
	for f in s.seats[o].last_roll:
		orow.add_child(_die(f, int(24 * pt_k)))
	orow.set_meta("other_roll", o)
	v.add_child(orow)
	var stake_words := "Match and %s keeps one of these dice. No match and you two swap them." % sin_name(by)
	if t == by:
		stake_words = "Match and you keep their die. No match and you two swap them."
	elif o == by:
		stake_words = "Match and %s keeps your die. No match and you two swap them." % sin_name(by)
	var stakes := _pb_text(stake_words)
	stakes.set_meta("stakes", true)
	v.add_child(stakes)
	var next_words := "Keep the screen hidden."
	if not a.has("pick_a"):
		next_words += " %s picks next." % seat_name(a.b)
	v.add_child(_pb_text(next_words, MUTED))
	_pb_spacer(v)
	if two and t == by:
		v.add_child(_pb_button("back", "Cancel", _on_back))
	var lock := _pb_button("lock", "Lock in the %d" % roll[sel] if sel >= 0 else "Pick a die", _on_lock, "main" if sel >= 0 else "outline")
	lock.disabled = sel < 0
	buttons = lock
	v.add_child(lock)
	pt_on = false


## The main menu, over the room: each piece at its rect of the room's slot table (Room.layout, the ui_* slots: points of
## a 393-wide screen from the screen's top-left). No piece has a box: the room is the picture, and it draws the
## lettering itself (the title, "PLAY", the links' words with their rule and ornament: painted pieces in its slots).
## - Play: a tap area over the dice and the word (a Button under the key play that draws nothing).
## - The links: each a tap area that draws nothing, over its piece in the room. A link that is off (Last match with no
##   last match) is told to the room, which dims its piece and leaves out its rule and ornament.
## - The version beneath, above the home bar: live text.
## Nothing moves between states: every tap area has the same rect with or without a last match.
## Test notes is a switch of the build, never changed while the app runs: on, three links across the row; off (the
## released game), HOW TO PLAY and LAST MATCH centered as a pair (Room.layout's notes; Ben, 2026-11-30).
func _fill_main() -> void:
	# what was held is gone with the old tap areas: every press is let go
	press_slot = ""
	room.press_clear()
	var was_k := pt_k
	pt_k = (size.x + safe_l + safe_r) / Room.W   # this fill is in the room's points
	var tbl: Dictionary = Room.layout(safe_t / pt_k, safe_b / pt_k, (size.y + safe_t + safe_b) / pt_k, test_notes)
	var o: Vector2 = Vector2(safe_l, safe_t) / pt_k   # this screen sits inside the safe area
	var at := func(name: String) -> Rect2:
		var r: Rect2 = Room.slot_of(tbl, name).rect
		return Rect2(r.position - o, r.size)
	menu_col = Control.new()
	menu_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(main_menu, menu_col, Rect2(0, 0, size.x / pt_k, size.y / pt_k))
	# Play: the tap area over the dice and the word (the room draws both); a Button under the key "play", so a tap is a tap
	var play := _pb_button("play", "", _on_play)
	_flat(play)
	play.set_meta("words", "PLAY")
	_put(menu_col, play, at.call("ui_play"))
	_press_wire(play, "ui_play")
	# the links, in the table's order
	var links: Array = [["main_rules", "HOW TO PLAY", _on_main_rules, true], ["last_log", "LAST MATCH", _on_last_log, last_log != null],
		["notes", "TEST NOTES", _on_notes, true]]
	for i in links.size():
		var it: Array = links[i]
		if it[0] == "notes" and not test_notes:
			continue
		var b := _pb_button(it[0], "", it[2])
		_flat(b)
		b.disabled = not it[3]
		b.set_meta("words", it[1])
		_put(menu_col, b, at.call(Room.LINKS[i]))
		_press_wire(b, Room.LINKS[i])
		room.set_link(Room.LABELS[i], it[3])
	menu_log_btn = btn["last_log"]
	menu_version = _garamond_label("Version %s%s" % [Version.VERSION, (" (%s)" % Version.BUILD) if Version.BUILD != "" else ""], VERSION_PT, VERSION_INK)
	menu_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_version.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	menu_version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(menu_col, menu_version, at.call("ui_version"))
	pt_k = was_k
	_menu_look()


## A button with no box in any state (the main menu's: its words, or nothing, over the room).
func _flat(b: Button) -> void:
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	if b.has_meta("piece"):
		b.remove_meta("piece")


## Setup (Sin selection) and How to play: the players and Deal or Pick first; the rules on demand.
func _fill_howto() -> void:
	# setup only (Ben, 2026-11-29): the players, the start buttons, the names, How to play and the ways out; the rules are
	# their own page (_fill_rules), so nothing here scrolls
	var v := _pb_col(howto)
	v.add_child(_pb_title("New match"))
	v.add_child(_pb_text(SETUP_LINE, MUTED))
	# the players, the start buttons and the names are one block, the page's subject: the candlelight sits on it
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", px(12))
	block.set_meta("subject", true)
	count_row = HBoxContainer.new()
	count_row.add_theme_constant_override("separation", px(8))
	var pl := _cinzel_label("PLAYERS", 13, Kit.ink("label"), true)
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pl.custom_minimum_size = Vector2(72 * pt_k, 0)
	count_row.add_child(pl)
	for n in SEAT_CHOICES:
		count_row.add_child(_pb_button("seats%d" % n, str(n), _on_seats.bind(n), "chosen" if n == seats else "outline"))
	block.add_child(count_row)
	deal_btn = _pb_button("deal", "Deal them out", _on_deal)
	pick_btn = _pb_button("pick", "Pick Sins", _on_pick_sins, "main")
	start_row = _pb_row([deal_btn, pick_btn])
	block.add_child(start_row)
	block.add_child(_name_fields())
	v.add_child(block)
	_pb_spacer(v)
	v.add_child(_pb_button("setup_rules", "How to play", _on_help.bind("setup")))
	sins_menu_btn = _pb_button("sins_menu", "Main menu", _ask_main_from_sins)
	var side: Array = [sins_menu_btn]
	if last_log != null:
		sins_log_btn = _pb_button("last_log", "Last match", _on_last_log)
		side.append(sins_log_btn)
	side_row = _pb_row(side)
	v.add_child(side_row)
	# the candlelight (Ben, 2026-12-06: "Yes, both (Rec.)"), on the block: under the title and its sentence, whose
	# heights are worked out from their own fonts and words
	var head: Label = v.get_child(0)
	var line: Label = v.get_child(1)
	var line_h: float = line.get_theme_font("font").get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, _pb_width() * pt_k, line.get_theme_font_size("font_size")).y
	var top: float = 6.0 + (head.get_theme_font("font").get_height(head.get_theme_font_size("font_size")) + line_h) / pt_k + 2.0 * 12.0
	_page_bg(howto, Rect2((lay.w - _pb_width()) / 2.0, top, _pb_width(), 52.0 * 2.0 + _names_h() + 2.0 * 12.0))


const SETUP_LINE := "Choose how many play, then deal the Sins out or let each player pick one."
const RULES_DICE := {1: [4, 5, 6], 2: [1, 2, 3], 3: [4, -1]}   # the rules about dice, and the dice drawn beside them


## How to play (Ben, 2026-11-29): one rule a card, the 8 of HOWTO in order, words unchanged; tapped or swiped through,
## Back and Next under it, "3 / 8", and Done. The rules about dice have the dice drawn (in code) above the words.
func _fill_rules() -> void:
	var v := _pb_col(rules_page)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", px(8))
	var t := _pb_title("How to play")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var count := _cinzel_label("%d / %d" % [rules_i + 1, HOWTO.size()], 16, MUTED, true)
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rules_count = count
	head.add_child(count)
	v.add_child(head)
	var card := PanelContainer.new()
	Kit.panel(card, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(_on_rules_card_input)
	card.set_meta("rules_card", rules_i)
	rules_card = card
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", px(20))
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(col)
	if RULES_DICE.has(rules_i):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", px(12))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for f in RULES_DICE[rules_i]:
			var cell := VBoxContainer.new()
			cell.add_theme_constant_override("separation", px(6))
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var d := _die(f, px(48))
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if rules_i == 2:
				_ring(d, DANGER, px(2))
			cell.add_child(d)
			if rules_i == 1:
				var sc := _cinzel_label(str(Rules.face_score(s.cfg, f)), 16, BONE, true)
				sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				cell.add_child(sc)
			row.add_child(cell)
		row.set_meta("rules_dice", RULES_DICE[rules_i])
		col.add_child(row)
	var words := _garamond_label(HOWTO[rules_i], 20, BONE)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rules_words = words
	col.add_child(words)
	v.add_child(card)
	var back := _pb_button("rules_back", "Back", _on_rules_step.bind(-1))
	back.disabled = rules_i == 0
	var next := _pb_button("rules_next", "Next", _on_rules_step.bind(1))
	next.disabled = rules_i == HOWTO.size() - 1
	v.add_child(_pb_row([back, next]))
	v.add_child(_pb_button("rules_done", "Done", _on_rules_done, "main"))
	card.set_meta("subject", true)
	var top: float = 6.0 + 26.0 + 12.0   # the candlelight, on the rule's card: under the title, over the two rows of buttons
	_page_bg(rules_page, Rect2((lay.w - _pb_width()) / 2.0, top, _pb_width(), lay.h - 8.0 - 2.0 * (52.0 + 12.0) - top))


## Setup: a name field for each seat, two to a row, empty by default ("Player n" shows in it, greyed), up to NAME_MAX
## characters, Cinzel Bold. A name is kept as it is typed; nothing is redrawn, so the keyboard stays up.
const NAME_H := 44.0
const NAME_GAP := 8.0


func _names_h() -> float:
	var rows: int = int(ceil(seats / 2.0))
	return rows * NAME_H + (rows - 1) * NAME_GAP


var name_fields := {}   # seat -> its name field on setup


func _name_fields() -> GridContainer:
	name_fields = {}
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", px(NAME_GAP))
	g.add_theme_constant_override("v_separation", px(NAME_GAP))
	for i in seats:
		var e := LineEdit.new()
		e.max_length = NAME_MAX
		e.text = str(player_names[i])
		e.placeholder_text = "Player %d" % (i + 1)
		e.custom_minimum_size = Vector2(0, NAME_H * pt_k)
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.add_theme_font_override("font", cinzel_bold)
		e.add_theme_font_size_override("font_size", fpx(16))
		e.add_theme_color_override("font_color", BONE)
		e.add_theme_color_override("font_placeholder_color", MUTED)
		e.add_theme_color_override("caret_color", GOLD)
		var pad := Vector2(Kit.wood("pill_pewter", NAME_H * pt_k) + px(4), 0)
		for st in ["normal", "read_only"]:
			e.add_theme_stylebox_override(st, Kit.style("pill_pewter", Color.WHITE, pad))
		e.add_theme_stylebox_override("focus", Kit.style("rim_tint", BONE, pad))   # drawn over the pill while it is typed in: its rim in bone
		e.set_meta("piece", "pill_pewter")
		e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
		e.select_all_on_focus = true
		e.text_changed.connect(_on_name.bind(i))
		e.text_submitted.connect(func(_t): e.release_focus())
		e.set_meta("key", "name%d" % i)
		name_fields[i] = e   # not in btn: btn holds buttons only
		g.add_child(e)
	return g


func _on_name(t: String, i: int) -> void:
	while player_names.size() <= i:
		player_names.append("")
	player_names[i] = t.left(NAME_MAX)
	_log_header(picked)   # the header names the players as they are now


var rules_card: Control
var rules_words: Label
var rules_count: Label


## The Sin pick (picker v2, Ben approved the mockup 2026-12-03): one Sin at a time, large, in the candlelit room (a
## second Room, its lettering and dice hidden); a swipe or the arrows move between the seven, the dots say where. On
## screen: whose pick, Back, the Sin's name, each power's name and one short line (pick_short, its numbers from the
## config), Rules, and Take on the painted frame. A taken Sin is dimmed with TAKEN BY Pn on it and Take is off. A tap on
## the window or Rules opens the full rules (sin_card_words) on the painted panel. Every Sin's window is a living
## portrait (ui/sin_live.gd, 0.33.0); only the one in view moves, the others show their idle frame 0.
const PICK_VEIL := 0.30     # the room behind, darkened by this much
const PICK_SCRIM := 0.80    # ... and under the words, to this
const PICK_SLIDE_S := 0.30  # a swipe or an arrow: the slide to the next Sin
const PICK_SWIPE := 0.15    # a drag past this share of a page goes on to the next Sin
const FRAME_FILE := "res://assets/art/ui/picker/take_frame.png"   # Take, Back and Close: the Take frame (take 2), ends kept
const PANEL_FILE := "res://assets/art/ui/picker/rules_panel.png"  # the rules sheet: dark wood, gold rim and corners
const PANEL_MARGIN := 112   # the panel picture's corners and rim, pixels: kept at their size, the rest stretches
const ART_PT := 64.0 / 219.0   # points per pixel of the frame and the panel: the Take frame's scale (64 pt tall)
var pick_room: Control
var pick_x := 0.0           # the carousel's place, in Sins (0 to 6); between two while it slides
var pick_strip: Control
var pick_pages: Array = []  # the seven pages; only the one in view is shown, its neighbours too while it moves
var pick_page_w := 0.0      # a page's width, pixels
var pick_drag_at := -1.0    # the pointer's x when it went down on the carousel (-1: up)
var pick_drag_from := 0.0
var pick_moved := false
var pick_rules := false     # the full rules are up
var pick_tween: Tween
var pick_texts := {}        # the evidence tool and the tests: a text's name -> its Control
var pick_arrows: Array = []


## A power's short line on the Sin pick, its numbers read from cfg (so a tuning change is shown), in the cards' word
## "player". At most 8 words each, as approved (build/art_pass/review/picker_v2/power_lines.md); the full words are on
## the rules sheet.
static func pick_short(key: String, cfg: Dictionary) -> String:
	match key:
		"spark":
			var faces: Array = []
			for f in range(int(cfg.spark_min), 7):
				faces.append(str(f))
			var said: String = faces[0] if faces.size() == 1 else ", ".join(faces.slice(0, -1)) + " or " + faces[-1]
			return "Force a player's %s to reroll." % said
		"strike":
			return "Player chooses: lose %d or lend a die." % int(cfg.strike_loss)
		"vig":
			return "Earn %d from each die a player buys." % int(cfg.vig)
		"deal":
			return "Player chooses: pay %d or lend a die." % int(cfg.deal_pay)
		"whisper":
			return "Swap your lowest die for a player's highest."
		"allure":
			return "Two players pick secretly; you keep a match."
		"glance":
			return "Before you roll, copy a player's highest die."
		"grasp":
			return "Copy a player's Spark, Whisper, Feast or Drip."
		"hubris":
			return "Beat the roll before yours: +%d. Miss: 0." % int(cfg.hubris_win_add)
		"superiority":
			return "The first player to target you loses %d." % int(cfg.superiority_loss)
		"feast":
			return "Lose your lowest scoring die, gain %d." % int(cfg.feast_gain)
		"bite":
			return "Steal %d from a player." % int(cfg.bite_steal)
		"drip":
			return "Rolls under %d gain %d more." % [int(cfg.drip_under), int(cfg.drip_gain)]
		"aura":
			return "A player's die rolls twice, keeps the lower."
	push_error("pick_short: no short line for %s" % key)   # loud: a new ability needs its line
	return ""


## A fill that reaches the screen's edges on purpose (under the safe zones too), at r (points), redrawn with the
## picker: in a holder of no size, as the card keeps its own children marked bleed from one redraw to the next.
func _pick_bleed(n: Control, r: Rect2) -> void:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, holder, Rect2())
	n.set_meta("bleed", true)
	_put(holder, n, r)


## The picker's room without the menu's lettering and dice (the room sets them again as it draws: hidden after each).
func _pick_room_bare() -> void:
	for nm in pick_room.nodes:
		if nm.begins_with("ui_") or nm.begins_with("dice_"):
			pick_room.nodes[nm].visible = false
	for nm in pick_room.letters:
		if pick_room.letters[nm].rule != null:
			pick_room.letters[nm].rule.visible = false


## The Sin in view: the one chosen, else the first free one.
func _pick_i() -> int:
	if pick_sel == "" or not Config.SINS.has(pick_sel):
		for sn in Config.SINS:
			if not picks.has(sn):
				pick_sel = sn
				break
	return maxi(0, Config.SINS.find(pick_sel))


## A label in the Take frame's lettering (Cinzel Bold 18, gold; muted when off), centered in its rect.
func _frame_label(words: String, on := true) -> Label:
	var l := _cinzel_label(words, 18, GOLD if on else MUTED, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A button on a kit piece at r (points): the piece (the gold frame, or the pewter pill for Back and Close: Ben,
## 2026-12-06, "Pewter (Rec.)"; only Take stays gold), its label and a flat button over both. Off: the piece dimmed, the
## label muted.
func _frame_button(parent: Control, key: String, words: String, then: Callable, r: Rect2, on := true, piece := "frame_gold") -> Button:
	var fr := Panel.new()
	Kit.panel(fr, piece)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not on:
		fr.modulate = Color(0.5, 0.5, 0.5)
	_put(parent, fr, r)
	if on and piece == "frame_gold":
		_kit_shine(fr)   # Take: this page's one control to press
	var l := _frame_label(words, on)
	if on and piece != "frame_gold":
		l.add_theme_color_override("font_color", BONE)   # pewter: bone words (gold is Take's alone)
	_put(parent, l, r)
	var b := _pb_button(key, "", then)
	_flat(b)
	b.disabled = not on
	b.set_meta("label", l)
	b.set_meta("frame", fr)
	if on:
		# held: the piece 15% darker, as every kit button
		b.button_down.connect(func(): fr.modulate = Color(Kit.PRESSED, Kit.PRESSED, Kit.PRESSED))
		b.button_up.connect(func(): fr.modulate = Color.WHITE)
	_put(parent, b, r)
	return b


func _fill_pick() -> void:
	pick_texts = {}
	var W: float = lay.w
	var H: float = lay.h
	var i := _pick_i()
	pick_x = float(i)
	var sin: String = Config.SINS[i]
	var by: int = picks.find(sin)
	var top := 6.0
	var take_h := 64.0
	var take_y: float = H - 8.0 - take_h
	var rules_y: float = take_y - 6.0 - 44.0
	var text_h := 44.0 + 8.0 + 46.0 + 12.0 + 46.0
	var text_y: float = rules_y - 6.0 - text_h
	var pips_y: float = text_y - 8.0 - 10.0
	var strip_top: float = top + 44.0 + 8.0
	var avail: float = pips_y - 8.0 - strip_top
	var pw: float = minf(W - 24.0, avail * WINDOW_RATIO)
	var ph: float = pw / WINDOW_RATIO
	var por_y: float = strip_top + (avail - ph) / 2.0
	var full := Rect2(0, -safe_t / pt_k, W, H + (safe_t + safe_b) / pt_k)
	# the room darker, and darker still under the words
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, PICK_VEIL)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pick_bleed(veil, full)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, PICK_SCRIM))
	g.add_point(0.45, Color(0, 0, 0, PICK_SCRIM))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 256
	var scrim := TextureRect.new()
	scrim.texture = gt
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sc_top: float = por_y + ph - 150.0
	_pick_bleed(scrim, Rect2(0, sc_top, W, H - sc_top + safe_b / pt_k))
	# the carousel: seven pages side by side, a screen wide each, slid by pick_x
	var clip := Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_STOP
	_put(pick_card, clip, Rect2(0, strip_top, W, text_y + text_h - strip_top))
	clip.gui_input.connect(_on_pick_input)
	pick_strip = Control.new()
	pick_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(pick_strip)
	pick_page_w = W * pt_k
	pick_pages = []
	for k in Config.SINS.size():
		var sn: String = Config.SINS[k]
		var page := Control.new()
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(pick_strip, page, Rect2(W * k, 0, W, text_y + text_h - strip_top))
		pick_pages.append(page)
		var art := _Arch.new()
		art.tex = load("res://assets/art/runtime/sins/%s_window.png" % sn)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(page, art, Rect2((W - pw) / 2.0, por_y - strip_top, pw, ph))
		art.live_sin = sn
		art.live_hold = not animate or reduce_motion
		art.live = true
		var tk: int = picks.find(sn)
		if tk >= 0:
			art.modulate = Color(0.36, 0.34, 0.34)
			var plate := PanelContainer.new()
			plate.add_theme_stylebox_override("panel", Kit.fill("inset_wood", Color.WHITE, Vector2(px(16), px(8))))   # the kit: plain wood, not a button
			plate.set_meta("piece", "inset_wood")
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tl := _cinzel_label("TAKEN BY %s" % seat_tag(tk), 18, BONE, true)
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			plate.add_child(tl)
			_put(page, plate, Rect2((W - 220.0) / 2.0, por_y - strip_top + ph * 0.62, 220.0, 48.0))
			if k == i:
				pick_texts["taken plate (Cinzel Bold 18)"] = tl
		var y: float = text_y - strip_top
		var nm := _cinzel_label(sn.to_upper(), 30, Kit.ink("title"), true)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Kit.gilt(nm)   # the Sin's name, the page's heading: gold leaf
		_put(page, nm, Rect2(60, y, W - 120, 44))
		if k == i:
			pick_texts["Sin name (Cinzel Bold 30)"] = nm
		y += 44.0 + 8.0
		for t in ["t1", "t2"]:
			var ab: Dictionary = Sins.INFO[sn][t]
			var an := _cinzel_label(ab.name, 16, Kit.ink("ability"), true)
			an.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_put(page, an, Rect2(16, y, W - 32, 20))
			var al := _garamond_label(pick_short(ab.key, s.cfg), 16, BONE)
			al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			al.set_meta("short", ab.key)
			_put(page, al, Rect2(16, y + 24, W - 32, 22))
			if k == i:
				pick_texts["power name %s (Cinzel Bold 16)" % t] = an
				pick_texts["power line %s (Garamond 16)" % t] = al
			y += 46.0 + 12.0
	_pick_set_x(pick_x)
	SinLive.focus(sin if animate and not reduce_motion else "")   # only the Sin in view has its frames in memory
	# the arrows, beside the name
	pick_arrows = []
	for d in [-1, 1]:
		var to: int = i + d
		var ab := _pb_button("pick_prev" if d < 0 else "pick_next", "", _pick_go.bind(to))
		_flat(ab)
		var ch := _Chev.new()
		ch.dir = d
		ch.col = GOLD
		ch.w = px(2.5)
		ch.set_anchors_preset(Control.PRESET_FULL_RECT)
		ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ab.add_child(ch)
		pick_arrows.append(ab)
		ab.visible = to >= 0 and to < Config.SINS.size()
		_put(pick_card, ab, Rect2(12.0 if d < 0 else W - 12.0 - 44.0, text_y, 44, 44))
	# where in the seven: a dot each, a taken one hollow
	var pips := _PickPips.new()
	pips.cur = i
	pips.taken = []
	for sn in Config.SINS:
		pips.taken.append(picks.has(sn))
	pips.k = pt_k
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, pips, Rect2(0, pips_y, W, 10))
	# top: whose pick, Back on the frame (its ends kept, so the title has the width left of it)
	var back_w := 124.0
	pick_title = _cinzel_label(seat_name(picks.size()).to_upper(), 16, BONE, true)
	pick_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pick_title.clip_text = true
	_fit_name(pick_title, 16, (W - 16.0 - back_w - 8.0 - 16.0) * pt_k)
	_put(pick_card, pick_title, Rect2(16, top, W - 16.0 - back_w - 8.0 - 16.0, 44))
	pick_texts["PLAYER N (Cinzel Bold 16)"] = pick_title
	pick_back_btn = _frame_button(pick_card, "pick_back", "BACK", _on_pick_back, Rect2(W - 16.0 - back_w, top, back_w, 44), true, "pill_pewter")
	pick_texts["Back (Cinzel Bold 18)"] = pick_back_btn.get_meta("label")
	# Rules: the word, and the menu's rule and fleur under it
	var rb := _pb_button("pick_rules", "", _on_pick_rules)
	_flat(rb)
	_put(pick_card, rb, Rect2((W - 140.0) / 2.0, rules_y, 140, 44))
	var rl := _cinzel_label("RULES", 15, GOLD, true)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, rl, Rect2((W - 140.0) / 2.0, rules_y + 6, 140, 20))
	pick_texts["Rules (Cinzel Bold 15)"] = rl
	var fl := TextureRect.new()
	fl.texture = load("res://assets/art/ui/divider_fleur.png")
	fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fl.stretch_mode = TextureRect.STRETCH_SCALE
	fl.modulate = Color(0.75, 0.75, 0.75)
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, fl, Rect2((W - 72.0) / 2.0, rules_y + 28, 72, 72.0 * 109.0 / 464.0))
	# Take, on the painted frame
	take_btn = _frame_button(pick_card, "take", "TAKE %s" % sin.to_upper() if by < 0 else "TAKEN", _on_take_sin, Rect2(16, take_y, W - 32, take_h), by < 0)
	pick_texts["Take label (Cinzel Bold 18)"] = take_btn.get_meta("label")
	sin_words = ""
	if pick_rules:
		_fill_pick_rules(sin)


## The full rules of the Sin in view, over the picker, on the painted panel: its name, each power's name and its cost
## and card words (sin_card_words, the same words as a tapped window in a match); Close on the Take frame.
func _fill_pick_rules(sin: String) -> void:
	var W: float = lay.w
	var H: float = lay.h
	var full := Rect2(0, -safe_t / pt_k, W, H + (safe_t + safe_b) / pt_k)
	var dim := _pb_button("pick_rules_close_bg", "", _on_pick_rules_close)
	_flat(dim)
	_pick_bleed(dim, full)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pick_bleed(shade, full)
	var pad := Vector2(26.0, 30.0)   # inside the panel's rim and corners
	var cw: float = W - 32.0
	var inner: float = cw - 2.0 * pad.x
	var hh: float = pad.y + _text_h(_pb_title(sin.capitalize(), BONE, 22.0), inner)
	var words: Array = sin_card_words(sin, seats)
	for ab in words:
		var line: String = (str(ab[1]) + " " if str(ab[1]) != "" else "") + str(ab[2])
		hh += 4.0 + px(10) / pt_k + 4.0 + _text_h(_pb_title(ab[0], Kit.ink("ability"), 16.0), inner) + 4.0 + _text_h(_pb_text(line), inner)
	hh += 4.0 + 16.0 + 44.0 + pad.y
	_panel9(pick_card, Rect2(16, H - 8.0 - hh, cw, hh))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", px(4))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(pick_card, v, Rect2(16 + pad.x, H - 8.0 - hh + pad.y, inner, hh - 2.0 * pad.y))
	var t := _pb_title(sin.capitalize(), BONE, 22.0)
	v.add_child(t)
	pick_texts["rules: Sin name (Cinzel Bold 22)"] = t
	var all: Array = [sin.capitalize()]
	var n := 0
	for ab in words:
		n += 1
		var sp := Control.new()
		sp.custom_minimum_size = Vector2(0, px(10))
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(sp)
		var an := _pb_title(ab[0], Kit.ink("ability"), 16.0)
		v.add_child(an)
		var line: String = (str(ab[1]) + " " if str(ab[1]) != "" else "") + str(ab[2])
		var al := _pb_text(line)
		v.add_child(al)
		pick_texts["rules: power name %d (Cinzel Bold 16)" % n] = an
		pick_texts["rules: card words %d (Garamond 16)" % n] = al
		all.append(ab[0])
		all.append(line)
	sin_words = " ".join(all)
	var close := _frame_button(pick_card, "pick_rules_close", "CLOSE", _on_pick_rules_close, Rect2(16 + pad.x, H - 8.0 - pad.y - 44.0, inner, 44), true, "pill_pewter")
	pick_texts["rules: Close (Cinzel Bold 18)"] = close.get_meta("label")


## The rules panel at r (points): the painted panel nine-sliced, its corners and rim kept at the Take frame's scale
## (NinePatchRect draws its margins at the picture's pixels, so it is laid out at that scale and scaled to points).
func _panel9(parent: Control, r: Rect2) -> NinePatchRect:
	var np := NinePatchRect.new()
	np.texture = load(PANEL_FILE)
	np.patch_margin_left = PANEL_MARGIN
	np.patch_margin_top = PANEL_MARGIN
	np.patch_margin_right = PANEL_MARGIN
	np.patch_margin_bottom = PANEL_MARGIN
	np.mouse_filter = Control.MOUSE_FILTER_STOP   # a tap on the panel does not close it
	var sc: float = ART_PT * pt_k
	parent.add_child(np)
	np.position = r.position * pt_k
	np.size = r.size * pt_k / sc
	np.scale = Vector2(sc, sc)
	return np


func _on_pick_rules() -> void:
	pick_rules = true
	_refresh()


func _on_pick_rules_close() -> void:
	pick_rules = false
	_refresh()


## The carousel at x (in Sins): the strip slid there, the pages it shows visible and no other, the arrows faded while
## the names slide under them.
func _pick_set_x(x: float) -> void:
	pick_x = x
	if pick_strip == null or not is_instance_valid(pick_strip):
		return
	pick_strip.position.x = -x * pick_page_w
	for k in pick_pages.size():
		if is_instance_valid(pick_pages[k]):
			pick_pages[k].visible = absf(k - x) < 0.999
	var off: float = absf(x - roundf(x))
	for a in pick_arrows:
		if is_instance_valid(a):
			a.modulate.a = clampf(1.0 - off * 6.0, 0.0, 1.0)


## Slide to the Sin at i, then show it (its name on Take, the dots).
func _pick_go(i: int) -> void:
	i = clampi(i, 0, Config.SINS.size() - 1)
	if pick_tween != null and pick_tween.is_valid():
		pick_tween.kill()
	var done := func() -> void:
		pick_sel = Config.SINS[i]
		_refresh()
	if not animate:
		done.call()
		return
	pick_tween = create_tween()
	pick_tween.tween_method(_pick_set_x, pick_x, float(i), PICK_SLIDE_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	pick_tween.tween_callback(done)


## The carousel under a finger (the mouse events the phone makes from touches): it follows the drag; let go past
## PICK_SWIPE of a page it goes on to the next Sin, else back. A tap that does not move opens the rules.
func _on_pick_input(e: InputEvent) -> void:
	if pick_rules:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			pick_drag_at = e.position.x
			pick_drag_from = pick_x
			pick_moved = false
			if pick_tween != null and pick_tween.is_valid():
				pick_tween.kill()
		elif pick_drag_at >= 0.0:
			var dx: float = e.position.x - pick_drag_at
			pick_drag_at = -1.0
			if not pick_moved:
				_on_pick_rules()
				return
			var to: int = int(round(pick_drag_from))
			if dx < -pick_page_w * PICK_SWIPE:
				to += 1
			elif dx > pick_page_w * PICK_SWIPE:
				to -= 1
			_pick_go(to)
	elif e is InputEventMouseMotion and pick_drag_at >= 0.0:
		var dx2: float = e.position.x - pick_drag_at
		if absf(dx2) > px(8):
			pick_moved = true
		if pick_moved:
			_pick_set_x(clampf(pick_drag_from - dx2 / pick_page_w, -PICK_SWIPE, Config.SINS.size() - 1.0 + PICK_SWIPE))


## The Take frame drawn at a height: each end (cap of the picture's width) unstretched, the middle stretched.
## Not used by the game since Stage 7b (the kit's frame_gold piece draws it: ui/kit.gd); scratch/stage7's tools still name it.
class _Frame3 extends Control:
	var tex: Texture2D
	var cap := 0.2
	func _draw() -> void:
		var ts: Vector2 = tex.get_size()
		var s: float = size.y / ts.y
		var cw: float = ts.x * cap
		var dw: float = cw * s
		draw_texture_rect_region(tex, Rect2(0, 0, dw, size.y), Rect2(0, 0, cw, ts.y))
		draw_texture_rect_region(tex, Rect2(dw, 0, size.x - 2.0 * dw, size.y), Rect2(cw, 0, ts.x - 2.0 * cw, ts.y))
		draw_texture_rect_region(tex, Rect2(size.x - dw, 0, dw, size.y), Rect2(ts.x - cw, 0, cw, ts.y))


## An arrow's chevron.
class _Chev extends Control:
	var dir := 1
	var col := Color.WHITE
	var w := 3.0
	func _draw() -> void:
		var c: Vector2 = size / 2.0
		var a: float = size.y * 0.2
		var pts := PackedVector2Array([c + Vector2(-a * 0.5 * dir, -a), c + Vector2(a * 0.5 * dir, 0), c + Vector2(-a * 0.5 * dir, a)])
		draw_polyline(pts, col, w, true)


## The Sin pick's dots: the one in view filled gold, a taken one a hollow ring, the rest filled.
class _PickPips extends Control:
	var cur := 0
	var taken: Array = []
	var k := 1.0
	func _draw() -> void:
		var n: int = taken.size()
		var step: float = 16.0 * k
		var x0: float = size.x / 2.0 - step * (n - 1) / 2.0
		for j in n:
			var p := Vector2(x0 + step * j, size.y / 2.0)
			if j == cur:
				draw_circle(p, 4.5 * k, Color("d8b15a"))
			elif taken[j]:
				draw_arc(p, 3.0 * k, 0, TAU, 16, Color(0.6, 0.57, 0.55, 0.8), 1.2 * k, true)
			else:
				draw_circle(p, 3.0 * k, Color(0.73, 0.69, 0.65, 0.85))


## A wrapped label's height in points at this width (points): its lines at its own font and size, as the label sets them.
func _text_h(l: Label, wpt: float) -> float:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var one: float = f.get_height(fs)
	var hh: float = f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, px(wpt), fs, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
	var lines: int = maxi(1, int(round(hh / one)))
	l.free()
	return (lines * one + (lines - 1) * l_spacing()) / pt_k


## A label's line spacing (the theme's), in pixels.
func l_spacing() -> float:
	var l := Label.new()
	var v: float = l.get_theme_constant("line_spacing")
	l.free()
	return v


## The height in points of a Sin's card (_sin_view) at this width: the padding, then the art or the words, whichever is
## taller (the title, then each ability's name over its line).
func _sin_card_h(sin: String, n: int, wpt: float) -> float:
	var inner: float = wpt - 2.0 * 12.0 - 80.0 - 12.0
	var h: float = _text_h(_pb_title(sin.capitalize()), inner)
	for ab in sin_card_words(sin, n):
		var line: String = (str(ab[1]) + " " if str(ab[1]) != "" else "") + str(ab[2])
		h += 8.0 + _text_h(_pb_title(ab[0], Kit.ink("ability"), 16.0), inner) + 2.0 + _text_h(_pb_text(line), inner)
	return 2.0 * 12.0 + maxf(80.0 / WINDOW_RATIO, h) + 2.0


## The Sin card's words, the same on the Sin pick and a tapped window: [name, what it costs and when, the card's text]
## for each ability, at a table of n players.
func sin_card_words(sin: String, n: int) -> Array:
	var out := []
	if not Sins.INFO.has(sin):
		return out
	var t1: Dictionary = Sins.INFO[sin].t1
	var t2: Dictionary = Sins.INFO[sin].t2
	out.append([t1.name, "" if Sins.PASSIVE.has(t1.key) else "Free.", Sins.text(t1.key, n)])
	var price := "Costs %d. Opens when you reach %d points." % [Sins.cost(s.cfg, t2.key), int(s.cfg.tier2_at)]
	if Rules.FREE_KEYS.has(t2.key):
		price += " Free in the final round, or when you trail the leader by %d or less." % int(s.cfg.free_gap)
	out.append([t2.name, price, Sins.text(t2.key, n)])
	return out


var sin_words := ""   # the Sin card's words as shown, joined (the tests read it)


## The Sin card, one for the Sin pick and a tapped window: the window art, the name, the two abilities (each name in
## Cinzel Bold, its cost and its card text in Garamond).
func _sin_view(sin: String, head: String, n: int) -> Control:
	var pc := PanelContainer.new()
	Kit.panel(pc, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", px(12))
	pc.add_child(h)
	var art := _pb_art(sin, 80.0)
	art.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(art)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", px(8))
	h.add_child(col)
	sin_title = _pb_title(head)
	col.add_child(sin_title)
	var all: Array = [head]
	for ab in sin_card_words(sin, n):
		var blk := VBoxContainer.new()
		blk.add_theme_constant_override("separation", px(2))
		var nm := _pb_title(ab[0], Kit.ink("ability"), 16.0)
		blk.add_child(nm)
		var line: String = (str(ab[1]) + " " if str(ab[1]) != "" else "") + str(ab[2])
		sin_text = _pb_text(line)
		blk.add_child(sin_text)
		col.add_child(blk)
		all.append(ab[0])
		all.append(line)
	sin_words = " ".join(all)
	return pc


## A window tapped in a match: its Sin card, Close.
func _fill_sin_card() -> void:
	var v := _pb_col(sin_card)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var card := _sin_view(str(sin_show[1]) if sin_show.size() > 1 else "", str(sin_show[0]) if sin_show.size() > 0 else "", s.seats.size())
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(card)
	v.add_child(sc)
	close_btn = _pb_button("close", "Close", _on_close, "main")
	v.add_child(close_btn)
	# the candlelight (Ben, 2026-12-06: "Yes, both (Rec.)"), on the card's head: its window and its padding are 163
	# points at least, so a pool 240 tall from the card's top has its middle on the card whatever its words
	card.set_meta("subject", true)
	_page_bg(sin_card, Rect2((lay.w - _pb_width()) / 2.0, 6.0, _pb_width(), 240.0))


## The match log card: every move, newest first, scrolling; Copy log and Close.
func _fill_log_card() -> void:
	var v := _pb_col(log_card)
	v.add_child(_pb_title("Match log"))
	v.add_child(_pb_text("Every move, newest first. R is the round; in brackets, the change to that player's points and their total.", MUTED))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	log_list = VBoxContainer.new()
	log_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_list.add_theme_constant_override("separation", px(10))
	sc.add_child(log_list)
	var holder := PanelContainer.new()   # the list on the kit's panel
	Kit.panel(holder, "panel_pewter", Kit.PANEL_PAD * pt_k, null, pt_k)
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.add_child(sc)
	v.add_child(holder)
	_fill_log()
	copy_btn = _pb_button("copy_log", copy_words, _on_copy_log)
	log_close_btn = _pb_button("close_log", "Close", _on_close_log, "main")
	v.add_child(_pb_row([copy_btn, log_close_btn]))
	holder.set_meta("subject", true)
	var top: float = 6.0 + 26.0 + 2.0 * PB_LINE + 2.0 * 12.0   # the candlelight, on the list: under the title and its line, over the buttons
	_page_bg(log_card, Rect2((lay.w - _pb_width()) / 2.0, top, _pb_width(), lay.h - 8.0 - 52.0 - 12.0 - top))


## The log card's list: the shown log's header, then its moves newest first (Garamond 16).
func _fill_log() -> void:
	var lg = shown_log if shown_log != null else log
	if lg.header != "":
		log_list.add_child(_pb_text(lg.header, MUTED))
	for i in range(lg.entries.size() - 1, -1, -1):
		log_list.add_child(_pb_text(MatchLog.line(lg.entries[i])))
	if lg.entries.is_empty():
		log_list.add_child(_pb_text("Nothing has happened yet.", MUTED))


func _fill_confirm() -> void:
	var v := _pb_compact(confirm_card)
	confirm_title = _pb_title(str(confirm_words[0]))
	v.add_child(confirm_title)
	confirm_text = _pb_text(str(confirm_words[1]))
	v.add_child(confirm_text)
	confirm_yes_btn = _pb_button("confirm_yes", str(confirm_words[2]), _on_confirm_yes, "danger")
	v.add_child(confirm_yes_btn)
	confirm_no_btn = _pb_button("confirm_no", "Keep playing", _on_confirm_no)
	v.add_child(confirm_no_btn)


func _fill_game_menu() -> void:
	var v := _pb_compact(game_menu)
	var t := _pb_title("Menu")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	for it in [["menu_log", "Match log", _on_menu_log], ["menu_restart", "Restart match", _ask_restart], ["menu_sins", "Back to Sin selection", _ask_sins],
			["menu_main", "Main menu", _ask_main], ["menu_rules", "How to play", _on_menu_rules], ["menu_close", "Close", _on_menu_close]]:
		v.add_child(_pb_button(it[0], it[1], it[2]))


## Test notes: the file on a card, in its shape (notes_items): the heading in gold Cinzel, a section's label in bone
## Cinzel, each item a bullet with its words hung clear of the dot, an item's lead phrase in gold Cinzel 13 over its
## sentence in bone Garamond 16. The list scrolls when it is longer than the card. Gold here is small and not a
## button: the one gold frame is still Close.
func _fill_notes() -> void:
	var v := _pb_compact(notes_card)
	v.add_child(_pb_title("Test notes"))
	notes_scroll = ScrollContainer.new()
	notes_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	notes_list = VBoxContainer.new()
	notes_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes_list.add_theme_constant_override("separation", px(12))
	notes_shown = notes_items(notes_words())
	for i in notes_shown.size():
		var it: Dictionary = notes_shown[i]
		var node: Control
		match str(it.kind):
			"head":
				node = _pb_title(str(it.words), Kit.ink("label"), 16.0)
			"label":
				node = _pb_title(str(it.words), Kit.ink("label"), 16.0)   # a section label: gold (Ben, 2026-12-06)
				if i > 1:
					# a section starts further from what is above it than its items are from each other
					var gap := Control.new()
					gap.custom_minimum_size = Vector2(0, px(6))
					gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
					notes_list.add_child(gap)
			"item":
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 0)
				var dot := _garamond_label("\u2022", 16, MUTED)
				dot.custom_minimum_size = Vector2(px(14), 0)
				dot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				row.add_child(dot)
				var col := VBoxContainer.new()
				col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				col.add_theme_constant_override("separation", px(3))
				if str(it.lead) != "":
					col.add_child(_pb_title(str(it.lead), Kit.ink("label"), 13.0))
				col.add_child(_pb_text(str(it.words)))
				row.add_child(col)
				node = row
			_:
				node = _pb_text(str(it.words))
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.set_meta("note", str(it.kind))
		notes_list.add_child(node)
	notes_scroll.add_child(notes_list)
	var room: float = lay.h - 20.0 - 2.0 * Kit.PANEL_PAD.y - 28.0 - 52.0 - 30.0
	notes_scroll.custom_minimum_size = Vector2(0, room * pt_k)
	v.add_child(notes_scroll)
	notes_close_btn = _pb_button("notes_close", "Close", _on_notes_close, "main")
	v.add_child(notes_close_btn)
	v.get_parent().set_meta("subject", true)
	_page_bg(notes_card, Rect2(16.0, 10.0, lay.w - 32.0, lay.h - 20.0))   # the candlelight, on the card (it fills the page)

#!/usr/bin/env python3
"""python3 tools/gen_mock.py: writes docs/layout-mock/mock.html: the phase 3a mock, one game state carried across the screens so every sum adds up.

Round 4, seats in order: P1 Gluttony (5 dice), P2 Lust (3), P3 Wrath (3), P4 Pride (5, Superiority armed from R3).
Before R4: P1 630, P2 830, P3 610, P4 640.
- turn / armed: P1 rolled 6 5 4 2 1 = 150 -> 780.
- result_bite: P1 Bites P2 (costs 20, steals 20): P1 780, P2 810.
- result_feast: instead, P1 Feasts the 4: P1 870, pot 6 -> 7.
- strike: (after the Bite) P2 rolled 5 1 1 = 50 -> 860; P3 rolled 6 6 5 = 170 -> 780, Strike paid 50 -> 730; P2 chooses.
- hubris: P4 before the roll, 640; the bar is P3's last roll, 170 (5 dice beat it 18.9% of the time).
- purgatory: P4 rolled 1 3 2 2 1: +0, stays 640.
- hubris / purgatory follow the Strike: P2 chose to lend a die (1 die out), P3 on 730.
- loan: Round 5. P1 rolled 6 4 1 1 2 = 100 -> 880; P2 (2 dice) rolled 4 1 = 40 -> 900; P3 on 730 rolls 6 4 2 + P2's 5 = 150 -> 880.
"""
import os
ART = "../../assets/art/runtime/sins/%s_window.png"
OUT = "/home/user/sinnersgambit/docs/layout-mock/mock.html"

CSS = r"""
@font-face { font-family: Cinzel; src: url(../../assets/fonts/Cinzel.ttf); font-weight: 400 900; }
@font-face { font-family: Garamond; src: url(../../assets/fonts/EBGaramond.ttf); font-weight: 400 800; }
:root { --bg:#15121a; --panel:#231c24; --bone:#efe6d2; --gold:#d8b15a; --ox:#a8383c; --muted:#b9b0a6; --off:#958d8a;
  --red:#e06a62; --purg:#6a2226; --line:#4a3f48; --p1:#ff8a7a; --p2:#6fb8ff; --p3:#7fe08a; --p4:#ffd24a; }
* { box-sizing:border-box; margin:0; padding:0; }
body { background:#0b090d; display:flex; flex-wrap:wrap; gap:40px; padding:40px; font-family:Garamond, serif; color:var(--bone); }
.phone { width:393px; height:852px; background:var(--bg); position:relative; overflow:hidden; }
.safe-top,.safe-bot { position:absolute; left:0; right:0; background:repeating-linear-gradient(45deg,rgba(255,255,255,.035) 0 6px,transparent 6px 12px); }
.safe-top { top:0; height:59px; } .safe-bot { bottom:0; height:34px; }
.island { position:absolute; top:11px; left:50%; transform:translateX(-50%); width:126px; height:37px; border-radius:20px; background:#000; }
.homebar { position:absolute; bottom:9px; left:50%; transform:translateX(-50%); width:134px; height:5px; border-radius:3px; background:rgba(255,255,255,.55); }
.content { position:absolute; top:59px; bottom:34px; left:16px; right:16px; display:flex; flex-direction:column; }
.cz { font-family:Cinzel, serif; font-weight:700; letter-spacing:.02em; }
.cz6 { font-family:Cinzel, serif; font-weight:600; letter-spacing:.04em; }
.g { font-family:Garamond, serif; font-size:17px; line-height:1.2; }
.g16 { font-family:Garamond, serif; font-size:16px; line-height:1.2; }
.top { height:44px; display:flex; align-items:center; gap:8px; }
.round { flex:1; font-size:13px; color:var(--muted); white-space:nowrap; }
.pot { display:flex; align-items:center; gap:6px; height:32px; padding:0 10px; border:1px solid var(--line); border-radius:16px; font-size:14px; }
.pot .pd { width:16px; height:16px; border-radius:4px; background:var(--bone); }
.pot.bump { border-color:var(--gold); box-shadow:0 0 12px rgba(216,177,90,.55); color:var(--gold); }
.iconbtn { height:32px; min-width:44px; padding:0 10px; border:1px solid #6b5e68; border-radius:8px; display:flex; align-items:center; justify-content:center; font-size:13px; }
.rivals { display:flex; justify-content:space-between; margin-top:6px; }
.rival { width:112px; display:flex; flex-direction:column; align-items:center; position:relative; }
.win { position:relative; width:104px; height:133px; border-radius:52px 52px 6px 6px; overflow:hidden; border:2px solid #3a3038; background:#2b2230; }
.win img { width:100%; height:100%; object-fit:cover; display:block; }
.win.lead { border-color:var(--gold); }
.win.dim img { filter:grayscale(.8) brightness(.45); }
.win.target { border-color:var(--gold); box-shadow:0 0 0 3px rgba(216,177,90,.35),0 0 22px rgba(216,177,90,.45); }
.win.hit img { filter:brightness(.75) sepia(.3) hue-rotate(-20deg) saturate(1.6); }
.win.purg { border-color:var(--purg); }
.win.purg img { filter:grayscale(.55) brightness(.5) sepia(.6) hue-rotate(-30deg) saturate(2.2); }
.win.choose { border-color:var(--p2); box-shadow:0 0 0 3px rgba(111,184,255,.35),0 0 22px rgba(111,184,255,.45); }
.plate { margin-top:-14px; z-index:2; min-width:100px; padding:3px 8px; border-radius:6px; background:var(--panel); border:1px solid var(--line); display:flex; justify-content:space-between; align-items:baseline; gap:6px; }
.plate.gold { background:var(--gold); color:var(--bg); border-color:var(--gold); }
.plate .n { font-size:11px; white-space:nowrap; } .plate .s { font-size:17px; }
/* the fixed space under each plate: last roll or a reason, never more, so arming moves nothing */
.under { height:48px; width:112px; display:flex; flex-direction:column; align-items:center; justify-content:flex-start; padding-top:6px; overflow:hidden; text-align:center; }
.minidice { display:flex; gap:3px; flex-wrap:wrap; justify-content:center; }
.d { width:20px; height:20px; border-radius:5px; background:var(--bone); color:var(--bg); font-family:Cinzel; font-weight:700; font-size:12px; display:flex; align-items:center; justify-content:center; }
.d.lo { background:transparent; color:var(--muted); border:1.5px solid #7a6e78; }
.d.out { background:transparent; border:1.5px dashed var(--p2); color:var(--p2); }
.why { font-size:16px; color:var(--off); line-height:1.15; }
.badge { position:absolute; top:46px; left:50%; transform:translateX(-50%); padding:3px 9px; border-radius:12px; background:rgba(21,18,26,.9); border:1px solid var(--gold); color:var(--gold); font-size:16px; white-space:nowrap; z-index:3; }
.badge.red { border-color:var(--red); color:var(--red); font-size:26px; padding:2px 12px; top:40px; }
.choices { position:absolute; left:4px; right:4px; bottom:18px; display:flex; flex-direction:column; gap:6px; z-index:3; }
.choice { height:46px; border-radius:8px; background:rgba(21,18,26,.92); border:2px solid var(--p2); color:var(--bone); display:flex; flex-direction:column; align-items:center; justify-content:center; font-size:13px; line-height:1.1; }
.choice small { font-family:Garamond; font-weight:400; font-size:16px; letter-spacing:0; color:var(--muted); }
.me { margin-top:6px; padding:12px; border-radius:12px; background:var(--panel); border:2px solid var(--ox); position:relative; }
.me.purgp { border-color:var(--purg); background:#1d1418; }
.mehead { display:flex; gap:12px; align-items:center; }
.mewin { width:92px; height:118px; border-radius:46px 46px 6px 6px; }
.who { font-size:20px; } .sub { color:var(--muted); }
.roll { font-size:54px; color:var(--gold); line-height:1; margin-top:4px; }
.total { color:var(--muted); font-size:17px; margin-top:2px; }
.tray { display:flex; justify-content:center; gap:9px; margin-top:14px; flex-wrap:wrap; }
.D { width:58px; height:58px; border-radius:12px; background:var(--bone); color:var(--bg); font-family:Cinzel; font-weight:700; font-size:32px; display:flex; align-items:center; justify-content:center; position:relative; }
.D.lo { background:transparent; color:var(--muted); border:2px solid #7a6e78; }
.D.bad { color:var(--red); border-color:var(--red); box-shadow:0 0 0 2px rgba(224,106,98,.25),0 0 18px rgba(224,106,98,.55); }
.D.empty { background:transparent; border:2px dashed var(--line); }
.D.gone { opacity:.2; }
.D.loan { box-shadow:0 0 0 3px var(--p2); }
.D .tag { position:absolute; top:-9px; right:-9px; background:var(--p2); color:var(--bg); font-size:11px; padding:2px 5px; border-radius:7px; white-space:nowrap; }
.fly { position:absolute; width:40px; height:40px; font-size:22px; border-radius:9px; box-shadow:0 0 18px rgba(216,177,90,.8); z-index:5; }
.path { position:absolute; border-top:2px dashed rgba(216,177,90,.7); transform-origin:0 0; z-index:4; }
.note { text-align:center; margin:10px 0 0; }
.banner { text-align:center; margin-top:10px; font-size:34px; color:var(--red); letter-spacing:.12em; text-shadow:0 0 18px rgba(224,106,98,.6); }
.acts { display:flex; flex-direction:column; gap:8px; margin-top:12px; }
.act { height:52px; border:1px solid #6b5e68; border-radius:10px; display:flex; align-items:center; justify-content:space-between; padding:0 14px; }
.act .nm { font-size:15px; } .act .out { font-size:16px; color:var(--muted); } .act .out b { color:var(--bone); font-weight:600; }
.act .cx { font-size:15px; color:var(--gold); }
.act.armed { border:2px solid var(--gold); background:rgba(216,177,90,.10); } .act.armed .nm { color:var(--gold); }
.act.off { opacity:.45; }
.primary { margin-top:auto; min-height:56px; border-radius:12px; background:var(--gold); color:var(--bg); display:flex; flex-direction:column; align-items:center; justify-content:center; font-size:18px; padding:6px 0; }
.primary small { font-family:Garamond; font-weight:500; font-size:16px; letter-spacing:0; }
.primary.dim { opacity:.45; }
.grid { display:grid; grid-template-columns:repeat(4,1fr); gap:10px 8px; margin-top:10px; }
.cell { display:flex; flex-direction:column; align-items:center; }
.cell .win { width:82px; height:105px; border-radius:41px 41px 5px 5px; }
.cell .nm { font-size:13px; margin-top:5px; } .cell.taken .nm { color:var(--off); }
.cell .tk { font-size:16px; color:var(--off); margin-top:1px; }
.sheet { margin-top:14px; padding:14px; border-radius:12px; background:var(--panel); border:2px solid var(--gold); }
.sheet h3 { font-family:Cinzel; font-weight:700; font-size:22px; color:var(--gold); }
.ab { margin-top:10px; } .ab .an { font-family:Cinzel; font-weight:700; font-size:15px; }
.ab .tier { font-family:Garamond; font-size:16px; color:var(--muted); margin-left:6px; }
.ab p { font-size:17px; line-height:1.22; margin-top:2px; }
"""

SEATC = {1: "var(--p1)", 2: "var(--p2)", 3: "var(--p3)", 4: "var(--p4)"}


def dice_small(faces):
    return '<div class="minidice">' + "".join('<span class="d%s">%s</span>' % (" lo" if f <= 3 else "", f) for f in faces) + "</div>"


def rival(seat, sin, pts, under, win="", plate_gold=False, badge="", extra=""):
    pc = "plate gold cz" if plate_gold else "plate cz"
    ncol = "" if plate_gold else ' style="color:%s"' % SEATC[seat]
    if "dim" in win:
        ncol = ' style="color:var(--off)"'
    b = '<div class="badge%s">%s</div>' % (" red cz" if badge.startswith("-") else " g16", badge) if badge else ""
    return ('<div class="rival"><div class="win %s"><img src="%s">%s</div>%s<div class="%s"><span class="n"%s>PLAYER %d</span>'
            '<span class="s">%s</span></div><div class="under">%s</div></div>') % (win, ART % sin, extra, b, pc, ncol, seat, pts, under)


def phone(pid, rnd, pot, rivals, me, below, primary, pot_bump=False, extra=""):
    return ('<div class="phone" id="%s"><div class="safe-top"><div class="island"></div></div><div class="safe-bot"><div class="homebar"></div></div>'
            '<div class="content"><div class="top"><div class="round cz6">ROUND %d · TO 1000</div><div class="pot cz%s"><span class="pd"></span>POT %d</div>'
            '<div class="iconbtn cz">Log</div><div class="iconbtn cz">Menu</div></div><div class="rivals">%s</div>%s%s%s</div>%s</div>') % (
        pid, rnd, " bump" if pot_bump else "", pot, "".join(rivals), me, below, primary, extra)


def me(seat, sin, sub, roll, total, tray, purg=False, roll_col="var(--gold)", after=""):
    return ('<div class="me%s"><div class="mehead"><div class="win mewin%s"><img src="%s"></div><div><div class="who cz" style="color:%s">PLAYER %d</div>'
            '<div class="g sub">%s</div><div class="roll cz" style="color:%s">%s</div><div class="total">%s</div></div></div>%s<div class="tray">%s</div></div>') % (
        " purgp" if purg else "", " purg" if purg else "", ART % sin, SEATC[seat], seat, sub, roll_col, roll, total, after, tray)


def D(f, cls="", tag=""):
    t = '<span class="tag cz">%s</span>' % tag if tag else ""
    return '<div class="D%s%s">%s%s</div>' % (" lo" if isinstance(f, int) and f <= 3 else "", " " + cls if cls else "", "" if f == "" else f, t)


def act(name, out, cls=""):
    return '<div class="act %s"><span class="nm cz">%s</span><span class="out g16">%s</span></div>' % (cls, name, out)


def armed(name, label="Cancel"):
    return '<div class="act armed"><span class="nm cz">%s</span><span class="cx cz">%s</span></div>' % (name, label)


def acts(*rows):
    return '<div class="acts">' + "".join(rows) + "</div>"


def primary(label, small="", dim=False):
    s = "<small>%s</small>" % small if small else ""
    return '<div class="primary cz%s">%s%s</div>' % (" dim" if dim else "", label, s)


R4_TRAY_P1 = D(6) + D(5) + D(4) + D(2) + D(1)
P2_R3, P3_R3, P4_R3 = [2, 2, 6], [1, 3, 5], [6, 6, 4]
screens = []

# 1. turn
screens.append(phone("turn", 4, 6,
    [rival(2, "lust", 830, dice_small(P2_R3), "lead", True), rival(3, "wrath", 610, dice_small(P3_R3)),
     rival(4, "pride", 640, dice_small(P4_R3) + '<div class="why" style="color:var(--gold)">Armed</div>')],
    me(1, "gluttony", "Gluttony · your turn", "+150", "630 → 780", R4_TRAY_P1),
    acts(act("Feast", "<b>+90</b>, your 4 goes to the pot"), act("Voracious Bite", "pay 20, take 20 from a player"),
         act("Buy a die", "<b>-50</b>, 6 dice next turn")),
    primary("End turn")))

# 2. armed (Bite): same positions as turn
screens.append(phone("armed", 4, 6,
    [rival(2, "lust", 830, dice_small(P2_R3), "target", True, "you 0, P2 -20"),
     rival(3, "wrath", 610, '<div class="why">Hit last time</div>', "dim"),
     rival(4, "pride", 640, '<div class="why" style="color:var(--gold)">Armed: you lose 20 more</div>', "target", False, "you -20, P4 -20")],
    me(1, "gluttony", "Gluttony · your turn", "+150", "630 → 780", R4_TRAY_P1),
    acts(act("Feast", "<b>+90</b>, your 4 goes to the pot", "off"), armed("Voracious Bite"), act("Buy a die", "<b>-50</b>, 6 dice next turn", "off")),
    primary("Tap a window to bite", dim=True)))

# 3a. result: Bite on Player 2
screens.append(phone("result_bite", 4, 6,
    [rival(2, "lust", 810, dice_small(P2_R3), "hit", True, "-20"), rival(3, "wrath", 610, dice_small(P3_R3)),
     rival(4, "pride", 640, dice_small(P4_R3) + '<div class="why" style="color:var(--gold)">Armed</div>')],
    me(1, "gluttony", "Gluttony · your turn", "780", "paid 20, took 20 from Player 2", R4_TRAY_P1, roll_col="var(--bone)"),
    acts(act("Feast", "one ability a turn", "off"), act("Voracious Bite", "used this turn", "off"), act("Buy a die", "<b>-50</b>, 6 dice next turn")),
    primary("End turn")))

# 3b. result: Feast instead (one ability a turn), the 4 flies to the pot
screens.append(phone("result_feast", 4, 7,
    [rival(2, "lust", 830, dice_small(P2_R3), "lead", True), rival(3, "wrath", 610, dice_small(P3_R3)),
     rival(4, "pride", 640, dice_small(P4_R3) + '<div class="why" style="color:var(--gold)">Armed</div>')],
    me(1, "gluttony", "Gluttony · your turn", "870", "780 + 90 from Feast", D(6) + D(5) + D(4, "gone") + D(2) + D(1), roll_col="var(--bone)"),
    acts(act("Feast", "used this turn", "off"), act("Voracious Bite", "one ability a turn", "off"), act("Buy a die", "<b>-50</b>, 5 dice next turn")),
    primary("End turn"), pot_bump=True,
    extra='<div class="D fly" style="left:250px; top:150px;">4</div><div class="path" style="left:200px; top:420px; width:330px; transform:rotate(-74deg);"></div>'))

# 4. Strike: Player 3 (Wrath) struck Player 2; Player 2 chooses on their window
screens.append(phone("strike", 4, 6,
    [rival(1, "gluttony", 780, dice_small([6, 5, 4, 2, 1])),
     rival(2, "lust", 860, '<div class="why" style="color:var(--p2)">Player 2 chooses</div>', "choose", True,
           extra='<div class="choices"><div class="choice cz">Lose 50</div><div class="choice cz">Lend a die<small>2 turns</small></div></div>'),
     rival(4, "pride", 640, dice_small(P4_R3) + '<div class="why" style="color:var(--gold)">Armed</div>')],
    me(3, "wrath", "Wrath · your turn", "+170", "610 → 780, Strike -50: 730", D(6) + D(6) + D(5)),
    '<div class="g note" style="color:var(--p2)">Player 2: tap your choice on your window.</div>' +
    acts(act("Spark of Rage", "one ability a turn", "off"), act("Vengeful Strike", "waiting for Player 2", "armed")),
    primary("End turn", dim=True)))

# 5. Hubris armed before the roll: the primary rolls with it; the button cancels
screens.append(phone("hubris", 4, 6,
    [rival(1, "gluttony", 780, dice_small([6, 5, 4, 2, 1])), rival(2, "lust", 860, dice_small([5, 1, 1]) + '<div class="why" style="color:var(--p2)">1 die out</div>', "lead", True),
     rival(3, "wrath", 730, dice_small([6, 6, 5]), "", False, "bar: 170")],
    me(4, "pride", "Pride · before your roll", "640", "5 dice ready", D("", "empty") * 5, roll_col="var(--bone)"),
    acts(armed("Hubris"), act("Superiority", "one ability a turn", "off")),
    primary("Roll with Hubris", "Beat 170: about 19%. Win +80, lose: 0.")))

# 6. Purgatory: Pride rolled all lows
screens.append(phone("purgatory", 4, 6,
    [rival(1, "gluttony", 780, dice_small([6, 5, 4, 2, 1])), rival(2, "lust", 860, dice_small([5, 1, 1]) + '<div class="why" style="color:var(--p2)">1 die out</div>', "lead", True),
     rival(3, "wrath", 730, dice_small([6, 6, 5]))],
    me(4, "pride", "Pride · your turn", "+0", "640, no score", D(1, "bad") + D(3, "bad") + D(2, "bad") + D(2, "bad") + D(1, "bad"),
       purg=True, roll_col="var(--red)", after='<div class="banner cz">PURGATORY</div>'),
    '<div class="g note">Every die shows 1, 2 or 3. Next turn, roll at least one 1, 2 or 3 to get out.</div>' +
    acts(act("Hubris", "no abilities in Purgatory", "off"), act("Buy a die", "no buying in Purgatory", "off")),
    primary("End turn")))

# 7. Loan: round 5, Wrath rolls with Player 2's die
screens.append(phone("loan", 5, 6,
    [rival(1, "gluttony", 880, dice_small([6, 4, 1, 1, 2])),
     rival(2, "lust", 900, dice_small([4, 1]) + '<div class="why" style="color:var(--p2)">1 die out</div>', "lead", True),
     rival(4, "pride", 640, '<div class="why" style="color:var(--red)">In Purgatory</div>', "purg")],
    me(3, "wrath", "Wrath · your turn", "+150", "730 → 880", D(6) + D(4) + D(2) + D(5, "loan", "P2 · 1 MORE")),
    '<div class="g note">The blue die is Player 2\'s. It goes back after your next turn.</div>' +
    acts(act("Spark of Rage", "make Player 1 reroll a 6"), act("Vengeful Strike", "<b>-50</b>, they lose 50 or lend a die")),
    primary("End turn")))

# 8 and 9. Sin pick: Lust, and the fit check with Envy
PICK = [("wrath", ""), ("greed", "Player 1"), ("lust", ""), ("envy", ""), ("pride", ""), ("gluttony", ""), ("sloth", "")]


def pick(pid, chosen, title, a1, t1, p1, a2, t2, p2):
    cells = ""
    for sin, taken in PICK:
        cls = "win dim" if taken else ("win target" if sin == chosen else "win")
        nm_style = ' style="color:var(--gold)"' if sin == chosen else ""
        cells += '<div class="cell%s"><div class="%s"><img src="%s"></div><div class="nm cz"%s>%s</div>%s</div>' % (
            " taken" if taken else "", cls, ART % sin, nm_style, sin.upper(), '<div class="tk g16">%s</div>' % taken if taken else "")
    return ('<div class="phone" id="%s"><div class="safe-top"><div class="island"></div></div><div class="safe-bot"><div class="homebar"></div></div>'
            '<div class="content"><div class="top"><div class="round cz6" style="color:var(--gold); font-size:15px">PLAYER 2 · PICK YOUR SIN</div><div class="iconbtn cz">Back</div></div>'
            '<div class="g16" style="color:var(--muted)">Tap a window to read it. Pass the phone in seat order.</div><div class="grid">%s</div>'
            '<div class="sheet"><h3>%s</h3><div class="ab"><span class="an">%s</span><span class="tier">%s</span><p>%s</p></div>'
            '<div class="ab"><span class="an">%s</span><span class="tier">%s</span><p>%s</p></div></div>%s</div></div>') % (
        pid, cells, title, a1, t1, p1, a2, t2, p2, primary("Take " + title.capitalize()))


screens.append(pick("pick", "lust", "LUST", "Whisper of Desire", "free",
    "Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running.",
    "Entangling Allure", "10, from 350 points",
    "Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them."))
screens.append(pick("pick_envy", "envy", "ENVY", "Green-Eyed Glance", "free",
    "Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running.",
    "Jealous Grasp", "20, from 350 points",
    "Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running."))

html = ('<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n<title>Turn screen mock</title>\n'
        '<!-- Phase 3a mock for Ben (not game code), written by a generator from one game state so every sum adds up.\n'
        '     Real window art and the game\'s fonts and colours; each phone is 393 x 852 pt, safe area 59 pt top and 34 pt bottom shaded.\n'
        '     Rendered to PNGs (and checked for overflow and text sizes) by tools/render_mock.js. -->\n'
        '<style>' + CSS + '</style>\n</head>\n<body>\n' + "\n".join(screens) + '\n</body>\n</html>\n')
open(OUT, "w", encoding="utf-8").write(html)
print("wrote", OUT, len(screens), "screens")

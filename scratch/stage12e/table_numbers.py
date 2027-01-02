"""Stage 12e: the numbers table from the renders' reports, as markdown.
python scratch/stage12e/table_numbers.py <build/main_screen/stage12e>   (after shots.gd's four runs; prints, and writes numbers.md)
"""
import json, os, re, sys

ROOT = sys.argv[1]
DEVS = [("iphone", "iPhone 15/16 (393 x 852)"), ("iphone_max", "iPhone Max (440 x 956)")]


def rep(folder, dev, st):
    p = os.path.join(ROOT, folder, "shots_" + dev, st + ".report.json")
    return json.load(open(p)) if os.path.exists(p) else {}


def n(v, d=1):
    if v is None:
        return "-"
    if isinstance(v, (int, float)):
        return ("%." + str(d) + "f") % v
    return str(v)


def vec(v):
    m = re.findall(r"-?\d+\.?\d*", str(v))
    return " x ".join("%.1f" % float(x) for x in m) if m else "-"


def boxes(r):
    b = r.get("boxes")
    return "-" if not b else "%d (dice %d, plates %d, other boxes %d, dashed %d)" % (b["rounded_rects"], b["die"], b["plate"], b["box"], b["dashed"])


out = []
for dev, name in DEVS:
    t, m, m12 = rep("today", dev, "b02_after_roll"), rep("mock", dev, "b02_after_roll"), rep("mock", dev, "b02_after_roll__frame12")
    out.append("### %s, 4 players\n" % name)
    out.append("| | Today 0.37.0 | Mockup (frame 9 pt) | Mockup (frame 12 pt) |\n|---|---|---|---|")
    out.append("| Table height | %s | %s | %s |" % (n(t.get("today_table_h")), n(m.get("table_h")), n(m12.get("table_h"))))
    out.append("| Felt inside its rim | %s x %s | %s | %s |" % (n(t.get("today_felt_inner_w")), n(t.get("today_felt_inner_h")), vec(m.get("felt_inner")), vec(m12.get("felt_inner"))))
    out.append("| Rim | 9.0 wood | %s metal | %s metal |" % (n(m.get("frame_rim_pt")), n(m12.get("frame_rim_pt"))))
    for st, label in [("b02_after_roll", "3 dice"), ("c01_gluttony_turn", "5 dice"), ("b30_nine_dice", "9 dice")]:
        a, b, c = rep("today", dev, st), rep("mock", dev, st), rep("mock", dev, st + "__frame12")
        out.append("| Die at %s | %s | %s | %s |" % (label, n(a.get("today_die_drawn"), 0), n(b.get("die_drawn"), 0), n(c.get("die_drawn"), 0)))
    out.append("| Five dice to the felt's side | %s | %s | %s |" % (n((t.get("today_felt_inner_w", 0) - (5 * t.get("today_die", 0) + 32)) / 2), n(m.get("dice5_side_margin")), n(m12.get("dice5_side_margin"))))
    out.append("| Dice to the felt's foot | %s | %s | %s |" % (n(t.get("today_dice_foot_gap")), n(m.get("dice_foot_gap")), n(m12.get("dice_foot_gap"))))
    out.append("| Score bar | none | %s x %s | %s x %s |" % (n(m.get("bar_w")), n(m.get("bar_h")), n(m12.get("bar_w")), n(m12.get("bar_h"))))
    out.append("| Band between the bar and the dice | - | %s | %s |" % (n(m.get("dice_gap_above")), n(m12.get("dice_gap_above"))))
    out.append("| Seat column / seat panel height | %s / none | %s / %s | same |" % (n(t.get("cols_w")), n(m.get("column_w")), n(m.get("seat_panel_h"))))
    rb = [rep("mock", dev, "b02_after_roll" + s) for s in ("", "__ribbon2", "__ribboncaps")]
    out.append("| Ribbon: today's words, Garamond 16 | - | %s wide, %s tall, %s spare each side | |" % (n(rb[0].get("ribbon_w")), n(rb[0].get("ribbon_h")), n(rb[0].get("ribbon_room_each_side"))))
    out.append("| Ribbon: capitals on two lines, 13 | - | %s wide, %s tall, %s spare each side | |" % (n(rb[1].get("ribbon_w")), n(rb[1].get("ribbon_h")), n(rb[1].get("ribbon_room_each_side"))))
    out.append("| Ribbon: capitals on one line, 13 | - | %s wide, %s tall, %s each side (past the column) | |" % (n(rb[2].get("ribbon_w")), n(rb[2].get("ribbon_h")), n(rb[2].get("ribbon_room_each_side"))))
    out.append("| Hint strip | %s (no frame) | %s framed | |" % (n(t.get("hint_rect", [0, 0])[1]), n(m.get("hint_h"))))
    out.append("")
    out.append("| State | Boxes today | Boxes mockup | Smallest text (any / Garamond) | Sizes on screen | Buttons under 44 |\n|---|---|---|---|---|---|")
    d = os.path.join(ROOT, "mock", "shots_" + dev)
    for f in sorted(os.listdir(d)):
        if not f.endswith(".report.json"):
            continue
        st = f[:-12]
        b = rep("mock", dev, st)
        a = rep("today", dev, st.split("__")[0])
        sb = "; ".join("%s %s" % (x[0], vec(x[1])) for x in b.get("small_buttons", [])) or "none"
        out.append("| %s | %s | %s | %s / %s | %s | %s |" % (st, boxes(a), boxes(b), n(b.get("min_text")), n(b.get("min_garamond")), ", ".join(b.get("text_sizes", [])), sb))
    out.append("")
    out.append("| Card | Numbers |\n|---|---|")
    for st in ("c31_hubris_armed", "c12_strike_choice", "c22_deal_choice", "c02_bite_armed", "d23_bite_armed", "d33_bite_armed", "x_two_line_hint", "x_two_line_hint__hintC", "b02_after_roll__hintC"):
        b = rep("mock", dev, st)
        keep = ["band_room", "hubris_fit_need", "hubris_fit_h", "hubris_rest_w", "hubris_fit_w", "strip_line_0_w", "strip_line_1_w", "strip_w", "strip_wrapped_lines", "choice_tiles", "choice_tile_h", "choice_row_w", "choice_room_w",
                "target_rows", "target_tile", "target_tile_widest_text", "target_head_shown", "hint_lines_past", "hint_lines_now", "hint_line_h", "hint_extra", "hint_h", "table_h", "felt_inner", "dice_gap_above", "dice_foot_gap", "band_short_by", "two_line_source", "today_hint"]
        out.append("| %s | %s |" % (st, "; ".join("%s %s" % (k, n(b[k]) if not isinstance(b[k], (str, list)) else b[k]) for k in keep if k in b)))
    out.append("")
txt = "\n".join(out)
open(os.path.join(ROOT, "numbers.md"), "w", encoding="utf-8").write(txt)
print("numbers.md written,", len(out), "lines")

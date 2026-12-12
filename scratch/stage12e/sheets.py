"""Stage 12e: today | mockup pairs at the device's pixels, a contact sheet per phone, and the numbers table.
python scratch/stage12e/sheets.py <build/main_screen/stage12e>   (reads today/shots_<dev>, mock/shots_<dev>)
"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = sys.argv[1]
DEVS = {"iphone": "iPhone 15/16 (393 x 852)", "iphone_max": "iPhone Max (440 x 956)"}
STATES = [
    ("b01_before_roll", "Turn, before the roll (3 dice)"),
    ("b02_after_roll", "Turn, after the roll (3 dice)"),
    ("c01_gluttony_turn", "After the roll, 5 dice"),
    ("b30_nine_dice", "After the roll, 9 dice"),
    ("d22_after_roll", "2 players, after the roll"),
    ("d32_after_roll", "3 players, after the roll"),
    ("b20_fall_into_purgatory", "Purgatory"),
    ("b11_final_after_roll", "Final round"),
    ("x_two_line_hint", "A two-line hint"),
    ("c31_hubris_armed", "Hubris armed (dice in view)"),
    ("c12_strike_choice", "Strike's choice (dice in view)"),
    ("c22_deal_choice", "Cut a Deal's choice (dice in view)"),
    ("c02_bite_armed", "Bite's targets (dice in view)"),
    ("d23_bite_armed", "Bite's target, 2 players"),
    ("d33_bite_armed", "Bite's targets, 3 players"),
    ("b04_sin_card", "Sin card"),
    ("a21_pick_rules_sheet", "Sin pick's rules sheet"),
    ("b03b_ledger_card", "Ledger card"),
    ("b06_log", "Match log"),
    ("b09_pass_next", "Pass page"),
    ("b04a_seat_card", "Seat card"),
    ("a02_test_notes_top", "Test notes"),
]
# option renders: (file, title, the pictures left to right as (folder, state, label))
OPTS = [
    ("opt_line_under_felt", "The line under the felt", [("mock", "b02_after_roll__hintA", "A: what just happened"), ("mock", "b02_after_roll", "B: what to do next (today's hint)"), ("mock", "b02_after_roll__hintC", "C: both")]),
    ("opt_line_two_line_hint", "Option C when the hint takes two lines", [("today", "x_two_line_hint", "0.37.0 today"), ("mock", "x_two_line_hint", "B: the hint alone"), ("mock", "x_two_line_hint__hintC", "C: both (the felt gives the height)")]),
    ("opt_total", "Where the total goes", [("today", "b02_after_roll", "0.37.0 today: pill under the number"), ("mock", "b02_after_roll", "Right section of the bar"), ("mock", "b02_after_roll__under", "Under the number in the bar")]),
    ("opt_ribbon", "The YOUR TURN ribbon in an 84 pt column", [("mock", "b02_after_roll__ribboncaps", "One line of capitals: past the column"), ("mock", "b02_after_roll", "Today's words, Garamond 16: fits"), ("mock", "b02_after_roll__ribbon2", "Capitals on two lines: fits")]),
    ("opt_frame_5_dice", "The metal frame and five dice", [("today", "c01_gluttony_turn", "0.37.0 today"), ("mock", "c01_gluttony_turn", "Frame 9 pt: dice 49, 32 margins"), ("mock", "c01_gluttony_turn__frame12", "Frame 12 pt: dice 49, margins give 3")]),
    ("opt_frame_9_dice", "The metal frame and nine dice", [("today", "b30_nine_dice", "0.37.0 today"), ("mock", "b30_nine_dice", "Frame 9 pt"), ("mock", "b30_nine_dice__frame12", "Frame 12 pt")]),
    ("opt_card_hubris", "Hubris: today, the dice in view, the big card", [("today", "c31_hubris_armed", "0.37.0 today (covers the dice slots)"), ("mock", "c31_hubris_armed", "Best fit with the slots in view"), ("mock", "c31_hubris_armed__cover", "Big card (covers the slots)")]),
    ("opt_card_strike", "Strike's choice: today, the dice in view, the big card", [("today", "c12_strike_choice", "0.37.0 today (dice in view)"), ("mock", "c12_strike_choice", "In the band, dice in view"), ("mock", "c12_strike_choice__cover", "Big tiles (cover the dice)")]),
    ("opt_card_bite", "Bite's targets: today, the dice in view, the big card", [("today", "c02_bite_armed", "0.37.0 today (covers the dice)"), ("mock", "c02_bite_armed", "Tiles in the band, dice in view"), ("mock", "c02_bite_armed__cover", "Framed rows (cover the dice)")]),
]
FONT = "C:/Windows/Fonts/arial.ttf"


def font(n):
    try:
        return ImageFont.truetype(FONT, n)
    except OSError:
        return ImageFont.load_default()


def row(title, pics, out):
    """pics: [(path, label)] side by side at the device's pixels under a title."""
    ims = [Image.open(p).convert("RGB") for p, _ in pics]
    gap, head = 40, 120
    W = sum(i.width for i in ims) + gap * (len(ims) - 1)
    im = Image.new("RGB", (W, ims[0].height + head), (18, 14, 16))
    d = ImageDraw.Draw(im)
    d.text((20, 14), title, fill=(240, 230, 210), font=font(44))
    x = 0
    for i, (_, lab) in zip(ims, pics):
        d.text((x + 20, 70), lab, fill=(200, 190, 170), font=font(36))
        im.paste(i, (x, head))
        x += i.width + gap
    im.save(out)
    return im


def sheet(thumbs, out, cols):
    tw = max(t.width for t in thumbs)
    th = max(t.height for t in thumbs)
    sh = Image.new("RGB", (cols * (tw + 10), ((len(thumbs) + cols - 1) // cols) * (th + 10)), (10, 8, 9))
    for k, t in enumerate(thumbs):
        sh.paste(t, ((k % cols) * (tw + 10), (k // cols) * (th + 10)))
    sh.save(out)


def main():
    rows = []
    for dev, devname in DEVS.items():
        od = os.path.join(ROOT, dev)
        os.makedirs(od, exist_ok=True)
        thumbs = []
        f = lambda folder, st: os.path.join(ROOT, folder, "shots_" + dev, st + ".png")
        for st, label in STATES:
            a, b = f("today", st), f("mock", st)
            if not (os.path.exists(a) and os.path.exists(b)):
                print("missing", dev, st)
                continue
            im = row("%s  |  %s" % (label, devname), [(a, "0.37.0 today"), (b, "Mockup")], os.path.join(od, "pair_%s.png" % st))
            thumbs.append(im.resize((im.width // 4, im.height // 4), Image.LANCZOS))
        sheet(thumbs, os.path.join(ROOT, "contact_%s.png" % dev), 4)
        thumbs = []
        for name, title, pics in OPTS:
            ps = [(f(folder, st), lab) for folder, st, lab in pics]
            if not all(os.path.exists(p) for p, _ in ps):
                print("missing", dev, name)
                continue
            im = row("%s  |  %s" % (title, devname), ps, os.path.join(od, "%s.png" % name))
            thumbs.append(im.resize((im.width // 4, im.height // 4), Image.LANCZOS))
        sheet(thumbs, os.path.join(ROOT, "contact_options_%s.png" % dev), 3)
        for folder in ("mock", "today"):
            for rep in sorted(os.listdir(os.path.join(ROOT, folder, "shots_" + dev))):
                if rep.endswith(".report.json"):
                    rows.append((dev, folder, rep[:-12], json.load(open(os.path.join(ROOT, folder, "shots_" + dev, rep)))))
    with open(os.path.join(ROOT, "numbers_raw.json"), "w") as fh:
        json.dump([list(r) for r in rows], fh, indent=1)
    print("pairs and sheets written;", len(rows), "reports")


main()

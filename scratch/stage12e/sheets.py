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
    ("b20_fall_into_purgatory", "Purgatory"),
    ("b11_final_after_roll", "Final round"),
    ("b04_sin_card", "Sin card"),
    ("a21_pick_rules_sheet", "Sin pick's rules sheet"),
    ("b03b_ledger_card", "Ledger card"),
    ("b06_log", "Match log"),
    ("b09_pass_next", "Pass page"),
    ("c31_hubris_armed", "Hubris armed"),
    ("c12_strike_choice", "Strike's choice card"),
    ("c02_bite_armed", "Bite's target card"),
    ("b04a_seat_card", "Seat card"),
    ("a02_test_notes_top", "Test notes"),
]
OPTS = [("b02_after_roll__hintA", "Line option A: what just happened"), ("b02_after_roll__hintC", "Line option C: both"),
        ("b02_after_roll__under", "Total option: under the number")]
FONT = "C:/Windows/Fonts/arial.ttf"


def font(n):
    try:
        return ImageFont.truetype(FONT, n)
    except OSError:
        return ImageFont.load_default()


def pair(dev, a, b, la, lb, title, out):
    A = Image.open(a).convert("RGB")
    B = Image.open(b).convert("RGB")
    gap, head = 40, 120
    W = A.width + B.width + gap
    im = Image.new("RGB", (W, A.height + head), (18, 14, 16))
    d = ImageDraw.Draw(im)
    d.text((20, 14), title, fill=(240, 230, 210), font=font(44))
    d.text((20, 70), la, fill=(200, 190, 170), font=font(36))
    d.text((A.width + gap + 20, 70), lb, fill=(200, 190, 170), font=font(36))
    im.paste(A, (0, head))
    im.paste(B, (A.width + gap, head))
    im.save(out)
    return im


def main():
    rows = []
    for dev, devname in DEVS.items():
        od = os.path.join(ROOT, dev)
        os.makedirs(od, exist_ok=True)
        thumbs = []
        for st, label in STATES + OPTS:
            base = st.split("__")[0]
            a = os.path.join(ROOT, "today", "shots_" + dev, base + ".png")
            b = os.path.join(ROOT, "mock", "shots_" + dev, st + ".png")
            if not (os.path.exists(a) and os.path.exists(b)):
                print("missing", dev, st)
                continue
            im = pair(dev, a, b, "0.37.0 today", "Mockup", "%s  |  %s" % (label, devname), os.path.join(od, "pair_%s.png" % st))
            thumbs.append(im.resize((im.width // 4, im.height // 4), Image.LANCZOS))
            rep = os.path.join(ROOT, "mock", "shots_" + dev, st + ".report.json")
            if os.path.exists(rep) and "__" not in st:
                rows.append((dev, st, json.load(open(rep))))
        cols = 4
        tw, th = thumbs[0].size
        sheet = Image.new("RGB", (cols * (tw + 10), ((len(thumbs) + cols - 1) // cols) * (th + 10)), (10, 8, 9))
        for k, t in enumerate(thumbs):
            sheet.paste(t, ((k % cols) * (tw + 10), (k // cols) * (th + 10)))
        sheet.save(os.path.join(ROOT, "contact_%s.png" % dev))
    with open(os.path.join(ROOT, "numbers_raw.json"), "w") as f:
        json.dump([[r[0], r[1], r[2]] for r in rows], f, indent=1)
    print("pairs and sheets written;", len(rows), "reports")


main()

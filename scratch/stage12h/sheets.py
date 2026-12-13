"""Stage 12h: side-by-side sheets of the Settings mockups (1:1, the device's own pixels), one per phone and state,
and the before | after pairs and contact sheets of the audit states for the handoff.
python scratch/stage12h/sheets.py settings | pairs"""
import sys, os
from PIL import Image, ImageDraw, ImageFont
B = "build/main_screen/stage12h"

def label(im, text):
    d = ImageDraw.Draw(im)
    try:
        f = ImageFont.truetype("arial.ttf", 44)
    except OSError:
        f = ImageFont.load_default()
    d.rectangle((0, 0, 40 + 26 * len(text), 64), fill=(0, 0, 0))
    d.text((16, 8), text, fill=(255, 255, 255), font=f)

def row(paths, names, out, gap=24):
    ims = [Image.open(p).convert("RGB") for p in paths]
    w = sum(i.width for i in ims) + gap * (len(ims) - 1)
    h = max(i.height for i in ims)
    sheet = Image.new("RGB", (w, h), (40, 40, 40))
    x = 0
    for im, n in zip(ims, names):
        im = im.copy()
        label(im, n)
        sheet.paste(im, (x, 0))
        x += im.width + gap
    sheet.save(out)
    print(out, sheet.size)

def settings():
    for dev in ["iphone", "iphone_max"]:
        d = f"{B}/settings_{dev}"
        for st in ["settings", "menu"]:
            row([f"{d}/{m}_{st}.png" for m in "ABC"], [f"{m}: {st}" for m in "ABC"], f"{B}/settings_{st}_{dev}.png")

PAIRS = ["c11_strike_armed", "c11a_strike_armed_2p", "c11b_strike_armed_3p", "c41_spark_out_of_turn_armed", "c31_hubris_armed",
         "c02_bite_armed", "c12_strike_choice", "c22_deal_choice", "c05_feast_confirm", "b05_menu", "d25_menu", "d35_menu",
         "b08_confirm_restart", "b06_confirm_main"]

def pairs():
    for dev in ["iphone", "iphone_max"]:
        before = f"build/main_screen/stage12g/final/shots_{dev}"
        after = f"{B}/shots_{dev}"
        out = f"{B}/pairs_{dev}"
        os.makedirs(out, exist_ok=True)
        extra = [f[:-4] for f in os.listdir(after) if f.endswith(".png") and ("charm" in f and "armed" in f or "deal_armed" in f or "aura" in f and "armed" in f)]
        names = PAIRS + sorted(set(extra) - set(PAIRS))
        thumbs = []
        for n in names:
            a = f"{after}/{n}.png"
            if not os.path.exists(a):
                print("no after", dev, n)
                continue
            b = f"{before}/{n}.png"
            if not os.path.exists(b):
                b = f"{before}/b06_log.png" if n == "b06_confirm_main" else None
            if b and os.path.exists(b):
                row([b, a], ["before 12g", "after 12h"], f"{out}/{n}.png")
            else:
                row([a], ["after 12h (no before)"], f"{out}/{n}.png")
            t = Image.open(a).convert("RGB")
            t = t.resize((t.width // 4, t.height // 4))
            label(t, n[:22])
            thumbs.append(t)
        cols = 6
        tw, th = thumbs[0].size
        sheet = Image.new("RGB", (cols * tw, ((len(thumbs) + cols - 1) // cols) * th), (40, 40, 40))
        for i, t in enumerate(thumbs):
            sheet.paste(t, ((i % cols) * tw, (i // cols) * th))
        sheet.save(f"{B}/sheet_{dev}.png")
        print("sheet", dev, len(thumbs))

{"settings": settings, "pairs": pairs}[sys.argv[1]]()

"""Stage 11d3c evidence beyond tools/moment_strips.py: the awakening's card with motion off (one still), the hit on the
turn player's own seat (a strip, T from the Spark's tap), and the awakening's card leaving (a strip from the clip frames).
python tools/moment_extra.py build/main_screen/stage11d3c"""
import os, shutil, sys
from PIL import Image, ImageDraw, ImageFont

base = sys.argv[1]
fr = os.path.join(base, "frames")
try:
    F = ImageFont.truetype("arial.ttf", 40)
except OSError:
    F = ImageFont.load_default()


def strip(cells, out, scale=2):
    w, h = Image.open(cells[0][1]).size
    cw, ch, lab = w // scale, h // scale, 60
    sheet = Image.new("RGB", (cw * len(cells), ch + lab), (245, 245, 245))
    d = ImageDraw.Draw(sheet)
    for i, (label, p) in enumerate(cells):
        d.text((i * cw + 10, 8), label, fill=(0, 0, 0), font=F)
        sheet.paste(Image.open(p).convert("RGB").resize((cw, ch), Image.LANCZOS), (i * cw, lab))
    sheet.save(out)
    print("wrote", out)


for dev in ["iphone", "iphone_max"]:
    src = os.path.join(fr, "awaken_still_%s" % dev, "003.png")
    if os.path.exists(src):
        shutil.copy(src, os.path.join(base, "still_awaken_motion_off_%s.png" % dev))
        print("wrote still_awaken_motion_off_%s.png" % dev)
    hd = os.path.join(fr, "hit_own_%s" % dev)
    if os.path.isdir(hd):
        cells = [("built %.2f s" % t, os.path.join(hd, "%03d.png" % int(round(t * 30)))) for t in [0.0, 0.3, 0.5, 0.7, 1.0, 1.5]]
        strip([c for c in cells if os.path.exists(c[1])], os.path.join(base, "strip_hit_own_%s.png" % dev))
    ad = os.path.join(fr, "awaken_%s_all" % dev)
    if os.path.isdir(ad):
        # the tap on the card is at 3.4 s (tools/moment_shots.gd): from just before it to the board back
        ks = [101, 102, 104, 106, 108, 110, 112, 115]
        cells = [("T %.2f s" % (k / 30.0), os.path.join(ad, "%03d.png" % k)) for k in ks]
        strip([c for c in cells if os.path.exists(c[1])], os.path.join(base, "strip_awaken_leave_%s.png" % dev), scale=1)

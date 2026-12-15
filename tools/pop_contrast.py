"""0.38.0d part 2: each whole pop's words against what is under their glyphs, frame by frame.

python tools/pop_contrast.py build/main_screen/build038d/sweep/pops [min=4.5]
Reads every <device>/<state>/measure.txt written by tools/pop_strips.gd measure=1. For each pop shown whole
(its words at full strength): the glyph pixels are where the frame differs from its _bg twin (the words hidden, the
puff kept); the background is the bg frame's pixels there, and its 95th percentile luminance is set against the
words' own color (WCAG relative luminance). Prints the worst frame of every pop and NOT MET under min.
"""
import sys, os
sys.stdout.reconfigure(encoding="utf-8")
from PIL import Image, ImageChops
import numpy as np


def lum(rgb):
    c = rgb / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return 0.2126 * c[..., 0] + 0.7152 * c[..., 1] + 0.0722 * c[..., 2]


def main():
    root = sys.argv[1]
    want = 4.5
    for a in sys.argv[2:]:
        if a.startswith("min="):
            want = float(a[4:])
    bad = 0
    for dev in sorted(os.listdir(root)):
        for state in sorted(os.listdir(os.path.join(root, dev))) if os.path.isdir(os.path.join(root, dev)) else []:
            d = os.path.join(root, dev, state)
            m = os.path.join(d, "measure.txt")
            if not os.path.isfile(m):
                continue
            worst = {}
            for line in open(m, encoding="utf-8"):
                f = line.split()
                if len(f) < 8:
                    continue
                fr, kind, words = f[0], f[1], f[2]
                x, y, w, h = map(int, f[3:7])
                col = np.array([int(f[7][i:i + 2], 16) for i in (0, 2, 4)], float)
                img = np.asarray(Image.open(os.path.join(d, fr + ".png")).convert("RGB"), float)[y:y + h, x:x + w]
                bg = np.asarray(Image.open(os.path.join(d, fr + "_bg.png")).convert("RGB"), float)[y:y + h, x:x + w]
                glyph = np.abs(img - bg).sum(axis=2) > 60
                if glyph.sum() < 10:
                    continue
                lb = np.percentile(lum(bg[glyph]), 95)
                lt = lum(col)
                cr = (max(lt, lb) + 0.05) / (min(lt, lb) + 0.05)
                key = (kind, words)
                if key not in worst or cr < worst[key][0]:
                    worst[key] = (cr, fr, lb)
            for (kind, words), (cr, fr, lb) in sorted(worst.items()):
                flag = "" if cr >= want else "  NOT MET"
                bad += flag != ""
                print("%s %s %s %s: worst %.2f : 1 at frame %s (background L %.3f under the glyphs, 95th pct)%s" % (dev, state, kind, words, cr, fr, lb, flag))
    print("NOT MET: %d" % bad if bad else "all met (%.1f : 1)" % want)


main()

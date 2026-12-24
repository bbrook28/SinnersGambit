"""Contrast of every text on the Sin pick (picker v2), from engine frames: the frame with all text, and for each text the
frame with only that text hidden (tools/picker_shots.gd). python tools/picker_contrast.py <its contrast folder>. Coverage per pixel = projection of (with - bare) on
(ink - bare); glyph faces = coverage > 0.63 (160/255, as the Part 2 mockup's mask); ring = 2 pt around the glyphs.
WCAG ratio of the faces' mean luminance against: the ring's mean, the ring's brightest twentieth, what is under the
faces (mean) and its brightest pixel. Also the largest change outside the text's rect (should be 0: only the text moved)."""
import json, sys, os
import numpy as np
from PIL import Image, ImageFilter

D = sys.argv[1]
def lin(c): c = c / 255.0; return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def L(rgb): return 0.2126 * lin(rgb[..., 0]) + 0.7152 * lin(rgb[..., 1]) + 0.0722 * lin(rgb[..., 2])
def ratio(a, b): a, b = max(a, b), min(a, b); return (a + 0.05) / (b + 0.05)

out = []
for js in sorted(f for f in os.listdir(D) if f.endswith(".json")):
    j = json.load(open(os.path.join(D, js)))
    W = np.asarray(Image.open(os.path.join(D, j["with"])).convert("RGB")).astype(float)
    ringpx = int(round(2 * j["pt_px"]))
    out.append(f"{js[:-5]}  (1 pt = {j['pt_px']:.2f} px; ring {ringpx} px)")
    for name, t in j["texts"].items():
        B = np.asarray(Image.open(os.path.join(D, t["bare"])).convert("RGB")).astype(float)
        x, y, w, h = [int(round(v)) for v in t["rect"]]
        m = ringpx + 2
        x0, y0, x1, y1 = max(0, x - m), max(0, y - m), min(W.shape[1], x + w + m), min(W.shape[0], y + h + m)
        diff = np.abs(W - B).max(-1)
        outside = diff.copy(); outside[y0:y1, x0:x1] = 0
        ink = np.array(t["ink"], float)
        Wc, Bc = W[y0:y1, x0:x1], B[y0:y1, x0:x1]
        v = ink - Bc
        cov = np.clip(((Wc - Bc) * v).sum(-1) / np.maximum((v * v).sum(-1), 1.0), 0, 1)
        glyph = cov > 0.05
        faces = cov > 0.63
        if faces.sum() < 10:
            out.append(f"  {name:38s} no glyph faces found ({faces.sum()} px)"); continue
        dil = np.asarray(Image.fromarray((glyph * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(2 * ringpx + 1))) > 0
        ring = dil & ~glyph
        fl = L(Wc[faces]).mean(); rl = L(Wc[ring]); ul = L(Bc[faces])
        if fl >= rl.mean():
            worst = np.sort(rl)[int(len(rl) * 0.95)]; ub = ul.max()
        else:
            worst = np.sort(rl)[int(len(rl) * 0.05)]; ub = ul.min()
        a = (ratio(fl, rl.mean()), ratio(fl, worst), ratio(fl, ul.mean()), ratio(fl, ub))
        ok = "4.5 met" if min(a[0], a[2]) >= 4.5 else "4.5 NOT MET"
        out.append(f"  {name:38s} ring mean {a[0]:5.1f}   ring worst twentieth {a[1]:5.1f}   under mean {a[2]:5.1f}   under brightest {a[3]:5.1f}   {ok}   (\"{t['text']}\"; faces {faces.sum()} px; change outside rect {outside.max():.0f})")
open(os.path.join(D, "contrast.txt"), "w", encoding="utf-8").write("\n".join(out) + "\n")
print("\n".join(out))

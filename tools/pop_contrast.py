"""0.38.0d part 5: each whole pop's outline, frame by frame (Ben's card "A: outlined, no backing (Recommended)").

python tools/pop_contrast.py build/main_screen/build038d/sweep/pops [min=4.5]
Reads every <device>/<state>/measure.txt written by tools/pop_strips.gd measure=1. For each pop shown whole, in a box
round its label grown to hold its outline and shadow:
  - the pop's pixels are where the frame differs from its _bg twin (the pop hidden: number, outline and shadow);
  - fill: the pop's pixels nearest its fill color; outline: those nearest its outline color (WCAG relative luminance,
    from the pixels' medians, so what is drawn is what is measured);
  - edge: the outline pixels on the pop's outer edge (outline pixels next to a pixel that is not the pop's fill or
    outline), against the 95th percentile luminance of the _bg frame under the pop's whole drawing;
  - the outline's drawn width a side: the median distance from the fill to the outline's outer edge, taken only where
    that edge meets art lighter than the outline (over dark art the outline cannot be told from it), against the width
    measure.txt expects; OUTLINE OFF if they differ by more than 1.5 px (the Label outline_size / 4 rule, measured on
    Godot 4.7.2, no longer holds).
Also: the fill against the same background, and the separation, the higher of edge : background and fill : background
in each frame (over dark art a near-black outline cannot stand out from it, and the light fill carries the number; over
light art the outline does). Each pop's worst frame of each is printed.
Marks (min): fill : outline, and the separation. The edge : background mark as written in part 5's prompt is printed
too and flagged "edge mark missed" where it is under min, so its misses are seen; they are counted apart.
"""
import sys, os
sys.stdout.reconfigure(encoding="utf-8")
from PIL import Image
import numpy as np
from scipy import ndimage


def lum(rgb):
    c = np.asarray(rgb, float) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return 0.2126 * c[..., 0] + 0.7152 * c[..., 1] + 0.0722 * c[..., 2]


def ratio(a, b):
    return (max(a, b) + 0.05) / (min(a, b) + 0.05)


def hexcol(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


def main():
    root = sys.argv[1]
    want = 4.5
    for a in sys.argv[2:]:
        if a.startswith("min="):
            want = float(a[4:])
    bad = 0
    off = 0
    edge_miss = 0
    rows = 0
    for dev in sorted(os.listdir(root)):
        ddir = os.path.join(root, dev)
        if not os.path.isdir(ddir):
            continue
        for state in sorted(os.listdir(ddir)):
            d = os.path.join(ddir, state)
            m = os.path.join(d, "measure.txt")
            if not os.path.isfile(m):
                continue
            worst = {}
            for line in open(m, encoding="utf-8"):
                f = line.split()
                if len(f) < 10:
                    continue
                fr, kind, words = f[0], f[1], f[2]
                x, y, w, h = map(int, f[3:7])
                fill_c, out_c, ol_px = hexcol(f[7]), hexcol(f[8]), float(f[9])
                g = int(ol_px * 3 + 30)   # room for the outline and the shadow (its drop and blur) round the box
                img = np.asarray(Image.open(os.path.join(d, fr + ".png")).convert("RGB"), float)
                bg = np.asarray(Image.open(os.path.join(d, fr + "_bg.png")).convert("RGB"), float)
                y0, y1, x0, x1 = max(0, y - g), min(img.shape[0], y + h + g), max(0, x - g), min(img.shape[1], x + w + g)
                img, bg = img[y0:y1, x0:x1], bg[y0:y1, x0:x1]
                pop = np.abs(img - bg).sum(axis=2) > 24
                if pop.sum() < 20:
                    continue
                df = np.linalg.norm(img - fill_c, axis=2)
                do = np.linalg.norm(img - out_c, axis=2)
                fill = pop & (df < 60) & (df < do)
                outl = (do < 40) & (do <= df) & ndimage.binary_dilation(fill, iterations=int(ol_px) + 3)
                if fill.sum() < 10 or outl.sum() < 10:
                    continue
                lf = lum(np.median(img[fill], axis=0))
                lo = lum(np.median(img[outl], axis=0))
                drawn = ndimage.binary_dilation(fill | outl, iterations=1)
                edge = outl & ndimage.binary_dilation(~(fill | outl), iterations=1)
                le = lum(np.median(img[edge], axis=0)) if edge.sum() else lo
                under = ndimage.binary_dilation(pop, iterations=2)
                lb = float(np.percentile(lum(bg[under]), 95))
                c_fo = ratio(lf, lo)
                c_eb = ratio(le, lb)
                c_fb = ratio(lf, lb)
                sep = max(c_eb, c_fb)
                # the width: from the fill (its anti-aliased rim included) to the outline's outer edge, where the pixel
                # just outside is clearly lighter than the outline
                core = pop & (df < 110) & (df < do)
                dist = ndimage.distance_transform_edt(~core)
                light = lum(img) > lo + 0.02
                outside = light & ~outl & ~ndimage.binary_dilation(core, iterations=2)   # lighter art past the ring, not the fill
                clear_edge = outl & ndimage.binary_dilation(outside, iterations=1)
                width = float(np.median(dist[clear_edge])) if clear_edge.sum() >= 8 else ol_px
                key = (kind, words)
                prev = worst.get(key)
                cur = {"fo": (c_fo, fr), "eb": (c_eb, fr, lb), "fb": (c_fb, fr), "sep": (sep, fr), "w": (width, ol_px, fr)}
                if prev is None:
                    worst[key] = cur
                else:
                    for k in ("fo", "eb", "fb", "sep"):
                        if cur[k][0] < prev[k][0]:
                            prev[k] = cur[k]
                if abs(width - ol_px) > 1.5:
                    off += 1
                    print("%s %s %s %s frame %s: OUTLINE OFF, drawn %.1f px a side, expected %.1f" % (dev, state, kind, words, fr, width, ol_px))
            for (kind, words), r in sorted(worst.items()):
                rows += 1
                flag = ""
                if r["fo"][0] < want:
                    flag += "  NOT MET (fill : outline)"
                if r["sep"][0] < want:
                    flag += "  NOT MET (separation)"
                bad += flag != ""
                if r["eb"][0] < want:
                    flag += "  (edge mark missed)"
                    edge_miss += 1
                print("%s %s %s %s: fill : outline %.2f (frame %s); separation %.2f (frame %s); edge : background %.2f (frame %s, background L %.3f, 95th pct); fill : background %.2f (frame %s); outline %.1f px a side (expected %.1f)%s"
                      % (dev, state, kind, words, r["fo"][0], r["fo"][1], r["sep"][0], r["sep"][1], r["eb"][0], r["eb"][1], r["eb"][2], r["fb"][0], r["fb"][1], r["w"][0], r["w"][1], flag))
    print("pops measured: %d; NOT MET: %d; OUTLINE OFF frames: %d; edge mark missed: %d" % (rows, bad, off, edge_miss))


main()

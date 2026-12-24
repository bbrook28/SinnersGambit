"""0.38.0d parts 5 and 6: each whole pop's readability and placement, frame by frame (Ben's card "A: outlined, no backing
(Recommended)"; part 6: chat's correction 2 and Ben's "its also not centered").

python tools/pop_contrast.py build/main_screen/build038d/sweep/pops [min=4.5]
Reads every <device>/<state>/measure.txt written by tools/pop_strips.gd measure=1. For each pop shown whole, in a box
round its label grown to hold its outline and shadow:
  - the pop's pixels are where the frame differs from its _bg twin (the pop hidden: number, outline and shadow);
  - fill: the pop's pixels nearest its fill color; outline: those nearest its outline color (WCAG relative luminance,
    from the pixels' medians, so what is drawn is what is measured);
  - the mark (min, 4.5 : 1): the fill against its own outline, on every whole pop on every phone. Part 6: the outline's
    outer edge against the art under it is not measured (part 5's prompt asked for it by mistake: a near-black edge on
    dark felt can never pass it, and it says nothing about reading the number);
  - the outline's drawn width a side: the median distance from the fill to the outline's outer edge, against the width
    measure.txt expects; OUTLINE OFF if they differ by more than 1.5 px (the Label outline_size / 4 rule, measured on
    Godot 4.7.2, no longer holds). Session #21: the edge is where the pop stops covering the art (frame against its _bg
    twin) at least halfway between the shadow's strength (POP_SHADOW_ALPHA, read from ui/table_screen.gd) and opaque,
    read only where the art differs enough from the outline color; a frame where it can't be read is listed and
    counted ("width not read"), never passed silently;
  - part 6, the centering on the drawn pixels: where measure.txt gives the source's middle (a pop holding on its source,
    a matching pop's plate across), the middle of the drawn fill's box (the number's ink, sign included) against it;
    OFF CENTER if more than 3 px (1 pt) either way. An outside check on the game's own placement (_pop_place). Part 7:
    the fill's own pixels inside the label's box only (an earlier version took every changed pixel, embers included);
  - part 7, a matching pop over its plate: its drawing's lowest pixel (shadow included, any change from the _bg twin
    over 6 in the label's columns) against the plate's drawn top (its seat panel's rim, from measure.txt); OVER RIM if
    it reaches it.
  - session #24, every pop measure.txt lists is accounted for: one with no measured frame (each frame the same as its
    _bg twin, or too few fill or outline pixels) prints NOT MEASURED and counts in the summary's "NOT MEASURED: N".
    Test: python tools/pop_contrast_test.py.
"""
import sys, os, re, glob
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


def shadow_alpha():
    """POP_SHADOW_ALPHA from the table screen (the shadow's strength where it is whole); stops loudly if not found.
    #46: the table screen is ui/table_screen.gd plus the ui/table/*.gd files it extends (the split), so all are read."""
    ui = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "ui")
    srcs = [os.path.join(ui, "table_screen.gd")] + sorted(glob.glob(os.path.join(ui, "table", "*.gd")))
    text = "\n".join(open(s, encoding="utf-8").read() for s in srcs)
    m = re.search(r"POP_SHADOW_ALPHA\s*:?=\s*([0-9.]+)", text)
    if not m:
        sys.exit("pop_contrast: POP_SHADOW_ALPHA not found in ui/table_screen.gd or ui/table/; the outline's opacity cut needs it")
    a = float(m.group(1))
    if not 0.0 < a < 0.95:
        sys.exit("pop_contrast: POP_SHADOW_ALPHA %.2f leaves no room between the shadow and the opaque outline" % a)
    return a


OPAQUE = (1.0 + shadow_alpha()) / 2.0   # above the shadow at its strongest, below the opaque outline
# Session #21, a judgment from the 0.38.0e sweep's 528 measured frames: every reading off by more than 1.5 px rested on
# 1.3% or less of the outline's edge (flight frames over dark felt, where the art is as dark as the outline), every
# reading from 1.4% up was within 1.4 px. 2% is the line; a frame under it is listed as "width not read".
EDGE_SHARE = 0.02


def main():
    root = sys.argv[1]
    want = 4.5
    for a in sys.argv[2:]:
        if a.startswith("min="):
            want = float(a[4:])
    bad = 0
    off = 0
    off_center = 0
    centered = 0
    rows = 0
    over_rim = 0
    unread = 0
    unmeasured = 0
    rim_rows = []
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
            listed = []   # session #24: every pop measure.txt names, so one with no measured frame is reported, not dropped
            for line in open(m, encoding="utf-8"):
                f = line.split()
                if len(f) < 10:
                    continue
                fr, kind, words = f[0], f[1], f[2]
                if (kind, words) not in listed:
                    listed.append((kind, words))
                x, y, w, h = map(int, f[3:7])
                fill_c, out_c, ol_px = hexcol(f[7]), hexcol(f[8]), float(f[9])
                sx = float(f[10]) if len(f) > 10 and f[10] != "-" else None
                sy = float(f[11]) if len(f) > 11 and f[11] != "-" else None
                ptop = float(f[12]) if len(f) > 12 and f[12] != "-" else None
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
                c_fo = ratio(lf, lo)
                # the width: from the fill (its anti-aliased rim included) to the outline's outer edge. Session #21 (Ben's
                # card "Fix the tool (Rec.)"): the edge is found by opacity against the _bg twin, not by color. The
                # outline is opaque; the soft shadow round it is near-black too but at most POP_SHADOW_ALPHA strong, so
                # a color cut read shadow as outline or art as shadow (91 frames OUTLINE OFF in the 0.38.0e sweep, all
                # thinner than expected). Per pixel, how far it moved from the art (_bg) toward the outline color: 1 is
                # opaque outline; only where the art is far enough from that color for the move to be read.
                core = pop & (df < 110) & (df < do)
                dist = ndimage.distance_transform_edt(~core)
                span = out_c - bg
                n2 = (span ** 2).sum(axis=2)
                cover = ((img - bg) * span).sum(axis=2) / np.maximum(n2, 1.0)
                readable = np.sqrt(n2) > 60
                opaque = readable & (cover >= OPAQUE)
                past = readable & (cover < OPAQUE) & ~ndimage.binary_dilation(core, iterations=2)   # past the ring, not the fill
                clear_edge = opaque & ndimage.binary_dilation(past, iterations=1) & (dist < ol_px * 2.5)
                # enough of the edge to trust a median: EDGE_SHARE of the outline's whole outer edge (the ring of pixels at
                # its expected width), so the need scales with the pop's size on every phone
                ring = int(((dist >= ol_px - 0.5) & (dist < ol_px + 0.5)).sum())
                if clear_edge.sum() >= max(8, EDGE_SHARE * ring):
                    width = float(np.median(dist[clear_edge]))
                else:
                    width = ol_px
                    unread += 1
                    print("%s %s %s %s frame %s: outline width not read (art under it too close to the outline color)" % (dev, state, kind, words, fr))
                # the centering: the drawn fill's box (the biggest pieces of it: the number's glyphs, not stray pixels)
                dx = dy = None
                if sx is not None:
                    # the fill's own pixels (nearest the fill color, not the anti-aliased rim) inside the label's own
                    # box only: the glyphs are drawn there, and other motion in the frame (embers near a token, a
                    # token's dimmed words) differs from the _bg twin outside it. Part 7: an earlier version took every
                    # changed pixel round the box, and Strike's embers stretched b03's box to x 662 to 1043.
                    inbox = np.zeros_like(fill)
                    inbox[max(0, y - y0):max(0, y - y0 + h), max(0, x - x0):max(0, x - x0 + w)] = True
                    lab, n = ndimage.label(fill & inbox)
                    if n:
                        sizes = ndimage.sum(fill & inbox, lab, range(1, n + 1))
                        keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 0.05 * sizes.max()])
                        ys, xs = np.nonzero(keep)
                        cx = x0 + (xs.min() + xs.max() + 1) / 2.0
                        cy = y0 + (ys.min() + ys.max() + 1) / 2.0
                        dx = cx - sx
                        dy = (cy - sy) if sy is not None else None
                        miss = abs(dx) > 3.0 or (dy is not None and abs(dy) > 3.0)
                        centered += 1
                        if miss:
                            off_center += 1
                            print("%s %s %s %s frame %s: OFF CENTER, the drawn number's middle %+.1f px across, %s down from its source's"
                                  % (dev, state, kind, words, fr, dx, ("%+.1f px" % dy) if dy is not None else "-"))
                # part 7, a matching pop over its plate: the lowest pixel of its whole drawing (any change from the _bg
                # twin in the label's columns, the faint shadow included) against the plate's drawn top (its seat
                # panel's rim); OVER RIM if it reaches the rim's row or below
                if ptop is not None:
                    cols = np.zeros_like(pop)
                    cols[:, max(0, x - x0):max(0, x - x0 + w)] = True
                    faint = (np.abs(img - bg).sum(axis=2) > 6) & cols
                    ys = np.nonzero(faint.any(axis=1))[0]
                    if ys.size:
                        bottom = y0 + ys.max()
                        room = ptop - (bottom + 1)
                        rim_rows.append(room)
                        if room < 0:
                            over_rim += 1
                            print("%s %s %s %s frame %s: OVER RIM, the drawing's lowest pixel row %d, the plate's rim at %.1f (%.1f px over)"
                                  % (dev, state, kind, words, fr, bottom, ptop, -room))
                key = (kind, words)
                prev = worst.get(key)
                cur = {"fo": (c_fo, fr), "w": (width, ol_px, fr), "c": (dx, dy, fr)}
                if prev is None:
                    worst[key] = cur
                else:
                    if cur["fo"][0] < prev["fo"][0]:
                        prev["fo"] = cur["fo"]
                    if dx is not None and (prev["c"][0] is None or abs(dx) + abs(dy or 0.0) > abs(prev["c"][0]) + abs(prev["c"][1] or 0.0)):
                        prev["c"] = cur["c"]
                if abs(width - ol_px) > 1.5:
                    off += 1
                    print("%s %s %s %s frame %s: OUTLINE OFF, drawn %.1f px a side, expected %.1f" % (dev, state, kind, words, fr, width, ol_px))
            for (kind, words), r in sorted(worst.items()):
                rows += 1
                flag = ""
                if r["fo"][0] < want:
                    flag += "  NOT MET (fill : outline)"
                bad += flag != ""
                c = r["c"]
                cen = "not on its source in a measured frame" if c[0] is None else "worst %+.1f px across, %s down (frame %s)" % (c[0], ("%+.1f px" % c[1]) if c[1] is not None else "-", c[2])
                print("%s %s %s %s: fill : outline %.2f (frame %s); outline %.1f px a side (expected %.1f); centering %s%s"
                      % (dev, state, kind, words, r["fo"][0], r["fo"][1], r["w"][0], r["w"][1], cen, flag))
            # Session #24 (Ben's card "Make it say so (Recommended)"): a pop measure.txt lists but no frame of which could
            # be measured (every frame matched its _bg twin, or too few fill or outline pixels) is a failure, not a gap:
            # in the 0.38.0e sweep 4 such pops dropped out and the report said "pops measured: 60" with nothing wrong.
            for kind, words in listed:
                if (kind, words) not in worst:
                    unmeasured += 1
                    print("%s %s %s %s: NOT MEASURED, no frame of it could be measured (each frame the same as its _bg twin, or too few fill or outline pixels)"
                          % (dev, state, kind, words))
    print("outline opacity cut %.3f; outline width not read on %d frames" % (OPAQUE, unread))
    print("pops measured: %d; NOT MEASURED: %d; NOT MET: %d; OUTLINE OFF frames: %d; centering checked on %d frames, OFF CENTER: %d; plate pops' reach checked on %d frames, least room %s, OVER RIM: %d"
          % (rows, unmeasured, bad, off, centered, off_center, len(rim_rows), ("%.1f px" % min(rim_rows)) if rim_rows else "-", over_rim))


main()

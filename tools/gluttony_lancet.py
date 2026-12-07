"""The room's Gluttony lancet from the new Gluttony art (Stage 8h; Ben's card "Match the new one (Rec.)").

The room's back wall (ui/room.gd, the window_<sin>_glass slots) draws assets/art/runtime/sins/<sin>.png: a tall
pointed lancet, 226 x 760 here, in a gold frame with fleurs, its thick lead lines see-through (alpha 0, the dark behind
shows). The old Gluttony lancet still showed the chalice Gluttony of 2026-11-15. This makes a new one, with no
generated art (no SpriteCook):
- the frame, its fleurs and the see-through gap inside it: the old lancet's own pixels, kept as they are;
- inside it: the approved still (assets/art/runtime/sins/gluttony_window.png, 640 x 820, from
  build/art_pass/sins_live_v2/), its round arch set inside the lancet's pointed one at the width of the lancet's
  glass, so the face is about the size of its neighbors' faces;
- above the still's round arch (the lancet's pointed tip): the old lancet's own tracery there, turned from orange to the
  still's red;
- below the still (most of it in the lower part the room sinks to black from WINDOW_FADE, 0.42 of the height): the
  still's own plain red background glass, mirrored into a band and repeated down;
- the still's dark lead lines see-through, as the neighbors' are: alpha ramps from 0 at a value (the brightest channel)
  of LEAD_LO to 1 at LEAD_HI, measured so the see-through share of the glass is in the neighbors' range;
- its light matched to the neighbors': the glass's median value scaled to theirs (the room then dims every window
  alike, Room.WINDOW_DIM).
The old lancet is kept as gluttony_prev.png. Run from the repo root:  python tools/gluttony_lancet.py
It prints the measurements; it never touches any other Sin's lancet.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
SINS = ROOT / "assets/art/runtime/sins"
OLD = SINS / "gluttony.png"
PREV = SINS / "gluttony_prev.png"
STILL = SINS / "gluttony_window.png"
NEIGHBORS = ["envy", "greed", "pride", "sloth", "lust"]   # Wrath's lancet is kept bright on purpose: not a reference

FRAME_BAND = 13.0   # pixels from the lancet's outside: the gold frame (11) and the see-through gap inside it (2)
LEAD_LO, LEAD_HI = 30.0, 50.0
STILL_CROP = (16, 16, 624, 800)   # the still inside its own painted border (x0, y0, x1, y1)
STILL_ARCH_CY = 320.0             # the still's round arch: its center's y (and x 320), in the still's pixels
STILL_ARCH_R = 305.0              # ... and its radius, to the glass
STILL_DROP = 66                   # the still's arch center this far under the springing line: its face then sits where
                                  # the neighbors' faces do (about y 180 to 230 of 760), the old tracery above it
FILL_SRC = (110, 100, 215, 215)   # the still's plain red glass above its left shoulder, inside its arch (no fur, no face)


def value(a):
    return a[..., :3].max(-1)


def glass_stats(a):
    """[see-through share of the glass, median value of the opaque glass] inside the frame band."""
    op = a[..., 3] > 128
    filled = ndimage.binary_fill_holes(ndimage.binary_closing(op, iterations=4))
    inner = ndimage.distance_transform_edt(filled) > FRAME_BAND + 1
    return float((inner & ~op).sum() / inner.sum()), float(np.median(value(a)[inner & op]))


def main():
    src = PREV if PREV.exists() else OLD
    old = np.array(Image.open(src).convert("RGBA")).astype(np.float64)
    if not PREV.exists():
        Image.open(OLD).save(PREV)   # the old lancet, kept once
    h, w = old.shape[:2]
    op = old[..., 3] > 128
    filled = ndimage.binary_fill_holes(ndimage.binary_closing(op, iterations=4))
    dist = ndimage.distance_transform_edt(filled)
    inner = dist > FRAME_BAND
    # the glass's span on its straight sides: the median row's (a row at a side fleur reaches a little wider, where the
    # fleur's base is more than FRAME_BAND from the outside)
    lefts, rights = [], []
    for y in range(h // 2, h - 40):
        xs = np.where(inner[y])[0]
        if len(xs):
            lefts.append(xs.min())
            rights.append(xs.max() + 1)
    gx0, gx1 = int(np.median(lefts)), int(np.median(rights))
    gw = gx1 - gx0
    # the springing line: the first row where the glass is (nearly) its full straight width
    spring = next(y for y in range(h) if inner[y, gx0:gx1].sum() >= gw - 2)

    # the still, scaled so its glass is as wide as the lancet's, and its round arch's center on the springing line
    still = Image.open(STILL).convert("RGBA")
    crop = still.crop(STILL_CROP)
    k = gw / crop.width
    sw, sh = gw, int(round(crop.height * k))
    small = np.array(crop.resize((sw, sh), Image.LANCZOS)).astype(np.float64)
    top = int(round(spring + STILL_DROP - (STILL_ARCH_CY - STILL_CROP[1]) * k))
    cx = (320.0 - STILL_CROP[0]) * k
    cy = (STILL_ARCH_CY - STILL_CROP[1]) * k
    r = STILL_ARCH_R * k

    canvas = np.zeros_like(old)
    # the lower half: the still's plain red background glass (FILL_SRC), mirrored into a band as wide as the glass and
    # repeated down, every other copy flipped so no seam shows a step
    bx0, by0, bx1, by1 = FILL_SRC
    piece = np.array(still.crop((bx0, by0, bx1, by1)).resize((int(round((bx1 - bx0) * k)), int(round((by1 - by0) * k))), Image.LANCZOS)).astype(np.float64)
    band = np.concatenate([piece, piece[:, ::-1]], axis=1)
    reps = int(np.ceil(gw / band.shape[1]))
    band = np.concatenate([band] * reps, axis=1)[:, :gw]
    tile = np.concatenate([band, band[::-1]], axis=0)
    yy = top + sh
    while yy < h:
        n = min(tile.shape[0], h - yy)
        canvas[yy:yy + n, gx0:gx1] = tile[:n]
        yy += n
    # the still itself, inside its round arch only
    sy, sx = np.mgrid[0:sh, 0:sw]
    in_arch = (sy >= cy) | ((sx - cx) ** 2 + (sy - cy) ** 2 <= r * r)
    t0 = max(0, top)
    rows = slice(t0 - top, min(sh, h - top))
    region = canvas[t0:t0 + (rows.stop - rows.start), gx0:gx1]
    m = in_arch[rows]
    region[m] = small[rows][m]
    # the pointed tip above the round arch: the old lancet's tracery there, turned from its orange to the still's red
    tip = np.zeros((h, w), bool)
    for y in range(0, max(0, top) + int(np.ceil(cy)) + 1):
        for x in range(gx0, gx1):
            ly, lx = y - top, x - gx0
            if ly < cy and (lx - cx) ** 2 + (ly - cy) ** 2 > r * r:
                tip[y, x] = True
    tip &= dist > FRAME_BAND + 2   # not the frame's apex under the top fleur
    hsv_old = np.array(Image.fromarray(old.astype(np.uint8)).convert("RGB").convert("HSV")).astype(np.float64)
    hsv_old[..., 0] = np.clip(hsv_old[..., 0] - 14.0, 0, 255)   # orange (about 25 of 255) to the still's red (about 5)
    hsv_old[..., 1] = np.clip(hsv_old[..., 1] * 1.05, 0, 255)
    red_old = np.array(Image.fromarray(hsv_old.astype(np.uint8), "HSV").convert("RGB")).astype(np.float64)
    canvas[tip, :3] = red_old[tip]
    canvas[tip, 3] = old[tip, 3]   # the old tracery's own leads stay see-through

    # the still's leads see-through (not the tracery's: its alpha is the old lancet's)
    v = value(canvas)
    lead_a = np.clip((v - LEAD_LO) / (LEAD_HI - LEAD_LO), 0.0, 1.0) * 255.0
    ours = inner & ~tip
    canvas[ours, 3] = np.minimum(canvas[ours, 3], lead_a[ours])

    # the light: the opaque glass's median value to the neighbors'
    neigh = [glass_stats(np.array(Image.open(SINS / f"{n}.png").convert("RGBA")).astype(np.float64)) for n in NEIGHBORS]
    target = float(np.median([s[1] for s in neigh]))
    opq = inner & (canvas[..., 3] > 128)
    gain = target / float(np.median(value(canvas)[opq]))
    canvas[inner, :3] = np.clip(canvas[inner, :3] * gain, 0, 255)

    out = canvas.copy()
    band_m = ~inner
    out[band_m] = old[band_m]   # the frame, the fleurs, the gap and the outside: the old lancet's pixels
    Image.fromarray(np.round(out).astype(np.uint8), "RGBA").save(OLD)

    new_stats = glass_stats(out)
    print("glass span x %d..%d (%d px), springing at y %d; still scaled %.4f, top at y %d" % (gx0, gx1, gw, spring, k, top))
    for n, st in zip(NEIGHBORS, neigh):
        print("  %-7s see-through %.3f  median value %.1f" % (n, st[0], st[1]))
    print("  target median value %.1f, gain %.3f" % (target, gain))
    print("  new gluttony see-through %.3f  median value %.1f" % new_stats)
    lo, hi = min(s[0] for s in neigh), max(s[0] for s in neigh)
    if not (lo - 0.03 <= new_stats[0] <= hi + 0.03):
        print("NOT MET: the see-through share is outside the neighbors' range %.3f..%.3f" % (lo, hi))
        sys.exit(1)


if __name__ == "__main__":
    main()

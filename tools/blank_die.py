"""The blank die (Stage 8h; Ben's card "Blank die (Rec.)"): assets/art/runtime/dice/player/blank.png, the painted 1
(assets/art/runtime/dice/player/1.png) with its one pip painted over by the face's own ivory, for a die lent by a Strike
or a Deal while it burns away and forms (ui/table_screen.gd, _move): it has no value until a roll gives it one.
No generated art. The pip's disc (with its rim) is filled with the same place on the painted 2 (2.png), whose middle is
blank ivory under the same light (its pips are in two corners); the edge of the fill is feathered. (Patches moved from
elsewhere on the 1 left a visible disc: the face's light changes across it.) Run from the repo root:  python tools/blank_die.py
It exits 1 if anything dark (value under PIP_VALUE) is left where the pip was.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets/art/runtime/dice/player/1.png"
FILL = ROOT / "assets/art/runtime/dice/player/2.png"
OUT = ROOT / "assets/art/runtime/dice/player/blank.png"
PIP_VALUE = 120        # darker than this (the brightest channel) is the pip or its rim
PIP_R = 40.0           # the disc filled, from the pip's center, in the 256 px face (the pip spans about 60)
FEATHER = 6.0          # the fill's edge blends over this many pixels


def main():
    a = np.array(Image.open(SRC).convert("RGBA")).astype(np.float64)
    h, w = a.shape[:2]
    v = a[..., :3].max(-1)
    mid = v[h // 4:3 * h // 4, w // 4:3 * w // 4] < PIP_VALUE
    ys, xs = np.where(mid)
    cy, cx = ys.mean() + h // 4, xs.mean() + w // 4
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.hypot(yy - cy, xx - cx)
    k = np.clip((PIP_R - d) / FEATHER, 0.0, 1.0)[..., None]
    patch = np.array(Image.open(FILL).convert("RGBA")).astype(np.float64)
    out = a.copy()
    out[..., :3] = np.clip(a[..., :3] * (1.0 - k) + patch[..., :3] * k, 0.0, 255.0)
    Image.fromarray(np.round(out).astype(np.uint8), "RGBA").save(OUT)
    left = (out[..., :3].max(-1) < PIP_VALUE) & (d < PIP_R)
    print("pip at (%.1f, %.1f); dark pixels left in its disc: %d" % (cx, cy, int(left.sum())))
    if left.any():
        print("NOT MET: the pip still shows")
        sys.exit(1)


if __name__ == "__main__":
    main()

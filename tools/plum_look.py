"""The plum look's pictures (#125; picked by Ben on 2026-12-26, no credits): cut from the paintings in
assets/art/look/raw/ into assets/art/look/, for the shaders in ui/table/turn_board.gd.
  roses_left.png, roses_right.png      the pair of roses for a board's lower corners, clear round them
  curtain_left.png, curtain_right.png  the strip of red curtain with its gold edge at a screen's sides, clear past its hem
The pieces are drawn at one size in points on every screen, so no screen needs a picture of its own. Prints the colors the
game uses (FELT_COL, WALL_COL, WALL_EDGE) and writes sha12.txt. Run from the repo root: python tools/plum_look.py
"""
import hashlib, os
import numpy as np
from PIL import Image

OUT = "assets/art/look/"
RAW = OUT + "raw/"
LIFT = np.array([1.25, 1.12, 1.18])     # the roses' painting, lit for the board
CURTAIN_DIM = 0.9
STRIP = (46, 2556)                      # a curtain's strip: 15.3 x 852 points at 3 pixels a point
FOLDS = 118                             # the painted curtain's whole width at that scale: only its inner folds show
arr = lambda i: np.asarray(i).astype(float)


def save(name, rgb, alpha):
    a = np.dstack([np.clip(rgb, 0, 255), np.clip(alpha, 0, 1) * 255])
    Image.fromarray((a + 0.5).astype(np.uint8), "RGBA").save(OUT + name)


def roses():
    i = Image.open(RAW + "roses.jpg").convert("RGB")
    i = i.resize((1932, round(i.height * 1932 / i.width)), Image.LANCZOS)
    plain = np.median(arr(i)[800:1100, 800:1100], axis=(0, 1))
    for name, x0 in (("roses_left.png", 0), ("roses_right.png", 1242)):
        p = arr(i.crop((x0, 1390, x0 + 690, 1932)))
        cover = np.clip((np.abs(p - plain).max(2) - 7) / 10, 0, 1)
        save(name, p * LIFT, cover)
    return plain * LIFT


def curtains():
    i = Image.open(RAW + "curtains.jpg").convert("RGB")
    i = i.resize((1449, round(i.height * 1449 / i.width)), Image.LANCZOS)
    w, h = STRIP
    for name, x0, left in (("curtain_left.png", 0, True), ("curtain_right.png", 1113, False)):
        a = arr(i.crop((x0, 0, x0 + 336, 2576)).resize((FOLDS, h), Image.LANCZOS))
        a = a if left else a[:, ::-1]
        lum = a.max(2)
        far = int(FOLDS * 0.75)
        hem = np.array([far + (np.where(lum[y, far:] < 34)[0][-1:].tolist() or [int(FOLDS * 0.2)])[0] for y in range(h)], float)
        hem = np.median(np.lib.stride_tricks.sliding_window_view(np.pad(hem, 4, "edge"), 9), axis=1)   # no single row sticks out
        a = a[:, far - 0 - (w - (FOLDS - far)):]
        x = np.arange(FOLDS - a.shape[1], FOLDS)[None, :]
        cover = np.clip(hem[:, None] - x + 1.0, 0, 1)
        if not left:
            a, cover = a[:, ::-1], cover[:, ::-1]
        save(name, a * CURTAIN_DIM, cover)


def main():
    felt = roses()
    curtains()
    lines = []
    for f in ["raw/roses.jpg", "raw/curtains.jpg", "roses_left.png", "roses_right.png", "curtain_left.png", "curtain_right.png"]:
        lines.append("%s %s %dx%d" % (f, hashlib.sha256(open(OUT + f, "rb").read()).hexdigest()[:12], *Image.open(OUT + f).size))
    open(OUT + "sha12.txt", "w", newline="\n").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    print("FELT_COL", (felt / 255).round(4), " WALL_COL", (np.array([74, 30, 46]) / 255).round(4), " WALL_EDGE", (np.array([44, 18, 31]) / 255).round(4))


if __name__ == "__main__":
    main()

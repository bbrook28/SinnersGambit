"""The final round's dead look (Danse Macabre; Ben, 2026-12-26: "Black stone for normal, plum for final round", "an ashen
version that's more "dead" for the final round"; no credits). Every piece has the size and the corners of its living twin
(tools/plum_look.py, tools/kit_pieces.py), so nothing on a page moves when the look changes. Into assets/art/look/:
  ash_roses_left.png, ash_roses_right.png      the withered roses of a board's lower corners
  ash_curtain_left.png, ash_curtain_right.png  the living curtains, their red gone and their hems torn
  rose_crown.png                               the leader's roses, on their window's arch ("one large rose looks best")
  chains.png                                   two gray chains over a window whose player is in Purgatory ("Chains (Recommended)")
and into assets/art/ui/kit_ash/ the kit's pieces in dark plum glass. The gold frame is stone with one thin gold line ("The
gold button on the ashen version should match the purgatory portrait trim"). rim_tint and panel_pewter_rim are metal alone
and stay as they are (ui/kit.gd, ASH_SAME). Prints the colors the game uses and writes kit_ash/sha12.txt.
Run from the repo root, after the two tools above: python tools/ashen_look.py
"""
import hashlib, os, sys
import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_pieces as K

LOOK = "assets/art/look/"
RAW = LOOK + "raw/"
KIT = "assets/art/ui/kit/"
OUT = "assets/art/ui/kit_ash/"
DIM = np.array([0.94, 0.90, 0.92])      # the ashen roses' painting, dimmed for the board
GRAY = np.array([0.30, 0.59, 0.11])
CROWN = 1024                            # the crown's side, pixels: drawn at about 550 at most
arr = lambda i: np.asarray(i).astype(float)
img = lambda a, mode="RGB": Image.fromarray(np.clip(a + (0.5 if mode == "RGBA" else 0), 0, 255).astype(np.uint8), mode)


def save(path, rgb, alpha):
    img(np.dstack([np.clip(rgb, 0, 255), np.clip(alpha, 0, 1) * 255]), "RGBA").save(path)


def roses():
    i = Image.open(RAW + "ash_roses.png").convert("RGB")
    i = i.resize((1932, round(i.height * 1932 / i.width)), Image.LANCZOS)
    flat = np.median(arr(i)[800:1100, 800:1100], axis=(0, 1))
    for name, x0 in (("ash_roses_left.png", 0), ("ash_roses_right.png", 1242)):
        p = arr(i.crop((x0, 1390, x0 + 690, 1932)))
        save(LOOK + name, p * DIM, np.clip((np.abs(p - flat).max(2) - 9) / 10, 0, 1))
    return flat * DIM


def curtains():
    for name, src, left in (("ash_curtain_left.png", "curtain_left.png", True), ("ash_curtain_right.png", "curtain_right.png", False)):
        live = arr(Image.open(LOOK + src).convert("RGBA"))
        live = live if left else live[:, ::-1]
        h, span = live.shape[:2]
        a, cover = live[..., :3], live[..., 3] / 255
        e = cover.sum(1)                                     # the living hem, pixels from the screen's side
        e = np.convolve(np.pad(e, 12, "edge"), np.ones(25) / 25, "valid")
        r = np.random.default_rng(7 + left)
        bite = np.zeros(h)
        y = 60
        while y < h - 120:                                   # the tears
            h1, h2, dep = int(r.integers(18, 46)), int(r.integers(8, 30)), r.uniform(6, 17)
            n = h1 + h2
            prof = np.concatenate([np.linspace(0, dep, h1), np.linspace(dep, 0, h2)])
            prof += np.interp(np.arange(n), np.linspace(0, n - 1, 7), r.uniform(-1.6, 1.6, 7)) * (prof > 1)
            bite[y:y + n] = np.maximum(0, prof)
            y += n + int(r.integers(20, 190))
        edge = (e - bite)[:, None]
        x = np.arange(span)[None, :] + 0.5
        dead = (a * 0.30 + (a @ GRAY)[..., None] * np.array([0.80, 0.70, 0.73])) * 1.12   # a trace of the old red stays in the folds
        ink = np.clip((x - (edge - 3.2)) / 1.4, 0, 1)[..., None]
        dead = dead * (1 - ink) + np.array([14, 11, 13.0]) * ink
        cover = np.clip(edge - x + 0.5, 0, 1)
        save(LOOK + name, dead if left else dead[:, ::-1], cover if left else cover[:, ::-1])


def crown():
    Image.open(RAW + "rose_crown.png").convert("RGBA").resize((CROWN, CROWN), Image.LANCZOS).save(LOOK + "rose_crown.png")


def chains():
    """Two chains crossing in a window's arch, at the window art's size. A link is a flat ring seen from its face, then one
    from its side; each lies over the one before it. Figures in a window 78 wide."""
    w, h = 640, 820
    k = w / 78.0
    y, x = (np.mgrid[0:h, 0:w] + 0.5) / k
    rgb, cover = np.zeros((h, w, 3)), np.zeros((h, w))
    for a, b in (((-4, 30), (82, 88)), ((82, 30), (-4, 88))):
        a, b = np.array(a, float), np.array(b, float)
        n = int(np.hypot(*(b - a)) / 7.0)
        d = (b - a) / np.hypot(*(b - a))
        for j in range(n + 1):
            p = a + (b - a) * j / n
            ry = 3.3 if j % 2 == 0 else 1.3
            along = (x - p[0]) * d[0] + (y - p[1]) * d[1]
            over = -(x - p[0]) * d[1] + (y - p[1]) * d[0]
            ring = np.abs(np.hypot(np.maximum(np.abs(along) - (5.4 - ry), 0), over) - ry)
            for wide, col in ((3.4, (5, 5, 5)), (1.7, (169, 164, 154))):
                c = np.clip((wide / 2 - ring) * k + 0.5, 0, 1)
                total = c + cover * (1 - c)
                rgb = np.where(total[..., None] > 0, (np.array(col, float) * c[..., None] + rgb * (cover * (1 - c))[..., None]) / np.maximum(total, 1e-6)[..., None], rgb)
                cover = total
    arch = np.clip((39 - np.hypot(x - 39, np.minimum(y - 39, 0))) * k + 0.5, 0, 1)
    save(LOOK + "chains.png", rgb, cover * arch)


def glass_sheet():
    """The plum glass painting toward Pride's violet, its slow streaks clearer."""
    i = Image.open(RAW + "plum_glass.png").convert("RGB")
    i = i.resize((1500, round(i.height * 1500 / i.width)), Image.LANCZOS)
    a = arr(i.filter(ImageFilter.GaussianBlur(3)))
    return img(np.array([40, 19, 46.0]) + (a - a.mean((0, 1))) * np.array([2.6, 1.6, 3.0]))


def glass(name, wood, sheet):
    """A living piece with its fill (its coverage, 0 to 1) turned to plum glass, red on a danger piece. As in
    kit_pieces.stone, only the frame, drawn whole, keeps the painting's streaks; the rim's shadow on the fill stays."""
    a = arr(Image.open(KIT + name).convert("RGBA"))
    h, w = a.shape[:2]
    x0, y0 = (250, 330) if name.startswith("panel") else (330, 560)
    m = arr(sheet.crop((x0, y0, x0 + w, y0 + h)))
    if not name.startswith("frame"):
        m[:] = m.mean((0, 1))
    if "danger" in name:
        m[:] = np.array([118, 14, 20.0])
    soft = arr(Image.fromarray((wood * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(11))) / 255
    if name.startswith("panel"):
        soft = K.straight(soft)
    m = m * (0.45 + 0.55 * np.clip((soft[..., None] - 0.5) * 2.2, 0, 1))
    c = wood[..., None]
    a[..., :3] = a[..., :3] * (1 - c) + m * c
    return img(a, "RGBA")


def trim(button):
    """The gold frame in the Purgatory portraits' own trim: gray-brown stone with one thin worn gold line."""
    a = arr(button)
    w, h = button.size
    wood = K.wood_of(w, h, 0)[..., None]
    lum = a[..., :3] @ GRAY
    c = slice(210, w - 210)
    lum[:, c] = 0.8 * lum[:, c].mean(1, keepdims=True) + 0.2 * lum[:, c]
    metal = (1 - wood[..., 0]) * (a[..., 3] > 40)
    r = np.random.default_rng(5)
    # squeezed: the game draws the middle about twice as wide
    n = lambda s: arr(Image.fromarray((r.random((h, w * 2)) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(s)).resize((w, h), Image.BOX))
    g = (sum((q - q.mean()) / q.std() for q in (n(1.2), n(3))) * 0.055)[..., None]
    stone = np.array([97, 87, 75.0]) * np.clip((lum / lum[metal > 0.9].mean()) ** 0.62, 0.10, 1.55)[..., None] * (1 + g)
    mid = (K.R + K.WOOD_R) / 2 - 1
    ring = lambda d: K.stadium_alpha(w, h, 0, K.CX, 998 - K.CX, mid + d, K.CY)
    line = np.clip(ring(2.2) - ring(-2.2), 0, 1)[..., None]
    gold = np.array([206, 157, 94.0]) * (1 + 0.7 * g)
    a[..., :3] = a[..., :3] * wood + (stone * (1 - line) + gold * line) * (1 - wood)
    return img(a, "RGBA")


def kit():
    os.makedirs(OUT, exist_ok=True)
    sheet = glass_sheet()
    pill = K.wood_of(814, 219, int(K.CX - K.R) - K.CROP_PAD)
    whole = np.ones((219, 814))
    panel = 1 - K.panel_metal(Image.open(os.path.join(K.SRC, "rules_panel.png")).convert("RGBA"))
    for name, wood in (("panel_pewter.png", panel), ("pill_pewter.png", pill), ("pill_gold.png", pill), ("pill_danger.png", pill),
            ("inset_wood.png", whole), ("inset_danger.png", whole), ("frame_gold.png", K.wood_of(998, 219, 0))):
        piece = glass(name, wood, sheet)
        (trim(piece) if name == "frame_gold.png" else piece).save(OUT + name)


def main():
    felt = roses()
    curtains()
    crown()
    chains()
    kit()
    files = [RAW + f for f in ("ash_roses.png", "rose_crown.png", "plum_glass.png")]
    files += [LOOK + f for f in ("ash_roses_left.png", "ash_roses_right.png", "ash_curtain_left.png", "ash_curtain_right.png", "rose_crown.png", "chains.png")]
    files += [OUT + f for f in sorted(os.listdir(OUT)) if f.endswith(".png")]
    lines = ["%s %s %dx%d" % (f.replace("assets/art/", ""), hashlib.sha256(open(f, "rb").read()).hexdigest()[:12], *Image.open(f).size) for f in files]
    open(OUT + "sha12.txt", "w", newline="\n").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    print("ASH_FELT", (felt / 255).round(4), " ASH_WALL", (np.array([60, 55, 59]) / 255).round(4), " ASH_WALL_EDGE", (np.array([33, 30, 33]) / 255).round(4))


if __name__ == "__main__":
    main()

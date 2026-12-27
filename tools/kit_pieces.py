"""The painted kit's pictures (Stage 7b; no credits): cut and recolored from the two painted pieces Ben approved on
the Sin pick, assets/art/ui/picker/take_frame.png (Take) and rules_panel.png (the rules sheet). Writes into
assets/art/ui/kit/ (ui/kit.gd draws them):
  frame_gold.png     the Take frame as it is (fleur ends): the one control to press now
  pill_gold.png      the frame's pill alone, its fleur ends masked off: the armed token
  pill_pewter.png    the pill with its gold turned to pewter: every other button and token
  pill_danger.png    the pewter pill with its wood stained red: Restart and the other confirm-to-lose buttons
  inset_wood.png     the pill's wood alone, no rim: what is not a button (Always on, Choosing, TAKEN BY)
  inset_danger.png   the red wood alone: a plate in Purgatory
  rim_tint.png       the pill's rim alone, in a neutral light gray, to be tinted (a target's teal, a seat's color, the
                     leader's silver) and drawn over inset_wood.png
  panel_pewter.png   the rules panel with its gold turned to pewter: every card
  panel_pewter_rim.png  its metal alone, the wood transparent: the felt's frame, over the felt (Stage 12g)
Since #125 (Ben, 2026-12-26: "Black stone for normal, plum for final round") every piece's wood is black stone
(assets/art/look/raw/black_stone.png), the last step here (stone); the metal is as it was. The pieces
repeat part of their fill (ui/kit.gd, _nine and tiles), so a streak would break or show as a pattern (a mirrored zigzag
down How to play's tall card): only the gold frame, drawn whole, keeps the stone's streaks.
Every output's sha12 goes to assets/art/ui/kit/sha12.txt. After a first run Godot must import the files with mipmaps
(mipmaps/generate=true in each .import; they are drawn far under their size). Run from the repo root:
python tools/kit_pieces.py
"""
import colorsys, hashlib, os
import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "art", "ui", "picker")
OUT = os.path.join(ROOT, "assets", "art", "ui", "kit")
STONE = os.path.join(ROOT, "assets", "art", "look", "raw", "black_stone.png")

# the pill inside the Take frame: a stadium of radius R whose end circles are centered CX from each side, at mid height
R = 106.0
CX = 200.0
CY = 109.5
RIM = 27.0          # the gold rim's width at its thickest, pixels
WOOD_CY = 109.5     # the wood inside the rim: its center height and radius, measured down the middle column of
WOOD_R = 71.5       # take_frame.png (wood from y 37 to 182; the dark line at 36 and 183 counts as metal)
CROP_PAD = 2        # pixels kept outside the stadium's left and right ends
PANEL_WOOD_INSET = 38.0   # the rules panel's wood: a rounded rectangle this far inside its edge
PANEL_WOOD_R = 30.0
PANEL_CORNER = 112        # its corner ornaments reach this far in (the 9-slice margin the game uses)


def rgb_to_hsv_np(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mx = np.max(a[..., :3], axis=-1)
    mn = np.min(a[..., :3], axis=-1)
    d = mx - mn
    h = np.zeros_like(mx)
    m = d > 1e-6
    rr = (mx == r) & m
    gg = (mx == g) & m & ~rr
    bb = m & ~rr & ~gg
    h[rr] = ((g - b)[rr] / d[rr]) % 6
    h[gg] = (b - r)[gg] / d[gg] + 2
    h[bb] = (r - g)[bb] / d[bb] + 4
    h = h * 60.0
    s = np.where(mx > 1e-6, d / np.maximum(mx, 1e-6), 0)
    return h, s, mx


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def gold_weight(a):
    """How much of a pixel is the gold metal (bright, saturated, yellow to orange), 0 to 1: the wood is darker."""
    h, s, v = rgb_to_hsv_np(a)
    hue = smooth(18, 28, h) * (1 - smooth(58, 68, h))
    return hue * smooth(0.30, 0.48, v) * smooth(0.25, 0.45, s)


def to_pewter(img, metal=None, tint=(0.93, 0.92, 0.90), gain=0.78):
    """metal: how much of each pixel is the frame's metal (0 to 1); by default read from its color alone."""
    a = np.asarray(img).astype(np.float32) / 255.0
    w = (gold_weight(a) if metal is None else metal)[..., None]
    lum = (0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2])[..., None]
    gray = np.clip(lum * gain * np.array(tint), 0, 1)
    out = a.copy()
    out[..., :3] = a[..., :3] * (1 - w) + gray * w
    return Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA")


def stain(img, wood, wood_rgb=(0.80, 0.07, 0.09), keep=0.10):
    """The wood (wood: its coverage, 0 to 1) stained toward oxblood, its grain kept."""
    a = np.asarray(img).astype(np.float32) / 255.0
    w = wood[..., None]
    lum = (0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2])[..., None]
    red = np.clip(lum * 3.4 * np.array(wood_rgb), 0, 1)
    out = a.copy()
    out[..., :3] = a[..., :3] * (1 - w * (1 - keep)) + red * w * (1 - keep)
    return Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA")


def stadium_alpha(w, h, inset, cx_left, cx_right, r=R, cy=CY):
    """Coverage of a stadium (radius r - inset, end circles at cx_left and cx_right, center height cy), antialiased."""
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    cx = np.clip(xs, cx_left, cx_right)
    d = np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2) - (r - inset)
    return np.clip(0.5 - d, 0, 1)


def pill(frame):
    W, H = frame.size
    x0 = int(CX - R) - CROP_PAD
    x1 = int(W - CX + R) + CROP_PAD
    c = frame.crop((x0, 0, x1, H))
    a = np.asarray(c).astype(np.float32)
    cov = stadium_alpha(c.width, H, -0.5, CX - x0, W - CX - x0)
    a[..., 3] = a[..., 3] * cov
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def wood_of(w, h, x0, extra=0.0):
    """The wood inside the rim of a piece cut from the frame at x0 (0 for the whole frame), w wide: coverage 0 to 1."""
    return stadium_alpha(w, h, extra, CX - x0, (998 - CX) - x0, WOOD_R, WOOD_CY)


def inset(p):
    a = np.asarray(p).astype(np.float32)
    a[..., 3] = a[..., 3] * wood_of(p.width, p.height, int(CX - R) - CROP_PAD, 4.0)
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def rim_only(p, wood):
    """The pill's rim alone, a neutral light gray keeping its hammered light and dark: for tinting."""
    a = np.asarray(p).astype(np.float32) / 255.0
    lum = 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]
    metal = a[..., 3] * (1 - wood)
    ref = np.percentile(lum[metal > 0.9], 90)
    g = np.clip(lum / ref, 0, 1)
    out = np.stack([g, g, g, metal], axis=-1)
    return Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA")


def panel_metal(panel):
    """The panel's metal: everything outside its wood (a rounded rectangle inside the rim), and in its four corner
    ornaments, the pixels whose color is gold's (loosely: the ornaments overlap the wood's corners)."""
    W, H = panel.size
    ys, xs = np.mgrid[0:H, 0:W].astype(np.float32) + 0.5
    ins, rad = PANEL_WOOD_INSET, PANEL_WOOD_R
    qx = np.abs(xs - W / 2) - (W / 2 - ins - rad)
    qy = np.abs(ys - H / 2) - (H / 2 - ins - rad)
    d = np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2) + np.minimum(np.maximum(qx, qy), 0) - rad
    outside = np.clip(0.5 + d, 0, 1)
    a = np.asarray(panel).astype(np.float32) / 255.0
    h, s, v = rgb_to_hsv_np(a)
    loose = smooth(12, 22, h) * (1 - smooth(60, 70, h)) * smooth(0.26, 0.40, v) * smooth(0.25, 0.40, s)
    corner = ((np.minimum(xs, W - xs) < PANEL_CORNER) & (np.minimum(ys, H - ys) < PANEL_CORNER)).astype(np.float32)
    # the ornaments' own dark edge has the wood's hue: what lies within 3 px of their metal counts as metal too
    orn = Image.fromarray((np.clip(loose * corner, 0, 1) * 255).astype(np.uint8))
    near = np.asarray(orn.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(1.0))).astype(np.float32) / 255.0
    return np.maximum(outside, np.clip(near * 1.6, 0, 1) * corner)


def metal_only(img, metal):
    """A piece's metal alone, its wood transparent (Stage 12g): the felt's frame, drawn over the felt so its corner
    ornaments, which reach over the wood's corners, are whole."""
    a = np.asarray(img).astype(np.float32) / 255.0
    a[..., 3] = a[..., 3] * metal
    return Image.fromarray((a * 255 + 0.5).astype(np.uint8), "RGBA")


def stone_sheet():
    """The black stone painting, its grain softened, a little darker and its streaks a little clearer."""
    i = Image.open(STONE).convert("RGB")
    i = i.resize((1500, round(i.height * 1500 / i.width)), Image.LANCZOS)
    a = np.asarray(i.filter(ImageFilter.GaussianBlur(3))).astype(float)
    mean = a.mean((0, 1))
    return Image.fromarray(np.clip(mean * 0.92 + (a - mean) * 1.3, 0, 255).astype(np.uint8))


def straight(soft):
    """The panel's shading with its corner ornaments' shadow faded out before the corner ends. The game repeats the
    sides between the corners (ui/kit.gd, _nine), and the shadow's last few pixels showed there as dark ticks. From the
    corner's end on, the shade depends only on how far in from the rim a pixel is (tests/plum_look_test.gd)."""
    h, w = soft.shape
    ys, xs = np.mgrid[0:h, 0:w]
    plain = np.minimum(soft[h // 2][None, :], soft[:, w // 2][:, None])   # the rim's shadow alone
    in_x = np.minimum(xs, w - 1 - xs)
    in_y = np.minimum(ys, h - 1 - ys)
    t = smooth(PANEL_CORNER - 26, PANEL_CORNER - 1, np.maximum(in_x, in_y))
    return soft * (1 - t) + plain * t


def stone(name, piece, wood, sheet):
    """The piece with its wood (its coverage, 0 to 1) turned to black stone, red stone on a danger piece. The shadow the
    rim casts on the wood's edge is kept."""
    a = np.asarray(piece).astype(float)
    w, h = piece.size
    x0, y0 = (430, 330) if name.startswith("panel") else (0, 600)
    m = np.asarray(sheet.crop((x0, y0, x0 + w, y0 + h))).astype(float)
    even = m.mean((0, 1))
    if not name.startswith("frame"):   # the gold frame is drawn whole; every other piece repeats part of its fill
        m[:] = even
    if "danger" in name:
        lum = m.mean(2, keepdims=True)
        m = np.array([118, 14, 20.0]) * (lum / lum.mean()) ** 0.8
    soft = np.asarray(Image.fromarray((wood * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(11))).astype(float) / 255
    if name.startswith("panel"):
        soft = straight(soft)
    soft = soft[..., None]
    m = m * (0.45 + 0.55 * np.clip((soft - 0.5) * 2.2, 0, 1))
    c = wood[..., None]
    a[..., :3] = a[..., :3] * (1 - c) + m * c
    return Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8), "RGBA")


def main():
    os.makedirs(OUT, exist_ok=True)
    frame = Image.open(os.path.join(SRC, "take_frame.png")).convert("RGBA")
    panel = Image.open(os.path.join(SRC, "rules_panel.png")).convert("RGBA")
    pg = pill(frame)
    x0 = int(CX - R) - CROP_PAD
    f_wood = wood_of(frame.width, frame.height, 0)
    p_wood = wood_of(pg.width, pg.height, x0)
    pieces = {
        "frame_gold.png": frame,
        "pill_gold.png": pg,
        "pill_pewter.png": to_pewter(pg, 1 - p_wood),
        "pill_danger.png": stain(to_pewter(pg, 1 - p_wood), p_wood),
        "inset_wood.png": inset(pg),
        "inset_danger.png": inset(stain(to_pewter(pg, 1 - p_wood), p_wood)),
        "rim_tint.png": rim_only(pg, p_wood),
        "panel_pewter.png": to_pewter(panel, panel_metal(panel)),
        "panel_pewter_rim.png": metal_only(to_pewter(panel, panel_metal(panel)), panel_metal(panel)),
    }
    sheet = stone_sheet()
    whole = np.ones((pg.height, pg.width))
    fills = {"panel_pewter.png": 1 - panel_metal(panel), "frame_gold.png": f_wood, "inset_wood.png": whole, "inset_danger.png": whole,
        "pill_pewter.png": p_wood, "pill_gold.png": p_wood, "pill_danger.png": p_wood}
    for n, wood in fills.items():
        pieces[n] = stone(n, pieces[n], wood, sheet)
    lines = ["input black_stone.png %s" % hashlib.sha256(open(STONE, "rb").read()).hexdigest()[:12]]
    for src in ("take_frame.png", "rules_panel.png"):
        lines.append("input %s %s" % (src, hashlib.sha256(open(os.path.join(SRC, src), "rb").read()).hexdigest()[:12]))
    for n, im in pieces.items():
        p = os.path.join(OUT, n)
        im.save(p)
        lines.append("output %s %s %dx%d" % (n, hashlib.sha256(open(p, "rb").read()).hexdigest()[:12], im.width, im.height))
    open(os.path.join(OUT, "sha12.txt"), "w").write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()

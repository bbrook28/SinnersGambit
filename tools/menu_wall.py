"""The main menu's wall: seven floor-to-ceiling Sin windows held by a carved stone frame, UNLIT. ui/room.gd's WALL_SHADER
lights it (the stone's own light, the candles, the windows' backlight and its spill), so one pair of files serves every
screen. The look is Ben's, #69 and #70 (docs/RECEIPTS.md): window art version A, "Carved stone frame (Recommended)",
"Make it only 12 percent brighter". #78, "A, whole figures (Recommended)": the art came with its figures drawn too narrow, so each
is shortened to natural proportions (NAT), and dark patterned glass of its own window goes on below its feet.
Run from the project folder: python tools/menu_wall.py, then tools/room_sharp.py, which makes the game's sin_wall.png from this
one's color file (#80)
Reads  assets/art/sins/raw/menu_windows_a.png (SpriteCook 4ce4ee80, 1530 x 2720).
Writes assets/art/room/raw/sin_wall_1x.png color: the stone's own color, or the glass's; opacity: 0.5 stone, 1.0 glass
       assets/art/room/sin_wall_spill.png the light the glass throws on the stone near it, a quarter of the size
       assets/art/room/sin_wall_plain.png the wall with no windows, behind the Sin pick (Ben, #71: "No windows there"),
                                          the same shape at half the size: plain stone under the same
                                          cornice, no blocks or joints (Ben, #72: "Plain stone (Recommended)")
Points here are the room's on a 393 pt wide screen, y from the screen's top with the windows' tops at TOP. The picture
goes PAD past the screen on the left, right and top (the camera's travel shows it) and down to LOW. ui/room.gd's
WALL_PAD, WALL_LOW and WALL_TOP must say the same: test_room checks the files' shape against them.
"""
import numpy as np
from PIL import Image
from scipy import ndimage as nd

S = 4                       # pixels a point (the art has 3.8 a point at this size)
W, PAD, LOW, TOP = 393.0, 14.0, 640.0, 17.0
WIN = 44.0                  # a window's width; they stand a seventh of W apart
FALL = 572.0                # the table's far edge on the iPhone: the columns' feet stand on it
SRC = 'assets/art/sins/raw/menu_windows_a.png'
K = 1530 / 1449.0           # the art's numbers below were read off a 1449 px wide view
GLASS = [(50, 210), (247, 409), (446, 607), (645, 805), (843, 1003), (1042, 1201), (1238, 1398)]  # each window's left and right
FACE = [715, 700, 740, 645, 690, 700, 680]   # the middle of each face, down
SPILL = 0.4                 # the spill's file holds this much of it (its brightest place is 2.3); ui/room.gd's WALL_SPILL
ABOVE = 256                 # this much art is kept over a face's middle
FOOT = 2484                 # the end of the floor the figures stand on
# How wide a figure is drawn for its height, against a natural one: Envy, Gluttony and Wrath from their round brooches
# (152 x 286, 232 x 382 and 240 x 358 at four times the art); the rest from their eyes and mouths against
# assets/art/sins/portrait_raw, by eye.
NAT = [.53, .61, .68, .58, .67, .60, .61]
OVER = [510, 520, 505, 450, 520, 520, 515]   # where each figure begins, down: from PLAIN to here is bare glass
PLAIN = 395
FADE = 16.0                 # points over which the floor goes over into the glass below it
DIM = .4                    # that glass, against the same glass over the figure's head


def noise(rng, shape, s):
    n = nd.gaussian_filter(rng.standard_normal(shape).astype(np.float32), s, mode='wrap')
    return n / n.std()


def dome(t):
    return np.sqrt(np.clip(1 - t * t, 0, 1))


def plain():
    s = 2
    rng = np.random.default_rng(11)
    shape = (int((LOW + PAD) * s), int((W + 2 * PAD) * s))
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]].astype(np.float32)
    X, Y = (xx + .5) / s - PAD, (yy + .5) / s - PAD
    corn = np.zeros_like(X)
    for yc, hh, up in ((3.2, 1.6, 3.0), (7.6, 2.4, 4.2), (11.4, .8, 2.4)):
        corn = np.maximum(corn, np.where(np.abs(Y - yc) < hh, up * dome((Y - yc) / hh), 0))
    hgt = np.maximum(.06 * noise(rng, shape, 1.2 * s) + .16 * noise(rng, shape, 5 * s), corn)
    gy, gx = np.gradient(nd.gaussian_filter(hgt * s, .7 * s / 3))
    relief = np.clip(1 - gy * .45 + gx * .15, .3, 1.8)
    grain = np.clip(1 + .10 * noise(rng, shape, 18 * s) + .05 * noise(rng, shape, 1.0 * s), .6, 1.4)
    stone = np.array([.40, .37, .37], np.float32) * (grain * relief)[..., None]
    out = np.dstack([np.clip(stone, 0, 1), np.full(shape, .5)])
    Image.fromarray((out * 255 + .5).astype(np.uint8), 'RGBA').save('assets/art/room/sin_wall_plain.png', optimize=True)


def main():
    rng = np.random.default_rng(9)
    shape = (int((LOW + PAD) * S), int((W + 2 * PAD) * S))
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]].astype(np.float32)
    X, Y = (xx + .5) / S - PAD, (yy + .5) / S - PAD   # points
    step = W / 7
    art = Image.open(SRC).convert('RGB')
    glass = np.zeros(shape + (3,), np.float32)
    m = np.zeros(shape, bool)
    R = 1.1 * WIN                                      # the pointed arch: two arcs of this radius
    spring = TOP + np.sqrt(R * R - (R - WIN / 2) ** 2)
    for i in range(7):
        x = W / 2 + (i - 3) * step
        dx = np.abs(X - x)
        inside = (dx <= WIN / 2) & (Y >= TOP) & ((Y >= spring) | (np.hypot(dx + (R - WIN / 2), Y - spring) <= R))
        l, r = (v * K for v in GLASS[i])
        k = WIN * S / (r - l - 4)
        wide = int(np.ceil(WIN * S)) + 2

        def part(top, end):   # rows of this window's art, at natural proportions
            c = art.crop((int(l + 2), int(top * K), int(r - 2), int(end * K)))
            return np.asarray(c.resize((wide, int(round(c.height * k * NAT[i]))), Image.LANCZOS), np.float32) / 255

        full = int(np.ceil((LOW - TOP) * S))
        man = part(FACE[i] - ABOVE, FOOT)[:full]
        bare = part(PLAIN, OVER[i]) * DIM
        n, f = len(man), int(FADE * S)
        assert n > f and n < full, 'window %d: the figure does not fit' % i
        rows = np.arange(full - n + f)   # the bare glass, there and back again, so its rows always meet
        q = rows % (2 * len(bare))
        below = bare[np.where(q < len(bare), q, 2 * len(bare) - 1 - q)]
        a = np.zeros((full, wide, 3), np.float32)
        a[:n] = man
        t = np.linspace(0, 1, f)[:, None, None]
        a[n - f:n] = man[n - f:] * (1 - t) + below[:f] * t
        a[n:] = below[f:]
        print('window %d: feet at %.0f pt' % (i, TOP + n / S))
        u = np.clip(((X - (x - WIN / 2)) * S).astype(int), 0, a.shape[1] - 1)
        v = np.clip(((Y - TOP) * S).astype(int), 0, a.shape[0] - 1)
        glass = np.where(inside[..., None], a[v, u], glass)
        m |= inside
    soft = np.clip(nd.gaussian_filter(m.astype(np.float32), .8 * S / 3), 0, 1)
    d = nd.distance_transform_edt(~m) / S
    di = nd.distance_transform_edt(m) / S
    # the molding that follows each window: a deep reveal, a roll, a groove, a thin roll, then the plain wall
    e = min((step - WIN) / 2, 8.0) / 6.0

    def roll(a, b):
        return dome(np.clip(2 * (d - a) / (b - a) - 1, -1, 1))

    hgt = 2.2 * roll(1.0 * e, 3.6 * e) + 1.2 * roll(4.2 * e, 5.8 * e) + .05 * noise(rng, shape, 1.2 * S) + .10 * noise(rng, shape, 5 * S)
    # the frame: columns on the lines between the windows, their capitals where the arches begin, a cornice
    line = (X - W / 2) / step + .5
    mid = np.abs(line - np.round(line)) * step
    cols = TOP + np.sqrt((1.1 * WIN) ** 2 - (.6 * WIN) ** 2)
    rs = min((step - WIN) / 2 * .42, 3.2)
    foot = FALL
    shaft = np.where((Y > cols + 4) & ((Y < foot - 7) | (Y > foot)), dome(mid / rs) * 3.0, 0)
    cap = np.zeros_like(shaft)
    for yc, hh, ww, up in ((cols - 1.2, 1.3, rs + 2.4, 3.6), (cols + 2.0, 1.9, rs + 1.3, 3.0), (cols + 5.0, .9, rs + .8, 3.2), (foot - 7.5, .9, rs + .8, 3.2), (foot - 4.0, 2.4, rs + 1.8, 3.4)):
        cap = np.maximum(cap, np.where((np.abs(Y - yc) < hh) & (mid < ww), up * (.55 + .45 * dome((Y - yc) / hh)) * np.clip((ww - mid) / .8, 0, 1), 0))
    above = np.clip((cols - 3 - Y) / 3, 0, 1)
    panel = np.clip((d - 7.2 * e) / .9, 0, 1) * np.clip((Y - (TOP - 4)) / 1.2, 0, 1) * above
    qy, qr = TOP + 9.5, 2.5
    lobes = np.minimum.reduce([np.hypot(mid - ox, Y - qy - oy) for ox, oy in ((0, -qr), (0, qr), (qr, 0), (-qr, 0))]) - qr * .92
    foil = np.clip(1 - lobes / .5, 0, 1) * above       # a small four-lobed cut between the arches
    corn = np.zeros_like(shaft)
    for yc, hh, up in ((3.2, 1.6, 3.0), (7.6, 2.4, 4.2), (11.4, .8, 2.4)):
        corn = np.maximum(corn, np.where(np.abs(Y - yc) < hh, up * dome((Y - yc) / hh), 0))
    hgt = np.maximum(np.maximum(hgt - 1.2 * panel - 1.8 * foil, np.where(d > 5 * e * .55, shaft, 0)), np.maximum(np.where(d > 1.0, cap, 0), np.where(d > 3.0, corn, 0)))
    cut = (1 - .45 * panel) * (1 - .75 * foil) * (1 - .55 * np.exp(-((mid - rs - .5) / .6) ** 2) * (Y > cols + 4) * (cap <= 0))
    hgt = nd.gaussian_filter(hgt * S, .7 * S / 3)
    gy, gx = np.gradient(hgt)
    relief = np.clip(1 - gy * .55 + gx * .18, .3, 1.8)
    groove = 1 - .75 * np.exp(-((d - 3.9 * e) / (.5 * e)) ** 2) - .6 * np.exp(-(d / (.7 * e)) ** 2) * (d > 0)
    grain = np.clip(1 + .10 * noise(rng, shape, 18 * S) + .05 * noise(rng, shape, 1.0 * S), .6, 1.4)
    stone = np.array([.40, .37, .37], np.float32) * (grain * np.where((shaft > 0) | (cap > 0), 1, np.clip(groove, .1, 1)) * cut * relief)[..., None]
    lead = np.clip(di / 1.5, 0, 1)[..., None]
    rgb = stone * (1 - soft[..., None]) + glass * lead * soft[..., None]
    out = np.dstack([np.clip(rgb, 0, 1), .5 + .5 * soft])
    Image.fromarray((out * 255 + .5).astype(np.uint8), 'RGBA').save('assets/art/room/raw/sin_wall_1x.png', optimize=True)
    src = glass * m[..., None]
    spill = sum(q * np.stack([nd.gaussian_filter(np.roll(src[..., c], int(o * S), 0), s * S) for c in range(3)], -1) for s, q, o in ((5, 1.1, 1), (14, .9, 5), (34, .55, 14)))
    spill = spill * 1.25 * np.exp(-np.clip(d - 3, 0, None) / 15.0)[..., None]
    print('spill at most %.3f' % spill.max())
    small = Image.fromarray((np.clip(spill * SPILL, 0, 1) * 255 + .5).astype(np.uint8)).resize((shape[1] // 4, shape[0] // 4), Image.BOX)
    small.save('assets/art/room/sin_wall_spill.png', optimize=True)
    print(shape[1], 'x', shape[0], 'spill', small.size)


main()
plain()

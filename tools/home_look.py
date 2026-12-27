"""The home screen's painted words in the rounded letters, and its table in black stone (Ben's card, 2026-12-27: "Black
stone table and rounded letters, as in the pictures"). Needs numpy, scipy and Pillow; run from the project's folder:

  python tools/home_look.py [folder]   -> assets/art/room/ (or the folder): table_top.png, and ui_title, ui_play_label,
                                          ui_how_to_play_label, ui_last_match_label, ui_settings_label with their _mask.png

The same files come out every run (one seeded grain, drawn in this order). After a run that changes them: import
(godot --headless --path . --import), measure the light on the words again and give tests/rules_test.gd the files' new
sums (its MEASURED block names the tools)."""
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd

FONT = 'assets/fonts/Cinzel-Rounded.ttf'
STONE = 'assets/art/look/raw/black_stone.png'
# Each picture's size, and the box its letters' faces fill, pixels: where the first painted words (Cinzel, before #126)
# had theirs. ui/room.gd's slots and the letters' light are laid out on these. (picture, words, size, box x0 y0 x1 y1)
WORDS = (
    ('ui_play_label', 'PLAY', (2343, 556), (750, 142, 1620, 391)),
    ('ui_how_to_play_label', 'HOW TO PLAY', (1096, 329), (119, 116, 985, 206)),
    ('ui_last_match_label', 'LAST MATCH', (1209, 363), (169, 126, 1038, 230)),
    ('ui_settings_label', 'SETTINGS', (1336, 401), (303, 141, 1032, 252)),
)
TITLE_SIZE = (2200, 705)
TITLE_MID = 1106.0   # the middle of both lines
TITLE_LINES = (('SINNERS\u2019', 850, 16, 272), ('GAMBIT', 960, 307, 632))   # words, half the widest they may be, top, foot
TABLE_SIZE = (2304, 4030)

rng = np.random.default_rng(5)


def noise(h, w, s):
    n = nd.gaussian_filter(rng.standard_normal((h, w)), s)
    return n / n.std()


def words(lines, size):
    """[(words, (x0, y0, x1, y1))]: each as tall as its box, centered in it, never wider; the faces' cover, 0 to 1."""
    m = Image.new('L', size, 0)
    for t, (x0, y0, x1, y1) in lines:
        f = ImageFont.truetype(FONT, 600)
        b = f.getbbox(t)
        big = Image.new('L', (b[2] - b[0] + 20, b[3] - b[1] + 20), 0)
        ImageDraw.Draw(big).text((10 - b[0], 10 - b[1]), t, font=f, fill=255)
        big = big.crop(big.getbbox())
        k = min((y1 - y0) / big.height, (x1 - x0) / big.width)
        r = big.resize((round(big.width * k), round(big.height * k)), Image.LANCZOS)
        m.paste(r, (round((x0 + x1 - r.width) / 2), round((y0 + y1 - r.height) / 2)), r)
    return np.asarray(m) / 255.


def gild(face, edge, red):
    """Gold leaf on the faces: a bevel edge pixels wide lit from the top left, a dark rim and a soft shadow round it.
    red: the thin red line down the middle of each stroke, the title's."""
    h, w = face.shape
    inside = face > .5
    d = nd.distance_transform_edt(inside)
    s = nd.gaussian_filter(np.minimum(d, edge * 3.2), edge * .35)
    gy, gx = np.gradient(s)
    light = np.clip(.52 - .62 * gy - .34 * gx, 0, 1.15)
    leaf = .05 * noise(h, w, edge * .35) + .05 * noise(h, w, edge * 1.6)
    v = np.clip(light + leaf, 0, 1)[..., None]
    dark, mid, hi = (np.array(c, float) for c in ((118, 66, 20), (205, 150, 48), (255, 226, 160)))
    col = np.where(v < .52, dark + (mid - dark) * (v / .52), mid + (hi - mid) * ((v - .52) / .48))
    if red:
        ridge = nd.gaussian_filter(-nd.gaussian_laplace(d, edge * .3), edge * .15) * (d > edge * 1.25)
        a = np.clip((ridge / np.percentile(ridge[inside], 97) - .45) * 2.2, 0, 1)[..., None] * .8
        col = col * (1 - a) + np.array((158, 44, 22.)) * a
    out = nd.distance_transform_edt(~inside)
    rim = np.clip(edge * 1.0 - out + .5, 0, 1)
    soft = np.clip(1 - out / (edge * 3.4), 0, 1) ** 2 * .55
    f = face[..., None]
    rgb = np.array((24, 8, 8.)) * (1 - f) + col * f
    al = np.maximum(np.maximum(face, rim), soft)
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), al * 255]).astype('uint8'), 'RGBA')


def save_words(folder, name, face, edge, red):
    gild(face, edge, red).save(f'{folder}/{name}.png')
    Image.fromarray((face * 255).astype('uint8')).save(f'{folder}/{name}_mask.png')


def table():
    """Black stone with its veins, a lighter bevel along the far edge where the wood's strip was."""
    w, h = TABLE_SIZE
    st = Image.open(STONE).convert('RGB').resize((w, w), Image.LANCZOS)
    im = Image.new('RGB', (w, h))
    im.paste(st, (0, 0))
    im.paste(st.transpose(Image.FLIP_TOP_BOTTOM), (0, w))
    a = np.asarray(im, float)
    base = a.mean((0, 1))
    a = base * 1.1 + nd.gaussian_filter(a - base, (1.2, 1.2, 0)) * 1.1

    def band(y0, y1, c, g):
        a[y0:y1] = (np.array(c, float) * np.linspace(*g, y1 - y0)[:, None, None]
                    + noise(y1 - y0, w, 3)[..., None] * 2.2 + noise(y1 - y0, w, 14)[..., None] * 1.6)

    a[0:10] = (4, 3, 5)
    band(10, 18, (112, 104, 116), (1, .9))
    band(18, 82, (62, 56, 66), (1.05, .72))
    a[82:94] = (4, 3, 5)
    a[94:200] *= np.linspace(.6, 1, 106)[:, None, None]
    return Image.fromarray(np.dstack([np.clip(a, 0, 255), np.full((h, w), 255.)]).astype('uint8'), 'RGBA')


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else 'assets/art/room'
    save_words(folder, 'ui_title', words([(t, (TITLE_MID - half, y0, TITLE_MID + half, y1)) for t, half, y0, y1 in TITLE_LINES], TITLE_SIZE), 11, True)
    for name, t, size, (x0, y0, x1, y1) in WORDS:
        save_words(folder, name, words([(t, (x0 - 20, y0, x1 + 20, y1))], size), max(4, (y1 - y0) * .036), False)
    table().save(f'{folder}/table_top.png')


if __name__ == '__main__':
    main()

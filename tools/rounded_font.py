"""The game's rounded letters (#125; Ben picked the painted alphabet on 2026-12-26): a copy of Cinzel (SIL OFL 1.1, no
Reserved Font Name; assets/fonts/Cinzel-OFL.txt) at weight 700 in which A to Z, a to z (small capitals, as in Cinzel),
0 to 9, & and + are traced from assets/art/look/raw/letters_rounded.jpg. An accented letter is Cinzel's accent on the
traced letter; every other sign is Cinzel's own. One weight: the font has no axis. No kerning (Cinzel's is for its own
shapes). Run from the repo root: python tools/rounded_font.py   -> assets/fonts/Cinzel-Rounded.ttf
"""
import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation
from skimage import measure
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

SRC = "assets/fonts/Cinzel-Flag1.ttf"   # Cinzel with the flagged "1" (tools/cinzel_flag1.py): the "1" keeps that glyph's side spaces
ART = "assets/art/look/raw/letters_rounded.jpg"
OUT = "assets/fonts/Cinzel-Rounded.ttf"
ROWS = ["ABCDEFG", "HIJKLMN", "OPQRSTU", "VWXYZ&+", "0123456789"]
CAP = 700          # the capitals' height, font units
SMALL = 600 / 700  # a small capital to a capital, as Cinzel's
CLEAR = 18         # the least clear space at a letter's side, font units


def main():
    a = np.asarray(Image.open(ART).convert("L")).astype(float) / 255
    lab = measure.label(a < 0.5)
    found = sorted((r for r in measure.regionprops(lab) if r.area > 400), key=lambda r: r.bbox[0] + r.bbox[2])
    assert len(found) == sum(map(len, ROWS)), "%d shapes in the painting" % len(found)
    shape, i = {}, 0
    for row in ROWS:
        rr = sorted(found[i:i + len(row)], key=lambda r: r.bbox[1])
        i += len(row)
        base = np.median([r.bbox[2] for r in rr])
        shape.update({ch: (r, base) for ch, r in zip(row, rr)})
    box = shape["H"][0].bbox
    k = CAP / (box[2] - box[0])
    f = instantiateVariableFont(TTFont(SRC), {"wght": 700})
    for t in ("GPOS", "GSUB", "GDEF"):
        if t in f:
            del f[t]
    cmap, glyf, hmtx = f.getBestCmap(), f["glyf"], f["hmtx"]

    def put(ch, src, s):
        r, base = shape[src]
        n = cmap[ord(ch)]
        own = glyf[n]
        own.recalcBounds(glyf)
        left, right = max(own.xMin, CLEAR), max(hmtx[n][0] - own.xMax, CLEAR)
        y0, x0, y1, x1 = r.bbox
        p = 3
        near = binary_dilation(lab[y0 - p:y1 + p, x0 - p:x1 + p] == r.label, iterations=2)
        ink = np.where(near, a[y0 - p:y1 + p, x0 - p:x1 + p], 1.0)
        pen = TTGlyphPen(None)
        for q in measure.find_contours(ink, 0.5):
            if len(q) < 12:
                continue
            q = measure.approximate_polygon(q, 0.35)[:-1]
            pts = [(round((x - p) * k * s + left), round((base - (y + y0 - p)) * k * s)) for y, x in q]
            pen.moveTo(pts[0])
            for z in pts[1:]:
                pen.lineTo(z)
            pen.closePath()
        g = pen.glyph()
        g.recalcBounds(glyf)
        glyf[n] = g
        hmtx[n] = (round(g.xMax + right), g.xMin)

    for ch in "".join(ROWS):
        put(ch, ch, 1.0)
        if ch.isalpha():
            put(ch.lower(), ch, SMALL)
    for r in f["name"].names:
        if r.nameID in (1, 3, 4, 6, 16):
            r.string = "Cinzel-Rounded" if r.nameID == 6 else "Cinzel Rounded"
    f.save(OUT)
    print(OUT, len(cmap), "signs,", len(shape), "traced")


if __name__ == "__main__":
    main()

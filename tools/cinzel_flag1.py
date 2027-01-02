"""0.38.0e item 10 (Ben's card "Flagged '1' in Cinzel (Recommended)"): Cinzel's "1" with a clear flag.

Cinzel's own "1" has a flag, but it is thin (10 font units at its tip against a 64-unit stem) and short, so at the
table's sizes it reads as a serif and the "1" as an "I" ("I'M PLAYER I", "Pl"). This writes a copy of Cinzel
(SIL OFL 1.1, no Reserved Font Name; assets/fonts/Cinzel-OFL.txt) whose "1" keeps its stem, foot and point count and
has a longer, heavier flag; every other glyph is Cinzel's own. The flag's weight deltas (gvar) are set so the flag
thickens with the wght axis as the stem does. Run from the repo root:
    python tools/cinzel_flag1.py            -> assets/fonts/Cinzel-Flag1.ttf
    python tools/cinzel_flag1.py --compare  -> also scratch/build038e/s4/one/compare.png (old above new)
"""
import sys
from fontTools.ttLib import TTFont

SRC = "assets/fonts/Cinzel.ttf"
OUT = "assets/fonts/Cinzel-Flag1.ttf"

# The "1" glyph's 24 points (Cinzel's on/off pattern kept, so gvar's point arrays line up). Points 0-6 and 18-23 are
# Cinzel's own (the foot, the stem's right side and top); 7-17 are the flag, from the stem's top-left corner, down its
# top edge to the tip and back along its underside into the stem's left side.
FLAG = {
    7: (198, 714),   # on: the stem's top-left (Cinzel's)
    8: (180, 694),   # off
    9: (140, 655),   # off
    10: (96, 622),   # off
    11: (56, 600),   # off
    12: (30, 590),   # on: the tip's top
    13: (30, 556),   # on: the tip's foot
    14: (58, 562),   # on
    15: (104, 574),  # off
    16: (144, 606),  # off
    17: (144, 566),  # on: the stem's left side (Cinzel's at 591)
}
# Deltas at wght 900 (Cinzel's own master): the top edge follows the stem's top (+110 at 7) toward the tip's -30; the
# tip and underside move left with the stem's left side (-30) and down, so the flag thickens with the weight.
DELTA = {7: (110, 0), 8: (98, 1), 9: (53, 1), 10: (5, -1), 11: (-29, -2), 12: (-30, 0), 13: (-30, -24),
         14: (-40, -22), 15: (-36, -18), 16: (-30, -14), 17: (-30, -20)}


def build():
    f = TTFont(SRC)
    g = f["glyf"]["one"]
    assert len(g.coordinates) == 24 and list(g.endPtsOfContours) == [23], "Cinzel's 1 changed: re-measure FLAG"
    for i, xy in FLAG.items():
        g.coordinates[i] = xy
    g.recalcBounds(f["glyf"])
    adv, _ = f["hmtx"]["one"]
    f["hmtx"]["one"] = (adv, g.xMin)   # the left side bearing is the glyph's new left edge (the flag's tip); same advance
    tvs = f["gvar"].variations["one"]
    assert len(tvs) == 1 and tvs[0].axes == {"wght": (0.0, 1.0, 1.0)}, "Cinzel's 1 has new masters: re-measure DELTA"
    for i, d in DELTA.items():
        tvs[0].coordinates[i] = d
    for rec in f["name"].names:
        s = rec.toUnicode()
        if "Cinzel" in s:
            rec.string = s.replace("Cinzel", "Cinzel Flag1")
    f.save(OUT)
    return OUT


def compare():
    from PIL import Image, ImageDraw, ImageFont
    rows = []
    for path in (SRC, OUT):
        for w in (600, 700):
            ft = ImageFont.truetype(path, 120)
            ft.set_variation_by_axes([w])
            im = Image.new("L", (1500, 150), 0)
            ImageDraw.Draw(im).text((10, 5), "P1 1110 I'M PLAYER 1 +150 POT 1", font=ft, fill=255)
            rows.append(im)
    out = Image.new("L", (1500, 150 * len(rows)), 0)
    for k, im in enumerate(rows):
        out.paste(im, (0, 150 * k))
    out.save("scratch/build038e/s4/one/compare.png")


if __name__ == "__main__":
    print(build())
    if "--compare" in sys.argv:
        compare()

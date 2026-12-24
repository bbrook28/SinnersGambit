"""Stage 8b: the Master's laugh, a free hand cut of the relit Master (Ben's card "Free hand cut (Rec.)", 2026-12-05: no
credits; the head and jaw, and the shoulders, moved in code the way the Wrath puppet works).

    python tools/master_cut.py  ->  assets/art/master/purgatory/{bust,skull,jaw}.png
                                    build/main_screen/stage8b/cut_check.png (the outlines on a gridded 3x view)

Source: assets/art/master/master_fiddle.png (998 px, the relit piece, Room.MARKS are measured on it). The cut is
BUST, head and shoulders (crown, hood, skull, the fiddle and bow where they cross him); its pieces, in BUST's pixels:
- skull.png: the skull above the jaw (the cranium, eyes, nose and upper teeth), cut on hand-placed points (SKULL) on
  the skull's outline and the line between the upper and lower teeth;
- jaw.png: the lower jaw and lower teeth (JAW), hinged at JAW_HINGE (the ramus on the skull's right, as he faces us);
- bust.png: everything, with the skull and jaw places filled with the hood's dark (FILL), so a tilt of the skull or a
  drop of the jaw shows dark hood and an open mouth, not a second skull.
ui/table_screen.gd (_MasterRise) reads PIECES below by hand: keep the two in step (the at and hinge numbers).
Points were placed on scratch/stage8b/grid_skull.png (4x, 10 px grid) and checked on the cut_check picture.
"""
from PIL import Image, ImageDraw, ImageFilter
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SRC = os.path.join(ROOT, 'assets/art/master/master_fiddle.png')
OUT = os.path.join(ROOT, 'assets/art/master/purgatory')
CHECK = os.path.join(ROOT, 'build/main_screen/stage8b/cut_check.png')

BUST = (40, 0, 980, 580)          # in the 998 px piece: crown to shoulders, the bow's tip and the fiddle's scroll
SKULL = [(425, 262), (419, 240), (420, 212), (425, 185), (438, 160), (455, 145), (478, 136), (505, 134), (530, 142),
         (548, 155), (556, 185), (552, 212), (540, 235), (528, 252), (515, 260), (480, 263), (440, 264)]
JAW = [(418, 262), (440, 264), (460, 264), (480, 263), (500, 262), (515, 260), (527, 252), (532, 262), (525, 280),
       (512, 297), (495, 307), (475, 311), (455, 307), (438, 297), (426, 283)]
JAW_HINGE = (527, 256)            # the jaw turns about this point as it drops
NECK = (478, 300)                 # the skull tilts about this point
FILL = (22, 15, 17)               # the hood's dark, under the skull and the jaw


def mask(size, pts, off, grow=0, soft=0.0):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).polygon([(x - off[0], y - off[1]) for x, y in pts], fill=255)
    if grow:
        m = m.filter(ImageFilter.MaxFilter(grow * 2 + 1))
    if soft:
        m = m.filter(ImageFilter.GaussianBlur(soft))
    return m


def bbox(pts, pad=2):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    return (min(xs) - pad, min(ys) - pad, max(xs) + pad + 1, max(ys) + pad + 1)


def main():
    src = Image.open(SRC).convert('RGBA')
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.dirname(CHECK), exist_ok=True)
    bust = src.crop(BUST)
    off = (BUST[0], BUST[1])
    # the pieces: the source's pixels through a soft 0.6 px edge
    pieces = {}
    for name, pts in (('skull', SKULL), ('jaw', JAW)):
        box = bbox(pts)
        im = src.crop(box)
        m = mask(im.size, pts, box[:2], soft=0.6)
        a = Image.composite(im.getchannel('A'), Image.new('L', im.size, 0), m)
        im.putalpha(a)
        im.save(os.path.join(OUT, name + '.png'))
        pieces[name] = (box[0] - off[0], box[1] - off[1])
    # the bust: the skull's and the jaw's places, grown 3 px, filled with the hood's dark
    under = mask(bust.size, SKULL, off, grow=3, soft=1.5)
    under2 = mask(bust.size, JAW, off, grow=3, soft=1.5)
    both = Image.fromarray(__import__('numpy').maximum(__import__('numpy').array(under), __import__('numpy').array(under2)))
    dark = Image.new('RGBA', bust.size, FILL + (255,))
    filled = Image.composite(dark, bust, both)
    filled.putalpha(bust.getchannel('A'))
    filled.save(os.path.join(OUT, 'bust.png'))
    # the check: 2x, a 10 px grid (50 px yellow), the outlines, hinge and neck
    x0, y0, x1, y1 = 380, 100, 580, 330
    c = src.crop((x0, y0, x1, y1)).resize(((x1 - x0) * 3, (y1 - y0) * 3), Image.LANCZOS)
    v = Image.new('RGBA', c.size, (40, 90, 40, 255))
    v.alpha_composite(c)
    d = ImageDraw.Draw(v)
    for k in range(0, max(x1 - x0, y1 - y0) + 1, 10):
        col = (255, 255, 0, 255) if (x0 + k) % 50 == 0 else (255, 255, 255, 60)
        d.line([(k * 3, 0), (k * 3, v.height)], fill=col)
        col = (255, 255, 0, 255) if (y0 + k) % 50 == 0 else (255, 255, 255, 60)
        d.line([(0, k * 3), (v.width, k * 3)], fill=col)
        if k % 20 == 0:
            d.text((k * 3 + 2, 2), str(x0 + k), fill=(0, 255, 255, 255))
            d.text((2, k * 3 + 2), str(y0 + k), fill=(0, 255, 255, 255))
    for pts, col in ((SKULL, (0, 255, 255, 255)), (JAW, (255, 60, 200, 255))):
        q = [((x - x0) * 3, (y - y0) * 3) for x, y in pts]
        d.line(q + [q[0]], fill=col, width=2)
        for p in q:
            d.ellipse((p[0] - 3, p[1] - 3, p[0] + 3, p[1] + 3), outline=col)
    for p, col in ((JAW_HINGE, (255, 0, 0, 255)), (NECK, (0, 120, 255, 255))):
        q = ((p[0] - x0) * 3, (p[1] - y0) * 3)
        d.ellipse((q[0] - 6, q[1] - 6, q[0] + 6, q[1] + 6), outline=col, width=3)
    v.save(CHECK)
    print('bust', filled.size, 'pieces at', pieces, 'hinge', (JAW_HINGE[0] - off[0], JAW_HINGE[1] - off[1]),
          'neck', (NECK[0] - off[0], NECK[1] - off[1]))


if __name__ == '__main__':
    main()

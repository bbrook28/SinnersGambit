"""The Master's bowing and throw frames at twice the size (Ben, 2026-12-22, #78, "Version A (Recommended)"): 640 px frames
were drawn up to 3.3 times their own size on the main menu.
Run from the project folder, with Real-ESRGAN between the two steps (realesrgan-ncnn-vulkan v0.2.5.0, 20220424, from
github.com/xinntao/Real-ESRGAN; not in the repo; <dir> is any empty folder outside the project):
  python tools/master_sharp.py split <dir>
  realesrgan-ncnn-vulkan -i <dir>/in -o <dir>/up -n realesrgan-x4plus-anime -s 4
  python tools/master_sharp.py join <dir>
Reads  assets/art/master/raw/<name>_640.png (tools/master_edge.py makes them).
Writes assets/art/master/<name>.png: the same frames, 1280 px each. His picture is enlarged over black, so his painted
dark outline goes on round him, and his outline is enlarged by itself, so it is drawn sharp too. Sheets stay under 8,192 px a side (older iPhones).
"""
import os
import sys
import numpy as np
from PIL import Image

DIR = 'assets/art/master/'
OLD, NEW = 640, 1280
# file: (short name, frames, columns now, columns and rows written)
SHEETS = {'master_fiddle_bow_24f': ('bow', 24, 6, (6, 4)), 'master_fiddle_throw_14f': ('thr', 14, 7, (4, 4))}


def split(d):
    os.makedirs(d + '/in', exist_ok=True)
    os.makedirs(d + '/up', exist_ok=True)
    for name, (s, n, cols, _) in SHEETS.items():
        g = Image.open(DIR + 'raw/' + name + '_640.png').convert('RGBA')
        for f in range(n):
            x, y = f % cols * OLD, f // cols * OLD
            a = np.array(g.crop((x, y, x + OLD, y + OLD)))
            over = a[..., :3] * (a[..., 3:] / 255.0)
            Image.fromarray(over.astype(np.uint8)).save(f'{d}/in/{s}{f:02d}_color.png')
            Image.fromarray(np.repeat(a[..., 3:], 3, 2)).save(f'{d}/in/{s}{f:02d}.png')


def join(d):
    for name, (s, n, _, (cols, rows)) in SHEETS.items():
        out = Image.new('RGBA', (cols * NEW, rows * NEW))
        assert max(out.size) <= 8192 and cols * rows >= n
        for f in range(n):
            c = np.array(Image.open(f'{d}/up/{s}{f:02d}_color.png').convert('RGB').resize((NEW, NEW), Image.LANCZOS))
            a = np.array(Image.open(f'{d}/up/{s}{f:02d}.png').convert('L').resize((NEW, NEW), Image.BOX))
            a = np.where(a < 6, 0, np.where(a > 249, 255, a)).astype(np.uint8)
            c[a == 0] = 0
            out.paste(Image.fromarray(np.dstack([c, a]), 'RGBA'), (f % cols * NEW, f // cols * NEW))
        out.save(DIR + name + '.png', compress_level=9)
        print(DIR + name + '.png', out.size)


{'split': split, 'join': join}[sys.argv[1]](sys.argv[2])

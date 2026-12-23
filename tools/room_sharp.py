"""The main menu's wall and table top, sharper (Ben, 2026-12-23, #80, "Sharpen the same art (Recommended)", "Use both
(Recommended)"): on the iPad both were drawn larger than their own pixels.
Run from the project folder, after tools/menu_wall.py if the wall changed, with Real-ESRGAN between the two steps
(realesrgan-ncnn-vulkan v0.2.5.0, 20220424, from github.com/xinntao/Real-ESRGAN; not in the repo; <dir> is any empty
folder outside the project):
  python tools/room_sharp.py split <dir>
  realesrgan-ncnn-vulkan -i <dir>/in/sin_wall.png -o <dir>/up/sin_wall.png -n realesrgan-x4plus-anime -s 4
  realesrgan-ncnn-vulkan -i <dir>/in/table_top.png -o <dir>/up/table_top.png -n realesrgan-x4plus -s 4
  python tools/room_sharp.py join <dir>
Reads  assets/art/room/raw/<name>_1x.png: the pictures at their first size (tools/menu_wall.py writes the wall's).
Writes assets/art/room/<name>.png: the same picture, the wall at 1.5 times the size, the table at 2. The colors are
enlarged by the tool, the opacity by itself (the wall's says stone or glass: ui/room.gd's WALL_SHADER).
"""
import os
import sys
from PIL import Image

DIR = 'assets/art/room/'
SIZES = {'sin_wall': (2526, 3924), 'table_top': (2304, 4030)}


def split(d):
    os.makedirs(d + '/in', exist_ok=True)
    os.makedirs(d + '/up', exist_ok=True)
    for name in SIZES:
        Image.open(f'{DIR}raw/{name}_1x.png').convert('RGB').save(f'{d}/in/{name}.png')


def join(d):
    for name, size in SIZES.items():
        out = Image.open(f'{d}/up/{name}.png').convert('RGB').resize(size, Image.LANCZOS)
        out.putalpha(Image.open(f'{DIR}raw/{name}_1x.png').convert('RGBA').getchannel('A').resize(size, Image.BICUBIC))
        out.save(f'{DIR}{name}.png', optimize=True)
        print(name, out.size)


{'split': split, 'join': join}[sys.argv[1]](sys.argv[2])

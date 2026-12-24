"""Cleans the cut-out edge of the Master's bowing frames (Ben, 2026-12-22, "Smooth the art itself") and of his throw's
(Ben, 2026-12-22, #72, "Smooth them too (Recommended)"): the files came with every pixel wholly there or wholly clear, so
his outline showed as steps against the lit wall.
Run from the project folder: python tools/master_edge.py
Reads  assets/art/master/raw/<name>_hard.png, the files before this (their making: assets/art/master/README.md).
Writes assets/art/master/raw/<name>_640.png, which tools/master_sharp.py enlarges: the same frames; only pixels within REACH of the outline change.
Each frame is done alone, so nothing crosses from one to the next.
"""
import numpy as np
from PIL import Image
from scipy import ndimage as nd

DIR = 'assets/art/master/'
# each file, and how solid its thin pieces stay: Ben (#72, "Bring the hair back (Recommended)") wants the throw's bow hair
# at its earlier strength
NAMES = {'master_fiddle_bow_24f': .85, 'master_fiddle_throw_14f': 1.0}
CELL = 640
ROUND = 1.6    # pixels: the steps are rounded off over this much
REACH = 4      # pixels: no change farther than this from the outline
WIDTH = 0.22   # how far each side of the half-way line the edge fades (in shares of the rounded outline's slope)


def clean(f, thin):
    a = f[..., 3] > 127
    soft = nd.gaussian_filter(a.astype(np.float32), ROUND, mode='nearest')
    t = np.clip((soft - (.5 - WIDTH)) / (2 * WIDTH), 0, 1)
    t = t * t * (3 - 2 * t)
    # thin pieces (the bow's hair, a string's end) would melt: where he is thinner than the rounding, his own outline stays
    thick = nd.binary_dilation(nd.binary_opening(a, np.ones((5, 5), bool)), iterations=2)
    t = np.where(thick | ~nd.binary_dilation(a, iterations=1), t, np.maximum(t, a * thin))
    near = (nd.distance_transform_edt(a) <= REACH) & (nd.distance_transform_edt(~a) <= REACH)
    t = np.where(near, t, a)
    # a pixel newly half there takes the color of his nearest own pixel
    idx = nd.distance_transform_edt(~a, return_distances=False, return_indices=True)
    rgb = f[..., :3][idx[0], idx[1]]
    out = np.dstack([np.where(((t > 0) & ~a)[..., None], rgb, f[..., :3]), (t * 255 + .5).astype(np.uint8)])
    return out.astype(np.uint8)


def sheet(name, thin):
    out = DIR + 'raw/' + name + '_640.png'
    im = np.asarray(Image.open(DIR + 'raw/' + name + '_hard.png').convert('RGBA')).copy()
    for y in range(0, im.shape[0], CELL):
        for x in range(0, im.shape[1], CELL):
            im[y:y + CELL, x:x + CELL] = clean(im[y:y + CELL, x:x + CELL], thin)
    Image.fromarray(im, 'RGBA').save(out, optimize=True)
    print(out, im.shape)


for n, th in NAMES.items():
    sheet(n, th)

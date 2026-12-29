"""The pattern the room dies in when a player reaches 1000 (ui/table/dying_room.gd), from the trial clip Ben approved
(2026-12-26, "Clip looks great"; 2026-12-29, "It should animate exactly like the trial clip"): scratch/s125/decay.py's own
random numbers, so the rot takes the same shapes. One pixel a layout point, the iPhone's 393 x 852; a larger screen mirrors it.
Red: when each spot turns, early to late (0.5 is no change; RED_SPAN seconds across). Green: the thin veins that run ahead.
  python tools/rot_map.py   -> assets/art/look/rot_map.png"""
import numpy as np
from PIL import Image

W, H = 1179, 2556            # the trial's picture, 3 pixels a point
RED_SPAN = 0.8               # dying_room.gd ROT_SPAN: the same number


def noise(cell, seed):
    r = np.random.default_rng(seed)
    s = (int(W / cell) + 3, int(H / cell) + 3)
    grid = (r.random((s[1], s[0])) * 255).astype('uint8')
    return np.asarray(Image.fromarray(grid).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255 - .5


late = (noise(190, 1) * .55 + noise(70, 2) * .35 + noise(26, 3) * .22 + noise(9, 4) * .12) * .55
vein = 1 - np.clip(np.abs(noise(55, 5) + noise(20, 6) * .5) * 7, 0, 1)
red = late / RED_SPAN + .5
assert 0 < red.min() and red.max() < 1, (red.min(), red.max())
out = np.dstack([red, vein, np.zeros_like(red)])
small = out.reshape(H // 3, 3, W // 3, 3, 3).mean((1, 3))
Image.fromarray((small * 255 + .5).astype('uint8')).save('assets/art/look/rot_map.png', optimize=True)
print('rot_map.png', small.shape, 'red', red.min(), red.max())

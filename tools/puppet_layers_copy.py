# Not in use since 2026-12-26: Wrath's window is drawn pictures (tools/wrath_frames_copy.py). Running this would put the
# puppet back in front of them (ui/sin_live.gd takes puppet.json first).
# Stage 2 (2026-12-05): moves Wrath's puppet layers (Stage 1b's dark set, cut by build/art_pass/puppet/work/
# make_layers_dark.py from build/art_pass/puppet/wrath_window_dark.png with outline v2) from scratch/puppet_wrath/
# layers_dark/ into assets/art/runtime/sins/live/wrath/, and writes its puppet.json for ui/sin_puppet.gd.
# Each figure layer is cropped to the box of its visible pixels (less memory and overdraw); "at" is the crop's top-left
# in the still's pixels. The eye glow is a mask over the head, so it is cropped to the head's box, not its own.
# The background stays whole (640 x 820). Pivots and motion values are the prototype's (scratch/puppet_wrath/puppet.gd),
# the ones in the mp4s Ben approved, with one change: the eye glow's cycle starts at its middle (1.0) instead of its
# low (0.85), so at t = 0 the stack gives back the still and focus does not dim the eyes.
# Every source's sha12 is checked before it is used; the copies' sha12s go to build/art_pass/puppet/sha12_puppet.txt.
# Wrath's round 14 frames (idle_*, gesture_*, play.json) are taken out of the game folder by git (they stay in git's
# history and at build/art_pass/sins_live_v2/frames_raw/wrath_r14/, which is not touched).
# python tools/puppet_layers_copy.py
import hashlib, json, os
from PIL import Image
R = 'C:/Projects/SinnersGambit/'
SRC = R + 'scratch/puppet_wrath/layers_dark/'
DST = R + 'assets/art/runtime/sins/live/wrath/'
h = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()[:12]
WANT = {'background.png': '24d591d8be23', 'body.png': 'b61dbdc98052', 'arm_l.png': '8b314e6a3afb',
        'arm_r.png': '1fa9177695e6', 'head.png': '66a6657b08e6', 'eyes_glow.png': '097ca964f2e1'}
for f, w in WANT.items():
    assert h(SRC + f) == w, (f, h(SRC + f))
os.makedirs(DST, exist_ok=True)
lines = ['', '# Stage 2: the puppet layers in the game (tools/puppet_layers_copy.py)']
boxes = {}


def put(f, box):
    im = Image.open(SRC + f).convert('RGBA')
    assert im.size == (640, 820), (f, im.size)
    out = im.crop(box) if box else im
    if box:   # nothing visible may be cut off: outside the box every pixel is clear
        a = im.getchannel('A')
        a.paste(0, box)
        assert a.getbbox() is None, f
    out.save(DST + f, optimize=True)
    lines.append(f'{h(DST + f)}  {(DST + f).replace(R, "")}  <- {(SRC + f).replace(R, "")} ({h(SRC + f)}), box {box}')
    return [box[0], box[1]] if box else [0, 0]


at = {'background.png': put('background.png', None)}
PAD = 2   # clear pixels kept round each box, so the edge filters against clear, as in the whole layer


def padded(b):
    return (max(0, b[0] - PAD), max(0, b[1] - PAD), min(640, b[2] + PAD), min(820, b[3] + PAD))


for f in ['body.png', 'arm_l.png', 'arm_r.png', 'head.png']:
    boxes[f] = padded(Image.open(SRC + f).getchannel('A').getbbox())
    at[f] = put(f, boxes[f])
glow_box = Image.open(SRC + 'eyes_glow.png').getchannel('A').getbbox()
hb = boxes['head.png']
assert hb[0] <= glow_box[0] and hb[1] <= glow_box[1] and glow_box[2] <= hb[2] and glow_box[3] <= hb[3], 'glow outside head'
put('eyes_glow.png', hb)

spec = {
    'kind': 'puppet',
    'note': 'Wrath, Stage 2 (2026-12-05). Layers cut from wrath_window.png (the dark still, Stage 1b). Read by ui/sin_puppet.gd.',
    'size': [640, 820],
    'still': 'res://assets/art/runtime/sins/wrath_window.png',
    'step_fps': 8,
    'span_s': 840,
    'layers': [
        {'file': 'background.png', 'role': 'background', 'at': at['background.png']},
        {'file': 'body.png', 'role': 'body', 'at': at['body.png'], 'pivot': [320, 725]},
        {'file': 'arm_l.png', 'role': 'arm', 'at': at['arm_l.png'], 'pivot': [51, 354], 'tremble_sign': 1},
        {'file': 'arm_r.png', 'role': 'arm', 'at': at['arm_r.png'], 'pivot': [592, 359], 'tremble_sign': -1},
        {'file': 'head.png', 'role': 'head', 'at': at['head.png'], 'pivot': [319, 412], 'glow': 'eyes_glow.png'},
    ],
    'motion': {
        'breath_s': 4.0, 'breath_scale': 0.008,
        'tilt_deg': 1.0, 'tilt_s': 7.0,
        'glow_lo': 0.85, 'glow_hi': 1.15, 'glow_s': 3.0,
        'gesture_every': [8.0, 12.0], 'gesture_s': 2.0, 'gesture_in': 0.4, 'gesture_out': 0.6,
        'chin_deg': -2.0, 'tremble_px': 1.5, 'tremble_hz': 12.0, 'glow_flare': 1.6, 'shoulder_rise': 3.0,
        'seed': 7,
    },
}
json.dump(spec, open(DST + 'puppet.json', 'w'), indent=1)
lines.append(f'{h(DST + "puppet.json")}  {(DST + "puppet.json").replace(R, "")}')
open(R + 'build/art_pass/puppet/sha12_puppet.txt', 'a').write('\n'.join(lines) + '\n')
print('\n'.join(lines))
print('total', sum(os.path.getsize(DST + f) for f in WANT), 'bytes')

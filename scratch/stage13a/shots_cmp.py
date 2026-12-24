# Stage 13a: the audit's iPhone shots against 12j's (Stage 13b: python shots_cmp.py <before dir> <after dir>), pixel for pixel; the JSON sidecars with Godot's per-run node
# numbers (@Type@N) and object ids (#N) masked.  python scratch/stage13a/shots_cmp.py
import os, re, sys, numpy as np
from PIL import Image
a = sys.argv[1] if len(sys.argv) > 2 else 'build/main_screen/stage12j/shots_iphone'; b = sys.argv[2] if len(sys.argv) > 2 else 'build/main_screen/stage13a/shots_iphone'
A, B = set(os.listdir(a)), set(os.listdir(b))
print('only 12j:', sorted(A - B), 'only 13a:', sorted(B - A))
png = sorted(f for f in A & B if f.endswith('.png'))
dp = [f for f in png if not np.array_equal(np.asarray(Image.open(os.path.join(a, f)).convert('RGBA')), np.asarray(Image.open(os.path.join(b, f)).convert('RGBA')))]
print(len(png), 'pictures,', len(dp), 'differ', dp)
n = lambda p: re.sub(r'#-?\d+>', '#N>', re.sub(r'@(\w+)@\d+', r'@\1@N', open(p, encoding='utf-8').read()))
js = sorted(f for f in A & B if f.endswith('.json'))
dj = [f for f in js if n(os.path.join(a, f)) != n(os.path.join(b, f))]
print(len(js), 'json,', len(dj), 'differ (masked)', dj)

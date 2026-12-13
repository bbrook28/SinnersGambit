#!/usr/bin/env bash
# Stage 13b: a contact sheet of each clip at 2 frames a second (every 15th frame of 30), cropped to the iPhone view.
cd "$(dirname "$0")/../.."
D=build/main_screen/stage13b
mkdir -p $D/sheets
for c in "$@"; do
	T=$(mktemp -d)
	python - "$D/frames/$c" "$T" <<'PY'
import sys, os
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
names = sorted(f for f in os.listdir(src) if f.endswith('.png'))
for k, n in enumerate(names[::15]):
    im = Image.open(os.path.join(src, n)).convert('RGB')
    im.save(os.path.join(dst, '%03d.png' % k))
PY
	python tools/contact_sheet.py "$T" "$D/sheets/$c.png"
	rm -rf "$T"
done

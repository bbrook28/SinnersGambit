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
	# under 2 MB: a larger sheet is saved as JPEG (quality 85) instead
	python - "$D/sheets/$c.png" <<'PY'
import sys, os
from PIL import Image
p = sys.argv[1]
if os.path.getsize(p) > 2_000_000:
    im = Image.open(p).convert('RGB')
    j = p[:-4] + '.jpg'
    done = False
    while not done:
        for q in (85, 75, 65, 55):   # the first quality that keeps it under 2 MB
            im.save(j, quality=q)
            if os.path.getsize(j) <= 2_000_000:
                done = True
                break
        if not done:   # a long clip's sheet: 0.8 of its size, then the qualities again
            im = im.resize((int(im.width * 0.8), int(im.height * 0.8)), Image.LANCZOS)
    os.remove(p)
    print(os.path.basename(j), os.path.getsize(j), "bytes, quality", q, "width", im.width)
PY
	rm -rf "$T"
done

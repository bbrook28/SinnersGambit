#!/usr/bin/env python3
"""python3 tools/contact_sheet.py [src_dir] [out.png]: every PNG in src_dir (sorted), 3 across, full size."""
import sys, os
from PIL import Image
src = sys.argv[1] if len(sys.argv) > 1 else "build/build_shots"
out = sys.argv[2] if len(sys.argv) > 2 else "docs/layout-mock/build_sheet.png"
names = sorted(f for f in os.listdir(src) if f.endswith(".png"))
ims = [Image.open(os.path.join(src, n)).convert("RGB") for n in names]
w, h = ims[0].size
g = 40
rows = (len(ims) + 2) // 3
sheet = Image.new("RGB", (3 * w + 4 * g, rows * h + (rows + 1) * g), (11, 9, 13))
for k, im in enumerate(ims):
    sheet.paste(im, (g + (k % 3) * (w + g), g + (k // 3) * (h + g)))
sheet.save(out)
print(out, sheet.size, len(ims), "screens")

"""Stage 7c step 4 (in tools/ since Stage 7e): the table header's gaps, measured on the picture.
Each text's box is its ink: the pixels that differ between the full picture and the one with that text cleared
(tools/header_shots.gd). Writes gaps.txt (points) and overlay.png (the header at the picture's own pixels,
3 a point, each ink box outlined, the rim's inner edge as a line).
python tools/header_boxes.py build/main_screen/stage7c/header_before_iphone
"""
import json, sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

d = Path(sys.argv[1])
info = json.loads((d / "info.json").read_text())
k = info["pt_k"]
full = Image.open(d / "full.png").convert("RGB")
tx, ty, tw, th = info["table"]
rim = info["rim_pt"] * k
ink = {}
for name, p in info["parts"].items():
    other = Image.open(d / f"no_{name}.png").convert("RGB")
    diff = ImageChops.difference(full, other).convert("L").point(lambda v: 255 if v > 24 else 0)
    bx, by, bw, bh = p["box"]
    # look only near the text's own box (a cleared text changes nothing else)
    region = (int(bx) - 30, int(by) - 30, int(bx + bw) + 30, int(by + bh) + 30)
    bb = diff.crop(region).getbbox()
    if bb is None:
        print("no ink found for", name)
        continue
    ink[name] = (region[0] + bb[0], region[1] + bb[1], region[0] + bb[2], region[1] + bb[3])

L = tx + rim            # the rim's inner edge
T = ty + rim
R = tx + tw - rim
B = ty + th - rim
pt = lambda v: v / k
out = [f"{info['device']}: {'roomy' if info['roomy'] else 'tight'} table, {pt(tw):.1f} x {pt(th):.1f} pt, rim {info['rim_pt']} pt; gaps in points, ink to ink"]
for n in ["name", "score", "line"]:
    if n in ink:
        out.append(f"rim's inner edge to the {n}'s left ink: {pt(ink[n][0] - L):.1f}")
dx, dy, dw, dh = info["die0"]
out.append(f"rim's inner edge to the first die's left: {pt(dx - L):.1f}")
out.append(f"the dice's foot to the rim's inner edge: {pt(B - (dy + dh)):.1f}")
px, py, pw, ph = info["pot_dish"]
out.append(f"the pot dish's right to the rim's inner edge: {pt(R - (px + pw)):.1f}")
out.append(f"rim's inner edge (top) to the pot dish's top: {pt(py - T):.1f}")
top = "name" if "name" in ink else "score"
out.append(f"rim's inner edge (top) to the {top}'s ink top: {pt(ink[top][1] - T):.1f}")
if "name" in ink:
    out.append(f"name's ink foot to the score's ink top: {pt(ink['score'][1] - ink['name'][3]):.1f}")
    out.append(f"score's ink foot to its line's ink top: {pt(ink['line'][1] - ink['score'][3]):.1f}")
    out.append(f"pot dish's top against the name's ink top (cap height): {pt(py - ink['name'][1]):+.1f}")
    blk_mid = (ink["name"][1] + ink["score"][3]) / 2
    out.append(f"pot dish's middle against the middle of the name and score block: {pt(py + ph / 2 - blk_mid):+.1f}")
else:
    out.append(f"score's right ink to its line's left ink: {pt(ink['line'][0] - ink['score'][2]):.1f}")
    out.append(f"pot dish's middle against the score's ink middle: {pt(py + ph / 2 - (ink['score'][1] + ink['score'][3]) / 2):+.1f}")
if "pot" in ink:
    out.append(f"POT's words, ink: {pt(ink['pot'][2] - ink['pot'][0]):.1f} x {pt(ink['pot'][3] - ink['pot'][1]):.1f}, middle off the dish's middle by {pt((ink['pot'][0] + ink['pot'][2]) / 2 - (px + pw / 2)):+.1f}, {pt((ink['pot'][1] + ink['pot'][3]) / 2 - (py + ph / 2)):+.1f}")
(d / "gaps.txt").write_text("\n".join(out) + "\n", encoding="utf-8")
print("\n".join(out))

crop_box = (int(tx) - 12, int(ty) - 12, int(tx + tw) + 12, int(min(ty + th, max(v[3] for v in ink.values()) + 60)))
plain = full.crop(crop_box)
plain.save(d / "header.png")
im = full.copy()
dr = ImageDraw.Draw(im)
for v in ink.values():
    dr.rectangle((v[0], v[1], v[2] - 1, v[3] - 1), outline=(0, 255, 255), width=1)
dr.rectangle((px, py, px + pw - 1, py + ph - 1), outline=(255, 255, 0), width=1)
dr.rectangle((dx, dy, dx + dw - 1, dy + dh - 1), outline=(255, 255, 0), width=1)
dr.rectangle((L, T, R - 1, B - 1), outline=(255, 0, 255), width=1)
im.crop(crop_box).save(d / "overlay.png")
print("ink boxes from the table's top-left, points (x0, y0, x1, y1):")
for n, v in ink.items():
    print(" ", n, [round(pt(v[0] - tx), 1), round(pt(v[1] - ty), 1), round(pt(v[2] - tx), 1), round(pt(v[3] - ty), 1)], "label box", [round(pt(info["parts"][n]["box"][0] - tx), 1), round(pt(info["parts"][n]["box"][1] - ty), 1), round(pt(info["parts"][n]["box"][2]), 1), round(pt(info["parts"][n]["box"][3]), 1)])

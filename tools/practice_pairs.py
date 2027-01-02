"""Stage 10e build: each practice picture (tools/practice_shots.gd) beside its storyboard frame, at 1:1.
python tools/practice_pairs.py [device ...]   (default: iphone iphone_max)
  build/main_screen/stage10e/frames/<iphone|max>/<step>.png  (the storyboard)
  build/main_screen/stage10e_build/shots/<device>/<step>.png  (built)
  -> build/main_screen/stage10e_build/cards/<device>/<step>.png and index.txt (which pairs, which have no frame)
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..", "build", "main_screen")
FRAMES = {"iphone": "iphone", "iphone_max": "max"}
GAP, HEAD = 40, 110


def font(sz):
    for f in ["C:/Windows/Fonts/arial.ttf", "/Library/Fonts/Arial.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if os.path.exists(f):
            return ImageFont.truetype(f, sz)
    return ImageFont.load_default()


def main(devices):
    f = font(46)
    for dev in devices:
        shots = os.path.join(ROOT, "stage10e_build", "shots", dev)
        frames = os.path.join(ROOT, "stage10e", "frames", FRAMES[dev])
        out = os.path.join(ROOT, "stage10e_build", "cards", dev)
        os.makedirs(out, exist_ok=True)
        lines = []
        for name in sorted(os.listdir(shots)):
            if not name.endswith(".png"):
                continue
            b = Image.open(os.path.join(shots, name)).convert("RGB")
            fp = os.path.join(frames, name)
            a = Image.open(fp).convert("RGB") if os.path.exists(fp) else None
            w, h = b.size
            sheet = Image.new("RGB", (w * 2 + GAP, h + HEAD), (24, 24, 24))
            d = ImageDraw.Draw(sheet)
            step = name[:-4]
            if a is not None:
                if a.size != b.size:
                    lines.append("%s: storyboard frame is %s, built %s (frame scaled to fit)" % (step, a.size, b.size))
                    a = a.resize(b.size, Image.LANCZOS)
                sheet.paste(a, (0, HEAD))
                d.text((20, 30), "%s  storyboard" % step, fill=(230, 230, 230), font=f)
                lines.append("%s: paired" % step)
            else:
                d.text((20, 30), "%s  no storyboard frame (a step added in the build)" % step, fill=(230, 180, 120), font=f)
                lines.append("%s: no storyboard frame" % step)
            sheet.paste(b, (w + GAP, HEAD))
            d.text((w + GAP + 20, 30), "%s  built" % step, fill=(230, 230, 230), font=f)
            sheet.save(os.path.join(out, name))
        missing = sorted(set(n[:-4] for n in os.listdir(frames) if n.endswith(".png")) - set(n[:-4] for n in os.listdir(shots)))
        lines.append("storyboard frames with no built picture: " + ", ".join(missing))
        open(os.path.join(out, "index.txt"), "w").write("\n".join(lines) + "\n")
        print(dev, len(lines) - 1, "pictures;", lines[-1])


if __name__ == "__main__":
    main(sys.argv[1:] or ["iphone", "iphone_max"])

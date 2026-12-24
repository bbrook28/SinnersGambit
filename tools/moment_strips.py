"""Stage 11d3, part 2: each moment's frames under its 11c storyboard frames, and the clips.

python tools/moment_strips.py build/main_screen/stage11d3/moments

Reads <dir>/frames/<moment>_<device>/NNN.png (tools/moment_shots.gd, frame NNN = T * 30 from the moment's start) and the
11c storyboard frames build/main_screen/stage11c/mockups/<iphone|max>/<moment>_tNNNN.png (the awakening's are
awaken_vA_*). Writes <dir>/strip_<moment>_<device>.png: the mock's frames on top (labelled "11c T s"), the build's at the
same times under them ("built T s"), each at half the phone's pixels. With <dir>/frames/<moment>_<device>_all/ (all=1)
it writes <dir>/clip_<moment>_<device>.mp4 at 30 frames a second (ffmpeg on the PATH).
"""
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MOCK = os.path.join(ROOT, "build", "main_screen", "stage11c", "mockups")
TIMES = {"awaken": [0.0, 0.5, 1.1, 1.5, 2.5], "hit": [0.0, 0.25, 0.6, 1.0], "cross": [0.2, 0.6, 1.2, 2.4],
         "final_open": [0.1, 0.6, 1.3], "free": [0.25, 0.8], "escape": [0.0, 0.3, 0.6, 1.5]}
MOCK_NAME = {"awaken": "awaken_vA"}


def font(size):
    for f in ["arial.ttf", "DejaVuSans.ttf"]:
        try:
            return ImageFont.truetype(f, size)
        except OSError:
            pass
    return ImageFont.load_default()


def main(base):
    frames = os.path.join(base, "frames")
    f = font(40)
    for moment, times in TIMES.items():
        for dev, mdir in [("iphone", "iphone"), ("iphone_max", "max")]:
            src = os.path.join(frames, "%s_%s" % (moment, dev))
            if not os.path.isdir(src):
                print("skip", src)
                continue
            cells = []
            for t in times:
                mock = os.path.join(MOCK, mdir, "%s_t%04d.png" % (MOCK_NAME.get(moment, moment), int(round(t * 1000))))
                built = os.path.join(src, "%03d.png" % int(round(t * 30)))
                cells.append((t, mock if os.path.exists(mock) else None, built if os.path.exists(built) else None))
            w, h = Image.open(next(c[2] for c in cells if c[2])).size
            cw, ch = w // 2, h // 2
            lab = 60
            sheet = Image.new("RGB", (cw * len(cells), (ch + lab) * 2), (245, 245, 245))
            d = ImageDraw.Draw(sheet)
            for i, (t, mock, built) in enumerate(cells):
                for row, (path, word) in enumerate([(mock, "11c"), (built, "built")]):
                    y = row * (ch + lab)
                    d.text((i * cw + 10, y + 8), "%s %.2f s" % (word, t), fill=(0, 0, 0), font=f)
                    if path:
                        sheet.paste(Image.open(path).convert("RGB").resize((cw, ch), Image.LANCZOS), (i * cw, y + lab))
                    else:
                        d.text((i * cw + 10, y + lab + 10), "(none)", fill=(120, 0, 0), font=f)
            out = os.path.join(base, "strip_%s_%s.png" % (moment, dev))
            sheet.save(out)
            print("wrote", out)
            alld = src + "_all"
            if os.path.isdir(alld):
                clip = os.path.join(base, "clip_%s_%s.mp4" % (moment, dev))
                subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", os.path.join(alld, "%03d.png"),
                                "-vf", "scale=trunc(iw/2)*2:trunc(ih/2)*2", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", clip], check=True)
                print("wrote", clip)


if __name__ == "__main__":
    main(sys.argv[1])

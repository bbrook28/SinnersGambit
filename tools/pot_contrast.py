"""The pot's number's contrast, frame by frame (Stage 8i: "measure the number's contrast in the worst frame").

Two runs of tools/motion_clips.gd at the same fixed frame rate give the same frames, one with "POT n" drawn and one with
its ink hidden (potlabel=0):
  godot --path . --audio-driver Dummy --fixed-fps 30 --script res://tools/motion_clips.gd -- clip=pot frames=<dir>/on
  godot --path . --audio-driver Dummy --fixed-fps 30 --script res://tools/motion_clips.gd -- clip=pot frames=<dir>/off potlabel=0
  python tools/pot_contrast.py <dir>
The letters' pixels are where the two runs differ most (a frame over the empty dish; the number does not move: the
tests check it); only frames with the number drawn and at that place count.
In every frame: the ink's luminance is the 90th percentile of the drawn run over the letters' cores, and what is under
the letters is the hidden run over the letters grown by 1 px, taken at its 95th percentile (the brightest of it, not
the mean). Contrast as WCAG 2 computes it. Prints the worst frames and writes <dir>/pot_contrast.txt.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage


def lum(rgb):
    c = rgb / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return 0.2126 * c[..., 0] + 0.7152 * c[..., 1] + 0.0722 * c[..., 2]


def main(d: Path) -> None:
    rects = {}
    for line in (d / "on" / "pot_label.txt").read_text().split("\n"):
        if line.strip():
            f, x, y, w, hh = line.split()
            rects[int(f)] = tuple(float(v) for v in (x, y, w, hh))
    frames = sorted(int(p.stem) for p in (d / "on").glob("*.png") if (d / "off" / p.name).exists())
    frames = [f for f in frames if f in rects]
    if not frames:
        sys.exit("no frames with the pot's number in both runs")
    # the turn screen's number: its rect in most frames (before the table is up it may be elsewhere or hidden)
    keep = max(set(rects[f] for f in frames), key=lambda r: sum(1 for f in frames if rects[f] == r))
    frames = [f for f in frames if rects[f] == keep]
    x, y, w, hh = keep
    box = (int(x), int(y), int(np.ceil(x + w)), int(np.ceil(y + hh)))

    def load(run, f):
        return np.asarray(Image.open(d / run / ("%03d.png" % f)).convert("RGB").crop(box), dtype=np.float64)

    def letters_of(f):
        return np.abs(load("on", f) - load("off", f)).max(axis=2) > 24

    # the letters: from the frame where the most of them differ (the empty dish, the ink plainly over the dark)
    counts = {f: int(letters_of(f).sum()) for f in frames[:: max(1, len(frames) // 40)]}
    ref = max(counts, key=counts.get)
    letters = letters_of(ref)
    frames = [f for f in frames if int(letters_of(f).sum()) > 0]   # frames where the number is drawn at all
    if letters.sum() < 20:
        sys.exit("found no letters (%d px)" % letters.sum())
    core = ndimage.binary_erosion(letters)
    if core.sum() < 10:
        core = letters
    under = ndimage.binary_dilation(letters, iterations=1)
    rows = []
    for f in frames:
        if rects[f] != rects[frames[0]]:
            rows.append((f, None, None, None, "the number moved"))
            continue
        on, off = load("on", f), load("off", f)
        ink = float(np.percentile(lum(on)[core], 90))
        bg = float(np.percentile(lum(off)[under], 95))
        hi, lo = max(ink, bg), min(ink, bg)
        rows.append((f, (hi + 0.05) / (lo + 0.05), ink, bg, ""))
    good = [r for r in rows if r[1] is not None]
    worst = sorted(good, key=lambda r: r[1])[:5]
    out = ["pot's number, %d frames, letters %d px from frame %d (box %s)" % (len(frames), int(letters.sum()), ref, box)]
    out.append("worst: frame %d, %.2f : 1 (ink %.3f, under %.3f)" % (worst[0][0], worst[0][1], worst[0][2], worst[0][3]))
    out.append("frame %d (the letters' frame): %.2f : 1" % (ref, [r[1] for r in good if r[0] == ref][0]))
    out.append("five worst: " + ", ".join("%d %.2f" % (r[0], r[1]) for r in worst))
    out += ["%d %s" % (r[0], ("%.2f ink %.3f under %.3f" % (r[1], r[2], r[3])) if r[1] else r[4]) for r in rows]
    (d / "pot_contrast.txt").write_text("\n".join(out) + "\n")
    print("\n".join(out[:4]))


if __name__ == "__main__":
    main(Path(sys.argv[1]))

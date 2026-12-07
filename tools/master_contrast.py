"""Stage 8b: the table's words over the Master, frame by frame, and how light he is against PURGATORY and the dice.

Two runs of tools/motion_clips.gd at the same fixed frame rate give the same frames, one with the words drawn and one
with them hidden (inks=0); each writes labels.txt (frame, word, rect in the view's pixels, the alpha it is drawn at):
  godot --path . --audio-driver Dummy --fixed-fps 30 --script res://tools/motion_clips.gd -- clip=fall frames=<dir>/on
  godot --path . --audio-driver Dummy --fixed-fps 30 --script res://tools/motion_clips.gd -- clip=fall frames=<dir>/off inks=0
  python tools/master_contrast.py <dir> [<dir> ...]
Frames before FROM (10: the page fades in over its first 0.22 s, which the words' own alpha does not show) are skipped.
Per word and frame (words drawn at alpha 0.95 or more only; a word faded out is not read), the method of
scratch/stage6b/contrast.py (the storyboard's): the faces (pixels the word changes by at least half of the most it
changes any, less their outermost pixel), "under mean" (the faces' mean luminance against the same pixels without the
word) and "under worst 5%" (against the level only 5% of those pixels pass: the brightest twentieth under light ink, the
darkest under dark ink), WCAG 2 ratios. Marks: 3 : 1 for PURGATORY (40 pt) and the big number, 4.5 : 1 for the rest.
"over him" counts only frames where he is drawn (alpha > 0) and the word's rect meets his.
His light: in the frames he is fully up and not laughing (his alpha 1), the luminance of his pixels (the hidden run
against its last frame, where he is gone: pixels that differ by 0.03 or more), mean and 95th percentile; PURGATORY's
faces' mean; and the dice's faces under him (the hidden run's 90th percentile in the row under his rect). Numbers only.
Writes <dir>/master_contrast.txt.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

FROM = 10
MARK = {"banner": 3.0, "score": 3.0, "line": 4.5, "name": 4.5, "hint": 4.5}


def rel(a):
    l = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    return 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]


def ratio(a, b):
    hi, lo = max(a, b), min(a, b)
    return (hi + 0.05) / (lo + 0.05)


def shrink(m, r):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(2 * r + 1))) > 127


def labels(path):
    out = {}
    for line in path.read_text().split("\n"):
        p = line.split()
        if len(p) == 7:
            out.setdefault(int(p[0]), {})[p[1]] = tuple(float(v) for v in p[2:])
    return out


def img(d, run, f):
    return np.asarray(Image.open(d / run / ("%03d.png" % f)).convert("RGB"), dtype=np.float64) / 255.0


def meets(a, b):
    return a[0] < b[0] + b[2] and b[0] < a[0] + a[2] and a[1] < b[1] + b[3] and b[1] < a[1] + a[3]


def main(d: Path) -> str:
    lab = labels(d / "on" / "labels.txt")
    frames = sorted(f for f in lab if f >= FROM and (d / "off" / ("%03d.png" % f)).exists() and (d / "on" / ("%03d.png" % f)).exists())
    rows = {}
    light = []
    last_off = img(d, "off", frames[-1])
    for f in frames:
        w, wo = img(d, "on", f), img(d, "off", f)
        Lw, Lwo = rel(w), rel(wo)
        H, W = Lw.shape
        m = lab[f].get("master")
        up = m is not None and m[4] > 0.0
        for k, r in lab[f].items():
            if k == "master" or r[4] < 0.95:
                continue
            x0, y0 = max(0, int(r[0])), max(0, int(r[1]))
            x1, y1 = min(W, int(np.ceil(r[0] + r[2]))), min(H, int(np.ceil(r[1] + r[3])))
            if x1 - x0 < 2 or y1 - y0 < 2:
                continue
            diff = np.abs(w[y0:y1, x0:x1] - wo[y0:y1, x0:x1]).max(axis=2)
            if diff.max() < 0.06:
                continue
            core = (diff >= 0.5 * diff.max()) & (diff >= 0.06)
            faces = shrink(core, 1)
            if faces.sum() < 4:
                faces = core
            lf = float(Lw[y0:y1, x0:x1][faces].mean())
            under = Lwo[y0:y1, x0:x1][faces]
            lu = float(under.mean())
            worst = float(np.percentile(under, 95 if lf > lu else 5))
            over = up and meets(r, m[:4])
            rows.setdefault(k, []).append((f, over, ratio(lf, lu), ratio(lf, worst), lf))
        if m is not None and m[4] >= 0.999:
            x0, y0 = max(0, int(m[0])), max(0, int(m[1]))
            x1, y1 = min(W, int(m[0] + m[2])), min(H, int(m[1] + m[3]))
            him = np.abs(wo[y0:y1, x0:x1] - last_off[y0:y1, x0:x1]).max(axis=2) >= 0.03
            if him.sum() > 100:
                Lh = Lwo[y0:y1, x0:x1][him]
                dice = Lwo[y1 + 4:min(H, y1 + 4 + int(m[2] * 0.2)), x0:x1]
                light.append((f, float(Lh.mean()), float(np.percentile(Lh, 95)), float(np.percentile(dice, 90)) if dice.size else 0.0))
    out = ["%s" % d]
    for k in ("banner", "score", "line", "name", "hint"):
        if k not in rows:
            continue
        for label, sel in (("over him", [r for r in rows[k] if r[1]]), ("all frames", rows[k])):
            if not sel:
                out.append("  %-6s %-10s no frame" % (k, label))
                continue
            wf = min(sel, key=lambda r: r[3])
            mf = min(sel, key=lambda r: r[2])
            out.append("  %-6s %-10s %3d frames  under mean worst %.2f (frame %d)  under worst 5%% worst %.2f (frame %d)  mark %.1f  %s"
                       % (k, label, len(sel), mf[2], mf[0], wf[3], wf[0], MARK[k], "MET" if wf[3] >= MARK[k] else "NOT MET"))
    if light:
        ban = [r[4] for r in rows.get("banner", []) if r[1]]
        out.append("  his light, %d frames fully up: his mean luminance %.3f, his 95th percentile %.3f (worst frame %.3f); PURGATORY's faces' mean %.3f; the dice under him, 90th percentile %.3f"
                   % (len(light), np.mean([r[1] for r in light]), np.mean([r[2] for r in light]), max(r[2] for r in light),
                      np.mean(ban) if ban else float("nan"), np.mean([r[3] for r in light])))
    text = "\n".join(out)
    (d / "master_contrast.txt").write_text(text + "\n")
    return text


if __name__ == "__main__":
    for a in sys.argv[1:]:
        print(main(Path(a)))

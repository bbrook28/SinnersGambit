"""Stage 8b: the pips' contrast on the Master's carved dice in a rival row (24 pt), from the audit captures.
python tools/carved_pips.py build/<out> [shot]   (shot default b22_in_purgatory_before_roll: Player 3 held, their row
carved [1, 3, 2]; tools/audit_shots.gd writes the picture and a JSON of every control, each die with its face and seat)
In each carved die's rect (the JSON's meta "carved"), the inner 76% (the die's own rim left out): the pips are the
darkest pixels, as many as the pip area of that face on the menu die picture (each pip about 1.6% of the die's area at
this cut: measured below from the picture itself), and the face is the median of the rest. WCAG 2 ratio of the face's
median luminance to the pips' median; also the pips' 90th percentile (their lightest part) against the face's 10th (its
darkest). Numbers only. Writes <out>/carved_pips.txt.
"""
import glob, json, sys
from pathlib import Path

import numpy as np
from PIL import Image


def rel(a):
    a = a / 255.0
    l = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    return 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]


def ratio(a, b):
    hi, lo = max(a, b), min(a, b)
    return (hi + 0.05) / (lo + 0.05)


def pip_share(face):
    """The share of the menu die picture's inner 76% that is pip, by its own darkest pixels (luminance under 0.06)."""
    im = np.asarray(Image.open("assets/art/runtime/dice/%d.png" % face).convert("RGBA"), dtype=np.float64)
    h, w = im.shape[:2]
    m0, m1 = int(h * 0.12), int(h * 0.88)
    inner = im[m0:m1, m0:m1]
    L = rel(inner[..., :3])
    return float((L[inner[..., 3] > 200] < 0.06).mean())


def main(out: Path, shot: str) -> str:
    lines = []
    for jf in sorted(glob.glob(str(out / "shots_*" / (shot + ".json")))):
        d = json.load(open(jf, encoding="utf-8"))
        img = np.asarray(Image.open(jf[:-5] + ".png").convert("RGB"), dtype=np.float64)
        dice = [it for it in d["items"] if "m_carved" in it and "m_face" in it]
        lines.append("%s (%s): %d carved dice" % (shot, d["device"], len(dice)))
        for it in dice:
            x, y, w, h = int(it["x"]), int(it["y"]), int(it["w"]), int(it["h"])
            m = int(min(w, h) * 0.12)
            cut = img[y + m:y + h - m, x + m:x + w - m]
            L = rel(cut).ravel()
            face = int(it["m_face"])
            share = pip_share(face)
            k = max(4, int(len(L) * share))
            order = np.sort(L)
            pips, rest = order[:k], order[k:]
            lines.append("  seat %s face %d, %d x %d px (%.1f pt): pips %.3f, face %.3f -> %.2f : 1; pips' lightest 10%% %.3f vs face's darkest 10%% %.3f -> %.2f : 1"
                         % (it.get("m_seat", "?"), face, w, h, w / 3.0, float(np.median(pips)), float(np.median(rest)),
                            ratio(float(np.median(pips)), float(np.median(rest))), float(np.percentile(pips, 90)),
                            float(np.percentile(rest, 10)), ratio(float(np.percentile(pips, 90)), float(np.percentile(rest, 10)))))
    text = "\n".join(lines)
    (out / "carved_pips.txt").write_text(text + "\n")
    return text


if __name__ == "__main__":
    print(main(Path(sys.argv[1]), sys.argv[2] if len(sys.argv) > 2 else "b22_in_purgatory_before_roll"))

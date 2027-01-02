"""The players' dice faces (Stage 8, part C): cut from SpriteCook sheet 2bb095a0-1ab7-4075-9aae-75a6b78fda53
(job 5c44c71f, prompt 4 in build/main_screen/art_prompts.md; sheet sha12 8f4526dde100, 2048 x 1152, faces 1 to 6 in a
3 x 2 grid) into assets/art/runtime/dice/player/<n>.png.

Ben's cards after part B (2026-12-06, build/main_screen/MAIN_SCREEN_STAGES.md, "After part B"):
  "Use, light evened (Rec.)": each face is brought to the six's mean lightness: one gain per face, in linear light,
      set so the median luminance of its ivory (the middle 60% of the face, the pips and 14 px round them left out)
      equals the six's mean (gains about 0.94 to 1.05; the painted faces darken 11.8% from 1 to 6).
  "Keep it (Rec.)": the thin dark rim round each die stays.
Each face is cut by its alpha box and resampled to SIZE x SIZE, premultiplied (so no dark fringe comes in from the
see-through pixels): the faces are 408 to 421 wide and 396 to 401 tall, and the die they replace is square, so each
is squared (at most 5% across; this also takes out the 3.1% width spread). This squaring is the cut's own choice, not
Ben's; the handoff says so ("Keep squared (Rec.)", Ben, after part C).

Ben's card after part C (2026-12-07, "After part C"): "Yes, cool ivory a touch (Rec.)": the ivory a little cooler and
less yellow, so the faces differ from the Master's gold as well as by the rims, still ivory, not gray or white. Done in
CIELAB after the light evening: every pixel keeps its L* (so the evened light holds), its b* (yellow) is scaled by COOL_B
and its a* (red) by COOL_A. The ivory goes from about Lab (82, 1.8, 29) to (82, 0.9, 22); the silver edge and the ink,
near gray already, barely move. Stage 8d's handoff has the measured differences.

python tools/player_dice_cut.py <sheet.png> [out_dir]  ->  <out_dir>/1.png .. 6.png, and prints each face's gain
"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage
from skimage.color import rgb2lab, lab2rgb

SIZE = 256   # 72 pt (the largest table die) at 3x is 216 px; drawn with mipmaps, so 24 pt stays clean
COLS = [(197, 611), (802, 1221), (1422, 1842)]   # the sheet's three columns and two rows (alpha > 128 runs)
ROWS = [(118, 516), (622, 1023)]
COOL_B = 0.75   # the ivory's yellow (b*) kept, a fraction (Ben, "cool ivory a touch")
COOL_A = 0.5    # ... and its red (a*): toward neutral, not past it, so it does not turn green or gray


def to_lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def to_srgb(c):
    c = np.clip(c, 0.0, 1.0)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def lum(lin):
    return 0.2126 * lin[..., 0] + 0.7152 * lin[..., 1] + 0.0722 * lin[..., 2]


def ivory_mask(rgba):
    """The ivory a face's light is measured on: the middle 60%, the pips and 14 px round them left out."""
    a = rgba[..., 3]
    L = lum(to_lin(rgba[..., :3] / 255.0))
    h, w = a.shape
    dark = ndimage.binary_opening((L < 0.06) & (a > 250), iterations=2)
    inner = np.zeros_like(dark)
    inner[int(.12 * h):h - int(.12 * h), int(.12 * w):w - int(.12 * w)] = True
    dark &= inner
    lab, k = ndimage.label(dark)
    sizes = ndimage.sum(dark, lab, range(1, k + 1))
    pips = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s > 500])
    patch = np.zeros_like(dark)
    patch[int(.2 * h):int(.8 * h), int(.2 * w):int(.8 * w)] = True
    return patch & ~ndimage.binary_dilation(pips, iterations=14), int(len(set(lab[pips].ravel())))


def faces(sheet):
    src = np.array(Image.open(sheet).convert("RGBA")).astype(float)
    out = []
    for r in ROWS:
        for c in COLS:
            cell = src[r[0]:r[1] + 1, c[0]:c[1] + 1]
            ys, xs = np.nonzero(cell[..., 3] > 8)
            out.append(cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy())
    return out


def main():
    sheet = sys.argv[1]
    out_dir = sys.argv[2] if len(sys.argv) > 2 else "assets/art/runtime/dice/player"
    os.makedirs(out_dir, exist_ok=True)
    cut = faces(sheet)
    meds = []
    for n, f in enumerate(cut, 1):
        m, pips = ivory_mask(f)
        if pips != n:
            raise SystemExit(f"face {n}: {pips} pips found")   # the sheet is not the one this tool was written for
        meds.append(float(np.median(lum(to_lin(f[..., :3] / 255.0))[m])))
    target = float(np.mean(meds))
    for n, f in enumerate(cut, 1):
        gain = target / meds[n - 1]
        rgb = to_srgb(to_lin(f[..., :3] / 255.0) * gain)
        lab = rgb2lab(rgb)
        lab[..., 1] *= COOL_A
        lab[..., 2] *= COOL_B
        rgb = np.clip(lab2rgb(lab), 0.0, 1.0)
        a = f[..., 3:] / 255.0
        pre = np.concatenate([rgb * a, a], axis=-1)   # premultiplied for the resample
        big = Image.fromarray((pre * 255.0 + 0.5).astype(np.uint8), "RGBA")
        small = np.array(big.resize((SIZE, SIZE), Image.LANCZOS)).astype(float) / 255.0
        al = small[..., 3:]
        col = np.where(al > 0.0, small[..., :3] / np.maximum(al, 1e-6), 0.0)
        img = np.concatenate([np.clip(col, 0, 1), al], axis=-1)
        Image.fromarray((img * 255.0 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(out_dir, f"{n}.png"))
        print(f"face {n}: {f.shape[1]}x{f.shape[0]} -> {SIZE}x{SIZE}, ivory L {meds[n - 1]:.3f}, gain {gain:.3f}")
    print(f"mean ivory L {target:.3f}")


if __name__ == "__main__":
    main()

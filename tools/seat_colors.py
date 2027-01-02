"""Stage 7c step 2: the four seat colors as jewel tones. For a set of four colors: each one's WCAG luminance, the
least CIE Lab distance (dE76) between any two seats as seen with normal vision and with deuteranopia and protanopia
simulated (Machado, Oliveira and Fernandes 2009, severity 1.0, applied in linear RGB), and the least distance from a
seat to the colors that already mean something (gold, targetable teal, borrowed orange, danger red, leader silver, bone).
python tools/seat_colors.py            prints the current set, then searches
"""
import itertools, colorsys, sys
import numpy as np

M = {'normal': np.eye(3),
     'deuteranopia': np.array([[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]]),
     'protanopia': np.array([[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]])}
RESERVED = {'gold': 'd8b15a', 'teal': '3fd6c1', 'orange': 'ff9f43', 'danger': 'ff5c57', 'silver': 'c9cfdb', 'bone': 'efe6d2'}
CURRENT = ['ff8fc7', '6fb8ff', '7fe08a', 'c3a0ff']


def rgb(h):
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def lum(c):
    l = lin(c)
    return float(0.2126 * l[0] + 0.7152 * l[1] + 0.0722 * l[2])


def lab(l):   # linear sRGB -> CIE Lab (D65)
    l = np.clip(l, 0.0, 1.0)
    xyz = np.array([[0.4124564, 0.3575761, 0.1804375], [0.2126729, 0.7151522, 0.0721750], [0.0193339, 0.1191920, 0.9503041]]) @ l
    xyz = xyz / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16.0 / 116.0)
    return np.array([116.0 * f[1] - 16.0, 500.0 * (f[0] - f[1]), 200.0 * (f[1] - f[2])])


def seen(c, kind):
    return lab(M[kind] @ lin(c))


def report(cols):
    cs = [rgb(h) if isinstance(h, str) else h for h in cols]
    out = {}
    for kind in M:
        labs = [seen(c, kind) for c in cs]
        pair = min(float(np.linalg.norm(a - b)) for a, b in itertools.combinations(labs, 2))
        res = min(float(np.linalg.norm(a - seen(rgb(h), kind))) for a in labs for h in RESERVED.values())
        out[kind] = (pair, res)
    return out


def show(name, cols):
    r = report(cols)
    hx = [c if isinstance(c, str) else '%02x%02x%02x' % tuple(int(round(v * 255)) for v in c) for c in cols]
    print(name, ' '.join('#' + h for h in hx), 'L', ' '.join('%.2f' % lum(rgb(h)) for h in hx))
    for kind in M:
        print('   %-13s least between two seats %5.1f   least to a reserved color %5.1f' % (kind, r[kind][0], r[kind][1]))
    # which pair is the closest, per kind
    cs = [rgb(h) for h in hx]
    for kind in M:
        labs = [seen(c, kind) for c in cs]
        d = {(i + 1, j + 1): float(np.linalg.norm(labs[i] - labs[j])) for i, j in itertools.combinations(range(4), 2)}
        print('   %-13s' % kind, ' '.join('P%d-P%d %.0f' % (k[0], k[1], v) for k, v in sorted(d.items(), key=lambda kv: kv[1])))
    return hx


if __name__ == '__main__':
    show('current', CURRENT)
    if len(sys.argv) > 1:
        show('given', sys.argv[1:5])
        sys.exit()
    # the search: each seat keeps its hue family; deeper (more saturated, darker) than now, luminance at least LMIN
    LMIN = float(0.385)
    fam = [(325, 350), (200, 225), (135, 165), (262, 300)]   # rose, sapphire, emerald, amethyst (HSV hue, degrees)
    cands = []
    for lo, hi in fam:
        cs = []
        for hdeg in range(lo, hi + 1, 5):
            for s in (0.42, 0.50, 0.58, 0.66, 0.74, 0.82):
                for v in (0.70, 0.78, 0.86, 0.94, 1.0):
                    c = np.array(colorsys.hsv_to_rgb(hdeg / 360.0, s, v))
                    if LMIN <= lum(c) <= 0.52:
                        cs.append(c)
        cands.append(cs)
    print([len(c) for c in cands])
    pre = [[{k: seen(c, k) for k in M} for c in cs] for cs in cands]
    resv = {k: [seen(rgb(h), k) for h in RESERVED.values()] for k in M}
    resd = [[min(float(np.linalg.norm(p[k] - r)) for k in M for r in resv[k]) for p in ps] for ps in pre]
    best = []
    FLOOR = 14.0
    for idx in itertools.product(*[range(len(c)) for c in cands]):
        m = 1e9
        for k in M:
            for i, j in itertools.combinations(range(4), 2):
                d = float(np.linalg.norm(pre[i][idx[i]][k] - pre[j][idx[j]][k]))
                if d < m:
                    m = d
                    if m < FLOOR:
                        break
            if m < FLOOR:
                break
        if m < FLOOR:
            continue
        r = min(resd[i][idx[i]] for i in range(4))
        best.append((min(m, r * 2.0), m, r, idx))
    best.sort(reverse=True)
    for sc, m, r, idx in best[:8]:
        show('score %.1f (seats %.1f, reserved %.1f)' % (sc, m, r), [cands[i][idx[i]] for i in range(4)])

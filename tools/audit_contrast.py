"""Stage 7d check 5: text contrast on every captured state, candlelight at its brightest and the shine band on the gold
frame (tools/bright.gd), by Stage 7's fixed method (scratch/stage7c/built_contrast.py): each state drawn with
its text and with every text cleared by color; faces = the pixels a text changes by at least half of the most it changes
any (less their outermost pixel); WCAG ratio of the faces' mean against what is under them (mean, and the worst 5%).
Marks: 4.5 for text under 20 pt, 3.0 from 20 pt. Text drawn off (disabled, dimmed) is listed apart (WCAG exempts it).
python tools/audit_contrast.py [build/<out>] [device ...] -> <out>/contrast_<device>.txt, contrast_summary.txt
(default build/main_screen/stage7d)
Numbers only."""
import json, sys, glob, os
import numpy as np
from PIL import Image, ImageFilter
D = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1].startswith('build') else 'build/main_screen/stage7d'
ARGS = [a for a in sys.argv[1:] if a != D]

def lin(a): return np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
def rel(a):
    l = lin(a); return 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]
def ratio(a, b):
    hi, lo = max(a, b), min(a, b); return (hi + 0.05) / (lo + 0.05)
def shrink(m, r): return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(2 * r + 1))) > 127

def measure(dev):
    rows = []; skipped = 0
    for jf in sorted(glob.glob(f'{D}/bright_{dev}/*.json')):
        if jf.endswith('_index.json'): continue
        d = json.load(open(jf, encoding='utf-8')); name = d['shot']
        pw, po = f'{D}/bright_{dev}/{name}.png', f'{D}/bright_{dev}/{name}_without.png'
        if not os.path.exists(po): continue
        w = np.asarray(Image.open(pw).convert('RGB')).astype(float) / 255.0
        wo = np.asarray(Image.open(po).convert('RGB')).astype(float) / 255.0
        Lw, Lwo = rel(w), rel(wo); H, W = Lw.shape; cover = d.get('cover', -1)
        for it in d['items']:
            if not it.get('text', '').strip() or it['cls'] not in ('Label', 'Button', 'RichTextLabel'): continue
            if it['alpha'] <= 0.02 or it.get('top', 99) < cover or it.get('seen_w', 1) < 1 or it.get('seen_h', 1) < 1: continue
            x0, y0 = max(0, int(it['x'])), max(0, int(it['y']))
            x1, y1 = min(W, int(np.ceil(it['x'] + it['w']))), min(H, int(np.ceil(it['y'] + it['h'])))
            if x1 - x0 < 2 or y1 - y0 < 2: continue
            diff = np.abs(w[y0:y1, x0:x1] - wo[y0:y1, x0:x1]).max(axis=2)
            if diff.max() < 0.06: skipped += 1; continue
            core = (diff >= 0.5 * diff.max()) & (diff >= 0.06)
            faces = shrink(core, 1)
            if faces.sum() < 4: faces = core
            lf = float(Lw[y0:y1, x0:x1][faces].mean()); under = Lwo[y0:y1, x0:x1][faces]; lu = float(under.mean())
            lu5 = float(np.percentile(under, 95 if lf > lu else 5)); pt = it['font_px'] / 3.0
            off = bool(it.get('off')) or bool(it.get('disabled')) or it['alpha'] < 0.75
            rows.append(dict(state=name, text=it['text'].replace('\n', ' ')[:40], pt=pt, mean=ratio(lf, lu), worst=ratio(lf, lu5),
                             mark=3.0 if pt >= 19.5 else 4.5, off=off, ink=it.get('ink', ''), alpha=it['alpha'], path=it['path'][-50:]))
    return rows, skipped

summary = []
for dev in (ARGS or ['iphone', 'se', 'iphone17', 'iphone_max']):
    if not os.path.isdir(f'{D}/bright_{dev}'): continue
    rows, skipped = measure(dev)
    out = [f'{"state":34} {"text":42} {"pt":>4} {"under mean":>10} {"worst 5%":>9} mark  ink      note']
    for r in rows:
        note = '' if r['worst'] >= r['mark'] else ('under, off (exempt)' if r['off'] else 'UNDER')
        out.append(f'{r["state"][:34]:34} {r["text"]:42} {r["pt"]:4.0f} {r["mean"]:10.1f} {r["worst"]:9.1f} {r["mark"]:.1f}  {r["ink"]:8} {note}')
    live = [r for r in rows if not r['off']]
    under = [r for r in live if r['worst'] < r['mark']]; under_mean = [r for r in live if r['mean'] < r['mark']]
    # one line per distinct text and size
    seen = {}
    for r in under:
        k = (r['text'], round(r['pt']))
        if k not in seen or r['worst'] < seen[k]['worst']: seen[k] = dict(r, n=seen.get(k, {}).get('n', 0) + 1)
        else: seen[k]['n'] += 1
    states = len(set(r['state'] for r in rows))
    summary.append(f'== {dev}: {states} states, {len(rows)} texts measured ({len(live)} live, {len(rows) - len(live)} drawn off), {skipped} texts changed nothing when cleared (not measured)')
    summary.append(f'   live texts under their mark against the worst 5% under them: {len(under)} ({len(seen)} distinct); against the mean under them: {len(under_mean)}')
    lo = min(live, key=lambda r: r['worst']); summary.append(f'   lowest live: {lo["worst"]:.1f} worst, {lo["mean"]:.1f} mean: "{lo["text"]}" {lo["pt"]:.0f} pt, {lo["state"]}')
    for k, r in sorted(seen.items(), key=lambda kv: kv[1]['worst']):
        summary.append(f'   UNDER {r["worst"]:4.1f} worst {r["mean"]:4.1f} mean (mark {r["mark"]}) "{r["text"]}" {r["pt"]:.0f} pt {r["ink"]} in {r["n"]} state(s), lowest in {r["state"]} [{r["path"]}]')
    offu = [r for r in rows if r['off'] and r['worst'] < r['mark']]
    summary.append(f'   drawn off and under (exempt): {len(offu)}; lowest {min([r["worst"] for r in offu], default=0):.1f}')
    open(f'{D}/contrast_{dev}.txt', 'w', encoding='utf-8').write('\n'.join(out) + '\n')
open(f'{D}/contrast_summary.txt', 'w', encoding='utf-8').write('\n'.join(summary) + '\n')
print('\n'.join(summary))

"""Stage 7d audit: reads build/main_screen/stage7d/shots_<device>/*.json (tools/audit_shots.gd) and checks,
from the controls as drawn and the match's own numbers:
  sums    the dice, +N, the line under it, the plates, POT, against docs/step1-rules.md (4, 5, 6 score 40, 50, 60)
  layout  taps of 44 pt or more, everything inside the safe area, clipped or overflowing text, type sizes, Garamond >= 16
  gold    how many enabled gold frames (the one control to press) a screen shows
python tools/audit_sums.py [build/<out>]  ->  <out>/analysis_<device>.txt, sums.tsv (default build/main_screen/stage7d)
"""
import json, glob, os, re, sys, io

D = sys.argv[1] if len(sys.argv) > 1 else 'build/main_screen/stage7d'
DEVICES = ['iphone', 'se', 'iphone17', 'iphone_max']
SCALE = 3.0
SIZES_OK = {13, 16, 20, 24, 40, 56}   # 24: the ledger's total (Stage 8g)


def score(faces):
    return sum(f * 10 for f in faces if f >= 4)


def texts(items):
    return [it for it in items if it.get('text', '').strip() and it['cls'] in ('Label', 'Button')]


def run(dev):
    out = []
    sums = []
    files = sorted(glob.glob(f'{D}/shots_{dev}/*.json'))
    files = [f for f in files if not f.endswith('_index.json')]
    counts = dict(tap=0, safe=0, clip=0, size=0, gar=0, gold=0, sum=0)
    for f in files:
        d = json.load(open(f, encoding='utf-8'))
        name = d['shot']
        W, H = d['pt']
        t, b, l, r = d['safe']
        items = d['items']
        st = d['state']
        probs = []
        # the topmost overlay decides what is live: skip nothing, but note alpha
        cover = d.get('cover', -1)
        covered = [it for it in items if it['alpha'] > 0.02 and it.get('top', 99) < cover]
        # live: in the topmost layer that is up, and not scrolled or clipped out of sight
        vis = [it for it in items if it['alpha'] > 0.02 and it.get('top', 99) >= cover and (it.get('seen_w', 1) > 0.5 and it.get('seen_h', 1) > 0.5)]
        # taps
        for it in vis:
            if it.get('button') and not it.get('disabled') and it['mouse'] != 2:
                w, h = it['w'] / SCALE, it['h'] / SCALE
                if w < 43.95 or h < 43.95:
                    probs.append(f"TAP {w:.1f} x {h:.1f} pt: {it.get('m_key', it.get('text', it['name']))!r} {it['path'][-60:]}")
                    counts['tap'] += 1
        # safe area and on screen: every text and button
        for it in vis:
            if not (it.get('button') or (it.get('text', '').strip() and it['cls'] == 'Label')):
                continue
            if it['w'] < 1 or it['h'] < 1 or it.get('clipped'):
                continue
            x0, y0, x1, y1 = it['x'] / SCALE, it['y'] / SCALE, (it['x'] + it['w']) / SCALE, (it['y'] + it['h']) / SCALE
            if x0 < l - 0.6 or y0 < t - 0.6 or x1 > W - r + 0.6 or y1 > H - b + 0.6:
                probs.append(f"SAFE [{x0:.0f},{y0:.0f},{x1:.0f},{y1:.0f}] of {W:.0f}x{H:.0f} safe t{t:.0f} b{b:.0f}: {it.get('m_key', it.get('text', ''))[:30]!r} {it['path'][-50:]}")
                counts['safe'] += 1
        # text: clipped, overflowing, sizes
        sizes = set()
        for it in texts(vis):
            pt = it['font_px'] / SCALE
            sizes.add(round(pt, 1))
            if it['cls'] == 'Label':
                if it.get('wrap', 0) == 0 and it.get('str_w', 0) > it['w'] + 1.5 and '\n' not in it['text']:
                    probs.append(f"{'CLIPPED' if it.get('clip') else 'OVERFLOW'} text {it['str_w']:.0f} px in {it['w']:.0f} px: {it['text'][:40]!r}")
                    counts['clip'] += 1
                if it.get('wrap', 0) != 0 and it.get('vis_lines', 1) < it.get('lines', 1):
                    probs.append(f"CUT LINES {it['vis_lines']} of {it['lines']}: {it['text'][:40]!r}")
                    counts['clip'] += 1
                if it.get('min_h', 0) > it['h'] + 1.5:
                    probs.append(f"SHORT BOX min {it['min_h']:.0f} px in {it['h']:.0f} px: {it['text'][:40]!r}")
                    counts['clip'] += 1
            if pt < 12.95:
                probs.append(f"SIZE {pt:.1f} pt under 13: {it['text'][:30]!r}")
                counts['size'] += 1
            if it.get('garamond') and pt < 15.95:
                probs.append(f"GARAMOND {pt:.1f} pt under 16: {it['text'][:30]!r}")
                counts['gar'] += 1
        # gold frames enabled
        golds = [it for it in vis if it.get('button') and not it.get('disabled') and it.get('piece') == 'frame_gold' and it['alpha'] > 0.9]
        pills = [it for it in vis if it.get('piece') == 'pill_gold' and it.get('button')]
        # sums on the turn view after a roll
        # since Stage 7f the line is broken by hand, only between steps (a break takes the place of a " · "): read it
        # as one line
        line = next((it['text'].replace('\n', ' · ') for it in texts(vis) if '→' in it['text'] and len(it['text']) < 60), '')
        big = next((it['text'] for it in vis if it.get('m_score') and it.get('text')), '')
        pot = next((it['text'] for it in texts(vis) if it['text'].startswith('POT')), '')
        # since Stage 11d2 the ledger is a card (the pill "830 >" opens it); Stage 11e: its rows come from the shot's
        # state (ledger_words, set by tools/audit_shots.gd while the card is up): "THIS TURN | From 630 | Roll: 6, 5, 4
        # +150 | <notes> | Buy a die −50 | TOTAL 730". The felt's ledger metas of Stage 8g are gone with the felt's ledger.
        from_t, amounts, ltotal = '', [], None
        lw = (st or {}).get('ledger_words', '')
        if lw:
            parts = lw.split(' | ')
            fm = re.match(r'From (\d+)$', parts[1]) if len(parts) > 1 else None
            tm = re.match(r'TOTAL (\d+)$', parts[-1])
            if fm and tm:
                from_t = 'from ' + fm.group(1)
                ltotal = int(tm.group(1))
                for part in parts[2:-1]:
                    am = re.match(r'^.* ([+−-]\d+)$', part)
                    if am:
                        amounts.append(int(am.group(1).replace('−', '-')))
            line = lw
        if st and st.get('seats'):
            me = st['seats'][st['turn']] if st['turn'] < len(st['seats']) else None
            plates = [it['text'] for it in texts(vis) if re.fullmatch(r'\d{1,4}', it['text'])]
            row = dict(device=dev, shot=name, phase=st['phase'], view=st['view'], turn=st['turn'] + 1, sin=me['sin'] if me else '',
                       roll=' '.join(map(str, me['last_roll'])) if me else '', dice_score=score(me['last_roll']) if me else '',
                       last_score=me['last_score'] if me else '', big=big, line=line, before=st['roll_before'], points=me['points'] if me else '',
                       all_points=' '.join(str(s['points']) for s in st['seats']), plates=' '.join(plates), pot=pot, supply=st['supply'],
                       shares=st['shares'], flag='')
            flags = []
            if big.startswith('+') or big.startswith('−') or big.startswith('-'):
                try:
                    n = int(big.replace('+', '').replace('−', '-'))
                    m = re.match(r'(\d+) → (\d+)', line)
                    if m and int(m.group(2)) - int(m.group(1)) != n:
                        flags.append(f"line {m.group(1)}->{m.group(2)} is {int(m.group(2)) - int(m.group(1)):+d}, big says {n:+d}")
                    # since Stage 7e (B1) the line goes on with each later change and the total after it:
                    # "740 → 830 · −50 die → 780", "400 → 550 · Feast +90 → 640"; each step must add up, and the last
                    # total must be the player's points
                    if m:
                        # a shortened line keeps the changes' names with one total at the end ("· Feast +90 ·
                        # −50 die → 820"): changes add up until a total is given
                        total = int(m.group(2))
                        run = total
                        for seg in line.split(' · ')[1:]:
                            ch = re.search(r'(?<![→\d])([+−-]\d+)', seg)
                            if ch:
                                run += int(ch.group(1).replace('−', '-'))
                            after = re.search(r'→ (\d+)\s*$', seg)
                            if after:
                                if run != int(after.group(1)):
                                    flags.append(f"step {seg!r}: {total} and its changes make {run}, not {after.group(1)}")
                                total = run = int(after.group(1))
                        if total != me['points']:
                            flags.append(f'line ends on {total}, points {me["points"]}')
                except ValueError:
                    pass
            if ltotal is not None and me:
                if ltotal != me['points']:
                    flags.append(f"TOTAL {ltotal}, points {me['points']}")
                m = re.match(r'from (\d+)$', from_t)
                if m and amounts and int(m.group(1)) + sum(amounts) != ltotal:
                    flags.append(f"from {m.group(1)} and the rows {amounts} make {int(m.group(1)) + sum(amounts)}, TOTAL {ltotal}")
                if amounts and big != '':   # with the ledger card up the big number is under it
                    # since Stage 11a the big number is the turn's total change: the rows' sum (it was the Roll row)
                    try:
                        n = 0 if big in ('0', '') else int(big.replace('+', '').replace('−', '-'))
                        if sum(amounts) != n:
                            flags.append(f"rows {amounts} sum {sum(amounts):+d}, big says {big}")
                    except ValueError:
                        pass
            if pot and re.search(r'\d+', pot) and int(re.search(r'\d+', pot).group()) != st['supply']:
                flags.append(f"POT {pot} != supply {st['supply']}")
            # Stage 11g (chat's call after 11e): a plate under a card (the Sin card, the seat card, the ledger card, the
            # Menu, the log: any layer tools/audit_shots.gd records as covered) is not on show, so its points are not
            # looked for; only a seat whose points are on no plate at all, shown or covered, is flagged
            under = [it['text'] for it in texts(covered) if re.fullmatch(r'\d{1,4}', it['text'])]
            for s in st['seats']:
                if st['view'] == 'turn' and not lw and str(s['points']) not in plates and str(s['points']) not in under and big != str(s['points']):
                    flags.append(f"points {s['points']} not on a plate")
            row['flag'] = '; '.join(flags)
            if flags:
                counts['sum'] += 1
            sums.append(row)
        if len(golds) > 1:
            probs.append(f"GOLD {len(golds)} enabled gold frames: " + ', '.join(str(g.get('m_key', g.get('text', '')))[:20] for g in golds))
            counts['gold'] += 1
        out.append(f"{name}: sizes {sorted(sizes)} gold {len(golds)} pill_gold {len(pills)}" + ('' if not probs else '\n   ' + '\n   '.join(probs)))
    open(f'{D}/analysis_{dev}.txt', 'w', encoding='utf-8').write('\n'.join(out) + '\n\ncounts: ' + json.dumps(counts) + '\n')
    return counts, sums, len(files)


allsums = []
for dev in DEVICES:
    if not os.path.isdir(f'{D}/shots_{dev}'):
        continue
    c, s, n = run(dev)
    allsums += s
    print(dev, n, 'shots', c)
if allsums:
    keys = list(allsums[0].keys())
    with open(f'{D}/sums.tsv', 'w', encoding='utf-8') as f:
        f.write('\t'.join(keys) + '\n')
        for r in allsums:
            f.write('\t'.join(str(r[k]) for k in keys) + '\n')

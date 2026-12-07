"""Stage 8: the dice in every captured state (tools/audit_shots.gd, which records each die's look and pips).
For every die drawn on the turn screen (the table's row and each rival row):
  pips    the pips drawn are the die's value (pip_face == face; the pip layout has that many pips)
  look    since Stage 8 every rolled die is its painted face (tools/player_dice_cut.py): a scoring die (4, 5, 6) at full
          light, a 1, 2 or 3 dimmed (since Stage 8d opaque, at 0.6 light, 0.5 to gray); the die's own box has no fill (a ring is its outline); an unrolled die (0)
          is an empty outline with no face; a slot (NEW, FROM Pn, NEXT TURN, a waiting loan) is dashed, with no face
  count   the rolled dice shown are the seat's last roll, value for value, and no slot is among them, so the score of
          the dice shown is the rules' score of the roll (4, 5, 6 score 40, 50, 60; docs/step1-rules.md)
  big     on the table after a roll: the dice's score plus the bracketed bonus is the big +N (Hubris lost: 0; in
          Purgatory: 0), unless a die left the row, was swapped or was changed after the roll (Feast, Whisper, Spark of
          Rage on another's turn), which is said
python tools/audit_dice.py build/<out>  ->  <out>/dice_<device>.txt, dice.tsv (one row a state and device)
"""
import json, glob, re, sys

D = sys.argv[1] if len(sys.argv) > 1 else 'build/main_screen/stage8a'
DEVICES = ['iphone', 'se', 'iphone17', 'iphone_max']


def score(faces):
    return sum(f * 10 for f in faces if f >= 4)


def alpha(hex8):
    return int(hex8[7:9], 16) / 255.0 if hex8 and len(hex8) == 9 else 1.0


def run(dev):
    rows, out = [], []
    for f in sorted(glob.glob(f'{D}/shots_{dev}/*.json')):
        if f.endswith('_index.json'):
            continue
        d = json.load(open(f, encoding='utf-8'))
        st, items, name = d['state'], d['items'], d['shot']
        cover = d.get('cover', -1)
        live = [it for it in items if it.get('top', 99) >= cover and it['alpha'] > 0.02]
        dice = [it for it in live if 'm_face' in it and it['cls'] == 'Panel' and 'm_flying' not in it]
        if not dice or not st or st.get('view') != 'turn':
            continue
        cols = {it['path']: int(it['m_seat']) for it in items if 'm_seat' in it}
        probs = []
        by_seat = {}
        for dz in dice:
            face = int(dz['m_face'])
            p = dz['path']
            where = 'table' if '/TableSurface/' in p else None
            if where is None:
                for cp, seat in cols.items():
                    if p.startswith(cp + '/'):
                        where = seat
            if where is None:
                continue   # a die on another page (the rules card, the secret pick)
            pips = [it for it in items if it['path'].startswith(p + '/') and 'pip_face' in it]
            ghost = 'm_ghost' in dz
            label = ' '.join(it.get('text', '') for it in items if it['path'].startswith(p + '/') and it['cls'] == 'Label' and it.get('text', '').strip() and 'm_loan_tag' not in it and 'm_feast_words' not in it)
            if ghost:
                if pips:
                    probs.append(f'slot {label!r} at {where} has pips')
                by_seat.setdefault(where, {'faces': [], 'slots': []})['slots'].append(label or '(waiting)')
                continue
            by_seat.setdefault(where, {'faces': [], 'slots': []})
            if face == 0:
                by_seat[where].setdefault('empty', 0)
                by_seat[where]['empty'] = by_seat[where].get('empty', 0) + 1
                if pips:
                    probs.append(f'unrolled die at {where} has a face')
                if dz.get('die_border', 0) <= 0:
                    probs.append(f'unrolled die at {where} has no outline')
                continue
            by_seat[where]['faces'].append(face)
            if len(pips) != 1:
                probs.append(f'{face} at {where}: {len(pips)} pip layers')
            else:
                pp = pips[0]
                if pp['pip_face'] != face or pp['pip_n'] != face:
                    probs.append(f'{face} at {where}: pips drawn {pp["pip_face"]} ({pp["pip_n"]} pips)')
            fill = alpha(dz.get('die_fill', ''))
            high = face >= 4
            dim = bool(pips[0].get('face_dim', False)) if len(pips) == 1 else None
            if fill > 0.01:
                probs.append(f'{face} at {where}: its box is filled under the painted face ({dz.get("die_fill")})')
            if high and dim is not False:
                probs.append(f'{face} at {where}: scores but its face is dimmed')
            if not high and dim is not True:
                probs.append(f'{face} at {where}: scores nothing but its face is at full light')
            if len(pips) == 1:
                pp = pips[0]
                if pp.get('face_alpha', 1.0) < 0.999:
                    probs.append(f'{face} at {where}: its face is see-through ({pp.get("face_alpha")})')
                if dim and (abs(pp.get('face_light', -1) - 0.6) > 1e-4 or abs(pp.get('face_gray', -1) - 0.5) > 1e-4):
                    probs.append(f'{face} at {where}: dimmed at light {pp.get("face_light")}, gray {pp.get("face_gray")} (0.6, 0.5)')
                if dim is False and 'face_light' in pp:
                    probs.append(f'{face} at {where}: scores but has the dim shader')
        seats = st['seats']
        turn = st['turn']
        summary = []
        for where, v in sorted(by_seat.items(), key=lambda kv: (kv[0] != 'table', str(kv[0]))):
            seat = turn if where == 'table' else where
            roll = seats[seat]['last_roll'] if seat < len(seats) else []
            shown = v['faces']
            if not (where == 'table' and st['phase'] == 'fate'):
                if sorted(shown) != sorted(roll):
                    probs.append(f'{where}: shows {shown}, last roll {roll}')
            summary.append(f"{'table' if where == 'table' else 'P%d' % (where + 1)} {shown or '-'}"
                           + (f" +{v.get('empty')} unrolled" if v.get('empty') else '')
                           + (f" slots {v['slots']}" if v['slots'] else '') + f" = {score(shown)}")
        # the big number on the table after a roll
        big = next((it['text'] for it in live if it.get('m_score') and it.get('text')), '')
        line = next((it['text'].replace('\n', ' · ') for it in live if it['cls'] == 'Label' and '→' in it.get('text', '') and len(it['text']) < 80), '')
        note = ''
        tab = by_seat.get('table')
        if tab is not None and st['phase'] in ('gambit', 'end') and re.fullmatch(r'[+−-]?\d+', big or 'x'):
            n = int(big.replace('+', '').replace('−', '-'))
            br = re.search(r'\(([^)]*)\)', line.split(' · ')[0]) if line else None
            bonus = 0
            if br:
                m = re.search(r'([+−-]\d+)', br.group(1))
                bonus = int(m.group(1).replace('−', '-')) if m else 0
            me = seats[turn]
            want = 0 if me['purgatory'] or (br and 'Hubris lost' in br.group(1)) else score(tab['faces']) + bonus
            if want != n:
                later = [s for s in line.split(' · ')[1:] if s.startswith(('Feast', 'Whisper', 'Spark'))]   # Spark of Rage on another's turn changes a die after the roll
                if later or 'feast' in name or 'whisper' in name or 'grasp_feast' in name:
                    note = f'big {big}: the dice shown now score {score(tab["faces"])}+{bonus}; a die left or swapped after the roll ({line})'
                else:
                    probs.append(f'big {big}, but the dice shown score {score(tab["faces"])} + bracket {bonus} = {want} ({line})')
        rows.append(dict(device=dev, shot=name, dice='; '.join(summary), big=big, line=line, note=note, flag='; '.join(probs)))
        out.append(f"{name}: {'; '.join(summary)}" + (f' | big {big} | {line}' if big else '') + (f'\n   note: {note}' if note else '')
                   + ('' if not probs else '\n   FLAG ' + '\n   FLAG '.join(probs)))
    open(f'{D}/dice_{dev}.txt', 'w', encoding='utf-8').write('\n'.join(out) + f"\n\nstates {len(rows)}, flagged {sum(1 for r in rows if r['flag'])}\n")
    return rows


allrows = []
for dev in DEVICES:
    r = run(dev)
    allrows += r
    print(dev, 'states', len(r), 'flagged', sum(1 for x in r if x['flag']))
with open(f'{D}/dice.tsv', 'w', encoding='utf-8') as fh:
    keys = ['device', 'shot', 'dice', 'big', 'line', 'note', 'flag']
    fh.write('\t'.join(keys) + '\n')
    for r in allrows:
        fh.write('\t'.join(str(r[k]).replace('\t', ' ') for k in keys) + '\n')

"""Stage 8: the dice in every captured state (tools/audit_shots.gd, which records each die's look and pips).
For every die drawn on the turn screen (the table's row and each rival row):
  pips    the pips drawn are the die's value (pip_face == face; the pip layout has that many pips)
  look    since Stage 8 every rolled die is its painted face (tools/player_dice_cut.py): a scoring die (4, 5, 6) at full
          light, a 1, 2 or 3 dimmed (since Stage 8d opaque, at 0.6 light, 0.5 to gray); the die's own box has no fill (a ring is its outline); an unrolled die (0)
          is an empty outline with no face; a slot (NEW, FROM Pn, NEXT TURN, a waiting loan) is dashed, with no face
  count   the rolled dice shown are the seat's last roll, value for value, and no slot is among them; a crowded rival
          row (Stage 11g) shows some of them and ends in "+N": the dice shown are among the roll and with N make up all
          of it (since 11h a borrowed die and a waiting slot take a place first, so which plain dice show is not checked)
  big     on the table after a roll: the big number is the turn's total change (Stage 11a, Ben's card "The turn's total
          change (Rec.)"): the player's points less their points before the roll (the record's roll_before), so a lost
          Hubris, a Feast, a die bought or a Whisper's cost are in it; in Purgatory it is 0 (and "N, no score this turn")
python tools/audit_dice.py build/<out>  ->  <out>/dice_<device>.txt, dice.tsv (one row a state and device)
python tools/audit_dice.py build/<out> selftest  ->  plants a wrong big number, a missing die and a wrong "+N" in copies
          of real records and fails loudly unless each is flagged
"""
import copy, json, glob, re, sys

D = sys.argv[1] if len(sys.argv) > 1 else 'build/main_screen/stage8a'
SELFTEST = len(sys.argv) > 2 and sys.argv[2] == 'selftest'
DEVICES = ['iphone', 'se', 'iphone17', 'iphone_max']


def score(faces):
    return sum(f * 10 for f in faces if f >= 4)


def alpha(hex8):
    return int(hex8[7:9], 16) / 255.0 if hex8 and len(hex8) == 9 else 1.0


def sub_multiset(a, b):
    """Whether every value of a is in b, as many times."""
    rest = list(b)
    for x in a:
        if x not in rest:
            return False
        rest.remove(x)
    return True


def check(d):
    """One state's record: (summary, problems, note, big, line), or None when it has no turn screen dice."""
    st, items, name = d['state'], d['items'], d['shot']
    cover = d.get('cover', -1)
    live = [it for it in items if it.get('top', 99) >= cover and it['alpha'] > 0.02]
    dice = [it for it in live if 'm_face' in it and it['cls'] == 'Panel' and 'm_flying' not in it]
    if not dice or not st or st.get('view') != 'turn':
        return None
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
    # a crowded row's "+N" (Stage 11g, _more_tag): the dice of the roll not shown
    for it in live:
        if 'm_more' in it:
            for cp, seat in cols.items():
                if it['path'].startswith(cp + '/'):
                    by_seat.setdefault(seat, {'faces': [], 'slots': []})['more'] = by_seat.get(seat, {}).get('more', 0) + int(it['m_more'])
    seats = st['seats']
    turn = st['turn']
    summary = []
    for where, v in sorted(by_seat.items(), key=lambda kv: (kv[0] != 'table', str(kv[0]))):
        seat = turn if where == 'table' else where
        roll = seats[seat]['last_roll'] if seat < len(seats) else []
        shown = v['faces']
        more = v.get('more', 0)
        if not (where == 'table' and st['phase'] == 'fate'):
            if more:
                if where == 'table' or not sub_multiset(shown, roll) or len(shown) + more != len(roll):
                    probs.append(f'{where}: shows {shown} and +{more}, last roll {roll}')
            elif sorted(shown) != sorted(roll):
                probs.append(f'{where}: shows {shown}, last roll {roll}')
        summary.append(f"{'table' if where == 'table' else 'P%d' % (where + 1)} {shown or '-'}"
                       + (f" +{more} more" if more else '')
                       + (f" +{v.get('empty')} unrolled" if v.get('empty') else '')
                       + (f" slots {v['slots']}" if v['slots'] else '') + f" = {score(shown)}")
    # the big number on the table after a roll: the turn's total change (Stage 11a), 0 in Purgatory
    big = next((it['text'] for it in live if it.get('m_score') and it.get('text')), '')
    line = next((it['text'].replace('\n', ' · ') for it in live if it.get('m_from_line') and it.get('text')), '')
    note = ''
    tab = by_seat.get('table')
    if tab is not None and st['phase'] in ('gambit', 'end') and re.fullmatch(r'[+−-]?\d+', big or 'x'):
        n = int(big.replace('+', '').replace('−', '-'))
        me = seats[turn]
        want = 0 if me['purgatory'] else me['points'] - int(st['roll_before'])
        if want != n:
            probs.append(f'big {big}, but the turn\'s change is {want} ({me["points"]} now, {st["roll_before"]} before the roll'
                         + (', in Purgatory' if me['purgatory'] else '') + ')')
        elif want != score(tab['faces']) and not me['purgatory']:
            note = f'big {big}: the dice score {score(tab["faces"])}, the rest is the turn\'s other changes or the roll\'s bonus'
    return summary, probs, note, big, line


def run(dev):
    rows, out = [], []
    for f in sorted(glob.glob(f'{D}/shots_{dev}/*.json')):
        if f.endswith('_index.json'):
            continue
        d = json.load(open(f, encoding='utf-8'))
        r = check(d)
        if r is None:
            continue
        summary, probs, note, big, line = r
        name = d['shot']
        rows.append(dict(device=dev, shot=name, dice='; '.join(summary), big=big, line=line, note=note, flag='; '.join(probs)))
        out.append(f"{name}: {'; '.join(summary)}" + (f' | big {big} | {line}' if big else '') + (f'\n   note: {note}' if note else '')
                   + ('' if not probs else '\n   FLAG ' + '\n   FLAG '.join(probs)))
    open(f'{D}/dice_{dev}.txt', 'w', encoding='utf-8').write('\n'.join(out) + f"\n\nstates {len(rows)}, flagged {sum(1 for r in rows if r['flag'])}\n")
    return rows


def selftest():
    """Plants a wrong big number, a die missing from a full row and a wrong "+N" in copies of real records (iPhone);
    each must be flagged, and the real record must not be."""
    fails = []
    def load(name):
        return json.load(open(f'{D}/shots_iphone/{name}.json', encoding='utf-8'))
    def flags(d):
        return check(d)[1]
    # the big number: c03 (+180 after Bite) shown as the roll alone (+150)
    d = load('c03_bite_result')
    if flags(d):
        fails.append(f'c03 as captured is flagged: {flags(d)}')
    for it in d['items']:
        if it.get('m_score'):
            it['text'] = '+150'
    if not any(p.startswith('big') for p in flags(d)):
        fails.append('a big number that is the roll, not the turn, is not flagged')
    # a die missing from a row that is not crowded: P2's [2, 2, 6] in c03 with its 6 taken out
    d = load('c03_bite_result')
    cols = {it['path']: int(it['m_seat']) for it in d['items'] if 'm_seat' in it}
    p2 = [it for it in d['items'] if 'm_face' in it and it['cls'] == 'Panel' and any(it['path'].startswith(cp + '/') and s == 1 for cp, s in cols.items())]
    six = next(it for it in p2 if int(it['m_face']) == 6)
    d['items'] = [it for it in d['items'] if not it['path'].startswith(six['path'])]
    if not any(p.startswith('1:') for p in flags(d)):
        fails.append('a die missing from a full row is not flagged')
    # a wrong "+N": c15's crowded rows, each tag one too many
    d = load('c15_lender_next_turn')
    if flags(d):
        fails.append(f'c15 as captured is flagged: {flags(d)}')
    for it in d['items']:
        if 'm_more' in it:
            it['m_more'] = str(int(it['m_more']) + 1)
    if sum(1 for p in flags(d) if '+' in p and 'shows' in p) < 2:
        fails.append(f'a wrong "+N" is not flagged: {flags(d)}')
    # Purgatory: a big number that is not 0
    d = load('b20_fall_into_purgatory')
    for it in d['items']:
        if it.get('m_score'):
            it['text'] = '+60'
    if not any(p.startswith('big') for p in flags(d)):
        fails.append('a big number in Purgatory that is not 0 is not flagged')
    for f in fails:
        print('SELFTEST FAIL', f)
    print('selftest:', 'PASS' if not fails else f'{len(fails)} failure(s)')
    sys.exit(1 if fails else 0)


if SELFTEST:
    selftest()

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

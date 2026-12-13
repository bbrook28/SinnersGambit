# Stage 12j evidence: before (12i) | after (12j) | the 12e mock where one exists, at 1:1 with a header naming each, and a
# contact sheet of the afters per phone. Run after tools/audit_shots.gd (out=main_screen/stage12j), scratch/stage12j/quick.gd
# (out=main_screen/stage12j/quick) and scratch/stage12j/clips.gd (clips/return_<dev>.avi).
#   python scratch/stage12j/pairs.py [iphone iphone_max]
import os, sys, subprocess, tempfile
from PIL import Image, ImageDraw, ImageFont
B = 'build/main_screen'; OUT = B + '/stage12j'
FONT = ImageFont.truetype('assets/fonts/EBGaramond.ttf', 40)
SINS = ['wrath', 'greed', 'lust', 'envy', 'pride', 'gluttony', 'sloth']
# (after name, where: shots | quick | clip, 12i before or None, 12e mock or None, note)
PAIRS = [(f's_sin_card_{s}', 'quick', 'b04_sin_card', 'b04_sin_card' if s == 'wrath' else None, f'Sin card, {s.capitalize()} (12i still: Wrath)') for s in SINS] + [
    ('b04_sin_card', 'shots', 'b04_sin_card', 'b04_sin_card', 'Sin card, audit state'),
    ('a21_pick_rules_sheet', 'shots', 'a21_pick_rules_sheet', 'a21_pick_rules_sheet', 'the Sin pick\'s rules sheet'),
    ('s_seat_plain', 'quick', 'b04a_seat_card', 'b04a_seat_card', 'seat card, plain (Lust)'),
    ('s_seat_purgatory_lines', 'quick', 'b04a_seat_card', None, 'seat card at its fullest: an opponent in Purgatory, Slowed, LAST ROLL, 3 lines since their last turn'),
    ('s_menu_over_seat', 'quick', None, None, 'the Menu open over the seat card'),
    ('b03b_ledger_card', 'shots', 'b03b_ledger_card', 'b03b_ledger_card', 'ledger card, audit state'),
    ('s_ledger_plain', 'quick', 'b03b_ledger_card', 'b03b_ledger_card', 'ledger, plain turn (roll, buy)'),
    ('s_ledger_crowded', 'quick', 'b03b_ledger_card', None, 'ledger, crowded turn (roll, buy, Feast, Bite, Superiority)'),
    ('s_log_3', 'quick', 'e42_win_log', 'b06_log', 'match log, 3 entries (12i: the win screen\'s log)'),
    ('s_log_30_top', 'quick', 'e42_win_log', 'b06_log', 'match log, 32 moves, top: the fade at the foot'),
    ('s_log_30_scrolled', 'quick', 'e42_win_log', None, 'match log, 32 moves, scrolled: fades at both edges'),
    ('s_pass_none', 'quick', 'b09_pass_next', 'b09_pass_next', 'pass page, no lines'),
    ('s_pass_three', 'quick', 'b09_pass_next', None, 'pass page, three lines since your last turn'),
    ('a02_test_notes_top', 'shots', 'a02_test_notes_top', 'a02_test_notes_top', 'Test notes, top'),
    ('s_notes_scrolled', 'quick', 'a02_test_notes_top', None, 'Test notes, scrolled to the end'),
    ('main_after_return', 'clip', None, None, 'main menu 0.40 s after Return (the clip; 12i\'s still was a different path)')]


def clip_frame(dev, sec, size):
    """A frame of the Return clip, scaled to the shots' size (the clip is drawn at 884 x 1920 of the window)."""
    tmp = tempfile.mktemp(suffix='.png')
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-ss', str(sec), '-i', f'{OUT}/clips/return_{dev}.avi', '-frames:v', '1',
                    '-vf', 'crop=442:960:49:0', tmp], check=True)
    return Image.open(tmp).convert('RGB').resize(size, Image.LANCZOS)


for dev in (sys.argv[1:] or ['iphone', 'iphone_max']):
    pd = f'{OUT}/pairs_{dev}'; os.makedirs(pd, exist_ok=True)
    afters = []
    size = Image.open(f'{OUT}/shots_{dev}/b04_sin_card.png').size
    for a, where, b, m, note in PAIRS:
        if where == 'clip':
            A = clip_frame(dev, 8.0, size)
        else:
            A = Image.open(f'{OUT}/shots_{dev}/{a}.png' if where == 'shots' else f'{OUT}/quick/shots_{dev}/{a}.png').convert('RGB')
        afters.append((a, A))
        w, h = A.size
        cols = [('12i: ' + (b or 'none'), Image.open(f'{B}/stage12i/shots_{dev}/{b}.png').convert('RGB') if b else Image.new('RGB', (w, h), (24, 22, 26))),
                ('12j: %s  (%s)' % (a, note), A)]
        mp = f'{B}/stage12e/mock/shots_{dev}/{m}.png' if m else ''
        if m and os.path.exists(mp):
            cols.append(('12e mock: ' + m, Image.open(mp).convert('RGB')))
        im = Image.new('RGB', (len(cols) * (w + 24) - 24, h + 70), (11, 9, 13)); d = ImageDraw.Draw(im)
        for k, (t, I) in enumerate(cols):
            im.paste(I, (k * (w + 24), 70)); d.text((k * (w + 24) + 12, 12), t, font=FONT, fill=(230, 220, 200))
        im.save(f'{pd}/{a}.png')
    w, h = afters[0][1].size; g = 40; per = 4; rows = (len(afters) + per - 1) // per
    sheet = Image.new('RGB', (per * w + (per + 1) * g, rows * (h + 60) + (rows + 1) * g), (11, 9, 13)); d = ImageDraw.Draw(sheet)
    for k, (n, A) in enumerate(afters):
        x, y = g + (k % per) * (w + g), g + (k // per) * (h + 60 + g)
        d.text((x, y), n, font=FONT, fill=(230, 220, 200)); sheet.paste(A, (x, y + 60))
    sheet.save(f'{OUT}/contact_{dev}.png'); print(dev, len(afters), sheet.size)

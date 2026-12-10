# 0.33.0: copies the approved Sin clips (Ben, 2026-12-04) from build/art_pass/sins_live_v2/frames_raw/ into
# assets/art/runtime/sins/live/<sin>/: each clip's play list (byte copy, renamed play.json) and only the frames it plays,
# names unchanged; and the new Lust, Greed and Gluttony stills over their game files, the old ones kept as <sin>_window_prev.png.
# Every source's sha12 is checked against the value below before it is copied, and every copy after.
# python tools/live_frames_copy.py
import json, hashlib, os, shutil
R = 'C:/Projects/SinnersGambit/'; V = R + 'build/art_pass/sins_live_v2/'; A = R + 'assets/art/runtime/sins/'
h = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()[:12]
CLIPS = {'pride': ('pride_r7_reflected', 'play_r8.json'), 'gluttony': ('gluttony_r6', 'play_r8.json'), 'sloth': ('sloth_r7', 'play_r9.json'),
         'envy': ('envy_r9', 'play_r9.json'), 'greed': ('greed_r14', 'play_r14.json')}
# Lust (lust_r14 and lust_window_v2.png) is out since Stage 11a (Ben, 2026-12-10: "I'd like to go back to her previous
# design"): her old still and her old frames (git 9e32f42, assets/art/runtime/sins/lust_live/) are the game files now.
# Wrath (wrath_r14) is out since Stage 2 (2026-12-05): his window is a puppet (tools/puppet_layers_copy.py, live/wrath/puppet.json).
# Gluttony's still added 2026-12-06: 0.33.0 copied only Lust's and Greed's, so the table, pass page and win screen kept
# the old chalice Gluttony while the Sin pick played the new one.
STILLS = {'greed': ('greed_window_v2.png', '28e5ff953314'),
          'gluttony': ('gluttony_window_v2.png', 'bb4de6f22531')}
total = 0; n = 0; lines = []
for sin, (clip, pj) in CLIPS.items():
    src = V + f'frames_raw/{clip}/'; dst = A + f'live/{sin}/'; os.makedirs(dst, exist_ok=True)
    play = json.load(open(src + pj)); used = sorted(set(play['idle']) | set(play['gesture'] or []))
    for f in [pj] + used:
        to = dst + ('play.json' if f == pj else f)
        shutil.copyfile(src + f, to)
        assert h(to) == h(src + f), to
        if f != pj: total += os.path.getsize(to); n += 1
        lines.append(f'{h(to)}  {to.replace(R, "")}  <- {(src + f).replace(R, "")}')
    print(f'{sin}: {len(used)} frames from {clip}, play {pj} -> play.json ({h(dst + "play.json")})')
for sin, (f, want) in STILLS.items():
    assert h(V + f) == want, (f, h(V + f))
    g = A + f'{sin}_window.png'; prev = A + f'{sin}_window_prev.png'
    if not os.path.exists(prev): shutil.copyfile(g, prev)
    shutil.copyfile(V + f, g); assert h(g) == want
    lines.append(f'{h(g)}  {g.replace(R, "")}  <- {(V + f).replace(R, "")}'); lines.append(f'{h(prev)}  {prev.replace(R, "")}  (the old game file)')
open(R + 'build/art_pass/sins_live_v2/live_frames_copy_sha12.txt', 'w').write('\n'.join(lines) + '\n')
print(f'{n} frames, {total / 1e6:.1f} MB')

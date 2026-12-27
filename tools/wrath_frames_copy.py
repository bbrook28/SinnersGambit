# Wrath's drawn window (Ben, 2026-12-26: "Build all four (Recommended)", the clip Claude outputs/s116/night/11_wrath/wrath_clean.mp4):
# copies his 47 pictures (24 breathing, 23 roar) from build/wrath_window/ (git-ignored; made there by
# tools/wrath_window/build.py, whose folder with its 41 MB of source art is not in git) into assets/art/runtime/sins/live/wrath/, writes his play.json for ui/sin_live.gd, and makes his still
# window (wrath_window.png) his first breathing picture, so the window does not change when his turn starts.
# The puppet's files (tools/puppet_layers_copy.py) must be out of that folder: ui/sin_live.gd takes puppet.json first.
# The import settings are Sloth's. Then: godot --headless --path . --import
# python tools/wrath_frames_copy.py
import json, os, re, shutil
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace('\\', '/') + '/'
SRC = R + 'build/wrath_window/'; A = R + 'assets/art/runtime/sins/'; DST = A + 'live/wrath/'
assert not os.path.exists(DST + 'puppet.json'), 'take the puppet out of ' + DST + ' first'
idle = [f'idle_{i:02d}.png' for i in range(24)]; roar = [f'roar_{i:02d}.png' for i in range(23)]
imp = open(A + 'live/sloth/idle_00.png.import', encoding='utf-8').read(); params = imp[imp.index('[params]'):]
os.makedirs(DST, exist_ok=True)
for f in idle + roar:
    shutil.copyfile(SRC + f, DST + f)
    if not os.path.exists(DST + f + '.import'):
        open(DST + f + '.import', 'w', encoding='utf-8', newline='\n').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/art/runtime/sins/live/wrath/%s"\n\n%s' % (f, params))
# breathing repeats after its 24th picture; the roar follows that picture, and breathing goes on from it
open(DST + 'play.json', 'w', encoding='utf-8', newline='\n').write(json.dumps({'fps': 8, 'idle': idle, 'gesture': roar, 'resume_idle_at': 23}, indent=1) + '\n')
shutil.copyfile(DST + idle[0], A + 'wrath_window.png')
print(len(idle + roar), 'pictures')

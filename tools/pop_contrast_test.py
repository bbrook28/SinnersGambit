"""Session #24 (Ben's card "Make it say so (Recommended)"): tools/pop_contrast.py must name and count every pop that
measure.txt lists but that gets no measured frame, instead of leaving it out of its report. In the 0.38.0e sweep one
iPhone Max pop run drew the numbers in the frames meant to hide them, so every frame of 4 pops matched its _bg twin, the
tool skipped them without a line and said "pops measured: 60" with no failure.

python tools/pop_contrast_test.py      (needs PIL, numpy, scipy, as pop_contrast.py does; exit 0 on pass, 1 on a failure)

Two strips made here in a temporary folder:
  - "unseen": one pop whose only frame is pixel-identical to its _bg twin (nothing to measure): the tool must print a
    NOT MEASURED line naming it and its summary must say "NOT MEASURED: 1";
  - "drawn": one pop drawn as a bone number with a dark outline over a felt-colored ground: measured, so it must not be
    flagged ("NOT MEASURED: 0").
"""
import os, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw

TOOL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pop_contrast.py")
FILL, OUTLINE, FELT = (0xef, 0xe6, 0xd2), (0x10, 0x09, 0x07), (40, 90, 60)


def strip(root, state, drawn):
    d = os.path.join(root, "phone", state)
    os.makedirs(d)
    bg = Image.new("RGB", (240, 240), FELT)
    bg.save(os.path.join(d, "000_bg.png"))
    img = bg.copy()
    if drawn:
        g = ImageDraw.Draw(img)
        g.rectangle([80, 80, 160, 160], fill=OUTLINE)      # the outline, 9 px a side round the fill
        g.rectangle([89, 89, 151, 151], fill=FILL)         # the number's fill
    img.save(os.path.join(d, "000.png"))
    # frame kind words x y w h fill outline outline_px (as tools/pop_strips.gd measure=1 writes it)
    with open(os.path.join(d, "measure.txt"), "w", encoding="utf-8") as f:
        f.write("000 pop +20 89 89 63 63 efe6d2 100907 9.00\n")


def run(root):
    p = subprocess.run([sys.executable, TOOL, root], capture_output=True, text=True, encoding="utf-8")
    return p.returncode, p.stdout + p.stderr


def main():
    fails = 0

    def check(ok, what, out):
        nonlocal fails
        print(("PASS " if ok else "FAIL ") + what)
        if not ok:
            fails += 1
            print("  tool output:\n  " + out.strip().replace("\n", "\n  "))

    with tempfile.TemporaryDirectory() as t:
        strip(t, "unseen", False)
        code, out = run(t)
        summary = out.strip().splitlines()[-1] if out.strip() else ""
        check("phone unseen pop +20: NOT MEASURED" in out, "a pop with no measured frame gets its own NOT MEASURED line", out)
        check("NOT MEASURED: 1" in summary, "the summary counts it (NOT MEASURED: 1)", out)
    with tempfile.TemporaryDirectory() as t:
        strip(t, "drawn", True)
        code, out = run(t)
        summary = out.strip().splitlines()[-1] if out.strip() else ""
        check("pops measured: 1" in summary, "a drawn pop is measured (pops measured: 1)", out)
        check("NOT MEASURED: 0" in summary and "NOT MEASURED," not in out, "a drawn pop is not flagged (NOT MEASURED: 0)", out)
    print("pop_contrast_test: %d failure(s)" % fails)
    sys.exit(1 if fails else 0)


main()

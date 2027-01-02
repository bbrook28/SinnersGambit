"""Stage 12g (from Stage 4's): rewrites docs/layout-v2.md's "Frames" tables from scratch/stage12g/frames_dump.gd's output. Scratch.
python scratch/stage4/doc_frames.py build/main_screen/stage12g/frames_raw.log"""
import json, re, sys
raw = {}
for l in open(sys.argv[1], encoding="utf-8"):
    if l.startswith("FRAMES "):
        d = json.loads(l[7:]); raw[(d["dev"], d["n"])] = d
doc = open("docs/layout-v2.md", encoding="utf-8").read().replace("\r", "")
start = doc.index("## Frames (")
end = doc.index("\n## ", start + 5)
sec = doc[start:end]
def f(v):
    s = ("%.1f" % v).rstrip("0").rstrip(".")
    return s
def r(a):
    return "%s, %s, %s x %s" % (f(a[0]), f(a[1]), f(a[2]), f(a[3]))
out = []
lines = sec.split("\n")
out.append(lines[0])
out.append("")
out.append("Every frame depends on the screen and the player count (Stage 4, layout B: the window zone is as tall as this player count's windows, and the table takes the rest). The table's parts are on the table. The score bar (POT, THIS TURN, TOTAL) is at the felt's top; the band between it and the dice holds PURGATORY, FINAL ROUND, the Master, and Strike's, Deal's or Grasp's card, Bite's tiles and the confirms (Stage 12g). Hubris's card and the target cards start under the bar.")
dev = None
for i, line in enumerate(lines):
    if line.startswith("### ") and "(`" in line:
        dev = line.split("(`")[1].split("`")[0]
        out.append("")
        out.append(line)
        ins = next(x for x in lines[i + 1:] if x.startswith("Insets used"))
        ins = re.sub(r" Window zone \d+ tall\.", "", ins)
        out.append("")
        out.append(ins)
        for n in (2, 3, 4):
            d = raw[(dev, n)]; z = d["zones"]
            out.append("")
            out.append("%d players: window zone %s tall; the table %s (score %d, die %d)." % (n, f(d["win"]), "roomy" if d["roomy"] else "tight", d["score_pt"], d["die"]))
            out.append("")
            out.append("| Zone | x, y, w x h |")
            out.append("|---|---|")
            for k, name in [("bar", "top bar"), ("seats", "seat row"), ("table", "table"), ("hint", "hint"), ("tokens", "tokens"), ("bottom", "bottom button")]:
                out.append("| %s | %s |" % (name, r(z[k])))
            out.append("| table: score bar | %s |" % r(z["t_bar"]))
            out.append("| table: bar, POT | %s |" % r(z["t_pot"]))
            out.append("| table: bar, THIS TURN (number) | %s |" % r(z["t_score"]))
            out.append("| table: bar, TOTAL | %s |" % r(z["t_total"]))
            out.append("| table: band (card, PURGATORY) | %s |" % r(z["card"]))
            out.append("| table: dice (die %d) | %s |" % (d["die"], r(z["t_dice"])))
            out.append("")
            out.append("| Seat | window | plate | rival dice | strip |")
            out.append("|---|---|---|---|---|")
            for s, parts in enumerate(d["seats"]):
                out.append("| P%d | %s |" % (s + 1, " | ".join(r(p) for p in parts)))
new = "\n".join(out) + "\n"
doc = doc[:start] + new + doc[end:]
open("docs/layout-v2.md", "w", encoding="utf-8", newline="\n").write(doc)
print("devices", len(set(k[0] for k in raw)), "blocks", len(raw))

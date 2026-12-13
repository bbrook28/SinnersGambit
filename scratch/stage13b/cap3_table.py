"""Stage 13b, third session: no cap | cap 1 | cap 2 from the raw sim files (LINEUP lines and the piles reports).
python scratch/stage13b/cap3_table.py > scratch/stage13b/cap3_table.md"""
import re, sys
sys.argv = [sys.argv[0], "s12a_"]
sys.path.insert(0, "scratch/stage12a")
import tables as T
SINS = T.SINS
PRE = [("no cap", "s12a_"), ("cap 1", "s13b_"), ("cap 2", "s13b_cap2_")]
RUNS = [(ps, sd) for ps in ("full", "lean") for sd in (1, 2)]

def load(prefix, ps, sd):
    T.PREFIX = prefix
    return T.lineups(4, ps, sd)

data = {(p, ps, sd): load(p, ps, sd) for _, p in PRE for ps, sd in RUNS}
def cell3(f):
    return " \\| ".join(f(p) for _, p in PRE)
pc = lambda x: f"{100*x:.1f}"
print("# Stage 13b: the CPU attack cap, no cap | cap 1 | cap 2\n")
print("4 players, 35 quartets, 8,040 matches a quartet (281,400 a file). Files `build/sim_step1/<prefix>4p_<full|lean>_s<seed>_<seed>.txt`,")
print("prefixes s12a_ (no cap), s13b_ (cap 1, as built), s13b_cap2_ (cap 2). Win rates in %, fair 25.0. Each cell: no cap | cap 1 | cap 2.\n")
print("## Win rate when dealt\n")
print("| Sin | " + " | ".join(f"{ps} s{sd}" for ps, sd in RUNS) + " |")
print("|---" * 5 + "|")
for sn in SINS:
    row = []
    for ps, sd in RUNS:
        def f(p):
            d = data[(p, ps, sd)]
            w = sum(v["wins"][sn] for k, v in d.items() if sn in k); m = sum(v["m"] for k, v in d.items() if sn in k)
            return pc(w / m)
        row.append(cell3(f))
    print(f"| {sn.capitalize()} | " + " | ".join(row) + " |")
print("\n## Wins by seat\n")
print("| Seat | " + " | ".join(f"{ps} s{sd}" for ps, sd in RUNS) + " |")
print("|---" * 5 + "|")
for i in range(4):
    row = []
    for ps, sd in RUNS:
        def f(p):
            d = data[(p, ps, sd)]; tot = sum(v["m"] for v in d.values())
            return pc(sum(v["seats"][i] for v in d.values()) / tot)
        row.append(cell3(f))
    print(f"| {i+1} | " + " | ".join(row) + " |")
row = []
for ps, sd in RUNS:
    def f(p):
        d = data[(p, ps, sd)]; tot = sum(v["m"] for v in d.values())
        return pc(sum(v["draws"] for v in d.values()) / tot)
    row.append(cell3(f))
print("| draws | " + " | ".join(row) + " |")
print("\n## Worst and best Sin in any quartet\n")
print("| | no cap | cap 1 | cap 2 |\n|---|---|---|---|")
cells_out = {}
for ps, sd in RUNS:
    ws, bs = [], []
    for _, p in PRE:
        d = data[(p, ps, sd)]
        cells = [(v["wins"][sn] / v["m"], sn, k) for k, v in d.items() for sn in k]
        w = min(cells); b = max(cells)
        nm = lambda k: "+".join(x.capitalize() for x in k)
        ws.append(f"worst {w[1].capitalize()} {pc(w[0])} in {nm(w[2])}; best {b[1].capitalize()} {pc(b[0])} in {nm(b[2])}")
        out = [c for c in cells if c[0] < .2 or c[0] > .3]
        cells_out[(p, ps, sd)] = out
    print(f"| {ps} s{sd} | " + " | ".join(ws) + " |")
print("\n## Cells outside 20 to 30% (a Sin's rate in one quartet; 140 cells a file)\n")
print("| | no cap | cap 1 | cap 2 |\n|---|---|---|---|")
for ps, sd in RUNS:
    r = []
    for _, p in PRE:
        o = cells_out[(p, ps, sd)]
        lo = sum(1 for c in o if c[0] < .2); hi = len(o) - lo
        r.append(f"{len(o)} ({lo} under, {hi} over)")
    print(f"| {ps} s{sd} | " + " | ".join(r) + " |")
for ps, sd in RUNS:
    o = sorted(cells_out[("s13b_cap2_", ps, sd)])
    print(f"\ncap 2, {ps} s{sd}: " + "; ".join(f"{sn.capitalize()} {pc(x)} in {'+'.join(y.capitalize()[:4] for y in k)}" for x, sn, k in o))
print("\n## Pile-on and rounds (seed 1, 4,000 matches a row; `s13a_piles_1.txt` | `s13b_piles_1.txt` | `s13b_cap2_piles_1.txt`)\n")
print("Seat-rounds from round 2, Aura's slow counted as a hit.\n")
def piles(fn):
    out = {}
    blk = None
    for line in open("build/sim_step1/" + fn, encoding="utf-8"):
        m = re.match(r"== 4 players, (full|lean),.*rounds avg ([\d.]+).*leader after round 4 wins (\d+)%", line)
        if m:
            blk = m.group(1); out[blk] = {"rounds": m.group(2), "l4": m.group(3)}
        m = re.match(r"\s+piles \(from round 2\): every seat .*?2\+ ([\d.]+)%.*\| leaders .*?2 ([\d.]+)%, 3\+ ([\d.]+)%; 2\+ ([\d.]+)%", line)
        if m and blk:
            out[blk].update(any2=m.group(1), l3=m.group(3), l2=m.group(4))
    return out
P = [piles(f) for f in ("s13a_piles_1.txt", "s13b_piles_1.txt", "s13b_cap2_piles_1.txt")]
print("| | full | lean |\n|---|---|---|")
for lab, k, suf in [("Leader 2+ hits", "l2", "%"), ("Leader 3+ hits", "l3", "%"), ("Any seat 2+ hits", "any2", "%"), ("Rounds a match", "rounds", ""), ("Leader after round 4 wins", "l4", "%")]:
    print(f"| {lab} | " + " | ".join(" \\| ".join(x[b][k] + suf for x in P) for b in ("full", "lean")) + " |")
print("\n## Ability uses a match, full s1 (the report's \"ability uses\" line)\n")
def uses(fn):
    for line in open("build/sim_step1/" + fn, encoding="utf-8"):
        if line.strip().startswith("ability uses:"):
            return {a.split(" ")[0] + " " + a.split(" ")[1] if False else re.match(r"\s*(.+?) ([\d.]+)/match", a).group(1): re.match(r"\s*(.+?) ([\d.]+)/match", a).group(2) for a in line.split(":", 1)[1].split(";")}
U = [uses(p + "4p_full_s1_1.txt") for _, p in PRE]
print("| Ability | no cap \\| cap 1 \\| cap 2 |\n|---|---|")
for k in ["Spark of Rage", "Vengeful Strike", "Cut a Deal", "Voracious Bite", "Lethargic Aura", "Charm", "Superiority", "Feast"]:
    print(f"| {k} | " + " \\| ".join(u.get(k, "?") for u in U) + " |")

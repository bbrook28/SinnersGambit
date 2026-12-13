"""Stage 13b, third and fourth sessions: no cap | everyone cap 1 | everyone cap 2 | human-only cap 1 from the raw sim files (LINEUP lines and the piles reports).
python scratch/stage13b/cap3_table.py > scratch/stage13b/cap3_table.md"""
import re, sys
sys.argv = [sys.argv[0], "s12a_"]
sys.path.insert(0, "scratch/stage12a")
import tables as T
SINS = T.SINS
PRE = [("no cap", "s12a_"), ("everyone cap 1", "s13b_"), ("everyone cap 2", "s13b_cap2_"), ("human-only cap 1", "s13b_hum_")]
RUNS = [(ps, sd) for ps in ("full", "lean") for sd in (1, 2)]

def load(prefix, ps, sd):
    T.PREFIX = prefix
    return T.lineups(4, ps, sd)

data = {(p, ps, sd): load(p, ps, sd) for _, p in PRE for ps, sd in RUNS}
def cell3(f):
    return " \\| ".join(f(p) for _, p in PRE)
pc = lambda x: f"{100*x:.1f}"
print("# Stage 13b: the CPU attack cap, no cap | everyone cap 1 | everyone cap 2 | human-only cap 1\n")
print("4 players, 35 quartets, 8,040 matches a quartet (281,400 a file). Files `build/sim_step1/<prefix>4p_<full|lean>_s<seed>_<seed>.txt`,")
print("prefixes s12a_ (no cap), s13b_ (everyone cap 1, the third session's), s13b_cap2_ (everyone cap 2), s13b_hum_ (human-only cap 1, a random seat a match a person to the rules, every seat played by the bot). Win rates in %, fair 25.0. Each cell: no cap | everyone 1 | everyone 2 | human-only 1. In the human-only column the per-Sin rate counts the human seat too; the CPU seats alone are under Human seat.\n")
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
print("| | no cap | everyone cap 1 | everyone cap 2 | human-only cap 1 |\n|---|---|---|---|---|")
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
print("| | no cap | everyone cap 1 | everyone cap 2 | human-only cap 1 |\n|---|---|---|---|---|")
for ps, sd in RUNS:
    r = []
    for _, p in PRE:
        o = cells_out[(p, ps, sd)]
        lo = sum(1 for c in o if c[0] < .2); hi = len(o) - lo
        r.append(f"{len(o)} ({lo} under, {hi} over)")
    print(f"| {ps} s{sd} | " + " | ".join(r) + " |")
for lab, pf in (("everyone cap 2", "s13b_cap2_"), ("human-only cap 1", "s13b_hum_")):
  for ps, sd in RUNS:
    o = sorted(cells_out[(pf, ps, sd)])
    print(f"\n{lab}, {ps} s{sd}: " + "; ".join(f"{sn.capitalize()} {pc(x)} in {'+'.join(y.capitalize()[:4] for y in k)}" for x, sn, k in o))
print("\n## Pile-on and rounds (seed 1, 4,000 matches a row; `s13a_piles_1.txt` | `s13b_piles_1.txt` | `s13b_cap2_piles_1.txt` | `s13b_hum_piles_1.txt`)\n")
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
P = [piles(f) for f in ("s13a_piles_1.txt", "s13b_piles_1.txt", "s13b_cap2_piles_1.txt", "s13b_hum_piles_1.txt")]
print("| | full | lean |\n|---|---|---|")
for lab, k, suf in [("Leader 2+ hits", "l2", "%"), ("Leader 3+ hits", "l3", "%"), ("Any seat 2+ hits", "any2", "%"), ("Rounds a match", "rounds", ""), ("Leader after round 4 wins", "l4", "%")]:
    print(f"| {lab} | " + " | ".join(" \\| ".join(x[b][k] + suf for x in P) for b in ("full", "lean")) + " |")
print("\n## Ability uses a match, full s1 (the report's \"ability uses\" line)\n")
def uses(fn):
    for line in open("build/sim_step1/" + fn, encoding="utf-8"):
        if line.strip().startswith("ability uses:"):
            return {a.split(" ")[0] + " " + a.split(" ")[1] if False else re.match(r"\s*(.+?) ([\d.]+)/match", a).group(1): re.match(r"\s*(.+?) ([\d.]+)/match", a).group(2) for a in line.split(":", 1)[1].split(";")}
U = [uses(p + "4p_full_s1_1.txt") for _, p in PRE]
print("| Ability | no cap \\| everyone 1 \\| everyone 2 \\| human-only 1 |\n|---|---|")
for k in ["Spark of Rage", "Vengeful Strike", "Cut a Deal", "Voracious Bite", "Lethargic Aura", "Charm", "Superiority", "Feast"]:
    print(f"| {k} | " + " \\| ".join(u.get(k, "?") for u in U) + " |")

print("\n## Human seat (human-only cap 1: a random seat a match is a person to the rules, played by the same bot)\n")
print("From each file's \"human seat\" lines. Fair 25.0%. CPU hits counted from round 2.\n")
def human(fn):
    out = {}
    blk = None
    for line in open("build/sim_step1/" + fn, encoding="utf-8"):
        m = re.match(r"== 4 players, (full|lean),", line)
        if m:
            blk = m.group(1); out[blk] = {}
        if not blk:
            continue
        m = re.match(r"\s+human seat \(.*\): won ([\d.]+)% of (\d+) matches.*led after round 4 in ([\d.]+)% of matches and won (\d+)%", line)
        if m:
            out[blk].update(win=m.group(1), n=m.group(2), led=m.group(3), ledwin=m.group(4))
        m = re.match(r"\s+human seat win rate by the Sin it held: (.*)", line)
        if m:
            out[blk]["bysin"] = dict((x.split(" ")[0], x.split(" ")[1]) for x in m.group(1).split(", "))
        m = re.match(r"\s+CPU seats' win rate when dealt: (.*)", line)
        if m:
            out[blk]["cpusin"] = dict((x.split(" ")[0], x.split(" ")[1]) for x in m.group(1).split(", "))
        m = re.match(r"\s+CPU hits a round .*on the human seat: .*?2\+ ([\d.]+)%, 3\+ ([\d.]+)% \| on the CPU seats: .*?2\+ ([\d.]+)%, 3\+ ([\d.]+)%", line)
        if m:
            out[blk].update(h2=m.group(1), h3=m.group(2), c2=m.group(3), c3=m.group(4))
    return out
HF = [("piles s1 full", "s13b_hum_piles_1.txt", "full"), ("piles s1 lean", "s13b_hum_piles_1.txt", "lean")] + [(f"lineups {ps} s{sd}", f"s13b_hum_4p_{ps}_s{sd}_{sd}.txt", ps) for ps, sd in RUNS]
H = [(lab, human(fn)[b]) for lab, fn, b in HF]
print("| | " + " | ".join(lab for lab, _ in H) + " |\n|---" * 1 + "|---" * len(H) + "|")
for lab, k in [("Human seat wins %", "win"), ("Matches", "n"), ("Human seat 2+ CPU hits a round %", "h2"), ("Human seat 3+ %", "h3"), ("CPU seats 2+ CPU hits a round %", "c2"), ("CPU seats 3+ %", "c3"), ("Human seat leads after round 4 %", "led"), ("... and wins %", "ledwin")]:
    print(f"| {lab} | " + " | ".join(h.get(k, "?") for _, h in H) + " |")
print("\n### Human seat's win rate by the Sin it held | the CPU seats' win rate when dealt (lineups files)\n")
print("| Sin | " + " | ".join(lab for lab, _ in H[2:]) + " |\n|---" + "|---" * len(H[2:]) + "|")
for sn in SINS:
    c = sn.capitalize()
    print(f"| {c} | " + " | ".join(f"{h['bysin'].get(c, '?')} \\| {h['cpusin'].get(c, '?')}" for _, h in H[2:]) + " |")

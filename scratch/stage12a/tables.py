"""Stage 12a: tables from the raw sim files build/sim_step1/s12a_*_s<seed>_<seed>.txt (LINEUP lines)."""
import re, math, itertools, sys
SINS = ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth"]
B = "build/sim_step1/"
PREFIX = sys.argv[1] if len(sys.argv) > 1 else "s12a_"  # file prefix, e.g. s13b_

def lineups(n, ps, seed):
    out = {}
    for line in open(f"{B}{PREFIX}{n}p_{ps}_s{seed}_{seed}.txt", encoding="utf-8"):
        if not line.startswith("LINEUP"):
            continue
        f = [x.strip() for x in line[7:].split("|")]
        key = tuple(f[0].split("+"))
        m = int(f[1].split()[1])
        wins = {a.split()[0]: int(a.split()[1]) for a in f[2][5:].split(", ")}
        draws = int(f[3].split()[1])
        seats = [int(x) for x in f[4].split()[1:]]
        ab = {}
        if f[5] != "abilities":
            for a in f[5][10:].split(", "):
                k, u, g, o = a.split()
                ab[k] = (int(u), int(g), int(o))
        cf = {}
        if f[6] != "cf":
            for a in f[6][3:].split(", "):
                k, c, v = a.split()
                cf[k] = (int(c), float(v))
        out[key] = dict(m=m, wins=wins, draws=draws, seats=seats, ab=ab, cf=cf)
    return out

def pct(x): return f"{100*x:.1f}"

def report(n, passes=("full", "lean"), seeds=(1, 2)):
    data = {(ps, sd): lineups(n, ps, sd) for ps in passes for sd in seeds}
    fair = 1 / n
    print(f"\n######## {n} players")
    # seat win rates
    for ps in passes:
        for sd in seeds:
            d = data[(ps, sd)]
            tot = sum(v["m"] for v in d.values())
            seats = [sum(v["seats"][i] for v in d.values()) / tot for i in range(n)]
            dr = sum(v["draws"] for v in d.values()) / tot
            print(f"seat wins {ps} s{sd}: " + ", ".join(f"seat {i+1} {pct(x)}" for i, x in enumerate(seats)) + f"; draws {pct(dr)}; matches {tot}")
    return data

def rate(d, key, sin):
    v = d[key]; return v["wins"][sin] / v["m"]

def two(data, passes=("full", "lean"), seeds=(1, 2)):
    for ps in list(passes) + ["both"]:
        use = [(p, s) for p in (passes if ps == "both" else [ps]) for s in seeds]
        print(f"\n2p matrix, {ps} (row's win rate against column; seeds {'/'.join(map(str,seeds))} pooled; 95% margin per cell about +/-{196*math.sqrt(.25/(20000*len(use))):.1f})")
        print("| | " + " | ".join(s.capitalize() for s in SINS) + " | Avg |")
        print("|---" * (len(SINS) + 2) + "|")
        cells = {}
        for a in SINS:
            row = []
            for b in SINS:
                if a == b:
                    row.append("-"); continue
                key = tuple(x for x in SINS if x in (a, b))
                r = sum(rate(data[u], key, a) for u in use) / len(use)
                cells[(a, b)] = r
                row.append(pct(r))
            avg = sum(cells[(a, b)] for b in SINS if b != a) / 6
            print(f"| {a.capitalize()} | " + " | ".join(row) + f" | {pct(avg)} |")
        worst = sorted(((abs(cells[(a, b)] - .5), a, b) for a, b in cells if SINS.index(a) < SINS.index(b)), reverse=True)
        print("worst pairs: " + "; ".join(f"{a.capitalize()} v {b.capitalize()} {pct(cells[(a,b)])}-{pct(cells[(b,a)])}" for _, a, b in worst[:6]))
        print("pairs within 5 of 50: %d of 21; within 3: %d" % (sum(1 for x in worst if x[0] <= .05), sum(1 for x in worst if x[0] <= .03)))
        # per-seed spread check
        if ps != "both":
            for (a, b) in [(w[1], w[2]) for w in worst[:3]]:
                key = tuple(x for x in SINS if x in (a, b))
                print(f"   {a} v {b} by seed: " + ", ".join(pct(rate(data[(ps, s)], key, a)) for s in seeds))

def multi(data, n, passes=("full", "lean"), seeds=(1, 2), show=8):
    fair = 1 / n
    for ps in list(passes) + ["both"]:
        use = [(p, s) for p in (passes if ps == "both" else [ps]) for s in seeds]
        rows = []
        for key in data[use[0]]:
            r = {sn: sum(rate(data[u], key, sn) for u in use) / len(use) for sn in key}
            rows.append((max(abs(x - fair) for x in r.values()), key, r))
        rows.sort(reverse=True)
        print(f"\n{n}p sets furthest from fair, {ps} (fair {pct(fair)}):")
        for off, key, r in rows[:show]:
            print("  " + ", ".join(f"{s.capitalize()} {pct(r[s])}" for s in key) + f"   (worst off fair {pct(off)})")
        print(f"  sets with every Sin within 5 of fair: {sum(1 for x in rows if x[0] <= .05)} of {len(rows)}; within 8: {sum(1 for x in rows if x[0] <= .08)}; median worst off fair {pct(sorted(x[0] for x in rows)[len(rows)//2])}")
        print(f"  per Sin, {ps}: average, best set, worst set")
        for sn in SINS:
            mine = [(r[sn], key) for _, key, r in rows if sn in key]
            avg = sum(x for x, _ in mine) / len(mine)
            b = max(mine); w = min(mine)
            nm = lambda k: "+".join(x.capitalize() for x in k if x != sn)
            print(f"  | {sn.capitalize()} | {pct(avg)} | {pct(b[0])} with {nm(b[1])} | {pct(w[0])} with {nm(w[1])} |")

def envy_lust(data, seeds=(1, 2)):
    key = ("lust", "envy")
    print("\nEnvy v Lust, per match (both seeds pooled)")
    for ps in ("full", "lean"):
        m = sum(data[(ps, s)][key]["m"] for s in seeds)
        ab = {}; cf = {}
        for s in seeds:
            for k, v in data[(ps, s)][key]["ab"].items():
                ab[k] = tuple(a + b for a, b in zip(ab.get(k, (0, 0, 0)), v))
            for k, v in data[(ps, s)][key]["cf"].items():
                cf[k] = tuple(a + b for a, b in zip(cf.get(k, (0, 0.0)), v))
        er = sum(rate(data[(ps, s)], key, "envy") for s in seeds) / len(seeds)
        print(f"  {ps}: Envy wins {pct(er)}")
        for k, (u, g, o) in sorted(ab.items()):
            print(f"    {k}: {u/m:.2f} uses a match, {g/u:+.1f} each to the user as the sim counts it, {g/m:+.1f} a match")
        for k, (c, v) in sorted(cf.items()):
            print(f"    cf {k}: {c/m:.2f} rolls a match, {v/c:+.1f} a roll, {v/m:+.1f} a match")

if __name__ == "__main__":
    try:
        d2 = report(2); two(d2); envy_lust(d2)
    except FileNotFoundError as e:
        print("no 2p", e)
    try:
        d3 = report(3); multi(d3, 3)
    except FileNotFoundError as e:
        print("no 3p", e)
    try:
        d4 = report(4); multi(d4, 4, show=6)
    except FileNotFoundError as e:
        print("no 4p", e)

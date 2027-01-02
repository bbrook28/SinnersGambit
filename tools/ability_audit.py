#!/usr/bin/env python3
"""Step 1 ability audit (0.28.2): the value of every Sin's abilities by dice count, by exact enumeration where it is
possible and Monte Carlo (200k rolls a cell) where it is not, with Monte Carlo cross-checks of the exact figures.

Usage:  python3 tools/ability_audit.py [key=value ...] [--md docs/ability-audit.md] [--mc N]
Any key of game/config.gd DEFAULTS can be overridden (feast_gain=60, aura_gain=0, ...), so a proposed number change
can be priced before it is made. The scoring is restated from game/config.gd + game/rules.gd (score, lows, settle):
a die showing 1..low_max scores 0, a higher one face x face_points; a roll of only lows is Purgatory.

Every reading the rules leave open is listed in ASSUMPTIONS below and printed at the end of the report.
"""
import itertools, random, statistics, sys, re, os
from functools import lru_cache

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load_defaults():
    """The numbers, read from game/config.gd itself (so the audit follows the game)."""
    src = open(os.path.join(ROOT, "game/config.gd"), encoding="utf-8").read()
    body = src[src.index("const DEFAULTS"):src.index("}\n", src.index("const DEFAULTS"))]
    cfg = {}
    for m in re.finditer(r'"(\w+)":\s*(-?\d+)', body):
        cfg[m.group(1)] = int(m.group(2))
    return cfg


CFG = load_defaults()
DICE = range(1, 9)        # own dice counts
RIVALS = (2, 4, 6)        # rival dice counts
ROUNDS = (7, 4, 1)        # rounds left, for a die gained or lost
MID_R = 4                 # the rounds left used in the per-Sin tables for a die gained or lost for good
MC_N = 200_000


def fs(f):
    return 0 if f <= CFG["low_max"] else f * CFG["face_points"]


def score(roll):
    return sum(fs(f) for f in roll)


def purg(roll):
    return all(f <= CFG["low_max"] for f in roll)


@lru_cache(None)
def rolls(n):
    return list(itertools.product(range(1, 7), repeat=n))


@lru_cache(None)
def score_dist(n):
    """{score: probability} of a free player's roll of n dice (a Purgatory roll scores 0)."""
    d = {}
    p = 1 / 6 ** n
    for r in rolls(n):
        s = score(r)
        d[s] = d.get(s, 0) + p
    return d


# ---- A. the baseline: the per-turn rate of a player on n dice, Purgatory included (a two-state chain)

@lru_cache(None)
def chain(n):
    """(rate g, P(Purgatory) per free roll q, cost of entering Purgatory delta = h_free - h_purg)."""
    if n <= 0:
        return 0.0, 1.0, 0.0
    lowp = CFG["low_max"] / 6
    q = lowp ** n
    e = n * sum(fs(f) for f in range(1, 7)) / 6                  # expected score of a free roll
    hi_mean = sum(fs(f) for f in range(CFG["low_max"] + 1, 7)) / (6 - CFG["low_max"])
    esc_p = 1 - (1 - lowp) ** n                                   # one low die frees you (escape_lows = 1)
    if CFG["escape_lows"] != 1:
        raise SystemExit("the chain assumes escape_lows = 1")
    e_esc = e - (1 - lowp) ** n * n * hi_mean                     # scored on the escape roll (all-high rolls stay in)
    pi_f = 1 / (1 + q / esc_p)
    pi_p = 1 - pi_f
    g = pi_f * e + pi_p * e_esc
    delta = (e - g) / q if q > 0 else 0.0                          # h_F - h_P: from h_F = e - g + q h_P + (1-q) h_F
    return g, q, delta


def rate(n):
    return chain(n)[0]


def mv(n):
    """The value of one more die for one roll, at n dice: rate(n+1) - rate(n)."""
    return rate(n + 1) - rate(n)


def die_value(n, rounds):
    """A die gained at n dice, rolled for that many of your turns."""
    return rounds * mv(n)


def purg_cost(n):
    return chain(n)[2]


# ---- the abilities. Each returns {"own": net own points, "rival": points the rival(s) lose (positive = loss)}.

def best_or_zero(values):
    return max(values) if values else 0.0


@lru_cache(None)
def whisper(n, m):
    """Lust before scoring: the best swap of one own die for a higher die of a rival's last roll (one rival, m dice).
    The swap counts its score change and Purgatory avoided (an all-low roll that takes a 4-6 is out of Purgatory).
    Used only when it gains. The rival loses nothing scored (rules.gd: a die swapped into a scored roll changes nothing)."""
    tot = 0.0
    dist_max = {}
    for r in rolls(m):
        k = max(r)
        dist_max[k] = dist_max.get(k, 0) + 1 / 6 ** m
    pc = purg_cost(n)
    for r in rolls(n):
        lo = min(r)
        base = score(r) - (pc if purg(r) else 0)
        for top, p in dist_max.items():
            if top <= lo:
                continue
            new = list(r)
            new[new.index(lo)] = top
            v = score(new) - (pc if purg(new) else 0)
            tot += max(0.0, v - base) * p / 6 ** n
    return tot


@lru_cache(None)
def glance(n, m):
    """Envy before the roll: one die is not rolled and shows the rival's highest die (one rival, m dice).
    Gain: that face against a rolled die, and Purgatory less likely. Used only when it gains (it can lose on a 1-3)."""
    if n < 1:
        return 0.0
    pc = purg_cost(n)
    plain = rate_roll(n)
    tot = 0.0
    dist_max = {}
    for r in rolls(m):
        k = max(r)
        dist_max[k] = dist_max.get(k, 0) + 1 / 6 ** m
    for top, p in dist_max.items():
        e = 0.0
        for r in rolls(n - 1):
            rr = r + (top,)
            e += (score(rr) - (pc if purg(rr) else 0)) / 6 ** (n - 1)
        tot += max(0.0, e - plain) * p
    return tot


@lru_cache(None)
def rate_roll(n):
    """A free roll's expected score less the expected cost of the Purgatory it may bring."""
    return sum(score(r) - (purg_cost(n) if purg(r) else 0) for r in rolls(n)) / 6 ** n


@lru_cache(None)
def spark(m):
    """Wrath makes a rival (m dice) reroll a 6 if they show one, else a 5. Rival loses the die's score, gains the
    reroll's, and loses spark_loss on a 1-3. Own: nothing. Averaged over the rival's roll; 0 when there is no 5 or 6."""
    reroll = sum(fs(f) for f in range(1, 7)) / 6
    lose = CFG["low_max"] / 6 * CFG["spark_loss"]
    tot = 0.0
    for r in rolls(m):
        k = max(r)
        if k >= CFG["spark_min"]:
            tot += (fs(k) - reroll + lose) / 6 ** m
    return tot


def strike(n, m, free):
    """Target chooses: lose strike_loss, or give a die for strike_rounds of Wrath's turns. They choose the cheaper:
    the die if strike_rounds x mv(m-1) (their loss) is under strike_loss and they can spare one (min_dice)."""
    cost = 0 if free else CFG["strike_cost"]
    loss_die = CFG["strike_rounds"] * mv(m - 1)
    if m - 1 >= CFG["min_dice"] and loss_die < CFG["strike_loss"]:
        return {"own": -cost + die_value(n, CFG["strike_rounds"]), "rival": loss_die, "choice": "die"}
    return {"own": -cost, "rival": CFG["strike_loss"], "choice": "points"}


def deal(n, m):
    """Target chooses: pay deal_pay to Greed, or give a die for deal_rounds. Never free."""
    loss_die = CFG["deal_rounds"] * mv(m - 1)
    if m - 1 >= CFG["min_dice"] and loss_die < CFG["deal_pay"]:
        return {"own": -CFG["deal_cost"] + die_value(n, CFG["deal_rounds"]), "rival": loss_die, "choice": "die"}
    return {"own": -CFG["deal_cost"] + CFG["deal_pay"], "rival": CFG["deal_pay"], "choice": "points"}


@lru_cache(None)
def allure_match(m1, m2, mc=MC_N):
    """P(match) when two players with m1, m2 dice who share a value each pick one die at random (Monte Carlo)."""
    rng = random.Random(7 + m1 * 10 + m2)
    hits = tries = 0
    while tries < mc:
        a = [rng.randint(1, 6) for _ in range(m1)]
        b = [rng.randint(1, 6) for _ in range(m2)]
        if not set(a) & set(b):
            continue
        tries += 1
        hits += rng.choice(a) == rng.choice(b)
    return hits / tries


def allure(n, m, smart=False):
    """Match: Lust takes one die for good (valued for MID_R rounds). No match: the two dice swap in already scored
    rolls, which changes no one's points. Random picks (smart=False) or targets who avoid a match (smart=True: 0)."""
    p = 0.0 if smart else allure_match(m, m)
    own = -CFG["allure_cost"] + p * die_value(n, MID_R)
    rival = p * die_value(m - 1, MID_R) if m - 1 >= CFG["min_dice"] else 0.0
    return {"own": own, "rival": rival, "p": p}


def hubris_table(n, m):
    """Pride declares against the previous player's last roll (m dice; 0 if they were in Purgatory).
    Returns (P(win), net always declaring, net declaring only when it pays). Net = against not declaring."""
    bars = score_dist(m)
    sd = score_dist(n)
    plain = sum(s * p for s, p in sd.items())
    pwin = net_all = net_best = 0.0
    p_purg = (CFG["low_max"] / 6) ** n
    for b, pb in bars.items():
        win = sum(p for s, p in sd.items() if s > b and s > 0)
        e = sum((s * CFG["hubris_win_pct"] // 100 + CFG["hubris_win_add"]) * p for s, p in sd.items() if s > b and s > 0)
        e -= CFG["hubris_fail_loss"] * (1 - win - p_purg)
        f = e - plain
        pwin += win * pb
        net_all += f * pb
        net_best += max(0.0, f) * pb
    return pwin, net_all, net_best


def superiority(free):
    """Armed until Pride's next turn: the first attacker loses superiority_loss. Own: the cost. Rival: 20 if attacked."""
    return {"own": 0 if free else -CFG["superiority_cost"], "rival": CFG["superiority_loss"]}


def feast(n, rounds):
    """Give a scoring die to the supply for feast_gain. Needs a spare die (n > min_dice) and a 4-6 in the roll.
    The die is gone for the rounds left (unless bought back: see the loop)."""
    if n <= CFG["min_dice"]:
        return None
    p_score = 1 - (CFG["low_max"] / 6) ** n
    return p_score * (CFG["feast_gain"] - die_value(n - 1, rounds))


def bite(free):
    return {"own": CFG["bite_steal"] - (0 if free else CFG["bite_cost"]), "rival": CFG["bite_steal"]}


@lru_cache(None)
def drip(n):
    """Passive: a free roll scoring under drip_under gains drip_gain."""
    return sum(p for s, p in score_dist(n).items() if s < CFG["drip_under"]) * CFG["drip_gain"] - \
        (CFG["low_max"] / 6) ** n * CFG["drip_gain"]   # a Purgatory roll (score 0) does not pay


@lru_cache(None)
def aura_loss(m):
    """The target's next roll: one die rolled twice, the lower kept. What it costs them, Purgatory included."""
    pc = purg_cost(m)
    tot = 0.0
    for r in rolls(m):
        for x in range(1, 7):
            rr = (min(r[0], x),) + r[1:]
            tot += ((score(r) - (pc if purg(r) else 0)) - (score(rr) - (pc if purg(rr) else 0))) / 6 ** (m + 1)
    return tot


def aura(free, m):
    return {"own": CFG["aura_gain"] - (0 if free else CFG["aura_cost"]), "rival": aura_loss(m)}


def buy(n, rounds):
    return die_value(n, rounds) - CFG["die_cost"]


# ---- the classification

def grade(v, med):
    if v is None:
        return "n/a"
    if v < 5:
        return "DEAD"
    if med and v > 2 * med:
        return "HOT"
    return "OK"


def fmt(v):
    return "n/a" if v is None else ("%+.0f" % v)


def build():
    """Rows: (sin, ability, {n: own}, {n: rival or None}, note)."""
    rows = []
    def add(sin, name, own, rival=None, note=""):
        rows.append((sin, name, own, rival, note))
    for m in RIVALS:
        add("wrath", "Spark of Rage (rival %d)" % m, {n: 0.0 for n in DICE}, {n: spark(m) for n in DICE},
            "own 0 by the card; the rival's loss is the point")
    for free in (False, True):
        for m in RIVALS:
            st = {n: strike(n, m, free) for n in DICE}
            add("wrath", "Vengeful Strike %s (rival %d)" % ("free" if free else "paid", m), {n: st[n]["own"] for n in DICE},
                {n: st[n]["rival"] for n in DICE}, "target gives " + st[4]["choice"])
    add("greed", "The Vig (per opponent buy)", {n: float(CFG["vig"]) for n in DICE}, None, "passive")
    for m in RIVALS:
        d = {n: deal(n, m) for n in DICE}
        add("greed", "Cut a Deal (rival %d)" % m, {n: d[n]["own"] for n in DICE}, {n: d[n]["rival"] for n in DICE},
            "target gives " + d[4]["choice"] + "; never free")
    for m in RIVALS:
        add("lust", "Whisper of Desire (rival %d)" % m, {n: whisper(n, m) for n in DICE}, {n: 0.0 for n in DICE},
            "best swap, before scoring")
    for m in RIVALS:
        al = {n: allure(n, m) for n in DICE}
        add("lust", "Entangling Allure (rivals %d, random picks)" % m, {n: al[n]["own"] for n in DICE},
            {n: al[n]["rival"] for n in DICE}, "P(match) %.2f" % al[4]["p"])
    add("lust", "Entangling Allure (targets avoid a match)", {n: allure(n, 4, True)["own"] for n in DICE}, None, "")
    for m in RIVALS:
        add("envy", "Green-Eyed Glance (rival %d)" % m, {n: glance(n, m) for n in DICE}, None, "")
    g = CFG["grasp_cost"]
    add("envy", "Jealous Grasp: copy Feast", {n: (None if feast(n, MID_R) is None else feast(n, MID_R) - g) for n in DICE},
        None, "die valued for %d rounds" % MID_R)
    add("envy", "Jealous Grasp: copy Whisper (rival 4)", {n: whisper_copy(n, 4) - g for n in DICE}, None, "after scoring")
    add("envy", "Jealous Grasp: copy Slow Drip", {n: drip(n) - g for n in DICE}, None, "")
    add("envy", "Jealous Grasp: copy Spark (rival 4)", {n: -float(g) for n in DICE}, {n: spark(4) for n in DICE}, "")
    for m in RIVALS:
        add("pride", "Hubris (bar: rival %d)" % m, {n: hubris_table(n, m)[2] for n in DICE}, None,
            "declared only when it pays")
    for free in (False, True):
        su = superiority(free)
        add("pride", "Superiority %s" % ("free" if free else "paid"), {n: float(su["own"]) for n in DICE},
            {n: float(su["rival"]) for n in DICE}, "rival loss only if Pride is attacked")
    for r in ROUNDS:
        add("gluttony", "Feast (%d rounds left)" % r, {n: feast(n, r) for n in DICE}, None, "die not bought back")
    add("gluttony", "Feast + buy it back (loop)", {n: feast_loop(n) for n in DICE}, None, "every other turn")
    for free in (False, True):
        b = bite(free)
        add("gluttony", "Voracious Bite %s" % ("free" if free else "paid"), {n: float(b["own"]) for n in DICE},
            {n: float(b["rival"]) for n in DICE}, "")
    add("sloth", "Slow Drip", {n: drip(n) for n in DICE}, None, "passive")
    for free in (False, True):
        for m in RIVALS:
            a = aura(free, m)
            add("sloth", "Lethargic Aura %s (rival %d)" % ("free" if free else "paid", m), {n: float(a["own"]) for n in DICE},
                {n: a["rival"] for n in DICE}, "")
    for r in ROUNDS:
        add("all", "Buy a die (%d rounds left)" % r, {n: buy(n, r) for n in DICE}, None, "")
    return rows


@lru_cache(None)
def whisper_copy(n, m):
    """Envy through Jealous Grasp, after scoring: the best swap changes the score by the faces' difference;
    the roll was scored, so no Purgatory to escape (and Envy in Purgatory cannot use abilities)."""
    dist_max = {}
    for r in rolls(m):
        k = max(r)
        dist_max[k] = dist_max.get(k, 0) + 1 / 6 ** m
    tot = 0.0
    for r in rolls(n):
        if purg(r):
            continue
        lo = min(r)
        for top, p in dist_max.items():
            if top > lo:
                tot += (fs(top) - fs(lo)) * p / 6 ** n
    return tot


def feast_loop(n):
    """Buy a die (die_cost, plus vig to Greed) and Feast one in the same turn: dice count unchanged, feast_gain - die_cost.
    Needs a 4-6 in the roll and a spare die. Feast rests a turn, so this is per use, every other turn."""
    if n <= CFG["min_dice"]:
        return None
    return (1 - (CFG["low_max"] / 6) ** n) * (CFG["feast_gain"] - CFG["die_cost"])


# ---- Monte Carlo cross-checks of the exact figures

def mc_checks(N):
    rng = random.Random(1)
    out = []
    for n in (1, 3, 6):
        tot = pg = 0
        for _ in range(N):
            r = [rng.randint(1, 6) for _ in range(n)]
            tot += score(r)
            pg += purg(r)
        out.append(("E[score] %d dice" % n, n * 25.0, tot / N))
        out.append(("P(Purgatory) %d dice" % n, (CFG["low_max"] / 6) ** n, pg / N))
    # the chain's rate, by playing turns
    for n in (2, 4):
        inp = False
        tot = 0
        for _ in range(N):
            r = [rng.randint(1, 6) for _ in range(n)]
            if inp:
                if not all(f >= 4 for f in r):
                    inp = False
                    tot += score(r)
            else:
                tot += score(r)
                inp = purg(r)
        out.append(("rate %d dice" % n, rate(n), tot / N))
    for m in (2, 4):
        tot = 0.0
        for _ in range(N):
            x = [rng.randint(1, 6) for _ in range(m)]
            hi = max(x)
            if hi >= 5:
                f = rng.randint(1, 6)
                tot += fs(hi) - fs(f) + (CFG["spark_loss"] if f <= 3 else 0)
        out.append(("Spark rival loss, rival %d" % m, spark(m), tot / N))
    for n, m in ((3, 3), (4, 5)):
        bars = 0
        wins = 0
        for _ in range(N):
            b = [rng.randint(1, 6) for _ in range(m)]
            a = [rng.randint(1, 6) for _ in range(n)]
            sa = score(a)
            wins += (sa > score(b) and sa > 0)
        out.append(("Hubris P(win) %d vs %d" % (n, m), hubris_table(n, m)[0], wins / N))
    return out


ASSUMPTIONS = [
    "Scoring, Purgatory and the escape as built (rules.gd score/settle): 4-6 score 10x face, all 1-3 is Purgatory, one 1-3 on the next roll frees you and its 4-6 score.",
    "A player's per-turn value on n dice is the long-run average of that two-state chain (free / Purgatory). The value of one more die is rate(n+1) - rate(n) a roll; a die gained or lost for R rounds is R times that.",
    "Purgatory's cost (for Whisper, Glance, Aura) is the chain's bias h_free - h_purg at that dice count. Purgatory's other costs (no buying, no abilities) are not priced.",
    "\"Best moment\" means used optimally after seeing the dice, averaged over random dice: Whisper takes the best swap, Glance the rival's highest die, Hubris is declared only when it pays, Feast gives the lowest scoring die. Abilities used only when they gain score 0 when they would lose.",
    "Rivals' last rolls are uniform random rolls of 2, 4 or 6 dice, one rival at a time (where several opponents show dice, Whisper, Glance and Spark do better than shown).",
    "A target who chooses (Strike, Deal) chooses the cheaper for them: the die if its loss over the loan (rounds x mv(their dice - 1)) is under the points; a rival on 2 dice must pay points.",
    "Entangling Allure: P(match) with each target picking one of their dice at random, given they share a value (Monte Carlo, 200k pairs). Targets who pick to avoid a match (any die value the other lacks) make it 0. A no-match swap changes dice in rolls already scored, so no one's points (rules.gd header); the swapped faces only change what Spark, Whisper and Glance can see later.",
    "A die Lust takes, a die Feast gives up, and a bought die are valued for 4 rounds in the per-Sin tables (7, 4 and 1 in C).",
    "Hubris's bar is the previous player's last roll on 2, 4 or 6 dice (0 when they were in Purgatory). The first player's bar of 50 is not tabled. A Purgatory roll under Hubris is neither won nor lost (scores 0, as without it).",
    "Spark of Rage rerolls the rival's highest die (a 6 before a 5); a hit on a Hubris-won roll (last_mult) is not priced.",
    "Superiority is priced as its cost; the attacker's 20 is listed as a rival loss though it only lands if Pride is attacked before Pride's next turn.",
    "Jealous Grasp is priced per copied ability; Envy can only copy what someone used this round. Glance (Tier 1) and Grasp (Tier 2) cannot both be used in one turn (one ability a turn).",
    "One ability a turn (0.27.0) is not priced as an opportunity cost: each cell is that ability alone against using nothing.",
    "The 1000 limit on Whisper, the final round, and Tier 2's 350 points are ignored (cells assume the ability is open).",
    "Free attacks (0.26.0) are priced at cost 0, as rules.gd cost_now does; their gains (Aura's +10, Bite's steal) are unchanged.",
    "The numbers are read from game/config.gd at run time (0.28.2 run: die 20, Cut a Deal 50, Allure 40; 0.29.0: 50, 10, 10). docs/step1-rules.md said Cut a Deal cost 70 until 0.29.0 fixed it.",
]


def main():
    global MC_N
    md = None
    args = sys.argv[1:]
    i = 0
    while i < len(args):
        a = args[i]
        if a == "--md":
            md = args[i + 1]; i += 2; continue
        if a == "--mc":
            MC_N = int(args[i + 1]); i += 2; continue
        k, v = a.split("=")
        if k not in CFG:
            raise SystemExit("no such config key: " + k)
        CFG[k] = int(v)
        i += 1
    rows = build()
    oks = [v for _, _, own, _, _ in rows for v in own.values() if v is not None and v >= 5]
    med = statistics.median(oks) if oks else 0
    L = []
    L.append("## A. Baseline per dice count\n")
    L.append("| Dice | E[roll] | P(Purgatory) | Rate a turn (Purgatory included) | One more die, a roll | Purgatory costs |")
    L.append("|---|---|---|---|---|---|")
    for n in DICE:
        g, q, d = chain(n)
        L.append("| %d | %.1f | %.3f | %.1f | %+.1f | %.0f |" % (n, n * 25.0, q, g, mv(n), d))
    L.append("\n## C. A die gained or lost, by rounds left (= rounds x one more die)\n")
    L.append("| Dice before | " + " | ".join("%d left" % r for r in ROUNDS) + " | Bought for %d: net at " % CFG["die_cost"] + ", ".join(str(r) for r in ROUNDS) + " |")
    L.append("|---|" + "---|" * (len(ROUNDS) + 1))
    for n in DICE:
        L.append("| %d | " % n + " | ".join("%.0f" % die_value(n, r) for r in ROUNDS) + " | " + ", ".join("%+.0f" % buy(n, r) for r in ROUNDS) + " |")
    L.append("\n## B. Per Sin: net own points for one use, by own dice count (DEAD under +5, HOT over %.0f = double the median OK cell %.0f)\n" % (2 * med, med))
    for sin in ["wrath", "greed", "lust", "envy", "pride", "gluttony", "sloth", "all"]:
        L.append("### %s\n" % ("Everyone" if sin == "all" else sin.capitalize()))
        L.append("| Ability | " + " | ".join(str(n) for n in DICE) + " | Rival loses | Note |")
        L.append("|---|" + "---|" * (len(DICE) + 2))
        for s, name, own, rival, note in rows:
            if s != sin:
                continue
            cells = " | ".join("%s %s" % (grade(own[n], med), fmt(own[n])) for n in DICE)
            rv = "" if rival is None else ("%.0f" % rival[4] if len(set(round(x) for x in rival.values())) == 1 else "%.0f to %.0f" % (min(rival.values()), max(rival.values())))
            L.append("| %s | %s | %s | %s |" % (name, cells, rv, note))
        L.append("")
    L.append("## D. Hubris: P(win) and net, own dice 3-6 against a bar from a rival rolling 3-6\n")
    L.append("| Own \\ rival | " + " | ".join("%d" % m for m in range(3, 7)) + " |")
    L.append("|---|---|---|---|---|")
    for n in range(3, 7):
        cells = []
        for m in range(3, 7):
            pw, na, nb = hubris_table(n, m)
            cells.append("%.0f%%, %+.0f (%+.0f)" % (100 * pw, na, nb))
        L.append("| %d | %s |" % (n, " | ".join(cells)))
    L.append("\nEach cell: P(win), net always declaring (net declaring only when the bar makes it pay).\n")
    L.append("## E. Loops\n")
    L.append("| Dice | Buy + Feast, one turn | |")
    L.append("|---|---|---|")
    for n in DICE:
        v = feast_loop(n)
        L.append("| %d | %s | %s |" % (n, fmt(v), grade(v, med)))
    L.append("\n## Monte Carlo cross-checks (%d rolls each)\n" % MC_N)
    L.append("| Figure | Exact | Monte Carlo |")
    L.append("|---|---|---|")
    for name, ex, mc in mc_checks(MC_N):
        L.append("| %s | %.3f | %.3f |" % (name, ex, mc))
    L.append("\n## Assumptions\n")
    for a in ASSUMPTIONS:
        L.append("- " + a)
    text = "\n".join(L) + "\n"
    if md:
        open(md, "w", encoding="utf-8").write(text)
    else:
        print(text)
    return rows, med


if __name__ == "__main__":
    main()

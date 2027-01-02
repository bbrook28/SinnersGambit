"""Plan source check (#43, rules as tests plan step 6; Ben's card "Try it on 3 plans (Recommended)"; a trial: if it flags
nothing real over the next 3 Sinners' Gambit plans, drop it).

Reads a plan's numbered steps and fails on any step that is not backed by Ben's own words: each step needs a "Source:"
followed by Ben's words in quotes (the system-plan skill's "Ben's own words with the date", for example
`Source: Ben, 2026-12-20: "<his words>"`; every quote after "Source:" in the step counts), each found word for word
inside one of Ben's quotes, or the words "Claude's idea" (which the system-plan skill sends to a card). Other quotes in a step (test output, file text)
are not read as sources. Whitespace and curly quotes are evened out before comparing; nothing else is.
Ben's quotes (his card "Quoted decisions only (Recommended)"): the text inside quotation marks in docs/spec/*.md and in
HANDOFF.md's "## Ben's decisions" section, nothing else (Claude's notes and the session log never count). So a quote
there must be Ben's words or card answer; quoting anything else in those places lets it back a step.
Known limit: a short card answer (such as "Commit (Recommended)") backs any step that cites it; judging whether the
quote fits the step stays with plan-critic and Ben.

python tools/plan_sources.py <plan.md> [--section "<heading text>"]
  --section: only the plan under the first heading containing that text (for a file holding several plans, such as
  docs/RECEIPTS.md). Steps are the numbered lines ("1.", "4b.") under a heading that contains "Steps", up to the next
  heading; a step's indented lines belong to it. A --section ends at the next heading of its level or higher, or at the
  next dated receipts entry ("## 2026-...").
Exit 0: every step sourced. Exit 1: steps flagged, each listed. Exit 2: no steps found (a check that reads nothing fails).
"""
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def norm(s):
    s = s.replace("\u201c", '"').replace("\u201d", '"').replace("\u2018", "'").replace("\u2019", "'")
    return re.sub(r"\s+", " ", s).strip()


def _quoted(text):
    return [norm(q) for q in re.findall(r'"([^"]+)"', norm(text))]


def sources():
    out = []
    for p in sorted(glob.glob(os.path.join(ROOT, "docs", "spec", "*.md"))):
        out += _quoted(open(p, encoding="utf-8").read())
    hp = os.path.join(ROOT, "HANDOFF.md")
    if os.path.exists(hp):
        h = open(hp, encoding="utf-8").read()
        m = re.search(r"^## Ben's decisions.*?$(.*?)(?=^## |\Z)", h, re.M | re.S)
        if m:
            out += _quoted(m.group(1))
    return out


def steps(text, section):
    lines = text.splitlines()
    if section:
        start = next((i for i, l in enumerate(lines) if l.startswith("#") and section in l), None)
        if start is None:
            return None
        level = len(lines[start]) - len(lines[start].lstrip("#"))
        end = next((j for j in range(start + 1, len(lines)) if lines[j].startswith("#")
                    and (len(lines[j]) - len(lines[j].lstrip("#")) <= level or re.match(r"^##? \d{4}-\d{2}-\d{2}", lines[j]))),
                   len(lines))
        lines = lines[start + 1:end]
    out, in_steps, cur = [], False, None
    for l in lines:
        if l.startswith("#"):
            in_steps = "Steps" in l
            cur = None
            continue
        if not in_steps:
            continue
        m = re.match(r"^(\d+[a-z]?)\.\s+(.*)", l)
        if m:
            cur = [m.group(1), m.group(2)]
            out.append(cur)
        elif cur is not None and l.startswith((" ", "\t")):
            cur[1] += " " + l.strip()
        elif l.strip() == "":
            continue
        else:
            cur = None
    return out


def check(step_text, src):
    t = norm(step_text)
    if "Claude's idea" in t:
        return "claude", []
    at = t.find("Source:")
    quotes = re.findall(r'"([^"]+)"', t[at:]) if at >= 0 else []
    if not quotes:
        return "no source", []
    missing = [q for q in quotes if not any(norm(q) in b for b in src)]
    return ("sourced" if not missing else "not found"), missing


def main(argv):
    if not argv or argv[0].startswith("-"):
        print(__doc__)
        return 2
    section = argv[argv.index("--section") + 1] if "--section" in argv else None
    found = steps(open(argv[0], encoding="utf-8").read(), section)
    if not found:
        print("plan_sources: FAIL no steps found in %s%s" % (argv[0], " under '%s'" % section if section else ""))
        return 2
    src = sources()
    if not src:
        print("plan_sources: FAIL none of Ben's quotes found (docs/spec/*.md, HANDOFF.md's decisions)")
        return 2
    flagged = 0
    for num, text in found:
        verdict, missing = check(text, src)
        if verdict in ("sourced", "claude"):
            print("OK   step %s: %s" % (num, verdict))
        else:
            flagged += 1
            extra = "; quotes not found word for word: %s" % missing if missing else ""
            print("FLAG step %s: %s%s :: %s" % (num, verdict, extra, norm(text)[:110]))
    print("plan_sources: %d of %d step(s) flagged" % (flagged, len(found)))
    return 1 if flagged else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

"""Stage 13b: sums tools/cpu_clips.gd clip=match's turn_times.txt (one CPU turn a row: turn_count seat kind seconds
buy= purgatory=). Seconds per CPU turn by kind, average, longest; a person's wait between two of their turns (the CPU
turns between them, summed). python scratch/stage13b/turn_times.py <turn_times.txt>"""
import sys
rows = []
head = ""
for line in open(sys.argv[1], encoding="utf-8"):
    if line.startswith("#"):
        head = line.strip(); continue
    f = line.split()
    if len(f) < 6: continue
    rows.append(dict(tc=int(f[0]), seat=int(f[1]), kind=f[2], s=float(f[3]), buy=f[4].lower() == "buy=true", purg=f[5].lower() == "purgatory=true"))
print(head)
def line(name, sel):
    xs = [r["s"] for r in sel]
    if not xs:
        print(f"| {name} | 0 | - | - |"); return
    print(f"| {name} | {len(xs)} | {sum(xs)/len(xs):.2f} | {max(xs):.2f} |")
print("| CPU turn kind | turns | average s | longest s |\n|---|---|---|---|")
line("plain (no ability, no buy, not in Purgatory)", [r for r in rows if r["kind"] == "plain" and not r["buy"] and not r["purg"]])
line("plain, any", [r for r in rows if r["kind"] == "plain"])
line("ability on a CPU", [r for r in rows if r["kind"] == "ability"])
line("attack on the person", [r for r in rows if r["kind"] == "attack_person"])
line("with a buy", [r for r in rows if r["buy"]])
line("in Purgatory (or falling)", [r for r in rows if r["purg"]])
line("every CPU turn", rows)
# the person's waits: runs of CPU turns with consecutive turn counts
waits, cur, last = [], [], None
for r in rows:
    if last is not None and r["tc"] != last + 1:
        waits.append(cur); cur = []
    cur.append(r["s"]); last = r["tc"]
if cur: waits.append(cur)
w = [sum(x) for x in waits]
print(f"\nThe person's wait between two of their turns ({len(w)} waits, the CPU turns between summed): average {sum(w)/len(w):.2f} s, longest {max(w):.2f} s, shortest {min(w):.2f} s")

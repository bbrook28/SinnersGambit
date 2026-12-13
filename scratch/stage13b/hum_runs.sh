#!/bin/bash
# Stage 13b, fourth session: the human-only cap (Ben, 2026-12-13). First the byte checks: cap=1 with no human seat must
# equal cap=0 (13a's 19 runs against after3/), and cpucap=1 (the everyone cap) must equal s13b_4p_full_s1_1.txt. Then
# human=rand cap=1: piles (4,000 matches, full and lean) and the four lineups runs (out=s13b_hum_4p_<pass>_s<seed>).
cd /c/Projects/SinnersGambit
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=scratch/stage13b/hum; mkdir -p $D; : > $D/exits.txt
run() { local name=$1; shift; local t0=$(date +%s)
  "$G" --headless --path . --script res://sim/table_sim.gd -- "$@" out=$name > $D/$name.out 2>&1
  echo "$name exit $? $(( $(date +%s) - t0 ))s" >> $D/exits.txt; }
run s13b_cpucap_4p_full_s1 matches=8040 seed=1 seats=4 pass=full lineups=1 cap=1 cpucap=1 &
run s13b_hum_piles matches=4000 seed=1 seats=4 pass=full,lean piles=1 cap=1 human=rand &
for sd in 1 2; do for ps in full lean; do run s13b_hum_4p_${ps}_s$sd matches=8040 seed=$sd seats=4 pass=$ps lineups=1 cap=1 human=rand & done; done
CAP=1 bash scratch/stage13b/simcheck_cap0.sh scratch/stage13b/cap1b
n=0; for f in scratch/stage13a/after3/*.txt; do b=$(basename $f); [ "$b" = exits.txt ] && continue
  cmp -s $f scratch/stage13b/cap1b/$b && n=$((n+1)) || echo "cap1 nohuman DIFF $b" >> $D/exits.txt; done
echo "cap1 no human identical to cap0 (after3): $n" >> $D/exits.txt
wait
cmp build/sim_step1/s13b_cpucap_4p_full_s1_1.txt build/sim_step1/s13b_4p_full_s1_1.txt && echo "cpucap identical" >> $D/exits.txt || echo "cpucap DIFF" >> $D/exits.txt
echo DONE >> $D/exits.txt

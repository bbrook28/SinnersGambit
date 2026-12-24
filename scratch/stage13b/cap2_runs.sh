#!/bin/bash
# Stage 13b, third session: the sim's cap as a number. First cap=0 (13a's 19 runs, must match after3/ byte for byte),
# then cap=1 (one full lineups run, must match s13b_4p_full_s1_1.txt) beside the cap=2 runs (piles and the 4 lineups).
cd /c/Projects/SinnersGambit
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=scratch/stage13b/cap2; mkdir -p $D; : > $D/exits.txt
bash scratch/stage13b/simcheck_cap0.sh scratch/stage13b/cap0b
n=0; for f in scratch/stage13a/after3/*.txt; do b=$(basename $f); [ "$b" = exits.txt ] && continue
  cmp -s $f scratch/stage13b/cap0b/$b && n=$((n+1)) || echo "cap0 DIFF $b" >> $D/exits.txt; done
echo "cap0 identical: $n" >> $D/exits.txt
run() { local name=$1; shift; local t0=$(date +%s)
  "$G" --headless --path . --script res://sim/table_sim.gd -- "$@" out=$name > $D/$name.out 2>&1
  echo "$name exit $? $(( $(date +%s) - t0 ))s" >> $D/exits.txt; }
run s13b_cap1chk_4p_full_s1 matches=8040 seed=1 seats=4 pass=full lineups=1 cap=1 &
run s13b_cap2_piles matches=4000 seed=1 seats=4 pass=full,lean piles=1 cap=2 &
for sd in 1 2; do for ps in full lean; do run s13b_cap2_4p_${ps}_s$sd matches=8040 seed=$sd seats=4 pass=$ps lineups=1 cap=2 & done; done
wait
cmp build/sim_step1/s13b_cap1chk_4p_full_s1_1.txt build/sim_step1/s13b_4p_full_s1_1.txt && echo "cap1 identical" >> $D/exits.txt || echo "cap1 DIFF" >> $D/exits.txt
echo DONE >> $D/exits.txt

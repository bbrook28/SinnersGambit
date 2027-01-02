#!/bin/bash
# Stage 13b: the after numbers with the CPUs' attack cap on (the default): 13a's pile-on count and 12a's 4-seat fairness.
cd /c/Projects/SinnersGambit
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=scratch/stage13b/after; mkdir -p $D; : > $D/exits.txt
run() { local name=$1; shift; local t0=$(date +%s)
  "$G" --headless --path . --script res://sim/table_sim.gd -- "$@" out=$name > $D/$name.out 2>&1
  echo "$name exit $? $(( $(date +%s) - t0 ))s" >> $D/exits.txt; }
run s13b_piles matches=4000 seed=1 seats=4 pass=full,lean piles=1 &
for sd in 1 2; do for ps in full lean; do run s13b_4p_${ps}_s$sd matches=8040 seed=$sd seats=4 pass=$ps lineups=1 & done; done
wait; echo DONE >> $D/exits.txt

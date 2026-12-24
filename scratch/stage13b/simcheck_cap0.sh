#!/bin/bash
# Stage 13b: 13a's check runs with cap=0 (the CPUs' attack cap off): their reports must be byte for byte 13a's after3/
# bash scratch/stage13a/simcheck.sh <dir>   -> <dir>/<name>.txt (the report file) and <dir>/<name>.out (stdout)
# CAP=1 bash ... runs them with cap=1 instead (fourth session: with no human seat it must equal cap=0).
# 12a's check: seed 3, 1,500 matches, 2, 3 and 4 players, full and lean. Added: lineups, hero, diag and option rows
# that run the sim's non-default bot paths (they must not change either).
cd /c/Projects/SinnersGambit
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D=$1; mkdir -p $D
job() { local name=$1; shift
  "$G" --headless --path . --script res://sim/table_sim.gd -- "$@" cap=${CAP:-0} out=s13b_$name > $D/$name.out 2>&1
  echo "$name exit $?" >> $D/exits.txt
  cp build/sim_step1/s13b_${name}_3.txt $D/$name.txt 2>/dev/null; }
: > $D/exits.txt
for n in 2 3 4; do for ps in full lean; do job ${n}p_$ps matches=1500 seed=3 seats=$n pass=$ps & done; done
job plain matches=1500 seed=3 seats=2,3,4 pass=plain &
job diag matches=1500 seed=3 seats=4 pass=full,lean diag=1 &
job lineups3 matches=60 seed=3 seats=3 pass=full,lean lineups=1 &
job hero matches=1500 seed=3 seats=2,4 pass=lean hero=full &
wait
job attall matches=1500 seed=3 seats=4 pass=full,lean attack=all &
job fixnone matches=1500 seed=3 seats=3,4 pass=full fixsets=none,whisper,hubris,buy &
job deals matches=1500 seed=3 seats=4 pass=full deals=honest,opportunist,mixed &
job styles matches=1500 seed=3 seats=2,4 pass=full style=spark_own,hubris_always,logs envy=glance_rest,glance_plus &
job capall matches=1500 seed=3 seats=4 pass=lean capall=1 &
job arows matches=1500 seed=3 seats=4 pass=full arows=B,C,D &
job misc matches=1500 seed=3 seats=2,4 pass=full tchoice=bot,cheap hubris=half,scale late=strike_round,spark2 r27=0 &
job modes matches=1500 seed=3 seats=4 pass=full modes=S,C lock=1 &
job o11 matches=1500 seed=3 seats=2,4 pass=full o11=base,whisper_nofall,w2_rest,w2_behind,glance_cost20,feast_supply deal=grow10,lend2late &
wait
echo DONE >> $D/exits.txt

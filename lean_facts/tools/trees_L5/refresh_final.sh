#!/bin/bash
# Refresh the final file after new tree classes were delivered (agent L5): the three commands of
# lean_final\LEAN_README.md, with the open classes chosen as the coordinator fixed them on 26 November:
# (5,13,14,22) and (7,15,16,19) stay in the list of open classes until their class module is delivered.
# usage: bash refresh_final.sh         Appends one line to D:\square_packing\l5_facts\refresh.log.
TC=/d/square_packing/l5_facts/TreeClass
open=""
[ -f $TC/C_5_13_14_22.olean ] || open="$open --open \"5 13 14 22\""
[ -f $TC/C_7_15_16_19.olean ] || open="$open --open \"7 15 16 19\""
[ -z "$open" ] && open="--no-open"
cd /d/square_packing/lean_final || exit 1
t0=$(date +%s)
bash tools/sync_l0_index.sh > /d/square_packing/lean_L5d/prod/refresh_index.out 2>&1
irc=$?
g=$(eval python tools/gen_s26.py $open 2>&1 | tail -1)
bash tools/mk_ext.sh Final/S26.lean > /d/square_packing/lean_L5d/prod/refresh_s26.out 2>&1
rc=$?
counts=$(grep -o "^([0-9]*, [0-9]*, [0-9]*, [0-9]*)" /d/square_packing/lean_L5d/prod/refresh_s26.out | tail -1)
line="$(date '+%d %b %H:%M:%S') index_rc=$irc s26_rc=$rc seconds=$(( $(date +%s) - t0 )) options='$open' (exclusion facts, tree classes done, treeRemaining, open) = $counts | $g"
echo "$line" | tee -a /d/square_packing/l5_facts/refresh.log
exit $rc

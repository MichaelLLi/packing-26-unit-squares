#!/bin/bash
# Copy for the repository (11 December 2026): the machine paths of the original are replaced by placeholders.
#   <LEAN_PROJECT>     the final Lean project on the checking PC, whose sources are lean/ of this repository
#   <L0_FACTS>         the folder of the 13,704 compiled exclusion facts (top-level folder Classes_master)
#   <L3_PROJECT>       the Lean project of the exclusion facts (agent L3), whose index sources are lean/L0Index/
#   <COORDINATOR_DIR>  the folder that received final_index.out and final_s26.out
# Nothing else is changed. tools/sync_l0_index.sh is in this folder (sync_l0_index.sh), with the same
# replacement; tools/mk_ext.sh and tools/gen_s26.py are in lean/tools/.
# Coordinator, 27 November 2026: wait until agent L3's copy of the facts and its index are complete on this PC,
# then build the final Lean file with no hypothesis (the three commands of <LEAN_PROJECT>/LEAN_README.md, with --complete).
# Output: final_index.out and final_s26.out in this folder; a summary on standard output.
C=<COORDINATOR_DIR>
F=<L0_FACTS>
n=0
# Condition since 09:16: all 13,704 compiled facts are on this PC, L3's index sources list 138 chunks, and no other
# Lean process is running (L3's own index and cover test map all 84 GB of facts; two such runs at once could exceed
# the commit limit of this PC).
S=<L3_PROJECT>/Sq26Lean/Facts
until [ "$(ls $F/Classes_master | grep -c '\.olean$')" = "13704" ] && [ "$(grep -c '^import' $S/L0ex.lean)" = "138" ] \
      && ! tasklist 2>/dev/null | grep -q -i '^lean\.exe'; do
  n=$((n+1)); [ $n -gt 180 ] && { echo "waited 30 minutes"; tasklist 2>/dev/null | grep -i '^lean'; exit 2; }
  sleep 10
done
date '+facts and index sources complete, no other Lean process, at %d %b %H:%M:%S'
tail -1 $F/index.log | cut -c1-300
cd <LEAN_PROJECT> || exit 1
t0=$(date +%s)
bash tools/sync_l0_index.sh > $C/final_index.out 2>&1; irc=$?
echo "index_rc=$irc"; head -1 $C/final_index.out | cut -c1-200; tail -1 $C/final_index.out | cut -c1-200
[ $irc = 0 ] || exit 3
python tools/gen_s26.py --complete 2>&1 | tail -2
bash tools/mk_ext.sh Final/S26.lean > $C/final_s26.out 2>&1; rc=$?
echo "s26_rc=$rc seconds=$(( $(date +%s) - t0 ))"
tail -3 $C/final_s26.out | cut -c1-300
date '+final build ended at %d %b %H:%M:%S'
exit $rc

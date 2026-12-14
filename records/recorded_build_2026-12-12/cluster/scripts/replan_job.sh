#!/bin/bash
# write the plan again after the fix of make_plan.py (a tree in pieces whose stored assembly bundle_tree.py rewrote
# with no bundle); the first plan is kept as plan.v1; then the class C_7_14_15_16 is put back to pending
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
L=$H/setup/replan.log
echo "START $(date -u +%FT%TZ)" >> $L
[ -e $H/plan.v1 ] || cp -a $H/plan $H/plan.v1
python3 $S/make_plan.py $R/repo $H/plan >> $L 2>&1 || { echo FAILED >> $L; exit 1; }
for f in $(ls $H/plan); do cmp -s $H/plan/$f $H/plan.v1/$f && echo "SAME $f" || echo "CHANGED $f"; done >> $L
python3 $S/cbq.py requeue tgen:C_7_14_15_16 "attempt 1: module C_7_14_15_16_g0_p3 differed from the stored source because bundle_tree.py had not been run on this tree (its stored assembly was written by bundle_tree.py with no bundle); make_plan.py and cb_tgen.py now run it with KEEP = all pieces" >> $L 2>&1
echo "END $(date -u +%FT%TZ)" >> $L

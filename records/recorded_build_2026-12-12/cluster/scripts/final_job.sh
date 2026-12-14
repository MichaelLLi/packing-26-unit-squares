#!/bin/bash
# the index of the exclusion facts (L0Index.L0ex) and Final/S26.lean, compiled on the build host with every
# compiled module in place
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
cd $R || exit 3
echo "FINAL_JOB start $(date -u +%FT%TZ) job $LSB_JOBID"
ls $R/facts/Classes_master | grep -c "\.olean$"; ls $R/tfacts/TreeFacts | grep -c "\.olean$"; ls $R/tfacts/TreeClass | grep -c "\.olean$"; ls $R/final/L0Index | grep -c "\.olean$"
st=$(python3 -c "import sqlite3; print(sqlite3.connect('$R/state/q.db').execute(\"select state from tasks where id='idx:L0ex'\").fetchone()[0])")
if [ "$st" != "ok" ]; then python3 $S/cbw.py --single idx:L0ex || { echo "FINAL_JOB index failed"; exit 1; }; fi
python3 $S/cbw.py --single final:s26
rc=$?
echo "FINAL_JOB end $(date -u +%FT%TZ) rc $rc"
exit $rc

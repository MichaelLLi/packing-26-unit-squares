#!/bin/bash
# the last two steps of setup.sh (plan was written; the task database), run again after a fix of cbq.py
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
L=$H/setup
echo "STEP db (second run, after the fix of cbq.py) $(date -u +%FT%TZ)" | tee -a $L/steps.txt
mv $L/db.out $L/db.out.run$(date +%s)
n=$(python3 -c "import sqlite3; print(sqlite3.connect('$R/state/q.db').execute('select count(*) from tasks').fetchone()[0])" 2>&1)
echo "existing database tasks: $n" | tee -a $L/steps.txt
[ "$n" = "0" ] && mv $R/state/q.db $R/state/q.db.empty_from_failed_init.$(date +%s)
python3 $S/cbq.py init > $L/db.out 2>&1 || { echo "SETUP_FAILED db $(date -u +%FT%TZ)" | tee -a $L/steps.txt; exit 1; }
python3 $S/cbq.py summary >> $L/db.out 2>&1
( cd $R/repo && echo "commit_date $(git log -1 --format=%ci)" >> $L/clone.txt && git status --porcelain > $L/status_porcelain_after_setup.txt )
df -B1G /tmp | tail -1 >> $L/steps.txt
du -sh $R >> $L/steps.txt
echo "STEP SETUP_OK $(date -u +%FT%TZ)" | tee -a $L/steps.txt

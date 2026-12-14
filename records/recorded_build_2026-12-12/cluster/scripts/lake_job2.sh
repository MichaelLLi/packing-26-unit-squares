#!/bin/bash
# second attempt of the Lake build after the fix of cb_lake.sh (git), recorded as a manual retry
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
cd $R || exit 3
python3 $S/cbq.py requeue lake:final "attempt 1 failed in 0.3 s: the node's git 1.8.3 cannot run Lake's git commands; cb_lake.sh now puts git 2.38.1 first on PATH" || exit 4
exec python3 $S/cbw.py --single lake:final

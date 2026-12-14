#!/bin/bash
# the Lake build of the clone's lean/ project (Mathlib from the cache of the pinned manifest) for the index and
# the final file
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
cd $R || exit 3
exec python3 $S/cbw.py --single lake:final

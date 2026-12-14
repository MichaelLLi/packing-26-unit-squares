#!/bin/bash
# one worker of the clean build (one LSF slot on the build host)
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
cd $R || exit 3
exec python3 $S/cbw.py "$@"

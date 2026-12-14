#!/bin/bash
# set the phase of the task database to main (run on the build host) and record the free space of the node's disk
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
{ echo "phase main at $(date -u +%FT%TZ)"; df -B1G /tmp | tail -1; free -g | head -2; nproc; } | tee -a $H/private/host_at_main.txt
python3 $S/cbq.py phase main
python3 $S/cbq.py summary | head -3

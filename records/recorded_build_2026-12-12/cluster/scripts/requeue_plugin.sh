#!/bin/bash
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
grep -q "^END" $H/setup/plugins_fix.log || { echo "plugins_fix not finished"; exit 1; }
ls -la $R/l3facts/.lake/build/lib/libl3facts_SqClass.so $R/l5tree/.lake/build/lib/libl5tree_SqClassTree.so || exit 1
python3 $S/requeue_plugin.py | tee -a $H/setup/requeue_plugin.log

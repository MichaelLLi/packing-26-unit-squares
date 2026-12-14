#!/bin/bash
# build the shared libraries of the top checker libraries, which `lake build <lib>` did not build in setup.sh
# (libl3facts_SqClass.so, libl5tree_SqClassTree.so); the facet :shared builds them.  Records the digests before and after.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
L=$H/setup/plugins_fix.log
export PATH=$T/bin:$PATH LEAN_CC=$CENV/bin/x86_64-conda-linux-gnu-gcc LIBRARY_PATH=$T/lib LEAN_NUM_THREADS=4
echo "START $(date -u +%FT%TZ)" >> $L
for P in l3facts l5tree; do
  cd $R/$P
  echo "== $P before" >> $L; sha256sum .lake/build/lib/*.so >> $L
  find .lake/build/lib/lean -name "*.olean" | sort | xargs sha256sum > $H/setup/plugins_fix_${P}_oleans_before.sha256
  if [ $P = l3facts ]; then T3="SqCheck:shared SqCli:shared SqClass:shared"; else T3="SqCheck:shared SqTreeCli:shared SqClassTree:shared"; fi
  ( time lake build $T3 ) >> $L 2>&1; echo "rc $? $P" >> $L
  echo "== $P after" >> $L; sha256sum .lake/build/lib/*.so >> $L
  find .lake/build/lib/lean -name "*.olean" | sort | xargs sha256sum > $H/setup/plugins_fix_${P}_oleans_after.sha256
  cmp -s $H/setup/plugins_fix_${P}_oleans_before.sha256 $H/setup/plugins_fix_${P}_oleans_after.sha256 && echo "OLEANS_UNCHANGED $P" >> $L || echo "OLEANS_CHANGED $P" >> $L
done
echo "END $(date -u +%FT%TZ)" >> $L

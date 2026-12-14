#!/bin/bash
# setup.sh -- stage 0 of the clean build, on the build host: clone, records of sources and tools, engines,
# plugin builds of the checker, plan and task database.  Every command's output goes to $H/setup/.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
source $HOME/sq26cb/run/env.sh
set -u
L=$H/setup; mkdir -p $L $H/private
step() { echo "STEP $1 $(date -u +%FT%TZ)" | tee -a $L/steps.txt; }
fail() { echo "SETUP_FAILED $1 $(date -u +%FT%TZ)" | tee -a $L/steps.txt; exit 1; }
[ "$(hostname -s)" = "$CB_HOST" ] || fail "wrong host $(hostname -s)"
[ -e $R ] && fail "run folder exists"
step host
{ echo "host $(hostname -s)"; nproc; lscpu | grep -i "model name\|^CPU(s)\|Socket\|Thread"; free -g | head -2; df -h /tmp | tail -1; uname -r; date -u; echo "job $LSB_JOBID"; } > $H/private/host_at_start.txt 2>&1
free=$(df -B1G --output=avail /tmp | tail -1 | tr -d ' ')
echo "tmp_free_GB $free" >> $L/steps.txt
[ "$free" -gt 1500 ] || fail "tmp free $free GB"
mkdir -m 700 $R || fail mkdir
mkdir -p $R/bin $R/state $R/locks $R/out $R/tmp $R/exc $R/trees/gen/cfg $R/facts $R/tfacts $R/final
step clone
( cd $R && git clone -q https://github.com/MichaelLLi/packing-26-unit-squares repo ) > $L/clone.log 2>&1 || fail clone
cd $R/repo
git checkout -q h1-trees-2026-12-11 >> $L/clone.log 2>&1 || fail checkout
{ echo "url https://github.com/MichaelLLi/packing-26-unit-squares"; echo "tag h1-trees-2026-12-11 object $(git rev-parse h1-trees-2026-12-11)";
  echo "HEAD $(git rev-parse HEAD)"; echo "commit_date $(git log -1 --format=%cI)"; echo "porcelain_lines $(git status --porcelain | wc -l)";
  echo "git $(git --version)"; echo "time $(date -u +%FT%TZ)"; } > $L/clone.txt
git status --porcelain > $L/status_porcelain_after_checkout.txt
[ "$(git rev-parse HEAD)" = "249c2d997b7611b0a71c18b5749911c8e713a864" ] || fail "HEAD differs"
[ -s $L/status_porcelain_after_checkout.txt ] && fail "status not empty"
step sources
python3 $S/cb_record.py $L/sources.json > $L/sources.out 2>&1 || fail sources
step toolchain
{ $T/bin/lean --version; $T/bin/lake --version; sha256sum $T/bin/lean $T/bin/lake $T/lib/lean/libleanshared.so $T/bin/leanc 2>/dev/null;
  echo "lean-toolchain of clone: $(cat $R/repo/lean/lean-toolchain)"; } > $L/toolchain.txt 2>&1
CXX=$CENV/bin/x86_64-conda-linux-gnu-g++
{ $CXX --version | head -1; echo "CXX $CXX"; ls -la $CENV/lib/libgmp.so* | head -3; } > $L/compiler.txt 2>&1
step engines
cd $R/repo
b() { echo "+ $*" >> $L/engines.log; "$@" >> $L/engines.log 2>&1 || fail "build $*"; }
b $CXX -O2 -std=c++17 -o $R/bin/engine_v1 exclusion/engine_v1.cpp
b $CXX -O2 -std=c++17 -o $R/bin/engine_c5v1 exclusion_L0/c5/engine_c5v1.cpp
b $CXX -O2 -std=c++17 -o $R/bin/engine_c5v3 exclusion_L0/c5/engine_c5v3.cpp
b $CXX -O2 -std=c++17 -I$CENV/include -o $R/bin/e1check2 independent_check/e1check2.cpp -L$CENV/lib -Wl,-rpath,$CENV/lib -lgmp
b $CXX -O2 -std=c++17 -o endgame/engine_f1 endgame/engine_f1.cpp
b $CXX -O2 -std=c++17 -o trees_f2/engine_f1 endgame/engine_f1.cpp
sha256sum $R/bin/* endgame/engine_f1 trees_f2/engine_f1 | sed "s#$R/##" > $L/binaries.sha256
git status --porcelain > $L/status_porcelain_after_engines.txt
step gen_folders
python3 -c "import sys; sys.path.insert(0, '$R/repo/scripts'); import reproduce_exact_value as RX; print(RX.setup_gen('$R/exc', '$R/bin'))" > $L/gen_folders.log 2>&1 || fail setup_gen
cp $R/repo/independent_check/gen_f1.py $R/trees/gen/ && cp $R/bin/e1check2 $R/trees/gen/ && cp $R/repo/independent_check/cfg/n26master_56214_10000.txt $R/trees/gen/cfg/ || fail treegen
sha256sum $R/exc/gen/* $R/trees/gen/gen_f1.py $R/trees/gen/e1check2 $R/trees/gen/cfg/* | sed "s#$R/##" >> $L/gen_folders.log
step plugins
export PATH=$T/bin:$PATH LEAN_CC=$CENV/bin/x86_64-conda-linux-gnu-gcc LIBRARY_PATH=$T/lib LEAN_NUM_THREADS=4
for P in l3facts l5tree; do
  D=$R/$P; mkdir -p $D/SqCheck
  cp $R/repo/lean/SqCheck/*.lean $D/SqCheck/ && cp $R/repo/lean/SqCheck.lean $R/repo/lean/lean-toolchain $D/ || fail "copy $P"
  if [ $P = l3facts ]; then cp $R/repo/lean/SqCli.lean $R/repo/lean/SqClass.lean $D/; LIBS="SqCli SqClass"; else cp $R/repo/lean/SqTreeCli.lean $R/repo/lean/SqClassTree.lean $D/; LIBS="SqTreeCli SqClassTree"; fi
  cp $S/lakefile_$P.toml $D/lakefile.toml
  ( cd $D && time lake build SqCheck $LIBS ) > $L/build_$P.log 2>&1 || fail "lake build $P"
  ( cd $D && ls -la .lake/build/lib/*.so && sha256sum .lake/build/lib/*.so && find .lake/build/lib/lean -name "*.olean" | sort | xargs sha256sum ) > $L/build_$P.sha256 2>&1
  ( cd $D && for f in $(find . -maxdepth 2 -name "*.lean" | sort); do cmp -s $f $R/repo/lean/$f || echo "DIFFERENT $f"; done ) >> $L/build_$P.log
done
# the checker modules common to both builds: are their .olean files byte for byte equal?
( cd $R/l3facts/.lake/build/lib/lean && for f in $(find . -name "*.olean" | sort); do
    if [ -e $R/l5tree/.lake/build/lib/lean/$f ]; then cmp -s $f $R/l5tree/.lake/build/lib/lean/$f && echo "EQUAL $f" || echo "DIFFERENT $f"; fi; done ) > $L/plugin_olean_compare.txt
step plan
python3 $S/make_plan.py $R/repo $H/plan > $L/plan.out 2>&1 || fail plan
for f in tree_plan.json tree_classes.json pilot_exc.json pilot_tree.json h1_assets.json pilot_exc_strata.json; do cmp -s $H/plan/$f $H/plan_local/$f && echo "SAME_AS_LOCAL $f" || echo "DIFFERS_FROM_LOCAL $f"; done >> $L/plan.out
step db
python3 $S/cbq.py init > $L/db.out 2>&1 || fail db
python3 $S/cbq.py summary >> $L/db.out 2>&1
df -B1G /tmp | tail -1 >> $L/steps.txt
du -sh $R >> $L/steps.txt
step SETUP_OK

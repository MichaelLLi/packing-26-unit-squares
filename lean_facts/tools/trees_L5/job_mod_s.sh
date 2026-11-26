#!/bin/bash
# Split variant (agent L5), step 2: one module per array task; job_mod.sh with the folder stage/CLASS_s.
# usage: bsub ... -J "l5mod[1-N]" bash job_mod.sh TASKFILE        TASKFILE lines: IDX CLASS MODULE
# Compiles $PROD/stage/CLASS/src/TreeFacts/MODULE.lean (one native_decide, the checker loaded as native code) to
# $PROD/stage/CLASS/out/TreeFacts/MODULE.olean.  Result line: $PROD/stage/CLASS/res/MODULE.result; record line
# for the table of facts: $PROD/stage/CLASS/res/MODULE.rec.  A module whose result says status=OK is skipped.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l5_tree_pc2
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
L=$P/.lake/build/lib
PROD=$HOME/sq26/l5_prod
PLUG="--plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so"
line=$(awk -v i=$LSB_JOBINDEX '$1==i{print; exit}' $1)
if [ -z "$line" ]; then echo "no task $LSB_JOBINDEX"; exit 0; fi
set -- $line; CLS=$2; b=$3
W=$PROD/stage/${CLS}_s; R=$W/res/$b.result
mkdir -p $W/out/TreeFacts $W/res $W/log
if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "skip $b: done"; exit 0; fi
host=$(hostname); JOB="$LSB_JOBID[$LSB_JOBINDEX]"
SRCD=$(cd $P && sha256sum SqCheck/Core.lean SqCheck/Ref.lean SqCheck/Fast.lean SqCheck/Boards.lean SqCheck/Tree.lean SqCheck/LeafCore.lean SqCheck/TreeCheck.lean SqCheck/TreeFast.lean SqCheck/ClassTrees.lean SqCheck/TreeShare.lean SqCheck/TreeShareSound.lean SqCheck/ClassFacts.lean SqTreeCli.lean SqClassTree.lean | awk '{printf "%s%s:%s", s, $2, substr($1,1,16); s=","}')
GEND=$(sha256sum $PROD/gen_class_facts_split.py | cut -c1-16)
echo "START $(date +%T) host=$host class=$CLS module=$b job=$JOB"
cd $W/src
LEAN_PATH=$L/lean /usr/bin/time -f "%e %U %S %M" -o $W/log/$b.time $T/bin/lean -j 1 -s 1048576 $PLUG \
  -o $W/out/TreeFacts/$b.olean.tmp -i $W/out/TreeFacts/$b.ilean TreeFacts/$b.lean > $W/log/$b.leanout 2>&1 < /dev/null
rc=$?
read secs us sy kb < $W/log/$b.time
cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
[ -s $W/log/$b.leanout ] && head -c 3000 $W/log/$b.leanout
if [ $rc -eq 0 ] && [ -s $W/out/TreeFacts/$b.olean.tmp ] && ! grep -q "error\|sorry" $W/log/$b.leanout; then
  mv -f $W/out/TreeFacts/$b.olean.tmp $W/out/TreeFacts/$b.olean
  osha=$(sha256sum $W/out/TreeFacts/$b.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeFacts/$b.olean)
  certs=$(awk -v m=$b '$1=="TREE" && $2==m {printf "%s%s,%s=%s:%s", s, substr($4,3), substr($5,3), $12, $11; s=";"} $1=="EXCL" && $2==m {printf "excl=%s:%s", $5, $4}' $W/gen.out)
  kind=group; case $b in *_x[0-9]*) kind=exclusion;; esac
  printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeFacts.$b" "$kind" "$certs" "$osha" "$obytes" "$JOB" "$host" "$secs" "$cpu" "$kb" "$SRCD" "$GEND" > $W/res/$b.rec
  echo "MOD $CLS $b status=OK secs=$secs cpu=$cpu kb=$kb olean_bytes=$obytes olean_sha256=$osha job=$JOB host=$host $(date +%T)" | tee "$R"
  exit 0
else
  rm -f $W/out/TreeFacts/$b.olean.tmp
  echo "MOD $CLS $b status=FACT_FAILED rc=$rc secs=$secs cpu=$cpu kb=$kb job=$JOB host=$host $(date +%T)" | tee "$R"
  exit 1
fi

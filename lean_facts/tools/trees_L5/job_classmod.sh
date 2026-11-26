#!/bin/bash
# Staged production, step 3 (agent L5): the class module of a class with several groups, and its delivery.
# usage: bsub ... bash job_classmod.sh CLASS
# Requires status=OK for every module of $PROD/stage/CLASS/modules.txt.  Compiles TreeClass/CLASS.lean against
# the group and exclusion modules (one native_decide for the shape test), copies the .olean files to $PROD/out
# (class module last), writes $PROD/results/CLASS.result and $PROD/out/records/CLASS.tsv, and keeps the sources
# and texts in $PROD/keep/CLASS.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l5_tree_pc2
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
L=$P/.lake/build/lib
PROD=$HOME/sq26/l5_prod
PLUG="--plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so"
CLS=$1
W=$PROD/stage/$CLS; R=$PROD/results/$CLS.result; O=$PROD/out
mkdir -p $PROD/results $O/TreeFacts $O/TreeClass $O/src/TreeFacts $O/src/TreeClass $O/manifest $O/records $PROD/keep $W/out/TreeClass
if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "skip $CLS: done"; exit 0; fi
host=$(hostname); JOB="$LSB_JOBID"
echo "START $(date +%T) host=$host class=$CLS job=$JOB"
nmod=$(wc -l < $W/modules.txt); nok=0; facts=""; fsecs=0; fcpu=0; fkb=0; bad=""
while read -r b; do
  r=$W/res/$b.result
  if [ -s "$r" ] && grep -q "status=OK " "$r" && [ -s $W/out/TreeFacts/$b.olean ]; then
    nok=$((nok+1))
    s=$(sed 's/.* secs=\([0-9.]*\) .*/\1/' $r); c=$(sed 's/.* cpu=\([0-9]*\) .*/\1/' $r); k=$(sed 's/.* kb=\([0-9]*\) .*/\1/' $r); h=$(sed 's/.* olean_sha256=\([0-9a-f]*\) .*/\1/' $r)
    fsecs=$(python3 -c "print(round($fsecs+$s))" < /dev/null); fcpu=$((fcpu+c)); [ "$k" -gt "$fkb" ] && fkb=$k
    facts="$facts $b:$h"
  else
    bad="$bad $b"
  fi
done < $W/modules.txt
hsum=$(tail -1 $W/hash.out); ntree=$(grep -c "^TREE\|^EXCL" $W/gen.out)
if [ $nok -ne $nmod ]; then
  echo "RESULT $CLS status=MODULES_INCOMPLETE fmt=2 groups=$nmod modules_ok=$nok missing=$(echo $bad | tr ' ' ',') host=$host" | tee "$R"; exit 1
fi
SRCD=$(cd $P && sha256sum SqCheck/Core.lean SqCheck/Ref.lean SqCheck/Fast.lean SqCheck/Boards.lean SqCheck/Tree.lean SqCheck/LeafCore.lean SqCheck/TreeCheck.lean SqCheck/TreeFast.lean SqCheck/ClassTrees.lean SqCheck/TreeShare.lean SqCheck/TreeShareSound.lean SqCheck/ClassFacts.lean SqTreeCli.lean SqClassTree.lean | awk '{printf "%s%s:%s", s, $2, substr($1,1,16); s=","}')
GEND=$(sha256sum $PROD/gen_class_facts.py | cut -c1-16)
cd $W/src
LEAN_PATH=$L/lean:$W/out /usr/bin/time -f "%e %U %S %M" -o $W/log/class.time $T/bin/lean -j 1 -s 1048576 $PLUG \
  -o $W/out/TreeClass/$CLS.olean -i $W/out/TreeClass/$CLS.ilean TreeClass/$CLS.lean > $W/log/class.leanout 2>&1 < /dev/null
rc=$?
read csecs us sy kb < $W/log/class.time
cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
[ "$kb" -gt "$fkb" ] 2>/dev/null && fkb=$kb
[ -s $W/log/class.leanout ] && head -c 3000 $W/log/class.leanout
if [ $rc -eq 0 ] && [ -s $W/out/TreeClass/$CLS.olean ] && ! grep -q "error\|sorry" $W/log/class.leanout; then
  csha=$(sha256sum $W/out/TreeClass/$CLS.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeClass/$CLS.olean)
  echo "CLASSMOD $CLS ok secs=$csecs cpu=$cpu kb=$kb olean_sha256=$csha $(date +%T)"
  cat $W/res/*.rec > $W/records.tsv
  printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeClass.$CLS" "class" "all modules of the class" "$csha" "$obytes" "$JOB" "$host" "$csecs" "$cpu" "$kb" "$SRCD" "$GEND" >> $W/records.tsv
  cp $W/out/TreeFacts/*.olean $W/out/TreeFacts/*.ilean $O/TreeFacts/
  cp $W/src/TreeFacts/*.lean $O/src/TreeFacts/
  cp $W/src/TreeClass/$CLS.lean $O/src/TreeClass/
  cp $W/gen.out $O/manifest/$CLS.txt
  cp $W/records.tsv $O/records/$CLS.tsv
  cp $W/out/TreeClass/$CLS.ilean $O/TreeClass/
  cp $W/out/TreeClass/$CLS.olean $O/TreeClass/$CLS.olean.tmp && mv -f $O/TreeClass/$CLS.olean.tmp $O/TreeClass/$CLS.olean
  rm -rf $PROD/keep/$CLS; mv $W/src $PROD/keep/$CLS; cp $PROD/desc/$CLS.desc $PROD/keep/$CLS/class.desc
  echo "RESULT $CLS status=OK fmt=2 name=staged groups=$nmod trees=$ntree common_cuts=$(awk '$1=="GROUP"{printf "%s%s", s, $NF; s=","}' $W/gen.out) $hsum regen_s=0 fact_s=$fsecs class_s=$csecs wall_s=$((fsecs+${csecs%.*})) cpu_s=$((fcpu+cpu)) kb=$fkb oleans=$(echo $facts | tr ' ' ',') class_olean=$csha job=$JOB host=$host" | tee "$R"
  exit 0
else
  echo "RESULT $CLS status=CLASS_FAILED fmt=2 groups=$nmod trees=$ntree $hsum class_s=$csecs kb=$kb rc=$rc job=$JOB host=$host" | tee "$R"
  exit 1
fi

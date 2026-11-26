#!/bin/bash
# Split variant of a class with several groups (agent L5), step 3: wait, then the class module and delivery.
# usage: bsub ... bash job_classmod_s.sh CLASS
# The job waits (it checks once a minute) until one of two things happens.
#   (a) $PROD/results/CLASS.result says status=OK: the joint variant was delivered first.  The job stops the
#       split walks that still run (its own array, by id) and ends.
#   (b) Every module of the split variant has its .olean: a _p module from the split array, any other module
#       from the split array or from the joint variant (stage/CLASS), whose module and texts are byte for byte
#       the same (checked by job_gen_s.sh).  Then the job compiles TreeClass/CLASS.lean of the split variant
#       against the modules (one native_decide for the shape test); if that succeeds and the joint variant is
#       still not delivered, it stops the class-module job and the replaced modules of the joint variant (by id)
#       and delivers exactly as job_classmod.sh does.
# A split module whose result is not OK ends the job with a message; the joint variant is not touched then.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l5_tree_pc2
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
L=$P/.lake/build/lib
PROD=$HOME/sq26/l5_prod
PLUG="--plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so"
CLS=$1
J=$PROD/stage/$CLS; W=$PROD/stage/${CLS}_s; R=$PROD/results/$CLS.result; O=$PROD/out
mkdir -p $PROD/results $O/TreeFacts $O/TreeClass $O/src/TreeFacts $O/src/TreeClass $O/manifest $O/records $PROD/keep $W/out/TreeClass $W/out/TreeFacts $W/res $W/log
host=$(hostname); JOB="$LSB_JOBID"
said=$(sed 's/.*array=\([0-9]*\).*/\1/' $W/submitted.txt 2>/dev/null)
echo "START $(date +%T) host=$host class=$CLS job=$JOB split_array=$said"
nmod=$(wc -l < $W/modules.txt)
t0=$(date +%s)
while true; do
  if [ -s "$R" ] && grep -q "status=OK " "$R"; then
    echo "$(date +%T) the joint variant was delivered first; stopping the split walks"
    [ -n "$said" ] && bkill $said 2>&1 | tail -1
    echo "SPLIT $CLS outcome=JOINT_FIRST" | tee $W/outcome.txt; exit 0
  fi
  if grep -l "status=FACT_FAILED" $W/res/*.result 2>/dev/null | head -1 | grep -q .; then
    echo "SPLIT $CLS outcome=SPLIT_MODULE_FAILED $(grep -l 'status=FACT_FAILED' $W/res/*.result | head -3 | tr '\n' ' ')" | tee $W/outcome.txt; exit 1
  fi
  nok=0
  while read -r b; do
    if [ -s $W/res/$b.result ] && grep -q "status=OK " $W/res/$b.result && [ -s $W/out/TreeFacts/$b.olean ]; then
      nok=$((nok+1))
    elif ! echo $b | grep -q "_p[0-9]*$" && [ -s $J/res/$b.result ] && grep -q "status=OK " $J/res/$b.result && [ -s $J/out/TreeFacts/$b.olean ]; then
      cp $J/out/TreeFacts/$b.olean $W/out/TreeFacts/$b.olean.tmp && mv -f $W/out/TreeFacts/$b.olean.tmp $W/out/TreeFacts/$b.olean
      cp $J/out/TreeFacts/$b.ilean $W/out/TreeFacts/ 2>/dev/null
      cp $J/res/$b.rec $W/res/$b.rec; cp $J/res/$b.result $W/res/$b.result
      if [ "$(sha256sum $W/out/TreeFacts/$b.olean | cut -d' ' -f1)" = "$(sed 's/.* olean_sha256=\([0-9a-f]*\) .*/\1/' $W/res/$b.result)" ]; then nok=$((nok+1)); else rm -f $W/res/$b.result $W/out/TreeFacts/$b.olean; fi
    fi
  done < $W/modules.txt
  [ $nok -eq $nmod ] && break
  if [ $(( $(date +%s) - t0 )) -gt 250000 ]; then echo "SPLIT $CLS outcome=WAIT_EXPIRED modules_ok=$nok of $nmod" | tee $W/outcome.txt; exit 1; fi
  sleep 60
done
echo "$(date +%T) all $nmod modules of the split variant are compiled"
# every module is there: a task of the split array that still runs is a second run of a module already compiled
[ -n "$said" ] && bkill $said 2>&1 | tail -1
sleep 20
if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "SPLIT $CLS outcome=JOINT_FIRST" | tee $W/outcome.txt; exit 0; fi
facts=""; fsecs=0; fcpu=0; fkb=0
while read -r b; do
  r=$W/res/$b.result
  s=$(sed 's/.* secs=\([0-9.]*\) .*/\1/' $r); c=$(sed 's/.* cpu=\([0-9]*\) .*/\1/' $r); k=$(sed 's/.* kb=\([0-9]*\) .*/\1/' $r); h=$(sed 's/.* olean_sha256=\([0-9a-f]*\) .*/\1/' $r)
  fsecs=$(python3 -c "print(round($fsecs+$s))" < /dev/null); fcpu=$((fcpu+c)); [ "$k" -gt "$fkb" ] && fkb=$k
  facts="$facts $b:$h"
done < $W/modules.txt
hsum=$(tail -1 $W/hash.out); ntree=$(grep -c "^TREE\|^EXCL" $W/gen.out)
SRCD=$(cd $P && sha256sum SqCheck/Core.lean SqCheck/Ref.lean SqCheck/Fast.lean SqCheck/Boards.lean SqCheck/Tree.lean SqCheck/LeafCore.lean SqCheck/TreeCheck.lean SqCheck/TreeFast.lean SqCheck/ClassTrees.lean SqCheck/TreeShare.lean SqCheck/TreeShareSound.lean SqCheck/ClassFacts.lean SqTreeCli.lean SqClassTree.lean | awk '{printf "%s%s:%s", s, $2, substr($1,1,16); s=","}')
GEND=$(sha256sum $PROD/gen_class_facts_split.py | cut -c1-16)
cd $W/src
LEAN_PATH=$L/lean:$W/out /usr/bin/time -f "%e %U %S %M" -o $W/log/class.time $T/bin/lean -j 1 -s 1048576 $PLUG \
  -o $W/out/TreeClass/$CLS.olean -i $W/out/TreeClass/$CLS.ilean TreeClass/$CLS.lean > $W/log/class.leanout 2>&1 < /dev/null
rc=$?
read csecs us sy kb < $W/log/class.time
cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
[ "$kb" -gt "$fkb" ] 2>/dev/null && fkb=$kb
[ -s $W/log/class.leanout ] && head -c 3000 $W/log/class.leanout
if [ $rc -eq 0 ] && [ -s $W/out/TreeClass/$CLS.olean ] && ! grep -q "error\|sorry" $W/log/class.leanout; then
  if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "SPLIT $CLS outcome=JOINT_FIRST (after the class module)" | tee $W/outcome.txt; exit 0; fi
  # The split variant is complete and its class module compiles: stop the class-module job of the joint variant
  # and the joint modules that the split replaces (own jobs, by id), then deliver.
  jcid=$(sed 's/.*classmod=\([0-9]*\).*/\1/' $J/submitted.txt 2>/dev/null)
  [ -n "$jcid" ] && bkill $jcid 2>&1 | tail -1
  while read -r m aid idx; do bkill "$aid[$idx]" 2>&1 | tail -1; done < $W/replaced.txt
  csha=$(sha256sum $W/out/TreeClass/$CLS.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeClass/$CLS.olean)
  echo "CLASSMOD $CLS ok secs=$csecs cpu=$cpu kb=$kb olean_sha256=$csha $(date +%T)"
  : > $W/records.tsv
  while read -r b; do cat $W/res/$b.rec >> $W/records.tsv; done < $W/modules.txt
  printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeClass.$CLS" "class" "all modules of the class (split variant)" "$csha" "$obytes" "$JOB" "$host" "$csecs" "$cpu" "$kb" "$SRCD" "$GEND" >> $W/records.tsv
  while read -r b; do cp $W/out/TreeFacts/$b.olean $O/TreeFacts/; cp $W/out/TreeFacts/$b.ilean $O/TreeFacts/ 2>/dev/null; cp $W/src/TreeFacts/$b.lean $O/src/TreeFacts/; done < $W/modules.txt
  cp $W/src/TreeClass/$CLS.lean $O/src/TreeClass/
  cp $W/gen.out $O/manifest/$CLS.txt
  cp $W/records.tsv $O/records/$CLS.tsv
  cp $W/out/TreeClass/$CLS.ilean $O/TreeClass/
  cp $W/out/TreeClass/$CLS.olean $O/TreeClass/$CLS.olean.tmp && mv -f $O/TreeClass/$CLS.olean.tmp $O/TreeClass/$CLS.olean
  echo "RESULT $CLS status=OK fmt=2 name=staged_split groups=$nmod trees=$ntree common_cuts=$(awk '$1=="GROUP"{printf "%s%s", s, $NF; s=","}' $W/gen.out) $hsum regen_s=0 fact_s=$fsecs class_s=$csecs wall_s=$((fsecs+${csecs%.*})) cpu_s=$((fcpu+cpu)) kb=$fkb oleans=$(echo $facts | tr ' ' ',') class_olean=$csha job=$JOB host=$host" | tee "$R"
  rm -rf $PROD/keep/$CLS; mkdir -p $PROD/keep/$CLS; cp -r $W/src/TreeFacts $W/src/TreeClass $PROD/keep/$CLS/; ln -s $W/src/split $PROD/keep/$CLS/split; cp $PROD/desc/$CLS.desc $PROD/keep/$CLS/class.desc
  # the joint array has nothing left to contribute: stop what still runs of it (own job, by id)
  jaid=$(sed 's/.*array=\([0-9]*\).*/\1/' $J/submitted.txt 2>/dev/null)
  [ -n "$jaid" ] && bkill $jaid 2>&1 | tail -1
  echo "SPLIT $CLS outcome=SPLIT_FIRST" | tee $W/outcome.txt
  exit 0
else
  echo "SPLIT $CLS outcome=CLASS_MODULE_FAILED rc=$rc secs=$csecs kb=$kb" | tee $W/outcome.txt
  exit 1
fi

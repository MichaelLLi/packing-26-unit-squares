#!/bin/bash
# Split variant of a class with several groups (agent L5), step 1: the modules.
# usage: bsub ... bash job_gen_s.sh CLASS [N]        (N = trees per module of a split group, default 1)
# The joint variant of the class is in $PROD/stage/CLASS (written by job_gen.sh with L1's generator).  This job
# writes $PROD/stage/CLASS_s with gen_class_facts_split.py and GEN_SPLIT=N: every group of more than N trees
# becomes modules <group>_p<i> of N trees.  It then checks that
#   - both variants hold the same trees (corner, group, SHA-256, file name) and the hashes equal the recorded ones;
#   - every module of the split variant that is not a _p module is byte for byte the module of the joint
#     variant, with its texts, so that its compiled .olean can serve both variants.
# Result: $PROD/stage/CLASS_s/gen.result (one line), modules.txt (all modules), new_modules.txt (the _p modules),
# replaced.txt (lines: joint module, joint array id, array index) for the joint modules that the split replaces.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
CLS=$1; N=${2:-1}
PROD=$HOME/sq26/l5_prod
J=$PROD/stage/$CLS; W=$PROD/stage/${CLS}_s; D=$PROD/desc/$CLS.desc
rm -rf $W; mkdir -p $W/out/TreeFacts $W/out/TreeClass $W/res $W/log
echo "START $(date +%T) host=$(hostname) class=$CLS split=$N job=$LSB_JOBID"
if [ ! -s $J/gen.out ] || [ ! -d $J/src ]; then echo "GEN $CLS status=NO_JOINT_VARIANT" | tee $W/gen.result; exit 1; fi
GEN_SPLIT=$N python3 $PROD/gen_class_facts_split.py $D $W/src > $W/gen.out 2>&1 < /dev/null
if [ $? -ne 0 ] || [ ! -s $W/src/TreeClass/$CLS.lean ]; then tail -5 $W/gen.out; echo "GEN $CLS status=MODULES_FAILED" | tee $W/gen.result; exit 1; fi
python3 $PROD/check_hashes2.py $W/gen.out $PROD/cert_hashes.tsv > $W/hash.out 2>&1 < /dev/null
hrc=$?; hsum=$(tail -1 $W/hash.out)
if [ $hrc -ne 0 ]; then cat $W/hash.out; echo "GEN $CLS status=SHA_MISMATCH $hsum" | tee $W/gen.result; exit 1; fi
grep "^TREE" $J/gen.out | awk '{print $4, $5, $11, $12}' | sort > $W/trees_joint.txt
grep "^TREE" $W/gen.out | awk '{print $4, $5, $11, $12}' | sort > $W/trees_split.txt
grep "^EXCL" $J/gen.out | awk '{print $4, $5}' | sort >> $W/trees_joint.txt
grep "^EXCL" $W/gen.out | awk '{print $4, $5}' | sort >> $W/trees_split.txt
if ! cmp -s $W/trees_joint.txt $W/trees_split.txt; then echo "GEN $CLS status=TREES_DIFFER"; diff $W/trees_joint.txt $W/trees_split.txt | head -5; echo "GEN $CLS status=TREES_DIFFER" > $W/gen.result; exit 1; fi
ls $W/src/TreeFacts | sed 's/\.lean$//' > $W/modules.txt
: > $W/new_modules.txt; same=0; bad=0
while read -r m; do
  if echo $m | grep -q "_p[0-9]*$"; then echo $m >> $W/new_modules.txt; continue; fi
  ok=1
  cmp -s $W/src/TreeFacts/$m.lean $J/src/TreeFacts/$m.lean || ok=0
  for f in $W/src/split/${m}_* $W/src/split/$m.cert; do
    [ -e $f ] || continue
    cmp -s $f $J/src/split/$(basename $f) || ok=0
  done
  n1=$(ls $W/src/split/${m}_* $W/src/split/$m.cert 2>/dev/null | wc -l); n2=$(ls $J/src/split/${m}_* $J/src/split/$m.cert 2>/dev/null | wc -l)
  [ $n1 -eq $n2 ] || ok=0
  if [ $ok -eq 1 ]; then same=$((same+1)); else bad=$((bad+1)); echo "DIFFERENT $m"; fi
done < $W/modules.txt
if [ $bad -gt 0 ]; then echo "GEN $CLS status=SHARED_MODULES_DIFFER different=$bad" | tee $W/gen.result; exit 1; fi
jaid=$(sed 's/.*array=\([0-9]*\).*/\1/' $J/submitted.txt)
: > $W/replaced.txt
while read -r idx c m; do
  grep -qx "$m" $W/modules.txt || echo "$m $jaid $idx" >> $W/replaced.txt
done < $J/mod_tasks.txt
grep "^GROUP" $W/gen.out | grep "_p[0-9]* " | cut -c1-100
echo "GEN $CLS status=OK split=$N modules=$(wc -l < $W/modules.txt) new=$(wc -l < $W/new_modules.txt) shared_identical=$same replaced=$(awk '{printf "%s%s", s, $1; s=","}' $W/replaced.txt) trees=$(grep -c "^TREE\|^EXCL" $W/gen.out) $hsum generator=$(sha256sum $PROD/gen_class_facts_split.py | cut -c1-16)" | tee $W/gen.result

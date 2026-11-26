#!/bin/bash
# Production of tree facts by shared walks (agent L5).  One array task = one class whose statement trees are
# regenerated inside the task (a class with one pattern and no restriction lines: eight trees, one group).
# usage: bsub ... -J "l5cls[1-N]%30" bash job_class.sh TASKFILE HASHFILE
# TASKFILE lines: IDX UNIT CLASS GOFF RUNDIR F1DIR SPEC <arguments of gen_f1.py>; the task with array index
# LSB_JOBINDEX handles the lines whose first field equals the index.  Steps:
#   1. regenerate the trees with f1's engine through e1's gen_f1.py;
#   2. write the class description (mk_desc.py) and the modules (gen_class_facts.py of agent L1: group modules
#      TreeFacts/C_a_b_c_d_g<j>.lean, class module TreeClass/C_a_b_c_d.lean);
#   3. compare the SHA-256 of every regenerated certificate with e2's table (HASHFILE); a difference stops the class;
#   4. compile every group module (one native_decide each, the checker loaded as native code);
#   5. compile the class module against them (one native_decide for the shape test).
# Results: $PROD/results/<CLASS>.result (one line); $PROD/out/TreeFacts/<module>.olean,
# $PROD/out/TreeClass/<CLASS>.olean (written last), $PROD/out/src/... (the .lean sources), $PROD/out/manifest/<CLASS>.txt.
# A class whose result says status=OK is skipped.  On failure the work folder $PROD/work/<CLASS> is kept.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l5_tree_pc2
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
L=$P/.lake/build/lib
PROD=$HOME/sq26/l5_prod
PLUG="--plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so"
TASKS=$1; HASHES=$2
host=$(hostname)
first=$(awk -v i=$LSB_JOBINDEX '$1==i{print; exit}' $TASKS)
if [ -z "$first" ]; then echo "no task $LSB_JOBINDEX"; exit 0; fi
set -- $first; CLS=$3; SPEC=$7
NAME=$(basename $SPEC .json)
W=$PROD/work/$CLS; R=$PROD/results/$CLS.result; O=$PROD/out
mkdir -p $PROD/results $O/TreeFacts $O/TreeClass $O/src/TreeFacts $O/src/TreeClass $O/manifest
if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "skip $CLS: done"; exit 0; fi
rm -rf $W; mkdir -p $W/certs $W/chk $W/out/TreeFacts $W/out/TreeClass
echo "START $(date +%T) host=$host class=$CLS name=$NAME job=$LSB_JOBID[$LSB_JOBINDEX]"
t0=$(date +%s)
awk -v i=$LSB_JOBINDEX '$1==i' $TASKS > $W/tasks.txt
while read -r IDX U2 C2 G2 RUNDIR F1DIR SPEC2 REST; do
  RUNDIR=$(eval echo $RUNDIR)
  ( cd $RUNDIR && python3 gen_f1.py $F1DIR $SPEC2 $W/rec.jsonl $REST --chk $W/chk --work $W/certs --keep ) >> $W/regen.out 2>&1 < /dev/null
  echo "REGEN $REST rc=$? $(date +%T)"
done < $W/tasks.txt
t1=$(date +%s)
ntree=$(wc -l < $W/tasks.txt); ncert=$(ls $W/certs/*.cert 2>/dev/null | wc -l)
if [ "$ncert" -ne "$ntree" ]; then
  echo "RESULT $CLS status=GEN_FAILED name=$NAME certs=$ncert trees=$ntree host=$host" | tee "$R"; exit 1
fi
python3 $PROD/mk_desc.py $SPEC $W/certs $W/desc.txt > $W/desc.out 2>&1 < /dev/null
python3 $PROD/gen_class_facts.py $W/desc.txt $W/src > $W/gen.out 2>&1 < /dev/null
if [ $? -ne 0 ] || [ ! -s $W/src/TreeClass/$CLS.lean ]; then
  cat $W/desc.out $W/gen.out
  echo "RESULT $CLS status=MODULES_FAILED name=$NAME host=$host" | tee "$R"; exit 1
fi
grep "^GROUP\|^CLASS\|^EXCL" $W/gen.out
python3 $PROD/check_hashes.py $W/gen.out $HASHES > $W/hash.out 2>&1 < /dev/null
hrc=$?; hsum=$(tail -1 $W/hash.out)
if [ $hrc -ne 0 ]; then
  cat $W/hash.out
  echo "RESULT $CLS status=SHA_MISMATCH name=$NAME $hsum host=$host" | tee "$R"; exit 1
fi
# Record lines, one per fact, for the table D:\square_packing\l5_facts\fact_records.tsv (columns in sync_facts.py).
SRCD=$(cd $P && sha256sum SqCheck/Core.lean SqCheck/Ref.lean SqCheck/Fast.lean SqCheck/Boards.lean SqCheck/Tree.lean SqCheck/LeafCore.lean SqCheck/TreeCheck.lean SqCheck/TreeFast.lean SqCheck/ClassTrees.lean SqCheck/TreeShare.lean SqCheck/TreeShareSound.lean SqCheck/ClassFacts.lean SqTreeCli.lean SqClassTree.lean | awk '{printf "%s%s:%s", s, $2, substr($1,1,16); s=","}')
GEND=$(sha256sum $PROD/gen_class_facts.py | cut -c1-16)
JOB="$LSB_JOBID[$LSB_JOBINDEX]"
REC=$W/records.tsv; : > $REC
cd $W/src
status=OK; facts=""; fsecs=0; fcpu=0; fkb=0; nmod=0
for m in TreeFacts/*.lean; do
  b=$(basename $m .lean); nmod=$((nmod+1))
  LEAN_PATH=$L/lean /usr/bin/time -f "%e %U %S %M" -o $W/$b.time $T/bin/lean -j 1 -s 1048576 $PLUG \
    -o $W/out/TreeFacts/$b.olean -i $W/out/TreeFacts/$b.ilean $m > $W/$b.leanout 2>&1 < /dev/null
  rc=$?
  read secs us sy kb < $W/$b.time
  cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
  if [ $rc -eq 0 ] && [ -s $W/out/TreeFacts/$b.olean ] && ! grep -q "error\|sorry" $W/$b.leanout; then
    osha=$(sha256sum $W/out/TreeFacts/$b.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeFacts/$b.olean)
    echo "FACT $CLS $b ok secs=$secs cpu=$cpu kb=$kb olean_bytes=$obytes olean_sha256=$osha $(date +%T)"
    facts="$facts $b:$osha"
    certs=$(awk -v m=$b '$1=="TREE" && $2==m {printf "%s%s,%s=%s:%s", s, substr($4,3), substr($5,3), $12, $11; s=";"} $1=="EXCL" && $2==m {printf "excl=%s:%s", $5, $4}' $W/gen.out)
    kind=group; case $b in *_x[0-9]*) kind=exclusion;; esac
    printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeFacts.$b" "$kind" "$certs" "$osha" "$obytes" "$JOB" "$host" "$secs" "$cpu" "$kb" "$SRCD" "$GEND" >> $REC
  else
    status=FACT_FAILED
    echo "FACT $CLS $b FAILED rc=$rc secs=$secs kb=$kb"
  fi
  [ -s $W/$b.leanout ] && head -c 3000 $W/$b.leanout
  fsecs=$(python3 -c "print(round($fsecs+$secs))" < /dev/null); fcpu=$((fcpu+cpu)); [ "$kb" -gt "$fkb" ] 2>/dev/null && fkb=$kb
done
t2=$(date +%s)
csecs=0; csha=none
if [ "$status" = "OK" ]; then
  LEAN_PATH=$L/lean:$W/out /usr/bin/time -f "%e %U %S %M" -o $W/class.time $T/bin/lean -j 1 -s 1048576 $PLUG \
    -o $W/out/TreeClass/$CLS.olean -i $W/out/TreeClass/$CLS.ilean TreeClass/$CLS.lean > $W/class.leanout 2>&1 < /dev/null
  rc=$?
  read csecs us sy kb < $W/class.time
  cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
  [ "$kb" -gt "$fkb" ] 2>/dev/null && fkb=$kb
  if [ $rc -eq 0 ] && [ -s $W/out/TreeClass/$CLS.olean ] && ! grep -q "error\|sorry" $W/class.leanout; then
    csha=$(sha256sum $W/out/TreeClass/$CLS.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeClass/$CLS.olean)
    echo "CLASSMOD $CLS ok secs=$csecs cpu=$cpu kb=$kb olean_sha256=$csha $(date +%T)"
    printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeClass.$CLS" "class" "all modules of the class" "$csha" "$obytes" "$JOB" "$host" "$csecs" "$cpu" "$kb" "$SRCD" "$GEND" >> $REC
    fcpu=$((fcpu+cpu))
  else
    status=CLASS_FAILED
    echo "CLASSMOD $CLS FAILED rc=$rc secs=$csecs kb=$kb"
  fi
  [ -s $W/class.leanout ] && head -c 3000 $W/class.leanout
fi
t3=$(date +%s)
common=$(awk '$1=="GROUP"{printf "%s%s", s, $NF; s=","}' $W/gen.out)
if [ "$status" = "OK" ]; then
  mkdir -p $O/records $PROD/keep
  cp $W/out/TreeFacts/*.olean $W/out/TreeFacts/*.ilean $O/TreeFacts/
  cp $W/src/TreeFacts/*.lean $O/src/TreeFacts/
  cp $W/src/TreeClass/$CLS.lean $O/src/TreeClass/
  cp $W/gen.out $O/manifest/$CLS.txt
  cp $REC $O/records/$CLS.tsv
  cp $W/out/TreeClass/$CLS.ilean $O/TreeClass/
  cp $W/out/TreeClass/$CLS.olean $O/TreeClass/$CLS.olean.tmp && mv -f $O/TreeClass/$CLS.olean.tmp $O/TreeClass/$CLS.olean
  # the texts that the modules include stay on the Grid, so that every fact can be compiled again
  rm -rf $PROD/keep/$CLS; mv $W/src $PROD/keep/$CLS; cp $W/tasks.txt $PROD/keep/$CLS/regen_tasks.txt
fi
echo "RESULT $CLS status=$status fmt=2 name=$NAME groups=$nmod trees=$ntree common_cuts=$common $hsum regen_s=$((t1-t0)) fact_s=$fsecs class_s=$csecs wall_s=$((t3-t0)) cpu_s=$fcpu kb=$fkb oleans=$(echo $facts | tr ' ' ',') class_olean=$csha job=$JOB host=$host" | tee "$R"
if [ "$status" = "OK" ]; then cd $PROD; rm -rf $W; exit 0; else exit 1; fi

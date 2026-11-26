#!/bin/bash
# Pieces variant of a class (agent L5), step 1: cut long single trees into pieces.
# usage: bsub ... bash job_gen_t.sh CLASS MAXSTEPS MODULE ...
# The split variant of the class ($PROD/stage/CLASS_s, written by job_gen_s.sh) has one module per tree.  For
# each MODULE named here (a module with ONE tree), split_tree.py writes a data module MODULE_d, piece modules
# MODULE_q<k> and an assembly module MODULE with the interface of the old one; the certificate is not changed.
# All other modules and the class module are copied from the split variant and are byte for byte the same.
# The data modules (texts only, no native_decide) are compiled here.
# Result: $PROD/stage/CLASS_t/gen.result (one line), modules.txt, asm_modules.txt, data_modules.txt,
# piece_tasks.txt (lines: IDX CLASS MODULE).
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l5_tree_pc3
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
L=$P/.lake/build/lib
PROD=$HOME/sq26/l5_prod
CLS=$1; MAX=$2; shift 2
S=$PROD/stage/${CLS}_s; W=$PROD/stage/${CLS}_t
rm -rf $W; mkdir -p $W/src/TreeFacts $W/src/TreeClass $W/src/split $W/out/TreeFacts $W/out/TreeClass $W/res $W/log
host=$(hostname); JOB="$LSB_JOBID"
echo "START $(date +%T) host=$host class=$CLS max=$MAX modules=$* job=$JOB"
if ! grep -q "status=OK " $S/gen.result 2>/dev/null || [ ! -d $S/src ]; then echo "GENT $CLS status=NO_SPLIT_VARIANT" | tee $W/gen.result; exit 1; fi
cp $S/src/TreeFacts/*.lean $W/src/TreeFacts/
cp $S/src/TreeClass/$CLS.lean $W/src/TreeClass/
cp $S/gen.out $W/gen.out; cp $S/hash.out $W/hash.out
: > $W/asm_modules.txt; : > $W/piece_tasks.txt; : > $W/data_modules.txt
SRCD=$(cd $P && sha256sum SqCheck/Core.lean SqCheck/Ref.lean SqCheck/Fast.lean SqCheck/Boards.lean SqCheck/Tree.lean SqCheck/LeafCore.lean SqCheck/TreeCheck.lean SqCheck/TreeFast.lean SqCheck/ClassTrees.lean SqCheck/TreeShare.lean SqCheck/TreeShareSound.lean SqCheck/ClassFacts.lean SqCheck/TreeSplit.lean SqCheck/TreeSplitSound.lean SqTreeCli.lean SqClassTree.lean | awk '{printf "%s%s:%s", s, $2, substr($1,1,16); s=","}')
GEND=$(sha256sum $PROD/split_tree.py | cut -c1-16)
n=0
for m in "$@"; do
  if [ ! -s $S/src/TreeFacts/$m.lean ]; then echo "GENT $CLS status=NO_MODULE module=$m" | tee $W/gen.result; exit 1; fi
  python3 $PROD/split_tree.py $S/src $m $W/src $MAX > $W/split_$m.out 2>&1 < /dev/null
  rc=$?; cat $W/split_$m.out | tail -3
  if [ $rc -ne 0 ]; then echo "GENT $CLS status=SPLIT_FAILED module=$m" | tee $W/gen.result; exit 1; fi
  echo $m >> $W/asm_modules.txt; echo ${m}_d >> $W/data_modules.txt
  k=0
  while [ -s $W/src/TreeFacts/${m}_q$k.lean ]; do n=$((n+1)); echo "$n $CLS ${m}_q$k" >> $W/piece_tasks.txt; k=$((k+1)); done
done
cd $W/src
for d in $(cat $W/data_modules.txt); do
  LEAN_PATH=$L/lean /usr/bin/time -f "%e %U %S %M" -o $W/log/$d.time $T/bin/lean -j 1 -s 1048576 \
    -o $W/out/TreeFacts/$d.olean -i $W/out/TreeFacts/$d.ilean TreeFacts/$d.lean > $W/log/$d.leanout 2>&1 < /dev/null
  rc=$?
  read secs us sy kb < $W/log/$d.time
  cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
  [ -s $W/log/$d.leanout ] && head -c 2000 $W/log/$d.leanout
  if [ $rc -eq 0 ] && [ -s $W/out/TreeFacts/$d.olean ] && ! grep -q "error\|sorry" $W/log/$d.leanout; then
    osha=$(sha256sum $W/out/TreeFacts/$d.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeFacts/$d.olean)
    printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeFacts.$d" "data" "texts and cut tree of ${d%_d} (no fact)" "$osha" "$obytes" "$JOB" "$host" "$secs" "$cpu" "$kb" "$SRCD" "$GEND" > $W/res/$d.rec
    echo "MOD $CLS $d status=OK secs=$secs cpu=$cpu kb=$kb olean_bytes=$obytes olean_sha256=$osha job=$JOB host=$host $(date +%T)" | tee $W/res/$d.result
  else
    echo "GENT $CLS status=DATA_FAILED module=$d rc=$rc" | tee $W/gen.result; exit 1
  fi
done
ls $W/src/TreeFacts | sed 's/\.lean$//' > $W/modules.txt
echo "GENT $CLS status=OK max=$MAX trees_in_pieces=$(wc -l < $W/asm_modules.txt) pieces=$n modules=$(wc -l < $W/modules.txt) $(cat $W/split_*.out | grep "^SPLIT" | awk '{printf "%s:%s,%s ", $2, $5, $6}')" | tee $W/gen.result

#!/bin/bash
# Pieces variant of a class (agent L5), step 3: wait, assemble, class module, delivery.
# usage: bsub ... bash job_classmod_t.sh CLASS
# The job checks once a minute.
#   (a) $PROD/results/CLASS.result says status=OK: another variant of the class was delivered first.  The job
#       stops the piece walks that still run (its own array, by id) and ends.
#   (b) For a tree in pieces (asm_modules.txt): when all its piece modules are compiled, the assembly module
#       TreeFacts/MODULE.lean is compiled (no native_decide: `t0` by Sq26.Tree.treeSplit_imp).
#   (c) A module that this variant shares with the split variant (stage/CLASS_s) or the joint variant
#       (stage/CLASS) is taken from there when its source text is byte for byte the same and it is compiled.
#   (d) When every module of modules.txt is there: the class module is compiled (one native_decide for the shape
#       test); if no other variant was delivered meanwhile, the jobs of the other variants are stopped by id and
#       the class is delivered exactly as job_classmod.sh does.
# A piece module whose result is not OK ends the job with a message; the other variants are not touched then.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l5_tree_pc4      # pc3 plus SqCheck/TreeSplitMany.lean (bundles of pieces)
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
L=$P/.lake/build/lib
PROD=$HOME/sq26/l5_prod
PLUG="--plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so"
CLS=$1
J=$PROD/stage/$CLS; S=$PROD/stage/${CLS}_s; W=$PROD/stage/${CLS}_t; R=$PROD/results/$CLS.result; O=$PROD/out
mkdir -p $PROD/results $O/TreeFacts $O/TreeClass $O/src/TreeFacts $O/src/TreeClass $O/manifest $O/records $PROD/keep $W/out/TreeClass $W/out/TreeFacts $W/res $W/log
host=$(hostname); JOB="$LSB_JOBID"
taid=$(sed 's/.*array=\([0-9]*\).*/\1/' $W/submitted.txt 2>/dev/null)
echo "START $(date +%T) host=$host class=$CLS job=$JOB piece_array=$taid"
SRCD=$(cd $P && sha256sum SqCheck/Core.lean SqCheck/Ref.lean SqCheck/Fast.lean SqCheck/Boards.lean SqCheck/Tree.lean SqCheck/LeafCore.lean SqCheck/TreeCheck.lean SqCheck/TreeFast.lean SqCheck/ClassTrees.lean SqCheck/TreeShare.lean SqCheck/TreeShareSound.lean SqCheck/ClassFacts.lean SqCheck/TreeSplit.lean SqCheck/TreeSplitSound.lean SqCheck/TreeSplitMany.lean SqTreeCli.lean SqClassTree.lean | awk '{printf "%s%s:%s", s, $2, substr($1,1,16); s=","}')
GEND=$(sha256sum $PROD/split_tree.py | cut -c1-16)
nmod=$(wc -l < $W/modules.txt)
t0=$(date +%s)
okres() { [ -s $1/res/$2.result ] && grep -q "status=OK " $1/res/$2.result && [ -s $1/out/TreeFacts/$2.olean ]; }
while true; do
  if [ -s "$R" ] && grep -q "status=OK " "$R"; then
    echo "$(date +%T) another variant was delivered first; stopping the piece walks"
    [ -n "$taid" ] && bkill $taid 2>&1 | tail -1
    echo "PIECES $CLS outcome=OTHER_VARIANT_FIRST" | tee $W/outcome.txt; exit 0
  fi
  failed=""
  while read -r b; do
    if [ -s $W/res/$b.result ] && grep -q "status=FACT_FAILED" $W/res/$b.result && ! grep -q "rc=2 " $W/res/$b.result; then failed="$failed $b"; fi
  done < $W/modules.txt
  if [ -n "$failed" ]; then echo "PIECES $CLS outcome=PIECE_FAILED$failed" | tee $W/outcome.txt; exit 1; fi
  # assembly modules whose pieces are all compiled
  for m in $(cat $W/asm_modules.txt); do
    okres $W $m && continue
    all=1; k=0
    for x in $(grep "^${m}_[dqb][0-9]*$" $W/modules.txt); do okres $W $x || all=0; k=$((k+1)); done
    okres $W ${m}_d || all=0
    if [ $all -eq 1 ]; then
      ( cd $W/src && LEAN_PATH=$L/lean:$W/out /usr/bin/time -f "%e %U %S %M" -o $W/log/$m.time $T/bin/lean -j 1 -s 1048576 $PLUG \
          -o $W/out/TreeFacts/$m.olean.tmp -i $W/out/TreeFacts/$m.ilean TreeFacts/$m.lean > $W/log/$m.leanout 2>&1 < /dev/null )
      rc=$?
      read secs us sy kb < $W/log/$m.time
      cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
      [ -s $W/log/$m.leanout ] && head -c 2000 $W/log/$m.leanout
      if [ $rc -eq 0 ] && [ -s $W/out/TreeFacts/$m.olean.tmp ] && ! grep -q "error\|sorry" $W/log/$m.leanout; then
        mv -f $W/out/TreeFacts/$m.olean.tmp $W/out/TreeFacts/$m.olean
        osha=$(sha256sum $W/out/TreeFacts/$m.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeFacts/$m.olean)
        certs=$(awk -v m=$m '$1=="TREE" && $2==m {printf "%s,%s=%s:%s", substr($4,3), substr($5,3), $12, $11}' $W/gen.out)
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeFacts.$m" "assembly of $((k-1)) piece and bundle facts" "$certs" "$osha" "$obytes" "$JOB" "$host" "$secs" "$cpu" "$kb" "$SRCD" "$GEND" > $W/res/$m.rec
        echo "MOD $CLS $m status=OK secs=$secs cpu=$cpu kb=$kb olean_bytes=$obytes olean_sha256=$osha job=$JOB host=$host assembly_of=$((k-1)) $(date +%T)" | tee $W/res/$m.result
      else
        rm -f $W/out/TreeFacts/$m.olean.tmp
        echo "PIECES $CLS outcome=ASSEMBLY_FAILED module=$m rc=$rc" | tee $W/outcome.txt; exit 1
      fi
    fi
  done
  nok=0
  while read -r b; do
    if okres $W $b; then nok=$((nok+1)); continue; fi
    grep -qx "$b" $W/asm_modules.txt && continue
    [ -s $W/src/TreeFacts/$b.lean ] || continue
    for X in $S $J; do
      if okres $X $b && [ -s $X/src/TreeFacts/$b.lean ] && cmp -s $W/src/TreeFacts/$b.lean $X/src/TreeFacts/$b.lean; then
        cp $X/out/TreeFacts/$b.olean $W/out/TreeFacts/$b.olean.tmp && mv -f $W/out/TreeFacts/$b.olean.tmp $W/out/TreeFacts/$b.olean
        cp $X/out/TreeFacts/$b.ilean $W/out/TreeFacts/ 2>/dev/null
        cp $X/res/$b.rec $W/res/$b.rec; cp $X/res/$b.result $W/res/$b.result
        if [ "$(sha256sum $W/out/TreeFacts/$b.olean | cut -d' ' -f1)" = "$(sed 's/.* olean_sha256=\([0-9a-f]*\) .*/\1/' $W/res/$b.result)" ]; then nok=$((nok+1)); else rm -f $W/res/$b.result $W/out/TreeFacts/$b.olean; fi
        break
      fi
    done
  done < $W/modules.txt
  [ $nok -eq $nmod ] && break
  if [ $(( $(date +%s) - t0 )) -gt 250000 ]; then echo "PIECES $CLS outcome=WAIT_EXPIRED modules_ok=$nok of $nmod" | tee $W/outcome.txt; exit 1; fi
  sleep 60
done
echo "$(date +%T) all $nmod modules of the pieces variant are compiled"
[ -n "$taid" ] && bkill $taid 2>&1 | tail -1
if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "PIECES $CLS outcome=OTHER_VARIANT_FIRST" | tee $W/outcome.txt; exit 0; fi
facts=""; fsecs=0; fcpu=0; fkb=0
while read -r b; do
  r=$W/res/$b.result
  s=$(sed 's/.* secs=\([0-9.]*\) .*/\1/' $r); c=$(sed 's/.* cpu=\([0-9]*\) .*/\1/' $r); k=$(sed 's/.* kb=\([0-9]*\) .*/\1/' $r); h=$(sed 's/.* olean_sha256=\([0-9a-f]*\) .*/\1/' $r)
  fsecs=$(python3 -c "print(round($fsecs+$s))" < /dev/null); fcpu=$((fcpu+c)); [ "$k" -gt "$fkb" ] && fkb=$k
  facts="$facts $b:$h"
done < $W/modules.txt
hsum=$(tail -1 $W/hash.out); ntree=$(grep -c "^TREE\|^EXCL" $W/gen.out)
cd $W/src
LEAN_PATH=$L/lean:$W/out /usr/bin/time -f "%e %U %S %M" -o $W/log/class.time $T/bin/lean -j 1 -s 1048576 $PLUG \
  -o $W/out/TreeClass/$CLS.olean -i $W/out/TreeClass/$CLS.ilean TreeClass/$CLS.lean > $W/log/class.leanout 2>&1 < /dev/null
rc=$?
read csecs us sy kb < $W/log/class.time
cpu=$(python3 -c "print(round($us+$sy))" < /dev/null)
[ "$kb" -gt "$fkb" ] 2>/dev/null && fkb=$kb
[ -s $W/log/class.leanout ] && head -c 3000 $W/log/class.leanout
if [ $rc -eq 0 ] && [ -s $W/out/TreeClass/$CLS.olean ] && ! grep -q "error\|sorry" $W/log/class.leanout; then
  if [ -s "$R" ] && grep -q "status=OK " "$R"; then echo "PIECES $CLS outcome=OTHER_VARIANT_FIRST (after the class module)" | tee $W/outcome.txt; exit 0; fi
  # This variant is complete and its class module compiles: stop the jobs of the other two variants (own jobs,
  # by id: their class-module jobs first, then their arrays), then deliver.
  for X in $J $S; do
    cid=$(sed 's/.*classmod=\([0-9]*\).*/\1/' $X/submitted.txt 2>/dev/null); [ -n "$cid" ] && bkill $cid 2>&1 | tail -1
  done
  for X in $J $S; do
    aid=$(sed 's/.*array=\([0-9]*\).*/\1/' $X/submitted.txt 2>/dev/null); [ -n "$aid" ] && bkill $aid 2>&1 | tail -1
  done
  csha=$(sha256sum $W/out/TreeClass/$CLS.olean | cut -d' ' -f1); obytes=$(stat -c %s $W/out/TreeClass/$CLS.olean)
  echo "CLASSMOD $CLS ok secs=$csecs cpu=$cpu kb=$kb olean_sha256=$csha $(date +%T)"
  : > $W/records.tsv
  while read -r b; do cat $W/res/$b.rec >> $W/records.tsv; done < $W/modules.txt
  printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" "$CLS" "TreeClass.$CLS" "class" "all modules of the class (variant with trees in pieces)" "$csha" "$obytes" "$JOB" "$host" "$csecs" "$cpu" "$kb" "$SRCD" "$GEND" >> $W/records.tsv
  while read -r b; do cp $W/out/TreeFacts/$b.olean $O/TreeFacts/; cp $W/out/TreeFacts/$b.ilean $O/TreeFacts/ 2>/dev/null; cp $W/src/TreeFacts/$b.lean $O/src/TreeFacts/; done < $W/modules.txt
  cp $W/src/TreeClass/$CLS.lean $O/src/TreeClass/
  cp $W/gen.out $O/manifest/$CLS.txt
  cat $W/src/*.pieces.tsv > $O/manifest/$CLS.pieces.txt 2>/dev/null
  cp $W/records.tsv $O/records/$CLS.tsv
  cp $W/out/TreeClass/$CLS.ilean $O/TreeClass/
  cp $W/out/TreeClass/$CLS.olean $O/TreeClass/$CLS.olean.tmp && mv -f $O/TreeClass/$CLS.olean.tmp $O/TreeClass/$CLS.olean
  echo "RESULT $CLS status=OK fmt=2 name=staged_pieces groups=$nmod trees=$ntree common_cuts=pieces $hsum regen_s=0 fact_s=$fsecs class_s=$csecs wall_s=$((fsecs+${csecs%.*})) cpu_s=$((fcpu+cpu)) kb=$fkb oleans=$(echo $facts | tr ' ' ',') class_olean=$csha job=$JOB host=$host" | tee "$R"
  rm -rf $PROD/keep/$CLS; mkdir -p $PROD/keep/$CLS; cp -r $W/src/TreeFacts $W/src/TreeClass $PROD/keep/$CLS/; ln -s $W/src/split $PROD/keep/$CLS/split_pieces; ln -s $S/src/split $PROD/keep/$CLS/split; cp $PROD/desc/$CLS.desc $PROD/keep/$CLS/class.desc
  echo "PIECES $CLS outcome=PIECES_FIRST" | tee $W/outcome.txt
  exit 0
else
  echo "PIECES $CLS outcome=CLASS_MODULE_FAILED rc=$rc secs=$csecs kb=$kb" | tee $W/outcome.txt
  exit 1
fi

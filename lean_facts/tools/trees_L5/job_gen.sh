#!/bin/bash
# Staged production, step 1 (agent L5): the modules of one class with several groups.
# usage: bsub ... bash job_gen.sh CLASS          (CLASS = C_a_b_c_d; description in $PROD/desc/CLASS.desc)
# Checks that every certificate of the description exists, runs the shape test of the class on the headers
# alone (the compiled program sqclasstree on files cut after the line PROOF; this is a cheap test before any
# walk, the fact itself is proved later in the class module), writes the modules with gen_class_facts.py and
# compares the SHA-256 of every certificate with the table cert_hashes.tsv (e2's table and h1's records).
# Result: $PROD/stage/CLASS/gen.result (one line), $PROD/stage/CLASS/{src, modules.txt, gen.out, shape.out}.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
CLS=$1
PROD=$HOME/sq26/l5_prod
W=$PROD/stage/$CLS; D=$PROD/desc/$CLS.desc
mkdir -p $W; rm -rf $W/heads $W/src $W/gen.result; mkdir -p $W/heads
echo "START $(date +%T) host=$(hostname) class=$CLS job=$LSB_JOBID"
awk '$1=="TREE"{print $6} $1=="EXCL"{print $2}' $D | sort -u > $W/files.txt
miss=0
while read -r f; do [ -s "$f" ] || { echo "MISSING $f"; miss=$((miss+1)); }; done < $W/files.txt
if [ $miss -gt 0 ]; then echo "GEN $CLS status=FILES_MISSING missing=$miss files=$(wc -l < $W/files.txt)" | tee $W/gen.result; exit 1; fi
while read -r f; do sed '/^PROOF/q' "$f" > $W/heads/$(basename $f); done < $W/files.txt
awk -v h=$W/heads '$1=="TREE"{n=split($6,a,"/"); $6=h"/"a[n]} $1=="EXCL"{n=split($2,a,"/"); $2=h"/"a[n]} {print}' $D > $W/heads.desc
$HOME/sq26/l5_tree/.lake/build/bin/sqclasstree $W/heads.desc shape > $W/shape.out 2>&1
src=$?
grep "^SHAPE\|^TREES\|signatures\|not admitted\|MISSING\|PARSE ERROR\|PART pattern" $W/shape.out | cut -c1-600
if [ $src -ne 0 ]; then echo "GEN $CLS status=SHAPE_FAILED rc=$src" | tee $W/gen.result; exit 1; fi
t0=$(date +%s)
python3 $PROD/gen_class_facts.py $D $W/src > $W/gen.out 2>&1 < /dev/null
if [ $? -ne 0 ] || [ ! -s $W/src/TreeClass/$CLS.lean ]; then
  tail -5 $W/gen.out
  echo "GEN $CLS status=MODULES_FAILED" | tee $W/gen.result; exit 1
fi
grep "^GROUP\|^CLASS\|^EXCL" $W/gen.out
python3 $PROD/check_hashes2.py $W/gen.out $PROD/cert_hashes.tsv > $W/hash.out 2>&1 < /dev/null
hrc=$?; hsum=$(tail -1 $W/hash.out)
if [ $hrc -ne 0 ]; then
  cat $W/hash.out
  echo "GEN $CLS status=SHA_MISMATCH $hsum" | tee $W/gen.result; exit 1
fi
ls $W/src/TreeFacts | sed 's/\.lean$//' > $W/modules.txt
ntree=$(grep -c "^TREE\|^EXCL" $W/gen.out)
echo "GEN $CLS status=OK modules=$(wc -l < $W/modules.txt) trees=$ntree $hsum gen_s=$(( $(date +%s) - t0 )) split_mb=$(du -sm $W/src/split | cut -f1)" | tee $W/gen.result

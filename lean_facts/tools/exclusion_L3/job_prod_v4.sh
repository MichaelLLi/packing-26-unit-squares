#!/bin/bash
# Production of per-class facts, form (i) (agent L3).  One array task = one batch of classes.
# Usage: bsub ... bash job_prod.sh TASKFILE WORKDIR [pc]
# With the third argument `pc` the checker runs as native code: the shared libraries that Lake built
# with precompileModules in ~/sq26/l3_pc are loaded as plugins; without it the interpreter runs it.
# TASKFILE lines:  BATCH BOARD CFG LIST IDX a b c d SHA256 STEPS LEVEL (CFG and LIST are names in
# e1's folders cfg/ and lists/, or absolute paths); the task with array index
# LSB_JOBINDEX handles the lines whose first field equals the index, in file order.
# WORKDIR receives src/Classes_<BOARD>/C_a_b_c_d.lean, out/Classes_<BOARD>/*.olean.gz (gzip -1 of the .olean; its SHA-256 is taken before compression),
# results/<name>.result; certificates go to WORKDIR/certs and are deleted after a successful
# compilation.  A class whose result file says `status=OK fmt=2` is skipped, so a batch can be rerun.
# fmt=2: the fact module has the two theorems C_a_b_c_d and C_a_b_c_d_ex (gen_fact.py of 13:20).
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
export LEAN_NUM_THREADS=1
P=$HOME/sq26/l3_pilot
T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
TASKS=$1; W=$2; MODE=${3:-interp}
export LEAN_PATH=$P/.lake/build/lib/lean
PLUG=""
if [ "$MODE" = "pc" ]; then
  PC=$HOME/sq26/l3_pc/.lake/build/lib
  export LEAN_PATH=$PC/lean
  PLUG="--plugin=$PC/libl3facts_SqCheck.so --plugin=$PC/libl3facts_SqCli.so --plugin=$PC/libl3facts_SqClass.so"
fi
host=$(hostname); bad=0
mkdir -p $W/src $W/certs $W/results
while read -r BATCH BOARD CFG LIST IDX A B C D SHA STEPS LEVEL; do
  [ "$BATCH" = "$LSB_JOBINDEX" ] || continue
  name=C_${A}_${B}_${C}_${D}
  res=$W/results/$name.result
  ol=$W/out/Classes_$BOARD/$name.olean
  if [ -s "$res" ] && grep -q "status=OK fmt=2 " "$res" && [ -s "$ol.gz" ]; then continue; fi
  mkdir -p $W/out/Classes_$BOARD $W/src/Classes_$BOARD
  cert=$W/certs/class_${A}_${B}_${C}_${D}.cert
  t0=$(date +%s)
  CFGP=$HOME/sq26/e1/cfg/$CFG; [ "${CFG:0:1}" = "/" ] && CFGP=$CFG
  LISTP=$HOME/sq26/e1/lists/$LIST; [ "${LIST:0:1}" = "/" ] && LISTP=$LIST
  if [ "${LIST##*.}" = "csv" ]; then      # a manifest row (classes of agents c4 and c5); IDX is the class_id
    python3 $P/regen_manifest.py $LISTP $CFGP $IDX "$cert" > $W/results/$name.regen 2>&1 < /dev/null
  else
    python3 $P/regen.py $HOME/sq26/e1 $CFGP $LISTP $IDX "$cert" > $W/results/$name.regen 2>&1 < /dev/null
  fi
  if [ $? -ne 0 ] || [ ! -s "$cert" ]; then
    echo "RESULT $name status=GEN_FAILED board=$BOARD idx=$IDX host=$host" | tee "$res"; bad=1; continue
  fi
  t1=$(date +%s)
  sha=$(sha256sum "$cert" | cut -d' ' -f1)
  if [ "$sha" != "$SHA" ]; then
    echo "RESULT $name status=SHA_MISMATCH board=$BOARD idx=$IDX got=$sha want=$SHA host=$host" | tee "$res"; bad=1; continue
  fi
  size=$(stat -c %s "$cert"); bins=$(awk '$1=="GRID"{print $2-1; exit}' "$cert")
  python3 $P/gen_fact.py class $BOARD $A $B $C $D "$cert" $W/src >/dev/null < /dev/null
  cd $W/src
  /usr/bin/time -f "%e %M" -o $W/results/$name.time \
    $T/bin/lean -j 1 -s 1048576 $PLUG -o $ol -i $W/out/Classes_$BOARD/$name.ilean Classes_$BOARD/$name.lean \
    > $W/results/$name.leanout 2>&1 < /dev/null
  rc=$?
  read secs kb < $W/results/$name.time
  if [ $rc -eq 0 ] && [ -s "$ol" ] && [ ! -s $W/results/$name.leanout ]; then
    osha=$(sha256sum "$ol" | cut -d' ' -f1); osize=$(stat -c %s "$ol")
    echo "RESULT $name status=OK fmt=2 board=$BOARD idx=$IDX level=$LEVEL steps=$STEPS bins=$bins cert_bytes=$size gen_s=$((t1-t0)) lean_s=$secs peak_kb=$kb olean_bytes=$osize cert_sha=$sha olean_sha=$osha mode=$MODE host=$host" | tee "$res"
    gzip -1 -f "$ol"
    rm -f "$cert" $W/out/Classes_$BOARD/$name.ilean $W/results/$name.leanout $W/results/$name.time $W/results/$name.regen
  else
    echo "RESULT $name status=LEAN_FAILED rc=$rc board=$BOARD idx=$IDX level=$LEVEL steps=$STEPS bins=$bins cert_bytes=$size lean_s=$secs peak_kb=$kb cert_sha=$sha host=$host" | tee "$res"
    head -5 $W/results/$name.leanout; bad=1
  fi
done < "$TASKS"
exit $bad

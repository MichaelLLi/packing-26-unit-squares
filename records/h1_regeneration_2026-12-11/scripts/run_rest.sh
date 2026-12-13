#!/bin/bash
# Attempts 2 to 8, one at a time.  Stops at the first digest mismatch, and starts no attempt after the deadline.
R="<REGEN>"
export PYTHONPATH="<REGEN>/src/endgame" PYTHONDONTWRITEBYTECODE=1
PY="<PYTHON>"
OUTT="<REGEN>/runs/h1_tree_out.jsonl"
OUTC="<REGEN>/runs/h1_certify_out.jsonl"
WORK="<REGEN>/certs"
DEADLINE=$(date -d '2026-12-11 22:50' +%s)
cd $R/src/open_case

attempt() {   # n case stored script cluster_time out shown_command -- args...
  n=$1; case_=$2; stored=$3; script=$4; ct=$5; out=$6; shown=$7; shift 8
  if [ $(date +%s) -gt $DEADLINE ]; then echo "SKIP $n $stored: past deadline"; return 2; fi
  echo "START $n $case_ $stored $(date '+%H:%M:%S')"
  $PY $R/work/runjob.py $R/runs/job_$n.json . -- $PY "$@" > $R/runs/job_$n.log 2>&1
  echo "JOB $n rc=$? $(tail -1 $R/runs/job_$n.log | cut -c1-400)"
  python $R/work/evaluate.py "$case_" $stored $out $R/runs/job_$n.json $script "$shown" $ct > $R/runs/eval_$n.json
  python -c "import json,sys; d=json.load(open(sys.argv[1])); print('RESULT', sys.argv[2], d['stored_file'], 'digest_equal=%s bytes_identical=%s verdict=%s e1=%s engine_cpu=%s e1_cpu=%s f1_cpu=%s' % (d.get('digest_equal'), d.get('bytes_identical'), d.get('verdict'), d.get('e1check2_verdict'), d.get('engine_cpu_s'), d.get('e1check2_cpu_s'), d.get('checker_f1_cpu_s')))" $R/runs/eval_$n.json $n
  python -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if d.get('digest_equal') is True else 1)" $R/runs/eval_$n.json || { echo "STOP: digest differs at attempt $n"; exit 1; }
}

attempt 02 "(10,13,16,19)" c10_13_16_19_h1A_n6_sel0_2_pA.cert h1_tree.py 25.37 $OUTT \
  'h1_tree.py specs/c10_13_16_19_h1A_n6.json $OUT --sel 0,2 --piece pA --rbins "8 0 67;8 202 269" --maxtime 900 --work $WORK --keep' -- \
  h1_tree.py specs/c10_13_16_19_h1A_n6.json $OUTT --sel 0,2 --piece pA --rbins "8 0 67;8 202 269" --maxtime 900 --work $WORK --keep || exit
attempt 03 "(13,14,15,16)" c13_14_15_16_h1B_n6_sel0_2_pB2.cert h1_tree.py 63.08 $OUTT \
  'h1_tree.py specs/c13_14_15_16_h1B_n6.json $OUT --sel 0,2 --piece pB2 --rbins "8 68 201;17 0 67;17 202 269" --maxtime 900 --work $WORK --keep' -- \
  h1_tree.py specs/c13_14_15_16_h1B_n6.json $OUTT --sel 0,2 --piece pB2 --rbins "8 68 201;17 0 67;17 202 269" --maxtime 900 --work $WORK --keep || exit
attempt 04 "(5,13,14,22)" c5_13_14_22_h1A_n6_sel3_2_qHLH.cert h1_tree.py 61.17 $OUTT \
  'h1_tree.py specs/c5_13_14_22_h1A_n6.json $OUT --sel 3,2 --piece qHLH --rbins "22 135 269;18 0 134;17 135 269" --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c5_13_14_22_h1A_n6.json $OUTT --sel 3,2 --piece qHLH --rbins "22 135 269;18 0 134;17 135 269" --maxtime 3000 --work $WORK --keep || exit
attempt 05 "(7,10,16,19)" c7_10_16_19_h1A_n6_sel1_1.cert h1_tree.py 48.69 $OUTT \
  'h1_tree.py specs/c7_10_16_19_h1A_n6.json $OUT --sel 1,1 --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c7_10_16_19_h1A_n6.json $OUTT --sel 1,1 --maxtime 3000 --work $WORK --keep || exit
attempt 06 "(7,15,16,19)" c7_15_16_19_h1A_n6_sel1_1.cert h1_tree.py 134.43 $OUTT \
  'h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUT --sel 1,1 --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUTT --sel 1,1 --maxtime 3000 --work $WORK --keep || exit
attempt 07 "(10,12,13,19)" z3_108_113.cert h1_certify.py 90.12 $OUTC \
  'h1_certify.py $OUTC --tag z3_108_113 --grid z3 --bins 156:173 --awin 1 --extra "NOANG 1 0" --engine engine_h1 --maxtime 3000 --work $WORK --keep' -- \
  h1_certify.py $OUTC --tag z3_108_113 --grid z3 --bins 156:173 --awin 1 --extra "NOANG 1 0" --engine engine_h1 --maxtime 3000 --work $WORK --keep || exit
attempt 08 "(7,14,15,16)" c7_14_15_16_h1A_n6_sel0_2.cert h1_tree.py 305.09 $OUTT \
  'h1_tree.py specs/c7_14_15_16_h1A_n6.json $OUT --sel 0,2 --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c7_14_15_16_h1A_n6.json $OUTT --sel 0,2 --maxtime 3000 --work $WORK --keep || exit
echo "ALL DONE $(date '+%H:%M:%S')"

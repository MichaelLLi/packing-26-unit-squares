#!/bin/bash
# Second stage: the 4 stored files without a run record (09-12) and b092_m1_na (13) with its control (14), one at a time.
# Before each run: wait while the mean of five CPU-load readings is above 75 percent (at most 60 minutes in all).
# Stops at the first digest mismatch of 09-13, so that the difference can be examined before an alternative is tried.
R="<REGEN>"
export PYTHONPATH="<REGEN>/src/endgame" PYTHONDONTWRITEBYTECODE=1
PY="<PYTHON>"
OUTT="<REGEN>/runs/h1_tree_out.jsonl"
OUTC="<REGEN>/runs/h1_certify_out.jsonl"
WORK="<REGEN>/certs"
WAITED=0
cd $R/src/open_case

meanload() {
  s=0; n=0
  for i in 1 2 3 4 5; do
    for v in $(wmic cpu get loadpercentage | tr -cd '0-9\n' | grep -E '^[0-9]+$'); do s=$((s + v)); n=$((n + 1)); done
    sleep 3
  done
  echo $((s / (n > 0 ? n : 1)))
}

waitload() {
  while true; do
    l=$(meanload)
    echo "LOAD $(date '+%H:%M:%S') mean=$l"
    [ "$l" -le 75 ] && return 0
    WAITED=$((WAITED + 60))
    if [ $WAITED -gt 3600 ]; then echo "STOP: load above 75 percent for more than 60 minutes"; exit 3; fi
    sleep 60
  done
}

attempt() {   # n case stored script cluster_time out shown_command -- args...
  n=$1; case_=$2; stored=$3; script=$4; ct=$5; out=$6; shown=$7; shift 8
  waitload
  echo "START $n $case_ $stored $(date '+%H:%M:%S')"
  $PY $R/work/runjob.py $R/runs/job_$n.json . -- $PY "$@" > $R/runs/job_$n.log 2>&1
  echo "JOB $n rc=$? $(tail -1 $R/runs/job_$n.log | cut -c1-400)"
  python $R/work/evaluate.py "$case_" $stored $out $R/runs/job_$n.json $script "$shown" $ct > $R/runs/eval_$n.json
  python -c "import json,sys; d=json.load(open(sys.argv[1])); print('RESULT', sys.argv[2], d['stored_file'], 'nodes=%s digest_equal=%s bytes_identical=%s verdict=%s e1=%s engine_cpu=%s e1_cpu=%s f1_cpu=%s diff=%s' % (d.get('nodes'), d.get('digest_equal'), d.get('bytes_identical'), d.get('verdict'), d.get('e1check2_verdict'), d.get('engine_cpu_s'), d.get('e1check2_cpu_s'), d.get('checker_f1_cpu_s'), d.get('first_diff_line')))" $R/runs/eval_$n.json $n
  python -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if d.get('digest_equal') is True else 1)" $R/runs/eval_$n.json || { echo "STOP: digest differs at attempt $n"; exit 1; }
}

attempt 09 "(10,13,16,19)" c10_13_16_19_h1B_n6_sel0_1_pB.cert h1_tree.py "PC 204.37" $OUTT \
  'h1_tree.py specs/c10_13_16_19_h1B_n6.json $OUT --sel 0,1 --piece pB --rbins "8 68 201" --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c10_13_16_19_h1B_n6.json $OUTT --sel 0,1 --piece pB --rbins "8 68 201" --maxtime 3000 --work $WORK --keep || exit
attempt 10 "(7,15,16,19)" c7_15_16_19_h1A_n6_sel1_2_qHHH.cert h1_tree.py "" $OUTT \
  'h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUT --sel 1,2 --piece qHHH --rbins "3 135 269;7 135 269;8 135 269" --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUTT --sel 1,2 --piece qHHH --rbins "3 135 269;7 135 269;8 135 269" --maxtime 3000 --work $WORK --keep || exit
attempt 13 "(10,12,13,19)" b092_m1_na.cert h1_certify.py 446.31 $OUTC \
  'h1_certify.py $OUTC --tag b092_m1_na --M 1 --bin 92 --awin 1 --extra "NOANG 1 0" --engine engine_h1 --maxtime 3000 --work $WORK --keep' -- \
  h1_certify.py $OUTC --tag b092_m1_na --M 1 --bin 92 --awin 1 --extra "NOANG 1 0" --engine engine_h1 --maxtime 3000 --work $WORK --keep || exit

# 14: control for b092_m1_na without NOANG (engine_f1), engine only; its tree is compared with the tree of 13.
waitload
echo "START 14 control b092_m1_na without NOANG $(date '+%H:%M:%S')"
mkdir -p $R/certs_control
$PY $R/work/runjob.py $R/runs/job_14.json . -- $PY h1_certify.py $R/runs/control_out.jsonl --tag b092_m1_na --M 1 --bin 92 --awin 1 --maxtime 3000 --work "<REGEN>/certs_control" --nocheck --keep > $R/runs/job_14.log 2>&1
echo "JOB 14 rc=$? $(tail -1 $R/runs/job_14.log | cut -c1-400)"
python $R/work/compare_control.py b092_m1_na > $R/runs/eval_14.json
echo "RESULT 14 $(python -c "import json; d=json.load(open('$R/runs/eval_14.json')); print(' '.join('%s=%s' % kv for kv in d.items() if kv[0] != 'first_diff'), 'first_diff=', d.get('first_diff'))")"

attempt 12 "(7,15,16,19)" c7_15_16_19_h1A_n6_sel1_2_qHLH.cert h1_tree.py "" $OUTT \
  'h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUT --sel 1,2 --piece qHLH --rbins "3 135 269;7 0 134;8 135 269" --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUTT --sel 1,2 --piece qHLH --rbins "3 135 269;7 0 134;8 135 269" --maxtime 3000 --work $WORK --keep || exit
attempt 11 "(7,15,16,19)" c7_15_16_19_h1A_n6_sel1_2_qHHL.cert h1_tree.py "" $OUTT \
  'h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUT --sel 1,2 --piece qHHL --rbins "3 135 269;7 135 269;8 0 134" --maxtime 3000 --work $WORK --keep' -- \
  h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUTT --sel 1,2 --piece qHHL --rbins "3 135 269;7 135 269;8 0 134" --maxtime 3000 --work $WORK --keep || exit
echo "ALL DONE $(date '+%H:%M:%S')"

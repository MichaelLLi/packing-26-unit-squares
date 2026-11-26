#!/bin/bash
# Cross-check of cpverify against the reference cpref.py on every interval that cpverify tested.
cd /d/square_packing/sq26/e1_checker/cp
PY=/d/square_packing/venv/Scripts/python.exe
for c in "$@"; do
  ./cpverify.exe inputs/$c.txt --list logs/$c.intervals.txt | grep -v '^INPUT' > logs/$c.list_cpp.txt
  $PY cpref.py inputs/$c.txt logs/$c.intervals.txt logs/$c.list_ref6.txt --grid 300 > logs/$c.xcheck.log 2>&1
  cut -d' ' -f1-5 logs/$c.list_ref6.txt > logs/$c.list_ref.txt
  if cmp -s logs/$c.list_cpp.txt logs/$c.list_ref.txt; then echo "IDENTICAL: status, candidate count and failure count agree on all $(wc -l < logs/$c.list_cpp.txt) intervals" >> logs/$c.xcheck.log; else echo "DIFFERENT" >> logs/$c.xcheck.log; diff logs/$c.list_cpp.txt logs/$c.list_ref.txt | head -20 >> logs/$c.xcheck.log; fi
  # dump status must equal list status
  cut -d' ' -f1-3 logs/$c.list_cpp.txt | cmp -s - logs/$c.intervals.txt && echo "dump status equals list status" >> logs/$c.xcheck.log || echo "DUMP STATUS DIFFERS" >> logs/$c.xcheck.log
  awk '$3=="PASS"{p++; u+=$6} $3=="FAIL"{f++; if($6>0)fu++} END{print "grid 300x300 (floating point): PASS intervals " p ", uncovered grid points on them in total " u "; FAIL intervals " f ", of which with at least one uncovered grid point " fu}' logs/$c.list_ref6.txt >> logs/$c.xcheck.log
done

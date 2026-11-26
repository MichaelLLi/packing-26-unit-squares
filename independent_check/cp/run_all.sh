#!/bin/bash
# Reproduces every log of this folder.  Run from Git Bash.  Uses at most 3 processes.
cd /d/square_packing/sq26/e1_checker/cp
PY=/d/square_packing/venv/Scripts/python.exe
C1=/d/square_packing/sq26/c1_exclusion
g++ -O2 -std=c++17 -o cpverify.exe cpverify.cpp -lgmp
CFGS="n26rows_1113_200 n26rows_279_50 n26rows_28_5 n26master_561_100 n26master_281_50 n26master_56214_10000 n26master_28_5"
mkdir -p inputs logs
for c in $CFGS; do
  $PY mkinput.py $C1/cfg_$c.json inputs/$c.txt
  ./cpverify.exe inputs/$c.txt --kmax 34 --dump logs/$c.intervals.txt > logs/$c.log 2>&1          # exact verdict
  ./cpverify.exe inputs/$c.txt --kmax 34 --sbits 64 > logs/$c.sbits64.log 2>&1                      # same with finer rounding
  ./cpverify.exe inputs/$c.txt --list logs/$c.intervals.txt | grep -v '^INPUT' > logs/$c.list_cpp.txt
  $PY cpref.py inputs/$c.txt logs/$c.intervals.txt logs/$c.list_ref6.txt --grid 300 > logs/$c.xcheck.log 2>&1   # exact reference
  $PY compare_lists.py $c
  $PY edge_sample.py inputs/$c.txt logs/$c.intervals.txt > logs/$c.edges.log 2>&1                   # numerical
  $PY sample.py inputs/$c.txt 1e7 1 > logs/$c.sample.log 2>&1                                       # numerical
done
# negative controls on the row set at 1113/200
c=n26rows_1113_200
for d in 0 12 29; do nm=neg_drop${d}_$c; $PY mkinput.py $C1/cfg_$c.json inputs/$nm.txt --drop $d
  ./cpverify.exe inputs/$nm.txt --kmax 34 > logs/$nm.log 2>&1; echo "exit $?" >> logs/$nm.log; $PY witness_check.py inputs/$nm.txt logs/$nm.log >> logs/$nm.log 2>&1; done
nm=neg_rho_9_20_$c; $PY mkinput.py $C1/cfg_$c.json inputs/$nm.txt --rho 9/20
./cpverify.exe inputs/$nm.txt --kmax 34 > logs/$nm.log 2>&1; echo "exit $?" >> logs/$nm.log; $PY witness_check.py inputs/$nm.txt logs/$nm.log >> logs/$nm.log 2>&1
# threshold controls: rho just above and just below 0.4995 (half of the spacing 0.999 inside a row)
for c in n26rows_1113_200 n26rows_279_50 n26rows_28_5 n26master_561_100 n26master_281_50 n26master_56214_10000; do
  for r in 49951_100000 49949_100000; do nm=thr_rho_${r}_$c
    $PY mkinput.py $C1/cfg_$c.json inputs/$nm.txt --rho ${r/_//}
    ./cpverify.exe inputs/$nm.txt --kmax 34 --quiet > logs/$nm.log 2>&1; ec=$?; echo "exit $ec" >> logs/$nm.log
    if [ $ec -eq 2 ]; then $PY witness_check.py inputs/$nm.txt logs/$nm.log 0.01 >> logs/$nm.log 2>&1; fi
  done
done
# hand-made instance: one mark at the centre of a board of side 6/5; the property holds exactly when rho >= 1/10
for r in 2_5 101_1000 99_1000 1_10 1_20; do printf 'L 6/5\nRHO %s\nMARKS 1\n3/5 3/5\n' "${r/_//}" > inputs/tiny_rho_$r.txt
  ./cpverify.exe inputs/tiny_rho_$r.txt --kmax 34 > logs/tiny_rho_$r.log 2>&1; done

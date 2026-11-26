"""Task file for the facts of board L0 from c1's sweep (agent L3).
Usage: python3 mk_l0_tasks.py LIST.json OUT.txt [DONE_DIR]
Classes in idx order, packed into batches of about one hour of estimated native-code time
(4.2 ms per reason-4 cut at level 0 with 55 bins, 8.5 ms at level 1 with 128 bins, plus 10 s).
Classes whose result file in DONE_DIR says status=OK are left out."""
import json, os, sys
lst = os.path.abspath(sys.argv[1]); L = json.load(open(lst)); out = sys.argv[2]
done = set()
if len(sys.argv) > 3 and os.path.isdir(sys.argv[3]):
    for f in os.listdir(sys.argv[3]):
        if f.endswith('.result') and 'status=OK fmt=2 ' in open(os.path.join(sys.argv[3], f)).read():
            done.add(f[2:-7])
RATE = {0: 4.2e-3, 1: 8.5e-3, 2: 8.5e-3}
TARGET = 3600.0; b = 1; acc = 0.0; rows = []; tot = 0.0
for c in sorted(L, key=lambda c: c['idx']):
    U = c['U']
    if '_'.join(map(str, U)) in done:
        continue
    e = RATE[c['level']] * c['pair'] + 10
    if acc > 0 and acc + e > TARGET:
        b += 1; acc = 0.0
    acc += e; tot += e
    rows.append('%d master cfg_n26master_56214_10000.json %s %d %d %d %d %d %s %d %d\n'
                % (b, lst, c['idx'], U[0], U[1], U[2], U[3], c['sha256'], c['steps'], c['level']))
open(out, 'w').write(''.join(rows))
print('classes', len(rows), 'batches', b, 'estimated CPU-hours %.0f' % (tot / 3600))

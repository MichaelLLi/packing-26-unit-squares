"""Cross-validation of the two checkers on small certificates, with mutation tests.

Builds small exclusion certificates (n = 20 marks on shrunken boards, coarse grids), runs the Python
reference checker and the compiled exact checker on each, then corrupts the certificates in ways
that make them invalid and requires both checkers to reject.
"""
import os, sys, random, subprocess, time
from sqlib import *
import checker

FAST = os.path.join(HERE, 'checker_fast.exe' if os.name == 'nt' else 'checker_fast')


def fast(path):
    out = subprocess.run([FAST, path], capture_output=True, text=True).stdout.strip()
    return out.split()[0] if out else 'ERROR', out


def slow(path):
    try:
        r = checker.check_bundle(path)
        return 'ACCEPT', r
    except checker.Reject as e:
        return 'REJECT', str(e)


def mutate(lines, rng):
    """Return a corrupted copy of the proof lines (one mutation that removes more than was proved)."""
    cuts = [k for k, ln in enumerate(lines) if ln.startswith('C ') and ' 0 0 -1 ' not in ln]
    k = rng.choice(cuts); w = lines[k].split(); kind = rng.randrange(4)
    if kind == 0:      # cut much deeper: lower the offset by 0.05 in normalised units
        w[5] = str(int(w[5]) - int(0.05 * 1024 * (int(w[3]) ** 2 + int(w[4]) ** 2) ** 0.5))
    elif kind == 1:    # flip the cut direction
        w[3], w[4], w[5] = str(-int(w[3])), str(-int(w[4])), str(-int(w[5]))
    elif kind == 2:    # replace the cut by "empty the polygon"
        w[3], w[4], w[5] = '0', '0', '-1'
    else:              # wrong reason data
        if w[6] == '0': w[7] = str((int(w[7]) + 2) % 4)
        elif w[6] == '1': w[8] = str((int(w[8]) + 2) % 4)
        elif w[6] == '2': w[6] = '0'; w[7] = '0'
        else: w[7] = str(int(w[7]) + 1 if int(w[7]) == 0 else int(w[7]) - 1)
    out = list(lines); out[k] = ' '.join(w)
    return out, kind


if __name__ == '__main__':
    rng = random.Random(7)
    os.makedirs(os.path.join(HERE, 'logs'), exist_ok=True)
    cases = []
    for (scale, L, K, U, pm) in [(Fr(9, 10), Fr(9, 2), 12, (0, 1), 1), (Fr(9, 10), Fr(9, 2), 12, (9, 12), 2), (Fr(85, 100), Fr(425, 100), 8, (5, 7), 0),
                                 (Fr(9, 10), Fr(9, 2), 16, (10, 11), 1), (Fr(92, 100), Fr(46, 10), 16, (0, 21), 2)]:
        M = marks_n20(scale); rho = (1 - Fr(1, 1000)) / 2
        A = [i for i in range(len(M)) if i not in U]
        grid = angle_grid(K)
        cf = os.path.join(HERE, 'logs', 'xc_tmp.txt')
        r = run_engine(L, rho, M, A, A, K=K, grid=grid, maxnodes=40, cert=cf, pairmode=pm, mindepth=2e-3)
        print('case scale=%s L=%s K=%d U=%s pairmode=%d: %s nodes=%s steps=%s' % (scale, L, K, U, pm, r['result'], r.get('nodes'), r.get('steps')), flush=True)
        if r['result'] != 'EXCLUDED':
            continue
        path = os.path.join(HERE, 'logs', 'xc_%d.cert' % len(cases))
        write_bundle(path, L, rho, M, A, A, grid, cf)
        cases.append(path)
    ok = True
    for path in cases:
        t0 = time.time(); f, fo = fast(path); t1 = time.time(); s, so = slow(path); t2 = time.time()
        print('%s fast=%s (%.1fs) slow=%s (%.1fs)' % (os.path.basename(path), f, t1 - t0, s, t2 - t1), flush=True)
        if not (f == s == 'ACCEPT'):
            ok = False; print('   ', fo, so)
        hdr_lines = open(path).read().split('\n')
        k = hdr_lines.index('PROOF'); head, proof = hdr_lines[:k + 1], [ln for ln in hdr_lines[k + 1:] if ln]
        nrej = [0, 0]; agree = 0
        for trial in range(12):
            mut, kind = mutate(proof, rng)
            mp = path + '.mut'
            open(mp, 'w').write('\n'.join(head + mut) + '\n')
            f, _ = fast(mp); s, _ = slow(mp)
            nrej[0] += f == 'REJECT'; nrej[1] += s == 'REJECT'; agree += f == s
        print('    12 mutations: fast rejected %d, slow rejected %d, verdicts agree on %d' % (nrej[0], nrej[1], agree), flush=True)
        if agree != 12:
            ok = False
    print('CROSSCHECK', 'OK' if ok else 'FAILED')

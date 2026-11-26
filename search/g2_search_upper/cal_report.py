"""cal_report.py -- calibration table: how often each search strategy reaches a known optimum.

A chain counts as a hit if its polished configuration has maximal violation below 1e-9 and side within 1e-7 of the
known side.  Only finished batches are counted (the .log file of a batch contains the summary line "mode=").
usage: python cal_report.py
"""
import glob, os, math
from tally import read_res

K = {10: 3.7071067811865475, 11: 3.8770835900228, 17: 4.6755300936045510, 18: 4.8228756555322954, 19: 4.8856180831641267,
     27: 5.7071067811865475, 28: 5.82444461667405, 29: 5.93383346267692, 37: 6.59861960924436, 39: 6.81072208306864,
     41: 6.92669309446880, 50: 7 + 4.0 / 7, 51: 7.70079923541701, 53: 7.82287565553229, 54: 7.84666719284348,
     55: 7.94577100750391}
# regular side = best packing with all tilted squares at 45 degrees that the chains reach (None: not identified)
REG = {10: 3.7071067811865475, 11: 3.8856180831641267, 17: 4.7071067811865475, 18: 4.8284271247461903, 19: 4.8856180831641267,
       27: 5.7071067811865475, 28: 5.8284271247461903, 29: None, 37: 6.6213203435596428, 39: None, 41: None, 50: None,
       51: None, 53: None, 54: None, 55: None}
ROWS = [
    ('plain chains', 11, ['grid_runs/calA_11_*.res']),
    ('plain chains', 17, ['grid_runs/calA_17_*.res']),
    ('plain chains', 18, ['grid_runs/calA_18_*.res']),
    ('plain chains', 19, ['grid_runs/calA_19_*.res']),
    ('plain chains', 27, ['runs/cal27_plain.res']),
    ('plain chains, earlier cluster run', 28, ['grid_search_copy/cal28_*.res']),
    ('plain chains, earlier cluster run', 29, ['grid_search_copy/cal29_*.res']),
    ('plain chains', 37, ['grid_runs/cal37*_?.res']),
    ('plain chains', 39, ['grid_runs/cal39*_?.res']),
    ('plain chains', 41, ['grid_runs/cal41*_?.res']),
    ('plain chains', 50, ['grid_runs/cal50_?.res']),
    ('plain chains', 51, ['grid_runs/cal51_?.res']),
    ('plain chains', 53, ['grid_runs/cal53_?.res']),
    ('plain chains', 54, ['grid_runs/cal54_?.res']),
    ('plain chains', 55, ['grid_runs/cal55_?.res']),
    ('central symmetry, random starts', 28, ['runs/cal28_sym1.res', 'grid_runs/cals1_28_*.res']),
    ('central symmetry, random starts', 50, ['grid_runs/cals1_50_*.res']),
    ('mirror in the diagonal, random starts', 10, ['runs/cal10_sym2.res']),
    ('mirror in the diagonal, random starts', 27, ['runs/cal27_sym2.res']),
    ('mirror in the diagonal, 7 squares on the axis, 3 of them at 45', 37, ['grid_runs/cals2_37_?.res']),
    ('mirror in the diagonal, random sub-classes', 37, ['grid_runs/cals2_37r_?.res']),
    ('symmetric cluster of 6 squares (free centre)', 17, ['runs/cal17_cl6.res']),
    ('new moves', 17, ['runs/cal17_k7.res']),
    ('new moves', 28, ['grid_runs/calk7_28_*.res']),
    ('new moves', 29, ['grid_runs/calk7_29_*.res']),
    ('angle band 45+-3 excluded', 17, ['runs/cal17_ex3.res']),
    ('layouts: ring and tilted core, 30 rounds', 28, ['runs/cal28_fc.res']),
    ('layouts: ring and tilted core, 30 rounds', 29, ['runs/cal29_fc.res']),
    ('layouts: ring and tilted core, 100 rounds', 29, ['runs/cal29_fc100.res']),
    ('layouts: ring and tilted core, central symmetry, 40 rounds', 28, ['runs/cal28_fcc2.res']),
    ('layouts: ring and pinwheel core, central symmetry, 40 rounds', 28, ['runs/cal28_pw.res']),
    ('layouts: two blocks at two free angles, 30 rounds', 17, ['runs/cal17_tb.res']),
    ('transplant: record 18 minus 1, 30 rounds', 17, ['runs/cal_del18to17.res']),
    ('transplant: record 19 minus 2, 30 rounds', 17, ['runs/cal_del19to17.res']),
    ('transplant: record 29 minus 1, 30 rounds', 28, ['runs/cal_del29to28.res']),
    ('transplant: record 28 minus 1, 30 rounds', 27, ['runs/cal_del28to27.res']),
    ('angle classes (10 at 0, 1 at beta, 6 at alpha)', 17, ['runs/cal17_ac.res']),
    ('angle classes (16 at 0, 12 at alpha)', 28, ['runs/cal28_ac.res']),
    ('angle classes (14 at 0, 4 at alpha)', 18, ['runs/cal18_ac.res']),
    ('angle classes (6 at 0, 5 at alpha)', 11, ['runs/cal11_ac.res']),
    ('prescribed axis-parallel squares (9)', 17, ['runs/cal17_al9.res']),
    ('prescribed axis-parallel squares (15)', 29, ['runs/cal29_al15.res']),
    ('prescribed axis-parallel squares (16)', 28, ['runs/cal28_al16.res']),
]


def finished(res):
    log = res[:-4] + '.log'
    return os.path.exists(log) and 'mode=' in open(log).read()


def wilson(k, n, z=1.96):
    if n == 0:
        return (0.0, 0.0)
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0.0, c - h), min(1.0, c + h))


def main():
    print('strategy | n | known side | chains | hits | rate | 95% interval | unconverged within 1e-4 | chains below known - 1e-7 | at regular side | rate')
    for label, n, pats in ROWS:
        rows = []
        for p in pats:
            for f in sorted(glob.glob(p)):
                if finished(f) or f.startswith('grid_search_copy'):
                    rows += [r for r in read_res(f)]
        if not rows:
            continue
        k = K[n]
        conv = [r for r in rows if r[3] < 1e-9]
        hits = sum(1 for r in conv if abs(r[2] - k) < 1e-7)
        below = sum(1 for r in conv if r[2] < k - 1e-7)
        unc = sum(1 for r in rows if r[3] >= 1e-9 and abs(r[2] - k) < 1e-4)
        lo, hi = wilson(hits, len(rows))
        reg = REG[n]
        if reg is not None and abs(reg - k) > 1e-6:
            nr = sum(1 for r in conv if abs(r[2] - reg) < 1e-6)
            regs = '%.7f: %d | %.2f%%' % (reg, nr, 100.0 * nr / len(rows))
        else:
            regs = '(record is regular) | ' if reg is not None else 'n/a | '
        print('%s | %d | %.8f | %d | %d | %.3f%% | %.3f%% to %.3f%% | %d | %d | %s'
              % (label, n, k, len(rows), hits, 100.0 * hits / len(rows), 100 * lo, 100 * hi, unc, below, regs))
        if label == 'plain chains, earlier cluster run' and n == 28:
            # the 65 unconverged chains re-run with a longer polish (grid_runs/fix28_*.res replace their first results)
            fx = []
            for f in sorted(glob.glob('grid_runs/fix28_*.res')):
                fx += read_res(f)
            if fx:
                h2 = hits + sum(1 for r in fx if r[3] < 1e-9 and abs(r[2] - k) < 1e-7)
                u2 = sum(1 for r in fx if r[3] >= 1e-9 and abs(r[2] - k) < 1e-4)
                lo, hi = wilson(h2, len(rows))
                print('%s, after the longer polish of %d chains | %d | %.8f | %d | %d | %.3f%% | %.3f%% to %.3f%% | %d | %d | %s'
                      % (label, len(fx), n, k, len(rows), h2, 100.0 * h2 / len(rows), 100 * lo, 100 * hi, u2, below, regs))


main()

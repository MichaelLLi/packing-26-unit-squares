"""d1_compare_logs.py -- compare my certified brackets [LB, UB] (verify_arb_summary_*.json)
with the certified lower bounds printed in the author's verify_lemma_log.txt.
A contradiction would be an author's lower bound above my UB (value at an explicit point),
for the classes that measure the same quantity."""
import json, re, sys
LOG = r'D:\square_packing\sq26\b2_core_lemma\verify_lemma_log.txt'
mode = sys.argv[1] if len(sys.argv) > 1 else 'author'
mine = json.load(open('verify_arb_summary_%s.json' % mode))
auth = {}
cur = None
for line in open(LOG, encoding='utf-8'):
    m = re.match(r'instance (\S+):', line)
    if m:
        cur = m.group(1); auth[cur] = {}; continue
    m = re.match(r'\s+(\S+): (.*?)\s+certified lower bound ([+-][0-9.eE+-]+)', line)
    if m and cur:
        auth[cur].setdefault(m.group(1), []).append((m.group(2).strip(), float(m.group(3))))
    m = re.match(r'\s+RESULT: (.*)', line)
    if m and cur:
        auth[cur]['RESULT'] = m.group(1)
# mapping: author's (class, index) -> my classes measuring the same quantity
same = [(('H1a', 0), ['H1a_up']), (('H1a', 1), ['H1a_lo']), (('H1b', 0), ['H1b']),
        (('H2a', 0), ['H2a+', 'H2a-']), (('H2b', 0), ['H2b+', 'H2b-']),
        (('H3a', 0), ['H3a+', 'H3a-']), (('H3b', 0), ['H3b+', 'H3b-']),
        (('G+', 0), ['G+']), (('G-', 0), ['G-'])]
rows = []
bad = 0
print('%-22s %-8s %12s %12s %12s  %s' % ('instance', 'class', 'author LB', 'my LB', 'my UB', 'status'))
for name in mine:
    for (ac, k), mcs in same:
        a = auth[name][ac][k][1]
        lb = min(mine[name][c]['LB'] for c in mcs)
        ub = min(mine[name][c]['UB'] for c in mcs)
        # the author's bound is printed with 6 decimals
        ok = a <= ub + 1e-6
        st = 'consistent' if ok else 'CONTRADICTION'
        if not ok: bad += 1
        print('%-22s %-8s %+12.6f %+12.6f %+12.6f  %s%s' % (name, ac + ('' if k == 0 else "'"), a, lb, ub, st,
              '  (mine tighter)' if lb > a + 1e-6 else ('  (author tighter)' if a > lb + 1e-6 else '')))
        rows.append((name, ac, k, a, lb, ub))
    # H1c: different but related quantities: author r_T cos(psi) > 0 and (r_Z - r_T) cos(phi) cos(psi) > 0
    print('%-22s %-8s %+12.6f %+12.6f %+12.6f  (author: r_T cos psi; mine: r_T)' % (name, 'H1c', auth[name]['H1c'][0][1], mine[name]['H1c_lo']['LB'], mine[name]['H1c_lo']['UB']))
    print('%-22s %-8s %+12.6f %+12.6f %+12.6f  (author: product form; mine: r_Z - r_T)' % (name, "H1c'", auth[name]['H1c'][1][1], mine[name]['H1c_ord']['LB'], mine[name]['H1c_ord']['UB']))
    print('%-22s author RESULT: %s' % (name, auth[name].get('RESULT')))
print('contradictions:', bad)

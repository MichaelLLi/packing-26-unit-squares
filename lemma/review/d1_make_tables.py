"""d1_make_tables.py -- markdown tables for RESULTS.md from the JSON outputs."""
import json, re
a = json.load(open('verify_arb_summary_author.json'))
LOG = r'D:\square_packing\sq26\b2_core_lemma\verify_lemma_log.txt'
auth = {}; cur = None
for line in open(LOG, encoding='utf-8'):
    m = re.match(r'instance (\S+):', line)
    if m:
        cur = m.group(1); auth[cur] = {}; continue
    m = re.match(r'\s+(\S+): (.*?)\s+certified lower bound ([+-][0-9.eE+-]+)', line)
    if m and cur:
        auth[cur].setdefault(m.group(1), []).append(float(m.group(3)))
cols = [('H1a: a', ['H1a_lo'], ('H1a', 1)), ('H1a: cap - a', ['H1a_up'], ('H1a', 0)), ('H1b', ['H1b'], ('H1b', 0)),
        ('H2a', ['H2a+', 'H2a-'], ('H2a', 0)), ('H2b', ['H2b+', 'H2b-'], ('H2b', 0)),
        ('H3a', ['H3a+', 'H3a-'], ('H3a', 0)), ('H3b', ['H3b+', 'H3b-'], ('H3b', 0)),
        ('G+', ['G+'], ('G+', 0)), ('G-', ['G-'], ('G-', 0))]
out = []
out.append('| instance | ' + ' | '.join(c[0] for c in cols) + ' |')
out.append('|---|' + '---|' * len(cols))
for n in a:
    row = '| %s |' % n
    for name, mine, (ac, k) in cols:
        lb = min(a[n][c]['LB'] for c in mine)
        ub = min(a[n][c]['UB'] for c in mine)
        row += ' %.6f / %.6f |' % (lb, auth[n][ac][k])
    out.append(row)
out.append('')
out.append('| instance | H1c: r_T, mine | H1c: r_T cos psi, author | H1c: r_Z - r_T, mine | H1c: product form, author |')
out.append('|---|---|---|---|---|')
for n in a:
    out.append('| %s | %.4f | %.4f | %.4f | %.4f |' % (n, a[n]['H1c_lo']['LB'], auth[n]['H1c'][0], a[n]['H1c_ord']['LB'], auth[n]['H1c'][1]))
out.append('')
out.append('upper ends of my brackets (value of the margin at an explicit rational point of the region), binding classes:')
out.append('| instance | smallest certified margin (class) | value at an explicit point | author |')
out.append('|---|---|---|---|')
tight = ['H1a_up', 'H1b', 'H2a+', 'H2a-', 'H3a+', 'H3a-', 'G+', 'G-']
for n in a:
    k = min(tight, key=lambda c: a[n][c]['LB'])
    amin = min(v for kk, vv in auth[n].items() if not kk.startswith('H0') and kk not in ('H2', 'H3') for v in vv)
    out.append('| %s | %.6f (%s) | %.6f | %.6f |' % (n, a[n][k]['LB'], k, a[n][k]['UB'], amin))
open('tables_verifier.md.txt', 'w').write('\n'.join(out) + '\n')
print('\n'.join(out))

"""collect.py -- status of the sub-problems of the open sub-domain of class (10,12,13,19) (agent h1).

Reads the records nodes/*.jsonl and grid_nodes/*.jsonl (copies of <cluster work folder>/h1/nodes on the cluster) written by
h1_certify.py, keeps the last record of every tag, and prints one line per piece.  With --json FILE the table is
also written as JSON.
"""
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def load():
    recs = {}
    e1 = {}
    for f in sorted(glob.glob(os.path.join(HERE, 'grid_nodes', '*.jsonl')) + glob.glob(os.path.join(HERE, 'nodes', '*.jsonl'))):
        for ln in open(f):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if r.get('rec') != 'h1_certify':
                continue
            t = r['tag']
            old = recs.get(t)
            if r.get('e1check2'):
                # verdict of the second checker (e1check2), kept whatever record ends up as the main one; it counts only
                # for the certificate with the same restrictions
                e1[t] = dict(e1check2=r['e1check2'], e1check2_time=r.get('e1check2_time'), cert_sha256=r.get('cert_sha256'), restr=r['restr'], spec=r['spec'])
            # ranks: 3 PROVED (checker_f1 accepted), 2 engine closed, 1 engine did not close or error; a later record of the
            # same rank replaces an earlier one
            if r.get('verdict') == 'PROVED':
                rank = 3
            elif r.get('engine_result') in ('EXCLUDED', 'CLOSED'):
                rank = 2
            else:
                rank = 1
            if old is None or rank >= old['_rank']:
                r['_rank'] = rank
                r['_file'] = os.path.relpath(f, HERE)
                recs[t] = r
    for t, e in e1.items():
        if t in recs and recs[t]['restr'] == e['restr'] and recs[t]['spec'] == e['spec']:
            recs[t]['e1check2'] = e['e1check2']
            recs[t]['e1check2_time'] = e['e1check2_time']
            recs[t]['e1_cert_sha256'] = e['cert_sha256']
    # single-bin runs of agent f1 (cluster array f1x, engine only, no certificate): copies in grid_hard4/
    g = None
    for f in sorted(glob.glob(os.path.join(HERE, 'grid_hard4', 'x02_a0_bin*.jsonl'))):
        for ln in open(f):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if r.get('rec') != 'hyp' or r.get('inside') != '0' or r.get('restrict'):
                continue
            t, a, a2 = [int(x) for x in r['bins'].split(':')]
            if t != 5 or a != a2:
                continue
            if g is None:
                g = json.load(open(os.path.join(HERE, 'specs', 'c10_12_13_19_r1.json')))
            tag = 'f1x_bin%03d' % a
            recs[tag] = dict(rec='h1_certify', tag=tag, spec='c10_12_13_19_r1.json', K=270, M=1, tile5_bins=[a, a],
                             t_interval=['%d/%d' % tuple(g['grid'][a]), '%d/%d' % tuple(g['grid'][a + 1])],
                             theta_interval=[g['grid_theta'][a], g['grid_theta'][a + 1]], awin=1, half='',
                             restr=[dict(BINS=[[0, 0, 5], [0, 264, 269]]), dict(BINS=[[5, a, a]])],
                             engine_result=r['result'] if r['result'] in ('EXCLUDED', 'CLOSED') else r['result'], nodes=r.get('nodes'), exc=r.get('exc'),
                             cont=r.get('cont'), engine_time=r.get('time'), verdict='run of agent f1, engine only (floating point), no certificate',
                             host='the cluster (f1x)', _rank=0, _file=os.path.relpath(f, HERE))
    return recs


def main():
    recs = load()
    rows = []
    for t in sorted(recs):
        r = recs[t]
        rows.append(dict(tag=t, M=r['M'], K=r['K'], bins=r['tile5_bins'], theta=r['theta_interval'], awin=r.get('awin'), half=r.get('half'),
                         engine=r.get('engine_result'), nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'), engine_time=r.get('engine_time'),
                         checker_time=r.get('checker_time'), verdict=r.get('verdict'), checker=(r.get('checker') or '')[:60], host=r.get('host'),
                         e1=(r.get('e1check2') or '').split(' ')[0], e1_time=r.get('e1check2_time')))
    for w in rows:
        print('%-18s K=%d bins %s  engine %-9s nodes %5s  t_eng %7s  e1check2 %-6s %6s  t_chk %7s  %s' % (
            w['tag'], w['K'], w['bins'], w['engine'], w['nodes'], w['engine_time'], w['e1'] or '-', w['e1_time'], w['checker_time'], (w['verdict'] or '')[:70]))
    if '--json' in sys.argv:
        json.dump(rows, open(sys.argv[sys.argv.index('--json') + 1], 'w'), indent=1)


if __name__ == '__main__':
    main()

"""evaluate.py -- compare one regenerated h1 certificate with the stored file and write one row of results.tsv.

Usage: python evaluate.py CASE STORED_NAME OUT_JSONL JOB_JSON SCRIPT "COMMAND"
"""
import hashlib
import json
import os
import sys

R = '<REGEN>'
STORED = '<CERTS>'
SUMS = os.path.join(R, 'src/records/h1_tree_certificates_SHA256SUMS.txt')
TSV = os.path.join(R, 'results.tsv')
COLS = ['case', 'stored_file', 'stored_bytes', 'stored_sha256_listed', 'script', 'engine_binary', 'command', 'engine_result', 'nodes', 'exc', 'cont',
        'engine_wall_s', 'engine_cpu_s', 'engine_time_reported_s', 'engine_time_recorded_cluster_s', 'regen_bytes', 'regen_sha256_lf',
        'regen_has_crlf', 'digest_equal', 'bytes_identical', 'first_diff_line', 'e1check2_verdict', 'e1check2_cpu_s', 'e1_leaves',
        'checker_f1_verdict', 'checker_f1_cpu_s', 'leafcheck_on_checker_f1', 'verdict', 'total_wall_s', 'total_cpu_s', 'started']


def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()


def first_diff(a, b):
    with open(a, 'rb') as f, open(b, 'rb') as g:
        n = 0
        for la, lb in zip(f, g):
            n += 1
            if la != lb:
                return '%d: regen=%r stored=%r' % (n, la[:120], lb[:120])
    return 'one file is a prefix of the other' if os.path.getsize(a) != os.path.getsize(b) else ''


def main():
    case, name, outj, jobj, script, cmd = sys.argv[1:7]
    stem = name[:-5]
    listed = {}
    for ln in open(SUMS):
        h, n = ln.split()
        listed[n.lstrip('*')] = h
    recs = [json.loads(l) for l in open(outj) if l.strip()]
    recs = [r for r in recs if r.get('tag') == stem]
    last = recs[-1]
    job = json.load(open(jobj))
    procs = job['processes']
    def by(img):
        return [p for p in procs if p['image'].lower().endswith(img)]
    eng = by('engine_f1.exe') + by('engine_h1.exe')
    e1 = by('e1check2.exe')
    ck = by('checker_f1.exe')
    cert = os.path.join(R, 'certs', stem + '.cert')
    stored = os.path.join(STORED, name)
    row = dict(case=case, stored_file=name, stored_bytes=os.path.getsize(stored), stored_sha256_listed=listed[name], script=script,
               engine_binary=os.path.basename(eng[0]['image']) if eng else '', command=cmd, engine_result=last.get('engine_result'),
               nodes=last.get('nodes'), exc=last.get('exc'), cont=last.get('cont'),
               engine_wall_s=eng[0]['wall_s'] if eng else '', engine_cpu_s=eng[0]['cpu_s'] if eng else '',
               engine_time_reported_s=last.get('engine_time'), engine_time_recorded_cluster_s=sys.argv[7] if len(sys.argv) > 7 else '',
               started=job['start'], total_wall_s=job['wall_s'], total_cpu_s=job['job_cpu_s'])
    if os.path.exists(cert):
        h = sha(cert)
        with open(cert, 'rb') as f:
            crlf = b'\r\n' in f.read(1 << 20)
        row.update(regen_bytes=os.path.getsize(cert), regen_sha256_lf=h, regen_has_crlf=crlf, digest_equal=(h == listed[name]),
                   bytes_identical=(h == sha(stored)))
        row['first_diff_line'] = '' if row['bytes_identical'] else first_diff(cert, stored)
        if last.get('cert_sha256') and last['cert_sha256'] != h:
            row['first_diff_line'] += ' [driver digest differs: %s]' % last['cert_sha256']
    row.update(e1check2_verdict=(last.get('e1check2') or '').split(' /')[0].split(' D:')[0][:20] + ' | ' + ' '.join(w for w in (last.get('e1check2') or '').split() if w.startswith(('splits=', 'leaves=', 'hleaves=', 'rbins=', 'K='))),
               e1check2_cpu_s=e1[0]['cpu_s'] if e1 else '', e1_leaves=json.dumps(last.get('e1_leaves', '')) + ' verdict_e1=' + str(last.get('verdict_e1', '')),
               checker_f1_verdict=(last.get('checker') or '')[:6] + ' | ' + ' '.join(w for w in (last.get('checker') or '').split() if w.startswith(('splits=', 'leaves=', 'hleaves=', 'rbins='))),
               checker_f1_cpu_s=ck[0]['cpu_s'] if ck else '',
               leafcheck_on_checker_f1='hleaves=%s leaves_verified=%s n_leaf_fails=%s proved=%s' % (last.get('hleaves'), last.get('leaves_verified'), last.get('n_leaf_fails'), last.get('proved')),
               verdict=last.get('verdict'))
    new = not os.path.exists(TSV)
    with open(TSV, 'a', newline='\n') as f:
        if new:
            f.write('\t'.join(COLS) + '\n')
        f.write('\t'.join(str(row.get(c, '')).replace('\t', ' ') for c in COLS) + '\n')
    print(json.dumps(row, indent=1))


if __name__ == '__main__':
    main()

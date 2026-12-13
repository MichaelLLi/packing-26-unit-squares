"""add_control_rows.py -- append the two engine-only NOANG controls (z3_108_113, b092_m1_na) to results.tsv."""
import csv
import json
import os
import subprocess
import sys

R = '<REGEN>'
TSV = os.path.join(R, 'results.tsv')
cols = open(TSV).readline().rstrip('\n').split('\t')
done = {r['stored_file'] + '|' + r['script'] for r in csv.DictReader(open(TSV), delimiter='\t')}
runs = [('(10,12,13,19)', 'z3_108_113', 'runs/job_control_noang.json', '90.12',
         'h1_certify.py runs/control_out.jsonl --tag z3_108_113 --grid z3 --bins 156:173 --awin 1 --maxtime 3000 --work $R/certs_control --nocheck --keep'),
        ('(10,12,13,19)', 'b092_m1_na', 'runs/job_14.json', '446.31',
         'h1_certify.py $R/runs/control_out.jsonl --tag b092_m1_na --M 1 --bin 92 --awin 1 --maxtime 3000 --work $R/certs_control --nocheck --keep')]
script = 'h1_certify.py CONTROL (no NOANG, engine_f1, engine only)'
with open(TSV, 'a', newline='\n') as f:
    for case, tag, job, ct, cmd in runs:
        if tag + '.cert|' + script in done:
            continue
        d = json.loads(subprocess.run([sys.executable, os.path.join(R, 'work/compare_control.py'), tag, os.path.join(R, job)], capture_output=True, text=True).stdout)
        c = open(os.path.join(R, 'certs', tag + '.cert'), 'rb').read()
        hdr = c[:c.index(b'PROOF\n') + 6]
        tree = open(os.path.join(R, 'certs_control', tag + '.tree'), 'rb').read().replace(b'\r\n', b'\n')
        rec = [json.loads(l) for l in open(os.path.join(R, 'runs/control_out.jsonl')) if l.strip() and json.loads(l).get('tag') == tag][-1]
        row = dict(case=case, stored_file=tag + '.cert', stored_bytes=os.path.getsize('<CERTS>/' + tag + '.cert'),
                   stored_sha256_listed=d['stored_sha256'], script=script, engine_binary='engine_f1.exe', command=cmd,
                   engine_result=d['control_engine'], nodes=d['control_nodes'], exc=d['control_exc'], cont=d['control_cont'],
                   engine_wall_s=d['control_engine_wall_s'], engine_cpu_s=d['control_engine_cpu_s'], engine_time_reported_s=rec.get('engine_time'),
                   engine_time_recorded_cluster_s=ct, regen_bytes=len(hdr) + len(tree), regen_sha256_lf=d['control_cert_sha256'] + ' (header of the main run + control tree)',
                   regen_has_crlf=False, digest_equal=d['control_digest_equal'], bytes_identical=d['trees_equal'],
                   first_diff_line=(d['first_diff'] or 'trees identical') + '; splits main/control %d/%d, splits on the angle of tile 0 main/control %d/%d' % (
                       d['main_S_lines'], d['control_S_lines'], d['main_S_tile0_angle'], d['control_S_tile0_angle']),
                   e1check2_verdict='not run (control)', checker_f1_verdict='not run (control)', verdict='control, not checked',
                   total_wall_s=json.load(open(os.path.join(R, job)))['wall_s'], total_cpu_s=json.load(open(os.path.join(R, job)))['job_cpu_s'],
                   started=json.load(open(os.path.join(R, job)))['start'])
        f.write('\t'.join(str(row.get(k, '')).replace('\t', ' ') for k in cols) + '\n')
        print(tag, row['digest_equal'], row['nodes'], row['first_diff_line'])

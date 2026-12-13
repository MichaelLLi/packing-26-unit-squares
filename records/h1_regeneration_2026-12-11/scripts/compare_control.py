"""compare_control.py TAG -- compare the engine-only control tree certs_control/TAG.tree with the tree of the main run certs/TAG.tree.

Prints one JSON object: whether the trees are equal (line endings normalised to LF), the SHA-256 that the certificate
would have (header of certs/TAG.cert followed by the control tree), the stored digest, node and split counts, the
first differing line, and the engine's CPU time from runs/job_14.json.
"""
import hashlib
import json
import os
import sys

R = '<REGEN>'
tag = sys.argv[1]
job = sys.argv[2] if len(sys.argv) > 2 else os.path.join(R, 'runs/job_14.json')
a = open(os.path.join(R, 'certs', tag + '.tree'), 'rb').read().replace(b'\r\n', b'\n')
b = open(os.path.join(R, 'certs_control', tag + '.tree'), 'rb').read().replace(b'\r\n', b'\n')
c = open(os.path.join(R, 'certs', tag + '.cert'), 'rb').read()
i = c.index(b'PROOF\n') + 6
hdr = c[:i]
listed = {}
for ln in open(os.path.join(R, 'src/records/h1_tree_certificates_SHA256SUMS.txt')):
    h, n = ln.split()
    listed[n.lstrip('*')[:-5]] = h
la, lb = a.split(b'\n'), b.split(b'\n')
first = ''
for k, (x, y) in enumerate(zip(la, lb)):
    if x != y:
        first = 'line %d: main=%r control=%r' % (k + 1, x[:80], y[:80])
        break
if not first and len(la) != len(lb):
    first = 'one tree is a prefix of the other (%d and %d lines)' % (len(la), len(lb))
rec = [json.loads(l) for l in open(os.path.join(R, 'runs/control_out.jsonl')) if l.strip()]
rec = [r for r in rec if r.get('tag') == tag][-1]
procs = json.load(open(job))['processes']
eng = [p for p in procs if p['image'].lower().endswith(('engine_f1.exe', 'engine_h1.exe'))]
h = hashlib.sha256(hdr + b).hexdigest()
print(json.dumps(dict(tag=tag, trees_equal=(a == b), control_cert_sha256=h, stored_sha256=listed[tag], control_digest_equal=(h == listed[tag]),
                      control_engine=rec.get('engine_result'), control_nodes=rec.get('nodes'), control_exc=rec.get('exc'), control_cont=rec.get('cont'),
                      control_steps=rec.get('steps'), main_S_lines=sum(1 for x in la if x.startswith(b'S ')), control_S_lines=sum(1 for x in lb if x.startswith(b'S ')),
                      main_S_tile0_angle=sum(1 for x in la if x.startswith(b'S 0 2 ')), control_S_tile0_angle=sum(1 for x in lb if x.startswith(b'S 0 2 ')),
                      control_engine_cpu_s=eng[0]['cpu_s'] if eng else None, control_engine_wall_s=eng[0]['wall_s'] if eng else None, first_diff=first)))

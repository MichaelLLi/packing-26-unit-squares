"""cb_regen_exc.py CASE CERT -- regenerate the certificate of one exclusion fact with the clone's procedure.

Calls recipe() and regenerate() of the clone's scripts/rebuild_lean_facts.py (steps 1 of its docstring) with the
engines built from the clone in $R/bin and the generator folder $R/exc/gen (scripts/reproduce_exact_value.py
setup_gen).  The certificate is written to CERT with Unix line endings.  Prints one JSON line.
"""
import csv, json, os, sys, time, tempfile, shutil

R = os.environ['R']; REPO = os.path.join(R, 'repo')
sys.path.insert(0, os.path.join(REPO, 'scripts'))
import rebuild_lean_facts as RB          # noqa: E402
RX = RB.RX

case = sys.argv[1]; cert = sys.argv[2]
k = tuple(int(x) for x in case.split('_')[1:])
lean_row = None
for r in csv.DictReader(open(RB.LEANCERTS)):
    if (int(r['u1']), int(r['u2']), int(r['u3']), int(r['u4'])) == k:
        lean_row = r; break
tasks = {}
for t in csv.DictReader(open(RX.TASKS)):
    if (int(t['u1']), int(t['u2']), int(t['u3']), int(t['u4'])) == k:
        tasks[k] = t
manifest_rows = list(csv.DictReader(open(RX.MANIFEST)))
man = {int(r['class_id']): r for r in manifest_rows}
cfg = json.load(open(RX.CFGJ)); cfg4 = json.load(open(RX.CFGJ_C4))
work = os.path.join(R, 'exc')                       # regenerate() imports sqlib from dirname(wd)/gen = $R/exc/gen
wd = tempfile.mkdtemp(prefix=case + '_', dir=work)
t0 = time.time()
task = RB.recipe(k, lean_row, tasks, manifest_rows)
res = dict(case=case, source=lean_row['lean_certificate_source'], stream=task['stream'], engine=task.get('engine'), level=task.get('level'))
try:
    res['engine_result'] = RB.regenerate(task, os.path.join(R, 'bin'), wd, cfg, cfg4, man, cert)
finally:
    shutil.rmtree(wd, ignore_errors=True)
res['regen_s'] = round(time.time() - t0, 2)
res['cert_written'] = os.path.exists(cert)
print(json.dumps(res))
sys.exit(0 if res['cert_written'] else 1)

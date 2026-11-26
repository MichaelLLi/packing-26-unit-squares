"""Task list for the reproduction of f1's exact tree checks (run in my cluster directory).

Usage: python3 mk_f1_tasks.py F1DIR TASKS.txt [--skip-done] [--class 7_10_13_18,...]
Reads f1's command files F1DIR/cmds_*.txt (lines with "certify.py ... --sel"), keeps the commands whose output file
holds a record with verdict PROVED for the same tree, and writes one command of mine per tree:
  python3 gen_f1.py F1DIR F1DIR/<spec> out_f1/<name>.jsonl --sel .. [the engine options of f1's command] --chk chk_e1
<name> is the name of f1's leaf-domain file without ".chk" (problem file, sel, piece).
Only f1's command lines and run records are read (data); the options --work and --chk of f1 are replaced by mine.
With --skip-done a tree is left out if out_f1/<name>.jsonl exists, or if it was already put in two task lists
(lists/f1_attempts.json), so that a tree whose task fails is not submitted for ever.
"""
import collections
import glob
import json
import os
import shlex
import sys

F1 = os.path.abspath(sys.argv[1]); outp = sys.argv[2]
only = sys.argv[sys.argv.index('--class') + 1].split(',') if '--class' in sys.argv else None
PASS = ('--sel', '--inside', '--restrict', '--bins', '--piece', '--maxdepth', '--maxnodes', '--maxtime')
tasks = {}; seen = 0; noproved = 0
for cf in sorted(glob.glob(os.path.join(F1, 'cmds_*.txt')), key=os.path.getmtime):
    for line in open(cf, errors='replace'):
        if 'certify.py' not in line or '--sel' not in line:
            continue
        seen += 1
        for part in line.split(';'):
            if 'certify.py' not in part:
                continue
            try:
                w = shlex.split(part)
            except ValueError:
                continue
            k = [i for i, x in enumerate(w) if x.endswith('certify.py')][0]
            if k + 2 >= len(w):
                continue
            spec, out = w[k + 1], w[k + 2]; o = {}
            j = k + 3
            while j < len(w):
                if w[j].startswith('--') and j + 1 < len(w) and not w[j + 1].startswith('--'):
                    o[w[j]] = w[j + 1]; j += 2
                else:
                    o[w[j]] = ''; j += 1
            if '--sel' not in o or '--stage2' in o or '--constraint' in o:
                continue
            recf = os.path.join(F1, out)
            if not os.path.exists(recf):
                continue
            best = None
            for ln in open(recf, errors='replace'):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                if isinstance(r, dict) and r.get('rec') == 'certify' and r.get('sel') == o.get('--sel') and (r.get('inside') or '') == o.get('--inside', '') and (r.get('restrict') or '') == o.get('--restrict', '') and (r.get('bins') or '') == o.get('--bins', '') and r.get('verdict') == 'PROVED':
                    if best is None or (r.get('chk') and not best.get('chk')):
                        best = r
            if best is None:
                noproved += 1; continue
            cls = '_'.join(map(str, best['unassigned']))
            if only and cls not in only:
                continue
            restricted = bool(o.get('--inside') or o.get('--restrict') or o.get('--bins'))
            name = os.path.basename(spec).replace('.json', '') + '_sel' + o['--sel'].replace(',', '_') + (('_' + o.get('--piece', 'piece')) if restricted else '')
            if best.get('chk') and best['chk'][:-4] != name:
                name = best['chk'][:-4]
            cmd = 'python3 gen_f1.py %s %s out_f1/%s.jsonl %s --chk chk_e1' % (F1, os.path.join(F1, spec), name, ' '.join('%s %s' % (a, o[a]) for a in PASS if a in o))
            tasks[name] = dict(cmd=cmd, cls=cls, f1_record=out, f1_cmd_file=os.path.basename(cf), f1_has_chk=bool(best.get('chk')), mtime=os.path.getmtime(recf))
os.makedirs('out_f1', exist_ok=True); os.makedirs('chk_e1', exist_ok=True)
names = sorted(tasks, key=lambda n: (tasks[n]['mtime'], n))
if '--skip-done' in sys.argv:
    attp = os.path.join('lists', 'f1_attempts.json')
    att = json.load(open(attp)) if os.path.exists(attp) else {}
    names = [n for n in names if not os.path.exists(os.path.join('out_f1', n + '.jsonl')) and att.get(n, 0) < 2]
    for n in names:
        att[n] = att.get(n, 0) + 1
    json.dump(att, open(attp, 'w'))
with open(outp, 'w') as f:
    for n in names:
        f.write(tasks[n]['cmd'] + '\n')
json.dump({n: tasks[n] for n in names}, open(outp + '.json', 'w'), indent=0)
print('command lines seen', seen, '| without a PROVED record', noproved, '| trees with a PROVED record', len(tasks), '| tasks written', len(names))
print('by class:', dict(collections.Counter(tasks[n]['cls'] for n in names)))

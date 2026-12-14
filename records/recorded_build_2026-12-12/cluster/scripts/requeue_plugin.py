"""requeue_plugin.py -- put back to pending the failed tasks whose last attempt failed only because a plugin file
was missing (lean printed `error: no such file or directory` for a lib*.so of the plugin builds).  Each requeue is
recorded in the task's note with the reason; the failed attempt and its record stay."""
import os, sys, gzip, re, sqlite3
sys.path.insert(0, os.environ['S'])
import cbq
c = cbq.connect()
rows = c.execute("SELECT id, attempts FROM tasks WHERE state='failed' AND kind IN ('exc','tmod','tcls')").fetchall()
n = 0
for tid, att in rows:
    p = os.path.join(os.environ['R'], 'attempts', re.sub(r'[^A-Za-z0-9_.-]', '_', tid), str(att), 'lean.out.gz')
    if not os.path.exists(p):
        print('SKIP (no lean output)', tid); continue
    t = gzip.open(p, 'rt', errors='replace').read()
    if 'error: no such file or directory' in t and re.search(r'lib(l3facts|l5tree)_\w+\.so', t) and len(t) < 400:
        c.execute('BEGIN IMMEDIATE')
        c.execute("UPDATE tasks SET state='pending', note=COALESCE(note,'') || ? WHERE id=? AND state='failed'",
                  (' requeued: attempt %d failed because a plugin library was missing (setup did not build the :shared facet of the top library); built by plugins_fix.sh' % att, tid))
        c.execute('COMMIT'); n += 1
        print('REQUEUED', tid, att)
    else:
        print('NOT REQUEUED (other failure)', tid, t[:200].replace('\n', ' '))
print('requeued', n)

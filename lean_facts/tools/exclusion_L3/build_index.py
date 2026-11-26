"""Incremental index of the L0 facts on this PC (agent L3).

Usage: python build_index.py [--flush]
Reads D:/square_packing/l0_facts/classes_master.txt (the classes whose fact is here and verified).
Classes that are in no chunk yet are put, 100 at a time in sorted order, into new chunk modules
Sq26Lean/Facts/L0ex_<k>.lean (a chunk never changes once written; --flush also writes the last
incomplete chunk).  Each new chunk is compiled with mk3.sh.  Then Sq26Lean/Facts/L0ex.lean
(`Sq26.Facts.L0ex.all`, `run : ExternalRun masterBoard all`, `excluded`) and L0exProbe.lean (the kernel computation of `coverOK all`,
which is `false` while classes are missing) are rewritten and compiled, and the time and memory of
both are appended to D:/square_packing/l0_facts/index.log.
State: D:/square_packing/l0_facts/index_state.json.
"""
import json, os, subprocess, sys, datetime, re

ROOT = 'D:/square_packing/lean_L3'
FACTS = 'D:/square_packing/l0_facts'
CONCL = 'ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ'
NL = chr(10)


def write(path, lines):
    with open(path, 'w', encoding='utf-8', newline=NL) as f:
        f.write(NL.join(lines) + NL)


def memrun(src, out):
    """Compile `src` with lean directly; return exit code, wall time and the peak memory of the process
    (Windows process counters read through ctypes after the process has ended)."""
    import ctypes, time
    from ctypes import wintypes
    P = ROOT + '/.lake/packages'
    lp = ';'.join([FACTS, ROOT + '/obuild2'] + ['%s/%s/.lake/build/lib/lean' % (P, d) for d in
          ('Cli', 'batteries', 'Qq', 'aesop', 'proofwidgets', 'importGraph', 'LeanSearchClient', 'plausible', 'mathlib')])
    env = dict(os.environ, LEAN_PATH=lp, LEAN_NUM_THREADS='1')
    lean = os.path.expanduser('~/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean.exe')
    tag = ROOT + '/idx_' + os.path.basename(src)[:-5]
    t0 = time.time()
    with open(tag + '.out', 'w') as fo:
        pr = subprocess.Popen([lean, '-j', '1', '-DrelaxedAutoImplicit=false', '-DmaxSynthPendingDepth=3', '-o', out, src],
                              cwd=ROOT, env=env, stdout=fo, stderr=subprocess.STDOUT)
        rc = pr.wait()

    class PMC(ctypes.Structure):
        _fields_ = [('cb', wintypes.DWORD), ('PageFaultCount', wintypes.DWORD), ('PeakWorkingSetSize', ctypes.c_size_t),
                    ('WorkingSetSize', ctypes.c_size_t), ('QuotaPeakPagedPoolUsage', ctypes.c_size_t),
                    ('QuotaPagedPoolUsage', ctypes.c_size_t), ('QuotaPeakNonPagedPoolUsage', ctypes.c_size_t),
                    ('QuotaNonPagedPoolUsage', ctypes.c_size_t), ('PagefileUsage', ctypes.c_size_t),
                    ('PeakPagefileUsage', ctypes.c_size_t)]
    c = PMC(); c.cb = ctypes.sizeof(PMC)
    psapi = ctypes.WinDLL('psapi')
    psapi.GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(PMC), wintypes.DWORD]
    ok = psapi.GetProcessMemoryInfo(int(pr._handle), ctypes.byref(c), c.cb)
    first = open(tag + '.out', errors='replace').read(160).replace(NL, ' ')
    return 'exit=%d wall_s=%.1f peakWS_MB=%d peakCommit_MB=%d%s' % (
        rc, time.time() - t0, c.PeakWorkingSetSize // 2**20 if ok else -1, c.PeakPagefileUsage // 2**20 if ok else -1,
        (' msg=' + first) if rc != 0 else '')


def main():
    os.chdir(ROOT)
    sp = FACTS + '/index_state.json'
    state = json.load(open(sp)) if os.path.exists(sp) else {'chunks': []}
    have = {n for ch in state['chunks'] for n in ch}
    cur = ['C_' + '_'.join(l.split()) for l in open(FACTS + '/classes_master.txt') if l.strip()]
    new = [n for n in cur if n not in have]
    first_new = len(state['chunks'])
    while len(new) >= 100 or ('--flush' in sys.argv and new):
        state['chunks'].append(new[:100]); new = new[100:]
    for k in range(first_new, len(state['chunks'])):
        part = state['chunks'][k]
        L = ['import Sq26Lean.Rules.Discharge'] + ['import Classes_master.' + n for n in part]
        L += ['', '/-! Chunk %d of the index of L0 facts: %d classes (written by build_index.py). -/' % (k, len(part)),
              '', 'namespace Sq26.Facts.L0ex', '', 'open SqCheck', '', 'def chunk%d : List Quad :=' % k,
              '  [' + (',' + NL + '   ').join('(%s)' % ', '.join(n[2:].split('_')) for n in part) + ']', '',
              '/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk%d`. -/' % k,
              'theorem chunk%d_run : ∀ q ∈ chunk%d, ∃ cert : Cert, classOK masterBoard q cert = true :=' % (k, k)]
        L += ['  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.%s_ex,' % n for n in part]
        L += ['  fun _ h => absurd h List.not_mem_nil' + '⟩' * len(part), '', 'end Sq26.Facts.L0ex']
        write('Sq26Lean/Facts/L0ex_%d.lean' % k, L)
    if len(state['chunks']) > first_new:
        mods = ['Sq26Lean.Facts.L0ex_%d' % k for k in range(first_new, len(state['chunks']))]
        try:
            bash = subprocess.run(['cygpath', '-w', '/usr/bin/bash'], capture_output=True, text=True).stdout.strip() or 'bash'
        except Exception:
            bash = 'bash'
        r = subprocess.run([bash, 'mk3.sh'] + mods, capture_output=True, text=True)
        bad = [l for l in r.stdout.splitlines() if 'exit' in l and 'exit 0' not in l]
        if bad or r.returncode != 0:
            print('CHUNK COMPILATION FAILED', bad, r.stdout[-400:], r.stderr[-300:]); state['chunks'] = state['chunks'][:first_new]
    json.dump(state, open(sp, 'w'))
    nch = len(state['chunks']); nfacts = sum(len(c) for c in state['chunks'])
    if nch == 0:
        print('no complete chunk yet'); return
    alls = ' ++ ('.join('chunk%d' % k for k in range(nch)) + ')' * (nch - 1)
    proof = ''.join('List.forall_mem_append.2 ⟨chunk%d_run,' % k + NL + '  ' for k in range(nch - 1))
    proof += 'chunk%d_run' % (nch - 1) + '⟩' * (nch - 1)
    write('Sq26Lean/Facts/L0ex.lean', ['import Sq26Lean.Facts.L0ex_%d' % k for k in range(nch)] +
          ['', '/-! Index of the %d L0 facts in %d chunks (written by build_index.py). -/' % (nfacts, nch), '',
           'namespace Sq26.Facts.L0ex', '', 'open SqCheck', '', 'def all : List Quad :=', '  ' + alls, '',
           '/-- The hypothesis `hrun` of `packs_26_iff_of_runs` for `ex := all`. -/',
           'theorem run : ExternalRun masterBoard all :=', '  ' + proof, '',
           'theorem excluded : ∀ q ∈ all, %s :=' % CONCL, '  master_excluded_of_facts run', '', 'end Sq26.Facts.L0ex'])
    write('Sq26Lean/Facts/L0exProbe.lean', ['import Sq26Lean.Facts.L0ex', '',
          '/-! Measurement only: the kernel evaluates the cover test on the present list.  It is `false`',
          'while classes are missing; the same computation gives `true` for a complete list. -/', '',
          'theorem Sq26.Facts.L0ex.cover_probe : Sq26.coverOK Sq26.Facts.L0ex.all = false := by decide +kernel'])
    a = memrun('Sq26Lean/Facts/L0ex.lean', 'obuild2/Sq26Lean/Facts/L0ex.olean')
    b = memrun('Sq26Lean/Facts/L0exProbe.lean', 'obuild2/Sq26Lean/Facts/L0exProbe.olean')
    size = sum(os.path.getsize(FACTS + '/Classes_master/' + n + '.olean') for ch in state['chunks'] for n in ch) / 1e9
    line = '%s facts=%d chunks=%d fact_GB=%.2f | index: %s | cover probe: %s' % (
        datetime.datetime.now().strftime('%d %b %H:%M'), nfacts, nch, size, a, b)
    open(FACTS + '/index.log', 'a', newline=NL).write(line + NL)
    print(line)


main()

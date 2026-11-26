"""gen_class_facts_split.py -- gen_class_facts.py of agent L1 (SHA-256 3e445e1091e2a7a4...) with ONE option more
(agent L5, 26 November): if the environment variable GEN_SPLIT is a number n > 0, a group of more than n
statement trees is written as several modules of at most n trees each, named <group>_p0, <group>_p1, ...,
so that their walks can run in parallel.  Groups of at most n trees keep their module and their texts byte
for byte.  Without GEN_SPLIT the output is byte for byte that of gen_class_facts.py.  The class module
names the modules that were written.  The text of gen_class_facts.py follows.

gen_class_facts.py -- all fact modules of a class closed by lemma trees (agents L5 and L1).

This is gen_shared_fact.py of agent L5, unchanged in what it writes (the group modules and the exclusion
modules are byte for byte those of gen_shared_fact.py), with one more output, the class module

    OUTDIR/TreeClass/C_a_b_c_d.lean           class data `D`, `shape` (by native_decide), `all`, `all_ex`

which imports the group and exclusion modules and SqCheck/ClassFacts.lean (no Mathlib).  Compile the group
and exclusion modules first, into a folder OUT with OUT/TreeFacts/<module>.olean, then the class module with
that folder in LEAN_PATH, to OUT/TreeClass/C_a_b_c_d.olean.  Final/S26.lean uses `TreeClass.C_a_b_c_d.all_ex`.

The text of gen_shared_fact.py follows.

gen_shared_fact.py -- fact modules for the statement trees of a class, one shared walk per group (agent L5).

usage: python3 gen_shared_fact.py DESC OUTDIR [MODULE_PREFIX]

DESC is a class description in the format of `sqclasstree` (SqClassTree.lean, agent L1):
    CLASS a b c d
    PATTERN sw fx fy m0 ... m14
    TREE k g muNum muDen <path>
    EXCL <path>
Paths are taken relative to the folder of DESC.

The statement trees are grouped by their header and restriction lines (all bytes before the line PROOF).  For
each group the script finds the longest common beginning of the proof that consists of cut lines (`C ...`) only,
and writes

    OUTDIR/split/<name>_g<j>_prefix.cert      header, PROOF, the common cuts
    OUTDIR/split/<name>_g<j>_t<i>.rest        the same header, PROOF, the other steps of tree i
    OUTDIR/TreeFacts/<name>_g<j>.lean         the fact module

The module proves `treesCheckFast tc0 items = true` by `native_decide` (one walk of the common cuts, then the
rest of every tree) and derives, for every tree, the theorem
    t<i> : treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ r<i>⟩ (pat.sel tc0.cert east north g mu) = true
by `treesCheckFast_imp`.  An exclusion tree gets a module of its own with `exclCheckFast (tcOfStr text) = true`.
The script prints one line per tree with the SHA-256 of the original file, so that the files can be compared
with the records of agent e2.  The original file is the prefix file followed by the proof lines of the rest
file; `--check` in place of OUTDIR verifies nothing more than this script already asserts.
"""
import sys, os, hashlib

NL = b'\n'


def main():
    desc = sys.argv[1]; out = sys.argv[2]; modp = sys.argv[3] if len(sys.argv) > 3 else 'TreeFacts'
    base = os.path.dirname(os.path.abspath(desc))
    cls = None; pats = []; excl = []
    for ln in open(desc):
        w = ln.split()
        if not w or w[0].startswith('#'):
            continue
        if w[0] == 'CLASS':
            cls = [int(x) for x in w[1:5]]
        elif w[0] == 'PATTERN':
            pats.append(dict(sw=w[1], fx=w[2], fy=w[3], marks=[int(x) for x in w[4:19]], trees=[]))
        elif w[0] == 'TREE':
            pats[-1]['trees'].append(dict(k=int(w[1]), g=int(w[2]), mu=(int(w[3]), int(w[4])), path=os.path.join(base, w[5])))
        elif w[0] == 'EXCL':
            excl.append(os.path.join(base, w[1]))
    name = 'C_%d_%d_%d_%d' % tuple(cls)
    os.makedirs(os.path.join(out, 'split'), exist_ok=True)
    os.makedirs(os.path.join(out, modp), exist_ok=True)
    cache = {}

    def load(path):
        if path not in cache:
            data = open(path, 'rb').read()
            lines = data.split(NL)
            h = next(i for i, x in enumerate(lines) if x.strip() == b'PROOF')
            cache[path] = (lines, h, hashlib.sha256(data).hexdigest())
        return cache[path]

    b = lambda x: 'true' if x in ('1', 1, True) else 'false'
    gi = 0
    split = int(os.environ.get('GEN_SPLIT', '0'))      # option of agent L5; 0 = the form of gen_class_facts.py
    placed = []      # (pattern, corner, group, name of the group module, number in the group, mu)
    pat_gname = {}   # pattern -> its first group module
    enames = []
    for pi, p in enumerate(pats):
        groups = {}
        for t in p['trees']:
            lines, h, sha = load(t['path'])
            groups.setdefault(NL.join(lines[:h + 1]), []).append(t)
        for head, ts_all in groups.items():
            gbase = '%s_g%d' % (name, gi); gi += 1
            parts = [ts_all] if (split <= 0 or len(ts_all) <= split) else [ts_all[q:q + split] for q in range(0, len(ts_all), split)]
            for pc, ts in enumerate(parts):
                first, h, _ = load(ts[0]['path'])
                n = 0
                while True:
                    ln = first[h + 1 + n] if h + 1 + n < len(first) else None
                    if ln is None or not ln.startswith(b'C ') or any(
                            (lambda L: h + 1 + n >= len(L) or L[h + 1 + n] != ln)(load(t['path'])[0]) for t in ts):
                        break
                    n += 1
                gname = gbase if len(parts) == 1 else '%s_p%d' % (gbase, pc)
                pre = os.path.join(out, 'split', gname + '_prefix.cert')
                open(pre, 'wb').write(NL.join(first[:h + 1 + n]) + NL)
                L = ['import SqClassTree', 'import SqCheck.TreeShareSound', '',
                     '/-! Generated by gen_shared_fact.py: class (%d,%d,%d,%d), pattern %d, %d trees with %d common cuts. -/' % (*cls, pi, len(ts), n), '',
                     'open SqCheck Sq26.Tree', '', 'namespace %s.%s' % (modp, gname), '',
                     'def pat : PatTrees := ⟨%s, %s, %s, %s, [], [], [], [], [], [], [], []⟩' % (b(p['sw']), b(p['fx']), b(p['fy']), p['marks']),
                     'def tc0 : TCert := tcOfStr (include_str "../split/%s_prefix.cert")' % gname]
                items = []; thms = []
                for ti, t in enumerate(ts):
                    lines, h2, sha = load(t['path'])
                    assert h2 == h and lines[:h + 1 + n] == first[:h + 1 + n]
                    rest = os.path.join(out, 'split', '%s_t%d.rest' % (gname, ti))
                    open(rest, 'wb').write(NL.join(first[:h + 1] + lines[h + 1 + n:]))
                    east = t['k'] in (1, 3); north = t['k'] in (2, 3)
                    sel = 'pat.sel tc0.cert %s %s %d ((%d : Rat) / %d)' % (b(east), b(north), t['g'], t['mu'][0], t['mu'][1])
                    L.append('def r%d : List TStep := (tcOfStr (include_str "../split/%s_t%d.rest")).steps' % (ti, gname, ti))
                    L.append('def s%d : Sel := %s' % (ti, sel))
                    items.append('(r%d, s%d)' % (ti, ti))
                    placed.append((pi, t['k'], t['g'], gname, ti, t['mu']))
                    pat_gname.setdefault(pi, gname)
                    thms += ['/-- corner %d, group %d: `%s` (SHA-256 %s). -/' % (t['k'], t['g'], os.path.basename(t['path']), sha),
                             'theorem t%d : treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ r%d⟩ s%d = true :=' % (ti, ti, ti),
                             '  treesCheckFast_imp shared (r%d, s%d) (by simp [items])' % (ti, ti), '']
                    print('TREE', gname, 't%d' % ti, 'k=%d g=%d' % (t['k'], t['g']), 'common', n, 'rest',
                          len([x for x in lines[h + 1 + n:] if x.strip()]), 'sha256', sha, os.path.basename(t['path']))
                L += ['', 'def items : List (List TStep × Sel) := [%s]' % ', '.join(items), '',
                      'theorem shared : treesCheckFast tc0 items = true := by', '  native_decide', ''] + thms
                L += ['end %s.%s' % (modp, gname), '']
                open(os.path.join(out, modp, gname + '.lean'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
                print('GROUP', gname, 'trees', len(ts), 'common cuts', n)
    for ei, path in enumerate(excl):
        data = open(path, 'rb').read()
        ename = '%s_x%d' % (name, ei)
        enames.append(ename)
        open(os.path.join(out, 'split', ename + '.cert'), 'wb').write(data)
        L = ['import SqClassTree', '', '/-! Generated by gen_shared_fact.py: exclusion tree `%s` of class (%d,%d,%d,%d). -/' % (os.path.basename(path), *cls), '',
             'open SqCheck Sq26.Tree', '', 'namespace %s.%s' % (modp, ename), '',
             'def tc : TCert := tcOfStr (include_str "../split/%s.cert")' % ename, '',
             'theorem ok : exclCheckFast tc = true := by', '  native_decide', '', 'end %s.%s' % (modp, ename), '']
        open(os.path.join(out, modp, ename + '.lean'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
        print('EXCL', ename, 'sha256', hashlib.sha256(data).hexdigest(), os.path.basename(path))

    class_module(out, modp, name, cls, pats, placed, pat_gname, enames)


FIELDS = {(0, 1): 'sw1', (0, 2): 'sw2', (1, 1): 'se1', (1, 2): 'se2',
          (2, 1): 'nw1', (2, 2): 'nw2', (3, 1): 'ne1', (3, 2): 'ne2'}
ORDER = ['sw1', 'sw2', 'se1', 'se2', 'nw1', 'nw2', 'ne1', 'ne2']


def class_module(out, modp, name, cls, pats, placed, pat_gname, enames):
    """The class module (agent L1): the class data built from the group modules, the shape fact, and
    the class fact assembled with the lemmas of SqCheck/ClassFacts.lean.  No Mathlib."""
    q = tuple(cls)

    def tc(g, ti):
        g = '%s.%s' % (modp, g)
        return '⟨%s.tc0.cert, %s.tc0.rhalf, %s.tc0.rbins, %s.tc0.steps ++ %s.r%d⟩' % (g, g, g, g, g, ti)

    def item(x):
        return '⟨%s, ((%d : Rat) / %d)⟩' % (tc(x[3], x[4]), x[5][0], x[5][1])

    gnames = []
    for x in placed:
        if x[3] not in gnames:
            gnames.append(x[3])
    L = ['import SqCheck.ClassFacts'] + ['import %s.%s' % (modp, g) for g in gnames + enames]
    L += ['', '/-! Generated by gen_class_facts.py: class (%d,%d,%d,%d) of the board of side 28107/5000, closed by' % q,
          'lemma trees.  `D` is the class data, `shape` the fact that walks no tree (headers, role marks,',
          'cover test), and `all` the class fact, assembled from `shape` and the facts of the group modules. -/',
          '', 'open SqCheck Sq26.Tree', '', 'namespace TreeClass.%s' % name, '']
    for pi in range(len(pats)):
        if pi not in pat_gname:
            raise SystemExit('pattern %d has no tree' % pi)
        mine = [x for x in placed if x[0] == pi]
        L += ['def full%d : PatTrees :=' % pi, '  { %s.%s.pat with' % (modp, pat_gname[pi])]
        for f in ORDER:
            its = [item(x) for x in mine if FIELDS[(x[1], x[2])] == f]
            L += ['    %s := [%s]%s' % (f, ', '.join(its), ',' if f != ORDER[-1] else ' }')]
        L += ['']
    L += ['def D : ClassData := ⟨[%s], [%s]⟩' % (', '.join('full%d' % pi for pi in range(len(pats))),
                                                 ', '.join('%s.%s.tc' % (modp, e) for e in enames)), '',
          '/-- The tests that walk no tree: headers, role marks, cover test. -/',
          'theorem shape : classShapeOK2 masterBoard (%d, %d, %d, %d) D = true := by' % q, '  native_decide', '']
    for pi in range(len(pats)):
        mine = [x for x in placed if x[0] == pi]
        L += ['theorem run%d : patTreesFastOK full%d = true :=' % (pi, pi), '  patTreesFastOK_intro']
        for kg in sorted(FIELDS):
            s = 'itemsFastOK_nil _ _ _ _'
            for x in reversed([x for x in mine if (x[1], x[2]) == kg]):
                s = 'itemsFastOK_cons (t := %s) %s.%s.t%d (%s)' % (item(x), modp, x[3], x[4], s)
            L += ['    (%s)' % s]
        L += ['']
    s = 'fun _ h => absurd h List.not_mem_nil'
    for pi in reversed(range(len(pats))):
        s = 'List.forall_mem_cons.2 ⟨run%d, %s⟩' % (pi, s)
    e = 'fun _ h => absurd h List.not_mem_nil'
    for en in reversed(enames):
        e = 'List.forall_mem_cons.2 ⟨%s.%s.ok, %s⟩' % (modp, en, e)
    L += ['theorem run : classRunFastOK D = true :=', '  classRunFastOK_intro (%s)' % s, '    (%s)' % e, '',
          '/-- **The class fact.** -/',
          'theorem all : classTreesFastOK masterBoard (%d, %d, %d, %d) D = true :=' % q,
          '  classTreesFastOK_intro shape run', '',
          '/-- The class fact without the data, for the modules that use it. -/',
          'theorem all_ex : ∃ D : ClassData, classTreesFastOK masterBoard (%d, %d, %d, %d) D = true :=' % q,
          '  ⟨D, all⟩', '', 'end TreeClass.%s' % name, '']
    os.makedirs(os.path.join(out, 'TreeClass'), exist_ok=True)
    open(os.path.join(out, 'TreeClass', name + '.lean'), 'w', encoding='utf-8', newline=chr(10)).write(chr(10).join(L))
    print('CLASS', name, 'patterns', len(pats), 'groups', len(gnames), 'exclusion trees', len(enames))


main()

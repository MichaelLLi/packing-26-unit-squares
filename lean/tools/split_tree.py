"""split_tree.py -- the modules for checking ONE statement tree in pieces (agent L5, 26 November).

usage: python3 split_tree.py SRC MODULE OUT MAXSTEPS [MODPREFIX]

SRC is a folder written by gen_class_facts.py (or gen_class_facts_split.py); MODULE is a module of ONE tree in
it, for example C_5_13_14_22_g15: the files SRC/TreeFacts/MODULE.lean, SRC/split/MODULE_prefix.cert (header,
PROOF, the first cuts) and SRC/split/MODULE_t0.rest (header, PROOF, the other steps).

The other steps are a tree: cuts, then a leaf (E or H) or a split step S followed by the two children.  The
script cuts this tree at split steps until every piece has at most MAXSTEPS steps (a subtree without a split,
or a subtree of at most MAXSTEPS steps, is a piece), and writes to OUT:

  split/MODULE_prefix.cert        copy of the prefix text
  split/MODULE_c<k>.seg           header, PROOF, the cuts of the cut node number k (if it has any)
  split/MODULE_q<k>.sub           header, PROOF, the steps of piece number k
  TreeFacts/MODULE_d.lean         data: pat, tc0, s0, the cuts c<k>, the pieces q<k>, the cut tree `skel`, the
                                  ways p<k>, and `pieces_eq : skel.pieces = [p0, ...]` by rfl
  TreeFacts/MODULE_q<k>.lean      one fact per piece: pieceCheckFast tc0 s0 p<k> = true, by native_decide
  TreeFacts/MODULE.lean           assembly, same interface as the module of gen_class_facts.py
                                  (pat, tc0, r0, s0, t0), with t0 proved by Sq26.Tree.treeSplit_imp
  MODULE.pieces.tsv               one line per piece: number, way (tile kind value side; ...), steps of its
                                  subtree, cuts on its way, and the SHA-256 of its .sub text

No certificate is changed and none is created: the texts are the lines of the original certificate, and the
script asserts that the prefix followed by the steps of the cut tree, in the order of `Skel.steps`, are the
proof lines of the original certificate.  The Lean definitions are in SqCheck/TreeSplit.lean and the theorem
in SqCheck/TreeSplitSound.lean.
"""
import sys, os, re, hashlib

NL = b'\n'
sys.setrecursionlimit(100000)


def main():
    src, mod, out, maxsteps = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
    modp = sys.argv[5] if len(sys.argv) > 5 else 'TreeFacts'
    plain = open(os.path.join(src, modp, mod + '.lean'), encoding='utf-8').read()
    assert plain.count('def r0 ') == 1 and 'def r1 ' not in plain, 'the module must hold exactly one tree'
    pat_line = [x for x in plain.split('\n') if x.startswith('def pat : PatTrees := ')]
    s0_line = [x for x in plain.split('\n') if x.startswith('def s0 : Sel := pat.sel tc0.cert ')]
    doc = [x for x in plain.split('\n') if x.startswith('/-- corner ')]
    assert len(pat_line) == 1 and len(s0_line) == 1 and len(doc) == 1
    pre = open(os.path.join(src, 'split', mod + '_prefix.cert'), 'rb').read()
    rest = open(os.path.join(src, 'split', mod + '_t0.rest'), 'rb').read()
    rl = rest.split(NL)
    h = next(i for i, x in enumerate(rl) if x.strip() == b'PROOF')
    header = rl[:h + 1]
    pl = pre.split(NL)
    assert pl[:h + 1] == header, 'the prefix and the rest have different headers'
    steps = [x for x in rl[h + 1:] if x.strip()]
    kinds = [x[:1] for x in steps]
    n = len(steps)

    # the tree: node = [start, cuts_end, split or None, child0, child1, end]
    def node(pos):
        start = pos
        while pos < n and kinds[pos] == b'C':
            pos += 1
        assert pos < n, 'the proof ends inside a node'
        if kinds[pos] in (b'E', b'H'):
            return [start, pos, None, None, None, pos + 1]
        assert kinds[pos] == b'S', steps[pos][:40]
        w = steps[pos].split()
        sp = (int(w[1]), int(w[2]), int(w[3]))
        assert len(w) == 4 and sp[1] in (0, 1, 2)
        a = node(pos + 1)
        b = node(a[5])
        return [start, pos, sp, a, b, b[5]]

    root = node(0)
    assert root[5] == n, 'steps after the end of the tree'

    cuts = []      # cut nodes: (start, cuts_end)
    pieces = []    # (start, end, way) with way = list of (cut node number, i, kind, v, side)

    def skel(nd, way):
        if nd[2] is None or nd[5] - nd[0] <= maxsteps:
            pieces.append((nd[0], nd[5], list(way)))
            return '(.piece q%d)' % (len(pieces) - 1)
        k = len(cuts); cuts.append((nd[0], nd[1]))
        i, kind, v = nd[2]
        a = skel(nd[3], way + [(k, i, kind, v, 0)])
        b = skel(nd[4], way + [(k, i, kind, v, 1)])
        return '(.node c%d %s %s %s %s %s)' % (k, lit(i), lit(kind), lit(v), a, b)

    def lit(x):
        return str(x) if x >= 0 else '(%d)' % x

    sk = skel(root, [])

    # reassembly in the order of Skel.steps
    def flat(nd):
        if nd[2] is None or nd[5] - nd[0] <= maxsteps:
            return steps[nd[0]:nd[5]]
        return steps[nd[0]:nd[1]] + [steps[nd[1]]] + flat(nd[3]) + flat(nd[4])
    assert flat(root) == steps

    os.makedirs(os.path.join(out, 'split'), exist_ok=True)
    os.makedirs(os.path.join(out, modp), exist_ok=True)
    open(os.path.join(out, 'split', mod + '_prefix.cert'), 'wb').write(pre)
    D = '%s.%s_d' % (modp, mod)
    L = ['import SqClassTree', 'import SqCheck.TreeSplit', '',
         '/-! Generated by split_tree.py (agent L5): the tree of module `%s`, cut at %d of its split steps into' % (mod, len(cuts)),
         '%d pieces of at most %d steps.  %s -/' % (len(pieces), maxsteps, doc[0].replace('/-- ', '').replace(' -/', '')), '',
         'open SqCheck Sq26.Tree', '', 'namespace ' + D, '',
         pat_line[0],
         'def tc0 : TCert := tcOfStr (include_str "../split/%s_prefix.cert")' % mod,
         s0_line[0], '']
    for k, (a, b) in enumerate(cuts):
        if b > a:
            open(os.path.join(out, 'split', '%s_c%d.seg' % (mod, k)), 'wb').write(NL.join(header + steps[a:b]) + NL)
            L.append('def c%d : List TStep := (tcOfStr (include_str "../split/%s_c%d.seg")).steps' % (k, mod, k))
        else:
            L.append('def c%d : List TStep := []' % k)
    T = ['piece\tway (tile kind value side; ...)\tsteps_of_subtree\tcuts_on_the_way\tsha256_of_sub_text']
    for k, (a, b, way) in enumerate(pieces):
        data = NL.join(header + steps[a:b]) + NL
        open(os.path.join(out, 'split', '%s_q%d.sub' % (mod, k)), 'wb').write(data)
        L.append('def q%d : List TStep := (tcOfStr (include_str "../split/%s_q%d.sub")).steps' % (k, mod, k))
        T.append('%d\t%s\t%d\t%d\t%s' % (k, '; '.join('%d %d %d %d' % w[1:] for w in way), b - a,
                                         sum(cuts[w[0]][1] - cuts[w[0]][0] for w in way), hashlib.sha256(data).hexdigest()))
    L += ['', 'def skel : Skel :=', '  ' + sk[1:-1] if sk.startswith('(') else '  ' + sk, '']
    for k, (a, b, way) in enumerate(pieces):
        L.append('def p%d : List Seg × List TStep := ([%s], q%d)' % (
            k, ', '.join('⟨c%d, %s, %s, %s, %d⟩' % (w[0], lit(w[1]), lit(w[2]), lit(w[3]), w[4]) for w in way), k))
    L += ['', 'theorem pieces_eq : skel.pieces = [%s] := rfl' % ', '.join('p%d' % k for k in range(len(pieces))), '',
          'end ' + D, '']
    open(os.path.join(out, modp, mod + '_d.lean'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
    for k in range(len(pieces)):
        Q = '%s.%s_q%d' % (modp, mod, k)
        L = ['import %s' % D, '',
             '/-! Generated by split_tree.py (agent L5): piece %d of %d of the tree of module `%s`. -/' % (k, len(pieces), mod), '',
             'open SqCheck Sq26.Tree', '', 'namespace ' + Q, '',
             'theorem ok : pieceCheckFast %s.tc0 %s.s0 %s.p%d = true := by' % (D, D, D, k), '  native_decide', '',
             'end ' + Q, '']
        open(os.path.join(out, modp, '%s_q%d.lean' % (mod, k)), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
    A = '%s.%s' % (modp, mod)
    chain = 'fun _ h => absurd h List.not_mem_nil'
    for k in reversed(range(len(pieces))):
        chain = 'List.forall_mem_cons.2 ⟨%s.%s_q%d.ok, %s⟩' % (modp, mod, k, chain)
    L = ['import SqClassTree', 'import SqCheck.TreeSplitSound', 'import ' + D] + \
        ['import %s.%s_q%d' % (modp, mod, k) for k in range(len(pieces))] + \
        ['', '/-! Generated by split_tree.py (agent L5): the tree of module `%s` checked in %d pieces.  This module has' % (mod, len(pieces)),
         'the interface of a module of gen_class_facts.py with one tree (`pat`, `tc0`, `r0`, `s0`, `t0`); `t0` follows',
         'from the facts of the piece modules by `Sq26.Tree.treeSplit_imp`. -/', '',
         'open SqCheck Sq26.Tree', '', 'namespace ' + A, '',
         'def pat : PatTrees := %s.pat' % D,
         'def tc0 : TCert := %s.tc0' % D,
         'def r0 : List TStep := %s.skel.steps' % D,
         'def s0 : Sel := %s.s0' % D, '',
         doc[0],
         'theorem t0 : treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ r0⟩ s0 = true :=',
         '  treeSplit_imp (tc0 := %s.tc0) (sel := %s.s0) (sk := %s.skel)' % (D, D, D),
         '    (by', '      rw [%s.pieces_eq]' % D, '      exact %s)' % chain, '',
         'end ' + A, '']
    open(os.path.join(out, modp, mod + '.lean'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
    open(os.path.join(out, mod + '.pieces.tsv'), 'w', newline='\n').write('\n'.join(T) + '\n')
    sizes = [b - a for a, b, _ in pieces]
    ways = [sum(cuts[w[0]][1] - cuts[w[0]][0] for w in way) for _, _, way in pieces]
    print('SPLIT %s steps=%d cut_nodes=%d pieces=%d largest_piece=%d largest_way=%d largest_piece_plus_way=%d depth=%d' % (
        mod, n, len(cuts), len(pieces), max(sizes), max(ways), max(s + w for s, w in zip(sizes, ways)), max(len(p[2]) for p in pieces)))


main()

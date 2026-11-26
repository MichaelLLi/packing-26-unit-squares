"""gen_s26.py -- write Final/S26.lean, the final theorems from the facts that exist (agent L1).

Usage:  python tools/gen_s26.py [--complete] [--open "a b c d" ...] [--no-count]
        [--treeclass-dir DIR]   folder with the compiled class modules C_a_b_c_d.olean (default
                                D:/square_packing/l5_facts/TreeClass, next to the tree facts)
        [--out NAME]            write Final/NAME.lean instead of Final/S26.lean (for tests)

The 13,755 classes of the board of side 28107/5000 fall into five lists (Sq26Lean/Class2/Assemble.lean):

  exclusion facts compiled     Sq26.Facts.L0ex.all, the index of agent L3 as compiled by
                               tools/sync_l0_index.sh (module L0Index.L0ex)
  exclusion facts remaining    Sq26.exRemaining ..., the classes of orbitReps in none of the other lists
  tree classes with a fact     the classes of the tree list whose class module is compiled
                               (D:/square_packing/l5_facts/TreeClass/C_a_b_c_d.olean; the source is
                               written by tools/gen_class_facts.py)
  tree classes remaining       the other classes of the tree list
  open classes                 given by --open (default: 5 13 14 22 and 7 15 16 19)

The tree list is D:/square_packing/l0_facts/not_in_ex.txt (agent L3: the classes without an exclusion
fact task) without the open classes.  Final/S26.lean states

  theorem packs_26_iff (hex) (htree) (hopen) : forall L, Packs 26 L <-> U <= L
  theorem s26 (hex) (htree) (hopen) : sInf {L | Packs 26 L} = U

with one hypothesis for each list that is not empty: `hex` (a run of the certificate checker on the
remaining exclusion classes), `htree` (a run of the class checker for trees on the remaining tree
classes), `hopen` (the class statement for the open classes).  A hypothesis disappears when its list
is empty.  With --complete (every exclusion class has its fact) `hex` is replaced by the cover test
of the lists, evaluated in the kernel.  Compile with  bash tools/mk_ext.sh Final/S26.lean .
"""
import os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NOT_IN_EX = 'D:/square_packing/l0_facts/not_in_ex.txt'


def quad(q):
    return '(%d, %d, %d, %d)' % q


def main():
    args = sys.argv[1:]
    complete = '--complete' in args
    count = '--no-count' not in args
    tcdir = 'D:/square_packing/l5_facts/TreeClass'
    outname = 'S26'
    opens = []
    i = 0
    while i < len(args):
        if args[i] == '--open':
            opens.append(tuple(int(x) for x in args[i + 1].split()))
            i += 2
        elif args[i] == '--treeclass-dir':
            tcdir = args[i + 1]
            i += 2
        elif args[i] == '--out':
            outname = args[i + 1]
            i += 2
        else:
            i += 1
    if not opens and '--no-open' not in args:
        opens = [(5, 13, 14, 22), (7, 15, 16, 19)]
    tree = []
    for line in open(NOT_IN_EX, encoding='utf-8'):
        t = line.split('#')[0].split()
        if len(t) == 5:
            tree.append(tuple(int(x) for x in t[1:5]))
    for q in opens:
        assert q in tree, 'open class %s is not in not_in_ex.txt' % (q,)
    tree = [q for q in tree if q not in opens]
    done = [q for q in tree if os.path.exists(os.path.join(tcdir, 'C_%d_%d_%d_%d.olean' % q))]
    rem = [q for q in tree if q not in done]

    L = ['import Sq26Lean.Class2.Assemble', 'import L0Index.L0ex']
    L += ['import TreeClass.C_%d_%d_%d_%d' % q for q in done]
    L += ['', '/-!',
          'The smallest square that contains 26 unit squares: the final theorems from the facts that exist.',
          'Written by tools/gen_s26.py; do not edit.  Compile with `bash tools/mk_ext.sh Final/S26.lean`.',
          '',
          '`U = (7 + 3 √2) / 2`.  The classes of the board of side 28107/5000 are the 13,755 entries of',
          '`Sq26.orbitReps`.  At the time of writing:',
          '',
          '* exclusion facts compiled: the classes of `Sq26.Facts.L0ex.all` (index of agent L3);',
          '* exclusion facts not yet compiled: %s;' % ('none' if complete else 'the classes of `S26.exRemaining`'),
          '* tree classes with a compiled class fact: %d;' % len(done),
          '* tree classes without one: %d (`S26.treeRemaining`);' % len(rem),
          '* open classes: %d (`S26.openClasses`).' % len(opens),
          '',
          'Each hypothesis of `packs_26_iff` and `s26` is what remains for one of these lists; a hypothesis',
          'is absent when its list is empty.  With all facts compiled, `#print axioms s26` shows `propext`,',
          '`Classical.choice`, `Quot.sound` and one axiom `..._native.native_decide.ax_1_1` per fact.',
          '-/', '', 'namespace S26', '', 'open Sq26 SqCheck Sq26.Tree', '']
    L += ['/-- The classes closed by lemma trees whose class fact is compiled. -/',
          'def treeDone : List Quad :=',
          '  ' + ''.join('[%s] ++ (' % quad(q) for q in done) + '[]' + ')' * len(done), '',
          'theorem treeDone_run : ExternalTreeRun2 masterBoard treeDone :=',
          '  ' + ''.join('(ExternalTreeRun2.of_fast TreeClass.C_%d_%d_%d_%d.all_ex).append (' % q for q in done)
          + 'ExternalTreeRun2.nil _' + ')' * len(done), '']
    L += ['/-- The classes closed by lemma trees outside Lean whose class fact is not compiled yet. -/',
          'def treeRemaining : List Quad :=']
    rows = [', '.join(quad(q) for q in rem[i:i + 6]) for i in range(0, len(rem), 6)]
    L += ['  [' + (',\n   '.join(rows)) + ']', '']
    L += ['/-- The classes that are not closed. -/',
          'def openClasses : List Quad := [%s]' % ', '.join(quad(q) for q in opens), '']
    if not complete:
        L += ['/-- The exclusion classes without a compiled fact: the classes of `orbitReps` that are neither in',
              'the index of compiled exclusion facts nor in one of the three lists above. -/',
              'abbrev exRemaining : List Quad :=',
              '  Sq26.exRemaining Facts.L0ex.all (treeDone ++ treeRemaining ++ openClasses)', '']
    L += ['end S26', '', 'open Sq26 SqCheck Sq26.Tree', '']
    hyps = []
    if not complete:
        hyps.append('(hex : ExternalRun masterBoard S26.exRemaining)')
    if rem:
        hyps.append('(htree : ExternalTreeRun2 masterBoard S26.treeRemaining)')
    if opens:
        hyps.append('(hopen : ∀ q ∈ S26.openClasses, MasterSideGE q)')
    htree = 'htree' if rem else '(ExternalTreeRun2.nil _)'
    hopen = 'hopen' if opens else '(fun _ h => absurd h List.not_mem_nil)'
    names = ' '.join(h.split()[0][1:] for h in hyps)
    sig = ''.join('\n    ' + h for h in hyps)
    L += ['/-- **26 unit squares fit in a square of side `L` exactly when `U ≤ L`.** -/',
          'theorem packs_26_iff%s :' % sig,
          '    ∀ L : ℝ, Packs 26 L ↔ U ≤ L :=']
    if complete:
        L += ['  packs_26_iff_of_complete Facts.L0ex.all S26.treeDone S26.treeRemaining S26.openClasses',
              '    (by decide +kernel) Facts.L0ex.run S26.treeDone_run %s %s' % (htree, hopen)]
    else:
        L += ['  packs_26_iff_of_facts Facts.L0ex.all S26.treeDone S26.treeRemaining S26.openClasses',
              '    Facts.L0ex.run S26.treeDone_run hex %s %s' % (htree, hopen)]
    L += ['', '/-- **The side of the smallest square that contains 26 unit squares is `(7 + 3 √2) / 2`.** -/',
          'theorem s26%s :' % sig,
          '    sInf {L : ℝ | Packs 26 L} = U :=',
          '  sInf_packs_26_of_iff (_root_.packs_26_iff%s)' % ((' ' + names) if names else ''), '',
          '#check @_root_.packs_26_iff', '#check @s26', '#print axioms s26', '']
    if count:
        L += ['-- the sizes of the lists',
              '#eval (Facts.L0ex.all.length, S26.treeDone.length, S26.treeRemaining.length, S26.openClasses.length)']
        if not complete:
            L += ['#eval S26.exRemaining.length']
        L += ['']
    os.makedirs(os.path.join(ROOT, 'Final'), exist_ok=True)
    open(os.path.join(ROOT, 'Final', outname + '.lean'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
    print('wrote Final/%s.lean: tree classes done %d, remaining %d, open %d, exclusion side %s'
          % (outname, len(done), len(rem), len(opens), 'complete' if complete else 'with hypothesis hex'))


main()

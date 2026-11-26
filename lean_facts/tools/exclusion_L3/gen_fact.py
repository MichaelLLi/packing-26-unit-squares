"""Form (i): write the Lean module that proves one checked fact by `native_decide` (agent L3).

Kinds of fact (the table KINDS below; a second kind, a tree certificate of agent L5 for one corner
and group, is added by one more entry: its Boolean, its arguments and its module name):

  class BOARD a b c d CERT      proves  SqCheck.classOKStr <board> (a, b, c, d) <text of CERT> = true
                                and  ∃ cert, SqCheck.classOK <board> (a, b, c, d) cert = true
                                BOARD: master | rows560 | rows565  (boards of SqCheck/Boards.lean)

Usage: python gen_fact.py class BOARD a b c d path/to/certificate.cert [outdir]
The module is written to <outdir>/Classes_<BOARD>/C_<a>_<b>_<c>_<d>.lean (outdir defaults to the
current directory, which must be the root of the Lean project).  It imports only `SqClass` (Lean
core), so compiling it needs no Mathlib.  The certificate (decompressed text) is embedded by
`include_str`; the path written into the module is relative to the module.
"""
import os, sys, hashlib

BOARDS = {'master': 'masterBoard', 'rows560': 'rowBoard560', 'rows565': 'board565'}


def sha_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for blk in iter(lambda: f.read(1 << 20), b''):
            h.update(blk)
    return h.hexdigest()


def gen_class(args):
    board = args[0]; q = [int(x) for x in args[1:5]]; cert = os.path.abspath(args[5])
    out = os.path.abspath(args[6] if len(args) > 6 else '.')
    if board not in BOARDS:
        raise SystemExit('unknown board ' + board)
    ns = 'Classes_' + board
    d = os.path.join(out, ns); os.makedirs(d, exist_ok=True)
    name = 'C_%d_%d_%d_%d' % tuple(q)
    rel = os.path.relpath(cert, d).replace(os.sep, '/')
    lines = [
        'import SqClass',
        '',
        '/-! Class (%d, %d, %d, %d) of the board `%s`.  Certificate file: SHA-256 %s.'
        % (q[0], q[1], q[2], q[3], board, sha_file(cert)),
        '`%s` is the fact on the text of the file; `%s_ex` says the same without the text'
        % (name, name),
        '(some certificate passes `classOK`), so that modules that use it do not repeat the text. -/',
        '',
        'namespace SqCheck.%s' % ns,
        '',
        'private theorem ex_of_str_%s {b : Board} {q : Nat × Nat × Nat × Nat} {s : String}' % name,
        '    (h : classOKStr b q s = true) : ∃ cert : Cert, classOK b q cert = true := by',
        '  unfold classOKStr at h',
        '  split at h',
        '  · exact ⟨_, h⟩',
        '  · cases h',
        '',
        'theorem %s :' % name,
        '    classOKStr %s (%d, %d, %d, %d) (include_str "%s") = true := by'
        % (BOARDS[board], q[0], q[1], q[2], q[3], rel),
        '  native_decide',
        '',
        'theorem %s_ex : ∃ cert : Cert, classOK %s (%d, %d, %d, %d) cert = true :='
        % (name, BOARDS[board], q[0], q[1], q[2], q[3]),
        '  ex_of_str_%s %s' % (name, name),
        '',
        'end SqCheck.%s' % ns,
        '',
    ]
    path = os.path.join(d, name + '.lean')
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(lines))
    return path


KINDS = {'class': gen_class}

if __name__ == '__main__':
    if len(sys.argv) < 3 or sys.argv[1] not in KINDS:
        print(__doc__); sys.exit(2)
    print(KINDS[sys.argv[1]](sys.argv[2:]))

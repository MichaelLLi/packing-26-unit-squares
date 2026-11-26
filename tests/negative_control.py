"""Negative-control test: every checker of record must accept one valid certificate and refuse the mutants.

Usage:  python tests/negative_control.py [--e1check PATH] [--sqcheck PATH] [--checker-fast PATH] [--skip-python-accept]

Certificates (all in tests/certificates, hashes in tests/certificates/TABLE.md):
  accepted  mutants/base_class_6_8_16_22.cert.gz   case (6,8,16,22) of board 1113/200, recorded SHA-256 e6f2a318...
  mutants   mutants/d01, d10, d13, d17              single changes of the accepted certificate (mutants/damaged.txt)
            splitset/memo_split.cert, k0_false.cert false certificates with a split (splitset/EXPECTED.txt)
            mutants/d23 is a valid variant (control against refusing too much) and must be accepted.
            mutants/d04 and d05 lower one cut constant by one unit; the engine leaves a margin of about 108 units, so both
            are still valid certificates (lean/checker_author_NOTES.md, Section 7.2); they are not used as mutants here.
Checkers:
  checker.py   exclusion/checker.py, the reference checker (pure Python, exact rationals)
  e1check      the independent checker, built from independent_check/e1check.cpp (path by --e1check or build/bin);
               a binary that does not start (missing library) is reported as NOT STARTED
  sqcheck      the Lean checker (SqCheck/ in lean/); used only if a built binary is given by --sqcheck or SQCHECK
  checker_fast run for information only: it is not a checker of record for certificates with a split
The test exits with 0 only if every checker of record gives the expected verdict on every file.
"""
import os, sys, gzip, hashlib, subprocess, tempfile, time, argparse

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
CERTS = os.path.join(HERE, 'certificates')
CFG = os.path.join(REPO, 'independent_check', 'cfg', 'n26rows_1113_200.txt')
BASE_SHA = 'e6f2a31818a532db36669d1811e2ca1c73913107ad605436346ba61ad0bd9121'

FILES = [  # (stored path, unowned set, expected verdict)
    ('mutants/base_class_6_8_16_22.cert.gz', '6,8,16,22', 'ACCEPT'),
    ('mutants/d23_empty_piece_valid.cert.gz', '6,8,16,22', 'ACCEPT'),
    ('mutants/d01_core_C_minus1024.cert.gz', '6,8,16,22', 'REJECT'),
    ('mutants/d10_leaf_deleted.cert.gz', '6,8,16,22', 'REJECT'),
    ('mutants/d13_pair_partner_changed.cert.gz', '6,8,16,22', 'REJECT'),
    ('mutants/d17_rho_half.cert.gz', '6,8,16,22', 'REJECT'),
    ('splitset/memo_split.cert', '0,1,13,19', 'REJECT'),
    ('splitset/k0_false.cert', '6,8,16,22', 'REJECT'),
]


def unpack(stored, tmp):
    p = os.path.join(CERTS, stored)
    b = gzip.open(p).read() if p.endswith('.gz') else open(p, 'rb').read()
    out = os.path.join(tmp, os.path.basename(stored).replace('.gz', ''))
    open(out, 'wb').write(b)
    return out, hashlib.sha256(b).hexdigest()


def run(cmd, timeout=3600):
    t0 = time.time()
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        if (r.returncode & 0xffffffff) >= 0xC0000000:
            return 'NONE', 'NOT STARTED (Windows status 0x%08x)' % (r.returncode & 0xffffffff), time.time() - t0
        lines = [l for l in (r.stdout + '\n' + r.stderr).strip().splitlines() if l.strip()]
        out = [l for l in lines if l.startswith(('ACCEPT', 'REJECT'))]
        last = out[-1] if out else (lines[-1] if lines else '(no output)')
    except subprocess.TimeoutExpired:
        last = '(timeout)'
    w = last.split()
    return (w[0] if w and w[0] in ('ACCEPT', 'REJECT') else 'NONE'), last[:150], time.time() - t0


def find(path, *cands):
    for c in (path,) + cands:
        if c and os.path.isfile(c):
            return c
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--e1check'); ap.add_argument('--sqcheck', default=os.environ.get('SQCHECK'))
    ap.add_argument('--checker-fast'); ap.add_argument('--skip-python-accept', action='store_true')
    a = ap.parse_args()
    exe = '.exe' if os.name == 'nt' else ''
    e1 = find(a.e1check, os.path.join(REPO, 'build', 'bin', 'e1check' + exe))
    fast = find(a.checker_fast, os.path.join(REPO, 'build', 'bin', 'checker_fast' + exe))
    checkers = [('checker.py', lambda f, u: [sys.executable, os.path.join(REPO, 'exclusion', 'checker.py'), f], True)]
    if e1:
        checkers.append(('e1check', lambda f, u: [e1, CFG, f, u], True))
    else:
        print('e1check: no binary given (build it with g++ -O2 -std=c++17 -o build/bin/e1check independent_check/e1check.cpp -lgmp)')
    if a.sqcheck and os.path.isfile(a.sqcheck):
        checkers.append(('sqcheck', lambda f, u: [a.sqcheck, '--fast', f], True))
    else:
        print('sqcheck: no built binary given; the Lean checker is not run (this test does not build it)')
    if fast:
        checkers.append(('checker_fast (information only)', lambda f, u: [fast, f], False))
    ok = True
    with tempfile.TemporaryDirectory() as tmp:
        for stored, u, want in FILES:
            f, h = unpack(stored, tmp)
            note = ' (recorded hash: %s)' % ('equal' if h == BASE_SHA else 'DIFFERENT') if 'base_' in stored else ''
            print('\n%s  sha256=%s  expected %s%s' % (stored, h, want, note))
            for name, cmd, of_record in checkers:
                if name == 'checker.py' and want == 'ACCEPT' and a.skip_python_accept:
                    print('  %-32s skipped (--skip-python-accept)' % name); continue
                v, last, sec = run(cmd(f, u))
                last = last.replace(tmp, '<tmp>').replace(tmp.replace(os.sep, '/'), '<tmp>')
                good = (v == want)
                flag = 'as expected' if good else ('UNEXPECTED' if of_record else 'differs (known defect)' )
                if of_record and not good:
                    ok = False
                print('  %-32s %-6s %7.1f s  %s | %s' % (name, v, sec, flag, last))
    print('\nRESULT: %s' % ('every checker of record gave the expected verdict on every file' if ok else 'FAILURE'))
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()

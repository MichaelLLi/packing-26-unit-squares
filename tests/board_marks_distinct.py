"""Check the board files that e1check and e1check2 read: 30 pairwise distinct marks, equal to data/boards.json.

Usage: python tests/board_marks_distinct.py

e1check and e1check2 take L, RHO, N and the marks from the board file given on their command line
(independent_check/cfg/n26*.txt) and do not themselves test that the marks are pairwise distinct; a certificate
counts only if its header equals the board file (docs/SPEC.md, Section 9, item 6). This test reads the four board
files of the claims as exact fractions and checks, for each, that it has 30 marks, that the marks are pairwise
distinct, and that L, RHO, N and the marks, in order, equal the board of data/boards.json. A control then repeats
one mark in a copy of each board in memory and checks that the test reports it. Standard library only.
"""
import json
import os
import sys
from fractions import Fraction as Fr

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BOARD_FILES = {'1113_200': 'n26rows_1113_200.txt', '279_50': 'n26rows_279_50.txt', '28_5': 'n26rows_28_5.txt',
               '28107_5000': 'n26master_56214_10000.txt'}


def read_board_file(path):
    """The parser follows load_config of independent_check/e1check.cpp: lines L, RHO, N, MARKS k, then k marks."""
    b = dict(marks=[])
    lines = [ln.split() for ln in open(path) if ln.strip()]
    i = 0
    while i < len(lines):
        t = lines[i]
        if t[0] in ('L', 'RHO', 'N') and len(t) == 2:
            b[t[0]] = Fr(t[1])
        elif t[0] == 'MARKS' and len(t) == 2:
            k = int(t[1])
            b['marks'] = [(Fr(x), Fr(y)) for x, y in lines[i + 1:i + 1 + k]]
            if len(b['marks']) != k:
                raise ValueError('%s: %d marks announced, %d read' % (path, k, len(b['marks'])))
            i += k
        else:
            raise ValueError('%s: unexpected line %s' % (path, ' '.join(t)))
        i += 1
    return b


def problems(b, ref):
    """List of problems of one board file against its board in data/boards.json (empty if none)."""
    out = []
    marks = b['marks']
    if len(marks) != 30:
        out.append('%d marks, not 30' % len(marks))
    seen = {}
    for j, m in enumerate(marks):
        if m in seen:
            out.append('marks %d and %d are equal: (%s, %s)' % (seen[m], j, m[0], m[1]))
        seen.setdefault(m, j)
    if b.get('L') != Fr(ref['side']) or b.get('RHO') != Fr(ref['rho']) or b.get('N') != ref['n']:
        out.append('L, RHO or N differ from data/boards.json')
    if marks != [(Fr(x), Fr(y)) for x, y in ref['marks']]:
        out.append('marks differ from data/boards.json')
    return out


def main():
    boards = json.load(open(os.path.join(REPO, 'data', 'boards.json')))
    bad = 0
    for name, fn in BOARD_FILES.items():
        path = os.path.join(REPO, 'independent_check', 'cfg', fn)
        b = read_board_file(path)
        p = problems(b, boards[name])
        bad += len(p)
        print('%-28s board %-10s marks %d  pairwise distinct %s  equal to data/boards.json %s  %s' % (
            fn, name, len(b['marks']), len(set(b['marks'])) == len(b['marks']), not any('differ' in x for x in p), '; '.join(p) or 'OK'))
        # control: mark 1 replaced by mark 0 in a copy; the repetition must be reported
        c = dict(b, marks=[b['marks'][0], b['marks'][0]] + b['marks'][2:])
        if not any('are equal' in x for x in problems(c, boards[name])):
            print('control failed: a repeated mark in a copy of %s was not reported' % fn)
            bad += 1
    if bad == 0:
        print('BOARD_MARKS_DISTINCT PASS: %d board files, 0 problems; the control with a repeated mark was reported for each file' % len(BOARD_FILES))
    else:
        print('BOARD_MARKS_DISTINCT FAIL: %d problems' % bad)
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()

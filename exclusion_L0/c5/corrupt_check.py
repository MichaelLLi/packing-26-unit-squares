"""Checker control (written by agent c3, copied by agent c5 with the checker path of c5lib): corrupted copies of accepted certificates must be rejected.

Usage: python corrupt_check.py out.jsonl cert [cert ...]

For each certificate file four corrupted copies are written, one per kind of corruption of c1's
xcheck.py (0: a cut moved 0.05 deeper, 1: a cut reversed, 2: a cut replaced by "empty the polygon",
3: wrong reason data).  Kinds 0 and 2 act on a cut in the first 3 per cent of the proof (the checker
then stops early), kinds 1 and 3 on a cut drawn anywhere.  The unmodified file is checked as well.
One line per run of c1's checker_fast is appended to out.jsonl: file, kind, line number, verdict, seconds.
"""
import os, sys, json, random, subprocess, time, hashlib
import c5lib


def mutate_line(line, kind):
    w = line.split()
    if kind == 0:
        w[5] = str(int(w[5]) - int(0.05 * 1024 * (int(w[3]) ** 2 + int(w[4]) ** 2) ** 0.5))
    elif kind == 1:
        w[3], w[4], w[5] = str(-int(w[3])), str(-int(w[4])), str(-int(w[5]))
    elif kind == 2:
        w[3], w[4], w[5] = '0', '0', '-1'
    else:
        if w[6] == '0': w[7] = str((int(w[7]) + 2) % 4)
        elif w[6] == '1': w[8] = str((int(w[8]) + 2) % 4)
        elif w[6] == '2': w[6] = '0'; w[7] = '0'
        else: w[7] = str(int(w[7]) + 1 if int(w[7]) == 0 else int(w[7]) - 1)
    return ' '.join(w)


def run(path):
    t0 = time.time()
    o = subprocess.run([c5lib.FAST, path], capture_output=True, text=True).stdout
    v = ([ln.split()[0] for ln in o.splitlines() if ln.split() and ln.split()[0] in ('ACCEPT', 'REJECT')] or ['ERROR'])[0]
    return v, round(time.time() - t0, 1), o.strip()[:200]


outp = sys.argv[1]
rng = random.Random(2026)
with open(outp, 'a') as out:
    for path in sys.argv[2:]:
        lines = open(path).read().split('\n')
        k0 = lines.index('PROOF') + 1
        cuts = [k for k in range(k0, len(lines)) if lines[k].startswith('C ') and ' 0 0 -1 ' not in lines[k]]
        early = cuts[:max(10, len(cuts) * 3 // 100)]
        v, sec, txt = run(path)
        out.write(json.dumps(dict(file=os.path.basename(path), kind='unmodified', verdict=v, seconds=sec, cuts=len(cuts))) + '\n'); out.flush()
        for kind in range(4):
            k = rng.choice(early if kind in (0, 2) else cuts)
            mut = list(lines); mut[k] = mutate_line(lines[k], kind)
            mp = path + '.mut%d' % kind
            open(mp, 'w', newline='\n').write('\n'.join(mut))
            v, sec, txt = run(mp)
            os.remove(mp)
            out.write(json.dumps(dict(file=os.path.basename(path), kind=kind, line=k - k0, original=lines[k], corrupted=mut[k], verdict=v, seconds=sec, checker=txt)) + '\n'); out.flush()

"""Negative controls: mutate accepted certificates and record the verdict of e1check (and of c1's checker binary,
run as a black box, for comparison).

Usage: python controls_neg.py CFG.txt OUT.json CERT:U [CERT:U ...] [--n 8] [--seed 1] [--c1 path_to_checker_fast]

Mutation classes.  "must": the mutant cannot be a valid certificate of the class, whatever the geometry
(header differs from the configuration, tree not consumed exactly).  "likely": the mutant changes a step so much
that the step, or a later one, should fail, but acceptance is not logically excluded.  "may": small change,
acceptance is plausible.  "benign": the mutant is still a valid certificate (control against over-rejection).
"""
import os, sys, json, random, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CHECK = os.path.join(HERE, 'e1check.exe' if os.name == 'nt' else 'e1check')


def split_cert(path):
    lines = open(path).read().replace('\r\n', '\n').split('\n')
    while lines and lines[-1] == '':
        lines.pop()
    p = lines.index('PROOF')
    return lines[:p + 1], lines[p + 1:]


def mutants(head, proof, U, rng, n):
    out = []          # (name, kind, head, proof, U)
    def H(name, kind, h, u=None):
        out.append((name, kind, h, proof, u or U))
    def P(name, kind, pr):
        out.append((name, kind, head, pr, U))
    nm = int(head[2].split()[1])
    gi = [i for i, l in enumerate(head) if l.startswith('GRID')][0]
    ti = [i for i, l in enumerate(head) if l.startswith('TILES')][0]
    ai = ti + 1
    tiles = head[ti].split()[2:]; assigned = head[ai].split()[2:]
    K = int(head[gi].split()[1]) - 1
    # ---- header
    h = list(head); num, den = h[0].split()[1].split('/'); h[0] = 'L %d/%d' % (int(num) * 10 + 1, int(den) * 10); H('header L + 1/2000', 'must', h)
    h = list(head); h[1] = 'RHO 49999/100000'; H('header RHO changed', 'must', h)
    for _ in range(2):
        h = list(head); k = 3 + rng.randrange(nm); x, y = h[k].split(); a, b = x.split('/'); h[k] = '%d/%d %s' % (int(a) * 1000 + int(b), int(b) * 1000, y); H('header mark x + 1/1000', 'must', h)
    for _ in range(n):
        h = list(head); t = list(tiles); i, j = rng.sample(range(len(t)), 2); t[i], t[j] = t[j], t[i]; h[ti] = 'TILES %d %s' % (len(t), ' '.join(t)); H('header TILES two entries swapped', 'likely', h)
    h = list(head); h[ai] = 'ASSIGNED %d %s' % (len(assigned) - 1, ' '.join(assigned[:-1])); H('header ASSIGNED one mark removed', 'must', h)
    h = list(head); t = list(tiles); t[rng.randrange(len(t))] = str(U[0]); h[ti] = 'TILES %d %s' % (len(t), ' '.join(t)); h[ai] = 'ASSIGNED %d %s' % (len(t), ' '.join(t)); H('header tile replaced by an unassigned mark', 'must', h)
    h = list(head); h[ai] = 'ASSIGNED %d %s' % (len(assigned) + 1, ' '.join(assigned + [str(U[0])])); H('header ASSIGNED with an unassigned mark added', 'must', h)
    for _ in range(n):
        h = list(head); k = gi + 2 + rng.randrange(K - 1); p, q = h[k].split(); h[k] = '%d %s' % (int(p) + 3, q); H('header grid breakpoint + 3/4096', 'likely', h)
    U2 = list(U); U2[0] = [m for m in range(nm) if m not in U][0]; H('class U given to the checker differs', 'must', list(head), sorted(U2))
    # ---- tree
    cuts = [i for i, l in enumerate(proof) if l.startswith('C ')]
    leaves = [i for i, l in enumerate(proof) if l.startswith('E ')]
    splits = [i for i, l in enumerate(proof) if l.startswith('S ')]
    P('last leaf deleted', 'must', proof[:leaves[-1]] + proof[leaves[-1] + 1:])
    P('proof truncated at one half', 'must', proof[:len(proof) // 2])
    P('one cut appended after the tree', 'must', proof + [proof[cuts[0]]])
    def pick(pred=lambda w: True):
        for _ in range(10000):
            i = rng.choice(cuts); w = proof[i].split()
            if pred(w):
                return i, w
        return None, None
    def rep(i, w):
        return proof[:i] + [' '.join(map(str, w))] + proof[i + 1:]
    for _ in range(n):
        i, w = pick(); P('one cut deleted', 'may', proof[:i] + proof[i + 1:])
        i, w = pick(); P('one cut duplicated', 'benign', proof[:i + 1] + [proof[i]] + proof[i + 1:])
        i, w = pick(); r = w[6]; w[6] = rng.choice([x for x in '0124' if x != r])
        if w[6] in '01':
            w[7 if w[6] == '0' else 8] = str(rng.randrange(4))
        P('reason code changed', 'likely', rep(i, w))
        i, w = pick(lambda w: w[6] == '0'); w[7] = str((int(w[7]) + 1 + rng.randrange(3)) % 4); P('reason 0: axis changed', 'likely', rep(i, w))
        i, w = pick(lambda w: w[6] == '1'); w[7] = str(rng.choice([m for m in range(nm) if m != int(w[7])])); P('reason 1: nearer mark changed', 'likely', rep(i, w))
        i, w = pick(lambda w: w[6] == '1'); w[8] = str((int(w[8]) + 1 + rng.randrange(3)) % 4); P('reason 1: axis changed', 'likely', rep(i, w))
        i, w = pick(lambda w: w[6] == '2'); w[7] = str(rng.choice([m for m in assigned if m != w[7]])); P('reason 2: assigned mark changed', 'likely', rep(i, w))
        i, w = pick(lambda w: w[6] == '2'); w[7] = str(U[rng.randrange(len(U))]); P('reason 2: mark replaced by an unassigned mark', 'must', rep(i, w))
        i, w = pick(lambda w: w[6] == '2'); w[7] = tiles[int(w[1])]; P('reason 2: mark replaced by the mark of the tile', 'must', rep(i, w))
        i, w = pick(lambda w: w[6] == '4'); w[7] = str(rng.choice([j for j in range(len(tiles)) if j != int(w[7]) and j != int(w[1])])); P('reason 4: partner tile changed', 'likely', rep(i, w))
        i, w = pick(lambda w: w[6] == '4'); w[7] = w[1]; P('reason 4: tile paired with itself', 'must', rep(i, w))
        i, w = pick(); w[5] = str(int(w[5]) - 2 ** 26); P('cut constant C - 2^26 (removes 1/16 more)', 'likely', rep(i, w))
        i, w = pick(); w[5] = str(int(w[5]) - 2 ** 16); P('cut constant C - 2^16 (removes 6e-5 more)', 'may', rep(i, w))
        i, w = pick(); w[5] = str(int(w[5]) - 2 ** 10); P('cut constant C - 2^10 (removes 1e-6 more)', 'may', rep(i, w))
        i, w = pick(); w[3], w[4], w[5] = str(-int(w[3])), str(-int(w[4])), str(-int(w[5])); P('cut half-plane reversed', 'likely', rep(i, w))
        i, w = pick(); a = int(w[2]); w[2] = str(a + 1 if a + 1 < K else a - 1); P('cut bin index changed by one', 'likely', rep(i, w))
        i, w = pick(); w[1] = str(rng.choice([j for j in range(len(tiles)) if j != int(w[1])])); P('cut tile index changed', 'likely', rep(i, w))
        i, w = pick(); w[3] = str(int(w[3]) + 2 ** 14); P('cut coefficient A + 2^14', 'may', rep(i, w))
        i, w = pick(); w[6] = '3'; P('reason code 3 (not implemented here)', 'must', rep(i, w))
        i, w = pick(); w[3] = '0'; w[4] = '0'; w[5] = '5'; P('cut with A = B = 0 and C >= 0', 'must', rep(i, w))
        i, w = pick(); w[3] = '0'; w[4] = '0'; w[5] = '-1'; P('cut replaced by removal of the whole polygon', 'likely', rep(i, w))
    k = leaves[-1]; w = proof[k].split(); w[1] = str((int(w[1]) + 1) % len(tiles)); P('last leaf names another tile', 'likely', proof[:k] + [' '.join(w)] + proof[k + 1:])
    P('leaf replaced by leaf M', 'must', proof[:k] + ['M 0 1 0 0'] + proof[k + 1:])
    P('forced-point step inserted', 'must', proof[:cuts[len(cuts) // 2]] + ['G 0 1 0 0'] + proof[cuts[len(cuts) // 2]:])
    for s in splits:
        w = proof[s].split()
        if w[2] in '01':
            w2 = list(w); w2[3] = str(int(w[3]) + 64); P('split value + 1/16', 'likely', proof[:s] + [' '.join(w2)] + proof[s + 1:])
            w2 = list(w); w2[3] = str(int(w[3]) - 64); P('split value - 1/16', 'likely', proof[:s] + [' '.join(w2)] + proof[s + 1:])
            w2 = list(w); w2[2] = '1' if w[2] == '0' else '0'; P('split axis changed', 'likely', proof[:s] + [' '.join(w2)] + proof[s + 1:])
        else:
            w2 = list(w); w2[3] = str(int(w[3]) + 2); P('bin split value + 2', 'likely', proof[:s] + [' '.join(w2)] + proof[s + 1:])
            w2 = list(w); w2[3] = str(max(0, int(w[3]) - 2)); P('bin split value - 2', 'likely', proof[:s] + [' '.join(w2)] + proof[s + 1:])
        w2 = list(w); w2[1] = str((int(w[1]) + 1) % len(tiles)); P('split tile changed', 'likely', proof[:s] + [' '.join(w2)] + proof[s + 1:])
        P('split line deleted', 'must', proof[:s] + proof[s + 1:])
    if splits:
        # drop the second child of the first split: find the end of the first child (balanced leaves/splits)
        s = splits[0]; need = 1; k = s + 1
        while need > 0:
            if proof[k].startswith('S '): need += 1
            elif proof[k].startswith('E '): need -= 1
            k += 1
        P('second child of the first split dropped', 'must', proof[:k])
        P('first child of the first split dropped', 'must', proof[:s + 1] + proof[k:])
        P('children of the first split exchanged', 'likely', proof[:s + 1] + proof[k:] + proof[s + 1:k])
    return out


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    for ln in r.stdout.splitlines():
        w = ln.split()
        if w and w[0] in ('ACCEPT', 'REJECT'):
            return w[0], ln[:300]
    return 'ERROR', (r.stdout + r.stderr)[:300]


if __name__ == '__main__':
    cfgt, outp = sys.argv[1], sys.argv[2]
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    n = int(opt('--n', 8)); seed = int(opt('--seed', 1)); c1 = opt('--c1')
    bases = [a for a in sys.argv[3:] if ':' in a and not a.startswith('--')]
    rng = random.Random(seed); work = tempfile.mkdtemp(prefix='neg_'); res = []
    for b in bases:
        path, us = b.rsplit(':', 1); U = [int(x) for x in us.split(',')]
        head, proof = split_cert(path)
        base = run([CHECK, cfgt, path, us])
        print('base', path, base[0], flush=True)
        for k, (name, kind, h, pr, u) in enumerate(mutants(head, proof, U, rng, n)):
            f = os.path.join(work, 'm.cert')
            open(f, 'w', newline='\n').write('\n'.join(h + pr) + '\n')
            v, line = run([CHECK, cfgt, f, ','.join(map(str, u))])
            rec = dict(base=os.path.basename(path), name=name, kind=kind, e1=v, e1line=line.replace(f, 'm.cert'))
            if c1:
                rec['c1'], l2 = run([c1, f]); rec['c1line'] = l2.replace(f, 'm.cert')[:200]
            res.append(rec)
            print(k, name, kind, v, rec.get('c1'), flush=True)
    json.dump(res, open(outp, 'w'), indent=0)
    import collections
    tab = collections.OrderedDict()
    for r in res:
        t = tab.setdefault((r['kind'], r['name']), collections.Counter())
        t['n'] += 1; t['e1_' + r['e1']] += 1
        if 'c1' in r:
            t['c1_' + r['c1']] += 1; t['agree'] += (r['e1'] == r['c1'])
    print('\nkind | mutation | n | e1 reject | e1 accept | c1 reject | c1 accept | same verdict')
    for (kind, name), t in tab.items():
        print('%s | %s | %d | %d | %d | %d | %d | %d' % (kind, name, t['n'], t['e1_REJECT'], t['e1_ACCEPT'], t['c1_REJECT'], t['c1_ACCEPT'], t['agree']))

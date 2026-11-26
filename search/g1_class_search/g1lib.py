"""Shared helpers of agent g1: class list, class neighbours, reading clsearch output, the per-class library.

A class is the set of the 4 unassigned marks, represented by the lexicographically smaller of the set and
its half-turn image (mark k <-> 29 - k).  Marks are indexed in increasing (y, x) (c1's order).
"""
import math
import os
import pickle

U = (7 + 3 * math.sqrt(2)) / 2
NM = 30


def canon(un):
    a = tuple(sorted(un))
    b = tuple(sorted(NM - 1 - k for k in un))
    return min(a, b)


def load_marks(path):
    lines = open(path).read().split("\n")
    nm, L0 = lines[0].split()
    marks = [tuple(map(float, l.split())) for l in lines[1:1 + int(nm)]]
    return float(L0), marks


def load_classes(path):
    """Return (list of tuples by id, dict tuple -> id)."""
    cls, idx = [], {}
    for line in open(path):
        p = line.split()
        if len(p) >= 5:
            t = tuple(map(int, p[1:5]))
            assert int(p[0]) == len(cls)
            idx[t] = len(cls)
            cls.append(t)
    return cls, idx


def mark_adjacency(marks, dmax=1.05):
    adj = [[] for _ in marks]
    for i, (x, y) in enumerate(marks):
        for j, (a, b) in enumerate(marks):
            if i != j and math.hypot(x - a, y - b) < dmax:
                adj[i].append(j)
    return adj


def class_neighbours(un, adj):
    """Sets obtained by moving one unassigned mark to an adjacent assigned mark (not canonicalised)."""
    out = []
    s = set(un)
    for u in un:
        for a in adj[u]:
            if a not in s:
                out.append(tuple(sorted((s - {u}) | {a})))
    return out


def half_turn(cfg, S):
    return [(S - x, S - y, t) for x, y, t in cfg]


def read_res(path):
    """Yield dicts of the .res lines."""
    for line in open(path):
        p = line.split()
        if len(p) < 5:
            continue
        d = {"cid": int(p[0]), "k": int(p[1]), "kind": int(p[2]), "score": float(p[3]), "pol": int(p[4])}
        if d["pol"] and len(p) >= 14:
            d.update(S=float(p[5]), viol=float(p[6]), vc=float(p[7]), actual=tuple(map(int, p[8:12])),
                     excess=float(p[12]), ntilt=int(p[13]))
        yield d


def read_cfg(path, n=26):
    """Yield (cid, k, S, viol, un, cfg) blocks of a .cfg file."""
    with open(path) as f:
        while True:
            h = f.readline()
            if not h:
                return
            p = h.split()
            if len(p) < 8:
                continue
            body = []
            ok = True
            for _ in range(n):
                q = f.readline().split()
                if len(q) != 3:
                    ok = False
                    break
                body.append(tuple(map(float, q)))
            if not ok:
                return
            yield int(p[0]), int(p[1]), float(p[2]), float(p[3]), tuple(map(int, p[4:8])), body


class Library:
    """Best converged configuration of every class: cid -> (S, cfg, source)."""

    def __init__(self):
        self.best = {}
        self.stamp = {}   # cid -> counter value of its last improvement
        self.counter = 0

    def offer(self, cid, S, cfg, src):
        cur = self.best.get(cid)
        if cur is None or S < cur[0] - 1e-9:
            self.best[cid] = (S, cfg, src)
            self.counter += 1
            self.stamp[cid] = self.counter
            return True
        return False

    def update_from_run(self, prefix, src=None, tol=1e-9):
        """Read prefix.res and prefix.cfg; accept polished rows with packing and class violation below tol."""
        okrows = {}
        if not os.path.exists(prefix + ".res"):
            return 0
        for d in read_res(prefix + ".res"):
            if d["pol"] == 1 and "S" in d and d["viol"] < tol and d["vc"] < tol:
                okrows[(d["cid"], d["k"])] = ""
            elif d["pol"] == 2 and "S" in d:
                # unpolished penalty result (side = score, accurate to about 2e-4); used only far above U
                okrows[(d["cid"], d["k"])] = "|pen"
        nimp = 0
        for cid, k, S, viol, un, cfg in read_cfg(prefix + ".cfg"):
            if (cid, k) in okrows:
                nimp += self.offer(cid, S, cfg, (src or os.path.basename(prefix)) + okrows[(cid, k)])
        return nimp

    def save(self, path):
        with open(path, "wb") as f:
            pickle.dump((self.best, self.stamp, self.counter), f)

    @staticmethod
    def load(path):
        L = Library()
        with open(path, "rb") as f:
            L.best, L.stamp, L.counter = pickle.load(f)
        return L


def write_block(f, cid, tag, S, bound, un, cfg):
    f.write(f"{cid} {tag} {S!r} {bound!r} " + " ".join(map(str, un)) + "\n")
    for x, y, t in cfg:
        f.write(f"{x!r} {y!r} {t!r}\n")

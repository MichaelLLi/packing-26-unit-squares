"""Independent exact checker for exclusion certificates (rational arithmetic only, no floats).

Usage: python checker.py bundle.gz [...]

A bundle states a LEMMA: on the board [0,L]^2 with the given marks and core half-side rho, there is
no family of unit squares {S_m : m in tiles} such that every S_m
  (W) lies in the board,
  (C) has its mark m in its core:        N_m(m - c_m) <= rho,
  (N) has m as a nearest mark:           N_m(m' - c_m) >= N_m(m - c_m) for every mark m',
  (A) has no other USED assigned mark m' in its open interior,
  (D) has interior disjoint from the interior of every other S_m'.
Here N_m is the maximum norm in the frame of S_m.  The checker replays the proof tree: every cut
removes a closed convex piece X of a centre polygon and must prove that every pose (c in X, angle in
the bin) strictly violates one of (C), (N), (A), (D).  It prints the tiles and the set of marks that
the proof assumed to be assigned; the lemma excludes every class whose unassigned set avoids them.

This file shares no code with the engine.  Polygons are vertex lists with exact rational
coordinates; the angle bins are intervals of t = tan(theta/2) with rational endpoints.
"""
import sys, gzip, time
try:
    from gmpy2 import mpq as Q
except ImportError:                      # pragma: no cover
    from fractions import Fraction as Q

HALF = Q(1, 2)
GL = 1 << 22


class Reject(Exception):
    pass


def need(cond, msg):
    if not cond:
        raise Reject(msg)


def rot(v, r):
    x, y = v
    for _ in range(r & 3):
        x, y = -y, x
    return (x, y)


def clip(poly, a, b, c):
    """Exact Sutherland-Hodgman: part of the convex vertex cycle with a*x+b*y <= c (closed)."""
    n = len(poly)
    if n == 0:
        return poly
    out = []
    f = [a * p[0] + b * p[1] - c for p in poly]
    for k in range(n):
        p, fp = poly[k], f[k]
        q, fq = poly[(k + 1) % n], f[(k + 1) % n]
        if fp <= 0:
            out.append(p)
        if (fp < 0 and fq > 0) or (fp > 0 and fq < 0):
            t = fp / (fp - fq)
            out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
    res = []
    for p in out:
        if not res or res[-1] != p:
            res.append(p)
    if len(res) > 1 and res[0] == res[-1]:
        res.pop()
    return res


def hull(pts):
    """Convex hull of integer points (monotone chain), ccw, no collinear points."""
    pts = sorted(set(pts))
    if len(pts) < 3:
        return pts
    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo = []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0:
            lo.pop()
        lo.append(p)
    up = []
    for p in reversed(pts):
        while len(up) >= 2 and cross(up[-2], up[-1], p) <= 0:
            up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]


class Geometry:
    """Exact angle grid and inner shapes."""

    def __init__(self, grid):
        self.K = len(grid) - 1
        need(self.K >= 1, 'grid')
        need(grid[0][0] == 0 and grid[-1][0] == grid[-1][1], 'grid must run from t=0 to t=1')
        ts = [Q(p, q) for p, q in grid]
        need(all(ts[k] < ts[k + 1] for k in range(self.K)), 'grid not increasing')
        # direction (cos, sin) = U/R with integer U and R for t = p/q
        self.U = [(q * q - p * p, 2 * p * q) for p, q in grid]
        self.R = [q * q + p * p for p, q in grid]
        self.inner = []      # per bin: (vertices, facets[(nx, ny, h)])
        for a in range(self.K):
            self.inner.append(self._inner(a))
        self.pairtab = {}

    def unit(self, k):
        return (Q(self.U[k][0], self.R[k]), Q(self.U[k][1], self.R[k]))

    def _inner(self, a):
        ua, ub = self.unit(a), self.unit(a + 1)
        s = ua[0] * ub[1] - ua[1] * ub[0]
        c = ua[0] * ub[0] + ua[1] * ub[1]
        need(s > 0 and c > 0, 'bin wider than a quarter turn')
        y = (1 - s) / (2 * c)
        A = (ua[0] / 2, ua[1] / 2)
        B = (ub[0] / 2, ub[1] / 2)
        Kp = (ub[0] / 2 - y * ub[1], ub[1] / 2 + y * ub[0])
        verts = []
        for r in range(4):
            verts += [rot(A, r), rot(B, r), rot(Kp, r)]
        # (1) every vertex lies in the unit square Q(theta) for every theta of the bin
        for p in verts:
            for r in range(4):
                ea, eb = rot(ua, r), rot(ub, r)
                inside_cone = (ea[0] * p[1] - ea[1] * p[0] >= 0) and (p[0] * eb[1] - p[1] * eb[0] >= 0)
                if inside_cone:
                    need(p[0] * p[0] + p[1] * p[1] <= Q(1, 4), 'inner vertex outside the square (arc)')
                else:
                    need(ea[0] * p[0] + ea[1] * p[1] <= HALF and eb[0] * p[0] + eb[1] * p[1] <= HALF,
                         'inner vertex outside the square (endpoint)')
        # (2) the vertex cycle is convex and counter-clockwise; derive its facets
        n = len(verts)
        facets = []
        for k in range(n):
            p, q = verts[k], verts[(k + 1) % n]
            nx, ny = q[1] - p[1], -(q[0] - p[0])
            need(nx != 0 or ny != 0, 'degenerate inner edge')
            h = nx * p[0] + ny * p[1]
            need(all(nx * v[0] + ny * v[1] <= h for v in verts), 'inner shape not convex')
            facets.append((nx, ny, h))
        return (verts, facets)

    def pair_facets(self, a, b):
        """Facets (nx, ny, h_a + h_b) of the Minkowski sum I_a + I_b."""
        key = (a, b)
        t = self.pairtab.get(key)
        if t is None:
            va, fa = self.inner[a]
            vb, fb = self.inner[b]
            t = []
            for (nx, ny, h) in fa:
                t.append((nx, ny, h + max(nx * v[0] + ny * v[1] for v in vb)))
            for (nx, ny, h) in fb:
                t.append((nx, ny, h + max(nx * v[0] + ny * v[1] for v in va)))
            self.pairtab[key] = t
        return t


class Checker:
    def __init__(self, hdr):
        self.L = Q(hdr['L']); self.rho = Q(hdr['rho'])
        need(0 < self.rho < HALF, 'rho')
        need(self.rho + Q(1, GL) <= HALF, 'seed rule needs rho + 2^-22 <= 1/2')
        self.marks = [(Q(x), Q(y)) for x, y in hdr['marks']]
        self.tiles = list(hdr['tiles'])
        self.assigned = set(hdr['assigned'])
        need(len(set(self.tiles)) == len(self.tiles), 'tiles not distinct')
        need(all(0 <= t < len(self.marks) for t in self.tiles), 'tile index')
        need(set(self.tiles) <= self.assigned, 'tiles must be assigned marks')
        need(len(set(self.marks)) == len(self.marks), 'marks not distinct')
        self.geo = Geometry([tuple(g) for g in hdr['grid']])
        self.K = self.geo.K
        self.used = set(self.tiles)
        self.stats = dict(cuts=0, pair=0, ban=0, gsteps=0, leaves=0, splits=0)

    # ---- initial state
    def root(self):
        L, geo = self.L, self.geo
        polys = []
        for i in range(len(self.tiles)):
            row = []
            for a in range(self.K):
                # wall inset: h(theta) = (cos+sin)/2 is concave on [0, pi/2], so its minimum over the bin is at an endpoint
                h = min(Q(geo.U[k][0] + geo.U[k][1], 2 * geo.R[k]) for k in (a, a + 1))
                row.append([(h, h), (L - h, h), (L - h, L - h), (h, L - h)] if L - h >= h else [])
            polys.append(row)
        G = []
        for t in self.tiles:
            m = self.marks[t]
            # nearest lattice point to the mark: within 2^-23 in each coordinate, hence inside the tile
            # because the own-norm distance is at most 2^-22 and rho + 2^-22 <= 1/2
            gx, gy = int(round(m[0] * GL)), int(round(m[1] * GL))
            need(abs(Q(gx, GL) - m[0]) <= Q(1, 2 * GL) and abs(Q(gy, GL) - m[1]) <= Q(1, 2 * GL), 'seed')
            G.append([(gx, gy)])
        return polys, G

    # ---- reasons
    def check_piece(self, X, i, a, r, x, y, polys, G):
        geo = self.geo
        m = self.marks[self.tiles[i]]
        if r == 0:                                   # CORE
            for k in (a, a + 1):
                e = rot(geo.U[k], x); bound = self.rho * geo.R[k]
                for w in X:
                    need(e[0] * (m[0] - w[0]) + e[1] * (m[1] - w[1]) > bound, 'core cut')
        elif r == 1:                                 # NEAR
            need(0 <= x < len(self.marks) and x != self.tiles[i], 'near mark')
            q = self.marks[x]
            for k in (a, a + 1):
                e = rot(geo.U[k], y)
                gs = [rot(e, s) for s in range(4)]
                for w in X:
                    lhs = e[0] * (m[0] - w[0]) + e[1] * (m[1] - w[1])
                    dx, dy = q[0] - w[0], q[1] - w[1]
                    for g in gs:
                        need(lhs > g[0] * dx + g[1] * dy, 'near cut')
        elif r == 2:                                 # AVOID
            need(x in self.assigned and x != self.tiles[i], 'avoid mark not assigned')
            self.used.add(x)
            q = self.marks[x]
            for (nx, ny, h) in geo.inner[a][1]:
                for w in X:
                    need(nx * (q[0] - w[0]) + ny * (q[1] - w[1]) < h, 'avoid cut')
        elif r == 3:                                 # BAN by forced interior of tile x
            need(0 <= x < len(self.tiles) and x != i, 'ban tile')
            Gj = G[x]
            need(len(Gj) >= 2, 'ban needs a forced interior with two points')
            va, fa = geo.inner[a]
            gv = [(Q(px, GL), Q(py, GL)) for px, py in Gj]
            fac = [(nx, ny, h + max(nx * v[0] + ny * v[1] for v in gv)) for (nx, ny, h) in fa]
            n = len(Gj)
            for k in range(n):
                p, q2 = gv[k], gv[(k + 1) % n]
                nx, ny = q2[1] - p[1], -(q2[0] - p[0])
                fac.append((nx, ny, nx * p[0] + ny * p[1] + max(nx * v[0] + ny * v[1] for v in va)))
            for (nx, ny, h) in fac:
                for w in X:
                    need(nx * w[0] + ny * w[1] < h, 'ban cut')
            self.stats['ban'] += 1
        elif r == 4:                                 # PAIR: overlap with every remaining pose of tile x
            need(0 <= x < len(self.tiles) and x != i, 'pair tile')
            row = polys[x]
            for b in range(self.K):
                Pb = row[b]
                if not Pb:
                    continue
                for (nx, ny, h) in geo.pair_facets(a, b):
                    mx = max(nx * p[0] + ny * p[1] for p in Pb)
                    mn = min(nx * w[0] + ny * w[1] for w in X)
                    need(mx - mn < h, 'pair cut')
            self.stats['pair'] += 1
        else:
            raise Reject('unknown reason')

    # ---- proof tree
    def run(self, lines):
        polys, G = self.root()
        pos = self.node(lines, 0, polys, G)
        need(pos == len(lines), 'trailing lines')

    def node(self, lines, pos, polys, G):
        while True:
            need(pos < len(lines), 'unexpected end of proof')
            w = lines[pos].split(); pos += 1
            op = w[0]
            if op == 'C':
                i, a, A, B, C, r, x, y = map(int, w[1:9])
                need(0 <= i < len(self.tiles) and 0 <= a < self.K, 'cut index')
                P = polys[i][a]
                if A == 0 and B == 0:
                    need(C < 0, 'bad empty cut')
                    X, R = P, []
                else:
                    c = Q(C, 1024)
                    X = clip(P, -A, -B, -c)
                    R = clip(P, A, B, c)
                if X:
                    self.check_piece(X, i, a, r, x, y, polys, G)
                polys[i] = list(polys[i]); polys[i][a] = R
                self.stats['cuts'] += 1
            elif op == 'G':
                j, n = int(w[1]), int(w[2])
                need(0 <= j < len(self.tiles) and len(w) == 3 + 2 * n, 'G step')
                pts = [(int(w[3 + 2 * k]), int(w[4 + 2 * k])) for k in range(n)]
                for b in range(self.K):
                    Pb = polys[j][b]
                    if not Pb:
                        continue
                    for (nx, ny, h) in self.geo.inner[b][1]:
                        mn = min(nx * c[0] + ny * c[1] for c in Pb)
                        for (gx, gy) in pts:
                            need(nx * Q(gx, GL) + ny * Q(gy, GL) - mn <= h, 'forced-interior point')
                G = list(G); G[j] = hull(list(G[j]) + pts)
                self.stats['gsteps'] += 1
            elif op == 'E':
                i = int(w[1])
                need(all(not P for P in polys[i]), 'tile not empty at E')
                self.stats['leaves'] += 1
                return pos
            elif op == 'M':
                i, j, x, y = map(int, w[1:5])
                need(i != j, 'M tiles')
                for H in (G[i], G[j]):
                    need(len(H) >= 3, 'M needs proper polygons')
                    n = len(H)
                    for k in range(n):
                        p, q = H[k], H[(k + 1) % n]
                        need((q[0] - p[0]) * (y - p[1]) - (q[1] - p[1]) * (x - p[0]) > 0, 'M point not strictly inside')
                self.stats['leaves'] += 1
                return pos
            elif op == 'S':
                i, kind, val = int(w[1]), int(w[2]), int(w[3])
                need(0 <= i < len(self.tiles) and kind in (0, 1, 2), 'split')
                self.stats['splits'] += 1
                for side in (0, 1):
                    child = [list(row) if t == i else row for t, row in enumerate(polys)]
                    for a in range(self.K):
                        P = child[i][a]
                        if not P:
                            continue
                        if kind == 2:
                            if (a >= val) if side == 0 else (a < val):
                                child[i][a] = []
                        else:
                            A, B = (1, 0) if kind == 0 else (0, 1)
                            c = Q(val, 1024)
                            child[i][a] = clip(P, A, B, c) if side == 0 else clip(P, -A, -B, -c)
                    pos = self.node(lines, pos, child, G)
                return pos
            else:
                raise Reject('unknown line ' + op)


def read_bundle(path):
    op = gzip.open if path.endswith('.gz') else open
    with op(path, 'rt') as f:
        rows = [ln.rstrip('\r\n') for ln in f]
    hdr = dict(marks=[], grid=[]); k = 0
    while True:
        need(k < len(rows), 'no PROOF line')
        w = rows[k].split(); k += 1
        if not w:
            continue
        if w[0] == 'L': hdr['L'] = w[1]
        elif w[0] == 'RHO': hdr['rho'] = w[1]
        elif w[0] == 'MARKS':
            for _ in range(int(w[1])):
                hdr['marks'].append(rows[k].split()); k += 1
        elif w[0] == 'GRID':
            for _ in range(int(w[1])):
                hdr['grid'].append([int(x) for x in rows[k].split()]); k += 1
        elif w[0] == 'TILES': hdr['tiles'] = [int(x) for x in w[2:2 + int(w[1])]]
        elif w[0] == 'ASSIGNED': hdr['assigned'] = [int(x) for x in w[2:2 + int(w[1])]]
        elif w[0] == 'PROOF': break
        else: raise Reject('unknown header key')
    return hdr, [ln for ln in rows[k:] if ln]


def check_bundle(path):
    hdr, lines = read_bundle(path)
    ck = Checker(hdr)
    ck.run(lines)
    return dict(ok=True, tiles=ck.tiles, used=sorted(ck.used), stats=ck.stats, hdr=hdr)


if __name__ == '__main__':
    sys.setrecursionlimit(10000)
    bad = 0
    for path in sys.argv[1:]:
        t0 = time.time()
        try:
            r = check_bundle(path)
            print('ACCEPT %s tiles=%s used=%s stats=%s time=%.1f' % (path, r['tiles'], r['used'], r['stats'], time.time() - t0), flush=True)
        except Reject as e:
            bad += 1
            print('REJECT %s: %s time=%.1f' % (path, e, time.time() - t0), flush=True)
    sys.exit(1 if bad else 0)

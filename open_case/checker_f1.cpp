// checker_f1.cpp -- copy of c1_exclusion/checker_fast.cpp with initial restrictions and unverified H leaves (agent f1, see patch_checker.py).
// checker_fast.cpp -- exact certificate checker (GMP integers and rationals, no floating point).
// It verifies the same statement as checker.py, with the same file format, and was written
// separately from the engine: polygons are exact vertex lists in homogeneous integer coordinates,
// every inequality is decided by exact integer arithmetic.
//
// Build: g++ -O2 -std=c++17 -o checker_fast checker_fast.cpp -lgmp
// Usage: checker_fast file.cert   (or "-" for stdin).  Prints ACCEPT ... or REJECT ... ; exit 0 only on ACCEPT.
#include <gmp.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include <map>
#include <unordered_map>
#include <set>
#include <algorithm>
#include <stdexcept>
using namespace std;

// Small-block free-list allocator for GMP: the numbers here are a few limbs long, and the general
// allocator would dominate the run time.  It changes memory management only, not arithmetic.
static void* freeList[6];
static inline int sizeClass(size_t n) { size_t s = 32; for (int c = 0; c < 6; c++, s <<= 1) if (n <= s) return c; return -1; }
static void* poolAlloc(size_t n) {
    int c = sizeClass(n); if (c < 0) return malloc(n);
    if (freeList[c]) { void* p = freeList[c]; freeList[c] = *(void**)p; return p; }
    return malloc((size_t)32 << c);
}
static void poolFree(void* p, size_t n) { int c = sizeClass(n); if (c < 0) { free(p); return; } *(void**)p = freeList[c]; freeList[c] = p; }
static void* poolRealloc(void* p, size_t o, size_t n) {
    int co = sizeClass(o), cn = sizeClass(n);
    if (co >= 0 && co == cn) return p;
    void* q = poolAlloc(n); memcpy(q, p, o < n ? o : n); poolFree(p, o); return q;
}

struct Z {
    mpz_t v;
    Z() { mpz_init(v); }
    Z(long x) { mpz_init_set_si(v, x); }
    Z(const Z& o) { mpz_init_set(v, o.v); }
    Z(Z&& o) noexcept { mpz_init(v); mpz_swap(v, o.v); }
    Z& operator=(const Z& o) { if (this != &o) mpz_set(v, o.v); return *this; }
    Z& operator=(Z&& o) noexcept { mpz_swap(v, o.v); return *this; }
    ~Z() { mpz_clear(v); }
};
static inline Z operator+(const Z& a, const Z& b) { Z r; mpz_add(r.v, a.v, b.v); return r; }
static inline Z operator-(const Z& a, const Z& b) { Z r; mpz_sub(r.v, a.v, b.v); return r; }
static inline Z operator*(const Z& a, const Z& b) { Z r; mpz_mul(r.v, a.v, b.v); return r; }
static inline Z operator-(const Z& a) { Z r; mpz_neg(r.v, a.v); return r; }
static inline int sgn(const Z& a) { return mpz_sgn(a.v); }
static inline int cmp(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v); }
static inline bool operator==(const Z& a, const Z& b) { return cmp(a, b) == 0; }

struct Rat { Z n, d; Rat() : n(0), d(1) {} Rat(const Z& a, const Z& b) : n(a), d(b) { if (sgn(d) < 0) { n = -n; d = -d; } } Rat(long a) : n(a), d(1) {} };
static inline Rat operator+(const Rat& a, const Rat& b) { return Rat(a.n * b.d + b.n * a.d, a.d * b.d); }
static inline Rat operator-(const Rat& a, const Rat& b) { return Rat(a.n * b.d - b.n * a.d, a.d * b.d); }
static inline Rat operator*(const Rat& a, const Rat& b) { return Rat(a.n * b.n, a.d * b.d); }
static inline int cmp(const Rat& a, const Rat& b) { return cmp(a.n * b.d, b.n * a.d); }
static inline bool lt(const Rat& a, const Rat& b) { return cmp(a, b) < 0; }
static inline bool le(const Rat& a, const Rat& b) { return cmp(a, b) <= 0; }
static void reduce(Rat& r) { Z g; mpz_gcd(g.v, r.n.v, r.d.v); if (mpz_cmp_ui(g.v, 1) > 0) { mpz_divexact(r.n.v, r.n.v, g.v); mpz_divexact(r.d.v, r.d.v, g.v); } }

struct Reject : runtime_error { Reject(const string& s) : runtime_error(s) {} };
static inline void need(bool c, const char* msg) { if (!c) throw Reject(msg); }

struct HV { Z X, Y, D; };   // point (X/D, Y/D), D > 0
static void normalize(HV& p) { Z g; mpz_gcd(g.v, p.X.v, p.Y.v); mpz_gcd(g.v, g.v, p.D.v); if (mpz_cmp_ui(g.v, 1) > 0) { mpz_divexact(p.X.v, p.X.v, g.v); mpz_divexact(p.Y.v, p.Y.v, g.v); mpz_divexact(p.D.v, p.D.v, g.v); } }
static inline bool samePt(const HV& a, const HV& b) { return a.X * b.D == b.X * a.D && a.Y * b.D == b.Y * a.D; }
typedef vector<HV> Poly;
struct IV { Z x, y; };      // integer vector
static inline IV rot(IV v, int r) { for (int k = 0; k < (r & 3); k++) { Z t = v.x; v.x = -v.y; v.y = t; } return v; }
static inline Rat dotR(const IV& n, const HV& p) { return Rat(n.x * p.X + n.y * p.Y, p.D); }

// exact Sutherland-Hodgman: keep a*x + b*y <= c  with c = cn/cd (cd > 0)
static Poly clipP(const Poly& P, const Z& a, const Z& b, const Z& cn, const Z& cd) {
    int n = (int)P.size(); Poly out; if (!n) return out;
    vector<Z> f(n);
    for (int k = 0; k < n; k++) f[k] = (a * P[k].X + b * P[k].Y) * cd - cn * P[k].D;   // sign of (a x + b y - c), since D, cd > 0
    for (int k = 0; k < n; k++) {
        int k2 = (k + 1) % n; int sp = sgn(f[k]), sq = sgn(f[k2]);
        if (sp <= 0) out.push_back(P[k]);
        if ((sp < 0 && sq > 0) || (sp > 0 && sq < 0)) {
            // true values are f_p/(D_p cd), f_q/(D_q cd); weights w_p = |f_q|/D_q, w_q = |f_p|/D_p
            Z fp = f[k], fq = f[k2]; if (sgn(fp) < 0) fp = -fp; if (sgn(fq) < 0) fq = -fq;
            HV v; v.X = P[k].X * fq + P[k2].X * fp; v.Y = P[k].Y * fq + P[k2].Y * fp; v.D = P[k].D * fq + P[k2].D * fp;
            normalize(v); out.push_back(v);
        }
    }
    Poly res;
    for (auto& p : out) if (res.empty() || !samePt(res.back(), p)) res.push_back(p);
    if (res.size() > 1 && samePt(res.front(), res.back())) res.pop_back();
    return res;
}

struct Facet { IV n; Rat h; };
struct Inner { vector<HV> v; vector<Facet> f; };

static Rat parseFr(const string& s) {
    size_t k = s.find('/'); Rat r;
    if (k == string::npos) { need(mpz_set_str(r.n.v, s.c_str(), 10) == 0, "number"); }
    else { need(mpz_set_str(r.n.v, s.substr(0, k).c_str(), 10) == 0 && mpz_set_str(r.d.v, s.substr(k + 1).c_str(), 10) == 0, "fraction"); }
    need(sgn(r.d) > 0, "denominator"); return r;
}

static const long GL = 1L << 22;
typedef pair<long, long> LP;
static vector<LP> hullL(vector<LP> p) {
    sort(p.begin(), p.end()); p.erase(unique(p.begin(), p.end()), p.end());
    int n = (int)p.size(); if (n < 3) return p;
    auto cr = [](const LP& o, const LP& a, const LP& b) { return (__int128)(a.first - o.first) * (b.second - o.second) - (__int128)(a.second - o.second) * (b.first - o.first); };
    vector<LP> lo, up;
    for (int i = 0; i < n; i++) { while (lo.size() >= 2 && cr(lo[lo.size() - 2], lo.back(), p[i]) <= 0) lo.pop_back(); lo.push_back(p[i]); }
    for (int i = n - 1; i >= 0; i--) { while (up.size() >= 2 && cr(up[up.size() - 2], up.back(), p[i]) <= 0) up.pop_back(); up.push_back(p[i]); }
    lo.pop_back(); up.pop_back(); lo.insert(lo.end(), up.begin(), up.end()); return lo;
}

// ------------------------------------------------------------------ problem data
static Rat L, RHO;
static vector<pair<Rat, Rat>> marks;
static vector<int> tiles; static set<int> assignedSet, usedSet;
static int K, NT;
static vector<IV> U; static vector<Z> R;
static vector<Inner> inner;
static long nCuts = 0, nPair = 0, nBan = 0, nG = 0, nLeaves = 0, nSplits = 0;

static Rat suppInner(int a, const IV& n) { Rat best; bool first = true; for (auto& p : inner[a].v) { Rat d = dotR(n, p); if (first || lt(best, d)) { best = d; first = false; } } return best; }
// table: support of I_b in the direction of facet s of I_a
static map<pair<int, int>, vector<Rat>> suppTab;
static const vector<Rat>& suppOfBinA(int b, int a);

static Inner makeInner(int a) {
    const IV& ua = U[a]; const IV& ub = U[a + 1]; const Z& Ra = R[a]; const Z& Rb = R[a + 1];
    Z S = ua.x * ub.y - ua.y * ub.x, C = ua.x * ub.x + ua.y * ub.y;
    need(sgn(S) > 0 && sgn(C) > 0, "bin wider than a quarter turn");
    HV A{ ua.x, ua.y, Z(2) * Ra }, B{ ub.x, ub.y, Z(2) * Rb };
    Z w = Ra * Rb - S;   // y = w / (2C)
    HV Kp{ ub.x * C - w * ub.y, ub.y * C + w * ub.x, Z(2) * Rb * C };
    Inner in;
    HV cur[3] = { A, B, Kp };
    for (int r = 0; r < 4; r++) {
        for (int k = 0; k < 3; k++) { HV p = cur[k]; normalize(p); in.v.push_back(p); }
        for (int k = 0; k < 3; k++) { Z t = cur[k].X; cur[k].X = -cur[k].Y; cur[k].Y = t; }
    }
    // (1) every vertex lies in the unit square Q(theta) for all theta of the bin
    for (auto& p : in.v) for (int r = 0; r < 4; r++) {
        IV ea = rot(ua, r), eb = rot(ub, r);
        bool cone = sgn(ea.x * p.Y - ea.y * p.X) >= 0 && sgn(p.X * eb.y - p.Y * eb.x) >= 0;
        if (cone) need(cmp(Z(4) * (p.X * p.X + p.Y * p.Y), p.D * p.D) <= 0, "inner vertex outside the square (arc)");
        else need(cmp(Z(2) * (ea.x * p.X + ea.y * p.Y), Ra * p.D) <= 0 && cmp(Z(2) * (eb.x * p.X + eb.y * p.Y), Rb * p.D) <= 0, "inner vertex outside the square (endpoint)");
    }
    // (2) convex counter-clockwise cycle; facets
    int n = (int)in.v.size();
    for (int k = 0; k < n; k++) {
        const HV& p = in.v[k]; const HV& q = in.v[(k + 1) % n];
        Facet f; f.n.x = q.Y * p.D - p.Y * q.D; f.n.y = -(q.X * p.D - p.X * q.D);
        need(sgn(f.n.x) != 0 || sgn(f.n.y) != 0, "degenerate inner edge");
        Z g; mpz_gcd(g.v, f.n.x.v, f.n.y.v); mpz_divexact(f.n.x.v, f.n.x.v, g.v); mpz_divexact(f.n.y.v, f.n.y.v, g.v);
        f.h = dotR(f.n, p); reduce(f.h);
        for (auto& v : in.v) need(le(dotR(f.n, v), f.h), "inner shape not convex");
        in.f.push_back(f);
    }
    return in;
}

// pair tables: for bins (a, b): h_a(n) + h_b(n) for the 12 facet normals n of I_b
static map<pair<int, int>, vector<Rat>> pairTabB;
static const vector<Rat>& hsumB(int a, int b) {
    auto key = make_pair(a, b); auto it = pairTabB.find(key);
    if (it != pairTabB.end()) return it->second;
    vector<Rat> t; for (auto& f : inner[b].f) { Rat s = f.h + suppInner(a, f.n); reduce(s); t.push_back(s); }
    return pairTabB[key] = t;
}

static const vector<Rat>& suppOfBinA(int b, int a) {
    auto key = make_pair(b, a); auto it = suppTab.find(key);
    if (it != suppTab.end()) return it->second;
    vector<Rat> t; for (auto& f : inner[a].f) { Rat s = suppInner(b, f.n); reduce(s); t.push_back(s); }
    return suppTab[key] = t;
}

struct State { vector<vector<Poly>> P; vector<vector<long>> pid; vector<long> tid; vector<vector<LP>> G; vector<vector<char>> fresh; };
static long idCounter = 1;
static unordered_map<long, vector<Rat>> supCache;          // polygon id -> max over polygon of n.p for the facets of its own bin
static map<pair<long, int>, vector<Rat>> phiCache;           // (tile state id, a) -> max over live b of [max_p n.p - h_b(n)], n facet of I_a
static map<pair<long, int>, vector<char>> phiHas;

// Hot-loop helpers on raw GMP integers (no temporaries allocated).  All denominators are positive.
// minimum over the vertices w of X of n.w, as the fraction mnN/mnD
static void minDot(const IV& n, const Poly& X, mpz_t mnN, mpz_t mnD) {
    static mpz_t N, a, b; static bool init = false; if (!init) { mpz_init(N); mpz_init(a); mpz_init(b); init = true; }
    bool first = true;
    for (auto& w : X) {
        mpz_mul(N, n.x.v, w.X.v); mpz_addmul(N, n.y.v, w.Y.v);
        if (first) { mpz_set(mnN, N); mpz_set(mnD, w.D.v); first = false; }
        else { mpz_mul(a, N, mnD); mpz_mul(b, mnN, w.D.v); if (mpz_cmp(a, b) < 0) { mpz_set(mnN, N); mpz_set(mnD, w.D.v); } }
    }
}
// maximum over the vertices p of P of n.p
static Rat maxDot(const IV& n, const Poly& P) {
    static mpz_t N, a, b, bN, bD; static bool init = false; if (!init) { mpz_init(N); mpz_init(a); mpz_init(b); mpz_init(bN); mpz_init(bD); init = true; }
    bool first = true;
    for (auto& p : P) {
        mpz_mul(N, n.x.v, p.X.v); mpz_addmul(N, n.y.v, p.Y.v);
        if (first) { mpz_set(bN, N); mpz_set(bD, p.D.v); first = false; }
        else { mpz_mul(a, N, bD); mpz_mul(b, bN, p.D.v); if (mpz_cmp(a, b) > 0) { mpz_set(bN, N); mpz_set(bD, p.D.v); } }
    }
    Rat r; mpz_set(r.n.v, bN); mpz_set(r.d.v, bD); return r;
}
// sup - mnN/mnD < h  <=>  (sup.n*mnD - mnN*sup.d) * h.d < h.n * sup.d * mnD
static bool lessDiff(const Rat& sup, mpz_t mnN, mpz_t mnD, const Rat& h) {
    static mpz_t l, r; static bool init = false; if (!init) { mpz_init(l); mpz_init(r); init = true; }
    mpz_mul(l, sup.n.v, mnD); mpz_submul(l, mnN, sup.d.v); mpz_mul(l, l, h.d.v);
    mpz_mul(r, h.n.v, sup.d.v); mpz_mul(r, r, mnD);
    return mpz_cmp(l, r) < 0;
}

static const vector<Rat>& supOwn(State& S, int j, int b) {
    long id = S.pid[j][b]; auto it = supCache.find(id);
    if (it != supCache.end()) return it->second;
    if (supCache.size() > 400000) supCache.clear();
    vector<Rat> t;
    for (auto& f : inner[b].f) t.push_back(maxDot(f.n, S.P[j][b]));
    return supCache[id] = t;
}

static void checkPiece(State& S, const Poly& X, int i, int a, int r, int x, int y) {
    const pair<Rat, Rat>& m = marks[tiles[i]];
    if (r == 0) {                                   // CORE
        for (int k = a; k <= a + 1; k++) { IV e = rot(U[k], x); Rat bound = RHO * Rat(R[k], Z(1));
            for (auto& w : X) { Rat wx(w.X, w.D), wy(w.Y, w.D);
                need(lt(bound, Rat(e.x, Z(1)) * (m.first - wx) + Rat(e.y, Z(1)) * (m.second - wy)), "core cut"); } }
    } else if (r == 1) {                            // NEAR
        need(x >= 0 && x < (int)marks.size() && x != tiles[i], "near mark");
        const pair<Rat, Rat>& q = marks[x];
        for (int k = a; k <= a + 1; k++) { IV e = rot(U[k], y);
            for (auto& w : X) { Rat wx(w.X, w.D), wy(w.Y, w.D);
                Rat lhs = Rat(e.x, Z(1)) * (m.first - wx) + Rat(e.y, Z(1)) * (m.second - wy);
                Rat dx = q.first - wx, dy = q.second - wy;
                for (int s = 0; s < 4; s++) { IV g = rot(e, s); need(lt(Rat(g.x, Z(1)) * dx + Rat(g.y, Z(1)) * dy, lhs), "near cut"); } } }
    } else if (r == 2) {                            // AVOID
        need(assignedSet.count(x) && x != tiles[i], "avoid mark not assigned");
        usedSet.insert(x);
        const pair<Rat, Rat>& q = marks[x];
        for (auto& f : inner[a].f) for (auto& w : X) { Rat wx(w.X, w.D), wy(w.Y, w.D);
            need(lt(Rat(f.n.x, Z(1)) * (q.first - wx) + Rat(f.n.y, Z(1)) * (q.second - wy), f.h), "avoid cut"); }
    } else if (r == 3) {                            // BAN by the forced interior of tile x
        need(x >= 0 && x < NT && x != i, "ban tile");
        vector<LP>& Gj = S.G[x]; int n = (int)Gj.size(); need(n >= 2, "ban needs two forced points");
        vector<HV> gv; for (auto& p : Gj) gv.push_back(HV{ Z(p.first), Z(p.second), Z(GL) });
        auto supG = [&](const IV& nn) { Rat best; bool first = true; for (auto& p : gv) { Rat d = dotR(nn, p); if (first || lt(best, d)) { best = d; first = false; } } return best; };
        for (auto& f : inner[a].f) { Rat h = f.h + supG(f.n); for (auto& w : X) need(lt(dotR(f.n, w), h), "ban cut"); }
        for (int k = 0; k < n; k++) { const LP& p = Gj[k]; const LP& q = Gj[(k + 1) % n];
            IV nn{ Z(q.second - p.second), Z(-(q.first - p.first)) };
            Rat h = dotR(nn, gv[k]) + suppInner(a, nn);
            for (auto& w : X) need(lt(dotR(nn, w), h), "ban cut"); }
        nBan++;
    } else if (r == 4) {                            // PAIR: overlap with every remaining pose of tile x
        need(x >= 0 && x < NT && x != i, "pair tile");
        int j = x;
        // part 1: the 12 facet normals n of I_a.  phi(n) = max over live b of [max_{p in P_jb} n.p - h_b(n)]
        auto key = make_pair(S.tid[j], a); auto it = phiCache.find(key);
        if (it == phiCache.end()) {
            if (phiCache.size() > 200000) { phiCache.clear(); phiHas.clear(); }
            vector<Rat> phi(12); vector<char> has(12, 0);
            for (int b = 0; b < K; b++) { const Poly& Pb = S.P[j][b]; if (Pb.empty()) continue;
                const vector<Rat>& sb = suppOfBinA(b, a);
                for (int s = 0; s < 12; s++) { const IV& nn = inner[a].f[s].n;
                    Rat val = maxDot(nn, Pb) - sb[s];
                    if (!has[s] || lt(phi[s], val)) { phi[s] = val; has[s] = 1; } } }
            for (auto& v : phi) reduce(v);
            phiHas[key] = has; it = phiCache.emplace(key, phi).first;
        }
        const vector<Rat>& phi = it->second; const vector<char>& has = phiHas[key];
        static mpz_t mnN, mnD; static bool mnInit = false; if (!mnInit) { mpz_init(mnN); mpz_init(mnD); mnInit = true; }
        for (int s = 0; s < 12; s++) { if (!has[s]) continue; const Facet& f = inner[a].f[s];
            minDot(f.n, X, mnN, mnD);
            need(lessDiff(phi[s], mnN, mnD, f.h), "pair cut (own normals)"); }
        // part 2: the 12 facet normals of I_b for every live b
        for (int b = 0; b < K; b++) { if (S.P[j][b].empty()) continue;
            const vector<Rat>& sup = supOwn(S, j, b); const vector<Rat>& hs = hsumB(a, b);
            for (int s = 0; s < 12; s++) { const IV& nn = inner[b].f[s].n;
                minDot(nn, X, mnN, mnD);
                need(lessDiff(sup[s], mnN, mnD, hs[s]), "pair cut (partner normals)"); } }
        nPair++;
    } else throw Reject("unknown reason");
}

static vector<string> lines; static size_t pos = 0;
// ---- F1 additions
struct RHalf { int i; Z A, B, C; }; struct RBins { int i, lo, hi; };
static vector<RHalf> rHalf; static vector<RBins> rBins; static long nH = 0;
static void printRat(const Rat& r) { gmp_printf(" %Zd/%Zd", r.n.v, r.d.v); }
static unordered_map<string, Poly> staticMemo; static long nMemo = 0;
static bool cutHead(const char* ln, int& i, int& a, int& r) {
    return sscanf(ln + 1, "%d %d %*s %*s %*s %d", &i, &a, &r) == 3 && i >= 0 && i < NT && a >= 0 && a < K;
}
static string cutTail(const string& ln) {     // text after "C i a "
    size_t p = 0; for (int k = 0; k < 3; k++) { p = ln.find(' ', p); if (p == string::npos) return ln; p++; } return ln.substr(p);
}
static void applyCut(State& S, const char* ln) {
    int i, a, r, x, y; char sA[64], sB[64], sC[64];
    need(sscanf(ln + 1, "%d %d %63s %63s %63s %d %d %d", &i, &a, sA, sB, sC, &r, &x, &y) == 8, "C line");
    need(i >= 0 && i < NT && a >= 0 && a < K, "cut index");
    Z A, B, C; need(mpz_set_str(A.v, sA, 10) == 0 && mpz_set_str(B.v, sB, 10) == 0 && mpz_set_str(C.v, sC, 10) == 0, "cut numbers");
    Poly& P = S.P[i][a]; Poly X, Rm;
    if (sgn(A) == 0 && sgn(B) == 0) { need(sgn(C) < 0, "bad empty cut"); X = P; }
    else { X = clipP(P, -A, -B, -C, Z(1024)); Rm = clipP(P, A, B, C, Z(1024)); }
    if (!X.empty()) checkPiece(S, X, i, a, r, x, y);
    P = Rm; S.pid[i][a] = idCounter++; S.tid[i] = idCounter++;
}

static void node(State S) {
    while (true) {
        need(pos < lines.size(), "unexpected end of proof");
        const char* ln = lines[pos++].c_str(); char op = ln[0];
        if (op == 'C') {
            int i, a, r; need(cutHead(ln, i, a, r), "C line");
            if (S.fresh[i][a] && r <= 2) {
                // Maximal run of static cuts (core, near, avoid) on a polygon still equal to its wall box.
                // The result depends only on the mark, the bin and the text of the run, so it is verified
                // once per distinct run and reused; the "assigned" condition of avoid cuts is rechecked.
                size_t p0 = pos - 1, p1 = pos; int i2, a2, r2;
                while (p1 < lines.size() && lines[p1][0] == 'C' && cutHead(lines[p1].c_str(), i2, a2, r2) && i2 == i && a2 == a && r2 <= 2) p1++;
                string key = to_string(tiles[i]) + "|" + to_string(a);
                for (size_t q = p0; q < p1; q++) { key += "|"; key += cutTail(lines[q]); }
                auto it = staticMemo.find(key);
                if (it != staticMemo.end()) {
                    for (size_t q = p0; q < p1; q++) { int qi, qa, qr, qx, qy; char s1[64], s2[64], s3[64];
                        need(sscanf(lines[q].c_str() + 1, "%d %d %63s %63s %63s %d %d %d", &qi, &qa, s1, s2, s3, &qr, &qx, &qy) == 8, "C line");
                        if (qr == 2) { need(assignedSet.count(qx) && qx != tiles[i], "avoid mark not assigned"); usedSet.insert(qx); } }
                    S.P[i][a] = it->second; S.pid[i][a] = idCounter++; S.tid[i] = idCounter++; nMemo += (long)(p1 - p0);
                } else {
                    for (size_t q = p0; q < p1; q++) applyCut(S, lines[q].c_str());
                    staticMemo[key] = S.P[i][a];
                }
                S.fresh[i][a] = 0; nCuts += (long)(p1 - p0); pos = p1;
            } else { applyCut(S, ln); S.fresh[i][a] = 0; nCuts++; }
        } else if (op == 'G') {
            int j, n, off = 0; need(sscanf(ln + 1, "%d %d%n", &j, &n, &off) == 2, "G line"); need(j >= 0 && j < NT && n >= 0, "G index");
            const char* q = ln + 1 + off; vector<LP> pts;
            for (int k = 0; k < n; k++) { long gx, gy; int o2 = 0; need(sscanf(q, "%ld %ld%n", &gx, &gy, &o2) == 2, "G point"); q += o2; pts.push_back(LP(gx, gy)); }
            for (int b = 0; b < K; b++) { const Poly& Pb = S.P[j][b]; if (Pb.empty()) continue;
                for (auto& f : inner[b].f) { Rat mn; bool first = true; for (auto& c : Pb) { Rat d = dotR(f.n, c); if (first || lt(d, mn)) { mn = d; first = false; } }
                    for (auto& g : pts) need(le(dotR(f.n, HV{ Z(g.first), Z(g.second), Z(GL) }) - mn, f.h), "forced-interior point"); } }
            vector<LP> all = S.G[j]; all.insert(all.end(), pts.begin(), pts.end()); S.G[j] = hullL(all); nG++;
        } else if (op == 'H') {
            printf("HLEAF %ld\n", nH);
            for (int i = 0; i < NT; i++) {
                printf("HT %d %d bins", i, tiles[i]); int a0 = -1; bool any = false;
                for (int a = 0; a <= K; a++) { bool live = a < K && !S.P[i][a].empty(); if (live && a0 < 0) a0 = a; if (!live && a0 >= 0) { printf(" %d-%d", a0, a - 1); a0 = -1; } if (live) any = true; }
                if (any) { const long dx[8] = { 1, -1, 0, 0, 1, -1, -1, 1 }, dy[8] = { 0, 0, 1, -1, 1, -1, 1, -1 };
                    printf(" r");
                    for (int d = 0; d < 8; d++) { IV nn{ Z(dx[d]), Z(dy[d]) }; Rat best; bool first = true;
                        for (int a = 0; a < K; a++) { if (S.P[i][a].empty()) continue; Rat v = maxDot(nn, S.P[i][a]); if (first || lt(best, v)) { best = v; first = false; } }
                        printRat(best); } }
                printf("\n");
            }
            nH++; return;
        } else if (op == 'E') {
            int i; need(sscanf(ln + 1, "%d", &i) == 1 && i >= 0 && i < NT, "E line");
            for (auto& P : S.P[i]) need(P.empty(), "tile not empty at E");
            nLeaves++; return;
        } else if (op == 'M') {
            int i, j; long x, y; need(sscanf(ln + 1, "%d %d %ld %ld", &i, &j, &x, &y) == 4 && i != j && i >= 0 && j >= 0 && i < NT && j < NT, "M line");
            for (int t : { i, j }) { vector<LP>& H = S.G[t]; int n = (int)H.size(); need(n >= 3, "M needs proper polygons");
                for (int k = 0; k < n; k++) { const LP& p = H[k]; const LP& q = H[(k + 1) % n];
                    need((__int128)(q.first - p.first) * (y - p.second) - (__int128)(q.second - p.second) * (x - p.first) > 0, "M point not strictly inside"); } }
            nLeaves++; return;
        } else if (op == 'S') {
            int i, kind; char sv[64]; need(sscanf(ln + 1, "%d %d %63s", &i, &kind, sv) == 3 && i >= 0 && i < NT && kind >= 0 && kind <= 2, "S line");
            Z val; need(mpz_set_str(val.v, sv, 10) == 0, "S value"); nSplits++;
            for (int side = 0; side < 2; side++) {
                State C = S;
                for (int a = 0; a < K; a++) { Poly& P = C.P[i][a]; if (P.empty()) continue;
                    if (kind == 2) { long v = mpz_get_si(val.v); if (side == 0 ? (a >= v) : (a < v)) { P.clear(); C.pid[i][a] = idCounter++; } }
                    else { Z A(kind == 0 ? 1 : 0), B(kind == 1 ? 1 : 0);
                        P = side == 0 ? clipP(P, A, B, val, Z(1024)) : clipP(P, -A, -B, -val, Z(1024)); C.pid[i][a] = idCounter++; } }
                C.tid[i] = idCounter++;
                node(C);
            }
            return;
        } else throw Reject("unknown line");
    }
}

// One certificate file.  Geometry tables and the memo of static runs are kept between files as long
// as the exact problem data (board, core, marks, grid) are textually identical.
static string lastSig;
static bool processFile(const char* path) {
    FILE* f = !strcmp(path, "-") ? stdin : fopen(path, "r");
    if (!f) { printf("REJECT %s cannot open\n", path); return false; }
    lines.clear(); pos = 0; tiles.clear(); assignedSet.clear(); usedSet.clear(); rHalf.clear(); rBins.clear(); nH = 0;
    nCuts = nPair = nBan = nG = nLeaves = nSplits = nMemo = 0; supCache.clear(); phiCache.clear(); phiHas.clear();
    try {
        static char buf[1 << 16]; bool inProof = false; vector<pair<long, long>> grid; string sig; vector<pair<Rat, Rat>> mk; Rat Lx, Rx;
        while (fgets(buf, sizeof buf, f)) {
            size_t n = strlen(buf); while (n && (buf[n - 1] == '\n' || buf[n - 1] == '\r')) buf[--n] = 0;
            if (!n) continue;
            if (inProof) { lines.push_back(buf); continue; }
            char key[32]; int off = 0; sscanf(buf, "%31s%n", key, &off); const char* rest = buf + off;
            if (!strcmp(key, "L")) { char s[256]; sscanf(rest, "%255s", s); Lx = parseFr(s); sig += buf; sig += ";"; }
            else if (!strcmp(key, "RHO")) { char s[256]; sscanf(rest, "%255s", s); Rx = parseFr(s); sig += buf; sig += ";"; }
            else if (!strcmp(key, "MARKS")) { int nm = atoi(rest); sig += buf; sig += ";"; for (int k = 0; k < nm; k++) { char a[256], b[256]; need(fgets(buf, sizeof buf, f) && sscanf(buf, "%255s %255s", a, b) == 2, "mark line"); mk.push_back(make_pair(parseFr(a), parseFr(b))); sig += a; sig += ","; sig += b; sig += ";"; } }
            else if (!strcmp(key, "GRID")) { int ng = atoi(rest); sig += buf; sig += ";"; for (int k = 0; k < ng; k++) { long p, q; need(fgets(buf, sizeof buf, f) && sscanf(buf, "%ld %ld", &p, &q) == 2, "grid line"); grid.push_back(make_pair(p, q)); sig += to_string(p) + "/" + to_string(q) + ";"; } }
            else if (!strcmp(key, "TILES") || !strcmp(key, "ASSIGNED")) { int cnt, o2 = 0; sscanf(rest, "%d%n", &cnt, &o2); const char* q = rest + o2;
                for (int k = 0; k < cnt; k++) { int v, o3 = 0; need(sscanf(q, "%d%n", &v, &o3) == 1, "index list"); q += o3; if (key[0] == 'T') tiles.push_back(v); else assignedSet.insert(v); } }
            else if (!strcmp(key, "RHALF")) { RHalf h; char a[64], b[64], c[64]; need(sscanf(rest, "%d %63s %63s %63s", &h.i, a, b, c) == 4, "RHALF line");
                need(mpz_set_str(h.A.v, a, 10) == 0 && mpz_set_str(h.B.v, b, 10) == 0 && mpz_set_str(h.C.v, c, 10) == 0, "RHALF numbers"); need(sgn(h.A) != 0 || sgn(h.B) != 0, "RHALF normal"); rHalf.push_back(h); }
            else if (!strcmp(key, "RBINS")) { RBins b; need(sscanf(rest, "%d %d %d", &b.i, &b.lo, &b.hi) == 3, "RBINS line"); rBins.push_back(b); }
            else if (!strcmp(key, "PROOF")) inProof = true;
            else throw Reject("unknown header key");
        }
        if (f != stdin) fclose(f);
        need(inProof, "no proof");
        if (sig != lastSig) {            // new problem data: rebuild everything that depends on it
            lastSig.clear(); staticMemo.clear(); pairTabB.clear(); suppTab.clear(); U.clear(); R.clear(); inner.clear();
            L = Lx; RHO = Rx; marks = mk; K = (int)grid.size() - 1; need(K >= 1, "sizes");
            need(sgn(RHO.n) > 0 && lt(RHO + Rat(Z(1), Z(GL)), Rat(Z(1), Z(2))), "rho: seed rule needs rho + 2^-22 < 1/2");
            for (size_t i = 0; i < marks.size(); i++) for (size_t j = i + 1; j < marks.size(); j++) need(cmp(marks[i].first, marks[j].first) != 0 || cmp(marks[i].second, marks[j].second) != 0, "marks not distinct");
            need(grid[0].first == 0 && grid[K].first == grid[K].second, "grid must run from t=0 to t=1");
            for (int k = 0; k < K; k++) need((__int128)grid[k].first * grid[k + 1].second < (__int128)grid[k + 1].first * grid[k].second && grid[k].second > 0 && grid[k + 1].second > 0, "grid not increasing");
            for (auto& g : grid) { Z p(g.first), q(g.second); U.push_back(IV{ q * q - p * p, Z(2) * p * q }); R.push_back(q * q + p * p); }
            for (int a = 0; a < K; a++) inner.push_back(makeInner(a));
            lastSig = sig;
        }
        NT = (int)tiles.size(); need(NT >= 1, "no tiles");
        { set<int> st(tiles.begin(), tiles.end()); need((int)st.size() == NT, "tiles not distinct"); for (int t : tiles) need(t >= 0 && t < (int)marks.size() && assignedSet.count(t), "tile must be an assigned mark"); }
        for (int t : tiles) usedSet.insert(t);
        State S; S.P.assign(NT, vector<Poly>(K)); S.pid.assign(NT, vector<long>(K)); S.tid.assign(NT, 0); S.G.resize(NT); S.fresh.assign(NT, vector<char>(K, 1));
        for (int i = 0; i < NT; i++) {
            for (int a = 0; a < K; a++) {
                // wall inset: h(theta) = (cos + sin)/2 is concave on [0, pi/2]; its minimum over the bin is at an endpoint
                Rat h1(U[a].x + U[a].y, Z(2) * R[a]), h2(U[a + 1].x + U[a + 1].y, Z(2) * R[a + 1]); Rat h = lt(h1, h2) ? h1 : h2; Rat hi = L - h;
                if (le(h, hi)) { Z D = h.d * hi.d; Z lo = h.n * hi.d, up = hi.n * h.d;
                    Poly P; HV c1{ lo, lo, D }, c2{ up, lo, D }, c3{ up, up, D }, c4{ lo, up, D }; normalize(c1); normalize(c2); normalize(c3); normalize(c4);
                    P.push_back(c1); P.push_back(c2); P.push_back(c3); P.push_back(c4); S.P[i][a] = P; }
                S.pid[i][a] = idCounter++;
            }
            S.tid[i] = idCounter++;
            // seed of the forced interior: lattice point nearest to the mark (within 2^-23 per coordinate)
            const pair<Rat, Rat>& m = marks[tiles[i]]; long g[2]; const Rat* cs[2] = { &m.first, &m.second };
            for (int c = 0; c < 2; c++) { Z num = cs[c]->n * Z(2 * GL) + cs[c]->d, den = cs[c]->d * Z(2), q; mpz_fdiv_q(q.v, num.v, den.v); g[c] = mpz_get_si(q.v);
                Rat diff = Rat(Z(g[c]), Z(GL)) - *cs[c]; if (sgn(diff.n) < 0) diff.n = -diff.n; need(le(diff, Rat(Z(1), Z(2 * GL))), "seed"); }
            S.G[i].push_back(LP(g[0], g[1]));
        }
        // F1: initial restrictions, applied exactly; a restricted tile is no longer "fresh" (no memo of static runs)
        { vector<vector<char>> allow(NT);
          for (auto& b : rBins) { need(b.i >= 0 && b.i < NT, "RBINS tile"); if (allow[b.i].empty()) allow[b.i].assign(K, 0); for (int a = max(0, b.lo); a <= min(K - 1, b.hi); a++) allow[b.i][a] = 1; }
          for (int i = 0; i < NT; i++) if (!allow[i].empty()) { for (int a = 0; a < K; a++) { if (!allow[i][a]) S.P[i][a].clear(); S.fresh[i][a] = 0; S.pid[i][a] = idCounter++; } S.tid[i] = idCounter++; }
          for (auto& h : rHalf) { need(h.i >= 0 && h.i < NT, "RHALF tile");
              for (int a = 0; a < K; a++) { Poly& P = S.P[h.i][a]; if (!P.empty()) P = clipP(P, h.A, h.B, h.C, Z(1024)); S.fresh[h.i][a] = 0; S.pid[h.i][a] = idCounter++; } S.tid[h.i] = idCounter++; } }
        node(S);
        need(pos == lines.size(), "trailing lines");
    } catch (Reject& e) { printf("REJECT %s %s (line %zu)\n", path, e.what(), pos); fflush(stdout); return false; }
    printf("ACCEPT %s cuts=%ld memo=%ld pair=%ld ban=%ld gsteps=%ld leaves=%ld splits=%ld hleaves=%ld rhalf=%d rbins=%d tiles=", path, nCuts, nMemo, nPair, nBan, nG, nLeaves, nSplits, nH, (int)rHalf.size(), (int)rBins.size());
    for (int t : tiles) printf("%d,", t);
    printf(" used="); for (int t : usedSet) printf("%d,", t); printf("\n"); fflush(stdout);
    return true;
}

int main(int argc, char** argv) {
    mp_set_memory_functions(poolAlloc, poolRealloc, poolFree);
    if (argc < 2) { printf("usage: checker_fast file.cert [...]   (or a single '@list' file naming the certificates)\n"); return 2; }
    vector<string> files;
    if (argv[1][0] == '@') { FILE* f = fopen(argv[1] + 1, "r"); if (!f) return 2; char b[4096]; while (fgets(b, sizeof b, f)) { size_t n = strlen(b); while (n && (b[n - 1] == '\n' || b[n - 1] == '\r')) b[--n] = 0; if (n) files.push_back(b); } fclose(f); }
    else for (int k = 1; k < argc; k++) files.push_back(argv[k]);
    int bad = 0;
    for (auto& p : files) if (!processFile(p.c_str())) bad++;
    return bad ? 1 : 0;
}

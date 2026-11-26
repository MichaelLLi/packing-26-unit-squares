// e1check_ctl.cpp -- copy of e1check.cpp whose only change is that the FUZZ line also prints the number of reasons
// that held per reason code (used by sens.py).  The production records were made with e1check.cpp.
// e1check.cpp -- independent exact checker for the exclusion certificates of SPEC.md (agent e1).
//
// Written from SPEC.md and my own derivations only.  All decisions are exact integer comparisons
// (GMP mpz).  The overlap reason (r = 4) is first tried with an integer bracket filter: every
// polygon vertex carries floor(x * 2^56), floor(y * 2^56) computed exactly, and a sufficient
// inequality is tested in 128-bit integer arithmetic; if the filter cannot decide, the exact
// rational inequality is evaluated.  No floating point is used anywhere.  --nofilter disables
// the filter (every r = 4 inequality is then evaluated exactly).
//
// Usage:
//   e1check CONFIG.txt CERT u1,u2,...            check one certificate for the class U
//   e1check CONFIG.txt @LIST                     LIST has lines "CERT u1,u2,..."
//   options: --nofilter, --trace POSES [--fuzz SEED NCUTS DELTA_LOG2]
// CONFIG.txt (written by my own script from the board's json):
//   L p/q / RHO p/q / N n / MARKS k / k lines "x y"
// Step types G, M and reason r = 3 are not implemented: a certificate that contains one is rejected.
//
// Build: g++ -O2 -std=c++17 -o e1check e1check.cpp -lgmp

#include <gmp.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
#include <string>
#include <vector>
#include <map>
#include <algorithm>

typedef __int128 i128;
static const int FS = 56;                 // fixed-point shift of the integer brackets

struct Rej { std::string m; };
[[noreturn]] static void rej(const std::string& s) { throw Rej{s}; }
struct Internal { std::string m; };
[[noreturn]] static void internal(const std::string& s) { throw Internal{s}; }

// ------------------------------------------------------------------ integers
struct Z {
    mpz_t v;
    Z() { mpz_init(v); }
    Z(const Z& o) { mpz_init_set(v, o.v); }
    Z(Z&& o) noexcept { mpz_init(v); mpz_swap(v, o.v); }
    explicit Z(long long x) { mpz_init(v); set_ll(x); }
    ~Z() { mpz_clear(v); }
    Z& operator=(const Z& o) { if (this != &o) mpz_set(v, o.v); return *this; }
    Z& operator=(Z&& o) noexcept { mpz_swap(v, o.v); return *this; }
    void set_ll(long long x) {                       // long is 32 bits on Windows: never use mpz_set_si
        unsigned long long u = x < 0 ? 0ULL - (unsigned long long)x : (unsigned long long)x;
        mpz_import(v, 1, 1, sizeof(u), 0, 0, &u);
        if (x < 0) mpz_neg(v, v);
    }
    int sgn() const { return mpz_sgn(v); }
};
static Z operator+(const Z& a, const Z& b) { Z r; mpz_add(r.v, a.v, b.v); return r; }
static Z operator-(const Z& a, const Z& b) { Z r; mpz_sub(r.v, a.v, b.v); return r; }
static Z operator*(const Z& a, const Z& b) { Z r; mpz_mul(r.v, a.v, b.v); return r; }
static Z operator-(const Z& a) { Z r; mpz_neg(r.v, a.v); return r; }
static bool operator<(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) < 0; }
static bool operator>(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) > 0; }
static bool operator<=(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) <= 0; }
static bool operator>=(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) >= 0; }
static bool operator==(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) == 0; }
static bool operator!=(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) != 0; }
static Z zgcd(const Z& a, const Z& b) { Z r; mpz_gcd(r.v, a.v, b.v); return r; }
static Z zdivexact(const Z& a, const Z& b) { Z r; mpz_divexact(r.v, a.v, b.v); return r; }
static Z zabs(const Z& a) { Z r; mpz_abs(r.v, a.v); return r; }
static bool to_i64(const Z& a, int64_t& out) {
    if (mpz_sgn(a.v) == 0) { out = 0; return true; }
    if (mpz_sizeinbase(a.v, 2) > 62) return false;
    unsigned long long w[2] = {0, 0}; size_t cnt = 0;
    mpz_export(w, &cnt, -1, 8, 0, 0, a.v);
    out = mpz_sgn(a.v) < 0 ? -(int64_t)w[0] : (int64_t)w[0];
    return true;
}
static bool to_i128(const Z& a, i128& out) {
    if (mpz_sgn(a.v) == 0) { out = 0; return true; }
    if (mpz_sizeinbase(a.v, 2) > 122) return false;
    unsigned long long w[3] = {0, 0, 0}; size_t cnt = 0;
    mpz_export(w, &cnt, -1, 8, 0, 0, a.v);
    unsigned __int128 u = ((unsigned __int128)w[1] << 64) | w[0];
    out = mpz_sgn(a.v) < 0 ? -(i128)u : (i128)u;
    return true;
}
static std::string zstr(const Z& a) { char* s = mpz_get_str(nullptr, 10, a.v); std::string r(s); free(s); return r; }

// ------------------------------------------------------------------ rationals (set-up code only)
struct Q {
    Z n, d;                                           // d > 0, gcd(n, d) = 1
    Q() { d.set_ll(1); }
    Q(const Z& a, const Z& b) : n(a), d(b) { norm(); }
    explicit Q(long long x) { n.set_ll(x); d.set_ll(1); }
    void norm() {
        if (d.sgn() == 0) internal("zero denominator");
        if (d.sgn() < 0) { n = -n; d = -d; }
        Z g = zgcd(n, d);
        if (mpz_cmp_ui(g.v, 1) != 0) { n = zdivexact(n, g); d = zdivexact(d, g); }
    }
};
static Q operator+(const Q& a, const Q& b) { return Q(a.n * b.d + b.n * a.d, a.d * b.d); }
static Q operator-(const Q& a, const Q& b) { return Q(a.n * b.d - b.n * a.d, a.d * b.d); }
static Q operator*(const Q& a, const Q& b) { return Q(a.n * b.n, a.d * b.d); }
static Q operator/(const Q& a, const Q& b) { if (b.n.sgn() == 0) internal("division by zero"); return Q(a.n * b.d, a.d * b.n); }
static Q operator-(const Q& a) { Q r = a; r.n = -r.n; return r; }
static int qcmp(const Q& a, const Q& b) { Z l = a.n * b.d, r = b.n * a.d; return mpz_cmp(l.v, r.v); }
static bool operator==(const Q& a, const Q& b) { return a.n == b.n && a.d == b.d; }

static bool parse_frac(const std::string& s, Q& out) {
    std::string a = s, b = "1";
    size_t p = s.find('/');
    if (p != std::string::npos) { a = s.substr(0, p); b = s.substr(p + 1); }
    auto ok = [](const std::string& t, bool sign) {
        if (t.empty()) return false;
        size_t i = 0; if (sign && (t[0] == '-' || t[0] == '+')) i = 1;
        if (i >= t.size()) return false;
        for (; i < t.size(); i++) if (t[i] < '0' || t[i] > '9') return false;
        return true;
    };
    if (!ok(a, true) || !ok(b, false)) return false;
    Z n, d;
    if (mpz_set_str(n.v, a[0] == '+' ? a.c_str() + 1 : a.c_str(), 10) != 0) return false;
    if (mpz_set_str(d.v, b.c_str(), 10) != 0) return false;
    if (d.sgn() <= 0) return false;
    out = Q(n, d);
    return true;
}

// ------------------------------------------------------------------ text
struct Lines {
    std::string buf; size_t pos = 0; long lineno = 0;
    bool load(const std::string& path) {
        FILE* f = fopen(path.c_str(), "rb"); if (!f) return false;
        char tmp[1 << 16]; size_t k;
        while ((k = fread(tmp, 1, sizeof tmp, f)) > 0) buf.append(tmp, k);
        fclose(f); return true;
    }
    // next non-blank line, split into tokens; false at end of file
    bool next(std::vector<std::string>& tok) {
        while (pos < buf.size()) {
            size_t e = buf.find('\n', pos); if (e == std::string::npos) e = buf.size();
            size_t a = pos, b = e; pos = e + 1; lineno++;
            tok.clear();
            size_t i = a;
            while (i < b) {
                while (i < b && (buf[i] == ' ' || buf[i] == '\t' || buf[i] == '\r')) i++;
                size_t j = i;
                while (j < b && !(buf[j] == ' ' || buf[j] == '\t' || buf[j] == '\r')) j++;
                if (j > i) tok.emplace_back(buf, i, j - i);
                i = j;
            }
            if (!tok.empty()) return true;
        }
        return false;
    }
};
static bool parse_i64(const std::string& s, int64_t& out) {
    size_t i = 0; bool neg = false;
    if (s.empty()) return false;
    if (s[0] == '-') { neg = true; i = 1; }
    if (i >= s.size() || s.size() - i > 18) return false;
    int64_t v = 0;
    for (; i < s.size(); i++) { if (s[i] < '0' || s[i] > '9') return false; v = v * 10 + (s[i] - '0'); }
    out = neg ? -v : v; return true;
}
static int64_t need_i64(const std::string& s, long line) {
    int64_t v; if (!parse_i64(s, v)) rej("line " + std::to_string(line) + ": bad integer '" + s + "'"); return v;
}

// ------------------------------------------------------------------ problem data
struct Config { Q L, rho; int n = 0; std::vector<Q> mx, my; };

static Config load_config(const std::string& path) {
    Lines f; if (!f.load(path)) { fprintf(stderr, "cannot read config %s\n", path.c_str()); exit(2); }
    Config c; std::vector<std::string> t; int k = -1;
    while (f.next(t)) {
        if (t[0] == "L" && t.size() == 2) { if (!parse_frac(t[1], c.L)) { fprintf(stderr, "bad L\n"); exit(2); } }
        else if (t[0] == "RHO" && t.size() == 2) { if (!parse_frac(t[1], c.rho)) { fprintf(stderr, "bad RHO\n"); exit(2); } }
        else if (t[0] == "N" && t.size() == 2) c.n = atoi(t[1].c_str());
        else if (t[0] == "MARKS" && t.size() == 2) {
            k = atoi(t[1].c_str());
            for (int i = 0; i < k; i++) {
                Q x, y;
                if (!f.next(t) || t.size() != 2 || !parse_frac(t[0], x) || !parse_frac(t[1], y)) { fprintf(stderr, "bad mark\n"); exit(2); }
                c.mx.push_back(x); c.my.push_back(y);
            }
        } else { fprintf(stderr, "bad config line %ld\n", f.lineno); exit(2); }
    }
    if (k < 1 || c.n < 1 || c.n > k) { fprintf(stderr, "incomplete config\n"); exit(2); }
    return c;
}

// ------------------------------------------------------------------ angle grid and inner shapes
struct Bin {
    Z VD; Z VX[12], VY[12];              // inner shape vertices (VX, VY) / VD, VD > 0
    Z NX[12], NY[12];                    // facet normals, primitive integer vectors
    Z HN[12];                            // facet k: N.z <= HN[k] / VD
    int64_t nx[12], ny[12]; bool nok[12];
};
struct Geo {
    int K = 0;
    std::vector<Z> gp, gq;               // breakpoints t_j = gp/gq
    std::vector<Z> Ux, Uy, R;            // U_j, R_j
    std::vector<Bin> bin;
    std::vector<Z> TN, TD;               // T(a, b, k) = supp_Ia(N_ak) + supp_Ib(N_ak) = TN / TD
    std::vector<i128> TL; std::vector<char> TLok;   // floor(T * 2^FS)
    size_t tix(int a, int b, int k) const { return ((size_t)a * K + b) * 12 + k; }
};

static void rotJ(const Z& x, const Z& y, int e, Z& ox, Z& oy) {      // J^e (x, y), J(x, y) = (-y, x)
    switch (e & 3) {
        case 0: ox = x; oy = y; break;
        case 1: ox = -y; oy = x; break;
        case 2: ox = -x; oy = -y; break;
        default: ox = y; oy = -x; break;
    }
}

static Geo* build_geo(const std::vector<Z>& gp, const std::vector<Z>& gq) {
    Geo* g = new Geo; int K = (int)gp.size() - 1; g->K = K; g->gp = gp; g->gq = gq;
    if (K < 1) rej("grid: fewer than two breakpoints");
    for (int j = 0; j <= K; j++) {
        if (gq[j].sgn() <= 0 || gp[j].sgn() < 0) rej("grid: bad breakpoint");
        if (j > 0 && !(gp[j - 1] * gq[j] < gp[j] * gq[j - 1])) rej("grid: breakpoints not increasing");
        g->Ux.push_back(gq[j] * gq[j] - gp[j] * gp[j]);
        Z two(2); g->Uy.push_back(two * gp[j] * gq[j]);
        g->R.push_back(gq[j] * gq[j] + gp[j] * gp[j]);
    }
    if (gp[0].sgn() != 0) rej("grid: t_0 is not 0");
    if (gp[K] != gq[K]) rej("grid: t_K is not 1");
    g->bin.resize(K);
    Z one(1), two(2), four(4);
    for (int a = 0; a < K; a++) {
        const Z &ax = g->Ux[a], &ay = g->Uy[a], &Ra = g->R[a], &bx = g->Ux[a + 1], &by = g->Uy[a + 1], &Rb = g->R[a + 1];
        Z dot = ax * bx + ay * by, cross = ax * by - ay * bx;
        if (dot.sgn() <= 0) rej("grid: bin " + std::to_string(a) + " is not narrower than a quarter turn");
        if (cross.sgn() <= 0) rej("grid: bin " + std::to_string(a) + " has no positive width");
        // vertices by the formula of the specification (verified below, not trusted)
        Q Ax(ax, two * Ra), Ay(ay, two * Ra), Bx(bx, two * Rb), By(by, two * Rb);
        Q lam(Ra * Rb - cross, two * dot);
        Q Kx = Bx - lam * Q(by, Rb), Ky = By + lam * Q(bx, Rb);
        Q vx[12], vy[12];
        Q bxs[3] = {Ax, Bx, Kx}, bys[3] = {Ay, By, Ky};
        for (int r = 0; r < 4; r++) for (int s = 0; s < 3; s++) {
            Q x = bxs[s], y = bys[s];
            for (int i = 0; i < r; i++) { Q nx = -y, ny = x; x = nx; y = ny; }
            vx[3 * r + s] = x; vy[3 * r + s] = y;
        }
        // (i) every vertex lies in the unit square of every angle of the bin
        Q half(one, two), quarter(one, four);
        for (int k = 0; k < 12; k++) {
            Q n2 = vx[k] * vx[k] + vy[k] * vy[k];
            for (int e = 0; e < 4; e++) {
                Z e1x, e1y, e2x, e2y; rotJ(ax, ay, e, e1x, e1y); rotJ(bx, by, e, e2x, e2y);
                Q E1x(e1x, Ra), E1y(e1y, Ra), E2x(e2x, Rb), E2y(e2y, Rb);
                Q c1 = E1x * vy[k] - E1y * vx[k];            // e(theta_a) x p
                Q c2 = vx[k] * E2y - vy[k] * E2x;            // p x e(theta_a+1)
                bool incone = c1.n.sgn() >= 0 && c2.n.sgn() >= 0;
                if (incone) { if (qcmp(n2, quarter) > 0) rej("inner shape: vertex outside (cone case), bin " + std::to_string(a)); }
                else {
                    if (qcmp(E1x * vx[k] + E1y * vy[k], half) > 0 || qcmp(E2x * vx[k] + E2y * vy[k], half) > 0)
                        rej("inner shape: vertex outside (endpoint case), bin " + std::to_string(a));
                }
            }
        }
        // central symmetry (used by the overlap reason)
        for (int k = 0; k < 6; k++) if (!(vx[k + 6] == -vx[k]) || !(vy[k + 6] == -vy[k])) rej("inner shape: not centrally symmetric");
        // common denominator
        Bin& B = g->bin[a];
        Z den(1);
        for (int k = 0; k < 12; k++) {
            Z l1 = zdivexact(den * vx[k].d, zgcd(den, vx[k].d)); den = l1;
            Z l2 = zdivexact(den * vy[k].d, zgcd(den, vy[k].d)); den = l2;
        }
        B.VD = den;
        for (int k = 0; k < 12; k++) { B.VX[k] = vx[k].n * zdivexact(den, vx[k].d); B.VY[k] = vy[k].n * zdivexact(den, vy[k].d); }
        // (ii) convex, counter-clockwise; facet normals
        for (int k = 0; k < 12; k++) {
            int k2 = (k + 1) % 12;
            Z nx = B.VY[k2] - B.VY[k], ny = B.VX[k] - B.VX[k2];
            if (nx.sgn() == 0 && ny.sgn() == 0) rej("inner shape: degenerate edge");
            Z gg = zgcd(nx, ny); nx = zdivexact(nx, gg); ny = zdivexact(ny, gg);
            Z h = nx * B.VX[k] + ny * B.VY[k];
            for (int w = 0; w < 12; w++) if (nx * B.VX[w] + ny * B.VY[w] > h) rej("inner shape: not convex / not counter-clockwise");
            B.NX[k] = nx; B.NY[k] = ny; B.HN[k] = h;
            B.nok[k] = to_i64(nx, B.nx[k]) && to_i64(ny, B.ny[k]) && mpz_sizeinbase(nx.v, 2) <= 56 && mpz_sizeinbase(ny.v, 2) <= 56;
        }
    }
    // overlap thresholds
    g->TN.resize((size_t)K * K * 12); g->TD.resize((size_t)K * K * 12); g->TL.resize((size_t)K * K * 12); g->TLok.resize((size_t)K * K * 12);
    for (int a = 0; a < K; a++) for (int k = 0; k < 12; k++) {
        const Bin& A = g->bin[a];
        for (int b = 0; b < K; b++) {
            const Bin& B = g->bin[b];
            Z ma, mb;
            for (int w = 0; w < 12; w++) {
                Z da = A.NX[k] * A.VX[w] + A.NY[k] * A.VY[w]; if (w == 0 || da > ma) ma = da;
                Z db = A.NX[k] * B.VX[w] + A.NY[k] * B.VY[w]; if (w == 0 || db > mb) mb = db;
            }
            size_t ix = g->tix(a, b, k);
            g->TN[ix] = ma * B.VD + mb * A.VD; g->TD[ix] = A.VD * B.VD;
            Z fl; mpz_mul_2exp(fl.v, g->TN[ix].v, FS); mpz_fdiv_q(fl.v, fl.v, g->TD[ix].v);
            i128 t; g->TLok[ix] = to_i128(fl, t) ? 1 : 0; g->TL[ix] = t;
        }
    }
    return g;
}

// ------------------------------------------------------------------ polygons
struct Vtx { Z X, Y, D; int64_t fx = 0, fy = 0; };       // point (X, Y) / D, D > 0, gcd 1; fx = floor(x 2^FS)
typedef std::vector<Vtx> Poly;                            // convex, counter-clockwise, no repeated vertex

static void finish(Vtx& v) {
    if (v.D.sgn() == 0) internal("vertex with zero denominator");
    if (v.D.sgn() < 0) { v.X = -v.X; v.Y = -v.Y; v.D = -v.D; }
    Z g = zgcd(zgcd(v.X, v.Y), v.D);
    if (mpz_cmp_ui(g.v, 1) != 0) { v.X = zdivexact(v.X, g); v.Y = zdivexact(v.Y, g); v.D = zdivexact(v.D, g); }
    Z t;
    mpz_mul_2exp(t.v, v.X.v, FS); mpz_fdiv_q(t.v, t.v, v.D.v); if (!to_i64(t, v.fx)) internal("coordinate too large");
    mpz_mul_2exp(t.v, v.Y.v, FS); mpz_fdiv_q(t.v, t.v, v.D.v); if (!to_i64(t, v.fy)) internal("coordinate too large");
}
static Vtx make_vtx(const Q& x, const Q& y) {
    Vtx v; v.X = x.n * y.d; v.Y = y.n * x.d; v.D = x.d * y.d; finish(v); return v;
}
static bool same(const Vtx& a, const Vtx& b) { return a.X == b.X && a.Y == b.Y && a.D == b.D; }

// Half-plane a x + b y <= c / den  (a, b, c, den integers, den > 0).
// keep = P intersected with the closed half-plane, rem = vertices of P intersected with {a x + b y >= c/den}.
static void clip(const Poly& P, const Z& a, const Z& b, const Z& c, const Z& den, Poly& keep, std::vector<Vtx>& rem) {
    keep.clear(); rem.clear();
    size_t n = P.size(); if (n == 0) return;
    std::vector<Z> s(n); std::vector<int> sg(n);
    for (size_t k = 0; k < n; k++) { s[k] = den * (a * P[k].X + b * P[k].Y) - c * P[k].D; sg[k] = s[k].sgn(); }
    for (size_t k = 0; k < n; k++) {
        size_t k2 = (k + 1) % n;
        if (sg[k] <= 0) keep.push_back(P[k]);
        if (sg[k] >= 0) rem.push_back(P[k]);
        if (n >= 2 && sg[k] * sg[k2] < 0) {
            Vtx v;
            v.X = s[k2] * P[k].X - s[k] * P[k2].X; v.Y = s[k2] * P[k].Y - s[k] * P[k2].Y; v.D = s[k2] * P[k].D - s[k] * P[k2].D;
            finish(v);
            if ((den * (a * v.X + b * v.Y) - c * v.D).sgn() != 0) internal("crossing point not on the line");
            keep.push_back(v); rem.push_back(v);
        }
    }
    // remove repeated vertices (cyclically) from keep
    Poly out;
    for (size_t k = 0; k < keep.size(); k++) if (out.empty() || !same(out.back(), keep[k])) out.push_back(keep[k]);
    while (out.size() >= 2 && same(out.front(), out.back())) out.pop_back();
    keep.swap(out);
}

// ------------------------------------------------------------------ checker state
struct Stats { long cuts = 0, r[5] = {0, 0, 0, 0, 0}, noop = 0, splits = 0, leaves = 0, fb = 0, filt = 0; };

struct Trace {                        // positive control: a concrete family of squares followed through the tree
    bool on = false;
    std::vector<Q> cx, cy, t;         // per tile: centre and t = tan(theta/2)
    std::vector<std::vector<char>> in;// in[i][a]: angle of tile i in bin a and centre in P[i][a]
    bool live = true;
    long hits = 0;                    // accepted steps that removed the family (soundness violations)
    long checked = 0;                 // cuts whose removed piece contained the pose (with reason evaluated)
    std::string first;
};

struct Ctx {
    const Config* cfg; Geo* geo; bool filter = true;
    int nm = 0, nt = 0, K = 0;
    std::vector<int> tiles; std::vector<char> assigned, used;
    Z MD; std::vector<Z> MX, MY;      // marks (MX, MY) / MD
    Z rn, rd;                         // rho = rn / rd
    std::vector<Poly> P;              // P[i * K + a]
    Stats st; Trace tr;
    Poly& poly(int i, int a) { return P[(size_t)i * K + a]; }
};

static inline i128 br_up(int64_t nx, int64_t ny, const Vtx& v) { return (i128)nx * (nx >= 0 ? v.fx + 1 : v.fx) + (i128)ny * (ny >= 0 ? v.fy + 1 : v.fy); }
static inline i128 br_lo(int64_t nx, int64_t ny, const Vtx& v) { return (i128)nx * (nx >= 0 ? v.fx : v.fx + 1) + (i128)ny * (ny >= 0 ? v.fy : v.fy + 1); }

// exact: for all p in Pj, w in X:  N.p - N.w < TN / TD
static bool pair_exact(const Z& NX, const Z& NY, const Z& TN, const Z& TD, const Poly& Pj, const std::vector<Vtx>& X) {
    std::vector<Z> dw(X.size());
    for (size_t w = 0; w < X.size(); w++) dw[w] = NX * X[w].X + NY * X[w].Y;
    for (size_t p = 0; p < Pj.size(); p++) {
        Z dp = NX * Pj[p].X + NY * Pj[p].Y;
        for (size_t w = 0; w < X.size(); w++) {
            Z lhs = TD * (dp * X[w].D - dw[w] * Pj[p].D), rhs = TN * Pj[p].D * X[w].D;
            if (!(lhs < rhs)) return false;
        }
    }
    return true;
}

// Reason r with parameters (x, y) for the removed piece X (non-empty vertex list) of tile i, bin a.
// Returns true if the reason holds on X; throws Rej for malformed parameters.  Does not change the polygons.
static bool reason_holds(Ctx& c, int i, int a, const std::vector<Vtx>& X, int r, int64_t x, int64_t y, bool count = true) {
    Geo& g = *c.geo; int mi = c.tiles[i];
    if (r == 0) {
        if (x < 0 || x > 3) rej("reason 0: axis index out of range");
        for (int k = a; k <= a + 1; k++) {
            Z ex, ey; rotJ(g.Ux[k], g.Uy[k], (int)x, ex, ey);
            Z rhs0 = c.rn * g.R[k] * c.MD;
            for (const Vtx& w : X) {
                Z ax = c.MX[mi] * w.D - w.X * c.MD, ay = c.MY[mi] * w.D - w.Y * c.MD;
                if (!(c.rd * (ex * ax + ey * ay) > rhs0 * w.D)) return false;
            }
        }
        return true;
    }
    if (r == 1) {
        if (x < 0 || x >= c.nm) rej("reason 1: mark index out of range");
        if (x == mi) rej("reason 1: the nearer mark is the mark of the tile");
        if (y < 0 || y > 3) rej("reason 1: axis index out of range");
        for (int k = a; k <= a + 1; k++) {
            Z ex, ey; rotJ(g.Ux[k], g.Uy[k], (int)y, ex, ey);
            for (const Vtx& w : X) {
                Z ax = c.MX[mi] * w.D - w.X * c.MD, ay = c.MY[mi] * w.D - w.Y * c.MD;
                Z bx = c.MX[x] * w.D - w.X * c.MD, by = c.MY[x] * w.D - w.Y * c.MD;
                Z lhs = ex * ax + ey * ay;
                Z e1 = ex * bx + ey * by;             // E . (m' - w)
                Z e2 = ex * by - ey * bx;             // (J E) . (m' - w)
                if (!(lhs > e1) || !(lhs > -e1) || !(lhs > e2) || !(lhs > -e2)) return false;
            }
        }
        return true;
    }
    if (r == 2) {
        if (x < 0 || x >= c.nm) rej("reason 2: mark index out of range");
        if (!c.assigned[x]) rej("reason 2: mark is not in ASSIGNED");
        if (x == mi) rej("reason 2: mark is the mark of the tile");
        const Bin& B = g.bin[a];
        for (const Vtx& w : X) {
            Z bx = c.MX[x] * w.D - w.X * c.MD, by = c.MY[x] * w.D - w.Y * c.MD;
            Z md = c.MD * w.D;
            for (int k = 0; k < 12; k++)
                if (!(B.VD * (B.NX[k] * bx + B.NY[k] * by) < B.HN[k] * md)) return false;
        }
        return true;
    }
    if (r == 4) {
        if (x < 0 || x >= c.nt) rej("reason 4: tile index out of range");
        if (x == i) rej("reason 4: tile paired with itself");
        int j = (int)x; const Bin& A = g.bin[a];
        i128 minLa[12];
        for (int k = 0; k < 12; k++) {
            i128 m = 0; bool first = true;
            if (A.nok[k]) for (const Vtx& w : X) { i128 v = br_lo(A.nx[k], A.ny[k], w); if (first || v < m) { m = v; first = false; } }
            minLa[k] = m;
        }
        for (int b = 0; b < c.K; b++) {
            const Poly& Pj = c.poly(j, b); if (Pj.empty()) continue;
            const Bin& B = g.bin[b];
            for (int k = 0; k < 12; k++) {
                // facet normal k of I_a
                size_t ix = g.tix(a, b, k); bool ok = false;
                if (c.filter && A.nok[k] && g.TLok[ix]) {
                    i128 mx = 0; bool first = true;
                    for (const Vtx& p : Pj) { i128 v = br_up(A.nx[k], A.ny[k], p); if (first || v > mx) { mx = v; first = false; } }
                    ok = (mx - minLa[k] < g.TL[ix]);
                }
                if (ok) { if (count) c.st.filt++; }
                else { if (count) c.st.fb++; if (!pair_exact(A.NX[k], A.NY[k], g.TN[ix], g.TD[ix], Pj, X)) return false; }
                // facet normal k of I_b
                ix = g.tix(b, a, k); ok = false;
                if (c.filter && B.nok[k] && g.TLok[ix]) {
                    i128 mx = 0, mn = 0; bool first = true;
                    for (const Vtx& p : Pj) { i128 v = br_up(B.nx[k], B.ny[k], p); if (first || v > mx) { mx = v; first = false; } }
                    first = true;
                    for (const Vtx& w : X) { i128 v = br_lo(B.nx[k], B.ny[k], w); if (first || v < mn) { mn = v; first = false; } }
                    ok = (mx - mn < g.TL[ix]);
                }
                if (ok) { if (count) c.st.filt++; }
                else { if (count) c.st.fb++; if (!pair_exact(B.NX[k], B.NY[k], g.TN[ix], g.TD[ix], Pj, X)) return false; }
            }
        }
        return true;
    }
    rej("reason " + std::to_string(r) + " is not implemented by this checker");
}

// ---- trace helpers (positive control)
static int side_of(const Q& x, const Q& y, const Z& a, const Z& b, const Z& cc, const Z& den) {   // sign of a x + b y - cc/den
    Z v = den * (a * x.n * y.d + b * y.n * x.d) - cc * x.d * y.d; return v.sgn();
}
static void trace_violation(Ctx& c, const std::string& what, long line) {
    c.tr.hits++; if (c.tr.first.empty()) c.tr.first = "line " + std::to_string(line) + ": " + what;
}

static void apply_cut(Ctx& c, int i, int a, const Z& A, const Z& B, const Z& C, const Z& den, int r, int64_t x, int64_t y, long line) {
    Poly keep; std::vector<Vtx> X;
    clip(c.poly(i, a), A, B, C, den, keep, X);
    c.st.cuts++;
    if (X.empty()) { c.st.noop++; }
    else {
        if (r < 0 || r > 4) rej("line " + std::to_string(line) + ": unknown reason");
        bool ok;
        try { ok = reason_holds(c, i, a, X, r, x, y); }
        catch (Rej& e) { rej("line " + std::to_string(line) + ": " + e.m); }
        if (!ok) rej("line " + std::to_string(line) + ": reason " + std::to_string(r) + " does not hold on the removed piece (tile " + std::to_string(i) + ", bin " + std::to_string(a) + ")");
        c.st.r[r]++;
        if (r == 2) c.used[x] = 1;
    }
    if (c.tr.on && c.tr.in[i][a]) {
        int s = side_of(c.tr.cx[i], c.tr.cy[i], A, B, C, den);
        if (s >= 0) {                                   // the pose lies in the removed piece
            c.tr.checked++;
            if (c.tr.live) trace_violation(c, "accepted cut removes the traced pose of tile " + std::to_string(i) + " in bin " + std::to_string(a) + " (reason " + std::to_string(r) + ")", line);
        }
        if (s > 0) c.tr.in[i][a] = 0;
    }
    c.poly(i, a).swap(keep);
}

struct Parser { Lines* f; };

static void node(Ctx& c, Lines& f) {
    std::vector<std::string> t;
    for (;;) {
        if (!f.next(t)) rej("proof tree ends before a leaf");
        long ln = f.lineno;
        if (t[0] == "C") {
            if (t.size() != 9) rej("line " + std::to_string(ln) + ": cut needs 8 integers");
            int64_t i = need_i64(t[1], ln), a = need_i64(t[2], ln), A = need_i64(t[3], ln), B = need_i64(t[4], ln), C = need_i64(t[5], ln),
                    r = need_i64(t[6], ln), x = need_i64(t[7], ln), y = need_i64(t[8], ln);
            if (i < 0 || i >= c.nt) rej("line " + std::to_string(ln) + ": tile out of range");
            if (a < 0 || a >= c.K) rej("line " + std::to_string(ln) + ": bin out of range");
            if (A == 0 && B == 0 && C >= 0) rej("line " + std::to_string(ln) + ": cut with A = B = 0 needs C < 0");
            apply_cut(c, (int)i, (int)a, Z(A), Z(B), Z(C), Z(1024), (int)r, x, y, ln);
        } else if (t[0] == "S") {
            if (t.size() != 4) rej("line " + std::to_string(ln) + ": split needs 3 integers");
            int64_t i = need_i64(t[1], ln), kind = need_i64(t[2], ln), v = need_i64(t[3], ln);
            if (i < 0 || i >= c.nt) rej("line " + std::to_string(ln) + ": tile out of range");
            if (kind < 0 || kind > 2) rej("line " + std::to_string(ln) + ": unknown split kind");
            if (kind == 2 && (v < 0 || v > c.K)) rej("line " + std::to_string(ln) + ": bin split out of range");
            c.st.splits++;
            std::vector<Poly> saved = c.P; Trace savedtr = c.tr;
            bool anylive = false;
            for (int child = 0; child < 2; child++) {
                if (child == 1) { c.P = std::move(saved); long h = c.tr.hits, ck = c.tr.checked; std::string fs = c.tr.first; c.tr = savedtr; c.tr.hits = h; c.tr.checked = ck; c.tr.first = fs; }
                if (kind == 2) {
                    for (int a = 0; a < c.K; a++) if ((child == 0) ? (a >= v) : (a < v)) { c.poly((int)i, a).clear(); if (c.tr.on) c.tr.in[i][a] = 0; }
                } else {
                    Z A((kind == 0) ? (child == 0 ? 1 : -1) : 0), B((kind == 1) ? (child == 0 ? 1 : -1) : 0), C(child == 0 ? v : -v), den(1024);
                    for (int a = 0; a < c.K; a++) {
                        Poly keep; std::vector<Vtx> X; clip(c.poly((int)i, a), A, B, C, den, keep, X); c.poly((int)i, a).swap(keep);
                        if (c.tr.on && c.tr.in[i][a] && side_of(c.tr.cx[i], c.tr.cy[i], A, B, C, den) > 0) c.tr.in[i][a] = 0;
                    }
                }
                if (c.tr.on) {
                    bool any = false; for (int a = 0; a < c.K; a++) any = any || c.tr.in[i][a];
                    c.tr.live = c.tr.live && any; anylive = anylive || c.tr.live;
                }
                node(c, f);
            }
            if (c.tr.on && savedtr.live && !anylive) trace_violation(c, "split loses the traced family in both children", ln);
            return;
        } else if (t[0] == "E") {
            if (t.size() != 2) rej("line " + std::to_string(ln) + ": leaf needs a tile");
            int64_t i = need_i64(t[1], ln);
            if (i < 0 || i >= c.nt) rej("line " + std::to_string(ln) + ": tile out of range");
            for (int a = 0; a < c.K; a++) if (!c.poly((int)i, a).empty()) rej("line " + std::to_string(ln) + ": leaf E but tile " + std::to_string(i) + " has a non-empty polygon in bin " + std::to_string(a));
            c.st.leaves++;
            if (c.tr.on && c.tr.live) trace_violation(c, "accepted leaf while the traced family is in the region", ln);
            return;
        } else rej("line " + std::to_string(ln) + ": step type '" + t[0] + "' is not accepted by this checker");
    }
}

static std::map<std::string, Geo*> geo_cache;

struct Fuzz { bool on = false; unsigned long long seed = 1; long ncuts = 0; int dlog = 20; };

static unsigned long long rng_state = 88172645463325252ULL;
static unsigned long long rng() { rng_state ^= rng_state << 13; rng_state ^= rng_state >> 7; rng_state ^= rng_state << 17; return rng_state; }

// Positive control without a tree: restrict every tile to a small box around its traced pose and to the bins
// that contain its angle, then try cuts whose removed piece contains the traced pose with every reason and
// every parameter.  None may hold.  Returns the number of reasons that held (violations).
static long fuzz_reasons(Ctx& c, const Fuzz& fz, long& tried, std::string& first) {
    long held_by_reason[5] = {0, 0, 0, 0, 0};
    rng_state = fz.seed * 0x9E3779B97F4A7C15ULL + 12345;
    long bad = 0; tried = 0;
    Z den(1); mpz_mul_2exp(den.v, den.v, 40);                 // lines with denominators 2^40
    // focus boxes
    if (fz.dlog > 0) {
        for (int i = 0; i < c.nt; i++) {
            Q d(Z(1), Z(1)); mpz_mul_2exp(d.d.v, d.d.v, fz.dlog);
            for (int a = 0; a < c.K; a++) {
                if (!c.tr.in[i][a]) { c.poly(i, a).clear(); continue; }
                Q lox = c.tr.cx[i] - d, hix = c.tr.cx[i] + d, loy = c.tr.cy[i] - d, hiy = c.tr.cy[i] + d;
                Poly keep; std::vector<Vtx> X;
                clip(c.poly(i, a), Z(1), Z(0), hix.n, hix.d, keep, X); c.poly(i, a).swap(keep);        // x <= hix
                clip(c.poly(i, a), Z(-1), Z(0), -lox.n, lox.d, keep, X); c.poly(i, a).swap(keep);      // x >= lox
                clip(c.poly(i, a), Z(0), Z(1), hiy.n, hiy.d, keep, X); c.poly(i, a).swap(keep);        // y <= hiy
                clip(c.poly(i, a), Z(0), Z(-1), -loy.n, loy.d, keep, X); c.poly(i, a).swap(keep);      // y >= loy
                if (c.poly(i, a).empty()) internal("focus box lost the traced pose");
            }
        }
    }
    for (long it = 0; it < fz.ncuts; it++) {
        int i = (int)(rng() % c.nt);
        std::vector<int> bins; for (int a = 0; a < c.K; a++) if (c.tr.in[i][a]) bins.push_back(a);
        if (bins.empty()) internal("traced tile without a bin");
        int a = bins[rng() % bins.size()];
        // random half-plane A x + B y >= C/den whose closed side contains the traced centre
        long long A = (long long)(rng() % 2000001) - 1000000, B = (long long)(rng() % 2000001) - 1000000;
        int mode = (int)(rng() % 4);
        Z ZA(A), ZB(B), ZC;
        if (mode == 0) { ZA.set_ll(0); ZB.set_ll(0); ZC.set_ll(-1); }               // whole polygon
        else {
            if (A == 0 && B == 0) A = 1, ZA.set_ll(1);
            // value at the centre: (A cx + B cy); choose C/den slightly below it (or equal for mode 1)
            Q val = Q(ZA, Z(1)) * c.tr.cx[i] + Q(ZB, Z(1)) * c.tr.cy[i];
            Z fl; mpz_mul(fl.v, val.n.v, den.v); mpz_fdiv_q(fl.v, fl.v, val.d.v);      // floor(val * den)
            if (mode == 2) { Z off((long long)(rng() % 1000000)); fl = fl - off * Z(1 << 20); }
            if (mode == 3) { Z off((long long)(rng() % 1000)); fl = fl - off; }
            ZC = fl;
        }
        Poly keep; std::vector<Vtx> X;
        clip(c.poly(i, a), ZA, ZB, ZC, den, keep, X);
        if (X.empty()) internal("fuzz: removed piece empty although it contains the traced pose");
        if (side_of(c.tr.cx[i], c.tr.cy[i], ZA, ZB, ZC, den) < 0) internal("fuzz: traced pose not in removed piece");
        auto test = [&](int r, int64_t x, int64_t y) {
            tried++;
            bool ok = reason_holds(c, i, a, X, r, x, y, false);
            if (ok) { held_by_reason[r]++; bad++; if (first.empty()) first = "tile " + std::to_string(i) + " bin " + std::to_string(a) + " reason " + std::to_string(r) + " x " + std::to_string((long long)x) + " y " + std::to_string((long long)y) + " mode " + std::to_string(mode); }
        };
        for (int e = 0; e < 4; e++) test(0, e, 0);
        for (int m = 0; m < c.nm; m++) if (m != c.tiles[i]) for (int e = 0; e < 4; e++) test(1, m, e);
        for (int m = 0; m < c.nm; m++) if (m != c.tiles[i] && c.assigned[m]) test(2, m, 0);
        for (int j = 0; j < c.nt; j++) if (j != i) test(4, j, 0);
    }
    first += " held_by_reason r0=" + std::to_string(held_by_reason[0]) + " r1=" + std::to_string(held_by_reason[1]) + " r2=" + std::to_string(held_by_reason[2]) + " r4=" + std::to_string(held_by_reason[4]);
    return bad;
}

static std::string check_one(const Config& cfg, const std::string& path, const std::vector<int>& U, bool filter, const std::string& tracefile, const Fuzz& fz) {
    Lines f; if (!f.load(path)) rej("cannot read file");
    std::vector<std::string> t;
    Ctx c; c.cfg = &cfg; c.filter = filter;
    // ---- header
    Q L, rho;
    if (!f.next(t) || t.size() != 2 || t[0] != "L" || !parse_frac(t[1], L)) rej("header: L");
    if (!f.next(t) || t.size() != 2 || t[0] != "RHO" || !parse_frac(t[1], rho)) rej("header: RHO");
    if (!(L == cfg.L)) rej("header: L differs from the configuration");
    if (!(rho == cfg.rho)) rej("header: RHO differs from the configuration");
    if (rho.n.sgn() <= 0 || qcmp(rho + rho, Q(1)) >= 0) rej("header: RHO not in (0, 1/2)");
    if (L.n.sgn() <= 0 || qcmp(L, Q(8)) >= 0) rej("header: L not in (0, 8)");
    if (!f.next(t) || t.size() != 2 || t[0] != "MARKS") rej("header: MARKS");
    int64_t nm = need_i64(t[1], f.lineno);
    if (nm != (int64_t)cfg.mx.size()) rej("header: number of marks differs from the configuration");
    c.nm = (int)nm;
    for (int k = 0; k < c.nm; k++) {
        Q x, y;
        if (!f.next(t) || t.size() != 2 || !parse_frac(t[0], x) || !parse_frac(t[1], y)) rej("header: mark line");
        if (!(x == cfg.mx[k]) || !(y == cfg.my[k])) rej("header: mark " + std::to_string(k) + " differs from the configuration");
    }
    if (!f.next(t) || t.size() != 2 || t[0] != "GRID") rej("header: GRID");
    int64_t ng = need_i64(t[1], f.lineno);
    if (ng < 2 || ng > 100000) rej("header: GRID size");
    std::vector<Z> gp, gq; std::string key;
    for (int64_t k = 0; k < ng; k++) {
        if (!f.next(t) || t.size() != 2) rej("header: grid line");
        Z p, q;
        for (int w = 0; w < 2; w++) { const std::string& s = t[w]; if (s.empty() || s.size() > 30) rej("header: grid number"); for (char ch : s) if (ch < '0' || ch > '9') rej("header: grid number"); }
        mpz_set_str(p.v, t[0].c_str(), 10); mpz_set_str(q.v, t[1].c_str(), 10);
        gp.push_back(p); gq.push_back(q); key += t[0] + "/" + t[1] + ",";
    }
    auto it = geo_cache.find(key);
    if (it == geo_cache.end()) { Geo* g = build_geo(gp, gq); it = geo_cache.emplace(key, g).first; }
    c.geo = it->second; c.K = c.geo->K;
    // tiles, assigned
    if (!f.next(t) || t.size() < 2 || t[0] != "TILES") rej("header: TILES");
    int64_t ntl = need_i64(t[1], f.lineno);
    if (ntl < 1 || (int64_t)t.size() != ntl + 2) rej("header: TILES count");
    std::vector<char> istile(c.nm, 0);
    for (int64_t k = 0; k < ntl; k++) {
        int64_t m = need_i64(t[2 + k], f.lineno);
        if (m < 0 || m >= c.nm) rej("header: tile mark out of range");
        if (istile[m]) rej("header: repeated tile mark");
        istile[m] = 1; c.tiles.push_back((int)m);
    }
    c.nt = (int)ntl;
    if (!f.next(t) || t.size() < 2 || t[0] != "ASSIGNED") rej("header: ASSIGNED");
    int64_t nas = need_i64(t[1], f.lineno);
    if (nas < 1 || (int64_t)t.size() != nas + 2) rej("header: ASSIGNED count");
    c.assigned.assign(c.nm, 0);
    for (int64_t k = 0; k < nas; k++) {
        int64_t m = need_i64(t[2 + k], f.lineno);
        if (m < 0 || m >= c.nm) rej("header: assigned mark out of range");
        if (c.assigned[m]) rej("header: repeated assigned mark");
        c.assigned[m] = 1;
    }
    // TILES = ASSIGNED = complement of U, |U| = marks - n
    std::vector<char> inU(c.nm, 0);
    for (int u : U) { if (u < 0 || u >= c.nm || inU[u]) rej("class: bad unassigned set"); inU[u] = 1; }
    if ((int)U.size() != c.nm - cfg.n) rej("class: unassigned set has the wrong size");
    for (int m = 0; m < c.nm; m++) {
        if (istile[m] != (inU[m] ? 0 : 1)) rej("header: TILES is not the complement of the unassigned set");
        if (c.assigned[m] != (inU[m] ? 0 : 1)) rej("header: ASSIGNED is not the complement of the unassigned set");
    }
    if (c.nt != cfg.n) rej("header: number of tiles differs from n");
    if (!f.next(t) || t.size() != 1 || t[0] != "PROOF") rej("header: PROOF line");
    c.used = istile;
    // ---- marks with a common denominator, rho
    c.MD.set_ll(1);
    for (int k = 0; k < c.nm; k++) {
        c.MD = zdivexact(c.MD * cfg.mx[k].d, zgcd(c.MD, cfg.mx[k].d));
        c.MD = zdivexact(c.MD * cfg.my[k].d, zgcd(c.MD, cfg.my[k].d));
    }
    for (int k = 0; k < c.nm; k++) { c.MX.push_back(cfg.mx[k].n * zdivexact(c.MD, cfg.mx[k].d)); c.MY.push_back(cfg.my[k].n * zdivexact(c.MD, cfg.my[k].d)); }
    c.rn = rho.n; c.rd = rho.d;
    // ---- initial polygons: wall boxes
    Geo& g = *c.geo;
    std::vector<Poly> box(c.K);
    for (int a = 0; a < c.K; a++) {
        Z two(2);
        Q h1(g.Ux[a] + g.Uy[a], two * g.R[a]), h2(g.Ux[a + 1] + g.Uy[a + 1], two * g.R[a + 1]);
        Q lo = qcmp(h1, h2) <= 0 ? h1 : h2, hi = L - lo;
        int s = qcmp(lo, hi);
        if (s > 0) continue;
        if (s == 0) { box[a].push_back(make_vtx(lo, lo)); continue; }
        box[a].push_back(make_vtx(lo, lo)); box[a].push_back(make_vtx(hi, lo)); box[a].push_back(make_vtx(hi, hi)); box[a].push_back(make_vtx(lo, hi));
    }
    c.P.resize((size_t)c.nt * c.K);
    for (int i = 0; i < c.nt; i++) for (int a = 0; a < c.K; a++) c.poly(i, a) = box[a];
    // ---- trace (positive control)
    if (!tracefile.empty()) {
        Lines tf; if (!tf.load(tracefile)) rej("cannot read trace file");
        c.tr.on = true; c.tr.cx.resize(c.nt); c.tr.cy.resize(c.nt); c.tr.t.resize(c.nt); c.tr.in.assign(c.nt, std::vector<char>(c.K, 0));
        std::vector<char> got(c.nt, 0); std::vector<std::string> u;
        while (tf.next(u)) {
            if (u.size() != 4) rej("trace: line needs 'mark x y t'");
            int64_t m = need_i64(u[0], tf.lineno); int ti = -1;
            for (int i = 0; i < c.nt; i++) if (c.tiles[i] == m) ti = i;
            if (ti < 0) rej("trace: mark " + u[0] + " is not a tile of this certificate");
            if (!parse_frac(u[1], c.tr.cx[ti]) || !parse_frac(u[2], c.tr.cy[ti]) || !parse_frac(u[3], c.tr.t[ti])) rej("trace: bad number");
            got[ti] = 1;
        }
        for (int i = 0; i < c.nt; i++) {
            if (!got[i]) rej("trace: no pose for tile " + std::to_string(i));
            bool any = false;
            for (int a = 0; a < c.K; a++) {
                bool inbin = qcmp(Q(g.gp[a], g.gq[a]), c.tr.t[i]) <= 0 && qcmp(c.tr.t[i], Q(g.gp[a + 1], g.gq[a + 1])) <= 0;
                bool inbox = false;
                if (inbin && !box[a].empty()) {
                    Q lo(box[a][0].X, box[a][0].D), hi = L - lo;
                    inbox = qcmp(lo, c.tr.cx[i]) <= 0 && qcmp(c.tr.cx[i], hi) <= 0 && qcmp(lo, c.tr.cy[i]) <= 0 && qcmp(c.tr.cy[i], hi) <= 0;
                }
                c.tr.in[i][a] = (inbin && inbox) ? 1 : 0; any = any || c.tr.in[i][a];
                if (inbin && !inbox) rej("trace: pose of tile " + std::to_string(i) + " is outside the wall box of bin " + std::to_string(a));
            }
            if (!any) rej("trace: pose of tile " + std::to_string(i) + " has no bin");
        }
    }
    char buf[512];
    std::string us; for (size_t k = 0; k < U.size(); k++) us += (k ? "," : "") + std::to_string(U[k]);
    if (fz.on) {
        if (!c.tr.on) rej("fuzz needs a trace file");
        long tried = 0; std::string first;
        long bad = fuzz_reasons(c, fz, tried, first);
        snprintf(buf, sizeof buf, "FUZZ %s U=%s cuts=%ld reasons_tried=%ld reasons_that_held=%ld %s", path.c_str(), us.c_str(), fz.ncuts, tried, bad, first.c_str());
        return buf;
    }
    // ---- proof tree
    bool complete = true; std::string why;
    try { node(c, f); if (f.next(t)) rej("line " + std::to_string(f.lineno) + ": text after the end of the proof tree"); }
    catch (Rej& e) { if (!c.tr.on) throw; complete = false; why = e.m; }
    std::string used; for (int m = 0; m < c.nm; m++) if (c.used[m]) used += std::to_string(m) + ",";
    for (int m = 0; m < c.nm; m++) if (c.used[m] && inU[m]) internal("USED meets the unassigned set");
    if (c.tr.on) {
        snprintf(buf, sizeof buf, "TRACE %s U=%s tree=%s cuts=%ld removed_piece_contained_pose=%ld violations=%ld %s%s", path.c_str(), us.c_str(),
                 complete ? "complete" : "stopped", c.st.cuts, c.tr.checked, c.tr.hits, c.tr.first.c_str(), complete ? "" : (" [stopped: " + why + "]").c_str());
        return buf;
    }
    snprintf(buf, sizeof buf, " cuts=%ld r0=%ld r1=%ld r2=%ld r4=%ld noop=%ld splits=%ld leaves=%ld filt=%ld exact=%ld K=%d",
             c.st.cuts, c.st.r[0], c.st.r[1], c.st.r[2], c.st.r[4], c.st.noop, c.st.splits, c.st.leaves, c.st.filt, c.st.fb, c.K);
    return "ACCEPT " + path + " U=" + us + " used=" + used + buf;
}

static std::vector<int> parse_U(const std::string& s) {
    std::vector<int> U; size_t i = 0;
    while (i < s.size()) { size_t j = s.find(',', i); if (j == std::string::npos) j = s.size(); if (j > i) U.push_back(atoi(s.substr(i, j - i).c_str())); i = j + 1; }
    return U;
}

int main(int argc, char** argv) {
    std::vector<std::string> pos; bool filter = true; std::string tracefile; Fuzz fz;
    for (int i = 1; i < argc; i++) {
        std::string a = argv[i];
        if (a == "--nofilter") filter = false;
        else if (a == "--trace" && i + 1 < argc) tracefile = argv[++i];
        else if (a == "--fuzz" && i + 3 < argc) { fz.on = true; fz.seed = strtoull(argv[i + 1], 0, 10); fz.ncuts = atol(argv[i + 2]); fz.dlog = atoi(argv[i + 3]); i += 3; }
        else pos.push_back(a);
    }
    if (pos.size() < 2) { fprintf(stderr, "usage: e1check CONFIG.txt CERT u1,u2,.. | e1check CONFIG.txt @LIST  [--nofilter] [--trace POSES [--fuzz SEED N DLOG]]\n"); return 2; }
    Config cfg = load_config(pos[0]);
    std::vector<std::pair<std::string, std::string>> jobs;
    if (pos[1][0] == '@') {
        Lines l; if (!l.load(pos[1].substr(1))) { fprintf(stderr, "cannot read list\n"); return 2; }
        std::vector<std::string> t;
        while (l.next(t)) { if (t.size() != 2) { fprintf(stderr, "bad list line %ld\n", l.lineno); return 2; } jobs.emplace_back(t[0], t[1]); }
    } else { if (pos.size() != 3) { fprintf(stderr, "need CERT and U\n"); return 2; } jobs.emplace_back(pos[1], pos[2]); }
    int bad = 0;
    for (auto& j : jobs) {
        std::string line;
        try { line = check_one(cfg, j.first, parse_U(j.second), filter, tracefile, fz); }
        catch (Rej& e) { line = "REJECT " + j.first + " U=" + j.second + " " + e.m; bad++; }
        catch (Internal& e) { line = "REJECT " + j.first + " U=" + j.second + " INTERNAL " + e.m; bad++; }
        printf("%s\n", line.c_str()); fflush(stdout);
    }
    return bad ? 1 : 0;
}

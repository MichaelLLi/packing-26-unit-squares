// cpverify.cpp : exact verifier of the core property CP(L, M, rho)  (agent e1, task D)
//
// Statement: for every theta in [0, pi/2] and every centre c with both coordinates in
// [h(theta), L - h(theta)], h = (cos theta + sin theta)/2, some mark m of M has
// max(|u.(m-c)|, |v.(m-c)|) <= rho, u = (cos theta, sin theta), v = (-sin theta, cos theta).
//
// Method (proofs in notes.md).  t = tan(theta/2) in [0,1] is covered by dyadic intervals
// [a/2^k, (a+1)/2^k], bisected adaptively.  For one interval, with t_mid = (2a+1)/2^(k+1):
//   - kappa = max over the two endpoints e of (cos d_e + sin d_e), d_e = |theta_e - theta_mid| <= pi/4;
//     rho' = floor(2^s rho / kappa) / 2^s.  The closed square Q_m of half-side rho' at angle theta_mid
//     centred at the mark m consists of centres for which m satisfies the core inequality at
//     every angle of the interval.
//   - B = [h0, L - h0]^2 with h0 = floor(S h_min)/S, h_min = min of h at the two endpoints,
//     contains every centre of a square in the board with angle in the interval.
//   - B is contained in the union of the Q_m if every point of B that is the intersection of
//     two non-parallel closed edges (of B or of the Q_m) lies strictly inside some Q_k.
// All quantities are integers (GMP mpz).  No floating point enters any decision; doubles
// are used only to print witnesses and statistics.
//
// Coordinates.  E1 = U_mid = (ux, uy), E2 = (-uy, ux), |E1| = |E2| = R.  A point z has the
// integer-scaled rotated coordinates xi = S E1.z, eta = S E2.z, with S = Dm 2^s and Dm the
// common denominator of the marks and of L.  In these coordinates Q_m is the axis-parallel
// square [xi_m - r, xi_m + r] x [eta_m - r, eta_m + r] with r = Dm rn R (rho' = rn/2^s),
// and B is  b0 <= xi ux - eta uy <= b1,  b0 <= xi uy + eta ux <= b1,  b0 = H0 R^2, b1 = H1 R^2,
// H0 = S h0, H1 = S L - H0.
//
// Build: g++ -O2 -std=c++17 -o cpverify.exe cpverify.cpp -lgmp
// Usage: cpverify input.txt [--kmax K] [--sbits s] [--list file] [--quiet]
//   input.txt:  L p/q \n RHO p/q \n MARKS n \n then n lines "p/q p/q"
//   --list file: each line "a k"; prints for each the status of the single-interval test with
//                the number of candidate points and of failing candidates (no early exit).
#include <gmp.h>
#include <cstdio>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include <chrono>
#include <fstream>
#include <sstream>
#include <iostream>

struct Z {
    mpz_t v;
    Z() { mpz_init(v); }
    Z(const Z& o) { mpz_init_set(v, o.v); }
    Z(Z&& o) noexcept { mpz_init(v); mpz_swap(v, o.v); }
    explicit Z(long long x) { mpz_init(v); char buf[48]; snprintf(buf, sizeof buf, "%lld", x); mpz_set_str(v, buf, 10); }
    explicit Z(const std::string& s) { mpz_init(v); if (mpz_set_str(v, s.c_str(), 10) != 0) { fprintf(stderr, "bad integer '%s'\n", s.c_str()); exit(3); } }
    ~Z() { mpz_clear(v); }
    Z& operator=(const Z& o) { if (this != &o) mpz_set(v, o.v); return *this; }
    Z& operator=(Z&& o) noexcept { mpz_swap(v, o.v); return *this; }
    int sgn() const { return mpz_sgn(v); }
    double d() const { return mpz_get_d(v); }
};
static inline Z operator+(const Z& a, const Z& b) { Z r; mpz_add(r.v, a.v, b.v); return r; }
static inline Z operator-(const Z& a, const Z& b) { Z r; mpz_sub(r.v, a.v, b.v); return r; }
static inline Z operator*(const Z& a, const Z& b) { Z r; mpz_mul(r.v, a.v, b.v); return r; }
static inline Z operator-(const Z& a) { Z r; mpz_neg(r.v, a.v); return r; }
static inline bool operator<(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) < 0; }
static inline bool operator>(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) > 0; }
static inline bool operator<=(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) <= 0; }
static inline bool operator>=(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) >= 0; }
static inline bool operator==(const Z& a, const Z& b) { return mpz_cmp(a.v, b.v) == 0; }
static inline Z fdiv(const Z& a, const Z& b) { Z r; mpz_fdiv_q(r.v, a.v, b.v); return r; }   // floor(a/b), b > 0
static inline Z absz(const Z& a) { Z r; mpz_abs(r.v, a.v); return r; }
static inline Z pow2(int k) { Z r; mpz_set_ui(r.v, 1); mpz_mul_2exp(r.v, r.v, k); return r; }
static inline Z lcm(const Z& a, const Z& b) { Z r; mpz_lcm(r.v, a.v, b.v); return r; }
// ratio of two integers as a double (printing only)
static double ratio(const Z& a, const Z& b) { mpq_t q; mpq_init(q); mpq_set_num(q, a.v); mpq_set_den(q, b.v); mpq_canonicalize(q); double r = mpq_get_d(q); mpq_clear(q); return r; }

struct Frac { Z n, d; };
static Frac parse_frac(const std::string& s) {
    Frac f; size_t p = s.find('/');
    if (p == std::string::npos) { f.n = Z(s); f.d = Z(1LL); }
    else { f.n = Z(s.substr(0, p)); f.d = Z(s.substr(p + 1)); }
    if (f.d.sgn() <= 0) { fprintf(stderr, "bad denominator in '%s'\n", s.c_str()); exit(3); }
    return f;
}

struct Problem {
    int n = 0;
    Frac L, rho;
    std::vector<Z> Mx, My;   // marks times Dm
    Z Dm;                    // common denominator of the marks and of L
    int sbits = 40;
    Z P2s;                   // 2^s
    Z S;                     // Dm 2^s
    Z SL;                    // S L (integer)
};

enum { PASS = 0, FAIL = 1, ANGLE = 2 };
struct Res {
    int status = PASS;
    long long ncand = 0, nfail = 0;
    bool empty_box = false;
    // first failing candidate (doubles, for printing only)
    double wx = 0, wy = 0; int wtype = 0, wi = -1, wj = -1;
    double rho_prime = 0, h0 = 0, theta_lo = 0, theta_hi = 0;
};

static void mkU(const Z& p, const Z& q, Z& ux, Z& uy, Z& R) {
    Z pp = p * p, qq = q * q;
    ux = qq - pp; uy = Z(2LL) * p * q; R = qq + pp;
}

struct Ctx {   // per-interval data used by the candidate check
    const Problem* P; int n;
    Z ux, uy, R;
    Z D[3];                          // 1, ux, uy
    std::vector<Z> sq[3];            // sq[di][4k + {0,1,2,3}] = {lo1, hi1, lo2, hi2} of square k, times D[di]
    Z B0[3], B1[3];                  // b0 D[di], b1 D[di]
    Z den;                           // S R^2
    bool full; Res* res;
};

// Candidate point (xin/d, etan/d), d = D[di].  If it lies in B (closed) it must be strictly inside some square.
static void check(Ctx& c, const Z& xin, const Z& etan, int di, int type, int wi, int wj) {
    Z t1 = xin * c.ux - etan * c.uy;
    Z t2 = xin * c.uy + etan * c.ux;
    if (t1 < c.B0[di] || t1 > c.B1[di] || t2 < c.B0[di] || t2 > c.B1[di]) return;
    c.res->ncand++;
    const std::vector<Z>& s = c.sq[di];
    for (int k = 0; k < c.n; k++) {
        if (s[4 * k] < xin && xin < s[4 * k + 1] && s[4 * k + 2] < etan && etan < s[4 * k + 3]) return;
    }
    if (c.res->nfail == 0) {
        Z dd = c.D[di] * c.den;
        c.res->wx = ratio(t1, dd); c.res->wy = ratio(t2, dd); c.res->wtype = type; c.res->wi = wi; c.res->wj = wj;
    }
    c.res->nfail++;
}

static int test_interval(const Problem& P, unsigned long long a, int k, bool full, Res& res) {
    res = Res();
    Z A((long long)a), q = pow2(k), q2 = pow2(k + 1);
    Z plo = A, phi = A + Z(1LL), pmid = A * Z(2LL) + Z(1LL);
    Z ue_x[2], ue_y[2], Re[2];
    mkU(plo, q, ue_x[0], ue_y[0], Re[0]);
    mkU(phi, q, ue_x[1], ue_y[1], Re[1]);
    Ctx c; c.P = &P; c.n = P.n; c.full = full; c.res = &res;
    mkU(pmid, q2, c.ux, c.uy, c.R);
    if (c.ux.sgn() <= 0 || c.uy.sgn() <= 0) { fprintf(stderr, "internal: mid direction not in the open quadrant\n"); exit(3); }
    res.theta_lo = 2 * atan2(plo.d(), q.d()); res.theta_hi = 2 * atan2(phi.d(), q.d());
    Z rn, H0; bool first = true;
    for (int e = 0; e < 2; e++) {
        Z dot = c.ux * ue_x[e] + c.uy * ue_y[e];
        Z cr = absz(c.ux * ue_y[e] - c.uy * ue_x[e]);
        if (dot.sgn() <= 0 || cr > dot) { res.status = ANGLE; return ANGLE; }   // d_e must lie in [0, pi/4]
        // rho / kappa_e = rho R Re / (dot + cr)
        Z num = P.rho.n * P.P2s * c.R * Re[e];
        Z den = P.rho.d * (dot + cr);
        Z f = fdiv(num, den);
        // S h(theta_e) = S (Ux + Uy) / (2 Re)
        Z hf = fdiv(P.S * (ue_x[e] + ue_y[e]), Z(2LL) * Re[e]);
        if (first || f < rn) rn = f;
        if (first || hf < H0) H0 = hf;
        first = false;
    }
    if (rn.sgn() <= 0) { res.status = FAIL; res.nfail = 1; res.wtype = -1; return FAIL; }
    Z H1 = P.SL - H0;
    if (H1 < H0) { res.empty_box = true; res.status = PASS; return PASS; }       // no square of the board has an angle in this interval
    if (H1 == H0) { H0 = H0 - Z(1LL); H1 = H1 + Z(1LL); }                          // keep a box with interior (a smaller h0 is allowed)
    res.rho_prime = ratio(rn, P.P2s); res.h0 = ratio(H0, P.S);
    Z r = P.Dm * rn * c.R;
    Z R2 = c.R * c.R;
    Z b0 = H0 * R2, b1 = H1 * R2;
    c.den = P.S * R2;
    c.D[0] = Z(1LL); c.D[1] = c.ux; c.D[2] = c.uy;
    int n = P.n;
    for (int di = 0; di < 3; di++) { c.sq[di].resize(4 * n); c.B0[di] = b0 * c.D[di]; c.B1[di] = b1 * c.D[di]; }
    for (int m = 0; m < n; m++) {
        Z xi = P.P2s * (c.ux * P.Mx[m] + c.uy * P.My[m]);
        Z eta = P.P2s * (c.ux * P.My[m] - c.uy * P.Mx[m]);
        Z v[4] = { xi - r, xi + r, eta - r, eta + r };
        for (int di = 0; di < 3; di++) for (int j = 0; j < 4; j++) c.sq[di][4 * m + j] = v[j] * c.D[di];
    }
    const std::vector<Z>& s1 = c.sq[0];
#define DONE() do { if (!full && res.nfail) { res.status = FAIL; return FAIL; } } while (0)
    // (3) corners of B
    Z Hc[2] = { H0, H1 };
    for (int ix = 0; ix < 2; ix++) for (int iy = 0; iy < 2; iy++) {
        Z xi = c.ux * Hc[ix] + c.uy * Hc[iy];
        Z eta = c.ux * Hc[iy] - c.uy * Hc[ix];
        check(c, xi, eta, 0, 3, ix, iy); DONE();
    }
    // (2) edges of B with edges of the squares
    Z bb[2] = { b0, b1 };
    const std::vector<Z>& sx = c.sq[1];   // times ux
    const std::vector<Z>& sy = c.sq[2];   // times uy
    for (int ib = 0; ib < 2; ib++) {
        const Z& b = bb[ib];
        for (int m = 0; m < n; m++) {
            for (int j = 0; j < 2; j++) {
                const Z& cv = s1[4 * m + j];        // vertical edge xi = cv, eta in [lo2, hi2]
                const Z& ch = s1[4 * m + 2 + j];    // horizontal edge eta = ch, xi in [lo1, hi1]
                // box line  xi ux - eta uy = b
                { Z en = cv * c.ux - b;             // eta = en / uy
                  if (sy[4 * m + 2] <= en && en <= sy[4 * m + 3]) { check(c, cv * c.uy, en, 2, 20 + ib, m, j); DONE(); } }
                { Z xn = b + ch * c.uy;             // xi = xn / ux
                  if (sx[4 * m] <= xn && xn <= sx[4 * m + 1]) { check(c, xn, ch * c.ux, 1, 22 + ib, m, j); DONE(); } }
                // box line  xi uy + eta ux = b
                { Z en = b - cv * c.uy;             // eta = en / ux
                  if (sx[4 * m + 2] <= en && en <= sx[4 * m + 3]) { check(c, cv * c.ux, en, 1, 24 + ib, m, j); DONE(); } }
                { Z xn = b - ch * c.ux;             // xi = xn / uy
                  if (sy[4 * m] <= xn && xn <= sy[4 * m + 1]) { check(c, xn, ch * c.uy, 2, 26 + ib, m, j); DONE(); } }
            }
        }
    }
    // (1) vertical edges of square i with horizontal edges of square j (i = j gives the vertices)
    for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
        for (int p = 0; p < 2; p++) {
            const Z& xi = s1[4 * i + p];
            if (xi < s1[4 * j] || xi > s1[4 * j + 1]) continue;
            for (int w = 0; w < 2; w++) {
                const Z& eta = s1[4 * j + 2 + w];
                if (eta < s1[4 * i + 2] || eta > s1[4 * i + 3]) continue;
                check(c, xi, eta, 0, 1, i, j); DONE();
            }
        }
    }
#undef DONE
    res.status = res.nfail ? FAIL : PASS;
    return res.status;
}

// ---------------------------------------------------------------- driver
static long long g_leaves = 0, g_tests = 0, g_failtests = 0, g_angle = 0, g_empty = 0, g_cand = 0;
static int g_kmax = 34, g_maxdepth = 0, g_mindepth = 1000;
static std::vector<long long> g_hist(80, 0);
static double g_minwidth = 10;
static bool g_quiet = false;
static FILE* g_dump = nullptr;   // every tested interval: a k status
static std::chrono::steady_clock::time_point g_t0;

static bool run(const Problem& P, unsigned long long a, int k) {
    Res r; g_tests++;
    int st = test_interval(P, a, k, false, r);
    if (g_dump) fprintf(g_dump, "%llu %d %s\n", a, k, st == PASS ? "PASS" : st == FAIL ? "FAIL" : "ANGLE");
    if (st == PASS) {
        g_leaves++; g_hist[k]++; g_cand += r.ncand; if (r.empty_box) g_empty++;
        if (k > g_maxdepth) g_maxdepth = k;
        if (k < g_mindepth) g_mindepth = k;
        double w = r.theta_hi - r.theta_lo; if (w < g_minwidth) g_minwidth = w;
        if (!g_quiet && g_leaves % 20000 == 0) {
            double el = std::chrono::duration<double>(std::chrono::steady_clock::now() - g_t0).count();
            fprintf(stderr, "  progress: %lld final intervals, t up to %.6f, %.0f s\n", g_leaves, (double)(a + 1) / (double)(1ULL << k), el);
        }
        return true;
    }
    if (st == ANGLE) g_angle++; else g_failtests++;
    if (k >= g_kmax) {
        if (st == ANGLE) { printf("NOT PROVED: angle condition fails at the depth limit (a=%llu k=%d)\n", a, k); return false; }
        printf("NOT PROVED: depth limit k=%d reached on t-interval [%llu/2^%d, %llu/2^%d], theta in [%.12f, %.12f] rad\n",
               k, a, k, a + 1, k, r.theta_lo, r.theta_hi);
        printf("WITNESS a=%llu k=%d x=%.12f y=%.12f type=%d i=%d j=%d rho_prime=%.12f h0=%.12f theta_lo=%.15f theta_hi=%.15f\n",
               a, k, r.wx, r.wy, r.wtype, r.wi, r.wj, r.rho_prime, r.h0, r.theta_lo, r.theta_hi);
        return false;
    }
    if (!run(P, 2 * a, k + 1)) return false;
    return run(P, 2 * a + 1, k + 1);
}

int main(int argc, char** argv) {
    if (argc < 2) { fprintf(stderr, "usage: cpverify input.txt [--kmax K] [--sbits s] [--list file] [--quiet]\n"); return 3; }
    Problem P; std::string listf;
    for (int i = 2; i < argc; i++) {
        std::string o = argv[i];
        if (o == "--kmax" && i + 1 < argc) g_kmax = atoi(argv[++i]);
        else if (o == "--sbits" && i + 1 < argc) P.sbits = atoi(argv[++i]);
        else if (o == "--list" && i + 1 < argc) listf = argv[++i];
        else if (o == "--quiet") g_quiet = true;
        else if (o == "--dump" && i + 1 < argc) { g_dump = fopen(argv[++i], "w"); if (!g_dump) { fprintf(stderr, "cannot write dump\n"); return 3; } }
        else { fprintf(stderr, "unknown option %s\n", o.c_str()); return 3; }
    }
    if (g_kmax > 60) g_kmax = 60;
    std::ifstream in(argv[1]);
    if (!in) { fprintf(stderr, "cannot open %s\n", argv[1]); return 3; }
    std::string key, val;
    in >> key >> val; if (key != "L") { fprintf(stderr, "expected L\n"); return 3; } P.L = parse_frac(val);
    in >> key >> val; if (key != "RHO") { fprintf(stderr, "expected RHO\n"); return 3; } P.rho = parse_frac(val);
    in >> key >> P.n; if (key != "MARKS" || P.n <= 0) { fprintf(stderr, "expected MARKS n\n"); return 3; }
    std::vector<Frac> fx(P.n), fy(P.n);
    P.Dm = P.L.d;
    for (int i = 0; i < P.n; i++) {
        std::string sx, sy; if (!(in >> sx >> sy)) { fprintf(stderr, "missing mark %d\n", i); return 3; }
        fx[i] = parse_frac(sx); fy[i] = parse_frac(sy);
        P.Dm = lcm(P.Dm, lcm(fx[i].d, fy[i].d));
    }
    if (P.rho.n.sgn() <= 0 || P.L.n.sgn() <= 0) { fprintf(stderr, "L and RHO must be positive\n"); return 3; }
    P.Mx.resize(P.n); P.My.resize(P.n);
    for (int i = 0; i < P.n; i++) {
        mpz_divexact(P.Mx[i].v, (P.Dm * fx[i].n).v, fx[i].d.v);
        mpz_divexact(P.My[i].v, (P.Dm * fy[i].n).v, fy[i].d.v);
    }
    P.P2s = pow2(P.sbits);
    P.S = P.Dm * P.P2s;
    mpz_divexact(P.SL.v, (P.S * P.L.n).v, P.L.d.v);
    gmp_printf("INPUT %s L=%Zd/%Zd rho=%Zd/%Zd marks=%d Dm=%Zd sbits=%d kmax=%d\n", argv[1], P.L.n.v, P.L.d.v, P.rho.n.v, P.rho.d.v, P.n, P.Dm.v, P.sbits, g_kmax);

    if (!listf.empty()) {
        std::ifstream lf(listf); std::string ln;
        while (std::getline(lf, ln)) {
            unsigned long long a; int k;
            if (sscanf(ln.c_str(), "%llu %d", &a, &k) != 2) continue;   // further columns are ignored
            Res r; int st = test_interval(P, a, k, true, r);
            printf("%llu %d %s %lld %lld\n", a, k, st == PASS ? "PASS" : st == FAIL ? "FAIL" : "ANGLE", r.ncand, r.nfail);
        }
        return 0;
    }
    g_t0 = std::chrono::steady_clock::now();
    bool ok = run(P, 0, 0);
    double el = std::chrono::duration<double>(std::chrono::steady_clock::now() - g_t0).count();
    if (ok) {
        printf("VERDICT PROVED\n");
        printf("final_t_intervals %lld (with empty box: %lld)\n", g_leaves, g_empty);
        printf("depth k of final intervals: min %d max %d; smallest t-width 2^-%d = %.3e; smallest angular width %.6e rad\n",
               g_mindepth, g_maxdepth, g_maxdepth, 1.0 / (double)(1ULL << g_maxdepth), g_minwidth);
        printf("depth histogram:");
        for (int k = 0; k < 80; k++) if (g_hist[k]) printf(" k=%d:%lld", k, g_hist[k]);
        printf("\n");
        printf("candidate points checked on final intervals: %lld\n", g_cand);
    } else {
        printf("VERDICT NOT PROVED\n");
        printf("final_t_intervals_before_stop %lld\n", g_leaves);
    }
    printf("interval tests: %lld (bisected because a candidate failed: %lld, because of the angle condition: %lld)\n", g_tests, g_failtests, g_angle);
    printf("wall_time_s %.2f\n", el);
    return ok ? 0 : 2;
}

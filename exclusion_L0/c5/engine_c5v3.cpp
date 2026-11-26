// engine_c5v3.cpp -- agent c5: engine_c5v2.cpp plus the diagnostic lines CLIVE (live bins of the smallest stuck node).
// engine_c5v2.cpp -- agent c5: engine_c5v1.cpp plus the diagnostic line SWEEPS (sweeps of the root propagation, sweep limit hit or not).
// engine_c5v1.cpp -- agent c5: engine_v2.cpp of agent c1 plus diagnostic output only (LIVE lines: the live angle
// bins of every tile of the first stuck node).  Cuts, splits and the certificate format are unchanged.
// engine.cpp -- pose-domain exclusion engine for the "marks and case split" method.
//
// Each tile (unit square) i owns a mark m_i.  Its orientation theta lies in [0, pi/2]; the
// half-angle parameter t = tan(theta/2) in [0,1] is cut into K closed intervals with rational
// breakpoints.  For every tile and every angle interval the engine keeps a closed convex polygon
// that contains every centre the tile can have while its angle is in that interval.
// A region of a polygon is removed only when every pose in it STRICTLY violates a necessary
// condition (core, nearest mark, other assigned mark in the open square, overlap of open
// interiors with every remaining pose of another tile).  All comparisons that remove a region
// carry the safety margin EPSV, and all clipping keeps an outward tolerance TOL, so the engine
// polygons always contain the exact ones.  Every cut is written to a certificate that the
// independent exact checker (checker.py) re-verifies with rational arithmetic.
//
// Build: g++ -O2 -std=c++17 -o engine engine.cpp
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <vector>
#include <string>
#include <algorithm>
#include <chrono>
#include <cstring>
using namespace std;

static const double EPSV = 1e-9;   // margin on every strict inequality used to remove a region
static const double TOL  = 1e-11;  // outward tolerance (distance) of every clip
static const double SC   = 1048576.0; // 2^20: scale of integer cut normals
static const double CS   = 1024.0;    // cut offsets are multiples of 1/1024

struct Pt { double x, y; };
struct Poly { vector<Pt> v; long id = 0; double x0 = 0, y0 = 0, x1 = 0, y1 = 0; };
struct FH { double nx, ny, g; };   // a point c is forbidden iff nx*c.x+ny*c.y > g (+EPSV) for all FH

static double L, RHO;
static int NM, K, G, NT;
static vector<Pt> mark;
static vector<double> bc, bs;       // cos, sin at breakpoints
static vector<Pt> nrm;              // global normal table
static vector<vector<int>> Na;      // 12 normal ids of each interval
static vector<vector<Pt>> Iv;       // 12 inner-shape vertices of each interval
static vector<vector<double>> hI;   // hI[a][g] support of inner shape a in direction nrm[g]
static vector<int> tiles;           // mark index of each tile
static vector<char> assigned;       // per mark
static vector<vector<int>> nbTile;  // neighbour tiles
static vector<vector<int>> nbNear;  // marks for NEAR cuts per tile
static vector<vector<int>> nbAvoid; // marks for AVOID cuts per tile
static double MINDEPTH = 5e-4, WTHETA = 0.6;
static int PROBE = 0, PROBESWEEPS = 40, MAXDEPTH = 80; static double PROBEFRAC = 0.25; static bool quiet = false;   // engine_v2: probing splits
static long MAXNODES = 1; static int MAXSWEEPS = 400;
static long polyCounter = 1;
static FILE* cert = nullptr;
static long nSteps = 0, nNodes = 0, nLeaves = 0, nGSteps = 0, nByReason[5] = {0,0,0,0,0};
static int PAIRMODE = 1;  // 0: forced-interior bans only, 1: all-poses pair cuts only, 2: both

struct Tile { vector<Poly> P; vector<char> dirty; long ver = 1; vector<Pt> Gp; long gver = 1; long gSeenVer = 0; };  // Gp: forced interior, lattice units
struct State { vector<Tile> T; vector<vector<long>> seenI, seenJ, seenPI, seenPJ; };

static inline Pt rot(Pt p, int r) { for (int k = 0; k < (r & 3); k++) { double t = p.x; p.x = -p.y; p.y = t; } return p; }

static void bboxOf(Poly& P) {
    if (P.v.empty()) return;
    P.x0 = P.x1 = P.v[0].x; P.y0 = P.y1 = P.v[0].y;
    for (auto& p : P.v) { P.x0 = min(P.x0, p.x); P.x1 = max(P.x1, p.x); P.y0 = min(P.y0, p.y); P.y1 = max(P.y1, p.y); }
}

// keep the part with a*x+b*y <= c  (caller adds the tolerance)
static void clipPoly(const vector<Pt>& in, double a, double b, double c, vector<Pt>& out) {
    out.clear(); int n = (int)in.size(); if (!n) return;
    for (int k = 0; k < n; k++) {
        const Pt& p = in[k]; const Pt& q = in[(k + 1) % n];
        double fp = a * p.x + b * p.y - c, fq = a * q.x + b * q.y - c;
        if (fp <= 0) out.push_back(p);
        if ((fp < 0 && fq > 0) || (fp > 0 && fq < 0)) {
            double t = fp / (fp - fq);
            out.push_back(Pt{ p.x + t * (q.x - p.x), p.y + t * (q.y - p.y) });
        }
    }
    // remove exact duplicates
    vector<Pt> o2; for (auto& p : out) { if (o2.empty() || o2.back().x != p.x || o2.back().y != p.y) o2.push_back(p); }
    if (o2.size() > 1 && o2.front().x == o2.back().x && o2.front().y == o2.back().y) o2.pop_back();
    out.swap(o2);
}

static inline bool insideF(const vector<FH>& F, const Pt& p) {
    for (auto& h : F) if (h.nx * p.x + h.ny * p.y <= h.g + EPSV) return false;
    return true;
}
// p0 outside F, p1 inside: least t such that p0+t(p1-p0) is in the closure of margin-F
static double crossParam(const vector<FH>& F, const Pt& p0, const Pt& p1) {
    double t = 0;
    for (auto& h : F) {
        double f0 = h.nx * p0.x + h.ny * p0.y - h.g - EPSV, f1 = h.nx * p1.x + h.ny * p1.y - h.g - EPSV;
        if (f0 < 0) { double th = -f0 / (f1 - f0); if (th > t) t = th; }
    }
    return t > 1 ? 1 : t;
}

// Remove from P what the convex open forbidden set F swallows, keeping the convex hull of the rest.
// Returns 0 (no change), 1 (cut), 2 (emptied).  Every applied cut is logged.
static int cutForbidden(Poly& P, const vector<FH>& F, int ti, int a, int reason, int rx, int ry) {
    int n = (int)P.v.size(); if (!n) return 0;
    if (n > 60) return 0;
    static vector<char> in; in.assign(n, 0); int cnt = 0;
    for (int k = 0; k < n; k++) { in[k] = insideF(F, P.v[k]); cnt += in[k]; }
    if (!cnt) return 0;
    if (cnt == n) {
        P.v.clear(); P.id = polyCounter++;
        if (!quiet) { if (cert) fprintf(cert, "C %d %d 0 0 -1 %d %d %d\n", ti, a, reason, rx, ry); nSteps++; nByReason[reason]++; }
        return 2;
    }
    struct Cand { Pt A, B; double nx, ny; };
    vector<Cand> cands;
    for (int s = 0; s < n; s++) {
        if (!(in[s] && !in[(s + n - 1) % n])) continue;
        int e = s; while (in[(e + 1) % n]) e = (e + 1) % n;
        const Pt& p0 = P.v[(s + n - 1) % n]; const Pt& p1 = P.v[s];
        double tA = crossParam(F, p0, p1); Pt A{ p0.x + tA * (p1.x - p0.x), p0.y + tA * (p1.y - p0.y) };
        const Pt& q0 = P.v[(e + 1) % n]; const Pt& q1 = P.v[e];
        double tB = crossParam(F, q0, q1); Pt B{ q0.x + tB * (q1.x - q0.x), q0.y + tB * (q1.y - q0.y) };
        double dx = B.x - A.x, dy = B.y - A.y, len = hypot(dx, dy);
        if (len < 1e-9) continue;
        double nx = dy / len, ny = -dx / len, depth = 0;
        for (int k = s;; k = (k + 1) % n) { depth = max(depth, nx * (P.v[k].x - A.x) + ny * (P.v[k].y - A.y)); if (k == e) break; }
        if (depth < MINDEPTH) continue;
        cands.push_back(Cand{ A, B, nx, ny });
    }
    int changed = 0; vector<Pt> X, R;
    for (auto& cd : cands) {
        double Ai = nearbyint(cd.nx * SC), Bi = nearbyint(cd.ny * SC), nn = hypot(Ai, Bi);
        double shift = 1e-7;
        for (int att = 0; att < 4; att++, shift *= 10) {
            double tau = max(Ai * cd.A.x + Bi * cd.A.y, Ai * cd.B.x + Bi * cd.B.y) + shift * nn;
            double Ci = ceil(tau * CS), c = Ci / CS;
            clipPoly(P.v, -Ai, -Bi, -c + TOL * nn, X);          // removed piece (slightly enlarged)
            if (X.empty()) break;
            bool ok = true; for (auto& p : X) if (!insideF(F, p)) { ok = false; break; }
            if (!ok) continue;
            clipPoly(P.v, Ai, Bi, c + TOL * nn, R);              // retained part (slightly enlarged)
            P.v.swap(R); P.id = polyCounter++; changed = 1;
            if (!quiet) { if (cert) fprintf(cert, "C %d %d %.0f %.0f %.0f %d %d %d\n", ti, a, Ai, Bi, Ci, reason, rx, ry); nSteps++; nByReason[reason]++; }
            break;
        }
        if (P.v.empty()) return 2;
    }
    if (changed) bboxOf(P);
    return changed;
}

static vector<FH> Fbuf;
static int staticCuts(State& S, int i, int a) {
    Poly& P = S.T[i].P[a]; if (P.v.empty()) return 0;
    Pt m = mark[tiles[i]]; int res = 0;
    for (int round = 0; round < 40; round++) {
        int ch = 0;
        for (int e = 0; e < 4 && !P.v.empty(); e++) {           // CORE
            Fbuf.clear();
            for (int k = a; k <= a + 1; k++) { Pt u = rot(Pt{ bc[k], bs[k] }, e); Fbuf.push_back(FH{ -u.x, -u.y, RHO - (u.x * m.x + u.y * m.y) }); }
            ch |= cutForbidden(P, Fbuf, i, a, 0, e, 0);
        }
        for (int mi : nbAvoid[i]) {                               // AVOID
            if (P.v.empty()) break;
            Pt q = mark[mi]; Fbuf.clear();
            for (int g : Na[a]) Fbuf.push_back(FH{ nrm[g].x, nrm[g].y, nrm[g].x * q.x + nrm[g].y * q.y - hI[a][g] });
            ch |= cutForbidden(P, Fbuf, i, a, 2, mi, 0);
        }
        for (int mi : nbNear[i]) {                                // NEAR
            Pt q = mark[mi];
            for (int e = 0; e < 4 && !P.v.empty(); e++) {
                Fbuf.clear(); bool possible = true;
                for (int k = a; k <= a + 1 && possible; k++) {
                    Pt u = rot(Pt{ bc[k], bs[k] }, e);
                    if (u.x * (m.x - q.x) + u.y * (m.y - q.y) <= EPSV) { possible = false; break; }
                    for (int r = 1; r < 4; r++) {
                        Pt gdir = rot(u, r);
                        Fbuf.push_back(FH{ gdir.x - u.x, gdir.y - u.y, (gdir.x * q.x + gdir.y * q.y) - (u.x * m.x + u.y * m.y) });
                    }
                }
                if (possible) ch |= cutForbidden(P, Fbuf, i, a, 1, mi, e);
            }
        }
        res |= ch;
        if (!ch || P.v.empty()) break;
    }
    return res;
}

static const double GL = 4194304.0;   // 2^22: lattice of forced-interior vertices
static double cross3(const Pt& a, const Pt& b, const Pt& c) { return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x); }
static vector<Pt> hullOf(vector<Pt> p) {          // exact for lattice points (all products < 2^53)
    sort(p.begin(), p.end(), [](const Pt& a, const Pt& b) { return a.x < b.x || (a.x == b.x && a.y < b.y); });
    p.erase(unique(p.begin(), p.end(), [](const Pt& a, const Pt& b) { return a.x == b.x && a.y == b.y; }), p.end());
    int n = (int)p.size(); if (n < 3) return p;
    vector<Pt> q(2 * n); int k = 0;
    for (int i = 0; i < n; i++) { while (k >= 2 && cross3(q[k - 2], q[k - 1], p[i]) <= 0) k--; q[k++] = p[i]; }
    for (int i = n - 2, t = k + 1; i >= 0; i--) { while (k >= t && cross3(q[k - 2], q[k - 1], p[i]) <= 0) k--; q[k++] = p[i]; }
    q.resize(k - 1); return q;
}
// Forced interior of tile j: lattice points that lie in the closed tile for every pose left in its
// domain.  New points come from the erosion: intersection over bins b and centres c in P_jb of (c + I_b).
static bool updateG(State& S, int j) {
    Tile& T = S.T[j];
    static vector<FH> hp; hp.clear();           // admissible g: nx*g.x+ny*g.y <= g
    for (int b = 0; b < K; b++) {
        Poly& Q = T.P[b]; if (Q.v.empty()) continue;
        for (int s = 0; s < 12; s++) {
            int g = Na[b][s]; double mn = 1e300;
            for (auto& p : Q.v) mn = min(mn, nrm[g].x * p.x + nrm[g].y * p.y);
            hp.push_back(FH{ nrm[g].x, nrm[g].y, hI[b][g] + mn });
        }
    }
    if (hp.empty()) return false;
    vector<Pt> poly = { Pt{0,0}, Pt{L,0}, Pt{L,L}, Pt{0,L} }, tmp;
    for (auto& h : hp) { clipPoly(poly, h.nx, h.ny, h.g - 2e-6 * hypot(h.nx, h.ny), tmp); poly.swap(tmp); if (poly.empty()) return false; }
    vector<Pt> pts = T.Gp, add;
    for (auto& p : poly) {
        Pt q{ nearbyint(p.x * GL), nearbyint(p.y * GL) }; Pt r{ q.x / GL, q.y / GL }; bool ok = true;
        for (auto& h : hp) if (h.nx * r.x + h.ny * r.y > h.g - EPSV) { ok = false; break; }
        if (ok) { pts.push_back(q); add.push_back(q); }
    }
    if (add.empty()) return false;
    vector<Pt> H = hullOf(pts);
    auto areaExt = [](const vector<Pt>& h) { double a = 0, x0 = 1e300, x1 = -1e300, y0 = 1e300, y1 = -1e300; int n = (int)h.size();
        for (int k = 0; k < n; k++) { a += h[k].x * h[(k + 1) % n].y - h[(k + 1) % n].x * h[k].y; x0 = min(x0, h[k].x); x1 = max(x1, h[k].x); y0 = min(y0, h[k].y); y1 = max(y1, h[k].y); }
        return make_pair(a / 2, (x1 - x0) + (y1 - y0)); };
    auto o = areaExt(T.Gp), nw = areaExt(H);
    if (nw.second - o.second < MINDEPTH * GL && (nw.first - o.first) < MINDEPTH * GL * GL * 0.25) return false;   // insignificant growth
    if (cert && !quiet) { fprintf(cert, "G %d %d", j, (int)add.size()); for (auto& p : add) fprintf(cert, " %.0f %.0f", p.x, p.y); fprintf(cert, "\n"); }
    nSteps++; nGSteps++; T.Gp = H; T.gver++;
    return true;
}

static vector<FH> Fpair;
// Ban: centres c of tile i (bin a) for which c + int I_a meets the forced interior G_j.
static int banCut(State& S, int i, int a, int j) {
    Poly& P = S.T[i].P[a]; if (P.v.empty()) return 0;
    vector<Pt>& Gq = S.T[j].Gp; int ng = (int)Gq.size(); if (ng < 2) return 0;
    double gx0 = 1e300, gx1 = -1e300, gy0 = 1e300, gy1 = -1e300;
    for (auto& p : Gq) { gx0 = min(gx0, p.x / GL); gx1 = max(gx1, p.x / GL); gy0 = min(gy0, p.y / GL); gy1 = max(gy1, p.y / GL); }
    if (P.x0 > gx1 + 0.7072 || P.x1 < gx0 - 0.7072 || P.y0 > gy1 + 0.7072 || P.y1 < gy0 - 0.7072) return 0;
    Fpair.clear();
    for (int s = 0; s < 12; s++) {                       // normals of I_a
        int g = Na[a][s]; double hG = -1e300;
        for (auto& p : Gq) hG = max(hG, nrm[g].x * p.x + nrm[g].y * p.y);
        Fpair.push_back(FH{ -nrm[g].x, -nrm[g].y, -(hG / GL + hI[a][g]) });
    }
    for (int k = 0; k < ng; k++) {                       // normals of G_j (outward for ccw order)
        const Pt& p = Gq[k]; const Pt& q = Gq[(k + 1) % ng];
        double nx = (q.y - p.y), ny = -(q.x - p.x), ln = hypot(nx, ny); if (ln == 0) continue;
        nx /= ln; ny /= ln; double hG = (nx * p.x + ny * p.y) / GL, hA = -1e300;
        for (auto& w : Iv[a]) hA = max(hA, nx * w.x + ny * w.y);
        Fpair.push_back(FH{ -nx, -ny, -(hG + hA) });
    }
    return cutForbidden(P, Fpair, i, a, 3, j, 0);
}

// Terminal test: a lattice point strictly inside the forced interiors of two tiles.
static bool interiorsMeet(State& S, int i, int j, double& wx, double& wy) {
    vector<Pt>& A = S.T[i].Gp; vector<Pt>& B = S.T[j].Gp;
    if (A.size() < 3 || B.size() < 3) return false;
    vector<Pt> poly = A, tmp; int nb = (int)B.size();
    for (int k = 0; k < nb && !poly.empty(); k++) { const Pt& p = B[k]; const Pt& q = B[(k + 1) % nb];
        double nx = q.y - p.y, ny = -(q.x - p.x); clipPoly(poly, nx, ny, nx * p.x + ny * p.y, tmp); poly.swap(tmp); }
    if (poly.size() < 3) return false;
    double cx = 0, cy = 0; for (auto& p : poly) { cx += p.x; cy += p.y; } cx = nearbyint(cx / poly.size()); cy = nearbyint(cy / poly.size());
    auto strictIn = [&](vector<Pt>& H) { int n = (int)H.size(); for (int k = 0; k < n; k++) if (cross3(H[k], H[(k + 1) % n], Pt{ cx, cy }) <= 0) return false; return true; };
    if (!strictIn(A) || !strictIn(B)) return false;
    wx = cx; wy = cy; return true;
}

// ---- all-poses pair cut: centres c of tile i (bin a) such that for EVERY remaining pose (b, p in P_jb)
// of tile j the inner shapes overlap:  p - c in int(I_a + I_b).
static vector<vector<double>> Hs; static vector<long> HsId; static vector<vector<int>> wit;
static inline const double* supp(State& S, int j, int b) {
    int key = j * K + b; Poly& P = S.T[j].P[b];
    if (HsId[key] != P.id) {
        vector<double>& h = Hs[key]; h.assign(G, -1e300);
        for (auto& p : P.v) for (int g = 0; g < G; g++) { double d = nrm[g].x * p.x + nrm[g].y * p.y; if (d > h[g]) h[g] = d; }
        HsId[key] = P.id;
    }
    return Hs[key].data();
}
static int pairCut(State& S, int i, int a, int j) {
    Poly& P = S.T[i].P[a]; if (P.v.empty()) return 0;
    Tile& TJ = S.T[j];
    bool any = false; int w0 = wit[i][j];
    for (auto& v : P.v) {
        bool in = true;
        for (int bb = 0; bb < K && in; bb++) {
            int b = (bb + w0) % K; Poly& Q = TJ.P[b]; if (Q.v.empty()) continue;
            if (v.x > Q.x1 + 1.4143 || v.x < Q.x0 - 1.4143 || v.y > Q.y1 + 1.4143 || v.y < Q.y0 - 1.4143) { in = false; w0 = wit[i][j] = b; break; }
            const double* h = supp(S, j, b);
            for (int s = 0; s < 24; s++) {
                int g = s < 12 ? Na[a][s] : Na[b][s - 12];
                if (nrm[g].x * v.x + nrm[g].y * v.y <= h[g] - hI[a][g] - hI[b][g] + EPSV) { in = false; w0 = wit[i][j] = b; break; }
            }
        }
        if (in) { any = true; break; }
    }
    if (!any) return 0;
    Fpair.clear();
    for (int b = 0; b < K; b++) {
        if (TJ.P[b].v.empty()) continue;
        const double* h = supp(S, j, b);
        for (int s = 0; s < 24; s++) { int g = s < 12 ? Na[a][s] : Na[b][s - 12]; Fpair.push_back(FH{ nrm[g].x, nrm[g].y, h[g] - hI[a][g] - hI[b][g] }); }
    }
    if (Fpair.empty()) return 0;
    return cutForbidden(P, Fpair, i, a, 4, j, 0);
}

static bool tileDead(const Tile& t) { for (auto& p : t.P) if (!p.v.empty()) return false; return true; }
static void tileBox(const Tile& t, double& x0, double& y0, double& x1, double& y1, int& nl, int& first, int& last) {
    x0 = y0 = 1e300; x1 = y1 = -1e300; nl = 0; first = -1; last = -1;
    for (int a = 0; a < K; a++) { const Poly& p = t.P[a]; if (p.v.empty()) continue; nl++; if (first < 0) first = a; last = a;
        x0 = min(x0, p.x0); y0 = min(y0, p.y0); x1 = max(x1, p.x1); y1 = max(y1, p.y1); }
}

// returns index of a dead tile, -2 if two forced interiors meet, or -1 at a fixpoint
static int meetI, meetJ; static double meetX, meetY;
static long lastSweeps = 0; static bool lastCapped = false;
static int propagate(State& S) {
    lastCapped = true;
    for (int sweep = 0; sweep < MAXSWEEPS; sweep++) {
        bool changed = false; lastSweeps = sweep + 1;
        for (int i = 0; i < NT; i++) {
            Tile& t = S.T[i]; bool ch = false;
            for (int a = 0; a < K; a++) if (t.dirty[a]) { t.dirty[a] = 0; if (staticCuts(S, i, a)) ch = true; }
            if (ch) { t.ver++; changed = true; if (tileDead(t)) return i; }
        }
        for (int j = 0; j < NT; j++) {
            Tile& t = S.T[j];
            if (PAIRMODE != 1 && t.gSeenVer != t.ver) {
                t.gSeenVer = t.ver;
                if (updateG(S, j)) { changed = true;
                    for (int i : nbTile[j]) if (interiorsMeet(S, j, i, meetX, meetY)) { meetI = j; meetJ = i; return -2; } }
            }
        }
        for (int i = 0; i < NT; i++) {
            Tile& t = S.T[i];
            if (PAIRMODE != 0) for (int j : nbTile[i]) {
                if (S.seenPI[i][j] == t.ver && S.seenPJ[i][j] == S.T[j].ver) continue;
                long vj = S.T[j].ver; bool ch = false;
                double ix0, iy0, ix1, iy1, jx0, jy0, jx1, jy1; int nl, f, l; tileBox(t, ix0, iy0, ix1, iy1, nl, f, l); tileBox(S.T[j], jx0, jy0, jx1, jy1, nl, f, l);
                if (!(ix0 > jx1 + 1.4143 || jx0 > ix1 + 1.4143 || iy0 > jy1 + 1.4143 || jy0 > iy1 + 1.4143))
                    for (int a = 0; a < K; a++) { int r = pairCut(S, i, a, j); if (r) { ch = true; if (r == 1) t.dirty[a] = 1; } }
                if (ch) { t.ver++; changed = true; if (tileDead(t)) return i; }
                S.seenPI[i][j] = t.ver; S.seenPJ[i][j] = vj;
            }
            if (PAIRMODE != 1) for (int j : nbTile[i]) {
                if (S.seenI[i][j] == t.ver && S.seenJ[i][j] == S.T[j].gver) continue;
                long vj = S.T[j].gver; bool ch = false;
                for (int a = 0; a < K; a++) {
                    int r = banCut(S, i, a, j);
                    if (r) { ch = true; if (r == 1) t.dirty[a] = 1; }
                }
                if (ch) { t.ver++; changed = true; if (tileDead(t)) return i; }
                S.seenI[i][j] = t.ver; S.seenJ[i][j] = vj;
            }
        }
        if (!changed) { lastCapped = false; break; }
    }
    return -1;
}

static void printSurvivors(State& S) {
    for (int i = 0; i < NT; i++) {
        double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l);
        printf("SURV tile %d mark %d live %d [%d..%d] box %.4f %.4f %.4f %.4f\n", i, tiles[i], nl, f, l, x0, x1, y0, y1);
    }
    for (int i = 0; i < NT; i++) {      // engine_c5v1: runs of live bins, as pairs first last
        printf("LIVE tile %d mark %d", i, tiles[i]);
        for (int a = 0; a < K; a++) if (!S.T[i].P[a].v.empty()) { int b = a; while (b + 1 < K && !S.T[i].P[b + 1].v.empty()) b++; printf(" %d %d", a, b); a = b; }
        printf("\n");
    }
}

static State* firstStuck = nullptr; static State* candState = nullptr; static double candSize = 1e300;
// ---- positive control: a known placement (one pose per tile).  A node whose domains contain the placement
// must still contain it after propagation and can never be excluded; any violation is reported.
static vector<vector<double>> ctrl; static vector<double> tbreak; static int ctrlViol = 0, ctrlRoot = -1;
static bool pointIn(const vector<Pt>& v, double x, double y) {
    int n = (int)v.size(); const double tol = 1e-9;
    if (n == 0) return false;
    if (n == 1) return hypot(x - v[0].x, y - v[0].y) <= tol;
    for (int k = 0; k < n; k++) { const Pt& p = v[k]; const Pt& q = v[(k + 1) % n]; double len = hypot(q.x - p.x, q.y - p.y);
        if (len == 0) continue;
        if ((q.x - p.x) * (y - p.y) - (q.y - p.y) * (x - p.x) < -tol * len) return false; }
    if (n == 2) { double dx = v[1].x - v[0].x, dy = v[1].y - v[0].y, t = ((x - v[0].x) * dx + (y - v[0].y) * dy) / (dx * dx + dy * dy); if (t < -1e-9 || t > 1 + 1e-9) return false; }
    return true;
}
static bool poseIn(State& S) {
    for (int i = 0; i < NT; i++) {
        double th = fmod(ctrl[i][2], 1.5707963267948966); if (th < 0) th += 1.5707963267948966;
        bool ok = false;
        for (int rep = 0; rep < 2 && !ok; rep++) {      // theta and theta + pi/2 describe the same square
            double t = tan((rep == 0 ? th : (th < 1e-12 ? 1.5707963267948966 : th)) / 2);
            for (int a = 0; a < K && !ok; a++) if (t >= tbreak[a] - 1e-12 && t <= tbreak[a + 1] + 1e-12 && pointIn(S.T[i].P[a].v, ctrl[i][0], ctrl[i][1])) ok = true;
        }
        if (!ok) return false;
    }
    return true;
}
static bool budgetOut = false;
// restrict tile bi of C to one side of a split (same convention as the certificate line S)
static void applySplit(State& C, int bi, int bk, int bmid, double Ci, int side) {
    Tile& t = C.T[bi]; vector<Pt> R;
    for (int a = 0; a < K; a++) {
        Poly& P = t.P[a]; if (P.v.empty()) continue;
        if (bk == 2) { if ((side == 0) ? (a >= bmid) : (a < bmid)) { P.v.clear(); P.id = polyCounter++; } continue; }
        double A = (bk == 0) ? 1 : 0, B = (bk == 1) ? 1 : 0, c = Ci / CS;
        if (side == 1) { A = -A; B = -B; c = -c; }
        clipPoly(P.v, A, B, c + TOL, R); P.v.swap(R); P.id = polyCounter++; bboxOf(P); t.dirty[a] = 1;
    }
    t.ver++;
}

// true if the node is excluded
static bool solve(State& S, int depth) {
    nNodes++;
    bool in0 = !ctrl.empty() && poseIn(S);
    if (!ctrl.empty() && ctrlRoot < 0) ctrlRoot = in0;
    int dead = propagate(S);
    if (nNodes == 1) printf("SWEEPS %ld capped %d dead %d\n", lastSweeps, (int)(dead == -1 && lastCapped), dead);
    if (in0 && (dead != -1 || !poseIn(S))) { ctrlViol++; printf("CONTROL_VIOLATION node=%ld dead=%d\n", nNodes, dead); }
    if (dead >= 0) { if (cert) fprintf(cert, "E %d\n", dead); nLeaves++; return true; }
    if (dead == -2) { if (cert) fprintf(cert, "M %d %d %.0f %.0f\n", meetI, meetJ, meetX, meetY); nLeaves++; return true; }
    if (!firstStuck) firstStuck = new State(S);
    {   // remember the stuck node with the smallest domains: a candidate point for a search
        double sz = 0;
        for (int i = 0; i < NT; i++) { double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l); sz = max(sz, max(x1 - x0, y1 - y0)); }
        if (sz < candSize) { candSize = sz; delete candState; candState = new State(S); }
    }
    if (nNodes >= MAXNODES || depth > MAXDEPTH) { budgetOut = true; return false; }
    // choose a split
    int bi = -1, bk = 0; double bs_ = -1, bval = 0; int bmid = 0;
    for (int i = 0; i < NT; i++) {
        double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l);
        double sx = x1 - x0, sy = y1 - y0, st = (nl > 1) ? WTHETA * (atan2(bs[l + 1], bc[l + 1]) - atan2(bs[f], bc[f])) / 1.5707963 : 0;
        if (sx > bs_) { bs_ = sx; bi = i; bk = 0; bval = 0.5 * (x0 + x1); }
        if (sy > bs_) { bs_ = sy; bi = i; bk = 1; bval = 0.5 * (y0 + y1); }
        if (st > bs_) { bs_ = st; bi = i; bk = 2; int c = 0; for (int a = 0; a < K; a++) if (!S.T[i].P[a].v.empty()) { c++; if (2 * c > nl) { bmid = a; break; } } if (bmid <= f) bmid = f + 1; }
    }
    if (bi < 0 || bs_ < 3.0 / CS) { budgetOut = true; return false; }   // all domains below the split resolution: undecided
    double Ci = nearbyint(bval * CS);
    // ---- probing: look for a thin end slice of some domain that propagation alone excludes
    if (PROBE > 0) {
        struct Cand { double w; int i, k, side; double val; int mid; };
        vector<Cand> cs;
        for (int i = 0; i < NT; i++) {
            double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l);
            double sx = x1 - x0, sy = y1 - y0;
            if (sx > 0.02) { cs.push_back(Cand{ PROBEFRAC * sx, i, 0, 0, x0 + PROBEFRAC * sx, 0 }); cs.push_back(Cand{ PROBEFRAC * sx, i, 0, 1, x1 - PROBEFRAC * sx, 0 }); }
            if (sy > 0.02) { cs.push_back(Cand{ PROBEFRAC * sy, i, 1, 0, y0 + PROBEFRAC * sy, 0 }); cs.push_back(Cand{ PROBEFRAC * sy, i, 1, 1, y1 - PROBEFRAC * sy, 0 }); }
            if (nl >= 4) {
                vector<int> lv; for (int a = 0; a < K; a++) if (!S.T[i].P[a].v.empty()) lv.push_back(a);
                int q = max(1, (int)(PROBEFRAC * nl));
                double span = WTHETA * PROBEFRAC * (atan2(bs[l + 1], bc[l + 1]) - atan2(bs[f], bc[f])) / 1.5707963;
                cs.push_back(Cand{ span, i, 2, 0, 0, lv[q] });            // slice: live bins below lv[q]
                cs.push_back(Cand{ span, i, 2, 1, 0, lv[nl - q] });       // slice: live bins from lv[nl-q] on
            }
        }
        sort(cs.begin(), cs.end(), [](const Cand& a, const Cand& b) { return a.w > b.w; });
        int tried = 0;
        for (auto& c : cs) {
            if (tried++ >= PROBE) break;
            State C = S; double cv = nearbyint(c.val * CS);
            applySplit(C, c.i, c.k, c.mid, cv, c.side);
            quiet = true; int sw = MAXSWEEPS; MAXSWEEPS = PROBESWEEPS; int d = propagate(C); MAXSWEEPS = sw; quiet = false;
            if (d != -1) { bi = c.i; bk = c.k; bmid = c.mid; Ci = cv; break; }
        }
    }
    if (cert) fprintf(cert, "S %d %d %.0f\n", bi, bk, bk == 2 ? (double)bmid : Ci);
    for (int side = 0; side < 2; side++) {
        State C = (side == 1) ? std::move(S) : S;
        applySplit(C, bi, bk, bmid, Ci, side);
        if (!solve(C, depth + 1)) return false;
    }
    return true;
}

int main(int argc, char** argv) {
    if (argc < 2) { fprintf(stderr, "usage: engine input.txt\n"); return 2; }
    FILE* f = fopen(argv[1], "r"); if (!f) { fprintf(stderr, "cannot open input\n"); return 2; }
    char key[64]; char certName[1024] = ""; int dump = 0;
    vector<pair<double, double>> tq;
    while (fscanf(f, "%63s", key) == 1) {
        if (!strcmp(key, "L")) fscanf(f, "%lf", &L);
        else if (!strcmp(key, "RHO")) fscanf(f, "%lf", &RHO);
        else if (!strcmp(key, "MARKS")) { fscanf(f, "%d", &NM); mark.resize(NM); for (auto& p : mark) fscanf(f, "%lf %lf", &p.x, &p.y); }
        else if (!strcmp(key, "K")) { fscanf(f, "%d", &K); tq.resize(K + 1); for (auto& p : tq) fscanf(f, "%lf %lf", &p.first, &p.second); }
        else if (!strcmp(key, "TILES")) { fscanf(f, "%d", &NT); tiles.resize(NT); for (auto& t : tiles) fscanf(f, "%d", &t); }
        else if (!strcmp(key, "ASSIGNED")) { int n; fscanf(f, "%d", &n); assigned.assign(NM, 0); for (int k = 0; k < n; k++) { int x; fscanf(f, "%d", &x); assigned[x] = 1; } }
        else if (!strcmp(key, "MAXNODES")) fscanf(f, "%ld", &MAXNODES);
        else if (!strcmp(key, "MINDEPTH")) fscanf(f, "%lf", &MINDEPTH);
        else if (!strcmp(key, "MAXSWEEPS")) fscanf(f, "%d", &MAXSWEEPS);
        else if (!strcmp(key, "WTHETA")) fscanf(f, "%lf", &WTHETA);
        else if (!strcmp(key, "DUMP")) fscanf(f, "%d", &dump);
        else if (!strcmp(key, "PAIRMODE")) fscanf(f, "%d", &PAIRMODE);
        else if (!strcmp(key, "PROBE")) fscanf(f, "%d", &PROBE);
        else if (!strcmp(key, "PROBESWEEPS")) fscanf(f, "%d", &PROBESWEEPS);
        else if (!strcmp(key, "PROBEFRAC")) fscanf(f, "%lf", &PROBEFRAC);
        else if (!strcmp(key, "MAXDEPTH")) fscanf(f, "%d", &MAXDEPTH);
        else if (!strcmp(key, "CONTROL")) { int n; fscanf(f, "%d", &n); ctrl.assign(n, vector<double>(3)); for (auto& c : ctrl) fscanf(f, "%lf %lf %lf", &c[0], &c[1], &c[2]); }
        else if (!strcmp(key, "CERT")) fscanf(f, "%1023s", certName);
        else { fprintf(stderr, "unknown key %s\n", key); return 2; }
    }
    fclose(f);
    auto t0 = chrono::steady_clock::now();
    // angle tables
    bc.resize(K + 1); bs.resize(K + 1); tbreak.resize(K + 1);
    for (int k = 0; k <= K; k++) tbreak[k] = tq[k].first / tq[k].second;
    for (int k = 0; k <= K; k++) { double p = tq[k].first, q = tq[k].second, d = q * q + p * p; bc[k] = (q * q - p * p) / d; bs[k] = 2 * p * q / d; }
    G = 4 * (K + 1) + 4 * K; nrm.resize(G);
    for (int k = 0; k <= K; k++) for (int r = 0; r < 4; r++) nrm[4 * k + r] = rot(Pt{ bc[k], bs[k] }, r);
    for (int a = 0; a < K; a++) for (int r = 0; r < 4; r++) nrm[4 * (K + 1) + 4 * a + r] = rot(Pt{ bc[a] + bc[a + 1], bs[a] + bs[a + 1] }, r);
    Na.assign(K, vector<int>(12)); Iv.assign(K, vector<Pt>(12)); hI.assign(K, vector<double>(G));
    for (int a = 0; a < K; a++) {
        for (int r = 0; r < 4; r++) { Na[a][r] = 4 * a + r; Na[a][4 + r] = 4 * (a + 1) + r; Na[a][8 + r] = 4 * (K + 1) + 4 * a + r; }
        double ca = bc[a], sa = bs[a], cb = bc[a + 1], sb = bs[a + 1];
        double s = ca * sb - sa * cb, c = ca * cb + sa * sb, y = (1 - s) / (2 * c);
        Pt A{ 0.5 * ca, 0.5 * sa }, B{ 0.5 * cb, 0.5 * sb }, Kp{ 0.5 * cb - y * sb, 0.5 * sb + y * cb };
        for (int r = 0; r < 4; r++) { Iv[a][3 * r] = rot(A, r); Iv[a][3 * r + 1] = rot(B, r); Iv[a][3 * r + 2] = rot(Kp, r); }
        for (int g = 0; g < G; g++) { double h = -1e300; for (auto& p : Iv[a]) h = max(h, nrm[g].x * p.x + nrm[g].y * p.y); hI[a][g] = h; }
    }
    // neighbour structure
    nbTile.assign(NT, {}); nbNear.assign(NT, {}); nbAvoid.assign(NT, {});
    for (int i = 0; i < NT; i++) {
        Pt m = mark[tiles[i]];
        for (int j = 0; j < NT; j++) if (j != i) { Pt q = mark[tiles[j]]; if (hypot(m.x - q.x, m.y - q.y) < 2.83) nbTile[i].push_back(j); }
        for (int k = 0; k < NM; k++) if (k != tiles[i]) { Pt q = mark[k]; double d = hypot(m.x - q.x, m.y - q.y);
            if (d < 1.45) { nbNear[i].push_back(k); if (assigned[k]) nbAvoid[i].push_back(k); } }
    }
    State S; S.T.resize(NT); S.seenI.assign(NT, vector<long>(NT, 0)); S.seenJ.assign(NT, vector<long>(NT, 0)); S.seenPI = S.seenI; S.seenPJ = S.seenI;
    wit.assign(NT, vector<int>(NT, 0)); Hs.assign(NT * K, {}); HsId.assign(NT * K, -1);
    
    for (int i = 0; i < NT; i++) {
        S.T[i].P.resize(K); S.T[i].dirty.assign(K, 1);
        { Pt m = mark[tiles[i]]; S.T[i].Gp = { Pt{ nearbyint(m.x * GL), nearbyint(m.y * GL) } }; }
        for (int a = 0; a < K; a++) {
            double h = min(bc[a] + bs[a], bc[a + 1] + bs[a + 1]) / 2 - 1e-12;
            Poly& P = S.T[i].P[a]; P.v = { Pt{h, h}, Pt{L - h, h}, Pt{L - h, L - h}, Pt{h, L - h} }; P.id = polyCounter++; bboxOf(P);
            if (L - h < h) P.v.clear();
        }
    }
    if (certName[0]) cert = fopen(certName, "w");
    bool ok = solve(S, 0);
    if (cert) fclose(cert);
    double sec = chrono::duration<double>(chrono::steady_clock::now() - t0).count();
    printf("RESULT %s nodes=%ld leaves=%ld steps=%ld time=%.2f core=%ld near=%ld avoid=%ld ban=%ld pair=%ld gsteps=%ld\n", ok ? "EXCLUDED" : "UNDECIDED", nNodes, nLeaves, nSteps, sec, nByReason[0], nByReason[1], nByReason[2], nByReason[3], nByReason[4], nGSteps);
    if (!ctrl.empty()) printf("CONTROL root_in=%d violations=%d\n", ctrlRoot, ctrlViol);
    if (!ok && firstStuck) printSurvivors(*firstStuck);
    if (!ok && candState) {
        printf("CANDSIZE %.6f\n", candSize);
        for (int i = 0; i < NT; i++) {
            double x0, y0, x1, y1; int nl, f, l; tileBox(candState->T[i], x0, y0, x1, y1, nl, f, l);
            printf("CAND tile %d mark %d x %.6f y %.6f theta %.6f dx %.6f dy %.6f bins %d %d %d\n", i, tiles[i], 0.5 * (x0 + x1), 0.5 * (y0 + y1),
                   0.5 * (atan2(bs[f], bc[f]) + atan2(bs[l + 1], bc[l + 1])), x1 - x0, y1 - y0, nl, f, l);
        }
        for (int i = 0; i < NT; i++) {      // engine_c5v3: runs of live bins of the smallest stuck node
            printf("CLIVE tile %d mark %d", i, tiles[i]);
            for (int a = 0; a < K; a++) if (!candState->T[i].P[a].v.empty()) { int b = a; while (b + 1 < K && !candState->T[i].P[b + 1].v.empty()) b++; printf(" %d %d", a, b); a = b; }
            printf("\n");
        }
    }
    if (ok && dump && firstStuck) printSurvivors(*firstStuck);
    return 0;
}

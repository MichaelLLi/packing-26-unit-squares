// engine_f1.cpp -- copy of c1_exclusion/engine.cpp, modified by agent f1 for the endgame pilot (see patch_engine.py).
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
static long MAXNODES = 1; static int MAXSWEEPS = 400;
static long polyCounter = 1;
static FILE* cert = nullptr;
static long nSteps = 0, nNodes = 0, nLeaves = 0, nGSteps = 0, nByReason[5] = {0,0,0,0,0};
static int PAIRMODE = 1;  // 0: forced-interior bans only, 1: all-poses pair cuts only, 2: both
// ---- F1 additions
struct HalfR { int tile; double a, b, c; };          // keep a*x + b*y <= c for all bins of the tile
struct BinR { int tile, lo, hi; };                   // allowed bins lo..hi (inclusive); union over the lines of a tile
static vector<HalfR> halfR; static vector<BinR> binR;
static vector<double> splitW;                        // per-tile weight of the spread in the split choice
static double MAXTIME = 1e18; static chrono::steady_clock::time_point T0;
static vector<vector<vector<double>>> ctrls;         // several control placements
static vector<int> ctrlRootIn; static long ctrlViolN = 0; static int maxDepth = 0;
static double ANGW = -1;                             // if >= 0: angle spread = ANGW * total width (rad) of the live bins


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
        if (cert) fprintf(cert, "C %d %d 0 0 -1 %d %d %d\n", ti, a, reason, rx, ry);
        nSteps++; nByReason[reason]++; return 2;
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
            if (cert) fprintf(cert, "C %d %d %.0f %.0f %.0f %d %d %d\n", ti, a, Ai, Bi, Ci, reason, rx, ry);
            nSteps++; nByReason[reason]++;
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
    if (cert) { fprintf(cert, "G %d %d", j, (int)add.size()); for (auto& p : add) fprintf(cert, " %.0f %.0f", p.x, p.y); fprintf(cert, "\n"); }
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
static int propagate(State& S) {
    for (int i = 0; i < NT; i++) if (tileDead(S.T[i])) return i;   // F1: a restriction may empty a tile before any cut
    for (int sweep = 0; sweep < MAXSWEEPS; sweep++) {
        bool changed = false;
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
        if (!changed) break;
    }
    return -1;
}

static void printSurvivors(State& S) {
    for (int i = 0; i < NT; i++) {
        double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l);
        printf("SURV tile %d mark %d live %d [%d..%d] box %.4f %.4f %.4f %.4f\n", i, tiles[i], nl, f, l, x0, x1, y0, y1);
    }
}

static State* firstStuck = nullptr;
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
static bool poseInC(State& S, const vector<vector<double>>& ctrl) {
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
static bool poseIn(State& S) { return poseInC(S, ctrl); }
// ===================== F1: hypothesis leaf of the Core Lemma and the search with three kinds of leaves =====================
// Floating-point interval evaluation (outward slop 1e-12 per operation) of the hypotheses (H1), (H2), (H3), (G) of
// Theorem 1 (LEMMA.md Section 3 of agent b2) on the product of the tile domains of a node.  Positions enter through the
// ranges of X, Y, U = (X+Y)/sqrt2 and V = (-X+Y)/sqrt2 of the centre over all live polygons of the tile, in the frame of
// each corner; angles through the hull of the live bins, folded to a deviation from the catalogue angle.
struct Iv2 { double lo, hi; };
static inline Iv2 mkI(double a, double b) { return Iv2{ a - 1e-12, b + 1e-12 }; }
static inline Iv2 iadd(Iv2 a, Iv2 b) { return mkI(a.lo + b.lo, a.hi + b.hi); }
static inline Iv2 isub(Iv2 a, Iv2 b) { return mkI(a.lo - b.hi, a.hi - b.lo); }
static inline Iv2 imul(Iv2 a, Iv2 b) { double p1 = a.lo * b.lo, p2 = a.lo * b.hi, p3 = a.hi * b.lo, p4 = a.hi * b.hi; return mkI(min(min(p1, p2), min(p3, p4)), max(max(p1, p2), max(p3, p4))); }
static inline Iv2 iscal(Iv2 a, double c) { return c >= 0 ? mkI(a.lo * c, a.hi * c) : mkI(a.hi * c, a.lo * c); }
static inline Iv2 ineg(Iv2 a) { return Iv2{ -a.hi, -a.lo }; }
static inline Iv2 icst(double c) { return Iv2{ c, c }; }
static inline Iv2 isin(Iv2 a) { return mkI(sin(a.lo), sin(a.hi)); }                       // valid for |a| <= pi/2
static inline Iv2 icos(Iv2 a) { double c1 = cos(a.lo), c2 = cos(a.hi); return (a.lo <= 0 && a.hi >= 0) ? mkI(min(c1, c2), 1.0) : mkI(min(c1, c2), max(c1, c2)); }   // |a| <= pi
static inline Iv2 iabs(Iv2 a) { if (a.lo >= 0) return a; if (a.hi <= 0) return ineg(a); return Iv2{ 0, max(-a.lo, a.hi) }; }

struct RG { Iv2 X, Y, U, V, ang; bool live; };
static int HYPMODE = 0, hSW = 0, hFX = 0, hFY = 0, HSELK = -1, HSELG = 0; static int roleTile[15];
static double HMU = 1e-4, HMARGIN = 1e-7, MINSPREAD = 2e-4, HSPLIT = 0.02, LOCALR = -1; static int MAXDEPTH = 80, OPENPRINT = 8;
static vector<char> noAng;                           // h1: tiles whose angle bins are never split by the search (NOANG n i1 .. in)
static vector<double> thb;                      // angles of the breakpoints
static vector<vector<vector<double>>> hypPoses;
static const double SQH = 0.70710678118654752440, PI4 = 0.78539816339744830962, PI2 = 1.57079632679489661923;
// corner table in positions of the role order 0,1,3,4,6,7,9,10,12,14,15,16,18,22,24
struct CornerDef { int A, B, C, T, m; double sx, sy; };
static const CornerDef CORNER[4] = { {0, 1, -1, 8, 1, +1, +1}, {2, 3, 13, 11, 2, -1, +1}, {4, 5, -1, 9, 1, +1, -1}, {6, 7, 14, 12, 2, -1, -1} };
static const int ZPOS = 10;
static inline bool tiltedPos(int p) { return p >= 8 && p <= 12; }
static long hypFailCount[16];

static void roleGeom(const Tile& t, bool tilted, double sgx, double sgy, double sa, RG& g) {
    double X0 = 1e300, X1 = -1e300, Y0 = 1e300, Y1 = -1e300, U0 = 1e300, U1 = -1e300, V0 = 1e300, V1 = -1e300, a0 = 1e300, a1 = -1e300;
    g.live = false;
    for (int a = 0; a < K; a++) {
        const Poly& P = t.P[a]; if (P.v.empty()) continue; g.live = true;
        for (auto& p : P.v) {
            double X = sgx * (hSW ? p.y : p.x), Y = sgy * (hSW ? p.x : p.y), Uu = (X + Y) * SQH, Vv = (-X + Y) * SQH;
            X0 = min(X0, X); X1 = max(X1, X); Y0 = min(Y0, Y); Y1 = max(Y1, Y); U0 = min(U0, Uu); U1 = max(U1, Uu); V0 = min(V0, Vv); V1 = max(V1, Vv);
        }
        double lo, hi;
        if (tilted) { lo = thb[a] - PI4; hi = thb[a + 1] - PI4; }
        else if (0.5 * (thb[a] + thb[a + 1]) < PI4) { lo = thb[a]; hi = thb[a + 1]; }
        else { lo = thb[a] - PI2; hi = thb[a + 1] - PI2; }
        a0 = min(a0, lo); a1 = max(a1, hi);
    }
    g.X = mkI(X0, X1); g.Y = mkI(Y0, Y1); g.U = mkI(U0, U1); g.V = mkI(V0, V1);
    g.ang = sa > 0 ? Iv2{ a0 - 1e-9, a1 + 1e-9 } : Iv2{ -a1 - 1e-9, -a0 + 1e-9 };
}

// Hypotheses of one corner from the five role geometries (frame of the corner).  Returns -1 if all hold with margin HMARGIN,
// otherwise the code of the first failing check: 1 H1a, 2 H1b, 3 H1c, 4 H2 (a, b or range of s), 5 H3, 6 G.
// grp: 0 all checks, 1 only (H1) (tiles B, T, Z), 2 only (H2), (H3), (G) (tiles A, B, C).
static int cornerHyp(const RG& A, const RG& B, const RG* C, const RG& T, const RG& Z, int m, double* worst, int grp = 0) {
    Iv2 be = B.ang, cb = icos(be), sb = isin(be);
    if (be.hi > 0.7 || be.lo < -0.7) return 7;
    if (grp != 2 && (Z.ang.hi > 0.7 || Z.ang.lo < -0.7 || T.ang.hi > 0.7 || T.ang.lo < -0.7)) return 7;
    if (grp != 1 && (A.ang.hi > 0.7 || A.ang.lo < -0.7)) return 7;
    Iv2 pU = iadd(B.U, iscal(cb, SQH)), pV = iadd(B.V, iscal(sb, SQH));           // apex p = b + (e + f)/2
    if (grp != 2) {
    // (H1a) 0 < (p - z).w0perp < (cos phi - |sin phi|)/2
    Iv2 a = isub(pV, Z.V); Iv2 phi = Z.ang, cph = icos(phi), sph = isin(phi);
    Iv2 wz = iscal(isub(cph, iabs(sph)), 0.5);
    double m1 = min(a.lo, wz.lo - a.hi); if (worst) worst[0] = m1;
    if (m1 <= HMARGIN) return 1;
    // (H1b) |(p - c_T).w0perp| < (cos psi - |sin psi|)/2
    Iv2 psi = T.ang, cps = icos(psi), sps = isin(psi);
    Iv2 wt = iscal(isub(cps, iabs(sps)), 0.5);
    double m2 = wt.lo - iabs(isub(pV, T.V)).hi; if (worst) worst[1] = m2;
    if (m2 <= HMARGIN) return 2;
    // (H1c) 0 < q_T and q_Z cos psi - q_T cos phi > 0, q_T = (c_T - p).e(pi/4 + psi), q_Z = (z - p).e(pi/4 + phi)
    Iv2 qT = iadd(imul(isub(T.U, pU), cps), imul(isub(T.V, pV), sps));
    Iv2 qZ = iadd(imul(isub(Z.U, pU), cph), imul(isub(Z.V, pV), sph));
    double m3 = min(qT.lo, isub(imul(qZ, cps), imul(qT, cph)).lo); if (worst) worst[2] = m3;
    if (m3 <= HMARGIN) return 3;
    }
    if (grp == 1) return -1;
    // (H2) vertical line through A; parameters s+ (used when beta > 0) and s- (used when beta < 0)
    bool needP = be.hi > 0, needM = be.lo < 0;
    Iv2 dX = isub(B.X, A.X), dY = isub(B.Y, A.Y);
    Iv2 d = iadd(imul(dX, cb), imul(dY, sb));
    Iv2 ga = isub(be, A.ang), cga = icos(ga), sga = isin(ga);
    double w = iscal(isub(cga, iabs(sga)), 0.5).lo;
    double sP = min(1.0, d.lo + 0.5 + w) - HMU, sM = max(0.0, d.hi + 0.5 - w) + HMU;
    Iv2 cA = icos(A.ang), sA = isin(A.ang);
    Iv2 h2b0 = iadd(imul(dX, ineg(sA)), imul(dY, cA));
    double m4 = 1e300;
    if (needP || !needM) { m4 = min(m4, min(min(sP, 1 - sP), min(w - (d.hi + 0.5 - sP), w - (sP - d.lo - 0.5)))); m4 = min(m4, iadd(h2b0, iscal(sga, 0.5 - sP)).lo); }
    if (needM) { m4 = min(m4, min(min(sM, 1 - sM), min(w - (d.hi + 0.5 - sM), w - (sM - d.lo - 0.5)))); m4 = min(m4, iadd(h2b0, iscal(sga, 0.5 - sM)).lo); }
    if (worst) worst[3] = m4;
    if (m4 <= HMARGIN) return 4;
    // (H3) horizontal line through C at an east corner; s'+ small, s'- large.  At a west corner s'+ = 0, s'- = 1.
    double tP = 0.0, tM = 1.0, m5 = 1e300;
    if (C) {
        Iv2 eX = isub(B.X, C->X), eY = isub(B.Y, C->Y);
        Iv2 dp = iadd(imul(eX, ineg(sb)), imul(eY, cb));
        Iv2 gp = isub(be, C->ang), cgp = icos(gp), sgp = isin(gp);
        if (C->ang.hi > 0.7 || C->ang.lo < -0.7) return 5;
        double wp = iscal(isub(cgp, iabs(sgp)), 0.5).lo;
        tP = max(0.0, dp.hi + 0.5 - wp) + HMU; tM = min(1.0, dp.lo + 0.5 + wp) - HMU;
        Iv2 cC = icos(C->ang), sC = isin(C->ang);
        Iv2 h3b0 = iadd(imul(eX, cC), imul(eY, sC));
        if (needP || !needM) { m5 = min(m5, min(min(tP, 1 - tP), min(wp - (dp.hi + 0.5 - tP), wp - (tP - dp.lo - 0.5)))); m5 = min(m5, isub(h3b0, iscal(sgp, 0.5 - tP)).lo); }
        if (needM) { m5 = min(m5, min(min(tM, 1 - tM), min(wp - (dp.hi + 0.5 - tM), wp - (tM - dp.lo - 0.5)))); m5 = min(m5, isub(h3b0, iscal(sgp, 0.5 - tM)).lo); }
        if (worst) worst[4] = m5;
        if (m5 <= HMARGIN) return 5;
    }
    // (G) s+ - s'+ >= (m + 2) tan(beta/2) for beta > 0;  s'- - s- >= (m + 2) tan(|beta|/2) for beta < 0
    double m6 = 1e300;
    if (needP) m6 = min(m6, sP - tP - (m + 2) * tan(be.hi / 2));
    if (needM) m6 = min(m6, tM - sM - (m + 2) * tan(-be.lo / 2));
    if (worst) worst[5] = m6;
    if (m6 <= HMARGIN) return 6;
    return -1;
}

// true if the hypotheses hold on the node.  Otherwise inv[0..ninv) are the tiles of the first failing check.
static bool hypCheck(State& S, int* inv, int& ninv, int& failId) {
    double sh = ((hSW + hFX + hFY) & 1) ? -1.0 : 1.0;
    for (int k = 0; k < 4; k++) {
        if (HSELK >= 0 && k != HSELK) continue;
        const CornerDef& c = CORNER[k];
        double sgx = c.sx * (hFX ? -1.0 : 1.0), sgy = c.sy * (hFY ? -1.0 : 1.0), sa = c.sx * c.sy * sh;
        RG A, B, Cg, T, Z;
        roleGeom(S.T[roleTile[c.A]], false, sgx, sgy, sa, A); roleGeom(S.T[roleTile[c.B]], false, sgx, sgy, sa, B);
        roleGeom(S.T[roleTile[c.T]], true, sgx, sgy, sa, T); roleGeom(S.T[roleTile[ZPOS]], true, sgx, sgy, sa, Z);
        if (c.C >= 0) roleGeom(S.T[roleTile[c.C]], false, sgx, sgy, sa, Cg);
        int r = cornerHyp(A, B, c.C >= 0 ? &Cg : nullptr, T, Z, c.m, nullptr, HSELG);
        if (r < 0) continue;
        failId = 10 * k + r; hypFailCount[r]++; ninv = 0;
        int tA = roleTile[c.A], tB = roleTile[c.B], tT = roleTile[c.T], tZ = roleTile[ZPOS], tC = c.C >= 0 ? roleTile[c.C] : -1;
        if (r == 1) { inv[ninv++] = tB; inv[ninv++] = tZ; }
        else if (r == 2) { inv[ninv++] = tB; inv[ninv++] = tT; }
        else if (r == 3) { inv[ninv++] = tB; inv[ninv++] = tT; inv[ninv++] = tZ; }
        else if (r == 4) { inv[ninv++] = tA; inv[ninv++] = tB; }
        else if (r == 5) { inv[ninv++] = tC; inv[ninv++] = tB; }
        else if (r == 6) { inv[ninv++] = tA; inv[ninv++] = tB; if (tC >= 0) inv[ninv++] = tC; }
        else { inv[ninv++] = tB; if (HSELG != 1) { inv[ninv++] = tA; if (tC >= 0) inv[ninv++] = tC; } if (HSELG != 2) { inv[ninv++] = tT; inv[ninv++] = tZ; } }
        return false;
    }
    return true;
}

// ---- search: leaves are EXCLUDED (dead tile), CONTAINED (hypotheses hold), OPEN (depth or size limit), UNEXPLORED (budget)
enum { R_EXC = 0, R_CONT = 1, R_OPEN = 2, R_UNEXP = 3 };
static long nExc = 0, nCont = 0, nOpen = 0, nUnexp = 0; static double mExc = 0, mCont = 0, mOpen = 0, mUnexp = 0;
static vector<int> ctrlLeaf;                    // per control: bit 1 contained leaf, 2 open leaf, 4 unexplored
static State* lastStuck = nullptr;
static bool budgetOut = false;
static void printNode(const char* tag, State& S, int depth, int failId) {
    printf("%s depth=%d fail=%d\n", tag, depth, failId);
    for (int i = 0; i < NT; i++) { double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l);
        double tot = 0; for (int a = 0; a < K; a++) if (!S.T[i].P[a].v.empty()) tot += thb[a + 1] - thb[a];
        printf("%sT tile %d mark %d live %d [%d..%d] box %.5f %.5f %.5f %.5f angw %.4f\n", tag, i, tiles[i], nl, f, l, x0, x1, y0, y1, tot); }
}
static int solve2(State& S, int depth) {
    double meas = ldexp(1.0, -depth);
    if (budgetOut || nNodes >= MAXNODES || chrono::duration<double>(chrono::steady_clock::now() - T0).count() > MAXTIME) {
        budgetOut = true; nUnexp++; mUnexp += meas;
        if (!ctrls.empty()) for (size_t q = 0; q < ctrls.size(); q++) if (poseInC(S, ctrls[q])) ctrlLeaf[q] |= 4;
        if (!lastStuck) lastStuck = new State(S);
        return R_UNEXP;
    }
    nNodes++;
    vector<char> cin0(ctrls.size(), 0);
    for (size_t q = 0; q < ctrls.size(); q++) cin0[q] = poseInC(S, ctrls[q]);
    if (!ctrls.empty() && ctrlRootIn.empty()) { ctrlRootIn.assign(ctrls.size(), 0); ctrlLeaf.assign(ctrls.size(), 0); for (size_t q = 0; q < ctrls.size(); q++) ctrlRootIn[q] = cin0[q]; }
    if (depth > maxDepth) maxDepth = depth;
    int dead = propagate(S);
    for (size_t q = 0; q < ctrls.size(); q++) if (cin0[q] && (dead != -1 || !poseInC(S, ctrls[q]))) { ctrlViolN++; printf("CONTROLS_VIOLATION node=%ld control=%d dead=%d\n", nNodes, (int)q, dead); }
    if (dead >= 0) { if (cert) fprintf(cert, "E %d\n", dead); nLeaves++; nExc++; mExc += meas; return R_EXC; }
    if (dead == -2) { if (cert) fprintf(cert, "M %d %d %.0f %.0f\n", meetI, meetJ, meetX, meetY); nLeaves++; nExc++; mExc += meas; return R_EXC; }
    if (!firstStuck) firstStuck = new State(S);
    int inv[8], ninv = 0, failId = -1;
    if (HYPMODE) {
        if (hypCheck(S, inv, ninv, failId)) {
            nCont++; mCont += meas; if (cert) fprintf(cert, "H\n");
            for (size_t q = 0; q < ctrls.size(); q++) if (cin0[q]) ctrlLeaf[q] |= 1;
            return R_CONT;
        }
    }
    // choose a split: largest weighted spread; among the tiles of the failing hypothesis while one of them is wider than HSPLIT
    int bi = -1, bk = 0; double bs_ = -1, bval = 0; int bmid = 0;
    for (int pass = (HYPMODE && ninv > 0) ? 0 : 1; pass < 2; pass++) {
        bi = -1; bs_ = -1;
        for (int i = 0; i < NT; i++) {
            if (pass == 0) { bool isin_ = false; for (int q = 0; q < ninv; q++) if (inv[q] == i) isin_ = true; if (!isin_) continue; }
            if (pass == 1 && LOCALR > 0 && ninv > 0) {   // local rule: only tiles whose mark is within LOCALR of the mark of a tile of the failing hypothesis
                bool near_ = false; for (int q = 0; q < ninv; q++) if (hypot(mark[tiles[i]].x - mark[tiles[inv[q]]].x, mark[tiles[i]].y - mark[tiles[inv[q]]].y) <= LOCALR) near_ = true;
                if (!near_) continue;
            }
            double x0, y0, x1, y1; int nl, f, l; tileBox(S.T[i], x0, y0, x1, y1, nl, f, l);
            double sx = x1 - x0, sy = y1 - y0, st = (nl > 1) ? WTHETA * (thb[l + 1] - thb[f]) / 1.5707963 : 0;
            if (ANGW >= 0 && nl > 1) { double tot = 0; for (int a = 0; a < K; a++) if (!S.T[i].P[a].v.empty()) tot += thb[a + 1] - thb[a]; st = ANGW * tot; }
            if (!noAng.empty() && i < (int)noAng.size() && noAng[i]) st = 0;   // h1
            if (pass == 1 && !splitW.empty()) { sx *= splitW[i]; sy *= splitW[i]; st *= splitW[i]; }
            if (sx > bs_) { bs_ = sx; bi = i; bk = 0; bval = 0.5 * (x0 + x1); }
            if (sy > bs_) { bs_ = sy; bi = i; bk = 1; bval = 0.5 * (y0 + y1); }
            if (st > bs_) { bs_ = st; bi = i; bk = 2; int c = 0; bmid = f + 1; for (int a = 0; a < K; a++) if (!S.T[i].P[a].v.empty()) { c++; if (2 * c > nl) { bmid = a; break; } } if (bmid <= f) bmid = f + 1; }
        }
        if (pass == 0 && bs_ >= HSPLIT) break;
    }
    if (bi < 0 || bs_ < MINSPREAD || depth >= MAXDEPTH) {
        nOpen++; mOpen += meas;
        for (size_t q = 0; q < ctrls.size(); q++) if (cin0[q]) ctrlLeaf[q] |= 2;
        if (nOpen <= OPENPRINT) printNode("OPEN", S, depth, failId);
        if (!lastStuck) lastStuck = new State(S);
        return R_OPEN;
    }
    double Ci = nearbyint(bval * CS);
    if (cert) fprintf(cert, "S %d %d %.0f\n", bi, bk, bk == 2 ? (double)bmid : Ci);
    int worst = R_EXC;
    for (int side = 0; side < 2; side++) {
        State C = S; Tile& t = C.T[bi]; vector<Pt> R;
        for (int a = 0; a < K; a++) {
            Poly& P = t.P[a]; if (P.v.empty()) continue;
            if (bk == 2) { if ((side == 0) ? (a >= bmid) : (a < bmid)) { P.v.clear(); P.id = polyCounter++; } continue; }
            double A = (bk == 0) ? 1 : 0, B = (bk == 1) ? 1 : 0, c = Ci / CS;
            if (side == 1) { A = -A; B = -B; c = -c; }
            clipPoly(P.v, A, B, c + TOL, R); P.v.swap(R); P.id = polyCounter++; bboxOf(P); t.dirty[a] = 1;
        }
        t.ver++;
        int r = solve2(C, depth + 1);
        if (r > worst) worst = r;
    }
    return worst;
}

// control of the map from tile domains (board frame, symmetry h of the pattern) to role geometries: each tile gets a
// one-point polygon in the first bin that contains its angle; the output has the format of HYPTEST.
static void hypPoseReport(const vector<vector<double>>& pose, int it) {
    State S; S.T.resize(NT);
    for (int i = 0; i < NT; i++) {
        S.T[i].P.resize(K);
        double th = fmod(pose[i][2], PI2); if (th < 0) th += PI2;
        double t = tan(th / 2);
        for (int a = 0; a < K; a++) if (t >= tbreak[a] - 1e-15 && t <= tbreak[a + 1] + 1e-15) { S.T[i].P[a].v = { Pt{ pose[i][0], pose[i][1] } }; break; }
    }
    double sh = ((hSW + hFX + hFY) & 1) ? -1.0 : 1.0;
    printf("HYPTEST %d", it); bool all = true;
    for (int k = 0; k < 4; k++) {
        const CornerDef& c = CORNER[k];
        double sgx = c.sx * (hFX ? -1.0 : 1.0), sgy = c.sy * (hFY ? -1.0 : 1.0), sa = c.sx * c.sy * sh;
        RG A, B, Cg, T, Z;
        roleGeom(S.T[roleTile[c.A]], false, sgx, sgy, sa, A); roleGeom(S.T[roleTile[c.B]], false, sgx, sgy, sa, B);
        roleGeom(S.T[roleTile[c.T]], true, sgx, sgy, sa, T); roleGeom(S.T[roleTile[ZPOS]], true, sgx, sgy, sa, Z);
        if (c.C >= 0) roleGeom(S.T[roleTile[c.C]], false, sgx, sgy, sa, Cg);
        double w[6] = { 9, 9, 9, 9, 9, 9 };
        int r = cornerHyp(A, B, c.C >= 0 ? &Cg : nullptr, T, Z, c.m, w);
        if (r >= 0) all = false;
        printf(" | corner %d fail=%d margins %.5f %.5f %.5f %.5f %.5f %.5f", k, r, w[0], w[1], w[2], w[3], w[4], w[5]);
    }
    printf(" | %s\n", all ? "HOLD" : "FAIL");
}

// stand-alone test of the hypothesis evaluation: boxes of the 15 roles in the catalogue frame (x0 x1 y0 y1 dev0 dev1 per role)
static int hypTest(const char* path) {
    FILE* f = fopen(path, "r"); if (!f) return 2;
    int n; if (fscanf(f, "%d", &n) != 1) return 2;
    for (int it = 0; it < n; it++) {
        double b[15][6]; for (int p = 0; p < 15; p++) for (int q = 0; q < 6; q++) if (fscanf(f, "%lf", &b[p][q]) != 1) return 2;
        printf("HYPTEST %d", it); bool all = true;
        for (int k = 0; k < 4; k++) {
            const CornerDef& c = CORNER[k]; RG g[15];
            for (int p = 0; p < 15; p++) {
                double X0 = 1e300, X1 = -1e300, Y0 = 1e300, Y1 = -1e300, U0 = 1e300, U1 = -1e300, V0 = 1e300, V1 = -1e300;
                for (int cx = 0; cx < 2; cx++) for (int cy = 0; cy < 2; cy++) { double X = c.sx * b[p][cx], Y = c.sy * b[p][2 + cy], Uu = (X + Y) * SQH, Vv = (-X + Y) * SQH;
                    X0 = min(X0, X); X1 = max(X1, X); Y0 = min(Y0, Y); Y1 = max(Y1, Y); U0 = min(U0, Uu); U1 = max(U1, Uu); V0 = min(V0, Vv); V1 = max(V1, Vv); }
                g[p].X = mkI(X0, X1); g[p].Y = mkI(Y0, Y1); g[p].U = mkI(U0, U1); g[p].V = mkI(V0, V1);
                double sa = c.sx * c.sy; g[p].ang = sa > 0 ? Iv2{ b[p][4] - 1e-12, b[p][5] + 1e-12 } : Iv2{ -b[p][5] - 1e-12, -b[p][4] + 1e-12 }; g[p].live = true;
            }
            double w[6] = { 9, 9, 9, 9, 9, 9 };
            int r = cornerHyp(g[c.A], g[c.B], c.C >= 0 ? &g[c.C] : nullptr, g[c.T], g[ZPOS], c.m, w);
            if (r >= 0) all = false;
            printf(" | corner %d fail=%d margins %.5f %.5f %.5f %.5f %.5f %.5f", k, r, w[0], w[1], w[2], w[3], w[4], w[5]);
        }
        printf(" | %s\n", all ? "HOLD" : "FAIL");
    }
    fclose(f); return 0;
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
        else if (!strcmp(key, "CONTROL")) { int n; fscanf(f, "%d", &n); ctrl.assign(n, vector<double>(3)); for (auto& c : ctrl) fscanf(f, "%lf %lf %lf", &c[0], &c[1], &c[2]); }
        else if (!strcmp(key, "CERT")) fscanf(f, "%1023s", certName);
        else if (!strcmp(key, "HALF")) { int n; fscanf(f, "%d", &n); for (int k = 0; k < n; k++) { HalfR h; fscanf(f, "%d %lf %lf %lf", &h.tile, &h.a, &h.b, &h.c); halfR.push_back(h); } }
        else if (!strcmp(key, "BINS")) { int n; fscanf(f, "%d", &n); for (int k = 0; k < n; k++) { BinR b; fscanf(f, "%d %d %d", &b.tile, &b.lo, &b.hi); binR.push_back(b); } }
        else if (!strcmp(key, "SPLITW")) { int n; fscanf(f, "%d", &n); splitW.resize(n); for (auto& w : splitW) fscanf(f, "%lf", &w); }
        else if (!strcmp(key, "MAXTIME")) fscanf(f, "%lf", &MAXTIME);
        else if (!strcmp(key, "HYP")) { HYPMODE = 1; fscanf(f, "%d %d %d", &hSW, &hFX, &hFY); for (int p = 0; p < 15; p++) fscanf(f, "%d", &roleTile[p]); }
        else if (!strcmp(key, "HMU")) fscanf(f, "%lf", &HMU);
        else if (!strcmp(key, "HMARGIN")) fscanf(f, "%lf", &HMARGIN);
        else if (!strcmp(key, "HSPLIT")) fscanf(f, "%lf", &HSPLIT);
        else if (!strcmp(key, "LOCALR")) fscanf(f, "%lf", &LOCALR);
        else if (!strcmp(key, "HYPSEL")) fscanf(f, "%d %d", &HSELK, &HSELG);
        else if (!strcmp(key, "MINSPREAD")) fscanf(f, "%lf", &MINSPREAD);
        else if (!strcmp(key, "MAXDEPTH")) fscanf(f, "%d", &MAXDEPTH);
        else if (!strcmp(key, "HYPPOSE")) { int nc, n; fscanf(f, "%d %d", &nc, &n); hypPoses.assign(nc, vector<vector<double>>(n, vector<double>(3))); for (auto& cc : hypPoses) for (auto& c : cc) fscanf(f, "%lf %lf %lf", &c[0], &c[1], &c[2]); }
        else if (!strcmp(key, "OPENPRINT")) fscanf(f, "%d", &OPENPRINT);
        else if (!strcmp(key, "HYPTEST")) { char pth[1024]; fscanf(f, "%1023s", pth); fclose(f); return hypTest(pth); }
        else if (!strcmp(key, "ANGW")) fscanf(f, "%lf", &ANGW);
        else if (!strcmp(key, "NOANG")) { int n; fscanf(f, "%d", &n); noAng.assign(64, 0); for (int k = 0; k < n; k++) { int x; fscanf(f, "%d", &x); if (x >= 0 && x < 64) noAng[x] = 1; } }
        else if (!strcmp(key, "CONTROLS")) { int nc, n; fscanf(f, "%d %d", &nc, &n); ctrls.assign(nc, vector<vector<double>>(n, vector<double>(3))); for (auto& cc : ctrls) for (auto& c : cc) fscanf(f, "%lf %lf %lf", &c[0], &c[1], &c[2]); }
        else { fprintf(stderr, "unknown key %s\n", key); return 2; }
    }
    fclose(f);
    auto t0 = chrono::steady_clock::now(); T0 = t0;
    // angle tables
    bc.resize(K + 1); bs.resize(K + 1); tbreak.resize(K + 1);
    for (int k = 0; k <= K; k++) tbreak[k] = tq[k].first / tq[k].second;
    thb.resize(K + 1); for (int k = 0; k <= K; k++) thb[k] = 2 * atan(tbreak[k]);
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
    if (!hypPoses.empty()) { for (size_t q = 0; q < hypPoses.size(); q++) hypPoseReport(hypPoses[q], (int)q); return 0; }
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
    // F1: initial restrictions.  Bins: a tile named in BINS keeps only the bins of its ranges.  Half-planes: closed, outward tolerance TOL.
    { vector<vector<char>> allow(NT); for (auto& b : binR) { if (allow[b.tile].empty()) allow[b.tile].assign(K, 0); for (int a = max(0, b.lo); a <= min(K - 1, b.hi); a++) allow[b.tile][a] = 1; }
      for (int i = 0; i < NT; i++) if (!allow[i].empty()) for (int a = 0; a < K; a++) if (!allow[i][a]) { S.T[i].P[a].v.clear(); S.T[i].P[a].id = polyCounter++; }
      vector<Pt> R; for (auto& h : halfR) for (int a = 0; a < K; a++) { Poly& P = S.T[h.tile].P[a]; if (P.v.empty()) continue; clipPoly(P.v, h.a, h.b, h.c + TOL * hypot(h.a, h.b), R); P.v.swap(R); P.id = polyCounter++; bboxOf(P); } }
    if (certName[0]) cert = fopen(certName, "w");
    int rs = solve2(S, 0); bool ok = (rs == R_EXC);
    if (cert) fclose(cert);
    double sec = chrono::duration<double>(chrono::steady_clock::now() - t0).count();
    printf("RESULT %s exc=%ld cont=%ld open=%ld unexp=%ld mexc=%.6g mcont=%.6g mopen=%.6g munexp=%.6g hf1=%ld hf2=%ld hf3=%ld hf4=%ld hf5=%ld hf6=%ld hf7=%ld nodes=%ld leaves=%ld steps=%ld time=%.2f core=%ld near=%ld avoid=%ld ban=%ld pair=%ld gsteps=%ld\n", rs == R_EXC ? "EXCLUDED" : rs == R_CONT ? "CLOSED" : "UNDECIDED", nExc, nCont, nOpen, nUnexp, mExc, mCont, mOpen, mUnexp, hypFailCount[1], hypFailCount[2], hypFailCount[3], hypFailCount[4], hypFailCount[5], hypFailCount[6], hypFailCount[7], nNodes, nLeaves, nSteps, sec, nByReason[0], nByReason[1], nByReason[2], nByReason[3], nByReason[4], nGSteps);
    if (!ctrl.empty()) printf("CONTROL root_in=%d violations=%d\n", ctrlRoot, ctrlViol);
    printf("DEPTH %d\n", maxDepth);
    if (!ctrls.empty()) { int nin = 0; for (int v : ctrlRootIn) nin += v; int c1 = 0, c2 = 0, c4 = 0; for (int v : ctrlLeaf) { c1 += (v & 1) != 0; c2 += (v & 2) != 0; c4 += (v & 4) != 0; } printf("CONTROLS n=%d root_in=%d violations=%ld contained=%d openleaf=%d unexplored=%d in:", (int)ctrls.size(), nin, ctrlViolN, c1, c2, c4); for (size_t q = 0; q < ctrlRootIn.size(); q++) if (ctrlRootIn[q]) printf(" %d", (int)q); printf("\n"); }
    if (!ok && lastStuck) { for (int i = 0; i < NT; i++) { double x0, y0, x1, y1; int nl, f, l; tileBox(lastStuck->T[i], x0, y0, x1, y1, nl, f, l);
        printf("LAST tile %d mark %d live %d [%d..%d] box %.4f %.4f %.4f %.4f\n", i, tiles[i], nl, f, l, x0, x1, y0, y1); } }
    if (!ok && firstStuck) printSurvivors(*firstStuck);
    if (ok && dump && firstStuck) printSurvivors(*firstStuck);
    return 0;
}

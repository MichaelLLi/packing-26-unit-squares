// sqpack.cpp  --  search engine for packing n unit squares in the smallest square.
// Own code (no third-party sources).  Build:
//   g++ -O2 -fopenmp -static-libstdc++ -static-libgcc sqpack.cpp -o sqpack.exe
//
// Variables: (x_i, y_i, theta_i) for each square (centre and angle) and the side S.
//
// Non-overlap of squares A,B holds iff for one of the four edge normals w (two of A, two of B) all four
// corners of the other square lie beyond the edge line:  g_c = sg*(P_c - p_owner).w - 1/2 >= 0, c=1..4.
// Each g_c is smooth, which avoids the V-shaped kink of the closed-form separating-axis gap
//   gap = |d.w| - 1/2 - (|cos D|+|sin D|)/2      (D = angle difference)
// at aligned face contact.  The closed form is used only to select axes and as an independent check.
// Walls: every corner of every square inside [0,S]^2 (16 smooth constraints per square).
//
// Objective:  w*S + sum_k psi(g_k; lam_k, mu),  psi = (max(0, lam - mu g)^2 - lam^2)/(2 mu)
//   global phase : lam = 0, pair term = min over the four axes of the penalty (continuous, piecewise C1),
//                  mu continuation from soft to hard
//   polish       : augmented Lagrangian with the axis of every near pair frozen per outer iteration
// Inner solver: L-BFGS with Armijo backtracking, analytic gradients.
//
// Modes (argv[1]):  rand | seed ; with target=... the global phase is a fixed-side overlap minimisation.
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <cstring>
#include <vector>
#include <random>
#include <algorithm>
#include <string>
#include <omp.h>

static const double PI = 3.14159265358979323846;
static const int MAXN = 64;

struct Prob {
    int n;
    double w;      // weight on S
    bool fixS;     // S held fixed
    double mu;
    bool frozen;   // polish mode
    std::vector<int> axis;     // per pair: -1 or 0..3 (0:u_i 1:v_i 2:u_j 3:v_j)
    std::vector<double> sg;    // per pair sign
    std::vector<double> lamP;  // npair*4
    std::vector<double> lamW;  // n*16
    void init(int n_){ n=n_; w=1; fixS=false; mu=1; frozen=false; int np=n*(n-1)/2;
        axis.assign(np,-1); sg.assign(np,1.0); lamP.assign(np*4,0.0); lamW.assign(n*16,0.0); }
    void clearlam(){ std::fill(lamP.begin(),lamP.end(),0.0); std::fill(lamW.begin(),lamW.end(),0.0); std::fill(axis.begin(),axis.end(),-1); }
};

static inline double sgn(double x){ return x>0?1.0:(x<0?-1.0:0.0); }

struct Geo { double c[MAXN], s[MAXN], ox[MAXN][4], oy[MAXN][4]; };
static inline void geo(int n, const double* v, Geo& G){
    static const double al[4]={1,1,-1,-1}, be[4]={1,-1,1,-1};
    for(int i=0;i<n;i++){
        double c=cos(v[3*i+2]), s=sin(v[3*i+2]); G.c[i]=c; G.s[i]=s;
        for(int k=0;k<4;k++){ G.ox[i][k]=0.5*(al[k]*c-be[k]*s); G.oy[i][k]=0.5*(al[k]*s+be[k]*c); }
    }
}

// closed-form separating-axis gaps for pair (i,j); returns max gap, sets which (0..3) and the sign of d.w
static inline double sat_gap(const double* v, const Geo& G, int i, int j, int* which, double* sgo, double* all4)
{
    const double dx=v[3*j]-v[3*i], dy=v[3*j+1]-v[3*i+1];
    const double ci=G.c[i], si=G.s[i], cj=G.c[j], sj=G.s[j];
    const double cd=ci*cj+si*sj, sd=sj*ci-cj*si;
    const double h=0.5*(fabs(cd)+fabs(sd));
    double a[4]={ dx*ci+dy*si, -dx*si+dy*ci, dx*cj+dy*sj, -dx*sj+dy*cj };
    int b=0; for(int q=1;q<4;q++) if (fabs(a[q])>fabs(a[b])) b=q;
    if (which) *which=b;
    if (sgo) *sgo=(a[b]>=0)?1.0:-1.0;
    if (all4) for(int q=0;q<4;q++) all4[q]=fabs(a[q])-0.5-h;
    return fabs(a[b])-0.5-h;
}

// independent feasibility check: max violation over all pairs and walls (closed-form SAT)
static double max_violation(int n, const double* v)
{
    Geo G; geo(n,v,G);
    const double S=v[3*n];
    double viol=0;
    for(int i=0;i<n;i++) for(int j=i+1;j<n;j++){ double g=sat_gap(v,G,i,j,NULL,NULL,NULL); viol=std::max(viol,-g); }
    for(int i=0;i<n;i++){
        double hw=0.5*(fabs(G.c[i])+fabs(G.s[i]));
        viol=std::max(viol,-(v[3*i]-hw)); viol=std::max(viol,-(S-v[3*i]-hw));
        viol=std::max(viol,-(v[3*i+1]-hw)); viol=std::max(viol,-(S-v[3*i+1]-hw));
    }
    return viol;
}

// pair term for axis `ax` (0:u_i 1:v_i 2:u_j 3:v_j) with sign sg.  lam: 4 multipliers (or NULL = zeros).
// returns value, writes local gradient loc[6] = d/d(xi,yi,ti,xj,yj,tj).  If gv != NULL, writes the 4 g values.
static inline double pair_term(const double* v, const Geo& G, int i, int j, int ax, double sg,
                               const double* lam, double mu, double* loc, double* gv)
{
    int A=(ax<2)?i:j, B=(ax<2)?j:i;
    const double cA=G.c[A], sA=G.s[A];
    double wx,wy,wpx,wpy;
    if ((ax&1)==0){ wx=cA; wy=sA; wpx=-sA; wpy=cA; } else { wx=-sA; wy=cA; wpx=-cA; wpy=-sA; }
    // sg is defined w.r.t. d = p_j - p_i ; for owner j the direction from owner to other is -d
    double sgo=(ax<2)?sg:-sg;
    const double dx=v[3*B]-v[3*A], dy=v[3*B+1]-v[3*A+1];
    const double base=sgo*(dx*wx+dy*wy)-0.5;
    double F=0, gA[3]={0,0,0}, gB[3]={0,0,0};
    for(int k=0;k<4;k++){
        const double ox=G.ox[B][k], oy=G.oy[B][k];
        const double gk=base+sgo*(ox*wx+oy*wy);
        if (gv) gv[k]=gk;
        const double lk=lam?lam[k]:0.0;
        const double t=lk-mu*gk;
        if (t>0){
            F+=(t*t-lk*lk)/(2*mu);
            const double px=sgo*wx, py=sgo*wy;
            gB[0]-=t*px; gB[1]-=t*py; gA[0]+=t*px; gA[1]+=t*py;
            gB[2]-=t*sgo*(-oy*wx+ox*wy);
            gA[2]-=t*sgo*((dx+ox)*wpx+(dy+oy)*wpy);
        } else F-=lk*lk/(2*mu);
    }
    if (ax<2){ loc[0]=gA[0];loc[1]=gA[1];loc[2]=gA[2];loc[3]=gB[0];loc[4]=gB[1];loc[5]=gB[2]; }
    else     { loc[3]=gA[0];loc[4]=gA[1];loc[5]=gA[2];loc[0]=gB[0];loc[1]=gB[1];loc[2]=gB[2]; }
    return F;
}

static double evalF(const Prob& P, const double* v, double* g)
{
    const int n=P.n, N=3*n+1;
    const double S=v[3*n], mu=P.mu;
    for(int i=0;i<N;i++) g[i]=0.0;
    double F=P.w*S, gS=P.w;
    Geo G; geo(n,v,G);
    int k=0;
    double loc[6], best[6]={0,0,0,0,0,0};
    for(int i=0;i<n;i++){
        for(int j=i+1;j<n;j++,k++){
            if (P.frozen){
                int ax=P.axis[k]; if (ax<0) continue;
                F+=pair_term(v,G,i,j,ax,P.sg[k],&P.lamP[4*k],mu,loc,NULL);
                g[3*i]+=loc[0]; g[3*i+1]+=loc[1]; g[3*i+2]+=loc[2];
                g[3*j]+=loc[3]; g[3*j+1]+=loc[4]; g[3*j+2]+=loc[5];
            } else {
                const double dx=v[3*j]-v[3*i], dy=v[3*j+1]-v[3*i+1];
                if (dx*dx+dy*dy>=2.0) continue;
                const double ci=G.c[i], si=G.s[i], cj=G.c[j], sj=G.s[j];
                const double cd=ci*cj+si*sj, sd=sj*ci-cj*si;
                const double h=0.5*(fabs(cd)+fabs(sd));
                const double a[4]={ dx*ci+dy*si, -dx*si+dy*ci, dx*cj+dy*sj, -dx*sj+dy*cj };
                double m=std::max(std::max(fabs(a[0]),fabs(a[1])),std::max(fabs(a[2]),fabs(a[3])));
                if (m-0.5-h>=0) continue;
                double fb=1e300;
                for(int ax=0;ax<4;ax++){
                    double f=pair_term(v,G,i,j,ax,(a[ax]>=0)?1.0:-1.0,NULL,mu,loc,NULL);
                    if (f<fb){ fb=f; for(int q=0;q<6;q++) best[q]=loc[q]; }
                }
                F+=fb;
                g[3*i]+=best[0]; g[3*i+1]+=best[1]; g[3*i+2]+=best[2];
                g[3*j]+=best[3]; g[3*j+1]+=best[4]; g[3*j+2]+=best[5];
            }
        }
    }
    // walls: every corner inside [0,S]^2
    for(int i=0;i<n;i++){
        const double x=v[3*i], y=v[3*i+1];
        const double* lw=&P.lamW[16*i];
        for(int c=0;c<4;c++){
            const double ox=G.ox[i][c], oy=G.oy[i][c];
            const double X=x+ox, Y=y+oy;
            // d ox/d theta = -oy ; d oy/d theta = ox
            double t;
            double l0=lw[4*c], l1=lw[4*c+1], l2=lw[4*c+2], l3=lw[4*c+3];
            t=l0-mu*X;       if(t>0){ F+=(t*t-l0*l0)/(2*mu); g[3*i]-=t;   g[3*i+2]+=t*oy; } else F-=l0*l0/(2*mu);
            t=l1-mu*(S-X);   if(t>0){ F+=(t*t-l1*l1)/(2*mu); g[3*i]+=t;   g[3*i+2]-=t*oy; gS-=t; } else F-=l1*l1/(2*mu);
            t=l2-mu*Y;       if(t>0){ F+=(t*t-l2*l2)/(2*mu); g[3*i+1]-=t; g[3*i+2]-=t*ox; } else F-=l2*l2/(2*mu);
            t=l3-mu*(S-Y);   if(t>0){ F+=(t*t-l3*l3)/(2*mu); g[3*i+1]+=t; g[3*i+2]+=t*ox; gS-=t; } else F-=l3*l3/(2*mu);
        }
    }
    g[3*n]=P.fixS?0.0:gS;
    return F;
}

struct Work {
    int N, m;
    std::vector<double> Sm, Ym, rho, al, g, d, xt, gt;
    Work(int N_, int m_=12):N(N_),m(m_),Sm(N_*m_),Ym(N_*m_),rho(m_),al(m_),g(N_),d(N_),xt(N_),gt(N_){}
};

// L-BFGS with Armijo backtracking.  Returns number of function evaluations.
static int lbfgs(const Prob& P, double* x, Work& W, int maxit, double gtol, double ftol, double* fout)
{
    const int N=W.N, m=W.m;
    double* g=W.g.data(); double* d=W.d.data(); double* xt=W.xt.data(); double* gt=W.gt.data();
    double f=evalF(P,x,g);
    int nev=1, hist=0, head=0, small=0;
    for (int it=0; it<maxit; it++){
        double gmax=0; for(int i=0;i<N;i++) gmax=std::max(gmax,fabs(g[i]));
        if (gmax<gtol) break;
        for(int i=0;i<N;i++) d[i]=-g[i];
        if (hist>0){
            for (int q=0;q<hist;q++){
                int idx=(head-1-q+m)%m;
                const double* sv=&W.Sm[idx*N]; const double* yv=&W.Ym[idx*N];
                double a=0; for(int i=0;i<N;i++) a+=sv[i]*d[i];
                a*=W.rho[idx]; W.al[idx]=a;
                for(int i=0;i<N;i++) d[i]-=a*yv[i];
            }
            {
                int idx=(head-1+m)%m;
                const double* sv=&W.Sm[idx*N]; const double* yv=&W.Ym[idx*N];
                double sy=0,yy=0; for(int i=0;i<N;i++){ sy+=sv[i]*yv[i]; yy+=yv[i]*yv[i]; }
                double gam=sy/yy; for(int i=0;i<N;i++) d[i]*=gam;
            }
            for (int q=hist-1;q>=0;q--){
                int idx=(head-1-q+m)%m;
                const double* sv=&W.Sm[idx*N]; const double* yv=&W.Ym[idx*N];
                double b=0; for(int i=0;i<N;i++) b+=yv[i]*d[i];
                b*=W.rho[idx];
                double a=W.al[idx];
                for(int i=0;i<N;i++) d[i]+=(a-b)*sv[i];
            }
        }
        double dg=0; for(int i=0;i<N;i++) dg+=d[i]*g[i];
        if (!(dg<0)){ hist=0; for(int i=0;i<N;i++) d[i]=-g[i]; dg=0; for(int i=0;i<N;i++) dg+=d[i]*g[i]; }
        double step=1.0;
        if (hist==0){ double gn=sqrt(-dg); step=std::min(1.0,0.05/gn); }
        { double dm=0; for(int i=0;i<N;i++) dm=std::max(dm,fabs(d[i])); if (step*dm>0.5) step=0.5/dm; }
        double ft=0; bool ok=false;
        for (int ls=0; ls<40; ls++){
            for(int i=0;i<N;i++) xt[i]=x[i]+step*d[i];
            ft=evalF(P,xt,gt); nev++;
            if (ft<=f+1e-4*step*dg){ ok=true; break; }
            step*=0.5;
        }
        if (!ok){
            if (hist>0){ hist=0; continue; }
            break;
        }
        {
            double* sv=&W.Sm[head*N]; double* yv=&W.Ym[head*N];
            double sy=0, ss=0, yy=0;
            for(int i=0;i<N;i++){ sv[i]=xt[i]-x[i]; yv[i]=gt[i]-g[i]; sy+=sv[i]*yv[i]; ss+=sv[i]*sv[i]; yy+=yv[i]*yv[i]; }
            if (sy>1e-10*sqrt(ss*yy) && sy>0){ W.rho[head]=1.0/sy; head=(head+1)%m; if(hist<m)hist++; }
        }
        double df=f-ft;
        for(int i=0;i<N;i++){ x[i]=xt[i]; g[i]=gt[i]; }
        f=ft;
        if (df<=ftol*std::max(1.0,fabs(f))) { if(++small>=5) break; } else small=0;
    }
    if (fout) *fout=f;
    return nev;
}

struct Params {
    int n=17;
    long long nstarts=1000;
    unsigned long long seed=1;
    int threads=8;
    int init=0;            // 0 uniform angles, 1 mixture aligned/free, 2 all aligned + noise
    double s0fac=1.0;      // initial box side = s0fac*sqrt(n)
    double mu0=10, mu1=1e4, muf=3.0; // penalty schedule
    int it1=300;           // lbfgs its per penalty stage
    double muA=3e3;        // ALM mu
    int itA=1500, nA=40;   // ALM inner its, outer its
    double target=0;       // fixed-side target
    double shi=0;          // compression start side for target mode (0 -> none)
    int ncomp=10;          // compression stages
    int itT=3000;          // lbfgs its in target phase
    double known=0;        // known optimum for hit counting
    double dump=0;         // dump configs with S < dump
    std::string out="run";
    std::string seedfile;
    std::string idfile;
    double sigxy=0.05, sigth=0.05; // seed perturbation
    int nper=100;          // perturbed copies per seed
    int kflip=0;           // number of squares given a fresh random angle/position in seed mode
    int ils=0;             // ILS rounds per start
    double ilsmu=30;       // restart mu in ILS
    double seedmu=0;       // start mu for seeds in direct mode (0 -> mu0)
    bool usetarget=false; int dumpall=0; long long first=0;
    double pb=1e300;       // polish only if penalty-phase side < pb (direct mode)
    double polishE=1e300;  // polish only if target-phase energy < polishE (target mode)
    int ilskind=1;         // ILS perturbation kind (1 = Gaussian shake of all squares)
    double ilssig=0.15;    // ILS shake size
    double ilstol=2e-3;    // ILS acceptance tolerance
};

static void wrap_angles(int n, double* v){
    for(int i=0;i<n;i++){ double t=fmod(v[3*i+2],PI/2); if(t<0)t+=PI/2; v[3*i+2]=t; }
}

// freeze axes of near pairs (hysteresis keeps the previous axis unless another is strictly better)
static void freeze_axes(Prob& P, const double* v)
{
    const int n=P.n; Geo G; geo(n,v,G);
    int k=0; double all4[4];
    for(int i=0;i<n;i++) for(int j=i+1;j<n;j++,k++){
        int b; double sg;
        double gmax=sat_gap(v,G,i,j,&b,&sg,all4);
        // every pair gets a frozen axis (far pairs too), so that no pair is unconstrained during an inner solve
        int old=P.axis[k];
        if (old>=0 && all4[old]>=gmax-1e-10){
            // keep; refresh sign
            const double dx=v[3*j]-v[3*i], dy=v[3*j+1]-v[3*i+1];
            int A=(old<2)?i:j; double wx,wy; if((old&1)==0){wx=G.c[A];wy=G.s[A];} else {wx=-G.s[A];wy=G.c[A];}
            double a=dx*wx+dy*wy; double sgn_new=(a>=0)?1.0:-1.0;
            if (sgn_new!=P.sg[k]){ P.sg[k]=sgn_new; for(int q=0;q<4;q++)P.lamP[4*k+q]=0; }
            continue;
        }
        P.axis[k]=b; P.sg[k]=sg; for(int q=0;q<4;q++)P.lamP[4*k+q]=0;
    }
}

// multiplier update for the frozen constraint set
static void update_lam(Prob& P, const double* v)
{
    const int n=P.n; Geo G; geo(n,v,G);
    const double S=v[3*n], mu=P.mu;
    int k=0; double loc[6], gv[4];
    for(int i=0;i<n;i++) for(int j=i+1;j<n;j++,k++){
        int ax=P.axis[k]; if(ax<0) continue;
        pair_term(v,G,i,j,ax,P.sg[k],&P.lamP[4*k],mu,loc,gv);
        for(int q=0;q<4;q++) P.lamP[4*k+q]=std::max(0.0,P.lamP[4*k+q]-mu*gv[q]);
    }
    for(int i=0;i<n;i++) for(int c=0;c<4;c++){
        double X=v[3*i]+G.ox[i][c], Y=v[3*i+1]+G.oy[i][c];
        double* lw=&P.lamW[16*i+4*c];
        lw[0]=std::max(0.0,lw[0]-mu*X); lw[1]=std::max(0.0,lw[1]-mu*(S-X));
        lw[2]=std::max(0.0,lw[2]-mu*Y); lw[3]=std::max(0.0,lw[3]-mu*(S-Y));
    }
}

// polish with augmented Lagrangian, free S.  returns max violation (independent closed-form check).
// muprev > 0: v is the minimiser of the quadratic penalty with parameter muprev; multipliers are
// initialised with the first-order estimate lam = max(0, -muprev*g).
static double alm_polish(Prob& P, double* v, Work& W, const Params& A, double muprev)
{
    const int n=P.n;
    P.w=1; P.fixS=false; P.frozen=true;
    P.clearlam();
    if (muprev>0){ freeze_axes(P,v); P.mu=muprev; update_lam(P,v); }
    P.mu=A.muA;
    double Sprev=1e300, viol=1e300, violprev=1e300;
    for (int k=0;k<A.nA;k++){
        freeze_axes(P,v);
        lbfgs(P,v,W,A.itA,1e-12,1e-16,NULL);
        update_lam(P,v);
        viol=max_violation(n,v);
        double S=v[3*n];
        if (!(viol<1e10)) { viol=1e300; break; }
        if (viol<1e-12 && fabs(S-Sprev)<1e-12) break;
        if (k>=3 && viol>0.5*violprev && P.mu<3e5) P.mu*=3;
        Sprev=S; violprev=viol;
    }
    P.frozen=false;
    return viol;
}

// global phase A: penalty continuation, free S
static void penalty_phase(Prob& P, double* v, Work& W, const Params& A, double mustart)
{
    P.w=1; P.fixS=false; P.frozen=false;
    for (double mu=mustart; mu<=A.mu1*1.0001; mu*=A.muf){
        P.mu=mu;
        lbfgs(P,v,W,A.it1,1e-9,1e-13,NULL);
    }
}

// global phase B: fixed side, minimise overlap energy; returns energy (sum of squared violations /2)
static double target_phase(Prob& P, double* v, Work& W, const Params& A)
{
    const int n=P.n;
    P.w=0; P.fixS=true; P.mu=1.0; P.frozen=false;
    double E=0;
    if (A.shi>A.target){
        double Sc=v[3*n];
        for (int k=0;k<=A.ncomp;k++){
            double Sn=A.shi+(A.target-A.shi)*k/(double)A.ncomp;
            double r=Sn/Sc;
            for(int i=0;i<n;i++){ v[3*i]*=r; v[3*i+1]*=r; }
            v[3*n]=Sn; Sc=Sn;
            lbfgs(P,v,W,(k<A.ncomp)?A.it1:A.itT,1e-14,1e-17,&E);
        }
    } else {
        double r=A.target/v[3*n];
        for(int i=0;i<n;i++){ v[3*i]*=r; v[3*i+1]*=r; }
        v[3*n]=A.target;
        lbfgs(P,v,W,A.itT,1e-14,1e-17,&E);
    }
    return E;
}

static int count_tilt(int n, const double* v, double tol){
    int c=0; for(int i=0;i<n;i++){ double t=fmod(v[3*i+2],PI/2); if(t<0)t+=PI/2; if (t>tol && t<PI/2-tol) c++; } return c;
}

static void rand_init(int n, double* v, std::mt19937_64& rng, const Params& A){
    std::uniform_real_distribution<double> U(0,1);
    std::normal_distribution<double> G(0,1);
    double S0=A.s0fac*sqrt((double)n);
    double q=U(rng);
    for(int i=0;i<n;i++){
        v[3*i]=0.5+(S0-1.0)*U(rng);
        v[3*i+1]=0.5+(S0-1.0)*U(rng);
        double th;
        if (A.init==0) th=U(rng)*PI/2;
        else if (A.init==1) th=(U(rng)<q)?0.03*G(rng):U(rng)*PI/2;
        else th=0.03*G(rng);
        v[3*i+2]=th;
    }
    v[3*n]=S0;
}

int main(int argc, char** argv)
{
    if (argc<2){ fprintf(stderr,"usage: sqpack mode key=value ...\n"); return 1; }
    std::string mode=argv[1];
    Params A;
    for (int i=2;i<argc;i++){
        std::string a=argv[i]; size_t e=a.find('='); if(e==std::string::npos) continue;
        std::string k=a.substr(0,e), val=a.substr(e+1);
        double d=atof(val.c_str());
        if(k=="n")A.n=(int)d; else if(k=="nstarts")A.nstarts=(long long)d; else if(k=="seed")A.seed=(unsigned long long)d;
        else if(k=="threads")A.threads=(int)d; else if(k=="init")A.init=(int)d; else if(k=="s0fac")A.s0fac=d;
        else if(k=="mu0")A.mu0=d; else if(k=="mu1")A.mu1=d; else if(k=="muf")A.muf=d; else if(k=="it1")A.it1=(int)d;
        else if(k=="muA")A.muA=d; else if(k=="itA")A.itA=(int)d; else if(k=="nA")A.nA=(int)d;
        else if(k=="target"){A.target=d; A.usetarget=true;} else if(k=="shi")A.shi=d; else if(k=="ncomp")A.ncomp=(int)d; else if(k=="itT")A.itT=(int)d;
        else if(k=="known")A.known=d; else if(k=="dump")A.dump=d; else if(k=="out")A.out=val;
        else if(k=="seedfile")A.seedfile=val; else if(k=="idfile")A.idfile=val; else if(k=="sigxy")A.sigxy=d; else if(k=="sigth")A.sigth=d;
        else if(k=="nper")A.nper=(int)d; else if(k=="kflip")A.kflip=(int)d; else if(k=="ils")A.ils=(int)d; else if(k=="ilsmu")A.ilsmu=d;
        else if(k=="dumpall")A.dumpall=(int)d; else if(k=="first")A.first=(long long)d; else if(k=="pb")A.pb=d; else if(k=="polishE")A.polishE=d;
        else if(k=="ilskind")A.ilskind=(int)d; else if(k=="ilssig")A.ilssig=d; else if(k=="ilstol")A.ilstol=d; else if(k=="seedmu")A.seedmu=d;
        else { fprintf(stderr,"unknown key %s\n",k.c_str()); return 1; }
    }
    const int n=A.n, N=3*n+1;
    if (n>MAXN){ fprintf(stderr,"n too large\n"); return 1; }
    std::vector<std::vector<double> > seeds;
    if (mode=="seed"){
        FILE* f=fopen(A.seedfile.c_str(),"r");
        if(!f){ fprintf(stderr,"cannot open seed file\n"); return 1; }
        // format: repeated blocks: "S" then n lines "x y theta"
        while(true){
            std::vector<double> v(N);
            double S; if (fscanf(f,"%lf",&S)!=1) break;
            bool ok=true;
            for(int i=0;i<3*n;i++) if (fscanf(f,"%lf",&v[i])!=1){ ok=false; break; }
            if(!ok) break;
            v[3*n]=S; seeds.push_back(v);
        }
        fclose(f);
        if (seeds.empty()){ fprintf(stderr,"no seeds\n"); return 1; }
        A.nstarts=(long long)seeds.size()*A.nper;
    }
    // optional list of start ids to (re)run: every start is a deterministic function of (seed, id)
    std::vector<long long> idlist;
    if (!A.idfile.empty()){
        FILE* f=fopen(A.idfile.c_str(),"r"); long long q;
        if(!f){ fprintf(stderr,"cannot open id file\n"); return 1; }
        while (fscanf(f,"%lld",&q)==1) idlist.push_back(q);
        fclose(f);
        A.nstarts=(long long)idlist.size();
    }
    std::string fres=A.out+".res", fcfg=A.out+".cfg";
    FILE* fr=fopen(fres.c_str(),"w");
    FILE* fc=fopen(fcfg.c_str(),"w");
    long long hits=0, below=0, done=0, nfeas=0, zeroE=0; double best=1e300;
    double t0=omp_get_wtime();
    omp_set_num_threads(A.threads);
    #pragma omp parallel
    {
        Prob P; P.init(n);
        Work W(N);
        std::vector<double> v(N), vb(N), vbest(N);
        #pragma omp for schedule(dynamic,4)
        for (long long qq=0; qq<A.nstarts; qq++){
            long long it=idlist.empty()?(A.first+qq):idlist[qq];
            std::mt19937_64 rng(A.seed*1000003ULL+ (unsigned long long)it*7919ULL+12345ULL);
            std::uniform_real_distribution<double> U(0,1);
            std::normal_distribution<double> G(0,1);
            int sid=-1;
            if (mode=="seed"){
                sid=(int)(it/A.nper);
                v=seeds[sid];
                bool first=(it%A.nper==0);
                if(!first){
                    for(int i=0;i<n;i++){ v[3*i]+=A.sigxy*G(rng); v[3*i+1]+=A.sigxy*G(rng); v[3*i+2]+=A.sigth*G(rng); }
                    for(int q=0;q<A.kflip;q++){
                        int i=(int)(U(rng)*n); if(i>=n)i=n-1;
                        v[3*i+2]=U(rng)*PI/2;
                        if (U(rng)<0.5){ v[3*i]=0.5+(v[3*n]-1)*U(rng); v[3*i+1]=0.5+(v[3*n]-1)*U(rng); }
                    }
                }
            } else rand_init(n,v.data(),rng,A);
            double E=-1;
            P.clearlam();
            if (A.usetarget){
                E=target_phase(P,v.data(),W,A);
            } else {
                penalty_phase(P,v.data(),W,A,(mode=="seed"&&A.seedmu>0)?A.seedmu:A.mu0);
            }
            double Scur=A.usetarget?E:(v[3*n]+6.0*max_violation(n,v.data()));
            vbest=v; double Sbest=Scur;
            for (int r=0;r<A.ils;r++){
                if (A.usetarget && Sbest<1e-20) break;
                vb=v;
                int kind=A.ilskind;
                if (kind==3) kind=(U(rng)<0.7)?1:0;   // mixture: global shake / scramble of 1-3 squares
                if (kind==0){
                    double Sd=v[3*n];
                    int nk=1+(int)(U(rng)*3);
                    for(int q=0;q<nk;q++){
                        int i=(int)(U(rng)*n); if(i>=n)i=n-1;
                        double u=U(rng);
                        if (u<0.4){ vb[3*i+2]=U(rng)*PI/2; }
                        else if (u<0.8){ vb[3*i]=0.5+(Sd-1)*U(rng); vb[3*i+1]=0.5+(Sd-1)*U(rng); vb[3*i+2]=(U(rng)<0.5)?0.0:U(rng)*PI/2; }
                        else { int j=(int)(U(rng)*n); if(j>=n)j=n-1; std::swap(vb[3*i+2],vb[3*j+2]); }
                    }
                    for(int i=0;i<n;i++){ vb[3*i]+=0.02*G(rng); vb[3*i+1]+=0.02*G(rng); vb[3*i+2]+=0.02*G(rng); }
                } else if (kind==1){
                    for(int i=0;i<n;i++){ vb[3*i]+=A.ilssig*G(rng); vb[3*i+1]+=A.ilssig*G(rng); vb[3*i+2]+=1.5*A.ilssig*G(rng); }
                } else {
                    int i0=(int)(U(rng)*n); if(i0>=n)i0=n-1;
                    double rad=1.2+0.8*U(rng);
                    for(int i=0;i<n;i++){
                        double ddx=vb[3*i]-vb[3*i0], ddy=vb[3*i+1]-vb[3*i0+1];
                        if (ddx*ddx+ddy*ddy<=rad*rad){
                            vb[3*i]+=A.ilssig*2*G(rng); vb[3*i+1]+=A.ilssig*2*G(rng);
                            vb[3*i+2]=(U(rng)<0.4)?0.0:U(rng)*PI/2;
                        } else { vb[3*i]+=0.01*G(rng); vb[3*i+1]+=0.01*G(rng); }
                    }
                }
                double S2; bool acc;
                if (A.usetarget){
                    P.w=0; P.fixS=true; P.mu=1.0; P.frozen=false;
                    lbfgs(P,vb.data(),W,A.itT,1e-14,1e-17,&S2);
                    acc=(S2==S2 && S2<Scur*1.3+1e-30);
                } else {
                    penalty_phase(P,vb.data(),W,A,A.ilsmu);
                    // score = side + 6*max violation: an unconverged penalty solve has a small side but a
                    // large residual overlap and must not be mistaken for an improvement
                    S2=vb[3*n]+6.0*max_violation(n,vb.data());
                    acc=(S2==S2 && S2<Scur+A.ilstol);
                }
                if (acc){ v=vb; Scur=S2; if (S2<Sbest){ vbest=vb; Sbest=S2; } }
                if (A.usetarget ? (Scur>3*Sbest+1e-30) : (Scur>Sbest+3*A.ilstol)){ v=vbest; Scur=Sbest; }
            }
            if (A.ils>0){ v=vbest; Scur=Sbest; }
            if (A.usetarget) E=Sbest;
            bool dopolish=A.usetarget?(E<A.polishE):(Scur<A.pb);
            double viol;
            if (dopolish) viol=alm_polish(P,v.data(),W,A,A.usetarget?0.0:A.mu1);
            else viol=std::max(max_violation(n,v.data()),1e-6);
            double S=v[3*n];
            if (!(S==S) || !(viol==viol)) { S=1e9; viol=1e9; }
            wrap_angles(n,v.data());
            int nt=count_tilt(n,v.data(),1e-4);
            #pragma omp critical
            {
                done++;
                bool feas=(viol<1e-9);
                if (feas){ nfeas++; if (S<best) best=S; }
                if (E>=0 && E<1e-20) zeroE++;
                if (A.known>0 && feas){
                    if (fabs(S-A.known)<1e-6) hits++;
                    if (S<A.known-1e-6) below++;
                }
                fprintf(fr,"%lld %d %.12f %.3e %d %.6e\n",it,sid,S,viol,nt,E);
                if ((feas||A.dumpall) && A.dump>0 && S<A.dump){
                    fprintf(fc,"%lld %.15f %.3e\n",it,S,viol);
                    for(int i=0;i<n;i++) fprintf(fc,"%.17g %.17g %.17g\n",v[3*i],v[3*i+1],v[3*i+2]);
                    fflush(fc);
                }
                if (done%5000==0){ fflush(fr); fprintf(stderr,"done %lld best %.10f hits %lld t=%.0fs\n",done,best,hits,omp_get_wtime()-t0); }
            }
        }
    }
    fclose(fr); fclose(fc);
    double el=omp_get_wtime()-t0;
    printf("mode=%s n=%d starts=%lld feasible=%lld best=%.12f hits=%lld below=%lld zeroE=%lld known=%.10f time=%.1fs rate=%.2f/s\n",
           mode.c_str(),n,A.nstarts,nfeas,best,hits,below,zeroE,A.known,el,A.nstarts/el);
    return 0;
}

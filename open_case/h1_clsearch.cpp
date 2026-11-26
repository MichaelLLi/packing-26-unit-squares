// clsearch.cpp -- class-constrained minimiser of the container side for n unit squares (agent g1).
// Derived from a2_search/sqpack.cpp (agent a2): same pair and wall model, same L-BFGS, same penalty
// continuation and augmented-Lagrangian polish.  Added here: the class constraints of the marks method.
//
// Marks: a base set M0 for the board side L0; for a board of side S the marks are M0 + (S-L0)/2 * (1,1).
// A class is the set of unassigned marks.  Square i is tied to the assigned mark own[i]:
//   (C) own-norm distance of the mark from the centre <= r (r = 1/2: the mark lies in the square)
//   (N) for every unassigned mark m':  N_i(m' - c_i) >= N_i(m_i - c_i)
// For assigned marks (N) follows from (C) of the other square and disjointness, so (C)+(N) over the
// unassigned marks is exactly "the nearest mark of square i is own[i]" for a packing.
// With p = u.(m-c), q = v.(m-c):  (C) is r-+p >= 0, r-+q >= 0;  (N) is A - f >= 0 for f in {p,-p,q,-q},
// where A is the coordinate of m' on the axis (one of +u,-u,+v,-v) that attains N_i(m' - c_i)
// (current argmax in the penalty phase, frozen per outer iteration in the polish).
//
// Build:  g++ -O2 -fopenmp -static-libstdc++ -static-libgcc clsearch.cpp -o clsearch.exe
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
static const int MAXM = 64;

struct Prob {
    int n;
    double sz;     // side of the squares (1 except during inflation)
    double w;      // weight on S
    bool fixS;     // S held fixed
    double mu;
    bool frozen;   // polish mode
    std::vector<int> axis;     // per pair: -1 or 0..3 (0:u_i 1:v_i 2:u_j 3:v_j)
    std::vector<double> sg;    // per pair sign
    std::vector<double> lamP;  // npair*4
    std::vector<double> lamW;  // n*16
    // class data
    int cls;                   // 0: no class constraints, 1: (C) only, 2: (C) and (N)
    int nm; double L0; double mx[MAXM], my[MAXM];
    int own[MAXN]; int nun; int un[8];
    double rC;
    std::vector<double> lamC;  // n*4
    std::vector<int> axN;      // n*nun
    std::vector<double> lamN;  // n*nun*4
    // h1: angle windows.  Square angi[q] must have its angle within angw[q] of angc[q] modulo a quarter turn.
    int nang; int angi[8]; double angc[8], angw[8]; double lamA[16];
    void init(int n_){ n=n_; sz=1; w=1; fixS=false; mu=1; frozen=false; int np=n*(n-1)/2;
        axis.assign(np,-1); sg.assign(np,1.0); lamP.assign(np*4,0.0); lamW.assign(n*16,0.0);
        cls=0; nm=0; nun=0; rC=0.5; nang=0; for(int q=0;q<16;q++) lamA[q]=0; lamC.assign(n*4,0.0); axN.assign(n*8,-1); lamN.assign(n*8*4,0.0); }
    void clearlam(){ std::fill(lamP.begin(),lamP.end(),0.0); std::fill(lamW.begin(),lamW.end(),0.0); std::fill(axis.begin(),axis.end(),-1);
        std::fill(lamC.begin(),lamC.end(),0.0); std::fill(lamN.begin(),lamN.end(),0.0); std::fill(axN.begin(),axN.end(),-1); for(int q=0;q<16;q++) lamA[q]=0; }
};

struct Geo { double c[MAXN], s[MAXN], ox[MAXN][4], oy[MAXN][4]; };
static inline void geo(int n, const double* v, Geo& G, double sz=1.0){
    static const double al[4]={1,1,-1,-1}, be[4]={1,-1,1,-1};
    for(int i=0;i<n;i++){
        double c=cos(v[3*i+2]), s=sin(v[3*i+2]); G.c[i]=c; G.s[i]=s;
        for(int k=0;k<4;k++){ G.ox[i][k]=0.5*sz*(al[k]*c-be[k]*s); G.oy[i][k]=0.5*sz*(al[k]*s+be[k]*c); }
    }
}

static inline double sat_gap(const double* v, const Geo& G, int i, int j, int* which, double* sgo, double* all4, double sz=1.0)
{
    const double dx=v[3*j]-v[3*i], dy=v[3*j+1]-v[3*i+1];
    const double ci=G.c[i], si=G.s[i], cj=G.c[j], sj=G.s[j];
    const double cd=ci*cj+si*sj, sd=sj*ci-cj*si;
    const double h=0.5*sz*(fabs(cd)+fabs(sd))+0.5*sz-0.5;
    double a[4]={ dx*ci+dy*si, -dx*si+dy*ci, dx*cj+dy*sj, -dx*sj+dy*cj };
    int b=0; for(int q=1;q<4;q++) if (fabs(a[q])>fabs(a[b])) b=q;
    if (which) *which=b;
    if (sgo) *sgo=(a[b]>=0)?1.0:-1.0;
    if (all4) for(int q=0;q<4;q++) all4[q]=fabs(a[q])-0.5-h;
    return fabs(a[b])-0.5-h;
}

// packing feasibility: max violation over all pairs and walls (closed-form SAT)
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

// h1: deviation of the angle of square i from the window centre, reduced to (-pi/4, pi/4]
static inline double ang_dev(double th, double c){ double d=fmod(th-c,PI/2); if(d>PI/4) d-=PI/2; if(d<=-PI/4) d+=PI/2; return d; }
static double ang_violation(const Prob& P, const double* v){
    double viol=0; for(int q=0;q<P.nang;q++){ double d=ang_dev(v[3*P.angi[q]+2],P.angc[q]); viol=std::max(viol,fabs(d)-P.angw[q]); } return viol; }
// augmented-Lagrangian terms of the angle windows: g0 = w - d >= 0, g1 = w + d >= 0
static double ang_terms(const Prob& P, const double* v, double* g, double* gv){
    double F=0; const double mu=P.mu;
    for(int q=0;q<P.nang;q++){
        const int i=P.angi[q]; const double d=ang_dev(v[3*i+2],P.angc[q]);
        const double gg[2]={P.angw[q]-d,P.angw[q]+d}; const double sgn[2]={-1.0,1.0};
        for(int k=0;k<2;k++){
            if (gv) gv[2*q+k]=gg[k];
            const double lk=P.frozen?P.lamA[2*q+k]:0.0, t=lk-mu*gg[k];
            if (t>0){ F+=(t*t-lk*lk)/(2*mu); if (g) g[3*i+2]-=t*sgn[k]; } else F-=lk*lk/(2*mu);
        }
    }
    return F;
}
static void ang_clamp(const Prob& P, double* v){
    for(int q=0;q<P.nang;q++){ const int i=P.angi[q]; double d=ang_dev(v[3*i+2],P.angc[q]);
        if (d>P.angw[q]) d=P.angw[q]; if (d<-P.angw[q]) d=-P.angw[q]; v[3*i+2]=P.angc[q]+d; } }

// class feasibility: max violation of (C) and (N) for the intended class
static double cls_violation(const Prob& P, const double* v)
{
    if (!P.cls) return ang_violation(P,v);
    const int n=P.n; const double S=v[3*n], sh=0.5*(S-P.L0);
    double viol=0;
    for(int i=0;i<n;i++){
        double c=cos(v[3*i+2]), s=sin(v[3*i+2]);
        double dx=P.mx[P.own[i]]+sh-v[3*i], dy=P.my[P.own[i]]+sh-v[3*i+1];
        double No=std::max(fabs(c*dx+s*dy),fabs(-s*dx+c*dy));
        viol=std::max(viol,No-P.rC);
        if (P.cls>=2) for(int a=0;a<P.nun;a++){
            double ex=P.mx[P.un[a]]+sh-v[3*i], ey=P.my[P.un[a]]+sh-v[3*i+1];
            double Nu=std::max(fabs(c*ex+s*ey),fabs(-s*ex+c*ey));
            viol=std::max(viol,No-Nu);
        }
    }
    return std::max(viol,ang_violation(P,v));
}

struct ClsInfo { int actual[8]; bool distinct; double excess; double worst; };
// nearest-mark class of a configuration at its own side; canonical under the half turn (mark k <-> nm-1-k)
static void classify(const Prob& P, const double* v, ClsInfo& C)
{
    const int n=P.n, nm=P.nm; const double S=v[3*n], sh=0.5*(S-P.L0);
    bool used[MAXM]; for(int k=0;k<nm;k++) used[k]=false;
    C.distinct=true; C.excess=0; C.worst=0;
    for(int i=0;i<n;i++){
        double c=cos(v[3*i+2]), s=sin(v[3*i+2]);
        double best=1e9; int bi=-1; double Nown=0;
        for(int k=0;k<nm;k++){
            double dx=P.mx[k]+sh-v[3*i], dy=P.my[k]+sh-v[3*i+1];
            double N=std::max(fabs(c*dx+s*dy),fabs(-s*dx+c*dy));
            if (N<best){ best=N; bi=k; }
            if (P.cls && k==P.own[i]) Nown=N;
        }
        if (used[bi]) C.distinct=false; used[bi]=true;
        if (P.cls) C.excess=std::max(C.excess,Nown-best);
        C.worst=std::max(C.worst,best);
    }
    int a[8], b[8], na=0;
    for(int k=0;k<nm;k++) if(!used[k] && na<8) a[na++]=k;
    if (!C.distinct || na!=nm-n){ for(int q=0;q<8;q++) C.actual[q]=-1; return; }
    for(int q=0;q<na;q++) b[q]=nm-1-a[na-1-q];
    bool useb=false;
    for(int q=0;q<na;q++){ if (b[q]<a[q]){ useb=true; break; } if (b[q]>a[q]) break; }
    for(int q=0;q<na;q++) C.actual[q]=useb?b[q]:a[q];
}

static inline double pair_term(const double* v, const Geo& G, int i, int j, int ax, double sg,
                               const double* lam, double mu, double* loc, double* gv, double sz=1.0)
{
    int A=(ax<2)?i:j, B=(ax<2)?j:i;
    const double cA=G.c[A], sA=G.s[A];
    double wx,wy,wpx,wpy;
    if ((ax&1)==0){ wx=cA; wy=sA; wpx=-sA; wpy=cA; } else { wx=-sA; wy=cA; wpx=-cA; wpy=-sA; }
    double sgo=(ax<2)?sg:-sg;
    const double dx=v[3*B]-v[3*A], dy=v[3*B+1]-v[3*A+1];
    const double base=sgo*(dx*wx+dy*wy)-0.5*sz;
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

// class terms of square i.  Adds to F, g (x,y,theta of i) and gS.  If gvC/gvN != NULL the constraint values
// are written (4 for (C), 4 per unassigned mark for (N)); used by the multiplier update.
static inline double class_terms(const Prob& P, const double* v, const Geo& G, int i, double* g, double* gS,
                                 double* gvC, double* gvN)
{
    const double mu=P.mu, S=v[3*P.n], sh=0.5*(S-P.L0);
    const double c=G.c[i], s=G.s[i];
    const double dx=P.mx[P.own[i]]+sh-v[3*i], dy=P.my[P.own[i]]+sh-v[3*i+1];
    const double p=c*dx+s*dy, q=-s*dx+c*dy;
    // derivatives of p and q w.r.t. (x, y, theta, S)
    const double dp[4]={-c,-s,q,0.5*(c+s)}, dq[4]={s,-c,-p,0.5*(c-s)};
    double F=0;
    const double* lc=&P.lamC[4*i];
    // (C): g0=r-p, g1=r+p, g2=r-q, g3=r+q
    const double gC[4]={P.rC-p,P.rC+p,P.rC-q,P.rC+q};
    for(int k=0;k<4;k++){
        if (gvC) gvC[k]=gC[k];
        const double lk=lc[k], t=lk-mu*gC[k];
        if (t>0){
            F+=(t*t-lk*lk)/(2*mu);
            const double* d=(k<2)?dp:dq; const double sgn=(k&1)?1.0:-1.0;   // dg = sgn * d
            g[3*i]-=t*sgn*d[0]; g[3*i+1]-=t*sgn*d[1]; g[3*i+2]-=t*sgn*d[2]; *gS-=t*sgn*d[3];
        } else F-=lk*lk/(2*mu);
    }
    if (P.cls>=2){
        const double No=std::max(fabs(p),fabs(q));
        for(int a=0;a<P.nun;a++){
            const double ex=P.mx[P.un[a]]+sh-v[3*i], ey=P.my[P.un[a]]+sh-v[3*i+1];
            const double pu=c*ex+s*ey, qu=-s*ex+c*ey;
            int ax;
            if (P.frozen){ ax=P.axN[8*i+a]; if (ax<0){ if(gvN) for(int k=0;k<4;k++) gvN[4*a+k]=1.0; continue; } }
            else {
                if (std::max(fabs(pu),fabs(qu))>=No){ continue; }
                ax=(fabs(pu)>=fabs(qu))?((pu>=0)?0:1):((qu>=0)?2:3);
            }
            const double A=(ax==0)?pu:(ax==1)?-pu:(ax==2)?qu:-qu;
            const double sa=(ax&1)?-1.0:1.0;
            // dA w.r.t. (x,y,theta,S)
            double dA[4];
            if (ax<2){ dA[0]=-sa*c; dA[1]=-sa*s; dA[2]=sa*qu; dA[3]=sa*0.5*(c+s); }
            else     { dA[0]=sa*s;  dA[1]=-sa*c; dA[2]=-sa*pu; dA[3]=sa*0.5*(c-s); }
            const double* ln=&P.lamN[4*(8*i+a)];
            for(int k=0;k<4;k++){
                const double fk=(k==0)?p:(k==1)?-p:(k==2)?q:-q;
                const double gk=A-fk;
                if (gvN) gvN[4*a+k]=gk;
                const double lk=P.frozen?ln[k]:0.0, t=lk-mu*gk;
                if (t>0){
                    F+=(t*t-lk*lk)/(2*mu);
                    const double* d=(k<2)?dp:dq; const double sf=(k&1)?-1.0:1.0;  // df = sf*d
                    g[3*i]  -=t*(dA[0]-sf*d[0]); g[3*i+1]-=t*(dA[1]-sf*d[1]);
                    g[3*i+2]-=t*(dA[2]-sf*d[2]); *gS-=t*(dA[3]-sf*d[3]);
                } else F-=lk*lk/(2*mu);
            }
        }
    }
    return F;
}

static double evalF(const Prob& P, const double* v, double* g)
{
    const int n=P.n, N=3*n+1;
    const double S=v[3*n], mu=P.mu;
    for(int i=0;i<N;i++) g[i]=0.0;
    double F=P.w*S, gS=P.w;
    const double sz=P.sz;
    Geo G; geo(n,v,G,sz);
    int k=0;
    double loc[6], best[6]={0,0,0,0,0,0};
    for(int i=0;i<n;i++){
        for(int j=i+1;j<n;j++,k++){
            if (P.frozen){
                int ax=P.axis[k]; if (ax<0) continue;
                F+=pair_term(v,G,i,j,ax,P.sg[k],&P.lamP[4*k],mu,loc,NULL,sz);
                g[3*i]+=loc[0]; g[3*i+1]+=loc[1]; g[3*i+2]+=loc[2];
                g[3*j]+=loc[3]; g[3*j+1]+=loc[4]; g[3*j+2]+=loc[5];
            } else {
                const double dx=v[3*j]-v[3*i], dy=v[3*j+1]-v[3*i+1];
                if (dx*dx+dy*dy>=2.0) continue;
                const double ci=G.c[i], si=G.s[i], cj=G.c[j], sj=G.s[j];
                const double cd=ci*cj+si*sj, sd=sj*ci-cj*si;
                const double h=0.5*sz*(fabs(cd)+fabs(sd))+0.5*sz-0.5;
                const double a[4]={ dx*ci+dy*si, -dx*si+dy*ci, dx*cj+dy*sj, -dx*sj+dy*cj };
                double m=std::max(std::max(fabs(a[0]),fabs(a[1])),std::max(fabs(a[2]),fabs(a[3])));
                if (m-0.5-h>=0) continue;
                double fb=1e300;
                for(int ax=0;ax<4;ax++){
                    double f=pair_term(v,G,i,j,ax,(a[ax]>=0)?1.0:-1.0,NULL,mu,loc,NULL,sz);
                    if (f<fb){ fb=f; for(int q=0;q<6;q++) best[q]=loc[q]; }
                }
                F+=fb;
                g[3*i]+=best[0]; g[3*i+1]+=best[1]; g[3*i+2]+=best[2];
                g[3*j]+=best[3]; g[3*j+1]+=best[4]; g[3*j+2]+=best[5];
            }
        }
    }
    for(int i=0;i<n;i++){
        const double x=v[3*i], y=v[3*i+1];
        const double* lw=&P.lamW[16*i];
        for(int c=0;c<4;c++){
            const double ox=G.ox[i][c], oy=G.oy[i][c];
            const double X=x+ox, Y=y+oy;
            double t;
            double l0=lw[4*c], l1=lw[4*c+1], l2=lw[4*c+2], l3=lw[4*c+3];
            t=l0-mu*X;       if(t>0){ F+=(t*t-l0*l0)/(2*mu); g[3*i]-=t;   g[3*i+2]+=t*oy; } else F-=l0*l0/(2*mu);
            t=l1-mu*(S-X);   if(t>0){ F+=(t*t-l1*l1)/(2*mu); g[3*i]+=t;   g[3*i+2]-=t*oy; gS-=t; } else F-=l1*l1/(2*mu);
            t=l2-mu*Y;       if(t>0){ F+=(t*t-l2*l2)/(2*mu); g[3*i+1]-=t; g[3*i+2]-=t*ox; } else F-=l2*l2/(2*mu);
            t=l3-mu*(S-Y);   if(t>0){ F+=(t*t-l3*l3)/(2*mu); g[3*i+1]+=t; g[3*i+2]+=t*ox; gS-=t; } else F-=l3*l3/(2*mu);
        }
    }
    if (P.cls) for(int i=0;i<n;i++) F+=class_terms(P,v,G,i,g,&gS,NULL,NULL);
    if (P.nang) F+=ang_terms(P,v,g,NULL);
    g[3*n]=P.fixS?0.0:gS;
    return F;
}

struct Work {
    int N, m;
    std::vector<double> Sm, Ym, rho, al, g, d, xt, gt;
    Work(int N_, int m_=12):N(N_),m(m_),Sm(N_*m_),Ym(N_*m_),rho(m_),al(m_),g(N_),d(N_),xt(N_),gt(N_){}
};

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
    int n=26;
    int nstarts=8;
    unsigned long long seed=1;
    int threads=1;
    double s0=5.75;        // initial side
    double jit=0.10;       // initial jitter of the centres
    double mu0=10, mu1=1e4, muf=3.0;
    int it1=300;
    double muA=3e3;
    int itA=1500, nA=60;
    double dump=0;         // write configurations with polished side below this
    std::string out="run", marks, classes;
    int ils=0; double ilsmu=30, ilssig=0.10, ilstol=2e-3; int ilskind=3;
    double pb=5.632;       // polish every start with penalty score below this
    int npol=1;            // and the npol best starts of each class
    int cls=2;             // 0 none, 1 (C), 2 (C)+(N)
    int stride=1, offset=0;
    int kinds=8;           // number of initialisation kinds cycled
    int kind0=0;           // first kind
    int kindrot=0;         // 1: rotate the kinds by the class id (for runs with few starts per class)
    int dumpbest=1;        // write the best polished configuration of each class
    int reslevel=1;        // 1: one line per start; 0: polished starts only
    double rC=0.5;
    double polmax=1e300;   // a start selected for the polish with score above this is recorded unpolished (pol=2, side = score)
    double ptol=1e-10;     // polish stops when violation and change of the side are below this
    int nper=1; double seedmu=100, seedjit=0.05;   // seed mode: copies per seed, start mu, jitter of the copies
    int inf=0;             // inflation steps (0: off): squares grow from side sz0 to 1 at fixed board side s0
    double sz0=0.76, muI=100; int itI=150;
};

static void wrap_angles(int n, double* v){
    for(int i=0;i<n;i++){ double t=fmod(v[3*i+2],PI/2); if(t<0)t+=PI/2; v[3*i+2]=t; }
}

static void freeze_axes(Prob& P, const double* v)
{
    const int n=P.n; Geo G; geo(n,v,G);
    int k=0; double all4[4];
    for(int i=0;i<n;i++) for(int j=i+1;j<n;j++,k++){
        int b; double sg;
        double gmax=sat_gap(v,G,i,j,&b,&sg,all4);
        int old=P.axis[k];
        if (old>=0 && all4[old]>=gmax-1e-10){
            const double dx=v[3*j]-v[3*i], dy=v[3*j+1]-v[3*i+1];
            int A=(old<2)?i:j; double wx,wy; if((old&1)==0){wx=G.c[A];wy=G.s[A];} else {wx=-G.s[A];wy=G.c[A];}
            double a=dx*wx+dy*wy; double sgn_new=(a>=0)?1.0:-1.0;
            if (sgn_new!=P.sg[k]){ P.sg[k]=sgn_new; for(int q=0;q<4;q++)P.lamP[4*k+q]=0; }
            continue;
        }
        P.axis[k]=b; P.sg[k]=sg; for(int q=0;q<4;q++)P.lamP[4*k+q]=0;
    }
    if (P.cls>=2){
        const double S=v[3*n], sh=0.5*(S-P.L0);
        for(int i=0;i<n;i++) for(int a=0;a<P.nun;a++){
            const double ex=P.mx[P.un[a]]+sh-v[3*i], ey=P.my[P.un[a]]+sh-v[3*i+1];
            const double pu=G.c[i]*ex+G.s[i]*ey, qu=-G.s[i]*ex+G.c[i]*ey;
            const double val[4]={pu,-pu,qu,-qu};
            int b=0; for(int q=1;q<4;q++) if (val[q]>val[b]) b=q;
            int old=P.axN[8*i+a];
            if (old>=0 && val[old]>=val[b]-1e-10) continue;
            P.axN[8*i+a]=b; for(int q=0;q<4;q++) P.lamN[4*(8*i+a)+q]=0;
        }
    }
}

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
    if (P.cls){
        std::vector<double> gdum(3*n+1); double gS=0, gvC[4], gvN[32];
        for(int i=0;i<n;i++){
            class_terms(P,v,G,i,gdum.data(),&gS,gvC,gvN);
            for(int q=0;q<4;q++) P.lamC[4*i+q]=std::max(0.0,P.lamC[4*i+q]-mu*gvC[q]);
            if (P.cls>=2) for(int a=0;a<P.nun;a++){ if (P.axN[8*i+a]<0) continue;
                for(int q=0;q<4;q++){ double* l=&P.lamN[4*(8*i+a)+q]; *l=std::max(0.0,*l-mu*gvN[4*a+q]); } }
        }
    }
    if (P.nang){ double gv[16]; ang_terms(P,v,NULL,gv); for(int q=0;q<2*P.nang;q++) P.lamA[q]=std::max(0.0,P.lamA[q]-mu*gv[q]); }
}

// polish with augmented Lagrangian, free S.  returns max packing violation; *vc = class violation.
static double alm_polish(Prob& P, double* v, Work& W, const Params& A, double muprev, double* vc)
{
    const int n=P.n;
    P.w=1; P.fixS=false; P.frozen=true;
    P.clearlam();
    if (muprev>0){ freeze_axes(P,v); P.mu=muprev; update_lam(P,v); }
    P.mu=A.muA;
    double Sprev=1e300, viol=1e300, violprev=1e300;
    // nA outer iterations; up to 4*nA when the residual is small but still above 1e-9
    for (int k=0;k<A.nA || (k<4*A.nA && viol<1e-5 && viol>=1e-9);k++){
        freeze_axes(P,v);
        lbfgs(P,v,W,A.itA,1e-12,1e-16,NULL);
        update_lam(P,v);
        viol=std::max(max_violation(n,v),cls_violation(P,v));
        double S=v[3*n];
        if (!(viol<1e10)) { viol=1e300; break; }
        if (viol<A.ptol && fabs(S-Sprev)<A.ptol) break;
        if (k>=3 && viol>0.5*violprev && P.mu<3e5) P.mu*=3;
        Sprev=S; violprev=viol;
    }
    P.frozen=false;
    if (vc) *vc=cls_violation(P,v);
    return (viol<1e299)?max_violation(n,v):viol;
}

static void penalty_phase(Prob& P, double* v, Work& W, const Params& A, double mustart)
{
    P.w=1; P.fixS=false; P.frozen=false;
    for (double mu=mustart; mu<=A.mu1*1.0001; mu*=A.muf){
        P.mu=mu;
        lbfgs(P,v,W,A.it1,1e-9,1e-13,NULL);
    }
}

static int count_tilt(int n, const double* v, double tol){
    int c=0; for(int i=0;i<n;i++){ double t=fmod(v[3*i+2],PI/2); if(t<0)t+=PI/2; if (t>tol && t<PI/2-tol) c++; } return c;
}

// initial configuration of a class: every square at its mark with jitter; the angles follow one of 8 patterns
static void class_init(const Prob& P, double* v, std::mt19937_64& rng, const Params& A, int kind)
{
    std::uniform_real_distribution<double> U(0,1);
    std::normal_distribution<double> G(0,1);
    const int n=P.n; const double S0=A.s0, sh=0.5*(S0-P.L0);
    double alpha=(U(rng)<0.5)?PI/4:(20.0+50.0*U(rng))*PI/180.0;
    double q=U(rng);
    double cx=0.8+(S0-1.6)*U(rng), cy=0.8+(S0-1.6)*U(rng), R=0.8+1.4*U(rng);
    double phi=(U(rng)<0.5)?((U(rng)<0.5)?PI/4:-PI/4):U(rng)*PI, off=(U(rng)-0.5)*3.0, hw=0.5+0.9*U(rng);
    double Rh=0.8+0.8*U(rng);
    for(int i=0;i<n;i++){
        double mxi=P.mx[P.own[i]]+sh, myi=P.my[P.own[i]]+sh;
        v[3*i]=mxi+A.jit*G(rng); v[3*i+1]=myi+A.jit*G(rng);
        double th=0;
        switch(kind){
            case 0: th=0.03*G(rng); break;
            case 1: th=PI/4+0.05*G(rng); break;
            case 2: th=U(rng)*PI/2; break;
            case 3: th=(U(rng)<q)?0.03*G(rng):U(rng)*PI/2; break;
            case 4: { double d=hypot(mxi-cx,myi-cy); th=(d<R)?alpha+0.05*G(rng):0.03*G(rng); } break;
            case 5: { double d=(mxi-0.5*S0)*cos(phi)+(myi-0.5*S0)*sin(phi)-off; th=(fabs(d)<hw)?alpha+0.05*G(rng):0.03*G(rng); } break;
            case 6: { double d=1e9; for(int a=0;a<P.nun;a++) d=std::min(d,hypot(mxi-(P.mx[P.un[a]]+sh),myi-(P.my[P.un[a]]+sh)));
                      th=(d<Rh)?alpha+0.05*G(rng):0.03*G(rng); } break;
            default: th=(U(rng)<q)?0.03*G(rng):PI/4+0.05*G(rng); break;
        }
        v[3*i+2]=th;
    }
    for(int q=0;q<P.nang;q++) v[3*P.angi[q]+2]=P.angc[q]+P.angw[q]*(2*U(rng)-1);
    v[3*n]=S0;
}

// one perturbation of a chain (class mode)
static void perturb(const Prob& P, const double* v, double* vb, std::mt19937_64& rng, const Params& A)
{
    std::uniform_real_distribution<double> U(0,1);
    std::normal_distribution<double> G(0,1);
    const int n=P.n; const double S=v[3*n], sh=0.5*(S-P.L0);
    for(int i=0;i<3*n+1;i++) vb[i]=v[i];
    int kind=A.ilskind;
    if (kind==3){ double u=U(rng); kind=(u<0.4)?1:(u<0.7)?0:2; }
    if (kind==0){            // re-draw one to three squares
        int nk=1+(int)(U(rng)*3);
        for(int q=0;q<nk;q++){
            int i=(int)(U(rng)*n); if(i>=n)i=n-1;
            double u=U(rng);
            if (u<0.5){ vb[3*i+2]=(U(rng)<0.3)?((U(rng)<0.5)?0.0:PI/4):U(rng)*PI/2; }
            else if (u<0.8){ vb[3*i]=P.mx[P.own[i]]+sh+0.15*G(rng); vb[3*i+1]=P.my[P.own[i]]+sh+0.15*G(rng); vb[3*i+2]=(U(rng)<0.5)?0.0:U(rng)*PI/2; }
            else { int j=(int)(U(rng)*n); if(j>=n)j=n-1; std::swap(vb[3*i+2],vb[3*j+2]); }
        }
        for(int i=0;i<n;i++){ vb[3*i]+=0.02*G(rng); vb[3*i+1]+=0.02*G(rng); vb[3*i+2]+=0.02*G(rng); }
    } else if (kind==1){     // shake all
        for(int i=0;i<n;i++){ vb[3*i]+=A.ilssig*G(rng); vb[3*i+1]+=A.ilssig*G(rng); vb[3*i+2]+=1.5*A.ilssig*G(rng); }
    } else {                 // give a cluster one common angle
        int i0=(int)(U(rng)*n); if(i0>=n)i0=n-1;
        double rad=0.7+1.3*U(rng);
        double u=U(rng); double al=(u<0.35)?0.0:(u<0.7)?PI/4:U(rng)*PI/2;
        for(int i=0;i<n;i++){
            double ddx=vb[3*i]-v[3*i0], ddy=vb[3*i+1]-v[3*i0+1];
            if (ddx*ddx+ddy*ddy<=rad*rad){ vb[3*i+2]=al+0.03*G(rng); vb[3*i]+=0.05*G(rng); vb[3*i+1]+=0.05*G(rng); }
            else { vb[3*i]+=0.01*G(rng); vb[3*i+1]+=0.01*G(rng); }
        }
    }
    ang_clamp(P,vb);
}

struct ClassRec { long long id; int un[8]; int ns; std::vector<std::vector<double> > seeds; std::vector<int> tags; double pb; };

// minimum-cost assignment (Hungarian algorithm with potentials); a is (n+1)x(n+1), 1-indexed; p[j] = row of column j
static void hungarian(int n, const std::vector<double>& a, std::vector<int>& p)
{
    std::vector<double> u(n+1,0.0), v(n+1,0.0); p.assign(n+1,0); std::vector<int> way(n+1,0);
    for (int i=1;i<=n;i++){
        p[0]=i; int j0=0; std::vector<double> minv(n+1,1e300); std::vector<char> used(n+1,0);
        do {
            used[j0]=1; int i0=p[j0], j1=0; double delta=1e300;
            for (int j=1;j<=n;j++) if(!used[j]){
                double cur=a[i0*(n+1)+j]-u[i0]-v[j];
                if (cur<minv[j]){ minv[j]=cur; way[j]=j0; }
                if (minv[j]<delta){ delta=minv[j]; j1=j; }
            }
            for (int j=0;j<=n;j++){ if(used[j]){ u[p[j]]+=delta; v[j]-=delta; } else minv[j]-=delta; }
            j0=j1;
        } while (p[j0]!=0);
        do { int j1=way[j0]; p[j0]=p[j1]; j0=j1; } while (j0);
    }
}

// reorder the squares of a seed so that square k is matched to the k-th assigned mark of the class in P
static void relabel(const Prob& P, std::vector<double>& v)
{
    const int n=P.n; const double S=v[3*n], sh=0.5*(S-P.L0);
    std::vector<double> a((n+1)*(n+1),0.0);
    for(int i=0;i<n;i++){
        double c=cos(v[3*i+2]), s=sin(v[3*i+2]);
        for(int j=0;j<n;j++){
            double dx=P.mx[P.own[j]]+sh-v[3*i], dy=P.my[P.own[j]]+sh-v[3*i+1];
            a[(i+1)*(n+1)+j+1]=std::max(fabs(c*dx+s*dy),fabs(-s*dx+c*dy));
        }
    }
    std::vector<int> p; hungarian(n,a,p);
    std::vector<double> w(v);
    for(int j=0;j<n;j++){ int i=p[j+1]-1; w[3*j]=v[3*i]; w[3*j+1]=v[3*i+1]; w[3*j+2]=v[3*i+2]; }
    v=w;
}

int main(int argc, char** argv)
{
    if (argc<2){ fprintf(stderr,"usage: clsearch run|grad|polish key=value ...\n"); return 1; }
    std::string mode=argv[1];
    Params A; std::string cfgin, angopt;
    for (int i=2;i<argc;i++){
        std::string a=argv[i]; size_t e=a.find('='); if(e==std::string::npos) continue;
        std::string k=a.substr(0,e), val=a.substr(e+1);
        double d=atof(val.c_str());
        if(k=="n")A.n=(int)d; else if(k=="nstarts")A.nstarts=(int)d; else if(k=="seed")A.seed=(unsigned long long)d;
        else if(k=="threads")A.threads=(int)d; else if(k=="s0")A.s0=d; else if(k=="jit")A.jit=d;
        else if(k=="mu0")A.mu0=d; else if(k=="mu1")A.mu1=d; else if(k=="muf")A.muf=d; else if(k=="it1")A.it1=(int)d;
        else if(k=="muA")A.muA=d; else if(k=="itA")A.itA=(int)d; else if(k=="nA")A.nA=(int)d;
        else if(k=="dump")A.dump=d; else if(k=="out")A.out=val; else if(k=="marks")A.marks=val; else if(k=="classes")A.classes=val;
        else if(k=="ils")A.ils=(int)d; else if(k=="ilsmu")A.ilsmu=d; else if(k=="ilssig")A.ilssig=d; else if(k=="ilstol")A.ilstol=d;
        else if(k=="ilskind")A.ilskind=(int)d; else if(k=="pb")A.pb=d; else if(k=="npol")A.npol=(int)d; else if(k=="cls")A.cls=(int)d;
        else if(k=="stride")A.stride=(int)d; else if(k=="offset")A.offset=(int)d; else if(k=="kinds")A.kinds=(int)d; else if(k=="kind0")A.kind0=(int)d; else if(k=="kindrot")A.kindrot=(int)d;
        else if(k=="dumpbest")A.dumpbest=(int)d; else if(k=="reslevel")A.reslevel=(int)d; else if(k=="rC")A.rC=d; else if(k=="cfgin")cfgin=val;
        else if(k=="ptol")A.ptol=d; else if(k=="polmax")A.polmax=d; else if(k=="nper")A.nper=(int)d; else if(k=="seedmu")A.seedmu=d; else if(k=="seedjit")A.seedjit=d;
        else if(k=="ang")angopt=val;
        else if(k=="inf")A.inf=(int)d; else if(k=="sz0")A.sz0=d; else if(k=="muI")A.muI=d; else if(k=="itI")A.itI=(int)d;
        else { fprintf(stderr,"unknown key %s\n",k.c_str()); return 1; }
    }
    const int n=A.n, N=3*n+1;
    // marks file: "nm L0" then nm lines "x y"
    Prob P0; P0.init(n); P0.rC=A.rC;
    {
        FILE* f=fopen(A.marks.c_str(),"r"); if(!f){ fprintf(stderr,"cannot open marks\n"); return 1; }
        if (fscanf(f,"%d %lf",&P0.nm,&P0.L0)!=2){ fprintf(stderr,"bad marks\n"); return 1; }
        for(int k=0;k<P0.nm;k++) if (fscanf(f,"%lf %lf",&P0.mx[k],&P0.my[k])!=2){ fprintf(stderr,"bad marks\n"); return 1; }
        fclose(f);
    }
    P0.nun=P0.nm-n; P0.cls=A.cls;
    { const char* p=angopt.c_str(); while(*p && P0.nang<8){ int i; double c,w; int adv=0; if (sscanf(p,"%d:%lf:%lf%n",&i,&c,&w,&adv)!=3) break;
        P0.angi[P0.nang]=i; P0.angc[P0.nang]=c; P0.angw[P0.nang]=w; P0.nang++; p+=adv; if(*p==',') p++; }
      for(int q=0;q<P0.nang;q++) fprintf(stderr,"angle window: square %d centre %.9f half-width %.9f%c",P0.angi[q],P0.angc[q],P0.angw[q],10); }
    // classes file: lines "id u1..u_nun [nstarts]"
    std::vector<ClassRec> CL;
    const bool seedmode=(mode=="seed");
    if (seedmode){
        // seed file: blocks "cid tag S viol u1..u_nun" + n lines "x y theta"; consecutive blocks of one class form one record
        FILE* f=fopen(cfgin.c_str(),"r"); if(!f){ fprintf(stderr,"cannot open cfgin\n"); return 1; }
        long long cid; int tag; double S, vi; int un[8]; long long nrec=0;
        while (fscanf(f,"%lld %d %lf %lf",&cid,&tag,&S,&vi)==4){
            bool ok=true;
            for(int q=0;q<P0.nun;q++) if (fscanf(f,"%d",&un[q])!=1) ok=false;
            std::vector<double> v(N);
            for(int i=0;i<3*n;i++) if (fscanf(f,"%lf",&v[i])!=1) ok=false;
            if(!ok) break;
            v[3*n]=S;
            bool same=!CL.empty() && CL.back().id==cid;
            if (same) for(int q=0;q<P0.nun;q++) if (CL.back().un[q]!=un[q]) same=false;
            if (!same){
                // stride/offset apply to records
                ClassRec c; c.id=cid; for(int q=0;q<P0.nun;q++) c.un[q]=un[q]; c.ns=0; c.pb=vi;
                CL.push_back(c); nrec++;
            }
            CL.back().seeds.push_back(v); CL.back().tags.push_back(tag); if (vi>CL.back().pb) CL.back().pb=vi; CL.back().ns=(int)CL.back().seeds.size()*A.nper;
        }
        fclose(f);
        if (A.stride>1){ std::vector<ClassRec> C2; for(size_t q=0;q<CL.size();q++) if ((int)(q%A.stride)==A.offset) C2.push_back(CL[q]); CL.swap(C2); }
    } else
    {
        FILE* f=fopen(A.classes.c_str(),"r"); if(!f){ fprintf(stderr,"cannot open classes\n"); return 1; }
        char line[512]; long long ln=0;
        while (fgets(line,sizeof line,f)){
            ClassRec c; c.ns=A.nstarts; int pos=0, adv=0;
            if (sscanf(line,"%lld%n",&c.id,&adv)!=1) continue; pos+=adv;
            bool ok=true;
            for(int q=0;q<P0.nun;q++){ if (sscanf(line+pos,"%d%n",&c.un[q],&adv)!=1){ ok=false; break; } pos+=adv; }
            if(!ok) continue;
            int ns; if (sscanf(line+pos,"%d",&ns)==1) c.ns=ns;
            if ((ln++ % A.stride)==A.offset) CL.push_back(c);
        }
        fclose(f);
    }
    if (mode=="grad"){
        // finite-difference test of the gradient, penalty and frozen modes
        Prob P=P0; std::mt19937_64 rng(A.seed); Work W(N);
        ClassRec c=CL[0]; for(int q=0;q<P.nun;q++) P.un[q]=c.un[q];
        { int i=0; for(int k=0;k<P.nm;k++){ bool u=false; for(int q=0;q<P.nun;q++) if(P.un[q]==k) u=true; if(!u) P.own[i++]=k; } }
        std::vector<double> v(N), g(N), g2(N);
        for(int rep=0;rep<4;rep++){
            class_init(P,v.data(),rng,A,2);
            std::normal_distribution<double> G(0,1);
            for(int i=0;i<n;i++){ v[3*i]+=0.3*G(rng); v[3*i+1]+=0.3*G(rng); }
            P.mu=10; P.frozen=(rep>=2);
            if (P.frozen){ freeze_axes(P,v.data()); for(size_t q=0;q<P.lamN.size();q++) P.lamN[q]=0.3; for(size_t q=0;q<P.lamC.size();q++) P.lamC[q]=0.2;
                           for(size_t q=0;q<P.lamP.size();q++) P.lamP[q]=0.1; for(size_t q=0;q<P.lamW.size();q++) P.lamW[q]=0.1; }
            evalF(P,v.data(),g.data());
            double maxerr=0, maxg=0;
            for(int i=0;i<N;i++){
                double h=1e-6, x0=v[i]; v[i]=x0+h; double fp=evalF(P,v.data(),g2.data()); v[i]=x0-h; double fm=evalF(P,v.data(),g2.data()); v[i]=x0;
                double fd=(fp-fm)/(2*h); maxerr=std::max(maxerr,fabs(fd-g[i])); maxg=std::max(maxg,fabs(g[i]));
            }
            printf("grad test rep %d frozen %d: max |g| %.4f max error %.3e\n",rep,(int)P.frozen,maxg,maxerr);
            P.clearlam(); P.frozen=false;
        }
        return 0;
    }
    std::string fres=A.out+".res", fcfg=A.out+".cfg";
    FILE* fr=fopen(fres.c_str(),"w");
    FILE* fc=fopen(fcfg.c_str(),"w");
    if (mode=="polish"){
        // re-polish configurations of a .cfg file ("cid start S viol" header + n lines) under their intended class
        FILE* f=fopen(cfgin.c_str(),"r"); if(!f){ fprintf(stderr,"cannot open cfgin\n"); return 1; }
        Prob P=P0; Work W(N); std::vector<double> v(N);
        long long cid; int st; double S, vi; int un[8];
        while (fscanf(f,"%lld %d %lf %lf",&cid,&st,&S,&vi)==4){
            for(int q=0;q<P.nun;q++) if (fscanf(f,"%d",&un[q])!=1) return 1;
            for(int i=0;i<3*n;i++) if (fscanf(f,"%lf",&v[i])!=1) return 1;
            v[3*n]=S;
            for(int q=0;q<P.nun;q++) P.un[q]=un[q];
            { int i=0; for(int k=0;k<P.nm;k++){ bool u=false; for(int q=0;q<P.nun;q++) if(P.un[q]==k) u=true; if(!u) P.own[i++]=k; } }
            // squares in the file are in the order of their marks
            double vc=0; double viol=alm_polish(P,v.data(),W,A,0.0,&vc);
            wrap_angles(n,v.data());
            ClsInfo C; classify(P,v.data(),C);
            fprintf(fr,"%lld %d -1 %.12f 1 %.15f %.3e %.3e %d %d %d %d %.3e %d\n",cid,st,S,v[3*n],viol,vc,C.actual[0],C.actual[1],C.actual[2],C.actual[3],C.excess,count_tilt(n,v.data(),1e-4));
            fprintf(fc,"%lld %d %.15f %.3e",cid,st,v[3*n],viol); for(int q=0;q<P.nun;q++) fprintf(fc," %d",P.un[q]); fprintf(fc,"\n");
            for(int i=0;i<n;i++) fprintf(fc,"%.17g %.17g %.17g\n",v[3*i],v[3*i+1],v[3*i+2]);
        }
        fclose(f); fclose(fr); fclose(fc);
        return 0;
    }
    long long done=0, npolished=0; double best=1e300;
    double t0=omp_get_wtime();
    omp_set_num_threads(A.threads);
    #pragma omp parallel
    {
        Prob P=P0;
        Work W(N);
        std::vector<double> v(N), vb(N), vbest(N);
        #pragma omp for schedule(dynamic,1)
        for (long long ci=0; ci<(long long)CL.size(); ci++){
            const ClassRec& c=CL[ci];
            for(int q=0;q<P.nun;q++) P.un[q]=c.un[q];
            { int i=0; for(int k=0;k<P.nm;k++){ bool u=false; for(int q=0;q<P.nun;q++) if(P.un[q]==k) u=true; if(!u) P.own[i++]=k; } }
            const int K=c.ns;
            std::vector<std::vector<double> > cand(K, std::vector<double>(N));
            std::vector<double> score(K); std::vector<int> kindv(K), ord(K);
            for (int k=0;k<K;k++){
                std::mt19937_64 rng(A.seed*1000003ULL+(unsigned long long)c.id*7919ULL+(unsigned long long)k*104729ULL+12345ULL);
                std::uniform_real_distribution<double> U(0,1);
                int kind=A.kind0+(int)((k+(A.kindrot?c.id:0))%A.kinds); kindv[k]=kind;
                P.clearlam();
                if (seedmode){
                    int si=k/A.nper; kindv[k]=100000+c.tags[si];
                    v=c.seeds[si]; relabel(P,v);
                    if (k%A.nper){ std::normal_distribution<double> G(0,1);
                        for(int i=0;i<n;i++){ v[3*i]+=A.seedjit*G(rng); v[3*i+1]+=A.seedjit*G(rng); v[3*i+2]+=1.5*A.seedjit*G(rng); } }
                    ang_clamp(P,v.data());
                    penalty_phase(P,v.data(),W,A,A.seedmu);
                } else {
                class_init(P,v.data(),rng,A,kind);
                if (A.inf>0){
                    P.w=0; P.fixS=true; P.frozen=false; P.mu=A.muI;
                    for(int s=0;s<=A.inf;s++){ P.sz=A.sz0+(1.0-A.sz0)*s/A.inf; lbfgs(P,v.data(),W,A.itI,1e-9,1e-13,NULL); }
                    P.sz=1.0;
                }
                penalty_phase(P,v.data(),W,A,A.mu0);
                }
                double Scur=v[3*n]+6.0*std::max(max_violation(n,v.data()),cls_violation(P,v.data()));
                vbest=v; double Sbest=Scur;
                for (int r=0;r<A.ils;r++){
                    perturb(P,v.data(),vb.data(),rng,A);
                    penalty_phase(P,vb.data(),W,A,A.ilsmu);
                    double S2=vb[3*n]+6.0*std::max(max_violation(n,vb.data()),cls_violation(P,vb.data()));
                    bool acc=(S2==S2 && S2<Scur+A.ilstol);
                    if (acc){ v=vb; Scur=S2; if (S2<Sbest){ vbest=vb; Sbest=S2; } }
                    if (Scur>Sbest+3*A.ilstol){ v=vbest; Scur=Sbest; }
                }
                if (!(Sbest==Sbest)) Sbest=1e9;
                cand[k]=vbest; score[k]=Sbest; ord[k]=k;
            }
            std::sort(ord.begin(),ord.end(),[&](int a,int b){ return score[a]<score[b]; });
            // polish
            std::vector<double> Sp(K,-1), vp(K,-1), vcp(K,-1), ex(K,-1); std::vector<int> pol(K,0), nt(K,0);
            std::vector<ClsInfo> CI(K);
            double cbest=1e300; int kb=-1;
            for (int r=0;r<K;r++){
                int k=ord[r];
                // seed mode: the 4th header field of a block is the polish bound of its class
                if (seedmode){ if (!(r<A.npol && score[k]<c.pb)) continue; }
                else if (!(score[k]<A.pb || r<A.npol)) continue;
                v=cand[k]; P.clearlam();
                if (score[k]>=A.polmax){
                    // far above the sides of interest: keep the penalty result, side reported as the score
                    pol[k]=2; Sp[k]=score[k]; vp[k]=max_violation(n,v.data()); vcp[k]=cls_violation(P,v.data()); nt[k]=count_tilt(n,v.data(),1e-4);
                    classify(P,v.data(),CI[k]); ex[k]=CI[k].excess; if (kb<0) kb=k;
                    continue;
                }
                double vc=0; double viol=alm_polish(P,v.data(),W,A,A.mu1,&vc);
                double S=v[3*n]; if (!(S==S)||!(viol==viol)){ S=1e9; viol=1e9; }
                wrap_angles(n,v.data());
                cand[k]=v; pol[k]=1; Sp[k]=S; vp[k]=viol; vcp[k]=vc; nt[k]=count_tilt(n,v.data(),1e-4);
                classify(P,v.data(),CI[k]); ex[k]=CI[k].excess;
                if (viol<1e-9 && vc<1e-9 && S<cbest){ cbest=S; kb=k; }
            }
            #pragma omp critical
            {
                done++;
                if (cbest<best) best=cbest;
                for (int k=0;k<K;k++){
                    if (pol[k]) npolished++;
                    if (!pol[k] && !A.reslevel) continue;
                    if (pol[k]) fprintf(fr,"%lld %d %d %.9f %d %.15f %.3e %.3e %d %d %d %d %.3e %d\n",c.id,k,kindv[k],score[k],pol[k],Sp[k],vp[k],vcp[k],
                                        CI[k].actual[0],CI[k].actual[1],CI[k].actual[2],CI[k].actual[3],ex[k],nt[k]);
                    else fprintf(fr,"%lld %d %d %.9f 0\n",c.id,k,kindv[k],score[k]);
                    if (pol[k] && ((A.dump>0 && Sp[k]<A.dump) || (A.dumpbest && k==kb))){
                        fprintf(fc,"%lld %d %.15f %.3e",c.id,k,Sp[k],vp[k]); for(int q=0;q<P.nun;q++) fprintf(fc," %d",P.un[q]); fprintf(fc,"\n");
                        for(int i=0;i<n;i++) fprintf(fc,"%.17g %.17g %.17g\n",cand[k][3*i],cand[k][3*i+1],cand[k][3*i+2]);
                    }
                }
                if (done%50==0){ fflush(fr); fflush(fc); fprintf(stderr,"classes %lld best %.10f polished %lld t=%.0fs\n",done,best,npolished,omp_get_wtime()-t0); }
            }
        }
    }
    fclose(fr); fclose(fc);
    double el=omp_get_wtime()-t0;
    printf("classes=%lld best=%.12f polished=%lld time=%.1fs\n",(long long)CL.size(),best,npolished,el);
    return 0;
}

// Independent implementation of docs/SPEC.md (sections 1-4 and 9).
// Standard input: one uncompressed certificate. Optional argument: board context
// with a line for L, rho, number of marks, one x y line per mark, then unused IDs.
#include <gmpxx.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <climits>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using Q=mpq_class;
using Z=mpz_class;
void need(bool ok,const string& why){if(!ok) throw runtime_error(why);}
Z integer(const string&s){
    size_t n=!s.empty()&&s[0]=='-'?1:0;
    need(n<s.size()&&s.find_first_not_of("0123456789",n)==string::npos,"integer");
    return Z(s,10);
}
Q fraction(string s){
    auto k=s.find('/');
    Z n=integer(s.substr(0,k)), d=k==string::npos?Z(1):integer(s.substr(k+1));
    need(d>0,"denominator"); Q q(n,d); q.canonicalize(); return q;
}
int indexOf(const string&s){Z z=integer(s);need(z.fits_sint_p(),"index range");return z.get_si();}
using Words=vector<string>;
Words words(const string&s){istringstream in(s);Words w;string t;while(in>>t)w.push_back(t);return w;}
long step=0;
Words line(){string s;while(getline(cin,s)){auto w=words(s);if(!w.empty())return w;}throw runtime_error("unexpected end");}
Words field(string key,int n=-1){auto w=line();need(w[0]==key&&(n<0||int(w.size())==n+1),"expected "+key);return w;}
struct P{Q x,y;};
using Poly=vector<P>;
P operator+(P a,P b){return {a.x+b.x,a.y+b.y};}
P operator-(P a,P b){return {a.x-b.x,a.y-b.y};}
P operator*(const Q&q,P a){return {q*a.x,q*a.y};}
bool operator==(const P&a,const P&b){return a.x==b.x&&a.y==b.y;}
Q dot(const P&a,const P&b){return a.x*b.x+a.y*b.y;}
Q cross(const P&a,const P&b){return a.x*b.y-a.y*b.x;}
P rot(P a,int turns=1){while(turns--){a={-a.y,a.x};}return a;}
Poly hull(Poly v){
    sort(v.begin(),v.end(),[](auto&a,auto&b){return a.x<b.x||(a.x==b.x&&a.y<b.y);});
    v.erase(unique(v.begin(),v.end()),v.end());if(v.size()<3)return v;
    auto chain=[](const Poly& ps){Poly h;for(auto&p:ps){
        while(h.size()>1&&cross(h.back()-h[h.size()-2],p-h.back())<=0)h.pop_back();
        h.push_back(p);}h.pop_back();return h;};
    Poly a=chain(v);reverse(v.begin(),v.end());Poly b=chain(v);a.insert(a.end(),b.begin(),b.end());return a;
}
Poly clip(const Poly&v,const P&n,const Q&c){
    Poly out;if(v.empty())return out;P prev=v.back();Q dp=dot(n,prev)-c;
    for(const auto&p:v){Q d=dot(n,p)-c;
        if((dp<0&&d>0)||(dp>0&&d<0))out.push_back(prev+Q(dp/(dp-d))*(p-prev));
        if(d<=0)out.push_back(p);
        prev=p;dp=d;
    }
    out.erase(unique(out.begin(),out.end()),out.end());if(out.size()>1&&out.front()==out.back())out.pop_back();
    return out;
}
Q support(const Poly&v,const P&n){need(!v.empty(),"empty support");Q hi=dot(n,v[0]);for(size_t j=1;j<v.size();++j)hi=max(hi,dot(n,v[j]));return hi;}
Poly normals(const Poly&v){Poly out;for(size_t j=0;j<v.size();++j){P d=v[(j+1)%v.size()]-v[j];out.push_back({d.y,-d.x});}return out;}
struct Bin{P a,b;Poly shape,ns,box;};
Bin makeBin(P a,P b,Q L){
    Q s=cross(a,b),c=dot(a,b);need(c>0&&s>0,"grid width");
    P corner=Q(1,2)*b+Q((1-s)/(2*c))*rot(b);Poly shape;
    for(int r=0;r<4;++r)for(P p:Poly{Q(1,2)*a,Q(1,2)*b,corner})shape.push_back(rot(p,r));
    for(auto&p:shape){
        need(find(shape.begin(),shape.end(),rot(p,2))!=shape.end(),"central symmetry");
        for(int r=0;r<4;++r){P u=rot(a,r),v=rot(b,r);
            if(cross(u,p)>=0&&cross(p,v)>=0)need(dot(p,p)<=Q(1,4),"inner radial bound");
            else need(max(dot(p,u),dot(p,v))<=Q(1,2),"inner endpoint bound");
        }
    }
    auto ns=normals(shape);for(size_t j=0;j<ns.size();++j){
        need(dot(ns[j],shape[j])>0&&support(shape,ns[j])==dot(ns[j],shape[j]),"facet");
    }
    Q lo=min(Q(a.x+a.y),Q(b.x+b.y))/2,hi=L-lo;Poly box;
    if(lo<=hi)box=hull({{lo,lo},{hi,lo},{hi,hi},{lo,hi}});
    return {a,b,shape,ns,box};
}
// Integer interval filter. floor(D*x) encloses x within a grid cell. For
// |point coordinates| <= 16 and |normal coordinates| <= 1 the dot product
// differs from the dot product of the scaled floors by < 35*D in D^2 units.
const long D=1L<<20;
long floorQ(const Q&q){Z z;mpz_fdiv_q(z.get_mpz_t(),q.get_num_mpz_t(),q.get_den_mpz_t());return z.get_si();}
using IP=array<long,2>;
struct Region{Poly pts;vector<IP> pix;bool bounded=true;
    Region()=default;Region(Poly v):pts(move(v)){for(auto&p:pts){if(abs(p.x)>16||abs(p.y)>16){bounded=false;break;}
        pix.push_back({floorQ(p.x*D),floorQ(p.y*D)});}}
};
struct Axis{P n;Q bound;IP v;long long lower;};
using Axes=vector<Axis>;
vector<Bin> bins;vector<vector<Axes>> pairAxes;
long long lin(const IP&n,const IP&p){return (long long)n[0]*p[0]+(long long)n[1]*p[1];}
Axes axesFor(int a,int b){
    Axes out;for(int t:{a,b})for(P n:bins[t].ns){
        Q scale=max(Q(abs(n.x)),Q(abs(n.y)));n=Q(1/scale)*n;
        Q h=support(bins[a].shape,n)+support(bins[b].shape,n);
        Z num,den=h.get_den();mpz_mul_2exp(num.get_mpz_t(),h.get_num_mpz_t(),40);
        mpz_fdiv_q(num.get_mpz_t(),num.get_mpz_t(),den.get_mpz_t());
        // gmp's long is 32 bits on Win64; convert the bounded integer exactly via double.
        out.push_back({n,h,{floorQ(n.x*D),floorQ(n.y*D)},(long long)num.get_d()});
    }return out;
}
void overlap(int a,const Region&x,int b,const Region&other){
    auto& axes=pairAxes[a][b];if(axes.empty())axes=axesFor(a,b);
    for(auto&k:axes){
        if(x.bounded&&other.bounded){long long lo=LLONG_MAX,hi=LLONG_MIN;
            for(auto&p:x.pix)lo=min(lo,lin(k.v,p));for(auto&p:other.pix)hi=max(hi,lin(k.v,p));
            if(hi-lo+70LL*D<k.lower)continue;
        }
        need(support(other.pts,k.n)+support(x.pts,rot(k.n,2))<k.bound,"overlap facet");
    }
}
struct State{vector<vector<Region>> p;vector<Poly> g;};
vector<P> marks;vector<int> tiles;set<int> assigned,used;Q rho;
void validTile(int i){need(i>=0&&i<(int)tiles.size(),"tile index");}
void validMark(int m){need(m>=0&&m<(int)marks.size(),"mark index");}
void branch(State&st){
    for(;;){auto w=line();++step;
        if(w[0]=="E"){need(w.size()==2,"E syntax");int i=indexOf(w[1]);validTile(i);
            for(auto&b:st.p[i])need(b.pts.empty(),"nonempty leaf");return;}
        if(w[0]=="M"){need(w.size()==5,"M syntax");int i=indexOf(w[1]),j=indexOf(w[2]);validTile(i);validTile(j);need(i!=j,"same hull");
            P x={Q(integer(w[3]))/(1L<<22),Q(integer(w[4]))/(1L<<22)};
            for(int tile:{i,j}){auto&g=st.g[tile];need(g.size()>=3,"improper hull");for(P n:normals(g))need(dot(n,x)<support(g,n),"hull interior");}return;}
        if(w[0]=="S"){need(w.size()==4,"S syntax");int i=indexOf(w[1]),kind=indexOf(w[2]);validTile(i);State first=st;
            if(kind==2){Z v=integer(w[3]);for(int b=0;b<(int)bins.size();++b)(b<v?st:first).p[i][b]=Region();}
            else{need(kind==0||kind==1,"split kind");P n={kind==0,kind==1};Q v=Q(integer(w[3]))/1024;
                for(size_t b=0;b<bins.size();++b){first.p[i][b]=clip(st.p[i][b].pts,n,v);st.p[i][b]=clip(st.p[i][b].pts,rot(n,2),-v);}}
            branch(first);continue;}
        if(w[0]=="G"){need(w.size()>=3,"G syntax");int i=indexOf(w[1]),k=indexOf(w[2]);validTile(i);need(k>=0&&w.size()==3+2ull*k,"G arity");
            Poly g=st.g[i];for(int t=0;t<k;++t){P p={Q(integer(w[3+2*t]))/(1L<<22),Q(integer(w[4+2*t]))/(1L<<22)};
                for(size_t b=0;b<bins.size();++b)if(!st.p[i][b].pts.empty())for(auto&n:bins[b].ns)
                    need(dot(n,p)+support(st.p[i][b].pts,rot(n,2))<=support(bins[b].shape,n),"forced point");
                g.push_back(p);}st.g[i]=hull(g);continue;}
        need(w[0]=="C"&&w.size()==9,"C syntax");int i=indexOf(w[1]),a=indexOf(w[2]),r=indexOf(w[6]),x=indexOf(w[7]),y=indexOf(w[8]);
        validTile(i);need(a>=0&&a<(int)bins.size(),"cut bin");
        P n={integer(w[3]),integer(w[4])};Q c=Q(integer(w[5]))/1024;need(n.x!=0||n.y!=0||c<0,"constant cut");
        auto&p=st.p[i][a];Region removed(clip(p.pts,rot(n,2),-c));Region kept(clip(p.pts,n,c));auto&v=removed.pts;
        if(!v.empty()){auto&b=bins[a];P m=marks[tiles[i]];
            if(r==0||r==1){int e=r==0?x:y;need(e>=0&&e<4,"axis");if(r==1){validMark(x);need(x!=tiles[i],"near self");}
                for(P u:{b.a,b.b}){P f=rot(u,e);for(auto&w0:v){Q d=dot(f,m-w0);
                    if(r==0)need(d>rho,"core");
                    else for(int t=0;t<4;++t)need(d>dot(rot(f,t),marks[x]-w0),"nearer");}}}
            else if(r==2){validMark(x);need(assigned.count(x)&&x!=tiles[i],"assigned");used.insert(x);
                for(auto&f:b.ns)need(dot(f,marks[x])+support(v,rot(f,2))<support(b.shape,f),"interior mark");}
            else if(r==4){validTile(x);need(x!=i,"self overlap");for(int t=0;t<(int)bins.size();++t)if(!st.p[x][t].pts.empty())overlap(a,removed,t,st.p[x][t]);}
            else if(r==3){validTile(x);need(x!=i&&st.g[x].size()>=2,"forced partner");Poly axes=b.ns,extra=normals(st.g[x]);axes.insert(axes.end(),extra.begin(),extra.end());
                for(auto&f:axes)need(support(v,f)<support(st.g[x],f)+support(b.shape,f),"forced ban");}
            else throw runtime_error("reason");
        }p=move(kept);
    }
}
int main(int argc,char**argv){try{
    Q L=fraction(field("L",1)[1]);rho=fraction(field("RHO",1)[1]);
    need(L>=0&&rho>0&&rho+Q(1,1L<<22)<=Q(1,2),"board/core");
    int k=indexOf(field("MARKS",1)[1]);need(k>=0,"marks count");
    for(int j=0;j<k;++j){auto w=line();need(w.size()==2,"mark");P p={fraction(w[0]),fraction(w[1])};
        need(min(p.x,p.y)>=0&&max(p.x,p.y)<=L&&find(marks.begin(),marks.end(),p)==marks.end(),"mark distinct/in board");marks.push_back(p);}
    int count=indexOf(field("GRID",1)[1]);need(count>=2,"grid size");Q prev;P u;
    for(int j=0;j<count;++j){auto w=line();need(w.size()==2,"grid row");Q t=fraction(w[0]+"/"+w[1]);
        need((j==0?t==0:t>prev)&&t<=1,"grid order");Q den=1+t*t;P v={(1-t*t)/den,2*t/den};
        if(j)bins.push_back(makeBin(u,v,L));prev=t;u=v;}need(prev==1,"grid end");
    for(string tag:{"TILES","ASSIGNED"}){auto w=field(tag);need(w.size()>=2&&indexOf(w[1])>=0&&size_t(indexOf(w[1]))==w.size()-2,"list count");
        for(size_t j=2;j<w.size();++j){int m=indexOf(w[j]);validMark(m);if(tag=="TILES"){need(used.insert(m).second,"duplicate tile");tiles.push_back(m);}else assigned.insert(m);}}
    for(int m:tiles)need(assigned.count(m),"unassigned tile");field("PROOF",0);
    set<int> unused;
    if(argc==2){ifstream ctx(argv[1]);string l,r,p,q;int nm;need(bool(ctx>>l>>r>>nm),"context");need(fraction(l)==L&&fraction(r)==rho&&nm==k,"wrong board");
        for(auto&m:marks){need(bool(ctx>>p>>q)&&fraction(p)==m.x&&fraction(q)==m.y,"wrong ordered marks");}int j;while(ctx>>j)unused.insert(j);}
    pairAxes.resize(bins.size(),vector<Axes>(bins.size()));State st;
    for(int m:tiles){vector<Region> row;for(auto&b:bins)row.emplace_back(b.box);st.p.push_back(move(row));
        // Force a concrete rational before any expression temporaries expire.
        Q lx=marks[m].x*(1L<<22)+Q(1,2),ly=marks[m].y*(1L<<22)+Q(1,2);Z gx,gy;
        mpz_fdiv_q(gx.get_mpz_t(),lx.get_num_mpz_t(),lx.get_den_mpz_t());mpz_fdiv_q(gy.get_mpz_t(),ly.get_num_mpz_t(),ly.get_den_mpz_t());
        st.g.push_back({{Q(gx)/(1L<<22),Q(gy)/(1L<<22)}});}
    branch(st);string tail;while(getline(cin,tail))need(words(tail).empty(),"trailing proof");
    for(int m:unused)need(!used.count(m),"USED intersects unowned set");
    cout<<"ACCEPT steps="<<step<<"\n";return 0;
}catch(const exception&e){cout<<"REJECT step="<<step<<" "<<e.what()<<"\n";return 1;}}

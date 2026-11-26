"""Verify the stated leaf predicates on exact support bounds exported by the tree checker.
This deliberately does not reconstruct which cut tree produced a domain."""
from pathlib import Path
from math import isqrt
from fractions import Fraction as F
from functools import lru_cache
from collections import Counter
import csv, json, zipfile, re, hashlib
here=Path(__file__).resolve().parent
repo=here.parent/'sq26_repo'
original=here.parent/'sq26'
S=1<<55
class I:
    def __init__(self,l,h=None):
        self.l=l;self.h=l if h is None else h
        assert self.l<=self.h
    def __add__(a,b):return I(a.l+b.l,a.h+b.h)
    def __neg__(a):return I(-a.h,-a.l)
    def __sub__(a,b):return a+-b
    def __mul__(a,b):
        v=[a.l*b.l,a.l*b.h,a.h*b.l,a.h*b.h]
        return I(min(v)//S,-(-max(v)//S))
    def absolute(a):return I(0 if a.l<=0<=a.h else min(abs(a.l),abs(a.h)),max(abs(a.l),abs(a.h)))
    def signed(a,k):return a if k==1 else -a
def rat(a,b=1):
    return I((a*S)//b,-((-a*S)//b))
def fr(q):return rat(q.numerator,q.denominator)
one=I(S);half=I(S//2);rt=isqrt(S*S//2);invroot=I(rt,rt+1)
def cosine(s):
    a=s.absolute()
    return I(isqrt(max(0,S*S-a.h*a.h)),isqrt(max(0,S*S-a.l*a.l))+1)
def trig_diff(s,t):
    def sin_diff(i,j):
        a,b=I(i),I(j)
        return a*cosine(b)-cosine(a)*b
    # deviations are in (-pi/4,pi/4), where sine orders the endpoints;
    # the difference lies in (-pi/2,pi/2).
    return I(sin_diff(s.l,t.h).l,sin_diff(s.h,t.l).h)
def half_angle_bound(t):
    # t is an upper bound on a nonnegative sine, cosine positive.
    x=I(t)
    return -((-t*S)//(S+cosine(x).l))
@lru_cache(None)
def specification(source,name):
    directories={'f1':['f1_endgame/specs'],'f2':['f2_trees/specs','f1_endgame/specs'],'h1':['h1_open_piece/forced/specs','h1_open_piece/specs']}
    ds=[json.loads(p.read_bytes()) for d in directories[source] for p in [original/d/name] if p.exists()]
    assert ds,name
    # Some Part 1 names also occur in the Part 2 directory.
    j=ds[0]
    assert all(j['grid']==v['grid'] and j['role_mark']==v['role_mark'] and j['h']==v['h'] for v in ds),name
    return j
@lru_cache(None)
def endpoints(p,q):
    c=rat(q*q-p*p,p*p+q*q);s=rat(2*p*q,p*p+q*q)
    return c,s
def parse_pose(line,grid,tilt,swap,sx,sy):
    w=line.split();z=w.index('r')
    r=list(map(F,w[z+1:]));assert len(r)==8
    dirs=[(1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,-1),(-1,1),(1,-1)]
    upper=dict(zip(dirs,r))
    def project(a,b):
        i,j=a*sx,b*sy
        if swap:i,j=j,i
        return I(fr(-upper[-i,-j]).l,fr(upper[i,j]).h)
    sine=[]
    for run in w[4:z]:
        lo,hi=map(int,run.split('-'));assert 0<=lo<=hi<len(grid)-1
        pair=[grid[lo],grid[hi+1]]
        dirs0=[endpoints(p,q) for p,q in pair]
        if tilt:
            assert all(0<p<q for p,q in pair),'tilted endpoint'
            vals=[(s-c)*invroot for c,s in dirs0]
        elif all(c.l>s.h for c,s in dirs0):vals=[s for c,s in dirs0]
        elif all(s.l>c.h for c,s in dirs0):vals=[-c for c,s in dirs0]
        else:raise ValueError('axis role crosses pi/4')
        sine.extend(vals)
    angle=I(min(t.l for t in sine),max(t.h for t in sine)).signed(sx*sy*(-1 if swap else 1))
    assert angle.absolute().h < invroot.l, 'deviation interval reaches endpoint'
    return project(1,0),project(0,1),project(1,1)*invroot,project(-1,1)*invroot,angle
def prove(lines,j,k,g):
    east=k%2; north=k//2; sw,fx,fy=j['h']
    sx=(-1)**(fx+east);sy=(-1)**(fy+north)
    def pose(role,tilt=False):
        return parse_pose(lines[j['role_mark'][str(role)]],j['grid'],tilt,sw,sx,sy)
    bx,by,bu,bv,b=pose((1,4,7,10)[k]);bc=cosine(b)
    if g==1:
        _,_,tu,tv,t=pose((12,16,14,18)[k],True);tc=cosine(t)
        _,_,zu,zv,z=pose(15,True);zc=cosine(z)
        pu=bu+bc*invroot;pv=bv+b*invroot
        az=pv-zv;at=pv-tv
        qt=(tu-pu)*tc+(tv-pv)*t;qz=(zu-pu)*zc+(zv-pv)*z
        return min(az.l,((zc-z.absolute())*half-az).l,((tc-t.absolute())*half-at.absolute()).l,qt.l,(qz*tc-qt*zc).l)>0
    ax,ay,_,_,a=pose((0,3,6,9)[k]);ac=cosine(a);sg=trig_diff(b,a)
    width=(cosine(sg)-sg.absolute())*half;dx=bx-ax;dy=by-ay
    d=dx*bc+dy*b+half
    def interior_params(center,w):
        return max(0,center.h-w.l),min(S,center.l+w.l)
    al,ah=interior_params(d,width)
    if al+1>=ah:return False
    if east:
        cx,cy,_,_,c=pose((22,24)[north]);cc=cosine(c);sc=trig_diff(b,c)
        wc=(cosine(sc)-sc.absolute())*half;ex=bx-cx;ey=by-cy
        dc=ey*bc-ex*b+half;cl,ch=interior_params(dc,wc)
        if cl+1>=ch:return False
    for sign in ([1] if b.l>=0 else [-1] if b.h<=0 else [1,-1]):
        # Witnesses must pass the actual order predicates. Try the margins
        # separately; every successful pair certifies a whole sign region.
        good=False
        for margin in [S//10000,1,S//1000000,S//1000]:
            s=I(ah-margin if sign>0 else al+margin)
            if not al<s.l<ah or (dy*ac-dx*a+(half-s)*sg).l<=0:continue
            if east:
                sp=I(cl+margin if sign>0 else ch-margin)
                if not cl<sp.l<ch or (ex*cc+ey*c-(half-sp)*sc).l<=0:continue
            else:sp=I(0 if sign>0 else S)
            max_sine=b.h if sign>0 else -b.l
            if max_sine==0 or (s-sp).signed(sign).l>=(3+east)*half_angle_bound(max_sine):
                good=True;break
        if not good:return False
    return True
def digest(b):return hashlib.sha256(b).hexdigest()
def gridhash(grid):return digest('\n'.join(f'{p} {q}' for p,q in grid).encode())
def run():
    board=json.loads((repo/'data/boards.json').read_bytes())['28107_5000']
    with (repo/'recheck/trees_e1check2.csv').open() as f:rows=list(csv.DictReader(f))
    manifest={(d['source'],d['file']):d for d in json.loads((repo/'recheck/chk_e2_manifest.json').read_bytes())}
    out=[]; reasons=Counter()
    with zipfile.ZipFile(repo/'records/trees_L0.zip') as z:
        hdr={}
        for name in ['h1/cert_headers.json','h1/cert_fheaders.json']:
            for e in json.loads(z.read(name)).values():hdr[e['sha256']]=e
        marks_hash=digest('\n'.join(' '.join(m) for m in board['marks']).encode())
        for r in rows:
            src=r['source'];name=r['chk'];j=specification(src,r['spec']);key=r['cert_sha256'];q=list(map(int,re.findall(r'\d+',r['cls'])))
            tiles=[i for i in range(30) if i not in q]
            assert j['unassigned']==q and j['tiles']==tiles and j['marks_exact']==board['marks'] and F(j['L_exact'])==F(board['side']) and F(j['rho_exact'])==F(board['rho'])
            assert len(j['grid'])==int(r['K'])+1
            roles=[j['role_mark'][s] for s in '0 1 3 4 6 7 9 10 12 14 15 16 18 22 24'.split()]
            assert len(set(roles))==15 and set(roles)<=set(tiles)
            assert list(map(int,re.findall(r'\d+',r['pattern'])))==j['h']+roles
            restrictions=r['restriction_lines'].split('; ') if r['restriction_lines'] else []
            if key in hdr:
                h=hdr[key]
                assert h['L']==['L '+board['side']] and h['RHO']==['RHO '+board['rho']] and h['marks_sha256']==marks_hash and h['grid_sha256']==gridhash(j['grid']) and h['restriction_lines']==restrictions
                assert all(list(map(int,h[s][0].split()[1:]))==[26]+tiles for s in ['TILES','ASSIGNED'])
            if src=='f1':buf=(original/'e1_checker/chk_e1'/name).read_bytes()
            else:
                member=f'e2/{src}/chk_e1/{name}'
                if member in z.namelist():buf=z.read(member)
                else:buf=(original/'e1_checker/chk_e1'/name).read_bytes()
                m=manifest[src,name];assert m['certificate_sha256']==key and m['restrictions']==restrictions and m['sel']==r['corner']+','+r['group']
                assert digest(b'\n'.join(buf.splitlines()[:-1]))==m['leaf_blocks_sha256'],name
            lines=buf.decode().splitlines();last=lines.pop()
            assert last.startswith('ACCEPT ') and list(map(int,re.search(r'\bused=([\d,]+)',last)[1].strip(',').split(',')))==tiles
            assert list(map(int,re.search(r'\bU=([\d,]+)',last)[1].strip(',').split(',')))==q
            for field,col in [('hleaves','H_leaves'),('leaves','E_leaves'),('cuts','cuts'),('splits','splits'),('K','K')]:
                assert int(re.search(r'\b'+field+r'=(\d+)',last)[1])==int(r[col]),(name,field)
            n=int(r['H_leaves']);assert len(lines)==27*n
            passed=0
            for i in range(n):
                offset=27*i;assert lines[offset]==f'HLEAF {i}'
                tilelines=lines[offset+1:offset+27]
                assert all(l.startswith(f'HT {m} {v} bins') for m,(l,v) in enumerate(zip(tilelines,tiles)))
                try:good=prove(dict(zip(tiles,tilelines)),j,int(r['corner']),int(r['group']))
                except (ValueError,AssertionError) as exc:good=False;reasons[str(exc)]+=1
                passed+=good
            out.append(dict(source=src,cls=q,file=name,sha=key,h=n,proved=passed,header=key in hdr))
    (here/'leaf_results.json').write_text(json.dumps(out,indent=1))
    print('trees',len(out),'H blocks',sum(v['h'] for v in out),'verified',sum(v['proved'] for v in out),'eligible trees',sum(v['h']==v['proved'] for v in out),'header digests',sum(x['header'] for x in out),'exceptions',reasons)
    print('failures',[(v['file'],v['h']-v['proved']) for v in out if v['h']!=v['proved']][:15])
if __name__=='__main__':run()



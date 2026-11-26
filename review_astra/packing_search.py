"""A short independent SAT-based packing search. Python 3.9+, NumPy, SciPy."""
from pathlib import Path
from fractions import Fraction as F
from itertools import combinations
from dataclasses import dataclass
import json
import math
import os
import time

for var in ('OPENBLAS_NUM_THREADS','MKL_NUM_THREADS','OMP_NUM_THREADS','NUMEXPR_NUM_THREADS','BLIS_NUM_THREADS'):
    os.environ[var]='1'

import numpy as np
from scipy.optimize import minimize

HERE=Path(__file__).resolve().parent
DATA=HERE.parent/'sq26_repo'/'search'/'a1_local'
UF=(7+3*math.sqrt(2))/2
II,JJ=np.triu_indices(26,k=1)
rng=np.random.default_rng(260511)

@dataclass(frozen=True)
class Quad:
    """Exact real number a+b sqrt(2)."""
    a:F
    b:F=F(0)
    def __add__(x,y): return Quad(x.a+y.a,x.b+y.b)
    def __neg__(x): return Quad(-x.a,-x.b)
    def __sub__(x,y): return x+-y
    def __mul__(x,y): return Quad(x.a*y.a+2*x.b*y.b,x.a*y.b+x.b*y.a)
    def sign(x):
        a,b=x.a,x.b
        if not b or a*b>=0:
            return int(a+b>0)-int(a+b<0)
        sign_of_difference=int(a*a>2*b*b)-int(a*a<2*b*b)
        return sign_of_difference if a>0 else -sign_of_difference
    def __abs__(x): return x if x.sign()>=0 else -x
    def __lt__(x,y):return (x-y).sign()<0

HALF=Quad(F(1,2))
U=Quad(F(7,2),F(3,2))
def dot(a,b):return a[0]*b[0]+a[1]*b[1]
def axes(u):return (u,(-u[1],u[0]))
def width(u,v,half):return (abs(dot(u,v[0]))+abs(dot(u,v[1])))*half

def verify_seed(data):
    assert len(data)==26
    q0=Quad(F(0));q1=Quad(F(1));diagonal=Quad(F(0),F(1,2))
    xy=[];frames=[];wall_touches=pair_touches=0
    for s in data:
        angles={0:(q1,q0),45:(diagonal,diagonal)}
        frame=axes(angles[s['angle_deg']]);frames.append(frame)
        c=tuple(Quad(F(s[k+'_a']),F(s[k+'_b'])) for k in ('cx','cy'));xy.append(c)
        h=HALF*(abs(frame[0][0])+abs(frame[0][1]))
        for z in c:
            for sl in (z-h,U-z-h):
                assert sl.sign()>=0
                wall_touches+=sl.sign()==0
    for i,j in combinations(range(26),2):
        d=tuple(x-y for x,y in zip(xy[i],xy[j]))
        # Axis belongs to one of the two unit squares. Its own halfwidth is 1/2.
        sl=max(abs(dot(d,a))-HALF-width(a,other,HALF)
               for own,other in ((frames[i],frames[j]),(frames[j],frames[i])) for a in own)
        assert sl.sign()>=0
        pair_touches+=sl.sign()==0
    return dict(nonoverlap_pairs=325,walls=104,wall_touches=wall_touches,pair_touches=pair_touches)

def objective(flat,L):
    poses=flat.reshape(26,3);xy=poses[:,:2];theta=poses[:,2]
    co=np.cos(theta);si=np.sin(theta)
    u=np.stack((co,si),axis=1);v=np.stack((-si,co),axis=1)
    dh=(np.sign(si)*co-np.sign(co)*si)*.5
    h=(np.abs(co)+np.abs(si))*.5
    left=np.maximum(h[:,None]-xy,0.);right=np.maximum(xy+h[:,None]-L,0.)
    loss=(left*left+right*right).sum()*.5
    grad=np.empty((26,3));grad[:,:2]=right-left;grad[:,2]=(right+left).sum(axis=1)*dh
    d=xy[II]-xy[JJ]
    cand=np.stack((u[II],v[II],u[JJ],v[JJ]),axis=1)
    p=np.einsum('ik,ijk->ij',d,cand)
    k=np.argmax(np.abs(p),axis=1)
    chosen=p[np.arange(len(k)),k]
    td=theta[II]-theta[JJ];cosd=np.cos(td);sind=np.sin(td)
    radius=.5*(1+np.abs(cosd)+np.abs(sind))
    r=np.maximum(radius-np.abs(chosen),0)
    loss+=.5*np.dot(r,r)
    mask=r>0
    i,j=II[mask],JJ[mask];km=k[mask];rr=r[mask]
    n=cand[np.flatnonzero(mask),km];sgn=np.sign(chosen[mask])
    dg=-rr[:,None]*sgn[:,None]*n
    np.add.at(grad[:,:2],i,dg);np.add.at(grad[:,:2],j,-dg)
    dr=.5*(np.sign(sind[mask])*cosd[mask]-np.sign(cosd[mask])*sind[mask])*rr
    dd=d[mask];turn=-rr*sgn*(-dd[:,0]*n[:,1]+dd[:,1]*n[:,0])
    np.add.at(grad[:,2],i,dr+np.where(km<2,turn,0))
    np.add.at(grad[:,2],j,-dr+np.where(km>=2,turn,0))
    return loss,grad.ravel()

def exact_repair(poses):
    """Rational directions, then least uniform centre dilation for all SAT pairs."""
    den=1<<40
    def quant(x):return F(round(float(x)*den),den)
    centers=[(quant(x),quant(y)) for x,y,_ in poses]
    frames=[];half=F(1,2)
    for _,_,angle in poses:
        t=quant(math.tan(angle/2));u=((1-t*t)/(1+t*t),2*t/(1+t*t))
        frames.append(axes(u))
    factors=[]
    for i,j in combinations(range(26),2):
        d=tuple(x-y for x,y in zip(centers[i],centers[j]))
        req=[]
        for f,g in ((frames[i],frames[j]),(frames[j],frames[i])):
            for a in f:
                sep=abs(dot(a,d))
                if sep: req.append((half+width(a,g,half))/sep)
        if not req:raise ValueError('coincident centers')
        factors.append(min(req))
    scale=max(factors)
    hw=[half*(abs(f[0][0])+abs(f[0][1])) for f in frames]
    side=max(max(scale*c[axis]+h for c,h in zip(centers,hw))-
             min(scale*c[axis]-h for c,h in zip(centers,hw)) for axis in (0,1))
    smaller=(Quad(side)-U).sign()<0
    return side,smaller,scale

def main():
    sources=sorted(DATA.glob('coords*.json'))
    seeds=[];checks={};t0=time.process_time()
    for path in sources:
        data=json.loads(path.read_bytes())['squares'];checks[path.stem]=verify_seed(data)
        seeds.append(np.array([[float(r['cx']),float(r['cy']),np.deg2rad(r['angle_deg'])] for r in data]))
    starts=[]
    for eps in (.006,.065):
        for path,seed in zip(sources,seeds):
            p=seed.copy()+rng.normal(scale=eps,size=(26,3))
            starts.append((path.stem,eps,p))
    for trial in range(2):
        # Geometrically different starts: 26 occupied cells on a staggered 5-by-6 lattice.
        cells=[(i,j) for j in range(6) for i in range(5)]
        skip=set(rng.choice(30,4,replace=False))
        p=np.array([[.55+i*1.09+.15*(j%2),.51+j*.92,rng.uniform(-.25,.25)]
                    for k,(i,j) in enumerate(cells) if k not in skip])
        starts.append(('staggered',.0,p))
    # Check the analytical gradient away from projection switches.
    probe=starts[0][2].copy().ravel();direction=rng.normal(size=probe.shape);direction/=np.linalg.norm(direction)
    _,g=objective(probe,UF-.001);delta=1.e-7
    estimated=(objective(probe+delta*direction,UF-.001)[0]-objective(probe-delta*direction,UF-.001)[0])/(2*delta)
    assert abs(estimated-g@direction)<1.e-7
    runs=[]
    for k,(source,eps,p) in enumerate(starts):
        target=UF-(1.e-5 if k<4 else .001)
        result=minimize(objective,p.ravel(),args=(target,),method='L-BFGS-B',jac=True,
                        options={'maxiter':140,'gtol':1.e-12,'ftol':1.e-15,'maxls':25})
        fit=result.x.reshape(26,3)
        side,better,scale=exact_repair(fit)
        row=dict(source=source,perturbation=eps,target=target,iterations=int(result.nit),
                 objective=float(result.fun),repaired_side_exact=str(side),repaired_side=float(side),
                 side_minus_U=float(side)-UF,strictly_below_U=better)
        runs.append(row)
        if better:
            row.update(poses=fit.tolist(),scale_exact=str(scale),quantization_denominator=1<<40)
    out=dict(seed=260511,seed_exact_checks=checks,runs=runs,cpu_seconds=time.process_time()-t0)
    (HERE/'packing_results.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
    print('Exact seeds:',checks)
    print('Runs, below U, best repaired side, CPU seconds:',len(runs),sum(r['strictly_below_U'] for r in runs),
          min(r['repaired_side'] for r in runs),out['cpu_seconds'])
if __name__=='__main__':main()

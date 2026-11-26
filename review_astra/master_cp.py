"""Independent exact covering test using one common inner square per mark.
Only input is the ordered rational point data. Single-core run with CPU cap."""
from fractions import Fraction as F
from math import lcm
from pathlib import Path
from time import process_time
from collections import deque,Counter
import json, sys
root=Path(__file__).resolve().parent
board_key=sys.argv[2] if len(sys.argv)>2 else '28107_5000'
data=json.loads((root.parent/'sq26_repo'/'data'/'boards.json').read_bytes())[board_key]
side=F(data['side']);rho=F(data['rho'])
marks=[tuple(map(F,p)) for p in data['marks']]
D=lcm(side.denominator,*(u.denominator for p in marks for u in p))
pts=[tuple(int(D*x) for x in m) for m in marks]
def axes(t):
    p,q=t.numerator,t.denominator
    return q*q-p*p,2*p*q,p*p+q*q
def covers(lo,hi):
    a,b,r=axes((lo+hi)/2)
    ratio=F(1)
    walls=[]
    for t in (lo,hi):
        aa,bb,rr=axes(t)
        cp=a*aa+b*bb
        sp=abs(a*bb-b*aa)
        if cp<sp: return False
        ratio=max(ratio,F(cp+sp,r*rr))
        walls.append(F(aa+bb,2*rr))
    radius=rho/ratio
    h=min(walls)
    scale=lcm(D,h.denominator,radius.denominator)
    wall_lo=int(scale*h); wall_hi=int(scale*side)-wall_lo
    # U,V are coordinates in the midpoint frame, multiplied by scale*r.
    rad=int(scale*radius)*r
    fac=scale//D
    local=sorted([((-b*x+a*y)*fac,(a*x+b*y)*fac) for x,y in pts])
    u0=(a+b)*wall_lo;u1=(a+b)*wall_hi
    v0=-b*wall_hi+a*wall_lo;v1=-b*wall_lo+a*wall_hi
    wl=wall_lo*r*r;wh=wall_hi*r*r
    cuts=sorted({u0,u1}|{x for _,u in local for x in (u-rad,u+rad) if u0<x<u1})
    for left,right in zip(cuts,cuts[1:]):
        # A gap has open positive-area intersection with the wall box precisely
        # when the physical x and y projection intervals overlap its interior:
        # the other two separating axes are U and V, already intersected above.
        def leaks(low,high):
            return (low<high and a*right-b*low>wl and a*left-b*high<wh and
                    b*right+a*high>wl and b*left+a*low<wh)
        y=v0
        for v,u in local:
            if u-rad>left or u+rad<right:continue
            if leaks(y,min(v-rad,v1)):return False
            y=max(y,v+rad)
            if y>=v1:break
        if leaks(y,v1):return False
    return True
def main():
    start=process_time(); todo=deque([(F(0),F(1),0)])
    cert=Counter(); probes=0
    while todo and process_time()-start<float(sys.argv[1] if len(sys.argv)>1 else 10):
        l,h,d=todo.popleft();probes+=1
        if covers(l,h):cert[d]+=1
        else:
            m=(l+h)/2;todo.extend([(l,m,d+1),(m,h,d+1)])
    rem=sum((h-l for l,h,d in todo),F(0))
    print('board:',board_key,'full coverage:',not todo,'accepted by depth:',sorted(cert.items()),'unresolved nodes:',len(todo),'unresolved t-length:',rem,'probes:',probes,'CPU:',process_time()-start)
    if todo:print('first unresolved intervals:',list(todo)[:4])
if __name__=='__main__':main()


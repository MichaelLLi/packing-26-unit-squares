"""Negative controls on geometrically feasible boards. Whole input stays in memory."""
from pathlib import Path
import os,subprocess
from fractions import Fraction as F
here=Path(__file__).resolve().parent
os.environ['PATH']=r'C:\msys64\ucrt64\bin'+os.pathsep+os.environ['PATH']
def cert(side,marks,tiles,proof):
    a=' '.join(map(str,[len(tiles)]+tiles))
    return '\n'.join(['L '+side,'RHO 49/100','MARKS '+str(len(marks)),*[' '.join(map(str,p)) for p in marks],'GRID 3','0 1','1 2','1 1','TILES '+a,'ASSIGNED '+a,'PROOF',proof,''])
def attempt(name,b,reason):
    p=subprocess.run([str(here/'checker.exe')],input=b.encode(),capture_output=True);msg=p.stdout.decode().strip()
    assert p.returncode==1 and msg.endswith(reason),(name,msg)
    print(name,msg)
def main():
    mid=[(F(1,2),F(1,2))]; grid=[(F(x,2),F(y,2)) for y in range(5) for x in range(5)]
    # L=1 has exactly the aligned unit square. Both nearest marks tie.
    attempt('tie at axis angle',cert('1',[(F(3,8),F(1,2)),(F(5,8),F(1,2))],[0],
            'C 0 0 0 0 -1 1 1 2\nC 0 1 0 0 -1 1 1 2\nE 0'),'nearer')
    attempt('own mark as intruder',cert('1',mid,[0],'C 0 0 0 0 -1 2 0 0\nC 0 1 0 0 -1 2 0 0\nE 0'),'assigned')
    forced='G 0 3 1992294 1992294 2202010 1992294 2097152 2202010\n'
    attempt('own hull collision',cert('1',mid,[0],forced+'M 0 0 2097152 2097152'),'same hull')
    attempt('own forced points as partner',cert('1',mid,[0],forced+'C 0 0 0 0 -1 3 0 0\nC 0 1 0 0 -1 3 0 0\nE 0'),'forced partner')
    attempt('point outside the only square',cert('1',mid,[0],'G 0 1 8388608 8388608\nE 0'),'forced point')
    attempt('edge-touching squares',cert('2',grid,[6,8],'C 0 0 0 0 -1 4 1 0\nC 0 1 0 0 -1 4 1 0\nE 0'),'overlap facet')
    # The square at (3/4,3/4) fits at the internal breakpoint (cos,sin)=(3/5,4/5).
    # The first descendant after lower then upper bin choices is empty by labels.
    # Closing that child cannot close the nonempty siblings.
    attempt('repeated angle split',cert('3/2',[(F(3,4),F(3,4))],[0],
            'S 0 2 1\nS 0 2 1\nS 0 0 -1024\nE 0\nE 0\nE 0\nE 0'),'nonempty leaf')
    attempt('cross-branch point hull',cert('1',mid,[0],
            'S 0 0 -1024\nG 0 1 8388608 8388608\nE 0\nG 0 1 8388608 8388608\nE 0'),'forced point')
if __name__=='__main__':main()

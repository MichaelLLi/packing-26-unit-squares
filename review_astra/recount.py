from pathlib import Path
from fractions import Fraction as F
from itertools import combinations, product
from collections import Counter
import csv, json, re, zipfile, hashlib
here=Path(__file__).resolve().parent
repo=here.parent/'sq26_repo'
def readcsv(p):
    with p.open(encoding='utf-8-sig',newline='') as f: return list(csv.DictReader(f))
def quad(r): return tuple(int(r['u'+str(i)]) for i in range(1,5))
def quads(s): return [tuple(map(int,q)) for q in re.findall(r'\((\d+),\s*(\d+),\s*(\d+),\s*(\d+)\)',s)]
boards=json.loads((repo/'data/boards.json').read_bytes())
for tag,archive in [('1113_200','s565'),('279_50','s558'),('28_5','s560'),('28107_5000','L0')]:
    board=boards[tag];L=F(board['side']);marks=[tuple(map(F,p)) for p in board['marks']]
    assert len(marks)==len(set(marks))==30 and board['n']==26
    syms=[]
    for swap,fx,fy in product(range(2),repeat=3):
        image=[(L-u if fx else u,L-v if fy else v) for p in marks for u,v in [p[::-1] if swap else p]]
        if set(image)==set(marks): syms.append(tuple(map(marks.index,image)))
    assert len(syms)==2 and syms[1]==tuple(reversed(range(30)))
    allsets=set(combinations(range(30),4))
    def orbit(q): return {tuple(sorted(g[i] for i in q)) for g in syms}
    reps={min(orbit(q)) for q in allsets}; fixed=sum(len(orbit(q))==1 for q in reps)
    rows=readcsv(repo/f'data/cases_{tag}.csv');ex={quad(r) for r in rows}
    assert len(ex)==len(rows) and ex<=reps
    assert all(r['independent_check_accepted']=='yes' and r['first_checker_verdict'] in ('','ACCEPT') and (not r['certificate_sha256'] or re.fullmatch('[0-9a-f]{64}',r['certificate_sha256'])) and (not r['orbit_size'] or len(orbit(quad(r)))==int(r['orbit_size'])) for r in rows)
    seen=set(); nacc=explicit=0
    with zipfile.ZipFile(repo/f'records/independent_checker_{archive}.zip') as z:
        for name in z.namelist():
            if not name.endswith('.jsonl'):continue
            for l in z.open(name):
                rec=json.loads(l)
                if rec.get('verdict')!='ACCEPT': continue
                q=tuple(rec['U']); line=rec['line']
                m=re.search(r'\bused=([\d,]+)',line);assert m
                used={int(i) for i in m[1].split(',') if i}
                assert used==set(range(30))-set(q) and rec['sha_ok'] is True
                assert q in ex
                if 'sha256' in rec: explicit+=1
                seen.add(q);nacc+=1
    assert seen==ex
    side=set()
    if tag=='28107_5000':
        status=readcsv(repo/'data/cases_28107_5000_status.csv')
        groups={tuple(map(int,r['cls'].split())):r['group'] for r in status}
        assert len(status)==len(groups)==len(reps) and set(groups)==reps
        assert ex=={q for q in reps if groups[q]=='excluded'}
        side={q for q in reps if groups[q]=='trees'}; print('splits in master status',sum(int(r['exclusion_splits'] or 0)>0 for r in status if r['group']=='excluded'))
        assert all(int(r['accepted_tree_certificates'])>=1 for r in status if r['group']=='trees')
    assert ex|side==reps
    print(tag,'empty columns', {k:sum(not r[k] for r in rows) for k in ('certificate_sha256','first_checker_verdict','orbit_size')}); print(tag,'sets',len(allsets),'fixed',fixed,'orbits',len(reps),'ex',len(ex),'side',len(side),'sizes ex/side',sum(map(lambda q:len(orbit(q)),ex)),sum(map(lambda q:len(orbit(q)),side)),'split ex',sum(int(r['splits'] or 0)>0 for r in rows),'accepted records',nacc,'with explicit digest',explicit)
index=repo/'lean/L0Index'; top=(index/'L0ex.lean').read_text()
done=[]
for j in map(int,re.findall(r'^import L0Index.L0ex_(\d+)$',top,re.M)):
    t=(index/f'L0ex_{j}.lean').read_text()
    qs=quads(t.split('def chunk'+str(j)+' : List Quad :=')[1].split('theorem')[0])
    named=[tuple(map(int,n.split('_'))) for n in re.findall(r'^import Classes_master.C_([\d_]+)$',t,re.M)]
    assert named==qs;done+=qs
s=(repo/'lean/Final/S26.lean').read_text()
def between(a,b):return set(quads(s.split('def '+a+' : List Quad :=')[1].split(b)[0]))
td=between('treeDone','theorem');tr=between('treeRemaining','/--');op=between('openClasses','/--')
assert len(done)==len(set(done)) and set(done)<=ex and td|tr|op==side and len(td)+len(tr)+len(op)==len(side)
print('Lean exclusions named',len(done),'exRemaining',len(ex-set(done)),'tree done/rem/open',len(td),len(tr),len(op))
lean=(repo/'lean/SqCheck/Boards.lean').read_text().split('def masterBoard : Board where')[1].split('/--')[0]
coords=[F(int(x),int(y)) for x,y in re.findall(r'⟨(\d+), (\d+)⟩',lean)]
assert coords==[L,F(board['rho'])]+[c for p in marks for c in p]
print('Master board agrees with Lean at all 60 coordinates, side and rho')
state=json.loads((repo/'records/STATE_AT_REFRESH.json').read_bytes())
for path,target in state['sha256'].items():
    data=(repo/path).read_bytes()
    raw=hashlib.sha256(data).hexdigest()
    if raw!=target:print('digest mismatch',path,'matches LF canonicalization',hashlib.sha256(data.replace(b'\r\n',b'\n')).hexdigest()==target)



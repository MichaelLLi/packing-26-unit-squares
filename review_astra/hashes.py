"""Join released producer digests to independent exclusion runs by class and proof counts."""
from collections import defaultdict, Counter
from pathlib import Path
import csv, io, itertools, json, re, zipfile
ROOT = Path(__file__).resolve().parent.parent / "sq26_repo"
def required(line, field):
    return re.search(r"(?:^| )"+field+r"=([^ ]+)",line)[1]
def num(line, field):
    return int(required(line,field))
def ids(line,field):
    return tuple(map(int,required(line,field).rstrip(",").split(",")))
def readcsv(name):
    with (ROOT/name).open(encoding="utf-8-sig", newline="") as f: return list(csv.DictReader(f))
def load(z,name):
    with z.open(name) as f:
        for line in f:
            if line.strip(): yield json.loads(line)
allreps=[q for q in itertools.combinations(range(30),4) if q<=tuple(29-i for i in q[::-1])]
def checkids(q, ix, used):
    assert allreps[ix]==q
    assert set(range(30))-set(q)==set(used) and len(used)==26
prod=defaultdict(set); independent=defaultdict(set); prodkeys=defaultdict(set)
def key(source,q,ix,steps,nodes,splits,leaves,pair):
    return (source,q,ix,steps,nodes,splits,leaves,pair)
totals=Counter()
with zipfile.ZipFile(ROOT/'records/producers_L0.zip') as z:
    for name in z.namelist():
        source="c1" if '/c1_records/' in name else "c4" if '/runs/' in name else "c5"
        for r in load(z,name):
            if not r['closed']:continue
            for t in r['tries']:
                if t.get('check')!='ACCEPT':continue
                q=tuple(r['U']); sha=t['sha256']; ix=r['idx']; line=t['checker']
                checkids(q,ix,ids(line,'used')); assert re.fullmatch('[a-f0-9]{64}',sha)
                assert t['result']=='EXCLUDED' and t['steps']==num(line,'cuts')
                splits=num(line,'splits'); leaves=num(line,'leaves')
                assert t['nodes']==2*splits+1 and t['leaves']==leaves==splits+1
                k=key(source,q,ix,t['steps'],t['nodes'],splits,leaves,num(line,'pair' if 'pair=' in line else 'r4'))
                prod[k].add(sha);prodkeys[q].add(sha);totals[source,'producer records']+=1
print('producer cases',len(prodkeys),'run keys',len(prod),'ambiguous within key',sum(len(v)!=1 for v in prod.values()))
with zipfile.ZipFile(ROOT/'records/independent_checker_L0.zip') as z:
    manifests={}
    for name in [n for n in z.namelist() if n.endswith('.csv')]:
        for r in csv.DictReader(io.TextIOWrapper(z.open(name),encoding='utf8')):
            manifests[tuple(int(r['u'+str(i)]) for i in range(1,5))]=r
    for name in [n for n in z.namelist() if n.endswith('.jsonl')]:
        src="c5" if name.startswith('e2/') else "c4" if name.startswith('e1/out/c4') else "c1"
        for r in load(z,name):
            assert r['verdict']=='ACCEPT' and r['sha_ok'] is True
            ix=r['class_id'] if src=='c5' else r['idx']; q=tuple(r['U']); l=r['line']
            checkids(q,ix,ids(l,'used'));assert q==ids(l,'U')
            cuts=num(l,'cuts');splits=num(l,'splits');leaves=num(l,'leaves');nodes=2*splits+1
            assert leaves==splits+1
            k=key(src,q,ix,cuts,nodes,splits,leaves,num(l,'r4'))
            if src=='c5':
                m=manifests[q];assert r['sha256']==m['expected_sha256'] and ix==int(m['class_id']) and r['bytes']==int(m['certificate_bytes']) and cuts==int(m['cuts']) and splits==r['splits_in_manifest'] and r['engine_result']=='EXCLUDED'
                if prod.get(k): assert r['sha256'] in prod[k]
            else: assert cuts==r['steps'] and nodes==r['nodes'] and r['engine']=='EXCLUDED'
            if len(prod.get(k,set()))!=1: totals[src,'unmatched keys']+=1
            independent[q].update(prod.get(k,set())); independent[q].update([r['sha256']] if src=='c5' else []);totals[src,'checker records']+=1
print('independently accepted cases without producer stream',len(set(independent)-set(prodkeys)), 'producer cases unconfirmed',len(set(prodkeys)-set(independent)))
print('run counts',dict(totals))
print('producer digest set agrees with checker for every case',prodkeys==independent)
rows=readcsv('data/cases_28107_5000.csv');counts=Counter();per_blank=Counter(); d0=0
assert len(rows)==len(independent)==13704
for r in rows:
    q=tuple(int(r['u'+str(i)]) for i in range(1,5)); hashval=r['certificate_sha256']; count=len(independent[q])
    # A positive match supplies a recorded digest.
    if hashval and hashval not in independent[q]: totals['published digest lacks matched pair','cases']+=1
    counts['nonblank' if hashval else 'blank',count]+=1
    if not hashval:
        d0+=1
status={tuple(map(int,r['cls'].split())):r for r in readcsv('data/cases_28107_5000_status.csv')}
assert set(status)==set(allreps) and {q for q,r in status.items() if r['group']=='excluded'}==set(independent)
chosen=defaultdict(list)
for k,hashes in prod.items():
    src,q,ix,cuts,nodes,splits,leaves,pair=k
    if status[q]['exclusion_source']==src and int(status[q]['exclusion_splits'])==splits:
        chosen[q].extend(hashes)
for r in rows:
    q=tuple(int(r['u'+str(i)]) for i in range(1,5))
    if not r['certificate_sha256']:per_blank[status[q]['exclusion_source'],len(set(chosen[q]))]+=1
print('digests lacking matched pair', totals['published digest lacks matched pair','cases']);print('CSV digest multiplicities across producer streams',dict(counts))
print('missing CSV digests grouped by status source, matched digest count',dict(per_blank))
print('CSV hashes matching the designated primary status source',sum(r['certificate_sha256'] in chosen[tuple(int(r['u'+str(i)]) for i in range(1,5))] for r in rows if r['certificate_sha256']))
for q in [(5,13,14,22),(7,15,16,19)]:
    assert q not in independent and q not in prodkeys
    trees=[r for r in readcsv('recheck/trees_e1check2.csv') if tuple(map(int,re.findall(r'\d+',r['cls'])))==q]
    assert all(r['e1check2']=='ACCEPT' for r in trees)
    print('side case',q,'tree count',len(trees),'H total',sum(int(r['H_leaves']) for r in trees),'grids',dict(Counter(r['K'] for r in trees)),'producer digest flag',dict(Counter(r['sha_in_producer_record'] for r in trees)),'statements',len({(r['corner'],r['group']) for r in trees}))



# These original job manifests are a read-only external cross-check. Leave the
# default command self-contained within the release; pass --recover to join them.
import sys
if '--recover' in sys.argv:
    original=ROOT.parent/'sq26/e2_recheck/grid/e1/lists'
    outdir=Path(__file__).resolve().parent
    manifests={}
    for src,name in [('c1','mL0_full.json'),('c4','c4_full.json')]:
        raw=json.loads((original/name).read_bytes())
        entries={}
        for m in raw:
            q=tuple(m['U']); checkids(q,m['idx'],tuple(map(int,m['c1used'].rstrip(',').split(','))))
            assert m['c1check']=='ACCEPT' and re.fullmatch('[0-9a-f]{64}',m['sha256'])
            assert q not in entries;entries[q]=m
        manifests[src]=entries
    observed=defaultdict(set)
    with zipfile.ZipFile(ROOT/'records/independent_checker_L0.zip') as z:
        for n in z.namelist():
            if not n.startswith('e1/out/'):continue
            src='c4' if '/c4L0' in n else 'c1'
            for r in load(z,n):
                q=tuple(r['U']);m=manifests[src][q]
                assert r['sha_ok'] and r['verdict']=='ACCEPT'
                assert r['idx']==m['idx'] and r['steps']==m['steps'] and r['level']==m['level']
                assert required(r['line'],'used')==m['c1used']
                k=key(src,q,r['idx'],r['steps'],r['nodes'],num(r['line'],'splits'),num(r['line'],'leaves'),num(r['line'],'r4'))
                if k in prod:assert m['sha256'] in prod[k]
                observed[src].add(q)
    assert all(qs==set(manifests[src]) for src,qs in observed.items())
    missing=[(tuple(int(r['u'+str(i)]) for i in range(1,5)),r) for r in rows if not r['certificate_sha256']]
    with (outdir/'recovered_master_hashes.csv').open('w',encoding='utf8',newline='') as f:
        writer=csv.writer(f);writer.writerow(['u1','u2','u3','u4','expected_sha256','index','level','cuts','source'])
        for q,r in missing:
            src=status[q]['exclusion_source'];m=manifests[src][q];assert q in observed[src]
            writer.writerow([*q,m['sha256'],m['idx'],m['level'],m['steps'],'sq26/e2_recheck/grid/e1/lists/mL0_full.json'])
    print('External job lists matched all',len(observed['c1']),'c1 and',len(observed['c4']),'c4 runs. Recovered',len(missing),'missing expected digests.')


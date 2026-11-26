"""Finite cover on actual half-angle rationals and parallel half-plane thresholds."""
from leaves import repo, here, specification, F, json, csv, re, gridhash
from collections import defaultdict
from math import gcd
from functools import lru_cache
def footprint(row):
    j=specification(row['source'],row['spec']);grid=j['grid']
    bands=defaultdict(list);planes=defaultdict(list)
    for line in filter(None,row['restriction_lines'].split('; ')):
        kind,*raw=line.split();i,*v=map(int,raw);m=j['tiles'][i]
        if kind=='RBINS':
            l,h=v;assert 0<=l<=h<len(grid)-1
            bands['bin',m].append((F(*grid[l]),F(*grid[h+1])))
        else:
            assert kind=='RHALF';a,b,c=v;d=gcd(a,b);assert d>0
            sign=1 if a>0 or (a==0 and b>0) else -1
            planes['line',m,sign*a//d,sign*b//d].append((sign,F(sign*c,1024*d)))
    return bands,planes
def cover(rows):
    tests=[];cuts=defaultdict(set);kinds=defaultdict(lambda:[0]*8);ex=0
    for i,row in enumerate(rows):
        bands,planes=footprint(row);tests.append((bands,planes));bit=1<<i
        for a,r in bands.items():
            cuts[a].update([F(0),F(1)])
            for lo,hi in r:cuts[a].update([lo,hi])
        for a,r in planes.items():cuts[a].update(v for _,v in r)
        if int(row['H_leaves'])==0:ex|=bit
        else:kinds[row['pattern']][2*int(row['corner'])+int(row['group'])-1]|=bit
    masks=[]
    for axis,ends in sorted(cuts.items()):
        edges=sorted(ends);coords=edges+[(x+y)/2 for x,y in zip(edges,edges[1:])]
        if axis[0]=='line':coords += [edges[0]-1,edges[-1]+1]
        options=set()
        for x in coords:
            mask=0
            for i,(bands,planes) in enumerate(tests):
                if axis[0]=='bin':ok=axis not in bands or any(lo<=x<=hi for lo,hi in bands[axis])
                else:ok=all(sign*(x-v)<=0 for sign,v in planes.get(axis,[]))
                if ok:mask|=1<<i
            options.add(mask)
        # Retain minimal sets of admitted trees. Coverage is monotone in that set.
        masks.append([a for a in options if not any(b!=a and b&a==b for b in options)])
    @lru_cache(None)
    def visit(depth,mask):
        if not (mask&ex or any(all(mask&group for group in gs) for gs in kinds.values())):return False
        if depth==len(masks):return True
        return all(visit(depth+1,mask & x) for x in masks[depth])
    return visit(0,(1<<len(rows))-1),len(masks)
def main():
    rows=list(csv.DictReader((repo/'recheck/trees_e1check2.csv').open()))
    verdicts={(r['source'],r['file']):r for r in json.loads((here/'leaf_results.json').read_bytes())}
    classes=defaultdict(list)
    for r in rows:
        v=verdicts[r['source'],r['chk']]
        if v['proved']==v['h'] and v['sha']==r['cert_sha256']:classes[tuple(v['cls'])].append(r)
    sides={tuple(map(int,r['cls'].split())) for r in csv.DictReader((repo/'data/cases_28107_5000_status.csv').open()) if r['group']=='trees'}
    full={q:cover(classes[q])[0] for q in sorted(sides)}
    stripped={q:cover([r for r in classes[q] if not r['note']])[0] for q in sorted(sides)}
    print('51-case cover',sum(full.values()),'uncovered', [q for q in full if not full[q]])
    print('without seven inferential file labels:',sum(stripped.values()),'uncovered',[q for q in stripped if not stripped[q]])
    data=json.loads((repo/'open_case/forced/classes_h1.json').read_bytes())
    for record in data:
        q=tuple(record['unassigned']);eligible=[]
        for p in record['pieces']:
            pattern=p['h']+p['role_mark'];labels=[(sel,d,p['restriction_lines']) for sel,d in p['trees_detail'].items()]
            for sp in p.get('statement_pieces',[]):
                labels += [(sp['sel'],d,d['lines']) for d in sp['detail'].values()]
            for sel,d,rlines in labels:
                if not d.get('proved'):continue
                rs=[r for r in classes[q] if r['source']=='h1' and r['cert_sha256']==d['cert_sha256'] and r['chk']==d['tag']+'.chk' and r['corner']+','+r['group']==sel and list(map(int,re.findall(r'\d+',r['pattern'])))==pattern and list(filter(None,r['restriction_lines'].split('; ')))==rlines]
                assert len(rs)==1,(q,d['tag']);r=rs[0]
                # Count missing header records separately.
                if p['kind']=='exclusion':assert int(r['H_leaves'])==0
                eligible.append(r)
        print('producer-labelled only',q,len(eligible),cover(eligible),'archived headers only',cover([r for r in eligible if verdicts['h1',r['chk']]['header']]))
    base=specification('h1','c7_15_16_19_h1A_n6.json')['grid']
    for suffix,windows in [('bw',[(0,20),(64,105),(164,205),(249,269)]),('by',[(0,20),(140,225),(249,269)])]:
        j=specification('h1',('c5_13_14_22' if suffix=='bw' else 'c7_15_16_19')+'_h1A_'+suffix+'.json')
        actual=[F(*v) for v in j['grid']]; rebuilt=[]
        for i,(a,b) in enumerate(zip(base,base[1:])):
            factor=3 if any(l<=i<=h for l,h in windows) else 1
            lo,hi=F(*a),F(*b);rebuilt.extend(lo+(hi-lo)*k/factor for k in range(factor))
        assert rebuilt+[F(1)]==actual
        print(suffix,'breakpoints',len(actual),'hash',gridhash(j['grid']))
if __name__=='__main__':main()


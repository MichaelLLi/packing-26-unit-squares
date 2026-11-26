"""Apply the two-level PIECES_SPEC rule literally, normalizing every range first."""
from pieces import *
def box(r):
    bands,planes=footprint(r);out={}
    for key,spans in bands.items():
        intervals=[]
        for lo,hi in sorted(spans):
            if intervals and intervals[-1][1]>=lo:intervals[-1]=(intervals[-1][0],max(hi,intervals[-1][1]))
            else:intervals.append((lo,hi))
        out[key]=intervals
    return out,planes
def main():
    status={(x['source'],x['file']):x for x in json.loads((here/'leaf_results.json').read_bytes())}
    rows={(r['source'],r['chk']):r for r in csv.DictReader((repo/'recheck/trees_e1check2.csv').open())}
    data=json.loads((repo/'open_case/forced/classes_h1.json').read_bytes())
    for record in data:
        q=record['unassigned']
        def check(archive_only):
            closed=[]
            for piece in record['pieces']:
                cls=dict(source='h1',spec=piece['problem']+'.json',restriction_lines='; '.join(piece['restriction_lines']),H_leaves='0')
                group_rows=defaultdict(list)
                labelled=[(sel,d,piece['restriction_lines']) for sel,d in piece['trees_detail'].items()]
                for sp in piece.get('statement_pieces',[]):
                    labelled.extend((sp['sel'],d,d['lines']) for d in sp['detail'].values())
                for sel,d,restr in labelled:
                    if not d.get('proved'):continue
                    r=rows['h1',d['tag']+'.chk'];v=status['h1',r['chk']]
                    assert v['cls']==q and v['sha']==r['cert_sha256']==d['cert_sha256'] and v['proved']==v['h']
                    assert r['corner']+','+r['group']==sel and list(map(int,re.findall(r'\d+',r['pattern'])))==piece['h']+piece['role_mark']
                    assert r['restriction_lines']=='; '.join(restr)
                    if archive_only and not v['header']:continue
                    group_rows[sel].append(r)
                if piece['kind']=='exclusion':
                    ok=any(int(r['H_leaves'])==0 and box(r)==box(cls) for rs in group_rows.values() for r in rs)
                else:
                    ok=True
                    for k in range(4):
                        for g in (1,2):
                            rs=group_rows[f'{k},{g}']
                            if not cls['restriction_lines']:
                                ok &= cover([dict(r,H_leaves='0') for r in rs])[0]
                            else:ok &= any(box(r)==box(cls) for r in rs)
                if ok:closed.append(cls)
            return cover(closed)[0]
        print(tuple(q),'semantic two-level cover',check(False),'archived header subset',check(True))
if __name__=='__main__':main()

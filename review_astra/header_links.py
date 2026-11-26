"""Read the saved bytes only for the missing Part 2 header records."""
from leaves import *
def main():
    with (repo/'recheck/trees_e1check2.csv').open() as f:
        rows={r['chk']:r for r in csv.DictReader(f) if r['source']=='h1'}
    with zipfile.ZipFile(repo/'records/trees_L0.zip') as z:
        manifest=json.loads((repo/'recheck/chk_e2_manifest.json').read_bytes())
        counts=Counter();absent=[]
        for m in manifest:
            name='e2/'+m['source']+'/chk_e1/'+m['file']
            if name not in z.namelist():absent.append(m['file']);continue
            b=z.read(name);ok=digest(b)==m['chk_sha256'];counts[m['source'],ok]+=1
            assert digest(b'\n'.join(b.splitlines()[:-1]))==m['leaf_blocks_sha256']
            if not ok:
                raw=(original/'e1_checker/chk_e1'/m['file']).read_bytes()
                assert digest(raw)==m['chk_sha256']
                assert b.splitlines()[:-1]==raw.splitlines()[:-1]
                assert b.splitlines()[-1].split(b' U=')[-1]==raw.splitlines()[-1].split(b' U=')[-1]
        print('full-file digests of shipped domains',counts,'omitted',absent)
    fpath=original/'h1_open_piece/forced'
    local=json.loads((fpath/'local_fheaders.json').read_bytes())
    results=json.loads((here/'leaf_results.json').read_bytes())
    missing=[v['file'] for v in results if v['source']=='h1' and not v['header'] and '_h1' in v['file']]
    board=json.loads((repo/'data/boards.json').read_bytes())['28107_5000']
    for n in sorted(missing):
        name=n.replace('.chk','.cert');r=rows[n];j=specification('h1',r['spec']);path=fpath/'certs'/name
        if not path.is_file():
            found=list(fpath.glob('certs*/'+name))
            assert len(found)==1,(name,found)
            path=found[0]
        h=hashlib.sha256();header=[]
        with path.open('rb') as f:
            while True:
                l=f.readline();assert l;h.update(l)
                if l.strip()==b'PROOF':break
                if l.strip():header.append(l.decode().strip())
            for chunk in iter(lambda:f.read(1024*1024),b''):h.update(chunk)
        head=iter(header)
        assert next(head)=='L '+board['side'] and next(head)=='RHO '+board['rho'] and next(head)=='MARKS 30'
        assert [next(head).split() for _ in range(30)]==board['marks']
        assert next(head)=='GRID '+str(len(j['grid']))
        assert [list(map(int,next(head).split())) for _ in j['grid']]==j['grid']
        for k in ('TILES','ASSIGNED'):assert next(head).split()==[k,'26']+list(map(str,j['tiles']))
        assert list(head)==r['restriction_lines'].split('; ')
        assert h.hexdigest()==r['cert_sha256']==local[name]['sha256']
        print('linked bytes',name,path.stat().st_size,h.hexdigest())
if __name__=='__main__':main()

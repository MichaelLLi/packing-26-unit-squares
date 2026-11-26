"""cert_headers.py -- header facts of certificate files (agent h1): SHA-256 of the file, the lines L, RHO, TILES, ASSIGNED,
RBINS, RHALF as written, the number of marks and the SHA-256 of the MARKS and GRID blocks.  Usage: python cert_headers.py OUT.json FILE..."""
import hashlib, json, os, sys
out = {}
for path in sys.argv[2:]:
    h = hashlib.sha256(); lines = []
    with open(path, 'rb') as f:
        for raw in f:
            h.update(raw)
            if len(lines) < 100000 and not lines[-1:] == ['PROOF']:
                lines.append(raw.decode().rstrip('\r\n'))
    hdr = lines[:lines.index('PROOF')]
    d = dict(sha256=h.hexdigest(), L=[l for l in hdr if l.startswith('L ')], RHO=[l for l in hdr if l.startswith('RHO ')],
             TILES=[l for l in hdr if l.startswith('TILES ')], ASSIGNED=[l for l in hdr if l.startswith('ASSIGNED ')],
             restriction_lines=[l for l in hdr if l.startswith(('RBINS', 'RHALF'))])
    im = [i for i, l in enumerate(hdr) if l.startswith('MARKS ')][0]; nm = int(hdr[im].split()[1])
    ig = [i for i, l in enumerate(hdr) if l.startswith('GRID ')][0]; ng = int(hdr[ig].split()[1])
    d['marks_sha256'] = hashlib.sha256('\n'.join(hdr[im + 1:im + 1 + nm]).encode()).hexdigest(); d['n_marks'] = nm
    d['grid_sha256'] = hashlib.sha256('\n'.join(hdr[ig + 1:ig + 1 + ng]).encode()).hexdigest(); d['n_grid'] = ng
    out[os.path.basename(path)] = d
json.dump(out, open(sys.argv[1], 'w'), indent=1)
print(len(out), 'certificates')

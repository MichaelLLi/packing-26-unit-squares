# move the stored addresses of a compiled Lean module from one base address to another; the SHA-256 decides
import sys, struct, hashlib
import array
src, dst, new = sys.argv[1], sys.argv[2], int(sys.argv[3], 16)
b = bytearray(open(src, 'rb').read())
print('source sha256', hashlib.sha256(b).hexdigest(), len(b))
old = struct.unpack_from('<Q', b, 80)[0]
print('base in header', hex(old))
a = array.array('Q'); n8 = len(b) // 8 * 8; a.frombytes(bytes(b[:n8]))
k = 0
for i, w in enumerate(a):
    if old <= w < old + len(b): a[i] = w - old + new; k += 1
out = a.tobytes() + bytes(b[n8:])
print('words moved', k, 'new sha256', hashlib.sha256(out).hexdigest())
open(dst, 'wb').write(out)

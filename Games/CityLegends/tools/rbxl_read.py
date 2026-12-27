"""Questions about the game answered from a saved place file, without Studio (read only, about 15 s).
   python tools/rbxl_read.py <file.rbxl> <Class> <Property> [text in the path]     e.g. … build/rescue/rescue_27dec_1954.rbxl MeshPart DoubleSided nisun_r34
(In the file a part's size is called "size".) Prints how often each value occurs and the first twenty paths. Knows text, yes/no, numbers, enums, sizes, colours and places (CFrame). From Python: read(file, cls, {props}) -> list of dicts."""
import struct, sys, collections, numpy as np

def blocks(path):
    import lz4.block, zstandard
    f = open(path, "rb"); f.seek(32)
    while True:
        h = f.read(16)
        if len(h) < 16: return
        t, c, u, _ = struct.unpack("<4sIII", h); d = f.read(c or u)
        if c: d = zstandard.ZstdDecompressor().decompress(d, max_output_size=u) if d[:4] == b"\x28\xb5\x2f\xfd" else lz4.block.decompress(d, uncompressed_size=u)
        yield t[:4], d
        if t == b"END\0": return

def weave(d, n): return np.frombuffer(d, "u1", n*4).reshape(4, n).T.copy().view(">u4").ravel()
def whole(d, n): v = weave(d, n).astype("i8"); return (v >> 1)^-(v & 1)
def real(d, n): v = weave(d, n).astype("u4"); return ((v >> 1)|(v << 31)).astype("u4").view("f4")
def text(d, o): n = struct.unpack_from("<I", d, o)[0]; return d[o+4:o+4+n], o+4+n

def read(path, cls, props):
    kinds, ids, name, val, par = {}, {}, {}, {}, None
    for t, d in blocks(path):
        if t == b"INST":
            k = struct.unpack_from("<I", d, 0)[0]; c, o = text(d, 4); n = struct.unpack_from("<I", d, o+1)[0]; kinds[k] = c.decode(); ids[k] = np.cumsum(whole(d[o+5:], n))
        elif t == b"PROP":
            k = struct.unpack_from("<I", d, 0)[0]; p, o = text(d, 4); p = p.decode(); n = len(ids[k])
            if p != "Name" and not (kinds[k] == cls and p in props): continue
            ty, b = d[o], d[o+1:]; v = None
            if ty == 1:
                v, q = [], 0
                for _ in range(n): s, q = text(b, q); v.append(s.decode("utf-8", "replace"))
            elif ty == 2: v = [bool(x) for x in b[:n]]
            elif ty == 3: v = whole(b, n).tolist()
            elif ty == 4: v = real(b, n).tolist()
            elif ty == 0x12: v = weave(b, n).tolist()
            elif ty == 0x0E: v = np.stack([real(b[4*n*j:], n) for j in range(3)], 1).tolist()  # three numbers (sizes)
            elif ty == 0x1A: v = np.frombuffer(b, "u1", 3*n).reshape(3, n).T.tolist()  # colour
            elif ty == 0x22:  # mesh and picture ids: first the kind of each (1 = a web id), then the ids in order
                src = whole(b, n).tolist(); m = struct.unpack_from("<I", b, 4*n)[0]; q, u = 4*n+4, []
                for _ in range(m): x, q = text(b, q); u.append(x.decode("utf-8", "replace"))
                it = iter(u); v = [next(it) if k_ == 1 else "" for k_ in src]
            elif ty == 0x10:  # places: only turned ones store their turn, the 24 straight ones a number (kept as that number)
                q, turn = 0, []
                for _ in range(n):
                    q += 1; turn.append(b[q-1])
                    if b[q-1] == 0: turn[-1] = np.frombuffer(b, "<f4", 9, q).tolist(); q += 36
                xyz = np.stack([real(b[q+4*n*j:], n) for j in range(3)], 1).tolist(); v = list(zip(xyz, turn))
            else: v = ["type %d" % ty]*n
            if p == "Name": name.update(zip(ids[k].tolist(), v))
            if kinds[k] == cls and p in props: val[p] = v
        elif t == b"PRNT":
            n = struct.unpack_from("<I", d, 1)[0]; par = dict(zip(np.cumsum(whole(d[5:], n)).tolist(), np.cumsum(whole(d[5+4*n:], n)).tolist()))
    out = []
    for k, c in kinds.items():
        if c != cls: continue
        for i, r in enumerate(ids[k].tolist()):
            w, x = [], r
            while x in name and len(w) < 30: w.append(name[x]); x = par.get(x, -1)
            out.append(dict({p: val[p][i] for p in val}, path="/".join(reversed(w))))
    return out

if __name__ == "__main__":
    R = [r for r in read(sys.argv[1], sys.argv[2], {sys.argv[3]}) if len(sys.argv) < 5 or sys.argv[4] in r["path"]]
    print(len(R), "found", collections.Counter(str(r.get(sys.argv[3], "not in the file")) for r in R).most_common(12))
    for r in R[:20]: print(r.get(sys.argv[3]), r["path"])

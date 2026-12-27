"""Reads .fbx and .glb without Blender (for carfix.py): meshes as triangles in the file's own world space, with normals, uv, material name, colour and picture."""
import time
import json, math, os, re, struct, subprocess, sys, zlib
import numpy as np


# ------------------------------------------------------------------ fbx
def _nodes(path):
    b = open(path, "rb").read(); ver = struct.unpack("<I", b[23:27])[0]; big = ver >= 7500
    one = {"Y": "<h", "C": "<?", "I": "<i", "F": "<f", "D": "<d", "L": "<q"}; arr = {"f": "<f4", "d": "<f8", "l": "<i8", "i": "<i4", "b": "?"}
    def node(o):
        h = "<QQQ" if big else "<III"; s = struct.calcsize(h); end, n, pl = struct.unpack(h, b[o:o+s]); o += s
        if end == 0: return None, o+1
        nl = b[o]; name = b[o+1:o+1+nl].decode(); o += 1+nl; P = []; e = o+pl
        for _ in range(n):
            t = chr(b[o]); o += 1
            if t in one: s = struct.calcsize(one[t]); P.append(struct.unpack(one[t], b[o:o+s])[0]); o += s
            elif t in arr:
                c, enc, cl = struct.unpack("<III", b[o:o+12]); o += 12; d = b[o:o+cl]; o += cl
                P.append(np.frombuffer(zlib.decompress(d) if enc else d, arr[t]))
            else: l = struct.unpack("<I", b[o:o+4])[0]; o += 4; P.append(b[o:o+l]); o += l
        K = []; o = e
        while o < end:
            k, o = node(o)
            if k is None: break
            K.append(k)
        return (name, P, K), end
    o = 27; R = {}
    while True:
        k, o = node(o)
        if k is None: return R
        R[k[0]] = k


def _kid(n, name): return next((k for k in n[2] if k[0] == name), None)
def _name(p): return p.split(b"\0")[0].decode("utf8", "replace")
def _props(n):
    p = _kid(n, "Properties70"); return {c[1][0].decode(): c[1][4:] for c in p[2]} if p else {}


def _T(v): m = np.eye(4); m[:3, 3] = v; return m
def _R(v):
    x, y, z = (math.radians(a) for a in v); cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z); m = np.eye(4)
    m[:3, :3] = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])@np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])@np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]); return m


def _layer(o, layer, val, ix, corners, polyof, J):
    """a layer's value per polygon corner"""
    l = _kid(o, layer)
    if l is None: return None
    v = np.asarray(_kid(l, val)[1][0], float); w = 2 if val == "UV" else 3; v = v.reshape(-1, w); how = _kid(l, "MappingInformationType")[1][0]; i = _kid(l, ix)
    k = {b"ByPolygonVertex": np.arange(corners), b"ByVertice": J, b"ByVertex": J, b"ByPolygon": polyof}.get(how, np.zeros(corners, int))
    if i is not None and len(i[1]): k = np.asarray(i[1][0])[k]
    return v[k]


def fbx(path, only=None):
    """-> [dict(name, chain (own name first, top last), p (n,3,3), n, uv, mat (n), mats [(name, colour, picture path)])]; only = f(chain) says which to read"""
    R = _nodes(path); D = os.path.dirname(path); mo, ge, ma, tx = {}, {}, {}, {}
    for o in R["Objects"][2]:
        u = o[1][0]
        if o[0] == "Model": mo[u] = o
        elif o[0] == "Geometry": ge[u] = o
        elif o[0] == "Material": ma[u] = o
        elif o[0] == "Texture": tx[u] = o
    par, geo, mt, tof = {}, {}, {}, {}
    for c in R["Connections"][2]:
        a, b = c[1][1], c[1][2]
        if a in mo and b in mo: par[a] = b
        elif a in ge and b in mo: geo[b] = a
        elif a in ma and b in mo: mt.setdefault(b, []).append(a)
        elif a in tx and b in ma: tof.setdefault(b, {})[c[1][3].decode() if len(c[1]) > 3 else ""] = a
    P = {u: _props(o) for u, o in mo.items()}; memo = {}
    def local(m):
        g = lambda n, d=(0, 0, 0): [float(x) for x in P[m].get(n, d)]; pv, sp = g("RotationPivot"), g("ScalingPivot")
        return _T(g("Lcl Translation"))@_T(g("RotationOffset"))@_T(pv)@_R(g("PreRotation"))@_R(g("Lcl Rotation"))@np.linalg.inv(_R(g("PostRotation")))@np.linalg.inv(_T(pv))@_T(g("ScalingOffset"))@_T(sp)@np.diag(g("Lcl Scaling", (1, 1, 1))+[1.])@np.linalg.inv(_T(sp))
    def world(m):
        if m not in memo: memo[m] = (world(par[m]) if m in par else np.eye(4))@local(m)
        return memo[m]
    def pic(m):
        t = tof.get(m, {}); t = t.get("DiffuseColor") or (next(iter(t.values())) if t else None)
        if t is None: return None
        f = _kid(tx[t], "RelativeFilename") or _kid(tx[t], "FileName"); n = os.path.basename(f[1][0].decode("utf8", "replace").replace("\\", "/")); q = os.path.splitext(path)[0]+".fbm/"+n; z = ROOT+"imports/new_cars/"+os.path.basename(path)[:-4]+".fbm/"+n  # (a copy of the file elsewhere: its pictures are still there)
        return next((x for x in (q, os.path.splitext(q)[0], os.path.join(D, n), z) if os.path.isfile(x)), None)
    out = []
    for m, g in geo.items():
        ch = [_name(mo[m][1][1])]; q = m
        while q in par: q = par[q]; ch.append(_name(mo[q][1][1]))
        if only and not only(ch): continue
        o = ge[g]; v = _kid(o, "Vertices")
        if v is None: continue
        V = np.asarray(v[1][0], float).reshape(-1, 3); I = np.asarray(_kid(o, "PolygonVertexIndex")[1][0]).astype(int); J = np.where(I < 0, -I-1, I); end = np.where(I < 0)[0]; st = np.r_[0, end[:-1]+1]; n = end-st+1; po = np.repeat(np.arange(len(n)), n)
        gg = lambda k, d: [float(x) for x in P[m].get(k, d)]; M = world(m)@_T(gg("GeometricTranslation", (0, 0, 0)))@_R(gg("GeometricRotation", (0, 0, 0)))@np.diag(gg("GeometricScaling", (1, 1, 1))+[1.])
        W = (np.c_[V, np.ones(len(V))]@M.T)[:, :3]; uv = _layer(o, "LayerElementUV", "UV", "UVIndex", len(I), po, J); no = _layer(o, "LayerElementNormal", "Normals", "NormalsIndex", len(I), po, J)
        l = _kid(o, "LayerElementMaterial"); mi = np.asarray(_kid(l, "Materials")[1][0]).astype(int) if l else np.zeros(1, int); T, K = [], []
        for k in range(1, int(n.max())-1): s = np.where(n > k+1)[0]; T.append(np.c_[st[s], st[s]+k, st[s]+k+1]); K.append(s)
        T, K = np.concatenate(T), np.concatenate(K); p = W[J[T]]
        if np.linalg.det(M[:3, :3]) < 0: p = p[:, ::-1]; T = T[:, ::-1]
        nn = None
        if no is not None: nn = no[T]@np.linalg.inv(M[:3, :3]); nn = nn/np.maximum(np.linalg.norm(nn, axis=2, keepdims=True), 1e-12)
        mats = [(_name(ma[x][1][1]), [float(z) for z in _props(ma[x]).get("DiffuseColor", (.8, .8, .8))][:3], pic(x)) for x in mt.get(m, [])] or [("", [.8]*3, None)]
        out.append(dict(name=ch[0], chain=ch, p=p, n=nn, uv=uv[T] if uv is not None else np.zeros((len(T), 3, 2)), mat=np.minimum(mi[K] if len(mi) == len(n) else np.zeros(len(K), int)+mi[0], len(mats)-1), mats=mats))
    return out


# ------------------------------------------------------------------ glb
_CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; _NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def glb(path, picdir):
    """the same list for a .glb; its pictures are written to picdir once"""
    b = open(path, "rb").read(); jl = struct.unpack("<I", b[12:16])[0]; J = json.loads(b[20:20+jl]); B = memoryview(b)[28+jl:]; memo = {}
    def acc(i):
        if i in memo: return memo[i]
        a = J["accessors"][i]; v = J["bufferViews"][a["bufferView"]]; t = np.dtype(_CT[a["componentType"]]); n = _NC[a["type"]]; w = n*t.itemsize; st = v.get("byteStride", 0) or w; o = v.get("byteOffset", 0)+a.get("byteOffset", 0)
        r = np.frombuffer(B, np.uint8, (a["count"]-1)*st+w, o); x = np.lib.stride_tricks.as_strided(r, (a["count"], w), (st, 1)).copy().view(t).reshape(-1, n)
        memo[i] = x.astype(np.float32)/np.iinfo(t).max if a.get("normalized") else x; return memo[i]
    def image(t):
        s = J["textures"][t["index"]]; s = s.get("source", next(iter(s.get("extensions", {}).values()), {}).get("source")); f = "%s/%d.img" % (picdir, s)
        if not os.path.exists(f):
            os.makedirs(picdir, exist_ok=True); v = J["bufferViews"][J["images"][s]["bufferView"]]; o = v.get("byteOffset", 0); open(f, "wb").write(B[o:o+v["byteLength"]])
        return f
    def mat(i):
        m = J["materials"][i]; q = m.get("pbrMetallicRoughness", {}); s = m.get("extensions", {}).get("KHR_materials_pbrSpecularGlossiness", {}); t = q.get("baseColorTexture") or s.get("diffuseTexture") or (m.get("emissiveTexture") if not q.get("baseColorFactor") else None)
        c = np.array((q.get("baseColorFactor") or s.get("diffuseFactor") or [1, 1, 1] if t else q.get("baseColorFactor") or s.get("diffuseFactor") or [.8]*3)[:3], float); return m.get("name", ""), [float(x) for x in np.where(c < .0031308, c*12.92, 1.055*np.maximum(c, 1e-9)**(1/2.4)-.055)], image(t) if t else None
    MT = [mat(i) for i in range(len(J.get("materials", [])))]; out = []
    def tf(n):
        if "matrix" in n: return np.array(n["matrix"], float).reshape(4, 4).T
        m = np.eye(4); x, y, z, w = n.get("rotation", (0, 0, 0, 1)); m[:3, :3] = np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])@np.diag(n.get("scale", (1, 1, 1))); m[:3, 3] = n.get("translation", (0, 0, 0)); return m
    def walk(i, M, ch):
        n = J["nodes"][i]; M = M@tf(n); ch = [n.get("name", "")]+ch
        for q in J["meshes"][n["mesh"]]["primitives"] if "mesh" in n else ():
            if q.get("mode", 4) != 4: continue
            A = q["attributes"]; V = acc(A["POSITION"]).astype(float); T = acc(q["indices"]).reshape(-1, 3).astype(int) if "indices" in q else np.arange(len(V)//3*3).reshape(-1, 3); W = V@M[:3, :3].T+M[:3, 3]
            if np.linalg.det(M[:3, :3]) < 0: T = T[:, ::-1]
            nn = None
            if "NORMAL" in A: nn = acc(A["NORMAL"]).astype(float)@np.linalg.inv(M[:3, :3]); nn = (nn/np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12))[T]
            uv = acc(A["TEXCOORD_0"]).astype(float)*[1, -1]+[0, 1] if "TEXCOORD_0" in A else np.zeros((len(V), 2))
            out.append(dict(name=ch[0], chain=ch, p=W[T], n=nn, uv=uv[T], mat=np.zeros(len(T), int), mats=[MT[q["material"]] if "material" in q else ("", [.8]*3, None)], vc="COLOR_0" in A))
        for c in n.get("children", ()): walk(c, M, ch)
    for r in J["scenes"][J.get("scene", 0)]["nodes"]: walk(r, np.eye(4), [])
    return out


# ------------------------------------------------------------------ a car as it is in the game, from its source files
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))+"/"
SOURCES = ROOT+"tools/cars/carfix/sources.json"  # car id -> its .fbx files and .glb; changed = parts with another mesh since build/repair/parts was written (27 Dec 19:29)
source = lambda cid: json.load(open(SOURCES, encoding="utf-8"))[cid]
_base = lambda n: re.sub(r"[._]\d{3}$", "", re.sub(r"^D[LR]\d?__", "", n))
_turns = [np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]]).round()@b for b in (np.eye(3), np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float)) for a in (0, math.pi/2, math.pi, -math.pi/2)]


def parts(cid, exact=True):
    """build/repair/parts/<id>.txt -> model name, [dict]; places and sizes exact where build/repair/exact.json (tools/cars/exact_boxes.py) knows them"""
    L = open(ROOT+"build/repair/parts/%s.txt" % cid, encoding="utf-8").read().split("\n"); out = []
    for l in L[2:]:
        f = l.split("|")
        if len(f) >= 11: out.append(dict(name=f[0], folder=f[1], at=[float(x) for x in f[2].split(",")], size=[float(x) for x in f[3].split(",")], colour=[int(x) for x in f[4].split(",")], transparency=float(f[5]), material=f[6], variant=f[7], pictures=f[8], texture=f[9], mesh=f[10]))
    for j, b in (_exact().get(cid, {}) if exact else {}).items(): out[int(j)].update(at=b[:3], size=b[3:])
    return L[0].strip(), out


def _exact(J={}):
    f = ROOT+"build/repair/exact.json"
    if not J and os.path.exists(f): J.update(json.load(open(f))["cars"])
    return J


def islands(p, k=1500):
    """loose pieces, points on one 1/k grid point are one (Studio's tool: 1/1500 stud): number per face"""
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    _, v = np.unique(np.round(p.reshape(-1, 3)*k).astype(np.int64), axis=0, return_inverse=True); v = v.reshape(-1, 3); n = v.max()+1
    return np.unique(connected_components(coo_matrix((np.ones(len(v)*2), (np.r_[v[:, 0], v[:, 1]], np.r_[v[:, 1], v[:, 2]])), shape=(n, n)), directed=False)[1][v[:, 0]], return_inverse=True)[1]


def _fit(lo, hi, names, P, named, like=None):
    """turn, scale and move that put the most boxes (lo, hi in the file) on boxes of the game's parts; like = the turn to take when several fit equally well
    (28 Dec 2026: a file with a few symmetric parts fits front to back as well as back to front, and eleven parts stood the wrong way round)"""
    best = None; T = []; PN = [_base(p["name"]) for p in P]; PC = np.array([p["at"] for p in P]); PS = np.array([p["size"] for p in P]); big = PS.max(1) > .8
    for R in _turns:
        a, b = lo@R.T, hi@R.T; E = np.abs(b-a); C = (a+b)/2; Q = []
        for i, n in enumerate(names):
            j = np.where(big & (np.array([x == n for x in PN]) if named else True))[0]
            if E[i].max() <= 0 or not len(j): continue
            k = (PS[j]*E[i]).sum(1)/(E[i]**2).sum(); ok = (np.abs(E[i]*k[:, None]-PS[j]) < .02+.002*PS[j]).all(1); j, k = j[ok], k[ok]
            if len(j): Q.append(np.c_[k, PC[j]-C[i]*k[:, None], j, PS[j].max(1)])
        if not Q: continue
        A = np.concatenate(Q)
        for q in A[:3000]:
            ok = (np.abs(A[:, 0]/q[0]-1) < .006) & (np.abs(A[:, 1:4]-q[1:4]) < .06).all(1); w = A[ok, 5]; s = (len(set(A[ok, 4])), w.sum())
            if best is None or s > best[0]: best = (s, R, (A[ok, 0]*w).sum()/w.sum(), (A[ok, 1:4]*w[:, None]).sum(0)/w.sum())
            if not T or T[-1][1] is not R: T.append((s, R, (A[ok, 0]*w).sum()/w.sum(), (A[ok, 1:4]*w[:, None]).sum(0)/w.sum()))
            elif s > T[-1][0]: T[-1] = (s, R, (A[ok, 0]*w).sum()/w.sum(), (A[ok, 1:4]*w[:, None]).sum(0)/w.sum())
    tie = [t for t in T if t[0][0] == best[0][0] and t[0][1] > best[0][1]*.99]
    return next((t for t in tie if like is not None and np.allclose(t[1], like)), best)+(len(tie),) if best else None


def _put(m, R, k, o):
    m["p"] = m["p"]@R.T*k+o
    if m["n"] is not None: m["n"] = m["n"]@R.T
    return m


def _roles(cid):
    """glb material name -> what finish_car.py called the part (Body_<Role>), or None"""
    f = ROOT+"tools/logo_paint/%s.finish.json" % cid
    if not os.path.exists(f): return lambda n: None
    J = json.load(open(f, encoding="utf-8")); R = [(w, r if isinstance(r, str) else r[0]) for w, r in J.get("roles", {}).items()][::-1]; L = J.get("lens", [])
    def role(n):
        n = n.lower(); l = next((r for w, r in L if re.search(w, n)), None)
        return l or next((r for w, r in R if re.search(w, n)), None)
    return role


def _halves(c, ix, most=17000):
    if len(ix) <= most: return [ix]
    q = c[ix]; a = int(np.argmax(q.max(0)-q.min(0))); ix = ix[np.argsort(q[:, a], kind="stable")]; return _halves(c, ix[:len(ix)//2], most)+_halves(c, ix[len(ix)//2:], most)


def build(cid, say=print):
    S = source(cid); model, P = parts(cid); P = [p for p in P if p["name"] != "Hinge" and not p["name"].startswith("LampFx")]; have, rest, pics = {}, {}, {}
    box = lambda p: (np.array(p["at"])-np.array(p["size"])/2, np.array(p["at"])+np.array(p["size"])/2)
    files = []
    for f in S["fbx"]:
        own = os.path.basename(f).startswith(cid); M = fbx(ROOT+f, None if own else lambda ch: ch[-1] == cid)
        M = [m for m in M if "/Wheels" not in "/".join(m["chain"])]
        if M: files.append((f, M, *(lambda lo, hi: (lo, hi, _fit(lo, hi, [_base(m["name"]) for m in M], P, True)))(np.array([m["p"].min((0, 1)) for m in M]), np.array([m["p"].max((0, 1)) for m in M]))))
    sure = max((x for x in files if x[4] and x[4][4] == 1), key=lambda x: x[4][0], default=None)  # the file that says most clearly which way round the car stands
    for f, M, lo, hi, v in files:
        if v and v[4] > 1 and sure:
            v2 = _fit(lo, hi, [_base(m["name"]) for m in M], P, True, sure[4][1])
            if not np.allclose(v2[1], v[1]): say("  turned like", os.path.basename(sure[0])+":", os.path.basename(f), [m["name"] for m in M][:6])
            v = v2
        for m in M:
            if m["mats"][0][2]: pics.setdefault(_base(m["name"]), m["mats"][0])
        if not v: continue
        for m in M:
            _put(m, *v[1:4]); a, b = m["p"].min((0, 1)), m["p"].max((0, 1))
            for j, p in enumerate(P):
                l, h = box(p); e = max(np.abs(a-l).max(), np.abs(b-h).max()); right = _base(m["name"]) == _base(p["name"])
                if e < (.03 if right else .012) and (j not in have or (right and not have[j]["right"])): have[j] = dict(p=m["p"], n=m["n"], uv=m["uv"], mat=m["mats"][m["mat"][0]], src=os.path.basename(f), right=right)
        for m in M:  # a part the doors were cut out of later: the old part's faces inside the new box (after ALL parts are put in place)
            for j, p in enumerate(P):
                if j not in have and _base(p["name"]) == _base(m["name"]):
                    a, b = box(p); q = (m["p"].min(1) > a-.03).all(1) & (m["p"].max(1) < b+.03).all(1)
                    if q.sum() and q.sum() > rest.get(j, {"p": ()})["p"].__len__(): rest[j] = dict(p=m["p"][q], n=m["n"][q], uv=m["uv"][q], mat=m["mats"][m["mat"][0]], src="cut", right=True)
    if not S.get("glb"): have.update({j: m for j, m in rest.items() if j not in have})
    for n, (c2, n2) in S.get("borrow", {}).items():  # a part that came from another car
        o = load(c2, say); q = next(q for q in o["parts"] if q["name"] == n2); j = next(j for j, p in enumerate(P) if p["name"] == n); r = slice(q["first"], q["first"]+q["n"])
        have[j] = dict(p=o["P"][r].astype(float)-q["at"]+P[j]["at"], n=o["N"][r], uv=o["U"][r], mat=(q["mat"], [x/255 for x in S["flat"][n]], None) if n in S.get("flat", {}) else (q["mat"], q["flat"], q["pic"] and ROOT+q["pic"]), src="from "+c2, right=True)
    say(cid, "parts", len(P), "from fbx", len(have))
    G = None
    if S.get("glb"):
        src, spec, F = ROOT+S["glb"], ROOT+"tools/logo_paint/%s.json" % cid, ROOT+"tools/logo_paint/%s.finish.json" % cid; F = json.load(open(F, encoding="utf-8")) if os.path.exists(F) else {}
        if os.path.exists(spec):  # makers' marks painted out and dropped, as before the import
            d = ROOT+"build/repair/glb/%s.glb" % cid; os.makedirs(os.path.dirname(d), exist_ok=True); r = subprocess.run([sys.executable, ROOT+"tools/paint_glb.py", src, d, spec], cwd=ROOT, capture_output=True, text=True)
            if r.returncode: say("  paint_glb failed, the bare source is used:", r.stderr[-300:])
            else: src = d
        G = [m for m in glb(src, ROOT+"build/repair/pics/"+cid) if not any(w.lower() in m["mats"][0][0].lower() for w in ["badge", *F.get("drop", [])])]
        for q in F.get("cut_uv", []):
            for m in G:
                t = m["mats"][0][2]
                if t and os.path.basename(t) == q["image"].replace("Image_", "")+".img":
                    from PIL import Image
                    W, H = Image.open(t).size; u = m["uv"].mean(1) % 1; x0, y0, x1, y1 = q["rect"]; k = ~((u[:, 0]*W >= x0) & (u[:, 0]*W <= x1) & ((1-u[:, 1])*H >= y0) & ((1-u[:, 1])*H <= y1)); m.update(p=m["p"][k], uv=m["uv"][k], n=m["n"][k] if m["n"] is not None else None)
        for isl, q in [(True, q) for q in F.get("cut_islands", [])]+[(False, q) for q in F.get("cut_box", [])]:  # the same for loose pieces and boxes (finish_car.py: Blender's axes, metres)
            b = np.array(q["box"])
            for m in G:
                n = m["mats"][0]
                if not len(m["p"]) or not ("mat" in q and (q["mat"].lower() in n[0].lower() or isl and _base(q["mat"]).lower() == _base(n[0]).lower()) or "image" in q and n[2] and os.path.basename(n[2]) == q["image"].replace("Image_", "")+".img"): continue
                p = m["p"][..., [0, 2, 1]]*[1, -1, 1]
                if isl:
                    i = islands(p, 1e5); z = i.max()+1; lo, hi = np.full((z, 3), 9e9), np.full((z, 3), -9e9); np.minimum.at(lo, i, p.min(1)); np.maximum.at(hi, i, p.max(1)); k = ((lo >= b[:3]).all(1) & (hi <= b[3:]).all(1) & ((hi-lo).max(1) < q.get("limit", 9)))[i]
                else: d = p.mean(1); k = ((d >= b[:3]) & (d <= b[3:])).all(1)
                if k.any(): m.update(p=m["p"][~k], uv=m["uv"][~k], n=m["n"][~k] if m["n"] is not None else None)
        G = [m for m in G if len(m["p"])]; by = {}
        for m in G: by.setdefault((m["mats"][0][0] or m["name"])+("|v" if m["vc"] else ""), []).append(m)  # (Blender makes two materials of one that is worn with and without point colours)
        by = {k: dict(p=np.concatenate([m["p"] for m in v]), n=np.concatenate([m["n"] if m["n"] is not None else np.zeros_like(m["p"]) for m in v]), uv=np.concatenate([m["uv"] for m in v]), node=np.repeat(np.arange(len(v)), [len(m["p"]) for m in v]), mat=v[0]["mats"][0]) for k, v in by.items()}
        L = list(by.values())+G; v = _fit(np.array([m["p"].min((0, 1)) for m in L]), np.array([m["p"].max((0, 1)) for m in L]), [""]*len(L), P, False)
        say("  glb fit: parts that agree", v and v[0][0], "scale", v and round(v[2], 3))
        for m in by.values():
            _put(m, *v[1:4]); m["lo"], m["hi"] = m["p"].min(1), m["p"].max(1)
        role = _roles(cid); groups = {}
        for j, p in enumerate(P): groups.setdefault((p["name"].split("__")[0] if "__" in p["name"] else "", re.sub(r"_p\d+$", "", _base(p["name"])), p["folder"]) if "_p" in p["name"] else j, []).append(j)
        used = {}
        for j, p in enumerate(P):  # a numbered piece that is one whole material of the source
            for k, m in by.items() if j not in have and re.search(r"_p\d+$", p["name"]) else ():
                if max(np.abs(m["lo"].min(0)-box(p)[0]).max(), np.abs(m["hi"].max(0)-box(p)[1]).max()) < .012: have[j] = dict(p=m["p"], n=m["n"], uv=m["uv"], mat=m["mat"], src="glb", right=True); used[k] = 1; groups = {g: [i for i in v if i != j] for g, v in groups.items()}
        for g in groups.values():
            miss = [j for j in g if j not in have]
            if not miss: continue
            l = np.min([box(P[j])[0] for j in g], 0); h = np.max([box(P[j])[1] for j in g], 0); nm = P[g[0]]["name"]; best = None
            for k, m in by.items():
                inn = (m["lo"] > l-.03).all(1) & (m["hi"] < h+.03).all(1); n = inn.sum()
                if not n: continue
                e = max(np.abs(m["lo"][inn].min(0)-l).max(), np.abs(m["hi"][inn].max(0)-h).max()); r = role(k); want = re.sub(r"^(Body_|SeeThrough_)", "", re.sub(r"\d*$", "", re.sub(r"_p\d+$", "", _base(nm))))
                s = e+.3*(1-n/len(inn))+(0 if r and want.startswith(r) else .15 if r is None else .5)+(.1 if k in used else 0)
                if best is None or s < best[0]: best = (s, e, k, inn)
            if best is None or best[1] > .4: continue
            s, e, k, inn = best; used[k] = 1; m = by[k]; ix = np.where(inn)[0]; c = m["p"][ix].mean(1); score = []
            for j in g: a, b = box(P[j]); q = np.minimum(m["lo"][ix]-a, b-m["hi"][ix]); score.append(np.where((q > -.03).all(1), np.minimum(c-a, b-c).sum(1), -1))
            who = np.argmax(score, 0); fine = np.max(score, 0) >= 0
            if len(g) > 1:  # cut in pieces the way finish_car.py does it
                H = [h_ for h_ in _halves(c, np.arange(len(c)))]; e2 = np.array([[max(np.abs(m["lo"][ix[q]].min(0)-box(P[j])[0]).max(), np.abs(m["hi"][ix[q]].max(0)-box(P[j])[1]).max()) for q in H] for j in g])
                if len(H) == len(g) and len(set(e2.argmin(1))) == len(g) and e2.min(1).max() < .06:
                    for w in range(len(g)): who[H[e2[w].argmin()]] = w
                    fine[:] = True
                for w, j in enumerate(g):  # a piece that was a thing of its own in the source
                    for d in np.unique(m["node"][ix[score[w] >= 0]]) if j not in have else ():
                        z = m["node"][ix] == d
                        if max(np.abs(m["lo"][ix[z]].min(0)-box(P[j])[0]).max(), np.abs(m["hi"][ix[z]].max(0)-box(P[j])[1]).max()) < .02: who[z] = w; fine[z] = True
            for w, j in enumerate(g):
                t = ix[(who == w) & fine]
                if j in miss and len(t): have[j] = dict(p=m["p"][t], n=m["n"][t], uv=m["uv"][t], mat=m["mat"], src="glb", right=True)
        # pictures of parts whose own file carries none: the glb's material at the same place
        need = [j for j, m in have.items() if m["src"] != "glb" and not m["src"].startswith("from") and not m["mat"][2] and _base(P[j]["name"]) not in pics]
        if need:
            from scipy.spatial import cKDTree
            K = list(by); rng = np.random.default_rng(1); C = np.concatenate([by[k]["p"].mean(1) for k in K]); W = np.concatenate([np.full(len(by[k]["p"]), i) for i, k in enumerate(K)]); T = cKDTree(C)
            for j in need:
                c = have[j]["p"].mean(1); c = c[rng.choice(len(c), min(300, len(c)), False)]; d, i = T.query(c, distance_upper_bound=.02); i = i[d < .02]
                if len(i) > 5: have[j]["mat"] = by[K[np.bincount(W[i]).argmax()]]["mat"]
    for n, b in S.get("gone", []):  # a maker's mark the import took out by hand
        for j, m in have.items():
            if P[j]["name"].startswith(n): k = ~((m["p"] > b[:3]) & (m["p"] < b[3:])).all((1, 2)); m.update(p=m["p"][k], n=m["n"][k] if m["n"] is not None else None, uv=m["uv"][k])
    for j, m in have.items():
        if not m["mat"][2] and _base(P[j]["name"]) in pics: m["mat"] = pics[_base(P[j]["name"])]
    out = dict(model=model, parts=[]); A = dict(P=[], N=[], U=[]); at = 0
    for j, p in enumerate(P):
        q = dict(p); m = have.get(j)
        if m:
            fn = np.cross(m["p"][:, 1]-m["p"][:, 0], m["p"][:, 2]-m["p"][:, 0]); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12); n = m["n"] if m["n"] is not None else np.zeros_like(m["p"]); n = np.where(np.abs(n).sum(2, keepdims=True) < .5, fn[:, None], n)
            A["P"].append(m["p"]); A["N"].append(n); A["U"].append(m["uv"]); q.update(first=at, n=len(m["p"]), src=m["src"], off=float(max(np.abs(m["p"].min((0, 1))-box(p)[0]).max(), np.abs(m["p"].max((0, 1))-box(p)[1]).max())), mat=m["mat"][0], flat=m["mat"][1], pic=m["mat"][2] and os.path.relpath(m["mat"][2], ROOT).replace("\\", "/")); at += len(m["p"])
        else: q.update(first=at, n=0, src=None, mat="", flat=[.6]*3, pic=None)
        out["parts"].append(q)
    os.makedirs(ROOT+"build/repair/cars", exist_ok=True)
    d = ROOT+"build/repair/cars/%s.npz" % cid; t = d[:-4]+".%d.tmp.npz" % os.getpid()  # (written aside, then swapped in: others may be reading)
    np.savez(t, P=np.concatenate(A["P"]).astype("f4"), N=np.concatenate(A["N"]).astype("f4"), U=np.concatenate(A["U"]).astype("f4"), J=json.dumps(out))
    for k in range(40):
        try: os.replace(t, d); break
        except PermissionError: time.sleep(.5)
    else: raise SystemExit(d+" is in use")
    say("  total", sum(1 for q in out["parts"] if q["n"]), "of", len(P), "faces", at, "| no shape offline:", [q["name"] for q in out["parts"] if not q["n"]])


def load(cid, say=print):
    """-> dict(model, parts [dict(name, at, size, ..., first, n)], P, N, U): triangles in car studs; built from the source files once"""
    f = ROOT+"build/repair/cars/%s.npz" % cid; t = ROOT+"build/repair/parts/%s.txt" % cid
    if not os.path.exists(f) or os.path.getmtime(f) < os.path.getmtime(t): build(cid, say)
    with np.load(f) as Z: c = json.loads(str(Z["J"])); c.update(P=Z["P"], N=Z["N"], U=Z["U"])
    L = {}
    for p in parts(cid)[1]: L.setdefault((p["name"], p["folder"], p["mesh"]), []).append(p)
    for q in c["parts"]:  # Studio lays a mesh exactly on its part's box: the same here, or tight boxes count other faces there (28 Dec 2026)
        p = min(L.get((q["name"], q["folder"], q["mesh"]), []), key=lambda p: np.abs(np.array(p["at"])-q["at"]).max(), default=None)
        if not p or np.abs(np.array(p["at"])-q["at"]).max() > .02: continue
        q.update(at=p["at"], size=p["size"]); r = slice(q["first"], q["first"]+q["n"])
        if not q["n"]: continue
        P = c["P"][r]; lo, hi = P.min((0, 1)), P.max((0, 1)); a = np.array(q["at"])-np.array(q["size"])/2; b = a+q["size"]; q["off"] = float(max(np.abs(lo-a).max(), np.abs(hi-b).max()))
        if q["off"] < .05: c["P"][r] = a+(P-lo)*((b-a)/np.maximum(hi-lo, 1e-6))
    return c


if __name__ == "__main__":
    for c in sys.argv[1:]: build(c)

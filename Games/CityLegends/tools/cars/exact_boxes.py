"""The exact size and place of every car part, read from a saved place file (the lists in build/repair/parts are rounded to 0.01 stud, too coarse for tight boxes).
   python tools/cars/exact_boxes.py [file.rbxl]     -> build/repair/exact.json, used by carfix_geo.py by itself. No Studio needed, about 20 s."""
import collections, glob, json, os, re, sys, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE)); sys.path[:0] = [ROOT+"/tools", HERE]
import rbxl_read, carfix_geo as geo
f = sys.argv[1] if len(sys.argv) > 1 else max(glob.glob(ROOT+"/build/rescue/*.rbxl"), key=os.path.getmtime)
num = lambda s: (re.findall(r"\d{6,}", str(s)) or [""])[-1]
C = collections.defaultdict(list)
for r in rbxl_read.read(f, "MeshPart", {"MeshContent", "size", "CFrame"}):
    if "/CarModels/" in r["path"]: C[r["path"].split("/CarModels/")[1].split("/")[0]].append(r)
def turn(t):  # Roblox's numbers for the 24 straight turns: two axes, six ways each
    if not isinstance(t, int): return np.array(t).reshape(3, 3)
    e = lambda k: np.eye(3)[k % 3]*(1 if k < 3 else -1); x, y = e((t-1)//6), e((t-1) % 6); return np.stack([x, y, np.cross(x, y)], 1)
out = {}
for t in sorted(glob.glob(ROOT+"/build/repair/parts/*.txt")):
    cid = os.path.basename(t)[:-4]; model, P = geo.parts(cid, exact=False); best = None
    for key in (model, cid+"@doors", cid):
        L = [(r["path"].split("/")[-1], num(r["MeshContent"]), np.array(r["size"]), np.array(r["CFrame"][0]), turn(r["CFrame"][1])) for r in C.get(key, [])]
        if not L: continue
        q = [np.max(p["size"])/s.max() for p in P for n, m, s, c, r in L if n == p["name"] and m == num(p["mesh"]) and np.max(p["size"]) > 1.5]
        if not q: continue
        k = float(np.median(q)); k = round(k) if abs(k-round(k)) < .004 else k; L = [(n, m, s*k, c*k, r) for n, m, s, c, r in L]  # (the stored models are in metres, the lists in studs)
        R = collections.Counter(tuple(l[4].round(3).ravel()) for l in L).most_common(1)[0][0]; R = np.array(R).reshape(3, 3); pair = []
        for j, p in enumerate(P):
            for n, m, s, c, r in L:
                if n == p["name"] and m == num(p["mesh"]) and np.abs(s-p["size"]).max() < .006 and np.allclose(r, R, atol=.002): pair.append((j, s, R.T@c))
        if not pair: continue
        o = np.median([c-np.array(P[j]["at"]) for j, s, c in pair], 0); good = {}
        for j, s, c in pair:
            if np.abs(c-o-P[j]["at"]).max() < .02: good.setdefault(j, (s, c))
        if not good: continue
        o = np.mean([c-np.array(P[j]["at"]) for j, (s, c) in good.items()], 0)
        if best is None or len(good) > best[0]: best = (len(good), k, {j: [*(c-o).round(5).tolist(), *s.round(5).tolist()] for j, (s, c) in good.items()})
    print("%-26s %3d of %3d parts, x%s%s" % (cid, best[0] if best else 0, len(P), best and best[1], "" if best and best[0] == len(P) else "   the rest keeps the rounded box")); out[cid] = best[2] if best else {}
json.dump(dict(file=os.path.basename(f), cars=out), open(ROOT+"/build/repair/exact.json", "w"))

"""Paint faces that look into the car instead of out of it. Our preview shows them as small see-through slits. In the game they are closed: every live car's paint is
DoubleSided (read from the rescue file with tools/rbxl_read.py, 28 Dec 2026). At most they are a little dark there: nisun_r34, lambrini_lp570.   python tools/cars/turned.py [ids]   (all 58 cars: about 20 s)
A face counts when its own direction and its shading point opposite ways (the shading was made for the right direction) and nothing else covers the spot."""
import os, sys, numpy as np
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import carfix_geo as geo, carfix as cf
def turned(c, q):
    p = cf.tri(c, q); N = c["N"][q["first"]:q["first"]+q["n"]]; n = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); a = np.linalg.norm(n, axis=1)/2; n /= np.maximum(2*a[:, None], 1e-12)
    s = N.mean(1); s /= np.maximum(np.linalg.norm(s, axis=1, keepdims=True), 1e-9); m = p.mean(1); bad = ((n*s).sum(1) < -.7)&(a > 5e-4)
    good = (n*s).sum(1) > .3
    if bad.any() and good.any():  # a double: a rightly turned face in the same place covers it
        d, j = cKDTree(m[good]).query(m[bad], k=1); g = np.where(good)[0][j]; dup = (d < .004)&((n[g]*s[bad.nonzero()[0]]).sum(1) > .8); bad[np.where(bad)[0][dup]] = False
    return bad, a, m, s
if __name__ == "__main__":
    import glob
    ids = sys.argv[1:] or sorted(os.path.basename(f)[:-4] for f in glob.glob(cf.ROOT+"/build/repair/cars/*.npz")); tot = 0
    for cid in ids:
        c = geo.load(cid, lambda *x: 0)
        for q in c["parts"]:
            if not q["n"] or "Paint" not in q["name"]: continue
            b, a, m, s = turned(c, q)
            if not b.any(): continue
            out = b&((m*s).sum(1) > 0)  # only faces meant to look outwards can be seen from outside
            if a[out].sum() < .03: continue
            tot += 1; w = np.where(out)[0][np.argmax(a[out])]
            print("%-24s %-16s %-22s %4d faces %6.2f square studs, biggest %s %.3f  %s" % (cid, q["name"], q["folder"][-22:], out.sum(), a[out].sum(), m[w].round(2).tolist(), a[w], "" if str(q["src"]).endswith(".fbx") else "(pieced: "+str(q["src"])[:20]+")"))
    print(tot, "parts")

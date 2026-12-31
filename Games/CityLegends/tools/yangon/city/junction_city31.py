"""junction_city31.py: builds the outside of Junction City (31 Dec 2026) -> imports/sync/landmarks/jc31/new.glb + build/swarm31/junction_city/place.json
Pieces: jc31_spec (plan, walls), jc31_tex (pictures), jc31_tower, jc31_mall, jc31_street, jc31_site; then jc31_luau.py writes the Studio script."""
import json, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb, mc31_kit as K, jc31_spec as S, jc31_tower as T, jc31_mall as M, jc31_street as F
info = dict(hotel_top=T.hotel(), office_top=T.office()); M.build(); info["bars"] = F.canopy(); F.ground_floor(); F.lobby(); F.back(); info["bridge"] = F.footbridge()
import jc31_site; info["site"] = jc31_site.build(); info["coll"] = [[round(float(x), 3) for x in c] for c in S.COLL]
OUT = os.path.join(S.ROOT, "imports", "sync", "landmarks", "jc31"); os.makedirs(OUT, exist_ok=True); part = []; place = {}
for k, m in sorted(K.M.items()):
    m.C = [tuple(min(255, max(0, int(v))) for v in c) for c in m.C]; P = np.array(m.P, np.float32).reshape(-1, 3); lo, hi = P.min(0), P.max(0); part.append(("JC31_" + k, m)); place[k] = dict(centre=((lo + hi) / 2).round(3).tolist(), size=(hi - lo).round(3).tolist(), tris=m.tris)
    print(k, m.tris, lo.round(0), hi.round(0)); assert m.tris < 18000, k
print("triangles", sum(v["tris"] for v in place.values()), "meshes", len(place), "boxes", len(S.COLL)); glb.write_glb(os.path.join(OUT, "new.glb"), part)
json.dump(dict(meshes=place, info=info), open(os.path.join(S.MY, "place.json"), "w"), indent=1)

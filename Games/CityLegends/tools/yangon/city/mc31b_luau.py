"""mc31b_luau.py: writes tools/yangon/PlazaMelia31b.luau (tables from place.json and cutb.json + the text of mc31b_template.luau)"""
import json, math, os
import numpy as np
import mc31_spec as S
MY = os.path.join(S.ROOT, "build/swarm31/plaza_melia"); p = json.load(open(os.path.join(MY, "place.json"))); c = json.load(open(os.path.join(MY, "cutb.json"))); I = p["info"]
f = lambda v: "{ " + ", ".join("%.6g" % round(float(x), 3) if abs(x) < 1000 else "%.2f" % x for x in v) + " }"
coll = [list(v) for v in I["site"]["coll"]]
for s in (28.8, 6.6, -12., -33.): q, n = S.corner(s, 12.4); coll.append([q[0], 54.8, q[1], 2.2, 19.4, 2.2, -math.atan2(n[1], n[0])])
d = np.subtract(S.H2, S.H1)
for q in I["melia"]["columns"]: coll.append([q[0], 50, q[1], 3.6, 20, 3.6, -math.atan2(d[1], d[0])])
T = dict(NEW="\n".join("\t%s = { %s, %s }," % (k, f(m["centre"]), f(m["size"])) for k, m in p["meshes"].items()), COLL="\n".join("\t%s," % f(v) for v in coll), TREES="\n".join("\t%s," % f(v) for v in I["site"]["trees"]),
         FLOOR="\n".join("\t%s," % f(v) for v in I["site"]["floor"] + I["site"]["ramps"]), CUT="\n".join('\t{ k = "%s", s = %s, c = %s%s },' % (e["k"], f(e["s"]), f(e["c"]), ', n = "%s", nc = %s, ns = %s' % (e["n"], f(e["nc"]), f(e["ns"])) if "n" in e else "") for e in c))
t = open(os.path.join(S.HERE, "mc31b_template.luau"), encoding="utf-8").read()
for k, v in T.items(): t = t.replace("--@%s@" % k, v)
assert "--@" not in t and len(t) < 190000; open(os.path.join(S.ROOT, "tools/yangon/PlazaMelia31b.luau"), "w", encoding="utf-8", newline="\n").write(t); print(len(t), "characters", len(coll), "walls", len(I["site"]["floor"]), "floor boxes")

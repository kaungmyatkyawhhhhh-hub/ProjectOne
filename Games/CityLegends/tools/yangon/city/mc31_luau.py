"""mc31_luau.py: writes tools/yangon/PlazaMelia31.luau (tables from place.json and cut.json + the text of mc31_template.luau)"""
import json, math, os
import numpy as np
import mc31_spec as S
from mc31_kit import out
MY = os.path.join(S.ROOT, "build/swarm31/plaza_melia"); p = json.load(open(os.path.join(MY, "place.json"))); c = json.load(open(os.path.join(MY, "cut.json"))); I = p["info"]
f = lambda v: "{" + ", ".join("%g" % round(float(x), 3) for x in v) + "}"
new = "\n".join("\t%s = { %s, %s }," % (k, f(m["centre"]), f(m["size"])) for k, m in p["meshes"].items())
cut = "\n".join('\t{ k = "%s", s = %s, c = %s%s },' % (e["k"], f(e["s"]), f(e["c"]), ', n = "%s", nc = %s, ns = %s' % (e["n"], f(e["nc"]), f(e["ns"])) if "n" in e else "") for e in c)
coll = [list(v) for v in I["site"]["coll"]]
for s in (28.8, 6.6, -12., -33.): q, n = S.corner(s, 12.4); coll.append([q[0], 54.8, q[1], 2.2, 19.4, 2.2, -math.atan2(n[1], n[0])])
d = np.subtract(S.H2, S.H1); 
for q in I["melia"]["columns"]: coll.append([q[0], 50, q[1], 3.6, 20, 3.6, -math.atan2(d[1], d[0])])
a, b = S.TA[0], S.TA[1]; E = [(u, v) for u, v in zip(S.TA, S.TA[1:] + S.TA[:1])]; A = min(E, key=lambda e: math.dist(np.mean(e, 0), (34957, 27312))); m = np.mean(A, 0); n = out(*A); m = m + n * 1.15; top = I["mall"]["tops"][1]
cb = [m[0], top - 10.5, m[1], n[0], n[1], math.dist(*A)]
led = I["mall"]["led"]
t = open(os.path.join(S.HERE, "mc31_template.luau"), encoding="utf-8").read()
for k, v in dict(NEW=new, CUT=cut, COLL="\n".join("\t%s," % f(v) for v in coll), SPOTS="\n".join("\t%s," % f(v) for v in I["site"]["spots"]), LED=f(led[0] + led[1]), CB=f(cb)).items(): t = t.replace("--@%s@" % k, v)
open(os.path.join(S.ROOT, "tools/yangon/PlazaMelia31.luau"), "w", encoding="utf-8", newline="\n").write(t); print(len(t), "characters", len(coll), "boxes", cb)

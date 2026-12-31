"""jc31_luau.py: writes tools/yangon/JunctionCity31.luau (tables from place.json + the text of jc31_template.luau)"""
import json, os
import jc31_spec as S
p = json.load(open(os.path.join(S.MY, "place.json"))); I = p["info"]; f = lambda v: "{" + ", ".join("%g" % round(float(x), 3) for x in v) + "}"; rows = lambda L: "\n".join("\t%s," % f(v) for v in L)
new = "\n".join("\t%s = { %s, %s }," % (k, f(m["centre"]), f(m["size"])) for k, m in p["meshes"].items())
t = open(os.path.join(S.HERE, "jc31_template.luau"), encoding="utf-8").read()
for k, v in dict(NEW=new, COLL=rows(I["coll"]), FLOOR=rows(I["site"]["floor"]), KEEP=rows(I["site"]["keep"]), OUTLINE="{" + ", ".join(f(q) for q in I["site"]["outline"][0]) + "}", N=str(len(p["meshes"]))).items(): t = t.replace("--@%s@" % k if "--@%s@" % k in t else "@%s@" % k, v)
open(os.path.join(S.ROOT, "tools/yangon/JunctionCity31.luau"), "w", encoding="utf-8", newline="\n").write(t); print(len(t), "characters,", len(I["coll"]), "boxes,", len(I["site"]["floor"]), "floor boxes")

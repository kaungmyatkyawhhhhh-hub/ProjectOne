"""Draw the new UV layout of each atlas (A/L/T) from the remapped meshes: one colour per mesh family. out/layout_<atlas>.png"""
import os, json, glob, numpy as np
from PIL import Image, ImageDraw
import remap
S = 1024
cols = {"upperarm": (255,120,80), "forearm": (80,200,255), "shorts": (200,200,80), "thigh": (120,255,120), "calf": (255,120,255), "torso": (255,200,120), "waist": (160,160,255)}
ims = {a: Image.new("RGB", (S, S), (16,16,20)) for a in "ALT"}
dr = {a: ImageDraw.Draw(ims[a]) for a in "ALT"}
def draw(name, T, faces, live_alpha=False):
    reg = remap.region_of(name); a = remap.REGIONS[reg][0]
    c = cols[reg] if not live_alpha else tuple(int(x*0.6) for x in cols[reg])
    for f in faces:
        pts = [(T[i][0]*S, T[i][1]*S) for i in f]
        dr[a].line(pts + [pts[0]], fill=c, width=1)
# stage meshes: g100 only
for f in sorted(glob.glob(os.path.join(remap.OUT, "stages", "*g100.obj"))) + sorted(glob.glob(os.path.join(remap.OUT, "stages", "*monster.obj")))[:0]:
    V, T, F, h = remap.read_obj(f)
    draw(os.path.basename(f), T, [[c[1]-1 for c in fc] for fc in F])
im = {a: ims[a] for a in ims}
for a in im: im[a].save(os.path.join(remap.OUT, f"layout_{a}.png"))
print("ok")

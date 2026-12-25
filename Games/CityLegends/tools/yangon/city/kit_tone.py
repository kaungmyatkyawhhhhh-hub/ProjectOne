"""kit_tone.py (2026-12-26, owner: "like yangon but a clean version ... not too clean"): calmer colours for the street
fronts. Rebuilds the kit's KGR meshes (same generator, same triangles) that carry one of the loud vertex colours:
  shade net   118,222,94 (lime in the game)  -> 62,124,78  (photos: dark green mesh, about 48,100,60 seen)
  blue awning  83,158,255 (sky blue)         -> 58,120,205 (photos: 60,130,200)
and writes imports/sync/kit_tone/kit_tone_<n>.glb; tools/yangon/KitToneApply.luau swaps the templates.
Also the cleaner mould picture for YgnRenderStained and the picture of a wire bundle.

    YANGON_SCALE=1to1 python tools/yangon/city/kit_tone.py
"""
import glob
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
os.environ.setdefault("YANGON_SCALE", "1to1")
from kit_panels import Kit  # noqa: E402
from glb import write_glb, check_glb, code  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
OUT = os.path.join(ROOT, "imports", "sync", "kit_tone")
SWAP = {(118, 222, 94): (62, 124, 78), (83, 158, 255): (58, 120, 205)}
FILE_MESHES = 90


def meshes():
    want = open(os.path.join(ROOT, "build", "kit_glass", "studio_kgr_pids.txt")).read().split()
    meta = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "build", "city_1to1", "buildings_*", "kit_meta.json")), key=lambda f: ("before" in f, f)):
        if "OLD" not in f:
            for pid, m in json.load(open(f)).items():
                meta.setdefault(pid, m)
    kit, named, tris = Kit(), [], 0
    for pid in want:
        m = meta.get(pid)
        if not m:
            continue
        key = tuple(m["key"])
        q = kit.prop(key[1]) if key[0] == "prop" else kit.panel(*key[:5], shop=key[5], stripe=key[6])
        assert q == pid, (pid, q)
        mesh, n = kit.data[q]["M"], 0
        for i, c in enumerate(mesh.C):
            new = SWAP.get(tuple(int(v) for v in c[:3]))
            if new:
                mesh.C[i] = new
                n += 1
        if not n:
            continue
        lo, hi = mesh.box()
        named.append((code("KGR", pid, [(lo[i] + hi[i]) / 2 for i in range(3)], [max(0.05, hi[i] - lo[i]) for i in range(3)]), mesh))
        tris += mesh.tris
    for i in range(0, len(named), FILE_MESHES):
        path = os.path.join(OUT, "kit_tone_%d.glb" % (i // FILE_MESHES + 1))
        info = write_glb(path, named[i:i + FILE_MESHES], generator="kit_tone.py")
        n, bad = check_glb(path, info)
        assert not bad, bad
        print(path, n, os.path.getsize(path) // 1024, "KB")
    print(len(named), "meshes", tris, "triangles")


def stained():
    """the mould at half strength, on a lighter plaster"""
    a = np.asarray(Image.open(os.path.join(ROOT, "build", "materials", "render_stained", "roblox", "render_stained_color.jpg")).convert("RGB")).astype(np.float32)
    b = 236 - (236 - a) * 0.5
    b = b * np.array([1.0, 0.985, 0.955])   # warm, not cold grey
    Image.fromarray(np.clip(b, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "render_stained_clean.png"))
    print("stained", a.mean().round(1), "->", b.mean().round(1))


def bundle():
    """a bundle of overhead cables: 5 round black strands with air between them; along the wire = the picture's height"""
    W, H = 128, 512
    rng = np.random.default_rng(26)
    rgb, al = np.zeros((H, W, 3), np.float32), np.zeros((H, W), np.float32)
    y = np.arange(H) / H * 2 * np.pi
    x = np.arange(W)[None, :]
    for k, (c, r) in enumerate(((20, 9), (42, 11), (62, 13), (86, 10), (108, 9))):
        mid = c + 5 * np.sin(y * (1 + k % 2) + k * 1.7) + 2.5 * np.sin(y * 3 + k)
        d = (x - mid[:, None]) / r
        a = np.clip((1 - np.abs(d)) * r / 1.5, 0, 1)
        shade = 14 + 46 * np.clip(1 - ((d + 0.35) / 0.55) ** 2, 0, 1) + rng.uniform(0, 6)   # light from above, dark below
        on = a[..., None]
        rgb = rgb * (1 - on) + np.stack([shade, shade, shade * 1.06], -1) * on
        al = np.maximum(al, a)
    # cable ties every quarter
    for t in range(4):
        yy = int((t + 0.5) * H / 4)
        rgb[yy - 3:yy + 3, 14:114] = 30
        al[yy - 3:yy + 3, 14:114] = 1
    rgb[al == 0] = 20
    Image.fromarray(np.dstack([rgb, al * 255]).clip(0, 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, "wire_bundle.png"))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    meshes()
    stained()
    bundle()

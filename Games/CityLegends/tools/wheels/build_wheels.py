"""Build wheel designs (system Python). See README_v3.md.

    python tools/wheels/build_wheels.py <Name> [<Name> ...] [--quick] [--tyres]

--quick   the front, photo-angle and three-quarter look only (no baked shade, no files, no lock): while you draw
--tyres   also the shared pieces (new tyres, the barrel)
Full: takes build/swarm/heavy.lock, runs Blender, makes <Name>_sheet.jpg (ours beside the photo), copies the .glb and the
pictures to imports/sync/wheels3/, checks the triangle budget and runs the 3D gate.
"""

import json
import os
import shutil
import subprocess
import sys
import time

import cv2
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "build", "wheels3")
SYNC = os.path.join(ROOT, "imports", "sync", "wheels3")
LOCK = os.path.join(ROOT, "build", "swarm", "heavy.lock")
GATE = os.path.abspath(os.path.join(ROOT, "..", "..", "Roblox Playbook", "Tools", "model_gate.py"))
BLENDER = "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe"


def info_of(name):
    sys.path.insert(0, HERE)
    ns = {}
    exec(compile(open(os.path.join(HERE, "designs", name.lower() + ".py"), encoding="utf8").read(), name, "exec"), ns)
    return ns["INFO"]


def sheet(name, quick):
    info = info_of(name)
    d, ref = os.path.join(OUT, name), os.path.join(OUT, "ref", info.get("photo", name))
    s = 620

    def pic(p, half=None):
        im = cv2.imread(p) if os.path.exists(p) else None
        if im is None:
            return np.full((s, s, 3), 60, np.uint8)
        if half:  # (our front view shows 1.5 rim radii, the straightened photo 1.1)
            n = im.shape[0]
            k = int(n * (1 - half / 1.5) / 2)
            im = im[k : n - k, k : n - k]
        return cv2.resize(im, (s, s), interpolation=cv2.INTER_AREA)

    a, b = pic(os.path.join(ref, "photo.jpg")), pic(os.path.join(d, name + "_asphoto.jpg"))
    c, e = pic(os.path.join(ref, "photo_front_plain.jpg")), pic(os.path.join(d, name + "_front.jpg"), 1.1)
    bar = np.full((34, s * 3, 3), 25, np.uint8)
    for i, t in enumerate(("the real wheel", "ours, same camera", "both on top of each other")):
        cv2.putText(bar, t, (s * i + 10, 24), 0, 0.65, (255, 255, 255), 1, cv2.LINE_AA)
    out = np.vstack([bar, np.hstack([a, b, cv2.addWeighted(a, 0.5, b, 0.5, 0)]), np.hstack([c, e, cv2.addWeighted(c, 0.5, e, 0.5, 0)])])
    p = os.path.join(d, name + "_sheet.jpg")
    cv2.imwrite(p, out, [1, 92])
    print("SHEET", p, flush=True)


def put(p):
    """to the upload folder; pictures are written anew (smaller, without Blender's extra data)"""
    if p.endswith(".png"):
        im = Image.open(p)
        im.load()
        if not p.split(os.sep)[-1].startswith("blur_"):
            im = im.convert("RGB")
        Image.fromarray(np.asarray(im)).save(os.path.join(SYNC, os.path.basename(p)), optimize=True)
    else:
        shutil.copy2(p, SYNC)


def main():
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    quick, tyres = "--quick" in sys.argv, "--tyres" in sys.argv
    if not os.path.exists(os.path.join(OUT, "tyre3", "tyre3_sport_col.png")) or tyres:
        subprocess.run([sys.executable, os.path.join(HERE, "wheel_textures3.py"), os.path.join(OUT, "tyre3")], check=True)
    held = False
    if not quick:
        t = time.time()
        while True:
            try:
                os.mkdir(LOCK)
                held = True
                break
            except FileExistsError:
                if time.time() - t > 2400:
                    raise SystemExit("heavy.lock is still taken after 40 minutes")
                time.sleep(3)
        print("lock taken after %.0f s" % (time.time() - t), flush=True)
    try:
        t = time.time()
        cmd = [BLENDER, "-b", "-t", ("2" if quick else "6"), "--factory-startup", "--python", os.path.join(HERE, "wheel_library_v3.py"), "--", OUT, ",".join(names) or "none"]
        r = subprocess.run(cmd + (["quick"] if quick else []) + (["tyres"] if tyres else []), capture_output=True, text=True, errors="replace",
                           creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))  # Studio goes first
        log = r.stdout + r.stderr
        open(os.path.join(OUT, "last_log.txt"), "w", encoding="utf8").write(log)
        for ln in log.splitlines():
            if ln.startswith(("[", "FAILED")) or "Error" in ln or 'File "' in ln:
                print(ln)
        print("Blender: %.0f s for %d design(s)" % (time.time() - t, len(names)))
    finally:
        if held:
            os.rmdir(LOCK)
    for n in names:
        if os.path.exists(os.path.join(OUT, n, n + "_front.jpg")):
            sheet(n, quick)
    if quick or r.returncode:
        sys.exit(r.returncode)
    os.makedirs(SYNC, exist_ok=True)
    for n in names:
        d = os.path.join(OUT, n)
        kit = json.load(open(os.path.join(d, n + ".json")))
        for f in os.listdir(d):
            if f in (n + ".glb", n + ".json") or (f.endswith(".png") and f.startswith(("ao_", "mtl_", "blur_"))):
                put(os.path.join(d, f))
        big = [k for k, v in kit["tris"].items() if k.startswith("Face") and v > 6000] + [k for k, v in kit["wheel_tris"].items() if v > 10000]
        print(n, "triangles", kit["tris"], "whole wheel", kit["wheel_tris"], "OVER BUDGET: " + ", ".join(big) if big else "budget OK", "| %.0f s" % kit["seconds"], flush=True)
        subprocess.run([sys.executable, GATE, os.path.join(d, n + "_look.glb")])
    if tyres:
        shutil.copy2(os.path.join(OUT, "Shared", "wheels3_shared.glb"), SYNC)
        for f in os.listdir(os.path.join(OUT, "tyre3")):
            shutil.copy2(os.path.join(OUT, "tyre3", f), SYNC)


main()

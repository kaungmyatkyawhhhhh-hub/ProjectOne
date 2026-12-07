"""Write the re-UV'd live MuscleData meshes of a region as OBJ (base pose) for Blender checks/bakes."""
import json, os, sys, numpy as np
reg = sys.argv[1]
d = json.load(open(f"out/cyl/{reg}/live_chunks.json"))
for name, m in d.items():
    def arr(k): return np.array([float(x) for x in ",".join(m["chunks"][k]).split(",") if x != ""])
    P = arr("base").reshape(-1, 3); UV = arr("uv").reshape(-1, 2); T = arr("tris").astype(int).reshape(-1, 3)
    with open(f"out/cyl/{reg}/LIVE__{name}.obj", "w") as fh:
        for p in P: fh.write("v %.5f %.5f %.5f\n" % tuple(p))
        for t in UV: fh.write("vt %.5f %.5f\n" % (t[0], 1 - t[1]))
        for t in T: fh.write("f %d/%d %d/%d %d/%d\n" % (t[0]+1, t[0]+1, t[1]+1, t[1]+1, t[2]+1, t[2]+1))
    print(name, len(P), len(T))

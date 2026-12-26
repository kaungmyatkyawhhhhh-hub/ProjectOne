"""mc_int26_nobottles.py (2026-12-26, owner: "Yes, swap them"): the 14 bottles leave the Melia lobby bar, nothing else changes.
Reads the lobby's placed meshes (imports/sync/int26_new_<n>.glb), drops the triangles that stand inside a bottle's cylinder
and writes only the meshes that lost some: imports/sync/int26_nobottles.glb. The frosted glass mesh (GLF_i26h0) was nothing
but bottles, so it is only listed. mc_int2026.py no longer draws them, so a full rebuild is right too.
    YANGON_SCALE=1to1 python mc_int26_nobottles.py
Studio: tools/yangon/HotelJuice.luau."""
import glob, json, math, os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from glb import Mesh, check_glb, write_glb  # noqa: E402
from mc_portal_strip import read  # noqa: E402

SYNC = os.path.join(HERE, "..", "..", "..", "imports", "sync")
AXES = [(34784.575 - 72.0 + 3.2 + 1.25 * k, 27731.69) for k in range(14)]   # world x, z of every bottle
Y0, Y1, R = 46.28, 47.85, 0.21                                              # counter top to the tallest neck, a bit over the radius


def inside(p):
    return Y0 < p[1] < Y1 and any(math.hypot(p[0] - x, p[2] - z) < R for x, z in AXES)


out = []
for f in sorted(glob.glob(os.path.join(SYNC, "int26_new_*.glb"))):
    b = open(f, "rb").read()
    js = json.loads(b[20:20 + struct.unpack("<I", b[12:16])[0]])
    for n in js["nodes"]:
        if "mesh" not in n or "_i26h" not in n["name"]:
            continue
        name, c0, P, N, U, C, T = read(f, "_".join(n["name"].split("_")[:2]) + "_")
        W = [(c0[0] - p[0], c0[1] + p[1], c0[2] - p[2]) for p in P]
        hit = [inside(p) for p in W]
        m, gone, tops = Mesh(), 0, set()
        for q in range(0, len(T), 3):
            ids = T[q:q + 3]
            if all(hit[i] for i in ids):
                gone += 1
                tops.add(min(range(14), key=lambda k: abs(W[ids[0]][0] - AXES[k][0])))
                continue
            i0 = len(m.P)
            m.P += [W[i] for i in ids]
            m.N += [(-N[i][0], N[i][1], -N[i][2]) for i in ids]
            m.U += [U[i] for i in ids]
            m.C += [C[i][:3] for i in ids]
            m.T += [i0, i0 + 1, i0 + 2]
        if gone:
            same = m.T and all(abs(a - c) < 1e-3 for a, c in zip(sum(m.box(), []), [min(p[i] for p in W) for i in range(3)] + [max(p[i] for p in W) for i in range(3)]))
            print("%-12s gone %3d kept %5d bottles %s box unchanged %s" % (name[:12], gone, len(m.T) // 3, sorted(tops), bool(same)))
            if m.T:
                out.append((name, m))
path = os.path.join(SYNC, "int26_nobottles.glb")
info = write_glb(path, out, generator="mc_int26_nobottles.py")
print(check_glb(path, info), os.path.getsize(path), "bytes")
for n, i in info.items():                                                   # these go into HotelJuice.luau (two boxes got smaller)
    print("\t[\"%s\"] = { Vector3.new(%s), Vector3.new(%s) }," % ("_".join(n.split("_")[:2]), ", ".join("%.3f" % v for v in i["centre"]), ", ".join("%.3f" % v for v in i["size"])))

"""ways_out.py (27 Dec 2026): can a walking player really do each of the four ways out of the big prison, and how hard is it? The real
clocks of src/shared/PrisonData.lua against the places of plan.py, in ways_out.lua: 24 starting moments, from the cell where somebody
alone starts, the time counts from the door that opens.
  best      waits at exactly the right moments (how short it can be)
  just runs never looks, walks (16 a second) or sprints (25.6)
  careful   sees a light half a second ahead, stops, waits a little too long: a normal player
(1 Jan 2027: nothing waits on a clock any more; seen = the alarm: 6 s in which his hands do nothing, no more way back to the cell)
Fails when a careful player needs less than 18 or more than 60 s, or sets the alarm off more than 0.9 times.
  python tools/prison_kit/ways_out.py"""
import glob, json, math, os, sys, time
from lua_run import run, lua, HERE
import plan as P

C, K, F, W = P.CELLS, P.CANTEEN, P.FLOOR, P.POWER
mid = lambda a: sum(a) / len(a)
x4 = C["x"][0] + C["pitch"] * 3 + 7.5                       # the door of cell 4
cell = [(x4, F, 135.5), (x4, F, 143.5)]
yx, sx, sz = mid(C["yard_passage"][:2]), C["stair"], mid(C["stair"][2:])
door, kit, out = K["canteen_door"] if "canteen_door" in K else C["canteen_door"], K["kitchen_door"], P.KITCHEN["out_door"]
lx, lz = P.LAUNDRY["door"]["x"], mid(P.LAUNDRY["door"]["z"])
gx, gy, gz = P.GRATE
fx, fy, fz = W["fuse"]
px, pz = mid(W["door"]["x"]), W["door"]["z"]
canteen = [(sx[0] - 4, F, 148.), (sx[1] + 4, F, 148.), (door["x"] - 2, F, mid(door["z"])), (door["x"] + 4, F, 156.)]   # (between the rows of tables)
yard = mid(K["yard_door"]["x"])
s2 = mid(C["stair2"][:2])
WAYS = {
    "drain": cell + [(yx, F, 167.), (yx, F, 187.), (yx, 0., 207.), (P.COURT["at"][0], 0., P.COURT["at"][1] - 17), (P.LINES[1] + 2, 0., P.LINES[2] - 4), (lx - 8, 0., lz), (lx - 4, 0., lz), (lx + 3, F, lz), (gx - 5, F, gz - 3), "pull",
                     (gx, F, gz), (gx, P.TUNNEL["floor"], gz), "drop", (P.TUNNEL["x"][1] + 3, P.TUNNEL["floor"], gz)],
    "cable": cell + [(sx[0] - 4, F, sz), (sx[1], C["floor2"], sz), (sx[1] + 7, C["floor2"], 152.), (s2, C["floor2"], C["stair2"][3] + 1), (s2, C["roof"], C["stair2"][2] - .5),
                     (C["hut"][0] - 1.5, C["roof"], mid(C["hut_door"]["z"])), (-330., C["roof"], 143.5), (-392., C["roof"], 143.5), (P.CABLE["frm"][0] + 5, C["roof"], P.CABLE["frm"][2]), "ride"],
    "truck": cell + canteen + [(kit["x"] - 9, F, 156.), (kit["x"] - 6, F, mid(kit["z"]) - 2), (kit["x"] - 2, F, mid(kit["z"])), (kit["x"] + 3, F, mid(kit["z"]) - 1), (out["x"] - 2.5, F, mid(out["z"])), "lock", (out["x"] + 3, 0., mid(out["z"])),
                               (P.TRUCK["x"], 0., P.TRUCK["yard"] + 12), (P.TRUCK["x"], 2.1, P.TRUCK["yard"] + 2), "truck"],
    "gate": cell + canteen + [(yard, F, 156.), (yard, F, K["yard_door"]["z"] - 2), (yard, 0., K["yard_door"]["z"] + 11), (W["box"][0] - 3, 0., pz + 3), (px, 0., pz + 3), (px, F, pz - 2), (fx - 4, F, fz), "fuse", (px, F, pz - 2), (px, 0., pz + 3),
                              (P.FENCE["x"] - 2, 0., mid(P.FENCE["gate"])), (P.FENCE["x"] + 4, 0., mid(P.FENCE["gate"])), (P.GATE and mid(P.GATE["x"]), 0., P.GATE["inner_z"] + 11), (mid(P.GATE["x"]), 0., P.GATE["house"][2] - 2)],
}


def test():
    t0 = time.time()
    # do the ways go through something solid? (the 3D builders' boxes, as far as they are there: plan_*.json)
    solid = [(s["n"], s["lo"], s["hi"]) for f in glob.glob(os.path.join(HERE, "plan_*.json")) for s in json.load(open(f))["solid"] if not (s.get("ramp") or s.get("ground"))]
    hits = {}
    for way, pts in WAYS.items():
        pts = [q for q in pts if not isinstance(q, str)]
        for a, b in zip(pts, pts[1:]):
            if way == "drain" and b[1] < -5 and a[1] > -5:
                continue                                        # (down through the lid)
            for k in range(int(math.dist(a, b)) + 1):
                x, y, z = [m + (n - m) * k / max(1, math.dist(a, b)) for m, n in zip(a, b)]
                for n, lo, hi in solid:                         # (a body 2 wide; what is lower than 2 you walk up)
                    if lo[0] - 1 < x < hi[0] + 1 and lo[2] - 1 < z < hi[2] + 1 and lo[1] < y + 4.8 and hi[1] > y + 2:
                        hits.setdefault((way, n), (round(x), round(y, 1), round(z)))
    for (way, n), at in hits.items():
        print("  FAIL  %s: walks into %s at %s" % (way, n, at))
    print("%d solid boxes looked at" % len(solid))
    code, said = run("ways_out.lua", {"JailData": "src/shared/JailData.lua", "PrisonData": "src/shared/PrisonData.lua"}, {"ways.lua": "return " + lua(WAYS)}, sys.argv[1:])
    print(said)
    print("%.0f s" % (time.time() - t0))
    sys.exit(code or bool(hits))


if __name__ == "__main__":
    test()

"""doors_poly_job.py (2026-12-08): a door job for a car whose doors are welded into the body, from its shut line drawn as
an outline seen from the side (doors.py "cut_poly"; each edge is a knife plane), on the GT-R job's renders / cover / keeps.
    python tools/doors_poly_job.py <id> <source .blend> '<json spec>'
spec: {"poly": [[y, z], ...] (front edge bottom to top, then rear edge top to bottom), "parts": [...], "x": [x0, x1],
       "hinge": [x, y, z], "box": [...] (optional), "xmin", "keep_box" (added to the defaults), "doors": [...] (rear doors)}
"""
import json
import sys

cid, src, spec = sys.argv[1], sys.argv[2], json.loads(sys.argv[3])
poly = spec["poly"]
ys = [p[0] for p in poly]
zs = [p[1] for p in poly]
x0, x1 = spec.get("x", [0.64, 1.1])
j = {
    "source": src,
    "out": "imports/doors/%s.fbx" % cid,
    "glass": ["SeeThrough_Window"], "cull": True, "samples": 16,
    "box": spec.get("box", [0.55, min(ys) - 0.04, min(zs) - 0.02, 1.12, max(ys) + 0.04, 1.45]),
    "xmin": spec.get("xmin", x0),
    "hinge": spec["hinge"], "axis": spec.get("axis", [0, 0.1, -0.995]), "open": spec.get("open", 65),
    "cut_poly": [{"parts": spec["parts"], "x": [x0, x1], "poly": poly}],
    "cover": {"box": [0.0, min(ys) - 0.4, 0.15, 1.1, max(ys) + 0.4, 1.45], "skip": ["SeeThrough", "SteeringWheel", "LampFx"], "doors": True, "out_max": 1.1},
    "keep_box": [["*", 0.0, -1.2, 0.0, 1.1, 1.2, min(zs) + 0.05], ["Body_Lamp", 0.0, -1.5, 0.0, 1.1, 1.5, 1.5]] + spec.get("keep_box", []),
}
for k in ("doors", "take", "keep", "twins"):
    if k in spec:
        j[k] = spec[k]
look = [0.7, (min(ys) + max(ys)) / 2, 0.65]
j["shots"] = [
    {"name": "08_closed_side", "eye": [4.0, look[1], 0.9], "look": [0.8, look[1], 0.7], "lens": 30},
    {"name": "02_half", "eye": [3.6, -2.0, 1.3], "look": look, "lens": 30, "angle": 32},
    {"name": "03_open", "eye": [3.6, -2.0, 1.3], "look": look, "lens": 30, "angle": 65},
    {"name": "04_open_rear", "eye": [3.0, 2.8, 1.3], "look": [0.8, -0.2, 0.7], "lens": 30, "angle": 65},
    {"name": "05_jamb_front", "eye": [2.0, 0.6, 0.95], "look": [0.8, min(ys), 0.55], "lens": 28, "angle": 65},
    {"name": "06_jamb_rear_sill", "eye": [2.3, max(ys) + 1.0, 1.15], "look": [0.8, max(ys) - 0.2, 0.45], "lens": 28, "angle": 65},
]
j["holes"] = {
    "eyes": [[1.6, 2.4, 3.2], [round(min(ys) - 0.6 + 0.6 * i, 2) for i in range(int((max(ys) - min(ys) + 1.2) / 0.6) + 1)], [0.4, 0.9, 1.4, 2.0]],
    "targets": [[[0.7, 0.85], {"from": min(ys), "to": max(ys), "step": 0.05}, {"from": min(zs), "to": max(zs), "step": 0.05}]],
    "ground": [0.3, 0.95, min(ys) - 0.1, max(ys) + 0.1],
}
json.dump(j, open("tools/doors/%s.json" % cid, "w"), indent=1)
print("wrote tools/doors/%s.json" % cid)

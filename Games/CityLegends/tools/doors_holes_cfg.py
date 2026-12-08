"""doors_holes_cfg.py (2026-12-08): add a see-through check ("holes") to a door job from its door span, for doors.py's holes
mode (owner, 8 Dec: "make the doors looks good with no error or invisible parts").
    python tools/doors_holes_cfg.py tools/doors/<id>.json y0 y1 z0 z1 [x_in x_out]
"""
import json
import sys

p = sys.argv[1]
y0, y1, z0, z1 = map(float, sys.argv[2:6])
xi, xo = (float(sys.argv[6]), float(sys.argv[7])) if len(sys.argv) > 7 else (0.7, 0.85)
j = json.load(open(p))
ys = []
y = y0 - 0.8
while y <= y1 + 0.8:
    ys.append(round(y, 2))
    y += 0.6
j["holes"] = {
    "eyes": [[1.6, 2.4, 3.2], ys, [0.4, 0.9, 1.4, 2.0]],
    "targets": [[[xi, xo], {"from": y0, "to": y1, "step": 0.05}, {"from": z0, "to": z1, "step": 0.05}],
                [[xo, xo + 0.1], {"from": y0 - 0.15, "to": y0 + 0.1, "step": 0.05}, {"from": z0, "to": z1, "step": 0.05}],
                [[xo, xo + 0.1], {"from": y1 - 0.1, "to": y1 + 0.15, "step": 0.05}, {"from": z0, "to": z1, "step": 0.05}]],
    "ground": [0.2, 1.0, y0 - 0.1, y1 + 0.1],
}
json.dump(j, open(p, "w"), indent=1)
print("holes check added to", p)

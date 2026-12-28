"""LX 570: which triangle goes into which part. raw.npz (lx570_read.py) -> w/sorted.npz: P, N, U, part (name per triangle). Plain Python, seconds.
Doors: parts ending in _DL / _DR (front) and _DL2 / _DR2 (rear) hold everything that swings with that door."""
import os, re, sys
import numpy as np
from scipy.spatial import cKDTree
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); W = ROOT + "/build/new4/lexis_lx570/w/"
LOW = 0.0179   # the model's tyres are 844 mm high, the real 275/50 R21 are 808: the hubs come down to where the real wheel has them
Z = np.load(W + "raw.npz"); P, N, U, m, g = (Z[k] for k in "PNUmg"); mat = Z["mats"].astype(str)[m]
key = np.array([re.sub(r"_?Group8.*|_Group1_G.*|_1_1_Lexus.*", "", re.sub(r"^Mesh\d+_", "", s)) or "Group8" for s in Z["groups"].astype(str)])[g]
P = P - [0, 0, LOW]; C = P.mean(1); part = np.full(len(P), "", dtype="U40")


def put(name, *test):
    k = part == ""
    for t in test: k &= t
    part[k] = name


def K(rx): u, i = np.unique(key, return_inverse=True); return np.array([re.search(rx, x) is not None for x in u])[i]
def M(rx): u, i = np.unique(mat, return_inverse=True); return np.array([re.search(rx, x) is not None for x in u])[i]


# ---- which door
door = np.full(len(P), "", dtype="U4")
door[K("^Group10")] = "DL"; door[K("^Group11")] = "DL2"; door[K("^door_rf")] = "DR"; door[K("^door_rr")] = "DR2"; door[K("^lf1")] = "DL"; door[K("^rf1")] = "DR"
loose = K("^Group8$") & (C[:, 0] > .6)                       # the left doors' crumbs: each goes with the door it touches
a, b = (cKDTree(P[(door == d)].reshape(-1, 3)) for d in ("DL", "DL2"))
for i in np.unique(g[loose]):
    k = g == i; q = P[k].reshape(-1, 3); door[k] = "DL" if a.query(q)[0].min() <= b.query(q)[0].min() else "DL2"

# ---- off the car
put("-wheel", K(r"^gum_|^Group(1[4-9]|2[0-9]|[2-6])(_|$)")); put("-sign", K("^logo|^extra4") & M("metal")); put("-sign", M("sauditwoline|material_0"))
# ---- the inside, for the next helper
put("Body_Cabin", K("^ice_|^Component|^NEON|^petrol|^rtemp|^speedo|^tahook|^steering|^G_1000"))
put("Body_Cabin", M("internal"), door != ""); put("Body_Cabin", M("internal"), K("^boot"))
# ---- lamps, front
put("Body_LampLed", K("^FARA_J1")); put("Body_LampReflector", K("^FARA") & M("light_led|angle")); put("Body_LampReflector", K("^PLASTIC1") & M("internal"))
put("Body_LampDrl", K("^lig_100")); put("Body_LampGuide", K("^PLASTIC1") & M("light_led") & (C[:, 2] > .8)); put("Body_LampReflector", K("^PLASTIC1") & M("light_led"))
put("Body_Chrome", K("^PLASTIC1") & M("chrome")); put("Body_LampHousing", K("^FARA|^PLASTIC1") & M("matt|gloss"), C[:, 2] > .4, np.abs(C[:, 0]) > .5)
put("SeeThrough_Lens", M("^lamp_glass$")); put("SeeThrough_Lens_Red", M("lamp_glass_red"))
put("Body_LampAmber", M("light_led") & K("^lf1|^rf1")); put("Body_LampRear", M("light_led")); put("Body_LampRed", M("tail_light_red"))
# ---- the outside
put("Body_Grille", K("^metalic1")); put("Body_Grille", K("^PLASTIC1") & M("gloss"))
put("Body_Rail", K("^chrom1") & M("rims_1")); put("Body_Chrome", M("chrome|metal"))
put("Body_Chrome", K("^chrom1") & M("matt"), C[:, 1] < -2.2, C[:, 2] > .5)
put("Body_Under", K("^Group12|^Group9") & M("internal|matt")); put("Body_Exhaust", K("^dno1") & M("internal")); put("Body_Under", M("internal"))
put("Body_Paint", M("body_color")); put("SeeThrough_Window", M("^window$")); put("Body_Gloss", M("plastic_gloss")); put("Body_Trim", M("plastic_matt")); put("Body_Trim", part == "")
swing = (door != "") & ~np.char.startswith(part, "-")
part[swing] = np.char.add(np.char.add(part[swing], "_"), door[swing])
if __name__ == "__main__":
    np.savez(W + "sorted.npz", P=P, N=N, U=U, part=part, g=g, key=key, mat=mat)
    for u in np.unique(part): q = P[part == u].reshape(-1, 3); print(f"{u:28}{len(q)//3:7}", q.min(0).round(2), q.max(0).round(2))

"""secretariat30.py [quick]: the Secretariat (1902) -> imports/sync/landmarks/se30/new.glb and build/famous30/secretariat/place.json
Plan: OpenStreetMap 264732913, pulled in where our own roads and pavements are; heights from f022. Order: secretariat30_tex.py, this, ot30_luau.py secretariat"""
import sys
from secretariat30_rest import *
W3 = [(.12, ("bq", "sgT" and "sg", "sgT")), (.31, ("tw", "tw1", "sp")), (.5, ("tw", "tw1", "sp")), (.69, ("tw", "tw1", "sp")), (.88, ("bq", "sg", "sgT"))]; UP = [(.12, ("bq", "sg", "sgT")), (.31, (None, None, "sp")), (.5, (None, None, "sp")), (.69, (None, None, "sp")), (.88, ("bq", "sg", "sgT"))]; END = lambda h: dict([("*", W3)] + [(k, UP) for k in h])
middle(); SW, SE = (-215.5, -153.5, -33.5, 59.4), (154.7, 216.8, -32, 62); block(SW, "nswe", END("ne")); block(SE, "nswe", END("nw")); corner(132.7, 147.5, -32, -15.4, "nw"); corner(-147.4, -130.9, -33.5, -16.4, "ne")
wing(-153.5, -42.1, -16.4, 43.9, "ns", "ns"); wing(43.6, 154.7, -15.4, 47.4, "ns", "ns")
for u0, u1, v0, v1, f, r in ((-201.4, -147.4, -148, -33.5, "we", "e"), (-202, -144.1, -351.1, -232.7, "we", "e"), (147.5, 204.3, -146.3, -32, "we", "w"), (148.6, 204.7, -346.8, -232.4, "we", "w")): wing(u0, u1, v0, v1, f, r)
NW, NE = (-217.4, -129.4, -437.6, -351.1), (133.4, 220.0, -431.6, -346.8); block(NW, "nswe", END("s")); block(NE, "nswe", END("s"))
for u0, u1, v0, v1 in (NW, NE): [tower(u, v) for u in (u0 + 9.8, u1 - 9.8) for v in (v0 + 9.8, v1 - 9.8)]
side = lambda *t: [(x, ("tw", "tw1", "sp") if i else ("bq", "sg", "sgT")) for i, x in enumerate(t)]
WM = (-221.1, -130.8, -232.7, -148.0); EM = (133.0, 216.0, -232.4, -146.3)
through(WM, "nswe", dict([("n", UP), ("s", UP), ("w", [(.09, ("bq", "sg", "sgT")), (.28, ("tw", "tw1", "sp")), (.48, (None, None, "sp")), (.62, (None, None, "sp")), (.90, ("tw", "tw1", "sp"))]), ("e", [(.10, ("tw", "tw1", "sp")), (.38, (None, None, "sp")), (.52, (None, None, "sp")), (.72, ("tw", "tw1", "sp")), (.91, ("bq", "sg", "sgT"))])]), -197.0, -171.8, 21.5, 6.0)
through(EM, "nswe", dict([("n", UP), ("s", UP), ("w", [(.09, ("bq", "sg", "sgT")), (.25, ("tw", "tw1", "sp")), (.45, (None, "tw1", "sp")), (.62, (None, "tw1", "sp")), (.88, ("tw", "tw1", "sp"))]), ("e", [(.12, ("tw", "tw1", "sp")), (.38, (None, "tw1", "sp")), (.55, (None, "tw1", "sp")), (.75, ("tw", "tw1", "sp")), (.91, ("bq", "sg", "sgT"))])]), -201.4, -171.6, 13.2, -5.0)
rangeN(-163.1, 153.2, -489.6, -464.0, 0, gate=-5.0); rangeN(-368.6, -243.2, -497.0, -466.0, 2.5); rangeN(251.2, 367.0, -490.9, -463.6, -2.5)
hall(-24, 48, -398, -292); hall(-92, -58, -398, -262); hall(60, 92, -398, -262, h=12); grounds()
for k in ("CRM", "ORN"): M["BRK"].extend(M.pop(k, Mesh()))
print({k: m.tris for k, m in M.items()}, sum(m.tris for m in M.values())); M["ROF"] = split(M["ROF"], 130)
if "quick" not in sys.argv: bake(B + "/work", soft=("CUT",))
halves("BRK", ("BRKA", "BRKB"), lambda u, y, v: u > 0); halves("ART", ("ARTA", "ARTB", "ARTC"), lambda u, y, v: 2 if v < -150 else u > 0)
clear = [[-216, 217.5, -36, 68, 60], [-222, -131, -351, -198, 60], [-222, -131, -171, -33, 60], [133, 217, -347, -202.5, 60], [133, 217, -171, -32, 60], [-218, -129, -438, -351, 60], [133, 220.2, -432, -346, 60], [-163, 153, -490, -464, 50], [-369, -243, -497, -466, 40], [251, 367, -491, -464, 40], [-95, 95, -400, -260, 40]]
write("SE30", R + "imports/sync/landmarks/se30", B, 23.0, clear=clear, cut=[], lamps=[[*[round(q, 2) for q in world((u, y, v))], r_, b, 1] for u, y, v, r_, b in ((0, 10, 50, 40, 1.4), (0, 10, 5, 40, 1.4), (-200, 17, -184, 40, 1.3), (-152, 17, -184, 40, 1.3), (195, 9, -188, 40, 1.3), (152, 9, -184, 40, 1.3))], tex=dict(BRKA="brk", BRKB="brk", ARTA="art", ARTB="art", ARTC="art", ROF="rof"), keep=[[-236, 236, -500, 72], [-372, -236, -500, -462], [236, 370, -494, -460], [-352, 352, 98, 196]])

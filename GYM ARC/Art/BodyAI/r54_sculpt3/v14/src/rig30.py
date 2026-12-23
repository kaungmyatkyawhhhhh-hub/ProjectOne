# the same assembly the Studio builder does: joint heights + widths from the curve, positions from the pieces' own joint points
import json, os
H = os.path.dirname(os.path.abspath(__file__))
J = dict(hip=(.508, .500), knee=(.292, .305), ank=(.0547, .0547 * 1.10), wa=(.602, .580), sh=(.941, .944), el=(.760, .735), wr=(.570, .505), hb=(.424, .426))
exec(open(f"{H}/curve.py", encoding="utf-8").read())
STOCK = dict(Hand=((.7508, .9878, .7687), (-.055, .1289, 0)), Foot=((.7983, .4665, 1.1959), (0, .0018, .0960)))      # size, joint point (right side, Studio axes)
RING = dict(Hand=[(.0, .09, .20, -.24, .20), (.15, .10, .32, -.32, .27), (.35, .10, .37, -.34, .30), (.5, -.20, .35, -.38, .37), (.6, -.32, .34, -.38, .38), (.7, -.36, .29, -.35, .38), (.8, -.35, .24, -.32, .35), (.9, -.25, .19, -.29, .32), (.98, -.13, .14, -.18, .21)],
 Foot=[(0, -.40, .40, -.60, .60), (.35, -.38, .38, -.60, .58), (.6, -.37, .37, -.60, .57), (.7, -.37, .37, -.58, .57), (.8, -.37, .37, -.50, .56), (.9, -.36, .36, -.41, .55), (.98, -.36, .36, -.35, .54)])
W54 = json.load(open(f"{H}/w54.json")) if os.path.exists(f"{H}/w54.json") else {}      # r54: widths measured from the built stage
_w, _s = width, shspan
def width(k, g): return W54[str(g)][k] if str(g) in W54 and k in W54[str(g)] else _w(k, g)
def shspan(g): return W54[str(g)]["SW"] if str(g) in W54 else _s(g)
def lt(g): return W54[str(g)]["LT"] if str(g) in W54 else (.0951, .04495)
def standin(n):      # rough copy of the stock hand / foot for previews only (measured with rays), unit box, Studio axes
    if os.path.exists(f"{H}/stock_{n.replace('Right', '').replace('Left', '')}.npz") and n[0] == "R":      # 23 Dec: the real stock mesh (read from Studio's own file cache), unit box, right side
        import numpy as np; z = np.load(f"{H}/stock_{n[5:]}.npz"); return [tuple(map(float, v)) for v in z["V"]], [tuple(map(int, f[::-1])) for f in z["F"]]
    k = n.replace("Right", "").replace("Left", ""); g = 1 if n[0] == "R" else -1; s = STOCK[k][0]; V, F, m = [], [], 20
    for t, x0, x1, z0, z1 in RING[k]:
        for i in range(m): a = 2 * math.pi * i / m; c, q = math.cos(a), math.sin(a); r = (abs(c) ** 3.5 + abs(q) ** 3.5) ** (-1 / 3.5); V.append((g * ((x0 + x1) / 2 + c * r * (x1 - x0) / 2) / s[0], t - .5, ((z0 + z1) / 2 + q * r * (z1 - z0) / 2) / s[2]))
    for j in range(len(RING[k]) - 1):
        for i in range(m): a, b = j * m + i, j * m + (i + 1) % m; F.append((a, b, b + m, a + m))
    return V, F + [tuple(range(m))[::-1], tuple(range(len(V) - m, len(V)))]
def rig(L, G, Hh=5.4):
    t = json.load(open(f"{H}/tab_{L}.json")); E, P = t["ext"], t["joints"]; v = lambda q: q[0] + (q[1] - q[0]) * G / 25; S, C = {}, {}
    def size(n, ylen, a, b): k = n.replace("Right", "").replace("Left", ""); x = width(k, G) * Hh; S[n] = [x, ylen * Hh / (P[n][a][1] - P[n][b][1]) if a else ylen, x * E[n][2] / E[n][0]]
    size("UpperTorso", 1 - v(J["wa"]), "Neck", "Waist"); c = [0, v(J["wa"]) * Hh - P["UpperTorso"]["Waist"][1] * S["UpperTorso"][1], .1]; C["UpperTorso"] = c; x = width("LowerTorso", G) * Hh; S["LowerTorso"] = [x, lt(G)[0] * Hh, x * E["LowerTorso"][2] / E["LowerTorso"][0]]; C["LowerTorso"] = [0, (v(J["wa"]) - lt(G)[1]) * Hh, .1 + (P["UpperTorso"]["Waist"][2] * S["UpperTorso"][2])]
    for sd, g in (("Right", 1), ("Left", -1)):
        size(sd + "UpperArm", v(J["sh"]) - v(J["el"]), "Shoulder", "Elbow"); size(sd + "LowerArm", v(J["el"]) - v(J["wr"]), "Elbow", "Wrist"); size(sd + "UpperLeg", v(J["hip"]) - v(J["knee"]), "Hip", "Knee"); size(sd + "LowerLeg", v(J["knee"]) - v(J["ank"]), "Knee", "Ankle")
        for n, j in (("Hand", "Wrist"), ("Foot", "Ankle")): k = (hs(G) if n == "Hand" else fs(G)) * Hh / 4.264; S[sd + n] = [q * k for q in STOCK[n][0]]; P[sd + n] = {j: [STOCK[n][1][0] * g / STOCK[n][0][0], STOCK[n][1][1] / STOCK[n][0][1], STOCK[n][1][2] / STOCK[n][0][2]]}
        loc = lambda n, j: [P[n][j][i] * S[n][i] for i in range(3)]; ua = sd + "UpperArm"; q = loc(ua, "Shoulder"); sz = loc("UpperTorso", "Shoulder")[2] + C["UpperTorso"][2]; C[ua] = [g * (shspan(G) * Hh / 2 - S[ua][0] / 2), v(J["sh"]) * Hh - q[1], sz - q[2]]
        hp = [g * width("HX", G) * Hh, v(J["hip"]) * Hh, C["LowerTorso"][2]]; q = loc(sd + "UpperLeg", "Hip"); C[sd + "UpperLeg"] = [hp[i] - q[i] for i in range(3)]
        for a, b, j in ((ua, sd + "LowerArm", "Elbow"), (sd + "LowerArm", sd + "Hand", "Wrist"), (sd + "UpperLeg", sd + "LowerLeg", "Knee"), (sd + "LowerLeg", sd + "Foot", "Ankle")): p, q = loc(a, j), loc(b, j); C[b] = [C[a][i] + p[i] - q[i] for i in range(3)]
    return S, C

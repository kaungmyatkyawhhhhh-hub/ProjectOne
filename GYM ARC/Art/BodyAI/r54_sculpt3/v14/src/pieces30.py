src = open(f"{H}/../r25/calf25.py", encoding="utf-8").read(); ns = {"np": np, "trimesh": trimesh}; exec(src[src.index("def loft("):src.index("AMP =")], ns); loft = ns["loft"]
OLD = trimesh.load(f"{H}/../r28/Body28_22dec.glb").geometry; TP = f"{H}/../../limbs_20dec/new5/s0.4"; out = trimesh.Scene(); EXT, CRE, JNT = {}, {}, {}
def tpl(n): m = trimesh.load(f"{TP}/{n}_tpl.obj", force="mesh", process=False); return trimesh.Trimesh((m.vertices - m.bounds.mean(0)) / m.extents, m.faces, process=False, visual=m.visual)
def radial_hit(t, p):    # the clothing template's surface at the same angle + height (muscle bumps can't shift the print)
    a = np.arctan2(p[:, 2], p[:, 0]); ro = np.c_[np.cos(a) * 3, np.clip(p[:, 1], -.47, .47), np.sin(a) * 3]; loc, ri, ti = t.ray.intersects_location(ro, -np.c_[np.cos(a), 0 * a, np.sin(a)], multiple_hits=False); q = np.clip(p, -.5, .5).copy(); q[ri] = loc; return q
UA = np.array([7.5, 22.5, 37.5, 52.5, 67.5, 82.5, 97.5, 112.5, 127.5, 142.5, 157.5, 172.5, 187.5, 202.5, 217.5, 232.5, 247.5, 262.5, 277.5, 292.5, 307.5, 322.5, 337.5, 352.5]); UU = np.array([.905, .875, .815, .762, .721, .682, .646, .608, .566, .513, .455, .428, .408, .375, .290, .256, .224, .188, .152, .116, .082, .045, -.045, -.077])
UPF = PchipInterpolator(np.r_[UA - 360, UA, UA + 360], np.r_[UU + 1, UU, UU - 1]); VF = PchipInterpolator([-.5, -.2, .05, .3, .5], [.484, .525, .568, .654, .7275])
def vest_uv(p, F):    # one flat print on the chest, one on the back, joined round the sides: straps stay straight, nothing smears
    T = p[F]; c = T.mean(1); tc = np.degrees(np.arctan2(c[:, 2], c[:, 0])); t = np.degrees(np.arctan2(T[:, :, 2], T[:, :, 0])); t = tc[:, None] + (t - tc[:, None] + 180) % 360 - 180; ua = UPF(t); fr = c[:, 2] > 0; x = T[:, :, 0]
    up = np.where(fr[:, None], .664 + .338 * x, .170 - .350 * x); uc = UPF(tc); pc = np.where(fr, .664 + .338 * c[:, 0], .170 - .350 * c[:, 0]); up = up + np.round(uc - pc)[:, None]; w = np.clip((np.abs(x) - .30) / .12, 0, 1); w = w * w * (3 - 2 * w); w = np.where((np.abs(c[:, 0]) < .30)[:, None], 0, w); u = up * (1 - w) + ua * w
    u = u - np.floor(u.mean(1))[:, None]; y = np.clip(T[:, :, 1], -.5, .5); b = np.clip(-T[:, :, 2] / .22, 0, 1); b = b * b * (3 - 2 * b); y = np.where(y > .2, .2 + (y - .2) * (1 - .38 * b), y); return np.stack([u, VF(y)], -1)
def save(name, V, F, FN, uvm, radial=True, cr=None):   # V in glb axes (Studio turns them 180 deg), FN = (faces, 3, 3) corner normals
    c = (V.max(0) + V.min(0)) / 2; e = np.ptp(V, axis=0); p = (V - c) / e; isl = trimesh.graph.connected_component_labels(trimesh.graph.face_adjacency(uvm.faces), node_count=len(uvm.faces))
    P = radial_hit(uvm, p) if radial else p; cen = P[F].mean(1); _, _, ft = trimesh.proximity.closest_point(uvm, cen); fi = isl[ft]; UV = np.zeros((len(F), 3, 2))
    for k in np.unique(fi):
        sub = trimesh.Trimesh(uvm.vertices, uvm.faces[isl == k], process=False); s = np.where(fi == k)[0]; q = P[F[s]].reshape(-1, 3); cp, _, tr = trimesh.proximity.closest_point(sub, q); b = np.nan_to_num(trimesh.triangles.points_to_barycentric(sub.triangles[tr], cp)); UV[s] = (uvm.visual.uv[sub.faces[tr]] * b[:, :, None]).sum(1).reshape(-1, 3, 2)
    if name == 'UpperTorso': UV = vest_uv(p, F)
    key = np.c_[F.reshape(-1), np.round(UV.reshape(-1, 2), 3), np.round(FN.reshape(-1, 3), 2)]; _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); vi = F.reshape(-1)[first]
    m = trimesh.Trimesh((V - c)[vi], inv.reshape(-1, 3), vertex_normals=FN.reshape(-1, 3)[first], process=False, visual=trimesh.visual.TextureVisuals(uv=UV.reshape(-1, 2)[first], material=trimesh.visual.material.PBRMaterial(baseColorFactor=[255, 255, 255, 255])))
    out.add_geometry(m, node_name=f"L{LV}_{name}", geom_name=f"L{LV}_{name}"); EXT[name] = [float(x) for x in e]; return c, e
def corner_normals(parts, V, F, sym=False, ow=None):   # smooth inside a mass, a hard edge where two masses meet
    q = V.copy(); s = np.ones(len(V))
    if sym: s = np.where(q[:, 0] < 0, -1, 1); q[:, 0] = np.abs(q[:, 0])
    cen = V[F].mean(1); cq = cen.copy(); cs = np.ones(len(F))
    if sym: cs = np.where(cq[:, 0] < 0, -1, 1); cq[:, 0] = np.abs(cq[:, 0])
    E = np.stack([p(cq) for p in parts]); own = E.argmin(0) if ow is None else ow; fn = trimesh.Trimesh(V, F, process=False).face_normals; cap = np.abs(fn[:, 1]) > .985; cap &= (np.abs(V[F][:, :, 1] - V[:, 1].max()).max(1) < .012) | (np.abs(V[F][:, :, 1] - V[:, 1].min()).max(1) < .012); FN = np.zeros((len(F), 3, 3)); h = .012
    # r53: a muscle is shaded by its own round surface, so two muscles meet at a clean edge (nothing painted); young bodies, wrists and ankles use the blended surface
    p = V[F].reshape(-1, 3).copy(); sg = np.where(cs > 0, 1, -1).repeat(3) if sym else np.ones(len(p)); p[:, 0] = p[:, 0] * sg; unit = lambda g: g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)
    grad = lambda fd, z: np.stack([fd(z + np.eye(3)[a] * h) - fd(z - np.eye(3)[a] * h) for a in range(3)], 1); dm = (lambda f: (lambda z: smax(f(z), dome(z), .14))) if parts is ARM else (lambda f: f)
    G_ = unit(grad(dm(lambda z: field(parts, z)), p)); G_[:, 0] *= np.clip(np.abs(p[:, 0]) / .05, 0, 1) if sym and d < .60 else 1
    if d >= .60:
        Hn = G_.copy(); o3 = np.repeat(own, 3)
        for i in np.unique(own): m_ = o3 == i; Hn[m_] = unit(grad(dm(parts[i]), p[m_]))
        yy = p[:, 1]; wS = np.clip((.90 - yy) / .30, 0, 1) if parts is ARM else np.clip((-1.85 - yy) / .25, 0, 1) if parts is SHN else 0 * yy; wS = np.maximum(wS, max(np.clip((.72 - d) / .12, 0, 1) * .6, (.7 if parts is SHN else 0) * np.clip((1.05 - d) / .20, 0, 1)))[:, None]; G_ = unit(G_ * wS + Hn * (1 - wS))
    G_[:, 0] *= sg; FN = G_.reshape(-1, 3, 3); hd = d >= .60
    bad = (np.einsum("ijk,ik->ij", FN, fn) < (.15 if hd else 0)).any(1) | cap; FN[bad] = fn[bad][:, None]; E2 = np.sort(np.stack([p(q) for p in parts]), 0); w = .022 if sym else .014 if parts is FIST or parts is FOOT else .021; cr = np.exp(-((E2[1] - E2[0]) / w) ** 1.4)
    if sym: cr = np.maximum(cr, np.exp(-(np.abs(V[:, 0]) / .035) ** 1.6) * (V[:, 1] < 2.35) * (V[:, 1] > .60))
    return FN, cr * (1 if parts is FIST or parts is FOOT else min(d, 1) ** .8)
LO, OWN = {}, {}; BUD = dict(UpperTorso=2180, UpperArm=840, LowerArm=670, UpperLeg=860, LowerLeg=680)
for n in CUT:
    setd(n); L_ = lambda s: trimesh.load(f"{WD}/{n}_lo{s}.obj", force="mesh", process=False); hard = n in BUD and d >= .60
    for s_ in ("", 96, 92, 88, 84, 80, 77, 74, 70, 63, 56) if hard else ("",):
        m = L_(s_); v_, f_, ow = (*crisp(n, m.vertices.view(np.ndarray), m.faces.view(np.ndarray)),) if hard else (m.vertices.view(np.ndarray), m.faces.view(np.ndarray), None)
        if not hard or len(f_) <= BUD[n]: break
    if n == "UpperTorso": v_, f_, ow = mirror(v_, f_, ow if ow is not None else np.zeros(len(f_), int)); ow = ow if hard else None
    LO[n] = trimesh.Trimesh(v_, f_, process=False); OWN[n] = ow
    if hard: print("crisp", LV, n, s_, len(f_), "watertight", LO[n].is_watertight)
wid = lambda n: np.ptp(LO[n].vertices[:, 0])
sec = lambda n, y: LO[n].section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0]).vertices
eq = (W["UpperArm"] / wid("UpperArm")) / (W["LowerArm"] / wid("LowerArm")); J = dict(Shoulder=(1.107, 2.488, -.069), Elbow=(1.80, 1.322, -.158), Wrist=(1.788, .425, -.170), Hip=(.680, -.158, -.055), Knee=(.56, -1.218, -.100), Ankle=(.585, -2.500, -.091), Neck=(0, 2.798, -.150), Waist=(0, .712, -.03))
_t = np.clip((1.430 - LO["LowerArm"].vertices[:, 1]) / .42, 0, 1); _x = LO["LowerArm"].vertices[:, 0] - 1.76
for _ in range(60): eq = .5 * eq + .5 * (W["UpperArm"] / wid("UpperArm")) * np.ptp(_x * (1 + (eq - 1) * (1 - _t) ** 1.4)) / W["LowerArm"]      # widening the top also changes the part's width: solve both together
kl = (W["LowerLeg"] / wid("LowerLeg")) / (W["UpperLeg"] / wid("UpperLeg"))        # one shin stud in thigh studs at this level
def outline(n, y, c):    # the limb's own cut outline round the joint axis, as radius over angle (its real polygon)
    s = trimesh.intersections.mesh_plane(LO[n], [0, 1, 0], [0, y, 0]); P = (s[:, :1] + (s[:, 1:] - s[:, :1]) * np.linspace(0, 1, 9)[None, :, None]).reshape(-1, 3); a = np.arctan2(P[:, 2] - c[1], P[:, 0] - c[0]); r = np.hypot(P[:, 0] - c[0], P[:, 2] - c[1]); b = np.linspace(-np.pi, np.pi, 97); w = np.abs((a[None] - b[:, None] + np.pi) % (2 * np.pi) - np.pi) < .05
    return b, np.array([r[k].min() if k.any() else np.nan for k in w])
def shape(n, V):
    V = V.copy()
    if n == "LowerArm": t = np.clip((1.430 - V[:, 1]) / .42, 0, 1); k = 1 + (eq - 1) * (1 - t) ** 1.4; c = np.array([1.76, 0, -.165]); V[:, 0] = c[0] + (V[:, 0] - c[0]) * k; V[:, 2] = c[2] + (V[:, 2] - c[2]) * k
    if n in ("LowerArm", "LowerLeg"):      # r53: the wrist / ankle end takes the outline the stock hand / foot was made for
        arm = n == "LowerArm"; k = (hs(G) if arm else fs(G)) / 4.264; rx, rz = ((.345, .400) if arm else (.330, .355)); jx, jz = ((1.788, -.170) if arm else (.585, -.091)); y0, ln = ((.361, .50) if arm else (-2.392, .50)); V0 = V.copy()
        for _ in range(4):
            u = np.ptp(V[:, 0]) / W[n]; a, b = rx * k * u, rz * k * u; x, z = V0[:, 0] - jx, V0[:, 2] - jz; r = np.hypot(x, z); th = np.arctan2(z, x); R = (np.abs(np.cos(th) / a) ** 2.8 + np.abs(np.sin(th) / b) ** 2.8) ** (-1 / 2.8)
            ta, rb = outline(n, y0 + .05, (jx, jz)); rb = np.interp(ta, ta[~np.isnan(rb)], rb[~np.isnan(rb)]); rb[:-1] = np.exp(__import__('scipy.ndimage', fromlist=['x']).gaussian_filter1d(np.log(rb[:-1]), 4, mode='wrap')); rb[-1] = rb[0]; f = R / np.interp(th, ta, rb); t = np.clip((V0[:, 1] - y0) / ln, 0, 1); w = 1 - t * t * (3 - 2 * t); s_ = 1 + w * (f - 1); V = V0.copy(); V[:, 0] = jx + x * s_; V[:, 2] = jz + z * s_
    if n == "UpperLeg":     # hem = the shin's own section there, 8% proud
        s = np.vstack([sec('LowerLeg', y) for y in (-1.15, -1.18, -1.21)]); a = np.arctan2(s[:, 2] + .12, s[:, 0] - .524); r = np.hypot(s[:, 0] - .524, s[:, 2] + .12); b = np.linspace(-np.pi, np.pi, 25); R = np.array([np.percentile(np.r_[r[np.abs((a - x + np.pi) % (2 * np.pi) - np.pi) < .35], .32], 75) for x in b]) * kl * 1.015
        q = np.clip((V[:, 1] - THI_T + .384) / .384, 0, 1) ** 2 * .16; V[:, 0] = .56 + (V[:, 0] - .56) * (1 - q * np.where(V[:, 0] > .56, .25, 1)); V[:, 2] = -.07 + (V[:, 2] + .07) * (1 - q)      # rounded hip end, no shelf
        t = np.clip((V[:, 1] + 1.144) / .30, 0, 1); w = 1 - t * t * (3 - 2 * t); o, f = V[:, 0] - .535, V[:, 2] + .115; q = np.interp(np.arctan2(f, o), b, R); rr = np.hypot(o, f); ok = rr > .5 * q; k = np.where(ok, 1 + w * (q / np.maximum(rr, 1e-6) - 1), 1); V[:, 0] = .535 + o * k; V[:, 2] = -.115 + f * k
    return V
for n, (parts, *_r) in CUT.items():
    if n in ('Hand', 'Foot'): continue
    setd(n); m = LO[n]; F = m.faces.copy(); sym = n == "UpperTorso"; FN, cr = corner_normals(parts, m.vertices, F, sym, OWN[n]); V = shape(n, m.vertices)
    for side in (("",) if sym else ("Right", "Left")):
        s = -1 if side != "Left" else 1; X = V * [s, 1, 1]; fn_ = FN * [s, 1, 1]; f_ = F[:, ::-1] if s < 0 else F; fn_ = fn_[:, ::-1] if s < 0 else fn_
        if trimesh.Trimesh(X, f_, process=False).volume < 0: f_, fn_ = f_[:, ::-1], fn_[:, ::-1]
        c, e = save(side + n, X, f_, fn_, tpl(side + n)); CRE[f"L{LV}_{side}{n}"] = [np.round(X - c, 5).tolist(), np.round(cr, 3).tolist()]
        for j, p in J.items():
            if {"UpperArm": j in ("Shoulder", "Elbow"), "LowerArm": j in ("Elbow", "Wrist"), "UpperLeg": j in ("Hip", "Knee"), "LowerLeg": j in ("Knee", "Ankle"), "UpperTorso": j in ("Neck", "Waist", "Shoulder")}[n]:
                q = (np.array(p) * [s, 1, 1] - c) / e; JNT.setdefault(side + n, {})[j] = [float(-q[0]), float(q[1]), float(-q[2])]      # Studio axes, share of the part's size
# ---- foot + fist: ring lofts paired with the shin / forearm sections
from scipy.ndimage import gaussian_filter
NA = 24; th = np.linspace(0, 2 * np.pi, NA, endpoint=False)
def ringn(R): m = loft(R); return m, trimesh.Trimesh(m.vertices, m.faces[:-2 * NA], process=False).vertex_normals
def put(name, R, uvm):
    m, nn = ringn(R); nn = nn.copy(); nn[-2:] = [[0, 1, 0], [0, -1, 0]]; nn = np.where(np.linalg.norm(nn, axis=1, keepdims=True) > .1, nn, [0, 1, 0]); return save(name, m.vertices, m.faces, nn[m.faces], uvm, False)
def collar(V, ol, k, cz, a, b, f, tp=None):    # above the joint line the hand/foot is exactly the limb's end, a hair inside it: the limb's rim makes one straight line
    b0, r0 = ol; r0 = np.interp(b0, b0[~np.isnan(r0)], r0[~np.isnan(r0)]); x, z = V[:, 0], V[:, 2] - cz; R = np.interp(np.arctan2(z, x), b0, r0) * k * f; rr = np.hypot(x, z) / R; t = np.clip((V[:, 1] - a) / (b - a), 0, 1); t = t * t * (3 - 2 * t); top = np.clip((V[:, 1] - (b if tp is None else tp)) / .15, 0, 1)
    q = np.where(rr > .55, 1 + t * ((1 - .10 * top) / np.maximum(rr, 1e-6) - 1), 1); V[:, 0] = x * q; V[:, 2] = cz + z * q; return V
def nrm(g): return trimesh.Trimesh((g.vertices - g.bounds.mean(0)) / g.extents, g.faces, process=False, visual=g.visual)
WL = .356 * (.372 / .356) ** (eff('tor', G) / 25); kt = W["UpperTorso"] / wid("UpperTorso") * 1.91 / WL; wa = .602 + .032 * G / 25
def band(yu):    # torso outline (hull) at the height this ring sits, in waistband units
    ty = max(.53, .712 + (-.035 + yu * .2212) / (1 - wa) * 2.086); s = trimesh.intersections.mesh_plane(LO["UpperTorso"], [0, 1, 0], [0, ty, 0]).reshape(-1, 3); P = np.c_[s[:, 0], s[:, 2] + .03]; P = np.r_[P, P * [-1, 1]]; from scipy.spatial import ConvexHull; e = ConvexHull(P).equations; q = 0
    for o in (-.55, -.3, 0, .3, .55): t = th + o * np.abs(np.diff(th)).min(); u = np.c_[np.cos(t), np.sin(t)] @ e[:, :2].T; q = np.maximum(q, np.where(u > 1e-9, -e[:, 2] / np.maximum(u, 1e-9), 9).min(1))      # r50: each ring point covers the widest spot near it, so no torso corner pokes through
    return q * kt
B = band(.12); B2 = np.clip(band(.17), B, B * 1.12); c_, s_ = np.cos(th), np.sin(th); bz = np.abs(B * s_).max() * 1.045; R = []      # straight-sided band, then the hips
hip = lambda w, f, n: (np.abs(c_ / w) ** n + np.abs(s_ / f) ** n) ** (-1 / n); hw = max(.94 * hip0(G) / WL, np.abs(B * c_).max() * 1.02)      # r48: slim hips, the thighs come out from under the band
e_ = lambda f, t: f * B * (1 - t) + hip(hw, bz * 1.01, 2.5) * t
fl = lin(FLARE, G) - 1      # r48 v4: big stages flare a little into the thigh, so there is no step
def hp_(w, f): return hip(hw * w * (1 - .07 * THI_F), bz * 1.01 * f * (1 - .16 * THI_F), 2.4)      # r48: below the band the hips tuck in, front and back, so the thighs and glutes rise over them (no bowl rim)
for y, q in ((.17, B2 * .995), (.160, B2 * 1.022), (.112, np.maximum(B * 1.022, B2 * 1.022)), (.100, B * 1.012), (.088, B * 1.018), (.04, e_(1.02, .15)), (-.01, e_(1.02, .42)), (-.055, (1 - .03 * THI_F) * e_(1.01, .72) * (1 - .05 * np.abs(s_)) * (1 + .4 * fl * np.abs(c_) ** 2)), (-.105, hp_(.99 + .8 * fl, .88 - .10 * THI_F)), (-.155, hp_(1 + fl, .78 - .20 * THI_F)), (-.21, hp_(.97 + fl, .64 - .24 * THI_F)), (-.26, hp_(.72, .46 - .22 * THI_F))): R.append(np.c_[q * c_, y + .035 * np.clip((-.02 - y) / .24, 0, 1) * np.abs(c_) ** 1.5, q * s_])
print('HIPS needs', LV, '%.4f has %.4f' % (max(np.abs(r[:, 0]).max() for r in R) * WL / .94, width('LowerTorso', G))); print('hipmax', LV, '%.4f' % max(np.abs(r[:, 0]).max() for r in R), 'hw %.4f fl %.4f' % (hw, fl)); print('band', LV, 'half width %.3f' % np.abs(R[2][:, 0]).max(), 'front %.3f back %.3f hips %.3f %.3f' % (R[2][:, 2].max(), -R[2][:, 2].min(), hw, bz))
put("LowerTorso", R, tpl("LowerTorso"))
out.export(f"{H}/raw_{LV}.glb"); json.dump(dict(tier="24", G=G, d=DP, ext=EXT, joints=JNT), open(f"{H}/tab_{LV}.json", "w")); json.dump(CRE, open(f"{H}/cre_{LV}.json", "w"))
print(LV, "tris", sum(len(x.faces) for x in out.geometry.values()), {n: len(m.faces) for n, m in LO.items()}, "elbow eq %.2f hem k %.2f" % (eq, kl), "UA %.2f LA %.2f UT %.2f UL %.2f LL %.2f" % tuple(wid(n) for n in ("UpperArm", "LowerArm", "UpperTorso", "UpperLeg", "LowerLeg")))

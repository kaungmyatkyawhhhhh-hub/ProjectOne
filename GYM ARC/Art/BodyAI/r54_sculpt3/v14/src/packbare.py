# packbare.py <letters|all> <out name> [reference letter, default y] : every stage for the upload.
#   <name>_1.glb, _2.glb ..  per stage L<l>_<Part> (10 clothed parts, clothing uv) + F<l>_<Part> (6 bare parts: both upper arms, forearms, shins; the ONE shared uv), no pictures in them, each file under 19 MB. No F for stage 0: it is the exact stock body
#   <name>_maps.glb          three small squares (UpperArm, LowerArm, LowerLeg) that carry the maps once: normal + roughness. PICTURE SHEET RULE, 23 Dec: no colour picture anywhere, no fitted sheet for chest, belly, back, hips, glutes or thighs
#   <name>_tables.luau       J + W for BodyMassBuilder, read from the built bodies, not from constants
# Stops if a stage's triangle list is not the reference's (the uv is stored per triangle corner), if the maps were baked on another body, or if the skin is outside roughness .80 to .95 (no gloss). Env: MAXMB (default 18.5).
import sys, os, json, numpy as np, trimesh; from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rig30; from sametris import P9, label, tear
FINE = ('UpperArm', 'LowerArm', 'LowerLeg'); BARE = [p for p in P9 if p.replace('Right', '').replace('Left', '') in FINE]
A_, N = sys.argv[1:3]; R = sys.argv[3] if len(sys.argv) > 3 else 'y'; LS = ['z'] + [chr(97 + i) for i in range(25)] if A_ == 'all' else A_.split(','); MAX = float(os.environ.get('MAXMB', 18.5)) * 2 ** 20; U = 5.3; have = lambda l: os.path.exists(f'{H}/body_{l}.npz'); src_ = lambda l: l if have(l) else 'a' if l == 'z' else sys.exit(f'STOP: stage {l} is not built')
TV = trimesh.visual.TextureVisuals; PBR = trimesh.visual.material.PBRMaterial; WHITE = PBR(name='plain', baseColorFactor=[255] * 4); B = np.load(f'{H}/bare_{R}.npz'); BD = np.load(f'{H}/body_{R}.npz'); LB = {p: label(BD[p + '_V'], BD[p + '_F']) for p in P9}; UV = {p: B[p.replace('Right', '').replace('Left', '') + '_UV'] for p in BARE}; UV = {p: u[:, ::-1] if p.startswith('Left') else u for p, u in UV.items()}
RO = {}
for p in BARE:      # the maps belong to this body, and the skin is not glossy?
    n = p.replace('Right', '').replace('Left', ''); q = BD[p + '_V'][BD[p + '_F']]
    if p.startswith('Left'): continue
    if len(UV[p]) != len(q) or not np.array_equal(B[n + '_F'], BD[p + '_F']): sys.exit(f'STOP: {p}: the maps were baked on another triangle list; run micro54.py {R}')
    g = np.abs(np.abs(B[n + '_P'][..., 0]) - np.abs(q[..., 0])).max() + np.abs(B[n + '_P'][..., 1:] - q[..., 1:]).max()
    if g > .02: print(f'WARNING: {p}: this body moved {g:.3f} since the maps were baked')
    RO[n] = Image.open(f'{H}/micro/{n}_r.png').convert('L'); c = UV[p].mean(1); k = RO[n].size[0]; r = np.asarray(RO[n])[((1 - c[:, 1]) * k).astype(int).clip(0, k - 1), (c[:, 0] * k).astype(int).clip(0, k - 1)] / 255
    if r.min() < .795 or r.max() > .955: sys.exit(f'STOP: {n}: skin roughness {r.min():.2f} to {r.max():.2f}, must stay between .80 and .95 (no gloss)')
def corners(P, Nn, uv, col):      # weld equal corners, drop zero triangles; mesh centred on its own box, like kitbare.py
    a = np.concatenate([P, Nn, uv, col], -1).reshape(-1, 11); u, inv = np.unique(np.round(a, 5), axis=0, return_inverse=True); f = inv.ravel().reshape(-1, 3); w = u[:, :3][f]; f = f[np.linalg.norm(np.cross(w[:, 1] - w[:, 0], w[:, 2] - w[:, 0]), axis=1) > 1e-9]
    m = trimesh.Trimesh(u[:, :3], f, vertex_normals=u[:, 3:6], process=False, visual=TV(uv=u[:, 6:8], material=WHITE)); m.visual.vertex_attributes['color'] = np.c_[u[:, 8:11], np.full(len(u), 255)].astype(np.uint8); return m
size = lambda m: len(m.vertices) * 36 + len(m.faces) * 12 + 900      # bytes in the glb: place, normal, uv, colour + corners + its own header text
o, files, used, tris = trimesh.Scene(), [], 0, {}
def flush():
    global o, used
    if not len(o.geometry): return
    f = f'{H}/{N}_{len(files) + 1}.glb'; o.export(f); mb = os.path.getsize(f) / 2 ** 20; files.append(f); print(f'{os.path.basename(f)}: {len(o.geometry)} meshes, {mb:.2f} MB'); o = trimesh.Scene(); used = 0
    if mb > 19: sys.exit('STOP: over 19 MB')
for l in LS:
    s = src_(l); D = np.load(f'{H}/body_{s}.npz'); g0 = {n.split('_', 1)[1]: g for n, g in trimesh.load(f'{H}/Body30{s}.glb', process=False).geometry.items()}; new = []; bad = [(p, len(D[p + '_F']), t) for p in P9 for t in [tear(D[p + '_V'], D[p + '_F'], LB[p])] if t > 1e-3]
    if bad: sys.exit(f'STOP: stage {l} does not have the triangle list of {R}: ' + ', '.join(f'{p} ({n} triangles, corners torn {t:.2f} of the part)' for p, n, t in bad) + '. Build every stage from one base with the ankle fix (cuff.py).')
    q = rig30.W54.get(str(rig30.stage(s))) or sys.exit(f'STOP: w54.json has no widths for stage {l}'); far = max(abs(float(np.ptp(D[('' if 'Torso' in k else 'Right') + k + '_V'][:, 0])) / U - q[k]) for k in ('UpperTorso', 'LowerTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'))
    if far > .001: sys.exit(f'STOP: stage {l}: w54.json is from another build (width off by {far:.3f} of the height)')
    for k, g in g0.items(): new.append((f'L{l}_{k}', g))
    for p in BARE if l != 'z' else []:
        F, V = D[p + '_F'], D[p + '_V']; col = np.asarray(g0[p].visual.vertex_attributes['color']); assert len(col) == len(V), (l, p); new.append((f'F{l}_{p}', corners((V - (V.max(0) + V.min(0)) / 2)[F], D[p + '_N'][F], UV[p], col[F][..., :3])))
    c_ = {n: len(m.faces) for n, m in new}; tris[l] = [sum(v for n, v in c_.items() if n[0] == 'L'), sum(c_.get('F' + n[1:], v) for n, v in c_.items() if n[0] == 'L')]; b = sum(size(m) for _, m in new)
    if used + b > MAX: flush()
    for n, m in new: o.add_geometry(m, node_name=n, geom_name=n)
    used += b
flush(); print('triangles per body without the stock hands, feet and head: clothed %d to %d, with bare limbs %d to %d' % tuple(f_(t[i] for t in tris.values()) for i in (0, 1) for f_ in (min, max))); assert max(max(t) for t in tris.values()) <= 12000
# ---- the maps, once
o = trimesh.Scene()
for i, n in enumerate(FINE):
    v = np.array([[-.5, 0, -.5], [-.5, 0, .5], [.5, 0, .5], [.5, 0, -.5]]) + [i * 1.2, 0, 0]; r = RO[n]; z = Image.new('L', r.size, 0)
    m = PBR(name=f'Map_{n}', normalTexture=Image.open(f'{H}/micro/{n}_n.png').convert('RGB'), metallicRoughnessTexture=Image.merge('RGB', (z, r, z)), metallicFactor=1.0, roughnessFactor=1.0, baseColorFactor=[255] * 4)      # no colour picture: the part's own skin colour shows
    o.add_geometry(trimesh.Trimesh(v, [[0, 1, 2], [0, 2, 3]], vertex_normals=[[0, 1, 0]] * 4, process=False, visual=TV(uv=[[0, 1], [0, 0], [1, 0], [1, 1]], material=m)), node_name=f'Map_{n}', geom_name=f'Map_{n}')
o.export(f'{H}/{N}_maps.glb'); print(f'{N}_maps.glb: {len(FINE)} sets (normal + roughness), {os.path.getsize(f"{H}/{N}_maps.glb") / 2 ** 20:.2f} MB, {RO[FINE[0]].size[0]} px')
# ---- numbers for the Studio builder, all read from the built bodies
O = [('RightUpperArm', 'Shoulder'), ('RightUpperArm', 'Elbow'), ('RightLowerArm', 'Elbow'), ('RightLowerArm', 'Wrist'), ('RightHand', 'Wrist'), ('UpperTorso', 'Shoulder'), ('UpperTorso', 'Neck'), ('UpperTorso', 'Waist'), ('RightUpperLeg', 'Hip'), ('RightUpperLeg', 'Knee'), ('RightLowerLeg', 'Knee'), ('RightLowerLeg', 'Ankle'), ('RightFoot', 'Ankle')]
ST = rig30.STOCK; f4 = lambda v: '{' + ','.join(('%.4f' % x).rstrip('0').rstrip('.') for x in v) + '}'; T = {l: json.load(open(f'{H}/tab_{src_(l)}.json')) for l in LS}; Y = {l: {k: v[1] / U for k, v in json.loads(str(np.load(f'{H}/body_{src_(l)}.npz')['J'])).items()} for l in LS}; g_ = lambda l: T[l]['G']
def jp(l, p, j): k = p.replace('Right', ''); return [ST[k][1][i] / ST[k][0][i] for i in range(3)] if k in ST else T[l]['joints'][p][j]
wid = lambda k, l: ST[k][0][0] * (rig30.hs if k == 'Hand' else rig30.fs)(g_(l)) / 4.264 if k in ST else rig30.width(k, g_(l))
J = 'local J={' + ',\n'.join(l + '={' + ','.join('%g' % round(x, 4 if 'Hand' not in p and 'Foot' not in p else 5) for p, j in O for x in jp(l, p, j)) + '}' for l in LS) + '}\n'
W = 'local W={' + ',\n'.join(k + '=' + f4(wid(k, l) for l in LS) for k in ('UpperTorso', 'LowerTorso', 'UpperArm', 'LowerArm', 'Hand', 'UpperLeg', 'LowerLeg', 'Foot', 'HX')) + ',\nSW=' + f4(rig30.shspan(g_(l)) for l in LS) + ',\nLTH=' + f4(rig30.lt(g_(l))[0] for l in LS) + ',LTC=' + f4(rig30.lt(g_(l))[1] for l in LS) + ',NK=' + f4(Y[l]['Neck'] for l in LS)
a, b = min(LS, key=g_), max(LS, key=g_); ga, gb = g_(a), g_(b); E2 = lambda k: (lambda p, q: [p - (q - p) * ga / (gb - ga), p + (q - p) * (25 - ga) / (gb - ga)] if gb > ga else [p, p])(Y[a][k], Y[b][k]); hy = ST['Hand'][0][1] / 4.264 * (ST['Hand'][1][1] / ST['Hand'][0][1] + .5); wr = E2('Wrist')
off = {k: max(abs(Y[l][k] - (E2(k)[0] + (E2(k)[1] - E2(k)[0]) * g_(l) / 25)) for l in LS if l != 'z') * U for k in ('Hip', 'Knee', 'Ankle', 'Waist', 'Shoulder', 'Elbow', 'Wrist')}; print('joint heights sent as a straight line from stage 0 to 25: off by at most %.4f stud (%s)' % max((v, k) for k, v in off.items())); assert max(off.values()) < .02, off
W += ',\nJ={' + ','.join(f'{n}={f4(E2(k))}' for n, k in (('hip', 'Hip'), ('knee', 'Knee'), ('ank', 'Ankle'), ('wa', 'Waist'), ('sh', 'Shoulder'), ('el', 'Elbow'), ('wr', 'Wrist'))) + f',hb={f4([wr[0] - hy * rig30.hs(0), wr[1] - hy * rig30.hs(25)])}' + '}}\n'
open(f'{H}/{N}_tables.luau', 'w').write(('' if len(LS) == 26 else f'-- TEST: only stages {",".join(LS)}\n') + J + W); print('tables for', len(LS), 'stages', '(z = a copy of a: the installer puts the stock body there)' if 'z' in LS and not have('z') else '')

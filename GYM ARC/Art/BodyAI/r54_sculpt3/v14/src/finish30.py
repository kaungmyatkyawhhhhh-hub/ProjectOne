# r53 colours: NO painted crease lines. Only (1) a wide soft shade where the shape really is deep, (2) a soft top light. Skin shadows go warm, cloth stays neutral.
import json, sys, os, numpy as np, trimesh
from scipy.spatial import cKDTree
H = os.path.dirname(os.path.abspath(__file__)); L = sys.argv[1]; T = json.load(open(f"{H}/tab_{L}.json")); DD = T["d"]; AO = json.load(open(f"{H}/ao_{L}.json")); out = trimesh.Scene()
for n, g in trimesh.load(f"{H}/raw_{L}.glb").geometry.items():
    q, p = map(np.array, AO[n]); D, i = cKDTree(p).query(g.vertices); assert D.max() < .01, (n, D.max()); k = n.split('_', 1)[1].replace('Right', '').replace('Left', ''); torso = "Torso" in n; d = min(DD[k], 1.0)
    V, N = g.vertices.view(np.ndarray), g.vertex_normals.view(np.ndarray); ao = q[i, 0]; tr = cKDTree(V); m = min(48, len(V)); dd, j = tr.query(V, k=m); w = np.exp(-(dd / .11) ** 2) * np.clip((N[:, None] * N[j]).sum(-1), 0, 1); ao = (ao[j] * w).sum(1) / w.sum(1)      # wide, no lines
    lo = np.percentile(ao, 25); ao = np.clip((ao - lo) / max(.10, np.percentile(ao, 97) - lo), 0, 1.15); y = V[:, 1]; cap = np.abs(y - np.where(y > 0, y.max(), y.min())) < .01
    dk = .35 + .65 * d ** .7; amt = dict(UpperTorso=.27, LowerTorso=.12, UpperLeg=.30).get(k, .27); c = 1 - amt * dk * ao; form = 1 - (.26 if torso else .24) * dk * np.clip((.40 - N[:, 1]) / 1.4, 0, 1) ** 1.15; c = np.clip(c * np.where(cap, 1, form), .52, 1)
    if k in ("LowerArm", "LowerLeg"): t = np.clip((y - y.min()) / np.ptp(y) / .30, 0, 1); c = 1 - (1 - c) * t * t * (3 - 2 * t)      # plain skin at the wrist / ankle: the stock hands and feet have no baked shade
    col = np.c_[c, c ** 1.30, c ** 1.55, np.ones(len(c))]
    if torso or k == "UpperLeg": col[:, :3] = c[:, None]
    m = trimesh.Trimesh(g.vertices, g.faces, vertex_normals=g.vertex_normals.copy(), process=False, visual=trimesh.visual.TextureVisuals(uv=g.visual.uv, material=g.visual.material)); m.visual.vertex_attributes["color"] = (col * 255).round().astype(np.uint8); out.add_geometry(m, node_name=n, geom_name=n)
out.export(f"{H}/Body30{L}.glb")

# Finds the camera of sheet/leviathan_head_gemini.jpg against the raw head mesh (silhouette fit), saves mesh/head_fit.json. Head frame after turn: nose +Y, up +Z.
import numpy as np, trimesh, cv2, json
from scipy.optimize import minimize
m = trimesh.load('C:/Users/kaung/ai3d/out/leviathan_head.glb', force='mesh'); V = np.asarray(m.vertices)
print('glb bounds', V.min(0), V.max(0))
a = cv2.imread('C:/Users/kaung/ai3d/out/leviathan_head_in.png', cv2.IMREAD_UNCHANGED)[..., 3] > 128; print(a.shape)
A = cv2.resize(a.astype(np.uint8), (256, 256), interpolation=cv2.INTER_AREA).astype(bool); K = 256 / a.shape[0]
dt_o = cv2.distanceTransform((~A).astype(np.uint8), cv2.DIST_L2, 5)
P = V[np.random.default_rng(0).choice(len(V), 60000, False)]
def proj(p, V):  # glTF frame: y up, find facing by azimuth
    az, el, ro, s, tx, ty, per = p; c, q = np.cos(az), np.sin(az); x = V[:, 0] * c - V[:, 2] * q; z = V[:, 0] * q + V[:, 2] * c; y = V[:, 1]
    c, q = np.cos(el), np.sin(el); y, z = y * c - z * q, y * q + z * c  # z toward camera
    k = 1 / (1 - per * z); x, y = x * k, y * k; c, q = np.cos(ro), np.sin(ro); x, y = x * c - y * q, x * q + y * c
    return 128 + tx + s * x, 128 + ty - s * y, z
def cost(p):
    u, v, _ = proj(p, P); iu, iv = np.clip(u, 0, 255).astype(int), np.clip(v, 0, 255).astype(int); B = np.zeros((256, 256), np.uint8); B[iv, iu] = 1; B = cv2.morphologyEx(B, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)).astype(bool)
    return 1 - (A & B).sum() / (A | B).sum() + .002 * dt_o[iv, iu].mean()
best = []
ys, xs = np.where(A); s0 = 0
for az in np.radians(np.arange(0, 360, 20)):
    for el in np.radians([0, 15, 30]):
        u, v, _ = proj((az, el, 0, 1, 0, 0, 0), P); s = (np.ptp(xs) / np.ptp(u) + np.ptp(ys) / np.ptp(v)) / 2; u, v, _ = proj((az, el, 0, s, 0, 0, 0), P)
        p = [az, el, 0, s, (xs.min() + xs.max() - u.min() - u.max()) / 2, (ys.min() + ys.max() - v.min() - v.max()) / 2, 0]; best.append((cost(p), p))
best.sort(key=lambda t: t[0]); print([(round(c, 3), round(np.degrees(p[0])), round(np.degrees(p[1]))) for c, p in best[:5]])
res = None
for c, p in best[:4]:
    p = np.array(p); sc = np.array([.15, .15, .08, 8, 5, 5, .12])
    for _ in range(3):
        r = minimize(lambda q: cost(p + q * sc), np.zeros(7), method='Nelder-Mead', options=dict(maxiter=260, initial_simplex=np.vstack([np.zeros(7), np.eye(7)]))); p = p + r.x * sc; sc = sc * .4
    print(round(r.fun, 4), np.round(p, 3)); res = min(res or (9, 0), (r.fun, list(p)))
json.dump(dict(cost=res[0], p=res[1], size=a.shape[0]), open('mesh/head_fit.json', 'w'))
img = cv2.imread('C:/Users/kaung/ai3d/out/leviathan_head_in.png')[:, :, :3]; u, v, z = proj(res[1], V); o = np.zeros_like(img); od = np.argsort(z); N = np.asarray(m.vertex_normals); l = (np.clip(N @ np.array([.4, .8, .45]), 0, 1) * 200 + 40)[od]
o[np.clip(v / K, 0, a.shape[0] - 1).astype(int)[od], np.clip(u / K, 0, a.shape[0] - 1).astype(int)[od]] = l[:, None]
cv2.imwrite('gate/_fit.jpg', np.hstack([img, o, cv2.addWeighted(img, .5, o, .5, 0)]))

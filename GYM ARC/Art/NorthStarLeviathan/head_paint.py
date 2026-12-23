# Colours every raw head vertex from the picture (visible, facing, away from outlines), mirrors, fills the rest from the nearest painted neighbour. -> mesh/head_paint.npz
import numpy as np, trimesh, cv2, json
from scipy.spatial import cKDTree
m = trimesh.load('C:/Users/kaung/ai3d/out/leviathan_head.glb', force='mesh'); V = np.asarray(m.vertices, float); N = np.asarray(m.vertex_normals, float); F = np.asarray(m.faces); J = json.load(open('mesh/head_fit.json')); S = J['size']
def rot(p, V):
    az, el, ro = p[:3]; c, q = np.cos(az), np.sin(az); x = V[:, 0] * c - V[:, 2] * q; z = V[:, 0] * q + V[:, 2] * c; y = V[:, 1]; c, q = np.cos(el), np.sin(el); return x, y * c - z * q, y * q + z * c
def proj(p, V):
    x, y, z = rot(p, V); k = 1 / (1 - p[6] * z); x, y = x * k, y * k; c, q = np.cos(p[2]), np.sin(p[2]); x, y = x * c - y * q, x * q + y * c; return (128 + p[4] + p[3] * x) * S / 256, (128 + p[5] - p[3] * y) * S / 256, z
im = cv2.imread('C:/Users/kaung/ai3d/out/leviathan_head_in.png', cv2.IMREAD_UNCHANGED); rgb = im[..., 2::-1].astype(np.uint8); al = im[..., 3] > 200
def look(V, N):
    u, v, z = proj(J['p'], V); iu, iv = np.clip(np.round(u), 0, S - 1).astype(int), np.clip(np.round(v), 0, S - 1).astype(int)
    G = 512; k = G / S; zb = np.full((G, G), -9.); fc = V[F].mean(1); a, b, fz = proj(J['p'], fc); 
    for q, r, d in ((u, v, z), (a, b, fz)): np.maximum.at(zb, (np.clip(r * k, 0, G - 1).astype(int), np.clip(q * k, 0, G - 1).astype(int)), d)
    zb = cv2.morphologyEx(zb.astype(np.float32), cv2.MORPH_CLOSE, np.ones((3, 3))); jump = (cv2.dilate(zb, np.ones((5, 5))) - cv2.erode(zb, np.ones((5, 5)))) > .16
    safe = cv2.erode(al.astype(np.uint8), np.ones((9, 9))) > 0; ku, kv = np.clip(u * k, 0, G - 1).astype(int), np.clip(v * k, 0, G - 1).astype(int)
    vis = z > zb[kv, ku] - .03; nz = rot(J['p'], N)[2]; w = np.where(vis & safe[iv, iu], np.clip(nz, 0, 1), 0); w = np.where(jump[kv, ku], w * .45, w); return cv2.GaussianBlur(rgb, (0, 0), .8)[iv, iu], w
mir = np.array([1, 1, -1.]); c1, w1 = look(V, N); T = cKDTree(V); 
# mirrored copy: the colour of the mirrored point, read from the picture through the nearest vertex there
d, i = T.query(V * mir); c2, w2 = c1[i], np.where(d < .03, w1[i], 0); near = V[:, 2] * np.sign(rot(J['p'], np.array([[0, 0, 1.]]))[2][0]) 
use2 = w2 > w1 + .08; C = np.where(use2[:, None], c2, c1).astype(float); W = np.where(use2, w2, w1); ok = W > .22
print('painted', ok.mean()); Q = np.hstack([V, N * .10]); d, i = cKDTree(Q[ok]).query(Q[~ok], k=12); C[~ok] = np.median(C[ok][i], axis=1)
hsv = cv2.cvtColor(C.astype(np.uint8)[None], cv2.COLOR_RGB2HSV)[0]; eye = (hsv[:, 0] > 90) & (hsv[:, 0] < 108) & (hsv[:, 2] > 175) & (V[:, 1] > 0)
print('eye verts', eye.sum(), V[eye].mean(0), V[eye & (V[:, 2] > 0)].min(0), V[eye & (V[:, 2] > 0)].max(0))
for x in (-.1, -.2, -.3, -.4, -.5): s = np.abs(V[:, 0] - x) < .01; core = s & (np.abs(V[:, 2]) < .5) & (V[:, 1] < .45); print(x, 'y', V[core][:, 1].min().round(2), V[core][:, 1].max().round(2), 'half w', np.abs(V[core][:, 2]).max().round(2))
np.savez('mesh/head_paint.npz', C=C / 255, eye=eye, V=V)

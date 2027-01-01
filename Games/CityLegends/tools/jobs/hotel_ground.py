"""python tools/jobs/hotel_ground.py  -> build/swarm33/jobs/hotel/sedona.npz + .png: ground heights and walls of the Sedona's court, from the model files"""
import sys, numpy as np
sys.path.insert(0, 'build/swarm31/hotels')
import sedona_old
from PIL import Image, ImageDraw
X0, X1, Z0, Z1, S = 34750, 34960, 26400, 27010, 3
W, H = (X1-X0)*S, (Z1-Z0)*S
Y = np.full((H, W), -1e9); N = np.zeros((H, W), int); B = np.zeros((H, W), bool); names = ['']
for n, T, _ in sedona_old.load():
    names.append(n); k = len(names)-1
    for t in np.asarray(T):
        if t[:, 0].max() < X0 or t[:, 0].min() > X1 or t[:, 2].max() < Z0 or t[:, 2].min() > Z1 or t[:, 1].min() > 62: continue
        m = np.cross(t[1]-t[0], t[2]-t[0]); L = np.linalg.norm(m)
        if L < 1e-9: continue
        if abs(m[1]) < .5*L:  # a wall: between 1.5 and 8 over the court
            if t[:, 1].max() > 50.5 and t[:, 1].min() < 54:
                for s in np.linspace(0, 1, 60):
                    for a, b in ((0, 1), (1, 2), (2, 0)):
                        p = t[a]*(1-s)+t[b]*s; i, j = int((p[2]-Z0)*S), int((p[0]-X0)*S)
                        if 0 <= i < H and 0 <= j < W and p[1] > 48: B[i, j] = True
            continue
        if t[:, 1].min() > 52: continue
        x, z = (t[:, 0]-X0)*S-.5, (t[:, 2]-Z0)*S-.5
        x0, x1, z0, z1 = max(0, int(np.ceil(x.min()))), min(W-1, int(x.max())), max(0, int(np.ceil(z.min()))), min(H-1, int(z.max()))
        if x1 < x0 or z1 < z0: continue
        gx, gz = np.meshgrid(np.arange(x0, x1+1), np.arange(z0, z1+1)); d = (z[1]-z[2])*(x[0]-x[2])+(x[2]-x[1])*(z[0]-z[2])
        if abs(d) < 1e-9: continue
        a = ((z[1]-z[2])*(gx-x[2])+(x[2]-x[1])*(gz-z[2]))/d; b = ((z[2]-z[0])*(gx-x[2])+(x[0]-x[2])*(gz-z[2]))/d; c = 1-a-b
        ok = (a >= -1e-6) & (b >= -1e-6) & (c >= -1e-6); y = a*t[0, 1]+b*t[1, 1]+c*t[2, 1]
        s = Y[z0:z1+1, x0:x1+1]; q = N[z0:z1+1, x0:x1+1]; u = ok & (y > s); s[u] = y[u]; q[u] = k
np.savez_compressed('build/swarm33/jobs/hotel/sedona.npz', Y=Y, B=B, N=N, names=np.array(names))
v = np.clip((Y-40)/12, 0, 1); im = np.stack([v*230, v*210+10, (1-v)*120+60], -1).astype(np.uint8); im[Y < 0] = (15, 35, 15)
rng = np.random.RandomState(3).randint(-28, 28, (len(names), 3)); im = np.clip(im.astype(int)+rng[N]*(Y > 0)[..., None], 0, 255).astype(np.uint8); im[B] = (230, 40, 40)
im = Image.fromarray(im); d = ImageDraw.Draw(im)
for x in range(X0, X1, 20): d.line([((x-X0)*S, 0), ((x-X0)*S, H)], fill=(70, 70, 70)); d.text(((x-X0)*S+2, 2), str(x), fill=(255, 255, 0))
for z in range(Z0, Z1, 20):
    d.line([(0, (z-Z0)*S), (W, (z-Z0)*S)], fill=(70, 70, 70)); d.text((2, (z-Z0)*S+2), str(z), fill=(255, 255, 0))
im.save('build/swarm33/jobs/hotel/sedona.png')
for n, c in zip(*np.unique(N, return_counts=True)): print(names[n], c, round(float(Y[N == n].mean()), 1))

# Draw the model's triangles ortho at the sheet's pixel scale (painter's order, simple light) and compare.
import json, numpy as np, cv2
D = json.load(open('tris.json'))
sh = cv2.imread('sheet_turnaround_v1.jpeg')
H, W = sh.shape[:2]
L = np.array([0.35, -0.75, 0.55]); L /= np.linalg.norm(L)
def draw(proj, depth):
    img = np.zeros((H, W, 3), np.uint8); img[:] = (255, 0, 255)
    polys = []
    for name, o in D.items():
        v = np.array(o['v']); h = o['hex'].lstrip('#'); col = np.array([int(h[4:6],16), int(h[2:4],16), int(h[0:2],16)], float)
        for t in o['t']:
            p = v[t]; n = np.cross(p[1]-p[0], p[2]-p[0]); nn = np.linalg.norm(n)
            if nn == 0: continue
            n /= nn
            shade = 0.72 + 0.28 * max(-1, min(1, n @ L))
            polys.append((depth(p).mean(), proj(p), np.clip(col * shade, 0, 255)))
    polys.sort(key=lambda x: -x[0])
    for _, q, c in polys:
        cv2.fillPoly(img, [np.round(q).astype(np.int32)], tuple(int(x) for x in c), lineType=cv2.LINE_AA)
    return img
s = 4.2/510
# Blender (x, y, z) = Roblox (X, -Z, Y). Front: camera at -Y looking +Y.
front = draw(lambda p: np.stack([625 + p[:,0]/s, 399 - p[:,2]/s], 1), lambda p: p[:,1])
s2 = 2.32/266
# right side: viewer at +X; screen side (Roblox +Z = Blender -Y) on the left. px = 884 + (1.0 - Z)/s2, Z = -y
side = draw(lambda p: np.stack([884 + (1.0 + p[:,1])/s2, 771 - p[:,2]/s2], 1), lambda p: -p[:,0])
def mask(im):
    b,g,r=[im[:,:,i].astype(np.int16) for i in range(3)]
    m=(~((r>200)&(b>150)&(g<90))).astype(np.uint8)
    return cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8)).astype(bool)
ms = mask(sh)
for name, r, (x0,y0,x1,y1) in (('front', front, (270,30,980,430)), ('side', side, (840,430,1150,800))):
    a = ms[y0:y1,x0:x1]; b = mask(r)[y0:y1,x0:x1]
    print(name, 'IoU %.3f' % ((a&b).sum()/max(1,(a|b).sum())))
    diff = np.zeros((y1-y0,x1-x0,3),np.uint8); diff[a&~b]=(0,0,255); diff[b&~a]=(255,128,0); diff[a&b]=(90,90,90)
    cv2.imwrite('gate/compare_%s.png'%name, np.hstack([sh[y0:y1,x0:x1], r[y0:y1,x0:x1], diff]))

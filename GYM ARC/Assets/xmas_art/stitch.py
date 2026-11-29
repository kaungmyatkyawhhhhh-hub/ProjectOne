# Merge rotation-only Roblox camera tiles into one rectilinear frame (exact homography: same camera centre).
# usage: python stitch.py spec.json out.png   spec = {target:{fov,w,h,R}, rect:[x0,y0,x1,y1], tiles:[{file,fov,R}]}
import json, sys, numpy as np, cv2
spec = json.load(open(sys.argv[1]))
S = np.diag([1.0, -1.0, -1.0])  # Roblox camera (x right, y up, looks -z) -> pinhole (x right, y down, z forward)
def K(fov, w, h):
    f = (h / 2) / np.tan(np.radians(fov) / 2)
    return np.array([[f, 0, w / 2], [0, f, h / 2], [0, 0, 1.0]])
T = spec["target"]; W, H = T["w"], T["h"]
KT, RT = K(T["fov"], W, H), np.array(T["R"])
x0, y0, x1, y1 = spec["rect"]
acc = np.zeros((H, W, 3)); wsum = np.zeros((H, W))
for t in spec["tiles"]:
    img = cv2.imread(t["file"])[y0:y1, x0:x1].astype(np.float64)
    h, w = img.shape[:2]
    M = K(t["fov"], w, h) @ S @ np.array(t["R"]).T @ RT @ S @ np.linalg.inv(KT)  # target px -> tile px
    yy, xx = np.mgrid[0:h, 0:w]
    feather = np.minimum(np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy)).astype(np.float64)
    feather = np.maximum(np.clip(feather / 60.0, 0, 1) ** 2, 1e-4)  # tile edges still count where nothing else covers
    warp = cv2.warpPerspective(img, M, (W, H), flags=cv2.INTER_CUBIC | cv2.WARP_INVERSE_MAP, borderValue=0)
    wt = cv2.warpPerspective(feather, M, (W, H), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP, borderValue=0)
    acc += warp * wt[..., None]; wsum += wt
gy, gx = np.nonzero(wsum < 1e-6)
if len(gy): print("gap rows", gy.min(), gy.max(), "cols", gx.min(), gx.max(), len(gy))
assert len(gy) < 0.001 * W * H, "gap in coverage"
wsum = np.maximum(wsum, 1e-6)
out = np.clip(acc / wsum[..., None], 0, 255).astype(np.uint8)
cv2.imwrite(sys.argv[2], out)
print("ok", out.shape)

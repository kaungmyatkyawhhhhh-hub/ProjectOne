# Silhouette + section IoU of the moulded plate (plate_mesh_v2.py profile) against the Gemini sheet (sheet/plate_moulded_sheet.png):
# FRONT: the face-on disc with the bore; SECTION: the cut through the centre (left side-section panel), both scaled to the
# sheet's own box (the sheet's plate is 0.136 D thick, ours 0.078 D: the section is compared in T/D units, i.e. the moulding
# layout, not the thickness). Writes check/iou_front.png, check/iou_section.png.
import cv2, numpy as np, json, sys, importlib.util
sys.argv = ["x"]
src = open("plate_mesh_v2.py", encoding="utf-8").read()
ns = {"math": __import__("math")}
exec(src[src.index("LIP, BAND"):src.index("def lathe")], ns)
ext = json.load(open("tex/ink/glyphs.json"))["extent"]["45"]
step, lip_in = min(0.245, ext[0] - 0.014), max(0.44, ext[1] + 0.012)
fp = ns["front_profile"](step, lip_in)
im = cv2.imread("sheet/plate_moulded_sheet.png")
mag = (im[:, :, 2] > 200) & (im[:, :, 1] < 80) & (im[:, :, 0] > 200)
def iou(a, b): return (a & b).sum() / max(1, (a | b).sum())
# --- section: sheet panel x 650..740 (the left side-section), y 25..495
pan = im[25:495, 650:745]
sm = (pan.min(2) > 205)  # the cut faces (flat white); the face colour and the chrome bore behind the cut are not the section
ys, xs = np.nonzero(sm)
sm = sm[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
H, W = sm.shape
poly_half = fp + [(-x, r) for x, r in reversed(fp)]
mine = np.zeros((H, W), np.uint8)
RIN = 0.105  # the insert flange (the sheet's is proud of the lip; ours stops flush) is left out of both
# the sheet's box is the insert flange's width; its lip is this share of it (measured row by row)
cols = [np.nonzero(sm[y])[0] for y in range(H)]
LIPW = np.median([c.max() - c.min() for c in cols[int(H * 0.02):int(H * 0.05)] if len(c)]) / (W - 1)
for sgn in (1, -1):  # upper and lower halves of the cut (r > 0 and r < 0)
    pts = np.array([[(x * LIPW + 0.5) * (W - 1), (0.5 - sgn * r) * (H - 1)] for x, r in poly_half], np.int32)
    cv2.fillPoly(mine, [pts], 1)
yy0 = np.broadcast_to(np.abs(np.arange(H)[:, None] / (H - 1) - 0.5) < RIN, mine.shape)
mine[yy0] = 0
sm = sm.copy(); sm[yy0] = 0
mine = mine.astype(bool)
s_iou = iou(mine, sm)
vis = np.zeros((H, W, 3), np.uint8); vis[sm] = (255, 255, 255); vis[mine & ~sm] = (0, 0, 255); vis[sm & ~mine] = (255, 0, 0)
cv2.imwrite("check/iou_section.png", cv2.resize(vis, (W * 4, H * 2), interpolation=cv2.INTER_NEAREST))
# --- front: the disc with its bore
fm = ~mag[:530, :620]; fm[:75, :170] = False  # (the FRONT label)
cs, _ = cv2.findContours(fm.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
(cx, cy), (ea, eb), _ = cv2.fitEllipse(max(cs, key=cv2.contourArea))
R = (ea + eb) / 4
yy, xx = np.mgrid[0:530, 0:620]
rr = np.hypot(xx - cx, yy - cy) / (2 * R)
mf = (rr <= 0.5) & (rr >= 0.055); mf[:75, :170] = False
f_iou = iou(mf, fm)
# the rings: radii of the sheet's step and lip lines vs ours (dark edge lines along 4 clean diagonals)
g = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY).astype(float)
rings = []
for deg in (225, 315, 135):
    a = np.radians(deg)
    prof = np.array([g[int(cy + q * np.sin(a)), int(cx + q * np.cos(a))] for q in range(int(R))])
    base = np.median(prof)
    rings.append([round(q / (2 * R), 3) for q in range(2, int(R) - 2) if prof[q] < base - 25 and prof[q] <= prof[q - 2:q + 3].min()])
print("sheet dark ring radii (of D) per diagonal:", rings)
print("SECTION IoU %.3f  FRONT IoU %.3f  (ours: step r %.3f, lip r %.3f, insert r 0.125; sheet rings: step 0.244, lip 0.444, insert 0.117)" % (s_iou, f_iou, step, lip_in))

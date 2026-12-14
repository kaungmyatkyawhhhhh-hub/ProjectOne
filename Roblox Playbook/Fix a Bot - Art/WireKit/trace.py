"""Trace the wire-kit sheet (sheet_exploded_v1.png): key the magenta, split parts,
measure lathe profiles (half-width per row) for the plug parts and radii from the jack top view.
Writes trace.json (the build reads it) and trace_debug.png."""
import json, numpy as np, cv2
img = cv2.imread("sheet_exploded_v1.png")
b, g, r = [img[..., i].astype(int) for i in range(3)]
mag = (r > 200) & (b > 200) & (g < 90)
fg = (~mag).astype(np.uint8)
# drop text: fill holes per component and keep only big blobs
n, lab, st, cen = cv2.connectedComponentsWithStats(fg, 8)
parts = []
for i in range(1, n):
    x, y, w, h, a = st[i]
    if a > 1500: parts.append((i, x, y, w, h, a))
dbg = img.copy()
out = {}
def solid(i):
    m = (lab == i).astype(np.uint8)
    cnts, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    s = np.zeros_like(m); cv2.drawContours(s, cnts, -1, 1, -1); return s
named = {}
for (i, x, y, w, h, a) in parts:
    cx = x + w / 2
    if 690 < cx < 840 and y < 700:   # plug column
        name = {True: None}[True]
        if y < 170: name = "Cable"
        elif y < 290: name = "StrainRelief"
        elif y < 480: name = "PlugBoot"
        else: name = "PlugPin"
    elif 760 < y + h / 2 < 920 and x < 1260:
        name = ("HexNut" if cx < 300 else "Washer" if cx < 480 else "JackCollar" if cx < 680 else
                "ContactInsert" if cx < 950 else "JackTop")
    elif x > 1290 and y > 700:
        name = "Grommet"
    else:
        continue
    named[name] = (i, x, y, w, h)
for name, (i, x, y, w, h) in named.items():
    s = solid(i)
    rows = []
    for yy in range(y, y + h):
        xs = np.nonzero(s[yy])[0]
        if len(xs): rows.append([int(yy), int(xs.min()), int(xs.max())])
    out[name] = {"bbox": [int(x), int(y), int(w), int(h)], "rows": rows}
    cv2.rectangle(dbg, (x, y), (x + w, y + h), (0, 255, 0), 2)
    cv2.putText(dbg, name, (x, y - 4), 0, 0.6, (0, 255, 0), 2)
# jack top view radii: hex across flats (width of hex bbox), collar red ring, black hole
x, y, w, h = named["JackTop"][1:]
crop = img[y:y + h, x:x + w].astype(int)
cyy, cxx = h // 2, w // 2
line = crop[cyy]
red = (line[:, 2] > 180) & (line[:, 1] < 90) & (line[:, 0] < 110)
dark = (line.sum(1) < 120)
rx = np.nonzero(red)[0]; dx = np.nonzero(dark[w // 4: 3 * w // 4])[0] + w // 4
out["JackTop"]["hex_w"] = int(w); out["JackTop"]["hex_h"] = int(h)
out["JackTop"]["collar_d"] = int(rx.max() - rx.min())
# inner black hole = longest dark run through the centre
runs, cur = [], []
for k in range(w):
    if dark[k] and abs(k - cxx) < w * 0.3: cur.append(k)
    elif cur: runs.append(cur); cur = []
if cur: runs.append(cur)
hole = max(runs, key=len)
out["JackTop"]["hole_d"] = len(hole)
json.dump(out, open("trace.json", "w"))
cv2.imwrite("trace_debug.png", dbg)
for k, v in out.items():
    print(k, v["bbox"], {kk: vv for kk, vv in v.items() if kk not in ("bbox", "rows")})

# inner diameters (holes) along the centre row: JackTop red inner edge, Washer and Grommet holes
def inner(name):
    x, y, w, h = out[name]["bbox"]
    row = img[y + h // 2, x:x + w].astype(int)
    bg = (row[:, 2] > 200) & (row[:, 0] > 200) & (row[:, 1] < 90)
    c = w // 2
    l = c
    while l > 0 and bg[l]: l -= 1
    rr = c
    while rr < w - 1 and bg[rr]: rr += 1
    return int(rr - l)
for n in ("Washer", "Grommet"):
    out[n]["hole_d"] = inner(n)
x, y, w, h = out["JackTop"]["bbox"]
row = img[y + h // 2, x:x + w].astype(int)
red = (row[:, 2] > 170) & (row[:, 1] < 100) & (row[:, 0] < 120)
c = w // 2
k = c
while k < w - 1 and not red[k]: k += 1
out["JackTop"]["collar_in_d"] = int(2 * (k - c))
json.dump(out, open("trace.json", "w"))
print({n: out[n].get("hole_d") for n in ("Washer", "Grommet")}, out["JackTop"])

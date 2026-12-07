# GYM ARC (6 Dec 2026, v5 moulded plates): trace each bumper print's ink (tex/ink/bumper_<lb>_ink.png, written by
# plate_tex.py) into glyph outlines for plate_mesh_v2.py, so the raised letters sit exactly under the printed ink.
# Output: tex/ink/glyphs.json = { "<lb>": [ [outer loop, hole loop, ...], ... ] } in plate units (centre 0, rim at r 0.5,
# +y = image right, +z = image up), plus the ink's radial extent per weight (to place the rim lip and the centre step).
#   python trace_ink.py
import cv2, numpy as np, json, os, glob

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tex", "ink")
# outline tolerance in px at 2048 (2 px = 0.001 of the diameter = 2.3 mm on a 45 LB plate): finer on the big plates, coarser
# on the small ones (same size in studs), so every plate stays near the 3k triangle budget
# (7 Dec) forged plates 100-240 (kind "forged", keys f100 ... f240), diameters from Config.PlateTiers
DIA = {"f100": 2.5, "f120": 2.58, "f140": 2.66, "f160": 2.74, "f180": 2.82, "f200": 2.9, "f220": 2.98, "f240": 3.06, "5": 0.95, "10": 1.3, "25": 1.6, "35": 1.85, "45": 2.3, "55": 2.34, "65": 2.38, "75": 2.42, "100": 2.42}
def eps_for(lb): return min(4.0, max(2.3, 2.3 * 2.3 / DIA[lb]))
out, ext = {}, {}
for f in sorted(glob.glob(os.path.join(D, "bumper_*_ink.png")) + glob.glob(os.path.join(D, "forged_*_ink.png"))):
    kind, lb = os.path.basename(f).split("_")[:2]
    if kind == "forged": lb = "f" + lb
    m = cv2.imread(f, cv2.IMREAD_GRAYSCALE)
    S = m.shape[0]
    _, b = cv2.threshold(m, 127, 255, cv2.THRESH_BINARY)
    b = cv2.morphologyEx(b, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    cs, hier = cv2.findContours(b, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)
    glyphs = []
    def conv(c):
        c = cv2.approxPolyDP(c, eps_for(lb), True)[:, 0, :].astype(float)
        return [[(x + 0.5) / S - 0.5, 0.5 - (y + 0.5) / S] for x, y in c]
    for i, c in enumerate(cs):
        if hier[0][i][3] != -1 or cv2.contourArea(c) < 20:
            continue
        loops = [conv(c)]
        j = hier[0][i][2]
        while j != -1:
            if cv2.contourArea(cs[j]) >= 6:
                loops.append(conv(cs[j]))
            j = hier[0][j][0]
        glyphs.append(loops)
    pts = np.array([p for g in glyphs for p in g[0]])
    r = np.hypot(pts[:, 0], pts[:, 1])
    out[lb] = glyphs
    ext[lb] = [float(r.min()), float(r.max())]
    print(lb, len(glyphs), "glyphs", sum(len(l) for g in glyphs for l in g), "pts", "ink r %.3f..%.3f" % tuple(ext[lb]))
json.dump({"glyphs": out, "extent": ext}, open(os.path.join(D, "glyphs.json"), "w"))

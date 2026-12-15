# GYM ARC heavy plates (15 Dec 2026): 300 / 400 / 500 / 750 / 1,000 LB (Config.PlateTiers 9-13, need a bar).
# Step 1 of 3: the lettering. Draws each plate's raised lettering as an ink mask (2048 px, plate centre, rim r 0.5 = 1024 px):
# "GYM ARC" round the top, the weight round the bottom (upright, left to right), then traces it into glyph loops for
# heavy_mesh.py (plate units: centre 0, +y = image right, +z = image up). Bahnschrift Bold (machined, condensed-industrial).
#   python heavy_ink.py
from PIL import Image, ImageDraw, ImageFont
import cv2, numpy as np, json, os, math

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "ink"); os.makedirs(OUT, exist_ok=True)
S = 2048; C = S / 2
FONT = "C:/Windows/Fonts/bahnschrift.ttf"
PLATES = {300: "300 LB", 400: "400 LB", 500: "500 LB", 750: "750 LB", 1000: "1,000 LB"}
R_TEXT = 0.405          # letter centre line (plate units)
H_TEXT = 0.062          # cap height (plate units)

def font(px):
    f = ImageFont.truetype(FONT, int(px))
    try: f.set_variation_by_name("Bold")
    except Exception: pass
    return f

def arc_text(img, text, radius, top=True, track=0.06, h=H_TEXT):
    px = h * S * 1.32
    f = font(px)
    widths = [f.getlength(ch) for ch in text]
    total = sum(widths) + track * px * (len(text) - 1)
    rpx = radius * S
    ang = total / rpx                        # radians the text spans
    a = (math.pi / 2 + ang / 2) if top else (-math.pi / 2 - ang / 2)
    for ch, w in zip(text, widths):
        step = (w + track * px) / rpx
        mid = a - (w / 2) / rpx if top else a + (w / 2) / rpx
        if ch != " ":
            tile = Image.new("L", (int(px * 2), int(px * 2)), 0)
            ImageDraw.Draw(tile).text((px, px), ch, font=f, fill=255, anchor="mm")
            rot = math.degrees(mid - math.pi / 2) if top else math.degrees(mid + math.pi / 2)
            tile = tile.rotate(rot, resample=Image.BICUBIC)
            x = C + rpx * math.cos(mid) - px; y = C - rpx * math.sin(mid) - px
            img.paste(255, (int(x), int(y)), tile)
        a = a - step if top else a + step

glyphs, ext = {}, {}
for lb, label in PLATES.items():
    img = Image.new("L", (S, S), 0)
    arc_text(img, "GYM ARC", 0.41, True, h=0.052)
    arc_text(img, label, 0.395, False, h=0.076)
    img.save(os.path.join(OUT, f"heavy_{lb}_ink.png"))
    m = np.array(img)
    _, b = cv2.threshold(m, 127, 255, cv2.THRESH_BINARY)
    cs, hier = cv2.findContours(b, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)
    def conv(c):
        c = cv2.approxPolyDP(c, 4.2, True)[:, 0, :].astype(float)
        return [[(x + 0.5) / S - 0.5, 0.5 - (y + 0.5) / S] for x, y in c]
    gl = []
    for i, c in enumerate(cs):
        if hier[0][i][3] != -1 or cv2.contourArea(c) < 20: continue
        loops = [conv(c)]
        j = hier[0][i][2]
        while j != -1:
            if cv2.contourArea(cs[j]) >= 6: loops.append(conv(cs[j]))
            j = hier[0][j][0]
        gl.append(loops)
    pts = np.array([p for g in gl for p in g[0]])
    r = np.hypot(pts[:, 0], pts[:, 1])
    glyphs[str(lb)] = gl; ext[str(lb)] = [float(r.min()), float(r.max())]
    print(lb, len(gl), "glyphs", sum(len(l) for g in gl for l in g), "pts", "r %.3f..%.3f" % tuple(ext[str(lb)]))
json.dump({"glyphs": glyphs, "extent": ext}, open(os.path.join(OUT, "glyphs.json"), "w"))

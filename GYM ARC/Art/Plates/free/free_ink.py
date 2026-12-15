# GYM ARC free plates, step 1: lettering ink masks + traced glyph loops (Bahnschrift Bold), like heavy/heavy_ink.py.
#   python free_ink.py
from PIL import Image, ImageDraw, ImageFont
import cv2, numpy as np, json, os, math, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from free_spec import KIND, text_for
OUT = os.path.join(HERE, "ink"); os.makedirs(OUT, exist_ok=True)
S = 2048; C = S / 2
FONT = "C:/Windows/Fonts/bahnschrift.ttf"
def font(px):
    f = ImageFont.truetype(FONT, int(px))
    try: f.set_variation_by_name("Bold")
    except Exception: pass
    return f
def arc_text(img, text, radius, h, top, track=0.07):
    px = h * S * 1.32; f = font(px)
    widths = [f.getlength(ch) for ch in text]
    total = sum(widths) + track * px * (len(text) - 1)
    rpx = radius * S; ang = total / rpx
    a = (math.pi / 2 + ang / 2) if top else (-math.pi / 2 - ang / 2)
    for ch, w in zip(text, widths):
        step = (w + track * px) / rpx
        mid = a - (w / 2) / rpx if top else a + (w / 2) / rpx
        if ch != " ":
            tile = Image.new("L", (int(px * 2), int(px * 2)), 0)
            ImageDraw.Draw(tile).text((px, px), ch, font=f, fill=255, anchor="mm")
            rot = math.degrees(mid - math.pi / 2) if top else math.degrees(mid + math.pi / 2)
            tile = tile.rotate(rot, resample=Image.BICUBIC)
            img.paste(255, (int(C + rpx * math.cos(mid) - px), int(C - rpx * math.sin(mid) - px)), tile)
        a = a - step if top else a + step
glyphs, ext = {}, {}
for lb in KIND:
    img = Image.new("L", (S, S), 0); lab = Image.new("L", (S, S), 0)
    for i, (txt, rr, h, top) in enumerate(text_for(lb)):
        arc_text(img, txt, rr, h, top)
        if not top: arc_text(lab, txt, rr, h, top)
    img.save(os.path.join(OUT, f"free_{lb}_ink.png")); lab.save(os.path.join(OUT, f"free_{lb}_label.png"))
    _, b = cv2.threshold(np.array(img), 127, 255, cv2.THRESH_BINARY)
    cs, hier = cv2.findContours(b, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)
    def conv(c):
        c = cv2.approxPolyDP(c, 4.0, True)[:, 0, :].astype(float)
        return [[(x + 0.5) / S - 0.5, 0.5 - (y + 0.5) / S] for x, y in c]
    gl = []
    for i, c in enumerate(cs):
        if hier[0][i][3] != -1 or cv2.contourArea(c) < 20: continue
        loops = [conv(c)]; j = hier[0][i][2]
        while j != -1:
            if cv2.contourArea(cs[j]) >= 6: loops.append(conv(cs[j]))
            j = hier[0][j][0]
        gl.append(loops)
    pts = np.array([p for g in gl for p in g[0]]); r = np.hypot(pts[:, 0], pts[:, 1])
    glyphs[str(lb)] = gl; ext[str(lb)] = [float(r.min()), float(r.max())]
    print(lb, len(gl), "glyphs r %.3f..%.3f" % tuple(ext[str(lb)]))
json.dump({"glyphs": glyphs, "extent": ext}, open(os.path.join(OUT, "glyphs.json"), "w"))

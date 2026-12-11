# (10 Dec 2026, winter-items-inv) FAIRY LIGHTS has no Studio capture (owner rule 10 Dec: workers never Play-test or
# screenshot). This builds the three raw6 "captures" compose_v6.py reads, from the approved ones already here:
#   raw6/FairyLightsAura_b.jpg   = body_b + the warm Golden glow (Golden_b minus the body: fairy_lights rides the same
#                                  golden energy set) + an evergreen/gold light-string ribbon + the four Blender bulbs
#                                  (Art/FairyLights/card/bulb_*.png) + red/green/gold/white twinkles
#   raw6/FairyLightsAura_cb/_cw  = the bulbs alone on the black / white plates (the charm matte)
# Then: python compose_v6.py FairyLightsAura  (COL gets "FairyLightsAura": warm gold)
import numpy as np, math, random
from PIL import Image, ImageDraw, ImageFilter
random.seed(12)
ld = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
PB, PW = ld("raw6/plate_b.jpg"), ld("raw6/plate_w.jpg"); span = np.maximum((PW - PB).mean(axis=2), 30)
BB, BW = ld("raw6/body_b.jpg"), ld("raw6/body_w.jpg"); G = ld("raw6/Golden_b.jpg")
body = np.clip(1 - (BW - BB).mean(axis=2) / span, 0, 1); body = np.clip((body - 0.06) / 0.94, 0, 1)
H, W = body.shape
# 1) warm energy: Golden's effect outside the body, pushed a touch toward amber, a little softer
e = np.clip(G - PB, 0, 255) * (1 - body)[..., None]
e = e * np.array([1.0, 0.86, 0.62]) * 0.85
img = BB + e
# 2) the light string: a spiral round the body, back half drawn first (hidden by the body), front half over it
cx, ytop, ybot = 677, 330, 760
def ribbon(front, col, phase, width):
    L = Image.new("L", (W, H)); d = ImageDraw.Draw(L); pts = []
    for k in range(400):
        u = k / 399; ang = phase + u * 1.15 * 2 * math.pi
        x = cx + 300 * math.cos(ang); y = ybot - (ybot - ytop) * u
        if (math.sin(ang) > 0) == front: pts.append((x, y))
        elif len(pts) > 1: d.line(pts, fill=255, width=width, joint="curve"); pts = []
        else: pts = []
    if len(pts) > 1: d.line(pts, fill=255, width=width, joint="curve")
    m = np.asarray(L.filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32) / 255
    g = np.asarray(L.filter(ImageFilter.GaussianBlur(9))).astype(np.float32) / 255 * 0.7
    return m, g, np.array(col, np.float32)
for front in (False, True):
    for col, ph, w in (((40, 190, 85), 0.0, 9), ((255, 200, 90), math.pi, 5)):
        m, g, c = ribbon(front, col, ph, w)
        if not front: m, g = m * (1 - body), g * (1 - body)
        img = img + g[..., None] * c * 0.8
        img = img * (1 - m[..., None]) + c * 1.15 * m[..., None]
img = np.clip(img, 0, 255)
# 3) the bulbs (Blender renders), each with a coloured bloom; back ones hidden by the body
BULBS = [("Red", 470, 585, -22, 120, True, (255, 70, 60)), ("Green", 895, 400, 16, 112, True, (80, 235, 120)),
         ("Gold", 440, 300, 12, 104, True, (255, 200, 90)), ("White", 880, 640, -12, 120, True, (255, 240, 215))]
cb, cw = PB.copy(), PW.copy()
for name, x, y, rot, size, front, col in BULBS:
    b = Image.open(f"../FairyLights/card/bulb_{name}.png").convert("RGBA").rotate(rot, Image.BICUBIC, expand=True)
    s = size / 300 * 1.0; b = b.resize((int(b.width * s * 1.25), int(b.height * s * 1.25)), Image.LANCZOS)
    lay = Image.new("RGBA", (W, H)); lay.alpha_composite(b, (x - b.width // 2, y - b.height // 2))
    a = np.asarray(lay).astype(np.float32); al = a[..., 3] / 255
    if not front: al = al * (1 - body)
    bloom = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(22))).astype(np.float32) / 255
    img = np.clip(img + bloom[..., None] * np.array(col) * 0.9 * (1 - body)[..., None], 0, 255)
    img = img * (1 - al[..., None]) + a[..., :3] * al[..., None]
    cb = cb * (1 - al[..., None]) + a[..., :3] * al[..., None]
    cw = cw * (1 - al[..., None]) + a[..., :3] * al[..., None]
# 4) twinkles: small 4-point stars in the four bulb colours, outside the body
TW = Image.new("RGB", (W, H)); d = ImageDraw.Draw(TW)
for k in range(26):
    while True:
        x, y = random.randint(380, 980), random.randint(170, 790)
        if body[y, x] < 0.1: break
    c = [(255, 90, 80), (90, 240, 130), (255, 210, 100), (255, 248, 230)][k % 4]; r = random.randint(5, 11)
    d.line([(x - r, y), (x + r, y)], fill=c, width=2); d.line([(x, y - r), (x, y + r)], fill=c, width=2)
    d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(255, 255, 255))
tw = np.asarray(TW).astype(np.float32); img = np.clip(img + tw + np.asarray(TW.filter(ImageFilter.GaussianBlur(4))).astype(np.float32) * 1.5, 0, 255)
for arr, f in ((img, "raw6/FairyLightsAura_b.jpg"), (cb, "raw6/FairyLightsAura_cb.jpg"), (cw, "raw6/FairyLightsAura_cw.jpg")):
    Image.fromarray(arr.astype(np.uint8)).save(f, quality=95)
print("ok")

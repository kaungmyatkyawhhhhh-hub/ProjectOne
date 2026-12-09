# GYM ARC plate SurfaceAppearance maps (6 Dec 2026, v4). (owner, 6 Dec: "these look blurry. it has to look like a 4k quality
# texture") Drawn at 4096 px and shrunk to 1024 px with Lanczos (Roblox stores every texture at max 1024, so this is the
# sharpest map Roblox can show). All sizes below are written in 512-px units and multiplied by K.
# Built to the owner's "these weight plates look tuff" references (Rogue, Vulcan, Ritfit, Torque, Fringe, FITNESS;
# notes in GYM ARC/Research/2026-12-06 Real plates and barbells study):
#   * "GYM-ARC" huge round the top, the same turned upside-down round the bottom
#   * the weight left and right of the hole, stacked ("45" over "LB"), the right copy turned 180 degrees
#   * a thin moulding ring at about half the radius, a plain chrome insert
#   * the pattern by WEIGHT BAND (owner, 6 Dec: "1-45 lbs [Torque] ... 45-100 [Rogue] ... 100-160 [Fringe] ... 160-220
#     [FITNESS] ... 240 lbs (max for now) [Ritfit]"), a boundary weight in the lower band:
#       5-45 SOLID colour + coloured ink (Torque) · 55-100 colour + black FLECK splatter (Rogue) · 120-160 marbled SWIRL
#       (Fringe) · 180-220 black + coloured SPECKS, ink in the speck colour (FITNESS) · 240 woodland CAMO (Ritfit)
# UV square = the plate face (centre 0.5, rim at radius 0.5). AlphaMode Overlay: see-through pixels show the part's Color.
# One colour map PER WEIGHT (bumper_45.png, grip_140.png ...); roughness + metalness are shared per kind.
# Finish (owner, 6 Dec: "plates are still not that reflective"): paint roughness 0.025, metal-flake paint (metalness 0.55
# bumper / 0.85 forged grip), chrome insert.
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
import math, os, random

S = 4096          # working size
K = S / 512       # every pixel number below is in 512 units
FINAL = 1024      # Roblox's max texture size
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tex")
os.makedirs(OUT, exist_ok=True)
C = S / 2

BUMPERS = {5: "#C9CDD3", 10: "#2E9E4F", 25: "#E8C21C", 35: "#F07C1A", 45: "#1F5FBF", 55: "#D7262E", 65: "#1B1B1F",
           75: "#19B3A6", 100: "#26272C"}
FLECK = {65: (46, 196, 182), 100: (232, 186, 60)}   # black plates: teal / gold flecks (the FITNESS speckle plate)
GRIPS = {100: "#A9581A", 120: "#CDD5E0", 140: "#E8A814", 160: "#93A6D2", 180: "#17181C", 200: "#17181C", 220: "#17181C",
         240: "#4B5A2F"}
SPECK = {65: (46, 196, 182), 100: (232, 186, 60)}           # (bumpers in the fleck band that are black: coloured specks)
# (7 Dec, owner: "the plate models of plate 5-45 is good and then starting from 100, it becomes ugly") the forged plates
# 100-240 are now the SAME moulded family as 5-45 (plate_mesh_v2.py, kind "forged"): solid colour, gold ink (dark on the
# light silver / gold), raised GYM-ARC + weight. Richer than the bumpers: deeper colours on a metal-flake finish
# (forged_metal.png 0.8). The swirl / speck / camo prints stay only on the old "grip" kind (no longer used).
FORGED = {100: "#C2501A", 120: "#C9D0DA", 140: "#E8A80F", 160: "#1F55D6", 180: "#C8102E", 200: "#0FA3E0", 220: "#6A2FE0",
          240: "#5A7A22"}
# (7 Dec, owner on the solid v1: "now these weights look like they have no design but i like how they are reflecting") the
# owner's own weight-band designs (6 Dec refs) go back on, over the reflective rich colour: 100 Rogue FLECK, 120-160 Fringe
# marbled SWIRL, 180-220 FITNESS SPECKLE (black + light specks), 240 Ritfit woodland CAMO. Letters stay solid ink.
# (8 Dec, owner: "u see how these design colors are always black and another colour" + the Rogue fleck photo
# Screenshots/owner_2026-12-08/plate_100lb_design_ref.webp; measured: bumper_measure_8dec.md) every forged design is a
# BLACK base with ONE colour (the tier's body colour showing through): the print is opaque black where the base is and
# see-through where the colour shows, about 55 % black like the photo. The weight bands stay: 100 crumb FLECK (blobs
# 0.02-0.05 of the diameter, jagged), 120-160 marbled SWIRL veins, 180-220 SPECKLE, 240 CAMO blobs.
# (10 Dec, owner: "the weight 100-200lb weight plate should have same design as the weight 5-45, just with superior colorings
# and reflection, making it look premium") kind "premium": the 5-45 bumper print (solid colour, white GYM-ARC + weight with
# the dark edge on the light 120 silver / 140 gold) on the tier colours, a CHROME lip ring round the face edge, the chrome
# insert; finish = polished candy metal (metalness 0.85, roughness 0.06), white letters as paint. No fleck / swirl / camo.
PREMIUM = dict(FORGED)
BLACK = (13, 13, 15)
def _field(seed, bases):
    import numpy as np
    rnd = np.random.default_rng(seed)
    acc = None
    for base, blur, wgt in bases:
        n = Image.fromarray((rnd.random((base, base)) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(blur))
        a = np.asarray(Image.fromarray(np.asarray(n, dtype=np.float32), "F").resize((S, S), Image.BICUBIC), dtype=np.float32)
        a = (a - a.mean()) / (a.std() + 1e-6) * wgt
        acc = a if acc is None else acc + a
    return acc
def _black_where(mask_bool_float):
    import numpy as np
    col = np.zeros((S, S, 4), dtype=np.uint8)
    col[..., :3] = BLACK
    col[..., 3] = (np.clip(mask_bool_float, 0, 1) * 255).astype("uint8")
    layer = Image.fromarray(col, "RGBA")
    layer.putalpha(ImageChops.multiply(layer.split()[3], disc_mask(0.5)))
    return layer
def _cut(f, black_share, aa=0.03):
    import numpy as np
    th = np.percentile(f, black_share * 100)
    sd = f.std()
    return np.clip((th - f) / (aa * sd) + 0.5, 0, 1)      # 1 = black, a 1-2 px edge
def forged_pattern(lb, hexcol):
    # (8 Dec, founder vs the Rogue photo: "ours are big blotchy camo shapes ... the photo's flecks are small, dense, crisp
    # chips, roughly 2-4 % of the diameter, about 50/50") every forged plate is the photo's crumb fleck now: chips ~0.025 D
    # with jagged 1-2 px edges. Bands differ only by black share (180-220 darker) and chip size (240 a little coarser).
    if lb <= 160:
        f, share = _field(lb, ((90, 0.9, 1.0), (260, 0.7, 0.5), (800, 0.5, 0.18))), 0.50
    elif lb <= 220:
        f, share = _field(lb, ((90, 0.9, 1.0), (260, 0.7, 0.5), (800, 0.5, 0.18))), 0.62
    else:
        f, share = _field(lb, ((70, 0.9, 1.0), (220, 0.7, 0.5), (800, 0.5, 0.18))), 0.50
    return _black_where(_cut(f, share))
FORGED_DARK_INK = ()
GRIP_SPECK = {180: (255, 58, 78), 200: (120, 214, 255), 220: (160, 110, 255)}  # the FITNESS band: ruby / ice / violet

def band(lb):
    if lb <= 45: return "solid"
    if lb <= 100: return "fleck"
    if lb <= 160: return "swirl"
    if lb <= 220: return "speck"
    return "camo"
FONT = "C:/Windows/Fonts/ariblk.ttf"

def odd(n):
    # MaxFilter needs an odd size; scale a 512-unit size to the working size
    return int(n * K) // 2 * 2 + 1

def R(r):
    return r * S

def font(px):
    return ImageFont.truetype(FONT, int(px * K)) if os.path.exists(FONT) else ImageFont.load_default()

def arc_top(img, text, radius, size, fill, track=0.04):
    """text round the top, letters upright, reading left to right"""
    f = font(size)
    size = size * K
    widths = [(f.getbbox(ch)[2] - f.getbbox(ch)[0]) if ch not in "- " else size * 0.42 for ch in text]
    total = sum(widths) + size * track * (len(text) - 1)
    a = -math.pi / 2 - total / radius / 2
    for ch, w in zip(text, widths):
        mid = a + (w / 2) / radius
        size = int(size)
        tile = Image.new("RGBA", (size * 2, size * 2), (0, 0, 0, 0))
        ImageDraw.Draw(tile).text((size, size), ch, font=f, fill=fill, anchor="mm")
        tile = tile.rotate(-math.degrees(mid + math.pi / 2), resample=Image.BICUBIC)
        img.alpha_composite(tile, (int(C + radius * math.cos(mid) - size), int(C + radius * math.sin(mid) - size)))
        a += (w + size * track) / radius

def ink_for(hexcol):
    h = hexcol.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return (22, 24, 30, 255) if 0.2126 * r + 0.7152 * g + 0.0722 * b > 0.55 else (247, 248, 250, 255)

def disc_mask(r_out, r_in=0.0):
    m = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(m)
    d.ellipse((C - R(r_out), C - R(r_out), C + R(r_out), C + R(r_out)), fill=255)
    if r_in > 0:
        d.ellipse((C - R(r_in), C - R(r_in), C + R(r_in), C + R(r_in)), fill=0)
    return m

def camo(seed, colour, coverage_blobs=185):
    """organic blobs (Vulcan / Rogue camo): many soft ellipses, blurred, cut at a threshold = crisp wobbly edges"""
    rnd = random.Random(seed)
    m = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(m)
    for _ in range(coverage_blobs):
        x, y = rnd.uniform(0, S), rnd.uniform(0, S)
        for _ in range(rnd.randint(2, 4)):
            rx, ry = K * rnd.uniform(6, 17), K * rnd.uniform(5, 14)
            ox, oy = K * rnd.uniform(-12, 12), K * rnd.uniform(-12, 12)
            d.ellipse((x + ox - rx, y + oy - ry, x + ox + rx, y + oy + ry), fill=255)
    m = m.filter(ImageFilter.GaussianBlur(4 * K)).point(lambda v: 255 if v > 120 else 0).filter(ImageFilter.GaussianBlur(0.8 * K))
    layer = Image.new("RGBA", (S, S), colour + (255,))
    layer.putalpha(ImageChops.multiply(m, disc_mask(0.5)))
    return layer

def flecks(seed, colour, n=900):
    rnd = random.Random(seed)
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for _ in range(n):
        x, y = rnd.uniform(0, S), rnd.uniform(0, S)
        a, r = rnd.uniform(0, math.pi), K * rnd.uniform(1.5, 4.2)
        pts = [(x + r * math.cos(a + k * 2.1) * rnd.uniform(0.6, 1.3), y + r * math.sin(a + k * 2.1) * rnd.uniform(0.6, 1.3)) for k in range(3)]
        d.polygon(pts, fill=colour + (255,))
    layer.putalpha(ImageChops.multiply(layer.split()[3], disc_mask(0.5)))
    return layer

def splatter(seed, colour, n=2600):
    """Rogue's fleck: dense small sharp splatter shapes"""
    rnd = random.Random(seed)
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for _ in range(n):
        x, y = rnd.uniform(0, S), rnd.uniform(0, S)
        r = K * rnd.uniform(2.0, 6.5)
        k = rnd.randint(4, 6)
        a0 = rnd.uniform(0, math.pi)
        pts = [(x + r * rnd.uniform(0.4, 1.3) * math.cos(a0 + j * 2 * math.pi / k), y + r * rnd.uniform(0.4, 1.3) * math.sin(a0 + j * 2 * math.pi / k)) for j in range(k)]
        d.polygon(pts, fill=colour + (255,))
    layer.putalpha(ImageChops.multiply(layer.split()[3], disc_mask(0.5)))
    return layer

def swirl(seed, colour):
    """Fringe's marbled swirl: warped streaks, darker + lighter, radiating loosely"""
    import numpy as np
    rnd = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    def smooth(scale):
        n = Image.fromarray((rnd.random((512, 512)) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(scale))
        n = Image.fromarray(np.asarray(n, dtype=np.float32), "F").resize((S, S), Image.BICUBIC)
        a = np.asarray(n, dtype=np.float32)
        return (a - a.mean()) / (a.std() + 1e-6)
    w1, w2 = smooth(18), smooth(7)
    ang = np.arctan2(yy - C, xx - C)
    rad = np.hypot(xx - C, yy - C) / S
    field = np.sin(ang * 9 + w1 * 2.2 + w2 * 0.8 + rad * 6)
    dark = np.clip((field - 0.6) / 0.3, 0, 1) * 0.6
    light = np.clip((-field - 0.8) / 0.2, 0, 1) * 0.35
    a = (np.maximum(dark, light) * 255).astype("uint8")
    col = np.zeros((S, S, 4), dtype=np.uint8)
    col[..., :3] = np.where(dark[..., None] >= light[..., None], np.array(colour, dtype=np.uint8), np.array((255, 255, 255), dtype=np.uint8))
    col[..., 3] = a
    layer = Image.fromarray(col, "RGBA").filter(ImageFilter.GaussianBlur(0.6 * K))
    layer.putalpha(ImageChops.multiply(layer.split()[3], disc_mask(0.5)))
    return layer

def swirl_sharp(seed, colour):
    """(7 Dec, owner: "the texture looks blurry and not sharp") Fringe's marble with CRISP edges: smooth multi-octave warp
    fields computed at full 4K, then a NARROW threshold (1-2 px anti-alias) instead of a wide fade"""
    import numpy as np
    rnd = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    def smooth(base, blur):
        n = Image.fromarray((rnd.random((base, base)) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(blur))
        a = np.asarray(Image.fromarray(np.asarray(n, dtype=np.float32), "F").resize((S, S), Image.BICUBIC), dtype=np.float32)
        return (a - a.mean()) / (a.std() + 1e-6)
    w = smooth(128, 5) * 2.0 + smooth(256, 4) * 0.7 + smooth(512, 3) * 0.25
    ang = np.arctan2(yy - C, xx - C)
    rad = np.hypot(xx - C, yy - C) / S
    field = np.sin(ang * 7 + w + rad * 9)
    aa = 0.035
    dark = np.clip((field - 0.55) / aa, 0, 1)          # bold dark veins
    light = np.clip((-field - 0.86) / aa, 0, 1)        # thin bright veins
    col = np.zeros((S, S, 4), dtype=np.uint8)
    col[..., :3] = np.where(dark[..., None] > 0, np.array(colour, dtype=np.uint8), np.array((255, 255, 255), dtype=np.uint8))
    col[..., 3] = (np.maximum(dark * 0.85, light * 0.55) * 255).astype("uint8")
    layer = Image.fromarray(col, "RGBA")
    layer.putalpha(ImageChops.multiply(layer.split()[3], disc_mask(0.5)))
    return layer

def woodland(seed):
    """Ritfit's woodland camo: tan, brown and near-black blobs over the olive body"""
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    for i, (c, n) in enumerate((((196, 178, 126), 70), ((92, 64, 40), 80), ((28, 26, 22), 60))):
        rnd = random.Random(seed * 10 + i)
        m = Image.new("L", (S, S), 0)
        d = ImageDraw.Draw(m)
        for _ in range(n):
            x, y = rnd.uniform(0, S), rnd.uniform(0, S)
            for _ in range(rnd.randint(3, 6)):
                rx, ry = K * rnd.uniform(10, 26), K * rnd.uniform(7, 18)
                ox, oy = K * rnd.uniform(-22, 22), K * rnd.uniform(-10, 10)
                d.ellipse((x + ox - rx, y + oy - ry, x + ox + rx, y + oy + ry), fill=255)
        m = m.filter(ImageFilter.GaussianBlur(5 * K)).point(lambda v: 255 if v > 120 else 0).filter(ImageFilter.GaussianBlur(0.8 * K))
        layer = Image.new("RGBA", (S, S), c + (255,))
        layer.putalpha(ImageChops.multiply(m, disc_mask(0.5)))
        out.alpha_composite(layer)
    return out

def chrome(d, r_ins=0.125):
    r0, r1 = R(r_ins), R(0.056)
    for i in range(int(r0), int(r1), -1):
        t = (i - r1) / (r0 - r1)
        g = int(205 + 22 * (1 - t) + 8 * math.sin(i / K * 1.3))
        d.ellipse((C - i, C - i, C + i, C + i), fill=(g, g + 2, g + 6, 255))
    d.ellipse((C - r0, C - r0, C + r0, C + r0), outline=(118, 124, 134, 255), width=int(3 * K))
    hole = R(0.056)
    d.ellipse((C - hole, C - hole, C + hole, C + hole), fill=(16, 17, 21, 255))

def lip_ring(col):
    """(10 Dec) the premium plates' chrome lip: the face ring outside the lettering band (r 0.447 -> 0.5, the mesh's lip wall
    and top), polished steel with a soft light band, a thin dark line where it meets the colour"""
    r0, r1 = R(0.5), R(0.447)
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for i in range(int(r0), int(r1), -2):   # filled discs, largest first, cut to the ring below
        t = (i - r1) / (r0 - r1)
        # (10 Dec, owner on the bar: "i think the white outline should be black") dark GUNMETAL, not chrome: near-black
        # steel with a soft lighter band across the lip top (still metal, a little reflective = premium, not flat black)
        g = int(24 + 22 * math.sin(t * math.pi))
        d.ellipse((C - i, C - i, C + i, C + i), fill=(g, g + 1, g + 4, 255))
    d.ellipse((C - r1, C - r1, C + r1, C + r1), outline=(10, 10, 12, 255), width=int(2 * K))
    a = layer.split()[3]
    layer.putalpha(ImageChops.multiply(a, disc_mask(0.5, 0.447 - 2.5 * K / S)))
    col.alpha_composite(layer)

def weight_stack(img, lb, ink, x):
    """the weight, stacked: number over LB (the reference plates), centred at (x, C)"""
    num = str(lb)
    fn, fl = font(46 if len(num) < 3 else 34), font(24)
    d = ImageDraw.Draw(img)
    d.text((x, C - 12 * K), num, font=fn, fill=ink, anchor="mm")
    d.text((x, C + 24 * K), "LB", font=fl, fill=ink, anchor="mm")

def colour_map(kind, lb, hexcol):
    col = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    b = "solid" if kind in ("forged", "premium") else band(lb)
    ink = ink_for(hexcol)
    if kind == "forged":
        ink = (247, 248, 250, 255) if lb == 140 else (255, 210, 63, 255)   # (8 Dec: white on the gold 140, like the photo)
        col.alpha_composite(forged_pattern(lb, hexcol))
    elif b == "solid":
        # Torque: plain colour, the print in yellow (dark on the light 5 / yellow 25 plates)
        ink = (24, 26, 32, 255) if lb in (5, 25) else (255, 210, 63, 255)
    elif b == "fleck":
        col.alpha_composite(flecks(lb, SPECK[lb]) if (kind == "bumper" and lb in SPECK) else splatter(lb, (14, 15, 18)))
        ink = (247, 248, 250, 255)
    elif b == "swirl":
        col.alpha_composite(swirl(lb, (40, 34, 30)))
    elif b == "speck":
        c = GRIP_SPECK.get(lb, (46, 196, 182))
        col.alpha_composite(flecks(lb, c, n=1100))
        ink = c + (255,)
    else:
        col.alpha_composite(woodland(lb))
        ink = (247, 248, 250, 255)
    # (8 Dec, owner: "the weight plate texts should be white and not yellow") every bumper / forged print is WHITE, like the photo
    if kind in ("bumper", "forged", "premium"):
        ink = (247, 248, 250, 255)
    # the print layer (top brand + left weight), then the same turned 180 degrees = bottom brand + right weight
    half = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    if kind in ("bumper", "forged", "premium"):
        arc_top(half, "GYM-ARC", R(0.392), 62, ink)
        weight_stack(half, lb, ink, C - R(0.34))
    else:
        arc_top(half, "GYM-ARC", R(0.415), 54, ink)
    text = Image.alpha_composite(half, half.rotate(180))
    # a soft dark edge under the ink so white letters stay crisp on the camo
    light_ink = sum(ink[:3]) / 3 > 128
    # (8 Dec) white text everywhere: a solid dark edge on the light plates (5 grey-white, 25 yellow, 120 white fleck, 140 yellow
    # fleck) so it still reads; a softer dark edge on the rest
    light_plate = (kind == "bumper" and lb in (5, 25)) or (kind in ("forged", "premium") and lb in (120, 140))
    shadow = Image.new("RGBA", (S, S), (10, 10, 12, 0) if light_ink else (245, 245, 245, 0))
    edge, alpha = (7, 1.0) if light_plate else ((5 if not light_ink else 4), (0.85 if not light_ink else 0.75))
    shadow.putalpha(text.split()[3].filter(ImageFilter.MaxFilter(odd(edge))).point(lambda v: int(v * alpha)))
    col.alpha_composite(shadow)
    col.alpha_composite(text)
    d = ImageDraw.Draw(col)
    # (10 Dec, owner: "its still ugly with black outline, how bout no outline") no lip ring: the lip is the plate's own
    # candy-metal colour, one continuous disc like the 5-45 plates (lip_ring kept below, unused)
    if kind in ("bumper", "forged", "premium"):
        # (6 Dec v5, owner: "5-45 lb plate is not just a flat plate") the bumpers' ring, brand and weight are MODELLED now
        # (plate_mesh_v2.py traces the letters from this ink mask, so the ink lands on the raised letters); the painted
        # moulding ring is gone, the mesh's stepped centre is the ring
        os.makedirs(os.path.join(OUT, "ink"), exist_ok=True)
        text.split()[3].resize((2048, 2048), Image.LANCZOS).save(os.path.join(OUT, "ink", f"{kind}_{lb}_ink.png"))
    else:
        # the moulding ring at about half the radius: a dark line with a light line inside = a groove
        for r, c, w in ((0.262, (12, 12, 14, 150), 3), (0.255, (255, 255, 255, 70), 2)):
            d.ellipse((C - R(r), C - R(r), C + R(r), C + R(r)), outline=c, width=int(w * K))
    if kind == "grip":
        # forged plates: the weight under the hole, between the two lower handle slots
        tw = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(tw).text((C, C + R(0.215)), f"{lb} LB", font=font(33), fill=ink, anchor="mm")
        hal = Image.new("RGBA", (S, S), (10, 10, 12, 0) if sum(ink[:3]) / 3 > 128 else (245, 245, 245, 0))
        hal.putalpha(tw.split()[3].filter(ImageFilter.MaxFilter(odd(5))).point(lambda v: int(v * 0.7)))
        col.alpha_composite(hal)
        col.alpha_composite(tw)
    chrome(d, 0.095 if kind == "forged" else 0.125)   # (8 Dec: the forged hub is the photo's r 0.09 insert)
    col.resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, f"{kind}_{lb}.png"))

def shared_maps(kind):
    # (8 Dec, founder: "the photo is matte rubber: rich saturated colour, no reflectance on the rubber; only the steel hub
    # is metal") forged rubber = roughness 0.78, metalness 0; letters 0.55 paint; the hub stays chrome
    rough = Image.new("L", (S, S), 200 if kind == "forged" else (15 if kind == "premium" else 6))   # paint 0.025 (bumpers)
    metal = Image.new("L", (S, S), 0 if kind == "forged" else (215 if kind == "premium" else 140))  # premium: candy metal 0.85
    steel = disc_mask(0.098 if kind == "forged" else 0.128)
    if kind == "premium":   # the chrome lip (0.447 -> 0.5) + insert are steel; the white letters are paint (metal reads them grey)
        lip = disc_mask(0.5, 0.447)
        import glob
        ink = Image.new("L", (S, S), 0)
        for fn in glob.glob(os.path.join(OUT, "ink", "premium_*_ink.png")):
            ink = ImageChops.lighter(ink, Image.open(fn).convert("L").resize((S, S)))
        inkm = ink.filter(ImageFilter.MaxFilter(odd(5)))
        rough.paste(60, mask=inkm)
        metal.paste(0, mask=inkm)
        # (10 Dec, "no outline") the lip keeps the body finish (no separate band)
    if kind == "forged":   # the gold letters are paint, not metal flake (else they read dark): union of the ink masks
        import glob
        ink = Image.new("L", (S, S), 0)
        for fn in glob.glob(os.path.join(OUT, "ink", "forged_*_ink.png")):
            ink = ImageChops.lighter(ink, Image.open(fn).convert("L").resize((S, S)))
        rough.paste(140, mask=ink.filter(ImageFilter.MaxFilter(odd(5))))
    rough.paste(30, mask=steel)                               # chrome 0.12
    metal.paste(255, mask=steel)
    noise = Image.effect_noise((S, S), 10).filter(ImageFilter.GaussianBlur(1.2 * K))
    rough = Image.blend(rough, Image.eval(noise, lambda v: int(v * 0.1)), 0.06)
    rough.resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, kind + "_rough.png"))
    metal.resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, kind + "_metal.png"))

import sys
ONLY = sys.argv[1:]  # e.g. "grip" to rebuild one kind
for kind, table in (("bumper", BUMPERS), ("grip", GRIPS), ("forged", FORGED), ("premium", PREMIUM)):
    if ONLY and kind not in ONLY: continue
    for lb, c in table.items():
        colour_map(kind, lb, c)
    shared_maps(kind)
print("DONE", OUT)

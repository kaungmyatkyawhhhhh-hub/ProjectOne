# LOADLINE / IRON CULTURE pieces (15 Dec, ChatGPT's top ideas): plate ring backing, mini plate marker, knurl tile, athletic tape.
# All white/grey with alpha so ImageColor3 tints them. Drawn at 4x then downsampled.
from PIL import Image, ImageDraw, ImageFilter
import random, math
K = 4
def down(img, s): return img.resize((s, s) if isinstance(s, int) else s, Image.LANCZOS)

# 1) plate ring backing 256: a competition-plate face seen head-on (outer lip, raised rim, flat face, hub, centre hole)
S = 256 * K; c = S // 2
im = Image.new("RGBA", (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
def ring(r, w, a): d.ellipse([c - r, c - r, c + r, c + r], outline=(255, 255, 255, a), width=w)
d.ellipse([c - 124*K, c - 124*K, c + 124*K, c + 124*K], fill=(255, 255, 255, 46))      # plate face
ring(124*K, 7*K, 210)                                                                  # outer lip
ring(108*K, 2*K, 120)                                                                  # rim step
ring(92*K, 1*K, 70)
d.ellipse([c - 40*K, c - 40*K, c + 40*K, c + 40*K], fill=(255, 255, 255, 90))          # hub
ring(40*K, 3*K, 200)
d.ellipse([c - 20*K, c - 20*K, c + 20*K, c + 20*K], fill=(0, 0, 0, 0))                 # sleeve hole
im2 = Image.new("RGBA", (S, S), (0, 0, 0, 0)); im2.paste(im, (0, 0))
ImageDraw.Draw(im2).ellipse([c - 20*K, c - 20*K, c + 20*K, c + 20*K], fill=(0, 0, 0, 0))
down(im2, 256).save("plate_ring.png")

# 2) mini plate marker 64: solid disc, darker rim line, hub hole (tint = rarity)
S = 64 * K; c = S // 2
im = Image.new("RGBA", (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
d.ellipse([2*K, 2*K, S - 2*K, S - 2*K], fill=(255, 255, 255, 255))
d.ellipse([9*K, 9*K, S - 9*K, S - 9*K], outline=(200, 200, 200, 255), width=2*K)
d.ellipse([c - 9*K, c - 9*K, c + 9*K, c + 9*K], fill=(170, 170, 170, 255))
d.ellipse([c - 5*K, c - 5*K, c + 5*K, c + 5*K], fill=(0, 0, 0, 0))
down(im, 64).save("plate_marker.png")

# 3) knurl tile 32 (seamless diamond grip): white diamonds, alpha only
S = 32 * K
im = Image.new("RGBA", (S, S), (255, 255, 255, 0)); d = ImageDraw.Draw(im)
h = S // 2
for ox in (-S, 0, S):
    for oy in (-S, 0, S):
        for (x, y) in ((0, 0), (h, h)):
            cx, cy = x + ox + h // 2, y + oy + h // 2
            r = h // 2 - 2*K
            d.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], fill=(255, 255, 255, 255))
down(im, 32).save("knurl_tile.png")

# 4) athletic tape 256x64: slightly irregular torn ends, faint fibre texture
W, H = 256 * K, 64 * K
random.seed(7)
mask = Image.new("L", (W, H), 0); md = ImageDraw.Draw(mask)
pts = [(10*K, 4*K)]
for y in range(4*K, H - 4*K, 3*K): pts.append((random.randint(4*K, 14*K), y))
pts += [(10*K, H - 4*K), (W - 10*K, H - 4*K)]
for y in range(H - 4*K, 4*K, -3*K): pts.append((W - random.randint(4*K, 14*K), y))
pts.append((W - 10*K, 4*K))
md.polygon(pts, fill=255)
tex = Image.new("L", (W, H), 255); td = ImageDraw.Draw(tex)
for _ in range(900):
    x = random.randint(0, W); y = random.randint(0, H)
    td.line([(x, y), (x + random.randint(20, 90), y + random.randint(-2, 2))], fill=random.randint(225, 245), width=K)
tape = Image.merge("RGBA", (tex, tex, tex, mask))
tape.resize((256, 64), Image.LANCZOS).save("tape.png")
print("ok")

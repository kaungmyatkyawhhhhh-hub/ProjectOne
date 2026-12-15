# LOADLINE 9-slice pieces (15 Dec): a white rectangle with ONE clipped bottom-right corner (fill), and its 1 px seam outline.
# 128x128 drawn at 4x then downsampled; the clip is 28 px of the 128 canvas (inside the 32 px corner slice).
# In Studio: ScaleType Slice, SliceCenter Rect(32, 32, 96, 96), SliceScale ~0.43 -> a ~12 px clip; ImageColor3 tints it.
from PIL import Image, ImageDraw
S, K, CLIP = 128, 4, 28
def shape(draw, inset, fill=None, outline=None, width=0):
    s, c, i = S * K, CLIP * K, inset * K
    pts = [(i, i), (s - i, i), (s - i, s - c - i * 0.4), (s - c - i * 0.4, s - i), (i, s - i)]
    draw.polygon(pts, fill=fill, outline=outline, width=width)
big = Image.new("RGBA", (S * K, S * K), (0, 0, 0, 0))
shape(ImageDraw.Draw(big), 0, fill=(255, 255, 255, 255))
big.resize((S, S), Image.LANCZOS).save("clip_fill.png")
edge = Image.new("RGBA", (S * K, S * K), (0, 0, 0, 0))
d = ImageDraw.Draw(edge)
shape(d, 0, fill=(255, 255, 255, 255))
inner = Image.new("L", (S * K, S * K), 0)
shape(ImageDraw.Draw(inner), 2.3, fill=255)  # ~2.3 px ring at 128 -> ~1 px at slice scale 0.43
a = edge.split()[3].point(lambda v: v)
from PIL import ImageChops
ring = ImageChops.subtract(a, inner)
out = Image.new("RGBA", (S * K, S * K), (255, 255, 255, 0)); out.putalpha(ring)
out.resize((S, S), Image.LANCZOS).save("clip_edge.png")
print("ok")

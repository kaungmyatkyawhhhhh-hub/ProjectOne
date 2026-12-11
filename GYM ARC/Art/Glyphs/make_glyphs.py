# Chunky drawn control glyphs for GYM ARC (6 Dec founder polish; owner: "the X icon too" was ugly as a thin line icon).
# White body, dark navy outline, soft bottom shade + top highlight, like the kit's button words. 256 px, transparent.
from PIL import Image, ImageDraw, ImageFilter, ImageChops
S = 256
OUT = (20, 24, 46, 255)      # dark navy outline
def stroke_shape(draw_fn):
    # body mask
    m = Image.new("L", (S, S), 0); d = ImageDraw.Draw(m); draw_fn(d, 0)
    # outline = dilated body
    o = m.filter(ImageFilter.MaxFilter(23))
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    # drop shadow (down 8 px)
    sh = o.filter(ImageFilter.GaussianBlur(4)); sh = ImageChops.offset(sh, 0, 9)
    img.paste((10, 12, 28, 140), (0, 0), sh)
    img.paste(OUT, (0, 0), o)
    # body: white top -> light grey-blue bottom
    grad = Image.new("RGBA", (S, S))
    gd = ImageDraw.Draw(grad)
    for y in range(S):
        t = y / S
        c = (int(255 - 40 * t), int(255 - 34 * t), int(255 - 20 * t), 255)
        gd.line([(0, y), (S, y)], fill=c)
    img.paste(grad, (0, 0), m)
    # top highlight band on the body
    hl = Image.new("L", (S, S), 0); ImageDraw.Draw(hl).rectangle([0, 0, S, S * 0.42], fill=70)
    hl = ImageChops.multiply(hl, m)
    img.paste((255, 255, 255, 255), (0, 0), hl)
    return img
def x_shape(d, g):
    w = 46
    d.line([(64, 64), (192, 192)], fill=255, width=w); d.line([(192, 64), (64, 192)], fill=255, width=w)
    for p in [(64, 64), (192, 192), (192, 64), (64, 192)]:
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=255)
def minus(d, g): d.rounded_rectangle([52, 105, 204, 151], radius=23, fill=255)
def plus(d, g):
    d.rounded_rectangle([52, 105, 204, 151], radius=23, fill=255); d.rounded_rectangle([105, 52, 151, 204], radius=23, fill=255)
def check(d, g):
    w = 44
    pts = [(58, 134), (108, 182), (200, 80)]
    d.line(pts, fill=255, width=w, joint="curve")
    for p in pts: d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=255)
def lock(d, g):
    d.rounded_rectangle([60, 118, 196, 214], radius=22, fill=255)          # body
    d.arc([84, 44, 172, 148], start=180, end=360, fill=255, width=26)       # shackle
    d.rectangle([84, 96, 110, 124], fill=255); d.rectangle([146, 96, 172, 124], fill=255)
def lock_hole(img):
    d = ImageDraw.Draw(img)
    d.ellipse([114, 144, 142, 172], fill=OUT); d.rounded_rectangle([122, 160, 134, 192], radius=5, fill=OUT)
    return img
for name, fn in [("x", x_shape), ("minus", minus), ("plus", plus), ("check", check), ("lock", lock)]:
    im = stroke_shape(fn)
    if name == "lock": im = lock_hole(im)
    im.save(f"glyph_{name}.png")

# (9 Dec, clean-vibey music player) media controls in the same chunky style
def play(d, g): d.polygon([(78, 52), (78, 204), (206, 128)], fill=255)
def pause(d, g):
    d.rounded_rectangle([66, 54, 114, 202], radius=16, fill=255); d.rounded_rectangle([142, 54, 190, 202], radius=16, fill=255)
def nxt(d, g):
    d.polygon([(52, 60), (52, 196), (160, 128)], fill=255); d.rounded_rectangle([164, 60, 204, 196], radius=14, fill=255)
def prev(d, g):
    d.polygon([(204, 60), (204, 196), (96, 128)], fill=255); d.rounded_rectangle([52, 60, 92, 196], radius=14, fill=255)
def speaker(d):
    d.rounded_rectangle([34, 98, 82, 158], radius=10, fill=255); d.polygon([(70, 98), (130, 50), (130, 206), (70, 158)], fill=255)
def sound(d, g):
    speaker(d)
    d.arc([112, 82, 178, 174], start=-50, end=50, fill=255, width=22); d.arc([126, 52, 226, 204], start=-48, end=48, fill=255, width=22)
def mute(d, g):
    speaker(d); w = 24
    d.line([(158, 98), (218, 158)], fill=255, width=w); d.line([(218, 98), (158, 158)], fill=255, width=w)
    for p in [(158, 98), (218, 158), (218, 98), (158, 158)]: d.ellipse([p[0]-w/2, p[1]-w/2, p[0]+w/2, p[1]+w/2], fill=255)
for name, fn in [("play", play), ("pause", pause), ("next", nxt), ("prev", prev), ("sound", sound), ("mute", mute)]:
    stroke_shape(fn).save(f"glyph_{name}.png")
# preview on the kit's blue / red / dark
prev = Image.new("RGBA", (11 * 140 + 20, 3 * 140 + 20), (0, 0, 0, 255))
pd = ImageDraw.Draw(prev)
for r, col in enumerate([(40, 130, 230), (215, 45, 55), (26, 30, 52)]):
    for c, name in enumerate(["x", "minus", "plus", "check", "lock", "play", "pause", "next", "prev", "sound", "mute"]):
        x0, y0 = 10 + c * 140, 10 + r * 140
        pd.rounded_rectangle([x0, y0, x0 + 130, y0 + 130], radius=16, fill=col + (255,))
        g = Image.open(f"glyph_{name}.png").resize((96, 96), Image.LANCZOS)
        prev.alpha_composite(g, (x0 + 17, y0 + 17))
        g2 = Image.open(f"glyph_{name}.png").resize((24, 24), Image.LANCZOS)
        prev.alpha_composite(g2, (x0 + 100, y0 + 100))
prev.save("preview.png")
print("ok")

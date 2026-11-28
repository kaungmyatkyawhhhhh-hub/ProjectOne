# v5 static plate face print: "M WEIGHTS" round the top, the number at the bottom, solid white with a soft dark
# shadow (the old print was hollow outlined text). Transparent PNG, 512 px, laid on the face zone of the v5 look.
import math, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
FONT = "C:/Windows/Fonts/bahnschrift.ttf"
S = 1024
def arc_text(img, text, radius, center_deg, size, top=True):
    f = ImageFont.truetype(FONT, size)
    try: f.set_variation_by_name("Bold")
    except Exception: pass
    widths = [f.getlength(c) for c in text]
    total = sum(widths) + 0.08 * size * (len(text) - 1)
    ang = total / radius
    a = math.radians(center_deg) - (ang / 2 if top else -ang / 2)
    for c, w in zip(text, widths):
        step = (w + 0.08 * size) / radius
        mid = a + (step / 2 if top else -step / 2)
        x, y = S / 2 + radius * math.cos(mid), S / 2 + radius * math.sin(mid)
        g = Image.new("L", (size * 2, size * 2), 0)
        ImageDraw.Draw(g).text((size, size), c, font=f, fill=255, anchor="mm")
        rot = -math.degrees(mid) - 90 if top else -math.degrees(mid) + 90
        g = g.rotate(rot, resample=Image.BICUBIC)
        img.paste(g, (int(x - size), int(y - size)), g) if False else img.alpha_composite(Image.merge("RGBA", (g, g, g, g)), (int(x - size), int(y - size)))
        a += step if top else -step
def number(img, txt, size, y):
    f = ImageFont.truetype(FONT, size)
    try: f.set_variation_by_name("Bold")
    except Exception: pass
    g = Image.new("L", (S, S), 0)
    ImageDraw.Draw(g).text((S / 2, y), txt, font=f, fill=255, anchor="mm")
    img.alpha_composite(Image.merge("RGBA", (g, g, g, g)))
for lb in (5, 10, 25, 35, 45, 55, 100):
    txt = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    arc_text(txt, "M WEIGHTS", 0.255 * S, -90, int(S * 0.085), True)
    number(txt, str(lb), int(S * 0.15), S * 0.765)
    a = txt.getchannel("A")
    sh = a.filter(ImageFilter.GaussianBlur(5)).point(lambda v: int(v * 0.7))
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.alpha_composite(Image.merge("RGBA", (Image.new("L", (S, S), 10), Image.new("L", (S, S), 12), Image.new("L", (S, S), 18), sh)), (3, 4))
    white = Image.merge("RGBA", (Image.new("L", (S, S), 255),) * 3 + (a,))
    out.alpha_composite(white)
    out.resize((512, 512), Image.LANCZOS).save(os.path.join(HERE, "faces", f"face5_Plate{lb}.png"))
print("ok")

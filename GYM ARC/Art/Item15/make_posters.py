# GYM ARC item 15 (15 Dec 2026): event / boss / arm-hall wall posters in the LOADLINE style
# (matte carbon, ONE clipped corner, Montserrat, ember accent). Art: Gemini (src/*.jpg, no people) + our own Studio render.
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
FD = "C:/Users/kaung/AppData/Local/Roblox/Versions/version-1c723b482cbb4ba4/content/fonts/"
def F(w, s): return ImageFont.truetype(FD + "Montserrat-" + w + ".ttf", s)
W, H = 1024, 1536
CARBON = (20, 21, 24); EMBER = (245, 158, 11); WHITE = (236, 233, 228); GREY = (150, 152, 158)

def carbon():
    rng = np.random.default_rng(7)
    a = np.full((H, W, 3), CARBON, np.float32) + rng.normal(0, 2.2, (H, W, 1))
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))

def poster(name, art, eyebrow, title, line, chips, crop=None):
    im = carbon()
    src = Image.open(os.path.join(HERE, art)).convert("RGB")
    if crop: src = src.crop(crop)
    ah = 1040
    s = max(W / src.width, ah / src.height)
    src = src.resize((int(src.width * s), int(src.height * s)), Image.LANCZOS)
    src = src.crop(((src.width - W) // 2, (src.height - ah) // 2, (src.width - W) // 2 + W, (src.height - ah) // 2 + ah))
    fade = Image.linear_gradient("L").resize((W, ah))                    # 0 top -> 255 bottom
    fade = fade.point(lambda v: 255 - max(0, (v - 150)) * 255 // 105)   # solid until 59%, then fades to carbon
    im.paste(src, (0, 0), fade)
    d = ImageDraw.Draw(im)
    x = 72; y = 960
    d.text((x, y), eyebrow, font=F("Bold", 38), fill=EMBER); y += 62
    tf = F("Black", 122)
    while d.textlength(title, font=tf) > W - 2 * x: tf = F("Black", tf.size - 4)
    d.text((x, y), title, font=tf, fill=WHITE); y += tf.size + 22
    d.rectangle((x, y, x + 120, y + 7), fill=EMBER); y += 34
    d.text((x, y), line, font=F("Medium", 44), fill=GREY); y += 92
    for c in chips:                                                     # outlined chips, one row
        cf = F("Bold", 34); w = d.textlength(c, font=cf) + 44
        d.rectangle((x, y, x + w, y + 62), outline=(70, 72, 78), width=3)
        d.text((x + 22, y + 12), c, font=cf, fill=WHITE); x += w + 18
    # the one clipped corner (top-right) with an ember edge
    k = 150
    d.polygon([(W - k, 0), (W, 0), (W, k)], fill=(12, 12, 14))
    d.line([(W - k, 0), (W, k)], fill=EMBER, width=8)
    d.text((72, 64), "GYM ARC", font=F("Black", 40), fill=WHITE)
    im.save(os.path.join(HERE, "out", name + ".png"))
    return im

ps = [
    poster("poster_boulder", "src/boulder.jpg", "// LIVE EVENT", "BOULDER DRAG", "Drag the boulder to the line.", ["EVERY 15 MIN", "SOLO OK", "BIG COINS"]),
    poster("poster_farmers", "src/farmers.jpg", "// LIVE EVENT", "FARMER'S WALK", "Carry the heavy pair to the line.", ["EVERY 15 MIN", "SOLO OK", "BIG COINS"]),
    poster("poster_bosses", "src/barbell.jpg", "// BOSS CORNERS", "5 BOSSES", "Beat their total. Take their spot.", ["LIFT HEAVIER", "WIN TITLES"]),
    poster("poster_arm", "../ArmTable/gate/studio_r8_close.jpg", "// ARM WRESTLING HALL", "TOP 10 DAILY", "The day's top 10 get paid.", ["7 TABLES", "MAIN STAGE"], crop=(250, 180, 1020, 745)),
]
sheet = Image.new("RGB", (4 * 256, 384))
for i, p in enumerate(ps): sheet.paste(p.resize((256, 384)), (i * 256, 0))
sheet.save(os.path.join(HERE, "out", "posters_contact.jpg"))
# alley backdrop: square, slight grade toward the gym's late-night look (cooler shadows, keep amber lights)
al = Image.open(os.path.join(HERE, "src/alley.jpg")).convert("RGB")
a = np.asarray(al).astype(np.float32) / 255
a = a ** 1.08; a[..., 2] *= 1.03
Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(HERE, "out", "alley.png"))
print("ok")

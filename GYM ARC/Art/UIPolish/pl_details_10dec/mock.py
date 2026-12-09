# PL-style seated HUD details: before/after MOCK (offline, no Studio).
# Paints the proposed details onto real Studio shots (PC 1354x801 = the 1920x1080 layout under Kit.ScaleFor;
# phone 844x390 emulated = top 1354x625 of its shot). Art: our own plate renders (Plates/out/lb*.png),
# kit glyphs (Glyphs/glyph_*.png), kit gloss (UIKit/out/gloss.png). Font: Montserrat ExtraBold (the game's).
import os, sys
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(ART, "UIPolish", "pl_bottom_card_10dec")
FONT = os.path.join(ART, "..", "..", "Games", "SpeedArc", "tools", "fonts", "Montserrat.ttf")

def font(px, w=800):
    f = ImageFont.truetype(FONT, int(px))
    f.set_variation_by_axes([w])
    return f

def icon(name, h, rot=0):
    im = Image.open(os.path.join(ART, name)).convert("RGBA") if isinstance(name, str) else name
    if rot: im = im.rotate(rot, expand=True)
    bb = im.getbbox()
    if bb: im = im.crop(bb)
    r = h / max(im.height, im.width)  # fits a square box (a wide minus stays icon-sized)
    return im.resize((max(1, int(im.width * r)), max(1, int(im.height * r))), Image.LANCZOS)

def tint(im, rgb):
    a = im.split()[3]
    out = Image.new("RGBA", im.size, rgb + (255,))
    out.putalpha(a)
    return out

def outlined(d, xy, text, f, fill, ink=(20, 20, 20), w=2, anchor="mm"):
    d.text(xy, text, font=f, fill=fill, anchor=anchor, stroke_width=w, stroke_fill=ink)

def wipe(img, x0, x1, y0, y1, ref_x):
    """repaint a face strip row by row with the face colour at ref_x (keeps the kit's vertical shading)"""
    px = img.load()
    for y in range(y0, y1):
        c = px[ref_x, y]
        for x in range(x0, x1):
            px[x, y] = c

def inpaint(img, box, thresh=150):
    """remove bright HUD text over the 3D scene (the readout) so new text can go there"""
    a = np.array(img.convert("RGB"))
    x0, y0, x1, y1 = box
    sub = a[y0:y1, x0:x1]
    mask = np.zeros(a.shape[:2], np.uint8)
    bright = (sub.max(axis=2) > thresh) | ((sub[:, :, 0] > 170) & (sub[:, :, 1] < 120))
    mask[y0:y1, x0:x1] = bright.astype(np.uint8) * 255
    mask = cv2.dilate(mask, np.ones((7, 7), np.uint8))
    out = cv2.inpaint(a, mask, 9, cv2.INPAINT_TELEA)
    return Image.fromarray(out)

def plate_row(img, d, box, lb, count, ref_dx=8, dark=False, selected=False):
    x0, y0, x1, y1 = box  # face only (lip below stays)
    h = y1 - y0
    wipe(img, x0 + 4, x1 - 4, y0 + 5, y1 - 3, x0 + ref_dx)
    d = ImageDraw.Draw(img)
    pic = icon(os.path.join("Plates", "out", "lb%d.png" % lb), h * 0.82)
    px0, py0 = x0 + int(h * 0.16), y0 + (h - pic.height) // 2
    sh = tint(pic, (0, 0, 0)); sh.putalpha(sh.split()[3].point(lambda v: v * 0.35))
    sh = sh.filter(ImageFilter.GaussianBlur(3))
    img.alpha_composite(sh, (px0 + 2, py0 + 3))
    img.alpha_composite(pic, (px0, py0))
    cx = x0 + int(h * 0.16) + pic.width + (x1 - (x0 + int(h * 0.16) + pic.width)) // 2 - int(h * 0.12)
    f = font(h * 0.40)
    if dark:
        d.text((cx, y0 + h // 2), "%d LB" % lb, font=f, fill=(60, 60, 64), anchor="mm")
    else:
        outlined(d, (cx, y0 + h // 2), "%d LB" % lb, f, (255, 255, 255), w=max(2, int(h * 0.035)))
    if count:
        outlined(d, (x1 - int(h * 0.14), y0 + h // 2), "x%d" % count, font(h * 0.27), (255, 255, 255), w=max(2, int(h * 0.03)), anchor="rm")
    return d

def star_icon(px=256):
    """stand-in for the kit's Pieces.Icon("star") (lucide star, white)"""
    import math
    im = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    pts = []
    for i in range(10):
        r = px * (0.48 if i % 2 == 0 else 0.2)
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((px / 2 + r * math.cos(a), px / 2 + 0.04 * px + r * math.sin(a)))
    d.polygon(pts, fill=(255, 255, 255, 255))
    return im

def minus_icon(px=256):
    """stand-in for the kit's Pieces.Icon("minus") (lucide minus: one rounded stroke)"""
    im = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    ImageDraw.Draw(im).rounded_rectangle((px * 0.1, px * 0.42, px * 0.9, px * 0.58), radius=int(px * 0.08), fill=(255, 255, 255, 255))
    return im

def kit_button(img, box, word, glyph, rot=0):
    x0, y0, x1, y1 = box  # face area
    h = y1 - y0
    wipe(img, x0 + 6, x1 - 6, y0 + 3, y1 - 2, x0 + 4)
    d = ImageDraw.Draw(img)
    g = tint(icon(os.path.join("Glyphs", glyph) if isinstance(glyph, str) else glyph, h * 0.40, rot), (255, 255, 255))
    gap = h * 0.12
    f = font(h * 0.40)
    tw = d.textlength(word, font=f)
    if g.width + gap + tw > (x1 - x0) * 0.86:
        g = Image.new("RGBA", (1, 1), (0, 0, 0, 0)); gap = 0  # no room: the word alone, at its live size
    total = g.width + gap + tw
    sx = x0 + ((x1 - x0) - total) / 2
    # the glyph gets the same dark ink edge as the words
    ink = tint(g, (20, 20, 20)).filter(ImageFilter.MaxFilter(5))
    gy = int(y0 + (h - g.height) / 2)
    img.paste(ink, (int(sx) - 2, gy - 2), ink.resize((ink.width, ink.height)))
    img.paste(g, (int(sx), gy), g)
    outlined(d, (sx + g.width + gap, y0 + h / 2), word, f, (255, 255, 255), w=2, anchor="lm")

def bar_details(img, box):
    """kit gloss as a soft top shine inside the fill + faint notches every 10%"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    # top shine: white, 26% -> 0 over the top 45%
    for i in range(int(h * 0.45)):
        a = int(66 * (1 - i / (h * 0.45)))
        ld.line([(x0 + h // 2, y0 + 3 + i), (x1 - h // 2, y0 + 3 + i)], fill=(255, 255, 255, a))
    # notches: short dark ticks at 10..90%, on the bottom third only (never through the numbers)
    for k in range(1, 10):
        x = x0 + int(w * k / 10)
        ld.line([(x, y1 - int(h * 0.30)), (x, y1 - 5)], fill=(0, 30, 40, 90), width=2)
    img.alpha_composite(layer)

def readout(img, reps_box, weight_box, reps, lb, pr=True, scale=1.0):
    img2 = inpaint(img.convert("RGB"), (min(reps_box[0], weight_box[0]), reps_box[1], weight_box[2], weight_box[3])).convert("RGBA")
    d = ImageDraw.Draw(img2)
    f = font(31 * scale)
    outlined(d, (reps_box[2], (reps_box[1] + reps_box[3]) / 2), "%d Reps" % reps, f, (255, 255, 255), w=max(2, int(3 * scale)), anchor="rm")
    wy = (weight_box[1] + weight_box[3]) / 2
    wtxt = "%d LB" % lb
    outlined(d, (weight_box[2], wy), wtxt, f, (255, 255, 255), w=max(2, int(3 * scale)), anchor="rm")
    if pr:
        tw = d.textlength(wtxt, font=f)
        outlined(d, (weight_box[2] - tw - 10 * scale, wy + 2 * scale), "NEW PR", font(17 * scale), (255, 206, 64), w=max(2, int(2 * scale)), anchor="rm")
    return img2

def selected_glow(img, box, scale=1.0):
    x0, y0, x1, y1 = box
    glow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle((x0 - 2, y0 - 2, x1 + 2, y1 + 2), radius=int(12 * scale), outline=(255, 255, 255, 150), width=int(6 * scale))
    glow = glow.filter(ImageFilter.GaussianBlur(5 * scale))
    img.alpha_composite(glow)

# ---------------------------------------------------------------- PC
def pc():
    img = Image.open(os.path.join(SRC, "v3_remove_best_too_heavy.jpg")).convert("RGBA")
    before = img.copy()
    d = ImageDraw.Draw(img)
    kit_button(img, (1059, 168, 1192, 222), "Remove", minus_icon())
    kit_button(img, (1202, 168, 1335, 222), "Best", star_icon())
    rows = [((1074, 265, 1319, 347), 5, 0, True), ((1074, 363, 1319, 445), 10, 0, False),
            ((1074, 461, 1319, 543), 25, 0, False), ((1076, 561, 1317, 640), 45, 2, False)]
    for box, lb, n, dark in rows:
        plate_row(img, d, box, lb, n, dark=dark)
    selected_glow(img, (1072, 557, 1321, 645))
    bar_details(img, (33, 649, 334, 700))
    img = readout(img, (1150, 684, 1338, 724), (1060, 740, 1338, 784), 8, 225)
    return before, img

# ---------------------------------------------------------------- phone 844x390 (shot = 1354x801, phone = top 625 px)
def phone():
    full = Image.open(os.path.join(SRC, "v3_844.jpg")).convert("RGBA")
    img = full.crop((0, 0, 1354, 625))
    before = img.copy()
    d = ImageDraw.Draw(img)
    kit_button(img, (1136, 80, 1229, 124), "Remove", minus_icon())
    kit_button(img, (1240, 80, 1335, 124), "Best", star_icon())
    rows = [((1147, 160, 1325, 226), 5, 0, True), ((1147, 241, 1325, 305), 10, 0, False),
            ((1147, 321, 1325, 385), 25, 0, False), ((1147, 401, 1325, 466), 45, 0, False)]
    for box, lb, n, dark in rows:
        plate_row(img, d, box, lb, n, dark=dark)
    bar_details(img, (33, 473, 334, 524))
    img = readout(img, (1150, 505, 1338, 542), (1060, 550, 1338, 588), 8, 215)
    return before, img

def sheet(name, before, after, size, note):
    b = before.convert("RGB").resize(size, Image.LANCZOS)
    a = after.convert("RGB").resize(size, Image.LANCZOS)
    W, H = size
    out = Image.new("RGB", (W * 2 + 30, H + 90), (24, 26, 32))
    out.paste(b, (0, 70)); out.paste(a, (W + 30, 70))
    d = ImageDraw.Draw(out)
    d.text((10, 20), "BEFORE (live v3536)", font=font(28), fill=(220, 220, 220))
    d.text((W + 40, 20), "AFTER (mock): " + note, font=font(28), fill=(255, 206, 64))
    out.save(os.path.join(HERE, name), quality=92)
    a.save(os.path.join(HERE, name.replace("sheet", "after")), quality=92)

if __name__ == "__main__":
    b, a = pc()
    # PC: the 1354x801 Studio view scaled to 1920 wide, cropped to 1080 high (same layout under the one-scale rule)
    def to1080(im):
        im = im.convert("RGB").resize((1920, int(801 * 1920 / 1354)), Image.LANCZOS)
        return im.crop((0, im.height - 1080, 1920, im.height))
    sheet("01_sheet_pc_1920x1080.jpg", to1080(b), to1080(a), (1920, 1080), "plate pictures, x2 readable, kit icons, bar shine + 10% notches, NEW PR")
    b, a = phone()
    sheet("02_sheet_phone_844x390.jpg", b, a, (844, 390), "same, phone")
    # phone at 2x too, for reading
    sheet("03_sheet_phone_2x.jpg", b, a, (1354, 625), "phone, 1.6x for reading")
    print("ok")

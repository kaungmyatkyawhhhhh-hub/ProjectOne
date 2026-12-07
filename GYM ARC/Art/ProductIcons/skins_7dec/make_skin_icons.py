# Skin product icons (7 Dec, founder): the skin's texture fills a 512 square, the big round VariantBadge in the middle
# (texture disc, edge vignette, top sheen, ring in the skin colour, its emblem). No text.
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
TEX = "Assets/alters/variants/alter_%s_color_1024.png"
EM = sys.argv[1]  # folder with <art>_em.png
OUT = "Art/ProductIcons/skins_7dec/"
SK = {"inferno": (153, 18, 9), "frostbite": (165, 210, 244), "blackmarble": (19, 18, 16), "patina": (119, 127, 75), "rosegold": (228, 160, 161)}
S = 512
def radial(size, inner, outer):
    y, x = np.mgrid[0:size, 0:size]; r = np.hypot(x - size / 2, y - size / 2) / (size / 2)
    return np.clip((r - inner) / (outer - inner), 0, 1)
for art, mean in SK.items():
    tex = Image.open(TEX % art).convert("RGB")
    bg = tex.crop((0, 0, 640, 640)).resize((S, S), Image.LANCZOS)
    bg = ImageEnhance.Brightness(bg).enhance(0.55)
    v = (radial(S, 0.3, 1.45) * 200).astype(np.uint8)
    bg = Image.composite(Image.new("RGB", (S, S), (0, 0, 0)), bg, Image.fromarray(v))
    D = 420; x0 = (S - D) // 2
    # badge disc: texture crop (like ImageRectSize 320), vignette, sheen
    disc = tex.crop((200, 200, 520, 520)).resize((D, D), Image.LANCZOS).convert("RGBA")
    vig = (radial(D, 0.35, 1.0) * 0.65 * 255).astype(np.uint8)
    disc = Image.alpha_composite(disc, Image.merge("RGBA", [Image.new("L", (D, D), 0)] * 3 + [Image.fromarray(vig)]))
    yy = np.linspace(1, 0, D)[:, None].repeat(D, 1); sheen = (np.clip((yy - 0.5) * 2, 0, 1) * 0.22 * 255).astype(np.uint8)
    disc = Image.alpha_composite(disc, Image.merge("RGBA", [Image.new("L", (D, D), 255)] * 3 + [Image.fromarray(sheen)]))
    big = 4
    m = Image.new("L", (D * big, D * big), 0); ImageDraw.Draw(m).ellipse((0, 0, D * big - 1, D * big - 1), fill=255); m = m.resize((D, D), Image.LANCZOS)
    disc.putalpha(m)
    out = bg.convert("RGBA")
    # soft shadow + dark outline + ring in the skin colour lightened
    sh = Image.new("L", (S, S), 0); ImageDraw.Draw(sh).ellipse((x0 - 6, x0 + 4, x0 + D + 6, x0 + D + 16), fill=200)
    out = Image.alpha_composite(out, Image.merge("RGBA", [Image.new("L", (S, S), 0)] * 3 + [sh.filter(ImageFilter.GaussianBlur(12))]))
    ring = tuple(int(c + (255 - c) * 0.45) for c in mean)
    rl = Image.new("RGBA", (S * big, S * big), (0, 0, 0, 0)); d = ImageDraw.Draw(rl)
    d.ellipse(((x0 - 14) * big, (x0 - 14) * big, (x0 + D + 14) * big, (x0 + D + 14) * big), fill=(16, 16, 25, 255))
    d.ellipse(((x0 - 9) * big, (x0 - 9) * big, (x0 + D + 9) * big, (x0 + D + 9) * big), fill=ring + (255,))
    out = Image.alpha_composite(out, rl.resize((S, S), Image.LANCZOS))
    out.alpha_composite(disc, (x0, x0))
    em = Image.open(f"{EM}/{art}_em.png").convert("RGBA")
    bb = em.getbbox(); em = em.crop(bb)
    k = int(D * 0.78) / max(em.size); em = em.resize((int(em.width * k), int(em.height * k)), Image.LANCZOS)
    a = em.split()[3]; shadow = Image.new("RGBA", em.size, (0, 0, 0, 0)); shadow.putalpha(a.filter(ImageFilter.GaussianBlur(6)).point(lambda p: p * 0.6))
    cx, cy = (S - em.width) // 2, (S - em.height) // 2
    out.alpha_composite(shadow, (cx, cy + 6)); out.alpha_composite(em, (cx, cy))
    out.convert("RGB").save(OUT + f"skin_{art}_512.png")
    print("ok", art)

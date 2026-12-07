# Store aura CARD art (owner 7 Dec: "icons look pretty small compared to the frame, in gym league ... complete different").
# Full-bleed square like Gym League's pass hexes: the figure head-to-waist fills ~88% of the height, the aura glow reaches
# the edges, an opaque dark background tinted with the aura colour. The card's own rounded corners clip it; the name sits
# on a dark fade the UI draws over the bottom. Source: the same black/white captures as compose.py.
import sys, numpy as np
from PIL import Image, ImageFilter
from compose import COL, ld, PB, span  # (compose.py's matte inputs)
S = 512
def matte(name):
    B, W = ld(f"raw/{name}_b.jpg"), ld(f"raw/{name}_w.jpg")
    a = np.clip(1 - (W - B).mean(axis=2) / span, 0, 1)
    a = np.clip((a - 0.06) / 0.94, 0, 1)
    rgb = np.clip((B - (1 - a)[..., None] * PB) / np.maximum(a, 0.02)[..., None], 0, 255)
    return Image.fromarray(np.dstack([rgb, a * 255]).astype(np.uint8), "RGBA")
def card(name):
    c = np.array(COL[name], np.float32)
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    # background: near-black tinted with the aura colour, brighter in the middle
    d = np.hypot((x - 256) / 360, (y - 200) / 330)
    base = np.array([10, 12, 18], np.float32)
    bg = base[None, None] + c[None, None] * (0.10 + 0.55 * np.clip(1 - d, 0, 1) ** 1.6)[..., None]
    core = np.clip(1 - d / 0.45, 0, 1) ** 2
    bg = bg * (1 - core[..., None] * 0.35) + 255 * core[..., None] * 0.35
    out = Image.fromarray(np.clip(bg, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    # the figure: head top at ~7% of the height, the waist at the bottom edge
    cx, top, size = 677, 140, 580
    fig = matte(name).crop((cx - size // 2, top, cx + size // 2, top + size)).resize((S, S), Image.LANCZOS)
    # a soft colour halo right around the body (reads as the aura even when the effect is thin)
    al = np.asarray(fig)[..., 3].astype(np.float32) / 255
    halo = Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(18))
    h = np.asarray(halo).astype(np.float32) / 255 * 0.85
    hl = np.dstack([np.broadcast_to(c, (S, S, 3)), h * 255]).astype(np.uint8)
    out = Image.alpha_composite(out, Image.fromarray(hl, "RGBA"))
    out = Image.alpha_composite(out, fig)
    return out.convert("RGB")
if __name__ == "__main__":
    import os
    os.makedirs("card", exist_ok=True)
    for name in (sys.argv[1:] or ["Inferno", "BloodMoon", "Void", "Neon", "Galaxy", "Royal", "NorthStar"]):
        card(name).save(f"card/{name}.png")
    print("ok")

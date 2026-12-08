# Store cards from the v7 real renders (8-9 Dec 2026). The background is OUR existing aura-card look
# (AuraPortraits/compose_v6.card: dark navy base + the item's own colour as a soft radial glow + a hot core), not a
# flat panel. On top: the game's own render (compose_v7.layer), a soft colour halo behind the figure, a gentle vignette.
# Nothing is painted on the figure.  python cards_v7.py aura Inferno BloodMoon ...  |  python cards_v7.py skin Inferno ...
import sys, os, numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compose_v7 import layer, OUT

AURA_COL = {"Inferno": (255, 59, 31), "BloodMoon": (220, 20, 40), "Void": (150, 60, 255), "Neon": (255, 63, 210),
            "Galaxy": (120, 80, 255), "Royal": (170, 70, 255), "NorthStar": (255, 225, 140)}
SKIN_COL = {"Inferno": (255, 90, 30), "Frostbite": (130, 200, 255), "BlackMarble": (200, 170, 90), "Patina": (60, 190, 150),
            "RoseGold": (255, 160, 150), "Zombie": (120, 220, 90)}
S = 1024


def background(c):
    c = np.array(c, np.float32)
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    d = np.hypot((x - 256) / 360, (y - 210) / 330)
    base = np.array([10, 12, 18], np.float32)
    bg = base[None, None] + c[None, None] * (0.10 + 0.55 * np.clip(1 - d, 0, 1) ** 1.6)[..., None]
    core = np.clip(1 - d / 0.45, 0, 1) ** 2
    bg = bg * (1 - core[..., None] * 0.30) + 255 * core[..., None] * 0.30
    # soft vignette to the corners
    v = np.clip(1 - np.hypot((x - 256) / 300, (y - 256) / 300) ** 2 * 0.35, 0.55, 1)
    return Image.fromarray(np.clip(bg * v[..., None], 0, 255).astype(np.uint8), "RGB").convert("RGBA")


def card(name, col, crop=(718, 175, 600), frame="bust"):
    cx, top, s = crop
    fig = layer(name, frame).crop((cx - s // 2, top, cx + s // 2, top + s)).resize((S, S), Image.LANCZOS)
    out = background(col)
    al = np.asarray(fig)[..., 3].astype(np.float32) / 255
    halo = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(20))).astype(np.float32) / 255 * 0.55
    out = Image.alpha_composite(out, Image.fromarray(np.dstack([np.broadcast_to(np.array(col, np.float32), (S, S, 3)), halo * 255]).astype(np.uint8), "RGBA"))
    out = Image.alpha_composite(out, fig)
    return out.convert("RGB")


if __name__ == "__main__":
    kind, names = sys.argv[1], sys.argv[2:]
    cols = AURA_COL if kind == "aura" else SKIN_COL
    os.makedirs(OUT, exist_ok=True)
    for n in names:
        shot = n if kind == "aura" else "Skin_" + n
        card(shot, cols[n]).save(f"{OUT}/card_{kind}_{n}.png")
        print("ok", kind, n)

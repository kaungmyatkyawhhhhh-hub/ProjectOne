# Aura icons + cards in the v6 look (7 Dec 2026, founder OK on AuraVFX v6 -> "re-render the Store aura icons").
# v6 auras have live Trails (spiral ribbons) and charms that can't be frozen like particles, so the old black/white
# difference matte of EVERY aura would ghost. New capture method, same camera / lights / crops as compose.py + card.py:
#   raw6/body_b.jpg, raw6/body_w.jpg   the rig with NO aura on black / white   -> the body matte (same for every aura)
#   raw6/<Name>_b.jpg                  the aura live on black (one frame)        -> body pixels as lit + the effect as emission
#   raw6/<Name>_cb.jpg / _cw.jpg       (charm auras only) particles + trails off, charms frozen, black / white -> charm matte
# Outside the body the black capture IS the effect's emission (additive): alpha = its brightest channel, rgb = colour / alpha.
import sys, os, numpy as np
from PIL import Image, ImageFilter
from compose import COL, glow
ld = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
PB, PW = ld("raw6/plate_b.jpg"), ld("raw6/plate_w.jpg")
span = np.maximum((PW - PB).mean(axis=2), 30)

def matte(B, W):
    a = np.clip(1 - (W - B).mean(axis=2) / span, 0, 1)
    return np.clip((a - 0.06) / 0.94, 0, 1)

BODY = matte(ld("raw6/body_b.jpg"), ld("raw6/body_w.jpg"))

def layer(name):
    C = ld(f"raw6/{name}_b.jpg")
    solid = BODY.copy()
    if os.path.exists(f"raw6/{name}_cb.jpg"):
        solid = np.maximum(solid, matte(ld(f"raw6/{name}_cb.jpg"), ld(f"raw6/{name}_cw.jpg")))
    # the effect outside solid things: emission over black (minus the black plate's own value)
    e = np.clip(C - PB, 0, 255)
    ea = np.clip(e.max(axis=2) / 255 * 1.15, 0, 1)
    ea = np.where(ea < 0.035, 0, ea)  # (jpeg noise on the black plate)
    a = solid + (1 - solid) * ea
    rgb = np.where(solid[..., None] > 0.5, C, np.clip(e / np.maximum(ea, 0.02)[..., None], 0, 255))
    # soft edge for the solid part: un-premultiply against the black plate like compose.py
    rgb = np.where((solid[..., None] > 0.02) & (solid[..., None] <= 0.5),
                   np.clip((C - (1 - solid)[..., None] * PB) / np.maximum(solid, 0.02)[..., None], 0, 255), rgb)
    # body tone to the approved v2916 portraits (paler peach skin, grey-black tank): lift + a little less saturation
    b = BODY[..., None]
    lum = rgb.mean(axis=2, keepdims=True)
    lifted = np.clip((rgb * 0.82 + lum * 0.18) * 1.16 + 14, 0, 255)
    rgb = rgb * (1 - b) + lifted * b
    return Image.fromarray(np.dstack([rgb, a * 255]).astype(np.uint8), "RGBA")

def portrait(name):
    cx, top, size = 677, 130, 620
    return layer(name).crop((cx - size // 2, top, cx + size // 2, top + size)).resize((512, 512), Image.LANCZOS)

def icon(name):
    out = Image.alpha_composite(glow(COL[name]), portrait(name))
    a = np.asarray(out).astype(np.float32)
    yy = np.arange(512, dtype=np.float32)[:, None]
    xx = np.arange(512, dtype=np.float32)[None, :]
    a[..., 3] *= np.clip((500 - yy) / 90, 0, 1)
    a[..., 3] *= np.clip((262 - np.hypot(xx - 256, yy - 250)) / 70, 0, 1)
    return Image.fromarray(a.astype(np.uint8), "RGBA")

def card(name):
    S = 512
    c = np.array(COL[name], np.float32)
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    d = np.hypot((x - 256) / 360, (y - 200) / 330)
    base = np.array([10, 12, 18], np.float32)
    bg = base[None, None] + c[None, None] * (0.10 + 0.55 * np.clip(1 - d, 0, 1) ** 1.6)[..., None]
    core = np.clip(1 - d / 0.45, 0, 1) ** 2
    bg = bg * (1 - core[..., None] * 0.35) + 255 * core[..., None] * 0.35
    out = Image.fromarray(np.clip(bg, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    cx, top, size = 677, 140, 580
    fig = layer(name).crop((cx - size // 2, top, cx + size // 2, top + size)).resize((S, S), Image.LANCZOS)
    al = np.asarray(fig)[..., 3].astype(np.float32) / 255
    halo = Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(18))
    h = np.asarray(halo).astype(np.float32) / 255 * 0.6
    out = Image.alpha_composite(out, Image.fromarray(np.dstack([np.broadcast_to(c, (S, S, 3)), h * 255]).astype(np.uint8), "RGBA"))
    return Image.alpha_composite(out, fig).convert("RGB")

CARDS = ["Inferno", "BloodMoon", "Void", "Neon", "Galaxy", "Royal", "NorthStar", "CandyCaneAura", "BlizzardAura"]
if __name__ == "__main__":
    os.makedirs("out6", exist_ok=True); os.makedirs("card6", exist_ok=True)
    names = sys.argv[1:] or [n for n in COL if os.path.exists(f"raw6/{n}_b.jpg")]
    for n in names:
        icon(n).save(f"out6/{n}.png")
        if n in CARDS: card(n).save(f"card6/{n}.png")
    print("ok", len(names))

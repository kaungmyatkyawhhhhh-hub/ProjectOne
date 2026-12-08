# Store aura cards v8 (9 Dec 2026, slot 15, founder: "the v7 aura cards are the same flat avatar on a tint, no visible aura").
# Changes from cards_v7:
#  - full 3/4 body (rig frame "full34"), so the aura's swirls and its ground ring are in the picture;
#  - a different pose per aura; each shot has its OWN body matte (<N>_bb / <N>_bw), never a copy;
#  - the aura's emission can be lifted in post (GLOW) on top of the in-game photo boost (rig o.boost), never on the body;
#  - background: a darker base so the colour glows; its radial glow is scaled to S (v7 had it at 512-px coordinates,
#    which put a blob top-left on the 1024 cards).
#   python cards_v8.py Inferno BloodMoon ...  [--crop cx,top,size]
import sys, os, argparse, numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compose_v7 import layer, OUT

AURA_COL = {"Inferno": (255, 70, 25), "BloodMoon": (225, 20, 45), "Void": (150, 60, 255), "Neon": (255, 63, 210),
            "Galaxy": (110, 90, 255), "Royal": (175, 80, 255), "NorthStar": (255, 220, 130)}
S = 1024
GLOW = 1.35


def background(c):
    c = np.array(c, np.float32)
    y, x = np.mgrid[0:S, 0:S].astype(np.float32) / S
    d = np.hypot((x - 0.5) / 0.62, (y - 0.46) / 0.58)
    base = np.array([6, 7, 12], np.float32)
    bg = base[None, None] + c[None, None] * (0.05 + 0.42 * np.clip(1 - d, 0, 1) ** 2.0)[..., None]
    v = np.clip(1 - np.hypot((x - 0.5) / 0.6, (y - 0.5) / 0.6) ** 2 * 0.45, 0.45, 1)
    return Image.fromarray(np.clip(bg * v[..., None], 0, 255).astype(np.uint8), "RGB").convert("RGBA")


def card(name, col, crop):
    cx, top, s = crop
    fig = layer(name, "full34").crop((cx - s // 2, top, cx + s // 2, top + s)).resize((S, S), Image.LANCZOS)
    f = np.asarray(fig).astype(np.float32)
    body = layer_body(name).crop((cx - s // 2, top, cx + s // 2, top + s)).resize((S, S), Image.LANCZOS)
    solid = np.asarray(body).astype(np.float32)[..., 3] / 255
    # lift the aura's own light (not the body): alpha of the emission part x GLOW
    a = f[..., 3] / 255
    em = np.clip(a - solid, 0, 1)
    a2 = np.clip(solid + em * GLOW, 0, 1)
    f[..., 3] = a2 * 255
    fig = Image.fromarray(f.astype(np.uint8), "RGBA")
    out = background(col)
    halo = np.asarray(Image.fromarray((solid * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(28))).astype(np.float32) / 255 * 0.45
    out = Image.alpha_composite(out, Image.fromarray(np.dstack([np.broadcast_to(np.array(col, np.float32), (S, S, 3)), halo * 255]).astype(np.uint8), "RGBA"))
    out = Image.alpha_composite(out, fig)
    return out.convert("RGB")


def layer_body(name):
    # the body matte alone (alpha), from the same files layer() uses
    from compose_v7 import plates, matte, ld, RAW
    PB, span = plates("full34")
    b = matte(ld(f"{RAW}/{name}_bb.jpg"), ld(f"{RAW}/{name}_bw.jpg"), span)
    return Image.fromarray(np.dstack([np.zeros(b.shape + (3,)), b * 255]).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("names", nargs="+")
    ap.add_argument("--crop", default="677,40,720")
    o = ap.parse_args()
    crop = tuple(int(v) for v in o.crop.split(","))
    os.makedirs(OUT, exist_ok=True)
    for n in o.names:
        card("A8_" + n, AURA_COL[n], crop).save(f"{OUT}/card8_aura_{n}.png")
        print("ok", n)

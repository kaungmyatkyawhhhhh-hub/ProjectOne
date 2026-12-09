# Store round 3c (9 Dec 2026, founder review): pass/boost cards in the aura-card look.
# Raw shots: raw7/P2_<key>_b/_w (+ _bb/_bw body-only plates when an effect is in the shot), lit in Studio with
# rig v7 (warm key + a rim in the pass colour). Here: radial glow in the pass colour, a soft halo, dark vignette,
# the avatar at ~85% of the card's height.
#   python cards_v12.py [keys...]  -> out7/pass12_<key>.png / boost12_<key>.png (1024, opaque)
import sys, os, numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compose_v7 import layer, OUT, RAW
from cards_v8 import background, S

HUD = 62
COL = {"AutoLift": (255, 60, 50), "DoubleGains": (60, 160, 255), "DoubleCoins": (90, 220, 110), "Pumped": (255, 120, 40),
       "AutoGainsPack": (255, 200, 70), "StarterPack": (40, 210, 200)}
KIND = {"StarterPack": "boost12"}

def cut(name):
    a = np.asarray(layer(name, "full34")).copy()
    a[:HUD, :, 3] = 0
    return Image.fromarray(a, "RGBA")

def bbox(a, thr=60):
    ys, xs = np.where(a > thr)
    return xs.min(), ys.min(), xs.max(), ys.max()

def card(name, col, fill=0.85):
    fig = cut(name)
    from cards_v8 import layer_body
    solid = np.asarray(layer_body(name))[..., 3].copy()
    solid[:HUD] = 0
    # the subject's height from a centre band (side orbs / coins flying wide don't shrink him), ~85% of the card
    W0 = solid.shape[1]; xs = np.where(solid.max(axis=0) > 60)[0]
    mid = int(np.median(np.where(solid > 60)[1]))
    band = solid.copy(); band[:, :max(0, mid - 190)] = 0; band[:, mid + 190:] = 0
    x0, y0, x1, y1 = bbox(band)
    h = y1 - y0
    side = int(h / fill)
    cx, cy = mid, (y0 + y1) // 2 - int(side * 0.015)
    big = Image.new("RGBA", (fig.width + 2 * side, fig.height + 2 * side), (0, 0, 0, 0))
    big.paste(fig, (side, side))
    fig = big.crop((cx + side - side // 2, cy + side - side // 2, cx + side + side // 2, cy + side + side // 2)).resize((S, S), Image.LANCZOS)
    a = np.asarray(fig).astype(np.float32)[..., 3] / 255
    out = background(col)
    # (round 3c) the glow fades out toward the edges (alpha), so the render melts into the card's own face colour
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32) / S
    d = np.hypot((xx - 0.5) / 0.5, (yy - 0.47) / 0.53)
    fade = np.clip((1.0 - d) / 0.45, 0, 1) ** 1.4
    o = np.asarray(out).astype(np.float32); o[..., 3] = fade * 255
    out = Image.fromarray(o.astype(np.uint8), "RGBA")
    halo = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(34))).astype(np.float32) / 255 * 0.55
    out = Image.alpha_composite(out, Image.fromarray(np.dstack([np.broadcast_to(np.array(col, np.float32), (S, S, 3)), halo * 255]).astype(np.uint8), "RGBA"))
    out = Image.alpha_composite(out, fig)
    return out

if __name__ == "__main__":
    keys = sys.argv[1:] or list(COL)
    for k in keys:
        src = f"P2_{k}" if os.path.exists(f"{RAW}/P2_{k}_b.jpg") else (("B_" if k == "StarterPack" else "P_") + k)
        card(src, COL[k]).save(f"{OUT}/{KIND.get(k, 'pass12')}_{k}.png")
        print(k, "<-", src)

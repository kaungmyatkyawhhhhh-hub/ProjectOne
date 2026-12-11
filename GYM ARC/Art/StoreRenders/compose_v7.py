# Store real renders v7 (8 Dec 2026): raw in-game captures from store_render_rig_v7.lua -> transparent cutouts.
# Same matte method as AuraPortraits/compose_v6.py, but every shot has its OWN body matte (pose and skin change the
# silhouette). Files in raw7/ (1354x801 screen_capture JPEGs):
#   plate_b.jpg / plate_w.jpg        empty black / white backdrop (once per framing: plate_b_full.jpg for "full")
#   <N>_b.jpg                        the shot live on black (aura running, if any)
#   <N>_bb.jpg / <N>_bw.jpg          the same body, NO aura, on black / white  -> body matte
#   <N>_cb.jpg / <N>_cw.jpg          (charm auras) particles + trails off, charms frozen, black / white -> charm matte
# No repaint: pixels are the game's own. Post: crop, the effect's emission kept as glow, nothing drawn on the body.
#   python compose_v7.py <N> [<N> ...] [--crop cx,top,size] [--out 512]
import sys, os, argparse, numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "raw7")
OUT = os.path.join(HERE, "out7")
ld = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.float32)


def plates(frame):
    sfx = "" if frame == "bust" else "_" + frame
    PB, PW = ld(f"{RAW}/plate_b{sfx}.jpg"), ld(f"{RAW}/plate_w{sfx}.jpg")
    return PB, np.maximum((PW - PB).mean(axis=2), 30)


def matte(B, W, span):
    a = np.clip(1 - (W - B).mean(axis=2) / span, 0, 1)
    return np.clip((a - 0.06) / 0.94, 0, 1)


def layer(name, frame="bust"):
    PB, span = plates(frame)
    body = matte(ld(f"{RAW}/{name}_bb.jpg"), ld(f"{RAW}/{name}_bw.jpg"), span)
    C = ld(f"{RAW}/{name}_b.jpg") if os.path.exists(f"{RAW}/{name}_b.jpg") else ld(f"{RAW}/{name}_bb.jpg")
    solid = body.copy()
    if os.path.exists(f"{RAW}/{name}_cb.jpg"):
        solid = np.maximum(solid, matte(ld(f"{RAW}/{name}_cb.jpg"), ld(f"{RAW}/{name}_cw.jpg"), span))
    # outside solid things the black capture IS the effect's emission (additive): alpha = brightest channel
    e = np.clip(C - PB, 0, 255)
    ea = np.clip(e.max(axis=2) / 255 * 1.15, 0, 1)
    ea = np.where(ea < 0.035, 0, ea)
    a = solid + (1 - solid) * ea
    rgb = np.where(solid[..., None] > 0.5, C, np.clip(e / np.maximum(ea, 0.02)[..., None], 0, 255))
    rgb = np.where((solid[..., None] > 0.02) & (solid[..., None] <= 0.5),
                   np.clip((C - (1 - solid)[..., None] * PB) / np.maximum(solid, 0.02)[..., None], 0, 255), rgb)
    return Image.fromarray(np.dstack([rgb, a * 255]).astype(np.uint8), "RGBA")


def cutout(name, crop, size, frame):
    cx, top, s = crop
    im = layer(name, frame).crop((cx - s // 2, top, cx + s // 2, top + s))
    return im.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("names", nargs="+")
    ap.add_argument("--crop", default="677,90,640")
    ap.add_argument("--out", type=int, default=512)
    ap.add_argument("--frame", default="bust")
    o = ap.parse_args()
    crop = tuple(int(v) for v in o.crop.split(","))
    os.makedirs(OUT, exist_ok=True)
    for n in o.names:
        cutout(n, crop, o.out, o.frame).save(f"{OUT}/{n}.png")
        print("ok", n)

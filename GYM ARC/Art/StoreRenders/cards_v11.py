# Store round 3 (9 Dec 2026): real renders for PASSES / BOOSTS + full-body skin cards.
# Raws (rig v7 + props, frame full34, camera 17): raw7/P_<pass>_b/_w, B_<boost>_b/_w, S10_<skin>_b/_w
# (_bb/_bw are copies: no aura, so the whole subject incl. props is the solid matte).
#   python cards_v11.py   -> out7/pass11_<key>.png (transparent, square), boost11_<key>.png, card11_skin_<n>.png
import sys, os, numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compose_v7 import layer, OUT
from cards_v8 import card as aura_card, background, S
HUD = 62  # the HUD's top strip in some captures: never part of a subject

def cut(name):
    im = layer(name, "full34")
    a = np.asarray(im).copy()
    a[:HUD, :, 3] = 0
    return Image.fromarray(a, "RGBA")

def bbox(im, thr=40):
    a = np.asarray(im)[..., 3] > thr
    ys, xs = np.where(a)
    return xs.min(), ys.min(), xs.max(), ys.max()

def square(im, pad=0.06, box=None):
    x0, y0, x1, y1 = box or bbox(im)
    side = int(max(x1 - x0, y1 - y0) * (1 + 2 * pad))
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    big = Image.new("RGBA", (im.width + 2 * side, im.height + 2 * side), (0, 0, 0, 0))
    big.paste(im, (side, side))
    return big.crop((cx + side - side // 2, cy + side - side // 2, cx + side + side // 2, cy + side + side // 2)).resize((S, S), Image.LANCZOS)

PASSES = ["AutoLift", "Pumped", "DoubleGains", "DoubleCoins", "HolidayPass"]
BOOSTS = ["StarterPack", "PremiumPack"]
SKINS = {"Inferno": (255, 70, 25), "Frostbite": (90, 170, 255), "BlackMarble": (200, 170, 90), "Patina": (60, 200, 160),
         "RoseGold": (255, 140, 170), "Zombie": (120, 220, 80)}

if __name__ == "__main__":
    for k in PASSES:
        square(cut("P_" + k)).save(f"{OUT}/pass11_{k}.png"); print("pass", k)
    for k in BOOSTS:
        square(cut("B_" + k), pad=0.04).save(f"{OUT}/boost11_{k}.png"); print("boost", k)
    # AUTO + 2X EXP bundle = its two passes side by side (AUTO REP front-left, 2X EXP behind-right)
    a, b = cut("P_AutoLift"), cut("P_DoubleGains")
    both = Image.new("RGBA", (a.width + 330, a.height), (0, 0, 0, 0))
    both.alpha_composite(b, (330, 0)); both.alpha_composite(a, (0, 25))
    square(both).save(f"{OUT}/pass11_AutoGainsPack.png"); print("pass AutoGainsPack")
    # VIP = the Royal aura it comes with (the round-2 aura raw)
    from cards_v8 import layer_body
    v = np.asarray(layer("A8_Royal", "full34")).copy(); v[:HUD, :, 3] = 0
    x0, y0, x1, y1 = bbox(layer_body("A8_Royal"))
    square(Image.fromarray(v, "RGBA"), pad=0.12, box=(x0, y0, x1, y1)).save(f"{OUT}/pass11_VIP.png"); print("pass VIP")
    # skins: the aura-card look (dark backdrop in the skin's colour), cropped round the body like cards_v10
    for n, col in SKINS.items():
        x0, y0, x1, y1 = bbox(cut("S10_" + n))
        cx = (x0 + x1) // 2
        aura_card("S10_" + n, col, (cx, max(0, y0 - 40), 560)).save(f"{OUT}/card11_skin_{n}.png"); print("skin", n)

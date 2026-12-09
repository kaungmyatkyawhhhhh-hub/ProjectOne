# Store aura cards v10 (9 Dec 2026, round 3, owner: "the guy in store on the aura tab look tiny").
# Same shots and look as cards_v8 (A8_* raws), but each card is cropped around ITS OWN body: centre x = the body's
# centre, top just over the head, square side = SIDE (v8: one 740 crop for all, so the body filled ~half the card width).
# The grid card shows the top ~85% of the square (wide card: ImageRectOffset y 40), so head-to-knees is the readable part
# and the shins sit under the name/price fade.
#   python cards_v10.py [--side 560] [--pad 40]   -> out7/card10_aura_<n>.png
import sys, os, argparse, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cards_v8 import card, layer_body, AURA_COL
from compose_v7 import OUT

NAMES = "Inferno BloodMoon Void Neon Galaxy Royal NorthStar".split()

def crop_for(name, side, pad):
    a = np.asarray(layer_body("A8_" + name))[..., 3] > 128
    ys, xs = np.where(a)
    cx = int((xs.min() + xs.max()) / 2)
    top = max(0, int(ys.min()) - pad)
    return cx, top, side

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("names", nargs="*", default=NAMES)
    ap.add_argument("--side", type=int, default=560)
    ap.add_argument("--pad", type=int, default=40)
    o = ap.parse_args()
    for n in o.names:
        c = crop_for(n, o.side, o.pad)
        card("A8_" + n, AURA_COL[n], c).save(f"{OUT}/card10_aura_{n}.png")
        print("ok", n, c)

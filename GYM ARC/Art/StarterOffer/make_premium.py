"""Premium Pack hero cluster (8 Dec): the Starter cluster's pieces, richer (roll token, DNA, 2 coin stacks, shakes).
Run: python -I make_premium.py -> out/premium_cluster.png"""
import os
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); O = os.path.join(H, "out")
def T(p): im = Image.open(p).convert("RGBA"); return im.crop(im.getbbox())
roll, coins, shakes = T(os.path.join(O, "roll.png")), T(os.path.join(O, "coins.png")), T(os.path.join(O, "shakes.png"))
dna = T(os.path.join(H, "..", "..", "Assets", "kit_icons_2026-11-26", "dna.png"))
c = Image.new("RGBA", (1000, 640), (0, 0, 0, 0))
def put(im, h, cx, cy):
    s = h / im.height; im2 = im.resize((round(im.width * s), round(h)), Image.LANCZOS)
    c.alpha_composite(im2, (round(cx - im2.width / 2), round(cy - im2.height / 2)))
put(dna, 360, 250, 220)       # DNA back left
put(roll, 400, 520, 215)      # roll token back centre (the headline)
put(coins, 260, 790, 300)     # coins back right
put(coins, 300, 300, 450)     # coins front left
put(shakes, 330, 660, 440)    # shakes front right
c = c.crop(c.getbbox()); pad = 12
out = Image.new("RGBA", (c.width + 2 * pad, c.height + 2 * pad)); out.alpha_composite(c, (pad, pad))
out.save(os.path.join(O, "premium_cluster.png")); print(out.size)
pv = Image.new("RGBA", (out.width + 40, out.height + 40), (16, 19, 25, 255)); pv.alpha_composite(out, (20, 20))
pv.convert("RGB").resize((pv.width // 2, pv.height // 2)).save(os.path.join(H, "preview_premium.png"))

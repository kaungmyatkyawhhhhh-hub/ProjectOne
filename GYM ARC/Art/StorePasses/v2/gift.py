"""Gift-a-pass badges: the pass render + "<PASS> / GIFT" wordmark + a gift box breaking the top-right corner.
usage: python gift.py [pass keys...]   needs raw/gift_box.png (red box, gold bow, white bg)"""
import sys, os
import numpy as np
from PIL import Image, ImageFilter
from badge import badge, S
from icons import SPEC

NAMES = {"pumped": "PUMPED", "double_coins": "2X COINS", "double_exp": "2X EXP",
         "auto_rep": "AUTO REP", "vip": "VIP",
         # (7 Dec, gift-everything) the other passes
         "aura_pack": "AURA PACK", "holiday_pass": "HOLIDAY PASS", "extra_trainer": "+1 TRAINER",
         "fourth_trainer": "4TH TRAINER", "bundle_auto_2x": "AUTO+2X EXP", "bundle_vip_2x_coins": "VIP+2X COINS"}


def box_cutout():
    p = "raw/gift_box_cut.png"
    if not os.path.exists(p):
        from rembg import remove, new_session
        im = Image.open("raw/gift_box.png").convert("RGB")
        cut = remove(im, session=new_session("isnet-general-use"))
        cut = cut.crop(cut.getbbox())
        cut.save(p)
    return Image.open(p).convert("RGBA")


def gift(k, box):
    tier = SPEC[k][0]
    b = badge(Image.open(f"raw/{k}.png"), tier, [(NAMES[k], "white"), ("GIFT", "tier", 1.25)],
              word_y=0.79, word_w={"vip": 0.38, "pumped": 0.52, "holiday_pass": 0.72, "fourth_trainer": 0.70, "bundle_auto_2x": 0.72, "bundle_vip_2x_coins": 0.76}.get(k, 0.62))
    bw = int(S * 0.36)
    bx = box.resize((bw, int(box.height * bw / box.width)), Image.LANCZOS)
    # dark contact shadow so the box reads on any glow
    a = np.asarray(bx.split()[3], float)
    sh = Image.new("RGBA", bx.size, (6, 8, 20, 0)); sh.putalpha(Image.fromarray((a * 0.75).astype("uint8")))
    sh = sh.filter(ImageFilter.GaussianBlur(7))
    x, y = S - bw - 6, 4
    b.alpha_composite(sh, (x + 4, y + 8)); b.alpha_composite(bx, (x, y))
    b.save(f"out/gift_{k}.png"); print("gift_" + k)


if __name__ == "__main__":
    box = box_cutout()
    for k in sys.argv[1:] or list(NAMES):
        gift(k, box)

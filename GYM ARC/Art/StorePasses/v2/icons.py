"""Build every v2 badge from raw/<key>.png. usage: python icons.py [keys...]
SPEC: key -> (tier, wordmark lines [(text, 'white'|'tier', scale)], word_y, word_w). No lines = art only."""
import sys, os
from PIL import Image
from badge import badge
W, T = "white", "tier"
SPEC = {
    # passes (character art)
    "auto_rep":       ("red",    [("AUTO", W), ("REP", T)], 0.81, 0.50),
    "double_exp":     ("cyan",   [("2X", W, 1.4), ("EXP", T)], 0.79, 0.50),
    "double_coins":   ("green",  [("2X", W, 1.4), ("COINS", T)], 0.79, 0.56),
    "vip":            ("gold",   [("VIP", T)], 0.83, 0.60),
    "aura_pack":      ("purple", [("AURA", W), ("PACK", T)], 0.79, 0.56),
    "holiday_pass":   ("ice",    [("2X", W, 1.45), ("CANES", T)], 0.76, 0.62),
    "extra_trainer":  ("blue",   [("+1", W, 2.3), ("TRAINER", T)], 0.79, 0.62),
    "fourth_trainer": ("blue",   [("4TH", W, 1.5), ("TRAINER", T)], 0.79, 0.62),
    "pumped":         ("orange", [("PUMPED", T)], 0.82, 0.78),
    "bundle_auto_2x": ("gold",   [("AUTO", W), ("+2X EXP", T)], 0.78, 0.74),
    "north_star":     ("ice",    None, 0, 0),
    "starter_pack":   ("cyan",   [("STARTER", T)], 0.83, 0.78),
    "premium_pack":   ("gold",   [("PREMIUM", T)], 0.83, 0.80),
    # products (hero object art)
    "coins_s":        ("green",  None, 0, 0),
    "coins_m":        ("green",  None, 0, 0),
    "coins_l":        ("green",  None, 0, 0),
    "shakes":         ("orange", None, 0, 0),
    "dna_token":      ("purple", None, 0, 0),
    "dna_token_x3":   ("purple", [("x3", W)], 0.80, 0.34),
    "cane_pack_150":  ("ice",    None, 0, 0),
    "cane_pack_500":  ("ice",    None, 0, 0),
    "cane_pack_1600": ("ice",    None, 0, 0),
}
keys = sys.argv[1:] or [k for k in SPEC if os.path.exists(f"raw/{k}.png")]
os.makedirs("out", exist_ok=True)
for k in keys:
    tier, lines, wy, ww = SPEC[k]
    b = badge(Image.open(f"raw/{k}.png"), tier, lines, word_y=wy, word_w=ww)
    b.save(f"out/{k}.png"); print(k)

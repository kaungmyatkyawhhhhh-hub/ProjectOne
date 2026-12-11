"""Pass capstone item icons (9 Dec): raw Gemini render -> transparent 512 with the same soft superellipse fade as
StorePasses/v2/cutout.py (coins, DNA, shakes). usage: python cut.py"""
import os, numpy as np
from PIL import Image, ImageEnhance
S = 512
os.makedirs("out", exist_ok=True)
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
d = ((np.abs(x - 255.5) / 256) ** 4 + (np.abs(y - 262) / 262) ** 4) ** 0.25
fade = np.clip((1.0 - d) / 0.16, 0, 1) ** 1.4
SAT = {"frost_grip": 1.25, "christmas_crown": 1.0}   # the glove came back greyer than the refs
for k, sat in SAT.items():
    im = Image.open(f"raw/{k}.png").convert("RGB")
    w, h = im.size; m = min(w, h); im = im.crop(((w - m) // 2, (h - m) // 2, (w + m) // 2, (h + m) // 2)).resize((S, S), Image.LANCZOS)
    im = ImageEnhance.Color(im).enhance(sat)
    Image.fromarray(np.dstack([np.asarray(im), (fade * 255).astype(np.uint8)]), "RGBA").save(f"out/{k}.png"); print(k)
# check sheet: each on the pass tile greens/golds and at 84 px
sheet = Image.new("RGB", (4 * 200 + 2 * 100, 200), (24, 28, 36))
ref = Image.open("../StorePasses/v2/art/coins_l.png")
for i, (k, bg) in enumerate([("frost_grip", (30, 70, 45)), ("christmas_crown", (70, 55, 20)), ("frost_grip", (230, 230, 230)), ("christmas_crown", (230, 230, 230))]):
    t = Image.new("RGBA", (200, 200), bg + (255,)); t.alpha_composite(Image.open(f"out/{k}.png").resize((200, 200), Image.LANCZOS)); sheet.paste(t.convert("RGB"), (i * 200, 0))
for i, k in enumerate(["frost_grip", "christmas_crown"]):
    t = Image.new("RGBA", (84, 84), (30, 70, 45, 255)); t.alpha_composite(Image.open(f"out/{k}.png").resize((84, 84), Image.LANCZOS)); sheet.paste(t.convert("RGB"), (800 + i * 100, 58))
sheet.save("check_sheet.png")

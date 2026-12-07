"""Final sheet: Gym League reference strip, then each v2 icon with the old live icon above it (where one exists),
on dark at 180 px and light at 72 px."""
import os
from PIL import Image, ImageDraw, ImageFont
from icons import SPEC
f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 16)
OLD = {k: f"../old/{k}.png" for k in ("auto_rep", "double_exp", "double_coins", "vip", "aura_pack", "extra_trainer")}
OLD.update({"holiday_pass": "../old/aura_pack.png", "fourth_trainer": "../old/extra_trainer.png"})
keys = [k for k in SPEC if os.path.exists(f"out/{k}.png")]
C, per = 200, 8
rows = (len(keys) + per - 1) // per
gl = Image.open("../../../Research/gym_league_2026-12-07/pass_icons_closeup.jpg").convert("RGB")
gl.thumbnail((C * per, 260))
H = gl.size[1] + 40 + rows * (130 + C + 100 + 30)
S = Image.new("RGB", (C * per + 40, H), (16, 22, 40))
d = ImageDraw.Draw(S)
d.text((20, 8), "GYM LEAGUE (reference)", fill=(255, 215, 90), font=f)
S.paste(gl, (20, 30))
y0 = gl.size[1] + 50
for r in range(rows):
    y = y0 + r * (130 + C + 100 + 30)
    d.text((20, y), "OLD (live)" if r == 0 else "", fill=(180, 190, 210), font=f)
    d.rectangle([0, y + 130 + C + 4, S.size[0], y + 130 + C + 100], fill=(236, 238, 242))
    for i, k in enumerate(keys[r * per:(r + 1) * per]):
        x = 20 + i * C
        if k in OLD:
            o = Image.open(OLD[k]).convert("RGBA"); o.thumbnail((100, 100))
            S.paste(o, (x + 50, y + 20), o)
        n = Image.open(f"out/{k}.png").resize((180, 180), Image.LANCZOS)
        S.paste(n, (x + 10, y + 130), n)
        d.text((x + 10, y + 112), k, fill=(255, 215, 90), font=f)
        sm = n.resize((72, 72), Image.LANCZOS)
        S.paste(sm, (x + 64, y + 130 + C + 16), sm)
S.save("preview_v2.png")
print(S.size, len(keys))

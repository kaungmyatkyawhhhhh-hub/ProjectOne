# Final: ChatGPT art -> 1920x1080 + logo top-left in code; then the check sheets.
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import numpy as np
LOGO = r'D:/ObsidianOne/Claude+Obsidian/GYM ARC/Assets/icon_render_25nov/gymarc_logo_v17_xmas_red_1024.png'
art = Image.open('chatgpt_v1.png').convert('RGB').resize((1920, 1080), Image.LANCZOS)
lg = Image.open(LOGO).convert('RGBA'); s = 0.22 * 1920 / lg.size[0]
lg = lg.resize((int(lg.size[0] * s), int(lg.size[1] * s)), Image.LANCZOS)
sh = Image.new('RGBA', lg.size, (0, 0, 0, 0)); sh.putalpha(lg.split()[3].point(lambda v: int(v * 0.45)))
sh = sh.filter(ImageFilter.GaussianBlur(10))
out = art.convert('RGBA'); out.alpha_composite(sh, (50, 50)); out.alpha_composite(lg, (40, 36))
out = out.convert('RGB'); out.save('GYMARC_thumb_blockout_final.png'); out.save('GYMARC_thumb_blockout_final.jpg', quality=92)
font = ImageFont.truetype('arialbd.ttf', 22)
def lab(im, t):
    c = Image.new('RGB', (im.width, im.height + 30), (24, 24, 28)); c.paste(im, (0, 30)); ImageDraw.Draw(c).text((6, 4), t, fill=(235, 235, 235), font=font); return c
# 1) phone home tile (~170x96 at 2x = 340x192) + 384x216, new vs live
live = Image.open(r'../2026-12-07 Remake/v2_winner_template/V2_7ft_gift.jpg').convert('RGB')
genre = [('Gym League', 'genre/Gym_League.png'), ('Power Lifters', 'genre/Power_Lifters.png'), ('Gym Star', 'genre/Gym_Star.png')]
tiles = [('NEW', out), ('LIVE 7ft gift', live)] + [(n, Image.open(p).convert('RGB')) for n, p in genre]
W = 340; row = [lab(im.resize((W, int(W * 9 / 16)), Image.LANCZOS), n) for n, im in tiles]
sheet = Image.new('RGB', (sum(r.width for r in row) + 12 * (len(row) + 1), row[0].height + 24 + 260), (24, 24, 28))
x = 12
for r in row: sheet.paste(r, (x, 12)); x += r.width + 12
# 2) tiny tile row (170 px wide = real phone tile size) + blur test of NEW
y = row[0].height + 30; x = 12
for n, im in tiles:
    t = im.resize((170, 96), Image.LANCZOS); sheet.paste(t, (x, y)); x += 182
b = out.resize((384, 216), Image.LANCZOS).filter(ImageFilter.GaussianBlur(4)); sheet.paste(lab(b, 'NEW blur test'), (x + 20, y))
sheet.save('check_sheet_phone.png')
# 3) blockout | final side by side
bo = Image.open('blockout_v2.png').convert('RGB').resize((960, 540)); fi = out.resize((960, 540))
sbs = Image.new('RGB', (1940, 600), (24, 24, 28)); sbs.paste(lab(bo, 'BLOCKOUT (Blender, grey)'), (6, 6)); sbs.paste(lab(fi, 'FINAL (ChatGPT over Gemini, logo in code)'), (974, 6))
sbs.save('blockout_vs_final.png'); print('ok')

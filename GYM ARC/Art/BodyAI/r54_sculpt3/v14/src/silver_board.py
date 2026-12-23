# silver_board.py <picture prefix> <out.jpg> : Silver (owner's screenshots) beside our offline renders, matched sole to chin; below: small, middle, stage 25 at their true sizes. Pictures _0 front, _1 back, _2 _3 _4 growth, one body each (pic54.py)
import sys, json; from PIL import Image, ImageDraw, ImageFont
P, O = sys.argv[1:3]; M = json.load(open(P + '.json')); f = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/' + ('seguisb.ttf' if b else 'segoeui.ttf'), s); R = 'C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/BodyAI/out/stock_grow_20dec/sw_ref/'
W, HP, HR, TOP = 740, 720, 700, 84; BODY, SOLE = 440, 640      # every top panel: sole to chin = 440 px, sole at y 640
def fit(im, chin, sole, cx):
    k = BODY / (sole - chin); im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS); x, y = round(cx * k - W / 2), round(sole * k - SOLE); c = Image.new('RGB', (W, HP), (58, 55, 52)); c.paste(im, (-x, -y)); return c
A = [('SILVER (screenshot)', fit(Image.open(R + 'SILVER_front.jpg').convert('RGB'), 378, 955, 385)), ('OURS, stage 25 (render)', None), ('SILVER (screenshot)', fit(Image.open(R + 'SILVER_back.jpg').convert('RGB'), 392, 903, 350)), ('OURS, stage 25 (render)', None)]
for i, q in ((1, 0), (3, 1)):
    k = [v for n, v in M.items() if n.startswith(f'{q}_')][0]; A[i] = (A[i][0], fit(Image.open(f'{P}_{q}.png').convert('RGB'), k[1][1], k[0][1], k[0][0]))
G = [Image.open(f'{P}_{q}.png').convert('RGB') for q in (2, 3, 4)]; row = Image.new('RGB', (sum(g.width for g in G), G[0].height)); xs = [sum(g.width for g in G[:i]) for i in range(3)]; [row.paste(g, (x, 0)) for g, x in zip(G, xs)]; kr = 4 * W / row.width; row = row.resize((4 * W, round(row.height * kr)), Image.LANCZOS); S = Image.new('RGB', (4 * W, TOP + HP + 70 + row.height), (24, 24, 27)); d = ImageDraw.Draw(S)
d.text((24, 16), 'OFFLINE RENDER, NOT THE GAME', font=f(38), fill=(255, 196, 80)); d.text((690, 27), 'Ours: Blender, plain light, tank + shorts. Hands and feet are the stock Roblox ones. Silver: enlarged screenshots in their own gym light, one leg mid-step. Matched from sole to chin.', font=f(20, False), fill=(200, 200, 205))
for i, (t, im) in enumerate(A): S.paste(im, (i * W, TOP)); d.rectangle((i * W, TOP + HP - 40, (i + 1) * W, TOP + HP), fill=(24, 24, 27)); d.text((i * W + 16, TOP + HP - 36), t, font=f(24), fill=(255, 255, 255)); i and d.line((i * W, TOP, i * W, TOP + HP), fill=(24, 24, 27), width=4)
S.paste(row, (0, TOP + HP + 70)); ks = [((xs[int(n[0]) - 2] + v[0][0]) * kr, n[2:]) for n, v in M.items() if n[0] in '234']; d.text((24, TOP + HP + 16), 'Growth at true sizes, same camera:', font=f(28), fill=(255, 255, 255))
for x, l in ks: t = f'stage {ord(l) - 96}'; w = d.textlength(t, font=f(28)); d.text((x - w / 2, TOP + HP + 70 + 14), t, font=f(28), fill=(255, 255, 255), stroke_width=3, stroke_fill=(30, 30, 30))
S.save(O, quality=92); print(S.size)

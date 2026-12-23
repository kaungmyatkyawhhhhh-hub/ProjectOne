# ladder25.py <prefix> <out.jpg> : all 25 growth stages in rows, at true sizes, from pictures <prefix>_0.._n (pic54.py, several letters per picture)
import sys, json; from PIL import Image, ImageDraw, ImageFont
P, O = sys.argv[1:3]; M = json.load(open(P + '.json')); f = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/' + ('seguisb.ttf' if b else 'segoeui.ttf'), s); n = 1 + max(int(k.split('_')[0]) for k in M); I = [Image.open(f'{P}_{i}.png').convert('RGB') for i in range(n)]
W = I[0].width; T = 90; S = Image.new('RGB', (W, T + sum(i.height for i in I)), (24, 24, 27)); d = ImageDraw.Draw(S); d.text((24, 18), 'OFFLINE RENDER, NOT THE GAME', font=f(38), fill=(255, 196, 80)); d.text((690, 29), 'Every growth stage at true size, same camera, same light. Tank + shorts, stock Roblox hands and feet.', font=f(24, False), fill=(200, 200, 205)); y = T
for i, im in enumerate(I):
    S.paste(im, (0, y))
    for k, v in M.items():
        a, l = k.split('_')
        if int(a) == i: t = str(ord(l) - 96); d.text((v[0][0] - d.textlength(t, font=f(34)) / 2, y + 12), t, font=f(34), fill=(255, 255, 255), stroke_width=3, stroke_fill=(30, 30, 30))
    y += im.height
S.save(O, quality=90); print(S.size)

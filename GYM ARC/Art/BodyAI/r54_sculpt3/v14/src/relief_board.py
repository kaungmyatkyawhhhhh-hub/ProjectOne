# relief_board.py <prefix without> <prefix with> <out.jpg> : stage 25 without and with the fine skin detail on arms and lower legs: whole body at the game camera, then the same picture enlarged
import sys; from PIL import Image, ImageDraw, ImageFont
A, B, O = sys.argv[1:4]; f = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/' + ('seguisb.ttf' if b else 'segoeui.ttf'), s); W = 740; H = 629
S = Image.new('RGB', (4 * W, 90 + 2 * (H + 46) + 20), (24, 24, 27)); d = ImageDraw.Draw(S); d.text((24, 16), 'OFFLINE RENDER, NOT THE GAME', font=f(38), fill=(255, 196, 80)); d.text((690, 27), 'Stage 25, same body, same light. Fine detail = veins and muscle fibres on arms and lower legs only. Nothing on chest, back, hips or thighs.', font=f(22, False), fill=(200, 200, 205))
bx = lambda i: (170, 205, 1290, 1157)
for r, (P, t) in enumerate(((A, 'WITHOUT fine detail'), (B, 'WITH fine detail'))):
    for i in (0, 1): im = Image.open(f'{P}_{i}.png').convert('RGB'); y = 90 + r * (H + 46); S.paste(im.resize((W, H), Image.LANCZOS), (2 * i * W, y)); S.paste(im.crop(bx(i)).resize((W, H), Image.LANCZOS), ((2 * i + 1) * W, y)); d.text((2 * i * W + 16, y + H + 6), t + (', front' if i == 0 else ', back'), font=f(26), fill=(255, 255, 255)); d.text(((2 * i + 1) * W + 16, y + H + 6), 'the same, enlarged', font=f(26, False), fill=(200, 200, 205))
S.save(O, quality=92); print(S.size)

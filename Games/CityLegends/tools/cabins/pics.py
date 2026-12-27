"""Puts pictures side by side.  python pics.py out.jpg cols width a.png b.png ... (label=path gives a caption)"""
import sys; from PIL import Image, ImageDraw, ImageFont
out, cols, W = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); I = []
for a in sys.argv[4:]:
    t, p = a.split('=', 1) if '=' in a else ('', a); i = Image.open(p).convert('RGB'); i = i.resize((W, round(i.height*W/i.width)), Image.LANCZOS)
    if t: ImageDraw.Draw(i).text((9, 5), t, fill=(255, 255, 255), font=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 19), stroke_width=2, stroke_fill=(0, 0, 0))
    I.append(i)
rows = [I[k:k+cols] for k in range(0, len(I), cols)]; H = [max(i.height for i in r) for r in rows]; S = Image.new('RGB', (cols*W, sum(H)), (30, 30, 32)); y = 0
for r, h in zip(rows, H): [S.paste(i, (k*W, y)) for k, i in enumerate(r)]; y += h
S.save(out, quality=90)

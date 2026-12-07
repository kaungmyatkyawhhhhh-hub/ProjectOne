import glob, os
from PIL import Image
fs = sorted(glob.glob("out/*.png"))
cell = 130
W = Image.new("RGB", (cell*8, cell*6), (20,22,30))
for i, f in enumerate(fs):
    im = Image.open(f).resize((120,120), Image.LANCZOS)
    for row, bg in ((0,(20,22,30)), (1,(235,235,240))):
        x, y = (i%8)*cell, ((i//8)*2+row)*cell
        tile = Image.new("RGB", (120,120), bg); tile.paste(im, (0,0), im)
        W.paste(tile, (x+5, y+5))
W.save("sheet_120.jpg", quality=90)

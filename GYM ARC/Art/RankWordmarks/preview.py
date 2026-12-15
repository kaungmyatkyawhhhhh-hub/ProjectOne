"""Preview every cut wordmark on dark and light backgrounds, full size and phone size (about 28 px tall)."""
import sys, os, glob
from PIL import Image
outdir = sys.argv[1] if len(sys.argv) > 1 else 'out'
files = sorted(glob.glob(os.path.join(outdir, '*.png')))
W = 1100
rows = []
for f in files:
    im = Image.open(f).convert('RGBA')
    big = im.resize((330, round(im.height * 330 / im.width)), Image.LANCZOS)
    small = im.resize((round(im.width * 28 / im.height), 28), Image.LANCZOS)
    rows.append((big, small))
H = sum(max(b.height, 40) + 20 for b, _ in rows) + 20
sheet = Image.new('RGB', (W, H), (14, 15, 18))
light = Image.new('RGB', (W // 2, H), (196, 192, 186))
sheet.paste(light, (W // 2, 0))
y = 20
for big, small in rows:
    for x0 in (20, W // 2 + 20):
        sheet.paste(big, (x0, y), big)
    sheet.paste(small, (20 + 510 - small.width if False else 20, y + big.height + 2), small) if False else None
    y += max(big.height, 40) + 20
# phone strip on the right of the dark half
y = 20
for big, small in rows:
    sheet.paste(small, (W // 2 - small.width - 10, y + 8), small)
    y += max(big.height, 40) + 20
sheet.save(os.path.join(outdir, '..', 'preview.png'))
print('ok', len(files))

"""on_card.py: car pictures cut to their edge and shown on the shop's dark card, next to each other: python on_card.py sheet.png a.png b.png ..."""
import sys
from PIL import Image
im = []
for f in sys.argv[2:]:
    a = Image.open(f).convert('RGBA'); b = a.split()[3].point(lambda v: 255 if v > 24 else 0).getbbox(); im.append(a.crop(b))
W, H = 760, 430
S = Image.new('RGB', (W * 2, H * ((len(im) + 1) // 2)), (44, 47, 53))
for i, a in enumerate(im):
    a.thumbnail((W - 40, H - 30), Image.LANCZOS); S.paste(a, ((i % 2) * W + (W - a.width) // 2, (i // 2) * H + (H - a.height) // 2), a)
S.save(sys.argv[1])

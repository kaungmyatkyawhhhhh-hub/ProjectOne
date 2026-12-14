# side-by-side: paintover front|ours front|paintover back|ours back, each cropped to its figure and scaled to one height
import sys, numpy as np
from PIL import Image
def crop(im):
    if im.mode == 'RGBA':
        bgm = Image.new('RGB', im.size, (255, 0, 255)); bgm.paste(im, mask=im.split()[3]); im = bgm
    a = np.asarray(im.convert('RGB')).astype(int)
    m = ~((a[:, :, 0] > 180) & (a[:, :, 1] < 90) & (a[:, :, 2] > 180))
    ys, xs = np.where(m); return im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
H = 700
P = Image.open('sheets/gymarc_giant_paintover_v1.png').convert('RGB')
tiles = [crop(P.crop((0, 0, 768, 1024))), crop(Image.open('sdf/_cmp_front.png').convert('RGBA')),
         crop(P.crop((768, 0, 1536, 1024))), crop(Image.open('sdf/_cmp_back.png').convert('RGBA'))]
tiles = [t.resize((int(t.width * H / t.height), H), Image.LANCZOS) for t in tiles]
out = Image.new('RGB', (sum(t.width for t in tiles) + 50, H + 20), (255, 0, 255)); x = 10
for t in tiles: out.paste(t, (x, 10)); x += t.width + 10
out.save(sys.argv[1] if len(sys.argv) > 1 else 'giant_v8_vs_paintover.png'); print(out.size)

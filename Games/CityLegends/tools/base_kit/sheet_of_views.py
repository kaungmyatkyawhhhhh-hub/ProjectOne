"""the pictures of all pieces on four sheets (BaseKit_front.png ...): python sheet_of_views.py"""
from PIL import Image, ImageDraw
import os, glob, shutil
D = os.path.dirname(os.path.abspath(__file__)); N = sorted(os.path.basename(f)[8:-10] for f in glob.glob(D + '/pics/*_front.png'))
for v in ('front', 'side', 'threequarter', 'back'):
    S = Image.new('RGB', (5 * 300, 3 * 300))
    for i, n in enumerate(N):
        S.paste(Image.open('%s/pics/BaseKit_%s_%s.png' % (D, n, v)).convert('RGB').resize((300, 300)), (i % 5 * 300, i // 5 * 300)); ImageDraw.Draw(S).text((i % 5 * 300 + 6, i // 5 * 300 + 6), n)
    S.save('%s/BaseKit_%s.png' % (D, v))
shutil.rmtree(D + '/pics')

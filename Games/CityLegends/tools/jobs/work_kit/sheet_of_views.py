"""python tools/jobs/work_kit/sheet_of_views.py: the kit's pieces side by side, one picture per view"""
import glob, os, sys
from PIL import Image, ImageDraw
D = os.path.dirname(os.path.abspath(__file__)); W = 230
for v in ('front', 'side', 'back', 'threequarter'):
    f = sorted(glob.glob(D + '/pics' + (sys.argv[1] if len(sys.argv) > 1 else '') + '/*_%s.png' % v)); s = Image.new('RGB', (6 * W, (len(f) + 5) // 6 * W), (90, 90, 90)); d = ImageDraw.Draw(s)
    for i, p in enumerate(f):
        s.paste(Image.open(p).convert('RGB').resize((W, W)), (i % 6 * W, i // 6 * W)); d.text((i % 6 * W + 4, i // 6 * W + 3), os.path.basename(p)[:-len(v) - 5], fill=(255, 255, 0))
    s.save(D + '/WorkKit%s_%s.png' % (sys.argv[1] if len(sys.argv) > 1 else '', v))

"""python sheet.py <gun>: <gun>_sheet.png = all views, the pieces apart, sizes in studs (our measured sheet, made from the model)."""
import sys, os, json
from PIL import Image, ImageDraw, ImageFont
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')); n = sys.argv[1]; O = os.path.join(R, 'build', 'guns28', n); P = json.load(open(os.path.join(O, 'points.json'))); f = ImageFont.load_default(size=20); S = Image.new('RGB', (1800, 1690), (28, 28, 30)); d = ImageDraw.Draw(S)
for k, (x, y, w) in dict(side=(0, 0, 900), left=(900, 0, 900), top=(0, 520, 900), apart_side=(900, 520, 900), front=(0, 1040, 600), back=(600, 1040, 600), threequarter=(1200, 1040, 600)).items():
    i = Image.open(os.path.join(O, '%s_%s.png' % (n, k))).convert('RGB'); i = i.resize((w, int(i.height * w / i.width)), Image.LANCZOS); S.paste(i, (x, y)); d.text((x + 10, y + 8), k.replace('_side', ''), (20, 20, 22), f)
y = 1475
for k, v in P['parts'].items(): d.text((12, y), '%s: %d triangles, %s studs%s' % (k, v['tris'], ' x '.join('%.2f' % s for s in v['size']), ', ' + v['move'] if 'move' in v else ''), (235, 235, 235), f); y += 27
d.text((12, y), 'points: ' + ', '.join('%s %s' % kv for kv in P['points'].items()), (190, 190, 190), f); S.save(os.path.join(O, n + '_sheet.png'))

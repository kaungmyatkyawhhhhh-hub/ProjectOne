"""One page per car: which shared surface lies where, beside the four views (the shapes are the car's own, unchanged).  python surface_sheet.py <id>"""
import sys, os, json; H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [H]
import numpy as np, resurface as rs; from PIL import Image, ImageDraw, ImageFont
cid = sys.argv[1]; J = json.load(open(rs.OUT+cid+'.json')); F = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 17); S = Image.new('RGB', (1500, 1250 if len([p for p in J['parts'] if p['kind'] not in ('Detail', 'Ambient') and not p['file'].startswith('Wheel')]) > 8 else 1010), (236, 236, 234)); d = ImageDraw.Draw(S)
for i, k in enumerate(('front', 'back', 'side', 'threequarter')): S.paste(Image.open(rs.OUT+cid+'_cabin_%s.png' % k).convert('RGB').resize((540, 360)), (10+(i % 2)*550, 10+(i//2)*370))
P = [p for p in J['parts'] if p['kind'] not in ('Detail', 'Ambient') and not p['file'].startswith('Wheel')]
for i, p in enumerate(P):
    f = rs.KINDS[p['kind']][1]; c = np.asarray(Image.open(f+'_c.png').convert('RGB').resize((512, 512)), float)[:256, :256]*np.array(p['color'])/255; n = np.asarray(Image.open(f+'_n.png').convert('RGB').resize((512, 512)), float)[:256, :256]/127.5-1; l = np.clip(.55+.6*(n@np.array([-.5, .5, .7])), 0, 1.25)[..., None]; x, y = 10+(i % 8)*185, 760+(i//8)*240
    S.paste(Image.fromarray(np.clip(c*l, 0, 255).astype('uint8')).resize((175, 175)), (x, y)); d.text((x, y+180), '%s\n%s' % (p['file'], tuple(p['color'])), fill=(20, 20, 20), font=F)
d.text((1115, 20), cid+': surfaces only,\nno shape changed.\n\nPicture part (wood, keys,\nvents, stitching): own 1024\npicture with shine and metal.\nLight line: 6 mm, at night.', fill=(20, 20, 20), font=F); S.save(rs.OUT+cid+'_cabin_sheet.png')

"""The pictures that belong next to a cabin's glb (model_gate.py asks for them): front, back, side, three-quarter, and a sheet with every part in its own colour.  python sheetpics.py <car id>"""
import sys, os, json, colorsys, numpy as np
from PIL import Image, ImageDraw, ImageFont
import peek
from numba import set_num_threads
def run(cid):
    D = os.path.abspath(peek.HERE+'/../../build/cabins27/'+cid)+'/'; O = os.path.abspath(peek.HERE+'/../../imports/sync/cabins27')+'/'+cid+'_cabin_'; J = json.load(open(O[:-7]+'.json')); set_num_threads(max(2, min(6, os.cpu_count()//3))); s = peek.Scene(D+'scene.npz'); hide = ['Body_', 'Cover', 'JambCover', 'Paint', 'Trim_']; V = dict(front=[0, .9, -3.6], back=[0, 1.1, 3.9], side=[3.8, .7, .1], threequarter=[2.3, 1.7, -2.7]); os.environ.setdefault('SKY', '1.3')
    for n, e in V.items(): s.view(dict(eye=e, at=[0, .02, .1], fov=33, hide=hide), 1100, 700).save(O+n+'.png'); print(n, flush=True)
    names = [n for n in s.names if not any(h in n for h in hide)]; col = {n: colorsys.hsv_to_rgb(i*.618 % 1, .55, .85) for i, n in enumerate(names)}
    for i, n in enumerate(s.names):
        if n in col: s.C[s.I == i] = s.C[s.I == i].max(-1, keepdims=True)*.0+np.array(col[n]); s.kinds[i] = 'flat|r=.7'
    W = Image.new('RGB', (1500, 1080), (238, 238, 235)); d = ImageDraw.Draw(W); f = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 17); g = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 22)
    for k, (t, e, at) in enumerate((('from above, roof lining left out', [0, 5, .1], [0, 0, .101]), ('from the right', [6, .1, .1], [0, .1, .1]), ('from the front', [0, .1, -6], [0, .1, .1]), ('from behind the front seats', [0, .5, .35], [0, 0, -.8]))):
        q = dict(eye=e, at=at, fov=(26 if k == 0 else 21 if k < 3 else 70), hide=hide); 
        if k == 0: q['hide'] = hide; ey = [0, .56, .1]; q = dict(eye=[0, .575, .101], at=[0, 0, .1], fov=140, hide=hide) if False else q
        W.paste(s.view(q, 740, 470), (k % 2*750+5, k//2*480+30)); d.text((k % 2*750+12, k//2*480+6), t, (20, 20, 20), font=f)
    x, y = 12, 1000
    d.text((x, 978), cid+' cabin: which part goes where. %d parts, %d triangles' % (len(names), sum(p['triangles'] for p in J['parts'] if p['kind'] != 'Cover')), (0, 0, 0), font=g); y = 1010
    for n in names:
        w = d.textlength(n, font=f)+34
        if x+w > 1490: x, y = 12, y+22
        d.rectangle([x, y+3, x+14, y+17], fill=tuple(int(c*255) for c in col[n])); d.text((x+19, y), n, (20, 20, 20), font=f); x += w
    W.save(O+'sheet.png'); print('sheet')
if __name__ == '__main__': run(sys.argv[1])

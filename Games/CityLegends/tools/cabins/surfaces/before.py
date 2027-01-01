"""The car's inside as it stands in the game today, as a scene for tools/cabins/look.py.   python before.py <id> <out folder>"""
import sys, os, json
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [R+'tools/cars', R+'tools/cabins', R+'tools']
import numpy as np, carfix, carfix_geo as geo

def parts(cid):
    """[dict(name, p (studs), n, uv, col, r, m, pic, glass)] after the CarFix rows"""
    c = geo.load(cid, say=lambda *a: None); out = []
    for q, ix, s, mv in carfix.scene(cid, c, True):
        if not len(ix): continue
        out.append(dict(name=q['name'], folder=q['folder'], p=c['P'][ix].astype(float)+(mv or 0), n=c['N'][ix].astype(float), uv=c['U'][ix].astype(float), col=[min(255, x) for x in s['col']], r=s['r'], m=s['m'], pic=s.get('pic'), cloth=s.get('cloth'), glass=bool(s.get('glass')) or q['name'].startswith('SeeThrough'), ix=ix-q['first']))
    return out

def png(path, out):
    from PIL import Image
    d = out+'/tex/'; os.makedirs(d, exist_ok=True); f = d+os.path.basename(path).replace('.img', '')+'.png'
    if not os.path.exists(f): Image.open(path).convert('RGBA').save(f)
    return os.path.abspath(f).replace('\\', '/')

def write(L, f):
    """L: dicts with p in studs, n, uv, col 0-255 or (n,3,3), kind"""
    Z = {'names': np.array([l['key'] for l in L])}
    for l in L:
        k = l['key']; n = len(l['p']); c = np.broadcast_to(np.asarray(l['col'], float)/255, (n, 3, 3)) if np.ndim(l['col']) == 1 else l['col']
        Z.update({k+'/p': (l['p']/3).astype('f4'), k+'/n': l['n'].astype('f4'), k+'/uv': l['uv'].astype('f4'), k+'/c': c.astype('f4'), k+'/kind': np.array(l['kind'])})
    np.savez(f, **Z)

def glasskind(l): return 'flat|r=.02|m=0|two|alpha=%s' % (.35 if 'Lens' in l['name'] else .12)

if __name__ == '__main__':
    cid, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True); L = parts(cid)
    for i, l in enumerate(L):
        l['key'] = '%02d_%s' % (i, l['name']); l['kind'] = glasskind(l) if l['glass'] else ('tex|c=%s' % png(l['pic'], out) if l['pic'] else 'flat')+'|r=%.2f|m=%.2f|two' % (l['r'], l['m'])
    write(L, out+'/before.npz'); print(len(L), sum(len(l['p']) for l in L))

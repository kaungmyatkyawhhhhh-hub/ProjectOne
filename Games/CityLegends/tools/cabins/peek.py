"""Quick pictures of a cabin without Blender (own ray tracer, about 10 s a view, needs no lock).  python peek.py <car id> <view,view> [w h]
Same scene.npz and views.json as look.py. Light like the game: sky from above, one hard sun with shadows, faces seen from behind are not drawn. ENV: SUN, SKY, EXP, AZ, EL, CLAY, GLASS=0."""
import numpy as np, sys, os, json, math
from PIL import Image
from numba import njit, prange, set_num_threads
from geo import Tree, unit
HERE = os.path.dirname(os.path.abspath(__file__)); E = lambda k, d: float(os.environ.get(k, d)); lin = lambda c: np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4); srgb = lambda c: np.where(c <= .0031308, c*12.92, 1.055*np.maximum(c, 1e-9)**(1/2.4)-.055)
@njit(cache=True, fastmath=True)
def _first(o, d, far, B, K, S, two, cull):
    st = np.empty(64, np.int64); sp = 1; st[0] = 0; best = far; hit = -1; bu = bv = 0.; iv = np.empty(3)
    for a in range(3): iv[a] = 1/d[a] if abs(d[a]) > 1e-12 else 1e12
    while sp:
        sp -= 1; k = st[sp]; t0 = 0.; t1 = best
        for a in range(3):
            u = (B[k, a]-o[a])*iv[a]; v = (B[k, a+3]-o[a])*iv[a]
            if u > v: u, v = v, u
            t0 = max(t0, u); t1 = min(t1, v)
        if t0 > t1: continue
        if K[k, 2] >= 0: st[sp] = K[k, 2]; st[sp+1] = K[k, 3]; sp += 2; continue
        for q in range(K[k, 0], K[k, 1]):
            ax, ay, az = S[q, 0]; e1x = S[q, 1, 0]-ax; e1y = S[q, 1, 1]-ay; e1z = S[q, 1, 2]-az; e2x = S[q, 2, 0]-ax; e2y = S[q, 2, 1]-ay; e2z = S[q, 2, 2]-az
            hx = d[1]*e2z-d[2]*e2y; hy = d[2]*e2x-d[0]*e2z; hz = d[0]*e2y-d[1]*e2x; det = e1x*hx+e1y*hy+e1z*hz
            if abs(det) < 1e-16 or (cull and det < 0 and not two[q]): continue
            f = 1/det; sx = o[0]-ax; sy = o[1]-ay; sz = o[2]-az; u = f*(sx*hx+sy*hy+sz*hz)
            if u < -1e-7 or u > 1+1e-7: continue
            qx = sy*e1z-sz*e1y; qy = sz*e1x-sx*e1z; qz = sx*e1y-sy*e1x; v = f*(d[0]*qx+d[1]*qy+d[2]*qz)
            if v < -1e-7 or u+v > 1+1e-7: continue
            t = f*(e2x*qx+e2y*qy+e2z*qz)
            if 1e-5 < t < best: best = t; hit = q; bu = u; bv = v
    return best, hit, bu, bv
@njit(parallel=True, cache=True, fastmath=True)
def _cast(O, D, far, B, K, S, two, cull):
    n = len(D); T = np.empty(n); H = np.empty(n, np.int64); U = np.empty((n, 2))
    for i in prange(n): T[i], H[i], U[i, 0], U[i, 1] = _first(O[i], D[i], far, B, K, S, two, cull)
    return T, H, U
def tex(path, cache={}):
    if path not in cache: cache[path] = np.asarray(Image.open(path).convert('RGB')).astype(np.float32)/255
    return cache[path]
def sample(I, uv, step):
    """Bilinear, from a picture shrunk to what one screen dot covers (step = uv per dot)."""
    out = np.zeros((len(uv), 3)); h = I.shape[0]; lev = np.clip(np.floor(np.log2(np.maximum(step*h, 1e-9))+.4), 0, 6).astype(int); J = I
    for l in range(7):
        m = lev == l
        if m.any():
            H, W = J.shape[:2]; x = (uv[m, 0] % 1)*W-.5; y = ((1-uv[m, 1]) % 1)*H-.5; x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int); fx, fy = (x-x0)[:, None], (y-y0)[:, None]; g = lambda a, b: J[b % H, a % W]; out[m] = (g(x0, y0)*(1-fx)+g(x0+1, y0)*fx)*(1-fy)+(g(x0, y0+1)*(1-fx)+g(x0+1, y0+1)*fx)*fy
        if min(J.shape[:2]) < 2: break
        J = J[:J.shape[0]//2*2, :J.shape[1]//2*2]; J = (J[::2, ::2]+J[1::2, ::2]+J[::2, 1::2]+J[1::2, 1::2])/4
    return out
class Scene:
    def __init__(s, path):
        Z = np.load(path, allow_pickle=True); s.names = [str(n) for n in Z['names']]; P, N, U, C, I = [], [], [], [], []; s.kinds = []
        for i, n in enumerate(s.names): k = len(Z[n+'/p']); P.append(Z[n+'/p'].astype(float)); N.append(Z[n+'/n'].astype(float)); U.append(Z[n+'/uv'].astype(float)); C.append(Z[n+'/c'].astype(float)); I.append(np.full(k, i)); s.kinds.append(str(Z[n+'/kind']))
        s.P, s.N, s.U, s.C, s.I = map(np.concatenate, (P, N, U, C, I)); e = np.linalg.norm(np.cross(s.P[:, 1]-s.P[:, 0], s.P[:, 2]-s.P[:, 0]), axis=1); a = s.U[:, 1]-s.U[:, 0]; b = s.U[:, 2]-s.U[:, 0]; s.den = np.sqrt(np.abs(a[:, 0]*b[:, 1]-a[:, 1]*b[:, 0])/np.maximum(e, 1e-12)); s.trees = {}
    def tree(s, hide, only=()):
        if (hide, only) not in s.trees: m = np.array([not any(h in n for h in hide) and (not only or any(h in n for h in only)) for n in s.names])[s.I]; ix = np.where(m)[0]; t = Tree(s.P[ix]); s.trees[(hide, only)] = (t, ix[t.i], np.array(['two' in k for k in s.kinds])[s.I[ix[t.i]]])
        return s.trees[(hide, only)]
    def view(s, q, W, H, ss=2):
        t, ix, two = s.tree(tuple(q.get('hide', [])), tuple(q.get('only', []))); ey = np.array(q['eye'], float); at = q.get('at'); dn, yw = map(math.radians, (q.get('down', 0), q.get('yaw', 0))); at = np.array(at, float) if at is not None else ey+[math.sin(yw)*math.cos(dn), -math.sin(dn), -math.cos(yw)*math.cos(dn)]
        z = unit(at-ey); x = unit(np.cross(z, [0, 1, 0])); y = np.cross(x, z); w, h = W*ss, H*ss; tn = math.tan(math.radians(q.get('fov', 60))/2); X, Y = np.meshgrid((np.arange(w)+.5)/w*2-1, 1-(np.arange(h)+.5)/h*2); D = unit((X.ravel()*tn*w/h)[:, None]*x+(Y.ravel()*tn)[:, None]*y+z); O = np.broadcast_to(ey, D.shape).copy(); T, Hq, uv = _cast(O, D, 99., t.B, t.K, t.S, two, True)
        sky = lambda d: np.where(d[:, 1:2] > 0, (1-np.clip(d[:, 1:2], 0, 1)**.6)*[.80, .84, .88]+np.clip(d[:, 1:2], 0, 1)**.6*[.30, .47, .78], np.array([.17, .17, .16])*(1+0*d[:, :1])); out = sky(D)
        g = Hq >= 0; k = ix[Hq[g]]; b = np.concatenate([1-uv[g].sum(1, keepdims=True), uv[g]], 1); n = unit(np.einsum('ij,ijk->ik', b, s.N[k])); c = np.einsum('ij,ijk->ik', b, s.C[k]); u = np.einsum('ij,ijk->ik', b, s.U[k]); d = D[g]; p = ey+d*T[g][:, None]; fc = -np.sign((n*d).sum(1, keepdims=True)); n = np.where((np.array(two)[Hq[g]])[:, None], n*fc, n); foot = T[g]*tn*2/h/np.maximum(-(n*d).sum(1), .15)
        col = lin(c); R = np.full(len(k), .6); M = np.zeros(len(k)); Em = np.zeros((len(k), 3)); mi = s.I[k]
        for i in np.unique(mi):
            f = s.kinds[i].split('|'); o = dict((a.split('=') if '=' in a else (a, '1')) for a in f[1:]); m = mi == i; st = s.den[k[m]]*foot[m]
            if os.environ.get('CLAY'): col[m] = .35; continue
            if 'c' in o: tc = lin(sample(tex(o['c']), u[m], st)); col[m] *= tc; Em[m] = col[m]*float(o.get('e', 0))*2
            if 'n' in o:
                nm = sample(tex(o['n']), u[m], st)*2-1; tri = k[m]; e1, e2 = s.P[tri, 1]-s.P[tri, 0], s.P[tri, 2]-s.P[tri, 0]; a1, a2 = s.U[tri, 1]-s.U[tri, 0], s.U[tri, 2]-s.U[tri, 0]; dt = a1[:, 0]*a2[:, 1]-a1[:, 1]*a2[:, 0]; dt = np.where(np.abs(dt) < 1e-12, 1e-12, dt); tg = unit((e1*a2[:, 1:2]-e2*a1[:, 1:2])/dt[:, None]); bt = unit((e2*a1[:, :1]-e1*a2[:, :1])/dt[:, None]); n[m] = unit(tg*nm[:, :1]+bt*nm[:, 1:2]+n[m]*np.maximum(nm[:, 2:], .2))
            r = o.get('r', '.6'); R[m] = float(r) if r.replace('.', '').isdigit() else sample(tex(r), u[m], st)[:, 0]
            M[m] = sample(tex(o['mm']), u[m], st)[:, 0] if 'mm' in o else float(o.get('m', 0))
        az, el = math.radians(E('AZ', 150)), math.radians(E('EL', 50)); L = np.array([math.sin(az)*math.cos(el), math.sin(el), -math.cos(az)*math.cos(el)]); ndl = np.clip((n*L).sum(1), 0, 1); sh = np.zeros(len(k)); lit = ndl > 0
        if lit.any(): fn = unit(np.cross(s.P[k, 1]-s.P[k, 0], s.P[k, 2]-s.P[k, 0])); q0 = (p+fn*np.sign(-(fn*d).sum(1, keepdims=True))*.0015)[lit]; ts, hs, _ = _cast(q0, np.broadcast_to(L, q0.shape).copy(), 99., t.B, t.K, t.S, two, False); sh[lit] = hs < 0
        hem = lambda v, r: (lambda y: np.array([.17, .17, .16])*(1-y)+np.array([.62, .68, .80])*y)(np.clip(.5+.5*v[:, 1:2]/np.clip(r[:, None]*.9+.1, .1, 1), 0, 1)); one = np.ones(len(k)); amb = hem(n, one)*E('SKY', 1); v = -d; rf = 2*(n*v).sum(1, keepdims=True)*n-v; F0 = .04*(1-M[:, None])+col*M[:, None]; nv = np.clip((n*v).sum(1), .02, 1); F = F0+np.maximum(1-R[:, None], F0)*0+(np.maximum(1-R[:, None], F0)-F0)*((1-nv)**5)[:, None]
        hh = unit(v+L); ndh = np.clip((n*hh).sum(1), 0, 1); a2 = np.maximum(R, .06)**4; spec = a2/(np.pi*(ndh**2*(a2-1)+1)**2)*.25/np.maximum(nv*.5+ndl*.5, .1); sun = np.array([1, .95, .88])*E('SUN', 3)/np.pi*np.pi*(sh*ndl)[:, None]/3.1416; shade = np.clip(c.max(1)*0+1, 0, 1)[:, None]
        out[g] = col*(1-M[:, None])*(amb+sun*1.)+F*hem(rf, R)*E('SKY', 1)*shade*.9+(F0*np.clip(spec, 0, 30)[:, None])*sun*1.+Em; img = srgb(np.clip(out*2**E('EXP', 0), 0, 1)).reshape(h, w, 3).reshape(H, ss, W, ss, 3).mean((1, 3)); return Image.fromarray((np.clip(img, 0, 1)*255+.5).astype(np.uint8))
def run(cid, views, W=1280, H=760, pre='new', side=1):
    set_num_threads(max(2, min(6, os.cpu_count()//3))); D = os.path.abspath(HERE+'/../../build/cabins27/'+cid)+'/'; s = Scene(D+'scene.npz'); V = json.load(open(D+'views.json')); V.update(json.loads(os.environ.get('XVIEWS', '{}')))
    for v in views: s.view(V[v], W, H).save(D+pre+'_'+v+'.png'); print('peek', v, flush=True)
if __name__ == '__main__': a = sys.argv[1:]; run(a[0], a[1].split(','), *(map(int, a[2:4]) if len(a) > 3 else ()))

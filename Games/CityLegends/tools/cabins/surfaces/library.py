"""Six improved cabin surfaces shared by all cars (512 px, seamless, drawn by code, seeded).   python library.py [name ...]
Out: imports/sync/cabins33/lux_<name>_{c,n,r,m}.png. The colour pictures are near white: the part's own colour is multiplied with them.
Why new ones beside imports/sync/cabin: there the bumps are almost flat (std 1-3 of 255), the carpet blotchy, the carbon like bricks;
leather with holes, roof lining and satin metal were missing. Piano black stays CL_CabinPiano. cm = real size of one picture."""
import os, sys
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [R+'tools/lambo']
import numpy as np, cabin_tex as T
from PIL import Image
OUT = T.OUT = R+'imports/sync/cabins33'; N = 512; half, blur, noise, cells, warp, unit, normal = T.half, T.blur, T.noise, T.cells, T.warp, T.unit, T.normal
SETS = dict(nappa=20, holes=12, lining=20, pile=16, satin=20, twill=12.8, pore=24, oak=24)   # cm per tile
h3 = lambda n: np.dstack([half(n[..., i]) for i in range(3)])
def save(name, col, nor, rough, metal=None, mean=240, tint=(1, 1, 1)):
    T.put('lux_'+name, col, nor, rough, metal, tint, mean)
    for k in 'nrm':                                                                              # a map that is the same everywhere needs no 512 pixels
        f = '%s/lux_%s_%s.png' % (OUT, name, k)
        if os.path.exists(f) and np.asarray(Image.open(f), float).std((0, 1)).max() < .8: Image.open(f).resize((64, 64)).save(f)

def skin(rng, n, mm):
    """fine calf leather: flat-topped pebbles of 1 mm, hair-thin valleys, a few longer creases"""
    px = n/mm; e, i, m = cells(rng, 1.25*px, n, .5, 1); e = np.clip(warp(e, rng, 1.6, 5)/.34, 0, 1)**.6
    f = np.clip(warp(cells(rng, 3.4*px, n, .5)[0], rng, 5, 16)/.16, 0, 1)**.5
    return blur(e*rng.uniform(.8, 1, m)[i]*.75+f*.35, .9)
def nappa():
    g = np.random.default_rng(3301); n = 2*N; h = skin(g, n, 200)
    save('nappa', 200+half(h)*17, h3(normal(h, 1.5)), .66-.07*half(h)+.008*half(T.soft(T.band(g, 24, 60, n), 1.2)), mean=241)
def holes():
    """the seat middle: the same skin with 1.1 mm holes every 5 mm, rows shifted by half"""
    g = np.random.default_rng(3302); n = 2*N; px = n/120; h = skin(g, n, 120); c, r = 24, 28; yy, xx = np.mgrid[0:n, 0:n]+.5; v = yy/n*r; row = np.floor(v)
    u = xx/n*c+.5*(row % 2); dx = (u-np.floor(u)-.5)*n/c; dy = (v-row-.5)*n/r; d = np.hypot(dx, dy)/px; hole = np.clip((d-.48)/.22, 0, 1); rim = np.clip((d-.5)/.9, 0, 1)
    save('holes', (200+half(h)*17)*(.38+.62*half(hole)), h3(normal(h*hole+blur(rim, 1.5)*1.6, 1.25)), np.where(half(hole) < .5, .95, .66-.06*half(h)), mean=234)
def lining():
    """roof lining: short matt fibres, no clouds"""
    g = np.random.default_rng(3303); n = 2*N; a = sum(noise(g, 7, .8, d, n) for d in (12, 52, 88, 128, 167)); a = unit(a); b = noise(g, 1.5, n=n)
    save('lining', 236+half(a)*3+half(b)*2.5, h3(normal(a*.32+b*.2, .42)), np.full((N, N), .96), mean=238)
def pile():
    """deep cut pile: thousands of small tufts leaning every way, even over the whole picture"""
    g = np.random.default_rng(3304); n = 2*N; e, i, m = cells(g, 2.1*n/160, n, .5); t = g.uniform(.55, 1, m)[i]; h = np.clip(warp(e, g, 3, 5)/.7, 0, 1)**.55*t
    f = noise(g, 1.1, n=n); h = blur(h+.16*f, .7); lean = g.uniform(-1, 1, (2, m)); nn = normal(h, 2.6); nn[..., 0] += lean[0][i]*.16; nn[..., 1] += lean[1][i]*.16
    save('pile', 150+half(h)*85+half(f)*5, h3(nn), np.full((N, N), 1.), mean=222)
def satin():
    """satin aluminium: very fine brush, seen only in the light spot"""
    g = np.random.default_rng(3305); b = noise(g, 70, .5); c = noise(g, .6)
    save('satin', 240+1.6*b+1.2*c, normal(b*.055+c*.012, 1.), .30+.022*b+.01*c, 1., mean=240)
def twill():
    """2x2 carbon under thick clear lacquer: 2 mm threads, flat on top; the weave is only tone"""
    g = np.random.default_rng(3306); k = 4; n = N*k; t = 8*k; yy, xx = np.mgrid[0:n, 0:n]+.5; i, j = (xx//t).astype(int), (yy//t).astype(int); up = (i+j) % 4 < 2
    fx, fy = xx/t-i-.5, yy/t-j-.5; first = np.where(up, (i+j) % 4 == 0, (i+j) % 4 == 2); al = np.where(first, -.5, .5)+np.where(up, fy, fx); ac = np.where(up, fx, fy)
    fib = np.where(up, noise(g, 40, 1.2, 90, n), noise(g, 40, 1.2, 0, n)); a = np.where(up, 1., .56)*(1+.12*al)*(1-.16*np.abs(ac*2)**4)*(1-.10*np.abs(al)**6)*(1+.03*fib)
    a = a.reshape(N, k, N, k).mean((1, 3)); nor = np.zeros((N, N, 3)); nor[..., 2] = 1; save('twill', a*240, nor, .13+.004*noise(g, 20), mean=176, tint=(.985, .99, 1))
def pore():
    """open-pore wood, grain running up the picture, satin. Near white: colour it with the part. Only for parts with their own uv"""
    g = np.random.default_rng(3307); n = 2*N; yy, xx = np.mgrid[0:n, 0:n]/n; w = .012*noise(g, 90, 60, n=n)
    ring = np.sin(2*np.pi*((xx+w)*26+.8*noise(g, 120, 14, 90, n))); fine = noise(g, 90, 1., 90, n); p = np.clip((noise(g, 13, .9, 90, n)-1.15)/.5, 0, 1)
    c = 205+ring*13+fine*9-p*70; save('pore', half(c), h3(normal(-blur(p, .6)*.9, 1.4)), half(np.where(p > .4, .75, .45+.01*fine)), mean=205, tint=(1, .985, .965))

def oak():
    """the same open-pore wood lying down: grain along a dash or a door (a shared material is laid on from three sides and can't be turned in the game)"""
    for k in 'cr': Image.open('%s/lux_pore_%s.png' % (OUT, k)).rotate(90, expand=True).save('%s/lux_oak_%s.png' % (OUT, k))
    a = np.rot90(np.asarray(Image.open('%s/lux_pore_n.png' % OUT).convert('RGB'))).copy(); x, y = a[..., 0].copy(), a[..., 1].copy(); a[..., 0], a[..., 1] = 255-y, x; Image.fromarray(a).save('%s/lux_oak_n.png' % OUT)

def sheet():
    L = []
    for s in SETS:
        r = [Image.open('%s/lux_%s_%s.png' % (OUT, s, k)).convert('RGB').resize((340, 340)) for k in 'cnr']; L.append(np.hstack([np.asarray(x) for x in r]))
    while len(L) % 2: L.append(np.zeros_like(L[0]))
    return Image.fromarray(np.vstack([np.hstack(L[i:i+2]) for i in range(0, len(L), 2)]))
def memory():
    """MB in a phone's memory, block-compressed (1 byte a pixel) with its small copies"""
    t = 0
    for s in SETS:
        b = sum(np.prod(Image.open('%s/lux_%s_%s.png' % (OUT, s, k)).size)*4/3 for k in 'cnrm' if os.path.exists('%s/lux_%s_%s.png' % (OUT, s, k)))/1e6; t += b; print('  %-7s %.2f MB' % (s, b))
    print('  all     %.2f MB, once for every car together' % t)
if __name__ == '__main__':
    for s in sys.argv[1:] or SETS:
        globals()[s](); q = np.asarray(Image.open('%s/lux_%s_n.png' % (OUT, s)), float); c = np.asarray(Image.open('%s/lux_%s_c.png' % (OUT, s)), float); seam = lambda a: 1 if a.std() < 1 else np.abs(a[0]-a[-1]).mean()/max(1e-6, np.abs(a[1:]-a[:-1]).mean())
        print('%-7s bump std %.1f  colour std %.1f mean %.0f  seam/inside %.2f %.2f' % (s, q[..., :2].std(), c.std(), c.mean(), seam(c), seam(c.transpose(1, 0, 2))))
    memory(); sheet().save(R+'build/swarm33/cabins/out/lib.jpg', quality=92)

"""The X167 Royale's leather, drawn in millimetres: pillows with double seams, holes, piping, thread; and the black panel with its fine bright lines."""
import os, sys
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; import numpy as np; from PIL import Image; from scipy import ndimage
SYNC = R+'imports/sync/cabins33/'; CREAM = np.array((226, 218, 204.)); G = ndimage.gaussian_filter
def grain(X, Y):
    a = np.asarray(Image.open(SYNC+'lux_nappa_c.png').convert('L').resize((512, 512))).astype(float); a = a/a.mean(); i, j = (Y/200*512).astype(int) % 512, (X/200*512).astype(int) % 512; n = np.asarray(Image.open(SYNC+'lux_nappa_n.png').convert('RGB').resize((512, 512))).astype(float)/127.5-1; return 1+(a[i, j]-1)*1.5, n[i, j]
def holes(X, Y, pitch=5.): gx, gy = X/pitch, Y/(pitch*.88); r = np.hypot((gx+.5*(np.floor(gy) % 2)) % 1-.5, (gy % 1-.5)*.88)*pitch; return np.clip((1.05-r)/.5, 0, 1)
def quilt(X, Y, dx, dy, side):
    """tall diamonds whose lines swing a little, each a pillow, two rows of thread in every seam; side = mm to the edge of the quilted field"""
    Y2 = Y+1.8*np.sin(4*np.pi*Y/dy); a, b = X/dx+Y2/dy, X/dx-Y2/dy; k = dx*dy/np.hypot(dx, dy); ea, eb = abs(a-np.round(a))*k, abs(b-np.round(b))*k; e = np.minimum(ea, eb); puff = np.sqrt(abs(np.sin(np.pi*a)*np.sin(np.pi*b))); edge = np.clip(side/10, 0, 1)**.6
    z = 7.5*(puff**.62)*edge; seam = np.exp(-(e/2.2)**2); z = z-1.0*seam; row = (abs(e-2.5) < .62) & ((Y % 4.6) < 3.2) & (side > 3); h = holes(X, Y)*(e > 7)*(side > 7); shade = .56+.44*np.clip(puff*1.25, 0, 1)**.7*edge; return z, shade*(1-.10*seam), row, h
def finish(z, mm, S, fine, k=1.15):
    gy, gx = np.gradient(z*mm*k); n = np.dstack([-gx, gy, np.ones_like(z)]); n[..., :2] += fine[..., :2]*.35; n /= np.linalg.norm(n, axis=2, keepdims=True); return n
half = lambda q, S: q.reshape(q.shape[0]//S, S, q.shape[1]//S, S, -1).mean((1, 3))
def leather(z, shade, hole, red, X, Y, rough, mm, S):
    g, fine = grain(X, Y); big = G(np.random.default_rng(7).standard_normal(z.shape), 26*S); big /= big.std(); c = red*(g*shade*(1-.78*hole)*(1+.018*big))[..., None]; return c, finish(G(z, .9*S)-hole*.45, mm, S, fine), np.clip(rough+.025*big+.22*hole+.10*(1-np.clip(shade, 0, 1)), 0, 1)
def put(C, N, r, x0, y0, c, n, ro, S): h, w = c.shape[0]//S, c.shape[1]//S; q = np.s_[y0:y0+h, x0:x0+w]; C[q] = half(c, S); N[q] = half(n, S)*127.5+127.5; r[q] = half(ro, S)[..., 0]
def dash(d, along, w=.75): return (abs(d) < w) & ((along % 7.) < 4.9)
def stitch(c, z, m, col=CREAM): c[m] = col*.97; z[m] += .7
def cushion(red, w, h, mm):
    """the seat cushion's middle, full width"""
    S = 2; y, x = np.mgrid[0:h*S, 0:w*S]+.5; mm *= S; X, Y = (x-w*S/2)/mm, (h*S-y)/mm; side = w*S/2/mm-abs(X); z, s, row, ho = quilt(X, Y, 84, 185, side); c, n, r = leather(z, s, ho, red, X, Y, .47, mm, S); c[row] = red*1.35; return c, n, r, S
def back(red, box):
    """half a seat back: middle out to the piping line, then the bolster, then the side"""
    S = 2; w, h = box[2]-box[0], 1024; y, x = np.mgrid[0:h*S, 0:w*S]+.5; u = x/S; Y = (h-y/S)/1.25; X = np.interp(u, [0, 186, 406, 512], [0, 134, 318, 420]); mm = 1.3*S; side = 134-X; z, s, row, ho = quilt(X, Y, 77, 185, np.clip(side, 0, None)); B = X-134
    bol = B > 0; z = np.where(bol, 0, z); s = np.where(bol, 1-.34*np.exp(-np.clip(B, 0, None)/5), s-.20*np.exp(-np.clip(side, 0, None)/4)); ho = np.where(bol, holes(B, Y)*(B > 10)*(B < 44), ho); row &= ~bol
    pipe = B-52; on = abs(pipe) < 2.6; z = z+np.where(on, 2.3*np.sqrt(np.clip(1-(pipe/2.6)**2, 0, 1)), 0)-1.0*np.exp(-((abs(pipe)-3.3)/.9)**2)-1.4*np.exp(-((B-138)/1.6)**2)-1.6*np.exp(-(B/1.8)**2); s = s*(1-.35*np.exp(-((abs(pipe)-3.4)/1.0)**2))*(1-.40*np.exp(-((B-138)/1.3)**2)); ro = np.where(B > 56, .36, .47)
    c, n, r = leather(z, s, ho, red, X, Y, ro, mm, S); c[row] = red*1.35; c[on] = CREAM*(.74+.26*np.sqrt(np.clip(1-(pipe[on]/2.6)**2, 0, 1)))[:, None]; r[on] = .42
    for d in (B-60, B-131, B-145): m = dash(d, Y); c[m] = CREAM*.96; r[m] = .6
    return c, n, r, S
def head(red, box):
    S = 2; w, h = box[2]-box[0], box[3]-box[1]; y, x = np.mgrid[0:h*S, 0:w*S]+.5; X = x/S/w*165; Y = (h/2-y/S)/h*260; mm = 1.6*S; line = 92+26*(Y/130)**2+10*Y/130; z, s = 0*X, 1+0*X
    for d, k in ((X, 1.), (X-line, 1.)): z = z-1.7*k*np.exp(-(d/1.7)**2); s = s*(1-.42*np.exp(-(d/1.4)**2))
    z = z+1.8*np.sin(np.pi*np.clip(X/line, 0, 1))**.7; c, n, r = leather(z, s, 0*X, red, X, Y+300, .40, mm, S)
    for d in (X-3.6, X-line-4, X-line+4): m = dash(d, Y+400); c[m] = CREAM*.96; r[m] = .6
    return c, n, r, S
def wood(box):
    """fine straight upright grain, near black, and the dark hollow behind the handle. (The nine bright lines are thin metal strips in gls_shapes: drawn here they read as a barcode, and Roblox takes those down)"""
    S = 2; w, h = box[2]-box[0], box[3]-box[1]; rng = np.random.default_rng(3); a = G(rng.standard_normal((h*S, w*S)), (26, 1.1*S)); a /= a.std(); b = G(rng.standard_normal((h*S, w*S)), (160, 5*S)); b /= b.std(); g = np.clip(1+.13*a+.10*b, .3, 2); c = np.array([27, 25, 25.])*g[..., None]; z = G(np.clip(a, -1.5, .3), .8)*.07
    y, x = np.mgrid[0:h*S, 0:w*S]+.5; X = (x/S/w-.5)*130; Y = (.5-y/S/h)*283; L = np.zeros(X.shape)
    q = np.hypot(np.clip(abs(X)-34, 0, None), np.clip(abs(Y-85)-13, 0, None)) < 8.5; c[q] = (9, 9, 10); M = L*~q; r = np.where(M > .4, .24, .20+.10*np.clip(-a, 0, 1)); r[q] = .6; n = finish(z, 1, S, np.zeros(X.shape+(3,))); return c, n, r, M, S
def sheet(red, boxes, name):
    import gls_shapes as s
    C = np.zeros((1024, 1024, 3))+np.array(red)*.9; N = np.zeros((1024, 1024, 3))+(128, 128, 255); r = np.full((1024, 1024), .45); M = np.zeros((1024, 1024)); red = np.array(red, float)
    b = (s.BACK[0]-4, 0, s.BACK[2]+4, 1024); c, n, ro, S = back(red, b); put(C, N, r, 0, 0, c, n, ro, S); b = s.HEAD; c, n, ro, S = head(red, b); put(C, N, r, b[0], b[1], c, n, ro, S); b = s.PANEL; c, n, ro, m, S = wood(b); put(C, N, r, b[0], b[1], c, n, ro, S); M[b[1]:b[3], b[0]:b[2]] = half(m, S)[..., 0]
    L = []
    for a_, t_ in ((C, 'c'), (r*255, 'r'), (M*255, 'm'), (N, 'n')): f = SYNC+name % t_; Image.fromarray(np.clip(a_, 0, 255).round().astype('uint8')).convert('RGB').save(f); L.append(f)
    return L

"""The Z223 Royale's leather, drawn in millimetres after the maker's film: big flat diamonds with two fine rows of thread in every seam, fine holes, a dark piping beside the bolsters."""
import numpy as np; from PIL import Image
import gls_paint as gp
PIPE = np.array((58, 50, 52.))
def quilt(X, Y, dx, dy, side):
    a, b = X/dx+Y/dy, X/dx-Y/dy; k = dx*dy/np.hypot(dx, dy); e = np.minimum(abs(a-np.round(a)), abs(b-np.round(b)))*k; puff = np.sqrt(abs(np.sin(np.pi*a)*np.sin(np.pi*b))); edge = np.clip(side/10, 0, 1)**.6; z = 5.5*puff**.6*edge; seam = np.exp(-(e/2.0)**2); z = z-.9*seam
    return z, (.80+.20*np.clip(puff*1.3, 0, 1)**.7*edge)*(1-.10*seam), (abs(e-3.3) < .6)&((Y % 4.6) < 3.1)&(side > 4), gp.holes(X, Y, 5.4)*(e > 8)*(side > 8)*.8
def back(col, w, h):
    S = 2; y, x = np.mgrid[0:h*S, 0:w*S]+.5; u = x/S; Y = (h-y/S)/1.25; X = np.interp(u, [0, 4, 190, 410, 520], [0, 0, 155, 300, 380]); mm = 1.25*S; side = 155-X; z, s, row, ho = quilt(X, Y, 103.3, 160, np.clip(side, 0, None)); B = X-155; bol = B > 0
    z = np.where(bol, 0, z); s = np.where(bol, 1-.30*np.exp(-np.clip(B, 0, None)/5), s-.16*np.exp(-np.clip(side, 0, None)/4)); ho = np.where(bol, 0, ho); row &= ~bol; on = abs(B) < 2.2; z = z+np.where(on, 2*np.sqrt(np.clip(1-(B/2.2)**2, 0, 1)), 0)-1.0*np.exp(-((abs(B)-3)/.9)**2)-1.3*np.exp(-((B-92)/1.5)**2); s = s*(1-.28*np.exp(-((B-92)/1.3)**2))
    c, n, r = gp.leather(z, s, ho, col, X, Y, np.where(bol, .40, .48), mm, S); c[row] = col*1.13; c[on] = PIPE; r[on] = .4
    for d in (B-6.5, B-86, B-98): m = gp.dash(d, Y); c[m] = col*1.13; r[m] = .6
    return c, n, r, S
def head(col, box):
    S = 2; w, h = box[2]-box[0], box[3]-box[1]; y, x = np.mgrid[0:h*S, 0:w*S]+.5; a, b = x/S/w, abs(1-2*y/S/h); ro = np.maximum(a, b); d = (ro-.87)*150; mm = 1.6*S; big = gp.G(np.random.default_rng(11).standard_normal(a.shape), 34*S); big /= big.std(); z = -1.5*np.exp(-(d/1.7)**2)+.2*big*(ro < .87); s = 1-.30*np.exp(-(d/1.5)**2); X, Y = a*150, b*100
    c, n, r = gp.leather(z, s, 0*X, col, X, Y+300, .44, mm, S); m = gp.dash(d+4, np.where(a > b, Y, X)+400); c[m] = col*1.13; r[m] = .6; return c, n, r, S
def sheet(col, sh, name):
    """col = the leather as the eye sees it on the plain leather parts"""
    import gls_shapes as gs
    col = np.array(col, float); C = np.zeros((1024, 1024, 3))+col; N = np.zeros((1024, 1024, 3))+(128, 128, 255); r = np.full((1024, 1024), .48); M = np.zeros((1024, 1024)); c, n, ro, S = back(col, 520, 1024); gp.put(C, N, r, 0, 0, c, n, ro, S); b = sh.HEADBOX; c, n, ro, S = head(col, b); gp.put(C, N, r, b[0], b[1], c, n, ro, S)
    x0, y0, x1, y1 = sh.SEAM; S = 4; y, x = np.mgrid[0:(y1-y0)*S, 0:(x1-x0)*S]+.5; v = y/S/(y1-y0)-.5; al = (x/S-6)/2 % 7; g = np.exp(-(v*11/1.3)**2); st = (abs(abs(v*11)-3.1) < .62)&(al < 4.9); c = col*(1-.27*g)[..., None]*np.ones(3); c[st] = col*1.13; C[y0:y1, x0:x1] = gp.half(c, S); r[y0:y1, x0:x1] = .55; L = []
    for a_, t_ in ((C, 'c'), (r*255, 'r'), (M*255, 'm'), (N, 'n')): f = gp.SYNC+name % t_; Image.fromarray(np.clip(a_, 0, 255).round().astype('uint8')).convert('RGB').save(f); L.append(f)
    return L
def wood(c, r):
    """the whole wood field of the car's picture: dark brown open-pore wood, calm straight grain, one fine light thread every 23 mm (a pixel is 2 mm)"""
    h, w = 284, 544; S = 4; rng = np.random.default_rng(4); a = gp.G(rng.standard_normal((h, w*S)), (34, 2.2)); a /= a.std(); b = gp.G(rng.standard_normal((h, w*S)), (200, 24)); b /= b.std(); k = np.clip(1+.10*a+.09*b, .5, 1.6); q = np.array([52, 40, 35.])*k[..., None]; x = (np.arange(w*S)+.5)/S; d = abs((x-6) % 11.333-5.667); t = np.clip((.75-d)/.4, 0, 1)[None, :, None]*.66; q = q*(1-t)+np.array([176, 160, 146])*t; q = q.reshape(h, w, S, 3).mean(2); c[32:316, 480:1024] = q; return c
def pocket(c, r, m, N, col, line):
    """the pocket behind a front seat drawn anew with clean edges: wood above the line, cream leather below it (the metal beads are real shapes now)"""
    S = 4; x0, y0, x1, y1 = 232, 34, 476, 239; y, x = np.mgrid[0:(y1-y0)*S, 0:(x1-x0)*S]; X, Y = x0+(x+.5)/S, y0+(y+.5)/S; d = np.hypot(np.clip(abs(X-354.5)-69, 0, None), np.clip(abs(Y-136)-51, 0, None))-46; i = ((d < 0)&(Y > np.interp(X, line[:, 0], line[:, 1])))[..., None]
    w = np.kron(c[60:60+y1-y0, 503:503+x1-x0], np.ones((S, S, 1))); c[y0:y1, x0:x1] = gp.half(np.where(i, np.array(col), w), S); r[y0:y1, x0:x1] = .55; m[y0:y1, x0:x1] = 0; N[y0:y1, x0:x1] = (128, 128, 255)
def mesh(c, m, box):
    """small drilled holes in a loudspeaker's metal"""
    x0, y0, x1, y1 = box; S = 4; y, x = np.mgrid[0:(y1-y0)*S, 0:(x1-x0)*S]; X, Y = (x+.5)/S/5., (y+.5)/S/4.33; h = np.hypot((X+.5*(np.floor(Y) % 2)) % 1-.5, (Y % 1-.5)*.866)*5; k = gp.half(np.clip((1.45-h)/.5, 0, 1), S)[..., 0]; q = c[y0:y1, x0:x1]; on = (q.mean(2) > 120)&(np.ptp(q, 2) < 16); c[y0:y1, x0:x1] = np.where(on[..., None], q*(1-.62*k[..., None]), q)

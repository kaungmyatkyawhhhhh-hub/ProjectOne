"""Lexis LFA Circuit (the track package of 2012, left-hand drive): the same inside as designs/lexis_lfa.py with the real car's differences. Studied 28 Dec 2026 (links in the vault note "inside lexis_lfa_circuit").
Black suede on the dash and the spine, orange-red thread, carbon rails beside the console, darker bronze-grey metal, black grips, black carpet, and its own seats: one-piece carbon buckets (bucket() below)."""
import lexis_lfa as L
from kit import *
from car import comps
ID = 'lexis_lfa_circuit'
INK, THREAD = (47, 47, 50), (188, 50, 26)
OLD = ['1.81', '3.111', '3.17', '3.29', '3.49', '4.10', '4.43', '3.119', '3.120', '4.55', '4.53', '4.54', '4.44', '3.19', '3.22', '3.24', '3.25', '3.26', '3.27', '3.28', '3.121', '3.122', '3.123', '3.124', '3.125', '4.9', '4.12', '4.13', '3.61', '3.62', '3.63', '3.114', '3.115', '3.116', 'B0', 'B1', 'B2', 'B3', 'B4', 'B5']                                  # the normal car's seats with their sill boxes, silver belt loops and belts

# ---------------------------------------------------------------- the bucket: one shell from the thighs to over the head
LINE = A([-.318, -.128], [-.292, -.152], [-.258, -.148], [-.238, -.115], [-.232, -.05], [-.238, .04], [-.256, .13], [-.284, .22], [-.300, .29], [-.292, .345], [-.258, .388], [-.20, .422], [-.12, .458], [-.03, .493], [.06, .523], [.15, .545], [.24, .560], [.33, .574], [.41, .590], [.452, .606], [.470, .628])      # the middle of the seat, (y, z), measured on the old cushion and back
WIDE = curve([0, .10, .30, .50, .62, .74, .80, .86, .93, 1], [.205, .220, .224, .222, .218, .224, .208, .165, .140, .104])      # half its width, over its length
WING = curve([0, .06, .14, .30, .46, .56, .68, .76, .82, .90, 1], [.004, .016, .040, .060, .108, .132, .132, .108, .060, .044, .014])      # how far the sides stand up: low beside the thighs, high beside the ribs
SEC = A([0, 0], [.18, .000], [.36, .010], [.50, .032], [.535, .042], [.57, .060], [.66, .130], [.74, .330], [.82, .640], [.895, .900], [.955, 1.0], [1.0, .975])      # half a section of the cloth side: across, up
def path(n):
    """n rows along the seat, closer together where there is something small to see (seam, ribs, the bend at the hips)."""
    from scipy.ndimage import gaussian_filter1d as g
    q = spline(LINE, 400); L0 = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; f = np.linspace(0, 1, 400); q = np.stack([np.interp(f*L0[-1], L0, q[:, i]) for i in (0, 1)], 1); d = np.gradient(q, axis=0); a = g(np.unwrap(np.arctan2(d[:, 0], d[:, 1])), 20, mode='nearest')
    e = .75+3.2*np.exp(-((f-.533)/.062)**4)+5*np.exp(-((f-.215)/.014)**2); e = np.r_[0, np.cumsum(e[1:])]; t = np.interp(np.linspace(0, 1, n), e/e[-1], f); I = lambda v: np.interp(t, f, v); return t, t*L0[-1], np.stack([I(q[:, 0]), I(q[:, 1])], 1), np.stack([np.cos(I(a)), -np.sin(I(a))], 1)
def bucket(c, x0, dz, move):
    """x0 = its middle, dz = how far the seat is pushed back."""
    n = 55; t, T, q, up = path(n); o = A(x0, 0, dz)+move; S = np.r_[SEC[::-1]*[-1, 1], SEC[1:]]; k = len(S); w, h = WIDE(t)*.965, WING(t); X = S[:, 0][None]*w[:, None]; H = S[:, 1][None]*h[:, None]
    y = q[:, 0]; mid = np.exp(-(X/.105)**4); back = smooth(.50, .56, t)
    for y0 in (-.105, -.065, -.025, .015): H += .0055*mid*back[:, None]*np.exp(-((y-y0)/.0125)**2)[:, None]                 # four soft ribs across the small of the back
    H += .013*(np.exp(-(X/.088)**6)*np.exp(-((y-.365)/.060)**6)[:, None])*back[:, None]                                      # the head pad: fixed, part of the back
    g = np.exp(-((t-.215)/.0065)**2)[:, None]*(np.abs(S[:, 0]) < .75); H -= .010*g                                          # the seam across the cushion
    H -= .0055*(np.abs(np.abs(S[:, 0])-.535) < .001)*smooth(.02, .08, t)[:, None]                                                 # the sewn line between the middle and the side cushions
    P = np.stack([X, q[:, :1]+H*up[:, :1], q[:, 1:]+H*up[:, 1:]], -1)+o
    c.add('Suede', orient(grid(P), o+A(0, .15, .1), True), INK); fold = np.abs(S[:, 0])
    # the shell: carbon from the lip over the sides to the back, 34 to 46 mm behind the cloth
    B = [(.950, .93, 0), (.990, 1.0, .002), (1.040, .955, .002), (1.055, .84, 0), (1.050, .52, -.004), (1.020, .18, -.018), (.93, 0, -.034), (.72, 0, -.043), (.38, 0, -.046), (0, 0, -.046)]; B = B+[(-a, b, d) for a, b, d in B[:-1][::-1]]
    Bx, Bh, Bd = A(*B).T; j = np.unique(np.searchsorted(t, np.linspace(0, 1, 26)).clip(0, n-1)); X2, H2 = Bx[None]*w[j, None], Bh[None]*h[j, None]+Bd[None]*smooth(-.01, .10, t[j])[:, None]*(1-.45*smooth(.90, 1, t[j]))[:, None]-.012*(Bx[None]*0+(np.abs(Bx) < .95))
    P2 = np.stack([X2, q[j, :1]+H2*up[j, :1], q[j, 1:]+H2*up[j, 1:]], -1)+o; g2 = orient(grid(P2), o+A(0, .15, .1), False); a = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P2, axis=1), axis=2).mean(0))]; st = np.stack(np.broadcast_arrays(a[None]-a.mean(), T[j][:, None]), -1).reshape(-1, 2)
    c.add('Detail', g2, crease=50); c.L[-1].update(look='weave', st=st[np.asarray(g2[1])])
    for e, ee in ((0, 0), (-1, -1)):                                                                                         # the two ends, between cloth and shell
        L0 = P[e]; r = P2[ee]; arc = lambda v: (lambda l: l/l[-1])(np.r_[0, np.cumsum(np.linalg.norm(np.diff(v, axis=0), axis=1))]); L1 = np.stack([np.interp(arc(L0), arc(r), r[:, m]) for m in range(3)], -1); g3 = grid(np.stack([L0, L1])); V, F = np.asarray(g3[0]), np.asarray(g3[1]); f = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]).sum(0); c.add('Suede', g3 if f@(A(0, -.3, -1) if e == 0 else A(0, 1, 0)) > 0 else flip(g3), INK)
        if e: c.add('Suede', flip(g3) if f@A(0, 1, 0) > 0 else g3, INK)
    at = lambda yy, xx, lift: (lambda i: Fr.look(A(x0+xx, 0, 0)+A(0, *(q[i]+up[i]*(np.interp(abs(xx)/w[i], SEC[:, 0], SEC[:, 1])*h[i]+lift)))+A(0, 0, dz)+move, A(0, *up[i])+A(-np.sign(xx)*.12, 0, 0)))(int(np.abs(np.where(t > .4, y, 9)-yy).argmin()))
    for s in (-1, 1):                                                                                                       # two belt slots beside the neck: a rounded black lip and the dark behind it, seen on the shell's back too
        f = at(.262, s*.078, .0045); E = circle(.0310, 20, ry=.0175)@A([.94, -s*.34], [s*.34, .94]); hu = c.sheet.uv['hole']; dV, dF = disc(E, 0); hole = (dV, dF, np.full((len(dV), 2), [(hu[0]+hu[2])/2, (hu[1]+hu[3])/2])); c.add('Detail', hole, fr=f); c.add('Hard', tube(np.c_[E*1.08, np.zeros(20)], .0052, 6, (0, 0, 1), closed=True), (20, 20, 21), f)
        i = int(np.abs(y-.262).argmin()); b = Fr.look(A(x0+s*.078, 0, dz)+A(0, *(q[i]-up[i]*.0625))+move, A(0, *-up[i])); c.add('Detail', hole, fr=b); c.add('Hard', tube(np.c_[E*1.08, np.zeros(20)], .0052, 6, (0, 0, 1), closed=True), (20, 20, 21), b)
    for s in (-1, 1): c.add('Hard', bar(.026, .040, .36, 0), (18, 18, 19), Fr(A(x0+s*.150, -.392, .325+dz)+move, (1, 0, 0), (0, 1, 0))); c.add('Hard', bar(.022, .070, .030, 0), (18, 18, 19), [Fr(A(x0+s*.150, -.350, z+dz)+move, (1, 0, 0), (0, 1, 0)) for z in (.00, .27)])      # rails and feet
    return lambda yy, xx, lift: at(yy, xx, lift).o
def orient(g, m, inside):
    """Turns a skin so that it looks towards the point m (the sitter), or away from it."""
    V, F = np.asarray(g[0]), np.asarray(g[1]); f = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); e = ((m-V[F].mean(1))*f).sum() > 0; return g if e == inside else flip(g)
def belt(c, on, s, dz, move):
    """The strap comes from the shelf over the outer shoulder and hangs down between seat and sill, with its silver tongue; the red buckle sits on the inner side."""
    P = A([.548, .336, .900], [.560, .325, .80], [.580, .280, .70], [.614, .212, .605], [.638, .10, .535], [.641, -.08, .460], [.640, -.268, .388])*A(s, 1, 1)+A(0, 0, 0)+move; Q = spline(P, 30); u = np.gradient(Q, axis=0); u /= np.linalg.norm(u, axis=1)[:, None]; k = smooth(.05, .45, np.linspace(0, 1, 30))[:, None]; w = A(1, 0, 0)*(1-k)+A(0, .35, .94)*k; w = unit(w-u*(w*u).sum(1)[:, None]); g = grid(np.stack([Q-w*.023, Q+w*.023], 1)); c.add('Hard', g, (24, 24, 26)); c.add('Hard', flip(g), (24, 24, 26))
    i = 19; f = Fr.look(Q[i]-A(s*.0030, 0, 0), A(-s, 0, 0), -u[i]); c.add('Detail', key(.048, .040, .006, .002), fr=f, sw='key'); c.add('Detail', bar(.032, .034, .0025), fr=f.at(0, .034, 0), sw='satin')
    o = on(-.085, -s*.178, .016); f = Fr.look(o, A(s*.55, .45, -.70)); c.add('Hard', key(.030, .058, .020, .004), (20, 20, 21), f); c.add('Detail', key(.022, .017, .004, .0015), fr=f.at(0, .017, .0035), sw='red')
def seats(c, O, o):
    mv = A(*o['move']); O.used |= set(OLD)
    for s, dz in ((1, 0.), (-1, .036)):
        on = bucket(c, s*.3875, dz, mv); belt(c, on, s, dz, mv)
def build(car, side=1):
    for k in ('Body_Trim2', 'Body_Trim_p2'):                                                  # the passenger's old belt and its tongue sit in the car's own trim, twice: they go with the old seat (row in the vault note)
        P = car.P[k]; l = comps(P); g = np.ones(len(P), bool)
        for i in np.unique(l):
            q = P[l == i].reshape(-1, 3); a, b = q.min(0), q.max(0)
            if a[0] > .50 and b[0] < .64 and a[1] > -.30 and b[1] < .34 and a[2] > .27 and b[2] < .94 and a[2] < .33: g[l == i] = False
        for t in (car.P, car.N, car.UV): t[k] = t[k][g]
    c = L.build(car, side, id=ID, move=(0, .0026, .0064), seat=INK, grip=(27, 27, 29), pull=(30, 30, 32), carpet=(22, 22, 24), dash='Suede', dashcol=(42, 42, 45), trim=(130, 121, 113), tusk=(136, 132, 128), frame=(114, 104, 96), paddle=(196, 194, 190), rail='Gloss', thread=THREAD, night=(20, 62, 126), look='lfaCircuit', gas=(0, .015, .054), seats=seats, keep=OLD)
    e = c.info['eye']; c.info['views'].update(bucket=dict(eye=[-.35, .42, -.30], at=[.36, -.02, .40], fov=62), shell=dict(eye=[.36, .40, 1.75], at=[.36, .02, .40], fov=44, hide=['Paint', 'Trim', 'Suede_roof']), shellside=dict(eye=[1.55, .38, .75], at=[.36, -.02, .28], fov=44, hide=['Paint', 'Trim'])); return c

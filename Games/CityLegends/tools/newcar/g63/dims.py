"""The G 63's own shape: sizes read from the base model (Sxi.Sai / Lexyc16) and checked against the straight side photo. Left side, metres."""
from kit import *
I = np.interp
E_ = .0011                                       # half width of a crisp crease
def around(*z): return sorted(sum(([q-E_, q+E_] for q in z), []))
# ---- the side: x at (y, z) ----
ZP = [.30, .500, .753, .758, 1.150, 1.157, 1.870]; XP = [.820, .826, .8285, .8325, .8335, .8300, .7560]
GZ = around(.753, .758, 1.150, 1.157)
def taper(y): t = np.clip((-.85-np.asarray(y, float))/1.15, 0, 1); return .032*t*t*(1.6-.6*t)
def XS(y, z): return I(z, ZP, XP)-taper(y)
SIDE = surf(lambda y, z: (XS(y, z), y, z))
# ---- doors ----
DOOR1 = rounded([(-.757, .497, .03), (.222, .497, .035), (.222, 1.812, .035), (-.398, 1.812, .03), (-.742, 1.225, .06), (-.757, 1.155, .05)], n=6)
DOOR2 = rounded([(.288, .497, .035), (.842, .497, .05), (1.100, .965, .09), (1.102, 1.155, .3), (1.070, 1.812, .035), (.288, 1.812, .035)], n=6)
WIN1 = rounded([(-.652, 1.243, .045), (.170, 1.243, .05), (.170, 1.766, .05), (-.357, 1.766, .05)], n=6)
WIN2 = rounded([(.335, 1.243, .05), (1.045, 1.243, .05), (1.018, 1.766, .05), (.335, 1.766, .05)], n=6)
WIN3 = rounded([(1.165, 1.243, .055), (1.975, 1.243, .055), (1.975, 1.766, .055), (1.165, 1.766, .055)], n=6)
# ---- wheel arches: the edge of the opening (y, z) ----
def arch(pts, r): 
    p = rounded(pts, r, 9); k = int(np.argmin(np.linalg.norm(p-np.array(pts[0][:2]), axis=1))); return p
ARCH1 = rounded([(-1.955, .43, 0), (-1.765, .775, .16), (-1.68, .880, .17), (-1.185, .880, .17), (-1.085, .760, .16), (-.925, .43, 0)], n=9)
ARCH2 = rounded([(.890, .43, 0), (1.105, .775, .16), (1.195, .868, .17), (1.655, .868, .17), (1.755, .755, .16), (1.905, .43, 0)], n=9)
# ---- front wing: v runs up the side, round the edge, over the top to the bonnet ----
def ZT(y): return I(y, [-1.96, -.78], [1.0450, 1.166])
def XH(y): return I(y, [-2.09, -.80], [.478, .797])
def ZH(y): return I(y, [-2.09, -1.86, -.78], [1.053, 1.086, 1.190])
def ZW(y): return I(y, [-1.96, -.78], [1.0520, 1.186])          # the wing's own inner edge: the bonnet stands a little above it
RT = .020
def wing(y, v):
    y, v = np.broadcast_arrays(np.asarray(y, float), np.asarray(v, float)); zt = ZT(y); z = np.where(v < 1.0, v, 1.0+(np.clip(v, 1.0, 1.1)-1.0)/.1*(zt-RT-1.0)); x = XS(y, np.minimum(z, zt-RT))
    a = np.clip((v-1.1)/.03, 0, 1)*math.radians(84); ax, az = x-RT+RT*np.cos(a), zt-RT+RT*np.sin(a); f = np.clip((v-1.13)/.2, 0, None)
    X = np.where(v <= 1.1, x, ax+(XH(y)-ax)*f); Z = np.where(v <= 1.1, z, az+(ZW(y)-az)*f); return X, y, Z
WING = surf(wing)
# ---- the rear quarter: u runs back along the side, round the corner, over to the tailgate ----
def YB(z): return I(z, [.30, .600, 1.150, 1.157, 1.900], [2.150, 2.155, 2.158, 2.153, 2.012])
RC, UA, UB = .040, 2.115, 2.115+.040*math.pi/2
def quarter(u, z):
    u, z = np.broadcast_arrays(np.asarray(u, float), np.asarray(z, float)); yb = YB(z)-RC; xs = I(z, ZP, XP)
    y = np.where(u < 1.15, u, 1.15+(np.clip(u, 1.15, UA)-1.15)*(yb-1.15)/(UA-1.15)); a = np.clip((u-UA)/RC, 0, np.pi/2)
    return np.where(u <= UA, xs, xs-RC+RC*np.cos(a)-np.clip(u-UB, 0, None)*(xs-RC-.5515)/.222), np.where(u <= UA, y, yb+RC*np.sin(a)), z
QUART = surf(quarter)
GU_Q = [1.3, 1.45, 1.6, 1.75, 1.9, 2.0]+[UA+RC*np.pi/2*i/6 for i in range(7)]
# the back wall: u = x to the right when seen from behind = -x
BACK = surf(lambda u, z: (-u, YB(z), z))
# ---- windscreen plane ----
def YW(z): return I(z, [1.10, 1.90], [-.832, -.3920])
SCREEN = surf(lambda x, z: (x, YW(z), z))
def XW(z): return I(z, [1.20, 1.87], [.8195, .7535])          # half width of the frame
# ---- bonnet ----
def hood(u, v):
    u, v = np.broadcast_arrays(np.asarray(u, float), np.asarray(v, float)); s = np.sign(u); a = np.abs(u); xe = XH(v)-.005; w = I(v, [-2.04, -1.86, -.8], [.262, .275, .395]); c = .045
    x = np.select([a < .30, a < .36, a < .785], [a/.30*w, w+(a-.30)/.06*c, w+c+(a-.36)/.425*(xe-.015-w-c)], xe-(.8-a))
    d = I(v, [-2.04, -1.86, -.80], [0, .020, .036]); zo = ZH(v)+I(v, [-2.09, -1.86, -.8], [0, .008, .010])*np.clip((xe-x)/.10, 0, 1)
    z = zo+d*(1-np.clip((a-.30)/.06, 0, 1))+.006*(1-np.clip(a/.30, 0, 1)**2)*I(v, [-2.04, -1.86], [0, 1]); y = v+.022*(x/.48)**2*I(v, [-2.09, -1.6], [1, 0]); return s*x, y, z
HOOD = surf(hood)

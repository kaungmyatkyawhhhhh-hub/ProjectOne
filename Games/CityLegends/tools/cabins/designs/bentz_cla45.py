"""Bentz CLA45 (the fast four-door of 2014-2016, driver on the LEFT, floor lever): the inside in black leather and ribbed black suede, red thread, red belts, brushed aluminium across the dash.
Studied 28 Dec 2026 from photos of one real car (links in the vault note "inside bentz_cla45"). Metres, pictures in millimetres.
Drawn as the car really is, driver at X < 0, nothing mirrored: build it with --side left. The drawings are in bentz_cla45_pics.py, seats, doors and lining in bentz_cla45_body.py."""
import sys
from scipy.interpolate import PchipInterpolator
from kit import *
_B = sys.modules.get('__main__')                                                             # moving pieces the kit has no kind for: they borrow a material
if hasattr(_B, 'KINDS'): [_B.KINDS.setdefault(_k, _B.KINDS[_v]) for _k, _v in dict(StalkTurn='Hard', PaddleL='Metal', PaddleR='Metal').items()]; _B.KINDS['Pad'] = _B.KINDS['Metal']; _B.GAME['Pad'] = 'SteeringWheel_t%d_Rim'; _B.KINDS['Leather'] = _B.KINDS['Wheel'] = ('CL_CabinLeatherSoft', '../../../build/cabins27/toyoka_supra_mk4/soft', .3)      # the wheel's silver is a part of its own; leather with a soft shine (already in the game), plastics stay dull
import ct9a as E
from ct9a import facing, rays, lay, thin
from nisun_gtr import ribbon, Lay
from bentz_cla45_pics import *
ID = 'bentz_cla45'
BLK, TOP, SOFT, LOW, HOLE = (27, 26, 26), (46, 45, 45), (37, 38, 41), (22, 22, 24), (7, 7, 8)
RED, CARB, SIL, CARPET, ROOF = (150, 30, 26), (70, 71, 74), (178, 179, 182), (24, 24, 26), (33, 33, 35)
CX = -.365                                                                                   # the driver's middle
def on(c, name, g, box):
    """Lays a picture on a shape by its local x, y; box = (x0, y0, x1, y1)."""
    u = c.sheet.uv[name]; V = g[0]; return V, g[1], np.stack([u[0]+(V[:, 0]-box[0])/(box[2]-box[0])*(u[2]-u[0]), u[1]+(V[:, 1]-box[1])/(box[3]-box[1])*(u[3]-u[1])], 1)
def sect(P, x): P = np.asarray(P, float); return np.stack([np.full(len(P), x), P[:, 1], P[:, 0]], -1)
def rim(o, w=.005, h=.0040): return loft([ring3(inset(o, -w), -.002), ring3(inset(o, -w*.8), h*.8), ring3(inset(o, -w*.35), h), ring3(o, h*.8), ring3(o, 0)])
def picture_keys(c, name, f, w, h, keys, lift, scale=None):
    """The keys of a picture cut out of it and standing forward."""
    u0, v0, u1, v1 = c.sheet.uv[name]; mw, mh = scale or (w*1000, h*1000); kx, ky = w/mw, h/mh
    for x, y, a, b in keys: q = (u0+x/mw*(u1-u0), v1-(y+b)/mh*(v1-v0), u0+(x+a)/mw*(u1-u0), v1-y/mh*(v1-v0)); c.add('Detail', shift(key(a*kx, b*ky, .0040, .0009, q), (x+a/2)*kx-w/2, h/2-(y+b/2)*ky, lift), fr=f, keep=True)

# ---------------------------------------------------------------- 1. the dash: soft top with a red double seam, the carbon wing, the lower half
def endz(x): return -.030*smooth(.610, .712, abs(x))**1.6
TOPS = [(-.990, .276), (-.93, .280), (-.82, .280), (-.72, .275), (-.65, .267), (-.610, .256), (-.590, .243), (-.583, .230), (-.586, .2235)]
FACE = [(-.5760, .2220), (-.5530, .150), (-.5400, .0920)]
LOWS = [(-.5400, .0905), (-.520, .0885), (-.503, .078), (-.493, .056), (-.489, .022), (-.494, -.012), (-.510, -.042), (-.545, -.062), (-.66, -.085), (-.82, -.110)]
HX = (-.553, -.178)                                                                          # where the hood stands: no soft top there
TA = 17.5; C0 = Fr.look((0, .150, -.5455), (0, np.sin(rad(TA)), np.cos(rad(TA))))              # the carbon's plane; local y = up along it
ly = lambda y: (y-.150)/np.cos(rad(TA))
VR = .0455; VM = .0415; WX, WY = [-.185, -.165, 0, .140, .21, .30, .37, .45, .535, .60, .72], [.0950, .0940, .0935, .0940, .1010, .1180, .1310, .1415, .1490, .1520, .1530]
bot = lambda x: PchipInterpolator(WX, WY)(np.clip(x, WX[0], WX[-1])); zface = lambda y: np.interp(y, [.0920, .150, .2220], [-.5400, -.5530, -.5760])
# VX = [(-.100, .1470), (0, .1470), (.100, .1470), (.606, .1740), (-.606, .1740)]
VX = [(-.100, .1470), (0, .1470), (.100, .1470), (.606, .1740), (-.606, .1740)]
def vent_(c, f, VR):
    """The round vent: a ridged satin ring, black inside, a satin cross with a little bar in the middle."""
    n = 44; g = lathe([(VR*.868, -.0060), (VR*.880, .0064), (VR*.905, .0094), (VR*.955, .0090), (VR, .0050), (VR*1.005, -.0030)], n); V = g[0]; a = np.arctan2(V[:, 1], V[:, 0]); r = np.hypot(V[:, 0], V[:, 1]); k = (r > VR*.94) & (V[:, 2] > 0); V[k, :2] *= (1-.022*(np.round(a[k]/(2*pi/n)) % 2))[:, None]
    c.add('Detail', g, fr=f, sw='chrome', crease=34); R = VR*.870; c.add('Hard', lathe([(R*.80, -.034), (R, -.0050)], 28), (15, 15, 17), f, 60); c.add('Hard', disc(circle(R*.83, 16), -.034), HOLE, f)
    for i in range(2): c.add('Hard', bar(R*1.5, .0022, .012, faces='FUD'), (24, 24, 26), f.at(0, (i-.5)*R*.72, -.020))
    for q in (45, 135, 225, 315):                                                            # each arm: slim in the middle, broad at the ring, a ridge along it
        q = f.turn('z', -q-6); w0, w1, L0, L1 = .0017, .0050, .0065, R*.985; V = A((-w0, L0, 0), (0, L0, .0024), (w0, L0, 0), (-w1, L1, -.0040), (0, L1, .0002), (w1, L1, -.0040), (-w0*.9, L0, -.009), (w0*.9, L0, -.009), (-w1*.8, L1, -.012), (w1*.8, L1, -.012)); c.add('Detail', (V, np.array([(0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4), (6, 0, 3), (6, 3, 8), (2, 7, 9), (2, 9, 5)])), fr=q, sw='satin', crease=25)
    c.add('Detail', rbox(.0165, .0072, .0085, .0024), fr=f.at(0, 0, .0010).turn('z', -6), sw='satin')
def dash(c):
    add = c.add; n0 = len(c.L); xs = np.unique(np.round(np.r_[-.712, -.704, -.690, -.665, -.606, HX, -.12, 0, .12, .28, .44, .606, .665, .690, .704, .712], 4)); R = np.array(TOPS+FACE)
    P = np.swapaxes(np.array([sect(np.c_[R[:, 0]+endz(x)*smooth(-.90, -.62, R[:, 0])+.150*min(1.1, abs(x)/.66)**2.2*smooth(-.70, -.99, R[:, 0]), R[:, 1]-.012*smooth(.685, .712, abs(x))*(R[:, 1] > .25)], x) for x in xs]), 0, 1)
    g = facing(skin(P, [inside(x=HX)]), (0, .5, 1)); add('Hard', g, tone(g[0], TOP, .08, .14), crease=46); n1 = len(c.L)
    # the carbon wing: three round holes, it narrows to the right and ends round the outer vent
    X_ = np.array([-.110, 0, .07, .140, .21, .28, .34, .40, .46, .535]); o = [(-.180, .128), (-.172, .1080), (-.150, .0965)]+[(x, float(bot(x))) for x in X_]+[(.5445, .178), (.5480, .2130), (.45, .2190), (.30, .2190), (.10, .2175), (-.118, .2165), (-.136, .206), (-.158, .168)]; o = np.array([(x, ly(y)) for x, y in o]); o = poly(o, [.008, .02, .03]+[0]*(len(X_)-1)+[.006, 0, .008]+[0]*3+[.012, .03, .06], 3)
    n_ = len(c.L); add('Detail', plate(o, .0100, .0034, [(circle(VM*1.085, 32, x, ly(y)), 0, 0) for x, y in VX[:3]], seg=2, xs=(-.05, .05, .16, .24, .32, .40, .48), ys=(-.03, 0, .03), bend=lambda x, y: -.0045*(np.clip(y-.004, -.08, .08)/.066)**2, uvbox=(-.182, -.062, .552, .076, *c.sheet.uv['brush'])), fr=C0.at(0, 0, .0036), keep=True, crease=60); [add('Detail', lathe([(VM*.95, .0004), (VM*1.085, .0012)], 32), fr=C0.at(x, ly(y), .0028), sw='dark') for x, y in VX[:3]]
    for x, y in VX: q = C0.at(x, ly(y), .0072); vent_(c, *((q, VM) if abs(x) < .5 else (Fr.look(q([0, 0, -.0010]), (-np.sign(x)*.16, np.sin(rad(TA)), 1)), VR)))
    for s in (-1, 1): q = C0.at(s*.606, ly(.1740), 0); q = Fr.look(q([0, 0, -.0010]), (-s*.16, np.sin(rad(TA)), 1)); add('Hard', lathe([(VR*1.01, .0060), (VR*1.10, .0072), (VR*1.24, .0040), (VR*1.34, -.012)], 32), TOP, q, 60)
    # the slim warm-air slots in the upper corners, the light sensor
    for s in (-1, 1):
        p, q = Lay(c, n0, n0+1)([(s*.612, .5, -.7605), (s*.612, .5, -.7595)], (0, -1, 0), 0); f = Fr.look(p[0], q[0], (s*.35, 0, -1)); o = poly([(-.026, -.080), (.020, -.080), (.030, .070), (-.014, .085)], .008, 2); lay(c, 'Hard', o, f, .0038, .006, .0030, LOW); [add('Hard', bar(.030, .0036, .0010, faces='F'), (6, 6, 7), f.at(.002, y, .0076).turn('z', 24)) for y in np.linspace(-.062, .062, 8)]
    # the lower half, with a full soft roll under the carbon
    XL = np.unique(np.round(np.r_[-.708, -.690, -.665, -.56, -.46, -.365, -.27, -.20, -.150, -.116, .116, .150, .20, .28, .42, .555, .665, .690, .708], 4)); L = np.array(LOWS)
    def low(x):
        q = L.copy(); q[:, 0] += endz(x)*.8; k = smooth(.26, .116, abs(x)); q[1:9, 0] += .010*k; d = smooth(-.18, -.25, x)*smooth(-.58, -.50, x); q[3:8, 0] -= .014*d; b0 = float(bot(x))-.0030 if x > -.17 else .0905; w_ = smooth(-.075, .0905, L[:, 1]); q[:, 1] += (b0-.0905)*w_; q[:, 0] += (zface(b0)+.5400)*w_; return q
    P = np.swapaxes(np.array([sect(low(x), x) for x in XL]), 0, 1); g = facing(skin(P, [inside(x=(-.116, .116), y=(-9, .0786))]), (0, 0, 1)); add('Hard', g, tone(g[0], SOFT, .07, .12, 4), crease=50); c.low = lo = Lay(c, len(c.L)-1)
    J = [(.200, .0500), (.225, .0580), (.30, .0680), (.42, .0840), (.590, .0950), (.588, -.0300), (.235, -.0340), (.200, .0500)]; P, N = lo([(x, y, 0) for x, y in J], (0, 0, -1), .05); add('Hard', tube(P+N*.0002, .0013, 4, (0, 0, 1), caps=False), (9, 9, 10))
    p, N = lo([(.398, .0420, 0), (.399, .0420, 0)], (0, 0, -1)); f = Fr.look(p[0], N[0]); lay(c, 'Hard', rect(.086, .026, .008, 3), f, .0044, .006, .0022, (30, 30, 32)); add('Detail', bar(.070, .0020, .001, faces='F'), fr=f.at(0, -.0100, .0056), sw='satin')
    s = Lay(c, n0, n1)                                                                       # the red seam on the soft edge
    for a, b in ((-.690, -.560), (-.170, .690)): P, N = s([(a, .3, -.6220), (b, .3, -.6220)], (0, -1, 0), .035); ribbon(c, 'Detail', P, N, 'seam', .0088, .0038, .025)
    add('Hard', facing(grid(np.array([[[x, y, z] for x in (-.708, -.35, 0, .35, .708)] for y, z in ((-.110, -.818), (-.130, -.930))])), (0, -1, 0)), LOW)
    for sd in (-1, 1):                                                                       # the ends of the dash, seen with a door open
        a, b = np.array(TOPS[1:]+FACE)+[0, 0], np.array(LOWS); a = np.c_[a[:, 0]+endz(.7085)*smooth(-.90, -.62, a[:, 0])+.12*smooth(-.70, -.99, a[:, 0]), a[:, 1]-.0105*(a[:, 1] > .25)]; b = low(.708); q = np.r_[a, b, [(-.90, -.110)]]; q = q*[-sd, 1]; q = q if Polygon(q).exterior.is_ccw else q[::-1]; add('Hard', disc(q), SOFT, Fr.look((sd*.7085, 0, 0), (sd, 0, 0)))
        lay(c, 'Hard', poly([(-.10, -.085), (.075, -.085), (.095, .02), (.06, .080), (-.10, .080)], .02, 3), Fr.look((sd*.7085, .080, -.710), (sd, 0, 0)), .0044, .006, .0024, LOW)

# ---------------------------------------------------------------- 2. the hood with its two dials
D = Fr.look((CX, .1700, -.6120), (0, np.sin(rad(14)), np.cos(rad(14)))); FW, FH = .300, .122
def facing_in(g):
    """The hood's tube must look outwards on its outside: decided at its topmost outer faces."""
    V, F = g[0], g[1]; n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); m = V[F].mean(1); k = (m[:, 1] > .22) & (m[:, 2] < -.68); return g if n[k][:, 1].sum() > 0 else flip(g)
def hood(c):
    add = c.add; m = A(0, .010); N = 48; Y0 = .170
    F0 = rays(poly([(-.176, -.074), (.176, -.074), (.183, .020), (.172, .078), (.130, .1220), (.070, .1400), (-.070, .1400), (-.130, .1220), (-.172, .078), (-.183, .020)], [.020, .020, .06, .07, .10, .16, .16, .10, .07, .06], 5), N, m); F0[:, 1] += np.where(F0[:, 1] < -.03, .010*np.clip((-.03-F0[:, 1])/.044, 0, 1)+.010*np.exp(-(F0[:, 0]/.050)**2)*np.clip((-.03-F0[:, 1])/.044, 0, 1), 0)
    B0 = rays(poly([(-.142, -.0615), (.142, -.0615), (.1745, .000), (.146, .0605), (-.146, .0605), (-.1745, .000)], [.03, .03, .04, .04, .04, .04], 4), N, m)
    add('Hard', disc(B0*1.06, -.0042), (10, 10, 11), D)
    zf = lambda o: -.5440-.034*smooth(-.02, .13, o[:, 1])-.040*smooth(.010, -.055, o[:, 1]); ring = lambda o, z: np.c_[CX+o[:, 0], Y0+o[:, 1], np.broadcast_to(z, len(o))]
    bk = D(np.c_[B0, np.full(N, .0010)]); fr = ring(inset(F0, .0075), zf(F0)); mid = fr*.45+bk*.55; mid[:, 1] += .007*(F0[:, 1] > 0); up = smooth(.0, .06, F0[:, 1]); wide = lambda k: np.c_[F0[:, 0]*(1+.10*k), F0[:, 1]]
    out = [ring(F0, zf(F0)-.010), ring(F0+np.c_[0*up, .001*up], zf(F0)-.050), ring(wide(.2)+np.c_[0*up, -.010*up], -.690), ring(wide(.6)+np.c_[0*up, -.030*up], -.780), ring(wide(1.)+np.c_[0*up, -.052*up], -.860)]
    g = loft(np.array([bk, mid]+[fr, ring(inset(F0, .0042), zf(F0)+.0042), ring(inset(F0, .0012), zf(F0)+.0020)]+out)); g = facing_in(g); nh = len(c.L); add('Hard', g, tone(g[0], TOP, .07, .10, 8), crease=60)
    for s in (-1, 1):                                                                        # the dash turns in towards the hood on both sides, so that no gap opens
        X0 = HX[0] if s < 0 else HX[1]; w = lambda y: np.interp(y-Y0, [-.074, .020, .078], [.176, .183, .172])-.0045; G = [[[X0+s*.0004, y, z], [X0, y-dy, z-dz], [CX+s*w(y), y-dy, z-dz]] for z, y in TOPS+FACE for dy, dz in [((.010, .004) if z < -.60 else (.004, .012))]]
        for a, b in ((0, 1), (1, 2)): add('Hard', facing(grid(np.array([[q[a], q[b]] for q in G])), (-s, 0, 0) if a == 0 else (0, .5, 1)), TOP, crease=50)
    add('Hard', facing(grid(np.array([[[x, y, z] for x in (HX[0]-.004, CX-.09, CX, CX+.09, HX[1]+.004)] for y, z in ((.1060, -.6000), (.1045, -.5880), (.1020, -.5740), (.0970, -.5610), (.0900, -.5530), (.0700, -.5500))])), (0, .5, 1)), SOFT, crease=60)
    q = Lay(c, nh, nh+1); a = np.linspace(-.150, .150, 15); ylim = lambda x: Y0+.14-(abs(x)/.17)**4*.05; P, n = q([(CX+x, .40, -.6240) for x in a], (0, -1, 0), 0)
    ribbon(c, 'Detail', P, n, 'seam', .0085, .0038, .025)
    add('Dials', plate(rect(FW, FH, .010, 2), .003, 0, uvbox=(-FW/2, -FH/2, FW/2, FH/2, *c.sheet.uv['dials'])), fr=D, keep=True)
    for s in (-1, 1):                                                                        # one thin bright ring round each dial, drawn out to an egg towards the outside, its black wall behind
        T = D.at(s*DX/1000, FH/2-DY/1000, 0); t = np.linspace(0, 2*pi, 44, endpoint=False); e = lambda r: np.stack([np.cos(t)*r*np.where(np.cos(t)*s > 0, 1.24, 1.), np.sin(t)*r], 1); e2 = lambda r, z: ring3(e(r), z)+np.c_[0*t, 0*t, .010*np.sin(t)*0]
        add('Detail', loft([e2(.0578, .0140), e2(.0570, .0162), e2(.0556, .0158), e2(.0549, .0130)]), fr=T, sw='chrome', crease=60); g = loft([e2(.0549, .0130), e2(.0528, .0036)]); add('Hard', g, (13, 13, 15), T); add('Hard', loft([e2(.0600, .0040), e2(.0578, .0140)]), LOW, T)
    zz = lambda z, x: z+.150*(abs(x)/.66)**2.2*smooth(-.70, -.99, z); add('Hard', facing(grid(np.array([[[x, y, zz(z, x)] for x in np.linspace(HX[0]-.003, HX[1]+.003, 6)] for z, y in ((-.990, .2755), (-.93, .2795), (-.82, .2795), (-.790, .2770), (-.775, .2600))])), (0, 1, 0)), TOP, crease=50)      # the dash top goes on behind the hood
    needles = {}
    for k, s, dx, dy, L, z in (('speed', -1, 0, 0, .0415, .0085), ('rpm', 1, 0, 0, .0415, .0085), ('fuel', -1, SUBX/1000, -SUBY/1000, .0118, .0045)):
        x, y = s*DX/1000+dx, FH/2-DY/1000+dy; rest = -180; needles[k] = (x, y, L, rest, 0); w = .0016 if L > .02 else .0010; a = rad(rest); R = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])   # (0 degrees = straight up, clockwise)
        V = A((-w*1.5, -L*.24, z), (w*1.5, -L*.24, z), (w*.55, L, z), (-w*.55, L, z), (0, -L*.24, z+w), (0, L, z+w*.6)); g = (V, np.array([(0, 1, 4), (1, 2, 5), (1, 5, 4), (2, 3, 5), (3, 0, 4), (3, 4, 5)])); add('Needle_'+k, (g[0]@R+[x, y, 0], g[1]), fr=D, sw='needlered', keep=True)
        q = .0068 if L > .02 else .0030; add('Detail', shift(lathe([(0, z+.0042), (q*.80, z+.0040), (q, z+.0026), (q, 0)], 18), x, y, 0), fr=D, keep=True, sw='satin')
    c.info.update(dial=D, needles=needles, scales=dict(speed=('kmh', '0:-180,120:-92,320:88'), rpm=('redline', '0:-180,8000:87'), fuel=('share', '0:-180,1:0')))
    c.look('claClock', bg=(13, 13, 24), fg=(232, 234, 238), dim=(60, 62, 76), acc=(232, 234, 238)); c.screen('seg', 'claClock', *on_pic(D, FW, FH, 158, 91, 176, 97.5), glass=False)
    c.lamps(D, FW, FH, left=(107, 13, 6), right=(193, 13, 6), high=(39, 66, 5), low=(39, 76, 5), hand=(40, 86, 5), brake=(47, 94, 5), abs=(253, 45, 4.6), tc=(261, 53, 4.6), engine=(236, 86, 4.6), airbag=(231, 78, 4.6), belt=(228, 94, 5), battery=(244, 97, 4.6), oil=(124, 107, 5.4), fuel=(121, 92, 3.4))
def column(c, W):
    add = c.add; o = lambda k, dy, z: ring3(rect(.112*k, .096*k, .030*k, 3)+[0, dy], z); add('Hard', loft([o(.96, -.014, -.200), o(1, -.014, -.0960), o(.955, -.014, -.0957), o(.955, -.014, -.0933), o(1, -.014, -.0930), o(1, -.014, -.066), o(.93, -.014, -.060)], cap1=True), SOFT, W, 45)
    a, b = A(-.050, .010, -.080), A(-.150, .024, -.066); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(W(a), W.x*d[0]+W.y*d[1]+W.z*d[2], W.y); e = np.linspace(0, 2*pi, 14, endpoint=False); sq = lambda v, k: np.sign(v)*np.abs(v)**k; sec = lambda x, kx, ky: f(np.c_[sq(np.cos(e), .8)*kx, sq(np.sin(e), .7)*ky, np.full(14, x)])
    add('StalkTurn', loft([sec(*q) for q in ((0, .0070, .0080), (.030, .0074, .0090), (.036, .0094, .0120), (L-.024, .0098, .0128))]), (24, 24, 26), None, 45); add('StalkTurn', loft([sec(*q) for q in ((L-.024, .0098, .0128), (L-.022, .0104, .0136), (L-.004, .0104, .0136), (L-.001, .0092, .0122))], cap1=True), (170, 171, 174), None, 45); add('Hard', lathe([(.0100, .0095), (.0140, .0085), (.0150, -.003)], 14), LOW, f)
    c.info.setdefault('moves', {})['StalkTurn'] = dict(part='StalkTurn', at=W(a).round(4).tolist(), axis=W.z.round(4).tolist())
    p, n = c.low([(-.1660, .0660, 0), (-.1650, .0660, 0)], (0, 0, -1)); f = Fr.look(p[0]+A(0, 0, .0030), (0, .05, 1)); add('Hard', lathe([(.0236, .0020), (.0262, .0040), (.0300, -.012)], 24), LOW, f, 60); add('Detail', lathe([(.0165, .0090), (.0180, .0126), (.0212, .0130), (.0232, .0100), (.0238, .0016)], 28), fr=f, sw='satin'); add('Hard', lathe([(0, .0066), (.0166, .0066), (.0168, .0092)], 20), LOW, f)
    q = f.turn('z', -20); add('Detail', rbox(.0050, .0190, .0120, .002), fr=q.at(0, 0, .0130), sw='satin'); add('Hard', rbox(.0170, .0300, .0330, .006, 2), (16, 16, 18), q.at(0, 0, .0350)); add('Detail', bar(.0110, .0040, .001, .0003), fr=q.at(0, .0050, .0524), sw='chrome')
    p, n = c.low([(-.4950, .0400, 0), (-.4940, .0400, 0)], (0, 0, -1)); f = Fr.look(p[0], (.05, .02, 1)); lay(c, 'Hard', rect(.060, .060, .012, 3), f, .0044, .008, .0024, (24, 24, 26)); add('Detail', on(c, 'lights', disc(circle(.0216, 28), .0082), (-.022, -.022, .022, .022)), fr=f, keep=True); add('Detail', lathe([(.0214, .0080), (.0220, .0100), (.0234, .0104), (.0246, .0040)], 30), fr=f, sw='satin'); add('Hard', lathe([(0, .0190), (.0096, .0190), (.0110, .0176), (.0116, .0080)], 20), (30, 30, 32), f); add('Hard', bar(.0050, .0190, .0050, .001), (40, 40, 43), f.at(0, 0, .0238)); add('Detail', bar(.0012, .0080, .0004, faces='F'), fr=f.at(0, .0040, .0278), sw='white')

# ---------------------------------------------------------------- 3. the stack: the framed panel, the free-standing screen, the climate panel
S = Fr.look((0, .0245, -.4760), (0, np.sin(rad(13)), np.cos(rad(13)))); SO = poly([(-.1290, .0610), (.1290, .0610), (.1220, -.0610), (-.1220, -.0610)], [.018, .018, .034, .034], 6)
SC = Fr.look((0, .2750, -.5500), (0, .10, 1))
def middle(c):
    add = c.add; add('Hard', loft([ring3(inset(SO, -.0060), -.040), ring3(inset(SO, -.0040), -.004), ring3(inset(SO, -.0010), .0010), ring3(SO, .0010)]), SOFT, S, 50)
    add('Detail', loft([ring3(SO, -.002), ring3(inset(SO, .0006), .0042), ring3(inset(SO, .0020), .0054), ring3(inset(SO, .0040), .0054), ring3(inset(SO, .0052), .0030)]), fr=S, sw='satin', crease=60); add('Hard', plate(inset(SO, .0045), .004, .0006), (18, 18, 20), S.at(0, 0, .0018), 50)
    UW, UH = .222, .078; U = S.at(0, .0125, .0056); keys = [(2+i*24.6, 5+j*17.6, 23, 13.4) for j in range(4) for i in range(2)]+[(180+(i % 3)*14, 5+(i//3)*17.6, 12.6, 13.4) for i in range(12)]+[(53, 5, 25, 9.6), (154, 5, 23, 9.6)]
    add('Detail', plate(rect(UW, UH, .003, 2), .004, .0008, uvbox=(-UW/2, -UH/2, UW/2, UH/2, *c.sheet.uv['unit'])), fr=U, keep=True); picture_keys(c, 'unit', U, UW, UH, keys, .0038)
    K = U.at(.004, -.0085, .0004); lay(c, 'Detail', poly([(-.0500, -.0125), (.0500, -.0125), (.0500, .0125), (-.0500, .0125)], .003, 2), K, .0040, .004, .0010, sw='satin'); [lay(c, 'Hard', rect(.0300, .0205, .002, 1, s*.0325, 0), K, .0080, .004, .0010, (20, 20, 22)) for s in (-1, 1)]
    for s in (-1, 1): [add('Detail', (np.array([(0, .0034, 0), (0, -.0034, 0), (s*.0044, 0, 0)]), np.array([(0, 1, 2)] if s > 0 else [(0, 2, 1)])), fr=K.at(s*.0300+s*i*.0042, 0, .0118), sw='white') for i in range(2)]
    add('Detail', lathe([(.0125, .0150), (.0158, .0148), (.0176, .0128), (.0180, .0040)], 28), fr=K, sw='satin'); add('Hard', lathe([(0, .0142), (.0112, .0142), (.0126, .0150)], 24), (24, 24, 26), K)
    R7 = S.at(0, -.0430, .0056); add('Hard', plate(rect(.186, .0190, .003, 1), .004, .0008), (10, 10, 11), R7.at(0, 0, 0)); picture_keys(c, 'row7', R7, .182, .017, [(.6+i*26, .6, 24.8, 15.8) for i in range(7)], .0042)
    # the screen that stands free above the vents
    f = SC; o = rect(.1900, .1260, .012, 4); add('Hard', loft([ring3(inset(o, .016), -.0240), ring3(inset(o, .003), -.0190), ring3(o, -.0130), ring3(o, -.0050)], cap0=True), LOW, f, 50); add('Detail', loft([ring3(inset(o, .0006), -.0060), ring3(inset(o, -.0006), -.0040), ring3(inset(o, -.0004), .0006), ring3(inset(o, .0014), .0016), ring3(inset(o, .0032), .0008)]), fr=f, sw='satin', crease=50); add('Detail', plate(inset(o, .0030), .004, .0010), fr=f.at(0, 0, .0012), sw='gloss')
    c.look('claNav', font='Arimo', bg=(18, 20, 26), fg=(238, 238, 240), dim=(168, 170, 178), acc=(214, 60, 48), item=(232, 232, 236), sel=(110, 40, 38), home='wide', park='plan', top='topS', strip='bottom', listAl='l', radio='FM'); c.screen('screen', 'claNav', f.at(0, .0020, .0048), .1540, .0930); add('Hard', rbox(.100, .050, .040, .006), LOW, f.at(0, -.052, -.034))

# ---------------------------------------------------------------- 4. the console: climate panel on the slope, lid, lever plate, knob and cup holder, arm rest
AP = [(-.478, -.034), (-.462, -.060), (-.418, -.134), (-.402, -.160), (-.384, -.1752), (-.350, -.1770), (-.250, -.1830), (-.120, -.1900), (.010, -.1960)]; AW = [.1220, .1200, .1140, .1115, .1095, .1080, .1050, .1035, .1030]
CK = Fr.look((0, -.0970, -.4400), (0, .511, .860)); topy = lambda z: np.interp(z, [q[0] for q in AP], [q[1] for q in AP]); lev = lambda x, z, dz=0: Fr.look((x, topy(z)+dz, z), (0, 1, .055), (0, 0, -1))
def console(c):
    add = c.add; G = []; CUP = (.047, -.0580, .0415)                                         # cup holder: x, z, radius
    for (z, y), w in zip(AP, AW): G.append([[-w, y-.014, z], [-w+.0015, y-.006, z], [-w+.006, y-.0012, z], [-w+.014, y, z], [0, y, z], [w-.014, y, z], [w-.006, y-.0012, z], [w-.0015, y-.006, z], [w, y-.014, z]])
    G = np.array(G); add('Hard', facing(grid(G[:8]), (0, 1, .3)), SOFT, crease=60)
    z0, z1 = AP[7][0], .012; f = lev(0, (z0+z1)/2); y_ = lambda z: -(z-(z0+z1)/2)*1.0015; o = A((-.1015, y_(z1)), (.1015, y_(z1)), (.1020, y_(z0)), (-.1020, y_(z0))); cup = rect(.0800, .1140, .0385, 7, CUP[0], y_(CUP[1])-.002)
    add('Hard', plate(o, .010, .0030, [(cup, .004, .0020)]), SOFT, f.at(0, 0, .0004), 50); add('Hard', recess(inset(cup, .0004), .062, .004), (13, 13, 14), f.at(0, 0, -.0042))
    for s in (-1, 1):                                                                        # the silver clip with its two horns across the holder
        t = np.linspace(-1, 1, 9); P = np.stack([CUP[0]+s*(.0060+.0290*np.abs(t)**1.7), y_(CUP[1])-.0230+.0265*t+.006*np.abs(t), -.0120-.004*(1-t*t)], 1); add('Detail', sweep(f(P), rect(.0030, .0150, .0012, 1), f.z), sw='satin', crease=50)
    q = f.at(CUP[0], y_(CUP[1])-.0230, -.0100); add('Detail', rbox(.0140, .0120, .0150, .003), fr=q, sw='satin')
    # climate panel
    add('Detail', plate(rect(.176, .052, .012, 4), .008, .0018, uvbox=(-.088, -.026, .088, .026, *c.sheet.uv['clima'])), fr=CK.at(0, 0, .0048), keep=True); picture_keys(c, 'clima', CK.at(0, 0, .0048), .176, .052, [(43+i*20.8, y, 19.6, 11) for i in range(4) for y in (4, 35)], .0036, (168, 50))
    for s in (-1, 1):
        x = s*62/168*.176; q = CK.at(x, -.001, .0050); n = 40; g = lathe([(.0150, .0136), (.0166, .0150), (.0186, .0142), (.0200, .0120), (.0206, .0030), (.0212, .0006)], n); r = np.hypot(g[0][:, 0], g[0][:, 1]); k = r > .0195; a = np.arctan2(g[0][:, 1], g[0][:, 0]); g[0][k, :2] *= (1-.035*(np.round(a[k]/(2*pi/n)) % 2))[:, None]; add('Detail', g, fr=q, sw='satin', crease=30); add('Detail', on(c, 'clima', shift(disc(circle(.0152, 24), .0126), x, -.001, .0050), (-.088, -.026, .088, .026)), fr=CK, keep=True)
    # lidded tray with its small silver lip; the square plate with the satin frame and the lever
    f = lev(0, -.3500); lay(c, 'Hard', rect(.150, .060, .009, 3), f, .0044, .005, .0020, (31, 31, 33)); add('Detail', sweep(f(np.stack([np.linspace(-.024, .024, 7), -.0190-.0030*(1-np.linspace(-1, 1, 7)**2), np.full(7, .0072)], 1)), rect(.0034, .0030, .0010, 1), f.z), sw='satin')
    f = lev(0, -.2350); o = rect(.150, .146, .014, 4); add('Detail', loft([ring3(inset(o, -.0004), -.002), ring3(o, .0050), ring3(inset(o, .0012), .0062), ring3(inset(o, .0032), .0062), ring3(inset(o, .0042), .0040)]), fr=f, sw='satin', crease=50); add('Hard', plate(inset(o, .0036), .004, .0010), (29, 29, 31), f.at(0, 0, .0046))
    G_ = f.at(-.002, .012, .0084); add('Detail', plate(rect(.0640, .0760, .005, 3), .004, .0010), fr=G_, sw='satin'); add('Detail', plate(rect(.0610, .0730, .004, 3), .004, .0008, uvbox=(-.0305, -.0365, .0305, .0365, *c.sheet.uv['gate'])), fr=G_.at(0, 0, .0036), keep=True); picture_keys(c, 'gate', G_.at(0, 0, .0036), .0610, .0730, [(20.6, 50, 37.8, 18.4)], .0050, (62, 74))
    L = G_.at(.0085, .008, .0040); p = 'GearLever'; T = L.at(0, .004, .050).turn('x', -16); e = lambda w, l, z, dy=0, r=.012: ring3(rect(w, l, r, 4)+[0, dy], z)
    add(p, loft([ring3(rect(.030, .036, .006, 3), 0), ring3(rect(.026, .030, .006, 3), .006), ring3(rect(.022, .026, .006, 3)+[0, .002], .030), ring3(rect(.030, .040, .008, 3)+[0, .003], .046)]), SIL, L, 60)
    add(p, loft([e(.028, .040, -.008), e(.0410, .064, -.004, -.002), e(.0450, .0720, .0020, -.004), e(.0460, .0740, .0100, -.004), e(.0450, .0735, .0150, -.004)], cap0=True), SIL, T, 50); add(p, loft([e(.0400, .0725, .0146, -.0042), e(.0396, .0725, .0230, -.004), e(.0370, .0700, .0300, -.003), e(.0310, .0630, .0344, -.002, .010), e(.0180, .0440, .0362, -.001, .008)], cap1=True), (30, 30, 32), T, 60)
    c.info.setdefault('moves', {})['Lever'] = dict(part=p, at=L([0, 0, 0]).round(4).tolist(), axis=[1, 0, 0])
    # the turning knob with its two keys
    f = lev(-.0500, -.0720); o = poly([(-.034, -.034), (.034, -.034), (.036, .046), (-.036, .046)], [.030, .030, .008, .008], 6); add('Detail', loft([ring3(inset(o, -.0004), -.002), ring3(o, .0044), ring3(inset(o, .0010), .0054), ring3(inset(o, .0021), .0030)]), fr=f, sw='satin', crease=50); g = plate(inset(o, .0030), .004, .0006); add('Detail', on(c, 'ctl', shift(g, 0, 0, 0), (-.035, -.040, .035, .0462)), fr=f.at(0, 0, .0036), keep=True)
    n = 44; g = lathe([(.0200, .0225), (.0240, .0222), (.0268, .0200), (.0282, .0160), (.0288, .0010)], n); a = np.arctan2(g[0][:, 1], g[0][:, 0]); r = np.hypot(g[0][:, 0], g[0][:, 1]); k = (r > .0262) & (r < .0290); g[0][k, :2] *= (1-.035*(np.round(a[k]/(2*pi/n)) % 2))[:, None]; q = f.at(0, -.0080, .0040); add('Detail', g, fr=q, sw='satin', crease=30); add('Hard', lathe([(0, .0212), (.0190, .0212), (.0206, .0224)], 24), (26, 26, 28), q)
    # arm rest: one padded lid, red seam near its edge; box and sides
    yt = -.1240; A_ = Fr.look((0, yt-.030, .1450), (0, 1, 0), (0, 0, -1)); g = rbox(.1860, .2760, .0600, .024, 3); g[0][:, 2] += .008*np.cos(np.clip(g[0][:, 0]/.093, -1, 1)*pi/2)*(g[0][:, 2] > 0); g[0][:, 2] -= .016*smooth(.06, .138, g[0][:, 1])*(g[0][:, 2] > 0); nA = len(c.L); add('Leather', g, tone(A_(g[0]), BLK, .07, .1, 6), A_, 60); q = Lay(c, nA)
    P, N = q([(-.074, .1, .272), (-.074, .1, .035), (-.056, .1, .018), (.056, .1, .018), (.074, .1, .035), (.074, .1, .272)], (0, -1, 0), .02); ribbon(c, 'Detail', P, N, 'seam', .0080, .0037, .03)
    for s in (-1, 1):                                                                        # the sides: they leave the dash high and broad and flow down past the lever
        zs = np.array([-.945, -.760, -.560, -.520, -.480, -.462, -.418, -.400, -.378, -.350, -.250, -.120, .012, .280]); yt_ = np.r_[-.030, -.030, -.040, -.036, topy(zs[4:-1])-.014, -.215]; xt = np.r_[.1240, .1240, .1240, .1240, np.interp(zs[4:-1], [q[0] for q in AP], AW), .1000]
        G = np.array([[[s*x, y, z], [s*(x+.0012), y-(y+.500)*.12, z], [s*(x+.0040), y-(y+.500)*.5, z], [s*(x+.0075), -.500, z]] for x, y, z in zip(xt, yt_, zs)]); g = facing(grid(G), (s, 0, 0)); add('Hard', g, np.where((g[0][:, 1] < -.33)[:, None], A(*CARPET), tone(g[0], SOFT, .07, .12, 7)), crease=50)
        g = facing(grid(np.array([[[s*.0850, -.160, z], [s*.0890, -.190, z], [s*.0925, -.225, z]] for z in (.013, .10, .20, .289)])), (s, .3, 0)); add('Hard', g, LOW)
    add('Hard', facing(grid(np.array([[[x, y, .0140] for x in (-.0880, 0, .0880)] for y in (-.160, -.199)])), (0, 0, -1)), LOW)
    f = Fr.look((0, -.2660, .2960), (0, .06, 1)); add('Hard', plate(rect(.198, .150, .012, 3, 0, 0), .012, .004, [(rect(.066, .046, .005, 2, k*.0365, .036), .0014, .001) for k in (-1, 1)]), SOFT, f); [vent(c, f.at(k*.0365, .036, 0), .066, .046, 4, .022, r=.004, vanes=2) for k in (-1, 1)]; lay(c, 'Hard', rect(.150, .050, .008, 3, 0, -.036), f, .0044, .006, .0020, (24, 24, 26)); add('Hard', bar(.212, .18, .004, faces='F'), CARPET, f.at(0, -.150, -.0100))
    o = poly([(-.080, .066), (.080, .066), (.080, .008), (-.080, .008)][::-1], .008, 3); add('Detail', loft([ring3(inset(o, -.0014), -.001), ring3(inset(o, -.0010), .0030), ring3(inset(o, .0006), .0034), ring3(inset(o, .0012), -.001)]), fr=f, sw='satin', crease=50)

# ---------------------------------------------------------------- 5. pedals, floor, mats
def feet(c):
    """Steel pads with rubber studs, the ribbed foot rest, carpet up to the bulkhead, mats with a grey edge."""
    def pad(part, x, y, z, up, w, h, nx, ny, arm):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); bend = lambda u, v: -(v/h)**2*.010; c.add(part, plate(poly([(-w/2, -h/2), (w/2, -h/2), (w*.48, h/2), (-w*.48, h/2)], .010, 3), .006, .0018, ys=(-h/4, 0, h/4), bend=bend), (170, 172, 176), f, 50)
        for j in range(ny):
            for i in range(nx+j % 2): u, v = (i-(nx-1+j % 2)/2)/(nx+.45)*w, ((j+.5)/ny-.5)*h*.92; c.add(part, lathe([(0, .0072), (.0045, .0068), (.0058, -.001)], 7), (20, 20, 22), f.at(u, v, bend(0, v)))
        b = f([0, 0, -.008]); q = A(*arm); c.add(part, tube([b, (b+q)/2+A(0, 0, -.020), q], np.array([[.005, .010]]*3), 6, (0, 0, 1)), (32, 32, 34))
    pad('Pedal_Brake', -.375, -.345, -.735, 24, .110, .062, 5, 3, (-.375, -.12, -.850)); pad('Pedal_Gas', -.225, -.360, -.765, 26, .044, .135, 2, 7, (-.225, -.15, -.870))
    f = Fr.look((-.575, -.405, -.785), (0, .62, .78)); lay(c, 'Hard', rect(.080, .170, .010, 3), f, .0060, .010, .0030, (24, 24, 26)); [c.add('Hard', bar(.062, .008, .004, faces='FUD'), (15, 15, 16), f.at(0, y, .0100)) for y in np.linspace(-.066, .066, 6)]
    FL = [(-.950, -.050), (-.935, -.140), (-.925, -.260), (-.885, -.360), (-.810, -.440), (-.720, -.492), (-.68, -.498), (-.20, -.498), (.46, -.498), (.760, -.498), (.800, -.480), (.805, -.300)]
    for s in (-1, 1):
        g = facing(grid(np.array([[[s*x, y, z] for x in ((0 if z > .29 else .105), .30, .50, .690, .718)] for z, y in FL])), (0, 1, .2)); c.add('Carpet', g, tone(g[0], CARPET, .25, .08, 9))
        c.add('Hard', facing(grid(np.array([[[s*x, y, z] for x, y in ((.694, -.490), (.708, -.462), (.722, -.456), (.800, -.456), (.812, -.476))] for z in (-.86, -.3, .10, .24, .52, .84)])), (-s*.2, 1, 0)), LOW)
        for z0, z1 in ((-.62, .06), (.34, .74)): f = Fr.look((s*.764, -.4560, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); lay(c, 'Detail', rect(.030, z1-z0, .004, 2), f, .0040, .004, .0010, sw='satin')
        c.add('Carpet', facing(grid(np.array([[[s*(.7185-.012*(y < -.3)), y, z] for z in (-.960, -.880, -.790)] for y in (-.498, -.380, -.250, -.120, .040)])), (-s, 0, .2)), CARPET)
        for z0, z1 in ((-.660, -.150), (.420, .700)):
            f = Fr.look((s*.395, -.498, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); o = rect(.480, z1-z0, .05, 3); g = plate(o, .010, .004); c.add('Carpet', g, tone(g[0], (19, 19, 21), .3, .07, 5), f.at(0, 0, .0090)); q = f(np.c_[inset(o, .005), np.full(len(o), .0098)]); c.add('Hard', tube(q, .0026, 4, (0, 1, 0), closed=True), (52, 52, 55))
    c.add('Carpet', facing(grid(np.array([[[x, y, z] for x, y in ((-.170, -.497), (-.130, -.425), (-.100, -.410), (.100, -.410), (.130, -.425), (.170, -.497))] for z in (.285, .790)])), (0, 1, 0)), CARPET)

# ---------------------------------------------------------------- 6. the wheel: flat below, three arms, a silver Y with a window in its foot
TILT = 23; WH = Fr.look((CX, .1360, -.3700), (0, np.sin(rad(TILT)), np.cos(rad(TILT)))); RW, GW = .1840, .0168; RF = .1545
rimr = lambda s_: np.where(s_ < 0, 1/((1/(RW-GW))**14+(np.maximum(-s_, 1e-6)/RF)**14)**(1/14), RW-GW)
both = lambda P: np.r_[P, (P*[-1, 1])[::-1]]                                                  # right half -> whole outline
def wheel(c):
    add = lambda g, col, fr=WH, cr=46, **k: c.add('Wheel', g, col, fr, cr, **k); edges = (42, 138, 216, 324)
    a = np.unique(np.round(np.r_[np.linspace(0, 360, 61), [e+d for e in edges for d in (-.6, .6)]], 2)); q = rad(a); r = rimr(np.sin(q)); t = np.linspace(-pi, pi, 13); Q, U = np.meshgrid(q, t, indexing='ij'); side = np.exp(-((((a+90) % 180)-90)/34)**2); th = .10*np.exp(-((a-32)/9)**2)+.10*np.exp(-((a-148)/9)**2); k = (GW*(.94+.09*side+th))[:, None]
    rr = r[:, None]+k*np.cos(U)*.93; P = np.stack([rr*np.cos(Q), rr*np.sin(Q), k*np.sin(U)*1.05], -1); P[-1] = P[0]; P[:, -1] = P[:, 0]; mid = (a[1:]+a[:-1])/2
    row = np.where(np.any([np.abs(mid-e) < .7 for e in edges], 0), 's', np.where((mid < 42) | (mid > 324) | ((mid > 138) & (mid < 216)), 'p', 'l')); E.quilt(c, P, np.repeat(row[:, None], 12, 1), dict(p=('Wheel', (27, 27, 28)), l=('Wheel', (35, 35, 36)), s=('Wheel', (9, 9, 10))), WH, 62)
    for i in range(80):                                                                      # red crossed sewing inside the rim
        b = rad(4.5*i+2.2); rb = float(rimr(np.sin(b)))-GW*.955; o = WH([rb*np.cos(b), rb*np.sin(b), .0010]); z = -(np.cos(b)*WH.x+np.sin(b)*WH.y); add(bar(.0092, .0016, .0008, faces='F'), (205, 44, 38), Fr(o, WH.z, np.cross(z, WH.z)).at(0, 0, .0010).turn('z', 52 if i % 2 else 128))
    # the silver Y
    o = both(A((.034, -.1500), (.0440, -.1410), (.0565, -.0790), (.0930, -.0275), (.1500, -.0215), (.1545, -.0120), (.1470, .0290), (.0880, .0450), (.0500, .0480))); o = poly(o, [.006, .010, .03, .035, .006, .006, .008, .02, .01]+[.01, .02, .008, .006, .006, .035, .03, .010, .006], 3)
    lb = lambda x, y: -.0250+.0180*smooth(.080, .160, np.hypot(x, y)); w = poly([(-.0255, -.1290), (.0255, -.1290), (.0365, -.0680), (-.0365, -.0680)], [.008, .008, .004, .004], 3); xs = (-.13, -.105, -.07, -.03, .03, .07, .105, .13)
    c.add('Pad', plate(o, .013, .0038, [(w, .011, .0030)], seg=2, xs=xs, ys=(-.12, -.095, -.05, 0), bend=lb), SIL, WH, 50); add(plate(poly([(-.0225, -.1400), (.0225, -.1400), (.0245, -.1150), (-.0245, -.1150)], .005, 3), .016, .0030, bend=lambda x, y: lb(x, y)+.0045), (20, 20, 22), cr=50); add(plate(o*[.93, .93], .002, 0, bend=lambda x, y: lb(x, y)-.016), (20, 20, 22))
    # the cushion with the soft ring pressed into its middle (no sign on it)
    o = both(A((.0340, -.0620), (.0730, -.0250), (.0830, .0070), (.0720, .0490), (.0300, .0610))); o = poly(o, [.014, .02, .03, .018, .06, .06, .018, .03, .02, .014], 4); dome = lambda x, y: -.0010-.0120*(x/.083)**2-.0100*((y)/.062)**2; hole = circle(.0300, 32)
    add(plate(o, .032, .0085, [(hole, .0030, .0022)], seg=3, xs=(-.055, -.03, 0, .03, .055), ys=(-.04, -.015, .015, .04), bend=dome), (36, 36, 37), cr=60); add(lathe([(0, .0002), (.0120, 0), (.0225, -.0012), (.0250, -.0030)], 32), (36, 36, 38), WH.at(0, 0, -.0010), 40); add(lathe([(.0250, -.0030), (.0259, .0006), (.0280, .0008), (.0298, -.0026)], 36), (126, 127, 130), WH.at(0, 0, -.0010), 50)
    for s in (-1, 1): keys(c, s, lb)
    for s in (-1, 1):                                                                        # a small trumpet pressed in at both upper corners
        f = WH.at(s*.0500, .0400, 0); z = float(dome(.050, .040))+.0010; g = plate(poly([(-.0052, -.0014), (-.0022, -.0014), (.0024, -.0040), (.0024, .0040), (-.0022, .0014), (-.0052, .0014)], 0), .0012, .0002, bend=lambda x, y: dome(x+s*.05, y+.04)-dome(.05, .04)+z); add(g, (74, 74, 78), f)
    add(lathe([(.034, -.040), (.044, -.060), (.046, -.078)], 18), (22, 22, 24)); add(plate(poly(both(A((.030, -.070), (.070, -.040), (.090, .010), (.070, .045), (.02, .055))), .02, 2), .030, .004), (22, 22, 24), WH.at(0, 0, -.0420))
    for s in (-1, 1):                                                                        # silver shift paddles behind the rim
        o = A((-.156, .010), (-.100, .010), (-.106, .046), (-.130, .0520), (-.152, .036))*[-s, 1]; o = poly(o, [.004, .004, .010, .012, .012], 3); n = 'PaddleL' if s < 0 else 'PaddleR'; c.add(n, plate(o, .004, .0014, back=True, bend=lambda x, y: -.0380+.06*(np.abs(x)-.10)), (196, 197, 200), WH); c.info.setdefault('moves', {})[n] = dict(part=n, at=WH([s*.095, .028, -.038]).round(4).tolist(), axis=WH.y.round(4).tolist())
    c.info.update(wheel=WH.o.tolist(), tilt=TILT)
def keys(c, s, lb):
    """The keys belong to the wheel: caps with signs of thin bars, so that they turn with it."""
    K, W2 = (33, 33, 36), (206, 207, 206); add = lambda o, z, col, d=.0040, b=.0008: c.add('Wheel', plate(o, d, b, bend=lambda x, y: lb(x, y)+z), col, WH, 40)
    h = A((-.1470, -.0165), (-.0935, -.0180), (-.0860, .0250), (-.1405, .0235)); ctr = h.mean(0); W_, H_ = .0255, .0195; h = h*[-s, 1]; h = h if s < 0 else h[::-1]; add(poly(h, .003, 2), .0040, (12, 12, 13), .006); ctr = ctr*[-s, 1]
    L = lambda *q: (np.array(q)*[W_, H_])[::1]+ctr
    for q in ([(-.92, .96), (-.44, .34), (.44, .34), (.92, .96)], [(-.92, -.96), (.92, -.96), (.44, -.34), (-.44, -.34)], [(-1, .88), (-1, -.88), (-.52, -.28), (-.52, .28)], [(1, -.88), (1, .88), (.52, .28), (.52, -.28)], [(-.42, -.24), (.42, -.24), (.42, .24), (-.42, .24)]): add(L(*q), .0078, K)
    for x0, x1 in ((.0640, .0800), (.0880, .1040), (.1070, .1230)): o = A((x0, .0310), (x1, .0300-.0010), (x1, .0385-.0020), (x0, .0395))*[s, 1]; o = o if s > 0 else o[::-1]; add(poly(o, .0015, 1), .0044, (24, 24, 26), .005) if x0 > .08 else None
    def flat(o): g = disc(np.asarray(o, float), 0); g[0][:, 2] = lb(g[0][:, 0], g[0][:, 1])+.0116; c.add('Wheel', g, W2, WH)
    tri = lambda x, y, a: (A((0, .0024), (-.0022, -.0014), (.0022, -.0014))@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a))))+ctr+[x, y]; bar_ = lambda x, y, w, hh: flat(rect(w, hh, 0, 1, ctr[0]+x, ctr[1]+y))
    if s < 0: [flat(tri(x, y, a)) for x, y, a in ((0, .0113, 0), (0, -.0113, pi), (-.0170, 0, pi/2), (.0170, 0, -pi/2))]; [bar_(*q) for q in ((-.0034, 0, .0009, .0052), (-.0010, 0, .0009, .0052), (-.0022, .0022, .0020, .0008), (-.0022, -.0022, .0020, .0008), (.0016, 0, .0010, .0052))]; [flat((A((.0018, -.0004), (.0036, .0026), (.0047, .0026), (.0026, -.0004)) if q > 0 else A((.0018, .0004), (.0026, .0004), (.0047, -.0026), (.0036, -.0026)))+ctr) for q in (1, -1)]
    else: [bar_(*q) for q in ((0, .0113, .0044, .0010), (0, .0113, .0010, .0044), (0, -.0113, .0044, .0010), (-.0016, 0, .0016, .0022))]; flat(A((-.0006, -.0010), (.0018, -.0028), (.0018, .0028), (-.0006, .0010))+ctr); [flat(np.r_[circle(.0034, 30)[0:13], circle(.0019, 30)[0:13][::-1]]@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a)))+ctr+[x, -.0010]) for x, a in ((-.0170, .20), (.0170, .75))]

# ---------------------------------------------------------------- all together
from bentz_cla45_body import frontseat, rearbench, door, reardoor, shell, views, line_black
def build(car, side=1):
    c = Cabin(ID, 1, pictures(Sheet())); dash(c); hood(c); column(c, WH); middle(c); console(c); feet(c); wheel(c)
    for s in (-1, 1): frontseat(c, s)
    rearbench(c); shell(c, car)
    for s in (-1, 1): door(c, car, s); reardoor(c, car, s)
    thin(c); c.info['eye'] = [CX, .440, .080]; line_black(c, car); mg = dict(Carpet='Suede'); mg.update({'Door_%s.Hard' % d: 'Door_%s.Leather' % d for d in ('L', 'R')}); mg.update({'Door_%s2.%s' % (d, a): 'Door_%s2.Detail' % d for d in ('L', 'R') for a in ('Hard', 'Leather')})
    c.info.update(eye=[CX, .440, .080], old=[], old_wheel=None, merge=mg, ref=['Body_Grille_p1', 'Body_Grille_p2', 'Body_Paint_p1', 'Body_Paint_p2', 'Body_Paint_p4', 'Body_Trim', 'Body_Trim_Gloss'], views=views()); return c

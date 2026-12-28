"""What all pieces of the lexis_lx570 inside share: colours, middle lines, small helpers. Metres, X right, Y up, Z back. The driver sits at X < 0."""
import sys
from kit import *
from car import comps
_B = sys.modules.get('__main__')                                                             # moving pieces the kit has no kind for borrow a material; Pad = the glossy wood of the steering wheel
if hasattr(_B, 'KINDS'):
    _B.KINDS.update(Leather=('CL_CabinLeatherSoft', '../../../build/cabins27/toyoka_supra_mk4/soft', .3), Pad=_B.KINDS['Piano']); [_B.KINDS.setdefault(_k, _B.KINDS[_v]) for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', PaddleL='Metal', PaddleR='Metal').items()]; _B.GAME['Pad'] = 'SteeringWheel_t%d_Rim'
class Both(str):
    """'Detail' for the placer (the part gets the cabin's picture), still a moving piece for the builder; as on lexis_lfa."""
    def __new__(s, too): q = str.__new__(s, 'Detail'); q.too = too; return q
    def __eq__(s, o): return str.__eq__(s, o) is True or o == s.too
    def __ne__(s, o): return not s == o
    __hash__ = str.__hash__
if hasattr(_B, 'kind') and not hasattr(_B, 'kind_lx'): _B.kind_lx = _B.kind; _B.kind = lambda p: Both('Pad') if p == 'Pad' else _B.kind_lx(p)
import ct9a as E
from ct9a import facing, rays, lay, thin, line
from nisun_gtr import ribbon, res, Lay
ID = 'lexis_lx570'
BLK, TOP, SOFT, LOW, HOLE = (45, 43, 41), (62, 60, 57), (37, 35, 33), (28, 27, 26), (9, 8, 8)
RED, RED2 = (157, 53, 36), (130, 43, 29)                                                     # warm brick red leather, smooth
ROOF, ROOF2, CARPET, WHITE_ = (208, 201, 191), (194, 187, 177), (28, 27, 26), (224, 226, 226)
WOOD = (40, 24, 20)
CX, SX = -.385, .395                                                                         # the driver's middle; the middle of the front seats
PQ = dict(perf=A(.004, .004), wood=A(.100, .040), skr=A(.010, .010), skb=A(.010, .010))              # how often a picture repeats; each picture is longer than that by a whole cell of the net
_tiled = E.tiled
def tiled(c, look, st):
    if look not in PQ: return _tiled(c, look, st)
    u, S = c.sheet.uv[look], A(*c.sheet.size_m[look]); st = st-np.floor(st.min(1)/PQ[look]+1e-6)[:, None]*PQ[look]; return A(u[0], u[1])+np.clip(st/S, .002, .998)*A(u[2]-u[0], u[3]-u[1])
E.tiled = tiled
LOOKS = dict(R=('Leather', RED), r=('Leather', RED2), P=('Detail', 'perf'), k=('Leather', (62, 18, 14)), B=('Leather', BLK), T=('Leather', TOP), S=('Leather', SOFT), L=('Leather', LOW), W=('Detail', 'wood'), g=('Detail', ('sw', 'gloss')), s=('Detail', ('sw', 'satin')), o=('Leather', (13, 12, 11)), f=('Detail', 'skr'), b=('Detail', ('sw', 'dark')), d=('Detail', ('sw', 'dark')))

def on(c, name, g, box):
    """Lays a picture on a shape by its local x, y; box = (x0, y0, x1, y1)."""
    u = c.sheet.uv[name]; V = g[0]; return V, g[1], np.stack([u[0]+(V[:, 0]-box[0])/(box[2]-box[0])*(u[2]-u[0]), u[1]+(V[:, 1]-box[1])/(box[3]-box[1])*(u[3]-u[1])], 1)
def sect(P, x): P = np.asarray(P, float); return np.stack([np.full(len(P), x), P[:, 1], P[:, 0]], -1)
sq = lambda v, k: np.sign(v)*np.abs(v)**k
def net(c, P, let, D, st=None, crease=60, part=None):
    """A net of one material, turned so that it looks towards D. let = a letter of LOOKS or one per cell; the wood's grain runs along the first way of st."""
    P = np.asarray(P, float); m, n = P.shape[:2]; g = grid(P); f = facing(g, D)
    if f is not g and f[1] is not g[1]: P = P[:, ::-1]; st = None if st is None else np.asarray(st)[:, ::-1]; let = let if isinstance(let, str) else np.asarray(let)[:, ::-1]
    mat = np.full((m-1, n-1), let) if isinstance(let, str) else np.asarray(let); L = LOOKS if part is None else {k: (part+'.'+a, b) for k, (a, b) in LOOKS.items()}
    E.quilt(c, P, mat, L, None, crease, P[..., [0, 1]] if st is None else st)
def rim(o, w=.005, h=.0040): return loft([ring3(inset(o, -w), -.002), ring3(inset(o, -w*.8), h*.8), ring3(inset(o, -w*.35), h), ring3(o, h*.8), ring3(o, 0)])
def picture_keys(c, name, f, w, h, keys, lift, part='Detail', d=.0040):
    """Keys cut out of a picture (mm from its upper left corner) that stand forward of it."""
    u0, v0, u1, v1 = c.sheet.uv[name]; mw, mh = w*1000, h*1000
    for x, y, a, b in keys: q = (u0+x/mw*(u1-u0), v1-(y+b)/mh*(v1-v0), u0+(x+a)/mw*(u1-u0), v1-y/mh*(v1-v0)); c.add(part, shift(key(a/1000, b/1000, d, .0008, q), (x+a/2)/1000-w/2, h/2-(y+b/2)/1000, lift), fr=f, keep=True)
def seam(c, s, P, way, name='seamb', w=.0085, step=.03, part='Detail', gap=.0036):
    """Thread along a line, laid on the surface s (a Lay) in direction way."""
    Q, N = s(P, way, .02)
    if len(Q) > 1: ribbon(c, part, Q, N, name, w, gap, step); c.L[-1]['tag'] = 'sew'             # threads throw no shade: run.py leaves them out, else each corner under one gets a dark smudge
    else: print('  no surface under a seam', name, np.round(P[0], 3))

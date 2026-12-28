"""Inside of bentz_cls63s: a 2013 four-door coupe, left-hand drive, black and red leather, carbon band. python build/cabins27/bentz_cls63s/run.py bentz_cls63s --side left
Pieces: bentz_cls63s_pics, _dash, _wheel, _console, _seats, _doors, _shell. Real photos and sizes: City Legends/Cars against the real ones/inside bentz_cls63s.md"""
import sys
_B = sys.modules.get('__main__')                                                             # moving pieces the kit has no kind for: they borrow a material
if hasattr(_B, 'KINDS'):
    for _k, _v in dict(StalkTurn='Hard', PaddleL='Metal', PaddleR='Metal').items(): _B.KINDS.setdefault(_k, _B.KINDS[_v])
from bentz_cls63s_shell import *
import bentz_cls63s_mats as MT
MT.hook(_B)
from bentz_cls63s_mats import thin
ID = 'bentz_cls63s'
def views():
    H = ['Paint', 'Trim', 'JambCover', 'Cover', 'band']; W = ['Wheel', 'Pad', 'Stalk']; e = CX
    return dict(eye=dict(eye=[e, .42, .06], at=[e+.10, .05, -.60], fov=74), pov=dict(eye=[0, .42, .38], at=[0, -.046, -.62], fov=62), dash=dict(eye=[0, .42, .28], at=[0, .02, -.60], fov=72), dials=dict(eye=[e, .30, -.22], at=[e, .150, -.66], fov=50), stack=dict(eye=[-.05, .28, -.04], at=[.0, .03, -.56], fov=50), console=dict(eye=[-.20, .22, -.02], at=[0, -.17, -.26], fov=54), wheel=dict(eye=[e, .28, .06], at=[e, .10, -.44], fov=48),
        side=dict(eye=[.95, .40, .12], at=[-.10, .02, -.50], fov=62, hide=['Door_R.', 'DR__']), seatL=dict(eye=[-1.45, .42, -.45], at=[-.25, -.02, .16], fov=46, hide=['Door_L.', 'DL__']), seatR=dict(eye=[1.45, .42, -.45], at=[.25, -.02, .16], fov=46, hide=['Door_R.', 'DR__']), between=dict(eye=[.05, .42, .95], at=[0, .06, -.60], fov=70), rear=dict(eye=[0, .44, .30], at=[0, -.02, 1.10], fov=78), rearL=dict(eye=[-1.55, .42, .30], at=[-.1, -.02, .98], fov=48, hide=['Door_L2.', 'DL2__']), rearR=dict(eye=[1.45, .40, .40], at=[-.1, .06, .80], fov=58, hide=['Door_R2.', 'DR2__']),
        doorL=dict(eye=[.10, .26, -.02], at=[-.75, -.02, -.36], fov=58), doorR=dict(eye=[-.20, .30, -.10], at=[.75, -.02, -.30], fov=62), doorR2=dict(eye=[-.25, .30, .62], at=[.75, -.02, .58], fov=62), feet=dict(eye=[e, .02, -.24], at=[e+.03, -.40, -.80], fov=64, hide=W), roof=dict(eye=[0, .10, .60], at=[0, .60, -.30], fov=74), glove=dict(eye=[.25, .30, .05], at=[.45, .04, -.60], fov=56), tunnel=dict(eye=[-.30, .22, .42], at=[0, -.28, .62], fov=70), outF=dict(eye=[-1.4, 1.0, -2.6], at=[0, .05, 0], fov=38), outL=dict(eye=[-2.7, .55, .1], at=[0, .05, .1], fov=40), outR=dict(eye=[2.2, .7, 2.6], at=[0, .15, .6], fov=38))
def build(car, side=1):
    c = Cabin(ID, 1, pictures(Sheet())); leather(c); band(c); lower(c); cluster(c); column(c); wheel(c); feet(c); console(c)
    for s in (-1, 1): frontseat(c, s)
    rearseats(c); shell(c, car)
    for s in (-1, 1): frontdoor(c, car, s); reardoor(c, car, s)
    for l in c.L:
        if 'seats' in str(l['src']) or (str(l['src']).startswith('ct9a.py') and l['part'] in ('Leather', 'Detail')): l['tol'] = .0018 if l['p'][..., 2].mean() < .6 else .0031
        if l['part'].startswith('Door') and l.get('look') in ('redl', 'blkl'): l['tol'] = .0017
        if l['tag'] == 'fine': l['tol'] = .0002
    thin(c); mg = dict(Hard='Leather', Carpet='Suede'); mg.update({'Door_%s.Hard' % d: 'Door_%s.Leather' % d for d in ('L', 'R', 'L2', 'R2')})
    c.info.update(eye=[CX, .42, .06], old=[], old_wheel=None, merge=mg, ref=['Body_Chrome', 'Body_Trim', 'Body_Trim2', 'Body_Dark', 'SeeThrough_Window'], views=views()); return c

"""Lexis LX570 (the big off-roader of 2016-2021, driver on the LEFT): the inside in Cabernet red and black with dark striped wood, light warm-grey roof.
Studied 28 Dec 2026 from magazine photos of one car (links in the vault note "inside lexis_lx570"). Metres. Drawn as the car really is, driver at X < 0: build it with --side left.
Pieces: _base (colours), _pics and _pics2 (the picture), _dash, _wheel (dials, column, wheel), _console (and feet), _seats, _doors, _shell and _shell2."""
from lexis_lx570_base import *
from lexis_lx570_pics2 import pictures
from lexis_lx570_dash import dash
from lexis_lx570_wheel import hood, column, wheel
from lexis_lx570_console import console, feet
from lexis_lx570_seats import frontseat, rearbench, folded
from lexis_lx570_doors import door, reardoor
from lexis_lx570_shell import shell
def views():
    W = ['Wheel', 'Pad', 'Stalk', 'Paddle']; NR, NL = ['Door_R.', 'DR__'], ['Door_L.', 'DL__']
    return dict(eye=dict(eye=[CX, .585, .05], at=[CX+.10, .15, -.60], fov=74), pov=dict(eye=[CX, .56, .20], at=[-.20, .02, -.55], fov=72), dash=dict(eye=[0, .53, .40], at=[0, .10, -.60], fov=82), dials=dict(eye=[CX, .40, -.18], at=[CX, .205, -.60], fov=46), stack=dict(eye=[-.05, .36, .02], at=[0, .06, -.50], fov=50), console=dict(eye=[0, .42, -.02], at=[0, -.12, -.20], fov=50), wheel=dict(eye=[CX+.10, .36, .02], at=[CX, .14, -.42], fov=48), clock=dict(eye=[-.10, .24, -.26], at=[0, .12, -.52], fov=50),
        side=dict(eye=[.62, .46, .16], at=[-.10, .0, -.42], fov=72, hide=NR), seatR=dict(eye=[1.05, .42, -.52], at=[.18, .10, .12], fov=66, hide=NR), seatL=dict(eye=[-1.55, .62, -.55], at=[-.20, .02, .10], fov=46, hide=NL), rearR=dict(eye=[1.10, .56, .36], at=[-.05, .10, .98], fov=66, hide=['Door_R2.', 'DR2__']), dialsN=dict(eye=[CX, .33, -.24], at=[CX, .205, -.60], fov=54, hide=W), between=dict(eye=[.0, .52, .86], at=[0, .22, -.60], fov=74), rear=dict(eye=[0, .62, .02], at=[0, .02, 1.10], fov=76), rearL=dict(eye=[-1.25, .50, .48], at=[.1, .0, 1.02], fov=62, hide=['Door_L2.', 'DL2__']), boot=dict(eye=[0, .55, 3.15], at=[0, .10, 1.2], fov=48, hide=['src', 'Paint_p3', 'Trim', 'Window', 'Glass', 'Lamp', 'band']),
        doorL=dict(eye=[.20, .32, -.10], at=[-.70, .06, -.30], fov=64), doorR=dict(eye=[-.20, .32, -.10], at=[.70, .06, -.30], fov=64), doorR2=dict(eye=[-.25, .34, .55], at=[.70, .02, .60], fov=62), feet=dict(eye=[CX, .02, -.20], at=[CX+.03, -.36, -.76], fov=64, hide=W), roof=dict(eye=[0, .25, .75], at=[0, .80, -.40], fov=74), outF=dict(eye=[-1.4, 1.1, -2.6], at=[0, .2, 0], fov=38), outL=dict(eye=[-2.7, .75, .1], at=[0, .15, .3], fov=44), outR=dict(eye=[2.2, .8, 2.9], at=[0, .3, .8], fov=38))
def build(car, side=1):
    for q in (car.P, car.N, car.UV):                                                          # the outside's own door rubbers count as trim: no second rubber skin right on top of them
        if 'Body_Seal' in q: q['Body_TrimSeal'] = q.pop('Body_Seal')
    c = Cabin(ID, 1, pictures(Sheet())); dash(c); hood(c); column(c); console(c); feet(c); wheel(c)
    for s in (-1, 1): frontseat(c, s)
    rearbench(c); folded(c); shell(c, car)
    for s in (-1, 1): door(c, car, s); reardoor(c, car, s)
    raw = c.raw
    def posts(part, p, col, crease=42, tag='', n=None):
        """The black rubber skin stays off the painted door posts below the windows: it came out in splinters there, and the real posts are painted too."""
        if tag == 'seal' and not part.startswith('Door'): p = np.asarray(p, float); p = p[~((p[..., 1].max(1) < .275) & (np.abs(p[..., 0]).min(1) > .60))]
        return raw(part, p, col, crease, tag, n) if len(p) else c
    c.raw = posts
    thin(c); mg = dict(Hard='Leather', Suede='Carpet'); mg.update({'Door_%s.%s' % (d, a): 'Door_%s.%s' % (d, 'Leather' if '2' not in d else 'Detail') for d in ('L', 'R') for a in ('Hard',)})
    c.info.update(eye=[CX, .585, .050], old=[], old_wheel=None, merge=mg, ref=[k for k in ('Body_Grille', 'Body_Paint_p1', 'Body_Paint_p2', 'Body_Paint_p3', 'Body_Trim_p1', 'Body_Trim_p2', 'Body_Trim_p3', 'SeeThrough_Lens') if k in {q[0] for q in car.studio}], views=views()); return c

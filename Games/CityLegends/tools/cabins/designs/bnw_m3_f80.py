"""BNW M3 saloon F80 (2014-18, 6-speed manual, driver on the LEFT), black leather, light grey thread, dark carbon. Real car: photos in build/cabins27/bnw_m3_f80/real, links in the vault note.
python build/cabins27/bnw_m3_f80/build_here.py bnw_m3_f80 --side left ...   Dash, wheel, console and front seats are the coupe's (bnw_f8x*.py), 16 mm lower as in the body.
Here: _look (colours, tiles), _body (roof, pillars, floor, sills), _doors (four doors), _rear (bench, belts, vents, seat backs)."""
from bnw_f8x import *
from bnw_m3_f80_look import *
from bnw_f8x_dash import dash
from bnw_f8x_wheel import wheel, pedals
from bnw_f8x_console import console
from bnw_f8x_seat import seat
from bnw_m3_f80_body import nose, roof, rail, bpillar, cpillar, floor
from bnw_m3_f80_doors import door
from bnw_m3_f80_rear import bench, belts, rearvents, seatback
import bnw_f8x
_few = bnw_f8x.fewer; bnw_f8x.fewer = lambda P, tol=.0014: _few(P, max(tol, .0020))       # threads with fewer corners: four doors must fit into the same 45,000 triangles
ID = 'bnw_m3_f80'; DY = -.016
def views():
    H = ['Paint', 'Trim', 'Window', 'Cover', 'Rubber', 'Carbon']; R = ['DR_', 'DR2', 'Door_R']; L = ['DL_', 'DL2', 'Door_L']
    return dict(eye=dict(eye=EYE.tolist(), down=16, fov=62), dash=dict(eye=[.03, .345, .30], down=11, fov=74), dashR=dict(eye=[.52, .42, .12], at=[-.12, .02, -.55], fov=66), wheel=dict(eye=[CX, .32, .05], at=[CX, .125, -.45], fov=66), console=dict(eye=[0, .43, -.02], at=[.01, -.13, -.30], fov=52),
        seatL=dict(eye=[-1.10, .46, -.42], at=[-.25, .06, .16], fov=56, hide=H+L), doorsR=dict(eye=[-.10, .22, .10], at=[.75, .0, .10], fov=92, only=['DR', 'Door_R']), doorFR=dict(eye=[-.45, .20, -.32], at=[.75, -.01, -.34], fov=56, only=['DR_', 'Door_R.', 'Door_R_']), doorRR=dict(eye=[-.45, .20, .72], at=[.75, -.03, .72], fov=52, only=['DR2', 'Door_R2']),
        rearL=dict(eye=[-1.15, .52, .66], at=[.10, -.03, .52], fov=66, hide=H+L), bench=dict(eye=[-.98, .62, .55], at=[.20, -.05, .92], fov=60, hide=H+L), back=dict(eye=[0, .42, .28], at=[0, .05, 1.10], fov=82), rearseat=dict(eye=[.36, .42, .92], down=14, fov=78), r10=dict(eye=[-1.22, .52, 1.12], at=[.30, .02, .40], fov=62, hide=H+L), v9=dict(eye=[-1.05, .46, -.02], at=[-.02, -.02, -.52], fov=64, hide=H+L), roof=dict(eye=[0, .12, 1.0], at=[0, .52, .0], fov=88), top=dict(eye=[0, 2.6, .2], at=[0, 0, .2001], fov=52, hide=H+['Suede']))
def build(car, side=1):
    c = Cabin(ID, 1, calm(pictures(Sheet(), more))); c.taken = {}
    with moved(c, 0, DY, 0): dash(c)
    nose(c, car)
    with moved(c, 0, DY, 0): wheel(c); pedals(c); console(c)
    c.L = [l for l in c.L if not ('console.py' in l['src'] and l['p'][..., 2].min() > .29)]   # the coupe's plain rear vent plate: the saloon gets its own
    rearvents(c)
    with moved(c, 0, DY+.006, 0): seat(c, -1); seat(c, 1)
    seatback(c); black(c); isd = lambda l, a, b: 'bnw_f8x' in l['src'] and l['part'] == a and l['p'][..., 1].min() > b
    paint(c, lambda l: isd(l, 'Leather', .12) and l['p'][..., 2].max() < -.5 and np.ptp(l['p'][..., 0]) > 1, SOF, 'Hard')      # the dash's soft top
    paint(c, lambda l: isd(l, 'Leather', -.3) and l['p'][..., 2].max() < -.5 and l['p'][..., 0].min() > .1 and l['p'][..., 1].max() < .09, HAR, 'Hard')      # glove box
    rail(c, car); roof(c, car); bpillar(c); cpillar(c, car); floor(c); bench(c); belts(c); [door(c, s, k) for s in (-1, 1) for k in 'FR']
    for l in c.L:                                                                            # the dash's underside clears the body's black footrest box
        q = l['p'].reshape(-1, 3)
        if l['part'] == 'Hard' and q[:, 2].min() < -1.03 and -.18 < q[:, 1].min() < -.17: l['p'] = l['p'].copy(); w = l['p'][..., 1]; w[l['p'][..., 2] < -.70] = np.maximum(w[l['p'][..., 2] < -.70], -.1675)
    slim(c, .0008); [l.update(whole=1) for l in c.L if l['part'] == 'Wheel']; slim(c, .0021); finish_look(c)
    mg = {'Carpet': 'Suede', **{'Door_%s%s.%s' % (d, n, k): 'Door_%s%s.Detail' % (d, n) for d in 'LR' for n in ('', '2') for k in ('Hard', 'Leather', 'Suede')}}
    c.info.update(eye=EYE.tolist(), views=views(), merge=mg, old=[], old_wheel=None, ref=['Body_Chrome', 'Body_Grille', 'Body_Carbon', 'Body_Trim', 'SeeThrough_Window', 'Body_Exhaust'])
    return c

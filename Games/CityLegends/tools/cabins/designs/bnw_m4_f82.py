"""BNW M4 coupe F82 (2014-16, 6-speed manual, driver on the LEFT), black and orange-red. Real car studied: photos in build/cabins27/bnw_m4_f82/real, links in the vault note.
python tools/cabins/build.py bnw_m4_f82 --side left ...   Shared with the four-door M3 F80: bnw_f8x*.py. Here: doors, rear seats, roof, floor."""
from bnw_f8x import *
from car import comps
from bnw_f8x_dash import dash
from bnw_f8x_wheel import wheel, pedals
from bnw_f8x_console import console
from bnw_f8x_seat import seat
from bnw_m4_f82_body import roof, pillars, floor, tunnel, quarter, rear, belts
from bnw_m4_f82_doors import door
ID = 'bnw_m4_f82'
def views():
    H = ['Paint', 'Trim', 'Window', 'Cover']
    return dict(eye=dict(eye=EYE.tolist(), down=16, fov=62), b9=dict(eye=[.03, .345, .30], down=11, fov=74), b10=dict(eye=[.42, .46, .10], at=[-.12, .02, -.55], fov=66), b15=dict(eye=[CX, .32, .05], at=[CX, .135, -.45], fov=66), b12=dict(eye=[0, .43, -.02], at=[.01, -.12, -.30], fov=52), b11=dict(eye=[-1.05, .50, -.30], at=[-.20, -.02, .10], fov=58, hide=H+['DL', 'Door_L']), b13=dict(eye=[1.15, .55, .05], at=[.05, .0, -.08], fov=62, hide=H+['DR', 'Door_R']), b14=dict(eye=[0, .42, .30], at=[0, .06, 1.10], fov=80), c16=dict(eye=[.12, .16, -.10], at=[-.75, .0, -.20], fov=70, only=['DL__', 'Door_L']), sh=dict(eye=[1.0, .45, .55], at=[.35, .05, .15], fov=50, hide=H+['DR', 'Door_R', 'Suede']), bk=dict(eye=[0, .45, 1.05], at=[0, .05, .1], fov=70), top=dict(eye=[0, 2.6, .1], at=[0, 0, .1001], fov=46, hide=H+['Suede']))
def build(car, side=1):
    c = Cabin(ID, 1, pictures(Sheet())); c.taken = {}; dash(c); wheel(c); pedals(c); console(c); seat(c, -1); seat(c, 1)
    roof(c, car); pillars(c); floor(c); tunnel(c); quarter(c); rear(c); belts(c); [door(c, car, s) for s in (-1, 1)]
    g = car.P['SeeThrough_Window']; l = comps(g); [c.glass_band(g[l == i], .012, side=.010) for i in range(l.max()+1) if (l == i).sum() > 100]
    b = c.L[-1] if c.L[-1]['p'][..., 2].max() > 1 else c.L[-2]; k = (b['p'][..., 2].max(1) < 1.72) & (b['p'][..., 1].min(1) > .385); [b.__setitem__(q, b[q][k]) for q in ('p', 'n', 'c', 'uv')]
    P = car.P['Body_Carbon']; l = comps(P); k = np.ones(len(P), bool)                         # two carbon strips of the old inside lie in the car's outer shell: they go (box in the note)
    for i in np.unique(l): q = P[l == i].reshape(-1, 3); k[l == i] = not (q[:, 2].min() > -.70 and q[:, 2].max() < 0 and q[:, 1].max() < .30)
    for t in (car.P, car.N, car.UV): t['Body_Carbon'] = t['Body_Carbon'][k]
    slim(c); thin_backs()
    c.info.update(eye=EYE.tolist(), views=views(), merge=MERGE, cover=['Body_JambCover'], ref=['Body_Chrome', 'Body_Grille', 'SeeThrough_Window', 'Body_Exhaust', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Red'], old=['Body_Cabin', 'Body_CabinCarbon', 'Body_CabinTile', 'Body_ScreenLit', 'SteeringWheel_t21'])
    return c

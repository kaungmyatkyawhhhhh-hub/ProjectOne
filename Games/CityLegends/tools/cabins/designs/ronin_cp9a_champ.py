"""Ronin CP9A, the champion's edition (2000, five-speed manual, driver on the right): the inside of ronin_cp9a.py with the real differences: red woven middles between dark suede sides, black dials with red numbers, red thread.
Its body is another model than the sister's: a hair wider, the screens 2 cm further back, so the shell is moved into it. Notes: "City Legends/Cars against the real ones/inside ronin_cp9a_champ.md"."""
import numpy as np
import ronin_cp9a as T
ID = 'ronin_cp9a_champ'
def move(p): return np.stack([p[..., 0]*1.018, p[..., 1]+.006, p[..., 2]+.012], -1)
O = dict(T.CHAMP, fits=lambda p, part: fits(p, part), ref=['Body_Paint_p1', 'Body_Paint_p2', 'Body_Trim', 'Body_TrimMisc', 'SeeThrough_Window'], old=['Body_Cabin', 'Body_CabinFabric', 'Body_CabinGrille', 'Body_CabinRear', 'Body_CabinTrim', 'SteeringWheel_t29', 'SteeringWheel_t29.001', 'SteeringWheel_t29.002', 'Body_CabinCloth', 'Body_CabinDetail'])
def fits(p, part):
    """The front half of the door card comes in towards the driver: this body keeps a black sheet inside each door, and the sister's card would lie behind it there."""
    s, (y, z) = np.sign(p[..., 0]), (p[..., 1], p[..., 2])
    if part.startswith(('Door_R2.', 'Door_L2.')): d = np.interp(z, [.55, .85], [.007, 0])+.010*np.interp(y, [-.30, -.14], [1, 0])*np.interp(z, [.65, .80], [1, 0])
    else: up = np.interp(y, [-.11, -.05], [0, 1])*np.interp(y, [.175, .205], [1, 0]); d = up*np.interp(z, [-.50, -.33, -.15, 0], [.040, .028, .008, 0])+(1-up)*np.interp(z, [-.64, -.42], [.029, .002])*np.interp(y, [.175, .205], [1, 0])
    return np.stack([p[..., 0]-s*d, y, z], -1)
BOX = np.array([[1.807, .493, 1.027], [2.364, .840, 2.411]])/3                                   # x to either side, y, z to the front; the same box as in the repair row
LUMP = np.array([[[-.810, .095, -.660], [-.650, .202, -.440]], [[-.658, .160, -.620], [-.647, .220, -.550]]])       # a crumpled flap of paint on the LEFT hinge post only (the right one is smooth): it stuck into the open door, in front of the dash
def stray(car):
    """A strip of the body's painted door frame hangs across each front door opening, 24 cm long, above the door card (the old inside had it too). It leaves the body: tools/cars/carfix/sides row in the note."""
    for k in ('Body_Paint_p2', 'Body_JambCover'):
        p = np.abs(car.P[k]*[1, 1, -1])*np.sign(car.P[k]*[0, 1, -1]+[1, 0, 0]); q = ((p.min(1) > BOX[0]) & (p.max(1) < BOX[1])).all(1)
        if 'Jamb' in k: m = p.mean(1); q |= (m[:, 0] > .59) & (m[:, 0] < .70) & (m[:, 1] > .09) & (m[:, 1] < .28) & (m[:, 2] > .33) & (m[:, 2] < .66)          # its black back goes with the new inside, further down too
        for lo, hi in LUMP: w = ((car.P[k] > lo) & (car.P[k] < hi)).all((1, 2)); print('  flap', k, w.sum()); q |= w
        print('  stray strip', k, q.sum())
        for d in (car.P, car.N, car.UV): d[k] = d[k][~q]
def build(car, side=1): stray(car); return T.make(car, side, O, move=move)

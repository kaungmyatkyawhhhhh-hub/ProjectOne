"""Ronin CP9A, the champion's edition (2000, five-speed manual, driver on the right): the inside of ronin_cp9a.py with the real differences: red woven middles between dark suede sides, black dials with red numbers, red thread.
Its body is another model than the sister's: a hair wider, the screens 2 cm further back, so the shell is moved into it. Notes: "City Legends/Cars against the real ones/inside ronin_cp9a_champ.md"."""
import numpy as np
import ronin_cp9a as T
ID = 'ronin_cp9a_champ'
def move(p): return np.stack([p[..., 0]*1.018, p[..., 1]+.006, p[..., 2]+.012], -1)
O = dict(T.CHAMP, ref=['Body_Paint_p1', 'Body_Paint_p2', 'Body_Trim', 'Body_TrimMisc', 'SeeThrough_Window'], old=['Body_Cabin', 'Body_CabinFabric', 'Body_CabinGrille', 'Body_CabinRear', 'Body_CabinTrim', 'SteeringWheel_t29', 'SteeringWheel_t29.001', 'SteeringWheel_t29.002'])
def build(car, side=1): return T.make(car, side, O, move=move)

"""Not a car: the kit's pieces that the first car does not use, standing in a row, to look at.  python build.py kit_test --fast --peek a,b"""
from kit import *
from designs import chaser
ID = 'toyoka_chaser'
def build(car, side=1):
    c = Cabin(ID, side, chaser.pictures(Sheet())); V, L = chaser.VELOUR, (38, 39, 42)
    for i, st in enumerate(('normal', 'sporty', 'bucket')): seat(c, ((i-1)*.62, 0, 0), style=st, col=V, insert=.62)
    for i, (n, g, d) in enumerate(((3, .0155, .03), (4, .0155, .03), (3, .011, .06))): steering(c, Fr.look(((i-1)*.5, .1, -1.2), (0, .3, .95)), R=.187, grip=g, spokes=n, dish=d, part='Wheel')
    gear_auto(c, Fr.look((-.95, .1, -1.0), (0, 1, .1), (0, 0, -1))); gear_manual(c, Fr.look((.95, .1, -1.0), (0, 1, .1), (0, 0, -1))); vent(c, Fr.look((-.95, .35, -1.0), (0, 0, 1)), .16, .07); knob(c, Fr.look((.95, .35, -1.0), (0, 0, 1)))
    c.info = dict(cover=[], merge={}, tilt=18, eye=[0, .5, -.6], ref=[], old=[], needles={}, scales={}, views=dict(a=dict(eye=[.3, .75, -1.9], at=[0, .15, .1], fov=70, only=['Suede', 'Hard', 'Detail', 'Leather', 'Metal']), b=dict(eye=[0, .55, .1], at=[0, .12, -1.2], fov=82, only=['Wheel', 'GearLever', 'Hard', 'Detail', 'Metal', 'Leather'])))
    return c

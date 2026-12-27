"""Aventador SVJ 63 Roadster (matt grey with red lines, the car we have): the SVJ's own wheel in satin titanium grey with a red
nut. Proof: commons.wikimedia.org File:Lamborghini_Aventador_SVJ63_Roadster.jpg (build/wheels3/ref/Enf834x63_car.jpg). The black
wheel with the black nut belongs to the white SVJ 63 coupe."""

import importlib.util
import os

import wheelkit

_s = importlib.util.spec_from_file_location("enf834x_drawing", os.path.join(os.path.dirname(os.path.abspath(wheelkit.__file__)), "designs", "enf834x.py"))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)

INFO = dict(
    _m.INFO,
    name="Enf834x63",
    cars=["lambrini_svj63"],
    turn=10.5,
    photo="Enf834x63",
    paint=((82, 83, 87), 0.5, 0.33),
    bolt_rgb=(196, 20, 26),
    cap_rgb=(18, 18, 20),
)
build = _m.build  # (it takes the angle from the wheel, so the other turn is enough)

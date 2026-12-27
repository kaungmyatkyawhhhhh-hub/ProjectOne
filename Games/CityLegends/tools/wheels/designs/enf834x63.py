"""Aventador SVJ 63: the SVJ's own wheel (same drawing, compared on uncrate.com .../lamborghini-svj-63-4.jpg and caricos.com 2020
SVJ 63 Roadster no. 3: seven stems, same fork, same nut). Only the colours differ: satin titanium grey, red nut, black cap."""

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
    paint=((74, 74, 77), 0.45, 0.32),
    bolt_rgb=(178, 24, 18),
    cap_rgb=(18, 18, 20),
)
build = _m.build

"""BMW M3 (F80): 19 inch style 437M, the same wheel as on the M4 (shape: bnwtwin10.py), checked against a photographed F80:
https://commons.wikimedia.org (2016 M3 F80, front wheel nearly side-on; title in the note 'outside bnw_m3_f80.md'). Black with grey cut faces, dark bolts."""
from designs import bnwtwin10 as base

INFO = dict(base.INFO, name="BnwM3F80", cars=["bnw_m3_f80"], turn=269.0, valve=-55, photo="bnw_m3_f80",
            tyre_front=(0.255, 0.661, 0.78), tyre_rear=(0.275, 0.675, 0.77), bright=((206, 208, 212), 0.88, 0.27), bolt_rgb=(66, 67, 70),
            brakes=(("D", "4A", 0.80), ("D", "4A", 0.78)))
build = base.build

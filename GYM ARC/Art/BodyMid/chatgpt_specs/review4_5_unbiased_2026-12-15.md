# Unbiased reviews 4 + 5 - 15 Dec (target now 8/10, owner "try 8/10")
R4 (gen_e6/load_e6, r16/review4_*): https://chatgpt.com/c/6b20b588-3e94-83ec-95d9-be35fcca86e8 -> 7.0 (early 7.5, mid 7.0, late 6.5). Shoulder overshot into a helmet; rows still stacked.
R5 (gen_e7/load_e7, run_e7.sh r5a, r16/review5_*): https://chatgpt.com/c/6b20b68c-26f8-83ec-a561-ba1d4f406882 -> 8.0 (early 8.5, mid 8.3, late 7.6). PASSED, arm frozen.
R5 changes: rotations x1.7 (cap 25 deg), patches taller x1.15 / narrower x0.95 (interlock), edge noise /2, shoulder crown lower + less overhang running down into the upper arm, forearm longer toward the wrist.
Left for a later polish pass (not needed for 8): shoulder +15-20% and rounder sweep, forearm +12% width, smaller gaps where 3 masses meet, rounder lower lips, wrist tips shorter, ~95% box cover at s7 top/rear/bottom.
FINAL ARM = r16/gen_e7.py + e7_spec.json + load_e7.py (stage K: 5 .35, 6 .68, 7 1.0). Same method for torso/legs.

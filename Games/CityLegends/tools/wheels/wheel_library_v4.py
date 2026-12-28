"""Wheel maker v3 with three changes for the four dealership cars (28 Dec 2026); v3 itself is untouched.
    blender -b --factory-startup -t 2 --python tools/wheels/wheel_library_v4.py -- build/wheels4 <designs> [quick] [plain]     (run by build_wheels4.py)
1. tall tyres: the rim's share of the tyre is the design's own (0.62 to 0.83), not only 0.78 / 0.80 / 0.82 -> R2_Tyre66 .. in <Name>_wheel.glb
2. the finished brakes (brakes3: R2_Disc3P/D/C, R2_Cal6A/4A/1A) at the car's own disc size: INFO brakes=(front, rear) = (disc, caliper, share of the rim's radius)
3. output in build/wheels4/<car>/: <Name>.glb = the kit pieces (front + D), <Name>_wheel.glb = one whole front and one whole rear wheel"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
src = open(os.path.join(HERE, 'wheel_library_v3.py'), encoding='utf8').read()
def sub(a, b, n=1):
    global src
    assert src.count(a) >= 1, 'v3 changed, not found: ' + a[:60]
    src = src.replace(a, b) if n == 0 else src.replace(a, b, n)
sub('TYRE_K = {"78": 0.78, "80": 0.80, "82": 0.82}', 'TYRE_K = {}\nfor _n in NAMES.split(","):\n    for _t in ("tyre_front", "tyre_rear"):\n        _k = __import__("importlib").import_module("designs." + _n.lower()).INFO[_t][2]\n        TYRE_K["%02d" % round(_k * 100)] = _k')
sub('    out = os.path.join(OUT, name)\n', '    out = os.path.join(OUT, info["cars"][0])\n')
sub('"build", "wheels3", "ref"', '"build", "wheels4", "ref"')
sub('shared_scene(os.path.join(OUT, "tyre3"))', 'shared_scene(os.path.join(HERE, "..", "..", "build", "wheels3", "tyre3"))')
# the brakes: a dict entry that set_size picks for front or rear
sub('    return "R2_Tyre" + key\n', '    use_brakes(info, rear)\n    return "R2_Tyre" + key\n')
sub('    export(pre + ".glb", True)', '    whole_wheels(info, objs, pre, show, only, face_mat)\n    if "plain" in argv:\n        export(pre + "_plain.glb", True)')
sub('    export(pre + "_look.glb", False)', '    export(pre + ".glb", False)')
sub('    for o in objs.values():\n        o.scale = (1, 1, 1)\n        slivers_keep_normals(o)', '    looks_of_wheel(info, objs, pre, show, only)\n    for o in objs.values():\n        o.scale = (1, 1, 1)\n        slivers_keep_normals(o)')
extra = open(os.path.join(HERE, 'wheel_library_v4_parts.py'), encoding='utf8').read()
sub('shared_scene(os.path.join(HERE', extra + '\n\nshared_scene(os.path.join(HERE')
# long arcs near the rim keep 1.6 times finer points (with v3's even tolerance their bevels looked like a polygon)
import numpy as np, wheelkit as _wk
_old = _wk.thin_out
_ks = open(os.path.join(HERE, 'wheelkit.py'), encoding='utf8').read(); _a = _ks.index('def thin_out'); _b = _ks.index('# ----', _a)
_t = _ks[_a:_b]; assert '        m = int(np.argmax(e))' in _t
exec(_t.replace('        m = int(np.argmax(e))', '        e = e * np.where(np.hypot(Q[i + 1 : j, 0], Q[i + 1 : j, 1]) > 0.9, 1.6, 1.0)\n        m = int(np.argmax(e))'), _wk.__dict__)
# hard grooves: the slope of a triangle is read from its own side of the groove's edge (else the cut faces got light and dark triangles)
_h = _ks[_ks.index('    def height(self, la'):_ks.index('def thin_out')]; _h = _h[: _h.index('\n    # ----') if '\n    # ----' in _h else len(_h)]
_h1 = _h.replace('on_top=None, flat=None)', 'on_top=None, flat=None, rel=None)')
_h1 = _h1.replace('for shape, h, e, soft in la.relief:', 'for _i, (shape, h, e, soft) in enumerate(la.relief):')
_h1 = _h1.replace('            x = x + h / self.sx * (t', '            if rel is not None and not soft:\n                t = np.where(rel[_i] > -e * 0.02, 0.0, np.where(rel[_i] < -e * 0.98, 1.0, -shape(y, z) / e))\n            x = x + h / self.sx * (t')
assert _h1.count('rel[_i]') == 2 and 'rel=None' in _h1 and 'enumerate(la.relief)' in _h1
_g = _ks[_ks.index('def build_face'):_ks.index('def _walls')]
_m = '        gy = (w.height(full, y + h'
assert _g.count(_m) == 1
_g = _g.replace(_m, '        if la.relief:\n            kind["rel"] = [sh(C[:, 0], C[:, 1])[:, None] for sh, _a1, _a2, _a3 in la.relief]\n' + _m)
exec(_g, _wk.__dict__)
import textwrap as _tw
_ns = {}
exec(_tw.dedent(_h1[: _h1.index('return x') + len('return x')] if False else _h1), _wk.__dict__, _ns)
_cls = [c for c in vars(_wk).values() if isinstance(c, type) and 'height' in vars(c) and 'bolts' in vars(c)]
assert len(_cls) == 1; _cls[0].height = _ns['height']
exec(compile(src, 'wheel_library_v3+v4', 'exec'))

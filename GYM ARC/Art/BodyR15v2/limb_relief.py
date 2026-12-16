"""Arm and leg relief drawn as maps around each limb (same method as the torso map): columns = angle around the limb
(-180..180 deg; 0 = front, +90 = OUTER side, 180 = back, -90 = inner side), rows = height t (0 = bottom joint, 1 = top joint).
Values = studs out of the skin at full look (g 1). Plates with soft edges + gaps between them = crisp muscle separations."""
import numpy as np
from scipy import ndimage
NA, NT = 360, 120
A = np.linspace(-180, 180, NA)[None, :].repeat(NT, 0); T = np.linspace(0, 1, NT)[:, None].repeat(NA, 1)
def wrap(a): return (a + 180) % 360 - 180
def plate(a0, a1, t0, t1, amp, peak=.5, soft=.62):
    """muscle belly over angle a0..a1 (may wrap) and height t0..t1; fullest at `peak` of its height, soft rounded edges."""
    ac = wrap((a0 + a1) / 2 if a1 > a0 else (a0 + a1 + 360) / 2); aw = ((a1 - a0) % 360) / 2 * 1.35   # neighbours overlap: they meet in a crease, no bare skin between
    da = np.abs(wrap(A - ac)) / aw; e = (t1 - t0) * .15; u = (T - (t0 - e)) / (t1 - t0 + 2 * e)
    v = np.where(u < peak, (u - peak) / peak, (u - peak) / (1 - peak))  # -1 at the bottom end, 0 at the peak, 1 at the top end
    r = np.sqrt(da ** 2 + v ** 2)                                        # oval outline (rounded belly, tapering to its tendons)
    x = np.clip((1 - r) / soft, 0, 1)
    return amp * x * x * (3 - 2 * x) * (.75 + .25 * np.clip(1 - r, 0, 1))
def build(items):
    M = np.zeros((NT, NA))
    for it in items: M = np.maximum(M, plate(*it))
    return ndimage.gaussian_filter(M, (2.5, 3.0), mode=('nearest', 'wrap')).astype(np.float32)
UPPER_ARM = build([
    (-60, 25, .60, 1.04, .10, .65), (25, 115, .58, 1.04, .14, .60), (115, 200, .60, 1.04, .10, .65),   # front / side (cap) / rear delt
    (-62, 32, .10, .62, .13, .45),                                                                    # biceps (peak)
    (34, 84, .08, .50, .07, .45),                                                                     # brachialis
    (86, 148, .30, .64, .10, .50), (150, 232, .12, .62, .11, .45), (95, 215, .05, .28, .04, .5),      # triceps lateral / long head / horseshoe
])
LOWER_ARM = build([(18, 82, .40, 1.0, .10, .78), (-62, 16, .28, .96, .08, .72), (84, 172, .28, .96, .08, .72)])  # brachioradialis, flexors, extensors
UPPER_LEG = build([
    (-26, 26, .12, .94, .11, .55), (24, 110, .16, .92, .09, .55), (-74, -24, .04, .40, .12, .40),   # rectus, vastus lateralis (smooth sweep), teardrop     # rectus femoris, vastus lateralis (sweep), teardrop
    (-120, -74, .50, .96, .04, .6), (118, 178, .10, .85, .08, .55), (180, 236, .10, .82, .08, .55),  # adductors, hamstrings (biceps femoris / semitendinosus)
])
LOWER_LEG = build([(-172, -118, .42, .92, .11, .62), (118, 174, .46, .90, .10, .62), (8, 52, .30, .92, .04, .6)])  # calf heads (diamond), tibialis
MAPS = {'UpperArm': UPPER_ARM, 'LowerArm': LOWER_ARM, 'UpperLeg': UPPER_LEG, 'LowerLeg': LOWER_LEG}
if __name__ == '__main__':
    from PIL import Image
    rows = []
    for k, m in MAPS.items():
        gy, gx = np.gradient(m[::-1]); rows.append(np.clip(.55 + (-gx + gy) * 18, 0, 1))
    Image.fromarray((np.concatenate(rows, 0) * 255).astype(np.uint8)).resize((720, 960)).save('renders/limb_relief.png')

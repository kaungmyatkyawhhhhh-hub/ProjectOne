"""Every other machine where the body lies or bends. Body frame per pose: root, up (toward the head), out (the chest). Focus = root + 1.5 up the body (+ shift h).
az = degrees from the feet direction on the floor (lying) / from straight behind (bent over). Prints today's free camera (walk-up, zoom 12.5, 18 deg up) and the best new view."""
import numpy as np, itertools
FOV = 70; ASP = (16/9, 19.5/9, 4/3); SC = (.8, 1, 1.2, 1.4); r = np.radians
def tilt(t, up_sign, out_up=1):  # lying: head toward up_sign*z, raised t degrees; out_up -1 = face down
    u = np.array([0, np.sin(r(t)), up_sign * np.cos(r(t))]); o = np.array([0, np.cos(r(t)), -up_sign * np.sin(r(t))]) * out_up; return u, o
L = dict(InclinePress=(tilt(30, -1), 3.2, [0]), Crunch=(tilt(0, -1), 2.35, [0]), LegPress=(tilt(50, -1), 2.0, [0]), LegCurl=(tilt(0, 1, -1), 2.3, [0]), HipThrust=(tilt(0, 1), 1.6, [0, 40]), PushUp=(tilt(20, 1, -1), 2.6, [0]), PlanchePushUp=(tilt(0, 1, -1), 5.0, [0]))
def ndc(p, eye, f, asp):
    z = (f - eye) / np.linalg.norm(f - eye); x = np.cross(z, [0, 1, 0]); x /= np.linalg.norm(x); y = np.cross(x, z); q = p - eye; d = max(q @ z, .3); t = np.tan(r(FOV / 2)); return q @ x / (d * t * asp), q @ y / (d * t)
def run(p, az, el, D, h):
    (u, o), y, sags = L[p]; feet = -u * [1, 0, 1]; feet = feet / np.linalg.norm(feet); side = np.array([1, 0, 0]); bad = 0; m = 9; face = 0
    for s in SC:
        f = np.array([0, y, 0]) + u * (1.5 + (s - 1) + h * s); c = (feet * np.cos(r(az)) + side * np.sin(r(az))) * np.cos(r(el)) + np.array([0, np.sin(r(el)), 0]); eye = f + c * D * (1 + (s - 1) * .8)
        F = np.array([0, y, 0]) + u * 1.55 * s + o * .55 * s; face = max(face, *(abs(v) for v in ndc(F, eye, f, 4/3)))
        for g in sags:
            for k in (.8, 1.15):
                b = np.array([0, y, 0]) + u * .4 * s; hip = b + (-u * np.cos(r(g)) - o * np.sin(r(g))) * (k + .4) * s
                for a in ASP: n = ndc(hip, eye, f, a); m = min(m, max(abs(n[0]), abs(n[1])))
    return m, face
if __name__ == '__main__':
    for p in L:
        t = run(p, 20, 18, 12.5, 0); R = []
        for v in itertools.product((90, 100, 110, 125, 140, 155, 170), (20, 30, 40, 50, 60), (6, 7, 8, 9), (0, .5, 1, 1.5)):
            m, face = run(p, *v)
            if m > .345 and face < .8: R.append((v[3] * 1.5 + abs(v[1] - 35) / 25 - v[2] / 4 + abs(v[0] - 115) / 60, v, round(m, 2)))
        R.sort(key=lambda x: x[0]); print('%-14s today from the feet end: hips %.2f from the centre | new:' % (p, t[0]), [x[1:] for x in R[:3]] or 'none')

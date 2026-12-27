"""Turn a photo of a wheel into a straight front view with a measuring grid (system Python: numpy, scipy, cv2).

    python tools/wheels/photo_face.py <screenshot> <out folder> --rim "x,y x,y ..." --cap x,y --near right [--dist 17]

--rim   6 to 12 points on the OUTER edge of the metal rim (where rubber starts), read from the screenshot
--cap   the middle of the centre cap on the screenshot
--near  the side of the picture where the tyre's TREAD shows (that side of the wheel is nearer to the camera):
        left, right, or none for a photo taken straight on
--n     how many times the design repeats round the wheel (5 pairs = 5). The tool then turns the camera and the depth
        until all repeats look the same, and prints the depth profile it found. Do this unless it makes things worse.
--bowl  the spokes' depth along the radius (default: a plain bowl as deep as the cap). RIGHT when all spokes come out
        the same in photo_front.jpg: spokes that bend differently left and right of the wheel mean a wrong depth there
--dist  camera distance in rim radii (a car photographed from 4 to 5 metres = 17)

Writes <out>/photo.jpg (the wheel cut out), <out>/photo_front.jpg (straightened, with rings every 0.1 of the radius and
rays every 15 degrees, 0 = right, going up = counter-clockwise; the numbers are what the design files use; with --n a
second picture beside it: all repeats laid over each other, the clean one to trace from) and
<out>/pose.json (the camera, used by wheel_library_v3.py to render ours from the same place). It prints how far the cap
sits behind the rim's edge (recess, in rim radii).
"""

import argparse
import json
import math
import os

import cv2
import numpy as np
from scipy.optimize import least_squares


def basis(th, ph):
    """wheel frame -> camera frame (x right, y up, z towards the camera). The wheel's X axis leans th away from the
    camera, towards the picture direction ph; its Z stays as upright as it can"""
    ax = np.array([math.sin(th) * math.cos(ph), math.sin(th) * math.sin(ph), math.cos(th)])
    up = np.array([0.0, 1.0, 0.0])
    z = up - ax * up.dot(ax)
    z /= np.linalg.norm(z)
    y = np.cross(z, ax)
    return np.stack([ax, y, z], 1)  # columns: wheel X, Y, Z in camera axes


def project(p, R, s, u0, v0, D):
    c = p @ R.T
    k = D / (D - c[:, 2])
    return np.stack([u0 + s * c[:, 0] * k, v0 - s * c[:, 1] * k], 1)


def hit(uv, R, s, u0, v0, D, x=0.0):
    """where the ray through a picture point meets the plane X = x of the wheel: (y, z)"""
    d = np.stack([(uv[:, 0] - u0) / s, -(uv[:, 1] - v0) / s, -np.full(len(uv), D)], 1)  # from the camera at (0,0,D)
    o = np.array([0, 0, D])
    ax = R[:, 0]
    t = (x - o.dot(ax)) / (d @ ax)
    p = (o + d * t[:, None]) @ R
    return p[:, 1:]


def refine(im, pts, cap, q, D, rec, n):
    """turn the camera, its distance and the bowl's depths until the n repeats of the design match each other"""
    lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(np.float32)[:, :, 0] / 255
    rs, na = np.linspace(0.17, 0.985, 70), 60 * n
    an = np.arange(na) / na * math.tau
    rr, aa = np.meshgrid(rs, an, indexing="ij")
    knots = np.array([0.12, 0.35, 0.6, 0.8, 1.0])

    def unpack(p):
        return basis(p[0], p[1]), p[2] * q[2], q[3] + p[3] * 10, q[4] + p[4] * 10, D * math.exp(p[5]), np.append(p[6:10], 0.0)

    def run(p0, sig):
        g = cv2.GaussianBlur(lab, (0, 0), sig * q[2])
        g = g - cv2.GaussianBlur(lab, (0, 0), 0.12 * q[2])  # (local contrast: the light differs round the wheel)

        def cost(p):
            R, s, u0, v0, DD, dep = unpack(p)
            x = -np.interp(rr, knots, dep)
            uv = project(np.stack([x.ravel(), (rr * np.cos(aa)).ravel(), (rr * np.sin(aa)).ravel()], 1), R, s, u0, v0, DD).astype(np.float32)
            v = cv2.remap(g, uv[:, 0].reshape(rr.shape), uv[:, 1].reshape(rr.shape), cv2.INTER_LINEAR).reshape(len(rs), n, -1)
            v = np.arcsinh(v * 12) / 3
            same = (v - np.median(v, 1, keepdims=True)).ravel() * 0.06
            yz = hit(pts, R, s, u0, v0, DD)
            c = hit(cap, R, s, u0, v0, DD, -dep[0])[0]
            return np.concatenate([same, (np.hypot(yz[:, 0], yz[:, 1]) - 1) * 8, c * 6, [p[5] * 0.8], (np.diff(dep, 2)) * 0.3, np.minimum(dep, 0) * 3])

        return least_squares(cost, p0, loss="soft_l1", f_scale=0.03, diff_step=2e-3).x

    p = np.array([q[0], q[1], 1.0, 0, 0, 0, rec, rec * 0.55, rec * 0.25, rec * 0.1])
    for sig in (0.05, 0.03, 0.015, 0.008):
        p = run(p, sig)
    R, s, u0, v0, DD, dep = unpack(p)
    bowl = ",".join("%.2f:%.3f" % kv for kv in zip(knots, dep))
    print("refined: turned %.0f degrees, distance %.0f, depth along the radius %s" % (math.degrees(p[0]), DD, bowl))
    return R, s, u0, v0, DD, bowl


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("shot")
    ap.add_argument("out")
    ap.add_argument("--rim", required=True)
    ap.add_argument("--cap", required=True)
    ap.add_argument("--near", default="right", choices=["left", "right", "none"])
    ap.add_argument("--dist", type=float, default=17)
    ap.add_argument("--n", type=int, default=0, help="how many times the design repeats round the wheel: refines the camera and the depth by itself")
    ap.add_argument("--bowl", default="", help="how deep the spokes' front lies: r:depth pairs, e.g. 0.2:0.12,0.6:0.03,1:0")
    a = ap.parse_args()
    im = cv2.imread(a.shot)
    pts = np.array([[float(v) for v in p.split(",")] for p in a.rim.split()])
    cap = np.array([[float(v) for v in a.cap.split(",")]])
    (cx, cy), (w, h), _ = cv2.fitEllipse(pts.astype(np.float32))
    big, small = max(w, h) / 2, min(w, h) / 2
    th0 = math.acos(min(0.999, small / big))
    ph0 = {"left": 0.0, "right": math.pi, "none": 0.0}[a.near]
    D = a.dist

    def res(q):
        yz = hit(pts, basis(q[0], q[1]), q[2], q[3], q[4], D)
        return np.hypot(yz[:, 0], yz[:, 1]) - 1

    q = least_squares(res, [th0, ph0, big, cx, cy], x_scale=[0.1, 0.1, 10, 5, 5], loss="soft_l1", f_scale=0.01).x
    R = basis(q[0], q[1])
    s, u0, v0 = q[2:]
    print("fit error %.4f of the radius, turned %.0f degrees" % (np.abs(res(q)).max(), math.degrees(q[0])))
    # the cap's depth: the plane on which it lands nearest to the axis
    xs = np.linspace(-0.5, 0.15, 200)
    rec = min(xs, key=lambda x: np.hypot(*hit(cap, R, s, u0, v0, D, x)[0])) if q[0] > 0.15 else -0.1
    print("cap sits %.3f rim radii behind the rim's edge" % -rec)
    if a.n > 1 and not a.bowl:
        R, s, u0, v0, D, a.bowl = refine(im, pts, cap, q, D, -rec, a.n)
    os.makedirs(a.out, exist_ok=True)
    # straightened: every front-view point is lifted onto the bowl (rec at r 0.2, 0 at the rim) and read from the photo
    n, m = 1100, 1.1
    zz, yy = np.mgrid[0:n, 0:n]
    y, z = (yy + 0.5) / n * 2 * m - m, m - (zz + 0.5) / n * 2 * m
    r = np.hypot(y, z)
    if a.bowl:
        br, bx = zip(*[[float(v) for v in p.split(":")] for p in a.bowl.split(",")])
        x = -np.interp(r, br, bx)
    else:
        x = rec * np.clip((1 - r) / 0.8, 0, 1) ** 1.2
    uv = project(np.stack([x.ravel(), y.ravel(), z.ravel()], 1), R, s, u0, v0, D).astype(np.float32)
    front = cv2.remap(im, uv[:, 0].reshape(n, n), uv[:, 1].reshape(n, n), cv2.INTER_CUBIC)
    cv2.imwrite(os.path.join(a.out, "photo_front_plain.jpg"), front, [1, 93])
    c, k = n / 2, n / 2 / m
    if a.n > 1:  # all repeats laid over each other (median): brakes, dirt and light fall out, the design stays
        cop = [cv2.warpAffine(front, cv2.getRotationMatrix2D((c, c), 360 / a.n * i, 1), (n, n), flags=cv2.INTER_CUBIC) for i in range(a.n)]
        front = np.hstack([front, np.median(np.stack(cop), 0).astype(np.uint8)])
    for ox in range(0, front.shape[1], n):
        for i in range(1, 11):
            cv2.circle(front, (ox + int(c), int(c)), int(k * i / 10), (0, 255, 255) if i % 5 else (0, 90, 255), 1, cv2.LINE_AA)
        for deg in range(0, 360, 15):
            g = math.radians(deg)
            p0, p1 = [(ox + int(c + math.cos(g) * k * q), int(c - math.sin(g) * k * q)) for q in (0.12, 1.02)]
            cv2.line(front, p0, p1, (255, 220, 0), 1, cv2.LINE_AA)
            cv2.putText(front, str(deg), (ox + int(c + math.cos(g) * k * 1.055) - 14, int(c - math.sin(g) * k * 1.055) + 5), 0, 0.45, (255, 255, 255), 1, cv2.LINE_AA)
    cv2.imwrite(os.path.join(a.out, "photo_front.jpg"), front, [1, 93])
    # the cut-out: a square 1.5 rim radii around the rim's middle
    half = 1.5 * s
    q0 = np.float32([[1 / (half / 400), 0, 400 - u0 / (half / 400)], [0, 1 / (half / 400), 400 - v0 / (half / 400)]])
    cv2.imwrite(os.path.join(a.out, "photo.jpg"), cv2.warpAffine(im, q0, (800, 800), flags=cv2.INTER_AREA), [1, 93])
    json.dump({"R": R.tolist(), "D": D, "recess": -rec, "view": 1.5}, open(os.path.join(a.out, "pose.json"), "w"))


main()

"""Constrained Delaunay triangulation as a small server (26 Dec 2026): run by road_rebuild.py inside Blender, whose
mathutils has an exact one that takes loose points and crossing lines (shapely's only takes a polygon's own corners).
    blender -b --factory-startup --python cdt_blender.py -- <port>
Each request on the socket: <4s 'CDT ', n points, n edges> + float64 (n, 2) + int32 (m, 2) -> <points, triangles> + the same."""
import socket, struct, sys
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt


def take(s, n):
    b = bytearray()
    while len(b) < n:
        c = s.recv(min(1 << 20, n - len(b)))
        if not c:
            return None
        b += c
    return bytes(b)


s = socket.create_connection(('127.0.0.1', int(sys.argv[sys.argv.index('--') + 1])))
while True:
    h = take(s, 8)
    if not h:
        break
    n, m = struct.unpack('<II', h)
    P = np.frombuffer(take(s, 16 * n), '<f8').reshape(-1, 2)
    E = np.frombuffer(take(s, 8 * m), '<i4').reshape(-1, 2) if m else np.zeros((0, 2), int)
    r = delaunay_2d_cdt([Vector((float(a), float(b))) for a, b in P], [(int(a), int(b)) for a, b in E], [], 0, 1e-5, True)
    V = np.array([(v.x, v.y) for v in r[0]], '<f8').reshape(-1, 2)
    F = np.array([f for f in r[2] if len(f) == 3], '<i4').reshape(-1, 3)
    src = np.array([o[0] if o else -1 for o in r[3]], '<i4')   # which given point (mathutils vectors are float32: take ours back)
    s.sendall(struct.pack('<II', len(V), len(F)) + V.tobytes() + src.tobytes() + F.tobytes())

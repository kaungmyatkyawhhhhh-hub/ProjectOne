"""Lines of a model over a photo, camera from bundle.py.  over.py <photo> <npz> <out> x0 y0 x1 y1 scale words[,..]   |  as a module: View(name).px(points) / .on(x, y, axis, value)"""
import sys, os, json, numpy as np, cv2; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import cam; from cam import Cam, OUT
class View:
    def __init__(s, name):
        J = json.load(open(HERE+'/cams_solved.json'))[name]; s.i = cv2.imread(OUT+'ref/'+name+'.jpg'); s.H, s.W = s.i.shape[:2]; s.c = Cam(J['q'], s.W, s.H); s.sh = np.array(J['shift']); s.up = J['up']; s.side = J['side']; s.e = s.c.e*[s.side, 1, 1]
    def px(s, P): P = np.asarray(P, float)*[s.side, 1, 1]+[0, 0, s.up]; u = s.c.px(P); u[..., :2] += s.sh; return u          # car's own metres, near side = +x
    def ray(s, x, y): e, v = s.c.ray(np.asarray(x, float)-s.sh[0], np.asarray(y, float)-s.sh[1]); m = np.array([s.side, 1, 1]); return (e-[0, 0, s.up])*m, v*m
    def on(s, x, y, axis, val): e, v = s.ray(x, y); return e+v*((val-e[axis])/v[..., axis])[..., None]
if __name__ == '__main__':
    v = View(sys.argv[1]); x0, y0, x1, y1 = map(int, sys.argv[4:8]); sc = float(sys.argv[8]); o = cv2.resize(v.i[y0:y1, x0:x1], None, fx=sc, fy=sc, interpolation=cv2.INTER_CUBIC); D = np.load(sys.argv[2])
    cam.draw(o, v, cam.edges(D, sys.argv[9].split(','), v, 30), (0, 0, 255), sc, x0, y0); cv2.imwrite(sys.argv[3], o)

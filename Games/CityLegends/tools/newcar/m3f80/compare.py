"""real photo left, ours right from the photo's own camera -> build/new4/bnw_m3_f80/compare.jpg (stays in build: the photos show badges and plates)
python compare.py [out.jpg] [name[:x0:y0:x1:y1] ...]   the numbers cut a piece out of both, in pixels of the photo"""
import cv2, os, sys, json, numpy as np; H = os.path.dirname(os.path.abspath(__file__)); O = os.path.abspath(H+'/../../../build/new4/bnw_m3_f80')+'/'; J = json.load(open(H+'/shots.json')); R = []; W = 950
out = sys.argv[1] if len(sys.argv) > 1 else O+'compare.jpg'
for n in sys.argv[2:] or ['c01', 'side15', 'c02', 'a02', 'w1']:
    n, *c = n.split(':'); a, b = cv2.imread(O+'ref/'+n+'.jpg'), cv2.imread(O+'c_'+n+'.png')
    if a is None or b is None: print('missing', n); continue
    x0, y0, x1, y1 = J[n]['crop']; s = b.shape[1]/(x1-x0); u = [int(q) for q in c] or [x0, y0, x1, y1]; a = a[u[1]:u[3], u[0]:u[2]]; b = b[int((u[1]-y0)*s):int((u[3]-y0)*s), int((u[0]-x0)*s):int((u[2]-x0)*s)]
    h = int(W*(u[3]-u[1])/(u[2]-u[0])); R.append(np.hstack([cv2.resize(q, (W, h), interpolation=cv2.INTER_AREA if q.shape[1] > W else cv2.INTER_CUBIC) for q in (a, b)]))
cv2.imwrite(out, np.vstack(R), [cv2.IMWRITE_JPEG_QUALITY, 90])

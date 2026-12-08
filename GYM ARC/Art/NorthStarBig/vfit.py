import numpy as np, sys
exec(open("regions.py").read().split("bestv = (0, None)")[0])
from scipy.optimize import minimize
def f(x):
    turn,w0,a0,rc,pk=x
    return -iou(raster(vgeom((turn,w0,a0,rc,14,-1,pk)),w_,h_,sc,w_/2,h_/2),m)
best=None
for t0 in [60,90,120]:
  for a in np.radians(np.arange(0,90,15)):
    r=minimize(f,[t0,1.0,a,0.12,0.5],method="Nelder-Mead",options={"maxiter":300,"xatol":1e-3,"fatol":1e-4})
    if best is None or r.fun<best.fun: best=r
print(-best.fun, best.x.tolist())
p=best.x; img=raster(vgeom((p[0],p[1],p[2],p[3],14,-1,p[4])),w_,h_,sc,w_/2,h_/2)
from PIL import Image
o=np.zeros((h_,w_,3),np.uint8); o[...,0]=m*255; o[...,1]=img*255
Image.fromarray(o).resize((w_*2,h_*2)).save("gate/vortex_fit_overlay.png")

import sys,json,numpy as np; S=sys.argv[1]; sys.path[:0]=['tools/newcar/m3f80',S]
from curve3 import *
import io,contextlib
with contextlib.redirect_stdout(io.StringIO()): from lines import tri
print('rear glass upper corner',tri([('w1',787,169),('c02',1052,152),('a02',725,140),('w1*',1499,161)]))
print('ws upper corner',tri([('c01',685,163),('side15',505,298.6)]), tri([('c01',685,163),('c01*',1147,176)]))
w=view('w1'); c=view('c02'); a=view('a02'); f=view('c01')
yt=lambda x:1.235-.2*x*x; 
def track(v,pts,Y):
    for x,y in pts:
        X=0.
        for _ in range(30): p=v.on(x,y,1,Y(X)); X=p[0]
        print('   ',np.round(p,3))
print('RWtop w1'); track(w,[(800,167),(860,160),(950,153),(1050,148.5),(1150,147),(1250,147.5),(1350,150),(1450,156),(1498,161)],yt)
print('RWtop c02'); track(c,[(560,160),(700,147),(850,146),(1000,150)],yt)
print('RWbot w1'); track(w,[(885,332),(950,332),(1100,330),(1250,327),(1400,324),(1550,321),(1630,319)],lambda x:1.97-.3*x*x)
print('RWbot c02'); track(c,[(345,315),(500,316),(700,314),(860,312)],lambda x:1.97-.3*x*x)
print('crease w1'); track(w,[(1106,466),(1200,464),(1350,462),(1500,460),(1582,459)],lambda x:2.35-.25*x*x)
print('crease c02'); track(c,[(240,448),(350,450),(450,452),(600,455)],lambda x:2.35-.25*x*x)
print('lip c02'); track(c,[(174,350),(300,349.5),(450,350),(600,353),(787,359)],lambda x:2.34-.42*x*x)
print('lip w1'); track(w,[(912,370),(1000,361),(1100,356),(1200,353),(1400,350),(1600,353),(1728,360)],lambda x:2.34-.42*x*x)
print('bootlow w1'); track(w,[(1060,633),(1200,632),(1350,629),(1500,627),(1600,624)],lambda x:2.36-.25*x*x)
print('ws top c01'); track(f,[(700,166),(760,161),(800,160),(900,158),(1000,161),(1100,170),(1145,177)],lambda x:-.20+.25*x*x)

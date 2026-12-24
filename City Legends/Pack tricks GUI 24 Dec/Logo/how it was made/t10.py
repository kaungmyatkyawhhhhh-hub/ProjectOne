import subprocess,sys,os
import logo2
from logo2 import *
from shapely.geometry.polygon import orient
def hx(c):return [int(c[i:i+2],16) for i in(1,3,5)]
def mix(a,b,t):return '#%02x%02x%02x'%tuple(round(x+(y-x)*t) for x,y in zip(hx(a),hx(b)))
def polys(g):return [p for p in (g.geoms if hasattr(g,'geoms') else [g]) if p.geom_type=='Polygon']
def bevel(g,d,lo,mid,hi):
    o=''
    for p in polys(g.simplify(.05)):
        p=orient(p,1)
        for r in [p.exterior,*p.interiors]:
            v=list(r.coords)[:-1];n=len(v);N=[]
            for i in range(n):
                (a,b),(c,e)=v[i],v[(i+1)%n];l=((c-a)**2+(e-b)**2)**.5;N.append((-(e-b)/l,(c-a)/l))
            q=[]
            for i in range(n):
                a,b=N[i-1],N[i];k=max(.45,1+a[0]*b[0]+a[1]*b[1]);q.append((v[i][0]+(a[0]+b[0])/k*d,v[i][1]+(a[1]+b[1])/k*d))
            for i in range(n):
                j=(i+1)%n;s=(N[i][0]*.35+N[i][1]*.94);c=mix(mid,hi,s) if s>0 else mix(mid,lo,-s)
                o+=f'<path d="M{v[i][0]:.2f} {v[i][1]:.2f}L{v[j][0]:.2f} {v[j][1]:.2f}L{q[j][0]:.2f} {q[j][1]:.2f}L{q[i][0]:.2f} {q[i][1]:.2f}Z" fill="{c}" stroke="{c}" stroke-width=".35"/>'
    return o,g.buffer(-d,join_style=2,mitre_limit=5)
def words(lay='block',h1=66,h2=112,gap=10):
    if lay=='block':
        big,bw=word('CITY',30,18+h1,h2,1.72*112/h2,9);_,sw=word('MYANMAR',0,0,h1,1,8);f=bw/sw;sm,_=word('MYANMAR',30+.2*(h2+gap),8,h1,f,8);return sm,big,(8,8+h1),(18+h1,18+h1+h2),bw
    m,bw=word('MYANMAR',30,40,112,1.12,8);_,sw=word('CITY',0,0,60,1.5,10);c,_=word('CITY',30+bw-sw-34,168,60,1.5,10);return m,c,(40,152),(168,228),bw
GID=[0]
def lg(st,y0,y1,x=None):
    GID[0]+=1;i=f'g{GID[0]}';return f'url(#{i})',grad(i,st,y0,y1) if x is None else f'<linearGradient id={i} gradientUnits=userSpaceOnUse x1={x[0]} y1={y0} x2={x[1]} y2={y1}>'+''.join(f'<stop offset={a} stop-color="{c}"/>' for a,c in st)+'</linearGradient>'
def make(sm,big,y1,y2,sf,bf,ss,bs,dep=(5,13),dps=(3,8),out=6.5,rim=None,under='',ug=None,over='',defs=''):
    es=ext(sm,*dps);eb=ext(big,*dep);o=U([es,eb]+([ug] if ug is not None else [])).buffer(out,join_style=2,mitre_limit=2.2);o=U([Polygon(p.exterior) for p in polys(o)])
    b='';oo=o
    if rim:oo=o.buffer(3.4,join_style=2,mitre_limit=2.2).buffer(3.4,join_style=2,mitre_limit=2.2);b=P(oo,'#07080c')+P(o.buffer(3.4,join_style=2,mitre_limit=2.2),rim)
    b=P(T(oo,0,5),'#000','opacity=.45')+b+P(o,'#07080c')+under+P(es,ss)+P(eb,bs)+sf+bf+over
    x0,yy0,x1,yy1=oo.bounds;w,h=x1-x0+4,yy1-yy0+9
    return svg(1,1,defs,b).replace('viewBox="0 0 1 1"',f'viewBox="{x0-2:.1f} {yy0-2:.1f} {w:.1f} {h:.1f}"'),w/h
def fc(g,fill,d=4,c=('#b06a00','#ffc12e','#fff3c4'),x=''):
    b,i=bevel(g,d,*c);return b+P(i,fill,x)
W3=('#8f98b0','#dfe4ef','#ffffff');G3=('#b86a00','#ffb91f','#fff0b0');SD='#6b3300';SW='#3a4157'
def streak(g,y0,y1,xs,o=.35):
    s=U([Polygon([(x+(y1-y0)*.45,y0),(x+w+(y1-y0)*.45,y0),(x+w,y1),(x,y1)]) for x,w in xs]);return P(g.intersection(s),'#fff',f'opacity={o}')
def skyl(x0,x1,base,tops,col,win=None):
    n=len(tops);w=(x1-x0)/n;b=U([box(x0+i*w,t,x0+(i+1)*w-1.5,base) for i,t in enumerate(tops)]);return b
def r1():
    V={};sm,big,a,b,bw=words()
    f,d=lg([(0,'#ffe27a'),(1,'#ff9d0a')],*b);V[1]=make(sm,big,a,b,fc(sm,'#f4f6fb',3,W3),fc(big,f,4.5,G3),SW,SD,defs=d)
    V[2]=make(sm,big,a,b,fc(sm,'#ffffff',2.6,W3),fc(big,'#ffc21f',4,('#d98200','#ffc21f','#ffe88f')),SW,SD)
    V[3]=make(sm,big,a,b,fc(sm,'#e9edf6',5,('#6f7893','#c3cadb','#ffffff')),fc(big,'#ffb81c',9,('#a35a00','#f5a510','#fff2b8')),SW,SD)
    V[4]=make(sm,big,a,b,fc(sm,'#ffffff',2.6,W3),fc(big,'#ffbd1a',4,G3)+streak(big.buffer(-4),*b,[(120,26),(154,7),(345,26),(379,7)],.45),SW,SD)
    V[5]=make(sm,big,a,b,fc(sm,'#ffbd1a',3,G3),fc(big,'#ffffff',4.5,W3),SD,SW)
    V[6]=make(sm,big,a,b,fc(sm,'#ffffff',2.6,W3),fc(big,'#161922',4.5,('#8a4f00','#ffb91f','#ffe88f')),SW,SD)
    V[7]=make(sm,big,a,b,fc(sm,'#ffc21f',2.6,G3),fc(big,'#ffc21f',4,G3),SD,SD,rim='#ffffff')
    bi=big.buffer(-4.5,join_style=2);w=U([box(x,y,x+6.5,y+9) for y in range(90,196,15) for x in range(20,560,12) if (x*5+y*3)%7>1]);w=w.intersection(AF(bi.buffer(-2.5),[1,0,0,1,0,0]))
    V[8]=make(sm,big,a,b,fc(sm,'#ffbd1a',3,G3),fc(big,'#222a3e',4.5,('#0d1019','#55618a','#a9b7e0'))+P(w,'#ffd35a'),SD,'#10141f')
    f,d=lg([(0,'#fff0a8'),(.45,'#ffc21f'),(1,'#ff7a00')],*b);sk=skyl(20,520,210,[150,128,160,112,140,98,132,156,120,146,104,138,162,126,150,116,142,158],'')
    V[9]=make(sm,big,a,b,fc(sm,'#ffffff',2.6,W3),fc(big,f,4,G3)+P(big.buffer(-4,join_style=2).intersection(sk),'#1a1206'),SW,SD,defs=d)
    m,c,a2,b2,bw2=words('hang');V[10]=make(m,c,a2,b2,fc(m,'#ffbd1a',4.5,G3),fc(c,'#ffffff',2.6,W3),SD,SW,dep=(3,8),dps=(5,13))
    return V
def sheet(V,name,cols=5):
    n=len(V);cw=380;ch=290;R=os.getcwd().replace('\\','/');rows=-(-n//cols)
    h=f'<!doctype html><meta charset=utf-8><style>@font-face{{font-family:MM;src:url(NotoSansMyanmarUI-Regular.ttf)}}body{{margin:0;width:{cw*cols}px;height:{ch*rows}px;display:grid;grid-template-columns:repeat({cols},{cw}px);background:#05060a;font:800 22px Arial;color:#fff}}.c{{height:{ch-6}px;margin:3px;background:linear-gradient(#07080d88,#07080d88),url(night.jpg) 0 20%/900px;position:relative;display:flex;align-items:center;justify-content:center}}.n{{position:absolute;left:8px;top:6px}}.s{{position:absolute;right:8px;bottom:8px;width:88px}}svg{{display:block;width:100%}}</style>'
    for k,(s,a) in V.items():
        wd=min(300,190*a);h+=f'<div class=c><div class=n>{k}</div><div style="width:{wd:.0f}px;margin-top:-34px">{s}</div><div class=s>{s}</div></div>'
    open(name+'.html','w',encoding='utf-8').write(h);subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={R}/prof_{name}',f'--window-size={cw*cols},{ch*rows}','--virtual-time-budget=1500',f'--screenshot={R}/{name}.png',f'file:///{R}/{name}.html'],capture_output=True,timeout=40)
if __name__=='__main__':sheet(r1(),'r1')

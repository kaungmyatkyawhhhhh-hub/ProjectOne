import cv2,numpy as np
from t10 import *
from PIL import Image
from shapely.geometry import LineString
def car(f,x,y,w,flip=False):
    im=Image.open(f).convert('RGBA');k=w/im.width;a=np.array(im)[:,:,3];a=(a>90).astype('uint8')
    cs,_=cv2.findContours(a,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE);ps=[Polygon(c[:,0,:]).buffer(0) for c in cs if len(c)>40]
    g=U(ps).simplify(1.2);g=AF(g,[-k if flip else k,0,0,k,x+(w if flip else 0),y]);h=im.height*k
    t=f'translate({x+w:.1f} {y:.1f}) scale(-1 1)' if flip else f'translate({x:.1f} {y:.1f})'
    return g,f'<g transform="{t}"><image href="{f}" width="{w:.1f}" height="{h:.1f}"/></g>',h
WH=lambda sm:fc(sm,'#ffffff',2.6,W3)
GO=lambda g,d=4:fc(g,'#ffc21f',d,('#d98200','#ffc21f','#ffe88f'))
def city(x,tops,base):
    b=U([box(x+a,t,x+a+w,base) for a,t,w in tops]);win=[]
    for a,t,w in tops:
        n=int((w-8)//12)
        m=(w-(n*12-5))/2
        for yy in range(int(t)+9,int(base)-8,16):
            for i in range(n):
                if (i*7+yy*3+int(a))%4:win.append(box(x+a+m+i*12,yy,x+a+m+i*12+7,yy+9))
    return b,P(b,'#2a3350')+P(b.difference(T(b,2.4,2.4)),'#8d9bc4')+P(U(win),'#ffd35a')
SK=((0,-14,34),(36,-44,34),(72,-26,30),(104,-74,42),(148,-50,34),(184,-22,34),(220,-6,30))
def r2():
    V={};sm,big,a,b,bw=words();S7=dict(out=6.5,rim='#ffffff')
    def mk(under='',ug=None,over='',m=None,c=None,rim='#ffffff',**k):return make(sm,big,a,b,m or WH(sm),c or GO(big),SW if m is None else SD,SD,rim=rim,under=under,ug=ug,over=over,**k)
    V[1]=mk(m=GO(sm,2.6))
    g,s=city(155,SK,30);V[2]=mk(under=s,ug=g)
    g,s,h=car('svj2_c.png',255,118,330);V[3]=mk(over=s,ug=g)
    g,s,h=car('svj2_c.png',140,-92,270);V[4]=mk(under=s,ug=g)
    g,s=city(175,((0,-40,34),(36,-74,34),(72,-56,30),(104,-104,42),(148,-80,34),(184,-52,34),(220,-36,30)),30);g2,s2,h=car('svj2_c.png',145,-78,250);V[5]=mk(under=s+s2,ug=U([g,g2]))
    f,d=lg([(0,'#ffe27a'),(1,'#ff9d0a')],*b);line=[(20,176),(58,176),(58,160),(92,160),(92,170),(120,170),(120,146),(150,146),(150,164),(196,164),(196,150),(222,150),(222,168),(262,168),(262,140),(296,140),(296,160),(330,160),(330,172),(372,172),(372,148),(404,148),(404,162),(440,162),(440,174),(540,174),(540,215),(20,215)]
    V[6]=mk(c=fc(big,f,4,G3)+P(big.buffer(-4,join_style=2).intersection(Polygon(line)),'#1a1206'),defs=d)
    # roof line of a sports car in one stroke
    pts=[];
    def bz(p0,p1,p2,p3,n=16):
        for i in range(n+1):
            t=i/n;u=1-t;pts.append(tuple(u**3*p0[j]+3*u*u*t*p1[j]+3*u*t*t*p2[j]+t**3*p3[j] for j in(0,1)))
    bz((40,-2),(60,-26),(120,-30),(170,-34));bz((170,-34),(215,-62),(270,-70),(330,-62));bz((330,-62),(390,-54),(420,-34),(470,-32));bz((470,-32),(500,-30),(515,-22),(520,-4))
    g=LineString(pts).buffer(6,cap_style=2,join_style=1);V[7]=mk(under=P(T(g,3,5),SD)+P(g,'#ffc21f')+P(g.difference(T(g,0,3)),'#fff0b0'),ug=U([g,T(g,3,5)]))
    rd=Polygon([(6,214),(505,214),(620,196),(640,214),(520,240),(-4,240)]);ds=U([Polygon([(24+i*50,225),(52+i*50,225),(49+i*50,230),(21+i*50,230)]) for i in range(10)]);V[8]=mk(over=P(rd,'#262b3a')+P(rd.difference(T(rd,0,2.4)),'#7f8aa8')+P(ds,'#ffc21f'),ug=rd)
    pl=box(150,208,410,252);V[9]=mk(over=P(pl.buffer(4),'#07080c')+P(pl,'#f3f3ef')+P(pl.buffer(-4,join_style=2),'#c8141e')+'<text x="280" y="241" text-anchor="middle" font-family="MM" font-weight="700" font-size="25" fill="#fff">မြန်မာစီးတီး</text>',ug=pl.buffer(4))
    g,s,h=car('r34.png',270,112,310);V[10]=mk(over=s,ug=g)
    return V
if __name__=='__main__':
    import t10;V=r2();sheet(V,'r2')

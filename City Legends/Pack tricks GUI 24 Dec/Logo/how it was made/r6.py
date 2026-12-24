from r5 import *
import math
from shapely.geometry import Point
from shapely.affinity import rotate as RO
def ygn(cx,base=30,h=0,mono=None):
    s='';G=[]
    def a(g,f):
        nonlocal s;g=T(g,cx,0);s+=P(g,f);return g
    BR,BD,CR,RF=('#c2452f','#7f2417','#ffe3b0','#39465f')
    # colonial block with arches, left
    bl=box(-250,-40+h,-126,base);G.append(T(bl,cx,0));a(bl,BR);a(box(-250,-40+h,-126,-33+h),CR)
    a(U([U([box(x,-14+h,x+12,base),Point(x+6,-14+h).buffer(6)]) for x in(-242,-150)]),'#ffd35a')
    A=lambda g,f:a(T(g,-27,-6),f)
    # clock tower
    tw=U([box(-184,-150+h,-136,base+6),box(-189,-156+h,-131,-148+h)]);rf=U([Point(-160,-158+h).buffer(21,quad_segs=16).intersection(box(-190,-190+h,-130,-156+h)),box(-166,-190+h,-154,-174+h),Point(-160,-190+h).buffer(6.5),box(-161.4,-206+h,-158.6,-190+h),*[Polygon([(x-5,-156+h),(x+5,-156+h),(x+4,-166+h),(x,-172+h),(x-4,-166+h)]) for x in(-184,-136)]]);G+=[T(tw,cx-27,-6),T(rf,cx-27,-6)]
    A(tw,BR);A(box(-184,-150+h,-176,base),'#e8664a');A(box(-144,-148+h,-136,base),BD);A(box(-189,-156+h,-131,-148+h),CR);A(rf,RF);A(rf.difference(T(rf,3,3)),'#8d9bc4');A(box(-184,-98+h,-136,-92+h),CR)
    A(Point(-160,-122+h).buffer(18),CR);A(Point(-160,-122+h).buffer(14),'#fffbe6');A(U([LineString([(-160,-122+h),(-160,-133+h)]).buffer(1.7),LineString([(-160,-122+h),(-151,-117+h)]).buffer(1.7)]),'#07080c')
    A(U([box(-170,-84+h,-163,-58+h),box(-157,-84+h,-150,-58+h)]),'#ffd35a')
    # modern towers, right
    m1=Polygon([(128,-192+h),(176,-178+h),(176,base),(128,base)]);m2=box(180,-112+h,234,base);G+=[T(m1,cx,0),T(m2,cx,0)]
    a(m1,'#26324f');a(Polygon([(128,-192+h),(176,-178+h),(176,-172+h),(128,-186+h)]),'#ffc21f');a(U([box(140,y,168,y+9) for y in range(int(-160+h),int(base)-10,20)]),'#ffd35a')
    a(m2,'#3a4a70');a(box(180,-112+h,234,-106+h),'#ffc21f');a(U([box(x,y,x+12,y+14) for x in(189,213) for y in range(int(-96+h),int(base)-10,26)]),'#ffe9a0')
    return U(G),s
def emb2(style='std',pal='red',k=.9,by=-46,sky=1,deep=0,lean=.2,disc=0,tilt=0,plate=0,idp='z',m='white',rim='#ffffff'):
    sm,big,a,b,cx=let(style,lean=lean);g,s,gl,df=car4(cx,by,k,pal,idp=idp);dd=HL+df;G=[g];u=''
    if plate:
        q=box(cx-27*k,by+4*k,cx+27*k,by+21*k);s+=P(q.buffer(1.6),'#07080c')+P(q,'#f3f3ef')+P(q.buffer(-1.8,join_style=2),'#c8141e')+f'<text x="{cx}" y="{by+18.2*k:.1f}" text-anchor="middle" font-family="B,Arial" font-weight="800" font-size="{15*k:.1f}" fill="#fff">YGN</text>'
    if tilt:
        o=(cx,by);g=RO(g,tilt,origin=o);G=[g];r=lambda t:f'<g transform="rotate({tilt} {cx:.1f} {by})">{t}</g>';s=r(s);gl=r(gl)
    if disc:
        c=Point(cx,-52).buffer(178,quad_segs=48);c=c.intersection(box(-999,-999,999,40));G.append(c);dd+=grad(idp+'sun',[(0,'#ffe07a'),(.45,'#ff9d1f'),(1,'#d3222e')] if disc==1 else [(0,'#2c3f78'),(1,'#141a30')],-230,40)
        u+=P(c,f'url(#{idp}sun)')
        if disc==1:u+=P(c.intersection(U([box(-999,y,999,y+w) for y,w in((-92,3),(-66,5),(-38,7),(-8,9))])),'#d3222e','opacity=".55"')
    if sky:g2,s2=ygn(cx,h=8);G.append(g2);u+=(P(g2.buffer(3.4,join_style=2,mitre_limit=2),'#07080c') if disc else '')+s2
    u+=P(g.buffer(5,join_style=2,mitre_limit=2),'#07080c')+s
    fb=fc(big,'#ffc21f',deep,('#a35a00','#f2a30f','#fff2b8')) if deep else GO(big)
    return make(sm,big,a,b,WH(sm) if m=='white' else GO(sm,2.6),fb,SW,SD,rim=rim,under=u,ug=U(G),over=gl,defs=dd)
def r5_():
    V={1:emb(style='tail',sky=1,idp='o1'),2:emb(pal='red',idp='o2')}
    for i,kw in {3:dict(),4:dict(style='tail',pal='gold'),5:dict(style='tail'),6:dict(disc=1,sky=0,pal='gold'),7:dict(disc=1),8:dict(tilt=-7),9:dict(plate=1,pal='gold'),10:dict(disc=2,plate=1)}.items():V[i]=emb2(idp=f'w{i}',**kw)
    return V
if __name__=='__main__':sheet(r5_(),'r5')

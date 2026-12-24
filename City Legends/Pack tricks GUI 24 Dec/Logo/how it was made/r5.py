from r4 import *
import logo as L0
N0=dict(L0.G)
CS=lambda:U([Polygon([(74,0),(16,0),(0,16),(0,84),(16,100),(56,100),(70,78),(27,78),(22,73),(22,27),(27,22),(60,22)])])
TS=lambda:U([Polygon([(-10,0),(76,0),(62,22),(4,22)]),box(22,0,44,100)])
YS=lambda:Polygon([(-2,0),(23,0),(33,26),(48,0),(74,0),(44,58),(44,100),(22,100),(22,58)])
SH={'C':(70,CS),'I':(22,N0['I'][1]),'T':(66,TS),'Y':(68,YS)}
def let(style,h1=66,h2=112,lean=.2):
    top=18+h1
    if style in('sharp','slit'):
        L0.G.update(SH);big,bw=word('CITY',30,top,h2,1.62,8,lean);L0.G.update({k:N0[k] for k in SH})
        if style=='slit':
            y=top+h2*.53;cut=Polygon([(-50,y+9),(700,y-13),(700,y-7.5),(-50,y+14.5)]);big=big.difference(cut)
    elif style=='tail': # the C runs under the whole word as a blade
        k=1.62;hh=h2/100;q=lambda g,x:AF(g,[hh*k,-lean*hh,0,hh,30+x+lean*h2,top])
        tl=Polygon([(74,0),(16,0),(0,16),(0,84),(16,100),(210,100),(262,84),(27,84),(22,79),(22,27),(27,22),(60,22)])
        sm76=lambda f:SC(f,1,.76,origin=(0,0));xs=[(sm76(N0['I'][1]()),82),(sm76(TS()),122),(sm76(YS()),196)]
        big=U([q(tl,0),*[q(g,x*hh*k) for g,x in xs]]);bw=262*hh*k
    else:big,bw=word('CITY',30,top,h2,1.72,9,lean)
    x0,_,x1,_=big.bounds
    _,sw=word('MYANMAR',0,0,h1,1,8,lean);W=(x1-x0)-lean*h1-4;sm,_=word('MYANMAR',x0+lean*(h2*.55),8,h1,W/sw*.98,8,lean)
    return sm,big,(8,8+h1),(top,top+h2),(x0+x1)/2+8
def emb(style='std',pal='gold',k=.95,by=-50,sky=0,deep=0,lean=.2,m='white',rim='#ffffff',idp='z',cp=None):
    sm,big,a,b,cx=let(style,lean=lean);dd=HL;G=[];u='';gl=''
    if pal:
        g,s,gl,df=car4(cx,by,k,pal,idp=idp);dd+=df;G=[g];u=s
        if sky:g2,s2=city2(cx-206,((-22,-70+by*.6,42),(24,-112+by*.6,42),(70,-140+by*.6,38),(306,-132+by*.6,42),(352,-98+by*.6,42),(398,-60+by*.6,40)),30);G.append(g2);u=s2+P(g.buffer(5,join_style=2,mitre_limit=2),'#07080c')+s
    fb=fc(big,'#ffc21f',deep,('#a35a00','#f2a30f','#fff2b8')) if deep else GO(big)
    return make(sm,big,a,b,WH(sm) if m=='white' else GO(sm,2.6),fb,SW,SD,rim=rim,under=u,ug=U(G) if G else None,over=gl,defs=dd)
def r4_():
    sm,big,a,b,bw=words();g,s,gl=dcar(288,14,.95,'gold')
    V={1:make(sm,big,a,b,WH(sm),GO(big),SW,SD,rim='#ffffff',under=s,ug=g,over=gl,defs=HL)}
    for i,kw in {2:dict(),3:dict(pal='red'),4:dict(style='sharp',deep=9),5:dict(style='tail',deep=6),6:dict(style='tail',pal='red'),7:dict(style='tail',sky=1),8:dict(style='tail',pal='white',deep=6),9:dict(style='slit',lean=.26),10:dict(style='sharp',pal='orange',lean=.26,deep=6)}.items():V[i]=emb(idp=f'v{i}',**kw)
    return V
if __name__=='__main__':sheet(r4_(),'r4')

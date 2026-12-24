from r2 import *
def sym(p):return Polygon(p+[(-x,y) for x,y in reversed(p) if x>0] if p[0][0]==0 or p[-1][0]==0 else p)
def full(p): # right half from the centre line outwards and back
    return Polygon(p+[(-x,y) for x,y in reversed(p)]).buffer(0)
def both(p):q=Polygon(p);return U([q,SC(q,-1,1,origin=(0,0))])
PAL={'gold':dict(b='#f5a50f',t='#ffd651',h='#ffefad',s='#b86a00',d='#7d4200',r='#8a4d00'),
'black':dict(b='#1d2230',t='#343c52',h='#ffc21f',s='#12151f',d='#0a0c12',r='#262c3d'),
'red':dict(b='#d3222e',t='#ff5a5a',h='#ffc4bd',s='#8f111b',d='#5d0a11',r='#7a0e17')}
def dcar(cx,by,k,pal,glow=True):
    c=PAL[pal];tr=lambda g:AF(g,[k,0,0,k,cx,by])
    body=full([(0,-128),(56,-126),(78,-119),(112,-80),(146,-72),(160,-56),(168,-20),(168,40),(0,40)])
    wing=U([full([(0,-157),(112,-153),(130,-160),(134,-136),(112,-143),(0,-147)]),both([(52,-150),(64,-150),(74,-118),(58,-118)])])
    mir=both([(108,-88),(118,-90),(126,-104),(156,-108),(166,-98),(160,-86),(128,-84),(116,-78)])
    glass=full([(0,-120),(52,-118),(70,-111),(99,-78),(60,-71),(0,-68)])
    side=both([(78,-119),(112,-80),(146,-72),(138,-66),(106,-72),(66,-116)])
    fend=both([(112,-74),(146,-70),(158,-54),(150,-56),(96,-42),(84,-28),(92,-60)])
    hood=full([(0,-66),(50,-68),(40,-34),(26,-6),(0,2)])
    cre=both([(52,-68),(60,-67),(50,-34),(32,0),(26,0),(42,-34)])
    vent=both([(64,-52),(82,-58),(74,-36),(58,-22)])
    lamp=both([(94,-36),(150,-50),(157,-34),(150,-22),(116,-16),(98,-22)])
    lite=both([(100,-33),(148,-45),(152,-34),(118,-26)]);lit2=both([(112,-22),(146,-28),(143,-23),(118,-19)])
    low=full([(0,10),(30,8),(70,-6),(160,-14),(168,40),(0,40)])
    lip=both([(70,-6),(160,-14),(160,-10),(72,-1),(32,13),(0,15),(0,10),(30,8)])
    sil=U([body,wing,mir]).buffer(0)
    o=[(sil,'#07080c'),(wing,c['s']),(wing.difference(T(wing,0,3.4)),c['h']),(mir,c['b']),(mir.difference(T(mir,0,4)),c['h']),(body,c['b']),(side,c['s']),(fend,c['t']),(hood,c['t']),(cre,c['s']),(vent,c['d']),(glass,'#10141f'),(Polygon([(-40,-119),(-14,-120),(-44,-70),(-74,-74)]).intersection(glass),'#3b4867'),(Polygon([(-4,-120),(4,-120),(-24,-69),(-33,-70)]).intersection(glass),'#3b4867'),(low,c['d']),(lip,c['h']),(lamp,'#07080c'),(lite,'#fffbe6'),(lit2,'#ffd35a'),(body.difference(T(body,0,3.4)),c['h'])]
    s=''.join(P(tr(g),f) for g,f in o)
    gl=''
    if glow:
        for q in polys(tr(lite)):
            x,y=q.centroid.coords[0];gl+=f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{58*k:.1f}" ry="{30*k:.1f}" fill="url(#hl)"/><path d="M{x-74*k:.1f} {y:.1f}L{x:.1f} {y-2.6*k:.1f}L{x+74*k:.1f} {y:.1f}L{x:.1f} {y+2.6*k:.1f}Z" fill="#fff" opacity=".9"/>'
    return tr(sil),s,gl
HL='<radialGradient id="hl"><stop offset="0" stop-color="#fff" stop-opacity=".95"/><stop offset=".25" stop-color="#fff3b0" stop-opacity=".6"/><stop offset="1" stop-color="#ffc21f" stop-opacity="0"/></radialGradient>'
def city2(x,tops,base):
    b=U([box(x+a,t,x+a+w,base) for a,t,w in tops]);s=''
    for a,t,w in tops:
        g=box(x+a,t,x+a+w,base);s+=P(g,'#1b2236')+P(U([box(x+a,t,x+a+w,t+3.4),box(x+a,t,x+a+3,base)]),'#ffc21f')
        n=max(1,int((w-10)//13));m=(w-(n*13-5))/2+1
        s+=P(U([box(x+a+m+i*13,yy,x+a+m+i*13+8,yy+10) for yy in range(int(t)+11,int(base)-8,18) for i in range(n) if (i*7+yy*3+int(a))%4]),'#ffe07a')
    return b,s
BACK=((-28,-70,40),(16,-108,40),(60,-136,38),(300,-128,40),(344,-94,40),(388,-60,38))
PLT='<text x="280" y="241" text-anchor="middle" font-family="MM" font-weight="700" font-size="25" fill="#fff">မြန်မာစီးတီး</text>'
def r3():
    V={};sm,big,a,b,bw=words()
    def mk(under='',ug=None,over='',m=None,c=None,rim='#ffffff',dd='',**k):return make(sm,big,a,b,m or WH(sm),c or GO(big),SW if m is None else SD,SD,rim=rim,under=under,ug=ug,over=over,defs=HL+dd,**k)
    g,s,h=car('svj2_c.png',140,-92,270);V[1]=mk(under=s,ug=g)
    for i,(p,k,sk,pl,extra) in {2:('gold',.95,0,0,{}),3:('black',.95,0,0,{}),4:('gold',.95,1,0,{}),5:('black',.95,1,0,{}),6:('black',.95,0,1,{}),7:('red',.95,0,0,{}),8:('black',.95,0,0,dict(rim=None,out=8)),9:('black',1.28,0,0,{})}.items():
        g,s,gl=dcar(288,14 if k<1 else 18,k,p);u='';G=[g]
        if sk:g2,s2=city2(82,BACK,30);G.append(g2);u=s2+P(g.buffer(5,join_style=2,mitre_limit=2),'#07080c')
        ov=gl
        if pl:
            q=box(150,208,410,252);G.append(q.buffer(4));ov+=P(q.buffer(4),'#07080c')+P(q,'#f3f3ef')+P(q.buffer(-4,join_style=2),'#c8141e')+PLT
        V[i]=mk(under=u+s,ug=U(G),over=ov,**extra)
    g,s,gl=dcar(288,14,.95,'gold');V[10]=mk(under=s,ug=g,over=gl,m=GO(sm,2.6),c=fc(big,'#ffffff',4,W3))
    return V
if __name__=='__main__':sheet(r3(),'r3')

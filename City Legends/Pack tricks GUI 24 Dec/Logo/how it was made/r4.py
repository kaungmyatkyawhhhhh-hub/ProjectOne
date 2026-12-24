from r3 import *
P2={'gold':dict(t='#ffe37a',m='#ffb91f',l='#d97a00',d='#7a3f00',h='#fff6cf',s='#a85a00'),
'red':dict(t='#ff6a5e',m='#e0202c',l='#9c0f1a',d='#4d070d',h='#ffd5cf',s='#7d0c15'),
'white':dict(t='#ffffff',m='#dfe5f0',l='#98a3bb',d='#4b5570',h='#ffffff',s='#7c88a3'),
'orange':dict(t='#ffa564',m='#f5690f',l='#b23c00',d='#5a1d00',h='#ffe0c4',s='#8a2e00')}
def car4(cx,by,k,pal,gloss=1,idp='c'):
    c=P2[pal];tr=lambda g:AF(g,[k,0,0,k,cx,by]);yy=lambda v:by+v*k;df=''
    def G_(n,st,y0,y1):
        nonlocal df;df+=grad(idp+n,st,yy(y0),yy(y1));return f'url(#{idp+n})'
    body=full([(0,-128),(56,-126),(78,-119),(112,-80),(146,-72),(161,-54),(170,-20),(172,24),(160,42),(0,48)])
    wing=full([(0,-157),(112,-153),(130,-161),(135,-134),(112,-142),(0,-146)]);post=both([(50,-148),(62,-148),(74,-118),(58,-118)])
    mir=both([(108,-88),(118,-90),(126,-105),(156,-110),(168,-99),(161,-86),(128,-83),(116,-78)])
    glass=full([(0,-120),(52,-118),(70,-111),(99,-78),(60,-71),(0,-68)]);roof=full([(0,-128),(56,-126),(78,-119),(70,-111),(52,-118),(0,-120)])
    side=both([(78,-119),(112,-80),(146,-72),(136,-66),(104,-73),(70,-111)])
    fend=both([(112,-74),(146,-71),(159,-54),(148,-55),(94,-41),(80,-26),(92,-60)])
    hood=full([(0,-66),(50,-68),(40,-34),(22,-2),(0,4)]);cre=both([(50,-68),(60,-69),(50,-34),(30,2),(22,-2),(40,-34)])
    vent=both([(66,-54),(84,-59),(75,-36),(58,-20)])
    lamp=both([(90,-36),(150,-51),(158,-34),(151,-18),(114,-12),(96,-20)]);lite=both([(98,-33),(149,-46),(154,-34),(118,-25)]);lit2=both([(110,-21),(147,-28),(144,-22),(118,-17)])
    gr=both([(54,14),(92,2),(158,-6),(163,18),(148,30),(84,34),(64,28)]);mid=full([(0,24),(44,21),(54,38),(0,41)])
    slat=U([both([(60,a),(162,a-6),(162,a-3.4),(60,a+2.6)]) for a in(13,21,29)]).intersection(gr.buffer(-3))
    fin=both([(104,1),(112,0),(122,32),(112,33)]);spl=full([(0,46),(160,38),(176,26),(180,34),(164,50),(0,58)])
    ty=both([(120,38),(166,32),(166,66),(158,72),(126,72),(120,66)])
    refl=both([(8,-62),(26,-63),(20,-34),(6,-12)]);r2_=both([(112,-68),(140,-67),(128,-62),(98,-54),(100,-60)])
    sil=U([body,wing,post,mir,spl,ty]).buffer(0)
    bg=G_('b',[(0,c['t']),(.45,c['m']),(1,c['l'])],-128,46);hg=G_('h',[(0,c['m']),(.5,c['t']),(1,c['h'])],-68,4);gg=G_('g',[(0,'#5d77a8'),(.45,'#1c2740'),(1,'#07090f')],-120,-68);fg=G_('f',[(0,c['h']),(.35,c['t']),(1,c['m'])],-74,-26)
    e=lambda g,w=3:g.difference(T(g,0,w))
    o=[(sil,'#07080c'),(ty,'#14161d'),(U([box(x,38,x+3,72) for x in range(-164,166,9)]).intersection(ty),'#2b303c'),(post,c['s']),(wing,c['l']),(e(wing,4),c['h']),(mir,c['m']),(e(mir,5),c['h']),(body,bg),(side,c['l']),(roof,c['m']),(e(roof),c['h']),(fend,fg),(hood,hg),(cre,c['s']),(vent,'#07080c'),(glass,gg),
     (Polygon([(-44,-119),(-16,-120),(-46,-70),(-78,-74)]).intersection(glass),'#a9c3ee'),(Polygon([(-6,-120),(3,-120),(-25,-69),(-34,-70)]).intersection(glass),'#a9c3ee'),
     (gr,'#07080c'),(slat,'#343b4e'),(fin,c['m']),(mid,'#07080c'),(e(gr.buffer(2.6,join_style=2).difference(gr),40),c['h']),(spl,'#1b1f2b'),(e(spl,3),c['m']),(lamp,'#07080c'),(lite,'#fffdf0'),(lit2,'#ffd35a')]
    if gloss:o+=[(refl,'#fff'),(r2_,'#fff')]
    s=''.join(P(tr(g),f,'opacity=".75"' if f=='#a9c3ee' else ('opacity=".55"' if f=='#fff' else '')) for g,f in o)
    gl=''
    for q in polys(tr(lite)):
        x,y=q.centroid.coords[0];gl+=f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{50*k:.1f}" ry="{27*k:.1f}" fill="url(#hl)"/><path d="M{x-70*k:.1f} {y:.1f}L{x:.1f} {y-2.4*k:.1f}L{x+70*k:.1f} {y:.1f}L{x:.1f} {y+2.4*k:.1f}Z" fill="#fff" opacity=".9"/>'
    return tr(sil),s,gl,df
if __name__=='__main__':
    V={}
    for i,p in enumerate(P2):
        g,s,gl,df=car4(200,170,1,p,idp=f'k{i}');x0,y0,x1,y1=g.bounds;V[i+1]=(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x0-8} {y0-8} {x1-x0+16} {y1-y0+16}"><defs>{HL}{df}</defs>{s}{gl}</svg>',(x1-x0+16)/(y1-y0+16))
    sheet(V,'c4',2)

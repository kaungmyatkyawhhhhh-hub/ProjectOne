from r6 import *
def hero(col,x,y,w,idp):
    f=f'hero_{col}_c.png';g,s,h=car(f,x,y,w);k=w/1245;gl=''
    for a,b,r in((480,268,1),(95,275,.55)):
        X,Y=x+a*k,y+b*k;gl+=f'<ellipse cx="{X:.1f}" cy="{Y:.1f}" rx="{150*r*k:.1f}" ry="{88*r*k:.1f}" fill="url(#hl)"/><path d="M{X-230*r*k:.1f} {Y:.1f}L{X:.1f} {Y-7*k:.1f}L{X+230*r*k:.1f} {Y:.1f}L{X:.1f} {Y+7*k:.1f}Z" fill="#fff" opacity=".9"/>'
    # wheel centre: plain, no maker's badge
    gl+=''.join(f'<circle cx="{x+a*k:.1f}" cy="{y+b*k:.1f}" r="{r*k:.1f}" fill="#2a2d36"/>' for a,b,r in((779,327,24),(1206,192,11)))
    return g,s,gl,h
def emb3(col='gold',w=430,dx=0,y=None,sky=1,disc=0,h1=66,h2=112,front=0,idp='h'):
    sm,big,a,b,cx=let('std',h1,h2);h=w*408/942;y=(26-h) if y is None else y;g,s,gl,_=hero(col,cx-w/2+dx,y,w,idp);dd=HL;G=[g];u=''
    if disc:c=Point(cx,-52).buffer(172,quad_segs=48).intersection(box(-999,-999,999,40));G.append(c);dd+=grad(idp+'sun',[(0,'#ffe07a'),(.45,'#ff9d1f'),(1,'#d3222e')],-230,40);u+=P(c,f'url(#{idp}sun)')
    if sky:g2,s2=ygn(cx,h=-14);G.append(g2);u+=s2
    car_=P(g.buffer(5,join_style=2,mitre_limit=2),'#07080c')+s+gl
    if not front:u+=car_
    return make(sm,big,a,b,WH(sm),GO(big),SW,SD,rim='#ffffff',under=u,ug=U(G),over=car_ if front else '',defs=dd)
def big9(h1=82,h2=104,k=.9,by=-46,pal='gold',plate=1,idp='b'):
    import r5;o=r5.let;import r6;r6.let=lambda *a,**kw:o(a[0] if a else 'std',h1,h2,kw.get('lean',.2))
    try:return emb2(k=k,by=by,pal=pal,plate=plate,idp=idp)
    finally:r6.let=o
def r6_():
    return {1:emb2(plate=1,pal='gold',idp='q1'),2:big9(idp='q2'),3:big9(pal='red',idp='q3'),4:big9(k=1.08,by=-50,idp='q4'),5:emb3(idp='q5'),6:emb3('red',idp='q6'),7:emb3('gold',sky=0,idp='q7'),8:emb3('red',sky=0,disc=1,idp='q8'),9:emb3('gold',w=520,dx=-24,h1=82,h2=104,idp='q9'),10:emb3('red',w=520,dx=-24,h1=82,h2=104,idp='q10')}
if __name__=='__main__':sheet(r6_(),'r6')

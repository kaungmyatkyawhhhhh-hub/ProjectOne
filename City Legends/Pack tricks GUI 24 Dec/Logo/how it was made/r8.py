from r7 import *
def flat(cx,h=0,col='#34456f'):
    g,_=ygn(cx,h=h);s=P(g,col)+P(g.difference(T(g,0,3.2)),'#ffc21f')
    s+=P(Point(cx-187,-128+h).buffer(14),'#ffe9a0')+P(U([LineString([(cx-187,-128+h),(cx-187,-137+h)]).buffer(1.6),LineString([(cx-187,-128+h),(cx-180,-124+h)]).buffer(1.6)]),'#1a2136')
    s+=P(U([box(cx+x,y,cx+x+13,y+15) for x in(188,212) for y in(-88+h,-58+h,-28+h)]),'#ffd35a')
    return g,s
def fin(col='gold',w=430,dx=0,dy=0,sky=0,h1=88,h2=104,skh=-22,idp='f'):
    sm,big,a,b,cx=let('std',h1,h2);h=w*408/942;y=24-h+dy;g,s,gl,_=hero(col,cx-w/2+dx,y,w,idp);G=[g];u=''
    if sky:g2,s2=flat(cx+4,skh);G.append(g2);u=s2
    u+=P(g.buffer(5,join_style=2,mitre_limit=2),'#07080c')+s+gl
    return make(sm,big,a,b,WH(sm),GO(big),SW,SD,rim='#ffffff',under=u,ug=U(G),defs=HL)
def r7_():
    return {1:emb3('gold',sky=0,idp='s1'),2:fin(idp='s2'),3:fin(sky=1,idp='s3'),4:big9(h1=88,pal='red',idp='s4'),5:fin('red',idp='s5'),6:fin('red',sky=1,idp='s6')}
if __name__=='__main__':sheet(r7_(),'r7f',3)

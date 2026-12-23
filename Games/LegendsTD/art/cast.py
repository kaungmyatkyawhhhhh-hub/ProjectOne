# The cast: five units, three enemies, what they throw, the crate, and the icons. Uses the drawing tools of silbon.py.
# blender -b -P cast.py -- outdir            -> preview pictures and icons      GAME=cast ... -> cast.glb
# Front = -Y, feet at z 0. A character's right hand is at -X. Names: Kind_Part. Units are 5 to 6 tall and get their size in the game.
import os,sys
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"silbon.py"),encoding="utf-8").read()
exec(src[:src.index("# LEGS:")]); a=src.index("def onemat():"); exec(src[a:src.index('if "GAME" in os.environ')])
from mathutils import Matrix
for k,c in dict(tan=(222,160,112),tan2=(190,122,84),white=(250,246,236),cream=(240,226,196),black=(34,28,34),red=(206,44,48),red2=(150,28,40),blue=(52,96,176),blue2=(34,62,124),navy=(44,50,84),gold=(248,190,62),gold2=(204,138,34),brown=(120,76,48),brown2=(84,52,36),hatc=(232,196,120),hatd=(196,150,80),grey=(196,196,206),grey2=(158,158,174),pink=(236,120,150),pink2=(204,82,122),purple=(126,82,176),purple2=(92,56,140),capy=(170,114,70),capy2=(136,88,54),capy3=(98,62,44),orange=(255,146,34),orange2=(232,112,20),leaf=(86,166,62),teal=(40,170,160),beak=(255,186,50),chu=(104,132,112),chu2=(74,98,88),chu3=(150,172,142),bone=(244,236,214),burlap=(196,146,88),burlap2=(158,110,62),burlap3=(224,180,122),eyew=(255,250,225),wood=(166,108,64),wood2=(116,72,46),hot=(255,70,60)).items(): M[k]=mat(k,c)
def rb(c,s,m,b=.14,top=1,rot=(0,0,0),seg=3):
    """rounded block; top = how much narrower the top is"""
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts:
        k=top if v.co.z>0 else 1; v.co=V((v.co.x*s[0]*k,v.co.y*s[1]*k,v.co.z*s[2]))
    bmesh.ops.bevel(bm,geom=list(bm.edges),offset=min(b,min(s)*.48),segments=seg,profile=.5,affect="EDGES")
    R=Euler([math.radians(r) for r in rot]).to_matrix()
    for v in bm.verts: v.co=R@v.co+V(c)
    return obj("r",bm,[m])
def ring(c,r,th,m,n=20,ax="z",sq=1,arc=1):
    p=[]
    for t in range(int(n*arc)+1):
        a=t/n*math.tau; u,w=math.cos(a)*r,math.sin(a)*r*sq; p.append((*(V(c)+V({"z":(u,w,0),"y":(u,0,w),"x":(0,u,w)}[ax])),th))
    return tube("g",p,[m],7)
def disc(z0,rows,ms,n=24,wave=0,c=(0,0)):
    """turned shape from (radius, height) rows, optional wavy brim"""
    bm=bmesh.new(); R=[]
    for r,z in rows: R.append([bm.verts.new((c[0]+math.cos(t/n*math.tau)*r,c[1]+math.sin(t/n*math.tau)*r,z0+z+(wave*max(0,r-1)*math.cos(2*t/n*math.tau)))) for t in range(n)])
    for i in range(len(R)-1):
        for t in range(n):
            f=bm.faces.new((R[i][t],R[i][(t+1)%n],R[i+1][(t+1)%n],R[i+1][t])); f.material_index=min(i,len(ms)-1) if len(ms)>1 else 0
    bm.faces.new(R[0]); bm.faces.new(R[-1]); return obj("d",bm,ms)
def face(z,y,w=.27,brow=0,lid=None,s=1):
    r=[]
    for k in(-1,1):
        r+=[ball("e",(k*w,y,z),(.115*s,.05,.185*s),"black",12),ball("e",(k*w-.035,y-.042,z+.07*s),(.04*s,.02,.055*s),"white",8)]
        if brow: r.append(tube("b",[(k*(w-.17),y-.03,z+.26+brow,.045),(k*(w+.15),y-.03,z+.32-brow,.04)],[lid or "black"],6))
    return r
def human(skin,shirt,pants,shoe,hand=None):
    b=[]
    for k in(-1,1): b+=[rb((k*.51,0,1.12),(.95,.96,1.75),pants),rb((k*.51,-.1,.2),(1.0,1.24,.44),shoe,.16),rb((k*.51,-.1,.04),(1.04,1.28,.12),"brown2",.04)]
    b+=[rb((0,0,3),(2.02,1.04,2.04),shirt,.2)]
    return b
def arm(k,skin,shirt,cuff,y=0): return [rb((k*1.53,y,3.35),(.95,.98,1.4),shirt,.2),rb((k*1.53,y,2.62),(1.02,1.05,.24),cuff,.09),rb((k*1.53,y,2.22),(.84,.86,.7),skin,.2)]
def head(skin): return [rb((0,0,4.68),(1.3,1.24,1.26),skin,.4,seg=5)]
# ---- LLANERO: man of the plains. Straw hat, striped poncho, slingshot
def llanero():
    b=human("tan","white","blue2","brown")+arm(1,"tan","white","cream")
    b+=[rb((0,0,3.52),(2.42,1.36,1.2),"red",.24,.86)]
    for z,m in((3.18,"gold"),(3.0,"red2")): b.append(rb((0,0,z),(2.47,1.41,.13),m,.05))
    b+=[tube("f",[(-1.15+i*.255,k*.7,2.94,.05),(-1.15+i*.255,k*.72,2.68,.03)],["cream"],5) for i in range(10) for k in(-1,1)]
    b+=[rb((0,0,2.1),(2.1,1.12,.28),"brown2",.08),rb((0,-.58,2.1),(.52,.14,.4),"gold",.09),rb((0,-.66,2.1),(.26,.06,.18),"brown2",.04),rb((.78,-.5,1.86),(.5,.34,.52),"brown",.12),rb((.78,-.68,1.98),(.54,.06,.22),"brown2",.04)]
    b+=[ring((0,0,4.08),.62,.14,"blue",16,"z",.92),rb((.1,-.66,3.84),(.34,.16,.44),"blue",.08,.7,(0,0,0))]
    join("Llanero_Body",b)
    h=head("tan")+face(4.74,-.62,.28,.02,"brown2")+[tube("m",[(-.42,-.62,4.3,.04),(-.2,-.7,4.42,.1),(0,-.7,4.4,.07),(.2,-.7,4.42,.1),(.42,-.62,4.3,.04)],["brown2"],8),ball("n",(0,-.68,4.55),(.12,.12,.1),"tan2",10)]
    h+=[ball("q",(k*.66,0,4.68),(.09,.16,.2),"tan",10) for k in(-1,1)]+[rb((k*.6,.05,4.86),(.14,.7,.5),"brown2",.06) for k in(-1,1)]
    t=[disc(5.3,[(.7,-.1),(1.5,-.07),(1.6,0),(1.5,.06),(.74,.06),(.73,.34),(.63,.82),(.42,.96),(.12,.88)],["hatd","hatd","hatd","hatc","hatc","hatc","hatc","hatc"],28,.14),disc(5.38,[(.73,-.02),(.79,.03),(.77,.22),(.68,.27)],["red"],24)]
    for o in t: o.data.transform(Matrix.Translation((0,.12,5.3))@Matrix.Rotation(math.radians(-9),4,"X")@Matrix.Translation((0,0,-5.3)))
    h+=t+[rb((0,.02,5.16),(1.2,1.16,.3),"brown2",.12)]
    join("Llanero_Head",h)
    s=(-1.53,-.62,2.1); r=arm(-1,"tan","white","cream")+[tube("w",[(s[0],s[1]+.3,1.7,.12),(s[0],s[1],2.35,.12)],["wood2"],8)]
    r+=[tube("w",[(s[0],s[1],2.3,.12),(s[0]+k*.36,s[1]-.1,2.66,.1),(s[0]+k*.4,s[1]-.16,3.1,.1)],["wood2"],8) for k in(-1,1)]+[tube("w",[(s[0]+k*.4,s[1]-.16,3.0,.04),(s[0],s[1]+.42,2.92,.05)],["red"],6) for k in(-1,1)]+[ball("p",(s[0],s[1]+.4,2.92),(.15,.12,.12),"brown",8)]
    join("Llanero_ArmR",r)
# ---- ABUELA: grandma with the flying slipper
def abuela():
    b=[rb((k*.42,-.12,.22),(.62,1.05,.4),"pink2",.16) for k in(-1,1)]+[ball("p",(k*.42,-.6,.42),(.17,.12,.14),"white",8) for k in(-1,1)]+[rb((k*.42,0,.62),(.44,.46,.7),"cream",.14) for k in(-1,1)]
    b+=[disc(0,[(.9,.62),(1.42,.6),(1.46,.72),(1.18,1.5),(.98,2.2)],["purple2","purple","purple"],24),ring((0,0,.82),1.44,.07,"pink",24)]
    b+=[ball("d",(math.cos(t)*r,math.sin(t)*r,z),(.09,.09,.09),"pink",6) for z,r,o in((1.15,1.33,0),(1.65,1.18,.3)) for t in[o+i/9*math.tau for i in range(9)]]
    b+=[rb((0,0,3),(1.96,1.06,1.9),"purple",.26),rb((0,-1.27,1.42),(1.3,.12,1.4),"white",.05,.84,(-16,0,0)),rb((0,-.58,2.9),(1.1,.1,1.1),"white",.05),rb((0,-1.34,1.36),(.66,.1,.42),"cream",.04,1,(-16,0,0)),rb((0,-1.38,1.54),(.7,.08,.09),"pink",.03,1,(-16,0,0)),rb((0,0,2.2),(2.04,1.14,.2),"white",.07)]
    b+=[rb((0,.02,3.66),(2.3,1.36,.66),"pink",.26,.8)]+[ball("s",(-1.1+i*.245,-.7,3.34),(.12,.08,.12),"pink2",8) for i in range(10)]+[ball("j",(0,-.72,3.62),(.15,.08,.15),"gold",10)]+arm(1,"tan","purple","pink")
    join("Abuela_Body",b)
    h=head("tan")+face(4.72,-.62,.29,-.07,"grey2")+[ring((k*.29,-.7,4.7),.24,.035,"gold",16,"y") for k in(-1,1)]+[tube("g",[(-.07,-.71,4.74,.03),(.07,-.71,4.74,.03)],["gold"],5),ball("n",(0,-.7,4.5),(.12,.12,.1),"tan2",10),tube("m",[(-.17,-.64,4.24,.035),(0,-.66,4.3,.035),(.17,-.64,4.24,.035)],["red2"],6)]
    h+=[ball("k",(k*.42,-.6,4.42),(.13,.05,.09),"pink",8) for k in(-1,1)]
    h+=[ball("h",(0,.12,4.98),(.8,.74,.56),"grey",18),ball("h",(0,.34,5.72),(.42,.42,.38),"grey",16),ring((0,.3,5.42),.3,.09,"pink",14)]+[ball("h",(k*.52,-.32,5.12),(.3,.34,.26),"grey",12) for k in(-1,1)]+[tube("w",[(-.5,.3,5.42,.045),(.55,.36,5.98,.045)],["gold"],6),ball("w",(.58,.36,6.0),(.1,.1,.1),"red",8)]
    join("Abuela_Head",h)
    r=arm(-1,"tan","purple","pink")+[rb((-1.53,-.5,1.98),(.6,1.5,.17),"pink2",.08,1,(-24,0,0)),rb((-1.53,-.78,2.2),(.66,.46,.3),"pink",.12,1,(-24,0,0)),ball("p",(-1.53,-.92,2.38),(.15,.14,.13),"white",8)]
    join("Abuela_ArmR",r)
# ---- CAPYBARA: calm, with a basket of oranges
def capybara():
    b=[ball("b",(0,.45,1.75),(1.22,1.85,1.2),"capy",22),ball("b",(0,-.35,1.55),(1.02,1.1,1.05),"capy3" if 0 else "capy2",18),ball("b",(0,1.4,1.65),(1.1,1.0,1.08),"capy",18)]
    for x in(-.66,.66):
        for y in(-.62,1.5): b+=[rb((x,y,.5),(.56,.6,1.0),"capy2",.2),rb((x,y-.12,.12),(.62,.74,.24),"capy3",.1)]
    b+=[disc(2.55,[(.7,0),(.86,.06),(.98,.72),(1.02,.8),(.9,.82),(.82,.55)],["wood2","wood","hatc","hatc","brown2"],18,0,(0,.75))]+[tube("w",[(math.cos(t)*.92,.75+math.sin(t)*.92,2.66,.045),(math.cos(t)*1.0,.75+math.sin(t)*1.0,3.3,.045)],["hatc"],5) for t in[i/14*math.tau for i in range(14)]]
    for x,y,z in((-.42,.5,3.36),(.4,.45,3.38),(0,1.12,3.4),(.02,.62,3.72),(-.5,1.1,3.34),(.52,1.08,3.34)): b+=[ball("o",(x,y,z),(.36,.36,.34),"orange",12),ball("l",(x+.05,y,z+.34),(.13,.07,.04),"leaf",6)]
    b+=[ring((0,.75,1.75),1.28,.09,"red",24,"y",.98)]
    join("Capybara_Body",b)
    h=[rb((0,-1.55,2.72),(1.22,1.5,1.12),"capy",.36,.9,seg=5),rb((0,-2.12,2.52),(1.08,.86,.84),"capy2",.3,seg=5),rb((0,-2.5,2.74),(.62,.2,.34),"capy3",.1)]+[ball("n",(k*.17,-2.6,2.76),(.08,.05,.09),"black",8) for k in(-1,1)]
    h+=[tube("m",[(0,-2.58,2.52,.03),(0,-2.56,2.32,.03)],["capy3"],5)]+[tube("m",[(0,-2.56,2.32,.03),(k*.24,-2.48,2.24,.03),(k*.36,-2.36,2.3,.025)],["capy3"],5) for k in(-1,1)]
    for k in(-1,1): h+=[ball("e",(k*.6,-1.72,2.96),(.07,.18,.15),"black",12),ball("e",(k*.65,-1.79,3.0),(.03,.05,.05),"white",6),rb((k*.61,-1.7,3.06),(.12,.44,.14),"capy2",.05),rb((k*.46,-1.0,3.34),(.3,.18,.36),"capy2",.09),rb((k*.46,-1.07,3.32),(.17,.1,.2),"capy3",.05)]
    h+=[ball("o",(0,-1.45,3.62),(.42,.42,.38),"orange",16),ball("l",(.12,-1.45,4.02),(.24,.11,.05),"leaf",8),tube("s",[(0,-1.45,3.96,.04),(0,-1.45,4.1,.04)],["wood2"],5)]
    join("Capybara_Head",h)
# ---- GALLO: the champion rooster
def gallo():
    b=[ball("b",(0,.1,2.35),(1.12,1.4,1.2),"red2",22),ball("b",(0,-.5,2.55),(.95,.95,1.1),"red",20),ball("b",(0,-.3,3.3),(.66,.66,.8),"orange",16)]
    for i in range(12):
        t=i/12*math.tau; b.append(tube("f",[(math.cos(t)*.5,-.3+math.sin(t)*.5,3.5,.17),(math.cos(t)*.78,-.35+math.sin(t)*.78,2.98,.19),(math.cos(t)*.86,-.38+math.sin(t)*.86,2.6,.03)],["gold" if i%2 else "orange"],7,.6))
    for i,(x,m) in enumerate(((-.62,"teal"),(-.3,"navy"),(0,"teal"),(.3,"navy"),(.62,"teal"),(-.45,"blue2"),(.45,"blue2"))):
        k=1 if i<5 else .74; b.append(tube("t",[(x*.5,1.0,2.6,.2),(x*.9,1.75*k+.2,3.7*k+.4,.3),(x*1.3,2.4*k+.2,4.3*k+.2,.28),(x*1.6,2.95*k,3.8*k,.05)],[m],8,.5))
    for x in(-.45,.45): b+=[ball("l",(x,.05,1.4),(.36,.42,.55),"red2",12),tube("l",[(x,.05,1.1,.13),(x,.05,.25,.12)],["beak"],8)]+[tube("c",[(x,.0,.18,.12),(x+d*.3,-.5,.1,.1),(x+d*.38,-.68,.05,.02)],["beak"],6) for d in(-1,0,1)]+[tube("c",[(x,.05,.18,.1),(x,.45,.08,.03)],["beak"],6)]
    b+=[ring((0,.05,1.98),1.16,.17,"brown2",24,"z",1.18),disc(0,[(.05,0),(.05,0)],["gold"],6) if 0 else rb((0,-1.3,2.0),(1.0,.2,.66),"gold",.16,1,(-8,0,0)),rb((0,-1.41,2.0),(.6,.1,.36),"gold2",.1,1,(-8,0,0)),ball("j",(0,-1.47,2.0),(.14,.08,.14),"red",10)]+[rb((k*.82,-.95,1.99),(.36,.18,.42),"gold",.1,1,(0,0,k*40)) for k in(-1,1)]
    join("Gallo_Body",b)
    h=[ball("h",(0,-.45,4.35),(.6,.64,.62),"orange",18),tube("n",[(0,-.4,3.6,.62),(0,-.42,4.1,.55)],["orange"],14)]
    h+=[tube("k",[(0,-.95,4.36,.24),(0,-1.25,4.32,.17),(0,-1.55,4.2,.03)],["beak"],10),tube("k",[(0,-.92,4.18,.16),(0,-1.22,4.1,.09),(0,-1.36,4.08,.02)],["gold2"],8)]
    for y,z,r in((-.85,4.95,.24),(-.5,5.12,.32),(-.12,5.1,.3),(.2,4.9,.24)): h.append(ball("c",(0,y,z),(.13,r*.85,r*1.15),"hot",12))
    for k in(-1,1): h+=[ball("w",(k*.16,-.98,3.86),(.12,.13,.28),"hot",10),ball("e",(k*.42,-.84,4.5),(.13,.1,.17),"eyew",12),ball("e",(k*.44,-.92,4.5),(.075,.06,.11),"black",10),tube("b",[(k*.18,-1.0,4.66,.05),(k*.58,-.78,4.8,.045)],["red2"],6)]
    join("Gallo_Head",h)
    for k,n in((1,"ArmL"),(-1,"ArmR")):
        join("Gallo_"+n,[ball("w",(k*1.08,.1,2.6),(.2,.72,.62),"red",14)]+[tube("f",[(k*1.14,-.25+i*.3,2.6,.17),(k*1.24,.15+i*.34,2.1,.19),(k*1.16,.5+i*.36,1.75+i*.1,.03)],[m],7,.7) for i,m in enumerate(("orange","gold","teal","navy"))])
# ---- CHUPACABRA: fast claws, spikes, glowing eyes
def chupa():
    b=[ball("b",(0,.45,2.3),(.98,1.05,1.1),"chu",20),ball("b",(0,-.15,3.05),(1.12,.95,.95),"chu",20),ball("b",(0,-.55,2.75),(.78,.62,.95),"chu3",18)]+[tube("r",[(-.5,-1.0+abs(z-2.8)*.2,z,.045),(0,-1.16+abs(z-2.8)*.2,z-.06,.05),(.5,-1.0+abs(z-2.8)*.2,z,.045)],["chu2"],5) for z in(2.35,2.65,2.95)]
    for x in(-.66,.66): b+=[ball("l",(x,.3,1.5),(.5,.62,.75),"chu",14),tube("l",[(x,.55,1.1,.3),(x*1.05,.45,.55,.22),(x*1.05,.1,.22,.24)],["chu2"],10),rb((x*1.05,-.25,.17),(.56,.95,.32),"chu",.14)]+[tube("c",[(x*1.05+d*.18,-.65,.18,.1),(x*1.05+d*.2,-.98,.07,.015)],["bone"],6) for d in(-1,0,1)]
    for y,z,l in((.35,3.85,.75),(.85,3.45,.95),(1.2,2.85,.95),(1.35,2.2,.75),(1.25,1.6,.5)): b+=[tube("s",[(k*.24,y-.1,z-.2,.2),(k*.34,y+l*.45,z+l*.42,.1),(k*.36,y+l*.8,z+l*.55,.012)],["bone"],7) for k in(-1,1)]
    b+=[tube("t",[(0,1.2,1.7,.3),(0,1.9,1.2,.22),(.2,2.5,1.25,.14),(.4,2.9,1.7,.02)],["chu2"],9),rb((0,.1,1.72),(1.72,1.62,.62),"blue2",.24)]+[tube("q",[(x,-.74,1.5,.12),(x*1.05,-.74,1.2,.02)],["blue2"],5,.5) for x in(-.7,-.45,-.2,.2,.45,.7)]+[ring((0,.1,1.98),.95,.08,"brown2",20,"z",.92),rb((0,-.78,1.98),(.34,.12,.28),"gold",.07)]
    join("Chupacabra_Body",b)
    h=[ball("h",(0,-.75,4.2),(.86,.86,.74),"chu",20),rb((0,-1.42,3.98),(.92,.9,.6),"chu",.26,.86,seg=4),rb((0,-1.3,3.58),(.78,.86,.3),"chu2",.13),rb((0,-1.36,3.76),(.72,.8,.2),"red2",.06)]+[ball("n",(k*.16,-1.86,4.12),(.08,.06,.07),"black",8) for k in(-1,1)]
    h+=[tube("f",[(x,-1.74+abs(x)*.25,3.84,.08),(x,-1.78+abs(x)*.25,3.84-l,.01)],["bone"],6) for x,l in((-.32,.46),(-.12,.2),(.12,.2),(.32,.46))]+[tube("f",[(x,-1.62,3.62,.06),(x,-1.66,3.84,.01)],["bone"],6) for x in(-.22,0,.22)]
    for k in(-1,1): h+=[ball("e",(k*.44,-1.3,4.4),(.27,.2,.27),"black",12),tube("b",[(k*.14,-1.52,4.5,.08),(k*.72,-1.18,4.82,.09)],["chu2"],7),tube("q",[(k*.62,-.5,4.6,.24),(k*1.1,-.2,5.1,.2),(k*1.42,.05,5.7,.02)],["chu"],9,.5),tube("q",[(k*.7,-.58,4.7,.12),(k*1.1,-.3,5.1,.11),(k*1.34,-.05,5.5,.01)],["pink2"],7,.4)]
    h+=[tube("s",[(0,y,z,.15),(0,y+l*.5,z+l,.012)],["bone"],6) for y,z,l in((-.8,4.85,.55),(-.4,4.8,.7),(0,4.55,.7))]
    join("Chupacabra_Head",h); join("Chupacabra_Glow",[ball("e",(k*.45,-1.46,4.4),(.17,.1,.17),"hot",12) for k in(-1,1)])
    for k,n in((1,"ArmL"),(-1,"ArmR")):
        join("Chupacabra_"+n,[ball("a",(k*1.12,-.15,3.3),(.42,.44,.46),"chu",14),tube("a",[(k*1.2,-.15,3.3,.32),(k*1.42,-.1,2.5,.24),(k*1.38,-.55,1.95,.25),(k*1.36,-.85,1.7,.3)],["chu","chu2"],10),tube("s",[(k*1.42,.05,2.6,.12),(k*1.56,.5,2.8,.01)],["bone"],6)]+[tube("c",[(k*1.36+d*.2,-1.0,1.6,.1),(k*1.36+d*.26,-1.36,1.4,.08),(k*1.36+d*.24,-1.55,1.1,.01)],["bone"],6) for d in(-1,0,1)])
# ---- ENEMIES: things that climb out of his bag
def eyes(z,y,w,s,m="eyew",tilt=.12):
    r=[]
    for k in(-1,1): r+=[ball("e",(k*w,y,z),(.24*s,.1,.27*s),"black",14),ball("e",(k*w,y-.06,z),(.17*s,.08,.2*s),m,12),ball("e",(k*(w-.03),y-.13,z-.02),(.07*s,.04,.1*s),"black",8),tube("b",[(k*(w-.26*s),y-.1,z+.18*s,.07*s),(k*(w+.26*s),y-.02,z+(.18+tilt*2)*s,.06*s)],["burlap2"],7)]
    return r
def enemies():
    b=[tube("s",[(0,0,.55,.7),(0,0,.95,1.2),(0,0,1.7,1.32),(0,.03,2.5,1.06),(0,.05,3.0,.5),(0,.05,3.22,.34)],["burlap"],18,.92,0,.12),tube("s",[(0,.05,3.2,.34),(.03,.05,3.55,.62),(.08,.08,3.8,.78)],["burlap3"],14,1,.18,.2,cap=False),ring((0,.05,3.18),.4,.12,"rope",16),tube("r",[(.3,-.25,3.16,.08),(.52,-.5,2.8,.07),(.5,-.62,2.45,.09)],["rope"],6)]
    b+=eyes(2.05,-1.1,.42,1.25)+[lay("p",(-.62,-.98,1.15),.32,.3,"red",(-.45,-1,0),.05),lay("p",(1.12,.1,1.9),.3,.34,"teal",(1,.1,0),.08)]+[tube("t",[(x,-1.16-.04*(1-abs(x)),1.42+.1*abs(x),.05),(x+.12,-1.16,1.3+.1*abs(x),.05)],["brown2"],5) for x in(-.36,-.12,.12,.36)]
    join("Sack_Body",b)
    f=[tube("l",[(0,0,.0,.2),(0,0,-.55,.17)],["burlap2"],9),rb((0,-.14,-.68),(.52,.8,.32),"brown2",.14)]
    join("Foot",f) # hangs down from its own joint at 0,0,0
    h=[disc(1.95,[(.8,-.06),(1.9,-.05),(2.02,.04),(1.92,.12),(1.02,.1),(1.0,.45),(.84,1.2),(.56,1.46),(.18,1.36)],["hatd","hatd","hatd","hatc","hatc","hatc","hatc","hatc"],28,.12),disc(2.0,[(1.03,.04),(1.09,.1),(1.05,.4),(.98,.44)],["blue"],24),tube("f",[(.92,.1,2.25,.08),(1.15,.25,3.05,.2),(1.1,.4,3.85,.02)],["red"],7,.3)]
    h+=[ball("i",(0,.05,1.25),(1.0,.92,.86),"brown2",18),rb((0,-.86,.82),(.62,.1,.12),"cream",.05)]+eyes(1.3,-.86,.4,1.45,"gold")
    join("Hat_Body",h)
    g=[tube("s",[(0,0,.7,1.2),(0,0,1.3,1.95),(0,0,2.8,2.2),(0,.05,4.2,1.85),(0,.05,5.0,1.0),(0,.05,5.3,.62)],["burlap2"],22,.88,0,.14),tube("s",[(0,.05,5.28,.62),(0,.05,5.75,1.0),(.05,.05,6.05,1.2)],["burlap"],18,1,.25,.2,cap=False),ring((0,.05,5.25),.72,.18,"rope",18)]
    g+=eyes(3.75,-1.72,.62,1.7,"hot",.2)+[tube("m",[(-1.0,-1.9,2.6,.1),(-.5,-2.08,2.42,.13),(0,-2.12,2.52,.13),(.5,-2.08,2.42,.13),(1.0,-1.9,2.6,.1)],["black"],8)]+[tube("t",[(x,-2.14,2.56,.12),(x,-2.18,2.24+.04*(i%2),.02)],["bone"],6) for i,x in enumerate((-.72,-.36,0,.36,.72))]
    g+=[lay("p",(-1.25,-1.45,1.75),.5,.45,"blue",(-.7,-1,0),.08),lay("p",(1.1,-1.58,1.6),.42,.5,"red",(.55,-1,0),.08)]+[tube("c",[(math.cos(t/22*math.tau)*2.18,math.sin(t/22*math.tau)*1.94,2.05+.1*math.sin(t*2),.13) for t in range(23)],["rope"],7)]
    join("Big_Body",g)
    for k,n in((1,"ArmL"),(-1,"ArmR")): join("Big_"+n,[tube("a",[(k*1.8,0,3.7,.5),(k*2.5,-.1,3.1,.46),(k*2.75,-.35,2.2,.42),(k*2.7,-.5,1.75,.5)],["burlap2"],12,1,0,.1),ring((k*2.72,-.45,1.95),.5,.12,"rope",14),ball("f",(k*2.68,-.6,1.35),(.62,.66,.58),"burlap",14)]+[ball("f",(k*2.68+d*.27,-1.1,1.2),(.17,.22,.24),"burlap3",8) for d in(-1,0,1)])
def props():
    join("Slipper",[rb((0,0,0),(.6,1.5,.17),"pink2",.08),rb((0,-.32,.2),(.66,.5,.3),"pink",.12),ball("p",(0,-.36,.42),(.16,.15,.14),"white",8)])
    join("Orange",[ball("o",(0,0,0),(.5,.5,.46),"orange",14),ball("l",(.1,0,.48),(.26,.13,.06),"leaf",8)])
    bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=2,radius=.4); obj("Pebble",bm,["grey2"])
    join("Plinth",[disc(0,[(1.62,0),(1.7,.08),(1.7,.24),(1.58,.32),(1.3,.32)],["wood2","wood2","wood","wood"],28)]); join("PlinthRim",[ring((0,0,.3),1.5,.09,"white",32)])
    bm=bmesh.new(); R=[[bm.verts.new((math.cos(t/48*math.tau)*r,math.sin(t/48*math.tau)*r,0)) for t in range(48)] for r in(.94,1)]
    for t in range(48): bm.faces.new((R[0][t],R[0][(t+1)%48],R[1][(t+1)%48],R[1][t]))
    obj("Ring",bm,["white"]); bm=bmesh.new(); bmesh.ops.create_circle(bm,cap_ends=True,segments=48,radius=1); obj("Disc",bm,["white"])
def chest():
    b=[rb((0,0,1.0),(3.6,2.5,2.0),"wood",.12)]+[rb((x,0,1.0),(.42,2.66,2.1),"gold",.1) for x in(-1.55,1.55)]+[rb((0,0,.14),(3.8,2.7,.3),"wood2",.1),rb((0,0,1.9),(3.8,2.7,.26),"wood2",.1)]+[rb((0,-1.27,z),(2.6,.06,.05),"wood2",.02) for z in(.7,1.25)]
    b+=[tube("r",[(-1.3,-1.32,1.75,.06),(-.6,-1.36,1.2,.06),(0,-1.38,1.02,.06),(.6,-1.36,1.2,.06),(1.3,-1.32,1.75,.06)],["rope"],6)]; join("Chest_Box",b)
    l=[tube("l",[(-1.8,0,2.0,1.28),(-1.72,0,2.0,1.34),(1.72,0,2.0,1.34),(1.8,0,2.0,1.28)],["wood"],24)]+[tube("l",[(x-.22,0,2.0,1.42),(x+.22,0,2.0,1.42)],["gold"],24) for x in(-1.55,1.55)]+[rb((0,-1.36,2.1),(.8,.24,.9),"gold",.12),rb((0,-1.49,2.05),(.26,.08,.4),"brown2",.06)]
    o=join("Chest_Lid",l); bpy.context.view_layer.objects.active=o; bm=bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),plane_co=(0,0,1.99),plane_no=(0,0,-1),clear_outer=True); bm.to_mesh(o.data); bm.free()
if "SILBON" in os.environ: exec(src[src.index("# LEGS:"):src.index("def onemat():")])
if os.environ.get("LOOK")=="gala": # the feast clothes for pictures too
    for m in M.values():
        for n in (m.node_tree.nodes if m.use_nodes else []):
            if n.type=="BSDF_PRINCIPLED" and "Base Color" in n.inputs: n.inputs["Base Color"].default_value=m.diffuse_color; n.inputs["Emission Color"].default_value=m.diffuse_color
if "SILBON" not in os.environ: llanero(); abuela(); capybara(); gallo(); chupa(); enemies(); props(); chest()
for o in [o for o in bpy.data.objects if o.type=="MESH" and o.name not in("Ring","Disc")]:
    m=o.modifiers.new("w","WEIGHTED_NORMAL"); m.weight=60
print("TRIS",{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=="MESH"})
if "GAME" in os.environ:
    onem=onemat(); colour(onem)
    for n,x in(("KitRef",0),("KitRefX",100)):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out,"cast.glb"),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True); sys.exit()
# ---- pictures: clear background, warm key, cool rim. The same camera makes the icons
join("Icon_Coin",[tube("c",[(0,-.14,0,.9),(0,-.12,0,1.0),(0,.12,0,1.0),(0,.14,0,.9)],["gold"],32),ring((0,-.15,0),.78,.07,"gold2",28,"y"),rb((0,-.16,0),(.24,.14,.86),"gold2",.06)])
def bar(c,r=0): return rb(c,(1.5,.72,.52),"gold",.12,.8,(0,0,r))
join("Icon_Gold",[bar((-.8,0,.26),8),bar((.8,0,.26),-6),bar((0,-.1,.78),4)])
bm=bmesh.new(); f=bm.faces.new([bm.verts.new((16*math.sin(t)**3/16,-.2,(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))/16)) for t in[k/40*math.tau for k in range(40)]])
q=bmesh.ops.extrude_face_region(bm,geom=[f]); bmesh.ops.translate(bm,vec=(0,.5,0),verts=[v for v in q["geom"] if isinstance(v,bmesh.types.BMVert)]); bmesh.ops.bevel(bm,geom=[e for e in bm.edges if abs(e.verts[0].co.y-e.verts[1].co.y)<.01],offset=.06,segments=3,profile=.5,affect="EDGES")
join("Icon_Heart",[obj("h",bm,["hot"])])
def note(m):
    def head(x,z):
        b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=24,v_segments=14,radius=1); b.transform(Matrix.Translation((x,0,z))@Matrix.Rotation(math.radians(-20),4,"Y")@Matrix.Diagonal((.4,.3,.29,1))); return obj("n",b,[m])
    b=rb((.12,0,.86),(1.26,.3,.36),m,.07)
    for v in b.data.vertices: v.co.z+=(v.co.x-.12)*.2
    return [head(-.72,-.72),head(.48,-.5),rb((-.42,0,.04),(.18,.24,1.5),m,.06),rb((.78,0,.28),(.18,.24,1.5),m,.06),b]
join("Icon_Note",note("white"))
join("Icon_Mute",note("grey2")+[rb((0,-.55,0),(2.5,.2,.26),"hot",.08,1,(0,-45,0))])
sc=bpy.context.scene
for e in("BLENDER_EEVEE_NEXT","BLENDER_EEVEE"):
    try: sc.render.engine=e; break
    except TypeError: pass
sc.view_settings.view_transform="Standard"; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=int(os.environ.get("RES","512")); sc.render.image_settings.file_format="PNG"; sc.render.image_settings.color_mode="RGBA"
w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; bg=next(x for x in w.node_tree.nodes if x.type=="BACKGROUND"); bg.inputs[0].default_value=(.62,.66,.9,1); bg.inputs[1].default_value=.55
def light(rot,e,c):
    l=bpy.data.lights.new("s","SUN"); l.energy=e; l.color=c; l.angle=.15; o=bpy.data.objects.new("s",l); o.rotation_euler=[math.radians(r) for r in rot]; bpy.context.collection.objects.link(o)
light((50,0,-35),3.1,(1,.93,.8)); light((62,0,150),2.6,(.5,.75,1)); light((75,0,50),.7,(1,.7,.5))
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); bpy.context.collection.objects.link(cam); sc.camera=cam; cam.data.type="ORTHO"
def pic(n,pre,at,size,eye=(-9,-20,6)):
    if os.environ.get("ONLY","") not in n: return
    for o in bpy.data.objects:
        if o.type=="MESH": o.hide_render=not o.name.startswith(pre)
    cam.data.ortho_scale=size*float(os.environ.get("ZOOM","1")); cam.location=V(at)+V(eye); cam.rotation_euler=(-V(eye)).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=os.path.join(out,n+".png"); bpy.ops.render.render(write_still=True)
if "SILBON" in os.environ: pic("face_Silbon",("",),(0,-1.4,15.3),5.6,(-7,-20,-7.5)); pic("full_Silbon",("",),(0,-.4,8.9),19,(-9,-20,2)); sys.exit()
for n,at,s in(("Llanero",(0,0,3.05),6.7),("Abuela",(0,0,3.1),6.7),("Capybara",(0,-.4,2.1),5.6),("Gallo",(0,.5,2.8),6.4),("Chupacabra",(0,.2,2.95),7),("Sack",(0,0,2),5),("Hat",(0,0,1.7),5),("Big",(0,0,3.1),8),("Chest",(0,0,1.6),5.4)): pic("full_"+n,(n+"_",),at,s)
for n,at,s in(("Llanero",(0,0,4.5),3.9),("Abuela",(0,0,4.5),3.9),("Capybara",(0,-1.2,2.9),4.1),("Gallo",(0,-.3,4.0),3.9),("Chupacabra",(0,-.7,4.0),4.2)): pic("face_"+n,(n+"_",),at,s)
for n,at,s in(("Coin",(0,0,0),2.3),("Gold",(0,0,.55),3.3),("Heart",(0,0,.05),2.5),("Note",(0,0,.05),2.7),("Mute",(0,0,.05),2.7)): pic("icon_"+n,("Icon_"+n,),at,s,(-5,-20,4))

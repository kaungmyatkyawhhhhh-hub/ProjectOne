# Baba Yaga and her walking hut, her helpers (broom, goose, mortar) and the pestle. Uses the drawing tools of silbon.py and cast.py.
# blender -b -P yaga.py -- outdir -> pictures and icons (ONLY=name for one)      GAME=yaga ... -> yaga.glb
# Front = -Y, feet at z 0. The hut is 24 tall; leg bones: hip (2.3,0,9.4) knee (2.7,-2.1,6.9) ankle (2.7,1.5,4.3) foot (2.7,-.1,0)
import os,sys
D=os.path.dirname(os.path.abspath(__file__)); c_=open(os.path.join(D,"cast.py"),encoding="utf-8").read()
exec(c_[:c_.index("# ---- LLANERO")]); exec(c_[c_.index("def eyes("):c_.index("def enemies():")])
for k,c in dict(log=(172,112,66),log2=(146,90,52),log3=(96,58,38),end=(224,172,108),snow=(244,250,255),snow2=(206,226,248),roof=(74,92,132),roof2=(58,72,108),paint=(214,52,52),paint2=(38,150,152),sun=(255,200,72),brick=(178,88,70),glass=(255,190,96),fea=(196,92,48),fea2=(156,64,38),fea3=(230,140,70),leg=(250,186,58),leg2=(214,140,36),claw=(70,52,48),ice=(196,232,255),yskin=(232,176,132),yskin2=(204,138,100),hair=(214,212,220),scarf=(206,40,56),wool=(238,226,204),dress=(62,88,150),goose=(252,252,250),goose2=(214,224,236),twig=(206,160,92),twig2=(168,118,62),stone=(158,164,182),stone2=(122,128,150)).items(): M[k]=mat(k,c)
def log(a,b,r=.44,m="log"):
    A,B=V(a),V(b); d=(B-A).normalized(); k=int((B-A).length/1.6)+1; p=[(*A.lerp(B,i/k),r*random.uniform(.95,1.05)) for i in range(k+1)]
    o=tube("l",p,[m],10,1,0,.05); e=[tube("e",[(*(q+d*s*.0),r*.8),(*(q+d*s*.05),r*.78)],["end"],10) for q,s in((A,-1),(B,1))]; return [o]+e
def tri(pts,m,th=.3):
    """a flat board from its corners in the x-z plane at y"""
    bm=bmesh.new(); f=bm.faces.new([bm.verts.new(q) for q in pts]); x=bmesh.ops.extrude_face_region(bm,geom=[f])
    for q in x["geom"]:
        if isinstance(q,bmesh.types.BMVert): q.co.y+=th
    return obj("t",bm,[m],False)
def flower(c,n,s=1,m="paint"):
    """painted flower on a wall that looks to n (y or x)"""
    r=[];
    for k in range(6):
        t=k/6*math.tau; u,w=math.cos(t)*.2*s,math.sin(t)*.2*s; r.append(ball("f",V(c)+(V((u,0,w)) if n=="y" else V((0,u,w))),(.13*s,.05,.13*s) if n=="y" else (.05,.13*s,.13*s),m,8))
    return r+[ball("f",c,(.11*s,.08,.11*s) if n=="y" else (.08,.11*s,.11*s),"sun",8)]
rb3=rb
def hut():
    rb=lambda c,s,m,b=.14,top=1,rot=(0,0,0):rb3(c,s,m,b,top,rot,1) # one bevel step: Roblox takes 20,000 triangles a part
    h=[]; Z0=10.0
    # log walls with crossing ends, open door in front
    for i in range(7):
        z=Z0+i*.8; m="log" if i%2 else "log2"
        for s in(-1,1): h+=log((s*4.25,-5.0,z+.4),(s*4.25,4.7,z+.4),.46,m)
        h+=log((-5.1,4.1,z),(5.1,4.1,z),.46,m)
        if i<6: h+=log((-5.1,-4.2,z),(-2.0,-4.2,z),.46,m)+log((2.0,-4.2,z),(5.1,-4.2,z),.46,m)
        else: h+=log((-5.1,-4.2,z),(5.1,-4.2,z),.46,m)
    h+=[rb((0,0,9.45),(9.6,9.4,.6),"log3",.15),rb((0,0,8.95),(7.4,7.2,.6),"log3",.2)]+[rb((x,-.1,9.1),(.7,10.2,.5),"log2",.12) for x in(-3.4,0,3.4)]
    # door frame, painted
    h+=[rb((s*2.0,-4.72,12.1),(.5,.4,5.2),"paint",.1) for s in(-1,1)]+[rb((0,-4.76,14.75),(5.2,.44,.62),"paint",.12),rb((0,-4.9,15.2),(4.2,.3,.4),"sun",.1),rb((0,-5.0,9.55),(4.8,1.4,.32),"log",.1)]
    for s in(-1,1): h+=flower((s*2.0,-4.95,13.6),"y",.8,"sun")+flower((s*2.0,-4.95,11.4),"y",.8,"sun")+flower((s*3.55,-4.68,12.6),"y",1.5)+flower((s*3.55,-4.68,11.2),"y",1.0,"paint2")
    # side windows with shutters
    for s in(-1,1):
        x=s*4.72; h+=[rb((x,0,12.9),(.4,2.6,2.6),"paint2",.1),rb((x+s*.05,-1.9,12.9),(.3,1.2,2.6),"paint",.1),rb((x+s*.05,1.9,12.9),(.3,1.2,2.6),"paint",.1),rb((x+s*.1,0,14.4),(.5,4.6,.5),"sun",.12),rb((x+s*.1,0,11.45),(.7,3.2,.36),"snow",.15)]+flower((x+s*.22,-1.9,12.9),"x",1.2,"sun")+flower((x+s*.22,1.9,12.9),"x",1.2,"sun")+[rb((x+s*.24,0,12.9),(.16,.2,2.2),"paint2",.03),rb((x+s*.24,0,12.9),(.16,2.2,.2),"paint2",.03)]
    # gables: upright boards, a carved sun
    for y,sg in((-4.35,-1),(4.05,1)):
        for i in range(9):
            a=-4.5+i*1.0; b=a+.94; top=lambda x:15.3+(1-abs(x)/5.4)*5.6; h.append(tri([(a,y,15.2),(b,y,15.2),(b,y,top(b))]+([(0,y,20.9)] if a<0<b else [])+[(a,y,top(a))],"log" if i%2 else "end",.3))
    h+=[ring((0,-4.45,17.3),1.0,.2,"paint",20,"y")]+[tube("r",[(math.cos(t)*1.2,-4.5,17.3+math.sin(t)*1.2,.14),(math.cos(t)*1.85,-4.5,17.3+math.sin(t)*1.85,.05)],["sun"],6) for t in[k/12*math.tau for k in range(12)]]
    join("Hut_House",h); h=[]
    # roof boards, thick snow on top, ice under the edge
    sl=V((6.6,0,-6.85)).normalized()
    for s in(-1,1):
        for i in range(10):
            y=-5.4+i*1.18; L=8.9+random.uniform(-.25,.35); a=V((0,y,21.6)); d=V((sl.x*s,0,sl.z)); n=V((sl.z*-s,0,sl.x)); n=n if n.z>0 else -n
            bm=bmesh.new(); vs=[]
            for q in(a,a+d*L):
                for w,t in((-.58,0),(.58,0),(.58,.34),(-.58,.34)): vs.append(bm.verts.new(q+V((0,w,0))+n*t))
            for f in((0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)): bm.faces.new([vs[j] for j in f])
            bmesh.ops.bevel(bm,geom=list(bm.edges),offset=.07,segments=1,affect="EDGES"); h.append(obj("r",bm,["roof" if i%2 else "roof2"],False))
        bm=bmesh.new(); R=[]; N=26
        for j in range(12):
            u=j/11; row=[]
            for i in range(N):
                y=-5.85+i/(N-1)*11.7; edge=6.5+1.0*math.sin(i*1.05+s)+.5*math.sin(i*2.3); k=u*edge; e=min(1,(1-u)*5)*min(1,min(i,N-1-i)/1.6+.25)
                q=V((0,y,21.55))+V((sl.x*s,0,sl.z))*k+n*(.34+.62*math.sqrt(max(0,e))+.16*noise.noise(V((y*.6,k*.6,s*3)))); row.append(bm.verts.new(q))
            R.append(row)
        base=[bm.verts.new(v.co-n*.7) for v in R[-1]]
        for j in range(11):
            for i in range(N-1): bm.faces.new((R[j][i],R[j][i+1],R[j+1][i+1],R[j+1][i]))
        for i in range(N-1): bm.faces.new((R[-1][i],R[-1][i+1],base[i+1],base[i])).material_index=1
        for i in(0,N-1):
            lo=[bm.verts.new(R[j][i].co-n*.6) for j in range(12)]
            for j in range(11): bm.faces.new((R[j][i],R[j+1][i],lo[j+1],lo[j])).material_index=1
        h.append(obj("s",bm,["snow","snow2"]))
        for i in range(9):
            y=-4.9+i*1.25+random.uniform(-.2,.2); L=random.uniform(.6,1.5); q=V((0,y,21.6))+V((sl.x*s,0,sl.z))*8.9; h.append(tube("i",[(q.x,y,q.z+.1,.17),(q.x,y,q.z-L*.5,.11),(q.x,y,q.z-L,.01)],["ice"],6))
        # carved board along the front edge of the roof
        a=V((0,-6.0,21.7)); b=a+V((sl.x*s,0,sl.z))*9.1; h.append(tube("c",[(*a,.3),(*b,.3)],["paint"],4,.5))
        for i in range(1,11): q=a.lerp(b,i/11); h.append(ball("d",q+V((0,-.12,-.42)),(.27,.12,.3),"sun" if i%2 else "wool",10))
    # carved horse head on the ridge
    h+=[tube("h",[(0,-5.4,21.7,.42),(0,-6.4,22.0,.44),(0,-7.0,22.8,.4),(0,-7.2,23.6,.36),(0,-7.7,23.75,.3),(0,-8.2,23.45,.2)],["log","log"],10,.7)]+[tube("e",[(s*.18,-7.1,23.9,.14),(s*.22,-7.0,24.4,.02)],["log"],6) for s in(-1,1)]+[ball("m",(0,-6.55-.1*i,22.6+.42*i),(.14,.34,.28),"paint",8) for i in range(4)]+[ball("y",(s*.27,-7.45,23.75),(.06,.1,.1),"black",8) for s in(-1,1)]
    # chimney
    h+=[rb((2.6,1.9,19.9),(1.7,1.7,4.6),"brick",.1),rb((2.6,1.9,22.1),(2.1,2.1,.5),"brick",.1),ball("n",(2.6,1.9,22.4),(1.15,1.15,.42),"snow",14),rb((2.6,1.9,22.72),(.8,.8,.3),"black",.1)]+[rb((2.6+dx,1.03,z),(.72,.1,.3),"fea2",.03) for z,dx in((19.6,.3),(20.4,-.35),(21.2,.3))]
    join("Hut_Roof",h)
    # lamp by the door
    h=[tube("l",[(3.0,-4.7,14.2,.09),(3.1,-5.6,14.3,.08),(3.1,-5.9,14.0,.07)],["black"],6),rb((3.1,-5.9,13.75),(.8,.8,.16),"black",.05),rb((3.1,-5.9,12.75),(.8,.8,.16),"black",.05)]
    # feathers where the legs go in
    for s in(-1,1):
        for ring_,(z,r,L) in enumerate(((8.9,1.75,1.5),(8.3,1.5,1.4))):
            for k in range(11):
                t=k/11*math.tau+ring_*.3; q=V((s*2.3+math.cos(t)*r*.8,math.sin(t)*r*.95,z)); d=V((math.cos(t)*.5,math.sin(t)*.5,-1)); h.append(tube("f",[(*q,.2),(*(q+d*L*.5),.42),(*(q+d*L),.04)],["fea" if (k+ring_)%2 else "fea3"],6,.4))
    join("Hut_Skirt",h)
    # light: windows, the room behind her, the lamp
    g=[rb((s*4.86,0,12.9),(.16,2.1,2.1),"glass",.03) for s in(-1,1)]+[rb((0,-3.2,12.1),(4.0,.2,5.0),"glass",.03),rb((3.1,-5.9,13.25),(.56,.56,.86),"glass",.06),ball("w",(0,-4.42,17.3),(.86,.1,.86),"glass",18)]; join("Hut_Glow",g)
    for s,n in((-1,"R"),(1,"L")):
        d=[rb((s*(1.72-.42-.86*i),-4.95,12.05),(.82,.26,4.8),"paint2" if i else "log",.07) for i in range(2)]+[rb((s*.88,-5.12,z),(1.66,.14,.34),"sun",.05) for z in(10.6,13.5)]+flower((s*.88,-5.14,12.05),"y",1.7); join("Hut_Door"+n,d)
    # legs: feathered thigh, scaly shin, bird foot
    for s,n in((-1,"R"),(1,"L")):
        H,Kn,A,F=V((s*2.3,0,9.4)),V((s*2.7,-2.1,6.9)),V((s*2.7,1.5,4.3)),V((s*2.7,-.1,0)); t=[tube("t",[(*(H+V((0,0,.3))),1.3),(*H.lerp(Kn,.45),1.35),(*Kn,.95),(*(Kn+V((0,-.2,-.35))),.5)],["fea"],14,1,0,.08)]
        ax=(Kn-H).normalized(); u=ax.cross(V((1,0,0))).normalized(); w=ax.cross(u)
        for j in range(4):
            for k in range(9):
                a=k/9*math.tau+j*.35; c=H.lerp(Kn,.15+.27*j); o=u*math.cos(a)+w*math.sin(a); r=1.32-.12*j; q=c+o*r; t.append(tube("f",[(*q,.12),(*(q+ax*.55+o*.18),.38),(*(q+ax*1.1+o*.12),.03)],["fea2" if (j+k)%3==0 else ("fea3" if (j+k)%3==1 else "fea")],6,.4))
        join("Hut_Thigh"+n,t)
        ax=(A-Kn).normalized(); sh=[tube("s",[(*Kn,.62),(*Kn.lerp(A,.4),.5),(*Kn.lerp(A,.85),.42),(*A,.52)],["leg"],12)]+[ball("k",A,(.55,.55,.55),"leg2",12)]
        u=ax.cross(V((1,0,0))).normalized(); w=ax.cross(u); sh+=[tube("r",[(*(Kn.lerp(A,.2+.15*j)+(u*math.cos(a/10*math.tau)+w*math.sin(a/10*math.tau))*.5),.09) for a in range(11)],["leg2"],5) for j in range(5)]; join("Hut_Shin"+n,sh)
        ax=(F-A).normalized(); u=ax.cross(V((1,0,0))).normalized(); w=ax.cross(u); ft=[tube("s",[(*A,.46),(*A.lerp(F,.5),.38),(*A.lerp(F,.9),.44),(F.x,F.y,.3,.62)],["leg"],12)]+[tube("r",[(*(A.lerp(F,.14+.14*j)+(u*math.cos(a/10*math.tau)+w*math.sin(a/10*math.tau))*.42),.085) for a in range(11)],["leg2"],5) for j in range(5)]
        for a,L in((-.62,2.9),(0,3.4),(.62,2.9),(math.pi,1.7)):
            d=V((math.sin(a),-math.cos(a),0)); p=[F+d*L*k+V((0,0,z)) for k,z in((.1,.42),(.35,.62),(.62,.36),(.85,.42),(1,.3))]; ft.append(tube("t",[(*q,r) for q,r in zip(p,(.46,.4,.32,.36,.22))],["leg"],9)); ft+=[ball("k",p[1]+V((0,0,.02)),(.42,.42,.36),"leg2",9),tube("c",[(*(p[4]-d*.1),.24),(*(p[4]+d*.4+V((0,0,.12))),.19),(*(p[4]+d*.95+V((0,0,-.24))),.02)],["claw"],7)]
        join("Hut_Foot"+n,ft)
def yaga():
    """she leans out of the door: headscarf, big nose, one gold tooth, sheepskin vest"""
    b=[tube("b",[(0,-3.9,9.7,1.35),(0,-4.0,11.0,1.3),(0,-4.25,12.0,1.15),(0,-4.5,12.6,.6)],["dress"],16,.75)]+[tube("v",[(s*.72,-4.55,12.3,.45),(s*.85,-4.7,11.3,.5),(s*.8,-4.6,10.1,.52)],["wool"],9,.7,0,.2) for s in(-1,1)]
    for s in(-1,1): b+=[tube("a",[(s*1.0,-4.2,12.2,.5),(s*1.55,-4.8,11.3,.44),(s*1.45,-5.5,10.5,.42)],["dress"],10),ring((s*1.45,-5.45,10.55),.4,.14,"wool",12),ball("h",(s*1.45,-5.75,10.2),(.42,.36,.34),"yskin",12)]+[tube("f",[(s*1.45+k*.22,-5.95,10.25,.12),(s*1.45+k*.25,-6.2,10.0,.1),(s*1.45+k*.24,-6.2,9.7,.05)],["yskin"],7) for k in(-1.2,0,1.2)]
    join("Hut_Yaga",b)
    z,y=13.3,-5.0; h=[ball("s",(0,y,z),(1.05,.98,1.02),"yskin",20),tube("j",[(0,y-.35,z-.55,.72),(0,y-.72,z-1.0,.4),(0,y-.98,z-1.12,.2)],["yskin"],12)]
    h+=[tube("n",[(0,y-.85,z+.2,.16),(0,y-1.3,z+.05,.24),(0,y-1.75,z-.22,.27),(0,y-1.72,z-.5,.16),(0,y-1.6,z-.62,.05)],["yskin2"],12),ball("w",(.16,y-1.7,z+.02),(.09,.08,.09),"scarf",8)]
    h+=[ball("e",(s*.42,y-.86,z+.22),(.3,.16,.28),"black",14) for s in(-1,1)]+[tube("b",[(s*.12,y-1.0,z+.42,.1),(s*.45,y-1.05,z+.62,.15),(s*.86,y-.78,z+.6,.05)],["hair"],8) for s in(-1,1)]+[ball("c",(s*.66,y-.72,z-.22),(.26,.2,.2),"paint",10) for s in(-1,1)]
    h+=[tube("m",[(-.62,y-.82,z-.42,.05),(-.3,y-1.02,z-.68,.1),(0,y-1.08,z-.74,.11),(.3,y-1.02,z-.68,.1),(.62,y-.82,z-.42,.05)],["black"],8),rb((.18,y-1.12,z-.62),(.16,.1,.2),"sun",.04),rb((-.2,y-1.1,z-.62),(.14,.1,.16),"wool",.04)]
    bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=26,v_segments=16,radius=1)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().y<-.42 and f.calc_center_median().z<.62],context="FACES")
    for v in bm.verts: v.co=V((v.co.x*1.24,y+.12+v.co.y*1.16,z+.05+v.co.z*1.2))
    s_=obj("k",bm,["scarf"]); q=s_.modifiers.new("t","SOLIDIFY"); q.thickness=.14; bpy.context.view_layer.objects.active=s_; bpy.ops.object.modifier_apply(modifier="t"); h.append(s_)
    h+=[ball("d",(1.26*math.cos(a)*math.cos(e),y+.12+1.18*math.sin(a)*math.cos(e),z+.05+1.22*math.sin(e)),(.13,.13,.13),"wool" if i%2 else "sun",7) for i,(a,e) in enumerate([(k*.7+j*.35,.25+j*.42) for j in range(3) for k in range(9)])]
    h+=[ball("k",(0,y-.68,z-1.28),(.3,.24,.24),"scarf",10)]+[tube("t",[(s*.1,y-.7,z-1.3,.16),(s*.5,y-.85,z-1.75,.26),(s*.62,y-.85,z-2.1,.04)],["scarf"],8,.4) for s in(-1,1)]+[tube("g",[(s*.25,y-.72,z+.86,.16),(s*.8,y-.62,z+.55,.13),(s*1.0,y-.45,z+.05,.05)],["hair"],7) for s in(-1,1)]
    join("Hut_Head",h); join("Hut_Eyes",[ball("e",(s*.42,y-.99,z+.21),(.2,.08,.19),"glass",12) for s in(-1,1)]); join("Hut_Pupil",[ball("e",(s*.4,y-1.07,z+.19),(.08,.04,.1),"black",8) for s in(-1,1)])
def helpers():
    b=[]; random.seed(3)
    for j,(r0,r1,z1) in enumerate(((.5,1.25,.55),(.34,.8,.62))):
        for k in range(20-6*j): a=k/(20-6*j)*math.tau+j*.2; e=random.uniform(-.12,.12); b.append(tube("t",[(math.cos(a)*r0*.75,math.sin(a)*r0*.7,2.75,.12),(math.cos(a)*r1*.92,math.sin(a)*r1*.86,1.6,.17),(math.cos(a+e)*r1*1.1,math.sin(a+e)*r1,z1+random.uniform(-.1,.12),.05)],["twig" if k%3 else "twig2"],6))
    b+=[tube("c",[(0,0,.9,.7),(0,0,1.6,.95),(0,0,2.7,.5)],["twig2"],14)]+[ring((0,0,z),r,.13,"paint",18) for z,r in((2.78,.56),(2.45,.68))]+[tube("h",[(0,0,2.6,.25),(.05,0,3.8,.2),(0,.05,5.2,.21),(0,.05,5.35,.12)],["log"],9)]+eyes(1.8,-1.24,.44,1.45)+[tube("m",[(-.36,-1.36,1.18,.05),(0,-1.42,1.08,.08),(.36,-1.36,1.18,.05)],["black"],6)]
    b+=[tube("s",[(0,-.15,3.05,.4),(-.5,-.4,3.0,.25),(-.95,-.45,2.7,.05)],["paint2"],7,.5),tube("s",[(0,-.15,3.05,.4),(.45,-.45,2.95,.25),(.7,-.55,2.55,.05)],["paint2"],7,.5)]; join("Broom_Body",b)
    g=[tube("b",[(0,1.75,2.2,.12),(0,1.35,1.95,.5),(0,.5,1.6,.98),(0,-.4,1.6,1.0),(0,-.95,1.9,.66),(0,-1.15,2.5,.4),(0,-1.1,3.2,.33),(0,-1.15,3.7,.4)],["goose"],18)]+[ball("h",(0,-1.32,3.95),(.52,.62,.5),"goose",16),tube("k",[(0,-1.75,3.95,.3),(0,-2.2,3.85,.24),(0,-2.55,3.78,.08)],["orange"],10,.7),tube("k",[(0,-1.75,3.74,.2),(0,-2.25,3.6,.12)],["orange2"],8,.6),ball("n",(0,-1.72,4.2),(.17,.14,.14),"orange2",9)]
    g+=[tube("t",[(x,1.4,2.1,.2),(x*2.4,2.15,2.55+abs(x),.05)],["goose2"],6,.4) for x in(-.25,0,.25)]
    for s in(-1,1): g+=[ball("e",(s*.36,-1.62,4.05),(.14,.12,.17),"black",10),ball("e",(s*.39,-1.72,4.1),(.05,.04,.05),"white",6),tube("b",[(s*.12,-1.9,4.2,.07),(s*.5,-1.62,4.42,.06)],["burlap2"],6)]
    g+=[ring((0,-1.12,2.95),.4,.13,"scarf",14),tube("s",[(.1,-1.45,2.9,.18),(.35,-1.6,2.5,.2),(.4,-1.55,2.15,.03)],["scarf"],7,.4)]; join("Goose_Body",g)
    for s,n in((1,"ArmL"),(-1,"ArmR")): join("Goose_"+n,[tube("w",[(s*.85,-.5+.12*j,2.15-.2*j,.18),(s*1.25,.3+.15*j,2.1-.26*j,.42),(s*1.2,1.2+.1*j-.3*j,1.95-.26*j,.06)],["goose" if j%2==0 else "goose2"],8,.35) for j in range(3)])
    join("WebFoot",[tube("l",[(0,0,0,.13),(0,0,-.5,.11)],["orange"],7),tri([(-.36,0,0),(0,0,.05),(.36,0,0),(.12,0,-.1),(0,0,.0),(-.12,0,-.1)],"orange",.1)] if False else [tube("l",[(0,0,0,.13),(0,0,-.56,.11)],["orange"],7),tube("w",[(0,.12,-.62,.12),(0,-.3,-.64,.36),(0,-.62,-.66,.44)],["orange"],7,.22)]+[ball("t",(x,-.72,-.65),(.13,.24,.09),"orange2",7) for x in(-.3,0,.3)])
    m=[disc(0,[(1.0,.75),(1.35,.85),(1.45,1.3),(1.15,1.75),(1.3,2.1),(2.0,3.0),(2.3,4.4),(2.45,4.95),(2.3,5.15),(1.95,5.05),(1.75,4.2)],["stone2","stone2","stone","stone","stone2","stone","stone","stone2","stone2","stone2","black"],26),disc(4.2,[(.1,0),(1.8,0),(1.8,.02)],["black"],20)]
    m+=[ring((0,0,z),r,.12,"sun",28) for z,r in((2.45,1.62),(4.62,2.36))]+eyes(3.6,-2.08,.66,1.8,"hot",.2)+[tube("m",[(-.95,-1.72,2.75,.09),(-.45,-1.95,2.62,.13),(0,-2.0,2.7,.13),(.45,-1.95,2.62,.13),(.95,-1.72,2.75,.09)],["black"],8)]+[rb((x,-2.05,2.72),(.24,.14,.24),"wool",.05) for x in(-.45,0,.45)]
    for a in(.35,1.2,1.95,2.8): x,y=math.cos(a)*2.2,math.sin(a)*2.2; m+=[ball("p",(x+math.cos(t/5*math.tau)*.3*-math.sin(a),y+math.cos(t/5*math.tau)*.3*math.cos(a),3.7+math.sin(t/5*math.tau)*.3),(.2,.2,.2),"paint",8) for t in range(5)]+[ball("p",(x*1.05,y*1.05,3.7),(.18,.18,.18),"sun",8)]
    join("Mortar_Body",m); join("Mortar_Club",[tube("p",[(.5,.2,3.6,.34),(.55,.25,5.6,.3),(.6,.3,6.6,.36),(.62,.3,7.0,.62),(.64,.32,7.9,.66),(.64,.32,8.15,.4)],["log"],12),ring((.62,.3,7.0),.62,.1,"paint",16)])
    join("Pestle",[tube("p",[(0,.9,0,.2),(0,.2,0,.17),(0,-.3,0,.2),(0,-.5,0,.36),(0,-1.0,0,.4),(0,-1.15,0,.22)],["log"],10),ring((0,-.45,0),.34,.07,"paint",12,"y")])
hut(); yaga(); helpers()
for o in [o for o in bpy.data.objects if o.type=="MESH"]:
    m=o.modifiers.new("w","WEIGHTED_NORMAL"); m.weight=60
print("TRIS",{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=="MESH"})
if "GAME" in os.environ:
    onem=onemat(); colour(onem)
    for n,x in(("KitRef",0),("KitRefX",100)):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out,"yaga.glb"),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True); sys.exit()
i_=c_.index("sc=bpy.context.scene"); exec(c_[i_:c_.index('if "SILBON" in os.environ: pic(')])
if os.environ.get("OPEN"):
    for n,s in(("Hut_DoorL",1),("Hut_DoorR",-1)): o=bpy.data.objects[n]; o.data.transform(Matrix.Translation((s*1.75,-4.95,0))@Matrix.Rotation(math.radians(s*115),4,"Z")@Matrix.Translation((-s*1.75,4.95,0)))
pic("hut_front",("Hut_",),(0,-1.5,12),27,(-9,-24,5)); pic("hut_low",("Hut_",),(0,-1.5,12.3),27,(12,-22,-6)); pic("hut_back",("Hut_",),(0,0,12),27,(14,20,8)); pic("hut_face",("Hut_",),(0,-4.6,13),7.5,(-5,-20,1))
for n,at,s in(("Broom",(0,0,2.6),6.4),("Goose",(0,0,2.2),6),("Mortar",(0,0,4),10),("Pestle",(0,0,0),3)): pic("full_"+n,(n,),at,s)
pic("face_Yaga",("Hut_",),(0,-1.5,15.4),17.5,(-9,-22,0))

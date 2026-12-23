# The Hall of Legends (lobby). Built from sheet/lobby_sheet_parts.png, one block per panel. Uses the drawing tools of silbon.py and cast.py.
# blender -b -P lobby.py -- outdir gates|hall|props     Every piece: middle at 0, floor at z 0, front = -Y. Names: Piece_Part, *_Glow shines in the game
import os,sys
A=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); src=open(os.path.join(A,"silbon.py"),encoding="utf-8").read(); WHICH=sys.argv[-1]; sys.argv=sys.argv[:-1]
exec(src[:src.index("# LEGS:")]); a=src.index("def onemat():"); exec(src[a:src.index('    for n,x in(("KitRef",0)')].replace(".78+.27*",".9+.13*"))
c_=open(os.path.join(A,"cast.py"),encoding="utf-8").read(); exec(c_[c_.index("def rb("):c_.index("def face(")].replace("seg=3","seg=1"))
from mathutils import Matrix
for k,c in dict(timber=(172,114,72),timber2=(138,90,58),timber3=(200,142,92),plaster=(240,222,186),plaster2=(222,200,160),stone=(204,190,168),stone2=(184,168,148),stone3=(220,207,184),stone4=(128,112,102),gold=(255,200,66),gold2=(222,150,40),gold3=(255,230,140),red=(200,60,50),red2=(150,38,42),teal=(58,158,154),
 blue=(46,96,162),orange=(240,144,50),cream=(252,238,206),snow=(246,250,255),snow2=(214,230,248),bark=(242,240,232),mark=(60,54,58),ice=(168,220,250),iron=(62,58,70),brick=(150,146,156),brick2=(122,118,132),ink=(58,34,30),ink2=(28,44,84),white=(255,255,255),yellow=(255,206,60),glass=(255,214,120),straw=(230,184,88),hay_=(244,206,118),strawd=(196,144,64),dark1=(112,66,44),dark2=(94,54,38),brk=(190,104,74),brk2=(168,86,64),star=(255,246,206),wgold=(255,206,74),wgold3=(255,242,170),wgold2=(214,132,34),wice=(214,240,255),wice2=(110,178,232)).items():
    if k in M: M[k].name=k+"_old"
    M[k]=mat(k,c)
sin,cos,tau=math.sin,math.cos,math.tau
def flat(n,ps,m,z=0,th=.06):
    """a thin closed plate, top at z"""
    P=[(p[0],p[1],p[2] if len(p)>2 else z) for p in ps]; bm=bmesh.new(); a=[bm.verts.new(p) for p in P]; b=[bm.verts.new((p[0],p[1],p[2]-th)) for p in P]; bm.faces.new(a); bm.faces.new(b)
    for i in range(len(P)): j=(i+1)%len(P); bm.faces.new((a[i],a[j],b[j],b[i]))
    return obj(n,bm,[m],False)
def slab(ps,th,m,ax="y",at=0,bev=.05):
    """a flat outline (u,v) with thickness, standing (ax y: u=x, v=z, front at y=at) or lying (ax z: u=x, v=y, bottom at z=at)"""
    bm=bmesh.new(); P=[(u,at,v) if ax=="y" else (u,v,at) for u,v in ps]; Q=[(u,at+th,v) if ax=="y" else (u,v,at+th) for u,v in ps]
    a_=[bm.verts.new(p) for p in P]; b_=[bm.verts.new(p) for p in Q]; bm.faces.new(a_); bm.faces.new(b_)
    for i in range(len(ps)): j=(i+1)%len(ps); bm.faces.new((a_[i],a_[j],b_[j],b_[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    if bev: bmesh.ops.bevel(bm,geom=[e for e in bm.edges if len(e.link_faces)==2 and e.calc_face_angle(0)>.6],offset=bev,segments=1,affect="EDGES")
    return obj("s",bm,[m],not bev)
def beam(a,b,w,h,m,bev=.12):
    """a squared timber from a to b"""
    a,b=V(a),V(b); d=b-a; o=rb((0,0,0),(w,h,d.length),m,bev); o.data.transform(Matrix.Translation((a+b)/2)@d.to_track_quat("Z","Y").to_matrix().to_4x4()); return o
def slab_between(a,b,w,th,m):
    """a board, w wide along x, from a to b"""
    d=(b-a); o=rb((0,0,0),(w,th,d.length),m,.05); u=d.normalized(); x=V((1,0,0)); o.data.transform(Matrix.Translation((a+b)/2)@Matrix((x,u.cross(x),u)).transposed().to_4x4()); return o
def turnz_at(o,deg,p): return move(o,Matrix.Translation(p)@Matrix.Rotation(math.radians(deg),4,"Z"))
def move(o,m): o.data.transform(m); return o
def turnz(o,deg): return move(o,Matrix.Rotation(math.radians(deg),4,"Z"))
def dup(o): q=o.copy(); q.data=o.data.copy(); bpy.context.collection.objects.link(q); return q
# hand-cut letters, traced from the look of the sheet's words: fat strokes, wider at the top, hardly a curve. (outline, hole); 1 = letter height
ABC=dict(T=[[(0,1),(.74,1),(.71,.71),(.51,.73),(.48,0),(.2,0),(.23,.73),(.02,.7)]],H=[[(0,0),(.27,0),(.28,.36),(.46,.36),(.45,0),(.73,0),(.76,1),(.47,1),(.47,.63),(.28,.63),(.29,1),(-.03,1)]],
 E=[[(0,0),(.57,0),(.6,.26),(.28,.25),(.28,.38),(.52,.38),(.53,.62),(.28,.62),(.28,.75),(.6,.73),(.63,1),(-.03,1)]],P=[[(0,0),(.28,0),(.28,.3),(.5,.3),(.67,.42),(.72,.66),(.64,.89),(.47,1),(-.03,1)],[(.27,.54),(.27,.76),(.39,.76),(.45,.66),(.39,.54)]],
 L=[[(0,0),(.58,0),(.61,.28),(.28,.26),(.3,1),(-.03,1)]],A=[[(0,0),(.28,0),(.32,.18),(.52,.18),(.56,0),(.85,0),(.6,1),(.24,1)],[(.35,.4),(.49,.4),(.42,.72)]],I=[[(0,0),(.28,0),(.31,1),(-.03,1)]],
 N=[[(0,0),(.26,0),(.26,.5),(.5,0),(.77,0),(.8,1),(.53,1),(.52,.5),(.28,1),(-.03,1)]],S=[[(.63,.93),(.59,.67),(.38,.75),(.31,.69),(.35,.62),(.57,.51),(.68,.3),(.59,.07),(.36,-.02),(.02,.06),(.04,.33),(.3,.24),(.38,.3),(.33,.38),(.1,.48),(-.01,.7),(.08,.93),(.3,1.02)]],
 O=[[(.2,-.01),(.57,-.01),(.78,.22),(.79,.78),(.58,1.01),(.19,1.01),(-.01,.78),(0,.22)],[(.33,.26),(.27,.37),(.27,.64),(.33,.75),(.45,.75),(.51,.64),(.51,.37),(.45,.26)]],W=[[(.16,0),(.43,0),(.55,.42),(.67,0),(.94,0),(1.11,1),(.82,1),(.77,.48),(.67,.9),(.44,.9),(.34,.48),(.29,1),(-.01,1)]],
 F=[[(0,0),(.27,0),(.28,.33),(.51,.34),(.53,.6),(.28,.6),(.28,.74),(.6,.72),(.63,1),(-.03,1)]],R=[[(0,0),(.27,0),(.28,.31),(.35,.31),(.47,0),(.78,0),(.63,.37),(.71,.5),(.73,.73),(.63,.92),(.47,1),(-.03,1)],[(.27,.55),(.27,.77),(.4,.77),(.46,.67),(.4,.55)]],
 D=[[(0,0),(.44,0),(.67,.18),(.74,.5),(.68,.83),(.45,1),(-.03,1)],[(.27,.26),(.27,.74),(.37,.74),(.45,.6),(.45,.4),(.37,.26)]])
def word(piece,s,h,face,back,arch=0,seed=1,lines=None):
    """huge crooked letters: a chiselled face (light on the upper bevels, dark on the lower) on a dark, wider copy. Bottom of the straight word = 0"""
    rnd=random.Random(seed); parts=([],[])
    def one(ch,off,ext,bev,ms):
        cu=bpy.data.curves.new("t","CURVE"); cu.dimensions="2D"; cu.fill_mode="BOTH"; cu.extrude=ext; cu.bevel_depth=bev; cu.bevel_resolution=0; cu.offset=off
        for lp in ABC[ch]:
            sp=cu.splines.new("POLY"); sp.points.add(len(lp)-1); sp.use_cyclic_u=True
            for q,(x,y) in zip(sp.points,lp): q.co=(x*h,y*h,0,1)
        o=bpy.data.objects.new("t",cu); bpy.context.collection.objects.link(o); bpy.context.view_layer.update(); me=bpy.data.meshes.new_from_object(o); bpy.data.objects.remove(o)
        bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        for f in bm.faces: f.material_index=0 if len(ms)==1 or abs(f.normal.z)>.95 or abs(f.normal.z)<.05 or f.normal.z<0 else (1 if f.normal.y>.1 or f.normal.y>-.1 and f.normal.x<0 else 2)
        q=bpy.data.objects.new("t",bpy.data.meshes.new("t")); bm.to_mesh(q.data); bm.free(); [q.data.materials.append(M[m]) for m in ms]; bpy.context.collection.objects.link(q); return q
    x=0; gl=[]
    for ch in s:
        if ch==" ": x+=h*.36; continue
        w=max(q[0] for q in ABC[ch][0])*h; gl.append((ch,x,w)); x+=w+h*.13
    x-=h*.13
    for i,(ch,at,w) in enumerate(gl):
        mid=at+w/2-x/2; u=mid/(x/2); r=math.radians((1 if i%2 else -1)*rnd.uniform(2,6.5)-u*arch*6); dz=arch*(1-u*u)*h*.35+(1 if i%3 else -1)*rnd.uniform(.02,.07)*h; sc=rnd.uniform(.96,1.09)
        for k,(o,y) in enumerate(((one(ch,-.06*h/3.5,.3,.17,face),-.5),(one(ch,.27*h/3.5,.24,0,back),.2))):
            parts[k].append(move(o,Matrix.Translation((mid,y,dz+h/2))@Matrix.Rotation(-r,4,"Y")@Matrix.Rotation(math.pi/2,4,"X")@Matrix.Scale(sc,4)@Matrix.Translation((-w/2,-h/2,0))))
    join(piece+"_Face",parts[0]); join(piece+"_Back",parts[1])
def zig(x0,x1,z,h,n,m,y,up=True):
    """a row of raised triangles on a wall"""
    r=[]; w=(x1-x0)/n
    for i in range(n): a=x0+i*w; r.append(slab([(a+.06*w,z if up else z+h),(a+.94*w,z if up else z+h),(a+w/2,z+h if up else z)],.12,m,"y",y-.12,0))
    return r
def dia(x,z,w,h,m,y,th=.14,bev=.03): return slab([(x-w/2,z),(x,z-h/2),(x+w/2,z),(x,z+h/2)],th,m,"y",y-th,bev)
def box(c,s,m): return rb(c,s,m,0)
def rosette(x,z,r,ms,y): return [slab([(x+cos(k/16*tau)*r*q,z+sin(k/16*tau)*r*q) for k in range(16)],.1*(i+1),ms[i],"y",y-.1*(i+1),.02) for i,q in enumerate((1,.68,.34))]
# ---------------------------------------------------------------- PANEL 1 plains gate, 24 high
TUN=(-1.9,3.3)                                                                                   # the gates stand 2.8 before the wall; the lining runs back into it
def lantern(x,y,z):
    """the iron lantern of the sheet, hanging from (x,y,z): iron parts, glowing glass"""
    return [tube("h",[(x,y,z,.07),(x,y,z-.4,.07)],["iron"],5),rb((x,y,z-.55),(1.3,1.3,.45),"iron",.08,.35),rb((x,y,z-2.6),(1.3,1.3,.28),"iron",.08)]+[rb((x+a*.52,y+b*.52,z-1.6),(.15,.15,1.8),"iron",.03) for a in(-1,1) for b in(-1,1)],rb((x,y,z-1.62),(.86,.86,1.62),"glass",.15)
def patch(x,y,rx,ry,m,seed,h=.1,n=15):
    """a low heap with a wandering edge: sand and snow that blew in"""
    rn=random.Random(seed); e=[(rn.uniform(.82,1.12)) for _ in range(n)]; bm=bmesh.new(); R=[[bm.verts.new((x+cos(k/n*tau)*rx*q*e[k],y+sin(k/n*tau)*ry*q*e[k],z)) for k in range(n)] for q,z in((1,-.12),(1,.02),(.8,h*.75))]; c=bm.verts.new((x,y,h))
    for i in range(2):
        for k in range(n): bm.faces.new((R[i][k],R[i][(k+1)%n],R[i+1][(k+1)%n],R[i+1][k]))
    for k in range(n): bm.faces.new((R[2][k],R[2][(k+1)%n],c))
    bm.faces.new(R[0]); return obj("p",bm,[m])
def plains():
    r=[]
    for s in(-1,1):
        r+=[beam((s*7.7,-1.7,0),(s*7.5,-1.7,18.4),1.9,1.9,"timber",.22),rb((s*7.7,-1.7,.5),(2.7,2.7,1.0),"stone2",.2)]
        for z in(11.6,12.05,12.5): r.append(ring((s*7.57,-1.7,z),1.32,.23,"rope",12))
        for k in(-1,1): r.append(beam((s*7.5-1.15*k,-2.85,16.3),(s*7.5+1.15*k,-2.85,18.9),.36,.26,"rope",.08))
        r+=[rb((s*5.55,sum(TUN)/2,4.5),(1.0,TUN[1]-TUN[0],9),"timber2",.12)]                       # what carries the arch
        r+=[rb((s*5.55,TUN[0]-.05,z),(1.16,.3,.5),"timber3",.08) for z in(.3,8.8)]
        f=[V((s*9.5,-3.4,0)),V((s*10.5,-5.6,0)),V((s*11.5,-7.8,0))]                                # fences open the way like two arms
        r+=[turnz_at(rb((0,0,2),(.75,.75,4.0),"timber2",.14),-24*s,p) for p in f]+[beam(f[0]+V((0,0,z))-(f[2]-f[0])*.12,f[2]+V((0,0,z+d))+(f[2]-f[0])*.12,.34,.6,"timber3",.1) for z,d in((1.35,.12),(2.9,-.14))]
        r+=[beam((s*7.5,-1.7-3.3,18.9),(s*7.5,-1.7,23.6),.6,.8,"timber2",.1),beam((s*7.5,-1.7+3.3,18.9),(s*7.5,-1.7,23.6),.6,.8,"timber2",.1)]
    r+=[beam((-10.9,-1.7,17.5),(10.9,-1.7,17.7),1.9,2.1,"timber2",.24)]
    for x in(-3.2,3.2): r+=[ring((x+q,-1.7,17.6),1.42,.17,"rope",10,"x") for q in(-.32,0,.32)]
    N=11                                                                                          # plank arch
    for k in range(N):
        t=math.pi*(k+.5)/N; w=2*5.6*math.tan(math.pi/N/2)*1.06; o=rb((0,0,5.75),(w,TUN[1]-TUN[0]+.1*(k%2),.8),"timber" if k%2 else "timber3",.1); r.append(move(o,Matrix.Translation((0,sum(TUN)/2,9))@Matrix.Rotation(math.pi/2-t,4,"Y")))
    for k in range(-1,2): r.append(rb((k*.95,-2.1,15.2),(.8,.5,1.5),"timber3",.1))
    rn=random.Random(4); A=V((0,-1.7,24.1)); E_=V((0,-6.0,18.5)); d=E_-A                          # straw roof: four shaggy rows, thin pointed bundles over a board
    for side in(1,-1):
        fl=lambda p:V((p.x,-1.7+(p.y+1.7)*side,p.z)); q=[A,A+d*.93]; r.append(slab_between(fl(q[0])-V((0,0,.42)),fl(q[1])-V((0,0,.42)),22.4,.3,"strawd"))
        for row,(a,b) in enumerate(((.62,1.06),(.42,.84),(.2,.62),(-.02,.4)) if side==1 else ((.45,1.0),(.0,.55))):
            n=30 if side==1 else 15
            for k in range(n):
                x=-11.5+23*(k+.5)/n+rn.uniform(-.2,.2); g=rn.uniform(-.04,.07); w=.52*30/n*rn.uniform(.9,1.15); up=V((0,-.79,.61))*(.16+.1*rn.random()); lean=rn.uniform(-.35,.35)
                P=[A+d*a,A+d*(a+(b-a)*.62)+up,A+d*(b+g)+up*.4]; m=rn.choice(("straw","straw","hay_")); r.append(tube("s",[(x,*fl(P[0]).yz,w*.8),(x+lean*.5,*fl(P[1]).yz,w),(x+lean,*fl(P[2]).yz,w*.16)],[m,"strawd"],5,.6,pick=lambda i,s_:1 if i==1 and s_%5==2 else 0))
    r.append(tube("p",[(-12.7,-1.7,24.35,.48),(0,-1.7,24.55,.54),(12.7,-1.7,24.3,.46)],["timber2"],8)); r.append(tube("p",[(-11.7,-1.7,24.05,.8),(0,-1.7,24.2,.86),(11.7,-1.7,24.0,.8)],["straw"],8))
    for x in(-8,0,8): r+=[ring((x+q,-1.7,24.2),1.0,.16,"rope",10,"x") for q in(-.2,.2)]
    ir,gl=lantern(10.2,-3.0,13.6); r+=[tube("a",[(8.6,-2.4,13.4,.14),(9.6,-2.9,14.0,.13),(10.2,-3.0,13.6,.1)],["iron"],6)]+ir+[patch(-3.4,-6.4,6.2,4.2,"sand",5,.12),patch(5.2,-4.8,4.6,2.6,"sand",6,.16),patch(0,-.8,5.0,3.4,"sand",8,.1)]
    join("Plains_Gate",r); join("Plains_Glow",[gl])
# ---------------------------------------------------------------- PANEL 2 golden gate, 32 high
STEP=3.0
def doors():
    """the gate is still shut: two dark leaves that fill the arch, gold bands, studs, rings, a big star seal over the gap"""
    z=STEP; R=5.15; r=[]; top=lambda x:z+8.2+math.sqrt(max(0,R*R-x*x))
    for s in(-1,1):
        n=5; w=(R-.03)/n
        for k in range(n):
            a,b=.04+k*w,.04+(k+1)*w-.05; P=[(s*a,z),(s*b,z),(s*b,top(b)),(s*(a+b)/2,top((a+b)/2)),(s*a,top(a))]; r.append(slab(P,.55,"dark1" if k%2 else "dark2","y",-.15-.06*(k%2),.08))
        for q in(1.3,4.9,8.6):
            r+=[slab([(s*x,z+q+v) for x,v in((5.0,-.42),(1.5,-.42),(1.1,-.75),(.35,0),(1.1,.75),(1.5,.42),(5.0,.42))],.24,"gold","y",-.42,.07)]+[ball("n",(s*x,-.46,z+q),(.26,.2,.26),"gold3",8) for x in(1.75,2.8,3.85)]
        r+=[rb((s*.24,-.32,z+5.2),(.42,.35,10.4),"gold2",.08),rb((s*2.55,-.34,z+.28),(4.9,.35,.56),"gold2",.08),ring((s*1.5,-.75,z+3.3),.62,.13,"gold3",14,"y"),ball("k",(s*1.5,-.5,z+3.92),(.36,.3,.36),"gold2",10)]
    r.append(slab([(-R+.05,z),(R-.05,z)]+[(cos(k/12*math.pi)*(R-.05),z+8.2+sin(k/12*math.pi)*(R-.05)) for k in range(13)],.3,"dark2","y",.35,0))
    c=(0,z+6.75)
    r+=[slab([(cos(k/20*tau)*q,c[1]+sin(k/20*tau)*q) for k in range(20)],.2,m,"y",y,.05) for q,m,y in((1.75,"gold2",-.72),(1.42,"red2",-.8))]
    r+=[slab([(cos((k+.25*0)/16*tau+tau/4)*(1.3 if k%2==0 and k%4==0 else 1.0 if k%2==0 else .5),c[1]+sin(k/16*tau+tau/4)*(1.3 if k%4==0 else 1.0 if k%2==0 else .5)) for k in range(16)],.26,"gold3","y",-1.0,.05),ball("g",(0,-1.02,c[1]),(.4,.24,.4),"red",12)]
    join("Hard_Doors",r)
def golden():
    r=[]
    for i in range(5):
        w=17.6+1.5*(4-i); y0=-3.2-1.5*(4-i)
        r.append(rb((0,(y0+2.9)/2,.3+.6*i),(w,2.9-y0,.6),"stone" if i%2 else "stone3",.1))
        n=6
        for k in range(1,n): r.append(rb((-w/2+w*(k+(i%2)*.4-.2)/n,y0+.02,.3+.6*i),(.1,.12,.5),"stone4",.02))
    for s in(-1,1):
        x=s*7.3; z=STEP
        r+=[rb((x,-1.8,z+.5),(3.2,3.2,1.0),"gold2",.16),rb((x,-1.8,z+1.25),(2.8,2.8,.6),"gold",.14)]
        r.append(tube("c",[(x,-1.8,z+1.5,1.18),(x,-1.8,z+2.0,1.05),(x,-1.8,z+7,1.0),(x,-1.8,z+12.6,.95),(x,-1.8,z+13.0,1.15)],["gold","gold2"],16,1,0,0,lambda i,k:k%2))
        r+=[ring((x,-1.8,z+q),1.12,.16,"gold3",16) for q in(2.1,4.2,10.6,12.6)]+[ball("g",(x,-2.85,z+q),(.3,.2,.3),"red",10) for q in(3.1,11.6)]
        r+=[rb((x,-1.8,z+13.5),(2.6,2.6,.8),"gold",.14),rb((x,-1.8,z+14.2),(3.2,3.2,.7),"gold2",.14)]
        for k in(-1,1): r.append(ring((x+k*.95,-3.2,z+13.5),.42,.17,"gold3",12,"y"))
        r+=[rb((s*5.35,-.6,z+4.1),(1.1,2.6,8.2),"gold2",.12)]+[dia(s*5.35,z+q,.62,1.5,"gold3",-1.9) for q in(1.6,3.8,6.0)]
        r+=[slab([(s*6.0,z+13.6),(s*6.0,z+9.6),(s*2.6,z+13.6)],.7,"gold","y",-1.5,.08),ring((s*5.1,-1.56,z+12.55),.5,.13,"gold3",12,"y")]
        # railings down the steps
        a,b=V((s*9.3,-3.0,STEP)),V((s*11.6,-10.2,0)); d=b-a
        for p in(a,b): r+=[rb((p.x,p.y,(p.z+3.4)/2),(1.1,1.1,p.z+3.4),"gold2",.14),rb((p.x,p.y,p.z+3.55),(1.45,1.45,.4),"gold",.1),ball("k",(p.x,p.y,p.z+4.1),(.52,.52,.52),"gold3",12)]
        r+=[beam(a+V((0,0,3.0)),b+V((0,0,3.0)),.62,.42,"gold",.08),beam(a+V((0,0,.55)),b+V((0,0,.55)),.6,.36,"gold2",.08)]
        for k in range(1,6): p=a+d*k/6; r.append(tube("b",[(p.x,p.y,p.z+.6,.16),(p.x,p.y,p.z+1.2,.3),(p.x,p.y,p.z+1.7,.17),(p.x,p.y,p.z+2.3,.27),(p.x,p.y,p.z+2.9,.15)],["gold"],7))
    z=STEP; N=13
    for k in range(N):
        t=math.pi*(k+.5)/N; w=2*5.3*math.tan(math.pi/N/2)*1.05; o=rb((0,0,5.45),(w,2.7,1.0),"gold" if k%2 else "gold3",.1); r.append(move(o,Matrix.Translation((0,-.6,z+8.2))@Matrix.Rotation(math.pi/2-t,4,"Y")))
    r+=[rb((0,-2.2,z+13.6),(1.5,.9,1.9),"gold2",.14,1.25),ball("g",(0,-2.7,z+13.7),(.46,.25,.56),"red",12)]
    r+=[rb((0,-1.6,z+15.2),(18.4,3.2,1.3),"gold",.14),rb((0,-1.7,z+16.35),(19.6,3.8,1.0),"gold2",.16),rb((0,-1.7,z+17.1),(17.0,3.0,.6),"gold",.12)]
    r+=[dia(-8+k*1.6,z+15.2,1.05,.86,"red" if k%2 else "teal",-3.2) for k in range(11)]
    r+=[rb((-8.6+k*1.323,-3.35,z+15.98),(.62,.6,.42),"gold3",.06) for k in range(14)]
    join("Hard_Gate",r); doors()
    if not os.environ.get("HAT"): return                                                          # the crown belonged to a boss: HAT=1 builds it again
    # the crown: his hat in gold
    N=44; rn=random.Random(7); bm=bmesh.new(); prof=[(0,3.3),(1.0,3.35),(1.9,2.8),(2.2,1.5),(2.35,.35),(2.6,0),(4.0,-.1),(5.6,.05),(7.0,.5)]; R=[]
    for i,(q,h) in enumerate(prof):
        R.append([bm.verts.new((cos(s/N*tau)*q*(1+(.06*rn.uniform(-1,1.2) if i==8 else 0)),sin(s/N*tau)*q*.8*(1+(.06*rn.uniform(-1,1.2) if i==8 else 0)),h-(.55*math.exp(-(cos(s/N*tau)*q/.7)**2) if i<3 else 0)+(max(0,i-5)*.16*cos(2*s/N*tau)))) for s in range(N)])
    for i in range(len(R)-1):
        for s in range(N): f=bm.faces.new((R[i][s],R[i][(s+1)%N],R[i+1][(s+1)%N],R[i+1][s])); f.material_index=2 if i==3 else (1 if i in(5,7) or i<3 and s%6==0 else 0)
    bmesh.ops.remove_doubles(bm,verts=R[0],dist=.03); h=obj("h",bm,["gold","gold2","red"]); md=h.modifiers.new("t","SOLIDIFY"); md.thickness=.28; bpy.context.view_layer.objects.active=h; bpy.ops.object.modifier_apply(modifier="t")
    t=[h]+[tube("w",[(cos(a/40*tau)*q,sin(a/40*tau)*q*.8,z_+.16*k_*cos(2*a/40*tau),.085) for a in range(41)],["gold2"],5) for q,z_,k_ in((3.3,.08,.5),(4.7,.12,1.3),(6.1,.36,2.3))]+[rb((0,-1.92,.95),(1.15,.3,1.15),"gold3",.08),rb((0,-2.0,.95),(.6,.3,.6),"red2",.04)]
    o=join("Hard_Hat",t); move(o,Matrix.Translation((0,-2.4,z+17.9))@Matrix.Rotation(math.radians(9),4,"X"))
# ---------------------------------------------------------------- PANEL 3 snow gate, 26 high
def birchlog(a,b,ra,rb_,seed):
    rn=random.Random(seed); a,b=V(a),V(b); d=(b-a).normalized(); u=d.orthogonal().normalized(); w=d.cross(u); L=(b-a).length
    r=[tube("l",[(*(a+d*L*k/4+u*.12*sin(k*2+seed)),ra+(rb_-ra)*k/4) for k in range(5)],["bark"],11,1,0,.07)]
    for k in range(int(L*.9)):
        t=rn.random()*tau; s=rn.uniform(.05,.95); c=a+d*L*s; q=ra+(rb_-ra)*s; p=[c+d*z_+(u*cos(t+g)+w*sin(t+g))*(q+.03) for z_,g in((0,-.55),(.13,0),(0,.55),(-.11,.05))]
        bm=bmesh.new(); n=(u*cos(t)+w*sin(t)); vs=[bm.verts.new(x) for x in p]; ws=[bm.verts.new(x+n*.07-(x-c).normalized()*.02) for x in p]; bm.faces.new(ws); bm.faces.new(vs)
        for i in range(4): bm.faces.new((vs[i],vs[(i+1)%4],ws[(i+1)%4],ws[i]))
        r.append(obj("m",bm,["mark"],False))
    return r
def star8(x,z,R,ms,y):
    """the eight-pointed folk star"""
    return [slab([(x+cos(k/16*tau+tau/4)*R*q*(1 if k%2==0 else .56),z+sin(k/16*tau+tau/4)*R*q*(1 if k%2==0 else .56)) for k in range(16)],.14*(i+1),ms[i],"y",y-.14*(i+1),.03) for i,q in enumerate((1,.7,.36))]
def snowy():
    r=[]; sn=[]
    for s in(-1,1):
        r+=birchlog((s*7.4,-1.6,-.2),(s*7.2,-1.6,15.2),1.02,.84,3+s)+birchlog((s*9.9,-2.2,-.2),(s*9.5,-2.0,13.2),.62,.45,6+s)
        r+=[tube("t",[(s*9.75,-2.1,8.6,.26),(s*11.0,-2.4,10.6,.18),(s*11.5,-2.5,12.4,.06)],["bark"],7),tube("t",[(s*9.6,-2.0,11.0,.2),(s*8.8,-2.5,12.6,.07)],["bark"],6),tube("t",[(s*7.5,-2.3,4.6,.3),(s*8.4,-3.3,6.0,.2),(s*8.5,-3.7,7.3,.06)],["bark"],6)]
        r+=[rb((s*5.6,sum(TUN)/2,6.6),(.95,TUN[1]-TUN[0],13.2),"timber2",.12),beam((s*5.4,-1.7,9.2),(s*2.2,-1.7,12.9),.8,.7,"timber3",.1)]+[dia(s*5.6,q,.7,1.7,m,TUN[0]) for q,m in((2.2,"red"),(4.4,"cream"),(6.6,"blue"),(8.8,"cream"),(11,"red"))]
        r.append(beam((s*12.3,-2.0,15.4),(0,-2.0,24.0),1.5,1.7,"timber",.18))
        for k in range(1,8): r.append(slab([(s*12.3*(1-k/8)+q*.42,15.35+8.6*k/8+w_*.5) for q,w_ in((-1,0),(0,-1),(1,0),(0,1))],.16,("red","cream","blue")[k%3],"y",-2.9,.03))
        r+=[beam((s*5.4,-1.9,17.0),(s*.8,-1.9,21.8),.85,.9,"timber3",.12)]
        n=9                                                                                       # snow on the roof, thick, with a soft wavy edge
        sn.append(tube("s",[(s*(13.5-13.5*k/n),-2.0,16.25+9.6*k/n+.14*sin(k*2.1),(.8 if k==0 else 1.12)+.17*sin(k*1.7+s)) for k in range(n+1)],["snow"],10,1.7,0,.08))
        for k in range(7):
            t=(k+.6)/7.4; x=s*13.0*(1-t); L=.9+.8*abs(sin(k*2.7+s)); r.append(tube("i",[(x,-3.62,15.95+9.1*t,.2),(x,-3.66,15.95+9.1*t-L*.6,.12),(x,-3.66,15.95+9.1*t-L,.015)],["ice"],6))
        sn+=[patch(s*8.4,-3.4,4.2,3.0,"snow",20+s,1.0),patch(s*11.0,-2.6,3.0,2.4,"snow",30+s,1.6),patch(s*7.2,-6.6,3.4,2.0,"snow",40+s,.3)]
    sn+=[ball("t",(0,-2.0,25.7),(1.5,1.8,1.05),"snow",12),patch(-2.6,-4.0,4.0,2.4,"snow2",51,.14),patch(1.5,.6,5.2,3.6,"snow",52,.16)]
    r+=birchlog((-10.2,-1.7,14.2),(10.2,-1.7,14.5),.92,.88,11)
    r+=[rb((0,sum(TUN)/2,13.8),(12.4,TUN[1]-TUN[0],2.2),"timber2",.12),beam((0,-1.95,15.4),(0,-1.95,23.0),1.1,1.1,"timber2",.14)]+star8(0,20.9,1.75,("red","cream","blue"),-2.5)
    r+=[rb((0,-1.9,16.9),(15.6,.9,1.0),"timber3",.12)]+[dia(-6.6+k*1.65,16.9,.95,.7,("red","blue","cream")[k%3],-2.36) for k in range(9)]
    rn=random.Random(5)                                                                           # chimney of single stones
    for i in range(6):
        for k in range(4):
            t=k/4*tau+(i%2)*.78; r.append(rb((8.0+cos(t)*.72,-.9+sin(t)*.72,18.2+i*.98),(1.42,1.42,.9),("brick","brick2","stone")[(i+k)%3],.16,1,(0,0,math.degrees(t)+rn.uniform(-6,6))))
    sn+=[ball("c",(8.0,-.9,24.2),(1.75,1.75,.62),"snow",12)]+[tube("b",[(a,-1.7,15.1,.2),((a+b)/2,-1.8,15.3,.62),(b,-1.7,15.15,.2)],["snow"],8,1.3) for a,b in((-9.8,-5.2),(-3.8,1.0),(4.2,9.6))]
    join("Snow_Gate",r); join("Snow_Snow",sn)
# ---------------------------------------------------------------- PANEL 4 column and wall, 28 high
def column():
    C=2.0                                                                                         # fat, like the picture: a player is as wide as a third of it
    r=[rb((0,0,.65),(5.8,5.8,1.3),"stone2",.24),rb((0,0,1.85),(5.0,5.0,1.2),"stone",.24),rb((0,0,2.8),(4.5,4.5,.8),"stone3",.2)]+[ball("b",(x*1.9,-2.92,.7),(.28,.2,.28),"timber2",8) for x in(-1,1)]
    r.append(tube("s",[(0,0,3.1,C+.16),(0,0,3.6,C+.02),(0,0,12,C),(0,0,21.6,C-.05)],["timber"],18))
    def band(z,h,m,q=.09): return tube("b",[(0,0,z,C-.1),(0,0,z,C+q),(0,0,z+h,C+q),(0,0,z+h,C-.1)],[m],18)
    def tri(z,h,n,m,up):
        out=[]
        for k in range(n):
            a=k/n*tau; w=tau/n*.46; q=C+.17; P=[(a-w,z if up else z+h),(a+w,z if up else z+h),(a,z+h if up else z)]
            bm=bmesh.new(); f=[bm.verts.new((cos(t)*q,sin(t)*q,y)) for t,y in P]; g=[bm.verts.new((cos(t)*(C-.05),sin(t)*(C-.05),y)) for t,y in P]; bm.faces.new(f); [bm.faces.new((f[i],f[(i+1)%3],g[(i+1)%3],g[i])) for i in range(3)]; bm.faces.new(g); out.append(obj("t",bm,[m],False))
        return out
    for z in(3.9,16.4): r+=[band(z,.45,"cream"),band(z+.45,1.75,"teal"),*tri(z+.55,1.55,9,"cream",True),band(z+2.2,.4,"orange",.16),band(z+2.6,1.75,"red"),*tri(z+2.7,1.55,9,"yellow",False),band(z+4.35,.45,"cream")]
    r+=[band(9.1,.35,"timber2",.12),band(15.2,.35,"timber2",.12),rb((0,0,22.0),(4.5,4.5,.8),"timber2",.18),rb((0,0,23.6),(4.2,4.2,2.4),"timber",.18,1.32),rb((0,0,25.3),(6.0,6.0,1.1),"timber3",.2),rb((0,0,26.2),(5.2,5.2,.8),"timber2",.16)]
    for a in(-90,0,90):                                                                           # carved leaves on the three faces one sees
        for x in(-1.35,0,1.35): r.append(turnz(move(slab([(x+q,w_) for q,w_ in((-.3,.2),(0,-.05),(.3,.2),(.5,1.75),(0,2.1),(-.5,1.75))],.26,"timber3" if x else "orange","y",-.2,.05),Matrix.Translation((0,-2.17,22.6))@Matrix.Rotation(math.radians(15),4,"X")),a))
    def brace(f): P=[V(f(k/5*math.pi/2)) for k in range(6)]; return [beam(P[k],P[k+1] if k==4 else P[k].lerp(P[k+1],1.12),1.05,1.1,"timber2",.12) for k in range(5)]
    for s in(-1,1): r+=brace(lambda t:(s*(1.9+5.4*(1-cos(t))),.2,20.2+6.8*sin(t)))              # curved braces along the wall
    r+=brace(lambda t:(0,-1.9-5.6*(1-cos(t)),20.2+9.4*sin(t)))                                  # and one up to the roof
    join("Column",r)
def panel(xs,low,rows,top,m,back=.4):
    """closed plaster: a grid in front, so the baked shadow fades softly under each beam; low(x) = its lower edge"""
    bm=bmesh.new(); F=[[bm.verts.new((x,0,low(x)+(top-low(x))*q)) for q in rows] for x in xs]; B=[[bm.verts.new((x,back,z)) for z in(low(x),top)] for x in xs]; n=len(rows)
    for c in range(len(xs)-1):
        for k in range(n-1): bm.faces.new((F[c][k],F[c+1][k],F[c+1][k+1],F[c][k+1]))
        bm.faces.new((B[c][0],B[c][1],B[c+1][1],B[c+1][0])); bm.faces.new((F[c][0],B[c][0],B[c+1][0],F[c+1][0])); bm.faces.new((F[c][-1],F[c+1][-1],B[c+1][1],B[c][1]))
    for c in(0,-1): bm.faces.new([*F[c],B[c][1],B[c][0]])
    return obj("w",bm,[m],False)
def worn(x,z,seed):
    """plaster came off: a ragged darker edge with the bricks behind it"""
    rn=random.Random(seed); r=[slab([(x+cos(i/9*tau)*rn.uniform(1.75,2.5),z+sin(i/9*tau)*rn.uniform(1.0,1.45)) for i in range(9)],.09,"plaster2","y",-.08,.02)]
    for j,(n,o) in enumerate(((2,.1),(3,-.1),(2,.35))):
        for k in range(n): r.append(box((x+(k-(n-1)/2)*1.12+o,-.1,z+(j-1)*.62),(rn.uniform(.94,1.04),.22,.52),rn.choice(("brk","brk2","brk"))))
    return r
def wallrow(skip=0):
    """planks below, painted strip above; skip = half width of a gate"""
    r=[]; n=15; w=25.6/n
    for k in range(n):
        x=-12.8+(k+.5)*w
        if skip and abs(x)<skip: continue
        r.append(rb((x,-.27,3.9),(w*.95,.5,7.2),("timber","timber3","timber")[k%3],.1))
    for s in(-1,1) if skip else(0,):
        a,b=(skip,12.8) if skip else(0,25.6); c=s*(a+b)/2 if skip else 0; L=b-a if skip else b
        r+=[rb((c,-.05,3.8),(L,.3,7.6),"dark1",0.02),rb((c,-.5,7.8),(L,1.05,.8),"timber2",.16),rb((c,-.55,.6),(L,1.1,1.2),"timber2",.16),rb((c,-.4,7.25),(L,.6,.3),"orange",.05)]
    r+=[rb((0,-.35,22.0),(25.6,.8,.7),"timber2",.12),rb((0,-.35,26.0),(25.6,.8,.7),"timber2",.12),rb((0,.1,24.0),(25.6,.5,3.4),"teal",.02)]
    n=9; w=25.6/n
    for k in range(n): x=-12.8+(k+.5)*w; r+=[dia(x,24,w*.86,2.7,"cream",-.12,.12),dia(x,24,w*.5,1.55,"red",-.22,.12,0),dia(x,24,w*.2,.62,"yellow",-.32,.1,0)]
    r+=zig(-12.8,12.8,22.36,.62,18,"orange",-.14,True)+zig(-12.8,12.8,25.02,.62,18,"orange",-.14,False)
    r.append(rb((0,-.6,27.4),(26.6,2.4,2.2),"timber",.2)); return r
ROWS=(0,.07,.18,.45,.8,.93,1)
def walls():
    r=wallrow(); r.append(panel([-12.8,-9,-7.4,-5.4,0,5.4,7.4,9,12.8],lambda x:7.6,ROWS,22.2,"plaster"))
    for s in(-1,1):                                                                               # timber frame: two studs with curved braces make a middle field for a banner
        r+=[rb((s*8.0,-.32,14.9),(1.1,.85,13.6),"timber",.14),rb((s*8.0,-.4,8.5),(1.6,1.05,.7),"timber2",.12),rb((s*8.0,-.4,21.4),(1.6,1.05,.7),"timber2",.12)]
        for g in(-1,1):
            P=[V((s*8.0+g*(.4+3.6*(1-cos(t))),-.3,17.6+3.9*sin(t))) for t in(0,.5,1.0,math.pi/2)]; r+=[beam(P[k],P[k].lerp(P[k+1],1.1 if k<2 else 1),.5,.62,"timber2",.08) for k in range(3)]
    r+=worn(-3.9,11.3,2)+worn(10.6,12.6,5); r+=[slab([(x,z),(x+.5,z-1.2),(x+.35,z-2.4),(x+1.0,z-3.5),(x+.62,z-2.4),(x+.72,z-1.2)],.05,"plaster2","y",-.05,0) for x,z in((3.6,20.4),(-11.8,16.0))]
    join("Wall",r)
    H=5.6; r=wallrow(6.0); arch=[-H*cos(math.pi*k/12) for k in range(13)]
    for s in(-1,1): r.append(panel(sorted((s*H,s*7,s*9,s*12.8)),lambda x:7.6,ROWS,22.2,"plaster"))
    r+=[panel(sorted((s*H,s*6.4)),lambda x:0,(0,1),7.6,"plaster2") for s in(-1,1)]
    r.append(panel(arch,lambda x:9+math.sqrt(max(0,H*H-x*x)),(0,.25,.7,.9,1),22.2,"plaster")); r+=worn(-10.4,15.5,9); join("WallGate",r)
# ---------------------------------------------------------------- PANEL 5 floor and roof
def stonering(r0,r1,n,top,seed,ms,deep=.34,gap=.1,bev=.16,seg=1):
    out=bmesh.new(); rn=random.Random(seed); cuts=[k/n*tau+rn.uniform(-.16,.16)*tau/n for k in range(n)]
    for k in range(n):
        a,b=cuts[k],cuts[(k+1)%n]+(tau if k==n-1 else 0); m=max(seg,round((b-a)*r1/4)); dz=rn.uniform(-.03,.03); T=[a+(b-a)*i/m for i in range(m+1)]
        def loop(g,z): return [out.verts.new((cos(t+(g/r0 if i==0 else -g/r0 if i==m else 0))*(r0+g),sin(t+(g/r0 if i==0 else -g/r0 if i==m else 0))*(r0+g),z)) for i,t in enumerate(T)]+[out.verts.new((cos(t+(g/r1 if i==m else -g/r1 if i==0 else 0)*-1)*(r1-g),sin(t+(g/r1 if i==m else -g/r1 if i==0 else 0)*-1)*(r1-g),z)) for i,t in reversed(list(enumerate(T)))]
        lo,hi=loop(gap/2,top-deep),loop(gap/2,top-bev+dz); up=loop(gap/2+bev,top+dz); mi=rn.randrange(len(ms)); L=len(lo)
        for A_,B_ in((lo,hi),(hi,up)):
            for i in range(L): f=out.faces.new((A_[i],A_[(i+1)%L],B_[(i+1)%L],B_[i])); f.material_index=mi
        for i in range(m):
            for q in(up,lo): f=out.faces.new((q[i],q[i+1],q[L-2-i],q[L-1-i])); f.material_index=mi
    bmesh.ops.recalc_face_normals(out,faces=out.faces); me=bpy.data.meshes.new("s"); out.to_mesh(me); out.free(); [me.materials.append(M[m]) for m in ms]
    o=bpy.data.objects.new("s",me); bpy.context.collection.objects.link(o)
    return o
def disk(r,z,m,n=48): return flat("d",[(cos(k/n*tau)*r,sin(k/n*tau)*r,z) for k in range(n)],m)
def floor():
    T=("stone","stone2","stone3"); r=[disk(49,-.2,"stone4",60)]
    for i,(a,b,n) in enumerate(((16,21,18),(21,26.5,21),(26.5,32,26),(32,38,29),(38,43.5,34),(43.5,49,38))): r.append(stonering(a,b,n,0,i+3,T))
    join("Floor",r)
    r=[stonering(13.4,16,22,.55,21,T,.9,.08,.12),stonering(10.6,13.4,18,1.1,22,("stone3","stone"),1.2,.08,.12),disk(10.7,1.0,"stone3",40)]
    def torus(q,w,z,m,n=48):
        bm=bmesh.new(); R=[[bm.verts.new((cos(k/n*tau)*(q+u),sin(k/n*tau)*(q+u),z+h)) for k in range(n)] for u,h in((-w,-.1),(-w,.05),(-w*.6,.1),(w*.6,.1),(w,.05),(w,-.1))]
        for i in range(6):
            for k in range(n): bm.faces.new((R[i][k],R[i][(k+1)%n],R[(i+1)%6][(k+1)%n],R[(i+1)%6][k]))
        return obj("t",bm,[m])
    r+=[torus(9.9,.42,1.05,"gold"),torus(6.6,.26,1.05,"gold2"),torus(2.0,.2,1.12,"gold")]
    def blade(a,L,w,z,m1,m2):
        d,s=V((cos(a),sin(a),0)),V((-sin(a),cos(a),0)); o=V((0,0,z)); k=d*L*.24
        for sg,m in((1,m1),(-1,m2)):
            bm=bmesh.new(); P=[o+V((0,0,.2)),o+k+s*w*sg,o+d*L]; Q=[p-V((0,0,.35)) for p in P]; P[1]=P[1]-V((0,0,.14)); P[2]=P[2]-V((0,0,.14)); a_=[bm.verts.new(p) for p in P]; b_=[bm.verts.new(p) for p in Q]; bm.faces.new(a_); bm.faces.new(b_); [bm.faces.new((a_[i],a_[(i+1)%3],b_[(i+1)%3],b_[i])) for i in range(3)]; r.append(obj("b",bm,[m],False))
    for k in range(4): blade(tau/8+k*tau/4,6.3,1.0,1.1,"gold2","timber2")
    for k in range(4): blade(k*tau/4+tau/4,9.4,1.5,1.18,"gold3","gold2")
    r+=[slab([(cos(k/16*tau)*8.25+cos(k/16*tau+q)*.36,sin(k/16*tau)*8.25+sin(k/16*tau+q)*.36) for q in(0,tau/4,tau/2,tau*.75)],.1,"teal" if k%2 else "red","z",1.02,.02) for k in range(16)]
    join("Dais",r)
def roof():
    R0,Z0,R1,Z1=48.5,28.2,12.0,41.0; P=lambda q,a:V((cos(a)*(R0+(R1-R0)*q),sin(a)*(R0+(R1-R0)*q),Z0+(Z1-Z0)*q)); bm=bmesh.new(); N=48; K=7; rn=random.Random(1); vx={}
    def VX(i,k):
        if (i,k%N) not in vx: vx[(i,k%N)]=bm.verts.new(P(i/K,k%N/N*tau))
        return vx[(i,k%N)]
    for k in range(N):                                                                          # planks, seen from below
        a,b=k/N*tau,(k+1)/N*tau; cut=2+rn.randrange(4); two=[1 if rn.random()<.3 else 0,1 if rn.random()<.3 else 0]   # one board is one colour up to its joint
        for i in range(K):
            f=bm.faces.new([VX(i,k),VX(i,k+1),VX(i+1,k+1),VX(i+1,k)]); f.material_index=two[i>=cut]
    u=V((0,0,.6)); U=[[bm.verts.new(P(q,k/N*tau)+u) for k in range(N)] for q in(0,1)]
    for k in range(N): j=(k+1)%N; bm.faces.new((U[0][k],U[0][j],U[1][j],U[1][k])); bm.faces.new((U[0][k],VX(0,k),VX(0,j),U[0][j])); bm.faces.new((U[1][k],U[1][j],VX(K,j),VX(K,k)))
    o=obj("Roof_Planks",bm,["timber3","timber"],False)
    r=[]
    for k in range(12):
        a=(k+.5)/12*tau; r.append(beam(P(0,a)-V((0,0,.8)),P(1,a)-V((0,0,.8)),1.5,1.9,"timber2",.18)); b=k/12*tau; r.append(beam(P(.02,b)-V((0,0,.45)),P(1,b)-V((0,0,.45)),.8,1.0,"timber",.12))
        for q,w in((.36,1.2),(.7,1.0)): r.append(beam(P(q,a)-V((0,0,1.4)),P(q,a+tau/12)-V((0,0,1.4)),w,w,"timber",.12))
        r+=[beam(P(1,a)-V((0,0,.4)),P(1,a+tau/12)-V((0,0,.4)),1.6,2.6,"timber2",.2),beam((cos(b)*12,sin(b)*12,41.6),(cos(b)*2,sin(b)*2,42.6),.5,.6,"timber2",.08)]
    r.append(tube("h",[(0,0,42.0,1.9),(0,0,42.0,2.2),(0,0,43,2.2),(0,0,43,1.9)],["timber3"],12)); join("Roof_Beams",r)
    o=disk(12.6,42.9,"white",36); o.name="Roof_Glow"
# ---------------------------------------------------------------- PANEL 6 small things
def props():
    join("Pad",[stonering(3.7,4.6,12,.42,31,("stone","stone3","stone2"),.6,.08,.12,3),disk(3.75,.22,"stone4",32)])
    def hoop(q,w,z):
        bm=bmesh.new(); n=40; R=[[bm.verts.new((cos(k/n*tau)*u,sin(k/n*tau)*u,h)) for k in range(n)] for u,h in((q-w,z),(q+w,z),(q+w,z-.06),(q-w,z-.06))]
        for i in range(4):
            for k in range(n): bm.faces.new((R[i][k],R[i][(k+1)%n],R[(i+1)%4][(k+1)%n],R[(i+1)%4][k]))
        return obj("h",bm,["white"],False)
    join("Pad_Glow",[hoop(3.2,.2,.27),hoop(2.3,.09,.27),hoop(1.5,.3,.27)])
    # carpet podium
    def rug(R,z):
        out=[]
        for q,m in((1,"red2"),(.94,"orange"),(.88,"red"),(.6,"cream"),(.56,"blue"),(.3,"orange"),(.25,"red2")): out.append(disk(R*q,z,m,40)); z+=.04
        z-=.04; n=14
        for k in range(n):
            a=k/n*tau; p=lambda t,q,h:(cos(t)*R*q,sin(t)*R*q,z+h); w=tau/n*.42
            out+=[flat("t",[p(a-w,.64,.05),p(a+w,.64,.05),p(a,.85,.05)][::1],"cream" if k%2 else "teal")]
        for k in range(8):
            a=k/8*tau; p=lambda t,q:(cos(t)*R*q,sin(t)*R*q,z+.09); out.append(flat("t",[p(a,.32),p(a+.2,.43),p(a,.54),p(a-.2,.43)],"cream" if k%2 else "yellow"))
        for k in range(56): a=k/56*tau; out.append(turnz(box((0,-R-.02,1.01),(.16,.5,.07),"cream"),k/56*360))          # fringe
        return out
    r=[stonering(4.9,5.8,16,1.0,41,("timber","timber3","timber2"),1.05,.06,.14,2),disk(4.95,.95,"timber2",32)]+rug(4.8,1.0); join("Podium",r)
    # team stage: an arc with five places, open to the front
    RC=24; C=V((0,-RC-1,0)); r=[]
    def arc(q,a,z): t=math.radians(90-a); return (C.x+cos(t)*q,C.y+sin(t)*q,z)
    n=17; span=62
    for k in range(n):
        a,b=-span/2+span*k/n+.12,-span/2+span*(k+1)/n-.12; o=slab([arc(20.6,a,0)[:2],arc(20.6,b,0)[:2],arc(26.6,b,0)[:2],arc(26.6,a,0)[:2]],.4,("timber3","timber")[k%2],"z",1.35,.06); r.append(o)
        c=(a+b)/2; o=turnz(rb((0,0,.7),(21*math.radians(span/n)*.99,.5,1.3),"timber2",.08),-c); p=arc(20.95,c,0); move(o,Matrix.Translation((p[0],p[1],0))); r.append(o)
        o=turnz(dia(0,.7,.95,.8,("red","teal","yellow")[k%3],-.25,.1),-c); move(o,Matrix.Translation((p[0],p[1],0))); r.append(o)
    for s in(-1,1): p=arc(23.6,s*(span/2-.4),0); r.append(move(turnz(rb((0,0,.8),(.6,6.2,1.55),"timber2",.1),-s*(span/2-.4)),Matrix.Translation((p[0],p[1],0))))
    for k in range(5):
        p=arc(23.4,(k-2)*11.6,0); r.append(disc(1.72,[(1.5,0),(1.72,.12),(1.72,.42),(1.55,.55),(1.3,.55)],["timber2","gold","timber","timber3"],24,0,(p[0],p[1])))
    join("Stage",r)
    # striped ball
    bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=24,v_segments=14,radius=1.6); K=("red","yellow","blue","cream","orange","teal")
    for f in bm.faces: c=f.calc_center_median(); f.material_index=6 if abs(c.z)>1.5 else int((math.atan2(c.y,c.x)/tau+1)%1*6)
    o=obj("Ball",bm,[*K,"white"]); o.name="Ball"
    # banner with a pole, hangs at its real height; two colour ways like the sheet
    def banner(name,c1,c2,c3):
        wave=lambda v:-.16*sin(v*.6)
        def cloth(ps,m,y,th=.1):
            bm=bmesh.new(); bm.faces.new([bm.verts.new((u,0,v)) for u,v in ps])
            for k in range(1,12): bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),plane_co=(0,0,k*1.0+.6),plane_no=(0,0,1))
            g=bmesh.ops.extrude_face_region(bm,geom=list(bm.faces)); top={v for v in g["geom"] if isinstance(v,bmesh.types.BMVert)}
            for v in bm.verts: v.co.y=y+wave(v.co.z)-(th if v in top else 0)
            bmesh.ops.dissolve_limit(bm,angle_limit=.01,verts=bm.verts,edges=bm.edges); return obj("c",bm,[m],False)
        r=[tube("p",[(-2.6,-.7,12.2,.2),(2.6,-.7,12.2,.2)],["timber2"],8)]+[ball("k",(s*2.7,-.7,12.2),(.38,.38,.38),"gold",10) for s in(-1,1)]+[ring((s*1.4,-.7,12.2),.32,.1,"gold",10,"x") for s in(-1,1)]
        r+=[cloth([(-2.1,12),(-2.1,3.0),(0,.9),(2.1,3.0),(2.1,12)],c1,-.6),cloth([(-1.85,11.8),(-1.85,3.1),(0,1.25),(1.85,3.1),(1.85,11.8)],"yellow",-.68,.06),cloth([(-1.62,11.6),(-1.62,3.2),(0,1.6),(1.62,3.2),(1.62,11.6)],c1,-.72,.07)]
        for z in(9.7,7.2,4.7): r+=[cloth([(-1.3,z),(0,z+1.15),(1.3,z),(0,z-1.15)],"cream",-.78,.07),cloth([(-.86,z),(0,z+.75),(.86,z),(0,z-.75)],c2,-.84,.07),cloth([(-.36,z),(0,z+.32),(.36,z),(0,z-.32)],c3,-.9,.06)]
        r+=[tube("t",[(x,-.72+wave(z),z+.1,.1),(x,-.74+wave(z),z-.35,.17),(x,-.74+wave(z),z-.95,.12)],["yellow"],6) for x,z in((-2.0,3.0),(-1.0,2.0),(0,.95),(1.0,2.0),(2.0,3.0))]
        for o in r: move(o,Matrix.Translation((0,0,8.6)))
        join(name,r)
    banner("Banner","red","teal","yellow"); banner("BannerTeal","teal","red","yellow")
    # the lantern of the plains gate once more, on an arm: one on each column (middle of the column = 0)
    ir,gl=lantern(0,-3.7,14.3); join("Lantern",[rb((0,-2.05,13.6),(.7,.3,2.0),"iron",.08),tube("a",[(0,-2.1,13.2,.11),(0,-2.7,14.2,.13),(0,-3.3,14.65,.12),(0,-3.7,14.3,.1)],["iron"],6)]+ir); join("Lantern_Glow",[gl])
    # what you see through the gates: a real little place, flat layers from near to far, in its own light
    def room(name,ground,things):
        bm=bmesh.new(); K=14; H=(-.05,4,8,14,26); L=[[bm.verts.new((-cos(math.pi*k/K)*q,sin(math.pi*k/K)*w,z)) for k in range(K+1)] for z,q,w in[(h,13,17) for h in H]+[(26.4,13.4,17.4),(-.45,13.4,17.4)]]; n=len(L)
        for i in range(n):
            for k in range(K): bm.faces.new((L[i][k],L[(i+1)%n][k],L[(i+1)%n][k+1],L[i][k+1]))
        for c in(0,K): bm.faces.new([L[i][c] for i in range(n)])
        r=[obj("s",bm,["white"],False),slab([(-13,0)]+[(-cos(math.pi*k/K)*13.1,sin(math.pi*k/K)*17.1) for k in range(K+1)]+[(13,0)],.4,ground,"z",-.38,0),flat("l",[(-cos(math.pi*k/K)*13.3,sin(math.pi*k/K)*17.3) for k in range(K+1)],"roof",26.2,.3)]
        join("Sky_"+name,r+things)
    pc=lambda ps,m,y,th=.25:slab(ps,th,m,"y",y,0)
    hill=lambda x,w,h,m,y,z=0:pc([(x+w*(k/9*2-1),z+h*(sin(k/9*math.pi)**.8)+.02) for k in range(10)]+[(x+w,z-.3),(x-w,z-.3)],m,y)
    def palm(x,y,h,b):
        P=[(x+b*(q**2),y,h*q,.42-.2*q) for q in(0,.35,.7,1)]; r=[tube("t",P,["ptrunk"],6)]; tx=x+b
        for k,(a,L) in enumerate(((-8,4.2),(24,4.3),(62,3.4),(118,3.4),(156,4.3),(188,4.2),(-38,3.2),(218,3.2))):
            t=math.radians(a); d=lambda q,o,g:(tx+cos(t)*L*q-sin(t)*o,h+sin(t)*L*q+cos(t)*o-g*L*.55*q*q); r.append(pc([d(0,-.12,1),d(.35,-.5,1),d(.7,-.42,1),d(1,0,1),d(.7,.34,1),d(.35,.42,1),d(0,.12,1)],"pleaf" if k%2 else "pleaf2",y-.1-.13*k,.1))
        return r+[ball("c",(tx+q,y-1.3,h-.35),(.32,.32,.36),"ptrunk",6) for q in(-.35,.3)]
    disc_=lambda x,z,q,m,y:pc([(x+cos(k/20*tau)*q,z+sin(k/20*tau)*q) for k in range(20)],m,y)
    room("Plains","sand",[disc_(4.6,8.6,3.0,"halo",14.6),disc_(4.6,8.6,2.1,"sun",14.3),hill(-6,8,5.0,"hill1",13.0),hill(6,8,3.8,"hill1",12.8),hill(1.5,9,2.4,"hill2",11.6),hill(-7,6,2.2,"hill2",11.4)]
        +[pc([(x-w,z),(x-w*.5,z+.5),(x+w*.6,z+.42),(x+w,z),(x+w*.3,z-.25),(x-w*.6,z-.25)],"cloud",15.0) for x,z,w in((-4,13,3.2),(6.5,14.2,2.8),(0,10.4,2.2))]
        +palm(5.6,8.2,9.2,.9)+palm(-4.4,9.0,7.6,-1.0)+palm(9.2,5.6,7.2,.4)+[rb((x,6.8,1.1),(.4,.4,2.2),"ptrunk",.06) for x in(-6.5,-3.6,-.7,2.2)]+[beam((-7.2,6.7,z),(2.9,6.7,z+.12),.2,.34,"ptrunk",.04) for z in(.8,1.7)]
        +[patch(x,y,3.2,1.6,"sand2",60+i,.35) for i,(x,y) in enumerate(((3.5,5.4),(-4,3.6),(1,9.5)))])
    rn=random.Random(12)
    def trunk(x,y,w,m,h=24): return pc([(x-w,-.2),(x-w*.82,h*.5),(x-w*.7,h),(x+w*.7,h),(x+w*.8,h*.5),(x+w,-.2)],m,y)
    def firt(x,y,h,m): return [pc([(x-h*.26*(1-j*.26),h*(.12+j*.25)),(x+h*.26*(1-j*.26),h*(.12+j*.25)),(x,h*(.52+j*.24))],m,y-.12*j,.1) for j in range(3)]
    near=[birchlog((x,y,-.2),(x+q,y,21),w,w*.75,40+i) for i,(x,y,w,q) in enumerate(((-5.4,6.4,.62,.4),(3.4,8.6,.55,-.5),(8.2,5.0,.6,.3)))]
    room("Snow","snow",[hill(-5,9,4.0,"fog1",14.2),hill(6,9,3.2,"fog1",14.0)]+[trunk(x,13.4,.42,"fog1") for x in(-8,-5.6,-3,-.4,2.2,4.6,7.4)]+[t for x,h in((-6.6,9),(1.0,8),(6.2,10)) for t in firt(x,12.6,h,"fog2")]+[trunk(x,11.4,.5,"fog3") for x in(-7.2,-2.0,1.4,5.6)]+sum(near,[])
        +[tube("t",[(x,y,z,.2),(x+d*1.4,y,z+1.6,.13),(x+d*2.0,y,z+3.4,.03)],["bark"],5) for x,y,z,d in((-5.2,6.4,9,1),(-5.2,6.4,12,-1),(3.2,8.6,8,-1),(3.1,8.6,11.5,1),(8.3,5.0,9.5,-1))]
        +[patch(x,y,3.6,2.0,"snow",70+i,.8) for i,(x,y) in enumerate(((-6,6),(4,8.2),(8,4.8),(-1,11)))]+[patch(.4,4.8,1.6,4.4,"snow2",80,.06)])
M["sand"]=mat("sand",(232,190,112))
for k,c in dict(sand2=(246,210,136),roof=(255,232,170),halo=(255,232,150),sun=(255,250,214),cloud=(255,226,170),hill1=(226,142,84),hill2=(196,120,62),ptrunk=(134,82,48),pleaf=(104,136,58),pleaf2=(134,160,68),fog1=(188,220,246),fog2=(150,196,232),fog3=(166,206,238)).items(): M[k]=mat(k,c)
if WHICH=="gates": plains(); golden(); snowy(); word("WordPlains","THE PLAINS",3.05,("wgold","wgold3","wgold2"),("ink",),.8,3); word("WordSnow","SNOW FOREST",3.3,("wice","white","wice2"),("ink2",),.7,5); word("WordSoon","SOON",5.0,("wgold","wgold3","wgold2"),("red2",),.4,8)
elif WHICH=="hall": column(); walls(); floor(); roof()
else: props()
for o in [o for o in bpy.data.objects if o.type=="MESH"]:
    if o.name.startswith(("Sky","Roof_Planks","Roof_Glow","Pad_Glow")): continue
    m=o.modifiers.new("w","WEIGHTED_NORMAL"); m.weight=60
# shadows piece by piece: pieces stand in each other at 0, so each one only shades itself
s_=src[src.index("def shadows():"):src.index("def colour(one):")].replace('ob=[o for o in bpy.data.objects if o.type=="MESH" and o.name!="Eyes"]','ob=PIECE').replace("N=72","N=30"); exec(s_)
SH={}; P_={}
for o in bpy.data.objects:
    if o.type=="MESH" and not o.name.startswith(("Sky","Roof")) and not o.name.endswith("Glow"): P_.setdefault(o.name.split("_")[0],[]).append(o)
PIECE=[o for v in P_.values() for o in v]
for n,PIECE in P_.items(): SH.update(shadows())
if WHICH=="hall": PIECE=[bpy.data.objects["Roof_Beams"]]; SH.update(shadows())
shadows=lambda:SH
_f=finer; finer=lambda n,L:None
for o in bpy.data.objects: # what has no shadow of its own
    if o.type=="MESH" and not any(k[0]==o.name for k in SH): SH.update({(o.name,l.index):0 for l in o.data.loops})
SKY={o.name:[o.data.materials[p.material_index].name for p in o.data.polygons] for o in bpy.data.objects if o.name.startswith("Sky_")}; COL={k:[pow(c,1/2.2) for c in m.diffuse_color[:3]] for k,m in M.items()}
os.environ["AO"]=os.environ.get("AO","1.25"); colour(onemat())
G=dict(Plains=((255,226,140),(255,176,92),(240,120,84)),Snow=((236,248,255),(176,220,255),(112,170,240)),Hard=((255,236,160),(255,200,90),(190,110,40)))
for o in bpy.data.objects:
    if o.name.startswith("Sky_"):
        g=G[o.name[4:]]; a=o.data.color_attributes["Col"]
        for p,m in zip(o.data.polygons,SKY[o.name]):
            for li in p.loop_indices:
                z=o.data.vertices[o.data.loops[li].vertex_index].co.z; t=max(0,min(1.99,z/18*2)); i=int(t)
                a.data[li].color=([(g[i][k]+(g[i+1][k]-g[i][k])*(t-i))/255 for k in range(3)] if m=="white" else [min(1,c*(.93+.09*min(1,max(0,z/8)))) for c in COL[m]])+[1]
for n,x in(("KitRef",0),("KitRefX",100)):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
T={o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=="MESH"}; print("TRIS",sum(T.values()),T)
bpy.ops.export_scene.gltf(filepath=os.path.join(out,"lobby_%s.glb"%WHICH),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True)

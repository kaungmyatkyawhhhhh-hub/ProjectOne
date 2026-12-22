# The Hall of Legends (lobby). Built from sheet/lobby_sheet_parts.png, one block per panel. Uses the drawing tools of silbon.py and cast.py.
# blender -b -P lobby.py -- outdir gates|hall|props     Every piece: middle at 0, floor at z 0, front = -Y. Names: Piece_Part, *_Glow shines in the game
import os,sys
A=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); src=open(os.path.join(A,"silbon.py"),encoding="utf-8").read(); WHICH=sys.argv[-1]; sys.argv=sys.argv[:-1]
exec(src[:src.index("# LEGS:")]); a=src.index("def onemat():"); exec(src[a:src.index('if "GAME" in os.environ')])
c_=open(os.path.join(A,"cast.py"),encoding="utf-8").read(); exec(c_[c_.index("def rb("):c_.index("def face(")].replace("seg=3","seg=1"))
from mathutils import Matrix
for k,c in dict(timber=(158,104,66),timber2=(122,78,50),timber3=(186,130,84),plaster=(240,222,186),plaster2=(222,200,160),stone=(182,174,164),stone2=(160,152,146),stone3=(200,192,180),stone4=(120,114,114),gold=(255,200,66),gold2=(222,150,40),gold3=(255,230,140),red=(200,60,50),red2=(150,38,42),teal=(58,158,154),
 blue=(46,96,162),orange=(240,144,50),cream=(252,238,206),snow=(246,250,255),snow2=(214,230,248),bark=(242,240,232),mark=(60,54,58),ice=(168,220,250),iron=(62,58,70),brick=(150,146,156),brick2=(122,118,132),ink=(58,34,30),ink2=(28,44,84),white=(255,255,255),yellow=(255,206,60),glass=(255,214,120)).items():
    if k in M: M[k].name=k+"_old"
    M[k]=mat(k,c)
sin,cos,tau=math.sin,math.cos,math.tau
def flat(n,ps,m,z=0):
    bm=bmesh.new(); f=bm.faces.new([bm.verts.new((p[0],p[1],p[2] if len(p)>2 else z)) for p in ps]); f.normal_update()
    o=bpy.data.meshes.new(n); bm.to_mesh(o); bm.free(); o.materials.append(M[m]); q=bpy.data.objects.new(n,o); bpy.context.collection.objects.link(q); return q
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
def move(o,m): o.data.transform(m); return o
def turnz(o,deg): return move(o,Matrix.Rotation(math.radians(deg),4,"Z"))
def dup(o): q=o.copy(); q.data=o.data.copy(); bpy.context.collection.objects.link(q); return q
FONT=None
def word(piece,s,h,face,back,arch=0,seed=1):
    """huge crooked letters: a rounded face on a dark, wider copy"""
    global FONT
    import glob
    FONT=FONT or bpy.data.fonts.load(sorted(glob.glob(os.path.join(os.environ["LOCALAPPDATA"],"Roblox/Versions/*/content/fonts/Montserrat-Black.ttf")))[-1])
    rnd=random.Random(seed); parts={face:[],back:[]}; x=0; W=[]
    def one(ch,off,ext,bev,m):
        cu=bpy.data.curves.new("t","FONT"); cu.body=ch; cu.font=FONT; cu.size=h/.7; cu.extrude=ext; cu.bevel_depth=bev; cu.bevel_resolution=1; cu.resolution_u=3; cu.offset=off
        o=bpy.data.objects.new("t",cu); bpy.context.collection.objects.link(o); bpy.context.view_layer.update(); w=o.dimensions.x; me=bpy.data.meshes.new_from_object(o); bpy.data.objects.remove(o)
        q=bpy.data.objects.new("t",me); me.materials.clear(); me.materials.append(M[m]); bpy.context.collection.objects.link(q); return q,w
    gl=[]
    for ch in s:
        if ch==" ": x+=h*.42; continue
        f,w=one(ch,0,.32,.13,face); b,_=one(ch,.2,.2,.02,back); lo=min(v.co.x for v in f.data.vertices); gl.append((f,b,x-lo,w)); x+=w+h*.1
    for i,(f,b,at,w) in enumerate(gl):
        mid=at+w/2-x/2+min(v.co.x for v in f.data.vertices); u=mid/(x/2); r=math.radians(rnd.choice((-1,1))*rnd.uniform(2.5,7)-u*arch*5); dz=arch*(1-u*u)*h*.35+rnd.uniform(-.12,.12)*h*.6; sc=rnd.uniform(.95,1.1)
        cx=sum(v.co.x for v in f.data.vertices)/len(f.data.vertices)
        for o,y in((f,-.35),(b,.12)):
            move(o,Matrix.Translation((mid,y,dz+h/2))@Matrix.Rotation(-r,4,"Y")@Matrix.Rotation(math.pi/2,4,"X")@Matrix.Scale(sc,4)@Matrix.Translation((-cx,-h/2,0)))
    join(piece+"_Face",[g[0] for g in gl]); join(piece+"_Back",[g[1] for g in gl])
def zig(x0,x1,z,h,n,m,y,up=True):
    """a row of raised triangles on a wall"""
    r=[]; w=(x1-x0)/n
    for i in range(n): a=x0+i*w; r.append(slab([(a+.06*w,z if up else z+h),(a+.94*w,z if up else z+h),(a+w/2,z+h if up else z)],.12,m,"y",y-.12,.03))
    return r
def dia(x,z,w,h,m,y,th=.14): return slab([(x-w/2,z),(x,z-h/2),(x+w/2,z),(x,z+h/2)],th,m,"y",y-th,.03)
def rosette(x,z,r,ms,y): return [slab([(x+cos(k/16*tau)*r*q,z+sin(k/16*tau)*r*q) for k in range(16)],.1*(i+1),ms[i],"y",y-.1*(i+1),.02) for i,q in enumerate((1,.68,.34))]
# ---------------------------------------------------------------- PANEL 1 plains gate, 24 high
def plains():
    r=[]
    for s in(-1,1):
        r+=[beam((s*7.7,-1.7,0),(s*7.5,-1.7,17.4),1.9,1.9,"timber",.22),rb((s*7.7,-1.7,.5),(2.7,2.7,1.0),"stone2",.2)]
        for z in(11.6,12.0,12.4,12.8): r.append(ring((s*7.57,-1.7,z),1.3,.2,"rope",12))
        for k in(-1,1): r.append(beam((s*7.5-1.15*k,-2.95,16.2),(s*7.5+1.15*k,-2.95,18.9),.34,.24,"rope",.08))
        r+=[beam((s*5.55,-.4,0),(s*5.55,-.4,9),1.0,3.0,"timber2",.12)]                             # what carries the arch
        r+=[rb((s*(10.2+k*2.9),-1.9,1.9),(.7,.7,3.8),"timber2",.12) for k in(0,1)]+[tube("f",[(s*9.4,-2.35,z+.1,.24),(s*11.6,-2.4,z-.06,.29),(s*13.9,-2.3,z+.06,.23)],["timber3"],7) for z in(1.4,2.9)]
    r+=[beam((-10.8,-1.7,17.5),(10.8,-1.7,17.7),1.9,2.1,"timber2",.22)]
    for x in(-3.2,3.2): r+=[ring((x+q,-1.7,17.6),1.42,.17,"rope",10,"x") for q in(-.32,0,.32)]
    N=11                                                                                          # plank arch
    for k in range(N):
        t=math.pi*(k+.5)/N; w=2*5.6*math.tan(math.pi/N/2)*1.06; o=rb((0,0,5.75),(w,3.0,.75),"timber" if k%2 else "timber3",.1); r.append(move(o,Matrix.Translation((0,-.4,9))@Matrix.Rotation(math.pi/2-t,4,"Y")))
    for k in range(-1,2): r.append(rb((k*.95,-1.95,15.05),(.8,.4,1.3),"timber3",.1))
    rn=random.Random(4)                                                                          # straw roof: three thick rows on both slopes
    for row,(y0,z0,y1,z1) in enumerate(((-1.7-.9,21.6,-1.7-4.0,18.9),(-1.7-.35,22.7,-1.7-3.0,20.5),(-1.7+.1,23.7,-1.7-1.8,22.1))):
        for side in(1,-1):
            n=17 if side==1 else 9
            for k in range(n):
                x=-11.4+22.8*(k+.5)/n+rn.uniform(-.15,.15); f=lambda y:(-1.7+(y+1.7)*side); e=rn.uniform(-.35,.3)
                r.append(tube("s",[(x,f(y0),z0,.72*17/n),(x+rn.uniform(-.1,.1),f((y0+y1)/2),(z0+z1)/2+.16,.86*17/n),(x+rn.uniform(-.2,.2),f(y1),z1+e,.7*17/n)],[("straw","straw2","hay_")[ (k+row)%3]],7,.62,.3,.08))
    r.append(tube("p",[(-12.6,-1.7,24.0,.5),(0,-1.7,24.25,.56),(12.6,-1.7,23.9,.48)],["timber2"],9))
    for x in(-8,0,8): r+=[ring((x+q,-1.7,24.1),.72,.15,"rope",10,"x") for q in(-.2,.2)]
    r+=[tube("a",[(8.6,-2.4,13.4,.14),(9.6,-2.9,13.9,.13),(10.2,-3.0,13.5,.1),(10.2,-3.0,12.9,.08)],["iron"],6),rb((10.2,-3,12.75),(1.3,1.3,.28),"iron",.08,.7),rb((10.2,-3,10.75),(1.3,1.3,.28),"iron",.08)]+[rb((10.2+x*.52,-3+y*.52,11.75),(.16,.16,1.8),"iron",.03) for x in(-1,1) for y in(-1,1)]
    join("Plains_Gate",r); join("Plains_Glow",[rb((10.2,-3,11.7),(.86,.86,1.5),"glass",.15)])
# ---------------------------------------------------------------- PANEL 2 golden gate, 32 high
STEP=3.0
def golden():
    r=[]
    for i in range(5):
        w=17.6+1.5*(4-i); y0=-3.2-1.5*(4-i)
        r.append(rb((0,(y0+1.0)/2,.3+.6*i),(w,1.0-y0,.6),"stone" if i%2 else "stone3",.09))
        n=6
        for k in range(1,n): r.append(rb((-w/2+w*k/n,y0+.0,.3+.6*i),(.09,.12,.5),"stone4",.02))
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
        for p in(a,b): r+=[rb((p.x,p.y,p.z+1.7),(1.1,1.1,3.4),"gold2",.14),rb((p.x,p.y,p.z+3.55),(1.45,1.45,.4),"gold",.1),ball("k",(p.x,p.y,p.z+4.1),(.52,.52,.52),"gold3",12)]
        r+=[beam(a+V((0,0,3.0)),b+V((0,0,3.0)),.62,.42,"gold",.08),beam(a+V((0,0,.55)),b+V((0,0,.55)),.6,.36,"gold2",.08)]
        for k in range(1,6): p=a+d*k/6; r.append(tube("b",[(p.x,p.y,p.z+.6,.16),(p.x,p.y,p.z+1.2,.3),(p.x,p.y,p.z+1.7,.17),(p.x,p.y,p.z+2.3,.27),(p.x,p.y,p.z+2.9,.15)],["gold"],7))
    z=STEP; N=13
    for k in range(N):
        t=math.pi*(k+.5)/N; w=2*5.3*math.tan(math.pi/N/2)*1.05; o=rb((0,0,5.45),(w,2.7,1.0),"gold" if k%2 else "gold3",.1); r.append(move(o,Matrix.Translation((0,-.6,z+8.2))@Matrix.Rotation(math.pi/2-t,4,"Y")))
    r+=[rb((0,-2.2,z+13.6),(1.5,.9,1.9),"gold2",.14,1.25),ball("g",(0,-2.7,z+13.7),(.46,.25,.56),"red",12)]
    r+=[rb((0,-1.6,z+15.2),(18.4,3.2,1.3),"gold",.14),rb((0,-1.7,z+16.35),(19.6,3.8,1.0),"gold2",.16),rb((0,-1.7,z+17.1),(17.0,3.0,.6),"gold",.12)]
    r+=[dia(-8+k*1.6,z+15.2,1.05,.86,"red" if k%2 else "teal",-3.2) for k in range(11)]
    join("Hard_Gate",r)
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
        bm=bmesh.new(); n=(u*cos(t)+w*sin(t)); vs=[bm.verts.new(x) for x in p]; ws=[bm.verts.new(x+n*.07-(x-c).normalized()*.02) for x in p]; bm.faces.new(ws)
        for i in range(4): bm.faces.new((vs[i],vs[(i+1)%4],ws[(i+1)%4],ws[i]))
        r.append(obj("m",bm,["mark"],False))
    return r
def snowy():
    r=[]; sn=[]
    for s in(-1,1):
        r+=birchlog((s*7.4,-1.6,-.2),(s*7.2,-1.6,15.6),.98,.8,3+s)+birchlog((s*9.9,-2.2,-.2),(s*9.5,-2.0,13.2),.62,.45,6+s)
        r+=[tube("t",[(s*9.75,-2.1,8.6,.26),(s*11.0,-2.4,10.6,.18),(s*11.5,-2.5,12.4,.06)],["bark"],7),tube("t",[(s*9.6,-2.0,11.0,.2),(s*8.8,-2.5,12.6,.07)],["bark"],6)]
        r+=[rb((s*5.6,-.4,6.6),(.95,2.8,13.2),"timber2",.12),beam((s*5.4,-1.7,9.2),(s*2.2,-1.7,12.9),.8,.7,"timber3",.1)]+[dia(s*5.6,q,.6,1.3,m,-1.8) for q,m in((2.4,"red"),(4.6,"cream"),(6.8,"blue"),(9.0,"cream"))]
        r.append(beam((s*12.3,-2.0,15.4),(0,-2.0,24.0),1.5,1.7,"timber",.18))
        for k in range(1,7): r.append(slab([(s*12.3*(1-k/7)+q*.34,15.45+8.6*k/7+.1+w_*.42) for q,w_ in((-1,0),(0,-1),(1,0),(0,1))],.16,"red" if k%2 else "cream","y",-2.96,.03))
        r+=[beam((s*5.2,-1.9,16.2),(s*1.0,-1.9,21.6),.85,.9,"timber3",.12)]
        n=9                                                                                       # snow on the roof, thick, with a soft wavy edge
        sn.append(tube("s",[(s*(13.4-13.4*k/n),-2.0,16.0+9.4*k/n+.12*sin(k*2.1),(.95 if k in(0,) else 1.25)+.16*sin(k*1.7+s)) for k in range(n+1)],["snow"],10,1.55,0,.08))
        for k in range(7):
            t=(k+.6)/7.4; x=s*13.0*(1-t); L=.9+.8*abs(sin(k*2.7+s)); r.append(tube("i",[(x,-3.55,15.75+9*t,.2),(x,-3.6,15.75+9*t-L*.6,.12),(x,-3.6,15.75+9*t-L,.015)],["ice"],6))
        for c,q in(((s*8.6,-2.6,0),(3.1,2.2,1.1)),((s*11.6,-2.2,0),(2.4,1.8,1.5)),((s*6.6,-4.2,-.1),(1.9,1.4,.6))): sn.append(ball("m",c,q,"snow",14))
    r+=birchlog((-10.2,-1.7,14.2),(10.2,-1.7,14.5),.92,.88,11)
    r+=[rb((0,-.4,13.2),(12.4,2.8,1.1),"timber2",.12),beam((0,-1.95,15.4),(0,-1.95,23.0),1.1,1.1,"timber2",.14)]+rosette(0,18.6,1.5,("red","cream","blue"),-2.5)
    r+=[rb((0,-1.9,16.9),(15.6,.9,1.0),"timber3",.12)]+[dia(-6.6+k*1.65,16.9,.95,.7,("red","blue","cream")[k%3],-2.36) for k in range(9)]
    rn=random.Random(5)                                                                           # chimney of single stones
    for i in range(6):
        for k in range(4):
            t=k/4*tau+(i%2)*.78; r.append(rb((8.0+cos(t)*.72,-.9+sin(t)*.72,18.2+i*.98),(1.42,1.42,.9),("brick","brick2","stone")[(i+k)%3],.16,1,(0,0,math.degrees(t)+rn.uniform(-6,6))))
    sn+=[ball("c",(8.0,-.9,24.2),(1.75,1.75,.62),"snow",14),rb((0,-1.7,15.55),(5.0,1.5,.35),"snow",.16),rb((-6.2,-1.7,15.6),(5.2,1.5,.34),"snow",.16),rb((5.6,-1.7,15.6),(4.0,1.4,.32),"snow",.16)]
    join("Snow_Gate",r); join("Snow_Snow",sn)
# ---------------------------------------------------------------- PANEL 4 column and wall, 28 high
def column():
    r=[rb((0,0,.6),(5.0,5.0,1.2),"stone2",.2),rb((0,0,1.7),(4.2,4.2,1.1),"stone",.2),rb((0,0,2.55),(3.6,3.6,.7),"stone3",.18)]+[ball("b",(x*1.6,-2.52,.65),(.24,.18,.24),"timber2",8) for x in(-1,1)]
    r.append(tube("s",[(0,0,2.8,1.62),(0,0,3.2,1.5),(0,0,12,1.46),(0,0,21.6,1.42)],["timber"],20))
    def band(z,h,m,q=.09): return tube("b",[(0,0,z,1.5),(0,0,z,1.5+q),(0,0,z+h,1.5+q),(0,0,z+h,1.5)],[m],20)
    def tri(z,h,n,m,up):
        out=[]
        for k in range(n):
            a=k/n*tau; w=tau/n*.46; q=1.66; P=[(a-w,z if up else z+h),(a+w,z if up else z+h),(a,z+h if up else z)]
            bm=bmesh.new(); f=[bm.verts.new((cos(t)*q,sin(t)*q,y)) for t,y in P]; g=[bm.verts.new((cos(t)*1.5,sin(t)*1.5,y)) for t,y in P]; bm.faces.new(f); [bm.faces.new((f[i],f[(i+1)%3],g[(i+1)%3],g[i])) for i in range(3)]; bm.faces.new(g); out.append(obj("t",bm,[m],False))
        return out
    for z in(4.0,16.4): r+=[band(z,.42,"cream"),band(z+.42,1.7,"teal"),*tri(z+.5,1.5,9,"cream",True),band(z+2.12,.36,"orange",.13),band(z+2.48,1.7,"red"),*tri(z+2.56,1.5,9,"yellow",False),band(z+4.18,.42,"cream")]
    r+=[band(9.0,.3,"timber2"),band(15.2,.3,"timber2"),rb((0,0,22.1),(3.2,3.2,.8),"timber2",.16),rb((0,0,23.6),(3.0,3.0,2.3),"timber",.16,1.45),rb((0,0,25.2),(4.7,4.7,1.0),"timber3",.18)]
    r+=[slab([(x+q,22.75+w_) for q,w_ in((-.3,.2),(.3,.2),(.42,1.5),(-.42,1.5))],.2,"timber2","y",-1.98,.04) for x in(-1.0,0,1.0)]
    for s in(-1,1):                                                                              # curved braces up to the ring beam
        P=[(s*(1.4+5.2*(1-cos(t))),.4,20.4+6.6*sin(t)) for t in[k/5*math.pi/2 for k in range(6)]]
        r+=[beam(P[k],P[k+1] if k==4 else V(P[k]).lerp(V(P[k+1]),1.12),.95,1.0,"timber2",.1) for k in range(5)]
    join("Column",r)
def wallrow(x0,x1,skip=None):
    """planks below, painted strip above; skip = half width of a gate"""
    r=[]; n=15; w=25.6/n
    for k in range(n):
        x=-12.8+(k+.5)*w
        if skip and abs(x)<skip+w*.5: continue
        r.append(rb((x,-.25,3.7),(w*.96,.5,7.4),("timber","timber3","timber")[k%3],.09))
    for s in(-1,1) if skip else(0,):
        a,b=(skip,12.8) if skip else(0,25.6); c=s*(a+b)/2 if skip else 0; L=b-a if skip else b
        r+=[rb((c,-.45,7.8),(L,.95,.8),"timber2",.14),rb((c,-.5,.55),(L,1.0,1.1),"timber2",.14)]
    r+=[rb((0,-.35,22.0),(25.6,.8,.7),"timber2",.12),rb((0,-.35,26.0),(25.6,.8,.7),"timber2",.12),rb((0,.1,24.0),(25.6,.5,3.4),"teal",.02)]
    n=9; w=25.6/n
    for k in range(n): x=-12.8+(k+.5)*w; r+=[dia(x,24,w*.86,2.7,"cream",-.12,.12),dia(x,24,w*.5,1.55,"red",-.22,.12),dia(x,24,w*.2,.62,"yellow",-.32,.1)]
    r+=zig(-12.8,12.8,22.36,.62,18,"orange",-.14,True)+zig(-12.8,12.8,25.02,.62,18,"orange",-.14,False)
    r.append(rb((0,-.6,27.4),(26.6,2.4,2.2),"timber",.2)); return r
def walls():
    q=[(-12.8,7.5),(12.8,7.5),(12.8,22.2),(-12.8,22.2)]; r=wallrow(0,0)
    r.append(slab(q,.4,"plaster","y",0,0)); rn=random.Random(2)
    for k in range(4):                                                                           # worn places in the plaster
        x,z=rn.uniform(-10,10),rn.uniform(10,20); r.append(slab([(x+cos(i/7*tau)*rn.uniform(.8,1.9),z+sin(i/7*tau)*rn.uniform(.5,1.1)) for i in range(7)],.06,"plaster2","y",-.06,0))
    join("Wall",r)
    H=6.3; r=wallrow(0,0,H+.4); N=12; arch=[(H*cos(t),13.4+3.4*sin(t)) for t in[math.pi*k/N for k in range(N+1)]]
    for s in(-1,1): r.append(slab([(s*H,0),(s*12.8,0),(s*12.8,22.2),(s*H,22.2)],.4,"plaster","y",0,0))
    r.append(slab([(-H,22.2),*[(-x,z) for x,z in arch],(H,22.2)],.4,"plaster","y",0,0)); join("WallGate",r)
# ---------------------------------------------------------------- PANEL 5 floor and roof
def stonering(r0,r1,n,top,seed,ms,deep=.34,gap=.1,bev=.16):
    out=bmesh.new(); rn=random.Random(seed); cuts=[k/n*tau+rn.uniform(-.16,.16)*tau/n for k in range(n)]
    for k in range(n):
        a,b=cuts[k],cuts[(k+1)%n]+(tau if k==n-1 else 0); m=max(1,round((b-a)*r1/4)); dz=rn.uniform(-.03,.03); T=[a+(b-a)*i/m for i in range(m+1)]
        def loop(g,z): return [out.verts.new((cos(t+(g/r0 if i==0 else -g/r0 if i==m else 0))*(r0+g),sin(t+(g/r0 if i==0 else -g/r0 if i==m else 0))*(r0+g),z)) for i,t in enumerate(T)]+[out.verts.new((cos(t+(g/r1 if i==m else -g/r1 if i==0 else 0)*-1)*(r1-g),sin(t+(g/r1 if i==m else -g/r1 if i==0 else 0)*-1)*(r1-g),z)) for i,t in reversed(list(enumerate(T)))]
        lo,hi=loop(gap/2,top-deep),loop(gap/2,top-bev+dz); up=loop(gap/2+bev,top+dz); mi=rn.randrange(len(ms)); L=len(lo)
        for A_,B_ in((lo,hi),(hi,up)):
            for i in range(L): f=out.faces.new((A_[i],A_[(i+1)%L],B_[(i+1)%L],B_[i])); f.material_index=mi
        for i in range(m): f=out.faces.new((up[i],up[i+1],up[L-2-i],up[L-1-i])); f.material_index=mi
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
        for i in range(5):
            for k in range(n): bm.faces.new((R[i][k],R[i][(k+1)%n],R[i+1][(k+1)%n],R[i+1][k]))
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
    R0,Z0,R1,Z1=48.5,28.2,12.0,41.0; P=lambda q,a:V((cos(a)*(R0+(R1-R0)*q),sin(a)*(R0+(R1-R0)*q),Z0+(Z1-Z0)*q)); bm=bmesh.new(); N=48; K=7; rn=random.Random(1)
    for k in range(N):                                                                          # planks, seen from below
        a,b=k/N*tau,(k+1)/N*tau
        for i in range(K):
            f=bm.faces.new([bm.verts.new(p) for p in(P(i/K,a),P(i/K,b),P((i+1)/K,b),P((i+1)/K,a))]); f.normal_update(); f.material_index=(i+rn.randrange(2))%3
            if f.normal.z>0: f.normal_flip()
    me=bpy.data.meshes.new("RoofPlanks"); bm.to_mesh(me); bm.free(); [me.materials.append(M[m]) for m in("timber3","timber","timber3")]; o=bpy.data.objects.new("Roof_Planks",me); bpy.context.collection.objects.link(o)
    r=[]
    for k in range(12):
        a=(k+.5)/12*tau; r.append(beam(P(0,a)-V((0,0,.8)),P(1,a)-V((0,0,.8)),1.5,1.9,"timber2",.18)); b=k/12*tau; r.append(beam(P(.02,b)-V((0,0,.45)),P(1,b)-V((0,0,.45)),.8,1.0,"timber",.12))
        for q,w in((.36,1.2),(.7,1.0)): r.append(beam(P(q,a)-V((0,0,1.4)),P(q,a+tau/12)-V((0,0,1.4)),w,w,"timber",.12))
        r+=[beam(P(1,a)-V((0,0,.4)),P(1,a+tau/12)-V((0,0,.4)),1.6,2.6,"timber2",.2),beam((cos(b)*12,sin(b)*12,41.6),(cos(b)*2,sin(b)*2,42.6),.5,.6,"timber2",.08)]
    r.append(tube("h",[(0,0,42.0,1.9),(0,0,42.0,2.2),(0,0,43,2.2),(0,0,43,1.9)],["timber3"],12)); join("Roof_Beams",r)
    o=disk(12.6,42.9,"white",36); o.name="Roof_Glow"; [f.flip() for f in o.data.polygons if f.normal.z>0]
# ---------------------------------------------------------------- PANEL 6 small things
def props():
    join("Pad",[stonering(3.7,4.6,12,.42,31,("stone","stone3","stone2"),.6,.08,.12),disk(3.75,.22,"stone4",32)])
    def hoop(q,w,z):
        bm=bmesh.new(); n=40; R=[[bm.verts.new((cos(k/n*tau)*u,sin(k/n*tau)*u,z)) for k in range(n)] for u in(q-w,q+w)]
        for k in range(n): f=bm.faces.new((R[0][k],R[1][k],R[1][(k+1)%n],R[0][(k+1)%n])); f.normal_update(); (f.normal.z<0 and f.normal_flip())
        me=bpy.data.meshes.new("h"); bm.to_mesh(me); bm.free(); me.materials.append(M["white"]); o=bpy.data.objects.new("h",me); bpy.context.collection.objects.link(o); return o
    join("Pad_Glow",[hoop(3.2,.2,.27),hoop(2.3,.09,.27),hoop(1.5,.3,.27)])
    # carpet podium
    def rug(R,z):
        out=[]
        for q,m in((1,"red2"),(.94,"orange"),(.88,"red"),(.6,"cream"),(.56,"blue"),(.3,"orange"),(.25,"red2")): out.append(disk(R*q,z,m,40)); z+=.025
        z-=.06; n=14
        for k in range(n):
            a=k/n*tau; p=lambda t,q,h:(cos(t)*R*q,sin(t)*R*q,z+h); w=tau/n*.42
            out+=[flat("t",[p(a-w,.64,.05),p(a+w,.64,.05),p(a,.85,.05)][::1],"cream" if k%2 else "teal")]
        for k in range(8):
            a=k/8*tau; p=lambda t,q:(cos(t)*R*q,sin(t)*R*q,z+.09); out.append(flat("t",[p(a,.32),p(a+.2,.43),p(a,.54),p(a-.2,.43)],"cream" if k%2 else "yellow"))
        for o in out:
            for f in o.data.polygons:
                if f.normal.z<0: f.flip()
        return out
    r=[stonering(4.9,5.8,16,1.0,41,("timber","timber3","timber2"),1.05,.06,.14),disk(4.95,.95,"timber2",32)]+rug(4.8,1.0); join("Podium",r)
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
    # banner with a pole
    r=[tube("p",[(-2.5,-.55,12.2,.2),(2.5,-.55,12.2,.2)],["timber2"],8)]+[ball("k",(s*2.6,-.55,12.2),(.36,.36,.36),"gold",10) for s in(-1,1)]
    def cloth(ps,m,y): bm=bmesh.new(); f=bm.faces.new([bm.verts.new((u,y-.16*sin(v*.6),v)) for u,v in ps]); g=bmesh.ops.extrude_face_region(bm,geom=[f]); [setattr(v,"co",v.co-V((0,.09,0))) for v in g["geom"] if isinstance(v,bmesh.types.BMVert)]; return obj("c",bm,[m],False)
    r+=[cloth([(-2,12),(2,12),(2,9),(2,6),(2,3.2),(0,1.2),(-2,3.2),(-2,6),(-2,9)],"red",-.45),cloth([(-1.65,11.2),(1.65,11.2),(1.65,10.7),(-1.65,10.7)],"yellow",-.54),cloth([(-1.65,4.1),(1.65,4.1),(1.65,3.6),(-1.65,3.6)],"yellow",-.54)]
    for z in(9.1,7.3,5.5): r+=[cloth([(-1.2,z),(0,z+.85),(1.2,z),(0,z-.85)],"cream",-.54),cloth([(-.62,z),(0,z+.44),(.62,z),(0,z-.44)],"teal",-.62)]
    join("Banner",r)
    # what you see through the gates: a room that curves away
    for n,G_ in(("Plains",("sky1","sky2","sand")),("Snow",("sky3","sky4","snow")),("Hard",("sky5","sky6","red"))):
        bm=bmesh.new(); K=14; R_=13; H=(0,5,10,16,24); L=[[bm.verts.new((cos(math.pi*k/K)*R_,sin(math.pi*k/K)*17,z)) for k in range(K+1)] for z in H]
        for i in range(4):
            for k in range(K): f=bm.faces.new((L[i][k],L[i+1][k],L[i+1][k+1],L[i][k+1])); f.normal_update(); (f.normal.dot(V((0,8,0))-f.calc_center_median()*V((1,1,0)).x)<0 and f.normal_flip())
        me=bpy.data.meshes.new("Sky"); bm.to_mesh(me); bm.free(); me.materials.append(M["white"]); o=bpy.data.objects.new("Sky_"+n,me); bpy.context.collection.objects.link(o)
M["hay_"]=mat("hay_",(232,190,104)); M["sand"]=mat("sand",(214,170,96))
if WHICH=="gates": plains(); golden(); snowy(); word("WordSilbon","EL SILBÓN",3.5,"orange","ink",.9,3); word("WordYaga","BABA YAGA",3.5,"ice","ink2",.9,5); word("WordHard","HARD",4.2,"gold3","red2",.5,8)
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
finer(("WallGate","Wall"),4.5); PIECE=[o for v in P_.values() for o in v]
for n,PIECE in P_.items(): SH.update(shadows())
if WHICH=="hall": PIECE=[bpy.data.objects["Roof_Beams"]]; SH.update(shadows())
shadows=lambda:SH
_f=finer; finer=lambda n,L:None
for o in bpy.data.objects: # what has no shadow of its own
    if o.type=="MESH" and not any(k[0]==o.name for k in SH): SH.update({(o.name,l.index):0 for l in o.data.loops})
os.environ["AO"]=os.environ.get("AO","1.25"); colour(onemat())
G=dict(Plains=((255,226,140),(255,176,92),(240,120,84)),Snow=((236,248,255),(176,220,255),(112,170,240)),Hard=((255,236,160),(255,200,90),(190,110,40)))
for o in bpy.data.objects:
    if o.name.startswith("Sky_"):
        g=G[o.name[4:]]; a=o.data.color_attributes["Col"]
        for l in o.data.loops: t=o.data.vertices[l.vertex_index].co.z/24*2; i=min(1,int(t)); a.data[l.index].color=[(g[i][k]+(g[i+1][k]-g[i][k])*(t-i))/255 for k in range(3)]+[1]
for n,x in(("KitRef",0),("KitRefX",100)):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
T={o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=="MESH"}; print("TRIS",sum(T.values()),T)
bpy.ops.export_scene.gltf(filepath=os.path.join(out,"lobby_%s.glb"%WHICH),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True)

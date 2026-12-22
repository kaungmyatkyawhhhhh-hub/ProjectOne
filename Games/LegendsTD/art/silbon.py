# El Silbon, our own design. Blender -b -P silbon.py -- <outdir>. 1 unit = 1 stud, front = -Y, feet at z 0. Moving parts are separate objects.
import bpy, bmesh, math, random, sys, os
from mathutils import Vector as V, noise
out=sys.argv[-1]; random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n,c,emit=0):
    m=bpy.data.materials.new(n); m.use_nodes=True
    b=next(x for x in m.node_tree.nodes if x.type=="BSDF_PRINCIPLED")
    c=[pow(v/255,2.2) for v in c]+[1]; b.inputs["Base Color"].default_value=c; b.inputs["Roughness"].default_value=.85
    if emit: b.inputs["Emission Color"].default_value=c; b.inputs["Emission Strength"].default_value=emit
    m.diffuse_color=c; return m
M={k:mat(k,*v) for k,v in dict(straw=((206,164,92),),straw2=((158,112,58),),band=((168,38,44),),skin=((186,192,170),),skin2=((128,140,122),),dark=((26,18,24),),eye=((255,150,20),4),
 shirt=((236,222,190),),shirt2=((196,172,132),),pants=((62,66,96),),patch=((120,70,60),),patch2=((74,112,104),),sack=((156,110,66),),sack2=((112,74,44),),rope=((226,194,130),),lip=((112,104,92),),brass=((206,160,70),),stitch=((70,46,36),),nail=((92,84,70),),shirt3=((150,124,92),)).items()}
# LOOK=gala: the hard El Silbon in his feast clothes, the white suit of the plains (liqui liqui), with a gold hat. Same shapes, other colours
if os.environ.get("LOOK")=="gala":
    for k,c in dict(straw=(255,198,44),straw2=(214,140,20),band=(150,24,44),shirt=(250,246,236),shirt2=(238,190,60),shirt3=(226,216,200),pants=(238,232,220),patch=(238,190,60),patch2=(238,190,60),
     sack=(142,28,46),sack2=(240,186,52),rope=(248,204,84),stitch=(214,150,40),brass=(255,236,150),eye=(90,235,255)).items(): M[k].diffuse_color=[pow(v/255,2.2) for v in c]+[1]
def obj(n,bm,ms,smooth=True):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new(n); bm.to_mesh(me); bm.free()
    for m in ms: me.materials.append(M[m])
    for p in me.polygons: p.use_smooth=smooth
    o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o); return o
def tube(n,pts,ms,sides=14,flat=1,rag=0,wob=0,pick=None,cap=True):
    """pts = [(x,y,z,r)]; flat squeezes depth; rag = torn last ring"""
    bm=bmesh.new(); rings=[]
    P=[V(p[:3]) for p in pts]
    for i,p in enumerate(pts):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized()
        a=d.cross(V((0,1,0))); a=(a if a.length>.1 else V((1,0,0))).normalized(); b=d.cross(a).normalized(); ring=[]
        for s in range(sides):
            t=s/sides*math.tau; r=p[3]*(1+wob*noise.noise(P[i]*.8+V((math.cos(t),math.sin(t),i*.3))*1.4))
            q=P[i]+a*math.cos(t)*r+b*math.sin(t)*r*flat
            if rag and i==len(pts)-1: q+=d*rag*(1 if s%2 else -.35)*random.uniform(.5,1.2)
            ring.append(bm.verts.new(q))
        rings.append(ring)
    for i in range(len(rings)-1):
        for s in range(sides):
            f=bm.faces.new((rings[i][s],rings[i][(s+1)%sides],rings[i+1][(s+1)%sides],rings[i+1][s]))
            if pick: f.material_index=pick(i,s)
    if cap: bm.faces.new(rings[0]); bm.faces.new(rings[-1])
    return obj(n,bm,ms)
def ball(n,c,r,m,seg=16,rot=None):
    bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=seg*2//3,radius=1)
    for v in bm.verts:
        q=V((v.co.x*r[0],v.co.y*r[1],v.co.z*r[2]))
        if rot: q.rotate(rot)
        v.co=q+V(c)
    return obj(n,bm,[m])
def lay(n,c,w,h,m,nrm,t=.05):
    """a stitched patch lying on a surface"""
    nrm=V(nrm).normalized(); a=nrm.cross(V((0,0,1))).normalized(); b=a.cross(nrm); bm=bmesh.new(); k=8; f=[];g=[]
    for i in range(k):
        t0=(i+.5)/k*math.tau; s=1/max(abs(math.cos(t0)),abs(math.sin(t0))); p=V(c)+a*math.cos(t0)*s*w*random.uniform(.86,1.05)+b*math.sin(t0)*s*h*random.uniform(.86,1.05)
        f.append(bm.verts.new(p+nrm*t)); g.append(bm.verts.new(p-nrm*.12))
    bm.faces.new(f)
    for i in range(k): bm.faces.new((f[i],f[(i+1)%k],g[(i+1)%k],g[i]))
    return obj(n,bm,[m],False)
from mathutils import Euler
def join(n,os_):
    bpy.ops.object.select_all(action="DESELECT")
    for o in os_: o.select_set(True)
    bpy.context.view_layer.objects.active=os_[0]
    if len(os_)>1: bpy.ops.object.join()
    os_[0].name=n; return os_[0]
# LEGS: far too long and thin, rolled trousers, bare feet
for s,n in((-1,"L"),(1,"R")):
    x=.62*s
    leg=tube("a",[(x*.8,0,6.6,.62),(x*.95,-.05,5.6,.52),(x*1.1,-.2,4.2,.4),(x*1.12,-.32,3.5,.43),(x*1.15,-.12,2.5,.36),(x*1.2,0,1.75,.46)],["pants"],12,1,.32,.12)
    shin=tube("b",[(x*1.15,-.05,2.3,.24),(x*1.2,.05,1.2,.2),(x*1.22,.1,.5,.17),(x*1.22,.02,.22,.24)],["skin"],10)
    foot=tube("c",[(x*1.22,.4,.2,.18),(x*1.22,0,.24,.27),(x*1.28,-.55,.17,.3),(x*1.34,-1.0,.12,.27)],["skin"],10,.62)
    toes=[ball("t",(x*1.32+k*.15,-1.12-.05*(1-abs(k)),.12),(.09,.17,.1),"skin",8) for k in(-1.4,-.5,.5,1.4)]
    pt=[lay("p",(x*1.12+.0,-.72,3.5),.3,.34,"patch",(0,-1,.05),.06)] if s<0 else [lay("p",(x*1.0,-.58,5.1),.26,.36,"patch2",(0,-1,-.1),.05)]
    join("Leg"+n,[leg,shin,foot]+toes+pt)
# TORSO: hunched, open ragged shirt, ribs, rope belt
body=tube("a",[(0,0,6.3,.92),(0,.05,7.2,.8),(0,.1,8.4,.96),(0,-.05,9.6,1.22),(0,-.3,10.4,1.12),(0,-.62,10.95,.5)],["shirt"],20,.68,0,.1)
hem=tube("b",[(0,.02,7.3,.86),(0,0,6.5,1.05),(0,0,5.7,1.2)],["shirt"],22,.75,.5,.12,cap=False)
but=[ball("b",(0,-.66-.16*math.sin((z-7)/3*math.pi),z),(.09,.06,.09),"sack2",8) for z in(7.6,8.3,9.0,9.65)]
belt=tube("d",[(math.cos(t/16*math.tau)*.98,math.sin(t/16*math.tau)*.7,6.75+.05*math.sin(t*2),.1) for t in range(17)],["rope"],8)
tail=[tube("e",[(.25,-.72,6.7,.09),(.34,-.86,6.1,.08),(.3,-.84,5.4,.1)],["rope"],8),ball("k",(.25,-.76,6.75),(.2,.16,.2),"rope",10)]
kerch=tube("f",[(math.cos(t/14*math.tau)*.62,-.5+math.sin(t/14*math.tau)*.5,10.75-.14*math.sin(t/14*math.tau+math.pi),.17) for t in range(15)],["band"],8)
kp=tube("g",[(0,-1.0,10.75,.34),(.05,-1.12,10.3,.26),(.08,-1.1,9.85,.05)],["band"],8,.35)
vest=[tube("v",[(s*.74,-.42,10.35,.42),(s*.8,-.5,9.5,.46),(s*.74,-.46,8.4,.4),(s*.68,-.4,7.3,.42),(s*.7,-.4,6.75,.46)],["shirt3"],10,.62,.22,.12) for s in(-1,1)]
sew=[tube("t",[(s*.42,-.86,z,.03),(s*.56,-.9,z+.1,.03)],["stitch"],4) for s in(-1,1) for z in(7.4,7.8,8.2,8.6,9.0,9.4,9.8)]
join("Torso",vest+sew+[body,hem,belt,kerch,kp,lay("p",(.5,-.56,8.15),.24,.28,"patch2",(.5,-1,0),.05)]+but+tail)
# HEAD: long hollow face, long nose, lips pushed out for the whistle
neck=tube("a",[(0,-.45,10.7,.32),(0,-.8,11.3,.28),(0,-1.0,11.8,.36)],["skin"],12)
skull=ball("b",(0,-1.05,12.55),(.72,.8,.85),"skin",20)
jaw=tube("c",[(0,-1.12,12.5,.66),(0,-1.24,12.15,.6),(0,-1.36,11.8,.4),(0,-1.48,11.45,.36),(0,-1.58,11.05,.33),(0,-1.66,10.82,.15)],["skin"],16,.9)
sock=[ball("s",(.31*s,-1.72,12.5),(.25,.16,.2),"dark",14,Euler((0,math.radians(14*s),0))) for s in(-1,1)]
eyes=[ball("e",(.31*s,-1.86,12.48),(.115,.08,.115),"eye",12) for s in(-1,1)]
brow=[tube("w",[(.6*s,-1.6,12.82,.07),(.34*s,-1.9,12.8,.12),(.1*s,-1.9,12.66,.09)],["skin2"],8) for s in(-1,1)]
nose=tube("n",[(0,-1.78,12.6,.1),(0,-2.05,12.3,.15),(0,-2.32,11.98,.2),(0,-2.2,11.86,.12)],["skin"],12)
lips=tube("l",[(0,-1.68,11.5,.2),(0,-1.92,11.5,.19),(0,-2.06,11.5,.13)],["lip"],14); hole=ball("o",(0,-2.06,11.5),(.1,.045,.1),"dark",10)
ears=[ball("q",(.74*s,-1.0,12.35),(.1,.2,.33),"skin",10,Euler((0,math.radians(18*s),0))) for s in(-1,1)]
hair=[tube("i",[(math.cos(a)*.62,-1.0+math.sin(a)*.66,12.7,.13),(math.cos(a)*.78,-.95+math.sin(a)*.8,12.0,.11),(math.cos(a+.1)*.74,-.9+math.sin(a)*.76,11.3-random.random()*.5,.03)],["dark"],7) for a in[-.12+i*.31 for i in range(11)]]
wr=[tube("w",[(math.cos(a)*.2,-1.8,11.5+math.sin(a)*.19,.014),(math.cos(a)*.27,-1.74,11.5+math.sin(a)*.28,.024),(math.cos(a)*.33,-1.6,11.5+math.sin(a)*.36,.006)],["skin2"],5) for a in[k/14*math.tau for k in range(14)]]
bag=[tube("g",[(.1*s,-1.9,12.3,.04),(.33*s,-1.88,12.2,.08),(.55*s,-1.62,12.32,.04)],["skin2"],6) for s in(-1,1)]
stub=[tube("s",[(x,-1.5-.06*(1-abs(x)),11.12+abs(x)*.5,.03),(x*1.1,-1.75,10.95+abs(x)*.4,.008)],["dark"],4) for x in[-.3+.06*k for k in range(11)]]
join("Head",wr+bag+stub+[neck,skull,jaw,nose,lips,hole]+sock+eyes+brow+ears+hair)
# HAT: huge frayed straw brim, dented crown, red band
def hat():
    bm=bmesh.new(); prof=[(0,1.45),(.45,1.42),(.8,1.2),(.93,.7),(1.0,.12),(1.12,0),(1.7,-.06),(2.4,-.02),(3.05,.16)]; N=40; R=[]
    for i,(r,z) in enumerate(prof):
        ring=[]
        for s in range(N):
            t=s/N*math.tau; k=(i-5)/3 if i>5 else 0; q=r*(1+(.05*random.uniform(-1,1.1) if i==8 else 0))
            dz=k*(-.42*math.sin(t)**2*(1 if math.sin(t)<0 else .5)+.34*math.cos(t)**2)+k*.09*noise.noise(V((math.cos(t)*2,math.sin(t)*2,1)))
            if i<3: dz-=.26*math.exp(-(math.cos(t)*r/.3)**2)
            ring.append(bm.verts.new((q*math.cos(t),q*math.sin(t),z+dz)))
        R.append(ring)
    for i in range(len(R)-1):
        for s in range(N):
            f=bm.faces.new((R[i][s],R[i][(s+1)%N],R[i+1][(s+1)%N],R[i+1][s])); f.material_index=2 if i==3 else (1 if i in(5,7) or (i<3 and s%8==0) else 0)
    bmesh.ops.remove_doubles(bm,verts=R[0],dist=.02)
    o=obj("Hat",bm,["straw","straw2","band"]); m=o.modifiers.new("t","SOLIDIFY"); m.thickness=.1; bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_apply(modifier="t")
    o.rotation_euler=(math.radians(10),math.radians(-5),0); o.location=(0,-.98,12.98); return o
hat()
# hat trim: rolled edge, stitched band, brass buckle, a feather
def trim():
    h=bpy.data.objects["Hat"]; vs=[v.co for v in h.data.vertices]; e=[]
    for k in range(40):
        t=k/40*math.tau; e.append(max((v for v in vs if abs(math.atan2(v.y,v.x)-(t if t<=math.pi else t-math.tau))<.1),key=lambda v:v.x*v.x+v.y*v.y))
    t=[tube("e",[(*q,.075) for q in e]+[(*e[0],.075)],["straw2"],6)]
    for k in range(3): t.append(tube("w",[(math.cos(a/36*math.tau)*(1.35+.45*k),math.sin(a/36*math.tau)*(1.35+.45*k),max((v.z for v in vs if (v.x-math.cos(a/36*math.tau)*(1.35+.45*k))**2+(v.y-math.sin(a/36*math.tau)*(1.35+.45*k))**2<.09),default=.1)+.0,.035) for a in range(37)],["straw2"],4))
    t+=[box_((0,-1.02,.42),(.5,.14,.5),"brass"),box_((0,-1.08,.42),(.26,.14,.26),"dark"),tube("f",[(.95,-.1,.3,.05),(1.12,.15,1.2,.16),(1.1,.5,2.0,.14),(1.0,.85,2.5,.02)],["dark"],6,.3)]
    m=h.matrix_basis.copy(); [setattr(o,"matrix_basis",m) for o in t]; join("Hat",[h]+t)
def box_(c,s,m):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts: v.co=V((v.co.x*s[0]+c[0],v.co.y*s[1]+c[1],v.co.z*s[2]+c[2]))
    bmesh.ops.bevel(bm,geom=list(bm.edges),offset=.03,segments=1,affect="EDGES"); return obj("b",bm,[m],False)
trim()
# ARMS: to below the knee, big hands. Right one holds the sack rope, left one hangs with spread fingers
def hand(c,d,fw):
    c=V(c); d=V(d).normalized(); a=d.cross(V((0,1,0))).normalized(); r=[ball("h",c,(.32,.2,.36),"skin",16)]
    for k in range(4):
        p=c+a*(k-1.5)*.16+d*.2; e=d+a*(k-1.5)*.17; L=1.12-.12*abs(k-1.5); q=[p,p+e*.42+V((0,-.1,0))*fw,p+e*.8+V((0,-.34,0))*fw,p+e*L+V((0,-.75,0))*fw]
        r.append(tube("f",[(*q[0],.09),(*q[0].lerp(q[1],.55),.066),(*q[1],.092),(*q[1].lerp(q[2],.5),.062),(*q[2],.08),(*q[3],.03)],["skin"],9))
        r.append(ball("k",q[0]+V((0,-.04,0)),(.1,.1,.1),"skin2",8)); n=(q[3]-q[2]).normalized(); r.append(tube("n",[(*(q[3]-n*.12),.055),(*(q[3]+n*.06),.05),(*(q[3]+n*.26),.006)],["nail"],6,.6))
    t=c-a*.24; r.append(tube("f",[(*t,.11),(*(t+d*.35-a*.2+V((0,-.2,0))),.09),(*(t+d*.65-a*.18+V((0,-.35,0))),.03)],["skin"],9)); return r
def arm(n,p):
    p=[V(q) for q in p]; o=[]
    sl=tube("a",[(*(p[0]+V((-.35 if p[0].x>0 else .35,.05,.12))),.3),(*(p[0]+V((0,0,.1))),.5),(*p[0].lerp(p[1],.5),.52),(*p[1],.45),(*p[1].lerp(p[2],.45),.4),(*p[2],.36),(*p[2].lerp(p[3],.6),.44),(*p[3],.42)],["shirt"],18,1,0,.13)
    ax=(p[3]-p[2]).normalized(); u=ax.cross(V((0,1,.2))).normalized(); w=ax.cross(u)
    for k,(rr,th) in enumerate(((.43,.1),(.47,.12),(.41,.08))): o.append(tube("c",[(*(p[3]+ax*(.1*k-.1)+(u*math.cos(t/16*math.tau)+w*math.sin(t/16*math.tau))*rr),th) for t in range(17)],["shirt2" if k==1 else "shirt"],7))
    o.append(tube("s",[(*(p[0]+V((0,-.1,.62))),.03),(*(p[0]+V(((.45 if p[0].x>0 else -.45),-.1,.3))),.035),(*(p[0]+V(((.5 if p[0].x>0 else -.5),-.1,-.3))),.03)],["stitch"],5))
    fo=tube("b",[(*p[2],.2),(*p[3],.2),(*p[3].lerp(p[4],.4),.22),(*p[4],.15),(*p[4].lerp(p[5],.8),.12),(*p[5],.17)],["skin"],14); bx=(p[5]-p[4]).normalized(); u=bx.cross(V((1,0,0))).normalized(); w=bx.cross(u); m=p[4].lerp(p[5],.72)
    for k in range(3): o.append(tube("w",[(*(m+bx*(.09*k)+(u*math.cos(t/12*math.tau)+w*math.sin(t/12*math.tau))*.17),.045) for t in range(13)],["rope"],6))
    return [sl,fo]+o
join("ArmL",arm("L",[(-1.0,-.25,10.25),(-1.45,-.25,9.7),(-1.75,-.2,8.2),(-1.85,-.35,7.3),(-1.95,-.75,6.0),(-2.0,-1.0,5.0)])+hand((-2.02,-1.06,4.72),(-.1,-.25,-1),.6))
join("ArmR",arm("R",[(1.0,-.25,10.25),(1.5,-.35,9.8),(2.0,-.75,8.6),(1.85,-1.15,8.6),(1.5,-1.35,9.6),(1.3,-1.25,10.35)])+hand((1.28,-1.2,10.6),(-.25,.5,1),-.4))
# SACK: heavy and lumpy over the right shoulder
s=tube("a",[(1.15,-.6,11.0,.16),(1.35,.1,11.25,.24),(1.6,.75,10.9,.55),(1.85,1.35,10.0,1.15),(1.9,1.65,8.8,1.6),(1.8,1.7,7.6,1.62),(1.7,1.6,6.7,1.2),(1.7,1.5,6.35,.4)],["sack"],20,.95,0,.3)
fr=tube("b",[(1.2,-.55,11.0,.17),(1.1,-.85,10.98,.3),(1.02,-1.1,11.02,.42)],["sack"],12,1,.2)
rp=tube("c",[(1.2+math.cos(t/10*math.tau)*.02,-.5+math.sin(t/10*math.tau)*.28,11.02+math.cos(t/10*math.tau)*.28,.08) for t in range(11)],["rope"],7)
bump=[ball("d",c,r,"sack",12) for c,r in(((2.95,1.2,8.6),(.55,.5,.6)),((2.6,2.6,7.6),(.6,.6,.5)),((.75,2.2,8.4),(.5,.6,.7)))]
pc=[lay("p",(3.28,1.0,7.6),.5,.55,"patch",(1,-.35,-.1),.12),lay("p",(1.9,3.2,8.9),.6,.5,"sack2",(0,1,.1),.12)]
st=[]
for z in[7.0+.42*k for k in range(9)]:
    q=[v.co for v in s.data.vertices if abs(v.co.z-z)<.75 and v.co.y>1.2 and abs(v.co.x-2.1)<.7]
    if q:
        c=max(q,key=lambda v:v.y); st.append(tube("x",[(c.x-.28,c.y+.02,z-.12,.05),(c.x,c.y+.1,z,.06),(c.x+.28,c.y+.02,z+.12,.05)],["rope"],5))
join("Sack",st+[s,fr,rp]+bump+pc)
# far too tall: stretch the legs, lift the rest and lean it forward over the player
from mathutils import Matrix
K=1.5; up=6.6*(K-1); lean=Matrix.Translation((0,0,6.6+up))@Matrix.Rotation(math.radians(7),4,"X")@Matrix.Translation((0,0,-6.6))
for o in list(bpy.data.objects):
    if o.name.startswith("Leg"):
        for v in o.data.vertices: v.co.z=v.co.z if v.co.z<.5 else .5+(v.co.z-.5)*(6.6*K-.5)/6.1
    else:
        m=lean@o.matrix_basis; o.matrix_basis=Matrix(); o.data.transform(m)
        if o.name in("Torso",): 
            for v in o.data.vertices: v.co.x*=.9
tris=sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=="MESH" for p in o.data.polygons)
print("TRIS",tris,{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects})
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,"silbon.blend"))
# GAME COPY: colours go into the corners (one material), the glowing eyes become their own part, markers give the import turn
def onemat():
    one=bpy.data.materials.new("One"); one.use_nodes=True
    b=next(x for x in one.node_tree.nodes if x.type=="BSDF_PRINCIPLED"); c=one.node_tree.nodes.new("ShaderNodeVertexColor"); c.layer_name="Col"; one.node_tree.links.new(c.outputs[0],b.inputs["Base Color"]); b.inputs["Roughness"].default_value=1
    return one
FINER=(("Torso","Sack"),.62)
def game():
    head=bpy.data.objects["Head"]; bpy.ops.object.select_all(action="DESELECT"); head.select_set(True); bpy.context.view_layer.objects.active=head
    ei=[i for i,m in enumerate(head.data.materials) if m.name=="eye"][0]
    for p in head.data.polygons: p.select=p.material_index==ei
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.separate(type="SELECTED"); bpy.ops.object.mode_set(mode="OBJECT")
    e=[o for o in bpy.context.selected_objects if o is not head][0]; e.name="Eyes"
    one=onemat()
    colour(one)
def finer(names,L):
    """more corners on long edges of big plain surfaces, same shape: a shadow can only be as sharp as the corners are close"""
    for n in names:
        o=bpy.data.objects.get(n)
        if not o: continue
        bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
        for _ in range(3):
            e=[e for e in bm.edges if e.calc_length()>L]
            if not e: break
            bmesh.ops.subdivide_edges(bm,edges=e,cuts=1,use_grid_fill=True)
        bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.to_mesh(o.data); bm.free(); print("FINER",n,sum(len(p.vertices)-2 for p in o.data.polygons))
def shadows():
    """BAKED SHADOWS (AO=1 or another strength): how closed in each corner is, 0 to 1. Short rays, so only folds and joins get dark, and no sun direction."""
    from mathutils.bvhtree import BVHTree
    rnd=random.Random(3); REACH=float(os.environ.get("REACH","1.5")); N=72; dirs=[]
    for i in range(N):
        z=math.sqrt(1-(i+.5)/N); r=math.sqrt(1-z*z); t=i*2.39996; dirs.append((r*math.cos(t),r*math.sin(t),z))
    ob=[o for o in bpy.data.objects if o.type=="MESH" and o.name!="Eyes"]; T={}; S={}
    for o in ob: o.data.calc_loop_triangles(); T[o.name]=BVHTree.FromPolygons([v.co for v in o.data.vertices],[t.vertices for t in o.data.loop_triangles])
    hat={"Hat","Head"} # these move together, so their shadow on each other is full; other parts move, so theirs is under half
    for o in ob:
        me=o.data; near=[(T[q.name],1 if q is o or {q.name,o.name}<=hat else .4) for q in ob]; memo={}; inside=set()
        for p in me.polygons:
            for li,vi in zip(p.loop_indices,p.vertices):
                n=me.corner_normals[li].vector.normalized(); key=(vi,round(n.x,1),round(n.y,1),round(n.z,1))
                if key not in memo:
                    a=n.orthogonal().normalized(); b=n.cross(a); c=me.vertices[vi].co.lerp(p.center,.04)+n*.03; hit=0; back=0
                    for d in dirs:
                        w=a*d[0]+b*d[1]+n*d[2]; best=0
                        for tree,k in near:
                            h=tree.ray_cast(c,w,REACH)
                            if h[0] is None: continue
                            if tree is near[ob.index(o)][0] and h[1].dot(w)>0: back+=1
                            best=max(best,k*(1-(h[3]/REACH))**.6)
                        hit+=best
                    memo[key]=hit/N
                    if back>N*.6: inside.add(key)
                S[(o.name,li)]=(memo[key],key in inside,vi)
        # corners buried in another piece: take the darkest open neighbour, so the dark does not run far along the skin
        nb={}
        for e in me.edges: nb.setdefault(e.vertices[0],[]).append(e.vertices[1]); nb.setdefault(e.vertices[1],[]).append(e.vertices[0])
        openv={}
        for (nm,li),(v,ins,vi) in S.items():
            if nm==o.name and not ins: openv.setdefault(vi,[]).append(v)
        for li in range(len(me.loops)):
            v,ins,vi=S[(o.name,li)]
            if ins:
                q=[max(openv[j]) for j in nb.get(vi,[]) if j in openv]; S[(o.name,li)]=(min(.75,(max(q) if q else .6)+.15),True,vi)
    return {k:v[0] for k,v in S.items()}
def colour(one):
    # Roblox reads corner colours as normal screen colours, so they are stored that way (not linear)
    AO=float(os.environ.get("AO","0"))
    if AO: finer(*FINER)
    sh=shadows() if AO else {}; stat=[]
    for o in [o for o in bpy.data.objects if o.type=="MESH"]:
        me=o.data; me.name=o.name; a=me.color_attributes.new("Col","FLOAT_COLOR","CORNER"); lo=min(v.co.z for v in me.vertices); hi=max(v.co.z for v in me.vertices)
        for p in me.polygons:
            col=me.materials[p.material_index].diffuse_color
            for li in p.loop_indices:
                q=me.vertices[me.loops[li].vertex_index]; k=.95 if o.name.startswith(('Ground','Patch')) else .78+.27*(q.co.z-lo)/max(hi-lo,.01)+.07*noise.noise(q.co*1.7)+(-.08 if q.normal.z<-.3 else .04)
                a.data[li].color=[1,1,1,1] if o.name=="Eyes" or o.name.endswith("Glow") else [min(1,max(0,pow(ch,1/2.2)*k)) for ch in col[:3]]+[1]
                if sh and o.name!="Eyes": # multiply = the part's own darker colour, not grey; the open 12% stays clean
                    d=min(.42,AO*.62*max(0,sh[(o.name,li)]-.12)/.6); c0=a.data[li].color[:3]; a.data[li].color=[min(1,ch**(1+.35*d)*(1-d)) for ch in c0]+[1]; stat.append((1-sum(a.data[li].color[:3])/max(1e-6,sum(c0)),p.area/len(p.vertices)))
        me.color_attributes.active_color=a; me.color_attributes.render_color_index=0
        me.materials.clear(); me.materials.append(one)
        for p in me.polygons: p.material_index=0
        c=sum((V(k) for k in o.bound_box),V())/8; print("PART",o.name,[round(x,3) for x in c],[round(x,3) for x in o.dimensions])
    if stat: W=sum(w for _,w in stat); print("SHADOW mean %.3f  over10%% %.2f  over25%% %.2f  max %.2f"%(sum(d*w for d,w in stat)/W,sum(w for d,w in stat if d>.1)/W,sum(w for d,w in stat if d>.25)/W,max(d for d,_ in stat)))
    for n,x in(("KitRef",0),("KitRefX",100)):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out,os.environ["GAME"]+".glb"),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True)
if "GAME" in os.environ: game(); sys.exit()
# RENDER: four views side by side at sunset
sc=bpy.context.scene
for e in("BLENDER_EEVEE_NEXT","BLENDER_EEVEE"):
    try: sc.render.engine=e; break
    except TypeError: pass
sc.view_settings.view_transform="Standard"
w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; bg=next(x for x in w.node_tree.nodes if x.type=="BACKGROUND"); bg.inputs[0].default_value=(.95,.5,.28,1); bg.inputs[1].default_value=.55
def light(rot,e,c):
    l=bpy.data.lights.new("s","SUN"); l.energy=e; l.color=c; l.angle=.1; o=bpy.data.objects.new("s",l); o.rotation_euler=[math.radians(r) for r in rot]; bpy.context.collection.objects.link(o)
light((52,0,-38),3.2,(1,.86,.66)); light((60,0,150),2.2,(1,.45,.3)); light((70,0,60),.6,(.5,.6,1))
bm=bmesh.new(); bmesh.ops.create_grid(bm,x_segments=1,y_segments=1,size=80); obj("Floor",bm,["straw2"])
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); bpy.context.collection.objects.link(cam); sc.camera=cam
sc.render.resolution_x,sc.render.resolution_y=460,760
def shot(n,eye,at,lens):
    cam.data.lens=lens; cam.location=eye; cam.rotation_euler=(V(at)-V(eye)).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=os.path.join(out,n); bpy.ops.render.render(write_still=True)
shot("1.png",(0,-37,7),(0,-.6,8.6),62); shot("2.png",(-22,-29,5),(0,-.6,8.6),62); shot("3.png",(29,17,9),(0,-.6,8.6),62); shot("4.png",(-4,-13,12),(0,-1.9,15.2),62)

# Snowy birch forest pieces for Baba Yaga's map: ground, road, trees, village things. Uses the tools of silbon.py, kit.py and cast.py.
# blender -b -P forest.py -- outdir -> pictures      GAME=forest ... -> forest.glb.   Blender (x,y,z) = Roblox (-X, Z up, Y)
import os,sys
D=os.path.dirname(os.path.abspath(__file__)); k_=open(os.path.join(D,"kit.py"),encoding="utf-8").read(); c_=open(os.path.join(D,"cast.py"),encoding="utf-8").read()
a_,b_=k_.index("P=[(-150,22)"),k_.index("line=[V((*P[0],0))]")
exec(k_[:a_]); exec(c_[c_.index("def rb("):c_.index("def face(")].replace("seg=3","seg=1")); from mathutils import Matrix
for k,c in dict(grass=(238,244,252),grass2=(216,229,247),grass3=(250,252,255),edge=(226,236,251),road=(176,146,124),road2=(148,118,100),road3=(120,92,80),bark=(240,238,230),mark=(58,52,56),gold=(248,186,52),gold2=(232,140,40),gold3=(255,212,96),fir=(38,96,92),fir2=(28,76,80),snow=(246,250,255),snow2=(208,226,248),trunk=(110,78,58),wood=(164,112,70),wood2=(118,78,52),end=(224,176,114),blue=(66,128,196),blue2=(46,92,156),white=(250,250,246),red=(212,50,52),red2=(160,34,44),berry=(226,44,50),glass=(255,196,104),iron=(56,56,70),stone=(150,160,182),stone2=(118,128,154),roof=(150,66,62),roof2=(120,50,54),sun=(255,204,80),mint=(74,170,160),hill=(214,228,248),hill2=(86,132,140)).items():
    if k in M: M[k].name=k+"_old" # or Blender names the new one glass.001 and splitby misses it
    M[k]=mat(k,c)
P=[(150,-40),(-60,-40),(-60,34),(50,34),(50,-4),(-20,-4)]
exec(k_[b_:k_.index("# SMALL THINGS")])
def cap(c,r,h=.35): return ball("s",c,(r,r,h),"snow",10)
def birch(name,seed):
    random.seed(seed); H=19; bend=random.uniform(-.8,.8); at=lambda z:V((bend*(z/H)**2,.3*math.sin(z*.3),z)); rad=lambda z:.62*(1-z/H*.72)
    r=[tube("t",[(*at(z),rad(z)*(1.5 if z==0 else 1)) for z in(0,.8,3,6,9,12,15,17.5,19)],["bark"],9,1,0,.06)]
    for k in range(13):
        z=1.2+k*1.15; a=random.uniform(0,6.28); p=at(z)+V((math.cos(a),math.sin(a),0))*rad(z)*.8; s=V((-math.sin(a),math.cos(a),0)); w=random.uniform(.25,.45); r.append(tube("m",[(*(p-s*w),.05),(*p,.16),(*(p+s*w),.05)],["mark"],5,.6))
    r.append(cap((0,0,.1),1.7,.5))
    for k in range(8):
        z=7.6+k*1.3; a=k*2.4+seed; L=4.2-k*.3; d=V((math.cos(a),math.sin(a),.6)); r.append(tube("b",[(*at(z),.22),(*(at(z)+d*L*.6),.13),(*(at(z)+d*L),.05)],["bark"],5))
    n=22 # a full round crown of leaf clumps, lighter on top
    for k in range(n):
        u=(k+.5)/n; z=9.3+u*11.2; a=k*2.4+seed; q=4.5*math.sin(math.pi*min(1,.2+u*.78))**.8*(1 if k%3 else .5); s=random.uniform(1.75,2.35)*(1-.25*u); c=at(min(z,19))+V((math.cos(a)*q,math.sin(a)*q,max(0,z-19)))
        bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=2,radius=s)
        for v in bm.verts: v.co=V((v.co.x,v.co.y,v.co.z*.8))*(1+.42*noise.noise(v.co*.9+V((k*3,0,0))))+c
        r.append(obj("l",bm,["gold3" if u>.72 or k%5==0 else ("gold2" if k%4==1 else "gold")],False))
        if k%4==2 or k>n-3: r.append(cap(c+V((0,0,s*.72)),s*.7,.4))
    join(name,r)
birch("BirchA",1); birch("BirchB",5)
def fir(name,H,W,seed):
    random.seed(seed); r=[tube("t",[(0,0,0,.6),(0,0,3,.45)],["trunk"],8),cap((0,0,.05),W*.55,.5)]; n=5
    for i in range(n):
        z=2.2+i*(H-3)/n; R_=W*(1-i/n*.8); h=(H-3)/n*1.75; bm=bmesh.new(); N=14; hi=set(random.sample(range(14),8)); lo=set(random.sample(sorted(hi),3)); top=bm.verts.new((0,0,z+h)); mid=[]; low=[]; inn=[]
        for s in range(N):
            t=s/N*math.tau+i*.5; k=1 if s%2 else .74; low.append(bm.verts.new((math.cos(t)*R_*k,math.sin(t)*R_*k,z-(.55 if s%2 else .05)))); mid.append(bm.verts.new((math.cos(t)*R_*.55*k,math.sin(t)*R_*.55*k,z+h*.42))); inn.append(bm.verts.new((math.cos(t)*R_*.3,math.sin(t)*R_*.3,z+.3)))
        for s in range(N):
            j=(s+1)%N; f=bm.faces.new((top,mid[s],mid[j])); f.material_index=2 if s in hi else 0; f=bm.faces.new((mid[s],low[s],low[j],mid[j])); f.material_index=2 if s in lo else (1 if s%2 else 0); bm.faces.new((low[s],inn[s],inn[j],low[j])).material_index=1
        r.append(obj("f",bm,["fir","fir2","snow"],False))
    r.append(cap((0,0,H+.1),.35,.5)); join(name,r)
fir("Fir",20,6,2); fir("FirSmall",11,4,4)
random.seed(8)
join("Bush",[ball("b",c,(r,r,r*.8),"fir" if i%2 else "fir2",9) for i,(c,r) in enumerate([((0,0,.9),1.4),((1.2,.3,.7),1.0),((-1.1,.3,.7),1.05),((.2,-.9,.6),.9)])]+[cap((0,0,1.9),1.15,.36),cap((1.2,.3,1.4),.8,.26),cap((-1.1,.3,1.42),.85,.26)]+[ball("r",(math.cos(k*1.3)*1.4,math.sin(k*1.3)*1.2,.9+.4*math.sin(k*2.1)),(.2,.2,.2),"berry",7) for k in range(9)])
join("Shroom",[tube("s",[(0,0,0,.34),(0,0,.7,.24),(0,0,1.1,.26)],["white"],9),disc(1.0,[(.25,0),(.95,-.12),(1.0,.05),(.8,.42),(.4,.66),(.05,.7)],["white","red","red","red","red"],14)]+[ball("d",(math.cos(a)*r,math.sin(a)*r,z),(.13,.13,.08),"white",6) for a,r,z in((0,.62,1.52),(1.4,.7,1.45),(2.7,.6,1.53),(4,.7,1.44),(5.2,.55,1.56),(2,.1,1.7))]+[cap((.3,.1,0),.7,.2)])
bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=2,radius=2)
for v in bm.verts: v.co=v.co*(1+.35*noise.noise(v.co*.6)); v.co.z=max(-.5,v.co.z*.75)
join("Rock",[obj("r",bm,["stone"],False),cap((0,0,1.35),1.35,.5)])
bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=18,v_segments=10,radius=1)
for v in bm.verts: v.co=V((v.co.x*3.6,v.co.y*2.2,max(-.15,v.co.z*1.1)*(1+.3*noise.noise(v.co*2)))); 
obj("Drift",bm,["snow"])
join("Lamp",[tube("p",[(0,0,-.3,.4),(0,0,4,.32),(0,0,8.6,.3)],["wood2"],8),tube("a",[(0,0,7.9,.2),(1.1,0,8.35,.2),(2.3,0,8.4,.17)],["wood2"],7),tube("a",[(0,0,6.7,.15),(1.0,0,8.1,.14)],["wood2"],6),tube("r",[(2,0,8.35,.05),(2,0,7.7,.05)],["iron"],5),rb((2,0,7.55),(1.15,1.15,.2),"iron",.05),tube("r",[(2,0,7.6,.6),(2,0,8.0,.12)],["iron"],4),rb((2,0,6.3),(1.15,1.15,.2),"iron",.05),rb((2,0,6.92),(.8,.8,1.1),"glass",.05),cap((0,0,8.7),.5,.3),cap((1.2,0,8.6),.55,.18),cap((0,0,.05),1.0,.35)]+[rb((2+x*.45,y*.45,6.92),(.11,.11,1.2),"iron",.02) for x in(-1,1) for y in(-1,1)])
r=[]
for i in range(8):
    x=-4.8+i*1.38; h=3.1+random.uniform(-.15,.2); bm=bmesh.new(); vs=[bm.verts.new(q) for q in((x-.5,0,.1),(x+.5,0,.1),(x+.5,0,h-.5),(x,0,h),(x-.5,0,h-.5))]; e=bmesh.ops.extrude_face_region(bm,geom=[bm.faces.new(vs)]); [setattr(q,"co",q.co+V((0,.25,0))) for q in e["geom"] if isinstance(q,bmesh.types.BMVert)]; r+=[obj("f",bm,["wood" if i%2 else "wood2"],False),ball("s",(x,.12,h-.1),(.5,.24,.2),"snow",7)]
join("Fence",r+[rb((0,.4,z),(11.2,.25,.35),"wood2",.05) for z in(1,2.2)]+[ball("s",(0,.1,0),(5.6,.8,.4),"snow",10)])
r=[]
for row,(n,z) in enumerate(((5,.55),(4,1.45),(3,2.35))):
    for i in range(n): x=(i-(n-1)/2)*1.04; r+=[tube("l",[(x,-1.7,z,.5),(x,1.7,z,.5)],["wood2"],9),tube("e",[(x,-1.72,z,.42),(x,-1.78,z,.4)],["end"],9),tube("e",[(x,1.72,z,.42),(x,1.78,z,.4)],["end"],9)]
join("Logs",r+[ball("s",(0,0,2.8),(1.7,1.8,.4),"snow",10)])
join("Stump",[tube("s",[(0,0,0,1.5),(0,0,.5,1.15),(0,0,1.7,1.05)],["wood2"],11,1,0,.12),tube("t",[(0,0,1.7,.95),(0,0,1.76,.93)],["end"],11),cap((.1,.1,0),1.8,.35),tube("h",[(.1,-.1,1.9,.11),(1.4,-.3,3.2,.1)],["wood"],6),rb((.1,-.08,1.95),(.9,.24,.7),"iron",.06,.7,(0,-40,0))])
join("Sled",[tube("r",[(-2.6,y,.3,.14),(1.6,y,.25,.14),(2.5,y,.6,.14),(2.7,y,1.3,.13),(2.3,y,1.7,.1)],["red"],7) for y in(-.95,.95)]+[rb((-.5,y,1.05),(4.0,.42,.18),"wood",.05) for y in(-.72,-.24,.24,.72)]+[rb((x,0,.75),(.3,2.1,.4),"wood2",.05) for x in(-1.8,.8)]+[ball("s",(-.9,0,1.75),(1.0,.8,.75),"blue",10),ball("s",(.3,.1,1.55),(.75,.7,.55),"sun",9),ring((-.9,0,2.35),.22,.09,"red",10)])
join("Well",[rb((x,y,.95),(3.6 if y else .5,.5 if y else 3.6,.55),"wood" if j%2 else "wood2",.08) for x,y in((0,-1.6),(0,1.6),(-1.6,0),(1.6,0)) for j in(0,)]+[tube("l",[(a[0],a[1],z,.3),(b[0],b[1],z,.3)],["wood" if int(z*2)%2 else "wood2"],7) for z in(.3,.8,1.3,1.8) for a,b in(((-1.9,-1.5),(1.9,-1.5)),((-1.9,1.5),(1.9,1.5)),((-1.5,-1.9),(-1.5,1.9)),((1.5,-1.9),(1.5,1.9)))]+[rb((s*1.7,0,3.5),(.35,.35,4.4),"wood2",.06) for s in(-1,1)]+[rb((0,s*1.0,5.9),(4.6,2.4,.25),"roof",.06,1,(s*-32,0,0)) for s in(-1,1)]+[rb((0,s*.85,6.15),(4.4,1.9,.35),"snow",.15,1,(s*-32,0,0)) for s in(-1,1)]+[tube("a",[(-1.6,0,3.8,.2),(1.6,0,3.8,.2)],["wood"],8),tube("r",[(0,0,3.8,.05),(0,0,2.4,.05)],["end"],5),tube("b",[(0,0,1.9,.42),(0,0,2.5,.55)],["blue"],10)])
def cottage():
    """the house you defend, front to -Y"""
    r=[]
    for i in range(8):
        z=1.0+i*.95
        for s in(-1,1): r+=[tube("l",[(-8.6,s*5.6,z,.52),(8.6,s*5.6,z,.52)],["blue" if i%2 else "blue2"],8),tube("l",[(s*7.9,-6.3,z+.45,.52),(s*7.9,6.3,z+.45,.52)],["blue2" if i%2 else "blue"],8)]
        r+=[tube("e",[(sx*8.6,s*5.6,z,.42),(sx*8.68,s*5.6,z,.4)],["end"],8) for s in(-1,1) for sx in(-1,1)]
    r+=[rb((0,-6.15,3.5),(3.4,.4,6.2),"white",.08),rb((0,-6.35,3.4),(2.6,.3,5.6),"red",.06),rb((0,-6.52,3.4),(.2,.1,5.2),"sun",.03),ball("k",(.8,-6.6,3.3),(.18,.14,.18),"sun",8),rb((0,-7.6,.4),(5.4,3.0,.5),"wood",.08),rb((0,-9.0,.15),(4.2,1.2,.4),"wood2",.08)]
    for x in(-5,5):
        r+=[rb((x,-6.2,4.7),(3.4,.4,3.4),"white",.08),rb((x,-6.42,4.7),(2.3,.2,2.4),"glass",.03),rb((x,-6.55,4.7),(.2,.12,2.4),"white",.03),rb((x,-6.55,4.9),(2.3,.12,.2),"white",.03),rb((x,-6.5,6.7),(3.9,.5,.5),"red",.08),rb((x,-6.7,2.9),(3.6,.8,.35),"snow",.12)]+[tri_(((x-1.7,-6.45,6.9),(x+1.7,-6.45,6.9),(x,-6.45,8.0)),"white")]
        r+=[rb((x+s*2.1,-6.3,4.7),(.85,.25,2.9),"mint",.05) for s in(-1,1)]
    for s in(-1,1): r+=[rb((s*8.35,0,4.9),(.3,3.0,3.0),"white",.06),rb((s*8.5,0,4.9),(.2,2.1,2.2),"glass",.03),rb((s*8.62,0,4.9),(.12,.2,2.2),"white",.03)]
    for y,sg in((-5.7,-1),(5.4,1)):
        for i in range(12):
            a=-8.4+i*1.4; b=a+1.36; top=lambda x:8.6+(1-abs(x)/9.2)*6.6; r.append(tri_([(a,y,8.4),(b,y,8.4),(b,y,top(b)),(a,y,top(a))],"end" if i%2 else "wood"))
    r+=[ball("w",(0,-5.8,11.2),(1.2,.15,1.2),"glass",16),ring((0,-5.85,11.2),1.35,.22,"white",18,"y"),rb((0,-5.95,11.2),(2.4,.1,.16),"white",.03),rb((0,-5.95,11.2),(.16,.1,2.4),"white",.03)]
    sl=V((9.6,0,-7.2)).normalized()
    for s in(-1,1):
        n=V((-sl.z*s,0,sl.x)); d=V((sl.x*s,0,sl.z)); R_=Matrix((d,V((0,1,0)),n)).transposed()
        for i in range(12): y=-7.4+i*1.34; o=rb((0,0,0),(12.6,1.3,.35),"roof" if i%2 else "roof2",.06); o.data.transform(Matrix.Translation(V((0,y,15.6))+d*6.2)@R_.to_4x4()); r.append(o)
        bm=bmesh.new(); G_=[[bm.verts.new(V((0,-7.9+i/15*15.6,15.6))+d*(u/8*(10.3+.9*math.sin(i*1.3+s)))+n*(.25+.85*math.sqrt(max(0,min(1,(8-u)/2.2)*min(1,(min(i,15-i)+.2)/1.5))))) for i in range(16)] for u in range(9)]
        for u in range(8):
            for i in range(15): bm.faces.new((G_[u][i],G_[u][i+1],G_[u+1][i+1],G_[u+1][i]))
        r.append(obj("s",bm,["snow"])); a=V((0,-8.1,15.7)); b=a+d*12.7; r.append(tube("c",[(*a,.38),(*b,.38)],["white"],4,.5))
        r+=[ball("d",a.lerp(b,i/13)+V((0,-.1,-.55)),(.36,.14,.4),"red" if i%2 else "white",8) for i in range(1,13)]
    r+=[rb((4,2,14.6),(2.2,2.2,5),"stone",.1),rb((4,2,17.1),(2.7,2.7,.5),"stone2",.1),cap((4,2,17.4),1.5,.5)]+[cap((x,y,0),s,.7) for x,y,s in((-8,-6,3),(8,-6,3),(-8,6,3.4),(8,6,3.4),(0,6.4,4))]
    join("House",r)
def tri_(pts,m,th=.35):
    bm=bmesh.new(); f=bm.faces.new([bm.verts.new(q) for q in pts]); x=bmesh.ops.extrude_face_region(bm,geom=[f])
    for q in x["geom"]:
        if isinstance(q,bmesh.types.BMVert): q.co.y+=th
    return obj("t",bm,[m],False)
cottage()
join("Gate",[tube("p",[(s*8,0,-.5,.75),(s*8,0,6,.66),(s*8,0,12.6,.62)],["wood2"],9,1,0,.08) for s in(-1,1)]+[ring((s*8,0,z),.8,.2,"red",12) for s in(-1,1) for z in(3,9)]+[rb((0,s*1.0,13.9),(20,2.4,.35),"roof",.08,1,(s*-34,0,0)) for s in(-1,1)]+[rb((0,s*.9,14.25),(19.4,2.0,.5),"snow",.2,1,(s*-34,0,0)) for s in(-1,1)]+[rb((0,0,12.4),(17,.7,.9),"wood",.1),rb((0,-.1,10.9),(8.4,.4,2.2),"wood",.1)]+[ball("d",(-7+i*1.27,-.42,12.4),(.3,.1,.3),"sun" if i%2 else "red",8) for i in range(12)]+[ring((0,-.36,10.9),.75,.14,"sun",14,"y")]+[tube("r",[(math.cos(t)*.95,-.36,10.9+math.sin(t)*.95,.11),(math.cos(t)*1.5,-.36,10.9+math.sin(t)*1.5,.04)],["sun"],5) for t in[k/10*math.tau for k in range(10)]]+[cap((s*8,0,0),2,.6) for s in(-1,1)])
random.seed(21); bm=bmesh.new(); N=30; prev=None
for i,(q,z) in enumerate([(1.3,-.05),(1.05,.22),(.8,.5),(.5,.74),(.2,.9),(0,.95)]):
    ring_=[bm.verts.new((math.cos(s/N*math.tau)*q*80,math.sin(s/N*math.tau)*q*46,z*44*(1+.25*noise.noise(V((math.cos(s/N*math.tau)*q*2,math.sin(s/N*math.tau)*q*2,4)))))) for s in range(N)]
    if prev:
        for s in range(N): bm.faces.new((prev[s],prev[(s+1)%N],ring_[(s+1)%N],ring_[s]))
    prev=ring_
bmesh.ops.remove_doubles(bm,verts=prev,dist=.5); r=[obj("h",bm,["hill"])]
for k in range(34):
    a=random.uniform(0,6.28); q=random.uniform(.25,1.0); z=44*(.95-.72*q**1.2); h=random.uniform(9,16); bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=6,radius1=h*.32,radius2=0,depth=h); [setattr(v,"co",v.co+V((math.cos(a)*q*78,math.sin(a)*q*44,z+h*.35))) for v in bm.verts]; r.append(obj("t",bm,["hill2"],False))
join("Mesa",r)
exec(k_[k_.index("def splitby("):k_.index('splitby("House"')]); splitby("House",{"Glow":("glass",)}); splitby("Lamp",{"Glow":("glass",)})
for n in("BirchA","BirchB"): splitby(n,{"Leaf":("gold","gold2","gold3")})
print("TRIS",{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects})
if "GAME" in os.environ:
    onem=onemat(); colour(onem)
    for n,x in(("KitRef",0),("KitRefX",100)):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out,"forest.glb"),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True); sys.exit()
exec(c_[c_.index("sc=bpy.context.scene"):c_.index('if "SILBON" in os.environ: pic(')])
for n,at,s in(("BirchA",(0,0,11),26),("BirchB",(0,0,11),26),("Fir",(0,0,10),24),("FirSmall",(0,0,6),14),("Bush",(0,0,1.2),5),("Shroom",(0,0,.9),3.2),("Lamp",(1,0,4.3),12),("Fence",(0,0,1.6),13),("Logs",(0,0,1.5),7),("Stump",(0,0,1.5),6),("Sled",(0,0,1.2),7.5),("Well",(0,0,3.2),10),("House",(0,-1,8.5),28),("Gate",(0,0,7),24),("Mesa",(0,0,15),220),("Rock",(0,0,.7),6)):
    if ob:=bpy.data.objects.get(n): pic(n,(n,),at,s)

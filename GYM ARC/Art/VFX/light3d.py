"""Aura light rendered in Blender (Cycles, emission only, Blender's own glare), keyed from black.  blender -b --factory-startup -P light3d.py -- forged corona_a
Sheets = thin folded veils: a veil glows more where you look along it, so the folds draw their own bright lines (real geometry, not a painted gradient)."""
import bpy,math,sys,os,random,numpy as np
from mathutils import Vector as V,noise
W,N=sys.argv[sys.argv.index("--")+1:][:2]; D=os.path.join(os.path.dirname(os.path.abspath(__file__)),W); E=W=="elemental"; F=W=="forged" or N=="fall_fire"; NN=N; N="fall" if N.startswith("fall") else N; R=math.radians
bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; s.render.engine="CYCLES"; s.cycles.samples=24; s.cycles.use_denoising=False; s.cycles.transparent_max_bounces=64; s.cycles.max_bounces=0
try:
    p=bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type="OPTIX"; p.get_devices(); [setattr(d,"use",True) for d in p.devices]; s.cycles.device="GPU"
except Exception as e: print("cpu",e)
s.view_settings.view_transform="Standard"; w=bpy.data.worlds.new("w"); s.world=w; w.use_nodes=True; next(n for n in w.node_tree.nodes if n.type=="BACKGROUND").inputs[1].default_value=0
FIRE=[(0,(110,20,6)),(.35,(224,74,16)),(.7,(255,150,54)),(1,(255,232,180))]; ICE=[(0,(10,50,150)),(.35,(40,132,228)),(.7,(132,208,255)),(1,(228,248,255))]
STOPS=FIRE if F else ICE if E else [(0,(64,26,160)),(.35,(132,62,236)),(.7,(192,138,255)),(1,(232,232,255))]
lin=lambda v:(v/255)**2.2
def heat(k,x=None):   # x: Elemental only, left = fire, right = ice, a soft seam between
    k=max(0,min(1,k)); f=lambda S:[np.interp(k,[a for a,_ in S],[lin(b[c]) for _,b in S]) for c in range(3)]
    if not E or x is None: return f(STOPS)
    w=max(0,min(1,.5+x/.5)); a,b=f(FIRE),f(ICE); return [p*(1-w)+q*w for p,q in zip(a,b)]
def mat(edge):   # additive glow; edge = how much more a veil shows where it turns away
    m=bpy.data.materials.new("m"); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); o=t.nodes.new("ShaderNodeOutputMaterial"); a=t.nodes.new("ShaderNodeAddShader"); e=t.nodes.new("ShaderNodeEmission"); tr=t.nodes.new("ShaderNodeBsdfTransparent"); c=t.nodes.new("ShaderNodeVertexColor"); c.layer_name="Col"
    t.links.new(c.outputs[0],e.inputs[0]); t.links.new(e.outputs[0],a.inputs[0]); t.links.new(tr.outputs[0],a.inputs[1]); t.links.new(a.outputs[0],o.inputs[0])
    if edge:
        g=t.nodes.new("ShaderNodeNewGeometry"); d=t.nodes.new("ShaderNodeVectorMath"); d.operation="DOT_PRODUCT"; t.links.new(g.outputs["Normal"],d.inputs[0]); t.links.new(g.outputs["Incoming"],d.inputs[1]); b=t.nodes.new("ShaderNodeMath"); b.operation="ABSOLUTE"; t.links.new(d.outputs["Value"],b.inputs[0]); q=t.nodes.new("ShaderNodeMath"); q.operation="ADD"; q.inputs[1].default_value=.10; t.links.new(b.outputs[0],q.inputs[0]); v=t.nodes.new("ShaderNodeMath"); v.operation="DIVIDE"; v.inputs[0].default_value=1; t.links.new(q.outputs[0],v.inputs[1]); t.links.new(v.outputs[0],e.inputs[1])
    return m
def mesh(P,Q,C,edge=True):
    me=bpy.data.meshes.new("x"); me.from_pydata([tuple(p) for p in P],[],Q); a=me.color_attributes.new("Col","FLOAT_COLOR","POINT"); a.data.foreach_set("color",np.array([[*c,1] for c in C],dtype=np.float32).ravel()); me.polygons.foreach_set("use_smooth",[True]*len(me.polygons)); me.materials.append(mat(edge)); o=bpy.data.objects.new("x",me); s.collection.objects.link(o)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(max(0,min(1,(x-a)/(b-a))))
fb=lambda p,o=3:noise.fractal(V(p),1,2,o)
def veil(seed,ring,reach,amp,gain,freq=1):   # a sheet from the ring outwards, folded in depth
    na,nr=520,130; P=[];C=[];Q=[]
    for i in range(na+1):
        a=-math.pi+2*math.pi*i/na; e=ss(R(154),R(122),abs(a))
        ln=reach*(.62+.55*(fb((math.sin(a)*2.2+seed,math.cos(a)*2.2,3.7),2)+.5))*(1+.28*math.cos(a))
        x0=math.sin(a)
        for j in range(nr+1):
            k=j/nr; r=ring+ln*k**1.15; ff=(1-ss(-.25,.25,x0)) if E else float(F); aa=a-math.sin(a)*.42*k*k*ff+.16*k*fb((math.sin(a)*3+seed,math.cos(a)*3,k*2)); x,z=r*math.sin(aa),r*math.cos(aa)
            fr=lambda F:fb((a*(5.5 if F else 2.6)*freq+seed*3,k*(1.3 if F else 2.2)*ln*.6*(1 if F else freq)-seed,seed),4 if freq==1 else 2); n=fr(True)*ff+(fr(False)*(1-ff) if ff<1 else 0)   # forge heat: long tongues; stone light: broad slow folds
            P.append((x,amp*n*min(1,.25+k*2),z)); t=(1-k)**1.5*ss(0,.10,k)*e; C.append([v*t*gain for v in heat(.95-k*1.0,x+2.5*0)])
    for i in range(na):
        for j in range(nr): q=i*(nr+1)+j; Q.append((q,q+1,q+nr+2,q+nr+1))
    mesh(P,Q,C)
def bit(p,w,l,k,g,diamond=False,x=None):   # one spark: a drop with a tail, or a cut speck
    n=4 if diamond else 8; st=[(-1,0),(0,1),(1,0)] if diamond else [(-.16,0),(-.08,.8),(.02,1),(.3,.62),(.65,.26),(1,0)]; P=[];Q=[];C=[]
    for z,h in st:
        for i in range(n): t=2*math.pi*(i+.5*0)/n; P.append((p[0]+w*h*math.cos(t),p[1]+w*h*math.sin(t),p[2]+l*z)); f=(1-max(0,z)*.75) if not diamond else (.55 if i%2 else 1); C.append([v*g*f for v in heat(k-max(0,z)*.5,x)])
    for a in range(len(st)-1):
        for i in range(n): Q.append((a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i))
    mesh(P,Q,C,False)
rnd=random.Random(4); cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera=cam; cam.data.type="ORTHO"; cam.location=(0,-30,0); cam.rotation_euler=(R(90),0,0); crop=None
if N.startswith("corona"):
    q=11 if N[-1]=="a" else 31; s.render.resolution_x=s.render.resolution_y=1024; cam.data.ortho_scale=10
    for i in range(5 if F else 4): veil(q+i*4.3,(2.28 if E else 2.22)-.05*i,(1.7,2.1,1.4,2.3,1.9)[i]*(1.12 if E else 1),(2.6 if E else 1.0 if F else 1.5),(.085 if E else .040 if F else .046),.62 if E else 1)
    for i in range(34 if F else 26):
        a=R(rnd.uniform(-118,118)); r=2.5+abs(rnd.gauss(0,.8)); 
        if r<4.4: bit((r*math.sin(a),-3,r*math.cos(a)),rnd.uniform(.012,.028),rnd.uniform(.05,.12) if (F or E and a<0) else rnd.uniform(.03,.06),.9,1.1,not(F or E and a<0),math.sin(a)*2)
elif N=="fall" and E:   # streams: folded ribbons falling, the pattern closes on itself top to bottom
    s.render.resolution_x=512; s.render.resolution_y=1536; crop=(256,1280); cam.data.ortho_scale=6; H=4.0; pz=lambda z:(math.cos(2*math.pi*z/H)*1.1,math.sin(2*math.pi*z/H)*1.1)
    for v in range(46):   # many separate strands that sway together; each swells and thins as it falls
        x0=max(-.72,min(.72,rnd.gauss(0,.34))); wd=rnd.uniform(.010,.040)*(1.5 if v<8 else 1); br=rnd.uniform(.25,1.0); P=[];C=[];Q=[]; nz=420; sh=[(-1,0),(-.45,.35),(0,1),(.45,.35),(1,0)]
        for j in range(nz+1):
            z=-3+6*j/nz; u,w_=pz(z); sway=.30*fb((u*.7+x0*.6,w_*.7,3.1),2)+.07*fb((u+v*3,w_,9),2); w=wd*(.35+1.9*max(0,.45+fb((u*1.3+v*7,w_*1.3,1),2))); g=br*max(0,min(1.3,.55+1.3*fb((u*1.2,w_*1.2,v*5.3),2)))*ss(.92,.6,abs(x0+sway))
            for e,k in sh: P.append((x0+sway+e*w,-v*.01,z)); C.append([q*g*k for q in heat(.30+.6*k*min(1,g))])
        for j in range(nz):
            for i in range(4): q=j*5+i; Q.append((q,q+1,q+6,q+5))
        mesh(P,Q,C,False)
elif N=="fall":
    s.render.resolution_x=512; s.render.resolution_y=1536; crop=(256,1280); cam.data.ortho_scale=6; H=4.0   # drawn taller, cut in the middle: tiles without a seam
    for i in range(64 if F else 80):
        x=rnd.gauss(0,.34); z=rnd.uniform(-2,2)
        if abs(x)>.86: continue
        w=rnd.uniform(.010,.020) if F else rnd.uniform(.016,.034); l=rnd.uniform(.16,.44) if F else w*1.5; g=rnd.uniform(.4,1.3); k=rnd.uniform(.6,1)
        for o in(-H,0,H): bit((x,0,z+o),w,l,k,g,not F)
else:
    s.render.resolution_x=s.render.resolution_y=512; cam.data.ortho_scale=2; n=260; P=[];C=[];Q=[]
    for v in range(5 if E else 2 if F else 3):
        P=[];C=[];Q=[]
        for i in range(n+1):
            for j in range(n+1):
                x,z=i/n*2-1,j/n*2-1; r=math.hypot(x,z); rim=.70+.22*fb((x/(r+.01)*1.6+v*5,z/(r+.01)*1.6,2),2); t=ss(rim+.18,.15,r)*ss(1,.86,r)
                fl=v<2 if E else F; t*=(1-ss(-.12,.12,x) if fl else ss(-.12,.12,x)) if E else 1
                if fl: d=noise.voronoi((x*5.2,z*5.2,v*3.3))[0]; k=1-ss(0,.16,d[1]-d[0]); g=(k*.9+.10)*t*(1 if v==0 else .15)*(.5+.6*ss(-.3,.4,fb((x*2,z*2,4)))); y=0
                else: y=(.55 if E else .30)*fb((x*3.2+v*7,z*3.2,v*2.1),2); g=(.075 if E else .060)*t
                P.append((x,y,z)); C.append([q*g for q in heat(.98-r*.75,(-1 if fl else 1))])
        for i in range(n):
            for j in range(n): q=i*(n+1)+j; Q.append((q,q+1,q+n+2,q+n+1))
        mesh(P,Q,C,not fl)
# Blender's own glare
t=bpy.data.node_groups.new("comp","CompositorNodeTree"); t.interface.new_socket("Image",in_out="OUTPUT",socket_type="NodeSocketColor"); s.compositing_node_group=t; rl=t.nodes.new("CompositorNodeRLayers"); g=t.nodes.new("CompositorNodeGlare"); o=t.nodes.new("NodeGroupOutput")
for k,v in dict(Type="Bloom",Threshold=.25,Strength=.7,Size=.55,Quality="High").items():
    if k in g.inputs:
        try: g.inputs[k].default_value=v
        except Exception as e: print("glare",k,e)
t.links.new(rl.outputs["Image"],g.inputs["Image"]); t.links.new(g.outputs["Image"],o.inputs[0])
raw=os.path.join(D,"_raw_"+NN+".png"); s.render.filepath=raw; s.render.image_settings.file_format="PNG"; s.render.image_settings.color_mode="RGB"; s.render.image_settings.color_depth="16"; bpy.ops.render.render(write_still=True)
i=bpy.data.images.load(raw); i.colorspace_settings.name="Non-Color"; w_,h_=i.size; a=np.empty(w_*h_*4,np.float32); i.pixels.foreach_get(a); a=a.reshape(h_,w_,4)
if crop: a=a[crop[0]:crop[1]]
al=a[...,:3].max(-1); rgb=a[...,:3]/np.maximum(al,1e-4)[...,None]; rgb[al<.004]=[v**(1/2.2) for v in heat(.4)]
yy,xx=np.mgrid[0:al.shape[0],0:al.shape[1]]; ed=np.minimum(xx,al.shape[1]-1-xx) if N=="fall" else np.minimum(np.minimum(xx,al.shape[1]-1-xx),np.minimum(yy,al.shape[0]-1-yy)); al=np.clip((al-(.03 if E else .004))/(.97 if E else 1),0,1)*np.clip(ed/24,0,1)
out=bpy.data.images.new("o",al.shape[1],al.shape[0],alpha=True); out.colorspace_settings.name="Non-Color"; out.alpha_mode="STRAIGHT"; out.pixels.foreach_set(np.dstack([rgb,al]).astype(np.float32).ravel()); out.filepath_raw=os.path.join(D,NN+".png"); out.file_format="PNG"; out.save(); os.remove(raw); print("DONE",NN,"max",round(float(al.max()),2),"mean",round(float(al.mean()),3))

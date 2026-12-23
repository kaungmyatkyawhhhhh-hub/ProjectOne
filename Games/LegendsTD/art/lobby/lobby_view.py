# Puts the hall together from the three glb files, writes layout.json and takes the judging pictures.
# blender -b -P lobby_view.py -- <folder with the glb files> [folder for pictures] [names of the views]     run after lobby.py
# layout.json: Roblox axes (y up, north -z, start +z), turn = degrees round y, 0 = the front looks at +z. y is 0 unless a piece hangs
import bpy,sys,os,math,json
from mathutils import Vector as V, Matrix
HERE=os.path.dirname(os.path.abspath(__file__)); a=sys.argv[sys.argv.index("--")+1:]; SRC=a[0]; OUT=a[1] if len(a)>1 else HERE; ONLY=a[2].split(",") if len(a)>2 else None
WALL=47; COL=47.4; GATE=44.2; PADS=9                                    # wall face, middle of a column, gates stand 2.8 before the wall
def at(piece,deg,r,y=0,turn=None,**k):
    t=math.radians(deg); return dict(piece=piece,x=round(math.sin(t)*r,3),y=y,z=round(-math.cos(t)*r,3),turn=round(-deg if turn is None else turn,2),**k)
L=[dict(piece=p,x=0,y=0,z=0,turn=0) for p in("Floor","Dais","Roof_Planks","Roof_Beams","Roof_Glow")]
OPEN={-60:("Plains",24.75,-2.9),60:("Snow",15.1,-3.9)}
for b in range(12):
    d=b*30 if b<=6 else b*30-360; L.append(at("WallGate" if d in OPEN else "Wall",d,WALL,bay=d)); L.append(at("Column",d+15,COL)); L+=[at("Lantern",d+15,COL),at("Lantern_Glow",d+15,COL)]
for d,(n,y,fwd) in OPEN.items():
    L+=[at(p,d,GATE) for p in((n+"_Gate","Plains_Glow") if n=="Plains" else (n+"_Gate","Snow_Snow"))]+[at("Sky_"+n,d,WALL+.35)]+[at("Word%s_%s"%(n,q),d,GATE+fwd,y) for q in("Face","Back")]+[at("Pad",d,GATE-PADS),at("Pad_Glow",d,GATE-PADS)]
L+=[at(p,0,GATE) for p in("Hard_Gate","Hard_Doors")]+[at("WordSoon_"+q,0,GATE-1.9,20.85) for q in("Face","Back")]
L+=[at("Podium",-108,34)]+[at("Stage",96,36.5)]
L+=[at("Banner" if k%2 else "BannerTeal",d,WALL) for k,d in enumerate((-30,30,90,120,150,180,-150,-120,-90))]
L+=[at("Ball",150,26,1.6)]
if __name__=="__main__" and OUT==HERE or "layout" in (ONLY or []): json.dump(dict(what="Hall of Legends, every placed piece. Roblox studs, y up, north -z, start +z. turn = degrees round y, 0 = front looks at +z: CFrame.new(x,y,z)*CFrame.Angles(0,math.rad(turn),0). Origin of a piece = its 0 in the glb.",start=dict(x=0,z=30,look="north"),pieces=L),open(os.path.join(HERE,"layout.json"),"w"),indent=1)
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
for f in("gates","hall","props"): bpy.ops.import_scene.gltf(filepath=os.path.join(SRC,"lobby_%s.glb"%f))
src={o.name:o for o in bpy.data.objects if o.type=="MESH" and not o.name.startswith("KitRef")}
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE,"..","glb","cast.glb")); cast={o.name:o for o in bpy.data.objects if o.type=="MESH" and o.name not in src}
def mat(n,tint=(1,1,1),glow=0):
    m=bpy.data.materials.new(n); m.use_nodes=True; m.use_backface_culling=True; t=m.node_tree; p=next(x for x in t.nodes if x.type=="BSDF_PRINCIPLED"); p.inputs["Roughness"].default_value=.9; p.inputs["Specular IOR Level"].default_value=.2
    c=t.nodes.new("ShaderNodeVertexColor"); g=t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value=2.2; t.links.new(c.outputs[0],g.inputs[0]); x=t.nodes.new("ShaderNodeMix"); x.data_type="RGBA"; x.blend_type="MULTIPLY"; x.inputs[0].default_value=1
    t.links.new(g.outputs[0],x.inputs[6]); x.inputs[7].default_value=(*[v**2.2 for v in tint],1); t.links.new(x.outputs[2],p.inputs["Base Color"])
    if glow: t.links.new(x.outputs[2],p.inputs["Emission Color"]); p.inputs["Emission Strength"].default_value=glow; p.inputs["Base Color"].default_value=(0,0,0,1); t.links.remove(p.inputs["Base Color"].links[0])
    return m
SOLID=mat("solid"); SKY=mat("sky",glow=1.0); LAMP=mat("lamp",(1,.78,.42),2.2); SKYL=mat("skyl",(1,.97,.88),1.6); GOLD=mat("pg",(1,.8,.36),2.4); BLUE=mat("pb",(.5,.85,1),2.4)
def put(o,m,mt):
    q=o.copy(); q.data=o.data.copy(); q.data.materials.clear(); q.data.materials.append(mt); q.matrix_world=m@o.matrix_world; sc.collection.objects.link(q); q.name="P_"+o.name; return q
def light(kind,loc,e,c,size=1,**k):
    l=bpy.data.lights.new("l",kind); l.energy=e; l.color=c
    if kind=="AREA": l.shape="DISK"; l.size=size
    if kind=="POINT": l.shadow_soft_size=size
    o=bpy.data.objects.new("l",l); o.location=loc; sc.collection.objects.link(o); return o
miss=[p["piece"] for p in L if p["piece"] not in src]; assert not miss,miss
for p in L:
    n=p["piece"]; m=Matrix.Translation((p["x"],-p["z"],p["y"]))@Matrix.Rotation(math.radians(p["turn"]),4,"Z"); mt=SKY if n.startswith("Sky_") else LAMP if n in("Lantern_Glow","Plains_Glow") else SKYL if n=="Roof_Glow" else (GOLD if p["x"]<0 else BLUE) if n=="Pad_Glow" else SOLID
    q=put(src[n],m,mt)
    if n=="Roof_Glow" or n.startswith("Sky_"): q.visible_shadow=False
    if n=="Lantern_Glow": light("POINT",m@V((0,-4.6,12.2)),420,(1,.72,.4),.5)
    if n=="Pad_Glow": light("POINT",m@V((0,0,3)),500,(1,.8,.45) if p["x"]<0 else (.55,.8,1),1)
    if n.startswith("Sky_"): light("AREA",m@V((0,3,9)),1500,(1,.78,.45) if "Plains" in n else (.6,.82,1),9).rotation_euler=(math.radians(-90),0,math.radians(p["turn"]))
# somebody to judge the sizes by (from cast.glb, about 6 studs) and a 5-stud dummy at the start
def who(kind,x,z,turn,s=1):
    for n,o in cast.items():
        if n.startswith(kind+"_"): put(o,Matrix.Translation((x,-z,0 if math.hypot(x,z)>16 else 1.1))@Matrix.Rotation(math.radians(turn),4,"Z")@Matrix.Scale(s,4),SOLID)
who("Llanero",0,30,180,.86); who("Abuela",-15,8,150); who("Llanero",17,-6,-140); who("Gallo",-24,-9,120)
for n in("Chest_Box","Chest_Lid"): t=math.radians(-108); put(cast[n],Matrix.Translation((math.sin(t)*34,math.cos(t)*34,1.1))@Matrix.Rotation(math.radians(108),4,"Z")@Matrix.Scale(1.3,4),SOLID)
for o in [*src.values(),*cast.values(),*[o for o in bpy.data.objects if o.name.startswith("KitRef")]]: o.hide_render=True
for e in("BLENDER_EEVEE_NEXT","BLENDER_EEVEE"):
    try: sc.render.engine=e; break
    except TypeError: pass
sc.view_settings.view_transform="Standard"; w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; bg=next(x for x in w.node_tree.nodes if x.type=="BACKGROUND"); bg.inputs[0].default_value=(.95,.76,.58,1); bg.inputs[1].default_value=.62
s=light("SUN",(0,0,60),2.4,(1,.9,.7)); s.data.angle=.05; s.rotation_euler=(math.radians(16),math.radians(8),0)
f=light("AREA",(0,0,27),9000,(1,.86,.66),40)
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.sensor_fit="VERTICAL"; cam.data.clip_end=2000; sc.render.resolution_x,sc.render.resolution_y=1280,720
sc.render.image_settings.file_format="JPEG"; sc.render.image_settings.quality=92
def shot(n,eye,look,fov=70,hide=()):
    if ONLY and n not in ONLY: return
    H=[o for o in bpy.data.objects if o.name.startswith(tuple("P_"+h for h in hide))] if hide else []
    for o in H: o.hide_render=True
    cam.data.angle=math.radians(fov); cam.location=(eye[0],-eye[2],eye[1]); d=V((look[0]-eye[0],-(look[2]-eye[2]),look[1]-eye[1])); cam.rotation_euler=d.to_track_quat("-Z","Y").to_euler(); sc.render.filepath=os.path.join(OUT,"view_%s.jpg"%n); bpy.ops.render.render(write_still=True)
    for o in H: o.hide_render=False
g=lambda deg,r,y:(math.sin(math.radians(deg))*r,y,-math.cos(math.radians(deg))*r)
shot("start",(0,9,44),(0,8.4,0))
shot("plains",(6,7,3.5),g(-60,44,11)); shot("snow",(-6,7,3.5),g(60,44,11)); shot("golden",(0,7,4),g(0,44,12))
shot("above",(0,96,34),(0,0,2),55,("Roof",))
shot("back",(0,9,-26),(0,8,40)); shot("chest",g(60,8,7),g(-108,40,7)); shot("stage",g(-84,8,7),g(96,40,7))
shot("eye_plains",g(-60,18,5),g(-60,44,9)); shot("eye_snow",g(60,18,5),g(60,44,9)); shot("eye_golden",g(0,16,5),g(0,44,10)); shot("up",(0,5,20),(0,34,-14))

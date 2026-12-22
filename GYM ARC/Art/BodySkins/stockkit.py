# blender -b --factory-startup -P stockkit.py : the EXACT stock Robloxian 2.0 upper arm, lower arm, hand, lower leg, foot (owner's export) with one clean shared
# texture layout -> kit/stock.npz + kit/StockBare.glb. Shapes are untouched (checked below); left = right mirrored, same layout. Hands + feet at every stage, limbs at stage 0.
import bpy,os,numpy as np,math
H=os.path.dirname(os.path.abspath(__file__));os.makedirs(H+'/kit',exist_ok=True)
NM={12:'UpperArm',11:'LowerArm',10:'Hand',2:'LowerLeg',3:'Foot'};V=[];o={};n=None
for L in open('C:/Users/kaung/Downloads/robloxian2.obj'):
    if L.startswith('v '): V.append([float(x) for x in L.split()[1:4]])
    elif L[0] in 'go': n=int(L.split()[1].replace('Robloxian2export',''))
    elif L.startswith('f '): q=[int(x.split('/')[0])-1 for x in L.split()[1:]];[o.setdefault(n,[]).append((q[0],q[i],q[i+1])) for i in range(1,len(q)-1)]
V=(np.array(V)-[0,32.346,-250.05]);R=np.stack([V[:,0],V[:,2],V[:,1]],-1)   # studs, feet at 0, x = the character's right, y back, z up (front = -y)
bpy.ops.wm.read_factory_settings(use_empty=True);C=bpy.context;obs=[]
for i,nm in NM.items():
    F=np.array(o[i]);u,inv=np.unique(F,return_inverse=True);me=bpy.data.meshes.new(nm);me.from_pydata(R[u].tolist(),[],inv.reshape(-1,3).tolist());ob=bpy.data.objects.new(nm,me);C.scene.collection.objects.link(ob);ob.select_set(True);C.view_layer.objects.active=ob;obs.append(ob)
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=1e-4);bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.008,area_weight=0,correct_aspect=True,scale_to_bounds=False);bpy.ops.object.mode_set(mode='OBJECT')
D={}
for ob,(i,nm) in zip(obs,NM.items()):
    me=ob.data;me.calc_loop_triangles();P=np.array([v.co for v in me.vertices]);T=np.array([t.vertices[:] for t in me.loop_triangles]);uv=np.array([d.uv for d in me.uv_layers[0].data])[np.array([t.loops[:] for t in me.loop_triangles])]
    cn=np.array([c.vector for c in me.corner_normals])[np.array([t.loops[:] for t in me.loop_triangles])]
    W=R[np.array(o[i])];ar=lambda q:np.linalg.norm(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]),axis=1).sum()/2;assert np.allclose([*P.min(0),*P.max(0)],[*W.min((0,1)),*W.max((0,1))],atol=1e-3) and abs(ar(P[T])/ar(W)-1)<.02,(nm,ar(P[T]),ar(W))
    E=uv[:,1]-uv[:,0];G=uv[:,2]-uv[:,0];a=np.abs(E[:,0]*G[:,1]-E[:,1]*G[:,0]).sum()/2;D[nm+'_P']=P[T];D[nm+'_UV']=uv;D[nm+'_N']=cn;print(nm,len(T),'tris, shape same as stock, px a stud at 1024:',int(1024*math.sqrt(a/ar(P[T]))))
np.savez(H+'/kit/stock.npz',**D)
# the 10 parts as one file for Roblox: each centred on its own box (the game sets the size), left = mirrored, same layout
bpy.ops.wm.read_factory_settings(use_empty=True)
for nm in NM.values():
    P=D[nm+'_P'];P=P-(P.max((0,1))+P.min((0,1)))/2
    for side in('Right','Left'):
        A,U=(P,D[nm+'_UV']) if side=='Right' else (P[:,::-1]*[-1,1,1],D[nm+'_UV'][:,::-1]);u,inv=np.unique(np.round(A.reshape(-1,3),5),axis=0,return_inverse=True);me=bpy.data.meshes.new(side+nm);me.from_pydata(u.tolist(),[],inv.reshape(-1,3).tolist());me.uv_layers.new().data.foreach_set('uv',U.ravel());ob=bpy.data.objects.new(side+nm,me);bpy.context.scene.collection.objects.link(ob);[setattr(p,'use_smooth',True) for p in me.polygons];bpy.context.view_layer.objects.active=ob;ob.select_set(True);bpy.ops.object.shade_auto_smooth(angle=math.radians(50));bpy.ops.object.modifier_apply(modifier=ob.modifiers[0].name);ob.select_set(False)
bpy.ops.export_scene.gltf(filepath=H+'/kit/StockBare.glb',export_format='GLB',export_materials='NONE');print('exported',len(bpy.data.objects),'parts',sum(len(o.data.polygons) for o in bpy.data.objects),'tris')

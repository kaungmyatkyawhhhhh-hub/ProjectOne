"""Shared shading + export for aura back pieces (3D skill 1e: baked shadows = default). Used by elemental/make_back.py and loaded/make_arc.py.
shade(objs, lit, groups): soft contact shadows into the corner colours ("Col"), as a multiplier on the part's own Roblox colour (brightest tenth = 1).
export(objs, path): writes the glb and re-opens THE FILE: corner colours must be the only colour layer and must vary (Blender put an all-white COLOR_0 first, 23 Dec)."""
import bpy,bmesh,math,json,struct,array
from mathutils.bvhtree import BVHTree
REACH=.62; N=72; CAP=.42
DIRS=[(math.sqrt(1-z*z)*math.cos(i*2.39996),math.sqrt(1-z*z)*math.sin(i*2.39996),z) for i in range(N) for z in[math.sqrt(1-(i+.5)/N)]]
def finer(o,L):
    b=bmesh.new(); b.from_mesh(o.data); bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>4])
    for _ in range(3):
        e=[e for e in b.edges if e.calc_length()>L]
        if not e: break
        bmesh.ops.subdivide_edges(b,edges=e,cuts=1,use_grid_fill=True)
    bmesh.ops.triangulate(b,faces=b.faces); b.to_mesh(o.data); b.free(); o.data.update()
def shade(objs,lit,groups,L=.55,tone=None,raw=()):   # raw = parts whose own corner colours are kept exactly, shadows on top
    solid=[o for n,o in objs.items() if n not in lit]
    for o in solid: finer(o,L)
    T={}
    for o in solid: o.data.calc_loop_triangles(); T[o.name]=BVHTree.FromPolygons([v.co for v in o.data.vertices],[t.vertices for t in o.data.loop_triangles])
    same=lambda a,b: any(a in g and b in g for g in groups)
    for o in solid:
        me=o.data; near=[(T[q.name],1 if q is o or same(q.name,o.name) else .4,q is o) for q in solid]; memo={}; S=[0]*len(me.loops); inside=[False]*len(me.loops)
        for p in me.polygons:
            for li,vi in zip(p.loop_indices,p.vertices):
                n=me.corner_normals[li].vector.normalized(); key=(vi,round(n.x,1),round(n.y,1),round(n.z,1))
                if key not in memo:
                    a=n.orthogonal().normalized(); b=n.cross(a); c=me.vertices[vi].co.lerp(p.center,.06)+n*.012; hit=back=0
                    for d in DIRS:
                        w=a*d[0]+b*d[1]+n*d[2]; best=0
                        for tree,k,own in near:
                            h=tree.ray_cast(c,w,REACH)
                            if h[0] is None: continue
                            if own and h[1].dot(w)>0: back+=1
                            best=max(best,k*(1-h[3]/REACH)**.6)
                        hit+=best
                    memo[key]=(hit/N,back>N*.6)
                S[li],inside[li]=memo[key]
        op={}
        for li in range(len(S)):
            if not inside[li]: op.setdefault(me.loops[li].vertex_index,[]).append(S[li])
        nb={}
        for e in me.edges: x,y=e.vertices; nb.setdefault(x,[]).append(y); nb.setdefault(y,[]).append(x)
        for li in range(len(S)):
            if inside[li]:
                vi=me.loops[li].vertex_index; q=[max(op[j]) for j in nb.get(vi,[]) if j in op]; S[li]=min(.75,(max(q) if q else .6)+.15)
        # soften: a corner's shadow is blended with the other ends of its edges, or single long triangles go dark on their own (checker, 23 Dec: zigzag on the rock rim)
        for _ in range(2):
            V={}
            for li in range(len(S)): V.setdefault(me.loops[li].vertex_index,[]).append(S[li])
            V={v:sum(q)/len(q) for v,q in V.items()}
            S=[.5*S[li]+.5*sum(V[j] for j in nb[me.loops[li].vertex_index])/len(nb[me.loops[li].vertex_index]) for li in range(len(S))]
        was=me.color_attributes.get("Col"); enc=lambda x:1.055*x**(1/2.4)-.055 if x>.0031308 else 12.92*x
        tn=(tone or {}).get(o.name,.6)
        T0=[[enc(x) for x in was.data[i].color[:3]] for i in range(len(S))] if was else [[1,1,1]]*len(S)
        lum=lambda c:.3*c[0]+.59*c[1]+.11*c[2]
        top=sorted(map(lum,T0))[int(len(T0)*.9)]; out=[]
        base=max(.10,sorted(S)[len(S)//10]-.05)   # a part that sits deep all over is shaded against itself, not evenly darkened
        for t,s in zip(T0,S):
            d=min(CAP,.62*max(0,s-base)/.5); out.append([min(1,1-(1-min(1.15,x/top))*tn)**(1+.35*d)*(1-d) for x in t] if o.name not in raw else [max(0,x)**(1+.35*d)*(1-d) for x in t])
        if was: me.color_attributes.remove(was)
        c=me.color_attributes.new("Col","FLOAT_COLOR","CORNER")
        for i,q in enumerate(out): c.data[i].color=(max(.05,q[0]),max(.05,q[1]),max(.05,q[2]),1)
        me.color_attributes.active_color=c; me.color_attributes.render_color_index=0
        l=sorted(map(lum,out)); print("SHADE",o.name,len(me.polygons),"tris, dark/mid/light %.2f %.2f %.2f"%(l[len(l)//10],l[len(l)//2],l[len(l)*9//10]))
    for n in lit:
        me=objs[n].data
        for a in list(me.color_attributes): me.color_attributes.remove(a)
        c=me.color_attributes.new("Col","FLOAT_COLOR","CORNER"); [setattr(d,"color",(1,1,1,1)) for d in c.data]; me.color_attributes.active_color=c
def export(objs,path,lit):
    # one plain material without a colour node: the exporter then writes exactly the active layer
    keep={n:list(o.data.materials) for n,o in objs.items()}; m=bpy.data.materials.new("aura"); bpy.ops.object.select_all(action="DESELECT")
    for o in objs.values(): o.data.materials.clear(); o.data.materials.append(m); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path,export_format="GLB",use_selection=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_active_vertex_color_when_no_material=True)
    for n,o in objs.items(): o.data.materials.clear(); [o.data.materials.append(x) for x in keep[n]]
    d=open(path,"rb").read(); k=struct.unpack("<I",d[12:16])[0]; J=json.loads(d[20:20+k]); B=d[28+k:]; bad=[]
    for me in J["meshes"]:
        for p in me["primitives"]:
            cols=[a for a in p["attributes"] if a.startswith("COLOR")]
            if cols!=["COLOR_0"]: bad.append((me["name"],"layers",cols)); continue
            A=J["accessors"][p["attributes"]["COLOR_0"]]; v=J["bufferViews"][A["bufferView"]]; f={5121:"B",5123:"H",5126:"f"}[A["componentType"]]; w=3 if A["type"]=="VEC3" else 4
            o=v.get("byteOffset",0)+A.get("byteOffset",0); x=array.array(f,B[o:o+A["count"]*w*array.array(f).itemsize]); mx={"B":255,"H":65535,"f":1}[f]; g=sorted(x[1::w]); lo,hi=g[len(g)//10]/mx,g[len(g)*9//10]/mx
            print("FILE",me["name"],"COLOR_0 %.2f..%.2f"%(lo,hi))
            if me["name"] not in lit and (hi-lo)/max(hi,1e-6)<=.10: bad.append((me["name"],"flat",lo,hi))
    assert not bad,"SHADING LOST IN THE FILE: %s"%bad
def proof(objs,D,shot):
    """grey renders: shape with and without the shadows, same light (never judge shadows on colour first)"""
    keep={n:list(o.data.materials) for n,o in objs.items()}
    for tag in("plain","baked"):
        m=bpy.data.materials.new(tag); m.use_nodes=True; b=next(k for k in m.node_tree.nodes if k.type=="BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value=(.55,.55,.55,1); b.inputs["Roughness"].default_value=.7
        if tag=="baked":
            a=m.node_tree.nodes.new("ShaderNodeVertexColor"); a.layer_name="Col"; g=m.node_tree.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value=2.2; x=m.node_tree.nodes.new("ShaderNodeMix"); x.data_type="RGBA"; x.blend_type="MULTIPLY"; x.inputs[0].default_value=1; x.inputs[6].default_value=(.55,.55,.55,1)
            m.node_tree.links.new(a.outputs[0],g.inputs[0]); m.node_tree.links.new(g.outputs[0],x.inputs[7]); m.node_tree.links.new(x.outputs[2],b.inputs["Base Color"])
        for o in objs.values(): o.data.materials.clear(); o.data.materials.append(m)
        shot("grey_"+tag)
    for n,o in objs.items(): o.data.materials.clear(); [o.data.materials.append(x) for x in keep[n]]

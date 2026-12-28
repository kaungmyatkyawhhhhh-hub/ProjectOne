# (read by wheel_library_v4.py into the maker v3: not a program of its own)
KIT = {}


def load_brakes():
    """brakes3's own pieces with their pictures; the caliper's paint = the design's caliper_rgb where the picture is see-through"""
    B = os.path.join(HERE, "..", "..", "build", "wheels3", "brakes")
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(B, "brakes3.glb"))
    pic = lambda n: bpy.data.images.load(os.path.join(B, n + ".png"), check_existing=True)
    dm = pbr("disc3", (255, 255, 255), 0.8, 0.4, colimg=pic("disc3_col"), nrm=pic("disc3_nrm"), rgh=pic("disc3_rgh"), mtl=pic("disc3_mtl"))
    for o in [q for q in bpy.data.objects if q not in before]:
        if o.type != "MESH":
            continue
        o.data.transform(o.matrix_world)
        o.parent = None
        o.matrix_world = Matrix.Identity(4)
        n = o.name.split(".")[0]
        # (the frame's corner slivers are only for the game's box)
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(math.hypot(v.co.y, v.co.z) > 0.93 for v in f.verts)], context="FACES")
        bm.to_mesh(o.data)
        bm.free()
        o.data.materials.clear()
        o.data.materials.append(dm)
        o.name = "B_" + n
        KIT[n] = o


def caliper_material(rgb):
    B = os.path.join(HERE, "..", "..", "build", "wheels3", "brakes")
    # the caliper's colour laid under its see-through picture, in one new picture (so it is also inside the .glb)
    im = bpy.data.images.load(os.path.join(B, "cal3_col.png"), check_existing=True)
    im.alpha_mode = "CHANNEL_PACKED"
    w, h = im.size
    a = np.empty(w * h * 4, np.float32)
    im.pixels.foreach_get(a)
    a = a.reshape(h, w, 4)
    c = a[:, :, :3] * a[:, :, 3:] + np.array(rgb)[None, None] / 255 * (1 - a[:, :, 3:])
    p = bpy.data.images.new("cal_%d_%d_%d" % tuple(rgb), w, h)
    p.pixels.foreach_set(np.concatenate([c, np.ones((h, w, 1))], 2).astype(np.float32).ravel())
    p.pack()
    L = lambda n: bpy.data.images.load(os.path.join(B, n + ".png"), check_existing=True)
    return pbr("caliper3", (255, 255, 255), 0.1, 0.35, colimg=p, rgh=L("cal3_rgh"), mtl=L("cal3_mtl"))


CAL_MAT = {}


def use_brakes(info, rear):
    if not KIT:
        load_brakes()
    d, c, share = info["brakes"][1 if rear else 0]
    rgb = tuple(info["caliper_rgb"])
    if rgb not in CAL_MAT:
        CAL_MAT[rgb] = caliper_material(rgb)
    shared["disc"], shared["caliper"] = KIT["R2_Disc3" + d], KIT["R2_Cal" + c]
    KIT["R2_Cal" + c].data.materials[0] = CAL_MAT[rgb]
    q = share / 0.74
    for n in ("disc", "caliper"):
        shared[n].scale = (SCENE_SX, q, q)
    shared["caliper"].rotation_euler = (math.radians(info.get("caliper_turn", 0)), 0, 0)


def looks_of_wheel(info, objs, pre, show, only):
    """the whole front wheel from four sides, as the gate wants them for <Name>_wheel.glb"""
    parts = show("", ())
    only(parts + [shared["caliper"]])
    p = pre + "_wheel"
    shoot(p + "_front.jpg", 700, loc=(40, 0, 0), samples=48)
    shoot(p + "_side.jpg", 500, loc=(0.0, -14, 0.0), samples=24)
    shoot(p + "_back.jpg", 500, loc=(-14, 5, 2), samples=24)
    shoot(p + "_threequarter.jpg", 800, loc=(9, 7, 2.0), samples=48)
    parts = show("D", ())
    only(parts + [shared["caliper"]])
    shoot(p + "_rear_threequarter.jpg", 700, loc=(9, 7, 2.0), samples=48)


def whole_wheels(info, objs, pre, show, only, face_mat):
    """one file with a whole front and a whole rear wheel, in metres, pictures inside (tyre outside radius = the real one)"""
    keep, dx = [], 0.0
    for suf in ("", "D"):
        t = "tyre_rear" if suf else "tyre_front"
        W, D, k = info[t]
        R = D * k / 2
        for o in show(suf, ()) + [shared["caliper"]]:
            n = o.copy()
            n.data = o.data.copy()
            role = o.name.replace("B_", "").replace("R2_", "").replace(info["name"] + "_", "")
            n.name = info["name"] + ("_Rear_" if suf else "_Front_") + role
            sc.collection.objects.link(n)
            n.matrix_world = Matrix.Translation((0, dx, 0)) @ Matrix.Scale(R, 4) @ o.matrix_basis
            keep.append(n)
        dx += D * 1.15
    for i in {n.node_tree.nodes[q.name].image for o in keep for n in o.data.materials for q in n.node_tree.nodes if q.type == "TEX_IMAGE"}:
        if i.size[0] > 1024:
            i.scale(1024, 1024)
    bpy.ops.object.select_all(action="DESELECT")
    for n in keep:
        n.hide_viewport = False
        n.select_set(True)
    bpy.ops.export_scene.gltf(filepath=pre + "_wheel.glb", use_selection=True, export_format="GLB", export_yup=True)
    say("whole wheel", {n.name: tris(n) for n in keep})
    for n in keep:
        bpy.data.objects.remove(n)

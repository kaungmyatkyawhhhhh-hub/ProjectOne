"""pics_glb.py: many pictures up in ONE upload (27 Dec 2026). A .glb with one tiny square per picture; Roblox makes an image asset
of every texture. After the upload read the ids: tools say `P = InsertService:LoadAsset(id)`, each MeshPart is named after its picture
and carries the image in its SurfaceAppearance.ColorMap (or TextureID).
  python tools/pics_glb.py <out.glb> <png> <png> ...
Every picture goes through upload_check.py first: one FAIL (code square, barcode, web address, phone number) and nothing is packed."""
import json, os, struct, subprocess, sys
def main(out, files):
    if subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'upload_check.py')] + list(files)).returncode: raise SystemExit('NOT PACKED: repair the pictures that say FAIL first (python tools/upload_check.py --help)')
    blob, views, acc, images, tex, mats, meshes, nodes = b'', [], [], [], [], [], [], []
    def add(b, target=None):
        nonlocal blob
        blob += b'\0' * (-len(blob) % 4); v = {'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(b)}
        if target: v['target'] = target
        blob += b; views.append(v); return len(views) - 1
    pos = add(struct.pack('<12f', 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0), 34962); nor = add(struct.pack('<12f', *([0, 0, 1] * 4)), 34962)
    uv = add(struct.pack('<8f', 0, 1, 1, 1, 1, 0, 0, 0), 34962); idx = add(struct.pack('<6H', 0, 1, 2, 0, 2, 3), 34963)
    acc = [{'bufferView': pos, 'componentType': 5126, 'count': 4, 'type': 'VEC3', 'min': [0, 0, 0], 'max': [1, 1, 0]}, {'bufferView': nor, 'componentType': 5126, 'count': 4, 'type': 'VEC3'},
        {'bufferView': uv, 'componentType': 5126, 'count': 4, 'type': 'VEC2'}, {'bufferView': idx, 'componentType': 5123, 'count': 6, 'type': 'SCALAR'}]
    for i, f in enumerate(files):
        n = os.path.splitext(os.path.basename(f))[0]
        images.append({'bufferView': add(open(f, 'rb').read()), 'mimeType': 'image/png', 'name': n}); tex.append({'source': i})
        mats.append({'name': n, 'pbrMetallicRoughness': {'baseColorTexture': {'index': i}, 'metallicFactor': 0, 'roughnessFactor': 1}, 'alphaMode': 'BLEND'})
        meshes.append({'name': n, 'primitives': [{'attributes': {'POSITION': 0, 'NORMAL': 1, 'TEXCOORD_0': 2}, 'indices': 3, 'material': i}]}); nodes.append({'name': n, 'mesh': i, 'translation': [i * 2, 0, 0]})
    blob += b'\0' * (-len(blob) % 4)
    g = json.dumps({'asset': {'version': '2.0'}, 'scene': 0, 'scenes': [{'nodes': list(range(len(nodes)))}], 'nodes': nodes, 'meshes': meshes, 'materials': mats, 'textures': tex, 'images': images, 'accessors': acc,
        'bufferViews': views, 'buffers': [{'byteLength': len(blob)}]}).encode(); g += b' ' * (-len(g) % 4)
    open(out, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(g) + len(blob)) + struct.pack('<II', len(g), 0x4E4F534A) + g + struct.pack('<II', len(blob), 0x004E4942) + blob)
    print(out, len(files), 'pictures', round(os.path.getsize(out) / 1e6, 2), 'MB')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2:])

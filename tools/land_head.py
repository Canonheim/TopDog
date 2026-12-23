"""Land an artist's head glb as a game head (Parker 12-23: the seven dog heads).
python tools/land_head.py <in.glb> <out.glb>
The head is modelled in place on the climber's neck. The game copy: one node and mesh named "Head", the
house atlas by path (../palette/house_atlas.png, nearest, like character_cufinalt), one PALETTE material,
vertex colours dropped (the atlas carries every colour), the embedded atlas copy dropped."""
import json, struct, sys

def main(src, dst):
    b = open(src, 'rb').read()
    n = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20 + n])
    binc = b[20 + n + 8:]
    keep = []  # accessors the head still uses
    for m in j['meshes']:
        m['name'] = 'Head'
        for p in m['primitives']:
            p['attributes'] = {k: v for k, v in p['attributes'].items() if not k.startswith('COLOR_')}
            p['material'] = 0
            keep += list(p['attributes'].values()) + ([p['indices']] if 'indices' in p else [])
    assert len(j['nodes']) == 1 and not j['nodes'][0].get('rotation') and not j['nodes'][0].get('scale')
    j['nodes'][0]['name'] = 'Head'
    # repack: only the kept accessors' views
    out = bytearray(); views = []; acc = []; remap = {}
    for ai in sorted(set(keep)):
        a = dict(j['accessors'][ai]); v = j['bufferViews'][a['bufferView']]
        data = binc[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']]
        while len(out) % 4: out.append(0)
        nv = {'buffer': 0, 'byteOffset': len(out), 'byteLength': len(data)}
        if 'byteStride' in v: nv['byteStride'] = v['byteStride']
        if 'target' in v: nv['target'] = v['target']
        out += data; views.append(nv); a['bufferView'] = len(views) - 1
        remap[ai] = len(acc); acc.append(a)
    for m in j['meshes']:
        for p in m['primitives']:
            p['attributes'] = {k: remap[v] for k, v in p['attributes'].items()}
            if 'indices' in p: p['indices'] = remap[p['indices']]
    while len(out) % 4: out.append(0)
    j['accessors'] = acc; j['bufferViews'] = views; j['buffers'] = [{'byteLength': len(out)}]
    j['images'] = [{'uri': '../palette/house_atlas.png'}]
    j['samplers'] = [{'magFilter': 9728, 'minFilter': 9728}]
    j['textures'] = [{'sampler': 0, 'source': 0}]
    j['materials'] = [{'doubleSided': True, 'name': 'PALETTE', 'pbrMetallicRoughness': {'baseColorTexture': {'index': 0}, 'metallicFactor': 0, 'roughnessFactor': 0.5}}]
    js = json.dumps(j, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    body = struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(out), 0x004E4942) + bytes(out)
    open(dst, 'wb').write(struct.pack('<III', 0x46546C67, 2, 12 + len(body)) + body)
    print('LANDED', dst, len(out), 'bytes of mesh')

main(sys.argv[1], sys.argv[2])

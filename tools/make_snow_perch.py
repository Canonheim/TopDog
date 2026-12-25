"""THE GLACIER'S PERCH (12-24): the ledge under whatever stands on El Glaciar's sheer walls (the sleeping dog, the snow
frog, the igloo hung there on nothing). Broken rock that tapers back into the wall, a thick lip of snow, icicles.
    python tools/make_snow_perch.py   -> kit/models/glaciar_perch.glb (origin: the middle of its snow, on the wall's face; 8 m wide)"""
import json, os, struct, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_area_bursts as mb
m = mb.Mesh()
ROCK = ["2c4e5e", "244352", "35596a", "1c3846"]   # El Glaciar's own walls (glaciar_flank_mass)
# the stones, back to front: each hangs lower and stands further back than the one before it
for poly, z, c in (
        ([(-3.5, -.2), (-3.1, -1.25), (-1.7, -2.0), (-.9, -3.3), (.5, -2.9), (1.4, -3.7), (2.3, -2.1), (3.3, -1.4), (3.6, -.2)], .75, 3),
        ([(-3.7, -.2), (-3.35, -.95), (-2.2, -1.5), (-1.5, -.9), (-1.2, -.2)], 1.5, 1),
        ([(-1.45, -.2), (-1.7, -1.1), (-.7, -2.35), (.35, -1.9), (.75, -.2)], 1.75, 0),
        ([(.6, -.2), (.25, -1.3), (1.35, -2.45), (2.2, -1.35), (2.3, -.2)], 1.6, 2),
        ([(2.1, -.2), (2.0, -1.05), (3.0, -1.2), (3.75, -.2)], 1.4, 1)):
    m.plate(poly, -2.2, z, ROCK[c], ROCK[3], .12)
# the snow: a deep cushion with a scalloped lip
top = [(4.0, -.12), (3.7, .1), (-3.75, .1), (-4.05, -.1)]
lip = [(-3.8, -.42), (-3.1, -.36), (-2.5, -.68), (-1.8, -.4), (-1.0, -.52), (-.4, -.86), (.35, -.45), (1.2, -.4), (1.9, -.74), (2.6, -.4), (3.3, -.52), (3.85, -.36)]
m.plate(top + lip, -2.2, 2.3, "f4f8ff", "c3d6f2", .16)
for x, y, l, w in ((-2.5, -.6, 1.0, .17), (-.42, -.78, 1.35, .2), (-.02, -.6, .7, .13), (1.9, -.66, 1.1, .18), (3.3, -.46, .65, .13)):
    m.plate([(x - w, y), (x - w * .3, y - l * .6), (x, y - l), (x + w * .4, y - l * .55), (x + w, y)], 1.85, 2.1, "bfe6f7", "7fbfe0", .04)
P = np.asarray(m.tris, float); lo, hi = P.min(0), P.max(0); out = os.path.join(mb.KIT, "glaciar_perch.glb"); print(mb.save(m, out), lo, hi)
b = open(out, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); rest = b[20 + n:]; s = float((hi - lo).max())
j["nodes"][0].update(name="glaciar_perch", scale=[s] * 3, translation=[float(v) for v in (lo + hi) / 2])
j["images"] = [{"uri": "../../palette/house_atlas.png"}]; j["samplers"] = [{"magFilter": 9728, "minFilter": 9728}]; j["textures"] = [{"sampler": 0, "source": 0}]
j["materials"] = [{"name": "PALETTE", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 1}}]
js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
open(out, "wb").write(struct.pack("<III", 0x46546C67, 2, 20 + len(js) + len(rest)) + struct.pack("<II", len(js), 0x4E4F534A) + js + rest)

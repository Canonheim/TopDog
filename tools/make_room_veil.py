"""THE BLACK ROOM'S MOUTH (12-24). Parker's note 276 has the summit's machine room black from outside until its door opens;
it was drawn as a bare black rectangle, ruler-straight, 43 m wide, beside the station. This is the same black with the
mountain's own broken rock round its edge, so it reads as a hole in the mountain, and something in there looking back.
    python tools/make_room_veil.py   -> kit/models/cumbre_room_veil.glb (then --import)"""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_area_bursts as mb

W, H = 43.0, 21.4
rng = np.random.default_rng(276)
LIT, MID, DARK, DEEP = "43485a", "363a4b", "2b2f3e", "1d202b"
from PIL import Image
ATLAS = np.asarray(Image.open(os.path.join(mb.HERE, "palette", "house_atlas.png")).convert("RGB")).astype(int)


def exact(h):
    """The very pixel cumbre_rock_saddle is painted from (the named cells are too coarse for its greys)."""
    c = np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]); e = np.abs(ATLAS - c).sum(2); y, x = np.unravel_index(np.argmin(e), e.shape)
    return ((x + .5) / ATLAS.shape[1], (y + .5) / ATLAS.shape[0])


UV = {h: exact(h) for h in (LIT, MID, DARK, DEEP)}
_cell = mb.uv
mb.uv = lambda h: UV[h] if h in UV else _cell(h)
m = mb.Mesh()
m.quad((-W / 2, 0, 0), (W / 2, 0, 0), (W / 2, H, 0), (-W / 2, H, 0), mb.uv("181410"))
# round the edge, counter-clockwise: where on the edge, and which way is in
stops = []
for (ax, ay), (bx, by), (nx, ny), n in (((-W / 2, 0), (W / 2, 0), (0, 1), 9), ((W / 2, 0), (W / 2, H), (-1, 0), 5), ((W / 2, H), (-W / 2, H), (0, -1), 9), ((-W / 2, H), (-W / 2, 0), (1, 0), 5)):
    for i in range(n):
        t = (i + (rng.uniform(-.25, .25) if i else 0)) / n
        corner = i == 0
        stops.append((ax + (bx - ax) * t, ay + (by - ay) * t, nx, ny, corner))
ring = []
for k, (x, y, nx, ny, corner) in enumerate(stops):
    if corner:   # a corner's inward is both sides'
        px, py = stops[k - 1][2], stops[k - 1][3]; nx, ny = nx + px, ny + py
    d = (rng.uniform(4.6, 7.4) if k % 2 else rng.uniform(1.8, 3.6)) * (.7 if corner else 1) * (.42 if ny == 1 and not corner else 1)
    e = d * rng.uniform(.4, .62); s = rng.uniform(-.5, .5)
    ring.append(((x, y, .02), (x + nx * e + ny * s, y + ny * e + nx * s, rng.uniform(.55, .95)), (x + nx * d - ny * s, y + ny * d - nx * s, rng.uniform(.12, .3))))
for k in range(len(ring)):
    (o0, r0, i0), (o1, r1, i1) = ring[k], ring[(k + 1) % len(ring)]
    up = stops[k][3]
    a, b = (DARK, LIT) if up == 1 else (MID, DEEP) if up == -1 else (MID, DARK)
    if k % 3 == 0:
        a = MID if a != MID else LIT
    m.tri(o0, o1, r1, mb.uv(a)); m.tri(o0, r1, r0, mb.uv(MID if k % 2 else a))
    m.tri(r0, r1, i1, mb.uv(b)); m.tri(r0, i1, i0, mb.uv(DARK if k % 2 else b))
    m.quad(i0, i1, (i1[0], i1[1], 0), (i0[0], i0[1], 0), mb.uv(DEEP))
# something in there, looking back
for x, y, s in ((-8.5, 8.4, .95), (3.6, 11.6, .62), (9.8, 6.4, .74)):
    for e in (-1, 1):
        m.plate(mb.circle(s * .5, 8, x + e * s * 1.05, y, 1, .8), .01, .05, "ffce28")
        m.plate(mb.circle(s * .2, 6, x + e * s * 1.0, y - s * .05, .6, 1.3), .04, .07, "181410")
out = os.path.join(mb.KIT, "cumbre_room_veil.glb")
import json, struct
P = np.asarray(m.tris, float); lo, hi = P.min(0), P.max(0)
print("triangles", mb.save(m, out))
b = open(out, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); rest = b[20 + n:]; s = float((hi - lo).max())
j["nodes"][0].update(name="cumbre_room_veil", scale=[s] * 3, translation=[float(v) for v in (lo + hi) / 2])
j["images"] = [{"uri": "../../palette/house_atlas.png"}]; j["samplers"] = [{"magFilter": 9728, "minFilter": 9728}]; j["textures"] = [{"sampler": 0, "source": 0}]
j["materials"] = [{"name": "PALETTE", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 1}}]
js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
open(out, "wb").write(struct.pack("<III", 0x46546C67, 2, 20 + len(js) + len(rest)) + struct.pack("<II", len(js), 0x4E4F534A) + js + rest)

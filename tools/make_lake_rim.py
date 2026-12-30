"""THE DAM'S LAKE GETS ITS RIM (12-24): 2.11's reservoir was a rectangle of water let into the rock with nothing round it.
A coping of the works' own stone round the hole it stands in, a rope of weed over the lip and somebody's duck.
    python tools/make_lake_rim.py   -> kit/models/aguas_lake_rim.glb (origin: the water's west foot, -459, 163)"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_area_bursts as mb, json, struct
rng = np.random.default_rng(211); m = mb.Mesh(); STONE = ["49606c", "3f5560", "566e7a", "374a55"]


def block(x0, y0, x1, y1, z=1.0, deep=.34):
    c = STONE[int(rng.integers(4))]; j = rng.uniform(-.04, .04, 8); d = deep + rng.uniform(-.06, .08)
    m.plate([(x0 + .02 + j[0], y0 + .02 + j[1]), (x1 - .02 + j[2], y0 + .02 + j[3]), (x1 - .02 + j[4], y1 - .02 + j[5]), (x0 + .02 + j[6], y1 - .02 + j[7])], z, z + d, c, STONE[3], .07)


x = -.75
while x < 10.7:   # the sill
    w = min(rng.uniform(1.0, 1.7), 10.75 - x); block(x, -.72, x + w, .06, deep=.5); x += w
for side in (0, 1):   # and up both sides, higher than the water
    y = .06
    while y < 5.2:
        h = rng.uniform(.6, 1.0); w = rng.uniform(.62, .95)
        block(-w, y, .06, y + h) if side == 0 else block(9.94, y, 10 + w, y + h)
        y += h
for x, n in ((1.4, 5), (4.2, 8), (7.7, 6)):   # weed hanging over the sill
    for k in range(n):
        a = x + k * .2 + rng.uniform(-.05, .05); l = rng.uniform(.35, 1.15) * (1 - abs(k - n / 2) / n)
        m.plate([(a - .07, .1), (a + .02, -l * .6), (a + .05, -l), (a + .09, -l * .55), (a + .12, .1)], 1.5, 1.58, "4fae4a" if k % 3 else "7cc83a", "2f7d3c")
m.add(mb.from_kit("float_duck"), (6.6, 3.05, .35), scale=.75)
P = np.asarray(m.tris, float); lo, hi = P.min(0), P.max(0); out = os.path.join(mb.KIT, "aguas_lake_rim.glb"); print(mb.save(m, out), lo, hi)
b = open(out, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); rest = b[20 + n:]; s = float((hi - lo).max())
j["nodes"][0].update(name="aguas_lake_rim", scale=[s] * 3, translation=[float(v) for v in (lo + hi) / 2])
j["images"] = [{"uri": "../../palette/house_atlas.png"}]; j["samplers"] = [{"magFilter": 9728, "minFilter": 9728}]; j["textures"] = [{"sampler": 0, "source": 0}]
j["materials"] = [{"name": "PALETTE", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 1}}]
js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
open(out, "wb").write(struct.pack("<III", 0x46546C67, 2, 20 + len(js) + len(rest)) + struct.pack("<II", len(js), 0x4E4F534A) + js + rest)

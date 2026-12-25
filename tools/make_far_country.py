"""THE PLAZA FROM A TALL TOWER (Parker 12-24: "They get that tall"): over 40 m the foothills stood on cut edges and the sky's
dark lower half showed behind the land. Two flat painted cards, as every far background is:
  plaza_range_far  the big hazy range along the end of the land, two ridges deep, green country at its foot
  plaza_woods      the woods along the foothills' feet
    python tools/make_far_country.py        (then --import). Origins: middle of the foot, face at z 0."""
import os, sys, json, struct, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_area_bursts as mb
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union, triangulate


# The haze blues are on the atlas picture but not in its map: name their squares.
HAZE = {"6ca0d7": (37, 0), "6c96d7": (38, 0), "6c8cd7": (39, 0), "6c82d7": (40, 0), "6c78d7": (41, 0)}
FAR, NEAR = ("6ca0d7", "6c96d7", "6c8cd7"), ("6c8cd7", "6c82d7", "6c78d7")  # (the sun lifts them by a third)


def cell(col):
    c = HAZE.get(col)
    return ((c[0] * 32 + 16.5) / 2048, (c[1] * 32 + 16.5) / 2048) if c else mb.uv(col)


def fill(m, pts, z, col):
    """A flat face looking at the camera, any outline."""
    from shapely import constrained_delaunay_triangles as cdt
    u = cell(col)
    g = Polygon(pts).buffer(0) if not hasattr(pts, "geom_type") else pts
    for t in cdt(g).geoms:
        a, b, c = list(t.exterior.coords)[:3]
        if (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]) < 0: b, c = c, b
        m.tri((*a[:2], z), (*b[:2], z), (*c[:2], z), u)


def flush(m, back, paints, z):
    """`paints` over `back`, cut into each other so every colour lies on ONE plane: the ink finds only the skyline."""
    left = back
    for g, c in reversed(paints):
        q = g.intersection(left)
        for p in getattr(q, "geoms", [q]):
            if p.geom_type == "Polygon" and p.area > .5: fill(m, p, z, c)
        left = left.difference(g)
    return left


def ridge(m, rng, x0, x1, base, lo, hi, step, z, tones, low=None):
    """Peaks along a line, each with a sunny side and a shaded side, on one plane. `low(x)` holds peaks down."""
    lit, mid, shade = tones; tops = []; x = x0; i = 0
    while x < x1:
        y = rng.uniform(lo, hi) * (1.16 if i % 3 == 1 else 1.0); y = y if low is None else min(y, low(x)); tops.append((x, y)); x += rng.uniform(*step); i += 1
    dips = [((a[0] + (b[0] - a[0]) * rng.uniform(.4, .6)), max(base, min(a[1], b[1]) - (hi - base) * rng.uniform(.3, .6))) for a, b in zip(tops, tops[1:])]
    sky = [tops[0]]
    for a, v, b in zip(tops, dips, tops[1:]): sky += [((a[0] + v[0]) / 2 + 3, (a[1] + v[1]) / 2 + rng.uniform(-3, 5)), v, ((b[0] + v[0]) / 2 - 3, (b[1] + v[1]) / 2 + rng.uniform(-5, 3)), b]
    body = Polygon(sky + [(tops[-1][0], 0), (x0, 0)]).buffer(0); paints = []
    for k, (x, y) in enumerate(tops):
        r = dips[k] if k < len(dips) else (x + 60, base); l = dips[k - 1] if k else (x - 60, base); d = y - base * .35
        bend = (x + rng.uniform(4, 14), y - d * .45); foot = (x + rng.uniform(-16, 4), y - d)
        paints.append((Polygon([(x, y + 1), (x + 90, y + 1), (r[0], r[1]), ((r[0] + foot[0]) / 2 + 12, y - d * .8), foot, bend]).buffer(0), lit))
        paints.append((Polygon([(x, y + 1), bend, ((x + l[0]) / 2, y - d * .72), (l[0] + 6, l[1] - 4), (l[0], l[1]), (l[0], y + 1)]).buffer(0), shade))
    paints = [(body, mid)] + paints
    flush(m, body, paints, z)


def bumps(rng, x0, x1, h, w):
    g = []; x = x0
    while x < x1: r = rng.uniform(*w); g.append(Polygon([(x + math.cos(math.tau * i / 14) * r, h * rng.uniform(.75, 1.1) * .5 + math.sin(math.tau * i / 14) * r * .62) for i in range(14)]).buffer(0)); x += r * rng.uniform(.8, 1.25)
    return unary_union(g + [Polygon([(x0, 0), (x1, 0), (x1, h * .55), (x0, h * .55)])]).intersection(Polygon([(x0 - 99, 0), (x1 + 99, 0), (x1 + 99, 999), (x0 - 99, 999)]))


def write(m, name):
    P = np.asarray(m.tris, float); lo, hi = P.min(0), P.max(0); out = os.path.join(mb.KIT, name + ".glb"); mb.save(m, out)
    b = open(out, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); rest = b[20 + n:]
    j["nodes"][0].update(name=name, scale=[float((hi - lo).max())] * 3, translation=[float(v) for v in (lo + hi) / 2])
    j["images"] = [{"uri": "../../palette/house_atlas.png"}]; j["samplers"] = [{"magFilter": 9728, "minFilter": 9728}]; j["textures"] = [{"sampler": 0, "source": 0}]
    j["materials"] = [{"name": "PALETTE", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 1}}]
    js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
    open(out, "wb").write(struct.pack("<III", 0x46546C67, 2, 20 + len(js) + len(rest)) + struct.pack("<II", len(js), 0x4E4F534A) + js + rest)
    print(name, len(m.tris) // 3, "triangles", lo.round(1), hi.round(1))


rng = np.random.default_rng(1224); m = mb.Mesh()
peak = lambda x: 112 if -620 < x < 40 else 999        # nothing stands up beside the Peak (it is x -516 .. -150)
ridge(m, rng, -1150, 1150, 98, 116, 142, (170, 250), -14, FAR, peak)
ridge(m, rng, -1190, 1150, 50, 66, 88, (130, 210), 0, NEAR)
flush(m, bumps(rng, -1130, 1130, 20, (26, 60)), [(bumps(rng, -1130, 1130, 20, (26, 60)).buffer(60), "5f8f7a"), (bumps(rng, -1130, 1130, 8, (20, 50)), "6c8c43")], 8)
write(m, "plaza_range_far")
# the woods: clumps and gaps, never a hedge
m = mb.Mesh()
def woods(h, w, seed):
    r = np.random.default_rng(seed); g = []; x = -236.0
    while x < 178:
        k = .25 + .75 * max(0, math.sin(x * .043 + seed) * .6 + math.sin(x * .11 + seed * 2) * .5 + .2); s = r.uniform(*w) * (.5 + .6 * k)
        g.append(Polygon([(x + math.cos(math.tau * i / 12) * s, h * k * .55 + math.sin(math.tau * i / 12) * s * .75) for i in range(12)])); x += s * r.uniform(.7, 1.2)
    return unary_union(g + [Polygon([(-240, 0), (182, 0), (182, 1.2), (-240, 1.2)])]).intersection(Polygon([(-260, 0), (200, 0), (200, 99), (-260, 99)]))
a, b, c = woods(11, (3.5, 6.5), 3), woods(6, (3, 5), 7), woods(2, (2, 4), 12); back = unary_union([a, b, c]); back = unary_union([Polygon(p.exterior) for p in getattr(back, "geoms", [back])])
flush(m, back, [(back, "577b44"), (a, "577b44"), (b, "6c8c43"), (c, "86a34e")], 0)
write(m, "plaza_woods")

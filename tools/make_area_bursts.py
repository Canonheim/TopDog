"""THE PEAK'S LOCK-IN BURSTS (Parker 12-24: "add unlocks for getting to each area in the solo mode, so like if you
get to the frog oasis, you unlock a frog burst lock in"). Bakes every piece of ui3d/common_effects/group5: the
mountain's own kit models merged to one mesh, centred and 1 m across, and the shapes the kit has not got, drawn here.
    python tools/make_area_bursts.py
Then --import. The counts, sizes and flights are group5/data.gd's, which this writes as well."""
import json, math, os, struct, sys
import numpy as np

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KIT = os.path.join(HERE, "kit", "models")
OUT = os.path.join(HERE, "ui3d", "common_effects", "group5")

# ---------------------------------------------------------------- the atlas
_map = json.load(open(os.path.join(HERE, "palette", "house_atlas_map.json"), encoding="utf8"))
CELLS = [(np.array(c["srgb"], float), ((c["col"] * 32 + 16.5) / _map["size"], (c["row"] * 32 + 16.5) / _map["size"]))
         for c in _map["cells"].values()]


def uv(hexcol):
    c = np.array([int(hexcol[i:i + 2], 16) for i in (0, 2, 4)], float)
    return min(CELLS, key=lambda k: ((k[0] - c) ** 2).sum())[1]


# ---------------------------------------------------------------- meshes: lists of (3 points, uv)
class Mesh:
    def __init__(self):
        self.tris, self.uvs, self.nrm = [], [], []

    def tri(self, a, b, c, u):
        n = np.cross(np.subtract(b, a), np.subtract(c, a)); l = np.linalg.norm(n)
        if l < 1e-12:
            return
        self.tris += [a, b, c]; self.uvs += [u] * 3; self.nrm += [n / l] * 3

    def quad(self, a, b, c, d, u):
        self.tri(a, b, c, u); self.tri(a, c, d, u)

    def add(self, other, at=(0, 0, 0), rot=0.0, scale=1.0, tilt=(0, 0)):
        cz, sz = math.cos(math.radians(rot)), math.sin(math.radians(rot))
        cx, sx = math.cos(math.radians(tilt[0])), math.sin(math.radians(tilt[0]))
        cy, sy = math.cos(math.radians(tilt[1])), math.sin(math.radians(tilt[1]))
        R = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]]) @ np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ \
            np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
        self.tris += list(np.asarray(other.tris) @ R.T * scale + np.array(at))
        self.nrm += list(np.asarray(other.nrm) @ R.T); self.uvs += other.uvs
        return self

    def plate(self, poly, z0, z1, face, side=None, bevel=0.0):
        """A flat piece: `poly` counter-clockwise in x,y, a bevelled rim so the light finds its edge."""
        from shapely.geometry import Polygon
        side = side or face
        if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(poly, poly[1:] + poly[:1])) < 0:
            poly = poly[::-1]
        uf, us = uv(face), uv(side)
        inner = poly
        if bevel:
            g = Polygon(poly).buffer(-bevel, join_style=2)
            if g.geom_type == "Polygon" and len(g.exterior.coords) - 1 == len(poly):
                q = list(g.exterior.coords)[:-1]
                if Polygon(q).exterior.is_ccw is False:
                    q.reverse()
                k = min(range(len(q)), key=lambda i: math.dist(q[i], poly[0]))
                inner = q[k:] + q[:k]
        idx = ears(inner)
        b = bevel if inner is not poly else 0.0
        for t in idx:
            a, c, d = (inner[i] for i in t)
            self.tri((*a, z1), (*c, z1), (*d, z1), uf); self.tri((*a, z0), (*d, z0), (*c, z0), uf)
        n = len(poly)
        for i in range(n):
            j = (i + 1) % n
            P, Q, p, q = poly[i], poly[j], inner[i], inner[j]
            if b:
                self.quad((*P, z1 - b), (*Q, z1 - b), (*q, z1), (*p, z1), us)
                self.quad((*p, z0), (*q, z0), (*Q, z0 + b), (*P, z0 + b), us)
            self.quad((*P, z0 + b), (*Q, z0 + b), (*Q, z1 - b), (*P, z1 - b), us)
        return self

    def turn(self, prof, cols, segs=10, squash=1.0):
        """Turned round y: prof [(r, y), ...] from the bottom up; cols one colour a band."""
        for k in range(len(prof) - 1):
            (r0, y0), (r1, y1) = prof[k], prof[k + 1]
            u = uv(cols[k % len(cols)])
            for i in range(segs):
                a, b = math.tau * i / segs, math.tau * (i + 1) / segs
                p = lambda r, y, t: (r * math.cos(t), y, -r * math.sin(t) * squash)
                self.quad(p(r0, y0, a), p(r0, y0, b), p(r1, y1, b), p(r1, y1, a), u)
        return self


def ears(p):
    """A simple counter-clockwise polygon in triangles (ear clipping)."""
    x = lambda a, b, c: (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    left, out = list(range(len(p))), []
    while len(left) > 3:
        for k in range(len(left)):
            i, j, l = left[k - 1], left[k], left[(k + 1) % len(left)]
            a, b, c = p[i], p[j], p[l]
            if x(a, b, c) <= 1e-12:
                continue
            if any(x(a, b, p[q]) >= -1e-12 and x(b, c, p[q]) >= -1e-12 and x(c, a, p[q]) >= -1e-12 for q in left if q not in (i, j, l)):
                continue
            out.append((i, j, l)); left.pop(k); break
        else:
            left.pop(0) if len(left) > 3 else None
    return out + [tuple(left)]


def circle(r, n=12, x=0, y=0, sx=1.0, sy=1.0, turn=0.0):
    return [(x + r * sx * math.cos(math.tau * i / n + turn), y + r * sy * math.sin(math.tau * i / n + turn)) for i in range(n)]


def star(r, k=0.45, n=5, turn=math.pi / 2, x=0, y=0):
    return [(x + (r if i % 2 == 0 else r * k) * math.cos(turn + math.pi * i / n), y + (r if i % 2 == 0 else r * k) * math.sin(turn + math.pi * i / n)) for i in range(2 * n)]


def from_kit(*parts):
    """The kit's own models, every node and mesh in one. parts: name, or (name, at, rot, scale)."""
    m = Mesh()
    for part in parts:
        name, at, rot, sc = part if isinstance(part, tuple) else (part, (0, 0, 0), 0, 1)
        b = open(os.path.join(KIT, name + ".glb"), "rb").read(); n = struct.unpack("<I", b[12:16])[0]
        j = json.loads(b[20:20 + n]); bin_ = b[28 + n:]
        one = Mesh()

        def acc(i):
            a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]
            dt = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}[a["componentType"]]
            w = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
            step = v.get("byteStride", 0) or np.dtype(dt).itemsize * w
            off = v.get("byteOffset", 0) + a.get("byteOffset", 0)
            raw = np.ndarray((a["count"], w), dt, bin_, off, (step, np.dtype(dt).itemsize)).astype(float)
            return raw / {5121: 255, 5123: 65535}[a["componentType"]] if a.get("normalized") else raw

        def walk(i, M):
            nd = j["nodes"][i]; A = np.eye(4)
            if "matrix" in nd:
                A = np.array(nd["matrix"], float).reshape(4, 4).T
            else:
                x, y, z, w = nd.get("rotation", (0, 0, 0, 1))
                R = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                              [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                              [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
                A[:3, :3] = R * np.array(nd.get("scale", (1, 1, 1))); A[:3, 3] = nd.get("translation", (0, 0, 0))
            M = M @ A
            if "mesh" in nd:
                for p in j["meshes"][nd["mesh"]]["primitives"]:
                    P = acc(p["attributes"]["POSITION"]) @ M[:3, :3].T + M[:3, 3]
                    N = acc(p["attributes"]["NORMAL"]) @ np.linalg.inv(M[:3, :3])
                    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
                    mt = j["materials"][p["material"]]["pbrMetallicRoughness"] if "material" in p else {}
                    if "TEXCOORD_0" in p["attributes"] and "baseColorTexture" in mt:
                        U = acc(p["attributes"]["TEXCOORD_0"])
                    else:
                        f = [int(255 * min(1, c) ** (1 / 2.2)) for c in mt.get("baseColorFactor", (1, 1, 1, 1))[:3]]
                        U = np.tile(uv("%02x%02x%02x" % tuple(f)), (len(P), 1))
                    I = acc(p["indices"]).astype(int).ravel() if "indices" in p else np.arange(len(P))
                    if np.linalg.det(M[:3, :3]) < 0:
                        I = I.reshape(-1, 3)[:, ::-1].ravel()
                    one.tris += list(P[I]); one.nrm += list(N[I]); one.uvs += [tuple(u) for u in U[I]]
            for c in nd.get("children", []):
                walk(c, M)
        for r in j["scenes"][j.get("scene", 0)]["nodes"]:
            walk(r, np.eye(4))
        m.add(one, at, rot, sc)
    return m


def save(m, path):
    P = np.asarray(m.tris, float); lo, hi = P.min(0), P.max(0)
    P = (P - (lo + hi) / 2) / (hi - lo).max()
    rows = np.hstack([P, np.asarray(m.nrm, float), np.asarray(m.uvs, float)]).astype("<f4")
    un, inv = np.unique(np.round(rows, 5), axis=0, return_inverse=True); inv = inv.ravel()
    un = un.astype("<f4"); I = inv.astype("<u2" if len(un) < 65535 else "<u4")
    data = un[:, 0:3].tobytes() + un[:, 3:6].tobytes() + un[:, 6:8].tobytes() + I.tobytes()
    while len(data) % 4:
        data += b"\0"
    n = len(un)
    j = {"asset": {"version": "2.0", "generator": "make_area_bursts"}, "scene": 0, "scenes": [{"nodes": [0]}],
         "nodes": [{"mesh": 0, "name": "Piece"}], "materials": [{"name": "PALETTE"}],
         "meshes": [{"name": "Piece", "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
         "buffers": [{"byteLength": len(data)}],
         "bufferViews": [{"buffer": 0, "byteOffset": 0, "byteLength": n * 12}, {"buffer": 0, "byteOffset": n * 12, "byteLength": n * 12},
                         {"buffer": 0, "byteOffset": n * 24, "byteLength": n * 8}, {"buffer": 0, "byteOffset": n * 32, "byteLength": len(I) * I.itemsize}],
         "accessors": [{"bufferView": 0, "componentType": 5126, "count": n, "type": "VEC3", "min": un[:, :3].min(0).tolist(), "max": un[:, :3].max(0).tolist()},
                       {"bufferView": 1, "componentType": 5126, "count": n, "type": "VEC3"}, {"bufferView": 2, "componentType": 5126, "count": n, "type": "VEC2"},
                       {"bufferView": 3, "componentType": 5123 if I.itemsize == 2 else 5125, "count": len(I), "type": "SCALAR"}]}
    js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
    body = struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(data), 0x004E4942) + data
    open(path, "wb").write(struct.pack("<III", 0x46546C67, 2, 12 + len(body)) + body)
    return len(I) // 3, n * 32 + len(I) * I.itemsize


# ---------------------------------------------------------------- the shapes the kit has not got
GOLD, GOLD_D, CREAM, RED, INK = "ffce28", "d99a1e", "f7f0dc", "e0283c", "2a2438"


def ticket(face, trim):
    w, h, r = .5, .27, .075
    p = [(-w, -h), (w, -h)] + [(w - r * math.sin(math.pi * i / 4), r * -math.cos(math.pi * i / 4)) for i in range(5)] + [(w, h), (-w, h)] + \
        [(-w + r * math.sin(math.pi * i / 4), r * math.cos(math.pi * i / 4)) for i in range(5)]
    m = Mesh().plate(p, -.025, .025, face, trim, .012)
    for s in (1, -1):
        t = Mesh().plate(star(.17), .02, .045, trim, GOLD_D, .006)
        for x in (-.33, .33):
            t.plate([(x - .02, -.17), (x + .02, -.17), (x + .02, .17), (x - .02, .17)], .02, .034, trim)
        m.add(t, tilt=(0, 0 if s > 0 else 180))
    return m


def cap():  # the conductor's
    m = Mesh().turn([(0, .0), (.34, 0), (.34, .12)], [INK, INK], 14).turn([(.34, .12), (.345, .2)], [GOLD], 14)
    m.turn([(.345, .2), (.46, .36), (.40, .42), (0, .45)], ["2f4a9e", "3b5bbf", "3b5bbf"], 14)
    m.add(Mesh().plate([(-.27, .0), (.27, .0), (.2, .17), (0, .23), (-.2, .17)], -.02, .02, INK, "3a3450", .01), (0, .02, .22), tilt=(68, 0))
    return m.add(Mesh().plate(star(.1), -.015, .02, GOLD, GOLD_D, .005), (0, .3, .42), tilt=(-32, 0))


def puff(a, b):
    m = Mesh()
    for x, y, z, r in ((0, 0, 0, .3), (.27, -.05, .05, .22), (-.27, -.04, .02, .23), (.1, .2, 0, .21), (-.13, .17, .06, .19)):
        s = Mesh().turn([(0, -r), (r * .78, -r * .6), (r, 0), (r * .74, r * .66), (0, r)], [b, b, a, a], 9)
        m.add(s, (x, y, z), rot=x * 60)
    return m


def nugget(cols, seed):
    rng = np.random.default_rng(seed); import trimesh
    s = trimesh.creation.icosphere(subdivisions=1, radius=.5)
    v = s.vertices * (1 + rng.uniform(-.24, .2, (len(s.vertices), 1))) * (1, .8, .85); m = Mesh()
    for f in s.faces:
        m.tri(*[tuple(v[i]) for i in f], uv(cols[int(rng.integers(len(cols)))]))
    return m


def gem(a, b, c):
    m = Mesh(); n = 8
    m.turn([(0, -.5), (.46, .1)], [a], n); m.turn([(.46, .1), (.3, .34)], [b], n); m.turn([(.3, .34), (0, .36)], [c], n)
    k = 0
    for i in range(0, len(m.uvs), 3):  # every other facet its neighbour's shade
        k += 1
        if k % 4 < 2:
            m.uvs[i:i + 3] = [uv(b if i < n * 3 else c)] * 3
    return m


def drop(a, b):
    return Mesh().turn([(0, -.36), (.15, -.33), (.25, -.23), (.28, -.09), (.24, .06), (.15, .22), (.06, .38), (0, .5)], [b, b, a, a, a, a, a], 10)


def bone():
    p = [(-.3, -.07), (.3, -.07)] + circle(.13, 8, .4, -.1)[5:] + circle(.13, 8, .4, -.1)[:2] + circle(.13, 8, .4, .1)[7:] + circle(.13, 8, .4, .1)[:4] + [(.3, .07), (-.3, .07)]
    p += circle(.13, 8, -.4, .1)[1:6] + circle(.13, 8, -.4, -.1)[3:8]
    return Mesh().plate(p, -.075, .075, CREAM, "d8c9a4", .03)


def fish(body, belly, fin):
    m = Mesh().plate([(-.36, .0), (-.2, -.15), (.08, -.2), (.3, -.12), (.42, .02), (.3, .16), (.06, .21), (-.2, .13)], -.08, .08, body, belly, .035)
    m.plate([(-.34, 0), (-.56, -.19), (-.49, .0), (-.56, .2)][::1], -.03, .03, fin, None, .01)
    m.plate([(-.1, .16), (.14, .19), (-.02, .34), (-.14, .3)], -.025, .025, fin, None, .008)
    for s in (0, 180):
        m.add(Mesh().plate(circle(.055, 8, .27, .05) if s == 0 else circle(.055, 8, -.27, .05), .075, .092, CREAM), tilt=(0, s))
        m.add(Mesh().plate(circle(.028, 6, .28, .05) if s == 0 else circle(.028, 6, -.28, .05), .09, .102, INK), tilt=(0, s))
    return m


def spore(a, b):
    m = Mesh().turn([(0, -.3), (.22, -.2), (.3, 0), (.22, .2), (0, .3)], [b, a, a, b], 8)
    for i in range(7):
        t = math.tau * i / 7
        m.add(Mesh().turn([(0, 0), (.045, .06), (0, .2)], [CREAM], 5), (.27 * math.cos(t), .27 * math.sin(t), 0), rot=math.degrees(t) - 90)
    return m


def coin():
    m = Mesh().plate(circle(.5, 16), -.06, .06, GOLD, GOLD_D, .03)
    for s in (0, 180):
        t = Mesh().plate(circle(.13, 10, 0, -.07, 1.15, .9), .05, .085, GOLD_D, None, .01)  # a paw print
        for x, y in ((-.2, .06), (-.075, .17), (.075, .17), (.2, .06)):
            t.plate(circle(.06, 8, x, y, .85, 1.15), .05, .085, GOLD_D, None, .008)
        m.add(t, tilt=(0, s))
    return m


def hammer():
    m = Mesh().plate([(-.045, -.5), (.045, -.5), (.05, .28), (-.05, .28)], -.045, .045, "a9683a", "7d4a2a", .015)
    h = [(-.26, .2), (-.2, .16), (.16, .16), (.3, .28), (.16, .42), (-.2, .42), (-.26, .38)]
    return m.plate(h, -.12, .12, "8b8ea0", "5d6072", .03)


def flame():
    out = [(0, -.5), (.2, -.46), (.32, -.26), (.28, -.02), (.17, .12), (.19, .3), (.06, .2), (-.02, .5), (-.14, .22), (-.24, .06), (-.31, -.18), (-.2, -.44)]
    mid = [(x * .64, (y + .5) * .62 - .47) for x, y in out]; core = [(x * .34, (y + .5) * .34 - .44) for x, y in out]
    m = Mesh().plate(out, -.05, .05, "f0402a", "c22a20", .02)
    for s in (0, 180):
        f = 1 if s == 0 else -1
        t = Mesh()
        for p, z, c in ((mid, .075, "ff9a28"), (core, .095, "ffe45a")):
            q = [(x * f, y) for x, y in p]
            t.plate(q if f > 0 else q[::-1], .045, z, c)
        m.add(t, tilt=(0, s))
    return m


def feather(a, tip):
    L = [(0.0, -.5), (.03, -.3), (.11, -.24), (.15, -.05), (.155, .16), (.1, .36), (0, .5)]
    p = L + [(-x, y) for x, y in L[-2:0:-1]]
    m = Mesh().plate(p, -.012, .012, a, None, .004)
    t = [(.143, .22), (.1, .36), (0, .5), (-.1, .36), (-.143, .22), (0, .29)]
    m.plate(t, -.018, .018, tip)
    return m.plate([(-.011, -.5), (.011, -.5), (.005, .42), (-.005, .42)], -.026, .026, CREAM)


def egg(a, spot):
    m = Mesh().turn([(0, -.42), (.24, -.34), (.34, -.12), (.31, .1), (.19, .32), (0, .43)], [a] * 5, 12)
    rng = np.random.default_rng(4)
    for i in range(0, len(m.uvs), 6):
        if rng.random() < .16:
            m.uvs[i:i + 6] = [uv(spot)] * 6
    return m


def nut():
    m = Mesh(); from_ = circle(.5, 6); hole = circle(.24, 6)
    for z, f in ((.17, 1), (-.17, -1)):
        for i in range(6):
            k = (i + 1) % 6; a, b, c, d = (*from_[i], z), (*from_[k], z), (*hole[k], z), (*hole[i], z)
            m.quad(*((a, b, c, d) if f > 0 else (d, c, b, a)), uv("a4a8b8"))
    for i in range(6):
        k = (i + 1) % 6
        m.quad((*from_[i], -.17), (*from_[k], -.17), (*from_[k], .17), (*from_[i], .17), uv("7e8296"))
        m.quad((*hole[k], -.17), (*hole[i], -.17), (*hole[i], .17), (*hole[k], .17), uv("4a4c5c"))
    return m


def flake(a, b):
    m = Mesh().plate(circle(.13, 6), -.035, .035, b, None, .01)
    for i in range(6):
        t = Mesh().plate([(.06, -.032), (.42, -.032), (.5, 0), (.42, .032), (.06, .032)], -.025, .025, a, b, .008)
        for x, l in ((.2, .15), (.32, .11)):
            for s in (1, -1):
                q = [(x, 0), (x + .05, 0), (x + .05 + l * .62, s * l), (x + l * .62, s * l + s * .012)]
                t.plate(q if s > 0 else q[::-1], -.022, .022, a)
        m.add(t, rot=60 * i)
    return m


def bolt():
    p = [(-.05, -.5), (.21, .06), (.04, .04), (.2, .5), (-.12, .5), (-.24, -.06), (-.04, -.06)]
    m = Mesh().plate(p, -.06, .06, "ffe03a", "f0a01e", .025)
    return m


def cloud():
    m = puff("6d7488", "4a5066")
    return m.add(bolt(), (0.02, -.34, .16), rot=-8, scale=.42)


def big_star(a=GOLD, b=GOLD_D):
    m = Mesh(); s = star(.5, .5)
    for f in (1, -1):
        for i in range(10):
            k = (i + 1) % 10; c = (0, 0, .15 * f)
            u = uv(a if i % 2 == 0 else b)
            m.tri((*s[i], 0), (*s[k], 0), c, u) if f > 0 else m.tri((*s[k], 0), (*s[i], 0), c, u)
    return m


def lily():
    p = [(0.02, 0)] + [(.5 * math.cos(t), .5 * math.sin(t)) for t in np.linspace(.32, math.tau - .32, 17)]
    m = Mesh().plate(p, -.03, .03, "4fae4a", "2f7d3c", .014)
    fl = Mesh()
    for k, (n, r, c) in enumerate(((7, .24, "f58ab8"), (5, .16, "fbd0e0"))):
        for i in range(n):
            q = Mesh().plate([(0, -.01), (r * .7, -.055), (r, 0), (r * .7, .055), (0, .01)], -.012, .012, c)
            fl.add(q, (0, 0, .05 + k * .03), rot=360 * i / n + k * 30, tilt=(0, -28 - 22 * k))
    fl.turn([(0, 0), (.05, .02), (0, .09)], [GOLD], 6)
    return m.add(fl, (-.1, 0, .0))


K = from_kit
# effect -> [(piece, how many (threes: a share for each third of the screen), its size in the burst, spins freely?)]
EFFECTS = {
    "all_aboard": [(ticket(GOLD, RED), 9, .30, 1), (ticket(RED, CREAM), 9, .30, 1), (K("tele_suitcase"), 9, .32, 1), (cap(), 6, .36, 0), (K("lantern_station"), 6, .30, 0), (puff(CREAM, "cfc8c0"), 9, .30, 1)],
    "mother_lode": [(K("pickaxe"), 9, .46, 1), (nugget((GOLD, GOLD_D, "ffe27a"), 3), 12, .20, 1), (nugget(("5d5468", "463f52", GOLD), 8), 9, .24, 1), (gem("2fb6e8", "7fe0ff", CREAM), 6, .24, 1), (K("lantern_mine"), 6, .32, 0), (K("minecart_blocks"), 3, .46, 0)],
    "pipe_burst": [(K("valve_wheel"), 9, .32, 1), (K("aguas_outlet_pipe"), 6, .40, 1), (drop("4fc3f0", "2a86cc"), 18, .17, 0), (fish("f58125", CREAM, "f7c04a"), 9, .34, 0), (K("float_duck"), 3, .38, 0)],
    "geode_burst": [(K("crystal_cluster_c"), 9, .40, 1), (K("gruta_bright_cluster"), 3, .44, 1), (gem("8c47c7", "c48cf0", CREAM), 12, .22, 1), (gem("ef398e", "f9a8cc", CREAM), 9, .19, 1), (K("gruta_crystal_mushroom_b"), 6, .32, 0), (K("gruta_geode_slice"), 3, .40, 1)],
    "spore_storm": [(K("mushroom_cap_s"), 9, .34, 0), (K("spore_lantern"), 6, .30, 0), (spore("99e06c", "4fae4a"), 15, .16, 1), (K("giant_snail"), 3, .46, 0), (K("jardin_pod_lamp"), 6, .28, 0), (K("spore_pod"), 9, .24, 1)],
    "temple_relics": [(K("pug_mask"), 6, .42, 0), (K("templo_jade_eye"), 9, .28, 1), (coin(), 15, .22, 1), (bone(), 9, .32, 1), (K("temple_gear_cog_b"), 6, .28, 1)],
    "hot_forge": [(hammer(), 9, .42, 1), (K("luck_horseshoe_iron"), 9, .30, 1), (flame(), 18, .30, 0), (K("anvil"), 3, .46, 0), (nugget(("ff7a28", "ffb62e", "e0402a"), 5), 9, .14, 1)],
    "cliffhanger": [(K("vulture_flying"), 3, .62, 0), (feather("4a4358", CREAM), 12, .34, 1), (feather("f7f0dc", "e0283c"), 9, .32, 1), (egg("dfe8d8", "8a9a88"), 9, .22, 1), (K("vulture_nest"), 3, .40, 0), (K("kite"), 3, .52, 0)],
    "cable_car": [(K("gondola"), 3, .56, 0), (K("pennant"), 18, .24, 1), (K("tele_guide_wheel"), 9, .28, 1), (nut(), 9, .17, 1), (K("lantern_cold"), 6, .30, 0)],
    "cold_snap": [(flake("dff4ff", "8cd0f0"), 18, .28, 1), (K("glaciar_icicle_ringed_d"), 9, .34, 1), (K("ice_axe"), 6, .42, 1), (K("glove_frozen"), 6, .28, 1), (puff("f4faff", "b8d4ea"), 9, .20, 1)],
    "storm_chaser": [(cloud(), 9, .42, 0), (bolt(), 15, .34, 1), (drop("7fb8e8", "4a7fc0"), 12, .14, 0), (K("beach_umbrella_a"), 6, .42, 0), (K("tormenta_kite"), 3, .44, 0)],
    "champions_shower": [(K("cumbre_trophy_cup"), 6, .36, 0), (K("cumbre_trophy_medal"), 9, .30, 1), (K("champion_belt"), 3, .54, 0), (big_star(), 15, .20, 1), (ticket(CREAM, RED), 6, .26, 1)],
    "frog_burst": [(K("frog_sit"), 9, .30, 0), (K("frog_cheer_tele"), 6, .42, 0), (K("frog_rain_hat"), 6, .30, 0), (K("frog_wave"), 3, .42, 0), (lily(), 12, .28, 1), (drop("4fc3f0", "2a86cc"), 9, .13, 0)],
}

if __name__ == "__main__":
    lines, reg = [], []
    for eff, rows in EFFECTS.items():
        tris = bytes_ = 0
        for i, (m, count, size, free) in enumerate(rows):
            assert count % 3 == 0, eff
            t, by = save(m, os.path.join(OUT, "models", "%s_%d.glb" % (eff, i)))
            tris += t * count; bytes_ += by
        n = sum(r[1] for r in rows)
        lines.append('\t"%s": [%s],' % (eff, ", ".join("[%d, %.2f, %s]" % (r[1], r[2], "true" if r[3] else "false") for r in rows)))
        reg.append((eff, len(rows) + 1, n, tris, bytes_))
    open(os.path.join(OUT, "data.gd"), "w", encoding="utf8", newline="\n").write(
        "extends RefCounted\n## Written by tools/make_area_bursts.py. effect -> one row a piece: [how many (threes: each third of the screen gets\n"
        "## its share), its size, does it tumble (false: it keeps its feet and only sways)].\nconst EFFECTS := {\n" + "\n".join(lines) + "\n}\n")
    for r in reg:
        print("%-18s variants+1 %2d pieces %2d tris %6d bytes %7d" % r)

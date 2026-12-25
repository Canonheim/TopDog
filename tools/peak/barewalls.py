"""THE BARE WALLS (12-24): where on the Peak a player looking round (stick and zoom) sees a stretch of wall with nothing on
it, how big it is, how deep its face lies and whose skin it is. No Godot: it draws every deco's triangles into a depth
grid by the game's own placing rules (peak.gd _deco), and takes the views from a peak_watch `looks` log (LOOKCAM lines).
    python tools/peak/barewalls.py LOG [LOG...] [--min=5] [--json=FILE] [--area=a2]"""
import json, math, os, re, struct, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import checks
ROOT = os.path.dirname(os.path.dirname(HERE)); COURSE = os.path.join(ROOT, "stages", "peak", "course")
C = 0.5
AREAS = ["st", "a0", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8", "a9", "a10", "a11"]
# big things that are something to look at, not a wall
PICTURE = "campeon|gruta_giant|floodlight|stilts|stairs|mother|stalk|root|crystal_column|_primer|statue|glacier_far|far_line"
_M = {}


def model(name):
    """A kit model's triangles (n, 3, 3) in its own metres."""
    if name in _M:
        return _M[name]
    p = os.path.join(ROOT, "kit", "models", name + ".glb"); out = None
    if os.path.exists(p):
        b = open(p, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); bin_ = b[28 + n:]; T = []

        def acc(i):
            a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]
            dt = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}[a["componentType"]]; w = {"SCALAR": 1, "VEC3": 3}[a["type"]]
            it = np.dtype(dt).itemsize
            return np.ndarray((a["count"], w), dt, bin_, v.get("byteOffset", 0) + a.get("byteOffset", 0), (v.get("byteStride", 0) or it * w, it))

        def walk(i, M):
            nd = j["nodes"][i]; M = M @ np.array(checks._mat(nd), float)
            if "mesh" in nd:
                for q in j["meshes"][nd["mesh"]]["primitives"]:
                    P = acc(q["attributes"]["POSITION"]).astype(float) @ M[:3, :3].T + M[:3, 3]
                    I = acc(q["indices"]).astype(int).ravel() if "indices" in q else np.arange(len(P))
                    T.append(P[I].reshape(-1, 3, 3))
            for c in nd.get("children", []):
                walk(c, M)
        for r in j["scenes"][j.get("scene", 0)]["nodes"]:
            walk(r, np.eye(4))
        out = np.concatenate(T) if T else None
    _M[name] = out
    return out


def placed(d):
    t = model(d["model"])
    if t is None:
        return None
    s = checks.deco_scale(d)[0]; t = t * s
    if d.get("flip"):
        t = t * (-1, 1, 1)
    if d.get("turn"):
        a = math.radians(d["turn"]); c, k = math.cos(a), math.sin(a); t = t @ np.array([[c, 0, -k], [0, 1, 0], [k, 0, c]])
    a = math.radians(d.get("rot", 0.0)); c, k = math.cos(a), math.sin(a)
    return t @ np.array([[c, k, 0], [-k, c, 0], [0, 0, 1]]) + np.array(d["at"][:3], float)


class Grid:
    def __init__(self, x0, y0, x1, y1):
        self.x0, self.y0 = x0, y0; self.w, self.h = int((x1 - x0) / C) + 1, int((y1 - y0) / C) + 1
        self.z = np.full((self.h, self.w), -99.0); self.who = np.full((self.h, self.w), -1, int); self.names = []
        self.busy = np.zeros((self.h, self.w), bool)

    def ij(self, x, y):
        return ((np.asarray(y) - self.y0) / C).astype(int), ((np.asarray(x) - self.x0) / C).astype(int)

    def splat_busy(self, P):
        i, j = self.ij(P[:, 0], P[:, 1]); k = (i >= 0) & (j >= 0) & (i < self.h) & (j < self.w); self.busy[i[k], j[k]] = True

    def line_busy(self, a, b):
        n = max(2, int(math.dist(a, b) / C * 2)); self.splat_busy(np.stack([np.linspace(a[0], b[0], n), np.linspace(a[1], b[1], n)], 1))

    def box_busy(self, r):
        i, j = self.ij(np.array([r[0], r[2]]), np.array([r[1], r[3]])); i = np.clip(np.sort(i), 0, self.h); j = np.clip(np.sort(j), 0, self.w)
        self.busy[i[0]:i[1] + 1, j[0]:j[1] + 1] = True

    def wall(self, T, name):
        lo, hi = T.min((0, 1)), T.max((0, 1))
        if hi[0] < self.x0 or hi[1] < self.y0 or lo[0] > self.x0 + self.w * C or lo[1] > self.y0 + self.h * C:
            return
        me = len(self.names); self.names.append(name)
        e1, e2 = T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]; area = e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]
        T = T[np.abs(area) > 0.02]
        for a, b, c in T:
            x = np.arange(max(0, int((min(a[0], b[0], c[0]) - self.x0) / C)), min(self.w, int((max(a[0], b[0], c[0]) - self.x0) / C) + 2))
            y = np.arange(max(0, int((min(a[1], b[1], c[1]) - self.y0) / C)), min(self.h, int((max(a[1], b[1], c[1]) - self.y0) / C) + 2))
            if not len(x) or not len(y):
                continue
            X, Y = np.meshgrid(self.x0 + (x + .5) * C, self.y0 + (y + .5) * C)
            d = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
            u = ((X - a[0]) * (c[1] - a[1]) - (Y - a[1]) * (c[0] - a[0])) / d; v = ((b[0] - a[0]) * (Y - a[1]) - (b[1] - a[1]) * (X - a[0])) / d
            z = a[2] + u * (b[2] - a[2]) + v * (c[2] - a[2]); s = self.z[y[0]:y[-1] + 1, x[0]:x[-1] + 1]
            k = (u >= -.01) & (v >= -.01) & (u + v <= 1.01) & (z > s)
            s[k] = z[k]; self.who[y[0]:y[-1] + 1, x[0]:x[-1] + 1][k] = me


def build(views, areas=AREAS, extra=()):
    x0 = min(v[0] - v[2] * 1.78 for v in views); x1 = max(v[0] + v[2] * 1.78 for v in views)
    y0 = min(v[1] - v[2] for v in views); y1 = max(v[1] + v[2] for v in views)
    g = Grid(x0, y0, x1, y1); seen = np.zeros((g.h, g.w), int)
    for cx, cy, h in views:
        i, j = g.ij(np.array([cx - h * 1.7, cx + h * 1.7]), np.array([cy - h * .95, cy + h * .95])); seen[max(0, i[0]):i[1] + 1, max(0, j[0]):j[1] + 1] += 1
    solids = []
    for a in areas:
        d = json.load(open(os.path.join(COURSE, a + ".json"), encoding="utf8"))
        for e in list(d["decos"]) + list(extra if a == areas[0] else []):
            x, y = e["at"][:2]
            if not (x0 - 60 < x < x1 + 60 and y0 - 100 < y < y1 + 60):
                continue
            T = placed(e)
            if T is None:
                if e.get("size"):
                    w, h = e["size"][:2]; g.box_busy((x - w / 2, y, x + w / 2, y + h))
                continue
            sz = T.max((0, 1)) - T.min((0, 1))
            if (e.get("skin") or (max(sz[:2]) > 14 and (sz[2] < 8 or re.search("_(mass|body)", e["model"])))) and not re.search(PICTURE, e["model"]):
                g.wall(T, e["model"])
            elif e["at"][2] > -9:
                # (a prop: its outline and everything in it are busy)
                g.splat_busy(T.reshape(-1, 3)); g.splat_busy(T.mean(1))
        for s in d["solids"]:
            p = s["pts"]; solids.append(p)
            for k in range(len(p)):
                g.line_busy(p[k], p[(k + 1) % len(p)])
        for z in d["zones"]:
            if z["type"] == "water" and z.get("rect"):
                g.box_busy(z["rect"])
        for f in d["fx"]:
            if f["type"] == "waterfall" and f.get("rect"):
                g.box_busy(f["rect"])
        for m in d["movers"]:
            for q in (m.get("pts") or []):
                g.box_busy((q[0] - 2, q[1] - 2, q[0] + 2, q[1] + 2))
            if m.get("at"):
                g.box_busy((m["at"][0] - 2.5, m["at"][1] - 2.5, m["at"][0] + 2.5, m["at"][1] + 2.5))
        for r in d["ropes"]:
            q = r.get("pts") or [r.get("a"), r.get("b")]
            if q and all(q):
                for k in range(len(q) - 1):
                    g.line_busy(q[k], q[k + 1])
        for c in d["challenges"]:
            ax, ay = (c.get("at") or c.get("anchor"))[:2]; g.box_busy((ax - 3, ay - .5, ax + 3, ay + 3.5))
    return g, seen, solids


def inside(p, poly):
    x, y = p; r = False
    for k in range(len(poly)):
        (a, b), (c, d) = poly[k], poly[k - 1]
        if (b > y) != (d > y) and x < (c - a) * (y - b) / (d - b) + a:
            r = not r
    return r


def spread(mask, limit=26):
    """Cells to the nearest True cell (a two-pass chamfer, quick enough without scipy)."""
    d = np.where(mask, 0.0, 1e3)
    for _ in range(limit):
        n = d.copy()
        n[1:] = np.minimum(n[1:], d[:-1] + 1); n[:-1] = np.minimum(n[:-1], d[1:] + 1)
        n[:, 1:] = np.minimum(n[:, 1:], d[:, :-1] + 1); n[:, :-1] = np.minimum(n[:, :-1], d[:, 1:] + 1)
        n[1:, 1:] = np.minimum(n[1:, 1:], d[:-1, :-1] + 1.414); n[:-1, :-1] = np.minimum(n[:-1, :-1], d[1:, 1:] + 1.414)
        n[1:, :-1] = np.minimum(n[1:, :-1], d[:-1, 1:] + 1.414); n[:-1, 1:] = np.minimum(n[:-1, 1:], d[1:, :-1] + 1.414)
        if (n == d).all():
            break
        d = n
    return d


def views_of(logs, area=None):
    out = []
    for f in logs:
        for l in open(f, encoding="utf8", errors="replace"):
            m = re.match(r"LOOKCAM (\S+) (\S+) centre \((\S+), (\S+)\) half-height (\S+)", l)
            if m and (area is None or m[1].split(".")[0] == area[1:]):
                out.append((float(m[3]), float(m[4]), float(m[5])))
    return out


def find(views, least=5.0, rich=(), extra=()):
    """[(x, y, radius, face z, whose skin, in a solid?, how many views see it)], the barest first."""
    g, seen, solids = build(views, extra=extra)
    ok = (seen > 0) & (g.z > -8.0); out = []
    for name in rich:
        for i, n in enumerate(g.names):
            if n == name:
                ok &= g.who != i
    busy = g.busy.copy()
    # where one wall stops and another stands behind it: nothing hangs across the step
    for ax in (0, 1):
        step = np.abs(np.diff(g.z, axis=ax)) > 0.7
        busy[tuple(slice(0, -1) if k == ax else slice(None) for k in (0, 1))] |= step
    while True:
        d = np.minimum(spread(busy) * C, 13.0); d[~ok] = 0
        i, j = np.unravel_index(np.argmax(d * (1 + .04 * np.minimum(seen, 6))), d.shape); r = float(d[i, j])
        if r < least:
            break
        x, y = g.x0 + (j + .5) * C, g.y0 + (i + .5) * C; k = max(1, int(r * .45 / C))
        patch = g.z[max(0, i - k):i + k + 1, max(0, j - k):j + k + 1]; patch = patch[patch > -90]
        out.append((round(x, 1), round(y, 1), round(r, 1), round(float(np.median(patch)), 2), round(float(patch.max()), 2), g.names[g.who[i, j]], any(inside((x, y), s) for s in solids), int(seen[i, j])))
        Y, X = np.ogrid[:g.h, :g.w]; busy |= (Y - i) ** 2 + (X - j) ** 2 <= (min(r, 6.0) * .8 / C) ** 2
        if len(out) > 80:
            break
    return out


if __name__ == "__main__":
    logs = [a for a in sys.argv[1:] if not a.startswith("--")]; opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    res = {}
    for a in ([opt["area"]] if "area" in opt else ["a%d" % i for i in range(12)]):
        v = views_of(logs, a)
        if not v:
            continue
        res[a] = find(v, float(opt.get("min", 5)))
        print(a, len(res[a]))
        for r in res[a]:
            print("  ", *r)
    if "json" in opt:
        json.dump(res, open(opt["json"], "w"))

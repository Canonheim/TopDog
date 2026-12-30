"""
WHAT STANDS IN FRONT OF THE CLIMBER: drawn pieces over open air where somebody can be.
  python tools/peak/cover_check.py a9            one area's pieces (or st)
  python tools/peak/cover_check.py all           every area's
  python tools/peak/cover_check.py a9 --z 0.5    only what is nearer than z 0.5 (--min 0.5: hide pieces under 0.5 m2)

A piece is listed where a part of it nearer than z -0.45 lies over air and not over (or within 0.3 m of) any solid. The air:
  - THE RIDES: the frogs' slide (st.py FROG_SLIDE, 2.9 m wide) and the great falls, top to bottom (x -303 .. -297, y 785 .. -45).
  - THE ROOMS: the air a climber can get to inside each area's region: every open place joined to a challenge's start or
    moves by a way at least 0.8 m wide. (The sides of the mountain are open air, so they count where a region takes them in.)
It reads the newest layout of every area (a draft in Top Dog Viewer\\drafts when that is newer) and the newest landed model:
decos and cards only (a mover or a loose body is its own look, and goes where its path says). A small prop in the play plane
is listed too, and a name with a * is trimmed by the game (cut_*), which this doesn't do. A row is a place to look; the picture decides (python "../Top Dog Viewer/view.py" --area aN --at x,y --half 6).
(12-16: a9's new rock covered the frogs' slide under the pool.)
"""
import json, math, os, re, struct, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from peaklib import FRAME, KINDS
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
CLOD = os.path.dirname(ROOT)
AREAS = ["st"] + ["a%d" % i for i in range(12)]
H = 0.25                                    # the grid, m
X0, X1, Y0, Y1 = -520.0, 40.0, -60.0, 1090.0
NX, NY = int((X1 - X0) / H), int((Y1 - Y0) / H)


def newest(*paths):
    p = [q for q in paths if os.path.exists(q)]
    return max(p, key=os.path.getmtime) if p else None


def course(a):
    p = newest(os.path.join(ROOT, "stages", "peak", "course", a + ".json"), os.path.join(CLOD, "Top Dog Viewer", "drafts", a + ".json"))
    return json.load(open(p, encoding="utf-8"))


def fill(poly, out):
    """mark the grid cells whose middle is inside a polygon"""
    p = np.asarray(poly, float)
    lo, hi = p.min(0), p.max(0)
    i0, i1 = max(0, int((lo[0] - X0) / H)), min(NX, int((hi[0] - X0) / H) + 1)
    j0, j1 = max(0, int((lo[1] - Y0) / H)), min(NY, int((hi[1] - Y0) / H) + 1)
    if i1 <= i0 or j1 <= j0:
        return
    x, y = np.meshgrid(X0 + (np.arange(i0, i1) + 0.5) * H, Y0 + (np.arange(j0, j1) + 0.5) * H)
    ins = np.zeros(x.shape, bool)
    for a in range(len(p)):
        (xa, ya), (xb, yb) = p[a], p[a - 1]
        if ya != yb:
            ins ^= ((ya > y) != (yb > y)) & (x < (xb - xa) * (y - ya) / (yb - ya) + xa)
    out[j0:j1, i0:i1] |= ins


def grow(m, n):
    """a mask n cells wider"""
    for _ in range(n):
        g = m.copy()
        g[1:] |= m[:-1]; g[:-1] |= m[1:]; g[:, 1:] |= m[:, :-1]; g[:, :-1] |= m[:, 1:]
        m = g
    return m


def joined(air, seeds):
    """the parts of a mask joined to any seed cell (runs along the rows, joined where they touch)"""
    d = np.diff(np.pad(air.astype(np.int8), ((0, 0), (1, 1))), axis=1)
    js, a = np.where(d == 1)
    _, b = np.where(d == -1)
    par = list(range(len(js)))

    def find(k):
        while par[k] != k:
            par[k] = par[par[k]]
            k = par[k]
        return k
    first = np.searchsorted(js, np.arange(air.shape[0] + 1))
    for j in range(1, air.shape[0]):
        p, pe, q, qe = first[j - 1], first[j], first[j], first[j + 1]
        while p < pe and q < qe:
            if a[p] < b[q] and a[q] < b[p]:
                par[find(p)] = find(q)
            if b[p] < b[q]:
                p += 1
            else:
                q += 1
    roots = set()
    for j, i in seeds:
        k = first[j] + np.searchsorted(a[first[j]:first[j + 1]], i, side="right") - 1
        if k >= first[j] and i < b[k]:
            roots.add(find(k))
    out = np.zeros(air.shape, bool)
    for k in range(len(js)):
        if find(k) in roots:
            out[js[k], a[k]:b[k]] = True
    return out


_models = {}


def triangles(stem):
    """a landed model's triangles, (n, 3, 3), or None"""
    if stem not in _models:
        p = newest(os.path.join(ROOT, "kit", "models", stem + ".glb"), os.path.join(CLOD, "Top Dog Kit", "models", stem + ".glb"))
        _models[stem] = _read(p) if p else None
    return _models[stem]


def _read(path):
    raw = open(path, "rb").read()
    n = struct.unpack("<I", raw[12:16])[0]
    j, o, out = json.loads(raw[20:20 + n]), 28 + n, []

    def acc(i):
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        t = np.dtype({5126: "<f4", 5125: "<u4", 5123: "<u2", 5121: "u1"}[a["componentType"]])
        k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        at, step = o + v.get("byteOffset", 0) + a.get("byteOffset", 0), v.get("byteStride") or k * t.itemsize
        return np.ndarray((a["count"], k), t, raw, at, (step, t.itemsize))

    def local(nd):
        if "matrix" in nd:
            return np.array(nd["matrix"], float).reshape(4, 4).T
        x, y, z, w = nd.get("rotation", [0, 0, 0, 1])
        m = np.eye(4)
        m[:3, :3] = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                              [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) * np.array(nd.get("scale", [1, 1, 1]))
        m[:3, 3] = nd.get("translation", [0, 0, 0])
        return m

    def walk(i, m):
        nd = j["nodes"][i]
        m = m @ local(nd)
        for p in j["meshes"][nd["mesh"]]["primitives"] if "mesh" in nd else []:
            v = acc(p["attributes"]["POSITION"]) @ m[:3, :3].T + m[:3, 3]
            t = acc(p["indices"]).reshape(-1, 3) if "indices" in p else np.arange(len(v)).reshape(-1, 3)
            out.append(v[t])
        for c in nd.get("children", []):
            walk(c, m)
    for i in j["scenes"][j.get("scene", 0)]["nodes"]:
        walk(i, np.eye(4))
    return np.concatenate(out) if out else None


def drawn(c, zmin):
    """{what: the grid cells an area's decos and cards cover nearer than zmin}"""
    out = {}
    for d in c.get("decos", []):
        z, flip, skin = d["at"][2], d.get("flip"), d.get("skin")
        t = triangles(d["model"])
        if t is None:
            continue
        s = d.get("scale", 1.0)
        if d.get("size") and not skin:      # (peak.gd _deco: a model far from the drawn size is scaled to it)
            w, h = np.ptp(t[..., 0]), np.ptp(t[..., 1])
            r = d["size"][0] / max(w, 0.01) if d["size"][0] > d["size"][1] * 2 else d["size"][1] / max(h, 0.01)
            s *= r if r > 1.3 or r < 0.75 else 1.0
        t = t * s * ((-1, 1, 1) if flip else (1, 1, 1))
        turn, rot = math.radians(d.get("turn", 0.0)), math.radians(d.get("rot", 0.0))
        x, y, zz = t[..., 0] * math.cos(turn) + t[..., 2] * math.sin(turn), t[..., 1], t[..., 2] * math.cos(turn) - t[..., 0] * math.sin(turn) + z
        x, y = x * math.cos(rot) - y * math.sin(rot) + d["at"][0], x * math.sin(rot) + y * math.cos(rot) + d["at"][1]
        flat = abs((x[:, 1] - x[:, 0]) * (y[:, 2] - y[:, 0]) - (x[:, 2] - x[:, 0]) * (y[:, 1] - y[:, 0])) > 0.004
        for k in np.where((zz.max(1) > zmin) & flat)[0]:
            fill(np.stack([x[k], y[k]], 1), out.setdefault(d["model"] + ("*" if any(q.startswith("cut_") for q in d) else ""), np.zeros((NY, NX), bool)))
    for k in c.get("cards", []):
        if float(k["z"]) > zmin:
            fill(k["pts"], out.setdefault("a card at z %s" % k["z"], np.zeros((NY, NX), bool)))
    return out


def places(m, most=4):
    """the biggest clumps of a mask, by 6 m squares: x0..x1, y0..y1 (m2)"""
    js, is_ = np.where(m)
    cl = {}
    for x, y in zip(X0 + (is_ + 0.5) * H, Y0 + (js + 0.5) * H):
        cl.setdefault((x // 6, y // 6), []).append((x, y))
    return "; ".join("%.1f..%.1f, %.1f..%.1f (%.1f)" % (min(p[0] for p in q), max(p[0] for p in q), min(p[1] for p in q), max(p[1] for p in q), len(q) * H * H)
                     for q in sorted(cl.values(), key=len, reverse=True)[:most])


def main():
    av = sys.argv[1:]
    opt = lambda n, d: float(av[av.index(n) + 1]) if n in av else d
    zmin, least = opt("--z", -0.45), opt("--min", 0.5)
    want = [a for a in av if a in AREAS] or (AREAS if "all" in av else sys.exit(__doc__))
    cs = {a: course(a) for a in AREAS}
    solid, region, seeds = np.zeros((NY, NX), bool), np.zeros((NY, NX), bool), []
    for a, c in cs.items():
        for s in c.get("solids", []):
            if not s.get("ghost") and s["kind"] != "void":
                fill(s["pts"], solid)
        if a != "st":
            x0, y0, x1, y1 = FRAME[a][1]
            fill([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], region)
            for ch in c.get("challenges", []):
                for p in [ch["anchor"]] + [q for m in ch.get("moves", []) for q in m[1:3] if isinstance(q, list)]:
                    seeds.append((p[0], p[1] + 0.9))
    line = eval(re.search(r"^FROG_SLIDE = (\[.*?\])\n", open(os.path.join(HERE, "areas", "st.py"), encoding="utf-8").read(), re.S | re.M).group(1))
    rides = np.zeros((NY, NX), bool)
    for p, q in zip(line, line[1:]):
        L = math.dist(p, q)
        nx, ny = -(q[1] - p[1]) / L * 1.45, (q[0] - p[0]) / L * 1.45
        fill([(p[0] + nx, p[1] + ny), (q[0] + nx, q[1] + ny), (q[0] - nx, q[1] - ny), (p[0] - nx, p[1] - ny)], rides)
    fill([(-303, -45), (-297, -45), (-297, 785.4), (-303, 785.4)], rides)
    body = region & ~grow(solid, 1)                                          # (0.4 m clear of any solid: a body's way)
    cell = [(int((y - Y0) / H), int((x - X0) / H)) for x, y in seeds]
    near = [(j + dj, i + di) for j, i in cell for dj in range(-4, 5, 2) for di in range(-4, 5, 2) if 0 <= j + dj < NY and 0 <= i + di < NX]
    rooms = grow(joined(body, near), 1) & ~grow(solid, 1)
    rides &= ~grow(solid, 1)
    for a in want:
        rows = []
        for m, cov in drawn(cs[a], zmin).items():
            for what, air in (("RIDE", rides), ("room", rooms & ~rides)):
                hit = cov & air
                n = hit.sum() * H * H
                if n >= (0.2 if what == "RIDE" else least):
                    rows.append((what != "RIDE", -n, "  %s %-30s %7.1f m2 at %s" % (what, m, n, places(hit))))
        print("%s: %d pieces in front of z %.2f over open air (%d over a ride)" % (a, len(rows), zmin, sum(1 for r in rows if not r[0])))
        print("\n".join(r[2] for r in sorted(rows)), end="\n" if rows else "")


if __name__ == "__main__":
    main()

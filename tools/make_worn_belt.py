"""THE CHAMPION'S BELT, WORN (Parker 12-24: "make it so in the customizations screen, if you have beaten the peak, you
can equip the belt to a climber, which is just a cosmetic"). The summit's own champion_belt, bent round the new
climber's waist, with a strap to close it behind. Model space of models/character_cufinalt.glb (it faces -z).
    python tools/make_worn_belt.py   -> models/champion_belt_worn.glb"""
import math, os, sys
import numpy as np, trimesh
from shapely.geometry import MultiPoint
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_area_bursts as mb

Y, SCALE, CLEAR = 1.0, 0.37, 0.010     # the waist, the medal's size, the gap over the body
STRAP_H, STRAP_T = 0.058, 0.016        # the strap's half height and thickness

body = trimesh.load(os.path.join(mb.HERE, "models", "character_cufinalt.glb"))
pts = []
for n in ("Pelvis", "Navel"):
    T, g = body.graph[n]; m = body.geometry[g].copy(); m.apply_transform(T)
    for y in np.linspace(Y - STRAP_H, Y + STRAP_H, 7):
        s = trimesh.intersections.mesh_plane(m, (0, 1, 0), (0, y, 0))
        pts += [(p[0], p[2]) for p in s.reshape(-1, 3)]
ring = MultiPoint(pts).convex_hull.buffer(CLEAR + .03).buffer(-.03)
xy = np.array(ring.exterior.coords)[:-1]
if not ring.exterior.is_ccw:
    xy = xy[::-1]
# start at the front's middle (x 0, the lowest z) and go toward +x
xy = np.vstack([xy, xy[:1]])
L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(xy, axis=0), axis=1))]); total = L[-1]
dense = np.stack([np.interp(np.linspace(0, total, 721)[:-1], L, xy[:, i]) for i in (0, 1)], 1)
k = np.arange(-24, 25); w = np.exp(-(k / 11.0) ** 2); w /= w.sum()
dense = np.stack([np.convolve(np.concatenate([dense[-24:, i], dense[:, i], dense[:24, i]]), w, "valid") for i in (0, 1)], 1)
i0 = min(range(720), key=lambda i: abs(dense[i, 0]) + (9 if dense[i, 1] > dense[:, 1].mean() else 0))
dense = np.roll(dense, -i0, axis=0); nxt = np.roll(dense, -1, axis=0)
tan = nxt - dense; seg = np.linalg.norm(tan, axis=1); tan /= seg[:, None]; total = seg.sum(); at = np.concatenate([[0], np.cumsum(seg)])[:-1]
nrm = np.stack([tan[:, 1], -tan[:, 0]], 1)
print("round the waist %.3f m; front z %.3f, back z %.3f, half width %.3f" % (total, dense[0, 1], dense[:, 1].max(), dense[:, 0].max()))


def wrap(p):
    """(along the belt from its middle, up, out) onto the waist."""
    s = (p[0] % total) / total * 720; i = int(s) % 720; f = s - int(s); j = (i + 1) % 720
    a = dense[i] * (1 - f) + dense[j] * f; n = nrm[i] * (1 - f) + nrm[j] * f; n /= np.linalg.norm(n)
    q = a + n * p[2]
    return (q[0], Y + p[1], q[1])


out = mb.Mesh()


def lay(tri, u, depth=0):
    """A triangle bent onto the waist, cut finer where it is long."""
    e = [math.dist(tri[i][:2], tri[(i + 1) % 3][:2]) for i in range(3)]; i = int(np.argmax([abs(tri[i][0] - tri[(i + 1) % 3][0]) for i in range(3)]))
    if depth < 6 and abs(tri[i][0] - tri[(i + 1) % 3][0]) > .035:
        a, b, c = tri[i], tri[(i + 1) % 3], tri[(i + 2) % 3]; m = tuple((np.array(a) + np.array(b)) / 2)
        lay((a, m, c), u, depth + 1); lay((m, b, c), u, depth + 1); return
    a, b, c = (wrap(p) for p in tri)
    out.tri(a, b, c, u)


src = mb.from_kit("champion_belt"); P = np.asarray(src.tris)
mid = (P.min(0) + P.max(0)) / 2; back = P[:, 2].min()
P = (P - (mid[0], mid[1], back)) * (SCALE, SCALE, SCALE * .8)
for i in range(0, len(P), 3):
    # the model faces +z and its x runs right seen from the front; on him the front is -z, so along runs the other way
    lay([(-P[i + q][0], P[i + q][1], P[i + q][2] + .004) for q in (0, 1, 2)], src.uvs[i])
end = P[:, 0].max() - .02
# the strap behind: red with gold edges, and a gold buckle in the middle of his back
rows = [(-STRAP_H, -STRAP_H + .013, "ffce28"), (-STRAP_H + .013, STRAP_H - .013, "c8233a"), (STRAP_H - .013, STRAP_H, "ffce28")]
n = 26
for i in range(n):
    x0, x1 = end + (total - 2 * end) * i / n, end + (total - 2 * end) * (i + 1) / n
    for y0, y1, c in rows:
        t = STRAP_T + (.004 if c == "ffce28" else 0); u = mb.uv(c)
        a, b, d, e = (x0, y0, t), (x1, y0, t), (x1, y1, t), (x0, y1, t)
        for tri in ((a, d, b), (a, e, d)):
            out.tri(*(wrap(p) for p in tri), u)
        a, b, d, e = ((p[0], p[1], 0) for p in (a, b, d, e))
        for tri in ((a, b, d), (a, d, e)):
            out.tri(*(wrap(p) for p in tri), u)
    for y, flip in ((-STRAP_H, 1), (STRAP_H, 0)):
        q = [wrap(p) for p in ((x0, y, 0), (x1, y, 0), (x1, y, STRAP_T + .004), (x0, y, STRAP_T + .004))]
        out.quad(*(q if flip else q[::-1]), mb.uv("d99a1e"))
buckle = mb.Mesh().plate([(-.055, -.075), (.055, -.075), (.055, .075), (-.055, .075)], .012, .034, "ffce28", "d99a1e", .008)
buckle.plate(mb.star(.042), .03, .042, "c8233a", None, .004)
B = np.asarray(buckle.tris)
for i in range(0, len(B), 3):
    lay([(total / 2 - B[i + q][0], B[i + q][1], B[i + q][2]) for q in (0, 1, 2)], buckle.uvs[i])


def save_in_place(m, path):
    keep = np.asarray(m.tris, float); lo, hi = keep.min(0), keep.max(0)
    t = mb.save(m, path)          # (mb.save centres and scales: put it back in the node)
    import json, struct
    b = open(path, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); rest = b[20 + n:]
    s = float((hi - lo).max()); j["nodes"][0].update(name="ChampionBelt", scale=[s] * 3, translation=[float(v) for v in (lo + hi) / 2])
    js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
    open(path, "wb").write(struct.pack("<III", 0x46546C67, 2, 20 + len(js) + len(rest)) + struct.pack("<II", len(js), 0x4E4F534A) + js + rest)
    return t


# facing: every triangle's normal must point away from the waist's middle on the outside faces
c = np.array([dense[:, 0].mean(), Y, dense[:, 1].mean()]); T = np.asarray(out.tris).reshape(-1, 3, 3); N = np.asarray(out.nrm)[::3]
print("triangles", save_in_place(out, os.path.join(mb.HERE, "models", "champion_belt_worn.glb")), "facing out", round(float(((T.mean(1) - c) * N).sum(1).__gt__(0).mean()), 2))

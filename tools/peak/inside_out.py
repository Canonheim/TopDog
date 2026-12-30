"""Kit models that face away from the camera (12-16: jardin_well_back was modelled inside out, so nothing of it was ever drawn).

    python tools/peak/inside_out.py [stem ...]      every model any layout uses (drafts first), or just these

The game draws a face from its front only. Looking straight at a model along z, as it is placed (its `turn` with it), each spot of
its silhouette should show a face that points at the camera. Where the NEAREST face points away, the spot is drawn with whatever
lies behind it: a hole, or the model's own inside. `seen` is the share of the silhouette whose nearest face points at the camera:
1.00 for a sound model, 0.00 for one inside out. Listed: every model under SEEN, the worst first, with where it stands.
(Read-only. Thin edge-on faces are left out. An open shell seen from its open side is listed too: look at it in the viewer.)
"""
import json, math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sweeps  # noqa: E402

SEEN = 0.80     # (a model with less of its silhouette facing the camera is listed)
CELLS = 90      # spots along the silhouette's longer side
EDGE_ON = 0.05  # a face turned further away than this from the camera's line counts as edge on


def seen(T, turn=0.0):
    """(the share of the silhouette whose nearest face looks at the camera, that share's m2, the whole silhouette's m2)"""
    T = T.astype(np.float64)
    if turn:
        a = math.radians(turn)
        T = T @ np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]]).T
    N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    L = np.linalg.norm(N, axis=1)
    ok = L > 1e-12
    T, N, L = T[ok], N[ok], L[ok]
    nz = N[:, 2] / L
    ok = np.abs(nz) > EDGE_ON
    T, nz = T[ok], nz[ok]
    if not len(T):
        return 1.0, 0.0, 0.0
    lo, hi = T[:, :, :2].min((0, 1)), T[:, :, :2].max((0, 1))
    G = max(float((hi - lo).max()) / CELLS, 1e-4)
    W, H = int((hi[0] - lo[0]) / G) + 2, int((hi[1] - lo[1]) / G) + 2
    z = np.full(W * H, -np.inf)
    front = np.zeros(W * H, bool)
    for t, n in zip(T, nz):  # each face on the grid's own points
        x0, y0 = np.floor((t[:, :2].min(0) - lo) / G).astype(int)
        x1, y1 = np.ceil((t[:, :2].max(0) - lo) / G).astype(int)
        X, Y = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        px, py = lo[0] + (X + 0.5) * G, lo[1] + (Y + 0.5) * G
        a, b, c = t
        d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(d) < 1e-14:
            continue
        u = ((px - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (py - a[1])) / d
        v = ((b[0] - a[0]) * (py - a[1]) - (px - a[0]) * (b[1] - a[1])) / d
        m = (u >= 0) & (v >= 0) & (u + v <= 1) & (X < W) & (Y < H)
        if not m.any():
            continue
        k = (Y[m] * W + X[m])
        zz = a[2] + u[m] * (b[2] - a[2]) + v[m] * (c[2] - a[2])
        # (a hair of favour to the faces that look at the camera: a two-sided card has both in one plane)
        zz = zz + (1e-5 if n > 0 else 0.0)
        near = zz > z[k]
        z[k[near]], front[k[near]] = zz[near], n > 0
    hit = z > -np.inf
    if not hit.any():
        return 1.0, 0.0, 0.0
    return float(front[hit].mean()), float(front[hit].sum() * G * G), float(hit.sum() * G * G)


def used():
    """{(model, turn): [where, ...]} over every layout, drafts first"""
    out = {}
    for aid in sweeps.AREAS + ["st"]:
        c = json.load(open(sweeps.newest(aid), encoding="utf-8"))
        for key in ("decos", "movers", "bodies", "critters", "discs", "boards", "zones"):
            for d in c.get(key, []):
                if not isinstance(d, dict) or not d.get("model"):
                    continue
                at = d.get("at") or d.get("a") or [0, 0]
                out.setdefault((str(d["model"]), float(d.get("turn", 0.0) or 0.0)), []).append("%s %s (%.1f, %.1f)" % (aid, key[:-1], at[0], at[1]))
    return out


def main(args):
    if sweeps.KIT not in sweeps.MODEL_DIRS:
        sweeps.MODEL_DIRS.append(sweeps.KIT)
    U = used()
    if args:
        U = {k: v for k, v in U.items() if k[0] in args} | {(a, 0.0): ["not placed"] for a in args if not any(k[0] == a for k in U)}
    rows, missing = [], []
    for (name, turn), where in sorted(U.items()):
        T = sweeps.model_tris(name)
        if T is None:
            missing.append(name)
            continue
        s, a, whole = seen(T, turn)
        if s < SEEN or args:
            rows.append((s, name, turn, a, whole, where))
        sweeps._tris.pop(name, None)
        sweeps._glb.pop(name, None)
    for s, name, turn, a, whole, where in sorted(rows):
        print("%.2f  %s%s  %.1f of %.1f m2 faces the camera; %d placed: %s" % (s, name, " turned %g" % turn if turn else "", a, whole, len(where), "; ".join(where[:3])))
    print("INSIDE OUT %d under %.2f of %d models as placed; not landed: %s" % (sum(r[0] < SEEN for r in rows), SEEN, len(U), ", ".join(sorted(set(missing))) or "none"))


if __name__ == "__main__":
    main(sys.argv[1:])

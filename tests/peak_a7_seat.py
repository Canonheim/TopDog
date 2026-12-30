"""THE a7 REMAKE'S SEAT FINDER (12-09, step 4): where a prop stands on the landed rock.

  python tests/peak_a7_seat.py x z [x z ...]           the rock's top under each (x, z), cast down from y 700
  python tests/peak_a7_seat.py --at x y z [...]         the rock's top under (x, z) at or below y (for a ledge under a roof)
  python tests/peak_a7_seat.py --wall x y z_from        the rock's face behind (x, y), cast back from z_from (for a wall-hung prop)

Loads every landed a7 rock model (a7_dress.REMAKE_SKINS) at its origin, in course metres (x east, y up, z toward the camera).
Reads only; writes nothing. The dress's placements in step 4 come from its answers (each one noted where it is used).
"""
import os
import sys

import numpy as np
import trimesh

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "peak", "areas"))
import a7_dress  # noqa: E402

_MESH = None


def mesh():
    global _MESH
    if _MESH is None:
        parts = []
        for stem, x, y, _size in a7_dress.REMAKE_SKINS:
            sc = trimesh.load(os.path.join(ROOT, "..", "Top Dog Kit", "models", stem + ".glb"), force="scene")
            m = sc.dump(concatenate=True) if hasattr(sc, "dump") else sc
            m = m.copy()
            m.apply_translation([x, y, 0.0])
            parts.append(m)
        _MESH = trimesh.util.concatenate(parts)
    return _MESH


def _hits(o, d):
    """Distances along the ray o + t d (t > 0) to every triangle it crosses (Moller-Trumbore, numpy; no rtree here)."""
    tri = mesh().triangles
    v0, v1, v2 = tri[:, 0], tri[:, 1], tri[:, 2]
    e1, e2 = v1 - v0, v2 - v0
    d = np.asarray(d, float)
    o = np.asarray(o, float)
    p = np.cross(d, e2)
    det = (e1 * p).sum(1)
    ok = np.abs(det) > 1e-12
    inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
    tv = o - v0
    u = (tv * p).sum(1) * inv
    q = np.cross(tv, e1)
    v = (q * d).sum(1) * inv
    t = (q * e2).sum(1) * inv
    m = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-6)
    return np.sort(t[m])


def top_under(x, z, y_from=700.0):
    t = _hits((x, y_from, z), (0.0, -1.0, 0.0))
    return round(y_from - float(t[0]), 3) if len(t) else None


def wall_behind(x, y, z_from):
    t = _hits((x, y, z_from), (0.0, 0.0, -1.0))
    return round(z_from - float(t[0]), 3) if len(t) else None


if __name__ == "__main__":
    a = sys.argv[1:]
    if a and a[0] == "--at":
        v = list(map(float, a[1:]))
        for i in range(0, len(v), 3):
            print("top under (%.2f, z %.2f) below %.2f: %s" % (v[i], v[i + 2], v[i + 1], top_under(v[i], v[i + 2], v[i + 1])))
    elif a and a[0] == "--wall":
        v = list(map(float, a[1:]))
        for i in range(0, len(v), 3):
            print("wall behind (%.2f, %.2f) from z %.2f: %s" % (v[i], v[i + 1], v[i + 2], wall_behind(v[i], v[i + 1], v[i + 2])))
    else:
        v = list(map(float, a))
        for i in range(0, len(v), 2):
            print("top under (%.2f, z %.2f): %s" % (v[i], v[i + 1], top_under(v[i], v[i + 1])))

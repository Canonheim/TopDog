"""Pocket sweep (note 277): find narrow dead-end slots in each area's still solids (and movers at home) where a
climber's head or chest (0.34 / 0.56 m) could wedge. Rasterises at 5 cm. A candidate is a slot 0.15..0.55 m wide
running at least 0.5 m into solid with its far end closed (vertical slots: a closed bottom; horizontal: a closed end).
Reports each with its wall kinds and whether those walls give grip (slick walls = no way out).
Ghost solids (background, z behind the play plane) are skipped; movers are taken at home, hidden ones skipped.
It finds candidates, not verdicts: read each one in its area file (most are sealed or unreachable).
  python tools/peak/pocket_sweep.py"""
import json, math, os, sys
import numpy as np
from shapely.geometry import Polygon
from shapely.ops import unary_union
from shapely import affinity

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
C = os.path.join(ROOT, "stages", "peak", "course")
meta = json.load(open(os.path.join(C, "_meta.json")))
GRIP = {k: bool(v.get("grip")) for k, v in meta["kinds"].items()}
R = 0.05
MINW, MAXW, MIND = 0.15, 0.55, 0.5


def polys(a):
    out = []
    for s in a.get("solids", []):
        if s.get("ghost"):
            continue
        try:
            out.append((Polygon(s["pts"]).buffer(0), s["kind"]))
        except Exception:
            pass
    for m in a.get("movers", []):
        if m.get("hidden"):
            continue
        ax, ay = m["at"]
        for sh in m.get("shapes", []):
            try:
                out.append((affinity.translate(Polygon(sh["pts"]).buffer(0), ax, ay), sh["kind"]))
            except Exception:
                pass
    return out


def sweep(path):
    a = json.load(open(path))
    ps = [(p, k) for p, k in polys(a) if not p.is_empty]
    if not ps:
        return []
    (x0, y0, x1, y1) = a["region"] if "region" in a and len(a["region"]) == 4 else unary_union([p for p, _ in ps]).bounds
    x0, y0, x1, y1 = min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)
    nx, ny = int((x1 - x0) / R) + 1, int((y1 - y0) / R) + 1
    grid = np.zeros((ny, nx), dtype=np.int16)  # 0 empty, else kind index+1
    kinds = sorted(GRIP)
    from shapely import prepared
    from shapely.geometry import Point
    import shapely
    xs = x0 + (np.arange(nx) + 0.5) * R
    ys = y0 + (np.arange(ny) + 0.5) * R
    XX, YY = np.meshgrid(xs, ys)
    for p, k in ps:
        bx0, by0, bx1, by1 = p.bounds
        i0, i1 = max(0, int((bx0 - x0) / R)), min(nx, int((bx1 - x0) / R) + 2)
        j0, j1 = max(0, int((by0 - y0) / R)), min(ny, int((by1 - y0) / R) + 2)
        if i0 >= i1 or j0 >= j1:
            continue
        sub = shapely.contains_xy(p, XX[j0:j1, i0:i1], YY[j0:j1, i0:i1])
        g = grid[j0:j1, i0:i1]
        g[sub] = kinds.index(k) + 1 if k in kinds else 1
    solid = grid > 0
    found = []
    # vertical slots: in each row, empty runs of width MINW..MAXW bounded by solid both sides
    for axis in (0, 1):
        S = solid if axis == 0 else solid.T
        G = grid if axis == 0 else grid.T
        rows, cols = S.shape
        narrow = np.zeros_like(S)
        for r in range(rows):
            row = S[r]
            c = 0
            while c < cols:
                if row[c]:
                    c += 1
                    continue
                e = c
                while e < cols and not row[e]:
                    e += 1
                w = (e - c) * R
                if c > 0 and e < cols and MINW <= w <= MAXW:
                    narrow[r, c:e] = True
                c = e
        # stack: a slot is narrow cells continuing over >= MIND along the other axis, closed at one end by solid
        seen = np.zeros_like(S)
        for r in range(rows):
            for c in range(cols):
                if not narrow[r, c] or seen[r, c]:
                    continue
                # flood the narrow region
                stack, cells = [(r, c)], []
                seen[r, c] = True
                while stack:
                    rr, cc = stack.pop()
                    cells.append((rr, cc))
                    for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        r2, c2 = rr + dr, cc + dc
                        if 0 <= r2 < rows and 0 <= c2 < cols and narrow[r2, c2] and not seen[r2, c2]:
                            seen[r2, c2] = True
                            stack.append((r2, c2))
                rs = [x for x, _ in cells]
                depth = (max(rs) - min(rs) + 1) * R
                if depth < MIND:
                    continue
                # closed end: at the low-r end (bottom for vertical / west for horizontal) or the high end, every
                # cell of the end row has solid beyond it
                def closed(rend, step):
                    end = [cc for rr, cc in cells if rr == rend]
                    r2 = rend + step
                    if not (0 <= r2 < rows):
                        return False
                    return all(S[r2, cc] for cc in end)
                lo, hi = min(rs), max(rs)
                ends = []
                if closed(lo, -1):
                    ends.append("low")
                if closed(hi, 1):
                    ends.append("high")
                if not ends:
                    continue
                # wall kinds: the solids beside the slot
                wk = set()
                for rr, cc in cells:
                    for dc in (-1, 1):
                        c2 = cc + dc
                        if 0 <= c2 < cols and G[rr, c2]:
                            wk.add(kinds[G[rr, c2] - 1])
                ws = [sum(1 for x, _ in cells if x == rr) * R for rr in range(lo, hi + 1)]
                cx = np.mean([cc for _, cc in cells]); cy = np.mean([rr for rr, _ in cells])
                if axis == 0:
                    X, Y = x0 + (cx + 0.5) * R, y0 + (cy + 0.5) * R
                    kind = "vertical slot (closed %s)" % ("bottom" if "low" in ends else "top")
                    if ends == ["high"]:
                        continue  # open below: you fall out of it
                else:
                    X, Y = x0 + (cy + 0.5) * R, y0 + (cx + 0.5) * R
                    kind = "horizontal slot (closed %s)" % ("/".join("west" if e == "low" else "east" for e in ends))
                found.append({"at": (round(X, 2), round(Y, 2)), "type": kind, "depth": round(depth, 2),
                              "width": (round(min(ws), 2), round(max(ws), 2)), "walls": sorted(wk),
                              "grippy": any(GRIP.get(k, False) for k in wk)})
    return found


for f in sorted(os.listdir(C)):
    if not f.endswith(".json") or f.startswith("_"):
        continue
    res = sweep(os.path.join(C, f))
    print("== %s: %d" % (f, len(res)))
    for r in sorted(res, key=lambda r: (r["grippy"], -r["depth"])):
        print("  %-38s at %-18s depth %.2f width %s walls %s%s" % (r["type"], r["at"], r["depth"], r["width"],
              ",".join(r["walls"]), "" if r["grippy"] else "  ** SLICK: no way out by grip"))

"""THE LOOK-AROUND SWEEP (note 245, step 5; Parker 12-09: "make sure the new art passes from now on keep the bigger camera
move in mind"). What the player can see past each fixed camera: hold-to-zoom pulls back to the zone's drawn frame or twice
the close view, and the stick slides the view up to PEAK_LOOK_REACH (0.85) of the way to the screen's edge, together.
For every camera zone (and every challenge with none) it takes the close frame and that whole reach over the zone's rect,
and lists, for the ring between them:
  - VOID: 1 m cells that nothing covers at any depth (no solid, no deco's box, no card), from every area at once
    (the neighbours show too). Clumps are listed by their middle.
  - EDGE: cards whose outline passes through the ring (a card's edge read against the void).
  - STANDIN: decos whose model is not in kit/models (drawn as grey stand-ins).
It ranks areas by the ring's void and edges. It finds candidates for the frames to judge, not verdicts.
  python tools/peak/look_sweep.py [aN ...]        (writes docs/peak/rating/LOOK_SWEEP.md too)
Numbers from game/main.gd (_peak_camera): close half capped at 5.5 (a zone's `close` overrides), wide = max(drawn, 2x),
the climber's middle a little under the screen's middle; 16:9."""
import json, math, os, sys
import numpy as np
import shapely
import shapely.affinity
from shapely.geometry import Polygon, box
from shapely.ops import unary_union

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
C = os.path.join(ROOT, "stages", "peak", "course")
KIT = os.path.join(ROOT, "kit", "models")
ASPECT = 16.0 / 9.0
CAP, REACH, DEFAULT_HALF = 5.5, 0.85, 4.2
CELL = 1.0


def load():
    out = {}
    for f in sorted(os.listdir(C)):
        if f.endswith(".json") and not f.startswith("_"):
            out[f[:-5]] = json.load(open(os.path.join(C, f)))
    return out


def cover_shapes(areas):
    """Everything that draws, at any depth: solids (ghost too: they draw), movers at home, decos' boxes, cards."""
    shp = []
    for a in areas.values():
        for s in a.get("solids", []):
            try:
                shp.append(Polygon(s["pts"]).buffer(0))
            except Exception:
                pass
        for m in a.get("movers", []):
            ax, ay = m["at"]
            for sh in m.get("shapes", []):
                try:
                    shp.append(shapely.affinity.translate(Polygon(sh["pts"]).buffer(0), ax, ay))
                except Exception:
                    pass
        for d in a.get("decos", []):
            if "size" not in d:
                continue
            x, y = d["at"][0], d["at"][1]
            w, h = float(d["size"][0]) * float(d.get("scale", 1.0)), float(d["size"][1]) * float(d.get("scale", 1.0))
            shp.append(box(x - w / 2, y, x + w / 2, y + h))
        for c in a.get("cards", []):
            try:
                shp.append(Polygon(c["pts"]).buffer(0))
            except Exception:
                pass
    return unary_union([s for s in shp if not s.is_empty])


def frames(a):
    """(rect, close half, wide half, bias) for each camera zone, and each challenge outside every zone."""
    fr = []
    for c in a.get("cams", []):
        r = c["rect"]
        half = float(c["half_h"])
        cap = float(c.get("close", 0.0)) or CAP
        close = min(half, cap)
        wide = max(half, close * 2.0)
        fr.append(((min(r[0], r[2]), min(r[1], r[3]), max(r[0], r[2]), max(r[1], r[3])), close, wide, tuple(c.get("bias", (0, 0))),
                   "cam %s" % [round(v, 1) for v in r]))
    for ch in a.get("challenges", []):
        x, y = ch["anchor"]
        if any(r[0] <= x <= r[2] and r[1] <= y <= r[3] for r, *_ in fr):
            continue
        fr.append(((x - 2, y - 1, x + 2, y + 3), DEFAULT_HALF, DEFAULT_HALF * 2, (0, 0), "challenge %s" % ch["id"]))
    return fr


def view(rect, half, bias, reach):
    """The union of views over a rect of climber positions: half up and down, half*aspect across, slid by reach."""
    x0, y0, x1, y1 = rect
    bx, by = bias
    hx, hy = half * ASPECT * (1 + reach), half * (1 + reach)
    lift = half * 0.08
    return box(x0 + bx - hx, y0 + by + lift - hy, x1 + bx + hx, y1 + by + lift + hy)


def sweep(name, a, areas, cover):
    res = {"void": 0, "edges": [], "standins": set(), "clumps": [], "frames": 0}
    ring_all = []
    for rect, close, wide, bias, tag in frames(a):
        fixed = view(rect, close, bias, 0.0)
        far = view(rect, wide, bias, REACH)
        ring = far.difference(fixed)
        ring_all.append(ring)
        res["frames"] += 1
    if not ring_all:
        return res
    ring = unary_union(ring_all)
    # VOID: 1 m cells in the ring that nothing covers
    x0, y0, x1, y1 = ring.bounds
    xs = np.arange(x0 + CELL / 2, x1, CELL)
    ys = np.arange(y0 + CELL / 2, y1, CELL)
    XX, YY = np.meshgrid(xs, ys)
    in_ring = shapely.contains_xy(ring, XX, YY)
    covered = shapely.contains_xy(cover, XX, YY)
    void = in_ring & ~covered
    res["void"] = int(void.sum())
    res["ring"] = int(in_ring.sum())
    # clumps: 4-connected regions of void, biggest first
    seen = np.zeros_like(void)
    ny, nx = void.shape
    for j in range(ny):
        for i in range(nx):
            if not void[j, i] or seen[j, i]:
                continue
            st, cells = [(j, i)], []
            seen[j, i] = True
            while st:
                jj, ii = st.pop()
                cells.append((jj, ii))
                for dj, di in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    j2, i2 = jj + dj, ii + di
                    if 0 <= j2 < ny and 0 <= i2 < nx and void[j2, i2] and not seen[j2, i2]:
                        seen[j2, i2] = True
                        st.append((j2, i2))
            if len(cells) >= 6:
                cy = float(np.mean([ys[c[0]] for c in cells]))
                cx = float(np.mean([xs[c[1]] for c in cells]))
                res["clumps"].append((len(cells), round(cx, 1), round(cy, 1)))
    res["clumps"].sort(reverse=True)
    # EDGE: cards whose outline crosses the ring
    for k, c in enumerate(a.get("cards", [])):
        try:
            outline = Polygon(c["pts"]).exterior
        except Exception:
            continue
        seg = outline.intersection(ring)
        if not seg.is_empty and seg.length > 1.0:
            p = seg.representative_point()
            res["edges"].append((round(seg.length, 1), k, c.get("tone", ""), round(p.x, 1), round(p.y, 1)))
    res["edges"].sort(reverse=True)
    # STANDIN: models the kit doesn't have
    for d in a.get("decos", []):
        m = d.get("model")
        if m and not os.path.exists(os.path.join(KIT, m + ".glb")):
            res["standins"].add(m)
    for s in a.get("solids", []):
        m = s.get("skin")
        if m and not os.path.exists(os.path.join(KIT, m + ".glb")):
            res["standins"].add(m)
    return res


def main():
    areas = load()
    want = [w for w in sys.argv[1:] if w in areas] or list(areas)
    cover = cover_shapes(areas)
    lines = ["# The look-around sweep (note 245)", "",
             "Written by `tools/peak/look_sweep.py`. For each area: the ring each camera zone shows past its fixed frame when",
             "the player holds zoom and pushes the stick to its full reach. VOID cells are 1 m squares nothing covers at any depth; EDGE",
             "cards are cards whose outline runs through the ring; STANDIN models are missing from the kit. Candidates for the",
             "area pass's frames, not verdicts.", "",
             "| area | zones | ring m2 | void m2 | void % | card edges | stand-ins |", "|---|---|---|---|---|---|---|"]
    detail = []
    order = sorted(want, key=lambda n: (n != "a0", n))
    for n in order:
        r = sweep(n, areas[n], areas, cover)
        ring = r.get("ring", 0)
        pct = 100.0 * r["void"] / ring if ring else 0.0
        lines.append("| %s | %d | %d | %d | %.0f%% | %d | %d |" % (n, r["frames"], ring, r["void"], pct, len(r["edges"]), len(r["standins"])))
        detail += ["", "## %s" % n, "",
                   "**Void clumps** (cells, middle): " + (", ".join("%d at (%s, %s)" % c for c in r["clumps"][:12]) or "none"),
                   "", "**Card edges in the ring** (length m, card #, tone, a point on it): " +
                   (", ".join("%s m #%d %s at (%s, %s)" % e for e in r["edges"][:12]) or "none"),
                   "", "**Stand-ins:** " + (", ".join(sorted(r["standins"])) or "none")]
        print("%-4s zones %3d  ring %6d m2  void %6d m2 (%2.0f%%)  edges %3d  standins %d" % (n, r["frames"], ring, r["void"], pct,
                                                                                               len(r["edges"]), len(r["standins"])))
    if len(want) == len(areas):
        out = os.path.join(ROOT, "docs", "peak", "rating", "LOOK_SWEEP.md")
        open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines + detail) + "\n")
        print("->", os.path.relpath(out, ROOT))


if __name__ == "__main__":
    main()

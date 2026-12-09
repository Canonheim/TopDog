"""THE a7 REMAKE'S ROUTE CHECK (12-09, note 269): the new natural rock against the climb it must keep.

  python tests/peak_a7_route.py [--old=path/to/a7_before.json] [--built]

Builds tools/peak/areas/a7.py in memory (or reads the course file with --built) and checks:
  1. KEPT: every hold that is not rock mass (nubs, knobs, pegs, stubs, beams, planks), every rope, mover, wind, spawner
     and challenge move is where it was in the old course (--old; default: git's committed a7.json is not read, so
     pass the before file);
  2. HELD: every reach and fling end on rock lies within 0.35 m of a grip solid; every challenge's anchor stands on a
     grip top (0 to 0.12 m under its feet);
  3. CLEAR: the burros' kick arcs, the flings' still-air arcs and the vultures' rounds (body boxes) never enter rock;
  4. THE EAST FACE: under La Cornisa (y < 626.2) no rock of the tower stands east of x -204 (a miss stays X);
  5. NATURAL: on rock (wet / rock solids that are not small holds), no exposed straight edge longer than 1.5 m and no
     exposed corner within 15 degrees of square, except the edges listed as built or joined (ALLOWED below).
Prints each check's verdict and every offender; exits 1 on a failure.
"""
import json
import math
import os
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "peak", "areas"))
sys.path.insert(0, os.path.join(ROOT, "tools", "peak"))
from shapely.geometry import Polygon, LineString, Point, box  # noqa: E402
from shapely.ops import unary_union  # noqa: E402

ARGS = dict(a.split("=", 1) if "=" in a else (a, "1") for a in sys.argv[1:])
if "--built" in ARGS:
    NEW = json.load(open(os.path.join(ROOT, "stages", "peak", "course", "a7.json"), encoding="utf-8"))
else:
    import a7  # noqa: E402
    NEW = a7.A.to_json()
OLD = json.load(open(ARGS["--old"], encoding="utf-8")) if "--old" in ARGS else None
from peaklib import KINDS  # noqa: E402

G = 2.79
fails = 0


def verdict(name, bad, lines):
    global fails
    print("A7ROUTE %s: %s" % (name, "true" if not bad else "FALSE (%d)" % len(lines)))
    for ln in lines[:40]:
        print("   ", ln)
    if bad:
        fails += 1


def grip(s):
    return KINDS[s["kind"]]["grip"] and not s.get("ghost")


def small(s):
    p = Polygon(s["pts"])
    b = p.bounds
    return max(b[2] - b[0], b[3] - b[1]) <= 1.3 or p.area < 0.6


solids = [s for s in NEW["solids"] if not s.get("ghost")]
polys = [Polygon(s["pts"]).buffer(0) for s in solids]
rockmass = [p for s, p in zip(solids, polys) if s["kind"] in ("wet", "rock") and not small(s)]
allu = unary_union(polys)
gripu = unary_union([p for s, p in zip(solids, polys) if grip(s)])

# ---- 1. KEPT (except the challenges whose holds the remake moved on purpose; each still passes the reach tiers)
MOVED = {"7.5": "La Cornisa's six pegs re-seated on its back's three facets",
         "7.6": "the gully's three treads and two risers each their own pitch and height; tread 1's knobs moved up off the boulders' landing; the tea cave follows pocket 2"}
if OLD:
    lines = []

    def key_small(a):
        return sorted(tuple(round(v, 2) for p in s["pts"] for v in p) for s in a["solids"] if small(s) and s["kind"] not in ("wet",))

    def mass_free(a):
        return sorted(round(sum(p[0] for p in s["pts"]) / len(s["pts"]), 1) for s in a["solids"]
                      if s["kind"] in ("plank", "wood", "iron", "bone", "rotten", "brittle", "root"))

    def play(k, a):
        """What plays (step 4's never-built rows add looks that change nothing held: a hold's `take` burst (E2), and
        zones that push nobody: jets, sound zones and look="flags" winds (E3, E4, E7))."""
        v = json.loads(json.dumps(a[k]))
        if k == "movers":
            for m in v:
                if isinstance(m.get("hold"), dict):
                    m["hold"].pop("take", None)
        if k == "zones":
            v = [z for z in v if z.get("type") not in ("jet", "sound") and not (z.get("type") == "wind" and z.get("look") == "flags")]
        return json.dumps(v, sort_keys=True)
    for k in ("ropes", "movers", "spawners", "zones"):
        if play(k, OLD) != play(k, NEW):
            lines.append("%s changed" % k)
    om = {c["id"]: (c["anchor"], c["moves"]) for c in OLD["challenges"]}
    for c in NEW["challenges"]:
        if json.dumps(om.get(c["id"]), sort_keys=True) != json.dumps((c["anchor"], c["moves"]), sort_keys=True):
            if c["id"] in MOVED:
                o = om[c["id"]][1]
                shift = max((math.dist(a[k], b[k]) for a, b in zip(o, c["moves"]) for k in (1, 2)), default=0.0)
                print("    (%s moved on purpose: %s; %d moves now, %d before; its holds moved up to %.2f m)" % (
                    c["id"], MOVED[c["id"]], len(c["moves"]), len(o), shift))
                continue
            lines.append("challenge %s changed" % c["id"])
    if mass_free(OLD) != mass_free(NEW):
        lines.append("built/held pieces changed: %s" % sorted(set(mass_free(OLD)) ^ set(mass_free(NEW))))
    for k in ("entry", "exit", "region", "cams"):
        if OLD[k] != NEW[k]:
            lines.append("%s changed" % k)
    verdict("kept (holds, ropes, movers, winds, moves, joins)", bool(lines), lines)

# ---- 2. HELD
lines = []
for c in NEW["challenges"]:
    for mv in c["moves"]:
        for end in (mv[1], mv[2]):
            d = gripu.distance(Point(end))
            onrope = any(abs(end[0] - r["at"][0]) < 0.4 and r["at"][1] - r["len"] - 1.0 <= end[1] <= r["at"][1] for r in NEW["ropes"])
            onwheel = any(m["motion"].get("type") == "spin" and math.dist(end, m["at"]) < 4.5 for m in NEW["movers"])
            if d > 0.35 and not onrope and not onwheel:
                lines.append("%s: move end %s is %.2f m from grip" % (c["id"], end, d))
    ax, ay = c["anchor"]
    foot = gripu.intersection(box(ax - 0.3, ay - 0.12, ax + 0.3, ay + 0.0))
    if foot.is_empty:
        lines.append("%s: anchor %s has no grip top under it" % (c["id"], c["anchor"]))
verdict("held (move ends on grip, anchors on tops)", bool(lines), lines)

# ---- 3. CLEAR
lines = []
rocku = unary_union([p for s, p in zip(solids, polys) if s["kind"] in ("wet", "rock", "root")])


def arc(p0, v, T, dt=0.03):
    pts = []
    t = 0.0
    while t <= T:
        pts.append((p0[0] + v[0] * t, p0[1] + v[1] * t - 0.5 * G * t * t))
        t += dt
    return pts


for mv in NEW["movers"]:
    h = mv.get("hold") or {}
    if h.get("type") == "kick":
        v = h["v"]
        p0 = (mv["at"][0] + 0.2, mv["at"][1] + 1.1)
        T = (v[1] + math.sqrt(max(0.0, v[1] ** 2 - 2 * G * 0.0))) / G
        pts = arc(p0, v, T * 1.2)
        # the climber's middle: a body 0.5 m round it; the arc ends where it lands (its feet on a top)
        for i, q in enumerate(pts[3:], 3):
            body = Point(q).buffer(0.42)
            if rocku.intersects(body):
                hit = rocku.intersection(body)
                if hit.area > 0.02:
                    if i > len(pts) * 0.6 and q[1] < pts[i - 1][1]:
                        break  # landing
                    lines.append("%s: the kick's arc meets rock at (%.2f, %.2f)" % (mv["id"], q[0], q[1]))
                    break
    if mv["motion"].get("type") == "path":
        path = mv["motion"]["pts"]
        for a, b in zip(path, path[1:]):
            L = math.dist(a, b)
            for k in range(int(L / 0.25) + 1):
                t = k * 0.25 / max(L, 1e-6)
                x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
                for sh in mv["shapes"]:
                    p = Polygon([(x + q[0], y + q[1]) for q in sh["pts"]])
                    if rocku.intersection(p).area > 0.01:
                        lines.append("%s: its round meets rock near (%.1f, %.1f)" % (mv["id"], x, y))
                        break
for c in NEW["challenges"]:
    for mv in c["moves"]:
        if mv[0] != "fling":
            continue
        (x0, y0), (x1, y1) = mv[1], mv[2]
        if abs(x1 - x0) < 2.5:
            continue  # (the chimney's wall-to-wall lunges)
        # the 51-degree still-air arc through both ends
        th = math.radians(51.0)
        dx, dy = x1 - x0, y1 - y0
        v2 = G * dx * dx / (2 * math.cos(th) ** 2 * (abs(dx) * math.tan(th) - dy))
        v = math.sqrt(max(v2, 0.01))
        vx, vy = math.copysign(v * math.cos(th), dx), v * math.sin(th)
        T = abs(dx) / abs(vx)
        for q in arc((x0, y0), (vx, vy), T)[6:-6]:
            if rocku.intersection(Point(q).buffer(0.35)).area > 0.02:
                lines.append("%s: the fling's arc meets rock at (%.2f, %.2f)" % (c["id"], q[0], q[1]))
                break
verdict("clear (kicks, flings, vultures' rounds)", bool(lines), lines)

# ---- 4. THE EAST FACE
lines = []
for s, p in zip(solids, polys):
    if s["kind"] != "wet":
        continue
    for x, y in s["pts"]:
        if -206.5 < x and x > -204.0 + 1e-6 and 577.5 < y < 626.2 and p.bounds[0] > -211.5 and p.bounds[2] < -203.0:
            lines.append("tower rock at (%.3f, %.3f) east of x -204" % (x, y))
verdict("the east face only steps back (y < 626.2)", bool(lines), lines)

# ---- 5. NATURAL
lines = []
ALLOWED = [  # (x0, y0, x1, y1): the edges that may be straight: the door, the joins, the gully's road, the walk tops
    (-230.05, 577.9, -229.95, 586.1),  # the door (a6)
    (-263.5, 585.9, -229.9, 586.05),  # the face's foot over a6's crack roof (hidden by a6's rock)
    (-253.1, 685.9, -249.9, 688.1),  # the plug's foot and back (a8's deck)
    (-232.7, 569.0, -232.5, 577.7),  # the shelf's west end, inside a6's crack wall (x -234 .. -231)
    (-259.5, 568.0, -229.9, 589.3),  # the low face's foot laid on a6's crack roof and flue crown (inside a6's rock)
    (-259.0, 683.0, -251.5, 686.2),  # under the plug, inside a8's scree (tele_face_a)
    (-249.6, 647.3, -243.9, 647.75),  # R6, the gully's head: a held walk (the first burro, 7.7's start, the gully's top)
    (-204.05, 653.4, -203.95, 654.05),  # R7's east end: the perch plank's join
    (-245.6, 641.3, -239.3, 641.8),  # the tea cave's dug floor
    (-210.15, 643.8, -209.7, 654.1),  # the corbel's join with the tower (the two meet on x -210)
    (-210.1, 623.5, -203.9, 624.1),  # R4, the window's floor: a held walk (7.5 starts here)
    (-216.2, 653.5, -203.9, 654.25),  # R7 and its balcony: a held walk (7.8 starts here; the third kick lands here): a room dug by hand (note 68), its floor, walls and roof cut square
]


def allowed(a, b):
    for x0, y0, x1, y1 in ALLOWED:
        if x0 <= min(a[0], b[0]) and max(a[0], b[0]) <= x1 and y0 <= min(a[1], b[1]) and max(a[1], b[1]) <= y1:
            return True
    return False


def air(q):
    return not allu.buffer(-0.01).contains(Point(q)) and not any(p.contains(Point(q)) for p in polys)


for s_, p in zip(solids, polys):
    if s_["kind"] not in ("wet", "rock") or small(s_):
        continue
    pts = s_["pts"]
    n = len(pts)
    exp = []
    for i in range(n):
        a, b = pts[i], pts[(i + 1) % n]
        L = math.dist(a, b)
        if L < 1e-6:
            exp.append(False)
            continue
        nx, ny = -(b[1] - a[1]) / L, (b[0] - a[0]) / L
        hits = 0
        for t in (0.25, 0.5, 0.75):
            m = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
            for sg in (1, -1):
                q = (m[0] + sg * nx * 0.12, m[1] + sg * ny * 0.12)
                if not p.contains(Point(q)) and air(q):
                    hits += 1
        exp.append(hits >= 2)
    for i in range(n):
        a, b = pts[i], pts[(i + 1) % n]
        L = math.dist(a, b)
        if not exp[i] or allowed(a, b):
            continue
        if L > 1.5:
            lines.append("a straight rock edge of %.2f m at (%.2f, %.2f)-(%.2f, %.2f)" % (L, a[0], a[1], b[0], b[1]))
        c = pts[(i + 2) % n]
        u = (b[0] - a[0], b[1] - a[1])
        w = (c[0] - b[0], c[1] - b[1])
        Lw = math.hypot(*w)
        if Lw > 0.25 and L > 0.25 and exp[(i + 1) % n] and not allowed(b, c):
            ang = math.degrees(math.acos(max(-1.0, min(1.0, (u[0] * w[0] + u[1] * w[1]) / (L * Lw)))))
            if abs(ang - 90.0) < 15.0:
                lines.append("a square corner (%.0f) at (%.2f, %.2f)" % (ang, b[0], b[1]))
verdict("natural (no straight rock edge > 1.5 m, no square corner)", bool(lines), lines)

# ---- 6. NO RULERS (the r2 reviewer: a straight line cut into short pieces is still a ruler at the camera)
lines = []
for s_, p in zip(solids, polys):
    if s_["kind"] not in ("wet", "rock") or small(s_) or s_.get("skin") == "riscos_dead_tree":
        continue
    pts = s_["pts"]
    n = len(pts)
    for i in range(n):
        # the longest run from point i whose points all lie within 0.1 m of the chord (exposed points only)
        j = i + 2
        best = None
        while j < i + n:
            a_, b_ = pts[i], pts[j % n]
            L = math.dist(a_, b_)
            if L > 12.0:
                break
            ok = True
            for k in range(i + 1, j):
                q = pts[k % n]
                d = abs((b_[0] - a_[0]) * (a_[1] - q[1]) - (a_[0] - q[0]) * (b_[1] - a_[1])) / max(L, 1e-9)
                if d > 0.1:
                    ok = False
                    break
            if not ok:
                break
            mid = ((a_[0] + b_[0]) / 2, (a_[1] + b_[1]) / 2)
            nx, ny = -(b_[1] - a_[1]) / max(L, 1e-9), (b_[0] - a_[0]) / max(L, 1e-9)
            exposed = any(not p.contains(Point(mid[0] + sg * nx * 0.15, mid[1] + sg * ny * 0.15)) and
                          air((mid[0] + sg * nx * 0.15, mid[1] + sg * ny * 0.15)) for sg in (1, -1))
            up = (b_[0] - a_[0]) / max(L, 1e-9)  # (a top runs across: it may stay level for 4 m, a held bed)
            if L >= (4.0 if abs(up) > 0.95 else 3.0) and exposed and not allowed(a_, b_):
                best = (L, a_, b_)
            j += 1
        if best:
            lines.append("a ruler of %.1f m at (%.2f, %.2f)-(%.2f, %.2f)" % (best[0], best[1][0], best[1][1], best[2][0], best[2][1]))
uniq = sorted(set(lines))
verdict("no rulers (no 3 m of exposed rock within 0.1 m of its chord)", bool(uniq), uniq)

# ---- 7. THE BODIES TOO (the r5 reviewer: the bodies' silhouettes are seen against the sky): where a body's edge stands
# clear of the near rock, no straight edge over 1.5 m and no 3 m ruler (the seams the stack's models are cut on excepted)
if "--built" not in ARGS:
    import a7_dress  # noqa: E402
    lines = []
    for b in a7_dress.BODIES:
        pts = b["pts"]
        n = len(pts)
        seam = lambda q: any(LineString(sm).distance(Point(q)) < 0.3 for sm in b.get("seams", []))  # noqa: E731
        for i in range(n):
            a_, b_ = pts[i], pts[(i + 1) % n]
            m_ = ((a_[0] + b_[0]) / 2, (a_[1] + b_[1]) / 2)
            if allu.buffer(0.3).contains(Point(m_)) or seam(m_) or m_[0] < -280.0 or m_[1] < 550.0 or (m_[1] < 582.0 and m_[0] < -232.0):
                continue  # (hidden by the near rock, a model seam, past every camera's reach, or inside a6)
            if math.dist(a_, b_) > 1.5:
                lines.append("%s: a straight edge of %.2f m at (%.2f, %.2f)" % (b["stem"], math.dist(a_, b_), a_[0], a_[1]))
            for j in range(i + 3, i + 8):
                c_ = pts[j % n]
                L = math.dist(a_, c_)
                if L < 3.0:
                    continue
                dev = max(abs((c_[0] - a_[0]) * (a_[1] - q[1]) - (a_[0] - q[0]) * (c_[1] - a_[1])) / L
                          for q in (pts[k % n] for k in range(i + 1, j)))
                mc = ((a_[0] + c_[0]) / 2, (a_[1] + c_[1]) / 2)
                if dev < 0.1 and not allu.buffer(0.3).contains(Point(mc)) and not seam(mc):
                    lines.append("%s: a ruler of %.1f m at (%.2f, %.2f)" % (b["stem"], L, a_[0], a_[1]))
                break
    verdict("the bodies natural (no straight edge over 1.5 m, no 3 m ruler where they stand clear)", bool(lines), lines)

# ---- 8. NO LONG LEANS (the r6 reviewer: a 13 to 38 m lean that only crinkles still reads as one straight line at the
# wides): no 8 m of an outline, near rock or body, where it stands clear, within 0.4 m of its chord. Kept: the boulders'
# road (the counter-slope and the treads carry the boulders and the knobs) and the chimney's two walls (held at their bands).
ROAD = [(-224.2, 629.8, -209.9, 640.0), (-244.2, 631.0, -227.9, 648.0), (-208.7, 657.5, -205.4, 676.6),
        (-204.2, 628.4, -194.2, 637.6)]  # (and La Cornisa's peg stair: held, its bulges between the pegs)


def road_ok(a_, b_):
    return any(x0 <= min(a_[0], b_[0]) and max(a_[0], b_[0]) <= x1 and y0 <= min(a_[1], b_[1]) and max(a_[1], b_[1]) <= y1
               for x0, y0, x1, y1 in ROAD)


def long_leans(pts, clear):
    found = []
    n = len(pts)
    for i in range(n):
        for j in range(i + 2, i + 40):
            a_, c_ = pts[i], pts[j % n]
            L = math.dist(a_, c_)
            dev = max(abs((c_[0] - a_[0]) * (a_[1] - q[1]) - (a_[0] - q[0]) * (c_[1] - a_[1])) / max(L, 1e-9)
                      for q in (pts[k % n] for k in range(i + 1, j)))
            if dev > 0.4:
                break
            if L >= 8.0 and abs(c_[1] - a_[1]) < 0.21 * abs(c_[0] - a_[0]):
                break  # (a walk across a shelf or a ledge: level by nature; its beds are the tops' own check)
            if L >= 8.0:
                mids = []  # (sampled along the run every half metre, not only at its corners)
                for k in range(i, j):
                    p0_, p1_ = pts[k % n], pts[(k + 1) % n]
                    m_ = max(1, int(math.dist(p0_, p1_) / 0.5))
                    mids += [(p0_[0] + (p1_[0] - p0_[0]) * (u + 0.5) / m_, p0_[1] + (p1_[1] - p0_[1]) * (u + 0.5) / m_) for u in range(m_)]
                if sum(1 for q in mids if clear(q)) > len(mids) * 0.6 and not road_ok(a_, c_) and not allowed(a_, c_):
                    found.append("a lean of %.1f m at (%.1f, %.1f)-(%.1f, %.1f)" % (L, a_[0], a_[1], c_[0], c_[1]))
                    break
    return found


lines = []
for s_, p in zip(solids, polys):
    if s_["kind"] not in ("wet", "rock") or small(s_) or s_.get("skin") == "riscos_dead_tree":
        continue
    lines += ["near " + x for x in long_leans(s_["pts"], lambda q: any(air((q[0] + dx, q[1] + dy)) for dx, dy in
                                                                        ((0.15, 0.15), (-0.15, 0.15), (0.15, -0.15), (-0.15, -0.15))))]
if "--built" not in ARGS:
    for b in a7_dress.BODIES:
        sm_ = [LineString(sm) for sm in b.get("seams", [])]
        lines += [b["stem"] + " " + x for x in long_leans(b["pts"], lambda q, sm_=sm_: not allu.buffer(0.3).contains(Point(q))
                                                            and not any(l_.distance(Point(q)) < 0.3 for l_ in sm_)
                                                            and q[0] > -280.0 and q[1] > 550.0 and not (q[1] < 582.0 and q[0] < -232.0))]
    for b in a7_dress.BODIES:  # (and on the DESIGNED outline, not only the broken one: the r7 reviewer)
        sm_ = [LineString(sm) for sm in b.get("seams", [])]
        lines += [b["stem"] + " (designed) " + x for x in long_leans(b["ctrl"], lambda q, sm_=sm_: not allu.buffer(0.3).contains(Point(q))
                                                                         and not any(l_.distance(Point(q)) < 0.3 for l_ in sm_)
                                                                         and q[0] > -280.0 and q[1] > 550.0
                                                                         and not (q[1] < 582.0 and q[0] < -232.0))]
uniq = sorted(set(lines))
verdict("no long leans (no 8 m within 0.4 m of its chord where it is seen)", bool(uniq), uniq)

print("A7ROUTE done: %d failed" % fails)
sys.exit(1 if fails else 0)

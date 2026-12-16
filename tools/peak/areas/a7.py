"""
A7 LOS RISCOS DEL VIENTO: the windy cliffs, the first area outside.
  python tools/peak/areas/a7.py

THE REMAKE (12-09, notes 269 and 270; CHANGE_PASS_1205 step 4b; the record is docs/peak/quality/riscos/REMAKE_1209.md).
Parker, 12-06: "art can change geometry ... the art can completely rework this area's look, only the general ideas need to
stay ... disregard it and do what we can to make this place beautiful." So every rock outline here is drawn new, as
natural rock: wind-scoured chalk and flint sea-stack towers over the void. What is KEPT is the climb: every hold, every
rope, every mover, every wind and every move's two ends stand where they stood, so every reach, fling and kick plays the
same; the joins with a6 (the door, x -230, 578 .. 586) and a8 (the deck, 688, x -250 .. -236) are exact.

How a natural outline is made (rag() below): each mass is DESIGNED as a control outline (the lean, the taper, the
bulges, notches, overhangs, fractured blocks and broken lips), then broken by a fracture pass: every free edge cut into
pieces 0.6 to 1.25 m long, each point pushed off the line by a smooth wander, every corner cut back (no right angles).
A walkable top keeps within 3 cm of its line; at a hold (PINS) the rock does not move, so nothing held stands off it.
Built things (the planks, the deck, the scaffold, the wheel, the brace) stay straight.

The picture (unchanged): EL ARCO. A pierced sea stack (LA TORRE, x -210..-204) stands on El Balcon's east end, and a
natural arch joins it to the face. Under the arch is the amphitheatre over the Balcon (7.1 to 7.4: a miss lands on the
Balcon). The tower's east side hangs over La Garganta (7.5, 7.8: a miss is the whole mountain). On top of the arch a
slick V (the boulder gully and its counter-slope) pours through EL OJO, a hole in the arch's crown, 52 m down onto the
Balcon (7.6, 7.7).

Where falls go:
  x -232..-210 (under the arch)       -> El Balcon (A)
  the arch's top, the gully, the burros -> the slick V -> El Ojo (x -228..-224) -> El Balcon (A)
  x > -204 (the tower's east side)    -> La Garganta (X). One shrub on the Balcon's lip.
  the chimney (7.9), the scaffold (7.10) -> the shaft / the old catwalk -> R7, 7.8's start (B)
East of x -194 nothing of ours stands but the horn (x -185..-182): the fall line from
the cableway down to La Garganta is open.
"""
import json, math, os, random, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts, ngon, fling_speed
from shapely.geometry import Polygon, box as sbox
import a7_dress  # the wind cliffs' scenery: decos only

A = Area("a7", "cliffs")
SL = "wet"  # the slick of the cliffs: dark, rain-glossed rock

# ================================================================ THE NATURAL OUTLINE
PINS = []  # points the rock must not move near: holds, crack lips, plank ends, knobs, pegs, move ends on rock
MASSES = []  # (name, skin, control outline, drawn outline) for the design sheet (docs/peak/quality/riscos/remake_sheet.py)


def pin(*pts):
    PINS.extend(tuple(p) for p in pts)


def _pinw(p, r=0.5):
    d = min((math.dist(p, q) for q in PINS), default=99.0)
    if d >= r:
        return 1.0
    t = d / r
    return t * t * (3.0 - 2.0 * t)


def rag(ctrl, seed, amp=0.3, keep=(), tops=(), chamfer=0.18, step=(0.8, 1.1), top_amp=0.03, pins=True, flip=0.65):
    """The designed outline `ctrl` (counter-clockwise, rock on its left as you walk it) broken as fractured rock.
    Edge i runs ctrl[i] -> ctrl[i + 1] and takes the tag of its first point: K(x, y) keeps it exact (joins, hidden
    seams, edges on another area's rock, cave mouths and floors), T(x, y) makes it a walkable top (within top_amp of
    its line), a bare (x, y) is free rock. Returns the new outline."""
    rng = random.Random(seed)
    tags = [p[2] if len(p) > 2 else "" for p in ctrl]
    ctrl = [(p[0], p[1]) for p in ctrl]
    n = len(ctrl)
    mode = ["keep" if (i in keep or tags[i] == "k") else ("top" if (i in tops or tags[i] == "t") else
                                                         ("soft" if tags[i] == "s" else "free")) for i in range(n)]
    # the corner cuts: at vertex i (between edge i-1 and edge i), how far back along each edge
    cin, cout = [0.0] * n, [0.0] * n
    for i in range(n):
        if mode[i - 1] == "keep" or mode[i] == "keep" or (pins and _pinw(ctrl[i], 0.4) < 1.0):
            continue
        a, v, b = ctrl[i - 1], ctrl[i], ctrl[(i + 1) % n]
        u0 = ((v[0] - a[0]), (v[1] - a[1]))
        u1 = ((b[0] - v[0]), (b[1] - v[1]))
        L0, L1 = math.hypot(*u0), math.hypot(*u1)
        if L0 < 1e-6 or L1 < 1e-6:
            continue
        cosang = (u0[0] * u1[0] + u0[1] * u1[1]) / (L0 * L1)
        if cosang > math.cos(math.radians(24.0)):
            continue  # nearly straight on: no cut
        c = chamfer * rng.uniform(0.6, 1.35)
        lim_in = 0.12 if mode[i - 1] == "top" else 0.3 * L0
        lim_out = 0.12 if mode[i] == "top" else 0.3 * L1
        cin[i] = min(c, lim_in)
        cout[i] = min(c * rng.uniform(0.8, 1.25), lim_out)
    out = []
    for i in range(n):
        a, b = ctrl[i], ctrl[(i + 1) % n]
        L = math.dist(a, b)
        if L < 1e-9:
            continue
        ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
        nx, ny = -uy, ux
        s0, s1 = cout[i], L - cin[(i + 1) % n]
        p0 = (a[0] + ux * s0, a[1] + uy * s0)
        out.append(p0)
        if mode[i] != "keep" and s1 - s0 > step[0] * 1.2:
            k = max(2, int(math.ceil((s1 - s0) / (rng.uniform(0.45, 0.95) if mode[i] == "top" else rng.uniform(*step)))))
            ts = [(j + rng.uniform(-0.25, 0.25)) / k for j in range(1, k)]
            lvl = rng.uniform(-1, 1)  # the block the face is on: it holds, then breaks to the next (stacked chalk)
            am = top_amp if mode[i] == "top" else (amp * 0.4 if mode[i] == "soft" else amp)
            for t in ts:
                if rng.random() < flip:
                    lvl = -lvl  # the next block stands the other way
                w = math.copysign(rng.uniform(0.55, 1.0), lvl)
                env = min(1.0, 3.0 * math.sin(math.pi * t))
                s = s0 + (s1 - s0) * t
                q = (a[0] + ux * s, a[1] + uy * s)
                o = am * w * env * (_pinw(q) if pins else 1.0)
                out.append((q[0] + nx * o, q[1] + ny * o))
        if cin[(i + 1) % n] > 0.0:
            out.append((a[0] + ux * s1, a[1] + uy * s1))
    # tidy: no two points within 4 cm
    tidy = []
    for p in out:
        if not tidy or math.dist(p, tidy[-1]) > 0.04:
            tidy.append((round(p[0], 3), round(p[1], 3)))
    if math.dist(tidy[0], tidy[-1]) < 0.04:
        tidy.pop()
    return tidy


def K(x, y):
    """A control point whose edge (to the next point) is kept exact."""
    return (x, y, "k")


def T(x, y):
    """A control point whose edge (to the next point) is a walkable top."""
    return (x, y, "t")


def S(x, y):
    """A control point whose edge (to the next point) is soft: it wanders less (a pocket's roof, headroom)."""
    return (x, y, "s")


ROADS = {}  # (p0, p1) -> the road's profile [(t, offset)], so the knobs on it sit on its real surface


def road(p0, p1, sag=0.09, hop=0.11, at=0.55):
    """A boulders' road from p0 down to p1 (as walked in the outline): a run that sags (concave) and has one hop: the
    points between p0 and p1, tagged as tops. Never a ruler; never a step a boulder can lodge in."""
    out = []
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(dx, dy)
    nx, ny = -dy / L, dx / L
    if ny < 0:
        nx, ny = -nx, -ny  # (offsets measured upward)
    prof = ((0.16, -sag * 0.5), (0.3, -sag * 1.6), (0.42, -sag * 0.3), (at - 0.03, -sag * 1.4), (at + 0.02, -sag + hop),
            (0.7, hop * 0.2 + sag * 0.2), (0.82, -sag * 1.1), (0.92, -sag * 0.1))
    ROADS[(tuple(p0), tuple(p1))] = ((0.0, 0.0),) + prof + ((1.0, 0.0),)
    for t, o in prof:
        out.append(T(round(p0[0] + dx * t + nx * o, 3), round(p0[1] + dy * t + ny * o, 3)))
    return out


def rock(name, ctrl, seed, kind=SL, skin=None, amp=0.2, keep=(), tops=(), chamfer=0.24, poly=False, clamp=None, pins=True):
    """One natural mass as a solid (or, poly=True, only its outline back for cut()). clamp(p) -> p: a bound the
    wander may not cross (the tower's east face never steps out east of x -204)."""
    cl = clamp or (lambda q: q)
    pts = [cl(q) for q in rag(ctrl, seed, amp=amp, keep=keep, tops=tops, chamfer=chamfer, pins=pins)]
    p = Polygon(pts)
    tries = 0
    while not p.is_valid and tries < 4:  # (a wander that crossed itself: calmer)
        tries += 1
        amp *= 0.6
        pts = [cl(q) for q in rag(ctrl, seed + 17 * tries, amp=amp, keep=keep, tops=tops, chamfer=chamfer * 0.7, pins=pins)]
        p = Polygon(pts)
    assert p.is_valid, "%s: the outline crosses itself" % name
    MASSES.append((name, skin, [(q[0], q[1]) for q in ctrl], pts))
    if poly:
        return p
    A.solid(pts, kind, skin=skin)
    return pts


def top_strip(name, x0, x1, y, seed, t=0.45, kind="rock", skin=None, sag=(0.0, 0.0), steps=0.03, beds=True, tilt=None):
    """A walkable grip top (a ledge's, a shelf's) from x0 to x1 about y, with ragged ends and a ragged underside (sag:
    how much deeper it goes at the west and east ends). beds: the top is a run of worn beds 1.5 to 4 m long, each set
    4 to 10 cm up or down from the last and tilted up to 2.5 degrees (never a ruler); a bed with a held point on it
    (PINS: an anchor, a burro's feet, a landing, a plank's end) lies exactly at y."""
    a, b = min(x0, x1), max(x0, x1)
    u = min(0.22, (b - a) * 0.12)  # (each end's lip undercut: a broken edge, never a square one)
    top = [T(b, y)]
    if tilt is not None:  # (one tread tilted its own way, about its middle)
        tt = math.tan(math.radians(tilt))
        top = [T(b, round(y + tt * (b - a) / 2, 3))]
        beds = False
        ctrl = [(a + 0.12, y - t), ((a + b) / 2, y - t * 0.9), (b - 0.12, y - t), top[0], (a, round(y - tt * (b - a) / 2, 3))]
        pts = rag(ctrl, seed, amp=0.04, chamfer=0.06, top_amp=0.015)
        MASSES.append((name, skin, [(q[0], q[1]) for q in ctrl], pts))
        A.solid(pts, kind, skin=skin)
        return pts
    if beds and b - a > 2.2:
        rng = random.Random(seed * 7 + 3)
        cuts = [b]
        while cuts[-1] - a > 3.0:
            cuts.append(cuts[-1] - rng.uniform(1.5, 3.6))
        cuts.append(a)
        sign = rng.choice((-1, 1))
        top = []
        for k in range(len(cuts) - 1):
            e, w = cuts[k], cuts[k + 1]
            exact = [q for q in PINS if abs(q[1] - y) < 0.15 and w - 0.3 <= q[0] <= e + 0.3]
            soft = [q for q in SOFT if abs(q[1] - y) < 0.15 and w - 0.05 <= q[0] <= e + 0.05]
            m = (e + w) / 2
            sign = -sign
            held = bool(exact)
            if exact:  # through the exact pin, tilted
                tilt = math.tan(math.radians(rng.uniform(0.8, 1.8) * sign))
                dy = -tilt * (exact[0][0] - m)
                sign = 1
            elif soft:  # 1 to 6 cm low under every soft pin, tilted a little
                tilt = math.tan(math.radians(rng.uniform(1.8, 2.6) * sign))
                lo = min(tilt * (q[0] - m) for q in soft)
                hi = max(tilt * (q[0] - m) for q in soft)
                dy = -0.01 - hi if hi - lo < 0.05 else -0.035 - (hi + lo) / 2
                tilt = tilt if hi - lo < 0.05 else 0.0
                sign = 1  # (the next free bed stands up, away from this low one)
            else:
                dy, tilt = sign * rng.uniform(0.06, 0.1), math.tan(math.radians(rng.uniform(1.0, 2.5) * -sign))
            ye = y + dy + tilt * (e - m)
            yw = y + dy + tilt * (w - m)
            ge = 0.0 if k == 0 else 0.07
            gw = 0.0 if k == len(cuts) - 2 else 0.07
            if k == 0 and held and abs(exact[0][0] - e) < 0.35:
                ye = y
            top += [T(e - ge, round(ye, 3)), T(w + gw, round(yw, 3))]
        top[-1] = (top[-1][0], top[-1][1])  # (the last point starts the west end: free)
        if abs(top[-1][0] - a) > 1e-6:
            top.append((a, top[-1][1]))
    else:
        top.append((a, y))
    ctrl = [(a + u, y - t - sag[0]), ((a + b) / 2, y - t * 0.85), (b - u, y - t - sag[1])] + top
    pts = rag(ctrl, seed, amp=0.08, chamfer=0.1, top_amp=steps)
    MASSES.append((name, skin, [(q[0], q[1]) for q in ctrl], pts))
    A.solid(pts, kind, skin=skin)
    return pts


def cut(base, holes, kind=SL, skin_by=None):
    """base minus holes (shapely), written as simple solids. skin_by(piece) names each piece's skin."""
    g = base
    for h in holes:
        g = g.difference(h)
    for p in (g.geoms if hasattr(g, "geoms") else [g]):
        if p.geom_type != "Polygon" or p.area < 1e-3:
            continue
        assert not p.interiors, "a hole inside a solid"
        A.solid([(round(x, 3), round(y, 3)) for x, y in list(p.exterior.coords)[:-1]], kind, skin=skin_by(p) if skin_by else None)


def nubs(pts, kind="rock", r=0.22):
    for x, y in pts:
        A.hold(x, y, r, kind)


def chain(pts):
    """Reach moves hold to hold along pts."""
    return [["reach", list(pts[i]), list(pts[i + 1])] for i in range(len(pts) - 1)]


# ================================================================ THE HELD POINTS (everything the rock must meet)
TW, TE = -210.0, -204.0  # the tower's two faces where it is climbed
CR = [(579.4, 581.4), (583.0, 584.6), (586.3, 588.2)]  # 7.1's crack lips (on the west face, x -210)
EB = [(665.75, 666.2), (668.2, 668.6), (670.7, 671.1)]  # 7.9: east wall bands (the first is on the tooth)
WB = [(666.8, 667.2), (669.4, 669.8)]  # 7.9: west wall bands


def roof_y(x):
    """La Cornisa's underside where its knobs hang (7.5)."""
    return 626.2 + 0.1628 * (x + 204.0)


ROOF = [(x, roof_y(x) - 0.2) for x in (-203.0, -201.5, -200.0, -198.3, -196.8, -195.6)]
BRIM_BACK = [(-195.0, 629.6), (-199.5, 633.95), (-199.55, 634.28), (TE, 637.15)]  # La Cornisa's back: 44 degrees, a bed step, 34


def brim_y(x):
    for (xa, ya), (xb, yb) in zip(BRIM_BACK, BRIM_BACK[1:]):
        if xb <= x <= xa:
            return ya + (yb - ya) * (x - xa) / (xb - xa)
    return BRIM_BACK[-1][1]


PEGS = [(x, round(brim_y(x) + 0.1, 3)) for x in (-196.3, -197.6, -198.9, -200.2, -201.5, -202.8)]
for y0, y1 in CR:
    pin((TW, y0), (TW, y1), (TW, (y0 + y1) / 2))
for y0, y1 in EB:
    pin((-206.0, y0), (-206.0, y1))
for y0, y1 in WB:
    pin((-208.2, y0), (-208.2, y1))
pin(*ROOF, *[(x, y - 0.1) for x, y in PEGS], (-204.5, 626.2), (-203.7, 577.3),  # knobs, pegs, the first knob, the shrub
    (-211.6, 672.0), (TW, 672.0), (-211.5, 624.0), (TW, 624.0), (-220.0, 624.0), (-218.5, 624.0),  # planks' ends, deck stubs
    (-203.9, 654.0), (TE, 654.0), (-202.5, 664.0), (-202.6, 664.0),  # the perch plank, the porch's lip
    (-250.0, 688.0), (-253.0, 688.0), (-250.0, 686.0),  # the deck, the plug
    (-244.0, 647.6))  # the gully's top
# Held points a bed must stand within 6 cm under (not exactly on): the challenges' anchors, the burros' feet, the kicks'
# landings. Their beds sit 1 to 6 cm low and tilt a little; a bed with an exact pin passes through it, tilted.
SOFT = [(-228.0, 578.0), (-208.5, 590.0), (-240.5, 600.0), (-221.8, 624.0), (-207.0, 624.0), (-205.5, 637.2), (-245.2, 647.6),
        (-207.0, 654.0), (-204.6, 664.0), (-209.2, 672.0),
        (-247.15, 647.6), (-248.05, 647.6), (-232.85, 650.0), (-233.75, 650.0), (-222.85, 652.2), (-223.75, 652.2),
        (-234.9, 650.0), (-224.9, 652.2), (-213.3, 654.0)]

# ================================================================ EL BALCON (the catch, cost A)
# A shelf of hard chalk out of the face, 5 to 8 m deep: its top the burros' worn way (grip) from under the door to the
# tower's foot; its front a broken lip that sags east, the underside hanging in fractured blocks and one fang; slick and
# dark under the tower. (The old 11-13 slab was a five-point box.)
BALCON = [K(-232.6, 577.55), K(-219.0, 577.5), K(-210.4, 577.6), K(-206.8, 577.75),  # the top (hidden by its grip and the tower)
          (-204.25, 577.55), (-203.5, 577.05), (-203.55, 576.35), (-203.95, 575.85), (-204.95, 575.1), (-206.5, 574.85), (-207.5, 573.75),  # the east lip, sagging
          (-208.35, 572.55), (-209.65, 572.8), (-211.1, 573.55), (-213.9, 573.25), (-216.4, 572.15),  # a hanging block, the underside
          (-217.9, 570.75), (-218.9, 570.35), (-219.6, 571.6), (-221.6, 572.3), (-224.6, 571.5),  # the fang
          (-227.2, 570.5), (-229.6, 570.25), (-232.6, 569.3), (-232.3, 571.6), (-232.9, 573.8), (-232.4, 575.9)]  # into a6's crack wall (x -234 .. -231)
rock("balcon", BALCON, 701, skin="riscos_shelf", amp=0.22)
top_strip("balcon_walk", -232.3, -210.0, 578.0, 702, t=0.55, skin="riscos_shelf", sag=(0.1, 0.15), steps=0.06)  # the walk (grip): worn, in steps of a few cm
# The designed mercy: one shrub on the east lip, 0.5 m of root over 180 m of throat.
A.hold(-203.7, 577.3, 0.28, "root")
A.deco("shrub_dry", -203.6, 577.4, z=0.0, size=(0.9, 0.7, 0.6), tone="root")

# ================================================================ THE WEST FACE (our stretch)
# Going UP the face, rock on the west. The door from the chimney (a6) is the first edge: x -230, y 578..586, left open.
# a6's sill is at y 580; the Balcon is 2 m under it.
# THE LOW FACE: the door's lintel, the slick slab (a convex sheet of chalk 51 degrees, steepening at its foot, broken
# twice across: nothing on it to stand on), R2 the nest ledge (its top grip), its back wall leaning in under a roof, and
# the buttressed wall up to the arch's west springing.
FACE_LOW = [(-230.0, 586.0), (-230.3, 587.25), (-230.05, 588.45), (-230.55, 589.6),  # the lintel
            (-231.4, 591.5), (-233.0, 593.6), (-232.4, 593.85), (-232.35, 594.2), (-234.1, 596.2), (-235.6, 597.9),
            (-236.6, 598.9), (-237.4, 599.7),  # the slab: a 66 degree step-off at its foot, an overhung bed-step, never under 45
            T(-238.2, 599.6), (-243.1, 599.6),  # under R2's walk (its grip strip); then the back, the roof
            (-243.35, 601.4), (-243.75, 602.85), (-243.35, 604.05), (-242.4, 605.6), (-240.9, 607.0),
            (-239.5, 608.5), (-239.05, 610.4), (-238.4, 612.6), (-237.9, 615.2), (-236.9, 615.9), (-237.3, 618.0), (-236.3, 619.2), (-236.4, 620.8),
            (-235.8, 623.5), (-236.2, 624.6), (-236.9, 625.4), K(-238.5, 626.0),  # one buttress leaning out, overhung at the springing
            K(-244.0, 647.2), K(-249.5, 647.2), K(-252.2, 647.9), K(-256.8, 647.5), K(-260.6, 646.6),
            (-263.0, 646.0), (-259.6, 643.6), (-260.4, 638.4), (-265.2, 637.6), (-263.2, 633.6), (-264.4, 630.0), (-264.8, 624.4),
            (-260.2, 623.6), (-261.8, 619.8), (-262.2, 616.6), (-260.1, 612.4), (-261.6, 609.0), (-264.4, 605.4), (-263.6, 603.2), (-266.0, 600.4), (-264.6, 597.2), (-265.4, 594.0), (-262.6, 589.0), (-262.2, 584.0), (-263.4, 580.2), (-261.2, 576.0), (-261.7, 572.4),
            K(-259.4, 568.2), (-258.2, 571.6), (-257.0, 572.0), (-255.9, 575.4), K(-254.6, 578.0), (-253.4, 579.6),
            (-251.6, 579.2), (-249.6, 580.0), (-247.6, 579.6), (-245.8, 580.6), (-244.2, 582.6), (-243.0, 582.4),
            (-241.6, 584.6), (-240.4, 584.4), (-239.0, 586.3), (-238.2, 585.9), (-237.0, 587.4), (-236.0, 589.0),
            (-234.6, 588.6), (-233.8, 587.3), (-232.2, 587.6), (-231.3, 586.4)]  # blocks stepping down a6's roof; the lintel broken
# (12-09: its foot follows a6's crack roof and flue crown down, so no sky shows under it from the Balcon)  # the mountain's broken west end; its foot on a6
rock("face_low", FACE_LOW, 711, skin="riscos_face_low", amp=0.22)
top_strip("r2", -243.1, -238.1, 600.0, 718, t=0.4, skin="riscos_face_low", sag=(0.0, 0.25))  # R2, the nest ledge (grip)

# THE HIGH FACE: R6 the gully's head (grip), its back wall, the boulders' roof, and the bare face up to the station in
# leaning buttresses and overhanging blocks; the plug of the last chalk at the deck's west end.
FACE_HIGH = [(-249.5, 647.2),  # R6's back wall (the seam with the low face runs west from its foot)
             (-249.75, 648.9), (-249.35, 650.3), (-249.9, 651.7), K(-249.5, 653.0),
             K(-253.0, 653.0), K(-253.0, 658.8), (-250.2, 658.8),  # (hidden behind R6's roof); three leaning buttresses
             (-249.6, 661.2), (-248.9, 662.8), (-248.4, 663.6), (-249.1, 664.2), (-249.9, 665.0),  # a small one, its top overhung
             (-249.6, 666.4), (-248.2, 667.8), (-246.6, 669.6), (-245.2, 671.4), (-244.6, 672.6), (-245.6, 673.2), (-247.8, 673.8),
             (-249.4, 674.6), (-250.3, 675.6), (-251.2, 676.3), (-250.4, 677.0),  # a big one leaning out; the crack
             (-249.4, 678.4), (-248.4, 679.4), (-248.0, 680.2), (-248.6, 680.8), (-249.8, 681.6), (-250.5, 683.0), (-251.0, 684.0),
             K(-251.6, 685.2), K(-253.0, 686.0),  # under the plug (then its top beside the plug, broken)
             (-254.1, 686.7), (-255.6, 686.75), (-258.0, 686.3), (-260.6, 685.7), (-262.9, 683.0), (-262.4, 679.4), (-266.8, 678.6), (-265.2, 675.4), (-266.0, 671.0), (-266.6, 668.0), (-266.6, 668.0),
             (-265.6, 664.6), (-260.8, 663.8), (-261.4, 656.0), (-262.2, 650.4), K(-263.0, 646.0), K(-260.6, 646.6),
             K(-256.8, 647.5), K(-252.2, 647.9)]  # its west end in stepped blocks  # the mountain, its west end broken (the look-around sees it)
rock("face_high", FACE_HIGH, 721, skin="riscos_face_high", amp=0.25)
top_strip("r6", -249.5, -244.0, 647.6, 722, t=0.5, skin="riscos_face_high", sag=(0.0, 0.3))  # R6, the gully's head (grip)
# R6's roof: the boulders' road off the head of the gully; its back (their road) within 3 cm, its underside fractured.
R6ROOF = [K(-253.0, 653.0), (-249.5, 653.0), (-248.3, 652.6), (-247.6, 652.75), (-247.2, 653.3), (-246.1, 653.3),  # a block
          (-245.4, 652.8), (-244.6, 652.9), (-244.2, 653.6), (-243.6, 653.9),  # a second hung block; the lip
          T(-243.45, 654.45)] + road((-243.45, 654.45), (-246.6, 655.85), sag=0.13, hop=0.0, at=0.5) +          [T(-246.6, 655.85)] + road((-246.6, 655.85), (-250.2, 658.8), sag=0.13, hop=0.1) + [K(-250.2, 658.8), K(-253.0, 658.8)]  # the road: a launch
rock("r6_roof", R6ROOF, 723, skin="riscos_face_high", amp=0.12)  # lip, a 28 degree pitch, a 36 degree pitch
# The plug at the deck's west end: the last chalk (grip; a8 starts beside it).
rock("plug", [K(-253.0, 686.0), (-251.6, 685.85), K(-250.0, 686.1), T(-250.0, 688.0), T(-250.9, 688.04), T(-251.7, 687.92),
              (-252.5, 687.95), (-253.3, 687.3), K(-253.4, 686.6)], 724, kind="rock", skin="riscos_face_high", amp=0.1)  # a broken block of chalk

# ================================================================ LA TORRE (x -210..-204, y 578..677)
# A sea stack: chalk in stacked, fractured blocks, each block's face standing a little proud of or back from the last,
# notched where a bed came out, bulging where a hard one stands; its alcoves and windows ragged caves, the shaft and the
# chimney one natural crack. The east face drops over the throat and only ever steps back (west) of x -204, so a miss
# from La Cornisa is still the whole mountain. Floors are laid in afterwards as grip.
TOWER = [  # from the foot of the west face, up it, over the top and down the east face
    K(-211.1, 577.4), (-210.75, 578.4), (-210.35, 579.0), K(TW, 579.4), (TW, 581.4), (-209.55, 581.8), (-209.35, 582.4),
    (-209.6, 582.75), K(TW, 583.0), (TW, 584.6), (-209.45, 585.0), (-209.3, 585.6), (-209.65, 586.05), K(TW, 586.3),
    K(TW, 588.2), (-210.12, 589.0), K(TW, 589.8),  # the crack (7.1): its lips stand proud of blank rock scooped back between
    (-210.15, 594.0), (-210.6, 594.45), (-210.55, 594.85), (-209.75, 595.4), (-209.25, 596.6), (-209.5, 598.2), (-210.05, 599.4),
    # (a brow over R1; a notch where a bed came out)
    (-210.6, 600.6), (-211.3, 602.0), (-211.9, 604.2), (-211.6, 606.4), (-210.7, 607.4), (-211.4, 608.8), (-211.9, 610.6),
    (-210.9, 612.0), (-209.9, 613.0), (-209.5, 614.6), (-210.0, 616.0), (-210.35, 617.8), (-210.0, 619.2),  # two blocks stood out
    K(TW, 623.8), (TW, 628.6), (-210.5, 629.8), (-211.1, 631.2), (-210.6, 632.4), K(TW, 632.6), K(TW, 639.4), K(TW, 642.4), (-210.3, 643.4),  # the window; under the vault
    (-209.85, 644.3), (-210.1, 645.6), K(-210.0, 646.6), K(TW, 649.0), K(TW, 653.8),  # over the tunnel; the corbel; the upper window
    (-211.4, 657.4), (-212.3, 658.4), (-211.9, 660.6), (-211.5, 662.3), (-212.0, 664.2), (-211.2, 665.4), (-210.9, 666.2), (-210.6, 668.0),
    (-210.5, 669.6), (-210.2, 671.0), K(TW, 671.8), K(TW, 674.0), K(-207.0, 674.0), K(-207.0, 675.5),
    # (the west fin: its foot flared, its face tapering in; R9; over the shaft, cut away)
    (-206.0, 675.6), (-205.8, 677.3), (-204.6, 676.9), (-204.5, 676.2), (-203.6, 676.8), (-203.4, 676.3), (-204.0, 675.2),
    (-203.9, 673.6), (-203.2, 672.4), (-203.6, 671.2), (-204.3, 670.8), (-203.6, 669.0),  # the crown: a tilted block and a snapped slab
    K(-204.1, 668.0), (TE, 663.8), (-203.6, 662.4), (-203.1, 660.4), (-203.3, 658.6), (-203.6, 657.0), K(-203.6, 656.6),  # the porch's mouth; under it; the upper window
    (TE, 654.0), (-204.1, 652.0), (-204.3, 650.2), (-205.6, 649.8), (-205.9, 648.2), (-205.5, 646.2), (-204.7, 645.9),
    (-204.9, 644.4), (-204.6, 643.2), (-205.0, 642.6), K(TE, 642.4), K(TE, 637.15), K(TE, 626.2),  # the stair tunnel's east mouth; the cornice's root; the window's east mouth
    (TE, 623.8), (-204.4, 622.4), (-204.9, 620.6), (-205.9, 619.4), (-206.9, 617.6), (-206.5, 615.2), (-206.9, 613.8),
    (-207.3, 611.6), (-207.5, 609.0), (-207.3, 606.6), (-206.9, 604.2), (-206.4, 602.0), (-204.3, 601.2),
    (-204.7, 599.8), (-204.2, 598.2), (-204.6, 596.6), (-205.4, 596.0), (-205.7, 594.8), (-205.2, 593.4), (-205.0, 591.6),
    (-205.5, 589.8), (-206.5, 588.6), (-206.2, 586.0), (-205.4, 583.8), (-204.5, 582.0), (-204.2, 580.0), (-204.3, 578.4),
    K(-204.25, 577.6),  # the east face in blocks: a block stood out at 596-601, a wall by R1, an undercut, a flared foot
]


def _tower_clamp(q):
    x, y = q
    if y < 626.2 and x > TE:
        x = TE  # the east face only steps back: a miss from La Cornisa is the whole mountain
    if 591.0 < y < 594.4 and x < -210.1:
        x = -210.1  # the vultures' round passes the west face here (the brow over R1 stands above it: checked)
    if 595.0 < y < 600.0 and x < -210.1:
        x = -210.1
    return (x, y)


tower = rock("tower", TOWER, 731, amp=0.28, poly=True, clamp=_tower_clamp)
# THE CAVES (each cut 0.2 under its floor, so the grip floor stands proud of the slick)
R1_CAVE = [K(-210.6, 589.8), (-206.5, 589.8), (-206.2, 590.6), (-206.45, 591.6), (-207.0, 592.7), (-207.4, 593.6),
           (-208.3, 594.15), (-209.3, 593.95), K(-210.6, 593.8)]  # R1: the alcove, its back leaning in, its roof tilted down west  # R1: the alcove at the crack's top, its roof leaning in
R4_CAVE = [K(-210.6, 623.8), K(-203.4, 623.8), K(-203.4, 626.2), (-204.6, 626.2), (-205.6, 626.6), (-206.5, 627.0),
           (-206.8, 626.7), (-207.6, 626.8), (-207.9, 627.4), (-208.9, 627.9), (-209.8, 628.3), K(-210.6, 628.6)]  # a slab roof  # R4: the window, its low east lintel
R5_CAVE = [K(-203.4, 637.0), (-206.9, 637.05), (-207.25, 637.5), K(-207.45, 637.95), (-208.4, 637.95), (-208.75, 638.6),
           K(-209.0, 639.45), K(-210.6, 639.45), (-210.6, 642.6), (-209.8, 642.2), (-208.8, 643.4), (-207.7, 644.1),
           (-206.7, 643.4), (-205.6, 643.3), (-204.9, 642.75), K(-203.4, 642.4)]  # R5: the stair tunnel, a rising cleft
R7_CAVE = [K(-210.6, 653.8), K(-203.0, 653.8), (-203.0, 656.6), (-204.2, 657.0), (-204.6, 657.9), (-205.6, 657.4), (-206.0, 658.4),
           (-205.7, 659.6), (-206.3, 661.0), (-205.6, 662.6), (-205.8, 663.6), (-205.9, 665.9),  # the shaft's east wall
           (-205.95, 666.2), (-205.6, 667.3), (-206.0, 668.2), (-206.0, 668.6), (-205.65, 669.6), (-206.0, 670.7),  # the chimney's: it only
           (-206.0, 671.1), (-205.75, 672.4), (-205.5, 673.4), (-205.9, 674.2), (-206.0, 675.4), K(-206.3, 677.6),  # ever widens between its bands
           (-208.2, 677.6), (-208.2, 671.6), (-208.5, 670.7), (-208.2, 669.8), (-208.2, 669.4), (-208.55, 668.2),
           (-208.2, 667.2), (-208.2, 666.8), (-208.45, 665.6), (-208.45, 664.2), (-208.1, 662.6), (-208.6, 661.0),
           (-207.95, 659.6), (-208.2, 658.0), (-208.9, 657.0), (-209.9, 657.4), (-210.6, 656.8), K(-212.6, 656.8)]  # R7 and the shaft
PORCH = [K(-206.0, 663.8), K(-203.0, 663.8), (-203.0, 668.6), (-204.4, 668.1), (-205.5, 667.4), (-205.2, 666.4),
         (-205.5, 665.7), K(-206.0, 665.7)]  # the porch: a slab roof falling west onto the tooth, its back leaning  # the porch (7.8 lands here) and the tooth over its inner end
R9 = [(-210.6, 671.7), (-209.9, 671.75), (-209.2, 671.6), (-208.6, 671.72), (-208.05, 671.65), (-208.05, 677.6),
      (-210.6, 677.6)]  # the west fin stops at 672: R9 (its broken top under the strip)
_ch = [rag(R1_CAVE, 741, amp=0.2), rag(R4_CAVE, 742, amp=0.2), rag(R5_CAVE, 743, amp=0.2), rag(R7_CAVE, 744, amp=0.06, pins=False),
       rag(PORCH, 745, amp=0.12), R9]
holes = [Polygon(h).buffer(0) for h in _ch]
for nm, c in zip(("r1_cave", "r4_cave", "r5_cave", "r7_cave", "porch_cave", "r9"), _ch):
    MASSES.append((nm, None, [], [tuple(p) for p in c]))


def _tower_skin(p):
    """The tower's pieces by their bottom."""
    y0 = p.bounds[1]
    return "riscos_stack_low" if y0 < 624.0 else ("riscos_stack_mid" if y0 < 656.0 else "riscos_stack_top")


cut(tower, holes, skin_by=_tower_skin)
# floors (grip): each uneven, with ragged ends
top_strip("r1", TW, -206.5, 590.0, 751, t=0.4, skin="riscos_stack_low")
top_strip("r4", TW, TE, 624.0, 752, t=0.4, skin="riscos_stack_low")
top_strip("r5a", -207.1, TE, 637.2, 753, t=0.25, skin="riscos_stack_mid", tilt=4.5)  # R5: three worn treads up to the west,
top_strip("r5b", -208.6, -207.3, 638.1, 754, t=0.18, skin="riscos_stack_mid", tilt=-5.0)  # each tilted its own way, white only on top
top_strip("r5c", TW, -208.9, 639.6, 755, t=0.18, skin="riscos_stack_mid", tilt=3.5)
top_strip("r7", -216.0, TE, 654.0, 756, t=0.5, skin="riscos_stack_mid")  # R7 and its west balcony
# the balcony's corbel: a fractured overhang tapering back into the face
rock("corbel", [K(-216.1, 653.6), K(-210.0, 653.6), (-210.0, 646.6), (-210.6, 646.2), (-211.9, 646.3), (-212.3, 647.0),
                (-212.6, 647.9), (-213.6, 649.4),
                (-213.4, 650.6), (-214.8, 651.3), (-215.6, 652.4), (-216.4, 653.0)], 757,
     skin="riscos_stack_mid", amp=0.12)  # three stepped blocks
A.ledge(-203.9, -202.8, 654.0, "plank", t=0.25)  # the perch plank out of R7's east mouth
top_strip("porch", -206.0, -202.5, 664.0, 758, t=0.5, skin="riscos_stack_top")  # the porch: 3.5 m, 1.5 of it out over the throat
rock("porch_corbel", [K(-204.7, 663.6), (-202.55, 663.6), (-202.75, 663.0), (-203.3, 662.35), (-204.05, 661.4), K(-204.7, 661.0)], 759,
     skin="riscos_stack_top", amp=0.08)
top_strip("r9", TW, -208.2, 672.0, 760, t=0.3, skin="riscos_stack_top")  # R9: the west fin's top

# ================================================================ 7.1 EL BALCON (D2, S)
# Walk the Balcon east (22 m) to the tower's foot and climb its cracked west face: three lengths of crack with blank
# rock between (1.6, 1.7, 1.8 m reaches) to the alcove R1. The first gust blows WEST, off the wall, 1.5 s in every 5:
# it peels a loose climber back onto the Balcon. The streamers stand at the zone's two edges.
for k, (y0, y1) in enumerate(CR):  # each lip a broken edge of fresh chalk standing 15 cm proud of the crack
    rock("crack_lip_%d" % k, [(TW + 0.15, y0), (TW + 0.15, y1), S(TW - 0.15, y1), (TW - 0.15, y0)], 761 + k, kind="rock",
         skin="riscos_stack_low", amp=0.1, chamfer=0.09, pins=False)
A.wind((-221, 578, TW, 592), (-2.5, 0.0), gust={"on": 1.5, "off": 3.5, "phase": 0.0, "warn": 1.0})
A.challenge("7.1", "El Balcón", (-228.0, 578.0), 2, "S",
            moves=[["reach", [TW, 581.4], [TW, 583.0]], ["reach", [TW, 584.6], [TW, 586.3]],
                   ["reach", [TW, 588.2], [TW, 590.0]]])
A.cam((-232, 574, -204, 588), half_h=6.0, bias=(3.0, -1.5))  # the town below, low in the frame

# ================================================================ 7.2 NIDOS (D3, A)
# Two vultures fly one closed round, half a lap apart (67 m at 4 m/s: one every 8.4 s). Stand on R1's lip, take the
# legs as they pass 2 m over it, hang for 28 m of gap, and let go when your feet brush R2 (the bird passes 2.1 m over
# the nest ledge, under the dead tree's trunk). Let go early: the slab under you is slick and tips you onto the Balcon.
VLOOP = [(-211.0, 592.0), (-217.0, 594.8), (-226.0, 599.0), (-233.0, 601.6), (-239.0, 602.1),
         (-237.6, 603.9), (-229.0, 607.5), (-219.0, 605.0), (-212.6, 597.5), (-211.0, 592.0)]
VSHAPES = [(box_pts(0.0, -0.25, 0.28, 0.5), "bone"),  # the legs: the only grip
           (box_pts(0.0, 0.4, 1.1, 0.6), SL)]  # the body: dark, no hold


def vulture(mid, pts, phase, mode="loop", wait=0.0):
    A.mover(mid, pts[0], VSHAPES, {"type": "path", "pts": [list(p) for p in pts], "speed": 4.0, "mode": mode,
                                   "phase": phase, "wait": wait, "trigger": "none"}, model="vulture_flying")


vulture("vulture1", VLOOP, 0.0)
vulture("vulture2", VLOOP, 8.4)
A.challenge("7.2", "Nidos", (-208.5, 590.0), 3, "A")
A.cam((-245, 588, TW, 611), half_h=11.5, bias=(0.0, -2.0))

# ================================================================ 7.3 ARBOL SECO (D3, A)
# A dead tree rooted at R2's back, leaning 37 degrees off plumb out over the Balcon: 24 m of trunk. Its lower 8 m is
# bleached grip. The middle 11.5 m is a lightning scar, black and glossy: eight branch stubs cross it, side to side
# (1.72 m apart). The top is grip again, and then the last two branches: the first is rotten (1.2 s), the second
# brittle (0.8 s), and from its tip the keyhole's sill is 1.35 m away. (The tree is natural already: its held trunk is
# the outline of the remade riscos_dead_tree, Top Dog Kit source/riscos_dead_tree_shapes.json meta.outline.)
TR, TD = (-243.0, 599.8), (0.6, 0.8)


def tp(s, off=0.0):
    return (TR[0] + TD[0] * s - TD[1] * off, TR[1] + TD[1] * s + TD[0] * off)


TREE = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "riscos_dead_tree_outline.json")))
for _part, _kind in (("lower", "bone"), ("scar", SL), ("top", "bone")):
    A.solid([tuple(p) for p in TREE[_part]], _kind, skin="riscos_dead_tree")
STUBS = [tp(8.8 + 1.4 * i, 0.5 if i % 2 == 0 else -0.5) for i in range(8)]
for _sx, _sy in STUBS:  # (each a branch's broken root, bleached: riscos_tree_stub, its origin the stub's centre)
    A.hold(_sx, _sy, 0.22, "bone", skin="riscos_tree_stub")
    A.deco("riscos_tree_stub", round(_sx, 3), round(_sy, 3), z=0.0, size=(0.44, 0.44, 2.4), tone="bone", skin=True)
A.beam(tp(24.0), (-226.5, 621.0), 0.22, "rotten", skin="riscos_branch_break_a")
A.deco("riscos_branch_break_a", round((tp(24.0)[0] - 226.5) / 2, 3), round((tp(24.0)[1] + 621.0) / 2, 3), z=0.0,
       size=(2.9, 0.22, 2.4), tone="bone", skin=True)
A.beam((-226.2, 621.3), (-224.7, 623.0), 0.2, "brittle", skin="riscos_branch_break_b")
A.deco("riscos_branch_break_b", -225.45, 622.15, z=0.0, size=(2.3, 0.2, 2.4), tone="bone", skin=True)
A.challenge("7.3", "Árbol Seco", (-240.5, 600.0), 3, "A",
            moves=chain([tp(8.0)] + STUBS + [tp(19.6)]) + [["reach", [-226.5, 621.0], [-226.2, 621.3]],
                                                             ["reach", [-224.7, 623.0], [-223.8, 624.0]]])

# ================================================================ 7.4 PUENTE ROTO (D4, A)
# A fin of rock hangs from the arch's crown (x -223..-220): a flint-banded blade tapering to a broken point, its top R3,
# the keyhole's floor. The bridge ran from the keyhole to the tower's window (R4), 10 m: it was cut in the middle and
# its two halves hang down the two walls, 1.5 m off each, 7.1 m apart, each 5.3 m of rope with its last board still
# tied on. Down the west half, swing it, let go: 7.1 m across (still air, from a dead hang: 4.6 m/s, F2).
pin((-223.8, 624.0), (TW, 578.0), (-210.2, 639.6))
rock("keyfin", [(-223.95, 623.6), (-224.3, 622.4), (-224.0, 621.0), (-224.6, 619.6), (-225.0, 618.2), (-225.2, 616.8),
                (-225.5, 616.0), (-223.6, 615.5), (-222.9, 616.4), (-221.9, 617.4), (-221.4, 619.0), (-220.8, 620.4),
                (-220.5, 621.6), (-220.2, 622.9), K(-219.85, 623.6)], 771, skin="riscos_keyfin", amp=0.12)
top_strip("r3", -223.8, -220.0, 624.0, 772, t=0.4, skin="riscos_keyfin")  # R3: the keyhole's floor and its sill
A.ledge(-220.0, -218.5, 624.0, "plank", t=0.25, skin="riscos_deck_stub")  # what is left of the deck, west
A.ledge(-211.5, TW, 624.0, "plank", t=0.25, skin="riscos_deck_stub")  # ... and east
BOB = {"w": 1.2, "h": 0.14, "mass": 3.0, "kind": "plank", "model": "riscos_bridge_board"}
_bw = A.rope("bridge_w", (-218.55, 623.7), 5.3, kind="rope", bob=dict(BOB))
_be = A.rope("bridge_e", (-211.45, 623.7), 5.3, kind="rope", bob=dict(BOB))
_bw["wide"] = 0.3
_be["wide"] = 0.3
_bw["ladder"] = {"w": 0.3, "missing": [2, 5, 6]}
_be["ladder"] = {"w": 0.3, "missing": [3, 4, 8]}
A.challenge("7.4", "Puente Roto", (-221.8, 624.0), 4, "A",
            moves=[["fling", [-218.55, 619.0], [-211.45, 619.6], "F2"]])
A.cam((-245, 611, TW, 630), half_h=11.0, bias=(0.0, -3.0))

# ================================================================ 7.5 LA CORNISA (D4, X)
# Out of R4's east mouth, past the Balcon's edge. A cornice juts 9 m east from the tower: a hard bed like a hat's brim,
# thick at its root and thinning to a great flint nose; under its roof seven knobs of its flint seam (1.5 to 1.7 m
# apart) hand over hand, the roof between them hanging in lumps; a crosswind blowing OUT (3.5 m/s2, 2.2 s on, 2.3 off)
# swings your legs to the east. Round the nose by its grip knob, then six iron pegs up its slick 40 degree back to R5.
# Under all of it: 47 m of air, the shrub, and La Garganta.
_cx = [-203.0, -202.25, -201.5, -200.75, -200.0, -199.15, -198.3, -197.55, -196.8, -196.2, -195.6]
_LUMPS = [0.0, -0.32, 0.0, -0.18, 0.0, -0.41, 0.0, -0.22, 0.0, -0.3, 0.0]  # (each lump its own depth: no serration)
_cx = [-203.0, -202.35, -201.5, -200.85, -200.0, -199.1, -198.3, -197.4, -196.8, -196.25, -195.6]
_cu = [(x, roof_y(x) + d) for x, d in zip(_cx, _LUMPS)]  # lumps between knobs
CORNICE = [K(TE, 626.2), K(-203.55, roof_y(-203.55) + 0.02)] + [K(*q) for q in _cu] + \
          [K(-195.4, roof_y(-195.4) - 0.1), (-194.5, 627.9), (-194.3, 628.9), T(-194.85, 629.65)] + \
          [T(x, round(brim_y(x) + b, 3)) for x, b in ((-195.65, 0.22), (-196.3, 0.0), (-196.95, 0.3), (-197.6, 0.0), (-198.25, 0.18),
                                                      (-198.9, 0.0), (-199.3, -0.12), (-199.45, 0.0), (-199.55, 0.0), (-200.2, 0.0), (-200.85, 0.22),
                                                      (-201.5, 0.0), (-202.15, 0.34), (-202.8, 0.0), (-203.4, 0.16))] + \
          [K(TE, 637.15)]  # the back bulges 0.2 to 0.35 between the pegs, like a hat's crown
rock("cornice", CORNICE, 781, skin="riscos_brim", amp=0.05)
A.solid([(-196.0, 627.6), (-195.1, 627.25), (-194.4, 627.15), (-194.0, 627.65), (-194.05, 628.3), (-194.4, 629.3), (-195.2, 629.9), (-196.0, 629.2)], "rock",
        skin="riscos_brim")  # the nose: a snapped block of flint turned down


def flint(x, y, r=0.22, box=None, stem="riscos_flint_knob"):
    """A knob of flint in its white rind (its origin its foot). Its look is the stem's model (until the remake's own
    knob lands, the old pass's riscos_flint_knob, a small held piece judged again in the scene rounds)."""
    if box:
        A.box(x, y, box[0], box[1], "rock", skin=stem)
    else:
        A.hold(x, y, r, "rock", skin=stem)
    A.deco(stem, round(x, 3), round(y - (box[1] / 2 if box else r), 3), z=0.0, size=(0.4, 0.4, 0.4), tone="bone", skin=True)


flint(-204.5, 625.95, box=(0.4, 0.5), stem="riscos_flint_knob_shade")  # the first knob, hanging in the mouth
for _x, _y in ROOF:
    flint(_x, _y, stem="riscos_flint_knob_shade")
for _x, _y in PEGS:  # (the kit's iron_peg: a square hammered head on a plate)
    A.hold(_x, _y, 0.2, "iron", skin="iron_peg")
    A.deco("iron_peg", round(_x, 3), round(_y - 0.05, 3), z=0.0, size=(0.14, 0.23, 0.4), tone="iron", skin=True)
A.wind((TE, 616, -190, 640), (3.5, 0.0), gust={"on": 2.2, "off": 2.3, "phase": 0.0, "warn": 0.8})
A.challenge("7.5", "La Cornisa", (-207.0, 624.0), 4, "X",
            moves=chain([(-204.3, 624.0), (-204.5, 625.8)] + ROOF + [(-194.45, 628.6), (-195.1, 629.8)] + PEGS
                        + [(TE, 637.2)]))
A.cam((TE, 612, -186, 646), half_h=13.0, bias=(2.0, -5.0))

# ================================================================ EL ARCO and EL OJO
# The arch in two masses with a 4 m hole between them (El Ojo, x -228..-224). West of the hole its top is the boulder
# gully (three slick treads at 35 degrees, two undercut risers); east of it a slick counter-slope (33 degrees) falls from
# the tower's stair tunnel. Both pour into the hole: whatever slides ends on the Balcon, 52 m down. The arch's underside
# is a ragged vault (the intrados) hung with broken blocks; the treads and the counter-slope keep their lines within
# 3 cm (the boulders' road).
G0 = (-228.0, 631.2)  # the gully's foot: the hole's west lip
# (12-09: the treads were three of one pitch, the risers two of one height: a staircase. Now each its own, F2 where it was.)
TREADS = [(5.6, 3.92), (4.4, 3.82), (6.0, 3.26)]  # (across, up): 35 (the launch over El Ojo), 41 and 28.5 degrees
RISES = [2.6, 2.8]
F1 = (G0[0] - TREADS[0][0], G0[1] + TREADS[0][1])  # foot of riser 1 = floor of nook 1
L1 = (F1[0], F1[1] + RISES[0])  # lip 1
F2 = (L1[0] - TREADS[1][0], L1[1] + TREADS[1][1])
L2 = (F2[0], F2[1] + RISES[1])
GT = (-244.0, 647.6)  # the gully's top = R6's lip
west = [(-238.5, 626.0), (-236.9, 626.3), (-235.6, 625.55), (-234.1, 625.95), (-233.4, 627.4), (-231.6, 627.9),
        (-230.6, 627.3), (-229.5, 628.1), (-228.3, 629.3), (-228.05, 630.2), G0]  # 0..10 the vault's underside, a hung block, El Ojo's west lip
_tr = []
west[-1] = T(*G0)  # tread 1 (a road: it sags, and has one hop)
# EL OJO'S WEST LIP TURNED UP (12-09, the boulder probe): a lip of hard flint 0.25 m proud at the tread's foot, so a boulder
# leaves it rising, strikes the counter-slope and falls back into the hole, as on the old course (flat off the remade
# treads they flew across under the counter-slope's lip, into 7.4's keyhole)
west += [T(-228.12, 631.62), T(-228.55, 631.8)]
west += road(G0, F1, sag=0.13)[1:]
for F, L, rise, deep, form in ((F1, L1, RISES[0], 1.9, "lip"), (F2, L2, RISES[1], 1.67, "slab")):
    if form == "lip":  # nook 1: a deep undercut under an overhung lip, its back broken
        west += [S(*F), (F[0] - deep * 0.55, F[1] - 0.05), (F[0] - deep, F[1] + 0.12), (F[0] - deep - 0.25, F[1] + 0.8),
                 (F[0] - deep + 0.1, F[1] + 1.5), S(F[0] - deep - 0.1, F[1] + rise - 0.25), (F[0] - deep * 0.5, F[1] + rise - 0.2),
                 (F[0] - 0.25, F[1] + rise - 0.4), (F[0] + 0.25, F[1] + rise - 0.3), T(F[0] + 0.1, L[1])] + road(L, F2, sag=0.13)
    else:  # nook 2: under a leaning slab step, its roof a tilted plate (the tea cave's door at its back)
        west += [S(*F), (F[0] - deep, F[1] - 0.02), S(F[0] - deep, F[1] + 2.35), (F[0] - deep * 0.4, F[1] + 2.55),
                 (F[0] - 0.1, F[1] + rise - 0.25), (F[0] + 0.05, F[1] + rise - 0.6), T(*L)] + road(L, GT, sag=0.14, at=0.45)
west += [K(*GT)]  # (hidden: the face's line back down)
pin(*[(F[0] + 0.02, F[1] + min(r - 0.35, 2.25)) for F, r in ((F1, RISES[0]), (F2, RISES[1]))], *[(F[0] + 0.2, F[1] + 0.45) for F in (F1, F2)])
rock("arch_west", west, 791, skin="riscos_arch_west", amp=0.2)
EAST_MASS = [T(-224.0, 630.5)] + road((-224.0, 630.5), (-218.6, 633.0), sag=0.2, hop=0.1) + [T(-218.6, 633.0), T(-218.45, 633.4)] + road((-218.45, 633.4), (-214.2, 636.0), sag=0.13, hop=0.06, at=0.5) + [T(-214.3, 635.75), T(-214.15, 636.1)] + road((-214.2, 636.0), (-211.9, 637.6), sag=0.17, hop=0.0, at=0.5) + [T(-211.9, 637.6), T(-210.95, 638.3), K(TW, 639.6), K(TW, 632.6),  # the counter-slope, four facets
             (-211.3, 632.9), (-212.6, 632.3), (-213.4, 631.2), (-214.6, 631.0), (-215.2, 631.6), (-216.7, 632.0),  # the vault,
             (-218.2, 631.6), (-219.3, 630.6), (-219.9, 629.4), (-220.4, 628.8), (-221.4, 628.6), (-222.5, 629.0),  # a block hung in it
             (-223.1, 628.7), (-223.4, 627.9), (-223.8, 627.4), (-224.3, 628.2), (-224.2, 629.4)]
# (the keyhole's roof; El Ojo's east lip hanging a tooth of flint to 627.4 (12-09, the boulder probe): a boulder off the
# gully strikes it and falls through the hole, never on into the keyhole; R3's sill keeps 3.4 m under it)
rock("arch_east", EAST_MASS, 792, skin="riscos_arch_east", amp=0.15)
# (The gully's tread knobs, pockets and lips are in 7.6.)

# ================================================================ 7.6 DESPRENDIMIENTO (D4, A)
# Boulders come down in waves of three every 9 s (a rumble 1.2 s before): off R6's roof, down the three treads, over the
# two lips, across El Ojo into the counter-slope and back into the hole. CROSS it: from R5's west mouth, hand over hand
# down an old rock-fence rail (three timbers, 1.5 m gaps) that hangs 2.8 m over the counter-slope and out over the hole,
# where your feet are in the boulders' road. CLIMB it: knobs up each tread (1.6 m apart), and under each lip a pocket
# (grip floor, 2 m of roof) the boulders jump.
RAIL = [((-210.4, 641.3), (-216.5, 638.2)), ((-217.9, 637.0), (-222.6, 633.9)), ((-224.0, 633.9), (-228.7, 633.5))]  # (rail c as it was: over El Ojo the boulders pass 2 cm under it)
for (p0, p1), sk in zip(RAIL, ("riscos_fence_rail_a", "riscos_fence_rail_b", "riscos_fence_rail_c")):
    A.beam(p0, p1, 0.25, "wood", skin=sk)


def tread(top_east, k, n=3, gap=1.3, start=1.2):
    """Knobs up tread k from its east (low) end, each seated on the road's real surface (its sag and hop: 12-09, the
    boulder probe: a knob left on the straight line stood 0.12 m proud of the sag and stopped the boulders)."""
    sl = TREADS[k][1] / TREADS[k][0]
    far = (top_east[0] - TREADS[k][0], top_east[1] + TREADS[k][1])
    prof = next((v for (a, b), v in ROADS.items() if math.dist(a, top_east) < 0.2 and math.dist(b, far) < 0.2), ((0, 0), (1, 0)))

    def off(u):
        for (ua, oa), (ub, ob) in zip(prof, prof[1:]):
            if ua <= u <= ub:
                return oa + (ob - oa) * (u - ua) / max(ub - ua, 1e-9)
        return 0.0
    out = []
    for i in range(n):
        dx = start + gap * i
        o = off(dx / TREADS[k][0]) / math.cos(math.atan(sl))  # (the normal offset, measured upright)
        out.append((round(top_east[0] - dx, 3), round(top_east[1] + sl * dx + 0.1 + o, 3)))
    return out


def nose_y(F, rise):
    """The height of a lip's nose knob over its nook's floor."""
    return F[1] + min(rise - 0.35, 2.25)


# (12-16: the two blocks as their model draws them, riscos_arch_west: chipped, a tilted top; they read as rolls)
STEPS = [[(-233.72, 634.906), (-233.689, 634.872), (-233.111, 634.915), (-233.02, 635.0), (-233.045, 635.24), (-233.125, 635.3),
          (-233.15, 635.535), (-233.6, 635.6), (-233.64, 635.49), (-233.72, 635.45)],
         [(-238.12, 641.337), (-238.067, 641.294), (-237.526, 641.334), (-237.43, 641.42), (-237.455, 641.7), (-237.55, 641.79),
          (-237.6, 642.015), (-238.03, 641.965), (-238.06, 641.83), (-238.12, 641.79)]]
T1, T2, T3 = tread(G0, 0, gap=1.45, start=1.9), tread(L1, 1, gap=1.2, start=0.8), tread(L2, 2, n=4, gap=1.4, start=0.8)
route = [(-210.2, 639.6), RAIL[0][0]]
moves76 = chain(route) + [["reach", list(RAIL[0][1]), list(RAIL[1][0])], ["reach", list(RAIL[1][1]), list(RAIL[2][0])]]
moves76 += chain([RAIL[2][1]] + T1 + [(F1[0] + 0.3, F1[1] + 0.1)])
for F, L, KN, end, rise in ((F1, L1, T2, (F2[0] + 0.3, F2[1] + 0.1), RISES[0]), (F2, L2, T3, GT, RISES[1])):
    top_strip("pocket", F[0] - 1.67, F[0] + 0.2, F[1] + 0.1, 793 + int(F[1]), t=0.3, skin="riscos_arch_west")  # the pocket's floor
    A.solid(STEPS[F is F2], "rock", skin="riscos_arch_west")  # a chipped block at its mouth (held top + 0.45 at F + 0.2)
    flint(F[0] + 0.02, nose_y(F, rise), r=0.25)  # the lip's nose
    moves76 += chain([(F[0] + 0.2, F[1] + 0.45), (F[0] + 0.02, nose_y(F, rise))] + KN + [end])
for _x, _y in T1 + T2 + T3:
    flint(_x, _y)
for ph in (0.0, 0.8, 1.6):
    A.spawner("boulder", (-249.2, 660.3), 9.0, vel=(2.0, -1.0), phase=ph, r=0.55, life=9.0, warn=1.2, mass=40.0)
A.challenge("7.6", "Desprendimiento", (-205.5, 637.2), 4, "A", moves=moves76)
A.cam((-250, 630, TW, 647), half_h=10.5, bias=(0.0, -1.0))
A.effect("dust", (-250, 630, -222, 660), density=0.5)

# ================================================================ 7.7 LOS BURROS (D3, A)
# Three burros: one at the back of R6, two on the tops of two needles that stand out of the arch with nothing under
# them. Grabbing one throws you at its kick velocity. K2 and K3 top out 2.0 m above where they land and come down at
# about 45 degrees; K1 is flatter (1.0 m, 27 degrees) to pass under R6's roof lip. Each lands 1.7 m short of the next
# burro (which is the backstop: overshoot into it and it kicks you on).
#   K1 from (-247.4, 648.7), v (5.19, 4.36): apex 652.1 at x -239.3, lands (-234.9, 651.1) after 2.41 s
#   K2 from (-233.1, 651.1), v (2.80, 4.84): apex 655.3 at x -228.2, lands (-224.9, 653.3) after 2.93 s
#   K3 from (-223.1, 653.3), v (3.44, 4.61): apex 657.1 at x -217.4, lands (-213.3, 655.1) after 2.85 s
BURRO = [(box_pts(-0.25, 0.85, 1.8, 0.7), "wood"), (box_pts(-0.45, 0.25, 0.2, 0.5), "wood"), (box_pts(0.45, 0.25, 0.2, 0.5), "wood")]


def kick_v(p0, p1, over=2.0):
    vy = math.sqrt(2 * 2.79 * (p1[1] - p0[1] + over))
    t = vy / 2.79 + math.sqrt(2 * over / 2.79)
    return [round((p1[0] - p0[0]) / t, 2), round(vy, 2)]


for i, (at, p0, p1, over) in enumerate((((-247.6, 647.6), (-247.4, 648.7), (-234.9, 651.1), 1.0),
                                        ((-233.3, 650.0), (-233.1, 651.1), (-224.9, 653.3), 2.0),
                                        ((-223.3, 652.2), (-223.1, 653.3), (-213.3, 655.1), 2.0))):
    A.mover("burro%d" % (i + 1), at, BURRO, {"type": "still"}, hold={"type": "kick", "v": kick_v(p0, p1, over), "take": {"burst": "straw", "scale": 0.7}}, model="burro",
            model_flip=True)  # (the burros face west: the kit's faces +x)
# The needles' tops: each a flat-topped spire of chalk, its sides fracturing in to a snapped point 3.5 to 4 m down (its
# body goes on down behind, to the arch's back: the dress's).
for (x0, x1, y), _ns, sd in zip(((-236.0, -232.6, 650.0), (-226.0, -222.6, 652.2)), "ab", (801, 803)):
    top_strip("needle_" + _ns, x0, x1, y, sd, t=0.5, skin="riscos_needles")
    if _ns == "a":  # a hoodoo's cap: wider than its neck, overhung all round, the neck broken off on a fracture line
        ctrl = [(x0 - 0.05, y - 0.4), (x0 - 0.3, y - 0.85), (x0 + 0.05, y - 1.35), (x0 + 0.7, y - 1.55), (x0 + 1.05, y - 2.5),
                (x0 + 1.0, y - 3.3), (x0 + 2.55, y - 3.85), (x0 + 2.6, y - 2.6), (x1 - 0.45, y - 1.6), (x1 + 0.2, y - 1.3),
                (x1 + 0.35, y - 0.8), K(x1 + 0.05, y - 0.4)]
    else:  # a leaning blade's cap: a tilted slab, the blade going down to the west, broken off on a diagonal
        ctrl = [(x0 - 0.05, y - 0.4), (x0 - 0.25, y - 0.95), (x0 + 0.3, y - 1.55), (x0 + 1.6, y - 1.4), (x1 - 0.9, y - 1.25),
                (x1 - 0.2, y - 1.05), (x1 + 0.3, y - 0.65), K(x1 + 0.05, y - 0.4)]  # a flat slab tilted down west
    rock("needle_" + _ns + "_body", ctrl, sd + 1, skin="riscos_needles", amp=0.14)
A.challenge("7.7", "Los Burros", (-245.2, 647.6), 3, "A")
A.cam((-250, 647, TW, 662), half_h=11.0, bias=(3.0, -2.0))

# ================================================================ 7.8 VIENTO A FAVOR (D4, X)
# Everything here is east of the tower, over La Garganta. From R7's east mouth a perch plank; a third vulture beats
# back and forth (pingpong, 1 s hovering at each end) to EL CUERNO, a horn of rock 19 m out: drums of chalk curving up
# out of the throat, its 3 m top worn in beds, its head hooked east. On the horn a snag: its stub, one knot, and a bough end 5.6 m over
# the top to spin on. Then back WEST to the porch, a 3.5 m ledge 4.4 m higher than the bough:
#   the gap: 17.9 m across, 4.4 m up (hold to the porch's lip).
#   still air: 8.0 m/s at 51 degrees (an F5 fling; the arc tops 6.9 m over the bough).
#   with the gust (3.0 m/s2 toward the tower, on 2.5 s in every 7, a whistle 1 s before),
#   letting go as it starts: 5.9 m/s at 73 degrees (F3). With 1 s of gust left: 6.6 m/s.
PERCH = [(-203.2, 656.0), (-198.0, 657.6), (-190.0, 657.4), (-183.5, 656.3)]
vulture("vulture3", PERCH, 0.0, mode="pingpong", wait=1.0)
pin((-182.4, 654.0), (-182.7, 654.0))
rock("horn", [K(-185.25, 653.5), (-181.6, 653.5), (-179.7, 653.2), (-180.2, 652.2), (-180.9, 649.2), (-180.0, 647.6),
              (-180.6, 646.2), (-180.85, 644.2), (-182.4, 643.4), (-182.6, 642.8), (-185.0, 641.6), (-186.6, 641.2), (-186.6, 644.6),
              (-186.9, 646.4), (-186.2, 648.0), (-186.6, 650.2), (-185.7, 652.4), (-185.5, 653.1)], 811, skin="riscos_spire", amp=0.16)
# (the stalk's lit face, its top hooked east over the knot, ending on a tilted bed-break)
top_strip("horn_top", -185.0, -182.0, 654.0, 812, t=0.6, skin="riscos_spire")
A.beam((-182.4, 654.0), (-182.7, 656.7), 0.3, "bone", skin="riscos_snag")  # the snag's stub
A.hold(-183.6, 658.2, 0.2, "bone", skin="riscos_snag")  # a knot
BOUGH, PORCH_LIP = (-184.7, 659.6), (-202.6, 664.0)
A.hold(BOUGH[0], BOUGH[1], 0.25, "bone", skin="riscos_snag")  # the bough, end on: the launch hold
A.wind((-203.5, 648, -172.2, 672), (-3.0, 0.0), gust={"on": 2.5, "off": 4.5, "phase": 0.0, "warn": 1.0})
A.challenge("7.8", "Viento a Favor", (-207.0, 654.0), 4, "X",
            moves=chain([(-182.7, 656.7), (-183.6, 658.2), BOUGH]) + [["fling", list(BOUGH), list(PORCH_LIP), "F5"]])
A.cam((TE, 646, -175, 672), half_h=13.0, bias=(0.0, -4.0))

# ================================================================ 7.9 CHIMENEA DE ROCA (D3, B)
# The tower's top is split: two walls 2.2 m apart (x -208.2 and -206), slick, with pale bands 0.4 m tall. No band is
# within 2 m of the next on the same wall, so it is wall to wall: five lunges of 2.2 m across and 1.0 to 1.4 m up
# (3.1 to 3.4 m/s, F1). The chimney has no floor: under it the shaft drops 10 m into R7, where 7.8 starts.
for y0, y1 in EB:
    A.patch((-206.0, y0), (-206.0, y1), "rock", t=0.24, skin="riscos_stack_top")
for y0, y1 in WB:
    A.patch((-208.2, y0), (-208.2, y1), "rock", t=0.24, skin="riscos_stack_top")
CH = [(-206.0, 666.0), (-208.2, 667.0), (-206.0, 668.4), (-208.2, 669.6), (-206.0, 670.9), (-208.2, 672.0)]
A.challenge("7.9", "Chimenea de Roca", (-204.6, 664.0), 3, "B",
            moves=[["reach", [-206.0, 664.0], [-206.0, 665.85]]] + [["fling", list(CH[i]), list(CH[i + 1]), "F1"] for i in range(5)])
A.cam((TW, 658, TE, 676), half_h=7.0)

# ================================================================ 7.10 LA ESTACION BAJA (D3, B)
# From the fin's top (R9): the pylon platform with a board missing (1.4 m), the bull wheel (7.6 m, one turn in 24 s, its
# east side rising: take the rim at the platform's end, ride it over the top, step off west onto the stage at 677), then
# the scaffold's long brace up to the dock: 12 m at 56 degrees, its middle 2.6 m rotten (1.2 s). Under all of it the
# old catwalk (y 663): a fall lands there, and its east end is a 9 m drop onto R7's balcony. Back to 7.8. (Built
# things: straight.)
A.ledge(-211.6, TW, 672.0, "plank", t=0.25)
A.ledge(-216.2, -213.0, 672.0, "plank", t=0.25)
A.wheel("bullwheel", (-220.2, 675.0), 3.8, 2.5, spokes=6, kind="wood", rim=0.25, model="bull_wheel_76", solid=True)
A.ledge(-229.0, -224.3, 677.0, "plank", t=0.25)
B0, B1 = (-229.0, 677.3), (-235.8, 687.4)
BL = math.dist(B0, B1)


def bp(s):
    return (B0[0] + (B1[0] - B0[0]) * s / BL, B0[1] + (B1[1] - B0[1]) * s / BL)


A.beam(bp(0.0), bp(4.2), 0.3, "wood", skin="riscos_brace_foot")
A.beam(bp(4.2), bp(6.8), 0.3, "rotten", skin="riscos_brace_rotten")
A.deco("riscos_brace_rotten", round(bp(5.5)[0], 3), round(bp(5.5)[1], 3), z=0.0, size=(2.6, 0.3, 2.4), tone="wood", skin=True)
A.beam(bp(6.8), bp(BL), 0.3, "wood", skin="riscos_brace_head")
for x0, x1 in ((-237.0, -229.5), (-228.9, -221.0), (-220.4, -213.0)):
    A.ledge(x0, x1, 663.0, "plank", t=0.25)  # the old catwalk: the catch
# The low station's deck (a8 starts from it): top 688, x -250..-236 (the plug behind it is the high face's).
A.ledge(-250.0, -236.0, 688.0, "plank", t=0.5)
A.challenge("7.10", "La Estación Baja", (-209.2, 672.0), 3, "B",
            moves=[["reach", [-211.6, 672.0], [-213.0, 672.0]], ["reach", [-216.2, 672.0], [-217.16, 672.72]],
                   ["reach", list(bp(4.2)), list(bp(5.5))], ["reach", list(bp(5.5)), list(bp(6.8))]])
A.cam((-240, 662, TW, 690), half_h=9.0, bias=(-2.0, -1.0))

# THE PITS' INSIDES CAN'T BE HELD (note 52): each inside face lined slick under its lip.
A.line_pit(-213.00, -211.60, 672.00)
A.line_pit(-229.50, -228.90, 663.00)
A.line_pit(-221.00, -220.40, 663.00)

# ================================================================ 7.0 THE TEA CAVE (note 68, page 7.0)
# A small room cut into the gully's west mass, the face behind it and R6's block: x -245.4 .. -240.34, 2.4 m tall over
# a grip floor level with the upper pocket's, and a doorway 2.2 m tall through the pocket's back wall.
TEA_DX, TEA_DY = round(F2[0] - 1.67 + 240.34, 3), round(F2[1] + 0.1 - 641.37, 3)  # (it follows pocket 2's floor and back)
TEA_ROOM = [(x + TEA_DX, y + TEA_DY) for x, y in (
    (-245.6, 641.17), (-240.2, 641.17), (-240.32, 642.45), (-240.2, 643.57), (-240.5, 643.57), (-240.75, 643.95),
    (-241.4, 644.65), (-242.5, 644.2), (-243.6, 644.95), (-244.6, 644.4), (-245.3, 643.8), (-245.9, 642.7),
    (-245.7, 641.7))]  # a grotto: its roof broken half a metre and more


def _cut_tea_room():
    from shapely.geometry import box as _bx
    room = Polygon(TEA_ROOM).buffer(0.0)
    keep = []
    for s in A.solids:
        p = Polygon(s["pts"]).buffer(0.0)
        if not p.intersects(room) or p.intersection(room).area < 1e-4:
            keep.append(s)
            continue
        rest_ = p.difference(room)
        pieces = list(getattr(rest_, "geoms", [rest_]))
        out = []
        for g in pieces:
            if g.geom_type != "Polygon" or g.area < 1e-3:
                continue
            if g.interiors:  # (a hole: cut it in two through the room's middle height)
                for half in (_bx(g.bounds[0] - 1, g.bounds[1] - 1, g.bounds[2] + 1, 642.57),
                             _bx(g.bounds[0] - 1, 642.57, g.bounds[2] + 1, g.bounds[3] + 1)):
                    h = g.intersection(half)
                    out += [q for q in getattr(h, "geoms", [h]) if q.geom_type == "Polygon" and q.area > 1e-3]
            else:
                out.append(g)
        for g in out:
            q = dict(s)
            q["pts"] = [[round(x, 3), round(y, 3)] for x, y in list(g.exterior.coords)[:-1]]
            keep.append(q)
    A.solids[:] = keep


_cut_tea_room()


def _part_overlaps():
    """TWO SOLIDS NEVER SHARE A PLACE (the ZFIGHT sweep: until their skins land the game draws both, front faces in one
    plane): each mass gives up what a later solid laid on it covers (a grip top, a crack lip, a pocket's step), so what is
    touched is the same and only one is drawn. Holds, tagged and built pieces are left as they are."""
    from shapely.geometry import box as _bx
    from shapely.ops import unary_union as _uu
    FREE = ("wet", "rock", "root")

    def plain(s):
        return s["kind"] in FREE and "hold" not in s and "tag" not in s and not s.get("ghost") and "z" not in s

    polys = [Polygon(s["pts"]).buffer(0) if plain(s) else None for s in A.solids]
    out = []
    for i, s in enumerate(A.solids):
        p = polys[i]
        if p is None:
            out.append(s)
            continue
        later = [q for q in polys[i + 1:] if q is not None and q.intersects(p) and q.intersection(p).area > 1e-4]
        if not later:
            out.append(s)
            continue
        rest = p.difference(_uu(later))
        pieces = []
        for g in getattr(rest, "geoms", [rest]):
            if g.geom_type != "Polygon" or g.area < 2e-3:
                continue
            if g.interiors:  # (a hole: cut it in two through the hole's middle)
                hy = g.interiors[0].centroid.y
                for half in (_bx(g.bounds[0] - 1, g.bounds[1] - 1, g.bounds[2] + 1, hy),
                             _bx(g.bounds[0] - 1, hy, g.bounds[2] + 1, g.bounds[3] + 1)):
                    h = g.intersection(half)
                    pieces += [q for q in getattr(h, "geoms", [h]) if q.geom_type == "Polygon" and q.area > 2e-3]
            else:
                pieces.append(g)
        for g in pieces:
            q = dict(s)
            q["pts"] = [[round(x, 3), round(y, 3)] for x, y in list(g.simplify(0.002).exterior.coords)[:-1]]
            out.append(q)
    A.solids[:] = out


A.solid([(-244.93, 641.36), (-239.7, 641.38), (-239.736, 641.64), (-240.1, 641.644), (-240.45, 641.612), (-240.9, 641.662), (-241.2, 641.668),
         (-241.75, 641.624), (-242.2, 641.638), (-242.75, 641.666), (-243.1, 641.658), (-243.45, 641.62), (-243.85, 641.612),
         (-244.3, 641.662), (-244.7, 641.645), (-244.96, 641.62)], "rock", skin="riscos_arch_west")  # its floor, level with the
# pocket's and worn uneven, as its model draws it (12-16: it read as a board)
_part_overlaps()

# ================================================================ the bodies behind (the big silhouettes: a7_dress.BODY_CTRL)
def _unruled(pts, push=0.16, lim=1.4):
    """A body's outline made sure of: no edge over lim (a midpoint set out), no three points in a row on one line (the
    middle one set out, the next the other way): a body is seen against the sky."""
    out = []
    n = len(pts)
    for i in range(n):
        a, b = pts[i], pts[(i + 1) % n]
        out.append(a)
        L = math.dist(a, b)
        if L > lim:
            nx, ny = -(b[1] - a[1]) / L, (b[0] - a[0]) / L
            sg = 1 if i % 2 else -1
            out.append(((a[0] + b[0]) / 2 + nx * 0.12 * sg, (a[1] + b[1]) / 2 + ny * 0.12 * sg))
    n = len(out)
    sg = 1
    for i in range(n):
        a, q, b = out[i - 1], out[i], out[(i + 1) % n]
        L = math.dist(a, b)
        if L < 1e-6:
            continue
        d = ((b[0] - a[0]) * (a[1] - q[1]) - (a[0] - q[0]) * (b[1] - a[1])) / L
        if abs(d) < 0.1:
            nx, ny = -(b[1] - a[1]) / L, (b[0] - a[0]) / L
            out[i] = (round(q[0] + nx * push * sg, 3), round(q[1] + ny * push * sg, 3))
            sg = -sg
    return out


def _bodies():
    """Each body broken as rock; the stack's split into its three models along its jagged seams."""
    from shapely.geometry import LineString as _LS
    from shapely.ops import split as _split
    out = []
    for b in a7_dress.BODY_CTRL:
        pts = _unruled(rag(b["pts"], b["seed"], amp=0.28, chamfer=0.12, step=(0.8, 1.1), pins=False, flip=0.85))  # (the big form carries it)
        if not b.get("seams"):
            out.append(dict(b, ctrl=b["pts"], pts=pts))
            continue
        whole = Polygon(pts).buffer(0)
        lines = [[(-400.0, sm[0][1])] + list(sm) + [(0.0, sm[-1][1])] for sm in b["seams"]]
        edges = [[(-400.0, -1000.0), (0.0, -1000.0)]] + lines + [[(-400.0, 3000.0), (0.0, 3000.0)]]
        for k, stem in enumerate(b["stems"]):  # (each band: from the seam under it to the seam over it)
            band = Polygon(edges[k] + edges[k + 1][::-1]).buffer(0)
            pc = whole.intersection(band)
            pcs = sorted(getattr(pc, "geoms", [pc]), key=lambda g: -g.area)
            out.append(dict(b, stem=stem, ctrl=b["pts"], pts=[(round(x, 3), round(y, 3)) for x, y in list(pcs[0].exterior.coords)[:-1]]))
    return out


a7_dress.BODIES[:] = _bodies()

# ================================================================ the dress
a7_dress.TEA_SHIFT[:] = [TEA_DX, TEA_DY]
a7_dress.dress(A)
A.light(a7_dress.TEA_LIGHTS[0][0] + TEA_DX, a7_dress.TEA_LIGHTS[0][1] + TEA_DY, color="#FFB860", rng=4.0, energy=0.9,
        flicker=True)  # the tea cave's lantern
A.light(a7_dress.TEA_LIGHTS[1][0] + TEA_DX, a7_dress.TEA_LIGHTS[1][1] + TEA_DY, color="#FF8A40", rng=3.0, energy=0.8,
        flicker=True)  # and its brazier
A.light(a7_dress.STATION_LIGHT[0], a7_dress.STATION_LIGHT[1], color="#FFD08A", rng=12.0, energy=0.6)  # gold on the station house's west wall
A.follow("riscos_wheel_drum", (-220.2, 675.0), "bullwheel", "spin")  # (the drum turns with the wheel)

if __name__ == "__main__":
    A.save()

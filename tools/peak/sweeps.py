"""
THE SWEEPS (the quality run's phase 0; docs/peak/QUALITY_TO_9_PLAN.md part 4): five checks over the course
as the game draws it, run on every course build (peaklib.Area.save prints that area's counts) and over the
whole mountain by hand:
  python tools/peak/sweeps.py            -> docs/peak/quality/SWEEPS.md (every hit, by biome)
  python tools/peak/sweeps.py a2 a3      -> those areas only, printed

Every drawn piece is placed in the course's metres (x, y) and depth (z) as the game draws it:
  - a solid: its prism (z -1.2 .. 1.2; the slim-bar rule's -0.2 .. 0.2 and -0.3 .. 0.3; a ghost's
    -0.26 .. -0.14), unless a landed skin is its look;
  - a deco whose model has landed: the model's own mesh (from its .glb), scaled and turned as the game
    does (peak.gd _deco: a size more than a quarter off rescales it), mirrored if flipped;
  - a deco whose model has not landed: its stand-in card (none in front of the play space or 10 m back);
  - a card: a plane at its z.
The seven sweeps:
  1. ZFIGHT   two pieces' flat faces in one plane, facing the same way (both at the camera, both up, or both down),
              overlapping: they flicker (notes 109, 119). Read from the meshes' own faces.
  2. DEPTH    a real thing near the climb (a model, z -2.6 .. 1.3, under 30 m2) that overlaps another piece
              on screen and comes within a metre of it in depth, but touches nothing there (note 115: drawn
              as if only seen from the front).
  3. SKIN     a solid's drawing against its collision: a skin, or a mover's model, more than SKIN_TOL off its
              solid's outline (notes 113, 124, 129, 133).
  4. STANDIN  a plain stand-in drawn in the game, and a solid with no drawing at all (note 104: a solid whose
              landed skin has no deco near it to wear).
  5. CARD     a blank or flat card: one tone over CARD_AREA m2, in the set (z -11 .. +3: the interiors' dark
              backstops at -11.6 are meant flat).
  6. FLOAT    nothing floats (Parker 11-28, note 215): a rope's or chain's top, a swing's pivot, a hanging deco
              with nothing at its top, any other deco touching nothing (sweep_float's docstring; FLOAT_OK lists what
              floats on purpose).
  7. SEAM     ZFIGHT across the seam with the area before (the two files' pieces near each other: note 158).
A model's bounds stand for it in sweeps 2, 3 and 6: a hit there is a place to look, and the frame decides.
"""
import json, math, os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
COURSE = os.path.join(ROOT, "stages", "peak", "course")
MODELS = os.path.join(ROOT, "kit", "models")
REPORT = os.path.join(ROOT, "docs", "peak", "quality", "SWEEPS.md")
AREAS = ["a0", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8", "a9", "a10", "a11"]
HALF = 1.2
PLANE = 0.004       # m: faces this close are one plane
OVERLAP = 0.02      # m2: a shared face must overlap this much to flicker
SKIN_TOL = 0.3      # m: a skin's edge further than this from its solid's is a mismatch
# Pairs of models whose makers measured their faces clear by their true distance, where the 5 mm plane grid (each
# triangle filed by its first vertex) names them falsely: a long, slightly tilted triangle of one spans the other's
# height. The resolve must not part them: parting them IS the fault (each pair: why, and the maker's own check).
PAIR_OK = {
    # 11-30, note 212: the hood's seam skins lie 8 mm proud on the east wall's beds (Top Dog Kit
    # source/templo_hood_sweep.py); the resolve moved the hood 1.5 cm forward and the game inked that step full height.
    frozenset(("templo_hood", "templo_east_wall")),
    # 12-09, note 245 (a3's look-around pass): gruta_roof_mass's ragged foot hangs over the roof skins' plain faces 2 cm in
    # front of each (the maker's own clearance check, r6 8.5); its tilted foot triangles span the skins' heights.
    frozenset(("gruta_roof_mass", "gruta_roof_west")),
    frozenset(("gruta_roof_mass", "gruta_roof_agujas")),
    frozenset(("gruta_roof_mass", "gruta_roof_pendulo")),
    frozenset(("gruta_roof_mass", "gruta_roof_east")),
}
CARD_AREA = 6.0     # m2
FALLBACK = {"vulture_flying": "vulture", "tele_gondola_express": "gondola", "bellows_forja": "bellows",
            "slag_raft_forja": "slag_raft", "drop_hammer_forja": "drop_hammer", "anvil_forja": "anvil",
            "anvil_great_forja": "anvil_great", "bull_wheel_76": "bull_wheel", "gondola_tele": "gondola",
            "gondola_dead_tele": "gondola_dead", "chair_tele": "chair", "zip_trolley_tele": "zip_trolley",
            "counterweight_hung_tele": "counterweight_hung", "cable_station_low_tele": "cable_station_low",
            "tormenta_vane": "anemometer", "tormenta_kite": "kite", "tormenta_balloon": "weather_balloon",
            "tormenta_wind_sock": "wind_sock", "cumbre_bell": "summit_bell"}
STRETCH = {"hanger_chain", "counterweight_chain", "forja_chain_heavy", "balloon_tether", "forja_drive_rod", "mina_hoist_cable"}
_glb, _bounds, _faces = {}, {}, {}


def _path(name):
    p = os.path.join(MODELS, name + ".glb")
    if os.path.exists(p):
        return p
    alt = FALLBACK.get(name) or (name[:-5] if name.endswith("_jade") else None)
    return _path(alt) if alt else None


def _read(name):
    """(the glb's json, its bytes, where its binary chunk starts), or None if the model has not landed."""
    if name in _glb:
        return _glb[name]
    p = _path(name)
    r = None
    if p:
        try:
            b = open(p, "rb").read()
            n = struct.unpack("<I", b[12:16])[0]
            r = (json.loads(b[20:20 + n]), b, 20 + n + 8)
        except Exception:
            r = None
    _glb[name] = r
    return r


def model_bounds(name):
    """(min xyz, max xyz) of a kit model's meshes, or None if it has not landed."""
    if name not in _bounds:
        g = _read(name)
        res = None
        if g:
            j = g[0]
            lo, hi = [1e9] * 3, [-1e9] * 3
            for m in j.get("meshes", []):
                for p in m["primitives"]:
                    a = j["accessors"][p["attributes"]["POSITION"]]
                    for k in range(3):
                        lo[k] = min(lo[k], a["min"][k])
                        hi[k] = max(hi[k], a["max"][k])
            res = (lo, hi) if lo[0] < 1e8 else None
        _bounds[name] = res
    return _bounds[name]


def model_faces(name):
    """A model's flat faces that can flicker: {("z", plane): [triangles (x, y)], ("y" | "-y", plane): [triangles (x, z)],
    ("x" | "-x", plane): [triangles (y, z)]}: the faces whose normal points at the camera (+z), up, down, east or west,
    by plane (to 5 mm)."""
    if name in _faces:
        return _faces[name]
    out = {}
    g = _read(name)
    if g:
        j, b, bin0 = g
        try:
            def acc(i):
                a = j["accessors"][i]
                bv = j["bufferViews"][a["bufferView"]]
                off = bin0 + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
                ct = {5126: ("f", 4), 5123: ("H", 2), 5125: ("I", 4), 5121: ("B", 1)}[a["componentType"]]
                nc = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
                stride = bv.get("byteStride", ct[1] * nc)
                return [struct.unpack_from("<" + ct[0] * nc, b, off + k * stride) for k in range(a["count"])]
            for m in j.get("meshes", []):
                for p in m["primitives"]:
                    V = acc(p["attributes"]["POSITION"])
                    I = [q[0] for q in acc(p["indices"])] if "indices" in p else list(range(len(V)))
                    for t in range(0, len(I) - 2, 3):
                        A, B, C = V[I[t]], V[I[t + 1]], V[I[t + 2]]
                        ux, uy, uz = B[0] - A[0], B[1] - A[1], B[2] - A[2]
                        vx, vy, vz = C[0] - A[0], C[1] - A[1], C[2] - A[2]
                        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
                        L = math.sqrt(nx * nx + ny * ny + nz * nz)
                        if L < 1e-9:
                            continue
                        if nz / L > 0.995:
                            out.setdefault(("z", round(A[2] / 0.005) * 0.005), []).append(((A[0], A[1]), (B[0], B[1]), (C[0], C[1])))
                        elif ny / L > 0.995:
                            out.setdefault(("y", round(A[1] / 0.005) * 0.005), []).append(((A[0], A[2]), (B[0], B[2]), (C[0], C[2])))
                        elif ny / L < -0.995:  # (an underside: seen from below, under a roof, it flickers too: q8 at 1.13)
                            out.setdefault(("-y", round(A[1] / 0.005) * 0.005), []).append(((A[0], A[2]), (B[0], B[2]), (C[0], C[2])))
                        elif abs(nx / L) > 0.995:  # (an end: seen as the camera passes, two ends in one plane flicker: 11-29)
                            out.setdefault(("x" if nx > 0 else "-x", round(A[0] / 0.005) * 0.005), []).append(((A[1], A[2]), (B[1], B[2]), (C[1], C[2])))
        except Exception:
            out = {}
    _faces[name] = out
    return out


class Piece:
    __slots__ = ("kind", "name", "x0", "x1", "y0", "y1", "z0", "z1", "where", "grip", "card", "faces")

    def __init__(self, kind, name, x0, x1, y0, y1, z0, z1, where, grip=False, card=False):
        self.kind, self.name, self.where, self.grip, self.card = kind, name, where, grip, card
        self.x0, self.x1, self.y0, self.y1, self.z0, self.z1 = x0, x1, y0, y1, z0, z1
        self.faces = []  # [(axis "z" | "y", the plane's world value, its shape in world: (x, y) or (x, z))]

    def label(self):
        return "%s `%s`" % (self.kind, self.name)


def _rot_box(x0, x1, y0, y1, ang):
    if abs(ang) < 0.01:
        return x0, x1, y0, y1
    c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    xs, ys = [], []
    for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1)):
        xs.append(x * c - y * s)
        ys.append(x * s + y * c)
    return min(xs), max(xs), min(ys), max(ys)


def deco_piece(d, aid, i, faces=True):
    from shapely.geometry import box as sbox
    x, y, z = d["at"][0], d["at"][1], (d["at"][2] if len(d["at"]) > 2 else -0.8)
    s = float(d.get("scale", 1.0))
    size = d.get("size")
    b = model_bounds(d["model"])
    if b is None:
        if d.get("skin"):
            return None  # (a skin not landed: its solids are drawn)
        if z > HALF or z <= -10.0:
            return None  # (the game draws no stand-in in front of the play space or far back)
        w, h, dd = (size or [0.6, 0.6, 0.3])
        x0, x1, y0, y1 = _rot_box(-w / 2, w / 2, 0.0, h, float(d.get("rot", 0.0)))
        pc = Piece("standin", d["model"], x + x0, x + x1, y + y0, y + y1, z - min(dd, 0.12) / 2, z + min(dd, 0.12) / 2,
                   "%s deco %d" % (aid, i))
        pc.faces.append(("z", round(pc.z1, 3), sbox(pc.x0, pc.y0, pc.x1, pc.y1)))
        return pc
    lo, hi = b
    if size and not d.get("skin") and d["model"] not in STRETCH:
        bx, by = hi[0] - lo[0], hi[1] - lo[1]
        if bx > 0.05 and by > 0.05:
            wide = size[0] > size[1] * 2.0
            ratio = size[0] / bx if wide else size[1] / by
            if ratio > 1.3 or ratio < 0.75:
                s *= ratio
    sy = s
    if size and d["model"] in STRETCH and hi[1] - lo[1] > 1e-4:
        sy = float(size[1]) / (hi[1] - lo[1])  # (peak.gd stretches a STRETCH model's y to its size: SWEEP thread, 11-29)
    mx0, mx1 = (lo[0] * s, hi[0] * s) if not d.get("flip") else (-hi[0] * s, -lo[0] * s)
    x0, x1, y0, y1 = _rot_box(mx0, mx1, lo[1] * sy, hi[1] * sy, float(d.get("rot", 0.0)))
    pc = Piece("deco", d["model"], x + x0, x + x1, y + y0, y + y1, z + lo[2] * s, z + hi[2] * s, "%s deco %d" % (aid, i))
    if faces:
        _deco_faces(pc, d, s, x, y, z)
    _cut(pc, d)
    return pc


def _cut(pc, d):
    """A model cut short in the game (peak.gd _cut_at): `cut_below` a height, `cut_west` an x. Its bounds and
    faces end at the cut (the cut's own closing face is left out: it faces down, or west)."""
    from shapely.geometry import box as sbox
    BIG = 1e5
    if "cut_west" in d:
        c = float(d["cut_west"])
        pc.x0 = max(pc.x0, c)
        keep = sbox(c, -BIG, BIG, BIG)  # (x >= c, in both the (x, y) and the (x, z) planes)
        pc.faces = [(a, pl, g.intersection(keep) if a not in ("x", "-x") else g) for a, pl, g in pc.faces
                    if a not in ("x", "-x") or pl >= c - 1e-6]
    if "cut_notch" in d:
        cx, cy = float(d["cut_notch"][0]), float(d["cut_notch"][1])
        notch = sbox(cx, -BIG, BIG, cy)
        above = sbox(cy, -BIG, BIG, BIG)  # (an end's shape is (y, z): east of the notch only y >= cy is left; COURSE-a2, 11-29)
        pc.faces = [(a, pl, g.difference(notch) if a == "z" else
                     ((g.intersection(above) if pl > cx + 1e-6 else g) if a in ("x", "-x") else
                      (g.intersection(sbox(-BIG, -BIG, cx, BIG)) if pl < cy - 1e-6 else g)))
                    for a, pl, g in pc.faces]
    if "cut_below" in d:
        c = float(d["cut_below"])
        pc.y0 = max(pc.y0, c)
        keep = sbox(-BIG, c, BIG, BIG)
        keep_yz = sbox(c, -BIG, BIG, BIG)  # (an end's shape is (y, z): y >= c)
        pc.faces = [(a, pl, g.intersection(keep) if a == "z" else (g.intersection(keep_yz) if a in ("x", "-x") else g))
                    for a, pl, g in pc.faces if a in ("z", "x", "-x") or pl >= c - 1e-6]
    pc.faces = [f for f in pc.faces if f[2].area > 0.01]


def _deco_faces(pc, d, s, x, y, z):
    from shapely.geometry import Polygon
    from shapely.ops import unary_union
    fx = -s if d.get("flip") else s
    ang = math.radians(float(d.get("rot", 0.0)))
    c, sn = math.cos(ang), math.sin(ang)
    for (axis, plane), tris in model_faces(d["model"]).items():
        polys = []
        for t in tris:
            if axis == "z":  # (turned about z, a face toward the camera stays one)
                pts = [(x + (u * fx) * c - (v * s) * sn, y + (u * fx) * sn + (v * s) * c) for u, v in t]
            elif abs(ang) < 0.01 and axis in ("x", "-x"):
                pts = [(y + u * s, z + w * s) for u, w in t]
            elif abs(ang) < 0.01:
                pts = [(x + u * fx, z + w * s) for u, w in t]
            else:
                continue  # (a turned piece's tops are no longer level)
            g = Polygon(pts)
            if g.is_valid and g.area > 1e-5:
                polys.append(g)
        if polys:
            u = unary_union(polys)
            if u.area > 0.01:
                if axis in ("x", "-x"):  # (a flipped model's east end is its west one)
                    ax = axis if fx > 0 else ("-x" if axis == "x" else "x")
                    pc.faces.append((ax, round(x + plane * fx, 3), u))
                else:
                    pc.faces.append((axis, round((z + plane * s) if axis == "z" else (y + plane * s), 3), u))


def solid_z(s):
    if "z" in s:
        return s["z"][0], s["z"][1]
    xs, ys = [p[0] for p in s["pts"]], [p[1] for p in s["pts"]]
    w, h = max(xs) - min(xs), max(ys) - min(ys)
    if s.get("ghost"):
        return -0.26, -0.14
    if min(w, h) <= 0.3 and max(w, h) <= 1.5:
        return -0.2, 0.2
    if max(w, h) <= 0.75:
        return -0.3, 0.3
    return -HALF, HALF


def load(aid):
    return json.load(open(os.path.join(COURSE, aid + ".json"), encoding="utf-8"))


def pieces_of(aid, c, grips):
    from shapely.geometry import Polygon, Point, box as sbox
    out = []
    for i, s in enumerate(c.get("solids", [])):
        if s["kind"] == "void":
            continue
        if s.get("skin") and model_bounds(s["skin"]) is not None:
            continue  # (its skin is its look: the deco stands for it)
        xs, ys = [p[0] for p in s["pts"]], [p[1] for p in s["pts"]]
        z0, z1 = solid_z(s)
        pc = Piece("solid", s["kind"], min(xs), max(xs), min(ys), max(ys), z0, z1, "%s solid %d" % (aid, i), grip=s["kind"] in grips)
        poly = Polygon(s["pts"]).buffer(0)
        if poly.area > 0.01:
            pc.faces.append(("z", round(z1, 3), poly))
            pts = s["pts"]
            for k in range(len(pts)):
                (ax, ay), (bx, by) = pts[k], pts[(k + 1) % len(pts)]
                if abs(ay - by) < 1e-3 and abs(ax - bx) > 0.05 and not poly.contains(Point((ax + bx) / 2, ay + 0.01)):
                    pc.faces.append(("y", round(ay, 3), sbox(min(ax, bx), z0, max(ax, bx), z1)))  # (an edge with air above it)
                elif abs(ay - by) < 1e-3 and abs(ax - bx) > 0.05 and not poly.contains(Point((ax + bx) / 2, ay - 0.01)):
                    pc.faces.append(("-y", round(ay, 3), sbox(min(ax, bx), z0, max(ax, bx), z1)))  # (an edge with air below it)
                elif abs(ax - bx) < 1e-3 and abs(ay - by) > 0.05:  # (an upright edge: the solid's east or west end)
                    east = not poly.contains(Point(ax + 0.01, (ay + by) / 2))
                    pc.faces.append(("x" if east else "-x", round(ax, 3), sbox(min(ay, by), z0, max(ay, by), z1)))
        out.append(pc)
    for i, d in enumerate(c.get("decos", [])):
        p = deco_piece(d, aid, i)
        if p is not None:
            out.append(p)
    for i, cd in enumerate(c.get("cards", [])):
        xs, ys = [p[0] for p in cd["pts"]], [p[1] for p in cd["pts"]]
        z = float(cd.get("z", -4.0))
        pc = Piece("card", cd.get("tone", "?"), min(xs), max(xs), min(ys), max(ys), z, z, "%s card %d" % (aid, i), card=True)
        g = Polygon(cd["pts"]).buffer(0)
        if g.area > 0.01:
            pc.faces.append(("z", round(z, 3), g))
        out.append(pc)
    return out


def _ov(a0, a1, b0, b1):
    return max(0.0, min(a1, b1) - max(a0, b0))


def sweep_zfight(P):
    """Two pieces' flat faces in one plane, facing the same way, overlapping."""
    hits = []
    P = sorted([p for p in P if p.faces], key=lambda p: p.x0)
    for i, a in enumerate(P):
        for b in P[i + 1:]:
            if b.x0 > a.x1 + 0.01:
                break
            if a.kind == "solid" and b.kind == "solid" and a.name == b.name:
                continue  # (one kind's faces in one plane are one colour: if they flicker, it can't be seen. Two kinds
                # can: a plank on rock, a coping on its slick body, notes 153 and 169. 11-29: they were all skipped)
            if frozenset((a.name, b.name)) in PAIR_OK:
                continue
            if _ov(a.y0 - 0.01, a.y1 + 0.01, b.y0, b.y1) <= 0 or b.z0 > a.z1 + 0.01 or a.z0 > b.z1 + 0.01:
                continue
            best = None
            for fa in a.faces:
                for fb in b.faces:
                    if fa[0] != fb[0] or abs(fa[1] - fb[1]) > PLANE:
                        continue
                    ov = fa[2].intersection(fb[2]).area
                    if ov > OVERLAP and (best is None or ov > best[1]):
                        best = (fa, ov)
            if best:
                (axis, plane, _), ov = best
                hits.append((a, b, "%s both at %s %.2f, overlapping %.2f m2" % ({"z": "front faces", "y": "tops", "-y": "undersides",
                                                                                   "x": "east ends", "-x": "west ends"}[axis], axis.lstrip("-"), plane, ov)))
    return hits


def sweep_depth(P):
    hits = []
    real = [p for p in P if p.kind == "deco" and -2.6 <= p.z0 and p.z1 <= 1.3 and (p.x1 - p.x0) * (p.y1 - p.y0) < 30.0]
    others = sorted([p for p in P if not p.card], key=lambda p: p.x0)
    for a in real:
        near, touch = None, False
        for b in others:
            if b is a:
                continue
            if b.x0 > a.x1:
                break
            if _ov(a.x0, a.x1, b.x0, b.x1) * _ov(a.y0, a.y1, b.y0, b.y1) < 0.05:
                continue
            gap = max(b.z0 - a.z1, a.z0 - b.z1)
            if gap <= 0.05:
                touch = True
                break
            if gap < 1.0 and (near is None or gap < near[1]):
                near = (b, gap)
        if near and not touch:
            hits.append((a, near[0], "%.2f m apart in depth, overlapping on screen" % near[1]))
    return hits


def sweep_skin(aid, c):
    hits = []
    groups = {}
    for i, s in enumerate(c.get("solids", [])):
        if s.get("skin"):
            groups.setdefault(s["skin"], []).append((i, s))
    decos = [(i, d) for i, d in enumerate(c.get("decos", [])) if d.get("skin")]
    for stem, sols in groups.items():
        if model_bounds(stem) is None:
            continue
        for i, d in [(i, d) for i, d in decos if d["model"] == stem]:
            p = deco_piece(d, aid, i)
            if p is None:
                continue
            # (12-01: the solids the deco's own box overlaps first; only if none, the 1 m window. Close rungs, 1.1 m apart,
            # each picked up the other's solid and read 1.16 m off: forja_staple_long's maker)
            near = [s for _, s in sols if _ov(p.x0, p.x1, min(q[0] for q in s["pts"]), max(q[0] for q in s["pts"])) > 0
                    and _ov(p.y0, p.y1, min(q[1] for q in s["pts"]), max(q[1] for q in s["pts"])) > 0]
            if not near:
                near = [s for _, s in sols if _ov(p.x0 - 1.0, p.x1 + 1.0, min(q[0] for q in s["pts"]), max(q[0] for q in s["pts"])) > 0
                        and _ov(p.y0 - 1.0, p.y1 + 1.0, min(q[1] for q in s["pts"]), max(q[1] for q in s["pts"])) > 0]
            if not near:
                continue
            xs = [q[0] for s in near for q in s["pts"]]
            ys = [q[1] for s in near for q in s["pts"]]
            off = max(abs(p.x0 - min(xs)), abs(p.x1 - max(xs)), abs(p.y0 - min(ys)), abs(p.y1 - max(ys)))
            if off > SKIN_TOL:
                hits.append((p, None, "drawn %.1f .. %.1f x %.1f .. %.1f, its solid %.1f .. %.1f x %.1f .. %.1f (%.2f m off)" % (
                    p.x0, p.x1, p.y0, p.y1, min(xs), max(xs), min(ys), max(ys), off)))
    for m in c.get("movers", []) + c.get("bodies", []):
        b = model_bounds(m.get("model", "")) if m.get("model") else None
        if b is None or m.get("model_scale") or m.get("model_at"):
            continue
        xs = [q[0] for sh in m["shapes"] for q in sh["pts"]]
        ys = [q[1] for sh in m["shapes"] for q in sh["pts"]]
        lo, hi = b
        off = max(abs(lo[0] - min(xs)), abs(hi[0] - max(xs)), abs(lo[1] - min(ys)), abs(hi[1] - max(ys)))
        if off > max(SKIN_TOL, 0.15 * max(hi[0] - lo[0], hi[1] - lo[1])):
            hits.append((Piece("mover", m["model"], m["at"][0] + lo[0], m["at"][0] + hi[0], m["at"][1] + lo[1], m["at"][1] + hi[1],
                               lo[2], hi[2], "%s mover %s" % (aid, m["id"])), None,
                         "model %.1f .. %.1f x %.1f .. %.1f against its shapes %.1f .. %.1f x %.1f .. %.1f (%.2f m off)" % (
                             lo[0], hi[0], lo[1], hi[1], min(xs), max(xs), min(ys), max(ys), off)))
    return hits


def sweep_standin(aid, c, P):
    hits = [(p, None, "a plain stand-in card %.1f x %.1f m" % (p.x1 - p.x0, p.y1 - p.y0)) for p in P if p.kind == "standin"]
    drawn = {}  # skin -> the drawn boxes of its decos
    for i, d in enumerate(c.get("decos", [])):
        if d.get("skin") and model_bounds(d["model"]) is not None:
            p = deco_piece(d, aid, i)
            if p is not None:
                drawn.setdefault(d["model"], []).append(p)
    # (a solid may wear a skin the next area places: a1's pier foot wears a2's `aguas_borde_pier`, note 160, 11-29.
    # The neighbours' skin decos count for INVISIBLE only; DRAWN, NOT SOLID stays this area's own.)
    near = {}
    k = AREAS.index(aid) if aid in AREAS else -1
    for j in (k - 1, k + 1):
        if k >= 0 and 0 <= j < len(AREAS):
            try:
                cn = load(AREAS[j])
            except (OSError, ValueError):
                continue
            for i, d in enumerate(cn.get("decos", [])):
                if d.get("skin") and model_bounds(d["model"]) is not None:
                    p = deco_piece(d, AREAS[j], i)
                    if p is not None:
                        near.setdefault(d["model"], []).append(p)
    boxes = {}
    for i, s in enumerate(c.get("solids", [])):
        stem = s.get("skin")
        if not stem or model_bounds(stem) is None or s["kind"] == "void":
            continue
        xs, ys = [q[0] for q in s["pts"]], [q[1] for q in s["pts"]]
        boxes.setdefault(stem, []).append((min(xs), max(xs), min(ys), max(ys)))
        cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
        if not any(p.x0 - 0.5 <= cx <= p.x1 + 0.5 and p.y0 - 0.5 <= cy <= p.y1 + 0.5 for p in drawn.get(stem, []) + near.get(stem, [])):
            hits.append((Piece("solid", s["kind"], min(xs), max(xs), min(ys), max(ys), -HALF, HALF, "%s solid %d" % (aid, i)), None,
                         "INVISIBLE: its skin `%s` has landed, so the solid is not drawn, and no deco of it covers it" % stem))
    # (st.json's shared well solids can wear a skin an area places: a3's gruta_well_wall_west is on st's "wet" solid,
    # x -310 .. -306: those count as its solid too. Change pass, 11-29.)
    try:
        for s in load("st").get("solids", []):
            if s.get("skin") in drawn and s["kind"] != "void":
                xs, ys = [q[0] for q in s["pts"]], [q[1] for q in s["pts"]]
                boxes.setdefault(s["skin"], []).append((min(xs), max(xs), min(ys), max(ys)))
    except (OSError, ValueError):
        pass
    for stem, ps in drawn.items():
        for p in ps:
            if not any(_ov(p.x0, p.x1, b[0], b[1]) > 0 and _ov(p.y0, p.y1, b[2], b[3]) > 0 for b in boxes.get(stem, [])):
                hits.append((p, None, "DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold)"))
    return hits


def sweep_card(aid, c):
    from shapely.geometry import Polygon
    hits = []
    for i, cd in enumerate(c.get("cards", [])):
        z = float(cd.get("z", -4.0))
        if not (-11.0 < z <= 3.0):
            continue
        a = Polygon(cd["pts"]).buffer(0).area
        if a >= CARD_AREA:
            xs, ys = [p[0] for p in cd["pts"]], [p[1] for p in cd["pts"]]
            hits.append((Piece("card", cd.get("tone", "?"), min(xs), max(xs), min(ys), max(ys), z, z, "%s card %d" % (aid, i), card=True),
                         None, "a flat card of one tone, %.0f m2, at z %.1f" % (a, z)))
    return hits


# THE FLOATING SWEEP (Parker 11-28, note 215: "make sure we don't have floating things anywhere unless it is super
# intentional"). What hangs needs something at its top; everything else needs something it touches.
TOUCH = 0.05        # m: bounds this close touch
HOLD = 0.12         # m: a rope's or a pivot's top this close to a solid, a mover or a deco holds it
ROPE_Z = 0.15       # m: a holder of a rope or a pivot must reach the play plane (z 0) this closely
ZTOL = 0.3          # m: a deco this close in depth to what it lies against (seen front-on, a gap this deep doesn't read)
FAR = -8.0          # z: decos wholly behind this are the far painted layers (they stand on the backdrop, not the set)
HANGS = ("chain", "lantern", "lamp_hang", "censer", "banner", "bunting", "sign_", "tatters", "hook_lantern", "pod_lamp",
         "stalactite", "root_hang", "hanger", "pulley", "_bracket", "hoist_block", "shackle")
STANDS_NOT_HANGS = ("lantern_post", "lamp_post", "lantern_wall", "banner_beam", "censer_bracket", "chain_boss")
# Models whose origin is their foot (they stand, so the "touches something" test holds them, not the "something at the top"
# test): a name, or area:name for one area only (COURSE-a1, 11-29).
STANDS = {"a1:lantern_mine", "a1:cold_lantern", "a1:sign_pug_arrow_east"}
# ON PURPOSE: things that float by design (motes, flying things). Each one with its reason.
FLOAT_OK = {
    "vulture_flying": "flies", "tormenta_kite": "flies on its line", "tormenta_balloon": "flies on its tether",
    # (area:model: on purpose in that area only)
    "a2:aguas_mill_far_arcade": "a far painted arcade seen only through the mill's arches; its feet hidden behind the walls (COURSE-a2, 11-29)",
    "a11:frog_sit": "the frog sitting in the hot spring's water (its foot 1 cm under the surface)",
    "a8:gondola_dead_tele_door": "hangs on its pin on the dead car, a body (bodies at rest are not counted as holders; 12-09)",
    "a2:flume_pillar": "the far row of flume pillars seen only through the culverts; feet hidden behind the walls (COURSE-a2, 11-29)",
}
FLOAT_OK_PREFIX = ("tormenta_bank_",)  # (a10's painted cloud banks 7 m back: clouds float)


def _hangs(name):
    return any(k in name for k in HANGS) and not any(k in name for k in STANDS_NOT_HANGS)


def _box_gap(a, b):
    """The largest of the three axes' gaps between two pieces' bounds (<= 0: they touch or overlap)."""
    return max(b.x0 - a.x1, a.x0 - b.x1, b.y0 - a.y1, a.y0 - b.y1, b.z0 - a.z1, a.z0 - b.z1)


def float_holders(aid, c):
    """Every piece that can hold another, as the sweeps place it: solids (their prisms), movers at rest (their
    shapes and their model's bounds), decos (their model's bounds; a stand-in's card) and cards (planes)."""
    from shapely.geometry import Polygon
    out = []
    for i, s in enumerate(c.get("solids", [])):
        if s["kind"] == "void":
            continue
        xs, ys = [p[0] for p in s["pts"]], [p[1] for p in s["pts"]]
        z0, z1 = solid_z(s)
        pc = Piece("solid", s["kind"], min(xs), max(xs), min(ys), max(ys), z0, z1, "%s solid %d" % (aid, i))
        pc.faces = Polygon(s["pts"]).buffer(0)
        out.append(pc)
    for m in c.get("movers", []):
        for sh in m.get("shapes", []):
            pts = [(m["at"][0] + q[0], m["at"][1] + q[1]) for q in sh["pts"]]
            xs, ys = [p[0] for p in pts], [p[1] for p in pts]
            pc = Piece("mover", m["id"], min(xs), max(xs), min(ys), max(ys), -HALF, HALF, "%s mover %s" % (aid, m["id"]))
            pc.faces = Polygon(pts).buffer(0)
            out.append(pc)
        b = model_bounds(m.get("model", "")) if m.get("model") else None
        if b:
            lo, hi = b
            ms = m.get("model_scale", 1.0)
            sc = float(ms) if not isinstance(ms, list) else 1.0
            ox, oy = (m.get("model_at") or [0.0, 0.0])[:2]
            pc = Piece("mover", m["model"], m["at"][0] + ox + lo[0] * sc, m["at"][0] + ox + hi[0] * sc,
                       m["at"][1] + oy + lo[1] * sc, m["at"][1] + oy + hi[1] * sc, lo[2] * sc, hi[2] * sc,
                       "%s mover %s (model)" % (aid, m["id"]))
            pc.faces = None
            out.append(pc)
    for i, d in enumerate(c.get("decos", [])):
        p = deco_piece(d, aid, i, faces=False)
        if p is not None:
            p.faces = None
            out.append(p)
    for i, cd in enumerate(c.get("cards", [])):
        xs, ys = [p[0] for p in cd["pts"]], [p[1] for p in cd["pts"]]
        z = float(cd.get("z", -4.0))
        pc = Piece("card", cd.get("tone", "?"), min(xs), max(xs), min(ys), max(ys), z, z, "%s card %d" % (aid, i), card=True)
        pc.faces = Polygon(cd["pts"]).buffer(0)
        out.append(pc)
    return out


def _holds_point(h, x, y, zlo, zhi, r):
    """Does holder h hold the point (x, y) at depth zlo .. zhi, within r?"""
    if h.z0 > zhi + 1e-6 or h.z1 < zlo - 1e-6:
        return False
    if x < h.x0 - r or x > h.x1 + r or y < h.y0 - r or y > h.y1 + r:
        return False
    if h.faces is not None:
        from shapely.geometry import Point
        return h.faces.distance(Point(x, y)) <= r
    return True


def sweep_float(aid, c, extra=None):
    """Ropes' and chains' tops, swing arms' pivots and decos with nothing holding them (FLOAT_OK aside).
      - a rope (its `at`, and its `to` when both ends are tied) or a swing's pivot: held by a solid, a mover or a
        deco reaching the play plane (z 0) within HOLD; a rope on a mover (`anchor`) is held;
      - a deco that hangs (a chain, lantern, censer, banner, sign...: HANGS): something at its top (the top edge's
        middle, its depth) within TOUCH: a solid, a mover, another deco, or a card it lies on;
      - any other deco: its bounds touching something's (solid, mover, deco, or a card in its depth) within TOUCH
        on screen and ZTOL in depth;
      - decos wholly behind FAR (the far painted layers) are not swept.
    A model's bounds stand for it: a cap whose box overlaps its stalk's box passes even if the mesh leaves a gap
    (note 189), so the frames still decide; what this finds is sure to float."""
    hits = []
    H = float_holders(aid, c)
    if extra:  # (the neighbouring areas' pieces near this one: a thing can rest on the next area's deck)
        H = H + list(extra)
    solidish = [h for h in H if h.kind in ("solid", "mover", "deco")]
    for r in c.get("ropes", []):
        if r.get("anchor"):
            continue
        ends = [("top", r["at"])] + ([("far end", r["to"])] if r.get("to") else [])
        for which, (x, y) in ends:
            if not any(_holds_point(h, x, y, -ROPE_Z, ROPE_Z, HOLD) for h in solidish):
                hits.append((Piece("rope", "%s %s" % (r["kind"], r["id"]), x, x, y, y, 0.0, 0.0, "%s rope %s" % (aid, r["id"])), None,
                             "its %s at %.2f, %.2f hangs from nothing (no solid, mover or deco reaches the play plane there)" % (which, x, y)))
    for m in c.get("movers", []):
        if m["motion"]["type"] != "swing":
            continue
        x, y = m["at"][0], m["at"][1]
        own = "%s mover %s" % (aid, m["id"])
        b = model_bounds(m.get("model", "")) if m.get("model") else None
        zlo = min(-ROPE_Z, b[0][2]) if b else -ROPE_Z  # (a swing whose model cranks back, as the chairs' poles to their cable)
        if not any(_holds_point(h, x, y, zlo, ROPE_Z, HOLD) for h in solidish if not h.where.startswith(own)):
            hits.append((Piece("pivot", m["id"], x, x, y, y, 0.0, 0.0, own), None,
                         "the swing's pivot at %.2f, %.2f hangs from nothing (no boss, bracket or beam at its depth)" % (x, y)))
    idx = {h.where: h for h in H}
    srt = sorted(H, key=lambda h: h.x0)
    for i, d in enumerate(c.get("decos", [])):
        name = d["model"]
        if name in FLOAT_OK or ("%s:%s" % (aid, name)) in FLOAT_OK or (FLOAT_OK_PREFIX and name.startswith(FLOAT_OK_PREFIX)) or d.get("skin"):
            continue
        me = idx.get("%s deco %d" % (aid, i))
        if me is None or me.z1 < FAR:
            continue
        if _hangs(name) and name not in STANDS and ("%s:%s" % (aid, name)) not in STANDS:
            # held if something holds its top (middle, or either end: a bracket's wall end, a garland's poles),
            # or it stands on something at its foot (a sign on its post, a lantern set down: SWEEP thread, 11-29)
            cx, top = (me.x0 + me.x1) / 2, me.y1
            pts = [(cx, top + TOUCH * 0.5), (me.x0, top), (me.x1, top),
                   (cx, me.y0 - TOUCH * 0.5)]
            ok = False
            for h in srt:
                if h is me:
                    continue
                if h.x0 > me.x1 + TOUCH:
                    break
                for px, py in pts:
                    if h.card:
                        if me.z0 - ZTOL <= h.z0 <= me.z1 + ZTOL and _holds_point(h, px, py, h.z0, h.z0, TOUCH):
                            ok = True
                    elif _holds_point(h, px, py, me.z0 - ZTOL, me.z1 + ZTOL, TOUCH):
                        ok = True
                    if ok:
                        break
                if ok:
                    break
            if not ok:
                hits.append((me, None, "HANGS from nothing: nothing at its top (%.2f, %.2f, z %.2f .. %.2f)" % (cx, top, me.z0, me.z1)))
            continue
        ok = False
        for h in srt:
            if h is me:
                continue
            if h.x0 > me.x1 + TOUCH:
                break
            if h.card:
                if me.z0 - ZTOL <= h.z0 <= me.z1 + ZTOL and _ov(me.x0, me.x1, h.x0, h.x1) > 0 and _ov(me.y0, me.y1, h.y0, h.y1) > 0:
                    ok = True
                    break
            elif max(h.x0 - me.x1, me.x0 - h.x1, h.y0 - me.y1, me.y0 - h.y1) <= TOUCH and max(h.z0 - me.z1, me.z0 - h.z1) <= ZTOL:
                ok = True
                break
        if not ok:
            hits.append((me, None, "touches NOTHING (no solid, mover, deco or card within %.0f cm on screen, %.0f cm in depth)" % (TOUCH * 100, ZTOL * 100)))
    return hits


def resolve(aid, c, grips, keep_decos=False):
    """THE BUILD'S OWN FIXES (peaklib.Area.save calls this): two pieces flickering in one plane are parted, the
    smaller deco moved 1.5 cm toward the camera (front faces), up (tops) or down (undersides: it sinks 1.2 cm into
    what it stands on, rather than leaving a gap under it; the q8 undersides went unparted till 11-18), a card moved 2 cm back; a solid whose
    landed skin has no deco to wear draws its own shape again. keep_decos: list the decos' hits, move none (the
    mine's scenery is landing remade models all night: its hits go to the Director). Returns what it did."""
    did = []

    def index(p):
        return int(p.where.rsplit(" ", 1)[1])
    for p, _, why in sweep_standin(aid, c, []):
        if why.startswith("INVISIBLE"):
            s = c["solids"][index(p)]
            did.append("drew %s itself again (its skin `%s` covers it nowhere)" % (p.where, s.pop("skin", "")))
    moved = set()
    for _pass in range(4):  # (till none is left, four at most: a part can land on a third piece's plane, as a2's culvert
        P = pieces_of(aid, c, grips)  # did on its wall's relief, nudged off one face of it onto the next: 11-18)
        hits = sweep_zfight(P)
        if not hits:
            break
        for a, b, why in hits:
            movable = [p for p in (a, b) if p.kind in ("deco", "standin") and not keep_decos]
            cards = [p for p in (a, b) if p.kind == "card"]
            if movable:
                p = min(movable, key=lambda q: (q.x1 - q.x0) * (q.y1 - q.y0))
                if p.where in moved and _pass == 0:
                    continue
                moved.add(p.where)
                d = c["decos"][index(p)]
                if why.startswith("tops"):
                    d["at"][1] = round(d["at"][1] + 0.012, 3)
                elif why.startswith("undersides"):
                    d["at"][1] = round(d["at"][1] - 0.012, 3)
                elif why.startswith("east ends"):
                    d["at"][0] = round(d["at"][0] - 0.012, 3)
                elif why.startswith("west ends"):
                    d["at"][0] = round(d["at"][0] + 0.012, 3)
                else:
                    d["at"][2] = round((d["at"][2] if len(d["at"]) > 2 else -0.8) + 0.015, 3)
                did.append("moved %s off %s (%s)" % (p.label(), (b if p is a else a).label(), why))
            elif len(cards) == 2 or (cards and not keep_decos):
                p = cards[-1]
                if p.where in moved and _pass == 0:
                    continue
                moved.add(p.where)
                cd = c["cards"][index(p)]
                cd["z"] = round(float(cd.get("z", -4.0)) - 0.02, 3)
                did.append("moved %s back 2 cm off %s" % (p.label(), (b if p is a else a).label()))
    return did


def run_data(aid, c, grips):
    P = pieces_of(aid, c, grips)
    return {"ZFIGHT": sweep_zfight(P), "DEPTH": sweep_depth(P), "SKIN": sweep_skin(aid, c),
            "STANDIN": sweep_standin(aid, c, P), "CARD": sweep_card(aid, c), "FLOAT": sweep_float(aid, c)}


def float_neighbours(aid, c, near=4.0):
    """The holders of the areas either side of this one, near its region (FLOAT's holders across a seam)."""
    k = AREAS.index(aid) if aid in AREAS else -1
    out = []
    x0, y0, x1, y1 = c["region"]
    for j in (k - 1, k + 1):
        if 0 <= j < len(AREAS) and k >= 0:
            for h in float_holders(AREAS[j], load(AREAS[j])):
                if h.x1 > x0 - near and h.x0 < x1 + near and h.y1 > y0 - near and h.y0 < y1 + near:
                    out.append(h)
    return out


SEAM_NEAR = 4.0  # m: pieces this close to the next area's region are swept with its pieces


def sweep_seam(aid, c, bid, cb, grips):
    """ZFIGHT across a seam (note 158: the mine's roof and the works' bed, each from its own file, were never swept
    together): the pieces of two neighbouring areas near each other's regions, every pair from different areas."""
    def near(P, r):
        x0, y0, x1, y1 = r
        return [p for p in P if p.x1 > x0 - SEAM_NEAR and p.x0 < x1 + SEAM_NEAR and p.y1 > y0 - SEAM_NEAR and p.y0 < y1 + SEAM_NEAR]
    A = near(pieces_of(aid, c, grips), cb["region"])
    B = near(pieces_of(bid, cb, grips), c["region"])
    return [h for h in sweep_zfight(A + B) if h[0].where.split(" ")[0] != h[1].where.split(" ")[0]]


def run(areas):
    meta = json.load(open(os.path.join(COURSE, "_meta.json"), encoding="utf-8"))
    grips = {k for k, v in meta["kinds"].items() if v.get("grip")}
    res = {}
    for aid in areas:
        c = load(aid)
        res[aid] = run_data(aid, c, grips)
        res[aid]["FLOAT"] = sweep_float(aid, c, extra=float_neighbours(aid, c))
        k = AREAS.index(aid)
        res[aid]["SEAM"] = sweep_seam(AREAS[k - 1], load(AREAS[k - 1]), aid, c, grips) if k > 0 else []
    return res


def counts(r):
    return ", ".join("%s %d" % (k, len(v)) for k, v in r.items())


def _row(h):
    a, b, why = h
    return "| %s | %s | %.1f, %.1f (z %.1f .. %.1f) | %s |" % (a.where, a.label() + ((" with %s (%s)" % (b.label(), b.where)) if b else ""),
                                                          (a.x0 + a.x1) / 2, (a.y0 + a.y1) / 2, a.z0, a.z1, why)


def write_report(res, path=REPORT, head=""):
    names = {}
    try:
        meta = json.load(open(os.path.join(COURSE, "_meta.json"), encoding="utf-8"))
        names = {k: v["name"] for k, v in meta["frame"].items()}
    except Exception:
        pass
    L = ["# The sweeps", "", "Written by `python tools/peak/sweeps.py` (the five sweeps of QUALITY_TO_9_PLAN part 4) over the course "
         "as built. A hit is a place to look; the frame decides. The tool's docstring says what each sweep means.", ""]
    if head:
        L += [head, ""]
    keys = list(next(iter(res.values())).keys())
    L += ["| Biome | " + " | ".join(keys) + " |", "|---|" + "---|" * len(keys)]
    for aid, r in res.items():
        L.append("| %s %s | " % (aid, names.get(aid, "")) + " | ".join(str(len(v)) for v in r.values()) + " |")
    L.append("")
    for aid, r in res.items():
        L += ["## %s %s" % (aid, names.get(aid, "")), ""]
        for k, hits in r.items():
            if not hits:
                continue
            L += ["### %s (%d)" % (k, len(hits)), "", "| Where | Pieces | Position | Why |", "|---|---|---|---|"]
            L += [_row(h) for h in hits]
            L.append("")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("-")]
    res = run(args or AREAS)
    for aid, r in res.items():
        print("%s: %s" % (aid, counts(r)))
    if not args:
        write_report(res)
        print("->", os.path.relpath(REPORT, ROOT))

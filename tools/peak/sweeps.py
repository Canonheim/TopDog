"""
THE SWEEPS (the quality run's phase 0; docs/peak/QUALITY_TO_9_PLAN.md part 4): five checks over the course
as the game draws it, run on every course build (peaklib.Area.save prints that area's counts) and over the
whole mountain by hand:
  python tools/peak/sweeps.py            -> docs/peak/quality/SWEEPS.md (every hit, by biome)
  python tools/peak/sweeps.py a2 a3      -> those areas only, printed
  python tools/peak/sweeps.py near a5    -> sweep 8 alone, its rows printed (seconds an area; no area: all of them).
                                            It reads an area's draft (Top Dog Viewer\\drafts) when that is the newer,
                                            as the viewer does, and the kit's landed models; --game: the game's only.
                                            `near a5 -320,470,-300,490`: the rows touching that box (x0,y0,x1,y1).
                                            Rows marked BLINKS (a step under 12 mm) first: the ink line on them comes and
                                            goes. Part the two faces by 10 cm, or end one before the other begins

Every drawn piece is placed in the course's metres (x, y) and depth (z) as the game draws it:
  - a solid: its prism (z -1.2 .. 1.2; the slim-bar rule's -0.2 .. 0.2 and -0.3 .. 0.3; a ghost's
    -0.26 .. -0.14), unless a landed skin is its look;
  - a deco whose model has landed: the model's own mesh (from its .glb), scaled and turned as the game
    does (peak.gd _deco: a size more than a quarter off rescales it), mirrored if flipped;
  - a deco whose model has not landed: its stand-in card (none in front of the play space or 10 m back);
  - a card: a plane at its z.
The eight sweeps:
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
  BUTT (with `near`): two pieces that only meet end to end on one line, nothing close behind: _butts' docstring.
  8. NEAR     two pieces' drawn faces looking the same way, overlapping in the picture, 0.1 mm to 3 cm apart in depth,
              one ending on the other where the camera sees it: the ink outline blinks on that step as the camera moves
              (note 297). Not the same plane (ZFIGHT's). sweep_near's docstring; NEAR_OK lists the deliberate ones.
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
    frozenset(("jardin_terrace", "jardin_island_back")),  # 12-16, a4: the terrace's back edge feathers 15 mm under the body's top on purpose (one lawn); the resolve lifted the terrace 12 mm and the game inked a dashed line across 4.6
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
_glb, _bounds, _faces, _tris = {}, {}, {}, {}
KIT = os.path.normpath(os.path.join(ROOT, "..", "Top Dog Kit", "models"))  # (the landed models, synced or not)
DRAFTS = os.path.normpath(os.path.join(ROOT, "..", "Top Dog Viewer", "drafts"))
# Where a model is read from, the newest first. A draft layout (PEAK_DRAFT, 12-16: the look first) may wear models that have
# landed in the kit and are not synced into the game yet: without the kit's folder each would be swept as a stand-in.
MODEL_DIRS = [MODELS] + ([KIT] if os.environ.get("PEAK_DRAFT") else [])


def _path(name):
    found = [p for p in (os.path.join(f, name + ".glb") for f in MODEL_DIRS) if os.path.exists(p)]
    if found:
        return max(found, key=os.path.getmtime)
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


# THE NEAR SWEEP (Parker 12-11, note 297: "this line here flickers like crazy still"). Deliberate pairs: two names (a model's
# stem, a solid's kind or a card's tone), or (area, name, name) for one area only; each with its reason.
NEAR_OK = {
    ("a0", frozenset(("rail_straight", "dsc_bed_a"))),  # 12-16: the rail climbs out of the ballast at x -45, so some tie always crosses the bed
    ("a3", frozenset(("gruta_agujas_back_wall", "gruta_pendulo_back_wall"))),  # 12-16: 0.03 m2 at (-372, 204); shifting the wall drew a plumb ink line at 3.7
}
NEAR_LO, NEAR_HI = 0.0001, 0.0295  # m: the depth between the two faces (closer is ZFIGHT's; parts set 3 cm apart on purpose pass)
NEAR_CELL = 0.02    # m: the grid the faces are drawn on
NEAR_AREA = 0.02    # m2: overlapping at least this much in the picture
NEAR_EDGE = 0.10    # m: and one ends on the other along at least this much (no end, no step: nothing to ink)
NEAR_BLINK = 0.012  # m: a step under this is on the ink's own threshold (outline_edges.glsl: 0.18 to 0.54 of a pixel's width in
#                     the world, 5 mm at the close frame, 11 at the zoom-out), so its line comes and goes: these are fixed first
NEAR_SIDE = 0.97    # the two faces' normals: within about 14 degrees


def model_tris(name):
    """A model's triangles as the game draws them (the glb's own node places applied), (n, 3, 3), or None."""
    if name in _tris:
        return _tris[name]
    import numpy as np
    g, out = _read(name), []
    if g:
        j, b, bin0 = g

        def acc(i):
            a = j["accessors"][i]
            bv = j["bufferViews"][a["bufferView"]]
            t = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "<u1"}[a["componentType"]]
            nc = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
            sz = np.dtype(t).itemsize * nc
            stride = bv.get("byteStride") or sz
            raw = np.frombuffer(b, np.uint8, count=stride * (a["count"] - 1) + sz, offset=bin0 + bv.get("byteOffset", 0) + a.get("byteOffset", 0))
            rows = np.lib.stride_tricks.as_strided(raw, (a["count"], sz), (stride, 1))
            return np.ascontiguousarray(rows).view(t).reshape(a["count"], nc)

        def local(nd):
            if "matrix" in nd:
                return np.array(nd["matrix"], float).reshape(4, 4).T
            M = np.eye(4)
            x, y, z, w = nd.get("rotation", (0, 0, 0, 1))
            M[:3, :3] = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                         [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                         [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]
            M[:3, :3] *= np.array(nd.get("scale", (1, 1, 1)), float)
            M[:3, 3] = nd.get("translation", (0, 0, 0))
            return M

        def walk(i, M):
            nd = j["nodes"][i]
            M = M @ local(nd)
            if "mesh" in nd:
                for p in j["meshes"][nd["mesh"]]["primitives"]:
                    V = acc(p["attributes"]["POSITION"]).astype(float) @ M[:3, :3].T + M[:3, 3]
                    I = acc(p["indices"]).reshape(-1).astype(np.int64) if "indices" in p else np.arange(len(V))
                    out.append(V[I[:len(I) // 3 * 3]].reshape(-1, 3, 3))
            for k in nd.get("children", []):
                walk(k, M)
        for r in j["scenes"][j.get("scene", 0)]["nodes"]:
            walk(r, np.eye(4))
    _tris[name] = np.concatenate(out).astype(np.float32) if out else None
    return _tris[name]


def _near_tris(aid, c):
    """[(piece, its triangles in the course's metres, its cuts)] for every still thing an area draws."""
    import numpy as np
    from shapely.geometry import Polygon
    from shapely import constrained_delaunay_triangles as cdt
    out = []

    def flat(pts, z):
        g = Polygon(pts).buffer(0)
        t = [list(q.exterior.coords)[:3] for q in cdt(g).geoms] if g.area > 1e-4 else []
        t = [q if (q[1][0] - q[0][0]) * (q[2][1] - q[0][1]) > (q[2][0] - q[0][0]) * (q[1][1] - q[0][1]) else q[::-1] for q in t]  # (its front to the camera: _near_draw drops backs)
        return np.array([[(x, y, z) for x, y in q] for q in t], np.float32) if t else None
    for i, s in enumerate(c.get("solids", [])):
        if s["kind"] == "void" or (s.get("skin") and model_bounds(s["skin"]) is not None):
            continue
        z0, z1 = solid_z(s)
        T = flat(s["pts"], z1)
        if T is not None:
            xs, ys = [p[0] for p in s["pts"]], [p[1] for p in s["pts"]]
            out.append((Piece("solid", s["kind"], min(xs), max(xs), min(ys), max(ys), z0, z1, "%s solid %d" % (aid, i)), T, None))
    for i, cd in enumerate(c.get("cards", [])):
        z = float(cd.get("z", -4.0))
        T = flat(cd["pts"], z)
        if T is not None:
            xs, ys = [p[0] for p in cd["pts"]], [p[1] for p in cd["pts"]]
            out.append((Piece("card", cd.get("tone", "?"), min(xs), max(xs), min(ys), max(ys), z, z, "%s card %d" % (aid, i), card=True), T, None))
    for i, d in enumerate(c.get("decos", [])):
        if d.get("follow") and d["follow"].get("how") not in (None, "wind"):
            continue  # (it moves with its mover: no still step)
        T = model_tris(d["model"])
        b = model_bounds(d["model"])
        if T is None or b is None:
            continue  # (not landed: STANDIN's)
        s, size, (lo, hi) = float(d.get("scale", 1.0)), d.get("size"), b
        sy = s
        if size and d["model"] in STRETCH:
            sy = float(size[1]) / max(hi[1] - lo[1], 1e-4)
        elif size and not d.get("skin"):
            bx, by = hi[0] - lo[0], hi[1] - lo[1]
            if bx > 0.05 and by > 0.05:
                ratio = size[0] / bx if size[0] > size[1] * 2.0 else size[1] / by
                if ratio > 1.3 or ratio < 0.75:
                    s *= ratio
                    sy = s
        W = T * np.array((-s if d.get("flip") else s, sy, s), np.float32)
        if d.get("flip"):
            W = W[:, ::-1]  # (mirrored: the game keeps its fronts its fronts)
        t = math.radians(float(d.get("turn", 0.0)))
        if t:
            W = np.stack((W[..., 0] * math.cos(t) + W[..., 2] * math.sin(t), W[..., 1], W[..., 2] * math.cos(t) - W[..., 0] * math.sin(t)), -1)
        t = math.radians(float(d.get("rot", 0.0)))
        if t:
            W = np.stack((W[..., 0] * math.cos(t) - W[..., 1] * math.sin(t), W[..., 0] * math.sin(t) + W[..., 1] * math.cos(t), W[..., 2]), -1)
        W = W + np.array((d["at"][0], d["at"][1], d["at"][2] if len(d["at"]) > 2 else -0.8), np.float64)
        a, z = W.min((0, 1)), W.max((0, 1))
        cuts = {k: d[k] for k in ("cut_west", "cut_east", "cut_below", "cut_notch") if k in d}
        out.append((Piece("deco", d["model"], float(a[0]), float(z[0]), float(a[1]), float(z[1]), float(a[2]), float(z[2]), "%s deco %d" % (aid, i)), W, cuts))
    return out


def _near_draw(T, cuts, box, shear):
    """A piece's front as the camera sees it, on the grid: (ix0, iy0, depth (-inf: none), normal x, normal y), or None.
    shear: the look's slant (x and y moved by this much a metre of depth): straight on, and from the sides."""
    import numpy as np
    G = NEAR_CELL
    X = (T[..., 0] - box[0] - shear[0] * T[..., 2]) / G
    Y = (T[..., 1] - box[1] - shear[1] * T[..., 2]) / G
    Z = T[..., 2]
    area = (X[:, 1] - X[:, 0]) * (Y[:, 2] - Y[:, 0]) - (X[:, 2] - X[:, 0]) * (Y[:, 1] - Y[:, 0])
    ix0, ix1 = np.ceil(X.min(1) - 0.5).astype(np.int64), np.floor(X.max(1) - 0.5).astype(np.int64)
    iy0, iy1 = np.ceil(Y.min(1) - 0.5).astype(np.int64), np.floor(Y.max(1) - 0.5).astype(np.int64)
    W, H = int(math.ceil((box[2] - box[0]) / G)), int(math.ceil((box[3] - box[1]) / G))
    ix0, iy0, ix1, iy1 = np.maximum(ix0, 0), np.maximum(iy0, 0), np.minimum(ix1, W - 1), np.minimum(iy1, H - 1)
    ok = (area > 1e-7) & (ix1 >= ix0) & (iy1 >= iy0)
    if not ok.any():
        return None
    T, X, Y, Z, area, ix0, ix1, iy0, iy1 = (q[ok] for q in (T, X, Y, Z, area, ix0, ix1, iy0, iy1))
    E1, E2 = T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
    N = np.cross(E1, E2)
    N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    ox, oy = int(ix0.min()), int(iy0.min())
    w, h = int(ix1.max()) - ox + 1, int(iy1.max()) - oy + 1
    depth = np.full(w * h, -np.inf, np.float32)
    who = np.zeros(w * h, np.int32)
    # each triangle's rows, each row's run of cells between its edges (its corners run anticlockwise on the grid: an edge
    # going up bounds it on the right, one going down on the left)
    rows = iy1 - iy0 + 1
    done = np.cumsum(rows)
    for part in np.split(np.arange(len(rows)), np.searchsorted(done, np.arange(1000000, int(done[-1]), 1000000))):
        if not len(part):
            continue
        tri = np.repeat(part, rows[part])
        py = np.arange(len(tri)) - np.repeat(np.cumsum(rows[part]) - rows[part], rows[part]) + iy0[tri]
        cy = py + 0.5
        left, right = ix0[tri].astype(np.float64), ix1[tri].astype(np.float64)
        for e in range(3):
            f = (e + 1) % 3
            dy = (Y[:, f] - Y[:, e])[tri]
            with np.errstate(divide="ignore", invalid="ignore"):
                xe = X[tri, e] + (cy - Y[tri, e]) * (X[:, f] - X[:, e])[tri] / dy - 0.5
            right = np.where(dy > 0, np.minimum(right, xe + 1e-5), right)
            left = np.where(dy < 0, np.maximum(left, xe - 1e-5), left)
        left, right = np.ceil(left).astype(np.int64), np.floor(right).astype(np.int64)
        run = right - left + 1
        ok = run > 0
        tri, py, left, run = tri[ok], py[ok], left[ok], run[ok]
        if not len(tri):
            continue
        # (depth along a row is a straight line: its value at the row's start, and its slope)
        A = 1.0 / area[tri]
        ax, ay = X[tri, 0], Y[tri, 0]
        dz1, dz2 = Z[tri, 1] - Z[tri, 0], Z[tri, 2] - Z[tri, 0]
        zx = ((Y[tri, 2] - ay) * dz1 - (Y[tri, 1] - ay) * dz2) * A
        zy = ((X[tri, 1] - ax) * dz2 - (X[tri, 2] - ax) * dz1) * A
        z_at = Z[tri, 0] + (left + 0.5 - ax) * zx + (py + 0.5 - ay) * zy
        upto = np.cumsum(run)
        for q in np.split(np.arange(len(run)), np.searchsorted(upto, np.arange(4000000, int(upto[-1]), 4000000))):
            if not len(q):
                continue
            r = np.repeat(q, run[q])
            along = np.arange(len(r)) - np.repeat(np.cumsum(run[q]) - run[q], run[q])
            px, yy, z, who_ = left[r] + along, py[r], z_at[r] + along * zx[r], tri[r]
            if cuts:
                wx = box[0] + (px + 0.5) * G + shear[0] * z
                wy = box[1] + (yy + 0.5) * G + shear[1] * z
                keep = np.ones(len(z), bool)
                if "cut_west" in cuts:
                    keep &= wx >= float(cuts["cut_west"])
                if "cut_east" in cuts:
                    keep &= wx <= float(cuts["cut_east"])
                if "cut_below" in cuts:
                    keep &= wy >= float(cuts["cut_below"])
                if "cut_notch" in cuts:
                    keep &= ~((wx > float(cuts["cut_notch"][0])) & (wy < float(cuts["cut_notch"][1])))
                px, yy, z, who_ = px[keep], yy[keep], z[keep], who_[keep]
            at_px = (yy - oy) * w + (px - ox)
            z = z.astype(np.float32)
            np.maximum.at(depth, at_px, z)
            top = z >= depth[at_px]
            who[at_px[top]] = who_[top]
    n = N[who]
    return ox, oy, depth.reshape(h, w), n[:, 0].astype(np.float32).reshape(h, w), n[:, 1].astype(np.float32).reshape(h, w)


BUTT_GAP, BUTT_LEN, BUTT_STEP, BUTT_BACK = 0.005, 1.0, 0.10, 0.5  # m


def _butts(P, D, mine, box, cams):
    """PIECES THAT ONLY BUTT (note 297's line, 12-16: the altar's niche ended exactly where the exit door's side began, with
    the wall 2 m behind): two different pieces, each the front of the picture on its side, whose ends meet on one upright or
    level line (a gap or a lap under BUTT_GAP) for BUTT_LEN or more, their faces within BUTT_STEP in depth, and nothing
    behind the joint for BUTT_BACK: a crack thinner than a pixel opens and shuts along it as the camera moves. Lap one 5 cm
    or more behind the other. (Ends are read from the pieces' bounds: a joint inside a ragged outline is not seen.)"""
    import numpy as np
    G = NEAR_CELL
    hits = []

    def line(i, axis, at, lo, hi):
        """piece i's depth along the cells just inside `at` (a column's or a row's), from lo to hi (cells); -inf: not there"""
        out = np.full(hi - lo, -np.inf, np.float32)
        ox, oy, z = D[i][0], D[i][1], D[i][2]
        k, o, n = (at - ox, oy, z.shape[0]) if axis == 0 else (at - oy, ox, z.shape[1])
        a, b = max(lo, o), min(hi, o + n)
        if 0 <= k < z.shape[1 - axis] and b > a:
            out[a - lo:b - lo] = z[a - o:b - o, k] if axis == 0 else z[k, a - o:b - o]
        return out
    live = [i for i in range(len(P)) if D[i] is not None]
    for axis in (0, 1):
        end = [(P[i][0].x0, P[i][0].x1, P[i][0].y0, P[i][0].y1) if axis == 0 else (P[i][0].y0, P[i][0].y1, P[i][0].x0, P[i][0].x1) for i in live]
        starts = sorted((e[0], n) for n, e in enumerate(end))
        keys = [q[0] for q in starts]
        import bisect
        for n, e in enumerate(end):
            for _, m in starts[bisect.bisect_left(keys, e[1] - BUTT_GAP):bisect.bisect_right(keys, e[1] + BUTT_GAP)]:
                i, k = live[n], live[m]
                pa, pb = P[i][0], P[k][0]
                if i == k or (i >= mine and k >= mine) or pa.kind == pb.kind != "deco" or (pa.card and pb.card):
                    continue
                lo, hi = max(e[2], end[m][2]), min(e[3], end[m][3])
                if hi - lo < BUTT_LEN:
                    continue
                o = box[1 - axis]
                c0, c1 = int((lo - o) / G), int((hi - o) / G)
                seam = (e[1] + end[m][0]) / 2
                at = (seam - box[axis]) / G
                # (two cells off the line either side: an end's bevel and the cell the line itself runs through are passed over)
                ia, ib = int(math.floor(at - 1.5)), int(math.floor(at + 1.5))
                za, zb = line(i, axis, ia, c0, c1), line(k, axis, ib, c0, c1)
                with np.errstate(invalid="ignore"):
                    za, zb = np.where(np.isfinite(za), za, -1e6), np.where(np.isfinite(zb), zb, -2e6)
                    ok = np.abs(za - zb) < BUTT_STEP
                    if ok.sum() * G < BUTT_LEN:
                        continue
                    top = np.minimum(za, zb)
                    for j in live:
                        q = P[j][0]
                        if j in (i, k) or (q.x1 < seam - 0.05 or q.x0 > seam + 0.05 if axis == 0 else q.y1 < seam - 0.05 or q.y0 > seam + 0.05):
                            continue
                        over = np.maximum(line(j, axis, ia, c0, c1), line(j, axis, ib, c0, c1))
                        ok &= ~(over > top - BUTT_BACK)  # (something in front of the joint, or close behind it)
                        if ok.sum() * G < BUTT_LEN:
                            break
                if ok.sum() * G < BUTT_LEN:
                    continue
                # (the longest unbroken run of it, a chip of four cells forgiven: a lattice mast's legs meet its next bay's in
                # many short touches, never a line)
                runs = np.split(np.flatnonzero(ok), np.flatnonzero(np.diff(np.flatnonzero(ok)) > 5) + 1)
                where = max(runs, key=len)
                if (where[-1] - where[0] + 1) * G < BUTT_LEN:
                    continue
                u0, u1 = o + (c0 + where[0]) * G, o + (c0 + where[-1] + 1) * G
                x0, x1, y0, y1 = (seam, seam, u0, u1) if axis == 0 else (u0, u1, seam, seam)
                if not any(x1 > r["rect"][0] - 1.5 * r["half_h"] and x0 < r["rect"][2] + 1.5 * r["half_h"] and y1 > r["rect"][1] - r["half_h"] and y0 < r["rect"][3] + r["half_h"] for r in cams):
                    continue
                a2 = Piece(pa.kind, pa.name, x0, x1, y0, y1, float(top[where].mean()), float(top[where].mean()), pa.where)
                hits.append((a2, pb, "they only butt, on the %s line %s %.2f, %.2f .. %.2f (%.1f m), a step of %.0f mm between their faces, nothing behind for %.1f m" % (
                    "upright" if axis == 0 else "level", "xy"[axis], seam, u0, u1, u1 - u0, 1000 * float(np.median(np.abs(za - zb)[where])), BUTT_BACK)))
    return sorted(hits, key=lambda h: -max(h[0].x1 - h[0].x0, h[0].y1 - h[0].y0))


def sweep_near(aid, c, others=(), shears=((0.0, 0.0),), all_rows=False, butts=None):
    """NEAR-FLUSH FACES (note 297). Every still piece's front is drawn on a 2 cm grid from its real faces (a skin's or a
    deco's own mesh, a card's plane, a bare solid's face at its front), straight on, or along each of `shears`. A pair is a
    hit when, where one of them is what the camera sees, both faces look the same way and lie NEAR_LO .. NEAR_HI apart over
    NEAR_AREA, and the front one ENDS on the other along NEAR_EDGE: that end is the step the ink blinks on. (Two faces that
    only cross have no step, and what a third piece hides is never seen: neither is a hit.) Only different pieces count:
    a model's own cracks and skirts are its maker's. Movers and what moves with them are left out: they have no still step.
    `butts`: a list that takes the pieces that only butt (_butts), found on the same drawing.
    `others`: [(area, course)] either side, for the pairs across a seam (at least one of a pair is this area's)."""
    import numpy as np
    from concurrent.futures import ThreadPoolExecutor
    G = NEAR_CELL
    r = c["region"]
    P = [q for q in _near_tris(aid, c) if q[0].x1 > r[0] - 25.0 and q[0].x0 < r[2] + 25.0 and q[0].y1 > r[1] - 25.0 and q[0].y0 < r[3] + 25.0]
    mine = len(P)
    pad = 1.0
    if not P:
        return []
    box = [min(p.x0 for p, _, _ in P) - pad, min(p.y0 for p, _, _ in P) - pad, max(p.x1 for p, _, _ in P) + pad, max(p.y1 for p, _, _ in P) + pad]
    box = [max(box[0], r[0] - 25.0), max(box[1], r[1] - 25.0), min(box[2], r[2] + 25.0), min(box[3], r[3] + 25.0)]
    for oid, oc in others:
        P += [q for q in _near_tris(oid, oc) if q[0].x1 > box[0] and q[0].x0 < box[2] and q[0].y1 > box[1] and q[0].y0 < box[3]]
    W, H = int(math.ceil((box[2] - box[0]) / G)), int(math.ceil((box[3] - box[1]) / G))
    best = {}
    for shear in shears:
        front = np.full((H, W), -np.inf, np.float32)
        with ThreadPoolExecutor(6) as pool:
            D = list(pool.map(lambda q: _near_draw(q[1], q[2], box, shear), P))
        for d in D:
            if d is not None:
                ox, oy, z = d[0], d[1], d[2]
                v = front[oy:oy + z.shape[0], ox:ox + z.shape[1]]
                np.maximum(v, z, out=v)
        if butts is not None and shear == (0.0, 0.0):
            butts += _butts(P, D, mine, box, c.get("cams", []))
        idx = sorted([i for i in range(len(P)) if D[i] is not None], key=lambda i: D[i][0])
        for n, i in enumerate(idx):
            ax, ay, az, anx, any_ = D[i]
            ah, aw = az.shape
            for k in idx[n + 1:]:
                bx, by, bz, bnx, bny = D[k]
                if bx >= ax + aw:
                    break
                bh, bw = bz.shape
                if (i >= mine and k >= mine) or by >= ay + ah or ay >= by + bh:
                    continue
                pa, pb = P[i][0], P[k][0]
                if pb.z0 > pa.z1 + NEAR_HI or pa.z0 > pb.z1 + NEAR_HI:
                    continue
                if pa.kind == "solid" and pb.kind == "solid":
                    continue  # (two bare solids: the game draws them as one mesh at fixed steps)
                x0, x1, y0, y1 = bx, min(ax + aw, bx + bw), max(ay, by), min(ay + ah, by + bh)
                if (x1 - x0) * (y1 - y0) * G * G < NEAR_AREA:
                    continue
                sa = (slice(y0 - ay, y1 - ay), slice(x0 - ax, x1 - ax))
                sb = (slice(y0 - by, y1 - by), slice(x0 - bx, x1 - bx))
                za, zb = az[sa], bz[sb]
                with np.errstate(invalid="ignore"):
                    gap = np.abs(za - zb)
                    m = (gap >= NEAR_LO) & (gap <= NEAR_HI)
                    if m.sum() * G * G < NEAR_AREA:
                        continue
                    m &= np.maximum(za, zb) >= front[y0:y1, x0:x1] - 1e-4
                if m.sum() * G * G < NEAR_AREA:
                    continue
                nax, nay, nbx, nby = anx[sa], any_[sa], bnx[sb], bny[sb]
                dot = nax * nbx + nay * nby + np.sqrt(np.maximum(0, 1 - nax ** 2 - nay ** 2)) * np.sqrt(np.maximum(0, 1 - nbx ** 2 - nby ** 2))
                m &= dot >= NEAR_SIDE
                over = float(m.sum()) * G * G
                if over < NEAR_AREA:
                    continue
                # where the front one ends on the other: its neighbour cell is not there (or far behind), the other's goes on
                full = np.full((y1 - y0 + 2, x1 - x0 + 2), -np.inf, np.float32)
                fa, fb = full.copy(), full
                for f, z, oy_, ox_ in ((fa, az, ay, ax), (fb, bz, by, bx)):
                    yy0, yy1, xx0, xx1 = max(y0 - 1, oy_), min(y1 + 1, oy_ + z.shape[0]), max(x0 - 1, ox_), min(x1 + 1, ox_ + z.shape[1])
                    f[yy0 - y0 + 1:yy1 - y0 + 1, xx0 - x0 + 1:xx1 - x0 + 1] = z[yy0 - oy_:yy1 - oy_, xx0 - ox_:xx1 - ox_]
                end = np.zeros_like(m)
                with np.errstate(invalid="ignore"):
                    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                        na = fa[1 + dy:1 + dy + m.shape[0], 1 + dx:1 + dx + m.shape[1]]
                        nb = fb[1 + dy:1 + dy + m.shape[0], 1 + dx:1 + dx + m.shape[1]]
                        end |= m & (za > zb) & (na < zb - 0.05) & (np.abs(nb - zb) < 0.05)
                        end |= m & (zb > za) & (nb < za - 0.05) & (np.abs(na - za) < 0.05)
                edge = float(end.sum()) * G
                if edge < NEAR_EDGE and not all_rows:
                    continue
                yy, xx = np.nonzero(end if end.any() else m)
                where = end if end.any() else m
                g = gap[where]
                # (a slanted look moves the picture: back to the course's x and y by the depth)
                zz = np.maximum(za, zb)[where]
                wx, wy = box[0] + (xx + x0 + 0.5) * G + shear[0] * zz, box[1] + (yy + y0 + 0.5) * G + shear[1] * zz
                # (named where the step shows most: the middle of the longest run, not the mean of two far ends)
                row = (edge, over, float(np.median(g)), float(wx.min()), float(wx.max()), float(wy.min()), float(wy.max()), float(np.median(zz)))
                if (i, k) not in best or best[(i, k)][0] < edge:
                    best[(i, k)] = row
    hits = []
    for (i, k), (edge, over, g, x0, x1, y0, y1, z) in sorted(best.items(), key=lambda q: (q[1][2] >= NEAR_BLINK, -q[1][0])):
        a, b = P[i][0], P[k][0]
        names = frozenset((a.name, b.name))
        if not all_rows and (names in NEAR_OK or (aid, names) in NEAR_OK):
            continue
        a2 = Piece(a.kind, a.name, x0, x1, y0, y1, z, z, a.where)  # (the row's place is the step's, not the whole piece's)
        hits.append((a2, b, "%s%.1f mm apart at x %.2f .. %.2f, y %.2f .. %.2f; a step %.1f m long, overlapping %.2f m2" % (
            "BLINKS: " if g < NEAR_BLINK else "", g * 1000, x0, x1, y0, y1, edge, over)))
    return hits


NEAR_LOOKS = ((0.0, 0.0), (0.35, 0.0), (-0.35, 0.0), (0.0, 0.3), (0.0, -0.3))  # (straight on, and toward the picture's four sides)


def newest(aid, game_only=False):
    """An area's layout file: its draft when that is the newer (as the viewer reads it), else the game's."""
    g, d = os.path.join(COURSE, aid + ".json"), os.path.join(DRAFTS, aid + ".json")
    return d if not game_only and os.path.exists(d) and os.path.getmtime(d) >= os.path.getmtime(g) else g


NEAR_TILE = 60.0  # m: the most that is drawn at once (the stage file's region is the whole mountain: 30 to 60 GB in one go)


def near_tiles(aid, c, others, box, all_rows, butts):
    """sweep_near over `box` (or the whole region) in tiles of NEAR_TILE at most, each drawn with 25 m round it: a hit is the
    tile's that holds its middle, so none is told twice."""
    r = c["region"]
    if box:
        r = [max(r[0], box[0]), max(r[1], box[1]), min(r[2], box[2]), min(r[3], box[3])]
        if r[2] <= r[0] or r[3] <= r[1]:
            return []
    nx, ny = (max(1, int(math.ceil((r[k + 2] - r[k]) / NEAR_TILE))) for k in (0, 1))
    if nx * ny == 1 or (not box and aid != "st"):
        return sweep_near(aid, dict(c, region=r), others, NEAR_LOOKS, all_rows=all_rows, butts=butts)
    w, h = (r[2] - r[0]) / nx, (r[3] - r[1]) / ny
    hits = []
    for j in range(ny):
        for i in range(nx):
            t = [r[0] + i * w, r[1] + j * h, r[0] + (i + 1) * w, r[1] + (j + 1) * h]

            def own(q):
                x, y = (q[0].x0 + q[0].x1) / 2, (q[0].y0 + q[0].y1) / 2
                return (t[0] <= x < t[2] or (i == 0 and x < t[0]) or (i == nx - 1 and x >= t[2])) and \
                    (t[1] <= y < t[3] or (j == 0 and y < t[1]) or (j == ny - 1 and y >= t[3]))
            b = []
            hits += [q for q in sweep_near(aid, dict(c, region=t), others, NEAR_LOOKS, all_rows=all_rows, butts=b) if own(q)]
            butts += [q for q in b if own(q)]
    return hits


def near_main(args):
    import time
    game_only = "--game" in args
    box = next((([float(v) for v in a.split(",")]) for a in args if a.count(",") == 3), None)
    if not game_only and KIT not in MODEL_DIRS:
        MODEL_DIRS.append(KIT)
    order = AREAS + ["st"]
    want = [a for a in args if a in order] or order
    files = {a: newest(a, game_only) for a in order}
    C = {a: json.load(open(files[a], encoding="utf-8")) for a in order}
    total = 0
    for aid in want:
        t = time.time()
        k = order.index(aid)
        # (a seam's pair is the later area's, as SEAM's: the area before and the stage file are its others)
        others = [(o, C[o]) for o in ([order[k - 1]] if 0 < k < len(AREAS) else []) + (["st"] if aid != "st" else [])]
        butts = []
        hits = near_tiles(aid, C[aid], others, box, "--all" in args, butts)
        if box:
            hits = [h for h in hits if h[0].x1 >= box[0] and h[0].x0 <= box[2] and h[0].y1 >= box[1] and h[0].y0 <= box[3]]
            butts = [h for h in butts if h[0].x1 >= box[0] and h[0].x0 <= box[2] and h[0].y1 >= box[1] and h[0].y0 <= box[3]]
        total += len(hits)
        print("%s: NEAR %d, %d of them on the ink's threshold; BUTT %d  (%s, %.0f s)" % (aid, len(hits), sum(h[2].startswith("BLINKS") for h in hits), len(butts), "draft" if files[aid].startswith(DRAFTS) else "the game's layout", time.time() - t))
        for a, b, why in hits:
            print("  %s (%s) with %s (%s): %s" % (a.label(), a.where, b.label(), b.where, why))
        for a, b, why in butts:
            print("  BUTT %s (%s) with %s (%s): %s" % (a.label(), a.where, b.label(), b.where, why))
        sys.stdout.flush()
    if len(want) > 1:
        print("NEAR %d in all" % total)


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
    if sys.argv[1:2] == ["near"]:
        near_main(sys.argv[2:])
        sys.exit(0)
    args = [a for a in sys.argv[1:] if not a.startswith("-")]
    res = run(args or AREAS)
    for aid, r in res.items():
        print("%s: %s" % (aid, counts(r)))
    if not args:
        write_report(res)
        print("->", os.path.relpath(REPORT, ROOT))

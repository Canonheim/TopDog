"""
peaklib: how the Peak of DeGayo's course is written.

An area is a Python file in tools/peak/areas/ that builds an Area and calls save().
save() checks it and writes stages/peak/course/<id>.json, which the game loads
(stages/peak/peak.gd). The rules for authors are in docs/peak/AUTHORING.md.

Coordinates: metres, y up, x NEGATIVE into the mountain. Local (0, 0) is the trailhead.
"""
import json, math, os

_HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(_HERE, "..", ".."))
COURSE_DIR = os.path.join(ROOT, "stages", "peak", "course")
PREVIEW_DIR = os.path.join(ROOT, "docs", "peak", "preview")

G = 2.79  # gravity on a climber, m/s2 (tests/peak_probe)
REACH = 1.9  # the longest plain reach between two holds, m
FLING_SPEED = {"F1": 3.4, "F2": 4.8, "F3": 6.1, "F4": 7.6, "F5": 8.9}  # release speeds, m/s

# ---------------------------------------------------------------- the frame every area fits
# id: (name, region (x0, y0, x1, y1), entry, exit)
FRAME = {
    "a0": ("La Estación", (-212, -34, 24, 10), (6, 0), (-211, -29.6)),  # (x to 24: the town's edge out past the yellow house, Parker 11-20)  # (note 146: the ride 59 m longer, to the mine's moved door)
    "a1": ("La Mina Vieja", (-351, -53, -205, 90), (-211, -29.6), (-232, 90)),  # (note 146: moved 59 m west and 17 m down; La Esclusa above it to y 90)
    "a2": ("Las Aguas Negras", (-462, 86, -226, 176), (-232, 90), (-452, 176)),
    "a3": ("La Gruta de Cristal", (-462, 176, -306, 276), (-452, 178), (-306, 270)),
    "a4": ("El Jardín de Hongos", (-294, 264, -182, 376), (-294, 270), (-294, 370)),
    "a5": ("El Templo del Primer Perro", (-440, 344, -306, 484), (-306, 372), (-306, 480)),  # (down to 344: the lower hall's void, 11-27)
    "a6": ("La Chimenea", (-294, 476, -214, 588), (-294, 480), (-232, 582)),
    "a7": ("Los Riscos del Viento", (-262, 570, -160, 690), (-228, 580), (-244, 688)),
    "a8": ("El Teleférico", (-285, 684, -140, 790), (-244, 688), (-272, 786)),
    "a9": ("El Glaciar", (-335, 784, -250, 888), (-274, 788), (-306, 886)),
    "a10": ("La Cresta de la Tormenta", (-360, 884, -285, 966), (-306, 888), (-336, 964)),
    "a11": ("La Cumbre", (-500, 962, -317, 1072), (-336, 966), (-406.0, 1067.9)),  # (v3, the slim summit 12-07: the belt on the winners' stand)  # (the summit v2, note 148: the monastery, x -330 .. -496, to the belt at 1069)
    "st": ("The mountain's structure", (-720, -40, 40, 1020), (0, 0), (0, 0)),
    "lab": ("The lab (tests only)", (-80, -10, 80, 60), (0, 0), (0, 0)),
}
POZO = (-306.0, -294.0, 176.0, 480.0)  # x west, x east, y bottom, y top (the well)

# ---------------------------------------------------------------- the camera's frame (note 179)
# The close camera as game/main.gd's _peak_camera has it (a climber holding on, still): it shows `half` m above and
# below its middle, half * ASPECT either side; a zone's half over CAM_HALF_MAX is cut to it and its lean (bias)
# cut in proportion; the lean down is at most CAM_DOWN_MAX; the middle is aimed half * 0.08 over the climber.
CAM_HALF_MAX = 5.5
CAM_DOWN_MAX = 1.0
CAM_ASPECT = 16.0 / 9.0
# THE HUD'S CORNER (note 178/179): the mountain and the odometer fill about the lower-left 35% across and 18% up.
CAM_HUD = (0.35, 0.18)
CAM_EDGE = 0.2  # the climber's middle no nearer than this share of the screen to any edge
CAM_BODY = (0.45, 0.9)  # the climber's half width and half height about its middle (m), for the HUD test


def cam_spot(half_h, bias, close=None):
    """Where the climber's middle sits on the screen inside a camera zone: (share across from the left, share up
    from the bottom), as the close camera frames a climber holding still (game/main.gd)."""
    cap = close if close else CAM_HALF_MAX
    half = float(half_h)
    bx, by = float(bias[0]), float(bias[1])
    if half > cap:
        bx, by = bx * cap / half, by * cap / half
        half = cap
    by = max(by, -CAM_DOWN_MAX)
    rx, ry = -bx, -(by + half * 0.08)  # the climber from the screen's middle, m
    return 0.5 + rx / (2.0 * half * CAM_ASPECT), 0.5 + ry / (2.0 * half), half


def cam_faults(c):
    """Note 179's rule for one camera zone (a dict as written): [] or what is wrong. The climber is never framed
    under the HUD's lower-left corner, nor nearer than CAM_EDGE of the screen to any edge."""
    fx, fy, half = cam_spot(c["half_h"], c["bias"], c.get("close"))
    out = []
    bw, bh = CAM_BODY[0] / (2.0 * half * CAM_ASPECT), CAM_BODY[1] / (2.0 * half)
    if fx - bw < CAM_HUD[0] and fy - bh < CAM_HUD[1]:
        out.append("the climber under the HUD's corner (at %.0f%% across, %.0f%% up)" % (100 * fx, 100 * fy))
    if min(fx, 1 - fx, fy, 1 - fy) < CAM_EDGE:
        out.append("the climber at the screen's edge (at %.0f%% across, %.0f%% up; %.0f%% is the least)" % (100 * fx, 100 * fy, 100 * CAM_EDGE))
    return out


def cam_report(aids=None):
    """Every camera zone on the mountain that breaks note 179's rule, from the course files as built."""
    rows = []
    for aid in aids or [a for a in FRAME if a not in ("st", "lab")]:
        path = os.path.join(COURSE_DIR, aid + ".json")
        if not os.path.exists(path):
            continue
        data = json.load(open(path, encoding="utf-8"))
        for i, c in enumerate(data.get("cams", [])):
            for f in cam_faults(c):
                rows.append("%s cam %d %s half %.1f bias %s: %s" % (aid, i, c["rect"], c["half_h"], c["bias"], f))
    return rows

# ---------------------------------------------------------------- surface kinds
# grip: can a hand or foot stick. tone: the palette slot it's painted with.
# hold: what holding it does (None = it just holds).
KINDS = {
    # ---- grip (pale, matte, dry)
    "rock": {"grip": True, "tone": "rock"},
    "rock2": {"grip": True, "tone": "rock2"},
    "wood": {"grip": True, "tone": "wood"},
    "plank": {"grip": True, "tone": "wood2"},
    "iron": {"grip": True, "tone": "iron"},
    "stone": {"grip": True, "tone": "stone"},
    "brick": {"grip": True, "tone": "brick"},
    "crystal": {"grip": True, "tone": "crystal"},
    "root": {"grip": True, "tone": "root"},
    "shell": {"grip": True, "tone": "accent"},
    "gill": {"grip": True, "tone": "gill"},
    "cap": {"grip": True, "tone": "accent"},
    "snow": {"grip": True, "tone": "snow"},
    "bone": {"grip": True, "tone": "bone"},
    "gold": {"grip": True, "tone": "gold"},
    "paint": {"grip": True, "tone": "accent"},  # painted steel, gondolas
    # ---- slick (dark, glossy, wet): never grips
    "mud": {"grip": False, "tone": "slick"},
    "wet": {"grip": False, "tone": "slick"},
    "slime": {"grip": False, "tone": "slick"},
    "glass": {"grip": False, "tone": "slick"},
    "grease": {"grip": False, "tone": "slick"},
    "blackice": {"grip": False, "tone": "slick"},
    "scree": {"grip": False, "tone": "slick"},
    "slag": {"grip": False, "tone": "slick"},
    # ---- special holds (bright, unmistakable)
    "hot": {"grip": True, "tone": "hot", "hold": {"type": "timed", "t": 1.2, "rearm": 0.8}},
    "hotpipe": {"grip": True, "tone": "hot", "hold": {"type": "timed", "t": 1.5, "rearm": 0.8}},
    "ice": {"grip": True, "tone": "ice", "hold": {"type": "timed", "t": 2.0, "rearm": 0.6}},
    "icicle": {"grip": True, "tone": "ice", "hold": {"type": "crumble", "t": 1.5, "respawn": 9.0}},  # (note 85: 0.7 s was too short; 1.5 a first try)
    "rotten": {"grip": True, "tone": "weak", "hold": {"type": "crumble", "t": 1.2, "respawn": 8.0}},
    "brittle": {"grip": True, "tone": "weak", "hold": {"type": "crumble", "t": 0.8, "respawn": 8.0}},
    "snowbridge": {"grip": True, "tone": "snow", "hold": {"type": "crumble", "t": 1.0, "respawn": 10.0}},
    # (11-12 playtest: Parker asked for more things to break, and to LOOK breakable. Every
    # breaking piece is drawn cracked by the game; these two are the iron and the crystal.)
    "rusty": {"grip": True, "tone": "rust", "hold": {"type": "crumble", "t": 1.0, "respawn": 8.0}},      # iron rusted through
    "crazed": {"grip": True, "tone": "crazed", "hold": {"type": "crumble", "t": 1.3, "respawn": 8.0}},   # a cracked crystal plate
    # (11-12 playtest: Parker asked for more things to break, and to LOOK breakable. Every
    # breaking piece is drawn cracked by the game; these two are the iron and the crystal.)
    "rusty": {"grip": True, "tone": "rust", "hold": {"type": "crumble", "t": 1.0, "respawn": 8.0}},      # iron rusted through
    "crazed": {"grip": True, "tone": "crazed", "hold": {"type": "crumble", "t": 1.3, "respawn": 8.0}},   # a cracked crystal plate
    # (11-12 playtest: Parker asked for more things to break, and to LOOK breakable. Every
    # breaking piece is drawn cracked by the game; these two are the iron and the crystal.)
    "rusty": {"grip": True, "tone": "rust", "hold": {"type": "crumble", "t": 1.0, "respawn": 8.0}},      # iron rusted through
    "crazed": {"grip": True, "tone": "crazed", "hold": {"type": "crumble", "t": 1.3, "respawn": 8.0}},   # a cracked crystal plate
    "metal": {"grip": True, "tone": "iron"},  # lightning takes it (see strike zones)
    "void": {"grip": False, "tone": "none"},  # an unseen wall at the world's edge (the structure only)
}

# ---------------------------------------------------------------- palettes (one per area)
# rock/rock2: grip rock. slick: the dark wet no. back/back2/back3: the card layers behind.
# sun/amb/sky: the light. Colours are sRGB hex.
_COMMON = {"wood": "#C9903F", "wood2": "#B07A32", "iron": "#B5532A", "root": "#A9825A", "bone": "#E9E2CE",
           "gold": "#E8B33A", "snow": "#F4F7FA", "ice": "#9FDDF2", "hot": "#F0541E", "weak": "#A99C86",
           "edge": "#8A6A45", "drip": "#8A6442", "stone": "#C8B79A", "brick": "#B8674A", "gill": "#F0E3C2",
           "crystal": "#EDE3FF", "rust": "#C9935F", "crazed": "#E2D2FF"}
PALETTES = {
    "town": {"rock": "#D9C7A2", "rock2": "#C7A77A", "slick": "#3A2616", "accent": "#D8262E",
             "back": "#C9B48E", "back2": "#B29A72", "back3": "#9C8460", "sky": "#8FD0FF", "sun": 1.25, "amb": "#D9D7DA", "inside": 0.0},
    "mine": {"rock": "#A3B0BA", "rock2": "#A37747", "slick": "#3A2616", "accent": "#E0B040",
             "back": "#4E4A52", "back2": "#3B383F", "back3": "#2A282D", "sky": "#120C08", "sun": 0.34, "amb": "#8F7050", "inside": 1.0},
    "river": {"rock": "#9FB0A8", "rock2": "#86988F", "slick": "#3A2616", "accent": "#4FB7A6", "brick": "#8C7B6C",
              "back": "#3F5A63", "back2": "#2E454D", "back3": "#1F3138", "sky": "#0A1216", "sun": 0.30, "amb": "#5E8690", "inside": 1.0},
    "crystal": {"rock": "#CDB6F2", "rock2": "#B59BE6", "slick": "#3A2616", "accent": "#7FE3F0",
                "back": "#55409A", "back2": "#3D2C78", "back3": "#2A1C58", "sky": "#0E0824", "sun": 0.36, "amb": "#8E7ACB", "inside": 1.0},
    "fungus": {"rock": "#B7C98C", "rock2": "#9DB274", "slick": "#3A2616", "accent": "#F28A1E",
               "back": "#456B40", "back2": "#33522F", "back3": "#223A20", "sky": "#0A160B", "sun": 0.34, "amb": "#6E9E60", "inside": 1.0},
    "temple": {"rock": "#D2A070", "rock2": "#BE8858", "slick": "#3A2616", "accent": "#2FA58A", "stone": "#D8BE94",
               "back": "#4F4353", "back2": "#3B313F", "back3": "#29222C", "sky": "#140C08", "sun": 0.34, "amb": "#9E7046", "inside": 1.0},
    "chimney": {"rock": "#B8A092", "rock2": "#A08878", "slick": "#3A2616", "accent": "#F2A21E",
                "back": "#4C3038", "back2": "#38232B", "back3": "#26171D", "sky": "#1C0A06", "sun": 0.38, "amb": "#B05A38", "inside": 1.0},
    "cliffs": {"rock": "#E6DCC6", "rock2": "#D2C4A6", "slick": "#3A2616", "accent": "#D8262E", "wood2": "#B89464", "wood_set": "drywood",  # (12-03, a7 art pass: the held planks paler and drier, aiming at luma 165-185; st has no plain planks; the fitted planks are the cliffs' own fit_drywood_* once landed)
               "back": "#B9C4CE", "back2": "#9FB0C0", "back3": "#8AA0B6", "sky": "#58A8F0", "sun": 1.3, "amb": "#D5DCE6", "inside": 0.0},
    "cable": {"rock": "#E2D2B4", "rock2": "#CDB893", "slick": "#3A2616", "accent": "#D8262E", "iron": "#C4502C",
              "back": "#D9C6A6", "back2": "#C3AC8C", "back3": "#A9927A", "sky": "#F2B66A", "sun": 1.2, "amb": "#E6D2B8", "inside": 0.0},
    "glacier": {"rock": "#C9D6DE", "rock2": "#AEBFCB", "slick": "#3A2616", "accent": "#3F8FD0",
                "back": "#A8C8E0", "back2": "#8DB4D2", "back3": "#789FC2", "sky": "#9CCBEF", "sun": 1.35, "amb": "#C8DCEC", "inside": 0.0},
    "storm": {"rock": "#A9AEB8", "rock2": "#8E949F", "slick": "#3A2616", "accent": "#E0287A",
              "back": "#5C6470", "back2": "#474E5A", "back3": "#343A45", "sky": "#3A414E", "sun": 0.55, "amb": "#7E8794", "inside": 0.0},
    "summit": {"rock": "#EBD9A8", "rock2": "#D9C084", "slick": "#3A2616", "accent": "#F28A1E",
               "back": "#F2C46A", "back2": "#E8A552", "back3": "#D98A45", "sky": "#F7B85A", "sun": 1.15, "amb": "#E6CFA6", "inside": 0.0},
}
for _p in PALETTES.values():
    for _k, _v in _COMMON.items():
        _p.setdefault(_k, _v)


def _f(v):
    return round(float(v), 3)


def _pt(p):
    return [_f(p[0]), _f(p[1])]


def _pts(pts):
    return [_pt(p) for p in pts]


def box_pts(cx, cy, w, h, rot=0.0):
    """A box's four corners (counter-clockwise), centre (cx, cy), turned rot degrees."""
    c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    out = []
    for dx, dy in ((-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)):
        out.append((cx + dx * c - dy * s, cy + dx * s + dy * c))
    return out


def ngon(cx, cy, r, n=8, rot=0.0, sx=1.0, sy=1.0):
    return [(cx + math.cos(math.radians(rot) + i * math.tau / n) * r * sx,
             cy + math.sin(math.radians(rot) + i * math.tau / n) * r * sy) for i in range(n)]


def _area2(pts):
    return sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))


def ccw(pts):
    pts = list(pts)
    return pts if _area2(pts) > 0 else pts[::-1]


def fling_speed(dx, dy):
    """The slowest release that carries a body dx across and dy up (ballistic, m/s)."""
    return math.sqrt(G * (dy + math.hypot(dx, dy)))


class Area:
    def __init__(self, aid, palette):
        assert aid in FRAME, aid
        self.id = aid
        self.name, self.region, self.entry, self.exit = FRAME[aid]
        assert palette in PALETTES, palette
        self.palette = palette
        self.solids, self.movers, self.ropes, self.bodies = [], [], [], []
        self.zones, self.spawners, self.cards, self.decos = [], [], [], []
        self.lights, self.cams, self.fx, self.statues, self.challenges = [], [], [], [], []
        self.boards = []  # the boards rock falls leave by (see `board`)
        self.levers = []  # levers a hand takes and draws over (see `lever`)
        self.openings = []  # [x0, y0, x1, y1]: where this area's shell is open on purpose
        self.critters = []  # placed things that answer a touch: frogs in holes, big bugs (see `critter`)
        self.discs = []  # turning spike discs behind the play plane, their spikes held as they cross it (`spike_disc`)
        self._ids = set()
        self.warnings = []
        self._shift = None  # (dx, dy, the lists' lengths when it began, when it ended): see begin_shift

    # ------------------------------------------------------------ moving a whole area (note 146)
    _LISTS = ("solids", "movers", "ropes", "bodies", "zones", "spawners", "cards", "decos", "lights", "cams", "fx",
              "statues", "challenges", "boards", "levers", "openings", "critters", "discs")

    def begin_shift(self, dx, dy):
        """MOVE EVERYTHING PLACED FROM HERE ON by (dx, dy), until end_shift (note 146: the mine moved 59 m west
        and 17 m down as one offset). The files keep writing today's numbers; save() moves what was placed in
        between: every solid, mover, rope, body, zone, spawner, board, lever, card, deco, light, camera, effect,
        statue, challenge (its anchor and its moves) and opening."""
        self._shift = [dx, dy, {k: len(getattr(self, k)) for k in self._LISTS}, None]

    def end_shift(self):
        """What is placed after this is written where it stands (the new section, beside the moved mine)."""
        self._shift[3] = {k: len(getattr(self, k)) for k in self._LISTS}

    def _apply_shift(self):
        if not self._shift:
            return
        dx, dy, m0, m1 = self._shift
        self._shift = None

        def P(p):
            return [_f(p[0] + dx), _f(p[1] + dy)] + list(p[2:])

        def R(r):
            return [_f(r[0] + dx), _f(r[1] + dy), _f(r[2] + dx), _f(r[3] + dy)]

        def items(k):
            lst = getattr(self, k)
            return lst[m0[k]:(m1[k] if m1 else len(lst))]

        for s in items("solids"):
            s["pts"] = [P(q) for q in s["pts"]]
        for m in items("movers") + items("bodies"):
            m["at"] = P(m["at"])
            if "hinge" in m:
                m["hinge"] = P(m["hinge"])
            if "string" in m:
                m["string"] = P(m["string"])
            mo = m.get("motion", {})
            if mo.get("pts"):
                mo["pts"] = [P(q) for q in mo["pts"]]
        for r in items("ropes"):
            r["at"] = P(r["at"])
            if "to" in r:
                r["to"] = P(r["to"])
        for z in items("zones"):
            if "rect" in z:
                z["rect"] = R(z["rect"])
            if "surface" in z:
                z["surface"] = _f(z["surface"] + dy)
            for k in ("a", "b", "at", "to"):
                if k in z and isinstance(z[k], list) and len(z[k]) >= 2 and z["type"] not in ("bounce_unused",):
                    if k == "to" and z["type"] != "pipe":
                        continue
                    z[k] = P(z[k])
        for o in items("spawners") + items("levers") + items("decos") + items("lights") + items("statues") + items("critters"):
            o["at"] = P(o["at"])
        for o in items("discs"):
            o["at"] = [_f(o["at"][0] + dx), _f(o["at"][1] + dy), o["at"][2]]
        for o in items("critters"):
            if "zone" in o:
                o["zone"] = R(o["zone"])
        for b in items("boards"):
            for k in ("a", "b", "c"):
                if k in b:
                    b[k] = P(b[k])
            b["gone"] = _f(b["gone"] + dy)
        for c in items("cards"):
            c["pts"] = [P(q) for q in c["pts"]]
        for c in items("cams") + items("fx"):
            c["rect"] = R(c["rect"])
            if "x" in c:
                c["x"] = _f(c["x"] + dx)
        for c in items("challenges"):
            c["anchor"] = P(c["anchor"])
            for mv in c.get("moves", []):
                for i in (1, 2):
                    if i < len(mv) and isinstance(mv[i], (list, tuple)):
                        mv[i] = P(list(mv[i]))
        lst = self.openings
        lst[m0["openings"]:(m1["openings"] if m1 else len(lst))] = [R(o) for o in items("openings")]

    # ------------------------------------------------------------ static rock
    def solid(self, pts, kind="rock", hold=None, z=None, tag=None, ghost=False, skin=None, fit=None, hull=None, stand=None):
        """Any simple polygon of solid stuff. stand (E2, 12-09): {"sound": name, "db", "pitch", "burst", "scale",
        "tone", "gap"}: played as a foot comes onto it (a8.1's step: {"sound": "plank_creak"}; the tin: "tin_boom").
        A hold's own def may carry "take" (E2): {"burst", "scale", "tone", "sound", "db", "every"}, as a hand takes it
        (any type; {"type": "touch", "take": {"burst": "chalk"}} is a hold that does nothing else).
        ghost=True: drawn, but nothing touches it
        (a ladder's rails, a frame behind the holds). skin="model_name": once that kit
        model has landed this solid is not drawn (the model, placed by a deco with
        skin=True, is its look); until then it is drawn as usual.
        hull=pts: what is touched, when it isn't the drawn box (note 226: a mushroom cap drawn and squashed as its
        fitted box, touched as its own traced outline). Only for a solid with a tag or a hold (its own body)."""
        assert kind in KINDS, kind
        pts = ccw(pts)
        assert len(pts) >= 3
        s = {"pts": _pts(pts), "kind": kind}
        if ghost:
            s["ghost"] = True
        if fit:
            s["fit"] = fit  # the kit piece this box wears: kit/models/fit_<fit>.glb (docs/peak/FITTED_KIT.md)
        if skin:
            s["skin"] = skin
        if hold is not None:
            s["hold"] = hold
        if stand:
            s["stand"] = stand
        if z is not None:
            s["z"] = [_f(z[0]), _f(z[1])]
        if tag:
            s["tag"] = tag
        if hull is not None:
            assert tag or hold is not None, "a hull needs the solid's own body: give it a tag or a hold"
            s["hull"] = _pts(ccw(hull))
        self.solids.append(s)
        return s

    def box(self, cx, cy, w, h, kind="rock", rot=0.0, **kw):
        return self.solid(box_pts(cx, cy, w, h, rot), kind, **kw)

    def ledge(self, x0, x1, y, kind="rock", t=0.6, **kw):
        """A platform whose TOP is at y, from x0 to x1, t thick."""
        a, b = min(x0, x1), max(x0, x1)
        return self.solid([(a, y - t), (b, y - t), (b, y), (a, y)], kind, **kw)

    def beam(self, p0, p1, t=0.3, kind="wood", **kw):
        """A straight bar from p0 to p1, t thick (a beam, a pipe, a rung, a branch)."""
        dx, dy = p1[0] - p0[0], p1[1] - p0[1]
        L = math.hypot(dx, dy)
        return self.box((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, L, t, kind, math.degrees(math.atan2(dy, dx)), **kw)

    def ladder(self, x, ys, w=0.8, kind="iron", t=0.09, rail=0.11, rails=True, crooked=None, skin=None):
        """A BROKEN IRON LADDER (Parker 11-12: "make it an actual ladder you climb on but
        only the sideways rungs have collision"; then: "an actual broken rusted ish ladder
        with rungs missing and some at angles ... a metal ladder with rungs that stick
        outwards like a bracket kind of shape"). x is its middle, ys the height of each
        rung's TOP. Each rung is a thin bar you can hold and stand on, and wears the kit's
        bracket rung (fit_ladder_rung). Leave rungs out of `ys` for a broken stretch. The
        rails are drawn only (fit_ladder_rail), and only beside the rungs that are left:
        where the rungs are gone the rails are gone too, and the first missing rung of
        each gap hangs broken from one foot (fit_ladder_rung_bent: nothing holds it).
        crooked: {index of a rung in the sorted ys: degrees}: rungs that sag at an angle
        (still solid: they hold).
        skin: one model for the whole run (MINE_PASS C6): once it has landed it is the ladder's look, its rails, rungs
        and broken rungs, and the rungs' solids are only what the climb holds (the rails' drawn pieces and the bent
        rungs' decos give way to it). Its contract: origin (x, the lowest rung's top), z 0, up +y; rung i (the sorted
        ys) is a bar w wide whose top is at ys[i] - ys[0], t thick, turned crooked[i] degrees about z (counter-clockwise
        as the camera sees it); the rails stand at x -/+ w / 2."""
        ys = sorted(ys)
        crooked = crooked or {}
        skin_kw = {"skin": skin} if skin else {}
        landed = bool(skin) and os.path.exists(os.path.join(ROOT, "kit", "models", skin + ".glb"))
        for i, y in enumerate(ys):
            pts = box_pts(x, y - t / 2, w, t, crooked.get(i, 0.0))
            self.solid(pts, kind, fit="ladder_rung", **skin_kw)
        if skin and ys:
            self.deco(skin, x, ys[0], z=0.0, size=(w + 0.2, ys[-1] - ys[0] + 0.7, 0.45), tone=kind, skin=True)
        if not (rails and ys):
            return
        gaps = sorted(b - a for a, b in zip(ys, ys[1:]))
        step = gaps[len(gaps) // 2] if gaps else 0.75
        runs = [[ys[0]]]
        for a, b in zip(ys, ys[1:]):
            if b - a > step * 1.6:
                runs.append([b])
            else:
                runs[-1].append(b)
        for run in runs[:-1]:
            if not landed:
                self.deco("fit_ladder_rung_bent", x, run[-1] + step - t / 2, z=0.0)
        for ri, run in enumerate(runs):
            # (under a gap the rails run on far enough to carry the broken rung's foot)
            y0, y1 = run[0] - 0.4, run[-1] + (step + 0.32 if ri < len(runs) - 1 else 0.3)
            n = max(1, math.ceil((y1 - y0) / 2.3))
            seg = (y1 - y0) / n
            for rx in (x - w / 2, x + w / 2):
                for k in range(n):
                    a, b = y0 + seg * k, y0 + seg * (k + 1)
                    self.solid([(rx - rail / 2, a), (rx + rail / 2, a), (rx + rail / 2, b), (rx - rail / 2, b)],
                               kind, ghost=True, fit="ladder_rail", **skin_kw)

    def hold(self, x, y, r=0.22, kind="rock", n=6, **kw):
        """A small nub to grab."""
        return self.solid(ngon(x, y, r, n, rot=30), kind, **kw)

    def patch(self, p0, p1, kind="rock", t=0.3, **kw):
        """A strip of another surface lying ON a wall, from p0 to p1 along it (t thick,
        centred on the line, so it covers the wall's skin and stands t/2 proud)."""
        return self.beam(p0, p1, t, kind, **kw)

    def cave(self, pts, kinds=None, default="wet", thick=3.0, skins=None):
        """A room: `pts` is the closed outline of the AIR. Every edge gets a slab of rock
        `thick` deep behind it. kinds: {edge index: kind}; edge i runs pts[i] -> pts[i+1].
        Edges not named are `default` (slick). skins: {edge index: model}, each edge's slab
        and the corner filler at its start wear it. Returns the outline, counter-clockwise."""
        kinds = kinds or {}
        skins = skins or {}
        flipped = _area2(pts) < 0
        n = len(pts)
        if flipped:
            # keep the author's edge numbers: edge i is still pts[i] -> pts[i+1]
            order = [(pts[(i + 1) % n], pts[i], kinds.get(i, default)) for i in range(n)]
        else:
            order = [(pts[i], pts[(i + 1) % n], kinds.get(i, default)) for i in range(n)]
        for e, (a, b, kind) in enumerate(order):
            if kind is None:
                continue  # an opening: no slab
            self._slab(a, b, kind, thick, skin=skins.get(e))
        # Corner fillers: where two slabs turn away from each other they leave a wedge
        # behind the corner. Fill it (with the slick default, or the edges' own kind when
        # both sides agree).
        m = len(order)
        for i in range(m):
            a0, b0, k0 = order[i - 1]
            a1, b1, k1 = order[i]
            if k0 is None or k1 is None:
                continue
            n0, n1 = self._normal(a0, b0), self._normal(a1, b1)
            if n0 is None or n1 is None:
                continue
            v = a1
            tri = [v, (v[0] + n0[0] * thick, v[1] + n0[1] * thick), (v[0] + n1[0] * thick, v[1] + n1[1] * thick)]
            if abs(_area2(tri)) > 0.05 and (n0[0] * n1[1] - n0[1] * n1[0]) > 0:
                self.solid(tri, k0 if k0 == k1 else (default or "wet"), skin=skins.get(i))
        return ccw(pts)

    @staticmethod
    def _normal(a, b):
        dx, dy = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dy)
        return None if L < 1e-6 else (dy / L, -dx / L)

    def wall(self, pts, kinds=None, default="wet", thick=3.0, rock_on="left", skins=None):
        """An open run of wall (the outside faces). Rock lies on `rock_on` of the direction
        of travel pts[0] -> pts[-1]. skins: {edge index: model}, as cave()'s."""
        kinds = kinds or {}
        skins = skins or {}
        for i in range(len(pts) - 1):
            kind = kinds.get(i, default)
            if kind is None:
                continue
            a, b = pts[i], pts[i + 1]
            if rock_on == "left":
                a, b = b, a
            self._slab(a, b, kind, thick, skin=skins.get(i))

    def _slab(self, a, b, kind, thick, skin=None):
        # air is on the LEFT of a -> b (counter-clockwise outline): rock goes to the right.
        dx, dy = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dy)
        if L < 1e-6:
            return
        nx, ny = dy / L, -dx / L  # right-hand normal
        ex, ey = dx / L * 0.02, dy / L * 0.02  # a hair of overlap along the run
        self.solid([(a[0] - ex, a[1] - ey), (a[0] - ex + nx * thick, a[1] - ey + ny * thick),
                    (b[0] + ex + nx * thick, b[1] + ey + ny * thick), (b[0] + ex, b[1] + ey)], kind, skin=skin)

    def opening(self, x0, y0, x1, y1):
        """Say where the shell is open on purpose (a door to the next area, a chute)."""
        self.openings.append([_f(min(x0, x1)), _f(min(y0, y1)), _f(max(x0, x1)), _f(max(y0, y1))])

    # ------------------------------------------------------------ moving things
    def _id(self, i):
        assert i not in self._ids, "duplicate id " + i
        self._ids.add(i)
        return i

    def mover(self, mid, at, shapes, motion, hold=None, model=None, ko=False, tag=None, model_flip=False,
              model_scale=None, drawn=None, strike=None):
        """A body that moves by itself. shapes: [(pts relative to `at`, kind), ...].
        motion: see AUTHORING.md (path / spin / swing / cycle / sink / link / tip / crank).
        model_scale: the model drawn at this size (what is drawn must be what is touched).
        drawn: indices of shapes drawn as plain pieces in their kind's colour beside the
        model, where the model lacks them (a gondola's rails until its model has them)."""
        m = {"id": self._id(mid), "at": _pt(at), "motion": motion,
             "shapes": [{"pts": _pts(ccw(p)), "kind": k} for p, k in shapes]}
        for _, k in shapes:
            assert k in KINDS, k
        if hold is not None:
            m["hold"] = hold
        if model:
            m["model"] = model
        if model_flip:
            m["model_flip"] = True  # the model is mirrored left to right (a piston out of the east wall)
        if model_scale is not None:
            m["model_scale"] = _f(model_scale)
        if drawn:
            m["drawn"] = list(drawn)
        if ko:
            m["ko"] = True  # it knocks out a climber it hits hard
        if strike:
            m["strike"] = strike  # sparks where it strikes, at the end of each stroke home ({"at": [x, y], "scale": s}; 12-02)
        if tag:
            m["tag"] = tag
        self.movers.append(m)
        return m

    def winch_lift(self, mid, at, shapes, rise, winch_at, r=0.35, per_turn=0.6, fall=0.3, **kw):
        """A LIFT WITH ITS WINCH ON BOARD (note 25): a mover that climbs `rise` (dx, dy) while
        its winch is wound and sinks at `fall` m/s whenever it isn't. The winch is a handle
        on a crank of radius `r` about `winch_at` (relative to `at`, riding with the lift),
        taken as the chair is: by the limb whose button is held, near the handle, for as
        long as it is held. Each turn of it is `per_turn` metres."""
        m = self.mover(mid, at, shapes, {"type": "winch", "to": _pt(rise)}, **kw)
        m["winch"] = {"at": _pt(winch_at), "r": _f(r), "per_turn": _f(per_turn), "fall": _f(fall)}
        return m

    def wheel(self, mid, at, r, rpm, spokes=6, kind="wood", rim=0.0, spoke_t=0.28, hub=0.5, phase=0.0, solid=False, **kw):
        """A turning wheel of spokes (and a rim of `rim` thickness if > 0, as 12 chords).
        solid=True (note 277, Parker 12-07: "they should be solid circles ... we don't want pockets that you can clip
        into"): one solid disc to the rim's outside, nothing to be pushed in between the spokes."""
        if solid:
            return self.mover(mid, at, [(ngon(0, 0, r + rim / 2.0, 24), kind)], {"type": "spin", "rpm": _f(rpm), "phase": _f(phase)}, **kw)
        shapes = [(ngon(0, 0, hub, 8), kind)]
        for i in range(spokes):
            a = i * 360.0 / spokes
            shapes.append((box_pts(math.cos(math.radians(a)) * r / 2, math.sin(math.radians(a)) * r / 2, r, spoke_t, a), kind))
        if rim > 0:
            for i in range(12):
                a0, a1 = math.radians(i * 30), math.radians(i * 30 + 30)
                p0 = (math.cos(a0) * r, math.sin(a0) * r)
                p1 = (math.cos(a1) * r, math.sin(a1) * r)
                shapes.append((box_pts((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, math.dist(p0, p1) + 0.05, rim,
                                       math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0]))), kind))
        return self.mover(mid, at, shapes, {"type": "spin", "rpm": _f(rpm), "phase": _f(phase)}, **kw)

    def roller(self, mid, start, end, r=2.0, teeth=14, tooth=(0.42, 0.55), speed=0.9, reset=12.0, kind="stone",
               disc_kind="wet", tooth_model=None, home=None, **kw):
        """A ROLLING GEAR (Parker 11-28, a5: "a gear that rotates once you get on it, starting on the right, it moves
        to the left, transporting you. The teeth of the gears though only pop up on the upper 180 degrees, and sink
        into the gear on the bottom 180 degrees, and the middle is not grabbable"). A disc of `disc_kind` (slick: it
        can't be held) of radius r, rolling from `start` to `end` (its middle's path) at `speed` m/s once a hand
        takes one of its teeth, and home again `reset` s after it has arrived and been let go. It turns as it rolls
        (on its teeth's tips: `roll`), so going west it turns counter-clockwise and its top runs west twice as fast
        as its middle: a rider climbs back east over the top against the turn to stay on. Its `teeth` (w across,
        h out of the rim, of `kind`) stand out only over its upper half; each sinks into the disc as it passes
        below the middle, letting go of whatever held it, and comes out again as it rises (the engine's
        "teeth"). model: the disc's model (origin its middle); tooth_model: one tooth's (origin the tooth's middle,
        +y out from the hub, w across x, h + 0.1 up y), set on every tooth; or a list of them, dealt round the gear in
        turn (12-16). A tooth's own "model" in m["teeth"] comes first.
        home: m/s: after its `reset` it ROLLS back to its start at this pace instead of jumping there (note 213:
        ridable on the way; taken hold of, it sets off again from where it is). See `rolls_home` for any once-mover."""
        m = self.mover(mid, start, [(ngon(0, 0, r, 28), disc_kind)],
                       {"type": "path", "pts": [_pt(start), _pt(end)], "speed": _f(speed), "mode": "once", "trigger": "grab",
                        "reset": _f(reset), "roll": _f(r + tooth[1])}, **kw)
        if home:
            m["motion"]["home"] = _f(home)
        m["teeth"] = []
        step = 360.0 / teeth
        for i in range(teeth):
            a = (i + 0.5) * step  # (none sits on the line where they come and go)
            rc = r + tooth[1] / 2.0 - 0.05
            pts = box_pts(math.cos(math.radians(a)) * rc, math.sin(math.radians(a)) * rc, tooth[0], tooth[1] + 0.1, a - 90.0)
            m["teeth"].append({"pts": _pts(ccw(pts)), "kind": kind, "a": _f(a), "h": _f(tooth[1])})
        if tooth_model:
            m["tooth_model"] = list(tooth_model) if isinstance(tooth_model, (list, tuple)) else tooth_model
        assert kind in KINDS and disc_kind in KINDS
        return m

    def pendulum(self, mid, pivot, length, amp, period, phase=0.0, bob=(1.2, 0.5), kind="iron", rod=0.14, rod_kind=None,
                 rod_solid=True, rod_len=None, **kw):
        """A swinging arm hung from `pivot`: a rod `length` long with a bob (w, h) at its end.
        amp in degrees each side of straight down, period in seconds, phase 0..1.
        rod_solid=False: the rod is not in the play space (only the bob can be touched).
        THE BOB'S OWN SHAPE (note 211): bob may be a list of points instead of (w, h): its outline relative to the
        rod's end (0, -length), as the model hangs straight down (y up), so a swinging thing's solid can fit its
        model (a censer's dome, waist and bowl); or a list of such outlines (several convex pieces).
        rod_len: the rod's solid stops this far down from the pivot (where the bob's outline starts above the
        rod's end), instead of running the whole length."""
        rl = length if rod_len is None else rod_len
        shapes = [(box_pts(0, -rl / 2, rod, rl), rod_kind or kind)] if rod_solid else []
        if isinstance(bob, (list, tuple)) and len(bob) >= 3 and isinstance(bob[0], (list, tuple)):
            pieces = bob if isinstance(bob[0][0], (list, tuple)) else [bob]
            for piece in pieces:
                shapes.append(([(x, y - length) for x, y in piece], kind))
        else:
            shapes.append((box_pts(0, -length, bob[0], bob[1]), kind))
        return self.mover(mid, pivot, shapes, {"type": "swing", "amp": _f(amp), "period": _f(period), "phase": _f(phase)}, **kw)

    def rope(self, rid, at, length, kind="rope", seg=0.5, bob=None, to=None, planks=0, anchor=None, slack=1.03, look=None):
        """A physics rope hung from `at`. kind: rope | chain | vine | cable | banner.
        bob: {"w":, "h":, "mass":, "kind":, "model":, "model_scale":} a weight on its end (a
        chandelier, a bell); a model's origin is its hanging point.
        to: its other end, if both ends are tied (a bridge; planks > 0 lays boards on it).
        anchor: a mover's id, if its top rides a mover (a chair, a kite, a balloon).
        look: how it is drawn, if not as its kind is ("hemp": a round laid rope with its twist, whipped and frayed at the foot;
        "vine": two warm straw strands twisted in a slow helix, their width wobbling, small dark leaves at uneven
        spacing (single or paired) and one or two curled tendrils, note 198)."""
        r = {"id": self._id(rid), "at": _pt(at), "len": _f(length), "kind": kind, "seg": _f(seg), "slack": _f(slack)}
        if look:
            r["look"] = look
        if bob:
            r["bob"] = bob
        if to is not None:
            r["to"] = _pt(to)
            r["planks"] = int(planks)
        if anchor:
            r["anchor"] = anchor
        self.ropes.append(r)
        return r

    def body(self, bid, at, shapes, mass=20.0, hinge=None, limits=None, damp=0.4, model=None, tag=None):
        """A free rigid body (it obeys physics). hinge: a world point it turns about
        (a crank, a seesaw, a dangling gondola), or None to be loose."""
        b = {"id": self._id(bid), "at": _pt(at), "mass": _f(mass), "damp": _f(damp),
             "shapes": [{"pts": _pts(ccw(p)), "kind": k} for p, k in shapes]}
        if hinge is not None:
            b["hinge"] = _pt(hinge)
        if limits is not None:
            b["limits"] = [_f(limits[0]), _f(limits[1])]
        if model:
            b["model"] = model
        if tag:
            b["tag"] = tag
        self.bodies.append(b)
        return b

    # ------------------------------------------------------------ zones
    def _rect(self, r):
        return [_f(min(r[0], r[2])), _f(min(r[1], r[3])), _f(max(r[0], r[2])), _f(max(r[1], r[3]))]

    def water(self, rect, surface, flow=(0.0, 0.0), look="river", back=None):
        """Water in rect, its surface at y = surface, flowing at `flow` m/s. back: how far back (a z) its surface is
        drawn, when it runs into something behind the play space (the flume into its tunnel's mouth); the game's own
        depth (z -1.44) otherwise."""
        z = {"type": "water", "rect": self._rect(rect), "surface": _f(surface), "flow": _pt(flow), "look": look}
        if back is not None:
            z["back"] = _f(back)
        self.zones.append(z)

    def wind(self, rect, accel, gust=None, look="wind", ropes=None):
        """A push on climbers in rect: accel (ax, ay) m/s2 (gravity is 2.79: ay above that
        lifts). gust: {"on": s, "off": s, "phase": s, "warn": s} or None for steady.
        look="flags" (E4, 12-09): no lines and no push at all: only its poles' streamers and the decos following it
        (follow how="wind") show it. ropes (E12): a share of its push on the banner ropes in its box, rising through
        its warning, so papers lift before the gust (a10: ropes=0.6)."""
        z = {"type": "wind", "rect": self._rect(rect), "accel": _pt(accel), "look": look}
        if gust:
            z["gust"] = gust
        if ropes:
            z["ropes"] = _f(ropes)
        self.zones.append(z)

    def geyser(self, x, y, w, height, speed, period, on=1.0, phase=0.0, warn=1.0, mouth=None):
        """A vent at (x, y), w wide. Every `period` s it blows for `on` s: a climber in the
        column (up to `height`) is carried up at up to `speed` m/s. It gurgles `warn` s before.
        mouth=(x, y, z): where its steam is drawn from (a pipe's mouth behind the play plane);
        the column is unchanged."""
        z = {"type": "geyser", "at": _pt((x, y)), "w": _f(w), "height": _f(height), "speed": _f(speed),
             "period": _f(period), "on": _f(on), "phase": _f(phase), "warn": _f(warn)}
        if mouth is not None:
            z["mouth"] = [_f(v) for v in mouth]
        self.zones.append(z)

    def bounce(self, p0, p1, power, look="cap", min_in=0.6, gain=0.0, ko=False, throw=None, model=None, model_scale=1.0,
               squash=None, touch=None):
        """A springy surface from p0 to p1 (a mushroom cap's top, a ring rope). It throws
        whatever hits it off along its normal (the LEFT of p0 -> p1) at `power` m/s, plus
        `gain` x the speed it was hit with. Not solid by itself: lay it on a solid for a cap.
        throw=(vx, vy): it sends you off at exactly this velocity instead, whatever you
        arrived with (a pad that must put you somewhere: the life ring under La Cortina).
        model: a kit model drawn lying along the line, its zero at the line's middle; it
        squashes and springs when hit, as Del Mar's floats do. look "ring" boings like one."""
        z = {"type": "bounce", "a": _pt(p0), "b": _pt(p1), "power": _f(power), "look": look,
             "min_in": _f(min_in), "gain": _f(gain), "ko": bool(ko)}
        if touch is not None:
            z["touch"] = _f(touch)  # (it fires when a piece's own shape is within `touch` m of the line, not its centre 0.42 m)
        if throw is not None:
            z["throw"] = _pt(throw)
        if model:
            z["model"] = model
            z["model_scale"] = _f(model_scale)
        if squash:
            z["squash_tag"] = squash  # (the tagged solid it lies on squashes and springs when it throws: note 36)
        self.zones.append(z)
        return z

    def drips(self, top, bottom, speed=1.0, gap=7.0, phase=0.0):
        """FAT DRIPS OF WATER that run slowly down the line from `top` to `bottom`, one every
        `gap` metres, at `speed` m/s (Parker 11-12: "a slow moving water drip you can watch
        fall down and get them wet"). They are the picture; the wetting is the holds' own
        `wet` behaviour. `drip_phase(...)` gives a hold on the line the phase that makes it
        go wet as a drip reaches it."""
        self.zones.append({"type": "drips", "a": _pt(top), "b": _pt(bottom), "speed": _f(speed), "gap": _f(gap), "phase": _f(phase)})

    @staticmethod
    def drip_phase(top, at, speed=1.0, gap=7.0, phase=0.0):
        """The `phase` of a `wet` hold at `at` on a drip line from `top`, so that it turns wet
        the moment a drip of `drips(top, ..., speed, gap, phase)` reaches it. Give the hold
        on + off = gap / speed."""
        return round((phase - math.dist(top, at) / speed) % (gap / speed), 3)

    def puff(self, x, y, r, power, respawn=4.0, turn=False):
        """A puffball: touch it and it bursts, throwing you straight away from its centre. turn=True (E15): it turns its
        front slowly toward the climber (every ball whose model has its `puffball_pore` does, without it)."""
        z = {"type": "puff", "at": _pt((x, y)), "r": _f(r), "power": _f(power), "respawn": _f(respawn)}
        if turn:
            z["turn"] = True
        self.zones.append(z)

    def strike(self, tag, period, warn=1.5, on=0.4, phase=0.0, at=None, bolt_z=None):
        """Lightning on every solid / mover tagged `tag`: every `period` s, after `warn` s of
        hum, anyone holding it is knocked out. at: where the bolt is drawn from. bolt_z: how far
        back its top starts (it comes forward to the tip over its last 3 m)."""
        z = {"type": "strike", "tag": tag, "period": _f(period), "warn": _f(warn), "on": _f(on), "phase": _f(phase)}
        if at is not None:
            z["at"] = _pt(at)
        if bolt_z is not None:
            z["bolt_z"] = _f(bolt_z)
        self.zones.append(z)

    def dark(self, rect, level=0.85, flash=None):
        """A dark or fogged box (0 clear .. 1 black). flash: {"period": s, "on": s} lights it."""
        z = {"type": "dark", "rect": self._rect(rect), "level": _f(level)}
        if flash:
            z["flash"] = flash
        self.zones.append(z)

    def spawner(self, kind, at, period=None, vel=(0.0, 0.0), phase=0.0, r=0.45, life=8.0, warn=1.2, mass=30.0, hit=None,
                times=None, loop=None):
        """Things that fall or roll on a timer. kind: rock | icicle | boulder | slab | book | scroll | trophy
        (a rock in all but its look: the kit's cumbre_trophy_cup / _medal / _belt in turn, drawn 2 r wide).
        A hit at speed knocks a climber out. hit: how near its middle must come to your
        head, chest or hips to knock you out (the game's own is r + 0.32).
        Either a steady `period`, or a WRITTEN RHYTHM: `times`, the seconds of a `loop`-second
        loop at which it drops (several sources sharing one loop make one written pattern:
        see `rhythm`)."""
        if times is not None:
            assert loop and all(0.0 <= t < loop for t in times) and list(times) == sorted(times), "times must be sorted, inside the loop"
            period = loop / len(times)
        assert period, "a spawner needs a period or its times"
        s = {"kind": kind, "at": _pt(at), "period": _f(period), "vel": _pt(vel), "phase": _f(phase),
             "r": _f(r), "life": _f(life), "warn": _f(warn), "mass": _f(mass)}
        if hit is not None:
            s["hit"] = _f(hit)
        if times is not None:
            s["times"] = [_f(t) for t in times]
            s["loop"] = _f(loop)
        self.spawners.append(s)

    @staticmethod
    def rhythm(gaps, order):
        """A written rock rhythm, for `spawner(times=..., loop=...)`. gaps: the seconds from
        each drop to the next, round the loop. order: which source makes each drop, a
        letter each ("ABAAB..."), the first at second 0. Returns ({letter: [its times]},
        the loop's length)."""
        assert len(gaps) == len(order)
        out, t = {}, 0.0
        for gap, who in zip(gaps, order):
            out.setdefault(who, []).append(round(t, 3))
            t += gap
        return out, round(t, 3)

    def lever(self, lid, at, starts, length=1.7, rest=12.0, pull=-12.0, grip=0.4, z=-0.45,
              base="stn_lever_base", arm="stn_lever_arm"):
        """A LEVER A HAND TAKES AND DRAWS OVER (Parker 11-13: "make it so you have to pull the
        lever to start the cart, regardless of if you are in the cart. If you pull the lever
        it goes. It controls like the chair whaere you are hlding the activated limb").
        `at` is its pivot (its foot). The arm is `length` long and stands `rest` degrees off
        upright (counter-clockwise, so + leans west); drawn to `pull` degrees it drops into
        its second notch and starts the mover `starts` (which must have motion trigger
        "lever"). The hand takes its top `grip` metres. It is `z` behind the climb and is
        never solid. `base` is the fixed part's model (its origin the pivot), `arm` the
        arm's (modelled straight up from the pivot; the game turns it)."""
        self.levers.append({"id": lid, "at": _pt(at), "starts": starts, "len": _f(length), "rest": _f(rest),
                            "pull": _f(pull), "grip": _f(grip), "z": _f(z), "base": base, "arm": arm})

    def line_pit(self, x0, x1, top, depth=0.6, t=0.08):
        """THE INSIDES OF A PIT CAN'T BE HELD (note 52; Parker 11-12: "make the insides of
        little pitfalls like this not grabbable so pits are actually an issue"; 11-13: all
        of them). A slot from x0 to x1 whose floors' tops are at `top`: each inside face is
        lined slick (a thin `wet` liner, t thick) from `depth` under the lip to 7 cm under it,
        so a hand that catches the floor's top at the lip still holds."""
        self.solid([(x0, top - depth), (x0 + t, top - depth), (x0 + t, top - 0.07), (x0, top - 0.07)], "wet")
        self.solid([(x1 - t, top - depth), (x1, top - depth), (x1, top - 0.07), (x1 - t, top - 0.07)], "wet")

    # ------------------------------------------------------------ the change pass's things (11-29, playtest three)
    @staticmethod
    def cycle(to, t_out=0.5, hold_out=1.0, t_in=0.5, hold_in=1.0, phase=0.0, jitter=None, seed=None, floor=None,
              warn=None, **extra):
        """A cycle mover's motion: out to `to` over t_out, held hold_out, back over t_in, held hold_in.
        RANDOM TIMING (note 164): jitter={"hold_out": (lo, hi), "hold_in": (lo, hi)}: each hold drawn fresh every
        cycle from its range (a range left out keeps the plain hold), never under `floor` (default 0.4 s), each
        mover on its own seeded stream (`seed`, else its id): the same run every time.
        THE SLAM'S WARNING: warn=s (or {"t": s, "shake": m, "sound": name, "db": db, "pitch": p}): its drawn piece
        shudders for the last s before it sets off back (t_in) and it hisses once (steam_hiss by default).
        extra: anything else the cycle takes (zto, ...)."""
        mo = {"type": "cycle", "to": _pt(to), "t_out": _f(t_out), "hold_out": _f(hold_out), "t_in": _f(t_in),
              "hold_in": _f(hold_in), "phase": _f(phase)}
        if jitter:
            j = {}
            for k in ("hold_out", "hold_in"):
                if k in jitter:
                    lo, hi = jitter[k]
                    assert 0 < lo <= hi, ("jitter", k, lo, hi)
                    j[k] = [_f(lo), _f(hi)]
            if seed is not None:
                j["seed"] = int(seed)
            if floor is not None:
                j["floor"] = _f(floor)
            mo["jitter"] = j
        if warn:
            mo["warn"] = {"t": _f(warn)} if isinstance(warn, (int, float)) else dict(warn)
        mo.update(extra)
        return mo

    @staticmethod
    def drain(x, y, z=0.0, turns=1.5, time=1.1, depth=1.6, direction=1):
        """DOWN THE DRAIN (note 159): set a wrapping mover's motion["drain"] to this, and at its `loose` metres
        (where it would have gone loose) the whirlpool at (x, z) on the surface y takes it: it circles the eye
        `turns` times, the circle tightening, tips end-on, spins faster and sinks `depth` m in `time` s, gone
        (direction 1: counter-clockwise seen from above). No board is needed: take it away."""
        return {"x": _f(x), "y": _f(y), "z": _f(z), "turns": _f(turns), "time": _f(time), "depth": _f(depth),
                "dir": 1 if direction >= 0 else -1}

    def rolls_home(self, mid, speed=1.5):
        """IT ROLLS HOME (note 213): the once-mover `mid` (already placed) runs back along its road at `speed` m/s
        after its reset, instead of jumping home: ridable on the way, and taken hold of (its own trigger) it sets
        off again from where it is."""
        for m in self.movers:
            if m["id"] == mid:
                assert m["motion"].get("mode") == "once", (mid, "is not a once-mover")
                m["motion"]["home"] = _f(speed)
                return m
        raise AssertionError("rolls_home: no mover " + mid)

    def critter(self, cid, x, y, model=None, v=(4.0, 1.5), ko=False, cool=1.5, face=1, z=0.0, scale=1.0, flip=None,
                near=None, zone=None, pop=None, shapes=None, kind="slime", pad=None, lunge=None, sound=None, pitch=None,
                swell=None, pivots=None, body_node=None):
        """A PLACED THING THAT ANSWERS A TOUCH (notes 176, 193): at (x, y) (its model's origin: its foot, or its
        hole's mouth), it throws the whole climber at v (m/s; every grip let go), knocked out if ko, then rests
        `cool` s. face: the way it punches (+1 east, -1 west; its model mirrored for -1 unless flip says).
        A frog in a hole: pop={"axis": "x"|"z", "out": m, "t": s}: hidden in its hole, it pops out along x (out of
        a riser) or forward along z (from `out` m behind to the play plane) when any piece of the climber is within
        `near` m (1.5) of it and inside `zone` (x0, y0, x1, y1: "on that step"), punches, and goes back in. Never
        solid, never a hold.
        A big standing thing: shapes=[pts relative to (x, y), ...] make it solid and slick (never a hold); any
        piece of the climber within `pad` m (0.12) of its box sets it off. Use `frog_hole` / `big_bug`."""
        self._id("critter:" + cid)
        c = {"id": cid, "at": _pt((x, y)), "z": _f(z), "v": _pt(v), "ko": bool(ko), "cool": _f(cool),
             "face": 1 if face >= 0 else -1, "scale": _f(scale)}
        if model:
            c["model"] = model
        if flip is not None:
            c["flip"] = bool(flip)
        if near is not None:
            c["near"] = _f(near)
        if zone is not None:
            c["zone"] = self._rect(zone)
        if pop is not None:
            c["pop"] = {"axis": pop.get("axis", "x"), "out": _f(pop.get("out", 0.5)), "t": _f(pop.get("t", 0.12))}
            assert c["pop"]["axis"] in ("x", "z")
            if pop.get("rest") is not None:
                c["pop"]["rest"] = [_f(v) for v in pop["rest"]]
        if shapes:
            assert kind in KINDS and not KINDS[kind]["grip"], "a critter's body is never a hold: a slick kind"
            c["shapes"] = [{"pts": _pts(ccw(p)), "kind": kind} for p in shapes]
        if pad is not None:
            c["pad"] = _f(pad)
        if lunge is not None:
            c["lunge"] = _f(lunge)
        if sound:
            c["sound"] = sound
        if pitch is not None:
            c["pitch"] = _f(pitch)
        if swell is not None:
            c["swell"] = _f(swell)  # (it grows by this share while it strikes: 0.12 is 12%)
        if pivots:
            c["pivots"] = [[p[0], p[1], [_f(v) for v in p[2]], p[3]] for p in pivots]  # [name, node, its pivot, parent]
        if body_node:
            c["body_node"] = body_node
        self.critters.append(c)
        return c

    def frog_hole(self, fid, x, y, emerge="x", out=None, z=None, model="aguas_presa_frog", near=1.5, zone=None,
                  v=(5.5, 1.6), cool=1.8, face=1, scale=1.0, rest=None, lunge=0.3, swell=0.12, **kw):
        """A FROG IN A HOLE (note 176, La Presa): (x, y) is where it stands when out (its foot). emerge "x": it
        slides out of a riser along +x (face 1) by `out` m (0.55); "z": it hides `out` m (0.6) behind and comes
        forward to the play plane (a hole in a thin wall), then punches. z: where it stands when out (the play
        plane, 0, by default). Either way it punches the climber east (face 1) and a little up, knocked out (the
        game's knock-out), and rests `cool` s. zone: (x0, y0, x1, y1): only a climber in it sets the frog off
        ("on that step").
        THE MAKER'S FROG (aguas_presa_frog, 11-29: objects `frog` and `frog_fist`, its origin the hole's centre, +x
        the punch): give (x, y) as the hole's centre and `rest`, its offset while it hides: (-1.5, 0, 0) in a
        riser's bore (it slides out east), (0, -0.72, -0.5) behind the shaft's thin wall (an eye and a lid showing;
        it rises and comes forward). It slides to the hole's centre, its fist strikes `lunge` (0.30) m along +x and
        back, it swells by `swell` (12%) as it strikes, then slides back."""
        if out is None:
            out = 0.6 if emerge == "z" else 0.55
        pop = {"axis": emerge, "out": out, "t": 0.15 if rest else 0.12}
        if rest is not None:
            pop["rest"] = rest
        return self.critter(fid, x, y, model=model, v=(abs(v[0]) * (1 if face >= 0 else -1), v[1]), ko=True, cool=cool,
                            face=face, z=0.0 if z is None else z, scale=scale, near=near, zone=zone,
                            pop=pop, sound="kick_thwack", pitch=1.3, lunge=lunge, swell=swell, **kw)

    BIG_BUG_OUTLINE = [(-1.22, 0.0), (-1.39, 0.55), (-1.47, 1.51), (0.64, 1.44), (1.0, 1.23), (1.09, 1.07), (1.15, 0.0)]  # (r5: the new horn)
    BIG_BUG_PIVOTS = [["head", "jardin_big_bug_head", [-0.66, 0.78, 0.0], ""],
                      ["ant_n", "jardin_big_bug_antenna_n", [-1.18, 0.66, 0.22], "head"],
                      ["ant_f", "jardin_big_bug_antenna_f", [-1.18, 0.66, -0.22], "head"],
                      ["paw", "jardin_big_bug_paw", [-0.44, 0.52, 0.24], ""]]

    def big_bug(self, bid, x, y, model="jardin_big_bug", outline=None, face=-1, v=(7.0, 2.0), cool=1.0, z=0.0, pad=0.12,
                pivots=None, **kw):
        """A BIG BUG THAT HEAD-BUTTS (note 193, the garden's east end): the maker's `jardin_big_bug` (facing -x, its
        origin on the floor under the middle of his shell) at (x, y), facing west. Solid and slick, his back no hold:
        his touch outline is the maker's (BIG_BUG_OUTLINE, his own metres). Touch him (any piece within `pad` of his
        box, from the front, the top or behind) and he rears back and butts you west at |v| and a little up, not
        knocked out; one butt, then `cool` s. His head, antennae and paw turn on their pivots (BIG_BUG_PIVOTS):
        the butt (head -25 then +15 degrees, a 6 cm slide) and his idle (breath, nods, twitches, a paw's scrape)."""
        return self.critter(bid, x, y, model=model, v=(abs(v[0]) * (1 if face >= 0 else -1), v[1]), ko=False, cool=cool,
                            face=face, z=z, shapes=[outline or self.BIG_BUG_OUTLINE], pad=pad, lunge=0.06, flip=False,
                            pivots=pivots if pivots is not None else self.BIG_BUG_PIVOTS, body_node="jardin_big_bug_body",
                            sound="kick_thwack", pitch=0.7, **kw)

    def breathe(self, model, near, nodes="jardin_pod_bladder_%d", lips="jardin_pod_lip_%d", count=5,
                phases=(0.5, 1.5, 0.0, 1.0, 2.0), period=2.5, fill_t=1.6, blow_t=1.78, lip_back=2.1, puff_at=1.62,
                fill=(1.16, 1.10), blow=(0.88, 0.90), flare=(1.12, 1.10), lo=(0.88, 0.90), hi=(1.18, 1.12), wobble=0.04,
                puff="spores", puff_size=0.8, sound="spore_puff", db=-6.0, pick=1.5):
        """THINGS THAT FILL AND BLOW (note 191, the garden's pod bed): the deco of `model` nearest `near` (within
        `pick` m) breathes: each of its `nodes` (a name with %d, 1..count; each swells along its own +y from its
        root) eases in to `fill` (x/z, y) over fill_t s, snaps to `blow` by blow_t, and sags back to 1 with a little
        wobble by the period's end, kept in lo .. hi; each of its `lips` (%d, at its vent) is put under its part at
        load and flares to `flare` as it blows, back by lip_back s; at puff_at s it puffs (the zones' `puff` burst
        from the vent, up, and `sound`). phases: each part's offset into the period, s (part 1 first)."""
        best, bd = None, pick
        for d in self.decos:
            if d["model"] == model:
                dd = math.dist((d["at"][0], d["at"][1]), near)
                if dd < bd:
                    best, bd = d, dd
        assert best is not None, ("breathe: no deco", model, near)
        best["follow"] = {"mover": "", "how": "breathe", "nodes": nodes, "lips": lips, "count": int(count),
                          "phases": [_f(v) for v in phases], "period": _f(period), "fill_t": _f(fill_t), "blow_t": _f(blow_t),
                          "lip_back": _f(lip_back), "puff_at": _f(puff_at), "fill": _pt(fill), "blow": _pt(blow),
                          "flare": _pt(flare), "lo": _pt(lo), "hi": _pt(hi), "wobble": _f(wobble), "puff": puff,
                          "puff_size": _f(puff_size), "sound": sound, "db": _f(db)}
        return best

    def spike_disc(self, did, hub, rot, c, model="gruta_collar_disc", kind="crystal", a0=54.9, rate=7.0866, shift_per=8.0,
                   spikes=(0, 270, 180, 90, 347, 257, 167, 77), r=6.17, rho=0.22, full=28.6, solid=33.3):
        """A TURNING SPIKE DISC (note 187, La Columna; the maker's gruta_collar_disc): its hub at `hub` (x, y, z: z
        behind the play plane), turned `rot` degrees about the depth axis, it turns about its own +y on the climb's
        clock: basis RotZ(rot) * RotY(a), a = -(a0 + rate * (t - shift_per * c)) degrees (c: the collar's number, 0
        up). Its spikes (model angles from +x toward +z) are holds of `kind` only where they cross the play plane:
        at hub_xy + u * depth / tan(th) (th = spike + a0 + rate * (t - shift_per * c)), the spike's hexagon cut by
        the plane (rho `rho`, narrowing past `full` degrees off square to nothing at the rim `r`), solid to `solid`
        degrees off square and let go of past it. One call draws the turning model and drives its holds from the
        same clock: they cannot drift apart. (It replaces the pua* path movers.)"""
        assert kind in KINDS and KINDS[kind]["grip"], kind
        assert hub[2] < 0, "a disc's hub is behind the play plane"
        self._id("disc:" + did)
        d = {"id": did, "at": [_f(hub[0]), _f(hub[1]), _f(hub[2])], "rot": _f(rot), "model": model,
             "kind": kind, "a0": _f(a0), "rate": round(float(rate), 6), "shift": _f(shift_per * c), "spikes": [_f(s) for s in spikes],
             "r": _f(r), "rho": _f(rho), "full": _f(full), "solid": _f(solid),
             "reach": _f(math.degrees(math.acos(min(1.0, abs(hub[2]) / r))))}
        self.discs.append(d)
        return d

    def look_at_climber(self, model, near, slide=0.2, within=60.0, turn=0.45, rate=1.4, deep=1.0, light_r=1.2, pick=1.5,
                        slide_x=None, slide_y=None, span=8.0, scale=1.0):
        """EYES THAT FOLLOW YOU (note 209): the deco of `model` nearest `near` (within `pick` m) watches the
        climber: within `within` m it slides up to `slide` m from its rest toward him (it stays in its socket) and
        turns its face (+z, to the camera) toward his middle, at most `turn` rad either way, easing at `rate` a
        second (heavy, a stone stare); out of reach it settles back. The area's light within `light_r` m of it
        moves with it. deep: how far in front of it (beyond its own z) his middle is taken to be.
        THE WHOLE SOCKET (note 209 r2): it slides across and up each on its own, up to `slide_x` / `slide_y` (else
        `slide`), reached when he is `span` m off that way, inside that ellipse: set them to the socket's half width
        and half height less the stone's own half. scale: the stone drawn this much bigger (its deco's own size)."""
        return self.follow(model, near, "", "look", within=pick, slide=slide, slide_x=slide if slide_x is None else slide_x,
                           slide_y=slide if slide_y is None else slide_y, span=span, scale=scale, reach=within, turn=turn,
                           rate=rate, deep=deep, light_r=light_r)

    def board(self, p0, p1, p2=None, throw=(-1.4, 5.2, -3.3), depth=-2.3, gone=None, t=0.13, model="plank", kind="wood",
              made=2.0, burst=None):
        """A LITTLE MESSED UP BOARD at the foot of a rock fall (Parker 11-12: "the rocks
        shouldnt despawn, they should bounce into the background off a little messed up
        board"). It lies from p0 (its end on the ground, toward the fall) up to p1 (its
        propped end); p2, if given, is the tip of its snapped-off end past the prop.
        A falling thing from any spawner of this area that touches it is thrown at `throw`
        (vx, vy, vz m/s; vz negative is away from you, into the background). From that
        moment it touches nothing and can knock nobody out. It settles `depth` behind the
        climb and is removed once it has dropped under y = `gone`, which must be somewhere
        hidden (behind the floor the board stands on). The board is solid grip wood, drawn
        with `model` (a kit board `made` m long, 2 for the kit's plank, its zero the middle of its
        underside: it is stretched to the board). burst: the zones' burst kinds played where a
        thrown thing is gone (a slab bursting in the hollow it is thrown into)."""
        b = {"a": _pt(p0), "b": _pt(p1), "throw": [_f(v) for v in throw], "depth": _f(depth),
             "gone": _f(gone if gone is not None else min(p0[1], p1[1]) - 1.0), "t": _f(t), "model": model}
        if kind != "wood":
            b["kind"] = kind  # (kind "ice": a lip of ice, slick, drawn in the area's ice)
        if made != 2.0:
            b["made"] = _f(made)
        if burst:
            b["burst"] = list(burst)
        if p2 is not None:
            b["c"] = _pt(p2)
        self.boards.append(b)
        return b

    def open_air(self, pts):
        """Out in the open: inside this outline the light and the sky are the day's, whatever area is near (12-16: the chutes
        down the mountain's outside pass the caves' heights, and their black sky stood over the valley)."""
        self.zones.append({"type": "open", "poly": [[_f(x), _f(y)] for x, y in pts]})

    def ride(self, rect):
        """A RIDE, NOT A FALL (note 102: the drop into the frogs' spring and its slide are the
        summit's reward): a drop that passes through `rect` is not counted as a fall (no card,
        no fall counted, no fall cry, no landing sting), however far it ends up."""
        self.zones.append({"type": "ride", "rect": self._rect(rect)})

    def finish(self, rect):
        self.zones.append({"type": "finish", "rect": self._rect(rect)})

    # ------------------------------------------------------------ looks
    def card(self, pts, z=-4.0, tone="back", edge=True):
        """A painted cardboard layer, behind (z < 0) or in front of (z > 0) the climb.
        tone: a palette slot (back, back2, back3, rock, slick, accent ...) or "#RRGGBB"."""
        self.cards.append({"pts": _pts(pts), "z": _f(z), "tone": tone, "edge": bool(edge)})

    def follow(self, model, near, mover, how, r=0.5, within=1.5, **params):
        """A DECO THAT MOVES WITH A MOVER (the dress files' 'things that would move'): the deco
        of `model` nearest `near` (within `within` m) follows mover `mover`: how="spin" turns
        it with the mover's angle, "ride" carries it by the mover's offset, "roll" turns it as
        a wheel of radius `r` would roll along the mover's travel (a pulley on a lift's line). "spin", "roll" and "turn" take
        node="<object>": only that object of the model turns, the rest stands still (a bracket, a cable over the wheel).
        ON THE CLOCK, no mover (E5, 12-09: pass mover=None): how="sway" (amp degrees), "tremble" (amp m, warn s:
        give it a spawner's period and phase), "pulse" (amp a share, tint "#hex"), "slide" (to=(dx, dy)), "belt"
        (path=[(x, y), ...] a closed loop, speed m/s, at 0..1), each with period and phase s. E.g.
        A.follow("riscos_rope_tail", (x, y), None, "sway", amp=7, period=3.4, phase=0.6).
        IN THE WIND (E4): how="wind", mode="lean" | "swing" | "sock" | "pennants" (a pennant_line's flags), amp degrees, zone=(x, y) a point in the wind (else
        its own place), pivot=(dx, dy) in the deco's own metres to turn and scale about (a sock's eye on its post). ON A BODY (E9): how="lag", body=id, lag=s (a door a beat behind its car). A RIG (E10):
        how="rig", parts=[{"node": "frog_head", "do": "turn", "mover": "car1"}, {"node": "frog_lids", "do": "blink",
        "per": 4}, {"node": "burro_ear", "do": "twitch"}, {"node": "burro_hoof_f", "do": "stamp", "r": 3}].
        ANY FOLLOWER (E8): show=(x0, y0, x1, y1): drawn only while its place is inside (a shadow over the slab)."""
        best, bd = None, within
        for d in self.decos:
            if d["model"] == model:
                dd = math.dist((d["at"][0], d["at"][1]), near)
                if dd < bd:
                    best, bd = d, dd
        assert best is not None, ("follow: no deco", model, near)
        best["follow"] = {"mover": mover or "", "how": how, "r": _f(r)}
        def val(v):
            if isinstance(v, (str, dict)):
                return v
            if isinstance(v, (list, tuple)):
                return [val(x) if isinstance(x, (list, tuple, dict, str)) else _f(x) for x in v]  # (points: a belt's path; a rig's parts)
            return _f(v)
        best["follow"].update({k: val(v) for k, v in params.items()})  # (scale, rise, span, len, period, count, lift; a list: nozzle, fan)
        return best

    def deco(self, model, x, y, z=-0.8, rot=0.0, scale=1.0, size=None, tone=None, flip=False, skin=False, tint=None):
        """A prop. `model` is a kit model's name (docs/peak/PARTS.md); until it lands the
        game draws a stand-in. size (w, h, d) and tone help the stand-in."""
        d = {"model": model, "at": [_f(x), _f(y), _f(z)], "rot": _f(rot), "scale": _f(scale)}
        if size:
            d["size"] = [_f(v) for v in size]
        if tone:
            d["tone"] = tone
        if flip:
            d["flip"] = True
        if skin:
            d["skin"] = True  # the look of solids that name it: no stand-in while it is missing, never rescaled
        if tint:
            d["tint"] = tint  # a colour the landed model's colours are multiplied by, this placement only (12-02)
        self.decos.append(d)

    def drop_decos(self, models):
        """Take every deco of these models out (the quality run's clean-up: a blank card, a stand-in nothing needs).
        Returns how many went."""
        n = len(self.decos)
        self.decos[:] = [d for d in self.decos if d["model"] not in models]
        return n - len(self.decos)

    def light(self, x, y, color="#FFC070", rng=9.0, energy=1.6, z=1.6, flicker=False, pulse=None, negative=False):
        """A lantern's light. pulse (E6, 12-09): {"per": s, "lo": share, "hi": share, "ph": s} breathes its energy from
        lo to hi and back over per s; with "on": s it is at hi for that long every per s and lo between (a flash on a
        strike's clock). negative=True (E6): it takes its colour away instead, a shade over what it reaches: name the
        colour to take away (a warm "#FFB070" leaves a cool blue shade)."""
        l = {"at": [_f(x), _f(y), _f(z)], "color": color, "range": _f(rng), "energy": _f(energy), "flicker": bool(flicker)}
        if pulse:
            l["pulse"] = {k: _f(v) for k, v in pulse.items()}
        if negative:
            l["negative"] = True
        self.lights.append(l)
        return l

    def cam(self, rect, half_h, bias=(0.0, 0.0), close=None):
        """Inside rect the camera shows half_h metres above and below (default 4.2) and
        leans `bias` metres toward what matters. The close camera shows at most 5.5 (game/main.gd
        PEAK_CAM_HALF_MAX; the full frame is the hold-to-zoom one): `close` lets this spot's close
        camera show up to that much instead (a leap whose target is 20 m off: the summit's 11.8)."""
        c = {"rect": self._rect(rect), "half_h": _f(half_h), "bias": _pt(bias)}
        if close:
            c["close"] = _f(close)
        self.cams.append(c)

    def effect(self, kind, rect, **params):
        """A drawn effect in rect: waterfall | mist | drips | spores | snow | steam | embers |
        dust | rain | clouds | leaves | feathers. Extra params pass through (density, speed, tone, z: a thin layer at
        that depth instead of the whole play space's). leaves and feathers (E3, 12-09) are tumblers: small flat cards
        that turn over as they drift; orbit=m/s2 sends them round the rect's upright middle as they go (a4.3's lift
        column: A.effect("leaves", rect, vel=(0, 1.2), orbit=1.5, density=0.6)). A waterfall with path=[(x, y), ...]
        (E11) is a ribbon along that line, width wide, at speed m/s (water running over a sill)."""
        e = {"type": kind, "rect": self._rect(rect)}
        e.update(params)
        self.fx.append(e)

    def emit(self, mid, on, at=(0.0, 0.0), burst=None, scale=1.0, sound=None, db=-6.0, pitch=1.0, dir=(0.0, 1.0),
             tone=None, z=0.5, near=30.0, turn=False, pitch_deg=30.0, rate=10.0, life=2.0, over=20.0, every=0.6):
        """A MOVER'S OWN EVENT (E1, 12-09): mover `mid` puffs `burst` (any burst kind) and/or plays `sound` at `at` (its
        own frame: where it is now, plus at; turn=True: turned with it, a point on a swinging censer or a wheel's rim)
        on: "start" (it sets off from home), "out_end" (it stops away from home), "in_end" (it comes home), "tooth"
        (its turn passes every `pitch_deg` degrees), "take" (a hand takes it), "tip" / "grow" (a tipping mover), or
        "always": a trail, `rate` motes a second living `life` s, left where they were let go. tone: a hex or one of
        the area's tones; z: the depth it is drawn at; near: only while the climber is this near. E.g.
        A.emit("ram1", "out_end", (0.0, 1.2), burst="dust", sound="stone_grind_short", db=-8.0)."""
        m = next((v for v in self.movers if v["id"] == mid), None)
        if m is None:
            # A BODY'S (E9): on="turn" while it turns faster than `over` degrees a second, at most once in `every` s
            m = next((v for v in self.bodies if v["id"] == mid), None)
            assert m is not None and on == "turn", ("emit: no mover or body", mid, on)
        assert on in ("start", "out_end", "in_end", "tooth", "take", "tip", "grow", "always", "turn"), on
        e = {"on": on, "at": _pt(at), "z": _f(z), "near": _f(near)}
        if burst:
            e["burst"] = burst
            e["scale"] = _f(scale)
            e["dir"] = _pt(dir)
        if sound:
            e["sound"] = sound
            e["db"] = _f(db)
            e["pitch"] = _f(pitch)
        if tone:
            e["tone"] = tone
        if turn:
            e["turn"] = True
        if on == "tooth":
            e["pitch_deg"] = _f(pitch_deg)
        if on == "always":
            e["rate"] = _f(rate)
            e["life"] = _f(life)
        if on == "turn":
            e["over"] = _f(over)
            e["every"] = _f(every)
        m.setdefault("emit", []).append(e)
        return e

    def jet(self, at, kind="steam", per=4.0, on=0.6, ph=0.0, dir=(1.0, 0.0), scale=1.0, sound="steam_hiss", db=-6.0,
            trickle=0.0, z=0.5, tone=None, every=None, **kw):
        """A TIMED PUFF AT A POINT (peak_zones "jet", note 262): `kind` (any burst: steam, smoke, sparks, dust, drops,
        frost, chalk, snow, straw, flakes, leaf, feather ...) blown along `dir` for `on` s of every `per` s from `ph`,
        with `sound` once as each puff starts (sound=None: silent; kind="none": a sound and no puff). trickle: a thin
        puff between, at that share. z: the depth it is drawn at (where its nozzle is). tone (E3): its own colour, a
        hex or one of the area's tones (white chalk, red paint). every: seconds between its puffs while on (0.09; a
        leaf or a feather wants 0.5 or more). Extra keys pass through (a `while`)."""
        j = {"type": "jet", "at": _pt(at), "kind": kind, "per": _f(per), "on": _f(on), "ph": _f(ph), "dir": _pt(dir),
             "scale": _f(scale), "sound": sound or "", "db": _f(db), "z": _f(z)}
        if trickle:
            j["trickle"] = _f(trickle)
        if tone:
            j["tone"] = tone
        if every is not None:
            j["every"] = _f(every)
        j.update(kw)
        self.zones.append(j)
        return j

    def sound(self, name, at=None, mode="loop", db=-6.0, pitch=1.0, r=8.0, rect=None, per=8.0, ph=0.0, reach=30.0,
              mover=None, ride=False, off=(0.0, 0.0), swell=None, gate=None):
        """A SOUND ZONE (E7, 12-09): `name` from audio/sfx/peak (frog_croak, tin_boom, steam_loop, gondola_hum_loop,
        flag_flutter_loop ...), at `at`. mode: "loop" always sounding (heard within `reach` m); "near" once as the
        climber comes within `r` m; "enter" once as the climber's middle comes into `rect`; "every" once every `per`
        s from `ph` while the climber is within `reach`. gate: {"mover": id, "home": bool}, it sounds only then (a
        loop falls silent, an "every" skips). A loop may follow a mover: ride=True carries it at `off` from the mover;
        swell=(from, to) brings it up from silence as the path mover's share of its road goes from `from` to `to`.
        E.g. A.sound("frog_croak", (x, y), "every", per=9.0, db=-10.0); A.sound("steam_loop", (x, y), db=-14.0,
        gate={"mover": "spore_button", "home": False})."""
        z = {"type": "sound", "name": name, "mode": mode, "db": _f(db), "pitch": _f(pitch)}
        if at is not None:
            z["at"] = _pt(at)
        if mode == "near":
            z["r"] = _f(r)
        if mode == "enter":
            assert rect is not None, "an enter sound needs its rect"
            z["rect"] = self._rect(rect)
        if mode == "every":
            z["per"] = _f(per)
            z["ph"] = _f(ph)
        if mode in ("loop", "every"):
            z["reach"] = _f(reach)
        if mover:
            z["mover"] = mover
            if ride:
                z["ride"] = True
                z["off"] = _pt(off)
            if swell:
                z["swell"] = [_f(swell[0]), _f(swell[1])]
        if gate:
            z["while"] = gate
        assert mode in ("loop", "near", "enter", "every"), mode
        assert mode == "enter" or at is not None or (mover and ride), "a sound needs its place"
        self.zones.append(z)
        return z

    def statue(self, x, y, pose="reach", rot=0.0, flip=False, tone="bone", z=None):
        """One of the ones who tried: a frozen climber, solid and grippable. (x, y) is its
        pelvis. pose: stand | reach | hang | sit | slump | star | cling | fall | bridge.
        z: set this far back as scenery, never solid (note 222)."""
        st = {"at": _pt((x, y)), "pose": pose, "rot": _f(rot), "flip": bool(flip), "tone": tone}
        if z is not None:
            st["z"] = _f(z)
        self.statues.append(st)

    def challenge(self, cid, name, anchor, d, miss, moves=None):
        """Mark a challenge. anchor: where a climber stands to start it (feet), used by the
        warp keys. moves: the intended route, for the lint (AUTHORING.md)."""
        self.challenges.append({"id": cid, "name": name, "anchor": _pt(anchor), "d": int(d), "miss": miss, "moves": moves or []})

    # ------------------------------------------------------------ checks and save
    def check(self):
        from shapely.geometry import Polygon
        errs = []
        x0, y0, x1, y1 = self.region
        m = 6.0
        def poly_ok(pts, what):
            p = Polygon(pts)
            if not p.is_valid or p.area < 1e-4:
                errs.append("%s: bad polygon %s" % (what, pts[:3]))
        for i, s in enumerate(self.solids):
            poly_ok(s["pts"], "solid %d (%s)" % (i, s["kind"]))
            for p in s["pts"]:
                if not (x0 - m <= p[0] <= x1 + m and y0 - m <= p[1] <= y1 + m) and self.id != "st":
                    self.warnings.append("solid %d (%s) leaves the region at %s" % (i, s["kind"], p))
                    break
        for mv in self.movers:
            for sh in mv["shapes"]:
                poly_ok(sh["pts"], "mover " + mv["id"])
            assert mv["motion"]["type"] in ("path", "spin", "swing", "cycle", "sink", "link", "tip", "crank", "still", "winch", "flap"), mv["id"]
        for b in self.bodies:
            for sh in b["shapes"]:
                poly_ok(sh["pts"], "body " + b["id"])
        want = {c["id"] for c in self.challenges}
        for c in self.challenges:
            ax, ay = c["anchor"]
            if not (x0 - m <= ax <= x1 + m and y0 - m <= ay <= y1 + m):
                errs.append("challenge %s anchor outside the region" % c["id"])
            for mv in c["moves"]:
                if mv[0] == "reach":
                    dist = math.dist(mv[1], mv[2])
                    if dist > REACH:
                        errs.append("challenge %s: a reach of %.2f m (limit %.1f)" % (c["id"], dist, REACH))
                elif mv[0] == "fling":
                    v = fling_speed(abs(mv[2][0] - mv[1][0]), mv[2][1] - mv[1][1])
                    if v > FLING_SPEED[mv[3]]:
                        errs.append("challenge %s: a %s fling needing %.1f m/s (limit %.1f)" % (c["id"], mv[3], v, FLING_SPEED[mv[3]]))
        return errs

    def _sweeps(self):
        """THE SWEEPS ON EVERY BUILD (the quality run's phase 0; tools/peak/sweeps.py): the build's own fixes,
        then this area's counts. The mine's scenery (a1_dress) is landing remade models all night: there the
        decos' hits are listed, not moved (the Director, 11-15)."""
        if self.id in ("st", "lab"):
            return
        try:
            import sweeps
            data = self.to_json()
            grips = {k for k, v in KINDS.items() if v.get("grip")}
            did = sweeps.resolve(self.id, data, grips, keep_decos=(self.id == "a1"))
            for line in did[:8]:
                print("  sweeps:", line)
            if len(did) > 8:
                print("  sweeps: ... and %d more" % (len(did) - 8))
            print("  sweeps: %s" % sweeps.counts({k: v for k, v in sweeps.run_data(self.id, data, grips).items()}))
        except Exception as e:
            print("  sweeps: not run (%s)" % e)

    def to_json(self):
        return {"id": self.id, "name": self.name, "palette": self.palette, "region": list(self.region),
                "entry": list(self.entry), "exit": list(self.exit), "openings": self.openings,
                "solids": self.solids, "movers": self.movers, "ropes": self.ropes, "bodies": self.bodies,
                "zones": self.zones, "spawners": self.spawners, "boards": self.boards, "levers": self.levers,
                "cards": self.cards, "decos": self.decos, "critters": self.critters, "discs": self.discs,
                "lights": self.lights, "cams": self.cams, "fx": self.fx, "statues": self.statues,
                "challenges": self.challenges}

    def save(self, folder=None):
        self._apply_shift()
        self._sweeps()
        errs = self.check()
        folder = folder or os.environ.get("PEAK_DRAFT") or COURSE_DIR  # (PEAK_DRAFT: a draft layout for the viewer; the game's stays as it is, 12-16)
        os.makedirs(folder, exist_ok=True)
        path = os.path.join(folder, self.id + ".json")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(self.to_json(), f, separators=(",", ":"))
        print("%s: %d solids, %d movers, %d ropes, %d bodies, %d zones, %d spawners, %d cards, %d decos, %d challenges -> %s" % (
            self.id, len(self.solids), len(self.movers), len(self.ropes), len(self.bodies), len(self.zones),
            len(self.spawners), len(self.cards), len(self.decos), len(self.challenges), os.path.relpath(path, ROOT)))
        for w in self.warnings[:12]:
            print("  warning:", w)
        for i, c in enumerate(self.cams):
            for f in cam_faults(c):
                print("  cam: zone %d %s (half %.1f, bias %s): %s" % (i, c["rect"], c["half_h"], c["bias"], f))
        for e in errs:
            print("  ERROR:", e)
        return not errs


def save_meta(folder=None, order=None):
    """The tables the game needs: the frame, the kinds, the palettes."""
    folder = folder or COURSE_DIR
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, "_meta.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"frame": {k: {"name": v[0], "region": list(v[1]), "entry": list(v[2]), "exit": list(v[3])} for k, v in FRAME.items()},
                   "order": order or ["st", "a0", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8", "a9", "a10", "a11"],
                   "pozo": list(POZO), "kinds": KINDS, "palettes": PALETTES, "gravity": G}, f, indent=1)


if __name__ == "__main__":
    import sys
    if sys.argv[1:2] == ["cams"]:
        bad = cam_report(sys.argv[2:] or None)
        for row in bad:
            print(row)
        print("CAMS: %d zone faults (note 179: never under the HUD's corner, never at the screen's edge)" % len(bad))

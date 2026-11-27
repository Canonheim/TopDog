"""Design sheet v2: the temple's lower hall as a field of fast moving platforms over a black void
that swallows you and spits you out of the First Top Dog's mouth on the dock.
python platforms_v2.py OUT.png   (also prints the clearance check)"""
import copy, math, os, sys
ROOT = r"C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals"
sys.path.insert(0, os.path.join(ROOT, "tools", "peak"))
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly, Circle, Rectangle, Ellipse
import preview
from peaklib import PALETTES

out = sys.argv[1]
a5 = preview.load("a5")
st = preview.load("st")
pal = PALETTES["temple"]
INK, GOLD, QUICK, FIELD = "#F4E8CC", "#FFC93C", "#FF7A1A", "#5FD3C0"
GRIP = preview.tone("temple", "stone")
SLICK = preview.tone("temple", "wet")
ROCK = "#17121A"
AIR = pal["back2"]
RIDER = 1.8          # a standing climber's height over the slab
VOID_TOP = 366.0

# ---------------------------------------------------------------- the platforms (path points are the slab's TOP centre)
# kind: pp = back and forth (eases in and out when it waits, as the game does), circle, stream (wrap: out of the wall, into it)
A_MAX = 5.0
def run_v(L):
    return L / math.sqrt(6.0 * L / A_MAX)
P = [
    dict(n=1, name="Barredora east", kind="pp", pts=[(-344, 366), (-379, 368)], wait=1.5, w=4.0, ph=0.0),
    dict(n=1, name="Barredora west", kind="pp", pts=[(-418, 370), (-383, 368)], wait=1.5, w=4.0, ph=0.0),
    dict(n=2, name="La Rueda", kind="circle", c=(-421, 381.85), r=9.0, v=5.0, w=3.0, ph=0.0, count=3, cw=True),
    dict(n=3, name="Tope west", kind="pp", pts=[(-403.5, 386), (-382, 386)], wait=1.5, w=4.0, ph=0.0),
    dict(n=3, name="Tope east", kind="pp", pts=[(-356.5, 386), (-378, 386)], wait=1.5, w=4.0, ph=0.0),
    dict(n=5, name="Los Gemelos", kind="pp", pts=[(-352.5, 386), (-352.5, 391)], wait=1.95, w=4.0, ph=0.0),
    dict(n=5, name="", kind="pp", pts=[(-348, 389), (-348, 396)], wait=1.5, w=4.0, ph=4.85),
    dict(n=6, name="La Vía Corta", kind="pp", pts=[(-352, 396), (-365.25, 396)], wait=1.5, w=4.0, ph=0.0),
    dict(n=7, name="El Émbolo", kind="pp", pts=[(-369.25, 396), (-369.25, 399.6)], wait=2.0, w=4.0, ph=0.0),
]
FIXED = {"LA ISLA": (-410.5, 385.2, -405.5, 386.0)}

def plen(pts):
    return sum(math.dist(a, b) for a, b in zip(pts, pts[1:]))
def along(pts, d):
    for a, b in zip(pts, pts[1:]):
        L = math.dist(a, b)
        if d <= L or b is pts[-1]:
            f = min(1.0, d / L if L else 0)
            return (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)
        d -= L
    return pts[-1]
def ease(f):
    return f * f * (3 - 2 * f)
def period(p):
    if p["kind"] == "pp" and "v" not in p:
        p["v"] = run_v(plen(p["pts"]))
    if p["kind"] == "pp":
        return 2 * (plen(p["pts"]) / p["v"] + p["wait"])
    if p["kind"] == "circle":
        return 2 * math.pi * p["r"] / p["v"]
    if p["kind"] == "stream":
        return (plen(p["pts"]) + p["gap"] * p["v"]) / p["v"]
    return None
def at(p, t, k=0):
    """Top centre of the slab at time t (None when a stream slab is inside the wall)."""
    if p["kind"] == "pp":
        period(p)
        L = plen(p["pts"]); leg = L / p["v"]; w = p["wait"]
        c = (t + p["ph"]) % (2 * (leg + w))
        d = c * p["v"] if c < leg else (L if c < leg + w else (L - (c - leg - w) * p["v"] if c < 2 * leg + w else 0.0))
        if w > 0:
            d = ease(d / L) * L
        return along(p["pts"], d)
    if p["kind"] == "circle":
        a = (-1 if p.get("cw") else 1) * 2 * math.pi * ((t + p["ph"] + k * period(p) / p.get("count", 1)) / period(p)) - math.pi / 2
        return (p["c"][0] + p["r"] * math.cos(a), p["c"][1] + p["r"] * math.sin(a))
    if p["kind"] == "stream":
        L = plen(p["pts"]); T = period(p)
        d = ((t + p["ph"] + k * T / p["count"]) % T) * p["v"]
        return along(p["pts"], d) if d <= L else None
    return p["pts"][0]
for q in P:
    period(q)

# ---------------------------------------------------------------- the clearance check: no slab ever inside another's slab or rider space
def boxes(p, t):
    out = []
    ks = range(p.get("count", 1))
    for k in ks:
        q = at(p, t, k)
        if q is None:
            continue
        x, y = q
        out.append(((x - p["w"] / 2, y - 0.8, x + p["w"] / 2, y), (x - p["w"] / 2 + 0.3, y, x + p["w"] / 2 - 0.3, y + RIDER)))
    return out
def hit(a, b):
    return a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]
moving = [p for p in P if p["kind"] != "once"]
for nm, (x0, y0, x1, y1) in FIXED.items():
    moving.append(dict(name=nm, kind="fixed", pts=[((x0 + x1) / 2, y1)], w=x1 - x0, ph=0.0))
worst, clashes = 99.0, []
T = 240.0
t = 0.0
while t < T:
    bx = [(i, boxes(p, t)) for i, p in enumerate(moving)]
    for i, bi in bx:
        for j, bj in bx:
            if i >= j:
                continue
            for (si, ri) in bi:
                for (sj, rj) in bj:
                    if hit(si, sj) or hit(ri, sj) or hit(rj, si):
                        clashes.append((round(t, 2), moving[i]["name"] or "twin", moving[j]["name"] or "twin"))
    t += 0.02
print("clearance check over %d s: %d clashes%s" % (T, len(clashes), (" e.g. " + str(clashes[:4])) if clashes else ""))
for p in P:
    if period(p):
        print("  %-18s period %.1f s  avg %.1f m/s" % (p["name"] or "twin", period(p), p.get("v", 0)))

# ---------------------------------------------------------------- the picture
X0, X1, Y0, Y1 = -442.0, -298.0, 346.0, 452.0
PX = 13.0
MW, MH = (X1 - X0) * PX, (Y1 - Y0) * PX
PH = 560.0
W, H = MW, MH + PH
fig = plt.figure(figsize=(W / 100, H / 100), dpi=100)
fig.patch.set_facecolor("#211B24")
ax = fig.add_axes([0, PH / H, 1, MH / H])
ax.set_facecolor(ROCK)

KEEP_SKINS = {"templo_entry_floor", "templo_door_sill", "templo_banner_beam", "templo_east_wall", "templo_hood"}
t5 = copy.deepcopy(a5)
for c in t5["cards"]:
    col = c["tone"] if c["tone"].startswith("#") else pal.get(c["tone"], "#888888")
    ax.add_patch(MPoly(c["pts"], closed=True, fc=col, ec="none", alpha=0.35, zorder=0))
def keep_solid(s):
    ys = [p[1] for p in s["pts"]]
    if s.get("skin") in KEEP_SKINS:
        return True
    if s.get("skin") == "templo_hall_ramp":
        return False
    if s.get("skin") == "templo_shaft_wall_west" and min(ys) < 399:
        return False
    return min(ys) >= 399.0 or s.get("skin") in ("templo_hall_ramp", "templo_pier")
t5["solids"] = [s for s in t5["solids"] if keep_solid(s)]
t5["movers"] = [m for m in t5["movers"] if m["at"][1] > 399.5]
t5["statues"], t5["challenges"], t5["cards"], t5["spawners"] = [], [], [], []
t5["entry"], t5["exit"] = [9999, 9999], [9999, 9999]
for s in st["solids"]:
    ax.add_patch(MPoly(s["pts"], closed=True, fc=SLICK, ec="none", alpha=0.6, zorder=0.4))
hall = [(-432, 350), (-342, 350), (-342, 366), (-309, 366), (-309, 382), (-313, 384), (-313, 452), (-357.2, 452),
        (-357.2, 400), (-366.5, 400), (-366.5, 412), (-372, 412), (-372, 404), (-432, 404)]
ax.add_patch(MPoly(hall, closed=True, fc=AIR, ec="none", zorder=0.6))
ax.add_patch(MPoly(hall, closed=True, fc="#FFFFFF", ec="none", alpha=0.035, zorder=0.61))
preview.draw_area(ax, t5, labels=False, light=True)

# the void: black, deepening, pulling down
for i in range(14):
    y = VOID_TOP - i * 1.15
    ax.add_patch(Rectangle((-432, 346), 90, y - 346, fc="#000000", ec="none", alpha=0.16 + 0.04 * i, zorder=1.2))
ax.add_patch(Rectangle((-432, 346), 90, 8, fc="#000000", ec="none", alpha=1.0, zorder=1.25))
for x in (-424, -408, -392, -376, -360):
    ax.annotate("", xy=(x, 355.5), xytext=(x, 363.2), arrowprops=dict(arrowstyle="-|>", color="#8A6FC0", lw=1.3, mutation_scale=12), zorder=1.4)
ax.text(-387, 358.6, "THE VOID  ·  it pulls you down, and the First Top Dog spits you out on the dock", color="#B9A2E8", fontsize=10.5,
        ha="center", zorder=1.5, bbox=dict(fc="#000000", ec="none", pad=2))

def solid(x0, y0, x1, y1, kind="grip", z=3):
    ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc=GRIP if kind == "grip" else SLICK, ec="#00000088", lw=0.5, zorder=z))
solid(-436, 346, -432, 408, "slick")
solid(-432, 404, -372, 408, "slick")
solid(-342, 346, -339, 363, "slick")
solid(-375, 399.6, -372, 411, "slick", 2)
for nm, (x0, y0, x1, y1) in FIXED.items():
    solid(x0, y0, x1, y1, "grip", 4)
    ax.plot([x0, x1], [y1, y1], color=GOLD, lw=1.6, zorder=4.2)
    ax.add_patch(Circle(((x0 + x1) / 2, y1 + 3.0), 0.45, fc="#FFB050", ec="none", zorder=4.3))

# the First Top Dog's head behind the dock, mouth open
hx, hy = -326.0, 373.0
ax.add_patch(Ellipse((hx, hy), 15.0, 14.0, fc="#6E5A3E", ec="#C9A15C", lw=1.6, alpha=0.75, zorder=1.6))
for s in (-1, 1):
    ax.add_patch(MPoly([(hx + s * 4.2, hy + 5.4), (hx + s * 8.6, hy + 9.8), (hx + s * 7.4, hy + 3.2)], closed=True, fc="#5A4830", ec="#C9A15C", lw=1.2, alpha=0.8, zorder=1.55))
    ax.add_patch(Circle((hx + s * 3.1, hy + 2.3), 1.0, fc="#1A1418", ec="#C9A15C", lw=1.0, zorder=1.7))
ax.add_patch(Ellipse((hx, hy - 0.4), 3.2, 1.9, fc="#2A2018", ec="none", zorder=1.7))
ax.add_patch(Ellipse((hx, hy - 3.7), 6.6, 3.6, fc="#000000", ec="#C9A15C", lw=1.2, zorder=1.7))
ax.annotate("", xy=(hx + 4.6, 367.4), xytext=(hx + 0.6, hy - 3.6), arrowprops=dict(arrowstyle="-|>", color="#B9A2E8", lw=2.2, mutation_scale=18,
            connectionstyle="arc3,rad=-0.35"), zorder=8)
ax.text(hx, hy + 10.8, "THE FIRST TOP DOG", color="#E8C88A", fontsize=10, fontweight="bold", ha="center", zorder=9,
        bbox=dict(fc="#000000A8", ec="none", pad=1.8))
ax.text(hx + 8.6, 369.6, "pop!", color="#B9A2E8", fontsize=12, fontweight="bold", ha="left", zorder=9)

# movement areas: each platform's whole sweep, soft; then its rail; then the slab at one moment
FAMC = {"spine": GOLD, "field": FIELD, "quick": QUICK}
for p in P:
    col = FAMC.get(p.get("fam", "spine"), GOLD)
    Tp = period(p) or 1.0
    for k in range(p.get("count", 1)):
        for i in range(160):
            q = at(p, Tp * i / 160.0, k) if p["kind"] != "once" else along(p["pts"], plen(p["pts"]) * i / 160.0)
            if q is None:
                continue
            ax.add_patch(Rectangle((q[0] - p["w"] / 2, q[1] - 0.8), p["w"], 0.8, fc=col, ec="none", alpha=0.035, zorder=4.6))
    if p["kind"] == "circle":
        ax.add_patch(Circle(p["c"], p["r"], fc="none", ec=col, lw=1.2, ls=(0, (6, 3)), alpha=0.9, zorder=5))
        sgn = -1 if p.get("cw") else 1
        ax.annotate("", xy=(p["c"][0] + p["r"], p["c"][1] + 1.5 * sgn), xytext=(p["c"][0] + p["r"], p["c"][1] - 1.5 * sgn),
                    arrowprops=dict(arrowstyle="-|>", color=col, lw=1.6, mutation_scale=14), zorder=8)
    else:
        xs = [q[0] for q in p["pts"]]; ys = [q[1] - 0.4 for q in p["pts"]]
        ax.plot(xs, ys, color=col, lw=1.2, ls=(0, (6, 3)), alpha=0.9, zorder=5)
    snap = 0.31
    for k in range(p.get("count", 1)):
        q = at(p, snap * (period(p) or 1), k) if p["kind"] != "once" else p["pts"][0]
        if q is None:
            continue
        ax.add_patch(Rectangle((q[0] - p["w"] / 2, q[1] - 0.8), p["w"], 0.8, fc=GRIP, ec="#E02020", lw=1.4, zorder=6))
# the stream goes into the wall at its end: show the slot

def badge(x, y, n, col):
    ax.add_patch(Circle((x, y), 1.45, fc="#1A1418", ec=col, lw=2.0, zorder=9))
    ax.text(x, y - 0.05, str(n), color=col, fontsize=11.5, fontweight="bold", ha="center", va="center", zorder=10)
def label(x, y, s, col=INK, ha="left", size=9.2):
    ax.text(x, y, s, color=col, fontsize=size, ha=ha, va="center", zorder=10, bbox=dict(fc="#000000A8", ec="none", pad=2.0))
# the one way through, drawn over everything
route = [(-316, 366.4), (-344, 366.4), (-379, 368.4), (-383, 368.4), (-418, 370.4)]
for a in range(-80, -331, -10):
    r = math.radians(a)
    route.append((-421 + 9 * math.cos(r), 381.85 + 9 * math.sin(r) + 0.4))
route += [(-409.5, 386.4), (-403.5, 386.4), (-382, 386.4), (-378, 386.4), (-356.5, 386.4), (-352.5, 386.4), (-352.5, 391.4),
          (-348, 389.4), (-348, 396.4), (-352, 396.4), (-365.25, 396.4), (-369.25, 396.4), (-369.25, 400.4), (-369.25, 403.5)]
ax.plot([q[0] for q in route], [q[1] + 0.9 for q in route], color="#000000", lw=6.5, alpha=0.35, solid_capstyle="round", solid_joinstyle="round", zorder=11)
ax.plot([q[0] for q in route], [q[1] + 0.9 for q in route], color=GOLD, lw=3.2, alpha=0.95, solid_capstyle="round", solid_joinstyle="round", zorder=11.5)
for i in (1, 3, 12, 21, 32, 34, 38, 40):
    a_, b_ = route[i], route[i + 1]
    m = ((a_[0] + b_[0]) / 2, (a_[1] + b_[1]) / 2 + 0.9)
    d = (a_[0] + (b_[0] - a_[0]) * 0.4, a_[1] + (b_[1] - a_[1]) * 0.4 + 0.9)
    ax.annotate("", xy=m, xytext=d, arrowprops=dict(arrowstyle="-|>", color=GOLD, lw=2.2, mutation_scale=18), zorder=12)
# where each pair meets
for (mx, my) in ((-381, 368.0), (-380, 386.0)):
    for k in range(8):
        r = math.radians(k * 45 + 22.5)
        ax.plot([mx + 0.9 * math.cos(r), mx + 1.9 * math.cos(r)], [my + 0.5 + 0.9 * math.sin(r), my + 0.5 + 1.9 * math.sin(r)], color="#FFF2B0", lw=1.6, zorder=12.5)
    ax.text(mx, my + 3.1, "clack!", color="#FFF2B0", fontsize=10, fontweight="bold", ha="center", zorder=13)
# the great hall's misses now fall straight through
for x in (-350, -338, -326):
    ax.annotate("", xy=(x, 404), xytext=(x, 427), arrowprops=dict(arrowstyle="-|>", color="#B9A2E8", lw=1.6, ls=(0, (4, 3)), mutation_scale=14), zorder=8)
ax.text(-335.0, 416.0, "the great hall's slanted floor is gone:\nmisses in 5.5 and 5.6 fall straight down.\nLand on a platform, or the void takes you",
        color="#D8C8F8", fontsize=9, ha="center", va="center", zorder=13, bbox=dict(fc="#000000B8", ec="none", pad=2.4))
badge(-392.5, 363.6, 1, GOLD); label(-390.3, 363.6, "LAS BARREDORAS  two slabs, 35 m each: they meet in the middle, then part")
badge(-421, 381.85, 2, GOLD); label(-421, 378.4, "LA RUEDA\n18 m, three slabs", ha="center", size=8.6)
ax.text(-408, 388.4, "LA ISLA (rest)", color=GOLD, fontsize=8.6, fontweight="bold", ha="center", zorder=13, bbox=dict(fc="#000000A8", ec="none", pad=1.4))
badge(-395, 381.6, 3, GOLD); label(-392.8, 381.6, "LOS TOPES  the same pair, up high: 21 m each")
badge(-343.0, 391.6, 4, GOLD); label(-341.0, 391.6, "LOS GEMELOS  swap from one to the other", size=8.8)
badge(-355.0, 399.0, 5, GOLD); label(-353.0, 399.0, "LA VÍA CORTA", size=8.8)
badge(-376.4, 396.6, 6, GOLD); label(-378.4, 396.6, "EL ÉMBOLO", ha="right", size=8.8)
label(-316.0, 364.5, "START: THE DOCK", "#7CE07C", ha="center", size=9)
label(-388.0, 401.4, "5.3 LOS PISTONES: up the shaft  →", "#7CE07C", ha="center", size=9)
ax.text(-405, 437.0, "EL SALÓN DE LAS LOSAS", color=GOLD, fontsize=22, fontweight="bold", ha="center", zorder=10)
ax.text(-405, 432.0, "one way through a hall of fast platforms, over a black void", color=INK, fontsize=11.5, ha="center", zorder=10)
ax.text(-405, 428.6, "design v5  ·  nothing built  ·  soft bands = where each platform travels", color="#BBAA88", fontsize=10, ha="center", zorder=10)

ax.set_xlim(X0, X1); ax.set_ylim(Y0, Y1); ax.set_aspect("equal")
ax.set_xticks(range(-440, -297, 10)); ax.set_yticks(range(350, 451, 10))
ax.set_yticklabels(["%d m" % v for v in range(350, 451, 10)])
ax.grid(True, color="#FFFFFF", alpha=0.07, lw=0.5)
ax.tick_params(direction="in", labelsize=8, colors="#FFFFFF", pad=-24)
for sp in ax.spines.values():
    sp.set_visible(False)

pk = fig.add_axes([0, 0, 1, PH / H]); pk.axis("off"); pk.set_xlim(0, 1); pk.set_ylim(0, 1)
def col_text(x, y, items, gap=0.046):
    for kind, s in items:
        if kind == "h":
            pk.text(x, y, s, color=GOLD, fontsize=14, fontweight="bold", va="top"); y -= 0.062
        else:
            pk.text(x, y, s, color=INK if kind == "p" else "#FFD98A", fontsize=10.5, va="top", linespacing=1.5)
            y -= gap * (s.count("\n") + 1) + 0.03
    return y
left = [
    ("h", "THE IDEA"),
    ("p", "One way through, and every platform is on it. Each machine hands you to the next: nothing to\n"
          "ride round, nothing to skip. Under it all, the black void; fall, and the First Top Dog spits you\n"
          "out of his mouth onto the dock, back at the start of the hall."),
    ("h", "THE WAY UP, IN ORDER  (6 machines, 11 slabs)"),
    ("p", "1  Las Barredoras   two slabs, one from the dock and one from the west wall, drive at each other\n"
          "    low over the void, meet in the middle with a clack, hold, and part. Step across while they touch.\n"
          "2  La Rueda   an 18 m wheel of three slabs, turning clockwise. Catch one as it comes down past\n"
          "    you, ride it up the west side and over the top, and step off onto La Isla (the rest: the\n"
          "    end of 5.1) as it comes down level with it.\n"
          "3  Los Topes   the same pair at mid height: from La Isla to the middle, across, and on east.\n"
          "4  Los Gemelos   two lifts side by side. Ride the first up, step across to the second while\n"
          "    it waits low, ride it to the top.\n"
          "5  La Vía Corta   west under the great hall's pier to the plunger.\n"
          "6  El Émbolo   up into the piston shaft: 5.3 starts at its top."),
]
right = [
    ("h", "WHAT CHANGED SINCE v3"),
    ("p", "La Rueda turns clockwise (v5). The two long runs are meeting pairs now. The great hall's\n"
          "slanted floor is gone: a miss "
          "in 5.5 or 5.6 falls straight down through the platforms. Land on one and\n"
          "you're near the plunger again; miss them all and the void spits you out on the dock."),
    ("h", "CHALLENGES  (the area keeps 11; the Peak keeps 111)"),
    ("p", "5.1  La Rueda   dock to La Isla   D3 · A\n5.2  Los Gemelos   La Isla to the shaft   D4 · A"),
    ("h", "FOR YOU TO CALL"),
    ("c", "1  The camera: one wide shot of the whole hall, or the usual follow camera?\n"
          "2  Faster? The runs ease in and out at their ends; more speed means a jolt at each stop\n"
          "    that can throw you off.\n"
          "3  5.3's misses: let them fall to the void, or catch them on a ledge under the shaft?"),
]
col_text(0.022, 0.955, left)
col_text(0.51, 0.955, right)
fig.savefig(out, dpi=100, facecolor=fig.get_facecolor())
print("drew", out)

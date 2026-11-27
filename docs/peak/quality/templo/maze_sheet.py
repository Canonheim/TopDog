"""Design sheet v1: the temple's lower hall remade as an open-air maze of fast slabs.
python maze_v1.py OUT.png"""
import copy, math, os, sys
ROOT = r"C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals"
sys.path.insert(0, os.path.join(ROOT, "tools", "peak"))
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly, Circle, Rectangle, FancyBboxPatch
import preview
from peaklib import PALETTES

out = sys.argv[1]
a5 = preview.load("a5")
st = preview.load("st")
pal = PALETTES["temple"]
INK, GOLD, FLING, TRAP = "#F4E8CC", "#FFC93C", "#FF7A1A", "#E05A5A"
GRIP, SLICK, ROCK = pal.get("stone", "#D8C39A") if not pal.get("stone", "").startswith("#") is False else "#D8C39A", "#2A2128", "#17121A"
GRIP = preview.tone("temple", "stone")
SLICK = preview.tone("temple", "wet")
AIR = pal["back2"]

X0, X1, Y0, Y1 = -442.0, -298.0, 346.0, 432.0
PX = 13.0
MW, MH = (X1 - X0) * PX, (Y1 - Y0) * PX
PH = 700.0
W, H = MW, MH + PH
fig = plt.figure(figsize=(W / 100, H / 100), dpi=100)
fig.patch.set_facecolor("#211B24")
ax = fig.add_axes([0, PH / H, 1, MH / H])
ax.set_facecolor(ROCK)

# ---------------------------------------------------------------- what stays (muted)
KEEP_SKINS = {"templo_entry_floor", "templo_door_sill", "templo_banner_beam", "templo_east_wall", "templo_hood"}
t = copy.deepcopy(a5)
for c in t["cards"]:
    col = c["tone"] if c["tone"].startswith("#") else pal.get(c["tone"], "#888888")
    ax.add_patch(MPoly(c["pts"], closed=True, fc=col, ec="none", alpha=0.35, zorder=0))
def keep_solid(s):
    ys = [p[1] for p in s["pts"]]
    if s.get("skin") in KEEP_SKINS:
        return True
    if s.get("skin") == "templo_shaft_wall_west" and min(ys) < 399:
        return False
    return min(ys) >= 399.0 or (s.get("skin") in ("templo_hall_ramp", "templo_pier"))
t["solids"] = [s for s in t["solids"] if keep_solid(s)]
t["movers"] = [m for m in t["movers"] if m["at"][1] > 399.5]
t["statues"], t["challenges"], t["cards"], t["spawners"] = [], [], [], []
t["entry"], t["exit"] = [9999, 9999], [9999, 9999]
for s in st["solids"]:
    ax.add_patch(MPoly(s["pts"], closed=True, fc=preview.tone("st", s["kind"]) if "st" in PALETTES else SLICK, ec="none", alpha=0.6, zorder=0.4))

# ---------------------------------------------------------------- the new hall's air and water
hall = [(-432, 352), (-342, 352), (-342, 366), (-309, 366), (-309, 382), (-313, 384), (-313, 404), (-318, 404),
        (-357.2, 425.8), (-357.2, 400), (-366.5, 400), (-366.5, 412), (-372, 412), (-372, 404), (-432, 404)]
ax.add_patch(MPoly(hall, closed=True, fc=AIR, ec="none", zorder=0.6))
ax.add_patch(MPoly(hall, closed=True, fc="#FFFFFF", ec="none", alpha=0.035, zorder=0.61))
preview.draw_area(ax, t, labels=False, light=True)
ax.add_patch(Rectangle((-432, 352), 90, 12, fc="#0E1C2E", ec="none", alpha=0.92, zorder=1.2))
ax.plot([-432, -342], [364, 364], color="#5D88B8", lw=1.4, zorder=1.3)
for x in (-420, -395, -370):
    ax.annotate("", xy=(x + 6, 361), xytext=(x, 361), arrowprops=dict(arrowstyle="->", color="#7FA8D8", lw=1.2), zorder=1.4)
ax.text(-387, 357.5, "DARK WATER  ·  a slow current east to the dock", color="#9CC0E8", fontsize=10, ha="center", zorder=1.4)

def solid(x0, y0, x1, y1, kind="grip", z=3):
    fc = GRIP if kind == "grip" else SLICK
    ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc=fc, ec="#00000088", lw=0.5, zorder=z))
solid(-436, 350, -432, 408, "slick")          # west wall
solid(-432, 404, -372, 408, "slick")          # ceiling
solid(-432, 350, -342, 352, "slick")          # pool floor
solid(-342, 352, -339, 363, "slick")          # the dock's foot (its top 3 m stay grip: a swimmer climbs out there)
solid(-375, 399.6, -372, 411, "slick", 2)     # the shaft's west wall, now ending at its mouth
# islands
ISL = {"B": (-410, 371.2, -406, 372.0, "ISLA BAJA"), "C": (-410, 391.2, -406, 392.0, "ISLA ALTA"),
       "W": (-432, 395.2, -422.5, 396.0, "LA REPISA"), "E": (-342, 383.2, -338, 384.0, "ISLA DEL ESTE")}
for k, (x0, y0, x1, y1, nm) in ISL.items():
    solid(x0, y0, x1, y1, "grip", 4)
    ax.plot([x0, x1], [y1, y1], color=GOLD, lw=1.6, zorder=4.2)
    ax.add_patch(Circle(((x0 + x1) / 2, y1 + 3.2), 0.45, fc="#FFB050", ec="none", zorder=4.3))   # its torch
ax.plot([-407.2, -407.2], [371.2, 364.3], color="#20A040", lw=1.8, zorder=4)                     # Isla Baja's chain into the water

# ---------------------------------------------------------------- the slabs and their rails
def slab(cx, cy, w=4.0, h=0.8, ghost=False, z=6):
    ax.add_patch(Rectangle((cx - w / 2, cy - h / 2), w, h, fc=GRIP if not ghost else "none",
                           ec="#E02020", lw=1.4 if not ghost else 1.0, ls="-" if not ghost else (0, (3, 2)), zorder=z, alpha=1 if not ghost else 0.85))
def rail(pts, col, lw=7, alpha=0.30):
    ax.plot([p[0] for p in pts], [p[1] for p in pts], color=col, lw=lw, alpha=alpha, solid_capstyle="round", zorder=5)
    ax.plot([p[0] for p in pts], [p[1] for p in pts], color=col, lw=1.2, alpha=0.9, ls=(0, (6, 3)), zorder=5.1)
def badge(x, y, n, col=GOLD):
    ax.add_patch(Circle((x, y), 1.45, fc="#1A1418", ec=col, lw=2.0, zorder=9))
    ax.text(x, y - 0.05, str(n), color=col, fontsize=11.5, fontweight="bold", ha="center", va="center", zorder=10)
def label(x, y, s, col=INK, ha="left", size=9.5):
    ax.text(x, y, s, color=col, fontsize=size, ha=ha, va="center", zorder=10, bbox=dict(fc="#000000A8", ec="none", pad=2.2))

# 1 La Barredora
rail([(-344.2, 365.6), (-404, 371.6)], GOLD); slab(-344.2, 365.6); slab(-404, 371.6, ghost=True)
badge(-376, 371.4, 1); label(-373.8, 371.4, "LA BARREDORA  60 m, 8 m/s (12 at full tilt)")
# 2 La Noria: a paternoster, four slabs round a 32 m loop, rising on its east side
nx_e, nx_w, ny_b, ny_t = -412.0, -420.0, 367.6, 400.0
loop = [(nx_e, ny_b + 1.5), (nx_e, ny_t - 1.5), (nx_e - 1.5, ny_t), (nx_w + 1.5, ny_t), (nx_w, ny_t - 1.5), (nx_w, ny_b + 1.5), (nx_w + 1.5, ny_b), (nx_e - 1.5, ny_b), (nx_e, ny_b + 1.5)]
rail(loop, GOLD)
for (cx, cy) in ((nx_e, 377.0), (nx_e - 4.0, ny_t), (nx_w, 386.0), (nx_w + 4.0, ny_b)):
    slab(cx, cy, w=3.0)
for (x, y, dx, dy) in ((nx_e, 384, 0, 3), (nx_w, 378, 0, -3), (-416, ny_t, -3, 0), (-416, ny_b, 3, 0)):
    ax.annotate("", xy=(x + dx, y + dy), xytext=(x, y), arrowprops=dict(arrowstyle="-|>", color=GOLD, lw=1.6, mutation_scale=14), zorder=8)
badge(-416, 393.0, 2); label(-416, 389.6, "LA NORIA\n3.5 m/s, never stops", ha="center", size=9)
# 3 La Vía Media: the trap
rail([(-408, 381.6), (-384, 381.6)], TRAP); slab(-408, 381.6); slab(-384, 381.6, ghost=True)
badge(-396, 384.2, 3, TRAP); label(-393.8, 384.2, "LA VÍA MEDIA  7 m/s", TRAP, size=9)
ax.text(-384, 379.2, "✕ dead end", color=TRAP, fontsize=10, fontweight="bold", ha="center", zorder=10)
# 4 La Vía Alta
rail([(-404, 391.6), (-373.75, 391.6)], GOLD); slab(-404, 391.6); slab(-373.75, 391.6, ghost=True)
badge(-389, 394.4, 4); label(-386.8, 394.4, "LA VÍA ALTA  30 m, 8 m/s")
# 5 El Émbolo
rail([(-369.25, 391.6), (-369.25, 399.2)], GOLD); slab(-369.25, 391.6); slab(-369.25, 399.2, ghost=True)
badge(-363.0, 397.9, 5); label(-361.0, 397.9, "EL ÉMBOLO  up into the shaft", size=9)
# 6 El Montacargas
rail([(-336, 365.6), (-336, 383.6)], FLING); slab(-336, 365.6); slab(-336, 383.6, ghost=True)
badge(-331.5, 376.0, 6, FLING); label(-329.5, 376.0, "EL MONTACARGAS  18 m up, 5 m/s", FLING, size=9)
# 7 La Lanzadera
lz = [(-344, 384.1), (-353, 384.1), (-360, 387.4)]
rail(lz, FLING); slab(-344, 384.1); slab(-360, 387.4, ghost=True)
badge(-351, 381.0, 7, FLING); label(-349.0, 380.6, "LA LANZADERA  10 m/s, stops dead", FLING, size=9)
# the release: an arc from the catapult's stop to the plunger (only while it's down)
xs, ys = [], []
for i in range(31):
    tt = i * 0.03
    xs.append(-360 - 9.06 * tt); ys.append(388.7 + 4.23 * tt - 1.395 * tt * tt)
ax.plot(xs, ys, color=FLING, lw=2.4, ls=(0, (4, 2)), zorder=8)
ax.annotate("", xy=(xs[-1], ys[-1]), xytext=(xs[-4], ys[-4]), arrowprops=dict(arrowstyle="-|>", color=FLING, lw=2, mutation_scale=16), zorder=8)
label(-351.0, 393.0, "let go at the stop: 7 m through the air\nto the plunger, only while it's down", FLING, ha="center", size=8.6)

# ---------------------------------------------------------------- the places
for k, (x0, y0, x1, y1, nm) in ISL.items():
    dy = {"B": -2.6, "C": 3.0 + 3.0, "W": 2.8 + 3.0, "E": -2.5}[k]
    ax.text((x0 + x1) / 2 + (0 if k != "B" else 4.6), y1 + dy, nm, color=GOLD, fontsize=9.5, fontweight="bold", ha="center", zorder=10,
            bbox=dict(fc="#000000A8", ec="none", pad=1.6))
ax.text(-427.2, 400.2, "✕ dead end", color=TRAP, fontsize=10, fontweight="bold", ha="center", zorder=10)
ax.text(-336.0, 389.4, "✕ unless you let go", color=TRAP, fontsize=9, fontweight="bold", ha="center", zorder=10)
label(-326.0, 369.0, "START: THE DOCK\n(4.10 throws you onto the\nbanner chains at the door)", "#7CE07C", ha="center", size=9)
label(-386.0, 401.4, "5.3 LOS PISTONES: up the shaft  →", "#7CE07C", ha="center", size=9)
label(-337.5, 410.0, "THE DRAIN\nmisses in 5.5 / 5.6\nstill land on the dock", ha="center", size=8.6)
ax.text(-405, 419.0, "EL SALÓN DE LAS LOSAS", color=GOLD, fontsize=22, fontweight="bold", ha="center", zorder=10)
ax.text(-405, 414.0, "the temple's lower hall, remade: 120 m of open air over dark water", color=INK, fontsize=11.5, ha="center", zorder=10)
ax.text(-405, 410.6, "design v1  ·  nothing built", color="#BBAA88", fontsize=10, ha="center", zorder=10)

ax.set_xlim(X0, X1); ax.set_ylim(Y0, Y1); ax.set_aspect("equal")
ax.set_xticks(range(-440, -297, 10)); ax.set_yticks(range(350, 431, 10))
ax.set_yticklabels(["%d m" % v for v in range(350, 431, 10)])
ax.grid(True, color="#FFFFFF", alpha=0.07, lw=0.5)
ax.tick_params(direction="in", labelsize=8, colors="#FFFFFF", pad=-24)
for sp in ax.spines.values():
    sp.set_visible(False)

# ---------------------------------------------------------------- the words
pk = fig.add_axes([0, 0, 1, PH / H]); pk.axis("off"); pk.set_xlim(0, 1); pk.set_ylim(0, 1)
def col_text(x, y, items, w_gap=0.0385):
    for kind, s in items:
        if kind == "h":
            pk.text(x, y, s, color=GOLD, fontsize=14, fontweight="bold", va="top"); y -= 0.05
        elif kind == "p":
            pk.text(x, y, s, color=INK, fontsize=10.5, va="top", linespacing=1.45); y -= w_gap * (s.count("\n") + 1) + 0.012
        elif kind == "c":
            pk.text(x, y, s, color="#FFD98A", fontsize=10.5, va="top", linespacing=1.45); y -= w_gap * (s.count("\n") + 1) + 0.012
    return y
left = [
    ("h", "THE IDEA"),
    ("p", "La Puerta's stairs, La Máscara and the old plunger go. In their place, one vast hall:\n"
          "120 m wide and 40 m tall, open air from wall to wall, over dark water. Stone slabs fly\n"
          "across it on long rails, fast. Four islands hang in the air between them. Ride, hop,\n"
          "choose: the maze is which slab you take and where you get off."),
    ("h", "THE PIECES  (7 machines, 10 slabs)"),
    ("p", "1  La Barredora   the sweeper: dock to Isla Baja, 60 m low over the water. 8 m/s on average,\n"
          "    12 at full tilt, waits 1.5 s at each end.\n"
          "2  La Noria   a paternoster: four slabs circle a 32 m loop and never stop (3.5 m/s, one every\n"
          "    6 s). It rises past three stops: Isla Baja (in), La Vía Media (the trap), Isla Alta (right).\n"
          "    Ride it over the top and it drops you past La Repisa (a dead end).\n"
          "3  La Vía Media   24 m east, 7 m/s. Points straight at the plunger and stops 10 m under it.\n"
          "4  La Vía Alta   Isla Alta to the plunger, 30 m, 8 m/s.\n"
          "5  El Émbolo   the plunger, up into the piston shaft (waits 2.5 s down). 5.3 starts at its top.\n"
          "6  El Montacargas   a lift from the dock up to Isla del Este.\n"
          "7  La Lanzadera   a catapult: 10 m/s west, then a dead stop. Let go at the stop to fly 7 m\n"
          "    to the plunger, but only while it's down."),
    ("h", "THE LOOK"),
    ("p", "One dark hall, the water black and still, catching torchlight. Every slab's rail is a groove\n"
          "cut in the back wall and lit gold: the grooves are the map. The noria's loop is a great carved\n"
          "ring. The First Top Dog's mask stays on the back wall, watching over the water."),
]
right = [
    ("h", "THE WAYS THROUGH"),
    ("p", "The long way (5.1 + 5.2):  dock, Barredora, Isla Baja, Noria up to Isla Alta, Vía Alta,\n"
          "Émbolo.  About 25 s of riding.\n"
          "The short way:  dock, Montacargas, Isla del Este, Lanzadera, let go, Émbolo.  About 8 s, D5.\n"
          "Dead ends:  La Repisa, La Vía Media, and Isla del Este if you won't let go."),
    ("h", "MISSES"),
    ("p", "Every fall is a splash. A slow current carries you east to the dock (A); the dock's edge is\n"
          "grip at the waterline. Isla Baja's chain hangs into the water for the west half (B).\n"
          "Falls in the piston shaft now drop out of its mouth into the hall (B). The drain from\n"
          "5.5 and 5.6 still lands on the dock (A)."),
    ("h", "CHALLENGES  (the area keeps 11; the Peak keeps 111)"),
    ("p", "5.1  La Noria   dock to Isla Alta   D3 · A\n5.2  El Émbolo   Isla Alta to the shaft   D4 · B"),
    ("h", "FOR YOU TO CALL"),
    ("c", "1  Water below (falls splash, swim back), or a hard floor?     2  One wide camera on the whole hall,\n"
          "or the usual follow camera?     3  Faster than 8 / 10 m/s?     4  More lines and stops, or this lean?\n"
          "5  Keep the short way (the catapult)?"),
]
col_text(0.022, 0.965, left)
col_text(0.51, 0.965, right)

fig.savefig(out, dpi=100, facecolor=fig.get_facecolor())
print("drew", out)

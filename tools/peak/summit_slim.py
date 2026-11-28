"""THE SLIM SUMMIT (Parker 11-28: "as a whole, the top of the summit is too wide. We are going to make the gym suspended
over the steep edge of the mountain on the right ... the spinning objects are over here to the right in blue. The trophy
tower and oasis come over to the right and the whole peak is slimmed and steeper overall as a result").

make_summit_gym_layout.py draws the gym and the tower where the first proposal had them; `slim` moves that whole group
DX east (shift()), and this file draws the mountain round it: the east face as built, the gym out over it on stilts,
the tower and the frogs' spring pulled in beside it. A proposal.

THE WAY IN IS THE OLD WAY IN (Parker 11-28, later): "Replace the tea shop with an old gondola station, like that was
where people used to get to the summit from ... a whole level like area with moving parts and machinery ... the
gondolas down below used to take you here but it's all broken down"; the prayer wheels are TURNSTILES ("Make it look
like its all broken and hanging in shambles like the area above collapsed"); no gusts. So: the summit station inside
the mountain (its platform at the gate, its machine hall behind), out of its passengers' door on the east face, up
what is left of the stadium's entrance: the fallen sign's letters, the turnstiles hanging in the wreck of the ramp, the
ticket booth at the gym's east door."""
import math
import os
from matplotlib.patches import Rectangle, Polygon, Circle
from matplotlib.text import Annotation
from matplotlib.transforms import Affine2D

DX = 34.0   # how far east the gym, the bridge, the tower and the frogs' spring come
ROCK, INK, AIR, DROP, ROUTE = "#2A2140", "#1E1626", "#F3E3C4", "#C0392B", "#1F7A3A"
ROOM, WATER, WOOD, FLOOR, GOLD = "#D9C3A0", "#4A6A8A", "#8A5A2A", "#E8C58A", "#FFC93C"
STONE, IRON, RUST, PLANK = "#C9B79A", "#555560", "#9A5A3A", "#C9A46A"
# the east face as built, the gate to the brow; then the slim top: the saddle up to the tower's foot, the frogs' hole,
# the west crown and the west flank, all DX east of where they are built
FACE = [(-330.0, 968.6), (-338.0, 974.5), (-346.0, 981.0), (-354.0, 988.5), (-361.0, 996.5), (-367.0, 1005.0), (-372.0, 1011.0)]
TOP = [(-386.0, 1015.5), (-400.8, 1021.4), (-411.2, 1021.6), (-421.7, 1019.2), (-424.3, 1019.2), (-434.0, 1023.0),
       (-444.0, 1010.0), (-454.0, 986.0), (-462.0, 962.0), (-464.0, 957.0), (-460.0, 957.0), (-460.0, 962.05), (-330.0, 962.05)]


def face_y(x):
    """The east face's height under x."""
    pts = FACE + TOP[:2]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        if x1 <= x <= x0:
            return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
    return pts[-1][1]


def shift(ax, artists):
    """Move the artists DX east (the gym's and the tower's own drawing)."""
    t = Affine2D().translate(DX, 0.0) + ax.transData
    for a in artists:
        if isinstance(a, Annotation):
            a.xycoords = t
            a.anncoords = t
        else:
            a.set_transform(t)


def rot(pts, cx, cy, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(cx + (x - cx) * c - (y - cy) * s, cy + (x - cx) * s + (y - cy) * c) for x, y in pts]


def box(cx, cy, w, h, deg=0.0):
    return rot([(cx - w / 2, cy - h / 2), (cx + w / 2, cy - h / 2), (cx + w / 2, cy + h / 2), (cx - w / 2, cy + h / 2)], cx, cy, deg)


def arrow(ax, p0, p1, c=ROUTE, lw=2.0, rad=0.0, ls="-"):
    ax.annotate("", xy=p1, xytext=p0, arrowprops=dict(arrowstyle="-|>", color=c, lw=lw, ls=ls, connectionstyle="arc3,rad=%.2f" % rad),
                zorder=6)


def gear(ax, cx, cy, r, teeth, turn):
    pts = []
    for i in range(teeth):
        a0 = 2 * math.pi * i / teeth
        w = 2 * math.pi / teeth
        for da, rr in ((0.0, r), (0.42 * w, r), (0.5 * w, r * 0.84), (0.92 * w, r * 0.84)):
            pts.append((cx + rr * math.cos(a0 + da), cy + rr * math.sin(a0 + da)))
    ax.add_patch(Polygon(pts, fc=IRON, ec=INK, lw=1.0, zorder=3))
    ax.add_patch(Circle((cx, cy), r * 0.3, fc=RUST, ec=INK, zorder=3))
    arrow(ax, (cx + 0.55 * r * turn, cy - 0.45 * r), (cx + 0.55 * r * turn, cy + 0.45 * r), c="#F5E6A0", lw=1.5, rad=0.5 * turn)


def gondola(ax, cx, top, deg, hang=True):
    """A cabin, its roof's middle at (cx, top), turned deg; its hanger arm up to the cable if it still hangs."""
    body = rot([(cx - 1.4, top - 2.3), (cx + 1.4, top - 2.3), (cx + 1.5, top - 0.4), (cx + 1.0, top), (cx - 1.0, top), (cx - 1.5, top - 0.4)],
               cx, top, deg)
    ax.add_patch(Polygon(body, fc="#B8432E", ec=INK, lw=1.2, zorder=3))
    ax.add_patch(Polygon(rot(box(cx, top - 1.0, 2.0, 0.8), cx, top, deg), fc="#3A4A5A", ec=INK, lw=0.8, zorder=3))
    if hang:
        ax.add_patch(Polygon(rot(box(cx, top + 0.45, 0.16, 0.9), cx, top, deg), fc=IRON, ec=INK, lw=0.8, zorder=3))


def turnstile(ax, hx, hy, tilt, turn):
    """A turnstile on its piece of the fallen ramp, hung askew: the slab, the post, the four arms round the hub."""
    ax.add_patch(Polygon(rot(box(hx, hy - 2.3, 4.6, 0.36), hx, hy, tilt), fc=PLANK, ec=INK, lw=1.0, zorder=3))        # the slab
    for k in (-1.6, -0.5, 0.6, 1.7):
        ax.add_patch(Polygon(rot(box(hx + k, hy - 2.3, 0.05, 0.36), hx, hy, tilt), fc=INK, ec=INK, lw=0.5, zorder=3))  # its boards
    ax.add_patch(Polygon(rot(box(hx - 2.0, hy - 1.5, 0.14, 1.3), hx, hy, tilt), fc=IRON, ec=INK, lw=0.6, zorder=3))    # a rail stub
    ax.add_patch(Polygon(rot(box(hx, hy - 1.1, 0.34, 2.1), hx, hy, tilt), fc=IRON, ec=INK, lw=0.8, zorder=3))          # the post
    for k in range(4):
        a = tilt + 22.0 + 90.0 * k
        ax.add_patch(Polygon(rot(box(hx + 0.85, hy, 1.5, 0.2), hx, hy, a), fc="#B8B8C4", ec=INK, lw=0.8, zorder=4))    # an arm
        ax.add_patch(Polygon(rot(box(hx + 1.55, hy, 0.16, 0.5), hx, hy, a), fc="#B8B8C4", ec=INK, lw=0.8, zorder=4))
    ax.add_patch(Circle((hx, hy), 0.36, fc=RUST, ec=INK, zorder=4))
    ax.add_patch(Circle((hx, hy), 1.75, fc="none", ec=RUST, lw=1.0, ls=":", zorder=4))
    arrow(ax, (hx + 2.1 * turn, hy - 1.0), (hx + 2.1 * turn, hy + 1.0), c=RUST, lw=1.5, rad=0.5 * turn)
    return rot([(hx - 2.1, hy - 2.1), (hx + 2.1, hy - 2.1)], hx, hy, tilt)  # the slab's two ends, for its chains


def station(ax, z):
    """11.1 / 11.2: the summit's gondola station, in the mountain behind the gate."""
    floor = 964.0
    for x0, y0, x1, y1 in ((-340.0, 964.0, -328.0, 968.2), (-362.0, 964.0, -339.5, 971.0), (-400.0, 964.0, -357.0, 982.4),
                           (-357.0, 980.3, -347.8, 982.4)):
        ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc=ROOM, ec="none", zorder=z + 0.1))
    ax.add_patch(Polygon([(-349.0, 980.3), (-347.8, 980.3), (-343.0, 978.55), (-343.0, 982.4), (-349.0, 982.4)], fc=ROOM,
                         ec="none", zorder=z + 0.1))
    ax.add_patch(Rectangle((-400.0, floor - 1.0), 72.0, 1.0, fc=STONE, ec=INK, lw=0.8))                # the platform and the hall's floor
    ax.add_patch(Rectangle((-341.45, 964.0), 0.5, 6.0, fc=STONE, ec=INK, lw=0.6, alpha=0.7))           # the gate's jamb
    # the dead haul cable: in at the gate, along the platform's roof, round the bull wheel; out east it sags away down
    hub = (-365.5, 969.7)
    ax.plot([-312.0, -328.0, -340.0, -357.6, hub[0] - 0.4], [961.6, 967.2, 967.8, 970.2, hub[1] + 4.0], color="#222", lw=1.8, zorder=2)
    ax.plot([hub[0] - 0.6, -357.8, -349.5], [hub[1] - 4.0, 965.4, 964.15], color="#222", lw=1.8, zorder=2)  # its other run, fallen slack
    ax.add_patch(Circle((-357.6, 969.9), 0.5, fc=IRON, ec=INK, zorder=3))                                 # the deflection sheave
    gondola(ax, -347.6, 967.2, -9.0)                                                                       # one still hangs in the bay
    gondola(ax, -353.6, 966.55, 82.0, hang=False)                                                          # one lies on the platform
    gondola(ax, -321.0, 963.6, 14.0)                                                                       # one hangs dead outside
    # the breaker
    ax.add_patch(Rectangle((-360.4, 964.0), 1.0, 1.9, fc="#4A5A4A", ec=INK, zorder=3))
    ax.plot([-359.9, -359.2], [965.4, 966.3], color="#C0392B", lw=3, zorder=3)
    # the bull wheel
    ax.add_patch(Circle(hub, 4.0, fc="none", ec=IRON, lw=7, zorder=3))
    ax.add_patch(Circle(hub, 4.0, fc="none", ec=INK, lw=1, zorder=3))
    for k in range(6):
        a = math.radians(15 + 60 * k)
        ax.plot([hub[0], hub[0] + 3.8 * math.cos(a)], [hub[1], hub[1] + 3.8 * math.sin(a)], color=IRON, lw=4, zorder=3)
    ax.add_patch(Circle(hub, 0.7, fc=RUST, ec=INK, zorder=3))
    ax.add_patch(Polygon([(hub[0] - 1.2, floor), (hub[0] + 1.2, floor), (hub[0] + 0.3, hub[1]), (hub[0] - 0.3, hub[1])], fc="#3A3A44",
                         ec=INK, zorder=2.5))                                                              # its A-frame
    arrow(ax, (hub[0] + 4.7, hub[1] - 1.6), (hub[0] + 4.7, hub[1] + 1.6), c="#B5651D", lw=1.5, rad=0.5)
    # the gear train: three wheels in mesh, each turning against the last
    gear(ax, -374.4, 969.6, 2.2, 12, 1)
    gear(ax, -378.3, 970.5, 1.8, 10, -1)
    gear(ax, -382.4, 971.4, 2.4, 14, 1)
    ax.add_patch(Rectangle((-384.9, floor), 12.8, 3.2, fc="#3A3A44", ec=INK, zorder=2.5))                 # the gearbox's bed under them
    # the two counterweights in their pit, one up as the other comes down
    for x, y, d in ((-388.2, 974.6, -1), (-393.4, 967.0, 1)):
        ax.plot([x - 0.7, x - 0.7], [y + 1.5, 981.4], color="#333", lw=1.5, zorder=2)
        ax.plot([x + 0.7, x + 0.7], [y + 1.5, 981.4], color="#333", lw=1.5, zorder=2)
        ax.add_patch(Rectangle((x - 1.2, y - 1.5), 2.4, 3.0, fc="#6A6A76", ec=INK, lw=1.2, zorder=3))
        for k in (-0.8, 0.0, 0.8):
            ax.plot([x - 1.2, x + 1.2], [y + k, y + k], color=INK, lw=0.6, zorder=3)
        arrow(ax, (x + 1.8, y - 1.2 * d), (x + 1.8, y + 1.6 * d), c="#B5651D", lw=1.5)
        ax.add_patch(Circle((x, 981.6), 0.5, fc=IRON, ec=INK, zorder=3))
    # the service gallery in the west, the trolley's rail under the roof, the trolley
    ax.add_patch(Rectangle((-400.0, 978.2), 4.6, 0.4, fc=PLANK, ec=INK, zorder=3))
    ax.plot([-399.6, -357.2], [981.9, 981.9], color=INK, lw=3, zorder=2)
    ax.add_patch(Rectangle((-398.0, 981.3), 1.3, 0.5, fc=RUST, ec=INK, zorder=3))
    ax.plot([-397.35, -397.35], [981.3, 980.2], color=INK, lw=2, zorder=3)
    ax.plot([-397.8, -396.9], [980.2, 980.2], color=INK, lw=3, zorder=3)
    # the way through
    arrow(ax, (-333.0, 964.5), (-345.0, 964.5))
    arrow(ax, (-350.0, 964.5), (-359.0, 964.6), rad=-0.5)
    arrow(ax, (-361.2, 968.0), (-366.5, 974.2), lw=2.5, rad=0.5)
    arrow(ax, (-369.0, 973.2), (-374.0, 972.2), rad=0.2)
    arrow(ax, (-375.4, 971.4), (-379.2, 968.4), rad=-0.5)
    arrow(ax, (-379.9, 969.0), (-382.2, 974.0), rad=-0.5)
    arrow(ax, (-384.0, 974.2), (-387.6, 976.4), rad=0.2)
    arrow(ax, (-389.6, 976.6), (-392.8, 973.0), rad=0.3)
    arrow(ax, (-394.8, 972.0), (-397.2, 978.8), rad=-0.4)
    arrow(ax, (-396.2, 980.0), (-358.2, 980.9), lw=3)
    arrow(ax, (-356.4, 980.8), (-348.2, 980.8))
    for x, y, t in ((-365.5, 975.0, "the bull wheel"), (-378.4, 974.6, "the gear train"), (-390.8, 979.0, "the counterweights"),
                    (-378.0, 982.6, "the service trolley on its rail"), (-359.9, 966.8, "the breaker")):
        ax.text(x, y, t, fontsize=8.5, color=INK, ha="center", style="italic", zorder=7)
    ax.text(-335.5, 981.6, "11.1  LA ESTACION DE LA CUMBRE (new, for the tea house)", fontsize=10.5, color=INK, va="top", weight="bold")
    ax.text(-335.5, 980.3, "The gondolas from El Teleferico used to end here. In at\nthe gate onto the platform: one cabin still hangs in the"
            " bay,\none lies on its side, the cable sags away down the mountain.\n\n11.2  LA SALA DE MAQUINAS, the whole hall behind it:\n"
            "pull THE BREAKER and the station wakes for a minute.\nThe bull wheel carries you up and over; the gear train,\nover, under and"
            " over; the two counterweights, one up as\nthe other comes down, to the gallery; the service trolley\nback east along its rail"
            " to the passengers' door.\nA fall anywhere in it lands on the hall's floor: it stays inside.", fontsize=10, color=INK, va="top",
            bbox=dict(fc="#F0B56A", ec="none", pad=3), zorder=7)


def stairs(ax):
    """THE OLD STAIRS TO THE STANDS (Parker 11-28: "put a broken staircase in the background only up to the stands"):
    the spectators' stair up the gym's east wall, from the landing by the ticket booth to the top row. Drawn BEHIND
    the climb and never held: four switchback flights, the second with its middle gone, the top one hanging."""
    c, a, zo = "#9A7A55", 0.6, 1.5
    x_in, x_out = -342.9, -335.2   # by the wall, and out at the stair's posts
    flights = [((x_out, 1012.0), (x_in, 1018.0), None), ((x_in, 1018.0), (x_out, 1024.0), (0.38, 0.72)),
               ((x_out, 1024.0), (x_in, 1030.0), None), ((x_in, 1030.0), (x_out, 1035.6), (0.62, 1.0))]
    for (x0, y0), (x1, y1), gone in flights:
        n = 12
        for k in range(n):
            t0, t1 = k / n, (k + 1) / n
            if gone and gone[0] <= t0 < gone[1]:
                continue
            xa, ya = x0 + (x1 - x0) * t0, y0 + (y1 - y0) * t0
            xb, yb = x0 + (x1 - x0) * t1, y0 + (y1 - y0) * t1
            ax.plot([xa, xb], [ya, yb], color=c, lw=5, alpha=a, zorder=zo, solid_capstyle="butt")          # the stringer
            ax.plot([xa, xb], [yb, yb], color=INK, lw=1, alpha=a, zorder=zo)                                # a tread
        ax.plot([x0, x1], [y0 + 1.1, y1 + 1.1], color=c, lw=1.5, alpha=a * 0.8, zorder=zo,
                ls=(0, (6, 3)) if gone else "-")                                                            # its handrail
    for y in (1018.0, 1024.0, 1030.0):                                                                      # the landings
        x = x_in if y != 1024.0 else x_out
        ax.add_patch(Rectangle((x - 0.9, y - 0.25), 1.8, 0.25, fc=c, ec=INK, lw=0.6, alpha=a, zorder=zo))
    for x, y0, y1 in ((x_out + 0.5, 1012.0, 1022.6), (x_out + 0.5, 1025.4, 1031.2), (x_in - 0.2, 1012.0, 1030.0)):   # its posts, one snapped
        ax.plot([x, x], [y0, y1], color=c, lw=3, alpha=a, zorder=zo)
    for x, y, tilt in ((-339.6, 1020.6, 68.0), (-338.2, 1019.2, -40.0), (-336.6, 1033.4, -72.0), (-337.6, 1031.9, 55.0)):  # hanging steps
        ax.add_patch(Polygon(box(x, y, 1.3, 0.16, tilt), fc=c, ec=INK, lw=0.6, alpha=a, zorder=zo))
    ax.add_patch(Polygon([(x_in - 0.4, 1036.4), (-340.6, 1036.4), (-340.1, 1036.1), (x_in - 0.4, 1036.1)], fc=c, ec=INK, lw=0.6,
                         alpha=a, zorder=zo))                                                              # the stub left at the top row
    for k, line in enumerate(("the spectators' old stairs up to", "the stands: BACKGROUND ONLY,", "broken, nothing on them is held")):
        ax.text(-334.4, 1027.0 - 1.15 * k, line, fontsize=9, color="#6A5238", va="top", style="italic")


def draw(ax):
    z = 0.5
    ax.add_patch(Polygon(FACE + TOP, fc=ROCK, ec=INK, lw=1.5, zorder=z))
    ax.add_patch(Rectangle((-360.0, 950.0), 48.0, 12.05, fc="#3A3050", ec=INK, zorder=z))  # a10's last ledge under the gate
    ax.text(-336.0, 955.5, "from a10, La Cresta de la Tormenta", fontsize=10, color=AIR, ha="center")
    ax.text(-312.6, 959.4, "the dead cable,\ndown to El Teleferico (a8)", fontsize=9, color=AIR, ha="right")
    station(ax, z)
    # the frogs' grotto, DX east
    for x0, y0, x1, y1 in ((-436.0, 1006.0, -418.0, 1018.5), (-424.3, 1017.5, -421.7, 1019.3), (-429.75, 1018.0, -429.4, 1021.2)):
        ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc=ROOM, ec="none", zorder=z + 0.1))
    for x0, w, h in ((-436.0, 4.0, 2.4), (-421.0, 3.0, 2.4), (-432.0, 11.0, 0.6)):  # the pool's banks and floor
        ax.add_patch(Rectangle((x0, 1006.0), w, h, fc="#E8D5A0", ec=INK, lw=0.6))
    ax.add_patch(Rectangle((-432.0, 1006.6), 11.0, 1.6, fc=WATER, ec=INK))
    for fx, fy in ((-435.0, 1008.85), (-427.5, 1008.55), (-420.0, 1008.85)):
        ax.add_patch(Circle((fx, fy), 0.5, fc="#6ABF4B", ec=INK))
    sl = [(-435.0, 1008.9), (-438.0, 1007.3), (-449.5, 999.7), (-452.2, 997.9)]
    ax.plot([q[0] for q in sl], [q[1] for q in sl], color=ROOM, lw=14, solid_capstyle="round", zorder=z + 0.1)
    arrow(ax, sl[-1], (-466.0, 951.0), c=DROP, lw=2.5, rad=-0.12, ls="--")
    ax.text(-456.0, 968.0, "the frogs' slide: out of the west\nface and on down the mountain\n(a ride, not a fall)", fontsize=10,
            color=AIR, ha="left")
    # the passengers' door on the east face (as built), and the stub of the entrance ramp that left it
    ax.add_patch(Polygon(box(-347.9, 982.2, 1.4, 0.4), fc=STONE, ec=INK, lw=0.6, alpha=0.7))
    ax.add_patch(Polygon(box(-348.75, 981.25, 0.3, 1.9), fc=STONE, ec=INK, lw=0.6, alpha=0.7))
    ax.add_patch(Polygon([(-343.4, 978.9), (-340.6, 979.5), (-340.2, 979.0), (-341.2, 979.1), (-341.0, 978.6), (-343.3, 978.4)], fc=PLANK, ec=INK))
    # ---- the gym's stilts, down to the steep east face (none under the broken bay, x -360 .. -356)
    under = 1011.2
    for x in (-369.5, -362.0, -353.5):
        ax.add_patch(Rectangle((x - 0.3, face_y(x) - 0.6), 0.6, under - face_y(x) + 0.6, fc=WOOD, ec=INK))
    ax.plot([-369.5, -362.0], [face_y(-369.5) + 0.5, under - 0.4], color=WOOD, lw=3)
    ax.plot([-369.5, -362.0], [under - 0.4, 1004.0], color=WOOD, lw=3)
    ax.plot([-353.5, -347.0], [1000.0, under], color=WOOD, lw=3.5)      # the rakers under the overhanging east end
    ax.plot([-353.5, -349.8], [1004.5, under], color=WOOD, lw=3)
    ax.plot([-353.5, -356.4], [994.0, face_y(-356.4) + 0.2], color=WOOD, lw=3)
    # ---- THE FALLEN SIGN: three letters of the stadium's sign, still on their chains, where the hung arches are built
    letters = [(-344.62, 984.3, "E", -7.0), (-349.25, 987.8, "S", 9.0), (-351.96, 991.2, "T", -5.0)]
    ax.plot([-343.4, -357.0], [986.9, 994.3], color=WOOD, lw=5, zorder=2)                     # the sign's beam, slanting off the face
    for x, y, ch, tilt in letters:
        for dx in (-0.6, 0.6):
            by = 986.9 + (994.3 - 986.9) * (x + dx + 343.4) / (-357.0 + 343.4)
            ax.plot([x + dx, x + dx], [y, by], color="#333", lw=1.2, zorder=2)
        ax.add_patch(Polygon(box(x, y - 0.75, 1.7, 1.5, tilt), fc="#C0392B", ec=INK, lw=1.2, zorder=3))
        ax.text(x, y - 0.8, ch, fontsize=13, color=GOLD, ha="center", va="center", weight="bold", rotation=tilt, zorder=4)
    for x, y, ch, tilt in ((-355.2, 990.3, "A", 64.0), (-358.3, 993.9, "D", -38.0)):          # two more of them lie on the face
        ax.add_patch(Polygon(box(x, y, 1.7, 1.5, tilt), fc="#8E3A2E", ec=INK, lw=1.0, zorder=3))
        ax.text(x, y, ch, fontsize=12, color="#D9B26A", ha="center", va="center", weight="bold", rotation=tilt, zorder=4)
    # ---- THE TURNSTILES, in the wreck of the entrance ramp: each on its piece of the ramp's deck, hung askew on chains
    # from what is left above; the ticket booth on what is left of the landing at the gym's east door
    px0, px1 = -344.5, -335.2
    stairs(ax)
    ax.add_patch(Polygon([(px0, 1011.6), (px1 + 0.5, 1011.6), (px1 + 0.9, 1011.9), (px1, 1012.0), (px0, 1012.0)], fc=FLOOR, ec=INK))
    ax.add_patch(Rectangle((-339.2, 1012.0), 3.0, 2.7, fc="#B8432E", ec=INK, zorder=3))        # the booth
    ax.add_patch(Rectangle((-338.8, 1013.0), 2.2, 1.0, fc="#2A2A30", ec=INK, zorder=3))
    ax.add_patch(Polygon([(-339.6, 1014.7), (-335.8, 1014.7), (-336.3, 1015.5), (-339.1, 1015.5)], fc=GOLD, ec=INK, zorder=3))
    ax.add_patch(Circle((-337.7, 1013.4), 0.42, fc="#6ABF4B", ec=INK, zorder=4))               # the frog who sells the tickets
    ax.plot([-341.2, -341.2], [1007.2, 1011.6], color="#B5651D", lw=4)                         # the ladder hanging from the landing
    for ry in (1007.6, 1008.4, 1009.2, 1010.0, 1010.8):
        ax.plot([-341.55, -340.85], [ry, ry], color="#B5651D", lw=2)
    t1 = turnstile(ax, -337.3, 989.0, -17.0, 1)
    t2 = turnstile(ax, -344.5, 995.6, 13.0, -1)
    t3 = turnstile(ax, -337.3, 1003.4, -8.0, 1)
    for (x0, y0), (x1, y1) in ((t3[0], (-339.4, 1011.6)), (t3[1], (-335.6, 1011.6)), (t2[0], (-346.6, under)), (t2[1], (-344.7, under)),
                               (t1[0], (t3[0][0] + 0.4, t3[0][1])), (t1[1], (t3[1][0] - 0.3, t3[1][1]))):
        ax.plot([x0, x1], [y0, y1], color="#333", lw=1.4, zorder=2)
    ax.plot([-343.2, -342.6], [under, 1004.6], color="#333", lw=1.4, zorder=2)                 # a chain that holds nothing now
    for x, y, tilt in ((-342.3, 1003.9, 71.0), (-340.6, 999.6, -58.0), (-345.9, 990.4, 38.0), (-334.2, 995.4, -80.0),
                       (-350.4, 984.9, 27.0), (-347.3, 983.4, -14.0)):                          # boards hanging, and fallen on the face
        ax.add_patch(Polygon(box(x, y, 1.9, 0.2, tilt), fc=PLANK, ec=INK, lw=0.7, zorder=2.5))
    # ---- the route up what is left
    way = [(-348.0, 980.5)] + [(x, y) for x, y, _c, _t in letters]
    for p0, p1 in zip(way, way[1:]):
        arrow(ax, p0, p1, rad=-0.3)
    arrow(ax, (-351.5, 991.8), (-339.0, 989.6), lw=3, rad=-0.3)
    for p0, p1, r in (((-338.0, 990.8), (-343.3, 994.9), 0.3), ((-343.6, 997.2), (-338.3, 1002.0), -0.3),
                      ((-338.3, 1005.0), (-341.0, 1008.0), 0.3)):
        arrow(ax, p0, p1, lw=2.5, rad=r)
    arrow(ax, (-341.2, 1012.4), (-345.2, 1012.6))
    # ---- the falls: all of them end on the open east face, and off the prow
    for p0, p1 in (((-358.0, 993.6), (-345.0, 981.6)), ((-392.0, 1016.6), (-374.0, 1011.2)), ((-341.0, 977.4), (-332.5, 970.8))):
        arrow(ax, p0, p1, c=DROP, lw=2.5, ls="--")
    # ---- the cable after the belt, from the stand's west rail down to the frogs' hole
    ax.plot([-412.4, -423.0], [1065.8, 1028.4], color="#333", lw=1.5)
    ax.add_patch(Rectangle((-413.3, 1064.3), 0.9, 0.14, fc=IRON, ec=INK))
    ax.add_patch(Rectangle((-424.8, 1019.2), 0.3, 9.6, fc="#B5651D", ec=INK, alpha=0.7))
    ax.plot([-424.65, -423.0], [1028.55, 1028.45], color="#B5651D", lw=3)
    arrow(ax, (-423.0, 1027.6), (-423.0, 1009.0), c=DROP, lw=2.5, ls="--")
    # ---- the names
    ax.text(-332.6, 988.6, "11.3  EL LETRERO CAIDO (the hung arches'\nplaces and flings): three letters of the\nstadium's sign, still on"
            " their chains", fontsize=10, color=INK, va="top")
    ax.text(-332.6, 994.2, "THE LONG FLING: 14 m east off the\nlast letter to the first turnstile (F3)", fontsize=10, color=INK,
            va="top", weight="bold")
    ax.text(-332.6, 1004.2, "11.4  LOS TORNIQUETES (for the prayer\nwheels): the stadium's turnstiles, in the\nwreck of its entrance"
            " ramp. Each hangs\naskew on its piece of the deck and still\nturns: it carries you up and throws you\nto the next. East,"
            " west, east.", fontsize=10, color=INK, va="top")
    ax.text(-334.2, 1018.4, "LA TAQUILLA: the ticket booth on what is\nleft of the landing at the gym's east door.\nThe last turnstile"
            " throws you to its ladder.\n(No gusts.)", fontsize=10, color=INK, va="top")
    ax.text(-391.0, 1004.5, "THE EAST FACE: steep and slick, open\nunder the gym. A fall through the broken\nbay, off the turnstiles, or"
            " off the bridge\nslides down it and off the prow to the\nballoon (a10). No chute now.", fontsize=10, color=AIR, va="top")
    ax.text(-449.0, 1031.5, "LOS BANOS DE LAS RANAS (moved east\nwith the tower): let go of the cable,\ndown the hole, into the hot spring",
            fontsize=10, color=INK, va="top")
    ax.text(-466.5, 1073.0, "THE WAY UP\n\n1  the gate, the gondola station's platform\n2  the machine hall: the breaker, the bull\n"
            "    wheel, the gears, the counterweights,\n    the service trolley\n3  the fallen sign's letters\n4  the long fling\n"
            "5  the turnstiles, the ticket booth\n6  the gym: weights, bags,\n    practice ring, rings\n7  the stadium: over the ring\n"
            "8  the broken rope bridge\n9  the trophy tower\n10  the announcer's perch: the bell\n11  the winners' stand: the belt\n"
            "then the cable, the frogs' spring,\nthe slide\n\nTHE PEAK IS 132 m WIDE AT ITS\nFOOT (it was 166).", fontsize=12, color=INK,
            va="top", bbox=dict(fc="#F7E7C6", ec=INK, pad=8))

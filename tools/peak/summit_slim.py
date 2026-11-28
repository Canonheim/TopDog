"""THE SLIM SUMMIT (Parker 11-28: "as a whole, the top of the summit is too wide. We are going to make the gym suspended
over the steep edge of the mountain on the right ... the spinning objects are over here to the right in blue. The trophy
tower and oasis come over to the right and the whole peak is slimmed and steeper overall as a result").

make_summit_gym_layout.py draws the gym and the tower where the first proposal had them; `slim` moves that whole group
DX east (shift()), and this file draws the mountain round it: the east face as built, the gym out over it on stilts,
the prayer wheels hung under the gym's east end, the tower and the frogs' spring pulled in beside it. A proposal."""
import json
import os
from matplotlib.patches import Rectangle, Polygon, Circle
from matplotlib.text import Annotation
from matplotlib.transforms import Affine2D

DX = 34.0   # how far east the gym, the bridge, the tower and the frogs' spring come
ROCK, INK, AIR, DROP, ROUTE = "#2A2140", "#1E1626", "#F3E3C4", "#C0392B", "#1F7A3A"
ROOM, WATER, WOOD, FLOOR, GOLD = "#D9C3A0", "#4A6A8A", "#8A5A2A", "#E8C58A", "#FFC93C"
KIND_C = {"stone": "#C9B79A", "wood": "#B5651D", "iron": "#555560", "wet": "#3A2616", "rock": "#E8D5A0", "hot": "#E86A2A",
          "paint": "#C0392B", "gill": "#C98A4B"}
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


def draw(ax):
    z = 0.5
    course = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "stages", "peak", "course", "a11.json")
    a = json.load(open(course, encoding="utf-8"))
    ax.add_patch(Polygon(FACE + TOP, fc=ROCK, ec=INK, lw=1.5, zorder=z))
    ax.add_patch(Rectangle((-360.0, 950.0), 48.0, 12.05, fc="#3A3050", ec=INK, zorder=z))  # a10's last ledge under the gate
    ax.text(-340.0, 956.0, "from a10, La Cresta de la Tormenta", fontsize=10, color=AIR, ha="center")
    # the rooms: the tea house and today's ladder as built, the frogs' grotto DX east
    for x0, y0, x1, y1 in ((-340.0, 964.0, -328.0, 968.2), (-362.0, 964.0, -339.5, 971.0), (-353.7, 970.5, -352.3, 982.4),
                           (-352.3, 980.3, -347.8, 982.4), (-436.0, 1006.0, -418.0, 1018.5), (-424.3, 1017.5, -421.7, 1019.3),
                           (-429.75, 1018.0, -429.4, 1021.2)):
        ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc=ROOM, ec="none", zorder=z + 0.1))
    ax.add_patch(Polygon([(-349.0, 980.3), (-347.8, 980.3), (-343.0, 978.55), (-343.0, 982.4), (-349.0, 982.4)], fc=ROOM,
                         ec="none", zorder=z + 0.1))
    for x0, w, h in ((-436.0, 4.0, 2.4), (-421.0, 3.0, 2.4), (-432.0, 11.0, 0.6)):  # the pool's banks and floor
        ax.add_patch(Rectangle((x0, 1006.0), w, h, fc=KIND_C["rock"], ec=INK, lw=0.6))
    ax.add_patch(Rectangle((-432.0, 1006.6), 11.0, 1.6, fc=WATER, ec=INK))
    for fx, fy in ((-435.0, 1008.85), (-427.5, 1008.55), (-420.0, 1008.85)):
        ax.add_patch(Circle((fx, fy), 0.5, fc="#6ABF4B", ec=INK))
    sl = [(-435.0, 1008.9), (-438.0, 1007.3), (-449.5, 999.7), (-452.2, 997.9)]
    ax.plot([q[0] for q in sl], [q[1] for q in sl], color=ROOM, lw=14, solid_capstyle="round", zorder=z + 0.1)
    ax.annotate("", xy=(-466.0, 951.0), xytext=sl[-1], arrowprops=dict(arrowstyle="-|>", color=DROP, lw=2.5, ls="--",
                                                                       connectionstyle="arc3,rad=-0.12"))
    ax.text(-456.0, 968.0, "the frogs' slide: out of the west\nface and on down the mountain\n(a ride, not a fall)", fontsize=10,
            color=AIR, ha="left")
    # what stands as built below the gym: the tea house, the ladder, the door, the three hung arches
    for sd in a["solids"]:
        if sd["kind"] == "blackice":
            continue
        cx = sum(q[0] for q in sd["pts"]) / len(sd["pts"])
        cy = sum(q[1] for q in sd["pts"]) / len(sd["pts"])
        if cx > -363.0 and cy < 994.6:
            ax.add_patch(Polygon(sd["pts"], fc=KIND_C.get(sd["kind"], "#999"), ec=INK, lw=0.6, alpha=0.6 if sd.get("ghost") else 1.0))
    ax.add_patch(Circle((-357.25, 965.65), 0.75, fc="#6ABF4B", ec=INK))  # the tea frog
    # ---- the gym's stilts, down to the steep east face (none under the broken bay, x -360 .. -356)
    under = 1011.2
    for x in (-369.5, -362.0, -353.5):
        ax.add_patch(Rectangle((x - 0.3, face_y(x) - 0.6), 0.6, under - face_y(x) + 0.6, fc=WOOD, ec=INK))
    ax.plot([-369.5, -362.0], [face_y(-369.5) + 0.5, under - 0.4], color=WOOD, lw=3)
    ax.plot([-369.5, -362.0], [under - 0.4, 1004.0], color=WOOD, lw=3)
    ax.plot([-353.5, -347.0], [1000.0, under], color=WOOD, lw=3.5)      # the rakers under the overhanging east end
    ax.plot([-353.5, -349.8], [1004.5, under], color=WOOD, lw=3)
    ax.plot([-353.5, -356.4], [994.0, face_y(-356.4) + 0.2], color=WOOD, lw=3)
    # ---- the porch at the gym's east door, and the hanging frame under it with the prayer wheels
    px0, px1 = -344.5, -335.6
    ax.add_patch(Rectangle((px0, 1011.6), px1 - px0, 0.4, fc=FLOOR, ec=INK))
    for rx in (px1 - 0.15, px1 - 3.0):
        ax.plot([rx, rx], [1012.0, 1013.2], color=INK, lw=2)
    ax.plot([px1 - 3.0, px1 - 0.15], [1013.2, 1013.2], color=INK, lw=2.5)
    ax.plot([-341.2, -341.2], [1007.2, 1011.6], color="#B5651D", lw=4)   # the ladder hanging from the porch
    for ry in (1007.6, 1008.4, 1009.2, 1010.0, 1010.8):
        ax.plot([-341.55, -340.85], [ry, ry], color="#B5651D", lw=2)
    hubs = [(-337.3, 989.0, 1), (-344.5, 995.6, -1), (-337.3, 1003.4, 1)]  # x, y, which way it turns (1 = its east side rising)
    ax.add_patch(Rectangle((-344.5 - 0.22, 995.6), 0.44, under - 995.6, fc=WOOD, ec=INK))     # the west hanger, off the gym's corner
    ax.add_patch(Rectangle((-337.3 - 0.22, 987.4), 0.44, 1011.6 - 987.4, fc=WOOD, ec=INK))    # the east hanger, off the porch
    spokes = next(m for m in a["movers"] if m["id"] == "molino_1")["shapes"]
    for hx, hy, turn in hubs:
        for sh in spokes:
            ax.add_patch(Polygon([(hx + q[0], hy + q[1]) for q in sh["pts"]], fc=KIND_C["wood"], ec=INK, lw=0.8, zorder=3))
        ax.add_patch(Circle((hx, hy), 1.55, fc="none", ec="#B5651D", lw=1.2, ls=":", zorder=3))
        ax.annotate("", xy=(hx + 1.9 * turn, hy + 1.0), xytext=(hx + 1.9 * turn, hy - 1.0),
                    arrowprops=dict(arrowstyle="-|>", color="#B5651D", lw=1.5, connectionstyle="arc3,rad=%.2f" % (0.5 * turn)))
    # ---- the route up the face
    arches = [(-344.62, 984.3), (-349.25, 987.8), (-351.96, 991.2)]
    way = [(-348.0, 980.5)] + arches
    for p0, p1 in zip(way, way[1:]):
        ax.annotate("", xy=p1, xytext=p0, arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2, connectionstyle="arc3,rad=-0.3"))
    ax.annotate("", xy=(-338.9, 989.4), xytext=(-351.5, 991.6),
                arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=3, connectionstyle="arc3,rad=-0.3"))
    for p0, p1, r in (((-338.0, 990.6), (-343.4, 994.8), 0.3), ((-343.6, 997.0), (-338.2, 1002.0), -0.3),
                      ((-338.2, 1004.8), (-341.0, 1008.0), 0.3)):
        ax.annotate("", xy=p1, xytext=p0, arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2.5, connectionstyle="arc3,rad=%.1f" % r))
    ax.annotate("", xy=(-345.2, 1012.6), xytext=(-341.2, 1012.3), arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2))
    # ---- the falls: all of them end on the open east face, and off the prow
    for p0, p1 in (((-358.0, 993.6), (-344.0, 980.8)), ((-392.0, 1016.6), (-374.0, 1011.2)), ((-341.0, 977.4), (-332.5, 970.8))):
        ax.annotate("", xy=p1, xytext=p0, arrowprops=dict(arrowstyle="-|>", color=DROP, lw=2.5, ls="--"))
    # ---- the cable after the belt, from the stand's west rail down to the frogs' hole
    ax.plot([-412.4, -423.0], [1065.8, 1028.4], color="#333", lw=1.5)
    ax.add_patch(Rectangle((-413.3, 1064.3), 0.9, 0.14, fc="#555560", ec=INK))
    ax.add_patch(Rectangle((-424.8, 1019.2), 0.3, 9.6, fc=KIND_C["wood"], ec=INK, alpha=0.7))
    ax.plot([-424.65, -423.0], [1028.55, 1028.45], color=KIND_C["wood"], lw=3)
    ax.annotate("", xy=(-423.0, 1009.0), xytext=(-423.0, 1027.6), arrowprops=dict(arrowstyle="-|>", color=DROP, lw=2.5, ls="--"))
    # ---- the names
    ax.text(-359.0, 960.2, "11.1 LA CASA DE TE (as built): in at the gate, the frog's kitchen", fontsize=10, color=AIR)
    ax.text(-336.0, 978.6, "11.2 LA ESCALERA DE LOS MONJES\n(as built today): the ladder up to\nthe door on the east face", fontsize=10,
            color=INK, va="top")
    ax.text(-342.0, 985.2, "11.3 EL CLAUSTRO COLGANTE (as built):\nthe three hung arches", fontsize=10, color=INK, va="top")
    ax.text(-334.0, 992.6, "THE LONG FLING (new): 14 m east off the\nthird arch to the first wheel (F3)", fontsize=10, color=INK,
            va="top", weight="bold")
    ax.text(-334.0, 1000.6, "LOS MOLINOS DE ORACION (moved):\nthe three prayer wheels on a frame\nhung under the gym's east end. Each\n"
            "carries you up and throws you to\nthe next: east, west, east.", fontsize=10, color=INK, va="top")
    ax.text(-334.6, 1010.4, "the porch at the gym's east door\n(new, for the terraces): the last\nwheel throws you to its ladder",
            fontsize=10, color=INK, va="top")
    ax.text(-391.0, 1004.5, "THE EAST FACE: steep and slick, open\nunder the gym. A fall through the broken\nbay, off the wheels, or off the"
            " bridge\nslides down it and off the prow to the\nballoon (a10). No chute now.", fontsize=10, color=AIR, va="top")
    ax.text(-449.0, 1031.5, "LOS BANOS DE LAS RANAS (moved east\nwith the tower): let go of the cable,\ndown the hole, into the hot spring",
            fontsize=10, color=INK, va="top")
    ax.text(-466.5, 1073.0, "THE WAY UP\n\n1  the gate and the tea house\n2  the ladder\n3  the hung arches\n4  the long fling\n"
            "5  the prayer wheels, the porch\n6  the gym: weights, bags,\n    practice ring, rings\n7  the stadium: over the ring\n"
            "8  the broken rope bridge\n9  the trophy tower\n10  the announcer's perch: the bell\n11  the winners' stand: the belt\n"
            "then the cable, the frogs' spring,\nthe slide\n\nTHE PEAK IS 132 m WIDE AT ITS\nFOOT (it was 166): the gym,\nthe tower and the "
            "spring are\n34 m east of the first drawing.", fontsize=12, color=INK, va="top", bbox=dict(fc="#F7E7C6", ec=INK, pad=8))

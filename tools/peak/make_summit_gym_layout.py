"""THE SUMMIT'S GYM AND TROPHY TOWER: the layout drawing (Parker 11-28: the library "is bad"; the gym replaces it, the
bell tower becomes the champions' trophy hall, cups and medals falling down its shaft, the announcer's perch
and the ring bell at its top, the belt above). A proposal, in the course's
own metres; nothing here is built.
  python tools/peak/make_summit_gym_layout.py  ->  docs/peak/playtest/design/summit_gym/GYM_TOWER_LAYOUT.png"""
import json
import os
import sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Polygon, Circle

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "peak", "playtest", "design",
                   "summit_gym", "GYM_TOWER_LAYOUT.png")
ROCK, WALL, FLOOR, ROT, AIR, INK = "#2A2140", "#6B4A3A", "#E8C58A", "#C8553A", "#F3E3C4", "#1E1626"
GOLD, SAFE, BOOK, ROUTE, DROP = "#FFC93C", "#7FD0A0", "#B0352E", "#1F7A3A", "#C0392B"
# `whole`: the whole summit, the gate to the frogs' slide, the proposal set into the summit as it is built now
# (SUMMIT_WHOLE.png). Everything outside the gym and the tower is drawn from the course file itself.
WHOLE = "whole" in sys.argv
# `slim`: the slimmer, steeper summit (summit_slim.py): this file's gym and tower moved east as one, the mountain redrawn
# round them (SUMMIT_SLIM.png).
SLIM = "slim" in sys.argv
if WHOLE:
    OUT = os.path.join(os.path.dirname(OUT), "SUMMIT_WHOLE.png")
if SLIM:
    OUT = os.path.join(os.path.dirname(OUT), "SUMMIT_SLIM.png")
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import summit_slim
fig, ax = plt.subplots(figsize=(41, 27) if WHOLE else (36, 28) if SLIM else (22, 14), dpi=100 if WHOLE or SLIM else 110)


def made():
    """Everything drawn so far."""
    return set(ax.patches) | set(ax.lines) | set(ax.texts)


ax.set_facecolor("#F0B56A")
ROOM, WATER = "#D9C3A0", "#4A6A8A"
KIND_C = {"stone": "#C9B79A", "wood": "#B5651D", "iron": "#555560", "wet": "#3A2616", "rock": "#E8D5A0", "hot": "#E86A2A",
          "paint": "#C0392B", "gill": "#C98A4B"}


def draw_rest():
    course = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "stages", "peak", "course", "a11.json")
    a = json.load(open(course, encoding="utf-8"))
    # the mountain as it would be: the east face and the west shoulder as built, the proposal's bowl between
    ax.add_patch(Polygon([(-330.0, 968.6), (-338.0, 974.5), (-346.0, 981.0), (-354.0, 988.5), (-361.0, 996.5), (-367.0, 1005.0),
                          (-372.0, 1012.0), (-374.2, 1012.0), (-376.0, 1008.5), (-390.0, 1003.6), (-390.0, 1002.0),
                          (-394.0, 1002.6), (-394.0, 1004.2), (-414.0, 1007.0), (-419.4, 1012.6), (-421.6, 1016.4),
                          (-427.0, 1017.5), (-434.8, 1021.2), (-445.2, 1021.6), (-455.7, 1019.2), (-458.3, 1019.2),
                          (-468.0, 1023.0), (-478.0, 1010.0), (-488.0, 986.0), (-496.0, 962.0), (-498.0, 957.0),
                          (-494.0, 957.0), (-494.0, 962.05), (-330.0, 962.05)], fc=ROCK, ec=INK, lw=1.5))
    ax.add_patch(Rectangle((-360.0, 950.0), 40.0, 12.05, fc="#3A3050", ec=INK))  # a10's last ledge under the gate
    ax.text(-340.0, 956.0, "from a10, La Cresta de la Tormenta", fontsize=10, color=AIR, ha="center")
    # the rooms cut in it
    for x0, y0, x1, y1 in ((-340.0, 964.0, -328.0, 968.2), (-362.0, 964.0, -339.5, 971.0), (-353.7, 970.5, -352.3, 982.4),
                           (-352.3, 980.3, -347.8, 982.4), (-470.0, 1006.0, -452.0, 1018.5), (-458.3, 1017.5, -455.7, 1019.3),
                           (-463.75, 1018.0, -463.4, 1021.4)):
        ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc=ROOM, ec="none"))
    ax.add_patch(Polygon([(-349.0, 980.3), (-347.8, 980.3), (-343.0, 978.55), (-343.0, 982.4), (-349.0, 982.4)], fc=ROOM, ec="none"))
    ax.add_patch(Rectangle((-466.0, 1006.6), 11.0, 1.6, fc=WATER, ec=INK))  # the frogs' pool
    sl = [(-469.0, 1008.9), (-472.0, 1007.3), (-483.5, 999.7), (-486.2, 997.9), (-494.5, 975.0), (-497.0, 960.0), (-500.0, 951.0)]
    ax.plot([q[0] for q in sl[:4]], [q[1] for q in sl[:4]], color=ROOM, lw=14, solid_capstyle="round")
    ax.annotate("", xy=sl[-1], xytext=sl[3], arrowprops=dict(arrowstyle="-|>", color=DROP, lw=2.5, ls="--",
                                                              connectionstyle="arc3,rad=-0.12"))
    ax.text(-489.0, 968.0, "the frogs' slide: out of the west\nface and on down the mountain\n(a ride, not a fall)", fontsize=10,
            color=AIR, ha="left")
    # what stands as built, outside the gym's and the tower's ground
    gone = ((-414.5, 1010.5, -372.6, 1046.0), (-447.0, 1020.3, -430.5, 1073.0))
    for sd in a["solids"]:
        if sd["kind"] == "blackice":
            continue
        cx = sum(q[0] for q in sd["pts"]) / len(sd["pts"])
        cy = sum(q[1] for q in sd["pts"]) / len(sd["pts"])
        if any(g[0] <= cx <= g[2] and g[1] <= cy <= g[3] for g in gone) or cy > 1026.0 and cx < -447.0:
            continue
        ax.add_patch(Polygon(sd["pts"], fc=KIND_C.get(sd["kind"], "#999"), ec=INK, lw=0.6, alpha=0.6 if sd.get("ghost") else 1.0))
    for m in a["movers"]:
        if str(m["id"]).startswith("molino"):
            for sh in m["shapes"]:
                ax.add_patch(Polygon([(m["at"][0] + q[0], m["at"][1] + q[1]) for q in sh["pts"]], fc=KIND_C["wood"], ec=INK, lw=0.8))
            ax.add_patch(Circle(m["at"], 1.55, fc="none", ec="#B5651D", lw=1, ls=":"))
    for r in a["ropes"]:
        if "to" in r and not any(g[0] <= r["at"][0] <= g[2] and g[1] <= r["at"][1] <= g[3] for g in gone):
            ax.plot([r["at"][0], r["to"][0]], [r["at"][1], r["to"][1]], color="#C0392B", lw=2)
    for d in a["decos"]:
        if d["model"] == "frog_sit":
            ax.add_patch(Circle((d["at"][0], d["at"][1] + 0.45), 0.5 * d["scale"] / 1.6, fc="#6ABF4B", ec=INK))
    # the cable after the belt, whole: from the stand's west rail down to the hole
    ax.plot([-446.4, -457.0], [1065.8, 1028.4], color="#333", lw=1.5)
    ax.add_patch(Rectangle((-447.3, 1064.3), 0.9, 0.14, fc="#555560", ec=INK))
    ax.add_patch(Rectangle((-458.8, 1019.2), 0.3, 9.6, fc=KIND_C["wood"], ec=INK, alpha=0.7))
    ax.plot([-458.65, -457.0], [1028.55, 1028.45], color=KIND_C["wood"], lw=3)
    ax.annotate("", xy=(-457.0, 1009.0), xytext=(-457.0, 1027.6), arrowprops=dict(arrowstyle="-|>", color=DROP, lw=2.5, ls="--"))
    # the names
    for cid, x, y, t in (("11.1", -359.0, 960.2, "11.1 LA CASA DE TE (as built): in at the gate, the frog's kitchen"),
                         ("11.2", -336.0, 977.6, "11.2 LA ESCALERA DE LOS MONJES\n(as built today): the ladder up\nto the door on the east face"),
                         ("11.3", -339.0, 987.5, "11.3 EL CLAUSTRO COLGANTE (as built):\nthree hung arches, fling to fling"),
                         ("11.4", -352.5, 1001.5, "11.4 LOS MOLINOS DE ORACION (as built):\nthree prayer wheels carry you up\nand throw you on"),
                         ("11.5", -361.0, 1013.5, "11.5 LAS TERRAZAS (as built): two lips in\nthe gusts, the banner line, then the\ngangway to the gym's door (new)"),
                         ("11.11", -482.0, 1027.5, "LOS BANOS DE LAS RANAS (as built, the\nshoulder reshaped today): let go of the\ncable, down the hole, into the hot spring")):
        ax.text(x, y, t, fontsize=10, color=AIR if cid == "11.1" else INK)
    ax.text(-350.0, 1040.0, "THE WAY UP\n\n1  the gate and the tea house\n2  the ladder\n3  the hung arches\n4  the prayer wheels\n"
            "5  the terraces, the gangway\n6  the gym: weights, bags, practice ring, rings\n7  the stadium: over the ring\n"
            "8  the broken rope bridge\n9  the trophy tower\n10  the announcer's perch: the bell\n11  the winners' stand: the belt\n"
            "then the cable, the frogs' spring, the slide\n\nA miss outside slides down the east face to\nthe balloon (a10); a fall "
            "in or under the gym\nrides the chute out to it.", fontsize=12, color=INK, va="top",
            bbox=dict(fc="#F7E7C6", ec=INK, pad=8))


if WHOLE:
    draw_rest()
_m0 = made()
# the mountain under it all, with the cleft
# (THE GYM STANDS FREE, Parker 11-28: "still built into the mountain, I want it to be it's own standing structure like
# the bell tower": the rock stops at its footing, a shelf at 1012 from the east face to the cleft's rim; sky both sides.)
# ON STILTS (Parker 11-28: "make the gym on wooden stilts so the whole thing is suspended over the mountain"): the rock
# falls away under it, from the cleft's rim down east; the hall stands 3 to 8 m over it on timber legs, and a plank
# gangway comes in from the last crag of the east face to its door.
# (Parker 11-28: the crag between the cleft and the hall "does not need to be here": gone, so the chute runs open on
# the rock from the cleft down under the hall, and a miss off the leap drops straight into it.)
# A BOWL UNDER IT (Parker: "there is more area under it to fall into the slide below"): the rock under the hall is one
# wide funnel, falling from the cleft's rim and from the east crag to the chute's open mouth under the broken bay, so
# a fall anywhere under or beside the hall slides into the chute.
def ground(x):
    if x <= -394.0:
        return 1004.2 + (-394.0 - x) * (1007.0 - 1004.2) / 20.0
    if x >= -390.0:
        return 1003.6 + (x + 390.0) * (1008.5 - 1003.6) / 14.0
    return 1003.9
if not WHOLE:  # (the whole summit's own outline is draw_rest's)
    ax.add_patch(Polygon([(-367, 1005), (-372, 1012), (-374.2, 1012), (-376, 1008.5), (-390, 1003.6), (-390, 1002.0),
                          (-394, 1002.6), (-394, 1004.2), (-414, 1007.0), (-419.4, 1012.6), (-421.6, 1016.4), (-427, 1017.5),
                          (-434.8, 1021.2), (-445.2, 1021.6), (-455.7, 1019.2), (-455.7, 996), (-366, 996)],
                         fc=ROCK, ec=INK, lw=1.5))
for xa, ya, xb, yb in ((-411, 1007.6, -396, 1005.6), (-378, 1008.8, -388.5, 1005.1)):
    ax.annotate("", xy=(xb, yb), xytext=(xa, ya), arrowprops=dict(arrowstyle="-|>", color=DROP, lw=2.5, ls="--"))
LEGS = [-405.6, -399.0, -395.2, -388.8, -384.0, -378.0]
for x in LEGS:
    ax.add_patch(Rectangle((x - 0.3, ground(x) - 0.6), 0.6, 1011.2 - ground(x) + 0.6, fc="#8A5A2A", ec=INK))
for xa, xb in zip(LEGS, LEGS[1:]):
    if (xa, xb) == (-395.2, -388.8):
        continue  # (no brace across the bay's drop)
    ax.plot([xa, xb], [ground(xa) + 0.4, 1010.8], color="#8A5A2A", lw=3)
    ax.plot([xa, xb], [1010.8, ground(xb) + 0.4], color="#8A5A2A", lw=3)
ax.add_patch(Rectangle((-378.5, 1011.6), 4.6, 0.3, fc=FLOOR, ec=INK))  # the gangway from the crag to the door
ax.text(-376.2, 1012.6, "gangway", fontsize=8, color=INK, ha="center")
ax.text(-407.5, 1002.6, "ON STILTS over a bowl of slick rock:", fontsize=10, color=AIR, ha="center")
ax.text(-407.5, 1001.4, "a fall anywhere under the hall slides into the chute", fontsize=10, color=AIR, ha="center")
# the chute under the gym, out to the east face
ch = [(-421, 1017), (-420, 1014), (-414, 1008), (-400, 1004.6), (-385, 999.4), (-372, 994.6), (-364, 993.4), (-357.5, 993.4)]
ax.plot([p[0] for p in ch], [p[1] for p in ch], color=AIR, lw=16, solid_capstyle="round")
ax.text(-402.0, 997.6, "THE CHUTE (as now): out of the east face,\nover the arches, to the balloon", color=AIR,
        fontsize=10, ha="left", va="top")

_m1 = made()
# ---------------------------------------------------------------- the gym
GX0, GX1 = -405.0, -378.5
FLOORS = [1012.0, 1017.0, 1022.0, 1027.0]
ROOF = 1032.0
PIT = (-394.0, -390.0)   # the broken bay, one above another on every floor
ax.add_patch(Rectangle((GX0, 1011), GX1 - GX0, ROOF - 1011, fc=AIR, ec="none"))
ax.add_patch(Rectangle((GX0 - 1.2, 1011), 1.2, ROOF - 1011, fc=WALL, ec=INK))            # west wall
ax.add_patch(Rectangle((GX1, 1014.6), 1.2, ROOF - 1014.6, fc=WALL, ec=INK))
ax.add_patch(Rectangle((GX0 - 1.8, 1011.2), GX1 - GX0 + 3.6, 0.8, fc=WALL, ec=INK))  # its footing on the shelf             # east wall, over the door
pass
for y in FLOORS[:3]:
    for x0, x1 in ((GX0, PIT[0] - 2.0), (PIT[1] + 2.0, GX1)):
        ax.add_patch(Rectangle((x0, y - 0.5), x1 - x0, 0.5, fc=FLOOR, ec=INK))
    for x0 in (PIT[0] - 2.0, PIT[1]):  # the rotten boards beside the bay: they go 3 s after you land
        ax.add_patch(Rectangle((x0, y - 0.35), 2.0, 0.35, fc=ROT, ec=INK, hatch="//"))
# THE FOURTH FLOOR IS GONE (Parker 11-28: "remove the 2 indicated floors ... The floor there should still be indicated
# in the background so it looks like it just completely broke"): both halves of it broke away, so the third floor's
# room is 10 m tall. What is left is drawn BEHIND the climb, never held: its line on the back wall, the snapped joist
# ends in the side walls, a few boards hanging.
F4 = FLOORS[3]
ax.add_patch(Rectangle((GX0, F4 - 0.5), GX1 - GX0, 0.5, fc=FLOOR, ec=INK, alpha=0.22, ls="--"))
for xa, xb, tip in ((GX0, GX0 + 2.6, 1),):  # the snapped end in the west wall (none by the ladder: Parker, "just the ladder is enough")
    pts = [(xa, F4), (xb, F4), (xb + 0.5 * tip, F4 - 0.25), (xb - 0.2 * tip, F4 - 0.5), (xa, F4 - 0.5)] if tip > 0 else \
        [(xb, F4), (xa, F4), (xa - 0.5, F4 - 0.25), (xa + 0.2, F4 - 0.5), (xb, F4 - 0.5)]
    ax.add_patch(Polygon(pts, fc=FLOOR, ec=INK, alpha=0.55))
for x, a in ((-401.6, -62), (-397.2, -80)):  # boards hanging from what is left
    ax.add_patch(Rectangle((x, F4 - 0.5), 1.5, 0.16, fc=FLOOR, ec=INK, alpha=0.55, angle=a))
ax.text(-391.75, F4 + 0.25, "the fourth floor, broken away: only its line on the back wall is left", fontsize=8.5,
        ha="center", color="#7A6A55", style="italic")
ax.add_patch(Rectangle((GX0 - 1.2, ROOF - 0.6), GX1 - GX0 + 2.4, 0.6, fc=FLOOR, ec=INK))  # the roof: the court
ax.add_patch(Rectangle((-381.2, ROOF - 0.6), 1.6, 0.6, fc=AIR, ec=INK))                    # its hatch, into the tunnel
ax.annotate("", xy=(-392, 1005.2), xytext=(-392, 1030.5), arrowprops=dict(arrowstyle="-|>", color=DROP, lw=3, ls="--"))
ax.text(-391.6, 1009.3, "THE BROKEN BAY\nfall through every\nfloor into the chute", color=DROP, fontsize=10,
        weight="bold")
# floor 1: the weights
for x in (-400.5, -398.5):
    ax.add_patch(Rectangle((x - 0.6, 1012), 1.2, 0.9, fc="#3A3A44", ec=INK))
ax.plot([-396, -388], [1015.2, 1015.2], color="#3A3A44", lw=5)  # the barbell across the bay
for x in (-396, -388):
    ax.add_patch(Circle((x, 1015.2), 0.7, fc="#3A3A44", ec=INK))
ax.plot([-403.2, -403.2], [1012.3, 1017.6], color="#8A6A3A", lw=4)  # the climbing rope, west
ax.text(-386.5, 1013.0, "1 LAS PESAS: in at the door, hand over\nhand along the bar over the bay,\nup the climbing"
        " rope at the west wall", fontsize=9, color=INK)
# floor 2: the heavy bags
for x in (-399, -392, -385):
    ax.plot([x, x], [1021.4, 1019.6], color="#555", lw=1.5)
    ax.add_patch(Rectangle((x - 0.45, 1017.8), 0.9, 1.9, fc="#A0522D", ec=INK))
ax.text(-404.4, 1019.9, "2 LOS COSTALES: three heavy bags on\nchains; swing east, bag to bag", fontsize=9, color=INK)
ax.plot([-380.2, -380.2], [1017.3, 1022.6], color="#B5651D", lw=4)  # ladder east
# floor 3: over the bay on the one joist left, to the practice ring on the WEST side: the launch pad
ax.plot([PIT[0] - 2.0, PIT[1] + 2.0], [1021.8, 1021.8], color="#6B4A2A", lw=3)   # the joist across the bay
PAD = (-403.6, -397.0)
ax.add_patch(Rectangle((PAD[0], 1022.0), PAD[1] - PAD[0], 0.5, fc="#C0392B", ec=INK))
ax.plot([PAD[0], (PAD[0] + PAD[1]) / 2, PAD[1]], [1022.5, 1022.1, 1022.5], color="#F5F0E0", lw=4)  # the sagging canvas
ax.annotate("", xy=(PAD[0] + 0.6, 1022.7), xytext=(-381.5, 1022.4),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2))
RINGS = (-399.5, -394.5, -389.5, -384.5)
RING_Y = 1028.6
ax.annotate("", xy=(RINGS[0] - 0.2, RING_Y - 0.6), xytext=(-400.6, 1022.7),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=3))
# THE RINGS ARE FIXED (Parker 11-28: "The hanging rings should not be on ropes"): each an iron ring on a rigid
# bracket bolted down from the roof's beam. They do not swing.
for x in RINGS:
    ax.add_patch(Rectangle((x - 0.14, RING_Y + 0.42), 0.28, ROOF - 0.6 - RING_Y - 0.42, fc="#4A4A55", ec=INK))
    ax.plot([x - 0.7, x, x + 0.7], [ROOF - 0.6, ROOF - 1.5, ROOF - 0.6], color="#4A4A55", lw=2.5)
    ax.add_patch(Circle((x, RING_Y), 0.42, fc="none", ec=GOLD, lw=3.5))
for xa, xb in zip(RINGS, RINGS[1:]):
    ax.annotate("", xy=(xb - 0.5, RING_Y - 0.2), xytext=(xa + 0.5, RING_Y - 0.2),
                arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2, connectionstyle="arc3,rad=0.3"))
ax.annotate("", xy=(-380.8, RING_Y + 0.2), xytext=(RINGS[-1] + 0.5, RING_Y - 0.2),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2, connectionstyle="arc3,rad=0.3"))
ax.plot([-380.4, -380.4], [RING_Y - 1.2, 1032.3], color="#B5651D", lw=4)        # the ladder, hanging from the hatch
for ry in (1027.8, 1028.6, 1029.4, 1030.2, 1031.0):
    ax.plot([-380.75, -380.05], [ry, ry], color="#B5651D", lw=2)
ax.text(-389.0, 1025.4, "3 EL RING DE PRACTICA y LAS ARGOLLAS", fontsize=9, color=INK, weight="bold")
ax.text(-389.0, 1024.4, "over the bay on the last joist to the practice", fontsize=9, color=INK)
ax.text(-389.0, 1023.5, "ring; its canvas launches you 6 m up to the", fontsize=9, color=INK)
ax.text(-389.0, 1022.6, "first ring", fontsize=9, color=INK)
ax.text(-398.3, 1030.4, "fixed iron rings: ring to ring east (F2), to the hanging ladder", fontsize=9, color=INK)
# THE TOP IS A STADIUM (Parker 11-28: "make the top of the gym more of a stadium with the ring, right now it seems a
# little non sensical with the ring on the roof"). The hall's walls carry on up past the fourth floor into an open-air
# arena: the ring in the middle of its floor, tiered stands rising to the walls each side, floodlight masts at the
# corners, the old champions' banners, an entrance arch. Up the ladder from floor 4 into the fighters' tunnel under
# the east stands, out of its mouth to the ring, over the ring, and out by the west tunnel under the west stands onto
# the rope bridge.
STAND = "#7A5A44"
RX0, RX1 = -396.75, -386.75   # the ring, in the middle of the arena (gym middle -391.75)
ax.add_patch(Rectangle((RX0 - 0.6, ROOF), RX1 - RX0 + 1.2, 0.5, fc="#5A3A2A", ec=INK))   # its apron
ax.add_patch(Rectangle((RX0, ROOF + 0.5), RX1 - RX0, 0.4, fc="#C0392B", ec=INK))          # the canvas
for x in (RX0, RX1):
    ax.add_patch(Rectangle((x - 0.25, ROOF + 0.5), 0.5, 3.2, fc="#EEE", ec=INK))
for y in (ROOF + 1.6, ROOF + 2.4, ROOF + 3.2):
    ax.plot([RX0, RX1], [y, y], color="#C0392B", lw=1.5)
# the stands: four rows each side, 1.1 m up and 1.6 m back a row, to the walls
for side in (-1, 1):
    for k in range(4):
        if side < 0:
            x0, x1 = GX0, RX0 - 1.2 - 1.6 * k
            x0 = GX0
            w = (RX0 - 1.2 - GX0) - 1.6 * k
            ax.add_patch(Rectangle((GX0, ROOF + 1.1 * k), w, 1.1, fc=STAND, ec=INK))
        else:
            xs = RX1 + 1.2 + 1.6 * k
            ax.add_patch(Rectangle((xs, ROOF + 1.1 * k), GX1 - xs, 1.1, fc=STAND, ec=INK))
# the fighters' tunnel under the east stands, from the ladder's hatch to its mouth at the ring
ax.add_patch(Rectangle((RX1 + 1.2, ROOF), GX1 - (RX1 + 1.2) - 0.1, 1.9, fc="#3A2A20", ec=INK))
ax.add_patch(Polygon([(RX1 + 1.2, ROOF), (RX1 + 1.2, ROOF + 1.9), (RX1 + 2.2, ROOF + 1.9)], fc=AIR, ec=INK))
ax.text(-381.8, ROOF + 0.7, "the fighters' tunnel", fontsize=7.5, color=AIR, ha="center")
# the west tunnel under the west stands: out of the arena through the west gate, onto the bridge
ax.add_patch(Rectangle((GX0 - 1.2, ROOF), RX0 - 1.2 - GX0 + 1.2, 1.9, fc="#3A2A20", ec=INK))
ax.add_patch(Polygon([(RX0 - 1.2, ROOF), (RX0 - 1.2, ROOF + 1.9), (RX0 - 2.2, ROOF + 1.9)], fc=AIR, ec=INK))
ax.text(-401.6, ROOF + 0.7, "the west gate", fontsize=7.5, color=AIR, ha="center")
# the walls carried up to the top row (the west one over its gate), the entrance arch over the east tunnel's end
ax.add_patch(Rectangle((GX0 - 1.2, ROOF + 1.9), 1.2, 3.0, fc=WALL, ec=INK))
ax.add_patch(Rectangle((GX1, ROOF), 1.2, 4.9, fc=WALL, ec=INK))
ax.add_patch(Polygon([(GX1 - 0.4, ROOF + 4.9), (GX1 + 1.6, ROOF + 4.9), (GX1 + 0.6, ROOF + 6.4)], fc=GOLD, ec=INK))
# a floodlight mast at each corner
for mx in (GX1 + 0.35, GX0 - 0.65):
    ax.add_patch(Rectangle((mx, ROOF + 4.9), 0.3, 6.5, fc="#4A4A55", ec=INK))
    ax.add_patch(Rectangle((mx - 1.15, ROOF + 11.0), 2.6, 0.9, fc="#F5E6A0", ec=INK))
# the old champions' banners on the walls
for x in (GX0 - 0.6, GX1 + 0.6):
    ax.add_patch(Polygon([(x - 0.7, ROOF + 4.6), (x + 0.7, ROOF + 4.6), (x + 0.7, ROOF + 2.4), (x, ROOF + 1.8),
                          (x - 0.7, ROOF + 2.4)], fc="#C0392B", ec=INK))
# the route through the top
ax.annotate("", xy=(RX1 + 0.6, ROOF + 1.0), xytext=(-380.4, ROOF + 0.9),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2))
ax.annotate("", xy=(GX0 - 1.4, ROOF + 0.9), xytext=(RX0 - 0.4, ROOF + 1.1),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2))
ax.text(-391.75, ROOF + 6.2, "EL ESTADIO: the ring on the arena floor, the stands rising each side", fontsize=10,
        ha="center", color=INK, weight="bold")
ax.text(-391.75, ROOF + 5.2, "out of the fighters' tunnel, over the ring, out by the west gate onto the bridge",
        fontsize=9, ha="center", color=INK)
# THE BROKEN ROPE BRIDGE (Parker 11-28: "Lets make this area a broken rope bridge that you have to fling over. And
# instead of a window, that is the main door. The rope you grab is the broken rope bridge rope"). It ran from the
# stadium's west gate to the tower's main door, 29 m, and snapped. The gym's end still stands out 8 m on its two
# posts, sagging to its broken last plank; the tower's end hangs straight down from the door's sill, planks and all.
# Run out the stub, fling 20 m west and 2.7 m down to the hanging end, and climb its planks up to the door.
ROPE_C, PLANK = "#8A6A3A", "#C9A46A"
B0 = (GX0 - 1.2, ROOF)            # the gate's sill
B1 = (-414.2, ROOF - 1.0)         # the stub's broken end
DOOR = (-435.0, 1031.0)           # the door's sill (the shaft's floor)
for dy in (0.0, 1.3):  # the deck rope and the hand rope of the stub
    ax.plot([B0[0], B1[0]], [B0[1] + dy, B1[1] + dy], color=ROPE_C, lw=2.5)
for k in range(9):  # its planks, and a hanger at every second one
    t = k / 8.0
    x, y = B0[0] + (B1[0] - B0[0]) * t, B0[1] + (B1[1] - B0[1]) * t
    ax.add_patch(Rectangle((x - 0.42, y - 0.12), 0.84, 0.2, fc=PLANK, ec=INK, angle=7))
    if k % 2 == 0:
        ax.plot([x, x], [y, y + 1.3], color=ROPE_C, lw=1)
ax.add_patch(Rectangle((B1[0] - 1.3, B1[1] - 0.9), 0.9, 0.2, fc=PLANK, ec=INK, angle=-55))  # a plank hanging off its end
ax.plot([B1[0], B1[0] - 0.6], [B1[1] + 1.3, B1[1] + 0.2], color=ROPE_C, lw=2)              # the frayed hand rope
for px in (B0[0] - 0.1,):  # the gate's bridge post
    ax.add_patch(Rectangle((px - 0.2, ROOF), 0.4, 2.2, fc="#6B4A2A", ec=INK))
# the tower's end, hanging from the door's sill
HANG = 9.5
ax.add_patch(Rectangle((DOOR[0] + 0.1, DOOR[1]), 0.4, 2.2, fc="#6B4A2A", ec=INK))   # the door's bridge post
for dx in (0.25, 0.95):
    ax.plot([DOOR[0] + dx, DOOR[0] + dx], [DOOR[1] + 0.1, DOOR[1] - HANG], color=ROPE_C, lw=2.5)
for k in range(9):
    y = DOOR[1] - 0.8 - k * 1.05
    ax.add_patch(Rectangle((DOOR[0] + 0.15, y), 0.9, 0.2, fc=PLANK, ec=INK))
CATCH = (DOOR[0] + 0.6, B1[1] - 2.7)
ax.annotate("", xy=CATCH, xytext=(B1[0] - 0.3, B1[1] + 0.2),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=3, connectionstyle="arc3,rad=-0.22"))
ax.annotate("", xy=(DOOR[0] + 0.6, DOOR[1] + 0.3), xytext=(CATCH[0], CATCH[1] + 0.2),
            arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2))
ax.text(-432.6, 1046.6, "EL PUENTE ROTO: the rope bridge from the stadium's west", fontsize=10, color=INK, weight="bold")
ax.text(-432.6, 1045.3, "gate to the tower's main door, snapped.", fontsize=10, color=INK, weight="bold")
ax.text(-432.6, 1044.1, "Out along the stub, fling 20 m west (2.7 m down) to the", fontsize=10, color=INK)
ax.text(-432.6, 1042.8, "half hanging from the door, and climb its planks up to it.", fontsize=10, color=INK)
ax.text(-391.7, 1048.6, "EL GIMNASIO DE LOS CAMPEONES", fontsize=17, ha="center", color=INK, weight="bold")
ax.text(-391.7, 1047.3, "a hall on wooden stilts over the mountain: three floors left of four, one broken bay through"
        " them all, a stadium on top", fontsize=10, ha="center", color=INK)

# ---------------------------------------------------------------- the tower
TX0, TX1 = -445.0, -435.0
SH0, SH1 = 1031.0, 1061.0   # the shaft, floor to the bell loft
ax.add_patch(Rectangle((TX0, 1020.6), TX1 - TX0, 1064.0 - 1020.6, fc=WALL, ec=INK, lw=1.5))
ax.add_patch(Rectangle((TX0 + 1.0, SH0), TX1 - TX0 - 2.0, SH1 - SH0, fc=AIR, ec=INK))
ax.add_patch(Rectangle((TX1 - 1.0, SH0), 1.0, 3.2, fc=AIR, ec=INK))        # the main door in the east wall
ax.add_patch(Polygon([(TX1 - 1.0, SH0 + 3.2), (TX1, SH0 + 3.2), (TX1 - 0.5, SH0 + 4.0)], fc=GOLD, ec=INK))  # its arch
ax.text(-433.4, 1034.6, "THE MAIN DOOR", fontsize=9, color=INK, weight="bold")
# the niches, alternating, and the holds between
NICHES = [(1034.5, "W"), (1038.5, "E"), (1042.5, "W"), (1046.5, "E"), (1050.5, "W"), (1054.5, "E"), (1058.0, "W")]
prev = (-436.4, 1031.4)
for y, side in NICHES:
    x0 = TX0 - 0.3 if side == "W" else TX1 - 1.0
    ax.add_patch(Rectangle((x0, y), 1.3, 2.0, fc=SAFE, ec=INK))
    sx = TX0 + 1.3 if side == "W" else TX1 - 1.3
    for k in (1, 2):  # two case-top holds on the way across
        hx = prev[0] + (sx - prev[0]) * k / 3.0
        hy = prev[1] + (y + 0.3 - prev[1]) * k / 3.0
        ax.add_patch(Rectangle((hx - 0.45, hy), 0.9, 0.18, fc="#8A5A2A", ec=INK))
    ax.annotate("", xy=(sx, y + 0.5), xytext=prev, arrowprops=dict(arrowstyle="-|>", color=ROUTE, lw=2))
    prev = (sx, y + 0.5)
# THE TROPHY HALL (Parker 11-28: "instead of books, we will have it be medals and awards, the tower is a trophy hall
# champions"): cups, medals and old belts tip off the broken top cases and fall down the middle.
for k, (x, y) in enumerate(((-441.6, 1057.0), (-439.4, 1049.0), (-440.6, 1041.0), (-438.6, 1036.0), (-441.9, 1046.0))):
    if k % 2 == 0:  # a cup
        ax.add_patch(Polygon([(x - 0.35, y + 0.35), (x + 0.35, y + 0.35), (x + 0.15, y - 0.15), (x + 0.3, y - 0.4),
                              (x - 0.3, y - 0.4), (x - 0.15, y - 0.15)], fc=GOLD, ec=INK))
    else:  # a medal on its ribbon
        ax.add_patch(Polygon([(x - 0.2, y + 0.5), (x + 0.2, y + 0.5), (x, y)], fc="#C0392B", ec=INK))
        ax.add_patch(Circle((x, y - 0.15), 0.3, fc=GOLD, ec=INK))
    ax.annotate("", xy=(x, y - 1.9), xytext=(x, y - 0.55), arrowprops=dict(arrowstyle="-|>", color=BOOK, lw=1.5))
ax.add_patch(Rectangle((TX0 + 1.0, 1059.6), 8.0, 0.5, fc="#8A5A2A", ec=INK, hatch="||"))  # the broken top cases
ax.add_patch(Rectangle((TX0 + 1.0, SH0 - 0.6), 8.0, 0.6, fc=FLOOR, ec=INK))
ax.text(-440, 1031.3, "trophies heap here", fontsize=8, ha="center", color=INK)
# THE ANNOUNCER'S PERCH (Parker 11-28: "lets make the top of the bell tower an announcer's perch and have a balcony
# for them, makes sense that they control the bell"): the box at the tower's top, its balcony out over the east wall
# looking down on the stadium, the ring bell on its bracket with its pull cord, the announcer's horn. The roof and
# the belt on the spire above.
ax.add_patch(Rectangle((TX0 - 0.6, 1061.0), TX1 - TX0 + 1.2, 0.6, fc=FLOOR, ec=INK))
ax.add_patch(Rectangle((TX0 + 0.6, 1061.6), 0.5, 4.2, fc=WALL, ec=INK))
ax.add_patch(Rectangle((TX1 - 1.1, 1064.2), 0.5, 1.6, fc=WALL, ec=INK))     # the east side: open to the balcony
BAL = (TX1 + 0.6, TX1 + 4.2)  # the balcony, out over the east wall
ax.add_patch(Rectangle((BAL[0], 1061.0), BAL[1] - BAL[0], 0.5, fc=FLOOR, ec=INK))
ax.plot([BAL[0], BAL[1] - 0.2], [1060.9, 1058.6], color="#6B4A2A", lw=4)     # its brace back to the wall
ax.plot([TX1, BAL[1] - 0.2], [1058.6, 1058.6], color="#6B4A2A", lw=0)
for bx in (BAL[0] + 0.9, BAL[0] + 1.9, BAL[1] - 0.1):                        # the railing
    ax.plot([bx, bx], [1061.5, 1062.7], color=INK, lw=2)
ax.plot([BAL[0], BAL[1]], [1062.7, 1062.7], color=INK, lw=3)
ax.add_patch(Polygon([(BAL[1] - 0.6, 1063.2), (BAL[1] + 0.9, 1063.9), (BAL[1] + 0.9, 1062.7)], fc=GOLD, ec=INK))  # the horn
ax.add_patch(Polygon([(BAL[0] + 0.1, 1062.7), (BAL[1] - 0.1, 1062.7), (BAL[1] - 0.5, 1061.6), (BAL[0] + 0.5, 1061.6)],
                     fc="#C0392B", ec=INK, alpha=0.9))                         # the bunting on its front
# the ring bell on its bracket inside, and its pull cord
ax.plot([-441.6, -439.4], [1065.2, 1065.2], color=INK, lw=3)
ax.add_patch(Circle((-440.5, 1064.2), 0.95, fc=GOLD, ec=INK, lw=1.5))
ax.add_patch(Circle((-440.5, 1064.2), 0.3, fc="#B8860B", ec=INK))
ax.plot([-439.5, -439.0, -439.0], [1064.2, 1064.0, 1062.0], color=ROPE_C, lw=2)
# THE WINNERS' STAND (Parker 11-28: "the spire should be replaced with the winners podium, first second and third
# places. It should be on the roof but the roof should be re worked to be a winner's stand area"): the tower's roof
# is a flat deck with a rail, the podium in its middle (2, 1, 3), the belt on the first place's step under an arch
# of pennants. Up to it by a ladder from the announcer's balcony.
DECK = 1065.8
ax.add_patch(Rectangle((TX0 - 1.4, DECK), TX1 - TX0 + 2.8, 0.5, fc=FLOOR, ec=INK, lw=1.5))   # the deck
for rx in (TX0 - 1.3, TX1 + 1.3):                                                          # its rail posts
    ax.plot([rx, rx], [DECK + 0.5, DECK + 1.6], color=INK, lw=2.5)
ax.plot([TX0 - 1.3, TX0 + 1.0], [DECK + 1.6, DECK + 1.6], color=INK, lw=2)
ax.plot([TX1 - 1.0, TX1 + 1.3], [DECK + 1.6, DECK + 1.6], color=INK, lw=2)
POD = [(-442.7, 1.0, "2", "#C9CED6"), (-440.9, 1.6, "1", GOLD), (-439.1, 0.6, "3", "#C98A4B")]  # x0, height, place, tone
for x0, h, n, c in POD:
    ax.add_patch(Rectangle((x0, DECK + 0.5), 1.8, h, fc=c, ec=INK, lw=1.5))
    ax.text(x0 + 0.9, DECK + 0.5 + h / 2, n, fontsize=11, ha="center", va="center", color=INK, weight="bold")
ax.add_patch(Rectangle((-440.7, DECK + 2.25), 1.4, 0.6, fc=GOLD, ec=INK, lw=1.5))            # the belt, on first place
ax.add_patch(Circle((-440.0, DECK + 2.55), 0.36, fc="#FFE27A", ec=INK, lw=1.2))
for px in (TX0 - 0.4, TX1 + 0.4):                                                            # the pennant arch's poles
    ax.plot([px, px], [DECK + 0.5, DECK + 4.6], color="#6B4A2A", lw=3)
ax.plot([TX0 - 0.4, -440.0, TX1 + 0.4], [DECK + 4.6, DECK + 3.9, DECK + 4.6], color=INK, lw=1.5)
for k in range(9):
    fx = TX0 - 0.4 + (TX1 - TX0 + 0.8) * (k + 0.5) / 9.0
    fy = DECK + 4.6 - 0.7 * (1.0 - abs(k - 4) / 4.5)
    ax.add_patch(Polygon([(fx - 0.35, fy), (fx + 0.35, fy), (fx, fy - 0.7)], fc=("#C0392B", GOLD, "#2E86C1")[k % 3], ec=INK))
ax.plot([BAL[0] + 0.4, BAL[0] + 0.4], [1061.5, DECK + 0.5], color="#B5651D", lw=4)           # the ladder from the balcony
for ry in (1062.3, 1063.1, 1063.9, 1064.7, 1065.5):
    ax.plot([BAL[0] + 0.05, BAL[0] + 0.75], [ry, ry], color="#B5651D", lw=2)
ax.text(-431.6, 1069.6, "TOP DOG: the winners' stand on the tower's roof.", fontsize=11, color=INK, weight="bold")
ax.text(-431.6, 1068.3, "The belt waits on first place.", fontsize=11, color=INK, weight="bold")
ax.text(-429.6, 1065.9, "EL PALCO DEL ANUNCIADOR: the announcer's perch", fontsize=10, color=INK, weight="bold")
ax.text(-429.6, 1064.7, "and its balcony over the stadium. The ring bell is his:", fontsize=10, color=INK)
ax.text(-429.6, 1063.5, "pull its cord (ding ding), then up the ladder from the balcony to the stand.", fontsize=10, color=INK)
ax.text(-453.5 if WHOLE else -456.0 if SLIM else -447.0, 1047.0, "LA TORRE DE LOS TROFEOS\n\nthe champions' trophy hall:\n30 m of shaft, 8 m wide.\n\nCups, medals"
        " and old belts\ntip off the broken top cases\nand fall down the middle in\na set rhythm (the mine\nshaft's rocks): a"
        " glint and\na rattle 1.2 s before each;\na hit knocks you off.\n\nGREEN = display alcoves,\nseven of them, left"
        " then\nright: nothing falls in one.\nCross between waves on\nthe two case-top holds.\n\nA fall lands on the heap\nat"
        " the bottom: it stays\ninside.", fontsize=10, color=INK, ha="right", va="center")
ax.text(-449.5 if WHOLE or SLIM else -447.0, 1068.0, "after the belt: the cable down to the\nfrogs' hot spring (as now), from the\nstand's west rail",
        fontsize=9, color=INK, ha="right")
if not WHOLE and not SLIM:
    ax.plot([-446.4, -452.0], [1065.8, 1045.0], color="#333", lw=1.2)

if SLIM:
    # the first drawing's ground (its chute, bowl and stilts) goes; the gym and the tower move east; the slim mountain
    for art in _m1 - _m0:
        art.remove()
    for art in made() - _m1:
        if art.get_text().startswith("THE BROKEN BAY") if hasattr(art, "get_text") else False:
            art.set_text("THE BROKEN BAY\nfall through every\nfloor, onto the face")
        if hasattr(art, "xy") and hasattr(art, "arrow_patch") and tuple(art.xy) == (-392, 1005.2):
            art.xy = (-392, 995.0)
    summit_slim.shift(ax, made() - _m1)
    summit_slim.draw(ax)
ax.set_xlim(*((-505, -322) if WHOLE else (-470, -312) if SLIM else (-462, -366)))
ax.set_ylim(*((948, 1075) if WHOLE or SLIM else (996, 1073)))
ax.set_aspect("equal")
ax.grid(True, color="#00000018")
ax.set_title(("LA CUMBRE, WHOLE: the summit as built, with the gym, its stadium, the broken bridge and the trophy tower set in"
              " (a proposal, 11-28; course metres)") if WHOLE else
             ("LA CUMBRE, SLIM: the old gondola station, the wrecked entrance and its turnstiles, the gym out over the east face"
              " on stilts, the tower and the frogs' spring pulled in (a proposal, 11-28; course metres)") if SLIM else
             "LA CUMBRE: the gym and its stadium for the library, the trophy tower for the bell tower (a proposal, 11-28; course metres)",
             fontsize=15, color=INK)
fig.tight_layout()
fig.savefig(OUT)
print(os.path.normpath(OUT))

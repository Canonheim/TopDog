"""
A4 EL JARDIN DE HONGOS: the mushroom garden. Bounce and breath.
  python tools/peak/areas/a4.py

The room in one look (x negative = west, the well is at the far left):

  y 378  roof .. [4.10 great cap at the west door] <- 4.9 dark ceiling <- 4.8 eyes' school <- 4.7 cap shaft
  y 334  THE TERRACE (top of the slime island): 4.6 the giant mushroom stands on it
  y 311  L4 and the snail wall (4.5) up the island's east face        EAST GARDEN (y 318): the catch
  y 295  L3 -> 4.4 cap, vine, wall cap          (all of 4.2-4.4 hangs over ONE slime ramp
  y 277  L1 -> 4.2 vines -> L2 -> 4.3 updraft    that pours west onto the floor of 4.1)
  y 264  entry door, 4.1's floor and caps (the foot of the west hall, 100 m tall)

Stalks are painted cards behind the climb: caps and shelves float in the physics plane, so the
ground under them stays open for fallers to slide and walk.
"""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts, ngon, G
import a4_dress  # the mushroom garden's scenery (the modelling run's): decos only

A = Area("a4", "fungus")


# ---------------------------------------------------------------- helpers
# HOW A CAP THROWS (stages/peak/peak_zones.gd, _tick_bounce): the body's speed ALONG the cap's
# face is kept; its speed INTO the face is replaced by `power` out along the normal. So a cap
# does not throw "along its normal": a body that arrives moving sideways keeps moving sideways.
# Every arc below is worked from the speed the body arrives with.
def throw(v_in, dx, dy, T):
    """The cap that turns an arrival at v_in into a flight of dx across and dy up lasting T
    seconds. Returns (lean, power, v_land): lean in degrees off straight up (+ east, - west)."""
    w = (dx / T, dy / T + 0.5 * G * T)  # the leaving velocity that flight needs
    nx, ny = w[0] - v_in[0], w[1] - v_in[1]  # the cap can only add speed along its normal
    L = math.hypot(nx, ny)
    nx, ny = nx / L, ny / L
    return math.degrees(math.atan2(nx, ny)), w[0] * nx + w[1] * ny, (w[0], w[1] - G * T)


def leave(v_in, lean, power):
    """The velocity a body leaves a cap with (the engine's rule)."""
    th = math.radians(lean)
    n = (math.sin(th), math.cos(th))
    d = (math.cos(th), -math.sin(th))
    along = v_in[0] * d[0] + v_in[1] * d[1]
    return (n[0] * power + d[0] * along, n[1] * power + d[1] * along)


ARCS = []  # (name, lean, power, rise, v_land) for the table printed at the bottom
# The fitted cap's side profile (note 226), measured on fit_shroom_cap_a and _b's silhouettes: (u, v) as shares of the
# cap's width along its face and of its thickness out of it, from the box's middle (the box's top face, the bounce line,
# is v 0.5). Flat top at 0.44 out to 0.33 each side, the rim rolling down to its tip at the ends (-0.06), the underside
# at -0.2 under the rim, -0.4 at 0.15 and -0.5 in the middle. No closed hollow anywhere: nothing to lodge in.
CAP_HULL = [(-0.5, -0.06), (-0.465, 0.18), (-0.39, 0.40), (-0.33, 0.44), (0.33, 0.44), (0.39, 0.40), (0.465, 0.18),
            (0.5, -0.06), (0.46, -0.20), (0.15, -0.40), (0.11, -0.50), (-0.11, -0.50), (-0.15, -0.40), (-0.46, -0.20)]
CAP_TIRED = "#8CFFFF"  # (orange #F28A1E x this = #858A1E, the saucers' olive hue; their cream gills go a pale mint)
_CAPS = [0]  # (each cap's own tag: its bounce squashes it)


def cap(cx, cy, w, lean, power, thick=0.7, min_in=0.6, kind="cap", name=None, v_in=None):
    """A springy cap whose TOP face is centred on (cx, cy), w wide. lean > 0 tips it east,
    lean < 0 west (degrees off straight up). The bounce line lies on the top face, west end
    first, so its normal is the push."""
    th = math.radians(lean)
    n = (math.sin(th), math.cos(th))
    d = (math.cos(th), -math.sin(th))  # along the face, west to east
    _CAPS[0] += 1
    tag = "a4_cap%d" % _CAPS[0]
    # (note 36: each cap squashes and springs when it throws; its bounce names it by tag)
    # THE CAP IS TOUCHED AS ITS SHAPE (note 226, Parker 12-05: "fix the collisoin on the mushrooms so they more closely
    # match the actual geometry"): the box is still what the fitted cap is drawn and squashed as, but what you touch is
    # its `hull`, CAP_HULL traced from the fitted caps' own profile (fit_shroom_cap_a/_b): the flat top, the rim rolling
    # down to its tip at each end, the underside rising from the middle. A hand under the rim no longer hangs on air.
    bc = (cx - n[0] * thick / 2, cy - n[1] * thick / 2)
    hull = [(bc[0] + d[0] * u * w + n[0] * v * thick, bc[1] + d[1] * u * w + n[1] * v * thick) for u, v in CAP_HULL]
    A.box(bc[0], bc[1], w, thick, kind, rot=-lean, tag=tag, hull=hull)
    z = A.bounce((cx - d[0] * w / 2, cy - d[1] * w / 2), (cx + d[0] * w / 2, cy + d[1] * w / 2), power, min_in=min_in,
                 squash=tag)
    # THE CAPS TIRE (note 237, Parker 12-05: "you can only bounce on any one mushroom top 3 times in a row before it turns
    # the greenish of the mushroom to the right and becomes non bouncy and grabbable instead. It doesn't turn orange again
    # until you dont touch it for 5 seconds"): the engine's tire, its tagged solid the squash tag above. CAP_TIRED is a
    # multiply on the cap's own colours: on its orange it gives the saucers' olive green.
    z["tire"] = {"after": 3, "rest": 5.0, "tint": CAP_TIRED}
    if name and v_in:
        out = leave(v_in, lean, power)
        ARCS.append((name, lean, power, out))


# ---------------------------------------------------------------- the shell: the AIR's outline
# Counter-clockwise from the entry sill. Each row: (point, kind of the edge that STARTS there).
SLOPE_FOOT = (-255.1, 264.0)  # the slime ramp: 35.0 degrees (rise 0.70 per metre), foot on 4.1's grip floor
SLOPE_HEAD = (-215.2, 291.93)
# 4.9'S CEILING AND DOME ARE ROCK GROWN, NOT CUT (note 235, Parker 12-05: "make the walls here look more natural"; the
# maker's `jardin_roof_ojos`, re-landed 12-08 at r5 8.5): the seven slabs and three fillers that were cut round the low
# ceiling and the dome as boxes (edges 8 .. 14 of the old SHELL) are ONE solid now, the skin's own held outline (the
# maker's `build\jardin_roof_ojos_held_outline.json`, key `points`: 145 points, counter-clockwise, simplified 0.02 m).
# Held exactly, the maker's: the four knots' seats at 364.98 .. 365.01 (-267.5, -275.7, -277.0, -278.3), the vines'
# anchors in it, the ojos at their heights, the dome's mouth no narrower than the old 6.1 m, nothing under 364.97, and the
# column's face at x >= -279.97 under 366.6 (eye B's throw). Its air side runs from (-281.60, 378.02) east to
# (-261.70, 370.02); its two ends are hidden in the roof over the bridge (edge 7's slab, kept to -262) and in the west
# roof's slab, and the SHELL's air runs along that air side, so no slab reaches into the new air.
ROOF_OJOS = [
    (-281.6, 378.02), (-281.24, 377.19), (-280.88, 376.2), (-280.68, 375.59), (-280.52, 374.95), (-280.49, 373.78),
    (-280.29, 372.81), (-280.2, 372.1), (-280.24, 371.65), (-280.38, 370.96), (-280.42, 370.44), (-280.39, 369.95),
    (-280.3, 369.49), (-280.26, 369.04), (-280.31, 368.18), (-280.21, 367.65), (-279.97, 366.92), (-279.95, 365.9),
    (-279.9, 365.45), (-279.81, 365.2), (-279.67, 365.03), (-279.56, 364.98), (-279.24, 364.98), (-279.03, 365.43),
    (-278.93, 365.55), (-278.83, 365.6), (-278.73, 365.55), (-278.65, 365.43), (-278.51, 365.0), (-277.84, 365.0),
    (-277.71, 365.21), (-277.61, 365.27), (-277.49, 365.21), (-277.36, 365.0), (-276.8, 365.0), (-276.6, 365.7),
    (-276.5, 365.87), (-276.38, 365.94), (-276.29, 365.89), (-276.17, 365.71), (-275.87, 364.98), (-275.16, 364.98),
    (-275.1, 365.03), (-275.04, 365.22), (-275.06, 365.5), (-275.44, 366.73), (-275.79, 368.62), (-275.78, 368.97),
    (-275.69, 369.35), (-275.5, 369.43), (-275.42, 369.61), (-275.43, 369.72), (-275.48, 369.83), (-275.66, 369.95),
    (-275.66, 370.26), (-275.62, 370.52), (-275.5, 370.83), (-275.18, 371.4), (-274.82, 371.78), (-274.42, 372.0),
    (-273.98, 372.0), (-273.84, 371.96), (-273.65, 372.0), (-273.15, 372.0), (-272.13, 371.77), (-271.44, 371.74),
    (-271.26, 371.7), (-270.54, 371.41), (-269.59, 370.92), (-269.32, 370.72), (-269.08, 370.46), (-268.76, 369.99),
    (-268.58, 369.64), (-268.41, 369.11), (-268.37, 368.75), (-268.4, 368.19), (-268.33, 367.45), (-268.36, 367.17),
    (-268.47, 367.1), (-268.54, 367.0), (-268.56, 366.86), (-268.49, 366.71), (-268.82, 366.0), (-268.89, 365.73),
    (-268.88, 365.28), (-268.83, 365.13), (-268.75, 365.04), (-268.68, 365.0), (-268.32, 365.0), (-268.15, 365.23),
    (-268.01, 365.3), (-267.87, 365.21), (-267.76, 365.0), (-267.24, 365.0), (-267.11, 365.28), (-267.0, 365.37),
    (-266.86, 365.27), (-266.7, 364.97), (-266.3, 364.97), (-266.18, 365.07), (-266.0, 365.55), (-265.85, 365.64),
    (-265.69, 365.65), (-265.57, 365.62), (-265.19, 365.34), (-265.1, 365.33), (-265.01, 365.42), (-264.6, 366.05),
    (-264.43, 366.2), (-264.28, 366.24), (-264.11, 366.19), (-263.96, 366.04), (-263.82, 365.79), (-263.67, 365.38),
    (-263.6, 365.35), (-263.52, 365.42), (-263.4, 365.68), (-263.4, 366.12), (-263.3, 366.5), (-263.15, 366.75),
    (-262.77, 367.2), (-262.58, 367.63), (-262.55, 367.78), (-262.55, 368.4), (-262.24, 369.53), (-262.02, 369.86),
    (-261.7, 370.02),  # (the air side ends here: 0 .. 126)
    (-261.98, 370.02), (-261.98, 373.0), (-262.71, 373.31), (-263.55, 373.5), (-265.06, 373.93), (-265.89, 374.54),
    (-266.58, 375.19), (-267.43, 375.32), (-268.28, 375.76), (-269.12, 376.12), (-270.67, 376.89), (-271.3, 376.62),
    (-272.14, 376.62), (-273.87, 377.03), (-274.55, 377.47), (-275.29, 377.35), (-276.17, 377.52), (-276.9, 378.02)]
OJOS_AIR = ROOF_OJOS[125:0:-1]  # its air side east to west, for the SHELL (126, inside the bridge roof, left out)
# THE ROOF EITHER SIDE OF IT GROWN TOO (note 245, the look-around pass of 12-09: the scene review's "a sawn olive beam" over
# 4.8 and "a trapezoid of flat panels" over the west door): the maker's re-made `jardin_roof_bridge` (r5 8.5) and
# `jardin_roof_west` (r4 8.5), in roof_ojos's language, their held outlines (`Top Dog Kit\build\<stem>_held_outline.json`,
# counter-clockwise). Held, the maker's checks: the bridge's underside at 370.0 over the school's roots, mother roots and
# stalactites, never under 369.6 from x -262 to -244 (4.8's long throw tops out at 366.4 .. 368), 370.03 .. 370.42 over
# the stalactite mass; the west roof at 378.00 .. 378.02 where the five roots and the stalactite hang (x -289.65, -286.5,
# -284.6, -283.8, -281.6), never under 377.6, and (-291, 378) exact at the door. Their air sides are the SHELL's: the
# bridge's points 0 .. 70 (west to east), the west roof's 0 .. 46 (west to east); each laps its neighbours on purpose.
ROOF_BRIDGE = [
    (-262, 370.02), (-259.5, 370), (-259.444, 370.113), (-259.387, 370.15), (-259.3, 370), (-258.05, 370),
    (-257.953, 370.055), (-257.603, 370.462), (-257.325, 370.681), (-257.156, 370.774), (-256.762, 370.899),
    (-256.069, 370.953), (-255.575, 370.918), (-255.35, 370.872), (-254.975, 370.719), (-254.691, 370.505),
    (-254.253, 370.058), (-254.15, 370), (-252.85, 370), (-252.756, 370.056), (-252.625, 370.277),
    (-252.497, 370.421), (-252.247, 370.515), (-252.088, 370.486), (-251.947, 370.391), (-251.741, 370.054),
    (-251.65, 370), (-249.65, 370), (-249.553, 370.058), (-249.303, 370.406), (-248.863, 370.781),
    (-248.456, 370.973), (-248.225, 371.033), (-247.731, 371.083), (-247.262, 371.056), (-246.831, 370.957),
    (-246.475, 370.8), (-245.912, 370.475), (-245.662, 370.403), (-245.537, 370.409), (-245.019, 370.575),
    (-244.597, 370.541), (-244.406, 370.438), (-244.091, 370.046), (-243.162, 369.408), (-242.738, 369.219),
    (-242.488, 369.156), (-241.931, 369.09), (-241.05, 369.131), (-240.775, 369.183), (-240.3, 369.345),
    (-239.775, 369.664), (-239.3, 370.054), (-238.906, 370.441), (-238.625, 370.655), (-238.456, 370.74),
    (-238.062, 370.835), (-237.619, 370.824), (-237.2, 370.688), (-236.684, 370.361), (-236.287, 370.027),
    (-234.975, 370.325), (-234.438, 370.391), (-233.569, 370.404), (-232.387, 370.259), (-231.431, 370.363),
    (-230.569, 370.395), (-230.062, 370.337), (-229.312, 370.144), (-228.781, 369.969), (-228.606, 369.952),
    (-227.75, 370.25), (-227.22, 370.86), (-226.8, 371.62), (-226.5, 372.35), (-226.42, 372.85), (-226.62, 373.12),
    (-227.9, 373.6), (-229, 373.95), (-230.3, 374.15), (-231.2, 374.1), (-231.5, 373.62), (-233, 373.75),
    (-233.8, 373.55), (-234.6, 373), (-235.4, 372.8), (-235.8, 373.05), (-236.7, 374.55), (-237.35, 374.7),
    (-237.7, 375.55), (-238.4, 376.25), (-239.3, 376.75), (-240.2, 376.6), (-240.6, 376.35), (-240.75, 375.9),
    (-241.9, 375.75), (-243, 375.4), (-244.2, 374.75), (-245, 374.45), (-245.15, 373.95), (-245.9, 373.6),
    (-246.4, 373.05), (-247.4, 372.45), (-248.3, 372.4), (-249, 373), (-249.45, 373.95), (-250.3, 374.55),
    (-250.45, 375), (-251.9, 375.15), (-252.9, 374.85), (-253.05, 374.35), (-254.4, 374.25), (-255.4, 374.05),
    (-256.4, 374), (-257.6, 373.85), (-258.2, 373.45), (-258.7, 373.5), (-259.3, 373.95), (-260.4, 373.85),
    (-261, 373.5), (-262.3, 373.32), (-262.75, 373), (-262.62, 372.55), (-262.92, 372.2), (-262.9, 371.4),
    (-262.6, 371.1), (-262.78, 370.7), (-262.45, 370.3), (-262.2, 370.1)]
ROOF_WEST = [
    (-291.02, 378), (-290.794, 378.022), (-290.572, 378.269), (-290.425, 378.377), (-290.325, 378.356),
    (-290.041, 378.046), (-289.95, 378), (-289.35, 378), (-289.253, 378.058), (-288.922, 378.499), (-288.688, 378.7),
    (-288.419, 378.844), (-288.125, 378.913), (-287.975, 378.917), (-287.675, 378.864), (-287.281, 378.656),
    (-287.05, 378.363), (-286.887, 378.049), (-286.8, 378), (-286.2, 378), (-286.144, 378.022), (-285.828, 378.445),
    (-285.619, 378.582), (-285.506, 378.615), (-285.281, 378.582), (-285.072, 378.445), (-284.925, 378.277),
    (-284.794, 378.056), (-284.7, 378), (-284.444, 378.022), (-284.306, 378.221), (-284.175, 378.285),
    (-284.094, 378.249), (-283.956, 378.022), (-283.7, 378), (-283.609, 378.056), (-283.459, 378.351),
    (-283.403, 378.404), (-283.262, 378.445), (-283.113, 378.368), (-282.803, 377.95), (-282.544, 377.729),
    (-282.369, 377.712), (-282.281, 377.748), (-282.144, 377.836), (-281.991, 378.017), (-281.6, 378),
    (-281.253, 377.884), (-280.475, 377.471), (-280.225, 377.398), (-280.025, 377.387), (-279.675, 377.485),
    (-278.966, 377.926), (-278.575, 377.783), (-278.275, 377.755), (-277.975, 377.798), (-277.331, 377.994),
    (-277.206, 378.1), (-277.092, 378.277), (-277.024, 378.525), (-277.01, 378.812), (-277.081, 379.05),
    (-277.243, 379.359), (-277.3, 379.75), (-277.8, 380.2), (-278.241, 380.433), (-278.794, 380.849),
    (-279.131, 381.025), (-279.741, 381.22), (-280.225, 381.325), (-280.975, 381.363), (-281.706, 381.241),
    (-282.5, 380.95), (-282.894, 380.837), (-283.106, 380.806), (-283.269, 380.819), (-283.575, 380.938),
    (-283.875, 381.163), (-284.4, 381.75), (-284.938, 382.253), (-285.35, 382.459), (-285.8, 382.6),
    (-286.762, 382.497), (-287.381, 382.347), (-288, 382.15), (-288.35, 381.85), (-289.97, 381.535),
    (-291.02, 381.4)]
BRIDGE_AIR = ROOF_BRIDGE[70:0:-1]  # east to west, (-228.61, 369.95) .. (-261.98 ..): then ROOF_BRIDGE[0], (-262.0, 370.02)
WEST_AIR = ROOF_WEST[46:0:-1]  # east to west, (-281.6, 378.0) .. (-290.79, 378.02)
# Each row: (point, kind of the edge that STARTS there, its skin: a4_dress's painted piece for that slab).
SHELL = [
    ((-291.0, 264.0), "rock", "jardin_floor_hall"),     # 4.1's floor: moss, grip. A fall from anywhere in the west hall ends here
    (SLOPE_FOOT, "slime", "jardin_ramp"),               # the ramp under 4.2, 4.3 and 4.4: one slick slope, 48.7 m long
    (SLOPE_HEAD, "wet", "jardin_pocket_wall"),          # 4.4's far wall (the wall cap grows out of it)
    ((-215.2, 318.0), "rock", "jardin_floor_garden"),   # the east garden's floor: the catch under 4.6
    ((-190.0, 318.0), "wet", "jardin_east_wall"),       # the east wall
    ((-190.0, 346.0), "wet", "jardin_roof_east"),       # the roof, climbing west
    ((-205.0, 358.0), "wet", "jardin_roof_east"),
    ((-228.0, 370.0), None, None),                      # the roof over 4.7 and 4.8: ROOF_BRIDGE, its own solid (below)
] + [(p, None, None) for p in BRIDGE_AIR] + [
    (ROOF_BRIDGE[0], None, None),                       # 4.9's low ceiling and its dome: ROOF_OJOS, its own solid (below)
] + [(p, None, None) for p in OJOS_AIR] + [  # (its last, point 1, then the high roof over the west rim and the great cap: ROOF_WEST)
] + [(p, None, None) for p in WEST_AIR] + [
    ((-291.0, 378.0), None, None),     # EXIT DOOR: y 364 .. 378 in my slab (the well's own gap is 364 .. 380)
    ((-291.0, 364.0), None, None),     # the west wall beside the well: the shared well's own east wall (st.py; a4_dress 7a)
    ((-291.0, 280.0), None, None),     # ENTRY DOOR: y 264 .. 280
]
A.cave([p for p, _, _ in SHELL], {i: k for i, (_, k, _) in enumerate(SHELL)}, default="wet", thick=3.0,
       skins={i: s for i, (_, _, s) in enumerate(SHELL) if s})
A.solid(ROOF_BRIDGE, "wet", skin="jardin_roof_bridge")
A.solid(ROOF_OJOS, "wet", skin="jardin_roof_ojos")
A.solid(ROOF_WEST, "wet", skin="jardin_roof_west")
# (a4_dress 7a: over the exit door the roof slab stopped at x -291 and the well's wall begins at
# y 380: the notch x -294 .. -291, y 378 .. 380 was open. Filled.)
A.solid([(-294.0, 378.0), (-291.0, 378.0), (-291.0, 380.0), (-294.0, 380.0)], "wet", skin="jardin_well_wall_east")
A.opening(-295, 262, -291, 280)  # the entry, onto El Pozo
A.opening(-295, 364, -291, 380)  # the exit, onto El Pozo

# ---------------------------------------------------------------- the entry: what a3's fling catches
# a3's horn tip is at about (-304.6, 271.5), 9 m across the well. Three root ropes hang in the
# well's east side from a root beam; the sill below them is grip.
A.beam((-291.4, 279.0), (-296.5, 279.0), t=0.45, kind="root", skin="jardin_root_beam")  # the root beam, out into the well
for i, x in enumerate((-296.0, -295.2, -294.4)):
    A.rope("root_in%d" % i, (x, 279.0), 12.0, kind="vine")  # y 267 .. 279
A.ledge(-295.0, -288.0, 264.0, "root", t=2.0, skin="jardin_entry_sill")  # the sill: fills the wall's foot from y 262, 1 m into the well
A.cam((-300, 258, -287, 284), half_h=8.0, bias=(2.0, 0.0))

# ---------------------------------------------------------------- 4.1 Sombreros (D2, miss S)
# A root stump to drop from, then three caps like stairs, each wider than the last.
# You step off the stump and fall 1.9 m: you arrive on cap A at about (0, -3.2) m/s.
#   A (-284.2, 265.3), leans 13.2 E, power 5.28 -> leaves at (1.92, 4.97): rises 4.43, 5.0 across and
#     3.5 up in 2.6 s, lands on B at (1.92, -2.28)
#   B (-279.2, 268.8), FLAT, power 4.97 -> keeps the 1.92 sideways, the same hop again, lands on C
#   C (-274.2, 272.3), FLAT, power 5.33 -> rises 5.10, 5.6 across and 3.7 up in 2.92 s, onto L1
# Step off the stump with 0.5 m/s of sideways speed and every hop is 1.2 m longer: that is why the
# caps grow (3.2, 4.0, 4.4 m) and L1 is 6 m. (C stops at 4.4: wider, and the hop from B clips its west end.)
A.ledge(-289.6, -287.8, 265.3, "root", t=1.3, skin="jardin_root_stump")  # a root knee: the step up
A.box(-286.6, 265.6, 2.4, 3.2, "root", skin="jardin_root_stump")  # the stump, top y 267.2
V_DROP = (0.0, -3.2)
la, pa, v1 = throw(V_DROP, 5.0, 3.5, 2.6)
cap(-284.2, 265.3, 3.2, la, pa, name="4.1 A", v_in=V_DROP)
lb, pb, v2 = throw(v1, 5.0, 3.5, 2.6)
cap(-279.2, 268.8, 4.0, lb, pb, name="4.1 B", v_in=v1)
lc, pc, v3 = throw(v2, 5.6, 3.7, 5.6 / v2[0])
cap(-274.2, 272.3, 4.4, lc, pc, name="4.1 C", v_in=v2)
A.ledge(-270.5, -264.5, 276.0, "gill", t=0.6, skin="jardin_saucer_6")  # L1: a flat shelf cap, the rest before the vines
# (The small slick patches that stood on this area's rest ledges are gone, every one. Parker 11-12: "remove them all they feel like bugs".)
# The one who never stopped bouncing: a big old cap gone soft (no spring left), and him on it.
# (Parker 11-13, the orange-means-bounce rule: it doesn't throw, so it is moss, green, kind "rock".)
A.box(-278.6, 264.7, 3.6, 1.4, "rock", skin="jardin_moss_mound")
# (The mushroom garden's pass, 11-26: washed moss green, a step under the caps (at #8C9A7C he read as bronze), so he reads as grown over, not as a
# pale figure in the climber's own shape beside the route: reviewer. peak_things._wash_statue.)
A.statue(-278.6, 265.75, "star", rot=90.0, tone="#A6BC8A")
A.deco("jardin_moss_blanket", -278.6, 265.4, z=0.3, size=(2.0, 0.5, 0.8), tone="accent")  # moss grown over his legs and one arm
A.challenge("4.1", "Sombreros", (-289.0, 264.0), 2, "S")
A.cam((-291, 262, -264, 284), half_h=8.0, bias=(0.0, 3.0))

# ---------------------------------------------------------------- the slime island
# One great slick mass in the middle of the room. Its underside is the ceiling of 4.2 and 4.3,
# its east face is 4.5's snail wall (leaning out 12 degrees), its top is the terrace of 4.6.
WALL_FOOT = (-229.5, 311.6)
WALL_TOP = (-225.0, 333.0)
# THE ISLAND GROWN, NOT CUT (note 245, the look-around pass of 12-09: the scene review's "the island's underside reads as
# a one-tone box", its notch over the lift "a rectangular window"): the maker's re-made `jardin_island` (12-09, r3 8.5) and
# its outline (141 points, counter-clockwise; `Top Dog Kit\build\jardin_island_outline_1209.txt`). Held exactly, the
# maker's design checks each: the four lianas' tops on the belly at 288.0 and nothing under 288 from x -266 to -246; the
# lift's three vines' tops at 301.5 and its column (x -240.3 .. -235.7) open below 301; nothing grown east of x -235 under
# 311 (4.4's throws; only cut there); the snail wall WALL_FOOT .. WALL_TOP exact; the terrace's 333. The west face
# wanders in lobes (-266.94 .. -265.6), the belly scoops up between the lianas, a drape over the notch's jamb, and the
# lift's ceiling rises east to 303.4 over L3.
ISLAND = [
    (-225, 333), (-266, 333), (-266.356, 330.812), (-266.413, 329.819), (-266.356, 329.125), (-266.253, 328.444),
    (-265.712, 326.081), (-265.631, 325.413), (-265.628, 324.744), (-265.788, 323.6), (-266.491, 320.731),
    (-266.783, 319.15), (-266.925, 317.462), (-266.944, 315.775), (-266.894, 314.7), (-266.712, 313.275),
    (-266.534, 312.431), (-266.131, 310.913), (-265.994, 310.163), (-265.956, 309.8), (-265.956, 309.113),
    (-266.25, 307.163), (-266.269, 306.188), (-266.169, 305.575), (-265.869, 304.731), (-265.706, 304.15),
    (-265.644, 303.85), (-265.603, 303.231), (-265.675, 302.587), (-265.841, 301.956), (-266.488, 300.375),
    (-266.717, 299.663), (-266.801, 299.288), (-266.906, 298.5), (-266.925, 297.3), (-266.801, 296.137),
    (-266.503, 294.706), (-266.031, 292.8), (-265.544, 291.238), (-264.994, 289.887), (-264.337, 288.7),
    (-264.116, 288.382), (-263.856, 288.105), (-263.744, 288.025), (-263.519, 288), (-263.081, 288),
    (-262.509, 288.056), (-261.738, 288.2), (-261.038, 288.375), (-260.041, 288.683), (-259.637, 288.757),
    (-259.416, 288.733), (-259.231, 288.636), (-259.075, 288.499), (-258.707, 288.053), (-258.63, 288.007),
    (-258.488, 288), (-253.081, 288), (-252.794, 288.062), (-252.588, 288.25), (-251.881, 289.375),
    (-251.516, 289.778), (-251.072, 290.038), (-250.594, 290.131), (-250.144, 290.056), (-249.875, 289.916),
    (-249.631, 289.712), (-249.412, 289.453), (-249.219, 289.156), (-248.679, 288.069), (-248.623, 288.011),
    (-248.488, 288), (-248.081, 288), (-247.7, 288.05), (-247.481, 288.135), (-247.116, 288.374),
    (-246.881, 288.606), (-246.662, 288.894), (-246.469, 289.231), (-246.303, 289.616), (-246.175, 290.038),
    (-245.853, 291.856), (-245.444, 293.712), (-245.375, 294.344), (-245.412, 295.231), (-245.531, 295.738),
    (-245.688, 296.188), (-245.769, 296.637), (-245.772, 297.072), (-245.688, 297.444), (-245.613, 297.606),
    (-245.312, 298.038), (-245.056, 298.273), (-244.775, 298.451), (-244.306, 298.618), (-243.294, 298.794),
    (-242.997, 298.925), (-242.863, 299.019), (-242.622, 299.259), (-242.419, 299.562), (-242.175, 300.097),
    (-241.856, 300.938), (-241.65, 301.26), (-241.481, 301.387), (-241.287, 301.462), (-240.675, 301.5),
    (-239.119, 301.5), (-238.603, 301.549), (-237.75, 301.5), (-237.65, 301.5), (-237.194, 301.538),
    (-236.65, 301.5), (-235.75, 301.5), (-235.488, 301.575), (-235.331, 301.7), (-234.812, 302.375),
    (-234.363, 302.812), (-234, 303.05), (-233.594, 303.233), (-233.162, 303.345), (-232.506, 303.381),
    (-231.912, 303.266), (-231.144, 303.012), (-230.887, 302.988), (-230.647, 303.051), (-230.531, 303.119),
    (-230.316, 303.318), (-230.137, 303.575), (-229.994, 303.878), (-229.825, 304.356), (-229.731, 304.863),
    (-229.725, 305.225), (-229.794, 305.637), (-230.306, 307.325), (-230.394, 307.825), (-230.394, 308.306),
    (-230.294, 308.762), (-230.141, 309.156), (-229.644, 309.95), (-229.531, 310.212), (-229.5, 311.6)]
assert ISLAND[-1] == WALL_FOOT and ISLAND[0] == WALL_TOP
A.solid(ISLAND, "slime", skin="jardin_island")
A.ledge(-266.0, -225.0, 333.6, "rock", t=0.6, skin="jardin_terrace")  # THE TERRACE: moss, 41 m of it. The catch under 4.7 and 4.8
# Its mossy lip over the snail wall's top edge, as the terrace's skin draws it (down to 332.7, out to x -224.6): grip,
# the dry edge you pull up onto from the top snail (note 194).
A.solid([(-225.06, 332.7), (-224.6, 332.75), (-224.6, 333.0), (-225.0, 333.0)], "rock", skin="jardin_terrace")

# ---------------------------------------------------------------- 4.2 Lianas (D3, miss S)
# Four vines 5 m apart under the island, over the foot of the ramp. A fall lands on 4.1's floor
# (vines 1 and 2) or slides down the ramp to it (3 and 4). L2 is a bracket shelf: the ramp runs on
# under it with 2.7 m to spare at its east end.
for i, x in enumerate((-263.3, -258.3, -253.3, -248.3)):
    A.rope("liana%d" % i, (x, 288.0), 9.5, kind="vine")  # y 278.5 .. 288
A.ledge(-244.5, -240.5, 277.5, "gill", t=0.6, skin="jardin_saucer_4")  # L2
A.challenge("4.2", "Lianas", (-266.5, 276.0), 3, "S",
            moves=[["reach", [-264.5, 277.6], [-263.3, 278.6]],
                   ["fling", [-248.3, 279.5], [-243.5, 277.5], "F2"]])
A.cam((-268, 262, -240, 290), half_h=9.0, bias=(0.0, -2.0))

# ---------------------------------------------------------------- 4.3 El Ascensor de Esporas (D2, miss B)
# Step off L2's east edge into the spores. Two wind boxes make a float, not a rocket:
#   y 277.3 .. 285.0: 3.70 up (0.91 more than gravity)
#   y 285.0 .. 292.5: 2.00 up (0.79 less than gravity)
# The engine tests your middle against each box grown by 0.4 m, so the two overlap for 0.8 m and add
# there. Worked with that: your middle starts at y 278.4 (standing on L2), passes y 285.4 at 4.0 m/s,
# leaves the top box (y 292.9) at 2.0 m/s and tops out at y 293.6: 15 m of float. Then it sinks and
# bobs about y 285. The three vines' ends are at y 291.5; L3's lip (y 295) is just out of reach
# without them. Drift out of the column and it's the ramp, all the way to 4.1.
# THE MUSHROOM BUTTON (note 227, Parker 12-05: "you get soft locked here if you dont make the jump sometimes. Make it so
# there is a little mushroom button on the launch platform that you press and it turns on the animations, spores, and
# wind. The wind lasts for 10 seconds before it turns off again"): a little red toadstool on L2, between where 4.2's
# fling lands you and the step-off. Stand on it (0.7 s) or grab it and it sinks 0.15 m; the two wind boxes blow only
# while it is down, 10 s, then it rises and the column stops: a climber left bobbing in it falls out to the ramp.
# (The model is `jardin_button_toadstool` at 0.8: the frog's stool's own outline, which is this solid, with a red cap and
# pale spots: note 292, Parker 12-11.) From pressing it to the vines' ends is about 8 s of the 10.
BUTTON = (-242.4, 277.5)
BUTTON_S = 0.8
_stool = [(-0.247, 0.28), (-0.217, 0.422), (-0.121, 0.489), (0.0, 0.5), (0.121, 0.489), (0.217, 0.422), (0.25, 0.284),
          (0.119, 0.271), (0.127, 0.0), (-0.127, 0.0), (-0.119, 0.271)]
A.mover("spore_button", BUTTON, [([(x * BUTTON_S, y * BUTTON_S) for x, y in _stool], "gill")],
        {"type": "path", "pts": [list(BUTTON), [BUTTON[0], BUTTON[1] - 0.15]], "speed": 2.0, "mode": "once", "trigger": "board",
         "grab_starts": True, "reset": 10.0, "timer": True}, model="jardin_button_toadstool", model_scale=BUTTON_S)
A.wind((-240.3, 277.3, -235.7, 285.0), (0.0, 3.70), look="spores")
A.zones[-1]["while"] = {"mover": "spore_button", "home": False}
A.wind((-240.3, 285.0, -235.7, 292.5), (0.0, 2.00), look="spores")
A.zones[-1]["while"] = {"mover": "spore_button", "home": False}
for i, x in enumerate((-239.4, -237.9, -236.4)):
    _lv = A.rope("lift%d" % i, (x, 301.5), 10.0, kind="vine")  # y 291.5 .. 301.5
    _lv["gold_end"] = 1.0  # (its last metre furred gold with spores: a4_dress item 8)
A.ledge(-235.5, -230.5, 295.0, "gill", t=0.6, skin="jardin_saucer_5")  # L3
A.challenge("4.3", "El Ascensor de Esporas", (-241.5, 277.5), 2, "B",
            moves=[["reach", [-236.4, 294.6], [-235.5, 295.0]]])
A.cam((-246, 270, -228, 304), half_h=11.0, bias=(0.0, 4.0))

# ---------------------------------------------------------------- 4.4 Rebote Doble (D4, miss B)
# Cap, vine, wall cap, ledge. Step off L3's east edge: you fall 2.7 m onto cap 1 (arriving at about
# (0, -3.7)). It throws you at a vine hung in mid-air; your own speed swings the vine east; let go at
# the end of that swing and you drop onto the cap that grows out of the far wall, which throws you
# back OVER the vine's root to L4.
#   cap 1 (-229.0, 292.3), leans 15.4 E, power 7.56 -> leaves at (2.96, 7.03): rises 8.85. It meets the
#     vine (x -221, 8 m on) after 2.7 s, 8.8 m up, just past the top of its arc, moving at (2.96, -0.5)
#   on the vine (hands about 6 m under its root) 2.96 m/s swings you out about 40 degrees: 3.8 m east
#   wall cap (-216.6, 299.2), leans 10.3 W, power 9.51 -> a body dropped on it at (0, -3.5) leaves at
#     (-2.33, 9.24): rises 15.3, clears the vine's root (y 308) by 4 m, and comes down on L4 (11.4
#     across, 11.8 up) after 4.9 s at (-2.33, -4.4)
# The D4: the wall cap keeps your sideways speed. Let go of the vine while it still swings east at
# 1 m/s and you leave at (-1.4, 9.1): 4.6 m short, into the ramp. Let go on the way back and you go long
# into the snail wall, which drops you on L4. And the wall cap is 2.6 m: its edges miss L4 (2.6 m).
# (The wall cap's face is tipped 10 degrees, not upright: an upright face would throw you flat,
# straight back into the vine you just left.)
V44 = (0.0, -3.7)
l1, p1, _v = throw(V44, 8.0, 8.8, 2.7)
cap(-229.0, 292.3, 3.0, l1, p1, name="4.4 cap", v_in=V44)
# The vine's root: a knot of wood in the air. BOTH SIDES OF IT HOLD (note 230, Parker 12-05: "at the top of this rope, you
# cannot grab both sides of this little roots, make both sides grabable"): it was a 0.8 x 0.3 beam, the knot's pale west
# end only; the dark collar on its east end, where the arch comes down into it (up to 308.8), was drawing. Now the
# solid is the knot's own outline, traced from `jardin_root_knot` (its skin, drawn at its made size from (-221.1, 308.05)):
# the pale end west of the vine and the collar east of it, all held. (It tops out at 308.8: the wall cap's throw back to
# L4 clears it by 3 m.)
A.solid([(-221.508, 308.205), (-221.484, 308.268), (-221.379, 308.33), (-221.039, 308.385), (-220.958, 308.75),
         (-220.879, 308.795), (-220.786, 308.793), (-220.701, 308.741), (-220.67, 308.665), (-220.681, 308.522),
         (-220.736, 308.244), (-220.719, 308.136), (-220.755, 308.089), (-220.93, 308.024), (-221.129, 308.033),
         (-221.321, 307.998), (-221.459, 308.068)], "root", skin="jardin_root_knot")
A.rope("rebote", (-221.0, 308.05), 10.0, kind="vine")  # y 298 .. 308
VW = (0.0, -3.5)
lw, pw, _v = throw(VW, -11.4, 11.8, 4.9)
cap(-216.6, 299.2, 2.6, lw, pw, name="4.4 wall", v_in=VW)
A.solid([(-215.2, 297.0), (-215.2, 300.2), (-216.2, 298.6)], "wet", skin="jardin_wall_cap_elbow")  # the bracket it grows on
A.ledge(-229.5, -226.7, 311.0, "gill", t=0.6, skin="jardin_saucer_l4")  # L4: 2.6 m, the snail wall at its back
A.challenge("4.4", "Rebote Doble", (-233.0, 295.0), 4, "B")
A.cam((-237, 282, -212, 320), half_h=14.0, bias=(2.0, 2.0))

# ---------------------------------------------------------------- 4.5 La Baba (D3, miss B)
# The island's east face: 21.9 m of slime leaning out 12 degrees over 4.4. Five snails crawl it, each
# 2.2 m up and 2.2 m down, resting 1.6 s at each end (13 s for the round). Odd and even snails are half
# a round apart, so when one rests at its top the next rests at its bottom, shell centres 2.3 m apart
# (a 1.3 m reach, shell to shell). The shell is the only grip. Fall from the first two and L4 is under
# you; fall from higher and the lean puts you past L4's edge: the ramp, and 4.1.
_u = ((WALL_TOP[0] - WALL_FOOT[0]) / 21.868, (WALL_TOP[1] - WALL_FOOT[1]) / 21.868)  # up the wall
_n = (_u[1], -_u[0])  # out of the wall
_tilt = math.degrees(math.atan2(_u[1], _u[0]))
SNAIL_ROUND = 2.0 * (2.2 / 0.45 + 1.6)
# THE TOP SNAIL STOPS SHORT OF THE LIP (note 194, Parker 11-28: "fix this clipping issue with the snail"): its
# model's eye stalks stand 1.23 m over its point, so at the top of a 2.2 m crawl from 19.2 they went 1.07 m up into
# the terrace's mossy lip (measured on the two meshes, in the snail's own depth). Its crawl is 19.2 to 20.2 now, the
# stalks' tips 0.40 m clear of the lip and its corner (the Director's frames, 11-29: at 0.10 they still read as
# touching it), and it goes slower, so its round is still SNAIL_ROUND: it meets snail 4 at the bottom on the same
# beat (shells 2.3 m apart, as before). From its shell at the top, 1.82 m up to the terrace's mossy lip (below).
SNAIL_RUN = [2.2, 2.2, 2.2, 2.2, 0.7]
for i in range(5):
    s0 = 1.2 + 4.5 * i
    run = SNAIL_RUN[i]
    lo = (WALL_FOOT[0] + _u[0] * s0, WALL_FOOT[1] + _u[1] * s0)
    hi = (lo[0] + _u[0] * run, lo[1] + _u[1] * run)
    A.mover("snail%d" % (i + 1), lo, [
        (ngon(_n[0] * 0.7, _n[1] * 0.7, 0.5, 10), "shell"),  # the shell: the hold
        (box_pts(_n[0] * 0.17, _n[1] * 0.17, 1.9, 0.34, _tilt), "slime"),  # the foot, on the wall
        (ngon(_u[0] * 1.0 + _n[0] * 0.38, _u[1] * 1.0 + _n[1] * 0.38, 0.24, 6), "slime"),  # the head
    ], {"type": "path", "pts": [list(lo), list(hi)], "speed": round(0.45 * run / 2.2, 4), "mode": "pingpong", "wait": 1.6,
        "phase": (SNAIL_ROUND / 2.0) * (i % 2)}, model="snail_wall")
_s1 = (WALL_FOOT[0] + _u[0] * 3.4 + _n[0] * 0.7, WALL_FOOT[1] + _u[1] * 3.4 + _n[1] * 0.7)  # snail 1's shell, at its top
_s2 = (WALL_FOOT[0] + _u[0] * 5.7 + _n[0] * 0.7, WALL_FOOT[1] + _u[1] * 5.7 + _n[1] * 0.7)  # snail 2's, at its bottom
_s5 = (WALL_FOOT[0] + _u[0] * 19.9 + _n[0] * 0.7, WALL_FOOT[1] + _u[1] * 19.9 + _n[1] * 0.7)  # snail 5's, at its top
A.challenge("4.5", "La Baba", (-228.0, 311.0), 3, "B",
            moves=[["reach", [-228.4, 312.3], [-228.57, 313.1]],
                   ["reach", [_s1[0] + _u[0] * 0.5, _s1[1] + _u[1] * 0.5], [_s2[0] - _u[0] * 0.5, _s2[1] - _u[1] * 0.5]],
                   ["reach", [round(_s5[0], 3), round(_s5[1], 3)], [-224.8, 332.75]]])
A.cam((-233, 308, -219, 337), half_h=8.0, bias=(1.0, 2.0))

# The east garden (y 318): where a fling off the giant mushroom's rim comes down if it goes wide.
# The way back is a root arm over its west lip: hang from its end and drop-fling to L4 (9.4 m across,
# 10.5 m down: 3.2 m/s).
A.ledge(-215.2, -212.0, 318.02, "rock", t=0.3, skin="jardin_floor_garden")  # (the far wall's slab ends a hair above the floor: cover its top with moss; 11-26: it wears the east garden floor's skin, not the fitted kit's plank; 11-29: its top down from 318.08 to the slab's own 318.02, as the floor's model stops at 318.0 and the climber stood 8 cm over it: note 189's maker)
# (12-16, the look pass: the arm is one bowed living root now, its maker's held outline: the same hold line, y 321.32 .. 321.68, and the
# same tip, x -218.6; only the square corner at its elbow went. Not yet tested in play.)
A.solid([(-218.6, 321.32), (-217.075, 321.32), (-216.575, 321.36), (-216.075, 321.43), (-215.575, 321.42), (-215.325, 321.36), (-215.075, 321.22),
          (-214.825, 320.94), (-214.575, 320.42), (-214.495, 320.1), (-214.515, 319.6), (-214.615, 319.1), (-214.745, 318.6), (-214.825, 318),
          (-214.035, 318), (-214.055, 318.6), (-214.095, 319.1), (-213.995, 319.6), (-214.015, 320.1), (-214.055, 320.6), (-214.405, 321.1),
          (-214.575, 321.34), (-214.825, 321.55), (-215.075, 321.67), (-215.325, 321.76), (-215.825, 321.81), (-216.325, 321.75), (-217.075, 321.68),
          (-218.6, 321.68)], "root", skin="jardin_root_arm")
# THE FROG'S HUT HAS A REAL ROOF (note 41; Parker 11-13: "its roof is solid"): moss on the old
# stalk's cap, a low dome, kind "rock" (it grips; it does not throw). Hollow underneath: the hut's
# room has 2.6 m of headroom (318 .. 320.6); its eaves 2.1 m over the floor, reached from outside
# the door. The hut itself is the dress's.
A.solid([(-207.9, 320.1), (-207.0, 320.6), (-204.0, 320.6), (-203.1, 320.1), (-203.3, 321.0), (-204.06, 321.68),
         (-205.5, 321.9), (-206.94, 321.68), (-207.7, 321.0)], "rock", skin="jardin_hut_roof")
# THE BIG BUG (note 193, Parker 11-28: "Put a big ol bug here looking to the left. If you touch him, he head butts you
# to the left"): the maker's `jardin_big_bug` at the floor's east end, facing west, his rear 0.3 m off the east wall (so
# nothing lodges behind him), his head at x -193. Solid and slick, his back no hold; touch him from the front, the top
# or behind and he butts you west at 7 m/s and a little up (2), not knocked out, then rests 1 s. A butt along the floor
# carries you toward the hut, whose roof's east eave stops you. (CODE-THINGS' helper; the numbers are its defaults.)
A.big_bug("bicho_grande", -191.45, 318.0)

# ---------------------------------------------------------------- 4.6 El Hongo Gigante (D4, miss B)
# It stands on the terrace: a slick stalk (painted, behind you), a cap 19 m across. Only three things on it grip: the cream
# gills hanging under the east half, the pale brim of the east rim, and the warts up its shoulder.
# Hand over hand out along the gills (1.4 m apart), past the terrace's edge, to a knot on the end of
# a slime strand that droops 1 m outside the rim. Swing on the knot and let go on the way UP: out
# round the rim and back in onto the brim (1.6 m of grip). Then the warts, 1.5 m apart up a 46 degree
# slime shoulder, to the dry crown.
#   the fling: knot (-221.5, 336.6) to the brim (-223.4, 340.25): 1.9 across, 3.65 up: 4.65 m/s (F2).
#   Worked: let go 1.25 m east of the knot moving (-1.5, 5.0): the body passes the rim's tip at
#   y 341.3 and tops out at 341.5 over the brim.
# Let go late and you fly east: the east garden catches you (y 318), or nothing does.
A.solid([(-241.5, 339.2), (-233.0, 341.0), (-231.0, 341.0), (-222.5, 339.2), (-222.5, 340.0), (-224.1, 340.0),
         (-230.0, 346.2), (-234.0, 346.2), (-241.5, 340.0)], "slime", skin="jardin_giant_cap")  # the cap: wet, but for what follows
# (Its stalk is a dark wet CARD behind the climb, not a solid: a solid stalk would wall the terrace
# in two and strand anyone the terrace catches west of it.)
# (the crown is dry cream now, kind "gill": orange means a cap that throws, and it doesn't)
A.ledge(-234.0, -230.0, 346.5, "gill", t=0.3, skin="jardin_giant_crown")  # the crown: dry, the rest after the fling
A.ledge(-224.1, -222.5, 340.25, "gill", t=0.25, skin="jardin_giant_cap")  # the brim: the landing
GILLS = [(-230.2, 335.5), (-228.8, 335.9), (-227.4, 336.3), (-226.0, 336.6), (-224.6, 336.8), (-223.2, 336.9)]
for gx, gy in GILLS:
    top = 341.0 - (gx + 231.0) * (1.8 / 8.5)
    if gx > -224.0:  # the last gill grips only at its foot (1.1 m): from higher a hand could go round the rim
        A.box(gx, gy + 0.55, 0.2, 1.1, "gill", skin="jardin_giant_cap")
        A.box(gx, (gy + 1.1 + top) / 2 + 0.05, 0.12, top - gy - 1.0, "slime", skin="jardin_giant_cap")
        continue
    A.box(gx, (gy + top) / 2 + 0.1, 0.2, top - gy + 0.2, "gill", skin="jardin_giant_cap")  # a gill: a hanging cream slat
A.beam((-222.5, 339.5), (-221.55, 336.9), t=0.14, kind="slime", skin="jardin_giant_cap")  # the strand
A.hold(-221.5, 336.6, r=0.26, kind="gill", skin="jardin_giant_cap")  # the knot: the launch
_sh = (-0.689, 0.724)  # up the east shoulder, from the brim to the crown (8.56 m)
WARTS = [(-224.1 + _sh[0] * s + 0.07, 340.0 + _sh[1] * s + 0.07) for s in (1.3, 2.8, 4.3, 5.8, 7.2)]
# (Note 44: two little mushrooms on the shoulder, not five: the second and the fourth stay.)
for (wx, wy), _sk in ((WARTS[1], "jardin_shoulder_mushroom"), (WARTS[3], "jardin_shoulder_mushroom_b")):  # (11-26: two caps, each its own shape)
    A.hold(wx, wy, r=0.27, kind="gill", skin=_sk)
A.challenge("4.6", "El Hongo Gigante", (-229.0, 333.6), 4, "B",
            moves=[["reach", list(GILLS[0]), list(GILLS[1])], ["reach", list(GILLS[4]), list(GILLS[5])],
                   ["reach", list(GILLS[5]), [-221.5, 336.6]],
                   ["fling", [-221.5, 336.6], [-223.4, 340.25], "F2"],
                   # (with two mushrooms, not five, the shoulder is three lunges, 2.6, 3.0 and 3.0 m: past
                   # a reach, so flings up the slime from hold to hold)
                   ["fling", [-224.1, 340.25], list(WARTS[1]), "F2"], ["fling", list(WARTS[1]), list(WARTS[3]), "F2"],
                   ["fling", list(WARTS[3]), [-230.0, 346.5], "F2"]])
A.cam((-236, 330, -212, 350), half_h=11.0, bias=(3.0, -3.0))

# ---------------------------------------------------------------- 4.7 Trampolin en Cadena (D4, miss B)
# A shaft between two hanging masses of slime, over the giant's west shoulder. Three roots hang under
# the east mass: go out along them from the crown and DROP from the last (2.2 m: you arrive on cap 1
# at about (0, -3.5)). Then five caps, wall to wall:
#   1 (-235.6, 345.3) leans 18.3 W, power 4.98 -> (-2.61, 4.38): rises 3.44, 6.0 across 2.7 up in 2.3 s
#   2 (-241.6, 348.0) leans 31.0 E, power 5.23 -> (+1.68, 5.09): rises 4.64, 4.2 across 4.0 up in 2.5 s
#   3 (-237.4, 352.0) leans 27.1 W, power 5.08 -> (-1.75, 4.81): rises 4.15, 4.2 across 3.5 up in 2.4 s
#   4 (-241.6, 355.5) leans 27.6 E, power 5.07 -> (+1.75, 4.81): the same, mirrored
#   5 (-237.4, 359.0) leans 35.8 W, power 5.62 -> (-3.03, 4.74): rises 4.03, 8.8 across 2.0 up in 2.9 s,
#     over the west mass's corner with 2.9 m to spare, onto L7
# Each cap keeps the sideways speed you bring and adds its own: land 0.5 m off the middle of one and
# you are 0.5 m off the next; slide onto cap 1 off the crown instead of dropping and you go 3 m long.
# A miss falls on the west shoulder (39.6 degrees of slime), off the rim and onto the terrace.
# THE TWO MASSES GROWN, NOT CUT (note 245, the look-around pass of 12-09: the scene review's "near-black boxes with plumb
# sides, square corners and dead-level bottoms"): the maker's re-made `jardin_stalactite_mass` and `jardin_spur` (12-09,
# r4 8.5) and their held outlines (`Top Dog Kit\build\<stem>_held_outline.json`, counter-clockwise). Held, the maker's
# design checks each: the spur's L7 top at 361 (-249 .. -242.8), its west face at -249 from 352.3 up (the pit's climb
# root), its east face within 0.07 m of -242.8 and never east of it where caps 2 and 4 grow, its foot never under 344.5;
# the mass's west face at -236 where caps 3 and 5 grow, the three root ends' seats at 350.5 .. 350.58, its east face not
# past -230 under 352, its top in the roof at 370.5.
MASS47 = [
    (-236, 370.5), (-235.885, 369.474), (-235.644, 368.226), (-235.569, 367.467), (-235.602, 366.722),
    (-235.742, 365.715), (-235.723, 364.721), (-235.744, 364.233), (-235.927, 362.729), (-235.969, 361.973),
    (-236, 357.822), (-235.85, 356.622), (-235.773, 355.128), (-235.81, 354.374), (-236, 352.385), (-236, 350.969),
    (-235.964, 350.738), (-235.908, 350.629), (-235.824, 350.558), (-235.596, 350.506), (-235.02, 350.502),
    (-234.603, 350.652), (-234.208, 350.503), (-233.756, 350.502), (-233.413, 350.634), (-233.257, 350.661),
    (-233.097, 350.631), (-232.78, 350.502), (-232.401, 350.502), (-232.256, 350.559), (-232.116, 350.676),
    (-231.662, 351.322), (-231.537, 351.413), (-231.416, 351.443), (-231.312, 351.422), (-231.207, 351.353),
    (-230.763, 350.835), (-230.663, 350.786), (-230.514, 350.783), (-230.363, 350.864), (-230.227, 351.008),
    (-230.119, 351.199), (-230.048, 351.416), (-229.896, 353.694), (-229.924, 354.304), (-230.125, 355.954),
    (-230.179, 356.856), (-230.137, 357.753), (-229.894, 359.848), (-229.873, 360.745), (-229.944, 361.654),
    (-230.151, 363.154), (-230.194, 363.754), (-230.183, 364.336), (-230.114, 364.884), (-230.003, 365.386),
    (-229.491, 366.724), (-229.272, 367.519), (-229.141, 368.723), (-229.1, 370.5)]
SPUR = [
    (-249, 361), (-249, 352.274), (-249.122, 351.402), (-249.141, 350.775), (-249.085, 350.123), (-248.946, 349.288),
    (-248.883, 348.645), (-248.883, 348.202), (-248.935, 347.591), (-248.923, 347.209), (-248.524, 344.947),
    (-248.392, 344.627), (-248.303, 344.544), (-248.187, 344.503), (-246.731, 344.51), (-246.574, 344.61),
    (-246.392, 344.904), (-246.227, 344.969), (-246.056, 344.903), (-245.893, 344.606), (-245.738, 344.509),
    (-243.984, 344.513), (-243.77, 344.666), (-243.408, 345.231), (-243.169, 345.442), (-243.038, 345.604),
    (-242.891, 345.895), (-242.821, 346.202), (-242.916, 348.706), (-243.071, 351.504), (-243.037, 352.373),
    (-242.919, 353.618), (-242.884, 354.584), (-242.923, 356.523), (-243.04, 358.022), (-243.055, 358.735),
    (-242.988, 359.529), (-242.81, 360.36), (-242.8, 361)]
A.solid(MASS47, "slime", skin="jardin_stalactite_mass")  # the east mass, from y 350.5 into the roof
assert SPUR[0] == (-249.0, 361.0) and SPUR[-1] == (-242.8, 361.0)
A.solid([(-249.0, 360.4)] + SPUR[1:-1] + [(-242.808, 360.4)], "slime", skin="jardin_spur")  # the west mass, to 360.4
A.solid([(-249.0, 360.4), (-242.808, 360.4), (-242.8, 361.0), (-249.0, 361.0)], "rock", skin="jardin_spur")  # L7, on its top
ROOTS47 = [(-232.6, 348.4), (-233.9, 348.9), (-235.2, 349.4)]  # the last is 2.2 m by hand from cap 3: out of reach
ROOT_END_SKINS = ["jardin_root_end", "jardin_root_end_b", "jardin_root_end_c"]  # (11-26: three living root ends, not the fitted kit's orange segments)
for (rx, ry), _sk in zip(ROOTS47, ROOT_END_SKINS):
    A.box(rx, (ry + 350.6) / 2, 0.2, 350.6 - ry, "root", skin=_sk)
V47 = (0.0, -3.5)
lean, power, v = throw(V47, -6.0, 2.7, 2.3)
cap(-235.6, 345.3, 2.4, lean, power, name="4.7 c1", v_in=V47)
CHAIN = [((-241.6, 348.0), 4.2, 4.0, 2.5), ((-237.4, 352.0), -4.2, 3.5, 2.4), ((-241.6, 355.5), 4.2, 3.5, 2.4),
         ((-237.4, 359.0), -8.8, 2.0, 2.9)]
for i, (at, dx, dy, T) in enumerate(CHAIN):
    v_arrive = v
    lean, power, v = throw(v_arrive, dx, dy, T)
    cap(at[0], at[1], 2.4, lean, power, name="4.7 c%d" % (i + 2), v_in=v_arrive)
A.challenge("4.7", "Trampolín en Cadena", (-232.0, 346.5), 4, "B",
            moves=[["reach", list(ROOTS47[0]), list(ROOTS47[1])], ["reach", list(ROOTS47[1]), list(ROOTS47[2])]])
A.cam((-251, 336, -229, 368), half_h=14.0, bias=(-2.0, 2.0))

# ---------------------------------------------------------------- 4.8 La Escuela de los Ojos (D2, miss A)
# THE EYES' SCHOOL (notes 196 and 198, Parker 11-28: "we are going to change it to be a little safe area that is a bridge
# of the eyes. So you learn how to bounce over it using the eyes and if you fall you land in a spot that lets you climb
# back up and try again on the right"). The rope bridge and its two gusts are gone. From L7 west to L8, 14 m: four eyes
# in a row, each a little under the ledges, and over each a root hanging from the roof, its end 2.2 m above the eye and
# 0.6 m west of its middle (4.9's eye A, the same rule taught in safety). Slide down a root: your feet find its eye
# with your middle 0.6 m west and 1.3 m above its centre, and it throws you about 22 degrees west of straight up
# (tests/peak_a4_eyes_probe, a real climber let go 0.15 m either side of each root: 16 to 29 degrees). Each throw
# carries you onto the next root's line, your middle crossing it at 361.4 to 363.4, and you catch it. The last eye
# throws a little softer (4.8: its arc tops out under the low roof of 4.9, y 365), onto L8. Under it all, THE PIT: a
# mossy floor 7 m down (top y 354), from the spur's foot west to
# a lip under L8, and on the right the way back up: three root holds up the spur's west face to L7's lip.
# (Why roots: the eyes throw you straight away from their middle, so arriving from the east your first touch is on
# the eye's east side and it throws you back east. Eye to eye with nothing between, a sweep of 28 launches through four
# eyes made it across once. Each eye's own root sets where you touch it, every time.)
# (The first eye stands 1.6 m out from the spur so the climb back up its face passes it at 0.9 m and more, out of its
# reach; a root knob on L7's west lip is the hand you lean out from to the first root.)
# (The frames, 11-29: four identical eyes at one height and four even poles read as made. Each eye its own size,
# 0.55 .. 0.66 round (10% either side), and height, 358.45 .. 358.75; each root its own x (still 0.6 west of its
# eye) and its own foot, 2.0 .. 2.6 m over its eye: a root that ends higher only drops you a little further onto the
# same spot. The probe re-run with these numbers.)
# (Scene review r2, 11-29: "the vines are still four straight gold poles at even spacing". A physics vine hangs
# plumb, so each root is now two parts: its upper part a real hanging root, `jardin_root_hang` (it leans and kinks
# once), coming down out of the roof at its own lean and length, and from its tip the vine you catch, down to its
# foot over its eye. The vines' x are where the eyes' rule wants them.)
# (Scene review r3: the roots didn't read at the game camera and the spacing was near even. The upper roots are the
# thicker `jardin_mother_root` now (one bend, a bulge low down), leaning harder; the spacings 2.9, 3.8 and 3.1.)
ESC_ROOTS = [-251.3, -254.2, -258.0, -261.1]  # each root's x (its vine's, where it has one); its eye is ESC_OFF east of it
ESC_LEAN = [-12.0, -9.0, 8.0, -12.0]  # each upper root's lean (deco rot, degrees; + its tip east of its top; note 233: the east one's top leans east now, off the long throw's line)
ESC_SCALE = [0.34, 0.31, 0.37, 0.33]  # each upper root's scale (made 14 m long: 4.3 .. 5.2 m)
ESC_Y = [358.75, 358.45, 358.7, 358.6]  # each eye's height: about 2.4 m under the ledges
ESC_R = [0.63, 0.55, 0.66, 0.58]  # each eye's size (0.6 is the kit's)
ESC_FOOT = [2.5, 2.0, 2.6, 2.2]  # each root's foot, metres over its eye
ESC_LONG = 7.8  # the first eye's throw, east vine to west vine (note 233)
ESC_POWER = [ESC_LONG, 5.0, 5.0, 4.8]  # (the first the long throw to the far vine, note 233; the last onto L8)
ESC_OFF = [0.68, 0.6, 0.6, 0.6]  # each eye's x east of its root's vine (note 233: the first a little more, so a drop from the vine's middle is thrown about 25 degrees, the middle of the long throw's window)
ESC_EYES = [(rx + off, ey) for rx, off, ey in zip(ESC_ROOTS, ESC_OFF, ESC_Y)]
# TWO VINES, THE ROOTS THEY HANG FROM SOLID (note 233, Parker 12-05: "make the roots that the ropes are coming out of
# solid. Not grabbable but solid. Remove the 2 middle ropes as well, so only 2 ropes remain, the one on far left and right
# stay"). The vines from the east and west roots stay (escuela_r0, escuela_r3); the two middle vines are gone. The two roots
# with vines are solid now, slick (kind "wet": a body is stopped, no hand holds), each its drawn outline traced from
# `jardin_mother_root` at its lean and scale (ESC_SOLID: the split tip closed, so there is no pocket). The two middle roots
# have nothing hanging from them: they hang a little behind the play space (z ESC_BACK), out of the long throw's arc,
# where nothing passes through them.
# THE CROSSING NOW: slide down the east vine onto the first eye as before; it throws you harder (ESC_LONG, the eye 0.68 m
# east of the vine, ESC_OFF), 9.8 m in one arc over the two middle eyes (topping out at 366.4 .. 368, under the roof),
# onto the west vine. Measured 12-08 (a real limp climber let go under the east vine's end, as the eyes probe does):
# let go 0.15 west of the vine to 0.08 east of it and you are thrown 32 .. 22 degrees and meet the west vine at
# 365.8 .. 362.2 (the top of that span strikes its slick root and drops down the vine); 0.15 east (19 degrees) falls
# short. So it is one throw, a touch less forgiving than the four short hops were: drop from the vine's middle or a
# little west of it. Miss and you come down on the middle eyes or into the pit, and climb back up.
ESC_BACK = -1.7
ESC_SOLID = {
    0: [(-251.49, 365.39), (-251.04, 367.43), (-250.84, 368.01), (-250.75, 368.46), (-250.79, 368.64), (-250.6, 369.39),
        (-250.56, 370.05), (-250.21, 369.98), (-250.54, 367.91), (-250.85, 366.94), (-250.92, 366.45), (-251.01, 366.34),
        (-251.11, 365.31)],
    3: [(-261.28, 365.52), (-260.85, 367.5), (-260.66, 368.06), (-260.57, 368.5), (-260.6, 368.68), (-260.42, 369.4),
        (-260.38, 370.05), (-260.04, 369.98), (-260.36, 367.97), (-260.67, 367.03), (-260.73, 366.55), (-260.82, 366.45),
        (-260.92, 365.45)],
}
for i, (rx, (ex, ey), ep) in enumerate(zip(ESC_ROOTS, ESC_EYES, ESC_POWER)):
    _L = 14.0 * ESC_SCALE[i]
    _th = math.radians(ESC_LEAN[i])
    _tip_y = round(370.0 - _L * math.cos(_th), 3)
    _top_x = round(rx - _L * math.sin(_th), 3)
    A.deco("jardin_mother_root", _top_x, 370.0, z=0.0 if i in ESC_SOLID else ESC_BACK, rot=ESC_LEAN[i], scale=ESC_SCALE[i], size=(1.36, 14.0, 1.1), tone="root",
           skin=i in ESC_SOLID)  # (origin: its top, in the roof; the two with vines are the look of their solids)
    if i in ESC_SOLID:
        A.solid(ESC_SOLID[i], "wet", skin="jardin_mother_root")  # (its look is the deco above: the solid is not drawn)
        A.rope("escuela_r%d" % i, (rx, _tip_y), round(_tip_y - (ey + ESC_FOOT[i]), 3), kind="vine", look="vine")  # from the root's tip down to its foot over its eye (look "vine": a knotted pale stem with tufts, note 198 r3)
    A.puff(ex, ey, ESC_R[i], ep, respawn=4.0)
    A.light(ex, ey, color="#D8FF7A", rng=3.5, energy=0.9, z=0.9)
ARCS.append(("4.8 long", -25.0, ESC_LONG, (-ESC_LONG * math.sin(math.radians(25.0)), ESC_LONG * math.cos(math.radians(25.0)))))
ARCS.append(("4.8 eye", -25.0, 5.0, (-5.0 * math.sin(math.radians(25.0)), 5.0 * math.cos(math.radians(25.0)))))
ARCS.append(("4.8 last", -25.0, 4.8, (-4.8 * math.sin(math.radians(25.0)), 4.8 * math.cos(math.radians(25.0)))))
A.hold(-249.7, 361.1, r=0.22, kind="root", skin="jardin_pit_climb_root")  # the knob on L7's west lip: lean out from it to the first root
# THE PIT: moss on a sling of root and mycelium from the spur's foot to under L8, its west end turned up in a lip
# so nothing rolls off into the west hall (the hall's 100 m drop is 4.9's). Its look is `jardin_pit_sling` (landed 11-29;
# its ties grow up into L8's root loop, past the solid: SKIN flags it, knowingly), the root up the spur
# `jardin_pit_climb_root` (it runs the full 7 m, its grabs at the knob and the three holds: SKIN flags it too).
A.solid([(-267.0, 355.6), (-266.2, 355.6), (-265.0, 354.4), (-252.0, 354.0), (-249.0, 354.2), (-249.0, 352.6),
         (-258.0, 352.3), (-265.5, 352.9), (-267.0, 354.0)], "rock", skin="jardin_pit_sling")  # (the maker's sling, landed 11-29)
PIT_CLIMB = [(-249.3, 355.9), (-249.3, 357.6), (-249.3, 359.3)]  # root holds up the spur's west face: the way back to L7
for hx, hy in PIT_CLIMB:
    A.hold(hx, hy, r=0.22, kind="root", skin="jardin_pit_climb_root")  # (grabs on the maker's climb root)
# THE CLIMB ROOT IS SOLID TO ITS DRAWING (note 232, Parker 12-05: "fix the collision on this root thing to match its
# geometry better, you go through it right now"): it was the four knobs only, the trunk, the hook over L7's lip and the
# foot drawing. Now the root's own outline, traced from `jardin_pit_climb_root` where it stands (a4_dress: (-249.3, 354),
# its made size), cut at the spur's face (x -248.98: its little side roots go into the spur's slime) and at the sling's
# moss (353.95): the foot flaring over the moss, the trunk up the face with its knobs, the hook curling over the lip. The
# hook's eye (a slot 0.35 m wide closed by the spur's corner, where the picture's climber was stuck) is filled: no pocket
# (note 277). Grip all over, the knobs still the best holds; the hook's top (361.34) is the lip's handhold, as the knob is.
A.solid([(-250.37, 354.11), (-249.52, 354.39), (-249.4, 354.62), (-249.21, 354.72), (-249.2, 355.62), (-249.41, 355.69),
         (-249.51, 355.87), (-249.46, 356.06), (-249.23, 356.19), (-249.29, 357.32), (-249.46, 357.44), (-249.51, 357.57),
         (-249.46, 357.76), (-249.28, 357.89), (-249.34, 359.02), (-249.51, 359.26), (-249.49, 359.4), (-249.37, 359.54),
         (-249.38, 359.72), (-249.84, 360.29), (-250.03, 360.84), (-249.98, 361.1), (-249.88, 361.24), (-249.74, 361.33),
         (-249.46, 361.34), (-248.98, 361.14), (-248.98, 354.01), (-249.08, 353.95), (-249.42, 353.95), (-249.46, 354.02),
         (-249.93, 353.95), (-249.99, 354.08), (-250.32, 354.01)], "root", skin="jardin_pit_climb_root")
A.ledge(-266.0, -263.0, 361.0, "root", t=0.6, skin="jardin_ledge_l8")  # L8
A.challenge("4.8", "La Escuela de los Ojos", (-246.0, 361.0), 2, "A",
            moves=[["reach", [-249.0, 361.0], [-249.7, 361.1]], ["reach", [-249.7, 361.1], [ESC_ROOTS[0], 361.5]],
                   # the way back up from the pit (the miss): floor, three root holds, L7's lip
                   ["reach", [-249.6, 354.1], list(PIT_CLIMB[0])], ["reach", list(PIT_CLIMB[0]), list(PIT_CLIMB[1])],
                   ["reach", list(PIT_CLIMB[1]), list(PIT_CLIMB[2])], ["reach", list(PIT_CLIMB[2]), [-249.0, 361.0]]])
A.light(-257.0, 355.5, color="#A6FF9A", rng=7.0, energy=0.7)  # (dim, so the pit's floor reads: the eyes' lights don't reach it)
A.cam((-267, 350, -244, 370), half_h=10.0, bias=(0.0, -3.0))

# ---------------------------------------------------------------- 4.9 Los Ojos (D4, miss A)
# The low dark ceiling over the west hall: 100 m of air under it, 4.1's floor at the bottom. Root knots
# on the ceiling, hanging roots, and seven puffballs that glow like eyes. A puff throws you straight
# away from its centre (peak_zones.gd: from the puff to your middle, every piece of you at `power`),
# so what it does depends on where you are when you touch it. Five are in the way. Two you need,
# because each hangs 4 m BELOW where you have to get to:
#   EYE A (-267.9, 359.5): slide down the root that hangs from the ceiling's edge (x -268.5, its end
#     at y 361.7). Your feet find the eye with your middle 0.6 m west and 1.3 m above its centre: thrown
#     25 degrees west of straight up at 7.2 -> (-2.9, 6.6): up 7.8 m into the dome, through the two
#     roots that hang there (x -273.4, -274.2, y 364.5 .. 372) at y 368, still rising.
#     Anything from 15 to 30 degrees crosses them (y 369.4 to 366.8). Flatter (35 and more) and your
#     feet meet the eye in the dome's mouth; straighter than 10 and it is the roof's edge.
#   EYE B (-278.8, 359.5): the same from the last root (x -279.4), at 7.0 -> (-2.9, 6.4): over the end
#     of the exit's sill (x -283.2, y 364) with 1.8 m to spare, topping out at y 368 under the diving
#     board, down onto the sill by the post. Two roots hang over the sill's end for a hand to find.
# Without the eyes: a fling from a dangling root's end, 5 m across and 3.5 m up (A) or 3.8 across and
# 4.3 up (B): 5 m/s off a rope, in the dark. The eyes are the way.
# (Parker 11-12: "its way too dark in here, it can be a little dim but not this". It was
# 0.85. Half that, as a first try: the puffballs light it now, and the game fades it in.)
A.dark((-282.0, 355.0, -262.0, 373.0), level=0.42)
A.rope("ojo_v0", (-266.5, 365.0), 2.4, kind="vine")  # the way up off L8
KNOTS = [(-267.5, 364.85), (-275.7, 364.85), (-277.0, 364.85), (-278.3, 364.85)]
KNOT_SKINS = ["jardin_ojo_knot", "jardin_ojo_knot_b", "jardin_ojo_knot_c", "jardin_ojo_knot_d"]  # (11-26: four root fists, a worn cream grab, not orange discs)
for (kx, ky), _sk in zip(KNOTS, KNOT_SKINS):
    A.hold(kx, ky, r=0.26, kind="root", skin=_sk)
A.rope("ojo_ra", (-268.5, 365.0), 3.3, kind="vine")  # down to y 361.7: the root over eye A
A.rope("ojo_ca0", (-273.4, 372.0), 7.5, kind="vine")  # the catch in the dome, y 364.5 .. 372
A.rope("ojo_ca1", (-274.2, 372.0), 7.5, kind="vine")
A.rope("ojo_rb", (-279.4, 365.0), 3.3, kind="vine")  # down to y 361.7: the root over eye B
A.rope("ojo_cb0", (-283.8, 378.0), 11.5, kind="vine")  # over the sill's end, y 366.5 .. 378
A.rope("ojo_cb1", (-284.6, 378.0), 11.5, kind="vine")
EYES = [(-267.9, 359.5, 7.2), (-278.8, 359.5, 7.0),  # A and B: the two you need
        (-276.4, 361.5, 5.0),  # under the second run of knots: let your legs hang and it finds you
        (-270.8, 369.6, 5.0),  # in the dome's roof: a throw that goes too straight up meets it
        (-271.6, 363.2, 5.0),  # in the dome's mouth: a flat throw meets it
        (-281.6, 361.8, 5.0),  # past eye B: the same (a 45 degree throw; a 25 degree one clears it by 1.3 m)
        (-264.6, 364.3, 4.0)]  # over L8: it only watches
for ex, ey, ep in EYES:
    A.puff(ex, ey, 0.6, ep, respawn=4.0)
    A.light(ex, ey, color="#D8FF7A", rng=3.5, energy=0.9, z=0.9)
# STRAY EYES UNDER THE DOME (note 238, Parker 12-05: "add some random eye balls in this area that you might hit"): four
# more, low on the brow's face (its ragged foot is at about 356.5; each eye's neck goes back into its rock, 1.6 m at the
# kit's size), each its own size and height, under the knots and the slide-down roots: a body that falls from the knots or
# off a root, or comes down short of the sill, may meet one and be thrown about. Not part of the route: all under 358.6,
# below the line the route's throws take from eyes A and B (their bodies' feet meet A and B at 359.5 and up, and are
# thrown up), and west of the pit's lip (x -267), so the way back from the pit never meets one. Open air under each:
# nothing can pin you; a throw straight up from one tops out at 363.3, under the knots and the low ceiling (365).
STRAY_EYES = [(-281.3, 357.6, 0.55, 4.5), (-275.4, 358.2, 0.62, 4.8), (-272.6, 357.3, 0.5, 4.2), (-269.3, 357.8, 0.58, 4.6)]
for ex, ey, er, ep in STRAY_EYES:
    A.puff(ex, ey, er, ep, respawn=4.0)
    A.light(ex, ey, color="#D8FF7A", rng=3.0, energy=0.8, z=0.9)
A.challenge("4.9", "Los Ojos", (-264.5, 361.0), 4, "A",
            moves=[["reach", [-266.5, 364.6], list(KNOTS[0])], ["reach", list(KNOTS[0]), [-268.5, 364.5]],
                   ["reach", [-274.2, 364.7], list(KNOTS[1])], ["reach", list(KNOTS[1]), list(KNOTS[2])],
                   ["reach", list(KNOTS[2]), list(KNOTS[3])], ["reach", list(KNOTS[3]), [-279.4, 364.5]]])
A.cam((-286, 350, -262, 376), half_h=13.0, bias=(-2.0, -4.0))

# ---------------------------------------------------------------- 4.10 El Salto del Pozo II (D5, miss P)
# The exit door's sill (y 364), a root post up to a diving board (L9, y 370.5), and under the board's
# lip the great cap, its west lip hanging in the well. a5 (areas/a5.py) hangs two banner chains at
# x -303.0 and -301.5, y 368 .. 380, from a beam at y 380; its sill is a stone block, top y 366, that
# reaches x -304.
#
# THE WORKING (gravity 2.79). The engine's cap keeps the speed you bring ALONG its face and replaces
# the speed INTO it with `power` out along its normal: so the arc is worked from how you arrive.
#   Hang from the board's lip (-292.0, 370.5) and swing west as you let go. Your feet fall 2.2 m to the
#   cap in 1.26 s; to come down on the MIDDLE (-293.3, 366.2), 1.3 m west of the lip, you bring 1.0 m/s
#   of sideways speed. You arrive at (-1.0, -3.6), your middle at (-293.3, 367.1).
#   Wanted: through (-302.3, 374.0), 9.0 across and 6.9 up, and coming DOWN steeply there, so that a
#   body that catches nothing does not sail on into the temple's door. Take 1.9 m/s across:
#     time to the chains   = 9.0 / 1.9 = 4.74 s
#     up speed at leaving  = (6.9 + 1.395 x 4.74^2) / 4.74 = 8.06 m/s      -> LEAVE at (-1.90, +8.06)
#     the top of the arc   = 8.06^2 / 5.58 = 11.6 m up (y 378.7), 2.89 s out, over x -298.8
#   The cap can only add speed along its normal, so the normal lies along (leave - arrive) =
#   (-0.90, 11.66): 4.4 degrees west of straight up. power = (leave) . (normal) = 8.18 m/s.
#   (Thrown from rest along the normal, 8.18 rises 8.18^2 / 5.58 = 12.0 m.)
#   Check: the body comes down through the near chain (x -301.5) at y 375.9 falling at 4.0 m/s and the
#   far one (x -303.0) at y 371.9 falling at 6.2 m/s, and through (-302.3, 374.0) between them. Catch neither and it comes
#   down on the outer 0.3 m of a5's sill, or past it.
#   WHY IT IS A D5:
#     - the sideways speed you bring is the throw's range. Arrive at -0.5 m/s instead of -1.0 and you
#       leave at -1.42 across: the near chain's END (y 368) is where you cross it. Slower is the well.
#       Faster is safe: at -2.0 you cross both chains at y 378 and go on into the door.
#     - the middle is 1.0 m of a dome. EAST FLANK (1.9 m, leans 12 E, power 5.0): a dead drop off the
#       lip lands here and leaves at (+1.77, +4.73), back under the board. Nothing lost but the try.
#       WEST FLANK (1.5 m, the lip in the well, leans 40 W, power 3.0): arrive at (-1.0, -3.6), leave at
#       (-4.29, +0.32): under the chains (y 363.3 at x -301.5) and into the well's wall at y 360.3, 1.7 m
#       under the foot of a5's sill. That is the long one, and it is the well.
A.ledge(-294.0, -283.2, 364.0, "root", t=0.8, skin="jardin_diving_board")  # the sill, and the floor the roots of eye B let you down to
A.box(-288.7, 367.0, 0.4, 6.0, "root", skin="jardin_diving_board")  # the post: climb it
A.ledge(-292.0, -287.5, 370.5, "root", t=0.5, skin="jardin_diving_board")  # L9, the diving board. Its lip is the launch
V410 = (-1.0, -3.6)
lean_c, power_c, _v = throw(V410, -9.0, 6.9, 9.0 / 1.9)
_th = math.radians(lean_c)
_d = (math.cos(_th), -math.sin(_th))
C_MID = (-293.3, 366.2)
C_W = (C_MID[0] - _d[0] * 0.5, C_MID[1] - _d[1] * 0.5)
C_E = (C_MID[0] + _d[0] * 0.5, C_MID[1] + _d[1] * 0.5)
F_E = (C_E[0] + 1.9 * math.cos(math.radians(12.0)), C_E[1] - 1.9 * math.sin(math.radians(12.0)))
F_W = (C_W[0] - 1.5 * math.cos(math.radians(40.0)), C_W[1] - 1.5 * math.sin(math.radians(40.0)))
# THE GREAT CAP REMADE (note 199, Parker 11-28: "fix this ... you can rework its geometry into literally anything
# else"): a real mushroom, its domed top's three faces the three bounce lines below (C_W .. C_E the middle, F_E and
# F_W the flanks: every arc as before), a fat rim rolling under, and its own thick stalk rooted in the sill under its
# middle. The solid is the model's outline: the cap's top from F_W round to C_E, its underside, and the stalk down to
# the sill (x -293.45 .. -291.94 at y 364). Under the east rim, between the stalk and the rim's lip, it leaves open air
# over the sill (1.35 to 1.6 m of headroom: a body can lie there and crawl out along the grip sill).
A.solid([(-293.799, 366.162), (-294.948, 365.197), (-295.015, 365.078), (-295.0, 364.942), (-294.908, 364.84),
         (-294.774, 364.812), (-294.148, 365.284), (-293.532, 365.54), (-293.439, 365.36), (-293.518, 365.08),
         (-293.302, 364.95), (-293.283, 364.5), (-293.448, 364.0), (-291.938, 364.0), (-292.184, 364.5),
         (-292.298, 364.95), (-292.205, 365.08), (-292.337, 365.36), (-292.332, 365.54), (-291.129, 365.597),
         (-291.039, 365.523), (-290.921, 365.526), (-290.835, 365.605), (-290.822, 365.722), (-290.943, 365.843),
         (-292.801, 366.238)], "cap", skin="shroom_great_cap")  # the great cap
A.deco("shroom_great_cap", C_MID[0], C_MID[1], z=0.0, skin=True)  # (the Building Maker's, remade 11-29 to the points above, about C_MID)
A.bounce(C_W, C_E, power_c)  # the middle: listed first, so a body over both it and a flank gets the true throw
A.bounce(C_E, F_E, 5.0)  # the east flank
A.bounce(F_W, C_W, 3.0)  # the west flank
ARCS.append(("4.10 mid", lean_c, power_c, leave(V410, lean_c, power_c)))
ARCS.append(("4.10 east", 12.0, 5.0, leave((0.0, -3.6), 12.0, 5.0)))
ARCS.append(("4.10 west", -40.0, 3.0, leave(V410, -40.0, 3.0)))
# THE TERRACE'S SNAIL (note 135, Parker: "there is nothing of interest over here ... Add sleeping frog on a log in the background
# and add a snail moving back and forth over here"): the kit's great snail, going to and fro along the moss west of the giant
# mushroom. He's harmless (`gentle`): he throws nobody, and turns round when you stand in his way. His shell can be held and ridden.
A.mover("caracol", (-263.5, 333.6), [(box_pts(0.0, 0.11, 1.4, 0.2), "slime"), (ngon(-0.13, 0.62, 0.48, 10), "shell")],
        {"type": "path", "pts": [[-263.5, 333.6], [-248.0, 333.6]], "speed": 0.55, "mode": "pingpong", "wait": 1.5, "ease": False},
        model="giant_snail", model_scale=0.62)
A.movers[-1]["walker"] = {"gentle": True, "hips": [], "stride": 0.5, "bob": 0.025, "turn": 1.4, "front": 0.75, "reach": 0.12}
A.challenge("4.10", "El Salto del Pozo II", (-289.8, 370.5), 5, "P",
            moves=[["fling", [-292.0, 370.5], [-293.3, 366.2], "F1"]])
A.cam((-300, 358, -284, 380), half_h=14.0, bias=(-6.0, 3.0))

# ---------------------------------------------------------------- the picture
# A garden with no sun: mushrooms as trees, a soft green glow, orange caps, spores adrift.
# Cards behind the climb never use a pale tone: pale means grip here, and a card can't be held.
# (a4_dress places the garden's whole picture now: the far wall, the floors and roofs carried
# back, the bell mushroom stands, every stalk as a model, the giant's stalk, the props, out of the
# play space. All of this file's cards and its props loop are gone; the great cap's skin, above, stays.)

# light: green from the moss and the spores, orange where a cap matters. About one per 12 m of route.
# (The mushroom garden's pass, 11-26: the one at (-273, 276.5) green, not orange: it fell on L1, a held rest, and orange
# light on a rest that is not a bounce cap invites a misread of the bounce law (reviewer).)
# (And cap 4's, from (-228.5, 295.0) range 8, down and east to (-226.5, 293.5) range 4: it lit L3's east end peach; now it falls on
# the cap, 2.8 m off, and stops short of L3, 4.3 m off.)
GREEN, ORANGE = "#A6FF9A", "#FFB45E"
for x, y, col, rng, en in (
        (-293.0, 273.0, GREEN, 9, 1.4), (-283.0, 269.5, ORANGE, 9, 1.5), (-273.0, 276.5, GREEN, 9, 1.4),
        (-266.5, 279.5, GREEN, 8, 1.3), (-255.5, 282.0, GREEN, 10, 1.2), (-245.5, 281.0, GREEN, 9, 1.3),
        (-238.0, 287.0, "#C8FFB0", 9, 1.5), (-233.0, 298.0, GREEN, 8, 1.4), (-226.5, 293.5, ORANGE, 4, 1.4),
        (-221.0, 303.5, GREEN, 9, 1.2), (-217.2, 302.0, ORANGE, 8, 1.5), (-227.8, 314.0, GREEN, 8, 1.4),
        (-224.5, 323.0, GREEN, 9, 1.2), (-228.0, 336.2, GREEN, 9, 1.3), (-221.5, 338.6, GREEN, 8, 1.4),
        (-232.0, 349.0, ORANGE, 8, 1.4), (-239.5, 352.0, ORANGE, 10, 1.5), (-246.0, 364.0, GREEN, 8, 1.4),
        (-256.0, 364.5, GREEN, 9, 1.1), (-288.0, 366.5, GREEN, 8, 1.3), (-293.4, 369.0, ORANGE, 9, 1.7),
        (-250.0, 336.0, GREEN, 11, 1.1), (-262.0, 336.0, GREEN, 9, 1.0), (-205.0, 322.0, GREEN, 12, 1.2),
        (-194.0, 323.0, GREEN, 10, 1.1), (-281.0, 300.0, GREEN, 12, 0.8), (-281.0, 332.0, GREEN, 12, 0.8),
        (-240.0, 270.0, GREEN, 10, 1.0), (-226.0, 284.0, GREEN, 10, 0.9)):
    A.light(x, y, color=col, rng=rng, energy=en)
# the well side of both doors is lit, so the drop is seen before the jump
A.light(-295.5, 268.0, color="#BFE8C0", rng=10.0, energy=1.2)
A.light(-296.5, 367.0, color="#BFE8C0", rng=12.0, energy=1.4)

# (The mushroom garden's pass, 11-26: every spore here round and a garden colour: untoned, they took the area's accent,
# orange, and drew as square motes in every frame, orange scenery by the law (reviewer, w9).)
A.effect("spores", (-291, 264, -266, 364), density=0.35, tone="#CDBB72", round=True)  # the west hall: slow, all the way up
# the lift: a column of pale gold spores, dense and fast below 285, thin and slow above (note 38)
# (the quality run's clean-up: at 0.7 m a mote and 2.4 dense it read as a flat yellow column. A curtain now:
# small faint motes, many of them, and the column's own warm light, so it glows.)
A.effect("spores", (-240.3, 276, -235.7, 285), density=6.0, speed=2.6, tone="#F2D88A", size=0.16, alpha=0.5, round=True)
A.effect("spores", (-240.3, 285, -235.7, 294), density=2.4, speed=0.9, tone="#F2D88A", size=0.14, alpha=0.4, round=True)
# THE LIFT'S HAZE (the mushroom garden's pass, 11-26; the reviewer, w7: with the pocket wall's painted yellow column
# gone, the white wind lines read as rain in a still, and nothing said "spores, and they carry you up"): soft gold
# puffs rising straight up the column, dense at its foot and thinning as they go, no hard edge, under the caps' value.)
# (w8: one size and softness read as evenly spread bokeh dots: now small ones, more of them; a few large and faint; and
# tiny brighter specks, so it drifts as a spore cloud, not a pattern.)
A.effect("spores", (-240.1, 276.5, -235.9, 283.5), density=5.0, vel=(0.0, 1.7), life=3.2, tone="#E8C66A", size=3.2, alpha=0.13, round=True)
A.effect("spores", (-240.1, 276.5, -235.9, 284.5), density=11.0, vel=(0.0, 1.9), life=3.0, tone="#E8C66A", size=2.1, alpha=0.14, round=True)
A.effect("spores", (-240.3, 276.5, -235.7, 286.0), density=1.2, vel=(0.0, 1.2), life=3.6, tone="#E8C66A", size=6.0, alpha=0.06, round=True)
A.effect("spores", (-240.0, 276.5, -236.0, 288.0), density=7.0, vel=(0.0, 1.6), life=3.4, tone="#FFE9A8", size=0.55, alpha=0.75, round=True)  # specks
A.effect("spores", (-240.1, 283.5, -235.9, 291.5), density=2.5, vel=(0.0, 1.0), life=2.6, tone="#E8C66A", size=2.8, alpha=0.09, round=True)
A.effect("spores", (-240.1, 284.5, -235.9, 291.5), density=5.0, vel=(0.0, 1.1), life=2.4, tone="#E8C66A", size=1.9, alpha=0.10, round=True)
for _y in (279.0, 288.0):
    A.light(-238.0, _y, color="#F2D88A", rng=6.0, energy=0.7, z=-0.6)
# (Note 227: the column's spores, the curtain and the haze above, run only while the mushroom button is down, as its wind
# does; the engine's effect "while", 8ea81b9a. Its two warm lights stay lit.)
for _e in A.fx:
    if _e["type"] == "spores" and _e["rect"][0] >= -240.31 and _e["rect"][2] <= -235.69:
        _e["while"] = {"mover": "spore_button", "home": False}
A.effect("spores", (-266, 264, -215, 301), density=0.4, tone="#CDBB72", round=True)
A.effect("spores", (-266, 334, -190, 370), density=0.3, tone="#CDBB72", round=True)
A.effect("drips", (-266, 264, -246, 288), density=0.5)  # off the island's underside onto the vines
A.effect("drips", (-229.5, 292, -224, 333), density=0.6)  # down the snail wall
A.effect("drips", (-241.5, 333.6, -222.5, 340), density=0.3)  # off the giant's rim onto the terrace
A.effect("mist", (-291, 264, -256, 267), density=0.5)
A.effect("mist", (-215, 318, -190, 320.5), density=0.4)
A.effect("steam", (-204.3, 322.8, -203.5, 325.5), density=0.8, tone="#A8A296", speed=0.4)  # a thin thread of smoke from the hut's chimney
A.effect("spores", (-300.0, 365.0, -294.0, 377.0), density=0.5, speed=0.5, tone="#E6EFC4", round=True)  # spores drifting out of the west door over the well
A.effect("spores", (-291, 264, -190, 378), density=0.02, z=2.2, tone="#E6EFC4", round=True)  # a few spores close to the camera (the sheet's foreground)

# ================================================================ the dress (the modelling run's)
a4_dress.dress(A)
import look_walls  # the bare walls a player sees looking round (12-24: tools/peak/dress_walls.py)
look_walls.dress(A, "a4")
A.drop_decos({"jardin_outcrop", "jardin_outcrop_plant"})  # (the quality run's clean-up: the worst 30's plain boxes; 11-29: and the plants that stood on them, left floating on nothing: the frames, n194)
for x, y in a4_dress.LAMP_LIGHTS:  # the spore lantern pods, the pod bed, the pod nest: steady
    A.light(x, y, color="#B8F08A", rng=5.0, energy=0.9)
A.light(a4_dress.HUT_LIGHT[0], a4_dress.HUT_LIGHT[1], color="#FFC27A", rng=6.0, energy=1.2)  # the lantern by the hut's door
A.light(a4_dress.EGG_LIGHT[0], a4_dress.EGG_LIGHT[1], color="#9CF07A", rng=4.0, energy=0.8)  # the snail eggs in the cove
# (4.7, never built until 12-09, note 291: "the web's three knots pulsing slowly from the bottom up". The knots are painted
# on the slot's back wall, not decos of their own, so each one's light breathes (E6), the lowest first, each a beat behind
# the one below: the painted glow moss brightens and dims with it.)
for i, (x, y) in enumerate(sorted(a4_dress.WEB_LIGHTS, key=lambda p: p[1])):  # the web's three knots in 4.7's slot
    A.light(x, y, color="#A6FF9A", rng=3.5, energy=0.7, pulse={"per": 6.0, "lo": 0.45, "hi": 1.35, "ph": 1.1 * i})

# ================================================================ THE NEVER-BUILT ROWS (note 291, the area pass of 12-09)
# The dress's "Effects" list (a4_dress's header, item 9), built with the engine pass's calls (ENGINE_PASS_1209.md).
# 4.0: the frog's croak now and then (E7), heard from the east garden and the snail wall's top.
A.sound("frog_croak", (-205.2, 318.7), "every", per=11.0, ph=3.0, db=-13.0, reach=16.0)
# 4.2: a few leaves let go by the creeper, turning as they fall (E3): under its dim mass 5 m back, a handful at a time.
A.effect("leaves", (-265.0, 284.5, -247.0, 287.6), density=1.0, tone="#4F6E40", z=-4.6)
# 4.3: small leaves going round and up in the lift's column (E3, `orbit`), and a soft rushing sound in it (E7): both only
# while the mushroom button is down, as the column's wind and spores are (note 227).
A.effect("leaves", (-240.0, 277.0, -236.0, 290.5), vel=(0.0, 1.2), orbit=1.5, density=1.0, tone="#6E8A4A",
         **{"while": {"mover": "spore_button", "home": False}})
A.sound("steam_loop", (-238.0, 284.0), db=-17.0, pitch=0.6, reach=12.0, gate={"mover": "spore_button", "home": False})
# 4.5: drips off each snail's foot (E1, a trail): from the foot's low end, left in the air where they fall as it crawls.
for i in range(5):
    A.emit("snail%d" % (i + 1), "always", at=(round(-_u[0] * 0.9 + _n[0] * 0.05, 3), round(-_u[1] * 0.9 + _n[1] * 0.05, 3)),
           burst="drops", dir=(0.0, -1.0), z=0.3, near=16.0, rate=0.6, life=1.4)
# 4.6: a wet sheen moving a little on the giant's cap (E5 `slide`; the maker's `jardin_giant_sheen`, its origin the gleam's
# middle on the cap's front at (-232.0, 344.21, 0.965), slid 0.2 m either way, slowly). It goes in when its model is in the kit
# (else the game would draw a stand-in): landed 12-09 (r3 8.5).
SHEEN = (-232.0, 344.21, 0.965)
if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "kit", "models", "jardin_giant_sheen.glb")):
    # (the Director, 12-09: no more than 0.2 m either way, or its ends cut square and ink where the dome curves away)
    A.deco("jardin_giant_sheen", SHEEN[0] - 0.2, SHEEN[1], z=SHEEN[2], size=(3.0, 0.659, 0.129))
    A.follow("jardin_giant_sheen", (SHEEN[0] - 0.2, SHEEN[1]), None, "slide", to=(0.4, 0.0), period=11.0, phase=2.0)
# 4.9: each puffball's pore turning slowly to face you (E15): the engine turns every ball whose model has its
# `puffball_pore` node; nothing to write here, it comes with the maker's re-made `puffball`.
# 4.9: a few spores lit as they pass a puffball (E13): the dark's own drift, in two halves (eight lit places each at most).
_balls = [(x, y) for x, y, _p in EYES] + [(x, y) for x, y, _r, _p in STRAY_EYES]
for x0, x1 in ((-272.6, -262.0), (-283.0, -272.6)):
    _lit = [[x, y, 1.5, "#E6FFB0"] for x, y in _balls if x0 - 1.0 <= x <= x1 + 1.0][:8]
    A.effect("spores", (x0, 356.0, x1, 371.5), density=0.35, speed=0.6, tone="#8E8A5A", round=True, lit_at=_lit)
# 4.10: drips down the well lit as they pass each door (E13): the well's own seep, behind the play space, catching the
# light of the garden's two doors (a4.py's door lights).
A.effect("drips", (-302.5, 262.0, -297.0, 380.0), density=0.35, z=-1.6,
         lit_at=[[-297.0, 272.0, 3.5, "#DFF5E0"], [-297.0, 371.0, 4.0, "#DFF5E0"]])

# THE INSIDE'S OWN DARK (the Director, 11-14): the mountain's body card is cut away over this biome
# (st.py BODY_WINDOWS); behind the far wall a backstop in this biome's darkest tone, so no gap shows
# the body's grey-tan, or the sky.
A.card([(-300, 252), (-180, 252), (-180, 390), (-300, 390)], z=-11.6, tone="back3", edge=False)

if __name__ == "__main__":
    A.save()
    for name, lean, power, out in ARCS:
        print("  %-9s lean %+6.1f  power %5.2f  leaves (%+.2f, %+.2f)  rises %.2f" % (name, lean, power, out[0], out[1], out[1] ** 2 / (2 * G)))

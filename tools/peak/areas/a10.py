"""
A10 LA CRESTA DE LA TORMENTA: the storm ridge, 884 to 966 m. Outside. Every miss costs X.
  python tools/peak/areas/a10.py

THE SHAPE. The ridge is one slick slate face from (-307, 884) to (-334, 962), 71 degrees,
rock to the west. Nothing on it grips below the headwall, so whatever touches it slides
to the bottom. The bottom is roofed by EL ALERO, a slick 40-degree prow over a9's entry
ledge: its brink (-300, 892) throws every slider east of the ledge, out of the region at
about (-300, 884), onto a9's glacier slide. The lowest wind band blows east only.

THE GENDARMES stand in the air east of the face, their feet in the cloud (front cards).
In this cross-section a tower rooted in the flank would make a pocket on its uphill side,
so every tower's solid ends in a slick point above the slide, at least 3.5 m clear of the
face: a body passes under and behind every one of them. Their tops are grip or a spire.

THE ROUTE (x):  ledge -306 > El Filo -296 > prayer lines west > the station -310 > the
mast > the vane -303 > slung east > La Torre -289 > kites > the needle's top -286 >
three flings west (10, 12, 14 m) > the buttress -326.7 > the cloud > the balloon -321.5 >
the headwall > the exit ledge (-340..-332, 964).
"""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts, ngon, ccw, fling_speed
import a10_dress  # the storm ridge's scenery (the modelling run's): decos only

A = Area("a10", "storm")


def F(y):
    """The ridge face's x at height y (the straight line between the two fixed points)."""
    return -307.0 - 27.0 * (y - 884.0) / 78.0


def gust(phase, on=2.0, off=3.5, warn=0.8):
    return {"on": on, "off": off, "phase": phase, "warn": warn}


OUT = a10_dress.OUT  # (12-16: the towers' outlines, broken and leaning; the kit's models are cut to the same points)


# ================================================================ the ridge and the fall line
# The face: one slick slab, bottom to top. Rock on the left (west), 8 m of it.
# (split at 923 m, on the same line, for its two skins: a10_dress item 5)
A.wall([(F(884), 884), (F(923), 923), (F(962), 962)], default="wet", thick=8.0, rock_on="left",
       skins={0: "tormenta_ridge_mass", 1: "tormenta_ridge_high"})
# El Alero: the prow over the entry ledge. Cap 40 degrees, slick; brink at (-300, 892).
A.solid([(-300.0, 892.0), (-314.4, 904.1), (-318.0, 904.1), (-318.0, 894.6), (-311.6, 894.6), (-300.0, 891.7)], "wet", skin="tormenta_ridge_mass")
# The exit ledge (a11 starts on it). It sits on the face's top and overhangs it 2 m.
A.solid([(-340, 962), (-332, 962), (-332, 964), (-340, 964)], "rock", skin="tormenta_exit_slab")  # (12-16: ours again: the summit's platform starts at x -340)

# The wind: bands over the whole ridge, gusts alternating sides, each with a warning.
# W1 blows EAST only: it carries whatever leaves the Alero's brink away from a9's ledge.
WX0, WX1 = -346.0, -283.0
A.wind((WX0, 884, WX1, 893), (4.0, 0.0), gust(0.0), ropes=0.35)  # W1 east: El Filo's foot
A.wind((WX0, 893, WX1, 898), (-4.0, 0.0), gust(1.4), ropes=0.35)  # W2 west: El Filo's middle
A.wind((WX0, 898, WX1, 904), (4.0, 0.0), gust(2.8), ropes=0.35)  # W3 east: El Filo's top and its rest
A.wind((WX0, 904, WX1, 914), (-3.5, 0.0), gust(0.7), ropes=0.35)  # W4 west: the prayer lines
A.wind((WX0, 914, WX1, 926), (3.0, 0.0), gust(2.1))  # W5 east: the mast
A.wind((WX0, 926, WX1, 934), (-3.5, 0.0), gust(3.5))  # W6 west: the vane (a headwind on the sling)
A.wind((WX0, 934, WX1, 943.2), (3.0, 0.0), gust(1.0))  # W7 east: the kites
A.wind((-305.0, 943.2, WX1, 953), (-3.0, 0.0), gust(2.5))  # W8a west: flings 1 and 2 get a tailwind
A.wind((WX0, 943.2, -305.0, 953), (3.0, 0.0), gust(4.6))  # W8b east: fling 3 flies into it; the cloud
A.wind((WX0, 953, WX1, 962), (4.0, 0.0), gust(0.3, on=1.8, off=3.0))  # W9 east: the headwall (peels you off it); none on the tea shop's doorstep (note 89: to the ledge's underside)

# ================================================================ 10.1 El Filo (D3, X)
# Out from under the Alero on a torn prayer line, an F2 to the blade's foot, then up the
# blade: 13 m tall, 1 m thick, holds on alternate sides. The gust comes from the west
# low down, the east in the middle, the west again at the top.
A.rope("filo_line", (-301.85, 892.15), 4.3, kind="banner")  # hangs under the Alero's tip to y 887.85, a hand past the ledge's end
A.solid([(-296.2, 885.2), (-295.7, 888.6), (-295.7, 902.0), (-296.7, 902.0), (-296.7, 888.6)], "wet", skin="tormenta_filo")  # the blade
# The landing: 2.5 m of grip on its west face. It sits ABOVE the line a slider leaves the
# brink on (y 889.2 here), so the fall line never meets it. The flight from the line
# passes 1.5 m under the Alero's tip: throw at 45 degrees or flatter (5.1 m/s at 45).
A.patch((-296.72, 889.6), (-296.72, 892.1), "rock", t=0.36, skin="tormenta_filo")
FILO = [(-296.85, 892.0)]
for i, y in enumerate((893.2, 894.4, 895.6, 896.8, 898.0, 899.2, 900.4)):
    x = -295.55 if i % 2 == 0 else -296.85  # east, west, east ...
    A.hold(x, y, r=0.24, skin=a10_dress.KNOBS[a10_dress.knob_kind(x, y)])
    FILO.append((x, y))
A.solid([(-297.6, 902.0), (-294.8, 902.0), (-294.8, 902.6), (-297.6, 902.6)], "rock", skin="tormenta_filo")  # its top: the rest, 2.8 m
# (The small slick patches that stood on this area's rest ledges are gone, every one. Parker 11-12: "remove them all they feel like bugs".)
FILO.append((-296.9, 901.55))
A.hold(-296.9, 901.55, r=0.24, skin=a10_dress.KNOBS[a10_dress.knob_kind(-296.9, 901.55)])
A.challenge("10.1", "El Filo", (-304.0, 886.0), 3, "X", moves=(
    [["fling", [-301.85, 888.8], [-296.72, 890.9], "F2"]]
    + [["reach", list(FILO[i]), list(FILO[i + 1])] for i in range(len(FILO) - 1)]
    + [["reach", [-296.9, 901.55], [-297.6, 902.6]]]))
A.cam((-312, 884, -290, 896), half_h=6.5, bias=(2.0, -1.0))
A.cam((-300, 896, -290, 904), half_h=5.5)

# ================================================================ 10.2 Banderas (D4, X)
# Three slack prayer lines in a zigzag between El Filo's pole and the spire La Aguja.
# Line 1 west and up; reach 1.6 to line 2 at the spire; line 2 back east and up; reach
# 1.7 to line 3 at the pole; line 3 west over the spire to the weather station, 12.3 m.
# W4 gusts west at 3.5 m/s2: with you on line 1 and 3, against you on line 2.
A.box(-296.2, 906.45, 0.24, 7.7, "grease", skin="tormenta_line_pole")  # El Filo's flag pole: slick, 902.6 to 910.3
A.solid(OUT["aguja"], "wet", skin="tormenta_aguja")  # La Aguja, its spire at 907.3: its point is 4.2 m over the Alero's cap
L1 = ((-296.2, 904.3), (-304.7, 905.2))
L2 = ((-305.13, 906.8), (-296.2, 908.4))
L3 = ((-296.2, 910.0), (-307.9, 913.6))
for i, (p, q) in enumerate((L1, L2, L3)):
    A.rope("banda%d" % (i + 1), p, math.dist(p, q), kind="banner", to=q, slack=1.09 if i < 2 else 1.05)
A.challenge("10.2", "Banderas", (-296.6, 902.6), 4, "X", moves=[
    ["reach", [-304.4, 905.15], [-304.9, 906.75]],  # line 1 to line 2, at the spire
    ["reach", [-296.5, 908.35], [-296.5, 910.05]],  # line 2 to line 3, at the pole
])
A.cam((-309, 904, -292, 914), half_h=7.0, bias=(0.0, -1.5))

# ================================================================ 10.3 El Rayo (D4, X)
# The weather station's ruin: a deck on a gendarme, and the antenna mast, 12 m.
# The mast is metal (tag "rod"): spine and rungs. Lightning takes it every 6 s: 1.5 s
# of hum, then 0.4 s of strike. Between strikes there are 5.6 s (4.1 quiet + 1.5 hum).
# The insulators are WOOD: the deck, three crossarms 4 m apart, and a 1.9 m wooden
# sleeve on the spine above each (so a climber standing on wood touches only wood).
# One section = stand on wood, rung at +2.0, rung at +3.1, crossarm at +4.0, mantle:
# four pulls, about 4 s for a fluent climber. Leave as the strike ends and there are
# 1.6 s to spare; leave when the hum starts and you are on the rungs when it lands.
A.solid(OUT["station"], "wet", skin="tormenta_station_tower")  # the station's gendarme
A.ledge(-311.8, -307.7, 913.5, "plank", t=0.5, skin="tormenta_station_deck")  # the deck: the rest (4.1 m), in W4/W5's lanes
MX = -310.0
P = [913.5, 917.5, 921.5, 925.5]  # the wood: deck, east crossarm, west crossarm, the nest
# (the mast's timber, crossarms, nest and sleeves wear one skin with its porcelain; its steel, one skin
# a piece: the strike's tint and sparks reach them, a10_dress item 5)
A.ledge(MX + 0.15, MX + 1.8, P[1], "wood", t=0.3, skin="tormenta_mast_timber")  # crossarm 1, east
A.ledge(MX - 1.8, MX - 0.15, P[2], "wood", t=0.3, skin="tormenta_mast_timber")  # crossarm 2, west
A.ledge(MX - 1.3, MX + 1.3, P[3], "wood", t=0.3, skin="tormenta_mast_timber")  # the nest, both sides
for y in P[1:3]:  # (12-16: the mast went through these two crossarms as a hole 0.3 m square; it is timber there now)
    A.box(MX, y - 0.15, 0.3, 0.3, "wood", skin="tormenta_mast_core")
RAYO = []
for i in range(3):
    A.box(MX, P[i] + 0.95, 0.6, 1.9, "wood", skin="tormenta_mast_timber")  # the sleeve
    A.box(MX, (P[i] + 1.9 + P[i + 1] - 0.3) / 2, 0.3, P[i + 1] - 0.3 - P[i] - 1.9, "metal", tag="rod",
          skin="tormenta_mast_spine")  # bare spine
    for dy in (2.0, 3.1):
        A.box(MX, P[i] + dy, 1.6, 0.16, "metal", tag="rod", skin="tormenta_mast_rung")  # a rung
    side = (1 if i % 2 == 0 else -1) if i < 2 else 1  # which end of the rungs leads to the next crossarm
    arm_end = [MX + side * (1.8 if i < 2 else 1.3), P[i + 1]]
    RAYO += [["reach", [MX + side * 0.8, P[i] + 2.0], [MX + side * 0.8, P[i] + 3.1]],
             ["reach", [MX + side * 0.8, P[i] + 3.1], arm_end]]
A.box(MX, P[3] + 0.95, 0.6, 1.9, "wood", skin="tormenta_mast_timber")  # the nest's sleeve
A.box(MX, P[3] + 3.0, 0.2, 2.2, "metal", tag="rod", skin="tormenta_mast_tip")  # the tip the bolt takes, 927.4 to 929.6
# (a10_dress 6d: the bolt comes from the dark cloud far behind the ridge, z -20, and reaches the play
# space only in its last 3 m at the tip: it passed 0.1 m from the top of tower C, where you stand.)
A.strike("rod", period=6.0, warn=1.5, on=0.4, at=(-312.0, 960.0), bolt_z=-20.0)
A.challenge("10.3", "El Rayo", (-308.9, 913.5), 4, "X", moves=RAYO)
A.cam((-314, 914, -306, 925.4), half_h=6.0, bias=(1.0, 0.0))

# ================================================================ 10.4 Veleta (D4, X)
# The anemometer: three slick arms, a painted cup on each at r = 5.0 m, 12 rpm clockwise.
# Tip speed = 2 x pi x 5.0 x 12 / 60 = 6.28 m/s. A cup passes the nest's east end going
# UP every 1.67 s. Take it, ride an eighth of a turn (0.63 s), let go at 45 degrees:
#   the hand leaves (-306.3, 930.5) at 6.28 m/s: level range v2/g = 14.1 m; it meets
#   La Torre's west face (x -291, 15.3 m out) at y 929.2.
#   the body rides about 1 m outside the cup (7.5 m/s from (-307.0, 931.2)): it comes
#   in at y 934.5, over the shoulder, into the needle's slick base, and drops on the rest.
# So the catch is the face band 928.6 to 932.5 and the 3.5 m shoulder above it. Let go a
# fifth of a second late (14 degrees flatter) and you pass under the band. W6 is a
# headwind: 2 s of it takes 7 m off the flight, so go in the lull.
HUB = (-302.8, 927.0)
vane = A.wheel("veleta", HUB, 4.7, -12.0, spokes=3, kind="grease", spoke_t=0.3, hub=0.6, phase=0.0, model="tormenta_vane")
for k in range(3):
    a = k * 120.0
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    vane["shapes"].append({"pts": [[round(v, 3) for v in p] for p in ccw(box_pts(c * 5.0, s * 5.0, 0.8, 0.7, a))], "kind": "paint"})
# La Torre del Este: a block with a shoulder (the rest) and a needle on its east half.
A.solid(OUT["torre"], "wet", skin="tormenta_torre")  # (12-16: one broken slab, the needle its east half)
A.patch((-291.02, 928.6), (-291.02, 932.5), "rock", t=0.36, skin="tormenta_torre")  # the catch band on its west face, 3.9 m
A.ledge(-291.0, -287.5, 932.5, "rock", t=0.4, skin="tormenta_torre")  # the shoulder: the rest (3.5 m), in W6's lane
A.challenge("10.4", "Veleta", (-309.25, 925.5), 4, "X")
A.cam((-312, 925.4, -284, 934), half_h=10.0, bias=(4.0, -2.0))

# ================================================================ 10.5 El Papalote (D5, X)
# Three kites beside the needle, each flying a figure-eight at 3 m/s (one lap 13 m,
# 4.4 s), each trailing a 6 m tail of papel picado. Kite 1's tail sweeps the shoulder.
# Kite 2 flies the same eight the other way, 2.6 m higher: the tails cross twice a lap
# (every 2.2 s, at the eight's middle, closing at 6 m/s).
# Kite 3 is higher again, and its east turn brings its tail within 1.4 m of the needle's
# west face, where a 3 m band of grip and two holds lead to the needle's top.
def eight(cx, cy, a, b, rev=False, n=16):
    pts = [(cx + a * math.sin(t), cy + b * math.sin(2 * t)) for t in (i * math.tau / n for i in range(n))]
    return [pts[0]] + pts[:0:-1] if rev else pts


kite_shape = [(ngon(0, 0, 0.6, 4, sy=1.2), "paint")]
for (kid, cx, cy, a, rev), reel in zip((("papalote1", -291.9, 936.6, 2.5, False), ("papalote2", -291.9, 939.2, 2.5, True),
                                        ("papalote3", -291.7, 941.8, 2.8, False)), a10_dress.REELS):
    pts = eight(cx, cy, a, 0.9, rev)
    km = A.mover(kid, pts[0], kite_shape, {"type": "path", "pts": [list(p) for p in pts], "speed": 3.0, "mode": "loop"},
                 model="tormenta_kite")
    km["string"] = [round(v, 3) for v in reel]  # (a10_dress 6e: its string, a dark thread from its back to its reel)
    A.rope(kid + "_cola", (pts[0][0], pts[0][1] - 0.72), 6.0, kind="banner", anchor=kid)
A.patch((-287.52, 937.5), (-287.52, 940.5), "rock", t=0.36, skin="tormenta_torre")  # the needle's catch band
A.hold(-287.65, 941.6, r=0.24, skin=a10_dress.KNOBS[a10_dress.knob_kind(-287.65, 941.6)])
A.hold(-287.65, 942.7, r=0.24, skin=a10_dress.KNOBS[a10_dress.knob_kind(-287.65, 942.7)])
A.ledge(-287.5, -285.0, 943.5, "rock", t=0.4, skin="tormenta_torre")  # the needle's top: the rest (2.5 m), in W8a's lane
A.challenge("10.5", "El Papalote", (-289.5, 932.5), 5, "X", moves=[
    ["reach", [-287.52, 940.5], [-287.65, 941.6]], ["reach", [-287.65, 941.6], [-287.65, 942.7]],
    ["reach", [-287.65, 942.7], [-287.5, 943.5]]])
A.cam((-299, 934, -284, 943.4), half_h=9.0, bias=(-2.0, 1.0))

# ================================================================ 10.6 Gendarmes (D5, X)
# Three towers west of the needle, gaps 10, 12 and 14 m (face to face), each with a
# 2.5 m flag post on its west corner: the post's top is the launch hold (clear circle
# 2.3 m). Still-air release speeds (peaklib.fling_speed, post top to landing):
#   1. needle (-287.35, 946.0) > tower B's top (-298.3, 944.0): 10.95 m across, 2 down: 5.05 m/s, F3
#   2. B's post (-298.95, 946.5) > tower C's top (-311.9, 944.5): 12.95 across, 2 down: 5.57 m/s, F3
#   3. C's post (-312.55, 947.0) > the buttress band (-326.72, 945.15): 14.17 across, 1.85 down: 5.89 m/s
# The crosswind (3 m/s2, 2 s on, 3.5 s off; a flight lasts about 3 s):
#   1. W8a blows west, WITH you: a full gust carries you 6 m long, clean over B. Go in the lull.
#   2. W8a for the first 6 m (with you), then W8b from x -305 (against you): the tail gust
#      helps the launch, the head gust stops you short of C. The two are out of step by 2.1 s:
#      leave as the western gust ends.
#   3. W8b all the way, AGAINST you: a full gust takes 6 m off and you meet the face under
#      the band. In the lull it is an F3 at 5.9 m/s; started late it needs 7 or more: F4.
# Landings: B = its 1.6 m top and 2 m of its east face. C = its top and 1.5 m of face.
# The buttress = a 1.5 m band on a wall over a 1 m foothold, nothing else.
A.box(-287.35, 944.75, 0.3, 2.5, "wood", skin="tormenta_line_post")  # the needle's post
A.solid(OUT["lone_east"], "wet", skin="tormenta_lone_tower_east")  # tower B (its foot clears the vane's sling by 2 m)
A.ledge(-299.1, -297.5, 944.0, "rock", t=0.4, skin="tormenta_lone_tower_east")
A.patch((-297.48, 942.0), (-297.48, 944.0), "rock", t=0.36, skin="tormenta_lone_tower_east")
A.box(-298.95, 945.25, 0.3, 2.5, "wood", skin="tormenta_line_post")  # B's post
A.solid(OUT["lone_west"], "wet", skin="tormenta_lone_tower_west")  # tower C
A.ledge(-312.7, -311.1, 944.5, "rock", t=0.4, skin="tormenta_lone_tower_west")
A.patch((-311.08, 943.0), (-311.08, 944.5), "rock", t=0.36, skin="tormenta_lone_tower_west")
A.box(-312.55, 945.75, 0.3, 2.5, "wood", skin="tormenta_line_post")  # C's post
# El Contrafuerte: the buttress, the last gendarme, leaning on the ridge. Slick cap at
# 37 degrees to its brink (-326.7, 952.5); the headwall's rest ledge is its top step.
A.solid([(-326.7, 941.5), (-326.7, 952.5), (-328.9, 954.16), (-328.9, 955.0), (-334.5, 955.0), (-334.5, 941.5)], "wet", skin="tormenta_ridge_high")
A.patch((-326.72, 944.4), (-326.72, 945.9), "rock", t=0.36, skin="tormenta_ridge_high")  # the landing band, 1.5 m
A.ledge(-326.7, -325.7, 944.4, "rock", t=0.4, skin="tormenta_ridge_high")  # and a foothold under it: the only perch before the cloud
A.challenge("10.6", "Gendarmes", (-286.2, 943.5), 5, "X", moves=[
    ["fling", [-287.35, 946.0], [-298.3, 944.0], "F3"],
    ["fling", [-298.95, 946.5], [-311.9, 944.5], "F3"],
    ["fling", [-312.55, 947.0], [-326.72, 945.15], "F4"]])
A.cam((-318, 943.4, -284, 950), half_h=12.0, bias=(-4.0, -3.0))
A.cam((-328, 943.4, -318, 946.4), half_h=12.0, bias=(2.0, -3.0))

# ================================================================ 10.7 La Nube (D4, X)
# Through the cloud (it is BEHIND the climb now: the blind version, dark 0.9 with a flash
# every 4 s, "feels like a bug", Parker 11-12). Five stones stand on a rib of dark rock (a
# back card): from the band, each one 1.0 east and 1.0 up of the last. The fourth is NOT there: it sits 0.3 back west and 1.6 up. Then the rule
# resumes, and the last stone is a reach from the balloon's ladder.
NUBE = [(-326.72, 945.9), (-325.6, 947.0), (-324.6, 948.0), (-323.6, 949.0), (-323.9, 950.6), (-322.9, 951.6)]
for x, y in NUBE[1:]:
    A.hold(x, y, r=0.28, skin=a10_dress.KNOBS[a10_dress.knob_kind(x, y)])
A.challenge("10.7", "La Nube", (-326.2, 944.4), 4, "X",
            moves=[["reach", list(NUBE[i]), list(NUBE[i + 1])] for i in range(len(NUBE) - 1)]
            + [["reach", [-322.9, 951.6], [-321.5, 951.0]]])
A.cam((-330, 946.4, -318, 953.2), half_h=6.0, bias=(2.0, 1.0))

# ================================================================ 10.8 El Globo (D4, X)
# The weather balloon on its tether, bobbing 2 m (961 to 963) at 0.5 m/s. Its ladder is
# two 12 m ropes, 0.6 m apart: their feet swing between y 949 and 951. Up it, out of the
# cloud, then pump a swing and let go west: 8.6 m across and 2 down to the headwall's
# rest (4.4 m/s, F2). Long is safe (the face drops you on the ledge). Short is the cap.
# Its envelope is solid and slick (it's a balloon): whatever falls on it from the summit
# slides off its side, clear of the ropes under it. Without it a missed last jump was
# caught by these ropes every time (tests/peak_drop).
# (a10_dress 6a: the balloon's NECK, slick, from the basket's top to the skin's lowest edge.)
A.mover("globo", (-321.5, 961.0), [(box_pts(0, 0.3, 1.6, 0.6), "wood"), (box_pts(0, 1.1, 0.5, 1.0), "wet"),
                                   (ngon(0, 3.9, 2.1, 10, sy=1.15), "wet")],
        {"type": "path", "pts": [[-321.5, 961.0], [-321.5, 963.0]], "speed": 0.5, "mode": "pingpong", "wait": 0.6},
        model="tormenta_balloon")
# (a10_dress 6b, the sandbag on the rope's end (note 96, "to be tested"): added with its model (the Director,
# 11-14), 3 kg as the toll handles; the wind does not push ropes, so it only weights the swing.)
# (Note 96, Parker 11-13: "make the weather balloon only have one rope". Two free ropes side by
# side swung apart under your hands; now one, the same 12 m, from the middle of the basket.)
A.rope("globo_rope", (-321.5, 961.0), 12.0, kind="rope", anchor="globo",
       bob={"w": 0.36, "h": 0.42, "mass": 3.0, "kind": "wood", "model": "tormenta_sandbag"})  # (a10_dress 6b: the sandbag, light, as the toll handles; "rope" is no solid kind)
A.challenge("10.8", "El Globo", (-322.9, 951.9), 4, "X", moves=[["fling", [-321.5, 957.5], [-330.4, 955.5], "F2"]])
A.cam((-328.4, 953.2, -316, 962), half_h=8.0, bias=(-3.0, -1.0))

# ================================================================ 10.9 Escalera al Cielo (D4, X)
# The headwall: what is left of the iron ladder. Rung, ROTTEN rung (1.2 s), a gap of 1.7
# where two are gone, rung, ROTTEN rung, then out round the exit ledge's east end.
# W9 gusts east at 4 m/s2: off the wall.
A.ledge(-332.4, -328.9, 955.5, "rock", t=0.5, skin="tormenta_ridge_high")  # the rest (2.85 m of it clear of the face), in W9's lane
CIELO = []
for y, kind in ((957.0, "iron"), (958.2, "rotten"), (959.9, "iron"), (961.1, "rotten")):
    if kind == "rotten":
        # A ROTTEN RUNG THAT BREAKS SWINGS DOWN ON ITS LAST BOLT (a10_dress 6c): it hangs flat against the face
        # in its rust streak; 8 s later a gust knocks it back into its socket, and only then can it be held.
        hang = [round(F(y), 3), y, round(math.degrees(math.atan2(-78.0, 27.0)), 2)]
        A.beam((F(y) - 0.1, y), (F(y) + 0.8, y), t=0.16, kind=kind, skin="tormenta_rung_rusted",
               hold={"type": "crumble", "t": 1.2, "respawn": 8.0, "take": {"burst": "flakes", "scale": 0.6, "tone": "#B5532A"}, "hang": hang, "hang_model": "tormenta_rung_hanging"})
    else:
        A.beam((F(y) - 0.1, y), (F(y) + 0.8, y), t=0.16, kind=kind, skin="tormenta_rung")
    CIELO.append([round(F(y) + 0.55, 2), y])
A.challenge("10.9", "Escalera al Cielo", (-330.8, 955.5), 4, "X", moves=(
    [["reach", CIELO[i], CIELO[i + 1]] for i in range(3)]
    + [["reach", CIELO[3], [-332.0, 962.4]], ["reach", [-332.0, 962.4], [-332.0, 964.0]]]))
A.cam((-340, 955.4, -326, 966), half_h=6.0, bias=(1.0, -1.0))

# ================================================================ the west side, closed
# The mountain's mass behind the face, so nothing gets round the ridge. Its top (y 962,
# under a11's own wall) is grip, level with the exit ledge's foot: never a slick flat.
_xs = round(-314.0 - 25.9 * (923.0 - 880.0) / 81.6, 3)  # (its east line at the two models' joint, 923)
A.solid([(-314.0, 880.0), (-362.0, 880.0), (-362.0, 923.0), (_xs, 923.0)], "wet", skin="tormenta_ridge_mass")
A.solid([(_xs, 923.0), (-362.0, 923.0), (-362.0, 961.6), (-339.9, 961.6)], "wet", skin="tormenta_ridge_high")
A.solid([(-333.9, 962.0), (-362.0, 962.0), (-362.0, 961.6), (-339.9, 961.6), (-341.6, 959.4)], "rock2", skin="tormenta_ridge_high")
# The glacier's exit (a9.py's till 11-29, moved here with their skins' decos: in a9 the build drew them under a10's skins,
# SEAM): the porch, rock, top 886, x -312 .. -302, and the ridge's rock behind it.
A.ledge(-312.0, -302.0, 886.0, "rock", t=1.4, skin="tormenta_porch")
A.solid([(-341, 884.6), (-312, 884.6), (-312, 886.0), (-341, 886.0)], "rock", skin="tormenta_ridge_mass")

# ================================================================ the picture
# (a10_dress places the ridge's look: its flank, the nook and the cabin, the towers' bodies and collars,
# the painted cloud, the far towers and every skin. The sky, the storm's deck and the sea of cloud are
# given. Of the old cards only the gold under-lit cloud stays, until the frames are judged.)
# (the gold under-lit cloud card is out: "a flat orange card", the quality run's clean-up)

A.statue(-311.25, 914.05, pose="sit", flip=True)  # one of them, in the lee of the hut, facing the mast
# Light: cold on the rests, white on the mast, warm at the top. The cabin's amber is the porch's light.
for x, y in ((-296.2, 904.6), (-306.0, 916.2), (-289.3, 934.6), (-286.2, 945.6), (-298.3, 946.2),
             (-311.9, 946.6), (-330.4, 957.6)):
    A.light(x, y, color="#C6CFDC", rng=11.0, energy=0.55)  # (12-16: low and wide, no pool of light on the rock where no lamp is)
for x, y, z, col, rng, en in a10_dress.CABIN_LIGHTS:
    A.light(x, y, color=col, rng=rng, energy=en, z=z, flicker=True)
A.light(-310.0, 930.0, color="#FFFFFF", rng=14.0, energy=0.9, flicker=True)
A.light(-323.5, 949.5, color="#DDE8FF", rng=7.0, energy=0.5)
A.light(-335.0, 966.5, color="#FFC878", rng=14.0, energy=2.4)
# ================================================================ the never-built rows (12-16, note 291)
# Each one comes from something you can see, soft and sparse; none of them changes how a challenge plays.
# THE RAIN LEANS WITH EACH WIND (a band's own drops, blown its way), and falls straight in the metre where two winds meet.
# None above 952, and none under El Alero: it is dry there, and the brink drips a thin broken line past the porch's end.
RAIN = [(885.0, 892.5, -299.4, 3), (893.5, 897.5, -300.5, -3), (898.5, 903.5, -305.0, 3), (904.5, 913.5, WX0, -3), (914.5, 925.5, WX0, 2.5),
        (926.5, 933.5, WX0, -3), (934.5, 942.7, WX0, 2.5), (943.7, 952.0, WX0, 2.5)]
for y0, y1, x0, lean in RAIN:
    A.effect("rain", (x0, y0, WX1, y1), density=0.7, tone="drip", vel=(lean, -16.0))
for y in (893.0, 898.0, 904.0, 914.0, 926.0, 934.0):
    A.effect("rain", (-304.0, y - 0.5, WX1, y + 0.5), density=0.7, tone="drip", vel=(0.0, -16.0))
A.effect("rain", (-300.1, 884.6, -299.8, 891.7), density=3.0, tone="drip", vel=(0.3, -9.0))  # off El Alero's brink
# La Nube's cloud: wisps drifting behind you, between the rib's quartz and its blade, never in front.
A.effect("mist", (-330, 942, -314, 954), density=1.0, z=-2.2)
A.effect("mist", (-322, 936, -302, 948), density=0.5, z=-5.5)
# Rain runs round each lump of quartz and drips off under it: the lump itself stays dry.
for i, (x, y) in enumerate(NUBE[1:]):
    A.drips((x + 0.1, y - 0.36), (x + 0.1, y - 4.2), speed=4.0, gap=13.0, phase=round(i * 2.9, 1))
A.light(-314.5, 949.0, color="#BFD0EC", rng=12.0, energy=1.1, z=-1.0, pulse={"per": 8.5, "lo": 0.0, "hi": 1.0, "ph": 3.2, "on": 0.22})  # far lightning, now and then
# The keeper's cabin: smoke from the cowl, straight up between gusts and blown east in each gust of the lowest wind; the
# kettle's and the cup's steam; the lamp swinging in the gusts; the frog's croak as you come in under the roof.
A.effect("steam", (-303.65, 889.9, -303.4, 891.4), density=0.5, tone="#A8A296", speed=0.35, size=0.6, z=-2.1)
A.jet((-303.53, 890.0), "smoke", per=5.5, on=2.0, ph=0.0, dir=(1.0, 0.25), scale=0.45, sound=None, z=-2.1, every=0.25, tone="#A8A296")
A.effect("steam", (-303.8, 886.95, -303.65, 887.2), density=0.5, speed=0.25, size=0.22, life=1.4, z=-2.0)
A.effect("steam", (-304.84, 886.86, -304.76, 886.95), density=0.5, speed=0.15, size=0.12, life=1.2, z=-1.95)
A.sound("frog_croak", (-305.05, 886.9), "enter", rect=(-307.6, 886.0, -302.0, 888.6), db=-9.0)
# Snow off the glacier's top, blowing east.
A.effect("snow", (-296.0, 876.0, -281.0, 883.5), density=0.35, vel=(3.0, 0.3), life=3.0)
# The strike leaves a wisp of smoke at the tip and on the burnt planks, and for its instant the one who sits there is lit white.
A.jet((-310.0, 929.6), "smoke", per=6.0, on=1.4, ph=0.4, dir=(0.2, 1.0), scale=0.4, sound=None, z=0.1, every=0.3)
A.jet((-310.6, 913.55), "smoke", per=6.0, on=1.0, ph=0.4, dir=(0.0, 1.0), scale=0.3, sound=None, z=0.7, every=0.3)
A.light(-311.5, 914.9, color="#FFFFFF", rng=1.5, energy=2.2, z=0.9, pulse={"per": 6.0, "lo": 0.0, "hi": 1.0, "ph": 0.0, "on": 0.4})
# Rain thrown off each cup of the vane as it comes over the top (a cup stands 30 degrees short of it at every third of a turn).
A.emit("veleta", "tooth", (-2.5, 4.33), burst="drops", scale=0.6, dir=(0.87, 0.5), pitch_deg=120.0, near=24.0)
# The kites' paper rattles.
for k, pitch in ((1, 1.0), (3, 1.15)):
    A.sound("flag_flutter_loop", None, "loop", db=-17.0, pitch=pitch, reach=12.0, mover="papalote%d" % k, ride=True, off=(0.0, 0.0))
# The balloon's skin steams where the sun reaches it; the winch's pawl clicks as its cable comes tight and goes slack (the
# bob: 4 s up, 0.6 s wait, 4 s down, 0.6 s wait).
A.effect("steam", (-323.2, 965.0, -319.8, 967.6), density=0.2, speed=0.3, size=1.2, z=-0.6)
for ph in (4.0, 8.6):
    A.jet((-330.7, 956.1), "none", per=9.2, on=0.1, ph=ph, sound="lever_clunk", db=-17.0)
# Over the storm, no rain: water runs down the headwall's slabs in thin bright lines.
for dx, y0, y1, sp in ((-1.5, 955.6, 961.4, 1.1), (-3.4, 949.0, 960.8, 0.9), (-5.2, 953.5, 961.2, 1.0)):
    A.effect("waterfall", (F(y1) + dx - 0.1, y0, F(y0) + dx + 0.1, y1), path=[(F(y) + dx + 0.12 * ((k % 2) * 2 - 1), y) for k, y in
             enumerate([y1 - (y1 - y0) * t / 4.0 for t in range(5)])], width=0.07, speed=sp, through=True, mist=False, quiet=True, z=1.42)

# THE FROGS' SLIDE COMES THROUGH (note 102; st.py's FROG_SLIDE): its passage through the
# ridge's foot, y 886.2 .. 888.7, from the mountain's west side to the first ledge, is cut out
# of the mass here.
# (12-16: only its mouth is cut, the last 8 m to the ice plug at -315.2: behind the plug nobody goes, and the long square
# slot through the mass's face read as a hole in the mountain.)
def _cut_passage(x0=-318.0, x1=-307.0, y0=886.2, y1=888.7):
    from shapely.geometry import Polygon, box
    band = box(x0, y0, x1, y1)
    keep = []
    for s in A.solids:
        p = Polygon(s["pts"])
        if not p.intersects(band) or p.intersection(band).area < 1e-4:
            keep.append(s)
            continue
        rest = p.difference(band)
        for g in getattr(rest, "geoms", [rest]):
            if g.geom_type == "Polygon" and g.area > 1e-3:
                q = dict(s)
                q["pts"] = [[round(x, 3), round(y, 3)] for x, y in list(g.exterior.coords)[:-1]]
                keep.append(q)
    A.solids[:] = keep


_cut_passage()

a10_dress.dress(A)
for st, near, mv, how, kw in a10_dress.FOLLOWS:
    A.follow(st, near, mv, how, **kw)
# Every sock streams in its own wind's gusts and hangs between them, turning about its eye (note 302; a flipped one too).
for d in [d for d in A.decos if d["model"] == "tormenta_wind_sock"]:
    A.follow("tormenta_wind_sock", (d["at"][0], d["at"][1]), None, "wind", within=0.05, mode="sock", amp=60, pivot=(0.45, 1.44))


if __name__ == "__main__":
    A.save()

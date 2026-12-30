"""
A8 EL TELEFERICO: the broken cableway. Gondolas over a void.
  python tools/peak/areas/a8.py

The route, east then back west, always up:
  dock (688) -> line 1 -> line 2 -> the bare cable -> pylon 2 (landing 703, head 714.5)
  -> four chairs down to El Colmillo (703) -> the fang's overhang and slab to its top (725.4)
  -> the zipline west to the maintenance deck on pylon 2's roof (720)
  -> counterweights up to pylon 3's head (749) -> the dead gondola -> four express lines
  -> the high station's iced deck (786).

Outside, not sealed. Nothing here catches a fall: between the face and the fang is La
Garganta (X), east of the fang the bare slope (X and the cart ride).

THE TOWERS. A lattice tower drawn in this plane would be a wall (a 2D post can't be passed),
so every tower is a painted CARD behind the plane and only its fittings are solid: landings,
rungs, sheaves, heads. Pylon 2 alone has real legs, slick, below its landing (y 670..703),
so nobody climbs it from underneath.

THE CLOCKS. Lines 1 and 2 are the SAME loop (the same numbers), 12 m apart, half a lap of
exactly 12 m at 2 m/s, so they can never drift against each other. No `phase` is used
anywhere: a second car on a line gets the same loop written from the opposite corner, and
things that run against each other get their roads written from opposite ends.
"""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts, ngon, fling_speed
import a8_dress  # the cableway's scenery (the modelling run's): decos only

A = Area("a8", "cable")
TIN = {"sound": "tin_boom", "db": -6.0, "pitch": 0.95}  # (E2, 12-09, never-built 8.1: "a dull boom from the tin under your boots on the roof")

STEEL = "#8E3A20"  # the towers' card paint (behind the plane: scenery)
WIRE = "#3A2A22"  # scenery cables


def rot_pts(pts, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(x * c - y * s, x * s + y * c) for x, y in pts]


def wire(p0, p1, z=-0.5, t=0.09, tone=WIRE):
    """A scenery cable (a thin card): never solid. (a8_dress item 4: every one of them is the dress's
    now, cables 2 m back, lattice bays and brackets: this draws nothing.)"""
    return
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(dx, dy)
    nx, ny = -dy / L * t / 2, dx / L * t / 2
    A.card([(p0[0] + nx, p0[1] + ny), (p1[0] + nx, p1[1] + ny), (p1[0] - nx, p1[1] - ny), (p0[0] - nx, p0[1] - ny)],
           z=z, tone=tone, edge=False)


def tower(xw, xe, y0, y1, z=-1.2, bay=4.0, tone=STEEL):
    """A lattice tower as cards: two legs and a zigzag of braces. Scenery only. (a8_dress item 4:
    each tower stands 2.5 m back as the dress's lattice bays: this draws nothing.)"""
    return
    for x in (xw, xe):
        A.card([(x - 0.16, y0), (x + 0.16, y0), (x + 0.16, y1), (x - 0.16, y1)], z=z, tone=tone, edge=False)
    y, flip = y0, False
    while y < y1 - 0.5:
        yt = min(y + bay, y1)
        a, b = ((xw, y), (xe, yt)) if flip else ((xe, y), (xw, yt))
        wire(a, b, z=z, t=0.14, tone=tone)
        y, flip = yt, not flip


# ---------------------------------------------------------------- the gondola
# The mover's point is the cable grip. The car hangs under it:
#   hanger 0 .. -1.5, roof rail at -1.5, a 1.0 m window, end walls -2.6 .. -3.7, floor at -3.7.
# 2.6 wide, 2.2 tall. A foot rail runs out past each end at floor level:
#   wr: the west rail (what you catch), eb: the east boom (what you launch from: its tip has
#   2.4 m of clear air round it but for the boom itself).
def car_shapes(wr=1.6, eb=2.4):
    sh = [
        (box_pts(0.0, -0.75, 0.12, 1.5), "iron"),  # hanger
        (box_pts(0.0, -1.5, 2.6, 0.14), "paint"),  # roof rail
        (box_pts(0.0, -3.7, 2.6, 0.16), "paint"),  # floor
        (box_pts(-1.23, -3.15, 0.14, 1.1), "paint"),  # end walls (the window is above them)
        (box_pts(1.23, -3.15, 0.14, 1.1), "paint"),
    ]
    if wr > 0:
        sh.append((box_pts(-1.3 - wr / 2, -3.7, wr, 0.1), "iron"))
    if eb > 0:
        sh.append((box_pts(1.3 + eb / 2, -3.7, eb, 0.1), "iron"))
    return sh


def gondola(mid, pts, speed, mode, wr=1.6, eb=2.4, wait=0.0):
    mo = {"type": "path", "pts": [list(p) for p in pts], "speed": speed, "mode": mode, "trigger": "none"}
    if wait:
        mo["wait"] = wait
    # (Note 77, Parker 11-13: every gondola's step and rack are drawn: both cars' models have them
    # now, the four cars of lines 1 and 2 (wr 0.9) `gondola_tele`, the express cars (wr 0.6)
    # `tele_gondola_express`, each placed by the mover at its own size (the old car shows until a
    # model lands: KIT_FALLBACK).)
    shapes = car_shapes(wr, eb)
    model = "tele_gondola_express" if abs(wr - 0.6) < 0.01 else "gondola_tele"
    return A.mover(mid, pts[0], shapes, mo, model=model)


# ---------------------------------------------------------------- the east face (our stretch)
# Slick scree, 8 m of rock behind it, from a7's last point to a9's first. Nothing is built
# within 11 m of it but the two stations: what falls from above keeps falling.
FACE = [(-251.0, 684.0), (-256.6, 704.0), (-263.6, 727.0), (-270.8, 752.0), (-281.0, 784.0)]
A.wall(FACE, default="scree", thick=8.0, rock_on="left",
       skins={0: "tele_face", 1: "tele_face", 2: "tele_face", 3: "tele_face"})  # (12-16, the ST thread: one piece for the four, and the two bodies behind)

# ---------------------------------------------------------------- the dock (a7 built the deck, top 688, x -250..-236)
A.ledge(-240.0, -236.7, 688.7, "plank", t=0.7, skin="tele_gangway")  # the boarding gangway, on the deck's east end
A.box(-239.85, 689.3, 0.14, 1.2, "iron", skin="tele_gangway")  # its one rail post
# (The small slick patches that stood on this area's rest ledges are gone, every one. Parker 11-12: "remove them all they feel like bugs".)
# THE LOW STATION'S ROOF IS REAL (note 77; Parker 11-13: "Make the roof real"; page 8.1):
# tin on timber, 0.3 m thick, x -251.0 .. -237.6, its top 4.8 m over the deck. It can be held
# and stood on. Reached only from a car's step as the car comes down past its east end; from
# the deck and the gangway it is out of reach. It takes the place of the peaked roof card.
A.ledge(-251.0, -237.6, 692.8, "iron", t=0.3, skin="tele_roof_low", stand=TIN)  # (12-09, never-built 8.1: the tin booms underfoot)
A.challenge("8.1", "Abordar", (-238.6, 688.7), 2, "A",
            moves=[["reach", [-236.7, 688.7], [-236.6, 689.7]]])

# ---------------------------------------------------------------- 8.1 line 1: the dock to pylon 1 and back
# A loop: out low, up round the bull wheel, back high, down at the dock.
#   low leg (-234.4, 693.4) -> (-228.4, 694.8): 6 across, 1.4 up = 6.16 m. The rises are
#   12 - 6.16 = 5.84 m, so half a lap is exactly 12 m: at 2 m/s a lap is 12 s, and with two
#   cars at opposite corners ONE PASSES THE DOCK EVERY 6 s.
#   A car comes down the dock leg (2.9 s), its west rail tip stops 1.0 m over the gangway's
#   edge, at (-236.6, 689.7), and it leaves east at once. It is within 1.9 m of the edge for
#   1.1 s of every 6 (stepped through in time, not guessed). Miss it and you are still on
#   the dock (A).
#   These cars' rails are 0.9 m west and 2.4 m east: 5.9 m tip to tip, so the car going up
#   one end of the 6 m loop and the car coming down the other never touch.
#   The return car's boom passes 1.2 m over the low line: 0.9 m over a head on a roof.
RUN, RISE = 6.0, 1.4
VERT = 12.0 - math.hypot(RUN, RISE)  # 5.839
D_LO = (-234.4, 693.4)
D_HI = (D_LO[0], D_LO[1] + VERT)
E_LO = (D_LO[0] + RUN, D_LO[1] + RISE)
E_HI = (E_LO[0], E_LO[1] + VERT)
gondola("g1a", [E_LO, E_HI, D_HI, D_LO], 2.0, "loop", wr=0.9)  # t=0: at the foot of the east rise
gondola("g1b", [D_HI, D_LO, E_LO, E_HI], 2.0, "loop", wr=0.9)  # t=0: the opposite corner, half a lap on

# Pylon 1's head: the one static thing out here. A perch over the bull wheel, 1.06 m over
# the hangers' highest point, reached by climbing a car's hanger. The 8.2 warp stands here.
A.ledge(-229.6, -227.2, 702.0, "iron", t=0.3, skin="tele_perch")
A.box(-229.5, 702.5, 0.12, 1.0, "iron", skin="tele_perch")
tower(-229.9, -226.9, 664.0, 706.0)

# ---------------------------------------------------------------- 8.2 line 2: gondola to gondola
# Line 2 is the same loop (the same numbers, so the same lap to the last decimal: the two
# lines can never drift) 12 m east, turning the other way round: up its WEST end, east along
# the top, down its east end, back west along the bottom.
# THE WINDOW: at t = 0, 6, 12 ... a line 1 car starts up its east rise and a line 2 car starts
# up its west rise, both at 2 m/s, side by side for 2.9 s. Boom tip (-224.7) to rail tip
# (-218.6): 6.1 m, level, no relative motion. fling_speed(6.1, 0) = 4.1 m/s (F2).
# Then line 1 goes home west and line 2 carries you east. Between them: La Garganta.
W_LO = (E_LO[0] + 12.0, E_LO[1])
W_HI = (W_LO[0], W_LO[1] + VERT)
E2_HI = (W_HI[0] + RUN, W_HI[1] + RISE)  # (-210.4, 702.04)
E2_LO = (E2_HI[0], E2_HI[1] - VERT)  # (-210.4, 696.2)
gondola("g2a", [W_LO, W_HI, E2_HI, E2_LO], 2.0, "loop", wr=0.9)
gondola("g2b", [E2_HI, E2_LO, W_LO, W_HI], 2.0, "loop", wr=0.9)
A.challenge("8.2", "De Góndola a Góndola", (-228.4, 702.0), 4, "X",
            moves=[["fling", [-224.7, 694.0], [-218.6, 694.0], "F2"]])

# ---------------------------------------------------------------- 8.3 El Cable: one long jump
# (Note 79, Parker 11-13: "this whole pole does not need to be here, remove it so it's just a
# long jump".) The cable is gone, its five stretches, its frayed end and its clamp plate:
# nothing to hold between line 2's car and pylon 2. The car comes down its east leg (t = 0
# .. 2.9 of every 6 s) with its boom tip at x -206.7, y 698.3 falling to 692.5; from the tip
# to the west end of pylon 2's landing (-196.0, 703.0) is 10.7 m across and 4.7 m up: a
# release of about 6.8 m/s, the biggest kind of fling (F4), thrown from the boom. A miss
# falls into La Garganta as the cable's did. (How the snapped cable is drawn, a short end
# hanging from each pylon out of reach, is the area's design.)
C0, C1 = (-206.0, 700.0), (-194.0, 705.0)  # (where the cable ran: the scenery lines below still use its ends)
# (Its start mark stood on the clamp plate, which is gone: it is on pylon 1's perch now, the
# nearest still thing, at the perch's east end. Page 8.3.)
A.challenge("8.3", "El Cable", (-227.4, 702.0), 5, "X",
            moves=[["fling", [-206.7, 698.3], [-196.0, 703.0], "F4"]])

# ---------------------------------------------------------------- 8.4 El Pilon: pylon 2
# Real legs, slick, from below the frame up to the landing. Above it the tower is a card
# and you climb its fittings: a sheave, a sheave turning the other way, the head.
# (Note 81, Parker 11-13: "remove these poles, the jump from the wheels is enough": the brace
# and the rung are gone. The lower sheave turns up its east side and throws you across 3.7 m
# of air to the upper; the upper throws you 2.8 m up to the head's underside. Whether 9 rpm
# throws far enough is for play to show.)
A.box(-194.0, 686.4, 0.3, 32.8, "scree", skin="tele_pylon2_leg")  # legs, y 670 .. 702.8
A.box(-191.0, 686.4, 0.3, 32.8, "scree", skin="tele_pylon2_leg")
A.ledge(-196.0, -190.6, 703.0, "iron", t=0.3, skin="tele_landing")  # the landing, 5.4 m: the cable ends 1.6 m over its west end
tower(-194.0, -191.0, 703.0, 719.4)
A.wheel("sheave1", (-194.6, 705.8), 1.0, 9.0, spokes=4, kind="iron", rim=0.16, spoke_t=0.14, hub=0.28, model="cable_sheave", solid=True)  # counter-clockwise: its west side goes DOWN
A.wheel("sheave2", (-190.9, 710.3), 1.0, -9.0, spokes=4, kind="iron", rim=0.16, spoke_t=0.14, hub=0.28, model="cable_sheave", solid=True)  # clockwise: its east side goes DOWN
A.ledge(-194.8, -190.8, 714.5, "plank", t=0.3, skin="tele_head_deck")  # the head: a 4 m rest under the station roof
A.challenge("8.4", "El Pilón", (-194.7, 703.0), 4, "X",
            moves=[["reach", [-194.6, 703.0], [-194.6, 704.8]],
                   ["fling", [-193.6, 705.8], [-191.9, 710.3], "F3"],
                   ["fling", [-190.9, 711.3], [-191.5, 714.2], "F3"]])

# The station roof over the head, and the maintenance deck on its ridge (8.7 lands there).
# The roof is slick and 35 degrees: what lands on it slides off into the void, and nobody
# climbs from the head to the deck through it.
RIDGE = (-193.0, 719.45)
A.beam(RIDGE, (-197.6, 716.2), 0.3, "grease", skin="tele_tar_roof")
A.beam(RIDGE, (-187.6, 715.9), 0.3, "grease", skin="tele_tar_roof")

# ---------------------------------------------------------------- 8.5 Sillas Voladoras
# Four chairs on a line falling east to the fang: pivots 3.9 across and 2.6 down from each
# other (4.7 m). Hangers 3.2 m, swing 20 degrees each side (the seat moves 1.1 m each way),
# period 4 s. Phases 0, 1/2, 1/4, 3/4:
#   1 and 2, 3 and 4 swing against each other: seat edges close to 0.5 m and open to 4.9 m.
#   2 and 3 are a quarter out: 1.2 m to 4.2 m.
# Chair 1's seat edge comes to 0.6 m off the head (x -190.8). Chair 4's comes to 0.9 m off
# the fang's rib.
CHAIRS = [(-188.5, 716.5), (-184.6, 713.9), (-180.7, 711.3), (-176.8, 708.7)]
for i, (piv, ph) in enumerate(zip(CHAIRS, (0.0, 0.5, 0.25, 0.75))):
    # (Note 80, Parker 11-13: "make these poles background not play space": only the seat can be
    # touched; the pole is drawn by the chair's model, which the modelling run re-makes.)
    A.pendulum("chair%d" % (i + 1), piv, 3.2, 20.0, 4.0, phase=ph, bob=(1.2, 0.25), kind="plank", rod=0.12, rod_kind="iron",
               rod_solid=False, model="chair_tele")
A.challenge("8.5", "Sillas Voladoras", (-192.8, 714.5), 4, "X",
            moves=[["reach", [-190.8, 714.5], [-190.2, 713.4]],
                   ["reach", [-186.8, 713.4], [-185.5, 712.2]],
                   ["reach", [-175.15, 705.9], [-174.3, 705.9]]])

# ---------------------------------------------------------------- El Colmillo, from y 684 to its top
# Slick all over. Its west side leans out 3.6 m in 19 m (an 11 degree overhang) to a nose at
# (-176, 715), then a 38 degree slab runs back to the top. Its east side drops to the bare slope.
F_LO, F_HI = (-172.4, 696.0), (-176.0, 715.0)  # the overhang
S_LO, S_HI = (-174.8, 717.4), (-165.6, 725.0)  # the slab
# (page 8.6, the walls rule: its east side, which holds nothing, takes the designed outline: it leans
# up to 0.8 m and is notched 0.9 m deep at 705.6 .. 707.3. tele_colmillo is made to it.)
FANG_EAST = [(-158.5, 697.0), (-159.2, 701.5), (-159.7, 705.4), (-160.6, 705.6), (-160.6, 707.3), (-161.6, 710.4),
             (-161.5, 714.6), (-163.3, 718.0), (-163.2, 721.8), (-164.3, 724.4)]
A.solid([(-172.0, 684.0), (-158.0, 684.0)] + FANG_EAST + [(-164.4, 725.0), S_HI, S_LO, F_HI, F_LO], "scree", skin="tele_colmillo")


def on_face(y, out=0.0):
    """A point on the overhang at height y, `out` metres off the rock."""
    t = (y - F_LO[1]) / (F_HI[1] - F_LO[1])
    return (F_LO[0] + (F_HI[0] - F_LO[0]) * t - 0.982 * out, y - 0.186 * out)


def on_slab(s, out=0.0):
    L = math.dist(S_LO, S_HI)
    ux, uy = (S_HI[0] - S_LO[0]) / L, (S_HI[1] - S_LO[1]) / L
    return (S_LO[0] + ux * s - uy * out, S_LO[1] + uy * s + ux * out)


# ---------------------------------------------------------------- 8.6 El Colmillo: the overhang
A.ledge(-174.8, -173.5, 702.9, "rock", t=0.5, skin="tele_colmillo")  # a foot ledge under the chairs: the only stance
A.patch(on_face(703.2), on_face(706.6), "rock", t=0.3, skin="tele_colmillo")  # the rib chair 4 swings to: 3.4 m of grip
FANG_HOLDS = [on_face(y, 0.1) for y in (708.3, 710.1, 711.9, 713.7)]  # 1.83 m apart up the overhang
FANG_HOLDS.append((-176.15, 714.95))  # the nose
FANG_HOLDS.append((-175.43, 716.36))  # over it
FANG_HOLDS += [on_slab(s, 0.1) for s in (0.5, 2.3, 4.1, 5.9, 7.7, 9.5, 11.2)]  # the slab, 1.8 m apart
_CHALK_V = (0, 2, 1, 3, 0, 1, 2, 3, 1, 0, 3, 2, 0)  # (12-03: each hold wears one of four chalk nodules, as a8_dress places them)
for _i, (hx, hy) in enumerate(FANG_HOLDS):
    A.hold(hx, hy, 0.2, "rock", skin="tele_chalk_block_v%d" % (_CHALK_V[_i % 13] + 1),
           hold={"type": "touch", "take": {"burst": "chalk", "scale": 0.5}})  # (E2, 12-09, never-built 8.6: chalk dust as a hand takes it)  # (thirteen chalk blocks: a8_dress places each at KNOBS)
A.ledge(-166.6, -164.0, 725.4, "iron", t=0.4, skin="tele_fang_anchor")  # the anchor plate on the top: 2.6 m
A.box(-164.25, 726.75, 0.2, 2.7, "iron", skin="tele_fang_anchor", ghost=True)  # the zipline's anchor post (12-03: drawn, not touched, so you walk past it into the house's station)
# THE HOUSE ON THE FANG'S TOP (Parker 12-03: "a whole little house there, with the zipline zone on the left and then a little
# station you can walk through, then a balcony overlooking the void on the right with a frog with his hands up on the railing").
# Its floor carries the plate's height east over the void, on braces bolted to the fang's east face; the railing stands
# behind the play space, so the long fall east (all the way down the front of the mountain) stays open.
A.ledge(-164.0, -155.0, 725.4, "plank", t=0.3, skin="tele_fang_house")
# (12-18, Parker drew a rail across the balcony's far end: it crosses the play space, so it is solid and held. The long fall
# is over it now.)
A.box(-155.1, 725.905, 0.13, 1.01, "plank", skin="tele_fang_house")
_route = [list(on_face(706.6))] + [list(p) for p in FANG_HOLDS] + [[-166.6, 725.2]]
A.challenge("8.6", "El Colmillo", (-174.3, 702.9), 4, "X",
            moves=[["reach", _route[i], _route[i + 1]] for i in range(len(_route) - 1)])

# ---------------------------------------------------------------- 8.7 Tirolesa
# The trolley waits 2.7 m over the plate; its handle hangs 0.9 m under it (1.8 m over the plate).
# Grab it and it goes: 20 m west at 9 m/s (2.2 s), falling 3 m, and STOPS DEAD at (-186, 725.1),
# 4 m short of the maintenance deck (top 720, x -196..-190). The cable beyond is gone.
#   Let go AT the stop: feet at 722.1, moving (-8.9, -1.35): 0.84 s, 7.4 m, down at x -193.4.
#   Let go 0.3 s early: 2.7 m further back and 0.4 m higher: down at x -191.7.
#   Let go 0.45 s early: down at x -190.8, the east lip. Earlier is short: the slick roof,
#   then the void. So the window is the last 0.45 s of the ride.
#   Hold on past the stop and you are hanging 4 m short of the deck with the swing you
#   arrived with: one more chance, a 4 m fling. The trolley goes home 6 s later.
# (Note 82, Parker 11-13: "The zip line should go all the way instead of stopping".) Now it
# runs on to over the middle of the deck and slows to a stop there (6 m/s2 at the end), its
# handle 2 m over the planks: let go and stand. No timed release. (What is left as the
# challenge, and how the end looks, are the area's design.)
Z0, Z1 = (-166.2, 728.1), (-193.0, 722.9)
# (note 77, page 8.7: only the bar and the stem are solid; the trolley's body runs on the line 2 m back)
A.mover("zip", Z0, [(box_pts(0.0, -0.45, 0.06, 0.9), "iron"), (box_pts(0.0, -0.9, 0.7, 0.12), "paint")],
        {"type": "path", "pts": [list(Z0), list(Z1)], "speed": 9.0, "mode": "once", "trigger": "grab", "reset": 6.0, "accel": 30.0,
         "decel": 6.0},
        model="zip_trolley_tele")
A.ledge(-196.0, -190.0, 720.0, "plank", t=0.4, skin="tele_maint_deck")  # the maintenance deck: 6 m
A.challenge("8.7", "Tirolesa", (-165.3, 725.4), 3, "X",
            moves=[["reach", [-166.2, 725.4], [-166.2, 727.2]],
                   ["ride", list(Z0), list(Z1)]])

# ---------------------------------------------------------------- 8.8 Contrapesos
# Four blocks (1.6 x 1.2) on two cables 3.2 m apart, west of the deck: a 1.6 m gap between
# the columns. Each rides 7 m at 1.697 m/s (4.125 s) and waits 1 s at each end; 10.25 s a round (the express cars' run).
# The columns run against each other, and each block's top meets the next one's bottom:
#   A1 720.5 .. 727.5   B1 727.5 .. 734.5   A2 734.5 .. 741.5   B2 741.5 .. 748.5
# so twice a round two tops stand level for 1 s, 1.6 m apart. Step across then.
# A1 at its foot is 0.3 m off the deck and 0.5 m over it. B2 at its top is 0.4 m off pylon 3's head.
XA, XB = -197.1, -200.3
BLOCK = [(box_pts(0.0, -0.6, 1.6, 1.2), "paint"), (box_pts(0.0, 0.25, 0.1, 0.5), "iron")]
for mid, x, ya, yb in (("cw_a1", XA, 720.5, 727.5), ("cw_b1", XB, 734.5, 727.5), ("cw_a2", XA, 734.5, 741.5), ("cw_b2", XB, 748.5, 741.5)):
    # (page 8.8: the weights and the express cars are one machine, so their times match: the weights
    # take the cars' 10.25 s, 7 m at 1.697 m/s and 1 s at each end. The Director, 11-14; a first guess for Parker.)
    A.mover(mid, (x, ya), BLOCK, {"type": "path", "pts": [[x, ya], [x, yb]], "speed": 1.697, "mode": "pingpong", "wait": 1.0, "trigger": "none"},
            model="counterweight_hung_tele")
A.challenge("8.8", "Contrapesos", (-193.0, 720.0), 3, "X",
            moves=[["reach", [-196.0, 720.0], [-196.3, 720.5]],
                   ["reach", [XA - 0.8, 727.5], [XB + 0.8, 727.5]],
                   ["reach", [XB + 0.8, 734.5], [XA - 0.8, 734.5]],
                   ["reach", [XA - 0.8, 741.5], [XB + 0.8, 741.5]],
                   ["reach", [XB - 0.8, 748.5], [-201.5, 749.0]]])

# ---------------------------------------------------------------- pylon 3's head (a card tower; only the head is solid)
A.ledge(-205.6, -201.5, 749.0, "plank", t=0.4, skin="tele_head_p3")  # 4.1 m: the rest before the dead gondola
A.box(-205.45, 749.6, 0.14, 1.2, "iron", skin="tele_head_p3")  # the rail post you lean out from
# The crossarm the dead car hangs from: the tower's, and towers are never held (note 80,
# page 8.9). Not solid now, and 2.5 m back.
wire((-202.0, 754.6), (-209.2, 754.6), z=-2.5, t=0.25, tone=STEEL)
tower(-205.0, -202.4, 664.0, 754.6)

# ---------------------------------------------------------------- 8.9 La Gondola Rota
# A real body, 120 kg, on a hinge at its ONE hanger, which holds the roof's east corner: so it
# hangs crooked (about 30 degrees, west end low) and swings when you move on it. The shapes
# below are written at rest (centre of mass under the hinge) so it doesn't lurch at load.
# In by the east window (1 m high, facing the head), out by the roof hatch (0.9 m), down to
# the boom on its low west end, pump the car, and go: 4 m west and 0.6 m down to the boom of
# express line 1's car, which waits 1.5 s at its east end every 20 s. A grate hangs under
# that car's west rail for anyone who'd rather land on something still (9 m: F3).
HINGE = (-208.6, 754.2)
_dead = [
    (box_pts(0.0, -0.75, 0.12, 1.5), "iron"),  # the hanger, to the roof's east corner
    (box_pts(-0.4, -1.5, 0.8, 0.14), "paint"),  # roof, east piece
    (box_pts(-2.15, -1.5, 0.9, 0.14), "paint"),  # roof, west piece (the hatch is between)
    (box_pts(-1.3, -3.7, 2.6, 0.16), "paint"),  # floor
    (box_pts(-0.07, -3.15, 0.14, 1.1), "paint"),  # east end wall (the window is above it)
    (box_pts(-2.53, -3.15, 0.14, 1.1), "paint"),  # west end wall
    (box_pts(-3.4, -3.7, 1.6, 0.1), "iron"),  # the boom on the west end
]


def _centroid(shapes):
    sa = sx = sy = 0.0
    for pts, _ in shapes:
        a = abs(sum(pts[i][0] * pts[(i + 1) % 4][1] - pts[(i + 1) % 4][0] * pts[i][1] for i in range(4))) / 2
        sa += a
        sx += a * sum(p[0] for p in pts) / 4
        sy += a * sum(p[1] for p in pts) / 4
    return sx / sa, sy / sa


_cx, _cy = _centroid(_dead)
DEAD_TILT = math.degrees(math.atan2(_cx, _cy)) - 180.0 if _cy > 0 else math.degrees(math.atan(_cx / _cy))
A.body("dead_gondola", HINGE, [(rot_pts(p, DEAD_TILT), k) for p, k in _dead], mass=120.0, hinge=HINGE, limits=(-55.0, 55.0), damp=0.3,
       model="gondola_dead_tele")


def dead_pt(x, y):
    p = rot_pts([(x, y)], DEAD_TILT)[0]
    return [round(HINGE[0] + p[0], 2), round(HINGE[1] + p[1], 2)]


A.challenge("8.9", "La Góndola Rota", (-203.5, 749.0), 4, "X",
            moves=[["reach", [-205.45, 750.2], dead_pt(0.0, -3.7)],
                   ["fling", dead_pt(-4.2, -3.7), [-214.8, 748.4], "F2"]])

# ---------------------------------------------------------------- 8.10 Via Rapida: four express lines
# Four parallel lines, 5.1 m one over the next, each 47.5 across and 22.5 up (52.56 m), from
# x -218.5 to x -266. One car on each, 6 m/s (8.8 s a run), 1.5 s at each end: 20.5 s a round.
# Lines 1 and 3 start at their east ends, 2 and 4 at their west ends: so every 10.3 s each
# car passes the car of the line above it, mid-span, at 12 m/s between them.
# THE TRANSFER. The lines climb west, so an upper car's lowest point as it goes over a lower
# car is its short WEST rail (0.6 m): its tip clears the lower car's cable grip by 0.43 m.
# A climber standing on the lower roof beside the hanger has their head 0.13 m under that and
# their raised hand 0.2 m over it. Stand tall, hand up, and the rail takes you (or go up the
# hanger and take the floor behind it, 0.25 m higher). Three times: 1 to 2, 2 to 3, 3 to 4.
# After each you have 10 s to get from the rail to the roof. Then ride 4 to its west end.
EX_GAP = 5.1
EX_E, EX_W = (-218.5, 752.1), (-266.0, 774.6)  # line 1; line k is 5.1 (k - 1) higher
EX_SLOPE = (EX_W[1] - EX_E[1]) / (EX_E[0] - EX_W[0])
for k in range(4):
    e, w = (EX_E[0], EX_E[1] + EX_GAP * k), (EX_W[0], EX_W[1] + EX_GAP * k)
    gondola("ex%d" % (k + 1), [e, w] if k % 2 == 0 else [w, e], 6.0, "pingpong", wr=0.6, eb=2.4, wait=1.5)
A.ledge(-221.0, -219.4, 746.5, "iron", t=0.25, skin="tele_grate")  # the grate under line 1's west rail at its east stop (the 8.10 warp)
_mid = ((EX_E[0] + EX_W[0]) / 2, (EX_E[1] + EX_W[1]) / 2)
A.challenge("8.10", "Vía Rápida", (-220.2, 746.5), 5, "X",
            moves=[["reach", [-220.2, 746.5], [-220.2, 748.35]]] +
                  [["reach", [_mid[0], _mid[1] + EX_GAP * k - 0.3], [_mid[0], _mid[1] + EX_GAP * k + 0.45]] for k in range(3)])

# ---------------------------------------------------------------- 8.11 La Estacion Alta: the first ice
# The deck: top 786, x -282 .. -268, against the face. ICE (it holds 2 s, then lets go, and
# takes you again 0.6 s later) with three dry patches. Line 4's car stops for 1.5 s with its
# west rail tip (-267.9, 786.2) on the deck's east edge and 0.15 m above it.
# (page 8.11: "all three [dry patches] are plank": two had the rock's colour)
# (12-16: each wears its own skin, the kit's `tele_deck_*`: no game-drawn cyan ice or honey planks)
for x0, x1, kind, sk, fl in ((-271.0, -268.0, "ice", "tele_deck_ice_3", False), (-272.6, -271.0, "plank", "tele_deck_plank_16", False),
                             (-276.4, -272.6, "ice", "tele_deck_ice_38", False), (-277.6, -276.4, "plank", "tele_deck_plank_12", False),
                             (-280.6, -277.6, "ice", "tele_deck_ice_3", True), (-282.0, -280.6, "plank", "tele_deck_plank_14", False)):
    A.ledge(x0, x1, 786.0, kind, t=0.6, skin=sk)
    A.deco(sk, round((x0 + x1) / 2, 3), 785.4, z=0.0, size=(round(x1 - x0, 2), 0.6, 2.4), tone="ice" if kind == "ice" else "wood", skin=True, flip=fl)
# Black ice under its east end: the deck can only be taken from above, off line 4.
# The face behind the deck's west end, where our wall's top meets a9's first slab: one plug of
# scree on the face's own line, so no crack is left under the boards.
A.solid([(-289.0, 782.0), (-280.4, 782.0), (-281.0, 784.0), (-281.4, 785.4), (-289.0, 785.4)], "scree", skin="tele_face")
A.solid([(-268.0, 785.4), (-268.0, 782.9), (-269.9, 785.4)], "blackice", skin="tele_deck_blackice")  # (its top the deck's underside, 785.4: at 785.42 it
# overlapped the board 2 cm and their east ends flickered in one plane, ZFIGHT, 11-29)
A.box(-267.93, 784.44, 0.14, 3.08, "blackice", skin="tele_deck_blackice")  # and up its east edge, to 2 cm under the top
A.deco("tele_deck_blackice", -268.88, 782.9, z=0.0, size=(2.04, 3.08, 2.4), tone="#3A4A62", skin=True)
wire((-270.4, 785.3), (-279.4, 777.8), z=-0.7, t=0.3, tone=STEEL)  # its strut to the face: a card (a solid one would make a slick pocket against the face)
# THE HIGH STATION'S ROOF IS REAL (note 77; page 8.11): tin on timber, 0.3 m thick, x -281.4
# .. -268.0, its top 790.8, 4.8 m over the deck. West of x -271.5 the glacier's lip lies on it,
# so only its east 3.5 m is open, and a glaze of black ice lies on the west 1.9 m of that
# (x -271.5 .. -269.6, 0.15 thick): a drop from the roof's west end would skip the first ice.
# What can be stood on is its last 1.6 m. Reached from the fourth car's roof as it stops.
A.ledge(-281.4, -268.0, 790.8, "iron", t=0.3, skin="tele_roof_high", stand=TIN)
A.ledge(-271.5, -269.6, 790.95, "blackice", t=0.15, skin="tele_roof_high")
A.challenge("8.11", "La Estación Alta", (-268.8, 786.0), 3, "X",
            moves=[["reach", [-267.9, 786.2], [-268.3, 786.0]],
                   ["reach", [-269.4, 786.0], [-271.0, 786.0]]])

# ---------------------------------------------------------------- the picture (all scenery: cards and props)
# Late afternoon over the void. (TRIAL, Parker's far-facade rule, 11-13: the area's own
# stand-in far view is out, so the Peak's real far layers show through the void: the painted
# valley with the town on it, the two painted ranges and the rows of cloud
# (stages/peak/peak_backdrop.gd). It was three flat cards of far range at z -30, -22 and -14
# in "#C98F6A", "#A9785E" and "#7E5E58", a `town_tiny` standing on the nearest at
# (-196, 689), and a `sun_low` at (-150, 742).)
# (no cloud floor: under the cars lie the valley and the town of the given far view. a8_dress item 4)
A.effect("dust", (-240, 690, -160, 730), density=0.2, tone="gold")  # gold motes in the low sun
A.effect("snow", (-285, 770, -262, 792), density=0.3)  # the first flakes at the high station

# The other towers.
tower(-217.9, -214.9, 664.0, 708.0)  # line 2's west tower
tower(-211.9, -208.9, 664.0, 708.0)  # line 2's east tower (the broken cable hangs off it)
tower(-245.5, -242.5, 688.0, 795.0, z=-1.6)  # the express lines' mid tower: it stands on the low station
tower(-198.6, -195.6, 719.4, 756.0, z=-1.4, tone="#7A3420")  # the counterweight frame over the roof

# Scenery cables: the lines the cars ride, the dead spans, the zipline.
for a, b in ((D_LO, E_LO), (D_HI, E_HI), (W_LO, E2_LO), (W_HI, E2_HI), (Z0, Z1), ((-164.25, 728.1), Z0)):
    wire(a, b)
for k in range(4):
    wire((EX_E[0] + 4.0, EX_E[1] + EX_GAP * k - 4.0 * EX_SLOPE), (EX_W[0] - 13.0, EX_W[1] + EX_GAP * k + 13.0 * EX_SLOPE))
wire((-188.5, 716.6), (-175.2, 707.7))  # the chairlift's cable, roof eave to the fang
for x in (XA, XB):
    wire((x, 721.0), (x, 755.8), z=-0.4, t=0.07)  # the counterweights' cables
wire((-196.0, 755.9), (-205.0, 755.9), t=0.2, tone=STEEL)  # the frame's top beam
wire(E2_HI, C0)  # line 2's old cable, running on as the bare one
wire(HINGE, (-209.0, 754.6), t=0.12, tone=STEEL)

# The stations.
# (the two stations' peaked roof cards are gone: the roofs are real, note 77)
# (The wheels, signs, crests, toolbox, oil can, ticket booth, pennants and the five lit lanterns are
# the dress's now, out of the play space; every lantern on the cableway is cold but the frog's.)
A.deco("glove_frozen", -279.0, 786.0, z=-0.6, size=(0.34, 0.21, 0.18), tone="accent")  # (in the play space by design: page 8.11)
A.light(-165.3, 727.6, color="#FFD890", rng=10.0, energy=1.0)  # the fang's top catches the last sun

# ---------------------------------------------------------------- the camera: show the drop
A.cam((-262, 684, -236, 702), half_h=6.5, bias=(3.0, 0.0))  # the dock
A.cam((-236, 684, -206.5, 712), half_h=11.0, bias=(2.0, -3.5))  # lines 1 and 2: both cars and the void
A.cam((-206.5, 690, -190.4, 719), half_h=9.0, bias=(2.0, -3.0))  # the cable and pylon 2
A.cam((-190.4, 696, -177.0, 719), half_h=10.0, bias=(2.0, -3.5))  # the chairs
A.cam((-177.0, 696, -158.0, 722), half_h=8.0, bias=(-2.0, -2.0))  # the fang
A.cam((-190.0, 722, -154.0, 736), half_h=13.0, bias=(-10.0, -3.0))  # the top and the zipline: the deck is in frame (to -154: the house's balcony, 12-03)
A.cam((-207.0, 719, -190.0, 746.0), half_h=9.0, bias=(-2.0, -2.0))  # the deck and the counterweights
A.cam((-216.0, 746.0, -200.0, 762), half_h=9.0, bias=(-5.0, -2.0))  # pylon 3 and the dead gondola
A.cam((-268.0, 742, -216.0, 796), half_h=14.0, bias=(0.0, -3.0))  # the express lines
A.cam((-285.0, 782, -268.0, 796), half_h=7.0, bias=(-2.0, 1.0))  # the high station

# ================================================================ the dress (the modelling run's)
a8_dress.dress(A)
A.light(a8_dress.FROG_LIGHT[0], a8_dress.FROG_LIGHT[1], color="#FFB860", rng=4.0, energy=0.9, flicker=True)  # the frog's: the one warm light for 100 m
# things that turn (a8_dress item 8)
A.follow("tele_bull_wheel_grey", (-232.2, 696.3), "g1a", "roll", r=2.2)
A.follow("tele_bull_wheel_grey", (-214.2, 697.72), "g2a", "roll", r=2.2)
for _p in (D_LO, E_LO, E_HI, D_HI):
    A.follow("tele_guide_wheel", _p, "g1a", "roll", r=0.5)
for _p in (W_LO, E2_LO, E2_HI, W_HI):
    A.follow("tele_guide_wheel", _p, "g2a", "roll", r=0.5)
for _k in range(4):
    A.follow("tele_guide_wheel", a8_dress.EX_ARM_WHEELS[_k], "ex%d" % (_k + 1), "roll", r=0.5)
for _k in range(4):
    A.follow("tele_guide_wheel", a8_dress.SADDLES[_k], "ex%d" % (_k + 1), "roll", r=0.4)
A.follow("tele_winding_drum", (-220.2, 755.2), "ex1", "roll", r=0.9)
A.follow("tele_bull_wheel_frosted", (-269.0, 788.2), "ex4", "roll", r=2.2)
A.follow("tele_top_wheel", (-198.7, 757.4), "cw_a1", "roll", r=1.6, node="tele_top_wheel")  # (12-16: the wheel alone; the cable over it is its own object and stays)
A.follow("tele_wind_engine", (-234.4, 706.2), "g1a", "roll", r=2.5)
A.follow("tele_wind_engine", (-192.5, 730.0), "sheave1", "spin")
A.follow("tele_wind_engine", (-203.7, 761.6), "sheave1", "spin")
A.follow("tele_shaft_pulley", (-192.5, 713.0), "sheave1", "spin")

# ================================================================ the never-built rows (12-09, note 291; AREA_PASS_1209)
# Each one an effect from something you can see, soft and sparse; none of them changes how a challenge plays.
# The wind (E4): steady east over 8.0 to 8.10, look "flags": no lines and no push, only the three streamer poles fly
# the game's streamers in it (pylon 1's top, the fang's horn, pylon 3's head). The two socks stream in it, turning about
# their eyes (the Director's `pivot`, 2db7584a), and every pennant line's pennants stream on their cord (12-16: `pennant_line`
# in parts, the follower's mode "pennants", put on by a8_dress.pennants()).
A.wind((-262.0, 684.0, -150.0, 800.0), (3.0, 0.0), look="flags")
for _sx, _sy in ((-214.9, 709.0), (-199.5, 715.3)):  # (a8_dress sock(): the post's foot; the sock hung from its top, flipped)
    A.follow("wind_sock", (_sx + 0.45, _sy + 1.6 - 1.44), None, "wind", mode="sock", amp=60, pivot=(0.45, 1.44))
# 8.0: the cars hum on the cable, heard loudest as each one turns under pylon 1's grating (a loop riding each car).
for _g in ("g1a", "g1b"):
    A.sound("gondola_hum_loop", None, "loop", db=-17.0, pitch=0.9, reach=18.0, mover=_g, ride=True, off=(0.0, 0.0))
# 8.1: a creak as a car's step takes your weight (a hand taking the car: E1 "take"). The tin's boom is the roofs' `stand`.
for _g in ("g1a", "g1b", "g2a", "g2b", "ex1", "ex2", "ex3", "ex4"):
    A.emit(_g, "take", (0.0, -3.7), sound="plank_creak", db=-9.0, pitch=0.8)
# 8.3: the two frayed ends stirring slowly, stiff (E5 sway about their tops, never swinging like rope).
A.follow("tele_cable_snapped", (-207.4, 712.0), None, "sway", amp=2.5, period=6.0, phase=0.0)
A.follow("tele_cable_snapped", (-199.3, 715.0), None, "sway", amp=2.5, period=6.8, phase=2.3)
# 8.4: red paint flakes off the lower sheave's rim where a hand takes it (the rim's foot, over the landing); a dry squeal
# from the upper sheave once a turn (E1 "tooth" at 360 degrees).
A.emit("sheave1", "take", (0.0, -1.0), burst="flakes", scale=0.6, tone="#B5532A", dir=(0.0, -1.0), z=0.3)
A.emit("sheave2", "tooth", (0.0, 0.0), sound="pulley_squeak", db=-13.0, pitch=0.85, pitch_deg=360.0, near=20.0)
# 8.5: each seat creaks at the end of its swing (the swing's ends: angle = amp sin(2 pi (t / 4 + phase)), so every 2 s
# from 4 (0.25 - phase)).
for _i, (_piv, _ph) in enumerate(zip(CHAIRS, (0.0, 0.5, 0.25, 0.75))):
    A.sound("plank_creak", (_piv[0], _piv[1] - 3.2), "every", per=2.0, ph=round((4.0 * (0.25 - _ph)) % 2.0, 3), db=-17.0,
            pitch=0.8 + 0.06 * _i, reach=12.0)
# 8.8: a soft clunk as a block comes to a level plate (both ends of each block's road).
for _mid, _x in (("cw_a1", XA), ("cw_b1", XB), ("cw_a2", XA), ("cw_b2", XB)):
    _side = -0.8 if _x == XA else 0.8  # (the plates stand in the gap between the columns)
    for _on in ("out_end", "in_end"):
        A.emit(_mid, _on, (_side, 0.0), sound="gondola_clunk", db=-15.0, pitch=0.7, near=16.0)
# 8.9: the dead car groans as it swings and sheds paint and rust from its carriage (E9: while it turns), and its door
# swings a beat behind it (the door is its own model, placed at its hinge pin: a8_dress).
A.emit("dead_gondola", "turn", (0.0, 0.0), sound="rope_creak", db=-10.0, pitch=0.6, over=12.0, every=1.8)
A.emit("dead_gondola", "turn", (0.0, 0.0), burst="flakes", scale=0.5, tone="#B5532A", dir=(0.0, -1.0), z=-1.9, over=15.0, every=0.8)
A.follow("gondola_dead_tele_door", a8_dress.DEAD_DOOR, None, "lag", body="dead_gondola", lag=0.6, limit=10)
# 8.10: a hum rising on each express cable before its car comes into frame (a loop riding the car, up from silence as
# it comes east, toward the grate and the climber: lines 1 and 3 run from their east ends, share 0 there); a clack at
# the middle tower's saddle as each car goes through (the cars' own clock: smoothstep along each leg, 1.5 s waits).
_EX_L = math.dist(EX_E, EX_W)
_EX_LEG = _EX_L / 6.0
_EX_CYC = 2.0 * (_EX_LEG + 1.5)


def _unease(e):
    lo, hi = 0.0, 1.0
    for _ in range(40):
        m = (lo + hi) / 2
        lo, hi = (m, hi) if m * m * (3 - 2 * m) < e else (lo, m)
    return (lo + hi) / 2


_SAD = (EX_E[0] - a8_dress.SADDLES[0][0]) / (EX_E[0] - EX_W[0])  # (the saddle's share of the road from the east end)
for _k in range(4):
    _mid = "ex%d" % (_k + 1)
    _share = _SAD if _k % 2 == 0 else 1.0 - _SAD  # (its share from the car's own home end)
    _u = _unease(_share)
    _times = (_u * _EX_LEG, _EX_LEG + 1.5 + (1.0 - _u) * _EX_LEG)  # (going out, coming home)
    for _tp in _times:
        A.sound("cart_clack", a8_dress.SADDLES[_k], "every", per=round(_EX_CYC, 4), ph=round(_tp, 3), db=-12.0, pitch=0.75, reach=26.0)
    A.sound("gondola_hum_loop", None, "loop", db=-13.0, pitch=0.8 + 0.05 * _k, reach=34.0, mover=_mid, ride=True,
            swell=(0.6, 0.0) if _k % 2 == 0 else (0.4, 1.0))
# 8.11: frost shaken off the high bull wheel each time it turns back (ex4 stops at each end; the wheel rolls with it),
# from its top, over its face; and the deck in a cool shade (a negative light taking the warm away) while the towers
# behind stay gold.
_W4, _E4 = (EX_W[0], EX_W[1] + EX_GAP * 3), (EX_E[0], EX_E[1] + EX_GAP * 3)
for _on, _home in (("in_end", _W4), ("out_end", _E4)):
    A.emit("ex4", _on, (round(-269.0 - _home[0], 3), round(789.6 - _home[1], 3)), burst="frost", scale=0.8, dir=(0.0, -1.0), z=-1.9)
A.light(-275.0, 786.4, color="#FFB070", rng=4.2, energy=0.3, z=0.4, negative=True)  # (low over the planks, short of the house 4 m back: r1 smeared it teal)
# 8.0 (the fang house's frog, 12-18): he warns you off the fall: he turns to you as you come, his raised arms shake, his
# lids blink every 4 s (modelled shut: only this rig hides them).
A.follow("frog_warn_tele", (-155.48, 726.4), None, "rig",
         parts=[{"node": "frog_head", "do": "turn", "amp": 34, "within": 16.0, "rate": 4.0},
                {"node": "frog_arms", "do": "twitch", "axis": "z", "per": 0.42, "amp": 11},
                {"node": "frog_lids", "do": "blink", "per": 4}])
# (8.1's car shadow over the low roof is FLAGGED, the Director's call 12-09: `tele_car_shadow` did not pass, only a
# Decal would, and line 1's cars never pass over the low roof anyway.)

if __name__ == "__main__":
    print("dead gondola hangs at %.1f deg; 8.9 fling needs %.2f m/s" % (
        DEAD_TILT, fling_speed(abs(-214.8 - dead_pt(-4.2, -3.7)[0]), 748.4 - dead_pt(-4.2, -3.7)[1])))
    A.save()

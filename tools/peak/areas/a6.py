"""
A6 LA CHIMENEA: the steam chimney. An old forge inside the mountain: heat, then the sky.
  python tools/peak/areas/a6.py

The room is one tall furnace hall (x -291 .. -236, y 478 .. 541) under a flue that narrows
to the crack and the door to daylight at (-234, 580). Everything hangs in the open hall, so
a miss falls to the floor by the well mouth (cost A). The upper flue sheds its fallers down
the forge hood (a slick 35 degree slab) and off its spout into the same fall line.
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts
import a6_dress  # the chimney's scenery (the modelling run's): decos only

A = Area("a6", "chimney")
SKY = "#99B6C8"  # (12-02 r2: #718894 landed too dark in w7, L102 at 6.9's foot and L90 at the grates; this sits about three quarters of the way back, aiming at L~165 / ~155, under the clip. r1, the w6 scene review: #A6C8DA under the crack lamps rendered clipped cyan (203,254,255) L239 at 6.9's foot, brighter than the held tops (204); the same card read L177 at the grates; taken down about a third, to about L175 at 6.9. Before that, #A6C8DA, a hazy pale daylight, 11-30: the slit's saturated #58A8F0 read in the game as a flat cut-out wedge, louder than anything in the shaft: w2_flue_wall, w2_flue_top)

# ---------------------------------------------------------------- the shell (the AIR's outline)
AIR = [
    (-291.0, 480.0),  # 0 floor, at the door: the high end, so a faller rolls EAST, away from the well
    (-262.0, 478.0),  # 1 floor's low point, mid hall
    (-236.0, 479.2),  # 2 east wall, foot
    (-236.0, 566.0),  # 3 east wall
    (-234.0, 574.0),  # 4 the wall leans to the face
    (-234.0, 579.4),  # 5 under the exit sill           edge 5 = the EXIT DOOR
    (-234.0, 586.0),  # 6 the door's lintel
    (-234.0, 587.0),  # 7 the crack's roof, at the face
    (-239.0, 582.5),  # 8 crack roof
    (-244.0, 578.5),  # 9 crack roof
    (-252.0, 577.0),  # 10 the flue's crown
    (-257.0, 566.0),  # 11 flue, west wall (it leans in over the climb)
    (-262.0, 541.0),  # 12 the hall's roof meets the flue
    (-291.0, 541.0),  # 13 hall roof, west
    (-291.0, 488.0),  # 14 west wall, top of the entry door   edge 14 = the ENTRY DOOR
]
A.cave(AIR, {0: "rock", 1: "rock", 5: None, 14: None}, default="wet", thick=3.0, skins=a6_dress.SHELL_SKINS)
A.opening(-295, 474, -291, 488)  # the well mouth (from A5)
A.opening(-235, 580, -230, 586)  # daylight (to A7's Balcon)

# The entry landing: my 3 m slab under the door (flush with the well at x -294), and the
# grip ledge the censer drops you on, lipping 1.5 m out over the well.
A.solid([(-294.0, 474.0), (-291.0, 474.0), (-291.0, 479.4), (-294.0, 479.4)], "wet", skin="forja_landing")
A.solid([(-295.5, 479.55), (-294.0, 479.0), (-290.9, 479.0), (-290.9, 480.0), (-295.5, 480.0)], "rock", skin="forja_landing")
# (The small slick patches that stood on this area's rest ledges are gone, every one. Parker 11-12: "remove them all they feel like bugs".)


def ring(x, y, r=0.25, look="iron_ring_pin_long"):
    """An iron ring on a wall or in the air: a hold. Its look (a5_dress item 8): the kit's ring on a
    long pin rooted 1.58 m back (its origin where the pin meets the rock, the ring 0.22 under it),
    or `forja_ring_side_pin` (a ring on a pin driven sideways into the wall, its origin the ring)."""
    if look == "iron_ring_pin_long":
        A.deco(look, x, round(y + 0.223, 3), z=-1.583, size=(0.5, 0.55, 1.65), tone="iron", skin=True)
    else:
        A.deco(look, x, y, z=0.0, size=(0.6, 0.55, 0.1), tone="iron", skin=True)
    return A.hold(x, y, r, "iron", n=8, skin=look)


# ---------------------------------------------------------------- 6.1 Primer Vapor
# A grate in the floor under the iron pug mask. Column 3.5 m, then a throw of 4.5 m
# (speed = sqrt(2 x 2.79 x 4.5) = 5.01): 8 m in all, to the chain that hangs from the mask's
# nose ring and the mask's tongue (L1, top 486) beside it.
A.ledge(-283.0, -280.0, 479.5, "iron", t=0.5, skin="steam_grate")  # the grate
# (Note 63, Parker 11-13: "Make all the vents only about 10% stronger than they currently are":
# every vent's speed x 1.1 here and below; the columns and the timing are unchanged.)
A.geyser(-281.5, 479.5, 2.0, 3.5, 5.51, period=5.0, on=2.0, phase=0.0, warn=1.2)
ring(-281.5, 491.6, 0.3)  # the nose ring
A.rope("c61", (-281.5, 491.3), 4.6, kind="chain")  # hangs to y 486.7, in the column's top
A.ledge(-280.3, -276.4, 486.0, "iron", t=0.5, skin="forja_mask_tongue")  # L1, the tongue
A.challenge("6.1", "Primer Vapor", (-281.5, 479.5), 2, "S",
            moves=[["reach", [-281.5, 487.0], [-280.3, 486.0]]])
A.cam((-290, 478, -272, 494), half_h=8.0, bias=(0.0, 2.5))

# ---------------------------------------------------------------- 6.2 Piedra Caliente
# The furnace's glowing face: hot nubs (1.2 s each) from L1's east end up and out over the
# open hall to L2 (top 496). Three cool rock nubs are the rests. Nothing is under it but the floor.
HOT = [(-276.2, 487.5, "hot"), (-275.3, 488.3, "hot"), (-275.6, 489.4, "hot"), (-274.6, 490.0, "rock"),
       (-273.7, 490.8, "hot"), (-274.0, 491.9, "hot"), (-273.0, 492.5, "hot"), (-272.9, 493.6, "rock"),
       (-273.7, 494.4, "hot"), (-272.8, 495.0, "hot"), (-273.0, 496.1, "rock"), (-272.2, 496.9, "hot")]
for x, y, k in HOT:
    if k == "rock":  # (a cool boss: a small pug's head in plain cold stone, item 8)
        A.hold(x, y, 0.3, k, skin="forja_cool_boss")
        # (12-02, Parker: a per-placement tint, so the three read as one stone in their own light: the reviewer
        # measured boss 1 warm grey (163, 146, 146), boss 2 neutral, boss 3 blue-teal (147, 172, 176))
        BOSS_TINT = {490.0: "#EEFFFF"}  # (w9: boss 3 now reads (76, 58, 58) in its own light, darker and warm, so it takes none)
        A.deco("forja_cool_boss", x, y, z=0.0, size=(0.6, 0.6, 0.4), tone="rock", skin=True, tint=BOSS_TINT.get(y))
    else:
        A.hold(x, y, 0.22, k)
A.ledge(-271.5, -266.8, 496.0, "rock", t=0.6, skin="forja_charging_step")  # L2
_route = [[-276.8, 487.6]] + [[x, y] for x, y, _ in HOT] + [[-271.5, 496.0]]
# (Parker 11-12: "these have no indication of what is going on and no leading indicator".
# Part of it was red knobs on a red wall. The furnace face is burnt black along the line
# of the holds now, so the hot ones burn against dark; the game itself makes every hot
# hold pulse, smoke and show its time running out. Since the a6 art pass (11-30) the burnt
# line is the furnace's own stones, a soot step darker along the holds, x -277.2 .. -270.2,
# y 486.2 .. 498.3: forja_furnace landed 8c908311; the flat scorch card that stood here is cut.)
A.challenge("6.2", "Piedra Caliente", (-277.4, 486.0), 3, "A",
            moves=[["reach", _route[i], _route[i + 1]] for i in range(len(_route) - 1)])
A.cam((-279, 485, -269, 498), half_h=9.0, bias=(0.0, -3.0))

# ---------------------------------------------------------------- 6.3 Geiseres Gemelos
# Vent A is a grate in L2. Vent B is a pipe mouth 5 m east with a slick funnel round it and
# NOTHING to stand on: its throat (2.4 m) drops to the floor. A draught (1.0 m/s2 east)
# between the two is the drift. (The game: a vent is on while (clock + phase) mod period < on,
# it only pushes while it is on, and it damps sideways speed inside its column.)
#   Both periods 7.0 s. A blows t = 0.0 .. 1.5 (phase 0).  B blows t = 3.5 .. 6.7 (phase 3.5).
#   A: column 4 m at 5.0 m/s, then a throw of 4.5 m (apex y 504.4, 1.8 m east). Loose on
#   the grate at t0, the body is over B's funnel (x -264, y 503) at t0 + 3.5 with 2.9 m/s
#   of drift. B: column 9 m at 4.0 m/s, throw 2.9 m: apex y 510.9 at x -262, where the
#   chain's last 3 m hang.
#   t0 = 0.0 .. 0.9 works (B is on from 3.5 and stays on until the latest of them is out of
#   its column). Let go later than about 1 s into A's blast and it dies under you: you
#   come down short of the funnel's west plate, to the floor.
A.ledge(-269.0, -267.0, 496.05, "iron", t=0.3, skin="steam_grate")  # A's grate, set in L2
A.geyser(-268.0, 496.0, 2.0, 4.0, 5.5, period=7.0, on=1.5, phase=0.0, warn=1.0)
A.wind((-269.2, 500.0, -264.2, 508.0), (1.0, 0.0), look="steam")
A.beam((-264.2, 500.8), (-265.7, 502.06), 0.5, "grease", skin="forja_hopper_front")  # B's funnel, west plate (40 degrees)
A.beam((-261.8, 500.8), (-258.8, 503.3), 0.5, "grease", skin="forja_hopper_front")  # east plate
A.geyser(-263.0, 499.0, 2.4, 9.0, 4.4, period=7.0, on=3.2, phase=3.5, warn=1.0,
         mouth=(-263.0, 499.3, -2.0))  # (12-02 solo test, Parker: the steam comes out of the quench pipe's bell mouth, not in front of it)
ring(-262.1, 514.75, 0.28)  # the hook the chain hangs from (it hangs off the slag pan above)
A.rope("c63", (-262.1, 514.5), 7.0, kind="chain")  # to y 507.5
A.ledge(-267.6, -263.5, 512.0, "rock", t=0.6, skin="forja_loft_lip")  # L3
A.challenge("6.3", "Géiseres Gemelos", (-270.4, 496.0), 4, "A",
            moves=[["reach", [-262.1, 511.8], [-263.5, 512.0]]])
A.cam((-272, 494, -256, 516), half_h=11.0, bias=(0.0, -2.0))

# ---------------------------------------------------------------- 6.4 El Fuelle
# Three bellows going west from L3, each a step that swells 1.8 m and folds (cycle 4.2 s:
# 1.6 up, 0.8 full, 1.0 down, 0.8 flat; each 1.4 s behind the last). The great bellows on
# the west wall blows EAST through them, back the way you came: 1.4 s on, 2.6 s off.
# THE LEATHER IS SOLID AT EVERY HEIGHT (note 264, Parker 12-05: "this should be not grabbable, not intangible"). The
# model draws its pleats from the board's underside (-0.35) down to the sole (-1.36 .. -1.55), which stays on its bracket
# (peak_things _frame_bellows); the body that rode with the board was 1.2 m tall, so at the top of the stroke the lower
# 1.8 m of drawn leather had nothing behind it. Now three grease bodies, one box between them from the sole's foot to the
# board at every height, each overlapping the next, no ledge left showing:
#   the board's own body, 1.1 m under it (it rides the whole 1.8);
#   a middle body, 1.0 m, on its own mover riding half the stroke (to 0.9, the same clock and ease, so exactly half);
#   a still body, the sole and the leather's shut height (-1.55 .. -0.35), on a mover that never moves.
# The two helpers are hidden (the model is the look). All slick, nothing to hold but the plank top; the bodies only
# grow upward out of the still one, so nothing can be under them to pinch, and their sides are one flat wall.
FUELLES = ((-270.0, 512.8), (-273.4, 514.8), (-276.8, 516.8))


def _stroke(i, to=1.8):
    return {"type": "cycle", "to": [0.0, to], "t_out": 1.6, "hold_out": 0.8, "t_in": 1.0, "hold_in": 0.8, "phase": 1.4 * i}


for i, (bx, by) in enumerate(FUELLES):
    A.mover("fuelle%d" % (i + 1), (bx, by),
            [(box_pts(0, -0.175, 2.2, 0.35), "plank"), (box_pts(0, -0.9, 1.8, 1.1), "grease")],
            _stroke(i), model="bellows_forja")
for i, (bx, by) in enumerate(FUELLES):  # (the helpers after the three, so the movers before them keep their order)
    A.mover("fuelle%d_pleats" % (i + 1), (bx, by), [(box_pts(0, -0.85, 1.8, 1.0), "grease")],
            _stroke(i, 0.9))["hidden"] = True
    A.mover("fuelle%d_sole" % (i + 1), (bx, by), [(box_pts(0, -0.95, 1.8, 1.2), "grease")],
            _stroke(i, 0.0))["hidden"] = True
A.wind((-284.0, 513.0, -268.0, 520.5), (4.0, 0.0), gust={"on": 1.4, "off": 2.6, "phase": 0.0, "warn": 0.8}, look="steam")
A.ledge(-288.0, -279.2, 519.5, "plank", t=0.6, skin="forja_bellows_deck")  # L4, the great bellows' top board
for y in (520.9, 522.0, 524.2):
    A.beam((-286.4, y), (-285.6, y), 0.22, "iron", skin="forja_staple_long")  # rungs up to the slag pan's shore
    A.deco("forja_staple_long", -286.0, y, z=-1.3, size=(0.8, 0.22, 1.4), tone="iron", skin=True, flip=(y == 522.0))  # (its legs back into the pier; the middle one flipped so the three wear differently, e17c56a9)
A.deco("forja_rung_stubs", -286.0, 523.1, z=-1.3, size=(0.79, 0.27, 1.52), tone="iron")  # the snapped rung's stubs: the stick lies in them
# THE DYNAMITE RUNG (note 58, Parker 11-13: "make the second one from the top a stick of dynamite and
# explode if you hold it, it's fuse lights and it fuckin blows up"). Where the third rung was, the
# same size, held like one: touch it and its fuse burns for 1 s (letting go doesn't save the
# stick), then it blows, throwing and knocking out whoever is near, and a fresh stick is there
# 10 s later. The clean way is a lunge past it, 2.2 m, rung to rung. (A plain red stand-in.)
A.beam((-286.4, 523.1), (-285.6, 523.1), 0.22, "iron", hold={"type": "dynamite", "fuse": 1.0, "respawn": 10.0})
A.ledge(-285.0, -280.3, 525.2, "iron", t=0.6, skin="forja_shore")  # the shore
A.challenge("6.4", "El Fuelle", (-266.2, 512.0), 3, "A",
            moves=[["reach", [-267.6, 512.0], [-268.9, 512.8]], ["reach", [-271.1, 514.6], [-272.3, 514.8]],
                   ["reach", [-274.5, 516.6], [-275.7, 516.8]], ["reach", [-277.9, 518.6], [-279.2, 519.5]],
                   ["reach", [-286.0, 524.2], [-285.0, 525.2]]])
A.cam((-290, 510, -262, 524.5), half_h=8.0, bias=(0.0, -2.0))


# ---------------------------------------------------------------- 6.5 Escoria
# A run of slag in a tilted iron pan (8 degrees, low end east). Its surface is a bounce line
# that throws whatever touches it (5 m/s, knocked out) up and a little EAST each time, so a
# body is walked down the run and off its east lip, into the hall's fall line and the floor.
# Three iron rafts ride it back and forth (grip). The two black crusts between them are dead.
PW, PE = (-280.3, 524.6), (-263.6, 522.3)


def slag_y(x):
    return PW[1] + (x - PW[0]) * (PE[1] - PW[1]) / (PE[0] - PW[0])


A.solid([PW, PE, (PE[0], PE[1] - 1.1), (PW[0], PW[1] - 1.1)], "slag", skin="forja_slag_pan")  # the pan and its slag
A.bounce(PW, PE, 5.0, look="lava", min_in=0.0, ko=True, touch=0.05)  # (12-02 solo test, Parker: it throws you when you touch the slag, not before)
for i, (xa, xb, sp, wt, ph) in enumerate(((-278.8, -276.8, 0.7, 0.8, 0.0), (-273.2, -270.8, 1.0, 0.6, 1.3),
                                          (-267.2, -265.0, 0.8, 0.7, 2.9))):
    pa, pb = [xa, slag_y(xa) + 0.5], [xb, slag_y(xb) + 0.5]  # raft 0.5 thick: its top rides 0.75 over the slag
    A.mover("balsa%d" % (i + 1), pa, [(box_pts(0, 0, 2.2, 0.5), "iron")],
            {"type": "path", "pts": [pa, pb], "speed": sp, "mode": "pingpong", "wait": wt, "phase": ph}, model="slag_raft_forja")
for cx in (-275.0, -269.0):
    y = slag_y(cx)
    A.solid([(cx - 0.4, y - 0.1), (cx + 0.4, y - 0.1), (cx + 0.05, y + 0.6)], "slag", skin="forja_dead_crust")  # dead crust: a slick tooth, nothing to stand on
ring(-262.3, 529.25, 0.28)
A.rope("c65", (-262.3, 529.0), 5.6, kind="chain")  # the way off the last raft (and one last chance for a faller)
A.ledge(-259.2, -256.2, 523.0, "rock", t=0.6, skin="forja_pier_landing")  # L5
A.challenge("6.5", "Escoria", (-282.6, 525.2), 4, "A",
            moves=[["reach", [-280.3, 525.2], [-279.9, 525.14]], ["reach", [-275.7, 524.9], [-274.3, 524.6]],
                   ["reach", [-269.7, 524.0], [-268.3, 523.7]], ["reach", [-263.9, 523.25], [-262.3, 523.9]],
                   ["fling", [-262.3, 524.0], [-259.2, 523.0], "F1"]])
A.cam((-286, 521, -255, 533), half_h=9.0, bias=(0.0, -3.0))

# ---------------------------------------------------------------- 6.6 La Fragua
# Three drop hammers over three anvils, a stair going east. Each hammer hangs a chain off
# its east lug: the chain is the only way from one anvil up to the next (4 m), and it is
# only up there while the hammer is. Cycle 7.15 s: 3.2 rising, 2.6 up, 0.35 falling (12 m/s,
# it knocks you out), 1.0 down, 0.8 m over the anvil. Hammer 1 starts up at t = 0, hammer 2
# at 4.75, hammer 3 at 9.5 (phases 0, 2.4, 4.8). To cross an anvil you walk under its hammer.
HX, HY = (-253.5, -249.3, -245.1), (523.6, 527.6, 531.6)
for i in range(3):
    X, Y = HX[i], HY[i]
    A.solid([(X - 1.5, Y), (X + 1.0, Y), (X + 1.0, Y - 0.5), (X - 0.8, Y - 0.5), (X - 0.93, Y - 0.4776), (X - 1.07, Y - 0.4329),
             (X - 1.2, Y - 0.379), (X - 1.32, Y - 0.3207), (X - 1.42, Y - 0.2666), (X - 1.46, Y - 0.2436), (X - 1.5, Y - 0.22)],
            "iron", skin="anvil_great_forja")  # the anvil's face (12-02, 3996df79: the horn's underside sweeps up to its point; was a 2.5 x 0.5 box)
    # Its waist, neck, bed lip and foot, down to the tread (note 265, Parker 12-05: "anvils are intangible on the bottom").
    # Traced from anvil_great_forja's own outline in the play plane (its front body, z -0.8 .. 0.7; the model sits at
    # X - 0.25, Y - 1.6): the waist narrows to 0.82 m at Y - 1.355, flares through its neck to the bed's lip (1.64 m,
    # Y - 1.505 .. 1.6) and stands on a foot block 1.5 m wide down to Y - 1.92. It was a trapezoid stopping at Y - 1.5,
    # with the neck, the lip and the foot drawn and nothing behind them. Kept "slag" (dark polished iron, not held): the
    # face is the anvil's only hold, and a held bed 2 m under the next face would be a way up past the hammer's chain.
    A.solid([(X - 0.8, Y - 0.5), (X + 0.7, Y - 0.5), (X + 0.358, Y - 1.355), (X + 0.459, Y - 1.365), (X + 0.713, Y - 1.465),
             (X + 0.77, Y - 1.505), (X + 0.77, Y - 1.6), (X + 0.7, Y - 1.6), (X + 0.7, Y - 1.92), (X - 0.8, Y - 1.92),
             (X - 0.8, Y - 1.6), (X - 0.87, Y - 1.6), (X - 0.87, Y - 1.505), (X - 0.813, Y - 1.465), (X - 0.559, Y - 1.365),
             (X - 0.458, Y - 1.355)], "slag", skin="anvil_great_forja")
    # (12-02 solo test, Parker: "these hammer things should go all the way down to the anvil": the die comes down onto
    # the anvil's face, 0.8 m lower than before; the top of the stroke is where it was, so it drops 5.0 m)
    A.mover("martillo%d" % (i + 1), (X, Y),
            [(box_pts(0, 0.75, 2.0, 1.5), "grease"), ([(-1.0, 1.5), (1.0, 1.5), (0.0, 2.2)], "grease"),
             (box_pts(1.25, 0.15, 0.5, 0.2), "iron")],
            {"type": "cycle", "to": [0.0, 5.0], "t_out": 3.2, "hold_out": 2.6, "t_in": 0.35, "hold_in": 1.0,
             "phase": 2.4 * i}, ko=True, model="drop_hammer_forja",
            strike={"at": [0.0, 0.05], "scale": 1.8})  # (12-02, Parker: sparks off the die at the end of each drop)
    A.rope("c66_%d" % (i + 1), (X + 1.5, Y + 0.05), 4.5, kind="chain", anchor="martillo%d" % (i + 1))
A.ledge(-242.4, -236.0, 535.6, "rock", t=0.6, skin="forja_pier_head")  # L6
A.challenge("6.6", "La Fragua", (-257.6, 523.0), 4, "A",
            moves=[["reach", [-256.2, 523.0], [-255.0, 523.6]], ["reach", [-252.5, 523.6], [-252.0, 524.4]],
                   ["reach", [-252.0, 527.8], [-250.8, 527.6]], ["reach", [-248.3, 527.6], [-247.8, 528.4]],
                   ["reach", [-247.8, 531.8], [-246.6, 531.6]], ["reach", [-244.1, 531.6], [-243.6, 532.4]],
                   ["reach", [-243.6, 535.8], [-242.4, 535.6]]])
A.cam((-260, 521, -236, 540), half_h=9.0, bias=(0.0, -2.0))

# ---------------------------------------------------------------- the forge hood (the upper flue's floor)
# A slick slab at 35 degrees from the updraft shaft's window down to a spout at (-258.5, 531).
# Whatever falls in the flue above lands on it, slides west and is thrown off the spout
# into the hall: over the slag run or past the last-chance chain, and so to the floor.
A.solid([(-241.5, 542.9), (-258.5, 531.0), (-258.5, 530.4), (-241.5, 542.3)], "wet", skin="forja_hood")

# ---------------------------------------------------------------- 6.7 Tiro de Chimenea
# The updraft shaft, x -241 .. -236 from L6 to L7 (13.4 m), between the hall's east wall and
# a black baffle. The draught is steady, 3.6 m/s2 up (gravity 2.79): let go and you rise at
# 0.81 m/s2. Half way up there is a window in the baffle (y 543 .. 546) and a cross-gust
# that sucks WEST through it: 6 m/s2 for 1.5 s in every 5.0 (it blows t = 0 .. 1.5, the
# whistle 0.9 s before). Loose in that band when it blows and you go out of the window, down
# the hood, to the floor. The iron rings on the east wall are the anchors:
#   staging ring (y 541.6) to the ring in the band (544.3): 2.6 s adrift, the last 0.7 s in the band.
#   that ring to the one above the band (547.3): 2.7 s. The lull is 3.5 s, so each leg must
#   start within 0.8 s of the gust dying. (A flyer from L6 with the timing right goes straight through.)
# Then three rings across the shaft's head, weightless in the draught, to L7's lip.
A.solid([(-241.5, 540.0), (-241.0, 540.0), (-241.0, 543.4), (-241.5, 542.9)], "wet", skin="forja_baffle")  # baffle, under the window
A.solid([(-241.5, 546.0), (-241.0, 546.0), (-241.0, 548.4), (-241.5, 548.4)], "wet", skin="forja_baffle")  # baffle, over it
# (12-02 solo test, Parker: "remove the wind, instead, have a bunch of dynamite on the ground that you blow up to give
# yourself some upward momentum". The updraft is gone. Three sticks lie on L6 under the east rings: touch one and its fuse
# burns 1.5 s; when it blows it throws you UP (no knock-out), up to 8 m/s with you on top of it, less the further off you
# stand (2.4 m and nothing): on top, to the ring over the band; a step off, to the staging ring. A fresh stick in 6 s.)
# THE HEAP (note 266, Parker 12-05: "this is not a pile of dynamite, this is a line. make it a pile"): the three sticks
# in a row are one heap in the middle spot, one hold: a foot or a hand on any of it lights it, one fuse, one blast from
# its middle, the whole heap back in 6 s. Its outline is a low heap 1.2 m wide and 0.6 m tall standing on L6 (535.6).
# It wears `forja_dynamite_pile` (the hold's "model"; "foot": the model's origin, the middle of its foot, on the
# outline's lowest point, the floor: peak_things _build_dynamite). Until the pile lands the game falls back to the one
# stick, drawn at the outline's middle (535.9), 0.19 m over the floor for now.
# Its throw is 11 m/s at its middle, not the sticks' 8 (12-08, measured in the game, a climber standing still): one stick
# under you threw you only to 543.4 (your middle), and the ring over the band was reached only by standing across two
# sticks, which both blew. The heap at 8 threw you to 543.1. At 11 (the outline then 0.19 m lower): standing on top,
# your middle to 546.9 and your hand to 547.6, the ring over the band (547.3); stepped off 0.5 m east of it (1.1 m from
# its middle, not gripping the floor), your middle to 541.4 and your hand to 542.1, the staging ring (541.6). (Feet
# gripping the floor hold you down.)
HEAP = (-238.7, 535.6)  # (the middle of its foot, on L6)
# (12-08: the pile landed, r3 8.5. Its held outline is the maker's, in its own metres from the middle of its foot; `spark`
# is its lit fuse, tip first, so the spark burns down the cord it draws.)
HEAP_OUTLINE = ((-0.58, 0.0), (0.58, 0.0), (0.61, 0.18), (0.26, 0.63), (-0.49, 0.36), (-0.61, 0.12))
HEAP_SPARK = [[0.592, 0.794], [0.592, 0.754], [0.542, 0.724], [0.475, 0.693], [0.428, 0.640], [0.402, 0.592], [0.352, 0.564]]
A.solid([(HEAP[0] + dx, round(HEAP[1] + dy, 3)) for dx, dy in HEAP_OUTLINE],
        "iron", hold={"type": "dynamite", "fuse": 1.5, "respawn": 6.0, "power": 11.0, "reach": 2.4, "lift": True, "ko": False,
                      "model": "forja_dynamite_pile", "foot": True, "spark": HEAP_SPARK})
GUST67 = a6_dress.GUST67  # (the cross-gust's clock: the wind, the flap and the vent's slats all keep it)
A.wind((-241.5, 542.9, -236.0, 546.1), (-6.0, 0.0), gust=dict(GUST67))
# THE FLAP IN THE PLAY PLANE (note 268, Parker 12-05: "move this flap to the playspace and make it so it opens when the
# wind blows it"): forja_flap (origin its pin) hung from the window's top edge in the baffle, on the gust's own clock
# (peak_things "flap"): it rattles in the 0.9 s warning, swings 75 degrees WEST out of the window through the gust,
# juddering, and bangs shut after. A slick iron plate (Parker: "and no grabbing the flap"). 2.0 m long (the model at
# 0.82, its drawn 2.44 m plate), not the window's whole height: shut, its foot stands 0.7 m over the sill's east corner
# (543.4) and 1.2 m over its west one, so whatever the closing plate sweeps east goes on through the window into the
# open shaft; a 3 m plate would have closed on the sill and the hood's top under it, the crush rule's two sides.
# (NOTE 300, Parker 12-11: "make this thing bigger to cover the hole, and make the hinge in the right spot". The plate is
# the whole window now: its pin hangs in two lugs bolted under the lintel (forja_baffle draws them; the old pin was 0.1 m
# up inside it), 2.8 m down to 3 cm over the sill, its foot cut on the sill's own 45 degrees, at its true size. The crush
# rule, kept another way: it never passes shut (it meets a stop on the frame), the hood and the sill fall away west faster
# than its foot comes down, and the engine closes the last 15 degrees slowly, so what it meets on the sill is pushed out
# east over the crest into the shaft.)
FLAP_PIN = (-241.25, 545.92)
A.mover("flap67", FLAP_PIN, [([(-0.08, -2.82), (0.08, -2.66), (0.08, -0.06), (-0.08, -0.06)], "wet")],
        {"type": "flap", "gust": dict(GUST67), "open": -75.0}, model="forja_flap")  # (open < 0: its foot swings west)
# (Note 61, Parker 11-13: "this place needs less rings. 50%". Seven become four: on the wall the
# ring under the band and the ring over it; across the head the first and the last. With the
# ring in the band gone, the drift from 541.6 through the band (542.9 .. 546.1) takes 1.8 to
# 3.3 s from a standstill: let go up to 1.8 s before the gust ends and you are through
# within the 3.5 s lull. On the ring over the band at 3.75 s.)
E_RINGS = [(-236.3, 541.6), (-236.3, 547.3)]
T_RINGS = [(-237.6, 548.2), (-239.3, 548.9)]  # (12-02: the last one 0.8 m nearer, no draught to float you across: 1.8 m reaches)
for x, y in E_RINGS:
    ring(x, y, look="forja_ring_side_pin")  # (no wall behind them for a long pin: a ring on a pin driven sideways into the east wall)
for x, y in T_RINGS:
    ring(x, y)
A.ledge(-245.8, -241.0, 549.0, "rock", t=0.6, skin="forja_basalt_shelf")  # L7
_r = [E_RINGS[0], E_RINGS[1]] + T_RINGS + [(-241.0, 549.0)]
A.challenge("6.7", "Tiro de Chimenea", (-241.9, 535.6), 3, "A",
            moves=[["blast", [HEAP[0], round(HEAP[1] + 0.6, 2)], list(_r[1])],
                   ["reach", list(_r[1]), list(_r[2])], ["reach", list(_r[2]), list(_r[3])],
                   ["reach", list(_r[3]), list(_r[4])]])  # (a blast: thrown up off the dynamite heap, 12-02; one heap, note 266)
A.cam((-246, 534, -234, 552), half_h=8.5, bias=(-1.5, 0.0))

# ---------------------------------------------------------------- 6.8 El Ultimo Aliento
# Three vents, each 8.2 m over the last and 1.8 m west: a 4.5 m column at 4.54 m/s (1.05 s)
# and a throw of 3.7 m, to an iron ring at the top of the throw and the next vent's grate
# (1.2 m of iron) beside it. 24.6 m in three breaths. All periods 6.0 s.
#   Vent 1 blows t = 0.0 .. 2.0   (phase 0):   0.95 s to be loose in the column.
#   Vent 2 blows t = 4.0 .. 5.6   (phase 2.0): 0.55 s.
#   Vent 3 blows t = 8.0 .. 9.35  (phase 4.0): 0.30 s.
#   One clean run: off vent 1 at t = 0, on ring 1 at 2.7, across to grate 2 by 4.0, ring 2 at
#   6.7, grate 3 by 8.0, the last ring and L8 at 10.7. Miss a blast and the next is 6 s away,
#   standing on 1.2 m of iron over the hood.
A.ledge(-245.6, -244.0, 549.05, "iron", t=0.3, skin="steam_grate")  # vent 1's grate, set in L7
A.geyser(-244.8, 549.0, 1.6, 4.5, 4.99, period=6.0, on=2.0, phase=0.0, warn=1.0)
ring(-245.25, 557.9)
A.ledge(-247.2, -246.0, 557.2, "iron", t=0.144, skin="steam_grate")  # grate 2 (12-02, Parker: its collision trimmed to the drawn grate, the kit's 0.30 at 0.48; it was 0.256 m deeper)
A.geyser(-246.6, 557.2, 1.4, 4.5, 4.99, period=6.0, on=1.6, phase=2.0, warn=0.9)
ring(-247.05, 566.1)
A.ledge(-249.0, -247.8, 565.4, "iron", t=0.144, skin="steam_grate")  # grate 3 (12-02, Parker: its collision trimmed to the drawn grate, the kit's 0.30 at 0.48; it was 0.256 m deeper)
A.geyser(-248.4, 565.4, 1.4, 4.5, 4.99, period=6.0, on=1.35, phase=4.0, warn=0.8)
ring(-247.95, 573.5)
A.ledge(-247.4, -243.4, 572.5, "rock", t=0.6, skin="forja_doorstep")  # L8, the crack's doorstep
A.challenge("6.8", "El Último Aliento", (-242.2, 549.0), 5, "A",
            moves=[["reach", [-245.25, 557.9], [-246.0, 557.2]], ["reach", [-247.05, 566.1], [-247.8, 565.4]],
                   ["reach", [-247.95, 573.5], [-247.4, 572.5]]])
A.cam((-252, 547, -241.6, 575), half_h=12.0, bias=(0.0, -4.0))

# ---------------------------------------------------------------- 6.9 La Luz
# The crack to daylight: two cool rock steps, the chockstone over a slick pipe, the sill.
# The chockstone is rotten: 1.2 s and it goes (back in 8 s). Three nubs over the pipe are
# the way when it is gone. The pipe drops into the top of the updraft shaft: the draught
# sets you down on L6, two challenges back.
# (Note 301, Parker 12-11: "get rid of this step and make the breakable steps have a slopped rock under them, instead of a
# slippery staircase you can get soft locked on": the pillar's two flat slick treads under steps 1 and 2 are one slick slope
# now, 49 degrees, from L8's east edge down east into the crack. Nobody can be left standing on it. The steps hang where
# they were, each on a corbel of the crack's wall behind the play space, forja_pillar's.)
# (The solid follows the drawn rock: its foot to 553.3 and its sides out 0.15 and 0.2 m, so nobody is hidden behind a drawn edge: cover_check.)
A.solid([(-243.55, 553.3), (-239.8, 553.3), (-239.8, 568.37), (-243.4, 572.5), (-243.55, 571.9)], "wet", skin="forja_pillar")
# (12-02 solo test, Parker: "replace the safe steps here with all broken steps": both steps are rotten now, as the
# chockstone is: 1.2 s and they go, back in 8 s)
A.ledge(-243.4, -241.7, 574.0, "rotten", t=0.5, skin="forja_crack_steps")  # step 1
A.ledge(-241.7, -240.0, 575.5, "rotten", t=0.5, skin="forja_crack_steps")  # step 2
# (Note 301: step 3, out of the east wall at 578.4, is gone. The way up is the chockstone's top to the sill.)
A.solid([(-237.2, 571.0), (-236.0, 566.0), (-234.0, 574.0), (-234.0, 579.4), (-237.2, 579.4)], "wet", skin="forja_crack_east")  # under the sill
A.solid([(-237.2, 579.4), (-231.0, 579.4), (-231.0, 580.0), (-237.2, 580.0)], "rock", skin="forja_chalk_sill")  # the sill, out through the door
# THE CHOCKSTONE IS A CRACKED BLOCK OF CHALK (note 64, page 6.9): the same size and wedge, the same
# 1.2 s and 8 s; it wears forja_chockstone (worn as its own piece: it breaks with it), and comes back
# out of the roof's split (the dress places the split over it).
# (Note 301: with step 3 gone its top climbs east, 577.1 to 577.9: from its high end a hand is 1.7 m under the sill's end,
# where the old flat top at 577.0 was 2.45 m under it. Still one 1.2 s hold: that is the challenge.)
A.solid([(-240.05, 575.5), (-237.15, 576.2), (-237.15, 577.9), (-240.05, 577.1)], "rotten", skin="forja_chockstone")
A.deco("forja_chockstone", -238.6, 576.25, z=0.0, size=(2.9, 2.4, 2.4), tone="bone", skin=True)
# (12-02, Parker: "Root them and break the line": each knob on its own boss of the crack wall's chalk, turned its
# own way, the grab where it was. forja_flint_knob_held's origin is the knob's middle.)
# (12-02 solo test, Parker: "remove the little rocks": the three knobs over the pipe are gone; the way up is the
# rotten steps and the chockstone, quickly)
# for x, y, rot, flip, sc in ((-239.5, 577.15, -20.0, False, 1.0), (-238.4, 578.1, -90.0, True, 0.92), (-237.45, 578.9, 90.0, True, 1.10)):
#     A.hold(x, y, 0.2, "rock", skin="forja_flint_knob_held")
#     A.deco("forja_flint_knob_held", x, y, z=0.0, rot=rot, flip=flip, scale=sc, tone="bone", skin=True)
A.challenge("6.9", "La Luz", (-245.2, 572.5), 2, "B",
            moves=[["reach", [-243.4, 572.5], [-243.4, 574.0]], ["reach", [-241.7, 574.0], [-241.7, 575.5]],
                   ["reach", [-240.0, 575.5], [-240.0, 577.1]], ["reach", [-239.9, 577.14], [-238.2, 577.6]],
                   ["reach", [-237.6, 577.78], [-237.2, 579.45]]])
A.cam((-249, 571, -230, 588), half_h=6.5, bias=(2.0, 1.0))
A.cam((-296, 476, -236, 484), half_h=6.0, bias=(0.0, 2.0))

# ---------------------------------------------------------------- the picture
# Back to front: the mountain's dark (z -6), the far forge (z -4.5), the glow of fires (z -3),
# the sky and its shaft of light (z -5 .. -2.5), and soot curtains in front (z 3).
# (a6_dress item 4: the dark behind everything stops round the door, so the real valley, the
# Peak's far layers, shows through it; the far walls, the furnace face, the slag's glow and drip,
# the hammer guides, the light shaft, the soot and the floor's lip are the dress's now.)
A.card([(-295.8, 470), (-230, 470), (-230, 578.0), (-236, 578.0), (-236, 592), (-295.8, 592)],
       z=-6.0, tone="back2", edge=False)  # (12-16, a5's ask: its west edge from -297 to -295.8; it poked through templo_well_back as a dark red strip at 5.11. to the face's line, x -230: past it, it stood in front of the shoulder seen from El Balcon. a7_dress 7c. 12-03, a7 art pass: above El Balcon (578) it stops 2 m inside the door's line, x -236: 6 m back, its edge at -234 still showed past the door's jamb in perspective at 7.1, w3)
# La Luz: a slit of sky that widens up the last 20 m, and the light it throws down the flue.
A.card([(-246.6, 566.0), (-246.3, 566.0), (-242.6, 573.0), (-243.6, 573.0)], z=-5.0, tone=SKY, edge=False)
# (The slit's two upper cards, 573 .. 586, are gone, 11-30: forja_crack_back_wall, remade, stands in front of the whole of
# them, and the last one showed past its east edge at -234 as a cyan strip at the way out.)
# The far wall's slit (forja_flue_far_wall, the a6 art pass, b8eab780): a ragged fissure from 562.5, 0.3 m at its
# foot, 2.7 at 568; what shows through it is sky (its layout.json's sky_card; 2 cm behind the cards above, which
# overlap it in the same plane and colour).
A.card([(-245.36, 562.73), (-245.17, 561.80), (-243.66, 561.80), (-243.00, 563.80), (-242.92, 564.92), (-242.72, 565.30),
        (-242.66, 566.40), (-242.23, 568.25), (-242.01, 568.67), (-241.92, 569.58), (-241.52, 570.50), (-247.08, 570.50),
        (-246.13, 566.45), (-246.16, 565.89), (-245.88, 565.02), (-245.91, 564.46), (-245.63, 563.84), (-245.59, 563.21)],
       z=-5.02, tone=SKY, edge=False)
# THE FROZEN CLIMBER'S SEAT (note 59, page 6.0): an upturned iron bucket under him, held and stood on.
A.solid([(-238.9, 479.08), (-238.3, 479.08), (-238.3, 479.53), (-238.9, 479.53)], "iron", skin="mine_bucket_upturned")

# (a6_dress places the great mask, the grates, the standpipe, the bellows, the anvils, the pan's
# chains, the hood's ribs, the tongs rack, the bunting and both torches, out of the play space.)
# (12-02 solo test, Parker: "get rid of the stone man in the forge here": the sitting statue by the hut is gone)
# A.statue(-238.6, 479.55, "sit", flip=True, tone="carved:#6E7480")  # (12-02, Parker: both carved in bone stone, never a second climber; w9: a cool grey that the crack's warm daylight and the forge's red turn to neutral stone, ~L120 / ~L75, not skin) one who tried: he sits by the cold anvil, facing the well
# (12-02 solo test, Parker: "remove this guy": the reaching statue on the last doorstep is gone too)
# A.statue(-246.6, 573.45, "reach", tone="carved:#6A7078")  # and one who nearly had it: on the last doorstep, a hand toward the light

for x, y, col, e, r in ((-289.0, 484.0, "#FFB060", 1.6, 10.0), (-281.5, 489.0, "#FF7A30", 1.7, 10.0), (-274.0, 492.0, "#FF4A1C", 2.0, 9.0),
                        (-268.0, 499.5, "#FF9A50", 1.5, 9.0), (-262.5, 507.0, "#FF9A50", 1.4, 9.0), (-266.0, 515.5, "#FFB060", 1.5, 9.0),
                        (-277.0, 520.5, "#FFB060", 1.4, 10.0), (-272.0, 527.5, "#FF5A1C", 2.2, 13.0), (-257.6, 526.5, "#FFB060", 1.5, 9.0),
                        (-249.3, 533.0, "#FF8A40", 1.6, 11.0), (-239.0, 539.0, "#FFA050", 1.5, 9.0), (-238.5, 546.0, "#FFA050", 1.3, 8.0),
                        (-244.0, 552.5, "#FFC080", 1.4, 9.0), (-247.0, 561.0, "#FFD8A8", 1.4, 9.0), (-248.5, 569.0, "#F4E6D0", 1.6, 10.0),
                        (-241.0, 579.0, "#DCEBFF", 1.9, 12.0), (-237.0, 582.6, "#FFFFFF", 1.9, 4.6), (-262.0, 480.5, "#FF7A30", 1.3, 12.0),
                        ):
    A.light(x, y, color=col, rng=r, energy=e, flicker=y < 560)
# (12-16: the door's light stops at the door, range 12 -> 4.6 and 2 m west: it threw a hard round pool onto El Balcon's wall at 7.1)
# (12-01, w5: the crack's two daylights down 15%, 2.2 -> 1.9 and 2.6 -> 2.2: the re-toned chalk sill and chockstone still clipped
# white at zone 8 and the way out under them; the opening stays the brightest thing. The great furnace's mouth light 1.3 -> 2.6:
# its tilted coal tops still read a sixth of the banked mouths' 82.)
# ((-246.0, 481.5) became the furnace mouth's light, MOUTHS[1], below)
# (Note 62: the high red blocks are vents 2 and 3's grates, and can be held: a lantern right
# over each, so the next step is the brightest thing above you. Their steam pipes are the
# dress's.)
for x, y in ((-246.6, 558.4), (-248.4, 566.6)):
    A.light(x, y, color="#FFE0B0", rng=5.0, energy=1.8)
A.effect("embers", (-291, 478, -236, 532), density=0.5)
A.effect("embers", (-281, 522, -262, 530), density=1.5)
A.effect("steam", (-283, 479.5, -280, 488))
A.effect("steam", (-264.5, 499, -261.5, 512))
# (the updraft's haze went with the updraft, 12-02 solo test)
A.effect("drips", (-291, 478, -288, 541), density=0.3)
A.effect("dust", (-252, 560, -234, 587), tone="#FFF2D0")  # motes in the shaft of daylight

# ================================================================ the dress (the modelling run's)
a6_dress.dress(A)
import look_walls  # the bare walls a player sees looking round (the full sweep, 12-24)
look_walls.dress(A, "a6")
A.light(a6_dress.HUT_LAMP[0], a6_dress.HUT_LAMP[1], color="#FFC27A", rng=4.0, energy=0.9, flicker=True)  # the hut's lamp: the last torch on the climb
A.light(a6_dress.HEARTH[0], a6_dress.HEARTH[1], color="#FF9A40", rng=3.0, energy=0.7, z=-1.2, flicker=True)  # the hut's coals (z -1.2 over the coal, 12-01: at 1.6 it was 3.45 m off the remade hearth's coal, e6085a38)
for k, (x, y) in enumerate(a6_dress.MOUTHS):  # the two banked furnace mouths and the great furnace's mouth, red from below
    # (the two banked mouths' lights at their mouths: forja_hall_wall_low's mouths are real recesses now, face -3.6 to
    # back -4.52, the coal dull embers, and at z 1.6 the red never reached them: the a6 art pass, 11-30)
    # (the great furnace's mouth, k 2: at z -2.3 its light reddened the floor and the jambs and never the coal (w3b, luma 6.0):
    # the coal lies in the recess between the surround (-2.5) and the back (-3.16), so its light is in there too, 1.4 m up
    # over the coal, as the banked mouths' are: 12-01)
    if k == 2:
        x, y = x, y + 1.4
    A.light(x, y, color="#FF3A14", rng=6.0, energy=(1.3 if k < 2 else 2.6), z=(-3.1 if k < 2 else -2.85), flicker=True)  # (the great furnace's too since forja_furnace's re-land, 8c908311: at z 1.6 its light lit the jambs and the floor and left the coal black in w3_furnace_mouth, luma 5.8 against the banked mouths' 79; -2.3 is just in front of its surround at -2.5, the recess back at -3.16. The banked mouths: just in front of the dressed surround, -3.4, 11-30: at -2.5 the recesses' backs stayed near-black in w2_mouths; inside the recess, behind the faces, the cel light would leave the jambs and the pier unlit, its reviewer's fit)
A.light(a6_dress.DAYLIGHT_COLUMN[0], a6_dress.DAYLIGHT_COLUMN[1], color="#E6E8F0", rng=6.0, energy=0.7)  # the first daylight down into the shaft

# THE INSIDE'S OWN DARK (the Director, 11-14): the mountain's body card is cut away over this biome
# (st.py BODY_WINDOWS); behind the far wall a backstop in this biome's darkest tone, so no gap shows
# the body's grey-tan, or the sky.
A.card([(-303, 464), (-236, 464), (-236, 577), (-303, 577)], z=-11.6, tone="back3", edge=False)

if __name__ == "__main__":
    A.save()

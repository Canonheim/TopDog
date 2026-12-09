"""
A5 EL TEMPLO DEL PRIMER PERRO: the buried temple of the First Top Dog.
  python tools/peak/areas/a5.py

The plan (x negative = west, into the mountain):
  LOWER HALL  y 348..404   EL SALON DE LAS LOSAS (5.1, 5.2): platforms over a black void (11-27)
  THE WORKS   y 396..430   the piston shaft (5.3) and the gear room (5.4), far west
  GREAT HALL  y 430..450   the champions (5.5) and the censers (5.6), heading back east
                           over the open lower hall (its slanted floor gone, 11-27)
  THE GEAR    y 450..455   the chain up from the censers, then the rolling gear west (5.7)
  UPPER WORKS y 455..473   the serpent (5.8), the phantom
                           blocks (5.9), heading east again
  THE ALTAR   y 469..480   the turning cross (5.10), then the well room (5.11)
In a side view nothing can stand on a slope without damming it, so the stairs and the mask
are carried by the back wall; the champions stand behind the climb, only their belts and hands in it (11-28).

Clock notes (what this file assumes of the engine; AUTHORING.md's table):
  cycle `phase` p: the mover begins going out p seconds after the clock's zero.
  swing: angle = amp x sin(2 pi (t / period + phase)), + is toward +x (east).
"""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts, ngon, ccw
import a5_dress  # the temple's scenery (the modelling run's): decos only

A = Area("a5", "temple")
GOLD = "#FFC060"


def torch(x, y, rng=10.0, energy=1.6):
    # (its torch is a5_dress's now, out of the play space; the light it gives stays where it is: page 5.1)
    A.light(x, y + 0.6, color=GOLD, rng=rng, energy=energy, flicker=True)


# ================================================================ the shell
# The AIR's outline. Edge i runs pts[i] -> pts[i+1].
# (Note 60, page 5.0: the frog's room, 2.8 m deep and 2.8 m tall, cut into the west wall at the
# exit ledge, its floor level with the ledge (y 455): the outline is a5_dress's SHELL_ROOM, the
# same with the room's eight points. Only its floor can be stood on.)
SHELL = a5_dress.SHELL_ROOM
_n_shell = len(A.solids)
A.cave(SHELL, {0: "stone",   # the dock: the void spits every fall inside the temple out here
               12: "stone",  # the frog's room's floor
               25: None,     # the exit door, onto the well's mouth
               27: None},    # the entry door, onto the well
       default="wet", thick=3.0, skins=a5_dress.SHELL_SKINS_ROOM)


def _keep_out_of_the_air(n0):
    """No shell solid stands in the shell's own air. (The frog's room's domed notch has only 0.5 m of rock
    between it and the hall: its east side's slab and the lip's corner, 3 m thick, stood 2.5 to 3 m out of
    the west wall into the hall at y 457 .. 460, and the west wall's skin followed them. The Director, 11-14.)"""
    from shapely.geometry import Polygon, box
    # (the hall's air only, not the frog's room's; and only a real intrusion, not a slab's 0.02 m end)
    air = Polygon(SHELL).buffer(0).difference(box(-369.5, 454.5, -366.0, 458.5))
    keep = A.solids[:n0]
    for s in A.solids[n0:]:
        p = Polygon(s["pts"]).buffer(0)
        if not p.intersects(air) or p.intersection(air).area < 0.5:
            keep.append(s)
            continue
        rest = p.difference(air)
        for g in getattr(rest, "geoms", [rest]):
            if g.geom_type == "Polygon" and g.area > 1e-3:
                g = g.simplify(0.005)  # (no point in a straight run: a sliver makes a bad shape)
                q = dict(s)
                q["pts"] = [[round(x, 3), round(y, 3)] for x, y in list(g.exterior.coords)[:-1]]
                keep.append(q)
    A.solids[:] = keep


_keep_out_of_the_air(_n_shell)
# The cave's corner filler at the frog room's door, (-366, 455) (-366, 458) (-369, 455), stood inside the room
# itself (the room's box is spared by _keep_out_of_the_air), half filling it and the frog with it: out (11-28,
# found by the west wall's maker).
_FILLER = sorted([(-366.0, 455.0), (-366.0, 458.0), (-369.0, 455.0)])
A.solids[:] = [_s for _s in A.solids if sorted((round(p[0], 2), round(p[1], 2)) for p in _s["pts"]) != _FILLER]
A.opening(-309, 362, -305, 382)   # ENTRY, from the Pozo (a4's mushroom throws you at it)
A.opening(-309, 474, -305, 488)   # EXIT, the well's mouth

# ---- the entry door: sill, beam, the banner chain a4's throw is caught on
A.solid([(-309.1, 362), (-304, 362), (-304, 366), (-309.1, 366)], "stone", skin="templo_door_sill")      # the grip sill, top y 366
A.solid([(-310, 379.7), (-301.0, 379.7), (-301.0, 380.3), (-310, 380.3)], "stone", skin="templo_banner_beam")  # the banner beam, out into the well (page 4.10; its end 0.1 m back since note 290, 12-09: re-cut clear of the falls' fall line)
A.solid([(-310, 380.3), (-309, 380.3), (-309, 384.2), (-310, 384.2)], "stone", skin="templo_banner_beam")  # its corbel, up into the hood
# (Each hangs from the ring in its pug boss's teeth under the beam, the ring on the play plane: notes 212, 215.)
# (The west chain, banner_chain_1 at x -303.0 by the wall, is gone: note 240, Parker 12-05, "remove this chain". Its red
# banner still hangs from the beam behind the climb, and its pug boss keeps its empty ring. a4's 4.10 throw comes down
# through the east chain at y 375.9 before it reaches x -303, so the one chain still catches it, or the sill does.)
A.rope("banner_chain_2", (-301.5, 379.0), 11.3, kind="chain")
A.deco("temple_banner", -303.0, 374.0, z=-1.3, size=(1.1, 11.0, 0.05), tone="accent")  # (just behind the play space: page 4.10)
A.deco("temple_banner", -301.5, 374.0, z=-1.5, size=(1.1, 11.0, 0.05), tone="gold")
# The hood over the door: keeps what comes down the drain from bouncing out into the well.
A.solid([(-313, 384), (-309, 384), (-309, 414), (-313, 408)], "wet", skin="templo_hood")
# ---- the exit door: lintel (to the structure's wall at y 488) and the sill block
A.solid([(-309.1, 484), (-306, 484), (-306, 488.2), (-309.1, 488.2)], "wet", skin="templo_exit_door")
A.solid([(-309.1, 474), (-306, 474), (-306, 479.3), (-309.1, 479.3)], "wet", skin="templo_exit_door")

# ================================================================ the great masses
# (The great hall's slanted floor, the slick ramp that was the lower hall's roof and poured every miss
# in 5.5 and 5.6 down the drain to the entry floor, is gone: Parker 11-27, "remove this slanted part as
# the above section can just fall down to the below area". A miss up there now falls through the
# platform hall: onto a platform, or into the void and out on the dock.)
A.solid([(-366.5, 400), (-357.2, 400), (-357.2, 429.0), (-360.2, 429.0), (-360.2, 411.2), (-366.5, 411.2)], "wet", skin="templo_pier")  # the pier + the gear room's east wall
A.ledge(-368.2, -360.2, 412.0, "stone", t=0.9, skin="templo_pier_cornice")    # R3: the pier's top and its cornice (the shaft's last step)
A.ledge(-365.0, -353.0, 430.0, "stone", t=1.0, skin="templo_balcony")    # the hall's west balcony
# (The hall's roof, the gallery's floor with its two light slots, is gone: Parker 11-28, "this area is weak, lets
# replace it with a gear". The rolling gear carries you west over the open hall now: 5.7 below.)
# The upper works' spine: the serpent's head ledge, the phantom ramp, the altar's threshold.
# THE HEAD LOWERED (note 254, Parker 12-05: "lower this head and platform to about this line"; the ramp re-made 12-08): the
# head's ledge 1.5 m lower, at 460.2 (level with a vertebra's top in its trough), and a 1 m held step at 461.7 between it
# and the first phantom block, cut into the ramp's west end and drawn by the ramp's own model.
A.solid([(-344, 457.5), (-323.5, 457.5), (-323.5, 467.7), (-331.5, 467.7), (-340, 461.7), (-340, 461.1), (-341, 461.1),
         (-341, 459.6), (-344, 459.6)], "wet", skin="templo_stair_ramp")
A.ledge(-341.0, -340.0, 461.7, "stone", t=0.6, skin="templo_stair_ramp")   # the step (its look is the ramp's)
A.ledge(-344.0, -341.0, 460.2, "stone", t=0.6, skin="templo_head_ledge")    # HL: the serpent's head
A.ledge(-331.5, -323.5, 468.9, "stone", t=1.2, skin="templo_threshold")    # TL: the altar's threshold
# The altar's east wall, the exit ledge and the well sill (top y 480).
A.solid([(-312.5, 457), (-309, 457), (-309, 479.3), (-312.5, 479.3)], "wet", skin="templo_peg_wall")
A.ledge(-312.5, -305.6, 480.0, "stone", t=0.8, skin="templo_sill")

# ================================================================ EL SALON DE LAS LOSAS (5.1, 5.2)
# THE LOWER HALL REMADE (Parker 11-27; design v5, docs/peak/quality/templo/PLATFORMS_v5.png): "an open
# air maze of moving platforms that [have] large movement areas and go fast", then "not a maze, just a
# bunch of moving platforms", every one on the one way up ("there is no reason to engage in some parts
# ... you can just follow the yellow path"), the two long runs pairs "that collide in the middle then
# separate back and forth", the wheel clockwise, and "usual camera, hard stops nice and fast, fall into
# void". The way up:
#   the dock -> LAS BARREDORAS, two slabs driving at each other low over the void, meeting mid-hall
#   (step across while they touch) -> LA RUEDA, a 9 m wheel of three slabs turning clockwise (catch one
#   low as it comes down past you, ride it up the west side and over) -> LA ISLA, the rest (5.1 ends)
#   -> LOS TOPES, the same pair at 386 -> LOS GEMELOS, two lifts side by side (swap from the first's
#   top to the second's foot) -> LA VIA CORTA, west under the pier -> EL EMBOLO, up into the piston
#   shaft (5.2 ends and 5.3 starts on it at its top: note 204).
# Every back-and-forth stops hard (ease off). Under it all, THE VOID: a body that falls into it is drawn
# down and taken (a pipe) to the First Top Dog's mouth on the dock, and spat out. The set was checked
# for clearance (each slab and a standing rider's space against every machine and wall) over 300 s at
# these speeds and phases: none. Change a speed or a phase and check it again.


# (the slabs: templo_losa, _b, _c, landed 11-27, dealt so a pair never matches)
def losa(mid, pts, speed, wait, w=4.0, phase=0.0, clack=None, model="templo_losa", clack_pitch=None, grind=False,
         clack_home=None, clack_home_pitch=None):
    """A slab on a back-and-forth road (pts: its middle's road), stopping hard at each end. `clack`:
    where, from its middle, it strikes its partner at its far end (a knock and a puff of dust). clack_pitch: the
    slam's own pitched stone clap (note 201: each pair its own note); grind: a soft grind as it sets off from an end.
    clack_home: the same slam where it strikes stone at its HOME end (note 242), clack_home_pitch its own clap."""
    mo = {"type": "path", "pts": [list(p) for p in pts], "speed": speed, "mode": "pingpong", "wait": wait,
          "ease": False, "phase": phase}
    if clack:
        mo["clack"] = list(clack)
    if clack_pitch:
        mo["clack_pitch"] = clack_pitch
    if grind:
        mo["grind"] = True
    if clack_home:
        mo["clack_home"] = list(clack_home)
    if clack_home_pitch:
        mo["clack_home_pitch"] = clack_home_pitch
    return A.mover(mid, pts[0], [(box_pts(0, 0, w, 0.8), "stone")], mo, model=model)


# (Note 201, Parker 11-28: "these two platforms that slam into eachother, add a pitched sound to it": the Barredoras
# low, the Topes higher, so you can tell them apart by ear; each partner grinds as it sets off.)
# (Note 242, Parker 12-05: "when the platform hits here, make it slam with the noise and dust": each slab that comes home
# against stone slams there too. The east Barredora's home is against the dock's face (x -342), the west Tope's against La
# Isla's east end (x -405.5). The west Barredora's home and the Embolo's foot meet nothing; the east Tope's and the Via
# Corta's homes meet a Gemelo only when it happens to be there, so none.)
losa("barredora_e", [(-344.0, 365.6), (-379.0, 367.6)], 10.0, 1.5, clack=(-2.0, 0.0), clack_pitch=0.8,
     clack_home=(2.0, 0.0), clack_home_pitch=0.72)
losa("barredora_w", [(-418.0, 369.6), (-383.0, 367.6)], 10.0, 1.5, model="templo_losa_b", grind=True)
# La Rueda: three slabs on a 9 m circle (their tops round (-421, 381.7)), clockwise, 6 m/s.
RUEDA_C, RUEDA_R, RUEDA_V = (-421.0, 381.3), 9.0, 6.0
_rp = [[round(RUEDA_C[0] + RUEDA_R * math.cos(math.radians(-90.0 - 15.0 * k)), 3),
        round(RUEDA_C[1] + RUEDA_R * math.sin(math.radians(-90.0 - 15.0 * k)), 3)] for k in range(24)]
_rT = sum(math.dist(a, b) for a, b in zip(_rp, _rp[1:] + _rp[:1])) / RUEDA_V
for _k in range(3):
    A.mover("rueda%d" % (_k + 1), _rp[0], [(box_pts(0, 0, 3.0, 0.8), "stone")],
            {"type": "path", "pts": _rp, "speed": RUEDA_V, "mode": "loop", "phase": round(_k * _rT / 3.0, 3)},
            model=("templo_losa_rueda", "templo_losa_rueda_b", "templo_losa_rueda_c")[_k])   # (landed 11-27: the three never match)
A.ledge(a5_dress.ISLA[0], a5_dress.ISLA[1], a5_dress.ISLA[2], "stone", t=0.8, skin="templo_isla")   # LA ISLA
losa("tope_w", [(-403.5, 385.6), (-382.0, 385.6)], 9.0, 1.5, model="templo_losa_c", grind=True,
     clack_home=(-2.0, 0.0), clack_home_pitch=1.12)
losa("tope_e", [(-356.5, 385.6), (-378.0, 385.6)], 9.0, 1.5, clack=(-2.0, 0.0), clack_pitch=1.25)
losa("gemelo_1", [(-352.5, 385.6), (-352.5, 390.6)], 5.0, 1.5, model="templo_losa_b")
losa("gemelo_2", [(-348.0, 389.1), (-348.0, 395.6)], 6.5, 1.5, phase=2.5, model="templo_losa_c")   # (waits low while the first waits high)
losa("via_corta", [(-352.0, 395.6), (-366.0, 395.6)], 8.0, 1.5)
losa("embolo", [(-370.0, 395.6), (-370.0, 399.2)], 4.0, 2.0, model="templo_losa_b")
# (The threshold, the fixed lip east of the Embolo in the shaft's mouth, is gone: Parker 11-28, note 204, "get rid
# of this little square of ground". 5.2 ends on the Embolo at its top and 5.3 starts from it there. A warp to 5.3
# puts you over the Embolo's top: whatever its height, it is under you, 4 m wide, so you land on it.)
A.challenge("5.1", "La Rueda", (-336.0, 366.0), 3, "A", moves=[
    ["reach", [-342.2, 366.0], [-342.6, 366.0]],           # the dock to the east Barredora
    ["reach", [-380.9, 368.0], [-381.1, 368.0]],           # across where the pair meet
    ["reach", [-419.6, 370.05], [-419.7, 371.9]],          # the west Barredora's end up to a wheel slab passing low
    ["reach", [-411.04, 384.8], [-410.5, 386.0]]])         # off the wheel onto La Isla as it comes down level
A.challenge("5.2", "Los Gemelos", (-408.0, 386.0), 4, "A", moves=[
    ["reach", [-405.5, 386.0], [-405.6, 386.0]],           # La Isla to the west Tope
    ["reach", [-380.1, 386.0], [-379.9, 386.0]],           # across where the Topes meet
    ["reach", [-354.6, 386.0], [-354.4, 386.0]],           # the east Tope to the first Gemelo
    ["reach", [-350.5, 391.0], [-350.0, 389.5]],           # the first's top to the second's foot
    ["reach", [-350.0, 396.0], [-350.1, 396.0]],           # the second's top to the Via Corta
    ["reach", [-367.9, 396.0], [-368.1, 396.0]]])          # the Via Corta to the Embolo (ride it up: 5.3 starts at its top)
# THE VOID: black, a pull you feel and don't see, dark as it closes over you; at its floor the pipe.
# (Notes 202, 203: taken over a second with a dark gulp, then spat out from inside the First Top Dog's mouth, its
# jaw dropping open 18 degrees and 0.95 m as you come: `to` is the open mouth's middle.)
A.zones.append({"type": "pipe", "rect": [-432.0, 348.0, -342.0, 356.0], "to": list(a5_dress.DOG_MOUTH),
                "vel": [2.6, 3.2], "look": "void", "jaw": {"open": 18, "drop": 0.95,
                "slots": [[-329.6, 371.4, -1.4], [-321.4, 371.4, -1.4]]}})   # (dust from the jaw's slots before it opens: E14, 12-09)
A.wind((-432.0, 348.0, -342.0, 366.0), (0.0, -3.0), look="none")
A.dark((-432.0, 348.0, -342.0, 362.0), level=0.9)
# (its black is far back, behind the hall's wall, which stops at the dock's level: a pit with no bottom)
A.card([(-432, 344), (-342, 344), (-342, 363.4), (-432, 363.4)], z=-11.2, tone="#05030A", edge=False)
A.card([(-432, 363.4), (-342, 363.4), (-342, 366.0), (-432, 366.0)], z=-11.25, tone="#120A1A", edge=False)
A.effect("spores", (-432.0, 349.0, -342.0, 365.0), density=0.5, speed=0.6, tone="#3A2650", vel=(0.0, -1.4), round=True)
A.cam((-432, 348, -313, 404), half_h=8.0)

# ================================================================ 5.3 Los Pistones
# The shaft x -372..-366.5 over the lower hall. El Embolo (the hall's last slab, 5.2)
# lifts you 3.6 m to where the walls begin (5.3 starts on it there); then nine pistons, 1.2 m apart in height,
# alternate walls and fire in a wave going up, 2 s apart (period 10 s). Each is out 4 s.
# The piston 2.4 m above yours on the same wall comes out at chest height 3 s after yours
# is fully out: that is the shove. Keep one step ahead of it. A fall goes out of the
# shaft's mouth into the hall: onto the Embolo or the Via Corta if lucky, else the void (A).
PIST = []   # (id, wall, top y, phase)
for i in range(9):
    PIST.append(("piston%d" % (i + 1), "W" if i % 2 == 0 else "E", 401.2 + 1.2 * i, (1.9 + 2.0 * i) % 10.0))
# EACH PISTON LIVES IN A SOCKET, A THIRD OF A METRE PAST THE WALL'S FACE (Parker 11-12:
# "these things are z fighting the walls and this area should not let you climb the walls,
# you should only be able to grab the platforms that are moving back and forth"). In, a
# piston's end used to sit exactly flush with the wall: its end and the wall's face were
# drawn in the same place (the flicker), and a hand on the wall there took hold of the
# piston's end: a holdable patch every 2.4 m up each slick wall, a ladder. Now nothing is
# flush. The tips reach where they did (x -368.8 from the west, -369.7 from the pier).
# A hand on a piston going in is let go at the wall's face (the game's rule for any sliding
# piece), and the socket grinds and puffs dust half a second before it starts back.
SOCK = 0.33
A.solid([(-377.3, 399.6), (-374.9, 399.6), (-374.9, 411.4), (-377.3, 411.4)], "wet", skin="templo_shaft_wall_low")  # rock behind the west sockets (its old skin ran down to 385.5: 11-27)
for _pi, (pid, wall, top, ph) in enumerate(PIST):
    if wall == "W":
        at, to = (-373.7 - SOCK, top - 0.45), [3.2 + SOCK, 0]
        face, into = -372.0, -1.0
    else:
        at, to = (-364.8 + SOCK, top - 0.45), [-(3.2 + SOCK), 0]
        face, into = -366.5, 1.0
    _p = A.mover(pid, at, [(box_pts(0, 0, 3.4, 0.9), "stone")],
                 {"type": "cycle", "to": to, "t_out": 1.0, "hold_out": 4.0, "t_in": 1.0, "hold_in": 4.0, "phase": ph},
                 model=("temple_piston_jade", "temple_piston_jade_b", "temple_piston_jade_c")[_pi % 3])  # (the same from both ends: no flip for the east pier's; three variants up the shaft, 11-27)
    _p["socket"] = [face, top - 0.45]   # (where its grind and dust come from: now the carved pug's mouth)
    # (a5_dress item 9, E1, 12-09: dust from its track's bronze stop as it slams out against it, behind the climb)
    A.emit(pid, "out_end", ((1.7 if wall == "W" else -1.7), 0.0), burst="dust", scale=0.3, dir=(0.0, -1.0), z=-1.5, near=16.0)
    # (The sockets' C frames at z 1.0, "the weird black squares in front", are gone: Parker 11-28, note 205. Each
    # piston comes out of the mouth of a carved pug head built into its wall, templo_shaft_wall_low and templo_pier,
    # landed 11-29, r2 8.5: the templo_piston_socket stems are retired.)
m53 = [["reach", [-368.8, 400.0], [-368.8, 401.2]]]
for i in range(8):
    xa = -368.8 if i % 2 == 0 else -369.7
    xb = -369.7 if i % 2 == 0 else -368.8
    m53.append(["reach", [xa, 401.2 + 1.2 * i], [xb, 402.4 + 1.2 * i]])
m53.append(["reach", [-368.8, 410.8], [-368.2, 412.0]])
A.challenge("5.3", "Los Pistones", (-370.0, 399.6), 4, "A", moves=m53)   # (from the Embolo at its top: note 204)

# ================================================================ 5.4 Engranajes
# Four meshing gears zigzag up the gear room. The disc is greased; only the twelve teeth
# hold. G1 turns counter-clockwise (its east side rises), G2 clockwise, and so on: ride a
# tooth three-quarters round, and change gears BEFORE the mesh, where the teeth close.
# G4's top carries you east onto the hall's balcony. Under G2 and G4 is the piston shaft (B).
# A TIME TRIAL (note 246, Parker 12-05: "add an ancient lever. When pulled, it makes the gears start spinning. Before they
# spin, the teeth of the gears are not out, they come out when the lever is pulled ... So it becomes a time trial room"):
# the gears sleep, still, their teeth sunk into the greased discs (nothing on them holds), until the lever at R3's east
# end is drawn over. Then the teeth come out all round and the four turn (easing up over 0.8 s, the engine's WAKE_S) for
# TRIAL_S, the climb up the four with a little spare; then they ease to a stop, the teeth sink, and the lever springs
# back to be pulled again. The clock is a hidden once-mover inside the pier (`templo_reloj`): the lever starts it, it
# is away from home for TRIAL_S (its `timer`), and the gears' spins `wake` on it.
# THE GEARS' LOOK WAITS ON TWO MODELS: temple_gear_jade(_b) are modelled with their cogs on, so they'd show teeth that
# aren't there while the room sleeps. Until a disc-only pair and one cog (GEAR_DISC_MODELS, GEAR_COG_MODEL) land, the
# discs and their teeth are drawn plain from their shapes (the teeth sink into the disc's own prism).
TRIAL_S = 40.0
GEAR_DISC_MODELS = ("temple_gear_jade_disc", "temple_gear_jade_disc_b")   # (landed 12-09: the gears without their cogs)
GEAR_COG_MODEL = "temple_gear_cog"     # (landed 12-09: origin the cog's middle, +y out from the hub)
# The cogs are three carvings dealt round each gear (the maker's deal, so the set is not one stamp); until the engine reads a
# tooth's own `model` every tooth wears GEAR_COG_MODEL.
GEAR_COG_DEAL = (("", "_c", "", "", "_b", "", "_c", "", "_b", "", "_c", ""),
                 ("_b", "", "", "_c", "", "_b", "", "_c", "", "", "_b", "_c"))
A.mover("templo_reloj", (-358.7, 420.0), [(box_pts(0, 0, 0.2, 0.2), "wet")],
        {"type": "path", "pts": [[-358.7, 420.0], [-358.7, 420.1]], "speed": 1.0, "mode": "once", "trigger": "lever",
         "reset": TRIAL_S, "timer": True})["hidden"] = True                       # (inside the pier: never met)
A.lever("palanca_templo", (-360.9, 412.0), "templo_reloj", base="templo_lever_base", arm="templo_lever_arm")


def gear(gid, cx, cy, rpm, phase, variant=0):
    # (the disc 2.34 round: the disc model's lugs at its twelve socket mouths stand out to 2.34, past the old 14-gon's 2.24 edges)
    m = A.mover(gid, (cx, cy), [(ngon(0, 0, 2.34, 24), "grease")], {"type": "spin", "rpm": rpm, "phase": phase, "wake": "templo_reloj"},
                **({"model": GEAR_DISC_MODELS[variant]} if GEAR_DISC_MODELS else {}))
    m["teeth"] = []
    for k in range(12):
        a = k * 30.0
        pts = box_pts(math.cos(math.radians(a)) * 2.65, math.sin(math.radians(a)) * 2.65, 0.9, 0.55, a)
        m["teeth"].append({"pts": [[round(x, 4), round(y, 4)] for x, y in ccw(pts)], "kind": "stone", "a": a, "h": 0.8,   # (sunk 0.8: wholly inside the disc)
                           "model": GEAR_COG_MODEL + GEAR_COG_DEAL[variant][k]})
    m["teeth_all"] = True
    if GEAR_COG_MODEL:
        m["tooth_model"] = GEAR_COG_MODEL


# (Note 49, Parker 11-13: "Make them knock you out if you get crunched by them and also move 2x
# as fast": 5 rpm, a turn in 12 s. The crunch is the mountain's rule, peak_things.gd.)
# (Notes 206/208's frames: the teeth seemed to pass through each other at the meshes. Measured on the models' own outlines over a
# full turn, they never touched, but cleared by only 9.1 cm, and with the teeth 1 m deep the camera drew them crossing. The
# east pair 0.15 m further east and the west pair 0.15 m further west (centres 5.82 m apart, not 5.60) and the phases re-found
# for the new mesh angle: 15.5 cm clear at every mesh all the way round, no overlap. COURSE-a5, 11-29.) (Asleep and awake
# the four keep the same turn on one another: each turns only by its own clock, eased the same.)
GEAR_E, GEAR_W = -364.45, -368.71
GEARS = [("gear1", GEAR_E, 416.4, 5.0, 0.0), ("gear2", GEAR_W, 420.36, -5.0, 19.0, 1),
         ("gear3", GEAR_E, 424.32, 5.0, 22.0), ("gear4", GEAR_W, 428.28, -5.0, 27.0, 1)]   # (two variants, 11-27)
for g in GEARS:
    gear(*g)
# THE MESHES CLANK (a5_dress item 9, never built till 12-09: E1): each time two bronze faces close at a mesh (a tooth's pitch,
# 30 degrees) a clank and a few sparks, and dust shaken down onto the bronze jaws behind it. Only while the gears turn.
for _gid, _gx, _gy, _my in (("gear1", GEAR_E, 416.4, 418.38), ("gear2", GEAR_W, 420.36, 422.34), ("gear3", GEAR_E, 424.32, 426.3)):
    _at = (round(-366.58 - _gx, 3), round(_my - _gy, 3))   # (the mesh, fixed: not turned with the gear)
    A.emit(_gid, "tooth", _at, burst="sparks", scale=0.35, sound="hammer_clang", db=-16.0, pitch=0.8, z=-0.6, near=18.0, pitch_deg=30.0)
    A.emit(_gid, "tooth", (_at[0], round(_at[1] - 0.5, 3)), burst="dust", scale=0.3, dir=(0.0, -1.0), z=-1.3, near=18.0, pitch_deg=30.0)
A.challenge("5.4", "Engranajes", (-360.9, 412.0), 3, "B", moves=[
    ["reach", [-363.0, 412.0], [-363.0, 413.3]],          # R3 up to G1's lowest tooth
    ["reach", [-366.0, 419.2], [-366.4, 418.2]],          # G1's top-west to G2's east teeth
    ["reach", [-367.2, 423.2], [-366.8, 422.1]],          # G2's top-east to G3's west teeth
    ["reach", [-366.0, 427.1], [-366.4, 426.1]],          # G3's top-west to G4's east teeth
    ["reach", [-366.4, 430.5], [-365.0, 430.0]]])         # G4's top-east onto the balcony

# ================================================================ 5.5 El Salon de los Campeones
# (Parker 11-28: "completely re do those champions, they do not match the quality of the rest of
# the art pass. Geometry and play space can all change to make them look better.") The First Top
# Dog's three champions, carved stone, stand BEHIND the climb (their bodies z -1.25 and back), each
# holding his championship belt up; only the belts and the hands come into the play space, and the
# held solids below are exactly their outlines (Top Dog Kit source\templo_campeones_route.json
# 'held', the models' own held parts). El Primero kneels on the west balcony; El Alto and El
# Gigante stand on carved consoles out of the far wall's great and narrow pilasters. Catch a belt's
# hanging west end, go up it and along, down the hanging east end, and fling from its tip: F2
# 6.6 m, then F3 9.3 m, then (5.6) F3 7.3 m to the censer. Each launch tip has its 2.3 m circle
# clear; the landings give 1.95 and 2.05 m of grip. A miss falls through the open hall to the
# platforms or the void (A). (The old champions, their plinths, the held belts, the far rank and
# the balcony's broken forearm are gone: the designer's d1, the reviewer's 8.5.)
CAMPEONES = {
    "templo_campeon_a": [   # EL PRIMERO, kneeling on the balcony: his belt held out across, its east end hanging
        (-357.050, 432.524), (-357.078, 432.651), (-357.028, 432.729), (-356.389, 432.868),
        (-356.312, 432.818), (-356.279, 432.667), (-354.886, 432.971), (-354.733, 433.209),
        (-354.096, 433.348), (-353.858, 433.196), (-352.465, 433.500), (-352.498, 433.651),
        (-352.448, 433.729), (-351.809, 433.868), (-351.732, 433.818), (-351.704, 433.691),
        (-351.718, 433.669), (-351.687, 433.649), (-351.632, 433.400), (-351.342, 433.400),
        (-351.374, 432.280), (-351.399, 432.210), (-351.443, 432.151), (-351.502, 432.107),
        (-351.571, 432.083), (-351.669, 432.083), (-351.738, 432.107), (-351.814, 432.169),
        (-351.851, 432.233), (-351.869, 432.304), (-351.884, 432.849), (-352.115, 432.798),
        (-352.163, 432.829), (-352.202, 432.820), (-352.261, 432.858), (-352.270, 432.897),
        (-352.329, 432.936), (-353.734, 432.629), (-353.887, 432.391), (-354.524, 432.252),
        (-354.762, 432.404), (-356.167, 432.098), (-356.205, 432.038), (-356.197, 431.999),
        (-356.235, 431.940), (-356.274, 431.931), (-356.304, 431.883), (-356.695, 431.798),
        (-356.933, 431.951), (-357.048, 432.478), (-357.028, 432.510)],
    "templo_campeon_b": [   # EL ALTO, on the great pilaster's console: his belt overhead, both ends hanging
        (-346.007, 436.650), (-346.018, 436.950), (-345.957, 437.019), (-345.304, 437.059),
        (-345.235, 436.999), (-345.216, 436.823), (-344.594, 436.840), (-344.367, 437.098),
        (-343.692, 437.140), (-343.434, 436.913), (-342.815, 436.973), (-342.818, 437.150),
        (-342.757, 437.219), (-342.104, 437.259), (-342.035, 437.199), (-342.005, 436.850),
        (-341.741, 436.850), (-341.767, 435.309), (-341.784, 435.220), (-341.820, 435.161),
        (-341.870, 435.115), (-341.932, 435.086), (-342.000, 435.076), (-342.068, 435.086),
        (-342.130, 435.115), (-342.180, 435.161), (-342.216, 435.220), (-342.233, 435.309),
        (-342.250, 436.288), (-342.570, 436.268), (-342.634, 436.325), (-342.654, 436.323),
        (-342.760, 436.436), (-343.387, 436.375), (-343.627, 436.102), (-344.302, 436.060),
        (-344.574, 436.301), (-345.203, 436.283), (-345.249, 436.231), (-345.248, 436.211),
        (-345.371, 436.093), (-345.751, 436.070), (-345.777, 435.041), (-345.820, 434.961),
        (-345.890, 434.903), (-345.977, 434.877), (-346.089, 434.894), (-346.180, 434.961),
        (-346.216, 435.020), (-346.232, 435.086), (-346.259, 436.650)],
    "templo_campeon_c": [   # EL GIGANTE, on the narrow pilaster's console: his belt overhead, both ends hanging
        (-333.410, 440.880), (-333.444, 440.913), (-333.444, 441.043), (-333.380, 441.108),
        (-332.726, 441.112), (-332.660, 441.047), (-332.660, 440.892), (-329.394, 440.908),
        (-329.394, 441.063), (-329.330, 441.128), (-328.676, 441.132), (-328.610, 441.067),
        (-328.610, 440.937), (-328.643, 440.903), (-328.601, 440.862), (-328.600, 440.690),
        (-328.293, 440.690), (-328.324, 439.097), (-328.345, 438.991), (-328.425, 438.883),
        (-328.546, 438.826), (-328.680, 438.833), (-328.754, 438.867), (-328.814, 438.922),
        (-328.855, 438.991), (-328.875, 439.070), (-328.896, 440.121), (-329.278, 440.129),
        (-329.328, 440.178), (-329.328, 440.248), (-329.348, 440.268), (-330.274, 440.264),
        (-330.533, 440.002), (-331.513, 439.998), (-331.774, 440.256), (-332.698, 440.252),
        (-332.718, 440.232), (-332.718, 440.162), (-332.768, 440.111), (-333.154, 440.099),
        (-333.185, 438.997), (-333.236, 438.902), (-333.320, 438.833), (-333.450, 438.801),
        (-333.556, 438.822), (-333.664, 438.902), (-333.705, 438.971), (-333.725, 439.050),
        (-333.757, 440.670), (-333.450, 440.670), (-333.451, 440.838)],
}
for _stem, _pts in CAMPEONES.items():
    A.solid(_pts, "stone", skin=_stem)
A.challenge("5.5", "El Salón de los Campeones", (-363.5, 430.0), 4, "A", moves=[
    ["reach", [-356.6, 430.2], [-356.6, 431.86]],
    ["reach", [-356.6, 432.3], [-354.9, 432.67]],
    ["reach", [-354.9, 432.67], [-353.2, 433.04]],
    ["reach", [-353.2, 433.04], [-352.02, 433.3]],
    ["reach", [-352.02, 433.3], [-351.62, 432.7]],
    ["reach", [-351.62, 432.7], [-351.62, 432.29]],
    ["fling", [-351.62, 432.29], [-346.0, 435.7], "F3"],              # 5.28 m/s (the lint's tiers are speeds: F2 is 4.8)
    ["reach", [-346.0, 435.7], [-345.6, 436.55]],
    ["reach", [-345.6, 436.55], [-344.0, 436.6]],
    ["reach", [-344.0, 436.6], [-342.4, 436.75]],
    ["reach", [-342.4, 436.75], [-341.99, 435.75]],
    ["reach", [-341.99, 435.75], [-342.0, 435.55]],                   # (the hand 0.47 m up the hanging end, not at its tip: the F3 needs it)
    ["fling", [-342.0, 435.55], [-333.45, 439.3], "F3"],              # 6.04 m/s, near F3's top (6.1): the hard one; caught 0.5 m up El Gigante's hanging end
    ["reach", [-333.45, 439.3], [-333.05, 440.57]],
    ["reach", [-333.05, 440.57], [-331.5, 440.9]]])
# (The flings, measured: 5.62 across +3.41 up, 5.28 m/s; 8.55 across +3.75 up, 6.04 m/s; and 5.6's 6.55 across
# +3.17 up, 5.40 m/s. All F3: the designer tiered them by distance, the lint by speed.)
A.cam((-366.0, 428.0, -350.0, 434.0), half_h=5.5, bias=(3.0, 0.0))   # the balcony and El Primero's belt to his launch tip: him whole, El Alto's belt in view (the reviewer's touch 5)
A.cam((-347.0, 433.5, -340.5, 438.5), half_h=5.5, bias=(2.0, 1.0))   # El Alto's belt: from his launch, El Gigante's belt (the F3's landing) on screen; caught, you clear of the HUD
A.cam((-334.5, 437.5, -327.5, 440.5), half_h=5.5, bias=(2.0, 1.5))   # hanging on El Gigante's belt (the catch, his launch): the censer's chain on screen
A.cam((-334.5, 440.5, -327.5, 443.0), half_h=5.5, bias=(3.0, -2.5))  # on his belt's top (5.6's start): El Gigante whole above the HUD, you in the upper middle
# (The two leans cancel the 3 m climb between them: the camera's aim stays at y 439.8 .. 440.5 all the way.)
A.cam((-366, 404, -309, 450), half_h=13.0, bias=(3.0, -3.0))

# ================================================================ 5.6 Incensarios
# Three censers stepping up to the east balcony, 4.5 m apart, each swinging 1.6 m either
# side, with periods 4, 5 and 6 s so they drift in and out of step. Their chains (rods)
# hold: climb one and reach for the next bob when the two swing together. Under them is
# the dock (A).
# (Note 50, page 5.6: one censer, the middle one. The first and the third are gone.)
# THE CENSER'S SOLID IS ITS OUTLINE (note 211, Parker 11-28: "the collision on this thing needs to fit better"): the
# bob was a 0.9 x 0.8 box whose corners stood in the air beside the dome and the bowl. Now it is censer_l78_jade's own
# silhouette at the play plane (its hull, measured from the model 11-29: the finial's foot at +0.31, the dome, the jade
# waist ring 0.9 across at +0.08 .. -0.03, the bowl rounding in, the foot ring at -0.40; relative to the rod's end, as it
# hangs), and the rod stops at the finial (7.49 m down). (Whether the chain is holdable is Parker's call: it is, as before.)
CENSER_L78 = [(-0.165, -0.4), (-0.39, -0.143), (-0.45, -0.026), (-0.45, 0.079), (-0.274, 0.219), (-0.049, 0.31),
              (0.049, 0.31), (0.274, 0.219), (0.45, 0.079), (0.45, -0.026), (0.39, -0.143), (0.165, -0.4)]
A.pendulum("censer2", (-320.0, 449.8), 7.8, 11.8, 5.0, phase=0.3, bob=CENSER_L78, rod_len=7.49, kind="gold", rod_kind="iron",
           model="censer_l78_jade")
# (a5_dress item 9, E1, 12-09: its smoke trail hangs a few seconds where it was let go, so the swing is drawn in the air)
A.emit("censer2", "always", (0.0, -7.8), burst="smoke", scale=0.5, turn=True, rate=5.0, life=3.0, z=-0.3, near=25.0)
A.ledge(-312.8, -309.0, 443.6, "stone", t=0.9, skin="templo_keeper_balcony")               # EB: the east balcony
A.challenge("5.6", "Incensarios", (-331.5, 440.9), 4, "A", moves=[   # (on El Gigante's belt, its top 440.9 there)
    ["reach", [-331.5, 440.9], [-329.7, 440.75]],
    ["reach", [-329.7, 440.75], [-329.0, 440.59]],
    ["reach", [-329.0, 440.59], [-328.61, 439.6]],
    ["reach", [-328.61, 439.6], [-328.6, 439.03]],
    ["fling", [-328.6, 439.03], [-322.05, 442.2], "F3"],              # 5.40 m/s (the old route's F3 too)
    ["fling", [-318.0, 442.2], [-312.8, 443.6], "F2"]])
A.cam((-366, 428, -350, 458), half_h=13.0, bias=(0.0, -6.0))

# ================================================================ the chain (the breath) and 5.7 El Engranaje
# From the east balcony a chain hangs in the shaft beside the well wall: climb it 10 m to the gear. (It and
# the counterweight were lost by mistake with the champions' remake, 34aeff95; the chain is back.)
A.rope("gallery_chain", (-311.0, 456.25), 11.65, kind="chain")   # (from the ring in its pug's bone, note 212: its foot unchanged)
# EL ENGRANAJE (Parker 11-28: "a gear that rotates once you get on it, starting on the right, it moves to the
# left, transporting you. The teeth of the gears though only pop up on the upper 180 degrees, and sink into
# the gear on the bottom 180 degrees, and the middle is not grabbable. This means you will have to climb along
# the gear as it moves accross to the left of the temple to get to the next area"). A stone gear 5 m across,
# its axle running in a slot in the upper works' back wall, over the open great hall. Take a tooth from the
# chain and it starts rolling west, 45 m to the far end at 0.9 m/s, turning counter-clockwise as it goes: its
# top runs west under you, its teeth sink as they pass over its west side, so you climb back east over the
# top, tooth to tooth, the whole way. At the far end it stops by the exit ledge under the serpent's tail; it
# rolls home 12 s after you let go. A fall from it goes down through the great hall: onto the west balcony at
# its far end, through to the platform hall and the void anywhere else. (Note 213, Parker 11-28: "the gear should slide back
# into place after instead of teleporting back": after its 12 s it rolls home east at 1.5 m/s, ridable on the way; take
# hold of it as it goes and it sets off west again from there.)
GEAR_Y = 452.4               # its axle (its teeth's tips 454.9 at the top; the censer's pivot at 449.8 under it)
GEAR_FROM, GEAR_TO = -314.2, -359.6
_eng = A.roller("engranaje", (GEAR_FROM, GEAR_Y), (GEAR_TO, GEAR_Y), r=2.0, teeth=14, tooth=(0.42, 0.55), speed=0.9,
                reset=12.0, home=1.5, kind="stone", disc_kind="wet", model="templo_engranaje", tooth_model="templo_engranaje_diente")
# (Note 248, Parker 12-05: "when you have not been connected to any part of the moving gear for 8 seconds, make it come back to
# the starting point": 8 s untouched, wherever it is, it rolls home east at its `home` pace.)
_eng["motion"]["idle"] = 8.0
A.solid([(-362.4, GEAR_Y - 0.22), (-312.8, GEAR_Y - 0.22), (-312.8, GEAR_Y + 0.22), (-362.4, GEAR_Y + 0.22)], "iron",
        ghost=True, z=(-1.6, -1.3), skin="templo_engranaje_riel")                       # the axle's slot in the back wall (to the doorway's west jamb: the reviewer, r1)
A.solid([(-320.6, 449.4), (-319.4, 449.4), (-319.4, 450.15), (-320.6, 450.15)], "iron", ghost=True,
        z=(-2.6, 0.1), skin="templo_censer_bracket")                                    # the censer's bracket, out of the wall
A.ledge(-366.0, -362.3, 455.0, "stone", t=0.8, skin="templo_exit_ledge")               # XL: the exit ledge
_ga = [(i + 0.5) * 360.0 / 14 for i in range(14)]   # the teeth's angles at rest


def _tooth(cx, i):
    rc = 2.0 + 0.55 / 2 - 0.05
    return [round(cx + rc * math.cos(math.radians(_ga[i])), 2), round(GEAR_Y + rc * math.sin(math.radians(_ga[i])), 2)]


A.challenge("5.7", "El Engranaje", (-311.2, 454.8), 4, "A", moves=[
    ["reach", [-311.2, 454.8], _tooth(GEAR_FROM, 1)],                       # off the chain onto its east teeth: it starts
    ["reach", _tooth(GEAR_FROM, 1), _tooth(GEAR_FROM, 2)],                  # up over the top, against the turn ...
    ["reach", _tooth(GEAR_FROM, 2), _tooth(GEAR_FROM, 3)],
    ["reach", _tooth(GEAR_TO, 3), _tooth(GEAR_TO, 4)],                      # ... 45 m of it, to the far end
    ["reach", _tooth(GEAR_TO, 4), [-362.3, 455.0]]])                        # onto the exit ledge
A.cam((-362.5, 449.0, -312.8, 458.0), half_h=6.0, bias=(-2.5, 0.0))       # on the gear: the way west ahead of you

# ================================================================ 5.8 La Serpiente
# Up the serpent's tail from the exit ledge, then 20 m along its back: nine
# vertebrae, each rising and falling 3 m on a 4 s beat, half a second behind the one
# before, so a wave runs along it. Three slick rattles hang from the roof: under one
# there is room only when the vertebra below is in its trough. Below is the gear's line and the great
# hall: a fall lands on the champions' west balcony (B).
# THE TAIL (notes 249, 250, 251, Parker 12-05: "remove this thing", "remove the chain here too", "remove the platform here
# too"): the tail ledge, the chain up to it, the chain's boss and the axle cheeks at the bed's west end are gone. In their
# place the serpent's own tail: a solid curl of stone standing on the exit ledge's east end (where the gear leaves you),
# leaning west as it rises and curling back east at its tip, 5 m up, just west of the first vertebra's trough. Climb it
# (stone, held) and step onto vertebra 1 as it comes down. Its east face stays 0.87 m clear of vertebra 1 wherever the
# vertebra goes (nothing closes on you), the gear's teeth never reach it, and the ledge west of it still leads into the
# frog's room (climb the tail back out). Its look is `templo_serpent_tail` (landed 12-08: carved stone vertebrae getting
# smaller to the tip, pale and worn where held), a5_dress's skin; this outline is the model's held outline.
SERPENT_TAIL = [(-364.2, 455.0), (-362.3, 455.0), (-362.2, 455.7), (-362.25, 456.5), (-362.45, 457.3), (-362.5, 458.1),
                (-362.4, 458.8), (-362.4, 459.4), (-362.6, 459.8), (-362.95, 460.0), (-363.4, 459.95), (-363.75, 459.7),
                (-363.95, 459.2), (-364.0, 458.4), (-364.15, 457.6), (-364.4, 456.8), (-364.5, 456.0), (-364.4, 455.4)]
A.solid(SERPENT_TAIL, "stone", skin="templo_serpent_tail")
# THE SERPENT CLOSED UP TO THE STAIR (note 254, Parker 12-05: "you can sneak into this area from the bottom ... so you cannot
# fit through the snake boddy and the platform from the bottom"): the last vertebra's east edge was 1.05 m from the stair
# block, a slot a body climbed up through from the gear's line. Now 0.03 m: nothing goes in. And no slot along the serpent a
# body can wedge in (note 256, 12-08's probe, tests/peak_a5_probe --part=serpent: a hip in a 0.15 m slot by the stair, and a
# chest in a 0.47 m slot by the tail, were crushed by the vertebra sliding past): the vertebrae 1.95 m apart (0.05 m
# between them), so the slot by the tail is 0.87 m or more, wide enough to fall through, never to stick in. The rattles
# stand over vertebrae 2, 5 and 8 as before (a5_dress's slots follow too).
SERP_STEP = 1.95
SERP = [round(-344.03 - 0.95 - SERP_STEP * (8 - i), 3) for i in range(9)]
# THE LAST VERTEBRA'S RAM (note 256, 12-08's probe): with the head's ledge level with a vertebra's top in its trough and only
# 0.03 m from vertebra 9, a body lying on the ledge's west end with a hip or head out over the slot was crushed by vertebra 9
# coming down onto it (tests/peak_a5_probe --part=serpent: "pelvis by vertebra9 / the ledge"). So vertebra 9, the neck, rises
# and falls only 1.2 m (its top 462.0 .. 463.2, a 1.8 m step down onto the ledge) on its ram, a slick block 1.8 m deep under
# it (the neck's own model, serpent_segment_jade_neck, landed 12-09): its bottom (459.0 .. 460.2, as low as any vertebra's ever went) never rises above
# the ledge's top, so nothing can be over the ledge's edge and under the vertebra at once, and the slot stays shut below.
NECK_RISE = 1.2
for i, cx in enumerate(SERP):
    neck = i == len(SERP) - 1
    _shapes = [(box_pts(0, 0, 1.9, 1.2), "stone")]
    if neck:
        _shapes.append((box_pts(0, -1.5, 1.9, 1.8), "wet"))
    A.mover("vertebra%d" % (i + 1), (cx, 459.6 + (3.0 - NECK_RISE if neck else 0.0)), _shapes,
            {"type": "cycle", "to": [0, NECK_RISE if neck else 3.0], "t_out": 2.0, "hold_out": 0.0, "t_in": 2.0, "hold_in": 0.0, "phase": 0.5 * i},
            model="serpent_segment_jade_neck" if neck else "serpent_segment_jade" + ("", "_b", "_c", "_b", "", "_c", "", "_c")[i])   # (three variants, 11-28; the neck its own, on its ram, 12-09)
    # (a5_dress item 9, E1, 12-09: a soft grind from the bed as each ram sets off, a little dust from its slot as it tops out)
    A.emit("vertebra%d" % (i + 1), "start", (0.0, -0.6), sound="stone_grind_short", db=-17.0, pitch=0.9 + 0.03 * i, near=16.0)
    A.emit("vertebra%d" % (i + 1), "out_end", (0.0, -0.7), burst="dust", scale=0.25, dir=(0.0, -1.0), z=-1.6, near=16.0)
# THE RATTLES (note 214, Parker 11-28: "make the triangles from the ceiling something that isn't just triangles"): each
# fang is the serpent's rattle now, a stack of dark polished rings tapering to a rounded end at 463.5 where the fang's
# point was (landed 11-29, r2 8.5); its solid is its outline, so the room under it is the same: only in the trough.
RATTLE = [(0.0, 0.0), (0.21, 0.05), (0.3, 0.2), (0.41, 1.3), (0.35, 1.95), (0.46, 2.35), (0.44, 2.7), (0.58, 2.75), (0.58, 2.85),
          (0.48, 3.0), (0.64, 3.05), (0.64, 3.1), (-1.11, 3.1), (-1.11, 3.05), (-0.91, 3.0), (-0.96, 2.85), (-1.07, 2.8),
          (-1.07, 2.7), (-0.62, 2.65), (-0.42, 2.25), (-0.35, 1.95), (-0.41, 1.3), (-0.3, 0.2), (-0.21, 0.05)]
FANGS = [SERP[1], SERP[4], SERP[7]]   # (over vertebrae 2, 5 and 8)
for fx in FANGS:
    A.solid([(round(fx + x, 3), round(463.5 + y, 3)) for x, y in RATTLE], "wet", skin="templo_fang")   # a rattle
A.challenge("5.8", "La Serpiente", (-365.0, 455.0), 3, "B", moves=[
    ["reach", [-364.2, 455.0], [-364.45, 456.6]],          # up the tail from the exit ledge
    ["reach", [-364.45, 456.6], [-364.1, 458.0]],
    ["reach", [-364.1, 458.0], [-363.95, 459.2]],
    ["reach", [-363.95, 459.2], [-362.95, 460.0]],         # over its curled tip
    ["reach", [-362.95, 460.0], [SERP[0] - 0.95, 460.2]],  # onto vertebra 1 in its trough
    ["reach", [SERP[-1] + 0.95, 462.0], [-344.0, 460.2]]])                # (the neck, vertebra 9, in its trough: down onto the head's ledge)
A.cam((-366, 452, -340, 467), half_h=8.0, bias=(0.0, -2.0))

# ================================================================ 5.9 Bloques Fantasma
# A slick ramp (35 degrees) from the serpent's head to the altar's threshold. Five blocks
# slide out of it as steps (1.7 m treads, 1.2 m risers) and back in, on the drum: the bar
# is FOUR COUNTS OF TWO BEATS (96 bpm, a beat is 0.625 s, a count 1.25 s, the bar 5 s).
# Each block is gone for one count in four, and the gone count walks up the stair: block 1
# on count 4, block 2 on count 1, block 3 on 2, block 4 on 3, block 5 on 4 again. A block
# that goes while you stand on it leaves you on the ramp: you slide to the serpent's head
# (S) or past it to the gallery (B). (At one beat a count the stair would need a 1.2 m
# step every 0.6 s; two beats a count is the same drum figure at a climbable speed.)
COUNT = 1.25
for k in range(1, 6):
    left = -340.0 + 1.7 * (k - 1)
    top = 461.7 + 1.2 * k
    _ph = A.mover("phantom%d" % k, (left + 1.1 + 1.9, top - 0.6), [(box_pts(0, 0, 2.2, 1.2), "stone")],
                  {"type": "cycle", "to": [-1.9, 0], "t_out": 0.3, "hold_out": 3.45, "t_in": 0.3, "hold_in": 0.95,
                   "phase": (COUNT * (k - 1)) % 5.0}, model="temple_block_jade")
    _ph["hide_in"] = True   # (note 257: drawn only while out)
    _ph["socket"] = [round(left + 1.9, 3), round(top - 0.6, 3)]   # (a5_dress item 9, 12-09: a puff from its socket as it goes in)
m59 = [["reach", [-341.0, 460.2], [-340.5, 461.7]],     # the head's ledge up onto the step (note 254)
       ["reach", [-340.5, 461.7], [-340.0, 462.9]]]
for k in range(1, 5):
    xk = -340.0 + 1.7 * k
    m59.append(["reach", [xk - 0.3, 461.7 + 1.2 * k], [xk, 461.7 + 1.2 * (k + 1)]])
m59.append(["reach", [-331.8, 467.7], [-331.5, 468.9]])
A.challenge("5.9", "Bloques Fantasma", (-342.0, 460.2), 4, "B", moves=m59)
A.cam((-344, 452, -323.5, 473), half_h=8.5, bias=(0.0, -2.0))
# (the drum is a5_dress's, out of the play space)

# ================================================================ 5.10 El Altar
# The altar's chamber has no floor: a stone beam crosses it, and under that is the
# gallery, 16 m down (B: back to the counterweight). A stone cross 10 m across turns in it
# counter-clockwise at 6.4 rpm (it was 1.6), an arm every 2.3 s; a hard hit from it knocks you out.
# Its arms sweep 0.5 m over the beam's middle (they catch a standing head between x -321.4
# and -314.6) and brush the east wall between y 473.4 and 475.4. Go WITH it: an arm passes
# the bottom heading east, take its head from the beam and ride it round and up the east wall.
# (The east wall's ladder, three stone knobs then five cracked pegs, is gone: note 258, Parker 12-05, "remove this
# ladder on the right". One carved knob is left high on the wall, where the arm's head passes 1.7 m from it as it turns
# up past the wall: let go onto it there, and from it the sill. The three who tried went with note 218, 11-28.)
# THE WHOLE BEAM BREAKS, AND THE CROSS TURNS FOUR TIMES AS FAST (Parker 11-12: "make this
# whole platform break", "make the thing spin 4x as fast"). The beam is seven pieces of
# cracked stone, 1.57 m each, wall to wall (note 258, Parker 12-05: "add one more breakable tiles here so the whole floor
# has breakable tiles": the plain 1.9 m end by the east wall is a seventh piece). A piece gives way BEAM_T after the first hand or foot is on it
# and comes back 8 s later, so the beam falls away behind you. BEAM_T is from a
# measurement: kept low (a crawl), a climber makes 0.6 to 0.9 m/s and is 1.6 m long, so it
# is wholly off a 1.52 m piece in about 3.5 s at the better pace. The cross turns once in
# 9.4 s now (6.4 rpm): an arm over the beam every 2.3 s, its outer 2 m fast enough to
# knock you out (the game's own rule: 2 m/s where it touches you). Cross low; keep moving.
BEAM_T = 3.5
BEAM_N, BEAM_X = 7, (-323.5, -312.5)   # (to the east wall's face: note 258)
_bx = [round(BEAM_X[0] + (BEAM_X[1] - BEAM_X[0]) / BEAM_N * k, 4) for k in range(BEAM_N + 1)]
_BRIDGE = ("templo_bridge_slab", "templo_bridge_slab_c", "templo_bridge_slab_b", "templo_bridge_slab", "templo_bridge_slab_b",
           "templo_bridge_slab_c", "templo_bridge_slab")   # (three variants, 11-28; never two alike side by side)
for k in range(BEAM_N):
    A.ledge(_bx[k], _bx[k + 1], 468.9, "brittle", t=0.5, hold={"type": "crumble", "t": BEAM_T, "respawn": 8.0},
            skin=_BRIDGE[k])
    # (its look: pale stone cracked right through, a corner gone; worn as the piece's own, so it breaks with it)
    A.deco(_BRIDGE[k], round((_bx[k] + _bx[k + 1]) / 2, 3), 468.65, z=0.0, size=(1.52, 0.5, 2.4), tone="stone", skin=True)
# THE CROSS REMADE (notes 219, 220, Parker 11-28: "you get split and stuck" and "the spinner needs more"; altar_cross_jade
# landed 11-29, r4 8.5): its solids are the model's own convex pieces (Top Dog Kit sourceltar_cross_jade_shapes.json):
# a round hub (r 1.0, its corners on 90k + 32 .. 58 degrees), each arm flaring out of it by a root with no wedge between
# arm and hub (every inside corner 135 to 151 degrees: nothing pinches), the arm, and a broad head 0.66 across at its end.
# Arm k is arm 0's points turned 90k degrees, in the piece's own frame (before the phase). Same place, turn and knockout.
_CROSS_HUB = [(round(math.cos(math.radians(90 * k + a)), 4), round(math.sin(math.radians(90 * k + a)), 4))
              for k in range(4) for a in (32.0, 38.5, 45.0, 51.5, 58.0)]
_CROSS_ARM0 = [[(0.0, 0.0), (0.848, -0.5299), (1.353, -0.25), (1.353, 0.25), (0.848, 0.5299)],                   # the root
               [(1.353, -0.25), (4.32, -0.25), (4.32, 0.25), (1.353, 0.25)],                                      # the arm
               [(4.32, -0.25), (4.4, -0.33), (4.92, -0.33), (5.0, -0.25), (5.0, 0.25), (4.92, 0.33), (4.4, 0.33), (4.32, 0.25)]]  # the head


def _turn(pts, deg):
    c, s_ = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(round(x * c - y * s_, 4), round(x * s_ + y * c, 4)) for x, y in pts]


_cross = [(_CROSS_HUB, "stone")] + [(_turn(pc, 90.0 * k), "stone") for k in range(4) for pc in _CROSS_ARM0]
A.mover("altar_cross", (-318.0, 474.4), _cross, {"type": "spin", "rpm": 6.4, "phase": 45.0}, ko=True, model="altar_cross_jade")
WALL_X = -312.72
# (THE KNOB IS GONE: note 258, Parker 12-09, "You can easily make the jump if you are a human, it doesn't need changing",
# then "Remove the knob". A player rides the arm up and jumps from its head to the sill. The bot can't: COURSE-a5's
# probes (12-09, 29c96261, 0fe77777) found no let-go from the arm reaching the sill's top at 480, at 6.4, 9.6 or 12.8 rpm.)
_ARM = (-318.0 + 4.9 * math.cos(math.radians(36.4)), 474.4 + 4.9 * math.sin(math.radians(36.4)))   # a hand on the head, 36 degrees up
m510 = [["reach", [-318.0, 468.9], [-318.0, 469.55]],                            # from the beam, the arm's head as it passes the bottom
        ["fling", [round(_ARM[0], 2), round(_ARM[1], 2)], [-312.5, 480.0], "F2"]]  # ridden round and up past the wall: the jump onto the sill
A.challenge("5.10", "El Altar", (-326.0, 468.9), 4, "B", moves=m510)
A.cam((-331.5, 452, -309.5, 484), half_h=9.5, bias=(0.0, -3.0))

# ================================================================ 5.11 El Sacrificio
# The third crossing, over the well's own mouth: 14 m from this sill to a6's ledge
# (top y 480, from x -295.5), on two giant censers hung from the cap (pivots y 493,
# chains 9.8 m, so the bowls pass at y 483; a 1.5 m tassel hangs under each, its end at
# y 481.5 at the ends of the swing: a standing reach from the sill).
#   Censer 1: pivot x -303.0, period 5 s. Censer 2: pivot x -297.075, period 6 s. Each swings GREAT_AMP either side.
#   THE CLEAR BAND (note 290, Parker 12-07: "make it so the censers don't swing fully into the middle ... so you would miss
#   the censers no matter what"): the swing is cut (from 12.8 degrees) so that at the end of its swing toward the middle
#   each censer's bowl, chain and tassel stop CLEAR_SHORT (0.6 m) short of the line halfway between the pins (x -300.04):
#   a band 1.2 m wide that nothing ever enters, and the great falls' funnel (st.py) drops every rider straight down it.
#   Worked from the bowls' own outlines (GREAT_BOWL, the lower rim is the furthest in): 9.6 degrees.
#   Each tassel's end still comes to a standing reach from the sill (censer 1, at its west end) and over a6's ledge
#   (censer 2, at its east end). Mid-well, when censer 1 is at its east end AND censer 2 at its west end, the bowls'
#   lower rims are 1.2 m apart (the tassels' ends 1.9: too far): cross bowl to bowl. 5 s against 6 s: the two ends
#   meet exactly every 30 s (first at t = 1.25 s; phase 0.5417 sets that), one good chance in 30 s, and a wrong guess
#   leaves you riding censer 1 back out over 300 m of well. A miss is the Pozo (P).


# THE BOWLS' SOLIDS ARE THEIR OUTLINES (note 211's fit, 11-29): each bowl was a 1.4 x 1.0 box; now its own model's
# silhouette (its hull: the lid's knob at +0.46, the lid, the jade rim 1.4 across, the bowl rounding in to the tassel's
# cap at -0.56; relative to the chain's end, as it hangs; the two models' lids differ), the chain stopping at the knob.
GREAT_BOWL = {
    "censer_jade": [(-0.103, -0.56), (-0.46, -0.5), (-0.685, -0.3), (-0.7, 0.2), (-0.6, 0.3), (-0.42, 0.4), (-0.108, 0.46),
                    (0.108, 0.46), (0.42, 0.4), (0.6, 0.3), (0.7, 0.2), (0.685, -0.3), (0.46, -0.5), (0.103, -0.56)],
    "censer_jade_b": [(-0.103, -0.56), (-0.46, -0.5), (-0.685, -0.3), (-0.7, 0.2), (-0.62, 0.27), (-0.34, 0.4), (-0.108, 0.46),
                      (0.108, 0.46), (0.34, 0.4), (0.62, 0.27), (0.7, 0.2), (0.685, -0.3), (0.56, -0.42), (0.46, -0.5),
                      (0.103, -0.56)],
}


GREAT_L, GREAT_RL = 9.8, 9.34                     # the chain to the bowl's middle, and to the lid's knob
GREAT_PIVOTS = (-303.0, -297.075)
GREAT_MID = sum(GREAT_PIVOTS) / 2.0                # the clear band's middle (st.py's funnel aims here)
CLEAR_SHORT = 0.6


def _great_shapes(model):
    return [(box_pts(0, -GREAT_RL / 2, 0.14, GREAT_RL), "iron"),                       # the chain, to the lid's knob
            ([(x, y - GREAT_L) for x, y in GREAT_BOWL[model]], "gold"),               # the bowl, its outline
            (box_pts(0, -GREAT_L - 1.25, 0.25, 1.5), "iron")]                         # the tassel


def _swung(pt, deg):
    """a point of a censer (its pivot's frame, hanging) swung `deg` toward +x (the engine's swing sign)"""
    t = math.radians(deg)
    return (pt[0] * math.cos(t) - pt[1] * math.sin(t), pt[0] * math.sin(t) + pt[1] * math.cos(t))


def _reach_in(model, deg, west=False):
    """how far a censer swung `deg` toward the middle reaches past its pivot: toward +x (censer 1), or toward -x (west:
    censer 2, swung -deg)"""
    if west:
        return max(-_swung(q, -deg)[0] for pts, _ in _great_shapes(model) for q in pts)
    return max(_swung(q, deg)[0] for pts, _ in _great_shapes(model) for q in pts)


def _great_amp():
    """the widest swing (0.05 degree steps) that leaves both censers CLEAR_SHORT short of the band's middle"""
    half = (GREAT_PIVOTS[1] - GREAT_PIVOTS[0]) / 2.0 - CLEAR_SHORT
    a = 0.0
    while max(_reach_in("censer_jade", a + 0.05), _reach_in("censer_jade_b", a + 0.05, west=True)) <= half:
        a += 0.05
    return round(a, 2)


GREAT_AMP = _great_amp()


def great_censer(cid, px, period, phase, model="censer_jade"):
    A.mover(cid, (px, 493.0), _great_shapes(model), {"type": "swing", "amp": GREAT_AMP, "period": period, "phase": phase}, model=model)


great_censer("sacrifice1", GREAT_PIVOTS[0], 5.0, 0.0)
great_censer("sacrifice2", GREAT_PIVOTS[1], 6.0, 0.5417, model="censer_jade_b")


def _at(px, local, deg):
    q = _swung(local, deg)
    return [round(px + q[0], 3), round(493.0 + q[1], 3)]


_TASSEL_END = (0.0, -GREAT_L - 2.0)
_RIM_E, _RIM_W = (0.685, -0.3 - GREAT_L), (-0.685, -0.3 - GREAT_L)   # the bowls' lower rims, the furthest in
A.challenge("5.11", "El Sacrificio", (-307.0, 480.0), 5, "P", moves=[
    ["reach", [-305.6, 480.0], _at(GREAT_PIVOTS[0], _TASSEL_END, -GREAT_AMP)],                          # the sill's end to tassel 1 (at its west end)
    ["reach", _at(GREAT_PIVOTS[0], _TASSEL_END, GREAT_AMP), _at(GREAT_PIVOTS[0], _RIM_E, GREAT_AMP)],     # ridden east, up to its bowl
    ["reach", _at(GREAT_PIVOTS[0], _RIM_E, GREAT_AMP), _at(GREAT_PIVOTS[1], _RIM_W, -GREAT_AMP)],         # bowl to bowl, across the band
    ["reach", _at(GREAT_PIVOTS[1], _RIM_W, -GREAT_AMP), _at(GREAT_PIVOTS[1], _TASSEL_END, -GREAT_AMP)],   # down to tassel 2
    ["reach", _at(GREAT_PIVOTS[1], _TASSEL_END, GREAT_AMP), [-295.5, 480.0]]])                          # ridden east, down to a6's ledge
# THE GREAT CHAIN BOSSES, SOLID AND HELD (note 260, Parker 12-05: "these little statues should be grabable and solid"): each
# pug's head and muzzle in the play plane, from the cap's plate (494) down to just above the ring in its mouth (493.24), so
# the censer's chain still hangs free from the ring. Stone, held. (They open no new way: the cap's underside, the shaft's
# walls and the throat are all slick, and the two are 5.9 m apart.) Their look is a5_dress's two bosses, worn as skins.
BOSS_S = 1.429
_BOSS = [(-0.45, 0.0), (0.45, 0.0), (0.45, -0.1), (0.44, -0.34), (0.34, -0.37), (0.33, -0.5), (0.29, -0.53),
         (-0.29, -0.53), (-0.33, -0.5), (-0.34, -0.37), (-0.44, -0.34), (-0.45, -0.1)]   # templo_chain_boss's outline, made size
for _px in GREAT_PIVOTS:
    A.solid([(round(_px + x * BOSS_S, 3), round(494.0 + y * BOSS_S, 3)) for x, y in _BOSS], "stone", skin="templo_chain_boss")
A.cam((-312.5, 474, -290, 496), half_h=14.0, bias=(2.0, -8.0))
A.cam((-312, 356, -296, 384), half_h=11.0, bias=(2.0, -3.0))   # the arrival: the chains and the well under them

# ================================================================ the picture
# ---- cards: the back of the room, the far pyramid, the great mask's face, the pillars
# (The room's back, the far pyramid, the great hall's far wall, the stairs' wall, the champions'
# pillars, the broken arch and the colonnade are gone: a5_dress's hall walls, platform,
# pilasters and columns take their places. The pistons' sockets, above, stay.)
# ---- the First Top Dog, everywhere
# (Parker 11-12: "you should not be behind this part". The mask is modelled 10 m tall and
# 2 m deep and is drawn at 21 m, so it is 4.2 m deep: at z -1.2 its face stood 0.9 m in
# FRONT of the climb and the climber was inside the stone. At z -2.9 its face is 0.8 m
# behind you. Its holds are separate pieces in the play plane and stay where they were.)
# (The great mask, the seven pug masks, the serpent's head, both altars, the eleven banners and
# the two strings of paper are a5_dress's now, out of the play space: the mask set 0.5 m further
# back, the altars in their niches, five banners high on far walls.)
# ---- torches: about one per 12 m of route, and one wherever a drop wants showing
for x, y in ((-339.5, 369.0), (-312.5, 369.0), (-381.0, 374.0), (-427.0, 392.0),      # the hall (a5_dress's torches)
             (-408.0, 390.0), (-380.0, 391.0), (-345.0, 392.0),
             (-360.0, 399.2), (-369.3, 398.5), (-369.3, 406.5),                        # under the pier, the shaft
             (-372.8, 418.0), (-362.2, 426.5),                                         # the gears
             (-362.5, 433.5), (-349.5, 441.5), (-338.0, 442.5),                        # the hall (the champions' gaps, 11-28)
             (-320.0, 456.6), (-334.0, 456.6), (-347.0, 456.6),                        # the gear's line (on the back wall)
             (-364.8, 457.6), (-356.0, 465.2), (-345.5, 465.2),                        # counterweight, serpent
             (-335.5, 471.0), (-327.0, 471.5), (-311.0, 482.4)):                       # blocks, altar, exit
    torch(x, y)
# The chain's shaft (notes 212, 213, the scene review): a big light in front of the play plane (-311, 447.4, z 1.6, energy 1.6)
# burnt the alcove's painted courses into a flat banded yellow; now the shaft's own torch lights it, close to the wall, a
# lamp's circle of light on matte stone (the house's look) and dark beyond it.
A.light(-309.8, 451.5, color=GOLD, rng=4.5, energy=1.1, z=-1.7, flicker=True)
for _dx in (-4.05, 3.95):                                                                # the First Top Dog's jade eyes
    A.light(a5_dress.DOG[0] + _dx, a5_dress.DOG[1] + 14.4, color="#7CF0C8", rng=5.0, energy=1.4, flicker=False,
            pulse={"per": 7.0, "lo": 0.55, "hi": 1.0, "ph": 0.0 if _dx < 0 else 0.8})   # (dimming and brightening slowly: E6, 12-09)
# (the altar's fire sits in the altar's bowl now, and the sacrifice stone's bowl burns too: placed
# with the dress below)
for x, y in ((-320.0, 442.0), (-303.0, 483.2), (-297.1, 483.2)):
    A.light(x, y, color="#FF7A30", rng=6.0, energy=1.2, flicker=True)                   # the censers' coals (one censer in the hall now: note 50)
A.light(-300.0, 476.0, color="#FFB050", rng=14.0, energy=1.0, z=2.5, flicker=True)     # the well's throat, lit: see the drop
A.light(-302.0, 372.0, color="#FFB050", rng=12.0, energy=1.0, z=2.5, flicker=True)     # the arrival
# ---- air
A.effect("dust", (-357, 366, -309, 450), density=0.35)
A.effect("embers", (-328, 438, -312, 450), density=0.5)
A.effect("embers", (-306, 478, -294, 494), density=0.7)
# ---- the never-built rows (a5_dress item 9, NEVER_BUILT_SORTED_1209 a5; 12-09)
# 5.0: the frog croaks now and then while you are within a screen of him (E7)
A.sound("frog_croak", (-367.9, 456.0), "every", per=7.0, ph=2.0, reach=10.0, db=-12.0)
# 5.5: grit sifting from El Alto's shoulders, behind the climb
A.effect("dust", (-345.6, 431.0, -342.4, 434.8), density=0.18, speed=0.4, z=-2.0)
# 5.9: the drum skin throws a little dust on each stroke, the most on the first of the bar (the mallet strikes 0.08 s into each count)
for _k in range(4):
    A.jet((-341.62, 463.0), kind="dust", per=5.0, on=0.12, ph=round(0.08 + COUNT * _k, 3), dir=(0.0, 1.0),
          scale=0.5 if _k == 0 else 0.28, sound=None, z=-1.6)
# 5.10: a rush of air as each arm goes past the bottom (6.4 rpm, four arms: one every 2.344 s, the first at 1.17 s)
A.jet((-318.0, 470.0), kind="none", per=2.344, on=0.3, ph=0.95, dir=(1.0, 0.0), sound="bellows_whoosh", db=-14.0)
# 5.11: both great censers' smoke trails, and the forge's red glow from below on the east lip (a6's door)
for _cid in ("sacrifice1", "sacrifice2"):
    A.emit(_cid, "always", (0.0, -9.8), burst="smoke", scale=0.6, turn=True, rate=5.0, life=3.0, z=-0.3, near=25.0)
A.light(-294.2, 476.8, color="#FF3A20", rng=6.0, energy=0.8, z=0.6, flicker=True)
A.effect("drips", (-313, 444, -311.8, 450), density=0.4)
# (a5_dress item 9, the ones the effect kinds can show)
A.effect("spores", (-312.0, 366.0, -305.0, 372.0), density=0.4, speed=0.5, tone="#E6EFC4")  # the garden's spores drifting in at the door (5.1)
A.effect("dust", (-372.0, 399.6, -366.5, 412.0), density=0.3, speed=0.5)                  # grit trickling down the throat (5.3)
A.effect("drips", (-365.0, 412.5, -364.2, 414.0), density=0.8, tone="#2A2420")            # grease off the lowest wheel (5.4)
# (The drip off each rattle (5.8) is gone: note 253, Parker 12-05, "make them not drip": dry carved stone in a dry room.)
# ---- cameras for the rest (the flings have their own above)
A.cam((-374.5, 396, -366.5, 412), half_h=6.5)                # the pistons
A.cam((-374.5, 412, -360, 434), half_h=7.5)                  # the gears
A.cam((-312.8, 443, -309, 450.5), half_h=5.5, bias=(-2.0, 2.7))  # the balcony and the chain's foot: the gear's lowest teeth over the chain (the reviewer, w11; note 179: you 21% up, not 13%: 8.6 m shown over you, the gear's disc still in frame from the balcony)
A.cam((-312.8, 450.5, -309, 457), half_h=5.5, bias=(-2.5, 1.5))  # up the chain: the gear beside you

# ================================================================ the dress (the modelling run's)
a5_dress.dress(A)
# The First Top Dog's jade eyes follow you (note 209, Parker 11-28: "make his little eye rock parts follow you and look at
# you while you move around"): each slides in its socket toward you and turns to look, a slow stone stare; its light goes with it.
for _dx in (-4.05, 3.95):
    # (note 209 r2: across the whole socket, 4 x 2.4 m: the stone 1.6x (1.12 m) slides 1.4 m across and 0.6 m up or down, so
    # at its full slide its edge is 0.04 m inside the dark either way)
    A.look_at_climber("templo_jade_eye", (round(a5_dress.DOG[0] + _dx, 2), round(a5_dress.DOG[1] + a5_dress.EYE_FOOT, 2)),
                      slide_x=1.4, slide_y=0.6, turn=0.7, scale=1.6)
for x, y in a5_dress.ALTAR_LIGHTS:  # the altar's bowl and the sacrifice stone's bowl
    A.light(x, y, color="#FF9040", rng=5.0, energy=1.0, flicker=True)
for x, y in a5_dress.FROG_LAMPS:  # the frog's two small lamps
    A.light(x, y, color="#FFB860", rng=3.0, energy=0.6, flicker=True)
# (The scale and its pans went with the counterweight: the gear runs where they hung.) The drummer's mallet arm lifts
# before each count of the blocks' bar and strikes the drum on it, hardest on the first (note 216).
A.follow("templo_mallet_arm", a5_dress.MALLET, None, "mallet", period=5.0, count=COUNT, lift=1.0)   # (the drummer's arm, note 216)
# THE RATTLES WARN (note 256, E18, 12-09): each shakes and rattles as the vertebra under it rises, so the crush reads.
for _fx, _v in zip(FANGS, ("vertebra2", "vertebra5", "vertebra8")):
    A.follow("templo_fang", (_fx, 463.5), _v, "rattle", amp=0.04)

# The engine's `cycle` clock reads t + phase (a phase ADVANCES a mover). This file was
# written with phase meaning "starts p seconds late", so turn each one round here.
for _m in A.movers:
    _mo = _m["motion"]
    if _mo["type"] == "cycle" and _mo.get("phase", 0.0):
        _total = _mo.get("t_out", 0.5) + _mo.get("hold_out", 1.0) + _mo.get("t_in", 0.5) + _mo.get("hold_in", 1.0)
        _mo["phase"] = round((_total - _mo["phase"]) % _total, 3)

# THE INSIDE'S OWN DARK (the Director, 11-14): the mountain's body card is cut away over this biome
# (st.py BODY_WINDOWS); behind the far wall a backstop in this biome's darkest tone, so no gap shows
# the body's grey-tan, or the sky.
A.card([(-440, 344), (-305, 344), (-305, 500), (-440, 500)], z=-11.6, tone="back3", edge=False)   # (west and down with the lower hall, 11-27; up to 500 over the well room's top, note 221's frame)

if __name__ == "__main__":
    A.save()

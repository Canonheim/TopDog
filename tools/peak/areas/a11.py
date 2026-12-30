"""
A11 LA CUMBRE v3: THE SLIM SUMMIT, the champions' stadium reached by a dead gondola line. The game's ending.
  python tools/peak/areas/a11.py

THE BLOCK-OUT TO PLAY (Parker 12-07: "get that in game, the art pass can wait until we get there though"). The layout is
the drawing agreed on 11-28, docs/peak/playtest/design/summit_gym/SUMMIT_SLIM.png (tools/peak/summit_slim.py and
make_summit_gym_layout.py hold its geometry; the gym and the tower are drawn there 34 m west of where they stand here).
THE ART (12-16): every wall, floor and prop wears a model of the kit, placed by a11_dress.py; docs/peak/quality/cumbre/RESUME.md. The v2 summit (the tea house,
the hung arches, the prayer wheels, the terraces, the library, the bell tower) is gone; its file is in git (1e0235b9).

THE ONE RULE OUTSIDE, as before: the mountain is one slick skin. A miss outside slides down the east face, off the prow
and into the weather balloon's rope on the storm ridge (a10). The gym stands on stilts over the face, so a fall through
its broken bay, off the turnstiles or off the bridge lands on the open face and slides.

Bottom to top:
  11.1 La Estacion de la Cumbre: in at the gate onto the gondola station's platform; the dead cabins; THE BREAKER
  11.2 La Sala de Maquinas: the breaker runs the steel door up and the light holds LIGHT_S seconds. No floor: the
       machines hang over the void. The bull wheel, the gear train, the counterweights, the gallery, the service
       trolley to the way out, the maintenance hallway. Fall into the void, or still be in the room when the door
       drops: the dark takes you and spits you out of the door onto the platform.
  11.3 El Letrero Caido: out of the passengers' door onto the lift's middle landing; three letters of the stadium's
       fallen sign still on their chains (the hung arches' places and flings)
  11.4 Los Torniquetes: the long fling, 14 m east off the last letter, to the first of three turnstiles hung askew in
       the wreck of the entrance ramp; each turns and throws you to the next; the last to the ticket booth's ladder
  11.5 El Gimnasio de los Campeones: on stilts out over the east face; floor 1 the weights (the bar over the broken
       bay, the climbing rope), floor 2 the heavy bags, floor 3 the practice ring that launches you to the fixed rings,
       the hanging ladder up through the hatch
  11.6 El Estadio: out of the fighters' tunnel, over the ring, out of the west gate
  11.7 El Puente Roto: along the bridge's stub, fling 20 m west and 2.7 m down to the half hanging from the tower's door
  11.8 La Torre de los Trofeos: up the shaft niche to niche while trophies fall down its middle
  11.9 El Palco del Anunciador: the ring bell (ring it by hand); the balcony; the ladder to the roof
  11.10 Top Dog: the winners' stand on the tower's roof, the belt on first place
  After the belt: the cable from the stand's west rail down into the frogs' hot spring and their slide (st.py carries
  it down: FROG_SLIDE). A ride, not a fall.
"""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from peaklib import Area, box_pts, ngon

A = Area("a11", "summit")

STEP = {"type": "crumble", "t": 3.0, "respawn": 12.0}  # the rotten boards (v1's convention)
GHOST_BACK = (-1.15, -0.75)  # a drawn-only piece standing behind the climber (a stilt, a chain, a bracket)
GHOST_FAR = (-1.6, -1.3)     # further back (the lift, the cabins, the stands' masts)
LIGHT_S = 60.0               # how long the machine room's light holds after the breaker (note 275: 60 s)


def rot(pts, cx, cy, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(round(cx + (x - cx) * c - (y - cy) * s, 3), round(cy + (x - cx) * s + (y - cy) * c, 3)) for x, y in pts]


def landed(skin):
    kit = os.path.join(os.path.dirname(os.path.abspath(__file__)), *[".."] * 4, "Top Dog Kit", "models")
    return bool(skin) and os.path.exists(os.path.join(kit, skin + ".glb"))


def ghost(pts, kind="wood", z=GHOST_BACK, skin=None):
    """Drawn only: the block-out's stand-in for a piece behind the climb. skin: the art pass's model that takes its place
    (12-16: every ghost has one, placed by a11_dress); once that has landed there is nothing to write at all."""
    if landed(skin):
        return
    A.solid(pts, kind, ghost=True, z=z, skin=skin)


def ghost_line(p0, p1, t=0.12, kind="iron", z=GHOST_BACK, skin=None):
    if not landed(skin):
        A.beam(p0, p1, t=t, kind=kind, ghost=True, z=z, skin=skin)


def floor(x0, x1, y, t=0.5, kind="wood", skin=None):
    """A floor whose underside can't be held (note 283): a thin held top over a slick belly."""
    A.ledge(x0, x1, y, kind, t=0.15, skin=skin)
    A.solid(box_pts((x0 + x1) / 2, y - 0.15 - (t - 0.15) / 2, x1 - x0, t - 0.15), "wet", skin=skin)


def boards(x0, x1, y, n):
    """A run of breakable boards (note 280): each goes 3 s after something lands on it, back in 12 s."""
    for k in range(n):
        A.ledge(round(x0 + (x1 - x0) * k / n, 2), round(x0 + (x1 - x0) * (k + 1) / n, 2), y, "plank", t=0.35, hold=STEP)


# ================================================================ the mountain: one slick skin (the slim one)
FACE0 = [(-330.0, 968.6), (-338.0, 974.5), (-346.0, 981.0), (-354.0, 988.5), (-361.0, 996.5), (-367.0, 1005.0), (-372.0, 1008.5)]
# (note 287: the face's top corner 2.5 m under the gym's west end, so a slider off the saddle goes on under the hall)
# (12-16, the art pass: the face broken into leaning planes a few metres long, every one still running downhill east; FACE0,
# the block-out's line, is what the letters and the stilts are measured from, so nothing held moved)
FACE = [(-330.0, 968.6), (-332.7, 970.9), (-335.2, 972.2), (-338.0, 974.5), (-341.1, 977.4), (-343.4, 978.8), (-346.0, 981.0),
        (-349.4, 984.8), (-351.7, 986.1), (-354.0, 988.5), (-357.1, 992.4), (-359.2, 994.1), (-361.0, 996.5),
        (-363.6, 1000.7), (-365.5, 1002.6), (-367.0, 1005.0), (-369.6, 1007.1), (-372.0, 1008.5)]
TOP = [(-376.5, 1010.9), (-386.0, 1015.5), (-400.8, 1021.4), (-411.2, 1021.6),   # the saddle up to the tower's foot
       (-421.7, 1019.2), (-424.3, 1019.2),                     # the frogs' hole between its lips
       (-428.4, 1020.9), (-431.2, 1022.6), (-434.0, 1023.0), (-436.5, 1021.0), (-438.3, 1017.5), (-441.6, 1014.2),
       (-444.0, 1010.0), (-454.0, 986.0), (-456.4, 980.4), (-459.7, 970.4),        # the west crown and flank
       (-462.0, 962.0), (-464.0, 957.0), (-460.0, 957.0)]      # its last lip, into the frogs' slide (st.py)
BOTTOM = 962.05  # the mass's underside, a hair over a10's mass top (962)
MASS = FACE + TOP + [(-460.0, BOTTOM), (-330.0, BOTTOM)]


def face_x(y):
    """The east face's x at height y."""
    pts = FACE0 + [(-386.0, 1015.5), (-400.8, 1021.4)]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        if y0 <= y <= y1:
            return x0 + (x1 - x0) * (y - y0) / (y1 - y0)
    return pts[-1][0]


def face_y(x):
    """The east face's height under x."""
    pts = FACE0 + [(-386.0, 1015.5), (-400.8, 1021.4)]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        if x1 <= x <= x0:
            return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
    return pts[-1][1]


AIR = []


def air_box(x0, y0, x1, y1):
    AIR.append(("box", (x0, y0, x1, y1)))


def air_line(pts, half):
    AIR.append(("line", (pts, half)))


def air_poly(pts):
    AIR.append(("poly", pts))


# ================================================================ 11.1 La Estacion de la Cumbre
# In at the gate under the prow (a10's last ledge, x -340 .. -332, top 964) onto the station's platform. The passengers'
# hall behind the gate: one cabin still in the bay, one on its side, the big lift's car dead at the bottom of its shaft.
# The wall of rock at x -364 .. -360 shuts off the machine room; its steel door; THE BREAKER on the platform by it.
FLOOR = 964.0
air_box(-340.0, 961.5, -328.0, 968.2)   # the alcove: the prow's underside at 968.2
air_box(-360.0, 963.0, -339.5, 971.0)   # the passengers' hall
air_box(-364.0, 963.0, -360.0, 967.2)   # the doorway through the wall
A.ledge(-367.5, -340.0, FLOOR, "stone", t=1.0, skin="cumbre_station_platform")  # the platform, one floor with a10's ledge (a ledge of it inside the door)
ghost(box_pts(-341.2, 967.0, 0.5, 6.0), "stone", skin="cumbre_station_gate")       # the gate's jamb
ghost(box_pts(-338.0, 967.9, 6.0, 0.6), "stone", skin="cumbre_station_gate")       # and its lintel under the prow
# (the dead cabins, the haul cable and the lift's crooked car are a11_dress's: kit cars and the hall's own model)
# THE BREAKER and THE DOOR (notes 273, 274): draw the breaker over to the LEFT and the double door swings open towards
# you, one leaf to the front of the play space, one to the back; LIGHT_S s after it got there (the motion's "timer":
# peak_things) it bangs shut, and the breaker springs back to the right. What blocks the doorway is a hidden slab that
# runs up into the rock as the leaves open; the leaves are drawn only (how "hinge"), so they never hit anyone.
m_door = A.mover("puerta", (-360.5, 965.6), [(box_pts(0.0, 0.0, 0.5, 3.2), "iron")],
                 {"type": "path", "pts": [[-360.5, 965.6], [-360.5, 968.9]], "speed": 4.0, "mode": "once", "trigger": "lever",
                  "reset": LIGHT_S, "timer": True})
m_door["hidden"] = True
for side in (1, -1):  # the leaves, placed OPEN (standing face-on over the platform), each a frame round its window
    A.deco("cumbre_door_leaf", -359.4, FLOOR, z=round(1.17 * side, 2), size=(1.2, 3.2, 0.06), tone="#C9CED6")   # (one model a leaf: its zero its foot's middle)
    A.decos[-1]["follow"] = {"mover": "puerta", "how": "hinge", "r": 0.5, "hx": -360.0, "hz": round(1.2 * side, 2), "deg": 90.0 * side}
A.lever("breaker", (-357.4, FLOOR), "puerta", length=1.3, rest=-12.0, pull=12.0, grip=0.4, z=-0.45)
A.light(-350.0, 968.5, color="#FFC070", rng=8.0, energy=1.2, z=0.8, flicker=True)
A.dark((-360.0, 963.0, -340.5, 971.0), level=0.3)
A.challenge("11.1", "La Estación de la Cumbre", (-351.5, FLOOR), 1, "X", moves=[
    ["reach", [-336.0, FLOOR], [-337.8, FLOOR]], ["reach", [-337.8, FLOOR], [-339.6, FLOOR]],
] + [["reach", [-339.6 - 1.8 * k, FLOOR], [-341.4 - 1.8 * k, FLOOR]] for k in range(10)])
A.cam((-342.0, 962.0, -328.0, 970.0), half_h=5.5, bias=(-2.0, 1.0))   # the gate
A.cam((-364.0, 962.0, -342.0, 971.0), half_h=5.5, bias=(-2.0, 0.8))   # the platform, the cabins, the breaker and the door

# ================================================================ 11.2 La Sala de Maquinas
# A RACE AGAINST THE LIGHT over THE VOID: the room has no floor. While the door is down the room is black and anyone
# in it is spat out of the door (the pipe, "while" the door is home); falling into the void spits you out the same.
ROOM = (-407.0, 964.0, -364.0, 982.4)
air_box(-407.0, 961.0, -364.0, 982.4)    # the room, open below into the void (the mass ends at 962)
TO = [-355.6, 965.4]                     # where the dark spits you: on the platform past the breaker
RESETS = ["puerta", "salida", "carrito"]  # (note 272: whoever is spat out leaves the room as they found it)
A.zones.append({"type": "pipe", "rect": [ROOM[0], ROOM[1], ROOM[2], ROOM[3]], "to": TO, "vel": [2.8, 1.6], "look": "void",
                "jaw": False, "while": {"mover": "puerta", "home": True}, "resets": RESETS})
A.zones.append({"type": "pipe", "rect": [-364.0, 963.5, -360.8, 967.2], "to": TO, "vel": [2.8, 1.6], "look": "void",
                "jaw": False, "while": {"mover": "puerta", "home": True}, "resets": RESETS})   # (behind the door only: note 271)
A.zones.append({"type": "pipe", "rect": [-407.0, 940.0, -367.5, 957.0], "to": TO, "vel": [2.8, 1.6], "look": "void",
                "jaw": False, "resets": RESETS})                              # THE VOID: always, 7 m down (note 272)
A.dark((ROOM[0], ROOM[1], ROOM[2], ROOM[3]), level=0.92)
A.zones[-1]["while"] = {"mover": "puerta", "home": True}                      # black while the door is down
A.dark((ROOM[0], ROOM[1], ROOM[2], ROOM[3]), level=0.15)                      # and dimly lit while it is up
A.dark((-407.0, 940.0, -367.5, 964.0), level=0.9)                             # the void, always black
A.ride((-408.0, 938.0, -366.0, 964.0))                                        # (the void is not a fall: it spits you out)
A.card([(-407.0, 940.0), (-367.5, 940.0), (-367.5, 962.1), (-407.0, 962.1)], z=-4.3, tone="#07050A", edge=False)
# THE BLACK VEIL (note 276): the room is black from outside while the door is shut; it blinks out as the door opens
A.deco("cumbre_room_veil", -385.5, 961.0, z=1.26, size=(43.0, 21.4, 0.04), tone="#050307")   # (its foot at 961; z 1.26 since 12-16: the station floor's held lip stood in front of it)
A.decos[-1]["follow"] = {"mover": "puerta", "how": "veil", "r": 0.5}
for lx in (-400.5, -389.5, -378.5, -368.5):  # the lamps under the roof
    A.light(lx, 979.5, color="#FFE9A8", rng=9.0, energy=1.3, z=0.6, flicker=True)
    ghost(box_pts(lx, 981.6, 1.2, 0.5), "iron", z=GHOST_FAR, skin="cumbre_machine_back")
# the bull wheel on its pier up out of the void
HUB = (-372.5, 969.7)
A.wheel("rueda_toro", HUB, 4.0, 3.0, spokes=6, kind="iron", rim=0.32, spoke_t=0.32, hub=0.7, solid=True, model="cumbre_bull_wheel")  # (note 277: a solid disc)
ghost([(HUB[0] - 1.5, 962.2), (HUB[0] + 1.5, 962.2), (HUB[0] + 0.3, HUB[1]), (HUB[0] - 0.3, HUB[1])], "iron", z=GHOST_FAR, skin="cumbre_bull_pier")
# the gear train: three wheels in mesh, each turning against the last (rims for the block-out; teeth with the art)
# (note 278: a 0.35 m nip between each pair of rims, narrower than a body, so whoever is carried into it is squeezed
# through, knocked out and dropped into the void; note 277: each a solid disc)
GEARS = [((-381.4, 969.6), 2.2, 6.0), ((-385.93, 970.65), 1.8, -7.33), ((-390.67, 971.69), 2.4, 5.5)]
for k, (c, r, rpm) in enumerate(GEARS):
    A.wheel("engranaje_%d" % (k + 1), c, r, rpm, spokes=5, kind="iron", rim=0.3, spoke_t=0.28, hub=0.45, solid=True,
            model="cumbre_gear_%d" % (k + 1))
    ghost([(c[0] - 0.5, c[1]), (c[0] + 0.5, c[1]), (c[0] + 1.1, 981.9), (c[0] - 1.1, 981.9)], "iron", z=GHOST_FAR, skin="cumbre_gear_hanger")  # its bracket
# the two counterweights in their pit, one coming down as the other goes up
for k, (x, y, d) in enumerate(((-395.2, 974.6, -1.0), (-400.4, 967.0, 1.0))):
    A.mover("contrapeso_%d" % (k + 1), (x, y), [(box_pts(0.0, 0.0, 2.4, 3.0), "iron")],
            A.cycle((0.0, 7.6 * d), t_out=3.2, hold_out=1.2, t_in=3.2, hold_in=1.2), model="cumbre_counterweight")
    for dx in (-0.7, 0.7):
        ghost_line((x + dx, min(y, y + 7.6 * d) + 1.5), (x + dx, 981.4), t=0.06, z=GHOST_FAR, skin="cumbre_counterweight")
# the service gallery in the west; the trolley on its rail under the roof, east to the way out
A.ledge(-407.0, -402.4, 978.6, "plank", t=0.4)
ghost_line((-406.6, 981.95), (-362.6, 981.95), t=0.14, z=GHOST_FAR, skin="cumbre_machine_back")
TROLLEY = (-404.35, 981.35)
A.mover("carrito", TROLLEY, [(box_pts(0.0, -1.15, 0.9, 0.12), "iron"), (box_pts(0.0, -0.6, 0.1, 1.1), "iron"),
                             (box_pts(0.0, 0.0, 1.3, 0.5), "paint")],
        {"type": "path", "pts": [list(TROLLEY), [-366.2, TROLLEY[1]]], "speed": 8.0, "mode": "once", "trigger": "grab",
         "reset": 6.0, "slam": {"v": 0.75, "up": 1.2, "kick": 0.3, "cap": 10.0}},
        model="cumbre_trolley")   # (note 279: fast, and it throws you east)
A.rolls_home("carrito", speed=3.0)
# THE WAY OUT (note 279): the trolley throws you onto a SLICK stretch that slides you out of the room, through the exit
# door (open while the light is on); past the door it slams behind you and the room goes dark and resets. While you
# are on the slick stretch the light waits for you (a "hold" zone on the door's timer).
air_box(-364.0, 979.7, -347.8, 982.4)
EXIT_X = -361.0
A.solid([(-364.0, 979.7), (EXIT_X, 979.65), (EXIT_X, 980.25), (-364.0, 980.35)], "wet", z=(-1.1, 1.1), skin="cumbre_service_floor")   # the slick stretch (a hair downhill east)
A.ledge(EXIT_X, -347.8, 980.3, "stone", t=0.6, skin="cumbre_service_floor")                                      # the hallway, held, past the exit door
A.mover("salida", (EXIT_X + 0.25, 981.35), [(box_pts(0.0, 0.0, 0.4, 2.1), "iron")],
        {"type": "path", "pts": [[EXIT_X + 0.25, 981.35], [EXIT_X + 0.25, 979.1]], "speed": 4.0, "mode": "mirror", "of": "puerta"}, model="cumbre_exit_door")
# (it stands across the hallway while the room is dark, and sinks into the floor as the station door opens)
A.zones.append({"type": "hold", "rect": [-364.0, 979.6, EXIT_X + 0.6, 982.4], "mover": "puerta"})
A.zones.append({"type": "cross", "rect": [EXIT_X + 0.7, 979.6, EXIT_X + 3.0, 982.4], "resets": RESETS, "at": [EXIT_X + 0.25, 980.6]})
for vx in (-360.6, -353.4):
    ghost(ngon(vx, 981.8, 0.33, 10), "paint", z=(-1.55, -1.25), skin="cumbre_service_back")           # a valve wheel on its pipes
ghost_line((-364.0, 982.0), (-349.2, 982.0), t=0.18, kind="iron", z=GHOST_FAR, skin="cumbre_service_back")
A.light(-356.0, 981.5, color="#FFC070", rng=6.0, energy=0.9, z=0.6, flicker=True)
GEAR_TOP = lambda k: [GEARS[k][0][0], GEARS[k][0][1] + GEARS[k][1]]
A.challenge("11.2", "La Sala de Máquinas", (-359.5, FLOOR), 4, "X", moves=[
    ["reach", [-358.0, FLOOR], [-359.6, FLOOR]], ["reach", [-359.6, FLOOR], [-361.4, FLOOR]],
    ["reach", [-361.4, FLOOR], [-363.2, FLOOR]], ["reach", [-363.2, FLOOR], [-365.0, FLOOR]],
    ["reach", [-365.0, FLOOR], [-366.8, FLOOR]],
    ["fling", [-367.2, FLOOR], [HUB[0] + 2.9, HUB[1] - 2.9], "F2"],                  # onto the bull wheel's rim
    ["fling", [HUB[0] - 2.9, HUB[1] + 2.9], GEAR_TOP(0), "F3"],                      # over it, to the first gear
    ["fling", GEAR_TOP(0), [GEARS[1][0][0], GEARS[1][0][1] - GEARS[1][1]], "F2"],    # under the second
    ["fling", [GEARS[1][0][0], GEARS[1][0][1] - GEARS[1][1]], GEAR_TOP(2), "F3"],    # over the third
    ["fling", GEAR_TOP(2), [-395.2, 976.1], "F3"],                                   # the first counterweight
    ["fling", [-395.2, 976.1], [-400.4, 975.6], "F3"],                               # the second, up
    ["fling", [-400.4, 975.6], [-403.6, 978.6], "F2"],                               # the gallery
    ["reach", [-403.6, 978.6], [TROLLEY[0], TROLLEY[1] - 1.15]],                     # the trolley's handle: it runs east
    ["fling", [-366.2, TROLLEY[1] - 1.15], [-362.6, 980.3], "F2"],                   # thrown onto the slick stretch
] + [["reach", [-362.6 + 1.8 * k, 980.3], [-360.8 + 1.8 * k, 980.3]] for k in range(8)])
A.cam((-407.0, 962.0, -385.0, 983.0), half_h=10.5, bias=(0.0, 0.0))   # the west half: the gears, the weights, the gallery
A.cam((-385.0, 962.0, -364.0, 983.0), half_h=10.5, bias=(0.0, 0.0))   # the east half: the door, the bull wheel
A.cam((-364.0, 979.0, -347.8, 983.0), half_h=5.5, bias=(0.0, 0.5))    # the maintenance hallway

# ================================================================ 11.3 El Letrero Caido
# Out of the passengers' door onto the lift's middle landing, a real deck out over the face. Three letters of the
# stadium's fallen sign still hang on their chains from its beam (the hung arches' places and flings), 4 m and more off
# the face: a miss drops onto the face, not onto a letter, and slides on down. Two more letters lie on the face.
air_poly([(-349.0, 980.3), (-347.8, 980.3), (-343.0, 978.55), (-343.0, 982.4), (-349.0, 982.4)])   # the door
A.ledge(-347.6, -339.6, 980.3, "plank", t=0.35, z=(-1.1, 1.1), skin="cumbre_lift_landing")                  # the landing's deck
ghost(box_pts(-347.9, 982.2, 1.4, 0.4), "stone", skin="cumbre_lift_landing")                 # the door's lintel and jamb
ghost(box_pts(-348.75, 981.25, 0.3, 1.9), "stone", skin="cumbre_lift_landing")
for rx in (-339.75, -342.4):                                     # the landing's rail
    ghost(box_pts(rx, 980.9, 0.1, 1.2), "iron", skin="cumbre_lift_landing")
ghost_line((-342.4, 981.5), (-339.75, 981.5), t=0.08, skin="cumbre_lift_landing")
for x in (-345.0, -339.8):                                       # the lift's guide rails, up past the landing (dead)
    ghost_line((x, 980.3), (x, 1011.6), t=0.14, kind="iron", z=GHOST_FAR, skin="cumbre_lift_shaft")
LETTERS = []
LETTER_TILT = (-7.0, 9.0, -5.0)
for y, dx, tilt, who in ((984.3, 4.9, -7.0, "e"), (987.8, 4.0, 9.0, "s"), (991.2, 4.4, -5.0, "t")):
    x = round(face_x(y) + dx, 2)
    LETTERS.append((x, y))
    A.solid(rot(box_pts(x, y - 0.75, 1.7, 1.5), x, y - 0.75, tilt), "paint", skin="cumbre_letter_" + who)   # the letter (E, S, T)
    for ddx in (-0.6, 0.6):
        ghost(box_pts(x + ddx, y + 1.2, 0.1, 2.4), "iron", z=(-0.4, -0.25), skin="cumbre_sign_beam")      # its chains up to the beam
_b0 = (LETTERS[0][0] + 1.2, LETTERS[0][1] + 2.4)
_b1 = (LETTERS[2][0], LETTERS[2][1] + 2.4)
_k = (_b1[1] - _b0[1]) / (_b1[0] - _b0[0])
_bx = _b1[0] - 4.4   # (12-16: the block-out ran it on up to the tower; it ends on its own raking legs, planted on the face)
_be = (_bx, _b0[1] + _k * (_bx - _b0[0]))
ghost_line(_b0, _be, t=0.4, kind="wood", z=(GHOST_BACK[0], GHOST_BACK[1] - 0.02), skin="cumbre_sign_beam")  # the sign's beam
for x, y, tilt in ((-355.2, 990.3, 64.0), (-358.3, 993.9, -38.0)):  # two letters lying on the face (A, D)
    ghost(rot(box_pts(x, y, 1.7, 1.5), x, y, tilt), "paint", z=(-1.4, -1.1), skin="cumbre_letter_a")
DECK_END = (-341.0, 980.3)
A.challenge("11.3", "El Letrero Caído", (-350.0, 980.3), 3, "X", moves=[
    ["reach", [-347.4, 980.3], [-345.6, 980.3]], ["reach", [-345.6, 980.3], [-343.8, 980.3]],
    ["reach", [-343.8, 980.3], [-342.0, 980.3]],
    ["fling", [-342.0, 980.3], list(LETTERS[0]), "F3"],
    ["fling", list(LETTERS[0]), list(LETTERS[1]), "F3"],
    ["fling", list(LETTERS[1]), list(LETTERS[2]), "F3"],
])
A.cam((-358.0, 978.0, -338.0, 995.0), half_h=8.0, bias=(1.5, 1.0))

# ================================================================ 11.4 Los Torniquetes
# THE LONG FLING (14 m east off the last letter) to the first of three turnstiles, each hung askew on its piece of the
# fallen entrance ramp, still turning: a hand on an arm is carried up and thrown on. East, west, east; the last throws
# you to the ladder hanging from what is left of the landing at the gym's east door, by the ticket booth.
TURN = [(-337.3, 989.0, -17.0, 1), (-344.5, 995.6, 13.0, -1), (-337.3, 1003.4, -8.0, 1)]
SLABS = []
for k, (hx, hy, tilt, turn) in enumerate(TURN):
    A.wheel("torniquete_%d" % (k + 1), (hx, hy), 1.6, 9.0 * turn, spokes=4, kind="iron", rim=0.0, spoke_t=0.2, hub=0.36,
            phase=round(k * 0.29, 2), model="cumbre_turnstile")
    slab = rot(box_pts(hx, hy - 2.3, 4.6, 0.36), hx, hy, tilt)
    A.solid(slab, "plank", skin="cumbre_ramp_slab")                                                       # its piece of the ramp's deck
    ghost(rot(box_pts(hx, hy - 1.15, 0.34, 2.0), hx, hy, tilt), "iron", skin="cumbre_ramp_slab")         # its post
    ends = rot([(hx - 2.1, hy - 2.12), (hx + 2.1, hy - 2.12)], hx, hy, tilt)
    SLABS.append(ends)
LANDING = 1012.0
UNDER_GYM = 1011.2
for (x0, y0), (x1, y1) in ((SLABS[2][0], (-339.4, LANDING - 0.4)), (SLABS[2][1], (-335.6, LANDING - 0.4)),
                           (SLABS[1][0], (-346.6, UNDER_GYM)), (SLABS[1][1], (-344.7, UNDER_GYM)),
                           (SLABS[0][0], (SLABS[2][0][0] + 0.4, SLABS[2][0][1])), (SLABS[0][1], (SLABS[2][1][0] - 0.3, SLABS[2][1][1]))):
    ghost_line((x0, y0), (x1, y1), t=0.07, z=(-0.4, -0.25), skin="cumbre_ramp_slab")                     # the chains they hang on
# LA TAQUILLA: the ticket booth on what is left of the landing; the frog who sold the tickets; the hanging ladder
boards(-344.5, -339.4, LANDING, 3)                                 # (note 280: breakable, all but the booth's own end)
A.ledge(-339.4, -335.2, LANDING, "plank", t=0.4)
A.box(-337.7, LANDING + 1.35, 3.0, 2.7, "paint", skin="cumbre_ticket_booth")
RUNGS_T = [1007.6, 1008.4, 1009.2, 1010.0, 1010.8]
A.ladder(-341.2, RUNGS_T, w=0.7, kind="wood", skin="cumbre_ladder_booth")
A.challenge("11.4", "Los Torniquetes", list(LETTERS[2]), 3, "X", moves=[
    ["fling", list(LETTERS[2]), [TURN[0][0] - 1.1, TURN[0][1] + 0.4], "F4"],          # THE LONG FLING: 14 m east
    ["fling", [TURN[0][0] - 1.06, TURN[0][1] + 1.06], [TURN[1][0] + 1.06, TURN[1][1] - 1.06], "F3"],
    ["fling", [TURN[1][0] + 1.06, TURN[1][1] + 1.06], [TURN[2][0] - 1.06, TURN[2][1] - 1.06], "F3"],
    ["fling", [TURN[2][0] - 1.06, TURN[2][1] + 1.06], [-341.2, RUNGS_T[0]], "F2"],
] + [["reach", [-341.2, a], [-341.2, b]] for a, b in zip(RUNGS_T, RUNGS_T[1:])]
  + [["reach", [-341.2, RUNGS_T[-1]], [-341.8, LANDING]]])
A.cam((-350.0, 986.0, -332.0, 1000.0), half_h=8.0, bias=(0.0, 1.0))
A.cam((-350.0, 1000.0, -332.0, 1014.0), half_h=8.0, bias=(0.0, 1.0))

# ================================================================ 11.5 El Gimnasio de los Campeones
# A hall on wooden stilts over the east face: three floors left of four, one broken bay through them all (a fall goes
# through every floor onto the face), the rotten boards beside the bay go 3 s after you land. Its walls are slick.
GX0, GX1 = -371.0, -344.5
PIT = (-360.0, -356.0)
F1, F2, F3 = 1012.0, 1017.0, 1022.0
ROOF = 1032.0
A.solid([(GX0 - 1.2, 1011.2), (GX0, 1011.2), (GX0, ROOF - 0.6), (GX0 - 1.2, ROOF - 0.6)], "wet", skin="cumbre_gym_wall_w")       # the west wall
A.solid([(GX1, 1014.6), (GX1 + 1.2, 1014.6), (GX1 + 1.2, ROOF - 0.6), (GX1, ROOF - 0.6)], "wet", skin="cumbre_gym_wall_e")       # the east wall, over its door
# floor 1: held west of the bay, breakable from the bay east to the door and out across the landing (note 280)
A.ledge(GX0, PIT[0] - 2.0, F1, "wood", t=0.5)
A.ledge(PIT[0] - 2.0, PIT[0], F1, "plank", t=0.35, hold=STEP)
boards(PIT[1], GX1, F1, 6)
# floor 2 is gone from the play space (notes 281, 282): only its snapped ends in the walls, drawn behind
for x0, x1 in ((GX0, GX0 + 1.6), (GX1 - 1.4, GX1)):
    ghost([(x0, F2 - 0.4), (x1, F2 - 0.4), (x1 + (0.4 if x0 == GX0 else -0.4), F2 - 0.2), (x1, F2), (x0, F2)], "wood", z=GHOST_FAR, skin="cumbre_gym_back_lo")
# floor 3 (both halves short of the east wall: the ladder comes up there), its underside slick
floor(GX0, PIT[0] - 2.0, F3, skin="cumbre_gym_floor3")
floor(PIT[1] + 2.0, -347.0, F3, skin="cumbre_gym_floor3")
A.ledge(PIT[0] - 2.0, PIT[0], F3, "plank", t=0.35, hold=STEP)   # the rotten boards beside the bay
A.ledge(PIT[1], PIT[1] + 2.0, F3, "plank", t=0.35, hold=STEP)
# the stilts down to the face (none under the broken bay), drawn behind so a slider passes
for x in (-369.5, -362.0, -353.5, -348.0):
    ghost(box_pts(x, (face_y(x) - 0.6 + UNDER_GYM) / 2, 0.6, UNDER_GYM - face_y(x) + 0.6), "wood", z=GHOST_FAR, skin="cumbre_gym_stilts")
ghost_line((-369.5, face_y(-369.5) + 0.5), (-362.0, UNDER_GYM - 0.4), t=0.25, kind="wood", z=GHOST_FAR, skin="cumbre_gym_stilts")
ghost_line((-353.5, 1000.0), (-347.0, UNDER_GYM), t=0.3, kind="wood", z=GHOST_FAR, skin="cumbre_gym_stilts")
ghost_line((-353.5, 994.0), (-356.4, face_y(-356.4) + 0.2), t=0.25, kind="wood", z=GHOST_FAR, skin="cumbre_gym_stilts")
# floor 1: LAS PESAS. In at the east door, west along the floor, hand over hand along the bar over the bay, up the
# climbing rope by the west wall.
for x in (-366.5, -364.5):
    A.box(x, F1 + 0.45, 1.2, 0.9, "iron", skin="cumbre_weight_stack")                 # the weights on the floor
# (note 285: the big barbell is gone; the bay is a run over the breaking boards and a fling. Weights in the background:
# a rack of dumbbells, two barbells on their stands, a bench, never held.)
for x0 in (-368.4, -352.6):
    ghost(box_pts(x0 + 1.4, F1 + 0.9, 2.8, 0.12), "iron", z=GHOST_FAR, skin="cumbre_gym_rack")               # a rack's shelf
    for k in range(4):
        ghost(ngon(x0 + 0.35 + 0.7 * k, F1 + 1.15, 0.2, 8), "iron", z=(-1.55, -1.25), skin="cumbre_gym_rack")  # its dumbbells
for bx in (-366.0, -350.0):
    ghost(box_pts(bx, F1 + 1.6, 2.6, 0.08), "iron", z=GHOST_FAR, skin="cumbre_gym_rack")                    # a barbell on its stand
    for dx in (-1.1, 1.1):
        ghost(ngon(bx + dx, F1 + 1.6, 0.45, 12), "iron", z=(-1.55, -1.25), skin="cumbre_gym_rack")
ghost(box_pts(-361.6, F1 + 0.45, 1.8, 0.25), "wood", z=GHOST_FAR, skin="cumbre_gym_rack")                  # the bench
A.rope("cuerda_trepa", (-369.0, F2 + 1.4), 6.6, kind="rope", seg=0.5)   # the climbing rope, from its beam by the west wall
A.beam((GX0, F2 + 1.4 + 0.12), (-368.2, F2 + 1.4 + 0.12), t=0.25, kind="wet", skin="cumbre_rope_beam")   # its beam (an anchor, not a floor: slick)
# floor 2: LOS COSTALES. Three heavy bags on chains over the bay: swing east, bag to bag.
for k, x in enumerate((-365.0, -358.0, -351.0)):
    A.rope("costal_%d" % (k + 1), (x, F3 - (0.32 if k == 1 else 0.5)), 1.9, kind="chain", seg=0.4,
           bob={"w": 0.9, "h": 1.9, "mass": 30.0, "kind": "gill", "model": "cumbre_heavy_bag"})
A.ladder(-346.2, [round(F2 + 0.6 + 0.75 * i, 2) for i in range(4, 7)], w=0.8, kind="wood", skin="cumbre_ladder_floor3")   # its top hangs from floor 3 (note 281)
ghost(box_pts(-346.2, F2 + 1.6, 0.6, 2.4), "wood", z=GHOST_FAR, skin="cumbre_gym_back_lo")   # its broken-off foot, drawn behind
# floor 3: over the bay on the one joist left to the PRACTICE RING on the west: its canvas launches you 6 m up to the
# first of the fixed iron rings (not on ropes: Parker 11-28), ring to ring east to the hanging ladder.
A.beam((PIT[0] - 1.9, F3 - 0.2), (PIT[1] + 1.9, F3 - 0.2), t=0.22, kind="wood", z=(-0.6, 0.6))   # the joist across the bay
PAD = (-369.6, -363.0)
A.solid(box_pts((PAD[0] + PAD[1]) / 2, F3 + 0.25, PAD[1] - PAD[0], 0.5), "paint", skin="cumbre_practice_ring")      # the practice ring's apron
A.bounce((PAD[0], F3 + 0.5), (PAD[1], F3 + 0.5), 6.6, look="ring", min_in=0.0, throw=(0.6, 6.6))
RINGS = (-365.5, -360.5, -355.5, -350.5)
RING_Y = 1028.6
for x in RINGS:
    A.hold(x, RING_Y, r=0.3, kind="iron", n=10, skin="cumbre_gym_argolla")
    ghost(box_pts(x, (RING_Y + ROOF - 0.6) / 2, 0.2, ROOF - 0.6 - RING_Y), "iron", skin="cumbre_gym_argolla")   # its rigid bracket from the roof
# the fourth floor, broken away: only its line on the back wall and a snapped end by the west wall
ghost([(GX0, 1027.0), (GX0 + 2.6, 1027.0), (GX0 + 3.1, 1026.75), (GX0 + 2.4, 1026.5), (GX0, 1026.5)], "wood", skin="cumbre_gym_back_hi")
HANG_X = -346.4
RUNGS_G = [1027.4, 1028.2, 1029.0, 1029.8, 1030.6]   # (note 284: no rung in the hatch)
A.ladder(HANG_X, RUNGS_G, w=0.7, kind="wood", skin="cumbre_ladder_hatch")
# (no card behind the hall, 12-16: its back wall's broken windows and torn foot open onto the sky)
for x, y in ((-358.0, 1014.5), (-358.0, 1019.5), (-358.0, 1027.0), (-350.0, 1014.5)):
    A.light(x, y, color="#FFD08A", rng=9.0, energy=1.1, z=0.8)
GYM_MOVES = [["reach", [-341.8, LANDING], [-343.6, F1]]]
x = -343.6
while x > -352.0:
    GYM_MOVES.append(["reach", [x, F1], [x - 1.8, F1]])
    x -= 1.8
GYM_MOVES += [["reach", [x, F1], [-354.4, F1]], ["reach", [-354.4, F1], [-356.2, F1]],
              ["fling", [-356.2, F1], [-360.4, F1], "F2"], ["reach", [-360.4, F1], [-362.0, F1]],   # over the bay
              ["reach", [-362.0, F1], [-363.0, F1]], ["reach", [-363.0, F1], [-364.5, F1 + 0.9]],
              ["reach", [-364.5, F1 + 0.9], [-366.3, F1 + 0.9]], ["reach", [-366.3, F1 + 0.9], [-367.8, F1]],
              ["reach", [-367.8, F1], [-369.0, F1 + 1.4]]]
GYM_MOVES += [["reach", [-369.0, F1 + 1.4 + 1.8 * k], [-369.0, F1 + 3.2 + 1.8 * k]] for k in range(2)]
GYM_MOVES += [["fling", [-369.0, F1 + 4.8], [-365.0, F2 + 2.4], "F2"],              # off the rope to the first bag
              ["fling", [-365.0, F2 + 2.4], [-358.0, F2 + 2.4], "F2"], ["fling", [-358.0, F2 + 2.4], [-351.0, F2 + 2.4], "F2"],
              ["fling", [-351.0, F2 + 2.4], [-346.2, F2 + 3.6], "F2"]]             # the last bag to the ladder's hanging foot
GYM_MOVES += [["reach", [-346.2, F2 + 3.6], [-346.2, F2 + 5.1]], ["reach", [-346.2, F2 + 5.1], [-347.6, F3]]]
x = -347.6
while x > -362.0:
    GYM_MOVES.append(["reach", [x, F3], [x - 1.8, F3]])
    x -= 1.8
GYM_MOVES += [["reach", [x, F3], [-363.4, F3 + 0.5]], ["fling", [-366.0, F3 + 0.5], [RINGS[0], RING_Y], "F3"]]
GYM_MOVES += [["fling", [a, RING_Y], [b, RING_Y], "F2"] for a, b in zip(RINGS, RINGS[1:])]
GYM_MOVES += [["fling", [RINGS[-1], RING_Y], [HANG_X, RUNGS_G[1]], "F2"]]
GYM_MOVES += [["reach", [HANG_X, a], [HANG_X, b]] for a, b in zip(RUNGS_G, RUNGS_G[1:])]
A.challenge("11.5", "El Gimnasio de los Campeones", (-343.6, F1), 4, "X", moves=GYM_MOVES)
A.cam((-371.0, 1010.0, -343.0, 1017.0), half_h=8.0, bias=(0.0, 1.5))   # floor 1
A.cam((-371.0, 1017.0, -343.0, 1022.0), half_h=8.0, bias=(0.0, 1.5))   # floor 2
A.cam((-371.0, 1022.0, -343.0, 1032.0), half_h=8.5, bias=(0.0, 1.5))   # floor 3 and the rings

# ================================================================ 11.6 El Estadio
# The hall's walls carry on up into an open-air arena on its roof: the ring in the middle, four rows of stands each
# side, the fighters' tunnel under the east stands (up the ladder through the hatch into it), the west tunnel under the
# west stands out of the west gate onto the bridge.
floor(GX0 - 1.2, -347.2, ROOF, t=0.6, kind="stone", skin="cumbre_arena_floor")                # the arena floor (the hall's roof), its underside slick
floor(-345.6, GX1 + 1.2, ROOF, t=0.6, kind="stone", skin="cumbre_arena_floor")                # (the hatch between, over the hanging ladder)
RX0, RX1 = -362.75, -352.75
CANVAS = ROOF + 0.9
A.solid(box_pts((RX0 + RX1) / 2, ROOF + 0.25, RX1 - RX0 + 1.2, 0.5), "paint", skin="cumbre_arena_ring")   # the ring's apron
A.ledge(RX0, RX1, CANVAS, "gill", t=0.4, skin="cumbre_arena_ring")                                         # its canvas
POST_T = CANVAS + 1.2
for px in (RX0, RX1):
    A.solid(box_pts(px, (CANVAS + POST_T) / 2, 0.5, POST_T - CANVAS), "wood", z=(-0.35, 0.35), skin="cumbre_arena_ring")    # its corner posts
for y in (CANVAS + 0.7, CANVAS + 1.35, CANVAS + 2.0):
    ghost(box_pts((RX0 + RX1) / 2, y, RX1 - RX0, 0.07), "paint", z=(-0.95, -0.85), skin="cumbre_arena_ring")   # its ropes, a layer back
# the ring's two side runs of rope, crossing the play space front to back just inside each post: they throw you back in
# (12-16: upright lines, not slanted ones, so the ropes drawn are the ropes that throw)
A.bounce((RX0 + 0.4, POST_T), (RX0 + 0.4, CANVAS + 0.3), power=1.6, gain=0.7, look="rope", model="cumbre_ring_side_ropes")
A.bounce((RX1 - 0.4, CANVAS + 0.3), (RX1 - 0.4, POST_T), power=1.6, gain=0.7, look="rope", model="cumbre_ring_side_ropes")
TUN = ROOF + 1.9   # the tunnels' roofs
for k in range(4):  # the stands: 1.1 m up and 1.6 m back a row, to the walls; the tunnels hollow under them
    y0, y1 = ROOF + 1.1 * k, ROOF + 1.1 * (k + 1)
    yb = max(y0, TUN)
    if y1 - yb > 0.05:
        A.solid(box_pts((GX0 + (RX0 - 1.2 - 1.6 * k)) / 2, (yb + y1) / 2, (RX0 - 1.2 - 1.6 * k) - GX0, y1 - yb), "wood", skin="cumbre_stands_west")
        A.solid(box_pts(((RX1 + 1.2 + 1.6 * k) + GX1) / 2, (yb + y1) / 2, GX1 - (RX1 + 1.2 + 1.6 * k), y1 - yb), "wood", skin="cumbre_stands_east")
A.solid([(GX0 - 1.2, TUN), (GX0, TUN), (GX0, ROOF + 4.9), (GX0 - 1.2, ROOF + 4.9)], "wet", skin="cumbre_stands_west")    # the west wall over its gate
A.solid([(GX1, ROOF), (GX1 + 1.2, ROOF), (GX1 + 1.2, ROOF + 4.9), (GX1, ROOF + 4.9)], "wet", skin="cumbre_stands_east")  # the east wall
for mx in (GX1 + 0.5, GX0 - 0.5):  # the floodlight masts
    ghost(box_pts(mx, ROOF + 8.15, 0.3, 6.5), "iron", z=GHOST_FAR, skin="cumbre_floodlight")
    ghost(box_pts(mx, ROOF + 11.45, 2.6, 0.9), "paint", z=(-1.55, -1.25), skin="cumbre_floodlight")
A.light((RX0 + RX1) / 2, ROOF + 6.0, color="#FFE9A8", rng=14.0, energy=1.4)
ST_MOVES = [["reach", [HANG_X, RUNGS_G[-1]], [-347.6, ROOF]]]
x = -347.6
while x > RX1 + 0.6:
    ST_MOVES.append(["reach", [x, ROOF], [max(x - 1.8, RX1 + 0.6), ROOF]])
    x = max(x - 1.8, RX1 + 0.6)
ST_MOVES += [["reach", [RX1 + 0.6, ROOF], [RX1 + 0.4, CANVAS]], ["reach", [RX1 + 0.4, CANVAS], [RX1, POST_T]],
             ["reach", [RX1, POST_T], [RX1 - 0.6, CANVAS]]]
x = RX1 - 0.6
while x > RX0 + 0.6:
    ST_MOVES.append(["reach", [x, CANVAS], [max(x - 1.8, RX0 + 0.6), CANVAS]])
    x = max(x - 1.8, RX0 + 0.6)
ST_MOVES += [["reach", [RX0 + 0.6, CANVAS], [RX0, POST_T]], ["reach", [RX0, POST_T], [RX0 - 0.45, ROOF + 0.5]],
             ["reach", [RX0 - 0.45, ROOF + 0.5], [RX0 - 1.0, ROOF]]]
x = RX0 - 1.0
while x > GX0 - 1.0:
    ST_MOVES.append(["reach", [x, ROOF], [max(x - 1.8, GX0 - 1.0), ROOF]])
    x = max(x - 1.8, GX0 - 1.0)
A.challenge("11.6", "El Estadio", (-347.6, ROOF), 2, "X", moves=ST_MOVES)
A.cam((-372.5, 1031.0, -343.0, 1040.0), half_h=8.0, bias=(0.0, 2.0))

# ================================================================ 11.7 El Puente Roto
# The rope bridge from the stadium's west gate to the tower's main door, snapped: its stub still runs out 8 m sagging
# to its broken last plank; the tower's half hangs straight down from the door's sill, planks and all. Out along the
# stub, fling 20 m west and 2.7 m down to the hanging half, and climb its planks up to the door.
B0, B1 = (GX0 - 1.2, ROOF), (-380.2, ROOF - 1.0)
A.beam(B0, B1, t=0.25, kind="plank", skin="cumbre_bridge_stub")                                    # the stub's deck
ghost_line((B0[0], B0[1] + 1.3), (B1[0], B1[1] + 1.3), t=0.06, kind="wood", skin="cumbre_bridge_stub")   # its hand rope
ghost(box_pts(B0[0] - 0.1, ROOF + 1.1, 0.4, 2.2), "wood", skin="cumbre_bridge_stub")               # the gate's bridge post
DOOR = (-401.0, 1031.0)
HANG = [round(DOOR[1] - 0.8 - 1.05 * k, 2) for k in range(9)][::-1]     # the hanging half's planks, foot to sill
A.ladder(-400.45, HANG, w=0.9, kind="plank", skin="cumbre_bridge_hang")
ghost(box_pts(-400.75, DOOR[1] + 1.1, 0.4, 2.2), "wood", skin="cumbre_bridge_hang")                # the door's bridge post
CATCH = (-400.45, HANG[5])
_stub = [(round(B0[0] + (B1[0] - B0[0]) * k / 5, 2), round(B0[1] + (B1[1] - B0[1]) * k / 5, 2)) for k in range(6)]
A.challenge("11.7", "El Puente Roto", list(B0), 4, "X", moves=[
    ["reach", list(a), list(b)] for a, b in zip(_stub, _stub[1:])] + [
    ["fling", list(B1), list(CATCH), "F4"],                             # 20 m west, 2.7 m down
] + [["reach", [-400.45, a], [-400.45, b]] for a, b in zip(HANG[5:], HANG[6:])]
  + [["reach", [-400.45, HANG[-1]], [-401.6, DOOR[1]]]])
A.cam((-404.0, 1018.0, -372.0, 1044.0), half_h=12.5, bias=(-4.0, -1.0), close=8.5)

# ================================================================ 11.8 La Torre de los Trofeos
# The champions' trophy hall: 30 m of shaft, 8 m wide. Cups and medals tip off the broken top cases and fall down its
# middle in a written rhythm (the spawner's kind "trophy": cumbre_trophy_cup, _medal, _belt, dealt across the lanes); seven display alcoves, left then
# right, are safe; cross between waves on the two case-top holds. A fall lands on the heap at the bottom, inside.
TX0, TX1 = -411.0, -401.0
SH0, SH1 = 1031.0, 1061.0
A.solid([(TX0, 1021.6), (TX1, 1021.4), (TX1, SH0 - 0.6), (TX0, SH0 - 0.6)], "wet", skin="cumbre_tower_base")   # the base, on the saddle's slope
A.solid([(TX0, SH0 - 0.6), (TX0 + 1.0, SH0 - 0.6), (TX0 + 1.0, SH1), (TX0, SH1)], "wet", skin="cumbre_tower_wall_w")   # the west wall
A.solid([(TX1 - 1.0, SH0 + 3.2), (TX1, SH0 + 3.2), (TX1, SH1), (TX1 - 1.0, SH1)], "wet", skin="cumbre_tower_wall_e")   # the east wall, over the door
A.ledge(TX0 + 1.0, TX1, SH0, "stone", t=0.6, skin="cumbre_tower_base")                          # the shaft's floor, out to the door's sill
NICHES = [(1034.5, "W"), (1038.5, "E"), (1042.5, "W"), (1046.5, "E"), (1050.5, "W"), (1054.5, "E"), (1058.0, "W")]
TOWER_MOVES = [["reach", [DOOR[0] - 0.6, SH0], [-402.4, SH0]]]
prev = (-402.4, SH0 + 0.4)
CASES = []
for y, side in NICHES:
    x0, x1 = (TX0 + 1.0, TX0 + 2.3) if side == "W" else (TX1 - 2.3, TX1 - 1.0)
    nk = "cumbre_tower_niche" if y < 1058.0 else "cumbre_tower_shelf"
    A.ledge(x0, x1, y, "stone", t=0.4, skin=nk)                                  # the alcove's floor
    if y < 1058.0:
        A.solid(box_pts((x0 + x1) / 2, y + 2.15, x1 - x0, 0.3), "stone", skin=nk)    # and its roof: nothing falls in one
    sx = TX0 + 1.6 if side == "W" else TX1 - 1.6
    pts = [prev]
    gaps = (-405.1, -406.9) if side == "W" else (-406.9, -405.1)   # (note 288: the holds only in the two gaps between the lanes)
    for k, hx in zip((1, 2), gaps):  # two case-top holds on the way across
        hy = round(prev[1] + (y + 0.3 - prev[1]) * k / 3.0, 2)
        A.ledge(hx - 0.3, hx + 0.3, hy, "wood", t=0.18, skin="cumbre_case_top")
        CASES.append((hx, hy))
        pts.append((hx, hy))
    pts.append((sx, y))
    for a, b in zip(pts, pts[1:]):
        TOWER_MOVES.append(["fling" if math.dist(a, b) > 1.85 else "reach", list(a), list(b)] + (["F1"] if math.dist(a, b) > 1.85 else []))
    prev = (sx, y + 0.5)
ghost(box_pts((TX0 + TX1) / 2, 1059.85, 8.0, 0.5), "wood", skin="cumbre_tower_top_cases")              # the broken top cases
A.ledge(-409.5, -408.5, 1059.8, "wood", t=0.25, skin="cumbre_tower_top_cases")                         # one case-top still held, under the hatch
TOWER_MOVES += [["reach", [-409.4, 1058.0], [-409.0, 1059.8]], ["reach", [-409.0, 1059.8], [-408.6, 1061.6]]]
times, loop = A.rhythm([0.8, 0.8, 3.4, 0.7, 0.7, 3.6, 0.6, 0.01, 1.2, 3.8], "ABCCBABACB")
for who, x in (("A", -407.8), ("B", -406.0), ("C", -404.2)):   # (note 288: three clear lanes, nothing stands in them)
    A.spawner("trophy", (x, 1059.2), r=0.3, life=7.0, warn=1.2, mass=3.0, times=times[who], loop=loop)
    A.spawners[-1]["rest_break"] = True   # (note 288: one that comes to rest anywhere breaks up)
A.card([(TX0 + 1.0, SH0), (TX1 - 1.0, SH0), (TX1 - 1.0, SH1), (TX0 + 1.0, SH1)], z=-3.0, tone="#3A2A22", edge=False)  # the shaft's back
for y in (1036.0, 1044.0, 1052.0, 1058.5):
    A.light(-406.0, y, color="#FFD08A", rng=7.0, energy=1.0, z=0.6)
A.challenge("11.8", "La Torre de los Trofeos", [DOOR[0] - 0.6, SH0], 4, "X", moves=TOWER_MOVES)
A.cam((-412.0, 1030.0, -399.0, 1046.0), half_h=8.5, bias=(0.0, 1.5))
A.cam((-412.0, 1046.0, -399.0, 1062.0), half_h=8.5, bias=(0.0, 1.5))

# ================================================================ 11.9 El Palco del Anunciador / 11.10 Top Dog
# The announcer's perch at the tower's top, its balcony out over the east wall looking down on the stadium. The ring
# bell is his: take hold of it or hit it (ding ding: note 289, no cord). Up the ladder from the balcony to the winners' stand on the roof: the podium,
# 2 1 3, the belt on first place.
PERCH = 1061.6
A.ledge(TX0 - 0.6, -410.0, PERCH, "wood", t=0.6, skin="cumbre_palco")                       # the perch's floor (the hatch between, over the shaft)
A.ledge(-408.4, TX1 + 0.6, PERCH, "wood", t=0.6, skin="cumbre_palco")
A.ledge(TX1 + 0.6, TX1 + 4.2, PERCH, "plank", t=0.5, skin="cumbre_palco")                   # the balcony
ghost_line((TX1 + 0.6, PERCH - 0.6), (TX1 + 4.0, PERCH - 2.9), t=0.22, kind="wood", skin="cumbre_palco")   # its brace back to the wall
for bx in (TX1 + 1.5, TX1 + 2.5, TX1 + 4.1):
    ghost(box_pts(bx, PERCH + 0.6, 0.1, 1.2), "iron", skin="cumbre_palco")                  # its railing
ghost_line((TX1 + 0.6, PERCH + 1.2), (TX1 + 4.2, PERCH + 1.2), t=0.1, skin="cumbre_palco")
A.solid(box_pts(TX0 - 0.35, PERCH + 2.1, 0.5, 4.2), "wet", skin="cumbre_palco")             # the perch's west wall
BELL_PIN = (-406.5, 1065.2)
m_bell = A.mover("campana", BELL_PIN, [([(-0.41, -0.26), (0.41, -0.26), (0.83, -2.0), (-0.83, -2.0)], "gold")],
                 {"type": "still"}, model="summit_bell", model_scale=0.75)   # (the first bell back: note 105, Parker: "definitely use the old bell at the end's model")
m_bell["toll"] = {"clapper": 0.68}   # (note 289: rung by hand or a hit, no cord; its clapper short of the lip)
ghost(box_pts(BELL_PIN[0], 1065.4, 0.25, 0.8), "iron", skin="cumbre_palco")                 # its bracket under the roof
DECK = 1066.3
A.ledge(TX0 - 1.4, TX1 + 0.2, DECK, "plank", t=0.5, skin="cumbre_winners_deck")                    # the winners' stand (the tower's roof)
RUNGS_B = [1062.3, 1063.1, 1063.9, 1064.7, 1065.5]
A.ladder(TX1 + 0.85, RUNGS_B, w=0.6, kind="wood", skin="cumbre_ladder_stand")                      # the ladder from the balcony
for rx in (TX0 - 1.3, TX1 + 0.1):
    ghost(box_pts(rx, DECK + 0.55, 0.1, 1.1), "iron", skin="cumbre_winners_deck")                  # the stand's rail posts
# (12-16: the kit's own podium, the results screen's, at 1.6: its three steps are the solids)
POD = [(-407.36, 1.12, "stone"), (-406.0, 1.6, "gold"), (-404.64, 0.8, "brick")]   # 2, 1, 3
A.solid([(-408.07, DECK), (-403.93, DECK), (-403.93, DECK + 0.8), (-405.28, DECK + 0.8), (-405.28, DECK + 1.6), (-406.72, DECK + 1.6),
         (-406.72, DECK + 1.12), (-408.07, DECK + 1.12)], "gold", z=(-0.85, 0.9), skin="podium")
FIRST = (-406.0, DECK + 1.6)
for px in (TX0 - 0.4, TX1 - 0.4):  # the pennant arch's poles
    ghost(box_pts(px, DECK + 2.05, 0.18, 4.1), "wood", z=GHOST_FAR, skin="cumbre_winners_deck")
A.challenge("11.9", "El Palco del Anunciador", [-408.6, PERCH], 2, "X", moves=[
    ["reach", [-408.0, PERCH], [-406.2, PERCH]], ["reach", [-406.2, PERCH], [-405.5, 1062.6]],
    ["reach", [-405.5, 1062.6], [-404.0, PERCH]], ["reach", [-404.0, PERCH], [-402.2, PERCH]],
    ["reach", [-402.2, PERCH], [-400.4, PERCH]], ["reach", [-400.4, PERCH], [TX1 + 0.85, RUNGS_B[0]]],
] + [["reach", [TX1 + 0.85, a], [TX1 + 0.85, b]] for a, b in zip(RUNGS_B, RUNGS_B[1:])]
  + [["reach", [TX1 + 0.85, RUNGS_B[-1]], [TX1 - 0.2, DECK]], ["reach", [TX1 - 0.2, DECK], [-402.0, DECK]],
     ["reach", [-402.0, DECK], [-403.4, DECK]], ["reach", [-403.4, DECK], [-404.2, DECK + 0.8]],
     ["reach", [-404.2, DECK + 0.8], [-405.4, FIRST[1]]]])
A.challenge("11.10", "Top Dog", [-405.4, FIRST[1]], 1, "", moves=[["reach", [-405.4, FIRST[1]], list(FIRST)]])
A.finish((FIRST[0] - 0.75, FIRST[1] - 0.25, FIRST[0] + 0.75, FIRST[1] + 1.25))
A.deco("champion_belt", FIRST[0], FIRST[1], z=0.0, size=(1.2, 0.6, 0.2), tone="gold")
A.light(-406.0, 1064.0, color="#FFC070", rng=8.0, energy=1.0, z=0.6)
A.light(-406.0, 1069.0, color="#FFD98A", rng=12.0, energy=1.4)
A.cam((-413.0, 1060.0, -396.0, 1072.0), half_h=8.0, bias=(0.0, 1.5))

# ================================================================ after the belt: the cable down to the frogs' hot spring
# A trolley on a cable from the stand's west rail down to the frogs' hole on the shoulder: take its handle and it runs
# (and comes home 8 s after). At the bottom, let go: down the hole into the frogs' pool, a warm grotto INSIDE the
# mountain, lit through a crack in its roof. Out of its west end the frogs' slide leaves through the west face
# (st.py's FROG_SLIDE carries it on down). The whole of it is a ride.
CABLE_TOP, CABLE_FOOT = (-412.8, 1065.2), (-423.0, 1028.4)
A.mover("cable_trolley", CABLE_TOP, [(box_pts(0.0, -0.7, 0.9, 0.12), "iron"), (box_pts(0.0, -0.35, 0.1, 0.6), "iron")],
        {"type": "path", "pts": [list(CABLE_TOP), list(CABLE_FOOT)], "speed": 6.0, "mode": "once", "trigger": "grab",
         "reset": 8.0}, model="cumbre_cable_trolley")
ghost_line((CABLE_TOP[0], CABLE_TOP[1] + 0.05), (CABLE_FOOT[0], CABLE_FOOT[1] + 0.05), t=0.06, z=(-0.25, -0.15), skin="cumbre_spring_cable")   # the cable
ghost(box_pts(-424.65, (1019.2 + 1028.8) / 2, 0.3, 1028.8 - 1019.2), "wood", skin="cumbre_cable_post")   # its anchor post on the hole's west lip
ghost_line((-424.65, 1028.55), (CABLE_FOOT[0], CABLE_FOOT[1] + 0.05), t=0.12, kind="wood", skin="cumbre_cable_post")
air_box(-424.3, 1017.5, -421.7, 1027.5)  # the hole, down into the grotto
GROTTO = (-441.0, 1004.6, -418.0, 1020.0)
# (12-16, THE FROGS' OASIS, CHUTES_1216.md section 1: the cave grown west over the slide's start and up round the crack, whose foot
# opens like a funnel; the hole, the crack's own width, the banks, the water's level and reach and the slide's line are where they were)
OX, OY = -427.0, 1006.0                                                      # the oasis's models' zero
OASIS = [(-13.6, -0.3), (-13.6, 0.9), (-13.1, 2.6), (-13.3, 4.2), (-12.2, 5.9), (-11.6, 7.6), (-10.0, 9.2), (-9.2, 10.9), (-7.2, 12.2),
         (-5.6, 13.4), (-3.6, 13.0), (-2.75, 14.6), (-2.4, 14.6), (-1.6, 12.9), (0.0, 13.2), (1.4, 12.3), (2.7, 12.2), (5.3, 12.2),
         (6.6, 11.4), (7.0, 10.1), (8.6, 8.0), (8.1, 6.4), (9.0, 4.6), (9.0, 0.0), (-9.0, 0.0), (-9.0, 2.7)]
air_poly([(round(x + OX, 3), round(y + OY, 3)) for x, y in OASIS])
air_box(-429.75, 1018.0, -429.4, 1025.0)  # the crack the daylight comes down
POOL_Y = 1008.2
BED = [(-432.0, 1007.5), (-431.35, 1006.65), (-430.2, 1006.0), (-427.5, 1005.5), (-424.0, 1005.4), (-422.2, 1005.85), (-421.5, 1006.4),
       (-421.0, 1007.3)]   # the pool's bed, a bowl with a boulder's step at each end (it was flat, at 1006.6)
air_poly([(-432.0, 1006.05)] + [(x, round(min(y - 0.6, 1006.04), 3)) for x, y in BED] + [(-421.0, 1006.05)])
A.ledge(-436.0, -435.2, 1008.4, "wet", t=2.4, skin="cumbre_bath_pool")   # the slide's wet lip (12-16: slick, as it is painted)
A.ledge(-435.2, -432.0, 1008.4, "rock", t=2.4, skin="cumbre_bath_pool")   # the west bank
for (_x0, _y0), (_x1, _y1) in zip(BED, BED[1:]):
    A.solid([(_x0, _y0), (_x1, _y1), (_x1, round(_y1 - 0.6, 3)), (_x0, round(_y0 - 0.6, 3))], "rock", skin="cumbre_bath_pool")
A.ledge(-421.0, -418.0, 1008.4, "rock", t=2.4, skin="cumbre_bath_pool")   # the east bank
A.water((-432.0, 1005.4, -421.0, POOL_Y), POOL_Y, flow=(0.0, 0.0), look="pool", back=-3.3)
A.zones[-1].update({"front": 1.1, "fade": 2.2, "colors": ["#5CE6D2", "#1FA898"]})
air_line([(-435.0, 1008.9), (-438.0, 1007.3), (-449.5, 999.7), (-452.2, 997.9)], 1.1)  # the slide out through the west face
A.light(-428.6, 1015.0, color="#FFF0CC", rng=13.0, energy=1.5, z=-2.5)                    # the daylight through the crack
A.light(-429.5, 1019.0, color="#FFF4D8", rng=5.5, energy=1.8, z=-0.9)                     # ... strongest at the crack itself
A.light(-426.2, 1011.6, color="#FFE9C0", rng=7.0, energy=0.6, z=0.6)                      # on the great frog
A.light(-423.0, 1018.6, color="#D8E8A0", rng=4.5, energy=0.9, z=0.4)                      # the garden's glow up through the cable's hole
A.light(-437.6, 1010.4, color="#FFB45E", rng=5.5, energy=1.5, z=0.9, flicker=True)        # the lanterns over the slide
A.light(-421.0, 1010.6, color="#FFB45E", rng=5.0, energy=1.5, z=0.2, flicker=True)        # the lanterns by the souvenirs
A.dark((GROTTO[0], GROTTO[1], GROTTO[2], GROTTO[3]), level=0.12)
A.ride((-470.0, 956.0, -410.0, 1066.5))  # the cable, the drop, the pool, the slide (st.py's ride carries on below)
A.challenge("11.11", "Los Baños de las Ranas", (-433.0, 1008.4), 1, "", moves=[])
A.cam((-426.0, 1026.0, -410.0, 1066.0), half_h=10.0, bias=(-2.0, -3.0))  # the cable
A.cam((-437.0, 1005.0, -410.0, 1027.0), half_h=6.5, bias=(0.0, 1.7))     # the oasis (12-16: 0.7 m higher, for the light and the green over the water)
A.cam((-466.0, 955.0, -436.0, 1005.0), half_h=8.0, bias=(0.0, -2.0))     # the slide out

# ================================================================ the misses
# A miss outside slides down the east face, off the prow, into the balloon's rope (a10).
A.cam((-400.0, 1010.0, -372.0, 1022.0), half_h=8.0, bias=(3.0, -2.0))   # the saddle under the bridge
A.cam((-372.0, 990.0, -352.0, 1010.0), half_h=8.0, bias=(2.0, -2.0))    # the face under the gym

# ================================================================ the mass, cut
def _convex_pieces(solid_poly):
    """Cut a polygon into convex slabs (vertical strips glued while they stay convex: a1's way)."""
    from shapely.geometry import box
    xs = sorted({round(x, 3) for g in getattr(solid_poly, "geoms", [solid_poly])
                 for ring in [g.exterior] + list(g.interiors) for x, _ in ring.coords})
    y0, y1 = solid_poly.bounds[1] - 1, solid_poly.bounds[3] + 1
    pieces = []
    for xa, xb in zip(xs, xs[1:]):
        if xb - xa < 1e-4:
            continue
        band = solid_poly.intersection(box(xa, y0, xb, y1))
        for g in getattr(band, "geoms", [band]):
            if g.geom_type == "Polygon" and g.area > 1e-3:
                pieces.append(g)
    merged = True
    while merged:
        merged = False
        for i in range(len(pieces)):
            for j in range(i + 1, len(pieces)):
                a, b = pieces[i], pieces[j]
                if a.bounds[2] < b.bounds[0] - 1e-6 or b.bounds[2] < a.bounds[0] - 1e-6:
                    continue
                if a.bounds[3] < b.bounds[1] - 1e-6 or b.bounds[3] < a.bounds[1] - 1e-6:
                    continue
                u = a.union(b)
                if u.geom_type == "Polygon" and not u.interiors and u.convex_hull.area - u.area < 1e-4:
                    pieces[i] = u.convex_hull
                    del pieces[j]
                    merged = True
                    break
            if merged:
                break
    out = []
    for p in pieces:
        pts = list(p.simplify(1e-4).exterior.coords)[:-1]
        out.append([q for k, q in enumerate(pts) if math.dist(q, pts[k - 1]) > 0.02])
    return out


def _mass():
    from shapely.geometry import Polygon, LineString, box
    from shapely.ops import unary_union
    cuts = []
    for kind, v in AIR:
        if kind == "box":
            cuts.append(box(*v))
        elif kind == "poly":
            cuts.append(Polygon(v))
        else:
            pts, half = v
            cuts.append(LineString(pts).buffer(half, cap_style=2, join_style=2))
    rock = Polygon(MASS).buffer(0).difference(unary_union(cuts))
    n = 0
    for skin, xa, xb in (("cumbre_rock_west", -470.0, -418.0), ("cumbre_rock_saddle", -418.0, -372.0), ("cumbre_rock_face", -372.0, -320.0)):
        part = rock.intersection(box(xa, 900.0, xb, 1100.0))   # (12-16: cut at the three skins' joints)
        part = unary_union([p for p in getattr(part, "geoms", [part]) if p.geom_type == "Polygon"])
        for pts in _convex_pieces(part):
            if len(pts) >= 3:
                A.solid(pts, "blackice", skin=skin)
                n += 1
    return n


_mass()


def _back_cards():
    """Every hole cut through the mass gets a back wall: the rooms their own tones, every tunnel and chute one dark
    card behind them all, each cut to the mountain's outline."""
    from shapely.geometry import Polygon, LineString, box
    from shapely.ops import unary_union
    mass = Polygon(MASS).buffer(0)

    def card(geom, z, tone):
        for g in getattr(geom, "geoms", [geom]):
            if g.geom_type != "Polygon" or g.area < 0.05:
                continue
            parts = [g]
            if g.interiors:  # (a card has no holes: halve it through the first hole)
                cx = g.interiors[0].centroid.x
                parts = [g.intersection(box(-1e4, -1e4, cx, 1e4)), g.intersection(box(cx, -1e4, 1e4, 1e4))]
            for q in parts:
                for h in getattr(q, "geoms", [q]):
                    if h.geom_type == "Polygon" and h.area >= 0.05:
                        A.card([(round(x, 3), round(y, 3)) for x, y in list(h.simplify(0.01).exterior.coords)[:-1]],
                               z=z, tone=tone, edge=False)
    for room, tone in (((-360.5, 962.5, -339.0, 971.5), "#3A2A22"),      # the passengers' hall
                       ((-407.5, 962.0, -363.5, 983.0), "#241C26"),      # the machine room
                       ((-364.5, 979.5, -347.5, 982.9), "#2E2420")):     # the maintenance hallway (the frogs' oasis has its own deep back)
        card(box(*room).intersection(mass), -4.2, tone)   # (behind the rooms' own back walls, a11_dress)
    cuts = []
    for kind, v in AIR:
        if kind == "box":
            cuts.append(box(*v))
        elif kind == "poly":
            cuts.append(Polygon(v))
        else:
            cuts.append(LineString(v[0]).buffer(v[1], cap_style=2, join_style=2))
    # (east of x -446 only: past it the slide's mouth opens through the mountain's edge, and the rock's own model closes it)
    card(unary_union(cuts).buffer(0.4).intersection(mass).intersection(box(-418.0, 900.0, -300.0, 1100.0)), -4.6, "#1B1719")   # (none behind the oasis: it is 7 m deep)


_back_cards()

# ================================================================ the picture
A.effect("clouds", (-336, 958, -290, 966), z=-8.0)                       # (12-16: nothing white under y 955 in the storm's sky, a10's ask)
A.effect("steam", (-431.5, 1008.3, -421.5, 1010.4), density=0.35, speed=0.3, size=0.9, z=-0.7)   # off the frogs' pool
A.effect("steam", (-429.5, 1009.4, -423.5, 1013.0), density=0.3, speed=0.35, size=1.0, z=-3.4)   # off the hot terraces
A.effect("dust", (-430.5, 1009.0, -424.5, 1018.0), tone="gold", density=0.35, z=-3.0)            # motes in the daylight
A.effect("drips", (-431.0, 1008.3, -427.0, 1018.5), density=0.2)                                  # the icicles at the crack, melting
A.effect("steam", (-424.2, 1019.0, -421.8, 1020.6), density=0.25, speed=0.4, size=0.7, z=-0.8)   # and up out of their hole
A.sound("frog_croak", (-419.6, 1008.8), "every", per=11.0, db=-10.0)
A.sound("frog_croak", (-436.7, 1009.8), "every", per=17.0, db=-12.0)
A.effect("dust", (-426, 1020, -330, 1070), tone="gold", density=0.3)
A.light(-335.0, 975.0, color="#FFD98A", rng=12.0, energy=1.0)
A.light(-352.0, 990.0, color="#FFD98A", rng=12.0, energy=1.0)
A.light(-340.0, 1004.0, color="#FFD98A", rng=12.0, energy=1.0)

import a11_dress
a11_dress.dress(A, globals())

if __name__ == "__main__":
    A.save()

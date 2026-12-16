"""
LA CUMBRE, DRESSED (12-16, the summit's first art pass; the v2 summit's dress is in git, d84777aa).

Every model of the summit and where it stands. The look: docs/peak/quality/cumbre/CUMBRE_RULES.md. What each stem is, its
size and what its solids are: docs/peak/quality/cumbre/CUMBRE_MODELS.md; `python docs/peak/quality/cumbre/contract.py <stem>`
prints the solids a skin must match, in the model's own metres. A skin (skin=True) is the look of the solids a11.py gives
its name; until it lands the game draws those solids plain.

Depth: the play space is z -1.2 .. 1.2. Skins fill it; a room's back wall is a box with its own floor strip, ceiling strip and
side returns, from z -1.25 back. Nothing stands in front of z 1.25.
"""
import math

CLOUD = "#FFFFFF"


def dress(A, g):
    def skin(stem, x, y, z=0.0, size=(2.0, 2.0, 2.4), **kw):
        A.deco(stem, x, y, z=z, size=size, skin=True, **kw)

    # ---------------------------------------------------------------- the mountain
    skin("cumbre_rock_face", -351.0, 962.05, size=(42.0, 46.5, 2.4))       # x -372 .. -330: the east face, the station and hallway in it
    skin("cumbre_rock_saddle", -395.0, 962.05, size=(46.0, 59.6, 2.4))     # (z 0: any other depth makes the laps blink) x -418 .. -372: the machine room in it, the saddle on top
    skin("cumbre_rock_west", -441.0, 957.0, size=(46.0, 66.0, 2.4))        # x -464 .. -418: the crown, the frogs' cave and slide in it
    skin("cumbre_rock_foot", -414.0, 925.0, z=-1.3, size=(112.0, 37.6, 1.2))   # behind, under it all: the mountain going down
    # The clouds (a10's ask, 12-16): the storm ridge's sky below and east of the station stays dark, so nothing white shows there
    # under y 955. The kit's great banks stand only in the west, their east ends (x -413, -408, -403) far behind the mountain;
    # the seam has its own low bank, rounded at both ends and underneath: you climb out of the storm through it into the clear.
    for stem, x, y, z in (("cumbre_cloud_bank_far", -478.0, 930.0, -22.4), ("cumbre_cloud_bank_mid", -473.0, 931.0, -10.4),
                          ("cumbre_cloud_bank_near", -468.0, 921.0, -5.1)):
        A.deco(stem, x, y, z=z, size=(130.0, 23.0, 0.2), tone=CLOUD, flip=True, skin=True)
    skin("cumbre_cloud_seam", -312.0, 956.5, z=-10.2, size=(56.0, 9.0, 0.3))

    # ---------------------------------------------------------------- 11.1 the station
    skin("cumbre_station_platform", -353.75, 964.0, size=(27.5, 1.0, 3.6))
    skin("cumbre_station_hall", -349.75, 964.0, z=-1.28, size=(20.9, 7.1, 2.6))
    skin("cumbre_station_gate", -338.0, 964.0, z=-0.95, size=(6.8, 4.4, 1.2))
    A.deco("gondola_broken", -347.6, 969.05, z=-2.3, rot=-4.0)                 # in the bay, still on the cable

    # ---------------------------------------------------------------- 11.2 the machine room
    skin("cumbre_machine_back", -385.5, 962.0, z=-1.25, size=(43.6, 20.6, 2.6))
    skin("cumbre_void", -387.2, 940.0, z=-1.25, size=(40.6, 22.4, 3.0))
    skin("cumbre_bull_pier", g["HUB"][0], g["HUB"][1], z=-1.0, size=(3.0, 20.0, 0.7))
    for k, (c, rad, rpm) in enumerate(g["GEARS"]):
        skin("cumbre_gear_hanger", c[0], c[1], z=-1.0, size=(2.2, 13.0, 0.7))
    for k, (x, y, d) in enumerate(((-395.2, 974.6, -1.0), (-400.4, 967.0, 1.0))):
        for dx in (-0.7, 0.7):
            A.deco("hanger_chain", x + dx, y + 1.6 + 7.1, z=-0.4, size=(0.17, 14.2, 0.17), tone="iron")
            A.follow("hanger_chain", (x + dx, y + 8.7), "contrapeso_%d" % (k + 1), "ride")
    skin("cumbre_service_back", -355.6, 979.6, z=-1.29, size=(17.4, 3.0, 1.2))
    skin("cumbre_service_floor", -355.9, 980.3, size=(16.2, 0.7, 2.4))

    # ---------------------------------------------------------------- 11.3 the fallen sign
    skin("cumbre_lift_landing", -343.6, 980.3, size=(9.8, 2.6, 2.4))
    skin("cumbre_lift_shaft", -342.4, 980.3, z=-1.6, size=(5.6, 31.4, 1.2), tint="#C4C0C6")   # (a step greyer than the chains in front)
    for (x, y), tilt, who in zip(g["LETTERS"], g["LETTER_TILT"], "est"):
        A.deco("cumbre_letter_" + who, x, y - 0.75, z=0.0, rot=tilt, size=(1.7, 1.5, 2.0), skin=True)
        up = g["_b0"][1] + g["_k"] * (x - g["_b0"][0])     # the beam's height over it
        for ddx in (-0.6, 0.6):
            A.deco("hanger_chain", x + ddx, (y - 0.1 + up) / 2, z=-0.75, size=(0.17, max(1.2, up - y + 0.2), 0.17), tone="iron")
    for stem, x, y, tilt in (("cumbre_letter_a", -355.2, 990.3, 64.0), ("cumbre_letter_d", -358.3, 993.9, -38.0)):
        A.deco(stem, x, y, z=-1.9, rot=tilt, size=(1.7, 1.5, 2.0), skin=True)
    skin("cumbre_sign_beam", -350.0, 990.0, z=-0.96, size=(14.5, 13.0, 0.5))

    # ---------------------------------------------------------------- 11.4 the turnstiles and the booth
    for hx, hy, tilt, turn in g["TURN"]:
        A.deco("cumbre_ramp_slab", hx, hy, z=0.0, rot=tilt, size=(4.6, 2.6, 2.4), skin=True)
    ends = g["SLABS"]
    for (x0, y0), (x1, y1) in ((ends[2][0], (-339.4, 1011.6)), (ends[2][1], (-335.6, 1011.6)), (ends[1][0], (-346.6, 1011.2)),
                               (ends[1][1], (-344.7, 1011.2)), (ends[0][0], (ends[2][0][0] + 0.4, ends[2][0][1])),
                               (ends[0][1], (ends[2][1][0] - 0.3, ends[2][1][1]))):
        L = math.hypot(x1 - x0, y1 - y0)
        A.deco("hanger_chain", (x0 + x1) / 2, (y0 + y1) / 2, z=-0.6, rot=math.degrees(math.atan2(y1 - y0, x1 - x0)) - 90.0,
               size=(0.17, L, 0.17), tone="iron")
    skin("cumbre_chain_beam", -346.0, 1011.4, z=-0.6, size=(4.6, 0.5, 0.5))     # what the west ramp's two chains hang from
    skin("cumbre_ticket_booth", -337.7, 1012.0, size=(3.2, 3.6, 2.6))
    A.deco("frog_ticket", -337.7, 1013.05, z=1.0, scale=1.6)
    skin("cumbre_old_stairs", -339.5, 1012.0, z=-2.2, size=(9.0, 25.0, 1.6))

    # ---------------------------------------------------------------- 11.5 the champions' gym
    skin("cumbre_gym_back_lo", -357.75, 1011.2, z=-1.25, size=(26.8, 10.9, 1.9))
    skin("cumbre_gym_back_hi", -357.75, 1022.0, z=-1.25, size=(26.8, 10.0, 1.9))
    skin("cumbre_gym_wall_w", -371.6, 1011.2, size=(1.2, 20.2, 2.4))
    skin("cumbre_gym_wall_e", -343.9, 1014.6, size=(1.2, 16.8, 2.4))
    skin("cumbre_gym_floor3", -358.0, 1022.0, size=(24.0, 0.5, 2.4))
    skin("cumbre_gym_stilts", -358.5, 985.0, z=-1.6, size=(25.0, 26.3, 0.8))
    for x, f in ((-366.5, False), (-364.5, True)):
        A.deco("cumbre_weight_stack", x, 1012.0, z=0.0, size=(1.2, 0.9, 1.2), skin=True, flip=f)
    A.deco("cumbre_gym_rack", -367.0, 1012.0, z=-1.75, size=(5.0, 2.2, 0.9), skin=True)
    A.deco("cumbre_gym_rack", -351.0, 1012.0, z=-1.75, size=(5.0, 2.2, 0.9), skin=True, flip=True)
    skin("cumbre_rope_beam", -371.0, 1018.52, size=(2.8, 0.4, 2.0))            # what the climbing rope hangs from
    skin("cumbre_practice_ring", -366.3, 1022.0, size=(6.8, 1.6, 2.4))
    for x in g["RINGS"]:
        skin("cumbre_gym_argolla", x, g["RING_Y"], size=(0.7, 3.2, 0.4))

    # ---------------------------------------------------------------- 11.6 the stadium
    skin("cumbre_arena_floor", -357.75, 1032.0, size=(28.9, 0.6, 7.5))
    skin("cumbre_arena_ring", -357.75, 1032.0, size=(11.4, 2.4, 5.4))
    skin("cumbre_stands_east", -344.5, 1032.0, size=(6.8, 5.2, 4.0))
    skin("cumbre_stands_west", -371.0, 1032.0, size=(6.8, 5.2, 4.0))
    skin("cumbre_stands_back", -357.75, 1032.0, z=-6.0, size=(30.0, 11.0, 4.0))
    for x, f in ((-344.0, False), (-371.5, True)):
        A.deco("cumbre_floodlight", x, 1036.8, z=-0.9, size=(2.8, 7.2, 0.8), skin=True, flip=f)
    A.deco("papel_string", -357.75, 1042.4, z=-1.3, size=(27.0, 1.0, 0.02))

    # ---------------------------------------------------------------- 11.7 the broken bridge
    B0, B1 = g["B0"], g["B1"]
    skin("cumbre_bridge_stub", B0[0], B0[1], size=(8.2, 3.0, 2.4))
    # (cumbre_bridge_hang is placed by A.ladder: its zero the lowest plank's top)

    # ---------------------------------------------------------------- 11.8 the trophy tower
    skin("cumbre_tower_base", -406.0, 1021.0, z=0.02, size=(10.6, 10.0, 2.6))
    skin("cumbre_tower_wall_w", -411.0, 1030.4, size=(1.0, 30.6, 2.4))
    skin("cumbre_tower_wall_e", -401.0, 1034.2, size=(1.0, 26.8, 2.4))
    for y, side in g["NICHES"]:
        stem = "cumbre_tower_niche" if y < 1058.0 else "cumbre_tower_shelf"
        A.deco(stem, -410.0 if side == "W" else -402.0, y, z=0.0, size=(1.3, 2.8, 2.4), skin=True, flip=side == "E")
    skin("cumbre_tower_back_lo", -406.0, 1031.0, z=-1.25, size=(8.6, 15.1, 1.4))
    skin("cumbre_tower_back_hi", -406.0, 1046.0, z=-1.25, size=(8.6, 15.1, 1.4))
    for k, (x, y) in enumerate(g["CASES"]):
        skin("cumbre_case_top", x, y, size=(0.6, 0.5, 2.0), flip=k % 3 == 1)
    skin("cumbre_tower_top_cases", -406.0, 1059.6, size=(8.0, 1.0, 1.6))
    skin("cumbre_trophy_heap", -406.6, 1031.0, z=-0.95, size=(5.0, 1.2, 1.0))

    # ---------------------------------------------------------------- 11.9 the announcer, 11.10 the winners' stand
    skin("cumbre_palco", -406.0, 1061.6, size=(15.4, 5.4, 4.0))
    skin("cumbre_winners_deck", -406.6, 1066.3, size=(12.0, 6.5, 4.6))
    skin("podium", -406.0, 1066.3, scale=1.6, size=(4.1, 1.6, 1.8))

    # ---------------------------------------------------------------- 11.11 the cable and the frogs' baths
    skin("cumbre_spring_cable", -412.8, 1065.25, z=-0.2, size=(10.3, 37.0, 0.1))
    skin("cumbre_cable_post", -424.65, 1019.2, z=-0.95, size=(2.2, 9.9, 0.6))
    OX, OY = -427.0, 1006.0
    skin("cumbre_bath_grotto", OX, OY, z=-1.25, size=(23.6, 14.7, 8.6))      # the deep hollow: the far garden in haze, the daylight
    skin("cumbre_bath_terraces", OX, OY, size=(21.5, 10.2, 5.3))             # the terraces, the great frog in its arch
    skin("cumbre_bath_pool", OX, OY, z=0.03, size=(18.0, 3.4, 4.0))
    skin("cumbre_bath_slide", OX, OY, size=(17.4, 15.6, 2.9))                # the waterslide and its arch of lanterns
    skin("cumbre_bath_rim", OX, OY, size=(19.5, 8.0, 3.2))                   # snow and icicles at the crack's lip, the green under it
    for stem, x, y, z, k, rot, flip in (("palm_b", 7.95, 2.45, -2.55, 1.35, 0.0, True), ("palm", -7.4, 2.5, -2.9, 1.5, -4.0, False)):
        A.deco(stem, OX + x, OY + y, z=z, scale=k, rot=rot, flip=flip)
    # the frogs' life
    for stem, x, y, z, k, rot in (("frog_wave", -9.75, 3.4, -2.15, 1.25, 0.0), ("frog_dive", -5.2, 2.95, -1.8, 1.0, 0.0), ("frog_coco", -2.75, 2.27, -1.5, 1.1, 0.0),
                                  ("frog_towel", 2.0, 2.9, -2.85, 1.2, 0.0), ("frog_hammock", 4.3, 2.42, -2.35, 1.2, 0.0), ("cumbre_bath_souvenirs", 7.85, 2.4, -1.75, 1.0, 0.0),
                                  ("frog_soak", 3.5, 2.15, -1.0, 1.9, 0.0), ("frog_soak_b", -3.35, 3.28, -3.3, 1.9, 0.0), ("frog_asleep", 0.8, 9.62, -5.15, 1.9, 0.0), ("frog_sit", 6.35, 2.4, -0.95, 1.9, 0.0)):
        A.deco(stem, OX + x, OY + y, z=z, scale=k, rot=rot)
    A.deco("cumbre_sign_frog_slide", OX - 16.25, OY - 2.74, z=-0.76, rot=-5.0, scale=1.35, flip=True)      # on its stake, down the slide
    A.follow("frog_wave", (OX - 9.75, OY + 3.4), None, "sway", amp=5, period=1.5)      # he waves you off

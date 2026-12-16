"""THE WELL, 494 down to the Sump: the temple, the garden, the crystal cave, the black waters, the mine.
Its look for st.py (docs/peak/playtest/CHUTES_1216.md): st.py loads this file. Never run by itself: run st.py.
SKINS: (stem, origin, stand-in size, [(x0, y0, x1, y1) boxes]): a slick st solid lying whole in a box wears the stem.
DROP: the stems of st's own list this file replaces whole. dress(A): everything else (decos, lights, effects, cards).
The pieces: Top Dog Kit\\source\\chute_well_gen.py (the tools) and chute_well_pieces*.py. The record: docs/peak/quality/st/RESUME_WELL.md."""
SKINS = [("chute_well_jardin_west", (-308.0, 278.0), (8.6, 84.5, 5.2), [(-310.1, 277.9, -305.9, 362.1)])]
DROP = ("st_well_wall_east", "st_well_wall_west")

FIRE, GOLDEN, GREEN, VIOLET, TEAL = "#FFA040", "#FFCB5E", "#A6FF9A", "#C9B4FF", "#7FE8D8"


def dress(A):
    def put(stem, x, y, z=0.0, **k):
        A.deco(stem, x, y, z=z, size=k.pop("size", (8.0, 8.0, 2.0)), tone=k.pop("tone", "slick"), skin=True, **k)

    def lit(x, y, c, e, rng=10.0, z=4.4, **k):
        A.light(x, y, c, rng=rng, energy=e, z=z, **k)

    # (st.py's own back, 168 .. 390, gives way to the two here)
    A.drop_decos({"st_well_back"})

    # ------------------------------------------------ THE TEMPLE, 494 .. 384
    put("chute_well_forge_sign", -292.5, 491.4)
    lit(-290.6, 488.4, FIRE, 2.2, 8.0, 3.4, flicker=True)          # a6's torch by the door
    put("chute_well_templo_east", -290.0, 384.0, size=(9.0, 90.0, 5.0))
    put("chute_well_jade_hole", -290.8, 446.6)
    put("templo_jade_eye", -290.8, 445.5, 1.85, scale=3.2)
    lit(-290.8, 446.6, "#7CF0C8", 1.2, 4.5, 4.2)
    lit(-290.4, 436.2, "#FFB050", 2.0, 7.0, -0.6, flicker=True)
    # the great face, 457 .. 463, east
    put("chute_well_great_face", -291.1, 459.5)
    put("chute_well_blind_door", -290.6, 468.0)
    put("torch_wall", -293.5, 467.6, 2.0, scale=1.5)
    lit(-291.2, 468.5, FIRE, 1.6, 9.0, 5.0, flicker=True)
    put("torch_wall", -293.4, 452.2, 1.9, scale=1.6)
    lit(-291.0, 461.0, FIRE, 2.0, 11.0, 5.6, flicker=True)
    # the banners behind the fall
    for stem, x, y, s in (("temple_banner", -304.4, 462.5, 1.5), ("temple_banner_b", -295.5, 445.5, 1.5), ("temple_banner", -304.3, 415.5, 1.5)):
        put(stem, x, y, -1.45, scale=s)
        lit(x, y + 4.0, FIRE, 1.3, 8.0, 2.0, flicker=True)
    # the idol, 427 .. 439, east
    put("templo_campeon_a", -291.0, 427.3, -0.55, scale=0.82)
    lit(-290.4, 430.5, "#FFB050", 2.4, 11.0, 3.6, flicker=True)
    lit(-290.4, 433.0, "#FFB050", 1.2, 6.0, 1.0, flicker=True)
    # the carved stack, 429 .. 444, west, the kit's two faces on it
    put("chute_well_totem", -307.5, 430.0)
    put("pug_mask_b", -307.5, 430.85, 1.5, scale=3.1)
    lit(-307.0, 436.0, FIRE, 1.8, 9.0, flicker=True)
    # west: an offering, 464; the serpent looking out, 404; torches between
    put("templo_sacrifice_niche", -307.5, 462.4, 1.9, scale=0.95)
    put("templo_pug_shelves", -307.5, 463.0, 1.75, scale=1.0)
    put("templo_incense_jars", -307.0, 462.5, 2.2, scale=0.8)
    put("chute_well_belt_relief", -307.5, 471.0)
    lit(-307.5, 472.0, FIRE, 1.3, 9.0, 4.6, flicker=True)
    lit(-309.0, 489.5, FIRE, 1.0, 9.0, flicker=True)
    put("torch_wall", -306.6, 451.0, 1.55, scale=1.5)
    put("chute_well_serpent_hole", -307.5, 405.0)
    put("serpent_head", -307.35, 404.1, 1.9, scale=1.15)
    put("torch_wall", -308.4, 412.0, 1.55, scale=1.6)
    for x, y, e in ((-307.5, 466.0, 1.8), (-307.0, 452.5, 1.5), (-307.3, 409.0, 2.0), (-291.0, 448.0, 1.5), (-291.0, 470.0, 1.0)):
        lit(x, y, FIRE, e, 10.0, flicker=True)
    # the collapse, 404 .. 419, east: the treasure room
    put("templo_sun_stone", -288.4, 409.2, -5.0, scale=0.8, rot=9.0)
    lit(-289.8, 411.0, GOLDEN, 3.0, 11.0, -1.4, flicker=True)
    lit(-290.5, 411.0, "#FFB040", 1.3, 9.0, 3.8, flicker=True)

    # ------------------------------------------------ THE GARDEN, 384 .. 262
    put("chute_well_back_jardin", -300.0, 256.0, size=(12.4, 129.0, 4.7), tone="back3")
    lit(-290.6, 391.0, GREEN, 1.3, 11.0)
    put("chute_well_breach", -307.5, 391.0)
    lit(-307.5, 391.5, GREEN, 1.5, 9.0)
    put("chute_well_jardin_east", -290.0, 284.0, size=(9.0, 78.0, 2.4))
    for x, y, e in ((-291.0, 353.0, 1.5), (-290.5, 324.0, 1.3), (-290.4, 293.0, 1.8), (-309.5, 336.0, 1.1), (-309.0, 304.0, 1.1), (-309.0, 358.0, .9), (-289.8, 386.0, 1.0), (-309.2, 283.0, 1.2)):
        lit(x, y, GREEN, e, 10.0)
    # the great eye, 350, west: it watches you by
    put("chute_well_eye", -309.9, 349.6, 0.0)
    A.look_at_climber("chute_well_eye", (-309.9, 349.6), slide=0.25, within=40.0, turn=0.5, rate=5.0)
    put("chute_well_eyelid", -309.9, 350.5, 0.0)
    A.follow("chute_well_eyelid", (-309.9, 350.5), None, "slide", to=(0.0, -0.9), period=6.5, phase=1.0)
    lit(-309.9, 349.6, "#D6FF8A", 2.0, 9.0)
    put("chute_well_flowers", -310.0, 338.0)
    lit(-309.9, 337.0, "#F4D0E0", 1.6, 8.0, 5.2)
    put("chute_well_perch", -310.4, 304.0)
    put("jardin_party_bug", -310.5, 303.6, 2.5, scale=2.0)
    lit(-310.4, 306.0, "#D6FFC0", 1.5, 8.0, 5.0)
    # the bells, 331 .. 345, east
    put("chute_well_bells", -290.4, 334.0)
    lit(-290.4, 339.0, "#8CF0C8", 2.0, 11.0)
    # the frogs' hollow, 315 .. 325, west
    put("chute_well_hut", -309.8, 316.4)
    put("jardin_pod_lamp", -308.1, 323.4, -0.4, scale=1.9)
    put("jardin_pod_lamp", -312.3, 322.6, -0.4, scale=1.5)
    lit(-309.7, 318.0, "#FFD28A", 1.7, 7.0, 2.6)
    put("jardin_big_bug", -290.2, 318.95, 2.5, scale=1.9, rot=4.0)
    lit(-290.8, 322.0, "#8CF0C8", 2.0, 9.0, 5.0)
    lit(-309.7, 320.5, GREEN, 1.5, 10.0)
    # the pod, 302 .. 310, east
    put("chute_well_pod", -290.4, 306.0)
    lit(-290.4, 306.0, "#E6F0B0", 1.7, 11.0, 5.0)
    # the snail, 289, west
    put("jardin_snail_asleep", -310.2, 288.5, 1.5, scale=2.1)
    put("chute_well_snail_head", -308.1, 288.35, 2.3, scale=1.15)
    lit(-309.6, 291.5, GREEN, 1.6, 10.0)

    # ------------------------------------------------ THE CRYSTAL CAVE, 262 .. 176
    put("chute_well_back_gruta", -300.0, 168.0, size=(12.4, 94.0, 4.7), tone="back3")
    put("chute_well_seam_gruta", -300.0, 268.0)
    put("chute_well_seam_break", -300.0, 266.0, 0.045)
    put("chute_well_skull", -309.6, 229.0)
    lit(-304.6, 247.5, VIOLET, 1.4, 7.0, 0.8)
    put("chute_well_gruta_dress", -300.0, 215.0, -0.025, size=(28.0, 62.0, 3.0))
    lit(-309.4, 229.0, "#D6CCFF", 0.9, 8.0)
    lit(-290.8, 201.8, "#F0DCF4", 1.3, 8.0, 5.4)
    put("chute_well_flytrap", -310.0, 283.5)
    lit(-309.8, 283.6, "#E6C8D8", 1.9, 8.0, 5.6)
    put("chute_well_rose", -300.0, 208.0)
    put("chute_well_ammonite", -290.5, 201.5)
    lit(-308.6, 198.0, "#E8D8D0", 1.0, 6.0)
    for x, y in ((-291.4, 214.0), (-310.2, 221.6)):
        lit(x, y, "#F4C0E4", 1.4, 6.5)
    lit(-304.0, 258.0, VIOLET, 1.4, 7.0, 0.8)
    put("chute_well_gruta_east", -290.0, 176.0, size=(9.4, 80.0, 4.0))
    lit(-290.0, 252.0, VIOLET, 1.8, 11.0)
    lit(-290.8, 223.0, "#C9B4FF", 1.9, 11.0, 4.6)
    lit(-290.2, 192.5, VIOLET, 2.0, 11.0)
    put("chute_well_gruta_fan", -309.5, 208.0)
    put("chute_well_gruta_more", -300.0, 215.0, -0.05, size=(28.0, 62.0, 4.0))
    for x, y, e in ((-290.5, 238.0, 1.5), (-290.5, 208.0, 1.6), (-308.0, 227.0, 1.5), (-308.6, 194.5, 1.6), (-308.0, 254.0, 1.0), (-308.0, 240.0, .8)):
        lit(x, y, VIOLET, e, 10.0)
    lit(-309.6, 208.5, VIOLET, 2.0, 11.0)
    put("chute_well_shrooms", -309.8, 182.0)
    put("gruta_crystal_mushroom_a", -310.6, 182.05, 2.5, scale=2.3)
    put("gruta_crystal_mushroom_b", -308.0, 182.0, 2.95, scale=2.2)
    put("gruta_crystal_mushroom_b", -312.6, 182.3, 2.2, scale=1.5, flip=True)
    lit(-310.0, 185.0, "#E0CCFF", 1.4, 8.0)
    for x, y in ((-296.0, 243.0), (-304.0, 217.5), (-296.0, 207.5)):
        lit(x, y, VIOLET, 1.2, 7.0, 1.6)

    # ------------------------------------------------ THE BLACK WATERS, 176 .. 84
    put("chute_well_aguas_west", -310.0, 141.0, size=(8.3, 38.0, 3.6))
    put("chute_well_aguas_east", -290.0, 141.0, size=(8.9, 37.0, 4.2))
    lit(-309.9, 154.0, TEAL, 1.9, 11.0)
    put("chute_well_lamp", -313.0, 157.4, 2.2, scale=2.2, flip=True)
    put("chute_well_lamp", -307.35, 152.6, 2.2, scale=2.0)
    A.effect("waterfall", (-292.1, 139.6, -288.7, 160.4), x=-290.4, head=0.5, width=3.4, z=1.75)
    lit(-290.4, 166.0, TEAL, 2.0, 11.0, 5.0)
    lit(-290.4, 150.0, TEAL, 1.3, 9.0)
    put("chute_well_back_aguas", -300.0, 140.0, size=(12.3, 31.0, 5.0), tone="back3")
    put("chute_well_spout", -291.2, 136.5, 0.5)
    put("chute_well_spillways", -300.0, 105.0, 0.015, size=(25.0, 48.0, 3.0))
    put("chute_well_foam", -300.0, 106.0)
    put("chute_well_works_more", -300.0, 130.0)
    lit(-310.0, 170.6, "#8CF0D8", 1.7, 8.0, 4.6)
    lit(-292.0, 91.5, TEAL, 1.9, 9.0, 5.4)
    put("chute_well_lamp", -309.6, 109.7, 1.35, scale=2.1)
    lit(-309.4, 110.4, TEAL, 2.2, 10.0)
    put("chute_well_mosaic", -291.6, 107.4)
    put("chute_well_lamp", -296.7, 110.9, 2.0, scale=2.1)
    lit(-292.0, 108.5, "#C8F4EA", 2.0, 10.0, 5.4)
    lit(-308.4, 86.5, TEAL, 1.7, 9.0, 5.0)
    A.effect("waterfall", (-292.2, 128.6, -290.2, 134.2), x=-291.2, head=0.4, width=2.0, z=2.7)
    put("chute_well_pipes", -309.4, 135.0, 0.75)
    put("chute_well_lamp", -312.6, 136.8, 2.2, scale=2.0, flip=True)
    for x, y, e in ((-309.4, 135.5, 1.8), (-304.6, 157.0, 1.0), (-295.6, 148.0, 1.0), (-309.0, 168.5, 1.2), (-309.0, 119.5, 1.3), (-308.5, 112.0, 1.2), (-291.0, 123.0, 1.2)):
        lit(x, y, TEAL, e, 10.0)
    lit(-291.2, 136.5, "#8CF0C8", 2.0, 10.0, 6.0)
    put("chute_well_aguas_low", -300.0, 83.0, size=(29.0, 27.0, 4.0))
    A.effect("waterfall", (-309.5, 85.0, -307.3, 98.4), x=-308.4, head=0.4, width=2.2, z=3.1)
    lit(-308.4, 99.5, TEAL, 1.9, 11.0, 5.5)
    put("aguas_frog_door", -291.2, 95.4, 1.5, scale=2.2)
    put("aguas_presa_frog", -293.0, 96.4, 2.3, scale=1.7)
    put("chute_well_lamp", -295.6, 101.3, 2.1, scale=2.2, flip=True)
    lit(-292.0, 98.5, TEAL, 1.9, 10.0)
    for x, y in ((-306.5, 89.0), (-293.5, 89.5), (-306.5, 108.0), (-293.5, 107.0)):
        lit(x, y, TEAL, 1.2, 9.0)

    # ------------------------------------------------ THE WHOLE FRAME, whoever's wall it is (Parker's bar, second pass)
    # (dressing and light over the finished areas' bare old walls; each light has its source in sight; nothing a climber could take for a hold)
    put("chute_well_door_moss", -300.0, 325.0, size=(28.0, 113.0, 2.4))
    put("torch_wall", -311.9, 387.6, 1.45, scale=1.6)
    lit(-311.5, 389.0, FIRE, 1.7, 9.0, 3.6, flicker=True)
    put("torch_wall", -316.3, 379.0, -8.76, scale=1.7)             # (far back in the temple's hall, as a5's own at 369)
    lit(-316.2, 380.2, FIRE, 2.6, 9.0, -6.2, flicker=True)
    lit(-290.8, 380.4, "#8CF0C8", 2.0, 9.0)                      # the caps on the great boulder
    lit(-311.8, 370.6, FIRE, 2.4, 9.0, -6.2, flicker=True)        # a5's own torch, seen at 369
    lit(-289.6, 372.6, GREEN, 1.6, 9.0, -2.6)                    # a4's pod lamp
    lit(-291.6, 283.0, "#D8F09A", 1.9, 9.0, 4.0)                 # the lamp pods
    lit(-288.4, 274.0, "#8CE0D0", 2.6, 11.0, -2.6)                # a4's great bells
    put("chute_well_seam_faces", -300.0, 255.0, 0.04, size=(29.0, 13.0, 3.4))
    lit(-308.1, 257.2, "#C9B4FF", 1.0, 8.0, 4.2)                 # the hollow
    lit(-290.4, 257.6, VIOLET, 3.2, 10.0, 3.6)
    lit(-309.4, 266.4, "#9CF0D8", 2.0, 8.0, 0.4)                 # a3's small lit caps on the sill
    put("chute_well_cave_face", -308.0, 248.0)
    lit(-307.8, 250.6, VIOLET, 1.1, 8.0, 4.2)
    put("chute_well_tiles", -312.9, 125.2, flip=True)
    put("chute_well_lamp", -309.6, 122.7, -5.35, scale=2.0, flip=True)
    lit(-310.6, 124.2, "#B8F0E4", 1.8, 9.0, -2.6)
    lit(-289.6, 122.9, TEAL, 2.8, 8.5, -3.4)                     # a2's own lamp over the blind arch
    put("chute_well_porthole", -310.6, 117.5)
    lit(-310.6, 117.5, "#8CF0D8", 1.9, 7.0, -2.8)
    put("chute_well_mains_low", -308.5, 111.0)
    put("chute_well_lamp", -291.6, 115.4, -5.35, scale=2.2)      # under the launch ledge, on the far wall
    lit(-290.7, 115.3, TEAL, 2.4, 8.0, -3.2)
    put("chute_well_lock_face", -289.0, 87.0)
    put("chute_well_lamp", -304.3, 88.4, 2.0, scale=2.0)
    put("chute_well_lamp", -292.9, 88.8, 2.2, scale=2.0, flip=True)
    lit(-304.8, 87.2, TEAL, 1.6, 7.0)
    put("chute_well_mine_peg", -309.8, 78.0)
    put("gruta_camp_lantern", -309.0, 77.9, 2.6, scale=2.0)
    lit(-309.4, 78.6, "#FFB868", 2.2, 8.0, 5.0, flicker=True)
    lit(-293.4, 86.4, TEAL, 2.0, 8.0)
    lit(-290.2, 63.2, "#FFB868", 1.8, 9.0, 3.4, flicker=True)    # a1's own lanterns, 62.9 and 71.6
    lit(-294.4, 71.6, "#FFB868", 1.3, 7.0, 3.0, flicker=True)
    # THE RAMP TO THE LIFEBUOY is a1's bare slick solid, and drew as one blank board. Its look is here; for the solid to give way to it, a1 must name
    # the skin (RESUME_WELL.md, "For the wiring").
    put("chute_well_ramp", -292.85, 48.2)
    put("gruta_camp_lantern", -288.95, 56.6, -0.9, scale=1.8)
    lit(-290.2, 53.8, "#FFB868", 2.2, 12.0, 3.4, flicker=True)

    # ------------------------------------------------ THE MINE, 84 .. -45, the west wall
    put("chute_well_mine_adit", -309.8, 70.0)
    put("minecart", -309.5, 70.35, 2.42, scale=1.15, rot=-5.0)
    put("gruta_camp_lantern", -307.15, 72.6, 3.0, scale=2.2)
    lit(-308.6, 73.0, "#FFC68A", 1.8, 10.0, flicker=True)
    put("chute_well_mine_trough", -309.4, 65.0)
    put("mina_tool_rack", -308.75, 47.5, 1.7, scale=1.85)
    put("gruta_camp_lantern", -306.75, 47.55, 2.4, scale=2.0)
    lit(-308.2, 49.6, "#FFC68A", 1.8, 7.0, 4.8)
    put("chute_well_mine_fall", -309.4, -36.0)
    put("dsc_mouth_pug_board", -310.8, -37.3, 2.75, scale=2.3, rot=-7.0, tint="#E2D2B4")
    lit(-309.2, -35.6, "#FFC68A", 0.9, 7.0, 5.0)
    put("chute_well_mine_vein", -309.8, 54.0)
    lit(-309.8, 54.5, "#FFD8A0", 1.3, 10.0)
    lit(-308.4, 25.4, "#FFB868", 1.4, 7.0)
    put("chute_well_mine_cart", -309.5, 33.0)
    put("chute_well_mine_signs", -309.5, 0.0)
    put("chute_well_mine_more", -309.4, 20.0, size=(8.0, 108.0, 2.0))
    put("dsc_shrine", -309.3, -9.6, 1.75, scale=1.75, tint="#C9AC86")
    lit(-309.3, -7.6, "#FFC070", 1.2, 9.0, flicker=True)
    for x, y in ((-310.3, 18.6), (-312.2, 12.4), (-311.4, -34.0)):
        put("gruta_camp_lantern", x, y, 2.3, scale=2.0)
        lit(x, y + 0.6, "#FFB868", 1.9, 8.0, 4.0, flicker=True)
    put("minecart", -309.2, 30.6, 2.9, scale=1.4, rot=62.0)
    for x, y, e in ((-309.5, 63.5, 1.0), (-309.5, 43.0, 1.2), (-309.5, 20.0, 1.1), (-309.5, -6.0, 1.2), (-309.5, -33.0, 1.0)):
        lit(x, y, "#FFC68A", e, 11.0)
    lit(-310.0, 33.0, "#FFC68A", 1.6, 10.0, flicker=True)
    put("chute_well_mine_cage", -309.8, 8.0)
    lit(-309.8, 8.5, "#FFC68A", 1.8, 10.0, flicker=True)
    put("chute_well_mine_boards", -309.8, -22.0)
    put("gruta_camp_lantern", -312.0, -18.6, 2.9, scale=2.0)
    lit(-310.6, -18.5, "#FFC68A", 1.8, 10.0, flicker=True)

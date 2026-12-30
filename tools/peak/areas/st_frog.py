"""THE FROGS' SLIDE, 1003 down to 757 m: out of the oasis, under the summit, down behind the storm ridge and the glacier, under its pool.
Its look for st.py (docs/peak/playtest/CHUTES_1216.md): st.py loads this file. Never run by itself: run st.py.
SKINS: (stem, origin, stand-in size, [(x0, y0, x1, y1) boxes]): a slick st solid lying whole in a box wears the stem.
DROP: the stems of st's own list this file replaces whole. dress(A): everything else (decos, lights, effects, cards).

The rock, the hollows in it, the frogs' tiles and the water's bed are six models drawn by one rule from the slide's own line (Top Dog Kit,
source/chute_frog_gen.py; its HOLES are the rooms dressed here). The record: docs/peak/quality/st/RESUME_FROG.md."""
ROCK = [("chute_frog_flank", (-455.0, 976.0), (14.0, 42.0, 2.5)), ("chute_frog_cellar", (-420.0, 918.0), (90.0, 80.0, 6.0)),
        ("chute_frog_storm", (-375.0, 880.0), (40.0, 50.0, 7.0)), ("chute_frog_ice", (-372.0, 827.0), (28.0, 90.0, 6.0)),
        ("chute_frog_pool", (-340.0, 768.0), (80.0, 45.0, 6.0))]
SKINS = [("chute_frog_mouth", (-465.0, 945.0), (56.0, 58.0, 5.0), [(-469.8, 754.0, -304.9, 1003.2)])]
DROP = ("st_frog_slide",)


def dress(A):
    for stem, at, size in ROCK:
        A.deco(stem, at[0], at[1], z=0.0, size=size, tone="slick", skin=True)

    def put(stem, x, y, z, s=1.0, rot=0.0, flip=False, tint=None):
        A.deco(stem, x, y, z=z, rot=rot, scale=s, flip=flip, skin=True, tint=tint)

    def hang(x, y, z, s=2.2):   # a lantern by its ring: y the beam it hangs from
        put("lantern_hang", x, y, z, s)

    # ------------------------------------------------ down the west flank, in the open air
    put("frog_sit", -443.45, 1000.3, 0.95, 4.6)                           # on the top of the frogs' arrow
    put("frog_cheer_tele", -450.2, 984.35, 1.45, 1.5)
    put("frog_stop", -448.5, 984.35, 1.35, 3.4, flip=True)
    put("flag_top_dog", -445.25, 987.55, 1.4, 1.6)
    put("chute_frog_snowfrog", -453.0, 972.75, 1.45, 1.35)
    put("cumbre_sign_frog_slide", -455.5, 965.2, 1.5, 3.8, rot=4)
    put("frog_rain_hat", -457.5, 961.15, 1.5, 4.4)
    put("chute_frog_arrow", -459.4, 952.2, 1.12, 1.15, rot=-38)          # over the mouth: this way down
    hang(-460.8, 953.0, 1.75, 2.0)
    # ------------------------------------------------ the mouth: the frogs' rest over the bend
    f = 944.67
    put("frog_tea", -447.9, f - 0.15, -0.1, 5.4)
    put("frog_asleep", -445.6, f - 0.15, 0.0, 5.0)
    hang(-446.4, 947.75, 0.2, 1.8)
    put("cumbre_towels", -461.9, 939.65, -0.3, 2.6)                       # towels for the way back up, and a duck
    put("float_duck", -459.9, 939.65, -0.2, 0.95)
    A.light(-461.0, 941.4, "#FFD9A0", 7.0, 0.9, z=2.4)
    A.light(-447.0, 946.2, "#FFB868", 8.0, 1.1, z=1.6, flicker=True)
    # ------------------------------------------------ the champions' cellar
    f = 930.74    # the trophy room, under the slide
    put("cumbre_trophy_heap", -452.0, f - 0.1, -0.1, 1.6)
    put("cumbre_trophy_cup", -453.3, f + 1.1, 0.3, 3.9, rot=-13)
    put("cumbre_trophy_medal", -449.3, f + 0.6, 0.55, 2.9, rot=14)
    put("cumbre_trophy_belt", -455.6, f, 0.4, 2.3, rot=8)
    A.light(-452.0, 933.8, "#FFC25E", 9.0, 2.0, z=2.0)
    f = 931.14    # the lost mask, over it
    put("chute_frog_mask", -428.5, f - 0.1, -0.05, 0.92, rot=-9)
    A.light(-428.0, 934.6, "#FFD9A0", 9.0, 1.5, z=2.4)
    f = 914.75    # the fight posters, a stadium lamp that fell and still burns
    put("chute_frog_posters", -429.0, f + 2.7, -1.05, 1.0, rot=-2)
    put("cumbre_floodlight", -435.9, f + 0.15, 0.3, 0.74, rot=-52)
    put("cumbre_weight_stack", -430.0, f - 0.02, -0.1, 1.0)
    A.light(-430.8, 917.6, "#FFE2A8", 10.0, 2.2, z=1.8, pulse={"per": 5.5, "lo": 0.45, "hi": 1.0, "ph": 0.0})
    put("chute_frog_bell", -417.2, 926.95, 0.0, 1.05, rot=5)              # the old ring bell, in a hole of its own
    A.light(-417.0, 925.4, "#FFC878", 11.0, 1.0, z=4.0)
    f = 914.56    # a champion of stone, down
    put("statue_champion_b", -410.9, f + 0.6, 0.1, 0.68, rot=-68, tint="#CDBFA8")
    A.light(-407.0, 918.0, "#FF9E6A", 9.0, 1.2, z=2.0)
    f = 906.5     # the champions' weights, rusting
    put("cumbre_gym_rack", -421.2, f, -1.2, 1.25)
    A.light(-421.0, 908.2, "#FFC98A", 8.0, 1.7, z=1.6)
    f = 897.95    # the old practice ring, half under
    put("cumbre_practice_ring", -410.6, f + 0.1, -1.3, 1.22, rot=12)
    A.light(-409.6, 901.6, "#FFD9A0", 11.0, 1.9, z=2.6)
    # the stadium's sign, fallen, what is left of it on its rail down the rock: ESTAD...
    for c, dx, dy, r in (("e", -1.2, 0.75, -20), ("s", 0.95, -0.35, -27), ("t", 3.05, -1.5, -22), ("a", 5.15, -2.6, -34), ("d", 7.3, -3.95, -25)):
        put("cumbre_letter_" + c, -404.9 + dx, 910.9 + dy, 0.0, 1.0, rot=r)
    f = 891.45    # a frog at the heavy bag
    put("cumbre_heavy_bag", -401.8, 895.45, -0.4, 1.35, rot=-7)
    put("frog_stop", -404.0, f, -0.2, 4.6)
    A.light(-402.6, 893.8, "#FFB070", 8.0, 1.7, z=1.8)
    f = 899.64    # the belt nobody claimed
    put("champion_belt", -388.3, 902.0, -2.1, 4.3, rot=4)
    put("frog_sit", -391.2, f, 0.1, 4.6)
    A.light(-388.4, 902.6, "#FFD070", 9.0, 2.2, z=1.2)
    # ------------------------------------------------ behind the storm ridge
    f = 883.65    # the lightning runs the frogs' television
    put("big_screen_tv", -388.6, f, -1.7, 1.25, rot=-3)
    put("pug_crest_peeling", -388.47, f + 1.73, -1.14, 0.82, rot=-3, tint="#CFE0FF")
    put("crate_pug_13", -391.8, f, -0.4, 1.0)
    put("frog_asleep", -391.8, f + 1.0, -0.4, 4.4)
    put("crate_pug_14", -385.9, f, -0.4, 1.0)
    put("frog_rain_hat", -385.9, f + 1.0, -0.4, 4.2, flip=True)
    A.light(-388.6, 886.4, "#BFD4FF", 8.0, 2.0, z=0.6, flicker=True)
    put("tormenta_line_post", -376.0, 873.8, -1.6, 2.1, rot=6)
    put("prayer_flag", -377.2, 877.75, -1.45, 1.75, rot=8)
    put("prayer_flag", -377.25, 875.95, -1.5, 1.6, rot=-4, tint="#FFE9A8")
    A.light(-380.2, 877.2, "#9FB4FF", 10.0, 0.6, z=0.6, pulse={"per": 3.7, "lo": 0.5, "hi": 1.8, "ph": 0.4, "on": 0.35})
    A.light(-364.6, 876.5, "#C9B6FF", 9.0, 1.4, z=3.0, pulse={"per": 4.3, "lo": 0.5, "hi": 1.0, "ph": 1.9})
    A.light(-366.6, 886.6, "#C9B6FF", 9.0, 1.3, z=3.4, pulse={"per": 4.3, "lo": 0.6, "hi": 1.0, "ph": 1.9})
    A.light(-379.0, 897.0, "#C9B6FF", 9.0, 1.2, z=3.2, pulse={"per": 5.1, "lo": 0.5, "hi": 1.0, "ph": 0.7})
    A.light(-380.6, 887.6, "#C9B6FF", 9.0, 1.0, z=3.2, pulse={"per": 4.7, "lo": 0.5, "hi": 1.0, "ph": 2.6})
    # ------------------------------------------------ behind the glacier
    put("tormenta_kite", -362.2, 862.6, 0.86, 3.3, rot=24, tint="#B9CAD8")                # what the lightning came down
    A.light(-363.6, 862.4, "#C9D6FF", 8.0, 0.8, z=2.8)
    put("chute_frog_mammoth", -380.0, 848.9, -2.1, 1.0, tint="#F2F6FA")
    put("glaciar_heap", -380.2, 848.6, -0.3, 1.5)
    A.light(-380.4, 853.6, "#DCEBFF", 9.0, 0.9, z=2.4)
    put("ice_axe", -363.4, 847.2, 0.95, 2.8, rot=34)
    f = 835.74
    put("chute_frog_sled", -364.4, f + 0.05, 0.8, 1.75, rot=-3)
    put("frog_cheer_tele", -364.7, f + 0.75, 0.82, 1.7)
    f = 836.45    # a frog fishing, and what he has caught
    put("frog_rain_hat", -382.1, f, 0.2, 5.2)
    put("chute_frog_koi", -378.5, f + 0.75, 0.32, 0.42, rot=80, tint="#C4D6E0")
    A.light(-380.0, 838.8, "#CFE8FF", 8.0, 0.9, z=2.4)
    put("chute_frog_boot", -363.8, 824.95, 0.8, 1.02, rot=4, tint="#E2EBF0")
    A.light(-363.8, 826.8, "#CFE8FF", 5.0, 0.8, z=2.6)
    f = 821.18
    put("chute_frog_igloo", -381.0, f - 0.1, -2.2, 1.12)
    put("frog_blanket", -377.0, f, 0.1, 4.8)
    A.light(-379.6, 822.4, "#FFB25A", 8.0, 2.0, z=0.9, flicker=True)
    f = 806.65
    put("chute_frog_yeti", -364.2, f - 0.05, 0.72, 1.02, tint="#DCE6EC")
    put("pinata", -380.4, 797.4, -0.4, 3.3, rot=-8, tint="#CFE3EE")
    A.light(-380.4, 797.0, "#8FE0FF", 9.0, 1.2, z=1.6)
    f = 795.15    # somebody's last camp
    put("camp_bedroll", -364.6, f, 0.95, 1.75, tint="#D3E2EA")
    put("campfire_cold", -362.0, f, 0.9, 1.15, tint="#D3E2EA")
    put("glaciar_lantern_hook", -365.9, f + 1.7, 0.6, 2.4, rot=4)
    A.light(-363.8, 797.0, "#CFE8FF", 6.0, 0.8, z=2.6)
    # ------------------------------------------------ under the glacier's pool
    put("chute_frog_legs", -363.6, 787.75, 0.95, 1.0)
    A.light(-363.4, 787.0, "#8FF0FF", 9.0, 0.8, z=2.8)
    f = 769.51    # the frogs' rest by lantern light
    put("frog_sit", -378.0, f, -0.9, 5.6)
    put("frog_asleep", -374.4, f, -0.5, 5.4, flip=True)
    put("aguas_works_lantern_hang", -376.1, 774.8, -0.7, 2.2)
    A.light(-376.2, 772.0, "#FFB25A", 9.0, 2.6, z=0.8, flicker=True)
    put("chute_frog_diver", -354.6, 775.4, 0.95, 1.32, rot=-9)
    A.light(-354.6, 777.6, "#8FF0FF", 12.0, 0.9, z=3.6)
    f = 761.2
    put("float_duck", -348.6, f, -0.6, 1.7)
    put("float_lifesaver", -345.2, f + 0.05, -0.1, 1.7)
    put("frog_sit", -345.2, f + 0.3, -0.15, 5.0)
    put("float_beachball", -342.6, f, -0.7, 1.5, rot=12)
    A.light(-345.6, 763.4, "#A8F4FF", 9.0, 1.5, z=1.6)
    A.light(-343.0, 768.0, "#7FC8FF", 20.0, 0.9, z=7.0)
    put("chute_frog_koi", -331.8, 769.1, 2.3, 1.1, rot=-8)
    put("chute_frog_koi", -327.6, 768.2, 2.34, 0.8, rot=6, flip=True)
    A.light(-330.2, 769.2, "#8FF0FF", 11.0, 1.1, z=5.4)
    f = 758.65    # one who found a puddle of his own
    put("frog_soak_b", -333.6, f - 0.02, -0.4, 7.0)
    put("cumbre_towels", -331.6, f, -0.9, 1.5)
    hang(-332.9, 761.5, 0.1, 1.9)
    A.light(-333.6, 760.2, "#FFC88A", 6.0, 1.5, z=1.4, flicker=True)
    f = 754.54
    put("chute_frog_splash", -320.9, f + 2.5, 0.1, 1.1, rot=-4)
    put("frog_stop", -324.4, f, 0.45, 3.4)
    A.light(-321.2, 757.4, "#FFD890", 9.0, 1.6, z=2.0)
    A.light(-320.0, 764.0, "#7FC8FF", 20.0, 1.0, z=7.0)
    A.light(-308.0, 761.0, "#7FC8FF", 12.0, 1.0, z=4.0)
    put("frog_cheer_tele", -314.9, 763.7, 2.6, 1.45)                    # the last one to wave you off, his lantern over the way out
    hang(-316.95, 763.5, 2.95, 2.0)
    A.light(-316.6, 762.9, "#FFC070", 6.0, 1.4, z=4.0, flicker=True)

    # ------------------------------------------------ what moves (the viewer shows none of it)
    # THE RUN OF WATER: the models paint its bed (z -0.46 and back); over it a thin running sheet, the same line, behind the rider.
    W = 1.3 - 0.15          # its middle, off the slide's own middle toward the floor (the west wall where the slide drops straight)
    line = [(-465.3, 957.0), (-465.3, 953.0), (-463.2, 949.4), (-456.0, 946.4), (-388.0, 892.2), (-378.6, 888.8), (-374.2, 885.4), (-372.4, 881.3), (-372.0, 876.0),
            (-372.0, 850.0), (-372.0, 788.0), (-371.6, 783.0), (-370.4, 778.6), (-368.0, 775.2), (-364.5, 772.9), (-360.0, 771.4), (-306.02, 758.5)]     # (st.py's FROG_SLIDE)
    floor = []
    for i, (x, y) in enumerate(line):
        (ax, ay), (bx, by) = line[max(0, i - 1)], line[min(len(line) - 1, i + 1)]
        n = ((bx - ax) ** 2 + (by - ay) ** 2) ** 0.5
        floor.append((round(x + (by - ay) / n * W, 3), round(y - (bx - ax) / n * W, 3)))
    flank = [(-448.75, 999.1), (-454.15, 986.05), (-456.55, 980.45), (-459.85, 970.45), (-462.15, 962.05), (-464.1, 957.4)]
    for pts in (flank, floor[:6], floor[5:10], floor[9:12], floor[11:]):
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        A.effect("waterfall", (min(xs) - 0.1, min(ys), max(xs) + 0.1, max(ys)), path=pts, width=0.3, speed=8.0, through=True, mist=False, quiet=True, z=-0.455)
    A.effect("snow", (-470.0, 960.0, -446.0, 1000.0), z=1.6, density=0.35)
    A.effect("dust", (-456.0, 931.0, -447.0, 936.5), z=0.8, density=1.4)
    A.effect("dust", (-413.5, 898.5, -406.0, 902.5), z=0.2, density=1.4)
    A.effect("snow", (-384.0, 874.5, -376.0, 880.5), z=-1.2, density=1.6)
    A.effect("drips", (-383.5, 792.5, -377.0, 800.5), z=-0.8, density=0.8)
    A.effect("drips", (-349.5, 761.5, -341.0, 764.5), z=-0.6, density=0.8)
    for at in ((-377.2, 877.75), (-377.25, 875.95)):
        A.follow("prayer_flag", at, None, "sway", amp=7, period=1.7 if at[1] > 877 else 2.1, phase=0.3)
    for x, y in ((-450.2, 985.0), (-403.8, 892.0), (-364.7, 837.5), (-345.2, 762.4), (-324.4, 755.2)):
        A.sound("frog_croak", (x, y), "near", r=9.0, db=-7.0)

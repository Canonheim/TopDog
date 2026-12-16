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
    put("frog_cheer_tele", -450.3, 984.35, 1.45, 1.5)
    put("frog_stop", -448.2, 984.35, 1.3, 3.4, flip=True)
    put("flag_top_dog", -446.4, 985.8, 1.25, 1.7)
    put("chute_frog_snowfrog", -453.2, 971.75, 1.3, 1.35)
    put("cumbre_sign_frog_slide", -455.5, 965.2, 1.5, 3.8, rot=4)
    put("frog_rain_hat", -452.6, 961.75, 1.5, 4.2)
    put("chute_frog_arrow", -459.4, 952.2, 1.12, 1.15, rot=-38)          # over the mouth: this way down
    hang(-460.8, 953.0, 1.75, 2.0)
    # ------------------------------------------------ the mouth: the frogs' rest over the bend
    f = 944.67
    put("frog_tea", -448.8, f, -0.1, 5.4)
    put("frog_cheer_tele", -446.3, f, 0.1, 1.35)
    hang(-446.9, 948.35, 0.0, 2.0)
    put("cumbre_towels", -450.0, f, -0.6, 1.3)
    A.light(-447.0, 946.2, "#FFB868", 8.0, 1.3, z=1.6, flicker=True)
    # ------------------------------------------------ the champions' cellar
    f = 930.74    # the trophy room, under the slide
    put("cumbre_trophy_heap", -452.2, f - 0.1, -0.1, 1.6)
    put("cumbre_trophy_cup", -453.6, f + 1.1, 0.3, 3.9, rot=-13)
    put("cumbre_trophy_medal", -449.6, f + 0.6, 0.55, 2.9, rot=14)
    put("cumbre_trophy_belt", -456.0, f, 0.4, 2.3, rot=8)
    A.light(-452.0, 933.8, "#FFC25E", 9.0, 2.0, z=2.0)
    put("cumbre_letter_a", -437.2, 940.2, -0.35, 1.35, rot=17)
    f = 931.14    # the lost mask, over it
    put("chute_frog_mask", -428.5, f - 0.5, -0.05, 0.9, rot=-9)
    put("cumbre_trophy_cup", -432.0, f + 0.1, 0.55, 1.7, rot=66)
    A.light(-428.0, 934.6, "#FFD9A0", 9.0, 1.5, z=2.4)
    put("pennant_line", -441.2, 925.6, 1.12, 1.25, rot=-34)
    f = 914.75    # the fight posters, a stadium lamp that fell and still burns
    put("chute_frog_posters", -429.2, f + 2.75, -1.05, 1.0, rot=-3)
    put("cumbre_floodlight", -437.4, f + 0.3, 0.35, 0.88, rot=-62)
    put("cumbre_weight_stack", -427.9, f, 0.1, 1.2)
    A.light(-430.8, 917.6, "#FFE2A8", 10.0, 2.2, z=1.8, pulse={"per": 5.5, "lo": 0.45, "hi": 1.0, "ph": 0.0})
    put("cumbre_letter_s", -416.4, 925.0, -0.35, 1.3, rot=-21)
    f = 914.56    # a champion of stone, down
    put("statue_champion_b", -410.6, f + 0.65, 0.1, 0.68, rot=-64)
    put("cumbre_heavy_bag", -404.4, 919.6, 0.2, 1.15, rot=4)
    A.light(-407.0, 918.0, "#FF9E6A", 9.0, 1.4, z=2.0)
    put("cumbre_bell", -420.2, 911.6, -0.35, 1.2, rot=-24)
    f = 896.46    # the old practice ring, half under
    put("cumbre_practice_ring", -410.2, f - 0.1, -1.2, 1.25, rot=5)
    put("ticket_booth", -405.6, f, -2.6, 1.1, rot=-4)
    A.light(-410.0, 899.6, "#FFC98A", 10.0, 1.8, z=1.4)
    put("cumbre_letter_t", -396.6, 909.2, -0.35, 1.3, rot=24)
    f = 899.64    # the belt nobody claimed
    put("champion_belt", -388.3, 902.0, -2.4, 4.4, rot=4)
    put("frog_cheer_tele", -391.0, f, 0.1, 1.2)
    A.light(-388.4, 902.6, "#FFD070", 9.0, 2.2, z=1.2)
    put("cumbre_trophy_cup", -402.0, 892.2, -0.2, 5.4, rot=-31)
    # ------------------------------------------------ behind the storm ridge
    put("tormenta_balloon", -391.4, 883.6, -2.0, 0.86, rot=-40)          # the weather station's, come down here
    put("tormenta_sandbag", -386.9, 883.75, -0.4, 1.5)
    A.light(-388.6, 886.4, "#B7B0FF", 9.0, 1.7, z=1.6)
    put("tormenta_line_post", -376.4, 873.8, -1.6, 2.1, rot=6)
    put("tormenta_wind_sock", -378.4, 876.4, -1.4, 1.75, rot=-8)
    put("prayer_flag", -383.0, 879.4, -1.5, 1.7, rot=-12)
    A.light(-380.2, 877.2, "#9FB4FF", 10.0, 0.8, z=0.6, pulse={"per": 3.7, "lo": 0.5, "hi": 1.6, "ph": 0.4, "on": 0.35})
    A.light(-364.6, 876.5, "#C9B6FF", 8.0, 1.4, z=2.2, pulse={"per": 4.3, "lo": 0.5, "hi": 1.0, "ph": 1.9})
    A.light(-379.0, 897.0, "#C9B6FF", 7.0, 1.3, z=2.2, pulse={"per": 5.1, "lo": 0.5, "hi": 1.0, "ph": 0.7})
    A.light(-380.6, 887.6, "#C9B6FF", 7.0, 1.2, z=2.2, pulse={"per": 4.7, "lo": 0.5, "hi": 1.0, "ph": 2.6})
    # ------------------------------------------------ behind the glacier
    put("tormenta_kite", -363.4, 862.1, 0.98, 3.4, rot=24)                # what the lightning came down
    A.light(-363.6, 862.4, "#C9D6FF", 8.0, 0.9, z=2.6)
    put("chute_frog_mammoth", -380.5, 848.9, -2.1, 1.12, tint="#C4DCEA")
    put("glaciar_heap", -380.2, 848.6, -0.3, 1.5)
    put("tally_marks_ice", -365.4, 850.4, 1.02, 3.2, rot=5)
    put("ice_axe", -363.2, 848.2, 1.1, 2.6, rot=-38)
    f = 835.74
    put("chute_frog_sled", -364.4, f + 0.05, 0.8, 1.75, rot=-3)
    put("frog_cheer_tele", -364.7, f + 0.75, 0.82, 1.7)
    put("tele_pennant_line_frozen", -380.2, 839.6, 1.15, 1.2, rot=7)
    f = 821.18
    put("glaciar_frog_hole", -381.6, f - 0.1, -2.6, 1.0)
    put("frog_blanket", -377.6, f, -0.4, 4.8)
    put("cumbre_sign_frog_pool", -384.0, f + 0.9, -0.7, 1.9, rot=-6)
    put("flag_top_dog", -380.2, f + 3.6, -2.7, 1.7, rot=3)
    A.light(-380.4, 823.0, "#FFB25A", 8.0, 2.0, z=0.4, flicker=True)
    put("glove_frozen", -364.4, 825.2, 1.0, 7.0, rot=-8)
    f = 806.65
    put("chute_frog_yeti", -364.2, f - 0.05, 0.72, 1.02, tint="#DCE6EC")
    put("rope_coil_frozen", -380.8, 810.6, 1.0, 3.4, rot=6)
    put("pinata", -380.4, 797.4, -0.4, 3.3, rot=-8, tint="#CFE3EE")
    A.light(-380.4, 797.0, "#8FE0FF", 9.0, 1.2, z=1.6)
    put("glaciar_lantern_hook", -363.0, 802.6, 0.9, 3.0, rot=6)          # a lamp nobody came back for
    A.light(-363.6, 800.8, "#BFE6FF", 7.0, 1.1, z=2.6)
    # ------------------------------------------------ under the glacier's pool
    put("chute_frog_legs", -363.6, 788.6, 0.95, 1.3)
    A.light(-363.4, 787.4, "#8FF0FF", 9.0, 0.9, z=2.8)
    f = 769.51    # the frogs' rest by lantern light
    put("frog_sit", -378.0, f, -0.9, 5.6)
    put("frog_rain_hat", -374.2, f, -0.5, 4.6, flip=True)
    hang(-376.1, 773.6, -0.6, 2.4)
    put("cumbre_towels", -379.8, f, -1.6, 1.6)
    A.light(-376.2, 771.2, "#FFB25A", 8.0, 2.0, z=0.8, flicker=True)
    put("chute_frog_diver", -354.6, 775.4, 0.95, 1.4, rot=-9)
    A.light(-354.6, 777.6, "#8FF0FF", 10.0, 1.2, z=2.6)
    f = 760.65
    put("float_duck", -347.6, f, -0.6, 1.8)
    put("float_innertube", -344.0, f + 0.1, -0.1, 1.7)
    put("frog_cheer_tele", -344.0, f + 0.35, -0.15, 1.3)
    put("float_lifesaver", -341.0, f, -0.9, 1.7, rot=12)
    A.light(-344.4, 762.4, "#A8F4FF", 9.0, 1.5, z=1.6)
    A.light(-341.0, 770.0, "#7FDFFF", 12.0, 1.1, z=4.0)
    put("chute_frog_koi", -331.6, 769.9, 2.3, 1.2, rot=-8)
    put("chute_frog_koi", -327.4, 768.7, 2.34, 0.85, rot=6, flip=True)
    A.light(-330.2, 769.8, "#8FF0FF", 10.0, 1.4, z=4.4)
    f = 754.54
    put("chute_frog_splash", -321.2, f + 2.5, 0.1, 1.12, rot=-4)
    put("frog_stop", -325.3, f, 0.2, 3.2)
    A.light(-321.2, 757.4, "#FFD890", 9.0, 1.6, z=2.0)
    A.light(-318.0, 766.0, "#8FE8FF", 11.0, 1.4, z=4.0)
    A.light(-309.0, 761.4, "#8FE8FF", 9.0, 1.3, z=3.0)

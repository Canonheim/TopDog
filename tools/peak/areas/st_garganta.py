"""LA GARGANTA AND EL TOBOGAN, 574 down to 174 m: the cliffs' throat, the garden, the crystal cave, the black waters.
Its look for st.py (docs/peak/playtest/CHUTES_1216.md): st.py loads this file. Never run by itself: run st.py.
SKINS: (stem, origin, stand-in size, [(x0, y0, x1, y1) boxes]): a slick st solid lying whole in a box wears the stem.
DROP: the stems of st's own list this file replaces whole. dress(A): everything else (decos, lights, effects, cards).
The models: Top Dog Kit/source/chute_garg.py (chute_kit.py's shapes). The record: docs/peak/quality/st/RESUME_GARGANTA.md"""
import math

SKINS = [("chute_garg_crystal", (-195.0, 235.0), (90.0, 80.0, 8.0), [(-267.7, 171.5, -165.3, 399.2)])]   # (El Tobogan's walls, whole; a4's tobogan_wall keeps the garden's west stretch)
DROP = ("st_tobogan_low",)

X = lambda y: -230.0 + (574.0 - y) * 50.0 / 174.0     # the throat's slide, its line


def tx(y):
    """the slide tube's middle"""
    P = [(-177, 399), (-177, 380), (-174, 330), (-171, 280), (-172, 252)]
    for (x0, y0), (x1, y1) in zip(P, P[1:]):
        if y1 <= y <= y0:
            return x0 + (x1 - x0) * (y0 - y) / (y0 - y1)
    return -172 - (252 - y) * 90 / 74.0


def run(y, s=0.0):
    """beside the long run: s metres below its middle (minus: above)"""
    k = math.hypot(90, 74)
    return tx(y) + 74 / k * s, y - 90 / k * s


def dress(A):
    def put(stem, x, y, z=0.0, size=(4.0, 4.0, 1.0), **kw):
        A.deco(stem, x, y, z=z, size=size, tone="slick", skin=True, **kw)

    # ---- THE THROAT, in the open air. Its west side: st 74's chute, its board and its stem out (st.py names the stem on the solid)
    A.drop_decos({"st_garganta_scree"})
    for s in A.solids:
        if s.get("skin") == "st_garganta_scree":
            s["skin"] = "chute_garg_throat"
    put("chute_garg_throat", -205.0, 486.0, size=(80.0, 184.0, 6.4))
    put("chute_garg_stacks", -190.0, 455.0, size=(20.0, 100.0, 12.0))
    put("chute_garg_fang", -164.0, 430.0, size=(26.0, 92.0, 4.0))
    put("chute_garg_boca", -177.0, 400.0, size=(20.0, 40.0, 8.0))
    put("chute_garg_deep", -215.0, 285.0, size=(130.0, 280.0, 5.0))
    put("papel_string", -218.6, 567.0, z=-1.75, size=(15.0, 1.6, 0.1), rot=-4, scale=1.5)
    put("vulture_nest", X(546) - 5.3, 543.6, z=1.6)
    put("vulture", X(546) - 5.3, 544.1, z=1.5, scale=1.15)
    put("dead_tree", X(530) + 4.5, 528.5, z=-1.6, rot=-12, scale=1.5)
    put("prayer_flag", X(530) + 9.2, 536.4, z=-0.9, scale=2.4, rot=-14)
    put("gondola_dead_tele", X(516.5) + 12.2, 516.5, z=-1.9, rot=6, scale=1.5)
    put("tele_cable_snapped", X(516.5) + 9.0, 517.0, z=-1.6, scale=1.4)
    put("burro", X(486) - 5.6, 484.5, z=1.7, scale=1.1)
    put("lantern_mine", X(486) - 3.9, 484.5, z=1.8, scale=1.6)
    A.light(X(486) - 5.0, 486.3, "#FFB060", rng=5.0, energy=1.6, z=2.6, flicker=True)
    put("vulture", -190.8, 486.2, z=-6.6, scale=1.6)
    put("mask_icon", X(552) + 8.6, 552.6, z=-3.3, scale=3.6, rot=-10)
    A.light(X(552) + 8.4, 552.6, "#FFC98A", rng=5.0, energy=1.2, z=-1.0)
    put("vulture_nest", X(541.5) + 7.4, 538.9, z=-3.0, scale=1.3)
    put("tele_bull_wheel_grey", X(447.5) - 6.6, 447.5, z=2.75, rot=14, scale=1.25)
    A.light(X(475.5) - 7.0, 476.0, "#FFC98A", rng=4.0, energy=1.0, z=2.6)
    put("vulture_nest", -190.8, 485.3, z=-6.8, scale=1.7)
    put("pennant_line", -184.6, 441.5, z=-1.5, size=(19.0, 1.2, 0.1), rot=-6, scale=1.3)

    # ---- THE GARDEN, 380 to 264
    put("chute_garg_garden", -168.0, 335.0, size=(40.0, 140.0, 7.0))
    put("chute_garg_roots", -175.0, 335.0, size=(30.0, 140.0, 8.0))
    A.light(-169.2, 368.6, "#8CF0D0", rng=5.2, energy=1.8, z=-2.0, pulse={"per": 5.0, "lo": 0.75, "hi": 1.0})
    A.light(-166.2, 341.5, "#FFB98A", rng=8.0, energy=2.0, z=1.2)
    put("giant_snail", -183.0, 310.5, z=2.4, scale=1.5)
    put("frog_cheer_tele", -167.6, 353.05, z=1.7, scale=1.5)
    A.light(-167.6, 354.5, "#E8F0A0", rng=6.5, energy=1.6, z=4.0)
    A.light(-183.0, 313.0, "#D8F0B0", rng=7.5, energy=1.8, z=5.0)
    put("jardin_frog_hut", -161.8, 289.8, z=-1.6, scale=1.2)
    put("jardin_hut_roof", -160.6, 293.0, z=-1.4, scale=1.2)
    put("jardin_party_bug_happy_b", -178.2, 276.0, z=0.2, scale=1.6)
    A.light(-189.0, 369.0, "#80D8A0", rng=9.0, energy=2.4, z=2.5)
    A.light(-178.2, 277.8, "#FFE0A0", rng=5.0, energy=1.8, z=2.0)
    put("kite", X(505) - 7.0, 503.5, z=3.5, rot=24, scale=1.1)
    put("frog_sit", -165.2, 290.5, z=1.0, scale=4.2)
    A.light(-163.4, 292.0, "#FFC070", rng=7.5, energy=2.4, z=1.4, flicker=True)
    A.light(-165.8, 326.4, "#E8E090", rng=6.0, energy=1.7, z=2.2, pulse={"per": 6.0, "lo": 0.5, "hi": 1.0})
    A.light(tx(326), 325.0, "#B8F8E0", rng=7.0, energy=1.2, z=-0.6)
    for y in (388, 372, 352, 331, 303, 276):
        A.light(tx(y) - 6.5, y, "#A8D890", rng=14.0, energy=1.1 if y == 388 else 2.0, z=4.5)
    for y0, y1 in ((334, 378), (270, 330)):
        A.effect("spores", (-181.0, y0, -165.0, y1), density=0.5, tone="#C4F09A")

    # ---- THE CRYSTAL CAVE, 264 to 204
    for (x, y), c, rg, e, z in ((run(238.5, -8.1), "#B79CFF", 8.5, 2.8, 0.8), (run(219.0, 8.2), "#D8C0FF", 9.5, 3.2, 0.2), ((-166.0, 250.0), "#B498FF", 16.0, 0.7, 6.0),
                                (run(213, -8.5), "#A8B4FF", 13.0, 1.3, 4.5), (run(233.0, 9.0), "#C0A0FF", 14.0, 0.55, 5.0), (run(260, -2.0), "#B498FF", 12.0, 1.0, 4.5)):
        A.light(x, y, c, rng=rg, energy=e, z=z)
    x, y = run(235.2, 8.0)
    put("gruta_crystal_mushroom_a", x - 0.7, y - 2.1, z=-0.9, scale=2.5)
    put("gruta_crystal_mushroom_b", x + 1.7, y - 2.2, z=-0.2, scale=2.1)
    A.light(x, y + 0.6, "#FFC0D8", rng=6.0, energy=2.0, z=1.2)

    # ---- THE BLACK WATERS' MASONRY, 204 to 174
    put("chute_garg_works", -245.0, 190.0, size=(80.0, 60.0, 5.0))
    put("aguas_regulator", -270.6, 175.6, z=1.35)
    put("sluice_gate", -250.2, 176.4, z=1.5)
    put("aguas_works_lantern_wall", -247.2, 180.0, z=1.5, scale=2.0)
    A.light(-248.6, 178.8, "#78F0C8", rng=6.0, energy=1.8, z=3.0)
    (cx, cy), (gx, gy) = run(190.5, 8.0), run(193.0, -7.4)
    put("aguas_works_lantern_wall", cx + 3.4, cy + 1.6, z=1.2, scale=2.2)
    A.light(cx + 3.0, cy + 0.4, "#78F0C8", rng=7.0, energy=2.2, z=2.0)
    A.light(gx, gy - 1.0, "#8CC8F0", rng=7.0, energy=1.6, z=2.8)
    A.light(-262.0, 174.5, "#60C8E0", rng=8.0, energy=1.8, z=0.8, pulse={"per": 2.6, "lo": 0.6, "hi": 1.0})

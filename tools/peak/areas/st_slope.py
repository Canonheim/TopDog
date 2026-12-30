"""THE OUTER SLOPE, 322 down to 5 m: the mountain's east flank, outside, down to the desert.
Its look for st.py (docs/peak/playtest/CHUTES_1216.md): st.py loads this file. Never run by itself: run st.py.
SKINS: (stem, origin, stand-in size, [(x0, y0, x1, y1) boxes]): a slick st solid lying whole in a box wears the stem.
DROP: the stems of st's own list this file replaces whole. dress(A): everything else (decos, lights, effects, cards).
The models: Top Dog Kit/source/chute_slope.py (chute_kit.py's shapes). The record: docs/peak/quality/st/RESUME_GARGANTA.md"""
SKINS = [("chute_slope_crystal", (-112.0, 218.0), (80.0, 100.0, 12.0), [(-155.0, 4.0, -33.0, 322.2)])]
DROP = ("st_outer_slope",)


def dress(A):
    def put(stem, x, y, z=0.0, size=(4.0, 4.0, 1.0), **kw):
        A.deco(stem, x, y, z=z, size=size, tone="slick", skin=True, **kw)

    put("chute_slope_garden", -145.0, 300.0, size=(50.0, 110.0, 8.0))
    put("chute_slope_works", -78.0, 130.0, size=(70.0, 110.0, 8.0))
    put("chute_slope_mine", -62.0, 54.0, size=(60.0, 80.0, 8.0))
    A.light(-153.2, 317.0, "#90F0D0", rng=6.5, energy=1.8, z=1.4, pulse={"per": 4.6, "lo": 0.7, "hi": 1.0})
    A.light(-132.0, 243.5, "#B070FF", rng=8.0, energy=2.4, z=1.6)
    A.light(-115.6, 206.0, "#C0A0FF", rng=6.0, energy=1.6, z=2.0)
    put("frog_cheer_tele", -137.3, 302.1, z=-2.3, scale=1.6)
    put("water_wheel", -71.2, 123.6, z=-2.35)
    put("aguas_works_lantern_wall", -80.6, 105.9, z=1.5, scale=2.4)
    A.light(-81.0, 104.6, "#70F0C0", rng=6.0, energy=1.4, z=2.2)
    put("valve_wheel", -88.0, 110.8, z=2.4, scale=1.9)
    put("ore_cart_wreck", -49.1, 62.0, z=-2.4, scale=1.5, rot=-30)
    put("lantern_hang", -66.6, 66.0, z=2.3, scale=2.2)
    A.light(-69.4, 63.6, "#FFB050", rng=5.5, energy=2.4, z=0.6, flicker=True)
    put("winding_wheel", -56.7, 89.2, z=-2.8, scale=1.4)
    for stem, x, y, z, k in (("saguaro_b", -45.6, 30.5, -1.9, 1.3), ("agave_clump", -62.8, 36.0, 1.6, 1.0), ("nopal_clump", -62.0, 29.6, 1.7, 1.1), ("yucca", -50.0, 35.0, -2.2, 1.0)):
        put(stem, x, y, z=z, scale=k)

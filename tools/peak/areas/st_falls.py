"""THE FALLS' SHAFT, 780 down to 494 m: the glacier's root, the cableway, the cliffs, the forge.
Its look for st.py (docs/peak/playtest/CHUTES_1216.md): st.py loads this file. Never run by itself: run st.py.
SKINS: (stem, origin, stand-in size, [(x0, y0, x1, y1) boxes]): a slick st solid lying whole in a box wears the stem.
DROP: the stems of st's own list this file replaces whole. dress(A): everything else (decos, lights, effects, cards).
The walls are drawn by Top Dog Kit/source/chute_falls_gen.py from the shaft's own lines (x -303 and -297, the throat): if a solid of the
shaft moves in st.py, change it there. The record: docs/peak/quality/st/RESUME_FALLS.md."""
# (one stem on every solid of the shaft, the throat and the well's cap: it hides the game's own panels on them, and the pieces below draw it all)
SKINS = [("chute_falls_cable", (-300.0, 684.0), (34.0, 60.0, 4.0), [(-310.1, 487.9, -293.9, 780.1)])]
DROP = ("st_shaft",)

WALLS = [("chute_falls_ice", 735.0, 50.0), ("chute_falls_frozen", 735.0, 46.0), ("chute_falls_chalk_high", 634.0, 54.0), ("chute_falls_chalk_low", 582.0, 56.0),
         ("chute_falls_forge_high", 543.0, 50.0), ("chute_falls_forge_low", 494.0, 52.0),
         ("chute_falls_steel", 684.0, 54.0), ("chute_falls_roots", 588.0, 96.0), ("chute_falls_life", 588.0, 90.0), ("chute_falls_fire", 543.0, 35.0)]


def dress(A):
    for stem, y, h in WALLS:
        A.deco(stem, -300.0, y, z=0.0, size=(34.0, h, 4.0), tone="slick", skin=True)
    d = lambda m, x, y, z, **k: A.deco(m, x, y, z=z, skin=m.startswith(("chute_", "st_")), **k)      # (a kit prop is scenery: no size, so it is never rescaled)
    # (placed at z -10 so that no shadow falls on it; its parts stand forward, at z -5.4)
    d("chute_falls_sky", -309.5, 640.0, -10.0, size=(12.0, 80.0, 1.0))
    # the mountain's dark rock beyond the west wall, far back
    for x, y in ((-376.0, 494.0), (-376.5, 570.0), (-376.0, 644.0)):
        d("st_rock_deep", x, y, -6.6, size=(68.0, 80.0, 2.4))
    # ---- 780 .. 735, the glacier's root
    d("chute_falls_fish", -291.5, 753.1, -0.3, size=(5.0, 8.0, 0.8))
    d("ice_axe", -309.4, 739.6, 1.5, scale=6.0, rot=-34)
    d("chute_falls_boot", -309.0, 747.2, 0.85, size=(3.6, 4.0, 1.6))
    # ---- 735 .. 684, the cableway
    d("bull_wheel", -309.35, 725.2, -1.35, scale=1.27, rot=12)
    d("gondola_broken", -291.0, 714.4, -0.1, scale=1.62, rot=-13)
    d("counterweight_hung_tele", -308.95, 709.9, 0.95, scale=2.1, rot=-3)
    d("station_sign_pug", -308.4, 695.0, 1.05, scale=2.45, rot=-15)                  # the station's own sign, hanging by one corner
    d("iron_ring_pin", -309.3, 700.5, 0.85, scale=1.5)
    d("hanger_chain", -309.45, 699.5, 1.05, scale=0.5)
    d("frog_cheer_tele", -292.6, 683.0, 0.9, scale=1.85, rot=-12)                   # one of the frogs rides it yet
    # ---- 684 .. 584, the cliffs
    d("vulture", -289.0, 655.0, -0.3, scale=1.75)
    d("chute_falls_burro", -308.4, 636.6, 0.0, size=(8.0, 8.0, 1.3))
    d("dead_tree", -291.6, 620.4, 0.95, scale=1.15, rot=14)
    d("kite", -290.2, 627.4, 1.25, scale=1.25, rot=24)
    d("riscos_grass_tuft", -311.2, 655.4, 1.0, scale=2.4)
    d("riscos_grass_tuft", -294.3, 637.6, 1.0, scale=2.0)
    d("wind_sock", -292.85, 612.75, 1.3, scale=2.6, flip=True)
    # ---- 584 .. 494, the forge
    d("pug_mask_iron", -291.1, 552.4, 0.25, scale=0.98, tint="#C8B4B4")
    d("iron_ring_pin", -309.95, 563.7, 0.9, scale=2.0)
    d("hanger_chain", -309.8, 560.4, 1.05, scale=1.9, rot=3)
    d("hook_chain_ring", -309.65, 557.35, 0.7, scale=2.6)
    d("chute_falls_works", -300.0, 543.0, 0.0, size=(34.0, 60.0, 3.0))
    d("anvil_great_forja", -309.6, 510.0, 0.1, scale=1.5)
    d("forja_frog_smith", -306.9, 509.3, 0.55, scale=9.6)
    d("hanger_chain", -311.2, 512.6, 0.3, scale=1.3)

    # ---- the light. Inside the mountain the day is dimmed, so that what shines shines (the forge is dark of itself)
    A.dark((-309.0, 590.0, -291.0, 784.0), level=0.34)
    A.open_air([(-312.5, 592.0), (-287.5, 592.0), (-287.5, 676.0), (-312.5, 676.0)])   # (and down to the first brick the cliffs keep their daylight)
    A.open_air([(-312.5, 735.0), (-287.5, 735.0), (-287.5, 779.5), (-312.5, 779.5)])   # (over the ice the light is cool, not the cableway's amber)
    L = lambda x, y, c, rng, e, z=1.8, **k: A.light(x, y, color=c, rng=rng, energy=e, z=z, **k)
    L(-308.4, 770.6, "#BFEFFF", 8.0, 0.35, z=5.0)                                  # the frozen luchador
    L(-291.4, 753.6, "#8FE6FF", 6.5, 1.1, z=0.6)                                  # the fish's window
    L(-309.6, 725.6, "#FFB46A", 7.0, 1.6, z=-0.2)                                 # behind the great wheel
    L(-309.0, 709.0, "#FFC890", 8.0, 0.45, z=4.0)                                  # the counterweight
    L(-291.0, 710.4, "#FFD27A", 6.5, 2.6, z=0.6, flicker=True)                    # the cabin's lamp still burns
    L(-308.3, 699.4, "#FFD27A", 7.5, 1.1, z=3.2, flicker=True)                    # the two bulbs
    L(-291.2, 684.0, "#FFCF96", 6.0, 1.5, z=1.2)                                  # the last chair
    L(-308.6, 669.0, "#CDE9FF", 7.5, 0.5, z=-1.0)                                 # the day through the mountain
    L(-308.8, 613.0, "#CDE9FF", 7.0, 0.5, z=-1.0)
    L(-290.6, 655.4, "#FFD9A0", 5.5, 1.3, z=1.0)                                  # the nest
    L(-309.3, 581.0, "#FF7A2C", 4.5, 1.3, z=2.6, flicker=True)                    # the flue
    L(-309.0, 570.0, "#FF8A30", 9.0, 3.2, z=0.8, flicker=True)                    # the furnace
    L(-291.0, 556.6, "#FF7A28", 8.0, 2.8, z=2.2, flicker=True)                    # the iron dog's jaws
    L(-291.4, 548.4, "#FF8A30", 7.5, 1.3, z=3.4, flicker=True)                    # the sprung hatch
    L(-295.2, 529.2, "#FF8A30", 5.0, 1.8, z=3.0, flicker=True)                    # the burst pipe
    L(-309.0, 600.4, "#FF7A30", 4.5, 0.5, z=3.4, flicker=True)                    # the first brick
    L(-308.6, 526.4, "#FFA040", 8.5, 3.0, z=0.6, flicker=True)                    # the ladle
    L(-308.8, 512.4, "#FF9A48", 6.0, 2.0, z=1.4, flicker=True)                    # the smithy
    L(-291.2, 581.6, "#FF7A2C", 6.5, 2.2, z=0.8, flicker=True)
    L(-293.4, 570.6, "#FF6A24", 6.0, 1.4, z=2.0)                                  # the great crack
    L(-305.4, 498.8, "#FF8A3A", 6.5, 1.8, z=2.6, flicker=True)
    L(-295.0, 498.4, "#FF8A3A", 6.5, 1.8, z=2.9, flicker=True)                    # the throat

    # ---- what moves
    e = lambda kind, x0, y0, x1, y1, **k: A.effect(kind, (x0, y0, x1, y1), **k)
    e("snow", -312.0, 738.0, -303.6, 757.0, z=1.5, density=0.6)
    e("snow", -296.4, 738.0, -287.5, 764.0, z=1.5, density=0.6)
    e("drips", -312.0, 732.0, -304.0, 737.0, z=1.2, density=1.2)
    e("dust", -312.0, 664.0, -304.0, 674.0, z=-1.5, density=1.6)
    e("feathers", -294.5, 650.0, -287.5, 662.0, z=1.5, density=2.0)
    e("embers", -312.5, 560.0, -303.4, 588.0, z=1.5, density=1.1)
    e("embers", -296.6, 550.0, -287.5, 586.0, z=1.5, density=1.0)
    e("embers", -312.5, 506.0, -303.4, 534.0, z=1.5, density=1.2)
    A.jet((-309.1, 581.8), kind="smoke", per=3.6, on=1.4, ph=0.8, dir=(0.15, 1.0), scale=1.3, z=1.6, trickle=0.25, sound=None)
    A.jet((-305.2, 548.8), kind="steam", per=3.2, on=0.9, ph=0.3, dir=(0.2, 1.0), scale=1.4, z=1.5, trickle=0.25)
    A.jet((-294.4, 529.4), kind="steam", per=2.6, on=1.1, ph=1.2, dir=(0.8, 0.5), scale=1.2, z=1.9, trickle=0.3)
    A.jet((-311.6, 541.2), kind="steam", per=4.1, on=0.8, ph=2.0, dir=(-0.2, 1.0), scale=1.2, z=1.5, sound=None)

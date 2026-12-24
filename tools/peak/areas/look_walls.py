"""THE LOOK-ROUND WALLS (the full sweep, 12-24): the bare rock and brick a player sees past the course's edges with the
look stick and zoom held out (peak_watch looks). Each wall gets a few of its own biome's big pieces, seated on its own front
face (peak_watch face: the frontmost drawn face's z at each point) and never in the play air (z -0.5 at the front).
Rows: (model, x, y, z, rot, scale, tint, the view it answers); LIGHTS: (x, y, z, colour, view)."""

WALLS = {
    "a2": [
        ('aguas_tank_pipe', -235.3, 126.3, -1.17, 90, 3.0, None, '2.4_up'),
        ('pug_stamp', -228.5, 120.0, -1.12, 0, 1.2, None, '2.4_up'),
    ],
    "a5": [
        ('templo_niche_tall', -390.4, 449.6, -10.0, 0, 1.0, None, '5.8_left'),
        ('torch_wall', -397.3, 456.6, -8.01, 0, 1.4, None, '5.8_left'),
        ('torch_wall', -383.7, 456.6, -7.57, 0, 1.4, None, '5.8_left'),
        ('pug_mask_b', -377.3, 462.3, -7.76, 0, 3.0, None, '5.8_left'),
    ],
    "a6": [
        ('pug_mask_iron', -248.6, 504.1, -2.47, 0, 1.0, None, '6.4_right'),
        ('forja_chain_heavy', -254.5, 514.9, -2.25, 0, 0.8, None, '6.4_right'),
        ('torch_wall', -237.9, 514.7, -2.1, 0, 1.4, None, '6.4_right'),
        ('vent_pipe', -276.9, 547.0, -4.99, 0, 1.0, None, '6.8_left'),
        ('pug_mask_iron', -266.6, 552.0, -4.69, 0, 0.8, None, '6.8_left'),
        ('forja_chain_heavy', -272.2, 559.0, -4.77, 0, 0.7, None, '6.8_left'),
    ],
}

LIGHTS = {
    "a5": [
        (-397.3, 457.20000000000005, -6.81, '#FF9C4A', '5.8_left'),
        (-383.7, 457.20000000000005, -6.37, '#FF9C4A', '5.8_left'),
    ],
    "a6": [
        (-237.9, 515.3000000000001, -0.9, '#FF9C4A', '6.4_right'),
    ],
}


def dress(A, aid):
    for model, x, y, z, rot, scale, tint, _view in WALLS.get(aid, []):
        A.deco(model, x, y, z=z, rot=rot, scale=scale, tint=tint)
    for x, y, z, colour, _view in LIGHTS.get(aid, []):
        A.light(x, y, color=colour, rng=7.0, energy=1.2, z=z)

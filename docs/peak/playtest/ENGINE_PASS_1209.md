# The engine pass (12-09): what has landed

The engine items E1..E17 are in `NEVER_BUILT_SORTED_1209.md` part 2, with three more from COURSE-a5 (E18..E20 below).
The ENGINE thread owns `stages/peak/*.gd`, `tools/peak/peaklib.py`, `peak_audio.gd` and `tools/peak/make_peak_sfx.py` while
it runs. Each row below is filled in when its item lands. The area threads read this page to see what they can wire.

- E18 (a5, note 256): a rattle shakes and sounds as the vertebra under it rises, so the crush reads.
- E19 (a5, note 290): the falls' funnel zeroes the rider's sideways speed as they leave it.
- E17 (TELL_COLD on): **held, Parker's call.**

| Item | State | Commit | How the area file calls it |
|---|---|---|---|
| E3 particles | landed | 762503d2 | Burst kinds `chalk`, `snow`, `straw`, `flakes`, `leaf`, `feather` (the last four tumble: flat cards that turn over); any burst may take a `tone` (hex or area tone). Effects `leaves`, `feathers`, with `orbit`. Jets: `A.jet(at, kind, per, on, ph, dir, ..., tone=, every=)`. E.g. `A.jet((x, y), "flakes", per=6.67, on=0.3, dir=(0.3, -1.0), tone="#B5532A", every=0.15, sound=None)`; `A.effect("leaves", (x0, y0, x1, y1), vel=(0, 1.2), orbit=1.5, density=0.6)` |
| E5 clock followers | landed | 6b615ea2 | `A.follow(model, near, None, how, period=, phase=, amp=, ...)` with how `sway` (amp deg), `tremble` (amp m, `warn` s: give it the spawner's period and phase), `pulse` (amp share, `tint="#hex"`), `slide` (`to=(dx, dy)`), `belt` (`path=[(x, y), ...]` closed, `speed` m/s, `at` 0..1). E.g. `A.follow("tele_cable_snapped", (x, y), None, "sway", amp=4, period=5.0, phase=1.2)` |
| E7 sound zone | landed | ad953f57 | `A.sound(name, at, mode, db=, pitch=, ...)`: mode `loop` (`gate={"mover": id, "home": bool}`; `mover=` with `ride=True, off=` or `swell=(from, to)` on a path mover's share), `near` (`r=`), `enter` (`rect=`), `every` (`per=`, `ph=`). New sfx `frog_croak` (3) and `tin_boom` (2): **they sound once Godot has imported them** (the editor does it on opening). E.g. `A.sound("frog_croak", (x, y), "every", per=9.0, db=-10.0)`; `A.sound("steam_loop", (x, y), db=-14.0, gate={"mover": "spore_button", "home": False})` |
| E13 lit motes | landed | 04a480b3 | effect param `lit_at=[[x, y, r, "#colour"(, strength)], ...]` (up to 8). E.g. `A.effect("spores", rect, density=0.5, round=True, lit_at=[[px, py, 1.4, "#FFF0C8"]])` |
| E15 puffball turns | landed | a2005fc3 | `A.puff(x, y, r, power, turn=True)`; any puffball whose model has a `puffball_pore` node turns without it |
| E1 mover events | landed | 2821c0b2, efc33816 | `A.emit(mover_id, on, at=(dx, dy), burst=, scale=, sound=, db=, pitch=, dir=, tone=, z=, near=, turn=, pitch_deg=, rate=, life=)`; on `start`, `out_end`, `in_end`, `tooth`, `take`, `tip`, `grow`, `always` (a trail). E.g. `A.emit("vertebra2", "start", (0, 0.6), sound="stone_grind_short", db=-8)`; `A.emit("censer", "always", (0, -2.1), burst="smoke", turn=True, rate=6, life=3.0)`. The serac's crack and layer pieces (a9.5) still need their models |
| E6 light pulse, negative | landed | f53b0f8a | `A.light(x, y, color, rng, energy, z, pulse={"per": 6, "lo": 0.5, "hi": 1.0, "ph": 0})` (a breath) or `pulse={"per": 6.0, "lo": 0.0, "hi": 1.0, "ph": strike_phase + warn, "on": 0.4}` (a flash); `negative=True` takes its colour away (name the warm colour to remove for a cool shade) |
| E14 jaw slots | landed | 36dca75e | in the void pipe's `jaw` dict: `"slots": [[x, y, z], ...]` (and `"slot_scale"`, 0.8): dust 0.5 s before the jaw opens |
| E18 rattle | landed | e05aff33 | `A.follow("templo_fang", (fx, 465.0), "vertebra2", "rattle", amp=0.04)` (also `sound`, `db`, `pitch`; chain_rattle by default) |
| E19 funnel exit | landed | 1b0b6b90 | nothing to write: every funnel ride zone now zeroes the rider's sideways speed as their middle leaves it |
| E2 take, stand | landed | 04d2e33c | a hold def's `"take": {"burst": "chalk", "scale": 0.5, "sound": .., "every": ..}` (any type; `{"type": "touch", "take": {...}}` does nothing else); `A.solid(pts, kind, stand={"sound": "tin_boom", "db": -6})` (box/ledge pass it). No `chalk` kind was added to KINDS: a new kind needs `_meta.json` rewritten (a0.py), and `take` on any hold covers it |
| E4 wind decos, flags wind | landed | d7ce34df | `A.wind(rect, (3.0, 0.0), gust=..., look="flags")`: no lines, no push; its poles still stream. `A.follow(model, near, None, "wind", mode="lean" / "swing" / "sock", amp=deg, zone=(x, y))` (zone: a point in the wind, else the deco's own place). E.g. `A.follow("riscos_grass_tuft", (x, y), None, "wind", mode="lean", amp=14)`; `A.follow("tormenta_wind_sock", (x, y), None, "wind", mode="sock", amp=60)` (placed streaming the wind's way) |
| E8 show window | landed | 0cef508d | any follower: `show=(x0, y0, x1, y1)`. E.g. `A.follow("riscos_vulture_shadow", (x, y), "vulture1", "ride", show=(x0, y0, x1, y1))` (the stem is still to be made) |
| E9 body followers | landed | 1352fb0d | `A.follow("gondola_dead_tele_door", (x, y), None, "lag", body="dead_car", lag=0.3)` (the split door model is still to be made); flakes: `A.emit("dead_car", "turn", (dx, dy), burst="flakes", tone="#B5532A", over=15, every=0.8)` |
| E10 rig | landed | dc2190a2 | `A.follow("frog_cheer_tele", (x, y), None, "rig", parts=[{"node": "frog_head", "do": "turn", "mover": "car1", "amp": 35}, {"node": "frog_lids", "do": "blink", "per": 4}])`; burro: `{"node": "burro_ear", "do": "twitch", "per": 3, "axis": "z"}`, `{"node": "burro_hoof_f", "do": "stamp", "r": 3}`. Parts the model lacks are skipped (both models still need their nodes) |
| E16 icicle regrowth | landed | 113f0038 | the hold def's `"grow": s` (and `"collar": [x, y]`, else the top of its outline): `A.solid(pts, "icicle", hold={"type": "crumble", "t": 1.5, "respawn": 9.0, "grow": 2.5})` |
| E11 water path | landed | 9e6c5716 | `A.effect("waterfall", rect, path=[(x0, y0), (x1, y1), ...], width=0.3, speed=1.2, through=True, mist=False, quiet=True)` |
| E12 ropes in wind | landed | 90bdddae | `A.wind(rect, accel, gust={..., "warn": 0.8}, ropes=0.6)`: the banner ropes in its box lift through the warning and stream in the gust |
| E17 TELL_COLD | held | | Parker's call |

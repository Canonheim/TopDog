# Never built, sorted (NEVER_BUILT_1208.md: 109 rows)

Labels: course = the engine can already do it; engine = something is missing in the engine; engine+model = needs both. No row is model-only: every row that needs a new stem also needs an engine move (a mover, follower or window to carry it).

## 1. Summary

| Area | course | engine | engine+model | rows |
|---|---|---|---|---|
| a0 | 3 | 1 | 0 | 4 |
| a3 | 5 | 0 | 0 | 5 |
| a4 | 0 | 8 | 2 | 10 |
| a5 | 7 | 10 | 0 | 17 |
| a7 | 6 | 8 | 4 | 18 |
| a8 | 6 | 10 | 3 | 19 |
| a9 | 9 | 4 | 2 | 15 |
| a10 | 13 | 8 | 0 | 21 |
| **all** | **49** | **49** | **11** | **109** |

## 2. The engine list

Paths are under `C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals\`: `stages\peak\` (peak.gd, peak_things.gd, peak_zones.gd, peak_audio.gd) and `tools\peak\peaklib.py`. Rows are area.spot.

What the engine already has, so nothing below is asked for twice: effect kinds waterfall, mist, drips, spores, snow, steam, embers, dust, rain, clouds, with params tone, vel, life, speed, size, alpha, density, round, z, `while` (peak_zones.gd:2785-2850); burst kinds dust, steam, smoke, sparks, embers, glitter, spores, drops, frost, void, eye_spores, puff_spores, gold_puff (2617-2631); the `jet` zone, a timed burst plus sound at a point (755-780; raw dict only, a6_dress.py:350, 704); followers spin, ride, roll, tip, hang, reach, look, breathe, mallet, turn, link, pump, hinge, veil, slats, dance (peak_things.gd:1009-1139); mover hooks `strike` (940), `socket` (3768), `clack`/`clack_home`/`grind` (3148-3180), cycle `warn` (3743), `slam`, `hop`; zones `wind` with gust and `while`, `dark`, `strike`, `geyser`.

### E1. Mover emitters and events (one `emit` list on a mover)
- Needs it: a4.5 snail drips; a5.3 track-stop dust; a5.4 clank+sparks and dust onto jaws (spin, every tooth); a5.6 and a5.11 censer smoke trails; a5.8 grind at start and dust at top; a8.4 flakes when taken; a9.5 snow slide, crack and layers (serac tip states); a10.4 rain off the vane's cups. (13 rows)
- Missing: today a mover can only have `strike` (sparks at end of stroke home), `socket` (dust 0.5 s before going in) and `clack`. There is no hook for out-end, start, per-tooth, take, tip states, nor a world-space trail that stays in the air while the mover swings.
- Smallest addition: `emit=[{on: "out_end"|"in_end"|"start"|"take"|"tooth"|"tip"|"grow"|"always", at: [dx, dy], burst: kind, scale, sound, db, trail: bool}]` on a mover; one function beside `_tick_strike` (peak_things.gd:940) that reads it; the trail variant copies `_find_sheds`/`_frame_sheds` (peak_zones.gd:2259-2307), which already keeps `local_coords = false` emitters riding a spin mover's rim but only for wheels dipping in water.
- Files: peak_things.gd (_tick_mover hook near 895-899; 3148-3180; 3443-3488), peak_zones.gd (2259-2307), peaklib.py (A.mover kw next to `strike=`, 508-536).

### E2. Touch events on holds and solids (take, stand)
- Needs it: a7.7 kick puff; a8.1 step creak and tin boom (stand); a8.6 chalk dust (take); a9.1/9.3 more snow from the bridge you are on. (5 rows)
- Missing: `_tick_holds` has timed/crumble/dynamite/kick (peak_things.gd:4913-4984), none with a bare burst or sound on take; no foot/stand event exists. Crumble chips are only for holds with `cracks` and only dust (4994-5000).
- Smallest addition: a `take: {burst, sound}` key on any hold def (read where `fresh` is computed in the grip loop) and a `stand: {sound}` on solids (foot contact). KINDS (peaklib.py:117-143) gains `chalk`.
- Files: peak_things.gd 4905-5025; peaklib.py KINDS and `solid(hold=)`.

### E3. Leaf, feather, flake, chalk, straw and snow particles
- Needs it: a4.2 and a4.3 leaves; a7.2 feather; a7.5 chalk and dead leaf; a7.7 kick straw (with E2); a7.8 feathers and chalk; a8.4, a8.6, a8.9 flakes/chalk; a9.5 snow slide. (10 rows)
- Missing: no burst kind or effect kind is a tumbling quad. `burst()` has no tone argument either (peak_zones.gd:2634), so white chalk and red paint cannot come from `dust`.
- Smallest addition: BURSTS kinds `chalk`, `snow`, `straw`, `flakes` (tone argument), `leaf`, `feather` (CPUParticles with angular velocity and a small elongated quad); an effect kind `leaves`/`feathers` in the `_effect` table (2795-2805) with `orbit` for the lift column.
- Files: peak_zones.gd 2617-2660, 2795-2850.

### E4. Wind-bound decos (follower `wind`) and a push-free wind zone
- Needs it: a7.1 tufts; a7.7 sign; a7.18 station sock and pennants; a8.1 pennants and socks; a10.4 lamp; a10.17 socks. (6 rows)
- Missing: streamers fly only from poles listed in STREAMER_POLES whose top is inside a wind box, and every model ending `wind_sock` is skipped (peak_zones.gd:2702-2726). A wind with `look: "none"` returns before the streamers are made (2676-2678), and one under 0.1 accel does too. a8 has no wind zone at all. The a10 sock streamer the dress file describes is not drawn.
- Smallest addition: (a) wind `look: "flags"`: no lines, no push (or `push: 0`), still builds streamers; (b) follower `how: "wind"` with `zone`, `mode` (lean, swing about a pivot, sock) reading `_gust` (peak_zones.gd:1100), written like `_frame_slats` (peak_things.gd:1191) which is already on a gust clock.
- Files: peak_zones.gd 2671-2726, peak_things.gd 1009-1139, peaklib.py (A.wind 670, A.follow 1045).

### E5. Clock followers: sway, tremble, pulse, slide, belt
- Needs it: a4.6 sheen (slide); a4.7 knots (pulse); a7.4 and a8.3 frayed ends (sway); a7.6 pile (tremble on the spawner's period and warn); a7.10 haul cable (belt: decos on a closed loop at a speed). (6 rows)
- Missing: `_frame_followers` has turn (a constant wheel), mallet (one drum), dance, breathe; nothing generic. `slats` is on a gust clock only.
- Smallest addition: five small `how` cases on `peak.clock` with `period`, `phase`, `amp`; `belt` takes a polyline.
- Files: peak_things.gd 1009-1139; peaklib.py (A.follow already passes **params).

### E6. Light features: pulse and negative
- Needs it: a5.2 jade eyes dim and brighten; a10.7 far cloud flicker; a10.3 mask lit white at each strike (pulse on the strike's clock); a8.11 deck in cool shade (`light_negative`). (4 rows)
- Missing: a light has `flicker` only (peak.gd:610-619, 1452). `A.dark` is a global dim toward near-black around the climber (peak.gd:1641-1647; peak_zones.gd:263-286), not a local blue shade.
- Smallest addition: `A.light(..., pulse={per, lo, hi, ph, on}, negative=False)`; look_at_climber's light keeps the pulse because it only moves it.
- Files: peaklib.py:1084, peak.gd 610-619 and the light loop near 1452.

### E7. Sound zone, mover-bound loops, new sfx
- Needs it: a4.0, a5.0, a10.0 croaks (near / on entering a rect / now and then); a4.3 rushing sound (loop gated by `while`); a8.0 humming, a8.10 rising hum, a10.5 kite rattle (loops whose volume or pitch follows a mover); a8.1 boom needs the sfx. (7 rows)
- Missing: `peak_audio.gd` has `emitter` (a fixed loop, used only by waterfalls, peak_zones.gd:2157) and `play`, but no zone calls them. No `frog_croak`, no `tin_boom` file exists (audio\sfx\peak\ checked).
- Smallest addition: a `sound` zone `{at, name, mode: loop|near|enter|every, per, ph, r, db, while, mover}`; new wavs from tools\peak\make_peak_sfx.py: `frog_croak` (two or three), `tin_boom`; the rush can reuse `steam_loop`.
- Files: peak_zones.gd build_area 71-162; peak_audio.gd 168-260; peaklib.py (A.sound); make_peak_sfx.py.

### E8. Follower window for shadows (`show` rect)
- Needs it: a7.2 vulture shadow; a8.1 car shadow. (2 rows)
- Missing: a `ride` follower is drawn along the mover's whole path. A shadow must show only over the slab or the roof.
- Smallest addition: `A.follow(..., show=(x0, y0, x1, y1))`: visible only while its position is inside. Reuse `ride`.
- Files: peak_things.gd 1100-1105; peaklib.py:1045 (kw pass-through already).

### E9. Body-bound followers and events (the dead gondola)
- Needs it: a8.9 door a beat behind; a8.9 flakes. (2 rows)
- Missing: followers read `movers` only (peak_things.gd:1095); bodies keep `turned` (890-894) and nothing reads it.
- Smallest addition: follower `how: "lag"` with `body:` id and a lag; a burst when `turned` passes a threshold.
- Files: peak_things.gd 890-894, 1095.

### E10. Rig follower: gaze, blink, twitch, stamp on named nodes
- Needs it: a7.7 burro ear and stamp (near the climber); a8.0 frog head to each car and blink. (2 rows)
- Missing: `look` slides and turns a whole stone eye (peak_things.gd:1479); `A.critter` has `pivots` for big_bug (peaklib.py:927-930) but burros are movers and the frog a deco.
- Smallest addition: follower `how: "rig"` with a node list, per-node motions (turn toward target mover or climber, blink on a timer, twitch, stamp within r).
- Files: peak_things.gd 1479-1530; peaklib.py.

### E11. Water ribbon along a path
- Needs it: a0.4 water running over the sill. (1 row)
- Missing: `_fall_vis` builds the ribbon from two points at one x (peak_zones.gd:2062-2066).
- Smallest addition: a `path: [[x, y], ...]` param on the waterfall effect feeding `mid` (the code that builds the strip from `mid` is already generic, 2098-2115).
- Files: peak_zones.gd 2052-2115.

### E12. Ropes in wind
- Needs it: a10 papers snapping and lifting before a gust. (1 row)
- Missing: `_tick_wind` pushes the climber's bodies only (peak_zones.gd:1124-1143).
- Smallest addition: add a force on rope segments of kind `banner` inside the box, ramped over `warn`.
- Files: peak_zones.gd 1124-1143; peak_things.gd rope tick (~880-890).

### E13. Lit motes
- Needs it: a4.9 spores lit at a puffball; a4.10 drips lit at each door. (2 rows)
- Missing: particle materials are unshaded (peak_zones.gd:1646-1652), so no light touches them.
- Smallest addition: effect param `lit_at: [[x, y, r, color]]`: a tiny spatial shader that brightens by distance to those points (or per-effect `lit: true` and an emission floor).
- Files: peak_zones.gd 1646-1652, 2557-2572, 2785-2850.

### E14. Jaw slots
- Needs it: a5.2 dust from the jaw's slots before it starts. (1 row)
- Smallest addition: `jaw.slots: [[x, y], ...]` bursts at pipe catch, before `_jaw_open`.
- Files: peak_zones.gd 845-979 (dust at the mouth is 881-883).

### E15. Puffball turns to the climber
- Needs it: a4.9 pore. (1 row, + model)
- Smallest addition: yaw `row.vis` toward the climber in `_frame_puffs`; needs a pore node in the model.
- Files: peak_zones.gd 1354-1420.

### E16. Icicle regrowth
- Needs it: a9.2 new icicle grows from its collar. (1 row)
- Smallest addition: scale-in over the last seconds of a crumble hold's respawn (`back_at`).
- Files: peak_things.gd ~5001-5060.

### E17. Cold hold tell on
- Needs it: a9.9 frost from a nub as it lets go. (1 row)
- Smallest addition: `TELL_COLD := true` (peak_things.gd:5160). Parker's call: it changes every cold timed hold on the cableway and the glacier.

## 3. The model list

Checked against kit\models\ and `Top Dog Kit\docs\PARTS.md`. None of these stems exists.

| Stem | Rough size | What moves | Rows | Notes |
|---|---|---|---|---|
| `riscos_vulture_shadow` | 1.6 x 0.02 x 0.6, flat soft dark ellipse with wing notches | rides vulture1 offset, shown only over the slab (E8) | a7.2 | |
| `tele_car_shadow` | 6.0 x 0.02 x 1.6 | rides a car, shown over the low roof (E8) | a8.1 | |
| `riscos_haul_tag` | 0.3 x 0.4 x 0.08, cloth tag or small bucket | six or so run the closed loop of `riscos_haul_cable` (23.0 x 16.65 x 0.15, PARTS.md:882) (E5 belt) | a7.10 | the cable itself is already a static loop |
| `riscos_rope_tail` | 0.1 x 0.6 x 0.1, origin at the top | sways (E5) | a7.4 | the frayed ends are baked into `riscos_deck_stub` and `riscos_bridge_post` (PARTS.md:873-876): re-land them without |
| `burro` re-made | as now (1.8 m long) with nodes `burro_ear`, `burro_hoof_f` | ear flicks, hoof stamps (E10) | a7.7 | kit file has one node |
| `frog_cheer_tele` re-made | 1.19 x 1.16 x 0.49 with nodes `frog_head`, `frog_lids` | head turns, lids blink (E10) | a8.0 | kit file has one node |
| `gondola_dead_tele_door` | about 1.4 x 1.9 x 0.1, origin its top hinge | swings, lagging the car (E9) | a8.9 | the door is inside `gondola_dead_tele` (PARTS.md:3638); only a `_head` node today |
| `jardin_giant_sheen` | 3.0 x 0.5 x 0.08, pale glossy strip curved to the cap (`jardin_giant_cap` 20.25 x 10.69 x 2.33) | slides along the cap (E5) | a4.6 | |
| `puffball` re-made | as now (1.29 x 1.27 x 2.25) with node `puffball_pore` (disc about 0.3) | pore turns to face you (E15) | a4.9 | kit file has `puffball` and `puffball_lid` only |
| `glaciar_serac_crack` | 3.5 x 0.3 x 0.05, white crack decal | appears at tip start (E1) | a9.5 | |
| `glaciar_serac_bare` re-made | as now, nodes `layer_1`..`layer_4` | layers creep as it grows (E1) | a9.5 | kit file has one node |

New sfx are in E7 (`frog_croak`, `tin_boom`).

## 4. Per area

### a0

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| 0.3c gap | cold light at the gap | course | `A.light(x, y, color=cold blue, rng, energy, z)` in the gap (x -124 .. -132.3) | a1.py:632 (cold #9FD0FF water light), a0.py:276 |  |
| 0.3c gap | mist at the gap | course | `A.effect("mist", rect, tone="ice", density=0.4)` | a9.py:497 (tone="ice"), a3.py:701 |  |
| 0.3 wet wall | drips past the wet wall | course | `A.effect("drips", rect, ...)` (particle drops) or `A.drips(top, bottom, speed, gap)` (the slow fat drip line) | a3.py:698; A.drips: a1.py:567 |  |
| join, door x -211 | water over the door's sill, running from the trough's spout towards the mud pit | engine | E11: a water ribbon along a horizontal path. Waterfall effects are always vertical (peak_zones.gd:2064-2065, two points at x = xr). The spout's own drop is course (thin `waterfall`, a1.py:972); the run along the floor is the missing part. | (none) | gone? the old sill was taken out (a0.py:182-183, a0_dress.py:332, F-C10); the mine's door set carries its own sill. Not one of Parker's notes. |

### a3

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| area | the cave's breath: glitter drifting east in slow pushes, 3 s on / 3 s off, out of the door, swinging the pendulum | course | Raw `jet` zone, kind `glitter`, `dir` east, per 6, on 3, ph set to the pendulum's phase, sound `wind_gust`. The pendulum (`A.pendulum`, a3.py:416) is a kinematic sine, so the push can only be timed to it, not push it. | jet: a6_dress.py:350, 704 (engine peak_zones.gd:755-780) | caveat: 'swinging the pendulum' is timing only |
| 3.1 | a drip from the crack onto the floor now and then | course | `A.effect("drips", narrow rect crack..floor, density=0.15, tone=CYAN)` | a3.py:698 |  |
| 3.3 | a drop down each chandelier's thread about every ten seconds | course | `A.drips(top, bottom, speed=1.5, gap=15)` (gap / speed = 10 s) down each thread, `phase` per chandelier | a1.py:567 (A.drips); chandeliers a3.py:328 |  |
| 3.4 | the run of water down the nest's west side behind the geode's rim, white on the rind's ribs | course | Thin vertical `A.effect("waterfall", rect, x=, width=0.25, z=behind the rim, mist=False, through=True)` | a1.py:972 (width 0.5, z, through, mist=False) | side effect: every waterfall effect adds a waterfall_loop emitter (peak_zones.gd:2157) |
| 3.6 | the rainbow fan on the wall behind the leaves (red lowest .. violet highest, from (-376.4, 220.4)) | course | Seven `A.card(pts, z=just in front of the wall, tone="#hex", edge=False)` wedges in a fan | a9.py:39 (A.card, hex tone), a3.py:727 | Parker 12-05 line 438: 'Keep the Prism's rainbow' |

### a4

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| 4.0 | the frog's croak now and then | engine | E7: sound zone (periodic / near) + new sfx `frog_croak` | (none: peak_audio.gd has no croak; emitter at peak_audio.gd:200 is waterfalls only) |  |
| 4.2 | a few leaves let go by the creeper, turning as they fall | engine | E3: a `leaves` effect kind (quad that tumbles); BURSTS and the effect table have none (peak_zones.gd:2617-2631, 2795-2805) | a4.py:683 (spores, same shape of call) |  |
| 4.3 | small leaves going round and up in the lift's column | engine | E3: `leaves` effect with a swirl (`orbit`) and `vel` up; call is course once the kind exists | a4.py:662-667 (column effects), `while` a4.py:672-675 |  |
| 4.3 | a soft rushing sound in the column | engine | E7: loop emitter gated by `while` {spore_button, home False}; reuse `steam_loop` low, or new `lift_rush_loop` | gate: a4.py:208-211; emitter: peak_audio.gd:200 |  |
| 4.5 | drips off each snail's foot | engine | E1: a continuous emitter bound to a mover (world-space drops from an offset on snail1..5; the snails crawl, a4.py:275-280, so a fixed `A.effect` cannot follow) | peak_zones.gd:2259-2307 (_sheds: emitters tied to a wheel's rim) |  |
| 4.6 | a wet sheen moving a little on the giant's cap | engine+model | E5 `slide` follower + model `jardin_giant_sheen` | (none) |  |
| 4.7 | the web's three knots pulsing slowly from the bottom up | engine | E5 `pulse` follower (scale + tint on a clock, phase per knot); the knots are existing decos (kit has `jardin_ojo_knot*`, `jardin_vine_knot`: confirm which) | a4.py:550 (KNOTS) |  |
| 4.9 | each puffball's pore turning slowly to face you | engine+model | E15: turn the puffball toward the climber in `_frame_puffs`; model: `puffball` has only `puffball` and `puffball_lid` nodes, no pore node | peak_zones.gd:1354-1420 |  |
| 4.9 | a few spores lit as they pass a puffball | engine | E13: lit motes (particles are unshaded: peak_zones.gd:1646-1652) | puffball glow light: peak_zones.gd:122-135 |  |
| 4.10 | drips down the well lit as they pass each door | engine | E13: lit motes | (none) |  |

### a5

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| 5.0 | the frog's croak when you are within a screen of it | engine | E7: near-triggered sound + `frog_croak` | (none) |  |
| 5.2 | a slow drip from the upper teeth into the gullet | course | `A.effect("drips", ...)` or `A.drips` under the teeth | a5.py:753 (drips), a1.py:567 | gone? the gullet is gone (a5_dress.py:431, as the never-built file itself says); no Parker note names it |
| 5.2 | the jade eyes dimming and brightening slowly | engine | E6: `A.light(..., pulse=)`; look_at_climber carries the light but it is steady | light a5.py:747, eyes a5.py:772 |  |
| 5.2 | dust from the jaw's slots before it starts up | engine | E14: slot bursts at pipe catch before `_jaw_open` | peak_zones.gd:881-883, 942-979 |  |
| 5.3 | dust from a track's stop when its piston hits it | engine | E1: cycle `out_end` event (the engine only has the `socket` tell, which fires 0.5 s before the piston goes back in) | a5.py:247 (socket), peak_things.gd:3768 |  |
| 5.4 | a clank and a few sparks each time two bronze faces close at the three meshes | engine | E1: spin mover emits every tooth pitch (30 degrees) at a point on its rim. A jet cannot do it: the gears' angle is `spin_t` from the wake (peak_things.gd:3188-3199), not the clock. `hammer_clang` and `sparks` exist. | gears a5.py:283-296 |  |
| 5.4 | dust onto the bronze jaws | engine | E1: same hook, kind `dust` | same |  |
| 5.5 | two thin bars of gold torchlight through the gallery's slots onto the far wall | course | Two `A.card` bars, pale gold, z just in front of the far wall | a5.py:211-212 (cards), a9.py:39 |  |
| 5.5 | grit from the second champion's shoulders | course | `A.effect("dust", rect under shoulders, density, speed=0.5)` | a5.py:756 (grit down the throat) |  |
| 5.6 | the censer's smoke trail hanging so its swing is drawn in the air | engine | E1: world-space trail emitter on a swing mover (the censer, a5.py:412) | peak_zones.gd:2276-2284 (local_coords False emitters) |  |
| 5.8 | a grind from the bed as each ram starts | engine | E1: cycle `start` event with sound `stone_grind_short`. The `socket` tell fires only before t_in. | vertebra movers a5.py:507; peak_things.gd:3768 |  |
| 5.8 | dust from a slot when its ram tops out | engine | E1: cycle `out_end` event (a `socket` on the vertebrae would give it 0.5 s early) | peak_things.gd:3768-3787 |  |
| 5.9 | the drum skin throwing dust on each stroke | course | Raw `jet` per 1.25, ph on the strike, kind `dust`, larger scale on count 1 (four jets of per 5.0) | mallet clock peak_things.gd:1023-1046; jet a6_dress.py:704 |  |
| 5.9 | a puff from each socket as its block goes in | course | Set `m["socket"] = [x, y]` on phantom1..5 | a5.py:247; phantoms a5.py:542 |  |
| 5.10 | a rush of air as an arm goes by | course | Raw `jet`, sound `bellows_whoosh`, per 2.344 (6.4 rpm, four arms), ph from the 45 degree phase | cross a5.py:609; jet a6_dress.py:704 |  |
| 5.11 | both great censers' smoke trails | engine | E1: trail emitters on the two great censers | a5.py:687 |  |
| 5.11 | red light from below on the east lip | course | `A.light(x, y, color="#FF3A20", rng, energy, z)` | a5.py:745-747 |  |

### a7

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| 7.1 | white dust out of the door behind you | course | `A.effect("dust", rect at the door, tone="#FFFFFF", vel=(-1.0, 0.0))` | a3.py:704 (tone WHITE), a4.py:662 (vel) |  |
| 7.1 | the back wall's tufts leaning west in the gust | engine | E4: wind-bound follower on `riscos_grass_tuft` decos (kit stem exists) | slats on a gust clock: peak_things.gd:1191, a6_dress.py:728-732 |  |
| 7.2 | a vulture's shadow across the slab before the bird crosses the ledge | engine+model | E8: follow with a `show` window; model `riscos_vulture_shadow` | vultures a7.py:146-152 |  |
| 7.2 | a feather turning in the still air | engine | E3: `feathers` effect or burst kind | (none) |  |
| 7.4 | the frayed rope ends swaying, never streaming | engine+model | E5 `sway` follower + model `riscos_rope_tail` (the frayed ends are baked into `riscos_deck_stub`, `riscos_bridge_post`) | (none) |  |
| 7.5 | chalk dust and one dead leaf out and down with each crosswind | engine | E3: `chalk` and `leaf` burst kinds, then a jet per gust (gust on+off period, ph from the wind's phase) | wind a7.py:247; jet a6_dress.py:704 |  |
| 7.5 | the warning sign swinging and creaking in the crosswind (note 67) | engine | E4: wind-bound swing about the ring; `sign_warn_bang` is built for it (PARTS.md:1803). Creak: sound-only jet (course). | (none) |  |
| 7.6 | the pile shaking and a puff before each wave | engine | E5 `tremble` follower on the spawner's clock (+ a jet puff, course) | spawner a7.py:304 |  |
| 7.0 | steam from the pot | course | `A.effect("steam", small rect, speed=0.4)` | a4.py:682 |  |
| 7.0, 7.7 | the brazier's thread of smoke up the crack and out on the top tread between two knobs | course | Two `A.effect("steam", ..., tone="#A8A296")`, the second with `vel` east | a4.py:682, a4.py:662 |  |
| 7.7 | a burro flicking an ear and stamping within 3 m | engine+model | E10 rig follower + `burro` re-made with ear and hoof nodes | burros a7.py:334; look_at_climber peaklib.py:989 |  |
| 7.7 | the kick's puff of dust and straw | engine | E2: `kick` hold takes a burst; E3: `straw` | peak_things.gd:4975-4984 |  |
| 7.8 | feathers and chalk dust carried west in the tail gust | engine | E3 feather + chalk kinds; jet `dir` west on that gust | wind a7.py:366 |  |
| 7.9 | a thin run of water | course | Thin vertical `A.effect("waterfall", ..., width=0.2, mist=False, through=True)` | a1.py:972, a2.py:496 | noise side effect as above |
| 7.9 | a drip from each band | course | One `A.effect("drips", rect under the band)` per band | a3.py:698 |  |
| 7.10 | the scaffold's creaks | course | Raw jet with `kind: "none"` and `sound: "plank_creak"` (burst() returns on an unknown kind, peak_zones.gd:2635; the sound plays at the jet's start, 764-767). No sound-only jet exists in the repo yet. | a6_dress.py:704 | ambient, not weight-driven (that would be E2) |
| 7.10 | the haul cable running | engine+model | E5 `belt` follower (decos on a closed loop at a speed) + model `riscos_haul_tag` | `riscos_haul_cable` is a static loop, PARTS.md:882 |  |
| 7 to 8 | the station's sock and the pennants pointing east without a break, no wavy lines | engine | E4: a push-free wind zone (no lines) the follower reads | no-lines wind: look none returns before streamers, peak_zones.gd:2676-2677 |  |

### a8

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| area | pennants and wind socks streaming east | engine | E4 (a8 has no wind zone; engine flies streamers only inside a wind box, peak_zones.gd:2716) | (none) |  |
| 8.0 | the frog blinking and turning its head to each car | engine+model | E10 rig follower (gaze at a mover) + `frog_cheer_tele` with head and lid nodes (it is one node today) | peak_things.gd:1479 (_frame_look) |  |
| 8.0 | the grating humming as a car turns under it | engine | E7: mover-bound loop, `gondola_hum_loop` | (none) |  |
| 8.1 | a car's long shadow sliding over the low roof | engine+model | E8 + model `tele_car_shadow` | cars a8.py:137, 158 |  |
| 8.1 | a creak from the step as it takes your weight | engine | E2: stand event; `plank_creak` exists | (none) |  |
| 8.1 | a dull boom from the tin underfoot | engine | E2 stand event + new sfx `tin_boom` | (none) |  |
| 8.3 | the two frayed ends stirring slowly, stiff | engine | E5 `sway` on `tele_cable_snapped` decos (kit stem exists) | (none) |  |
| 8.4 | flakes of red paint off the lower sheave's rim when it is taken | engine | E1 `take` event on a mover + E3 `flakes` kind | (none) |  |
| 8.4 | a dry squeal from the upper sheave once a turn | course | Sound-only jet, `pulley_squeak`, per 60/rpm (sheave1 is 9 rpm: 6.67 s) | sheave a8.py:189; jet a6_dress.py:704 |  |
| 8.5 | each seat creaking at the end of its swing | course | Four sound-only jets, per = period/2 (4 s chairs: 2 s), ph from each chair's phase | chairs a8.py:216 |  |
| 8.6 | chalk dust from a hold as a hand takes it | engine | E2 `take` event on a hold + E3 `chalk` | (none) |  |
| 8.8 | a soft clunk as a block reaches a level plate | course | `clack=(dx, dy)`, `clack_pitch` low, `clack_db` low on the cw_a1 / cw_b1 movers (adds a dust puff) | clack a5.py:150-176; engine peak_things.gd:3148-3180; blocks a8.py:302 |  |
| 8.9 | the dead car groaning | course | Sound-only jet, `plank_creak` / `rope_creak`, now and then (approximation: not tied to its swing; E9 would tie it) | dead car a8.py:354 |  |
| 8.9 | its door swinging a beat behind | engine+model | E9 body-bound follower with a lag + split door model | peak_things.gd:890-894 |  |
| 8.9 | paint and rust flakes from the carriage | engine | E9: burst when the body's `turned` passes a threshold + E3 flakes | peak_things.gd:890-894 |  |
| 8.10 | a rising hum on a cable before its car comes into frame | engine | E7: mover-bound loop, pitch and volume from the car's `mover_share` | peak_things.gd:1164 |  |
| 8.10 | a clack at the middle tower's saddle | course | Sound-only jet `cart_clack` timed to the car's loop (approximate) | saddles a8.py:478 |  |
| 8.11 | frost falling from the high bull wheel each time it turns back | course | Jet `frost` at (-269.0, 788.2), per 2 x (leg + wait) of ex4, ph at the turn | wheel a8.py:480 |  |
| 8.11 | the deck in blue shadow while the towers behind stay gold | engine | E6: `A.light(..., negative=True, color=blue)`. `A.dark` is a global dim toward near-black (peak.gd:1641-1647), not a local blue shade. | a9.py:490 (A.dark) |  |

### a9

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| 9.0 | steam rising straight from the frog's kettle | course | `A.effect("steam", small rect, vel=(0, 1.2))` | a4.py:682 |  |
| 9.0 | a few flakes the whole height of the cave | course | `A.effect("snow", cave rect, density=0.15)` | a9.py:492 |  |
| 9.1, 9.3 | snow sifting from the bridges all the time, more from the one you are on | engine | Constant sifting is course (`A.effect("snow")` at y 804, a9.py:499). 'More where you stand' is E2: crumble holds chip only if they have `cracks`, and with dust (peak_things.gd:4994-5000). | a9.py:499 |  |
| 9.2 | frost dust falling through the lit gap | course | `A.effect("snow", gap rect, tone="ice", vel=(0, -1))` | a9.py:499 |  |
| 9.2 | a new big icicle growing from its collar | engine | E16: scale-in over the end of an icicle hold's respawn | icicles a9.py:216-217; crumble peaklib.py:128 |  |
| 9.4 | a cold draught west along the balcony | course | `A.wind((x0, 811, x1, 813.5), (-1.2, 0.0))` | a9.py:341 |  |
| 9.5 | snow sliding off the serac's cap as it tips | engine | E1: tip-state event + E3 `snow` burst kind | peak_things.gd:3443-3452 |  |
| 9.5 | a white crack opening along its foot | engine+model | E1 (show a piece at tip start, like `_tip_piece_show`) + model `glaciar_serac_crack` | peak_things.gd:3494 |  |
| 9.5 | the bent layers creeping as the next one grows | engine+model | E1 grow-phase node animation + `glaciar_serac_bare` re-made with layer nodes | peak_things.gd:3472-3477 |  |
| 9.6 | snow smoking east off the kicker's lip | course | `A.effect("snow", small rect, vel=(4, 0.5))` | a9.py:428; a4.py:662 |  |
| 9.6 | frost off the rope | course | `A.effect("snow", rect along rope96, tone="ice", density=0.1)` | a9.py:342 |  |
| 9.7 | snow smoking off the brow and the niche's edge the way the wind goes | course | Two `A.effect("snow")` with `vel` east and west, or jets on the two gust clocks (approximate) | a9.py:359-360 |  |
| 9.8 | after each burst, snow dust pouring down the roofed chute past you | course | Jet `frost`, `dir` down, per 5.5 on the slab spawner's phase | spawner a9.py:419 |  |
| 9.9 | frost falling from a nub as it lets go | engine | E17: switch `TELL_COLD` on (written, off). Changes every cold timed hold's look; Parker has not played them. | peak_things.gd:5141-5171 | Parker's call |
| 9.9 | fine snow off the cornice's lip | course | `A.effect("snow", rect at the lip, vel east, density=0.3)` | a9.py:499 |  |

### a10

| Spot | Row (as written) | Label | Call or need | Pattern | Flag |
|---|---|---|---|---|---|
| 9 to 10, 10.0 | the cabin's smoke streaming east from the cowl in a gust, straight between gusts | course | Steady `A.effect("steam", tone=smoke)` thread + a jet `smoke` east on W1's gust clock | a4.py:682; a10.py:34, 63 |  |
| 9 to 10, 10.0 | the kettle's steam | course | `A.effect("steam", small rect)` | a4.py:682 |  |
| 9 to 10, 10.0 | the frog's cup's steam | course | same, smaller | a4.py:682 |  |
| 9 to 10, 10.0 | the lamp swinging a little in each gust | engine | E4: lamp deco hung by its hook (`lantern_hang`, origin the hook, PARTS.md:314) | (none) |  |
| 9 to 10, 10.0 | the frog's croak when you land | engine | E7: enter-rect sound + `frog_croak` | (none) |  |
| 10.1 | rain falling off the brink in a thin broken line 2 m east of the porch's end, dry under the prow | course | Narrow `A.effect("rain", ..., density=0.3)` and the big rain rect split to leave the prow dry | a10.py:329 |  |
| 9 to 10 / glacier | snow blowing off the glacier's top | course | `A.effect("snow", rect, vel=(3, 0.3))` | a9.py:499; a4.py:662 |  |
| area | the rain leaning with each wind band, straight where two winds meet | course | One `A.effect("rain", band rect, vel=(+-3, -16))` per band (steady lean, not gust-timed) | a10.py:63-72, 329 | marked 'proposed' |
| area | the papers snapping and lifting 0.8 s before a gust | engine | E12: wind force on rope segments, ramped over the gust's `warn` | papers a10.py:78, 112; gust warn peak_zones.gd:1114-1121 |  |
| 10.7 | rain running round each knob and leaving it dry | course | Split the rain rect into strips with a gap under each knob (approximate) | a10.py:329 |  |
| 10.7 | the far cloud flickering pale now and then | engine | E6: pulsing pale light in the cloud | (none) |  |
| 10.3 | a wisp of smoke from the tip after each strike | course | Jet `smoke` at the tip, per 6.0, ph after warn + on | strike a10.py:152 |  |
| 10.3 | a wisp from the burnt star | course | Same, at the star | a10.py:152 |  |
| 10.3 | the frozen climber's mask lit white | engine | E6: a light pulsed on the strike's clock | (none) |  |
| 10.4 | rain thrown off each cup as it comes over the top | engine | E1: rim emitter on a spin mover for `veleta`; `_find_sheds` only takes wheels dipping in a water body (peak_zones.gd:2262-2273) | a10.py:168 |  |
| 10.5 | the kites' paper rattling | engine | E7: mover-bound loop, `flag_flutter_loop` | kites a10.py:194-200 |  |
| 10.5 to 10.6 | the sock itself hanging slack between gusts and lifting before one | engine | E4. a10_dress claims a game streamer flies from the sock, but `_streamers_in` skips every model ending in `wind_sock` (peak_zones.gd:2712-2713). | (none) |  |
| 10.8 | the balloon's skin steaming in the sun | course | `A.effect("steam", rect over the envelope, density=0.2)` | balloon a10.py:269-272; a4.py:682 |  |
| 10.8 | the drum's pawl clicking as the cable goes tight and slack | course | Two sound-only jets `lever_clunk` at the balloon's two ends (4 s legs, 0.6 s wait: per 9.2, ph 4.0 and 8.6) | pawl sound peak_things.gd:1774 |  |
| 10.8 | the cable stretching to the ring (item 7g) | course | Replace the `ride` follow with `reach` (pin at the ring, tip on `globo`) | reach a6_dress.py:671-673; now a10_dress.py:304 |  |
| 10.9 | water running down the face in thin bright lines | course | Thin vertical `A.effect("waterfall", ..., width=0.15, through=True, mist=False)` | a1.py:972 |  |

## 5. Things found on the way

- **gone? flags:** a5.2 upper-teeth drip (the gullet is gone, a5_dress.py:431); a0 door sill (taken out in the mine pass, F-C10, not a Parker note; the door set has its own sill). Grepped NOTES_1205.md and PLAYTEST_NOTES.html for every place name: nothing else was removed. Notes 249-253 (5.8) take out the tail stand, chain, ledge and snake faces, not the rams or slots. a3.6: Parker's line 438 says to keep the Prism's rainbow. All a7 rows: note 269 asks for a natural-geometry remake of a7 (CHANGE_PASS_1205 step 4b), so spots may move.
- **Stale claims in NEVER_BUILT_1208.md:** a10 socks do not fly a game streamer (peak_zones.gd:2712-2713 skips them); `A.dark` is not a local blue shade; several peak_things.gd line numbers in the file are out of date (e.g. TELL_COLD is at 5160, not 4933).
- **Sound-only jets** (a `jet` zone with `kind: "none"`) are used in 7 course rows (a5.10, a7.10, a8.4, a8.5, a8.9, a8.10, a10.8). The code reading says they work (peak_zones.gd:2635, 764-767) but none exists in the repo: smoke-test one first.
- **Thin waterfalls** (a3.4, a7.9, a10.9) each add a `waterfall_loop` emitter (peak_zones.gd:2157); a `quiet` flag would be a small add.
- **Approximations marked course:** a3 breath (pendulum is timing only), a8.9 groan, a8.10 clack, a9.7 wind direction, a10 rain lean and knobs.
